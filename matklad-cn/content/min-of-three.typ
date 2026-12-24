#import "../common.typ": *

= 三个数的最小值 <matklad-min-of-three>

#note[原文：#link("https://matklad.github.io/2017/03/12/min-of-three.html")[Min of Three]，2017 年 3 月 12 日发布。]

怎样求三个 `double` 数的最小值？也许会让你吃惊（至少我当时很吃惊）：做法不止一种，而且性能相差很大。利用 #link("https://en.wikipedia.org/wiki/Superscalar_processor")[CPU 级并行]，可以让这个简单的计算快上许多。

本文描述的现象，是在 Rust 论坛的#link("https://users.rust-lang.org/t/performance-issue-with-c-array-like-computation-2-times-worst-than-naive-java/9807")[这个帖子]里观察到的。弄清其中缘由的人不是我，我只是把它写下来 :)

我们用的是 Rust，不过语言并不重要，最初的程序是用 Java 写的。真正重要的是 CPU 架构。测量所用的笔记本电脑装的是 `i7-3612QM`。

== 测试对象

我们要测量的是#link("https://en.wikipedia.org/wiki/Dynamic_time_warping")[动态时间规整]（dynamic time warping）算法。它计算两个实数序列 `xs` 与 `ys` 之间的距离，与#link("https://en.wikipedia.org/wiki/Wagner%E2%80%93Fischer_algorithm")[编辑距离]或 #link("https://en.wikipedia.org/wiki/Needleman%E2%80%93Wunsch_algorithm")[Needleman–Wunsch 算法]非常相似，因为用的是同样的动态规划结构。

主要的方程是

```
dtw[i, j] =
    min(dtw[i-1, j-1], dtw[i, j-1], dtw[i-1, j]) + (xs[i] - ys[j])^2
```

也就是说，我们计算 `xs` 与 `ys` 每一对前缀之间的距离，所用的是三对较小前缀的距离。这个计算可以表示成一张表格，其中每一格依赖于另外三格：

#pic(image("figures/min3-table.png", alt: "动态规划的二维表格"))

不必显式地存储整张表格。每一行只依赖于上一行，所以同一时刻只需存储两行。

#pic(image("figures/min3-rows.png", alt: "动态规划只需两行"))

这个版本的 Rust 代码如下：

```rust
fn dtw(xs: &[f64], ys: &[f64]) -> f64 {
    // 为简单起见，假定两者等长
    assert_eq!(xs.len(), ys.len());
    let n = xs.len();
    let mut prev = vec![0f64; n + 1];
    let mut curr = vec![std::f64::MAX; n + 1];
    curr[0] = 0.0;

    for ix in 1..(n + 1) {
        std::mem::swap(&mut curr, &mut prev);
        curr[0] = std::f64::MAX;
        for iy in 1..(n + 1) {
            let d11 = prev[iy - 1];
            let d01 = curr[iy - 1];
            let d10 = prev[iy];

            // 枚举所有情形，
            // 求 d11、d01、d10 的最小值。
            let d = if d11 < d01 {
                if d11 < d10 { d11 } else { d10 }
            } else {
                if d01 < d10 { d01 } else { d10 }
            };

            let cost = {
                let t = xs[ix - 1] - ys[iy - 1];
                t * t
            };

            curr[iy] = d + cost;
        }
    }
    curr[n]
}
```

#link("http://play.rust-lang.org/?gist=3d42c67904441279c4cbb1708fb35a06&version=stable")[Rust playground 上的代码]

== 先作性能剖析

它快吗？如果在 `~/.cargo/config` 中写上

```toml
[build]
rustflags = "-C target-cpu=native"
```

并以 `--release` 模式编译，那么对两个长度为 10000 的随机序列，它要用 435 毫秒。

瓶颈在哪里？我们用 #link("https://perf.wiki.kernel.org/index.php/Main_Page")[`perf annotate`] 命令，看看主循环指令级的性能剖析结果：

```
   // 求三个数的最小值。
    0.00 :       vmovsd -0x8(%rax,%rsi,8),%xmm1
    0.00 :       vmovsd (%rax,%rsi,8),%xmm2
    0.06 :       vminsd %xmm2,%xmm1,%xmm3
    9.04 :       vminsd %xmm2,%xmm0,%xmm2
    0.00 :       vcmpltsd %xmm0,%xmm1,%xmm0
   22.70 :       vblendvpd %xmm0,%xmm3,%xmm2,%xmm0

   // 计算误差平方的惩罚。
    0.00 :       vmovsd -0x8(%r12,%r10,8),%xmm1
    0.00 :       vsubsd -0x8(%r13,%rsi,8),%xmm1,%xmm1
   11.01 :       vmulsd %xmm1,%xmm1,%xmm1

   // 把结果存入 `curr` 数组。
   // 注意 xmm0 在下一次迭代中怎样使用。
   22.81 :       vaddsd %xmm1,%xmm0,%xmm0
   10.67 :       vmovsd %xmm0,(%rdi,%rsi,8)
```

`perf annotate` 用的是 AT&T 汇编语法，也就是说，目标寄存器在右边。

