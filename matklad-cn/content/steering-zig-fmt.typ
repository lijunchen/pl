#import "../common.typ": *

= 引导 zig fmt <matklad-steering-zig-fmt>

#note[原文：#link("https://matklad.github.io/2026/05/08/steering-zig-fmt.html")[Steering Zig Fmt]，2026 年 5 月 8 日发布。]

关于有效地使用 `zig fmt` 的两条诀窍。如果你在编写 Zig，或者在实现代码格式化工具，请读本文。

对我来说，`zig fmt` 比我用过的任何其他格式化工具都好：`rustfmt`、IntelliJ 中的那个、`deno fmt`。`zig fmt` 是可以引导的。对每一种语法构造，它都有好几种可能的布局方式。至于使用哪一种，则通过查看文件中的现状来选择。

给出一对例子更容易说明：

```zig
    f(1, 2,
      3);

// -> zig fmt ->

    f(1, 2, 3);
```

```zig
    f(1, 2,
      3,);

// -> zig fmt ->

    f(
        1,
        2,
        3,
    );
```

取决于尾随逗号，函数调用会格式化为单独一行，或者每个参数一行。

在实践中，它是这样运作的：由你#emph[决定]想怎样给代码布局，加上几个 `,`，按下重新格式化的快捷键（#link("https://matklad.github.io/2024/10/08/two-tips.html#s-1")[我的是 #kbd(", p")]），其余的由 `zig fmt` 来做。对我来说，这比由格式化工具来猜测的替代方案效果更好。出色的格式，90% 在于逻辑块之间的空行，以及有品味地选择中间变量，所以不妨重视关键的选择，而不是消除它们。

我还知道一个不平凡的格式定制点：数组的分列布局：

```zig
    .{ 1, 2, 3,
       4, 5, 6, 7, 8, 9, 10, 11,  };
```

你会以为，尾随逗号会导致每行一个数的布局，但对数组，`zig fmt` 还会留意第一个换行。在这个例子中，换行出现在前三项之后，所以得到每行三个数，并且对齐：

```zig
    .{
        1,  2,  3,
        4,  5,  6,
        7,  8,  9,
        10, 11,
    };
```

多酷啊！

此外，明智地使用 `++`（#link("https://ziglang.org/documentation/0.16.0/#:~:text=a%20++%20b")[数组拼接]），可以改变每行的项数。当需要把 `--key` `value` 对传给子进程时，我经常采用这样的格式：

```zig
try run(&(.{ "aws", "s3", "sync", path, url } ++ .{
    "--include",            "*.html",
    "--include",            "*.xml",
    "--metadata-directive", "REPLACE",
    "--cache-control",      "max-age=0",
}));
```
