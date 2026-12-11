#import "figures/rules.typ": added, derivation, grammar, infer, rule-figure, section

#let lb = $lambda_(-> b)$
#let lbu = $lambda_(-> b 1)$
#let Unit = $"Unit"$
#let unit = $"unit"$
#let peq = math.class("relation", $<=>$)
#let ppeq = math.class("relation", $<->$)
#let whr = math.class("relation", $arrow.r.squiggly$)
#let whn = math.class("relation", $arrow.b.double$)
#let qeq = math.class("relation", $limits(equiv)^?$)
#let qpeq = math.class("relation", $limits(<=>)^?$)
#let nwhr = math.class("relation", $cancel(arrow.r.squiggly, angle: #60deg)$)
#let iss = math.class("relation", $"is"$)

= 第 6 章　逻辑关系与等价性检查实例研究 <atapl-6>

#align(right)[_Karl Crary_]

逻辑关系是证明程序设计语言性质的一项基本技术。有时我们要证明语言中所有良构的项都具有某个性质，而语言的某个或某几个消去形式并不保持这一性质，这时就会用到逻辑关系。终止性就是一例：即使函数表达式 $t_"fun"$ 及其参数 $t_"arg"$ 都终止，也不能推出把 $t_"fun"$ 应用于 $t_"arg"$ 必定终止。

在这样的情形中，无法直接对定型推导作归纳，证明所有良构的项都具有该性质。然而，该性质仍可能成立；例如，简单类型 λ 演算中所有良类型的项都可正规化（TAPL 第 12 章）。逻辑关系克服这一困难的办法，是根据项的类型证明一个更强的性质。在上面的例子中，对于 $t_"fun"$，我们（非形式地说）不仅要证明 $t_"fun"$ 本身终止，还要证明把 $t_"fun"$ 应用于任何终止的参数，结果也终止。

逻辑关系的经典应用是证明各种终止性质，特别是强正规化（Tait，1967）。TAPL 第 12 章就用一个非常简单的逻辑关系论证，证明了一个简单的终止性结果。然而，这项技术的适用范围远不止终止性质。本章以项等价性的判定过程为实例，逐步展开逻辑关系技术；下一章再利用这项技术，建立一套强大的有类型操作推理理论。

本章用到 TAPL 第 1 至 12 章、第 23 章和第 29 章的材料。与通常一样，我们把只在绑定变量名上有区别的项视为同一，代换也都避免捕获。（回忆 TAPL §5.3。）

#rule-figure("6-1", [带一个基类型的简单类型 λ 演算（$lb$）], [$lb$], breakable: true)[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]), ($k$, [常量]))),
  ($T$, [类型：], (($b$, [基类型]), ($T -> T$, [函数类型]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]))),
)
#section[定型][$Gamma tack t : T$]
$ (x : T in Gamma) / (Gamma tack x : T) quad ("T-Var") quad quad (Gamma, x : T_1 tack t_2 : T_2) / (Gamma tack lambda x : T_1 . t_2 : T_1 -> T_2) quad ("T-Abs") $
$ (Gamma tack t_1 : T_11 -> T_12 quad Gamma tack t_2 : T_11) / (Gamma tack t_1 thin t_2 : T_12) quad ("T-App") quad quad Gamma tack k : b quad ("T-Const") $
#section[等价][$Gamma tack s equiv t : T$]
$ (Gamma tack t : T) / (Gamma tack t equiv t : T) quad ("Q-Refl") quad quad (Gamma tack t equiv s : T) / (Gamma tack s equiv t : T) quad ("Q-Symm") $
$ (Gamma tack s equiv t : T quad Gamma tack t equiv u : T) / (Gamma tack s equiv u : T) quad ("Q-Trans") $
$ (Gamma, x : T_1 tack s_2 equiv t_2 : T_2) / (Gamma tack lambda x : T_1 . s_2 equiv lambda x : T_1 . t_2 : T_1 -> T_2) quad ("Q-Abs") $
$ (Gamma tack s_1 equiv t_1 : T_1 -> T_2 quad Gamma tack s_2 equiv t_2 : T_1) / (Gamma tack s_1 thin s_2 equiv t_1 thin t_2 : T_2) quad ("Q-App") $
$ (Gamma, x : T_1 tack s_12 equiv t_12 : T_2 quad Gamma tack s_2 equiv t_2 : T_1) / (Gamma tack (lambda x : T_1 . s_12) thin s_2 equiv [x |-> t_2] t_12 : T_2) quad ("Q-Beta") $
$ (Gamma, x : T_1 tack s thin x equiv t thin x : T_2) / (Gamma tack s equiv t : T_1 -> T_2) quad ("Q-Ext") $
]

== 6.1　等价问题 <atapl-6-1>

我们关心的问题是：判定简单类型 λ 演算中的两个项是否等价。所考虑的系统见图 6-1。为了使问题不至于平凡，系统包含一个基类型 $b$，它的居留项是一组未具体指明的常量。我们用元变量 $k$ 表示常量。

等价判断是我们关注的核心对象，写作 $Gamma tack s equiv t : T$，意思是：（在上下文 $Gamma$ 中）把项 $s$ 和 $t$ 看作类型 $T$ 的成员时，二者等价。（细心的读者可能会注意到，在图 6-1 的规则中，比较两个项时所依据的类型 $T$ 并不起什么重要作用；但在后面的展开中，它将至关重要。）需要注意的是，这一等价概念是直接定义的，没有诉诸操作语义。因此，这种形式的等价常称为*定义等价*。

这个等价系统由七条规则组成。前三条规则表明项等价是一个等价关系，接下来两条规则表明它对抽象和应用是同余关系。最后两条是实质性的规则。第一条表明 β 可约式与其缩约结果等价。第二条是外延性原则：两个函数（即类型为 $T_1 -> T_2$ 的项）如果应用于任何参数时结果都等价，那么它们就是等价的。#footnote[尽管外延性大大拓宽了定义等价，许多系统仍倾向于省略外延性，因为它有时会使等价性检查变得复杂。然而，对于本章讨论的等价性检查方法，外延性实际上使事情变得更简单，因此我们毫不犹豫地把它包括进来。]（规则中用一个变量来代表所有可能的参数。）

=== 动机

项等价之所以重要，有多种原因，但这个系统最重要的应用之一，涉及的并不是项的等价，而是类型的等价。回忆 TAPL 第 29 章中的语言 $lambda_omega$。为了支持类型算子，$lambda_omega$ 的类型系统允许类型表达式具有更高的 kind。于是，$lambda_omega$ 的类型系统本质上就是简单类型 λ 演算“上升一层”的副本：项变成了类型，类型变成了 kind。

反过来，我们可以把简单类型 λ 演算看作“下降一层”的 $lambda_omega$ 类型系统：类型变成了项，kind 变成了类型。因此，$lb$ 中的类型 $b$ 对应于 $lambda_omega$ 中类型的 kind $*$。学会了检查项的等价，也就学会了检查类型的等价，而后者又是类型检查所必需的。

