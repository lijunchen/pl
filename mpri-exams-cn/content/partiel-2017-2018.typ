#import "../exam.typ": *

#let cbv = math.sans("cbv")
#let cbn = math.sans("cbn")
#let redv = $attach(-->, br: cbv)$
#let redn = $attach(-->, br: cbn)$
#let pred = $attach(=>, br: cbv)$
#let predstar = $attach(=>, tr: star, br: cbv)$
#let redvstar = $attach(-->, tr: star, br: cbv)$
#let app = math.class("binary", "@")
#let force = math.class("unary", "!")
#let Rel = math.cal("R")
#let kT = math.sans("T")
#let kR = math.sans("R")
#let row(..a) = $chevron.l #margs(a) chevron.r$
#let dfn = math.class("relation", $eq.def$)

#exam([按名调用；可扩展记录],
  kind: [MPRI 2-4 课程期中考试],
  date: [2017/12/01],
  duration: [3 小时],
  intro: [第 1 部分和第 2 部分相互独立。

  答案的评判依据是其正确性，以及清晰、简洁和精确的程度。题目没有要求时，不必给出理由。#footnote[译注　原卷为英法双语对照，此处据英文译出。]])

== 把按名调用编码为按值调用

在这一部分，我们研究一种程序变换，其目的是在按值调用的演算中模拟按名调用的求值策略。

我们使用纯的无类型 $lambda$ 演算。
$ t, u ::= x | lambda x. t | t app t #h(6em) v ::= lambda x. t $
这个演算配备了按值调用策略下的小步操作语义，定义如下：
#rules(
  rule(name: "BetaV", $(lambda x. t) app v redv t[v slash x]$),
  rule(name: "AppL", $t redv t'$, $t app u redv t' app u$),
  rule(name: "AppVR", $u redv u'$, $v app u redv v app u'$),
)
按名调用策略定义如下：
#rules(
  rule(name: "Beta", $(lambda x. t) app u redn t[u slash x]$),
  rule(name: "AppL", $t redn t'$, $t app u redn t' app u$),
)
我们关心如下的程序变换：
$
  sem(x) & = force x \
  sem(lambda x. t) & = lambda x. sem(t) \
  sem(t app u) & = sem(t) app (delta sem(u))
$
记号 $delta t$（“延迟 $t$”）和 $force t$（“强制 $t$”）定义如下：
$
  delta t & = lambda x. t && quad "其中" x in.not fv(t) \
  force t & = t app () && quad "其中" () "是任意一个闭值"
$
请尽可能使用这些记号，而不要把它们展开成底层的项。

#question[
  项 $force (delta t)$ 在按值调用下产生怎样的归约序列？论证时只需指出适用哪条（哪些）归约规则，以及为什么适用。
]

#question[
  考虑项 $t = (lambda x. x) app (lambda x. x)$。*a)* $t$ 在按名调用下如何归约？*b)* 它在变换下的像 $sem(t)$ 是什么？*c)* $sem(t)$ 在按值调用下如何归约？论证时指出适用哪些归约规则，以及为什么适用。
]

#question[
  考虑项 $t = (lambda x. lambda y. x) app (lambda x. x)$。*a)* $t$ 在按名调用下如何归约？*b)* 它在变换下的像 $sem(t)$ 是什么？*c)* $sem(t)$ 在按值调用下如何归约？论证时指出适用哪些归约规则，以及为什么适用。
]

#question[
  我们猜想 $t redn u$ 蕴涵 $sem(t) redvstar sem(u)$。根据你对前面几个问题的回答，证明或否证这个猜想。
]

我们引入按值调用的并行归约的概念，记作 $pred$，由以下规则定义：
#rules(
  rule(name: "ParaBetaV", $t_1 pred t_2$, $v_1 pred v_2$, $(lambda x. t_1) app v_1 pred t_2[v_2 slash x]$),
  rule(name: "ParaVar", $x pred x$),
  rule(name: "ParaLam", $t_1 pred t_2$, $lambda x. t_1 pred lambda x. t_2$),
  rule(name: "ParaApp", $t_1 pred t_2$, $u_1 pred u_2$, $t_1 app u_1 pred t_2 app u_2$),
)
程序变换 $sem(dot)$ 的正确性表述为如下的模拟引理：
$ #strong[模拟：] t redn u "蕴涵" sem(t) predstar sem(u). $

