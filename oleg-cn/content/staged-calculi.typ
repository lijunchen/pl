#import "../common.typ": *

= 可靠的代码生成：定义、模型、挑战 <oleg-staged-calculi>

#note[原文：#link("https://okmij.org/ftp/meta-programming/calculi.html")[Sound code generation: definitions, models, challenges]，作者最后更新于 2026 年 3 月 2 日。]

- 细化的环境分类器：用可变单元生成类型安全、作用域安全的代码
- 从嵌套准引用到代码生成组合子的新翻译：高效、有类型、更容易加装到现有系统
- 连同标注一起生成代码

- #link("https://okmij.org/ftp/meta-programming/genletrec/index.html")[生成（相互）递归的定义]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》）：第一个统一处理 let 插入、letrec 插入和相互 letrec 插入的形式模型，不用任何 continuation 效应或状态效应
- 生成带多态 let 的代码：值限制、复制与共享之歌
- 分阶段的 let 泛化可能不可靠

- 处理作用域检查：动态作用域挤出检查的比较框架
- 挪动阶段：带定界控制的分阶段
- 什么是词法作用域，怎样强制保证它
- 跨越生成的绑定子的计算效应

- 高阶抽象语法的最后一个问题
- 闭合阶段：从分阶段的代码到有类型的闭包

- 带环境分类器、`run` 和跨阶段持久性的二层分阶段演算
- 寻找分阶段演算
- 依赖的开项与绑定它们的求值上下文

== 生成带多态 let 的代码：值限制、复制与共享之歌

让多态与赋值之类的效应在同一门语言里和睦相处，是个值得一讲的故事，故事里反复回响着同一句副歌：复制还是共享。我们给这个故事添上几节新的唱段，讲的是生成既有多态又有效应的代码、还要确信它能通过类型检查，该经受怎样的磨难。在 Hindley-Milner 类型系统中，要生成依其构造就良类型的多态 let 表达式是不可能的——连作者本人也曾这么认为。

结果，多态 let 的生成器确实存在。我们给出它的推导，并把它用于轻量级地实现引用（quotation）：借助一种新颖、简单得出乎意料的源到源变换，把引用变换成代码生成组合子。

然而，要生成绑定多态函数的 let 表达式，所需的东西就连放宽的值限制也给不了。ML 的 let 多态需要一套新办法。我们猜想了一种更弱的限制，并在一个实用的代码生成库里实现了它。它的形式论证则作为研究计划提了出来。

=== 版本

当前版本为 2017 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/let-insertion.pdf")[`let-insertion.pdf`]（225K） \
Electronic Proceedings in Theoretical Computer Science (EPTCS) 241, 2017, pp. 1-22（ML/OCaml 2015 会后论文集） #link("http://doi.org/10.4204/EPTCS.241.1")[doi:10.4204/EPTCS.241.1]

#link("https://okmij.org/ftp/meta-programming/polylet.ml")[`polylet.ml`]（17K） \
论文附带的 OCaml 代码 \
部分代码依赖定界控制库 delimcc。

后文“分阶段的 let 泛化可能不可靠”一节 \
论文所提出的泛化规则的例外。我们猜想这是唯一的例外。

== 细化的环境分类器：用可变单元生成类型安全、作用域安全的代码

另一个更能揭示实质的标题：#emph[自由变量的区域内存管理]。

生成高性能代码，在循环体和函数体内施行常见的优化，都要移动或存储开代码，留待以后使用，而到时候所处的绑定环境往往已经不同了。变量很容易落得无人绑定，或者被意外捕获。尽管如此，还要静态地保证生成的代码依其构造就是良类型的，而且#emph[作用域正确]：所操纵、所存储的代码片段里的一切自由变量，最终都得由预期的绑定子来绑定。这一直是个难题。

我们给出一个用可变状态生成代码的演算，第一次做到了无须任何特设的限制，就能保证类型安全和卫生。这个演算酷似基于区域的内存管理，证明却简单了几个数量级。它对自由变量采用了抽象程度恰到好处的表示：同自然演绎中的假设一样，自由变量免去了类型环境或编号约定强加的那些语法上的繁文缛节。

虽说这个演算是为了形式化而设计的，有意做得极其简陋，到头来却很容易实现，用它写实际程序也不太麻烦。

本文是与 Yukiyoshi Kameyama 和 Yuto Sudo 的合作成果。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/master.pdf")[`master.pdf`]（139K） \
论文发表于 Springer 的 LNCS 第 10017 卷，即第 14 届亚洲程序设计语言与系统研讨会（APLAS 2016）论文集。2016 年 11 月 21–23 日，越南河内。 \
#link("http://doi.org/10.1007/978-3-319-47958-3_15")[doi:10.1007/978-3-319-47958-3_15]

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/APLAS-talk.pdf")[`APLAS-talk.pdf`]（86K） \
2016 年 11 月 22 日在越南河内举行的 APLAS 2016 上所作报告的带注解幻灯片

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/metaNJ.ml")[`metaNJ.ml`]（14K） \
在 OCaml 中嵌入 `<NJ>` 演算，附有许多例子