注意，$lb$ 中没有专门的项来代表 Nat 之类的类型；这些类型对应于类型 $b$ 的那些未经解释的常量 $k$。而代表 $->$ 等内建类型算子的项，则对应于类型为 $b -> b -> b$ 的常量。为了简单起见，我们没有纳入这样的内建算子，不过要加进来也很容易。

== 6.2　非类型导向的等价性检查 <atapl-6-2>

检查项等价最常用的策略是*正规化后比较*。要确定两个良类型的项（设为 $s$ 和 $t$）是否相等，这一策略先用一个由等价规则导出的归约关系，计算出它们的正规形 $s'$ 和 $t'$，再看 $s'$ 和 $t'$ 是否相同。#footnote[实际上，几乎所有等价性检查器的实现都对这一策略作了细化，把比较与正规形的计算交错进行。这样做有两个原因。第一，如果两个项不等价，可以更早发现。第二，两个正规形中的对应部分一经确定等价，就可以丢弃，不必存储完整的正规形，而完整的正规形可能很大。]原来的项 $s$ 和 $t$ 等价，当且仅当正规形 $s'$ 和 $t'$ 相同。

正规化后比较依赖于三个事实：

- 必须能够从等价规则导出一个归约关系 $s => t$，而且这个关系必须*合适*，意思是：若 $Gamma tack s : T$ 且 $Gamma tack t : T$，则 $Gamma tack s equiv t : T$ 当且仅当 $s <=>^* t$，其中 $<=>^*$ 是 $=>$ 的对称传递闭包。对 $lb$ 而言，图 6-2 给出了一个合适的关系。
- 归约关系必须是*合流*的，即若 $r =>^* s$ 且 $r =>^* t$，则存在某个项 $u$，使得 $s =>^* u$ 且 $t =>^* u$。如果该关系是合流的，那么比较正规形就可以判定它的对称传递闭包，如下面的引理 6.2.1 所述。
- 归约关系必须是*正规化*的，即每个项都必须有正规形，并且这些正规形必须能够有效计算。正规形既存在又可计算，再结合前两个事实就能证明：两个项等价，当且仅当它们的正规形相同。

*6.2.1　引理*　设 $=>$ 是合流的，且 $s$ 和 $t$ 的正规形分别为 $s'$ 和 $t'$。则 $s <=>^* t$ 当且仅当 $s' = t'$。□

*证明*　习题（★★，↛）。□

总之，要使用正规化后比较策略，就必须定义一个归约关系，并证明它是合适的、合流的和正规化的。在某些情况下，这一策略并不适用：或者是因为合适的关系不合流、不正规化，或者是因为根本定义不出合适的关系。下一节遇到的将是后一种情形。事实上，许多正规化证明都使用了逻辑关系（例如存在多态时的那些证明［Girard、Lafont 和 Taylor，1989］），所以正规化后比较策略即使适用，也往往仍要涉及逻辑关系。

*6.2.2　习题〔★★〕*　证明 $=>$ 对于定义等价的合适性的一半：若 $Gamma tack s equiv t : T$，则 $s <=>^* t$。（提示：在 Q-Ext 的情形中，使用归约规则 QR-Eta。）□

#rule-figure("6-2", [项的并行归约], [])[
#section[并行归约][$s => t$]
$ t => t quad ("QR-Refl") quad quad (s_2 => t_2) / (lambda x : T_1 . s_2 => lambda x : T_1 . t_2) quad ("QR-Abs") quad quad (s_1 => t_1 quad s_2 => t_2) / (s_1 thin s_2 => t_1 thin t_2) quad ("QR-App") $
$ (s_1 => t_1 quad s_2 => t_2) / ((lambda x : T_1 . s_1) thin s_2 => [x |-> t_2] t_1) quad ("QR-Beta") quad quad (s => t quad x "不在" s "中自由出现") / (lambda x : T . s thin x => t) quad ("QR-Eta") $
]

#rule-figure("6-3", [Unit 类型（$lbu$）], [$lbu$])[
#section[新增的语法形式]
#grammar(
  ($t$, [项：], (($dots$, []), ($unit$, [unit 项]))),
  ($T$, [类型：], (($dots$, []), ($Unit$, [unit 类型]))),
)
#section[定型][$Gamma tack t : T$]
$ Gamma tack unit : Unit quad ("T-Unit") $
#section[等价][$Gamma tack s equiv t : T$]
$ (Gamma tack s : Unit quad Gamma tack t : Unit) / (Gamma tack s equiv t : Unit) quad ("Q-Unit") $
]

*6.2.3　习题〔★★〕*　由于有规则 QR-Eta，归约关系 $=>$ 只对良类型的项是合流的。请给出一个使合流性不成立的非良类型项。□

== 6.3　类型驱动的等价 <atapl-6-3>

如果等价的定义对类型敏感，正规化后比较策略就不适用。我们要研究的例子，是再加入一个对应于 Unit 的基类型（回忆 TAPL §11.2）。这个类型的要点在于它恰好包含一个元素；Unit 的唯一元素写作 $unit$。新增的内容汇总于图 6-3。

加入 unit 之后，有意思的是它的等价规则：

$ (Gamma tack s : Unit quad Gamma tack t : Unit) / (Gamma tack s equiv t : Unit) quad ("Q-Unit") $

这条规则表达的事实是：由于类型 Unit 恰好包含一个元素，Unit 的任何两个元素实际上必定相同。要注意的是，这条规则严格强于下面这条备选规则：

$ Gamma tack unit equiv unit : Unit quad ("Q-Unit-Weak") $

尽管 Q-Unit-Weak 是可靠的（事实上，由 Q-Unit 或 Q-Refl 都能推出它），它却推不出涉及 unit 变量的等价，例如：#footnote[原书此处推导中的两个规则名误作 T-Unit，应为 T-Var。——译者注]

#derivation(
  infer($x : Unit, y : Unit tack x equiv y : Unit$, name: [Q-Unit],
    infer($x : Unit, y : Unit tack x : Unit$, name: [T-Var]),
    infer($x : Unit, y : Unit tack y : Unit$, name: [T-Var]))
)

这个例子也说明了为什么一旦加入 unit 类型，正规化后比较策略就不再适用。项 $x$ 和 $y$ 必须判定为等价，但其原因与 $x$ 或 $y$ 的形式毫无关系。事实上，按照通常的归约关系，$x$ 和 $y$ 已经是正规形。这两个项之所以必须判定为等价，是因为它们的类型，而正规化后比较策略无法考虑这一点。

解决这一困难有多种方式。其中许多是修补正规化后比较策略，以这样或那样的办法使它能够利用类型信息。不过，我们将考虑一种完全不同的策略：设计一个不计算正规形、直接检验等价的算法。

*6.3.1　习题〔★〕*　判定等价时需要类型，并不只是因为有开项。请给出两个等价但正规形不同的闭项。□

