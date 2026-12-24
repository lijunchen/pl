#import "../common.typ": *

= Zig 的 Io.Threaded 很巧妙 <matklad-neat-io-threaded>

#note[原文：#link("https://matklad.github.io/2026/08/06/neat-io-threaded.html")[Zig's Io.Threaded is Neat]，2026 年 8 月 6 日发布。]

#link("https://codeberg.org/ziglang/zig/src/commit/16b42da3fd359bf5ae602aa0153e3ec1d6d14822/lib/std/Io/Threaded.zig")[std.Io.Threaded] 是 Zig 新的 `Io` 接口的实现之一，它使并发成为可能。它是乏味的“只用线程”的实现。不过，我个人觉得它很巧妙：它做了一件#link("https://github.com/matklad/jthread-rs#jthread")[我多年来一直想做的]怪异的事，据我所知，没有其他人把它做得妥当，而它实现得比我原以为可能的更好。

`Io.Threaded` 使用阻塞的系统调用，并且完全支持取消。

== 并发与并行

引用 #link("https://www.tedinski.com/2018/10/16/concurrency-vs-parallelism.html")[\@tedinski] 的话，

- 并发是关于处理（异步的、非确定性的）事件。
- 并行是关于使用硬件资源来同时做更多的事。

我认为这个定义是正确的，但没有直接提供有用的直觉。并发与状态转换器是同一样东西？是的，显然如此，但这对怎样编写程序没有多少启发。

就直觉而言，我喜欢下面两块试金石。#emph[第一]，并行是确定性的，或者说是“声明式的”：

```rust
use rayon::prelude::*;
fn sum_of_squares(input: &[i32]) -> i32 {
    input.par_iter()
         .map(|i| i * i)
         .sum()
}
```

你描述怎样把问题拆分为独立的分区，并实现一次处理一个分区的函数。由平台来验证划分是正确的（没有竞争），处理所有分区，并在完成之后交回控制。

#emph[第二]，并发总是涉及取消。每当有两个异步计算同时发生，总会有这样一个时刻：其中一个计算意识到第二个计算不再必要，必须主动地取消它。一般说来，不可能只是等到另一个计算完成：之所以首先想取消它，往往恰恰是因为得知它#emph[不能]完成（例如，它在等待一条永远不会收到的消息）。

而这就是下面这种做法的问题

== 只用线程

嗯，还有更多问题，其中最主要的是，虽然你完全#emph[可以]生成许多线程，但这往往需要改变整个系统的配置，对大多数应用程序来说行不通。但缺少取消，确实迟早会使你撞墙。问题在于系统调用。在任何循环的代码中，都很容易写出这样的东西：

```zig
while (true) {
    if (is_canceled()) return error.Canceled; /// 很容易！
    ...
}
```

但如果线程在内核中阻塞于系统调用，程序设计语言的 API 一般不提供任何解除阻塞的方法：

```zig
const read_size = try read(fd, buffer); // ???
```

如果可以只使用标准的操作系统线程和阻塞的 API，避开 io\_uring 之类的闪亮新玩意，却仍能可靠地取消任何工作，岂不是很酷？这正是 Zig 的 `std.Io.Threaded` 所提供的。

== SIGIO

它在 POSIX 上的工作方式有点邪门。原来，内核其实提供了一种绕弯的方法来取消阻塞的系统调用，那就是信号。当线程阻塞在内核中，并且有信号递送给该线程时，就会唤醒线程，系统调用会返回 `EINTR`。在这种情形，惯例是直接#link("https://github.com/rust-lang/rust/blob/f73951df0a5566d94d13b7954acd9f4ab1fa3734/library/alloc/src/io/copy/generic.rs#L240-L244")[循环重试系统调用]，但并非必须如此。

信号本身不是取消机制：给线程发信号，天生就有竞争，信号可能在相关的系统调用开始之前，或在它完成之后递送。反过来，系统调用也可能遭到与取消无关的信号的中断。

真正的协议是，执行取消的线程在共享内存中设置标志来请求取消，然后在循环中向受取消者发信号，直到取消得到确认（共享内存中的标志取另一个值）。从系统调用收到 `EINTR` 时，可能遭到取消的线程检查标志的值，然后要么重试系统调用，要么确认取消并开始展开。这个协议的两半，分别见 #display[#link("https://codeberg.org/ziglang/zig/src/commit/16b42da3fd359bf5ae602aa0153e3ec1d6d14822/lib/std/Io/Threaded.zig#L1266")[`signalCanceledSyscall`]]和（例如）#link("https://codeberg.org/ziglang/zig/src/commit/16b42da3fd359bf5ae602aa0153e3ec1d6d14822/lib/std/Io/Threaded.zig#L10000-L10014")[`fileReadPositionalPosix`]#display[。]

在用户一侧，取消请求物化为 `error.Canceled`。作为一项特性，错误管理是取消、#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[分支和报告]的组合，而 Zig 实现了前两者。取消不是错误，#emph[不是]因为它是#link("https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2019/p1677r2.pdf")[意外之喜式的成功]，而是因为反过来，错误是取消加上载荷。

在 Windows 上，有直接得多的 #display[`NtCancelSynchronousIoFile`]我喜欢这个名字！总的来说，有了 fiber、IO 完成端口、Job 对象，再加上这个，NT 的并发方案似乎比 Unix 考虑得更周到。

== 先前的工作

Java 中有看起来类似的线程中断机制。关键在于，它不支持中断系统调用：`IOException` 和 `InterruptedException` 都是受检的，而且互不相关，这意味着作 IO 的函数不可中断。在 Zig 中，reader 和 writer 接口完全把错误的类型抹去，因此支持取消，不过除了通常的#link("https://www.youtube.com/watch?v=f30PceqQWko")[别忘了 flush] 之外，这还需要格外小心，才能正确处理。

`pthread_cancel` 实现了类似的信号加标志的机制。然而，它没有与语言层面的取消（`try`、`defer`）集成，这使得取消之后的清理既累赘又缓慢。更一般地说，关于并发的许多焦虑，源于它恰好落入内核、运行时与语言之间的模糊地带。CPU 上几乎没有并发（中断除外），它是由多方共同制造的错觉。语言通常更有能力处理这个问题，但传统上，是由内核和 libc 来处理的，这对语言设计有不利的影响。

`pthread_cancel` 的另一个问题是，它会拆除整个线程，如果线程很便宜，这倒没什么。然而，创建线程仍然很慢，而系统所配置的线程数上限通常很低，所以把操作系统线程放入池中通常是好主意。Zig 的 `Io` 巧妙地解决了这个问题，在接口层面把“可以并发运行”与“必须并发运行”分开：

#display[#link("https://kristoff.it/blog/asynchrony-is-not-concurrency/")]

这达到了与 #link("https://en.cppreference.com/cpp/thread/async#Launch_policies")[`std::launch` `policy`] 类似的效果（如果你手边有《Effective Modern C++》，见条款 36）。通过给发生的事命名（`io.async` 与 `io.concurrent`），Zig 使人更容易理解真正发生了什么，也得到了更精确的签名（`concurrent` 总是可能失败，`async` 从不失败）。当然，`concurrent` 由线程池来支持，只有在池用完时才回退到生成新的线程。