== 从嵌套准引用到代码生成组合子的新翻译：高效、有类型、更容易加装到现有系统

准引用（或者说代码模板）作为代码生成的便利工具由来已久，通常的实现办法是预处理，也就是翻译成代码生成组合子。最初的 MetaOCaml 也基于这样的翻译，只不过是在类型检查之后做的。BER MetaOCaml 采用的翻译大不相同：它很高效（尤其是 N114 版），与类型检查融为一体，而且对原有系统的侵入最小。这篇论文第一次介绍了这种与类型检查融为一体的高效翻译。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/translation.pdf")[`translation.pdf`]（523K） \
MetaOCaml Theory and Implementation。OCAML 2023 研讨会。#link("http://doi.org/10.48550/arXiv.2309.08207")[doi:10.48550/arXiv.2309.08207]

== 连同标注一起生成代码

要确定生成的代码质量如何——性能、卫生性、内存安全、有无死锁等——办法之一是给代码配上标注，把代码某一方面的情况明示出来：比如某类操作的次数、代码的自由变量、IO 操作或内存分配操作的序列、正确性的证明义务。标注与代码同时构造，可以用来发现作用域挤出或死锁一类的问题——远在整个程序生成完毕之前，更不必说执行了。标注是花哨类型之外一个值得考虑的选择。

连同标注一起生成代码，几乎是直截了当的事。难处在于生成函数或其他绑定变量的形式时，常常要用所谓的高阶抽象语法（HOAS）。这正是 Olivier Danvy 提出的挑战。

这篇论文给出了这一挑战的一个更简单而通用的新解法，而且解决的其实是它的一般形式：把 HOAS 生成器配成对，或者说，对带 HOAS 操作的类代数结构取直积。这个解法还克服了 HOAS 一个至今未解决的问题：latent effect。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/trick.pdf")[`trick.pdf`]（769K） \
A Pair of #emph[tricks]。OLIVIERFEST '25，2025。#link("http://doi.org/10.1145/3759427.3760376")[doi:10.1145/3759427.3760376]

== 高阶抽象语法的最后一个问题

高阶抽象语法（HOAS）是嵌入带绑定的语言的一种技术，可以追溯到 Church。被嵌入的（对象）语言中的绑定，表示成元语言的函数。例如，纯的无类型 lambda 演算可以用一种特别优雅的方式嵌入 OCaml（元语言）：

```ocaml
        type exp = App of exp * exp | Lam of (exp -> exp)
        let app x y = App(x,y)
        let lam f = Lam f
```

lambda 演算的抽象表示成 OCaml 函数。例如，`λx.x`（恒等函数，即 I 组合子）在 OCaml 中表示为 `lam (fun x -> x)`；S 组合子嵌入为

```ocaml
        lam (fun f -> lam (fun g -> lam (fun x -> app (app f x) (app g x))))
```

HOAS 的吸引力在于让我们把元语言的变量当作对象语言的变量来用。这很方便，有语法高亮或语言服务器时尤其如此。元语言若是词法作用域的，对象语言也就自动是词法作用域的。代换写起来简单，执行起来也快：例如，应用的 beta 规则就是

```ocaml
        let beta : exp -> exp = function
         | App(Lam f, e) -> f e
         | e -> e
```

既不用担心变量捕获，也不必给变量改名。元语言的函数应用和变量引用机制替我们完成了 lambda 演算的代换，省去了遍历和重建项的工夫。

HOAS 的缺点也很多，而且很严重——Sheard（SAIG 2001，第 13 节）做过总结。下面列出来备查。

- 不透明：元语言函数是不透明的，不能查看（不能做模式匹配），对象语言的抽象也就同样不能查看。

- 垃圾项：另一方面，数据类型 `exp` 这种表示又让我们能查看绑定到被绑定变量上的项：

  ```ocaml
          lam (fun x -> match x with App (f,y) -> y | x -> x)
  ```

  这种操作在对象语言中是不可能的。上面这个 OCaml 值虽然有类型 `exp`，却不对应于任何 lambda 演算的项。

- 表达能力的损失：尤其是没法把对象项打印出来。要打印一个抽象，就得把它的 `exp->exp` 函数应用于某个 `exp` 值，而这个值最终要作为变量打印出来。`exp` 却没有哪个构造子能表示变量。这正是对象语言变量就是元语言变量的坏处：没有办法把对象变量与别的对象项区分开。

- latent effect：对象语言的抽象里可能藏着元语言的效应。

  ```ocaml
          lam (fun x -> while true do () done)
          lam (fun x -> failwith "failure")
          lam (fun x -> lam (fun y -> if Random.bool () then x else y))
  ```

  元语言有效应的话，`exp` 表达式（也就是对象语言项的生成器）就可能带效应。效应有时是必不可少的。在上面的表达式里，效应看起来像是在构造对象项时就执行了。实际上，效应是在拆解（遍历）项的时候才执行的——要是遍历好几次，效应也就执行好几次。不用说，上面这几个表达式虽然都是 `exp` 值，却没有一个对应于 lambda 演算的项。

