#import "../common.typ": *

= 正确地测试并发数据结构 <matklad-properly-testing-concurrent-data-structures>

#note[原文：#link("https://matklad.github.io/2024/07/05/properly-testing-concurrent-data-structures.html")[Properly Testing Concurrent Data Structures]，2024 年 7 月 5 日发布。]

有一个引人入胜的 Rust 库 #link("https://github.com/tokio-rs/loom")[loom]，可以用来彻底地测试无锁数据结构。我一直想学习它的工作原理。现在仍然想！但最近我偶然实现了一个小玩具，我想其中包含了 loom 的一些想法，似乎值得写一写。这里的目标不是教你在实践中应当使用什么（如果需要的是那个，请去读 loom 的文档），而是从第一性原理推导出几个巧妙的想法。

== 一、二、三、二

照例，我们需要尽可能简单的模型程序来摆弄。我们使用的例子来自#link("https://stevana.github.io/the_sad_state_of_property-based_testing_libraries.html")[这篇出色的文章]。请看，一个朴实的（而且有问题的）并发计数器：

```rust
use std::sync::atomic::{
  AtomicU32,
  Ordering::SeqCst,
};

#[derive(Default)]
pub struct Counter {
  value: AtomicU32,
}

impl Counter {
  pub fn increment(&self) {
    let value = self.value.load(SeqCst);
    self.value.store(value + 1, SeqCst);
  }

  pub fn get(&self) -> u32 {
    self.value.load(SeqCst)
  }
}
```

这里的 bug 很显然：递增不是原子的。但为了暴露它，我们能写出的最好的测试是什么？

== 平凡的测试

想到的最简单的办法，就是从多个线程不断敲打同一个计数器，并在最后检查结果；

```rust
#[test]
fn threaded_test() {
  let counter = Counter::default();

  let thread_count = 100;
  let increment_count = 100;

  std::thread::scope(|scope| {
    for _ in 0..thread_count {
      scope.spawn(|| {
        for _ in 0..increment_count {
          counter.increment()
        }
      });
    }
  });

  assert_eq!(counter.get(), thread_count * increment_count);
}
```

它成功地失败了：

```
thread 'counter::trivial' panicked:
assertion `left == right` failed
  left: 9598
 right: 10000
```

但我不会说这个测试令人满意：它非常依赖于时机，所以不能确定性地重现它，也就不能调试它。也不能把它最小化：如果减少线程和递增的数目，测试很可能会侥幸通过！

== 基于性质的测试

当然，这里很想应用基于性质的测试！这个问题#emph[几乎]合适：有易于生成的输入（分散在几个线程上的递增序列）、可供检查的好性质（并发递增的结果与顺序执行的结果相同），以及最小化测试的愿望。

但是，究竟怎样把线程接入基于性质的测试？

基于性质的测试非常适合测试状态机。可以让状态机经过一系列的步骤，在每一步，由测试选取任意的下一个动作来应用于状态：

```rust
#[test]
fn state_machine_test() {
  arbtest::arbtest(|rng| {
    // 这就是我们的状态机！
    let mut state: i32 = 0;

    // 至多运行 100 步。
    let step_count: usize = rng.int_in_range(0..=100)?;

    for _ in 0..step_count {
      // 在每一步，抛一枚硬币，
      // 要么递增，要么递减。
      match *rng.choose(&["inc", "dec"])? {
        "inc" => state += 1,
        "dec" => state -= 1,
        _ => unreachable!(),
      }
    }
    Ok(())
  });
}
```

#emph[感觉上]，应当能在这里应用同样的技术。在每次迭代中，随机选取一个线程，让它走一步。如果可以手工地单步执行线程，应当很容易把一个线程安插到另一个线程的读取和写入之间。

但我们不能单步执行线程！或者说，能吗？

== 简单的插桩

好吧，弄假直到成真！来看看有 bug 的递增方法：

```rust
pub fn increment(&self) {
  let value = self.value.load(SeqCst);
  self.value.store(value + 1, SeqCst);
}
```

理想情况下，我们很希望能以某种方式在原子操作之间“暂停”线程。就像这样：

```rust
pub fn increment(&self) {
  pause();
  let value = self.value.load(SeqCst);
  pause();
  self.value.store(value + 1, SeqCst);
  pause();
}

fn pause() {
    // ¯\_(ツ)_/¯
}
```

那么，先来实现我们自己的 `AtomicU32` 包装，其中包含对 pause 的调用。

