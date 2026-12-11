#import "../exam.typ": *

#let rk = sym.diamond.stroked
#let ext = math.class("relation", sym.subset.eq.sq)
#let eqv = math.class("relation", sym.equiv)
#let ctx = math.bold("ctx")
#let klet = math.italic("let")
#let kin = math.italic("in")
#let dfn = math.class("relation", sym.eq.delta)
#let mapsto = sym.arrow.r.bar
#let inst = math.class("relation", sym.succ)
#let out = math.class("relation", sym.tack.l)
#let restr(g, c) = $#g|_#c$

#exam([结构化的 ML 类型推断],
  kind: [MPRI 2-4 期末考试],
  date: [2025 年 3 月 11 日],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性、清晰、简洁和精确的程度。虽然题目用英文写成，但允许用法文或英文作答。如果法文是你的母语，建议用法文作答。])

== 类型指派

在整个考试中，我们关心扩展了多态 let 表达式的纯 $lambda$ 项。项的语法在图 1a 中回顾，单态类型的语法在图 1b 中给出。灵活的类型变量对应于 OCaml 中弱多态类型的概念（OCaml 类型检查器把它们打印为 `'_weak1`、`'_weak2` _等等_）：它们充当一个当前未知的_单个_类型的占位符。

#fig(caption: [语法类别])[
  #grid(columns: 2, column-gutter: 3em,
    [$
      x, y, z & #h(0.6em) dots && quad italic("（项变量）") \
      t, s & ::= && quad italic("（项）") \
      & #h(0.6em) | #h(0.6em) x && quad italic("（变量）") \
      & #h(0.6em) | #h(0.6em) lambda x. t && quad italic("（抽象）") \
      & #h(0.6em) | #h(0.6em) t space s && quad italic("（应用）") \
      & #h(0.6em) | #h(0.6em) "let" x = t "in" s && quad italic("（多态 let）")
    $ #align(center)[(a) 项]],
    [$
      X, Y & #h(0.6em) dots && quad italic("（灵活类型变量）") \
      tau, nu & ::= && quad italic("（类型）") \
      & #h(0.6em) | #h(0.6em) X && quad italic("（灵活类型变量）") \
      & #h(0.6em) | #h(0.6em) tau -> nu && quad italic("（函数类型）")
    $ #align(center)[(b) 类型]])
  #grid(columns: 2, column-gutter: 3em,
    $
      Gamma & ::= && quad italic("（上下文）") \
      & #h(0.6em) | #h(0.6em) epsilon.alt && quad italic("（空）") \
      & #h(0.6em) | #h(0.6em) Gamma, X && quad italic("（类型变量）") \
      & #h(0.6em) | #h(0.6em) Gamma, X := tau && quad italic("（类型变量实例化）") \
      & #h(0.6em) | #h(0.6em) Gamma, x : sigma && quad italic("（项变量）") \
      & #h(0.6em) | #h(0.6em) Gamma, rk && quad italic("（秩分隔符）")
    $,
    $
      Delta & ::= && quad italic("（上下文后缀）") \
      & #h(0.6em) | #h(0.6em) dot \
      & #h(0.6em) | #h(0.6em) X, Delta \
      & #h(0.6em) | #h(0.6em) X := tau, Delta \
      \
      sigma & ::= forall Delta. tau && quad italic("（类型方案）")
    $)
  #align(center)[(c) 上下文]
] <fig-f25-syntax>

为了处理类型变量的实例化和 let 多态，我们采用定型上下文的一种结构化表述（图 1c）。除了用类型变量声明和项变量声明（分别写作 $Gamma, X$ 和 $Gamma, x : sigma$）对上下文 $Gamma$ 的通常扩展之外，上下文还可以扩展以登记一个类型变量实例化（写作 $Gamma, X := tau$）。此外，它还可以带有一个显式的秩分隔符（写作 $Gamma, rk$），它将在类型推断的算法处理中起关键作用（第 3 节）。在上下文的基础上，我们把类型方案 $sigma$ 定义为一个序对：一个单态类型，连同对它作量化的某个上下文后缀 $Delta$。一旦被量化，这些类型变量就变成_刚性的_。例如，类型方案
$ forall X_0, X_1, X_2 := X_0 -> X_1, X_3. X_3 -> X_2 $
表示 System F 类型
$ forall alpha, beta, gamma. gamma -> (alpha -> beta) $
与通常一样，单态类型是类型方案的特例：我们用 $tau$ 表示空类型方案“$forall dot. tau$”。

