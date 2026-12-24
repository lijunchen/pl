#import "../common.typ": *

= 流与增量处理 <oleg-streams>

#note[原文：#link("https://okmij.org/ftp/Streams.html")[Streams and Incremental Processing]，作者最后更新于 2025 年 1 月 1 日。]

#emph[流处理]就是用算子搭成流水线，对大量数据作变换、组合或归约（甚至归约成单个标量）。它的特点是，数据只按顺序访问一遍，不作随机的、反复的访问，而且处理的方式是统一的。表达能力虽然受限，却换来了好处：有可能只用很小的常数空间，就高效地处理大量数据。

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
- 怎样 zip 两个 fold：fold 变换器（流）库
- #link("https://okmij.org/ftp/continuations/differentiating-parsers.html")[对语法分析器求导]（已收入本文集）
- #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#for-layering")[为输入处理中的分层流辩护]（已收入本文集的《增量的多层输入处理与汇集枚举》）
- #link("https://okmij.org/ftp/Computation/generators.html")[生成器：遍历、迭代与非确定性的 API]（已收入本文集）

== 引言

流式数据处理早在 COBOL 这门最古老的程序设计语言之一中就已出现，随着大数据和 MapReduce 的流行，它又走到了前台。如今盛行的自动化交易就需要极高性能的流处理；软件定义无线电是另一个例子。数据访问既统一又可以预测，因此能够高效地处理海量数据，哪怕数据量远远超过单个处理器的内存。

在流处理中，抽象与性能也难以两全，令人头痛。手写的循环和状态机提供最高的性能和最少的内存开销，但不可重用，也不可扩展。有了可自由组合的流组件库，程序员能迅速组装出显然正确的流应用，却要为抽象付出高昂的开销，主要是反复创建和销毁中间数据结构，比如闭包、捕获的 continuation、对象和汇集——更不用说中间流了。消除这类中间结构，一般称为#emph[流融合]。

一篇关于流处理的综述写道：“在计算机科学中，‘流’这个术语一般归功于 P. J. Landin。他研究 ALGOL 60 与 lambda 演算之间的对应关系，在此过程中发展了若干操作性构造，提出了这个术语。的确，我们注意到，P. J. Landin 最初用流来建模循环变量的历史；但他也指出，本来也可以用流来作 ALGOL 60 中 I/O 的模型。”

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

strymonas 是一个流库，用于在内存中作快速、批量的单线程处理，软件定义无线电或 Java Streams 就是这类处理的典型。它的速度和内存效率不输手写的状态机，接口却是人们熟悉的声明式接口，有限流和无穷流都适用，支持 map、filter、take(while)、drop(while)、zip、flatmap 等组合子以及元组化的#emph[任意]组合。有经验的用户可以使用较低层的有状态流接口，实现累积式 map、压缩和窗口化。

这个库以有保证的代码生成为基础（目前生成 OCaml、C 和 Scala/Java），在任何情况下都保证#emph[完全融合]：如果流水线中的每个操作单独运行时都没有函数调用和内存分配，那么整条流水线运行时也没有。因此，strymonas 本身连常数大小的中间数据结构都不引入，处理的主循环只需要常数的内存和栈空间。

本质上，strymonas 是一门 DSL，它根据流水线和用户动作的声明式描述，生成高性能的单核流处理代码，有点像 Yacc。与（ocaml）yacc 不同的是，strymonas 是嵌入式的 DSL，因此可以直接与现有的 OCaml/Scala 代码和工具集成。任何类型错误或流水线组装错误都会立即报告（甚至在编辑的时候）。

这个库有两个版本，宿主语言分别是 OCaml 和 Scala 3。C 生成后端不需要其他依赖；OCaml 后端依赖 BER MetaOCaml；Scala 后端使用 Scala 3 原生的元编程设施。

POPL 2017 论文介绍过这个库。现在的 strymonas 经过彻底重写，有了很大的扩展和改进。主要区别是：

- 生成的代码不仅有 OCaml，还有 C99。后者不需要 OCaml 运行时，并且可以自动向量化。还有对 Wasm 的支持。
- strymonas 的核心，即流的表示与融合，现在是纯 OCaml，代码生成则交给后端。只有生成 OCaml 代码的后端需要 MetaOCaml，C 后端不需要。用户只要实现特定的签名，就能开发自己的后端。
- 现在在所有情况下都能实现流融合。在以前的版本中，复杂的 zip 流水线不能完全融合。
- 为了保证在所有情况下（包括复杂的 zip 流水线）都完全融合，我们彻底重写了这个库，改用基于 normalization-by-evaluation 的融合方法。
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

