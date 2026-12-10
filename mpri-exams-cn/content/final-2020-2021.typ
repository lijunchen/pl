#import "../exam.typ": *

#let unit = math.sans("unit")
#let plug = math.sans("plug")
#let prog(t, e) = $chevron.l #t, #e chevron.r$
#let redN = $attach(->, br: N)$
#let redNs = $attach(->, br: N, tr: star)$
#let redM = $attach(->, br: M)$
#let redMs = $attach(->, br: M, tr: star)$
#let redK = $attach(->, br: K)$
#let redKs = $attach(->, br: K, tr: star)$
#let NN = math.cal("N")
#let Er = math.cal("E")
#let vp(a) = $abs(#a)_V$
#let tp(a) = $abs(#a)$
#let cp(a) = $norm(#a)$
#let sb(t, x) = $#t space {#x}$
#let ok = math.italic("True")
#let tk = math.class("relation", $attach(tack, br: cal(K))$)
#let hk = math.class("relation", sym.arrow.l.hook)
#let lo(i) = $attach(floor.l, br: #i)$
#let lc(i, p) = $attach(floor.r, bl: #i, tr: in #p)$
#let wit(p) = $attach(lr(floor.l \_ floor.r), tr: in #p)$
#let hl(n) = box(fill: yellow, inset: (x: 1.5pt, y: 2pt), $?_#n$)
#let adq = $sans("adequacy")_N$
#let APP = math.sans("APP")
#let LAM = math.sans("LAM")
#let HOLE = math.sans("HOLE")
#let LIFT = math.sans("LIFT")

#exam([终止性证明与求值],
  kind: [MPRI 2-4 期末考试],
  date: [2021/03/10],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文或英文作答——如果法文是你的母语，建议用法文作答。])

这次考试研究简单类型 $lambda$ 演算的终止性证明的计算内容，分别在按名调用求值策略下（第 1 节）以及一种未指定的求值策略下（第 2 节）进行。图 1 回顾了它的核心语法和静态语义。之后我们为这个演算加入控制操作符（第 3 节）。

#fig(caption: [简单类型 $lambda$ 演算])[
  #grid(columns: 2, column-gutter: 4em,
    $
      t, t_0, t_1 & ::= && quad "（项）" \
      & #h(0.6em) | #h(0.6em) x && quad "（变量）" \
      & #h(0.6em) | #h(0.6em) lambda x. t && quad "（抽象）" \
      & #h(0.6em) | #h(0.6em) t_0 space t_1 && quad "（应用）" \
      v & ::= && quad "（值）" \
      & #h(0.6em) | #h(0.6em) lambda x. t
    $,
    $
      A, B, C & ::= && quad "（类型）" \
      & #h(0.6em) | #h(0.6em) unit && quad "（基类型）" \
      & #h(0.6em) | #h(0.6em) A -> B && quad "（函数）" \
      Gamma & ::= && quad "（上下文）" \
      & #h(0.6em) | #h(0.6em) epsilon.alt && quad "（空）" \
      & #h(0.6em) | #h(0.6em) Gamma, x : A && quad "（变量声明）"
    $)
  #box(stroke: 0.5pt, inset: 3pt, $Gamma tack t : A$)
  #rules(
    rule($Gamma(x) = A$, $Gamma tack x : A$),
    rule($Gamma, x : A tack t : B$, $Gamma tack lambda x. t : A -> B$),
    rule($Gamma tack t_0 : A -> B$, $Gamma tack t_1 : A$, $Gamma tack t_0 space t_1 : B$),
  )
] <fig-f21-stlc>

== 按名调用语义

我们如下定义按名调用的归约上下文：
$
  E & ::= && quad "（上下文）" \
  & #h(0.6em) | #h(0.6em) star && quad "（空）" \
  & #h(0.6em) | #h(0.6em) E dot t && quad "（cons）" \
  p & ::= && quad "（程序）" \
  & #h(0.6em) | #h(0.6em) prog(t, E)
$
上下文是由内向外表示的：$star$ 表示空上下文，而 $E dot t$ 表示“带洞的项” $E[[thin] space t]$（采用非形式的记号）。

#question[
  定义函数 #sf[plug]，它把项 $t$ 插入求值上下文 $E$，从而得到一个项。（可以随意使用模式匹配。）
]

