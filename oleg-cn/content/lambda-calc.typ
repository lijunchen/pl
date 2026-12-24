#import "../common.typ": *

= Lambda 演算与 lambda 演算器 <oleg-lambda-calc>

#note[原文：#link("https://okmij.org/ftp/Computation/lambda-calc.html")[Lambda Calculus and Lambda Calculators]，作者最后更新于 2026 年 12 月 12 日。原页面是一组短文的合集，各节注明了各自的版本。]

#note[原页面的目录还链接了以下几篇别处的文章：#link("https://okmij.org/ftp/tagless-final/cookbook.html#ski")[lambda to SKI: the first compositional translation]；#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding: Boehm-Berarducci isomorphism of algebraic data types and polymorphic lambda-terms]（已收入本文集）；#link("https://okmij.org/ftp/Computation/simple-encodings.html")[Pairs, sums, etc. in System T/PCF]（已收入本文集的《简单类型编码：把 PCF 看作一种表达力出人意料的程序设计语言》）；#link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#random-term")[Generating interesting lambda-terms]；#link("https://okmij.org/ftp/tagless-final/cookbook.html#dblevels")[Embedding of lambda calculus with De Bruijn levels]；#link("https://okmij.org/ftp/tagless-final/semantics.html")[Reducers and normalizers for the lambda calculus with De Bruijn variables]；#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[A progression of term and type evaluators for the Church- and Curry-style lambda calculi]；#link("https://okmij.org/ftp/formalizations/index.html")[Twelf 中带单子、定界控制等的 lambda 演算]；#link("https://okmij.org/ftp/Prolog/Prolog.html#lambda-calc")[Lambda-calculator and alpha-conversion in pure Prolog]。关于多变元不动点组合子，以及不动点组合子有无穷多个且递归可枚举，见本文集所收的《不动点组合子的多副面孔》；“作为效应的 lambda”见本文集所收的《产生效应》。]

== 更多的前驱：一次表示法的练习

［摘要］ \
从一开始，lambda 演算就用迭代的应用来表示自然数。于是后继多加一次应用，而前驱则去掉一次。实际上，前驱是把一个项“反应用”，这看上去是不可能的，连 Church 都这么认为。Kleene 是斜着看了一眼，才瞥见一种与之相关、前驱更容易写的数的表示法。今天再来看这个老问题，能做些什么？本文找到一些系统的方法，能#emph[推导]出更多的前驱，更小、更快、更锐利，而且一颗牙也不用拔。

Lambda 演算的运作平淡无奇，却是令人愉悦的谜题的不竭源泉。最早的谜题之一就是前驱：把它应用于表示自然数 `n+1` 的项，应当归约为 `n` 的表示。当数 `n` 表示为 `n` 次重复的应用时，前驱就相当于一次反应用，而 lambda 演算并不支持这种操作。正当 Church 快要放弃表达算术的希望时，他的学生 Kleene 去拔智齿，在麻醉之下（至少 Barendregt 是这么说的）预见到了解法。这个拔牙的故事和 Kleene 的前驱已经成了函数式经典的一部分，在教程和教科书中一讲再讲，而且人人都说“非常费解”。我能体会这一点，因为早在 1992 年，我也曾寻找过、并最终找到了另一种前驱。顺便说一句，那一年我也拔了一颗牙。

本文（见下面的参考文献）表明，只要把这个谜题看作改变表示法的问题，越来越多的解法就一目了然：富有洞见，更容易解释，可以写在一行之内，还能推广到数以外的东西。其中甚至有一种反应用。通过参悟下面的公案 (\*)，并沿着随之展开的三条思路走下去，将推导出许多前驱，有些是已知的，大多数是新的，全都是正规形。最后，在第 8 节中，手握地图回顾全程，辨认出其中的母题以及进一步的联系与推广。推导前驱的这套方法确实具有一般性：用它也能为其他数据结构得到小而快的“前驱”，论文的附录 B 就以二叉树为例。着重的是直觉，而不是形式。形式的陈述和正确性证明的概要收在附录 A 中。

下面给出最富洞见的那个前驱的推导。它只需要四行，每一行都不言自明。（请与 Kleene 前驱的典型解释比较一下。）第一行是 Church 数的基本重言式，它很容易被忽视：

```
        c_n == c_n succ c_0               (*)
```

这里 `c_n` 代表 Church 数 `n`，`succ` 是 Church 数上的后继；符号 `==` 表示 β 同余（相等）。(\*) 平凡而显然：数 `n` 就是零的第 `n` 个后继，这基本上就是数的定义。

如果从一而不是从零开始数 `n` 次，就会多走一步：

```
        c_(n+1) == c_n succ c_1           (1)
```

因此，如下定义的项 `succO`

```
        succO := λn. n succ c_1
```

是 Church 数上的一个后继。也就是说，正如 (1) 所示，把它应用于第 `n` 个数，会归约为第 `n+1` 个。

`succO` 项也可以应用于 Church 数以外的东西。例如，容易看出

```
        succO (λfx. c_0) == c_0
```

如果应用后继的结果是零，那么它的参数必定是负一。因此，项 `λfx. c_0` 扮演了 `c_-1` 的角色。

如果按照 (1)，从一开始数 `n` 次得到 `n` 的后继，那么从负一开始数，就得到前驱：

```
        λn. n succO (λfx. c_0)
```

或者，把 `succO`、`c_0` 等缩写展开并正规化：

```
        λn. n (λp. p (λcfx. f (c f x)) (λx.x)) (λfxsz.z)
```

这是 Church 数上的一个新的前驱。它与 Kleene 前驱不同：明显更短，也容易理解得多。或许它也更富洞见。

`succO` 这个名字是有缘由的：`succO` 是一个元循环的后继。可以说，提升后继的阶段，就找到了容纳负一的办法。

