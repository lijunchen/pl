#import "../common.typ": *

= 从代数与语义两方面看 tagless-final 优化 <oleg-tf-course2>

#note[原文：#link("https://okmij.org/ftp/tagless-final/course2/")[Tagless-Final Optimizations, Algebraically and Semantically]，作者最后更新于 2019 年 12 月 28 日。]

课程“From the Tagless-Final Cookbook: Embedding and Optimizing (Hardware) Domain-Specific Languages in the Tagless-Final Style”（意为“tagless-final 食谱选讲：以 tagless-final 风格嵌入并优化（硬件）领域专用语言”）是在第二届国际元程序设计暑期学校 #link("https://www.cl.cam.ac.uk/events/metaprog/2019/") 上讲授的，时间为 2019 年 8 月 11 日至 16 日，地点在德国 Schloss Dagstuhl。

本页收集这门课的材料，形式是带有大量注释的 OCaml 代码。

- 引言
- 主要思想
- 讲课材料
- 结论
- #link("https://okmij.org/ftp/tagless-final/Compiler/course-notes.pdf")[`course-notes.pdf`]（1322K） \
  课程讲义的第 3 节（从第 12 页开始）非常简单地介绍了 tagless-final 风格的优化，不用重写，也不用模式匹配，而是用 normalization-by-evaluation。
- #link("https://okmij.org/ftp/meta-programming/index.html#SQUR")[Sound and Efficient Language-Integrated Query -- Maintaining the ORDER]（已收入本文集的《分阶段、程序生成与元程序设计》） \
  语义优化的一个实际例子：语言集成查询的变换与优化

== 引言

“tagless-final”风格是把（往往有类型的）领域专用语言（DSL）嵌入 Haskell、OCaml、Scala 或 Coq 这样的有类型函数式语言的一种一般方法。DSL 表达式一经写好，就可以解释许多次。求值器、编译器、部分求值器、美化打印器都是解释器。我们随时可以添加更多的解释器，甚至给 DSL 添加更多的表达式形式，同时原封不动地重用先前的解释器。能表示的只有良类型的 DSL 项。所以，宿主语言的类型检查器替我们检查——甚至推断——DSL 的类型。

对以这种风格嵌入的 DSL 如何做变换、化简，以至一般意义上的优化，是最近才发现的。这些优化是可重用的、模块化的、可组合的，而且依其构造就保持类型和作用域。

这一版课程阐述的是看待 DSL 优化的指称／代数视角，贯穿始终的例子是一个简单的硬件描述 DSL。

学完本教程，参加者将能：

- 实现一个简单而实际可用的逻辑电路 DSL（硬件描述语言）
- 编写许多有趣的变换，比如常量传播、转换为正规形以及化简——每一步都小而易于组合。

这里介绍的框架已经用于实际项目，比如组合式的、内容广泛的语言集成查询。它是第一个能优化 ORDER BY 查询的这类系统。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/optimizations.html#circuit-tut")[Modular, composable, typed optimizations in the tagless-final style]（已收入本文集的《tagless-final 风格中模块化的、可组合的、有类型的优化》） \
关于 tagless-final 优化的早先课程（CUFP 2015，2016 年元程序设计暑期学校） \
本课程是它的一个变体，而不是重复。虽然用的是同一个组合电路 DSL，但现在进度更快，展开得也更多。最主要的是，本课程阐述的是语义的而非语法的方法，着眼于指称而非项重写。

== 主要思想

我们先来听听贯穿整门课的叠句。

- 多重解释：写一次，解释许多次
- 可扩展性
- 类型
  - 有类型的实现语言
  - 有类型的对象语言
  - 有类型的优化规则
  - 与逻辑的联系
- 指称
  - 寻求意义
  - 代数
  - 求值而非重写

== 讲课材料

tagless-final 风格已经在 Haskell、OCaml、Scala 中得到成功的应用，在某种程度上甚至用于 Rust 和 Java。所以本教程应当适用于各种现代（函数式）程序设计语言。真正讲课时总得选一种程序设计语言，选中的是 OCaml。只假定听众对 OCaml 略知一二。本教程会介绍所有必要的语言特性，并说明它们在其他语言中可以如何实现。

本教程是互动式的：与听众互动，也与 OCaml 解释器互动，在听众的积极参与下一起解决问题。下面是讲课时展示并交互运行过的完整 OCaml 源代码，已经根据参加者的问题和评论作了修订。代码注释得很详细：注释就是讲义。运行这些代码不需要标准库以外的任何库或包：最基本的 OCaml 安装就够了。

- #link("https://okmij.org/ftp/tagless-final/course2/basic_gates.ml")[`basic_gates.ml`]（11K） \
  基本门
- #link("https://okmij.org/ftp/tagless-final/course2/algebra.ml")[`algebra.ml`]（10K） \
  tagless-final 与代数
- #link("https://okmij.org/ftp/tagless-final/course2/Algebra.hs")[`Algebra.hs`]（9K） \
  `algebra.ml` 的 Haskell 版本，用来对照，并突出把 tagless-final 看作代数的不同侧面
- #link("https://okmij.org/ftp/tagless-final/Algebra.html")[What is algebra, anyway?]（已收入本文集的《代数》）
- #link("https://okmij.org/ftp/tagless-final/course2/nand.ml")[`nand.ml`]（2K） \
  tagless-final 编译
- #link("https://okmij.org/ftp/tagless-final/course2/bneg_adhoc.ml")[`bneg_adhoc.ml`]（4K） \
  以特设的方式把否定往下推
- #link("https://okmij.org/ftp/tagless-final/course2/bconst_prop.ml")[`bconst_prop.ml`]（5K） \
  以系统的方式做布尔常量传播。正确性问题
- #link("https://okmij.org/ftp/tagless-final/course2/cnf.ml")[`cnf.ml`]（7K） \
  一步轻松转换为合取范式：认认真真的 normalization-by-evaluation
- #link("https://okmij.org/ftp/tagless-final/course2/circuit.ml")[`circuit.ml`]（13K） \
  从门到电路；电路优化 \
  我们还以一种半静态类型的方式引入记录类型（用来描述端口，即带标签的导线的集合）。我们讲解从静态类型到动态类型的整个谱系，并指出在代码生成的场合，前一阶段的动态类型相当于后一阶段的静态类型。

== 结论

tagless-final 优化是可能的。它们是模块化的、可组合的、保持类型的。本课程强调了两种视角：

/ 代数视角: 有哪些操作？把它们写下来。其中某个子集是不是已经有人考虑并实现过？手头的 DSL 或优化是不是某个已解决问题的扩展？
/ 指称视角: 我们最终想要什么？想象它！定义它！然后考虑怎样#emph[计算]它。

本教程有许多小测验：在源代码文件中搜索“QUIZ”即可。其他好的练习有：选择性内联（只在不会导致重复的时候才合并电路）；编写 `AND x x -> x` 这类优化；认认真真的布尔化简；转换为析取范式；处理共享。
