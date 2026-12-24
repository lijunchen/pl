#import "../common.typ": *

= Zig 可爱的语法 <matklad-zigs-lovely-syntax>

#note[原文：#link("https://matklad.github.io/2025/08/09/zigs-lovely-syntax.html")[Zig's Lovely Syntax]，2025 年 8 月 9 日发布。]

本文有点傻，因为语法是一门语言中最没意思的细节，但我还是忍不住一直在想，在使用花括号的语言中，Zig 把这个细节处理得多么恰到好处。而现在，你也不得不想这件事了。

乍一看，Zig 几乎与 Rust 一模一样，因为它大量借鉴了 Rust。而我认为，考虑到需要表达那么多语义，Rust 的语法很棒（见 #link("https://matklad.github.io/2023/01/26/rusts-ugly-syntax.html")[《Rust 丑陋的语法》]）。但 Zig 更进一步，这主要得益于更简单的语义，但也有一些纯语法的、有品味的决定。

== 整数字面量

九十二这个数怎样写？很简单，`92`。但它是什么类型？静态类型的语言往往有好几种整数：`u32`、`u64`、`u8`，字面量也往往有相应的语法：`92u8`、`92l`、`92z`。

Zig 没有后缀，因为在 Zig 中，所有整数字面量都是同一类型，即 `comptime_int`：

```zig
const an_integer = 92;
assert(@TypeOf(an_integer) == comptime_int);
```

整数字面量的值在编译时已知，在赋值 #display[`const x: i32 = 92;`]或类型归属 #display[`@as(i32, 92)`]时，会强制转换为具体的类型。

强调一下，这#emph[不是]类型推断，而是隐式的 comptime 强制转换。所以，像 #display[`var x = 92;`]这样的代码一般行不通，必须写明类型。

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

许多语言都有类似的特性，却都受困于缩进问题，而 Zig 漂亮地避开了。而且，最棒的是：在词法上，每一行都是单独的词法单元。由于 Zig 只有行注释，`\n` #emph[总是]空白。与大多数其他语言不同，Zig 的词法分析可以正确地逐行进行。

原始字符串，也许是 Zig 相对于 Rust 的最大改进。Rust 用 `r##""##` 语法来强行解决问题，从技术上说，该做的它都做到了，但前面提到的那些问题都在：缩进很凌乱；引号嵌套时，得调整井号的数目；原始字面量没有闭合，后面的词法结构就全乱了；而且 rustfmt 排出来的原始字符串往往相当难看。往好处说，这种语法至少不能用上下文无关文法来表达！

== 记录字面量

记录在案：Zig 采用了 C 的语法（C 倒是不会注意到）：

```zig
const p: Point = .{
    .x = 1,
    .y = 2,
}
```

`.{` 感觉很怪！到本文结束时，你就会明白它的道理。在这里，我只想指出 `.x = 1` 这一部分，它与赋值语法 `obj.x = 1` 一致。这很棒！这意味着，用 grep 查找 `".x ="`，就能得到写入某个字段的#emph[所有]地方。这极有价值：大多数使用都是读取，但要理解数据的流动，只需要考虑写入。能够机械地把所有的使用分为两类，一类是占多数的乏味的读取，一类是少数有意思的写入，对理解代码有奇效。

== 前缀类型

Zig 与 C 相差最大的地方，是类型的语法。C 采用螺旋规则，平白无故地令人困惑。在 Zig 中，所有类型都是前缀的：

```zig
u32      // 整数
[3]u32   // 由三个整数构成的数组
?[3]u32  // 由三个整数构成的数组，或者 null

// 指向……的指针
*const ?[3]u32
```

指针类型是前缀的，解引用则是后缀的，这样主语在前，动词在后，读起来更自然：#display[`ptr.* = 92;`]

== 标识符

Zig 有一种通用的语法，可以写“原始”标识符：#display[`@"a name which a space"`]它可以用来避免与关键字冲突，或者用来导出名字不是合法 Zig 标识符的符号。比起 Kotlin 那种讨人喜欢的 #display[#raw("`a name with a space`")，]它要多输入一点，但妙在重用了 Zig 的内建函数（`@TypeOf`）和字符串的语法。

== 函数

与 Rust 一样，Zig 的函数声明采用 `fn foo` 语法。比起 C/Java 风格，这是巨大的改进：`fn` 词法单元（在传统的 C 家族中完全没有）紧挨着函数名，所以用文本搜索 `fn name`，就可以快速找到函数。然后，Zig 又加上了一点小小的变化。在 Rust 中，我们写

