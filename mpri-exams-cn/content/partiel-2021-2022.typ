#import "../exam.typ": *

#let nw(x) = text(fill: blue, x)
#let unit = math.sans("unit")
#let ukn = math.class("normal", "?")
#let jn = math.class("relation", "⋈")
#let ng = math.class("relation", sym.triangle.stroked.small.l)
#let ps = math.class("relation", sym.triangle.stroked.small.r)
#let mat = math.class("relation", sym.prec.eq)
#let tam = math.class("relation", sym.succ.eq)
#let sh = math.class("unary", sym.sharp)
#let cst(..a) = $chevron.l #margs(a) chevron.r$
#let LS = math.cal("S")
#let LD = math.cal("D")
#let LG = math.cal("G")
#let tS = $attach(tack, br: LS)$
#let tD = $attach(tack, br: LD)$
#let tG = $attach(tack, br: LG)$
#let rS = $attach(-->, br: LS)$
#let rD = $attach(-->, br: LD)$
#let rDs = $attach(-->, br: LD, tr: star)$
#let el = math.class("relation", sym.arrow.r.squiggly)
#let dfn = math.class("relation", $eq.def$)
#let er(x) = $lr(ceil.l #x ceil.r)$

#exam([渐进类型],
  kind: [MPRI 2-4 期中考试],
  date: [2021/12/01],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文或英文作答——如果法文是你的母语，建议用法文作答。])

令 $LS$ 表示简单类型 $lambda$ 演算。在这道大题中，我们研究 $LG$：它在 $LS$ 上加入_渐进类型_（gradual typing），是 $LS$ 的一个显式定型的扩展。渐进类型允许把静态定型和动态定型结合起来。为此，我们先引入 $LD$，即 $LS$ 加上动态定型的扩展；然后通过 elaboration 到 $LD$ 给出 $LG$ 的静态语义和动态语义。

我们写 $attach(tack, br: cal(L)) M : tau$ 表示 $M$ 在语言 $cal(L)$ 中是良类型的且具有类型 $tau$，其中 $cal(L)$ 代表 $LS$、$LD$ 或 $LG$。类似地，我们写 $attach(-->, br: cal(L))$ 表示 $cal(L)$ 中的归约。（不过，从上下文能看清时，下标可能省略。）

*语法*　$LD$ 的类型和表达式的语法如下：
#grid(columns: 2, column-gutter: 3em,
  $
    tau & ::= unit | tau -> tau | #nw($ukn$) \
    #nw($zeta$) & #nw($::= unit | ukn -> ukn$) \
    #nw($jn$) & #nw($::= ng | ps$)
  $,
  $
    M & ::= V | M space M | #nw($cst(M : tau jn tau)$) \
    V & ::= () | lambda x : tau. M | #nw($cst(V : zeta ps ukn)$) \
    & #h(0.6em) #nw($| cst(V : tau_1 -> tau_2 jn tau'_1 -> tau'_2) | cst(V : unit jn unit)$)
  $)

*类型*　字母 $tau$ 取遍类型，它们（递归地）用一个新的原始类型 $ukn$ 扩展了简单类型，$ukn$ 表示一个_未知的_类型。字母 $zeta$ 取遍类型的一个子集，称为_形状_（shape），用于描述类型的顶层结构。注意，未知类型 $ukn$ _有意_不算在 $zeta$ 之内。

*实化*　称为_实化_（materialization）的关系 $mat$ 归纳定义如下：
#rules(
  $ukn mat tau$,
  $unit mat unit$,
  rule($tau_1 mat tau'_1$, $tau_2 mat tau'_2$, $tau_1 -> tau_2 mat tau'_1 -> tau'_2$),
)
实化在箭头类型上是协变的：因此它不是一种子类型。直观地说，实化提高类型的精度：它把未知类型 $ukn$ 的某些出现替换为别的类型。例如，我们有 $(ukn -> unit) mat (unit -> unit)$。逆关系 $tam$ 降低精度。

