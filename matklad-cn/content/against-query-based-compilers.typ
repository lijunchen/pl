#import "../common.typ": *

= 反对基于查询的编译器 <matklad-against-query-based-compilers>

#note[原文：#link("https://matklad.github.io/2026/02/25/against-query-based-compilers.html")[Against Query Based Compilers]，2026 年 2 月 25 日发布。]

#link("https://thunderseethe.dev/posts/compiler-education-deserves-a-revoluation/")[基于查询的编译器如今风靡一时]，所以，似乎正该在那片水域中标出一些危险的浅滩。

基于查询的编译器，是把增量计算的想法直截了当地应用于，你猜对了，编译。编译器不过是简单的文本变换程序，实现为许多函数。可以把编译器在特定输入源代码上的一次#emph[运行]，可视化为由函数调用构成的图：

#pic(image("figures/1.svg", alt: ""))

在这个示意图中，方块是输入，如文件文本或编译器的命令行参数；`g` 是中间函数（例如类型检查），用不同的参数调用了两次；而 `f` 和 `h` 是顶层函数（编译可执行文件，或为 LSP 计算补全建议）。

看着这张图，怎样使编译器成为“增量的”就很显然：如果某个输入改变，只要重新计算从改变了的输入到根“查询”的路径上的结果就足够了：

#pic(image("figures/2.svg", alt: ""))

再稍微思考一下，就能推导出“提早截断”优化：

#pic(image("figures/3.svg", alt: ""))

如果函数的输入改变了，但其结果没有改变（例如，空白的改动不影响函数的类型），就可以提早停止传播改动。

而这……基本上就是全部了。这个方案的美妙之处在于它那银弹般的色泽：可以不假思索地应用于任何计算，而且只要有一点元编程，甚至不必对编译器的代码作显著的改动。

#link("https://simon.peytonjones.org/assets/pdfs/build-systems-jfp.pdf")[《Build Systems à la Carte》] 是这里应读的经典论文。在构建系统中，查询是不透明的进程，其输入和输出是文件。在基于查询的编译器中，查询就是函数。

#divider

我们之所以想要它，首先是为了增量编译：特别是在 IDE 的环境中，编译器需要对由微小编辑构成的流作出反应，而它的时间预算大约是 100 毫秒。在这里，用大 O 来思考很有用：对改动作出反应的时间，应当与改动的大小成正比，而不是与代码库的总大小成正比。O(1) 的改动导致对 O(N) 的代码库作 O(1) 的更新。

类似的大 O 思考也说明了这个方案的主要局限：更新的工作量不可能小于结果的改动。

举一个例子。假设我们的“编译器”把短语变为大写：

```
compile("hello world") == "HELLO WORLD"
```

这很容易增量化，因为改动输入中的几个字母，只会改动输出中的几个字母：

```
compile("hallo world") == "HALLO WORLD"
```

但现在假设我们的“编译器”是散列或加密函数：

```
compile("hello world") == "a948904f2f0"
compile("hallo world") == "a7336983eca"
```

可以证明，不可能使它成为有用的增量计算。#emph[可以]把加密实现为由函数调用构成的图，也#emph[可以]对它应用一般的增量配方。只不过不会很快。

原因在于雪崩性质：对好的加密来说，改动输入的任何一位，都应当使输出中大约一半的位翻转。所以，仅仅是改动输出的工作（完全忽略计算哪些需要改动的工作），就是 O(N) 而不是 O(1)。

#quote(block: true)[
基于查询的编译器的效果，受限于源语言的依赖结构。
]

这里一个特别讨厌的效应是，即使只有#emph[潜在的]雪崩，即某种改动#emph[可能]影响输出的一大部分，尽管通常并不会，增量引擎也很可能会花费一些 CPU 时间或内存来确认不存在依赖。

#divider

在我的 #display[#link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[《Three Architectures For Responsive IDE》]]中，基于查询的编译是作为第三种、后备的选项来介绍的。我仍然认为这基本上是对的：身为语言设计者，我认为值得听从你内心的 #link("https://grugbrain.dev")[Grug]，把对查询的需要沿着编译流水线尽可能往后推，并坚持使用更直接的做法。#emph[不]用查询更简单，更快，也更容易变快（剖析基于查询的编译器，是一种特殊的跨栏赛跑）。

Zig 和 Rust 提供了很好的对比。在 Zig 中，可以完全孤立地对每个文件作语法分析，所以编译一开始就独立地、并行地对所有文件作语法分析。由于在 Zig 中，每个名字都需要显式地声明（没有 `use *`），名字解析也可以按文件来进行，不需要查询。Zig 甚至更进一步，直接把无类型的 AST 转换为 IR，并在这个过程中产生一大堆错误（例如，“`var` 不需要是可变的”）。详见 #display[#link("https://mitchellh.com/zig/astgen")[《Zig AstGen: AST => ZIR》]。]等到编译器进入受跟踪的查询时，它所要处理的数据已经与原始的源代码相去甚远，但这只是因为 Zig #emph[语言]经过精心设计，允许这样做。

