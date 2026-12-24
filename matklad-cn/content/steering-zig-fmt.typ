#import "../common.typ": *

= 引导 zig fmt <matklad-steering-zig-fmt>

#note[原文：#link("https://matklad.github.io/2026/05/08/steering-zig-fmt.html")[Steering Zig Fmt]，2026 年 5 月 8 日发布。]

怎样用好 `zig fmt`，这里有两条诀窍。如果你在编写 Zig，或者在实现代码格式化工具，请读一读。

对我来说，`zig fmt` 比我用过的任何其他格式化工具都好，不管是 `rustfmt`、IntelliJ 自带的，还是 `deno fmt`。`zig fmt` 是可以引导的。对每一种语法构造，它都有好几种布局方式，至于用哪一种，就看文件现在是怎么写的。

举两个例子更容易说明：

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

函数调用是格式化为一行，还是每个参数占一行，取决于有没有尾随逗号。

实际用起来是这样的：想怎样布局，由你#emph[决定]，加上几个 `,`，按下重新格式化的快捷键（#link("https://matklad.github.io/2024/10/08/two-tips.html#s-1")[我的是 #kbd(", p")]），其余的由 `zig fmt` 来做。对我来说，这比让格式化工具去猜要好。出色的格式，90% 在于逻辑块之间的空行，以及有品味地选择中间变量，所以不妨把这些关键的选择留给人来做，而不是把它们都去掉。

我还知道一处不那么简单的格式定制，就是数组的分列布局：

```zig
    .{ 1, 2, 3,
       4, 5, 6, 7, 8, 9, 10, 11,  };
```

你也许以为，有了尾随逗号，就会每行一个数，但对数组，`zig fmt` 还会留意第一个换行。在这个例子中，换行出现在前三项之后，所以就是每行三个数，而且对齐：

```zig
    .{
        1,  2,  3,
        4,  5,  6,
        7,  8,  9,
        10, 11,
    };
```

多酷啊！

此外，巧妙地使用 `++`（#link("https://ziglang.org/documentation/0.16.0/#:~:text=a%20++%20b")[数组拼接]），可以让每行的项数不同。需要把 `--key` `value` 对传给子进程时，我经常用这样的格式：

```zig
try run(&(.{ "aws", "s3", "sync", path, url } ++ .{
    "--include",            "*.html",
    "--include",            "*.xml",
    "--metadata-directive", "REPLACE",
    "--cache-control",      "max-age=0",
}));
```