这些缺点几乎都比较容易补救，在 tagless-final 风格中尤其如此：那里类型 `exp` 保持抽象，只为它定义了 `lam` 和 `app` 两个操作。然而，latent effect一直是个问题，直到现在。

Sheard 指出，latent effect 问题的根源在于元语言的抽象同时也推迟了求值。他主张另立一种不同于 lambda 抽象、确实在绑定子之下求值的绑定机制——比如 Dale Miller 为 SML 非正式地提出过的那种（但没有被任何主流 SML 实现采纳）。

在 tagless-final 框架中，这个问题的解法要简单得多，用不着新的绑定机制：只要求 `lam` 把它的参数应用一次，而且恰好一次就行了。这就是下面那篇论文所主张的 one-shot 限制（是在讲解如何连同标注一起生成代码的过程中提出的）。效果与在绑定子之下求值相同。

`lam` 有了 one-shot 限制，上面那几个 latent effect 的例子项就不再成问题了。前两个不产生任何值：没有对象项。第三个表达式确实产生一个 `exp` 值，表示的或是 `K` 组合子，或是翻转了参数的 `K`（即 `SK`）组合子。对象项的生成虽然是非确定的，结果却是货真价实的 lambda 项。还应补充一句，项生成中的效应是有用的：代码生成器要是不能放弃、不能查阅外部资源、不能向程序员要提示，能生成的程序就受到了限制。非确定的程序生成也有用处，例如用于生成测试用例。

=== 参考文献

前文“连同标注一起生成代码”一节，论文第 4.4 节

Tim Sheard: Accomplishments and Research Challenges in Meta-programming \
第二届程序生成的语义、应用与实现国际研讨会（SAIG）的特邀报告，LNCS 2196，pp. 2-44，2001。

== 处理作用域检查：动态作用域挤出检查的比较框架

元程序设计与效应 handler 会以出人意料、有时还不受欢迎的方式相互作用。作用域挤出就是一例：生成了作用域不正确的代码。作用域挤出既可以借静态类型系统事先防止，也可以借动态检查事后发现。静态类型系统在理论上有，实际中却受困于一系列实现和易用性方面的问题。动态检查则相反，实际中有（比如在 MetaOCaml 里），理论上却研究得不够。于是，元程序设计语言的设计者在怎样设计和实现检查的问题上几乎得不到指导。我们第一次对动态作用域挤出检查做了形式研究，引入了一个描述和评估检查的演算。我们还提出了一种新的动态检查——“Cause-for-Concern”（值得担心）检查，证明了它的正确性，不依赖其实现刻画了它，并论证它兼有现有各种动态检查的长处。最后，我们用细化的环境分类器扩展了这个框架（细化的环境分类器能静态地防止作用域挤出），并把这些分类器的表达能力与各种动态检查作了比较。

本文是与 Michael Lee、Ningning Xie 和 Jeremy Yallop 的合作成果。

=== 版本

当前版本为 2025 年 11 月。

=== 参考文献

开放获取的论文，发表于 PACMPL (POPL)，第 10 卷，2026 #link("http://doi.org/10.1145/3776681")[doi:10.1145/3776681]

== 挪动阶段：带定界控制的分阶段

程序既要高效又要可重用，往往很难写。例如，高斯消去的高效实现应当针对输入矩阵的结构和已知的静态性质做特化。收益最大的那些优化，比如选择最好的主元选取方式，或者记忆化，是领域专用的，就连先进的编译器也指望不上；可是直接把这些优化写出来，源代码又会臃肿难看。要兼顾效率与可重用性，一条有前途也很流行的路子是由领域专家来编写代码生成器。

这条路子有两大支柱：类型与效应。MetaOCaml 等有类型的多层语言保证了#emph[安全]：良类型的代码生成器既不会出错，也不会生成会出错的代码。状态和控制一类的副作用则让#emph[正确性]更容易做到：带效应的生成器可以写得像教科书上对算法的讲述，为领域专家所熟悉，同时又能插入记忆化所需的 `let` 和边界检查所需的 `if`，而这些都是效率所必需的。然而，不加分辨地加入效应，会使多层类型不可靠。

我们提出第一个带控制效应、类型系统又可靠的多层演算。我们给出了它的小步操作语义，以及一遍的 continuation 传递风格翻译。为了保证可靠性，我们的演算把代码生成器的效应限制在生成的绑定子的作用域之内。即便有这个限制，我们终于能够以直接风格——像算法教科书里那样，而不是以 continuation 传递风格或单子风格——为动态规划和数值方法编写高效的代码生成器了。

本文是与 Yukiyoshi Kameyama 和单中杰（Chung-chieh Shan）的合作成果。

=== 版本

当前版本为 2011 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/shift/circle-shift.pdf")[`circle-shift.pdf`]（1035K） \
Shifting the stage: Staging with delimited control \
Journal of Functional Programming 21(6):617-662, 2011。版权归 Cambridge University Press 2011 所有 #link("http://doi.org/10.1017/S0956796811000256")[doi:10.1017/S0956796811000256] \
这是大大扩充了的期刊版，论文最初发表于 PEPM 2009 论文集，pp. 111-120。