*表达式*　$LD$ 的表达式用类型转换表达式 $cst(M : tau jn tau')$ 扩展了 $LS$ 的表达式。注意 $jn$ 是一个只能取两个具体值的元变量，即 $ng$ 和 $ps$。也就是说，类型转换表达式有两种对偶形式：$cst(M : tau ng tau')$ 和 $cst(M : tau ps tau')$。两者都把渐进类型为 $tau$ 的项 $M$ 转换为渐进类型为 $tau'$ 的项，但它们对 $tau$ 与 $tau'$ 之间的关系有相反的要求：第一种形式要求 $tau mat tau'$，而第二种形式要求 $tau tam tau'$。因此，正类型转换 $cst(M : tau ps tau')$ 损失精度：它把类型为 $tau$ 的项 $M$ 变成类型为 $tau'$ 的项，而 $tau'$ 不如 $tau$ 精确。反之，负类型转换 $cst(M : tau ng tau')$ 把类型为 $tau$ 的项 $M$ 变成类型为 $tau'$ 的项，而 $tau'$ 比 $tau$ 更精确。

*值*　值 $V$ 照常包括常量和函数，以及_延迟的类型转换_。延迟的类型转换是以下两者之一：
- 浅层的正类型转换 $cst(V : zeta ps ukn)$；
- 在相同形状的类型之间的深层类型转换 $cst(V : tau_1 -> tau_2 jn tau'_1 -> tau'_2)$ 或 $cst(V : unit jn unit)$。

*记号*　为了利用两种对偶的类型转换形式之间的对称性，我们引入以下记号：
- 我们写 $attach(jn, tr: bot)$ 表示 $jn$ 的对偶：即 $attach(ng, tr: bot)$ 是 $ps$，$attach(ps, tr: bot)$ 是 $ng$。因此 $(attach(jn, tr: bot))^bot$ 等于 $jn$。
- 我们写 $attach(mat, tr: ng)$ 表示 $mat$，$attach(mat, tr: ps)$ 表示 $tam$，于是 $attach(mat, tr: jn)$ 根据元变量 $jn$ 的值表示 $mat$ 或 $tam$。

*定型*　$LD$ 的定型规则如下：
#rules(
  rule(name: "Var", $x : tau$, $Gamma tD x : tau$),
  rule(name: "Const", $Gamma tD () : unit$),
  rule(name: "App", $Gamma tD M : tau' -> tau$, $Gamma tD M' : tau'$, $Gamma tD M space M' : tau$),
)
#rules(
  rule(name: "Abs", $Gamma, x : tau tD M : tau'$, $Gamma tD lambda x : tau. M : tau -> tau'$),
  nw(rule(name: "Cast", $Gamma tD M : tau$, $tau attach(mat, tr: jn) tau'$, $Gamma tD cst(M : tau jn tau') : tau'$)),
)

*形状*　我们定义一个幂等函数 $sh$，它把类型 $tau$ 映射为一个形状 $zeta$ 或未知类型 $ukn$。（记住 $ukn$ 本身不是形状，而是被特殊处理的。）
$ sh unit = unit #h(4em) sh (tau -> tau') = ukn -> ukn #h(4em) sh ukn = ukn $

*语义*　$LD$ 的语义由一个按值调用、从左到右求值的小步归约关系 $rD$ 给出。浅层求值上下文 $E$ 是：
$ E ::= [thin] space M | V space [thin] | #nw($cst([thin] : tau jn tau')$) $
归约规则如下：
$
  (lambda x : tau. M) space V & rD M[x <- V] && #h(3em) #rule-name("Beta") \
  #nw($cst(V : tau_1 -> tau_2 jn tau'_1 -> tau'_2) space V'$) & #nw($rD cst((V space cst(V' : tau'_1 attach(jn, tr: bot) tau_1)) : tau_2 jn tau'_2)$) && #h(3em) #rule-name("Cast-App") \
  #nw($cst(V : ukn jn ukn)$) & #nw($rD V$) && #h(3em) #rule-name("Cast-Id") \
  #nw($cst(V : ukn ng tau)$) & #nw($rD cst(cst(V : ukn ng sh tau) : sh tau ng tau) quad tau != sh tau$) && #h(3em) #rule-name("Cast-Neg") \
  #nw($cst(V : tau ps ukn)$) & #nw($rD cst(cst(V : tau ps sh tau) : sh tau ps ukn) quad tau != sh tau$) && #h(3em) #rule-name("Cast-Pos") \
  #nw($cst(cst(V : zeta ps ukn) : ukn ng zeta)$) & #nw($rD V$) && #h(3em) #rule-name("Cast-Cancel")
