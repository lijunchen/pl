#import "../exam.typ": *

#let objlam = math.sans("OBJLAM")
#let obj = math.sans("OBJ")
#let kk(k) = $hat(#k)$
#let ms = sym.zeta
#let call = math.class("normal", "#")
#let klet = math.sans("let")
#let kin = math.sans("in")
#let self = math.italic("self")
#let mget = math.sans("get")
#let mset = math.sans("set")
#let minc = math.sans("inc")
#let marg = math.sans("arg")
#let mres = math.sans("res")
#let upd = sym.arrow.l
#let red = sym.arrow.r.long
#let redp = $attach(red, tr: +)$
#let reds = $attach(red, tr: star)$

#exam([一个简单的对象编码],
  kind: [MPRI 2-4 课程期中考试],
  date: [2018/11/30],
  duration: [3 小时],
  intro: [各节并非按难度递增排列。第 2–3 部分与第 5–7 部分基本上相互独立。

  答案的评判依据是其正确性，以及清晰、简洁和精确的程度。题目没有要求时，不必给出理由。#footnote[译注　原卷为英法双语对照，此处据英文译出；只有法文的勘误据法文译出。]])

#block(width: 100%, inset: 0.8em, stroke: 0.5pt + luma(120))[
  #align(center, strong[勘误])

  题目开头至少有一处错误。为了简化求值上下文 $E$ 的文法，我们限制了演算的文法，并要求许多构造的子表达式都是值：函数应用 $v space v$、方法调用 $v call ell$、加法 $v + v$ 等等。这个受限的语言在把变量代换为值时确实是封闭的。然而，我们错误地把变量 $x$ 放进了表达式的类别，而它们本应出现在值的类别中。（这个错误在下面的题目中已经修正。）这可能使一些同学无法正确回答第一个问题，因为那里需要变量出现在值的位置上。因此我们没有计入这个问题。

  此外，$e_1 space e_2$ 在 $e_1$ 或 $e_2$ 不是值时是语法糖，在二者都是值时却是原始构造；需要精确写出归约序列时，这一点可能造成困扰。我们在评分时从宽处理。
]

我们研究一个名为 $objlam$ 的演算，可以把它看作扩展了若干原始概念（整数、记录和对象）的 $lambda$ 演算。这个演算的语法如下：
#bnf(
  ([值], $v$, $x$, [变量]),
  ([], [], $lambda x. e$, [函数]),
  ([], [], $kk(k)$, [整数字面量]),
  ([], [], ${ell_i = v_i}^(i in I)$, [记录字面量]),
  ([], [], $chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)$, [对象字面量]),
  ([表达式], $e, b$, $v$, [值]),
  ([], [], $v space v$, [函数应用]),
  ([], [], $klet x = e kin e$, [局部变量定义／顺序执行]),
  ([], [], $v + v$, [整数加法]),
  ([], [], $v.ell$, [字段访问]),
  ([], [], $v{ell upd v}$, [字段更新]),
  ([], [], $v call ell$, [方法调用]),
  ([], [], $v chevron.l ell upd ms x. b chevron.r$, [方法覆盖]),
  ([求值上下文], $E$, $klet x = [thin] kin e$, []),
)
记录 ${ell_i = v_i}^(i in I)$ 由一组字段组成，每个字段带有一个标签 $ell_i$ 并包含一个值 $v_i$。构造 $v.ell$ 用于访问字段。构造 $v{ell upd v'}$ 用于更新字段。记录是不可变的：这个构造产生一个有别于原记录的新记录。

类似地，对象 $chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)$ 由一组方法 $ms x_i. b_i$ 组成。在方法体 $b_i$ 中，变量 $x_i$ 指对象本身：人们有时说这个变量表示 _self_ 或 _this_。构造 $v call ell$ 是方法调用。构造 $v chevron.l ell upd ms x. b chevron.r$ 是方法覆盖：它产生一个新对象，不同于原对象。

演算 $objlam$ 的小步操作语义如下：
#rules(
  rule(name: "Function Call", $(lambda x. e) space v --> e[v slash x]$),
  rule(name: "Sequencing", $klet x = v kin e --> e[v slash x]$),
  rule(name: "Addition", $kk(k_1) + kk(k_2) --> hat(k_1 + k_2)$),
  rule(name: "Record Access", $v = {ell_i = v_i}^(i in I)$, $v.ell_j --> v_j$),
)
#rules(
  rule(name: "Record Update", $v = {ell_i = v_i}^(i in I)$, $v{ell_j upd v'} --> {ell_j = v'; ell_i = v_i^(i in I without {j})}$),
  rule(name: "Method Call", $v = chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)$, $v call ell_j --> b_j [v slash x_j]$),
)
#rules(
  rule(name: "Method Override", $v = chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)$, $v chevron.l ell_j upd ms x_j. b'_j chevron.r --> chevron.l ell_j = ms x_j. b'_j; ell_i = ms x_i. b_i^(i in I without {j}) chevron.r$),
  rule(name: "Context", $e --> e'$, $E[e] --> E[e']$),
)
规则 #rule-name("Record Access")、#rule-name("Record Update")、#rule-name("Method Call") 和 #rule-name("Method Override") 隐含地要求 $ell_j in {ell_i}^(i in I)$，即标签为 $ell_j$ 的字段或方法必须已经存在。特别地，更新或覆盖操作不能创建新的字段或方法。

