#import "../common.typ": *

= 流与增量处理 <oleg-streams>

#note[原文：#link("https://okmij.org/ftp/Streams.html")[Streams and Incremental Processing]，作者最后更新于 2025 年 1 月 1 日。]

#emph[流处理]定义一条由算子构成的流水线，这些算子对大量数据进行变换、组合或归约（甚至归约到单个标量）。它的特点是，数据严格线性地访问，而不是随机地、反复地访问——并且得到统一的处理。表达能力有限的好处是，有机会以常数的、很小的空间高效地处理大量数据。

- 引言
- 最高性能的流处理
- #link("https://okmij.org/ftp/Haskell/Iteratee/")[Iteratee]（已收入本文集的《增量的多层输入处理与汇集枚举》）：增量的多层输入处理与汇集枚举
- #link("https://okmij.org/ftp/continuations/PPYield/")[简单生成器]（已收入本文集的《简单生成器：惰性求值的替代方案》）：在增量的流处理中替代惰性求值
- 万物皆流：展开流的历史
- 流融合，直至完全
- 更好的流融合
- 软件定义无线电的完全流融合
- #link("https://okmij.org/ftp/ML/myawk/index.html")[OCaml 中类似 shell 的管道：更安全、更快、更丰富]（已收入本文集的《在 OCaml 中写类似 shell、AWK、Perl 的脚本》）
- #link("https://okmij.org/ftp/Algorithms/grasping-all-apples-at-once.html#epilogue")[“拧上一段段花园水管”式程序开发的一个例子]（已收入本文集的《一把抓起“所有苹果”》）
- #link("https://okmij.org/ftp/Algorithms/nested-aggregation.html")[嵌套的分组与聚合]（已收入本文集）：另一个例子，这回的问题复杂了一倍
- #link("https://okmij.org/ftp/ML/powser.html")[严格乐器上的流之乐]（已收入本文集）
- 函数式流库与融合：下一步是什么？
- 线性代数中的流
- 如何 zip 两个 fold：fold 变换器（流）库
- #link("https://okmij.org/ftp/continuations/differentiating-parsers.html")[对语法分析器求导]（已收入本文集）
- #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#for-layering")[为输入处理中的分层流辩护]（已收入本文集的《增量的多层输入处理与汇集枚举》）
- #link("https://okmij.org/ftp/Computation/generators.html")[生成器：遍历、迭代与非确定性的 API]（已收入本文集）

== 引言

流式数据处理在最早的程序设计语言之一（COBOL）中就已出现，随着大数据和 MapReduce 的流行，它又走到了前台。如今普遍的自动化交易是极高性能流处理的一个例子；软件定义无线电是另一个例子。数据访问的统一性和可预测性有助于高效地处理海量数据，其数量远远超过单个处理器的内存所能容纳。

流处理也表现出抽象与性能之间令人痛苦的权衡。手写的循环和状态机提供最高的性能和最少的内存开销，但不可重用，也不可扩展。可自由组合的流组件库让程序员能迅速组装出显然正确的流应用，却要承受抽象的高昂开销，这主要是由于反复创建和销毁中间数据结构，比如闭包、捕获的 continuation、对象和汇集——更不用说中间流了。消除这类中间结构，一般称为#emph[流融合]。

一篇关于流处理的综述写道：“在计算机科学中，‘流’这个术语被归于 P. J. Landin：他在发展若干操作性构造时提出了这个术语，而这些构造是他研究 ALGOL 60 与 lambda 演算之间对应关系的工作的一部分。确实，我们注意到 P. J. Landin 最初用流来建模循环变量的历史，但他也指出，流本可以用作 ALGOL 60 中 I/O 的模型。”

==== 参考文献

Melvin E. Conway: Design of a Separable Transition-diagram Compiler \
Commun. ACM, July 1963, 396--408 #link("http://doi.org/10.1145/366663.366704")[doi:10.1145/366663.366704] \
这篇论文第一次引入了流、协程和流融合——背景是用汇编语言构建一个一趟的 COBOL 编译器

R. Stephens: A Survey Of Stream Processing \
Acta Informatica, July 1997, Volume 34, Issue 7, pp 491–541

后文“万物皆流：展开流的历史”一节

后文“更好的流融合”一节

Stream Seminar \
#link("http://www.win.tue.nl/~hzantema/strsem.html")

后文“流融合，直至完全”一节 \
论文的相关工作一节

== 最高性能的流处理