#link("https://okmij.org/ftp/meta-programming/shift/circle-shift.elf")[`circle-shift.elf`]（38K） \
带 shift/reset 的 lambda-circle 演算：带定界控制效应的二阶段演算 \
这份 Twelf 代码定义了这个演算及其静态（类型检查）语义和动态语义。代码中有许多例子，包括用记忆化和 let 插入的分阶段 Gibonacci 例子。

#link("https://okmij.org/ftp/formalizations/index.html#meta-shift")[Mechanizing multilevel metatheory with control effects]（已收入本文集的《语言的形式化与类型可靠性等元理论证明的机械化》） \
详细描述扩展后的演算（层数任意）的形式化

#link("https://okmij.org/ftp/meta-programming/shift/fib.ml")[`fib.ml`]（16K） \
#link("https://okmij.org/ftp/meta-programming/shift/fib1.ml")[`fib1.ml`]（11K） \
Gibonacci 例子：以直接风格生成广义 Fibonacci 函数的高效特化版本 \
这两个 MetaOCaml 文件记录了一连串的尝试：从低效的不分阶段的 Gibonacci，到记忆化的 Gibonacci，到天真地分阶段、因而低效的函数，最后到借 let 插入实现的高效记忆化。作用域挤出的危险在其中展示得很清楚。特化的 Gibonacci 生成器是以直接风格写的，而不是单子风格或 CPS。文件 `fib.ml` 用的是显式的不动点组合子；另一个文件则改用递归定义。

#link("https://okmij.org/ftp/meta-programming/shift/lcs.ml")[`lcs.ml`]（6K） \
为最长公共子序列生成最优特化代码的完整 MetaOCaml 代码：以直接风格做动态元程序设计的又一个例子

#link("https://okmij.org/ftp/meta-programming/shift/ge_unstaged.ml")[`ge_unstaged.ml`]（8K） \
#link("https://okmij.org/ftp/meta-programming/shift/ge_gen.ml")[`ge_gen.ml`]（15K） \
以直接风格生成一族高斯消去代码，既不用函子也不用单子 \
文件 `ge_unstaged.ml` 是不分阶段的、教科书式的高斯消去代码，用普通 OCaml 写成。另一个文件是相应的分阶段代码，用 MetaOCaml 写成。分阶段的代码能生成一族高斯消去代码（计算或不计算行列式，等等）。多出来的灵活性不需要我们付出任何性能代价。

== 闭合阶段：从分阶段的代码到有类型的闭包

代码生成让我们能写出抽象良好的程序而不损失性能。写一个正确的代码生成器比构建一个完整的编译器容易，但仍然很难。MetaOCaml 等有类型的多阶段语言从两方面帮忙：它们提供表达代码生成的简单标注，并且保证生成的代码是良类型的、作用域正确的。可惜，这一保证只在没有状态、控制一类副作用时才成立。没有效应，生成器往往只好写成 continuation 传递风格或单子风格，而事实证明这样很不方便。因此，在可靠的类型系统中把效应与分阶段结合起来，是一个亟待解决的未决问题。

这篇论文朝解决这个问题迈出了第一步，办法是把分阶段翻译掉。我们的源语言模拟只有一个将来阶段的 MetaOCaml。它是一门按值调用的语言，有可靠的类型系统和小步操作语义，支持构造开代码、运行闭代码、跨阶段持久性以及不终止效应。我们把这门源语言的每个定型推导翻译到不分阶段的、带常量的 System F。我们的翻译用闭包表示将来阶段的代码，却保持了分阶段程序的类型、α 等价（卫生性），以及（我们猜想）终止性和求值次序。

求值与作用域相互脱钩，是分阶段的一个本质特征。为了做到这一点，我们的翻译用一种项强制转换来弱化开代码的类型环境，这种强制转换令人想起 Gödel 从直觉主义逻辑到模态逻辑的翻译。我们的翻译把开代码转换成带有类型的环境的闭包，从而建立了一个框架，可以在其中研究带效应的分阶段，也可以给分阶段的语言制作原型。它已经能让作用域挤出成为类型错误。

本文是与 Yukiyoshi Kameyama 和单中杰（Chung-chieh Shan）的合作成果。

=== 版本

当前版本为 2007 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/cookbook.html#simple-staging")[A surprisingly simple implementation of staging]（已收入本文集的《tagless-final 风格：应用与例子》） \
下面那篇 PEPM 2008 论文的做法极其复杂。最近才认识到，去分阶段的翻译可以做得简单得多。

#link("https://okmij.org/ftp/meta-programming/closures/metafx.pdf")[`metafx.pdf`]（211K） \
论文发表于 Proceedings of the 2008 ACM SIGPLAN Workshop on Partial Evaluation and Semantics-based Program Manipulation (PEPM), 2008, San Francisco, USA, January 7-8; pp. 147-157, 2008。

#link("https://okmij.org/ftp/meta-programming/closures/paper-examples.ml")[`paper-examples.ml`]（11K） \
分阶段代码及其翻译的例子。文件包含论文中所有例子的完整代码，另外还有几个。源语言是 MetaOCaml。目标语言本应是 System F。我们在普通 OCaml 中模拟它，需要时用一等的（记录）多态。