#question[
  证明模拟引理。要求给出精确的证明，每一步推理都要（简要地）说明理由。证明中要用到某条代换性质：请写出它的陈述，不必证明。
]

下文中，代换是从变量到项的全函数，并且几乎处处是恒等映射。我们用 $t[sigma]$ 表示把代换 $sigma$ 作用于项 $t$。

元变量 $sigma$ 和 $theta$ 表示代换。按照约定，$sigma$ 表示把变量映射到“源”项的代换，而 $theta$ 表示把变量映射到“变换后的”项的代换。

两个代换 $theta$ 和 $sigma$ 之间的关系 $Rel$ 定义如下：
$ theta Rel sigma quad <==> quad forall x. space force (theta(x)) pred sem(sigma(x)) $
借助这个定义，可以陈述一个非常一般的代换引理：
$ #strong[代换：] theta Rel sigma "蕴涵" sem(t)[theta] pred sem(t[sigma]). $

#question[
  证明这个代换引理。要求给出精确的证明，每一步推理都要（简要地）说明理由。
]

#question[
  你在问题 5 中提出的代换性质能否由上面的代换引理推出？证明之。
]

== 可扩展记录

这个练习的目标是为 System F 加入_可扩展记录_（extensible record）。“可扩展”是指可以写一个函数，向任意已有的记录添加任意字段，不论该记录还有哪些其他字段。

=== 带默认值的记录

假定给定可数的标签集 $ell in cal(L)$。带默认字段的记录在每个字段上都有定义。具有有限个字段的标准记录将在下一节讨论。

我们用记录类型 $row(rho)$ 扩展 System F 的类型，其中 $rho$ 是描述字段类型的_行_（row）。
$ tau ::= row(rho) #h(6em) rho ::= phi | partial tau | ell : tau; rho $
$phi$ 是行变量；$partial tau$ 描述每个标签的类型都是 $tau$ 的行；最后，$ell : tau; rho$ 描述标签 $ell$ 的类型为 $tau$、其余标签由 $rho$ 描述的行。

事实上，行还受到 kind 的约束：同一个标签不能在一行中重复出现，同一个行变量 $phi$ 的所有出现都表示同一个标签集。为此，除了普通类型的 kind $kT$ 之外，我们还引入 kind $kR space L$，其中 $L subset cal(L)$ 是该行_不应_定义的（有限）标签集。
$
  (->) : kT -> kT -> kT quad quad row(\_) : kR space emptyset -> kT quad quad partial : kT -> kR space L \
  (ell : \_; \_) : kT -> kR space ({ell} union.plus L) -> kR space L quad quad phi_L : kR space L
$
注意，$(ell : \_; \_)_(ell in cal(L))$ 是可数的一族常量，而符号 $partial$ 和 $(ell : \_; \_)_(ell in cal(L))$ 具有多个 kind（$L$ 可以是标签的任意有限子集）。

*记号*　我们通常省略行中的括号，直接写作 $ell_1 : tau_1; ell_2 : tau_2; tau$。我们还省略行变量的 kind 下标，写作 $phi$ 而不是 $phi_L$，但仍然要求同一个变量的所有出现具有相同的 kind。

#question[
  以下哪些类型是良 kind 的？
  $
    sigma_1 dfn tau -> partial tau quad quad
    sigma_2 dfn row(ell : tau; partial tau) quad quad
    sigma_3 dfn row(ell : tau_1; ell : tau_2; phi) quad quad
    sigma_4 dfn row(ell : tau_1; phi) -> row(phi)
  $
]

我们加入如下的左交换律 (1) 和幂等律 (2) 等式：
$
  ell_1 : tau_1; (ell_2 : tau_2; tau) = ell_2 : tau_2; (ell_1 : tau_1; tau) quad bold((1)) #h(4em) partial tau = (ell : tau; partial tau) quad bold((2))
$

