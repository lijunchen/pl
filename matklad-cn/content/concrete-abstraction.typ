#import "../common.typ": *

= 代码的坏味道：具体的抽象 <matklad-concrete-abstraction>

#note[原文：#link("https://matklad.github.io/2020/08/15/concrete-abstraction.html")[Code Smell: Concrete Abstraction]，2020 年 8 月 15 日发布。]

这是一篇泛泛而谈的编程哲学文章，没有量化的论证，但有一些可以照做的建议和一个案例。

假设程序中有两个类型，`Blorb` 和 `Gonk`。再假设它们都能 `blag`。

加上下面这个 trait 有意义吗？

```rust
trait Blag {
    fn blag(&mut self);
}
```

我认为，只有当你有这样的函数时，才有意义：

```rust
fn blagyify<T: Blag>(x: T) {
    ...
}
```

也就是说，程序的某个部分对 `T: Blag` 是泛型的。

如果每一处 `x.blag()` 中的 `x` 不是 `Blorg` 就是 `Gonk`，从来不是 `T`（每次使用都是#emph[具体的]），那你就不需要这个抽象。这里的“需要”是字面意思：把 trait 换成两个都叫 `blag` 的固有方法，代码基本上还是一样。在这里使用 trait，并没有实现任何#link("https://caseymuratori.com/blog_0015")[语义压缩]。

考虑到抽象是有成本的，“不需要”还可以加强为“多半不应当”。

#boxed(title: [抽象的成本是什么？])[
#emph[第一]是认知成本：泛型（以及一般的抽象）往往比具体的东西更难理解。我认为，一个人抽象的#emph[本领]再高，也是如此。我擅长数学，而数学比一般的代码不知复杂多少倍；即便如此，我还是觉得具体的代码更容易理解。这里也有例外（对 `T: Default` 能做的事比对 `Blorb` 少），但它们似乎只是例外，而不是常见情形。

#emph[第二]，在 Rust 中，还有编译时间的成本。重要的是理解#emph[为什么]会这样。“trait 对编译器来说更难理解”是错误的理由。Rust 用单态化来编译泛型代码。对每个不同的 `T`，`fn foo<T>` 都要重新编译一次，而且是#emph[每个 crate] 一次。如果 `foo<T>` 定义在 crate `a` 中，而 crate `b` 和 `c` 都调用了 `foo::<i32>`，那么 `rustc` 就会把同样的代码编译两遍。

#emph[第三]，往往就是要写、要读的代码更多。考虑最初的 `Blag` 例子。不抽象时，有两个带 `blag` 函数的固有 impl。抽象时，有同样的两个 impl，加上一个 trait 定义，#emph[再加上]每个调用处的 `use Blag`。
]

不追求抽象，往往能得到更具体的接口。Haskell 中的单子就是带有 `>>=` 的东西，这话说了等于没说。Rust 和 OCaml 这样的语言无法表达一般的单子，但仍然有具体的单子。`>>=` 对 future 来说叫 `and_then`，对列表来说叫 `flat_map`。这些名字比 `>>=` #emph[更具体]，也更容易理解。只有想写出对单子的类型本身泛型的代码时，才需要 `>>=`，而这种情况很少发生。

另一个主要以具体方式使用的抽象，是汇集的层次结构。在 Java 或 Scala 中，凡是能容纳其他东西的东西，都归入一整套类型层次结构。Rust 的类型系统无法表达 `Collection` trait，所以我们只好直接使用 `Vec`、`HashSet` 和 `BTreeSet`。而这在实践中其实并不成问题。事实证明，编写对汇集（而不仅仅是对迭代器）泛型的代码并没有那么有用。“可是这样以后就能更换汇集类型”，这个理由似乎也被高估了：合理的汇集类型往往只有一种。而且，把 `HashSet` 换成 `BTreeSet`，大多只需改动定义处，因为两者的接口恰好几乎相同。我唯一怀念 Java 汇集的时候，是返回 `Vec<T>` 而本意是一般的#emph[无序]汇集。在 Java 中，这个区别由 `List<T>` 与 `Collection<T>` 来体现。Rust 对此没有内建的支持。可以定义一个 `VecSet<T>(Vec<T>)`，但似乎不值得费这个劲。