#link("https://okmij.org/ftp/meta-programming/closures/power-count.ml")[`power-count.ml`]（4K） \
计算分阶段的幂函数，同时记下乘法的次数：论文第 6 节的例子。在 MetaOCaml 中，用可变状态一类的副作用来写这个例子最容易，但这样的扩展（一个 `int` 类型的状态）除了借助我们的翻译之外，还没有人证明过是可靠的。其次，借助我们的环境传递翻译，这个例子也能用纯的 MetaOCaml 写出来（只是更别扭些）。

后文“带环境分类器、`run` 和跨阶段持久性的二层分阶段演算”一节 \
这个翻译的源语言

== 分阶段的 let 泛化可能不可靠

我们证明，在带跨阶段持久性和引用单元的分阶段演算中，值限制不足以防止不可靠的泛化。

Hindley-Milner 类型系统的突出特点是 let 绑定的泛化。let 形式引入的绑定，其推断出的类型要加以泛化：对其中可泛化的自由类型变量加上量词。例如，表达式

```ocaml
        let f () = [] in (1::f(), "123"::f())
```

是良类型的：为 `f` 推断出的类型 `unit -> 'a list` 含有可泛化的类型变量 `'a`，于是这个类型泛化成多态的 `forall 'a. unit -> 'a list`（在 Hindley-Milner 系统中，量词常常略去不写）。这个（隐式地）被量化的类型变量 `'a` 可以实例化成 int 或 string，于是 `f` 的不同实例可以用在类型不同的上下文中。

人们早就知道，有了引用单元，let 泛化就不可靠了。例如，要是在表达式

```ocaml
        let r = ref [] in
        r := [1]; "123"::!r
          This expression !r has type int list but is here used with type string list
```

中，为 `r` 推断出的类型从 `'a list ref` 泛化成了 `forall 'a. 'a list ref`，这个表达式就会返回一个既含字符串又含整数的表，让我们能把字符串操作用到整数上，或者反过来。良类型的程序就会“出错”。

为了保证类型系统的可靠性，人们对 let 泛化提出过形形色色的限制。实现得最广的是#emph[值限制]：只有当 let 绑定的右边在语法上具有值的形式时，才泛化为这个绑定推断出的类型。换句话说，只有值才能有多态类型。在我们的例子中，`f` 的 let 绑定（脱糖后为 `let f = fun () -> [] in ...`）把 `f` 绑定到在语法上是函数的东西，也就是一个值。相反，`r` 的绑定的右边 `ref []` 在语法上是一个非值表达式。因此，`r` 的类型不予泛化，`r` 也就不能用在类型不同（`int list ref` 与 `string list ref`）的上下文中。类型检查器拒绝了我们的第二个例子。

值限制的直观意思很清楚。第一个例子即使不用多态，也能通过类型检查，只要先把 `f` 的定义内联到它的两处使用中。这样看来，多态绑定可以视为一种“优化”：`f` 只在定义它的地方检查一次类型，而不必在每处使用的地方都检查一遍。多态类型表明表达式可以内联；有些编译器，例如 MLton，确实把所有多态表达式都内联了，以便编译时不必借助装箱。带效应的表达式（比如 `ref []`）不能在保持动态行为的前提下内联，因为复制它们也就复制了效应，因而是看得出来的。值本身不做任何事（inert），所以复制还是共享可以由编译器自行决定，不影响动态行为。

可惜，在带跨阶段持久性的分阶段演算中，值限制及其变种（比如放宽的值限制）都不足以保证类型的可靠性。我们用一连串的例子演示这种不可靠，最后以一次段错误告终。我们以交互方式展开这些例子：把表达式提交给任意一个较新版本（309 或 BER 002）的 MetaOCaml 解释器的顶层，观察它的回应。在下面的记录中，回应是缩进的。

第一个例子不用分阶段，没有什么争议：

```ocaml
        let f () = ref []
        in f() := [1]; "123"::!(f())
             - : string list = ["123"]
```

这个 let 绑定脱糖后成为 `let f = fun () -> ref [] in ...`，右边在语法上是函数。值限制应当允许泛化；OCaml 和 MetaOCaml 意见一致，都接受这个表达式。缩进的那一行是结果。

要是把整个表达式用 MetaOCaml 的括号括起来呢？一个表达式若是良类型的，它的代码也应当是良类型的。既然我们能手工敲进一个没有类型错误的表达式，也就应当能自动生成这个表达式而没有类型错误。

```ocaml
        let c =
        .<let f () = ref []
          in f() := [1]; "123"::!(f())>.
             val c : ('a, string list) code =
               .<let f_2 = fun () -> (ref ([])) in
                 ((f_2 ()) := [1]); ("123" :: (! (f_2 ())))>.
        .! c;;
             - : string list = ["123"]
```

MetaOCaml 接受了第一个例子加上引用后的表达式。运行这段代码，得到的结果我们已经见过了。

再加一个转义，也就是拼接：`.< let f () = .~(.<ref []>.) in ... >.`，它一步就归约成第二个例子。

