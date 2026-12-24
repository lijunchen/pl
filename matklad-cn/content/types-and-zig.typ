#import "../common.typ": *

= 类型与 Zig 程序设计语言 <matklad-types-and-zig>

#note[原文：#link("https://matklad.github.io/2023/08/09/types-and-zig.html")[Types and the Zig Programming Language]，2023 年 8 月 9 日发布。]

这些笔记记录 Zig 类型系统中不那么显然的方面，以及我在更深入地钻研这门语言之后感到意外的东西。

== 名义类型

Zig 有名义类型系统，尽管类型没有名字。结构体类型由 #display[`struct { field: T }`] 来声明。它是匿名的；要给类型命名，需要显式的赋值：

```zig
const S = struct {
  field: T,
};
```

尽管如此，类型系统是名义的，而不是结构的。下面的代码不能编译：

```zig
fn f() struct { f: i32 } {
  return .{ .f = 92 };
}

fn g(s: struct { f: i32 }) void {
  _ = s;
}

pub fn main() void {
  g(f()); // <- 类型不匹配
}
```

下面的代码则可以：

```zig
const S = struct { f: i32 };

fn f() S {
  return .{ .f = 92 };
}

fn g(s: S) void {
  _ = s;
}

pub fn main() void {
  g(f());
}
```

Zig 具有结构性的一处，是匿名结构体字面量：

```zig
pub fn main() void {
  const x                      = .{ .foo = 1 };
  const y: struct { foo: i32 } = x;
  comptime assert(@TypeOf(x) != @TypeOf(y));
}
```

`x` 和 `y` 的类型不同，但 `x` 可以强制转换为 `y`。

换句话说，Zig 的结构体是匿名的、名义的，但匿名结构体是结构的！

== 没有合一

对表达式作简单的类型推断，其方法是先递归地推断子表达式的类型，再由此推导出结果的类型。所以，要推断 #display[`foo().bar()`] 中的类型，先推导 `foo()` 的类型，然后在这个类型上查找方法 `bar`，并使用这个方法的返回类型。

更复杂的类型推断通过所谓的合一算法来工作。它从类似的对表达式树的递归遍历开始，但这次遍历并不直接推断类型，而是给每个子表达式指定一个类型变量，并生成把各类型变量联系起来的方程。所以，第一阶段的结果是这样的：

```
x = y
Int = y
```

然后，在第二阶段求解这些方程，在这里得到 `x = Int` 和 `y = Int`。

通常，类型系统强大的语言在某处都有合一，不过合一的作用范围往往有限（例如，Kotlin 一次推断一条语句的类型）。

有意思的是，Zig 不作合一，类型推断是简单的单遍递归（或者至少应当是，我没有看过它实际上是怎样实现的）。所以，每当有像 #display[`fn reverse(comptime T: type, xs: []T) void`] 这样的泛型函数时，调用处就必须显式地传入类型：

```zig
pub fn main() void {
  var xs: [3]i32 = .{1, 2, 3};
  reverse(i32, &xs);
}
```

这是否意味着总是得传递类型？其实不然！事实上，唯一让人觉得是负担的地方，是 `std.mem` 模块中操作切片的函数，但这只是因为切片是没有方法的内建类型（其实是一种指针）。关键在于，在“泛型类型”上调用方法时，其类型参数隐式地处于作用域中，不必指定。研究一下这个例子：

```zig
const std = @import("std");
const assert = std.debug.assert;

pub fn Slice(comptime T: type) type {
  return struct {
    ptr: [*]T,
    len: usize,

    fn init(ptr: [*]T, len: usize) @This() {
      return .{ .ptr = ptr, .len = len };
    }

    fn reverse(slice: @This()) void{
      ...
    }
  };
}

pub fn main() void {
  var xs: [3]i32 = .{1, 2, 3};
  var slice = Slice(i32).init(&xs, xs.len);

  slice.reverse(); // <- 看，没有类型！
}
```

这在运行时有类似的情形。在运行时，有单一动态派发，它优先考虑第一个参数的动态类型；还有多重动态派发，它可以查看所有参数的动态类型。在这里，在编译时，第一个参数的类型得到了优待。而且，与运行时类似，这涵盖了 80% 的用例！不过，我很希望像 `std.mem.eql` 这样的东西能成为切片上真正的方法……

