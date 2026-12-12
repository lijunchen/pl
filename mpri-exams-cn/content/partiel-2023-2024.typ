#import "../exam.typ": *

#let cbn = math.italic("cbn")
#let rn = $attach(-->, br: cbn)$
#let rnp = $attach(-->, br: cbn, tr: +)$
#let rb = $attach(-->, br: beta)$
#let fix = math.italic("fix")
#let loop = math.italic("loop")
#let later = math.class("unary", sym.bullet)
#let semtk(n) = $attach(models, br: #n)$

// 简单的类型树：边用直线画出。
#let tline(x1, y1, x2, y2) = place(top + left, line(start: (x1 * 1cm, y1 * 1cm), end: (x2 * 1cm, y2 * 1cm), stroke: 0.5pt))
#let tnode(x, y, b) = place(top + left, dx: x * 1cm - 0.5cm, dy: y * 1cm - 0.25cm, box(width: 1cm, height: 0.5cm, align(center + horizon, b)))

#exam([不动点组合子与递归类型],
  kind: [MPRI 2-4 期中考试],
  date: [2023 年 11 月 29 日],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性、清晰、简洁和精确的程度。虽然题目用英文写成，但允许用法文或英文作答。如果法文是你的母语，建议用法文作答。])

== 无类型 $lambda$ 演算

本次考试通篇讨论纯 $lambda$ 项。项的语法是 $t ::= x | lambda x. t | t space t$。

我们用 $C(t)$ 简记项 $lambda x. t space (x space x)$。

我们用 $Y(t)$ 简记项 $C(t) space C(t)$。

我们用 $fix$ 简记项 $lambda f. Y(f)$。

项 $fix$ 在文献中称为 Curry 不动点组合子。

回顾一下，按名调用归约关系 $rn$ 定义如下：
#rules(
  rule(name: "CbnBeta", $(lambda x. t_1) space t_2 rn [t_2 slash x] t_1$),
  rule(name: "CbnAppLeft", $t_1 rn t'_1$, $t_1 space t_2 rn t'_1 space t_2$),
)
我们把关系 $rn$ 的传递闭包写作 $rnp$。

#question[
  证明 $Y(t) rn t space (Y(t))$。
]

我们用 $mu f. lambda x. t$ 简记 $Y(lambda f. lambda x. t)$。

#question[
  证明 $mu f. lambda x. t rnp [mu f. lambda x. t slash f](lambda x. t)$。
]

我们用 $loop$ 简记 $mu f. lambda x. f space x$，即 $mu f. lambda x. (f space x)$。

#question[
  证明 $loop space t rnp loop space t$。关于项 $(loop space t)$ 能说些什么？
]

== 简单类型 $lambda$ 演算

在这一节中，我们考虑带一个基类型 $star$ 的简单类型 $lambda$ 演算。

类型的语法是 $T ::= star | T -> T$。这是一个归纳定义。

字母 $A, B, T, U, V$ 取遍类型。

类型是一棵_有穷树_，其中每个节点要么是叶节点 $star$，带有标签 $star$ 和零棵子树；要么是二元节点 $U -> V$，带有标签 $->$ 和两棵子树 $U$ 和 $V$。例如，类型 $star -> star -> star$ 是如下的树：

#align(center, box(width: 2.4cm, height: 2.6cm, {
  tline(1.0, 0.25, 0.5, 0.95); tline(1.0, 0.25, 1.5, 0.95)
  tline(1.5, 1.25, 1.0, 1.95); tline(1.5, 1.25, 2.0, 1.95)
  tnode(1.0, 0.0, $->$); tnode(0.5, 1.1, $star$); tnode(1.5, 1.1, $->$)
  tnode(1.0, 2.2, $star$); tnode(2.0, 2.2, $star$)
}))

回顾一下，定型判断 $Gamma tack t : T$ 由以下三条定型规则归纳定义：
#rules(
  rule(name: "Var", $Gamma tack x : Gamma(x)$),
  rule(name: "Abs", $Gamma; x : U tack t : V$, $Gamma tack lambda x. t : U -> V$),
  rule(name: "App", $Gamma tack t_1 : U -> V$, $Gamma tack t_2 : U$, $Gamma tack t_1 space t_2 : V$),
)
基类型 $star$ 没有引入规则或消去规则。

#question[
  利用课上已经建立的简单类型 $lambda$ 演算的一个性质，解释为什么项 $(loop space t)$ 不可能是良类型的。只需一个非常简短的论证。
]

