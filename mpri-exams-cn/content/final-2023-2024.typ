#import "../exam.typ": *

#let Fw = $sans("F")^omega$
#let fst = math.sans("fst")
#let snd = math.sans("snd")
#let unit = math.sans("unit")
#let dfn = math.class("relation", sym.eq.delta)
#let map(f) = $italic("map")_#f$
#let fold(f) = $italic("fold")_#f$
#let Unit = math.sans("Unit")
#let Id = math.sans("Id")
#let Prod = math.sans("Prod")
#let IsMonoid = math.italic("IsMonoid")
#let IsApp = math.italic("IsApplicative")
#let tint = math.italic("int")
#let List = math.italic("List")
#let card = math.italic("card")
#let ps(f) = $italic("prefix-sum")_#f$
#let klet = math.sans("let")
#let kin = math.sans("in")
#let kmatch = math.sans("match")
#let kwith = math.sans("with")
#let ap = math.class("binary", "⊛")
#let mo = math.class("binary", sym.dot.c)

#exam([前缀和电路],
  kind: [MPRI 2-4 期末考试],
  date: [2024 年 3 月 6 日],
  duration: [2 小时 45 分],
  intro: [*答案的评判依据是其正确性、清晰、简洁和精确的程度。虽然题目用英文写成，但允许用法文或英文作答。如果法文是你的母语，建议用法文作答。*])

在整个考试中，我们将用纯的 $Fw$ 写程序，其项、类型和 kind 由以下语法类别规定：
#grid(columns: 2, column-gutter: 3em,
  $
    t, u & ::= && quad "（项）" \
    & #h(0.6em) | #h(0.6em) x && quad "（项变量）" \
    & #h(0.6em) | #h(0.6em) lambda x. t && quad "（项函数）" \
    & #h(0.6em) | #h(0.6em) t space u && quad "（项应用）" \
    & #h(0.6em) | #h(0.6em) (t, u) && quad "（序对）" \
    & #h(0.6em) | #h(0.6em) fst t | snd t && quad "（第一、第二投影）" \
    & #h(0.6em) | #h(0.6em) () && quad "（单位元素）"
  $,
  $
    tau, sigma & ::= && quad "（类型）" \
    & #h(0.6em) | #h(0.6em) alpha && quad "（类型变量）" \
    & #h(0.6em) | #h(0.6em) tau -> sigma && quad "（函数类型）" \
    & #h(0.6em) | #h(0.6em) tau * sigma && quad "（积类型）" \
    & #h(0.6em) | #h(0.6em) unit && quad "（单位类型）" \
    & #h(0.6em) | #h(0.6em) forall alpha :: kappa. tau && quad "（全称量化）" \
    & #h(0.6em) | #h(0.6em) lambda alpha. tau && quad "（类型函数）" \
    & #h(0.6em) | #h(0.6em) tau space sigma && quad "（类型应用）" \
    kappa, mu & ::= && quad "（kind）" \
    & #h(0.6em) | #h(0.6em) star && quad "（所有类型的 kind）" \
    & #h(0.6em) | #h(0.6em) kappa => mu && quad "（函数 kind）"
  $)
它们服从通常的类型系统和归约语义。注意，为了减轻记号负担，项的语法中类型抽象和类型实例化保持隐式。

由于 $Fw$ 是强正规化的，它具有强 Church–Rosser 性质：每个归约序列都通向一个正规形，并且正规形是唯一的。实际上，这意味着我们可以合法地用等式推理（可以在任意上下文中用相等的东西替换相等的东西），而不必担心效应或发散。

== 代数结构

回顾一下，如果一个类型构造子 $F : star => star$ 配备了一个类型为 $forall alpha space beta :: star. (alpha -> beta) -> F space alpha -> F space beta$ 的作用 $map(F)$，并满足如下函子律，就说它是一个*函子*（functor）：

#rule-name("Map-Id")：对所有类型 $tau$ 和所有类型为 $F space tau$ 的项 $t$，我们有 $map(F) space (lambda x. x) space t = t$。