$
#rules(rule(name: "Context", $M rD M'$, $E[M] rD E[M']$))
规则 #rule-name("Beta") 和 #rule-name("Context") 与通常一样。规则 #rule-name("Cast-App") 把位于应用内部的类型转换拆成位于应用外部的若干更小的类型转换，这样可能会露出一个 #rule-name("Beta") 可约式。#rule-name("Cast-Id") 移除平凡的类型转换。规则 #rule-name("Cast-Neg") 和 #rule-name("Cast-Pos") 把类型转换分解为更小的类型转换。规则 #rule-name("Cast-Cancel") 移除成功的类型转换：负类型转换所期望的形状，与“延迟的正类型转换”这个值的形状相符。

== 热身

#question[
  给出项 $M_1 dfn cst((lambda x : ukn. x) : ukn -> ukn ng unit -> unit) space ()$ 的完整归约序列。
]

#question[
  给出项
  $ M_2 dfn cst((lambda x : ukn. cst(x : ukn ng unit -> unit) space ()) : ukn -> unit ng unit -> unit) space () $
  的完整归约序列。结果是一个值吗？
]

#question[
  证明 $tau mat tau'$ 蕴涵 $sh tau mat sh tau'$。
]

#question[
  $(lambda x : ukn. x) space ()$ 在 $LD$ 中可定型吗？（简要论证。）
]

我们写 $tau^LS$ 表示 $LS$ 的类型，_即_不出现未知类型 $ukn$ 的类型 $tau$。我们写 $M^LS$ 表示 $LS$ 的项，_即_不含类型转换、且所有类型标注都形如 $tau^LS$ 的项 $M$。

#question[
  证明 $LD$ 是 $LS$ 的保守扩展，即：

  *(1)* $tS M^LS : tau^LS$ 当且仅当 $tD M^LS : tau^LS$；

  *(2)* $M_1^LS rS M_2^LS$ 当且仅当 $M_1^LS rD M_2^LS$。

  _（只需简短的论证，不需要详细的归纳证明。）_
]

#question[
  类型系统的定义是语法制导的吗？（只需回答是或否。）
]

我们用 $Omega$ 表示无类型 $lambda$ 项的集合。我们定义一个从 $LD$ 到 $Omega$ 的擦除函数 $|dot|$，它去掉抽象和类型转换上的类型标注。定义如下：
$
  |()| = () #h(2em) |x| = x #h(2em) |lambda x : tau. M| = lambda x. |M| #h(2em) |M_1 space M_2| = |M_1| space |M_2| \
  |cst(M : tau jn tau')| = |M|
$

#question[
  证明每个无类型 $lambda$ 项都是 $LD$ 中某个良类型项的擦除。
]

== 可靠性

我们通过主体归约和进展性证明 $LD$ 的可靠性。

#lemma(name: "主体归约")[若 $Gamma tD M : tau$ 且 $M rD M'$，则 $Gamma tD M' : tau$。]

#question[
  证明主体归约引理。请清楚地解释证明的结构，列出所有情形，并给出 #rule-name("Cast-App") 和 #rule-name("Cast-Neg") 两种情形的完整细节；其他情形的证明可以略去。
]

与通常一样，进展性的证明依赖于以下分类引理：

#lemma(name: "分类")[
  - _若 $tD V : unit$，则 $V$ 要么是值 $()$，要么是一个延迟的类型转换 $cst(V : unit jn unit)$。_
  - _若 $tD V : tau -> tau'$，则 $V$ 是 $dots$_
  - _若 $tD V : tau$ 是 $ukn$，则 $V$ 是 $dots$_
]

#question[
  补全分类引理陈述中的最后两种情形。
]