```ocaml
        let c =
        .<let f () = .~(.<ref []>.)
          in f() := [1]; "123"::!(f())>.

             val c : ('a, string list) code =
               .<let f_2 = fun () -> (ref ([])) in
                 ((f_2 ()) := [1]); ("123" :: (! (f_2 ())))>.
        .! c;;
             - : string list = ["123"]
```

由于有了拼接，`c` 绑定的右边不再是（当前阶段的）值了，不过对右边求值，产生的是第二个例子的代码值，而它是良类型的。说得更形式一点：尽管有拼接，第二阶段中 `f` 的绑定看上去仍然是函数的绑定。（第二阶段的）值限制应当允许第二阶段的泛化。MetaOCaml 也确实允许。运行代码值 `c` 的结果与运行前面几个例子的结果完全相同。

现在来看最后一个例子，它看上去似乎也能归约成前面那几个。

```ocaml
        let c =
         .<let f () = .~(let x = ref [] in .<x>.)
           in f() := [1]; "123"::!(f())>.

              val c : ('a, string list) code =
                .<let f_2 = fun () -> (* cross-stage persistent value (as id: x) *) in
                  ((f_2 ()) := [1]); ("123" :: (! (f_2 ())))>.
```

MetaOCaml 接受了这个例子；代码值 `c` 中显然含有一个跨阶段持久值。我们在当前阶段创建了一个引用单元，再把这个单元“提升”到将来阶段，让生成的代码原样使用这个值。需要强调，跨阶段持久性在实践中至关重要：没有它，我们就得给标准库的#emph[所有]函数都写一个分阶段的版本。`f` 的 let 绑定在语法上仍然是函数的绑定，因此泛化似乎是正当的。可是一运行生成的代码，就栽了跟头：

```ocaml
        .! c;;
             segmentation fault
```

将来阶段 `f` 绑定的右边在语法上虽然是函数值 `fun () -> csprefval`，这个函数的所有应用却都返回同一个 `csprefval`。因此，这个函数是共享还是深复制，就变得看得出来了——这一行为与为该函数推断出的多态类型不相符。值限制有一个很少有人提起的前提：产生引用单元的唯一途径是对 `ref something` 之类的表达式求值。引用单元类型没有语法上的值。带跨阶段持久性的分阶段却可能破坏这个前提：引用单元仍然是对表达式求值的结果；可是这个结果一旦提升到将来阶段，在语法上看起来就像个值了。

为保证可靠性而限制 let 泛化的问题，人们早就认为已经了结，在分阶段演算中却又重新成了悬案。

本文是与单中杰（Chung-chieh Shan）的合作成果。

=== 版本

当前版本为 2010 年 6 月。

=== 参考文献

前文“生成带多态 let 的代码：值限制、复制与共享之歌”一节 \
在更大的背景下讨论这个问题

Jacques Garrigue: Relaxing the Value Restriction. \
Proc. Int. Symposium on Functional and Logic Programming, Nara, April 2004. Springer-Verlag LNCS 2998, pp. 196--213.（扩展版：RIMS Preprint 1444） \
#link("http://www.math.nagoya-u.ac.jp/~garrigue/papers/morepoly-long.pdf") \
这篇论文对为保证可靠性而限制 let 泛化的各种做法作了很好的综述。

== 跨越生成的绑定子的计算效应

代码生成是让高性能软件可重用的首要途径。我们用一组贴近实际的基准例子——出错的幂函数（faulty power）、守卫插入、循环分块——表明副作用在可组合的代码生成器中是不可或缺的，尤其是那些把开代码移过生成的绑定子的副作用。我们向听众发起挑战：请在你们最喜欢的代码生成框架里实现这些例子。

并非随便什么解法都能接受：我们希望避免摆弄语法树，避免修改甚至查看生成的代码，也避免事后验证。对这些要求的详细解释，见幻灯片的注解。我们的目标是用可组合的组合子来生成代码，这些组合子要能静态地保证结果（即便是中间的、开的结果）是良构的、良类型的。

Template Haskell 离这个目标还很远。MetaOCaml 近一些：不带副作用的生成器满足我们的要求。可惜，这样的生成器实现不了我们的基准例子。没有效应，就做不到 let 插入，也做不到以其他方式把开代码移过生成的绑定子。

诚然，不跨越绑定子的 let 插入可以不用效应来做，这在部分求值中早已为人熟知。代价是生成器得写成 continuation 传递风格或单子风格（这会让算法变得晦涩，也让领域专家更难使用这些生成器）。然而，即便反复做 continuation 传递变换，也没法帮我们把 `let` 插到最近的绑定子之外。我们需要一种新的 CPS 层级。

本文是与单中杰（Chung-chieh Shan）和 Yukiyoshi Kameyama 的合作成果。

=== 版本

当前版本为 2011 年 9 月。

=== 参考文献

