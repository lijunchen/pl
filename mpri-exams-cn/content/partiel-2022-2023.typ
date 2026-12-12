#import "../exam.typ": *

#let LL = math.cal("L")
#let FS = $sans("F")_LL^sans("Simple")$
#let FP = $sans("F")_LL^sans("Prim")$
#let FY = $sans("F")_LL^sans("Poly")$
#let rcd = math.sans("rcd")
#let make = math.sans("make")
#let proj = math.sans("proj")
#let dot2 = math.class("binary", sym.bullet)
#let el = math.class("relation", sym.arrow.r.squiggly)
#let kw(s) = text(weight: "bold", s)

#exam([可扩展记录],
  kind: [MPRI 2-4 期中考试],
  date: [2022/11/30],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文或英文作答——如果法文是你的母语，建议用法文作答。题目按逻辑顺序排列，许多题目并不依赖于前面的题目。#footnote[译注　原卷日期误作 2022/30/11。]])

这次考试的目标是在 System #sf[F] 中形式化可扩展记录，并为其定型、编译。我们在图 1 中回顾 System #sf[F] 的定义。它以类型常量集合 $cal(G)$ 和常量集合 $cal(C)$ 为参数，后者又分为构造子和析构子。我们用 $(cal(A))$ 指称对常量所作的假设（详见课上所述），这些假设用来保证 #sf[F] 的可靠性。我们用 $tau$ 表示类型，$M$ 表示显式类型的项，$Gamma$ 表示类型环境，$Delta$ 表示描述常量类型的初始类型环境。

设 $LL$ 是一个（可能很大的）有序标签集合。当 $L$ 是 $LL$ 的子集并且我们写出形如 $(P)^(ell in L)$ 的表达式时，总是假定 $L$ 中的标签 $ell$ 按顺序枚举。

在用 OCaml 写的例子中，你可以使用语言的所有特性，例如序对、数据类型、let 绑定、模式匹配_等等_。在例子中，我们（明确地）把 $LL$ 限制为集合 ${sans("foo"), sans("bar")}$，简称 #sf[foobar]。在数学中写作 $sans("name")_ell^L$ 的标识符，在 OCaml 代码中写作 `name_L_ℓ`，例如 `proj_foobar_foo` 表示 $proj_sans("foo")^sans("foobar")$。

#fig(caption: [System #sf[F] 的定义])[
  #set align(left)
  *语法*
  $
    tau & ::= alpha | tau -> tau | forall alpha. tau | g space overline(tau) \
    M & ::= x | lambda x : tau. M | M space M | Lambda alpha. M | M space tau | c
  $
  *定型规则*
  #rules(
    rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
    rule(name: "Const", $c : tau in Delta$, $Gamma tack c : tau$),
    rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
    rule(name: "Tabs", $Gamma, alpha tack M : tau$, $Gamma tack Lambda alpha. M : forall alpha. tau$),
  )
  #rules(
    rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$, $Gamma tack M_1 space M_2 : tau_2$),
    rule(name: "Tapp", $Gamma tack M : forall alpha. tau$, $Gamma tack M space tau' : tau[alpha <- tau']$),
  )
  *语义*
  #grid(columns: 2, column-gutter: 3em, align: horizon,
    $
      V & ::= lambda x : tau. M | Lambda alpha. V | c space overline(tau) space V_1 dots V_n quad (1) \
      E & ::= [thin] space M | V space [thin] | [thin] space tau | Lambda alpha. [thin] \
      (lambda x : tau. M) space V & --> M[x <- V] \
      (Lambda alpha. V) space tau & --> V[alpha <- tau]
    $,
    rule(name: "Context", $M --> M'$, $E[M] --> E[M']$))
  (1) 其中 $n < italic("arity")(c)$，或者当 $c$ 是构造子时 $n = italic("arity")(c)$。
] <fig-p22-F>

== 简单记录

