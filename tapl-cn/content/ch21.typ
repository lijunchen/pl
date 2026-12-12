#import "figures/rules.typ": rule-figure

#import "figures/drawing.typ": fit
#import "figures/trees.typ"

= 第 21 章　递归类型的元理论 <tapl-21>

第 20 章介绍了递归类型的两种表述方式：等价递归类型按定义等价于自身的展开；同构递归类型的这一等价关系则由 `fold` 和 `unfold` 项显式见证。本章建立等价递归类型检查器的理论基础。（同构递归类型实现起来则比较直接。）由于递归类型与子类型在实践中经常一起使用，我们将研究同时具备二者的系统。#footnote[本章研究带子类型（图 15-1）、积（图 11-5）和等价递归类型的简单类型演算。对应检查器为 `equirec`。]即便系统只含等价递归类型而不带子类型，也简单不了多少，因为仍须检查递归类型的等价性。

我们在第 20 章看到，可以把等价递归类型之间的子类型关系直观地理解为无穷类型上的无穷子类型推导。本章的任务是借助*余归纳*（coinduction）这一数学框架使这种直觉精确化，并在无穷树及其推导与实际子类型算法所处理的有限表示之间建立精确对应。

§21.1 先回顾归纳与余归纳定义的基本理论及其证明原理。§21.2 和 §21.3 将这一一般理论实例化到子类型上，分别定义有限类型上熟悉的归纳子类型关系及其向无穷类型的余归纳推广。§21.4 暂作旁论，考察与传递性规则有关的几个问题（如前所见，它在子类型系统中一向令人头疼）。§21.5 导出检验归纳与余归纳定义集合成员资格的简单算法，§21.6 考察更精细的算法。§21.7 将这些算法应用于“正则”无穷类型这一重要特例的子类型关系。§21.8 引入 μ 类型，作为表示无穷类型的有限记法；μ 类型上的子类型关系更复杂（但可有限实现），这一节证明它对应于无穷类型间通常的余归纳子类型定义。§21.9 证明 μ 类型子类型算法的终止性。§21.10 将其与 Amadio 和 Cardelli 的另一个算法进行比较。§21.11 简要讨论同构递归类型。

== 21.1　归纳与余归纳 <tapl-21-1>

假定已经固定某个全集 $cal(U)$ 作为归纳与余归纳定义的论域。$cal(U)$ 表示“世界上的一切”组成的集合，而归纳或余归纳定义的作用，就是从中挑选出一个子集。（稍后我们将取所有类型对构成的集合为 $cal(U)$，于是其子集就是类型上的关系。当前的讨论只需取任意集合 $cal(U)$ 即可。）

*21.1.1　定义*　若 $X subset.eq Y$ 蕴含 $F(X) subset.eq F(Y)$，则称函数 $F in cal(P)(cal(U)) arrow cal(P)(cal(U))$ 为*单调*函数。（回顾：$cal(P)(cal(U))$ 是 $cal(U)$ 的所有子集组成的集合。）□

下文假定 $F$ 是 $cal(P)(cal(U))$ 上的某个单调函数。我们常称 $F$ 为*生成函数*。

*21.1.2　定义*　设 $X$ 是 $cal(U)$ 的子集。

+ 若 $F(X) subset.eq X$，则称 $X$ 是 *$F$-closed* 的。
+ 若 $X subset.eq F(X)$，则称 $X$ 是 *$F$-consistent* 的。
+ 若 $F(X) = X$，则称 $X$ 是 $F$ 的一个*不动点*。□

这些定义可以这样直观地理解：把 $cal(U)$ 的元素想象成某种陈述或断言，把 $F$ 视作一种“依据”关系：给定一组断言作前提，$F$ 告诉我们哪些新断言（结论）可由它们推出。于是，$F$-closed 集合就是这样的集合：即使加入由 $F$ 证成的元素，也不会再扩大：由其成员按 $F$ 能推出的一切结论，都已在其中。另一方面，$F$-consistent 集合则是“自为依据”的：其中的每条断言都能从该集合内的其他断言取得依据。$F$ 的不动点则既是 $F$-closed 的，又是 $F$-consistent 的：它包括其成员所需的一切依据、由其成员可推出的一切结论，而且仅此而已。

*21.1.3　例*　考虑三元素全集 $cal(U) = lr(\{a,b,c\})$ 上的如下生成函数。

#table(columns: (1fr,1fr),stroke:none,
 [$E_(1)(emptyset) = lr(\{c\})$],[$E_(1)(lr(\{a,b\})) = lr(\{c\})$],
 [$E_(1)(lr(\{a\})) = lr(\{c\})$],[$E_(1)(lr(\{a,c\})) = lr(\{b,c\})$],
 [$E_(1)(lr(\{b\})) = lr(\{c\})$],[$E_(1)(lr(\{b,c\})) = lr(\{a,b,c\})$],
 [$E_(1)(lr(\{c\})) = lr(\{b,c\})$],[$E_(1)(lr(\{a,b,c\})) = lr(\{a,b,c\})$])

$E_1$-closed 集合只有一个，即 $lr(\{a,b,c\})$；$E_1$-consistent 的集合有四个，即 $emptyset, lr(\{c\}), lr(\{b,c\}), lr(\{a,b,c\})$。可以用一组*推理规则*紧凑地表示 $E_1$：