_类型转换错误_是一个形如 $macron(E)[cst(cst(V : zeta ps ukn) : ukn ng zeta')]$ 的项，其中 $zeta != zeta'$，$macron(E)$ 表示深层求值上下文，照常定义为：$macron(E) ::= [thin] | E[macron(E)]$。

#lemma(name: "进展性")[若 $tD M : tau$，则 $M$ 要么可以归约，要么是一个值，要么是一个类型转换错误。]

这个引理的证明较长，也有些复杂，这里不要求你证明。

== 渐进类型

我们用 $er(dot)$ 表示一个_部分_擦除函数，它从 $LD$ 中去掉_负_类型转换，在_正_类型转换上_没有定义_：
$
  er(()) = () #h(2em) er(lambda x : tau. M) = lambda x : tau. er(M) #h(2em) er(M_1 space M_2) = er(M_1) space er(M_2) #h(2em) er(cst(M : tau ng tau')) = er(M)
$
注意最后一条规则只适用于_负_类型转换。

现在我们把 $LG$ 作为 $LD$ 的一个变体引入，定义为：
$ Gamma tG M : tau quad <==> quad exists M' in LD, space M = er(M') and Gamma tD M' : tau $
#footnote[译注　原卷右侧写作 $exists tau, M' in LD, space M = er(M') and Gamma tD M' : tau$，多量化了一个 $tau$。按下文关于见证的说明，右侧的 $tau$ 应就是左侧给定的 $tau$，故删去。]
换句话说，$LG$ 的项对应于只含负类型转换 $cst(M : tau ng tau')$、不含正类型转换 $cst(M : tau ps tau')$ 的 $LD$ 项。类型转换在 $LG$ 中是隐式的：它们出现在定型推导中，但不出现在项的语法中。注意，函数标注 $lambda x : tau. M$ 中的类型 $tau$ 是 $LD$ 的类型，包括未知类型 $ukn$。

下文中，要证明 $tG M : tau$，只需给出一个称为见证的项 $M' in LD$，使得 $tD M' : tau$ 且 $er(M') = M$（不需要进一步的论证）。

#question[
  设 $M_3$ 是项 $lambda x : ukn. x space x$。通过给出一个见证项 $M'_3$，证明 $tG M_3 : ukn -> unit$。$M'_3$ 是唯一的吗？如果不是，再给出另一个见证 $M''_3$。
]

#question[
  设 $M_4$ 是项 $() space ()$。$M_4$ 在 $LG$ 中是良类型的吗？如果是，给出一个见证项 $M'_4$。
]

#question[
  设 $M_5$ 是项 $(lambda x : ukn. x space ()) space ()$。$M_5$ 在 $LG$ 中是良类型的吗？如果是，给出一个见证 $M'_5$。
]

我们也可以直接在 $LG$ 中表达定型：沿用 $LD$ 的定型规则，只把规则 #rule-name("Cast") 换成如下的实化规则：
#rules(rule(name: "Mat", $Gamma tG M : tau$, $tau mat tau'$, $Gamma tG M : tau'$))
下文中，你可以认为两种定义是等价的，并使用其中任意一种。

#question[
  设 $M_6$ 是恒等函数 $lambda x : ukn. x$。描述 $M_6$ 的所有类型，即满足 $tG M_6 : tau$ 的类型 $tau$。（需论证。）
]

#question[
  是否有 $tS M^LS : tau^LS$ 当且仅当 $tG M^LS : tau^LS$？
]

*精度*　我们把实化关系 $mat$ 逐点扩展到定型上下文：
$ Gamma mat Gamma' quad <==> quad dom Gamma = dom Gamma' and forall x in dom Gamma, space Gamma(x) mat Gamma'(x) $
我们还把实化关系 $mat$ 从类型扩展到 $LG$ 的项，如下：
#rules(
  rule(name: "P-Var", $x mat x$),
  rule(name: "P-Const", $() mat ()$),
  rule(name: "P-App", $M mat M'$, $N mat N'$, $M space N mat M' space N'$),
  rule(name: "P-Abs", $M mat M'$, $tau mat tau'$, $lambda x : tau. M mat lambda x : tau'. M'$),
)

#lemma(name: "单调性，承认")[若 $Gamma tG M : tau$ 且 $Gamma tam Gamma'$，则 $Gamma' tG M : tau$。]

#lemma(name: "静态渐进保证")[精度的降低保持良类型性：若 $tG M : tau$ 且 $M tam M'$，则 $tG M' : tau$。]

#question[
  证明静态渐进保证。
]

#question[
  证明：如果我们用规则 #rule-name("Beta") 和 #rule-name("Context") 来归约项，主体归约在 $LG$ 中将不成立。
]

我们改为把良类型项 elaborate 到 $LD$，以此给出 $LG$ 的语义。我们写 $Gamma tack M el M' : tau$ 表示 $Gamma tD M' : tau$ 且 $M = er(M')$。

#question(name: "语义")[
  我们的提议是：良类型项 $tG M : tau$ 的语义由任意满足 $Gamma tack M el M' : tau$ 的项 $M'$ 的语义给出。为什么这个提议有问题？（解释问题所在，但不要去解决它。）
]