$LL$ 上的_简单记录_记作 $FS$。它是 #sf[F] 的一个实例，用来模拟如下 OCaml 风格的记录类型声明：
$ sans("type") space overline(alpha)_ell space rcd^L = {(ell : alpha_ell)^(ell in L)} $
做法是对 $LL$ 的每个非空子集 $L$ 引入：
- 一个元数为 $|L|$ 的新类型常量 $rcd^L$，
- 一个新构造子 $make^L$，
- 一族新的析构子 $proj_m^L$，其中 $m in L$。

注意，这引入了新的常量，但没有引入新的原语。简单记录 $sans("F")_({sans("foo"), sans("bar")})^sans("Simple")$ 可以在 OCaml 中由一个具有如下签名的模块提供：
#block(inset: (left: 2em))[
  #kw[module type] SIMPLE = #kw[sig] \
  #h(1.5em) #kw[type] $alpha$ rcd_foo \
  #h(1.5em) #kw[val] make_foo : $alpha -> alpha$ rcd_foo \
  #h(1.5em) #kw[val] proj_foo_foo : $alpha$ rcd_foo $-> alpha$ \
  #h(1.5em) #kw[type] $alpha$ rcd_bar \
  #h(1.5em) #kw[val] make_bar : $alpha -> alpha$ rcd_bar \
  #h(1.5em) #kw[val] proj_bar_bar : $alpha$ rcd_bar $-> alpha$ \
  #h(1.5em) #kw[type] $(alpha, beta)$ rcd_foobar \
  #h(1.5em) #kw[val] make_foobar : $alpha -> beta -> (alpha, beta)$ rcd_foobar \
  #h(1.5em) #kw[val] proj_foobar_foo : $(alpha, beta)$ rcd_foobar $-> alpha$ \
  #h(1.5em) #kw[val] proj_foobar_bar : $(alpha, beta)$ rcd_foobar $-> beta$ \
  #kw[end]
]

#question[
  用 OCaml 给出接口 SIMPLE 的一个实现（具有预期的语义）。
]

#question[
  给出 $FS$ 所需的 $delta$ 规则族。
]

#question[
  *陈述*为保证 $FS$ 的可靠性、常量必须满足的假设 $(cal(A))$，并*证明它们*。你可以假定标准的辅助引理成立，但要明确指出所用引理的名称。
]

#question[
  如何为 $FS$ 加入空记录？这个扩展是否仍然安全（不需要论证）？
]

== 原始记录

我们考虑另一种语言 $FP$，它用_原始记录_扩展了 #sf[F]。语法和定型规则扩展如下，其中 $L$ 取遍 $LL$ 的所有非空子集：
$ tau ::= dots | {(ell : tau_ell)^(ell in L)} #h(4em) M ::= dots | {(ell = M_ell)^(ell in L)} | M dot2 ell $
#rules(
  rule(name: "Record", $forall ell in L quad Gamma tack M_ell : tau_ell$, $Gamma tack {(ell = M_ell)^(ell in L)} : {(ell : tau_ell)^(ell in L)}$),
  rule(name: "Access", $Gamma tack M : {(ell : M_ell)^(ell in L)}$, $m in L$, $Gamma tack M dot2 ell : tau_m$),
)
#footnote[译注　原文如此。#rule-name("Access") 前提中的 $M_ell$ 应为 $tau_ell$，结论中的 $M dot2 ell$ 应为 $M dot2 m$。]
原始记录的语义描述如下：
$
  V & ::= dots | {(ell = V)^(ell in L)} && #h(4em) L subset.eq LL \
  E & ::= dots | ??? \
  {(ell = V_ell)^(ell in L)} dot2 m & --> V_m && #h(4em) m in L subset.eq LL
$

#question[
  补全新求值上下文的定义。
]

#question[
  非形式地（并简要地）描述 $FS$ 与 $FP$ 之间主要的（语法以外的）区别。
]