类型等价 $equiv$ 包含等式 (1) 和 (2)，并且对等价性和同余性封闭（_即_同一个构造子应用于等价的参数所得的两个类型是等价的）。注意，类型等价只作用于行，而在同余的意义下保持其余类型不变。特别地，类型是可分解的，_即_ $tau_1 -> tau_2 equiv tau_1' -> tau_2'$ 当且仅当 $tau_1 equiv tau_1'$ 且 $tau_2 equiv tau_2'$，所有类型构造子也都类似。此外，我们有：
$
  (ell_1 : tau_1; rho_1) equiv (ell_2 : tau_2; rho_2) quad & <==> quad exists rho', space rho_1 equiv (ell_2 : tau_2; rho') and rho_2 equiv (ell_1 : tau_1; rho') \
  (ell : tau; rho) equiv partial sigma quad & <==> quad tau equiv sigma and rho equiv partial sigma
$
我们在等价的意义下对待 System F 的定型规则。你可以假定，课程的主要结果可以推广到在等价意义下处理类型的情形。下文我们直接用“相等”表示等价意义下的相等（_即_等价）。

我们用如下常量扩展表达式：
$
  partial : forall alpha. alpha -> row(partial alpha) quad quad
  \_ slash ell : forall alpha. forall phi. row(ell : alpha; phi) -> alpha \
  row(ell = \_; \_) : forall alpha. forall beta. forall phi. alpha -> row(ell : beta; phi) -> row(ell : alpha; phi)
$
我们把 $row(ell_1 = M_1; row(ell_2 = M_2; M))$ 写作 $row(ell_1 = M_1; ell_2 = M_2; M)$。（仅）在例子中，我们假定还有其他常量，例如整数、布尔值和条件表达式。

当记录常量被完全应用时，除非另有明确要求，我们可以省略类型应用。例如，我们写 $row(ell = M; N)$ 而不是 $row(ell = \_; \_) space tau space sigma space rho space M space N$。

#question[
  就这个例子解释，为什么在 $row(ell = \_; \_) space tau space sigma space rho space M space N$ 中可以无歧义地省略类型应用，_即_在任意定型上下文中，类型实参 $tau$、$sigma$ 和 $rho$ 都由 $M$ 和 $N$ 唯一确定。
]

#question[
  设 $ell_1$ 和 $ell_2$ 是不同的标签。#footnote[译注　原文此处写作 $h_1$ 和 $h_2$，据下文应为 $ell_1$ 和 $ell_2$。]考虑项 $M_0 dfn partial 0$ 和 $M_1 dfn row(ell_1 = italic("true"); M_0)$。

  *a)* $M_1$ 是良类型的吗（若是，给出它的类型）？请论证：要么导出矛盾，要么给出类型完全显式标注的项（包括所有可省略的类型应用）。

  *b)* 对 $M_1 slash ell_1$ 回答同样的问题。

  *c)* 对 $M_0 slash ell_2$ 回答同样的问题。

  *d)* 对 $M_1 slash ell_2$ 回答同样的问题。

  *e)* 对 $(sans("if true then") M_0 sans("else") M_1) slash ell_2$ 回答同样的问题。
]

记录的 $delta$ 归约定义为：
$
  partial V slash ell --> V quad (bold("Shar")) #h(3em)
  row(ell = V; W) slash ell --> V quad (bold("Proj")) #h(3em)
  row(ell' = V; W) slash ell --> W slash ell quad (bold("Skip"))
$

#question[
  描述记录值（记作 $R$）。
]

#question[
  *a)* $M_1$ 的求值结果是什么（给出归约步骤）？*b)* 对 $M_1 slash ell_2$ 回答同样的问题。
]

#question[
  对每个常量，指出它是构造子还是析构子。
]

#question[
  证明记录类型的值都是记录值。
]

#question[
  复用课程的框架（及其所有结果），证明这一扩展的可靠性。
]

=== 标准记录