相比之下，在 Rust 中，其实不能对单个文件作语法分析。Rust 的宏会生成新的源代码，所以在展开所有的宏之前，语法分析不能完成。展开宏需要名字解析，而在 Rust 中，它是整个 crate 范围而不是文件范围的操作。这是这门语言的基本性质：在 `a.rs` 中输入某样东西，可能会改变 `b.rs` 的语法分析结果，而这迫使人们从前端的最开头就作细粒度的依赖跟踪和失效处理。

类似地，trait 系统的性质决定了，与特定方法调用相关的 `impl` 块几乎可能出现在任何地方。对每个 trait 方法调用，不仅会依赖于提供实现的 `impl` 块，#emph[还]会依赖于其他每个文件中都不存在冲突的 `impl`！

同样，正面的想法请参阅#link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[《Three Architectures》]，但一般的技巧是，利用语言的语义，手工地把编译任务切成较粗粒度的块，这些块按（源语言的）定义就是独立的。Grug 会为自己的语言构建增量的 map-reduce 编译器：

- 递归地遍历目录，找出要编译的所有文件。

- 并行地、独立地，对每个文件作语法分析、名字解析和降低。语言特性（和错误）尽可能由语法驱动而不是由类型驱动，并且可以在这个阶段处理。

- 并行地，从每个文件中提取“摘要”，它本质上就是类型和签名的列表，函数体为空。

- 顺序地，对这组摘要运行“签名求值”阶段，它把签名中的类型引用变成真正的类型，并处理文件之间的相互依赖。只要某个文件的摘要改变，就重新运行这个阶段。反过来，改动任何函数的函数体，都不会使已解析的签名失效。

- 并行地，对每个函数体作类型检查，并把它降低为已解析类型和布局的 IR，同时应用函数内部的优化。

- 顺序地，对编译后的函数运行一组 thin-lto 风格的分析，作出内联展开的决定，并计算依赖于调用图的属性，如函数的纯度。

- 并行地，把每个函数生成为机器码，其中对其他函数的引用（重定位）尚未解析。

- 顺序地，把各函数拼接为可执行文件，并得到地址。

- 并行地，把所有重定位解析为现在已知的地址。

只有当语言具有这样的性质时，上述方案才行得通：改动函数 `foo` 的函数体（不触及其签名），不会在不相关的函数 `bar` 中引入类型错误。

#divider

如果盲目地应用查询，另一种会变得不太可用的技巧是就地更新。考虑一种带有包声明和完全限定名的语言，如 Kotlin：

```kotlin
package org.example

fun printMessage() { /*...*/ }
class Message { /*...*/ }
```

这种语言的编译器多半想维护由所有公开声明构成的映射，其中键是完全限定名，值是声明本身。如果以查询的眼光来处理计算这个映射的问题，可能会有按文件的基本查询，它返回该文件的声明的映射，然后有按目录的递归查询。而且多半会对各映射作某种结构共享，使得改动单个文件只更新“脊柱”，而不必真的复制大部分其他条目。

但有更直接的办法，能使这种结构对改动作出反应。只需要两个“查询”：按文件的和全局的。当文件改变时，查看这个文件的映射的#emph[上一个]版本，计算出所添加或删除的声明的 diff，然后把这个 diff 应用于全局映射。

Zig 正计划用类似的做法来使链接增量化：不是把大体上没有改变的机器码块粘合起来，产生新的二进制文件，而是就地给上一个二进制文件打补丁。

#divider

如果你喜欢本文，也许会对我多年来写的其他一些相邻主题的东西感兴趣，大致按重要性排列：

- #link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[Three Architectures for a Responsive IDE]
- #link("https://rust-analyzer.github.io/blog/2023/07/24/durable-incrementality.html")[Durable Incrementality]
- #link("https://matklad.github.io/2023/05/06/zig-language-server-and-cancellation.html")[Zig 语言服务器与取消]
- #link("https://matklad.github.io/2023/05/21/resilient-ll-parsing-tutorial.html")[有韧性的 LL 语法分析教程]
- #link("https://rust-analyzer.github.io/blog/2019/11/13/find-usages.html")[Find Usages]
- #link("https://rust-analyzer.github.io/blog/2023/12/26/the-heart-of-a-language-server.html")[The Heart of a Language Server]
- #link("https://rust-analyzer.github.io/blog/2020/09/28/how-to-make-a-light-bulb.html")[How to Make a 💡?]
- #link("https://matklad.github.io/2023/10/12/lsp-could-have-been-better.html")[LSP 本可以更好]
- #link("https://matklad.github.io/2023/08/01/on-modularity-of-lexical-analysis.html")[词法分析的模块化]
- #link("https://matklad.github.io/2020/11/11/yde.html")[为什么用 IDE？]