```rust
fn add(x: i32, y: i32) -> i32
```

而 Zig 写

```zig
fn add(x: i32, y: i32) i32
```

箭头不见了！用了一段时间之后，我现在觉得，箭头输入起来非常恼人，看起来也是噪声。Rust 需要箭头，因为它有 lambda，返回类型可以推断，所以可写可不写。这就需要某种显式的语法，来告诉语法分析器有没有返回类型：

```rust
|| expression;
|| -> Type { }
```

而 lambda 和函数想使用一致的语法，也可以理解。但 Zig 没有 lambda，所以干脆规定必须写出类型。于是 main 就是

```zig
pub fn main() void {}
```

还有一件相关的小事：作为类型的名字，我想我更喜欢 `void`，而不是 `()`。

== 局部变量

Zig 用 `const` 和 `var` 把值绑定到名字：

```zig
const mid = lo + @divFloor(hi - lo, 2);
```

这还可以。刚从 Rust 过来，会觉得有点怪，因为 Rust 的 `const` 相当于 Zig 的 `comptime`，但几个月之后就不太注意得到了。我确实认为这一部分不算好，因为更常用的 `const` 反而更长。我认为 Kotlin 做得最到位：`val`、`var`、`fun`。注意，三个都是单音节的，不像 `const` 和 `fn`！音节数比字母数更重要！

与 Rust 一样，Zig 用

```ungrammar
'name' (':' Type)?
```

语法来标注类型，这比

```ungrammar
Type 'name'
```

更好，因为可选的部分放在后面，不论人看还是机器分析，都比放在前面容易。

== 合取是控制流

Zig 不使用 `&&` 和 `||`，而把相关的运算符写成 `and` 和 `or`：

```zig
while (count > 0 and ascii.isWhitespace(buffer[count - 1])) {
```

这样更容易输入，读起来也容易得多，但不用符号，还有更深层的理由。在 Zig 中，任何控制流都用关键字来标记。而布尔运算符会短路，所以它们#emph[就是]控制流！把它们当作普通的二元运算符，思维模型就完全错了。至于按位运算，Zig 当然使用 `&` 和 `|`。

== 显式的 return

Zig 和 Rust 都有语句和表达式。Zig 更偏向语句一些，要求显式地写出 return：

```zig
fn add(x: i32, y: i32) i32 {
  return x + y;
}
```

此外，由于没有 lambda，return 从哪里返回总是清楚的。对比一下 Rust：

```rust
async fn f() -> i32 {
    let x = async {
        return 92;
    }.await;
    x + 1
}
```

与此相关，块表达式的值是 void。块就是一列语句，末尾没有可选的表达式。这样，分号的问题就不存在了：Rust 关于分号的规则虽然足够清楚（在遇到宏之前），但要始终写对，总得费一点心思。在这里，Zig 更统一、更机械。

如果需要有值的块，Zig 有一种通用的语法，可以从带标签的块中跳出：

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

在 `if` 方面，Rust 的选择正确得有点学究气：必须写花括号：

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

这消除了可怕的“悬空 else”文法歧义。虽然在理论上很好，但单行的 `if` 表达式就显得太笨重。问题不在花括号，而在它们周围的空白：

```
if (a) b else c
if a { b } else { c }
```

但三元运算很重要！把简单的选择拆成多行的条件，会#emph[损害]可读性。Zig 采用传统的做法，圆括号必须写，花括号可写可不写：

```zig
  .direction = if (prng.boolean()) .ascending else .descending,
```

光是这样，确实会有 `goto: fail;` 式 bug 的风险。但在 Zig 中，格式化工具（不可配置，#link("https://matklad.github.io/2026/05/08/steering-zig-fmt.html")[由用户引导]）是编译器的一部分，凡是可能掩盖 bug 的格式错误，编译时都会捕获。例如，`1 -2` 会报错，因为减号周围的空白不一致，这表明可能混淆了负号与减号。对不正确的缩进，目前还不会报这样的错误（既然有 `zig fmt`，这样做的附加价值相对较小），但已列入计划。

注意：由于 Rust 要求 `if` 的分支是块，它就不得不使 `{ expr }` 与 `(expr)` 同义。否则，三元的 `if` 会更加没法用！语法设计很棘手！需不需要 `return`，与 if 中必须写 `()` 还是 `{}`，这两者并不正交！

== 循环

与 Python 一样，Zig 的循环可以带 `else`。与 Python 不同的是，循环是表达式，所以命令式的查找读起来很舒服：

