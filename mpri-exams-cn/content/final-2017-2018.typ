#import "../exam.typ": *

#let Derive = math.op("Derive")
#let zero = math.bold("0")
#let er(top, bot) = math.class("relation", math.attach(sym.triangle.stroked.r, t: top, b: bot))
#let bullet = sym.bullet

#exam([静态微分],
  kind: [MPRI 2-4 课程期末考试],
  date: [2017/03/09],
  duration: [3 小时],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。题目没有要求时，不必给出理由。#footnote[译注　原卷为英法双语对照，此处据英文译出。]])

== 动机

设 $A$ 是一个集合。$A$ 上的一个_变化结构_（change structure），记作 $hat(A)$，是满足以下条件的四元组 $(A, Delta, plus.o, minus.o)$：
- 若 $a in A$，则 $Delta(a)$ 是 $a$ 上合法变化的集合。
- 若 $a in A$ 且 $d a in Delta(a)$，则 $a plus.o d a in A$。
- 若 $a_1, a_2 in A$，则 $a_2 minus.o a_1 in Delta(a_1)$。
- _更新–填补律_（update-fill law）：对任意 $a_1, a_2$，有 $a_1 plus.o (a_2 minus.o a_1) = a_2$。

下文用 $Delta_(hat(A))$、$plus.o_(hat(A))$ 和 $minus.o_(hat(A))$ 表示四元组 $hat(A)$ 的相应分量。为简洁起见，能从上下文推知时，我们可能省略这些下标。此外，若 $f$ 和 $g$ 是函数，记号 $f = g$ 表示外延相等，_即_ $(f = g) <-> (forall x, f space x = g space x)$。

#question[
  用你选择的程序设计语言，给出一个忠实地翻译上述变化结构定义的类型化接口。这个接口必须尽可能精确，即使为此要用到依赖类型。
]

我们为自然数类型 $NN$ 提出如下变化结构 $hat(NN)$：
$
  Delta(n) & |-> {d n : ZZ | n + d n >= 0} \
  m plus.o d n & |-> m + d n \
  m minus.o n & |-> m - n
$

#question[
  论证这个定义的合法性：证明运算 $plus.o$ 和 $minus.o$ 是良定义的，并且“更新–填补律”成立。
]

#question[
  设 $hat(A)$（相应地 $hat(B)$）是 $A$（相应地 $B$）上的变化结构。为笛卡儿积 $A times B$ 给出一个变化结构 $hat(A times B)$，并论证你的答案的合法性。
]

#question[
  设 $hat(A)$（相应地 $hat(B)$）是 $A$（相应地 $B$）上的变化结构。为不交并 $A + B$ 给出一个变化结构 $hat(A + B)$。不必论证你的答案的合法性。
]

设 $f$ 是类型为 $A -> B$ 的函数。我们把满足下式的任意项 $f'$ 称为 $f$ 的_导数_（derivative）：
$ f space (a plus.o_(hat(A)) d a) = f space a plus.o_(hat(B)) f' space a space d a $
其中 $a in A$，$d a in Delta(a)$。换句话说，二元函数 $f'$ 计算出：为了顾及输入的变化 $d a$，应当对计算 $f$ 的结果施加怎样的更新。

#question[
  给出函数 $sans("sum") : NN -> NN$ 的一个导数，其中 $sans("sum") space n = Sigma_(k=0)^n k$。按照问题 1 中给出的接口，写出它的类型签名。
]

下文用 $zero_a$ 表示值 $a$ 上的零变化，即 $a minus.o a$。

== 函数的变化结构

设 $hat(A)$（相应地 $hat(B)$）是 $A$（相应地 $B$）上的变化结构。我们为类型为 $A -> B$ 的函数定义变化结构 $hat(A -> B)$，它是如下的四元组 $(A -> B, Delta, plus.o, minus.o)$：
- 对 $f in A -> B$，$Delta(f)$ 定义为满足以下等式的函数 $d f in (a : A) -> Delta_(hat(A))(a) -> Delta_(hat(B))(f space a)$ 的集合：
  $ f space a plus.o_(hat(B)) d f space a space d a = f space (a plus.o_(hat(A)) d a) plus.o_(hat(B)) d f space (a plus.o_(hat(A)) d a) space zero_(a plus.o_(hat(A)) d a) $
- $(f plus.o d f) space a = f space a plus.o_(hat(B)) d f space a space zero_a$
- $(g minus.o f) space a space d a = g space (a plus.o d a) minus.o_(hat(B)) f space a$

#question[
  证明 $g minus.o f in Delta(f)$。
]

#question[
  论证变化结构 $hat(A -> B)$ 的合法性。
]

#question[
  证明 $(f plus.o d f) space (a plus.o d a) = f space a plus.o d f space a space d a$。
]

#question[
  证明对任意函数 $f$，$zero_f$ 是 $f$ 的一个导数。
]