strymonas 是基于代码生成的库（嵌入式 DSL），用于在内存中作快速、批量的单线程流处理。流水线用声明式的方式描述，速度和内存效率却不输手写的状态机。它在任何情况下都保证完全的流融合。

到目前为止，strymonas 只用在小例子和微基准测试上。在这项工作中，我们用一个大型的真实应用，即软件定义的 FM 无线电接收，来评估 strymonas，并与同步数据流系统 StreamIt 和最先进的 GNU Radio 作对照，比较基准测试的结果。

strymonas 是声明式的，单线程、单核，不显式支持 SIMD，也没有内建的窗口化或卷积。尽管如此，它的性能却很高，而且可以移植，足以实时接收 FM 无线电。它与 GNU Radio 不相上下（在 Raspberry Pi Zero 上甚至超过 GNU Radio），同时提供完全融合和类型安全的静态保证。

与 Tomoaki Kobayashi 的合作研究。

这篇论文获得了 PEPM 2024 杰出论文奖。

==== 版本

当前版本为 2024 年 1 月。

==== 参考文献

#link("https://okmij.org/ftp/meta-programming/SDR.pdf")[`SDR.pdf`]（367K） \
发表于 Proc. 2024 ACM SIGPLAN International Workshop on Partial Evaluation and Program Manipulation (PEPM), January 2024, pp. 57–69 的论文。#link("http://doi.org/10.1145/3635800.3636962")[doi:10.1145/3635800.3636962]

== 流融合，直至完全

流处理（又一次）成了主流：从 Java、C\#、Scala 到 OCaml 和 Haskell，现代的面向对象语言和函数式语言，几乎都有广泛使用的流库。然而它们的表达能力和性能仍然不足。例如，流行的 Java 8 流虽然经过精心优化，却不支持 `zip` 算子，速度也仍然比手写循环慢一个数量级。

我们借助分阶段，首次做到既能表示最一般的流处理，又能消除开销。这种方法的基础，是一个异常丰富的流交互语义模型。我们支持有限流或无穷流的 zip、嵌套（即 flat-map）、取子区间、过滤、映射的#emph[任意]组合。程序员手工优化流的流水线时，会考虑速率差异，会斟酌用“for”还是“while”循环，我们的模型把这种种特有的考虑都刻画了出来。用这种方法能自动产生仿佛手写的代码。它特意不依赖黑盒优化器，也不指望有足够聪明的编译器，却能提供最高的性能，既有保证，又可移植。

我们的方法依靠一些高层概念，它们可以直接对应到实现。相应地，我们有两个不同的实现：一个用 MetaOCaml 分阶段的 OCaml 流库，以及一个用 LMS 分阶段、面向 JVM 的 Scala 库。这两个库都比以往的工作更丰富，速度又快几十倍，性能大大超过 Java、Scala 和 OCaml 的标准流库，包括精心优化过的 Java 8 流。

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

沿着这四条线索，我们展开流的历史，概述这种抽象怎样逐渐成为主流程序设计语言的设施。我们想借助文献回顾，简要地介绍相关概念，把程序设计语言的特性与技术联系起来。年轻的计算机科学研究者、好奇的软件工程师以及老练的数据库查询优化专家，都会对这番讨论感兴趣。

与 Aggelos Biboudis 和 Jeremy Gibbons 的合作研究。

==== 版本

当前版本为 2021 年 10 月。

==== 参考文献

#link("https://okmij.org/ftp/Computation/streams-hapoc2021.pdf")[`streams-hapoc2021.pdf`]（363K） \
发表于 Proceedings of HAPOC 21: 6th International Conference on the History and Philosophy of Computing（2021 年 10 月 27–29 日，瑞士苏黎世）的扩展摘要

== 更好的流融合

流处理是一种关键的数据处理模式，与数据流程序设计有关。它在穿孔卡片时代占主导地位，到了海量数据、传感器无处不在和分布式计算的时代，又重新流行起来。它的特点是增量地、按顺序地处理，缓冲有界，因此能在有限的空间中处理可能无界的数据。它还有一个特点：很容易画成图，就像圣诞彩灯，需要进一步处理时，再接上一段就是了。

