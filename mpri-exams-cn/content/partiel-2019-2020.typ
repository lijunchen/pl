#import "../exam.typ": *

#let tt = math.sans("t")
#let ff = math.sans("f")
#let br(a, b) = $chevron.l #a mid(|) #b chevron.r$
#let proj(a, i) = $floor(#a)_#i$
#let ll = $lambda lambda$
#let red = sym.arrow.r.long
#let reds = $attach(red, tr: star)$
#let sub(x, v) = $[#x <- #v]$
#let hole = sym.diamond.stroked.small
#let kif = math.sans("if")
#let kthen = math.sans("then")
#let kelse = math.sans("else")
#let bool = math.sans("bool")
#let lt = math.class("relation", sym.triangle.stroked.l)
#let level = math.italic("level")

#exam([一个用于信息流控制的类型系统],
  kind: [MPRI 2-4 期中考试],
  date: [2019/11/29],
  duration: [3 小时],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文作答。])

在这个问题中，我们研究处理不同安全级别数据的程序中的_信息流_（information flow）。例如，一个程序可以同时处理_秘密数据_（例如机密的明文或密钥）和_公开数据_（例如加密后的文本或公钥）。我们希望保证任何秘密输入都不能影响公开输出，因为那意味着机密信息的_泄露_。公开输出不依赖于秘密输入，这一性质称为_无干扰性_（noninterference）。我们的目标是研究一个能够区分公开数据和秘密数据的类型系统，并证明这个类型系统保证无干扰性。

我们考虑用配备布尔常量 $c$ 的按值调用 $lambda$ 演算表达的程序。我们称这个演算为“$lambda$”。其语法如下：
$
  c & ::= tt | ff && quad italic("（常量）") \
  v, w & ::= c | lambda x. a && quad italic("（值）") \
  a, b & ::= x | c | lambda x. a | a space a && quad italic("（表达式，亦称项）")
$

证明无干扰性成立，需要对_两个_起初相关的程序进行推理：它们的秘密输入不同，其余部分相同；还要证明它们在整个执行过程中保持相关。为了使这种推理更容易，我们发明一个演算，它能把一_对_相关的程序表示为_单个_项。我们称这个演算为“$ll$”。其语法如下：
$
  c & ::= tt | ff && quad italic("（常量）") \
  v, w & ::= c | lambda x. a | br(v, v) && quad italic("（值）") \
  a, b & ::= x | c | lambda x. a | a space a | br(a, a) && quad italic("（表达式，亦称项）")
$
相对于 $lambda$ 唯一的变化是增加了值形式 $br(v, v)$ 和表达式形式 $br(a, a)$。我们把这些构造称为“括号”。

我们不允许嵌套 $br(dot, dot)$ 构造，因为那没有意义。所以，在构造 $br(v_1, v_2)$ 中，值 $v_1$ 和 $v_2$ 必须是 $lambda$ 值；在构造 $br(a_1, a_2)$ 中，项 $a_1$ 和 $a_2$ 必须是 $lambda$ 项。这是一条全局的语法限制。

$ll$ 项 $br(a_1, a_2)$ 旨在表示 $lambda$ 项 $a_1$ 和 $a_2$ 构成的一对。这些括号可以出现在 $ll$ 项中任意深的位置。例如，设 $a_1$、$a_2$ 和 $a$ 是 $lambda$ 项，则 $ll$ 项 $br(a_1, a_2) space a$ 和 $br(a_1 space a, a_2 space a)$ 都表示 $lambda$ 项对 $a_1 space a$ 和 $a_2 space a$。前一种表示明确记录了应用节点及其实参 $a$ 是共享的这一事实，而后一种表示没有。

演算 $lambda$ 与 $ll$ 之间的对应通过两个_投影函数_ $proj(dot, i)$ 明确给出，其中 $i$ 取遍 ${1, 2}$。这两个函数把 $ll$ 项映射为 $lambda$ 项。它们满足等式 $proj(br(a_1, a_2), i) = a_i$，在其他地方是同态。我们注意到 $lambda$ 项是 $ll$ 项的一个子集，并且 $lambda$ 项 $a$ 的投影 $proj(a, i)$ 就是它自身。

