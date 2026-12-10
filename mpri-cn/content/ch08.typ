#import "../common.typ": *

= 逻辑关系

#let VV(..x) = $cal(V) #sem(..x)$
#let EE(..x) = $cal(E) #sem(..x)$
#let GG(..x) = $cal(G) #sem(..x)$
#let DD(..x) = $cal(D) #sem(..x)$
#let ev = sym.arrow.b.double
#let tB = math.upright(math.sans(symbol("B")))
#let tt = math.sans("tt")
#let ff = math.sans("ff")

== 引言

到目前为止，大多数关于项的证明都是对定型推导（或者等价地，对_项_的结构）进行归纳。

逻辑关系是良类型项之间的关系，按_类型_的结构归纳定义。借助逻辑关系，可以通过对_类型_的结构进行归纳来证明项的性质。

逻辑关系可以是 $n$ 元的。不过，我们主要使用一元和二元逻辑关系。一元逻辑关系是以类型为索引的项上的谓词，或者等价地，以类型为索引的项集合。它们通常用于把类型的语义定义为项的集合，作为特例，用来证明类型可靠性或归约的终止性。二元逻辑关系是以类型为索引的关系，或以类型为索引的项对集合。它们通常用于证明程序等价和不干扰（non-interference）性质。

逻辑关系是程序设计语言中常用的一种证明方法。

=== 参数性 <gloss-free-theorem>

参数性是多态的一个推论。对于任意类型 $alpha$，多态函数无法检查类型为 $alpha$ 的参数的内部结构，因此必须以统一的方式处理它们。这往往意味着，在 $beta eta$-转换的意义下，多态类型实际上只有相对较少的居留项，即具有该类型的项。因此，从一个多态类型就能推出这些项的许多性质。

==== 寻找多态函数类型的居留项

例如，类型为 $forall alpha. alpha -> sans("int")$ 的项能做什么？函数不能检查它的参数。因此，它必须总是返回同一个整数，也就是说，它必定是一个常函数。例如，它可以是 $lambda x. n$、$lambda x. (lambda y. y) space n$、$lambda x. (lambda y. n) space x$
_等等_。它们有什么共同点？它们都 $beta eta$-等价于一个形如 $lambda x. n$ 的项。

类型为 $forall alpha. alpha -> alpha$ 的项能做什么？它接收一个类型为 $alpha$ 的参数 $v$#footnote[译注　原文此处大写为 $V$，下文均作 $v$。]，必须返回一个类型为 $alpha$ 的值——但不能检查这个参数的内部结构。因此，它最终必须返回 $v$，_即_它的行为如同 $lambda x. x$——同样是在 $beta eta$ 等价的意义下。

类型为 $forall alpha beta. alpha -> beta -> alpha$ 的项并没有太大不同，它额外接收一个类型为 $beta$ 的值 $w$，但 $v$ 和 $w$
没有办法相互作用。所以这个函数也必须返回 $v$，_即_它的行为如同 $lambda x. lambda y. x$。

现在，类型为 $forall alpha. alpha -> alpha -> alpha$ 的项接收两个类型为 $alpha$ 的参数 $v$ 和 $w$，必须返回一个类型为
$alpha$ 的值。同样，两个参数之间无法相互作用，因为类型 $alpha$ 上没有任何可用的操作。因此它必须返回 $v$ 或 $w$。也就是说，它的行为要么如同 $lambda x. lambda y. x$，要么如同 $lambda x. lambda y. y$——在 $beta eta$ 转换的意义下。

==== Theorems for free

多态函数的类型还可能揭示一个关于其行为的 _free theorem_！

例如，从一个类型为 $forall alpha. sans("List") alpha -> sans("List") alpha$ 的函数 `whoami` 中，我们能了解到哪些性质？
- 结果的长度只依赖于参数的长度；
- 结果的所有元素都是参数的元素；
- 使结果的第 $i$ 个元素取自参数的第 $j$ 个位置的下标对 $(i, j)$ 的选择，与元素的具体取值无关；
- 对参数作保持其形状的变换时，函数的行为与之可交换：
  $ forall f, x, quad #raw("whoami") space (italic("map") space f space x) = italic("map") space f space (#raw("whoami") space x) $

对于列表排序函数，我们能了解到什么性质？它的类型为
$
  sans("sort") : quad forall alpha. (alpha -> alpha -> sans("bool")) -> sans("List") alpha -> sans("List") alpha
$
我们实际上可以推出：如果 $f$ 是保序的，那么排序与 _map_ 可交换。形式上：
$
  & (forall x, y, quad sans("cmp")_2 space (f space x) space (f space y) = sans("cmp")_1 space x space y) quad ==> \
  & #h(6em) forall ell, quad sans("sort") space sans("cmp")_2 space (sans("map") space f space ell) = sans("map") space f space (sans("sort") space sans("cmp")_1 space ell)
$
这样的性质可以用来大幅减少测试：特别地，如果 #sf[sort] 在整数列表上是正确的，那么它在任何列表上都正确。注意 #sf[sort] 的类型有许多其他居留项（例如按逆序排序的函数，或删除或添加重复元素的函数），但它们都满足这个 free theorem。

==== 若干读物

Reynolds (1983) 对参数性进行了广泛研究。Wadler (1989, 2007) 在 ML 社区推广了参数性。他的论文 _Theorems for free!_ 就包含了列表排序函数的例子。

Pitts (2000) 给出了基于操作语义的阐述。

Bernardy et al. (2010) 推广了这一思想在测试上的应用：他们展示了如何把对任意多态函数的测试，归结为在某些特定类型的（可能无限多个）特定值上的测试。

== 简单类型 $lambda$-演算的正规化

一般而言，只要类型或项中没有加入任何形式的递归，类型还能保证程序终止。即使之后要显式地加入递归，“不终止只能来自递归构造，没有递归构造就不会发生”也是设计上的一个重要性质。

在更丰富的类型系统（例如 System $sans("F")^omega$）中，简单类型 $lambda$-演算还被提升到了类型层面：那里的类型语言本身就是一个简单类型
$lambda$-演算，类型相等的可判定性依赖于类型层面归约的终止性。

证明 $lambda$-演算的片段中归约的终止性通常很困难，因为归约可能产生新的可约式，或复制已有的可约式。不过，简单类型
$lambda$-演算的终止性证明足够简单，也足够有意思，值得在这里介绍。注意，我们对简单类型 $lambda$-演算的表述配备的是按值调用语义，而终止性证明通常是在强求值策略下进行的，即归约可以发生在任何上下文中。

我们沿用 Pierce (2002) 的证明框架，它是 Hindley 和 Seldin (1986) 一个较早证明在按值调用设定下的现代表述。这一证明方法如今已成为标准方法，源自 Tait (1967)。

思路是先构造类型为 $tau$ 的终止闭项的集合 $EE(tau)$，再通过对项的归纳证明任何类型为 $tau$ 的项都属于 $EE(tau)$。遗憾的是，这样陈述的假设太弱了。这类证明的难点通常在于找到足够强的归纳假设。这里的解决办法是要求 $EE(tau_1 -> tau_2)$ 中的项不仅终止，而且在应用于 $EE(tau_1)$ 中的任何项时也终止。

我们取带原始布尔值和条件式的按值调用简单类型 $lambda$-演算。用 #sf[B] 表示布尔类型，用 #sf[tt] 和 #sf[ff] 表示 #sf[true] 和
#sf[false]。

#definition[
  _对 ground type $tau$（即不含自由类型变量的类型）的结构作归纳，递归定义 $VV(tau)$ 和 $EE(tau)$。它们分别是该类型的闭值集合和闭表达式集合的子集。_
  $
    VV(tB) & eq.delta {tt, ff} \
    VV(tau_1 -> tau_2) & eq.delta {lambda x : tau_1. M | forall V in VV(tau_1), space (lambda x : tau_1. M) space V in EE(tau_2)} \
    EE(tau) & eq.delta {M | exists V in VV(tau), space M ev V}
  $
]

我们把 $M scripts(-->)^* N$ 简写为 $M ev N$。目标是证明任何类型为 $tau$ 的闭表达式都属于 $EE(tau)$。

#[*注记*] 尽管逻辑关系中通常要求良类型性，但_这里实际上并不需要它_，所以省略了：否则就得承担不必要的类型保持证明义务。

集合 $EE(tau)$ 可以看作一个谓词，_即_一元关系。它称为（一元）_逻辑关系_，因为它是按类型的结构归纳定义的。

==== 直接性质

- 按定义，$VV(tau) subset.eq EE(tau)$。
- $EE(tau)$ 在逆归约下封闭——按定义，_即_若 $M ev N$ 且 $N in EE(tau)$，则 $M in EE(tau)$。
- $EE(tau)$ 在归约下封闭：由合流性（归约是确定性的），若 $M ev N$ 且 $M ev V$，则 $N ev V$。
- 按 $EE(tau)$ 的定义，$EE(tau)$ 中任何项 $M$ 的归约都终止。

#[*正规化*] 因此，只剩下证明任何类型为 $tau$ 的项都属于 $EE(tau)$：

#lemma[若 $emptyset tack M : tau$，则 $M in EE(tau)$。]

证明是对 $M$（的定型推导）进行归纳。然而，抽象的情形需要一个针对开项的类似陈述。因此需要加强引理，_即_也给开项一个语义：对其自由变量的语义进行抽象，把类型为 $tau$ 的自由项变量解释为 $VV(tau)$ 中的_闭值_。

我们为开项定义一个语义判断 $Gamma models M : tau$，使得 $Gamma tack M : tau$ 蕴涵 $Gamma models M : tau$，并且
$emptyset models M : tau$ 表示 $M in EE(tau)$。

我们把环境 $Gamma$ 解释为_闭合代换_ $gamma$，_即_从项变量到_闭值_的映射：我们用 $gamma in GG(Gamma)$ 表示
$dom(gamma) = dom(Gamma)$，并且对所有 $x : tau in Gamma$ 有 $gamma(x) in VV(tau)$。然后，我们定义
$
  Gamma models M : tau quad limits(<==>)^"def" quad forall gamma in GG(Gamma), space gamma(M) in EE(tau)
$

#theorem(name: "基本引理")[若 $Gamma tack M : tau$，则 $Gamma models M : tau$。]

#corollary(name: "良类型项的终止性")[
  若 $emptyset tack M : tau$，则 $M in EE(tau)$。\
  也就是说，类型为 $tau$ 的良类型闭项求值为同类型的值。
]

#proof[
  对定型推导进行归纳。

  *常规情形*

  _情形 $Gamma tack tt : tB$ 或 $Gamma tack ff : tB$_：按定义，$tt, ff in VV(tB)$ 且 $VV(tB) subset.eq EE(tB)$。

  _情形 $Gamma tack x : tau$_：$gamma in GG(Gamma)$，因此 $gamma(x) in VV(tau) subset.eq EE(tau)$。

  _情形 $Gamma tack M_1 space M_2 : tau$_：

  由反演，$Gamma tack M_1 : tau_2 -> tau$ 且 $Gamma tack M_2 : tau_2$。

  设 $gamma in GG(Gamma)$。我们有 $gamma(M_1 space M_2) = (gamma M_1) space (gamma M_2)$。由归纳假设，有
  $Gamma models M_1 : tau_2 -> tau$ 和 $Gamma models M_2 : tau_2$。因此 $gamma M_1 in EE(tau_2 -> tau)$（*1*）且
  $gamma M_2 in EE(tau_2)$（*2*）。由 (1) 和 (2)，存在 $F in VV(tau_2 -> tau)$ 和 $V in VV(tau_2)$，使得 $gamma M_1 ev F$ 且 $gamma M_2 ev V$。按值调用先求函数、再求参数，故 $(gamma M_1) space (gamma M_2) ev F space V$。按函数类型的值关系定义，$F space V in EE(tau)$。由逆归约下的封闭性，$gamma(M_1 space M_2) in EE(tau)$。#footnote[译注　原文在函数尚未求值时先归约了参数，此处按第 2.2.2 节的求值顺序调整。]

  _情形 $Gamma tack sans("if") M sans("then") M_1 sans("else") M_2 : tau$_：对 $GG(Gamma)$ 中的 $gamma$，按 $gamma M$ 的求值进行情形分析。

  *有意思的情形*

  _情形 $Gamma tack lambda x : tau_1. M : tau_1 -> tau$_：

  设 $gamma in GG(Gamma)$。我们必须证明 $gamma(lambda x : tau_1. M) in EE(tau_1 -> tau)$（1）。也就是说，$lambda x : tau_1. gamma M in VV(tau_1 -> tau)$（_不失一般性_地可以假定 $x in.not dom(gamma)$）。设 $V in VV(tau_1)$，只需证明 $(lambda x : tau_1. gamma M) space V in EE(tau)$（2）。我们有 $(lambda x : tau_1. gamma M) space V ev (gamma M)[x |-> V] = gamma' M$，其中 $gamma'$ 是 $gamma[x |-> V] in GG(Gamma, x : tau_1)$（3）。由于 $Gamma, x : tau_1 tack M : tau$，由归纳假设有
  $Gamma, x : tau_1 models M : tau$。因此由 (3)，有 $gamma' M in EE(tau)$。由于 $EE(tau)$ 在逆归约下封闭，这证明了 (2)，从而完成了 (1) 的证明。
]

