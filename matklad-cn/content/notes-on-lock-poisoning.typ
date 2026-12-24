#import "../common.typ": *

= 关于锁中毒的笔记 <matklad-notes-on-lock-poisoning>

#note[原文：#link("https://matklad.github.io/2020/12/12/notes-on-lock-poisoning.html")[Notes On Lock Poisoning]，2020 年 12 月 12 日发布。]

Rust 的库团队正在考虑彻底修订 `std::sync` 模块。作为这项工作的一部分，他们发起了一次关于锁中毒的调查。

#link("https://blog.rust-lang.org/2020/12/11/lock-poisoning-survey.html")

本文是对那次调查的扩展答复，没有经过仔细编辑 :-)

== Panic 应当传播

Midori 的错误模型明确区分两类错误：

- 程序中的 bug，例如用 `-92` 作数组下标；
- 程序所处环境中的错误情形（读取不存在的文件）。

在 Rust 中，它们分别对应于 panic 和 Result。重要的是不要把两者混在一起。

我认为，可惜 std 在 sync API 中确实把它们混在了一起。下面的 API 把 panic 转换成可恢复的结果：

- `Mutex::lock`
- `thread::JoinHandle::join`
- `mpsc::Sender::send`

当另一个线程发生 panic 时，这些 API 都返回 `Result`。这导致人们对这些方法使用 `?`，用可恢复的错误处理来应付程序中的 bug。

在我看来，更好的设计是让这些 API 默认 `panic`。有时，同步点恰好也是故障隔离的边界。对于这些特殊情形，可以使用更啰嗦的、返回结果的 `catching_lock`、`catching_join`、`catching_send`。

假如 `std::Mutex` 确实实现了锁中毒，但 `lock` 方法返回 `LockGuard<T>` 而不是 `Result<LockGuard<T>, PoisonError>`，那么我们就不会在 Rust 书的每个互斥锁例子中讨论中毒，也不会考虑改变现状。同时，我们还能保留锁中毒“更安全的”语义。

这里还有一个要考虑的因素。在单线程程序中，panic 的传播是线性的。一个 panic 沿着一串栈帧展开。如果在某个 `Drop` 中发生第二个 panic，结果就是进程中止。

在多线程程序中，栈是树形的。如果三个并行线程中有一个 panic，应当发生什么？我认为，正确的语义是取消它的兄弟线程，然后把 panic 传播给父线程。怎样实现取消，是一个悬而未决的问题。如果有#emph[两个]子线程 panic，就应当传播一对 panic。

== 差一点的 UnwindSafe

与锁中毒密切相关的一个主题是展开安全性：`UnwindSafe` 和 `RefUnwindSafe` trait。我想分享一个有趣的故事，讲这套机制怎样差一点就救了我，但终究没有。

rust-analyzer 通过栈展开来实现取消。用户输入内容、有新代码需要处理之后，我们会设置一个全局标志。语法高亮之类长时间运行的后台任务会读取这个标志，如果已经设置，就带着 `struct Cancelled` 这个载荷 panic。我们使用 `resume_unwind` 而不是 `panic`，以免打印栈回溯。栈展开之后，就可以开始处理新代码了。

这意味着，存放在 `Db` 类型中的 rust-analyzer 数据需要是展开安全的。

有一天，在 Rust 全体大会期间，我随手改着 rust-analyzer 的代码，注意到一个奇怪的编译错误，说 `Db` 没有实现相应的 trait。更糟的是，删除 `target` 目录就修好了这个 bug。这是增量编译不正确的一个实例。

问题源于两点：

- `UnwindSafe` 和 `RefUnwindSafe` 是自动 trait，它们的推断规则很复杂；
- `Db` 类型有一种奇特递归模板（curiously recurring template）结构。

再加上增量编译，某个地方就出了错。

这个编译器 bug 在几个月后得到修正，但在此期间，为了绕过它，我们手工加上了 `impl UnwindSafe for Db`，掩盖了这个 bug。

又过了几个月，我们开始把 chalk 集成到 rust-analyzer 中。当时，除了 rust-analyzer 自身的增量编译之外，chalk 还有自己的一层缓存。所以，我们有类似这样的东西：

```rust
struct Db {
    solver: parking_lot::Mutex<ChalkSolver>,
    ...
}
```

（我们使用 parking\_lot 是为了性能，也是为了让 salsa 和 rust-analyzer 共用互斥锁的实现。）

`std::Mutex` 与 `parking_lot::Mutex` 的区别之一就是锁中毒。这意味着 `std::Mutex` 是展开安全的（因为它只是会中毒），而 `parking_lot::Mutex` 不是。chalk 内部使用了一些 `RefCell`，所以它不是展开安全的。因此，加入 chalk 之后，整个 `Db` 就不再是 `UnwindSafe` 的了。#emph[但是]，由于有那个手工的 `impl UnwindSafe for Db`，我们没有注意到这一点。

这就导致了一个海森堡 bug。如果取消发生在 trait 求解期间，展开就会越过 `ChalkSolver`。由于它没有严格的异常安全保证，这就弄乱了它的内部问题。于是，#emph[下一次] trait 求解查询就会看到非常奇怪的错误，如 chalk 内部的下标越界。

解决办法是：

- 去掉手工的 impl（那时底层的编译器 bug 已经修正）；
- 得到预期的 `Db: !UnwindSafe` 错误；
- 把 `parking_lot::Mutex` 换成 `std::Mutex`，以获得展开安全性；
- 修改对 `.lock` 的调用，以传播取消。

最后一点很有意思，它意味着在这种情形下，我们需要支持可恢复的中毒。我们需要知道另一个线程在操作中途被取消了（所以 chalk 的状态可能不一致）。而且还需要带着#emph[特定的]载荷，即 `Cancelled` 结构体，重新引发 panic。这是因为这种情形并不是 bug。

讨论见 #link("https://old.reddit.com/r/rust/comments/kbnphb/blog_post_notes_on_lock_poisoning/")[/r/rust]。
