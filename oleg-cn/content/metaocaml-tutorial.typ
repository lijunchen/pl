#import "../common.typ": *

= 兼顾抽象与高性能：MetaOCaml 的做法 <oleg-metaocaml-tutorial>

#note[原文：#link("https://okmij.org/ftp/meta-programming/tutorial/")[Reconciling Abstraction with High Performance: A MetaOCaml approach]，作者最后更新于 2023 年 1 月 1 日。]

生成式程序设计的一种常见应用，是构建针对手头问题高度调优的高性能计算内核。典型的线性代数内核要针对数值领域（有理数、float、double 等）、循环展开因子、数组布局以及先验知识（例如已知矩阵正定）来特化。手工特化，把同一个算法写出无数个变体，既繁琐又容易出错。

ATLAS 和 SPIRAL 等广泛使用的生成器能可靠地产生高度调优的特化代码，却难以扩展。ATLAS 用 printf 生成代码，连括号配对都是个难题。据 ATLAS 的作者说，调试简直是一场噩梦。

有了 MetaOCaml 这样有类型的分阶段语言，我们就能写出一般的、显然正确的算法，再以模块化的方式一层层加上特化。MetaOCaml 保证生成的代码总能编译，又让我们能很快地测试它，于是写生成器不再那么令人生畏，也更有成效。

读者可以在这份动手实践的教程中亲眼看到这一点。教程不要求读者事先了解 MetaOCaml，只要对函数式程序设计有基本的了解。我们最终会实现一个简单的线性代数领域专用语言（DSL），针对矩阵和向量的稀疏性、内存布局及其代数性质，加上一层层优化。我们要生成最优的 BLAS 内核。我们会尝到“抽象而无愧”（Abstraction without guilt）的滋味。

与 _now_ 出版社 Foundations and Trends (TM) 丛书中的其他专著一样，《Reconciling Abstraction with High Performance: A MetaOCaml approach》以三种形式出版：期刊、电子书和纸质书。 \
#link("http://doi.org/10.1561/2500000038")[doi:10.1561/2500000038]

这份用 MetaOCaml 系统地生成最优数值内核的教程，最早于 2013 年 9 月 23 日在美国波士顿的函数式程序设计商业用户会议（CUFP 13）的教程专场上讲授，后来又在 IFL 2017（英国布里斯托尔）上重讲了一次。

本页介绍这本书的结构，给出附带代码的出处，还指出后续的进展（特别是生成低级代码）。

- 1\. 引言
  - 为什么要元程序设计？
  - 为什么要这份教程？
  - 为什么用 MetaOCaml？
  - 概述
  - #link("https://okmij.org/ftp/ML/MetaOCaml.html#install")[获取 MetaOCaml]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）
- 2\. 第一步
  - 现在还是以后
  - 幂函数
  - 离线代码生成
  - 运行时特化及其基准测试
  - 小结
  - 题外话：一点历史
- 3\. 滤波
  - 针对已知的滤波器阶数特化
  - 针对已知的系数特化
  - 更聪明的特化
  - 进一步的挑战
  - 小结
- 4\. 线性代数 DSL：复向量运算与数据布局
  - 数据布局问题
  - 把算术抽象出来
  - 把向量抽象出来
  - 向量运算 DSL
  - 编译向量 DSL
  - 小结与进一步的挑战
- 5\. 线性代数 DSL：矩阵—向量运算与模块化的优化
  - 湘南挑战题 1
  - BLAS 2 DSL
  - 实现并生成矩阵—向量乘法
  - 针对已知的维数特化
  - 针对已知的矩阵特化：部分已知的值
  - 代数化简
  - 有选择的展开
  - 大型数据的跨阶段持久性
  - 小结
- 6\. 从解释器到编译器：图像处理 DSL
  - 图像处理 DSL
  - 解释 DSL
  - 编译 DSL
- 7\. 进一步的挑战
  - 数字滤波器
  - 线性代数 DSL
  - 其他挑战
- 结论
- 致谢
- 参考文献
- 附带代码

后续进展

- #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html")[生成低级（C）代码]（已收入本文集的《从较高级的语言生成低级代码》）
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#genlet")[let 插入]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）
- #link("https://okmij.org/ftp/meta-programming/tutorial/daxpy.html")[带有一些正确性保证的、实际的、模块化的、可组合的代数优化：DAXPY]（已收入本文集的《几经周折优化 AXPY》） \
  一个进阶的例子：生成高性能的 BLAS 代码

== 概述

本教程的目的是教读者如何用 MetaOCaml 写有类型的代码生成器，如何使它们模块化，如何引入局部的领域专用优化。教程围绕一系列由浅入深的问题展开；除了入门的那个，其余都是实际问题略加简化的版本：

+ 分阶段与 MetaOCaml 的第一步
+ 数字滤波器
+ 复向量乘法：变换数据表示（数组的结构与结构的数组）
+ 系统地优化简单的线性代数：构建广泛特化的一般 BLAS
+ 从解释器到编译器：图像处理 DSL
+ 进一步的挑战（习题）