前文“细化的环境分类器：用可变单元生成类型安全、作用域安全的代码”一节 \
这个问题的第一个解法

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/talk-problems.pdf")[`talk-problems.pdf`]（172K） \
Computational Effects across Generated Binders. Part 1: Problems and solutions \
在 IFIP WG2.11 会议（2011 年 9 月 5 日，法国波尔多）和 INRIA Paris（2011 年 9 月 9 日）所作报告的幻灯片，附有大量注解

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/talk-problems.ml")[`talk-problems.ml`]（11K） \
各个代码生成基准例子的 MetaOCaml 代码，着重于跨越将来阶段绑定子的效应。代码虽然实现了所有基准例子，却无法保证没有作用域挤出。小小的失误确实会让生成的代码里出现未绑定的变量。

#link("https://okmij.org/ftp/meta-programming/HPC.html#stencil")[Generating optimal stencil code]（已收入本文集的《高性能计算中的程序生成》） \
一个真实的例子：代码生成中的效应跨越了许多绑定子

== 什么是词法作用域，怎样强制保证它

代码生成器中的副作用若不加约束，常常会与生成的绑定子发生不良的相互作用，产生出乎意料地未被绑定的变量，更糟的是，出乎意料地被绑定的变量。文献中和我们自己的经历中，这种作用域不同的变量被混为一谈的意外比比皆是。为了防止这种意外，同时仍然允许任意的副作用把开代码移过生成的绑定子，我们首先为带显式上下文的生成代码定义了词法作用域的概念。我们给每个生成的绑定子附上一个唯一的标签，被绑定变量的每一处使用出现都要拿它来核对。接着，我们引入一个静态类型系统，保证这些核对都会通过。

我们把这个类型系统嵌入了一个 Haskell 库。借助这个 tagless-staged 库，我们第一次实现了跨越任意多个绑定子的、静态安全的 let 插入。

本文是与单中杰（Chung-chieh Shan）和 Yukiyoshi Kameyama 的合作成果。

=== 版本

当前版本为 2011 年 9 月。

=== 参考文献

Chung-chieh Shan: Computational effects across generated binders. Part 2: enforcing lexical scope \
在 IFIP 第 2.11 工作组（程序生成）、INRIA Paris 和康奈尔大学所作的报告，2011

#link("https://okmij.org/ftp/meta-programming/implementations.html#meta-haskell")[Staged Haskell]（已收入本文集的《分阶段程序设计的语言与系统：设计与实现》） \
一个 Haskell 代码生成库，能静态地强制保证将来阶段的词法作用域

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/Unsafe.hs")[`Unsafe.hs`]（19K） \
演示我们的类型系统所静态防止的那些运行时错误。代码表明，作用域正确的 de Bruijn 索引并不能静态地确定词法作用域。

== 带环境分类器、`run` 和跨阶段持久性的二层分阶段演算

演算 $lambda^a_(v 1)$ 是限于两层的 MetaOCaml 的模型。它是一个按值调用的二层 lambda 演算，支持操纵开代码、拼接开代码、运行闭代码，以及跨阶段持久性。这个演算实现了 Taha 和 Nielsen 的“环境分类器”，用来阻止运行开代码的企图。它与 Taha 和 Nielsen 在 POPL 2003 论文中给出的演算只有一点小差别。

这个演算——它的语法、动态语义和静态语义——是用 Twelf 实现的。我们可以输入项，推断它们的类型，查看它们的值。Twelf 代码中有许多示例项，以及类型推断和求值的例子。“Closing the Stage”（PEPM 2008）论文中的所有例子都是用这个实现写的：这个演算就是论文所描述的翻译的源语言。

除了实现这个演算，Twelf 代码还证明了几条元理论性质：任何非值的项都可以分解成一个可能是开的前值（pre-value）和一个可能带绑定的上下文；原始归约保持类型。这些证明极具挑战性：拼接让求值得以在将来阶段的 lambda 之下进行。因此，求值上下文可能跨越任意多个相互依赖的绑定子：变量绑定子中含有分类器，而这些分类器在那里也必须是被绑定的。

=== 版本

当前版本为 1.1，2008 年 4 月。

=== 参考文献

Walid Taha and Michael Florentin Nielsen: Environment Classifiers. POPL2003

#link("https://okmij.org/ftp/meta-programming/closures/lambda-am1.elf")[`lambda-am1.elf`]（34K） \
Twelf 代码 \
代码中有许多对分阶段的项做类型检查和求值的例子

#link("https://okmij.org/ftp/meta-programming/closures/util.elf")[`util.elf`]（\<1K） \
公用的工具：自然数及其加法和相等

== 寻找分阶段演算

我们的主要动机来自程序生成，它被视为高性能计算（参见 SPIRAL）和高可靠嵌入式程序设计（参见 Hume）中最有前途的途径。MetaOCaml 等分阶段的语言是做这种程序生成的一种有吸引力的方式。生成带命令式语句或条件语句、带 import 等声明的代码，或者用到 let 插入，就得要么以 continuation 传递风格（CPS）编程，要么借助效应。CPS 很累赘，对领域专家尤其没有吸引力——就算有单子的 do 记法之类的语法糖也一样。状态或定界控制之类的效应能让生成器模块化，写法也合乎领域专家的习惯，却带来了#emph[作用域挤出]的风险。