=== 版本

当前版本为 2021 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/pred.pdf")[`pred.pdf`]（171K） \
完整的论文，发表于 J. Functional Programming, v30, 2020, e7, pp. 1-13 #link("http://doi.org/10.1017/S095679682000009X")[doi:10.1017/S095679682000009X]

#link("https://okmij.org/ftp/Computation/pred-talk.pdf")[`pred-talk.pdf`]（659K） \
2021 年 5 月 28 日在（爱丁堡大学）LFCS 研讨会上所作报告的幻灯片。报告录像可在 YouTube 上观看。

后文“嵌入 OCaml 的 lambda 演算及其正规化”一节 \
用来测试这些前驱、计算它们的大小、估计性能（以及表示为 Scheme 代码）的正规化器

后文“前驱和列表在简单类型 lambda 演算中不可表示”一节

后文“lambda 演算中的数与列表：P 数”一节 \
数的另一种表示法，其前驱与后继一样简单。

后文“Bluff 组合子”一节

== α 转换是不可避免的

在 lambda 演算的（三种）操作中，α 转换让人觉得很麻烦，无论是编程实现归约，还是手工归约。lambda 子表达式若#emph[遮蔽]了已有的变量，即在局部重新绑定它，就不得不作 α 转换。例如，在 `((\x\y.x y) y)` 中，子表达式 `\y.x y` 遮蔽了（自由）变量 `y`。α 转换给局部绑定的变量改名，消除遮蔽：`(\x\z.x z) y`。人们常说，变量遮蔽使程序更难理解、更容易出错，应当尽可能通过使用不同的变量名来避免。OCaml 和 GHC Haskell 编译器等都把这条建议牢记于心：GHC 有一个专门的编译初始阶段，给程序中的所有变量起唯一的名字。

这就引出一个问题：假设写 lambda 项时特意费心避免变量遮蔽，为约束标识符选用新鲜的（唯一的）名字。那么在对这样的项求值时，还需要 α 转换吗？换句话说，能否在最开始对项作一次 α 转换，让所有的绑定子名字各不相同，然后在余下的求值过程中忘掉 α 转换？α 转换到底有多必要？

给绑定子起唯一的名字之后，在非常多的情形下，α 转换确实不必要了。然而一般来说，它是不可避免的。下面几个例子很微妙，项中绑定子的名字都是唯一的，求值中途却仍然需要作 α 转换。事实上，在有些情形下，这种“动态的”α 转换需要作无限多次。

这个答案也解开了一个由来已久的疑惑：为什么所有形式化的 lambda 演算导论都以类似“设 V 是一个无穷可数的变量名集合”这样的话开头。下面会看到 lambda 演算为什么需要无穷多个名字。出人意料的是，这对实现分阶段的语言有实际的影响。事实上，下面的例子之一，就是仿照在 MetaScheme 的第一个实现中偶然发现的一个 bug 写出来的。

首先回想一下，（闭）lambda 项中的变量扮演的是指针的角色，连接绑定子（lambda）与将来的应用要插入参数的那些位置。因此，名字本身并不重要，重要的只是它们是否相同：`\x.x` 和 `\y.y` 表示同一个恒等函数。形式地说，lambda 项之间的同一以及其他关系，都是在模 α 转换（即约束标识符的改名）的意义下理解的。

α 转换不只是形式化的产物：求值过程中可能真的必须作 α 转换。考虑下面的 β 归约：

```
        (\x\y.x y) y  --> \y. y y  -- Wrong!
        (\x\z.x z) y  --> \z. y z
        (\x\u.x u) y  --> \u. y u
```

要归约的这几个项都是等价的，只在一个约束变量的名字上有区别。后两个归约结果也是等价的：都是 `y` 的 η 扩展形式。但第一个归约破坏了等价性。因此它是不允许的。项 `(\x\y.x y) y` 必须先作 α 转换，比如说变成 `(\x\z.x z) y`，然后才能进行 β 归约。另一方面，α 转换让人觉得与 β 归约颇为相似：两者都要遍历一个 lambda 抽象的体，寻找某个特定的变量并替换它。在 β 归约之前还得先作一次复杂度大致相同的 α 转换，这看上去既麻烦又不优雅。

在上面这个以及许多其他情形中，如果一开始就给约束变量起唯一的名字，α 转换是可以避免的。但并非所有情形都如此。无论变量一开始怎样命名，求值过程中都可能出现遮蔽。把一个项代换进它自身时就会发生这种情况：

```
        (\y. y y) (\z.\x. z x)
        -->  (\z.\x. z x) (\z.\x. z x)
        -->  (\x. (\z.\x. z x) x)
```

要再往下进行，α 转换是不可避免的。

事实上，可能需要作无限多次 α 转换，例如在归约下面这个项时：

```
        (\y.y s y) (\t\z\x. z (t x) z)
        --> (\t\z\x. z (t x) z) s (\t\z\x. z (t x) z)
        --> (\z\x. z (s x) z) (\t\z\x. z (t x) z)
        --> \x. (\t\z\x. z (t x) z) (s x) (\t\z\x. z (t x) z)
        --> {alpha-conversion is necessary}
        --> \x. (\t\z\x1. z (t x1) z) (s x) (\t\z\x. z (t x) z)
        --> \x. (\z\x1. z (s x x1) z) (\t\z\x. z (t x) z)
        --> \x. \x1. (\t\z\x. z (t x) z) (s x x1) (\t\z\x. z (t x) z)
        --> {another alpha-conversion is necessary, renaming x to something that
             is different from x and x1}
        --> \x. \x1. (\t\z\x2. z (t x2) z) (s x x1) (\t\z\x. z (t x) z)
        --> ...
```