$ frac(#none, c) quad frac(c,b) quad frac(b quad c,a) $

每条规则说，若横线上方的元素全在输入集合中，则下方的元素就在输出集合中。□

*21.1.4　定理〔Knaster–Tarski（Tarski，1955）〕*

+ 所有 $F$-closed 集合的交集是 $F$ 的最小不动点。
+ 所有 $F$-consistent 集合的并集是 $F$ 的最大不动点。□

*证明*　只证（2），（1）的证明与之对称。令 $C = lr(\{X bar.v X subset.eq F(X)\})$ 为所有 $F$-consistent 集合组成的集合族，$P$ 为所有这些集合的并。对任一 $X in C$，$X$ 是 $F$-consistent 的，且 $X subset.eq P$；再由 $F$ 的单调性，便得 $X subset.eq F(X) subset.eq F(P)$。从而 $P = union.big_(X in C) X subset.eq F(P)$，即 $P$ 为 $F$-consistent 集合。并且根据定义，$P$ 是最大的 $F$-consistent 集合。再利用一次 $F$ 的单调性，就有 $F(P) subset.eq F(F(P))$，这按 $C$ 的定义意味着 $F(P) in C$。于是，如同对 $C$ 的任意成员一样，有 $F(P) subset.eq P$，即 $P$ 也是 $F$-closed 的。既然 $P$ 既是最大的 $F$-consistent 集合，又是 $F$ 的不动点，它便是最大不动点。□

*21.1.5　定义*　$F$ 的最小不动点记作 $mu F$。最大不动点记作 $nu F$。□

*21.1.6　例*　对上述生成函数 $E_1$，有 $mu E_1 = nu E_1 = lr(\{a,b,c\})$。□

*21.1.7　习题〔★〕*　设全集 $lr(\{a,b,c\})$ 上的生成函数 $E_2$ 由以下推理规则定义：
$ frac(#none,a) quad frac(c,b) quad frac(a quad b,c) $
仿照上文对 $E_1$ 的写法，显式写出关系 $E_2$ 中的所有有序对，并列出所有 $E_2$-closed 集合与 $E_2$-consistent 集合。$mu E_2$ 和 $nu E_2$ 分别是什么？□

注意，$mu F$ 自身是 $F$-closed 的（因而它是最小的 $F$-closed 集合），而 $nu F$ 是 $F$-consistent 的（因而它是最大的 $F$-consistent 集合）。这一观察给出了两项基本的推理工具：

*21.1.8　推论〔由 21.1.4〕*

+ *归纳原理。*若 $X$ 为 $F$-closed 集合，则 $mu F subset.eq X$。
+ *余归纳原理。*若 $X$ 为 $F$-consistent 集合，则 $X subset.eq nu F$。□

这两条原理可以这样直观地理解：把集合 $X$ 视作一个谓词，用其特征集合（即 $cal(U)$ 中使该谓词为真的元素组成的子集）来表示；证明某元素 $x$ 具有性质 $X$，就等同于证明 $x in X$。此时，归纳原理说，任何性质，只要其特征集合对 $F$ 封闭（即 $F$ 保持该性质），就对归纳定义的集合 $mu F$ 的一切元素都成立。

余归纳原理则提供了证明某元素 $x$ 属于余归纳定义集合 $nu F$ 的方法：要证 $x in nu F$，只须找出一个 $F$-consistent 集合 $X$ 使 $x in X$。余归纳虽不如归纳那样为人熟知，却在计算机科学的诸多领域居于核心地位；例如，它是基于互模拟的并发理论中的主要证明技术，也是许多模型检验算法的核心。

归纳与余归纳原理贯穿本章。我们不会将每个归纳论证都写成生成函数和谓词的形式；为简洁起见，常常采用结构归纳等熟悉的简略说法。余归纳论证则会写得更明确一些。

*21.1.9　习题〔推荐，★★★〕*　证明自然数上的普通归纳原理（2.4.1）和数对上的字典序归纳原理（2.4.4）可由 21.1.8 的归纳原理推出。□

== 21.2　有限类型与无穷类型 <tapl-21-2>

接下来，我们要把最大不动点的一般定义和余归纳证明法具体应用到子类型上。但在此之前，须先精确说明如何把类型视作（有限或无穷的）树。

为简洁起见，本章只处理三种类型构造子：$arrow$、$times$ 和 `Top`。我们把类型表示为（可能无穷的）树，树的每个节点用这三个符号之一标记。下面的定义专为当前需要而设；关于无穷标号树的一般论述，见 Courcelle（1983）。

记 $lr(\{1,2\})^*$ 为由 1 和 2 构成的序列的集合。回顾：空序列记作 $bullet$，$i^k$ 表示 $k$ 个 $i$。若 $pi$、$sigma$ 是序列，则 $pi, sigma$ 表示二者的拼接。

*21.2.1　定义*　*树类型*#footnote[“树类型”一词稍显拗口，但在 §21.8 讨论递归类型的另一种表示，即含 μ 的有限表达式（“μ 类型”）时，这样称呼有助于分清概念。]（简称树）是一个满足下列约束的偏函数 $T in lr(\{1,2\})^* ⇀ lr(\{arrow, times, "Top"\})$。

- $T(bullet)$ 有定义。
- 若 $T(pi, sigma)$ 有定义，则 $T(pi)$ 有定义。
- 若 $T(pi) = class("normal", arrow)$ 或 $T(pi) = times$，则 $T(pi,1)$ 和 $T(pi,2)$ 均有定义。
- 若 $T(pi) = "Top"$，则 $T(pi,1)$ 和 $T(pi,2)$ 均无定义。

若 $op("dom")(T)$ 有限，就称树类型 $T$ 有限。所有树类型组成的集合记作 $cal(T)$，其中所有有限树类型组成的子集记为 $cal(T)_f$。□

为方便书写，用 `Top` 表示满足 $T(bullet) = "Top"$ 的树 $T$。若 $T_1$、$T_2$ 为树，对 $i = 1,2$，用 $T_1 times T_2$ 表示满足 $(T_1 times T_2)(bullet) = times$ 且 $(T_1 times T_2)(i,pi) = T_(i)(pi)$ 的树；用 $T_1 arrow T_2$ 表示满足 $(T_1 arrow T_2)(bullet) = class("normal", arrow)$ 且 $(T_1 arrow T_2)(i,pi) = T_(i)(pi)$ 的树。例如，$("Top" times "Top") arrow "Top"$ 表示满足 $T(bullet) = class("normal", arrow)$、$T(1) = times$ 和 $T(2) = T(1,1) = T(1,2) = "Top"$ 的有限树类型 $T$。我们非正式地用省略号描述非有限的树类型；例如，$"Top" arrow ("Top" arrow ("Top" arrow dots))$ 对应于对所有 $k >= 0$ 满足 $T(2^k) = class("normal", arrow)$ 且 $T(2^k,1) = "Top"$ 的类型 $T$。图 21-1 展示了这些约定。

#fit(90%, trees.trees)
#align(center)[图 21-1　树类型举例]

有限树类型集合可以用文法更紧凑地定义：
$ T ::= "Top" bar.v T times T bar.v T arrow T $

形式上，$cal(T)_f$ 是该文法描述的生成函数的最小不动点。该生成函数的全集是所有以 `Top`、$arrow$ 和 $times$ 标记的有限树与无穷树的集合（即去掉定义 21.2.1 的最后两个条件后得到的集合）。对同一个生成函数改取最大不动点而非最小不动点，即可得到整个集合 $cal(T)$。

*21.2.2　习题〔推荐，★★〕*　沿着上一段的思路，给出一个全集 $cal(U)$ 和一个生成函数 $F in cal(P)(cal(U)) arrow cal(P)(cal(U))$，使有限树类型的集合 $cal(T)_f$ 是 $F$ 的最小不动点，所有树类型的集合 $cal(T)$ 是其最大不动点。□

== 21.3　子类型 <tapl-21-3>

我们将有限树类型上的子类型关系和一般树类型上的子类型关系，分别定义为特定全集上单调函数的最小不动点与最大不动点。对有限树类型，全集是由有限树类型对组成的集合 $cal(T)_f times cal(T)_f$；生成函数将该全集的子集（即 $cal(T)_f$ 上的关系）映到其他子集，其不动点也都是 $cal(T)_f$ 上的关系。对任意（有限或无穷的）树，全集则为 $cal(T) times cal(T)$。（下文用花体 $cal(S)$ 表示生成函数，以区别于表示类型的 $S$。）

*21.3.1　定义〔有限子类型关系〕*　对有限树类型 $S$ 和 $T$，称 $S$ 是 $T$ 的子类型，当且仅当 $(S,T) in mu cal(S)_f$。其中单调函数 $cal(S)_f in cal(P)(cal(T)_f times cal(T)_f) arrow cal(P)(cal(T)_f times cal(T)_f)$ 定义如下。
#let genlines(name,univ) = math.equation(block:true, $
 #name (R) &= lr(\{(T, "Top") bar.v T in #univ\}) \
 &union lr(\{(S_1 times S_2, T_1 times T_2) bar.v (S_1,T_1),(S_2,T_2) in R\}) \
 &union lr(\{(S_1 arrow S_2, T_1 arrow T_2) bar.v (T_1,S_1),(S_2,T_2) in R\}).
$)
#genlines($cal(S)_f$, $cal(T)_f$)

这一生成函数精确地刻画了用一组推理规则给出的子类型关系的标准定义：
$ frac(#none, T "<:" "Top") quad frac(S_1 "<:" T_1 quad S_2 "<:" T_2, S_1 times S_2 "<:" T_1 times T_2) quad frac(T_1 "<:" S_1 quad S_2 "<:" T_2, S_1 arrow S_2 "<:" T_1 arrow T_2) $
第二、三条规则横线之上的 $S "<:" T$ 应读作“若有序对 $(S,T)$ 在 $cal(S)_f$ 的实参中”，横线之下则读作“那么 $(S,T)$ 在结果中”。□

*21.3.2　定义〔无穷子类型关系〕*　对任意两个树类型 $S$ 和 $T$（有限或无穷），称 $S$ 是 $T$ 的子类型，当且仅当 $(S,T) in nu cal(S)$，其中 $cal(S) in cal(P)(cal(T) times cal(T)) arrow cal(P)(cal(T) times cal(T))$ 定义如下。
#genlines($cal(S)$, $cal(T)$)
注意，这一关系的推理规则表述与上述归纳关系完全相同；唯一的差别在于所考虑的类型全集更大，并且取最大不动点而非最小不动点。□

*21.3.3　习题〔★〕*　举出一个不在 $nu cal(S)$ 中的有序对 $(S,T)$，以核实 $nu cal(S)$ 并非整个 $cal(T) times cal(T)$。□

*21.3.4　习题〔★〕*　是否存在由 $nu cal(S)$ 关联、却不由 $mu cal(S)$ 关联的一对类型 $(S,T)$？若将 $nu cal(S)$ 和 $mu cal(S)$ 换为 $nu cal(S)_f$ 和 $mu cal(S)_f$ 呢？□

无穷树类型上的子类型关系有一项基本性质应当立即核实：它具有传递性。（我们在 §16.1 已经看到有限类型上的子类型关系具有传递性。）若子类型关系不具传递性，求值保持类型这一关键性质便会立即失效。为说明这一点，假设存在类型 $S,T,U$ 满足 $S "<:" T$ 和 $T "<:" U$，却不满足 $S "<:" U$。设 $s$ 是类型为 $S$ 的值，$f$ 是类型为 $U arrow "Top"$ 的函数。项 $(lambda x : T . f space x) space s$ 可定型（在两处应用上各使用一次 subsumption 规则即可），但它一步便归约为非良类型的项 $f space s$。

*21.3.5　定义*　若关系 $R subset.eq cal(U) times cal(U)$ 对单调函数 $op("TR")(R) = lr(\{(x,y) bar.v exists z in cal(U) . (x,z),(z,y) in R\})$ 封闭，即 $op("TR")(R) subset.eq R$，则称 $R$ 是传递的。□

*21.3.6　引理*　设 $F in cal(P)(cal(U) times cal(U)) arrow cal(P)(cal(U) times cal(U))$ 为单调函数。若对每个 $R subset.eq cal(U) times cal(U)$ 都有 $op("TR")(F(R)) subset.eq F(op("TR")(R))$，则 $nu F$ 具有传递性。□

*证明*　因为 $nu F$ 是不动点，有 $nu F = F(nu F)$，故 $op("TR")(nu F) = op("TR")(F(nu F))$。于是，由引理的假设得 $op("TR")(nu F) subset.eq F(op("TR")(nu F))$，即 $op("TR")(nu F)$ 是 $F$-consistent 的。由余归纳原理得 $op("TR")(nu F) subset.eq nu F$，依定义 21.3.5，这就等价于 $nu F$ 具有传递性。□

这条引理让人想起证明推理系统中传递性规则冗余的传统技术，常称为“切消证明”（见 §16.1）。条件 $op("TR")(F(R)) subset.eq F(op("TR")(R))$ 正对应于该技术的关键一步：假定某条断言是从 $R$ 中若干断言出发，先应用 $F$ 中的规则、再应用传递性规则 $op("TR")$ 得到的，我们要论证：把这两步颠倒过来，先应用传递性规则、再应用 $F$ 中的规则，同样可以得到该断言。下面用这条引理证明子类型关系的传递性。

*21.3.7　定理*　$nu cal(S)$ 具有传递性。□

*证明*　根据引理 21.3.6，只需对任意 $R subset.eq cal(T) times cal(T)$ 证明 $op("TR")(cal(S)(R)) subset.eq cal(S)(op("TR")(R))$。设 $(S,T) in op("TR")(cal(S)(R))$。由 $op("TR")$ 的定义，存在 $U in cal(T)$，使 $(S,U),(U,T) in cal(S)(R)$。目标是证明 $(S,T) in cal(S)(op("TR")(R))$。按 $U$ 可能的形状分情况。

*情形*　$U = "Top"$。由于 $(U,T) in cal(S)(R)$，由 $cal(S)$ 的定义知 $T$ 必为 `Top`。但对任意 $A,Q$ 都有 $(A,"Top") in cal(S)(Q)$，特别地，$(S,T) = (S,"Top") in cal(S)(op("TR")(R))$。

*情形*　$U = U_1 times U_2$。若 $T = "Top"$，同上一情形得到 $(S,T) in cal(S)(op("TR")(R))$。否则，由 $(U,T) in cal(S)(R)$ 推出 $T = T_1 times T_2$，且 $(U_1,T_1),(U_2,T_2) in R$。类似地，由 $(S,U) in cal(S)(R)$ 推出 $S = S_1 times S_2$，且 $(S_1,U_1),(S_2,U_2) in R$。由 $op("TR")$ 的定义得 $(S_1,T_1),(S_2,T_2) in op("TR")(R)$。再由 $cal(S)$ 的定义得 $(S_1 times S_2,T_1 times T_2) in cal(S)(op("TR")(R))$。

*情形*　$U = U_1 arrow U_2$。类似。□

*21.3.8　习题〔推荐，★★〕*　证明无穷树类型的子类型关系也是自反的。□

下一节继续讨论传递性，比较有限类型的标准子类型理论与本章无穷树类型的子类型理论对它的处理方式。初读时可以跳过或略读。

== 21.4　旁论：传递性 <tapl-21-4>

我们在第 16 章看到，归纳定义的子类型关系，其标准表述通常有两种形式：声明式表述注重可读性，算法式表述则大致直接对应于实现。在简单系统中，二者颇为相似；在较复杂的系统中，差别可能很大，要证明二者在类型上定义了相同的关系，也可能相当困难。（我们将在第 28 章看到一例；已有研究还探讨了许多其他例子。）

二者最显著的差异之一在于，声明式表述包含显式的传递性规则（若 $S "<:" U$ 且 $U "<:" T$，则 $S "<:" T$），而算法式系统则没有。这条规则在算法中派不上用场，因为以目标为导向应用它时需要猜测 $U$。

传递性规则在声明式系统中有两项用处。第一，它让读者一眼便知子类型关系确实具有传递性。第二，传递性往往使其他规则得以用更简单、更基础的形式陈述；而在算法式表述中，须将这些简单规则合并成较笨重的大规则，以照顾它们所有可能的组合。例如，有了传递性，就能像 §15.2 那样分别陈述记录字段内的“深度子类型”、添加新字段的“宽度子类型”以及字段的“置换”，使每条规则都更易理解。没有传递性，就得像 §16.1 那样将三条规则合并为一条，同时兼顾宽度、深度和置换。

有些出人意料的是，之所以能给出含传递性规则的声明式表述，原来全靠一个“窍门”，它适用于归纳定义，却不适用于余归纳定义。要明白个中缘由，先要看到传递性是一种封闭性质：它要求子类型关系对传递性规则封闭。有限类型的子类型关系本来就定义为一组规则的闭包，所以只要把传递性规则加进去，所得关系便对它封闭。这是归纳定义与封闭性质的一般特征：将两组规则取并，再以归纳方式应用，生成的就是分别对两组规则都封闭的最小关系。可以用生成函数更抽象地表述这一点。

*21.4.1　命题*　设 $F$、$G$ 都是单调函数，令 $H(X) = F(X) union G(X)$。则 $mu H$ 是同时满足 $F$-closed 和 $G$-closed 两个条件的最小集合。□

*证明*　先证 $mu H$ 对 $F$ 和 $G$ 都封闭。依定义，$mu H = H(mu H) = F(mu H) union G(mu H)$，于是 $F(mu H) subset.eq mu H$ 且 $G(mu H) subset.eq mu H$。其次证明它是对二者均封闭的最小集合。设 $X$ 满足 $F(X) subset.eq X$、$G(X) subset.eq X$，则 $H(X) = F(X) union G(X) subset.eq X$，即 $X$ 为 $H$-closed 集合。由 Knaster–Tarski 定理，$mu H$ 是最小的 $H$-closed 集合，因此 $mu H subset.eq X$。□

可惜在余归纳定义中，用这个窍门取得传递闭包行不通。如下题所示，向生成余归纳关系的规则中加入传递性，总会得到一个退化的关系。

*21.4.2　习题〔★〕*　设 $F$ 是全集 $cal(U)$ 上关系的生成函数。证明生成函数
$ F^("TR")(R) = F(R) union op("TR")(R) $
的最大不动点 $nu F^("TR")$ 是*全关系* $cal(U) times cal(U)$。□

因此，在余归纳背景下，我们舍去声明式表述，只使用算法式表述。

== 21.5　成员资格检查 <tapl-21-5>

现在转向本章的中心问题：给定全集 $cal(U)$ 上的生成函数 $F$ 和元素 $x in cal(U)$，如何判定 $x$ 是否属于 $F$ 的最大不动点？最小不动点的成员资格检查仅作简略讨论（见习题 21.5.13）。

一般而言，$F$ 可以用许多方式生成给定的元素 $x in cal(U)$。也就是说，可能不止一个集合 $X subset.eq cal(U)$ 满足 $x in F(X)$，称每个这样的集合 $X$ 为 $x$ 的一个*生成集*。由于 $F$ 单调，$x$ 的生成集的任何超集也是 $x$ 的生成集，所以将注意力限于极小生成集很合理。再进一步，可以只考虑“可逆”的生成函数，其中每个 $x$ 至多有一个极小生成集。

#let supf = math.op(math.italic("support"))
#let gfp = math.op(math.italic("gfp"))
#let lfp = math.op(math.italic("lfp"))
#let pred = math.op("pred")
#let reach = math.op(math.italic("reachable"))
*21.5.1　定义*　生成函数 $F$ 称为*可逆*，若对所有 $x in cal(U)$，集合族
$ G_x = lr(\{X subset.eq cal(U) bar.v x in F(X)\}) $
或者为空，或者有唯一的成员是其他所有成员的子集。当 $F$ 可逆时，定义偏函数 $supf_F in cal(U) ⇀ cal(P)(cal(U))$（*支撑*）如下。
$ supf_(F)(x) = cases(X quad &"若" X in G_x "且对所有" X' in G_x "有" X subset.eq X', arrow.t &"若" G_x = emptyset) $

支撑函数提升到集合上的定义如下。
$ supf_(F)(X) = cases(union.big_(x in X) supf_(F)(x) quad &"若对所有" x in X "都有" supf_(F)(x)arrow.b, arrow.t &"其余情形") $
当上下文明确给出了 $F$ 时，经常省去 $supf_F$（及下文由 $F$ 定义的类似函数）的下标。□

*21.5.2　习题〔★★〕*　核实定义 21.3.1 与 21.3.2 中子类型关系的生成函数 $cal(S)_f$ 和 $cal(S)$ 均可逆，并给出其支撑函数。□

目标是建立算法，检查元素是否属于生成函数 $F$ 的最小与最大不动点。其基本步骤将涉及“反向运行 $F$”：检查元素 $x$ 的成员资格，需要问 $F$ 怎样才能生成 $x$。$F$ 可逆的好处在于，生成给定 $x$ 的极小方式至多只有一种。若 $F$ 不可逆，同一元素就可能有多种生成方式，算法必须探索的路径数会发生组合爆炸。下文将只考虑可逆生成函数。

*21.5.3　定义*　若 $supf_(F)(x)arrow.b$，称元素 $x$ *有 $F$ 支撑*；否则称它*无 $F$ 支撑*。若一个有 $F$ 支撑的元素满足 $supf_(F)(x) = emptyset$，则称其为 *$F$ 基础元素*。□

注意，若 $x$ 是无支撑元素，则无论 $X$ 是什么集合，$x$ 都不在 $F(X)$ 中；若 $x$ 是基础元素，则无论 $X$ 是什么集合，$x$ 都在 $F(X)$ 中。

可逆函数可以用*支撑图*表示。例如图 21-2 给出了全集 $lr(\{a,b,c,d,e,f,g,h,i\})$ 上的函数 $E$，图中标出了支撑每个元素需要哪些元素。对给定的 $x$，$supf_(E)(x)$ 恰由从 $x$ 发出的箭头所指的所有 $y$ 组成。带斜线的圆圈表示无支撑元素。本例中 $i$ 是唯一的无支撑元素，$g$ 是唯一的基础元素。（注意，按我们的定义，$h$ 是有支撑的，尽管其支撑集中包含一个无支撑元素。）

#fit(60%, trees.support)
#align(center)[图 21-2　一个支撑函数]

*21.5.4　习题〔★〕*　仿照例 21.1.3 给出对应这一函数的推理规则。核实 $E(lr(\{b,c\})) = lr(\{g,a,d\})$、$E(lr(\{a,i\})) = lr(\{g,h\})$，并检查图中标为 $mu E$、$nu E$ 的元素集合确为 $E$ 的最小和最大不动点。□

观察图 21-2 可以想到，$x$ 在最大不动点中，当且仅当支撑图上从 $x$ 无法到达任何无支撑元素。这就给出了检验 $x$ 是否属于 $nu F$ 的算法策略：枚举从 $x$ 出发经支撑函数可达的所有元素；枚举中一旦遇到无支撑元素就返回失败，否则成功。不过，元素间可能存在可达环路，枚举过程必须采取防范措施，避免陷入死循环。本节余下部分将沿此思路展开。

*21.5.5　定义*　设 $F$ 是可逆生成函数，定义布尔值函数 $gfp_F$（简称 $gfp$）如下。
```
gfp(X) = 若 support(X)↑，返回 false
         否则若 support(X) ⊆ X，返回 true
         否则返回 gfp(support(X) ∪ X)
```
直观地说，$gfp$ 从 $X$ 开始不断用 $supf$ 扩充它，直到它成为 $F$-consistent 集合或发现无支撑元素。取 $gfp(x) = gfp(lr(\{x\}))$，便把 $gfp$ 扩展到单个元素。□

*21.5.6　习题〔★〕*　图 21-2 还提示，若 $nu F$ 的元素 $x$ 在支撑图的某个环上（或有一条从 $x$ 到环上某元素的路径），它就不属于 $mu F$。逆命题成立吗？也就是说，若 $x$ 属于 $nu F$ 却不属于 $mu F$，它是否一定能通向某个环？□

本节余下部分证明 $gfp$ 的正确性与终止性。（初读可以略过，直接阅读下一节。）先观察支撑函数的两个性质。

*21.5.7　引理*　$X subset.eq F(Y)$ 当且仅当 $supf_(F)(X)arrow.b$ 且 $supf_(F)(X) subset.eq Y$。□

*证明*　只须证明 $x in F(Y)$ 当且仅当 $supf(x)arrow.b$ 且 $supf(x) subset.eq Y$。先设 $x in F(Y)$。则 $Y in G_x = lr(\{X subset.eq cal(U) bar.v x in F(X)\})$，即 $G_x != emptyset$。因为 $F$ 可逆，$G_x$ 的最小集合 $supf(x)$ 存在，并且 $supf(x) subset.eq Y$。反之，若 $supf(x)arrow.b$ 且 $supf(x) subset.eq Y$，由单调性有 $F(supf(x)) subset.eq F(Y)$。根据支撑的定义，$x in F(supf(x))$，故 $x in F(Y)$。□

*21.5.8　引理*　设 $P$ 是 $F$ 的一个不动点，则 $X subset.eq P$ 当且仅当 $supf_(F)(X)arrow.b$ 且 $supf_(F)(X) subset.eq P$。□

*证明*　注意 $P = F(P)$，应用引理 21.5.7。□

现在可以证明 $gfp$ 的部分正确性。（暂不考虑完全正确性，因为有些生成函数会令 $gfp$ 发散。本节稍后会对受限的一类生成函数证明终止性。）

*21.5.9　定理*

+ 若 $gfp_(F)(X) = "true"$，则 $X subset.eq nu F$。
+ 若 $gfp_(F)(X) = "false"$，则 $X ⊈ nu F$。□

*证明*　两个命题都对算法一次运行的递归结构做归纳。

+ 从 $gfp$ 的定义易见，$gfp(X)$ 在两种情形下可以返回 `true`。若返回 `true` 是因为 $supf(X) subset.eq X$，则由引理 21.5.7 得 $X subset.eq F(X)$，即 $X$ 是 $F$-consistent 的。因此由余归纳原理，$X subset.eq nu F$。若返回 `true` 是因为 $gfp(supf(X) union X) = "true"$，则由归纳假设，$supf(X) union X subset.eq nu F$，从而 $X subset.eq nu F$。
+ 返回 `false` 也有两种可能。若因 $supf(X)arrow.t$ 而返回 `false`，则由引理 21.5.8，$X ⊈ nu F$。若因 $gfp(supf(X) union X) = "false"$，则由归纳假设，$supf(X) union X ⊈ nu F$。等价地，$X ⊈ nu F$ 或 $supf(X) ⊈ nu F$。两种情况下均有 $X ⊈ nu F$（后一种使用引理 21.5.8）。□

接下来找出 $gfp$ 终止的充分条件，给出能保证算法终止的一类生成函数。为描述这一类函数，还需一些术语。

*21.5.10　定义*　给定可逆生成函数 $F$ 和元素 $x in cal(U)$，$x$ 的*直接前驱*组成的集合 $pred_(F)(x)$（或简记为 $pred(x)$）是
$ pred(x) = cases(emptyset quad &"若" supf(x)arrow.t, supf(x) quad &"若" supf(x)arrow.b) $
它在集合 $X subset.eq cal(U)$ 上的扩展为
$ pred(X) = union.big_(x in X) pred(x). $
从集合 $X$ 出发经 $supf$ *可达*的所有元素的集合记作 $reach_(F)(X)$（简称 $reach(X)$），定义为
$ reach(X) = union.big_(n >= 0) pred^(n)(X). $
在单个元素 $x in cal(U)$ 上的扩展为 $reach(x) = reach(lr(\{x\}))$。若 $y in reach(x)$，则称从 $x$ 可达元素 $y in cal(U)$。□

*21.5.11　定义*　若对每个 $x in cal(U)$，$reach(x)$ 都有限，则称可逆生成函数 $F$ 是*有限状态*的。□

对有限状态的生成函数，$gfp$ 探索的搜索空间有限，因此总能终止。

*21.5.12　定理*　若 $reach_(F)(X)$ 有限，则 $gfp_(F)(X)$ 有定义。因此，若 $F$ 是有限状态的，则 $gfp_(F)(X)$ 对任意有限集 $X subset.eq cal(U)$ 都会终止。□

*证明*　对初始调用 $gfp(X)$ 产生的调用图中的每个递归调用 $gfp(Y)$，都有 $Y subset.eq reach(X)$，且 $Y$ 在每次调用时严格增大。因为 $reach(X)$ 有限，$m(Y) = abs(reach(X)) - abs(Y)$ 可作为 $gfp$ 的终止度量。□

*21.5.13　习题〔★★★〕*　设 $F$ 是可逆生成函数，定义函数 $lfp_F$（简称 $lfp$）如下。
```
lfp(X) = 若 support(X)↑，返回 false
         否则若 X = ∅，返回 true
         否则返回 lfp(support(X))
```
直观上，$lfp$ 从集合 $X$ 出发，用支撑关系不断化简它，直至变空。证明这个算法在如下意义上是部分正确的。

+ 若 $lfp_(F)(X) = "true"$，则 $X subset.eq mu F$。
+ 若 $lfp_(F)(X) = "false"$，则 $X ⊈ mu F$。

能否找出一类生成函数，使 $lfp_F$ 对一切有限输入都必定终止？□

== 21.6　更高效的算法 <tapl-21-6>

$gfp$ 算法是正确的，但效率不高，每次递归调用都必须重算整个集合 $X$ 的支撑。例如，对于图 21-2 的函数 $E$，下面是 $gfp$ 的运行轨迹。
```
gfp({a})
= gfp({a,b,c})
= gfp({a,b,c,e,f,g})
= gfp({a,b,c,e,f,g,d})
= true
```
注意 $supf(a)$ 总共计算了四次。为了消除这些重复计算，可以维护两个集合：假设集 $A$ 中各元素的支撑已经考察过，目标集 $X$ 中各元素的支撑尚未考察。

*21.6.1　定义*　设 $F$ 为可逆生成函数。如下定义函数 $gfp_F^a$（简称 $gfp^a$，上标“a”取自“假设”一词的英文 assumptions）：
```
gfpᵃ(A,X) = 若 support(X)↑，返回 false
            否则若 X = ∅，返回 true
            否则返回 gfpᵃ(A ∪ X, support(X) ∖ (A ∪ X))
```
要检查 $x in nu F$，计算 $gfp^(a)(emptyset, lr(\{x\}))$。□

这个算法（与本节后面的两个算法一样）至多计算每个元素的支撑一次。上例现在具有如下运行轨迹。
```
gfpᵃ(∅,{a})
= gfpᵃ({a},{b,c})
= gfpᵃ({a,b,c},{e,f,g})
= gfpᵃ({a,b,c,e,f,g},{d})
= gfpᵃ({a,b,c,e,f,g,d},∅)
= true
```

自然，这个算法的正确性表述比上一节的略复杂。

*21.6.2　定理*

+ 若 $supf_(F)(A) subset.eq A union X$ 且 $gfp_F^(a)(A,X) = "true"$，则 $A union X subset.eq nu F$。
+ 若 $gfp_F^(a)(A,X) = "false"$，则 $X ⊈ nu F$。□

*证明*　类似于 21.5.9。□

本节其余部分考察 $gfp$ 的另外两个变体，它们与著名的递归类型子类型算法对应得更为紧密。初读可以跳至下一节开头。

*21.6.3　定义*　对 $gfp^a$ 稍作修改，令算法每次仅从 $X$ 选取一个元素并展开其支撑，得到算法 $gfp_F^s$（简称 $gfp^s$，“s”取自“单个”一词的英文 single）。
```
gfpˢ(A,X) = 若 X = ∅，返回 true
            否则选取 x ∈ X
              若 x ∈ A，返回 gfpˢ(A, X ∖ {x})
              否则若 support(x)↑，返回 false
              否则返回 gfpˢ(A ∪ {x}, (X ∪ support(x)) ∖ (A ∪ {x}))
```
该算法的正确性命题（即递归“循环”的不变式）与定理 21.6.2 完全相同。□

现有的许多递归类型子类型算法与上述算法不同，只取单个候选元素（而非集合）作为参数。对算法再作一点修改，就能使之与它们更加接近。修改后的算法要用调用栈记住尚待检查的子目标，因此不再是尾递归的。#footnote[尾递归调用（或称尾调用）是指作为调用函数最后一个动作的递归调用，也就是说，递归调用返回的结果直接成为调用者的结果。尾调用之所以引人注目，是因为大多数函数式语言编译器都将其实现为一个简单的跳转，复用调用者的栈空间而无需为递归调用分配新栈帧。这意味着，用尾递归函数实现的循环与等价的 `while` 循环会编译成相同的机器代码。]另一项改动是，算法既接收一组假设 $A$ 作实参，也返回一组新的假设作为结果。由此它便能记录已完成的递归调用所生成的子类型假设，并在随后的调用中复用。实际上，假设集像一根线那样依次“穿过”（threaded）递归调用图，算法名 $gfp^t$ 即由此而来。

*21.6.4　定义*　给定可逆生成函数 $F$，如下定义 $gfp_F^t$（简称 $gfp^t$）：
```
gfpᵗ(A,x) = 若 x ∈ A，返回 A
            否则若 support(x)↑，失败
            否则令 {x₁,…,xₙ} = support(x)
                令 A₀ = A ∪ {x}
                令 A₁ = gfpᵗ(A₀,x₁)
                …
                令 Aₙ = gfpᵗ(Aₙ₋₁,xₙ)
                返回 Aₙ
```
要检查 $x in nu F$，计算 $gfp^(t)(emptyset,x)$。调用成功即 $x in nu F$，失败即 $x in.not nu F$。对于失败，我们约定：若表达式 $B$ 失败，则“令 $A = B$，再求 $C$”（即 `let A = B in C`）也失败，这样就不必为 $gfp^t$ 的每次递归调用编写显式的“异常处理”分支。□

这一定义并非尾递归，所以正确性命题又需在前面基础上做些调整。我们增设一个“栈” $X$，其中元素的支撑尚待检查。

*21.6.5　引理*

+ 若 $gfp_F^(t)(A,x) = A'$，则 $A union lr(\{x\}) subset.eq A'$。
+ 对所有 $X$，若 $supf_(F)(A) subset.eq A union X union lr(\{x\})$ 且 $gfp_F^(t)(A,x) = A'$，则 $supf_(F)(A') subset.eq A' union X$。□

*证明*　（1）直接对算法一次运行的递归结构做归纳。

（2）也对算法一次运行的递归结构做归纳。若 $x in A$，则 $A' = A$，结论由假设立即得到。另一方面，设 $A' != A$，并考虑 $supf(x)$ 有 $x_1,x_2$ 两个元素的特例。一般情形可类似地用对 $abs(supf(x))$ 的内层归纳证明，此处略。算法依次计算 $A_0,A_1,A_2$，返回 $A_2$。要证对任意 $X_0$，若 $supf(A) subset.eq A union lr(\{x\}) union X_0$，则 $supf(A_2) subset.eq A_2 union X_0$。取 $X_1 = X_0 union lr(\{x_2\})$。由于
$ supf(A_0) &= supf(A) union supf(x) \
 &= supf(A) union lr(\{x_1,x_2\}) \
 &subset.eq A union lr(\{x\}) union X_0 union lr(\{x_1,x_2\}) \
 &= A_0 union X_0 union lr(\{x_1,x_2\}) \
 &= A_0 union X_1 union lr(\{x_1\}), $
可将全称量化的 $X$ 实例化为 $X_1$，对第一次递归调用应用归纳假设。由此得 $supf(A_1) subset.eq A_1 union X_1 = A_1 union lr(\{x_2\}) union X_0$。再将 $X$ 实例化为 $X_0$，对第二次递归调用应用归纳假设，即获所需结论 $supf(A_2) subset.eq A_2 union X_0$。□

*21.6.6　定理*

+ 若 $gfp_F^(t)(emptyset,x) = A'$，则 $x in nu F$。
+ 若 $gfp_F^(t)(emptyset,x) = italic("fail")$，则 $x in.not nu F$。□

*证明*　对（1），由引理 21.6.5（1）有 $x in A'$。令该引理（2）中的 $X = emptyset$，得 $supf(A') subset.eq A'$，由引理 21.5.7，$A'$ 是 $F$-consistent 的，因此余归纳给出 $A' subset.eq nu F$，从而 $x in nu F$。对（2），使用引理 21.5.8，对 $gfp_F^t$ 的一次运行的深度做简单归纳，即可说明若对于某个 $A$ 有 $gfp_F^(t)(A,x) = italic("fail")$，就有 $x in.not nu F$。□