为简洁起见，并按照通常的做法，我们把 $plug space E space t$，即把项 $t$ 插入上下文 $E$ 的结果，写作 $E[t]$。特别地，程序 $prog(t, E)$ 可以理解为表示项 $E[t]$。

我们通过图 2 的推理系统定义上下文上的定型关系。判断 $Gamma | E : A tack B$ 表示上下文 $E$ 等待一个类型为 $A$ 的项，以在顶层产生一个类型为 $B$ 的结果。

#question[
  证明 #sf[plug] 保持良类型性，_即_若 $Gamma tack prog(t, E) : C$，则 $Gamma tack E[t] : C$。
]

#fig(caption: [按名调用求值上下文的类型系统])[
  #box(stroke: 0.5pt, inset: 3pt, $Gamma | E : A tack B$)
  #rules(
    rule($Gamma | star : A tack A$),
    rule($Gamma tack t : A$, $Gamma | E : B tack C$, $Gamma | E dot t : A -> B tack C$),
  )
  #box(stroke: 0.5pt, inset: 3pt, $Gamma tack p : A$)
  #rules(rule($Gamma tack t : A$, $Gamma | E : A tack C$, $Gamma tack prog(t, E) : C$))
] <fig-f21-ctx>

我们如下定义程序上的一步按名调用归约关系：
$
  prog(lambda x. t_0, E dot t_1) & redN prog(t_0 space {x |-> t_1}, E) \
  prog(t_0 space t_1, E) & redN prog(t_0, E dot t_1)
$
其中记号 $t_0 space {x |-> t_1}$ 表示通常的、在 $t_0$ 中把变量 $x$ 代换为 $t_1$ 的避免捕获的代换。更一般地，给定一个把变量映射到项的环境 $gamma$，我们用 $sb(t, gamma)$ 表示相应的代换。我们把求值关系 $redNs$ 定义为一步归约关系 $redN$ 的自反传递闭包。求值的结果是如下形式的程序值：
$ w ::= prog(v, star) #h(4em) v ::= lambda x. t $
为了证明按名调用求值的终止性，我们引入以下相互归纳的逻辑谓词：
$
  vp(unit)(v) & = ok \
  vp(A -> B)(v) & = forall t, tp(A)(t) => forall E, cp(B)(E) => NN(prog(v, E dot t)) \
  cp(A)(E) & = forall v, vp(A)(v) => NN(prog(v, E)) \
  tp(A)(t) & = forall E, cp(A)(E) => NN(prog(t, E)) \
  tp(Gamma)(gamma) & = forall x, tp(Gamma(x))(gamma(x))
$
其中
$ NN(p) = exists w, p redNs w $
在依赖类型理论中把 $NN(p)$ 看作一个谓词，可以把它理解为由一对东西构成的子集类型：一个与计算相关的见证 $w$（正规化后得到的值），以及一个与计算无关的 $p redNs w$ 的证明（说明这个值确实是由原程序得到的）。

下文我们考虑一种假想的擦除机制，记作 $Er(-)$，它去掉依赖类型理论中证明见证的与计算无关的成分，结果得到一个无类型 $lambda$ 项。例如，给定 $NN(p)$ 的一个见证 $(w, q)$，擦除 $Er((w, q))$ 应当得到 $w$，去掉见证“$w$ 确实来自 $p$”这一纯逻辑事实的证明。在这次考试中，我们只要求你对少数几个证明见证提出擦除的可能结果。注意，我们_不_关心这种擦除机制一般如何运作：你只需保证在我们考虑的具体证明上，擦除产生合法的程序。

#question[
  证明以下命题：
  $
    forall t_0 space t_1 space E, NN(prog(t_0, E dot t_1)) => NN(prog(t_0 space t_1, E)) \
    forall t_0 space t_1 space E, NN(prog(t_0 space {x |-> t_1}, E)) => NN(prog(lambda x. t_0, E dot t_1))
  $
  我们把第一个命题的证明见证称为 $APP$（_即_ $APP in forall t_0 space t_1 space E, NN(prog(t_0, E dot t_1)) => NN(prog(t_0 space t_1, E))$），把第二个命题的证明见证称为 $LAM$（_即_ $LAM in forall t_0 space t_1 space E, NN(prog(t_0 space {x |-> t_1}, E)) => NN(prog(lambda x. t_0, E dot t_1))$）。这些证明见证的计算内容是什么？给出与它们的擦除 $Er(APP)$ 和 $Er(LAM)$ 相对应的 $lambda$ 项。
]

