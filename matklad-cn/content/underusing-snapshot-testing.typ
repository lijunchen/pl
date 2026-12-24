#import "../common.typ": *

= 快照测试用得还不够 <matklad-underusing-snapshot-testing>

#note[原文：#link("https://matklad.github.io/2025/04/15/underusing-snapshot-testing.html")[Underusing Snapshot Testing]，2025 年 4 月 15 日发布。]

我爱#link("https://ianthehenry.com/posts/my-kind-of-repl/")[快照测试]。我经常说这样的话：

#quote(block: true)[
如果需要测试什么，我就写性质测试/模糊测试/随机化测试。如果不能作模糊测试，我就写快照测试。
]

不过，今天我意识到，自己的快照测试用得还不够，测试的工作流程还可以进一步改进。

也许也能改进你的？请往下读！

== 快照测试简介

快照测试的想法很简单。首先，把测试的结果转换为文本。然后，用文本 diff 把它与期望值作比较，期望值就以字符串字面量的形式写在代码中。最后，有工具可以#emph[自动]更新源代码中的字面量，使它与实际得到的值相符。

API 可以是这样的：

```zig
const Snap = @import("./testing/snaptest.zig").Snap;
const snap = Snap.snap;

test "basic arithmetics" {
    const result = 2 + 2;

    try snap(@src(),
        \\2 + 2 = 5
    ).diff_fmt("2 + 2 = {}", .{result});
}
```

照这样写，测试会失败。但如果把它改成

```
- ).diff_fmt("2 + 2 = {}", .{result});
+ ).update().diff_fmt("2 + 2 = {}", .{result});
```

那么运行测试时，就会顺带更新源代码中的“标准”值。实际效果见#link("https://asciinema.org/a/rWrOXDber7UanR06XhoUZ4G4E")[这段终端录像]（请原谅我业余的 vim 水平）。

怎样实现这种风格的 API，我在 #link("http://tigerbeetle.com")[TigerBeetle] 的博客上讲过：#display[#link("https://tigerbeetle.com/blog/2024-05-14-snapshot-testing-for-the-masses/")[Snapshot Testing For The Masses]]

== 排列

这种测试风格的主要好处是，软件容易改动。需求变了，软件所处理的数据的形状也随之改变，这时只需要更新转换为字符串的函数，再以更新模式重新运行一次测试，新的输出就记录下来了。

今天，我需要写一个函数，它接受像 `1 3 2` 这样的排列，把它转换为“所有排列的字典”中的序号（别问为什么）。例如，在三个数的排列中，`1 3 2` 按字典序是第二小的。

排列不会变，数也不会变，这里没有理由使用快照测试，所以我先写了一个简单的、基于 assert 的冒烟测试：

```zig
test "permutation smoke" {
    var p: [5]u8 = undefined;
    assert(permutation_encode(&.{}) == 0);
    try permutation_decode(0, p[0..0]);

    assert(permutation_encode(&.{ 0, 1, 2, 3, 4 }) == 0);
    try permutation_decode(0, p[0..5]);
    assert(std.mem.eql(u8, p[0..5], &.{ 0, 1, 2, 3, 4 }));

    assert(permutation_encode(&.{ 4, 3, 2, 1, 0 }) == 119);
    try permutation_decode(119, p[0..5]);
    assert(std.mem.eql(u8, p[0..5], &.{ 4, 3, 2, 1, 0 }));
}
```

我不是完美的程序员，所以它在第二种情形当然就失败了，得调试一下。我想知道代码究竟错在哪里，正要去用 `std.debug.print`，忽然想起 Zig 有 #display[`std.testing.expectEqualSlices`，]它的工作正是打印有用的 diff。

于是我改用正规的断言，发现 #display[`try permutation_decode(0, p[0..5]);`]得到的是 `0 0 0 0 0`。这没有多大帮助！最好还能看到第三种情形的结果，说不定更能说明问题。

但第二种情形已经失败了，如果不注释掉一些代码，就到不了最后一种。然后，我还得在终端中捞取输出，离代码很远。上下文切换太多了！就在这时，我顿悟了。

我改用 `snaptest` 库来重写测试：

