#import "../exam.typ": *

#let fold(n) = $sans("fold")_#n$
#let unfold(n) = $sans("unfold")_#n$
#let ktype = math.sans("type")
#let DD = math.cal("D")
#let inj(i) = $sans("inj")_#i$
#let er(x) = $lr(ceil.l #x ceil.r)$

#exam([名义类型；随机访问列表],
  kind: [MPRI FUN 期中考试],
  date: [2025 年 11 月 26 日],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰和简洁的程度。除非明确要求证明，答案不必附带证明。

  虽然题目用英文写成，但允许用法文或英文作答。如果法文是你的母语，建议用法文作答。])

本次作业分为两个相互独立的部分，可以按任意顺序完成。第一部分关于一个类型系统的元理论，需要写（简短的）证明。第二部分关于 OCaml 中的函数式编程，需要写（简短的）程序。

== 名义类型

在这一部分中，我们研究用_名义类型_（nominal type）扩展的简单类型 $lambda$ 演算，名义类型也称为_同构递归类型_（iso-recursive type）。

=== 基本定义

我们假定有一个无穷的数据类型_名字_集合。名字的具体例子可以是 _bool_、_list_、_tree_ 等。我们让 $n$ 取遍名字。

项的语法为：
$ t ::= x | lambda x. t | t space t | fold(n) t | unfold(n) t $
值和求值上下文的语法为：
$
  v & ::= lambda x. t | fold(n) v \
  E & ::= [thin] | E space t | v space E | fold(n) E | unfold(n) E
$
归约规则为：
$
  (lambda x. t) space v & --> t[v slash x] && #h(4em) (beta_v) \
  unfold(n) (fold(n) v) & --> v && #h(4em) (italic("unfold/fold")) \
  E[t] & --> E[t'] quad "若" t --> t' && #h(4em) (italic("context"))
$

#question[
  举一个闭的卡住项的例子，即一个不是值且不能归约的闭项。
]

类型名 $n$ 被看作一个类型。因此，类型的语法为：
$ T ::= X | n | T -> T $
我们允许用户给出一个由形如 $ktype n equiv T$ 的_名义类型定义_组成的集合 $DD$。为了表示存在这样一个定义，我们写 $(ktype n equiv T) in DD$。

#question[
  在这一题中，我们假定类型的语法加入了元数为 0 和 2 的和与积：即 $T ::= dots | 0 | 1 | T + T | T times T$。在这一设定下：
  + 为布尔值的类型“bool”给出一个名义类型定义。
  + 为布尔值列表的类型“blist”给出一个名义类型定义。
]

类型环境的语法是 $Gamma ::= emptyset | Gamma; x : T$。我们写 $Gamma; Gamma'$ 表示类型环境 $Gamma$ 和 $Gamma'$ 的连接。

定型判断由以下规则归纳定义：
#rules(
  rule(name: "Var", $Gamma tack x : Gamma(x)$),
  rule(name: "Abs", $Gamma; x : T_1 tack t : T_2$, $Gamma tack lambda x. t : T_1 -> T_2$),
  rule(name: "App", $Gamma tack t_1 : T_1 -> T_2$, $Gamma tack t_2 : T_1$, $Gamma tack t_1 space t_2 : T_2$),
)
#rules(
  rule(name: "Fold", $Gamma tack t : T$, $(ktype n equiv T) in DD$, $Gamma tack fold(n) t : n$),
  rule(name: "Unfold", $Gamma tack t : n$, $(ktype n equiv T) in DD$, $Gamma tack unfold(n) t : T$),
)

#question[
  在这一题中，我们再次假定类型的语法加入了和与积：即 $T ::= dots | 0 | 1 | T + T | T times T$。我们还假定值的语法加入了单位值、注入和序对：即 $v ::= dots | () | inj(i) v | (v, v)$，其中 $i in {1, 2}$；类型系统则加入了单位、和与积的通常定型规则。在这一设定下：
  + 给出两个居留于你在问题 2 中提出的类型 bool 的闭值。
  + 给出两个居留于你在问题 2 中提出的类型 blist 的闭值。
]

=== 类型可靠性

在这一节中，我们回到上文中定义的纯 $lambda$ 演算，不考虑问题 2 和 3。即我们考虑一个_不带_和与积的 $lambda$ 演算。

在课上，提到并使用过如下的值代换引理：

#lemma[$x : T_1; Gamma tack t : T_2$ 且 $x in.not dom(Gamma)$ 且 $emptyset tack v : T_1$ 蕴涵 $Gamma tack t[v slash x] : T_2$。]

#question[
  在有名义类型时，这个引理是否仍然成立？它的证明的总体结构是什么？引入名义类型对这个证明有什么影响？只需简短的回答；不要求证明。
]

在课上，证明过如下的主体归约引理：

#lemma[$emptyset tack t : T$ 且 $t --> t'$ 蕴涵 $emptyset tack t' : T$。]

