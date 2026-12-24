#import "../common.typ": *

= 互斥锁比自旋锁快 <matklad-mutexes-are-faster-than-spinlocks>

#note[原文：#link("https://matklad.github.io/2020/01/04/mutexes-are-faster-than-spinlocks.html")[Mutexes Are Faster Than Spinlocks]，2020 年 1 月 4 日发布。]

（至少在普通台式机上、使用默认设置的 Linux 中如此）

这是关于自旋锁的#link("https://matklad.github.io/2020/01/02/spinlocks-considered-harmful")[前一篇文章]的后续。前一篇的要点是，自旋锁在最坏情况下的行为相当糟糕，所以即使使用睡眠式互斥锁或完全避免阻塞比较麻烦，也不应当盲目地使用自旋锁。

在评论中，有人向我推荐了#link("https://probablydance.com/2019/12/30/measuring-mutexes-spinlocks-and-how-bad-the-linux-scheduler-really-is/")[这篇有意思的文章]，它让我意识到还有另一个误解：

#aside(kind: "warn")[
对于短小的临界区，自旋锁性能更好
]

在今天之前，我没有对任何互斥锁作过基准测试，所以并不确定。不过，我在理论上对互斥锁和自旋锁的了解，使我怀疑这种说法。那就让我们来弄个明白。

#aside[
下文用#strong[互斥锁]一词，简称一种在争用时保证最终会调用内核的同步原语。更恰当的说法是#strong[睡眠式互斥锁]（sleeping mutex）。
]

== 误解从何而来？

不过，我确实理解人们为什么会这样想。最简单的互斥锁，就是在进入和离开临界区时作 `lock` / `unlock` 系统调用，把所有的同步都交给内核。然而系统调用很慢，所以，如果临界区比两次系统调用还短，自旋就会更快。

在没有争用的状态下，很容易消除进入时的系统调用。可以乐观地尝试用 `CAS` 把锁置为已锁定状态，只有失败了、需要睡眠时才调用内核。消除离开时的系统调用则#link("http://dept-info.labri.fr/~denis/Enseignement/2008-IR/Articles/01-futex.pdf")[比较微妙]，所以我想，历史上许多实现在实践中至少要作一次系统调用。因此，在某些基准测试中，互斥锁#emph[曾经]确实比自旋锁慢。

然而，如果没有争用，现代的互斥锁实现会避开所有的系统调用。诀窍是把互斥锁的状态做成枚举：未锁定、已锁定且有线程在等待、已锁定而没有线程在等待。这样，只有在确实有等待者时，才需要调用内核。

自旋锁历史上的另一个好处是体积更小。自旋锁的状态只是一个布尔变量，而互斥锁还需要一个等待线程的队列。不过，也有#link("http://dept-info.labri.fr/~denis/Enseignement/2008-IR/Articles/01-futex.pdf")[技巧]来克服这种低效。可以把布尔标志的#emph[地址]用作标识互斥锁的凭据，并把非空的队列存放在一张旁表中。注意，这还把（最坏情况下的）队列总数从“互斥锁的个数”降到了“线程的个数”！

所以，像 #link("https://webkit.org/blog/6161/locking-in-webkit/")[WTF::ParkingLot] 中那样的现代互斥锁，就是单个布尔值；在没有争用的情形下，它的行为大致与自旋锁相同，但没有自旋锁那些病态的行为。

== 基准测试

那么，让我们检验一下理论在实践中是否成立！基准测试的源代码在这里：

#link("https://github.com/matklad/lock-bench")

其中有意思的部分抄录如下：

