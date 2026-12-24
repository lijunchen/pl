#import "../common.typ": *

= 三种不同的 cut <matklad-three-different-cuts>

#note[原文：#link("https://matklad.github.io/2023/07/16/three-different-cuts.html")[Three Different Cuts]，2023 年 7 月 16 日发布。]

在本文中，我们来看 Rust、Go 和 Zig 怎样表达函数 `cut` 的签名，它是字符串操作的利器。cut 接受字符串和模式，在模式第一次出现的地方把字符串切开：#display[`cut("life", "if") = ("l", "e")`。]

乍一看，它像是把搜索和切片不正交地混在一起。但在实践中，许多临时的字符串处理都可以用 `cut` 优雅地表达。

许多东西都是 `key=value` 对，cut 在这里完美适用。而且，许多更复杂的序列，如 #display[`--arg=key=value`，]可以看作嵌套的对。可以先在 `=` 处切一次，得到 `--arg` 和 `key=value`，再切第二次，把 `key` 与 `value` 分开。

在 Rust 中，这个函数是这样的：

```rust
fn split_once<'a, P>(
  &'a self,
  delimiter: P,
) -> Option<(&'a str, &'a str)>
where
  P: Pattern<'a>,
{
}
```

Rust 的 `Option` 很适合作结果类型，它清楚地描述了在字符串中根本找不到模式时函数的行为。生命周期 `'a` 表达了结果与输入之间的关系：结果的两部分都是 `&'a self` 的子串，所以只要还在使用它们，原来的字符串也必须保持存活。最后，分隔符不是另一个字符串，而是泛型的 `P: Pattern`。这使签名有些拥挤，但允许把字符串、单个字符，甚至 #display[`fn(c: char) -> bool`] 函数用作模式。

使用这个函数时，有多种方式来访问结果：

```rust
// 向上传播 `None`：
let (prefix, suffix) = line.split_once("=")?;

// 以临时的方式处理 `None`：
let Some((prefix, suffix)) = line.split_once("=") else {
    return
};

// 忽略 `None`：
if let Some((prefix, suffix)) = line.split_once("=") {
    ...
};

// 以对称的方式处理 `Some` 和 `None`：
let result = match line.split_once("=") {
    Some((prefix, suffix)) => { ... }
    None => { ... }
};

// 只访问结果的一个分量：
let suffix = line.split_once("=")?.1;

// 用高阶函数提取键，并带有默认值：
let key = line.split_once("=")
    .map(|(key, _value)| key)
    .unwrap_or(line);
```

Go 的等价物是：

```go
func Cut(s, sep string) (before, after string, found bool) {
    ...
}
```

它的名字更好！重要的是，常用的、作为积木的函数要有短小易记的名字，而“cut”恰好完美地说明了这个函数所做的事。Go 没有 `Option`，但允许多个返回值，而且 Go 中的任何类型都有零值，所以可以用布尔标志来表示 `None`。有意思的是，如果在 `s` 中找不到 `sep`，`after` 就设为 `""`，而 `before` 设为 `s`（即整个字符串）。这偶尔有用，对应于最后那个 Rust 例子。但这也不是从签名就能立刻看出来的，而是需要记住的额外细节。对一个基础的函数来说，这也许没有问题！与 Rust 类似，所得的字符串与 `s` 指向同一块内存。没有生命周期，但有一个潜在的性能陷阱：如果所得的字符串之一还存活，整个 `s` 就不能垃圾回收。

在 Go 中，使用这个函数的方式没有多少花样：

```go
prefix, suffix, ok = strings.Cut(line, "=")
if !ok {
    ...
}
```

Zig 的标准库还没有等价的函数，但多半总有一天会有，签名可能是这样的：

```zig
pub fn cut(
    s: []const u8,
    sep: []const u8
) ?struct { prefix: []const u8, suffix: []const u8 } {
    ...
}
```

与 Rust 类似，Zig 可以表达可选的值。与 Rust 不同，option 是内建的，而不是用户定义的类型（Zig #emph[能够]表达泛型的、用户定义的 option，但选择不这样做）。Zig 中的所有类型都严格地使用前缀写法，所以前导的 `?` 简洁地表示了可选性。Zig 没有一等的元组类型，但有非常简洁灵活的类型声明语法，所以可以返回带名字的元组。有意思的是，这个匿名的结构体仍然是名义类型，而不是结构类型！与 Rust 类似，`prefix` 和 `suffix` 与 `s` 借用同一块内存。与 Rust 不同，这没有在签名中表达出来：虽然在这里很显然，生命周期会与 `s` 而不是 `sep` 绑定，但没有类型系统的护栏。

由于 `?` 是内建类型，处理结果需要一些特殊的语法，但有意思的是，它给人的感觉反而没有 Rust 版本那么特例化，而且更通用。

```zig
// 向上传播 `null` / 以临时的方式处理 `null`。
const cut = mem.cut(line, "=") orelse return null;
const cut = mem.cut(line, "=") orelse return;

// 忽略或处理 `null`。
if (mem.cut(line, "=")) |cut| {

} else {

}

// Go 的语义：提取键，并带有默认值
let key = if (mem.cut(line, "=")) |cut| cut.first else line;
```

这个故事的寓意是什么？要顺着语言的纹理来做：在不同的语言中表达同一个概念，通常需要略有不同的词汇。

#strong[更新（2025-04-21）：]如今，Zig 支持元组解包：

```zig
fn cut(
    haystack: []const u8,
    needle: []const u8,
) ?struct { []const u8, []const u8 } {
    const index = std.mem.indexOf(u8, haystack, needle) orelse
        return null;
    return .{
        haystack[0..index],
        haystack[index + needle.len ..],
    };
}

test cut {
    const salutation = "hello world";
    const greeting, const target = cut(salutation, " ").?;
}
```
