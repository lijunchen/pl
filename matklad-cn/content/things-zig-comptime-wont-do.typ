#import "../common.typ": *

= Zig 的 comptime 不做的事 <matklad-things-zig-comptime-wont-do>

#note[原文：#link("https://matklad.github.io/2025/04/19/things-zig-comptime-wont-do.html")[Things Zig comptime Won't Do]，2025 年 4 月 19 日发布。]

#quote(block: true)[
Es el disco de Odín. Tiene un solo lado. En la tierra no hay otra cosa que tenga un solo lado.#footnote[译注　引自博尔赫斯的短篇小说《圆盘》，意思是：“这是奥丁的圆盘。它只有一面。世上没有别的东西只有一面。”]
]

Zig 的 comptime 特性，最著名的是它能做什么：泛型！#link("https://mitchellh.com/writing/zig-comptime-conditional-disable")[条件编译]！#link("https://mitchellh.com/writing/zig-comptime-tagged-union-subset")[子类型]！序列化！#link("https://matklad.github.io/2025/03/19/comptime-zig-orm.html")[ORM]！这很迷人，但公平地说，编译时求值能力相当强大、可以做同样事情的语言，也有好几种。我觉得更有意思的是，Zig 的 comptime 其实限制很多，是有意这样设计的，有许多事它不肯做！它#emph[尽管]相当有限，表达力却非常强。让我们来看看！

== 不泄漏宿主机的细节

编译时执行的代码，是在哪台机器上执行的？自然的回答是“在你的机器上”，但这是错的！你的程序也许不会在你的机器上运行，它可以是交叉编译的！要让开发工作不至于乱套，`comptime` 代码所看到的行为就应当与运行时代码相同，不能泄漏编译代码的那台机器的细节。所以，Zig 不让 comptime 代码访问宿主机（即编译代码的机器）的体系结构。看这个 Zig 程序：

```zig
const std = @import("std");

comptime {
    const x: usize = 0xbeef;
    const xs: []const u8 = std.mem.asBytes(&x);
    for (xs) |byte| {
        @compileLog(byte);
    }
}
```

在我的计算机上，为我的计算机作普通编译，输出是：

```
λ ~/zig-0.14/zig build-lib main.zig
@as(u8, 239)
@as(u8, 190)
@as(u8, 0)
@as(u8, 0)
@as(u8, 0)
@as(u8, 0)
@as(u8, 0)
@as(u8, 0)
```

但如果交叉编译到 32 位大端体系结构，comptime 看到的 `usize` 就是正确的：

```
λ ~/zig-0.14/zig build-lib -target thumbeb-freestanding-none main.zig
@as(u8, 0)
@as(u8, 0)
@as(u8, 190)
@as(u8, 239)
```

据我了解，Jai 就不这样做，而是在宿主机上运行 comptime 代码。

Rust 的声明宏和 const fn 看不到宿主机的体系结构，但过程宏看得到。

== 没有 \#eval

许多强大的编译时元编程系统，都允许把任意字符串注入编译过程，有点像这样一种 `#include`：它的参数是 shell 脚本，由脚本动态地生成要包含的文本。例如，D 的 mixin 就是这样工作的：#display[#link("https://dlang.org/articles/mixin.html")]

而 Rust 的宏，虽然严格说来产生的是词法单元树，不是字符串，但也差不多。相比之下，Zig 根本没有办法动态生成源代码。就是做不到，这个特性不存在！

Zig 另有一个完全不同的特性，即部分求值/特化，但它已经足以应付动态代码生成的大多数用途。来看一个人造的例子：

```zig
fn f(x: u32, y: u32) u32 {
    if (x == 0) return y + 1;
    if (x == 1) return y * 2;
    return y;
}
```

这是一个普通的函数，它根据第一个参数，选择对第二个参数作什么运算。没什么花哨的！Zig 唯一多出来的特性，就是可以把第一个参数标记为 `comptime`

```zig
fn f(comptime x: u32, y: u32) u32 {
    if (x == 0) return y + 1;
    if (x == 1) return y * 2;
    return y;
}
```

这样当然就有了限制：调用 `f` 时，第一个参数必须在 comptime 已知。可以写 #display[`f(92, user_input())`，]但不能写 #display[`f(user_input(), 92)`。]

作为交换，你尝到的甜头是一个保证：对每个调用，编译器都会按照 `x` 的具体值，对 `f` 作部分求值，所以只会留下一个分支。

Zig 是命令式语言。并非一切都是函数，还有控制流表达式，它们也有部分求值的版本。例如，`for(xs)` 是普通的运行时 for 循环，遍历切片；`comptime for(xs)` 在编译时对整个循环求值，要求 `xs` 在 comptime 已知；而 `inline for(xs)` 只要求 `xs` 的长度在 comptime 已知。

