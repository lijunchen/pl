#import "../common.typ": *

= Zig 可爱的语法 <matklad-zigs-lovely-syntax>

#note[原文：#link("https://matklad.github.io/2025/08/09/zigs-lovely-syntax.html")[Zig's Lovely Syntax]，2025 年 8 月 9 日发布。]

本文有点傻，因为语法是语言中最没意思的细节，但我还是忍不住一直在想，对花括号这一类语言来说，Zig 把这个细节处理得多么恰到好处，而现在，你也不得不想这件事了。

乍一看，Zig 几乎与 Rust 一模一样，因为 Zig 大量借鉴了 Rust。而我认为，考虑到需要表达的所有语义，Rust 的语法很棒（见 #link("https://matklad.github.io/2023/01/26/rusts-ugly-syntax.html")[《Rust 丑陋的语法》]）。但 Zig 在此基础上作了改进，主要是利用更简单的语言语义，但也通过一些纯语法的、有品味的决定。

== 整数字面量

怎样写出数九十二？很简单，`92`。但它是什么类型？静态类型的语言往往有好几种整数：`u32`、`u64`、`u8`。而且往往有用于特定类型字面量的语法：`92u8`、`92l`、`92z`。

Zig 没有后缀，因为在 Zig 中，所有整数字面量都具有同一类型，即 `comptime_int`：

```zig
const an_integer = 92;
assert(@TypeOf(an_integer) == comptime_int);
```

整数字面量的值在编译时已知，并会强制转换为特定的类型，这发生在赋值时：#display[`const x: i32 = 92;`]或类型归属时：#display[`@as(i32, 92)`]

强调一下，这#emph[不是]类型推断，而是隐式的 comptime 强制转换。这确实意味着，像 #display[`var x = 92;`]这样的代码一般不能用，需要显式的类型。

== 字符串字面量

原始字符串或多行字符串是这样写的：

```zig
const raw =
    \\Roses are red
    \\  Violets are blue,
    \\Sugar is sweet
    \\  And so are you.
    \\
;
```

这种语法不需要特殊的形式来转义 `\\` 本身：

```zig
const still_raw =
    \\const raw =
    \\    \\Roses are red
    \\    \\  Violets are blue,
    \\    \\Sugar is sweet
    \\    \\  And so are you.
    \\    \\
    \\;
    \\
;
```

它漂亮地避开了困扰其他每一种具有类似特性的语言的缩进问题。而且，最棒的是：在词法上，每一行都是单独的词法单元。由于 Zig 只有行注释，这意味着 `\n` #emph[总是]空白。与大多数其他语言不同，可以逐行地对 Zig 作正确的词法分析。

原始字符串也许是 Zig 相对于 Rust 的最大改进。Rust 用 `r##""##` 语法来强行解决这个问题，在技术上，它完成了所需的工作，但有前面提到的那些问题：缩进很凌乱，嵌套引号需要调整井号的数目，未闭合的原始字面量会完全破坏后面的词法结构，而且 rustfmt 对原始字符串的格式化往往相当难看。往好处说，这种语法至少不能用上下文无关文法来表达！

== 记录字面量

记录在案：Zig 采用了 C 的语法（C 倒是不会注意到）：

```zig
const p: Point = .{
    .x = 1,
    .y = 2,
}
```

`.{` 感觉很怪！到本文结束时，它会说得通的。在这里，我只想指出 `.x = 1` 这一部分，它与赋值语法 `obj.x = 1` 相符。这很棒！这意味着，用 grep 查找 `".x ="`，就能得到写入某个字段的#emph[所有]实例。这极有价值：大多数使用都是读取，但要理解数据的流动，只需要考虑写入。能够机械地把全部使用划分为占多数的乏味读取和少数有意思的写入，对理解代码有奇效。

== 前缀类型

Zig 与 C 相差最大的地方，是类型的语法。C 使用不必要地令人困惑的螺旋规则。在 Zig 中，所有类型都是前缀的：

```zig
u32      // 整数
[3]u32   // 由三个整数构成的数组
?[3]u32  // 由三个整数构成的数组，或者 null

// 指向……的指针
*const ?[3]u32
```

虽然指针类型是前缀的，但指针解引用是后缀的，这是读起来更自然的主谓次序：#display[`ptr.* = 92;`]