strymonas 是一个用于快速、批量、单线程内存中处理的流库——软件定义无线电或 Java Streams 就是这类处理的典型。它达到了手写状态机的速度和内存效率，却为有限流和无穷流提供了人们熟悉的声明式接口，支持 map、filter、take(while)、drop(while)、zip、flatmap 组合子以及元组化的#emph[任意]组合。有经验的用户可以使用较低层的有状态流接口，实现累积式 map、压缩和窗口化。

这个库基于有保证的代码生成（目前生成 OCaml、C 和 Scala/Java），并在所有情况下保证#emph[完全融合]：如果流水线中的每个操作单独运行时都没有任何函数调用和内存分配，那么整个流水线运行时也没有调用和分配。因此，strymonas 本身甚至不引入常数大小的中间数据结构。于是主处理循环可以在常数的内存和栈空间中运行。

本质上，strymonas 是一个 DSL，它从对流水线和用户动作的声明式描述生成高性能的单核流处理代码——有点像 Yacc。与（ocaml）yacc 不同，strymonas 是一个嵌入式 DSL。因此，它可以原样与现有的 OCaml/Scala 代码和工具集成。任何类型错误或流水线组装错误都会立即报告（甚至在编辑时）。

这个库有两个版本，宿主语言分别是 OCaml 和 Scala 3。C 生成后端不需要其他依赖；OCaml 后端依赖 BER MetaOCaml；Scala 后端使用 Scala 3 原生的元编程设施。

现在的 strymonas 是 POPL 2017 论文中描述的那个库的完全重写、大大扩展和改进的版本。主要区别是：

- 生成的代码不仅有 OCaml，还有 C99。后者不需要 OCaml 运行时，并且可以自动向量化。还有对 Wasm 的支持。
- strymonas 的核心——流的表示与融合——现在是纯 OCaml，代码生成交给后端。只有 OCaml 代码生成后端需要 MetaOCaml——C 后端不需要。用户可以通过实现一个特定的签名来开发自己的后端。
- 现在在所有情况下都能实现流融合。在以前的版本中，复杂的 zip 流水线不能完全融合。
- 为了保证在所有情况下（包括复杂的 zip 流水线）都完全融合，库被完全重写，改用一种基于 normalization-by-evaluation 的融合方法。
- 库的结构是：底层是有状态流的核心接口，人们熟悉的声明式组合子在它之上实现。可以直接用核心接口来编写不仅依赖当前流元素、还依赖过去流元素的流处理——比如信号处理中的滤波、窗口化、压缩。两种接口可以在同一条流水线中自由混用。
- 低层接口不仅支持基本类型（整数、字符串、32 位和 64 位浮点数、复数）上的流，还支持元组、记录甚至抽象数据类型上的流。后者的例子是窗口化。

与 Aggelos Biboudis、Tomoaki Kobayashi 和 Nick Palladinos 的合作研究。

==== 版本

当前版本为 2023 年 9 月。

==== 参考文献

#link("https://okmij.org/ftp/meta-programming/strymonasv2-intro.pdf")[`strymonasv2-intro.pdf`]（428K） \
strymonas v2 介绍：在 ACM SIGPLAN OCaml 2022 Workshop（斯洛文尼亚卢布尔雅那，2022 年 9 月 16 日）上报告的论文 #link("http://doi.org/10.48550/arXiv.2211.13461")[doi:10.48550/arXiv.2211.13461]

#link("http://strymonas.github.io/") \
面向用户的官方仓库（不是开发仓库）

#link("https://github.com/strymonas/strymonas-ocaml/tree/main/examples/TryFirst") \
逐步讲解库的主要功能

#link("https://github.com/strymonas/strymonas-ocaml/tree/main/examples") \
更多现实的例子：滑动窗口、游程编码

#link("https://github.com/strymonas/strymonas-ocaml/tree/main/benchmarks") \
大量基准测试，把 strymonas 与手写代码以及其他（OCaml）库作比较

后文“软件定义无线电的完全流融合”一节

后文“流融合，直至完全”一节 \
库的较早版本

== 软件定义无线电的完全流融合

strymonas 是一个基于代码生成的库（嵌入式 DSL），用于快速、批量、单线程的内存中流处理——它对流水线作声明式描述，却达到了手写状态机的速度和内存效率。它在所有情况下都保证完全的流融合。

到目前为止，strymonas 只用在小例子和微基准测试上。在这项工作中，我们在一个大型的、真实的软件定义无线电应用——FM 无线电接收——上评估 strymonas，把它与同步数据流系统 StreamIt 以及最先进的 GNU Radio 进行对照和基准比较。

