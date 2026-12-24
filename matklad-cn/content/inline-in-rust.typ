#import "../common.typ": *

= Rust 中的 Inline <matklad-inline-in-rust>

#note[原文：#link("https://matklad.github.io/2021/07/09/inline-in-rust.html")[Inline In Rust]，2021 年 7 月 9 日发布。]

关于 Rust 的 #link("https://doc.rust-lang.org/reference/attributes/codegen.html#the-inline-attribute")[`#[inline]`] 属性，有许多口耳相传的知识。我经常要给别人讲解它是怎样工作的，所以终于决定写下来。

丑话说在前头：我写的是我所知道的，未必就是事实。此外，`#[inline]` 的确切语义并没有定死，将来的 Rust 版本可能会改变。

== 内联展开为什么重要？

内联展开是一种优化变换，它把对函数的调用换成函数体。

举个最简单的例子，编译器在编译时可以把这段代码：

```rust
fn f(w: u32) -> u32 {
    inline_me(w, 2)
}

fn inline_me(x: u32, y: u32) -> u32 {
    x * y
}
```

变换成这段代码：

```rust
fn f(w: u32) -> u32 {
    w * 2
}
```

套用 #link("https://en.wikipedia.org/wiki/Frances_Allen")[Frances Allen] 和 #link("https://en.wikipedia.org/wiki/John_Cocke")[John Cocke] 在 #link("https://www.clear.rice.edu/comp512/Lectures/Papers/1971-allen-catalog.pdf")[A Catalogue of Optimizing Transformations] 中的话：

```
内联展开有许多明显的好处，其中两个是：

a. 完全没有函数调用的开销。
b. 调用者与被调用者一起优化。可以利用特定的参数值和
   参数关系：常量参数可以折叠进代码，被调用者中的不变
   指令可以移到调用者中不常执行的区域，等等。
```

换句话说，对提前编译的语言来说，内联展开是其他一切优化之母。有了它，编译器才有足够的上下文，来作进一步的变换。

== 内联展开与单独编译

编译器中还有另一个重要思想，即单独编译，而内联展开与它相冲突。编译大程序时，最好把程序拆分为可以独立编译的模块，以便：

- 并行地处理一切。
- 增量编译时，只重新编译发生变化的那些模块。

为了实现单独编译，编译器公开函数的签名，但不让其他模块看到函数体，这样就没法内联展开了。正是由于这种根本的矛盾，Rust 中的 `#[inline]` 才不仅仅是提示编译器把函数内联展开那么简单。

== Rust 中的内联展开

在 Rust 中，（单独）编译的单位是 crate。如果函数 `f` 定义在 crate `A` 中，那么 `A` 内部对 `f` 的所有调用都可以内联展开，因为编译器能看到 `f` 的一切。但是，如果从某个下游 crate `B` 调用 `f`，就不能内联展开：`B` 只能看到 `f` 的签名，看不到它的函数体。

`#[inline]` 的主要用途就由此而来：有了它，才能跨 crate 内联展开。没有 `#[inline]`，再简单的函数也不能跨越 crate 边界内联展开。这个好处并非没有代价：编译器的做法是，在每个用到 `#[inline]` 函数的 crate 中都单独编译一份副本，这会显著增加编译时间。

除了 `#[inline]`，还有两个例外。一个是泛型函数，它们隐式地可以内联。的确，只有知道泛型函数用哪些具体的类型参数来实例化，编译器才能编译它，而这只有调用方的 crate 才知道，所以泛型函数的函数体必须始终可见。

另一个例外是链接时优化。LTO 放弃了单独编译：所有函数的函数体都可见，代价是编译慢得多。

== 实践中的内联展开

明白了背后的语义，就可以得出使用 `#[inline]` 的一些经验法则。

#emph[第一]，不加区别地到处使用 `#[inline]` 不是好主意，因为这会使编译时间变长。如果你不在乎编译时间，更好的办法是在 Cargo profile 中设置 `lto = true`（#link("https://doc.rust-lang.org/cargo/reference/profiles.html#lto")[文档]）。

#emph[第二]，私有函数通常没有必要使用 `#[inline]`：在 crate 内部，要不要内联，编译器一般能作出好的决定。有#link("https://twitter.com/ManishEarth/status/936084757212946432")[一个笑话]说，LLVM 判断函数该不该内联的启发式规则是“该”。

#emph[第三]，构建应用程序时，等剖析表明某个小函数是瓶颈，再给它加上 `#[inline]`。可以考虑在发布版本中使用 lto。对非常简单的公开函数，不妨主动加上 `#[inline]`。

#emph[第四]，构建库时，主动给小的非泛型函数加上 `#[inline]`。要特别注意 impl：`Deref`、`AsRef` 之类往往能从内联展开中受益。库不可能预见到所有的用法，不该过早地让将来的用户吃亏。注意，`#[inline]` 不是传递的：如果一个很小的公开函数调用一个很小的私有函数，就需要给两者都加上 `#[inline]`。详见#link("https://github.com/matklad/benchmarks/tree/91171269f0a6e260a27111d07661021a89d20085/rust-inline")[这个基准测试]。

#emph[第五]，留意泛型函数。说泛型函数是隐式内联的，也不算太错。因此，它们常常造成代码膨胀。编写泛型函数时，特别是在库中，应当尽量减少不必要的内联展开。举一个来自 #link("https://github.com/bytecodealliance/wasm-tools/blob/0486fb4de505b8116a0034bdde4918cd783325b9/crates/wat/src/lib.rs#L214-L222")[wat] 的例子：

```rust
// 公开的泛型函数。
// 如果不小心处理，会导致代码膨胀！
pub fn parse_str(wat: impl AsRef<str>) -> Result<Vec<u8>> {
  // 立即委托给非泛型函数。
  _parse_str(wat.as_ref())
}

// 便于单独编译的私有实现。
fn _parse_str(wat: &str) -> Result<Vec<u8>> {
    ...
}
```

== 参考资料

+ #link("https://doc.rust-lang.org/reference/attributes/codegen.html#the-inline-attribute")[语言参考手册]。
+ #link("https://nnethercote.github.io/perf-book/inlining.html")[Rust 性能书]。
+ \@alexcrichton #link("https://github.com/rust-lang/hashbrown/pull/119#issuecomment-537539046")[对 inline 的解释]。注意，实际上编译时间的成本比我所说的更高：内联函数是按代码生成单元（codegen unit）而不是按 crate 编译的。
+ #link("https://users.rust-lang.org/t/enable-cross-crate-inlining-without-suggesting-inlining/55004/9?u=matklad")[\@alexcrichton 的又一篇说明]。
+ #link("https://internals.rust-lang.org/t/inlining-policy-for-functions-in-std/14189/10?u=matklad")[\@alexcrichton 的再一篇说明]。

讨论见 #link("https://old.reddit.com/r/rust/comments/oh4s2j/blog_post_inline_in_rust/")[/r/rust]。

本文现在有了续篇：#link("https://matklad.github.io/2021/07/10/its-not-always-icache.html")[并不总是指令缓存的问题]。

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