```rust
use std::sync::atomic::Ordering;

struct AtomicU32 {
  inner: std::sync::atomic::AtomicU32,
}

impl AtomicU32 {
  pub fn load(&self, ordering: Ordering) -> u32 {
    pause();
    let result = self.inner.load(ordering);
    pause();
    result
  }

  pub fn store(&self, value: u32, ordering: Ordering) {
    pause();
    self.inner.store(value, ordering);
    pause();
  }
}

fn pause() {
  // 还是没主意 :(
}
```

== 受控线程的 API

出色的 API 设计有一条规则：先实现 API 的单个#emph[用户]，以理解 API 应当给人什么#emph[感觉]，然后才着手实际的实现。

所以，本着弄假的精神，让我们直接用这些可暂停的、受控的线程来写基于性质的测试，尽管我们仍然不知道怎样真正地实现暂停。

先创建一个计数器和两个受控线程。我们多半想把计数器的引用传给每个线程：

```rust
let counter = Counter::default();
let t1 = managed_thread::spawn(&counter);
let t2 = managed_thread::spawn(&counter);
```

现在，我们想单步执行这些线程：

```rust
while !rng.is_empty() {
  let coin_flip: bool = rng.arbitrary()?;
  if t1.is_paused() {
    if coin_flip {
      t1.unpause();
    }
  }
  if t2.is_paused() {
    if coin_flip {
      t2.unpause();
    }
  }
}
```

或者，稍微重构一下，从语义上压缩：

```rust
let counter = Counter::default();
let t1 = managed_thread::spawn(&counter);
let t2 = managed_thread::spawn(&counter);
let threads = [t1, t2];

while !rng.is_empty() {
  for t in &mut threads {
    if t.is_paused() && rng.arbitrary()? {
      t.unpause()
    }
  }
}
```

也就是说，在状态机的每一步，我们遍历所有线程，并让其中随机的一部分继续运行。

但除了暂停和继续之外，我们还需要线程真正地#emph[做]一些事，即递增计数器。一种想法是仿照 `std::spawn` 的 API，传入闭包：

```rust
let t1 = managed_thread::spawn({
  let counter = &counter;
  move || {
    for _ in 0..100 {
      counter.increment();
    }
  }
});
```

但由于这些是受控线程，而我们想从测试中控制它们，不妨一路走到底，让控制线程能够改变在受控线程中运行的代码。也就是说，我们启动受控线程时不带“main”函数，并提供 API，以在这个默认静止的线程的上下文中执行任意的闭包（有人想到#link("https://joearms.github.io/published/2013-11-21-My-favorite-erlang-program.html")[通用服务器]吗？）：

```rust
let counter = Counter::default();

// 我们传入状态 &counter，但除此之外线程是静止的。
let t = managed_thread::spawn(&counter);

// 但可以手工地戳它一下：
t.submit(|thread_state: &Counter| thread_state.increment());
t.submit(|thread_state: &Counter| thread_state.increment());
```

把一切放在一起，就得到了一个好看的性质测试：

```rust
#[cfg(test)]
use managed_thread::AtomicU32;
#[cfg(not(test))]
use std::sync::atomic::AtomicU32;

#[derive(Default)]
pub struct Counter {
  value: AtomicU32,
}

impl Counter {
  // ...
}

#[test]
fn test_counter() {
  arbtest::arbtest(|rng| {
    // 我们的“被测并发系统”。
    let counter = Counter::default();

    // 用来与结果比较的顺序模型。
    let counter_model: u32 = 0;

    // 两个受控线程，我们会手工地
    // 单步执行它们。
    let t1 = managed_thread::spawn(&counter);
    let t2 = managed_thread::spawn(&counter);
    let threads = [t1, t2];

    // 测试的主体：在循环中抛硬币，
    // 并推进其中一个线程。
    while !rng.is_empty() {
      for t in &mut [t1, t2] {
        if rng.arbitrary() {
          if t.is_paused() {
            t.unpause()
          } else {
            // 标准的“模型等价”性质：
            // 对系统及其模型应用同构的动作。
            t.submit(|c| c.increment());
            counter_model += 1;
          }
        }
      }
    }

    for t in threads {
      t.join();
    }

    assert_eq!(counter_model, counter.get());

    Ok(())
  });
}
```

现在，要是能让这个 API 运作起来就好了……记住，我们的 `pause` 实现还是一个耸肩的表情！