```rust
fn run_bench<M: Mutex>(options: &Options) -> time::Duration {
  let locks = &(0..options.n_locks) <3>
      .map(|_| CachePadded::new(M::default()))
      .collect::<Vec<_>>();

  let start_barrier =
    &Barrier::new(options.n_threads as usize + 1);
  let end_barrier =
    &Barrier::new(options.n_threads as usize + 1);

  scope(|scope| {
    let thread_seeds = random_numbers(0x6F4A955E)
      .scan(0x9BA2BF27, |state, n| {
        *state ^= n;
        Some(*state)
      })
      .take(options.n_threads as usize);

    for thread_seed in thread_seeds {
      scope.spawn(move |_| {
        start_barrier.wait();
        let indexes = random_numbers(thread_seed)
          .map(|it| it % options.n_locks)
          .map(|it| it as usize)
          .take(options.n_ops as usize);
        for idx in indexes {
          locks[idx].with_lock(|cnt| *cnt += 1); <1>
        }
        end_barrier.wait();
      });
    }

    std::thread::sleep(time::Duration::from_millis(100));
    start_barrier.wait();
    let start = time::Instant::now();
    end_barrier.wait();
    let elapsed = start.elapsed();

    let mut total = 0;
    for lock in locks.iter() {
      lock.with_lock(|cnt| total += *cnt);
    }
    assert_eq!(total, options.n_threads * options.n_ops); <2>

    elapsed
  })
  .unwrap()
}

fn random_numbers(seed: u32) -> impl Iterator<Item = u32> { <4>
  let mut random = seed;
  iter::repeat_with(move || {
    random ^= random << 13;
    random ^= random >> 17;
    random ^= random << 5;
    random
  })
}
```

我们的假设是互斥锁更快，所以要选一个对自旋锁有利的工作负载。也就是说，要选一个非常短的临界区，所以我们只把一个计数器加一（#strong[1]）。

这比作一次空的加锁解锁更好。在基准测试结束时，我们会断言计数器确实增加了正确的次数（#strong[2]）。这有许多好处：

- 这是一个很好的冒烟测试，至少能确保我们没有在哪里犯了差一错误。
- 我们要对不同的实现作基准测试，所以验证它们确实给出相同的答案很重要！我不止一次因为不小心删掉了某些关键的逻辑，而把一段代码变快了十倍 :D
- 我们可以相当有把握，编译器不会自作聪明，把空的临界区删掉。

我们可以让所有线程都猛攻同一个全局计数器，但那样只能测试极端争用的情形。需要把基准测试设计得能够改变争用的程度。

所以，我们不用单个全局计数器，而用一个计数器数组（#strong[3]）。每个线程会给这个数组中随机的元素加一。改变数组的大小，就能控制争用的程度。为了避免数组相邻元素之间的伪共享，我们使用 crossbeam 的 #link("https://docs.rs/crossbeam-utils/0.7.0/crossbeam_utils/struct.CachePadded.html")[`CachePadded`]。为了让基准测试更可重现，我们自带一个简单的伪随机数生成器（#strong[4]），并手工给它设定种子。

== 结果

我们测试的是 `std::sync::Mutex`、`parking_lot::Mutex`、`spin::Mutex`，以及 #link("https://probablydance.com/2019/12/30/measuring-mutexes-spinlocks-and-how-bad-the-linux-scheduler-really-is/")[probablydance 那篇文章]中特制的自旋锁实现。我们使用 32 个线程（在 4 核 8 超线程的 CPU 上），每个线程给某个计数器加一 10 000 次。每项基准测试运行 100 次，计算平均、最短和最长时间（这里主要测量吞吐量，所以这一次平均值比中位数更有意义）。最后，把整套测试运行两遍，确认结果是可重现的。

#listing(cap: [极端争用])[
```console
$ cargo run --release 32 2 10000 100
    Finished release [optimized] target(s) in 0.01s
     Running `target/release/lock-bench 32 2 10000 100`
Options {
    n_threads: 32,
    n_locks: 2,
    n_ops: 10000,
    n_rounds: 100,
}

std::sync::Mutex     avg  97ms  min 38ms  max 103ms
parking_lot::Mutex   avg  68ms  min 32ms  max  72ms
spin::Mutex          avg 142ms  min 69ms  max 217ms
AmdSpinlock          avg 127ms  min 50ms  max 219ms

std::sync::Mutex     avg  98ms  min 68ms  max 125ms
parking_lot::Mutex   avg  68ms  min 58ms  max  71ms
spin::Mutex          avg 139ms  min 54ms  max 193ms
AmdSpinlock          avg 127ms  min 50ms  max 210ms
```
]

