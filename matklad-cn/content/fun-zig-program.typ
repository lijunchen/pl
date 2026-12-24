#import "../common.typ": *

= 有趣的 Zig 程序 <matklad-fun-zig-program>

#note[原文：#link("https://matklad.github.io/2025/04/21/fun-zig-program.html")[A Fun Zig Program]，2025 年 4 月 21 日发布。]

如果你在学习 Zig，这个简短的例子值得琢磨一下：

```zig
fn f(comptime x: bool) if (x) u32 else bool {
    return if (x) 0 else false;
}

const print = @import("std").debug.print;
pub fn main() void {
    print("{} {}", .{f(false), f(true)});
}
```

它有三点很奇特：

- 在类型的位置，可以写任意的表达式。
- 在函数的签名中，类型表达式可以使用前面的 `comptime` 参数。
- 函数#emph[必须]写明签名，没有类型推断，没有 `-> auto`。调用泛型函数时，Zig 首先算出签名，这时并不理会函数体。然后，编译器分别检查两件事：签名与调用处是否相符，函数体与签名是否相符。