`xmm0` 寄存器中是 `curr[iy]` 的值，它是在上一次迭代中算出的。`prev[iy - 1]` 和 `prev[iy]` 的值取到 `xmm1` 和 `xmm2` 中。注意，虽然原来的代码里有三个 `if` 表达式，汇编中却没有任何跳转，而是用两条 `min` 指令和一条 `blend` 指令选出最小值。尽管如此，按 `perf` 的说法，仍有相当一部分时间花在求最小值上。

== 优化

能做得更好吗？我们用 `min2` 函数递归地求三个元素的最小值：

```rust
fn min2(x: f64, y: f64) -> f64 {
    if x < y { x } else { y }
}

fn dtw(xs: &[f64], ys: &[f64]) -> f64 {
    // ...
            let d = min2(min2(d11, d01), d10);
    // ...
}
```

#link("http://play.integer32.com/?gist=c69968bb572f2973b1c314f92e4fb332&version=stable")[Rust playground 上的代码]

这个版本用时 430 毫秒，比第一版快了 5 毫秒，不错，但算不上惊艳。不过汇编看上去干净了些：

```
    0.00 :       vmovsd -0x8(%rax,%rsi,8),%xmm1
    0.28 :       vminsd %xmm0,%xmm1,%xmm0
   31.14 :       vminsd (%rax,%rsi,8),%xmm0,%xmm0

    0.06 :       vmovsd -0x8(%r12,%r10,8),%xmm1
    0.28 :       vsubsd -0x8(%r13,%rsi,8),%xmm1,%xmm1
   10.61 :       vmulsd %xmm1,%xmm1,%xmm1

   23.29 :       vaddsd %xmm1,%xmm0,%xmm0
   11.11 :       vmovsd %xmm0,(%rdi,%rsi,8)
```

到此为止，这还只是一篇相当乏味的、夹了些汇编的 Rust 博客文章。不过，让我们把最后这个版本稍微改动一下……

```rust
fn dtw(xs: &[f64], ys: &[f64]) -> f64 {
    // ...
            // 交换 d10 与 d01。
            let d = min2(min2(d11, d10), d01);
    // ...
}
```

#link("http://play.integer32.com/?gist=caf7609db82341fb7ccf13033738232e&version=stable")[Rust playground 上的代码]

这个版本只用 287 毫秒，大约是前一版的 1.5 倍快！可是汇编看上去几乎一模一样……

```
    0.08 :       vmovsd -0x8(%rax,%rsi,8),%xmm1
    0.17 :       vminsd (%rax,%rsi,8),%xmm1,%xmm1
   16.40 :       vminsd %xmm0,%xmm1,%xmm0

    0.00 :       vmovsd -0x8(%r12,%r10,8),%xmm1
    0.17 :       vsubsd -0x8(%r13,%rsi,8),%xmm1,%xmm1
   18.24 :       vmulsd %xmm1,%xmm1,%xmm1

   17.15 :       vaddsd %xmm1,%xmm0,%xmm0
   15.82 :       vmovsd %xmm0,(%rdi,%rsi,8)
```

唯一的区别是两条 `vminsd` 指令调换了次序。但它确实快得多。

== 一种可能的解释

一种可能的解释是 CPU 级并行与推测执行的协同作用。这是 #link("https://users.rust-lang.org/t/performance-issue-with-c-array-like-computation-2-times-worst-than-naive-java/9807/30?u=matklad")[\@krdln 和 \@vitalyd] 提出的。我不知道怎样去#link("https://en.wikipedia.org/wiki/Falsifiability")[证伪]它，但至少在我看来说得通！

设想一下，如果上面汇编中的 `vminsd %xmm0,%xmm1,%xmm0` 指令只是 `vmovsd %xmm1,%xmm0`，也就是说，我们根本不用上一次迭代的 `xmm0`！这对应于下面的更新规则：

#pic(image("figures/min3-par.png", alt: "并行更新"))

这条更新规则的重要性质是，CPU 可以并行地同时计算两格，因为 `curr[i]` 与 `curr[i + 1]` 之间没有数据依赖。

我们实际用的是 `vminsd %xmm0,%xmm1,%xmm0`，但如果 `xmm1` 小于 `xmm0`，它就等价于 `vmovsd %xmm1,%xmm0`。而情况往往正是这样：`xmm1` 中是上方格与对角格的最小值，所以它很可能小于左边单独的一格。此外，走对角路径的次数也比另外两条略多一些，这又加重了这种偏向。

所以看起来，CPU 能够推测执行 `vminsd`，并根据这个推测让后面的计算并行起来！是不是很棒？

== 进一步的方向

有意思的是，如果沿对角线更新各格，就能让计算真正并行：

#pic(image("figures/min3-diag.png", alt: "对角线更新"))

本文的#link("https://matklad.github.io/2017/03/18/min-of-three-part-2.html")[第二部分]将探讨这一点。

== 结论

尽管 Rust 是高级语言，源代码与生成的汇编之间仍有很强的对应关系。对源代码的小小调整，会带来汇编上的小小变化，而对性能的影响却可能很大。另外，`perf` 真好用！

就这些 :)