#[*变体*] 我们同时证明了_终止性_和_类型可靠性_。如果有不动点，终止性就不成立，但类型可靠性仍然成立。这时可以把证明改为采用如下定义：
$
  EE(tau) = {M : tau | forall N, M ev N ==> (N in VV(tau) or exists N', N --> N')}
$

#exercise[用这一语义证明类型可靠性。]

== 简单类型 $lambda$-演算中的观察等价

本讲余下的部分在很大程度上参考了 Harper (2012) 的讲义 _Practical foundations for programming languages_ 以及
Skorstengaard (2019) 的 _Introduction to Logical Relations_。也可以阅读更早的参考论文：
- _Types, Abstraction and Parametric Polymorphism_ Reynolds (1983)。
- _Parametric Polymorphism and Operational Equivalence_ Pitts (2000)。
- _Theorems for free!_ Wadler (1989)。

我们假定按值调用的操作语义（而不是 Harper (2012) 中的按名调用）。

#[*程序等价*] 观察等价回答的问题是：两个程序 $M$ 和 $N$ 何时是等价的？

等价至少应当包括一个程序归约到另一个程序的情形，或者更一般地，两个程序归约到同一个值的情形。但这够吗？遗憾的是不够：如果 $M$ 和 $N$ 是函数——因而本身就是值——怎么办？$lambda x. (x + x)$ 和 $lambda x. 2 * x$ 难道不也是等价的吗？是的，它们是等价的。事实上，如果两个函数应用于_等价的参数_时得到观察上_等价的结果_，它们就是观察等价的。不过，这样够一般吗？怎么才能确定？

我们只能_观察_完整_程序_的行为，_即_某个计算类型（例如布尔类型 #sf[B]，这是我们设定中唯一的计算类型）的闭项。因此我们定义：

#definition[
  _（行为等价）设闭程序 $M$ 和 $N$ 具有相同的基类型。称它们行为等价，记作 $M tilde.eq N$，当且仅当存在值 $V$ 使得 $M ev V$ 且 $N ev V$。_
]

为了比较其他类型的程序，我们把它们放进任意的_闭合_上下文中。由于我们经常处理成对的良类型程序，我们把
$Gamma tack M : tau and Gamma tack N : tau$ 简写为 $Gamma tack M, N : tau$。

#definition[
  _（观察等价）设 $Gamma tack M, N : tau$。我们说 $M$ 和 $N$ 是观察等价的，并写作
  $Gamma tack M tilde.equiv N : tau$，当且仅当对任意结果为基类型的闭合上下文，把它们分别放入其中所得的两个程序都行为等价。即，_
  $
    Gamma tack M tilde.equiv N : tau quad eq.delta quad
    forall cal(C) : (Gamma triangle.r tau) ~> (emptyset triangle.r tB), space cal(C)[M] tilde.eq cal(C)[N]
  $
]

#definition[
  _（上下文的定型）_
  $
    cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma) quad limits(<==>)^"def" quad
    (forall M, space Gamma tack M : tau ==> Delta tack cal(C)[M] : sigma)
  $
]

还有一个由一组定型规则给出的等价定义；要通过对定型推导归纳来证明某些性质，就需要用到它。

我们把 $emptyset tack M tilde.equiv N : tau$ 简写为 $M scripts(tilde.equiv)_tau N$。

#lemma[
  观察等价是最粗的一致同余，其中：
  - 若 $emptyset tack M equiv N : tB$ 蕴涵 $M tilde.eq N$，则关系 $equiv$ 是一致的。
  - 若关系 $equiv$ 是等价关系且在上下文下封闭，#text(style: "normal")[即]
    $
      Gamma tack M equiv N : tau and cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma) quad ==> quad
      Delta tack cal(C)[M] equiv cal(C)[N] : sigma
    $
    则它是一个同余。
]

#proof[
  _一致性_：按定义，使用空上下文。

  _同余性_：由上下文的组合性得出。

  _最粗性_：设 $equiv$ 是一个一致的同余。设 $Gamma tack M equiv N : tau$ 成立（1）。要证 $Gamma tack M tilde.equiv N : tau$。\
  设 $cal(C) : (Gamma triangle.r tau) ~> (emptyset triangle.r tB)$（2）。我们必须证明 $cal(C)[M] tilde.eq cal(C)[N]$。\
  由 (1)、(2) 及同余性可得 $emptyset tack cal(C)[M] equiv cal(C)[N] : tB$，再由一致性即得所求。#footnote[译注　此处使用闭合上下文，故结论的环境为空。原文写作 $Gamma$。另外，原文把编号 (1) 标在待证结论 $Gamma tack M tilde.equiv N : tau$ 上，译文按下文用法将其标在假设 $Gamma tack M equiv N : tau$ 上。]
]

#[*观察等价的问题*] 观察等价太难检验：它要对所有上下文进行量化（作为测试来说太多了），而许多上下文做的是相同的实验。

解决办法是利用类型来减少实验的数目：在基类型上定义并检验等价，再把这一定义机械地推广到其他类型。

逻辑关系提供了进行这类证明所需的工具。

#let r(x) = text(fill: red, x)
#let gr(x) = text(fill: luma(140), x)
#let Val = math.sans("Val")
#let Exp = math.sans("Exp")

== 简单类型 $lambda$-演算中的逻辑关系

=== 闭项的逻辑等价

一元逻辑关系把类型解释为该类型闭值上的谓词（_即_集合）。二元逻辑关系把类型解释为该类型闭值上的二元关系，_即_该类型中相关值序对的集合。

也就是说，$VV(tau)$ 是 $Val(tau) times Val(tau)$ 的子集，而 $VV(tau)$ 在逆归约下的闭包 $EE(tau)$ 是
$Exp(tau) times Exp(tau)$ 的子集#footnote[译注　原文误作“$italic("Expressions") tau times Exp(tau)$”。]。

#definition[
  _（闭项的逻辑等价）我们递归地定义类型 $tau$ 的值之间以及类型 $tau$ 的表达式之间的两个关系 $VV(tau)$ 和 $EE(tau)$：_
  $
    #r($VV(tB)$) & eq.delta {(tt, tt), (ff, ff)} \
    #r($VV(tau -> sigma)$) & eq.delta {(V_1, V_2) | #gr($V_1, V_2 : tau -> sigma and$) \
    & #h(3em) forall (W_1, W_2) in VV(tau), space (V_1 space W_1, V_2 space W_2) in #r($EE(sigma)$)} \
    #r($EE(tau)$) & eq.delta {(M_1, M_2) | #gr($M_1, M_2 : tau and$) \
    & #h(3em) exists (V_1, V_2) in #r($VV(tau)$), space M_1 ev V_1 and M_2 ev V_2}
  $
]

注意 $VV(dot)$ 与 $EE(dot)$ 之间的#r[（高亮显示的）]相互递归。下面我们省略灰色的类型约束#footnote[译注　原文在本章若干值的类型条件中把冒号写作 $tack$，译文统一采用 $V : tau$。]，_即_把它们当作集合
$VV(dot)$ 和 $EE(dot)$ 的全局条件。我们还把 $(M_1, M_2) in EE(tau)$ 写作 $M_1 scripts(tilde)_tau M_2$，把 $(V_1, V_2) in VV(tau)$
写作 $V_1 scripts(approx)_tau V_2$。

#[*不终止*] 在可能不终止的语言中，我们把 $EE(tau)$ 的定义改为
$
  #r($EE(tau)$) eq.delta {(M_1, M_2) mid(|) & #gr($M_1, M_2 : tau and$) \
  & (forall V_1, space M_1 ev V_1 ==> exists V_2, space M_2 ev V_2 and (V_1, V_2) in VV(tau)) \
  and & (forall V_2, space M_2 ev V_2 ==> exists V_1, space M_1 ev V_1 and (V_1, V_2) in VV(tau))}
$

#[*注记*] 在 $VV(tau -> sigma)$ 中，所有值都是函数#footnote[译注　原文误作 $VV(sigma -> sigma)$。]。因此，我们本可以_等价地_定义：
$
  #r($VV(tau -> sigma)$) eq.delta \{((lambda x : tau. M_1), (lambda x : tau. M_2)) mid(|) & #gr($(lambda x : tau. M_1), (lambda x : tau. M_2) : tau -> sigma and$) \
  & forall (W_1, W_2) in VV(tau), \
  & quad ((lambda x : tau. M_1) space W_1, (lambda x : tau. M_2) space W_2) in EE(sigma)\}
$
这一表述更显式，但不够简洁。

==== 闭项逻辑等价的性质

#[*归约下的封闭性*] 由定义以及归约的确定性可得：设 $M_1 ev N_1$ 且 $M_2 ev N_2$，并且 $(M_1, M_2) in EE(tau)$，_即_存在
$(V_1, V_2) in VV(tau)$（*1*）使得 $M_i ev V_i$。由于归约是确定性的，必有 $M_i ev N_i ev V_i$。这与 (1) 一起蕴涵
$(N_1, N_2) in EE(tau)$#footnote[译注　原文误作 $(N_1, M_2)$。]。

#[*逆归约下的封闭性*] 由 $EE(tau)$ 的构造直接可得。

#[*推论*]
- 若 $(M_1, M_2) in EE(tau -> sigma)$ 且 $(N_1, N_2) in EE(tau)$，则 $(M_1 space N_1, M_2 space N_2) in EE(sigma)$。
- 要证明 $(M_1, M_2) in EE(tau -> sigma)$，只需对所有 $(V_1, V_2) in VV(tau)$ 证明
  $(M_1 space V_1, M_2 space V_2) in EE(sigma)$。

#[*一致性*] $(scripts(tilde)_tB) subset.eq (tilde.eq)$。\
由 $EE(tB)$ 的定义和 $VV(tB) subset.eq (tilde.eq)$ 直接可得。

#lemma(name: "对称性与传递性")[
  逻辑等价是对称的和传递的（在任何给定类型上）。
]

注意_自反性远非显然_！它正是逻辑关系的基本引理。

