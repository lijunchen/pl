#import "../common.typ": *

= 并不总是指令缓存的问题 <matklad-its-not-always-icache>

#note[原文：#link("https://matklad.github.io/2021/07/10/its-not-always-icache.html")[It's Not Always ICache]，2021 年 7 月 10 日发布。]

本文是#link("https://matklad.github.io/2021/07/09/inline-in-rust.html")[前一篇文章]的后续，那一篇专讲 Rust 中的 `#[inline]`。这一篇更一般一些，牢骚也更多一些。读者当心！

讨论内联展开这种优化时，几乎总会提到下面这句话：“内联展开也可能使代码变慢，#emph[因为]它增加了代码大小，撑爆指令缓存，导致缓存未命中”。

我自己多次见到这种说法以各种形式重复出现。我也见过许多基准测试，其中审慎地去掉内联标注确实提高了性能。但是，我从未见过有哪一次把性能提升具体追溯到指令缓存。至少在我看来，这种解释似乎没有根据：人们知道该怪指令缓存，是因为别人这样说，而不是因为有一个大家都引用的基准测试。这并不意味着指令缓存的解释是错的，只是我个人没有证据相信它比其他任何解释更好。

总之，我决定看一个具体的例子：我知道其中 `#[inline]` 会导致可观察到的变慢，想弄清楚为什么会这样。注意，这里的目标不是解释 `#[inline]` 在现实世界中的影响，这个基准测试是人为的。首要目标是进一步了解可以用来解释结果的工具。次要目标是，要么在实践中观察到指令缓存的效应，要么为“去掉内联展开为什么能加快速度”提供另一种假说。

这个基准测试以我的 Rust 库 #link("https://github.com/matklad/once_cell")[once\_cell] 为基础。这个库提供一个类似于#link("https://en.wikipedia.org/wiki/Double-checked_locking")[双重检查锁定]的原语。其中有一个函数是这样的：

```rust
fn get_or_try_init<F, E>(&self, f: F) -> Result<&T, E>
where
 F: FnOnce() -> Result<T, E>,
{
  if let Some(value) = self.get() {
    // 快速路径。
    return Ok(value);
  }

  // 慢速路径。
  self.0.initialize(f)?;
  Ok(unsafe { self.get_unchecked() })
}
```

我知道，如果 `initialize` 函数不内联展开，性能会显著提高。情况会是这样，多少有些显而易见（所以说这个基准测试是人造的，现实世界的例子讲的是我们不知道是否需要 `inline` 的情形）。但不清楚的是，把 `initialize` 内联展开#emph[究竟]为什么会导致代码变慢。

为了作这个实验，我写了一个简单的高层基准测试，在循环中调用 `get_or_try_init`：

```rust
const N_LOOPS: usize = 8;
static CELL: OnceCell<usize> = OnceCell::new();

fn main() {
  for i in 0..N_LOOPS {
    go(i)
  }
}

fn go(i: usize) {
  for _ in 0..100_000_000 {
    let &value = CELL.get_or_init(|| i);
    assert!(value < N_LOOPS);
  }
}
```

我还加上了编译时的开关，来强制或禁止内联展开：

```rust
#[cfg_attr(feature = "inline_always", inline(always))]
#[cfg_attr(feature = "inline_never", inline(never))]
fn initialize() { ... }
```

完整的基准测试见这个提交：#link("https://github.com/matklad/once_cell/commit/a741d5f2ca7cd89125ef1c70ee2e5fe660271050")[matklad/once\_cell\@a741d5f]。

运行两个版本，表明 `#[inline(never)]` 确实快得可以测量出来：

```console
$ cargo run -q --example bench  --release --features inline_always
330ms

$ cargo run -q --example bench  --release --features inline_never
259ms
```

#aside[
注意，我们在这里没有使用花哨的统计。尽管所寻找的效应非常低层，用 `/usr/bin/time` 就足以凭肉眼看出差别。因此有一条通用的建议：如果你测量的是相对差别（而不是绝对性能），就不必费心作纳秒级精度的计时，而应当让基准测试循环足够多次，使变化能为人所感知。
]

怎样解释这个差别？第一步是把 cargo 排除在外，制作两个二进制文件来比较：

```console
$ cargo build --example bench --release --features inline_never
$ cp ./target/release/examples/bench never
$ cargo build --example bench --release --features inline_always
$ cp ./target/release/examples/bench always
```

在 Linux 上，要快速评估任何程序的性能，最好的工具是 `perf stat`。它运行程序，并显示一批 CPU 层面的性能计数器，也许可以解释发生了什么。由于我们怀疑可能要怪指令缓存，就把缓存的计数器也包括进来：