这样的图画起来容易，要以低延迟、低内存来实现却很难。这个报告讲的就是其中关键的优化，即流融合，即把几个简单的处理步骤合并成一个复杂的步骤，减少中间数据量和通信开销。具体地说，我们讨论完全融合：不只是减少中间数据，而是彻底消除。这很难，特别是对于带有“粗管道”（flatmap）和“汇合”（zip）的图。

这个报告介绍 strymonas 的最新进展，这项工作仍在进行。strymonas 是高性能的代码生成库（DSL），它把类似图的规约转换成仿佛手写的代码，并保证完全融合。报告讲解带汇合的图怎样完全融合，介绍其中的主要思想，并以软件 FM 无线电为例加以说明。

==== 参考文献

#link("https://okmij.org/ftp/Computation/oxford-seminar.pdf")[`oxford-seminar.pdf`]（923K） \
在牛津大学计算机科学系张量计算研讨会上所作报告的幻灯片。2022 年 2 月 18 日。

#link("http://www.cs.ox.ac.uk/seminars/2447.html") \
研讨会报告的网页，附有 YouTube 录像的链接

== 函数式流库与融合：下一步是什么？

这次关于（函数式）流处理的现状与挑战的会议于 2018 年 10 月 22–25 日在日本神奈川县的湘南国际村中心举行。

有了函数式的流库，只要把 `map` 或 `filter` 这样的简单变换器，与生产者（数据来自数组、文件或生成函数）和消费者（归约器）组合起来，就能轻松搭建流处理的流水线。用简单的不可变部件搭建复杂的流水线，这种纯函数式（applicative）的做法使编程和推理都变得简单：组装好的流水线就是一个可执行的规约。然而，要实用，库就必须高效：至少，它应当避免创建中间结构——特别是像文件和列表这样大小随流的长度增长的结构。即使是有界大小的中间结构，也会显著地（多达两个数量级地）拖慢处理速度。消除中间结构是流处理的核心问题：即所谓的#emph[流融合]。

自 1950 年代后期以来，流融合一直是人们深入研究的课题。到现在，流处理中唾手可得的果实都已摘完，尽管其中一些是最近才摘到的（POPL 2017）。流融合登上了 CACM 的封面（2017 年 5 月）。Java 8 Streams 和 Haskell 编译器等已经实现了一些较早的研究成果。我们已经到达了一个里程碑。接下来还有哪些挑战？

这是研讨会上许多讨论的主题。有几个主要问题被反复提出：

- 推与拉的对偶性，它们的表达能力和效率
- 错误处理，以及一般地，对流处理的控制
- 数据的稀疏性。

会议的一项具体成果，是确定了一组挑战性的问题，用来推动和评估今后的研究：filterMax、有序合并、多次追加、并行合并。会议报告详细讨论了它们。

研讨会与 Aggelos Biboudis 和 Martin Odersky 共同组织。湘南研讨会系列由日本国立情报学研究所（NII）资助。

==== 参考文献

#link("http://shonan.nii.ac.jp/seminars/136/") \
研讨会的网页

#link("https://okmij.org/ftp/meta-programming/shonan-streams.pdf")[`shonan-streams.pdf`]（280K） \
最终报告

== 线性代数中的流

线性矩阵库 LinAlg 建立在矩阵流之上，可以把整个矩阵或其列、行、对角线等当作线性的（可能可变的）序列来访问。原来，许多线性代数算法只需要按顺序访问矩阵或其中一部分，这比随机访问更简单、更快。LinAlg 中所有的流都是轻量级的：它们不使用堆存储，也不留下垃圾。

对汇集的逐流访问是一种重要的访问方式，甚至可能得到硬件的支持。例如，Pentium III 的浮点扩展（Internet Streaming SIMD Extension）让程序员能把数组指定为流，并提供高效处理这类数据的指令（Internet Streaming SIMD Extensions, Shreekant (Ticky) Thakkar and Tom Huff, Computer, Vol. 32, No. 12, December 1999, pp. 26-34）。流式访问是 DSP 典型的内存访问模型：这就是为什么 DSP 几乎从不配备数据缓存（见“DSP Processors Hit the Mainstream”, Jennifer Eyre and Jeff Bier, Computer, Vol. 31, No. 8, August 1998, pp. 51-59）。论文“Smarter Memory: Improving Bandwidth for Streamed References”（IEEE Computer, July 1998, pp.54-63）中设计的一种内存体系结构实现了较低的总体延迟，因为编译器会告诉 CPU 接下来要进行流操作。LinAlg 把这种流式访问模型提供给应用程序员。