#proof[
  我们对类型的结构作归纳，同时证明 $scripts(tilde)_tau$ 和 $scripts(approx)_tau$ 的对称性与传递性。对于 $scripts(tilde)_tau$，由 $scripts(approx)_tau$ 的传递性和对称性，证明是直接的。对于 $scripts(approx)_tau$，证明如下：

  _情形 $tau$ 为 $tB$_：结果由行为等价的对称性和传递性直接可得。

  _函数类型 $tau -> sigma$ 的情形_：

  由归纳假设，对称性和传递性在类型 $tau$ 和 $sigma$ 上成立。

  对于对称性，设 $V_1 scripts(approx)_(tau -> sigma) V_2$（*1*），我们必须证明 $V_2 scripts(approx)_(tau -> sigma) V_1$。设
  $W_1 scripts(approx)_tau W_2$。我们必须证明 $V_2 space W_1 scripts(tilde)_sigma V_1 space W_2$（*2*）。由类型 $tau$ 上的对称性，有
  $W_2 scripts(approx)_tau W_1$。由 (1)，有 $V_1 space W_2 scripts(tilde)_sigma V_2 space W_1$，而 (2) 由类型 $sigma$ 上 $tilde$ 的对称性得出。

  对于传递性，设 $V_1 scripts(approx)_(tau -> sigma) V_2$（*3*）且 $V_2 scripts(approx)_(tau -> sigma) V_3$（*4*）。为证明
  $V_1 scripts(approx)_(tau -> sigma) V_3$，我们设 $W_1 scripts(approx)_tau W_3$，并证明 $V_1 space W_1 scripts(tilde)_sigma V_3 space W_3$（*5*）。由 (3)，有 $V_1 space W_1 scripts(tilde)_sigma V_2 space W_3$（*6*）。由 $scripts(approx)_tau$ 的对称性和传递性，得到 $W_3 scripts(approx)_tau W_3$（*7*）。由 (4)，有 $V_2 space W_3 scripts(tilde)_sigma V_3 space W_3$（*8*）。于是 (5) 由对 (6) 和 (8) 应用 $scripts(tilde)_sigma$ 的传递性得出。

  _注意：(7) 并没有使用尚未证明的自反性：它来自 $W_3$ 已知与 $W_1$ 相关这一事实。_#footnote[译注　原文本证明中有若干笔误——$V_2 space M_1$ 应为 $V_2 space W_1$，由 (1) 所得应为 $V_1 space W_2 scripts(tilde)_sigma V_2 space W_1$，假设 $W_1 scripts(tilde)_tau W_3$ 应为 $W_1 scripts(approx)_tau W_3$，$scripts(tilde)_(tau_2)$ 应为 $scripts(tilde)_sigma$，最后的“(2)”应为“(5)”——译文已改正。]
]

=== 开项的逻辑等价 <gloss-bisubstitution>

当 $Gamma tack M_1, M_2 : tau$ 时，我们希望定义一个判断 $Gamma tack M_1 tilde M_2 : tau$，表示开项 $M_1$ 和 $M_2$ 在类型
$tau$ 上等价。

解决办法是用相关值的序对来解释 $dom(Gamma)$ 中的程序变量，并把定型上下文 $Gamma$ 解释为一组 bisubstitution。每个 $gamma$ 把类型指派 $x : tau$ 中的变量映射为类型 $tau$ 上的一对相关值：
$
  #r($GG(emptyset)$) & eq.delta {emptyset} \
  #r($GG(Gamma, x : tau)$) & eq.delta {gamma, x |-> (V_1, V_2) | gamma in GG(Gamma) and (V_1, V_2) in VV(tau)}
$
给定一个 bisubstitution $gamma$，我们用 $gamma_i$ 表示这样的代换：每当 $gamma$ 把 $x$ 映射到 $(V_1, V_2)$ 时，它把 $x$ 映射到 $V_i$。

#definition[
  _（开项的逻辑等价）_
  $
    Gamma tack M_1 tilde M_2 : tau quad limits(<==>)^"def" quad cases(
      Gamma tack M_1\, M_2 : tau,
      forall gamma in GG(Gamma)\, space (gamma_1 M_1, gamma_2 M_2) in EE(tau))
  $
  _我们也把 $emptyset tack M_1 tilde M_2 : tau$ 写作 $tack M_1 tilde M_2 : tau$ 或 $M_1 scripts(tilde)_tau M_2$。_
]

#lemma[开项逻辑等价是对称的和传递的。]

#proof[
  由定义以及闭项逻辑等价的对称性和传递性，证明是直接的。
]

#theorem(name: "自反性")[若 $Gamma tack M : tau$，则 $Gamma tack M tilde M : tau$。]

这也称为逻辑关系的基本引理。证明是对定型推导进行归纳，并用到相容性引理。

==== 相容性引理

#rules(
  rule(name: "C-True", $Gamma tack tt tilde tt : sans("bool")$),
  rule(name: "C-False", $Gamma tack ff tilde ff : sans("bool")$),
  rule(name: "C-If", $Gamma tack M_1 tilde M_2 : tB$, $Gamma tack N_1 tilde N_2 : tau$,
    $Gamma tack N'_1 tilde N'_2 : tau$,
    $Gamma tack sans("if") M_1 sans("then") N_1 sans("else") N'_1 tilde sans("if") M_2 sans("then") N_2 sans("else") N'_2 : tau$),
)
#rules(
  rule(name: "C-Var", $x : tau in Gamma$, $Gamma tack x tilde x : tau$),
  rule(name: "C-Abs", $Gamma, x : tau tack M_1 tilde M_2 : sigma$,
    $Gamma tack lambda x : tau. M_1 tilde lambda x : tau. M_2 : tau -> sigma$),
  rule(name: "C-App", $Gamma tack M_1 tilde M_2 : tau -> sigma$, $Gamma tack N_1 tilde N_2 : tau$,
    $Gamma tack M_1 space N_1 tilde M_2 space N_2 : sigma$),
)

#proof[
  每条规则都可以分别证明。#footnote[译注　原文在规则 #rule-name("C-True") 与 #rule-name("C-False") 中将布尔类型写作 $sans("bool")$，而本章其余各处（包括紧邻的 #rule-name("C-If")）均记作 $tB$。]

  _规则 #rule-name("C-Abs")_：设 $Gamma, x : tau tack M_1 tilde M_2 : sigma$（*1*）。我们证明
  $Gamma tack lambda x : tau. M_1 tilde lambda x : tau. M_2 : tau -> sigma$。设 $gamma$ 属于 $GG(Gamma)$。我们证明
  $(gamma_1 (lambda x : tau. M_1), gamma_2 (lambda x : tau. M_2)) in VV(tau -> sigma)$。设 $(V_1, V_2)$ 属于 $VV(tau)$。只需证明
  $(gamma_1 (lambda x : tau. M_1) space V_1, gamma_2 (lambda x : tau. M_2) space V_2) in EE(sigma)$（*2*）。

  令 $gamma'$ 为 $gamma, x |-> (V_1, V_2)$。我们有 $gamma'$ 属于 $GG(Gamma, x : tau)$。因此，由 (1)，有
  $(gamma'_1 M_1, gamma'_2 M_2)$ 属于 $EE(sigma)$，这证明了 (2)，因为 $EE(sigma)$ 在逆归约下封闭，而且
  $gamma_i (lambda x : tau. M_i) space V_i = (lambda x : tau. gamma_i (M_i)) space V_i ev (gamma_i M_i)[x |-> V_i] = gamma'_i M_i$。#footnote[译注　原文作 $gamma_i (lambda x : tau. M_i) space V_i = lambda x : tau. gamma_i (M_i) space V_i ev gamma_i M_i [x |-> V_i] = gamma'_i M_i$，未加括号；译文补上括号，以标明应用与代换的作用范围。]

  _规则 #rule-name("C-App")_：由前提、闭项逻辑等价关于应用的推论，以及代换对应用可分配这一事实得出。#footnote[译注　原文此处标题误作“规则 #rule-name("C-App") 和 #rule-name("C-If")”（#rule-name("C-If") 在下一段单独证明），并将前提误称为“归纳假设”。]

  我们必须证明 $Gamma tack M_1 space N_1 tilde M_2 space N_2 : sigma$（*3*）#footnote[译注　原文误作 $M_2 space M_2$。]。设 $gamma$ 属于 $GG(Gamma)$。由前提
  $Gamma tack M_1 tilde M_2 : tau -> sigma$ 和 $Gamma tack N_1 tilde N_2 : tau$，有 $(gamma_1 M_1, gamma_2 M_2)$ 属于
  $EE(tau -> sigma)$，$(gamma_1 N_1, gamma_2 N_2)$ 属于 $EE(tau)$。因此
  $(gamma_1 M_1 space gamma_1 N_1, gamma_2 M_2 space gamma_2 N_2)$，_即_
  $(gamma_1 (M_1 space N_1), gamma_2 (M_2 space N_2))$ 属于 $EE(sigma)$，这证明了 (3)。

  _规则 #rule-name("C-If")_：与应用的情形相似。\
  我们证明
  $Gamma tack sans("if") M_1 sans("then") N_1 sans("else") N'_1 tilde sans("if") M_2 sans("then") N_2 sans("else") N'_2 : tau$。设 $gamma$ 属于 $GG(Gamma)$#footnote[译注　原文误作 $GG(gamma)$。]。我们证明
  $(gamma_1 (sans("if") M_1 sans("then") N_1 sans("else") N'_1), gamma_2 (sans("if") M_2 sans("then") N_2 sans("else") N'_2))$
  属于 $EE(tau)$（*1*）。

  由前提 $Gamma tack M_1 tilde M_2 : tB$，有 $(gamma_1 M_1, gamma_2 M_2) in EE(tB)$。因此 $gamma_1 M_1 ev V$ 且 $gamma_2 M_2 ev V$，其中 $V$ 是 $tt$ 或 $ff$。#footnote[译注　原文漏写闭合代换 $gamma_1$ 与 $gamma_2$。]

  _情形 $V$ 为 $tt$_：此时
  $(sans("if") gamma_i M_i sans("then") gamma_i N_i sans("else") gamma_i N'_i) ev gamma_i N_i$，_即_
  $gamma_i (sans("if") M_i sans("then") N_i sans("else") N'_i) ev gamma_i N_i$。由前提 $Gamma tack N_1 tilde N_2 : tau$，有
  $(gamma_1 N_1, gamma_2 N_2)$ 属于 $EE(tau)$，而 (1) 由逆归约下的封闭性得出。

  _情形 $V$ 为 $ff$_：类似。

  _规则 #rule-name("C-True")、#rule-name("C-False") 和 #rule-name("C-Var")_：直接可得。
]

#proof(name: "自反性")[
  对 $Gamma tack M : tau$ 的证明进行归纳。所有情形都很容易。我们必须证明 $Gamma tack M tilde M : tau$：

  _情形 $M$ 为 $tt$ 或 $ff$_：由规则 #rule-name("C-True") 或规则 #rule-name("C-False") 直接可得。

  _情形 $M$ 为 $x$_：由规则 #rule-name("C-Var") 直接可得。

  _情形 $M$ 为条件式_：对条件和两个分支使用归纳假设，再应用规则 #rule-name("C-If")。#footnote[译注　原文未列出此情形。]

  _情形 $M$ 为 $M' space N$_：由定型规则 #rule-name("App") 的反演、归纳假设以及规则 #rule-name("C-App") 即得。

  _情形 $M$ 为 $lambda x : tau. N$_：由定型规则 #rule-name("Abs") 的反演、归纳假设以及规则 #rule-name("C-Abs") 即得。#footnote[译注　原文在此复用了待证判断 $Gamma tack M : tau$ 中的类型元变量 $tau$ 作为形参类型；为避免重名，此处应写作 $lambda x : tau_1. N$（此时 $tau = tau_1 -> tau_2$）。]
]

==== 逻辑关系的性质

#corollary[_（等价性）_开项逻辑关系是一个等价关系。]

#lemma[
  逻辑等价是一个同余。\
  若 $Gamma tack M tilde M' : tau$ 且 $cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma)$，则
  $Delta tack cal(C)[M] tilde cal(C)[M'] : sigma$。
]

#proof[
  对 $cal(C) : (Gamma triangle.r tau) ~> (Delta triangle.r sigma)$ 的证明进行归纳。

  证明与自反性的证明相似——但需要上下文定型推导的语法定义（这里从略），才能对上下文的定型推导进行归纳。
]

#theorem(name: "逻辑等价的可靠性")[
  逻辑等价蕴涵观察等价。若 $Gamma tack M tilde M' : tau$，则 $Gamma tack M tilde.equiv M' : tau$。
]

#proof[
  逻辑等价是一致的同余，因此包含于观察等价——最粗的一致同余——之中。
]

#theorem(name: "逻辑等价的完备性")[
  闭项的观察等价蕴涵逻辑等价。即 $(scripts(tilde.equiv)_tau) subset.eq (scripts(tilde)_tau)$。
]

