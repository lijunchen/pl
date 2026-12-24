#import "../common.typ": *

= 类型与 Zig 程序设计语言 <matklad-types-and-zig>

#note[原文：#link("https://matklad.github.io/2023/08/09/types-and-zig.html")[Types and the Zig Programming Language]，2023 年 8 月 9 日发布。]

这些笔记记录的是 Zig 类型系统中不那么显而易见的地方，以及我更深入地钻研这门语言之后感到意外的东西。

== 名义类型

Zig 的类型系统是名义的，尽管类型没有名字。结构体类型用 #display[`struct { field: T }`] 来声明。它是匿名的，要给类型命名，需要显式地赋值：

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

对表达式作简单的类型推断，方法是先递归地推断子表达式的类型，再由此得出结果的类型。例如，要推断 #display[`foo().bar()`] 的类型，就先得出 `foo()` 的类型，再在这个类型上查找方法 `bar`，方法的返回类型就是结果。

更复杂的类型推断则采用所谓的合一算法。它同样先递归地遍历表达式树，但这次并不直接推断类型，而是给每个子表达式指定一个类型变量，并生成把这些类型变量联系起来的方程。所以，第一阶段的结果是这样的：

```
x = y
Int = y
```

然后，在第二阶段求解这些方程，在这里得到 `x = Int` 和 `y = Int`。

通常，类型系统强大的语言总有某个地方要用到合一，不过作用范围往往有限（例如，Kotlin 一次推断一条语句的类型）。

有意思的是，Zig 不作合一，类型推断就是简单的单遍递归（至少应当是这样，我没有看过它实际上是怎样实现的）。所以，对像 #display[`fn reverse(comptime T: type, xs: []T) void`] 这样的泛型函数，调用处必须显式地传入类型：

```zig
pub fn main() void {
  var xs: [3]i32 = .{1, 2, 3};
  reverse(i32, &xs);
}
```

这是否意味着总是得传递类型？其实不然！事实上，唯一让人觉得麻烦的，是 `std.mem` 模块中操作切片的函数，但这只是因为切片是内建类型（其实是一种指针），没有方法。关键在于，在“泛型类型”上调用方法时，类型参数已经隐式地处于作用域中，不必指定。看这个例子：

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

运行时也有类似的情形。运行时有单一动态分派，它优先考虑第一个参数的动态类型；还有多重动态分派，它可以查看所有参数的动态类型。而这里，在编译时，第一个参数的类型得到了优待。与运行时一样，这涵盖了 80% 的用例！不过，我还是很希望像 `std.mem.eql` 这样的东西能成为切片上真正的方法……

== 强制的函数签名

语言服务器要做到边输入边分析，最好的招数之一，就是跳过依赖中的函数体。只要语言要求写出完整的签名，这就行得通。函数式语言习惯上允许省略签名，这项关键的优化也就无从谈起。正如#link("https://matklad.github.io/2023/08/01/on-modularity-of-lexical-analysis.html")[#emph[词法分析的模块化]]所说，这会影响以下所有方面：

- 增量编译，
- 并行编译，
- 对错误的健壮性。

我一直以为，既然 Zig 有疯狂的 `comptime`，就非得“开膛验尸”不可。但其实并非如此！Zig 没有 `decltype(auto)`，签名总是显式的！

来看看（例如）`std.mem.bytesAsSlice`：

```zig
fn bytesAsSlice(
  comptime T: type,
  bytes: anytype,
) BytesAsSliceReturnType(T, @TypeOf(bytes)) {
```

注意，返回类型不是 `anytype`，而是实实在在的类型。那里可以写复杂的计算，但看不到函数体内部。当然，也可以写 #display[`fn foo() @TypeOf(bar()) {`，]但我觉得这说得过去：`bar()` 会在编译时求值。换句话说，只有在 comptime 调用的函数，语言服务器才需要查看函数体。对这种用例，性能有可能提高不少！

与 Rust 对比一下，很有用处。在 Rust 中，可以写

```rust
fn sneaky() -> impl Sized {
  0i32
}
```

看起来你说明了接口，但其实不完全如此。像 `Send` 和 `Sync` 这样的自动 trait 会泄漏，下游代码可以检测到它们，结果（例如）借助基于 `Deref` 的特化，会根据是否实现了 `: Send` 来调用不同的方法：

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

Zig 在这里要严格得多，返回类型必须完整地写出来（不一定要写得漂亮，再看一眼 `bytesAsSlice`）。但它并不完美，推断出来的错误类型（`!T` 语法）就会造成真正的泄漏。一个糟糕的例子是这样的：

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

这里要检查 `main`，就确实需要剖析 `f` 的函数体，不能把错误联合当作抽象的。编译器分析 `main` 时，要停下来处理 `f` 的签名（签名很短，所以这非常快），然后处理 `f` 的函数体（这可能相当慢，那“神秘的内容”背后可能有大量代码）！不妨设想另一种语义：类型检查时，把推断出来的类型当作抽象的，至于错误是否穷尽，则由编译器较晚的一遍单独检查。这样，编译器只需要 `f` 的签名就可以检查 `main`，于是 `main` 和 `f` 的函数体可以并行检查。

今天就到这里！到目前为止，这个类型系统让我意外的地方是：

- 类型明明没有名字，类型系统却是名义的。

- 泛型不用合一，却没有带来过多的标注负担，因为方法会“闭包捕获”泛型参数。

- 签名是显式的，没有#link("https://wiki.dlang.org/Voldemort_types")[伏地魔类型]，只有错误联合是明显的例外。

讨论见 #link("https://ziggit.dev/t/types-and-the-zig-programming-language/1430")[ziggit.dev]。
