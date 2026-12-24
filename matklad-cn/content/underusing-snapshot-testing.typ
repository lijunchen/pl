#import "../common.typ": *

= 快照测试用得还不够 <matklad-underusing-snapshot-testing>

#note[原文：#link("https://matklad.github.io/2025/04/15/underusing-snapshot-testing.html")[Underusing Snapshot Testing]，2025 年 4 月 15 日发布。]

我爱#link("https://ianthehenry.com/posts/my-kind-of-repl/")[快照测试]。我经常说这样的话：

#quote(block: true)[
如果需要测试什么，我就写性质测试/模糊测试/随机化测试。如果不能作模糊测试，我就写快照测试。
]

不过，今天我意识到，自己对快照测试用得还不够，而且可以进一步改进我的测试工作流程。

也许我也能改进你的工作流程？请往下读！

== 快照测试简介

快照测试的想法很简单。首先，把测试的结果转换为文本表示。然后，用文本 diff 把它与期望值作比较，后者以内联的字符串字面量来指定。最后，有工具可以#emph[自动]更新源代码中的字面量，使它与实际观察到的值相符。

就 API 而言，可以是这样的：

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

照这样写，测试会失败。然而，如果把它改成

```
- ).diff_fmt("2 + 2 = {}", .{result});
+ ).update().diff_fmt("2 + 2 = {}", .{result});
```

那么运行测试时，就会以副作用的形式更新源代码中的“标准”值。实际效果见#link("https://asciinema.org/a/rWrOXDber7UanR06XhoUZ4G4E")[这段终端录像]（请原谅我业余的 vim 水平）。

我在 #link("http://tigerbeetle.com")[TigerBeetle] 的博客上解释了怎样实现这种风格的 API：#display[#link("https://tigerbeetle.com/blog/2024-05-14-snapshot-testing-for-the-masses/")[Snapshot Testing For The Masses]]

== 排列

这种测试风格的主要好处是，它使软件易于改动。当需求改变，软件所处理的数据的形状随之改变时，只需要更新转换为字符串的函数。以更新模式重新运行一次测试，就会捕获新的测试输出。

今天，我需要写一个函数，它接受像 `1 3 2` 这样的数的排列，并把它转换为该排列在“所有排列的字典”中的序号（别问为什么）。例如，`1 3 2` 是三个数的排列中按字典序第二小的。

排列不会改变。数也不会改变。这里没有理由使用快照测试，所以我从简单的、基于 assert 的冒烟测试开始：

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

我不是完美的程序员，所以它当然在第二种情形失败了，得调试一下。我需要知道代码究竟以什么方式出了错，所以伸手去拿 `std.debug.print`，但接着想起，Zig 有 #display[`std.testing.expectEqualSlices`]它的工作正是打印有用的 diff。

于是，我把代码改为使用正规的断言，并发现我的 #display[`try permutation_decode(0, p[0..5]);`]得到的是 `0 0 0 0 0`。这没有多少帮助！理想情况下，我还想看到第三种情形的结果，说不定它更有启发性。

但第二种情形已经失败了，所以如果不注释掉代码或作类似的事，就到不了最后一种。然后，我还得在终端中捞取输出，离代码很远。上下文切换太多了！就在这时，我顿悟了。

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

以更新模式运行之后，得到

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

首先，没错，我的直觉是对的，最后一处失败，即得到 `3 2 1 0` 而不是 `4 3 2 1 0`，确实有启发性，它确切地告诉我有哪两处差一错误。

但这里更大的教训是，总的来说，现在调试起来容易得多了！注意，我们有了#emph[所有的]失败，它们就在你正看着的代码中，而不是在不相关的终端窗口中，而且每当你改动代码并重新运行测试时，这些失败都保持“实时”。

所以，即使预期需求不会改变，快照测试仍然可以加快开发速度，因为它使数据离你更近，使错误的结果立即可供细细剖析，并以反应式编程的风格缩短反馈回路！快照测试给了你可重复的 REPL！

== 附赠曲目

在技术上，本文已经结束了，但这里有一些隐藏内容。你也许会想起开头那句引文，并感到奇怪：为什么我在这里要费心写基于例子的测试，而不直接作模糊测试？答案是，几个基于例子的测试，对神奇的冒烟检查仍然有用！特别是，如果我把编码弄错，颠倒了排列的次序，模糊测试很可能会漏掉它，但如果我看到 `4 3 2 1 0` 的编码是 `119 = 5! - 1`，就会确信得多：这个东西确实在计算我想要的。#footnote[译注　原文此处作 `0 1 2 3 4`，与上面的测试不符，当为笔误。]

不过，我当然也有随机化测试！或者不如说，由于我的 N 很小，我有对我所关心的所有排列的#emph[穷举]测试，使用的是#display[#link("https://matklad.github.io/2021/11/07/generate-all-the-things.html")[生成一切]]中的技巧。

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