== 6.4　一个等价算法 <atapl-6-4>

我们希望为等价问题设计一个算法。确切地说，问题是：设 $Gamma tack s : T$ 且 $Gamma tack t : T$，判定 $Gamma tack s equiv t : T$ 是否成立。

为了解决这个问题，我们将使用一个*类型驱动*的算法。它基于两点主要的观察：

+ 如果 $T$ 是 Unit，我们可以立即返回真。这是因为，由假设可知这时有 $Gamma tack s : Unit$ 和 $Gamma tack t : Unit$，而由 Q-Unit 直接得出 $Gamma tack s equiv t : Unit$。
+ 如果 $T$ 是 $T_1 -> T_2$，我们可以把问题归结为一个相关的、类型只是 $T_2$ 的问题。为此，我们把任何形如
  $ Gamma tack s qeq t : T_1 -> T_2 $
  的查询替换为等价的查询：
  $ Gamma, x : T_1 tack s thin x qeq t thin x : T_2 $
  这两个查询是等价的：由 Q-Ext 规则，后一个判断立即蕴涵前一个；由 Q-App 规则和一条弱化引理，前一个蕴涵后一个。所需的弱化引理如下：

*6.4.1　引理〔弱化〕*　若 $Gamma tack s equiv t : T$，则 $Gamma, x : S tack s equiv t : T$。□

*证明*　对等价推导和定型推导作直截了当的归纳。（回忆 TAPL 引理 9.3.7。）□

这些观察的意义在于，它们使我们能把任意类型上的等价问题归结为基类型 $b$ 上的等价问题。因此，剩下的只是找到一个判定类型 $b$ 上等价性的算法。

=== 基类型上的等价

在类型 $b$ 上，我们可以使用正规化后比较策略的一个变体。非形式地说，这是因为，迫使我们依据类型来判断的是 Unit，而它已在别处处理了。正规化阶段（下面详细讨论）会把等价问题化为下列五种形式（或其对称形式）之一：#footnote[注意，在情形 1 中，$x$ 在两边必须应用于相同数目的参数，因为两边具有相同的类型。]

+ $Gamma tack x thin s_1 dots s_n qeq x thin t_1 dots t_n : b$
+ $Gamma tack k qeq k : b$
+ $Gamma tack x thin s_1 dots s_m qeq y thin t_1 dots t_n : b$（其中 $x != y$）
+ $Gamma tack x thin s_1 dots s_n qeq k : b$
+ $Gamma tack k qeq k' : b$（其中 $k != k'$）

显然，情形 2 可以立即返回真，情形 5 可以立即返回假。情形 3 也可以返回假，因为我们对变量 $x$ 和 $y$ 代表什么一无所知，它们可能返回不同的值#footnote[原书误作“不同的类型”（distinct types）。——译者注]。同理，情形 4 也可以返回假。

然而，情形 1 还有一个微妙之处。例如，假设我们希望确定 $x thin s equiv x thin t : b$ 是否成立，其中 $x$ 的类型为 $T -> b$，$s$ 和 $t$ 的类型为 $T$。由于我们对变量 $x$ 代表什么一无所知，这个等价恰好在 $s equiv t : T$ 时成立。因此，尽管 $x thin s equiv x thin t : b$ 是类型 $b$ 上的等价问题，要判定它，仍然必须判定类型 $T$（它可以是任何类型，例如 Unit）上的一个等价问题，而我们已经看到，简单的语法比较做不到这一点。

因此，如果正规化后比较中的正规化部分把问题化成如下形式：

$ Gamma tack x thin s_1 dots s_n qeq x thin t_1 dots t_n : b $

那么比较 $s_i$ 与 $t_i$ 时，就应当使用完整的类型驱动算法，而不是简单的语法比较。

=== 弱头正规化

要理解这个算法，还需要注意一点。比较部分处理形如 $x thin t_1 dots t_n$ 的项时，对子项 $t_i$ 使用的是整个算法，因此把项正规化到这种形式就够了，再进一步并无意义。

例如，假设要确定 $x thin s equiv x thin t : b$ 是否成立，其中 $x$ 的类型为 $Unit -> b$，$s$ 和 $t$ 的类型为 Unit。答案总是真，所以花在正规化 $s$ 或 $t$ 上的任何工夫都是白费的。

因此，我们的算法将使用一种不那么激进的正规化形式，称为*弱头正规化*。弱头正规化总是选择最左、最外的可约式进行归约，一旦项的开头不再是 λ 抽象，过程就停止。

这样得到的项如果类型为 $b$，就必定是一个常量 $k$，或者形如 $x thin t_1 dots t_n$。这些项称为*路径*。（其他一些项——例如抽象——也是弱头正规形，但它们不可能具有类型 $b$，因此不会出现。）

=== 算法

图 6-4 给出了基于上述观察的一个算法。算法表述为一组规则，定义了四个关系：

+ *算法式项等价*：$Gamma tack s peq t : T$。算法的这一部分由类型 $T$ 引导，它把类型 $T$ 一步步分解到 $b$。$Gamma$、$s$、$t$ 和 $T$ 都是这个关系的输入。
+ *算法式路径等价*：$Gamma tack p ppeq q : T$。算法的这一部分由路径 $p$ 和 $q$ 的结构引导。它先检查 $p$ 和 $q$ 的头变量是否相同（或者 $p$ 和 $q$ 是否为同一个常量），再逐一比较路径中对应的子项，看它们是否算法式项等价。类型 $T$ 是这个关系的*输出*，而 $Gamma$、$p$ 和 $q$ 是输入。
+ *弱头归约*：$s whr t$。算法的这一部分归约项 $s$ 头部的一个可约式。它实现了弱头正规化的一步。
+ *弱头正规化*：$s whn t$。算法的这一部分反复进行弱头归约，直到无法继续，从而算出弱头正规形。（我们写 $t nwhr$ 表示不存在项 $t'$ 使得 $t whr t'$。）

#rule-figure("6-4", [$lbu$ 的等价算法], [], breakable: true)[
#section[语法]
#grammar(
  ($p, q$, [路径：], (($x$, [变量]), ($p thin t$, [应用]), ($k$, [常量]))),
)
#section[弱头归约][$s whr t$]
$ (lambda x : T_11 . t_12) thin t_2 whr [x |-> t_2] t_12 quad ("QAR-Beta") quad quad (t_1 whr t'_1) / (t_1 thin t_2 whr t'_1 thin t_2) quad ("QAR-App") $
#section[弱头正规化][$s whn t$]
$ (s whr t quad t whn u) / (s whn u) quad ("QAN-Reduce") quad quad (t nwhr) / (t whn t) quad ("QAN-Normal") $
#section[算法式项等价][$Gamma tack s peq t : T$]
$ (s whn p quad t whn q quad Gamma tack p ppeq q : b) / (Gamma tack s peq t : b) quad ("QAT-Base") quad quad (Gamma, x : T_1 tack s thin x peq t thin x : T_2) / (Gamma tack s peq t : T_1 -> T_2) quad ("QAT-Arrow") $
$ Gamma tack s peq t : Unit quad ("QAT-One") $
#section[算法式路径等价][$Gamma tack p ppeq q : T$]
$ (x : T in Gamma) / (Gamma tack x ppeq x : T) quad ("QAP-Var") quad quad (Gamma tack p ppeq q : T_1 -> T_2 quad Gamma tack s peq t : T_1) / (Gamma tack p thin s ppeq q thin t : T_2) quad ("QAP-App") $
$ Gamma tack k ppeq k : b quad ("QAP-Const") $
]