其实，问题 3、4 和 6 是 HPC 研究者向程序生成学界提出的挑战（湘南挑战题）。共同的主题是构建针对手头问题高度调优的高性能计算内核。所以大多数问题都围绕着简单的线性代数——这是 HPC 中典型的、执行得最频繁的部分。

本教程强调高性能应用，强调模块化的优化和生成器，这使它有别于 Taha 那些非常易懂、平易近人的入门介绍。Taha 介绍的是“经典的”部分求值和分阶段，着眼于把一般是高阶的语言的解释器变成编译器。第 6 章我们也会见识这个经典领域，不过少谈 lambda 演算，多谈图像处理。此外，本教程还提到了 MetaOCaml 新近加入的#link("https://okmij.org/ftp/meta-programming/tutorial/genc.html")[外包]（已收入本文集的《从较高级的语言生成低级代码》）和#link("https://okmij.org/ftp/ML/MetaOCaml.html#genlet")[let 插入]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）等功能，链接的文档有详细介绍。

教程的源代码见后文“附带代码”一节。

== 为什么用 MetaOCaml？

我们要用的是 #link("https://okmij.org/ftp/ML/MetaOCaml.html")[BER MetaOCaml]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》），它是对 Walid Taha、Cristiano Calcagno 和合作者最初的 MetaOCaml 的完全重新实现；最初的 MetaOCaml 如今已经找不到了。

BER MetaOCaml 是 OCaml 的一个保守扩展，用来“编写能生成程序的程序”。BER MetaOCaml 给 OCaml 加入了#emph[代码值]的类型（代码值表示“程序代码”，也就是将来阶段的计算），以及构造代码值的两个基本构造：引用与拼接。生成的代码可以打印出来，可以存进文件，也可以编译好再链接回正在运行的程序，从而实现运行时的代码优化。不带分阶段标注的 MetaOCaml 代码，或者擦掉了这些标注的 MetaOCaml 代码，就是普通的 OCaml。

MetaOCaml 已经成功地用于实现最优的流融合，特化数值算法和动态规划算法，构建 FFT 内核、图像处理和数据库查询 DSL 的编译器、OCaml 服务器页面，成批生成特化的基础线性代数和高斯消去例程，以及做高性能的模板计算。

用 MetaOCaml 这样有类型的分阶段语言写代码生成器，有好几方面的好处。首先，生成的代码是良构的，括号都配得上对。用 printf 写 C（如 ATLAS 那样），或者用 Matlab 写 `C++` 的时候，这样的保证是求之不得的。MetaOCaml 确保生成的代码是良类型的，编译时不会出错。再也不必费心去琢磨生成的代码里的编译错误了（这样的代码通常又长又晦涩，变量名也帮不上忙）。关键在于，代码生成的错误是就生成器、而不是就生成出来的代码报告的。本教程有许多机会让读者看到，好的错误报告有多重要。

MetaOCaml 的生成器是卫生的，产生作用域正确的代码，没有未绑定的变量。否则，违反卫生性的问题在实践中很难察觉，还可能导致变量被意外绑定这种阴险的错误。生成的代码里的未绑定变量虽然（在编译时）很显眼，但据报告（Ofenbeck、Rompf、Püschel，Scala2016），在实践中要查明是什么造成了它们，绝非易事。那篇文章的作者专门写了一个新的编译器测试框架，来检测重构生成器时引入的未绑定变量之类的问题。MetaOCaml 的设计则是从一开始就杜绝生成有问题的代码。

最重要的是，MetaOCaml 是有类型的。类型，尤其是分阶段的类型，确实有助于写代码。整个教程中，我们都会一边写代码，一边同类型检查器实时交互——把类型错误当作宝贵的提示，而不是惩罚。我们会多次看到，一旦定好了类型签名，生成器几乎就自己写出来了。类型检查器会告诉我们，分阶段标注该放在哪里。

MetaOCaml 是#emph[纯生成式的]：生成的代码被当作黑盒，不能查看其内部。可以把代码拼起来，却不能把它拆开。纯生成性大大简化了类型系统，加强了静态保证。纯生成性似乎还会排除代码优化的可能。所幸并非如此，我们很快就会看到。

MetaOCaml 的分阶段标注就像是元程序设计的“汇编”指令。我们需要更高层的抽象。MetaOCaml 的最后一个好处——相对于 camlp4 或 ppx 这样的预处理器而言——是它就是 OCaml 本身的一部分，因而能充分利用 OCaml 从高阶函数到模块的种种抽象和组合设施。构建优化库、组合生成器，正是本教程的重点。

== 结论

一方面是清晰、可维护、易于开发，另一方面是性能，两者之间的取舍是实实在在的。整个教程中，我们一再遇到这种取舍，也看到了它是如何化解的。选得好的抽象（以 tagless-final 风格嵌入的 DSL 就是一种）让领域专家能轻松地写代码，轻松地看出代码是正确的，轻松地表达领域知识和领域专用的优化。代码生成把抽象的开销从结果代码中去掉（把开销转移到生成器里，在那里它是可以忍受的）。