#question[
  固定 $m$，设 $A$ 是集合 ${sigma | exists overline(alpha), tau, space emptyset tack Lambda overline(alpha). lambda x : tau. x dot2 m : sigma}$。给出 $A$ 的一个更明确的描述。

  我们这样定义类型上的实例关系 $prec.eq$：当 $overline(beta) in.not sans("ftv")(forall overline(alpha). sigma)$ 时，$forall overline(alpha). sigma prec.eq forall overline(beta). sigma[overline(alpha) <- overline(sigma)']$。给出 $A$ 的一个极小子集 $B$，使得 $A$ 的所有元素仍然都是 $B$ 的某个元素的实例。（$B$ 通常称为主解集。）
]

#question[
  我们希望证明 $FP$ 的类型可靠性。解释为什么即使把各个构造看作语法糖、用常量的应用替换它们，$FP$ 也不能被看作图 1 中（以及课上）给出的 #sf[F] 的一个实例。
]

#question[
  描述 #sf[F] 的一个小扩展，使得在用常量的应用替换记录构造之后，$FP$ 成为 #sf[F] 的一个实例。
]

#question[
  证明 $FP$ 类型可靠性的另一种方法，是给出一个从 $FP$ 到 $FS$ 的翻译，写成 elaboration 判断 $Gamma tack M : tau el N$（其中 $Gamma tack M : tau$ 是 $FP$ 中的判断，$N$ 是 $FS$ 中的项），并且这个翻译保持语义，意即程序的语义与其翻译的语义能够紧密对应。

  给出这样一个翻译，以及类型和定型上下文的翻译 $sem(dot)$，使得 $Gamma tack M : tau el N$ 还蕴涵 $sem(Gamma) tack N : sem(tau)$。（只需给出定义，不必证明关于它们的任何性质。）
]

#question[
  陈述“elaboration 在 $FP$ 与 $FS$ 之间建立了一个正向模拟”这一事实。（只需写出应当成立的陈述，不必证明它。）
]

#question[
  你可以假定 elaboration 是确定性的。为保证 elaboration 是保持语义的，还需要什么其他陈述？（给出需要证明的精确陈述，但不必证明它们。）
]

== 带多态访问的记录

现在我们探讨 $FP$ 的另一种定型，称为 $FY$。为此，我们暂时考虑较简单的情形，即 $LL$ 为 ${sans("foo"), sans("bar")}$。

我们假定给定两个抽象类型，它们在 OCaml 中可以声明为
#block(inset: (left: 2em))[
  #kw[type] abs \
  #kw[type] $alpha$ pre
]
其中 #sf[pre] 是单射的。#footnote[单射性是指 $tau space sans("pre") = sigma space sans("pre")$ 蕴涵 $tau = sigma$，这保证 #sf[pre] 可以用来限制 GADT 定义中构造子的上域。在 OCaml 中，我们实际上需要让它保持具体，例如“`type 'a pre = P : 'a -> 'a pre`”，以便类型检查器能验证它确实是单射的。不过，你应当假定它是抽象的并且是单射的。]

我们提出如下接口 POLY，在 OCaml 中为 $sans("F")_({sans("foo"), sans("bar")})^sans("Poly")$ 建模。
#let cm(x) = text(fill: luma(140), x)
#block(inset: (left: 2em))[
  #kw[module type] POLY = #kw[sig] \
  #h(1.5em) #kw[type] $(alpha, beta)$ rcd \
  #h(1.5em) #kw[val] make_foo : #cm[$(* forall alpha. *)$] $alpha -> (alpha$ pre, abs) rcd \
  #h(1.5em) #kw[val] make_bar : #cm[$(* forall alpha. *)$] $alpha ->$ (abs, $alpha$ pre) rcd \
  #h(1.5em) #kw[val] make_foobar : #cm[$(* forall alpha. forall beta. *)$] $alpha -> beta -> (alpha$ pre, $beta$ pre) rcd \
  #h(1.5em) #kw[val] proj_foo : #cm[$(* forall alpha. forall beta. *)$] $(alpha$ pre, $beta)$ rcd $-> alpha$ \
  #h(1.5em) #kw[val] proj_bar : #cm[$(* forall alpha. forall beta. *)$] $(alpha, beta$ pre) rcd $-> beta$ \
  #kw[end]
]
注释中写出的量词使我们可以把这个 OCaml 接口读回为带显式（且有序的）量词的 #sf[F] 类型。