到目前为止，这些例子都依赖于自应用，并且是用无类型 lambda 演算写的。人们也许想知道，在排除了自应用的简单类型 lambda 演算中，能否摆脱 α 转换。不能。即使在这里，也可能需要作次数不定的 α 转换，请看下面这个用到 Church 数 2 的例子：

```ocaml
        fun t -> (fun y -> y (y t)) (fun u z x -> u x z);;
    ->
        fun t -> (fun u z x -> u x z) (fun z x -> t x z)
    ->
        fun t -> (fun z x -> (fun z x -> t x z) x z)
```

这个例子是用 OCaml 记法写的，以便复核它是简单类型的。

因此，无论有类型还是无类型，α 改名的步骤都可能必须在求值过程中作任意多次，因而可能需要取之不尽的新鲜名字。例如，在实现分阶段的语言时，这一点要记在心上。

=== 版本

当前版本为 2016 年 7 月。

== Lambda 演算中的数与列表：P 数

本文在纯的无类型 lambda 演算中推导出一个项，它能#emph[高效地]计算两个 Church 数的对称差。文中引入另一种数，即所谓 P 数，它更便于作算术，还说明了 P 数与列表折叠之间的联系。

P 数在函数世界里相当于列表：P 数上的增一、#emph[减一]和判零操作都只需常数时间，就像列表上的 `cons`、`car` 和 `null?` 一样。

Peter G. Hancock 注意到，P 数与 Gödel 的递归子 `R` 关系密切。

Paul Brauner 指出，P 数早在 1988 年就由 Michel Parigot 引入了，动机不同，而且是在有类型的设定下。从那以后，人们就称它们为“Parigot 整数”。Paul Brauner 还指出了得到 P 数的又一条途径：从模演绎（deduction modulo）中整数的定义出发。

Andrew Hodges 在《艾伦·图灵传：如谜的解谜者》（Alan Turing: The Enigma）中写道：“但其下潜藏着 Gödel 用过的同一个有力的思想：数与数上的运算之间并无本质的区别。”于是，lambda 演算与图灵机是对偶的：在（通用）图灵机中，一个整数编码一个运算。在 lambda 演算中，一个运算编码一个整数。

=== 版本

当前版本为 1.5，2010 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/LC_Pnum.lhs")[`LC_Pnum.lhs`]（已收入本文集的《P 数、对称差与列表折叠》）（13K） \
文章本身。它同时也是完整的文学式 Haskell 代码，定义了这些数和对称差，演示了它们的用法，并比较了 Church 数和 P 数。 \
本文最初以“Symmetric difference in LC, P-numerals, and fold”为题，于 2002 年 8 月 30 日（星期五）01:49:31 发布在 comp.lang.functional 上

Michel Parigot: Programming with proofs: A second order type theory \
LNCS 300, pp. 145-159, 1988

Peter G. Hancock: The AMEN combinators and their reduction. \
组合完备的算术运算，以及完全建立在加法、乘法、乘幂和零之上的算术表达式的重写演算。

== 对任一与对所有

把 Church 数与 P 数对照，正好可以展示“对任一”（for-any）与“对所有”（for-all）的区别。借助 lambda 演算，能对#emph[任一]个 Church 数证明命题“前驱是后继的左逆”为真，却无法对#emph[所有]的数证明它。然而对于 P 数，能在 lambda 演算内部对所有的数证明这个命题。换句话说，与 Church 数截然不同，对于 P 数，复合 `pred . succ` 正规化为恒等函数。

用 Haskell lambda 演算器的记法，Church 数、后继和前驱定义如下：

```haskell
        c1 = f ^ x ^ f # x                    -- Church 数 1
        succ = n ^ f ^ x ^ f # (n # f # x)
        pred = n ^ f ^ x ^ n # (g ^ h ^ h # (g # f)) # (y ^ x) # (y ^ y)
```

以 `c1` 为例，请看下面的交互记录：应用后继，然后应用前驱，再检查最后的结果与原来的数 `c1` βη 等价。

```
        *LC_Pnum> eval (succ # c1)
        (\f. (\x. f (f x)))
        *LC_Pnum> eval (pred # (succ # c1))
        (\f. f)
        *LC_Pnum> eval (pred # (succ # c1)) == eval c1
        True
```

对#emph[任一]个具体的数，这些操作都能做。然而，要证明对#emph[所有]的数，先取后继再取前驱都是恒等，就卡住了。定义前驱与后继的复合并把它正规化，是很容易的：

```
        *LC_Pnum> let predsucc_c = n ^ pred # (succ # n)
        *LC_Pnum> eval predsucc_c
        (\n. (\f. (\x. n (\g. (\h. h (g f))) (\y. x) f)))
```

可惜，正规化的结果看上去完全不像恒等函数。这就必须使用 lambda 演算之外的归纳原理。下面是归纳步：

```
        *LC_Pnum> eval (predsucc_c # (succ # n))
        (\f. (\x. f (n (\g. (\h. h (g f))) (\y. x) f)))
        *LC_Pnum> eval (succ # (predsucc_c # n))
        (\f. (\x. f (n (\g. (\h. h (g f))) (\y. x) f)))
        *LC_Pnum> eval (succ # (predsucc_c # n)) == eval (predsucc_c # (succ # n))
        True
```

这让人想起 Robinson 算术，即 Q，它基本上就是去掉了归纳模式的 Peano 算术。在 Q 中可以证明任何两个具体自然数的加法是可交换的，却不能证明加法对所有自然数都可交换。

现在来看 P 数，其后继和前驱如下：

```haskell
        p0 = c0                         -- 与 Church 0 相同
        succp = n ^ f ^ x ^ f # n # (n # f # x)
        predp = n ^ n # combK # combI
        p1 = succp # p0
```