演算 $obj$ 是 $objlam$ 的子集，其语法限于变量、顺序执行、对象、方法调用和方法覆盖。

== 热身

你可能已经注意到，一个表达式对另一个表达式的应用 $e_1 space e_2$ 不是合法的表达式。事实上，合法的函数应用必须具有 $v_1 space v_2$ 的形式。这一决定使我们能够简化求值上下文的语法。

#question[
  尽管有这个限制，人们可能仍希望把 $e_1 space e_2$ 当作一个合法表达式的语法糖来写。为这个记号给出一个合理的定义。类似地，为记号 $e call ell$ 给出一个定义。
]

上面提出的语法糖在下文中会多次用到。

为简洁起见，也为下一题做准备，我们引入一个简写：题目中会用到它，你在回答中也应当使用它。若 $k$ 是整数，我们把如下对象记作 $P[k]$：
$ lr(chevron.l space mat(delim: #none, align: #left, mget = ms self. kk(k); mset = ms self. lambda x. self chevron.l mget upd ms self. x chevron.r; minc = ms self. self call mset space (self call mget + hat(1))) space chevron.r) $
直观地看，这个对象表示一维直线上的一个点。它的坐标由它的 #sf[get] 方法返回，是 $k$。值得注意的是，$P[k]$ 的定义中用到了问题 1 中引入的语法糖。

#question[
  #sf[set] 和 #sf[inc] 方法有什么用，它们返回什么？只需简短、非形式化的回答。
]

#question[
  项 $P[k] call mget$ 产生怎样的极大归约序列？（这个例子中有些地方用到了语法糖 $e_1 space e_2$ 或 $e call ell$，必要时须将其展开。）
]

#question[
  以下项产生怎样的极大归约序列？（这个例子中有些地方用到了语法糖 $e_1 space e_2$ 或 $e call ell$，必要时须将其展开。）
  $ klet italic("point") = P[0] kin italic("point") call minc call mget $
]

== 对象的编码

我们定义一个从 $obj$ 到 $objlam$（的一个子集）的变换，它用记录和函数来编码对象，从而消去对象。变换如下：
$
  sem(x) & = x \
  sem(chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)) & = {ell_i = lambda x_i. sem(b_i)}^(i in I) \
  sem(v call ell) & = klet x = sem(v) kin x.ell space x \
  sem(v chevron.l ell upd ms x. b chevron.r) & = sem(v){ell upd lambda x. sem(b)} \
  sem(klet x = e_1 kin e_2) & = klet x = sem(e_1) kin sem(e_2)
$

#question[
  证明这个变换保持归约：$e --> e'$ 蕴涵 $sem(e) redp sem(e')$。请先说明证明的总体结构，然后只需明确处理 #rule-name("Method Call") 和 #rule-name("Method Override") 两种情形。如果需要辅助引理，请陈述并使用它，不必证明。
]

#question[
  证明这个变换保持语义。请先指出需要证明哪些（个）命题，然后加以证明。只需简短的回答。
]

== 函数的编码

我们定义一个从纯 $lambda$ 演算到 $obj$ 的变换，它用对象来编码函数，从而消去函数。变换如下：
$
  osem(x) & = x \
  osem(lambda x. e) & = chevron.l marg = space ?; mres = ms z. klet x = z call marg kin osem(e) chevron.r \
  osem(v_1 space v_2) & = (osem(v_1) chevron.l marg upd ms \_. osem(v_2) chevron.r) call mres
$
在上面的定义中，#sf[arg] 方法的方法体记作 $?$，没有具体规定。

#question[
  证明这个变换保持归约：$e --> e'$ 蕴涵 $osem(e) redp osem(e')$。只需明确处理你认为有意思的证明情形。如果需要辅助引理，请陈述并使用它，不必证明。
]

== $obj_1$：$obj$ 的一个类型系统

