#import "../common.typ": *

= Prolog 与逻辑程序设计 <oleg-prolog>

#note[原文：#link("https://okmij.org/ftp/Prolog/")[Prolog and Logic Programming]，作者最后更新于 2026 年 2 月 2 日。]

- #link("https://okmij.org/ftp/Prolog/#pure-arithm")[纯的、声明式的、构造性的全模式算术关系]
- #link("https://okmij.org/ftp/Prolog/#FSM-minimization")[有限自动机的最小化]
- #link("https://okmij.org/ftp/Prolog/#Soutei")[Soutei，一个基于逻辑的信任管理系统]
- #link("https://okmij.org/ftp/Prolog/#impure")[超出纯 Prolog：威力与危险]
- #link("https://okmij.org/ftp/Prolog/#exceptions")[逻辑程序设计中的异常]
- #link("https://okmij.org/ftp/kakuritu/logic-programming.html#vs-prolog")[重新思考 Prolog]
- #link("https://okmij.org/ftp/Scheme/misc.html#sokuza-kanren")[尝尝逻辑程序设计的滋味]：把 Kanren 提炼到最简单的地步
- #link("https://okmij.org/ftp/kakuritu/logic-programming.html")[Hansei 中的逻辑程序设计]
- #link("https://okmij.org/ftp/Prolog/#pure-leanTAP")[用纯 Prolog 写的 leanTAP 定理证明器]
- #link("https://okmij.org/ftp/Prolog/#leanTAP")[用 Kanren 写的 leanTAP 定理证明器]
- #link("https://okmij.org/ftp/formalizations/inductive-definitions.html#enkitei-prolog")[ENKITEI：带归纳定义的自然演绎的交互式证明系统]
- #link("https://okmij.org/ftp/Prolog/#lambda-calc")[纯 Prolog 中的 lambda 演算器与 α 转换]
- #link("https://okmij.org/ftp/Computation/monads.html#LogicT")[带剪枝和 `bagofN` 的公平回溯单子] \
  解“传教士与食人族”问题，用极小极大搜索和启发式方法下井字棋
- #link("https://okmij.org/ftp/Algorithms.html#mr-s-p")[表示关于知识的知识]：“S 先生和 P 先生”谜题
- #link("https://okmij.org/ftp/Prolog/Lines-of-Fire.html")[解 Ecco 博士的谜题“火力线”]
- #link("https://okmij.org/ftp/Prolog/#knights")[骑士巡游]
- #link("https://okmij.org/ftp/Prolog/#queens")[N 皇后问题]

== 纯的、声明式的、构造性的全模式算术关系

我们给出一些#emph[可判定的]逻辑程序，在#emph[无界的]自然数域上做加法、乘法、带余除法、乘方和带余对数运算。我们的谓词表示#emph[关系]，不带任何模式限制或模式标注。无论是用 Prolog 常用的、类似深度优先搜索（DFS）的 SLD 归结策略，还是把 DFS 改进一下，采用交错搜索，它们都完全可判定。我们证明，只要所给的参数不共享逻辑变量，我们的算术目标的求值就一定终止。再者，一个目标的解集（可能是无穷的）所指称的恰好就是相应的数学关系。（对于不带交错的 SLD，遇到某些无穷解集时，可能只覆盖关系定义域的一半。）我们分别为自然数的一进制表示（用作说明）和二进制表示定义谓词，并证明这些谓词的终止性和完备性。我们的谓词用纯 Prolog 写成，不用截断 `!`、`var/1` 或其他非逻辑操作符。我们的方法既纯又极其简单，因而还可以在 Haskell 类型类之类的其他逻辑系统中声明算术。

举个例子，我们的 `mul(X,Y,Z)` 可以用来把 `X` 和 `Y` 两数相乘，也可以用来找出 `Z` 的所有因子分解，或检查整除性。这个谓词还可以生成所有满足乘法关系的三元组。给定被除数和商，谓词 `div/4` 能找出所有可能的除数，哪怕除不尽也行。用 `log/4` 可以乘方，求离散对数，或开方。

为了证明我们的谓词的可判定性、正确性和其他性质，我们为正规逻辑程序发展了一种新语义——解集。与占主导地位的模型论语义不同，我们的语义是操作的、证明论的。它比部分轨迹语义更为抽象。

我们要强调论文的两个前提。首先，写出适用于所有模式的算术关系，乍看起来似乎很简单。譬如，对 `add` 谓词，用 `var/1` 判定哪些参数已经实例化，再视情况做加法、做减法或生成数就是了。可是 `var/1` 并不是逻辑谓词，而且一般说来也不可靠。在论文中，我们特意声明不用 `var/1`、否定或其他这类（反射）设施。我们有意把自己限制在 Horn 子句上，别的一概不用。定理证明器和约束求解器当然有很精巧的过程来求解算术约束。据我所知，凡是这样的过程，我们都必须知道所有变量在什么地方。可是在论文中，我们偏偏不知道。目标的哪些参数是变量，哪些参数里含有变量，我们一无所知，也无从辨别。我们摒弃一切内涵分析，就是想看看单靠“纯逻辑”能做多少事。