#question[
  对任意环境 $Gamma$ 和任意类型 $B$，证明定型判断 $Gamma tack x space x : B$ 不可能成立。要求直接论证；这一题不依赖于上一题。
]

== 带递归类型的简单类型 $lambda$ 演算

在这一节中，我们转向带递归类型的简单类型 $lambda$ 演算。

类型的语法仍然是 $T ::= star | T -> T$，但这一次这个定义被理解为_余归纳_定义。换言之，类型现在是一棵_可能无穷的树_，其中每个节点要么是叶节点 $star$，带有标签 $star$ 和零棵子树；要么是二元节点 $U -> V$，带有标签 $->$ 和两棵子树 $U$ 和 $V$。

有些类型是无穷深的：即它们有一条或多条无穷的分支。例如，存在一个类型 $A$，使得等式 $A = A -> star$ 成立。这个类型是一棵最左分支无穷的树。可以画成如下样子：

#align(center, box(width: 2.4cm, height: 2.6cm, {
  tline(1.5, 0.25, 1.0, 0.95); tline(1.5, 0.25, 2.0, 0.95)
  tline(1.0, 1.25, 0.5, 1.95); tline(1.0, 1.25, 1.5, 1.95)
  tnode(1.5, 0.0, $->$); tnode(1.0, 1.1, $->$); tnode(2.0, 1.1, $star$)
  tnode(0.5, 2.2, $dots$); tnode(1.5, 2.2, $star$)
}))

更一般地，我们注意到每个收缩的（contractive）方程 $X = F[X]$ 都有唯一的解。我们来说清楚这是什么意思。令_类型上下文_ $F$ 由文法 $F ::= [thin] | F -> U | T -> F$ 定义。如果 $F$ 不是空上下文 $[thin]$，就说方程 $X = F[X]$ 是_收缩的_。那么，存在唯一的类型 $A$，使得 $A = F[A]$ 成立。

定型判断仍然写作 $Gamma tack t : T$，并且仍然由第 2 节中同样的三条规则归纳定义。不过现在，字母 $A, B, T, U, V$ 取遍可能无穷的类型。

#question[
  在关于类型 $A$ 和 $B$ 的某个假设下，证明定型判断 $x : A tack x space x : B$ 成立。
]

#question[
  在关于类型 $A$ 和 $B$ 的同样的假设下，证明定型判断 $f : B -> B tack C(f) : A -> B$。
]

#question[
  设 $B$ 是任意类型。由上一题推出定型判断 $tack fix : (B -> B) -> B$ 成立。
]

== 带受限递归类型的简单类型 $lambda$ 演算

在这一节中，我们转向另一种简单类型 $lambda$ 演算：它加入了新的类型构造子 $later$（读作“later”，即“稍后”），并且递归类型是_受限的_，只允许某些递归类型，即“良构的”类型。这个类型系统出自 Nakano (2000)。

_前类型_（pre-type）的语法现在是 $T ::= star | later T | T -> T$。与上一节一样，这个定义被理解为_余归纳_定义。所以，前类型是一棵_可能无穷的树_，其中每个节点是：
+ 叶节点 $star$，带有标签 $star$ 和零棵子树，或
+ 一元节点 $later U$，带有标签 $later$ 和一棵子树 $U$，或
+ 二元节点 $U -> V$，带有标签 $->$ 和两棵子树 $U$ 和 $V$。

如果从任何节点出发，每条分支最终都到达一个标签为 $star$ 或 $later$ 的节点，就说这个前类型是_良构的_。

_类型_是良构的前类型。

#question[
  举一个不是良构的前类型（一棵无穷树）的例子。你可以把这棵无穷树的数学定义作为某个收缩方程的唯一解给出，也可以直接把它画出来。
]

类型上下文的语法被扩展为：$F ::= [thin] | later F | F -> U | T -> F$。每个收缩方程 $X = F[X]$ 仍然有唯一解：即存在唯一的前类型 $A$，使得 $A = F[A]$ 成立。然而，$A$ 不一定是良构的；必须检查它是否良构。

=== 为不动点组合子定型

#question[
  设 $B$ 是任意类型。证明存在一个（唯一的）类型 $A$，使得方程 $A = later (A -> B)$ 成立。
]

从此处起，我们只关注类型，而不是前类型。字母 $A, B, T, U, V$ 取遍类型。不良构的前类型不会出现在任何地方。

