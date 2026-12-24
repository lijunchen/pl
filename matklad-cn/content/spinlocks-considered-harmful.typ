#import "../common.typ": *

= 自旋锁有害 <matklad-spinlocks-considered-harmful>

#note[原文：#link("https://matklad.github.io/2020/01/02/spinlocks-considered-harmful.html")[Spinlocks Considered Harmful]，2020 年 1 月 2 日发布。]

新年快乐 🎉！

在本文中，我要对一个自己没有多少实践经验的主题发表强硬的意见，所以尽管在评论中拍砖和指教（链接在文末）:-)

具体说来，要谈的是：

- 自旋锁；
- Rust 中 `#[no_std]` 环境下的自旋锁；
- 优先级反转；
- CPU 中断；
- 还有几个很妙（或者说很可怕）的系统编程风格的 Rust hack。

== 背景

我维护着 #link("https://github.com/matklad/once_cell/")[`once_cell`] crate，它是一个同步原语。它在底层使用 `std` 的阻塞设施（具体说来是 `std::thread::park`），因此与 `#[no_std]` 不兼容。一个常见的请求，是增加基于自旋锁的实现，供 `#[no_std]` 环境使用：#link("https://github.com/matklad/once_cell/issues/61")[\#61]。

更一般地说，这似乎是 Rust 生态系统中的常见模式：

- 一个 crate 使用 `std` 中的 `Mutex` 或其他同步机制；
- 有人要求支持 `#[no_std]`；
- 把 `Mutex` 换成自旋锁的某种变体。

例如，`lazy_static` crate 就是这样做的：

#link("https://github.com/rust-lang-nursery/lazy-static.rs/blob/421669662b35fcb455f2902daed2e20bbbba79b6/src/core_lazy.rs#L10")[github.com/rust-lang-nursery/lazy-static.rs/blob/master/src/core\_lazy.rs]

我认为这是一种反模式，写这篇文章就是为了点明这一点。

== 自旋锁究竟是什么？

自旋锁（`Spinlock`）是互斥锁最简单的实现，其一般形式如下：

```rust
static LOCKED: AtomicBool = AtomicBool::new(false);

while LOCKED.compare_and_swap(false, true, Ordering::Acquire) { <1>
  std::sync::atomic::spin_loop_hint(); <4>
}

/* 临界区 */  <2>

LOCKED.store(false, Ordering::Release); <3>
```

#callouts[
+ 要获取锁，就反复执行 `compare_and_swap`，直到成功。CPU 在这个很短的循环中“自旋”。
+ 同一时刻只有一个线程能到达这里。
+ 要释放锁，只需作一次原子存储。
+ 自旋是浪费，所以用一个#link("https://en.wikipedia.org/wiki/Intrinsic_function")[内建函数]指示 CPU 进入低功耗模式。
]

为什么需要 `Ordering::Acquire` 和 `Ordering::Release` 是个很有意思的问题，但超出了本文的范围。

这里的关键是，自旋锁完全在用户空间实现：在操作系统看来，“自旋”的线程与正在作繁重计算的线程一模一样。

基于操作系统的互斥锁，如 #link("https://doc.rust-lang.org/std/sync/struct.Mutex.html")[`std::sync::Mutex`] 或 #link("https://docs.rs/parking_lot/0.10.0/parking_lot/type.Mutex.html")[`parking_lot::Mutex`]，则使用#strong[系统调用]告诉操作系统，某个线程需要阻塞。用伪代码写出来，实现大概是这样：

```rust
static LOCKED: AtomicBool = AtomicBool::new(false);

while LOCKED.compare_and_swap(false, true, Ordering::Acquire)
  park_this_thread(&LOCKED);
}

/* 临界区 */

LOCKED.store(false, Ordering::Release);
unpark_some_thread(&LOCKED);
```

主要的区别是 `park_this_thread`，这是一个#strong[阻塞的]系统调用。它指示操作系统让当前线程离开 CPU，直到有 `unpark_some_thread` 调用来唤醒它。内核维护着一个由等待互斥锁的线程组成的#emph[队列]。`park` 调用让当前线程进入队列，`unpark` 则让某个线程离开队列。线程离开队列时，`park` 系统调用返回。在此期间，线程在 CPU 之外等待。

如果有好几个不同的互斥锁，内核就需要维护好几个队列。锁的地址可以用作标识特定队列的凭据（这就是 #link("http://man7.org/linux/man-pages/man2/futex.2.html")[futex] API）。