另一个自加的限制是采用 SLD 归结及其简单的变种——这些方法已有广泛的实现，也相当高效。说我们故意把自己逼进了死角，完全不为过。另一方面，坚持纯粹，力求简单，尽管做起来很难，却往往能带来深刻而普遍的洞见。

Presburger 算术能判定其范围内的任意公式，我们则#emph[只能]完全判定#emph[基本谓词]——加法、乘法等等，#emph[不能]判定它们的合取，或它们同等式的合取。借助基本谓词的合取，可以表达任意的丢番图方程，而丢番图方程一般是不可判定的。从技术上说，一个基本目标成功之后，它的参数就有可能共享逻辑变量。因而，我们的许多终止性定理到了合取中的第二个目标就不再适用。对于目标的参数共享逻辑变量而导致的发散，采用制表（tabling）似乎能避免其中一些情形，或许还能避免许多乃至全部。考察 XSB 系统的求值策略是今后的工作。今后还要考察有原则地引入否定的种种办法，例如 lambda-Prolog 的做法。

做这个项目本来是为了长见识，没指望它派上用场。颇出乎我们意料的是，在 Curry 上所做的类似工作竟然很实用，已经成为用 Haskell 写的一个 Curry 实现的一部分。

与 William E. Byrd、Daniel P. Friedman 和单中杰（Chung-chieh Shan）的合作研究。

=== 版本

当前版本为 2008 年 1 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/Arithm/arithm.pdf")[`arithm.pdf`]（209K） \
Pure, Declarative, and Constructive Arithmetic Relations (Declarative Pearl) \
在第九届函数式与逻辑程序设计国际研讨会 FLOPS 2008 上报告的论文。会议于 2008 年 4 月 14 至 16 日在日本伊势举行。论文发表于 Springer 的 Lecture Notes in Computer Science 4989/2008，第 64–80 页。#link("http://doi.org/10.1007/978-3-540-78969-7_7")[doi:10.1007/978-3-540-78969-7_7]

#link("https://okmij.org/ftp/Prolog/Arithm/unary.prl")[`unary.prl`]（9K） \
热身：一步步写出一进制数的加法和乘法

#link("https://okmij.org/ftp/Prolog/Arithm/pure-bin-arithm.prl")[`pure-bin-arithm.prl`]（41K） \
注释详尽的源代码，附终止性证明

#link("https://okmij.org/ftp/Prolog/Arithm/DefinitionTree.hs")[`DefinitionTree.hs`]（14K） \
定义树，一种用来对正规逻辑程序的求值进行推理的模型 \
这个文件是一个用 Haskell 写的功能完备的 Prolog 解释器。它最突出的特点是没有生成名字的效应。求值策略再也不必操心新鲜名字的生成，因而更容易推理。

== Soutei，一个基于逻辑的信任管理系统

我们描述用于分布式系统访问控制的信任管理系统 Soutei 的设计和实现。Soutei 是 Binder 的一种方言。Soutei 的策略和凭证用一种基于逻辑的声明式安全语言写成，因而构成了分布式逻辑程序。Soutei 的策略模块化、简洁且易读，支持策略验证。尽管语言很简单，却能表达基于角色和基于属性的访问控制表，以及有条件的委托。

我们描述 Soutei 在实际的发布—订阅式 Web 服务中的部署。这个服务的管理是分布式的，分区进行。我们特别强调一个常被忽略的方面：对创建资源以及创建相应的策略这两件事本身，也要授权。

Soutei 把 Binder 从研究原型带到了现实世界。要支持大规模的、真正分布式的策略，须对 Binder 作出不小的改动，特别是加上模式限制和采用目标驱动的自顶向下求值。为了使我们的求值器更加健壮，我们描述了一种公平且终止的回溯算法。

与 Andrew Pimlott 的合作研究。

=== 版本

当前版本为 2006 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/Soutei.pdf")[`Soutei.pdf`]（405K） \
Soutei, a logic-based trust-management system (system description) \
在第八届函数式与逻辑程序设计国际研讨会 FLOPS 2006 上报告的论文。会议于 2006 年 4 月 24 至 26 日在日本富士裾野举行。论文发表于 Springer 的 Lecture Notes in Computer Science 3945/2006，第 130–145 页。#link("http://doi.org/10.1007/11737414")[doi:10.1007/11737414]

#link("https://okmij.org/ftp/Prolog/soutei-1.tar.gz")[`soutei-1.tar.gz`]（61K） \
Soutei 的第一个实现，用 Scheme 写成。它把 Soutei 的断言编译成 Kanren 代码。代码依赖于 Bigloo 特有的模块系统和内建的语法分析器与词法分析器，可以用 Bigloo v2.4 编译。里面有许多内建的测试。 \
这份源代码放在这里只供参考，已经不用了。目前的第 2 版实现是用 Haskell 写的，以这份代码为蓝本。