现在转向标准记录。标准记录只在有限个字段上有定义，下面说明如何把它们当作带默认值的记录的特例得到。我们引入一个一元类型构造子 #sf[pre] 描述存在的字段，以及一个零元类型构造子 #sf[abs] 描述缺失的字段。我们还引入两个值构造子 #sf[Abs] 和 #sf[Pre] 以及一个析构子 #sf[get]，其类型如下：
$
  sans("Pre") : forall alpha. alpha -> sans("pre") alpha #h(4em)
  sans("Abs") : sans("abs") #h(4em)
  sans("get") : forall alpha. sans("pre") alpha -> alpha
$
我们提出如下操作，称为_标准操作_：
$
  {} dfn partial sans("Abs") #h(4em)
  {ell : M; N} dfn row(ell : sans("Pre") M; N) #h(4em)
  M.ell dfn space ?
$
我们把 ${ell_1 = M_1; dots {ell_n = M_n; M}}$ 简写为 ${ell_1 = M_1; dots ell_n = M_n; M}$，当 $M$ 是空记录 ${}$ 时简写为 ${ell_1 = M_1; dots ell_n = M_n}$。

#question[
  $M.ell$ 访问记录的 $ell$ 字段。假定该字段有定义，给出 $M.ell$ 的定义。
]

#question[
  引入 #sf[Pre]、#sf[Abs] 和 #sf[get] 之后，语义的定义需要调整吗？
]

#question[
  给出标准操作（${}$、${ell : \_; \_}$ 和 $\_.ell$）的类型。
]

#question[
  借助课程的框架，简要解释为什么加入标准记录后类型可靠性仍然成立。
]

#question[
  我们希望限制类型的形成，使得 $sans("Pre") M$ 和 #sf[Abs] 只能作为记录字段出现，而记录字段也只能是它们。例如，$lambda x : tau. sans("Abs")$、$sans("Pre") sans("Abs")$ 或 $row(ell_1 = (lambda x : tau. M); N)$ 这样的表达式是我们不希望出现的。

  *a)* 能否给每个类型符号再指定一个与原签名相互独立的 kind 签名来做到这一点（_即_类型必须同时符合两个签名才是良构的）？

  *b)* 为什么这可能破坏主体归约引理？我们如何验证主体归约确实得以保持？（不必去做。）
]

#question[
  *a)* 假定标准操作（${}$、${ell : \_; \_}$ 和 $\_.ell$）是向用户提供的唯一常量，解释为什么缺失的字段永远不会被读取。

  *b)* 如何形式地陈述这一性质？（不必证明。）
]

#question[
  字段被重新定义后，带默认值的记录仍然保留着它的旧值，尽管这些旧值再也无法访问。

  *a)* 如何解决这个问题？

  *b)* 那时记录值会是什么样的？
]

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  我们有 $force (delta t) redv t$。事实上，$force (delta t)$ 是 $(lambda x. t) app ()$ 的语法糖，其中 $x in.not fv(t)$，而 $()$ 是一个（闭）值。因此适用归约规则 #rule-name("BetaV")。归约结果是 $t[() slash x]$，也就是 $t$。（之后 $t$ 可能还可以继续归约。）
]

#sol(2)[
  *a)* 由 #rule-name("Beta")，$(lambda x. x) app (lambda x. x) redn lambda x. x$。由于 $lambda x. x$ 是值，不能再归约。

  *b)* 项 $sem(lambda x. x)$ 是 $lambda x. force x$。因此 $sem((lambda x. x) app (lambda x. x))$ 是 $(lambda x. force x) app (delta (lambda x. force x))$。

  *c)* 我们有
  $
    (lambda x. force x) app (delta (lambda x. force x)) & redv force (delta (lambda x. force x)) && quad "由 BetaV，因为 " delta t " 是值" \
    & redv lambda x. force x && quad "因为如前所述 " force (delta t) redv t
  $
  不能再归约。
]

