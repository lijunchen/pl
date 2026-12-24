#import "../common.typ": *

= 诊断信息工厂 <matklad-diagnostics-factory>

#note[原文：#link("https://matklad.github.io/2026/02/16/diagnostics-factory.html")[Diagnostics Factory]，2026 年 2 月 16 日发布。]

在 #display[#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[#emph[用于控制流的错误码]]]中，我解释过，错误管理有“处理”和“报告”两半，Zig 的强类型错误码解决了前一半，后一半则留给使用者。今天，我想介绍自己在报告这一半上的默认做法，也就是怎样向用户显示有用的错误信息。

这种做法最好反过来说：#emph[不要]去想错误该带什么载荷、该是什么类型，而是提供一组用来构造错误的函数。

举个具体的例子，TigerBeetle 的 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.73/src/tidy.zig#L54-L188")[`tidy.zig`]（这是项目自己的 lint 脚本，也是另一种有用的元模式）是这样定义错误的：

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

在这个例子中，我要收集多个错误，所以不立即返回。如果要一出错就失败，则是这样的：

```zig
errors.add_long_line(file, line_index);
return error.Tidy;
```

注意，返回的错误码有意与具体是什么错误无关。

#divider

这种解决办法有一些有意思的性质：

- 错误的表示就是一组构造函数，调用代码不关心里面#emph[究竟]发生了什么。正因如此，错误工厂是我的#emph[默认]做法：不必事先想好要拿错误来做什么，以后也可以改变主意。
- 在产生错误的地方，信息是一种形式；要对用户有用，则需要另一种形式。这种转换现在有了自然的去处。在上面的 `add_banned` 中，调用者传入文件中的绝对偏移量，函数内部再把它解析为行号和列号（诀窍：用 `line_index` 表示内部从 0 开始的下标，用 `line_number` 表示给用户看的、从 1 开始的行号）。相比之下，按传统的“以和类型表示错误”的做法，直接构造变体与调用辅助函数，在语法上完全是两回事。
- 语法统一之后，用 grep 就能轻松找出所有报错的地方：#display[`rg 'errors.add_'`。]
- 同样，所有可能的错误都集中列在一处（这可以算优点，也可以算缺点）。

还有一个不那么显而易见的性质：这种结构使多态成为可能。事实上，在 `tidy.zig` 的代码中，错误有两种不同的表示。运行脚本时，错误直接输出到 stderr；而测试脚本时，错误收集到内存中的缓冲区里：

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

这里没有把所有错误都装进一个巨大的 `union(enum)`，因为目前用不着。

这种模式还可以进一步扩展，发展为成熟的诊断框架，带有错误构建器、源码区间、ANSI 颜色等等，但那已经偏离了本文的主旨：即使是“小规模编程”，最好也不要直接构造枚举，而要规定必须经过中间的一次函数调用。

#divider

这里还有两点元观察：

#emph[第一]，整个模式当然就是一种对偶性的体现：两个类型的和，与两个函数的积（访问者模式）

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

#emph[第二]，每个抽象都是一层薄膜，隔开了两大片代码。任何接口都有两面：一面呈现给使用者，为人所熟悉；另一面呈现给实现者，藏而不见。语言的默认机制往往促使你在两面都用同一种构造，但这未必最好。抽象的使用者与提供者，对什么是最优的接口意见不一，各自独立演化，这很自然。用一个大枚举来表示错误，会把产生错误的代码与报告错误的代码耦合起来，因为两者必须在中间碰头。相比之下，工厂的做法对生产者是最优的（真的只要把手头已有的东西传进去就行，不需要对数据作任何额外的加工），对消费者则是灵活的。