#proof[
  对 $tau$ 进行归纳证明。

  _情形 #sf[B]_：在空上下文中，由一致性，$scripts(tilde.equiv)_tB$ 是行为等价 $tilde.eq$ 的子关系，而布尔闭项的行为等价与 $scripts(tilde)_tB$ 一致。

  _情形 $tau -> sigma$_：由观察等价的同余性得出。

  由假设，有 $M_1 scripts(tilde.equiv)_(tau -> sigma) M_2$（*1*）。为证明 $M_1 scripts(tilde)_(tau -> sigma) M_2$，我们设
  $V_1 scripts(approx)_tau V_2$（*2*），然后只需证明 $M_1 space V_1 scripts(tilde)_sigma M_2 space V_2$（*3*）。

  对 (2) 应用可靠性，得到 $V_1 scripts(tilde.equiv)_tau V_2$（*4*）。结合 (1) 与 (4)，由同余性可得
  $M_1 space V_1 scripts(tilde.equiv)_sigma M_2 space V_2$，由类型 $sigma$ 上的归纳假设，这蕴涵 (3)。
]

#exercise[
  （应用）令 $italic("not")$ 为 $lambda x : tB. sans("if") x sans("then") ff sans("else") tt$，令 $M$ 和 $M'$ 为表达式
  $lambda x : tB. lambda y : tau. lambda z : tau. sans("if") italic("not") x sans("then") y sans("else") z$
  和 $lambda x : tB. lambda y : tau. lambda z : tau. sans("if") x sans("then") z sans("else") y$。证明
  $M scripts(tilde.equiv)_(tB -> tau -> tau -> tau) M'$。
]

#[
  #show: upright-han
  #set text(style: "italic")
  #underline[解答]：只需证明当 $V_0 scripts(approx)_tB V'_0$（*1*）、$V_1 scripts(approx)_tau V'_1$（*2*）且 $V_2 scripts(approx)_tau V'_2$（*3*）时，$M space V_0 space V_1 space V_2 scripts(tilde)_tau M' space V'_0 space V'_1 space V'_2$。由逆归约，只需证明：$sans("if") italic("not") V_0 sans("then") V_1 sans("else") V_2 scripts(tilde)_tau sans("if") V'_0 sans("then") V'_2 sans("else") V'_1$（*4*）。由 (1)，只有两种情形：

  情形 $V_0 = V'_0 = tt$：此时 $italic("not") V_0 ev ff$，因此 (4) 的左式归约到 $V_2$，右式归约到 $V'_2$。于是 (4) 由 (3) 和逆归约下的封闭性得出。#footnote[译注　原文将两个条件式写作函数 $M$、$M'$，并漏写右侧结果的撇号。]

  情形 $V_0 = V'_0 = ff$：对称。
]

== System #sf[F] 中的逻辑关系

现在我们把观察等价和逻辑等价扩展到 System #sf[F]。
$ tau ::= dots | alpha | forall alpha. tau #h(5em) M ::= dots | Lambda alpha. M | M space tau $
我们把定型上下文写成 $Delta; Gamma$，其中 $Delta$ 绑定类型变量，$Gamma$ 绑定程序变量。上下文的定型变为
$cal(C) : (Delta; Gamma triangle.r tau) ~> (Delta'; Gamma' triangle.r tau')$。

#definition[
  _（观察等价）我们把 $Delta; Gamma tack M tilde.equiv N : tau$ 定义为_
  $
    forall cal(C) : (Delta; Gamma triangle.r tau) ~> (emptyset; emptyset triangle.r tB), space cal(C)[M] tilde.eq cal(C)[N]
  $
  _我们把 $emptyset; emptyset tack M tilde.equiv N : tau$ 写作 $M scripts(tilde.equiv)_tau N$（特别是当 $tau$、$M$ 和 $N$ 都是闭的时候）。_
]

=== 闭项的逻辑等价 <gloss-identity-extension>

对于闭项（没有自由程序变量），我们现在需要给出多态类型 $forall alpha. tau$ 的语义。遗憾的是，它不能用实例
$tau[alpha |-> sigma]$ 的语义来定义，因为语义是按类型归纳定义的。

变通的办法是在适当的环境中定义带开类型的项的语义，该环境把类型变量解释为闭类型上的关系（相关值序对的集合）。

这个关系也用来给出类型变量的语义。关键在于用异质关系解释类型变量，即关系两侧的值可以具有不同的类型。

我们用 $rho$ 表示闭类型。令 $cal(R)(rho_1, rho_2)$ 为闭类型 $rho_1$ 和 $rho_2$ 的值上的关系的集合，即
$cal(P)(Val(rho_1) times Val(rho_2))$。也可以进一步要求这些关系都是_可容许的_。可容许关系组成的子集记为
$cal(R)^♯ (rho_1, rho_2)$。在我们的设定中，可容许意味着在观察等价下封闭，即
$
  R in cal(R)^♯ (rho_1, rho_2) quad limits(<==>)^"def" quad
  forall (V_1, V_2) in R, space forall #r($W_1, W_2$), space #r($W_1$) scripts(tilde.equiv)_(rho_1) V_1 and #r($W_2$) scripts(tilde.equiv)_(rho_2) V_2 ==> #r($(W_1, W_2)$) in R
$
逻辑关系相对于观察等价的完备性需要可容许性，而逻辑关系的可靠性则不需要。如果只需要可靠性，有时选择不可容许的关系更方便。

#example[
  _$R_1 eq.delta {(tt, 0), (ff, 1)}$ 和 $R_2 eq.delta {(tt, 0)} union {(ff, n) | n in ZZ^*}$ 都是
  $cal(R)(tB, sans("int"))$ 中的可容许关系。相比之下，$R_3 eq.delta {(tt, lambda x : tau. 0), (ff, lambda x : tau. 1)}$ 属于
  $cal(R)(tB, tau -> sans("int"))$，但它不是可容许的。事实上，取 $M_0 eq.delta lambda x : tau. (lambda z : sans("int"). z) space 0$，我们有 $M_0 scripts(tilde.equiv)_(tau -> sans("int")) lambda x : tau. 0$，但 $(tt, M_0)$ 不属于 $R_3$。_
]

#[*类型环境的解释*] 我们用形如 $(rho_1, rho_2, R)$ 的三元组来解释类型变量 $alpha$，其中 $R in cal(R)(rho_1, rho_2)$。我们用
$eta$ 表示从类型变量到这类三元组的映射。给定一个类型变量列表 $Delta$，我们把 $Delta$ 的解释的集合 $DD(Delta)$ 定义为：
$
  #r($DD(emptyset)$) & eq.delta {emptyset} \
  #r($DD(Delta, alpha)$) & eq.delta {eta, alpha |-> (rho_1, rho_2, R) | eta in DD(Delta) and R in cal(R)(rho_1, rho_2)}
$

#let nat = math.sans("nat")
#definition(name: "闭项的逻辑等价")[
  $
    #r($VV(alpha)_eta$) & eq.delta eta_R (alpha) \
    #r($VV(forall alpha. tau)_eta$) & eq.delta {(V_1, V_2) | #gr($V_1 : eta_1 (forall alpha. tau) and V_2 : eta_2 (forall alpha. tau) and$) \
    & #h(3em) forall rho_1, rho_2, R in cal(R)(rho_1, rho_2), (V_1 space rho_1, V_2 space rho_2) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))} \
    #r($VV(tB)_eta$) & eq.delta {(tt, tt), (ff, ff)} \
    #r($VV(tau -> sigma)_eta$) & eq.delta {(V_1, V_2) | #gr($V_1 : eta_1 (tau -> sigma) and V_2 : eta_2 (tau -> sigma) and$) \
    & #h(3em) forall (W_1, W_2) in VV(tau)_eta, space (V_1 space W_1, V_2 space W_2) in EE(sigma)_eta} \
    \
    #r($EE(tau)_eta$) & eq.delta {(M_1, M_2) | #gr($M_1 : eta_1 tau and M_2 : eta_2 tau and$) \
    & #h(3em) exists (V_1, V_2) in VV(tau)_eta, M_1 ev V_1 and M_2 ev V_2} \
    \
    #r($GG(emptyset)_eta$) & eq.delta {emptyset} \
    #r($GG(Gamma, x : tau)_eta$) & eq.delta {gamma, x |-> (V_1, V_2) | gamma in GG(Gamma)_eta and (V_1, V_2) in VV(tau)_eta}
  $
]

注意实际上只有两个新情形 $VV(alpha)_eta$ 和 $VV(forall alpha. tau)_eta$；其他情形只是在前面的定义中加上环境 $eta$（这里用高亮排版来强调这一细微差别）。

再次注意，解释 $forall alpha. tau$ 时，所选的两个类型 $rho_1$ 和 $rho_2$ 可以不同。解释 $alpha$ 的是 $cal(R)(rho_1, rho_2)$ 中的关系，它的元素是这两个类型的值所组成的序对。

#definition[
  _（开项的逻辑等价）我们说 $Delta; Gamma tack M tilde M' : tau$，当且仅当_#footnote[译注　原文第二个条件中的项写作 $M_1$、$M_2$，与判断中的 $M$、$M'$ 不一致，此处已统一。]
  $
    and cases(
      Delta\; Gamma tack M\, M' : tau,
      forall eta in DD(Delta)\, space forall gamma in GG(Gamma)_eta\, space (eta_1 (gamma_1 M), eta_2 (gamma_2 M')) in EE(tau)_eta)
  $
]

我们也把 $tack M_1 tilde M_2 : tau$（_即_ $emptyset; emptyset tack M_1 tilde M_2 : tau$）写作 $M_1 scripts(tilde)_tau M_2$。此时 $tau$
是一个闭类型，$M_1$ 和 $M_2$ 是类型为 $tau$ 的闭项；因此，这与前面的定义一致，即 $(M_1, M_2)$ 属于 $EE(tau)_emptyset$，后者仍可简写为 $EE(tau)$。

#lemma(name: "组合性")[\
  设 $Delta tack sigma$、$Delta, alpha tack tau$ 且 $eta in DD(Delta)$。则
  $VV(tau[alpha |-> sigma])_eta = VV(tau)_(eta, alpha |-> (eta_1 sigma, eta_2 sigma, VV(sigma)_eta))$。
]

#proof[
  记 $theta = [alpha |-> sigma]$、$R = VV(sigma)_eta$、$eta^alpha = eta, alpha |-> (eta_1 sigma, eta_2 sigma, R)$。我们通过对 $tau$
  归纳证明 $VV(tau theta)_eta = VV(tau)_(eta^alpha)$。

  _情形 $tau$ 为 $alpha$_：右侧 $VV(alpha)_(eta^alpha)$ 按定义是 $eta_R^alpha (alpha) = R = VV(sigma)_eta$，正好等于左侧。若 $tau$ 是其他类型变量，则代换与环境扩展均不改变其解释。#footnote[译注　“若 $tau$ 是其他类型变量……”一句为译者补充，原文只讨论了 $tau$ 为 $alpha$ 的情形。]

  _情形 $tau$ 为 $tau_1 -> tau_2$_：由于 $(tau_1 -> tau_2) theta$ 是 $tau_1 theta -> tau_2 theta$，左侧是
  $VV(tau_1 theta -> tau_2 theta)_eta$，_即_按定义：
  $ {(V_1, V_2) | forall (W_1, W_2) in VV(tau_1 theta)_eta, (V_1 space W_1, V_2 space W_2) in EE(tau_2 theta)_eta} $
  由归纳假设，我们可以把 $VV(tau_1 theta)_eta$ 替换为 $VV(tau_1)_(eta^alpha)$，把 $EE(tau_2 theta)_eta$ 替换为
  $EE(tau_2)_(eta^alpha)$，这恰好给出右侧 $VV(tau_1 -> tau_2)_(eta^alpha)$ 的定义。

  _情形 $tau$ 为 $tB$_：两边都等于 $VV(tB)$。

  _情形 $tau$ 为 $forall beta. tau_0$_：经绑定变量换名，可设 $beta != alpha$ 且 $beta$ 不在 $sigma$ 中自由出现。#footnote[译注　原文只写“Assume $alpha != beta$”；“经绑定变量换名”和“$beta$ 不在 $sigma$ 中自由出现”为译者补充，以保证代换不捕获变量。]由于 $theta(forall beta. tau_0)$ 此时是
  $forall beta. theta tau_0$，左侧是 $VV(forall beta. tau_0 theta)_eta$，按定义它是：
  $
    {(V_1, V_2) | forall rho_1, rho_2, forall S in cal(R)(rho_1, rho_2), (V_1 space rho_1, V_2 space rho_2) in EE(tau_0 theta)_(eta, beta |-> (rho_1, rho_2, S))}
  $
  由于 $R$ 和 $S$ 是闭类型之间的关系，扩展 $alpha |-> (eta_1 sigma, eta_2 sigma, R)$ 与 $beta |-> (rho_1, rho_2, S)$ 可交换。因此，由归纳假设，我们可以把 $EE(tau_0 theta)_(eta, beta |-> (rho_1, rho_2, S))$ 替换为 $EE(tau_0)_(eta^alpha, beta |-> (rho_1, rho_2, S))$，这就给出了右侧的定义。#footnote[译注　原文本情形中多处把 $beta$ 写作 $alpha$，并把扩展写作 $alpha |-> (tau_1, tau_2, R)$、$EE(sigma theta, beta)_eta$；此外，原文还把 $R$ 写作 $R(alpha)$。译文已按引理统一这些记号，并为函数类型和全称类型的组成部分另取了变量名。]
]