（`predp` 中的 `I` 组合子 `combI` 可以换成任何东西。更恰当的做法是用 -1。）和前面一样，对一个具体的数（这里是 `p1`）检查前驱是后继的左逆：

```
        *LC_Pnum> eval p1 -- The P-numeral 1
        (\f. f (\f. (\x. x)))
        *LC_Pnum> eval (succp # p1)
        (\f. (\x. f (\f. f (\f. (\x. x))) (f (\f. (\x. x)) x)))
        *LC_Pnum> eval (predp # (succp # p1))
        (\f. f (\f. (\x. x)))
        *LC_Pnum> eval (predp # (succp # p1)) == eval p1
        True
```

同样可以证明，对任一个数 `pn`，`(predp # (succp # pn))` 与 `pn` βη 等价。#footnote[译注　原文此处误作 `(predp # (succp # p1))`。] 现在在 lambda 演算内部证明一个更强的断言：对所有的数，前驱都是后继的左逆。先定义 `predp` 与 `succp` 的复合：

```haskell
        predsucc = n ^ predp # (succp # n)
```

并把它正规化

```
        *LC_Pnum> eval predsucc
        (\n. n)
```

得到的在语法上就是恒等函数。因此，谓词 `predsucc n == n` #emph[一致地]成立，也就是说，对所有的 `n` 都成立。

虽然“对任一”与“对所有”的区分是直觉主义的标志，但 Whitehead 和 Russell 在写《数学原理》时就已经意识到了它。他们坚持为“任一”和“所有”使用不同的记法（尽管承认这两个概念在他们的理论中是等价的）［第 1 章，第 18 页，“Ambiguous assertion and the real variable”一段］。

本文是由 Benedikt Ahrens 的一个问题引发的。

=== 版本

当前版本为 1.5，2010 年 11 月。

=== 参考文献

前面“lambda 演算中的数与列表：P 数”一节

== Bluff 组合子

纯无类型 lambda 演算中的 Bluff 组合子问题是 Mayer Goldberg 在 20 世纪 90 年代提出的：

设 `c_i` 表示数 i 的 Church 数。要求设计两个项 `beq` 和 `bluff`，使得下列归约成立：

```
        beq c_i c_j     ==> \x\y.x (that is, boolean 'true')
                            iff i == j
                        ==> \x\y.y (that is, boolean 'false') otherwise

        beq bluff c_i   ==> \x\y.x (that is, boolean 'true') for all i
        beq c_i bluff   ==> \x\y.x (that is, boolean 'true') for all i
        beq bluff bluff ==> \x\y.y (that is, boolean 'false')
```

换句话说，`beq` 应当充当 Church 数上的相等。bluff 组合子应当与任何数 `beq` 相等。然而，这个组合子不应当与它自身相等。问题的要害在于把#emph[任一个] Church 数与某个别的项区分开来。

=== 版本

当前版本为 1.2，2002 年 10 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/bluff.lhs")[`bluff.lhs`]（已收入本文集的《Bluff 组合子的一个解法》）（6K） \
完整的代码，给出这个问题的一个解法。其他解法见下面这篇文章。

Mayer Goldberg and Mads Torgersen: Circumventing Church Numerals \
Nordic Journal of Computing, v9, January 2002, pp. 1-12.

== 归约环的老谜题

这个谜题我曾经“解决”过，最近又偶然重温了一遍。我是在 USENET 新闻组（一个最早的社交网络——取这个词真正的、未被扭曲的意思）`comp.lang.functional` 上 2002 年 12 月 6 日的一个讨论串中碰到它的，那个讨论串的标题是“Simple but perplexing lambda calc question”。实际上，我看到的是那个讨论串的末尾，其中部分地引用了别人对原帖的部分引用，带有问题陈述的一个片段：找出三个 lambda 项 `A`、`B` 和 `C`，使得

```
        A <--> B --> C
```

其中箭头表示单步归约。不清楚它们是 β 归约还是也包括 η 归约，是不是弱归约（即不在 lambda 之下进行），是否应当遵循某个特定的策略（例如正规序），也不清楚是否允许所标示的归约之外的归约。我在回帖中试图证明，在最严格的意义下，即箭头是强归约，并且没有别的归约，这个问题无解。回头看那封帖子，我似乎并没有错。不过，我当时没有意识到可能的选择是多种多样的，其中有些选择有很漂亮的解。

总之，这是一族有共同主题的谜题：项 `A` 和 `B` 一步就能相互归约。人们难免会想到著名的 Ω 项

```
        (\x. x x) (\x. x x)
```

它一步就归约为它自身。不过在这个问题中，归约环的长度是二。延长归约链的一种办法是在某处插入恒等 `I`（即 `\x.x`）或一个 η 扩展。于是有了第一批解法。

设 δ 为自应用：项 `\x. x x`。那么

```
        δ (I δ) <--> (I δ) (I δ) --> (I δ) δ
```

`B` 只有两个可约式。正规序（即最左的）归约在 `A` 与 `B` 之间来回摆动；最右的归约把 `B` 变成 `C`。缺点是：严格地说，`A` 有不止一个可约式，而且 `C` 还能进一步归约。这是否符合原来的问题陈述，我不知道。似乎没有哪个解法能同时免于这两个缺点。

可以把 `A` 和 `B` 交换：

```
        (I δ) (I δ) <--> δ (I δ) --> δ δ
```

和前面一样，正规序归约使 `A` 和 `B` 相互转换；应用序归约（即先归约参数）把 `B` 变成 `C`。虽然 `C`，即 Ω，在技术上还能进一步归约，但它只归约为它自身：可以说，它是终点。这或许是最接近问题本意的解法之一。

另一批解法处理的是弱归约：lambda 之下的可约式保持原样。设 D 为 `\x. I (x x)`，它是弱正规形。那么