从此处起，定型判断仍写作 $Gamma tack t : T$，由以下_四_条定型规则归纳定义。它们是前面的三条规则，再加上一条新规则 #rule-name("Sub")：
#rules(
  rule(name: "Var", $Gamma tack x : Gamma(x)$),
  rule(name: "Abs", $Gamma; x : U tack t : V$, $Gamma tack lambda x. t : U -> V$),
  rule(name: "App", $Gamma tack t_1 : U -> V$, $Gamma tack t_2 : U$, $Gamma tack t_1 space t_2 : V$),
  rule(name: "Sub", $Gamma tack t : T$, $T <= T'$, $Gamma tack t : T'$),
)
子类型关系 $T <= T'$ 的定义从略，因为它比较技术性。我们承认这个关系是自反的、传递的，并满足以下四条性质：
#rules(
  rule(name: "LaterIntro", $A <= later A$),
  rule(name: "LaterArrow", $later (A -> B) approx later A -> later B$),
  rule(name: "LaterVariance", $A <= B$, $later A <= later B$),
  rule(name: "ArrowVariance", $A' <= A$, $B <= B'$, $A -> B <= A' -> B'$),
)
在 #rule-name("LaterArrow") 中，我们写 $A approx B$ 表示 $A <= B$ 和 $B <= A$ 都成立。

子类型判断 $T <= T'$ 直观地表示类型 $T$ 比类型 $T'$ 更精确，或者说“更好”。因此，类型为 $T$ 的项也可以看作类型为 $T'$ 的项：这由定型规则 #rule-name("Sub") 表达。于是，例如 #rule-name("LaterIntro") 和 #rule-name("Sub") 合起来蕴涵类型为 $T$ 的项也具有类型 $later T$。反之则不成立。

接下来的三个问题在 Nakano 的类型系统中重新考察问题 6、7 和 8。

#question[
  假定方程 $A = later (A -> B)$ 成立，证明定型判断 $x : A tack x space x : later B$ 成立。
]

#question[
  仍假定方程 $A = later (A -> B)$ 成立，建立定型判断 $f : later B -> B tack C(f) : A -> B$。
]

#question[
  设 $B$ 是任意类型。证明 $tack fix : (later B -> B) -> B$。
]

#question[
  项 $(fix space (lambda x. x))$ 是良类型的还是类型错误的？解释原因。只需简短的回答。
]

=== 证明主体归约

以下问题与前面的问题无关。

下一个问题涉及函数的_子类型反演_引理。这样一个引理旨在从两个函数类型之间的子类型关系 $T -> U <= T' -> U'$ 中提取信息。

#question[
  举出反例，证明以下候选命题是*错误*的：“$T -> U <= T' -> U'$ 蕴涵 $T' <= T$ 且 $U <= U'$”。然后提出一个看起来合理的修正命题，形如“$T -> U <= T' -> U'$ 蕴涵 $dots$”。不要求证明修正后的命题。
]

下一个问题旨在证明主体归约。为简单起见，我们只考虑在根部、即在空上下文中进行 $beta$ 归约的特殊情形。我们用 $rb$ 表示由唯一的公理 $(lambda x. t_1) space t_2 rb [t_2 slash x] t_1$ 定义的归约关系。

#question[
  证明 $Gamma tack t : T$ 和 $t rb t'$ 蕴涵 $Gamma tack t' : T$。如果你发现需要一个或多个辅助引理，给出每个必要引理的陈述，不必证明。
]

=== 定义一个逻辑关系

下一个问题与前面的问题无关。它涉及一个带步数索引的一元逻辑关系的定义，这种关系也称为“语义定型判断”。

我们固定某个项的集合 $K$。

我们希望定义一个满足以下四条性质的判断 $semtk(n) t : T$：
+ $semtk(0) t : T$ 总是成立。
+ $semtk(n+1) t : star$ 当且仅当 $t in K$ 成立。
+ $semtk(n+1) t : later T$ 当且仅当 $semtk(n) t : T$ 成立。
+ $semtk(n+1) t : U -> V$ 当且仅当对每个 $i <= n + 1$ 和每个项 $u$，$semtk(i) u : U$ 蕴涵 $semtk(i) t space u : V$。

然而，上面四条性质能否构成三元关系 $semtk(n) t : T$ 的一个可接受的_定义_，以及为什么能，并不显然。接下来的两个问题讨论这一点。

