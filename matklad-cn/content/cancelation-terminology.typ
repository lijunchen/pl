#import "../common.typ": *

= 取消的术语 <matklad-cancelation-terminology>

#note[原文：#link("https://matklad.github.io/2026/08/31/cancelation-terminology.html")[Cancelation Terminology]，2026 年 8 月 31 日发布。]

一篇短札，解释同步取消、异步取消与优雅关闭之间的区别。我不太执着于这三个具体的#emph[术语]，但想请你注意它们背后的三样#emph[东西]，重要的是不要把它们互相混淆。

#dfn[同步取消]（synchronous cancelation）是一种（往往隐式的）控制流结构。它展开栈，看起来是这样的：

```rust
task.cancel();
// 到了这里，任务已经结束。
```

同步取消有点像莫里哀笔下的散文：我们一直都在做它，但不一定完全意识到。同步取消的主要来源是错误处理：每当抛出 `Exception` 或返回 `error`，代码就立即跳出所有的循环、if 和块，并通过 RAII、`finally`、`with`/带资源的 `try` 或 `defer` 来调用必要的清理动作。

#dfn[异步取消]（asynchronous cancelation）是双方之间的通信协议。一方（同步地）请求取消，但随后不得不等待，直到另一方确认并收尾。它看起来是这样的：

```rust
task.request_cancelation();
// 任务在这里可能仍在运行。
task.join().await;
// 经过必要的等待之后，任务已经结束。
```

与同步取消一样，在以不崩溃、不挂起的方式实现并发程序时，这是相对底层的问题。我知道两个需要异步取消的核心例子。

第一个是 CPU 线程池。想象一下，在处理用户请求的过程中，你把加密某个缓冲区的工作卸载到单独的线程。过了一段时间，你得知必须取消这个请求（也许用户已经离开）。你不能直接抛弃作加密的线程。首先，不把 CPU 周期浪费在无用的工作上是明智的，但更重要的是，底层的#emph[缓冲区]必须继续占用着。如果由于取消请求而释放了它，别的东西就可能重用那块内存，导致数据竞争。

但你也不能直接同步地取消那个线程！它正处于超级优化的 SIMD 循环中间，你真的不想让它在读取每个字节之前都检查取消标志。你想要的是，把缓冲区拆分为大小合理的块，并在每一块之后检查取消状态。但这意味着，请求取消的一方必须等待至少一块的工作！

#aside[
给好奇的人：以非合作的方式取消 CPU 工作，其实还有一点余地，见

#display[#link("https://go.dev/src/runtime/preempt.go")]
]

这里的另一个例子是 `io_uring`。它的形状完全相同：如果向内核提交带有缓冲区的写入，那个缓冲区就必须继续占用着，直到写入完成（而可以取消写入，使它更快地完成）。虽然 `io_uring` 仍然至少是有几分奇异的技术（不过可以说，我们以前的接口才是拜占庭式的），但线程池的例子表明，异步取消现象本身相当平凡。

在编写并发软件时，异步取消一直都会出现。由于它影响代码的整体形状，及早识别它是有用的。反过来，问问自己究竟是否需要异步取消，能不能让同步取消行得通，也是有用的。这在 Rust 中尤其重要，它使同步取消过于容易，而没有为异步取消提供很好的机制。

最后，#dfn[优雅关闭]（graceful shutdown）是处理连接的一种应用程序编程模式。它所处的抽象层次比前两种取消更高。如果在实现 Web 服务，可以这样来实现关闭：停止 `accept` 循环（拒绝新的连接），但继续服务所有现有的连接，直到各自的客户端断开连接。如果配置负载均衡器，把新的连接请求路由到服务的其他实例，这种模式就使你可以作滚动升级，而不中断服务。

额外再说一点，相关的一个想法是#link("https://www.usenix.org/legacy/events/hotos03/tech/full_papers/candea/candea_html/index.html")[只会崩溃的软件]（crash-only software）。取消固然很好，但整个程序可能随时遭到 OOM killer 的 SIGKILL，整台计算机也可能由于断电而重启。可靠的软件必须能处理不优雅的关闭，而不丢失数据。但如果能在断电后幸存，不妨通过给自己发 SIGKILL 来实现#kbd("退出")按钮，这同时简化了实现，并提高了对断电场景的测试覆盖率。

#divider

举几个 TigerBeetle 中的例子，#link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/src/vsr/grid.zig#L589")[`Grid.cancel`] 是异步取消。它接受回调函数，在取消完成时通知调用者。在状态同步期间使用这个 API。当副本判定集群已经远远领先，以至于基于事件的传输行不通，需要作状态传输才能赶上时，它必须取消所有未完成的 grid 读取操作。读取可以由副本的本地磁盘来支持，也可以由透明地从相邻副本获取数据来支持。在第一种情形，不得不等到读取完成。在第二种情形，需要抛弃读取：我们之所以首先要作状态同步，多半#emph[正是]因为远程读取卡住了。

#link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/src/state_machine.zig#L942")[`StateMachine.reset`] 是同步取消的例子。它与 `Grid.cancel` 是同一个流程的一部分，它说明了如果清楚地思考异步取消与同步取消，可以怎样简化代码。归根结底，`StateMachine` 位于 `Grid` 之上，但有一堆中间层（`Forest`、`Tree`、`Compaction`、`Scan` 等等）。天真的做法是，注意到 `Grid` 需要异步取消，并把异步性传播到整个栈。我们的做法则是，直接异步地#emph[只]取消 `Grid`，然后同步地 `reset` 其他一切。

异步取消的另一个例子是 #link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/src/vsr/client.zig#L194-L203")[`Client.shutdown`]。当使用 TigerBeetle 的应用程序“drop” `Client` 对象时，需要释放所有的操作系统资源。我们的客户端也使用 io\_uring，所以必须首先等待所有未完成的系统调用完成。在注释中，我们把它叫做“优雅关闭”，但我认为这是错的，而这就是写下本文的动机。我们在 TigerBeetle 不作优雅关闭：一路都是只会崩溃的。对尾部延迟的容忍（向几个节点请求答案，并选取最快的那个）是更一般的解决办法，因为它不仅处理崩溃故障，还处理#link("https://www.microsoft.com/en-us/research/wp-content/uploads/2017/06/paper-1.pdf")[灰色故障]。在分布式系统中，非常慢的节点看起来与崩溃的节点完全一样。崩溃只是缓慢的一种程度。

#divider

要点：

- 同步取消是控制流运算符
- 异步取消是通信协议
- 优雅关闭是应用层的设计模式