下面是旧 MetaOCaml 中由修改状态的效应引起作用域挤出的最简单的例子：

```ocaml
        # let code = let x = ref .<1>. in
                     let _ = .<fun v -> .~(x := .<v>.; .<()>.)>. in
                     !x;;
        val code: ('a, int) code = .<v_1>.
        # .!code;;
        Unbound value v_1
        Exception: Trx.TypeCheckingError.
```

我们竟然构造出了一段代码，其内容就是一个自由变量。对这段代码求值（用 MetaOCaml 的“运行”操作 `.!`），在运行时引发了一个自相矛盾的#emph[类型错误]。类型检查器接受了它本不该接受的 `code`。在实际的带效应的程序生成中，我们见过 let 插入时的无心之失引起的这种作用域挤出。如今还没有哪种分阶段的语言能静态地防止这样的错误。

我们的目标是让程序生成既方便又安全，尤其是静态地防止作用域挤出之类的错误。要为带效应的分阶段代码建立可靠的类型系统，需要一个合适的演算。为了模拟 MetaOCaml 这样的实际分阶段程序设计语言，我们需要一个按值调用的演算，支持拼接开代码、运行闭代码以及跨阶段持久性。模拟效应，尤其是定界 continuation 这样的控制效应，最好用小步操作语义。过去二十来年里，分阶段程序设计的形式演算出了许多。下面举几个例子：

- $lambda^U$：无类型，支持代码的拼接与运行，只支持值的跨阶段持久性（CSP），按名调用，大步语义。
- $lambda^square$、$lambda^(S 4)$：有类型，支持代码的运行，但不支持拼接，没有 CSP。
- $lambda^circle$：有类型，支持代码的拼接，但不支持运行，没有 CSP。
- $lambda^(circle square)$：有类型，支持代码的拼接和有限制的运行，支持变量的 CSP，小步按值调用语义。
- $lambda^a$、$lambda^i_"let"$：有类型，支持代码的拼接与运行，支持表达式的 CSP，大步按名调用语义。

可惜，这些演算没有一个能满足我们的需要。

这个项目的目标是凭借后见之明，让现有的分阶段演算更加统一，各项特性彼此更加正交，从而更便于研究、机械化和扩展（比如加入副作用）。说得更确切些，我们打算：

- 编一份分阶段演算的权威参考，省得在文献里翻来翻去：哪个演算取代了哪个，它们之间如何比较？
- 凭借后见之明，设计一个公共的演算（或一组演算）作为基底，它们至少记号是共通的，“运行”或多态之类的特性可以往上加，也可以拿掉；
- 设计能很好地模拟 MetaOCaml 等实际实现的演算；
- 编一个机械化演算的数据库。

本文是与单中杰（Chung-chieh Shan）和 Yukiyoshi Kameyama 的合作成果。

=== 版本

当前版本为 2007 年 8 月 21 日。

=== 参考文献

IFIP 第 2.11 工作组“程序生成”第五次会议上的讨论。2007 年 8 月 21 日，丹麦 Dragør。

前文“带环境分类器、`run` 和跨阶段持久性的二层分阶段演算”一节 \
这个演算就是我们寻找的结果。它是 MetaOCaml 的一个贴切的模型。

前文“挪动阶段：带定界控制的分阶段”一节 \
一个更简单的演算，没有跨阶段持久性，也没有一等的 `run`。这个演算用起来要容易得多。借助它，我们给分阶段加入了定界控制。所得演算的元理论已完全机械化，进展性和保持性的证明都经过了机器检查。

== 依赖的开项与绑定它们的求值上下文

开项及其绑定上下文应当怎样表示，尤其是在带高阶抽象语法的逻辑框架（LF）中，尤其是在一个绑定可能依赖于另一个绑定的时候？我们在形式化分阶段的小步语义、以便在可靠的类型系统中把分阶段与效应结合起来时，碰到了这个问题。有了分阶段，可约式可能是开的，求值上下文也可能带绑定。

我们的解法以 outside-in 的方式表示上下文，并用依赖类型来描述上下文的绑定结构，以及开项与之相应的结构。我们让 Twelf 相信了：我们那两个函数——把项分解成一个（开的）可约式和它的上下文，以及把开项塞回使它闭合的上下文——都是全函数。这种全性表明，我们的类型恰当地表示了有序的、相互依赖的绑定序列，不论这些绑定是表达式所需要的，还是上下文所提供的。借助这些聚焦函数和拉链（zipping）函数，我们给出了分阶段的第一个小步语义。

尚待解决的挑战是以 inside-out 的方式表示上下文，同时表达出它的绑定结构，尤其是表达出分阶段求值器的 continuation 如何“绑掉”一个较后阶段的变量。

本文是与单中杰（Chung-chieh Shan）的合作成果。

=== 版本

当前版本为 2007 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/open-term-binding-ctx.pdf")[`open-term-binding-ctx.pdf`]（76K） \
对这个问题的说明，用的是 Scheme、MetaOCaml 以及 Taha 和 Nielsen 的分阶段演算 $lambda^a$ 中的一个简单例子。