系统调用很昂贵，所以生产级的 `Mutex` 实现通常会先自旋若干次，乐观地指望 `Mutex` 很快就会释放，然后才调用操作系统。不过，等待最终总是落到系统调用上。

== 只自旋一小会儿，能出什么问题？

自旋锁如此简单而快速，似乎很适合用于短暂的临界区。例如，如果只需要把几个整数加一，真的有必要为复杂的系统调用费心吗？最坏的情况下，另一个线程也不过多自旋几次……

可惜，这个逻辑有缺陷！线程随时都可能被抢占，包括在短短的临界区中。如果它被抢占，那么其他所有线程都得一直自旋，直到原来的线程重新分到 CPU。而由于在操作系统看来，自旋的线程是勤勤恳恳的好线程，其他线程会一直自旋到用完自己的时间片，让那个倒霉的线程没法回到处理器上！

如果你觉得这听起来像是一连串不幸的事件，别担心，还有更糟的。请看#strong[优先级反转]。假设线程有优先级，操作系统会尽量让高优先级的线程先于低优先级的线程运行。

现在，如果进入临界区的是低优先级线程，而与之竞争的线程优先级高，会怎样？它很可能会被抢占：毕竟有优先级更高的线程。而且，如果核心数少于试图给互斥锁加锁的高优先级线程数，它很可能根本没法完成临界区：操作系统会反复地调度其他那些线程！

== 没有操作系统，就没有问题？

且慢！你会说，我们只在 `#[no_std]` 的 crate 中使用自旋锁，所以没有操作系统来抢占我们的线程。

#emph[第一]，这并不完全正确：在普通的用户空间应用程序中使用 `#[no_std]` 的 crate 完全没问题，而且往往还是可取的。例如，如果你用 Rust 编写 zlib 或 openssl 之类低层 C 库的替代品，很可能会把它做成 `#[no_std]` 的，好让非 Rust 的应用程序能链接它，而不必拉进整个 Rust 运行时。

#emph[第二]，如果真的没有操作系统可言，你是在裸机上（或内核中），那么情况比优先级反转更糟。

在裸机上，一般不必担心#emph[线程]抢占，但需要担心#link("https://en.wikipedia.org/wiki/Interrupt")[处理器中断]。也就是说，处理器在执行某段代码时，可能会收到来自某个外围设备的中断，暂时切换到中断处理程序的代码。

灾难就在这里：如果中断到来时，主代码正处于临界区中间，而中断处理程序也试图进入临界区，那就必然死锁！没有操作系统会在时间片用完之后切换线程。Linux 内核的#link("https://www.kernel.org/doc/Documentation/locking/spinlocks.txt")[文档]讨论了这个问题。

== 实际演练

让我们来触发优先级反转！受害者是 #link("https://github.com/rust-random/getrandom/tree/v0.1.13")[`getrandom`] crate。我并不是专门针对 `getrandom`：这种模式在整个生态系统中随处可见。

这个 crate 在 #link("https://github.com/rust-random/getrandom/blob/v0.1.13/src/util.rs#L54-L82")[`LazyUsize`] 这个工具类型中使用了自旋：

```rust
pub struct LazyUsize(AtomicUsize);

impl LazyUsize {
  // 同步地运行 init() 函数。同一时刻只有一个调用者的
  // init() 函数在运行，而且恰好只会有一次成功的调用。
  // init() 若返回 UNINIT 或 ACTIVE，则视为失败，
  // 以后对 sync_init 的调用会重新运行各自的
  // init() 函数。

  pub fn sync_init(
    &self,
    init: impl FnOnce() -> usize,
    mut wait: impl FnMut(),
  ) -> usize {
    // 没有争用的常见快速路径。
    // 不在 CAS 上浪费时间。
    match self.0.load(Relaxed) {
      Self::UNINIT | Self::ACTIVE => {}
      val => return val,
    }
    // 用 Relaxed 次序就够了，
    // 因为只有一个原子变量。
    loop {
      match self.0.compare_and_swap(
        Self::UNINIT,
        Self::ACTIVE,
        Relaxed,
      ) {
        Self::UNINIT => {
          let val = init();
          self.0.store(
            match val {
              Self::UNINIT | Self::ACTIVE => Self::UNINIT,
              val => val,
            },
            Relaxed,
          );
          return val;
        }
        Self::ACTIVE => wait(),
        val => return val,
      }
    }
  }
}
```