我们考虑 $obj_1$，它是 $obj$ 的一个_隐式类型_的一阶类型系统。对象类型是_仅有的_类型，因而由如下文法定义：
$ tau ::= chevron.l ell_i : tau_i chevron.r^(i in I) $
类型环境 $Gamma$ 把变量绑定到类型。空环境是 $emptyset$；在 $x in.not dom(Gamma)$ 的前提下，$Gamma, x : tau$ 用一个新绑定扩展 $Gamma$。定型判断形如 $Gamma tack e : tau$，由以下规则定义：
#rules(
  rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
  rule(name: "Object", $(Gamma, x_i : tau tack b : tau_i)^(i in I)$, $tau = chevron.l ell : tau_i chevron.r^(i in I)$, $Gamma tack chevron.l ell_i = ms x_i. b_i chevron.r^(i in I) : tau$),
  rule(name: "Call", $Gamma tack v : chevron.l ell : tau_i chevron.r^(i in I)$, $j in I$, $Gamma tack v call ell_j : tau_j$),
)
#rules(
  rule(name: "Override", $Gamma tack v : tau$, $tau = chevron.l ell_i : tau_i chevron.r^(i in I)$, $j in I$, $Gamma, x_j : tau tack b_j : tau_j$, $Gamma tack v chevron.l ell_j upd ms x_j. b_j chevron.r : tau$),
  rule(name: "Let", $Gamma tack e_1 : tau_1$, $Gamma, x : tau_1 tack e_2 : tau_2$, $Gamma tack klet x = e_1 kin e_2 : tau_2$),
)

#question[
  考虑：
  $ v_1 eq.def chevron.l sans("val") = ms x. chevron.l chevron.r; sans("run") = ms x. chevron.l sans("ret") = ms y. x call sans("val") chevron.r chevron.r $
  给出 $v_1$ 的类型 $tau_1$ 及其定型推导。
]

你可以假定基本的反演引理、置换引理和弱化引理成立；你也可以假定表达式的代换引理和组合性引理成立。你不必陈述它们，但*使用时必须明确援引*。

#question[
  陈述并证明 $obj_1$ 的主体归约性质。（可以省略方法覆盖、顺序执行和在上下文中求值的情形。）
]

#question[
  陈述并证明 $obj_1$ 的进展引理。
]

#question[
  不加论证地给出语法糖 $e call ell$ 和 $e chevron.l ell upd ms x. b chevron.r$ 的导出定型规则。
]

== $sem(dot)$ 的类型保持

我们希望证明 $obj_1$ 在第 2 节给出的编码下的像是良类型的。我们考虑 $sans("LAM")_1$，即带原始记录和等价递归类型的隐式类型的简单类型 $lambda$ 演算，它是 $objlam$ 的一个子集。$sans("LAM")_1$ 的类型是：
$ tau ::= alpha | tau -> tau | {ell_i : tau_i}^(i in I) | mu alpha. tau $
其中有一个限制：只有当 $tau$ 是箭头类型或记录类型时，才允许 $mu alpha. tau$。

#question[
  简要说明我们为什么要对递归类型的形成施加这一语法限制。
]

我们只在折叠／展开规则的意义下考虑递归类型的相等：
$ mu alpha. tau = tau[mu alpha. tau slash alpha] $
$sans("LAM")_1$ 的定型规则是为 $obj_1$ 定义的规则 #rule-name("Var") 和 #rule-name("Let")（保持不变），再加上以下五条规则：
#rules(
  rule(name: "Lam", $Gamma, x : tau_1 tack e : tau_2$, $Gamma tack lambda x. e : tau_1 -> tau_2$),
  rule(name: "App", $Gamma tack v_1 : tau_2 -> tau_1$, $Gamma tack v_2 : tau_2$, $Gamma tack v_1 space v_2 : tau_1$),
  rule(name: "Record", $(Gamma tack v_i : tau_i)^(i in I)$, $Gamma tack {ell_i : v_i}^(i in I) : {ell_i : tau_i}^(i in I)$),
)
#rules(
  rule(name: "Access", $Gamma tack v : {ell_i : tau_i}^(i in I)$, $j in I$, $Gamma tack v.ell_j : tau_j$),
  rule(name: "Update", [_（有意省略）_]),
)#footnote[译注　原卷规则 #rule-name("Access") 的前提多了一个左括号，结论写作 $Gamma tack : v.ell_j : tau_j$，这里一并改正。]

#question[
  给出记录更新的定型规则 #rule-name("Update")。
]

现在我们考虑把第 2 节的编码 $sem(dot)$ 限制在 $obj_1$ 的项上，并希望证明编码的像在 $sans("LAM")_1$ 中，_即_ $sem(obj_1) subset.eq sans("LAM")_1$。

#question[
  解释为什么如果去掉 $sans("LAM")_1$ 中的递归类型，编码就没有希望保持良类型性。
]

#question[
  给出类型的一个编码 $sem(dot)$，它可以逐点扩展为定型上下文的编码，使得对 $obj_1$ 中的任意 $e$，$Gamma tack e : tau$ 蕴涵 $sem(Gamma) tack sem(e) : sem(tau)$。
]

#question[
  证明 $sem(obj_1) subset.eq sans("LAM")_1$。（可以省略方法覆盖的情形。）
]

== $osem(dot)$ 的类型保持