== $LD$ 中的进展性

下面这道题是选做的，因为它很长，情形分析也有些复杂。只有时间充裕时才做。

#question(name: "选做")[
  证明进展引理。
]

#let rx(x) = text(fill: red, x)
#let u = math.sans("u")

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  与通常一样，我们省略 #rule-name("Context") 步骤，改为用#rx[红色]标出可约式。
  $
    M_1 & = #rx($cst((lambda x : ukn. x) : ukn -> ukn ng unit -> unit) space ()$) && #h(3em) (#rule-name("Cast-App")) \
    & rD cst(#rx($(lambda x : ukn. x) space cst(() : unit ps ukn)$) : ukn ng unit) && #h(3em) (#rule-name("Beta")) \
    & rD #rx($cst(cst(() : unit ps ukn) : ukn ng unit)$) && #h(3em) (#rule-name("Cast-Cancel")) \
    & rD ()
  $
]

#sol(2)[
  为简洁起见，我们把 #sf[unit] 写作 $u$（并省略 #rule-name("Context") 步骤）。
  $
    M_2 & = #rx($cst((lambda x : ukn. cst(x : ukn ng u -> u) space ()) : ukn -> u ng u -> u) space ()$) && #h(2em) (#rule-name("Cast-App")) \
    & rD cst(#rx($(lambda x : ukn. cst(x : ukn ng u -> u) space ()) space cst(() : u ps ukn)$) : u ng u) && #h(2em) (#rule-name("Beta")) \
    & rD cst(#rx($cst(cst(() : u ps ukn) : ukn ng u -> u)$) space () : u ng u) && #h(2em) (#rule-name("Cast-Neg")) \
    & rD cst(cst(cst(cst(() : u ps ukn) : ukn ng ukn -> ukn) : ukn -> ukn ng u -> u) space () : u ng u) \
    & attach(arrow.r.not, br: LD)
  $
  结果卡住了。特别地，规则 #rule-name("Cast-App") 不适用，因为应用中的 $cst(cst(() : unit ps ukn) : ukn ng ukn -> ukn)$ 不是值（它是一个类型转换错误）。
]

#sol(3)[
  我们对证明 $tau mat tau'$ 时所用的最后一条规则分情形，证明 $sh tau mat sh tau'$ #h(0.3em) $bold((1))$。

  _情形_ $ukn mat tau'$。此时 $sh tau$ 是 $ukn$，因此 (1) 成立。

  _情形_ $unit mat unit$。此时 $sh tau$ 和 $sh tau'$ 都是 #sf[unit]，因此 (1) 成立。

  _情形_ $tau_1 -> tau_2 mat tau'_1 -> tau'_2$。此时 $sh tau$ 和 $sh tau'$ 都是 $ukn -> ukn$，因此由 $mat$ 的自反性（它很容易由定义得出），(1) 成立。
]

#sol(4)[
  *它在 $LD$ 中不可定型*，因为这个应用是类型错误的：函数 $lambda x : tau. M$ 期望类型为 $ukn$ 的参数，却被应用于类型为 #sf[unit] 的 $()$。
]

#sol(5)[
  *(1) 定型：*$LS$ 中的定型推导显然是 $LD$ 中的定型推导。反之，$tD M^LS : tau^LS$ 的定型推导不可能提及规则 #rule-name("Cast")，也不可能有 $ukn$ 的任何出现。因此，它也是 $LS$ 中的推导。

  *(2) 归约：*由于 $LD$ 中的归约从不引入新的类型转换，从项 $M^LS$（它不含类型转换）出发的归约序列不可能用到任何 #rule-name("Cast-") 归约规则。因此，从 $LS$ 的项出发，可能的归约序列在 $LS$ 和 $LD$ 中完全相同。
]

#sol(6)[
  是。_（此外，不仅定型推导的形状，而且定型推导本身也是唯一的。）_
]