#question[
  对每个 $i in {1, 2}$，计算 $proj(lambda x. ((lambda y. br(x, y)) space br(tt, ff)), i)$。
]

我们先来提示一下，$ll$ 如何在整个执行过程中跟踪两个 $lambda$ 项之间的差异。考虑常函数 $lambda x. tt$。显然，它的结果不泄露关于其实参的任何信息：把它应用于两个不同的实参，得到相同的结果。因此，这个函数除了其他类型之外，还具有类型“从秘密布尔值到公开布尔值”。要看出程序 $(lambda x. tt) space v_1$ 和 $(lambda x. tt) space v_2$ 产生相同的值，一种方法是把它们编码为单个 $ll$ 项，即 $(lambda x. tt) space br(v_1, v_2)$。这个项的两个投影就是我们关心的两个程序。注意，“秘密”输入 $v_1$ 和 $v_2$ 出现在括号之下，而两个程序共有的结构，即 $lambda x. tt$ 的应用，是共享的：它出现在括号之外。按照我们稍后引入的 $ll$ 的操作语义，项 $(lambda x. tt) space br(v_1, v_2)$ 归约到值 $tt$。这个项不含任何括号，这意味着它的两个投影一致：换言之，我们起初的两个程序计算出相同的结果。

$ll$ 中的归约序列可能比上面描述的简单归约序列更复杂。事实上，当括号阻碍归约时，有些归约规则必须“提升”括号。例如，应用 $br(lambda x. x, lambda x. tt) space ff$ 不能用标准的 $beta$ 归约规则 #rule-name("Beta") 归约，所以必须由另一条归约规则来处理。我们引入一条新规则 #rule-name("Lift-Beta")，它把这个应用归约为 $br((lambda x. x) space ff, (lambda x. tt) space ff)$。这一步不影响两个投影中的任何一个：它没有计算内容。通过移动括号，它跟踪了信息流。新括号的每一边现在都是一个 $beta$ 可约式，使得归约可以在括号之下继续进行。最终我们得到 $br(lambda x. x, lambda x. tt) space ff reds br(ff, tt)$。

把（闭）值 $v$ 代换到表达式 $e$ 中的变量 $x$，按通常的方式定义，只是在括号处必须使用适当的投影：$br(a_1, a_2)sub(x, v)$ 是 $br(a_1 sub(x, proj(v, 1)), a_2 sub(x, proj(v, 2)))$。

$ll$ 的操作语义由以下归约规则定义，其中 $hole$ 表示求值上下文中的洞：
$
  (lambda x. a) space v & red a sub(x, v) && quad quad #rule-name("Beta") \
  br(v_1, v_2) space v & red br(v_1 space proj(v, 1), v_2 space proj(v, 2)) && quad quad #rule-name("Lift-Beta")
$
#rules(
  rule(name: "Context", $a red a'$, $E[a] red E[a']$),
  [$E ::= hole space a | v space hole | br(hole, a) | br(a, hole)$],
)

#question[
  $lambda$ 中的归约是确定性的吗？$ll$ 中的归约是确定性的吗？
]

#question[
  令 $a$ 表示 $(lambda x. lambda y. x) space br(tt, ff) space tt$，令 $b$ 表示 $(lambda x. lambda y. x) space tt space br(tt, ff)$。给出项 $a$ 和 $b$ 的归约序列。
]

#question[
  我们的演算 $lambda$ 和 $ll$ 包含布尔常量 $tt$ 和 $ff$。这有什么奇怪之处吗？可以怎样补救？只需简短的回答。
]

#question[
  仅在这一题中，我们用条件构造 $kif a kthen a kelse a$ 扩展表达式的语法。为了使这个构造在演算 $lambda$ 和 $ll$ 中具有预期的语义，我们需要哪些新的归约规则和求值上下文？给出由项 $(lambda x. kif x kthen x kelse x) space br(tt, ff)$ 产生的一个归约序列。
]

#question(name: "模拟")[
  设 $a$ 是一个闭的 $ll$ 项。$a$ 可能表现出三种行为之一：(1) $a$ 可以走一步归约；(2) $a$ 是一个值；(3) $a$ 卡住了。在每种情况下，关于 $lambda$ 项 $proj(a, 1)$ 和 $proj(a, 2)$ 的行为能得出什么结论？（不要求证明。）
]