== 强制的函数签名

对于边输入边进行的分析，语言服务器所能使出的最好招数之一，是跳过依赖中的函数体。只要语言要求完整的签名，这就行得通。在函数式语言中，习惯上把签名作为可选的，这就排除了这项关键的优化。正如#link("https://matklad.github.io/2023/08/01/on-modularity-of-lexical-analysis.html")[#emph[词法分析的模块化]]所说，这会影响以下所有方面：

- 增量编译，
- 并行编译，
- 对错误的健壮性。

我一直以为，带有疯狂的 `comptime` 的 Zig 需要“开膛验尸”。但其实并非如此！Zig 没有 `decltype(auto)`，签名总是显式的！

来看看（例如）`std.mem.bytesAsSlice`：

```zig
fn bytesAsSlice(
  comptime T: type,
  bytes: anytype,
) BytesAsSliceReturnType(T, @TypeOf(bytes)) {
```

注意，返回类型不是 `anytype`，而是实际的、真正的类型。你可以在那里写复杂的计算，但不能查看函数体内部。当然，也可以写 #display[`fn foo() @TypeOf(bar()) {`，]但这感觉是公平的：`bar()` 会在编译时求值。换句话说，语言服务器只需要查看在 comptime 调用的函数的函数体。这有可能大大提高这个用例的性能！

把它与 Rust 对比一下很有用。在 Rust 中，可以写

```rust
fn sneaky() -> impl Sized {
  0i32
}
```

虽然感觉上你是在说明接口，但其实不完全是这样。像 `Send` 和 `Sync` 这样的自动 trait 会泄漏，下游代码可以检测到这一点，并导致（例如）通过基于 `Deref` 的特化，根据是否实现了 `: Send` 而调用不同的方法：

```rust
struct X<T>(T);

impl<T: Send> X<T> {
  fn foo(&self) -> i32 { todo!() }
}

struct Y;
impl Y {
  fn foo(&self) -> String { todo!() }
}

impl<T> std::ops::Deref for X<T> {
  type Target = Y;
  fn deref(&self) -> &Y { todo!() }
}

fn f() -> impl Sized {
  ()
//  std::rc::Rc::new(())
}

fn main() {
  let x = X(f());
  let t = x.foo(); // <- 哪个 `foo`？
  // 答案在 f 的函数体内！
}
```

Zig 在这里要严格得多，必须完整地说出返回类型的名字（名字不一定要漂亮，再看一眼 `bytesAsSlice`）。但它并不完美，在推断出的错误类型（`!T` 语法）中，会发生真正的泄漏。一个糟糕的例子是这样的：

```zig
fn f() !void {
   // 神秘的内容！
}

pub fn main() !void {
  f() catch |err| {
    comptime assert(
      @typeInfo(@TypeOf(err)).ErrorSet.?.len == 1,
    );
  };
}
```

在这里，要检查 `main`，确实需要剖析 `f` 的函数体，不能抽象地对待错误联合。编译器在分析 `main` 时，需要停下来处理 `f` 的签名（这非常快，因为它非常短），然后处理 `f` 的函数体（这部分可能相当慢，那“神秘的内容”背后可能有大量代码）！思考另一种语义是很有意思的：在类型检查期间，抽象地对待推断出的类型，而错误的穷尽性检查则是编译器中单独的、较晚的一遍。这样，编译器只需要 `f` 的签名就可以检查 `main`。而这意味着可以并行地检查 `main` 和 `f` 的函数体。

今天就到这里！到目前为止，我发现的类型系统的意外之处是：

- 名义类型系统，尽管显然没有类型的名字。

- 不用合一的泛型，由于方法“闭包捕获”了泛型参数，并没有带来不合理的标注负担。

- 显式的签名，没有#link("https://wiki.dlang.org/Voldemort_types")[伏地魔类型]，但错误联合是明显的例外。

讨论见 #link("https://ziggit.dev/t/types-and-the-zig-programming-language/1430")[ziggit.dev]。