#question[
  我们希望证明这是带多态访问的记录的一个安全接口。为此，我们把 `make_` 声明看作记录的构造子，把 `proj_` 声明看作记录的析构子，并把它们当作显式类型的常量来处理。给出在这一设定下 $sans("F")_sans("foobar")^sans("Poly")$ 应使用的 $delta$ 规则。
]

#question[
  证明这些 $delta$ 规则满足假设 $(cal(A))$ 中主体归约的部分。你可以假定标准的辅助引理成立，但要明确指出所用引理的名称。
]

#question[
  证明记录常量满足假设 $(cal(A))$ 中进展性的部分。你可以假定标准的辅助引理成立，但要明确指出所用引理的名称。
]

== 一个朴素的实现

这一节的目标是给出带多态访问的记录的一个安全但低效的实现，作为接口 POLY 的一个 OCaml 模块。它的语义应当对应于上一节所描述的语义。即：`make_foo`、`make_bar`、`make_foobar` 构造的结构分别表现为定义域为 ${sans("foo")}$、${sans("bar")}$ 和 ${sans("foobar")}$ 的记录，而 `proj_foo` 和 `proj_bar` 分别表现为对字段 `foo` 和 `bar` 的投影。

我们先看这个问题的一个更简单的实例：实现一个单字段记录，其字段可能有定义，也可能没有，称为_盒子_（box）。我们提出如下不安全的 OCaml 实现：
```
module Box_unsafe = struct
  type α box = Empty : α box | Full : α -> α box
  let empty = Empty
  let box x = Full x
  let unbox x = match x with Full x -> x | Empty -> assert false
end
```

#question[
  给出这个模块的 OCaml 接口 `BOX_unsafe`，它使类型 `box` 的实现保持抽象。
]

#question[
  解释为什么这个接口是不安全的。
]

只需修改类型（并删去带断言的死分支），我们就可以给出 `Box` 的一个安全实现，其接口如下：
```
module type BOX = sig
  type α box
  val empty : abs box
  val box : α -> α pre box
  val unbox : α pre box -> α
end
```

#question[
  用 OCaml 给出接口 `BOX` 的一个安全实现 `Box`。_（提示：你可以使用 GADT。）_
]

#question[
  填补下面骨架中的省略号，给出接口 `POLY` 的一个（低效的）OCaml 实现，它用 `Box` 表示记录字段。
  ```
  module Poly_boxed (Box : BOX) : POLY = struct
    open Box ...
  end
  ```
]

这样我们就有了带多态访问的记录的一个安全、良类型的实现。
```
module Poly_ineff = Poly_boxed (Box)
```

#question[
  解释为什么这个实现是低效的。
]

== 多态访问的更好实现

现在的目标是为多态访问构建一个更好的实现。为此，我们要用 OCaml 实现带多态访问的记录，_即_给出一个签名为 `POLY` 的结构，并且只使用简单记录，因为简单记录是高效的。

我们可以分两步进行：先定义多态记录的一个实现 `Poly_simple`，它使用带多态访问的记录，但只访问定义域已知的记录，形式是如下的函子：
```
module Poly_simple (R : POLY) : POLY = struct
  ...
end
```
下面的 `Poly_copy` 是这个签名的一个平凡实现，但并不令人满意，因为它只是照搬了参数的实现：
```
module Poly_copy (R : POLY) : POLY = struct
  type (α, β) rcd = (α, β) R.rcd
  let make_foo x = R.make_foo x
  let make_bar x = R.make_bar x
  let make_foobar x y = R.make_foobar x y
  let proj_foo x = R.proj_foo x
  let proj_bar x = R.proj_bar x
end
```
不过，我们可以_变换_这个实现，修改函子体中（原卷以灰色标出的）部分，从而得到所需的 `Poly_simple` 实现。