#theorem(name: "自反性，也称基本引理")[\
  若 $Delta; Gamma tack M : tau$，则 $Delta; Gamma tack M tilde M : tau$。
]

基本引理不需要可容许性。

#proof[
  对 $Delta; Gamma tack M : tau$ 的定型推导进行归纳，使用相容性引理。
]

#lemma(name: "相容性引理")[
  先将前面的相容性引理推广到带类型变量的上下文 $Delta; Gamma$。#footnote[译注　原文作“We redefined previous the lemmas to work in a typing context of the form $Delta, Gamma$”，语句不通且分隔符与本章记号不一致，此处按 $Delta; Gamma$ 意译。]此外，我们有：
  #rules(
    rule(name: "C-Tabs", $Delta, alpha; Gamma tack M_1 tilde M_2 : tau$,
      $Delta; Gamma tack Lambda alpha. M_1 tilde Lambda alpha. M_2 : forall alpha. tau$),
    rule(name: "C-Tapp", $Delta; Gamma tack M_1 tilde M_2 : forall alpha. tau$, $Delta tack sigma$,
      $Delta; Gamma tack M_1 space sigma tilde M_2 space sigma : tau[alpha |-> sigma]$),
  )
]

#proof[
  我们分别证明每条规则。在每种情形中，类型条件都可以照搬相应的定型规则直接得出。

  _规则 #rule-name("C-Tabs")_：设 $Delta, alpha; Gamma tack M_1 tilde M_2 : tau$（*1*）。我们证明
  $Delta; Gamma tack Lambda alpha. M_1 tilde Lambda alpha. M_2 : forall alpha. tau$#footnote[译注　原文误作 $Lambda alpha. N tilde Lambda alpha. N$。]。

  设 $eta in DD(Delta)$ 且 $gamma in GG(Gamma)_eta$。我们证明
  $(eta_1 (gamma_1 (Lambda alpha. M_1)), eta_2 (gamma_2 (Lambda alpha. M_2))) in EE(forall alpha. tau)_eta$，_即_对任意两个 ground type
  $rho_1$ 和 $rho_2$ 以及 $R in cal(R)(rho_1, rho_2)$，$((eta_1 (gamma_1 (Lambda alpha. M_1))) space rho_1, (eta_2 (gamma_2 (Lambda alpha. M_2))) space rho_2) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))$
  （*2*）。

  经约束类型变量换名，可设 $alpha$ 对 $eta$ 和 $Gamma$ 都是新鲜的。于是 $(eta_i (gamma_i (Lambda alpha. M_i))) space rho_i$ 等于
  $eta_i ((Lambda alpha. gamma_i M_i) space rho_i)$，它归约到 $eta_i (gamma_i (M_i [alpha |-> rho_i]))$，_即_
  $eta'_i (gamma_i (M_i))$，其中 $eta'$ 是 $eta, alpha |-> (rho_1, rho_2, R)$。

  由于 $eta' in DD(Delta, alpha)$#footnote[译注　原文此处把类型扩展写在代换 $gamma$ 上，并误作 $eta_1$、$gamma'_i in DD(Delta, alpha)$；这里扩展的是类型环境 $eta$，新鲜性也针对类型变量。]，对 (1) 应用归纳假设，我们有
  $(eta'_1 (gamma_1 (M_1)), eta'_2 (gamma_2 (M_2))) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))$，由此通过逆归约下的封闭性得出 (2)。

  _规则 #rule-name("C-Tapp")_：设 $Delta; Gamma tack M_1 tilde M_2 : forall alpha. tau$（*1*）且 $Delta tack sigma$。我们证明
  $Delta; Gamma tack M_1 space sigma tilde M_2 space sigma : tau[alpha |-> sigma]$。设 $eta in DD(Delta)$ 且
  $gamma in GG(Gamma)_eta$。我们只需证明 $(eta_1 gamma_1 (M_1 space sigma), eta_2 gamma_2 (M_2 space sigma))$ 属于
  $EE(tau[alpha |-> sigma])_eta$（*2*）。由 (1)，有 $(eta_1 gamma_1 M_1, eta_2 gamma_2 M_2)$ 属于 $EE(forall alpha. tau)_eta$。按定义，这蕴涵 $((eta_1 gamma_1 M_1) space (eta_1 sigma), (eta_2 gamma_2 M_2) space (eta_2 sigma))$，_即_
  $(eta_1 gamma_1 (M_1 space sigma), eta_2 gamma_2 (M_2 space sigma))$ 属于 $EE(tau)_(eta')$，其中 $eta'$ 是
  $eta, alpha |-> (eta_1 sigma, eta_2 sigma, VV(sigma)_eta)$，这_由组合性_恰好证明了 (2)。（注意，由推论 40，如果我们在可容许性假设下工作，这个关系是可容许的。）

  _其他规则_：其证明与闭类型情形中的相应规则非常相似。
]

#theorem(name: "逻辑等价的可靠性")[
  逻辑等价蕴涵观察等价。即，若 $Delta; Gamma tack M_1 tilde M_2 : tau$，则
  $Delta; Gamma tack M_1 tilde.equiv M_2 : tau$。
]

#lemma(name: "观察等价替换")[
  在可容许性条件下，若 $(M_1, M_2) in EE(tau)_eta^♯$ 且 $M_1 scripts(tilde.equiv)_(eta_1 tau) N_1$ 且
  $M_2 scripts(tilde.equiv)_(eta_2 tau) N_2$，则 $(N_1, N_2) in EE(tau)_eta^♯$。
]

#proof[
  由对称性，只需在 $N_2$ 就是 $M_2$ 时证明它：$N_1$ 就是 $M_1$ 的情形是对称的，而一般情形可以通过两次应用该引理归结为这两种情形。

  我们设 $(M_1, M_2) in EE(tau)_eta^♯$（*1*）且 $M_1 scripts(tilde.equiv)_(eta_1 tau) N_1$（*2*）。我们通过对 $tau$ 归纳证明
  $(N_1, M_2) in EE(tau)_eta^♯$（*3*）。

  _情形 $tau$ 为 $forall alpha. sigma$_：设 $R in cal(R)^♯ (rho_1, rho_2)$。令 $eta^alpha$ 为 $eta, alpha |-> (rho_1, rho_2, R)$。只需证明 $(N_1 space rho_1, M_2 space rho_2)$ 属于 $EE(sigma)_(eta^alpha)^♯$（*4*）。由 (1)，有 $(M_1 space rho_1, M_2 space rho_2)$
  属于 $EE(sigma)_(eta^alpha)^♯$。对 (2) 应用同余性，有 $N_1 space rho_1 scripts(tilde.equiv)_(eta_1^alpha sigma) M_1 space rho_1$。于是 (4) 由类型 $sigma$ 上的归纳假设得出。

  _情形 $tau$ 为 $alpha$_：我们知道 $(M_1, M_2)$ 归约到 $VV(alpha)_eta^♯$ 中的一对 $(V_1, V_2)$，_即_ $eta_R (alpha)$，按假设它是可容许的，_即_在（值之间的）观察等价下封闭。因此，我们只需证明 $V scripts(tilde.equiv)_(eta_1 alpha) V_1$，其中 $V$ 满足 $N_1 ev V$。这由
  $N_1 scripts(tilde.equiv)_(eta_1 alpha) M_1$ 得出，因为闭项的观察等价在归约下封闭。

  _情形 $tau$ 为 $tB$_：按定义，$EE(tB)_eta^♯$ 不依赖于 $eta$，等于 $scripts(tilde.eq)_tB$，它包含于 $scripts(tilde.equiv)_tB$，并且具有传递性。#footnote[译注　原文此处将包含方向写反：由假设 $M_1 scripts(tilde.eq)_tB M_2$ 与 $M_1 scripts(tilde.equiv)_tB N_1$ 推导 $N_1 scripts(tilde.eq)_tB M_2$ 时，需要的是相反的包含关系 $(scripts(tilde.equiv)_tB) subset.eq (scripts(tilde.eq)_tB)$（即观察等价在布尔基类型上的一致性，二者在类型 $tB$ 的闭项上重合），再结合 $scripts(tilde.eq)_tB$ 的对称性与传递性得出结论。]

  _情形 $tau$ 为 $sigma' -> sigma$_：设 $(V_1, V_2)$ 属于 $VV(sigma')_eta^♯$（*5*）。只需证明 $(N_1 space V_1, M_2 space V_2)$
  属于 $EE(sigma)_eta^♯$（*6*）。由 (1)，有 $(M_1 space V_1, M_2 space V_2)$ 属于 $EE(sigma)_eta^♯$。对 (2) 应用同余性，有
  $N_1 space V_1 scripts(tilde.equiv)_(eta_1 (sigma)) M_1 space V_1$。于是 (6) 由归纳假设得出，因为在 $EE(sigma)_eta^♯$ 中可以作观察等价替换。#footnote[译注　原文本证明的全称情形要证的 (4) 误写为 $(M_1 space rho_1, M_2 space rho_2)$、并混用 $eta_alpha$ 与 $eta^alpha$；箭头情形把 $(V_1, V_2)$ 的所属误作 $EE(sigma')$、把 (1) 的结论误作 $EE(sigma')$。译文已改正。]
]

#corollary[
  在可容许性条件下，关系 $VV(tau)_eta^♯$ 是 $cal(R)(eta_1 tau, eta_2 tau)$ 中的一个可容许关系。
]

需要可容许性时，这有助于构造可容许关系。

#lemma(name: "观察等价下的封闭性")[
  在可容许性条件下，若 $Delta; Gamma tack M_1 scripts(tilde)^♯ M_2 : tau$ 且 $Delta; Gamma tack M_1 tilde.equiv N_1 : tau$ 且
  $Delta; Gamma tack M_2 tilde.equiv N_2 : tau$，则 $Delta; Gamma tack N_1 scripts(tilde)^♯ N_2 : tau$。
]

下面将用这个引理证明逻辑等价的完备性。#footnote[译注　原文作“This lemma is use in the proof of correctness of logical equivalence”（正确性）；该引理实际用于下面完备性定理的证明，故译作“完备性”。]

#proof[
  由对称性，只需在 $N_2$ 就是 $M_2$ 时证明它：$N_1$ 就是 $M_1$ 的情形是对称的，而一般情形可以通过两次应用该引理归结为这两种情形。

  证明是对 $tau$ 进行归纳。

  设 $Delta; Gamma tack M_1 scripts(tilde)^♯ M_2 : tau$（*1*）且 $Delta; Gamma tack N_1 tilde.equiv M_1 : tau$（*2*）。设 $eta$ 属于
  $DD(Delta)$，$gamma$ 属于 $GG(Gamma)_eta^♯$。我们要证明 $(eta_1 gamma_1 N_1, eta_2 gamma_2 M_2)$ 属于 $EE(tau)_eta^♯$（*3*）。

  令 $cal(C)$ 为上下文 $(Lambda Delta. lambda Gamma. [thin]) space eta_1 (Delta) space gamma_1 (Gamma)$，其中 $eta_1 Delta$ 和
  $gamma_1 Gamma$ 是按适当的（_即_逆序）顺序排列的 ground type 序列和相应类型的闭值序列。我们有
  $cal(C) : (Delta; Gamma triangle.r tau) ~> (emptyset; emptyset triangle.r eta_1 tau)$。于是由 (2) 得
  $cal(C)[N_1] scripts(tilde.equiv)_(eta_1 tau) cal(C)[M_1]$，这蕴涵 $eta_1 gamma_1 N_1 scripts(tilde.equiv)_(eta_1 tau) eta_1 gamma_1 M_1$，因为闭项的观察等价在归约下封闭。由 (1)，有 $(eta_1 gamma_1 M_1, eta_2 gamma_2 M_2)$ 属于 $EE(tau)_eta^♯$。对这两对闭项应用观察等价替换引理，即得 (3)。#footnote[译注　(2) 是开项在 $tau$ 上的观察等价，闭合上下文将其变为 $eta_1 tau$ 上的观察等价，原文混用了这两处的类型。]
]