#listing(cap: [重度争用])[
```console
$ cargo run --release 32 64 10000 100
    Finished release [optimized] target(s) in 0.01s
     Running `target/release/lock-bench 32 64 10000 100`
Options {
    n_threads: 32,
    n_locks: 64,
    n_ops: 10000,
    n_rounds: 100,
}

std::sync::Mutex     avg 21ms  min 11ms  max  23ms
parking_lot::Mutex   avg 10ms  min  6ms  max  11ms
spin::Mutex          avg 55ms  min  7ms  max 161ms
AmdSpinlock          avg 40ms  min  6ms  max 123ms

std::sync::Mutex     avg 21ms  min 20ms  max  24ms
parking_lot::Mutex   avg  9ms  min  6ms  max  12ms
spin::Mutex          avg 48ms  min  7ms  max 138ms
AmdSpinlock          avg 40ms  min  8ms  max 110ms
```
]

#listing(cap: [轻度争用])[
```console
$ cargo run --release 32 1000 10000 100
    Finished release [optimized] target(s) in 0.01s
     Running `target/release/lock-bench 32 1000 10000 100`
Options {
    n_threads: 32,
    n_locks: 1000,
    n_ops: 10000,
    n_rounds: 100,
}

std::sync::Mutex     avg 13ms  min 8ms   max  15ms
parking_lot::Mutex   avg  6ms  min 3ms   max   8ms
spin::Mutex          avg 37ms  min 4ms   max 115ms
AmdSpinlock          avg 39ms  min 2ms   max 127ms

std::sync::Mutex     avg 13ms  min 12ms  max  15ms
parking_lot::Mutex   avg  6ms  min  5ms  max   8ms
spin::Mutex          avg 39ms  min  4ms  max 102ms
AmdSpinlock          avg 37ms  min  5ms  max 103ms
```
]

#listing(cap: [无争用])[
```console
$ cargo run --release 32 1000000 10000 100
    Finished release [optimized] target(s) in 0.01s
     Running `target/release/lock-bench 32 1000000 10000 100`
Options {
    n_threads: 32,
    n_locks: 1000000,
    n_ops: 10000,
    n_rounds: 100,
}

std::sync::Mutex     avg 15ms  min 8ms   max 27ms
parking_lot::Mutex   avg  7ms  min 4ms   max  9ms
spin::Mutex          avg  5ms  min 4ms   max  8ms
AmdSpinlock          avg  6ms  min 5ms   max 10ms

std::sync::Mutex     avg 15ms  min 8ms   max 27ms
parking_lot::Mutex   avg  6ms  min 4ms   max  9ms
spin::Mutex          avg  5ms  min 4ms   max  7ms
AmdSpinlock          avg  6ms  min 5ms   max  7ms
```
]

== 分析

这里有几点有意思的观察！

#emph[第一]，我们重现了这个结果：在默认调度设置的 Linux 上，自旋锁的波动可能非常大：

```
parking_lot::Mutex  min 6ms  max  11ms
AmdSpinlock         min 6ms  max 123ms
```

注意，这是 100 次运行中的极值，而每次运行要作 `32 * 10_000` 次加锁操作。也就是说，单次加锁解锁操作的离散程度很可能更大。

#emph[第二]，无争用的情形与我预期的一样：互斥锁与自旋锁相差不大，因为它们用的代码基本相同：

```
Parking_lot::Mutex   avg 6ms  min 4ms  max 9ms
spin::Mutex          avg 5ms  min 4ms  max 7ms
```

#emph[第三]，在重度争用下，互斥锁彻底击垮自旋锁：

```
parking_lot::Mutex   avg 10ms  max  11ms
spin::Mutex          avg 55ms  max 161ms
```

这与我最初的直觉恰好相反。即使在重度争用的状态下，临界区仍然极短，所以对每个线程来说，最高效的策略似乎就是自旋几次。

不过，我想我能解释为什么互斥锁在这里好得多。一个原因是，使用自旋锁时，线程可能不走运，恰好在临界区中遭到抢占。另一个更重要的原因是，在任一给定时刻，都有许多线程试图进入同一个临界区。使用自旋锁时，所有核心都可能让竞争同一把锁的线程占满。使用互斥锁时，每把锁都有一个睡眠线程的队列，内核一般会设法确保这一组中只有一个线程醒着。

这是机械版#link("https://en.wikipedia.org/wiki/Race_to_the_bottom")[逐底竞争]的一个有趣例子。由于临界区很短，每个线程如果自旋，自己总共花费的 CPU 周期会更少，但总体成本却增加了。