到了这时，你可能对我这种假装不知道答案的修辞手法极其恼火。不必恼火：第一次写这段代码时，我走的恰好就是这些步骤。我意识到自己需要“会暂停的 `AtomicU32`”，就做了（带有虚设的 pause 调用），然后把玩我#emph[想要]的 API，最后大致停在这里，还不知道怎样使它运作，甚至不知道究竟是否可能。

嗯，老实说，这里还是有一点预先的知识。我不认为能避免启动真正的线程，除非用内联汇编做出真正邪门的事。当#emph[某样东西]调用 `pause()` 函数，而我们希望它保持暂停直到另行通知时，这就必须发生在一个维护着自己的栈、与测试的栈相分离的线程中。而既然要启动线程，不妨启动有作用域的线程，这样就可以自由地借用栈上的局部数据。而要启动有作用域的线程，需要一个 #link("https://doc.rust-lang.org/stable/std/thread/struct.Scope.html")[`Scope`] 参数。所以在实际中，这里还需要多一层缩进：

```rust
    std::thread::scope(|scope| {
      let t1 = managed_thread::spawn(scope, &counter);
      let t2 = managed_thread::spawn(scope, &counter);
      let threads = [t1, t2];
      while !rng.is_empty() {
        for t in &mut [t1, t2] {
          // ...
        }
      }
    });
```

== 受控线程的实现

现在到了有趣的部分：我们究竟要怎样使暂停和继续运作起来？首先，主线程（`t.unpause()`）与受控线程（`pause()`）之间显然需要某种通信。而且，由于我们不想为了传递某种只供测试用的上下文而改变 `Counter` 的 API，就需要把上下文偷偷带进去。所以就用 `thread_local!` 了。而这个上下文会在两个线程之间共享，所以必须包装在 `Arc` 中。

```rust
struct SharedContext {
  // 🤷
}

thread_local! {
  static INSTANCE: RefCell<Option<Arc<SharedContext>>> =
    RefCell::new(None);
}

impl SharedContext {
  fn set(ctx: Arc<SharedContext>) {
    INSTANCE.with(|it| *it.borrow_mut() = Some(ctx));
  }

  fn get() -> Option<Arc<SharedContext>> {
    INSTANCE.with(|it| it.borrow().clone())
  }
}
```

照例，使用 `thread_local!` 或 `lazy_static!` 时，立即把它包装到类型更好的访问函数中会很方便。而且，既然这里反正要用 `Arc`，就可以通过克隆 `Arc` 来方便地逃离 `thread_local` 的 `with`。

于是，现在终于可以实现全局的 `pause` 函数了（或者至少可以把皮球再往前踢一点）：

```rust
fn pause() {
  if let Some(ctx) = SharedContext::get() {
    ctx.pause()
  }
}

impl SharedContext {
  fn pause(&self) {
    // 😕
  }
}
```

好，接下来怎么办？我们需要以某种方式协调控制线程与受控线程。还需要某种通知机制，使受控线程知道何时可以继续。这里最蛮力的解决办法，是一把保护某个状态的互斥锁，加上一个条件变量。互斥锁守护两个线程都可以操作的状态。条件变量可以用来通知改变。

```rust
struct SharedContext {
  state: Mutex<State>,
  cv: Condvar,
}

struct State {
  // 🤡
}
```

好吧，看来我的表情符号要用完了。不再有更多层的间接或基础设施了，需要写一些真正做到暂停的代码。那么，假设 state 跟踪的就是受控线程的状态，它可以是运行中，也可以是已暂停：

```rust
#[derive(PartialEq, Eq, Default)]
enum State {
  #[default]
  Running,
  Paused,
}
```

于是，pause 函数的逻辑就是：把状态从 `Running` 翻转为 `Paused`，通知控制线程我们已经 `Paused`，并等待，直到控制线程把我们的状态翻转回 `Running`：

```rust
impl SharedContext {
  fn pause(&self) {
    let mut guard = self.state.lock().unwrap();
    assert_eq!(*guard, State::Running);
    *guard = State::Paused;
    self.cv.notify_all();
    while *guard == State::Paused {
      guard = self.cv.wait(guard).unwrap();
    }
    assert_eq!(*guard, State::Running);
  }
}
```

题外话：Rust 的条件变量 API 很优美。条件变量很棘手，直到看见 Rust 函数的签名，我才真正理解了它们。注意，`wait` 函数#emph[取走]互斥锁的守卫作为参数，并返回互斥锁的守卫。这能防止逻辑上的竞争，并引导你采用使用条件变量的标准模式：