我们希望证明这个引理在有名义类型时仍然成立。证明对第二个假设，即 $t --> t'$，做结构归纳。因此，每条归约规则对应一种情形。

#question[
  给出主体归约证明的第一种情形，即情形 $(beta_v)$ 的证明。强调证明中（由于引入名义类型而）与课上所学证明不同的地方；或者，如果证明没有变化，强调它不变的原因。
]

#question[
  给出主体归约证明的第二种情形，即情形 $(italic("unfold/fold"))$ 的证明。
]

在课上，给出过如下的分类引理：

#lemma[设 $emptyset tack v : T$。那么，
  - 若 $T$ 是箭头类型，则 $v$ 形如 $lambda x. t$；
  - $dots$]

#question[
  在有名义类型时，写出这个引理的完整陈述，并给出这个引理的证明。
]

在课上，证明过如下的进展引理：

#lemma[若 $emptyset tack t : T$，则要么 $exists t'. space t --> t'$，要么 $t$ 是值。]

我们希望证明这个引理在有名义类型时仍然成立。证明对假设 $emptyset tack t : T$ 做结构归纳。因此，每条定型规则对应一种情形。我们承认课上研究过的那些情形（#rule-name("Var")、#rule-name("Abs")、#rule-name("App")）不变。

#question[
  给出进展性证明的两种新情形，即 #rule-name("Fold") 和 #rule-name("Unfold")。
]

#question[
  允许用户对同一个名字 $n$ 给出两个定义 $ktype n equiv T_1$ 和 $ktype n equiv T_2$ 是否危险？如果是，这种危险在主体归约或进展性引理的证明中的什么地方显现？如果不是，为什么不危险？
]

#question[
  允许用户给出一个循环的定义 $ktype n equiv n$ 是否危险？如果是，这种危险在主体归约或进展性引理的证明中的什么地方显现？如果不是，为什么不危险？
]

=== 擦除

这一节只包含一个问题，即问题 11。我们认为这个问题并不难，但一个完整的回答可能很长。你也可以先转到第 2 节。

我们在项的语法中引入了两个新构造，即 $fold(n) t$ 和 $unfold(n) t$。现在我们希望证明这些构造不影响良类型程序的行为。

我们希望把项 $t$ 的_擦除_定义为去掉所有 fold 和 unfold 标注之后的同一个项。我们把项 $t$ 的擦除写作 $er(t)$。

#question[
  给出擦除的一个形式定义，它是从项到项的函数。然后证明：
  - 若 $t$（在零步、一步或多步之内）归约到一个值，则 $er(t)$ 也是如此。
  - 若 $t$ 发散，则 $er(t)$ 也发散。

  _这个证明可能需要辅助定义或辅助引理。请给出必要的定义、引理和证明，同时保持简洁。如果某个事实是“显然的”，那么可以陈述这个事实，简要说明如何证明它，并省略它的证明。_
]

== 二进制随机访问列表

在这一部分中，我们研究一种不可变的数据结构，即_二进制随机访问列表_（binary random access list）。二进制随机访问列表表示一个元素的序列。它支持在序列前端高效地插入和取出元素（`cons`、`uncons`），也支持高效的随机访问，即高效地访问序列的第 $i$ 个元素。下文中，我们简称它们为_序列_。

序列在 OCaml 中定义如下：
```ocaml
type 'a seq =
  | NIL
  | ZERO of      ('a * 'a) seq
  | ONE  of 'a * ('a * 'a) seq
```
序列的结构与二进制记数法中自然数的结构之间有很强的类比。

按照约定，用二进制记数法写自然数 $n$ 时，我们把最低有效位写在最前面（左端），把最高有效位写在最后（右端）。所以，例如，数“二”写作 01，数“三”写作 11，数“六”写作 011。数“零”写作空的数字序列 $epsilon.alt$。

于是，在一个有 $n$ 个元素的序列中，数据构造子 `ZERO` 和 `ONE` 出现的顺序，恰好与数 $n$ 的二进制表示中数字 0 和 1 出现的顺序相同。换言之，数据构造子 `NIL`、`ZERO` 和 `ONE` 分别对应于空数字序列 $epsilon.alt$、数字 0 和数字 1。按照约定，`ZERO NIL` 是禁止的：即数据构造子 `ZERO` 的参数永远不能是 `NIL`。

_下文中，请像在 OCaml 中那样写出每个函数的类型和代码，形式尽可能简洁优雅。关于语法，不要求完美：我们按精神而不是按字面来评判。关键在于代码应当是良类型的并且是正确的。回顾一下，在 OCaml 中，如果函数是多态递归的，就必须显式地给出它的多态类型。_

#question[
  写出表示以下整数序列的、类型为 `int seq` 的 OCaml 值：
  - 1, 2；
  - 1, 2, 3；
  - 1, 2, 3, 4, 5, 6。
]