按照约定，我们用 $overline(v)$ 表示谓词 $vp(A)(v)$ 的见证，$overline(E)$ 表示谓词 $cp(A)(E)$ 的见证，$overline(t)$ 表示谓词 $tp(A)(t)$ 的见证，$overline(gamma)$ 表示 $tp(Gamma)(gamma)$ 的见证。

为了标明一个表达式所见证的命题，我们使用类型标注 $attach(lr(floor.l p floor.r), tr: in P)$，它断言 $p$ 是命题 $P$ 的一个见证。由于类型标注可能很长并且相互嵌套，本文使用一个（无害的）排版手法：成对的左右括号用一个整数作下标，无歧义地加以编号，使读者能快速地把它们配对。例如，我们会写 $lo(1) lo(2) f lc(2, P => Q) lo(2) p lc(2, P) lc(1, Q)$来表明 $f$ 见证蕴涵 $P => Q$，$p$ 见证命题 $P$，而 $f space p$ 见证 $Q$。

我们用记号 $wit(P)$ 表示命题 $P$ 的与计算无关的见证，其中符号“$\_$”代表“满足命题 $P$ 的任意合法证明”。

充分性引理把良类型的项和求值上下文与相应的逻辑谓词联系起来：

#lemma(name: "按名调用演算的充分性")[设 $t$ 是在上下文 $Gamma$ 中类型为 $A$ 的良类型项。设 $gamma$ 是满足 $tp(Gamma)(gamma)$ 的环境。那么，对每个满足 $cp(A)(E)$ 的求值上下文 $E$，程序 $prog(sb(t, gamma), E)$ 是正规化的，_即_我们有 $NN(prog(sb(t, gamma), E))$。]

#question[
  我们考虑充分性引理的如下“证明即程序”形式：
  $
    & adq in forall Gamma space t space A, Gamma tack t : A => forall gamma, tp(Gamma)(gamma) => tp(A)(sb(t, gamma)) \
    & adq space Gamma space x space A space wit(Gamma tack x : A) space gamma space overline(gamma) = hl(1) \
    & adq space Gamma space (t_0 space t_1) space B space wit(Gamma tack t_0 space t_1 : B) space gamma space overline(gamma) = \
    & quad lambda E space attach(lr(floor.l overline(E) floor.r), tr: in cp(B)(E)). \
    & quad lo(1) APP space (sb(t_0, gamma)) space (sb(t_1, gamma)) space E \
    & quad #h(0.6em) lo(2) floor.l adq space Gamma space t_0 space (A -> B) space wit(Gamma tack t_0 : A -> B) space gamma space overline(gamma) attach(floor.r, tr: #$in forall E, cp(A -> B)(E) => NN(prog(sb(t_0, gamma), E))$) \
    & quad #h(2em) (E dot (sb(t_1, gamma))) \
    & quad #h(2em) (lambda v space attach(lr(floor.l overline(v) floor.r), tr: #$in forall t, tp(A)(t) => forall E, cp(B)(E) => NN(prog(v, E dot t))$). space overline(v) space (sb(t_1, gamma)) space (adq space Gamma space t_1 space A space wit(Gamma tack t_1 : A) space gamma space overline(gamma) space E space overline(E)) \
    & quad #h(0.6em) attach(floor.r, bl: 2, tr: in NN(prog(sb(t_0, gamma), E dot (sb(t_1, gamma))))) space attach(floor.r, bl: 1, tr: in NN(prog(sb((t_0 space t_1), gamma), E))) \
    & adq space Gamma space (lambda x. t) space (A -> B) space wit(Gamma tack lambda x. t : A -> B) space gamma space overline(gamma) = \
    & quad lambda E space attach(lr(floor.l overline(E) floor.r), tr: in hl(2)). space overline(E) space (lambda x. sb(t, gamma)) space (lambda t_1 space overline(t_1) space E' space overline(E'). \
    & quad #h(2em) lo(1) hl(3) space lo(2) adq space hl(4) space hl(5) space hl(6) space hl(7) space hl(8) space hl(9) space hl(10) space hl(11) space attach(floor.r, bl: 2, tr: in hl(12)) space attach(floor.r, bl: 1, tr: in hl(13)))
  $
  #footnote[译注　原卷在应用情形中递归调用充分性证明时，漏写了 $t_1$ 之后的类型参数 $A$。]你可以用一个命题（在类型标注中）或一个证明见证来填补余下的洞，从而完成这个“证明即程序”；或者，也可以从头写一个标准的数学证明。无论哪种方式，你的答案都将按其精确性评判：注意，魔鬼藏在细节之中。
]