*6.4.2　习题〔★★，↛〕*　对下面的查询手工执行该算法：#footnote[原书此处的类型误作 $b -> b$。——译者注]

$ f : (Unit -> Unit) -> b tack f thin (lambda x : Unit . unit) qpeq f thin (lambda x : Unit . x) : b $

□

*6.4.3　习题〔★★★★，↛〕*　证明该算法是可靠的。也就是说，证明：若 $Gamma tack s peq t : T$（其中 $Gamma tack s : T$ 且 $Gamma tack t : T$），则 $Gamma tack s equiv t : T$。□

== 6.5　完备性：第一次尝试 <atapl-6-5>

证明算法正确包括两部分。首先，我们希望证明算法是*可靠*的；也就是说，算法只对等价的项回答“是”。我们在习题 6.4.3 中考虑了可靠性。其次，我们希望证明算法是*完备*的；也就是说，算法对所有等价的项都回答“是”。完备性比可靠性棘手得多，本章其余部分都用来讨论它。

我们希望证明下面的结果：

*6.5.1　命题*　若 $Gamma tack s equiv t : T$，则 $Gamma tack s peq t : T$。□

我们的第一次尝试，自然是直接对推导作归纳来证明它。这样做会遇到种种困难，其中大多数可以克服。由于 Q-Refl 规则的存在，我们必须先证明一个关于定型的结论：

*6.5.2　命题*　若 $Gamma tack t : T$，则 $Gamma tack t peq t : T$。□

有了这一补充，两个命题的若干情形都不难证明：对命题 6.5.2 是 T-Const 和 T-Unit；对命题 6.5.1 是 Q-Refl、Q-Ext 和 Q-Unit。#footnote[原书此处把两个命题的编号互换了。——译者注]另有四条规则比较困难，但可以如下处理：

- *情形 Q-Symm 和 Q-Trans*：我们必须证明两条引理，说明算法是对称的和传递的（下面的引理 6.5.3 和 6.5.4）。
- *情形 Q-Abs*（T-Abs 与之类似）：这里我们希望证明 $Gamma tack lambda x : T_1 . s_2 peq lambda x : T_1 . t_2 : T_1 -> T_2$，为此我们必须证明：
  $ Gamma, x : T_1 tack (lambda x : T_1 . s_2) thin x peq (lambda x : T_1 . t_2) thin x : T_2 $
  然而，归纳假设提供的是一个相关但不同的事实：
  $ Gamma, x : T_1 tack s_2 peq t_2 : T_2 $
  要由此完成这一情形，我们还需要一条引理，说明算法在弱头扩张下封闭（下面的引理 6.5.5）。

*6.5.3　引理〔算法式对称性〕*　若 $Gamma tack s peq t : T$，则 $Gamma tack t peq s : T$。□

*6.5.4　引理〔算法式传递性〕*　若 $Gamma tack s peq t : T$ 且 $Gamma tack t peq u : T$，则 $Gamma tack s peq u : T$。□

*证明*　两个证明都对推导作归纳，同时用联立归纳证明算法式路径等价的类似性质。□

*6.5.5　引理〔算法式弱头封闭性〕*　若 $Gamma tack s peq t : T$，$s' whr^* s$ 且 $t' whr^* t$，则 $Gamma tack s' peq t' : T$。□

*证明*　对算法式项等价的推导作归纳。□

*6.5.6　习题〔★，↛〕*　验证引理 6.5.5。□

=== 应用带来的麻烦

这样还剩下四条规则：两条处理应用（T-App 和 Q-App），两条处理变量和代换（T-Var 和 Q-Beta）。正是应用规则使这次证明尝试停滞不前。#footnote[变量和代换规则可以用 6.9 节将介绍的一种手段来处理，但这里不必费事，因为这次证明尝试注定要栽在应用上。]

根本的问题在于，归纳假设完全没有说明一个项应用于参数时会发生什么。考虑情形 Q-App：

$ (Gamma tack s_1 equiv t_1 : T_1 -> T_2 quad Gamma tack s_2 equiv t_2 : T_1) / (Gamma tack s_1 thin s_2 equiv t_1 thin t_2 : T_2) quad ("Q-App") $

归纳假设给出 $Gamma tack s_1 peq t_1 : T_1 -> T_2$ 和 $Gamma tack s_2 peq t_2 : T_1$。我们希望得出 $Gamma tack s_1 thin s_2 peq t_1 thin t_2 : T_2$，但做不到。对 $Gamma tack s_1 peq t_1 : T_1 -> T_2$ 作反演，可以得到 $Gamma, x : T_1 tack s_1 thin x peq t_1 thin x : T_2$，但最多也就到此为止，因为算法比较 $s_1 thin x$ 与 $t_1 thin x$ 时的行为，与它比较 $s_1 thin s_2$ 与 $t_1 thin t_2$ 时的行为完全不同。

== 6.6　逻辑关系 <atapl-6-6>

上面的问题之所以出现，是因为算法式等价关系不是*逻辑的*，其含义如下：#footnote[实际上，更确切的说法是：算法式项等价并不*显然*是逻辑的；也就是说，在证明的这个阶段我们无法证明它是逻辑的。（见习题 6.9.12。）]

*6.6.1　定义*　设 $cal(R)(s, t, T)$ 是一个以类型 $T$ 为索引的关系，其中 $s$ 和 $t$ 是类型为 $T$ 的项。如果只要 $cal(R)(s_1, t_1, T_1 -> T_2)$ 和 $cal(R)(s_2, t_2, T_1)$ 成立，$cal(R)(s_1 thin s_2, t_1 thin t_2, T_2)$ 就也成立，则称 $cal(R)$ 是*逻辑的*。□

也就是说，如果函数与函数相关（$s_1$ 与 $t_1$）、参数与参数相关（$s_2$ 与 $t_2$），两个应用 $s_1 thin s_2$ 和 $t_1 thin t_2$ 就随之相关，那么这个关系就是逻辑的。之所以称为“逻辑的”，是因为语言的类型构造子与逻辑算子相对应（在这里是蕴涵），而这样的关系尊重这些逻辑算子的作用。

用逻辑关系作证明的思想是：既然原来的关系不是逻辑的，会带来问题，那就另外定义一个逻辑的、并且也蕴涵所需性质（在这里是算法式等价）的关系，从而绕开这些问题。证明时，归纳假设中使用的就是这个新的逻辑关系。