```
        D D   <--> I (D D) --> I (I (D D))
```

这里，项 `A`，即 `D D`，只有一个弱归约（只有一个不在 lambda 之内的可约式）。`B` 有两个弱可约式。按名调用的归约使 `A` 和 `B` 交替出现；从 `B` 出发的按值调用归约得到 `C`（以及后续的项）。

下面是一个用到 η 归约的版本#footnote[译注　下式最后一项的括号在原文中就不配对。]：设 D 为 `\x.x(\y.x y)`。

```
        D D <--> D (\y. D y) --> (\y. D y) ((\y'. ((\y. D y)) y')
```

设 D 为 `\x. x (I x)`，它仍是弱正规形。那么

```
        (\x. I) (D D) <--> (\x. I) (D (I D)) --> I
```

现在，是按值调用的归约使 `A` 和 `B` 相互转换。从 `B` 出发的按名调用归约得到项 `I`，它再也没有任何归约。可惜，`A` 有两个可约式。这个解法或许也接近问题的本意。

还有一批解法来自构造任意长度归约环的另一种方式。下面是长度为 2 的环。设 `E` 为 `\x. x x x`，`F` 为 `\y. E`。那么

```
        F F F <--> E F
```

这个循环的序列可以与前面的解法结合起来。

经验多了是否会让人更明智，尚有争议，但它确实让人注意到更多的东西。

== 各种奇妙的等式

本节收集一些特定 lambda 项的奇妙性质。其中一些性质，本站曾用来证明定理或解谜题。本节中，`c_i` 表示整数 `i` 的 Church 数，`true` 代表项 `\x\y.x`，`false` 代表 `\x\y.y`。符号 `==>` 表示一步或多步归约。

`c_i (\x.false) false ==> false` \
Church 数的这一性质帮助解决了 bluff 组合子问题。

`c_i combI ==> combI` \
其中 `combI` 是恒等组合子 `\x.x`。因此，恒等组合子是任何 Church 数的不动点。

`c_i c_j c_k ==> c_n`，其中 `n=k^(j^i)` \
运算符 `(^)` 表示乘幂。这一性质是说，把一个 Church 数应用于另外两个 Church 数，结果本身也是一个 Church 数，对应于乘幂后的整数。

`c_1 === combI`，`true === K`，`c_0 === false` \
平凡的陈述：`c_1` 就是恒等组合子，`true` 就是 `K`（又名 const）组合子。在 lambda 演算中，数 `0` 与布尔值 `false` 是同一个东西，就像在 C、Perl 和其他程序设计语言中一样。

`c_i (\y.x) u ==> x`，`c_0 (\y.x) u ==> u, i>0` \
这一性质给出了一个简单的检验，可以把 `c_0` 与任何其他 Church 数区分开来。

`cons a x (cons b y) ==> a b y x` \
其中 `cons` 是 `\x\y\p.p x y`。

=== 版本

当前版本为 1.2，2002 年 12 月 24 日。

== Lambda 演算中的 `switch`

来实现 `switch` 组合子：具有如下归约规则的 lambda 项。

```
        switch 0 -> id
        switch n test1 stmt1 test2 stmt2 ... test_n stmt_n default
          -> stmt_i    for the first i such that test_i -> true
          -> default   otherwise
```

这里 `n` 是一个 Church 数，`test_i` 是 Church 布尔值，`stmt_i` 和 `default` 是任意的项。另外施加一条约束：避免使用一般递归。

例如，假定 `c2` 代表 Church 数 2，依此类推，`true`、`false` 和 `zerop` 是含义显而易见的组合子，那么

```
        ((switch c2) true  x true y z)               ; reduces to: x
        ((switch c2) false x true y z)               ; reduces to: y
        ((switch c3) false x false y (zerop c1) z h) ; reduces to: h
```

=== 版本

当前版本为 1.1，2003 年 3 月 25 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/LC_switch.lhs")[`LC_switch.lhs`]（已收入本文集的《lambda 演算中的 switch：用迭代代替递归》）（4K） \
完整的代码，附有解释和例子 \
这段代码最初发布在 2003 年 3 月 25 日（星期二）14:13:34 -0800 comp.lang.functional 上的帖子“Re: Lambda Calculus Question”中

== Lambda 演算中的负数、减法和除法

本文实现非负整数和负整数上的基本算术运算：比较、加法、减法、乘法和除法。整数及其上的运算都表示为纯无类型 lambda 演算中的项。仅有的构造块是标识符、抽象和应用。不使用常量，也不使用 δ 规则。归约只遵循人们熟悉的 β 代换和 η 规则。文中还有定义 Church 数前驱的两种方法。有意思的是，这些算术运算都不涉及 Y 组合子；连除法也不需要 Y。

加法、乘法、平方和乘幂在 lambda 演算中很容易表达。它们的“反运算”，即减法、除法、求平方根和求离散对数，有两种方法来求。反运算相当有挑战性。一种方法基于不动点，较为优雅，但相当不实用。与之对偶的方法依靠计数，得到的项虽然杂乱，却是构造性的、有用的。

=== 版本

当前版本为 1.2，2002 年 7 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/lambda-calc-div-neg.txt")[`lambda-calc-div-neg.txt`]（已收入本文集的《lambda 演算中的负数、减法、除法与对数》）（15K） \
文章本身。它最初以“Negativism and division in lambda-calculus”为题，于 2001 年 5 月 13 日（星期日）23:12:25 GMT 发布在新闻组 comp.lang.functional 上

#link("https://okmij.org/ftp/Computation/lambda-arithm-neg.scm")[`lambda-arithm-neg.scm`]（14K） \
负数与整数上的四则运算 \
在 lambda 演算中定义并测试正负整数上全部四则运算的源代码。这段代码要用 Scheme 实用 lambda 演算器来求值。

