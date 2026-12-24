#import "../common.typ": *

= 三个数的最小值（二） <matklad-min-of-three-part-2>

#note[原文：#link("https://matklad.github.io/2017/03/18/min-of-three-part-2.html")[Min of Three Part 2]，2017 年 3 月 18 日发布。]

本文接续#link("https://matklad.github.io/2017/03/12/min-of-three.html")[前一篇文章]，继续针对 #link("https://en.wikipedia.org/wiki/Superscalar_processor")[CPU 级并行]，优化基于二维网格的动态规划算法。

== 前情提要

我们想让下面的代码跑得更快：

```rust
fn dtw(xs: &[f64], ys: &[f64]) -> f64 {
    // 为简单起见，假定两者等长
    assert_eq!(xs.len(), ys.len());
    let n = xs.len();
    let mut prev = vec![0f64; n + 1];
    let mut curr = vec![std::f64::MAX; n + 1];
    curr[0] = 0.0;

    for ix in 1..(n + 1) {
        ::std::mem::swap(&mut curr, &mut prev);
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

#link("http://play.rust-lang.org/?gist=3d42c67904441279c4cbb1708fb35a06&version=stable")[Rust playground 上的代码]（293 毫秒）

它计算两个 `double` 向量之间的#link("https://en.wikipedia.org/wiki/Dynamic_time_warping")[动态时间规整]距离，更新规则的结构如下：

#pic(image("figures/min3-table.png", alt: "动态规划的二维表格"))

在某份特定的输入数据上，这段代码用时 293 毫秒。前一篇文章说的是 435 毫秒，提速要归功于摩尔定律：我换了新 CPU :)

调整求三个元素最小值的方式，可以缩短运行时间：

```rust
fn min2(x: f64, y: f64) -> f64 {
    if x < y { x } else { y }
}

fn dtw(xs: &[f64], ys: &[f64]) -> f64 {
    // ...
            let d = min2(min2(d11, d10), d01);
    // ...
}
```

#link("http://play.rust-lang.org/?gist=caf7609db82341fb7ccf13033738232e&version=stable")[Rust playground 上的代码]（210 毫秒）

这个版本只用 210 毫秒，想来是因为：不必等当前行的前一个元素算好，就能求出上一行两个元素的最小值。

主循环的汇编如下（AT&T 语法，目标寄存器在右边）：

```
   18.32    vmovsd -0x8(%rax,%rsi,8),%xmm1
    0.00    vminsd (%rax,%rsi,8),%xmm1,%xmm1
    6.72    vminsd %xmm0,%xmm1,%xmm0
    4.64    vmovsd -0x8(%r12,%r10,8),%xmm1
    0.00    vsubsd -0x8(%r13,%rsi,8),%xmm1,%xmm1
    7.69    vmulsd %xmm1,%xmm1,%xmm1
   36.14    vaddsd %xmm1,%xmm0,%xmm0
   14.16    vmovsd %xmm0,(%rdi,%rsi,8)
```

详情请看#link("https://matklad.github.io/2017/03/12/min-of-three.html")[前一篇文章]！

== 并行计划

能不能让各格之间的依赖更松一些，从指令级并行中获益更多？如果不逐行填表，而是沿对角线填，会怎样？

#pic(image("figures/min3-diag-color.png", alt: "对角线更新"))

这样就要记住前#emph[两条]对角线，而不是前一行，但下一条对角线上的各格全都相互独立！理论上，编译器应该能用 #link("https://en.wikipedia.org/wiki/SIMD#Hardware")[SIMD 指令]，让计算真正并行。

== 实现计划

写出这种沿对角线的遍历需要一点技巧，因为要把向量的线性下标映射为对角线下标。

原来的下标是这样的：

```
        iy
       ---->
    | . . . .
 ix | . . . .
    | . . . .
    V . . . .
```

- `ix` 与 `iy` 是输入向量的下标。
- 外层循环对 `ix` 进行。
- 每次迭代要记住两行（代码中的 `curr` 与 `prev`）。

我们的宏大计划，则要把菱形的榫头塞进方形的卯眼：

```
   id
  ---->
 . . . .        |
   . . . .      | ix
     . . . .    |
       . . . .  V