#theorem(name: "逻辑等价的完备性")[
  在可容许性条件下，观察等价蕴涵逻辑等价。\
  若 $Delta; Gamma tack M_1 tilde.equiv M_2 : tau$，则 $Delta; Gamma tack M_1 scripts(tilde)^♯ M_2 : tau$。
]

特别地，对闭类型 $tau$ 有 $(scripts(tilde.equiv)_tau) subset.eq (scripts(tilde)_tau^♯)$。

#proof[
  设 $Delta; Gamma tack M_1 tilde.equiv M_2 : tau$。由基本引理，有 $Delta; Gamma tack M_1 scripts(tilde)^♯ M_1 : tau$。再由观察等价替换把右侧的 $M_1$ 换成 $M_2$，即得 $Delta; Gamma tack M_1 scripts(tilde)^♯ M_2 : tau$。#footnote[译注　原文本证明写作 $Delta, Gamma tack M_1 tilde M_2 : tau$ 和 $Delta, Gamma tack M_1 tilde M_1 : tau$（逗号代替分号，且未标 $♯$），句子也只是把结论、基本引理和“respect for observation equivalence”并列；译文统一了记号并按推理顺序重述。]
]

#[*注记*] 完备性需要可容许性，而可靠性不需要。（$scripts(tilde)^♯$ 表示要求可容许性——对所有关系——时的 $tilde$。）

作为特例，对于闭项，我们有 $M_1 scripts(tilde)_tau^♯ M_2$ 当且仅当 $M_1 scripts(tilde.equiv)_tau M_2$。

#lemma(name: "外延性")[
  - $M_1 scripts(tilde.equiv)_(tau -> sigma) M_2 <==> forall V in Val(tau), space M_1 space V scripts(tilde.equiv)_sigma M_2 space V <==> forall N in Exp(tau), space M_1 space N scripts(tilde.equiv)_sigma M_2 space N$
  - $M_1 scripts(tilde.equiv)_(forall alpha. tau) M_2 <==> forall rho, space M_1 space rho scripts(tilde.equiv)_(tau[alpha |-> rho]) M_2 space rho$。
]

外延性的陈述不需要可容许性——它不涉及逻辑等价——但证明需要可容许性，因为证明依赖于_观察等价替换引理_。

#proof[
  我们在可容许性下进行推理（记号中保持隐式）。值抽象情形中最右边的等价来自 $EE(tau)$ 在归约和逆归约下的封闭性。

  两种情形的正方向都由 $tilde.equiv$ 的同余性得出。反方向如下：

  _值抽象_：只需证明 $M_1 scripts(tilde)_(tau -> sigma) M_2$。也就是说，设 $V_1 scripts(approx)_tau V_2$（*1*），我们证明
  $M_1 space V_1 scripts(tilde)_sigma M_2 space V_2$（*2*）。由假设，有 $M_1 space V_1 scripts(tilde.equiv)_sigma M_2 space V_1$（*3*）。由_基本引理_，有 $M_2 scripts(tilde)_(tau -> sigma) M_2$。因此，由 (1)（把它读作逻辑等价），我们推出 $M_2 space V_1 scripts(tilde)_sigma M_2 space V_2$。我们由_观察等价替换引理_结合 (3) 得出 (2)。

  _类型抽象_：只需证明 $M_1 scripts(tilde)_(forall alpha. tau) M_2$。也就是说，给定 $R in cal(R)(rho_1, rho_2)$，我们证明
  $(M_1 space rho_1, M_2 space rho_2) in EE(tau)_(alpha |-> (rho_1, rho_2, R))$（*4*）。由假设，有
  $M_1 space rho_1 scripts(tilde.equiv)_(tau[alpha |-> rho_1]) M_2 space rho_1$（*5*）。由_基本引理_，有
  $M_2 scripts(tilde)_(forall alpha. tau) M_2$。因此，有 $(M_2 space rho_1, M_2 space rho_2) in EE(tau)_(alpha |-> (rho_1, rho_2, R))$。我们由
  _观察等价替换引理_结合 (5) 得出 (4)。
]

#[*Identity extension*] 设代换 $theta$ 把每个类型变量映为一个 ground type。对每个 $alpha$，令 $R_alpha$ 为 $scripts(tilde.equiv)_(alpha theta)$ 在
$Val(alpha theta) times Val(alpha theta)$ 上的限制，令 $eta(alpha) = (alpha theta, alpha theta, R_alpha)$。#footnote[译注　原文只写了单个关系 $R$ 与 $eta : alpha |-> (alpha theta, alpha theta, R)$；当 $tau$ 含多个自由类型变量时，应对每个变量分别取关系。]则 $EE(tau)_eta$ 等于
$scripts(tilde.equiv)_(tau theta)$——假定可容许性。

证明使用观察等价替换引理。

== 应用

#exercise(name: [$forall alpha. alpha -> alpha$ 的居留项])[
  若 $M : forall alpha. alpha -> alpha$，则 $M scripts(tilde.equiv)_(forall alpha. alpha -> alpha) italic("id")$，其中
  $italic("id") eq.delta Lambda alpha. lambda x : alpha. x$。
]
#[
  #set par(first-line-indent: 0pt)
  #underline[解答]：由_外延性_，只需证明对任意 $rho$ 和 $V : rho$，有 $M space rho space V scripts(tilde.equiv)_rho italic("id") space rho space V$。事实上，由逆归约下的封闭性，只需证明 $M space rho space V scripts(tilde.equiv)_rho V$（*1*）。

  由_参数性_，有 $M scripts(tilde)_(forall alpha. alpha -> alpha) M$（*2*）。考虑 $cal(R)(rho, rho)$ 中等于 ${(V, V)}$ 的 $R$，令 $eta$ 为
  $[alpha |-> (rho, rho, R)]$。由于 $R(V, V)$，按定义有 $(V, V) in VV(alpha)_eta$。因此，由 (2)，有
  $(M space rho space V, M space rho space V) in EE(alpha)_eta$，这意味着表达式对 $(M space rho space V, M space rho space V)$ 归约到
  $R$ 中的一对值，特别地，$M space rho space V$ 归约到 $V$，这蕴涵 (1)。
]

#exercise(name: [$forall alpha. alpha -> alpha -> alpha$ 的居留项])[
  记 $sigma = forall alpha. alpha -> alpha -> alpha$。#footnote[译注　“记 $sigma = forall alpha. alpha -> alpha -> alpha$”为译者补充；原文直接在 $scripts(tilde.equiv)_sigma$ 中使用 $sigma$ 而未定义。]若 $M : sigma$，则要么
  $M scripts(tilde.equiv)_sigma W_1 eq.delta Lambda alpha. lambda x_1 : alpha. lambda x_2 : alpha. x_1$，要么
  $M scripts(tilde.equiv)_sigma W_2 eq.delta Lambda alpha. lambda x_1 : alpha. lambda x_2 : alpha. x_2$。
]
#[
  #set par(first-line-indent: 0pt)
  #underline[解答]：由_外延性_，只需证明对 $i = 1$ 或 $i = 2$ 之一，对任意闭类型 $rho$ 以及 $V_1, V_2 : rho$，有
  $M space rho space V_1 space V_2 scripts(tilde.equiv)_rho W_i space rho space V_1 space V_2$，或者由逆归约下的封闭性，只需证明
  $M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_i$（*1*）#footnote[译注　原文误作 $scripts(tilde.equiv)_sigma$。]，因为 $W_i space rho space V_1 space V_2$ 归约到 $V_i$。

  固定 $rho$ 和 $V_1, V_2 : rho$。考虑 $cal(R)(tB, rho)$ 中等于 ${(tt, V_1), (ff, V_2)}$ 的 $R$，令 $eta$ 为 $alpha |-> (tB, rho, R)$。由于 $R(tt, V_1)$，有 $(tt, V_1) in VV(alpha)_eta$，类似地 $(ff, V_2) in VV(alpha)_eta$。由参数性，有 $(M, M) in EE(sigma)$。因此，$(M space tB space tt space ff, M space rho space V_1 space V_2) in EE(alpha)_eta$，这意味着
  $(M space tB space tt space ff, M space rho space V_1 space V_2)$ 归约到 $R$ 中的一对值，_即_ $(tt, V_1)$ 或 $(ff, V_2)$ 之一，这蕴涵：
  $
    "要么" & quad M space tB space tt space ff scripts(tilde.equiv)_tB tt and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1 \
    "要么" & quad M space tB space tt space ff scripts(tilde.equiv)_tB ff and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_2
  $
  总之，我们证明了
  $
    forall rho, V_1, V_2, quad or.big cases(
      M space tB space tt space ff scripts(tilde.equiv)_tB tt and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1,
      M space tB space tt space ff scripts(tilde.equiv)_tB ff and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_2)
  $
  然而，$M space tB space tt space ff$ 与 $rho$、$V_1$ 和 $V_2$ 无关，又因为 $tt tilde.equiv.not ff$，两个分支互斥，所以选择哪个分支实际上与 $rho$、$V_1$ 和 $V_2$ 无关。因此，我们也有：
  $
    or.big cases(
      forall rho\, V_1\, V_2\, quad M space tB space tt space ff scripts(tilde.equiv)_tB tt and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1,
      forall rho\, V_1\, V_2\, quad M space tB space tt space ff scripts(tilde.equiv)_tB ff and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_2)
  $
  即 (1)。

  _*注记* 注意，证明也可以选择类型为 #text(style: "normal")[#sf[nat]] 的 $0$ 和 $1$，甚至类型为 $sigma$ 的 $W_1$ 和 $W_2$，来代替类型为 #text(style: "normal")[#sf[B]] 的 #text(style: "normal")[#sf[tt]] 和 #text(style: "normal")[#sf[ff]]。_
]