#rule-name("Map-Compose")：对所有类型 $tau, sigma, nu$，所有类型为 $F space tau$ 的项 $t$，类型为 $tau -> sigma$ 的 $f$ 和类型为 $sigma -> nu$ 的 $g$，我们有 $map(F) space g space (map(F) space f space t) = map(F) space (lambda x. g space (f space x)) space t$。

#question[
  设 $(F, map(F))$ 是一个函子。

  实现一个类型为
  $ forall alpha space beta :: star. F space (alpha * beta) -> F space alpha * F space beta $
  的程序。

  #answer[
    除了实现一个推广的“拆分”操作之外，没有太多选择：
    $ italic("split")_F dfn lambda x. (map(F) space fst space x, map(F) space snd space x) $
  ]
]

我们定义类型层的常函数和恒等函数：
$
  Unit & :: star -> star & #h(4em) Id & :: star -> star \
  Unit & dfn lambda alpha. unit & #h(4em) Id & dfn lambda alpha. alpha
$
两个类型构造子都是函子，_即_我们有
$
  map(Unit) & : forall alpha space beta :: star. (alpha -> beta) -> Unit space alpha -> Unit space beta \
  map(Unit) & dfn lambda f. lambda (). () \
  \
  map(Id) & : forall alpha space beta :: star. (alpha -> beta) -> Id space alpha -> Id space beta \
  map(Id) & dfn lambda f. lambda x. f space x
$
对于 $map(Unit)$，函子律很容易验证（因为它实际上不依赖于函数）。定义 $map(Id)$ 满足 #rule-name("Map-Id")，因为对任意函数 $f : alpha -> beta$ 和任意项 $t : Id space alpha$，我们有：
$
  & map(Id) space (lambda x. x) space t \
  = & (lambda x. x) space t && quad "（由 " map(Id) " 的定义）" \
  = & t && quad "（由归约）" \
  & "（证毕。）"
$
并且它满足 #rule-name("Map-Compose")，因为对任意一对函数 $f : alpha -> beta$、$g : beta -> gamma$ 和任意项 $t : Id space alpha$，我们有：
$
  & map(Id) space g space (map(Id) space f space t) \
  = & g space (map(Id) space f space t) && quad "（由 " map(Id) " 的定义）" \
  = & g space (f space t) && quad "（由 " map(Id) " 的定义）" \
  = & (lambda x. g space (f space x)) space t && quad "（由归约）" \
  = & map(Id) space (lambda x. g space (f space x)) space t && quad "（由 " map(Id) " 的定义）" \
  & "（证毕。）"
$

设 $F, G :: star => star$ 是两个函子。我们定义它们的积为
$
  Prod space F space G & :: star -> star \
  Prod space F space G & dfn lambda alpha. (F space alpha) * (G space alpha)
$

#question[
  通过实现 $Prod space F space G$ 的函子作用并证明它满足函子律，证明 $Prod space F space G$ 是一个函子。

  _提示：写代码示例时，可以随意使用 let 绑定形式 $klet x = t kin u$，它表示 $(lambda x. u) space t$。_

  #answer[
    我们有
    $ map(Prod space F space G) dfn lambda f. lambda (x, y). (map(F) space f space x, map(G) space f space y) $
    它满足 #rule-name("Map-Id")：
    $
      & map(Prod space F space G) space (lambda x. x) space (t, u) \
      & #h(2em) "（" map(Prod space F space G) " 的定义）" \
      = & (map(F) space (lambda x. x) space t, map(G) space (lambda x. x) space u) \
      & #h(2em) "（对 " F " 和 " G " 应用 Map-Id）" \
      = & (t, u)
    $
    它满足 #rule-name("Map-Compose")：
    $
      & map(Prod space F space G) space (f compose g) space (t, u) \
      & #h(2em) "（" map(Prod space F space G) " 的定义）" \
      = & (map(F) space (f compose g) space t, map(G) space (f compose g) space u) \
      & #h(2em) "（对 " F " 和 " G " 应用 Map-Compose）" \
      = & (map(F) space f space (map(F) space g space t), map(G) space f space (map(G) space g space u)) \
      & #h(2em) "（" map(Prod space F space G) " 的定义）" \
      = & map(Prod space F space G) space f space (map(Prod space F space G) space g space (t, u))
    $
  ]
]

