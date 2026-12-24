#import "../common.typ": *

= 取消的术语 <matklad-cancelation-terminology>

#note[原文：#link("https://matklad.github.io/2026/08/31/cancelation-terminology.html")[Cancelation Terminology]，2026 年 8 月 31 日发布。]

这篇短文解释同步取消、异步取消与优雅关闭之间的区别。我并不执着于这三个#emph[术语]，但想请你注意它们背后的三样#emph[东西]，重要的是不要把它们混为一谈。

#dfn[同步取消]（synchronous cancelation）是一种（往往隐式的）控制流结构。它展开栈，看起来是这样的：

```rust
task.cancel();
// 到了这里，任务已经结束。
```

同步取消有点像莫里哀笔下的散文：我们一直都在用，却不一定意识到。它主要来自错误处理：每当抛出 `Exception` 或返回 `error`，代码就立即跳出所有的循环、if 和块，并通过 RAII、`finally`、`with`/带资源的 `try` 或 `defer` 来执行必要的清理动作。

#dfn[异步取消]（asynchronous cancelation）是双方之间的通信协议。一方（同步地）请求取消，但随后还得等待，直到另一方确认并收尾。它看起来是这样的：

```rust
task.request_cancelation();
// 任务在这里可能仍在运行。
task.join().await;
// 经过必要的等待之后，任务已经结束。
```

与同步取消一样，要让并发程序不崩溃、不挂起，这是比较底层的问题。据我所知，需要异步取消的典型例子有两个。

第一个是 CPU 线程池。设想在处理用户请求时，你把加密某个缓冲区的工作交给了另一个线程。过了一会儿，你得知这个请求必须取消（也许用户已经离开）。你不能对那个正在加密的线程撒手不管。首先，最好不要把 CPU 周期浪费在无用的工作上；但更重要的是，底层的#emph[缓冲区]必须继续占用着。如果取消请求时把它释放掉，别的东西就可能重用那块内存，导致数据竞争。

但你也不能直接同步地取消那个线程！它正在极度优化的 SIMD 循环里跑着，你绝不想让它每读一个字节就检查一次取消标志。你想要的是，把缓冲区拆成大小合理的块，每处理完一块就检查取消状态。但这意味着，请求取消的一方至少得等对方做完一块的工作！

#aside[
感兴趣的读者请注意：以非协作的方式取消 CPU 工作，其实还有一点余地，见

#display[#link("https://go.dev/src/runtime/preempt.go")]
]

另一个例子是 `io_uring`，情形完全相同：如果向内核提交了一个带缓冲区的写入，那个缓冲区就必须一直占用着，直到写入完成（你可以取消写入，让它更快完成）。`io_uring` 多少还算是有些新奇的技术（不过也可以说，叠床架屋的是我们以前的那些接口），但线程池的例子表明，异步取消这种现象本身相当平常。

编写并发软件时，异步取消随时都会冒出来。它会影响代码的整体形状，所以最好及早识别。反过来，也应当问问自己究竟是否需要异步取消，能不能用同步取消来解决。在 Rust 中这一点尤其重要：它让同步取消过于容易，却没有为异步取消提供很好的机制。

最后，#dfn[优雅关闭]（graceful shutdown）是应用程序处理连接的一种编程模式。它所处的抽象层次比前两种取消更高。假如你在实现 Web 服务，可以这样来关闭它：停止 `accept` 循环（拒绝新的连接），但继续服务所有现有的连接，直到各自的客户端断开。如果负载均衡器会把新的连接请求转给服务的其他实例，那么利用这种模式就能滚动升级，而不中断服务。

额外再说一点，有个相关的想法是#link("https://www.usenix.org/legacy/events/hotos03/tech/full_papers/candea/candea_html/index.html")[只会崩溃的软件]（crash-only software）。取消固然很好，但整个程序随时可能被 OOM killer 用 SIGKILL 杀掉，整台计算机也可能因断电而重启。可靠的软件必须能应付不优雅的关闭，而不丢失数据。但既然断电都能挺过去，不妨干脆这样实现#kbd("退出")按钮：给自己发一个 SIGKILL。这样既简化了实现，又让断电场景得到了更多测试。

#divider

举几个 TigerBeetle 中的例子。#link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/src/vsr/grid.zig#L589")[`Grid.cancel`] 是异步取消。它接受回调函数，在取消完成时通知调用者。这个 API 用于状态同步。当副本发现集群已经遥遥领先，靠基于事件的传输追不上，必须作状态传输时，它就得取消所有未完成的 grid 读取操作。读取的数据可能来自副本的本地磁盘，也可能透明地取自相邻的副本。如果是前者，就必须等到读取完成。如果是后者，则需要放弃读取：我们之所以要作状态同步，多半#emph[正是]因为远程读取卡住了。

#link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/src/state_machine.zig#L942")[`StateMachine.reset`] 是同步取消的例子。它与 `Grid.cancel` 属于同一个流程，也说明了一点：想清楚哪里该异步取消、哪里该同步取消，就能简化代码。归根结底，`StateMachine` 位于 `Grid` 之上，但中间隔着许多层（`Forest`、`Tree`、`Compaction`、`Scan` 等等）。幼稚的做法是，看到 `Grid` 需要异步取消，就让异步性蔓延到整个栈。我们的做法则是，#emph[只]对 `Grid` 直接作异步取消，然后同步地 `reset` 其他一切。

异步取消的另一个例子是 #link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/src/vsr/client.zig#L194-L203")[`Client.shutdown`]。使用 TigerBeetle 的应用程序“drop” `Client` 对象时，我们需要释放所有的操作系统资源。我们的客户端也使用 io\_uring，所以必须先等待所有未完成的系统调用完成。在代码注释中，我们把它叫做“优雅关闭”，但我认为这是错的，这也正是我写下本文的动机。TigerBeetle 不作优雅关闭，从头到尾都是只会崩溃的。容忍尾部延迟（向几个节点请求答案，选用最快的那个）是更一般的解决办法，因为它不仅能处理崩溃故障，还能处理#link("https://www.microsoft.com/en-us/research/wp-content/uploads/2017/06/paper-1.pdf")[灰色故障]。在分布式系统中，非常慢的节点看起来与崩溃的节点完全一样。崩溃不过是慢到了一定程度。

#divider

要点如下：

- 同步取消是控制流运算符
- 异步取消是通信协议
- 优雅关闭是应用层的设计模式