#sol(3)[
  *a)* 由 #rule-name("Beta")，$(lambda x. lambda y. x) app (lambda x. x) redn lambda y. lambda x. x$。由于 $lambda y. lambda x. x$ 是值，不能再归约。

  *b)* 项 $sem((lambda x. lambda y. x) app (lambda x. x))$ 是 $(lambda x. lambda y. force x) app (delta (lambda x. force x))$。

  *c)* 我们有
  $ (lambda x. lambda y. force x) app (delta (lambda x. force x)) redv lambda y. force (delta (lambda x. force x)) quad "由 BetaV，因为 " delta t " 是值" $
  不能再归约。我们注意到出现了一个“强制/延迟”可约式 $force (delta (lambda x. force x))$，但它埋在一个 $lambda$ 抽象之下，因此在按值调用下不能归约。
]

#sol(4)[
  这个猜想是错的。上一题提供了反例。事实上，如果猜想成立，就应当有
  $ sem((lambda x. lambda y. x) app (lambda x. x)) redvstar sem(lambda y. lambda x. x) $
  即
  $ (lambda x. lambda y. force x) app (delta (lambda x. force x)) redvstar lambda y. lambda x. force x $
  但实际上我们有
  $ (lambda x. lambda y. force x) app (delta (lambda x. force x)) redv lambda y. force (delta (lambda x. force x)) attach(arrow.r.not, br: cbv) $
  问题出在埋在 $lambda$ 抽象之下的“强制/延迟”可约式。
]

#sol(5)[
  对 $t redn u$ 的推导进行归纳。关系 $redn$ 由 #rule-name("Beta") 和 #rule-name("AppL") 两条规则定义，因此证明分两种情形。（不需要基于大小的论证！参见这个证明的 Coq 版本。）

  *情形 #rule-name("Beta")*　假设为 $(lambda x. t) app u redn t[u slash x]$。目标是
  $ sem((lambda x. t) app u) predstar sem(t[u slash x]) $
  由程序变换的定义，左边的项是 $(lambda x. sem(t)) app (delta sem(u))$。这个项可以如下做一步并行归约：
  $ (lambda x. sem(t)) app (delta sem(u)) pred sem(t)[delta sem(u) slash x] $
  （这实际上也是一步普通的按值调用归约。容易验证按值调用的并行归约是自反的，因而包含普通的按值调用归约。）于是，为证明目标，只需再证明如下事实：
  $ sem(t)[delta sem(u) slash x] predstar sem(t[u slash x]) $
  这是一个代换引理的陈述，我们（按照题目的提示）假定它成立而不加证明。它的证明在后面给出（问题 6 和 7）。

  *情形 #rule-name("AppL")*　假设为 $t app u redn t' app u$，其中 $t redn t'$。目标是
  $ sem(t app u) predstar sem(t' app u) $
  其中（由归纳）可以假定 $sem(t) predstar sem(t')$。由变换的定义，目标是
  $ sem(t) app delta sem(u) predstar sem(t') app delta sem(u) $
  由于允许在应用的左边做并行归约，结果立即可得。（严格地说，$t pred t'$ 蕴涵 $t app u pred t' app u$ 由 #rule-name("ParaApp") 以及并行归约的自反性得出；而 $t predstar t'$ 蕴涵 $t app u predstar t' app u$ 可以利用前一事实对归约序列归纳证明。不深入到这一细节层次也是可以接受的。）
]

#sol(6)[
  对项 $t$ 的结构进行归纳。因此，证明分变量、$lambda$ 抽象和应用三种情形。（不需要基于大小的论证！参见这个证明的 Coq 版本。）

  *情形：变量*　目标是 $sem(x)[theta] pred sem(x[sigma])$。我们有：
  $
    & sem(x)[theta] \
    = & (force x)[theta] && quad "由变换的定义" \
    = & force (x[theta]) && quad "由 " force " 和代换的定义" \
    = & force (theta(x)) && quad "由代换的定义" \
    pred & sem(sigma(x)) && quad "由假设 " theta Rel sigma \
    = & sem(x[sigma]) && quad "由代换的定义"
  $

  *情形：$lambda$ 抽象*　目标是 $sem(lambda x. t)[theta] pred sem((lambda x. t)[sigma])$。我们有：
  $
    & sem(lambda x. t)[theta] \
    = & (lambda x. sem(t))[theta] && quad "由变换的定义" \
    = & lambda x. (sem(t)[theta]) && quad "由代换的定义，不失一般性地假定 " x fresh theta \
    pred & lambda x. sem(t[sigma]) && quad "由归纳假设和 ParaLam" \
    = & sem(lambda x. (t[sigma])) && quad "由变换的定义" \
    = & sem((lambda x. t)[sigma]) && quad "由代换的定义，不失一般性地假定 " x fresh sigma
  $

  *情形：应用*　目标是 $sem(t app u)[theta] pred sem((t app u)[sigma])$。我们有：
  $
    & sem(t app u)[theta] \
    = & (sem(t) app (delta sem(u)))[theta] && quad "由变换的定义" \
    = & sem(t)[theta] app delta (sem(u)[theta]) && quad "由 " delta " 和代换的定义" \
    pred & sem(t[sigma]) app delta sem(u[sigma]) && quad "由归纳假设以及 ParaApp、ParaLam" \
    = & sem(t[sigma] app u[sigma]) && quad "由变换的定义" \
    = & sem((t app u)[sigma]) && quad "由代换的定义"
  $
]

#sol(7)[
  问题 5 的解答中提出的性质是：
  $ sem(t)[delta sem(u) slash x] predstar sem(t[u slash x]) $
  因此只需证明更强的命题：
  $ sem(t)[delta sem(u) slash x] pred sem(t[u slash x]) $
  要验证这个命题可由上一题证明的代换引理推出，只需验证两个单点代换满足如下关系：
  $ [delta sem(u) slash x] Rel [u slash x] $
  由 $Rel$ 的定义，我们须验证对每个变量 $y$，下式成立：
  $ force (y[delta sem(u) slash x]) pred sem(y[u slash x]) $
  当 $y = x$ 时，这化为
  $ force (delta sem(u)) pred sem(u) $
  如问题 1 所述，它成立。当 $y != x$ 时，这化为
  $ force y pred sem(y) $
  它成立，因为 $sem(y)$ 就是 $force y$，而并行归约是自反的。
]

