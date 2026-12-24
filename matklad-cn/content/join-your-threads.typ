#import "../common.typ": *

= 请 join 你的线程 <matklad-join-your-threads>

#note[原文：#link("https://matklad.github.io/2019/08/23/join-your-threads.html")[Join Your Threads]，2019 年 8 月 23 日发布。]

本文谈谈怎样让多线程程序更健壮。它其实并不限于 Rust，不过我可以借机为自己新写的微型 crate #link("https://crates.io/crates/jod-thread")[jod-thread] 打个广告 :)

假设你用 `std::thread::spawn` 创建了一个崭新的线程，但在程序的任何地方都没有调用 `JoinHandle::join`。这种情况下会出什么问题？提醒一下，`join` 会阻塞，直到句柄所代表的线程成功结束或因 panic 而结束。

#emph[第一]，如果 `main` 函数先结束，另一个线程栈上的某些析构函数就可能不会运行。如果析构函数只是释放内存，那没什么大不了：反正进程退出后操作系统会清理。但是，`Drop` 也可能用来做刷新 IO 缓冲区之类的事，那就比较麻烦了。

#emph[第二]，不 join 线程，可能导致程序中互不相干的部分出人意料地相互干扰，总的说来会使行为更混乱。例如，设想运行一个含有许多测试的测试集。这时，典型的“单例”线程可能在测试过程中越积越多。另一种场景是在处理任务时启动辅助线程。如果不 join 这些线程，所用的资源就可能超过并发任务的数目，使负载更难衡量。说清楚一点：即使#emph[不]调用 `join`，线程也总会在某个时刻结束，不会泄漏什么的。但这个#emph[某个]时刻是非确定的。

#emph[第三]，如果一个线程在森林里 panic 了，而周围没有人听见，它发出声音了吗？`join` 方法返回 `Result`，如果线程发生了 panic，它就是 `Err`。如果不 join 线程，就没有机会对此作出反应。所以，除非当时你正盯着 `stderr`，否则可能根本意识不到出了问题！

#aside[
如果还没读过 #link("https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/")[Notes on Structured Concurrency]，现在就去读！它比本文长得多，但也更具一般性。
]

看来，默认 join 线程是个好主意。然而，#emph[仅仅]调用 `JoinHandle::join` 是不够的：

```rust
let thread = std::thread::spawn(|| {
    /* 有用的工作 */
});

// ...

thread.join().unwrap(); // 传播 panic
```

问题在于，省略号处的代码可能使用 `?`（或其他形式的提前返回），也可能 panic，这两种情况下线程都不会被 join。和往常一样，解决办法是把“清理”操作放进 `Drop` 的 impl。我的 crate #link("https://crates.io/crates/jod-thread")[`jod_thread`] 做的正是这件事！注意，它真的是一个微型 crate，所以不妨考虑自己写一个 #strong[j]oin #strong[o]n #strong[d]rop（drop 时 join）。有价值的不是代码，而是“绝不留下散落的线程”这个模式！

== 看看 C++

和往常一样，把 Rust 与 C++ 作一番对照比较，会很有启发。

在 C++ 中，`std::thread` 有个有意思的特点：除非调用了 `.join`（与 Rust 中的一样）或 `.detach`（意思是“我根本不打算 join 这个线程”），否则它会在析构函数中终止进程。换句话说，C++ 强制你在 join 与分离之间显式地作出选择。为什么？

很容易论证，对 C++ 来说默认分离是错误的选择：如果传给线程的 lambda 用到了父线程栈帧中的值，就很容易导致未定义行为。

或者，如 Scott Meyer 在《#link("https://www.aristeia.com/EMC++.html")[Effective Modern C++]》（如果你对 Rust 和 C++ 都感兴趣，这很可能是最值得读的一本书）的条款 37 中富有诗意的说法：

#aside(kind: "warn")[
例如在 `doWork` 中，`goodVals` 是一个按引用捕获的局部变量。它还在 lambda 内部（经由对 `push_back` 的调用）遭到修改。那么，假设在 lambda 异步运行期间，`conditionsAreSatisfied()` 返回了 `false`。这时，`doWork` 会返回，它的局部变量（包括 `goodVals`）会销毁。它的栈帧会弹出，其所在线程会从 `doWork` 的调用处继续执行。

调用处之后的语句迟早会再调用其他函数，其中至少有一次调用，很可能会用到曾由 `doWork` 的栈帧占据的部分或全部内存。把这样的函数称为 `f`。在 `f` 运行期间，`doWork` 启动的那个 lambda 仍在异步地运行。那个 lambda 可能会在曾经是 `goodVals`、而如今位于 `f` 栈帧之内某处的栈内存上调用 `push_back`。这样的调用会修改曾经是 `goodVals` 的内存，这意味着在 `f` 看来，自己栈帧中的内存内容会自发地改变！想想看，调试#emph[那种东西]该多有趣。
]

这碰巧也是我回答“为什么用 Rust？”时最喜欢的论据之一 :)

至于为什么不把 `join` 作为默认，理由就没那么清楚了。那本书说默认 `join` 会违反直觉，但这多少有点循环论证：它之所以令人意外，恰恰是因为它不是默认行为。

与 C++ 不同，在 Rust 中，隐式分离不会导致未定义行为（如果 lambda 借用了栈上的东西，编译器会直接拒绝这段代码）。我猜，Rust 之所以默认分离，原因就是这种“既然可以，何乐而不为？”。