来用特化解决一个通常靠代码生成来解决的经典问题：打印。可以设想过程宏风格的办法：用反射查看结构体有哪些字段，再产生打印每个字段的代码。

在 Zig 中，只要让递归的 `print` 函数按类型的值来特化，就可以达到同样的效果：

```Zig
const S = struct {
    int: u32,
    string: []const u8,
    nested: struct {
        int: u32,
    },
};

pub fn main() void {
    const s: S = .{
        .int = 1,
        .string = "hello",
        .nested = .{ .int = 2 },
    };
    print(S, s);
}

fn print(comptime T: type, value: T) void {
    if (T == u32) return print_u32(value);
    if (T == []const u8) return print_string(value);
    switch (@typeInfo(T)) {
        .@"struct" => |info| {
            print_literal("{");
            var space: []const u8 = "";
            inline for (info.fields) |field| {
                print_literal(space);
                space = ", ";

                print_literal(field.name);
                print_literal(" = ");
                const field_value = @field(value, field.name);
                print(field.type, field_value);
            }
            print_literal("}");
        },
        else => comptime unreachable,
    }
}

fn print_u32(value: u32) void {
    std.debug.print("{d}", .{value});
}

fn print_string(value: []const u8) void {
    std.debug.print("\"{s}\"", .{value});
}

fn print_literal(literal: []const u8) void {
    std.debug.print("{s}", .{literal});
}
```

我们的 `print` 与前面的 `f` 是同样的结构：第一个参数在 comptime 已知，用来选择分支。如果 `T` 是整数或字符串，编译器就直接调用 `print_u32` 或 `print_string`。

第三种情形更复杂。首先，用 `@typeInfo` 得到描述类型的 comptime 值，其中有它的字段列表。然后，遍历这个列表，递归地打印每个字段。注意，虽然字段列表完全已知，但不能对它用 `comptime for`，而要用 `inline for`。这是因为循环的#emph[主体]依赖于运行时的 `value`，不能在编译时完全求值。从函数的角度来想，也许更容易看清。`for` 循环本质上就是 map：

```
map :: [a] -> (a -> b) -> [b]
map xs f = ...
```

如果 `xs` 和 `f` 都在 comptime 已知，就可以在编译时对整个循环求值。但在这里，`f` 其实是闭包，捕获了一个运行时的值，所以不能全部求值。不过，仍然可以按第一个参数来特化，因为它#emph[确实]在编译时已知。`comptime` `for` 与 `inline` `for` 的区别，正在于此。

== 没有 DSL

许多元编程系统，如 Lisp 或 Rust 中的宏，不仅可以#emph[产生]任意的代码，还可以接受任意的自定义语法作为输入，只要括号匹配就行：

```rust
use inline_python::python;

let who = "world";
let n = 5;
python! {
    for i in range('n):
        print(i, "Hello", 'who)
    print("Goodbye")
}
```

Zig 没有任何扩展点可以用来自定义语法。事实上，Zig #emph[语法]（代码）根本不能传给 comptime 函数！一切操作的对象都是 Zig 的值。不过，用 Zig 来描述形式自由的数据非常轻便，所以这算不上多大的障碍。#emph[而且]，不管怎样，总可以把自定义的语法写成 comptime 字符串传进去。“printf”正是这样工作的：

```zig
pub fn print(comptime fmt: []const u8, args: anytype) void
```

这里的 `fmt` 就是嵌入式 DSL，编译时会检查它与参数是否相符。

== 没有 RTTI

Zig 的打印代码，与在 Python 这样的动态语言中的写法很像，像得可疑。事实上，它#emph[恰恰]就是同样的代码：Python 靠运行时类型信息来做这种事，而 Zig 则针对类型信息作了特化。而且，Zig 其实#emph[要求]所有的类型元编程都特化掉，因为作为值的类型#emph[只]存在于编译时。不过，看看我们的 print，也许会担心代码大小：对每种数据结构，实际上都会生成一份新的 `print`。如果 `print` 只有一份，参数是不透明指针，再加上一个描述类型（字段和偏移量）的运行时参数，代码就会更小，编译也更快。那么，就让我们自己动手实现运行时类型信息。在这个例子中，我们支持整数、字符串和带字段的结构体。对字段，RTTI 应当包括名字和偏移量：

```zig
const RTTI = union(enum) {
    u32,
    string,
    @"struct": []const Field,

    const Field = struct {
        name: []const u8,
        offset: u32,
        rtti: RTTI,
    };
};
```