我们通过一个声明式的类型指派（图 2）来规定一个带 let 多态的类型系统。这一类型指派建立在有效的结构化上下文、良 kind 的类型、良 kind 的类型方案，以及上下文化的类型相等概念（图 4）之上。

#question[
  给出一个类型 $tau$，使得类型指派
  $ epsilon.alt, X tack klet f = lambda x. x kin f space f : tau $
  成立，并证明这个类型指派确实被满足。
]

#question[
  被问到是否存在一个上下文 $Gamma$ 使得相等判断
  $ Gamma tack X -> X -> Y eqv (Y -> Z) -> Z $
  成立时，一位同学声称上下文
  $ epsilon.alt, Z := X -> Y, X := Y -> Z $
  和
  $ epsilon.alt, X := Y -> Z, Z := X -> Y $
  是两个有效的解。解释为什么两个答案都不正确。
]

== 类型代换

类型代换由一串类型变量实例化组成。其语法为
$
  gamma & ::= && quad italic("（环境）") \
  & #h(0.6em) | #h(0.6em) emptyset && quad italic("（空）") \
  & #h(0.6em) | #h(0.6em) gamma[X mapsto tau] && quad italic("（实例化）")
$
类型代换作为类型变量的平行代换作用于类型，_即_
$
  gamma(X) & = tau && quad "若" [X mapsto tau] in gamma \
  gamma(X) & = X && quad "其他情况" \
  gamma(tau -> nu) & = gamma(tau) -> gamma(nu)
$

#question[
  扩展这个定义，使它作用于类型方案：对任意良 kind 的类型方案 $sigma$，定义 $gamma(sigma)$。
]

当判断 $gamma : Gamma_0 ext Gamma_1$ 成立时（图 3），我们说类型代换 $gamma$ _见证了_从 $Gamma_0$ 到 $Gamma_1$ 的_上下文扩展_。直观地说，上下文 $Gamma_1$ 对应于 $Gamma_0$ 的一个“更具体的”实例，其中 $Gamma_0$ 的某些类型变量可能已被实例化。但要注意，秩分隔符和项变量声明都会对类型代换施加一个关键的限制。下面两个问题说明了这一设计选择的关键方面。

#question[
  证明存在一个类型代换 $gamma_1$，它见证从 $epsilon.alt, W, rk, X, Y, Z$ 到 $epsilon.alt, X, Y, W := X -> Y, rk, Z$ 的上下文扩展。
]

#question[
  论证类型代换 $emptyset[X mapsto Y][Y mapsto Y]$ 是否见证从 $epsilon.alt, X, rk, Y$ 到 $epsilon.alt, rk, Y$ 的上下文扩展。如果是，给出证明。否则，指出并解释失败的根本原因。
]

#question[
  设 $gamma : Gamma_0 ext Gamma_1$ 是一个类型代换。

  证明：对任意满足 $Gamma_1, Delta tack ctx$ 的上下文后缀 $Delta$，我们也有 $gamma : Gamma_0 ext Gamma_1, Delta$。
]

#question[
  设 $Gamma$ 是任意有效的上下文。定义一个类型代换 $iota_Gamma$，使得
  - 它相当于恒等代换，_即_对任意在 $Gamma$ 中良 kind 的类型 $tau$，我们有 $Gamma tack iota_Gamma (tau) eqv tau$，并且
  - 它见证从 $Gamma$ 到其自身的上下文扩展，_即_我们有 $iota_Gamma : Gamma ext Gamma$。

  除了 $iota_Gamma$ 本身的定义，你的回答还应当证明 $iota_Gamma$ 作为合适的见证是有效的。不必证明它是恒等代换。
]