#sol(8)[
  只有 $sigma_2$ 是良构的。
]

#sol(9)[
  按照约定，$row(ell = M; N)$ 表示 $row(ell = \_; \_) space tau space sigma space rho space M N$，不妨记作 $M_0$。在显式类型的 System F 中，它只在某个上下文 $Gamma$ 中才有意义。设对某个 $tau_0$ 有 $Gamma tack M_0 : tau_0$。由定型反演，这蕴涵 $Gamma tack M : tau$ 和 $Gamma tack N : row(ell : sigma; rho)$。在显式类型的 System F 中，这唯一地确定了 $tau$ 和 $row(ell : sigma; rho)$，后者又在等价的意义下唯一地确定了 $sigma$ 和 $rho$。
]

#sol(10)[
  *a)* $M_0$ 是 $row(\_) space sans("int") space 0$#footnote[译注　原文如此，应为 $partial space sans("int") space 0$。]，类型为 $row(partial sans("int"))$，它等价于 $row(ell_1 : sans("int"); partial sans("int"))$。$M_1$ 是 $row(ell_1 = \_; \_) space sans("bool") space sans("int") space (partial sans("int")) space sans("true") space M_0$，类型为 $row(ell_1 : sans("bool"); partial sans("int"))$。

  *b)* $M_1 slash ell_1$ 是 $(\_ slash ell_1) space sans("bool") space (partial sans("int")) space M_1$，类型为 #sf[bool]。

  *c)* 由幂等律，$M_0$ 也具有类型 $(ell_2 : sans("int"); partial sans("int"))$。因此 $M_0 slash ell_2$ 是 $(\_ slash ell) space sans("int") space (partial sans("int")) space M_0$，类型为 #sf[int]。#footnote[译注　原文如此。前一个类型应写作 $row(ell_2 : sans("int"); partial sans("int"))$，析构子应为 $\_ slash ell_2$。]

  *d)* 注意 $M_0$ 也具有类型 $row(ell_1 : sans("bool"); ell_2 : sans("int"); partial sans("int"))$，由左交换律也具有类型 $row(ell_2 : sans("int"); ell_1 : sans("bool"); partial sans("int"))$。#footnote[译注　原文如此。由 a)，具有此类型的应是 $M_1$。]$M_1 slash ell_2$ 是 $(\_ slash ell_2) space sans("int") space (ell_1 : sans("bool"); partial sans("int")) space M_1$，类型为 #sf[int]。

  *e)* 它不是良类型的，因为它要求 $M_0$ 和 $M_1$ 具有相同的类型，_即_ $row(partial sans("int")) = row(ell_1 : sans("bool"); partial sans("int"))$。这蕴涵 $partial sans("int") = ell_1 : sans("bool"); partial sans("int")$，进而蕴涵 $sans("int") = sans("bool")$，而这确实是假的。
]