编辑：Rust 的 parking lot 作者给出了一个更简单、更合理的#link("https://www.reddit.com/r/rust/comments/ejx7y8/blog_post_mutexes_are_faster_than_spinlocks/fd3u7rw")[解释]：它在自旋时会作指数退避，而那两个自旋锁实现则不会。

#emph[第四]，即使在重度争用下，自旋锁走运时也可能与互斥锁几乎同样快地完成：

```
parking_lot::Mutex   avg 10ms  min 6ms
spin::Mutex          avg 55ms  min 7ms
```

这再次表明，好的互斥锁大致相当于处在最佳情形的自旋锁。

#emph[第五]，要扰乱自旋锁，似乎不需要多少争用。即使是 32 个线程竞争 1 000 把锁，自旋锁也还是慢得多：

```
parking_lot::Mutex   avg  6ms  min 3ms   max   8ms
spin::Mutex          avg 37ms  min 4ms   max 115ms
```

编辑：Reddit 上有人#link("https://www.reddit.com/r/rust/comments/ejx7y8/blog_post_mutexes_are_faster_than_spinlocks/fd3u8vq")[注意到]，线程数明显多于核心数，这对自旋锁很不利。而且，虽然这个基准测试的线程数是可以配置的，我却从来没想到要去改变它 😅！把线程数降到四个，得到的情况与上面的“无争用”相似：自旋锁略快一些，但差距不大。这完全合理！因为核心比线程多，自旋并没有坏处。如果你能精心设计应用程序的架构，使它只运行少量固定数目的线程，最好还钉定在特定的 CPU 上（像 #link("http://seastar.io/shared-nothing/")[seastar] 架构那样），那么使用自旋锁也许是有道理的！

== 免责声明

和往常一样，每个基准测试都只触及各种可能配置中很窄的一部分，所以由此得出“互斥锁#strong[总是]更快”这种笼统的结论是错误的。例如，如果不可能发生抢占（中断已禁用、协作式多任务、实时调度等），自旋锁也许是更好的（甚至唯一的！）选择。另外，这个基准测试测量的也可能并不是我以为的东西 :-)

不过我觉得，这个基准测试足以令人信服地否定“对于短小的临界区，自旋锁比互斥锁快”。特别是，我觉得下面这个定性的观察很有启发：在争用之下，即使临界区很短、中途也没有遭到抢占，互斥锁仍能带来更好的调度。

== 阅读清单

- #link("http://dept-info.labri.fr/~denis/Enseignement/2008-IR/Articles/01-futex.pdf")[Futexes Are Tricky]：一篇论文，介绍在 Linux 上用来实现高效睡眠的 `futex` 系统调用。
- #link("https://webkit.org/blog/6161/locking-in-webkit/")[Locking in WebKit]：一篇长文，介绍一个现代的互斥锁实现。
- #link("https://www.kernel.org/doc/Documentation/locking/mutex-design.txt")[Generic Mutex Subsystem]：Linux 内核关于睡眠式互斥锁的文档。
- #link("https://www.kernel.org/doc/Documentation/locking/spinlocks.txt")[Spinlock]：Linux 内核关于自旋锁的文档。
- #link("https://www.realworldtech.com/forum/?threadid=189711&curpostid=189723")[Do not use spinlocks in user space]：Linus 解释为什么用户空间的自旋锁通常不好。
- #link("https://www.realworldtech.com/forum/?threadid=189711&curpostid=189755")[Almost all serious locking libraries try to do something exactly like that]：Linus 解释好的互斥锁可以怎样实现。
- #link("https://linuxplumbersconf.org/event/4/contributions/286/attachments/225/398/LPC-2019-OptSpin-Locks.pdf")[Efficient Userspace Optimistic Spinning Locks]：一份演示文稿，讲怎样让基于 futex 的锁在快速路径上的自旋更高效。乐观自旋的主要问题在于，究竟要自旋多少次（也就是怎样调节迭代次数这个参数）。这个提案以一种巧妙的自我调节方式（在内核的帮助下）解决了它：一直自旋，直到锁的持有者自己进入睡眠。

讨论见 #link("https://www.reddit.com/r/rust/comments/ejx7y8/blog_post_mutexes_are_faster_than_spinlocks/")[/r/rust]。