本节所有算法考察的都是可达集，因此它们终止的充分条件与原 $gfp$ 算法相同：当 $F$ 为有限状态时，它们对一切有限输入都终止。#footnote[译注：原书作“对一切输入都终止”。按定理 21.5.12，终止性只对有限的输入集合成立，故补“有限”二字。]

== 21.7　正则树 <tapl-21-7>

至此，我们已经建立了通用算法，用来检验元素是否属于生成函数 $F$ 的最大不动点，前提是 $F$ 可逆且为有限状态；另一方面，我们也已将无穷树间的子类型关系定义为特定生成函数 $cal(S)$ 的最大不动点。自然的下一步，便是用 $cal(S)$ 实例化其中某个算法。当然，所得具体算法并非对一切输入都终止，因为一般而言，从给定一对无穷类型可达的状态集合可能是无穷的。但本节将看到，只需把无穷类型限制为具有某种良好性质的*正则类型*，就能保证可达状态集合始终有限，从而使子类型检查算法总能终止。

*21.7.1　定义*　若对某个 $pi$ 有 $S = lambda sigma . T(pi, sigma)$，则称树类型 $S$ 是树类型 $T$ 的*子树*。换言之，$S$ 是从路径到符号的函数，只要给传入 $T$ 的路径参数统一加上固定前缀 $pi$，就能由函数 $T$ 得到 $S$；前缀 $pi$ 对应从 $T$ 的根到 $S$ 的根的路径。以 $op(italic("subtrees"))(T)$ 表示 $T$ 的所有子树的集合。□