回顾一下，配备了二元运算 $mo : M -> M -> M$ 和零元运算 $epsilon.alt : M$#footnote[译注　原卷误作“一元运算”（unary operation）。] 的类型 $M$，如果满足以下性质，就是一个*幺半群*（monoid）：

#rule-name("Left-Identity")：对所有 $m : M$，我们有 $epsilon.alt mo m = m$。

#rule-name("Right-Identity")：对所有 $m : M$，我们有 $m mo epsilon.alt = m$。

#rule-name("Compose-Associative")：对所有 $m, n, o : M$，我们有
$ m mo (n mo o) = (m mo n) mo o $

在程序中，我们把两个幺半群运算打包成一个字典：
$
  IsMonoid & :: star => star \
  IsMonoid & dfn lambda M. (M -> M -> M) * M
$
下文中，我们假定存在一个整数数据类型，写作 $tint$。特别地，$(tint, +, 0)$ 构成一个幺半群。

如果一个函子 $F$ 支持一个类型为
$ forall M :: star. IsMonoid space M -> F space M -> M $
的操作 $fold(F)$，就说它是*可折叠的*（foldable）。

给定一个可折叠函子 $F$，我们定义
$
  card & : forall alpha :: star. F space alpha -> tint \
  card & dfn lambda t. fold(F) space (+, 0) space (map(F) space (lambda \_. 1) space t)
$
这个程序先按函子的方式把一个 $F space alpha$ 变为一个 $F space tint$，其中每个类型为 $alpha$ 的元素都被替换为整数“1”。然后，利用可折叠实例把这些数在整个结构上加起来。实际上，$F space alpha$ 被理解为一个存放类型为 $alpha$ 的元素的数据容器，而函数 $card$ 计算容器中元素的个数。

#question[
  设 $F, G$ 是两个可折叠函子。
  + 为类型构造子 $Unit$ 给出操作 $fold(Unit)$ 的一个实现，使得 $card space () = 0$。
  + 为类型构造子 $Id$ 给出操作 $fold(Id)$ 的一个实现，使得对任意项 $t : tau$，我们有 $card space t = 1$。
  + 为类型构造子 $Prod space F space G$ 给出操作 $fold(Prod space F space G)$ 的一个实现，使得对任意项 $t : F space tau$ 和 $u : G space tau$，我们有
    $ card space (t, u) = card space t + card space u $

  #answer[
    $
      fold(Unit) & : forall M :: star. IsMonoid space M -> Unit space M -> M \
      fold(Unit) & dfn lambda (mo, epsilon.alt) space (). space epsilon.alt \
      \
      fold(Id) & : forall M :: star. IsMonoid space M -> Id space M -> M \
      fold(Id) & dfn lambda (mo, epsilon.alt) space m. space m \
      \
      fold(Prod space F space G) & : forall M :: star. IsMonoid space M -> Prod space F space G space M -> M \
      fold(Prod space F space G) & dfn lambda (mo, epsilon.alt) space (m s, n s). space fold(F) space (mo, epsilon.alt) space m s mo fold(G) space (mo, epsilon.alt) space n s
    $
  ]
]

给定一个可折叠函子 $F$，我们把它的*基数*（cardinality）$|F|$ 定义为这样的整数 $s$（如果存在的话）：对所有类型 $tau$ 和所有项 $t : F space tau$，我们有 $card space t = s$。实际上，$|F|$ 有定义当且仅当函子 $F$ 表示一个大小静态已知的数据容器。例如，我们有 $|Unit| = 0$ 和 $|Id| = 1$。类似地，假定 $F$ 和 $G$ 的基数有定义，我们有 $|Prod space F space G| = |F| + |G|$。

== 顺序前缀和

下文中，我们假定存在一个列表数据类型，写作 $List :: star => star$。我们遵循 OCaml 关于其构造子和模式匹配构造的标准记号。为了照顾终止性，我们仍然只限于结构递归的定义。众所周知，$List$ 是一个函子。

#question[
  为类型构造子 $List$ 给出操作 $fold(List)$ 的一个实现。

  #answer[
    $
      fold(List) & : forall M :: star. IsMonoid space M -> List space M -> M \
      fold(List) & dfn lambda (mo, epsilon.alt) space x. space kmatch x kwith cases([thin] . & epsilon.alt, x :: y. & x mo fold(List) space (mo, epsilon.alt) space y)
    $
  ]
]