#question[
  第 3 节给出的函数编码 $osem(dot)$ 使用了一个问号“$?$”，在无类型的编码中它可以填入任意项。给出方法 #sf[arg] 的一个方法体 $ms x. b_?$，它可以在无类型编码中代替问号，使得编码有机会把 $sans("LAM")_1$ 的良类型项变为 $obj_1$ 的良类型项。
]

#question[
  从 $sans("LAM")_1$ 到 $obj_1$ 的编码并不总是保持良类型性。你能举一个例子并简要解释其中的问题吗？
]

我们可以设计 $obj_1$ 的一个表达力更强的版本 $obj_2$，为它配备等价递归类型：
$ tau ::= alpha | mu alpha. tau | chevron.l ell_i : tau_i chevron.r^(i in I) $#footnote[译注　原文此处写作 $mu. tau$，据下文应为 $mu alpha. tau$。]
其中 $mu alpha$ 只能用在对象类型之前。这就导出了对象类型之间的折叠／展开等式：
$ mu alpha. chevron.l ell_i : tau_i chevron.r^(i in I) = chevron.l ell_i : tau_i [mu alpha. chevron.l ell_i : tau_i chevron.r^(i in I) slash alpha] chevron.r $

#question[
  给出一个在 $obj_1$ 中不是良类型的表达式 $e$，以及一个类型 $tau$，使得 $e : tau$ 在 $obj_2$ 中成立。给出它的定型推导。
]

#question[
  假定 $obj_2$ 被扩展到包含 $objlam$ 的所有构造，$P[k]$ 的类型会是什么？（不要求给出定型推导。）
]

== 子类型（简短但困难）

我们可以用宽度子类型扩展 $obj_1$，_即_加入由规则 #rule-name("Width") 定义的子类型关系 $<=$ 以及子类型规则 #rule-name("Sub")。
#rules(
  rule(name: "Width", $J subset.eq I$, $chevron.l ell_i : tau_i chevron.r^(i in I) <= chevron.l ell_i : tau_i chevron.r^(i in J)$),
  rule(name: "Sub", $Gamma tack e : tau_1$, $tau_1 <= tau_2$, $Gamma tack e : tau_2$),
)

#question[
  如果我们也用记录的宽度子类型扩展 $sans("LAM")_1$，编码 $sem(dot)$ 是否保持良类型性？
]

#question[
  我们是否还能在 $obj_1$ 中加入深度子类型，_即_子类型规则 #rule-name("Depth")？
  #rules(rule(name: "Depth", $(tau_i <= tau'_i)^(i in I)$, $chevron.l ell_i : tau_i chevron.r^(i in I) <= chevron.l ell_i : tau'_i chevron.r^(i in I)$))
]

#question[
  我们能否在 $obj_2$ 中加入以下子类型规则？
  #rules(rule(name: "Mu-Width", $J subset.eq I$, $mu alpha. chevron.l ell_i : tau_i chevron.r^(i in I) <= mu alpha. chevron.l ell_i : tau_i chevron.r^(i in J)$))
]

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  如果希望从左到右求值，语法糖 $e_1 space e_2$ 的标准定义是 $klet x_1 = e_1 kin klet x_2 = e_2 kin x_1 space x_2$，其中 $x_1$ 和 $x_2$ 是新鲜变量。类似地，$e call ell$ 可以是 $klet x = e kin x call ell$ 的语法糖，其中 $x$ 是新鲜变量。
]

#sol(2)[
  严格地说，#sf[set] 方法不带参数，返回一个 $lambda$ 抽象 $lambda x. self chevron.l mget upd ms self. x chevron.r$。不过，在直观的层面上，最好把它看作一个带一个参数 $x$、返回 $self chevron.l mget upd ms self. x chevron.r$ 的方法。这是一个新对象，即一个更新过的一维点，它的坐标（编码在它的 #sf[get] 方法中）是 $x$。

  #sf[inc] 方法用方法调用 $self call mget$ 读取这个点的当前坐标，把坐标加 1，再用另一个方法调用 $self call mset space (dots)$ 产生一个更新过的点。简而言之，它产生一个新的点，与这个点相比，位置向右移动了一个单位。
]

#sol(3)[
  首先注意，对每个整数 $k$，表达式 $P[k]$ 是一个值，因此 $P[k] call mget$ 是一个合法的表达式。（它不是语法糖。）按照归约规则 #rule-name("Method Call")，这个表达式一步归约到 $kk(k)$。
]