#link("https://okmij.org/ftp/Haskell/LC_neg.lhs")[`LC_neg.lhs`]（已收入本文集的《整数的四则运算：用 Haskell 演算器推导负数、减法与除法》）（17K） \
负数与整数上的四则运算［Haskell 版本］

#link("https://okmij.org/ftp/Computation/lambda-calc-opposites.txt")[`lambda-calc-opposites.txt`]（已收入本文集的《lambda 演算中的负数、减法、除法与对数》）（4K） \
文章“Subtraction, division, logarithms and other opposites in Lambda calculus”，于 2001 年 5 月 29 日（星期二）20:58:02 -0700 发布在 comp.lang.functional 上

#link("https://okmij.org/ftp/Computation/lambda-arithm-div-term.scm")[`lambda-arithm-div-term.scm`]（8K） \
除法的 lambda 项 \
实现两个带符号整数（同样表示为 lambda 项）除法的、不加修饰的 lambda 项。文章详细解释了这个除法项是怎样推导出来的。

== 基本的 lambda 演算项

基本 lambda 项的定义：Church 数、组合子、布尔值等等。这些是运行更高级的例子所需的基本 lambda 演算项。这些项给出了两个版本，分别采用 Scheme 演算器和 Haskell 演算器的记法。

=== 版本

当前版本为 1.3，2002 年 8 月 18 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lambda-arithm-basic.scm")[`lambda-arithm-basic.scm`]（4K） \
Scheme 演算器版本

#link("https://okmij.org/ftp/Haskell/LC_basic.lhs")[`LC_basic.lhs`]（已收入本文集的《基本的 lambda 演算算术》）（4K） \
Haskell 演算器版本：定义这些项并展示其用法的文学式 Haskell 代码

== 前驱和列表在简单类型 lambda 演算中不可表示

Church 编码的数的前驱，或者更一般地，带 `car` 和 `cdr` 操作的列表的编码，在简单类型 lambda 演算中都是不可能的。Henk Barendregt 的“The impact of the lambda-calculus in logic and computer science”（The Bulletin of Symbolic Logic, v3, N2, June 1997）第 186 页有这样一段话：

#quote(block: true)[即便是前驱这样简单的函数，其 lambda 可定义性也一度是个悬而未决的问题。以我们今天的知识，很容易这样来解释。虽然 lambda 演算是作为一个无类型的理论构想出来的，但可类型化的项更符合直觉。加法和乘法这两个函数可以由可类型化的项定义，而［101］和［108］刻画了（简单）类型 lambda 演算中 lambda 可定义的函数，前驱并不在其中［Kleene 拔掉四颗智齿的故事从略……］ \
（文献 108 是 R. Statman: The typed lambda calculus is not elementary recursive. Theoretical Comp. Sci., vol 9 (1979), pp. 73-81.）]

列表是数的推广：`cons` 是后继，`append` 是加法，`tail`（又名 `cdr`）是前驱。由此可知，列表无法在简单类型 lambda 演算中编码。

要编码这两种操作，需要归纳类型（一般地说是递归类型），或者带多态的 System F。第一种方法最为常见。事实上，人们熟悉的列表定义

```haskell
        data List a = Nil | Cons a (List a)
```

给出一个（同构）递归数据类型（在 Haskell 中是这样。在 ML 中，它是归纳数据类型）。

列表也可以在 System F 中表示。事实上，并不需要完整的 System F（其中类型重建是不可判定的），只需要 Hindley-Milner 系统的高秩类型扩展，它只要求少量的类型标注，就能推断出所有其他项的类型。Haskell 和 OCaml 都支持这种扩展。借助这种扩展，可以用列表的折叠来表示列表，如下面的代码所示。较少为人所知的是，这种表示是忠实的：所有的列表操作都能实现，包括 `tail`、`drop`，甚至 `zip`。

=== 参考文献

#link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds: A library of fold transformers (streams)]（已收入本文集的《流与增量处理》）

#link("https://okmij.org/ftp/Computation/list-representations.txt")[`list-representations.txt`]（已收入本文集的《列表的种种表示及其类型》）（9K） \
详细讨论 Haskell 中列表的各种表示及其类型问题 \
这封邮件最初以“Re: Lists vs. Monads”为题，于 2005 年 7 月 21 日（星期四）19:30:38 -0700 (PDT) 发布在 Haskell-Cafe 邮件列表上

== 嵌入 OCaml 的 lambda 演算及其正规化

这里把 lambda 演算嵌入 OCaml，并实现了正规化。这种嵌入实用、方便，无需预处理器。嵌入的项可以有多种解释器，其中之一是正规化器，它的做法实际上相当于正规序归约，产生 β 正规的项。确切地说，它结合了 normalization by evaluation 与延迟代换来得到正规形，不过始终与正规序归约的步骤紧密对应，因而能准确地统计归约的步数。

源演算是纯的无类型 lambda 演算，以 tagless-final 风格、用高阶抽象语法嵌入 OCaml。开项要包裹在 lambda 中来表示；由于正规化也在 lambda 之下进行，这其实并不构成限制。

这个 lambda 演算是纯的，没有常量，也没有原语操作（应用除外）。不过，由于嵌入在 OCaml 中，可以用 OCaml 的 let 绑定给项起方便的名字，并通过名字引用项。下面是几个例子：

```ocaml
        let id = lam "x" (fun x -> x)
```

lambda 抽象的体是一个 OCaml 函数。因此，OCaml 变量原封不动地充当 lambda 演算变量。构造子 `lam` 的第一个参数是一个字符串，即美化打印该项时给约束变量起的名字。OCaml 的中缀运算符 `@@` 是低优先级的 OCaml 应用，有了它，写恒等项就不必加括号：

```ocaml
        let id = lam "x" @@ fun x -> x
```