#question[
  定义一个严格序 $(n, t, T) > (n', t', T')$，使得在上面的每条性质中，左边的语义判断都大于右边出现的语义判断。证明这个序是良基的，也就是说，它不允许无穷的下降链。
]

我们注意到，当我们定义语法定型判断 $Gamma tack t : T$ 时，并没有通过给出 $(Gamma, t, T)$ 上的一个良基序来论证这个定义的合理性。事实上，这样的良基序并不存在。我们实际上是把 $Gamma tack t : T$ 定义为满足所有定型规则的_最小_关系。这称为_归纳定义_。这种定义不需要良基序。

#question[
  为了论证性质 1–4 构成一个有意义的定义，是否有必要像上一题那样给出一个良基序？能否把性质 1–4 看作_语义定型判断的_一个归纳定义？只需简短的回答。
]

这是最后一个问题！

以下是文化背景。

把普通的（不带索引的）语义定型判断 $models t : T$ 定义为 $forall n. space semtk(n) t : T$ 的简写。

只要集合 $K$ 选择得当，就可以证明语法定型蕴涵语义定型：$Gamma tack t : T$ 蕴涵 $models t : T$。（项 $t$ 不一定是闭的。）

此外，只要要求每个类型都有一条有穷的最右分支，并且集合 $K$ 选择得当，就可以证明语义定型蕴涵弱头正规形的存在：$models t : T$ 蕴涵 $t$ 可以归约到一个弱头正规形，其中弱头正规形要么是一个 $lambda$ 抽象，要么是形如 $x space t_1 dots t_n$ 的项。

因此，即使不动点组合子 $fix$ 是良类型的，这个类型系统也排除了发散的计算，例如 $loop()$（问题 3）或 $fix space (lambda x. x)$。赋给 $fix$ 的类型 $(later B -> B) -> B$ 要求递归计算是_生产性的_（productive）：直观地说，递归调用的结果只能“在下一个时间步”索取，不能“现在”就索取。

当一个良类型的项 $t$ 被归约到一个弱头正规形 $x space t_1 dots t_n$ 时，子项 $t_1, dots, t_n$ 不一定已在任何意义上正规化。然而，由主体归约，它们必定是良类型的，所以每一个都可以再归约到弱头正规形，依此类推。在 $i$ 个时间步内，项 $t$ 可以正规化到深度 $i$。

可以定义生产性流的一个递归类型：它由递归方程 $italic("Stream") space A = 1 + A times later (italic("Stream") space A)$ 刻画。如果一个项 $t$ 具有类型 $italic("Stream") space A$，那么在 $i$ 个时间步内，可以计算出这个流的第 $i$ 个元素。

在逻辑中，命题 $(later B -> B) -> B$ 称为 Löb 归纳原理。

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  $
    Y(t) & = C(t) space C(t) && quad "由 " Y(t) " 的定义" \
    & = (lambda x. t space (x space x)) space C(t) && quad "由 " C(t) " 的定义" \
    & rn t space (C(t) space C(t)) && quad "由 CbnBeta" \
    & = t space (Y(t)) && quad "由 " Y(t) " 的定义"
  $
]

#sol(2)[
  $
    mu f. lambda x. t & = Y(lambda f. lambda x. t) && quad "由 " mu f. lambda x. t " 的定义" \
    & rn (lambda f. lambda x. t) space (Y(lambda f. lambda x. t)) && quad "由问题 1" \
    & = (lambda f. lambda x. t) space (mu f. lambda x. t) && quad "由 " mu f. lambda x. t " 的定义" \
    & rn [mu f. lambda x. t slash f](lambda x. t) && quad "由 CbnBeta"
  $
]

#sol(3)[
  首先我们注意到：
  $
    loop & = mu f. lambda x. f space x && quad "由 " loop " 的定义" \
    & rnp [loop slash f](lambda x. f space x) && quad "由问题 2 和 " loop " 的定义" \
    & = lambda x. loop space x && quad "由代换的定义"
  $
  而按名调用归约允许在应用的左边归约；这由 #rule-name("CbnAppLeft") 表达。因此，我们有：
  $
    loop space t & rnp (lambda x. loop space x) space t && quad "由 CbnAppLeft 和前面的说明" \
    & rn loop space t && quad "由 CbnBeta"
  $
  因此，项 $loop space t$ 有一个无穷归约序列：它发散。
]

