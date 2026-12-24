#import "../common.typ": *

= 随机数含端点 <matklad-random-numbers-included>

#note[原文：#link("https://matklad.github.io/2025/03/31/random-numbers-included.html")[Random Numbers Included]，2025 年 3 月 31 日发布。]

我最近在做 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2798")[TigerBeetle 的 PRNG API]，有了意外的发现！虽然大多数 API 最适合使用“半开”区间，#display[`for(int i = 0; i < n; i++)`，]但随机数似乎真的最适合使用闭区间，即 `≤n`。

#emph[第一]，用闭区间，才真的能生成最大的那个数：

```zig
prng.range_inclusive(
    u32,
    math.intMax(u32) - 9,
    math.intMax(u32),
);
```

这个调用生成十个最大的 `u32` 之一。如果区间不含端点，就只好先生成 `u64`，再向下转型。

#emph[第二]，闭区间不会有隐蔽的崩溃。不可能生成#emph[小于]零的随机数，所以不含端点的 API 会 panic。下面这个就可能崩溃！#display[`rng.random_range(..n)`]

#emph[第三]，这一条是上一条的另一面：把 `-1` 推到调用处，就能一眼看出，这里有非零的前置条件：

```zig
const replica = prng.int_inclusive(u8, replica_count - 1);
```
