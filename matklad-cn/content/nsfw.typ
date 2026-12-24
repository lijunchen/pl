#import "../common.typ": *

= 非 Send 的 future 何时到来？ <matklad-nsfw>

#note[原文：#link("https://matklad.github.io/2023/12/10/nsfw.html")[Non-Send Futures When?]，2023 年 12 月 10 日发布。]

自从读了 #display[#link("https://blaz.is/blog/post/lets-pretend-that-task-equals-thread/")[#emph[What If We Pretended That a Task = Thread?]]] 之后，我就一直忍不住想着跨越 `.await` 借用非 `Sync` 数据的事。在本文中，我想再看一眼这个问题。

== Send 与 Sync

作为热身，先温习一下自动 trait #link("https://doc.rust-lang.org/stable/std/marker/trait.Send.html")[`Send`] 和 #link("https://doc.rust-lang.org/stable/std/marker/trait.Sync.html")[`Sync`]。这些 trait 是使无畏并发成为可能的#emph[库]特性，即静态检查的保证：非线程安全的数据结构不会逃离原来的线程。

为什么需要两个 trait，而不是单单一个 `ThreadSafe`？因为线程不安全有两种程度。

有些类型可以从多个线程使用，只要同一时刻只有单个线程使用某个特定的值。这里的一个例子是 `Cell<i32>`。如果两个线程同时拥有对某个 cell 的引用，即 `&Cell<i32>`，就有麻烦了：`Cell` 的读取和写入不是原子的，如果并发地使用，按定义就是 UB。然而，如果两个不同的线程对 `Cell` 有独占的访问，那就没问题：因为访问是独占的，这必然意味着它不是同时的。也就是说，线程 A 可以把 `Cell<i32>` #emph[发送]到另一个线程 B，只要 A 自己失去对这个 cell 的访问。

但也有一些类型，即使同一时刻只有单个线程能访问某个值，从多个线程使用它也是不安全的。这里的一个例子是 `Arc<Cell<i32>>`。不可能安全地把这样的 `Arc` 发送到另一个线程，因为可以用 `.clone` 调用得到 `Arc` 的独立副本，从而实际上由#emph[发送]操作造出了#emph[共享]操作。

但事实证明，单单一个 trait，即 `Send`，就涵盖了这两种情形。关键在于，要在两个线程之间#emph[共享] `Cell<i32>`，就必须#emph[发送] `&Cell<i32>`。所以得到下面的表：

#align(center, table(columns: 2,
  [#emph[`Send`]], [#emph[`!Send`]],
  [`Cell<i32>`], [`&Cell<i32>`],
  [`i32`], [`Arc<Cell<i32>>`],
  [`&i32`], [`&Arc<Cell<i32>>`],
))

如果 `T` 是 `Send`，`&T` 可能是 `Send`，也可能不是。`Sync` trait 就由此而来：`&T: Send` 当且仅当 `T: Sync`。这给出下面的表：