首先，锁住共享状态的互斥锁。然后，查看状态是不是所需要的。如果是，很好，做想做的事，然后解锁互斥锁。如果不是，那么，#emph[在仍然持有互斥锁的情况下]，对条件变量作#emph[等待]。这意味着互斥锁会解锁，其他线程就有机会改变共享的状态。当它们确实改变了状态并通知条件变量时，你的线程醒来，并重新得到锁住的互斥锁（但现在状态已经不同）。由于有可能虚假唤醒，需要重新检查状态，并准备好再次循环回到等待。

自然，有一个辅助函数把整个模式封装了起来：

```rust
impl SharedContext {
  fn pause(&self) {
    let mut guard = self.state.lock().unwrap();
    assert_eq!(*guard, State::Running);
    *guard = State::Paused;
    self.cv.notify_all();
    guard = self
      .cv
      .wait_while(guard, |state| *state == State::Paused)
      .unwrap();
    assert_eq!(*guard, State::Running)
  }
}
```

好，这其实看起来像是 `pause` 的合理实现了。接着来看 `managed_thread::spawn`：

```rust
fn spawn<'scope, T: 'scope + Send>(
  scope: &Scope<'scope, '_>,
  state: T,
) {
  // ? ? ?? ??? ?????
}
```

这里需要发生一堆事情：

- 如前所述，我们会启动一个（有作用域的）线程，所以需要带有三个生命周期的 `scope` 参数。我不知道它是怎么工作的，这里只是照着文档来写！
- 我们会返回某种句柄，可以用它来暂停和继续受控线程。这个句柄会以同一个 `'scope` 生命周期为参数，因为它会持有真正的 join 句柄。
- 我们会把泛型的状态传给新的线程，而这个状态必须是 `Send`，并以与有作用域的线程相同的生命周期为界。
- 在内部，我们肯定会启动一个线程，并需要在那个线程上设置线程局部变量 `INSTANCE`。
- 而且，把对那个 `SharedContext` 的引用塞进所返回的句柄，其实是个好主意。

换句话说，就是一堆事情。动手吧：

```rust
struct ManagedHandle<'scope> {
  inner: std::thread::ScopedJoinHandle<'scope, ()>,
  ctx: Arc<SharedContext>,
}

fn spawn<'scope, T: 'scope + Send>(
  scope: &'scope Scope<'scope, '_>,
  state: T,
) -> ManagedHandle<'scope> {
  let ctx: Arc<SharedContext> = Default::default();
  let inner = scope.spawn({
    let ctx = Arc::clone(&ctx);
    move || {
      SharedContext::set(ctx);
      drop(state); // TODO: ¿
    }
  });
  ManagedHandle { inner, ctx }
}
```

我们启动的函数基本上什么也不做，看起来很可疑。以后再修正！先来试着实现 `is_paused` 和 `unpause`！它们应当比较直截了当。对 `is_paused`，只需锁住互斥锁并检查状态：

```rust
impl ManagedHandle<'_> {
  pub fn is_paused(&self,) -> bool {
    let guard = self.ctx.state.lock().unwrap();
    *guard == State::Paused
  }
}
```

对 `unpause`，还应当把状态翻转回 `Running`，并通知另一个线程：

```rust
impl ManagedHandle<'_> {
  pub fn unpause(&self) {
    let mut guard = self.ctx.state.lock().unwrap();
    assert_eq!(*guard, State::Paused);
    *guard = State::Running;
    self.ctx.cv.notify_all();
  }
}
```

但我想这不太正确。你能看出为什么吗？

按照这种实现，在 `unpause` 之后，控制线程与受控线程会并发地运行。而这可能导致不确定性，正是我们在这里试图避免的问题！特别是，如果在对线程作 `unpause` 之后#emph[立即]调用 `is_paused`，你很可能会得到 `false`，因为另一个线程仍在运行。但它也可能碰到#emph[下一个] `pause` 调用，所以，取决于时机，你也可能得到 `true`。

我们想要的，其实是完全消除一切不受控的并发。这意味着，在任何给定的时刻，都应当只有一个线程（控制线程或受控线程）在运行。所以，`unpause` 的正确语义是，解除受控线程的阻塞，然后阻塞控制线程，直到受控线程碰到下一次暂停！

```rust
impl ManagedHandle<'_> {
  pub fn unpause(&self) {
    let mut guard = self.ctx.state.lock().unwrap();
    assert_eq!(*guard, State::Paused);
    *guard = State::Running;
    self.ctx.cv.notify_all();
    guard = self
      .ctx
      .cv
      .wait_while(guard, |state| *state == State::Running)
      .unwrap();
  }
}
```