#question[
  设 $gamma_1 : Gamma_0 ext Gamma_1$ 和 $gamma_2 : Gamma_1 ext Gamma_2$ 是两个类型代换。

  定义一个类型代换 $gamma_2 compose gamma_1$，使得
  + 对任意在 $Gamma_0$ 中良 kind 的类型 $tau$，我们有
    $ Gamma_2 tack (gamma_2 compose gamma_1)(tau) eqv gamma_2 (gamma_1 (tau)) $
  + $gamma_2 compose gamma_1$ 见证从 $Gamma_0$ 到 $Gamma_2$ 的上下文扩展，_即_我们有 $gamma_2 compose gamma_1 : Gamma_0 ext Gamma_2$。

  回答这个问题不需要证明：给出复合运算的定义就足够了。
]

正如前面所暗示的，秩分隔符（类似地，还有项变量声明）在构造上下文时起着关键的作用。这一点通过一个分解性质反映在类型代换上。具体地说，若 $gamma : Gamma_0, rk, Gamma_2 ext Gamma$，则存在 $Gamma_1$ 和 $Gamma_3$，使得
+ 秩分隔符被类型代换保持，_即_ $Gamma = Gamma_1, rk, Gamma_3$；
+ 我们可以取出代换 $gamma$ 的一个限制，记作 $restr(gamma, Gamma_0)$，它见证从分隔的前缀 $Gamma_0$ 到分隔的前缀 $Gamma_1$ 的扩展，_即_我们有
  $ restr(gamma, Gamma_0) : Gamma_0 ext Gamma_1 $
  它与 $gamma$ 相关（具体方式为简洁起见在此不作说明）。

在考试的余下部分，我们假定有效性、类型相等和类型指派判断在上下文扩展下是_稳定的_：对任意 $gamma : Gamma_1 ext Gamma_2$，我们有

*(Stable-Ctxt)*　若 $Gamma_1 tack ctx$，则 $Gamma_2 tack ctx$

*(Stable-Kind)*　若 $Gamma_1 tack tau$，则 $Gamma_2 tack gamma(tau)$

*(Stable-Scheme)*　若 $Gamma_1 tack sigma$，则 $Gamma_2 tack gamma(sigma)$

*(Stable-Eq)*　若 $Gamma_1 tack tau eqv nu$，则 $Gamma_2 tack gamma(tau) eqv gamma(nu)$

*(Stable-Type)*　若 $Gamma_1 tack t : tau$，则 $Gamma_2 tack t : gamma(tau)$

类型代换使我们能把类型方案的实例化内化，如下面的性质所示。

*性质 1.*　_设 $Gamma$ 是一个有效的上下文，$nu$ 是在上下文 $Gamma$ 中良 kind 的类型，$forall Delta. tau$ 是同一上下文中良 kind 的类型方案。若 $Gamma tack forall Delta. tau inst nu$，则存在一个类型代换 $zeta : Gamma, Delta ext Gamma$，使得 $Gamma tack zeta(tau) eqv nu$。_

两个类型代换 $gamma_0 : Gamma_0 ext Gamma_1$ 和 $gamma_1 : Gamma_0 ext Gamma_1$ 是_等价的_，写作 $gamma_0 eqv gamma_1$，如果它们在类型上的作用相同，_即_对任意满足 $Gamma_0 tack tau$ 的类型 $tau$，我们有 $Gamma_1 tack gamma_0 (tau) eqv gamma_1 (tau)$。

如果存在一个_余因子_（co-factor）$zeta : Gamma_1 ext Gamma_2$，使得 $gamma_2 eqv zeta compose gamma_1$，就说类型代换 $gamma_2 : Gamma_0 ext Gamma_2$ _经由_另一个类型代换 $gamma_1 : Gamma_0 ext Gamma_1$ _分解_。

#question[
  考虑从 $epsilon.alt, W, rk, X, Y, Z$ 到 $epsilon.alt, X, W := X -> X, Z, rk$ 的类型代换
  $ gamma_2 dfn emptyset[W mapsto X -> X][X mapsto X][Y mapsto X][Z mapsto Z] $
  给出 $gamma_2$ 经由问题 4 中定义的上下文扩展 $gamma_1$ 分解时的一个余因子 $zeta$。
]

== 结构化的类型推断

*定义 1.*　_我们假设存在一个合一判断_
#align(center, box(stroke: 0.5pt, inset: 3pt, $Gamma_0 tack tau eqv nu out Gamma_1$))
#align(center)[在上下文 $Gamma_0$ 中合一类型 $tau$ 与 $nu$，得到上下文 $Gamma_1$]
_它满足以下性质：_