== 标识符

Zig 有用于“原始”标识符的通用语法：#display[`@"a name which a space"`]它可以用来避免与关键字冲突，或者用来导出名字不是合法 Zig 标识符的符号。它比 Kotlin 令人愉快的 #display[#raw("`a name with a space`")]要多输入一点，但做到了重用 Zig 用于内建函数（`@TypeOf`）和字符串的语法。

== 函数

与 Rust 一样，Zig 采用 `fn foo` 函数声明语法。与 C/Java 风格的函数声明相比，这是巨大的改进：它把 `fn` 词法单元（在传统的 C 家族中完全没有）与函数名放在一起，这意味着，用文本搜索 `fn name` 就可以快速找到函数。然后，Zig 加上了一点小小的变化。在 Rust 中，我们写

```rust
fn add(x: i32, y: i32) -> i32
```

而 Zig 是

```zig
fn add(x: i32, y: i32) i32
```

箭头不见了！我已经用了一段时间，现在觉得箭头输入起来非常恼人，还增加了视觉噪声。Rust 需要箭头：Rust 有返回类型由推断得出的 lambda，在 lambda 中，返回类型是可选的。所以需要某种显式的语法来告诉语法分析器有没有返回类型：

```rust
|| expression;
|| -> Type { }
```

而且，lambda 和函数想使用兼容的语法，这也可以理解。但 Zig 没有 lambda，所以就规定类型是必需的。于是 main 就是

```zig
pub fn main() void {}
```

一件相关的小事是，作为类型的名字，我想我更喜欢 `void` 而不是 `()`。

== 局部变量

Zig 用 `const` 和 `var` 把值绑定到名字：

```zig
const mid = lo + @divFloor(hi - lo, 2);
```

这还可以，在 Rust 之后有点怪，因为 Rust 的 `const` 在 Zig 中会是 `comptime`，但几个月之后就不太注意得到了。我确实认为这一部分不算好，因为较常用的 `const` 更长。我认为 Kotlin 做得最到位：`val`、`var`、`fun`。注意，与 `const` 和 `fn` 不同，这三个都是单音节的！音节数比字母数更重要！

与 Rust 一样，Zig 用

```ungrammar
'name' (':' Type)?
```

语法来归属类型，这比

```ungrammar
Type 'name'
```

更好，因为可选的后缀比可选的前缀在视觉上和机械上都更容易作语法分析。

== 合取是控制流

Zig 不使用 `&&` 和 `||`，而把相关的运算符写成 `and` 和 `or`：

```zig
while (count > 0 and ascii.isWhitespace(buffer[count - 1])) {
```

这更容易输入，读起来也容易得多，但它们不是符号，还有更深层的理由。Zig 用关键字来标记任何控制流。而由于布尔运算符会短路，它们#emph[就是]控制流！把它们当作普通的二元运算符，会导致完全不正确的思维模型。对按位运算，Zig 当然使用 `&` 和 `|`。

== 显式的 return

Zig 和 Rust 都有语句和表达式。Zig 稍微更面向语句，并要求显式的返回：

```zig
fn add(x: i32, y: i32) i32 {
  return x + y;
}
```

此外，由于没有 lambda，return 的作用域总是清楚的。与 Rust 作对比：

```rust
async fn f() -> i32 {
    let x = async {
        return 92;
    }.await;
    x + 1
}
```

与此相关，块表达式的值是 void。块是语句的列表，末尾没有可选的表达式。这就消除了分号问题：虽然 Rust 关于分号的规则足够清楚（在遇到宏之前），但要始终把它们写对，有一些持续的精神开销。Zig 在这里更统一、更机械。

如果需要产生值的块，Zig 支持从带标签的块中跳出的通用语法：

#listing(highlight: "1,9")[
```zig
const header_oldest = blk: {
    var oldest: ?usize = null;
    for (headers.slice, 0..) |*header, i| {
        switch (Headers.dvc_header_type(header)) {
            .blank => assert(i > 0),
            .valid => oldest = i,
        }
    }
    break :blk &headers.slice[oldest.?];
};
```
]

== if

在 `if` 方面，Rust 作了学究式正确的选择：花括号是必需的：

```rust
if cond1 {
  case_a
} else {
  if cond2 {
    case_b
  } else {
    case_c
  }
}
```