#question[
  $List$ 的基数 $|List|$ 有定义吗？如果有，它的值是多少？

  #answer[
    没有定义，因为列表没有静态已知的大小。
  ]
]

前缀和的非形式规约如下：给定由幺半群 $(M, mo, epsilon.alt)$ 的 $n$ 个元素组成的输入 $[m_0, m_1, dots, m_(n-1)]$#footnote[译注　原卷把输入写成 $[m_0, m_1, dots, m_n]$（实为 $n + 1$ 个元素），输出列表写到 $m'_n$，总和中也多乘了一项 $m_n$。这里按问题 6 的示例改为 $n$ 个输入、$n$ 个前缀，再单独给出总和。]，前缀和操作计算 $n + 1$ 个输出元素 $([m'_0, m'_1, dots, m'_(n-1)], m'_(o u t))$，定义为
$
  m'_0 & = epsilon.alt \
  m'_1 & = epsilon.alt mo m_0 \
  m'_2 & = epsilon.alt mo m_0 mo m_1 \
  & dots \
  m'_(n-1) & = epsilon.alt mo m_0 mo m_1 dots mo m_(n-2) \
  m'_(o u t) & = epsilon.alt mo m_0 mo m_1 dots mo m_(n-2) mo m_(n-1)
$
前缀和有非常广泛的应用，例如多项式求值、排序、词法分析、正则表达式搜索_等等_。高效地并行化这一计算的能力，已经在并行算法领域引出了大量研究，其目标既包括硬件平台，也包括软件（GPU、集群）平台。在这一节中，我们关注一个纯粹顺序的实现。

我们用一个类型为
$ forall M :: star. IsMonoid space M -> List space M -> List space M * M $
的函数 $ps(List)$ 为这个操作建模，其中结果的第二个分量对应于特殊的元素 $m'_(o u t)$。

#question[
  设 $(M, mo, epsilon.alt)$ 是一个幺半群，$m, n, o$ 是这个幺半群的元素。

  按照上面对前缀和的描述，用幺半群元素 $m$、$n$、$o$，幺半群复合 $mo$ 和幺半群单位元 $epsilon.alt$ 表示以下各式的结果：
  + $ps(List) space (mo, epsilon.alt) space [thin]$
  + $ps(List) space (mo, epsilon.alt) space [m]$
  + $ps(List) space (mo, epsilon.alt) space [m; n; o]$

  #answer[
    + $ps(List) space (mo, epsilon.alt) space [thin] = ([thin], epsilon.alt)$
    + $ps(List) space (mo, epsilon.alt) space [m] = ([epsilon.alt], epsilon.alt mo m)$
    + $ps(List) space (mo, epsilon.alt) space [m; n; o] = ([epsilon.alt; epsilon.alt mo m; epsilon.alt mo m mo n], epsilon.alt mo m mo n mo o)$
  ]
]

== 代数插曲

如果函子 $T :: star => star$ 支持操作 $sans("pure")$ 和二元操作 $ap$，其类型分别是
$
  sans("pure") & : forall alpha :: star. alpha -> T space alpha \
  ap & : forall alpha space beta :: star. T space (alpha -> beta) -> T space alpha -> T space beta
$
并且满足课上介绍的定律，就称它为*应用函子*。本试卷用不到这些定律。我们把这两个操作封装成一个字典：
$
  IsApp & :: (star => star) => star \
  IsApp & dfn lambda T. (forall alpha :: star. alpha -> T space alpha)
         * (forall alpha space beta :: star. T space (alpha -> beta) -> T space alpha -> T space beta)
$

最后，如果一个可折叠函子 $F$ 支持一个类型为
$ forall T :: star => star. forall alpha space beta :: star. IsApp space T -> (alpha -> T space beta) -> F space alpha -> T space (F space beta) $
的操作 $italic("traverse")_F$，就说它是*可遍历的*（traversable），下文中我们把这个类型简写为 $italic("IsTraversable") space F$。