*21.7.2　定义*　若 $op(italic("subtrees"))(T)$ 有限，即 $T$ 只有有限多个互异子树，则称树类型 $T in cal(T)$ 是*正则的*。正则树类型的集合记为 $cal(T)_r$。□

*21.7.3　例*

+ 每个有限树类型都是正则的；不同子树的个数至多等于节点数。不同子树的个数可以严格小于节点数。例如 $T = "Top" arrow ("Top" times "Top")$ 有五个节点，却只有三棵不同的子树，即 $T$ 自身、$"Top" times "Top"$ 以及 `Top`。
+ 有些无穷树类型是正则的。例如树 $T = "Top" times ("Top" times ("Top" times dots))$ 恰有两棵不同的子树（$T$ 自身与 `Top`）。
+ 树类型
  $ T = B times (A times (B times (A times (A times (B times (A times (A times (A times (B times dots))))))))) $
  中相邻两个 $B$ 之间隔着的 $A$ 越来越多，因而不正则。正因其不正则，包含证成断言 $T "<:" T$ 所需全部子类型对的集合 $reach_(cal(S))(T,T)$ 也是无穷的。□

*21.7.4　命题*　将生成函数 $cal(S)$ 限制在正则树类型上所得的 $cal(S)_r$ 是有限状态的。□