汇集也有 `>>=` 的问题：把相近的同义词压缩到同一个名字之下。Java 的 #link("https://docs.oracle.com/javase/7/docs/api/java/util/Queue.html")[Queue] 有 `add`、`offer`、`remove` 和 `poll` 方法，因为它既要是汇集，又是一种特殊的汇集。在 C++ 中，`vector` 的压入操作必须写成 `push_back`，以便按鸭子类型与 `deque` 的 `front` 和 `back` 相配。

#aside[
汇集的层次结构是把方法名搞混的充分条件，但不是必要条件。Rust 的 `BinaryHeap` 本应有 `BinaryHeap::pop_max` 方法。可惜，我们只能用 `pop`；再加上这个堆出人意料而又毫无用处地是大顶堆，结果就是学生们浪费了大把时间，去调试行为异常的 Dijkstra 算法。
]

最后，是先前答应的案例！rust-analyzer 需要把一批内部类型转换成另一批类型，后者便于变成语言服务器协议的 JSON 消息。`ra::Completion` 转换成 `lsp::Completion`；`ra::Completion` 包含 `ra::TextRange`，后者转换成 `lsp::Range`，等等。

最初的实现从一个表示转换的抽象开始：

```rust
pub trait Conv {
    type Output;
    fn conv(self) -> Self::Output;
}
```

这个抽象并不适用于所有情形：有时转换需要额外的上下文。例如，要把 rust-analyzer 的偏移量（字节在文件中的位置）转换成 LSP 的位置（`(line, column)` 序对），就需要一张记录换行符位置的表。这很容易处理：

```rust
pub trait ConvWith<CTX> {
    type Output;
    fn conv_with(self, ctx: CTX) -> Self::Output;
}
```

自然，由此就有了一张错综复杂的网，由相互委托的 impl 织成。典型的 impl 是这样的：

```rust
impl ConvWith<&LineIndex> for TextRange {
    type Output = Range;
    fn conv_with(
        self,
        line_index: &LineIndex,
    ) -> lsp_types::Range {
        Range::new(
            self.start().conv_with(line_index),
            self.end().conv_with(line_index),
        )
    }
}
```

另外还有几个真正泛型的 impl，用来转换迭代器，只要其中的元素可以转换。

这段代码很难理解。它也很难用：如果调用 `.conv` 没有立刻成功，就要花很多时间，才能找出究竟是哪个 impl 不适用。最后，代码的写法上还有许多偶然的（“偶然复杂性”的那种偶然）变化：`CTX` 时而按值传递，时而按引用传递，时而用泛型参数，时而用关联类型，等等。

我实在恼火：这种概念上简单的、纯粹的样板操作，竟写成了聪明而花哨的抽象。关键在于，这个抽象的使用几乎全都是具体的（除了那几个迭代器的 impl）。于是，我把整座大厦换成了简单得多的代码，即一批函数：

```rust
fn range(
    line_index: &LineIndex,
    range: TextRange,
) -> lsp_types::Range {
    let start = position(line_index, range.start());
    let end = position(line_index, range.end());
    lsp_types::Range::new(start, end)
}

fn position(
    line_index: &LineIndex,
    offset: TextSize,
) -> lsp_types::Position {
    ...
}
```

简单性和易用性都大大提高了。现在，我不必输入 `x.conv()`，再去琢磨为什么我认为应当适用的 impl 却不适用；只要自动补全 `to_proto::range`，编译器就会确切地告诉我哪些类型对不上。

我失去了花哨的迭代器 impl，但这次提交的#link("https://github.com/rust-analyzer/rust-analyzer/pull/4418/commits/1586bab0b97bef411e6187dfc389557edbc5a16e")[总 diff] 是 `+999,-1123`。那些 impl 中确实有一些代码重用，但从总体压缩效果来看并不划算，更不用说还要为额外的复杂性交税。

总而言之，“这个抽象是不是只以具体的方式使用？”是一个关于代码总体形态的有意义的问题。如果答案是“是！”，那么这个抽象就可以换成若干等价的、不抽象的实现。由于后者往往更简单、更短、更直接，所以“具体的抽象”可以视为代码的坏味道。不过和往常一样，任何抽象的编程建议都只能用于具体的情境：不要盲目地把抽象换成具体，要检查这里给出的理由是否适用于你的具体情形！

讨论见 #link("https://www.reddit.com/r/rust/comments/iaic5w/blog_post_code_smell_concrete_abstraction/")[/r/rust]。