strymonas 尽管是声明式的、单线程单核的，没有对 SIMD 的显式支持，也没有内建的窗口化或卷积，结果却提供了可移植的高性能，足以实时接收 FM 无线电。它与 GNU Radio 不相上下（在 Raspberry Pi Zero 上甚至超过 GNU Radio），同时提供完全融合和类型安全的静态保证。

与 Tomoaki Kobayashi 的合作研究。

这篇论文获得了 PEPM 2024 杰出论文奖。

==== 版本

当前版本为 2024 年 1 月。

==== 参考文献

#link("https://okmij.org/ftp/meta-programming/SDR.pdf")[`SDR.pdf`]（367K） \
发表于 Proc. 2024 ACM SIGPLAN International Workshop on Partial Evaluation and Program Manipulation (PEPM), January 2024, pp. 57–69 的论文。#link("http://doi.org/10.1145/3635800.3636962")[doi:10.1145/3635800.3636962]

== 流融合，直至完全

流处理（又一次）成为主流：广泛使用的流库现在几乎在所有现代面向对象语言和函数式语言中都有，从 Java 到 C\#，到 Scala，到 OCaml，再到 Haskell。然而表达能力和性能仍然不足。例如，流行的、优化得很好的 Java 8 流不支持 `zip` 算子，而且仍然比手写循环慢一个数量级。

我们借助分阶段，给出了第一种既能表示流处理的全部一般性、又能消除开销的方法。它基于一个异常丰富的流交互语义模型。我们支持有限流或无穷流的 zip、嵌套（即 flat-map）、取子区间、过滤、映射的#emph[任意]组合。我们的模型刻画了程序员在优化流流水线时所用的种种特有考虑，比如速率差异以及选择“for”还是“while”循环。我们的方法能自动地产生仿佛手写的代码。它明确地避免依赖黑盒优化器和足够聪明的编译器，提供最高的、有保证的、可移植的性能。

我们的方法依赖于一些高层概念，它们随后可以直接映射为实现。相应地，我们有两个不同的实现：一个用 MetaOCaml 分阶段的 OCaml 流库，以及一个用 LMS 分阶段、面向 JVM 的 Scala 库。在两种情况下，我们得到的库都比以往的工作更丰富，同时快几十倍。我们在性能上大大超过了 Java、Scala 和 OCaml 中的标准流库，包括优化得很好的 Java 8 流。

与 Aggelos Biboudis、Nick Palladinos 和 Yannis Smaragdakis 的合作研究。

==== 版本

当前版本为 2017 年 1 月。

==== 参考文献

前面“最高性能的流处理”一节 \
库的新版本

#link("https://okmij.org/ftp/meta-programming/strymonas.pdf")[`strymonas.pdf`]（614K） \
#link("https://arxiv.org/abs/1612.06668") \
完整的论文，其较短的版本（不带附录）发表于 Proceedings of POPL 2017 #link("http://doi.org/10.1145/3009837")[doi:10.1145/3009837]

#link("http://strymonas.github.io/") \
strymonas 库的 MetaOCaml 版和 Scala/Java 版的完整代码，以及所有基准测试的完整代码。代码获得了 POPL 2017 制品评审委员会颁发的 #emph[Artifact Evaluated] 徽章。

后文“更好的流融合”一节 \
这个报告在结尾解释了完全融合的本质：连常数大小的中间数据结构也消除掉

== 万物皆流：展开流的历史

赫拉克利特说过，万物皆流，无物常驻；“人不能两次踏进同一条河流”。那么在计算机科学中，#emph[流]是什么，这个概念又是从哪里来的？我们把流抽象分为四类：

- 作为在有限内存中处理大量数据的手段；
- 作为事件处理和关联；
- 用来刻画 I/O 的语义；以及
- 作为迭代抽象。

沿着这四条轴线，我们展开流的历史，概述这种抽象如何开始成为主流程序设计语言的设施。我们的目标是通过文献回顾简要地介绍相关概念，在程序设计语言特性与技术之间建立联系。年轻的计算机科学研究者、好奇的软件工程师以及老练的数据库查询优化专家，都会对这番讨论感兴趣。

与 Aggelos Biboudis 和 Jeremy Gibbons 的合作研究。

==== 版本

当前版本为 2021 年 10 月。

==== 参考文献

#link("https://okmij.org/ftp/Computation/streams-hapoc2021.pdf")[`streams-hapoc2021.pdf`]（363K） \
发表于 Proceedings of HAPOC 21: 6th International Conference on the History and Philosophy of Computing（2021 年 10 月 27–29 日，瑞士苏黎世）的扩展摘要