#question[
  写一个函数 `cons`，它在序列的前面插入一个元素。换言之，`cons x xs` 应当是一个序列，它的第一个元素是 `x`，其余元素是 `xs` 的元素。论证为什么这段代码永远不会构造出形如 `ZERO NIL` 的序列。
]

#question[
  写一个函数 `uncons`，它从一个非空序列的前端取出一个元素。换言之，`uncons xs` 应当是一个序对：第一个分量是序列 `xs` 的第一个元素，第二个分量是由 `xs` 其余元素组成的序列。论证为什么这段代码永远不会构造出形如 `ZERO NIL` 的序列。_提示：`cons` 和 `uncons` 之间有某种对称性。_
]

#question[
  你在问题 13 和问题 14 中给出的函数 `cons` 和 `uncons` 的最坏情况时间复杂度是多少？需要简短的回答和论证。
]

#question[
  写一个函数 `get`，它读取序列中任意下标处的元素。换言之，假定 `i` 在 0（含）与序列 `xs` 的长度（不含）之间，`get i xs` 应当返回序列 `xs` 的第 `i` 个元素。我们假定 `i` 是机器整数：它在 OCaml 中的类型是 `int`。你可以使用 OCaml 内建的整数运算，包括加法、减法、乘法、除法、取模（`x mod y`）等等。
]

#question[
  写一个函数 `set`，它用一个新元素替换序列中任意下标处的元素。换言之，假定 `i` 在 0（含）与序列 `xs` 的长度（不含）之间，`set i e xs` 应当返回一个序列，它的长度是 `xs` 的长度，它的第 `i` 个元素是 `e`，并且当 `i` 与 `j` 不同时，它的第 `j` 个元素是 `xs` 的第 `j` 个元素。提示：你可以调用 `cons`、`uncons` 或 `get`。论证为什么这段代码永远不会构造出形如 `ZERO NIL` 的序列。
]

#question[
  你在问题 16 和问题 17 中给出的函数 `get` 和 `set` 的最坏情况时间复杂度是多少？需要简短的回答和论证。
]

现在我们定义一个函数 `transform`，它类似于 `set`，但比 `set` 稍微灵活一些。它不是用一个固定的值替换序列的第 `i` 个元素，而是对这个元素应用一个变换函数 `f` 来变换它。这个函数定义如下：
```ocaml
let rec transform : 'a . int -> ('a -> 'a) -> 'a seq -> 'a seq =
fun i f xs ->
  match xs with
  | NIL ->
      assert false
  | ZERO ps ->
      ZERO (transform_ZERO i f ps)
  | ONE (x, ps) ->
      if i = 0 then ONE (f x, ps)
      else ONE (x, transform_ZERO (i-1) f ps)

and transform_ZERO : 'a. int -> ('a -> 'a) -> ('a * 'a) seq -> ('a * 'a) seq =
fun i f ps ->
  let f =
    if i mod 2 = 0 then
      fun (x, y) -> (f x, y)
    else
      fun (x, y) -> (x, f y)
  in
  transform (i / 2) f ps
```

#question[
  用 `transform` 给出 `set` 的一个新的一行定义。
]

#question[
  对 `transform` 和 `set`（如问题 19 中所定义）应用选择性的去函数化，给出 `transform` 和 `set` 的新版本，其中 `transform` 仍然接受三个参数 `i`、`f` 和 `xs`，但 `f` 是一个数据结构而不是一个函数。
]

#question[
  `transform` 的最坏情况时间复杂度是多少？这里指的要么是我们给出的 `transform` 版本，要么是你在问题 20 中提出的 `transform` 变体。
]

#let dfn = math.class("relation", sym.eq.delta)
#let size = math.italic("size")

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  能想到两类例子。第一类是左边不是 $lambda$ 抽象的函数应用：一个例子是 $(fold(n) v_1) space v_2$，其中 $v_1$ 和 $v_2$ 是值。第二类是以不合适的参数使用 $unfold(n)$：例子有 $unfold(n) (lambda x. t)$ 和 $unfold(n_1) (fold(n_2) v)$，其中 $n_1$ 和 $n_2$ 是不同的名字。
]

#sol(2)[
  应当有两个布尔值，对应于“假”和“真”。具有两个居留项的类型，例如 $1 + 1$，反映了这一意图。因此，布尔值的名义类型可以定义为 $ktype sans("bool") equiv 1 + 1$。

  列表要么是空的，要么由一个元素和另一个列表构成。因此，布尔值列表的名义类型可以定义为 $ktype sans("blist") equiv 1 + (sans("bool") times sans("blist"))$。
]