有一个 `static` 的 `LazyUsize` 实例，缓存着 `/dev/random` 的文件描述符：

#link("https://github.com/rust-random/getrandom/blob/v0.1.13/src/use_file.rs#L26")

调用 `getrandom` 时会用到这个描述符；`getrandom` 是这个 crate 导出的唯一函数。

为了触发优先级反转，我们要创建 `1 + N` 个线程，每个线程都调用 `getrandom::getrandom`。我们让第一个线程的优先级低，其余线程的优先级高。我们把线程的启动稍稍错开，使初始化由第一个线程来作。我们还让创建文件描述符的过程变慢，使第一个线程在临界区中被抢占。

#aside[
这其实是 `getrandom` 的典型场景！重启之后，系统在收集熵，获取第一批随机字节可能会阻塞很长时间。去年我甚至遇到过一个有趣的 bug：不按一下键盘，桌面环境就启动不了。它不知为什么在等待熵，而按键恰好提供了熵。
]

这个计划的实现在此：#link("https://github.com/matklad/spin-of-death")。

它用了几个系统编程的 hack，使这个灾难场景容易重现。为了模拟缓慢的 `/dev/random`，我们想截获 `getrandom` 用来确保熵足够的 `poll` 系统调用。可以用 #link("https://strace.io/")[strace] 记录程序发出的系统调用。我不知道 strace 能不能用来让某个系统调用变慢（现在看了它的网站，发现它确实可以用来篡改系统调用，#emph[唉]），不过其实我们并不需要它！`getrandom` 并不直接使用系统调用，而是使用 `libc` 中的 `poll` 函数。可以用 `LD_PRELOAD` 替换这个函数，不过还有更简单的办法！可以哄骗静态链接器使用我们自己定义的函数：

```rust
#[no_mangle]
pub extern "C" fn poll(
  _fds: *const u8,
  _nfds: usize,
  _timeout: i32,
) -> u32 {
  sleep_ms(500);
  1
}
```

函数的名字碰巧（ :) ）与一个著名的 #link("http://man7.org/linux/man-pages/man2/poll.2.html")[POSIX 函数]相同。

不过，仅仅这样还不够。`getrandom` 会#link("https://github.com/rust-random/getrandom/blob/v0.1.13/src/linux_android.rs")[先尝试] `getrandom` 系统调用，而那条代码路径不使用自旋锁。我们得让 `getrandom` 误以为这个系统调用不可用。如果 `getrandom` 真的使用 `syscall` 指令，我们的 `extern "C"` 技巧就不灵了。不过，由于稳定版 Rust 还没有内联汇编（要手工发出系统调用，就需要它），`getrandom` 是通过 `libc` 中的 `syscall` #emph[函数]来做的。这个函数可以用同样的技巧覆盖。

不过，这里有个麻烦！按照传统，`libc` API 用 `errno` 报告错误。也就是说，失败时函数会返回某个特定的无效值，并把 `errno` 这个线程局部变量设为具体的错误码。`syscall` 遵循这个模式。

`errno` 接口用起来很麻烦。最糟的是，规范要求它是一个宏，所以实际上只能在 `C` 的#emph[源代码]中使用。在 Linux 上，这个宏内部会调用 `__get_errno_location` 函数来取得线程局部变量，不过这是实现细节（在这片肆无忌惮的系统 hack 之地，我们会欣然加以利用！）。讽刺的是，Linux 系统调用的 ABI 就是直接#emph[返回]错误码，所以 `libc` 得额外费一番工夫，去迁就别扭的 `errno` 接口。

于是，下面这个函数，堪称我迄今写过的最邪门函数的有力竞争者：

```rust
#[no_mangle]
pub extern "C" fn syscall(
  _syscall: u64,
  _buf: *const u8,
  _len: usize,
  _flags: u32,
) -> isize {
  extern "C" {
    fn __errno_location() -> *mut i32;
  }
  unsafe {
    *__errno_location() = 38; // ENOSYS
  }
  -1
}
```

它让 `getrandom` 以为没有 `getrandom` 系统调用，从而退回到 `/dev/random` 的实现。

设置线程优先级用的是 #link("https://docs.rs/thread-priority/0.1.1/thread_priority/")[thread\_priority] crate，它是对 `pthread` API 的薄薄一层包装。我们会使用实时优先级，这需要 `sudo`。

结果如下：

```console
$ cargo build --release
    Finished release [optimized] target(s) in 0.01s
$ time sudo ./target/release/spin-of-death
^CCommand terminated by signal 2
real 136.54s
user 96.02s
sys  940.70s
rss  6880k
```