于是，我们的总体证明策略由三个阶段组成：

+ 定义一个合适的逻辑关系。两个项由这个逻辑关系相关联时，我们就说它们是*逻辑等价*的。
+ 证明逻辑等价蕴涵算法式等价。
+ 证明定义等价蕴涵逻辑等价。

=== 一个逻辑关系

要定义一个逻辑关系，最直接的办法基本上就是硬性规定。定义对作为索引的类型分情形，归纳地进行：在基类型上断言算法式等价，在函数类型上则恰好断言所需的性质。由此得到逻辑等价定义的第一次尝试：

#pad(left: 2em)[
$Gamma tack s iss t : T$ 当且仅当下列情形之一成立：\
#h(1em) $T = Unit$，\
或 $T = b$ 且 $Gamma tack s peq t : b$，\
或 $T = T_1 -> T_2$，并且对所有 $s'$、$t'$，\
#h(6em) 若 $Gamma tack s' iss t' : T_1$，\
#h(6em) 则 $Gamma tack s thin s' iss t thin t' : T_2$。
]

注意，定义的第一个子句可以等价地写成“$T = Unit$ 且 $Gamma tack s peq t : Unit$”，因为 Unit 上的算法式等价总是成立的。

=== 单调性

这个关系显然是逻辑的，而且在基类型上，它同样显然地蕴涵算法式等价。问题在于，它在函数类型上是否蕴涵算法式等价？答案是：差不多，但还差一点。

设 $Gamma tack s iss t : T_1 -> T_2$。我们希望证明 $Gamma tack s peq t : T_1 -> T_2$，为此只需证明：

$ Gamma, x : T_1 tack s thin x peq t thin x : T_2 $

由于 $T_2$ 比 $T_1 -> T_2$ 小，由归纳可知，相应的逻辑等价蕴涵所需的算法式等价。因此，剩下要证明的是：

$ Gamma, x : T_1 tack s thin x iss t thin x : T_2 $

由逻辑等价的定义，下面两点就足以推出所需的逻辑等价：

+ $Gamma, x : T_1 tack s iss t : T_1 -> T_2$，以及
+ $Gamma, x : T_1 tack x iss x : T_1$。

后者并不显然，但我们将能够（对最终的定义）证明它。前者则与假设 $Gamma tack s iss t : T_1 -> T_2$ 非常相似，我们只需知道：在上下文中添加绑定时，逻辑等价得以保持。这一性质称为*单调性*（或者说在弱化下保持）。

=== 单调性不成立

遗憾的是，对于我们当前的逻辑等价定义，单调性并不成立。证明算法的单调性并不困难：

*6.6.2　引理〔算法式单调性〕*　设 $Gamma' supset.eq Gamma$，则：

+ 若 $Gamma tack s peq t : T$，则 $Gamma' tack s peq t : T$。
+ 若 $Gamma tack p ppeq q : T$，则 $Gamma' tack p ppeq q : T$。□

*证明*　对推导作归纳。□

这条引理给出了逻辑等价在类型 $b$ 上的单调性，而在类型 Unit 上，逻辑等价平凡地是单调的。剩下的是 $T_1 -> T_2$，单调性正是在这里不成立。

要看清原因，不妨试着证明上下文只扩展一个绑定的特殊情形。假设 $Gamma tack s iss t : T_1 -> T_2$，我们试图证明 $Gamma, x : S tack s iss t : T_1 -> T_2$。按照定义，只需证明：若 $Gamma, x : S tack s' iss t' : T_1$，则 $Gamma, x : S tack s thin s' iss t thin t' : T_2$。由于 $T_2$ 比 $T_1 -> T_2$ 小，归纳给出了 $T_2$ 上的单调性，因此只需证明 $Gamma tack s thin s' iss t thin t' : T_2$。只要 $Gamma tack s' iss t' : T_1$ 成立，由逻辑等价的定义和最初的假设就能得出这一点。遗憾的是，第二个假设只提供了 $Gamma, x : S tack s' iss t' : T_1$。因此，在类型 $T_1$ 上，我们需要的不是单调性（归纳可以提供它），而是它的逆性质——*反单调性*（或者说在强化下保持），而反单调性肯定不成立。

*6.6.3　习题〔★〕*　反单调性是指：若 $Gamma, x : S tack s iss t : T$，则 $Gamma tack s iss t : T$。给出反单调性的一个反例。□

*6.6.4　习题〔★★★〕*　设语言中恰好有一个常量 $k$。给出单调性的一个反例，并加以证明。□

== 6.7　一个单调的逻辑关系 <atapl-6-7>

前面我们用硬性规定解决了逻辑性的问题，即专门构造一个定义，使它恰好提供所需的性质。单调性的问题可以用本质上相同的方式解决。问题在于，定义中针对函数类型的子句可能对上下文 $Gamma$ 成立，却不显然对更大的上下文 $Gamma'$ 成立。

为了解决这一困难，我们修改定义，要求针对函数类型的子句不仅对当前上下文 $Gamma$ 成立，还对任何扩展后的上下文 $Gamma' supset.eq Gamma$ 成立。这就得到最终的逻辑等价定义：

*6.7.1　定义〔逻辑等价〕*

#pad(left: 2em)[
$Gamma tack s iss t : T$ 当且仅当下列情形之一成立：\
#h(1em) $T = Unit$，\
或 $T = b$ 且 $Gamma tack s peq t : b$，\
或 $T = T_1 -> T_2$，并且对所有 $s'$、$t'$ 以及所有 $Gamma' supset.eq Gamma$，\
#h(6em) 若 $Gamma' tack s' iss t' : T_1$，\
#h(6em) 则 $Gamma' tack s thin s' iss t thin t' : T_2$。□
]

有了这个定义，很容易证明逻辑等价的单调性：

*6.7.2　引理〔逻辑单调性〕*　若 $Gamma tack s iss t : T$ 且 $Gamma' supset.eq Gamma$，则 $Gamma' tack s iss t : T$。□

*证明*　对 $T$ 作归纳，在 $T = b$ 的情形中诉诸算法式单调性。□

=== 题外话

以这种方式获得单调性的逻辑关系常称为 *Kripke 逻辑关系*，得名于它与模态逻辑的 Kripke 模型的相似。模态逻辑是一种逻辑形式，用来推理不同程度或不同形式的真之间有何区别。这些形式通常包括偶然的真，即在现存事态下恰好成立的真；还包括必然的（或“绝对的”）真，即在任何合理的事态下都必须成立的真。

模态逻辑的 Kripke 模型基于一个“世界”的集合，每个世界支持一组不同的真命题。此外，集合上还有一种“可到达”的概念，规定从哪些世界可以到达哪些其他世界。在这样的模型中，偶然的真是在当前世界中成立的真，而必然的真是在从当前世界可到达的所有世界中都成立的真。（从当前世界不可到达的世界一概忽略，因为无法观察到它的存在。）