不过，事情有了转折！C++ 核心指南如今在 #link("http://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines#cp25-prefer-gsljoining_thread-over-stdthread")[CP.25] 中建议始终使用 `gsl::joining_thread`（它会隐式 join）而不是 `std::thread`。接下来的 #link("http://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines#cp26-dont-detach-a-thread")[CP.26] 又建议不要使用 `.detach()` 方法，进一步强调了这一点。理由与本文大致相似：分离的线程使程序更混乱，因为它们给运行时行为增加了多余的自由度。

有意思的是，直到今天为写这一节而重温 C++ 时，我才得知这两条指南！

所以看起来，在这个问题上，C++ 和 Rust 都为线程 API 选错了默认行为。但至少 C++ 有官方指南推荐更好的做法。而 Rust 嘛……好吧，Rust 现在有我的博客文章了 :-)

== 银弹

当然没有！drop 时 join 似乎是更好的默认，但它也带来了自己的问题。最棘手的是死锁：如果你 join 的线程在等待别的东西，你就可能永远等下去。我认为这里没有简单的解决办法：#emph[不] join 线程，固然可以让你忘掉死锁，甚至可能让死锁消失（如果子线程因等待父线程而阻塞），但你手上就会多出一个分离的线程！正确的做法，是把线程安排得总能有序而干净地关闭。理想情况下，正常路径和 panic 路径的关闭方式应当相同。

我想讨论一个有启发性的具体问题，是我在 #link("https://github.com/rust-analyzer/rust-analyzer")[rust-analyzer] 中解决的。它涉及常见的配置：工作线程从通道中消费各项，大致是这样：

```rust
fn frobnicate() {
    let (sender, receiver) = channel();
    let worker = jod_thread::spawn(move || {
        for item in receiver {
            do_work(item);
        }
    });

    // 准备一些工作，并经由 sender 发送
}
```

这里，工作线程的终止条件很简单：通道关闭时就停下。然而问题也就在这里：通道是在线程之前创建的，所以 `sender` 会在 `worker` #emph[之后]才 drop。这就是死锁：`frobnicate` 等着 `worker` 退出，而 `worker` 等着 `frobnicate` 把 `sender` drop 掉！

有一个直截了当的修正：先 drop `sender`！

```rust
fn frobnicate() {
    let (sender, receiver) = channel();
    let worker = jod_thread::spawn(move || {
        for item in receiver {
            do_work(item);
        }
    });

    // 准备一些工作，并经由 sender 发送

    drop(sender);
    drop(worker);
}
```

这个办法虽然显而易见，却有一个相当严重的问题！“准备一些工作……”那一段代码可能因错误处理而提前返回，也可能 panic。两种情形的结果都是死锁。更糟的是，现在死锁只发生在#emph[不正常的]路径上！

有一个优雅但需要技巧的修正。请花一分钟想一想！怎样修改上面的代码片段，才能保证无论 `frobnicate` 以何种方式退出（正常终止、`?`、panic），`worker` 线程都会被 join，而且不会死锁？

答案在这两幅美丽的浮世绘下面 :-)

#caption[凯风快晴]
#pic(image("figures/join-your-threads-red-fuji.jpg", alt: ""))

#caption[山下白雨]
#pic(image("figures/join-your-threads-lightnings.jpg", alt: ""))

首先，我们在这里看到的问题，是一种极为普遍的情形的一个实例。我们有一个 bug，它只有在罕见的错误条件出现时才会显现。从某种意义上说，这是（隐式的）错误处理中的 bug（正如 #link("https://www.usenix.org/conference/osdi14/technical-sessions/presentation/yuan")[92%] 的严重 bug 一样）。解决办法是经典的：

+ 经常人为地触发不正常的路径（“每晚都从备份恢复”）。
+ 确保不存在正常路径与不正常路径之分（“只会崩溃的软件”，crash-only software）。

我们要采用第二种。具体说来，就是把代码安排得让编译器自动先 drop `worker`，而不需要显式的 `drop`。

大概像这样：

```rust
let worker = jod_thread::spawn(move || { ... });
let (sender, receiver) = channel();
```

这里的问题是，worker 内部需要 `receiver`，但把 `let (sender, receiver)` 移到上面，又会使我们回到原点。于是我们改为这样做：

```rust
let worker;
let (sender, receiver) = channel();
worker = jod_thread::spawn(move || { ... });
```

很美，不是吗？也极其隐晦：#link("https://github.com/rust-analyzer/ra_vfs/blob/af1a6ace3d0edf57d62a76321e3e52eeb99d6d4c/src/io.rs#L71-L83")[真实的代码]里带有一大段注释！

默认 join 的第二个大问题是：如果同一个作用域中有许多线程，而其中一个出了错，你其实不仅想#emph[等待]其他线程结束，还想真正地取消它们。可惜，取消线程是出了名的棘手问题，我在#link("https://matklad.github.io/2018/07/24/exceptions-in-structured-concurrency.html")[另一篇文章]中对此作过一些解释。

== 总结

所以，没错，请 join 你的线程，但要提防死锁！注意，大多数时候其实不应当手工启动线程，而应当把任务提交给公用的线程池。这样，物理上的并行就与逻辑上的并发很好地分离开来了。不过，任务一般也应当 join，理由与线程相同。任务还有一个附带的好处：最后 join 线程池本身，就能在一个地方确保没有任务泄漏。

写这篇文章，部分是因为我自己有一次忘了 join 线程 :( 相当尴尬的是，这就发生在我的#link("https://matklad.github.io/2018/03/03/stopping-a-rust-worker.html")[另一篇文章]中。幸好，我现在的同事 #link("https://github.com/stjepang")[Stjepan Glavina] #link("https://github.com/rust-lang/rust/issues/48820")[注意到了]。谢谢你，Stjepan！

讨论见 #link("https://www.reddit.com/r/rust/comments/cummsx/blog_post_join_your_threads/")[r/rust]。