#exercise(name: [$forall alpha. (alpha -> alpha) -> alpha -> alpha$ 的居留项])[
  令 #text(style: "normal")[$nat$] 为 $forall alpha. (alpha -> alpha) -> alpha -> alpha$。\
  若 $M : nat$，则对某个自然数 $n$ 有 $M scripts(tilde.equiv)_nat N_n$，其中
  $N_n eq.delta Lambda alpha. lambda f : alpha -> alpha. lambda x : alpha. f^n space x$。\
  （也就是说，$nat$ 的居留项就是 Church 自然数。）
]
#[
  #set par(first-line-indent: 0pt)
  #let tZ = math.upright(math.sans(symbol("Z")))
  #let tS = math.upright(math.sans(symbol("S")))
  #underline[解答]：由_外延性_，只需证明存在 $n$，使得对任意闭类型 $rho$ 以及闭值 $V_1 : rho -> rho$ 和 $V_2 : rho$，有
  $M space rho space V_1 space V_2 scripts(tilde.equiv)_rho N_n space rho space V_1 space V_2$，或者由逆归约下的封闭性，$M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1^n space V_2$（*1*）。

  固定 $rho$、$V_1 : rho -> rho$ 和 $V_2 : rho$。令 $tZ = N_0 : nat$，并令 $tS : nat -> nat$ 为 Church 后继函数 $lambda n : nat. Lambda alpha. lambda f : alpha -> alpha. lambda x : alpha. f space (n space alpha space f space x)$。#footnote[译注　原文用未定义的 $M_0 space nat$ 和 $M_2 space nat$ 指代零和后继函数。下文的关系取迭代表达式求值所得的值对。]定义 $R in cal(R)(nat, rho)$ 为
  $ R = {(U, W) | exists k in NN, space tS^k space tZ ev U and V_1^k space V_2 ev W} $
  并令 $eta$ 为 $alpha |-> (nat, rho, R)$。

  我们有 $(tZ, V_2) in VV(alpha)_eta$（*2*）。我们还有 $(tS, V_1) in VV(alpha -> alpha)_eta$（*3*）（这是证明的关键）。
  #text(fill: luma(130))[事实上，设 $(W_1, W_2)$ 属于 $VV(alpha)_eta$，即对某个 $k$ 有 $tS^k space tZ ev W_1$ 和 $V_1^k space V_2 ev W_2$。那么 $(tS space W_1, V_1 space W_2)$ 求值得到的值对与第 $k + 1$ 次迭代所得的值对相同，属于 $R$，故这一表达式对属于 $EE(alpha)_eta$。]

  由参数性，有 $M scripts(tilde)_nat M$。因此，序对 $(M space nat space tS space tZ, M space rho space V_1 space V_2)$ 属于 $EE(alpha)_eta$。于是它必定归约到 $VV(alpha)_eta$ 中的一对，_即_ $R$ 中的一对。因此，存在 $n$ 使得
  $M space nat space tS space tZ scripts(tilde.equiv)_nat tS^n space tZ$ 且 $M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1^n space V_2$。我们证明了：
  $
    forall rho, space forall V_1 in Val(rho -> rho), space forall V_2 in Val(rho), space exists n in NN, space
    M space nat space tS space tZ scripts(tilde.equiv)_nat tS^n space tZ and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1^n space V_2
  $
  由于 $M space nat space tS space tZ$ 与 $rho$、$V_1$、$V_2$ 的选择无关#footnote[译注　原文误作“与 $n$ 无关”。]，并且所有 $tS^n space tZ$ 都属于不同的观察等价类（这很容易证明，_例如_把它应用于后继函数和原始整数 0），$n$ 也与 $rho$、$V_1$ 和 $V_2$ 的选择无关。因此，我们有：
  $
    exists n in NN, space forall rho, space forall V_1 in Val(rho -> rho), space forall V_2 in Val(rho), space
    M space nat space tS space tZ scripts(tilde.equiv)_nat tS^n space tZ and M space rho space V_1 space V_2 scripts(tilde.equiv)_rho V_1^n space V_2
  $
  这蕴涵 (1)。
]

== 扩展

=== 自然数

我们已经证明，所有类型为 $nat$ 的表达式都表现得像自然数。因此，自然数在 System #sf[F] 中是可定义的。

尽管如此，也可以提供原始的自然数类型 $nat$。这时可以如下定义类型为 $nat$ 的闭表达式之间的行为等价。#footnote[译注　判断的两端是表达式，原文误将此关系的定义域写成了值集的笛卡尔积。]
$
  M_1 scripts(tilde.eq)_nat M_2 quad limits(<==>)^"def" quad exists n : nat, space M_1 ev n and M_2 ev n
$

至于逻辑等价，我们定义
$ VV(nat) = {(n, n) | n in Val(nat)} $
注意 #sf[nat] 是另一个可观察类型。所有性质都得以保持。

=== 积类型

#[*可编码*] 给定闭类型 $tau_1$ 和 $tau_2$，我们定义
$
  tau_1 times tau_2 & eq.delta forall alpha. (tau_1 -> tau_2 -> alpha) -> alpha \
  (M_1, M_2) & eq.delta Lambda alpha. lambda x : tau_1 -> tau_2 -> alpha. x space M_1 space M_2 \
  M. i & eq.delta M space tau_i space (lambda x_1 : tau_1. lambda x_2 : tau_2. x_i)
$
这里 $i in {1, 2}$。#footnote[译注　投影先将 $M$ 的全称类型实例化为 $tau_i$，原文漏写了这一类型实参。]

#lemma[\
  若 $M : tau_1 times tau_2$，则对某个 $M_1 : tau_1$ 和 $M_2 : tau_2$ 有 $M scripts(tilde.equiv)_(tau_1 times tau_2) (M_1, M_2)$。\
  若 $M : tau_1 times tau_2$ 且 $M.1 scripts(tilde.equiv)_(tau_1) M_1$ 且 $M.2 scripts(tilde.equiv)_(tau_2) M_2$，则
  $M scripts(tilde.equiv)_(tau_1 times tau_2) (M_1, M_2)$。
]

#[*原始*] 对于原始序对，我们定义：
$
  #r($VV(tau times sigma)_eta$) eq.delta {((V_1, W_1), (V_2, W_2)) | (V_1, V_2) in VV(tau)_eta and (W_1, W_2) in VV(sigma)_eta}
$

=== 和类型

$
  #r($VV(tau + sigma)_eta$) eq.delta {(sans("inj")_1 space V_1, sans("inj")_1 space V_2) | (V_1, V_2) in VV(tau)_eta} union.big {(sans("inj")_2 space W_1, sans("inj")_2 space W_2) | (W_1, W_2) in VV(sigma)_eta}
$
注意，和类型与所有数据类型一样，也可以在 System #sf[F] 中编码。

=== 列表

#let List = math.sans("List")
#let map = math.sans("map")
#let sort = math.sans("sort")
#let cmp = math.sans("cmp")
我们可以用列表扩展语言，并定义：
$
  #r($VV(List tau)_eta$) eq.delta {([V_1^1; dots V_1^n], [V_2^1; dots V_2^n]) | n in NN and forall k in [1, n], (V_1^k, V_2^k) in VV(tau)_eta}
$
设 $alpha |-> (rho_1, rho_2, R)$ 属于 $eta$，使得 $cal(R)(rho_1, rho_2)$ 中的 $R$ 表示函数 $g : rho_1 -> rho_2$ 的图 $chevron.l g chevron.r$，即
$R = {(V_1, V_2) | g space V_1 ev V_2}$。

那么 $VV(List alpha)_eta$ 等于 $chevron.l map space rho_1 space rho_2 space g chevron.r$，即由所有使
$map space rho_1 space rho_2 space g space W_1 ev W_2$ 的序对 $(W_1, W_2)$ 组成。

事实上，$VV(List alpha)_eta$ 中的一对 $(W_1, W_2)$ 对某个 $n$ 具有形式 $([V_1^1; dots V_1^n], [V_2^1; dots V_2^n])$，其中所有序对
$(V_1^k, V_2^k)$ 都属于 $VV(alpha)_eta$，即 $chevron.l g chevron.r$，因此 $g space V_1^k ev V_2^k$。所以
$[g space V_1^1; dots g space V_1^n] ev [V_2^1; dots V_2^n]$，即 $map space rho_1 space rho_2 space g space W_1 ev W_2$。#footnote[译注　原文上一段把序对写作 $(V_1, V_2)$，本段把 $VV(alpha)_eta$ 写作 $VV(tau)_eta$、把 $chevron.l g chevron.r$ 误作 $angle g$，并漏写了 $map$ 的参数 $g$ 和上标 $k$，译文已改正。]

#exercise(name: "sort")[
  设 $sort : forall alpha. (alpha -> alpha -> tB) -> List alpha -> List alpha$ *(1)*。证明对于所有具有 ground type
  $rho_1 -> rho_2$ 的 $g$，以及所有类型为 $rho_1 -> rho_1 -> tB$ 的（比较）函数 #text(style: "normal")[$cmp_1$] 和类型为
  $rho_2 -> rho_2 -> tB$ 的 #text(style: "normal")[$cmp_2$]，若它们满足
  #tagged([*(2)*], $forall V, W in Val(rho_1), quad cmp_2 space (g space V) space (g space W) tilde.equiv cmp_1 space V space W$)
  则对所有 $Val(List rho_1)$ 中的 $U$，有
  #tagged([*(3)*], $sort space #gr($rho_2$) space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space U) tilde.equiv map space #gr($rho_1 space rho_2$) space g space (sort space #gr($rho_1$) space cmp_1 space U)$)
]
#[
  #set par(first-line-indent: 0pt)
  #underline[解答]：固定 $rho_1$、$rho_2$ 以及满足 (2) 的 $g$、$cmp_1$ 和 $cmp_2$。我们证明 (3)。对 (1) 应用基本引理，有
  $sort scripts(tilde)_sigma sort$，其中 $sigma$ 是 $forall alpha. (alpha -> alpha -> tB) -> List alpha -> List alpha$。因此，对所有 $rho_1$、$rho_2$ 以及 $cal(R)(rho_1, rho_2)$ 中的关系 $R$，有
  $
    & forall (cmp_1, cmp_2) in VV(alpha -> alpha -> tB)_eta, && #h(4em) bold((4)) \
    & quad forall (V_1, V_2) in VV(List alpha)_eta, space (sort space rho_1 space cmp_1 space V_1, space sort space rho_2 space cmp_2 space (V_2)) in EE(List alpha)_eta && #h(4em) bold((5))
  $
  其中 $eta$ 是 $alpha |-> (rho_1, rho_2, R)$。我们可以选择 $R$ 为函数 $g$ 的图 $chevron.l g chevron.r$。

  我们来证明所给的 $(cmp_1, cmp_2)$ 满足 (4) 中的关系。设 $(V_1, V_2)$ 和 $(W_1, W_2)$ 属于 $VV(alpha)_eta$，_即_ $g space V_1 ev V_2$ 且 $g space W_1 ev W_2$。因此
  $cmp_2 space (g space V_1) space (g space W_1) ev cmp_2 space V_2 space W_2$，这蕴涵
  $cmp_2 space (g space V_1) space (g space W_1) tilde.equiv cmp_2 space V_2 space W_2$。与 (2) 结合，有
  $cmp_1 space V_1 space W_1 tilde.equiv cmp_2 space V_2 space W_2$。由于是在类型 #sf[B] 上，观察等价与逻辑等价一致，从而证明了
  $(cmp_1 space V_1 space W_1, cmp_2 space V_2 space W_2) in EE(tB)_eta$，符合预期。

  因此，(5) 成立；鉴于 $VV(List alpha)_eta$#footnote[译注　原文误作 $VV(alpha)_eta$。]等于 $chevron.l map space #gr($rho_1 space rho_2$) space g chevron.r$，它读作
  $
    forall V_1 : List rho_1, V_2 : List rho_2, \
    map space #gr($rho_1 space rho_2$) space g space V_1 ev V_2 ==> exists W_1, W_2,
    cases(
      map space #gr($rho_1 space rho_2$) space g space W_1 ev W_2 & #h(3em) bold((6)),
      sort space rho_1 space cmp_1 space V_1 ev W_1 & #h(3em) bold((7)),
      sort space rho_2 space cmp_2 space V_2 ev W_2 & #h(3em) bold((8)))
  $
  这蕴涵
  $
    forall V_1 : List rho_1, space exists W_1, W_2,
    cases(
      map space #gr($rho_1 space rho_2$) space g space W_1 ev W_2 & #h(3em) (6),
      sort space rho_1 space cmp_1 space V_1 ev W_1 & #h(3em) (7),
      sort space rho_2 space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space V_1) ev W_2)
  $
  进而，结合 (6) 和 (7)，我们得到
  $
    forall V_1 : List rho_1, space exists W_2,
    cases(
      map space #gr($rho_1 space rho_2$) space g space (sort space rho_1 space cmp_1 space V_1) ev W_2,
      sort space rho_2 space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space V_1) ev W_2)
  $
  这蕴涵
  $
    forall V : List rho_1, quad
    map space #gr($rho_1 space rho_2$) space g space (sort space rho_1 space cmp_1 space V) tilde.equiv sort space rho_2 space cmp_2 space (map space #gr($rho_1 space rho_2$) space g space V)
  $
]

=== 存在类型

对 $i in {1, 2}$，记 $P_i (rho_i, V_i) = sans("pack") rho_i, V_i sans("as") eta_i (exists alpha. tau)$。两个包相关，当且仅当可以在其见证类型之间选取关系，使所含的值相关。#footnote[译注　原文将载荷 $V_i$ 的类型写成了包的类型。这里写出载荷的实例类型，并沿用第 5 章的打包参数顺序。]
$
  #r($VV(exists alpha. tau)_eta$) eq.delta {(P_1(rho_1, V_1), P_2(rho_2, V_2)) mid(|) & #gr($V_1 : eta_1 (tau[alpha |-> rho_1]) and$) \
  & #gr($V_2 : eta_2 (tau[alpha |-> rho_2]) and$) \
  & exists R in cal(R)(rho_1, rho_2), \
  & (V_1, V_2) in EE(tau)_(eta, alpha |-> (rho_1, rho_2, R))}