逻辑关系与 Kripke 模型的联系在于它所用的上下文 $Gamma$：我们可以认为上下文规定了一个世界。每个世界提供一组不同的变量，而向当前上下文添加变量，就可以到达另一个世界。因此，要求逻辑关系是单调的（即在所有可到达的上下文中都继续成立），就等于说：我们感兴趣的是必然的等价，而不是偶然的等价。#footnote[习题 6.6.4 实质上是要求你给出一个偶然等价的例子，它只在某个特定的世界中成立。]

== 6.8　主引理 <atapl-6-8>

有了单调的逻辑关系，现在就可以着手证明算法的完备性了。回忆 §6.6 中的证明策略，我们已经完成了第一步，即定义一个合适的逻辑关系。接下来要证明逻辑等价蕴涵算法式等价，之后便只剩下证明定义等价蕴涵逻辑等价。

前一个事实由下面的“主引理”确立。主引理实际上同时确立了两个事实。第一，它证明逻辑等价蕴涵算法式等价。要理解第二个事实，请回忆 §6.6：为了证明逻辑等价蕴涵算法式等价，我们还需要确立变量与自身逻辑等价。为此，我们证明一个更强的结果：算法式等价的路径是逻辑等价的。由于变量总是与自身算法式路径等价（规则 QAP-Var），关于变量所需的结果随之得出。

在下面的证明中，请注意该引理的两个归纳假设是如何密不可分地交织在一起的。逻辑关系的证明通常都会使用这样一条引理：它的一个子句确立逻辑关系，另一个子句则利用逻辑关系。证明之所以有这种结构，通常是因为在逻辑关系定义的箭头情形中，该关系同时出现在蕴涵的左边和右边。

*6.8.1　引理〔主引理〕*

+ 若 $Gamma tack s iss t : T$，则 $Gamma tack s peq t : T$。
+ 若 $Gamma tack p ppeq q : T$，则 $Gamma tack p iss q : T$。□

*证明*　对 $T$ 作归纳。

*情形* $T = b$：

+ 设 $Gamma tack s iss t : b$。按定义，$Gamma tack s peq t : b$。
+ 设 $Gamma tack p ppeq q : b$。由于 $p$ 和 $q$ 是路径，可知 $p nwhr$ 且 $q nwhr$，因此由 QAN-Normal 有 $p whn p$ 且 $q whn q$。所以由 QAT-Base 有 $Gamma tack p peq q : b$，而 $Gamma tack p iss q : b$ 由定义得出。

*情形* $T = Unit$：

+ 对任何 $s$ 和 $t$，由 QAT-One 有 $Gamma tack s peq t : Unit$。
+ 对任何 $p$ 和 $q$，由定义有 $Gamma tack p iss q : Unit$。

*情形* $T = T_1 -> T_2$：

+ 设 $Gamma tack s iss t : T_1 -> T_2$。我们希望证明 $Gamma tack s peq t : T_1 -> T_2$，为此只需证明 $Gamma, x : T_1 tack s thin x peq t thin x : T_2$。只要能证明 $Gamma, x : T_1 tack s thin x iss t thin x : T_2$，由归纳就可得出此式。

  由 QAP-Var 有 $Gamma, x : T_1 tack x ppeq x : T_1$，因此由归纳（使用第二个子句）可以推出 $Gamma, x : T_1 tack x iss x : T_1$。又因为 $(Gamma, x : T_1) supset.eq Gamma$，我们可以得出 $Gamma, x : T_1 tack s thin x iss t thin x : T_2$，这正是所要的。
+ 设 $Gamma tack p ppeq q : T_1 -> T_2$。我们希望证明 $Gamma tack p iss q : T_1 -> T_2$。再设 $Gamma' supset.eq Gamma$ 且 $Gamma' tack s iss t : T_1$。此时要证明的是 $Gamma' tack p thin s iss q thin t : T_2$。只要能证明 $Gamma' tack p thin s ppeq q thin t : T_2$，由归纳就可得出此式。

  由归纳（使用第一个子句），$Gamma' tack s peq t : T_1$。由算法式单调性（引理 6.6.2），$Gamma' tack p ppeq q : T_1 -> T_2$。因此，由规则 QAP-App，$Gamma' tack p thin s ppeq q thin t : T_2$，这正是所需的。□

== 6.9　基本定理 <atapl-6-9>

完备性证明的最后一步，是证明定义等价蕴涵逻辑等价。我们把证明这一事实的定理称为“基本定理”。

回忆我们在 6.5 节中尝试的证明。当时遇到的主要问题在于应用：即使知道两个函数算法式等价，也完全无法推知它们应用于参数之后是否等价。逻辑关系显式地提供了关于应用的必要结论，因此使用逻辑关系已经解决了这个问题。

=== 逻辑等价的结构性质

现在我们用逻辑等价代替了算法式等价，因此必须重新审视 6.5 节中的其他一些手段。为了处理 Q-Symm、Q-Trans、Q-Abs 和 T-Abs，#footnote[原书此处误作“T-Ans”。——译者注]我们证明了算法是对称的、传递的，并且在弱头扩张#footnote[原书此处误作“弱头归约”（weak head reduction）；引理 6.5.5 说的是在弱头扩张下封闭。——译者注]下封闭（引理 6.5.3、6.5.4 和 6.5.5）。现在我们需要针对逻辑等价的类似引理：

*6.9.1　引理〔逻辑对称性〕*　若 $Gamma tack s iss t : T$，则 $Gamma tack t iss s : T$。□

*证明*　对 $T$ 作归纳，在 $T = b$ 的情形中诉诸算法式对称性（引理 6.5.3）。□

*6.9.2　引理〔逻辑传递性〕*　若 $Gamma tack s iss t : T$ 且 $Gamma tack t iss u : T$，则 $Gamma tack s iss u : T$。□

*证明*　习题（推荐，★★，↛）。□

*6.9.3　引理〔逻辑弱头封闭性〕*　若 $Gamma tack s iss t : T$，$s' whr^* s$ 且 $t' whr^* t$，则 $Gamma tack s' iss t' : T$。□

*证明*　对 $T$ 作归纳；在 $T = b$ 的情形中，我们诉诸算法式弱头封闭性（引理 6.5.5）。□

=== 在代换下封闭

还有两种情形我们在 6.5 节中没有考虑，即 T-Var 和 Q-Beta。T-Var 本可以立即处理，因为主引理的一个推论是变量与自身逻辑等价。然而，由于最后还剩下一个麻烦，我们实际上将以稍微不同的方式来处理 T-Var。（见定理 6.9.8 的 T-Var 情形。）

最后这个麻烦源自规则 Q-Beta：

$ (Gamma, x : T_1 tack s_12 equiv t_12 : T_2 quad Gamma tack s_2 equiv t_2 : T_1) / (Gamma tack (lambda x : T_1 . s_12) thin s_2 equiv [x |-> t_2] t_12 : T_2) quad ("Q-Beta") $