*证明*　须证对任一对正则树类型 $(S,T)$，集合 $reach_(cal(S)_r)(S,T)$ 有限。注意，$reach_(cal(S)_r)(S,T) subset.eq (op(italic("subtrees"))(S) times op(italic("subtrees"))(T)) union (op(italic("subtrees"))(T) times op(italic("subtrees"))(S))$（因箭头类型的定义域逆变，可达对的两个分量可能互换位置）。由于 $op(italic("subtrees"))(S)$ 与 $op(italic("subtrees"))(T)$ 均有限，右侧集合也有限。□

由此可知，用 $cal(S)$ 实例化上述任一成员资格检查算法，即可得到正则树类型上子类型关系的判定过程。当然，要在实际实现中使用，正则树必须以某种有限结构表示。下一节讨论其中一种表示，即 μ 记法。

== 21.8　μ 类型 <tapl-21-8>

本节建立有限的 μ 记法，定义 μ 表达式上的子类型关系，并证明它与树类型上的子类型关系相对应。

*21.8.1　定义*　令 $X$ 遍历固定的可数类型变量集 $lr(\{X_1,X_2,dots\})$。*原始 μ 类型*的集合 $cal(T)_m^("raw")$ 是如下文法定义的表达式集合：
$ T ::= X bar.v "Top" bar.v T times T bar.v T arrow T bar.v mu X . T $

语法算子 $mu$ 是一个绑定子，由此按标准方式引出几个概念：绑定变量与自由变量、闭的原始 μ 类型，以及原始 μ 类型在绑定变量重命名意义下的等价。$op(italic("FV"))(T)$ 表示原始 μ 类型 $T$ 的自由变量集合。避免变量捕获的类型代换 $[X arrow.bar S]T$ 按通常方式定义，即将原始 μ 类型 $T$ 中 $X$ 的各处自由出现代换为原始 μ 类型 $S$。□

为了与正则树紧密对应，还需稍稍限制原始 μ 类型。我们希望通过无穷地展开给定 μ 类型来“读出”树类型，但有些原始 μ 类型无法合理地解释为树类型的表示。这些类型含有形如 $mu X . mu X_1 dots mu X_n . X$ 的子表达式，其中 $X_1$ 到 $X_n$ 均不同于 $X$。例如，考虑 $T = mu X . X$。将 $T$ 展开仍得 $T$，因此无法靠展开读出任何树。这引出以下限制。

*21.8.2　定义*　若原始 μ 类型 $T$ 中任一形如 $mu X . mu X_1 dots mu X_n . S$ 的子表达式，其主体 $S$ 都不为 $X$，则称它是*收缩的*。等价地，原始 μ 类型是收缩的，当且仅当 μ 绑定变量在主体中的每处出现，与其绑定子之间都至少隔着一个 $arrow$ 或 $times$。

收缩的原始 μ 类型简称为 *μ 类型*。μ 类型的集合记作 $cal(T)_m$。

若 $T$ 是 μ 类型，记 $op("μ-height")(T)$ 为 $T$ 开头的 μ 绑定子数。□

以下函数形式化了通常对 μ 类型的理解，即将它们视为无穷正则树类型的有限记法。

#let tr = math.op(math.italic("treeof"))
*21.8.3　定义*　将闭 μ 类型映到树类型的函数 $tr$ 归纳定义如下：
$ tr("Top")(bullet) &= "Top" \
 tr(T_1 arrow T_2)(bullet) &= class("normal", arrow) \
 tr(T_1 arrow T_2)(i,pi) &= tr(T_i)(pi) \
 tr(T_1 times T_2)(bullet) &= times \
 tr(T_1 times T_2)(i,pi) &= tr(T_i)(pi) \
 tr(mu X . T)(pi) &= tr([X arrow.bar mu X . T]T)(pi) $

为了验证这一定义恰当（即穷尽所有情形且终止），注意以下两点。

+ 右侧每次递归使用 $tr$ 都使有序对 $(abs(pi), op("μ-height")(T))$ 按字典序减小。$S arrow T$ 和 $S times T$ 情形减小 $abs(pi)$，而 $mu X . T$ 情形保持 $abs(pi)$ 并减小 $op("μ-height")(T)$。
+ 所有递归调用都保持参数类型的收缩性与闭合性。特别地，$mu X . T$ 收缩且闭合，当且仅当其展开 $[X arrow.bar mu X . T]T$ 收缩且闭合。这就说明 $tr(mu X . T)$ 的定义里的展开步骤是合理的。

可以按 $tr(S,T) = (tr(S),tr(T))$ 将 $tr$ 提升到类型对。□

图 21-3 给出了将 $tr$ 应用于某个 μ 类型的例子。

#fit(76%, trees.treeof)
#align(center)[图 21-3　$tr$ 的应用举例]

§21.3 将树类型上的子类型关系定义为生成函数 $cal(S)$ 的最大不动点。本节把 μ 类型加入类型语法，其行为可由下列 μ 折叠规则直观地描述（前一条在右侧折叠，后一条在左侧折叠）：
$ frac(S "<:" [X arrow.bar mu X . T]T, S "<:" mu X . T) quad "与" quad frac([X arrow.bar mu X . S]S "<:" T, mu X . S "<:" T) $

形式上，我们给出生成函数 $cal(S)_m$ 来定义 μ 类型的子类型关系。前三个分句与 $cal(S)$ 的定义相同，另有两个分句对应 μ 折叠规则。

*21.8.4　定义*　对 μ 类型 $S$ 和 $T$，称 $S$ 是 $T$ 的子类型，当且仅当 $(S,T) in nu cal(S)_m$，其中单调函数 $cal(S)_m in cal(P)(cal(T)_m times cal(T)_m) arrow cal(P)(cal(T)_m times cal(T)_m)$ 定义如下：
$ cal(S)_(m)(R) &= lr(\{(S,"Top") bar.v S in cal(T)_m\}) \
 &union lr(\{(S_1 times S_2,T_1 times T_2) bar.v (S_1,T_1),(S_2,T_2) in R\}) \
 &union lr(\{(S_1 arrow S_2,T_1 arrow T_2) bar.v (T_1,S_1),(S_2,T_2) in R\}) \
 &union lr(\{(S,mu X . T) bar.v (S,[X arrow.bar mu X . T]T) in R\}) \
 &union lr(\{(mu X . S,T) bar.v ([X arrow.bar mu X . S]S,T) in R, T != "Top", T != mu Y . T_1\}). $

注意，该定义并没有照搬上面的 μ 折叠规则：我们有意让最后两个分句不对称，使函数可逆（否则分句会重叠）。不过，下一道习题将表明，$cal(S)_m$ 生成的子类型关系与更自然的生成函数 $cal(S)_d$#footnote[$cal(S)_d$ 中的“d”提醒我们，该函数基于 μ 折叠的“声明式”推理规则，与 $cal(S)_m$ 所用的“算法式”版本相对。]相同，而 $cal(S)_d$ 的各个分句恰好对应于上述推理规则。□