到这里，我们可以启动受控线程，暂停它并让它继续。但现在它什么也不做。下一步是实现那个想法：控制线程可以直接把任意的闭包发送给受控线程，让它做些事情：

```rust
impl<'scope> ManagedHandle<'scope> {
  pub fn submit<F: FnSomething>(&self, f: F)
}
```

让我们弄清楚这个 `FnSomething` 约束！我们会把这个 `f` 扔到受控线程，并在那里运行一次，所以它是 `FnOnce`。它要跨越线程边界，所以需要 `+ Send`。而且，因为我们使用有作用域的线程，它#emph[不]必是 `'static`，只要 `'scope` 就够了。此外，在那个受控线程中，`f` 会独占地访问线程的状态 `T`。所以有：

```rust
impl<'scope> ManagedHandle<'scope> {
  pub fn submit<F: FnOnce(&mut T) + Send + 'scope>(self, f: F)
}
```

实现它有点棘手。首先，需要某种通道来真正地移动函数。然后，与 `unpause` 的逻辑类似，需要同步来确保在受控线程开始运行 `f` 并碰到一次暂停（或者可能完成 `f`）之前，控制线程不会恢复运行。我们还需要一个新的状态 `Ready`，因为现在受控线程可能阻塞的原因有两种：它可能在等待 `unpause` 事件，也可能在等待下一个要执行的 `f`。新的代码如下：

#listing(highlight: "3-4,9,12,20-21,27-34,42-50")[
```rust
#[derive(Default)]
enum State {
  #[default]
  Ready,
  Running,
  Paused,
}

struct ManagedHandle<'scope, T> {
  inner: std::thread::ScopedJoinHandle<'scope, ()>,
  ctx: Arc<SharedContext>,
  sender: mpsc::Sender<Box<dyn FnOnce(&mut T) + 'scope + Send>>,
}

pub fn spawn<'scope, T: 'scope + Send>(
  scope: &'scope Scope<'scope, '_>,
  mut state: T,
) -> ManagedHandle<'scope, T> {
  let ctx: Arc<SharedContext> = Default::default();
  let (sender, receiver) =
    mpsc::channel::<Box<dyn FnOnce(&mut T) + 'scope + Send>>();
  let inner = scope.spawn({
    let ctx = Arc::clone(&ctx);
    move || {
      SharedContext::set(Arc::clone(&ctx));

      for f in receiver {
        f(&mut state);

        let mut guard = ctx.state.lock().unwrap();
        assert_eq!(*guard, State::Running);
        *guard = State::Ready;
        ctx.cv.notify_all()
      }
    }
  });
  ManagedHandle { inner, ctx, sender }
}

impl<'scope, T> ManagedHandle<'scope, T> {
  pub fn submit<F: FnOnce(&mut T) + Send + 'scope>(&self, f: F) {
    let mut guard = self.ctx.state.lock().unwrap();
    assert_eq!(*guard, State::Ready);
    *guard = State::Running;
    self.sender.send(Box::new(f)).unwrap();
    guard = self
      .ctx
      .cv
      .wait_while(guard, |state| *state == State::Running)
      .unwrap();
  }
}
```
]

拼图的最后一小块是 `join` 函数。它#emph[几乎]是标准的！首先关闭通道的我们这一侧。这对另一个线程来说是自然的停止信号，所以它会退出。这又使我们可以对它作 join。这里的小麻烦是，在我们试图 join 时，线程可能处于暂停状态，所以需要事先让它继续：

```rust
impl<'scope, T> ManagedHandle<'scope, T> {
  pub fn join(self) {
    while self.is_paused() {
      self.unpause();
    }
    drop(self.sender);
    self.inner.join().unwrap();
  }
}
```

就是这样！把一切放在一起！

辅助库 `managed_thread.rs`：