假设我们采用显而易见的归纳假设：若 $Gamma tack s equiv t : T$，则 $Gamma tack s iss t : T$。那么，对于 Q-Beta 的情形，我们需要证明：

$ Gamma tack (lambda x : T_1 . s_12) thin s_2 iss [x |-> t_2] t_12 : T_2 $

利用逻辑弱头封闭性（引理 6.9.3），只需证明：

$ Gamma tack [x |-> s_2] s_12 iss [x |-> t_2] t_12 : T_2 $

归纳为我们提供了 $Gamma, x : T_1 tack s_12 iss t_12 : T_2$ 和 $Gamma tack s_2 iss t_2 : T_1$。#footnote[原书此处两个判断中的“$iss$”误作“$equiv$”；后者是该规则的前提，归纳假设给出的是逻辑等价。——译者注]因此，只要证明逻辑等价在逻辑等价的代换下封闭，就可以完成证明。遗憾的是，在完备性证明的这个阶段，还不清楚如何证明这样一个命题，因为从逻辑关系的形式中找不到任何着力点。

=== 定理

幸运的是，可以把等价代换的概念直接纳入基本定理本身，从而绕过这一困难。首先需要几个定义：

*6.9.4　定义〔代换〕*　*代换*是从某个变量集合到项的函数。□

*6.9.5　定义〔代换与项〕*　设 $gamma$ 是一个代换，$t$ 是一个自由变量包含在 $"dom"(gamma)$ 中的项。我们用 $gamma(t)$ 表示对 $t$ 同时进行 $gamma$ 所规定的所有代换而得到的项。□

*6.9.6　定义〔代换的扩展〕*　设 $x in.not "dom"(gamma)$。我们定义 $gamma[x |-> t]$ 为定义域是 $"dom"(gamma) union {x}$ 的代换，满足：

$ (gamma[x |-> t])(y) = cases(gamma(y) & x != y, t & x = y) $
□

*6.9.7　定义〔逻辑等价的代换〕*　代换的逻辑等价定义如下：

若 $"dom"(gamma) = "dom"(delta) = "dom"(Gamma)$，并且对每个 $x : T in Gamma$ 都有 $Gamma' tack gamma(x) iss delta(x) : T$，则 $Gamma' tack gamma iss delta : Gamma$。□

现在可以陈述基本定理了：我们统一地考虑施加等价代换之后的所有等价。由于定型从不依赖于等价，可以把基本定理分成两部分（一部分针对定型，一部分针对等价），依次证明。

*6.9.8　定理〔基本定理之一〕*　若 $Gamma tack t : T$ 且 $Gamma' tack gamma iss delta : Gamma$，则 $Gamma' tack gamma(t) iss delta(t) : T$。□

*证明*　对推导作归纳。我们给出几个情形；其余的留作习题。

*情形 T-Var*：$t = x$，其中 $x : T in Gamma$。

由假设，$Gamma' tack gamma(x) iss delta(x) : T$。

*情形 T-Abs*：$t = lambda x : T_1 . t_2$，$T = T_1 -> T_2$。

我们希望证明 $Gamma' tack gamma(lambda x : T_1 . t_2) iss delta(lambda x : T_1 . t_2) : T_1 -> T_2$。设 $Gamma'' supset.eq Gamma'$ 且 $Gamma'' tack s' iss t' : T_1$。我们希望证明 $Gamma'' tack (lambda x : T_1 . gamma(t_2)) thin s' iss (lambda x : T_1 . delta(t_2)) thin t' : T_2$。由逻辑弱头封闭性（引理 6.9.3），只需证明 $Gamma'' tack [x |-> s'] gamma(t_2) iss [x |-> t'] delta(t_2) : T_2$。

由逻辑单调性，$Gamma'' tack gamma iss delta : Gamma$。因此，$Gamma'' tack gamma[x |-> s'] iss delta[x |-> t'] : (Gamma, x : T_1)$。所以，由归纳，$Gamma'' tack gamma[x |-> s'](t_2) iss delta[x |-> t'](t_2) : T_2$，这与所要的结论等价。

*情形 T-App*：$t = t_1 thin t_2$，$T = T_2$。#footnote[原书误作 $T = T_12$，与下文不符。——译者注]

由归纳，$Gamma' tack gamma(t_1) iss delta(t_1) : T_1 -> T_2$ 且 $Gamma' tack gamma(t_2) iss delta(t_2) : T_1$。由逻辑关系的定义，由于 $Gamma' supset.eq Gamma'$#footnote[原书误作 $Gamma' supset.eq Gamma$。——译者注]，可以得出 $Gamma' tack gamma(t_1) gamma(t_2) iss delta(t_1) delta(t_2) : T_2$。也就是说，$Gamma' tack gamma(t_1 thin t_2) iss delta(t_1 thin t_2) : T_2$。□

*6.9.9　定理〔基本定理之二〕*　若 $Gamma tack s equiv t : T$ 且 $Gamma' tack gamma iss delta : Gamma$，则 $Gamma' tack gamma(s) iss delta(t) : T$。□

*证明*　对推导作归纳。我们给出一个情形；其余的留作习题。

*情形 Q-Beta*：$s = (lambda x : T_1 . s_12) thin s_2$，$t = [x |-> t_2] t_12 : T_2$，$T = T_2$。

由归纳，$Gamma' tack gamma(s_2) iss delta(t_2) : T_1$。于是 $Gamma' tack gamma[x |-> gamma(s_2)] iss delta[x |-> delta(t_2)] : (Gamma, x : T_1)$。因此，由归纳：

$ Gamma' tack gamma[x |-> gamma(s_2)](s_12) iss delta[x |-> delta(t_2)](t_12) : T_2 $

重新整理代换：

$ Gamma' tack [x |-> gamma(s_2)] gamma(s_12) iss delta([x |-> t_2] t_12) : T_2 $

最后，由逻辑弱头封闭性（引理 6.9.3）：

$ Gamma' tack (lambda x : T_1 . gamma(s_12)) thin gamma(s_2) iss delta([x |-> t_2] t_12) : T_2 $

也就是：

$ Gamma' tack gamma((lambda x : T_1 . s_12) thin s_2) iss delta([x |-> t_2] t_12) : T_2 $
□

*6.9.10　习题〔推荐，★★★〕*　完成定理 6.9.8 和 6.9.9 的证明。□

现在，对恒等代换使用基本定理，就可以确立算法的完备性了：

*6.9.11　推论〔完备性〕*　若 $Gamma tack s equiv t : T$，则 $Gamma tack s peq t : T$。□

*证明*　设 $Gamma tack s equiv t : T$。令 $gamma$ 为 $"dom"(Gamma)$ 上的恒等代换。注意，对 $Gamma$ 中的所有 $x : T$，由主引理有 $Gamma tack x iss x : T$。因此 $Gamma tack gamma iss gamma : Gamma$。由基本定理，$Gamma tack gamma(s) iss gamma(t) : T$，也就是说 $Gamma tack s iss t : T$。所以由主引理，$Gamma tack s peq t : T$。□