#sol(4)[
  由问题 3，项 $(loop space t)$ 在按名调用归约下发散。然而，我们在课上已经证明简单类型 $lambda$ 演算具有强正规化性：即使允许在任意上下文中归约，良类型的项也不可能有无穷归约序列。因此，$(loop space t)$ 不可能是良类型的。
]

#sol(5)[
  设 $Gamma tack x space x : B$ 成立。那么，由定型规则 #rule-name("App") 的反演，对某个类型 $A$，我们必定有 $Gamma tack x : A -> B$ 和 $Gamma tack x : A$。由定型规则 #rule-name("Var") 的反演，我们必定有 $Gamma(x) = A -> B$ 和 $Gamma(x) = A$。由这些等式，利用相等的传递性，我们推出 $A = A -> B$。然而这是不可能的：因为类型是归纳定义的，它们是有穷树；类型 $A$ 不可能是它自身的子树。
]

#sol(6)[
  我们在问题 5 中发现，为使这个判断成立，方程 $A = A -> B$ 是必要的。反之，设 $A = A -> B$ 成立。那么，由定型规则 #rule-name("Var")，我们有 $x : A tack x : A -> B$ 和 $x : A tack x : A$。所以，由定型规则 #rule-name("App")，我们得到 $x : A tack x space x : B$。
]

#sol(7)[
  目标是：
  $ f : B -> B tack C(f) : A -> B $
  由 $C(f)$ 的定义，这就是：
  $ f : B -> B tack lambda x. f space (x space x) : A -> B $
  由定型规则 #rule-name("Abs")，这个目标可以化为：
  $ f : B -> B; x : A tack f space (x space x) : B $
  由定型规则 #rule-name("App")，这个目标由以下两个子目标得出：
  $ f : B -> B; x : A tack f : B -> B #h(3em) "以及" #h(3em) f : B -> B; x : A tack x space x : B $
  第一个子目标由定型规则 #rule-name("Var") 得出。第二个由问题 6 和一个弱化引理得出。
]

#sol(8)[
  由 $fix$ 的定义，目标是：
  $ tack lambda f. Y(f) : (B -> B) -> B $
  由定型规则 #rule-name("Abs")，这个目标化为：
  $ f : B -> B tack Y(f) : B $
  由 $Y(f)$ 的定义，这个目标也可以写作：
  $ f : B -> B tack C(f) space C(f) : B $
  由问题 7，我们有 $f : B -> B tack C(f) : A -> B$ #h(0.3em) $bold((1))$，其中 $A$ 是满足 $A = A -> B$ 的（唯一）类型。此外，由于这个方程成立，定型判断 (1) 也可以写成 $f : B -> B tack C(f) : A$ #h(0.3em) $bold((2))$ 的形式。对判断 (1) 和 (2) 应用定型规则 #rule-name("App")，我们就得到目标。
]

#sol(9)[
  令 $A$ 表示满足 $A = A -> A$ 的（唯一的）树。它是一棵无穷树，其中每个节点都是标签为 $->$ 的二元节点。这棵树中的每条分支都是无穷的，没有任何分支到达标签为 $star$ 或 $later$ 的节点。因此，这个类型不是良构的。

  #align(center, box(width: 3.2cm, height: 2.6cm, {
    tline(1.6, 0.25, 0.8, 0.95); tline(1.6, 0.25, 2.4, 0.95)
    tline(0.8, 1.25, 0.4, 1.95); tline(0.8, 1.25, 1.2, 1.95)
    tline(2.4, 1.25, 2.0, 1.95); tline(2.4, 1.25, 2.8, 1.95)
    tnode(1.6, 0.0, $->$); tnode(0.8, 1.1, $->$); tnode(2.4, 1.1, $->$)
    tnode(0.4, 2.2, $dots$); tnode(1.2, 2.2, $dots$); tnode(2.0, 2.2, $dots$); tnode(2.8, 2.2, $dots$)
  }))

  作为另外两个例子，由方程 $A = A -> star$ 和 $A = star -> A$ 刻画的类型也都不是良构的。它们的一些分支是有穷的，结束于标签为 $star$ 的节点，但它们每一个都有一条永远到达不了标签为 $star$ 或 $later$ 的节点的无穷分支。

  #align(center, stack(dir: ltr, spacing: 2em,
    box(width: 2.4cm, height: 2.6cm, {
      tline(1.5, 0.25, 1.0, 0.95); tline(1.5, 0.25, 2.0, 0.95)
      tline(1.0, 1.25, 0.5, 1.95); tline(1.0, 1.25, 1.5, 1.95)
      tnode(1.5, 0.0, $->$); tnode(1.0, 1.1, $->$); tnode(2.0, 1.1, $star$)
      tnode(0.5, 2.2, $dots$); tnode(1.5, 2.2, $star$)
    }),
    box(width: 2.4cm, height: 2.6cm, {
      tline(0.9, 0.25, 0.4, 0.95); tline(0.9, 0.25, 1.4, 0.95)
      tline(1.4, 1.25, 0.9, 1.95); tline(1.4, 1.25, 1.9, 1.95)
      tnode(0.9, 0.0, $->$); tnode(0.4, 1.1, $star$); tnode(1.4, 1.1, $->$)
      tnode(0.9, 2.2, $star$); tnode(1.9, 2.2, $dots$)
    })))
]