可以把 `@@` 读作传统记法中的“点”。lambda 演算的应用用左结合的中缀运算符“斜杠”表示。

```ocaml
        let cmp = lam "f" @@ fun f -> lam "g" @@ fun g -> lam "x" @@ fun x -> f / (g / x)
        let delta = lam "x" (fun x -> x / x)
        let omega = delta / delta
        let fix   = lam "f" @@ fun f -> delta / (lam"u" @@ fun u -> f / (u / u))
```

一个嵌入的 lambda 演算项可以有许多种解释：美化打印，转换为 Scheme 表达式以便在 Scheme 中求值，度量大小，正规化，包括在正规化的同时计数正规序归约的步数。很容易扩展这个正规化器，让它同时产生归约轨迹。美化打印器力求聪明，尽可能保留用户给定的变量名（只在即将发生冲突时，才通过在变量名后附加一个整数计数器来改名）。

例如，

```ocaml
        lam "x" @@ fun x -> lam "y" @@ fun y -> fst / (pair / x / y)
```

经六步归约，正规化为等于 `lam "x" @@ fun x -> lam "y" @@ fun y -> x` 的项。可以手工正规化来核对这个步数。

=== 版本

当前版本为 2019 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/pred.ml")[`pred.ml`]（32K） \
正规化器、美化打印器和其他解释器的完整 OCaml 代码。代码包含非常多的测试，以及一个更大的应用：数和树上的前驱。

== Haskell 实用 lambda 演算器

这个演算器实现了一种看来既高效又优雅的正规序归约算法。它与 yacc 所用的算法几乎相同，只有一个关键区别。这个演算器还以一种更函数式的方法来实现 β 代换的卫生性，即只在绝对必要之处给标识符染色。说这种方法“更函数式”，是因为它不需要全局计数器，也不需要让颜料桶贯穿整个过程。演算器与 Haskell 集成在一起，项可以存放在变量中，组合起来轻松直观。

传统的正规序归约配方里有一句令人不快的话：“一直煮到熟为止”。照这句话，就必须记录归约的尝试，算法也就成了丑陋的迭代。本文的办法看来既高效又优雅，可以用直观的重写规则来实现。演算器像 yacc 一样有一个栈，通过一系列 `shift` 和 `reduce` 步骤来工作。与 yacc 唯一的重大区别在于，lambda 演算器在成功的 reduce 步骤之后会“重新分析”结果。这个“语法分析器”（lambda 演算器）的源语言与目标语言是同一个；因此，这个语法分析器确实可以应用于它自身。

语法分析栈可以隐式化。那样的话，这个算法就可以用于 Twelf 中有类型 lambda 项的正规化。

下面的例子表明，lambda 演算成了嵌入 Haskell 的一门领域特定语言：

```haskell
        > c0 = f ^ x ^ x                -- Church 数 0
        > succ = c ^ f ^ x ^ f # (c # f # x)            -- 后继

        > c1 = eval $ succ # c0   -- 预先求值其他的数
        > c2 = eval $ succ # c1
        > c3 = eval $ succ # c2
        > c4 = eval $ succ # c3
```

把项存放在 Haskell 变量中并预先求值（即正规化），确实很方便。它们确实是项。随时可以让解释器显示一个项。例如，`show c4` 得到 `(\f. (\x. f (f (f (f x)))))`。

```haskell
        let mul = a ^ b ^ f ^ a # (b # f)                 -- 乘法
        eval $ mul # c1 ---> (\b. b), the identity function
        eval $ mul # c0 ---> (\b. (\f. (\x. x))), which is "const 0"
```

这些是代数结果：任何数乘以零总是得零。由此可见，lambda 演算能用于定理证明，即使是全称量化的公式。

这个演算器实现了 Fairbairn 博士的建议，限制打印出的项的深度。这样，某些发散的项（所谓尾发散的项）也可以求值并打印：

```
        Lambda_calc> let y_comb = f^((p^p#p) # (c ^ f#(c#c))) in eval $ y_comb#c
            c (c (c (c (c (c (c (c (c (c (...))))))))))
```

lambda 演算与 Haskell 配合得如此之好，真令人惊叹。

演算器的一个单子版本可以显示归约步骤的轨迹。

=== 版本

当前版本为 2.3，2005 年 5 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Lambda_calc.lhs")[`Lambda_calc.lhs`]（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》）（23K） \
演算器的完整文学式 Haskell 代码 \
代码中还包括一些便利函数，用来列出项的自由变量，以及在模 α 改名的意义下比较两个项。后一个函数在内置的回归测试中大量使用。要运行这些测试，对 `all_tests` 求值即可。 \
这段代码最初发布在 2002 年 4 月 28 日（星期日）14:11:59 -0700 Haskell 邮件列表上的帖子“ANN: Normal-order evaluation as bottom-up parsing”中。

前面“基本的 lambda 演算项”一节

Reynald Affeldt. Abstract machines for functional languages. A Survey \
这份综述描述了 SECD、Krivine、CAM 和 ZAM 机器及其若干变体。顺便说一句，`Lambda_calc.lhs` 与 Krivine、SECD 或其他机器似乎没有多少共同之处。`Lambda_calc.lhs`#footnote[译注　原网页此处和下一句中的文件名都被排版成了斜体标记（`Lambda<em>calc.lhs`），现按本意恢复。] 的机器有栈，却没有环境的概念。这反映了一个更大的区别：在 `Lambda_calc.lhs` 中，变量“没有意义”。对这台机器来说，lambda 项的正规化是一种纯语法的变换，类似于普通的语法分析器把 `(((a+b)))` 变换为 `a+b`。

== Scheme 实用 lambda 演算器