```zig
pub const Word = for (.{ u8, u16, u32, u64, u128, u256 }) |W| {
    if (@bitSizeOf(W) >= bitset_capacity) break W;
} else unreachable;
```

Zig 没有像 Rust 的 `loop {` 或 Go 的 `for {` 那样在语法上无限的循环。通常我会认为这是缺点，因为这种循环的控制流不同，会影响编译器中的可达性分析，而让可达性取决于条件是否一眼就能看出是常量，我认为并不好。但是！Zig 把 `comptime` 语义放在最中心的位置，什么是、什么不是 comptime 常量，这套规则支撑着每一个特性，所以“任何等价于 `while (true)` 的东西”就足够精确了。顺便说一下，如今我倾向于把“无限”循环写成

```zig
for (0..safety_bound) |_| {

} else @panic("loop safety counter exceeded");
```

循环最多多少次就会跳出，几乎总是事先就有上界，值得把它断言出来，因为调试崩溃比调试挂起更容易。

`for`、`while`、`if`、`switch` 和 `catch` 都使用同一种语法来命名所捕获的值，这种语法受到 Ruby/Rust 的启发：

```zig
for (slice) |element| {
  use(element);
}

while (iterator.next()) |element| {
  use(element);
}
```

我喜欢这样：先是迭代器，然后是每一项的名字，逻辑上和语法上都是这个次序。

== 名字清晰

关于变量遮蔽，我有非常强烈的意见，而且两方面都有：有的代码错误地去用一个已经遭到遮蔽的变量，我花过好几个小时来调试；也有的代码不小心用了一个本应遮蔽掉的变量，我同样花过好几个小时来调试！我真的不知道，总的来说，究竟是禁止遮蔽更好，还是鼓励遮蔽更好！

Zig 当然禁止遮蔽，但有趣的是，这只是一场大战中的一役，这场战争要消灭名字解析中的一切复杂性。没有“prelude”，要使用 std 中的任何东西，都得导入：

```zig
const std = @import("std");
```

没有 glob 导入，要使用 std 中的某一项，就得导入它：

```zig
const ArrayList = std.ArrayList;
```

Zig 没有继承、mixin、依赖于参数的查找、扩展函数、implicit 或 trait，所以，如果看到 `x.foo()`，那么 `foo` 一定就是在 `x` 的类型上声明的一个乏味的方法。类似地，虽然 Zig 的 comptime 能力很强，但它#link("https://matklad.github.io/2025/04/19/things-zig-comptime-wont-do.html")[有意不允许]在编译时声明方法。

与 Rust 一样，Zig 曾经允许方法和字段同名，因为在调用处，从语法上其实足以分清哪个是哪个。但后来，Zig 去掉了这个特性。

更一般地说，Zig 没有命名空间。作用域中只能有一种 `foo`，而 Rust 允许这样的东西：

```rust
struct Point { x: i32, y: i32 }
fn Point(x: i32, y: i32) -> Point { Point { x, y } }
```

令我惊讶的是，Zig 这样做，几乎没有带来什么不便。原来，要访问任何东西，`foo.bar.baz` 就是所需的全部语法？对历史感兴趣的人，可以看 #link("https://github.com/brson/rust-dev-archives")[Rust 邮件列表归档]中的 “The module naming situation” 帖子，了解 Rust 的 `std::vec` 语法是怎样来的。

== 一切都是表达式

没有命名空间，这就触及了 Zig 语法最值得注意的（因为看不见的）特性，它与 Zig 语义最深刻的一面密切相关。一切都是表达式。我的意思是，值、类型和模式，在语法上不分范畴。它们当然是不同的东西。而且在通常的语言文法中，某一段文本指的是类型还是值，从#emph[语法上]就很明显：

```rust
let PATTERN: TYPE = VALUE;
```

所以，标准的做法是，三个范畴各有一套语法，每一套内部不能有歧义，但不同范畴之间#emph[可以]有歧义，因为在文法中的位置就决定了范畴：对 `let` 作语法分析时，`:` 之前的一切都是模式，`:` 与 `=` 之间是类型，`=` 之后是值。

这里有两个问题。首先，语法中会出现某种组合爆炸，因为三个范畴虽然描述不同的东西，结果却大体上都是同样的树状形态。

第二个问题是，要在文法中一直把范畴分开，可能很难。Rust #emph[一开始]在三个范畴之间划了一条鲜明的界线。但后来，情况变了。最初，Rust 只允许用 #display[`VALUE = VALUE;`]语法来赋值。但今天，还可以写 #display[`PATTERN = VALUE;`]来作拆包，如 #display[`(a, b) = (b, a);`]