#question[
  证明以下命题：
  $ forall A, cp(A)(star) $
  我们把这个命题的证明见证称为 $HOLE$（_即_ $HOLE in forall A, cp(A)(star)$）。它的计算内容是什么？给出与它的擦除 $Er(HOLE)$ 相对应的 $lambda$ 项。
]

#theorem(name: "按名调用求值的终止性")[若 $t$ 是空上下文中的良类型项，则 $t$ 是正规化的，_即_我们有 $NN(prog(t, star))$。]

#question[
  证明定理 1，即通过填补以下两个洞，给出这个定理的依赖类型版本：
  $
    sans("termination")_N & in hl(14) \
    sans("termination")_N & space hl(15)
  $
]

#question[
  给出与 $Er(adq)$ 相对应的 $lambda$ 项。
]

#question[
  给出与 $Er(sans("termination")_N)$ 相对应的 $lambda$ 项。这个对象是什么？
]

== 另一种模型

我们用另一个构造子扩展按名调用的归约上下文：
$
  E & ::= && quad "（上下文）" \
  & #h(0.6em) | #h(0.6em) (dots) \
  & #h(0.6em) | #h(0.6em) v dot E && quad "（snoc）"
$
其中 $v dot E$ 表示“带洞的项” $E[v[thin]]$（采用非形式的记号）。

#question[
  扩展练习 1 的 #sf[plug] 函数和图 2 的类型系统，以处理这个新的上下文构造子。
]

利用这个构造子，我们在程序上定义另一种一步归约关系：
$
  prog(v, E dot t_1) & redM prog(t_1, v dot E) \
  prog(t_0 space t_1, E) & redM prog(t_0, E dot t_1) \
  prog(v, (lambda x. t) dot E) & redM prog(t space {x |-> v}, E)
$
由此把求值关系 $redMs$ 定义为一步归约关系 $redM$ 的自反传递闭包。

为了证明终止性，我们引入以下相互归纳的逻辑谓词：
$
  vp(unit)(v) & = ok \
  vp(A -> B)(v_0) & = forall v_1, vp(A)(v_1) => forall E, cp(B)(E) => NN(prog(v_1, v_0 dot E)) \
  vp(Gamma)(gamma) & = forall x, vp(Gamma(x))(gamma(x)) \
  cp(A)(E) & = forall v, vp(A)(v) => NN(prog(v, E)) \
  tp(A)(t) & = forall E, cp(A)(E) => NN(prog(t, E))
$
其中
$ NN(p) = exists w, p redMs w $

#question[
  证明以下命题：
  $ forall A space v, vp(A)(v) => tp(A)(v) $
  我们把这个命题的证明见证称为 $LIFT$（_即_ $LIFT in forall A space v, vp(A)(v) => tp(A)(v)$）。给出与 $Er(LIFT)$ 相对应的 $lambda$ 项。
]

#question[
  仿照引理 1，陈述并证明一个充分性引理，把程序上的这种另一种归约关系与上面的逻辑谓词联系起来。

  你可以写一个标准的数学命题及其证明，也可以写一个“类型即命题”及其“程序即证明”。无论哪种方式，你的答案都将按其精确性评判：注意，魔鬼藏在细节之中。
]

#question[
  关于这个演算的归约策略，你能说些什么？

  提示：充分性引理的擦除也许能引导你找到答案。
]

== 加入控制操作符

我们用两个构造子扩展项的语法：
$
  t, t_0, t_1 & ::= && quad "（项）" \
  & #h(0.6em) | #h(0.6em) (dots) \
  & #h(0.6em) | #h(0.6em) kappa alpha. t && quad "（上下文捕获）" \
  & #h(0.6em) | #h(0.6em) E hk t && quad "（上下文应用）" \
  Delta & ::= && quad "（余上下文）" \
  & #h(0.6em) | #h(0.6em) epsilon.alt && quad "（空）" \
  & #h(0.6em) | #h(0.6em) Delta, alpha : A && quad "（余变量声明）"