== 变化的弱类型化

变化结构上的运算用依赖类型来规定是很自然的，但要保证这些运算都以良类型的方式使用可能相当费力，这妨碍了这种方法扩展到更大的规模。

#question[
  设 $n$ 是一个自然数。按照问题 1 中引入的接口及其在问题 2 中对自然数的实例化，以下变化在什么条件下是良类型的？
  $ (sans("sum") space n) plus.o (-42) $
]

因此，我们研究增量程序的一种弱类型化处理，着眼于在简单类型 $lambda$ 演算中应用变化结构。

我们先定义简单类型和上下文的语法：
$
  tau & ::= iota && quad "基类型" #h(4em) && Gamma & ::= epsilon.alt && quad "空上下文" \
  & #h(0.6em) | #h(0.6em) tau -> tau && quad "函数类型" && & #h(0.6em) | #h(0.6em) Gamma, x : tau && quad "上下文扩展"
$
以及如下定义的类型族 $nabla : star => star$：
$
  nabla(iota) & = nabla_iota \
  nabla(tau_1 -> tau_2) & = tau_1 -> nabla(tau_1) -> nabla(tau_2)
$
正如这个定义所暗示的，每个基类型 $iota$ 都带有其变化类型 $nabla_iota$ 和两个运算：
$
  plus.o_iota & : iota -> nabla_iota -> iota \
  minus.o_iota & : iota -> iota -> nabla_iota
$
我们把 $nabla$ 如下扩展到类型环境：
$
  nabla(epsilon.alt) & = epsilon.alt \
  nabla(Gamma; (x : tau)) & = nabla(Gamma); d x : nabla(tau)
$
对任意类型 $tau$，我们把四元组 $(tau, nabla(tau), plus.o_tau, minus.o_tau)$ 称为_擦除的变化结构_（erased change structure），记作 $tilde(tau)$。

#question[
  简单类型的表述在什么意义上没能刻画变化结构的不变式？
]

== STLC 中的静态微分

我们引入如下的项语法：
$
  t & ::= x && quad "变量" \
  & #h(0.6em) | #h(0.6em) c && quad "常量" \
  & #h(0.6em) | #h(0.6em) t space t && quad "应用" \
  & #h(0.6em) | #h(0.6em) lambda x. t && quad "抽象"
$
对给定的项，我们假定由 $lambda$ 绑定的变量两两不同。

函数 $Derive(t)$ 是一个按 $t$ 的结构归纳定义的程序变换，其目的是构造导数的一个高效实现：
$
  Derive(x) & = d x \
  Derive(lambda x. t) & = lambda x space d x. Derive(t) \
  Derive(t space u) & = Derive(t) space u space (Derive(u)) \
  Derive(c) & = delta_c
$
正如这个定义所暗示的，我们假定每个常量 $c : tau$ 都关联着一个导数 $delta_c : nabla(tau)$。实际上，正是这些常量的导数驱动着增量化：$Derive(t)$ 的作用是以组合的方式，把这种增量化沿 $lambda$ 演算的各个构造传递下去。

#question[
  对以下项应用这个变换：
  $ lambda f space x. f space x $
]

#question[
  设 $f$ 是如下函数：
  $ f eq.def (lambda f x. f space x) space sans("sum") $
  解释为什么 $Derive(f)$ 比如下定义的 $f$ 的朴素导数 $f'$ 更高效（就所做的加法次数而言）：
  $ f' eq.def lambda x space d x. f space (x plus.o d x) minus.o f space x $
]

#question[
  设 $Gamma tack t : tau$。把“$Derive(t)$ 是良类型的”这一事实形式化并加以证明。
]

== STLC 的微分语义

正如问题 11 所示，存在一些简单类型的项，它们执行良类型的变化，代价是只是部分定义的。因此，我们必须加强蕴涵变换 $Derive(bullet)$ 正确性的假设。

正确性命题基于简单类型 $lambda$ 演算的一种指称语义，称为微分语义。借助这种语义，我们可以刻画哪些 $lambda$ 演算的项由 $Derive(bullet)$ 得到的导数是有定义的。

我们用 $sem(bullet)$ 表示 $lambda$ 项的标准解释：如课上所见，它是一个函数，把 $lambda$ 演算的每个项映射到它在类型论中作为一个项的解释。我们还考虑一个把简单类型 $lambda$ 项解释到类型论中的微分解释函数，记作 $d sem(bullet)$。这个微分解释以值标识符的环境 $rho$ 和变化标识符的环境 $d rho$ 为参数，而 $lambda$ 项的标准解释只以环境 $rho$ 为参数。环境的语法如下：
$
  rho & ::= epsilon.alt && quad "空的值环境" \
  & #h(0.6em) | #h(0.6em) rho; (x = v) && quad "用 " x " 的指称扩展 " rho \
  d rho & ::= epsilon.alt && quad "空的变化环境" \
  & #h(0.6em) | #h(0.6em) d rho; (d x = d v) && quad "用 " d x " 的指称扩展 " d rho