类似地，turbofish 过去会使语法分析器从值模式转到类型模式，但现在有了 const 参数，它是值，却可以出现在类型的位置！

另一种办法是，根本不打这场仗。不必费力在语法中区分范畴，三者都用同样的表层语法来表达，以后在语义分析时再归类。事实上，#display[`VALUE = VALUE`]的例子已经是这样了：它们是不同的东西！一个是位置（左值），另一个是“真正的”值（右值），但两者的语法相同。

我不认为，语法上统一，就必然意味着语义上统一，但 Zig 确实对一切都一视同仁，都当作值，有 comptime 行为和运行时行为（有些值可能没有运行时行为，另一些则可能没有 comptime 行为）：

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

在类型的位置可以写 `if`，这偶尔有用。但更重要的是，简单的类型看起来与简单的值一样，始终如此，这门语言就显得清爽得多。

== 泛型

既然一切都是表达式，泛型类型的实例也不例外，写成这样：#display[`ArrayList(u32)`]

就是函数调用！不过，要做到这一点，得克制住耍花招的冲动。通常，语言依靠类型推断，来允许省略泛型参数。这就要求参数的#emph[语法]是可选的，于是泛型参数与非泛型参数要分成两个参数列表，还需要某种符号来引入泛型，如 `::<>` 或 `!()`。

Zig 以最蛮力的方式来解决这个语法难题。泛型参数从不推断，如果一个函数接受 3 个 comptime 参数和 2 个运行时参数，那么调用时总是写 5 个参数。与（没有）花哨的导入一样，合理的反应会是：“等等，难道我得一直写出类型吗？”而与导入一样，在实践中，这不成问题。诀窍在于 comptime 闭包。考虑泛型的 `ArrayList`：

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

创建 `ArrayList` 的实例时，必须指定类型 `T`。但后来#emph[使用]它时，不必再次指定，因为变量 `xs` 的类型已经捕获了 `T`。这是面向对象编程最重要的真理，它如此深刻，以至于根本没有人注意到：在真实的代码中，90% 的函数最适合写成（非虚的）方法。正因如此，真实的 Zig 程序中，标注的负担很低。

== 声明字面量

虽然 Zig 没有 Hindley-Milner 那种基于约束的类型推断，但它非常依赖一种特定的方式来传播类型。让我们回到第一个 `comptime_int` 的例子：

```zig
const x = if (condition()) 1 else 2;
```

这不能编译：`1` 和 `2` 是不同的 `comptime` 值，正因为不同，不能在运行时从中选择。需要把常量强制转换为具体的运行时类型：

```zig
const x: u32 = if (condition()) 1 else 2;

const x = @coerceTo(
  u32,
  if (condition()) 1 else 2,
);
```

但这没有把问题推得足够远，本质上还是那个 `if`，两个分支不相容。需要把强制转换下沉到各个分支：

```zig
const x = if (condition())
    @coerceTo(u32, 1)
else
    @coerceTo(u32, 2);
```

而这正是 Zig 的“结果位置语义”。类型“推断”运行的是一个简单的、从左到右的树遍历算法，很像解释器的 `eval`。事实上，它#emph[恰恰]就是 `eval`。Zig 不是编译器，它是解释器。`zig` 对表达式求值时，得到：

- 表达式的类型（是一个 Zig 的值），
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

解释这样的代码时，

```
obj.field = if (condition()) 1 else 2;
```

解释器把结果位置（`obj.field`）和类型沿着子表达式的树向下传递。各分支把结果直接存储到对象的字段中（每个分支内部都有一个 `store`，而不是在 `if` 之后只有一个），并且各自把自己的 comptime 常量强制转换为结果的运行时类型。

有了这种机制，指定枚举就可以用简洁的 `.variant` 语法：

```zig
const E = enum { a, b };

fn example(e: E) u32 {
    return switch (e) {
        .a => 1,
        (if (true) .b else .a) => 2,
    };
}
```

`zig` 对 switch 求值时，首先对受检项求值，得知它的类型是 `E`。对 `switch` 的分支求值时，它把条件的结果类型设为 `E`，于是字面量 `.a` 就强制转换为 `E`。第二个分支也是如此，在那里，结果类型还会进一步沿着 `if` 下沉。

结果类型语义，也解释了记录字面量前面的那个点：

```zig
const p: Point = .{
    .x = 1,
    .y = 2,
};
```

从语法上说，我们只是想把记录与块区分开来。但从语义上说，这个表达式应当得到什么类型，我们就想把字面量强制转换为什么类型。在 Zig 中，`.whatever` 是 `@ResultType().whatever` 的简写。

