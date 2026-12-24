#import "../common.typ": *

= 用于控制流的错误码 <matklad-error-codes-for-control-flow>

#note[原文：#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[Error Codes for Control Flow]，2025 年 11 月 6 日发布。]

今天有两个想法：

- 向用户显示错误信息，与根据特定的错误条件来分支，是错误处理的不同方面。
- 在 Zig 中，错误集是强类型的错误码，而不是穷人的和类型。

换句话说，值得把诊断报告与（字面意义上的）错误处理分开来思考。任何错误一般都有两个去处。可以把错误向上冒泡到隔离边界，并呈现给操作者（例如，作为 HTTP 500 消息，或 stderr 输出）。也可以采取适当的恢复动作来处理错误。

对第一种情形（报告），往往只要错误是知道怎样呈现自己的接口，就足够了。陷阱在于，呈现的接口不是固定的：HTML 输出不同于终端输出。如果事先知道最终的去处，通常立即渲染错误更简单。否则，可以把错误做成结构化的积类型，允许（要求）用户完全控制其呈现（错误信息的本地化是很好的直觉泵）。

如果需要根据错误来#emph[分支]以处理它，一般就需要和类型。不过有趣的是，在栈的上方，所有调用处的分支数目总是有限的，所以，就像精简的报告类型可以只包含最终的呈现形式一样，精简的处理类型可以只是所有不同代码路径的枚举，即错误码。

与往常一样，Zig 的设计发人深省（也令人不安）。这门语言处理了“处理”的部分，而把几乎全部的报告留给用户。Zig 用类型系统来修正错误码的问题，大体上保持运行时语义不变。

在 C 中，错误码是带内的，很容易把有效的结果与错误码混淆（例如，意外地执行 `kill(-1)`）。Zig 使用经过类型检查的错误联合：#display[`ReadError!usize`，]它要求用 `catch` 显式地拆包。错误码容易因疏忽而遭到忽略，但由于编译器知道哪些值是错误，Zig 要求用特殊的形式来忽略错误：#display[`catch {}`]

一个不错的细节是，虽然 Zig 要求显式地丢弃所有未使用的值，但丢弃非错误值需要不同的语法：

```zig
pub fn main() void {
    _ = can_fail();
    // ^ 错误：丢弃了错误联合

    can_fail() catch {};
    // ^ 错误：类型不相容：'u32' 与 'void'

    _ = can_fail() catch {};
    // 可以。
}

fn can_fail() !u32 {
    return error.Nope;
}
```

这可以防止一种常见的错误：最初忽略了不会失败的函数的结果，但后来这个函数增加了失败的路径，而错误就悄无声息地遭到忽略。这就是#link("https://docs.rs/powerletters/latest/powerletters/fn.I.html")[“强力字母” I]！

顺便说一下，#link("https://internals.rust-lang.org/t/use-of-must-use-in-the-standard-library/15425/14")[我过去不确定]，最好是用 `#[must_use]` 来标注特定的 API，还是反过来，像 Swift 那样要求使用所有的返回值。我担心的是，加入大量平凡的丢弃，会使起承重作用的丢弃淹没在噪声中。在使用 Zig 之后，我可以自信地说，平凡的丢弃很少发生，不成问题（但在语法上把丢弃值与丢弃错误分开，当然有帮助）。这并不意味着给现有的语言改装强制使用值的规则是好主意！这么剧烈的改变，通常会使许多先前合理的 API 设计选择在事后失效。

Zig 还进一步利用类型系统来跟踪 API 可能返回#emph[哪些]错误：

```zig
pub fn readSliceAll(
    r: *Reader,
    buffer: []u8,
) error{ReadFailed, EndOfStream}!void {
    const n = try readSliceShort(r, buffer);
    if (n != buffer.len) return error.EndOfStream;
}

pub fn readSliceShort(
    r: *Reader,
    buffer: []u8,
) error{ReadFailed}!usize {
    // ...
}
```

这种跟踪既有加法的作用（调用两个函数会取错误集的并），又有减法的作用（函数可以处理一部分错误，并传播其余的）。Zig 还利用其全程序编译模型，允许完全推断错误集。也正是封闭世界模型，使得可以把无歧义的数字码赋给符号化的错误常量，这又使得可以有包罗一切的 `anyerror` 类型。

但从错误值中得到的只有符号名。这门语言没有附带任何一等的报告设施，而是用诊断接收器模式在带外传达诊断信息：

```zig
/// 把给定的切片按 ZON 作语法分析。
pub fn fromSlice(
    T: type,
    gpa: Allocator,
    source: [:0]const u8,
    diag: ?*Diagnostics,
) error{ OutOfMemory, ParseZon }!T {
    // ...
}
```

如果调用者想处理错误，就传入 `null` 接收器，并对错误值作 `switch`。如果调用者想把错误呈现给用户，就传入 `Diagnostics`，并从中提取格式化的输出。