*21.8.5　习题〔★★★〕*　写出上述函数 $cal(S)_d$，说明它不可逆，并证明 $nu cal(S)_d = nu cal(S)_m$。□

生成函数 $cal(S)_m$ 是可逆的，因为对应的支撑函数定义良好：
$ supf_(cal(S)_m)(S,T) = cases(
 emptyset quad & T = "Top",
 lr(\{(S_1,T_1),(S_2,T_2)\}) quad & S = S_1 times S_2 comma T = T_1 times T_2,
 lr(\{(T_1,S_1),(S_2,T_2)\}) quad & S = S_1 arrow S_2 comma T = T_1 arrow T_2,
 lr(\{(S,[X arrow.bar mu X . T_1]T_1)\}) quad & T = mu X . T_1,
 lr(\{([X arrow.bar mu X . S_1]S_1,T)\}) quad & S = mu X . S_1 comma T != mu Y . T_1 comma T != "Top",
 arrow.t quad & "其余情形") $

至此，我们引入的 μ 类型子类型关系，还与先前定义的树类型子类型关系没有联系。既然 μ 类型不过是正则类型的有限表示，就必须确保这两种子类型概念彼此对应。下面的定理（21.8.7）将建立这一对应关系；但首先我们需要一条技术引理。（以下凡用到 $tr$，均只考虑闭 μ 类型，如定义 21.8.3 所要求。）

*21.8.6　引理*　设 $R subset.eq cal(T)_m times cal(T)_m$ 是 $cal(S)_m$-consistent 的。对任何 $(S,T) in R$，存在 $(S',T') in R$，使 $tr(S',T') = tr(S,T)$，并满足以下两个条件之一：$T' = "Top"$，或 $S',T'$ 均不以 μ 开头。#footnote[译注：原书的结论要求两项均不以 μ 开头。按定义 21.8.4，若 $R$ 仅含 $(mu X . "Top","Top")$，则 $R$ 是 $cal(S)_m$-consistent 的，但左项无法在 $R$ 中展开。这里补入右项为 `Top` 的情形，它由定义的首个分句直接支持。这个较弱的结论足以证明定理 21.8.7。]□

*证明*　对 $S$ 和 $T$ 开头的 μ 的总数做归纳。若 $T = "Top"$，或二者均不以 μ 开头，取 $(S',T') = (S,T)$ 即可。若 $(S,T) = (S,mu X . T_1)$，则因 $R$ 是 $cal(S)_m$-consistent 的，有 $(S,T) in cal(S)_(m)(R)$，因而 $(S'',T'') = (S,[X arrow.bar mu X . T_1]T_1) in R$。因为 $T$ 收缩，其展开结果 $T''$ 开头的 μ 比 $T$ 少一个。由归纳假设，存在满足所需条件的 $(S',T') in R$，且 $tr(S'',T'') = tr(S',T')$。由 $tr$ 的定义，$tr(S,T) = tr(S'',T'')$，故 $(S',T')$ 即为所求。若 $S = mu X . S_1$，而 $T != "Top"$ 且不以 μ 开头，则用定义 21.8.4 的最后一个分句展开左项，论证同上。□

*21.8.7　定理*　设 $(S,T) in cal(T)_m times cal(T)_m$。则 $(S,T) in nu cal(S)_m$ 当且仅当 $tr(S,T) in nu cal(S)$。□

*证明*　先证正向蕴涵，即由 $(S,T) in nu cal(S)_m$ 推出 $tr(S,T) in nu cal(S)$。令 $(A,B) = tr(S,T) in cal(T) times cal(T)$。依据余归纳原理，若能展示一个 $cal(S)$-consistent 的集合 $Q subset.eq cal(T) times cal(T)$ 使 $(A,B) in Q$，即得结论。我们断言 $Q = tr(nu cal(S)_m)$ 就是这样的集合，即把 $nu cal(S)_m$ 中每一对 μ 类型分别展开成树所得的类型对集合。为验证这一点，需要对每个 $(A',B') in Q$ 证明 $(A',B') in cal(S)(Q)$。

取一对 μ 类型 $(S',T') in nu cal(S)_m$，满足 $tr(S',T') = (A',B')$。由引理 21.8.6，不妨假设 $T' = "Top"$，或 $S'$ 与 $T'$ 均不以 μ 开头（右项为 `Top` 时，下面的第一种情形直接适用）。由于 $nu cal(S)_m$ 是 $cal(S)_m$-consistent 的，$(S',T')$ 必由 $cal(S)_m$ 定义中的一个分句支撑，即必属于以下某一情形。

- *情形*　$(S',T') = (S',"Top")$。则 $B'="Top"$，由 $cal(S)$ 的定义得 $(A',B') in cal(S)(Q)$。
- *情形*　$(S',T')=(S_1 times S_2,T_1 times T_2)$，且 $(S_1,T_1),(S_2,T_2) in nu cal(S)_m$。由 $tr$ 的定义，$B'=tr(T')=B_1 times B_2$，其中 $B_i=tr(T_i)$。同样，$A'=A_1 times A_2$，其中 $A_i=tr(S_i)$。分别对 $(S_1,T_1)$ 和 $(S_2,T_2)$ 应用 $tr$，得 $(A_1,B_1),(A_2,B_2) in Q$。再根据 $cal(S)$ 的定义，$(A',B')=(A_1 times A_2,B_1 times B_2) in cal(S)(Q)$。
- *情形*　$(S',T')=(S_1 arrow S_2,T_1 arrow T_2)$，且 $(T_1,S_1),(S_2,T_2) in nu cal(S)_m$。类似。

再证反向蕴涵，由 $tr(S,T) in nu cal(S)$ 推出 $(S,T) in nu cal(S)_m$。由余归纳原理，只须展示一个 $cal(S)_m$-consistent 的集合 $R subset.eq cal(T)_m times cal(T)_m$，使 $(S,T) in R$。我们取 $R = lr(\{(S',T') in cal(T)_m times cal(T)_m bar.v tr(S',T') in nu cal(S)\})$。显然 $(S,T) in R$。只要再证明 $(S',T') in R$ 蕴含 $(S',T') in cal(S)_(m)(R)$ 即可。