#sol(3)[
  类型 $1 + 1$ 的两个居留项是 $inj(1) ()$ 和 $inj(2) ()$。因此，类型 bool 的两个居留项是 $italic("false") dfn fold(sans("bool")) (inj(1) ())$ 和 $italic("true") dfn fold(sans("bool")) (inj(2) ())$。

  类似地，空列表是值 $italic("nil") dfn fold(sans("blist")) (inj(1) ())$。一个单元素列表的例子是值 $fold(sans("blist")) (inj(2) (italic("false"), italic("nil")))$。
]

#sol(4)[
  是的，这个引理仍然成立；它的陈述不需要修改。证明对第一个假设，即定型判断 $x : T_1; Gamma tack t : T_2$，做结构归纳。每条定型规则对应一种情形，即在纯 $lambda$ 演算中有三种情形（#rule-name("Var")、#rule-name("Abs")、#rule-name("App")），引入名义类型后再多两种情形（#rule-name("Fold")、#rule-name("Unfold")）。
]

#sol(5)[
  在 $(beta_v)$ 的情形中，第一个假设是
  $ emptyset tack (lambda x. t) space v : T_2 $
  目标是
  $ emptyset tack t[v slash x] : T_2 $
  尽管引入了名义类型，类型系统仍然是语法制导的：项的语法中的每个构造都对应一条定型规则。因此，对某个类型 $T_1$，第一个假设的推导必定具有如下形式：
  #rules(rule(name: "App", rule(name: "Abs", $x : T_1 tack t : T_2$, $emptyset tack lambda x. t : T_1 -> T_2$), $emptyset tack v : T_1$, $emptyset tack (lambda x. t) space v : T_2$))
  于是，目标是值代换引理（引理 1）的直接推论。

  总之，因为类型系统仍然是语法制导的，这一证明情形完全不变。
]

#sol(6)[
  在 $(italic("unfold/fold"))$ 的情形中，第一个假设是
  $ emptyset tack unfold(n) (fold(n) v) : T $
  目标是
  $ emptyset tack v : T $
  第一个假设的推导必定具有如下形式：
  #rules(rule(name: "Unfold", rule(name: "Fold", $emptyset tack v : T'$, $(ktype n equiv T') in DD$, $emptyset tack fold(n) v : n$), $(ktype n equiv T) in DD$, $emptyset tack unfold(n) (fold(n) v) : T$))
  在写出这个推导时，我们没有对类型定义的集合 $DD$ 作任何假设。一般而言，这个集合可能对名字 $n$ 包含两个不同的定义，这就是为什么我们没有先验地假定类型 $T$ 和 $T'$ 相等。现在我们假定集合 $DD$ 对每个名字 $n$ 至多包含一个定义。（正如问题 9 所提示的，这个假设确实是必要的。）那么 $T'$ 和 $T$ 必定是同一个类型。因此，#rule-name("Fold") 的第一个前提，即 $emptyset tack v : T$，就是目标。
]

#sol(7)[
  陈述必须补全为：
  - 若 $T$ 是名义类型 $n$，则 $v$ 形如 $fold(n) v'$。

  一个虽小但重要的细节是：$fold(n) v$ 中的下标 $n$ 是由类型 $T$ 决定的。换言之，下面这个替代的陈述也是正确的，但太弱了：
  - 若 $T$ 是名义类型，则 $v$ 形如 $fold(n) v'$。

  （较强陈述的）证明对假设 $emptyset tack v : T$ 分情形进行。（不需要归纳。）考虑到 $v$ 是一个值并且是闭的（它在空类型环境下是良类型的），假设 $emptyset tack v : T$ 必定是 #rule-name("Abs") 或 #rule-name("Fold") 的结论。在每种情形下，结果都是直接的。
]

#sol(8)[
  在 #rule-name("Fold") 的情形中，假设是
  #rules(rule(name: "Fold", $emptyset tack t : T$, $(ktype n equiv T) in DD$, $emptyset tack fold(n) t : n$))
  目标是证明 $fold(n) t$ 要么可归约，要么是值。对 $emptyset tack t : T$ 应用归纳假设，项 $t$ 要么可归约，要么是值。若 $t$ 可归约，那么由于 $fold(n) [thin]$ 是求值上下文，$fold(n) t$ 也可归约。若 $t$ 是一个值 $v$，那么 $fold(n) t$ 是一个值 $fold(n) v$。

  在 #rule-name("Unfold") 的情形中，假设是
  #rules(rule(name: "Unfold", $emptyset tack t : n$, $(ktype n equiv T) in DD$, $emptyset tack unfold(n) t : T$))
  目标是证明 $unfold(n) t$ 要么可归约，要么是值。对 $emptyset tack t : n$ 应用归纳假设，项 $t$ 要么可归约，要么是值。若 $t$ 可归约，那么由于 $unfold(n) [thin]$ 是求值上下文，$unfold(n) t$ 也可归约。若 $t$ 是值，那么对假设 $emptyset tack t : n$ 应用分类引理，可知 $t$ 必定是一个形如 $fold(n) v$ 的值。因此，项 $unfold(n) t$ 是 $unfold(n) (fold(n) v)$，它归约到 $v$，因而是可归约的。
]