打印本身没什么可讲的，只需要根据 RTTI 来转换不透明指针：

```zig
fn print_dyn(T: RTTI, value: *const anyopaque) void {
    switch (T) {
        .u32 => {
            const value_u32: *const u32 =
                @alignCast(@ptrCast(value));
            print_u32(value_u32.*);
        },
        .string => {
            const value_string: *const []const u8 =
                @alignCast(@ptrCast(value));
            print_string(value_string.*);
        },
        .@"struct" => |info| {
            print_literal("{");
            var space: []const u8 = "";
            for (info) |field| {
                print_literal(space);
                space = ", ";

                print_literal(field.name);
                print_literal(" = ");
                const field_ptr: *const anyopaque =
                    @as([*]const u8, @ptrCast(value)) + field.offset;
                print_dyn(field.rtti, field_ptr);
            }
            print_literal("}");
        },
    }
}
```

最后，需要计算 `RTTI`，也就是从只存在于 comptime 的 Zig 类型信息中，把重要的部分提取到 `RTTI` 结构体中。它在编译时计算，但也可以在运行时存在：

```zig
fn reflect(comptime T: type) RTTI {
    comptime {
        if (T == u32) return .u32;
        if (T == []const u8) return .string;
        switch (@typeInfo(T)) {
            .@"struct" => |info| {
                var fields: [info.fields.len]Field = undefined;
                for (&fields, info.fields) |*slot, field| {
                    slot.* = .{
                        .name = field.name,
                        .offset = @offsetOf(T, field.name),
                        .rtti = reflect(field.type),
                    };
                }
                const fields_frozen = fields;
                return .{ .@"struct" = &fields_frozen };
            },
            else => unreachable,
        }
    }
}
```

调用处很能说明问题：#emph[计算]类型信息需要 `comptime`，但随后就把它变成二进制文件中实实在在的字节，在调用 `print_dyn` 时，当作运行时的值来使用。

```zig
pub fn main() void {
    const s: S = .{
        .int = 1,
        .string = "hello",
        .nested = .{ .int = 2 },
    };
    print_dyn(comptime RTTI.reflect(S), &s);
}
```

== 没有新的 API

可以用 Zig 的 comptime 来创建新的类型，#link("https://matklad.github.io/2025/03/19/comptime-zig-orm.html")[Zig ORM] 就是这样工作的。但不可能给生成的类型添加方法，它们只能是一捆字段，没有行为。在 Rust 中使用 derive 宏时，它可以任意扩展类型的公开 API，要弄清有哪些 API，就得去读过程宏的文档（或查看生成的代码）。在 Zig 中，类型的 API 总是手写的，不过在内部可以使用 comptime 反射。

所以，如果在 Zig 中写一个 JSON 序列化库，就不能给用户的类型添加 `.to_json` 方法，只能提供普通的顶层函数，如

```zig
fn to_json(comptime T: type, value: T, writer: Writer) !void {
    ...
}
```

如果想让类型必须明确表示愿意支持 JSON 序列化，就得要求用户给类型加上专门的标记：

```zig
const Person = struct {
    first_name: []const u8,
    last_name: []const u8,

    pub const JSONOptions = .{
        .style = .camelCase,
    };
}
```

这样，`to_json` 就可以只允许基本类型和带有 `JSONOptions` 的类型。

== 没有 IO

最后还有很重要的一点，Zig 的 comptime 不允许任何形式的输入输出。连沙箱都没有，因为一开始就没有 IO 设施。所以，编译代码时，不能去连接数据库来生成模式。作为交换，编译时求值是封闭的、可重复的、安全的，而且可以缓存。

如果确实需要在构建时连接数据库，也还是可以做到，只不过要通过构建系统！Zig 的 `build.zig` 是通用的构建系统，完全可以先运行任意的 Zig 程序，生成任意的 Zig 代码，然后再照常 `@import` 它。

== 圆盘

#link("https://www.tedinski.com/2018/01/30/the-one-ring-problem-abstraction-and-power.html")[任何抽象都有两面]。强大的抽象有用，因为它们更有表达力。但另一面是，使用抽象的代码会更难推理，因为它可能做的事实在太多。不过，这并不是零和的。与坏的抽象相比，好的抽象可以既更强大，又更容易推理。

元编程是较为强大的抽象之一。它在 Zig 中能力很强，代价也不小：Zig 不会在声明处对 comptime 代码作类型检查。尽管如此，我个人觉得 Zig 的做法格外整洁、优雅、利落！它做的事比其他系统少得多，但在实践中用起来极其顺手，也#emph[比较]容易弄懂。
