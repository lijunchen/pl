#import "../common.typ": *

= 为语义一辩 <oleg-denotational>

#note[原文：#link("https://okmij.org/ftp/Denotational.html")[A case for semantics]（页面标题 Denotational Semantics），作者最后更新于 2023 年 2 月 11 日。]

“数学是一种按照某些简单规则、用纸上无意义的记号来玩的游戏。”这句据说出自 David Hilbert 的话，概括了推理、程序设计以及关于程序设计的推理中，可以称为“语法的”“操作的”“证明论的”、Post 系统式的方法。计算就是重写公式——程序或程序格局——直到出现某种特定形状的公式，把它当作结果。类型检查就是像拼图一样拼出一个定型判断。优化也是机械的重写。流行的教科书《类型与程序设计语言》讲的全是归约和推导，即对公式——表达式和命题——的语法操作。指称语义只是一笔带过。

还有另一种选择：“语义的”“指称的”“模型论的”——旨在通过把“纸上的记号”与现实世界或其模型、与我们有经验和直觉的东西联系起来，赋予它们意义。操作的推理局限于重写规则——仅此而已——而指称语义让我们能运用关于模型的任何知识和直觉。指称语义尤其擅长证明等式律，而等式律用于推理和优化。指称语义还直接导向优化：normalization by evaluation，即通过计算而不是重写来优化。

本页收集把语义的、指称的方法应用于各种问题的例子——为语义一辩。原页面的目录列出了以下各项：

- #link("https://okmij.org/ftp/tagless-final/")[Tagless-final style]（已收入本文集的《tagless-final 风格》） \
  做 tagless-final 嵌入，照字面说就是为 DSL 写指称语义——用宿主程序设计语言写，而不是写在纸上
- 不只靠等式：用可扩展效应推理 \
  如何用指称语义来推理和优化带有非确定性和状态的有趣程序。首次精确地规定了#emph[模 handler 等价]（“模观察”）究竟是什么意思，并证明它是同余关系
- #link("https://okmij.org/ftp/meta-programming/index.html#SQUR")[Sound and Efficient Language-Integrated Query -- Maintaining the ORDER]（已收入本文集的《分阶段、程序生成与元程序设计》） \
  用于查询优化的简单实用的指称语义
- #link("https://okmij.org/ftp/tagless-final/cookbook.html#ski")[lambda to SKI: the first compositional translation]（已收入本文集的《tagless-final 风格：应用与例子》） \
  通过计算把 lambda 项转换为组合子公式
- #link("https://okmij.org/ftp/tagless-final/Algebra.html#CFG")[Context-Free Grammars: the epitome of many-sorted algebras]（已收入本文集的《代数》） \
  作为初始代数语义的指称语义
- #link("https://okmij.org/ftp/tagless-final/NBE.html")[Elementary Tutorial on Normalization-by-Evaluation]（已收入本文集）
- #link("https://okmij.org/ftp/tagless-final/course2/")[Tagless-final optimizations, algebraically and semantically.]（已收入本文集的《从代数与语义两方面看 tagless-final 优化》）
- #link("https://okmij.org/ftp/tagless-final/nondet-effect.html")[Effects Without Monads: Non-determinism -- Back to the Meta Language]（已收入本文集） \
  作为（非标准）指称语义的抽象解释和代码生成
- #link("https://okmij.org/ftp/meta-programming/genletrec/index.html#impl")[Executable denotational semantics of code generation with let rec insertion]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》）
- #link("https://okmij.org/ftp/meta-programming/mutable-var.html#formalities")[Reference-type variables vs. mutable variables]（已收入本文集的《可变变量与引用类型：揭开左值的面纱，劝大家别再用它》）
- #link("https://okmij.org/ftp/Computation/variables-effects.html")[Free Variables and Free Effects:]（已收入本文集） \
  为含自由变量的项指派指称的两种不同方式
- #link("https://okmij.org/ftp/tagless-final/semantics.html")[Evaluators, Normalizers, Reducers: from denotational to operational semantics]（已收入本文集的《求值器、正规化器、归约器：从指称语义到操作语义》）
- #link("https://okmij.org/ftp/gengo/poly-event/")[Polynomial Event Semantics: Non-Montagovian Proper Treatment of Quantifiers]（已收入本文集的《多项式事件语义：一种无变量的事件语义》） \
  为带量词的句子构造模型
- #link("https://okmij.org/ftp/Streams.html#strymonas")[Stream Fusion, to Completeness]（已收入本文集的《流与增量处理》） \
  作为 normalization by evaluation 的流融合

== 指称究竟是什么？

指称语义常被描述为（例如见 Wikipedia）通过#emph[数学对象]来解释表达式（语法对象）。那些东西究竟是什么？OCaml 代码能算“数学对象”吗？值得花点时间想一想，指称语义究竟是什么。

指称语义最早的定义之一（以及许多其他的“最早”），是 Landin 给出的（Landin 1966，第 8 节）：