```rust
use std::{
  cell::RefCell,
  sync::{atomic::Ordering, mpsc, Arc, Condvar, Mutex},
  thread::Scope,
};

#[derive(Default)]
pub struct AtomicU32 {
  inner: std::sync::atomic::AtomicU32,
}

impl AtomicU32 {
  pub fn load(&self, ordering: Ordering) -> u32 {
    pause();
    let result = self.inner.load(ordering);
    pause();
    result
  }

  pub fn store(&self, value: u32, ordering: Ordering) {
    pause();
    self.inner.store(value, ordering);
    pause();
  }
}

fn pause() {
  if let Some(ctx) = SharedContext::get() {
    ctx.pause()
  }
}

#[derive(Default)]
struct SharedContext {
  state: Mutex<State>,
  cv: Condvar,
}

#[derive(Default, PartialEq, Eq, Debug)]
enum State {
  #[default]
  Ready,
  Running,
  Paused,
}

thread_local! {
  static INSTANCE: RefCell<Option<Arc<SharedContext>>> =
    RefCell::new(None);
}

impl SharedContext {
  fn set(ctx: Arc<SharedContext>) {
    INSTANCE.with(|it| *it.borrow_mut() = Some(ctx));
  }

  fn get() -> Option<Arc<SharedContext>> {
    INSTANCE.with(|it| it.borrow().clone())
  }

  fn pause(&self) {
    let mut guard = self.state.lock().unwrap();
    assert_eq!(*guard, State::Running);
    *guard = State::Paused;
    self.cv.notify_all();
    guard = self
      .cv
      .wait_while(guard, |state| *state == State::Paused)
      .unwrap();
    assert_eq!(*guard, State::Running)
  }
}

pub struct ManagedHandle<'scope, T> {
  inner: std::thread::ScopedJoinHandle<'scope, ()>,
  sender: mpsc::Sender<Box<dyn FnOnce(&mut T) + 'scope + Send>>,
  ctx: Arc<SharedContext>,
}

pub fn spawn<'scope, T: 'scope + Send>(
  scope: &'scope Scope<'scope, '_>,
  mut state: T,
) -> ManagedHandle<'scope, T> {
  let ctx: Arc<SharedContext> = Default::default();
  let (sender, receiver) =
    mpsc::channel::<Box<dyn FnOnce(&mut T) + 'scope + Send>>();
  let inner = scope.spawn({
    let ctx = Arc::clone(&ctx);
    move || {
      SharedContext::set(Arc::clone(&ctx));
      for f in receiver {
        f(&mut state);
        let mut guard = ctx.state.lock().unwrap();
        assert_eq!(*guard, State::Running);
        *guard = State::Ready;
        ctx.cv.notify_all()
      }
    }
  });
  ManagedHandle { inner, ctx, sender }
}

impl<'scope, T> ManagedHandle<'scope, T> {
  pub fn is_paused(&self) -> bool {
    let guard = self.ctx.state.lock().unwrap();
    *guard == State::Paused
  }

  pub fn unpause(&self) {
    let mut guard = self.ctx.state.lock().unwrap();
    assert_eq!(*guard, State::Paused);
    *guard = State::Running;
    self.ctx.cv.notify_all();
    guard = self
      .ctx
      .cv
      .wait_while(guard, |state| *state == State::Running)
      .unwrap();
  }

  pub fn submit<F: FnOnce(&mut T) + Send + 'scope>(&self, f: F) {
    let mut guard = self.ctx.state.lock().unwrap();
    assert_eq!(*guard, State::Ready);
    *guard = State::Running;
    self.sender.send(Box::new(f)).unwrap();
    guard = self
      .ctx
      .cv
      .wait_while(guard, |state| *state == State::Running)
      .unwrap();
  }

  pub fn join(self) {
    while self.is_paused() {
      self.unpause();
    }
    drop(self.sender);
    self.inner.join().unwrap();
  }
}
```

被测系统，不那么原子的计数器：

```rust
use std::sync::atomic::Ordering::SeqCst;

#[cfg(test)]
use managed_thread::AtomicU32;
#[cfg(not(test))]
use std::sync::atomic::AtomicU32;

#[derive(Default)]
pub struct Counter {
  value: AtomicU32,
}

impl Counter {
  pub fn increment(&self) {
    let value = self.value.load(SeqCst);
    self.value.store(value + 1, SeqCst);
  }

  pub fn get(&self) -> u32 {
    self.value.load(SeqCst)
  }
}
```

以及测试本身：

```rust
#[test]
fn test_counter() {
  arbtest::arbtest(|rng| {
    eprintln!("begin trace");
    let counter = Counter::default();
    let mut counter_model: u32 = 0;

    std::thread::scope(|scope| {
      let t1 = managed_thread::spawn(scope, &counter);
      let t2 = managed_thread::spawn(scope, &counter);
      let mut threads = [t1, t2];

      while !rng.is_empty() {
        for (tid, t) in threads.iter_mut().enumerate() {
          if rng.arbitrary()? {
            if t.is_paused() {
              eprintln!("{tid}: unpause");
              t.unpause()
            } else {
              eprintln!("{tid}: increment");
              t.submit(|c| c.increment());
              counter_model += 1;
            }
          }
        }
      }

      for t in threads {
        t.join();
      }
      assert_eq!(counter_model, counter.get());

      Ok(())
    })
  });
}
```