#link("http://soutei.sourceforge.net/") \
Soutei 2.1 版：Haskell 库和几个示例应用程序

== 超出纯 Prolog：威力与危险

一阶 Horn 子句逻辑常被称为纯 Prolog。否定即失败、`copy_term/2`、截断（cut）和 `var/1` 是“非纯的”、逻辑之外的特性。每一种特性都能使逻辑程序更有表达力——也都可能使它#emph[不合逻辑]。非纯特性每用一次，都得说明理由，否则我们的程序算出来的可能是胡说八道。这里我们汇集了几种让人难以舍弃非纯特性的用法，也举些例子说明，写出不可靠的程序，竟能容易到让人难堪的地步。程序员得掂量一下，非纯特性多给的这份威力，是否值得为确保使用安全而多费那份心。

截断 `!/0` 在逻辑程序中很常见。Lee Naish 曾论证说，少了截断或类似的承诺选择操作符，就写不出任何大型的实用逻辑程序。已有严格的证明表明，少了否定和剪枝，#emph[许多]简单的 Datalog 查询在多项式时间和空间内就回答不了。要用 ML 式的模式匹配写出确定性计算，截断或否定尤其有用。要往表里添一个元素，除非表里已经有它了——这件事用纯 Prolog 来写#emph[相当]困难。朴素的程序

```prolog
insert(X,L,L) :- member(X,L).
insert(X,L,[X|L]).
```

既能推出目标 `insert(1,[1,2],[1,2])`，也能推出我们不想要的目标 `insert(1,[1,2],[1,1,2])`，后者的结果表里有重复的元素。

非纯特性的威力是有相当大的代价的。要看出程序算的是什么、算得有没有道理，变得困难了。简单的最小模型语义或不动点语义不再适用。非纯特性要是用得不当，逻辑程序就可能给出错误结果。上面列出的特性里没有哪一个“稍微纯一些”。单用否定、单用 `copy_term/2`、单用截断，都能表达出 `var/1`，而后者的不可靠性一望便知。我们用极简单的例子来说明这种危险，往往一行就够了。危险虽是众所周知，还是值得再说一遍。为免把模拟出来的 `var/1` 和同名的内建谓词混淆，我们给前者起名叫 `vr/1`。

=== `var/1` 的危险

提醒一下，如果 `Term` 是个自由变量，目标 `var(Term)` 就成功。这个变量#emph[仍旧未绑定]。要利用 Prolog 高效的原生算术来实现 `sum(X,Y,Z)` 之类的关系（用 `X+Y=Z` 把任意实例化的参数关联起来），谓词 `var/1` 是不可少的。

可惜，有了 `var/1`，要写出给错误结果的程序也就很容易了。

```prolog
vr(X) :- var(X).
foo(X) :- vr(X), X=1.
```

（为了统一起见，我们用 `vr/1` 这个名字，在这里把它定义为内建的 `var/1` 的别名。）

我们先问，有没有一个 `X` 的值，能让我们从当前的规则和事实数据库中推出 `foo(X)`？Prolog 系统回答有，还给出了这样一个值，1：

```
?- foo(X).
X = 1
Yes
```

然而，要是我们试着验证这个回答，看看由现有的知识能否真的推出 `foo(1)`，得到的却是：

```
?- foo(1).
No
```

有了 `var/1`，逻辑程序设计就成了在不一致的逻辑里做程序设计。一般说来，什么结果都信不得了。

=== 否定即失败的危险

Prolog 内建的否定谓词 `\+/1` 和 `var/1` 一样危险。的确，用否定只消一行就能表达 `var/1`：

```prolog
vr(X) :- \+ \+ (X=0), \+ \+ (X=1).
```

只有未绑定的变量才能先后在两次尝试中分别与两个不同的原子（例如 0 和 1）合一。双重否定正是个征兆。对 `?-vr(X).` 求值会成功，答案是 `X=_G180`（变量 `X` 仍未绑定）。目标 `vr(0)`、`vr(1)`、`vr(2)`、`vr([0])` 和 `vr([X|Y])` 却一概失败。

在上面的例子里，不可靠的原因很明显：被否定的目标 `\+ (X=0)` 中的 `X=0` 绑定了一个已有的自由变量。这叫作“搁浅”（floundering）。有些 Prolog 系统遇到这种情形，会在运行时发出警告或报错（搁浅是无法静态判定的）。这里的测试都用 SWI Prolog 做，它对搁浅毫无察觉。

=== `copy_term/2` 的危险

用 Prolog 实现 lambda 演算，有一种众所周知的漂亮写法，靠的就是 `copy_term/2`。也正因如此，反对 `copy_term/2` 的人最少。可惜，用 `copy_term/2` 也能表达 `var/1`——也只消一行：