#sol(10)[
  令 $F$ 表示类型上下文 $later ([thin] -> B)$。这个类型上下文非空，所以方程 $X = F[X]$ 是收缩的。因此，存在一个（唯一的）前类型 $A$，使得 $A = F[A]$ 成立。这个方程也可以写作 $A = later (A -> B)$。

  前类型 $A$ 有两种画法，如下图所示。左图中的省略号 $dots$ 表示 $A$ 本身的一个副本；右图则用一条指回根节点的反向边代替了省略号。

  #align(center, box(width: 2.4cm, height: 3.6cm, {
    tline(1.2, 0.25, 1.2, 1.05)
    tline(1.2, 1.35, 0.7, 2.05); tline(1.2, 1.35, 1.7, 2.05)
    tnode(1.2, 0.0, $later$); tnode(1.2, 1.2, $->$)
    tnode(0.7, 2.3, $dots$); tnode(1.7, 2.3, $B$)
  }) + h(2cm) + box(width: 2.4cm, height: 3.6cm, {
    tline(1.2, 0.25, 1.2, 1.05)
    tline(1.2, 1.35, 0.8, 2.15); tline(1.2, 1.35, 1.7, 2.05)
    place(top + left, curve(stroke: 0.5pt,
      curve.move((0.8cm, 2.15cm)),
      curve.cubic((0.3cm, 3.0cm), (0.0cm, -0.2cm), (1.0cm, 0.0cm))))
    tnode(1.2, 0.0, $later$); tnode(1.2, 1.2, $->$)
    tnode(1.7, 2.3, $B$)
  }))

  剩下要论证 $A$ 不只是一个前类型，而且是一个类型。即我们必须检查 $A$ 是良构的。

  为了证明 $A$ 是良构的，我们必须证明：从 $A$ 内部的任意节点出发，沿任意分支下降，最终都必定到达一个标签为 $star$ 或 $later$ 的节点。看上面的右图，显然这是对的：从任何地方出发，要么沿反向边到达带标签 $later$ 的根节点，要么下降进入 $B$，而由于 $B$ 本身是良构的，最终必定到达一个标签为 $star$ 或 $later$ 的节点。
]

#sol(11)[
  由定型规则 #rule-name("Var")，我们有 $x : A tack x : A$ #h(0.3em) $bold((3))$。按照方程 $A = later (A -> B)$，判断 (3) 也可以写作 $x : A tack x : later (A -> B)$，由 #rule-name("Sub") 和 #rule-name("LaterArrow")，它蕴涵 $x : A tack x : later A -> later B$ #h(0.3em) $bold((4))$。此外，由 #rule-name("Sub") 和 #rule-name("LaterIntro")，判断 (3) 还蕴涵 $x : A tack x : later A$ #h(0.3em) $bold((5))$。对判断 (4) 和 (5) 应用定型规则 #rule-name("App")，得到 $x : A tack x space x : later B$。
]

#sol(12)[
  目标是：
  $ f : later B -> B tack C(f) : A -> B $
  由 $C(f)$ 的定义，这个目标可以写作：
  $ f : later B -> B tack lambda x. f space (x space x) : A -> B $
  由定型规则 #rule-name("Abs")，目标可以化为：
  $ f : later B -> B; x : A tack f space (x space x) : B $
  由定型规则 #rule-name("App")，这个目标由以下两个子目标得出：
  $ f : later B -> B; x : A tack f : later B -> B #h(3em) "以及" #h(3em) f : later B -> B; x : A tack x space x : later B $
  第一个子目标由定型规则 #rule-name("Var") 得出。第二个由问题 11 得出（在弱化的意义下）。
]

