#import "../common.typ": *

= 反对基于查询的编译器 <matklad-against-query-based-compilers>

#note[原文：#link("https://matklad.github.io/2026/02/25/against-query-based-compilers.html")[Against Query Based Compilers]，2026 年 2 月 25 日发布。]

#link("https://thunderseethe.dev/posts/compiler-education-deserves-a-revoluation/")[基于查询的编译器如今风靡一时]，所以，正该在这片水域里标出几处险滩。

基于查询的编译器，就是把增量计算的想法直接用到……你猜对了，编译上。编译器不过是简单的文本变换程序，由许多函数组成。编译器在特定源代码上的一次#emph[运行]，可以画成一张函数调用图：

#pic(image("figures/1.svg", alt: ""))

在这个示意图中，方块是输入，如文件文本或编译器的命令行参数；`g` 是中间函数（例如类型检查），用不同的参数调用了两次；而 `f` 和 `h` 是顶层函数（编译可执行文件，或为 LSP 计算补全建议）。

看着这张图，怎样让编译器“增量化”就一目了然了：某个输入改变时，只需重新计算从这个输入到根“查询”的路径上的那些结果：

#pic(image("figures/2.svg", alt: ""))

再多想一步，就能得出“提早截断”优化：

#pic(image("figures/3.svg", alt: ""))

如果函数的输入变了，结果却没变（例如，改动空白不影响函数的类型），就可以提早停止传播改动。

这……基本上就是全部了。这个方案的美妙之处，在于它闪着银弹般的光泽：可以不假思索地应用于任何计算，而且只要用上一点元编程，连编译器的代码都不必大改。

#link("https://simon.peytonjones.org/assets/pdfs/build-systems-jfp.pdf")[《Build Systems à la Carte》] 是这方面必读的经典论文。在构建系统中，查询是不透明的进程，其输入和输出是文件。在基于查询的编译器中，查询就是函数。

#divider

我们之所以想要它，首先是为了增量编译：尤其在 IDE 里，编译器要应对源源不断的微小编辑，而时间预算大约只有 100 毫秒。这里用大 O 来思考很有帮助：对改动作出反应的时间，应当与改动的大小成正比，而不是与代码库的总大小成正比。对 O(N) 的代码库作 O(1) 的改动，就只应引起 O(1) 的更新。

同样用大 O 来思考，也能看出这个方案的主要局限：更新的工作量，不可能小于结果本身的变化量。

举个例子。假设我们的“编译器”把一段短语变成大写：

```
compile("hello world") == "HELLO WORLD"
```

这很容易增量化，因为输入中改几个字母，输出中也只改几个字母：

```
compile("hallo world") == "HALLO WORLD"
```

但假如我们的“编译器”是散列函数或加密函数：

```
compile("hello world") == "a948904f2f0"
compile("hallo world") == "a7336983eca"
```

可以证明，这样的计算不可能有效地增量化。你#emph[可以]把加密实现成一张函数调用图，也#emph[可以]对它套用一般的增量方案，只不过快不起来。

原因在于雪崩性质：对好的加密来说，输入中任何一位的改动，都应当使输出中大约一半的位翻转。所以，单是改写输出（完全不算弄清该改哪些位的工作），就要 O(N) 而不是 O(1)。

#quote(block: true)[
基于查询的编译器能有多大效果，受限于源语言的依赖结构。
]

特别讨厌的是，哪怕只是#emph[潜在的]雪崩，也就是说某种改动#emph[有可能]影响输出的一大部分，虽然通常并不会，增量引擎多半也得花费一些 CPU 时间或内存，来确认并不存在依赖。

#divider

在我的 #display[#link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[《Three Architectures For Responsive IDE》]]中，基于查询的编译是作为第三种、保底的选项来介绍的。我仍然认为这基本上是对的：身为语言设计者，值得听从你内心的 #link("https://grugbrain.dev")[Grug]，把对查询的需要沿着编译流水线尽可能往后推，坚持用更直接的做法。#emph[不]用查询更简单，也更快，还更容易变得更快（剖析基于查询的编译器，是一种特殊的跨栏赛跑）。