#align(center, table(columns: 3,
  [], [#emph[`Send`]], [#emph[`!Send`]],
  [#emph[`Sync`]], [`i32`], [],
  [#emph[`!Sync`]], [`Cell<i32>`], [`Arc<Cell<i32>>`],
))

最后那个空的单元格是怎么回事？既是 `Sync` 又是 `!Send` 的类型确实相当罕见，我所知道的例子都归结为“底层 API 要求类型不离开线程”。这里的一个例子是标准库的 `MutexGuard`：pthreads #emph[要求]只有最初锁住互斥锁的线程才能解锁它。这不是互斥锁的根本要求：parking lot 的 `MutexGuard` #link("https://github.com/Amanieu/parking_lot/tree/adbad82729d4843a051defb9e9eff38c83e7f289?tab=readme-ov-file#usage")[可以是 `Send`]。

== 线程安全与 async

如你所见，`Send` 和 `Sync` 的基础设施相当复杂。值得吗？绝对值得，因为它带来了更简单的代码。在 Rust 中，可以显式地指明代码库的某些部分是非线程安全的，然后就不必再担心线程，因为如果你#emph[不小心]违反了这条约束，编译器会抓住你的手。

Rust 的力量不在于防御性地使一切都线程安全，而在于能够无畏地使用线程不安全的代码。

而 `async` 似乎不完全具备这种力量。让我们构造一个例子，一块试金石！

先从 `Context` 模式开始，即把一批东西组合为单个结构体，使它们可以作为一个参数在程序中层层传递。这样的 `Context` 对象，作用域通常是特定的操作：`Context` 的最终所有者是某个顶层“main”函数的局部变量，它在各处作为 `&Context` 或 `&mut Context` 传递，通常不存储在任何地方。对 `&Context` 的变体，还习惯加上一些内部可变性，用于缓存之类的东西。现实中的一个例子是 Cargo 的 `Config` 类型：#link("https://github.com/rust-lang/cargo/blob/a092469d46c0d7e8d899dbaebfcddf052f8f435d/src/cargo/util/config/mod.rs#L168")[config/mod.rs\#L168]。

把这个模式提炼出来，得到的是这样的东西：

```rust
#[derive(Default)]
pub struct Context {
  counter: Cell<i32>
}

impl Context {
  fn increment(&self) {
    self.counter.set(self.counter.get() + 1);
  }
}
```

在这里，`counter` 是具有内部可变性的值，例如可以用来跟踪缓存命中率。这个类型可以这样使用：

```rust
fn f(context: &Context) {
  g(context);
  context.increment();
}

fn g(_context: &Context) {
}
```

然而，这段代码的 async 版本却不太行，而且是以微妙的方式：

```rust
async fn f(context: &Context) {
  g(context).await;
  context.increment();
}

async fn g(_context: &Context) {
}
```

你看出问题了吗？令人惊讶的是，连 `rustc` 也看不出来，上面的代码单独能够编译。然而，当我们开始配合 Tokio 的工作窃取运行时来#emph[使用]它时，

```rust
async fn task_main() {
  let context = Context::default();
  f(&context).await;
}

#[tokio::main]
async fn main() {
  tokio::spawn(task_main());
}
```

就会碰到错误：

```
error: future cannot be sent between threads safely

--> src/main.rs:29:18
 |
 | tokio::spawn(task_main());
 |              ^^^^^^^^^^^ future returned by `task_main` is not `Send`
 |

within `Context`, the trait `Sync` is not implemented for `Cell<i32>`.

if you want to do aliasing and mutation between multiple threads,
use `std::sync::RwLock` or `std::sync::atomic::AtomicI32` instead.
```

这里发生了什么？编译 `async fn f` 时，编译器把它的栈帧物化为 Rust 结构体：

```rust
struct FStackFrame<'a> {
  context: &'a Context,
  await_state: usize
}
```

这个结构体包含对 `Context` 类型的引用，于是由 `Context: !Sync` 得出 `&Context: !Send`，再得出 #raw("FStackFrame<'_>: !Send ")。而这最终与 `tokio::spawn` 的签名发生冲突：

```rust
pub fn spawn<F>(future: F) -> JoinHandle<F::Output>
where
    F: Future + Send + 'static, // <- 注意这个 Send
    F::Output: Send + 'static,
```

Tokio 的默认执行器是工作窃取的。它会从不同的线程轮询 future，所以要求 future 是 `Send`。

在我看来，这是相当大的局限，也是与同步 Rust 的一大区别。async Rust 不得不防御性地保持线程安全，而同步的 Rust 可以在方便时自由地使用非线程安全的数据结构。

== 更好的 spawn

这里的一种解决办法是避免使用工作窃取的执行器：

#display[#link("https://maciej.codes/2022-06-09-local-async.html")[#emph[Local Async Executors and Why They Should be the Default]]]

那篇文章正确地找出了罪魁祸首：

#quote(block: true)[
亲爱的读者，我向你指出，这个函数签名：

```rust
pub fn spawn<T>(future: T) -> JoinHandle<T::Output>
where
    T: Future + Send + 'static,
    T::Output: Send + 'static,
```

是一把枪。
]