#sol(9)[
  是的，这是危险的。这种危险在问题 6 的解答中显现出来：在那里我们必须假定每个名义类型 $n$ 至多有一个定义。如果可以对一个名义类型 $n$ 给出两个定义，那么就可以在类型 $T_1$ 上 fold、在类型 $T_2$ 上 unfold；于是就能把一个类型为 $T_1$ 的值转换为一个类型为 $T_2$ 的值。这会破坏主体归约和类型可靠性。
]

#sol(10)[
  不，这不危险。即使有这样一个循环定义，也可以证明类型可靠性。

  作为选做，可以作如下说明。如果类型 $n$ 由 $ktype n equiv n$ 定义，那么它实际上是一个空类型。直观地说，类型 $n$ 之所以是空的，是因为居留于这个类型的闭值必须是无穷的值 $fold(n) (fold(n) (dots))$。由于值是有穷的，这是不可能的。更形式地，可以证明 $emptyset tack v : n$ 蕴涵矛盾。证明对假设 $emptyset tack v : n$ 做结构归纳。检查定型规则可知，值 $v$ 必定形如 $fold(n) v'$，并且假设 $emptyset tack v : n$ 的推导必定具有如下形式：
  #rules(rule(name: "Fold", $emptyset tack v' : n$, $(ktype n equiv n) in DD$, $emptyset tack fold(n) v' : n$))
  对判断 $emptyset tack v' : n$ 应用归纳假设，得出矛盾。
]