```prolog
vr(X) :- copy_term(X,0), copy_term(X,1).
```

=== 截断的危险

最后，#emph[单靠]截断也能表达 `var/1`：

```prolog
noteq(X,X) :- !, fail.
noteq(_,_).
vr(X) :- (noteq(X,0), !, fail); (noteq(X,1), !, fail); true.
```

=== 参考文献

Lee Naish: Pruning in logic programming \
1995 年 6 月 13 至 16 日在日本举行的逻辑程序设计国际会议上的一份高级教程。

Lee Naish 指出了一点，很少有人提到：没有剪枝（用否定、截断或承诺选择操作符来做），大型逻辑程序会因为耗尽空间而变得不切实用。剪枝去掉选择点，让垃圾收集器得以回收栈帧和变量。论文第 4 节描述了软截断、否定乃至 `once` 要在什么条件下才可靠。实质上这是一个基性（groundness）条件：对一个被否定或被剪枝的目标求值时，不得实例化求值之前就已存在的任何自由变量。可惜，要静态地保证这个条件成立是不可判定的。

Fosca Giannotti, Dino Pedreschi, Carlo Zaniolo: Declarative Semantics of Pruning Operators in Logic Programming \
Methods of Logic in Computer Science, v1 (1994), pp. 61-76. \
第 1 节对选择操作符作了清晰的介绍。

Fosca Giannotti, Dino Pedreschi, Carlo Zaniolo: Semantics and Expressive Power of Nondeterministic Constructs in Deductive Databases \
Journal of Computer and System Sciences, V62, N1 (2001), pp. 15-42. \
这篇论文证明，要表达 PTIME 查询，非确定性选择操作符是不可少的。

Alberto Momigliano: Elimination of Negation in a Logical Framework \
Ph.D. Thesis. CMU-CS-00-175, December 15, 2000.

#quote(block: true)[“尽管 Horn 逻辑有其局限，仍可证明它和其他任何程序设计语言有相同的计算能力［Apt90］。再者，Horn 逻辑还有很好的模型论性质，即最小模型性质。很自然地，可以把最小模型看作程序的声明式含义，或预期的解释。因此有人主张，我们应当满足于 Horn 逻辑了，它看来是一种完备且效率相当不错的计算逻辑。然而，在一种缺少（显式的）析取和否定的语言里，连最容易的逻辑问题都这么难表达，许多人一直对此不满。”]

== 纯 Prolog 中的 lambda 演算器与 α 转换

用 Prolog 实现 lambda 演算，既能很好地说明纯 Prolog 的威力和不便，也能说明逻辑变量与 lambda 演算中变量的异同。乍看之下，这两种变量似乎是一样的。变量是#emph[项的占位符]，一个有名字的洞。项中变量的一次出现标出了一个位置，日后可以在那里插入另一个项。一旦由变量标出的洞填上了，变量就消失了，在那个位置就不能再做代换了。以上的描述既适用于逻辑变量，也适用于 lambda 演算的变量，由此就有了用 Prolog 实现按值调用或按名调用的 lambda 演算的漂亮写法。我们用 `E1 * E2` 表示应用，用 `X->E` 表示抽象，在体 `E` 中“绑定”变量 `X`。这里 `X` 应当是个自由的逻辑变量。下面是写 `eval(E,R)` 的第一次尝试，它把表达式 `E` 和它的归约结果关联起来。

```prolog
eval(E1*E2, R)   :- eval(E1, (X->Body)), eval(E2,E2R), X=E2R, eval(Body,R).
eval(E,E).
```

关系 `eval(E,R)` 实现的是按值调用求值。先把应用的参数 `E2` 归约，再把结果代入抽象的体。代换是在把“由 lambda 绑定的”变量 `X` 与参数的值合一时完成的：`X=E2R`。那一刻，抽象的体 `Body` 中所有出现的 `X` 都换成了 `E2R`。由于我们用逻辑变量充当 lambda 演算的变量，Prolog 内建的代换机制就替我们做了 lambda 演算的代换：这就是 normalization by evaluation。

虽说我们的 `eval/2` 在很多简单情形下管用——譬如 `eval((F->F*1)*(X->X), R)` 会把 `R` 和 1 合一——代码却有毛病。对 `eval((X->X) * (X->X), R)` 求值得出的结果是错的。合一可靠的 Prolog 系统没法把第一个抽象的体中的 `X` 换成 `X->X`，因为 `X=X->X` 这个合一通不过出现检查。许多 Prolog 系统省略了出现检查，代换倒是成功了。可惜，得到的是项 `X->X`，其中的 `X` 已不再是#emph[自由的]逻辑变量。我们再也不能靠把 `X` 和任意项合一来应用 `X->X` 了。Prolog 项 `X->Body` 中的 `X` 要不是自由变量，这个项就不表示 lambda 抽象。哪怕用户很小心，给不同的绑定变量用了不同的逻辑变量，也无济于事。求值过程中一旦应用非线性的 lambda 抽象，也就是绑定变量在体中出现多次的抽象，这个性质就保不住了。例如，`(F->F*(F * 1))*(X->X)` 中的第一次应用给出 `(X->X)*(X->1)`#footnote[译注　原文如此。把 `X->X` 代入 `F*(F * 1)` 中两个 `F` 的位置，所得的项应为 `(X->X)*((X->X)*1)`。]，两个不同的绑定变量竟由同一个逻辑变量表示。再求值下去就走样了。每次代换之前，我们都得把所有的绑定变量改名，使它们各有唯一的名字。我们需要显式的 α 转换！

