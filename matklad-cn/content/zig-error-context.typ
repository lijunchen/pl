#import "../common.typ": *

= 最小可行的 Zig 错误上下文 <matklad-zig-error-context>

#note[原文：#link("https://matklad.github.io/2026/05/03/zig-error-context.html")[Minimal Viable Zig Error Contexts]，2026 年 5 月 3 日发布。]

```zig
fn process_file(io: Io, path: []const u8) !void {
    errdefer log.err("path={s}", .{path});

    const fd = try Io.Dir.cwd().openFile(io, path, .{});
    defer fd.close(io);

    // ...
}
```

Zig 开箱即提供了最小而充分的错误#emph[处理]设施，即#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[强类型的错误码]。错误的#emph[报告]则留给用户。惯用的解决办法是传入 `Diagnostics` 输出参数（“接收器”），以便按需物化人可阅读的字符串。

诊断信息模式对“生产”代码效果很好，但对更像脚本的代码来说，相对于单纯的 #display[`try fallible()`]这个默认选项，它增加了太多摩擦。而后者在失败时给出的信息当然不够理想：

```
λ zig build
error: FileNotFound
~/.cache/zig/p/../lib/std/Io/Threaded.zig:4866:35: 0x1044126c7 in dirOpenFilePosix (fail)
                        .NOENT => return error.FileNotFound,
                                  ^
~/.cache/zig/p/../lib/std/Io/Dir.zig:578:5: 0x104347d8b in openFile (fail)
    return io.vtable.dirOpenFile(io.userdata, dir, sub_path, options);
    ^
~/fail/main.zig:10:16: 0x10443da5f in f (fail)
    const fd = try Io.Dir.cwd().openFile(io, path, .{});
               ^
~/fail/main.zig:6:5: 0x10443db47 in main (fail)
    try process_file(io, "data.txt");
    ^
```

错误轨迹有帮助，但知道是#emph[哪个]文件有问题更有帮助。

要在成熟的诊断接收器模式与单纯的 try 之间找到中间地带，第一次尝试是这样的：

```zig
const fd = dir.openFile(io, path, .{}) catch |err| {
    log.err("failed to open file '{s}': {t}", .{path, err});
    return err;
}
```

不令人满意。摩擦很大，需要想出听起来合理的错误信息，代码的“正常路径”变得晦涩，而且需要对每个可能失败的操作重复这样做。

上述代码的“更糟即更好”版本是

```zig
errdefer log.err("path={s}", .{path});
const fd = try dir.openFile(io, path, .{});
```

也就是说，只以 `key=value` 对的形式记录错误的上下文，并由 `errdefer` 来守卫。结果不漂亮，但还过得去：

```
λ zig build
error: path=./data.txt
error: FileNotFound
~/.cache/zig/p/../lib/std/Io/Threaded.zig:4866:35: 0x1044126c7 in dirOpenFilePosix (fail)
                        .NOENT => return error.FileNotFound,
                                  ^
~/.cache/zig/p/../lib/std/Io/Dir.zig:578:5: 0x104347d8b in openFile (fail)
    return io.vtable.dirOpenFile(io.userdata, dir, sub_path, options);
    ^
~/fail/main.zig:10:16: 0x10443da5f in f (fail)
    const fd = try Io.Dir.cwd().openFile(io, path, .{});
               ^
~/fail/main.zig:6:5: 0x10443db47 in main (fail)
    try process_file(io, "data.txt");
    ^
```

摩擦大大减小了：

- 除了现有的变量名之外，不必想出任何错误信息。
- 不必改动任何一个 `try`。
- 上下文是按块设置的。如果函数对某个文件作好几个可能失败的操作，只需要指定一次路径。
- 上下文是“可伸缩的”，调用栈中的每个函数都可以加上自己的上下文。

不过，有一个巨大的缺点：即使后来处理了错误，也会记录下错误信息。这在 Zig 0.16 中尤其重要，在那里，取消（#link("https://www.open-std.org/jtc1/sc22/wg21/docs/papers/2019/p1677r2.pdf")[意外之喜式的成功]）是任何作 IO 的操作都可能出现的错误，而它是用来处理的，不是用来报告的。

#divider

推广一下：

- 正常路径给所有进行中的操作加上上下文。
- 错误则把当前的上下文物化。

与在错误发生时逐个装饰它们相比，这确实感觉像是更好的错误管理策略。我想知道，哪些语言特性有助于这种风格？

这篇文章 #display[#link("https://goldstein.lol/posts/error-progress/")]相当令人信服地论证说，答案也许是“没有”？