== 更好的流融合

流处理是关键的数据处理模式之一，与数据流程序设计有关。它在穿孔卡片时代占主导地位，在海量数据、无处不在的传感器和分布式计算的时代又变得普遍起来。它的特点是增量的、顺序的、带有界缓冲的处理，这使人能在有限的空间中处理可能无界的数据量。另一个特点是很容易把它描述成一张圣诞彩灯图：如果需要进一步处理，再插上一段就是了。

尽管这样的图很容易画，却很难以低延迟、低内存的方式实现。这个报告讲的是关键的优化：流融合，即把几个简单的处理步骤合并成一个复杂的步骤，减少中间数据量和通信开销。具体地说，我们将讨论完全融合：不只是减少，而是完全消除。这很难，特别是对于带有“粗管道”（flatmap）和“汇合”（zip）的图。

这个报告介绍关于 strymonas 的、正在进行的工作。strymonas 是一个高性能的代码生成库（DSL），它把类似图的规约转换为仿佛手写的代码——并保证完全融合。我们描述带汇合的图的完全融合背后的主要思想，并以软件 FM 无线电为例加以说明。

==== 参考文献

#link("https://okmij.org/ftp/Computation/oxford-seminar.pdf")[`oxford-seminar.pdf`]（923K） \
在牛津大学计算机科学系张量计算研讨会上所作报告的幻灯片。2022 年 2 月 18 日。

#link("http://www.cs.ox.ac.uk/seminars/2447.html") \
研讨会报告的网页，附有 YouTube 录像的链接

== 函数式流库与融合：下一步是什么？

这次关于（函数式）流处理的现状与挑战的会议于 2018 年 10 月 22–25 日在日本神奈川县的湘南国际村中心举行。

函数式流库让我们能够把 `map` 或 `filter` 这样的简单变换器与生产者（数据来自数组、文件或生成函数）和消费者（归约器）组合起来，轻松构建流处理流水线。用简单的不可变部件构建复杂流水线，这种纯函数式（applicative）的做法简化了编程和推理：组装好的流水线就是一个可执行的规约。然而，要实用，库就必须高效：至少，它应当避免创建中间结构——特别是像文件和表这样大小随流的长度增长的结构。即使是有界大小的中间结构，也会显著地（多达两个数量级地）拖慢处理速度。消除中间结构是流处理的核心问题：即所谓的#emph[流融合]。

自 1950 年代后期以来，流融合一直是深入研究的课题。到现在，流处理中唾手可得的果实都已摘完——尽管其中一些是最近才摘到的（POPL 2017）。流融合登上了 CACM 的封面（2017 年 5 月）。Java 8 Streams 和 Haskell 编译器等已经实现了一些较早的研究成果。我们已经到达了一个里程碑。进一步的挑战是什么？

这是研讨会上许多讨论的主题。有几个主要问题被反复提出：

- 推与拉的对偶性，它们的表达能力和效率
- 错误处理，以及一般地，对流处理的控制
- 数据的稀疏性。

作为一项具体成果，会议确定了一组问题——挑战——以帮助推动和评估进一步的研究：filterMax、有序合并、多次追加、并行合并。会议报告详细讨论了它们。

研讨会与 Aggelos Biboudis 和 Martin Odersky 共同组织。湘南研讨会系列由日本国立情报学研究所（NII）资助。

==== 参考文献

#link("http://shonan.nii.ac.jp/seminars/136/") \
研讨会的网页

#link("https://okmij.org/ftp/meta-programming/shonan-streams.pdf")[`shonan-streams.pdf`]（280K） \
最终报告

== 线性代数中的流

线性矩阵库 LinAlg 建立在矩阵流之上，以便把整个矩阵或其列、行、对角线等作为线性的、可能可变的序列来访问。结果表明，许多线性代数算法只需要对矩阵或其部分作顺序访问，这比随机访问更简单、更快。LinAlg 中所有的流都是轻量级的：它们不使用堆存储，也不留下垃圾。