Prolog 确实有个内建谓词 `copy_term/2`，能复制一个项，同时把所有已有的自由逻辑变量换成新鲜的变量。正确的求值关系是：

```prolog
eval(E1*E2, R) :- eval(E1, E1R), eval(E2,E2R), copy_term(E1R,(E2R->Body)),
                  eval(Body,R).
eval(E,E).
```

这下，`eval((F->F*(F * 1))*(X->X),R)`，甚至 `eval((F-> (F * F) * (F * 1)) * (X -> X), R)` 都成功了，把 `R` 和 1 合一。再者，

```prolog
Mul   = (C1->C2->F-> C1 * (C2 * F)),
Two   = (F->X-> F * (F * X)),
Succ  = (N->F->X-> N * F * (F * X)),
Three = (Succ * Two),
eval(Mul * Two * Three * s * z,R).
```

也成功了，得到 `R = s* (s* (s* (s* (s* (s*z)))))`。

可是 `copy_term/2` 是非纯的，很容易导致不可靠。我们能证明在 lambda 演算器里这样用 `copy_term/2` 是可靠的吗？更好的是，能不能在纯 Prolog 里，在 Horn 子句逻辑里，实现这个求值关系呢？

在 α 转换所需的限度内，我们的确能模拟 `copy_term/2`。想法是遍历一个项，用形如 `v(unique_counter)` 的基项实例化自由变量，始终保持这样一个不变式：不同的变量换成不同的项。遇到 `X->Body`，我们就试着用基项 `v(unique_counter)` 实例化 `X`。`X` 很可能已不是自由变量了，遍历走到这里之前它就已经被绑定了。尽管如此，我们所要的不变式仍然成立。我们在遍历环境里把 `v(counter)` 和一个新鲜逻辑变量 `Xnew` 关联起来，再遍历 `Body`，把 `v(counter)` 换成与之关联的 `Xnew`。遍历结束时得到 `BodyNew`，于是重建抽象 `Xnew->BodyNew`。现在可以确信 `Xnew` 既自由又唯一了。下面的纯 Prolog 代码实现了这个想法。目标 `alpha_convert(E,R)` 对输入的 lambda 项 `E` 做 α 转换，把结果和 `R` 合一。真正干活的是 `alpha_convert(Cin,Cout,Env,E,ER)`，其中 `Cin` 和 `Cout` 是构造形如 `v(unique_counter)` 的项所用的计数器，`Env` 则是把 `v(counter)` 和 `Xnew` 关联起来的遍历环境。如果我们的 lambda 演算含有常量，就要求它们形如 `c(constant_term)`。此外，我们假定原来的项 `E` 是闭的，这样就能从空环境开始遍历。这个限制很容易去掉。唯一编号用的计数器采用一进制数码 `[]`、`[u]`、`[u,u]` 等。

```prolog
unlt([],[u|_]). unlt([u|T1],[u|T2]) :- unlt(T1,T2).
uneq(U1,U2) :- unlt(U1,U2); unlt(U2,U1).

alpha_convert(E,R) :- alpha_convert([],_,[],E,R).

alpha_convert(Cin,Cout,Env,E1*E2,E1R*E2R) :-
   alpha_convert(Cin,C,Env,E1,E1R), alpha_convert(C,Cout,Env,E2,E2R).
alpha_convert(Cin,Cout,Env,X->Body,Xnew->BodyNew) :-
   C=[u|Cin], X = v(C1), (C1 = Cin; unlt(C1,C)),
   alpha_convert(C,Cout,[(X,Xnew)|Env],Body,BodyNew).
alpha_convert(Cin,Cin,[(v(C),Xnew)|_],v(C),Xnew).
alpha_convert(Cin,Cin,[(v(C1),_)|T],v(C),R) :-
   uneq(C1,C), alpha_convert(Cin,Cin,T,v(C),R).
alpha_convert(Cin,Cin,_,c(T),c(T)).
```

这里 `unlt(U1,U2)` 是一进制数上的小于关系，`uneq/2` 是一进制数的不相等关系。对 `alpha_convert((X -> (X->X) * (X->X) * X), R)` 求值，会把 `R` 和 `_G275-> (_G295->_G295)* (_G309->_G309)*_G275` 合一，正合我们心意。于是可以用纯 Prolog 这样写 lambda 演算器：