#sol(4)[
  当 $e$ 是一个表达式时，我们把 $e call ell$ 看作 $klet x = e kin x call ell$ 的元层次记号。因此，这个记号可以随意展开或折回。（题目在这一点上说得不太清楚。）于是我们注意到，当 $e$ 归约到 $e'$ 时，$e call ell$ 在一步或两步内归约到 $e' call ell$。事实上，$e call ell$ 就是 $klet x = e kin x call ell$，它归约到 $klet x = e' kin x call ell$；若 $e'$ 不是值，后者就是 $e' call ell$，若 $e'$ 是值，后者再归约一步得到 $e' call ell$。因此，粗略地说，可以把 $[thin] call ell$ 看作一个求值上下文。

  应用的语法糖稍微复杂一些，因为它涉及两个子表达式，所以下面我们把它明确地展开。

  我们有如下归约序列：
  $
    & klet italic("point") = P[0] kin italic("point") call minc call mget \
    --> & P[0] call minc call mget \
    --> & (P[0] call mset space (P[0] call mget + hat(1))) call mget \
    equiv & (klet x_1 = P[0] call mset kin klet x_2 = P[0] call mget + hat(1) kin x_1 space x_2) call mget \
    --> & (klet x_1 = (lambda x. P[0] chevron.l mget upd ms self. x chevron.r) kin klet x_2 = P[0] call mget + hat(1) kin x_1 space x_2) call mget \
    --> & (klet x_2 = P[0] call mget + hat(1) kin (lambda x. P[0] chevron.l mget upd ms self. x chevron.r) space x_2) call mget \
    --> & (klet x_2 = hat(0) + hat(1) kin (lambda x. P[0] chevron.l mget upd ms self. x chevron.r) space x_2) call mget \
    --> & (klet x_2 = hat(1) kin (lambda x. P[0] chevron.l mget upd ms self. x chevron.r) space x_2) call mget \
    --> & ((lambda x. P[0] chevron.l mget upd ms self. x chevron.r) space hat(1)) call mget \
    --> & (P[0] chevron.l mget upd ms self. hat(1) chevron.r) call mget \
    equiv & P[1] call mget \
    --> & hat(1)
  $
]

#sol(5)[
  首先需要指出，值 $v$ 的翻译 $sem(v)$ 是一个值。然后，对 $e --> e'$ 的推导进行归纳来证明这个命题。每条归约规则对应一个证明情形。只有 #rule-name("Method Call") 和 #rule-name("Method Override") 两种情形不平凡。

  在 #rule-name("Method Call") 的情形，归约步骤是
  $ v call ell_j --> b_j [v slash x_j] $
  其中 $v = chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)$。我们有：
  $
    & sem(v call ell_j) \
    equiv & klet x = sem(v) kin x.ell_j space (x) \
    equiv & klet x = {ell_i = lambda x_i. sem(b_i)}^(i in I) kin x.ell_j space (x) \
    --> & {ell_i = lambda x_i. sem(b_i)}^(i in I).ell_j space ({ell_i = lambda x_i. sem(b_i)}^(i in I)) \
    equiv & klet x_1 = {ell_i = lambda x_i. sem(b_i)}^(i in I).ell_j kin klet x_2 = {ell_i = lambda x_i. sem(b_i)}^(i in I) kin x_1 space x_2 \
    --> & klet x_1 = lambda x_j. sem(b_j) kin klet x_2 = {ell_i = lambda x_i. sem(b_i)}^(i in I) kin x_1 space x_2 \
    attach(-->, tr: 2) & (lambda x_j. sem(b_j)) space {ell_i = lambda x_i. sem(b_i)}^(i in I) \
    --> & sem(b_j) [{ell_i = lambda x_i. sem(b_i)}^(i in I) slash x_j] \
    equiv & sem(b_j) [sem(v) slash x_j] \
    equiv & sem(b_j [v slash x_j])
  $
  这一串等式中的最后一个是代换引理的应用，该引理断言变换与代换可交换：$sem(e)[sem(v) slash x]$ 就是 $sem(e[v slash x])$。这个引理自然成立，因为变量 $x$ 在变换下的像就是 $x$ 本身。

  在 #rule-name("Method Override") 的情形，归约步骤是
  $ v chevron.l ell_j upd ms x_j. b'_j chevron.r --> chevron.l ell_j = ms x_j. b'_j; ell_i = ms x_i. b_i^(i in I without {j}) chevron.r $
  其中 $v = chevron.l ell_i = ms x_i. b_i chevron.r^(i in I)$。我们有：
  $
    & sem(v chevron.l ell_j upd ms x_j. b'_j chevron.r) \
    equiv & sem(v){ell_j upd lambda x_j. sem(b'_j)} \
    equiv & {ell_i = lambda x_i. sem(b_i)}^(i in I){ell_j upd lambda x_j. sem(b'_j)} \
    --> & {ell_j = lambda x_j. sem(b'_j); ell_i = lambda x_i. sem(b_i)^(i in I without {j})} \
    equiv & sem(chevron.l ell_j = ms x_j. b'_j; ell_i = ms x_i. b_i^(i in I without {j}) chevron.r)
  $
]