#question[
  证明 $ll$ 中的无穷归约序列不可能只由“提升”步骤（即在求值上下文中应用规则 #rule-name("Lift-Beta")）组成。
]

#question(name: "逆向模拟")[
  设 $a$ 是一个闭的 $ll$ 项。设对每个 $i in {1, 2}$，有 $proj(a, i) reds v_i$。证明必定存在一个值 $v$，使得 $a reds v$。关于 $v$ 的投影能得出什么结论？
]

类型的语法如下：
$
  ell & ::= L | H && quad italic("（安全级别）") \
  tau & ::= rho^ell && quad italic("（类型）") \
  rho & ::= bool | tau -> tau && quad italic("（原始类型）")
$
_安全级别_ $ell$ 是 $L$ 或 $H$ 之一。这两个级别分别表示“低”和“高”：低安全级别的数据是公开数据，高安全级别的数据是秘密数据。类型 $tau$ 由一个原始类型 $rho$ 和一个安全级别 $ell$ 组成。原始类型要么是 #sf[bool]，要么是函数类型 $tau_1 -> tau_2$。

安全级别、类型和原始类型都配备了子类型关系，定义如下：
#rules(
  $ell <= ell$,
  $L <= H$,
  rule($rho_1 <= rho_2$, $ell_1 <= ell_2$, $rho_1^(ell_1) <= rho_2^(ell_2)$),
  $bool <= bool$,
  rule($tau_2 <= tau_1$, $tau'_1 <= tau'_2$, $tau_1 -> tau'_1 <= tau_2 -> tau'_2$),
)
我们承认子类型关系是自反和传递的；这很容易证明。

我们用 $level(tau)$ 表示出现在类型 $tau$ 根部的安全级别。（这个函数由 $level(rho^ell) = ell$ 定义。）我们把 $ell lt tau$ 写作 $ell <= level(tau)$ 的简写。

定型判断 $Gamma tack a : tau$ 归纳定义如下：
#rules(
  rule(name: "Var", $Gamma(x) = tau$, $Gamma tack x : tau$),
  rule(name: "Bool", $c in tt, ff$, $Gamma tack c : bool^ell$),
  rule(name: "Abs", $Gamma, x : tau_1 tack a : tau_2$, $Gamma tack lambda x. a : (tau_1 -> tau_2)^ell$),
  rule(name: "App", $Gamma tack a_1 : (tau_2 -> tau_1)^ell$, $Gamma tack a_2 : tau_2$, $ell lt tau_1$, $Gamma tack a_1 space a_2 : tau_1$),
)
#rules(
  rule(name: "Bracket", $Gamma tack a_1 : tau$, $Gamma tack a_2 : tau$, $H lt tau$, $Gamma tack br(a_1, a_2) : tau$),
  rule(name: "Sub", $Gamma tack a : tau$, $tau <= tau'$, $Gamma tack a : tau'$),
)
用一句话来说，#rule-name("App") 中的前提 $ell lt tau_1$ 意味着高安全级别的函数必须产生高安全级别的结果。#rule-name("Bracket") 中的前提 $H lt tau$ 意味着每个括号都必须具有高安全级别的类型。

#question[
  问题 3 中的项 $a$ 和 $b$ 可能具有哪些类型？这能否帮助你非形式化地预测它们的求值结果？（给出非形式化的论证；不要求证明。）
]

#question[
  假定 $Gamma tack a : tau$ 成立，关于 $proj(a, i)$ 的类型能得出什么结论？（不要求证明。）
]

#question[
  证明：如果一个 $lambda$ 项在简单类型 $lambda$ 演算（_STLC_）中是良类型的，那么它在 $ll$ 中也是良类型的。（我们期望一个清晰的高层次论证，而不是对每种情形都明确处理的详细归纳证明。）
]

#question(name: "括号反演")[
  证明 $Gamma tack br(a_1, a_2) : tau$ 蕴涵 $Gamma tack a_1 : tau$、$Gamma tack a_2 : tau$ 以及 $H lt tau$。
]

#question(name: "值代换")[
  证明 $emptyset tack v : tau$ 和 $x : tau tack a : tau'$ 蕴涵 $emptyset tack a sub(x, v) : tau'$。给出证明的总体结构，并只详细处理定型规则 #rule-name("Bracket") 的情形。
]