```

- `id` 是对角线的下标。对角线的条数是行数的两倍。
- 外层循环对 `id` 进行。
- 每次迭代要记住三列（代码中的 `d1`、`d2`、`d3`）。
- 越过主对角线之后会发生一次相变。
- 由 `ix + iy = id` 可以推出 `iy`。

== 代码

实际的代码如下：

```rust
fn dtw(xs: &[f64], ys: &[f64]) -> f64 {
    assert_eq!(xs.len(), ys.len());
    let n = xs.len();
    let mut d1 = vec![0f64; n + 1];
    let mut d2 = vec![0f64; n + 1];
    let mut d3 = vec![0f64; n + 1];
    d2[0] = ::std::f64::MAX;

    for id in 1..(2 * n + 1) {
        ::std::mem::swap(&mut d1, &mut d2);
        ::std::mem::swap(&mut d2, &mut d3);

        let ix_range = if id <= n {
            d3[0] = ::std::f64::MAX;
            d3[id] = ::std::f64::MAX;
            1..id
        } else {
            (id - n..n + 1)
        };

        for ix in ix_range {
            let iy = id - ix;
            let d = min2(min2(d2[ix - 1], d2[ix]), d1[ix - 1]);
            let cost = {
                let t = xs[ix - 1] - ys[iy - 1];
                t * t
            };
            d3[ix] = d + cost;
        };
    }

    d3[n]
}
```

#link("http://play.rust-lang.org/?gist=4522cb9d4d0e95e9daa4b1f1d6a563b0&version=stable")[Rust playground 上的代码]（185 毫秒）

它用时 185 毫秒。主循环的汇编相当有趣：

```
    1.67    cmp    %rax,%rdx
    0.00    jbe    6d95
    1.95    lea    0x1(%rax),%rbx
    8.09    cmp    %rbx,%rdx
    0.98    jbe    6da4
    1.12    cmp    %rax,%r8
    0.00    jbe    6db3
    3.49    cmp    %r12,%rax
    0.00    jae    6de9
    9.07    cmp    %r12,%rcx
    0.00    jae    6dc5
    0.56    cmp    %rbx,%r9
    0.00    jbe    6dd7
    2.23    vmovsd (%r15,%rax,8),%xmm0
   11.72    vminsd 0x8(%r15,%rax,8),%xmm0,%xmm0
    2.09    vminsd (%r11,%rax,8),%xmm0,%xmm0
    2.51    vmovsd (%r14,%rax,8),%xmm1
    7.95    mov    -0x88(%rbp),%rdi
    3.07    vsubsd (%rdi,%rcx,8),%xmm1,%xmm1
    3.91    vmulsd %xmm1,%xmm1,%xmm1
   15.90    vaddsd %xmm1,%xmm0,%xmm0
    8.37    vmovsd %xmm0,0x8(%r13,%rax,8)
```

首先，这里看不到任何向量化的指令，代码执行的操作与前一版大致相同。此外，开头还多出一大堆分支指令。这些是这次没能消除的边界检查。有它们真是太好了：要是把我实现对角线下标时犯的“差一”错误全加起来，准会整数溢出！尽管如此，我们还是得到了一些提速。

能不能更进一步，在这里用上 SIMD 指令？目前 Rust 还没有显式生成 SIMD 指令的稳定办法（#link("https://internals.rust-lang.org/t/getting-explicit-simd-on-stable-rust/4380")[总有一天会变]）（更新：现在#link("https://doc.rust-lang.org/core/arch/index.html")[稳定版已有 SIMD] 了！），所以唯一的选择是不断调整源代码，直到 LLVM 看到向量化的机会。

== SIMD

边界检查本身并不会让代码慢多少，但它们会妨碍 LLVM 作向量化。那就让我们试探一下 `unsafe` 的深浅：

```rust
unsafe {
    let d = min2(
        min2(*d2.get_unchecked(ix - 1), *d2.get_unchecked(ix)),
        *d1.get_unchecked(ix - 1),
    );
    let cost = {
        let t =
            xs.get_unchecked(ix - 1) - ys.get_unchecked(iy - 1);
        t * t
    };
    *d3.get_unchecked_mut(ix) = d + cost;
}
```

#link("http://play.rust-lang.org/?gist=a7d7e447794eda6fef7b08a28c2c79da&version=stable")[Rust playground 上的代码]（52 毫秒）

这段代码有多丑，就有多快：只用了惊人的 52 毫秒！汇编里自然也看得到 SIMD：

```
    5.74    vmovupd -0x8(%r8,%rcx,8),%ymm0
    1.44    vminpd (%r8,%rcx,8),%ymm0,%ymm0
    7.66    vminpd -0x8(%r11,%rcx,8),%ymm0,%ymm0
    5.26    vmovupd -0x8(%rbx,%rcx,8),%ymm1
    7.66    vpermpd $0x1b,0x20(%r12),%ymm2
    5.26    vsubpd %ymm2,%ymm1,%ymm1
    7.66    vmulpd %ymm1,%ymm1,%ymm1
    8.61    vaddpd %ymm1,%ymm0,%ymm0
    2.39    vmovupd %ymm0,(%rdx,%rcx,8)
    2.39    vmovupd 0x18(%r8,%rcx,8),%ymm0
    5.74    vminpd 0x20(%r8,%rcx,8),%ymm0,%ymm0
    9.09    vminpd 0x18(%r11,%rcx,8),%ymm0,%ymm0
    0.96    vmovupd 0x18(%rbx,%rcx,8),%ymm1
    4.78    vpermpd $0x1b,(%r12),%ymm2
    3.83    vsubpd %ymm2,%ymm1,%ymm1
    3.83    vmulpd %ymm1,%ymm1,%ymm1
   10.53    vaddpd %ymm1,%ymm0,%ymm0
    4.78    vmovupd %ymm0,0x20(%rdx,%rcx,8)