```prolog
eval(E1*E2, R) :- alpha_convert(E1*E2,E1C*E2C),
                   eval(E1C,X->Body), eval(E2C,E2R), X=E2R, eval(Body,R).
eval(E,E).
```

和先前一样，目标 `eval((F->F*(F * c(1)))*(X->X),R)` 成功，把 `R` 和 `c(1)` 合一。乘法那个例子也行，只要记得把所有的常量都包在 `c(...)` 里。

== 逻辑程序设计中的异常

我们描述逻辑程序设计中两种不同的异常处理方式：引发异常时截去选择点，或是把选择点保留下来。ISO Prolog 规定的是前一种行为。我们为后一种做法辩护，它还给了我们生成器。保留选择点也使得处理异常的代价更小。我们给出在 Kanren 和 Hansei 中保留选择点的异常的实现。

逻辑程序天生就有一种异常：`fail`。合取中一个目标的失败，会终止对这个合取的进一步求值。析取则扮演了异常处理的角色，捕获失败，调用第二个析取支来“处理”它。

光有失败这一种异常是不够的。成功还伴着当前的代换，里面有逻辑变量的绑定。失败既不带任何信息，也不分种类。成功有种种不同的样子，失败只有一种。我们往往希望失败能告诉我们点什么，处理失败时也能有所区别。语法分析就是一例。它是逻辑程序设计最早的应用，至今仍是最有说服力的应用之一。语法分析的结果若只有干巴巴一个 `NO`，一点忙都帮不上，实在让人恼火，输入很长时尤其如此。应当说清楚错在哪里，准确指出出错的位置。再者，有些语法分析的失败是暂时的，意味着该换一种分析办法试试。另一些分析错误（譬如词法分析错误）就该当作确定无疑的错误，立即报告给用户。再举一例，碰到未定义的谓词，应当同其他失败区别对待。处理的办法是设法找到缺失的谓词（譬如找找拼法相近的谓词，试着装入一个外部库，等等），而非启动回溯。出于这些原因，Prolog 系统很早就各有各的异常处理办法。ISO Prolog 把这些做法编成了规范，给出 `catch/3` 和 `throw/1` 两个谓词。以下是它们的规约（引自 SWI Prolog 文档）：

`catch(:Goal, +Catcher, :Recover)`

#quote(block: true)[“如果执行 `Goal` 时没有引发异常，行为就和 `call/1` 一样。若在执行 `Goal` 期间用 `throw/1` 引发了异常，而在所有 `Catcher` 能和 `throw/1` 的参数合一的目标中，`Goal` 是最内层的那一个，就截去 `Goal` 产生的所有选择点。系统保留抛出的异常项，回溯到 `catch/3` 的开头，像 `call/1` 那样调用 `Recover`。通过 `catch/3` 调用一个目标的开销和 `call/1` 相差无几。从异常中恢复就慢得多了，尤其是异常项很大的时候，因为得复制它。”]

`throw(+Exception)`

#quote(block: true)[“引发一个异常。系统在所有祖先调用中寻找最内层的、`Catcher` 参数能和 `Exception` 合一的 `catch/3` 调用。ISO 要求 `throw/1` 复制一份 `Exception`，沿栈向上找到一个 `catch/3` 调用，回溯，试着把 `Exception` 的副本和 `Catcher` 合一。”]

我们特别要强调的是，引发异常之后选择点就丢掉了。在下面的例子里，异常截去了 `X=4` 这个选择：

```
?- catch((X=1;X=2;throw(3);X=4),Z,true).
X = 1 ;
X = 2 ;
Z = 3.
```

Kanren 实现了 `catch/3` 和 `throw/1` 这两个谓词，接口和 ISO Prolog 一样。不过，引发异常时并不丢弃选择点。因此，异常项无须复制，从异常中恢复的代价也很小。举个例子。

```scheme
(run #f (q)
  (fresh (y)
    (catch
      (fresh (x)
        (conde
         (succeed (== x 1))
         (succeed (== x 2))
         (succeed (== x 3) (throw `(e1 5)))
         (succeed (== x 4) (throw `(e1 15)))
         (succeed (== x 5)))
       (== q `(no-exc ,x)))
     `(e1 ,y)
     (== q `(caught 1 ,y)))))
```

这段代码产生下面的结果。可见，处理完异常之后，还能回溯到引发异常的目标内的其他选择点：

```
((no-exc 1)
 (no-exc 2)
 (caught 1 5)
 (caught 1 15)
 (no-exc 5))