这消除了可怕的“悬空 else”文法歧义。虽然在理论上很好，但它使单行的 `if` 表达式感觉太沉重。问题不在花括号，而在它们周围的空白：

```
if (a) b else c
if a { b } else { c }
```

但三元运算很重要！把简单的选择炸开为多行的条件，#emph[损害]可读性。Zig 采用传统的选择，规定圆括号是必需的，花括号是可选的：

```zig
  .direction = if (prng.boolean()) .ascending else .descending,
```

就其本身来说，这确实带来了 `goto: fail;` 式 bug 的风险。但在 Zig 中，格式化工具（不可配置，#link("https://matklad.github.io/2026/05/08/steering-zig-fmt.html")[由用户引导]）是编译器的一部分，可能掩盖 bug 的格式错误会在编译期间捕获。例如，`1 -2` 是错误，因为减号周围的空白不一致，这表明可能混淆了中缀减号与二元减号。对不正确的缩进，目前还不会产生这样的错误（考虑到有 `zig fmt`，那样做的附加价值相对较小），但已列入计划。

注意：由于 Rust 要求 `if` 的分支是块，它就不得不使 `{ expr }` 与 `(expr)` 同义。否则，三元的 `if` 会更加没法用！语法设计很棘手！是否需要 `return`，与 if 中规定 `()` 还是 `{}` 是必需的，这两者并不正交！

== 循环

与 Python 一样，Zig 允许在循环上使用 `else`。与 Python 不同的是，循环是表达式，这使得命令式的查找读起来很舒服：

```zig
pub const Word = for (.{ u8, u16, u32, u64, u128, u256 }) |W| {
    if (@bitSizeOf(W) >= bitset_capacity) break W;
} else unreachable;
```

Zig 没有像 Rust 的 `loop {` 或 Go 的 `for {` 那样在语法上无限的循环。通常我会认为这是缺点，因为这些循环产生不同的控制流，会影响编译器中的可达性分析，而我认为使可达性依赖于条件明显是常量，并不好。但是！由于 Zig 把 `comptime` 语义放在最显著的中心位置，而什么是、什么不是 comptime 常量的规则是每个特性的支柱，“任何等价于 `while (true)` 的东西”就变得足够精确。顺便说一下，如今我倾向于把“无限”循环写成

```zig
for (0..safety_bound) |_| {

} else @panic("loop safety counter exceeded");
```

到跳出为止的迭代次数，几乎总是有事先的上界，而且值得断言这个上界，因为调试崩溃比调试挂起更容易。

`for`、`while`、`if`、`switch` 和 `catch` 都使用同一种受 Ruby/Rust 启发的语法来命名所捕获的值：

```zig
for (slice) |element| {
  use(element);
}

while (iterator.next()) |element| {
  use(element);
}
```

我喜欢这样：先是迭代器，然后是每一项的名字，在逻辑上和语法上都是如此。

== 名字的清晰

关于变量遮蔽，我有非常强烈的意见。它是双向的：我花过几个小时来调试这样的代码，它错误地试图使用已经遭到其他东西遮蔽的变量；但我也花过几个小时来调试另一种代码，它意外地使用了本应遮蔽掉的变量！我真的不知道，总的来说，禁止遮蔽更好，还是鼓励遮蔽更好！

Zig 当然禁止遮蔽，但有趣的是，这只是反对名字解析中的任何复杂性的大型征战中的一集。没有“prelude”，如果想使用 std 中的任何东西，就需要导入它：

```zig
const std = @import("std");
```

没有 glob 导入，如果想使用 std 中的某一项，就需要导入它：

```zig
const ArrayList = std.ArrayList;
```

Zig 没有继承、mixin、依赖于参数的查找、扩展函数、implicit 或 trait，所以，如果看到 `x.foo()`，那个 `foo` 就保证是在 `x` 的类型上声明的乏味方法。类似地，虽然 Zig 有强大的 comptime 能力，但它#link("https://matklad.github.io/2025/04/19/things-zig-comptime-wont-do.html")[有意不允许]在编译时声明方法。

与 Rust 一样，Zig 曾经允许方法和字段同名，因为在调用处，哪个是哪个在语法上其实足够清楚。但后来，Zig 去掉了这个特性。