#question(name: "主体归约")[
  给出 $ll$ 中闭项的“主体归约”性质的陈述，并证明这个陈述。给出证明的总体结构，并只详细处理归约规则 #rule-name("Lift-Beta") 的情形。
]

#question(name: "主引理")[
  证明：若 $emptyset tack a : bool^L$ 且 $a reds v$，则 $proj(v, 1) = proj(v, 2)$。
]

#question(name: "无干扰性")[
  设 $a$ 是一个 $lambda$ 项，使得 $x : tau tack a : bool^L$ 且 $H lt tau$ 成立。证明：若对每个 $i in {1, 2}$，有 $emptyset tack v_i : tau$ 且 $a sub(x, v_i) reds w_i$，则 $w_1 = w_2$。用几句话非形式化地解释，为什么这个结果就是信息流类型系统必须满足的“无干扰性”性质。
]

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  这个项的左右投影如下：
  $
    proj(lambda x. ((lambda y. br(x, y)) space br(tt, ff)), 1) & = lambda x. ((lambda y. x) space tt) \
    proj(lambda x. ((lambda y. br(x, y)) space br(tt, ff)), 2) & = lambda x. ((lambda y. y) space ff)
  $
  注意，题目并没有问这些项的_归约_。描述它们的归约是不必要的。把投影和归约混在一起（有些同学这样做了）尤其不幸，因为这意味着我们的问题（它只关于投影）没有得到回答。
]

#sol(2)[
  $lambda$ 中的归约是确定性的：它是标准的按值调用 $lambda$ 演算，在应用处从左到右求值。$ll$ 中的归约不是确定性的：事实上，括号 $br(a_1, a_2)$ 的两边可以独立地归约。
]

#sol(3)[
  $ a red (lambda y. br(tt, ff)) space tt red br(tt, ff) #h(4em) b red (lambda y. tt) space br(tt, ff) red tt $
]

#sol(4)[
  没有布尔值的析构子。因此，这些值可以被传来传去，但永远不会被检查。结果，无法区分 $tt$ 和 $ff$。为了补救这个问题，可以用条件构造 $kif a kthen a kelse a$ 扩展这两个演算。
]

#sol(5)[
  需要以下求值上下文和归约规则：
  $
    E & ::= dots | kif hole kthen e kelse e \
    kif tt kthen a kelse a' & red a && #h(4em) #rule-name("If-True") \
    kif ff kthen a kelse a' & red a' && #h(4em) #rule-name("If-False") \
    kif br(v_1, v_2) kthen a kelse a' & red chevron.l kif v_1 kthen proj(a, 1) kelse proj(a', 1) && #h(4em) #rule-name("Lift-If") \
    & #h(2.2em) mid(|) kif v_2 kthen proj(a, 2) kelse proj(a', 2) chevron.r
  $
  一个可能的归约序列如下：
  $
    (lambda x. kif x kthen x kelse x) space br(tt, ff) & red kif br(tt, ff) kthen br(tt, ff) kelse br(tt, ff) \
    & red br(kif tt kthen tt kelse tt, kif ff kthen ff kelse ff) \
    & red br(tt, kif ff kthen ff kelse ff) \
    & red br(tt, ff)
  $
  由于允许在括号的两个分量中求值，$ll$ 的操作语义是非确定性的。因此还存在另一个归约序列，它先在括号的右边归约，再在左边归约。最终结果是相同的。可以证明这个操作语义是合流的。
]

#sol(6)[
  可以得出以下结论：
  + 若 $a red a'$，则对每个 $i in {1, 2}$，要么 $proj(a, i) red proj(a', i)$，要么 $proj(a, i) = proj(a', i)$。
  + 若 $a$ 是值，则对每个 $i in {1, 2}$，$proj(a, i)$ 是值。
  + 若 $a$ 卡住了，则对某个 $i in {1, 2}$，$proj(a, i)$ 卡住了。

  关于第 1 条，许多同学给出的结论是“$proj(a, 1)$ 或 $proj(a, 2)$ 可以走一步归约”。这是错的。如果 $a$ 可以经由 #rule-name("Lift-Beta") 走一步归约，那么 $proj(a, 1)$ 和 $proj(a, 2)$ 必定是应用，但没有什么表明这两个项中至少有一个可以走一步归约（事实上可以构造出两者都不能归约的例子）。

  关于第 3 条，许多同学给出的结论是“对每个 $i in {1, 2}$，$proj(a, i)$ 卡住了”。这是错的。例如，若 $v_1$ 是一个 $lambda$ 值，$a_2$ 是一个卡住的 $lambda$ 项，那么 $ll$ 项 $(lambda x. a) space br(v_1, a_2)$ 卡住了，但它的第一个投影 $(lambda x. proj(a, 1)) space v_1$ 并没有卡住。
]