*可靠性：*_若 $Gamma_0 tack tau eqv nu out Gamma_1$，则存在一个类型代换 $gamma : Gamma_0 ext Gamma_1$，使得_
+ _$gamma$ 合一 $tau$ 和 $nu$，即 $Gamma_1 tack gamma(tau) eqv gamma(nu)$；_
+ _$gamma$ 是极小的：任何其他合一 $tau$ 和 $nu$ 的类型代换 $gamma_1$ 都经由 $gamma$ 分解。_

*完备性：*_若_
+ _$gamma : Gamma_0 ext Gamma_1$，_
+ _$Gamma_0 tack tau$，_
+ _$Gamma_0 tack nu$，并且_
+ _$Gamma_1 tack gamma(tau) eqv gamma(nu)$，_
_则存在 $Gamma_2$，使得 $Gamma_0 tack tau eqv nu out Gamma_2$。_

*定义 2.*　_设 $Gamma_0$ 是一个上下文，$t$ 是一个项。在上下文 $Gamma_0$ 中对 $t$ 进行类型推断的一个解是一个三元组，由以下各项组成：_
+ _一个输出定型上下文 $Gamma_1$，_
+ _一个类型 $tau$，使得 $Gamma_1 tack t : tau$，以及_
+ _一个类型代换 $gamma_1 : Gamma_0 ext Gamma_1$。_
_如果任何其他解 $(Gamma_2, nu, gamma_2 : Gamma_0 ext Gamma_2)$ 都经由它分解，其余因子 $zeta$ 满足 $Gamma_2 tack zeta(tau) eqv nu$，就说这个解是极小的。_

#question[
  我们定义
  - $Gamma dfn epsilon.alt, U, rk, Z, g : Z, Y, f : Y, X, x : X$
  - $t dfn g space (f space x)$

  给出在上下文 $Gamma$ 中对 $t$ 进行类型推断的一个极小解（包括类型代换的目标上下文）。不要求证明极小性。
]

在图 5 中，我们勾画了一个算法式的类型推断系统。规则 #rule-name("Infer-Let") 和 #rule-name("Infer-App") 留待问题 11 和 12 补全。我们期望以下两条性质成立：

*类型推断的可靠性：*若 $Gamma_0 tack t : tau out Gamma_1$，则存在一个类型代换 $gamma : Gamma_0 ext Gamma_1$，使得 $(Gamma_1, tau, gamma)$ 是在上下文 $Gamma_0$ 中对 $t$ 进行类型推断的一个极小解；

*类型推断的完备性：*若类型代换 $gamma : Gamma_0 ext Gamma_1$ 是在上下文 $Gamma_0$ 中对项 $t$ 进行类型推断的一个解，则存在上下文 $Gamma_2$ 和类型 $nu$，使得
$ Gamma_0 tack t : nu out Gamma_2 $

#question[
  给出规则 #rule-name("Infer-Let") 的一个补全的定义（不必证明）。
]

#question[
  给出规则 #rule-name("Infer-App") 的一个补全的定义（不必证明）。
]

_以下问题涉及更具挑战性的、*研究层次*的问题。在考试剩下的时间内，你可能无法完全解决它们。不过，你可以随意*勾勒*你会如何着手处理它们，清楚地指出你遇到的障碍，就像在给另一位研究者或博士导师写笔记一样。_

#question[
  设
  + $gamma_1 : Gamma_0 ext Gamma_1$ 是对 $t$ 进行类型推断、类型为 $tau$ 的一个极小解，并且
  + $gamma_2 : Gamma_1 ext Gamma_2$ 是对 $s$ 进行类型推断、类型为 $nu$ 的一个极小解。

  证明 $gamma_2 compose gamma_1 : Gamma_0 ext Gamma_2$ 也是对 $t$ 和 $s$ _同时_进行类型推断的一个极小解，_即_任何其他满足 $Gamma'_2 tack t : tau'$ 和 $Gamma'_2 tack s : nu'$ 的解 $gamma' : Gamma_0 ext Gamma'_2$ 都经由 $gamma_2 compose gamma_1$ 分解。
]

这最后一条性质说明，类型推断的贪心实现是合理的：它表明类型推断的局部极小解（以及合一的解）可以复合，从而给出一个全局极小解。