```zig
const Snap = @import("../testing/snaptest.zig").Snap;
const snap = Snap.snap;

test "permutation smoke" {
    var p: [5]u8 = undefined;
    assert(permutation_encode(&.{}) == 0);
    try permutation_decode(0, p[0..0]);
    try snap(@src(),
        \\
    ).diff_fmt("{any}", .{p[0..0]});

    assert(permutation_encode(&.{ 0, 1, 2, 3, 4 }) == 0);
    try permutation_decode(0, p[0..5]);
    try snap(@src(),
        \\
    ).diff_fmt("{any}", .{p[0..5]});

    assert(permutation_encode(&.{ 4, 3, 2, 1, 0 }) == 119);
    try permutation_decode(119, p[0..5]);
    try snap(@src(),
        \\
    ).diff_fmt("{any}", .{p[0..5]});
}
```

以更新模式运行一次，就得到

```zig
test "permutation smoke" {
    Snap.update_all = true;

    var p: [5]u8 = undefined;
    assert(permutation_encode(&.{}) == 0);
    try permutation_decode(0, p[0..0]);
    try snap(@src(),
        \\{  }
    ).diff_fmt("{any}", .{p[0..0]});

    assert(permutation_encode(&.{ 0, 1, 2, 3, 4 }) == 0);
    try permutation_decode(0, p[0..5]);
    try snap(@src(),
        \\{ 0, 0, 0, 0, 0 }
    ).diff_fmt("{any}", .{p[0..5]});

    assert(permutation_encode(&.{ 4, 3, 2, 1, 0 }) == 119);
    try permutation_decode(119, p[0..5]);
    try snap(@src(),
        \\{ 3, 2, 1, 0, 0 }
    ).diff_fmt("{any}", .{p[0..5]});
}
```

首先，没错，我的直觉是对的，最后一处失败，即得到 `3 2 1 0` 而不是 `4 3 2 1 0`，确实很能说明问题，我一看就知道是哪两处差一错误。

但更大的收获是，调试起来普遍容易多了！注意，#emph[所有的]失败都列了出来，就在你正看着的代码中，而不是在另外的终端窗口中。而且，每次改动代码并重新运行测试，这些失败都会“实时”更新。

所以，即使需求不会改变，快照测试仍然可以加快开发速度，因为它让数据离你更近，让错误的结果唾手可得，任你细细剖析，而且像反应式编程那样缩短了反馈回路！快照测试给了你一个可重复的 REPL！

== 附赠曲目

严格说来，本文已经结束了，但这里还有一些隐藏内容。想起开头那句引文，你也许会奇怪：为什么我要费心写基于例子的测试，而不直接作模糊测试？答案是，有几个基于例子的测试来冒冒烟，仍然有用！比如，如果我把编码弄错，颠倒了排列的次序，模糊测试很可能会漏掉，但如果我看到 `4 3 2 1 0` 的编码是 `119 = 5! - 1`，就放心多了：它确实在计算我想要的东西。#footnote[译注　原文此处作 `0 1 2 3 4`，与上面的测试不符，当为笔误。]

不过，我当然也有随机化测试！或者不如说，由于我的 N 很小，我对关心的所有排列作了#emph[穷举]测试，用的是#display[#link("https://matklad.github.io/2021/11/07/generate-all-the-things.html")[生成一切]]中的技巧。

这个测试如下：

```zig
test "permutation exhaustive" {
  const Gen = @import("../testing/exhaustigen.zig");
  for (0..permutation_max + 1) |n| {
    var g: Gen = .{};
    var counter: u8 = 0;
    while (!g.done()) : (counter += 1) {
      var pool: BoundedArray(u8, permutation_max) = .{};
      for (0..n) |i| pool.append_assume_capacity(@intCast(i));
      var permutation: BoundedArray(u8, permutation_max) = .{};

      assert(permutation.count() == 0);
      assert(pool.count() == n);
      for (0..n) |_| {
          const index = g.index(pool.const_slice());
          permutation.append_assume_capacity(pool.get(index));
          _ = pool.ordered_remove(index);
      }
      assert(permutation.count() == n);
      assert(pool.count() == 0);

      const code = permutation_encode(permutation.const_slice());
      assert(code == counter);

      var buffer: [permutation_max]u8 = undefined;
      try permutation_decode(code, buffer[0..n]);
      assert(std.mem.eql(u8, buffer[0..n], permutation.const_slice()));
    }
  }
}
```