#sol(7)[
  括号不能嵌套。因此，每个语法树节点要么位于所有括号之外，要么位于（单个）括号之内。提升归约规则 #rule-name("Lift-Beta") 把一个子项从括号外移到括号内（在那里它被复制）。因此，每一步提升都会减少位于括号之外的语法树节点的数目。所以，无穷归约序列不可能只由提升步骤组成。
]

#sol(8)[
  考虑从 $a$ 出发的一个极大归约序列。我们先论证这个序列不可能是无穷的。事实上，如果它是无穷的，那么由于 $ll$ 中的无穷归约序列不可能只由提升步骤组成（问题 7），它将包含一个由 $beta$ 归约步骤（在括号之外或之内）组成的无穷子序列。由于每个这样的步骤都会在_至少一个_投影中引起一步 $beta$ 归约，这将意味着 $proj(a, 1)$ 和 $proj(a, 2)$ 中至少有一个存在无穷归约序列。这与这些项归约到值的假设矛盾。

  因此，这个极大归约序列必定是有穷的：它必定具有 $a reds a'$ 的形式，其中 $a'$ 不可归约。剩下要证明 $a'$ 不可能卡住；这将保证 $a'$ 必定是一个值。

  如果 $a'$ 卡住了，那么由问题 6 的第 3 条，它的某个投影会卡住，不妨设为 $proj(a', i)$。然而，由问题 6 的第 1 条，$a reds a'$ 蕴涵 $proj(a, i) reds proj(a', i)$。于是 $proj(a, i)$ 会归约到一个卡住的项。这与这个项归约到值的假设矛盾。

  这样我们就得到了 $a reds v$。由问题 6 的第 1 条，这蕴涵 $proj(a, i) reds proj(v, i)$。由问题 6 的第 2 条，$proj(v, i)$ 是一个值。然而，我们也有 $proj(a, i) reds v_i$。由于 $lambda$ 项不可能归约到两个不同的值（问题 2），我们有 $proj(v, i) = v_i$。

  令我们惊讶的是，几乎没有同学给出这个问题的正确解答。特别地，我们看到很多尝试直接对表达式 $a$ 做结构归纳来建立主要结果（即“$a$ 归约到某个值”）。然而，这些证明尝试不必要地复杂，而且（致命地）把归纳假设应用到了一个_不是_ $a$ 的子表达式的表达式上。
]

#sol(9)[
  以下判断成立：
  - $emptyset tack a : bool^H$
  - $emptyset tack b : bool^ell$　（对任意安全级别 $ell$）
  特别地，我们有 $emptyset tack b : bool^L$。假定主体归约成立，如果 $b$ 终止，那么它的结果必定是一个类型为 $bool^L$ 的值 $v$。这个值不可能是“括号”，因为 $H lt bool^L$ 不成立。（定型规则 #rule-name("Bracket") 要求每个“括号”表达式都具有高安全级别的类型。）因此，这个值必定是一个布尔常量，即 $tt$ 或 $ff$。仅凭类型检查无法预测它是两者中的哪一个。

  由于 $a$ 具有高安全级别的类型，类型系统不能帮助我们预测它的求值结果：它可能是一个布尔常量，也可能是一个由布尔常量组成的括号。（一个项不允许低安全级别的类型，_并不_意味着这个项必定求值为括号！）
]

#sol(10)[
  对每个 $i in {1, 2}$，判断 $Gamma tack proj(a, i) : tau$ 成立。
]