注意，两分钟之后我不得不杀掉这个程序。还请注意那惊人的系统时间，以及平均负载：

#pic(image("figures/priority-inversion.png", alt: ""))

如果给 `getrandom` #link("https://github.com/matklad/getrandom/commit/a7dc21fed9b789832702b98807a62de7bf7312d4")[打个补丁]，改用 `std::sync::Once`，结果就好得多：

```console
$ cargo build --release --features os-blocking-getrandom
    Finished release [optimized] target(s) in 0.01s
$ time sudo ./target/release/spin-of-death
real 0.51s <1>
user 0.01s
sys  0.04s
rss  6912k
```

#callouts[
+ 注意 `real` 是半秒，而 `user` 和 `sys` 都很小。这是因为我们在自己的 `poll` 中等待了 500 毫秒。
]

这是因为 `Once` 使用操作系统的设施来阻塞，所以操作系统会注意到高优先级线程实际上阻塞了，从而给低优先级线程一个完成工作的机会。

== 不用自旋锁，那用什么？

#emph[第一]，如果用自旋锁只是因为“它对短小的临界区更快”，那就直接换成 `std` 或 `parking_lot` 的互斥锁。它们在调用内核之前已经会作少量自旋，所以最好的情况下与自旋锁一样快，最坏的情况下则快无穷多倍。

#emph[第二]，自旋锁大多数有问题的用法，似乎都来自一次性的初始化（这正是我的 `once_cell` crate 所要帮忙解决的）。我想，通常可以不用自旋锁。例如，库可以不存储状态本身，而是把状态的存储委托给用户。对 `getrandom` 来说，它可以导出两个函数：

```rust
fn init() -> Result<RandomState>;
fn getrandom(state: &RandomState, buf: &mut[u8]) -> Result<usize>;
```

这样，怎样恰当地缓存 `RandomState` 就是用户的事了。例如，std 可以继续使用线程局部变量（#link("https://github.com/rust-lang/rust/blob/0ec370670220b712b042ee09aab067ec7e5878d5/src/libstd/collections/hash/map.rs#L2460")[源代码]），而启用了 `std` 特性的 rand，则可以使用由 `Once` 保护的全局变量。

还有一种选择：如果状态放得进 `usize`，而且初始化函数是幂等的，又比较快，那就可以作有竞争的初始化：

```rust
pub fn get_state() -> usize {
  static CACHE: AtomicUsize = AtomicUsize::new(0);
  let mut res = CACHE.load(Ordering::Relaxed);
  if res == 0 {
    res = init();
    CACHE.store(res, Ordering::Relaxed);
  }
  res
}

fn init() -> usize { ... }
```

花点时间欣赏一下，上面的例子里既没有 `unsafe` 块，也没有跨核通信！#strike[最坏的情况下，`init` 会调用“核心数”那么多次]（编辑：这是错的，感谢 /u/pcpthm #link("https://www.reddit.com/r/rust/comments/eis1tr/blog_post_spinlocks_considered_harmful/fctg66s")[指出]！）

还有一个终极选项：把阻塞行为作为库的参数，允许用户提供自己的同步原语。

#emph[第三]，有时你就是#strong[知道]程序中只有一个线程，用自旋锁也许只是为了让那些关于 `static mut` 的恼人编译错误闭嘴。我想，这里主要的用例是 WASM。对此，解决办法是假定阻塞根本不会发生，否则就 panic。这就是 #link("https://github.com/rust-lang/rust/blob/0ec370670220b712b042ee09aab067ec7e5878d5/src/libstd/sys/wasm/mutex.rs")[std] 对 WASM 上的 `Mutex` 的处理方式，`once_cell` 的这个 PR 实现的也是如此：#link("https://github.com/matklad/once_cell/pull/82")[\#82]。

讨论见 #link("https://www.reddit.com/r/rust/comments/eis1tr/blog_post_spinlocks_considered_harmful/")[/r/rust]。

编辑：如果你喜欢本文，可能也会喜欢这一篇：

#link("https://probablydance.com/2019/12/30/measuring-mutexes-spinlocks-and-how-bad-the-linux-scheduler-really-is/")

看来这里有些“争用”！

编辑：现在有了一篇后续文章，对自旋锁作了实际的基准测试：

#link("https://matklad.github.io/2020/01/04/mutexes-are-faster-than-spinlocks.html")