由于 $nu cal(S)$ 是 $cal(S)$-consistent 的，任意 $(A',B') in nu cal(S)$ 必形如 $(A',"Top")$、$(A_1 times A_2,B_1 times B_2)$ 或 $(A_1 arrow A_2,B_1 arrow B_2)$。结合 $tr$ 的定义，得知 $(S',T') in R$ 必具有如下五种形状之一。依次考虑各个情形。

- *情形*　$(S',T')=(S',"Top")$。由 $cal(S)_m$ 的定义立刻得到 $(S',T') in cal(S)_(m)(R)$。
- *情形*　$(S',T')=(S_1 times S_2,T_1 times T_2)$。令 $(A',B')=tr(S',T')$。则 $(A',B')=(A_1 times A_2,B_1 times B_2)$，其中 $A_i=tr(S_i)$，$B_i=tr(T_i)$。由于 $(A',B') in nu cal(S)$，且 $nu cal(S)$ 是 $cal(S)$-consistent 的，故 $(A_i,B_i) in nu cal(S)$，再由 $R$ 的定义得 $(S_i,T_i) in R$。由 $cal(S)_m$ 的定义得到 $(S',T')=(S_1 times S_2,T_1 times T_2) in cal(S)_(m)(R)$。
- *情形*　$(S',T')=(S_1 arrow S_2,T_1 arrow T_2)$。类似。
- *情形*　$(S',T')=(S',mu X . T_1)$。令 $T''=[X arrow.bar mu X . T_1]T_1$。按定义 $tr(T'')=tr(T')$，因此由 $R$ 的定义得 $(S',T'') in R$，再由 $cal(S)_m$ 的定义得 $(S',T') in cal(S)_(m)(R)$。
- *情形*　$(S',T')=(mu X . S_1,T')$。若 $T'="Top"$ 或 $T'$ 以 μ 开头，就适用上述某一情形；否则论证与上一情形相似。□

定理确立的这一对应，说的就是可靠性与完备性：把无穷树类型上通常的子类型关系限制在能用有限 μ 表达式表示的树类型上，则本节定义的 μ 类型子类型关系相对于它既可靠又完备。

== 21.9　子表达式计数 <tapl-21-9>

将通用算法 $gfp^t$（21.6.4）用 μ 类型子类型关系的具体支撑函数 $supf_(cal(S)_m)$（21.8.4）实例化，便得到图 21-4 中的子类型算法。§21.6 的论证表明，若对任一对 μ 类型 $(S,T)$，集合 $reach_(cal(S)_m)(S,T)$ 都有限，算法就必定终止。本节将证明这一点（命题 21.9.11）。

#rule-figure("21-4", [μ 类型的具体子类型算法], [])[
```
subtype(A,S,T) =
  若 (S,T) ∈ A，返回 A
  否则令 A₀ = A ∪ {(S,T)}
    若 T = Top，返回 A₀
    否则若 S = S₁×S₂ 且 T = T₁×T₂，
      令 A₁ = subtype(A₀,S₁,T₁)，返回 subtype(A₁,S₂,T₂)
    否则若 S = S₁→S₂ 且 T = T₁→T₂，
      令 A₁ = subtype(A₀,T₁,S₁)，返回 subtype(A₁,S₂,T₂)
    否则若 T = μX.T₁，返回 subtype(A₀,S,[X ↦ μX.T₁]T₁)
    否则若 S = μX.S₁，返回 subtype(A₀,[X ↦ μX.S₁]S₁,T)
    否则失败
```
]

乍看之下这一性质近乎显然，但要严密证明，所需的工作却多得令人意外。困难在于，μ 类型的“闭子表达式”集合有两种可能的定义方式。一种叫作*自顶向下的子表达式*，直接对应于 $supf_(cal(S)_m)$ 生成的子表达式。另一种叫作*自底向上的子表达式*，据此很容易证明每个闭 μ 类型的闭子表达式集合都是有限的。为证明终止性，我们将分别定义这两个集合，并证明前者是后者的子集（命题 21.9.10）。本节的推导依据 Brandt 和 Henglein（1997）的工作。

#let td = math.op("TD")
#let bu = math.op("BU")
#let subgen(name,end) = math.equation(block:true, $
 #name (R) &= lr(\{(T,T) bar.v T in cal(T)_m\}) \
 &union lr(\{(S,T_1 times T_2) bar.v (S,T_1) in R\}) \
 &union lr(\{(S,T_1 times T_2) bar.v (S,T_2) in R\}) \
 &union lr(\{(S,T_1 arrow T_2) bar.v (S,T_1) in R\}) \
 &union lr(\{(S,T_1 arrow T_2) bar.v (S,T_2) in R\}) \
 &union #end .
$)
*21.9.1　定义*　若 $(S,T)$ 属于下列生成函数的最小不动点，则称 μ 类型 $S$ 是 μ 类型 $T$ 的*自顶向下的子表达式*，记作 $S ⊑ T$。
#subgen(td, $lr(\{(S,mu X . T) bar.v (S,[X arrow.bar mu X . T]T) in R\})$)□

*21.9.2　习题〔★〕*　用一组推理规则给出关系 $S ⊑ T$ 的等价定义。□

由 $supf_(cal(S)_m)$ 的定义易见，对于任意 μ 类型 $S,T$，$supf_(cal(S)_m)(S,T)$ 中的所有有序对都是由 $S,T$ 的自顶向下子表达式构成的。

*21.9.3　引理*　若 $(S',T') in supf_(cal(S)_m)(S,T)$，则 $S' ⊑ S$ 或 $S' ⊑ T$，并且 $T' ⊑ S$ 或 $T' ⊑ T$。□

*证明*　直接检视 $supf_(cal(S)_m)$ 的定义即得。□

自顶向下子表达式关系还具有传递性。

*21.9.4　引理*　若 $S ⊑ U$ 且 $U ⊑ T$，则 $S ⊑ T$。□

*证明*　引理等价于 $forall U,T . U ⊑ T => (forall S . S ⊑ U => S ⊑ T)$。即须证明 $mu(td) subset.eq R$，其中 $R = lr(\{(U,T) bar.v forall S . S ⊑ U => S ⊑ T\})$。根据归纳原理，只需说明 $R$ 是 $td$-closed 的，即 $td(R) subset.eq R$。设 $(U,T) in td(R)$，依 $td$ 定义中的各个分句分情况讨论。

- *情形*　$(U,T)=(T,T)$。显然 $(T,T) in R$。
- *情形*　$(U,T)=(U,T_1 times T_2)$ 且 $(U,T_1) in R$。由于 $(U,T_1) in R$，对所有 $S$ 都有 $S ⊑ U => S ⊑ T_1$。由 $⊑$ 的定义，对一切 $S$ 也必有 $S ⊑ U => S ⊑ T_1 times T_2$。所以根据 $R$ 的定义，$(U,T)=(U,T_1 times T_2) in R$。
- *其余情形*　类似。□

合并前两条引理，便得到下面的命题；引入自顶向下的子表达式，正是为了它。

*21.9.5　命题*　若 $(S',T') in reach_(cal(S)_m)(S,T)$，则 $S' ⊑ S$ 或 $S' ⊑ T$，并且 $T' ⊑ S$ 或 $T' ⊑ T$。□

*证明*　对 $reach_(cal(S)_m)$ 的定义做归纳，使用 $⊑$ 的传递性。□

稍后，命题 21.9.11 将结合上述命题与“每个 μ 类型 $U$ 只有有限多个自顶向下的子表达式”这一事实，推出 $reach_(cal(S)_m)(S,T)$ 的有限性。可惜后一事实从 $⊑$ 的定义中不易看出。依据 $td$ 的定义对 $U$ 做结构归纳来证明它，也行不通，因为 $td$ 的最后一个分句破坏了归纳：为构造 $U = mu X . T$ 的子表达式，它引用了一个可能更大的表达式 $[X arrow.bar mu X . T]T$。

另一种概念，即自底向上的子表达式，避开了这个问题：它先计算子表达式，再用 μ 类型代换递归变量，而非先代换后计算。这一改动将带来简洁的有限性证明。

*21.9.6　定义*　若有序对 $(S,T)$ 属于以下生成函数的最小不动点，则称 μ 类型 $S$ 是 μ 类型 $T$ 的*自底向上的子表达式*，记作 $S ⪯ T$。
#subgen(bu, $lr(\{([X arrow.bar mu X . T]S,mu X . T) bar.v (S,T) in R\})$)□

子表达式的新旧两种定义只有一个分句不同，即处理以 μ 绑定子开头的类型的那个分句。求这种类型的自顶向下子表达式，是先展开类型，再收集展开结果的子表达式；求自底向上子表达式，则是先收集主体的（未必闭合的）子表达式，再应用展开代换将它们闭合。

*21.9.7　习题〔★★〕*　用一组推理规则给出 $S ⪯ T$ 的等价定义。□

一个表达式只有有限多个自底向上的子表达式，这很容易证明。

*21.9.8　引理*　对每个 $T$，$lr(\{S bar.v S ⪯ T\})$ 都有限。□

*证明*　对 $T$ 直接做结构归纳，利用下列由 $bu$ 和 $⪯$ 的定义得到的观察：

- 若 $T="Top"$ 或 $T=X$，则 $lr(\{S bar.v S ⪯ T\}) = lr(\{T\})$。
- 若 $T=T_1 times T_2$ 或 $T=T_1 arrow T_2$，则 $lr(\{S bar.v S ⪯ T\}) = lr(\{T\}) union lr(\{S bar.v S ⪯ T_1\}) union lr(\{S bar.v S ⪯ T_2\})$。
- 若 $T=mu X . T'$，则 $lr(\{S bar.v S ⪯ T\}) = lr(\{T\}) union lr(\{[X arrow.bar T]S bar.v S ⪯ T'\})$。□

为了证明自底向上的子表达式包含自顶向下的子表达式，还需要以下引理描述自底向上的子表达式与代换的关系。

*21.9.9　引理*　若 $S ⪯ [X arrow.bar Q]T$，则或者 $S ⪯ Q$，或者存在 $S' ⪯ T$ 使 $S=[X arrow.bar Q]S'$。□

*证明*　对 $T$ 做结构归纳。

*情形*　$T="Top"$。只有 $bu$ 的自反性分句允许 `Top` 为有序对的右分量，故必有 $S="Top"$。取 $S'="Top"$ 即得所需结论。

*情形*　$T=Y$。若 $Y=X$，则 $S ⪯ [X arrow.bar Q]T = Q$，所需结果由假设即得。若 $Y != X$，则 $[X arrow.bar Q]T=Y$。只有 $bu$ 的自反性分句能支撑此对，故 $S=Y$。取 $S'=Y$ 即得。

*情形*　$T=T_1 times T_2$。有 $S ⪯ [X arrow.bar Q]T = [X arrow.bar Q]T_1 times [X arrow.bar Q]T_2$。根据 $bu$ 的定义，$S$ 可以通过三种方式成为该积类型的自底向上子表达式，逐一考察。

- *子情形*　$S=[X arrow.bar Q]T$。取 $S'=T$。
- *子情形*　$S ⪯ [X arrow.bar Q]T_1$。根据归纳假设，或者 $S ⪯ Q$（此时得证），或者对某个 $S' ⪯ T_1$ 有 $S=[X arrow.bar Q]S'$。后一种情形依 $bu$ 的定义得所需的 $S' ⪯ T_1 times T_2$。
- *子情形*　$S ⪯ [X arrow.bar Q]T_2$。类似。

*情形*　$T=T_1 arrow T_2$。类似于积情形。

*情形*　$T=mu Y . T'$。有 $S ⪯ [X arrow.bar Q]T=mu Y . [X arrow.bar Q]T'$。$S$ 可以通过两种方式成为该 μ 类型的自底向上子表达式。