#sol(11)[
  _STLC_ 的类型与 $ll$ 的类型密切相关：唯一的区别是，在 $ll$ 类型中每个节点都带有一个安全级别。可以定义一个擦除函数，它擦除所有的安全级别，把 $ll$ 类型映射为 $lambda$ 类型。这里更有意思的是反方向的函数：它通过给每个节点装饰一个安全级别，把 $lambda$ 类型映射为 $ll$ 类型。就我们的目的而言，固定一个安全级别 $ell$、用这个级别装饰每个节点就足够了。于是，若 $T$ 表示一个简单类型（$T ::= bool | T -> T$），令 $italic("decorate")_ell (T)$ 为用级别 $ell$ 装饰 $T$ 的每个节点所得的 $ll$ 类型。现在，我们想证明：若判断 $Gamma tack a : T$ 在 _STLC_ 中成立，则 $italic("decorate")_ell (Gamma) tack a : italic("decorate")_ell (T)$ 在 $lambda$ 中成立。这很容易用归纳法证明。（我们省略细节。）我们注意到，规则 #rule-name("App") 中的前提 $ell lt tau_1$ 平凡地满足，因为我们处处使用同一个安全级别 $ell$。定型规则 #rule-name("Bracket") 的存在从未被利用，因为项 $a$ 是一个 $lambda$ 项，因而不含任何括号。定型规则 #rule-name("Sub") 的存在也从未被利用。
]

#sol(12)[
  对定型推导进行归纳。只有两条定型规则能得出 $Gamma tack br(a_1, a_2) : tau$，因此只有两种证明情形：

  _情形_ #rule-name("Bracket")。结果是直接的。

  _情形_ #rule-name("Sub")。规则的前提是 $Gamma tack br(a_1, a_2) : tau'$ 和 $tau' <= tau$。由归纳假设，我们有 $Gamma tack a_1 : tau'$、$Gamma tack a_2 : tau'$ 以及 $H <= tau'$。应用 #rule-name("Sub")，我们得到 $Gamma tack a_1 : tau$ 和 $Gamma tack a_2 : tau$。由子类型的传递性，我们得到 $H lt tau$。
]

#sol(13)[
  首先必须把命题加强如下：定型判断 $emptyset tack v : tau$ 和 $x : tau, Gamma tack a : tau'$ 蕴涵 $Gamma tack a sub(x, v) : tau'$。（没有这一推广，规则 #rule-name("Lam") 的情形就无法通过。）然后，对定型判断 $x : tau, Gamma tack a : tau'$ 的推导进行归纳来证明加强后的命题。因此，每条定型规则对应一种情形。我们只描述以下情形：

  _情形_ #rule-name("Bracket")。此时 $a$ 是 $br(a_1, a_2)$，规则的前提是 $x : tau, Gamma tack a_1 : tau'$、$x : tau, Gamma tack a_2 : tau'$ 以及 $H lt tau'$。对假设 $emptyset tack v : tau$ 应用问题 10，对每个 $i in {1, 2}$ 我们有 $emptyset tack proj(v, i) : tau$。由归纳假设（应用两次），对每个 $i in {1, 2}$ 我们得到 $Gamma tack a_i sub(x, proj(v, i)) : tau'$。应用规则 #rule-name("Bracket") 即得结论；事实上，回想一下，由 $ll$ 中代换的定义，$br(a_1, a_2) sub(x, v)$ 等于 $br(a_1 sub(x, proj(v, 1)), a_2 sub(x, proj(v, 2)))$。
]