必须承认，在#emph[编写]代码时，`.{}` 起初确实让我觉得很怪（读到这个点，我倒不介意）。它可不好输入！但后来我加了一个 `..` 代码片段，让它展开为 `.{$0}`，问题就解决了。

轻便的记录字面量语法，好处非常大，因为它使一些相当漂亮的 API 成为可能。特别是，免费就能得到命名参数和默认参数：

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

Rust 没有命名参数，我其实并不怀念，因为总可以设计出不需要它们的 API。但在 Zig 中它们是免费的，所以我大量使用。就语法而言，花一份钱，就得到了两项特性（调用函数和初始化对象）！

== 内建函数

最后说说内建函数的语法，`@divExact`。有些人看到 Zig 代码，会觉得它怪异；另一些人即使从未见过 Zig，也会因为它而后悔自己选了那样的 GitHub 用户名。

每种语言都需要把“用户空间”的代码与编译器所支持的原始操作粘合起来。通常的办法是，给标准库特权，允许它定义没有函数体的固有函数，或者直接在语言中临时加入一些运算符（如 Rust 的 `as`）。Zig 确实也有不少运算符，如 `+` 或 `orelse`。但许多功能都由内建函数来承担，它们位于单独的语法命名空间中，所以 Zig 分出了 `@bitCast`、`@addrSpaceCast`、`@alignCast`、`@constCast`、`@ptrCast`、`@intCast`、`@floatCast`、`@volatileCast`、`@ptrFromInt` 和 `@intFromPtr`。既然每种变体都可以有自己的名字，就不需要重载类型转换。

还有用于类型归属的 #display[`@as(i32, 92)`。]类型在前，因为这里的机制是结果类型语义：`@as` 先把第一个参数作为类型来求值，再用它作为第二个参数的类型。有趣的是，我认为 `@as` 其实可以在用户空间中实现：

```zig
fn as(comptime T: type, value: T) T {
    return value;
}
```

在 Zig 中，函数参数的类型可以依赖于前面的（comptime）参数的值！

我最喜欢的内建函数是 `@import()`。首先，用它来导入代码，再明显不过了：#display[`const foo = @import("./foo.zig")`]文件来自哪里，一清二楚。

其次，它是反向的语法糖。你看，import 其实不是函数。不能写

```zig
const name = "./foo.zig";
const foo = @import(name);
```

从语法上说，`@import` 的参数必须是字符串。它其实是 #display[`import "./path.zig"`]语法，只不过借用了函数调用的形式，因为形状正好合适。

#divider

就是这样。只是一堆傻气的语法决定，合起来却成了一门读起来令人愉快的语言。至于大的教训，显然，语言的特性越少，所需的语法就越少。而语法少一般是好事，因为五花八门的语法构造，往往会互相踩脚。语言不是由一些正交的方面组合而成的。各种特性把语言往不同的方向拉扯，它们组合起来，可能自成一项神奇的特性，也可能拖累整个语言。

即使特性不多，而且已经固定，要选出好的具体语法，仍有许多工作要做：语法分析没有歧义，便于 grep，容易阅读，写起来也不太痛苦。聪明的做法，当然是从其他语言那里又偷又借，这不是因为熟悉，而是因为无情的自然选择往往会淘汰糟糕的想法。但语言的惯性很大，所以也不必害怕创新。看起来古怪的语法，如果真的好，人们会喜欢上它的。

Zig 的语法，有没有我不喜欢的地方？开始写本文时，我以为没有。但写着写着，我确实发现有一种形式让我恼火，就是带递增的 while 循环：

```zig
var i: u32 = 0;
while (i < 10) : (i+=1) {
    print("{d}", .{i});
}
```

它相当于 C 风格 `for` 循环的三分之二（没有声明部分），糟糕的原因也相同：控制流到处跳，与源代码的次序对不上。执行时从条件到循环体，再到递增，但在源代码中，递增却在条件与循环体之间。在 Zig 中，这种循环还多一个糟糕的原因：隔开递增的那个 `:`，我想是 Zig 中用符号而不是关键字来表达控制流的唯一例子。

这种形式过去相当重要，因为 Zig 没有计数循环。现在有了 #display[`for(0..10) |i|`]形式，所以我很想说，带递增的 while 是多余的。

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

但并不完全等价：如果 `body` 包含 `return`、`break` 或 `try`，`defer` 版本就会多运行一次 `increment`，这毫无用处，还可能根本就是 bug。唉，算了。