$

#example[
  _考虑 $V_1 eq.delta (sans("not"), tt)$、$V_2 eq.delta (sans("succ"), 0)$ 以及 $sigma eq.delta (alpha -> alpha) times alpha$。令
  $cal(R)(tB, nat)$ 中的 $R$ 为 ${(tt, 2 n), (ff, 2 n + 1) | n in NN}$，令 $eta$ 为 $alpha |-> (tB, nat, R)$。_

  _我们有
  $(sans("pack") tB, V_1 sans("as") exists alpha. sigma, space sans("pack") nat, V_2 sans("as") exists alpha. sigma) in VV(exists alpha. sigma)$。要看出这一点，只需证明 $(V_1, V_2) in VV(sigma)_eta$，即
  $((sans("not"), tt), (sans("succ"), 0)) in VV((alpha -> alpha) times alpha)_eta$。进而，只需同时证明
  $(sans("not"), sans("succ")) in VV(alpha -> alpha)_eta$ 和 $(tt, 0) in VV(alpha)_eta$。后者由构造成立，因为 $(tt, 0) in R$。为证明前者，我们设 $(W_1, W_2)$ 属于 $VV(alpha)_eta$，即属于 $R$。按 $R$ 的定义，有两种情形。_
  - _若 $(W_1, W_2) = (tt, 2 n)$，则 $(sans("not") W_1, sans("succ") W_2)$ 归约到 $(ff, 2 n + 1)$。_
  - _若 $(W_1, W_2) = (ff, 2 n + 1)$，则 $(sans("not") W_1, sans("succ") W_2)$ 归约到 $(tt, 2 n + 2)$。_

  _两种情况下，所得的值对都属于 $R = VV(alpha)_eta$，所以原表达式对 $(sans("not") W_1, sans("succ") W_2)$ 属于 $EE(alpha)_eta$。_
]

#[*表示无关性*] 对于 $exists alpha. tau$ 的两个实现 $N_1$ 和 $N_2$（见证类型分别为 $rho_1$ 和 $rho_2$），如果两者提供的操作按下述关系等价，使用该存在类型的客户端就无法区分这两个实现。#footnote[译注　条件“如果两者提供的操作按下述关系等价”为译者补充；原文只说客户端不应看出这两个实现的区别。]

设 $rho_1$ 和 $rho_2$ 是两个闭的表示类型，$R$ 属于 $cal(R)(rho_1, rho_2)$。令 $eta$ 为 $alpha |-> (rho_1, rho_2, R)$。设
$N_1 : tau[alpha |-> rho_1]$ 和 $N_2 : tau[alpha |-> rho_2]$ 是这些操作的两个等价实现，_即_ $(N_1, N_2) in EE(tau)_eta$。

客户端 $M$ 具有类型 $forall alpha. tau -> sigma$，其中 $alpha in.not fv(sigma)$；它必须以参数化的方式使用实参，因此结果与见证类型无关。事实上，客户端满足 $(M, M) in EE(forall alpha. tau -> sigma)_eta$，因此 $(M space rho_1 space N_1, M space rho_2 space N_2)$ 属于
$EE(sigma)$（因为 $alpha$ 在 $sigma$ 中不自由出现），这蕴涵 $M space rho_1 space N_1 scripts(tilde.equiv)_sigma M space rho_2 space N_2$。

也就是说，使用表示类型为 $rho_1$ 的实现 $N_1$ 时的行为，与使用表示类型为 $rho_2$ 的实现 $N_2$ 时的行为无法区分。

=== Step-indexed logical relations <gloss-step-indexing>

#[*如何处理递归类型？*] 设我们允许等价递归类型。
$ tau ::= dots | mu alpha. tau $
一个朴素的定义是
$ VV(mu alpha. tau)_eta = VV([alpha |-> mu alpha. tau] tau)_eta $
但这不是良基的定义，因为 $[alpha |-> mu alpha. tau] tau$ 通常比 $tau$ 更大。

解决办法是给逻辑关系加上索引。

我们使用以自然数（“燃料”）为索引的递减关系序列，每展开一次递归类型就消耗一份燃料。

#[*Step-indexing 初步*] 我们定义一个以自然数 $k in NN$ 为索引的序列 $cal(V)_k sem(tau)_eta$，它在至多 $k$ 步归约的意义下关联类型为 $tau$ 的值#footnote[译注　原文此处的索引写作 $n$，与定义中的 $k$ 不一致。]。
$
  #r($cal(V)_k sem(tB)_eta$) & = {(tt, tt), (ff, ff)} \
  #r($cal(V)_k sem(tau -> sigma)_eta$) & = {(V_1, V_2) | forall j < k, forall (W_1, W_2) in cal(V)_j sem(tau)_eta, \
  & #h(5em) (V_1 space W_1, V_2 space W_2) in cal(E)_j sem(sigma)_eta} \
  #r($cal(V)_k sem(alpha)_eta$) & = (eta_R alpha). k \
  #r($cal(V)_k sem(forall alpha. tau)_eta$) & = {(V_1, V_2) | forall rho_1, rho_2, R in cal(R)^k (rho_1, rho_2), forall j < k, \
  & #h(5em) (V_1 space rho_1, V_2 space rho_2) in cal(E)_j sem(tau)_(eta, alpha |-> (rho_1, rho_2, R))} \
  #r($cal(V)_k sem(mu alpha. tau)_eta$) & = cal(V)_(k - 1) sem([alpha |-> mu alpha. tau] tau)_eta \
  #r($cal(E)_k sem(tau)_eta$) & = {(M_1, M_2) | forall j < k, M_1 scripts(ev)_j V_1 \
  & #h(5em) ==> exists V_2, M_2 ev V_2 and (V_1, V_2) in cal(V)_(k - j) sem(tau)_eta}
$
$scripts(ev)_j$ 表示_恰经 $j$ 步归约_。#footnote[译注　全称类型子句中的类型应用是表达式，原文的 $cal(V)_j$ 应为 $cal(E)_j$，译文已改正。此外，原文未说明 $k = 0$ 的情形；以下为译者补充：递归类型的展开式用于 $k > 0$，在第 0 层取所有相应类型的闭值对。]$cal(R)^j (rho_1, rho_2)$ 是闭类型 $rho_1$ 和 $rho_2$ 的闭值之间、长度（至少）为 $j$ 的递减关系序列的集合。

注意这个关系是非对称的。

我们定义
$
  Delta; Gamma tack M_1 prec.tilde M_2 : tau quad limits(<==>)^"def" quad
  cases(
    Delta\; Gamma tack M_1\, M_2 : tau,
    forall k in NN\, space forall delta_1\, delta_2\, space forall eta in cal(R)_Delta^k (delta_1, delta_2)\,,
    #h(2em) forall (gamma_1, gamma_2) in cal(G)_k sem(Gamma)_eta\,,
    #h(3em) (gamma_1 (delta_1 (M_1)), gamma_2 (delta_2 (M_2))) in cal(E)_k sem(tau)_eta)
$
以及
$
  Delta; Gamma tack M_1 tilde M_2 : tau quad eq.delta quad
  and.big cases(Delta\; Gamma tack M_1 prec.tilde M_2 : tau, Delta\; Gamma tack M_2 prec.tilde M_1 : tau)
$
这里 $delta_1$ 和 $delta_2$ 是闭合 $Delta$ 的两个类型代换，$eta$ 为每对相应的类型选取关系。#footnote[译注　原文条件作 $forall eta in cal(R)_Delta^k (delta_1, delta_2), forall (gamma_1, gamma_2) in cal(G)_k sem(Gamma)$，略去了 $k$ 和闭合类型代换 $delta_1, delta_2$ 的全称量化，也未给 $cal(G)_k sem(Gamma)$ 标出环境 $eta$，现已补明。“这里 $delta_1$ 和 $delta_2$ 是……”一句为译者补充的说明，原文无此句。]记号和证明都会变得有些复杂。

#pagebreak(weak: true)
== 证明与习题解答

#solution(id: "exists-delta")[
  我们首先需要证明 $delta_exists$ 保持定型。设
  $ Gamma tack sans("unpack")_(exists alpha. tau_1) space (sans("pack")_(exists alpha. tau) space tau' space V) : tau_0 $
  由定型的反演，$tau_1$ 和 $tau_0$ 必定分别等于 $tau$ 和 $forall beta. (forall alpha. tau -> beta) -> beta$，并且判断
  $Gamma tack V : [alpha |-> tau'] tau$ 必定成立。令 $Gamma'$ 为 $Gamma, beta, y : forall alpha. tau -> beta$。由弱化，有
  $Gamma' tack V : [alpha |-> tau'] tau$。于是有 $Gamma' tack y space tau' space V : beta$，最终有
  $ Gamma tack Lambda beta. lambda y : forall alpha. tau -> beta. y space tau' space V : tau_0 $
  符合预期。

  然后我们需要证明 $delta_exists$ 满足进展性，_即_ $sans("unpack")_(exists alpha. tau)$ 的良类型完全应用总是可以归约。设
  $Gamma tack sans("unpack")_(exists alpha. tau) space V : tau_0$。由定型的反演，必有 $Gamma tack V : exists alpha. tau$。由分类引理（需要扩展并重新检查），$V$ 必定是一个存在值，_即_具有形式 $sans("pack")_(exists alpha. tau_1) space tau' space V_0$#footnote[译注　原文将见证类型也写作 $tau_0$，与前面的结果类型重名。]。因此，$sans("unpack")_(exists alpha. tau) space V$ 由 $delta_exists$ 归约。
]

#solution(id: "exists-delta-strict")[
  我们只需强制 $tau_1$ 与 $tau$ 一致：
  #tagged($(delta_exists)$, $sans("unpack")_(exists alpha. tau) space (sans("pack")_(exists alpha. tau) space tau' space V) quad --> quad Lambda beta. lambda y : forall alpha. tau -> beta. y space tau' space V$)
  这样，在主体归约的证明中，$tau_1$ 就是 $tau$ 这一点由构造直接可知，不必通过定型的反演得出。相反，在进展性的证明中，就必须通过反演证明 $tau_1$ 与 $tau$ 相等，才能应用 $delta_exists$。#footnote[译注　由构造相等的是包与解包标注中的类型体 $tau_1$ 和 $tau$。原文写作 $tau_0$，但在上一题的证明中 $tau_0$ 是结果类型。]
]

#solution(id: "unpack-nonvalue")[
  令 $M_1$ 为 $sans("if") M sans("then") V_1 sans("else") V_2$，其中 $V_i$ 具有形式 $sans("pack") tau_i, W_i sans("as") exists alpha. tau$，且两个见证 $tau_1$ 和 $tau_2$ 不同。#footnote[译注　原文作 $sans("pack") tau_i, V_i sans("as") exists alpha tau$，载荷与整个包同名为 $V_i$；译文将载荷改记为 $W_i$，并补上量词后的点。]对两个可能结果 $V_1$ 和 $V_2$ 的解包不存在共同的类型。必须在解包之前先对 $M_1$ 求值，在这两个可能结果之间作出选择。
]

#solution(id: "cps")[见#link("http://gallium.inria.fr/~fpottier/mpri/corrige-2008.pdf")[2007–2008 年考试的参考答案]。]

#solution(id: "sumlist")[
  将标签类型和列表类型声明为相互递归的类型。#footnote[译注　原书将 `TCons` 的载荷写成 `'a * 'a`，递归调用要求尾部为 `'a plist`。这里将载荷改为 `'a * 'a plist`，并把两个类型声明为相互递归。]

  ```ocaml
  type ('c, 'a) tlist =
    | TNil : (unit, 'a) tlist
    | TCons : ('a * 'a plist, 'a) tlist

  and 'a plist =
    | Plist : ('c, 'a) tlist * 'c -> 'a plist

  let rec of_plist : type a. a plist -> a list = fun p ->
    let Plist (t, arg) = p in
    match t with
      TNil -> []
    | TCons -> let h, r = arg in h :: (of_plist (r : a plist))
  ```
]