- *子情形*　$S=[X arrow.bar Q]T$。取 $S'=T$。
- *子情形*　$S=[Y arrow.bar mu Y . [X arrow.bar Q]T']S_1$ 且 $S_1 ⪯ [X arrow.bar Q]T'$。由归纳假设，有两种可能。
  - $S_1 ⪯ Q$。按绑定变量命名约定，$Y in.not op(italic("FV"))(Q)$，因此 $Y in.not op(italic("FV"))(S_1)$。那么 $S=[Y arrow.bar mu Y . [X arrow.bar Q]T']S_1=S_1$，所以 $S ⪯ Q$。
  - 存在 $S_2 ⪯ T'$ 使 $S_1=[X arrow.bar Q]S_2$。此时
    $ S &= [Y arrow.bar mu Y . [X arrow.bar Q]T']S_1 \
    &= [Y arrow.bar mu Y . [X arrow.bar Q]T'][X arrow.bar Q]S_2 \
    &= [X arrow.bar Q][Y arrow.bar mu Y . T']S_2. $
    取 $S'=[Y arrow.bar mu Y . T']S_2$ 即得所需结果。□

证明的最后一步是说明，μ 类型的所有自顶向下子表达式都能在其自底向上的子表达式中找到。

*21.9.10　命题*　若 $S ⊑ T$，则 $S ⪯ T$。□

*证明*　我们要证明 $mu td subset.eq mu bu$。根据归纳原理，只需证明 $mu bu$ 为 $td$-closed 的，即 $td(mu bu) subset.eq mu bu$。换言之，要证明 $(A,B) in td(mu bu)$ 蕴含 $(A,B) in mu bu = bu(mu bu)$。为此只需说明：凡 $td$ 中可能从 $mu bu$ 生成 $(A,B)$ 的分句，$bu$ 中都有一个分句与之对应，同样能从 $mu bu$ 生成 $(A,B)$。除最后一个分句外，$td$ 的分句都与 $bu$ 相应的分句完全相同，结论显然。在最后一个分句中，有 $(A,B)=(S,mu X . T) in td(mu bu)$ 且 $(S,[X arrow.bar mu X . T]T) in mu bu$，等价地，$S ⪯ [X arrow.bar mu X . T]T$。根据引理 21.9.9，或者 $S ⪯ mu X . T$，这正是所需的 $(S,mu X . T) in mu bu$；或者存在 $(S',T) in mu bu$ 使 $S=[X arrow.bar mu X . T]S'$。后一种情形由 $bu$ 的最后一个分句给出 $(S,mu X . T) in bu(mu bu)=mu bu$。□

综合本节所得的事实，得到最终的结果。

*21.9.11　命题*　对任意 μ 类型 $S,T$，集合 $reach_(cal(S)_m)(S,T)$ 有限。□

*证明*　令 $op("Td")$ 为 $S,T$ 的所有自顶向下子表达式组成的集合，$op("Bu")$ 为其所有自底向上子表达式组成的集合。根据命题 21.9.5，$reach_(cal(S)_m)(S,T) subset.eq op("Td") times op("Td")$。由命题 21.9.10，$op("Td") times op("Td") subset.eq op("Bu") times op("Bu")$。由引理 21.9.8，最后一个集合有限，故 $reach_(cal(S)_m)(S,T)$ 有限。□

== 21.10　旁论：一个指数时间算法 <tapl-21-10>

§21.9 开头的 $op(italic("subtype"))$ 算法（图 21-4）还可稍作简化，让它只返回布尔值而非新的假设集（见图 21-5）。所得过程 $op(italic("subtype"))^("ac")$ 对应于 Amadio 和 Cardelli（1993）的子类型检查算法。它计算的关系与 $op(italic("subtype"))$ 相同，效率却低得多，因为在 $arrow$ 和 $times$ 情形的不同递归调用之间，它没有记住已确定满足子类型关系的类型对。这一看似无害的改动导致递归调用次数激增：$op(italic("subtype"))$ 的递归调用次数与两个参数类型的子表达式总数的平方成比例（检视引理 21.9.8 和命题 21.9.11 的证明可知），而 $op(italic("subtype"))^("ac")$ 的调用次数却是指数级的。

#rule-figure("21-5", [Amadio 和 Cardelli 的子类型算法], [])[
```
subtypeᵃᶜ(A,S,T) =
  若 (S,T) ∈ A，返回 true
  否则令 A₀ = A ∪ {(S,T)}
    若 T = Top，返回 true
    否则若 S = S₁×S₂ 且 T = T₁×T₂，
      返回 subtypeᵃᶜ(A₀,S₁,T₁) 且 subtypeᵃᶜ(A₀,S₂,T₂)
    否则若 S = S₁→S₂ 且 T = T₁→T₂，
      返回 subtypeᵃᶜ(A₀,T₁,S₁) 且 subtypeᵃᶜ(A₀,S₂,T₂)
    否则若 S = μX.S₁，返回 subtypeᵃᶜ(A₀,[X ↦ μX.S₁]S₁,T)
    否则若 T = μX.T₁，返回 subtypeᵃᶜ(A₀,S,[X ↦ μX.T₁]T₁)
    否则返回 false
```
]

下面的例子清楚展示了 $op(italic("subtype"))^("ac")$ 的指数行为。如下归纳地定义类型族 $S_n$、$T_n$：
$ S_0 &= mu X . "Top" times X & wide S_(n+1) &= mu X . X arrow S_n \
 T_0 &= mu X . "Top" times ("Top" times X) & wide T_(n+1) &= mu X . X arrow T_n . $

#let subac = $op(italic("subtype"))^("ac")$
$S_n$、$T_n$ 各仅含一处 $S_(n-1)$、$T_(n-1)$，因此展开缩写后，它们的大小与 $n$ 成线性关系。然而，检查 $S_n "<:" T_n$ 会生成指数规模的推导，可以由如下递归调用序列看出：
$ subac(emptyset,S_n,T_n)
 &= subac(A_1,S_n arrow S_(n-1),T_n) \
 &= subac(A_2,S_n arrow S_(n-1),T_n arrow T_(n-1)) \
 &= subac(A_3,T_n,S_n) and underline(subac(A_3,S_(n-1),T_(n-1))) \
 &= subac(A_4,T_n arrow T_(n-1),S_n) and dots \
 &= subac(A_5,T_n arrow T_(n-1),S_n arrow S_(n-1)) and dots \
 &= subac(A_6,S_n,T_n) and underline(subac(A_6,T_(n-1),S_(n-1))) and dots \
 &= dots $
其中
$ A_1 &= lr(\{(S_n,T_n)\}) \
 A_2 &= A_1 union lr(\{(S_n arrow S_(n-1),T_n)\}) \
 A_3 &= A_2 union lr(\{(S_n arrow S_(n-1),T_n arrow T_(n-1))\}) \
 A_4 &= A_3 union lr(\{(T_n,S_n)\}) \
 A_5 &= A_4 union lr(\{(T_n arrow T_(n-1),S_n)\}) \
 A_6 &= A_5 union lr(\{(T_n arrow T_(n-1),S_n arrow S_(n-1))\}). $

注意，最初的调用 $subac(emptyset,S_n,T_n)$ 引发了两个带下划线的递归调用，形式与它相同，涉及的是 $S_(n-1)$ 和 $T_(n-1)$。它们又将各自引发两个涉及 $S_(n-2)$ 和 $T_(n-2)$ 的递归调用，如此下去。因此，递归调用总数与 $2^n$ 成比例。

== 21.11　同构递归类型的子类型关系 <tapl-21-11>

§20.2 提到，有些递归类型系统采用同构递归表述，递归类型的折叠和展开由项构造子 `fold` 和 `unfold` 显式见证。在这些语言中，μ 类型构造子是“刚性的”，即它在类型中的位置会影响属于该类型的项的使用方式。

若向同构递归语言加入子类型，μ 构造子的刚性也会影响子类型关系。本章大部分内容所依据的“展开至极限，再求子类型”的直觉不再适用，必须直接定义涉及递归类型的子类型规则。

同构递归子类型最常见的定义是 *Amber 规则*，因 Cardelli 的 Amber 语言（1986）使之广为人知而得名。
$ frac(Sigma comma X "<:" Y tack.r S "<:" T, Sigma tack.r mu X . S "<:" mu Y . T) quad ("S-Amber") $

这条规则可以直观地理解为：“要证明在一组假设 $Sigma$ 下 $mu X . S$ 是 $mu Y . T$ 的子类型，只须在额外的假设 $X "<:" Y$ 下证明 $S "<:" T$。”#footnote[注意，与大多数两侧皆含绑定构造的规则（例如图 26-1 的 S-All）不同，本规则要求在应用前先将绑定变量 $X$ 和 $Y$ 重命名为*不同*的名字。]这里的 $Sigma$ 只是递归变量对组成的集合，记录已经考察过的递归类型对。这些假设由另一条子类型规则使用：
$ frac((X "<:" Y) in Sigma, Sigma tack.r X "<:" Y) quad ("S-Assumption") $
若当前已假设 $X "<:" Y$，就可以据此给出结论 $X "<:" Y$。

实际上，在第 16 章通常的子类型算法中加入这两条规则，并扩展其余规则，使之将 $Sigma$ 从前提传至结论，就得到一个与图 21-5 的 $op(italic("subtype"))^("ac")$ 有些相似的算法，$Sigma$ 在此扮演 $A$ 的角色。差别在于：（1）仅当 `<:` *两侧*同时为递归类型时，才“展开”它们；（2）不将递归类型代入其主体，而是让递归变量原样保留，由此很容易看出算法终止。

名义类型系统（例如第 19 章的 Featherweight Java）里的子类型规则与 Amber 规则关系密切。

*21.11.1　习题〔推荐，★★〕*　找出递归类型 $S$ 与 $T$，使等价递归定义下 $S "<:" T$ 成立，用 Amber 规则却不能推出。□

== 21.12　注记 <tapl-21-12>

本章基于 Gapeyev、Levin 和 Pierce（2000）的教程性文章。

余归纳的背景知识见 Barwise 和 Moss 的《恶性循环》（1996）、Gordon 关于余归纳与函数式编程的教程（1995），以及 Milner 和 Tofte 关于程序设计语言语义中余归纳的阐释性文章（1991a）。关于单调函数与不动点的基本知识见 Aczel（1977）以及 Davey 和 Priestley（1990）。

计算机科学中使用余归纳证明法可追溯至 20 世纪 70 年代，例如 Milner（1980）和 Park（1981）关于并发的工作；另见 Arbib 和 Manes（1975）对自动机理论中对偶性的范畴论讨论。但数学家早在更久以前便已熟知归纳的对偶形式（即“余”形式），例如在泛代数和范畴论中均有明确发展。Aczel（1988）关于非良基集合的奠基性著作中包含一段简短的历史综述。

Amadio 和 Cardelli（1993）给出了递归类型的第一个子类型算法。他们的论文定义了三种关系，即无穷树的包含关系、检查 μ 类型间子类型关系的算法，以及 μ 类型上的一个参照子类型关系，它定义为一组声明式推理规则的最小不动点。他们证明这三者等价，并将其与基于部分等价关系的模型构造联系起来。论文没有使用余归纳，而是引入无穷树的有限近似这一概念来对无穷树进行推理；这一概念在许多证明中起着关键作用。

Brandt 和 Henglein（1997）揭示了 Amadio 和 Cardelli 系统内在的余归纳本质，给出子类型关系的一种新的归纳公理化，相对于 Amadio 和 Cardelli 的关系满足可靠性与完备性。该公理化中所谓的 Arrow/Fix 规则体现了系统的余归纳性质。论文介绍了一种一般方法，可以为天然以余归纳方式定义的关系导出归纳公理化，并详细证明了一个子类型算法的终止性。本章 §21.9 正是紧随该证明展开的。Brandt 和 Henglein 证明其算法的复杂度为 $O(n^2)$。

Kozen、Palsberg 和 Schwartzbach（1993）观察到正则递归类型对应于带标号状态的自动机，由此得到一个优雅的二次时间子类型算法。他们定义了两个自动机的积，由此得到的常规词自动机接受某个词，当且仅当原自动机对应的两个类型不满足子类型关系。此时用线性时间的判空测试即可解决子类型问题。结合积构造的二次时间复杂度，以及从类型到自动机的线性时间转换，总复杂度为二次时间。

Hosoya、Vouillon 和 Pierce（2001）采用一种相关的自动机理论方法，给出一个针对 XML 处理应用调优的子类型算法，其中（带并类型的）递归类型与树自动机相对应。

Jim 和 Palsberg（1999）研究带子类型与递归类型的语言的类型重建（见第 22 章）。与本章一样，他们以余归纳看待无穷树上的子类型关系，并将子类型检查算法解释成从给定类型对出发构造最小模拟（用我们的术语即 consistent set）的过程。他们定义了类型上关系的 *consistency* 与 *P1 闭包*，分别对应本章的 consistent 性质和可达集。

#quote(block: true, attribution: [Saul Gorn])[只要想得足够久，你就会看出这是显然的。]