$

#fig(caption: [带控制操作符的演算])[
  #grid(columns: 2, column-gutter: 3em, align: top,
    {
      box(stroke: 0.5pt, inset: 3pt, $Gamma tk t : A | Delta$)
      rules(rule($Gamma(x) = A$, $Gamma tk x : A | Delta$))
      rules(rule($Gamma, x : A tk t : B | Delta$, $Gamma tk lambda x. t : A -> B | Delta$))
      rules(rule($Gamma tk t_0 : A -> B | Delta$, $Gamma tk t_1 : A | Delta$, $Gamma tk t_0 space t_1 : B | Delta$))
      rules(rule($Gamma tk t : A | Delta, alpha : A$, $Gamma tk kappa alpha. t : A | Delta$))
      rules(rule($Gamma | E : A tk Delta$, $Gamma tk t : A | Delta$, $Gamma tk E hk t : B | Delta$))
    },
    {
      box(stroke: 0.5pt, inset: 3pt, $Gamma | E : A tk Delta$)
      rules(rule($Delta(alpha) = A$, $Gamma | alpha : A tk Delta$))
      rules(rule($Gamma tk t : A | Delta$, $Gamma | E : B tk Delta$, $Gamma | E dot t : A -> B tk Delta$))
      v(1em)
      box(stroke: 0.5pt, inset: 3pt, $Gamma tk p : A | Delta$)
      rules(rule($Gamma tk t : A | Delta, alpha : C$, $Gamma | E : A tk Delta, alpha : C$, $Gamma tk prog(t, E) : C | Delta$))
    })
] <fig-f21-control>

其中上下文变量（$alpha, beta, alpha_1, dots$）取自与项变量（$x, y, z, x_1, dots$）不相交的另一个集合。如果一个项中 $E hk t$ 的所有出现（如果有的话）都具有 $alpha hk t$ 的形式（$alpha$ 是某个上下文变量），就说这个项是_朴素的_（plain）。

我们采用如下的求值上下文定义：
$
  E & ::= && quad "（上下文）" \
  & #h(0.6em) | #h(0.6em) alpha && quad "（余变量）" \
  & #h(0.6em) | #h(0.6em) E dot t && quad "（cons）"
$
项和求值上下文都可以配备一个类型系统（图 3），我们假定它相对于归约关系 $redKs$ 是可靠的；$redKs$ 是以下一步归约的自反传递闭包：
$
  prog(lambda x. t_0, E dot t_1) & redK prog(t_0 space {x |-> t_1}, E) \
  prog(kappa alpha. t, E) & redK prog(t space {alpha |-> E}, E) \
  prog(t_0 space t_1, E) & redK prog(t_0, E dot t_1) \
  prog(E' hk t, E) & redK prog(t, E')
$

#question[
  设 $A$ 和 $B$ 是任意类型。给出一个类型为 $((A -> B) -> A) -> A$ 的朴素项 #sf[peirce]，_即_我们必须有
  $ epsilon.alt tk sans("peirce") : ((A -> B) -> A) -> A | epsilon.alt $
]

#question[
  证明函数应用 $t_0 space t_1$ 是多余的，因为它可以通过对一个本身不含任何应用的项做宏展开得到。为此，给出一个以两个项 $t_0$ 和 $t_1$ 为参数的项 $APP_(t_0, t_1)$，它的行为如同应用 $t_0 space t_1$，_即_满足 $prog(APP_(t_0, t_1), E) redKs prog(t_0, E dot t_1)$。
]

#question[
  给出一个从第 1 节的按名调用演算（图 1 和图 2）到上面的演算（图 3）的保类型翻译，涵盖项和求值上下文。（关键是要解释定型判断在从前者到后者的翻译过程中如何变化。）
]

#question[
  定义对这个演算进行终止性证明所需的逻辑谓词。陈述并证明一个充分性引理，把程序的归约与这些逻辑谓词联系起来。

  你可以写一个标准的数学命题及其证明，也可以写一个“类型即命题”及其“程序即证明”。无论哪种方式，你的答案都将按其精确性评判：注意，魔鬼藏在细节之中。
]

#question[
  在计算这个充分性引理的擦除时，能否省去求值上下文 $E$ 的语法表示（_即_ $tp(A)(t)$ 中的第一个参数）？
]