#sol(7)[
  我们归纳地定义一个从 $Omega$ 到 $LD$ 的编码 $sem(dot)$：
  $
    sem(()) = cst(() : unit ps ukn) #h(2em) sem(x) = x #h(2em) sem(lambda x. a) = cst((lambda x : ukn. sem(a)) : ukn -> ukn ps ukn) \
    sem(a_1 space a_2) = cst(sem(a_1) : ukn ng ukn -> ukn) space sem(a_2)
  $
  按照构造，对 $Omega$ 中的每个 $a$，我们有 $|sem(a)| = a$ 且 $Gamma tD sem(a) : ukn$，其中 $Gamma$ 把 $a$ 的自由变量绑定到 $ukn$。
]

#sol(8)[
  假设 $Gamma tD M : tau$ #h(0.3em) $bold((1))$ 且 $M rD M'$，证明 $Gamma tD M' : tau$。与通常一样，对 $M rD M'$ 归纳。

  _情形_ #rule-name("Context")。从略。（这是唯一依赖归纳假设的情形。）

  _情形_ #rule-name("Beta")。从略。

  _情形_ #rule-name("Cast-App")。假设为
  $ cst(V_1 : tau_2 -> tau_1 jn tau'_2 -> tau'_1) space V_2 rD cst((V_1 space cst(V_2 : tau'_2 attach(jn, tr: bot) tau_2)) : tau_1 jn tau'_1) $
  由 (1) 的定型反演，$tau$ 必定是 $tau'_1$，并且我们有 $Gamma tack V_1 : tau_2 -> tau_1$ #h(0.3em) $bold((2))$、$Gamma tack V_2 : tau'_2$ #h(0.3em) $bold((3))$ 以及 $tau_2 -> tau_1 attach(mat, tr: jn) tau'_2 -> tau'_1$，即 $tau_2 attach(mat, tr: jn) tau'_2$ #h(0.3em) $bold((4))$ 和 $tau_1 attach(mat, tr: jn) tau'_1$ #h(0.3em) $bold((5))$。(4) 可以等价地写作 $tau'_2 attach(mat, tr: attach(jn, tr: bot)) tau_2$ #h(0.3em) $bold((6))$。由 (3)、(6) 和 #rule-name("Cast")，有 $Gamma tack cst(V_2 : tau'_2 attach(jn, tr: bot) tau_2) : tau_2$。因此由 #rule-name("App")，$Gamma tack V_1 space cst(V_2 : tau'_2 attach(jn, tr: bot) tau_2) : tau_1$。最后，结合 (5)，我们有 $Gamma tack cst(V_1 space cst(V_2 : tau'_2 attach(jn, tr: bot) tau_2) : tau_1 jn tau'_1) : tau'_1$，正如所期望的。

  _情形_ #rule-name("Cast-Id")。平凡。

  _情形_ #rule-name("Cast-Neg")。假设为
  $ cst(V : ukn ng tau) rD cst(cst(V : ukn ng sh tau) : sh tau ng tau) $
  由 (1) 的定型反演，我们有 $Gamma tack V : ukn$ 和 $ukn mat tau$ #h(0.3em) $bold((7))$。由于 $ukn mat sh tau$（由 $mat$ 的定义）且 $sh tau mat tau$（容易验证），我们有 $Gamma tack cst(cst(V : ukn ng sh tau) : sh tau ng tau) : tau$。

  _情形_ #rule-name("Cast-Pos")。与 #rule-name("Cast-Neg") 类似。

  _情形_ #rule-name("Cast-Cancel")。平凡。
]

#sol(9)[
  - 若 $tD V : tau -> tau'$，则 $V$ 要么是一个函数 $lambda x : tau. M$，要么是一个延迟的函数类型转换 $cst(V' : tau_1 -> tau'_1 jn tau -> tau')$。
  - 若 $tD V : ukn$，则 $V$ 是一个形如 $cst(V' : zeta ps ukn)$ 的类型转换。
]

#sol(10)[
  $
    M'_3 & dfn lambda x : ukn. cst(x : ukn ng ukn -> unit) space x \
    M''_3 & dfn lambda x : ukn. cst(cst(x : ukn ng ukn -> ukn) space x : ukn ng unit) \
    M'''_3 & dfn cst(lambda x : ukn. cst(x : ukn ng ukn -> ukn) space x : ukn -> ukn ng ukn -> unit)
  $
  （还有许多其他解，例如插入恒等强制转换……）
]

#sol(11)[
  $M_4$ 在 $LG$ 中不可定型。_（这里有明显的类型错误；我们只能增加信息，不能靠丢掉信息把类型错误藏进动态检查。）_
]