运行它，就找出了一次失败：

```
---- test_counter stdout ----
begin trace
0: increment
1: increment
0: unpause
1: unpause
1: unpause
0: unpause
0: unpause
1: unpause
0: unpause
0: increment
1: unpause
0: unpause
1: increment
0: unpause
0: unpause
1: unpause
0: unpause
thread 'test_counter' panicked at src/lib.rs:56:7:
assertion `left == right` failed
  left: 4
 right: 3

arbtest failed!
    Seed: 0x4fd7ddff00000020
```

这……是我们在本文大约 5% 处就用普通线程得到的东西！但这次失败不止于此。首先，它是可重现的。如果我指定同样的种子，就会得到#emph[完全]相同的交错：

#listing(highlight: "7")[
```rust
#[test]
fn test_counter() {
  arbtest::arbtest(|rng| {
    eprintln!("begin trace");
    ...
  })
    .seed(0x71aafcd900000020);
}
```
]

而且它完全与机器无关！如果#emph[你]指定这个种子，也会得到完全相同的交错。所以，如果我在调试时遇到困难，可以在 Zulip 上把这个十六进制数私信给你，你就能帮上忙！

但还不止于此：我们不需要调试这次失败，可以把它最小化！

#listing(highlight: "8")[
```rust
#[test]
fn test_counter() {
  arbtest::arbtest(|rng| {
    eprintln!("begin trace");
    ...
  })
    .seed(0x71aafcd900000020)
    .minimize();
}
```
]

它给出了下面的最小化踪迹：

```
begin trace
0: increment
1: increment
0: unpause
1: unpause
1: unpause
0: unpause
0: unpause
1: unpause
0: unpause
0: increment
1: unpause
0: unpause
1: increment
0: unpause
0: unpause
1: unpause
0: unpause
seed 0x4fd7ddff00000020, seed size 32, search time 106.00ns

begin trace
0: increment
1: increment
0: unpause
0: unpause
1: unpause
0: unpause
1: unpause
0: unpause
1: unpause
1: unpause
1: increment
seed 0x540c0c1c00000010, seed size 16, search time 282.16µs

begin trace
0: increment
1: increment
0: unpause
1: unpause
1: unpause
1: unpause
seed 0x084ca71200000008, seed size 8, search time 805.74µs

begin trace
0: increment
1: increment
0: unpause
1: unpause
seed 0x5699b19400000004, seed size 4, search time 1.44ms

begin trace
0: increment
1: increment
0: unpause
1: unpause
seed 0x4bb0ea5c00000002, seed size 2, search time 4.03ms

begin trace
0: increment
1: increment
0: unpause
1: unpause
seed 0x9c2a13a600000001, seed size 1, search time 4.31ms

minimized
seed 0x9c2a13a600000001, seed size 1, search time 100.03ms
```

也就是说，我们最后得到了这个极小的例子：

#listing(highlight: "7")[
```rust
#[test]
fn test_counter() {
  arbtest::arbtest(|rng| {
    eprintln!("begin trace");
    ...
  })
    .seed(0x9c2a13a600000001);
}
```
]

```
begin trace
0: increment
1: increment
0: unpause
1: unpause
```

#emph[这]才是正确地测试并发数据结构的方法。

== 后记

当然，这只是个玩具。但你可以看出一些扩展它的方法。例如，现在我们的 `AtomicU32` 只是委托给真正的原子变量。但你#emph[可以]改为对每个原子变量维护一个写入过的值的集合，并在读取时，返回与弱内存模型相一致的#emph[任意]一个写入过的值。

还可以更聪明地探索交错。不必像这里这样随机地交错线程，而可以尝试应用模型检查的方法，证明已经考虑了所有有意义的不同交错。

或者，可以应用#link("https://matklad.github.io/2021/11/07/generate-all-the-things.html")[#emph[把一切都生成出来]]中的做法，对至多（比如说）五次递增，穷尽地枚举#emph[所有]的交错。事实上，为什么不直接动手呢？

#display[`$ cargo add exhaustigen`]

