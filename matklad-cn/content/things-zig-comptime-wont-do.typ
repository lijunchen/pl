#import "../common.typ": *

= Zig 的 comptime 不做的事 <matklad-things-zig-comptime-wont-do>

#note[原文：#link("https://matklad.github.io/2025/04/19/things-zig-comptime-wont-do.html")[Things Zig comptime Won't Do]，2025 年 4 月 19 日发布。]

#quote(block: true)[
Es el disco de Odín. Tiene un solo lado. En la tierra no hay otra cosa que tenga un solo lado.#footnote[译注　引自博尔赫斯的短篇小说《圆盘》，意思是：“这是奥丁的圆盘。它只有一面。世上没有别的东西只有一面。”]
]

Zig 的 comptime 特性最著名的是它能做什么：泛型！#link("https://mitchellh.com/writing/zig-comptime-conditional-disable")[条件编译]！#link("https://mitchellh.com/writing/zig-comptime-tagged-union-subset")[子类型]！序列化！#link("https://matklad.github.io/2025/03/19/comptime-zig-orm.html")[ORM]！这很迷人，但公平地说，有许多语言具有相当强大的编译时求值能力，可以做等价的事。我觉得更有意思的是，Zig 的 comptime 其实在设计上就限制很多，有许多事不会做！#emph[尽管]相当有限，它却做到了非常有表达力。让我们来看看！

== 不泄漏宿主机

在编译时执行代码时，它在哪台机器上执行？自然的答案是“在你的机器上”，但这是错的！代码也许不会在你的机器上运行，它可以是交叉编译的！为了使开发总体上保持理智，重要的是 `comptime` 代码所观察到的行为与运行时代码相同，并且不泄漏编译代码的宿主机的细节。Zig 不让 comptime 代码访问宿主机（即编译代码的机器）的体系结构。考虑这个 Zig 程序：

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

在我的计算机上为我的计算机作普通编译时，得到以下输出：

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

但如果交叉编译到 32 位大端体系结构，comptime 会观察到正确的 `usize`：

```
λ ~/zig-0.14/zig build-lib -target thumbeb-freestanding-none main.zig
@as(u8, 0)
@as(u8, 0)
@as(u8, 190)
@as(u8, 239)
```

据我了解，Jai 就不这样做，而是在宿主机上运行 comptime 代码。

Rust 的声明宏和 const fn 不会观察到宿主机的体系结构，但过程宏会。

== 没有 \#eval

许多强大的编译时元编程系统，是通过允许把任意字符串注入编译过程来工作的，有点像这样的 `#include`：其参数是 shell 脚本，由它动态地生成要包含的文本。例如，D 的 mixin 就是这样工作的：#display[#link("https://dlang.org/articles/mixin.html")]

而 Rust 的宏，虽然在技术上产生的是词法单元树而不是字符串，但也差不多。相比之下，Zig 中完全没有动态生成源代码的设施。就是做不到，这个特性不存在！

Zig 有一个完全不同的特性，即部分求值/特化，尽管如此，它足以覆盖动态代码生成的大多数用例。来看一个人造的例子：

```zig
fn f(x: u32, y: u32) u32 {
    if (x == 0) return y + 1;
    if (x == 1) return y * 2;
    return y;
}
```

这是普通的函数，它根据第一个参数来派发，选择对第二个参数施加的运算。没什么花哨的！现在，Zig 所拥有的唯一特性，就是把第一个参数标记为 `comptime`

```zig
fn f(comptime x: u32, y: u32) u32 {
    if (x == 0) return y + 1;
    if (x == 1) return y * 2;
    return y;
}
```

这里的限制是，现在调用 `f` 时，第一个参数当然必须是在 comptime 已知的。可以写 #display[`f(92, user_input())`，]但不能写 #display[`f(user_input(), 92)`。]

作为交换，你得到的胡萝卜是这样的保证：对每个带有特定 `x` 值的具体调用，编译器都会对 `f` 作部分求值，所以只会留下一个分支。

Zig 是命令式语言。并非一切都是函数，还有控制流表达式，而它们也包括部分求值的变体。例如，`for(xs)` 是普通的运行时 for 循环，遍历切片；`comptime for(xs)` 在编译时对整个循环求值，要求 `xs` 在 comptime 已知；而 `inline for(xs)` 只要求 `xs` 的长度在 comptime 已知。

让我们把特化应用于由代码生成来解决的经典问题：打印。可以设想过程宏风格的解决办法，它反射结构体有哪些字段，并产生打印每个字段的代码，由此来打印结构体。

在 Zig 中，通过按类型的值来特化递归的 `print` 函数，可以达到同样的效果：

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

我们的 `print` 与前面的 `f` 设置得完全一样：第一个参数是在 comptime 已知的派发参数。如果 `T` 是整数或字符串，编译器就直接调用 `print_u32` 或 `print_string`。

第三种情形更复杂。首先，用 `@typeInfo` 得到描述类型的 comptime 值，特别是它的字段列表。然后，遍历这个列表，并递归地打印每个字段。注意，虽然字段列表完全已知，但不能对它用 `comptime for`，而需要用 `inline for`。这是因为循环的#emph[主体]依赖于运行时的 `value`，不能在编译时完全求值。用函数的角度来思考，也许更容易看出这一点。`for` 循环本质上就是 map：

