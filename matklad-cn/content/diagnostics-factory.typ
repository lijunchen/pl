#import "../common.typ": *

= 诊断信息工厂 <matklad-diagnostics-factory>

#note[原文：#link("https://matklad.github.io/2026/02/16/diagnostics-factory.html")[Diagnostics Factory]，2026 年 2 月 16 日发布。]

在 #display[#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[#emph[用于控制流的错误码]]]中，我解释了 Zig 的强类型错误码解决了错误管理中“处理”的那一半，而把“报告”留给用户。今天，我想介绍自己对报告问题（即向用户显示有用的错误信息）的默认做法。

这种做法最好用否定的方式来描述：#emph[避免]考虑错误的载荷，以及错误应当是什么类型。应当提供一组用来构造错误的函数。

举个具体的例子，在 TigerBeetle 的 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.73/src/tidy.zig#L54-L188")[`tidy.zig`]（项目特有的 lint 脚本，这是另一种有用的元模式）中，我们这样定义错误：

```zig
const Errors = struct {
    pub fn add_long_line(
        errors: *Errors,
        file: SourceFile,
        line_index: usize,
    ) void { ... }

    pub fn add_banned(
        errors: *Errors,
        file: SourceFile,
        offset: usize,
        banned_item: []const u8,
        replacement: []const u8,
    ) void { ... }

    pub fn add_dead_declaration(...) void { ... }

    ...
};
```

而调用处是这样的：

```zig
fn tidy_file(file: SourceFile, errors: *Errors) void {
    // ...
    var line_index: usize = 0;
    while (lines.next()) |line| : (line_index += 1) {
        const line_length = line_length(line);
        if (line_length > 100 and !contains_url(line)) {
            errors.add_long_line(file, line_index);
        }
    }
}
```

在这个例子中，我收集多个错误，所以不立即返回。快速失败则会是这样的：

```zig
errors.add_long_line(file, line_index);
return error.Tidy;
```

注意，错误码有意与所产生的具体错误无关。

#divider

这种解决办法的一些有意思的性质：

- 错误的表示是一组构造函数，调用代码不关心里面#emph[真正]发生了什么。这就是为什么错误工厂是我的#emph[默认]解决办法：不必事先弄清要用错误来做什么，以后也可以改变主意。
- 有一个自然的地方，可以把信息从产生错误处可用的形式，转换为对用户有用的形式。在上面的 `add_banned` 中，调用者传入文件中的绝对偏移量，在内部把它解析为行号和列号（诀窍：用 `line_index` 表示从 0 开始的内部下标，用 `line_number` 表示用户可见的、从 1 开始的行号）。把它与传统的“以和类型表示错误”的做法作对比，在那里，直接构造变体与调用辅助函数之间，有明显的语法不连续性。
- 这种语法上的统一，又使得可以容易地用 grep 找出所有的错误位置：#display[`rg 'errors.add_'`。]
- 类似地，有一个集中的地方枚举了所有可能的错误（这既可以是优点，也可以是缺点）。

一个不那么平凡的性质是，这种结构使多态成为可能。事实上，在 `tidy.zig` 的代码中，错误有两种不同的表示。运行脚本时，错误直接输出到 stderr。但在测试它时，错误收集到内存中的缓冲区：

```zig
pub fn add_banned(
    errors: *Errors,
    file: SourceFile,
    offset: usize,
    banned_item: []const u8,
    replacement: []const u8,
) void {
    errors.emit(
        "{s}:{d}: error: {s} is banned, use {s}\n",
        .{
            file.path, file.line_number(offset),
            banned_item, replacement,
        },
    );
}

fn emit(
    errors: *Errors,
    comptime fmt: []const u8,
    args: anytype,
) void {
    comptime assert(fmt[fmt.len - 1] == '\n');
    errors.count += 1;
    if (errors.captured) |*captured| {
        captured.writer(errors.gpa).print(fmt, args)
            catch @panic("OOM");
    } else {
        std.debug.print(fmt, args);
    }
}
```

没有包含所有错误的巨大的 `union(enum)`，因为目前的用例不需要它。

这种模式可以进一步扩展为成熟的诊断框架，带有错误构建器、源码区间、ANSI 颜色等等，但这偏离了这里的主要想法：即使在“小规模编程”时，避免直接构造枚举，而规定必须经过中间的函数调用，也可能是好主意。

#divider

这里还有两点元观察：

#emph[第一]，整个模式当然就是两个类型的和与两个函数的积之间的对偶性的体现（访问者模式）

```rust
fn foo() -> Result<T, E>;

fn bar(ok: impl FnOnce(T), err: impl FnOnce(E));
```

```rust
enum Result<T, E> {
    Ok(T),
    Err(E),
}

trait Result<T, E> {
    fn ok(self, T);
    fn err(self, E);
}
```

#emph[第二]，每个抽象都是一层薄膜，分隔着两大片代码。任何接口都有两面，一面是呈现给用户的、熟悉的一面，另一面是呈现给实现者的、隐藏的一面。语言的默认机制往往推动你对两者使用同一种构造，但这可能不够理想。抽象的使用者与提供者对最优接口意见不一，并各自独立地演化，这是自然的。对错误使用单个大枚举，会把产生错误的代码与报告错误的代码耦合起来，因为它们必须在中间相遇。相比之下，工厂的解决办法对生产者是最优的（他们真的只要把手头已有的东西传进去，不需要对数据作任何额外的加工），而对消费者则是灵活的。