```

非确定性程序中处理异常的这两种方式，用 Haskell 的话说最清楚了：把 `ListT` 之类的非确定性单子变换器同 `Either err` 之类的异常单子变换器复合，有两种不同的次序。（这里只是拿表来举例。严格说来，`ListT` 并不完全是个单子变换器。）用 `ListT` 变换异常单子，得到类型 `Either err [a]`。这个类型表示，要么有一个表 `Right [a]`，列出 `a` 类型的值有哪些可选，要么有一个确定的异常 `Left err`。这个单子描述的正是 ISO Prolog 的异常处理。另一个办法是用 `Either err` 变换表单子，得到类型 `[Either err a]`，表示一个可供选择的结果的表，里面可以是成功的计算 `Right a`，可以是异常 `Left err`，也可以两者兼有。Kanren 实现了一个特定的非确定性单子 `LogicT`。用 `Either err` 变换它是很直接的。

Hansei 是嵌入 OCaml 的领域专用概率程序设计语言，也可以看作一个逻辑程序设计系统。OCaml 有原生的异常，Hansei 也就有。与 Kanren 不同，Hansei 用定界 continuation 库直接实现非确定性。Hansei 支持两种异常处理方式，既可以截去选择点，也可以保留它们。直接风格的实现让这个差别一目了然，归根到底只看异常处理器 `try` 和“非确定性 handler”`reify0` 的动态作用域的相对位置。如果 `reify0` 落在 `try` 的动态作用域里，选择点就被截去了。如果异常还没到达 `reify0` 就被捕获和处理了，选择点就保留下来。（Hansei 中不同的异常对选择点可以有不同的行为。）下面举个例子。

```ocaml
open ProbM
open Ptypes
exception E of int

let model () =
 let i = geometric 0.4 in
 if i = 3 || i = 4 then raise (E (100 + i)) else i
(* val model : unit -> int = <fun> *)
```

下面的例子 `t1` 和 `t2` 先做推断。由于几何分布是无穷的，遍及整个自然数域，我们不得不限制在这个模型上做精确推断的深度（见 `reify_part` 的第一个参数）。推断一旦深入到足以触发异常的地步，就中止了。（函数 `reify_part` 是把 `reify0` 和一个遍历具体化出来的树、收集结果的函数复合而成的。我们可以把异常处理插进 `reify_part` 里去，以便保留引发异常之前收集到的值。）

```ocaml
type ('a,'b) either = Left of 'a | Right of 'b;;

let t1 = try Right (reify_part (Some 2) model)
         with E x -> Left x
(* Right [(0.4, 0); (0.24, 1)] *)

let t2 = try Right (reify_part (Some 10) model)
         with E x -> Left x
(* Left 103 *)
```

另一个办法是在把非确定性计算具体化之前捕获异常。这一来，所有的选择点都保留下来了。

```ocaml
let t3 = reify_part (Some 10) (fun () -> try model () with E x -> x)
(*
 val t3 :types.prob * int) list =
   [(0.4, 0);  (0.24, 1);  (0.144, 2); (0.031, 5);  (0.019, 6);
    (0.01, 7); (0.007, 8); (0.004, 9); (0.086, 103); (0.052, 104)]