#sol(6)[
  我们已经指出，若 $v$ 是值，则 $sem(v)$ 是值。结合问题 5 的结果，可知 $e reds v$ 蕴涵 $sem(e) reds sem(v)$：如果 $e$ 最终归约到一个值，那么 $sem(e)$ 最终也归约到一个值。此外，由问题 5，$e attach(red, tr: infinity)$ 蕴涵 $sem(e) attach(red, tr: infinity)$：如果 $e$ 发散，那么 $sem(e)$ 也发散。因此，收敛到值和发散都得以保持。也许还想证明“出错”这一性质（即在零步或多步之内归约到卡住的项）同样得以保持；这里不做，尽管并不难。
]

#sol(7)[
  首先同样必须注意，若 $v$ 是值，则 $osem(v)$ 也是值。然后，对 $e --> e'$ 的推导进行归纳来证明这个命题。

  在 #rule-name("Function Call") 的情形，归约步骤是
  $ (lambda x. e) space v --> e[v slash x] $
  我们有：
  $
    & osem((lambda x. e) space v) \
    equiv & (osem(lambda x. e) chevron.l marg upd ms \_. osem(v) chevron.r) call mres \
    equiv & (chevron.l marg = space ?; mres = ms z. klet x = z call marg kin osem(e) chevron.r chevron.l marg upd ms \_. osem(v) chevron.r) call mres \
    equiv & klet x = (chevron.l marg = space ?; mres = ms z. klet x = z call marg kin osem(e) chevron.r chevron.l marg upd ms \_. osem(v) chevron.r) kin x call mres \
    --> & klet x = (chevron.l marg = ms \_. osem(v); mres = ms z. klet x = z call marg kin osem(e) chevron.r) kin x call mres \
    --> & chevron.l marg = ms \_. osem(v); mres = ms z. klet x = z call marg kin osem(e) chevron.r call mres \
    --> & klet x = chevron.l marg = ms \_. osem(v); mres = ms z. klet x = z call marg kin osem(e) chevron.r call marg kin osem(e) \
    --> & klet x = osem(v) kin osem(e) \
    --> & osem(e)[osem(v) slash x] \
    equiv & osem(e[v slash x])
  $
  与问题 5 的解答一样，这一串等式中的最后一个是代换引理的应用，该引理断言变换与代换可交换：$osem(e)[osem(v) slash x]$ 就是 $osem(e[v slash x])$。

  值得注意的是，当 #sf[arg] 方法被覆盖时，方法体 $?$ 也被覆盖掉了，因此它的定义无关紧要。
]

#sol(8)[
  $tau_1$ 是 $chevron.l sans("val") : chevron.l chevron.r; sans("run") : chevron.l sans("ret") : chevron.l chevron.r chevron.r chevron.r$，我们有
  #rules(rule(name: "Object",
    rule(name: "Object", $x : tau_1 tack chevron.l chevron.r : chevron.l chevron.r$),
    rule(name: "Object",
      rule(name: "Call", rule(name: "Var", $x : tau_1, y : chevron.l sans("ret") : chevron.l chevron.r chevron.r tack x : tau_1$),
        $x : tau_1, y : chevron.l sans("ret") : chevron.l chevron.r chevron.r tack x call sans("val") : chevron.l chevron.r$),
      $x : tau_1 tack chevron.l sans("ret") = ms y. x call sans("val") chevron.r : chevron.l sans("ret") : chevron.l chevron.r chevron.r$),
    $tack v_1 : tau_1$))
  #footnote[译注　原卷将这里的空对象规则和方法调用规则分别标作 #rule-name("Var") 和 #rule-name("Access")。]
]

#sol(9)[
  *主体归约*　若 $Gamma tack e : tau$ 且 $e --> e'$，则 $Gamma tack e' : tau$。

  主体归约可以对任意上下文 $Gamma$ 陈述（并直接证明）。

  *证明*　对归约进行归纳。

  *情形 #rule-name("Method-Call")：*$v call ell_j --> b_j [v slash x_j]$，其中 $v$ 是 $chevron.l ell_i = b_i chevron.r^(i in I)$ 且 $j in I$。设 $Gamma tack v call ell_j : tau_j$ #h(0.3em) $bold((1))$，要证 $Gamma tack b_j [v slash x_j] : tau_j$ #h(0.3em) $bold((2))$。对 (1) 应用定型反演，我们有 $Gamma tack v : tau$ #h(0.3em) $bold((3))$，因此对 $i in I$ 有 $Gamma, x_i : tau tack b_i : tau_i$，特别地有 $Gamma, x_j : tau tack b_j : tau_j$ #h(0.3em) $bold((4))$。结论 (2) 由代换引理应用于 (4) 和 (3) 得出。

  *情形 #rule-name("Method Override")* $v chevron.l ell <- ms x_j. b_j chevron.r --> chevron.l ell_j = ms x_j. b'_j; ell_i = ms x_i. b_i^(i in I without {j}) chevron.r$，其中 $v$ 是 $chevron.l ell_i = b_i chevron.r^(i in I)$ 且 $j in I$：从略。

  *情形 #rule-name("Sequencing")* $klet x = v kin e --> e[v slash x]$：从略。

  *情形 #rule-name("Context")* $klet x = e_1 kin e_2 --> klet x = e'_1 kin e_2$，其中 $e_1 --> e'_1$：从略。
]