#question[
  证明可靠性在 #rule-name("Infer-Var") 的情形下成立。

  _如果你发现需要一些辅助引理，给出每个必要引理的陈述，不必证明。_
]

#question[
  证明：若 $gamma_1 : Gamma_0, rk ext Gamma_1, rk, Delta$ 是对一个项 $t$ 进行类型推断、推断出的类型为 $tau$ 的一个极小解，那么对任意满足 $Gamma_2, rk, Delta' tack t : nu$ 的类型代换 $gamma_2 : Gamma_0 ext Gamma_2$、后缀上下文 $Delta'$ 和类型 $nu$，都有 $gamma_2$ 经由 $gamma_1$ 分解，其余因子 $zeta$ 满足 $Gamma_2 tack zeta(forall Delta. tau) inst forall Delta'. nu$。

  _如果你发现需要一些辅助引理，给出每个必要引理的陈述，不必证明。_
]

#question[
  为定义 1 中公理化的合一判断 $Gamma_0 tack tau eqv nu out Gamma_1$ 给出一个声明式的规约（用一个推理规则系统）。不必给出可靠性和完备性的证明。

  *这是一个开放的附加题。*
]

#let boxed(x) = align(center, box(stroke: 0.5pt, inset: 3pt, x))

#fig(caption: [ML 的类型指派系统])[
  #boxed($Gamma tack t : tau$)
  #align(center, emph[项 $t$ 在上下文 $Gamma$ 中具有类型 $tau$])
  #rules(
    rule(name: "Chk-Var", $x : forall Delta. nu in Gamma$, $Gamma tack forall Delta. nu inst tau$, $Gamma tack x : tau$),
    rule(name: "Chk-Lam", $Gamma, x : tau tack t : nu$, $Gamma tack lambda x. t : tau -> nu$),
  )
  #rules(
    rule(name: "Chk-App", $Gamma tack t : tau -> nu$, $Gamma tack s : tau$, $Gamma tack t space s : nu$),
    rule(name: "Chk-Let", $Gamma, rk, Delta tack s : nu$, $Gamma, x : forall Delta. nu tack t : tau$, $Gamma tack "let" x = s "in" t : tau$),
  )
  #boxed($Gamma tack sigma_0 inst sigma_1$)
  #align(center, emph[在上下文 $Gamma$ 中，类型方案 $sigma_0$ 比类型方案 $sigma_1$ 更一般])
  #rules(
    rule(name: "Eq", $Gamma tack tau eqv nu$, $Gamma tack tau inst nu$),
    rule(name: "Gen", $Gamma, Delta tack sigma_0 inst nu$, $Gamma tack sigma_0 inst forall Delta. nu$),
    rule(name: "Def", $Gamma, X := tau_1 tack forall Delta. tau inst nu$, $Gamma tack forall X := tau_1, Delta. tau inst nu$),
  )
  #rules(rule(name: "Inst", $Gamma tack tau_1$, $Gamma, X := tau_1 tack forall Delta. tau inst nu$, $Gamma tack forall X, Delta. tau inst nu$))
] <fig-f25-assign>

#fig(caption: [类型代换的结构])[
  #boxed($gamma : Gamma_0 ext Gamma_1$)
  #align(center, emph[$gamma$ 见证从上下文 $Gamma_0$ 到上下文 $Gamma_1$ 的上下文扩展])
  #rules(
    rule(name: "Subst-Emp", $emptyset : epsilon.alt ext epsilon.alt, Delta$),
    rule(name: "Subst-FlexVar", $gamma : Gamma_0 ext Gamma_1$, $Gamma_1 tack tau$, $gamma[X mapsto tau] : Gamma_0, X ext Gamma_1$),
  )
  #rules(
    rule(name: "Subst-Def", $gamma : Gamma_0 ext Gamma_1$, $Gamma_1 tack tau eqv gamma(nu)$, $gamma[X mapsto tau] : Gamma_0, X := nu ext Gamma_1$),
    rule(name: "Subst-TeVar", $gamma : Gamma_0 ext Gamma_1$, $gamma : Gamma_0, x : sigma ext Gamma_1, x : gamma(sigma), Delta$),
  )
  #rules(rule(name: "Subst-Locality", $gamma : Gamma_0 ext Gamma_1$, $gamma : Gamma_0, rk ext Gamma_1, rk, Delta$))
] <fig-f25-subst>