```

== 安全的 SIMD

怎样用安全的 Rust 得到同样的结果？一种可能是用迭代器，但那样写出来的代码会相当难看，因为需要许多层嵌套的 `.zip`。所以我们来试一个简单的技巧：把边界检查提升到循环之外。想法是把这样的代码

```rust
for i in 0..n {
    assert i < xs.len();
    xs.get_unchecked(i);
}
```

变换成这样：

```rust
assert xs.len() < n;
for i in 0..n {
    xs.get_unchecked(i);
}
```

在 Rust 中，只要在循环之前显式地对缓冲区取切片就行了：

```rust
let ix_range = if id <= n {
    d3[0] = ::std::f64::MAX;
    d3[id] = ::std::f64::MAX;
    1..id
} else {
    (id - n..n + 1)
};

let ix_range_1 = ix_range.start - 1..ix_range.end - 1;
let dn = ix_range.end - ix_range.start;

let d1 = &d1[ix_range_1.clone()];
let d2_0 = &d2[ix_range.clone()];
let d2_1 = &d2[ix_range_1.clone()];
let d3 = &mut d3[ix_range.clone()];
let xs = &xs[ix_range_1.clone()];
let ys = &ys[id - ix_range.end..id - ix_range.start];

// 循环中访问的所有缓冲区
// 长度都相同
assert!(
    d1.len() == dn && d2_0.len() == dn && d2_1.len() == dn
    && d3.len() == dn && xs.len() == dn && ys.len() == dn
);

for i in 0..dn { // 所以希望 LLVM 能消除边界检查。
    let d = min2(min2(d2_0[i], d2_1[i]), d1[i]);
    let cost = {
        let t = xs[i] - ys[ys.len() - i - 1];
        t * t
    };
    d3[i] = d + cost;
};
```

#link("http://play.rust-lang.org/?gist=65a707923aa0d49aa06e84c509c83bed&version=stable")[Rust playground 上的代码]（107 毫秒）

这比最好的安全版本确实有所改进，但仍比 unsafe 版本慢一倍。看来还留着一些边界检查！可以有选择地用 `unsafe` 替换某些下标操作，把它们找出来。

结果发现，只有 `ys` 仍在检查！

```rust
let t = xs[i] - unsafe { ys.get_unchecked(ys.len() - i - 1) };
```

#link("http://play.rust-lang.org/?gist=d735daf2993acd1286d399c813546c71&version=stable")[Rust playground 上的代码]（52 毫秒）

如果只对 `ys` 使用 `unsafe`，性能就全回来了。

LLVM 难以应付对 `ys` 的反向迭代，不过修正很容易：在函数开头把它反转一次就行了：

```rust
let ys_rev: Vec<f64> = ys.iter().cloned().rev().collect();
```

#link("http://play.rust-lang.org/?gist=6f6bcf941df819d10f8fa688f86765ad&version=stable")[Rust playground 上的代码]（50 毫秒）

== 结论

我们用安全的 Rust，从将近 300 毫秒降到了仅 50 毫秒，成绩相当可观！不过，得到的代码相当脆弱，稍有改动就可能无法触发向量化。

还要明白一点：为了用上 SIMD，我们不得不改变底层的算法。这种事，再聪明的编译器也做不到！