*)
```

=== 版本

当前版本为 1.0，2011 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/exceptions.scm")[`exceptions.scm`]（7K） \
Kanren 中异常的实现和测试用例

#link("https://okmij.org/ftp/kakuritu/logic-programming.html")[Logic programming in Hansei]

== 用纯 Prolog 写的 leanTAP 定理证明器

#emph[leanTAP]（Beckert 与 Posegga，1995）是一个简单、优美而高效的定理证明器，适用于完整的经典一阶谓词逻辑。证明器基于语义树（semantic tableaux）。

在发表的 leanTAP 代码里，证明器和转换到否定范式（NNF）的转换器几乎每个子句里都有截断。再者，证明器和 NNF 转换器都依赖 `copy_term/2`。截断和 `copy_term/2` 都是逻辑之外的特性，都可能导致不可靠，写定理证明器时这尤其让人担心。我们总希望能对自己的代码有把握。于是就有了这么个问题：怎么用纯 Prolog，用 Horn 子句逻辑，重写 leanTAP？所附的代码解决了这个问题。

最难的部分是模拟实例化全称量化公式 `all(X,Fml)` 时用到的 `copy_term/2`。leanTAP 用自由的逻辑变量来表示逻辑公式中的变量，譬如上面的 `X`。实例化公式时，这个逻辑变量就被绑定了，不能再绑定一次。要能多次实例化这个全称量化公式，我们就得克隆出一份 `all(Xnew,FmlNew)`，其中 `Xnew` 是个新鲜的逻辑变量。所附代码里的谓词 `split_inst/3` 设法用纯 Prolog 做到了这一点。确定性的目标 `split_inst(F,F1,F2)` 把 `F1` 和 `F2` 分别与输入公式 `F` 的两个副本合一。遍历 `F` 时，我们用形如 `w(Xnew1,Xnew2)` 的项实例化逻辑变量，项里含有两个新鲜变量。这样就能把 `F` 里#emph[原来是]自由变量的东西和非变量的项区别开了。那个变量虽已不再自由，它所绑定的项里却有两个自由变量 `Xnew1` 和 `Xnew2`。遍历公式时去掉 `w(,)` 这层包装，便得到公式的两个副本，各有各的自由变量，彼此独立。下面是对一个克隆目标求值的例子。

```
?- split_inst(all(X,all(Y,[p,X,Y,X])),R1,R2).
X = w(_G319, _G322)
Y = w(_G328, _G331)
R1 = all(_G319, all(_G328, [p, _G319, _G328, _G319]))
R2 = all(_G322, all(_G331, [p, _G322, _G331, _G322]))
```

Skolem 化器也用了类似的诀窍来取得公式中的自由变量表。遍历到 `all(X,F)` 之类的绑定子时，我们用一个特制的“加引号”的项 `w1(Xnew)` 来实例化 `X`。有了引号，原来的自由变量就能辨认出来。遍历并重建项时，去掉引号，就恢复了自由变量。

我们的代码假定原公式中的各个绑定变量用互不相同的逻辑变量表示。与 lambda 演算器的情形不同，这个不变式在化为 NNF 和证明搜索的过程中都能保持。我们的逻辑是一阶的，所以只能用项实例化变量，不能用公式，而只有公式才可能含有绑定形式。

=== 版本

当前版本为 1.2，2008 年 10 月 31 日。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/leanTAPpure.prl")[`leanTAPpure.prl`]（10K） \
带注释的纯 Prolog 代码：主证明器 `prove/4`，转换到否定范式的转换器 `nnf/3`，以及把两者结合起来的 `fullprove/2`。代码解了几道 Pelletier 问题。

Bernhard Beckert and Joachim Posegga. leanTAP: Lean Tableau-based Deduction. Journal of Automated Reasoning, 15(3), 339-358 (1995).

== 用 Kanren 写的 leanTAP 定理证明器

#emph[leanTAP]（Beckert 与 Posegga，1995）是一个简单、优美而高效的定理证明器，适用于完整的经典一阶谓词逻辑。证明器基于语义树（semantic tableaux）。

miniKanren 的实现用高阶抽象语法避开 `copy_term`，又用了一个先进的求值器，免去了显式的迭代加深。结果，证明器就更精简了。

=== 版本

当前版本为 1.5，2005 年 8 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/leanTAP.scm")[`leanTAP.scm`]（18K） \
mini-Kanren 代码

Bernhard Beckert and Joachim Posegga. leanTAP: Lean Tableau-based Deduction. Journal of Automated Reasoning, 15(3), 339-358 (1995).

#link("https://okmij.org/ftp/Prolog/#pure-leanTAP")[用纯 Prolog 写的 leanTAP 定理证明器]

== 有限自动机的最小化

这段 Prolog 代码实现了 Hopcroft 与 Ullman 的算法 2.6，用来最小化有限自动机。给定状态集、初态和终态（可以有多个）、字母表和转移函数，代码返回等价状态的表。于是就能合并等价状态，得到一个小一些的有限状态机。

=== 版本

当前版本为 1.0，1991 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/minimizer.prl")[`minimizer.prl`]（7K） \
带注释的源代码

== 骑士巡游

给定一块 `NxN` 的棋盘和一匹位于 `pos(Row,Col)` 的马，我们要打印出马走的一串步子，恰好经过棋盘上的每一格一次。巡游的最后一格可以和起点相同，也可以不同。换句话说，巡游不必是闭的。谓词 `knight_tour(N,Pos)` 试着求解 `NxN` 棋盘上的开巡游问题。有解的必要条件是 `N*N-1` 能被 3 整除。#footnote[译注　按所附 `Knight.prl` 的约定，马走一步，沿途经过的三格（不含起点）都算走过。因此下面的例子里，从 0 到 3 才是马的一步。]

下面是一次运行的例子：

```
knight_tour(4,pos(0,1)).
 found solution
 Board of 4 dim
 3:   8   7   6   5
 2:   9  10  11   4
 1:  14  13  12   3
 0:  15   0   1   2
```

格子里的数目表示这一格在巡游中的次序。巡游从标着 0 的那一格开始，接着依次经过标着 1、2、3……15 的各格。

稍加改动，就可以让代码打印出从给定位置出发的所有闭巡游——不一定走遍棋盘。要有走遍棋盘的闭巡游，`N` 必须能被 3 整除，而且至少为 6。

这段代码演示了在 Prolog 里用表的表来实现矩阵的办法，展示了怎么“更新”矩阵的元素，怎么在回溯时撤销“更新”。这些更新全都是函数式的，都不破坏原有的值。

=== 版本

当前版本为 1.0，1999 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/Knight.prl")[`Knight.prl`]（10K） \
带注释的源代码

== N 皇后问题

问题是把 `N` 个皇后放在 `NxN` 的棋盘上，彼此都吃不到对方。这段入门的 Prolog 代码生成给定的表的所有排列，把对应于皇后们安全布局的那些排列打印出来。

=== 版本

当前版本为 1.0，1993 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/QueensProblem.prl")[`QueensProblem.prl`]（4K） \
带注释的源代码