#question[
  给出一个实现 `Poly_simple`。这可以通过一种称为 concretization 的变换方法来完成，它类似于去函数化：关键的一步是对类型 `rcd` 的新定义，它用一个（GADT）和类型来表示不同定义域的记录。
]

#question[
  最后，变换代码，用简单记录取代对多态记录的简单使用，从而填写如下骨架中的代码：
  ```
  module Poly (R : SIMPLE) : POLY = struct
    ...
  end
  ```
]

多态记录通常还提供记录扩展，_即_一个操作 ${M sans("with") ell = N}$，它用一个新字段 $m$ 扩展记录 $M$，忽略这个字段（如果有定义的话）先前的值。形式地，其语义由如下归约规则定义：
$ {{(ell = V_ell)^(ell in L)} sans("with") m = V} --> {(ell = V_ell)^(ell in L, ell < m), m = V, (ell = V_ell)^(ell in L, ell > m)} $
其中 $L$ 是 $LL$ 的任意子集，$m$ 是 $L$ 中的任意标签。

#question[
  补全下面应当加入接口 `POLY` 的一行，把对字段 `foo` 的扩展描述为一个新常量：
  ```
  val with_foo : ...
  ```
  补全应当加入 `Poly` 实现（末尾）的代码
  ```
  let with_foo = ...
  ```
  （因此，代码可以使用前面的定义。）
]

#question[
  `with_foo` 应当被看作析构子还是构造子？（非常简要地论证。）
]

#let rds = $attach(-->, br: delta)$

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  ```
  module Simple : SIMPLE = struct
    type α rcd_foo = {foo : α}
    let make_foo x = {foo = x}
    let proj_foo_foo r = r.foo
    type β rcd_bar = {bar : β}
    let make_bar x = {bar = x}
    let proj_bar_bar r = r.bar
    type (α, β) rcd_foobar = {foo : α; bar : β}
    let make_foobar x y = {foo = x; bar = y}
    let proj_foobar_foo r = r.foo
    let proj_foobar_bar r = r.bar
  end
  ```
  （当然也可以用元组而不是记录给出其他解。）
]

#sol(2)[
  $delta$ 归约由所有如下 $delta$ 规则组成：
  $ proj_m^L space (tau_ell)^(ell in L) space (make^L space (sigma_ell)^(ell in L) (V_ell)^(ell in L)) --> V_m #h(4em) (delta_(L.m)) $
  其中 $L$ 取遍 $LL$ 的非空子集，$m$ 属于 $L$。#footnote[译注　原卷漏写了此归约的箭头和结果。]
]

#sol(3)[
  $delta$ 规则应当_保持定型_，并_保证记录析构子的进展性_。我们把 $delta$ 规则的并称为 $delta$。

  _情形：$delta$ 规则的主体归约。若 $Gamma tack M : tau$ 且 $M rds M'$，则 $Gamma tack M' : tau$。_

  _证明。_设 $Gamma tack M : tau$ #h(0.3em) $bold((3))$ 且 $M attach(-->, br: delta_(L.m)) M'$ #h(0.3em) $bold((4))$。即 $M$ 必定形如 $proj_m^L space (tau_ell)^(ell in L) space (make^L space (sigma_ell)^(ell in L) space (V_ell)^(ell in L))$，其中 $m in L$。对 (3) 两次应用定型反演 (1)，对每个 $ell in L$ 我们有 $Gamma tack V_ell : tau_ell$，并且 $tau$ 等于 $tau_m$。特别地，我们有 $Gamma tack V_m : tau$#footnote[译注　原卷误作 $Gamma tack V_m :: tau$。]，正如所期望的。

  _情形：常量的进展性。对任意形如 $proj_m^L space (tau_ell)^(ell in L) space V$ 的 $M$，若 $tack M : tau'$，则对某个 $M'$ 有 $M rds M'$。_

  _证明。_设 $macron(alpha) tack proj_m^L space (tau_ell)^(ell in L) space V : tau$。按构造，$m in L$。由定型反演 (1)，$tau$ 必定等于 $tau_m$，并且 $macron(alpha) tack V : rcd^L space (tau_ell)^(ell in L)$。由分类引理 (2)，$V$ 必定是一个形如 $make^L space (tau_ell)^(ell in L) space (W_ell)^(ell in L)$ 的记录值。因此由 $delta_(L.m)$，$M --> W_m$。#footnote[译注　原卷此处漏写了下标 $m$。]

  (1) 和 (2) 是标准的辅助引理。
]