#sol(13)[
  目标是：
  $ tack fix : (later B -> B) -> B $
  由 $fix$ 的定义，这个目标可以写作：
  $ tack lambda f. Y(f) : (later B -> B) -> B $
  由定型规则 #rule-name("Abs")，这个目标化为：
  $ f : later B -> B tack Y(f) : B $
  由 $Y(f)$ 的定义，这个目标也可以写作：
  $ f : later B -> B tack C(f) space C(f) : B $
  由问题 10，存在一个（唯一的）类型 $A$，使得方程 $A = later (A -> B)$ 成立。由问题 12，我们有 $f : later B -> B tack C(f) : A -> B$ #h(0.3em) $bold((6))$。由子类型规则 #rule-name("LaterIntro")，我们有 $A -> B <= later (A -> B)$，即 $A -> B <= A$。于是，由 #rule-name("Sub")，判断 (6) 蕴涵 $f : later B -> B tack C(f) : A$ #h(0.3em) $bold((7))$。对判断 (6) 和 (7) 应用定型规则 #rule-name("App")，我们就得到目标。
]

#sol(14)[
  这是一个棘手的问题；事实上，出题人最初写了一个错误的答案。正确的答案是：项 $(fix space (lambda x. x))$ 是良类型的。事实上，我们已经证明，_对每个类型 $B$_，$fix$ 具有类型 $(later B -> B) -> B$。所以，要使 $(fix space (lambda x. x))$ 是良类型的，只需_存在一个类型 $B$_，使得恒等函数具有类型 $later B -> B$。一个合适的类型 $B$ 是收缩方程 $X = later X$ 的唯一解。事实上，对这样选择的 $B$，我们有 $B = later B$，所以恒等函数具有类型 $later B -> B$。

  项 $fix space (lambda x. x)$ 发散。_如果施加每个类型都必须有一条有穷最右分支的限制_，那么利用第 4.3 节定义的逻辑关系，可以证明每个良类型的项都有头正规形（因此不发散）。因此，在每个类型都必须有一条有穷最右分支的限制下，$fix space (lambda x. x)$ 不可能是良类型的。当然，由方程 $B = later B$ 刻画的类型 $B$ 不满足这一限制。
]

#sol(15)[
  在普通的、带子类型但没有“later”类型构造子的简单类型 $lambda$ 演算中，子类型关系 $T -> U <= T' -> U'$ 蕴涵 $T' <= T$ 且 $U <= U'$。然而在这里，这个蕴涵不成立：作为反例，$T -> U <= later T -> later U$ 成立（它由规则 #rule-name("LaterIntro") 和 #rule-name("LaterArrow") 得出），但 $later T <= T$ 不成立。这就是一个反例。

  更一般地，我们可以给出一族反例：通过迭代 #rule-name("LaterIntro") 和 #rule-name("LaterArrow")，对每个自然数 $n$，我们有 $T -> U <= later^n (T -> U) <= later^n T -> later^n U$。

  因此，子类型反演引理的一个合理陈述如下（写成推导规则的形式）：
  #rules(rule($T -> U <= T' -> U'$, $exists n. quad T' <= later^n T and later^n U <= U'$))
  这个引理确实成立，但证明无法在此给出，因为子类型关系的定义没有提供。（我们只提供了子类型关系所满足的六条性质。）
]