```console
$ perf stat -e instructions,cycles,\
  L1-dcache-loads,L1-dcache-load-misses,L1-dcache-prefetches,\
  L1-icache-loads,L1-icache-load-misses,cache-misses \
  ./always
348ms

 6,396,754,995      instructions:u
 1,601,314,994      cycles:u
 1,600,621,170      L1-dcache-loads:u
         4,806      L1-dcache-load-misses:u
         4,402      L1-dcache-prefetches:u
        69,594      L1-icache-loads:u
           461      L1-icache-load-misses:u
         1,928      cache-misses:u

$ perf stat -e instructions,cycles,\
  L1-dcache-loads,L1-dcache-load-misses,L1-dcache-prefetches,\
  L1-icache-loads,L1-icache-load-misses,cache-misses \
  ./never
261ms

 Performance counter stats for './never':

 5,597,215,493      instructions:u
 1,199,960,402      cycles:u
 1,599,404,303      L1-dcache-loads:u
         4,612      L1-dcache-load-misses:u
         4,290      L1-dcache-prefetches:u
        62,268      L1-icache-loads:u
           603      L1-icache-load-misses:u
         1,675      cache-misses:u
```

`L1-icache-load-misses` 有一些差别，但 `instructions` 也有令人意外的差别。而且，`L1-icache-load-misses` 的差别很难评估，因为不清楚 `L1-icache-loads` 是什么。作为合理性检查，`dcache` 的统计数据相同，正如我们所料。

`perf` 从 CPU 获取真实的数据，而另一种方法是在模拟环境中运行程序。这就是 `cachegrind` 工具所做的事。有趣的事实：cachegrind 的主要作者是 #link("https://github.com/nnethercote")[\@nnethercote]，其 #link("https://nnethercote.github.io/perf-book/")[Rust Performance Book] 我们在上一篇文章中见过。来看看 `cachegrind` 怎样看待这个基准测试。

```console
$ valgrind --tool=cachegrind ./always
10s
 I   refs:      6,400,577,147
 I1  misses:            1,560
 LLi misses:            1,524
 I1  miss rate:          0.00%
 LLi miss rate:          0.00%

 D   refs:      1,600,196,336
 D1  misses:            5,549
 LLd misses:            4,024
 D1  miss rate:           0.0%
 LLd miss rate:           0.0%

 LL refs:               7,109
 LL misses:             5,548
 LL miss rate:            0.0%

$ valgrind --tool=cachegrind ./never
9s
 I   refs:      5,600,577,226
 I1  misses:            1,572
 LLi misses:            1,529
 I1  miss rate:          0.00%
 LLi miss rate:          0.00%

 D   refs:      1,600,196,330
 D1  misses:            5,553
 LLd misses:            4,024
 D1  miss rate:           0.0%
 LLd miss rate:           0.0%

 LL refs:               7,125
 LL misses:             5,553
 LL miss rate:            0.0%
```

注意，由于 `cachegrind` 模拟程序，它运行得慢得多。在这里，我们没有看到指令缓存未命中（I1 是第一级指令缓存，LLi 是最后一级指令缓存）有多大差别。我们确实看到指令缓存的引用次数有差别。注意，CPU 访问指令缓存的次数，应当与它执行的指令数相对应。把这个数字与 `perf` 交叉核对，可以看到 `perf` 和 `cachegrind` 在所执行的指令数上是一致的。它们也都认为 `inline_always` 版本执行了更多的指令。仍然很难说 perf 的 `sL1-icache-loads` 是什么意思。从名字来看，它应当对应于 `cachegrind` 的 `I refs`，但并不是。

总之，似乎有一件事值得进一步研究：为什么内联展开会改变所执行的指令数？内联展开其实并不改变 CPU 所运行的代码，所以指令数应当保持不变。那就来看看汇编吧！这里合适的工具是 #link("https://github.com/gnzlbg/cargo-asm")[cargo-asm]。

再列一次，这是我们要考察的函数：

```rust
fn go(tid: usize) {
  for _ in 0..100_000_000 {
    let &value = CELL.get_or_init(|| tid);
    assert!(value < N_THREADS);
  }
}
```

对 `get_or_init` 的调用会内联展开，而其中嵌套的对 `initialize` 的调用是否内联展开，取决于标志。

先看 `inline_never` 版本：

#listing(highlight: "9-16")[
```x86asm
  push    r14 ;
  push    rbx ; 序言
  push    rax ;
  mov     qword, ptr, [rsp], rdi
  mov     ebx, 100000001 ; 循环计数器
  mov     r14, rsp
  jmp     .LBB14_1
 .loop:
  cmp     qword, ptr, [rip, +, CELL+16], 8
  jae     .assert_failure
 .LBB14_1:
  add     rbx, -1
  je      .normal_exit
  mov     rax, qword, ptr, [rip, +, CELL]
  cmp     rax, 2
  je      .loop
  mov     rdi, r14
  call    once_cell::imp::OnceCell<T>::initialize
  jmp     .loop
 .normal_exit:
  add     rsp, 8 ;
  pop     rbx    ; 尾声
  pop     r14a   ;
  ret            ;
 .assert_failure:
  lea     rdi, [rip, +, .L__unnamed_12]
  lea     rdx, [rip, +, .L__unnamed_13]
  mov     esi, 35
  call    qword, ptr, [rip, +, core::panicking::panic@GOTPCREL]
  ud2
```
]