```rust
#[test]
fn exhaustytest() {
  let mut g = exhaustigen::Gen::new();
  let mut interleavings_count = 0;

  while !g.done() {
    interleavings_count += 1;
    let counter = Counter::default();
    let mut counter_model: u32 = 0;

    let increment_count = g.gen(5) as u32;
    std::thread::scope(|scope| {
      let t1 = managed_thread::spawn(scope, &counter);
      let t2 = managed_thread::spawn(scope, &counter);

      'outer: while t1.is_paused()
        || t2.is_paused()
        || counter_model < increment_count
      {
        for t in [&t1, &t2] {
          if g.flip() {
            if t.is_paused() {
              t.unpause();
              continue 'outer;
            }
            if counter_model < increment_count {
              t.submit(|c| c.increment());
              counter_model += 1;
              continue 'outer;
            }
          }
        }
        return for t in [t1, t2] {
          t.join()
        };
      }

      assert_eq!(counter_model, counter.get());
    });
  }
  eprintln!("interleavings_count = {:?}", interleavings_count);
}
```

测试的形状大体相同，只不过需要确保没有“空转”的迭代，总是要么让某个线程继续，要么提交一次递增。

自然，它找到了同一个 bug：

```
thread 'exhaustytest' panicked at src/lib.rs:103:7:
assertion `left == right` failed
  left: 2
 right: 1
```

但很酷的是，如果用原子的递增来修正这个问题，……

```rust
impl AtomicU32 {
  pub fn fetch_add(
    &self,
    value: u32,
    ordering: Ordering,
  ) -> u32 {
    pause();
    let result = self.inner.fetch_add(value, ordering);
    pause();
    result
  }
}

impl Counter {
  pub fn increment(&self) {
    self.value.fetch_add(1, SeqCst);
  }
}
```

……就可以从测试得到相当具体的正确性陈述，即#emph[任何]至多五次递增的序列都是正确的：

```console
$ t cargo t -r -- exhaustytest --nocapture
running 1 test
all 81133 interleavings are fine!
test exhaustytest ... ok

real 8.65s
cpu  8.16s (2.22s user + 5.94s sys)
rss  63.91mb
```

还有最后一件小事。回想一下，我们的基于性质的测试把它所发现的第一个序列……：

```
begin trace
0: increment
1: increment
0: unpause
1: unpause
1: unpause
0: unpause
0: unpause
1: unpause
0: unpause
0: increment
1: unpause
0: unpause
1: increment
0: unpause
0: unpause
1: unpause
0: unpause
thread 'test_counter' panicked at src/lib.rs:56:7:
assertion `left == right` failed
  left: 4
 right: 3

arbtest failed!
    Seed: 0x4fd7ddff00000020
```

……最小化到了只剩

```
begin trace
0: increment
1: increment
0: unpause
1: unpause
thread 'test_counter' panicked at src/lib.rs:57:7:
assertion `left == right` failed
  left: 2
 right: 1

arbtest failed!
    Seed: 0x9c2a13a600000001
```

但我们从来没有实现收缩！这怎么可能？嗯，严格来说，这超出了本文的范围。而且我已经在#link("https://tigerbeetle.com/blog/2023-03-28-random-fuzzy-thoughts")[别处]描述过了。而且，以 32k 的篇幅，本文是这个博客上第三长的文章。而且现在里斯本是凌晨 3 点。但我当然会解释！

诀窍是简化版的 #link("https://hypothesis.works/articles/compositional-shrinking/")[hypothesis 做法]。本文使用的基于性质的测试库 #link("https://docs.rs/arbtest/latest/arbtest/")[arbtest]，以大家熟悉的伪随机数生成器接口为基础：

```rust
arbtest::arbtest(|rng| {
  let random_int: usize = rng.int_in_range(0..=100)?;
  let random_bool: bool = rng.arbitrary()?;
  Ok(())
});
```

但有一个转折！这是#emph[有限的]伪随机数生成器。所以，如果让它抛硬币，它可能给出正面。下一次，它可能给出反面。但如果你不停地索要，到了某个时候，它会给出 #display[`Err(OutOfEntropy)`。]

这就是为什么会有所有那些 `?`，以及外层循环 #display[`while !rng.is_empty() {`。]

换句话说，一旦测试用完了熵，它就会短路并结束。而这意味着，减少可用的熵的数量，测试就会变短，而且不管测试内部的逻辑有多复杂，这都有效！

“熵”在这里是个吓人的大词，实际上发生的是，伪随机数生成器内部只是一个 `&mut &[u8]`。也就是随机字节的切片，每当你索要随机数时，它就会缩短。而初始切片越短，测试就越简单。最小化可以这么简单！

本文的源代码见 #display[#link("https://github.com/matklad/properly-concurrent")]