#sol(4)[
  加入一个零元类型常量 $rcd^emptyset$ 和一个零元构造子 $make^emptyset$。没有析构子，因此没有新的归约规则。这个扩展是安全的。
]

#sol(5)[
  $
    E ::= dots & | E dot2 m && #h(4em) m in LL \
    & | {(ell = V_ell)^(ell in L), m = E, (ell = M_ell)^(ell in L')} && #h(4em) m in.not L union.plus L' subset.eq LL
  $
]

#sol(6)[
  原始记录对每个标签 $ell$ 只有一个构造 $M dot2 ell$，用来投影所有在字段 $ell$ 上有定义的记录，而不论其他字段。相反，简单记录对不同定义域的记录使用不同的投影操作。
]

#sol(7)[
  $ A = {forall overline(alpha). {ell : tau_ell}^(ell in L) -> tau_m | L subset.eq LL and m in L and forall ell in L, sans("ftv")(tau_ell) subset.eq overline(alpha)} $
  $ B = {forall overline(alpha). {ell : alpha_ell}^(ell in L) -> alpha_m | L subset.eq LL, m in L} $
]

#sol(8)[
  我们不能用一个具有_唯一_类型方案的常量来为记录访问建模。事实上，它应当具有前面问题中的所有类型。
]

#sol(9)[
  只需允许类型常量被重载，_即_在 $Delta$ 中给出一个类型的集合，而不是单个类型。相应地，在规则 #rule-name("Const") 中，$c : tau in Delta$ 应当表示 $tau in Delta(c)$。
]

#sol(10)[
  类型的翻译：
  $ sem(alpha) = alpha #h(2em) sem(tau_1 -> tau_2) = sem(tau_1) -> sem(tau_2) #h(2em) sem({(ell : tau_ell)^(ell in L)}) = rcd^L space (tau_ell)^(ell in L) #h(2em) sem(forall alpha. tau) = forall alpha. sem(tau) $
  定型上下文的翻译：
  $ sem(Gamma, alpha) = sem(Gamma), alpha #h(4em) sem(Gamma, x : tau) = sem(Gamma), x : sem(tau) $
  #footnote[译注　原卷在这两组公式中分别误写为 $sem(tau -> tau)$ 和 $sem(G)$。]elaboration：
  #rules(rule(name: "Elab-Record", $forall ell in L, space Gamma tack M_ell : tau_ell el N_ell$, $Gamma tack {ell = M_ell}^(ell in L) : {ell : tau_ell}^(ell in L) el make^L space (sem(tau_ell))^(ell in L) space (N_ell)^(ell in L)$))
  #rules(
    rule(name: "Elab-Access", $Gamma tack M : {(ell : tau_ell)^(ell in L)} el N$, $m in L$, $Gamma tack M dot2 m : tau_m el proj_m^L space (sem(tau_ell))^(ell in L) space N$),
    rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau el x$),
    rule(name: "Const", $c : tau in Delta$, $Gamma tack c : tau el c$),
  )
  #footnote[译注　原卷 #rule-name("Elab-Record") 的结论写作 $Gamma tack {ell = M_ell}^(ell in L) : {ell : tau_ell}^(ell in L) el make^L (M_ell)^(ell in L)$，#rule-name("Elab-Access") 的结论写作 $Gamma tack M dot2 ell : tau_m el proj_m^L space N$：两者都略去了目标项的显式类型实参，前者还误用了源字段项 $M_ell$（应为 $N_ell$），后者误用了标签 $ell$（应为 $m$）。这里按目标演算的语法和各自的前提订正。]
  #rules(
    rule(name: "Elab-Fun", $Gamma, x : tau tack M : sigma el N$, $Gamma tack lambda x : tau. M : tau -> sigma el lambda x : sem(tau). N$),
    rule(name: "Elab-App", $Gamma tack M_1 : sigma -> tau el N_1$, $Gamma tack M_2 : sigma el N_2$, $Gamma tack M_1 space M_2 : tau el N_1 space N_2$),
  )
  #rules(
    rule(name: "Tabs", $Gamma, alpha tack M : tau el N$, $Gamma tack Lambda alpha. M : forall alpha. tau el Lambda alpha. N$),
    rule(name: "Tapp", $Gamma tack M : forall alpha. tau el N$, $Gamma tack M space tau' : tau[alpha <- tau'] el N space sem(tau')$),
  )
]