Zig 和 Rust 是很好的对比。在 Zig 中，每个文件都可以完全独立地作语法分析，所以编译的第一步就是并行地、互不相干地分析所有文件。由于 Zig 中的每个名字都必须显式声明（没有 `use *`），名字解析也可以逐个文件进行，不需要查询。Zig 甚至更进一步，直接把无类型的 AST 转换为 IR，并在这个过程中产生一大堆错误（例如，“这个 `var` 不必是可变的”）。详见 #display[#link("https://mitchellh.com/zig/astgen")[《Zig AstGen: AST => ZIR》]。]等编译器走到需要跟踪的查询时，它处理的数据已经离原始的源代码很远了；而这之所以可能，全因为 Zig 这门#emph[语言]经过精心设计。

相比之下，在 Rust 中其实没法只对一个文件作语法分析。Rust 的宏会生成新的源代码，所以不展开所有的宏，语法分析就无法完成。展开宏需要名字解析，而在 Rust 中，名字解析的范围是整个 crate，而不是一个文件。在 `a.rs` 中敲几个字，就可能改变 `b.rs` 的语法分析结果，这是这门语言的根本性质；于是，从前端的最开头起，就不得不作细粒度的依赖跟踪和失效处理。

类似地，trait 系统的性质决定了，与某个方法调用相关的 `impl` 块几乎可能出现在任何地方。每个 trait 方法调用不仅依赖于提供实现的 `impl` 块，#emph[还]依赖于其他每个文件中都不存在冲突的 `impl`！

正面的想法同样请参阅#link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[《Three Architectures》]，但一般的技巧是，利用语言的语义，手工把编译任务切成颗粒较粗的块，并使这些块根据（源语言的）定义就彼此独立。Grug 会这样为自己的语言构建增量的 map-reduce 编译器：

- 递归遍历目录，找出要编译的所有文件。

- 并行：对每个文件独立地作语法分析、名字解析和降低。语言特性（和错误）尽可能由语法驱动而不是由类型驱动，这样就能在这个阶段处理。

- 并行：从每个文件中提取“摘要”，它本质上就是一份类型和签名的列表，函数体留空。

- 顺序：对这组摘要运行“签名求值”阶段，把签名中的类型引用变成真正的类型，并处理文件之间的相互依赖。只要某个文件的摘要变了，就重新运行这个阶段。反过来，改动任何函数的函数体，都不会使已解析的签名失效。

- 并行：对每个函数体作类型检查，把它降低为已解析类型和布局的 IR，同时应用函数内部的优化。

- 顺序：对编译好的函数运行一组 thin-lto 风格的分析，决定哪些要内联展开，并计算依赖于调用图的属性，如函数的纯度。

- 并行：为每个函数生成机器码，其中对其他函数的引用（重定位）尚未解析。

- 顺序：把各函数拼接成可执行文件，这样每个函数就有了地址。

- 并行：把所有重定位解析为现在已知的地址。

上述方案要行得通，语言必须具有这样的性质：改动函数 `foo` 的函数体（不动它的签名），不会在不相关的函数 `bar` 中引入类型错误。

#divider

如果盲目套用查询，还会错失另一种技巧：就地更新。考虑一种带有包声明和完全限定名的语言，如 Kotlin：

```kotlin
package org.example

fun printMessage() { /*...*/ }
class Message { /*...*/ }
```

这种语言的编译器多半想维护一张包含所有公开声明的映射表，键是完全限定名，值是声明本身。如果用查询的眼光来看这张表的计算，你可能会设一个按文件的基本查询，返回该文件的声明映射，再设一个按目录的递归查询。而且多半会让各映射之间作某种结构共享，使得改动单个文件只更新“脊柱”，不必真的复制其他大部分条目。

但要让这种结构随改动而更新，还有更直接的办法。只需要两个“查询”：按文件的和全局的。某个文件改变时，看一看这个文件的映射的#emph[上一个]版本，算出添加和删除了哪些声明，再把这个 diff 应用到全局映射上。

Zig 正计划用类似的做法来使链接增量化：不是把大体上没变的机器码块重新粘成一个新的二进制文件，而是就地给上一个二进制文件打补丁。

#divider

如果你喜欢本文，也许会对我这些年写的其他相关文章感兴趣，大致按重要性排列：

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