新近的《Stream Fusion, to Completeness》在“工业级”的流处理上印证了这一教训。论文中设计的 strymonas 库让我们能把 map、filter、join 等组件自由地嵌套、接插，构建流水线。结果是高度命令式的代码，其性能不只是接近、而是比得上手写的代码（在能够手写的那些情形）。

只要善用抽象和类型，即使是复杂的生成器，构建起来也很简单。OCaml 有出色的抽象设施——从高阶函数到模块系统——让我们能一小块一小块地编写和调试生成器，并由各自独立的层次组合出优化。我们一直在说，有了代码生成，抽象就不必付出代价。我们尽可以放手去抽象。

分阶段的类型帮助尤其大。它们有助于确保编译生成的代码时不出错误。有问题的生成器会报出有用的错误信息，信息针对的是生成器的代码（而不是生成出来的代码）。此外，我们多次看到，要把代码分阶段，只需给它想要的签名，交给类型检查器，再改正报出的错误就行了。类型检查器积极地帮我们写代码。

本教程涵盖的是 MetaOCaml 中已稳定了十年、预计还会保持稳定的部分。MetaOCaml 是一个活跃开发中的项目，还有外包和 `genlet` 等更多实验性的特性，这里只是顺带提了一下。它们都有助于轻松地写出生成器，产生更快的代码，同时让人对结果保持信心。

== 附带代码

MetaOCaml 入门：幂函数的例子（A. P. Ershov，1977）

- #link("https://okmij.org/ftp/meta-programming/tutorial/power.ml")[`power.ml`]（6K） \
  代码与讲解
- #link("https://okmij.org/ftp/meta-programming/tutorial/power_rts.ml")[`power_rts.ml`]（2K） \
  运行时特化的例子
- #link("https://okmij.org/ftp/meta-programming/tutorial/powerf_rts.ml")[`powerf_rts.ml`]（2K） \
  运行时特化的例子（浮点）
- #link("https://okmij.org/ftp/meta-programming/tutorial/square.ml")[`square.ml`]（\<1K） \
  在外部定义的“square”函数
- 把值提升为代码：BER MetaOCaml N107 起已自带

生成最优的 FIR 滤波器

- #link("https://okmij.org/ftp/meta-programming/tutorial/filter.ml")[`filter.ml`]（14K） \
  入门性的、临时凑合的做法

系统的做法：复向量运算（湘南挑战题）

- #link("https://okmij.org/ftp/meta-programming/tutorial/ring.ml")[`ring.ml`]（2K） \
  把算术抽象出来：环
- #link("https://okmij.org/ftp/meta-programming/tutorial/vector.ml")[`vector.ml`]（3K） \
  抽象向量与 BLAS 1 运算
- #link("https://okmij.org/ftp/meta-programming/tutorial/complex.ml")[`complex.ml`]（13K） \
  复向量运算
- #link("https://okmij.org/ftp/meta-programming/tutorial/cmplx.mli")[`cmplx.mli`]（\<1K） \
  定义数据类型 cmplx

湘南挑战题 1：与一个已知的、大部分稀疏的矩阵做矩阵—向量乘法

- #link("https://okmij.org/ftp/meta-programming/tutorial/mvmult_full.ml")[`mvmult_full.ml`]（22K） \
  一步步开发出最优的特化矩阵—向量乘法

图像处理 DSL

- #link("https://okmij.org/ftp/meta-programming/tutorial/imgdsl.mli")[`imgdsl.mli`]（2K） \
  DSL 的定义
- #link("https://okmij.org/ftp/meta-programming/tutorial/img_ex.ml")[`img_ex.ml`]（\<1K） \
  DSL 表达式示例
- #link("https://okmij.org/ftp/meta-programming/tutorial/img_interp.ml")[`img_interp.ml`]（2K） \
  解释器
- #link("https://okmij.org/ftp/meta-programming/tutorial/img_comp.ml")[`img_comp.ml`]（4K） \
  分阶段的解释器：编译器
- #link("https://okmij.org/ftp/meta-programming/tutorial/img_trans.ml")[`img_trans.ml`]（3K） \
  解释和编译这些例子
- #link("https://okmij.org/ftp/meta-programming/tutorial/grayimg.mli")[`grayimg.mli`]（\<1K） \
  #link("https://okmij.org/ftp/meta-programming/tutorial/grayimg.ml")[`grayimg.ml`]（5K） \
  低级的图像处理库
- #link("https://okmij.org/ftp/meta-programming/tutorial/takaosan.pgm")[`takaosan.pgm`]（1302K） \
  一幅待处理的示例图像：高尾山风景，2008 年 4 月

如何构建教程代码

- #link("https://okmij.org/ftp/meta-programming/tutorial/Makefile")[`Makefile`]（2K）