#sol(11)[
  $ Gamma tack M : tau el N and M --> M' quad ==> quad exists N', space Gamma tack M' : tau el N' and N --> N' $
  #footnote[译注　原卷结论的最后一项误写为 $M' --> N'$。]
]

#sol(12)[
  值相互对应：$Gamma tack M : tau el N quad ==> quad (M "是值" <==> N "是值")$。（因此，后向模拟作为推论成立。）
]

#sol(13)[
  $
    sans("proj_foo") space tau space sigma space (sans("make_foo") space tau' space V) & --> V && #h(3em) (delta_(sans("foo").sans("foo"))) \
    sans("proj_bar") space tau space sigma space (sans("make_bar") space tau' space V) & --> V && #h(3em) (delta_(sans("bar").sans("bar"))) \
    sans("proj_foo") space tau space sigma space (sans("make_foobar") space tau' space sigma' space V space W) & --> V && #h(3em) (delta_(sans("foobar").sans("foo"))) \
    sans("proj_bar") space tau space sigma space (sans("make_foobar") space tau' space sigma' space V space W) & --> W && #h(3em) (delta_(sans("foobar").sans("bar")))
  $
]

#sol(14)[
  我们只处理情形 $delta_(sans("foobar").sans("foo"))$，其他情形类似。设 $macron(alpha) tack sans("proj_foo") space tau_1 space sigma_1 space (sans("make_foobar") space tau_2 space sigma_2 space V space W) : tau$ #h(0.3em) $bold((2))$。我们必须证明 $macron(alpha) tack V : tau$ #h(0.3em) $bold((3))$。对 (2) 应用定型反演 (1)，我们相继得到 $macron(alpha) tack sans("make_foobar") space tau_2 space sigma_2 space V space W : (tau space sans("pre"), sigma) space sans("rcd")$，其中 $tau_1$ 等于 $tau$，然后 $macron(alpha) tack V : tau$，_即_ (3)，正如所期望的。

  (1) 是一个标准引理。
]

#sol(15)[
  设 $M$ 是记录析构子的良类型完全应用。有两个析构子 `proj_foo` 和 `proj_bar`。我们只考虑 `proj_foo` 的完全应用，`proj_bar` 的证明类似。于是 $M$ 形如 $sans("proj_foo") space tau space sigma space V$，并且 $macron(alpha) tack M : tau_0$ #h(0.3em) $bold((3))$。我们必须证明 $M$ 可以归约 #h(0.3em) $bold((4))$。对 (3) 应用定型反演 (1)，我们有 $macron(alpha) tack V : (tau space sans("pre"), sigma) space sans("rcd")$。由分类引理 (2)，要么
  - $V$ 形如 $sans("make_foo") space tau' space W$，并且 $M$ 由 $(delta_sans("foo")^sans("foo"))$ 归约，要么
  - $V$ 形如 $sans("make_foobar") space tau' space sigma' space W space W'$，并且 $M$ 由 $(delta_sans("foo")^sans("foobar"))$ 归约。
  在两种情况下 $M$ 都可以归约，这就证明了 (4)。

  (1) 和 (2) 是标准引理，从略。
]

