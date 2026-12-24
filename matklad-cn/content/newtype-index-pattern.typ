#import "../common.typ": *

= newtype 下标模式 <matklad-newtype-index-pattern>

#note[原文：#link("https://matklad.github.io/2018/06/04/newtype-index-pattern.html")[Newtype Index Pattern]，2018 年 6 月 4 日发布。]

与#link("https://matklad.github.io/2018/05/24/typed-key-pattern.html")[前一篇文章]类似，我们要再一次给没有类型也照样能用的 Rust 代码加上类型。这一次，要改进的是一个随处可见的模式：用下标来管理有环的数据结构。

== 问题

我们常常要处理含有某种环的数据结构：对象 `foo` 引用 `bar`，`bar` 引用 `baz`，`baz` 又引用 `foo`。教科书上的例子是由顶点和边组成的图。不过在实践中，真正的图很少见，更常遇到的是带父指针的树，其中有大量平凡的环。有时候，有环的图是隐含的：`Employee` 可以是某个 `Department` 的主管，而 `Department` 又有一个由 `Vec<Employee>` 表示的员工列表。这可以说是一种伪装的图：在通常的图中，所有顶点的类型都相同，而这里 `Employee` 和 `Department` 是不同的类型。

在任何语言中，处理这样的数据结构都不容易。要造成 `A` 指向 `B` 而 `B` 又指回 `A` 的局面，就需要某种形式的可变性。的确，`A` 和 `B` 必须先创建其中一个，而它刚构造出来时不可能指向另一个。可以像 OCaml 那样用 `let rec`，或像 Haskell 那样用惰性，来掩盖这种可变性，但它依然存在。

Rust 往往会把隐蔽的问题以编译期错误的形式暴露出来，所以用 Rust 实现这样的图颇有难度。通常有三种做法：

- 引用计数，见 #link("https://github.com/nrc/r4cppp/blob/master/graphs/README.md#rcrefcellnode")[nrc] 的讲解；
- arena 加真正的循环引用，见 #link("https://exyr.org/2018/rust-arenas-vs-dropck/")[simonsapin] 的讲解（这一种真的很巧妙！）；
- arena 加整数下标，见 #link("http://smallcultfollowing.com/babysteps/blog/2015/04/06/modeling-graphs-in-rust-using-vector-indices/")[nikomatsakis] 的讲解。

（看来，把 Haskell 的单子教程用 Rust 重写一遍，得到的就是讲图的博客文章。）

我个人最喜欢下标的做法。不过，它在可读性上带来了一个有意思的难题。用引用时，`foo` 的类型是 `&Foo`，一看就知道这个 `foo` 是什么、能拿它做什么。而用下标时，只有 `foo: usize`，看不出能想办法由它得到一个 `Foo`。更糟的是，如果有两类对象（如 `Foo` 和 `Bar`）都用下标，最后就可能出现 `thing: usize`。用 `usize` 写代码其实相当顺利（我好像从来没有用错过下标类型），但日后阅读就比较费劲，因为 `usize` 对“能做什么”的提示要少得多。

== newtype 技巧

缓解这个问题的一个办法，是给 `usize` 加一层 newtype 包装：

```rust
struct Foo;

#[derive(Debug, Copy, Clone, Ord, PartialOrd, Eq, PartialEq, Hash)]
struct FooIdx(usize);

struct Arena {
    foos: Vec<Foo>,
}

impl Arena {
    fn foo(&self, foo: FooIdx) -> &Foo {
        &self.foos[foo.0]
    }
}
```

在这里，“应当用 `FooIdx` 作 `Vec<Foo>` 的下标”仍然只是约定。Rust 很棒的一点是，我们可以把这个约定变成在类型检查时验证的性质。只要加上适当的 impl，就应该能直接用 `FooIdx` 作 `Vec<Foo>` 的下标：

```rust
#[test]
fn direct_indexing(foos: Vec<Foo>, idx: FooIdx) {
    let _foo: &Foo = &foos[idx];
}
```

这个 impl 是这样的：

```rust
use std::ops;

impl ops::Index<FooIdx> for Vec<Foo> {
    type Output = Foo;

    fn index(&self, index: FooIdx) -> &Foo {
        &self[index.0]
    }
}
```