#fig(caption: [上下文与类型的有效性])[
  #boxed($Gamma tack ctx$)
  #align(center, emph[$Gamma$ 是有效的上下文])
  #rules(
    rule(name: "Valid-End", $epsilon.alt tack ctx$),
    rule(name: "Valid-Flex", $Gamma tack ctx$, $X fresh Gamma$, $Gamma, X tack ctx$),
    rule(name: "Valid-Def", $Gamma tack tau$, $X fresh Gamma$, $Gamma, X := tau tack ctx$),
  )
  #rules(
    rule(name: "Valid-TeVar", $Gamma tack sigma$, $x fresh Gamma$, $Gamma, x : sigma tack ctx$),
    rule(name: "Valid-Locality", $Gamma tack ctx$, $Gamma, rk tack ctx$),
  )
  #boxed($Gamma tack sigma$)
  #align(center, emph[类型方案 $sigma$ 在上下文 $Gamma$ 中是良 kind 的])
  #rules(rule(name: "Valid-Forall", $Gamma, Delta tack nu$, $Gamma tack forall Delta. nu$))
  #boxed($Gamma tack tau$)
  #align(center, emph[类型 $tau$ 在上下文 $Gamma$ 中是良 kind 的])
  #rules(
    rule(name: "Valid-FlexVar", $Gamma tack ctx$, $X in Gamma$, $Gamma tack X$),
    rule(name: "Valid-Arr", $Gamma tack tau$, $Gamma tack nu$, $Gamma tack tau -> nu$),
  )
  #boxed($Gamma tack tau eqv nu$)
  #align(center, emph[类型 $tau$ 和 $nu$ 在上下文 $Gamma$ 中相等])
  #rules(
    rule(name: "Refl", $Gamma tack tau$, $Gamma tack tau eqv tau$),
    rule(name: "Sym", $Gamma tack nu eqv nu$, $Gamma tack nu eqv nu$),
    rule(name: "Trans", $Gamma tack tau_0 eqv tau_1$, $Gamma tack tau_1 eqv tau_2$, $Gamma tack tau_0 eqv tau_2$),
  )
  #rules(
    rule(name: "Unfold", $Gamma tack ctx$, $X := tau in Gamma$, $Gamma tack X eqv tau$),
    rule(name: "Congr-Arr", $Gamma tack tau_0 eqv tau_1$, $Gamma tack tau_2 eqv tau_3$, $Gamma tack tau_0 -> tau_2 eqv tau_1 -> tau_3$),
  )
  #text(size: 0.85em)[译注　规则 #rule-name("Sym") 原卷如此；按其名称，前提应为 $Gamma tack tau eqv nu$，结论应为 $Gamma tack nu eqv tau$。]
] <fig-f25-valid>

#fig(caption: [算法式类型推断])[
  #boxed($Gamma_0 tack t : sigma out Gamma_1$)
  #align(center, emph[上下文 $Gamma_0$ 中的项 $t$ 被推断出类型方案 $sigma$，得到上下文 $Gamma_1$])
  #rules(rule(name: "Infer-Gen", $Gamma_0, rk tack t : tau out Gamma_1, rk, Delta$, $Gamma_0 tack t : forall Delta. tau out Gamma_1$))
  #boxed($Gamma_0 tack t : tau out Gamma_1$)
  #align(center, emph[上下文 $Gamma_0$ 中的项 $t$ 被推断出类型 $tau$，得到上下文 $Gamma_1$])
  #rules(
    rule(name: "Infer-Var", $x : forall Delta. nu in Gamma_0$, $Gamma_0 tack x : nu out Gamma_0, Delta$),
    rule(name: "Infer-Lam", $Gamma_0, X, x : X tack t : tau out Gamma_1, x : X, Delta$, $Gamma_0 tack lambda x. t : X -> tau out Gamma_1, Delta$),
  )
  #rules(
    rule(name: "Infer-App", $?$, $Gamma_0 tack t space s : X out space ?$),
    rule(name: "Infer-Let", $?$, $Gamma_0 tack "let" x = s "in" t : tau out space ?$),
  )
] <fig-f25-infer>