#sol(11)[
  记录值 $R$ 由以下文法给出：
  $ R := partial V | row(ell = V; R) $
  _即_具有形式 $row(ell_1 = V_1; dots row(ell_n = V_n; partial V) dots)$，或者用语法糖写作 $row(ell_1 = V_1; dots ell_n = V_n; partial V)$。
]

#sol(12)[
  *a)* $M_1$ 是值，不再归约。

  *b)* $M_1 slash ell_2 dfn row(ell_1 = italic("true"); partial 0) slash ell_2 --> partial 0 slash ell_2 --> 0$
]

#sol(13)[
  $\_ slash ell$ 是析构子，而 $partial$ 和 $row(ell = \_; \_)$ 是构造子。
]

#sol(14)[
  设 $macron(alpha) tack V : tau$。按情形分析，$V$ 是以下（两两不相容的）形式之一：
  - $Lambda alpha. W$；此时 $tau$ 是多态类型。
  - $lambda x. alpha M$；#footnote[译注　原文如此，应为 $lambda x. M$。]此时 $tau$ 是箭头类型。
  - 原语的部分应用；此时 $tau$ 是多态类型或箭头类型。
  - 构造子的完全应用：
    - $partial W$；此时 $tau$ 是记录类型。
    - $row(ell : V; W)$；此时 $tau$ 是记录类型。
  （每种情形都用到了定型反演。）注意记录类型、多态类型和箭头类型两两不相容。由于 $tau$ 是记录类型的情形只有最后一种，这只能在值是构造子的完全应用，_即_记录值时发生。
]

#sol(15)[
  复用参数化的框架，我们只需证明常量满足关于常量的进展性和主体归约要求。

  *常量的进展性*　唯一的析构子是 $(\_ slash ell)$。我们必须证明，良类型的、对值的完全应用确实可以归约。设 $macron(alpha) tack V slash ell : tau$ #h(0.3em) $bold((1))$。我们证明 $V slash ell$ 可以归约。对 (1) 应用定型反演，可知对某个行 $rho$ 有 $macron(alpha) tack V : row(ell : tau; rho)$。特别地，$V$ 是一个记录值，因而具有形式 $partial W$ 或 $row(ell' : W; R)$。前一种情形由 (Shar) 归约；后一种情形，若 $ell = ell'$ 则由 (Proj) 归约，否则由 (Skip) 归约。

  *常量的主体归约*　我们必须证明 $delta$ 归约保持良类型性。

  _子情形_ $partial V slash ell --> V$。设 $macron(alpha) tack partial V slash ell : tau$。由定型反演，我们有 $macron(alpha) tack partial V : row(ell : tau; rho)$，这又蕴涵 $macron(alpha) tack V : tau$，正如所期望的。

  _子情形_ $row(ell = V; W) slash ell --> V$。设 $macron(alpha) tack row(ell = V; W) slash ell : tau$。由定型反演，我们有 $macron(alpha) tack row(ell = V; W) : row(ell : tau; rho)$，这又蕴涵 $macron(alpha) tack V : tau$，正如所期望的。

  _子情形_ $row(ell' = V; W) slash ell --> W slash ell$。设 $macron(alpha) tack row(ell' = V; W) slash ell : tau$。由定型反演，我们有 $macron(alpha) tack row(ell' = V; W) : row(ell : tau; rho)$，这又蕴涵 $macron(alpha) tack V : sigma'$ 和 $macron(alpha) tack W : rho'$ #h(0.3em) $bold((2))$#footnote[译注　原文如此，应为 $row(rho')$。]，其中 $row(ell' : sigma'; rho') = row(ell : tau; rho)$。因此存在 $rho_0$，使得 $rho' = ell : tau; rho_0$ #h(0.3em) $bold((3))$ 且 $rho = ell' : sigma'; rho_0$。由 (3) 和 (2)，我们有 $macron(alpha) tack W slash ell : tau$，正如所期望的。
]