#sol(11)[
  擦除归纳定义如下：
  $
    er(x) & = x \
    er(lambda x. t) & = lambda x. er(t) \
    er(t_1 space t_2) & = er(t_1) space er(t_2) \
    er(fold(n) t) & = er(t) \
    er(unfold(n) t) & = er(t)
  $
  显然，擦除与代换可交换：即 $er(t[v slash x])$ 就是 $er(t)[er(v) slash x]$。这可以对项 $t$ 做结构归纳来证明。所有情形都是直接的。

  显然，值的擦除是值：即 $er(v)$ 是值。这可以对值 $v$ 做结构归纳来证明。$lambda$ 抽象的擦除是 $lambda$ 抽象，它是值。$unfold(n) v$ 的擦除#footnote[译注　原文如此；按值的语法，应为 $fold(n) v$。]是 $v$ 的擦除，由归纳假设它是值。

  方便起见，如下定义求值上下文的擦除：
  $
    er([thin]) & = [thin] \
    er(E space t) & = er(E) space er(t) \
    er(v space E) & = er(v) space er(E) \
    dots & = dots
  $
  显然，求值上下文的擦除是求值上下文，并且擦除与上下文填充可交换：即 $er(E[t])$ 就是 $er(E)[er(t)]$。这可以对上下文 $E$ 做结构归纳来证明。

  把项的大小定义为它所包含的 fold 和 unfold 标注的个数。归纳定义如下：
  $
    size(x) & = 0 \
    size(lambda x. t) & = size(t) \
    size(t_1 space t_2) & = size(t_1) + size(t_2) \
    size(fold(n) t) & = size(t) + 1 \
    size(unfold(n) t) & = size(t) + 1
  $
  显然，也可以定义求值上下文的大小 $size(E)$，使得大小与上下文填充可交换：即 $size(E[t])$ 就是 $size(E) + size(t)$。

  于是可以证明如下的正向模拟引理：若 $t --> t'$，则
  - 要么 $er(t) --> er(t')$，即 $er(t)$ 一步归约到 $er(t')$；
  - 要么 $er(t) = er(t')$ 且 $size(t) > size(t')$。

  证明对假设 $t --> t'$ 做结构归纳。三种情形如下：
  + 情形 $(beta_v)$。由擦除的定义，$er((lambda x. t) space v)$ 是 $(lambda x. er(t)) space er(v)$。由于值的擦除是值，$er(v)$ 是值；所以这个项一步归约到 $er(t)[er(v) slash x]$。由于擦除与代换可交换，这就是 $er(t[v slash x])$。因此，目标的第一个分支成立。
  + 情形 $(italic("unfold/fold"))$。由擦除的定义，$er(unfold(n) (fold(n) v))$ 是 $er(v)$。此外，$size(unfold(n) (fold(n) v))$ 是 $size(v) + 2$。因此，目标的第二个分支成立。
  + 情形 $(italic("context"))$。假设为 $E[t] --> E[t']$，其中 $t --> t'$。对 $t --> t'$ 应用归纳假设，我们得到：
    - 要么 $er(t) --> er(t')$。那么，由（重复的）在上下文中求值，我们有 $er(E)[er(t)] --> er(E)[er(t')]$，由于擦除与上下文填充可交换，这就是 $er(E[t]) --> er(E[t'])$。因此，目标的第一个分支成立。
    - 要么 $er(t) = er(t')$ 且 $size(t) > size(t')$。那么，由类似的论证，我们有 $er(E[t]) = er(E[t'])$。此外，我们有 $size(E[t]) = size(E) + size(t) > size(E) + size(t') = size(E[t'])$。因此，目标的第二个分支成立。

  正向模拟引理使我们能得到所需的两个结果：
  - 若 $t attach(-->, tr: star) v$，则我们有 $er(t) attach(-->, tr: star) er(v)$。由于 $er(v)$ 是值，这就是所需的第一个结果。
  - 若从项 $t$ 出发有一个无穷的归约步骤序列 $S$，那么从项 $er(t)$ 出发有一个由归约步骤和使大小递减的停顿步骤组成的无穷序列 $S'$。由于每个使大小递减的序列都必定是有穷的，可以从序列 $S'$ 中抽出一个无穷的归约步骤序列。因此，项 $er(t)$ 发散。

  这个证明与课上研究过的、关于 System F 的类型抽象与类型应用的类型擦除证明在本质上相同。
]

#sol(12)[
  序列 1, 2 是两个元素的序列。“二”的二进制表示是 01，所以我们预期这个序列具有形状 `ZERO (ONE (_, NIL))`。用整数 1 和 2 填充这个形状，我们得到所需的序列是 `ZERO (ONE ((1, 2), NIL))`。

  需要注意的是，类型 `'a seq` 是一种不寻常的代数数据类型：例如，若 `ZERO ps` 是整数的序列，则 `ps` 必定是整数对的序列。这称为嵌套代数数据类型（nested algebraic data type）。操作这种数据类型的函数通常利用多态递归，所以在 OCaml 中，它们必须带有多态类型标注。

  序列 1, 2, 3 是三个元素的序列。“三”的二进制表示是 11，所以我们预期这个序列具有形状 `ONE (_, ONE (_, NIL))`。用整数 1, 2, 3 填充这个形状，我们得到所需的序列是 `ONE (1, ONE ((2, 3), NIL))`。

  序列 1, 2, 3, 4, 5, 6 是六个元素的序列。“六”的二进制表示是 011，所以我们预期这个序列具有形状 `ZERO (ONE (_, ONE (_, NIL)))`。用整数 1, 2, 3, 4, 5, 6 填充这个形状，我们得到所需的序列是 `ZERO (ONE ((1, 2), ONE (((3, 4), (5, 6)), NIL)))`。

  值得注意的是，在每种情况下，正确答案都是唯一的。这源于 `ZERO NIL` 是禁止的这一事实。由于这条规则，用二进制形式写一个数的方式是唯一的，而一旦这个形状确定了，用序列的元素填充它的方式也是唯一的。换言之，序列的这种表示是规范的。两个类型为 `'a seq` 的数据结构在结构上相等，当且仅当它们表示同一个元素序列。
]

#sol(13)[
  请注意，这个问题及其解答基于 Chris Okasaki 的书 _Purely Functional Data Structures_ §10.1.2。

  由于 `cons` 把 $n$ 个元素的序列变为 $n + 1$ 个元素的序列，它类似于二进制记数法中对一个数加一。数字 0 加 1 得到数字 1。数字 1 加 1 得到数字 0，并需要一次递归调用来传播进位。在这种情况下，两个元素 `x` 和 `y` 被组合成一对 `(x, y)`，在数据结构的下一层中它被看作一个元素。
  ```ocaml
  let rec cons : 'a . 'a -> 'a seq -> 'a seq = fun x xs ->
    match xs with
    | NIL ->
        ONE (x, NIL)
    | ZERO ps ->
        ONE (x, ps)
    | ONE (y, ps) ->
        ZERO (cons (x, y) ps)
  ```
  在最后一行，写 `ONE ((x, y), ps)` 而不是 `cons (x, y) ps` 是错误的。这样使用 `ONE` 不是良类型的：`cons` 期望一个元素和一个序列，产生一个序列；而 `ONE` 期望一个元素和一个序对的序列，产生一个序对的序列。此外，如果这样使用 `ONE` 是可能的，`cons` 就会在常数时间内运行，这与必须传播进位的直觉相矛盾。

  要证明这段代码永远不会构造出形如 `ZERO NIL` 的序列，只需在最后一个分支中检查递归调用 `cons (x, y) ps` 不可能返回 `NIL`。目测这三个分支，这是显然的。（也可以论证 `cons x xs` 是长度为 $n + 1$ 的序列，因而不可能是 `NIL`。但这需要先证明 `cons` 是正确的，这是一个更复杂的证明。）
]

#sol(14)[
  代码可以写成如下形式：
  ```ocaml
  let rec uncons : 'a . 'a seq -> 'a * 'a seq = fun xs ->
    match xs with
    | NIL ->
        assert false
    | ONE (x, NIL) ->
        x, NIL
    | ONE (x, ps) ->
        x, ZERO ps
    | ZERO ps ->
        let (x, y), ps = uncons ps in
        x, ONE (y, ps)
  ```
  第一个分支不可能被采用，因为序列 `xs` 必须是非空的。（递归调用 `uncons ps` 遵守这一要求：在那里，`ps` 必定是非空的，因为 `xs` 不可能是 `ZERO NIL`。）

  其他分支（大致上）是通过交换 `cons` 定义中的左边和右边得到的。例如，`cons x` 把 `ZERO ps` 变为 `ONE (x, ps)`：这里反过来，`uncons` 把 `ONE (x, ps)` 变为 `x` 和 `ZERO ps` 构成的一对。

  要证明这段代码永远不会构造出形如 `ZERO NIL` 的序列，只需在第三个分支中检查 `ps` 不可能是 `NIL`。情况必定如此，因为 `ps` 为 `NIL` 的情形已经由 `uncons` 定义中的第二个分支处理了。
]

#sol(15)[
  `cons` 和 `uncons` 的代价与在二进制记数法中对自然数加一或减一的代价相同。由于进位的传播，这个代价在最坏情况下与数字的个数成正比，即 $O(log n)$，其中 $n$ 是序列的长度，即序列中元素的个数。
]