#sol(12)[
  我们可以取问题 2 中的项 $M_2$ 作为 $M'_5$，即：
  $ M'_5 dfn cst((lambda x : ukn. cst(x : ukn ng unit -> unit) space ()) : ukn -> unit ng unit -> unit) space () $
  可选的项还有许多，其中一个更简单的是（$tau$ 任意）：
  $ M''_5 dfn (lambda x : ukn. cst(x : ukn ng unit -> unit -> tau) space ()) space () $
]

#sol(13)[
  它们都是箭头类型，_即_形如 $tau_1 -> tau_2$ 的类型。

  事实上，由于 $tG M_6 : ukn -> ukn$，并且对任意 $tau_1$ 和 $tau_2$ 有 $ukn -> ukn mat tau_1 -> tau_2$，由规则 #rule-name("Mat") 我们有 $tG M_6 : tau$。

  反之，设 $tG M_6 : tau$。我们对推导进行归纳，证明 $tau$ 是箭头类型 $tau_1 -> tau_2$。由定型反演，推导可能以规则 #rule-name("Abs") 结尾，此时结论是箭头类型；也可能以 #rule-name("Mat") 结尾：此时 $tG M_6 : tau'$ 且 $tau' mat tau$。由归纳假设，$tau'$ 是箭头类型 $tau'_1 -> tau'_2$。由 $mat$ 的反演，$tau$ 必定也是箭头类型 $tau_1 -> tau_2$。
]

#sol(14)[
  是的，这个性质成立。正方向是显然的，因为若 $tS M^LS : tau^LS$，则 $tD M^LS : tau^LS$ 成立，并且 $er(M^LS) = M^LS$。

  反之，设 $tG M^LS : tau^LS$。我们对推导进行归纳，证明规则 #rule-name("Mat") 只能_用在两个相同的类型之间，即形如 $cst(M : tau^LS ng tau^LS)$_。事实上，由归纳假设，#rule-name("Cast") 的前提总是形如 $tau^LS mat tau'$，而这就蕴涵 $tau' = tau^LS$。
]

#sol(15)[
  我们证明更强的性质：_若 $Gamma tG M : tau$ #h(0.3em) (1) 且 $M tam M'$ #h(0.3em) (2)，则 $Gamma tG M' : tau$ #h(0.3em) (3)_，对 $LG$ 中的定型推导和 $M tam M'$ 同时进行归纳。

  _情形_ #rule-name("Var")：$M$ 是 $x$ 或 $()$。此时 $M'$ 就是 $M$，因此 (3) 就是 (1)。

  _情形_ #rule-name("App")：$M$ 是 $M_1 space M_2$。由 (1) 的定型反演，我们有 $Gamma tack M_1 : tau_2 -> tau$ 和 $Gamma tack M_2 : tau_2$。由 (2) 的反演，我们知道 $M'$ 形如 $M'_1 space M'_2$，其中 $M_1 tam M'_1$ 且 $M_2 tam M'_2$。因此，由归纳假设，我们有 $Gamma tack M'_1 : tau_2 -> tau$ 和 $Gamma tack M'_2 : tau_2$。由规则 #rule-name("App") 得出 $Gamma tack M' : tau$。

  _情形_ #rule-name("Abs")：$M$ 是 $lambda x : tau_1. N$。由定型反演，我们知道 $Gamma, x : tau_1 tack M_1 : tau_2$ #h(0.3em) $bold((4))$，其中 $tau$ 是 $tau_1 -> tau_2$。由 (2)，我们知道 $M'$ 是 $lambda x : tau'_1. M'_1$，其中 $tau_1 tam tau'_1$ #h(0.3em) $bold((5))$ 且 $M_1 tam M'_1$。对 (4) 应用归纳假设，我们有 $Gamma, x : tau_1 tack M'_1 : tau_2$。由单调性和 (5)，我们有 $Gamma, x : tau'_1 tack M'_1 : tau_2$。由规则 #rule-name("Abs")，我们有 $Gamma tack lambda x : tau'_1. M' : tau'_1 -> tau_2$。由 (5)，我们有 $Gamma tack lambda x : tau'_1. M' : tau_1 -> tau_2$，_即_ (3)。

  _情形_ #rule-name("Mat")。由定型反演，我们有 $Gamma tack M : tau_1$ 和 $tau_1 mat tau$ #h(0.3em) $bold((6))$。由归纳假设，我们有 $Gamma tack M' : tau_1$，再由规则 #rule-name("Mat") 和 (6) 得出 $Gamma tack M' : tau$。
]