但至于修正的办法，我认为 Auri（#link("https://blaz.is")[blaz.is]）说对了。修正的办法#emph[不是]去掉 `+ Send` 约束，而是更贴近地仿照 `std::thread::spawn`：

```rust
// std::thread::spawn
pub fn spawn<F, T>(f: F) -> JoinHandle<T>
where
    F: FnOnce() -> T + Send + 'static,
    T: Send + 'static,

// 假想的更好的 async spawn
pub fn spawn<F, Fut>(f: F) -> JoinHandle<Fut::Output>
where
    F: FnOnce() -> Fut + Send + 'static,
    Fut: Future,
    Fut::Output: Send + 'static,
```

让我先解释为什么这行得通，然后解释为什么这行不通。

`Future` 本质上是异步函数的栈帧。原来的 tokio 版本要求所有这样的栈帧都是线程安全的。同步代码中却不是这样：在那里，函数可以自由地把 cell 放在自己的栈上。只有在数据真正发送到另一个线程时，即在 `Chanel::send` 和 `thread::spawn` 中，才会守卫 `Send` 性。特别是，`spawn` 函数对新线程的#emph[栈]只字未提。它只要求用来创建第一个栈帧的数据是 `Send`。

而我们在 async 版本中正是这样做的：它不直接 spawn 一个 future，而是像同步版本那样接受闭包。闭包会移动到不同的执行上下文，所以必须是 `: Send`。闭包在新的上下文中创建的实际 future 可以是任何东西。async 运行时可以自由地从不同的线程轮询这个 future，而不管它是不是 `Sync`。

async 的工作窃取仍然有效，理由与阻塞式的工作窃取有效相同。逻辑上的执行线程可以在物理 CPU 核之间迁移，因为操作系统在切换线程时会恢复执行上下文。任务可以在线程之间迁移，因为 async 运行时在切换任务时会恢复执行上下文。Go 证明了这是可能的：goroutine 在不同的线程之间迁移，但它们可以自由地在栈上使用非线程安全的状态。这种模式显然是可靠的，问题是，能否在 Rust 的类型系统中表达这种根本的可靠性，就像我们对操作系统线程所做到的那样？

这会很棘手，因为 `Send` #emph[今天]绝对意味着“同一个线程”，而不是“同一个执行上下文”。下面是一个会出问题的例子：

```rust
async fn sneaky() {
  thread_local! { static TL: Rc<()> = Rc::new(()); }
  let rc = TL.with(|it| it.clone());
  async {}.await;
  rc.clone();
}
```

如果 `.await` 迁移到另一个线程，就有麻烦了：两个任务可能在同一个线程上开始，然后分道扬镳，却继续敲打同一个非原子的引用计数。

另一个会出问题的例子，是各种要求事情必须在特定的执行线程上发生的操作系统 API，如 `pthread_mutex_unlock`。不过我想，这些 API 脚下踩着的那只乌龟，又是线程局部变量？

能修正它吗？作为纯粹抛砖引玉的提案，让我们用抽象的“执行上下文”来重新定义 `Send` 和 `Sync`，加入 `OsThreadSend` 和 `OsThreadSync`，并把涉及线程局部变量的 API 改为使用 `OsThread` 变体。其他一切似乎都能用？

== 四个问题

我想向更广泛的 async Rust 社区提出四个问题。

+ 这在理论上行得通吗？据我所知，确实行得通，但我不是 async 专家。我是否漏掉了什么？

  理想情况下，我很希望看到短小的、自成一体的试金石例子，能使 `OsThreadSend` 的 Rust 出问题。