#sol(16)[
  代码可以写成如下形式：
  ```ocaml
  let rec get : 'a . int -> 'a seq -> 'a = fun i xs ->
    match xs with
    | NIL ->
        assert false
    | ZERO ps ->
        let x, y = get (i / 2) ps in
        if i mod 2 = 0 then x else y
    | ONE (x, ps) ->
        if i = 0 then x else get (i-1) (ZERO ps)
  ```
  第一个分支不可能被采用，因为下标 `i` 有效这一事实蕴涵序列是非空的。

  在第二个分支中，序列 `xs` 的长度为偶数，不妨设为 $2n$，而子序列 `ps` 是 $n$ 个序对的序列。一次递归调用取出下标 `i/2` 处的序对 `(x, y)`。剩下要检查 `i` 是偶数还是奇数，以便返回 `x` 或 `y`。

  在最后一个分支中，我们先处理 `i` 为零的情形。然后，我们又回到了在一个偶数长度的序列中查找下标 `i-1` 的问题，与前一种情形一样。我们临时构造了序列 `ZERO ps`，其中 `ps` 可能是 `NIL`。如果认为这不够优雅，那么最后一个分支可以写成如下等价的形式：
  ```ocaml
  if i = 0 then x else
  let i = i-1 in
  let x, y = get (i / 2) ps in
  if i mod 2 = 0 then x else y
  ```
  这种形式更冗长，但带来了节省一次内存分配的额外好处，因为不构造序列 `ZERO ps`。此外，可以通过定义一个与 `get` 相互递归的辅助函数 `get_ZERO` 来避免代码重复。这留给读者作为练习。
]

#sol(17)[
  代码可以写成如下形式：
  ```ocaml
  let rec set : 'a . int -> 'a -> 'a seq -> 'a seq = fun i e xs ->
    match xs with
    | NIL ->
        assert false
    | ZERO ps ->
        let x, y = get (i / 2) ps in
        let p = if i mod 2 = 0 then (e, y) else (x, e) in
        ZERO (set (i / 2) p ps)
    | ONE (x, ps) ->
        if i = 0 then ONE (e, ps)
        else cons x (set (i-1) e (ZERO ps))
  ```
  在第二个分支中，我们先读取子序列 `ps` 中下标 `i/2` 处的序对 `(x, y)`；然后，用一次对 `set` 的递归调用，根据下标 `i` 的奇偶性，把这个序对替换为 `(e, y)` 或 `(x, e)`。

  在最后一个分支的最后一行，人们可能想写 `ONE (x, set (i-1) e (ZERO ps))` 而不是 `cons x (...)`。然而，这没有意义；它不是良类型的。在上面的代码中，递归调用 `set (i-1) e (ZERO ps)` 必定返回一个形如 `ZERO ps'` 的序列。于是，我们想要的是构造序列 `ONE (x, ps')`。函数 `cons` 就是用于这一目的的。另一个不使用 `cons` 的解法是写一个辅助函数 `set_ZERO`，如下：
  ```ocaml
  let rec set : 'a . int -> 'a -> 'a seq -> 'a seq = fun i e xs ->
    match xs with
    | NIL ->
        assert false
    | ZERO ps ->
        ZERO (set_ZERO i e ps)
    | ONE (x, ps) ->
        if i = 0 then ONE (e, ps)
        else ONE (x, set_ZERO (i-1) e ps)
  and set_ZERO : 'a. int -> 'a -> ('a * 'a) seq -> ('a * 'a) seq = fun i e ps ->
    let x, y = get (i / 2) ps in
    let p = if i mod 2 = 0 then (e, y) else (x, e) in
    set (i / 2) p ps
  ```
  剩下要论证为什么这段代码不可能构造出形如 `ZERO NIL` 的序列。在第二个版本的代码中，构造子 `ZERO` 只在一个地方使用，即 `set` 的第二个分支。因此，我们必须论证 `set_ZERO i e ps` 不可能是 `NIL`。情况确实如此，因为检查代码可以清楚地看出，`set` 或 `set_ZERO` 返回的序列必定以 `ZERO` 或 `ONE` 开头。

  也可以论证序列 `set i e xs` 与序列 `xs` 具有完全相同的构造子骨架。因此，若 `xs` 不包含 `ZERO NIL`，则 `set i e xs` 也不包含它。
]