#question[
  我们断言可遍历函子提供了一种通用的累积映射概念。给定一个函数 $alpha -> gamma -> beta * gamma$，它模拟这样一个计算：接受类型为 $alpha$ 的输入，产生类型为 $beta$ 的输出，并维护类型为 $gamma$ 的局部状态。累积映射把类型为 $F space alpha$ 的值变为类型为 $F space beta$ 的输出，连同计算的最终状态（类型为 $gamma$）。#footnote[译注　原卷这两处文字互换了 $beta$ 和 $gamma$。这里按下方类型签名订正。]

  具体地说，这相当于如下的试探性定义：
  $
    italic("map-accum") & : forall alpha space beta space gamma :: star. forall F :: star => star. \
    & #h(2em) italic("IsTraversable") space F -> (alpha -> gamma -> beta * gamma) -> gamma -> F space alpha -> F space beta * gamma \
    italic("map-accum") & dfn lambda space italic("traverse")_F space f space x space a s. space italic("traverse")_F space ? space f space a s space x
  $
  其中在本应实例化支持这一计算的应用函子的地方，放了一个问号。指出这个计算中使用的函子，并定义它的应用函子结构。

  #answer[
    这个函子是 $italic("State")_gamma dfn lambda beta. gamma -> beta * gamma$，#footnote[译注　原卷此处将项级函数类型的箭头印成了 $=>$。]它对应于状态单子，因而更是一个应用函子。
  ]
]

== 并行前缀和

由于基于 $List$ 数据结构，第 2 节中探讨的实现本质上是顺序的。下文中，我们考察其他的数据结构选择。

从建模的角度看，挑战在于恰当地表达 $n$ 个元素的集合这一概念。从编程的角度看，挑战在于使并行计算成为可能，因为前缀和的定义既有大量冗余（来自逐项累加的幺半群和），又有并行化的机会（来自幺半群复合的结合性）。

为了处理这两个方面，我们借助可遍历函子来为元素的集合建模。如果一个可遍历函子 $F$ 支持一个类型为
$ forall M :: star. IsMonoid space M -> F space M -> F space M * M $
的操作 $ps(F)$，使得对任意幺半群 $(M, mo, epsilon.alt)$ 和类型为 $F space M$ 的项 $t$，我们有
$
  & ps(F) space (mo, epsilon.alt) space t \
  = & italic("map-accum") space (\_ : italic("IsTraversable") space F) space (lambda x space italic("acc"). (italic("acc"), italic("acc") mo x)) space epsilon.alt space t
$
就说它*允许前缀和*（admits a prefix sum）。

注意，这个规约在计算上仍然与第 2 节中研究的规约一样低效：它是严格顺序的，并且高度冗余。

给定一个基数为 $n$ 的函子 $F$，它的前缀和可以理解为一个电路，它把 $n$ 条输入线（$F space M$ 的元素）变为 $n + 1$ 条输出线（$F space M * M$ 的元素），其门只由 $mo$ 运算构成（两个输入，一个输出）。并行前缀和的效率用两个量来衡量：*工作量*（work），即所用 $mo$ 门的总数；以及计算的*深度*（depth），即从某个输入到某个输出的路径上 $mo$ 门的最大数目。设计前缀和计算，就是在并行性（目标是降低深度）与重复工作之间权衡。