#quote(block: true)[“算术和代数中的普通表达式具有某种简单性，而大多数与计算机的交流缺乏这种简单性。特别是，(a) 每个表达式都有嵌套的子表达式结构，(b) 每个子表达式都指称某种东西（通常是数、真值或数值函数），(c) 一个表达式所指称的东西，即它的‘值’，只取决于其子表达式的值，而不取决于它们的其他性质。”]

作为例证，Landin 接着用（自然语言的）字符串，比如 ‘wine’，乃至类似 ISWIM 的表达式的等价类，来描述字符串表达式的指称。

在参考性著作（Mosses 1990，第 3.1 节）中，Mosses 基本上重复了 Landin 的定义，并补充说：“应当注意，语义分析者可以自由地#emph[选择]短语的指称——只要满足组合性。”他指出，让短语指称其自身，在技术上是组合的，因而可以接受为一种指称语义——只是“抽象性（极其）差”。不过，他接着说，有两种情形值得用短语作指称，例如标识符。

因此，从一开始就有先例，用抽象的数学集合或论域以外的东西作指称。只要满足组合性原则，甚至语法对象也可以用于语义。在本文［Eff Directly in OCaml］中，我们把带有#emph[外延]相等的 OCaml 值作为语义对象。对函数而言，检查相等就要推理：两个 OCaml 函数应用于相同参数时，是否返回外延相等的结果。更确切地说，我们检查 OCaml（字节码）解释器如何对这些函数在相同参数上的应用求值。字节码解释器的行为是良定义的；我们所用的 OCaml 片段如何编译，人们也已了解透彻（包括 `Obj.magic`，它在操作上就是恒等函数）。在论证 Core delimcc 语义的充分性时，我们给出了这种推理的一个例子。

用解释器来定义语言由来已久，始于（Reynolds，1972）。综述（Schmidt，1996）也提到了这种方法：

#quote(block: true)[“实用主义者可能把操作语义或指称语义仅仅看作程序设计语言的一个‘解释器’。因此，要为一种通用程序设计语言定义语义，就写一个操纵符号表（环境）和存储向量（存储）之类数据结构的解释器。例如，命令式语言的指称语义可能使用环境 `e` 和存储 `s`，以及环境查找操作 `find` 和存储更新操作 `update`。由于符号表和存储向量之类的数据结构是显式的，语言的微妙之处得到清楚的陈述，其缺陷也作为语义中别扭的编码而暴露出来。”]

=== 参考文献

后文“在 OCaml 中直接实现 Eff”一节 \
上面对指称语义的介绍是那篇论文的第 3.1.4 节。

Peter J. Landin: The Next 700 Programming Languages \
Comm. ACM, v9 N3, March 1966, pp. 157-166. #link("http://dx.doi.org/10.1145/365230.365257")[doi:10.1145/365230.365257]

Peter D. Mosses: Denotational Semantics \
In: Handbook of Theoretical Computer Science B: Formal Models and Semantics, Ed. J. van Leewen, MIT Press, 1990. Chap 11, pp. 577-631.

David A. Schmidt: Programming Language Semantics \
ACM Computing Surveys, v28 N1, March 1996, pp. 265-267. #link("http://dx.doi.org/10.1145/234313.234419")[doi:10.1145/234313.234419]

John C. Reynolds: Definitional Interpreters for Higher-Order Programming Languages \
Proc. of the ACM National Conference 1972. Reprinted: Higher-Order and Symbolic Computation, v11 N4, 1998, pp. 363-397. #link("http://dx.doi.org/10.1023/A:1010027404223")[doi:10.1023/A:1010027404223]

== 不只靠等式：用可扩展效应推理

对带有（多种）效应——如变更、跳转或 IO——的程序进行推理，这一挑战可以追溯到 Strachey 和 Landin 的工作中程序语义的开端。用单子表示单个效应，并用相关的等式律对其推理，已被证明格外有效。即便如此，应当把哪些定律与一个单子联系起来，也并不总是清楚的——这是有充分理由的，我们对非确定性就说明了这一点。把使用不同效应的表达式组合起来，不仅给本身不能复合的单子带来了挑战，也给等式推理带来了挑战：效应之间的相互作用可能使它们各自的定律失效，还可能引出在单个效应的语义中看不出来的涌现性质。总的说来，问题在于：判断一条定律是否恰当；确定加入新效应后一条定律是否仍然成立、何时仍然成立；以及得出涌现的定律并能方便地验证它们。

我们提出一个解决方案，它依赖于（代数的、可扩展的）效应框架，这个框架在编写带多种效应的程序方面已经证明了自己。我们将演示，配上相当常规的指称语义，这个框架也能用来推理和优化含有多种相互作用的效应的程序。与常规方法不同，等式律不是强加于程序/效应处理器的，而是从它们导出的：因此我们的出发点是一个程序（模型），它的指称语义除了直接使用之外，还提示并论证了等式律，并澄清了附加条件。主要的技术成果是引入了#emph[模 handler 等价]（“模观察”）或模某种特定处理器组合的等价这一概念——并证明它是#emph[同余关系]。因此，只要满足特定的条件，它就可以用于在任何上下文中推理，而不仅仅是在求值上下文中。