#sol(16)[
  按关系 $rb$ 的定义，目标可以表述如下：设 $Gamma tack (lambda x. t_1) space t_2 : U'$ #h(0.3em) $bold((8))$，证明 $Gamma tack [t_2 slash x] t_1 : U'$。（我们把 $T$ 改名为 $U'$。）我们对定型判断 (8) 的推导进行归纳来证明这个命题。这个判断只能通过规则 #rule-name("Sub") 或 #rule-name("App") 得到，所以只需考虑这两种情形。

  _情形_ #rule-name("Sub")。这种情形是平凡的；只需应用归纳假设，再应用 #rule-name("Sub")。

  _情形_ #rule-name("App")。对某个类型 $T'$，#rule-name("App") 的前提必定是 $Gamma tack lambda x. t_1 : T' -> U'$ #h(0.3em) $bold((9))$ 和 $Gamma tack t_2 : T'$ #h(0.3em) $bold((10))$。判断 (9) 必定由 #rule-name("Abs") 以及零个、一个或多个 #rule-name("Sub") 实例得出。由于子类型是自反和传递的，我们实际上可以假定恰好使用了一个 #rule-name("Sub") 实例。于是，对某些类型 $T$ 和 $U$，我们必定有 $T -> U <= T' -> U'$ #h(0.3em) $bold((11))$ 以及 $Gamma; x : T tack t_1 : U$ #h(0.3em) $bold((12))$。

  对子类型关系 (11) 应用子类型反演引理（问题 15），我们发现对某个自然数 $n$，子类型判断 $T' <= later^n T$ #h(0.3em) $bold((13))$ 和 $later^n U <= U'$ #h(0.3em) $bold((14))$ 成立。

  对判断 (10) 和 (13) 应用 #rule-name("Sub")，得到 $Gamma tack t_2 : later^n T$ #h(0.3em) $bold((15))$。

  然后，由 $Gamma; x : T tack t_1 : U$ (12)，我们需要得到 $Gamma; x : later^n T tack t_1 : later^n U$ #h(0.3em) $bold((16))$。这需要一个辅助引理，可以陈述如下：“$Gamma_1; Gamma_2 tack t : T$ 蕴涵 $Gamma_1; later Gamma_2 tack t : later T$”。

  对判断 (16) 和 (14) 应用 #rule-name("Sub")，得到 $Gamma; x : later^n T tack t_1 : U'$ #h(0.3em) $bold((17))$。

  对判断 (17) 和 (15) 应用一个标准的“以项代换变量”引理（另一个辅助引理），得到 $Gamma tack [t_2 slash x] t_1 : U'$。这就是我们的目标。
]

#sol(17)[
  首先我们注意到，所需的序不能只基于自然数 $n$，因为某些递归调用并不导致 $n$ 减小。（性质 4 中的两次调用就是这种情况，其中 $i$ 可以是 $n + 1$。）

  我们还注意到，所需的序也不能基于类型 $T$ 的朴素的“大小”概念。类型不是归纳的对象：它是一棵可能无穷的树。类型 $U$ 和 $V$ 在任何意义上都不比类型 $U -> V$“更小”。

  最后我们注意到，所需的序不能基于项 $t$，因为这个项的大小在性质 3 中不减小，在性质 4 中实际上还增大了。

  一个合适的序可以基于序对 $(n, T)$ 来定义。（中间的分量，即项 $t$，可以忽略。）事实上，关于这个序的定义，并没有选择的余地。必须考虑的序由以下规则生成：
  #rules(
    $(n + 1, later T) > (n, T)$,
    rule($n + 1 >= i$, $(n + 1, U -> V) > (i, U)$),
    rule($n + 1 >= i$, $(n + 1, U -> V) > (i, V)$),
  )
  这些规则是通过检查性质 3 和 4 中的递归调用机械地得到的。第一条规则是性质 3 中的递归调用递减所必需的；后两条规则是性质 4 中的递归调用递减所必需的。

  现在，剩下要检查这个序是良基的，即它不允许无穷下降链 $(n, T) > dots > dots$。用反证法，设存在这样一条无穷链。显然，这条链不可能无穷多次经过一个“later”构造子，因为每经过一个“later”构造子，整数下标就减小。因此，这条链最终必定不再使用第一条规则，而只使用后两条规则。这意味着类型 $T$ 中存在一条每个节点都是“箭头”节点的无穷分支。但这是不可能的：这与类型 $T$ 必须是良构的这一事实矛盾。事实上，良构性保证了每条分支最终都到达一个标签为 $star$ 或 $later$ 的节点。

  因此，类型的良构性是这个序良基的必要条件，因而是性质 1–4 构成一个正确的递归定义的必要条件。
]

#sol(18)[
  把性质 1–4 看作一个归纳定义，意味着把判断 $semtk(n) t : T$ 定义为满足性质 1–4 的_最小_关系。然而，“满足性质 1–4 的关系”的集合 $S$ 是否非空、是否对交封闭，并不清楚。所以，并不清楚它是否有最小的元素。

  问题的根源在于，语义定型判断出现在性质 4 中的一个_负_位置上，即“$semtk(i) u : U$ 蕴涵 $dots$”。在 Coq 中，试图用 `Inductive` 关键字定义语义定型判断，会因为这个负出现而被拒绝。

  如果没有这样的负出现，集合 $S$ 就会是非空的（它包含处处为真的关系），并且对交封闭，所以它确实会有一个最小的元素。
]