== 相干性

研究一下为什么允许写这个 impl，会很有启发。在 Rust 中，类型、trait 和 impl 是分开的。这就可能产生一个问题：如果同一对（trait，类型）有两个 impl 块，该怎么办？显而易见的选择是从一开始就禁止出现两个 impl，Rust 正是这样做的。

真要实施这条限制，却很棘手！最简单的规则是“如果当前编译的这组 crate 中含有重复的 impl，就报错”，但它有严重的缺陷。首先，这是全局检查，需要了解所有参与编译的 crate，所以检查要推迟到编译的后期阶段。它与依赖也配合得极差：两个完全不相干的 crate，只因同时出现就可能编译失败。更有甚者，它其实并没有解决问题，因为编译器未必事先知道所有 crate 的集合。例如，可以在运行时通过动态库加载额外的代码；如果程序与动态库中有重复的 impl，就可能悄无声息地出问题。

要想自由地组合 crate，我们需要强得多的性质：不仅是当前编译的这组 crate，而且所有现存的、甚至将来的 crate，都不得违反“只有一个 impl”的限制。这究竟怎么可能检查呢？难道 `cargo publish` 要在整个 crates.io 上寻找相互冲突的 impl 吗？

幸运的是（而且这美得令人惊叹），这个关乎全世界的全局性质，可以放宽成局部性质。最简单的形式是规定：`impl Foo for Bar` 只能出现在定义 `Foo` 的 crate 中，或者出现在定义 `Bar` 的 crate 中。关键在于，无论由哪一方定义这个 impl，它都必须用到另一方，这样就能发现冲突。

这一切都很巧妙，可是我们刚才为 `Vec` 定义了 `Index` 的 impl，而 `Index` 和 `Vec` 都来自标准库！这怎么可能？诀窍在于 `Index` 有一个类型参数：`trait Index<Idx: ?Sized>`。它可以说是 trait 的模板，用具体类型代换类型参数之后，才得到“真正的”trait。由于 `FooIdx` 是本地类型，得到的 `Index<FromIdx>` trait 也就算作本地的。这里的确切规则相当微妙，#link("https://github.com/rust-lang/rfcs/pull/2451")[这份 RFC] 解释得很好。

== 更多的 impl

`Index<FooIdx>` 与 `Index<BarIdx>` 是不同的 trait，所以同一个类型可以同时实现两者。这对装有不同类型的容器很方便：

```rust
struct Arena {
    foos: Vec<Foo>,
    bars: Vec<Bar>,
}

impl ops::Index<FooIdx> for Arena { ... }

impl ops::Index<BarIdx> for Arena { ... }
```

为 newtype 下标定义算术运算和转换也很有用。我写了一个 #link("https://crates.io/crates/typed_index_derive")[`typed_index_derive`] crate，用过程宏自动生成这些样板代码，最终结果如下：

```rust
#[macro_use]
extern crate typed_index_derive;

struct Spam(String);

#[derive(
    // 普通数据常用的 derive
    Debug, Copy, Clone, Ord, PartialOrd, Eq, PartialEq, Hash,

    TypedIndex
)]
#[typed_index(Spam)] // 用作 `&[Spam]` 的下标
struct SpamIdx(usize); // 也可以用 `u32` 代替 `usize`

fn main() {
    let spams = vec![Spam("foo".into()), Spam("bar".into()), Spam("baz".into())];

    // `usize` 与 `SpamIdx` 之间的转换
    let idx: SpamIdx = 1.into();
    assert_eq!(usize::from(idx), 1);

    // 用 `SpamIdx` 作 `Vec<Spam>` 的下标；`IndexMut` 也可以
    assert_eq!(&spams[idx].0, "bar");

    // 用它作 `Vec<usize>` 的下标，理所当然地不允许
    // vec![1, 2, 3][idx]
    // error: slice indices are of type `usize` or ranges of `usize`

    // 下标可以加减 `usize`
    assert_eq!(&spams[idx - 1].0, "foo");

    // 两个下标之差是 `usize`
    assert_eq!(idx - idx, 0usize);
}
```

讨论见 #link("https://www.reddit.com/r/rust/comments/8ohaj4/blog_post_newtype_index_pattern/")[/r/rust]。