#sol(16)[
  $M.ell dfn sans("get") space (M slash ell)$
]

#sol(17)[
  需要。我们需要一条新的归约规则：
  $ sans("get") space (sans("Pre") M) --> M $
]

#sol(18)[
  $
    {} & : row(partial sans("Abs")) \
    {ell : \_; \_} & : forall alpha. forall beta. forall phi. alpha -> row(ell : beta; phi) -> row(ell : sans("Pre") alpha; phi) \
    \_.ell & : forall alpha. forall phi. row(ell : sans("Pre") alpha; phi) -> alpha
  $
]

#sol(19)[
  我们已经证明了带默认值的记录的类型可靠性。随后又引入了两个独立的类型 #sf[pre] 和 #sf[abs]，它们是代数数据类型：#sf[abs] 同构于单位类型，是可靠的；#sf[pre] 是一元积，也是可靠的。

  我们有三个相互独立的扩展，它们的值属于互不相交的类型。所以这些扩展的组合也是可靠的。

  注意，这种编码只是语法糖，与类型可靠性无关。
]

#sol(20)[
  *a)* 我们引入两个新的 kind：用于“普通”类型的 $N$ 和用于字段的 $F$。
  $
    sans("pre") : sans("N") -> sans("F") quad quad
    sans("abs") : sans("F") quad quad
    partial : sans("F") -> sans("F") quad quad
    (ell : \_; \_) : sans("F") -> sans("F") -> sans("F") quad quad
    row(\_) : sans("F") -> sans("N")
  $
  （不必区分字段和行，因为原先的签名已经区分了它们。）

  *b)* kind 限制了类型。类型变少意味着良类型的程序变少，这可能无意中破坏主体归约。因此，我们必须检查类型的良 kind 性在归约过程中得以保持。
]

#sol(21)[
  *a)* 记录访问 $\_.ell$ 调用记录投影 $\_ slash ell$，但记录访问的类型保证了只在字段确实存在时才这样做。

  *b)* 事实上，我们可以把 $\_ slash ell$ 的类型限制为 $forall alpha. forall phi. row(ell : sans("pre") alpha; phi) -> alpha$，同时仍然证明主体归约。这就保证了缺失的字段永远不会被投影，因而永远不会被读取。

  （我们甚至可以修改 $\_ slash ell$ 的语义，使它只在形如 $sans("Pre") V$ 的字段上成功，因而在 #sf[Abs] 字段上不归约，并在这一设定下证明类型可靠性。）
]

#sol(22)[
  *a)* 我们把记录扩展 $row(ell : \_; \_)$ 限制于尚没有字段 $ell$ 的记录：
  $ forall alpha. forall beta. forall phi. alpha -> row(ell : sans("Abs"); phi) -> row(ell : sans("Pre") alpha; phi) $
  于是字段 $ell$ 永远不会被加到已经有字段 $ell$ 的行上。

  然后，我们引入一个更灵活的记录扩展，作为新的析构子：
  $ row(ell arrow.l.double \_; \_) : forall alpha. forall beta. forall phi. alpha -> row(ell : sigma; phi) -> row(ell : sans("Pre") alpha; phi) $
  它在构造新记录时进行清理，归约规则如下：
  $
    row(ell arrow.l.double V; partial W) & --> row(ell = V; partial W) \
    row(ell arrow.l.double V; row(ell : V'; R)) & --> row(ell arrow.l.double V; R) \
    row(ell arrow.l.double V; row(ell' : V'; R)) & --> row(ell' = V'; row(ell arrow.l.double V; R))
  $

  *b)* $row(ell_1 : sans("Pre") tau_1; dots ell_n : sans("Pre") tau_n; partial sans("Abs"))$
]