#question[
  设 $F, G$ 是两个可遍历函子，分别配备了前缀和操作 $ps(F)$ 和 $ps(G)$。
  + 证明函子 $Unit$ 支持前缀和操作。你的实现的工作量（记作 $"work"(Unit)$）和深度（记作 $"depth"(Unit)$）是多少？
  + 证明函子 $Id$ 支持前缀和操作。你的实现的工作量（记作 $"work"(Id)$）和深度（记作 $"depth"(Id)$）是多少？
  + 证明积函子 $Prod space F space G$ 支持前缀和操作。用 $"work"(F)$、$"work"(G)$、$"depth"(F)$、$"depth"(G)$、$|F|$ 和 $|G|$ 表示你的实现的工作量（记作 $"work"(Prod space F space G)$）和深度（记作 $"depth"(Prod space F space G)$）。

  _提示：用图来表示，对应于 $Prod space Id space Unit$（左）、$Prod space Unit space Id$（中）和 $Prod space Id space Id$（右）的前缀和的电路如下：_

  #align(center, image("../figs/final-2023-2024-circuits.png", width: 95%))

  #answer[
    我们有：
    $
      ps(Unit) & : forall M :: star. IsMonoid space M -> unit -> unit * M \
      ps(Unit) & dfn lambda (mo, epsilon.alt) space (). space ((), epsilon.alt)
    $
    因此：
    $ "work"(Unit) = 0 #h(4em) "depth"(Unit) = 0 $
    我们有：
    $
      ps(Id) & : forall M :: star. IsMonoid space M -> M -> M * M \
      ps(Id) & dfn lambda (mo, epsilon.alt) space x. space (epsilon.alt, x)
    $
    因此：
    $ "work"(Id) = 0 #h(4em) "depth"(Id) = 0 $
    我们有：
    $
      ps(Prod space F space G) & : forall M :: star. IsMonoid space M -> F space M * G space M -> (F space M * G space M) * M \
      ps(Prod space F space G) & dfn lambda (mo, epsilon.alt) space (f a, g a). \
      & #h(2em) klet (f a', x) = ps(F) space \_ space f a kin \
      & #h(2em) klet (g a', y) = ps(G) space \_ space g a kin \
      & #h(2em) ((f a', map(G) space (x mo) space g a'), x mo y)
    $
    因此：
    $
      "work"(Prod space F space G) & = 1 + "work"(F) + "work"(G) + |G| \
      "depth"(Prod space F space G) & = 1 + max("depth"(F), "depth"(G))
    $
  ]
]

我们假设存在两族类型构造子 $(italic("LVec")_s)_(s in NN)$ 和 $(italic("RVec")_s)_(s in NN)$，它们由以下等式刻画：
$
  italic("LVec")_0 & = Unit & #h(4em) italic("RVec")_0 & = Unit \
  italic("LVec")_(n+1) & = Prod space italic("LVec")_n space Id & #h(4em) italic("RVec")_(n+1) & = Prod space Id space italic("RVec")_n
$
类型构造子 $italic("LVec")_s$ 为长度为 $s$ 的左嵌套向量建模（_即_对任意 $s in NN$，$|italic("LVec")_s| = s$），而类型构造子 $italic("RVec")_s$ 为长度为 $s$ 的右嵌套向量建模（_即_对任意 $s in NN$，$|italic("RVec")_s| = s$）。从 0 到 2 的整数序列被编码为：
$
  ((((), 2), 1), 0) & : italic("LVec")_3 space tint \
  (0, (1, (2, ()))) & : italic("RVec")_3 space tint
$
由前面的结果，我们立即得到：对任意 $s in NN$，$italic("LVec")_s$ 和 $italic("RVec")_s$ 都是支持前缀和操作的函子。

#question[
  在这一题中，我们考虑由 3 个元素的左嵌套向量 $italic("LVec")_3$ 和右嵌套向量 $italic("RVec")_3$ 导出的前缀和。画出相应的电路，它们把 3 条输入线变为 $3 + 1$ 条输出线。
]

#question[
  用关于 $s$ 的渐近项，分别表示 $italic("LVec")_s$ 和 $italic("RVec")_s$ 上前缀和的工作量——记作 $"work"(italic("LVec")_s)$、$"work"(italic("RVec")_s)$——和深度——记作 $"depth"(italic("LVec")_s)$、$"depth"(italic("RVec")_s)$。

  就绝对意义而言，哪种表示得到更高效的电路？

  #answer[
    我们有
    - $"depth"(italic("RVec")_s) = n$（精确地）
    - $"work"(italic("RVec")_s) = O(n^2)$（渐近地）
    - $"depth"(italic("LVec")_s) = n$（精确地）
    - $"work"(italic("LVec")_s) = 2 n$（精确地）
    总体而言，左嵌套向量更高效。
  ]
]

== 参数性

在这一节中，我们假设存在一个函数
$ italic("take") : forall alpha :: star. tint -> List space alpha -> List space alpha $
它从输入列表中取出给定长度的前缀；一个函数
$ italic("append") : forall alpha :: star. List space alpha -> List space alpha -> List space alpha $
它连接两个列表；以及 $italic("belowseq") : tint -> List space tint$，其中 $italic("belowseq") space k$ 计算列表 $[0; dots; k - 1]$。