$
对每个基类型 $iota$，给定一个集合 $I_iota$，其元素是 $iota$ 的居留元的指称。我们还假定这个集合带有一个变化结构 $hat(I_iota)$，使得 $forall v in I_iota, Delta_(hat(I_iota)) v subset.eq sem(nabla_iota)$。

最后，对每个常量 $c$，给定一个标准解释 $C$。注意，由于常量没有自由变量，常量 $c$ 的微分解释是 $zero_C$。这个微分解释必须与 $delta_c$ 的标准解释一致，_即_ $zero_C = sem(delta_c)$。

微分解释函数按项的结构归纳定义如下：
$
  d sem(x) space rho space d rho & = d rho(x) \
  d sem(lambda x. t) space rho space d rho & = lambda v space d v. d sem(t) space (rho; x = v) space (d rho; d x = d v) \
  d sem(t space u) space rho space d rho & = (d sem(t) space rho space d rho) space (sem(u) space rho) space (d sem(u) space rho space d rho) \
  d sem(c) space rho space d rho & = zero_C
$

#question[
  回顾简单类型 $lambda$ 演算中简单类型、类型环境和项的 $sem(bullet)$ 的定义。
]

微分语义的正确性表述如下：

#lemma[若 $Gamma tack t : tau$，则 $d sem(t)$ 是 $sem(t)$ 的一个导数。]

#question[
  为了使引理 1 有意义，必须在环境上引入一个变化结构。设 $rho in sem(Gamma)$。定义 $d rho in d sem(Delta_Gamma (rho))$ 以及相应的运算 $plus.o$ 和 $minus.o$。
]

#question[
  给出引理 1 的证明。
]

== 变换的正确性

为了证明变换 $Derive(bullet)$ 的正确性，我们必须证明 $sem(Derive(t))$ 与 $d sem(t)$ 一致。

设 $Gamma tack t : tau$。注意，对任意 $rho in sem(Gamma)$ 和 $d rho' in sem(nabla(Gamma))$，有 $sem(Derive(t)) space (rho; d rho') in sem(nabla(tau))$；而对任意 $d rho in d sem(Delta_Gamma (rho))$，有 $d sem(t) space rho space d rho in d sem(Delta_tau (v))$，其中 $v$ 是对 $sem(t) space rho$ 求值所得的某个值。

如前所述，$sem(nabla(tau))$ 中存在一些居留元，它们不是 $d sem(Delta_tau (v))$ 的合法变化。我们希望只关注 $sem(nabla(tau))$ 中那些是 $d sem(Delta_tau (v))$ 的居留元的_擦除_的居留元。为此，我们定义如下的逻辑关系：

#definition[
  设 $d v in d sem(Delta_tau (v))$，$d v' in sem(nabla(tau))$。如果以下两个条件之一成立，我们就说 $d v'$ 是 $d v$ 的擦除，记作 $d v er(v, tau) d v'$：
  - $tau$ 是基类型，且 $d v = d v'$。
  - $tau = tau_1 -> tau_2$，并且对所有满足 $d w er(w, tau_1) d w'$ 的 $w$、$d w$ 和 $d w'$，有 $d v space w space d w er(v space w, tau_2) d v' space w space d w'$。
]

#question[
  证明如下性质：

  #lemma[若 $d v er(v, tau) d v'$，则 $v plus.o d v = v plus.o d v'$。]
]

我们自然地把擦除关系扩展到环境上。

#question[
  证明如下性质：

  #lemma[若 $Gamma tack t : tau$ 且 $d rho er(rho, "") d rho'$，则 $d sem(t) space rho space d rho er(sem(t) space rho, tau) sem(Derive(t)) space (rho; d rho')$。]
]

#question[
  证明如下正确性定理：

  #theorem[设 $f : tau_1 -> tau_2$ 是一个闭项。对类型为 $tau_1$ 的任意闭项 $t$，以及类型为 $nabla(tau_1)$ 的任意闭变化项 $d t'$，若对某个 $d t : Delta_(tau_1)(t)$ 有 $d t er(t, tau_1) d t'$，则 $sem(f space (t plus.o d t)) = sem(f space t plus.o Derive(f) space t space d t')$。]
]

#question[
  这个正确性证明有什么局限？特别地，它是否适用于具有一般递归的程序设计语言？提出另一种证明技术，使我们能在部分性（partial）的设定下证明这一结果。
]

尽管由 $Derive(bullet)$ 产生的项是高效的，它对应用的处理却不完全令人满意。事实上，如果假定我们已经计算过“$t space u$”，那么 $Derive(t space u)$（它等于“$Derive(t) space u space (Derive(u))$”）所做的计算又把 $u$ 重新计算了一遍。

#question[
  提出一种消除导数中这一低效之处的方法。
]