#sol(10)[
  *进展性*　若 $emptyset tack e : tau$，则 $e$ 要么是一个闭值 $chevron.l ell_i = b_i chevron.r^(i in I)$，要么存在 $e'$ 使得 $e --> e'$。

  *证明*　设 $emptyset tack e : tau$，然后对 $e$ 进行结构归纳。

  *情形 $e$ 是 $x$：*由定型反演，这种情形不可能。

  *情形 $e$ 是 $chevron.l ell_i = b_i chevron.r^(i in I)$：*这是一个对象。

  *情形 $e$ 是 $v call ell_j$：*由定型反演，我们有 $emptyset tack v : tau'$ #h(0.3em) $bold((1))$，其中 $tau'$ 是 $chevron.l ell_i : tau_i chevron.r^(i in I)$ 且 $j in I$。#footnote[译注　原卷在此对象类型中将 $tau_i$ 误写为方法体 $b_i$。]由于 $v$ 是值，它必定是一个对象。由定型反演，它必定具有形式 $chevron.l ell_i = b_i chevron.r^(i in I)$。于是 $v call ell_j$ 由规则 #rule-name("Method Call") 归约。

  *情形 $e$ 是 $v chevron.l ell <- ms x_j. b_j chevron.r$：*由定型反演，我们有 $emptyset tack v : tau$。因此它是一个闭值，_即_形如 $chevron.l ell_i = b_i chevron.r^(i in I)$ 的对象。所以 $v chevron.l ell <- ms x_j. b_j chevron.r$ 由 #rule-name("Method Override") 归约。

  *情形：顺序执行 $emptyset tack klet x = e_1 kin e_2 : tau$：*若 $e_1$ 是值，$e$ 由规则 #rule-name("Sequencing") 归约。否则，由定型反演，我们有 $emptyset tack e_1 : tau_1$。由归纳假设，$e_1$ 可以归约，于是 $e$ 由规则 #rule-name("Context") 归约。
]

#sol(11)[
  #rules(
    rule(name: "Call'", $Gamma tack e : chevron.l ell : tau_i chevron.r^(i in I)$, $j in I$, $Gamma tack e call ell_j : tau_j$),
    rule(name: "Override'", $Gamma tack e : tau$, $tau = chevron.l ell_i : tau_i chevron.r^(i in I)$, $j in I$, $Gamma, x_j : tau tack b_j : tau_j$, $Gamma tack e chevron.l ell_j <- ms x_j. b_j chevron.r : tau$),
  )
]

#sol(12)[
  $mu alpha. alpha$ 没有良好的定义：它并不定义一棵无穷（正则）树。$mu alpha_1. mu alpha_2. tau$ 是无用的，因为 $alpha_1$ 和 $alpha_2$ 会绑定同一棵树。
]

#sol(13)[
  #rules(rule(name: "Update", $Gamma tack v : {ell_i : tau_i}^(i in I)$, $Gamma tack v_j : tau'_j$,
    $Gamma tack v{ell_j <- v_j} : {ell_j : tau'_j; (ell_i : tau_i)^(i in I without {j})}$))
  （注意，我们不需要要求 $j in I$，也不需要在 $j in I$ 时要求 $tau'_j = tau_j$。）
]

#sol(14)[
  $obj_1$ 的程序不一定终止。例如，$e_0$ 等于 $chevron.l ell = ms x. x call ell chevron.r call ell$，它会无限循环。由于编码保持语义，$sem(e_0)$ 也必定无限循环；但如果 $sans("LAM")_1$ 中没有递归类型，所有程序，包括 $sem(e_0)$，都应当终止。
]

#sol(15)[
  $ sem(chevron.l ell_i : tau_i chevron.r^(i in I)) = mu alpha. {ell_i : alpha -> sem(tau_i)}^(i in I) $
  事实上，对象 $chevron.l ell_i : ms x_i. b_i chevron.r^(i in I)$ 的编码是函数的记录 ${ell_i : lambda x_i. b_i}^(i in I)$，因而具有类型 ${ell_i : tau -> sem(tau_i)}$，其中 $tau$ 就是这个记录类型本身，即递归类型 $mu alpha. {ell_i : alpha -> sem(tau_i)}^(i in I)$。
]