在考试的余下部分，我们回到第 2 节给出的顺序实现 $ps(List)$，并且只关注它的第一个分量。因此我们定义一个简写
$
  ps(List)^0 & : forall M :: star. IsMonoid space M -> List space M -> List space M \
  ps(List)^0 & dfn lambda (mo, epsilon.alt) space x. space fst space (ps(F) space (mo, epsilon.alt) space x)
$
$ps(List)^0$ 的一个可执行规约可以用列表的可折叠性（问题 4）给出。前 $k$ 个元素的和规定为
$
  italic("fold-prefix") & : forall M :: star. IsMonoid space M -> List space M -> tint -> M \
  italic("fold-prefix") & dfn lambda (mo, epsilon.alt) space x s space k. space fold(List) space (mo, epsilon.alt) space (italic("take") space k space x s)
$
因此，对任意幺半群 $(M, mo, epsilon.alt)$ 和任意列表 $x s : List space M$，$ps(List)^0$ 的候选实现应当满足如下等式：
$
  & ps(List)^0 space (mo, epsilon.alt) space x s && #h(6em) #rule-name("Prefix0-Spec") \
  = & map(List) space (italic("fold-prefix") space (mo, epsilon.alt) space x s) space (italic("belowseq") space (italic("length") space x s))
$
以下结果出自 Mary Sheeran：

*引理 1.*　$ps(F)^0$ 的一个多态定义是正确的——_即_满足可执行规约（#rule-name("Prefix0-Spec")）——当且仅当它在如下实例上产生正确的结果：
$ ps(F)^0 space (italic("append"), [thin]) space (map(List) space (lambda x. [x]) space (italic("belowseq") space n)) #h(4em) #rule-name("Prefix0-Int") $

#question[
  用 $n$、操作 $italic("belowseq")$ 和 $map(List)$ 表示 (#rule-name("Prefix0-Int")) 的预期结果。

  _提示：用等式推理进行。_

  #answer[
    我们期望这个计算等价于
    $ map(List) space italic("belowseq") space (italic("belowseq") space n) $
  ]
]

证明引理 1 的一个关键步骤是如下观察。给定幺半群 $(M, mo, epsilon.alt)$、类型 $tau$、函数 $h : tau -> M$ 和列表 $x s : List space tau$，我们有
$
  & ps(List)^0 space (mo, epsilon.alt) space (map(List) space h space x s) && #h(4em) #rule-name("Prefix0-Map") \
  = & map(List) space (italic("collect") space h) \
  & #h(2em) (ps(List)^0 space (italic("append"), [thin]) space (map(List) space (lambda x. [x]) space x s))
$
其中 $italic("collect")$ 定义为
$
  italic("collect") & : (tau -> M) -> List space tau -> M \
  italic("collect") & dfn lambda f. lambda x s. space fold(List) space (mo, epsilon.alt) space (map(List) space f space x s)
$
由 $ps(List)^0$ 的类型的参数性解释导出的自由定理断言：对任意一对幺半群 $(M, mo, epsilon.alt)$ 和 $(N, mo, epsilon.alt)$，对任意满足
+ $f space epsilon.alt = epsilon.alt$
+ 对所有 $t, u : M$，$f space (t mo u) = (f space t) mo (f space u)$
的函数 $f : M -> N$，以及任意列表 $x s : List space M$，我们有
$ map(List) space f space (ps(List)^0 space (mo, epsilon.alt) space x s) = ps(List)^0 space (mo, epsilon.alt) space (map(List) space f space x s) $

#question[
  回顾 $ps(List)^0$ 的类型的参数性解释，并证明它蕴涵这个自由定理。
]

#question[
  用等式推理证明命题（#rule-name("Prefix0-Map")）。在这个过程中，你将需要 $fold(List)$、$map(List)$ 以及列表操作的一些一般性质：明确地陈述它们，不必证明。

  _提示：$ps(F)^0$ 的自由定理在证明中起关键作用。此外，由于这个命题是证明引理 1、进而证明命题 #rule-name("Prefix0-Spec") 的关键一步，你的证明*不*应依赖于这两条性质。_
]
