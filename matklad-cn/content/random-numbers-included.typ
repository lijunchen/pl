#import "../common.typ": *

= 随机数含端点 <matklad-random-numbers-included>

#note[原文：#link("https://matklad.github.io/2025/03/31/random-numbers-included.html")[Random Numbers Included]，2025 年 3 月 31 日发布。]

我最近在做 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2798")[TigerBeetle 的 PRNG API]，有了意外的发现！虽然大多数 API 最适合使用“半开”区间，#display[`for(int i = 0; i < n; i++)`，]但随机数似乎真的最适合使用闭区间 `≤n`。

#emph[第一]，闭区间意味着，真的可以生成可能的最大数：

```zig
prng.range_inclusive(
    u32,
    math.intMax(u32) - 9,
    math.intMax(u32),
);
```

这个调用生成十个最大的 `u32` 之一。使用不含端点的区间时，就不得不生成 `u64`，再向下转型。

#emph[第二]，闭区间消除了出现微妙崩溃的可能性。不可能生成#emph[小于]零的随机数，所以不含端点的 API 会 panic。下面这个可能崩溃！#display[`rng.random_range(..n)`]

#emph[第三]，作为上一条的反面，把 `-1` 推到调用处，就使得存在非零的前置条件这件事一目了然：

```zig
const replica = prng.int_inclusive(u8, replica_count - 1);
```