对汇集的逐流访问是一种重要的访问方式，甚至可能得到硬件的支持。例如，Pentium III 的浮点扩展（Internet Streaming SIMD Extension）让程序员能把数组指定为流，并提供高效处理这类数据的指令（Internet Streaming SIMD Extensions, Shreekant (Ticky) Thakkar and Tom Huff, Computer, Vol. 32, No. 12, December 1999, pp. 26-34）。流式访问是 DSP 典型的内存访问模型：这就是为什么 DSP 几乎从不配备数据缓存（见“DSP Processors Hit the Mainstream”, Jennifer Eyre and Jeff Bier, Computer, Vol. 31, No. 8, August 1998, pp. 51-59）。论文“Smarter Memory: Improving Bandwidth for Streamed References”（IEEE Computer, July 1998, pp.54-63）中设计的一种内存体系结构实现了较低的总体延迟，因为编译器会告诉 CPU 接下来要进行流操作。LinAlg 把这种流式访问模型提供给应用程序员。

矩阵流可以以任意步长跨越矩阵。这让我们能沿对角线、按列、按行等遍历矩阵。流可以由 Matrix 本身构造，也可以由其他矩阵视图（MatrixColumn、MatrixRow、MatrixDiag）构造。在后一种情况下，流只限于矩阵的特定部分。

LinAlg 的许多函数是用流写成的：例如向量范数的计算、把一个向量加到矩阵的对角线或反对角线上、Aitken–Lagrange 插值。奇异值分解 SVD 演示了流的许多应用：例如，用旋转矩阵乘一个矩阵，避免了对矩阵元素的随机访问以及相应的范围检查和偏移计算。流代码也更清晰。可以创建一个跨越另一个流的一部分的流。例如，我们用子流把方阵的上三角高效地反射到下三角，得到对称矩阵。SVD 计算大量使用取子区间，例如用于左 Householder 变换。

LinAlg 的流可以跨越矩阵的任意矩形块，包括整个矩阵、单个矩阵元素、矩阵的一行或一列，或者它们的一部分。把一个矩阵的一块赋给另一个矩阵的一块只需一行代码——由于内联，它和直接用指针操作的循环一样高效。

==== 参考文献

#link("https://okmij.org/ftp/NumMath.html#cpp.linalg")[LinAlg: Basic Linear Algebra and Optimization classlib]（已收入本文集的《数值数学与科学计算》）

== 如何 zip 两个 fold：fold 变换器（流）库

我们展示如何把两个 fold “逐元素”地合并成结果 fold。而且，我们给出一个可能无穷的、用 fold 表示的“表”的库——或者说流，或者说基于成功—失败 continuation 的生成器。标准 Haskell Prelude 中的 `map` 和 `take` 等函数变换的是表，而我们变换的是 fold。我们实现一系列逐渐复杂的变换器——从 `map`、`filter`、`takeWhile` 到 `take`、`drop`、`dropWhile`，最后是 `zip` 和 `zipWith`。标准的表 API 也提供了。

需要强调的是，我们从不把流转换为表，因此我们#emph[不]使用递归或递归类型。所有的迭代处理都由 fold 本身驱动。因此，库中的所有操作都保证终止。我们只需要高秩类型，因为表无法在简单类型 lambda 演算中完全实现。

zip 的实现也解决了“并行循环”的问题。可以把 fold 看作一个累积循环，把嵌套循环实现为嵌套的 fold。把并行循环表示为 fold 是一个挑战，文章末尾给出了答案。在一般的回溯计算，或者用定界 continuation 建模“表”的直接风格回溯计算中，这一点尤其有意思。

==== 版本

当前版本为 1.6，2008 年 6 月 16 日。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/zip-folds.lhs")[`zip-folds.lhs`]（13K） \
完整的文学式 Haskell 代码 \
较早的版本发表在 Haskell 邮件列表上，2005 年 10 月 11 日星期二 17:25:24 -0700 (PDT)。那个版本借助递归类型实现 zip。现在的版本受到 Chung-chieh Shan 一个问题的启发，不引入额外的数据类型，不用递归，而是依靠已经定义好的函数来解构 fold。1.6 版添加了两个例子，用 fold 出奇简单地表达表的 intersperse 和斐波那契数列。

#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding: Boehm-Berarducci isomorphism of algebraic data types and polymorphic lambda-terms]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）

#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT: backtracking monad transformer with fair operations and pruning]（已收入本文集的《Haskell 等语言中的单子》） \
它说明了与 foldr/build 表融合（又称“捷径去森林化”）的密切联系。

#link("https://okmij.org/ftp/Computation/lambda-calc.html#predecessor")[Predecessor and lists are not representable in simply-typed lambda calculus]（已收入本文集的《Lambda 演算与 lambda 演算器》） \
因此，表需要高秩类型或递归/归纳类型

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#2enum1iter")[Parallel composition of streams: several sources to one sink]（已收入本文集的《增量的多层输入处理与汇集枚举》） \
用单子变换器在多个流上作 fold