```
map :: [a] -> (a -> b) -> [b]
map xs f = ...
```

如果 `xs` 和 `f` 都在 comptime 已知，就可以在编译时对整个循环求值。但在我们这里，`f` 其实是闭包，捕获了运行时的值，所以不能对一切求值。不过，仍然可以按第一个参数来特化，它#emph[确实]在编译时已知。这正是 `comptime` `for` 与 `inline` `for` 之间的区别。

== 没有 DSL

许多元编程系统，如 Lisp 或 Rust 中的宏，不仅#emph[产生]任意的代码，而且还接受任意的自定义语法作为输入，只要括号匹配就行：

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

Zig 没有任何用于自定义语法的扩展点。事实上，根本不能把 Zig #emph[语法]（代码）传给 comptime 函数！一切都对 Zig 的值进行操作。话虽如此，在描述自由形式的数据方面，Zig 非常轻便，所以这算不上多大的障碍。#emph[而且]，无论如何，总是可以把自定义的语法作为 comptime 字符串来传递。“printf”正是这样工作的：

```zig
pub fn print(comptime fmt: []const u8, args: anytype) void
```

在这里，`fmt` 就是嵌入式 DSL，会在编译时检查它与参数相符。

== 没有 RTTI

Zig 的打印代码看起来很像在 Python 这样的动态语言中做这类事的写法，像得可疑。事实上，它#emph[恰恰]就是同样的代码，只不过它针对运行时类型信息作了特化，而 Python 是靠这种信息来做这类事的。此外，Zig 其实#emph[要求]把所有的类型元编程都特化掉。作为值的类型#emph[只]存在于编译时。不过，看看我们的 print，我们可能会担心代码大小：对每种数据结构，实际上都会生成 `print` 的一份新副本。如果只有单个 `print`，它接受不透明指针，以及描述值的类型（其字段和偏移量）的运行时参数，我们的代码就会更小，编译也会更快。那么，让我们自己动手做运行时类型信息。在我们的例子中，支持整数、字符串和带字段的结构体。对字段，RTTI 应当包括其名字和偏移量：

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

打印本身没有多少启发性，只需要根据 RTTI 来转换不透明指针：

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

最后，需要计算 `RTTI`，这相当于取得只存在于 comptime 的 Zig 类型信息，并把重要的部分提取到 `RTTI` 结构体中，它在编译时计算，但也可以存在于运行时：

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

调用处很能说明问题：需要 `comptime` 来#emph[计算]类型信息，但随后把它具体化为二进制文件中的一些真正的字节，并在调用 `print_dyn` 时把它用作运行时的值。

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

可以用 Zig 的 comptime 来创建新的类型。#link("https://matklad.github.io/2025/03/19/comptime-zig-orm.html")[Zig ORM] 就是这样工作的。然而，不可能给生成的类型添加方法，它们必须是一捆没有行为的字段。在 Rust 中使用 derive 宏时，它可以任意地扩展类型的公开 API，要弄清有哪些可用，就需要阅读过程宏的文档（或查看生成的代码）。在 Zig 中，类型的 API 总是手写的，但它可以在内部使用 comptime 反射。

所以，如果在 Zig 中构建 JSON 序列化库，就不能给用户的类型添加 `.to_json` 方法。必然要提供普通的顶层函数，如

```zig
fn to_json(comptime T: type, value: T, writer: Writer) !void {
    ...
}
```

如果想确保类型明确地选用 JSON 序列化，就需要要求用户对类型作特殊的标记：

```zig
const Person = struct {
    first_name: []const u8,
    last_name: []const u8,

    pub const JSONOptions = .{
        .style = .camelCase,
    };
}
```

有了这种设置，`to_json` 就可以只允许基本类型和带有 `JSONOptions` 的类型。

== 没有 IO

最后但并非最不重要的是，Zig 的 comptime 不允许任何形式的输入输出。甚至没有任何形式的沙箱，因为一开始就没有 IO 设施。所以，在编译代码时，不能与数据库对话来生成模式。作为交换，编译时求值是封闭的、可重复的、安全的，并且可以缓存。

如果确实需要在构建时与数据库对话，仍然可以做到，只不过要通过构建系统！Zig 的 `build.zig` 是通用的构建系统，很容易支持这样的用例：运行任意的 Zig 程序来生成任意的 Zig 代码，然后可以用普通的方式 `@import` 它。

== 圆盘

#link("https://www.tedinski.com/2018/01/30/the-one-ring-problem-abstraction-and-power.html")[任何抽象都有两面]。强大的抽象有用，因为它们更有表达力。但反面是，使用抽象的代码会变得更难推理，因为它可能做的事的空间非常广阔。这种依赖关系不是零和的。与坏的抽象相比，好的抽象可以同时更强大又更容易推理。

元编程是较为强大的抽象之一。它在 Zig 中能力很强，代价也不小：Zig 不会在声明处对 comptime 代码作类型检查。话虽如此，我个人觉得 Zig 的做法独特地整洁、优雅而利落！它做的事比其他系统少得多，但在实践中用起来极其顺手，也#emph[比较]容易弄懂。