再看 `inline_always` 版本：

#listing(highlight: "23-31")[
```x86asm
  push    rbp  ;
  push    r15  ;
  push    r14  ;
  push    r13  ; 序言
  push    r12  ;
  push    rbx  ;
  sub     rsp, 24
  mov     r12, rdi
  xor     ebx, ebx
  mov     r13d, 1
  lea     r14, [rip, +, CELL]
  mov     rbp, qword, ptr, [rip, +, WaiterQueue::drop@GOTPCREL]
  mov     r15, qword, ptr, [rip, +, once_cell::imp::wait@GOTPCREL]
  jmp     .LBB10_1
 .LBB10_10:
  mov     qword, ptr, [rsp, +, 8], r14
  mov     qword, ptr, [rip, +, CELL+8], 1
  mov     qword, ptr, [rip, +, CELL+16], r12
  mov     qword, ptr, [rsp, +, 16], 2
  lea     rdi, [rsp, +, 8]
  call    rbp
 .loop:
  add     rbx, 1
  cmp     qword, ptr, [rip, +, CELL+16], 8
  jae     .assert_failure
 .LBB10_1:
  cmp     rbx, 100000000
  je      .normal_exit
  mov     rax, qword, ptr, [rip, +, CELL]
  cmp     rax, 2
  je      .loop
 .LBB10_3:
  mov     rax, qword, ptr, [rip, +, CELL]
 .LBB10_4:
  test    rax, rax
  jne     .LBB10_5
  xor     eax, eax
  lock    cmpxchg, qword, ptr, [rip, +, CELL], r13
  jne     .LBB10_4
  jmp     .LBB10_10
 .LBB10_5:
  cmp     rax, 2
  je      .loop
  mov     ecx, eax
  and     ecx, 3
  cmp     ecx, 1
  jne     .LBB10_8
  mov     rdi, r14
  mov     rsi, rax
  call    r15
  jmp     .LBB10_3
 .normal_exit:
  add     rsp, 24 ;
  pop     rbx     ;
  pop     r12     ;
  pop     r13     ; 尾声
  pop     r14     ;
  pop     r15     ;
  pop     rbp     ;
  ret
 .assert_failure:
  lea     rdi, [rip, +, .L__unnamed_9]
  lea     rdx, [rip, +, .L__unnamed_10]
  mov     esi, 35
  call    qword, ptr, [rip, +, core::panicking::panic@GOTPCREL]
  ud2
 .LBB10_8:
  lea     rdi, [rip, +, .L__unnamed_11]
  lea     rdx, [rip, +, .L__unnamed_12]
  mov     esi, 57
  call    qword, ptr, [rip, +, core::panicking::panic@GOTPCREL]
  ud2
```
]

我稍微编辑了代码，并高亮了构成基准测试主体的热循环。

观察汇编，可以看到以下几点：

- 代码大得多：确实内联展开了！
- 函数序言更大，编译器把更多由被调用者保存的寄存器压栈
- 函数尾声更大，编译器需要恢复更多寄存器
- 栈帧更大
- 编译器把 `initialize` 的一些代码提到了循环之前
- 在两种情形下，核心循环都非常紧凑，只有寥寥几条指令
- 核心循环是向上计数而不是向下计数，多出了一条 `cmp` 指令

注意，指令缓存极不可能影响正在运行的代码，因为它只是内存中彼此相邻的一小撮指令。另一方面，多出来的那条带有大立即数的 `cmp`，恰好说明了我们所观察到的额外指令数（循环运行 800\_000\_000 次）。

== 结论

要设计出能展示两种方案差别的基准测试，已经够难了。要解释这个差别就更难：可能有许多#link("https://en.wikipedia.org/wiki/Availability_heuristic")[唾手可得]的解释，但它们未必是真的。尽管如此，如今我们有大量有用的工具。两个突出的例子是 #link("https://perf.wiki.kernel.org/index.php/Tutorial")[perf] 和 #link("https://valgrind.org/docs/manual/quick-start.html")[valgrind]。工具并不总是正确的，最好让不同的工具相互核对，并与对问题的常识性理解相核对。

就内联展开而言，我们找到了把 `S` 内联展开到 `C` 中可能导致变慢的下列原因：

+ 内联展开可能使 `C` 使用更多寄存器。这意味着序言和尾声中会多出 push/pop 指令，它们还要使用栈内存。不内联展开时，这些指令藏在 `S` 中，只有当 `C` 真的调用 `S` 时才要为之付出代价，而不是每次调用 `C` 本身时都要付出。
+ 把第一点推广开来：如果 `S` 是在循环或 `if` 中调用的，编译器可能会把 `S` 的一些指令提到分支之前，从冷路径移到热路径。
+ 由于栈帧中有更多的局部变量和控制流需要应付，编译器可能会意外地劣化热循环。

如果你好奇在什么条件下指令缓存真的会成为问题，#link("https://www.scylladb.com/2017/07/06/scyllas-approach-improve-performance-cpu-bound-workloads/")[这篇极好的文章]讲了一个这样的例子。