#sol(16)[
  对 $e$ 的定型推导进行归纳，每种情形都从定型反演开始。

  *情形 $Gamma tack x : tau$：*我们有 $x : tau in Gamma$，因此由 $sem(Gamma)$ 的定义，我们有 $x : sem(tau) in sem(Gamma)$，这蕴涵 $sem(Gamma) tack sem(x) : sem(tau)$。

  *情形 $Gamma tack chevron.l ell_i = ms x_i. b_i chevron.r^(i in I) : tau$：*我们有 $(Gamma, x_i : tau tack b : tau_i)^(i in I)$ 且 $tau = chevron.l ell : tau_i chevron.r^(i in I)$。由归纳假设，我们有 $sem(Gamma), x_i : sem(tau) tack sem(b) : sem(tau_i)$，因此对所有 $i in I$ 有 $sem(Gamma) tack sem(lambda x_i. b) : sem(tau) -> sem(tau_i)$。所以 $sem(Gamma) tack sem(e) : {ell_i : sem(tau) -> sem(tau_i)}^(i in I)$。类型 ${ell_i : sem(tau) -> sem(tau_i)}^(i in I)$ 恰好是 $sem(tau)$ 的展开（因而等于 $sem(tau)$）。

  *情形 $Gamma tack v call ell_j : tau_j$：*我们有 $Gamma tack v : tau'$，其中 $tau' eq.def chevron.l ell : tau_i chevron.r^(i in I)$ 且 $j in I$。由归纳假设，我们有 $sem(Gamma) tack sem(v) : sem(tau')$。由于 $sem(tau')$ 等于 $mu alpha. {ell_i : alpha -> sem(tau_i)}^(i in I)$，_即_也等于 ${ell_i : sem(tau') -> sem(tau_i)}^(i in I)$，我们有 $sem(Gamma), x : sem(tau') tack x.ell_j space x : sem(tau_j)$，于是对新鲜变量 $x$，由规则 #rule-name("Let") 有 $sem(Gamma) tack klet x = sem(v) kin x.ell_j space x : sem(tau_j)$，即 $sem(Gamma) tack sem(v call ell_j) : sem(tau_j)$，正如所期望的。#footnote[译注　原卷这两处分别写作 $x call ell_j space x$ 和 $klet x = v kin v.ell_j space x$，与第 2 节定义的编码不符，这里按该编码改正。]

  *情形 $Gamma tack v chevron.l ell_j <- ms x_j. b_j chevron.r : tau$：*从略。

  *情形 $Gamma tack klet x = e_1 kin e_2 : tau_2$：*由归纳假设显然。
]

#sol(17)[
  我们必须为 #sf[arg] 找到一个方法体 $ms x. b_?$，它与所编码的函数无关。这个表达式应当具有所有可能的类型，因而它必定无限循环。最简单的解是 $ms x. x call marg$。其他解同样应当最终递归地调用同一个方法。
]

#sol(18)[
  $sans("LAM")_1$ 有递归类型，因此能为表达式 $e eq.def lambda x. x space x$ 定型。$obj_1$ 有一个编码了自应用的原始构造，但没有递归类型。$e$ 的编码不能被定型：特别地，$x space x$ 的编码包含一个子项 $x chevron.l marg <- ms z. x chevron.r$，要为它定型，变量 $x$ 必须具有某个对象类型 $tau$，且该类型带有类型为 $tau$ 的方法 #sf[arg]；没有某种形式的递归类型，这是做不到的。
]

#sol(19)[
  $ e eq.def chevron.l ell = ms x. x chevron.r #h(4em) tau eq.def mu alpha. chevron.l ell : alpha chevron.r $
  #rules(rule(name: "Object", $x : tau tack x : tau$, $tau = chevron.l ell : tau chevron.r$, $emptyset tack chevron.l ell : ms x. x chevron.r : tau$))
]

#sol(20)[
  $ mu alpha. lr(chevron.l space mat(delim: #none, align: #left, mget : sans("int"); mset : sans("int") -> alpha; minc : alpha) space chevron.r) $
]

#sol(21)[
  不保持，因为对象类型的编码是一个在负位置出现的递归类型，因此子类型关系不能穿过 $mu$ 绑定子传播。
]

#sol(22)[
  不能：深度子类型与覆盖不相容，因为它会允许如下不可靠的例子：
  $ chevron.l ell = chevron.l ell = space ? chevron.r, ell' = ms x. ell call ell call x chevron.r chevron.l ell <- chevron.l chevron.r chevron.r call ell' $
  这会是良类型的，因为字段 $ell$ 的类型可以先被减弱为空对象的类型，然后再被一个返回空对象的方法覆盖。然而，调用未被修改的方法 $ell'$ 时求值会卡住，因为 $ell'$ 期望 $ell$ 返回一个带有方法 $ell$ 的对象。
]

#sol(23)[
  如果 $alpha$ 出现在某个 $i in J$ 的 $tau_i$ 中，即使是正出现，这条规则也是错误的，因为递归出现会蕴涵某种形式的 #rule-name("Width") 子类型。
]