更一般地说，Zig 没有命名空间。作用域中只能有一种 `foo`，而 Rust 允许这样的东西：

```rust
struct Point { x: i32, y: i32 }
fn Point(x: i32, y: i32) -> Point { Point { x, y } }
```

我惊讶于 Zig 的做法几乎没有带来什么不便。原来，`foo.bar.baz` 就是访问东西所需的全部语法？对历史感兴趣的人，可以看 #link("https://github.com/brson/rust-dev-archives")[Rust 邮件列表归档]中的 “The module naming situation” 帖子，了解 Rust 是怎样得到 `std::vec` 语法的。

== 一切都是表达式

没有命名空间，这触及了 Zig 语法（因其缺席而）最值得注意的特性，它与 Zig 语义最深刻的方面密切相关。一切都是表达式。我的意思是，值、类型和模式没有单独的语法范畴。值、类型和模式当然是不同的东西。而且在语言的文法中，某个特定的文本片段指的是类型还是值，通常在#emph[语法上]是显然的：

```rust
let PATTERN: TYPE = VALUE;
```

所以，标准的做法是，这三个范畴有单独的语法族，它们各自内部需要没有歧义，但不同范畴之间#emph[可以]有歧义，因为在文法中的位置决定了范畴：在对 `let` 作语法分析时，`:` 之前的一切都是模式，`:` 与 `=` 之间的东西是类型，而 `=` 之后是值。

这里有两个问题。首先，语法中有某种组合爆炸，因为虽然三个范畴描述不同的东西，但事实证明，它们有相同的、一般的树状形态。

第二个问题是，可能很难在文法中维持范畴的分离。Rust #emph[一开始]用鲜明的界线来分离这三个范畴。但后来，变化发生了。最初，Rust 只允许用 #display[`VALUE = VALUE;`]语法来赋值。但今天，还可以写 #display[`PATTERN = VALUE;`]来作拆包，如 #display[`(a, b) = (b, a);`]

类似地，turbofish 过去使语法分析器从值模式转到类型模式，但现在 const 参数是值，却可以出现在类型的位置！

替代方案是根本不挑起这场争斗。与其试图在语法中保持范畴分离，不如用同样的表层语法来表达这三者，并在以后的语义分析期间再作归类。事实上，在 #display[`VALUE = VALUE`]的例子中，这已经发生了：它们是不同的东西！一个是位置（左值），另一个是“真正的”值（右值），但我们对两者使用同样的语法。

我不认为这种语法上的合一必然意味着语义上的合一，但 Zig 确实统一地对待一切，把它们都当作具有 comptime 行为和运行时行为的值（有些值可能没有运行时行为，另一些则可能没有 comptime 行为）：

```zig
const E = enum { a, b };

pub fn main() void {
    const e: if (true) E else void = .a;
    _ = switch (e) {
        (if (true) .a else .b) => .a,
        (if (true) .b else .a) => .b,
    };
}
```

可以在类型的位置写 `if`，这偶尔有用。但简单的类型在语法上与简单的值始终一致，这使语言感觉明显不那么繁杂。

== 泛型

作为“一切都是表达式”的特例，泛型类型的实例是这样的：#display[`ArrayList(u32)`]

就是函数调用！不过，要使它行得通，需要抵制一些花招。通常，语言依靠类型推断来允许省略泛型参数。这又要求使参数的#emph[语法]成为可选的，进而导致把泛型参数与非泛型参数分离到单独的参数列表，并需要某种引入泛型的符号，如 `::<>` 或 `!()`。

Zig 以最蛮力的方式来解决这个语法难题。泛型参数从不作推断，如果一个函数接受 3 个 comptime 参数和 2 个运行时参数，那么在语法上，总是用 5 个参数来调用它。就像（没有）导入的花活一样，合理的反应会是“等等，这意味着我得一直指定类型吗？”而就像导入一样，在实践中，这不成问题。诀窍在于 comptime 闭包。考虑泛型的 `ArrayList`：

#listing(highlight: "12,15")[
```zig
fn ArrayListType(comptime T: type) type {
    return struct {
        const ArrayList = @This();

        fn init(gpa: Allocator) ArrayList {}
        fn deinit(list: *ArrayList, gpa: Allocator) void {}
        fn push(list: *ArrayList, item: T) !void {}
    };
}

fn usage(gpa: Allocator) !void {
    var xs: ArrayListType(u32) = .init(gpa);
    defer xs.deinit(gpa);

    try xs.push(92);
}
```
]