*6.9.12　习题〔★〕*　用逻辑关系证明完备性，有一点颇具讽刺意味：到头来，算法式等价其实*就是*逻辑的（至少对良构的项是如此）；只不过要先证明算法的可靠性和完备性，我们才能证明这一点。请证明：若 $Gamma tack s_1 peq t_1 : T_1 -> T_2$ 且 $Gamma tack s_2 peq t_2 : T_1$（其中 $Gamma tack s_1 : T_1 -> T_2$，$Gamma tack t_1 : T_1 -> T_2$，$Gamma tack s_2 : T_1$，$Gamma tack t_2 : T_1$），则 $Gamma tack s_1 thin s_2 peq t_1 thin t_2 : T_2$。□

*6.9.13　习题〔★★★★〕*　我们已经证明了等价算法是可靠的和完备的。为了证明该算法*判定*等价问题，还需要证明它对所有良构的输入都终止。证明：若 $Gamma tack s : T$ 且 $Gamma tack t : T$，则不存在以 $Gamma tack s peq t : T$ 为根的无穷证明搜索。

提示：终止性是完备性的一个推论。除此之外，你不需要再证明该算法的任何非平凡事实。□

#rule-figure("6-5", [积类型（$lambda_(-> times b 1)$）], [], breakable: true)[
#section[新增的语法形式]
#grammar(
  ($t$, [项：], (($dots$, []), ($chevron.l t, t chevron.r$, [序对]), ($t.1$, [第一投影]), ($t.2$, [第二投影]))),
  ($T$, [类型：], (($dots$, []), ($T_1 times T_2$, [积类型]))),
)
#section[定型][$Gamma tack t : T$]
$ (Gamma tack t_1 : T_1 quad Gamma tack t_2 : T_2) / (Gamma tack chevron.l t_1, t_2 chevron.r : T_1 times T_2) quad ("T-Pair") quad quad (Gamma tack t : T_1 times T_2) / (Gamma tack t.1 : T_1) quad ("T-Proj1") quad quad (Gamma tack t : T_1 times T_2) / (Gamma tack t.2 : T_2) quad ("T-Proj2") $
#section[等价][$Gamma tack s equiv t : T$]
$ (Gamma tack s_1 equiv t_1 : T_1 quad Gamma tack s_2 equiv t_2 : T_2) / (Gamma tack chevron.l s_1, s_2 chevron.r equiv chevron.l t_1, t_2 chevron.r : T_1 times T_2) quad ("Q-Pair") $
$ (Gamma tack s equiv t : T_1 times T_2) / (Gamma tack s.1 equiv t.1 : T_1) quad ("Q-Proj1") quad quad (Gamma tack s equiv t : T_1 times T_2) / (Gamma tack s.2 equiv t.2 : T_2) quad ("Q-Proj2") $
$ (Gamma tack s_1 equiv t : T_1 quad Gamma tack s_2 : T_2) / (Gamma tack chevron.l s_1, s_2 chevron.r.1 equiv t : T_1) quad ("Q-Beta-Prod1") quad quad (Gamma tack s_2 equiv t : T_2 quad Gamma tack s_1 : T_1) / (Gamma tack chevron.l s_1, s_2 chevron.r.2 equiv t : T_2) quad ("Q-Beta-Prod2") $
$ (Gamma tack s.1 equiv t.1 : T_1 quad Gamma tack s.2 equiv t.2 : T_2) / (Gamma tack s equiv t : T_1 times T_2) quad ("Q-Ext-Prod") $
]

#rule-figure("6-6", [$lambda_(-> times b 1)$ 的等价算法], [], breakable: true)[
#section[语法]
#grammar(
  ($p, q$, [路径：], (($dots$, []), ($p.1$, [第一投影]), ($p.2$, [第二投影]))),
)
#section[弱头归约][$s whr t$]
$ chevron.l t_1, t_2 chevron.r.1 whr t_1 quad ("QAR-Beta-Prod1") quad quad chevron.l t_1, t_2 chevron.r.2 whr t_2 quad ("QAR-Beta-Prod2") $
$ (t whr t') / (t.1 whr t'.1) quad ("QAR-Proj1") quad quad (t whr t') / (t.2 whr t'.2) quad ("QAR-Proj2") $
#section[算法式项等价][$Gamma tack s peq t : T$]
$ (Gamma tack s.1 peq t.1 : T_1 quad Gamma tack s.2 peq t.2 : T_2) / (Gamma tack s peq t : T_1 times T_2) quad ("QAT-Prod") $
#section[算法式路径等价][$Gamma tack p ppeq q : T$]
$ (Gamma tack p ppeq q : T_1 times T_2) / (Gamma tack p.1 ppeq q.1 : T_1) quad ("QAP-Proj1") quad quad (Gamma tack p ppeq q : T_1 times T_2) / (Gamma tack p.2 ppeq q.2 : T_2) quad ("QAP-Proj2") $
]

*6.9.14　习题〔推荐，★★★★〕*　我们的语言可以直截了当地扩展，加入序对。图 6-5 给出了扩展后的语法和类型系统，图 6-6 扩展了等价算法以处理序对。请扩展完备性证明，使之涵盖扩展后的语言和算法。□

*6.9.15　习题〔★★★〕*　遗憾的是，逻辑关系技术的某些扩展，例如针对全称类型的扩展，并不像针对序对的扩展那样简单。假设我们的语言和算法以自然的方式扩展，支持 System F（TAPL 第 23 章）中那样的全称类型。要证明算法的完备性，就需要定义一个逻辑关系，但定义它并非易事。请考察问题出在哪里。□

== 6.10　注记 <atapl-6-10>

逻辑关系背后的思想最早由 Tait（1967）和 Howard（1973）提出，后经 Plotkin（1980）进一步完善。Statman（1985）最早提出把逻辑关系作为一种一般的证明技术。

使用 Kripke 逻辑关系来证明等价算法的完备性，这一想法归功于 Coquand（1991），他把它应用于针对几种类似类型系统的算法。与本章考虑的算法不同，Coquand 的算法不是类型导向的。Stone 和 Harper（2000）采用了 Coquand 的技术，用一种更精巧的逻辑关系，证明了针对带 singleton kind 的语言的一个等价算法是完备的。（singleton kind 源自一种类型定义的形式，在 §9.3 中讨论。）

关于逻辑关系应用的更广泛的综述，见 Mitchell 的 _Foundations for Programming Languages_（1996）。关于模态逻辑和 Kripke 模型，一本好的入门教材是 Sally Popkorn 的 _First Steps in Modal Logic_（1994）。Pfenning 和 Davies（2001）从另一个角度给出了一个较短的模态逻辑入门（不涉及与 Kripke 模型的联系）。