矩阵流可以以任意步长跨越矩阵。这样就能沿对角线、按列、按行等遍历矩阵。流可以由 Matrix 本身构造，也可以由其他矩阵视图（MatrixColumn、MatrixRow、MatrixDiag）构造。在后一种情况下，流只限于矩阵的特定部分。

LinAlg 的许多函数是用流写成的：例如向量范数的计算、把一个向量加到矩阵的对角线或反对角线上、Aitken–Lagrange 插值。奇异值分解 SVD 演示了流的许多应用：例如，用旋转矩阵乘一个矩阵，避免了对矩阵元素的随机访问以及相应的范围检查和偏移计算。流代码也更清晰。可以创建一个跨越另一个流的一部分的流。例如，我们用子流把方阵的上三角高效地反射到下三角，得到对称矩阵。SVD 计算大量使用取子区间，例如用于左 Householder 变换。

LinAlg 的流可以跨越矩阵的任意矩形块，包括整个矩阵、单个矩阵元素、矩阵的一行或一列，或者它们的一部分。把一个矩阵的一块赋给另一个矩阵的一块只需一行代码——由于内联，它和直接用指针操作的循环一样高效。

==== 参考文献

#link("https://okmij.org/ftp/NumMath.html#cpp.linalg")[LinAlg: Basic Linear Algebra and Optimization classlib]（已收入本文集的《数值数学与科学计算》）

== 怎样 zip 两个 fold：fold 变换器（流）库

本文说明怎样把两个 fold “逐元素”地合并成一个 fold。不仅如此，我们还给出一个完整的库，处理用 fold 表示的（可能无穷的）“列表”，也可以说是流，或者说是基于成功—失败 continuation 的生成器。标准 Haskell Prelude 中的 `map` 和 `take` 等函数变换的是列表，而我们变换的是 fold。我们实现一系列由简到繁的变换器，从 `map`、`filter`、`takeWhile` 到 `take`、`drop`、`dropWhile`，最后是 `zip` 和 `zipWith`。标准的列表 API 也提供了。

需要强调，我们从不把流转换成列表，因此#emph[没有]用递归，也没有用递归类型。所有的迭代都由 fold 本身驱动，因此库中的所有操作都保证终止。我们只需要高秩类型，因为在简单类型 lambda 演算中无法完全实现列表。

zip 的实现也解决了“并行循环”的问题。可以把 fold 看作一个累积循环，把嵌套循环实现为嵌套的 fold。怎样用 fold 来表示并行循环，是一个挑战，文章末尾给出了答案。对一般的回溯计算，或者用定界 continuation 来建模“列表”的直接风格回溯计算，这一点尤其有意思。

==== 版本

当前版本为 1.6，2008 年 6 月 16 日。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/zip-folds.lhs")[`zip-folds.lhs`]（已收入本文集的《怎样把 fold 拉链式地合并：一个 fold 变换器库》）（13K） \
完整的文学式 Haskell 代码 \
较早的版本发表在 Haskell 邮件列表上，2005 年 10 月 11 日星期二 17:25:24 -0700 (PDT)。那个版本借助递归类型实现 zip。现在的版本受到单中杰一个问题的启发，不引入额外的数据类型，不用递归，而是依靠已经定义好的函数来解构 fold。1.6 版添加了两个例子，用 fold 出奇简单地表达列表的 intersperse 和斐波那契数列。

#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding: Boehm-Berarducci isomorphism of algebraic data types and polymorphic lambda-terms]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）

#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT: backtracking monad transformer with fair operations and pruning]（已收入本文集的《Haskell 等语言中的单子》） \
它说明了与 foldr/build 列表融合（又称“捷径去森林化”）的密切联系。

#link("https://okmij.org/ftp/Computation/lambda-calc.html#predecessor")[Predecessor and lists are not representable in simply-typed lambda calculus]（已收入本文集的《Lambda 演算与 lambda 演算器》） \
因此，列表需要高秩类型或递归/归纳类型

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#2enum1iter")[Parallel composition of streams: several sources to one sink]（已收入本文集的《增量的多层输入处理与汇集枚举》） \
用单子变换器在多个流上作 fold
