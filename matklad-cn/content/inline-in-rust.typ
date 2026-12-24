#import "../common.typ": *

= Rust 中的 Inline <matklad-inline-in-rust>

#note[原文：#link("https://matklad.github.io/2021/07/09/inline-in-rust.html")[Inline In Rust]，2021 年 7 月 9 日发布。]

关于 Rust 的 #link("https://doc.rust-lang.org/reference/attributes/codegen.html#the-inline-attribute")[`#[inline]`] 属性，有许多口耳相传的知识。我常常发现自己在教别人它是怎样工作的，所以终于决定把它写下来。

买者自慎：这是我所知道的，未必是真实的。此外，`#[inline]` 的确切语义并没有定死，在将来的 Rust 版本中可能会改变。

== 内联展开为什么重要？

内联展开是一种优化变换，它把对函数的调用换成函数体。

举个平凡的例子，编译器在编译时可以把这段代码：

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

套用 #link("https://en.wikipedia.org/wiki/Frances_Allen")[Frances Allen] 和 #link("https://en.wikipedia.org/wiki/John_Cocke")[John Cocke] 的 #link("https://www.clear.rice.edu/comp512/Lectures/Papers/1971-allen-catalog.pdf")[A Catalogue of Optimizing Transformations] 中的话：

```
内联展开有许多明显的好处，其中两个是：

a. 完全没有函数调用的开销。
b. 调用者与被调用者一起优化。可以利用特定的参数值和
   参数关系：常量参数可以折叠进代码，被调用者中的不变
   指令可以移到调用者中不常执行的区域，等等。
```

换句话说，对提前编译的语言来说，内联展开是其他一切优化之母。它为编译器提供了应用进一步变换所必需的上下文。

== 内联展开与单独编译

内联展开与编译器中的另一个重要思想相冲突，那就是单独编译。在编译大程序时，最好把它们拆分为可以独立编译的模块，以便：

- 并行地处理一切。
- 把增量重新编译限制在发生变化的单个模块内。

为了实现单独编译，编译器公开函数的签名，但使函数体对其他模块不可见，这就阻止了内联展开。正是这种根本的张力，使得 Rust 中的 `#[inline]` 不仅仅是提示编译器把函数内联展开那么简单。

== Rust 中的内联展开

在 Rust 中，（单独）编译的单位是 crate。如果函数 `f` 定义在 crate `A` 中，那么 `A` 内部对 `f` 的所有调用都可以内联展开，因为编译器能完全访问 `f`。但是，如果从某个下游 crate `B` 调用 `f`，这样的调用就不能内联展开。`B` 只能访问 `f` 的签名，而不能访问它的函数体。

`#[inline]` 的主要用途就由此而来：它使跨 crate 的内联展开成为可能。没有 `#[inline]`，即使最平凡的函数也不能跨越 crate 边界内联展开。这个好处并非没有代价：编译器的实现方法，是在每个使用 `#[inline]` 函数的 crate 中都编译一份单独的副本，这会显著增加编译时间。

除了 `#[inline]`，还有两个例外。泛型函数是隐式可内联的。的确，编译器只有知道泛型函数是用哪些具体的类型参数实例化的，才能编译它。由于这只有在调用方的 crate 中才知道，所以泛型函数的函数体必须始终可用。

另一个例外是链接时优化。LTO 放弃了单独编译：它使所有函数的函数体都可用，代价是使编译慢得多。

== 实践中的内联展开

既然解释了底层的语义，就可以推断出使用 `#[inline]` 的一些经验法则。

#emph[第一]，不加区别地使用 `#[inline]` 不是好主意，因为这会使编译时间变长。如果你不在乎编译时间，更好的办法是在 Cargo profile 中设置 `lto = true`（#link("https://doc.rust-lang.org/cargo/reference/profiles.html#lto")[文档]）。

#emph[第二]，通常没有必要对私有函数使用 `#[inline]`：在 crate 内部，编译器一般能作出好的内联决定。有#link("https://twitter.com/ManishEarth/status/936084757212946432")[一个笑话]说，LLVM 判断函数应不应当内联的启发式规则是“应当”。

#emph[第三]，在构建应用程序时，等剖析表明某个小函数是瓶颈，再相应地使用 `#[inline]`。可以考虑在发布版本中使用 lto。对平凡的公开函数，主动加上 `#[inline]` 也许是合理的。

#emph[第四]，在构建库时，主动给小的非泛型函数加上 `#[inline]`。要特别注意 impl：`Deref`、`AsRef` 之类往往能从内联展开中受益。库不可能预见到所有的用法，所以不过早地让将来的用户吃亏是合理的。注意，`#[inline]` 不是传递的：如果平凡的公开函数调用平凡的私有函数，就需要对两者都加上 `#[inline]`。详见#link("https://github.com/matklad/benchmarks/tree/91171269f0a6e260a27111d07661021a89d20085/rust-inline")[这个基准测试]。

#emph[第五]，留意泛型函数。说泛型函数是隐式内联的，并不算太错。因此，它们常常是代码膨胀的原因。泛型函数，特别是库中的，应当写得尽量减少不想要的内联展开。举一个来自 #link("https://github.com/bytecodealliance/wasm-tools/blob/0486fb4de505b8116a0034bdde4918cd783325b9/crates/wat/src/lib.rs#L214-L222")[wat] 的例子：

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
+ #link("https://users.rust-lang.org/t/enable-cross-crate-inlining-without-suggesting-inlining/55004/9?u=matklad")[\@alexcrichton 的更多说明]。
+ #link("https://internals.rust-lang.org/t/inlining-policy-for-functions-in-std/14189/10?u=matklad")[\@alexcrichton 的再多一些说明]。

讨论见 #link("https://old.reddit.com/r/rust/comments/oh4s2j/blog_post_inline_in_rust/")[/r/rust]。

现在有了一篇后续文章：#link("https://matklad.github.io/2021/07/10/its-not-always-icache.html")[并不总是指令缓存的问题]。

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
