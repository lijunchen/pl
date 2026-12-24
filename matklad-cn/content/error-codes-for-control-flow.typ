#import "../common.typ": *

= 用于控制流的错误码 <matklad-error-codes-for-control-flow>

#note[原文：#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[Error Codes for Control Flow]，2025 年 11 月 6 日发布。]

今天有两个想法：

- 向用户显示错误信息，与根据特定的错误条件来分支，是错误处理的两个不同方面。
- 在 Zig 中，错误集是强类型的错误码，而不是和类型的简陋替代品。

换句话说，诊断报告与（字面意义上的）错误处理，值得分开来思考。任何错误一般都有两个去处：可以一路冒泡到隔离边界，呈现给操作者（例如，作为 HTTP 500 消息，或者输出到 stderr）；也可以就地处理，采取适当的恢复动作。

对第一种情形（报告），错误往往只要是一个知道怎样呈现自己的接口就够了。难就难在，怎样呈现并不固定：HTML 输出不同于终端输出。如果事先知道最终输出到哪里，通常立即渲染错误更简单。否则，可以把错误做成结构化的积类型，允许（也就是要求）用户完全控制怎样呈现（想想错误信息的本地化，就容易明白了）。

如果要根据错误来#emph[分支]，以便处理它，一般就需要和类型。不过有趣的是，把调用栈上方所有的调用处都算上，分支的数目总是有限的。所以，正如精简的报告类型可以只包含最终的呈现形式，精简的处理类型也可以只是所有不同代码路径的枚举，也就是错误码。

与往常一样，Zig 的设计发人深省（也招人争议）。这门语言只管“处理”的部分，而把“报告”几乎全部留给用户。Zig 用类型系统来解决错误码的种种问题，运行时语义则大体上保持不变。

在 C 中，错误码与正常的结果混在一起，很容易把两者弄混（例如，意外地执行 `kill(-1)`）。Zig 使用经过类型检查的错误联合：#display[`ReadError!usize`，]必须用 `catch` 显式地拆包。错误码容易一不小心就忽略掉，但编译器知道哪些值是错误，所以 Zig 要求用特殊的形式来忽略错误：#display[`catch {}`]

有一个细节很贴心：虽然 Zig 要求显式地丢弃所有未使用的值，但丢弃非错误值要用另一种语法：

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

这可以防止一种常见的错误：起初，某个函数不会失败，它的结果遭到忽略；后来，这个函数有了会失败的路径，而错误就悄无声息地给忽略了。这就是#link("https://docs.rs/powerletters/latest/powerletters/fn.I.html")[“强力字母” I]！

顺便说一下，#link("https://internals.rust-lang.org/t/use-of-must-use-in-the-standard-library/15425/14")[我过去拿不准]，是用 `#[must_use]` 来标注特定的 API 更好，还是反过来，像 Swift 那样要求使用所有的返回值。我担心的是，如果加入大量无关紧要的丢弃，真正要紧的丢弃就会淹没在噪声中。用过 Zig 之后，我可以自信地说，无关紧要的丢弃很少见，不成问题（当然，在语法上把丢弃值与丢弃错误分开，也有帮助）。但这并不意味着，给现有的语言补上“必须使用返回值”的规则是好主意！这么剧烈的改变，通常会使许多原本合理的 API 设计选择变得不再合理。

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

这种跟踪既会加（调用两个函数，就取两个错误集的并集），又会减（函数可以处理一部分错误，把其余的传播出去）。Zig 还利用其全程序编译模型，可以完全推断出错误集。也正是由于这种封闭世界模型，才能给符号化的错误常量赋以无歧义的数字码，进而才能有包罗一切的 `anyerror` 类型。

但从错误值中能得到的，只有这个符号名。对于报告，这门语言没有提供任何一等的设施，诊断信息要用诊断接收器模式，另走一条通道来传达：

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

调用者如果想处理错误，就传入 `null` 作为接收器，并对错误值作 `switch`。如果想把错误呈现给用户，就传入 `Diagnostics`，再从中取出格式化好的输出。