在创建 `ArrayList` 的实例时，不得不指定类型 `T`。但后来在#emph[使用]数组列表时，不必再次指定类型参数，因为变量 `xs` 的类型已经捕获了 `T`。这是面向对象编程的主要真理，这个真理如此深刻，以至于甚至没有人注意到它：在真实的代码中，90% 的函数最适合作为（非虚的）方法。而且，由于这一点，真实的 Zig 程序中的标注负担很低。

== 声明字面量

虽然 Zig 没有 Hindley-Milner 那种基于约束的类型推断，但它非常依赖一种特定的方式来传播类型。让我们重温第一个 `comptime_int` 的例子：

```zig
const x = if (condition()) 1 else 2;
```

这不能编译：`1` 和 `2` 是不同的 `comptime` 值，不能在运行时从两者中选择，因为它们不同。需要把常量强制转换为特定的运行时类型：

```zig
const x: u32 = if (condition()) 1 else 2;

const x = @coerceTo(
  u32,
  if (condition()) 1 else 2,
);
```

但这没有把问题推得足够远，本质上又重现了带有两个不相容分支的 `if`。需要把强制转换下沉到各分支：

```zig
const x = if (condition())
    @coerceTo(u32, 1)
else
    @coerceTo(u32, 2);
```

而这正是 Zig 的“结果位置语义”的工作方式。类型“推断”运行简单的、从左到右的树遍历算法，它类似于解释器的 `eval`。事实上，发生的#emph[恰恰]就是 `eval`。Zig 不是编译器，它是解释器。当 `zig` 对表达式求值时，它得到：

- 表达式的类型（作为 Zig 的值），
- 表达式的值（如果可以在 comptime 求值），
- 否则，是计算表达式的值的代码。

```
eval("1 + 2") =
  3

eval("f() + g()") =
  $1 = call 'f'
  $2 = call 'g'
  $3 = add $1, $2

eval("f() + 2") =
  $1 = call 'f'
  $2 = add $1,  imm 2
```

在解释这样的代码时：

```
obj.field = if (condition()) 1 else 2;
```

解释器把结果位置（`obj.field`）和类型沿着子表达式的树向下传递。如果各分支把结果直接存储到对象的字段中（每个分支内部都有一个 `store`，而不是在 `if` 之后有一个 `store`），那么每个分支都会把自己的 comptime 常量强制转换为结果的适当的运行时类型。

这种机制使得可以用简洁的 `.variant` 语法来指定枚举：

```zig
const E = enum { a, b };

fn example(e: E) u32 {
    return switch (e) {
        .a => 1,
        (if (true) .b else .a) => 2,
    };
}
```

`zig` 对 switch 求值时，首先对受检项求值，并意识到它的类型是 `E`。在对 `switch` 的分支求值时，它把条件的结果类型设为 `E`，于是字面量 `.a` 就强制转换为 `E`。第二个分支也是如此，在那里，结果类型进一步沿着 `if` 下沉。

结果类型语义也解释了记录字面量语法中前面的点：

```zig
const p: Point = .{
    .x = 1,
    .y = 2,
};
```

在语法上，我们只是想把记录与块区分开来。但在语义上，我们想把字面量强制转换为希望从这个表达式得到的任何类型。在 Zig 中，`.whatever` 是 `@ResultType().whatever` 的简写。

必须承认，在#emph[编写]代码时，`.{}` 起初确实让我觉得很怪（阅读这个点，我倒不介意）。它不是最容易输入的东西！但自从我加入了 `..` 代码片段，让它展开为 `.{$0}`，问题就解决了。

轻便的记录字面量语法的好处是巨大的，因为它允许一些相当漂亮的 API。特别是，可以免费得到命名参数和默认参数：

```zig
fn exec(argv: []const []const u8, options: struct {
    working_directory: ?[]const u8 = null
}) !void {
    // ...
}

fn usage() !void {
    try exec(&.{ "git", "status"}, .{});

    try exec(&.{ "git", "status"}, .{
        .working_directory = "./src",
    });
}
```