下面的代码实现了无类型 lambda 演算的一个正规序解释器。这个解释器允许给项定义“快捷方式”。快捷方式不是一等的，也不改变 lambda 演算的语义。但它们使复杂的项更容易定义和应用。

代码中还包括几个便利工具：跟踪所有的归约、在模 α 改名的意义下比较两个项，等等。

=== 版本

当前版本为 1.1，2001 年 3 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/index.html#lambda-calc")[A practical lambda-calculator in Scheme]（已收入本文集的《Scheme 杂集》）

前面“基本的 lambda 演算项”一节

== 写成 CPS 风格 R5RS 宏的 lambda 演算器

无类型 lambda 演算的另一个正规序解释器，实现为一个 syntax-rules 宏。演算器的源语言和对象语言都是普通的 Scheme 项。演算器所处理的 lambda 抽象就是 Scheme 中普通的 lambda 形式：

```scheme
        (?lc-calc
         ((lambda (x) (x x)) (lambda (y) (y z))) ; 要归约的项
         (??!lambda (result) (display '(??! result)))
        )
```

展开为 `(display '(z z))`。那个古怪的 `??!lambda` 是一个宏 lambda，即（元）演算器的抽象。

演算器对普通的 Scheme 项做正规化。结果可以在带常量的按值调用 lambda 演算（即 Scheme）中编译和求值。因此，这个 lambda 演算器起着部分求值器的作用。

=== 版本

当前版本为 2001 年 12 月 16 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[Lambda-calculator as a R5RS macro]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

== 写成简短的直接风格 R5RS 宏的 lambda 演算器

无类型 lambda 演算的又一个正规序解释器，实现为一个#emph[直接风格]的 syntax-rules 宏。这个实现是最短、最快的。它不直接作 α 改名，也不直接作代换。一切都与正规化融为一体，一切都推迟到尽可能晚的时刻。演算器的源语言和对象语言都是普通的 Scheme 项。演算器所处理的 lambda 抽象就是 Scheme 中普通的 lambda 形式：

```scheme
        (((NORM ((lambda (c)     ; succ
                    (lambda (f) (lambda (x) (f ((c f) x)))))
                 (lambda (f) f)  ; c1
                ))
          (lambda (u) (+ 1 u))) 0)
```

对 lambda 项 `succ` 应用于 `c1`（Church 数 1）的结果作正规化。得到的结果是一个 Scheme 过程，然后把它应用于 Scheme 值 `(lambda (u) (+ 1 u))` 和 `0`，得到 2，可见正规化的结果是 Church 数 2。

演算器对普通的 Scheme 项做正规化。结果可以在带常量的按值调用 lambda 演算（即 Scheme）中编译和求值。因此，这个 lambda 演算器起着部分求值器的作用。

=== 版本

当前版本为 2004 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[Lambda-calculator as a R5RS macro]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

== 三行的类型层按值调用 lambda 演算器

这是#emph[类型层]的解释器，所解释的是带布尔值、自然数和分情形判别的按值调用 lambda 演算，项就是 Haskell 类型。用函数依赖作类型层的归约是众所周知的。此前缺少的是对带命名参数的抽象和闭包的编码。

解释器的核心确实只有三行：

```haskell
        instance                                   E (F x)           (F x)
        instance (E y y', A (F x) y' r)         => E ((F x) :< y)    r
        instance (E (x :< y) r', E (r' :< z) r) => E ((x :< y) :< z) r
```

第一行说抽象求值为它自身，第二行执行可约式，第三行递归地寻找可约式。抽象的表示从 `S` 组合子的表达式中一目了然，它同样只需三行：

```haskell
        instance A (F CombS)     f (F (CombS,f))
        instance A (F (CombS,f)) g (F (CombS,f,g))
        instance E (f :< x :< (g :< x)) r => A (F (CombS,f,g)) x r
```

类型类 `A f x r` 的实例定义了把 `f` 应用于 `x` 的结果 `r`。最后一行就是人们熟悉的 `S` 的 lambda 表达式，用的也是熟悉的变量名 `f`、`g` 和 `x`。另外两行构建闭包“记录”。闭包转换确实是其中的诀窍。第二个诀窍是利用实例选择机制。类型检查器选中一个类型类实例时，会把它实例化，对实例头部的类型变量作代换。于是，类型检查器完成了代换这一基本操作，而代换正是 β 归约的基础。难怪这个 lambda 演算器如此简单。

应用序不动点组合子的编码更简单：

```haskell
        data Rec l
        instance E (l :< (F (Rec l)) :< x) r => A (F (Rec l)) x r
```

它表达的是把应用 `(fix l) x` 归约为 `l (fix l) x`。文章给出了使用不动点组合子的几个例子，例如计算 Fibonacci 数。顺便说一句，Haskell 的类型系统加上 undecidable instances 扩展，确实是图灵完备的；要证明这一点，这段代码看来最短。

这个类型层 lambda 演算器虽然平凡，却具有预期的性质，例如能处理闭包和高阶函数。它使用命名的函数参数，而不是 de Bruijn 索引，并且基于显式代换。适当的 α 转换同样交给 Haskell 类型检查器去做。

=== 版本

当前版本为 1.1，2006 年 9 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TypeLC.lhs")[`TypeLC.lhs`]（已收入本文集的《可计算的类型（一）：有类型的 lambda 与类型闭包》）（9K） \
完整的文学式 Haskell 代码，附有解释和测试，包括 Fibonacci、S 和 K 组合子以及组合子算术 \
这段代码最初发布在 2006 年 9 月 14 日（星期四）19:07:29 -0700 (PDT) Haskell 邮件列表上的帖子“On computable types. I. Typed lambda and type closures”中。

#link("https://okmij.org/ftp/Haskell/dependent-types.html#computable-types")[Applications of computable types]（已收入本文集的《近似的依赖类型程序设计》）