#sol(16)[
  ```
  module type BOX_unsafe = sig
    type α box
    val empty : α box
    val box : α -> α box
    val unbox : α box -> α
  end
  ```
]

#sol(17)[
  这个实现是不安全的，因为在对良类型的表达式 `unbox empty` 求值时，断言会失败。
]

#sol(18)[
  ```
  module Box : BOX = struct
    type α box = Empty : abs box | Full : α -> α pre box
    let empty = Empty
    let box x = Full x
    let unbox x = match x with Full x -> x
  end
  ```
]

#sol(19)[
  ```
  module Poly_boxed (Box : BOX) : POLY = struct
    open Box
    type (α, β) rcd = { foo : α box; bar : β box }
    let make_foo (x : α) = {foo = box x; bar = empty}
    let make_bar y = {foo = empty; bar = box y}
    let make_foobar x y = { foo = box x; bar = box y }
    let proj_foo (type a) (r : (a pre, β) rcd) = unbox r.foo
    let proj_bar (type b) (r : (α, b pre) rcd) = unbox r.bar
  end
  ```
]

#sol(20)[
  它为每个记录分配与 $LL$ 成正比的内存，而与其定义域 $L$ 的大小成正比的内存就足够了。
]

#sol(21)[
  ```
  module Poly_simple (R : POLY) : POLY = struct
    type (α, β) rcd =
      | Hfoo    : (α pre, abs) R.rcd -> (α pre, abs) rcd
      | Hbar    : (abs, β pre) R.rcd -> (abs, β pre) rcd
      | Hfoobar : (α pre, β pre) R.rcd -> (α pre, β pre) rcd
    let make_foo x = Hfoo (R.make_foo x)
    let make_bar x = Hbar (R.make_bar x)
    let make_foobar x y = Hfoobar (R.make_foobar x y)
    let proj_foo (type a) (type b) (x : (a pre, b) rcd) =
      match x with Hfoo x -> R.proj_foo x | Hfoobar x -> R.proj_foo x
    let proj_bar (type a) (type b) (x : (a, b pre) rcd) =
      match x with Hbar x -> R.proj_bar x | Hfoobar x -> R.proj_bar x
  end
  ```
]

#sol(22)[
  ```
  module Poly (R : SIMPLE) : POLY = struct
    type (α, β) rcd =
      | Hfoo    : α R.rcd_foo        -> (α pre, abs) rcd
      | Hbar    : β R.rcd_bar        -> (abs, β pre) rcd
      | Hfoobar : (α, β) R.rcd_foobar -> (α pre, β pre) rcd
    let make_foo x = Hfoo (R.make_foo x)
    let make_bar x = Hbar (R.make_bar x)
    let make_foobar x y = Hfoobar (R.make_foobar x y)
    let proj_foo (type a) (type b) (r : (a pre, b) rcd) =
      match r with Hfoo r -> R.proj_foo_foo r | Hfoobar r -> R.proj_foobar_foo r
    let proj_bar (type a) (type b) (r : (a, b pre) rcd) =
      match r with Hbar r -> R.proj_bar_bar r | Hfoobar r -> R.proj_foobar_bar r
  end
  ```
]

#sol(23)[
  ```
  val with_foo : (α, β) rcd -> γ -> (γ pre, β) rcd

  let with_foo (type a) (type b) (r : (a, b) rcd) x : (γ pre, b) rcd =
    match r with
    | Hfoo _    -> make_foo x
    | Hbar _    -> make_foobar x (proj_bar r)
    | Hfoobar _ -> make_foobar x (proj_bar r)
  ```
]

#sol(24)[
  作为析构子，因为它在被完全应用时会归约。
]