#sol(14)[
  命题是：$emptyset tack a : tau$ #h(0.3em) $bold((1))$ 和 $a red a'$ 蕴涵 $emptyset tack a' : tau$ #h(0.3em) $bold((2))$。我们先在定型判断 (1) 的推导不以规则 #rule-name("Sub") 的实例结尾这一受限情形下证明这个命题。我们按推出 $a red a'$ 所用的归约规则分情形推理。我们只给出以下情形：

  _情形_ #rule-name("Lift-Beta")。$a$ 是 $br(v_1, v_2) space v$，$a'$ 是 $br(v_1 space v, v_2 space v)$。#footnote[译注　原文如此；按 #rule-name("Lift-Beta") 的定义，$a'$ 应为 $br(v_1 space proj(v, 1), v_2 space proj(v, 2))$。] (1) 的推导必定以 #rule-name("App") 的一个实例结尾，#footnote[译注　原文作 #rule-name("Bracket")，据上下文应为 #rule-name("App")。]其前提是 $emptyset tack br(v_1, v_2) : (tau_2 -> tau)^ell$、$emptyset tack v : tau_2$ #h(0.3em) $bold((3))$ 以及 $ell lt tau$ #h(0.3em) $bold((4))$。由括号反演（问题 12），对每个 $i in {1, 2}$ 我们有 $emptyset tack v_i : (tau_2 -> tau)^ell$ #h(0.3em) $bold((5))$，以及 $H lt (tau_2 -> tau)^ell$，后者等价于 $H <= ell$ #h(0.3em) $bold((6))$。由 #rule-name("App")，对每个 $i in {1, 2}$ 我们有 $emptyset tack v_i space v : tau$ #h(0.3em) $bold((7))$。由子类型的传递性，(6) 和 (4) 蕴涵 $H lt tau$。因此，我们可以对前提 (7) 应用 #rule-name("Bracket")，从而得到所需的结论 (2)。

  现在回到一般情形，即定型判断 (1) 的推导以一串 #rule-name("Sub") 实例结尾。我们对 #rule-name("Sub") 实例的个数进行归纳。基本情形已在上面处理。在归纳情形中，推导以一个 #rule-name("Sub") 实例结尾，所以我们有 $emptyset tack a : tau'$ #h(0.3em) $bold((8))$ 和 $tau' <= tau$。对 (8) 应用归纳假设，我们得到 $emptyset tack a' : tau'$。应用 #rule-name("Sub")，我们得出 $emptyset tack a' : tau$。
]

#sol(15)[
  由主体归约（问题 14），我们有 $emptyset tack v : bool^L$ #h(0.3em) $bold((9))$。我们对 $v$ 分情形推理：

  _情形 $v$ 是 $br(v_1, v_2)$。_由括号反演（问题 12），我们得到 $H lt bool^L$，它等价于 $H <= L$，矛盾。换言之，这种情形不可能。

  _情形 $v$ 是 $tt$ 或 $ff$。_此时结果是直接的。

  _情形 $v$ 是 $lambda x. a'$。_这种情形不可能。事实上，此时判断 (9) 的推导会以 #rule-name("Lam") 的一个实例结尾，后面跟着一串 #rule-name("Sub") 实例。由子类型的传递性，这将蕴涵一个形如 $(tau_1 -> tau_2)^ell <= bool^L$ 的子类型判断，而它是推不出来的。
]

#sol(16)[
  我们先给出所要求的非形式化解释。按照假设 $x : tau tack a : bool^L$ 和 $H lt tau$，项 $a$ 具有低安全级别的类型，而变量 $x$ 起着一个具有高安全级别类型的具名洞的作用。值 $v_1$ 和 $v_2$ 表示两个可以（通过代换）填入这个洞的（良类型的）“秘密”输入。等式 $w_1 = w_2$ 保证了计算的最终结果与填入洞中的是哪个值无关；换言之，低安全级别的输出不能依赖于高安全级别的输入。

  我们注意到，终止性_是_允许依赖于高安全级别输入的。事实上，在上面的命题中，等式 $w_1 = w_2$ 只在 $a sub(x, v_1)$ 和 $a sub(x, v_2)$ _都_终止时才保证成立，但没有什么保证它们都会终止；可能一个终止而另一个发散，从而向愿意等待足够长时间的观察者泄露一些信息。这称为“弱”无干扰性命题。

  现在来证明。令 $a'$ 表示 $(lambda x. a) space br(v_1, v_2)$。由 #rule-name("Lam")，我们有 $emptyset tack lambda x. a : (tau -> bool^L)^L$。由 #rule-name("Bracket")，我们有 $emptyset tack br(v_1, v_2) : tau$。由 #rule-name("App")，我们有 $emptyset tack a' : bool^L$。此外，
  $ proj(a', i) quad = quad (lambda x. a) space v_i quad red quad a sub(x, v_i) quad reds quad w_i $
  由逆向模拟（问题 8），必定存在一个值 $w$，使得 $a' reds w$ 成立，且 $w$ 的投影是 $w_1$ 和 $w_2$。因此，由前一引理（问题 15），我们有 $w_1 = w_2$。
]