#sol(16)[
  取项 $M_7 dfn M_6 space () space ()$。对任意 $tau$ 我们有 $tack M_7 : tau$，因为由问题 13，$tack M_6 : unit -> unit -> tau$。于是我们会有 $M_7 attach(-->, br: LG, tr: star) () space () = M_4$，而如问题 11 所解释的，$attach(tack.not, br: LG) M_4 : tau$。

  另一个选择是取问题 12 中的 $M_5$ 作为 $M_7$：由问题 12 它是良类型的，但它也归约到 $M_4$，而由问题 11，$M_4$ 是类型错误的。
]

#sol(17)[
  一个项的 elaboration 不唯一，因此项的语义没有良好的定义，除非同一个项所有可能的 elaboration 总是具有相同的语义。
]

#sol(18)[
  对 $M$ 归纳。设 $tack M : tau$ #h(0.3em) $bold((1))$。我们假定 $M$ 不能归约，也不是类型转换错误，然后证明唯一剩下的可能是 $M$ 为值。注意，类型转换错误对求值上下文封闭。因此，若 $M$ 形如 $E[M']$，则 $M'$ 不能归约#footnote[译注　原文作 does reduce（能归约），按上下文应为不能归约。]，也不是类型转换错误；由于定型是组合的，$M'$ 也是良类型的，因此由归纳假设，它必定是一个值 #h(0.3em) $bold((2))$。

  _情形 $M$ 是 $()$ 或函数 $lambda x : tau. M'$。_此时 $M$ 是值，正如所期望的。

  _情形 $M$ 是应用 $M_1 space M_2$。_由于 $[thin] space M_2$ 是求值上下文，由 (2)，$M_1$ 必定是值。因此 $M_2$ 也是一个求值上下文#footnote[译注　原文如此，应为 $M_1 space [thin]$ 也是求值上下文。]，$M_2$ 也必定是值。由定型反演，$tack M_1 : tau_2 -> tau$。由分类引理，要么 $M_1$ 是函数，此时 $M$ 由 #rule-name("Beta") 归约；要么 $M_1$ 是函数强制转换，此时 $M$ 由 #rule-name("Cast-App") 归约。矛盾。

  _情形 $M$ 是强制转换 $cst(M' : tau' jn tau'')$。_由定型反演，$tau''$ 必定是 $tau$，并且 $tau' attach(mat, tr: jn) tau$ #h(0.3em) $bold((3))$。由于 $cst([thin] : tau' jn tau)$ 是求值上下文，$M'$ 必定是一个值 $V$。我们对 $sh tau' jn sh tau$ 分情形推理：
  - 情形 $ukn jn ukn$。这蕴涵 $tau'$ 和 $tau$ 都是 $ukn$。此时 $M$ 由 #rule-name("Cast-Id") 归约。矛盾。
  - 情形 $ukn jn zeta$。这蕴涵 $tau'$ 是 $ukn$。由 (3)，$jn$ 必定是 $ng$。此外，$sh sigma$ 是 $zeta$#footnote[译注　原文如此，此处及下一情形中的 $sigma$ 应为 $tau$。]，否则 $M$ 会由 #rule-name("Cast-Neg") 归约。由定型反演，我们有 $tack V : ukn$。由分类引理，$V$ 必定形如 $cst(V' : zeta' ps ukn)$。此外 $zeta' = zeta$，否则 $M$ 会是类型转换错误 $cst(cst(V' : zeta' ps ukn) : ukn ng zeta)$。于是 $M$ 由规则 #rule-name("Cast-Cancel") 归约。矛盾。
  - 情形 $zeta jn ukn$。这蕴涵 $tau'$ 是 $ukn$。#footnote[译注　原文如此；按此情形，应是 $tau$ 为 $ukn$。]由 (3)，$jn$ 必定是 $ps$。此外，$sh sigma$ 是 $zeta$，否则 $M$ 会由 #rule-name("Cast-Pos") 归约。于是 $M$ 是一个浅层的正类型转换，它是值。
  - 情形 $zeta jn zeta'$。由 (3)，我们有 $zeta = zeta'$。于是 $M$ 是一个深层类型转换的值。
]