我其实并不怀念 Rust 中没有的命名参数，总是可以设计出不需要它们的 API。但它们在 Zig 中是免费的，所以我大量使用。就语法而言，我们用一样东西的价格得到了两项特性（调用函数和初始化对象）！

== 内建函数

最后，有一样东西，有些人看到 Zig 代码时会觉得怪异，而另一些人即使从未见过 Zig，也会因为它而重新考虑自己选择的 GitHub 用户名：用于内建函数的 `@divExact` 语法。

每种语言都需要把“用户空间”的代码与编译器所支持的原始操作粘合起来。通常，粘合的方法是使标准库具有特权，允许它定义没有函数体的固有函数，或者把临时凑成的运算符直接加入语言（如 Rust 的 `as`）。而 Zig 确实有不少运算符，如 `+` 或 `orelse`。但许多功能的泄压阀是位于独特的语法命名空间中的内建函数，所以 Zig 分出了 `@bitCast`、`@addrSpaceCast`、`@alignCast`、`@constCast`、`@ptrCast`、`@intCast`、`@floatCast`、`@volatileCast`、`@ptrFromInt` 和 `@intFromPtr`。既然可以给每种变体一个名字，就不需要重载类型转换。

还有用于类型归属的 #display[`@as(i32, 92)`。]类型在前，因为这里的机制是结果类型语义：`@as` 把第一个参数作为类型来求值，然后把它用作第二个参数的类型。有趣的是，我认为 `@as` 其实可以在用户空间中实现：

```zig
fn as(comptime T: type, value: T) T {
    return value;
}
```

在 Zig 中，函数参数的类型可以依赖于前面的（comptime）参数的值！

我最喜欢的内建函数是 `@import()`。首先，它是导入代码的最显然的方式：#display[`const foo = @import("./foo.zig")`]文件来自哪里，一清二楚。

但其次，它是反向语法糖的一个实例。你看，import 其实不是函数。不能写

```zig
const name = "./foo.zig";
const foo = @import(name);
```

在语法上，`@import` 的参数必须是字符串。它其实是 #display[`import "./path.zig"`]语法，只不过重用了函数调用的形式，因为它已经具有正确的形状。

#divider

就是这样。只是一堆傻气的语法决定，合起来却成了读起来令人愉快的语言。至于大的教训，显然，语言的特性越少，所需的语法就越少。而较少的语法一般是好事，因为各种各样的语法构造往往会互相踩脚。语言不是正交方面的组合。各种特性把语言往不同的方向拉扯，它们的组合可能本身就成为神奇的特性，也可能会拖累语言。

即使固定了一个小的特性集合，要选取好的具体语法，仍有许多工作要做：语法分析没有歧义，便于 grep，容易阅读，写起来也不太痛苦。聪明的做法当然是从其他语言那里偷来和借来解决办法，这不是因为熟悉，而是因为无情的自然选择往往会淘汰糟糕的想法。但语言中有很大的惯性，所以没有必要害怕创新。如果看起来古怪的语法其实是好的，人们会喜欢上它的。

Zig 的语法中有什么我不喜欢的吗？在开始写本文时，我以为没有。但在写作过程中，我确实发现了一种让我恼火的形式。它是带递增的 while 循环：

```zig
var i: u32 = 0;
while (i < 10) : (i+=1) {
    print("{d}", .{i});
}
```

它是 C 风格 `for` 循环的三分之二（没有声明部分），而且糟糕的原因也相同：控制流到处跳，与源代码的次序无关。我们从条件，到主体，再到递增。但在源代码的次序中，递增在条件与主体之间。在 Zig 中，这种循环还有一个糟糕的原因：我认为，那个分隔递增的 `:`，是 Zig 中用符号而不是关键字来表达控制流的唯一例子。

这种形式过去相当重要，因为 Zig 没有计数循环。它现在有了 #display[`for(0..10) |i|`]形式，所以我很想说，带递增的 while 是多余的。

恼人的是，

```zig
while (condition) {
    defer increment;

    body
}
```

与下面的代码#emph[几乎]等价：

```zig
while (condition) : (increment) {
  body
}
```

但并不完全等价：如果 `body` 包含 `return`、`break` 或 `try`，`defer` 版本就会多运行一次 `increment`，这没有用处，还可能完全是 bug。唉，算了。