具体地说，我们描述了非确定性的几个现实的处理器，并阐明了它们的定律（其中一些无论还有什么其他效应都成立）。我们给出了存在全局状态时非确定性的恰当的等式律；在此之前，这些定律的陈述和证明一直是个难题。

简而言之，这篇论文讲的是：

- 对带有几种效应的程序推理：特别是非确定性和状态
- 模处理器（模观察）的等式律，#emph[作为同余关系]，首次得到证明
- 确定实践中所用的非确定性的定律究竟是什么
- 许多关于全局状态和非确定性的推理例子，证明了许多具体的、涌现的定律
- 而不是：检查一个处理器满足某个等式理论
- 而不是：组合等式理论
- 而不是：非确定性的半格定律

虽然论文有时动用了重型工具，但主要思想在第 2 节中仅以加法为例就讲清楚了。

与 Shin-Cheng Mu 和 Amr Sabry 的合作研究。

=== 版本

当前版本为 2020 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/denot.pdf")[`denot.pdf`]（503K） \
发表于 Journal of Functional Programming, v. 31, 2021, e2 的论文 #link("http://doi.org/10.1017/S0956796820000271")[doi:10.1017/S0956796820000271]

#link("https://okmij.org/ftp/tagless-final/cookbook.html#algeff")[DSL of algebraic effects and handlers]（已收入本文集的《tagless-final 风格：应用与例子》） \
这个演算的实现。论文中的所有例子都用它运行。因此，论文中讨论的等式律不仅得到了证明，还经过了测试。

== 在 OCaml 中直接实现 Eff

Eff 语言是一种类似 OCaml 的语言，作为代数效应理论的原型实现，旨在大规模地试验代数效应。

我们给出 Eff 到 OCaml 的嵌入，使用定界 continuation 库或 multicore OCaml 分支。这个嵌入是系统的、轻量的、高性能的，甚至支持高阶的、“动态的”效应及其多态。因此，OCaml 可以看作 Eff 的另一个实现，扩大了该语言的范围和吸引力。

作为附带的贡献，我们用指称的方法论证了 Eff 到 OCaml 的嵌入的正确性，所依赖的是基于解释器的“tagless-final”风格的指称语义。我们还给出了多提示符定界控制的一种新的指称语义，它不依赖于 continuation 传递风格（因而是直接的）。

与 KC Sivaramakrishnan 的合作研究。

=== 版本

当前版本为 2018 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/Eff/caml-eff.pdf")[`caml-eff.pdf`]（746K） \
发表于 Electronic Proceedings in Theoretical Computer Science (EPTCS), v285, 2018, pp. 23-58 的论文。#link("http://dx.doi.org/10.4204/EPTCS.285.2")[doi:10.4204/EPTCS.285.2]

#link("https://okmij.org/ftp/continuations/Eff/eff1.ml")[`eff1.ml`]（10K） \
在 OCaml+delimcc 中对 Eff 的编码：论文第 2.2 节和第 4 节的代码。代码依赖于定界控制库 delimcc。

#link("https://okmij.org/ftp/continuations/Eff/queens_eff.ml")[`queens_eff.ml`]（4K） \
n 皇后基准测试（论文第 5 节）：用论文介绍的技术把 Eff 代码改写为 OCaml。代码依赖于定界控制库 delimcc。

#link("https://okmij.org/ftp/continuations/Eff/delimcc_of_multicore.ml")[`delimcc_of_multicore.ml`]（3K） \
在 multicore OCaml 中实现的 delimcc 接口：论文第 2.3.2 节的代码

#link("https://okmij.org/ftp/continuations/Eff/many_one.eff")[`many_one.eff`]（5K） \
论文第 3.1.1 节的代码，论证单操作效应的充分性，并展示多操作效应的编码

#link("https://okmij.org/ftp/continuations/Eff/eff_semantics.ml")[`eff_semantics.ml`]（6K） \
tagless-final 形式的 Core Eff，以及 Core Eff 的“基于解释器的”指称语义：论文第 3.1.2 节和第 3.1.3 节

#link("https://okmij.org/ftp/continuations/Eff/delimcc_semantics.ml")[`delimcc_semantics.ml`]（7K） \
多提示符定界控制的指称：Core delimcc 的直接的“基于解释器的”语义。论文第 3.2 节

#link("https://okmij.org/ftp/continuations/Eff/translation.ml")[`translation.ml`]（2K） \
Eff 在 OCaml 中的形式化：从 Core Eff 到 Core Delimcc 的翻译，作为 Core Eff 的另一种指称语义。论文第 3.3 节论证两种语义是相同的。

#link("https://okmij.org/ftp/continuations/Eff/Makefile")[`Makefile`]（2K） \
如何构建和运行例子与基准测试

The Eff language \
#link("http://www.eff-lang.org/")

#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[`delimcc`:]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》） 适用于 OCaml 字节码与原生码的定界 continuation 的直接实现