+ 在实践中，这是值得研究的重要问题吗？一方面，人们用现在的 async Rust 相当成功。另一方面，这里表达能力的缺口是真实的，而 Rust 作为系统程序设计语言，力求尽量减小这样的缺口。还有一个事实是，今天的失败方式相当讨厌：虽然真正的类型错误在函数 `f` 内部，我们却只在 `main` 中的调用处才得知它。

  编辑：我还在想，如果不再关心 future 是否 `: Send`，是不是就意味着不再需要为 async trait 中的 `Send` 约束提供显式的语法？

+ 假设这个想法确实行得通，而且我们决定足够重视它，要尝试修正，那么是否有向后兼容的路径，可以使它成为现实？

  编辑：澄清一下，我们绝不会真的加入像 `OsThreadSend` 这样的新自动 trait。但可能会有某种侵入性较小的改动，来得到想要的结果。例如，一种更有希望的做法是，公开某种运行时钩子，让 async 运行时切换 TLS，使每个任务都得到线程局部存储的独立副本，就好像任务 = 线程一样。

+ “`!Send` 的 future 与工作窃取互不冲突”是新想法吗？对我来说，那篇 #link("https://blaz.is/blog/post/lets-pretend-that-task-equals-thread/")[2023 年 5 月 22 日的文章]使我第一次得知，future 的状态机中有 `&Cell<i32>`，并不妨碍从不同的操作系统线程轮询它。但其中没有什么特别新的东西，相关的 API 多年前就稳定了。在当初设计 async Rust 时，这个问题是否得到过表述和讨论，还是说这真的是新发现？

#divider

#strong[更新（2023-12-30）：]在 #link("https://rust-lang.zulipchat.com/#narrow/stream/187312-wg-async/topic/Non-.60Sync.60.20borrow.20across.20.60.2Eawait.60.3F")[Zulip] 上对这些想法有一些讨论。看来这个想法并非完全行不通，而且线程局部变量确实是主要的原则性障碍。

我想，对于理想世界（即我们不受向后兼容要求的约束）中的解决办法，我也有了清晰的图景：使线程局部变量的访问成为 unsafe。具体说来：

#emph[第一]，从 `Send` 和 `Sync` 的定义中去掉对操作系统线程的任何提及，改用抽象的并发来定义它们。我对形式化方面不够精通，不能精确地理解这应当包含什么，但我有一块试金石。新的定义应当适用于嵌入式中的中断处理程序。在操作系统和嵌入式编程中，需要处理中断处理程序，即 CPU 为响应硬件中断而运行的代码。CPU 遇到中断时，会保存当前的执行上下文，运行中断，然后恢复原来的上下文。虽然这一切都发生在单个核上，看不到任何操作系统线程，但其限制与线程类似：中断可能在更新引用计数的中途到来。换句话说：`Sync` 应当是 `core` 的 trait。现在它定义在 `core` 中，但其定义提到了操作系统线程，而 `no_std` 对这个概念是不可知的！

#emph[第二]，把 `thread_local!` 宏替换为（unsafe 的）static 上的 `#[thread_local]` 属性。人们使用线程局部变量有两个原因：

- 实现真正快速的并发数据结构（例如，全局分配器或 async 运行时），
- 作为编程的捷径，以避免到处传递 `Context` 参数。

`thread_local!` 宏主要针对第二种用例：在很长一段时间内，它甚至不是零成本的抽象，因而不可能用 Rust 实现快速的分配器！但是，既然这种模式在软件中很罕见（而在使用了它的地方，又需要花好几年的重构来去掉它，rustc 在语法分析会话中使用线程局部变量就是如此），我认为可以说 Rust 干脆不以安全的方式支持它，就像不支持可变的 static 一样。

`#[thread_local]` static 的安全契约，会比 `static mut` 的契约更严格：用户还必须确保，不会在相应线程的生命周期结束之后使用这个值。