#sol(18)[
  在最坏情况下，`get` 检查序列 `xs` 中的所有数字。在每个数字处，执行常数量的工作。因此，`get` 的最坏情况时间复杂度是 $O(log n)$，其中 $n$ 是序列的长度。

  在最坏情况下，`set` 检查序列 `xs` 中的所有数字。在每个数字处，调用一次 `get`。因此，`set`#footnote[译注　原文此处误作 `get`。]的最坏情况时间复杂度是 $O(log^2 n)$。这并不令人满意。一种更高效的方法是用 `transform` 来定义 `set`，这就是接下来的内容。
]

#sol(19)[
  答案很简单：`let set i x xs = transform i (fun _ -> x) xs`。
]

#sol(20)[
  代码中有三个 $lambda$ 抽象可能流入 `transform` 的形式参数 `f`。一个是用 `transform` 定义 `set` 时的函数 `fun _ -> x`。另外两个是 `transform` 内部的匿名函数 `fun (x, y) -> (f x, y)` 和 `fun (x, y) -> (x, f y)`。我们用名字 `K`、`L`、`R` 来指称这三个匿名函数。这引出如下的 GADT 定义：
  ```ocaml
  type 'a transf =
    | K : 'a -> 'a transf
    | L : 'a transf -> ('a * 'a) transf
    | R : 'a transf -> ('a * 'a) transf
  ```
  由于 `f` 是类型为 `'a -> 'a` 的函数，其定义域和上域相同，类型 `'a transf` 只需一个类型参数，这与课上研究过的类型 `('a, 'b) arrow` 不同。

  然后可以定义 `apply`：
  ```ocaml
  let rec apply : type a . a transf -> a -> a = fun this that ->
    match this with
    | K x ->
        x
    | L f ->
        let (x, y) = that in
        (apply f x, y)
    | R f ->
        let (x, y) = that in
        (x, apply f y)
  ```
  最后，定义 `transform` 和 `set`：
  ```ocaml
  let rec transform : 'a . int -> 'a transf -> 'a seq -> 'a seq =
  fun i f xs ->
    match xs with
    | NIL ->
        assert false
    | ZERO ps ->
        ZERO (transform_ZERO i f ps)
    | ONE (x, ps) ->
        if i = 0 then ONE (apply f x, ps)
        else ONE (x, transform_ZERO (i-1) f ps)

  and transform_ZERO : 'a. int -> 'a transf -> ('a * 'a) seq -> ('a * 'a) seq =
  fun i f ps ->
    let f = if i mod 2 = 0 then L f else R f in
    transform (i / 2) f ps

  let set i x xs =
    transform i (K x) xs
  ```
  这是一个特殊情形：`apply` 和 `transform` 不是相互递归的。
]

#sol(21)[
  我们分析去函数化的 `transform` 变体，因为它更清楚。在 OCaml 编译器使用闭包转换或去函数化的假设下，两种变体的代价相同。（不过应当注意，未去函数化的变体更一般，因为它可以应用于任意的函数 `f`。）

  类型为 `'a transf` 的值 `f` 就是一个由字母 `L` 和 `R` 组成、以字母 `K` 结尾的列表。可以把它理解为进入一棵序对树的一条路径。

  `apply f x` 的时间复杂度显然与路径 `f` 的长度成线性关系。

  函数 `transform` 遍历序列 `xs` 中的数字。数字的个数是 $O(log n)$，其中 $n$ 是序列的长度。在下降的过程中，`transform` 构造一条长度为 $O(log n + f)$ 的路径 `f`，这里 $f$ 指最初传给 `transform` 的路径的长度。（路径在 `transform_ZERO` 内部被延长，在那里 `f` 被替换为 `L f` 或 `R f`。）一旦 `transform` 到达 `i` 为零的基本情形，它就调用 `apply f x`。由于路径 `f` 的长度是 $O(log n + f)$，这次调用的代价是 $O(log n + f)$。因此，`transform` 的总代价是 $O(log n) + O(log n + f) = O(log n + f)$。

  在用 `transform` 定义 `set` 时，最初传给 `transform` 的路径形如 `K x`；它的长度是 1。因此，`set` 的代价是 $O(log n)$。
]
