#import "../common.typ": *

= 类型重建

#let cg(..x) = {
  let p = x.pos()
  let body = if p.any(a => type(a) == array) {
    p.map(a => if type(a) == array { a.join($, $) } else { a }).join($; $)
  } else { p.join($, $) }
  $lr(⟪ #body ⟫)$
}
#let hl(x) = box(fill: rgb("#d4f7d4"), inset: 3pt, x)

== 引言

我们一直把类型系统看作关于类型环境、项和类型的三元_谓词_。到目前为止，我们关心的是类型系统的_逻辑_性质，即主体归约和进展性。然而，还应当研究它的_算法_性质：一个项是否良类型，是可判定的吗？

我们已经看到了三个表达力递增的类型系统：简单类型 $lambda$-演算、ML 和 System #sf[F]。每个系统我们都给出了显式类型和隐式类型两个版本，并借助类型擦除语义展示了两者之间的密切对应。

我们论证过，研究语言的元理论性质时，显式类型版本往往更方便。那么，检查程序是否良类型时应当使用哪个版本？也就是说，应当用哪种语言来编写程序？

定型判断是_归纳定义的_，因此，要证明它的某个特定实例成立，就要给出一个_定型推导_。定型推导本质上就是_每个_节点都标注了类型的程序。_检查_一个定型推导是否正确通常很容易：基本上只要检查类型之间的等式。然而，定型推导过于冗长，人难以驾驭！要求每个节点都有类型标注是不切实际的。

一种更实用、更常见的做法是，只要求程序员写出足够的标注，使类型能够_自底向上_重建出来。换句话说，我们要为定型规则找到一种_算法解读_：在判断 $Gamma tack M : tau$ 中，参数 $Gamma$ 和 $M$ 是_输入_，而参数 $tau$ 是_输出_。此外，定型规则应当满足：结论中作为输出出现的类型，要么在某个前提中作为输出出现，要么在结论中作为输入出现；而前提中的输入应当来自结论的输入或其他前提的输出。

这样就永远不需要猜测类型，只需从定型上下文中查出类型、将类型实例化，或检查类型是否相等。定型规则的显式类型表述正是如此。这也是 Pascal、C、C++、Java _等_语言的传统做法：过程的形式参数和局部变量都显式给出类型，表达式的类型则自底向上合成。

然而，这带来大量冗余：_所有_函数的参数都需要标注，即使从上下文一眼就能看出它们的类型。作为原语的 let 绑定、递归定义、和类型的注入也都需要标注。语言越丰富，需要类型标注的构造就越多，_例如_类型应用和类型抽象。类型标注很快就会使代码变得晦涩，大型的显式类型项也冗长得让人难以驾驭！因此，用隐式类型版本编程更有吸引力。

对简单类型 $lambda$-演算和 ML，这确实可行：_即使不提供任何类型标注，一个项是否良类型也是可判定的_！我们首先介绍简单类型 $lambda$-演算的类型推断，并趁它简单引入类型约束，作为连接定型规则与类型推断算法的中间层。然后扩展类型约束，用于 #sf[ML] 的类型推断。

对于 System #sf[F]，类型推断是不可判定的。但用显式类型 System #sf[F] 编程并不现实，所以仍然必须做一定程度的类型重建。这种算法通常是不完备的，_即_它会拒绝某些也许其实是良类型的项；但用户总可以补充更多标注，至少完全标注的版本只要良类型，就一定会被接受。我们将非常简要地介绍 System #sf[F] 中类型重建的几种技术。

== 简单类型 $lambda$-演算的类型推断

简单类型 $lambda$-演算的类型推断算法源自 Hindley。算法背后的思想很简单。由于简单类型 $lambda$-演算是_语法制导的_类型系统，一个未标注的项决定了一个与之同构的_候选定型推导_，其中所有类型都是未知的，用互不相同的_类型变量_表示。要使候选推导成为真正有效的定型推导，必须把每个类型变量实例化为一个类型，并使这些类型满足某些_相等约束_。例如，在应用节点处，实参的类型必须与函数的定义域类型相匹配。#footnote[译注　原文作“the type of the operator must match the domain type of the operator”（算子的类型必须与算子的定义域类型相匹配），显系笔误，此处按文意译出。]

因此，简单类型 $lambda$-演算的类型推断分解为_约束生成_和随后的_约束求解_。简单类型是_一阶项_。因此，求解一组简单类型之间的等式就是_一阶合一_。一阶合一可以在拟线性时间内增量地完成，并具有特别简单的 #emph[solved form]。

=== 约束 <gloss-ground-type>

约束生成阶段与约束求解阶段之间的接口是_约束语言_。它是一种_逻辑_：一套_语法_，加上在某个模型中的_解释_。

有两个语法类别：_类型_和_约束_。
$
  tau & ::= alpha | F space g \
  C & ::= tru | fls | tau = tau | C and C | exists alpha. C
$
类型要么是_类型变量_ $alpha$，要么是_类型构造子_ $F$ 的应用，其中 $g$ 是长度等于 $F$ 的元数的类型序列。类型构造子有 #sf[unit]、$times$、$+$、$->$ 等。原子约束是真、假，或类型之间的_等式_。复合约束通过_合取_和对类型变量的_存在量化_在原子约束之上构造。

#fig(caption: [简单类型 $lambda$-演算的约束生成])[
  $
    cg(Gamma tack x : tau) & = quad Gamma(x) = tau \
    cg(Gamma tack lambda x. a : tau) & = quad exists alpha_1 alpha_2. (cg(Gamma, x : alpha_1 tack a : alpha_2) and tau = alpha_1 -> alpha_2) && quad "若" alpha_1, alpha_2 fresh Gamma, tau \
    cg(Gamma tack a_1 space a_2 : tau) & = quad exists alpha. (cg(Gamma tack a_1 : alpha -> tau) and cg(Gamma tack a_2 : alpha)) && quad "若" alpha fresh Gamma, tau
  $
] <fig-cg-stlc>

约束在 Herbrand 域中解释，也就是在所有 #emph[ground type] 构成的集合中解释：
$ gt ::= F space arrow(gt) $
ground type 不含变量。这一定义的基础情形是 $F$ 的元数为零。我们假定至少有一个元数为零的构造子，以保证模型非空。#emph[ground assignment] $phi.alt$ 是从类型变量到 ground type 的全映射。ground assignment 可以同态地扩展为从类型到 ground type 的全映射。

约束的解释采取判断的形式 $phi.alt tack C$，读作：_$phi.alt$ 满足 $C$_，或 _$phi.alt$ 是 $C$ 的一个解_。这一判断归纳定义如下：
#rules(
  rule($phi.alt tack tru$),
  rule($phi.alt tau_1 = phi.alt tau_2$, $phi.alt tack tau_1 = tau_2$),
  rule($phi.alt tack C_1$, $phi.alt tack C_2$, $phi.alt tack C_1 and C_2$),
  rule($phi.alt[alpha |-> gt] tack C$, $phi.alt tack exists alpha. C$),
)
约束 $C$ 是_可满足的_，当且仅当存在一个满足 $C$ 的 ground assignment $phi.alt$。$C_1$ 和 $C_2$ 的解相同时，记作 $C_1 equiv C_2$。问题_“给定约束 $C$，$C$ 可满足吗？”_就是_一阶合一_。

定义一个从_候选判断_到约束的映射 $cg(Gamma tack a : tau)$（如#ref(<fig-cg-stlc>) 所示），就把类型推断化归为约束求解。由于使用了存在量化，$cg(Gamma tack a : tau)$ 中自由出现的名字都在 $Gamma$ 或 $tau$ 中自由出现。这样，新鲜性附加条件就始终是_局部的_，不必非形式地要求类型变量“全局新鲜”。

=== 一个详细的例子 <gloss-ground-typing>

我们来对闭项 $lambda f x y. (f space x, space f space y)$ 进行类型推断。问题是_构造_并_求解_约束
$cg(emptyset tack lambda f x y. (f space x, space f space y) : alpha_0)$，记为 $C$。这两项任务可以交织进行，对人来说这样更容易；机器则可以分成先后两个阶段，先生成，再求解。分阶段有几个好处：源语言的复杂性由约束生成处理，求解不必理会，因此代码更简单、更易于维护；此外，向语言添加新的构造（一般而言）不需要新的约束形式，因而可以原样复用求解算法。

求解约束，就是为 $alpha_0$ 找出所有满足该约束的 ground assignment。通常的做法是把约束依次变换为一系列等价约束，直到得到一个显然可满足、并能直接读出解的约束。

对三个 $lambda$-抽象生成约束，我们得到：
$
  C quad = quad exists alpha_1 alpha_2. lr(( mat(delim: #none, align: #left,
    exists alpha_3 alpha_4. lr(( display(mat(delim: #none, align: #left,
      exists alpha_5 alpha_6. lr(( display(mat(delim: #none, align: #left,
        cg(f : alpha_1; x : alpha_3; y : alpha_5 tack (f space x, space f space y) : alpha_6);
        alpha_4 = alpha_5 -> alpha_6)) ));
      alpha_2 = alpha_3 -> alpha_4)) ));
    alpha_0 = alpha_1 -> alpha_2) ))
$
下面，令 $Gamma$ 代表 $(f : alpha_1; x : alpha_3; y : alpha_5)$。我们可以用如下规则把存在量词向上提：
#tagged([若 $alpha fresh C_2$], hl($(exists alpha. C_1) and C_2 quad equiv quad exists alpha. (C_1 and C_2)$))
因此，提升 $alpha_3$ 和 $alpha_4$，再两次提升 $alpha_5$ 和 $alpha_6$，我们得到：
$
  C equiv exists alpha_1 alpha_2 alpha_3 alpha_4 alpha_5 alpha_6. lr(( mat(delim: #none, align: #left,
    cg(Gamma tack (f space x, space f space y) : alpha_6);
    alpha_4 = alpha_5 -> alpha_6 quad and quad alpha_2 = alpha_3 -> alpha_4 quad and quad alpha_0 = alpha_1 -> alpha_2) ))
$
如果一个类型变量有定义等式，就可以用如下规则消去：
#tagged([若 $alpha fresh tau$], hl($exists alpha. (C and alpha = tau) quad equiv quad [alpha |-> tau] C$))
依次消去 $alpha_4$ 和 $alpha_2$，我们得到：
$
  C equiv exists alpha_1 alpha_3 alpha_5 alpha_6. lr(( mat(delim: #none, align: #left,
    cg(Gamma tack (f space x, space f space y) : alpha_6);
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_6) ))
$
现在我们对序对生成约束，提升由此产生的存在量词，并消去一个类型变量（$alpha_6$）。
$
  C equiv exists lr({ mat(delim: #none, alpha_1 alpha_3 alpha_5; alpha_6 alpha_7 alpha_8) }). lr(( mat(delim: #none, align: #left,
    cg(Gamma tack f space x : alpha_7);
    cg(Gamma tack f space y : alpha_8);
    alpha_7 times alpha_8 = #text(fill: red, $alpha_6$) ;
    alpha_1 -> alpha_3 -> alpha_5 -> #text(fill: red, $alpha_6$) = alpha_0) ))
  equiv exists lr({ mat(delim: #none, alpha_1 alpha_3 alpha_5; alpha_7 alpha_8) }). lr(( mat(delim: #none, align: #left,
    cg(Gamma tack f space x : alpha_7);
    cg(Gamma tack f space y : alpha_8);
    alpha_1 -> alpha_3 -> alpha_5;
    quad -> alpha_7 times alpha_8 = alpha_0) ))
$
我们来看第一个应用，对变量 $f$ 和 $x$ 生成约束（回想 $Gamma$ 代表 $(f : alpha_1; x : alpha_3; y : alpha_5)$），并消去一个类型变量（$alpha_9$）：
$
  C_1 = cg(Gamma tack f space x : alpha_7) = exists alpha_9. lr(( mat(delim: #none, align: #left,
    cg(Gamma tack f : alpha_9 -> alpha_7); cg(Gamma tack x : alpha_9)) ))
  = exists alpha_9. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_9 -> alpha_7; alpha_3 = alpha_9) ))
  equiv alpha_1 = alpha_3 -> alpha_7 = C_2
$
用如下规则，可以在上下文中应用这一化简：
#align(center, hl($C_1 equiv C_2 quad => quad cal(R)[C_1] equiv cal(R)[C_2]$))
我们得到：
$
  C equiv exists alpha_1 alpha_3 alpha_5 alpha_7 alpha_8. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_3 -> alpha_7;
    cg(Gamma tack f space y : alpha_8);
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_7 times alpha_8) ))
$
右边的应用可以类似地化简。
$
  C equiv exists alpha_1 alpha_3 alpha_5 alpha_7 alpha_8. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_3 -> alpha_7 quad and quad alpha_1 = alpha_5 -> alpha_8;
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_7 times alpha_8) ))
$
我们可以在 $alpha_1$ 处应用传递性和结构分解，并消去三个类型变量（$alpha_1$、$alpha_5$、$alpha_8$）：#footnote[译注　原文此式末尾有一个多余的字符“$z$”，已删去。]
$
  C & equiv exists alpha_1 alpha_3 alpha_5 alpha_7 alpha_8. lr(( mat(delim: #none, align: #left,
    alpha_1 = alpha_3 -> alpha_7 quad and quad alpha_3 = alpha_5 quad and quad alpha_7 = alpha_8;
    alpha_0 = alpha_1 -> alpha_3 -> alpha_5 -> alpha_7 times alpha_8) )) \
  & equiv exists alpha_3 alpha_7. (alpha_0 = (alpha_3 -> alpha_7) -> alpha_3 -> alpha_3 -> alpha_7 times alpha_7)
$
现在我们得到了一个 #emph[solved form]。总结一下，我们已经验证了如下等价：
$
  cg(emptyset tack lambda f x y. (f space x, space f space y) : alpha_0) equiv exists alpha_3 alpha_7. ((alpha_3 -> alpha_7) -> alpha_3 -> alpha_3 -> alpha_7 times alpha_7 = alpha_0)
$
因此，$lambda f x y. (f space x, space f space y)$ 的 ground type 恰好具有如下形式：
$ (gt_3 -> gt_7) -> gt_3 -> gt_3 -> gt_7 times gt_7 $
换句话说，$(alpha_3 -> alpha_7) -> alpha_3 -> alpha_3 -> alpha_7 times alpha_7$ 是
$lambda f x y. (f space x, space f space y)$ 的一个_主类型_。

#sf[OCaml] 语言实现了这一类型推断算法的一种形式：
```ocaml
# fun f x y -> (f x, f y);;
- : ('a -> 'b) -> 'a -> 'a -> 'b * 'b = <fun>
```
#sf[Standard ML] 和 #sf[Haskell] 也使用这一技术。

在简单类型 $lambda$-演算中，类型推断对_开_项同样有效。例如，项 $lambda x y. (f space x, space f space y)$ 有一个自由变量，即
$f$。类型推断问题是_构造_并_求解_约束 $cg(f : alpha_1 tack lambda x y. (f space x, space f space y) : alpha_2)$。这其实已经做过了……只有一点细微差别：$alpha_1$ 和 $alpha_2$ 现在是自由的，所以不能消去。

可以检验如下等价：
$
  cg(f : alpha_1 tack lambda x y. (f space x, space f space y) : alpha_2) equiv exists alpha_3 alpha_7. (alpha_1 = alpha_3 -> alpha_7 quad and quad alpha_2 = alpha_3 -> alpha_3 -> alpha_7 times alpha_7)
$
换句话说，$lambda x y. (f space x, space f space y)$ 的 ground typing 恰好具有如下形式：
$ ((f : gt_3 -> gt_7), space gt_3 -> gt_3 -> gt_7 times gt_7) $
回想一下，一个 typing 是由一个环境和一个类型组成的对。

=== 类型推断的可靠性与完备性

#definition(name: "Typing")[
  _一对 $(Gamma, tau)$ 是 $a$ 的一个 typing，当且仅当 $dom(Gamma) = fv(a)$ 且判断 $Gamma tack a : tau$ 有效。_
]

类型推断问题是判断一个项 $a$ 是否有 typing；若有，则进一步描述它的所有 typing。

只要换一个解释域，问题就归结为寻找项的 #emph[ground typing]。（为每个类型变量引入一个零元类型构造子，这样扩展后的域中的 ground typing 就与原来的域中的 typing 一一对应。）

#theorem(name: "可靠性与完备性")[
  $phi.alt tack cg(Gamma tack a : tau)$ 当且仅当 $phi.alt Gamma tack a : phi.alt tau$。
]

换句话说，假定 $dom(Gamma) = fv(a)$，$phi.alt$ 满足约束 $cg(Gamma tack a : tau)$ 当且仅当 $(phi.alt Gamma, phi.alt tau)$ 是 $a$ 的一个 ground typing。正向蕴涵是可靠性；逆向蕴涵是完备性。证明是对 $a$ 作结构归纳。#h(1fr) #text(size: 0.8em)[（证明见#pref("proof-cg-sound")）]

#exercise(name: "推荐")[写出证明的细节。]

#corollary[
  令 $fv(a) = {x_1, dots, x_n}$，其中 $n >= 0$。令 $alpha_0, dots, alpha_n$ 为两两不同的类型变量。则 $a$ 的 ground typing 由
  $((x_i : phi.alt alpha_i)_(i in 1..n), phi.alt alpha_0)$ 描述，其中 $phi.alt$ 取遍 $cg((x_i : alpha_i)_(i in 1..n) tack a : alpha_0)$ 的所有解。
]

#corollary[
  令 $fv(a) = emptyset$。则 $a$ 是良类型的，当且仅当 $exists alpha. cg(emptyset tack a : alpha) equiv tru$。
]

#fig(caption: [求解合一约束])[
  #let g(x) = text(fill: luma(140), x)
  $
    (exists macron(alpha). U_1) and U_2 & --> exists macron(alpha). (U_1 and U_2) && #h(4em) "（extrusion）" \
    & quad "若" macron(alpha) fresh U_2 \
    alpha = epsilon.alt and alpha = epsilon.alt' & --> alpha = epsilon.alt = epsilon.alt' && #h(4em) "（fusion）" \
    F space arrow(alpha) = F space g = epsilon.alt & --> arrow(alpha) = g and F space arrow(alpha) = epsilon.alt && #h(4em) "（decomposition）" \
    F space tau_1 space dots space tau_i space dots space tau_n = epsilon.alt & --> exists alpha. (alpha = tau_i and F space tau_1 space dots space alpha space dots space tau_n = epsilon.alt) && #h(4em) "（naming）" \
    & quad "若" tau_i "不是变量" and alpha fresh tau_1, dots, tau_n, epsilon.alt \
    F space g = F' space g' = epsilon.alt & --> fls && #h(4em) "（clash）" \
    & quad "若" F != F' \
    U & --> fls && #h(4em) "（出现检查）" \
    & quad "若" U "是循环的" \
    cal(U)[fls] & --> fls && #h(4em) "（error propag.）" \
    #g($alpha = alpha = epsilon.alt$) & #g($--> alpha = epsilon.alt$) && #h(4em) #g("（elim dupl.）") \
    #g($F space g$) & #g($--> tru$) && #h(4em) #g("（elim triv.）") \
    #g($U and tru$) & #g($--> U$) && #h(4em) #g("（elim true）")
  $
] <fig-unif>

=== 约束求解 <gloss-solved-form>

约束求解算法通常表述为一个（非确定性的）_约束重写规则_系统，它必须满足：归约保持约束的含义，_即_ $C_1 --> C_2$ 蕴涵 $C_1 equiv C_2$；归约终止；并且每个正规形要么是（字面上的）“#sf[false]”，要么是可满足的。正规形称为 #emph[solved form]。

我们的约束是一阶项上的等式，可以用一阶合一求解。合一算法本身也可以描述为约束求解。不过，为了描述高效的算法，我们先扩展约束的语法，按照 Pottier 和 Rémy (2005, §10.6) 的做法，用 _multi-equation_ 取代普通的二元等式：
$ U ::= tru | fls | epsilon.alt | U and U | exists macron(alpha). U $
multi-equation $epsilon.alt$ 是类型的多重集。其解释由下式给出
#rules(rule($forall tau in epsilon.alt, quad phi.alt tau = gt$, $phi.alt tack epsilon.alt$))
也就是说，$phi.alt$ 满足 $epsilon.alt$ 当且仅当 $phi.alt$ 把 $epsilon.alt$ 的所有成员映射到同一个 ground type。

化简规则见#ref(<fig-unif>)。（详细表述参见 Pottier 和 Rémy (2005, §10.6)。）最后三条灰色规则是 administrative rules，用来消去重复项和平凡约束。

出现检查定义如下：如果 $U$ 包含一个形如 $F space tau_1 dots beta dots tau_n = alpha = dots$ 的 multi-equation，就说 $alpha$（相对于 $U$）_支配_ $beta$。约束 $U$ 是_循环的_，当且仅当它的支配关系是循环的。循环约束不可满足：如果 $phi.alt$ 满足 $U$，而 $alpha$ 位于某个循环上，那么 ground type $phi.alt alpha$ 必定是它自身的真子项，矛盾。因此，出现检查这条重写规则保持约束的含义。

#emph[solved form] 要么是 #sf[false]，要么是 $exists macron(alpha). U$，其中 $U$ 是 multi-equation 的合取，每个 multi-equation 至多包含一个非变量项，任何两个 multi-equation 都没有公共变量，并且支配关系是无环的。每个不是 #sf[false] 的 solved form 都是可满足的：沿支配关系作良基递归，很容易构造出一个解。

#[*说明*] 把合一算法看作重写规则系统，既便于解释，也便于推理。

在实践中，人们沿用 Huet (1976) 的做法，在高效的_并查集_数据结构（Tarjan, 1975）之上实现一阶合一。其时间复杂度是拟线性的（_即_
额外因子按 Ackermann 函数的反函数增长）。

一阶项上的合一也可以在线性时间内完成，但算法更复杂、常数更大，实际表现反而不如拟线性时间算法。此外，类型是正则树时，拟线性时间算法只需去掉出现检查就同样适用；线性时间算法则只适用于有限树，因此在有等价递归类型时不能用来做类型推断。

#[*结束语*] 借助类型推断，_简洁_与_静态安全_可以兼得。此外，推断出的类型有时比程序员心中所想的_更一般_：类型推断有助于揭示意料之外的一般性。

== ML 的类型推断

#let wo = sym.without
#let bin = $binom(phi.alt, psi)$
#let kd = math.sans("def")
#let kl = math.sans("let")
#let ki = math.sans("in")
#let fresh-kw = math.sans("fresh")
#let List = math.sans("List")
Damas 和 Milner 类型系统的类型推断可以有两种表述：一种是 Milner 的经典算法 $cal(W)$ 或 $cal(J)$（Milner, 1978），细节参见 Pottier 的旧讲义（Pottier, 2002, §3.3）；另一种是基于约束的表述（Pottier and Rémy, 2005）。我们偏爱后者，但先简要回顾前者。

=== Milner 的算法 $cal(J)$ <gloss-most-general-unifier>

Milner 的算法 $cal(J)$ 接受一对 $Gamma tack a$，产生一个类型 $tau$，并使用两个全局变量 $cal(V)$ 和 $theta$。变量 $cal(V)$ 保存着无限多个可供取用的_新鲜类型变量_；$theta$ 是一个（以类型代换类型变量的）_幂等代换_，初始为恒等代换。原语 #sf[fresh] 定义为：
$
  #fresh-kw quad = quad sans("do") alpha in cal(V); quad sans("do") cal(V) <- cal(V) wo {alpha}; quad sans("return") alpha
$
算法 $cal(J)$ 以单子风格在#ref(<fig-algoj>) 中给出。该算法把等式的_生成_与_求解_混在一起。缺乏模块化带来若干弱点：证明更困难；正确性问题与效率问题没有清楚地分开（如果照字面实现，该算法在实践中是指数级的）；每添加一个语言构造，都要把等式求解再写一遍；引入子类型之类的推广也不容易。此外，算法 $cal(J)$ 使用的是_代换_，而不是_约束_。代换只是合一约束的 solved form 的一种近似。使用代换，就要用到_最一般合一子_（most general unifier，MGU）、_复合_和_限制_；使用约束，用到的则是_等式_、_合取_和_存在量化_。

#fig(caption: [#sf[ML] 的类型推断算法])[
  #set align(left)
  $
    cal(J)(Gamma tack x) & = kl forall alpha_1 dots alpha_n. tau = Gamma(x) \
    & quad sans("do") alpha'_1, dots, alpha'_n = #fresh-kw, dots, #fresh-kw \
    & quad sans("return") [alpha_i |-> alpha'_i]_(i=1)^n (tau) quad #emph[– 取一个新鲜实例] \
    cal(J)(Gamma tack lambda x. a_1) & = sans("do") alpha = #fresh-kw \
    & quad sans("do") tau_1 = cal(J)(Gamma; x : alpha tack a_1) \
    & quad sans("return") alpha -> tau_1 quad #emph[– 构成箭头类型] \
    cal(J)(Gamma tack a_1 space a_2) & = sans("do") tau_1 = cal(J)(Gamma tack a_1) \
    & quad sans("do") tau_2 = cal(J)(Gamma tack a_2) \
    & quad sans("do") alpha = #fresh-kw \
    & quad sans("do") theta <- sans("mgu")(theta(tau_1) = theta(tau_2 -> alpha)) compose theta \
    & quad sans("return") alpha quad #emph[– 求解] tau_1 = tau_2 -> alpha \
    cal(J)(Gamma tack kl x = a_1 ki a_2) & = sans("do") tau_1 = cal(J)(Gamma tack a_1) \
    & quad kl sigma = forall wo ftv(theta(Gamma)). theta(tau_1) quad #emph[– 泛化] \
    & quad sans("return") cal(J)(Gamma; x : sigma tack a_2)
  $
  （$forall wo macron(alpha). tau$ 对_除_ $macron(alpha)$ _之外_的所有类型变量进行量化。）
] <fig-algoj>

=== 基于约束的 ML 类型推断 <gloss-ground-instance>

Damas 和 Milner 类型系统的类型推断比一阶合一稍多一些：还涉及类型方案的_泛化_和_实例化_。因此必须丰富约束语言。我们分两步走：先仍在简单类型 $lambda$-演算之内，给出约束语言的一个变体；再在这一变体的基础上引入多态。

环境的_访问_和_构造_如果不由约束生成器处理，而是交给约束求解器，会怎样？也就是说，约束的语法如下：
$ C ::= dots | x = tau | kd x : tau ki C $
我们希望约束的解释使如下等价律成立：
$ kd x : tau ki C quad equiv quad [x |-> tau] C $
#sf[def] 形式就是一种_显式代换_。更确切地说，约束的新解释如下。与之前一样，赋值 $phi.alt$ 把类型变量 $alpha$ 映射到 ground type；此外，赋值 $psi$ 把项变量 $x$ 映射到 ground type。满足判断现在具有形式 $phi.alt, psi tack C$。值得关注的新规则是：
#rules(
  rule($psi x = phi.alt tau$, $phi.alt, psi tack x = tau$),
  rule($phi.alt, psi[x |-> phi.alt tau] tack C$, $phi.alt, psi tack kd x : tau ki C$),
)
（其余规则的改动只是在前提和结论中传递同一个 $psi$。）约束生成现在把表达式 $a$ 和类型 $tau$ 映射到约束 $cg(a : tau)$，不再需要参数 $Gamma$，其定义见#ref(<fig-cg-def>)。

#theorem(name: "可靠性与完备性")[
  设 $fv(a) = dom(Gamma)$。则 $phi.alt, phi.alt Gamma tack cg(a : tau)$ 当且仅当 $phi.alt Gamma tack a : phi.alt tau$。
]

#fig(caption: [带程序变量的约束])[
  $
    cg(x : tau) & = x = tau \
    cg(lambda x. a : tau) & = exists alpha_1 alpha_2. (kd x : alpha_1 ki cg(a : alpha_2) and alpha_1 -> alpha_2 = tau) \
    & quad "若" alpha_1, alpha_2 fresh a, tau \
    cg(a_1 space a_2 : tau) & = exists alpha. (cg(a_1 : alpha -> tau) and cg(a_2 : alpha)) \
    & quad "若" alpha fresh a_1, a_2, tau
  $
] <fig-cg-def>

#corollary[
  设 $fv(a) = emptyset$。则 $a$ 是良类型的，当且仅当 $exists alpha. cg(a : alpha) equiv tru$。
]

这一变体表明，约束语言的设计有一定_自由度_：改变设计，可以把工作从约束生成器_转移_到约束求解器，反之亦然。

#[*丰富约束*] 为了支持多态，我们必须扩展约束的语法，使变量 $x$ 表示的不只是一个 ground type，而是#emph[一组 ground type]。

然而，不能用类型方案 $forall macron(alpha). tau$ 来表示这些集合，因为只有求解约束才能得到这种化简形式。为了避免把约束生成与约束求解混在一起，我们使用包含约束的类型方案，称为_约束类型方案_。_约束_和_约束类型方案_的语法为：
$
  C & ::= #text(fill: luma(140), $tau = tau | C and C | exists alpha. C$) | x prec.eq tau | sigma prec.eq tau | kd x : sigma ki C \
  sigma & ::= forall macron(alpha)[C]. tau
$
$x prec.eq tau$ 和 $sigma prec.eq tau$ 都是_实例化约束_。引入后一种形式，是为了让语法在“用约束类型方案代换变量”之下封闭。与之前一样，$kd x : sigma ki C$ 是一种_显式代换_。

我们希望约束的解释使如下等价律成立：
$
  kd x : sigma ki C equiv [x |-> sigma] C #h(4em)
  (forall macron(alpha)[C]. tau) prec.eq tau' equiv exists macron(alpha). (C and tau = tau') quad "若" macron(alpha) fresh tau'
$
利用这些定律，一个闭约束可以重写为一个合一约束（大小可能指数增长）。新的构造并没有增加多少表达力，只是恰好足以让约束生成能够独立表述。

约束的解释必须重新定义，因为环境 $psi$ 现在把程序变量映射到 ground type 的集合。环境 $phi.alt$ 仍把类型变量映射到 ground type。因此，类型变量 $alpha$ 仍表示一个 ground type，而变量 $x$ 现在表示由 ground type 构成的一个_集合_。实例化约束解释为_集合成员关系_。新形式约束的规则为：
#rules(
  rule($phi.alt tau in psi x$, $phi.alt, psi tack x prec.eq tau$),
  rule($phi.alt tau in bin sigma$, $phi.alt, psi tack sigma prec.eq tau$),
  rule($phi.alt, psi[x |-> bin sigma] tack C$, $phi.alt, psi tack kd x : sigma ki C$),
)
$forall macron(alpha)[C]. tau$ 在 $phi.alt$ 和 $psi$ 下的解释，记作 $bin (forall macron(alpha)[C]. tau)$，是所有 $phi.alt' tau$ 组成的集合，其中 $phi.alt$ 和 $phi.alt'$ 在 $macron(alpha)$ 之外一致，并且 $phi.alt'$ 和 $psi$ 满足 $C$：
$
  bin (forall macron(alpha)[C]. tau) eq.delta {phi.alt' tau | (phi.alt' wo macron(alpha) = phi.alt wo macron(alpha)) and (phi.alt', psi tack C)}
$
若 $C$ 为空，则 $bin (forall macron(alpha)[C]. tau)$ 是 ${(phi.alt[macron(alpha) |-> overline(gt)]) tau}$（其中 $overline(gt)$ 取遍与 $macron(alpha)$ 等长的 ground type 序列）。若 $macron(alpha)$ 和 $C$ 都为空，则 $bin tau$ 是 $phi.alt tau$。#footnote[译注　严格说来应为单元素集 ${phi.alt tau}$，原文在这个特例中把单元素集简记为它的元素。]

例如，$forall alpha[exists beta. alpha = beta -> gamma]. alpha -> alpha$ 在 $phi.alt$ 和 $psi$ 下的解释，是所有形如
$(t -> phi.alt gamma) -> (t -> phi.alt gamma)$ 的 ground type 的集合，其中 $t$ 取遍 ground type。无约束类型方案 $forall beta. (beta -> gamma) -> (beta -> gamma)$ 的解释也是这个集合。事实上，这是普遍情形：

#lemma[每个约束类型方案都等价于一个标准类型方案。#footnote[译注　这里须排除无解的情形。例如 $forall alpha[fls]. alpha$ 表示空集，而普通 ML 类型方案至少有一个 ground instance。]]

这一结果成立，是因为约束可以化归为合一约束，而合一约束要么无解，要么有主解。这一性质很重要，因为它意味着类型推断问题有主解，可定型的程序有主类型。换成更一般的约束（例如子类型约束），这一性质就不成立了。不过，这时可以把类型方案推广为约束类型方案，用一个方案概括若干可能的类型，从而恢复类型推断的 principality：类型推断可以得到主_约束类型方案_。

注意，如果 $x$ 不在 $C$ 中自由出现，$kd x : sigma ki C$ 就等价于 $C$——无论 $sigma$ 中出现的约束是否可解。为了强制要求 $sigma$ 中的约束可解，我们使用 #sf[def] 构造的一个变体：
$ kl x : sigma ki C quad eq.delta quad kd x : sigma ki ((exists alpha. x prec.eq alpha) and C) $
把约束类型方案 $sigma$ 展开成 $forall macron(alpha)[C]. tau$ 的形式再化简，可以得到一个等价的定义：
$
  kl x : forall macron(alpha)[C]. tau ki C' quad eq.delta quad exists macron(alpha). C and kd x : forall macron(alpha)[C]. tau ki C'
$
这等价于直接为 let 绑定给出如下解释：
#rules(rule($bin sigma != emptyset$, $phi.alt, psi[x |-> bin sigma] tack C$,
  $phi.alt, psi tack kl x : sigma ki C$))
#sf[ML] 的约束生成定义在#ref(<fig-cg-ml>) 中。缩写 $sch(a)$ 是 $a$ 的一个_主约束类型方案_：它要表示的是 $a$ 可以具有的所有 ground type 的集合。

#fig(caption: [ML 的约束生成])[
  #let g(x) = text(fill: luma(140), x)
  $
    cg(x : tau) & = x prec.eq tau \
    #g($cg(lambda x. a : tau)$) & #g($= exists alpha_1 alpha_2. (kd x : alpha_1 ki cg(a : alpha_2) and alpha_1 -> alpha_2 = tau)$) \
    & quad #g($"若" alpha_1, alpha_2 fresh a, tau$) \
    #g($cg(a_1 space a_2 : tau)$) & #g($= exists alpha. (cg(a_1 : alpha -> tau) and cg(a_2 : alpha))$) \
    & quad #g($"若" alpha fresh a_1, a_2, tau$) \
    cg(kl x = a_1 ki a_2 : tau) & = kl x : sch(a_1) ki cg(a_2 : tau) \
    sch(a) & = forall alpha[cg(a : alpha)]. alpha
  $
] <fig-cg-ml>

#lemma(name: "约束等价")[
  如下等价成立：
  #grid(columns: (auto, 1fr, auto, 1fr, auto), column-gutter: 1em, row-gutter: 0.6em,
    [(1)], align(right, $exists alpha. (cg(a : alpha) and alpha = tau)$), $equiv$, $cg(a : tau)$, [若 $alpha fresh tau$],
    [(2)], align(right, $sch(a) prec.eq tau$), $equiv$, $cg(a : tau)$, [],
    [(3)], align(right, $[x |-> sch(a_1)] cg(a_2 : tau)$), $equiv$, $cg([x |-> a_1] a_2 : tau)$, [])
]

#proof[
  (1) 对 $cg(a : tau)$ 的定义作归纳；(2) 由 $sch(a)$ 的定义、实例化约束的展开和 (1) 得到；(3) 对 $cg(a_2 : tau)$#footnote[译注　原文误作 $cg(a : tau)$。]作归纳，并使用 (2)。
]

另一个关键性质是，let 构造所对应的约束_等价于_其 let 正规形所对应的约束。

#lemma(name: "let 展开")[
  $cg(kl x = a_1 ki a_2 : tau) quad equiv quad cg(a_1; [x |-> a_1] a_2 : tau)$。
]

let 绑定的展开会终止，因为可以把它看作只归约标记为 let 绑定的那一族可约式。得到的表达式没有 let 绑定，其约束也没有 def 约束。#footnote[译注　严格说来，按#ref(<fig-cg-def>)，$lambda$ 抽象仍会产生单态的 def 约束，展开消去的是多态的 let 约束。]因此，该约束的解释与简单类型 $lambda$-演算的约束相同。这给出了 #sf[ML] 的另一种规范：_一个闭程序在 #sf[ML] 中是良类型的，当且仅当它的 let 展开可以用简单类型定型。_

#sf[ML] 的约束生成仍然可以在线性时间和空间内完成。

#lemma[$cg(a : tau)$ 的大小关于 $a$ 和 $tau$ 的大小之和是线性的。]

可靠性与完备性的陈述形式不变，只是 $Gamma$ 现在包含 Damas-Milner 类型方案。由于 $Gamma$ 把变量绑定到类型方案，我们把 $phi.alt(Gamma)$ 定义为将 $binom(phi.alt, emptyset)$ 逐点作用于 $Gamma$ 的结果。

#theorem(name: "可靠性与完备性")[
  设 $fv(a) = dom(Gamma)$。则 $phi.alt, phi.alt Gamma tack cg(a : tau)$ 当且仅当 $phi.alt Gamma tack a : phi.alt tau$。
]

#[*要点*] 注意约束生成具有_线性复杂度_；约束生成与约束求解是_分离的_。因此，约束适合用来编写高效且模块化的实现。特别是，程序设计语言不断扩充时，约束语言仍能保持_小巧_。

=== 约束求解示例

#let assoc = math.italic("assoc")
#let assocx = math.italic("assocx")
#let bl(x) = text(fill: blue, x)
在贯穿本节的例子中，设_初始环境_ $Gamma_0$ 为 $assoc : forall alpha beta. alpha -> List (alpha times beta) -> beta$。也就是说，下面考虑的约束都隐式地包裹在上下文 $kd Gamma_0 ki [thin]$ 之中。令 $a$ 代表项：
$
  lambda x. lambda l_1. lambda l_2. kl assocx = assoc space x ki (assocx space l_1, assocx space l_2)
$
可以预料，_assocx_ 会得到一个多态类型方案，并在两个不同的类型上各实例化一次。令 $Gamma$ 代表 $x : alpha_0; l_1 : alpha_1; l_2 : alpha_2$。那么约束 $cg(a : alpha)$ 稍加化简后为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall gamma_1 lr([ exists gamma_2. lr(( display(mat(delim: #none, align: #left, assoc prec.eq gamma_2 -> gamma_1; x prec.eq gamma_2)) )) ]). gamma_1 ki;
    quad exists beta_1 beta_2. lr(( display(mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2))) ))) ))
$
约束求解可以看作利用_等价律_的_重写过程_。等价关系按其构造就是_同余_，因此可以在任意上下文中重写。例如，环境访问依据的是如下定律
$ kl x : sigma ki cal(R)[x prec.eq tau] quad equiv quad kl x : sigma ki cal(R)[sigma prec.eq tau] $
其中 $cal(R)$ 是一个不绑定 $x$ 的上下文。因此，在上下文 $kd Gamma_0; Gamma ki [thin]$ 之中，我们有如下等价：
$
  assoc prec.eq gamma_2 -> gamma_1 and x prec.eq gamma_2 quad equiv quad
  exists alpha beta. (alpha -> List (alpha times beta) -> beta = gamma_2 -> gamma_1) and alpha_0 = gamma_2
$
用一阶合一可以逐步化简如下：
$
  & exists gamma_2. (exists alpha beta. quad (alpha #bl($->$) List (alpha times beta) -> beta = gamma_2 #bl($->$) gamma_1) and alpha_0 = gamma_2) \
  equiv & exists gamma_2. (exists alpha beta. (#bl($alpha = gamma_2$) and List (alpha times beta) -> beta = gamma_1) and alpha_0 = gamma_2) \
  equiv & exists gamma_2. (exists beta. (List (gamma_2 times beta) -> beta = gamma_1) and #bl($alpha_0 = gamma_2$)) \
  equiv & exists beta. (List (alpha_0 times beta) -> beta = gamma_1)
$
因此，
$
  forall gamma_1 [exists gamma_2. (assoc prec.eq gamma_2 -> gamma_1 and x prec.eq gamma_2)]. gamma_1 & equiv forall gamma_1 [#bl($exists beta.$) (List (alpha_0 times beta) -> beta = gamma_1)]. gamma_1 \
  & equiv forall gamma_1 #bl($beta$) [List (alpha_0 times beta) -> beta = gamma_1]. gamma_1 \
  & equiv forall beta. List (alpha_0 times beta) -> beta
$
我们使用了规则：
#tagged([若 $beta fresh tau$], $forall alpha [exists beta. C]. tau equiv forall alpha beta [C]. tau$)
初始约束现在已化简为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall beta. List (alpha_0 times beta) -> beta ki;
    quad exists beta_1 beta_2. lr(( display(mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad #bl($exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2)$))) ))) ))
$
先花功夫化简 _assocx_ 的类型方案是值得的，因为接下来要_复制_化简后的类型方案。

子约束 $exists gamma_2. (#bl($assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2$))$（其中 $i in {1, 2}$）重写为：
$
  & exists gamma_2. (exists beta. #bl($(List (alpha_0 times beta) -> beta = gamma_2 -> beta_i) and alpha_i = gamma_2$)) \
  equiv & exists beta. (#bl($List (alpha_0 times beta) -> beta = alpha_i -> beta_i$)) \
  equiv & exists beta. (List (alpha_0 times beta) = alpha_i and #bl($beta = beta_i$)) \
  equiv & List (alpha_0 times beta_i) = alpha_i
$

初始约束现在已化简为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki kl assocx : forall beta. List (alpha_0 times beta) -> beta ki;
    quad exists beta_1 beta_2. lr(( display(mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, List (alpha_0 times beta_i) = alpha_i)) ))) ))
$
现在可以去掉上下文 $kd Gamma ki kl assocx : dots ki [thin]$，因为它所作用的约束中已不再出现 $x$、$l_1$、$l_2$ 或 _assocx_。约束变为：
$
  exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    exists #bl($beta_1 beta_2$). lr(( display(mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad List (alpha_0 times beta_i) = alpha_i)) ))) ))
$
应用 extrusion 规则，将量词外提：
$
  exists alpha_0 alpha_1 alpha_2 beta #bl($beta_1 beta_2$). lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    beta = beta_1 times beta_2;
    forall i in {1, 2}\, quad List (alpha_0 times beta_i) = alpha_i) ))
$
最后，消去几个辅助变量：
$
  exists alpha_0 beta_1 beta_2. (alpha = alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2)
$
我们证明了约束之间的如下等价：
$
  kd Gamma_0 ki cg(a : alpha) quad equiv quad
  exists alpha_0 beta_1 beta_2. (alpha = alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2)
$
也就是说，$a$ 相对于 $Gamma_0$ 的_主类型方案_是
$
  sch(a) quad = quad forall alpha [cg(a : alpha)]. alpha quad equiv quad
  forall alpha_0 beta_1 beta_2. quad alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2
$
与前面一样，约束求解可以用_小步重写系统_来解释，也需要检查：每一步都保持约束的含义，系统是正规化的，并且每个正规形要么是字面上的“#sf[false]”，要么是可满足的。

#[*重写策略*] 不同的约束求解_策略_在复杂度、错误解释等方面表现各异。约束求解的细节参见 Pottier 和 Rémy (2005)。Jones (1999b) 以 #sf[Haskell] 为背景，给出了类型推断的另一种表述。

所有合理的策略都会先化简 let 约束的左侧，_然后_才展开 let 形式。在算法 $cal(J)$ 中，与此对应的是先计算主类型方案，再考察 let 构造的右侧。

#[*复杂度*] #sf[ML] 的类型推断是 DEXPTIME-完全的（Kfoury et al., 1990; Mairson, 1990），因此任何约束求解器都具有指数复杂度。这里假定类型以树的形式输出；如果允许以有向无环图（dag）而非树的形式返回类型，这个问题就是 EXPTIME-完全的。

当然，这是最坏情况复杂度，与 #sf[ML] 类型推断_在实践中表现良好_的观察并不矛盾。

事实上，McAllester (2003) 的结果可以解释这种良好表现：假设_类型大小有界_，let 形式的左嵌套深度也有界，那么约束可以在线性时间内求解；如果允许递归类型，则可以在拟线性时间内求解。

#fig(caption: [用主约束类型方案进行约束生成])[
  $
    sch(x) & = forall alpha[x prec.eq alpha]. alpha \
    sch(lambda x. a) & = forall alpha_1 alpha_2 [kd x : alpha_2 ki sch(a) prec.eq alpha_1]. alpha_2 -> alpha_1 \
    & quad "若" alpha_1, alpha_2 fresh a \
    sch(a_1 space a_2) & = forall alpha_1 alpha_2 [sch(a_1) prec.eq alpha_2 -> alpha_1 and sch(a_2) prec.eq alpha_2]. alpha_1 \
    & quad "若" alpha_1, alpha_2 fresh a_1, a_2 \
    sch(kl x = a_1 ki a_2) & = forall alpha[kl x : sch(a_1) ki sch(a_2) prec.eq alpha]. alpha
  $
] <fig-cg-sch>

如果类型的大小无界，即使 let 绑定只向右嵌套，也可能达到最坏情况复杂度，Mairson 的原始例子便是如此：
```ocaml
let mairson =
  let f = fun x -> (x, x) in
  (* ... n times ... *)
  let f = fun x -> f (f x) in
  f (fun z -> z)
```
可以把这个项放进上下文 `let x = ... in ()` 的空位，以排除输出结果类型所花的时间。

然而，如果类型保持有界，let 绑定的这种右嵌套就不成问题，因为每个 let 绑定的表达式在复制之前都可以化简为一个大小有界的类型。

let 绑定的左嵌套则不同：局部变量可能必须从内层绑定逐层外提到外围绑定，有时一直提到根；嵌套深度与程序大小成正比时，这会导致平方复杂度。

#[*主约束类型方案*] 在约束生成中，我们引入了主约束类型方案 $sch(a)$ 作为 $forall alpha[cg(a : alpha)]. alpha$ 的缩写。然而，利用
$cg(a : tau)$ 与 $sch(a) prec.eq tau$ 之间的等价，反过来也可以用主约束类型方案代替程序约束。这样就得到约束生成的另一种表述，见#ref(<fig-cg-sch>)。（请与#ref(<fig-cg-ml>) 中的前一个定义比较。）

=== 类型重建 <gloss-principal>

类型推断不应只返回表达式的主类型，还应完成类型重建，_即_把隐式类型的输入项 elaborate 为显式类型的项。

elaboration 得到的项不是唯一的，因为总可以加入冗余的类型抽象和类型应用。此外，即使最终类型是主类型，局部的 let 绑定也可能使用非主的类型方案。

例如，隐式类型的项 $kl x = lambda y. y ki x space 1$ 可以显式定型为以下两者之一：#footnote[译注　原文右式写作 $Lambda x. lambda x : sans("int"). x$，此处按文意改正。]
$
  kl x : sans("int") -> sans("int") = lambda y : sans("int"). y ki x space 1 #h(3em)
  kl x : forall alpha. alpha -> alpha = Lambda alpha. lambda y : alpha. y ki x space sans("int") space 1
$
哪一个更好？单态的项可以编译得更高效，因此去掉无用的多态可能有好处。

不过，通常推断的是更一般的显式类型项。给定具有相同类型擦除的显式类型项 $M$ 和 $M'$，如果 $M$ 中每个 let 绑定的类型方案都比 $M'$ 中对应的更一般，我们就说 $M$ 比 $M'$ _更一般_，_即_：
#block(inset: (left: 2em, right: 2em))[
  对于 $M$ 的任一分解 $C[kl x : sigma = M_1 ki M_2]$，$M'$ 都有相应的分解 $C'[kl x : sigma' = M'_1 ki M'_2]$，其中上下文 $C$ 与 $C'$ 的擦除相同，且 $sigma$ 比 $sigma'$ 更一般。
]
如果一个_类型重建_比同一项的任何其他类型重建都更一般，就称该重建为 #emph[principal]。_核心 ML_ 具有主类型重建。主定型推导可以在 §4.6.2 定义的典范形式中寻找。

只要知道每个绑定的程序变量的类型方案及其实例化方式，典范形式的项就唯一确定了（不计类型抽象和类型应用的次序）。为了在求解约束时跟踪这些信息，可以把原始约束中的绑定约束 $kd x : sigma ki C$ 及其派生形式 $kl x : sigma ki C$#footnote[译注　原文误作 $kd x : C ki C$ 与 $kl x : C ki C$。]，连同实例化约束 $x prec.eq tau$ 一并保留，而不是求解之后就去掉。我们称之为 #emph[persistent constraint]，并相应地限制约束的等价：不允许去掉 persistent constraint，也不允许把它们外提。

约束求解所用的重写规则很容易改成保留 persistent constraint 的形式，从而保持这种受限的等价关系。这样，约束的绑定结构在化简过程中保持不变，并与其来源表达式的绑定结构同构。（persistent constraint 的节点实际上可以用原始表达式中的相应节点来标注。）

在实践中，如果某个 persistent constraint 的节点在正常求解中本可以去掉，就把它标记为 #emph[resolved]，后续求解就不必再考虑它。例如，环境访问使用规则
$
  kd x : sigma ki cal(R)[x prec.eq tau] quad equiv quad kd x : sigma ki cal(R)[#bl($x prec.eq tau$) and sigma prec.eq tau]
$
其中原始约束 #bl($x prec.eq tau$) 并不去掉，而是保留下来并标记为 resolved。类似地，只要 $x$ 仅在 $C$ 中可去除的约束里自由出现，就可以把约束 $kd x : sigma ki C$ 标记为 resolved，写作 #bl($kd x : sigma ki$) $C$。约束的 resolved form 是与它等价的一个 persistent constraint，去掉其中所有 persistent 节点后，得到的是处于 solved form 的等价约束。

例如，沿用上一节的例子和记号，我们来找一个项 $M$，其擦除 $a$ 定义为：
$
  lambda x. lambda l_1. lambda l_2. kl assocx = assoc space x ki (assocx space l_1, assocx space l_2)
$
主类型方案 $sch(a)$ 按定义为：
$
  forall alpha lr([ exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall gamma_1 lr([ exists gamma_2. lr(( display(mat(delim: #none, align: #left, assoc prec.eq gamma_2 -> gamma_1; x prec.eq gamma_2)) )) ]). gamma_1 ki;
    quad exists beta_1 beta_2. lr(( display(mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2))) ))) )) ]). alpha
$
由于 $Gamma$ 中有 $x : alpha_0$#footnote[译注　原文误作 $alpha_9$。]，内层约束可以如下求解：
$
  & exists gamma_2. (assoc prec.eq gamma_2 -> gamma_1 and x prec.eq gamma_2) \
  equiv & exists gamma_2. (assoc prec.eq gamma_2 -> gamma_1 and #bl($x prec.eq gamma_2$) and alpha_0 prec.eq gamma_2) quad equiv quad assoc prec.eq alpha_0 -> gamma_1 and #bl($x prec.eq alpha_0$)
$
另一个实例化可以类似地求解，得到等价的约束：
$
  & #bl($assoc prec.eq alpha_0 -> gamma_1$) and forall alpha beta. alpha -> List (alpha times beta) -> beta prec.eq alpha_0 -> gamma_1 and #bl($x prec.eq alpha_0$) \
  equiv & #bl($assoc prec.eq alpha_0 -> gamma_1$) and exists alpha beta. (alpha = alpha_0 and List (alpha times beta) -> beta = gamma_1) and #bl($x prec.eq alpha_0$) \
  equiv & exists beta. (#bl($assoc prec.eq alpha_0 -> List (alpha_0 times beta) -> beta$) and List (alpha_0 times beta) -> beta = gamma_1 and #bl($x prec.eq alpha_0$))
$
因此，_assocx_ 的类型方案等价于
$
  forall beta [#bl($assoc prec.eq alpha_0 -> List (alpha_0 times beta) -> beta$) and #bl($x prec.eq alpha_0$)]. List (alpha_0 times beta) -> beta
$
而 $sch(a)$ 等价于：
$
  forall alpha lr([ exists alpha_0 alpha_1 alpha_2 beta. lr(( mat(delim: #none, align: #left,
    alpha = alpha_0 -> alpha_1 -> alpha_2 -> beta;
    kd Gamma ki;
    quad kl assocx : forall beta lr([ #bl($assoc prec.eq alpha_0 -> List (alpha_0 times beta) -> beta$) and #bl($x prec.eq alpha_0$) ]).;
    quad quad quad List (alpha_0 times beta) -> beta ki;
    quad exists beta_1 beta_2. lr(( display(mat(delim: #none, align: #left,
      beta = beta_1 times beta_2;
      forall i in {1, 2}\, quad exists gamma_2. (assocx prec.eq gamma_2 -> beta_i and l_i prec.eq gamma_2))) ))) )) ]). alpha
$
以类似的方式化简其余的实例化约束，最终得到 $sch(a)$ 的 resolved 类型方案：
$
  forall alpha_0 beta_1 beta_2 lr([ bl(mat(delim: #none, align: #left,
    kd Gamma ki;
    quad kl assocx : forall gamma lr([ display(mat(delim: #none, align: #left, assoc prec.eq alpha_0 -> List (alpha_0 times gamma) -> gamma; x prec.eq alpha_0)) ]). List (alpha_0 times gamma) -> gamma ki;
    quad forall i in {1, 2}\, quad assocx prec.eq List (alpha_0 times beta_i) -> beta_i and l_i prec.eq List (alpha_0 times beta_i))) ]). \
  alpha_0 -> List (alpha_0 times beta_1) -> List (alpha_0 times beta_2) -> beta_1 times beta_2
$
这是一个 resolved form，由此可以构造 $a$ 的 elaboration：
$
  & #bl($Lambda alpha_0 beta_1 beta_2.$) lambda x : #bl($alpha_0$). lambda l_1 : #bl($List (alpha_0 times beta_1)$). lambda l_2 : #bl($List (alpha_0 times beta_2)$). \
  & quad kl assocx = #bl($Lambda gamma.$) assoc space #bl($alpha_0 space gamma$) space x ki (assocx space #bl($beta_1$) space l_1, assocx space #bl($beta_2$) space l_2)
$
类型抽象绑定哪些变量，由 resolved 约束中相应的类型方案决定。例如，let 绑定变量 _assocx_ 处的类型抽象绑定 $gamma$，顶层的类型抽象绑定 $alpha_0$、$beta_1$ 和 $beta_2$。$lambda$-抽象上的类型标注由 $Gamma$ 决定，这里 $Gamma$ 包含
$x : alpha_0; l_1 : List (alpha_0 times beta_1); l_2 : List (alpha_0 times beta_2)$。#footnote[译注　原文在这段推导中有几处混写了 _assoc_ 与 _assocx_、$a$ 与 $a_1$，以及 $alpha_i$ 与 $beta_i$（例如顶层类型抽象写作 $alpha_0 alpha_1 beta_2$，$Gamma$ 中写作 $l_1 : List (alpha_0 times alpha_1); l_2 : List (alpha_0 times alpha_2)$）。这里按起始项和最终类型统一记号，统一为 $alpha_0 beta_1 beta_2$。]类型应用则在局部推断，只需查看 resolved 约束中相应的类型实例化。例如，从约束中可以读出，_assocx_ 由 let 绑定到类型方案 $forall gamma. List (alpha_0 times gamma) -> gamma$（我们去掉了已求解、等价于 #sf[true] 的约束），而它的第 $i$ 次出现以类型 $List (alpha_0 times beta_i) -> beta_i$ 使用。把前者与后者匹配，得到代换 $gamma |-> beta_i$。因此，_assocx_ 的第 $i$ 次出现以 $beta_i$ 为类型实参。

#[*模块化的类型重建*] 我们的方法有一个可以批评之处：类型重建机制依赖的是_程序定型_约束，而不只是_类型_约束，因此关注点没有清晰地分离。要实现模块化，可以逐个处理语言构造，分别规定如何为该构造生成约束，以及约束求解之后如何得到它的 elaboration。详见 Pottier (2014)。

#[*主类型重建*] 注意，尽管约束框架保证推断出主类型（因为它把原始约束变换为_等价约束_），却不保证重建结果也是 principal。事实上，在约束 $exists alpha. C$ 中，由存在量词绑定的类型变量 $alpha$ 可以实例化为满足约束 $C$ 的_任何_类型，不一定是最一般的那个。

不过，有意思的是，约束求解的默认_策略_总是_返回主类型重建_：规范虽然允许任意实例化变量，默认策略却从不这样做。

#exercise(id: "minimal-deriv", name: "极小推导")[
  反过来，也可以寻求不那么一般的定型推导，让每个 let 绑定都尽可能特化。这样的推导存在吗？其实不一定：有的例子有两个互不可比的极小类型重建，有的例子则有越来越小的类型重建，却没有最小的。请为这两种情形各找一个例子。
]

#exercise(id: "closed-types", name: "闭类型")[
  解释为什么 ML 模块与值限制结合会破坏主类型性质，即存在可定型但没有主类型的程序。提示：ML 模块的签名必须是闭的。
]

== 类型标注

Damas 和 Milner 的类型系统具有_主类型_：至少在核心语言中，不需要任何类型信息。这非常轻便，但有点极端：有时把类型写出来，当作_由机器检查的文档_，也很有用。因此，我们允许程序员用类型_标注_项：
$ a ::= dots | (a : tau) $
定型和约束生成是显然的：
#rules(
  rule(name: "Annot", $Gamma tack a : tau$, $Gamma tack (a : tau) : tau$),
  $cg((a : tau) : tau') = cg(a : tau) and tau = tau'$,
)
类型标注在运行之前就_擦除_了，因此操作语义不受影响；特别是，它仍然是类型擦除语义。

注意，这里的标注并不能让更多的项通过类型检查，因为擦除类型标注之后，良类型的项仍是良类型的：事实上，约束 $cg((a : tau) : tau')$ _蕴涵_约束 $cg(a : tau')$。也就是说，就类型推断而言，_类型标注只起限制作用_：加上标注，得到的主类型不如原来一般，甚至可能出现类型错误。例如，$lambda x. x$ 具有主类型方案 $forall alpha. alpha -> alpha$，而 $(lambda x. x : sans("int") -> sans("int"))$ 具有主类型方案 $sans("int") -> sans("int")$，$(lambda x. x : sans("int") -> sans("bool"))$ 则是类型错误的。

=== 类型变量的显式绑定

类型标注中若有类型变量，就必须小心，例如：
$
  (lambda x. x : alpha -> alpha) #h(3em) (lambda x. x + 1 : alpha -> alpha) #h(3em)
  kl f = (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true"))
$
这有意义吗？如果有，是什么意思？简短的回答是_它没有任何意义，因为 $alpha$ 是未绑定的。_“不存在所谓的自由变量”（Alan Perlis）。完整一些的回答是：必须指明变量以_何种方式_、在_何处_绑定。

$alpha$ _如何_绑定？如果 $alpha$ 是_存在_绑定的，或称_灵活的_，那么 $(lambda x. x : alpha -> alpha)$ 和
$(lambda x. x + 1 : alpha -> alpha)$ 都应当是良类型的。如果它是_全称_绑定的，或称_刚性的_，那么只有前者应当是良类型的。

$alpha$ 在_哪里_绑定？如果 $alpha$ 绑定在这个 let 构造的_左侧之内_，那么
$kl f = (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true"))$ 应当是良类型的。反之，如果 $alpha$ 绑定在整个 let 构造_之外_，这段代码就应当是类型错误的，因为找不到一个 ground type 赋给 $alpha$，使 $f$ 的两次调用都能通过类型检查。#footnote[译注　原文仅作“since no single ground value of $alpha$ is suitable”（因为 $alpha$ 没有哪一个取值能同时满足两次调用的要求），此处稍作展开译出。]

程序员应当_显式绑定_类型变量。我们把表达式的语法扩展如下：
$ a ::= dots | exists macron(alpha). a | forall macron(alpha). a $
现在，类型标注 $(a : tau)$ 可以含有自由类型变量了——只要这些类型变量已在某个外围项中引入。

由于项现在可以包含自由类型变量，某些附加条件必须更新（例如 #rule-name("Gen") 中的 $macron(alpha) fresh Gamma, a$）。新的（以及更新后的）定型规则如下：
#rules(
  rule(name: "Exists", $Gamma tack [arrow(alpha) |-> g] a : tau$, $Gamma tack exists macron(alpha). a : tau$),
  rule(name: "Forall", $Gamma tack a : tau$, $macron(alpha) fresh Gamma$,
    $Gamma tack forall macron(alpha). a : forall macron(alpha). tau$),
  $lr(( #rule(name: "Gen", $Gamma tack a : tau$, $macron(alpha) fresh Gamma, a$, $Gamma tack a : forall macron(alpha). tau$) ))$,
)
与类型标注一样，类型变量的引入也在运行之前擦除。

#exercise[
  定义隐式类型项的擦除，并证明良类型项的擦除是良类型的。据此证明，在 #sf[ML] 中加入允许显式引入类型变量的类型标注后，类型系统仍然可靠。
]

存在形式的约束生成很直接：
#tagged([若 $macron(alpha) fresh tau$], $cg((exists macron(alpha). a) : tau) = exists macron(alpha). cg(a : tau)$)
$a$ 内部的类型标注中有 $macron(alpha)$ 的自由出现，因此约束 $cg(a : tau)$ 中也有；它们由存在量词绑定。

例如，表达式 $lambda x_1. lambda x_2. exists alpha. ((x_1 : alpha), (x_2 : alpha))$ 具有主类型方案
$forall alpha. alpha -> alpha -> alpha times alpha$。事实上，生成的约束具有形式
$exists alpha. (cg(x_1 : alpha) and cg(x_2 : alpha) and dots)$，它要求 $x_1$ 和 $x_2$ 具有_同一个_尚未指定的类型。

也许令人意外，全称情形的约束生成更难。以类型方案 $forall alpha. alpha -> alpha$ 为例，项 $a$ 具有这个类型方案，当且仅当 $a$ _对 $alpha$ 的每个实例_都具有类型 $alpha -> alpha$，或者等价地，对一个抽象的 $alpha$ 具有该类型。为了用约束表达这一点，我们在约束语言中引入_全称量化_：
$ C ::= dots | forall alpha. C $
其解释符合预期：
#rules(rule($forall gt, quad phi.alt[alpha |-> gt], psi tack C$, $phi.alt, psi tack forall alpha. C$))
（求解这些约束要用到合一算法的一个扩展，称为混合前缀下的合一，见 §9.4.3。）

如果多态是程序员_要求_的，而不是系统_推断_出来的，约束中就需要全称量化。全称形式的约束生成有些微妙，朴素的定义_行不通_：
#tagged(text(fill: blue, upright-han[错误！]),
  $cg(forall macron(alpha). a : tau) = forall macron(alpha). cg(a : tau) #h(3em) "若" macron(alpha) fresh tau$)
$macron(alpha)$ 变化时，$a$ 的类型也随之变化，而这个定义要求 $tau$ 同时等于_所有_这些类型。例如，按这个错误的定义会有：
$
  & cg(forall alpha. (lambda x. x : alpha -> alpha) : sans("int") -> sans("int")) \
  = & forall alpha. cg((lambda x. x : alpha -> alpha) : sans("int") -> sans("int")) \
  equiv & forall alpha. (cg(lambda x. x : alpha -> alpha) and alpha = sans("int")) quad equiv quad forall alpha. (tru and alpha = sans("int")) quad equiv quad fls
$
一个正确的定义是：#footnote[译注　原文此式写作 $cg(forall macron(alpha). a : tau) = forall macron(alpha). exists gamma. cg(a : gamma) and exists macron(alpha). cg(a : tau)$，未加括号；此处补出括号以标明量词的辖域。]
$ cg(forall macron(alpha). a : tau) = (forall macron(alpha). exists gamma. cg(a : gamma)) and (exists macron(alpha). cg(a : tau)) $
它要求 $a$ 对 $macron(alpha)$ 的_所有_实例都是良类型的，并要求 $tau$ 在 $macron(alpha)$ 的_某个_实例下是 $a$ 的有效类型。

然而，这一定义复制了项 $a$，可能导致指数复杂度。幸运的是，只需对约束语言稍作扩展就能避免这一点（Pottier and Rémy,
2003, p. 112）。扩展后的约束生成规则如下：
$ cg(forall macron(alpha). a : tau) = kl x : forall arrow(alpha), beta [cg(a : beta)]. beta ki x prec.eq tau $
其中新的约束形式满足如下等价：
$
  kl x : forall arrow(alpha), arrow(beta) [#bl($C_1$)]. tau ki C_2 equiv forall arrow(alpha). exists arrow(beta). #bl($C_1$) and kd x : forall arrow(alpha), arrow(beta) [#bl($C_1$)]. tau ki C_2
$
这样，用_类型方案_（而不只是类型）来标注项，就只是语法糖：
#tagged([若 $macron(alpha) fresh a$], $(a : forall macron(alpha). tau) quad eq.delta quad forall macron(alpha). (a : tau)$)
在这种特殊情况下，约束生成实际上更简单：#footnote[译注　原文此式写作 $cg((a : forall macron(alpha). tau) : tau') equiv forall macron(alpha). cg(a : tau) and (forall macron(alpha). tau) prec.eq tau'$，未加括号；此处补出括号以标明量词的辖域。]
$
  cg((a : forall macron(alpha). tau) : tau') quad equiv quad (forall macron(alpha). cg(a : tau)) and (forall macron(alpha). tau) prec.eq tau'
$

#exercise[检验这一等价。]

#[*例*] 考虑如下两个例子：
#grid(columns: (1fr, 1fr), column-gutter: 1em,
$
  & cg((exists alpha. (lambda x. x + 1 : alpha -> alpha)) : sans("int") -> sans("int")) \
  equiv & exists alpha. cg((lambda x. x + 1 : alpha -> alpha) : sans("int") -> sans("int")) \
  equiv & exists alpha. (alpha = sans("int")) \
  equiv & tru
$,
$
  & cg((forall alpha. (lambda x. x + 1 : alpha -> alpha)) : sans("int") -> sans("int")) \
  forces & forall alpha. exists gamma. cg((lambda x. x + 1 : alpha -> alpha) : gamma) \
  equiv & forall alpha. exists gamma. (alpha = sans("int") and alpha -> alpha = gamma) \
  equiv & forall alpha. alpha = sans("int") \
  equiv & fls
$)
左边的例子是良类型的：系统_推断出_ $alpha$ 必须是 #sf[int]。由于 $alpha$ 是局部类型变量，它不出现在最终约束中。右边的例子是类型错误的：系统_检查_ $alpha$ 是否被抽象地使用，而这里并非如此，因为代码隐含地假定 $alpha$ 是 #sf[int]。相比之下，下面的例子是良类型的：
$
  & cg((forall alpha. (lambda x. x : alpha -> alpha)) : sans("int") -> sans("int")) \
  = & forall alpha. exists gamma. cg((lambda x. x : alpha -> alpha) : gamma) and exists alpha. cg((lambda x. x : alpha -> alpha) : sans("int") -> sans("int")) \
  equiv & forall alpha. exists gamma. alpha -> alpha = gamma and exists alpha. alpha = sans("int") \
  equiv & tru
$
系统_检查_ $alpha$ 是否被抽象地使用，这里确实如此。它还检查：$alpha$ 适当实例化后，代码具有预期的类型
$sans("int") -> sans("int")$。

接下来的两个例子很相似，说明存在量化变量的作用域十分重要。在第一个例子中，变量 $alpha$ 绑定在 let 构造_之外_：
$
  & cg(exists alpha. (kl f = (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true"))) : gamma) \
  equiv & exists alpha. (kl f : alpha -> alpha ki exists gamma_1 gamma_2. (f prec.eq sans("int") -> gamma_1 and f prec.eq sans("bool") -> gamma_2 and gamma_1 times gamma_2 = gamma)) \
  equiv & exists alpha gamma_1 gamma_2. (alpha -> alpha = sans("int") -> gamma_1 and alpha -> alpha = sans("bool") -> gamma_2 and gamma_1 times gamma_2 = gamma) \
  forces & exists alpha. (alpha = sans("int") and alpha = sans("bool")) \
  equiv & fls
$
此时 $f$ 获得单态类型 $alpha -> alpha$，例子是类型错误的。在另一个例子中，$alpha$ 绑定在 let 构造_之内_：
$
  & cg(kl f = exists alpha. (lambda x. x : alpha -> alpha) ki (f space 0, space f space sans("true")) : gamma) \
  equiv & kl f : forall beta [exists alpha. (alpha -> alpha = beta)]. beta ki exists gamma_1 gamma_2. (f prec.eq sans("int") -> gamma_1 and f prec.eq sans("bool") -> gamma_2 and gamma_1 times gamma_2 = gamma) \
  equiv & kl f : forall alpha. alpha -> alpha ki exists gamma_1 gamma_2. (dots) \
  equiv & exists gamma_1 gamma_2. (sans("int") = gamma_1 and sans("bool") = gamma_2 and gamma_1 times gamma_2 = gamma) \
  equiv & sans("int") times sans("bool") = gamma
$
这里，项 $exists alpha. (lambda x. x : alpha -> alpha)$ 与 $lambda x. x$ 具有相同的主类型方案，即 $forall alpha. alpha -> alpha$，这正是
$f$ 所获得的类型方案。

#[*现实世界中的类型标注*] 由于历史原因，#sf[OCaml] 中的类型变量不是显式绑定的。（事后看来，这是_糟糕的_设计！）它们隐式地在最近的外围顶层 let 构造处作_存在_绑定。在 Standard ML 中，类型变量隐式地在最近的外围顶层 let 构造处作_全称_绑定。在 Glasgow #sf[Haskell] 中，类型变量隐式地在模式内部作存在绑定：_“模式类型签名会把签名中出现的、尚未在作用域中的任何自由类型变量引入作用域”_ (Peyton Jones and Shields, 2004)。借助约束，可以统一地理解这些不同的设计选择。

=== 多态递归 <gloss-semi-unification>

回顾递归函数的定型规则 #rule-name("FixAbs")，由它可以导出递归定义的定型规则 #rule-name("LetRec")：
#rules(
  rule(name: "FixAbs", $Gamma, f : tau tack lambda x. a : tau$, $Gamma tack mu f. lambda x. a : tau$),
  rule(name: "LetRec", $Gamma, f : #bl($tau_1$) tack lambda x. a_1 : tau_1$,
    $macron(alpha) fresh Gamma, a_1$, $Gamma, f : #bl($forall macron(alpha). tau_1$) tack a_2 : tau_2$,
    $Gamma tack kl sans("rec") f space x = a_1 ki a_2 : tau_2$),
)
这些规则要求，$f$ 在递归定义内部（即 $lambda x. a_1$ 内部）的各处出现都具有_单态类型_。从类型推断的角度也能看出这一点，因为如下两个约束是等价的：
$
  cg(kl sans("rec") f space x = a_1 ki a_2 : tau) quad equiv quad
  kl f : forall alpha beta [#bl($kl f : alpha -> beta; x : alpha ki cg(a_1 : beta)$)]. alpha -> beta ki cg(a_2 : tau)
$
在右侧，$f$ 在 $a_1$ 内的所有出现都具有相同的类型 $alpha -> beta$。这在某些情况下会出问题，尤其是定义_嵌套代数数据类型_上的函数时（Bird and Meertens, 1998; Okasaki, 1999）。

解决办法是引入_多态递归_，即允许由 $mu$ 绑定的变量获得多态类型方案，定型规则如下：
#rules(
  rule(name: "FixAbsPoly", $Gamma, f : #bl($sigma$) tack lambda x. a : #bl($sigma$)$,
    $Gamma tack mu f. lambda x. a : #bl($sigma$)$),
  rule(name: "LetRecPoly", $Gamma, f : #bl($sigma$) tack lambda x. a_1 : #bl($sigma$)$,
    $Gamma, f : #bl($sigma$) tack a_2 : tau$, $Gamma tack kl sans("rec") f space x = a_1 ki a_2 : tau$),
)
#sf[ML] 的这一扩展源自 Mycroft (1984)。

在 System #sf[F] 中，这一问题根本不存在，无须扩展。多态递归在一定程度上改变了 Damas 和 Milner 的类型系统。现在，由 _let 绑定_的变量和由 _$mu$ 绑定_的变量都可以获得多态类型方案。把程序归约为 let 正规形后，其可定型性与简单类型 $lambda$-演算中的可定型性已不再等价。这有两个显著的后果：某些 #sf[ML] 编译器 (Tolmach and Oliva, 1998; Cejtin et al., 2007) 所采用的_单态化_技术不再可行；此外，_类型推断_也成了问题！

对带多态递归的 #sf[ML]，类型推断是不可判定的 (Henglein, 1993)：它等价于不可判定的_半合一_（semi-unification）问题。然而，只要规定此处_必须写出类型标注_，带多态递归的类型推断就可以变得很简单。递归定义的语法和定型规则变为：
#rules(
  rule(name: "FixAbsPoly", $Gamma, f : sigma tack lambda x. a : sigma$,
    $Gamma tack mu bl((f : sigma)). lambda x. a : sigma$),
  rule(name: "LetRecPoly", $Gamma, f : sigma tack lambda x. a_1 : sigma$, $Gamma, f : sigma tack a_2 : tau$,
    $Gamma tack kl sans("rec") #bl($(f : sigma)$) = lambda x. a_1 ki a_2 : tau$),
)
类型方案 $sigma$ 不再需要猜测。有了这一特性，情况就与前面（§9.4 开头）所说的相反：#footnote[译注　原文作“contrary to what was said earlier (p. 177)”，此处把页码改为相应的章节位置。]_类型标注不只起限制作用_，有时没有标注，类型推断就无法成功。约束生成规则变为：
$
  cg(kl sans("rec") (f : sigma) = lambda x. a_1 ki a_2 : tau) quad = quad
  kl f : sigma ki (cg(lambda x. a_1 : sigma) and cg(a_2 : tau))
$
显然 $f$ 在递归定义的_内部和外部_都获得类型方案 $sigma$。

=== 混合前缀下的合一

_混合前缀下的合一_是指同时有存在量词和全称量词时的合一。我们扩展基本的合一算法，使它支持全称量化。solved form 保持不变：全称量词最后总会_消去_。

简言之，设 $C$ 本身是一个 solved form，要把 $forall macron(alpha). C$ 归约为 solved form，做法如下（细节见 Pottier and Rémy, 2003, p. 109）：
- 如果一个刚性变量与一个构造出的类型相等，失败。\
  例如，$forall alpha. exists beta gamma. (alpha = beta -> gamma)$ 为假。
- 如果两个不同的刚性变量相等，失败。#footnote[译注　原文作“If two rigid variables are equated”，未说“不同”；此处按文意补出（同一个刚性变量与自身相等显然不应失败）。]\
  例如，$forall alpha beta. (alpha = beta)$ 为假。
- 如果一个自由变量支配一个刚性变量，失败。\
  例如，$forall alpha. exists beta. (gamma = alpha -> beta)$ 为假。
- 否则，可以把 $C$ 分解为 $exists macron(beta). (C_1 and C_2)$，其中 $macron(alpha) macron(beta) fresh C_1$ 且
  $exists macron(beta). C_2 equiv tru$；在这种情况下，$forall macron(alpha). C$ 归约为 $C_1$。

  例如，$forall alpha. exists beta gamma_1 gamma_2. (beta = alpha -> gamma and gamma = gamma_1 -> gamma_2)$ 归约为 $exists gamma_1 gamma_2. (gamma = gamma_1 -> gamma_2)$。约束 $forall alpha. exists beta. (beta = alpha -> gamma)$ 等价于 $tru$。

#sf[OCaml] 实现了某种形式的混合前缀下的合一，如下 #sf[OCaml] 交互会话所示：
```ocaml
let module M : sig val id : 'a -> 'a end = struct let id x = x + 1 end in M.id
```
#text(fill: red, style: "italic")[Values do not match: val id : int → int\
is not included in val id : $alpha -> alpha$]

这产生一个形如 $forall alpha. alpha = sans("int")$ 的约束，而下面的例子产生一个形如 $exists beta. forall alpha. alpha = beta$ 的约束：
```ocaml
let r = ref (fun x -> x) in
let module M : sig val id : 'a -> 'a end = struct let id = !r end in M.id;;
```
#text(fill: red, style: "italic")[Values do not match: val id : \'\_a → \'\_a\
is not included in val id : $alpha -> alpha$]

== 等价递归类型与同构递归类型

#let unit = math.sans("unit")
单靠积类型与和类型无法描述_无界大小_的_数据结构_，例如列表和树。事实上，如果类型文法是 $tau ::= unit | tau times tau | tau + tau$，那么显然每个类型都只描述_有限_个值。对每个 $k$，长度至多为 $k$ 的列表的类型都可以用这个文法表达，但长度无界的列表的类型却不能：“一个列表要么为空，要么是由一个元素和一个列表组成的序对。”我们需要类似这样的东西：
$ List alpha quad #text(fill: blue, $diamond.small$) quad unit + alpha times List alpha $
但 #text(fill: blue, $diamond.small$) 代表什么？是_相等_，还是某种_同构_？

处理递归类型有两种标准方法，称为_等价递归_方法和_同构递归_方法。在等价递归方法中，递归类型_等于_其展开；在同构递归方法中，递归类型与其展开要靠显式的_强制转换_相互转换。

=== 等价递归类型 <gloss-partial-occurs-check>

在等价递归方法中，通常的类型语法：
$ tau ::= alpha | F space g $
不再按归纳定义来解释；类型是在这一签名上构造的_正则树_。如果需要，可以为递归类型使用_有限语法_：
$ tau ::= alpha | mu alpha. (F space g) $
我们不允许看似更一般的 $mu alpha. tau$，因为 $mu alpha. alpha$ 没有意义，而 $mu alpha. beta$ 或 $mu alpha. mu beta. tau$ 是无用的。如果我们写 $mu alpha. tau$，应当理解为 $tau$ 满足_收缩_（contractive）条件，即 $tau$ 的最外层是类型构造子应用。例如，元素类型为 $alpha$ 的列表的类型是：
$ mu beta. (unit + alpha times beta) $
这一语法中的每个类型都表示一个唯一的正则树，有时称为其_无限展开_。反过来，每个正则树都可以用这一记号表达（写法可能不止一种）。

如果在这一有限语法之上构建类型检查器，就必须能够_判定_两个类型是否_相等_，即是否具有相同的无限展开。

这可以高效地完成：既可以用判定两个确定有限自动机（DFA）是否等价的算法，也可以用合一。（后一种方法更简单、更快，并能扩展到类型推断问题。）

还可以证明 (Brandt and Henglein, 1998)，相等是由如下两条规则生成的最小同余：
#rules(
  rule(name: "Fold/Unfold", $mu alpha. tau = [alpha |-> mu alpha. tau] tau$),
  rule(name: "Uniqueness", $tau_1 = [alpha |-> tau_1] tau$, $tau_2 = [alpha |-> tau_2] tau$,
    $tau_1 = tau_2$),
)
在两条规则中，$tau$ 都必须满足收缩条件。不过，由这一公理化并不能直接得到判定相等的高效算法。存在等价递归类型时，不能再对类型作结构归纳，好在_我们从未这样做过_。$F space g_1 = F space g_2$ 仍然蕴涵 $g_1 = g_2$，我们的主体归约证明用到了这一点；$F_1 space g_1 = F_2 space g_2$ 仍然蕴涵 $F_1 = F_2$，我们的进展性证明用到了这一点。因此，得出_类型可靠性_的推理不受影响。

#exercise[
  在 Coq 中证明简单类型 $lambda$-演算的类型可靠性。再把类型的语法从 `Inductive` 改为 `CoInductive`。
]

类型推断如何适应等价递归类型？约束的_语法_不变：约束仍是有限一阶类型之间的等式组，不含 $mu$。改变的是约束的_解释_：现在的解释域是正则树的集合。因此，约束生成_不变_；约束求解只需 #emph[去掉出现检查]。

#exercise[
  描述 solved form，并证明每个 solved form 要么是 #text(style: "normal")[#sf[false]]，要么是可满足的。
]

下面是一个计算列表长度的函数：
$
  mu(italic("length")). lambda x. sans("case") x sans("of") lambda(). 0 diamond.small lambda(y, z). 1 + italic("length") space z
$
类型推断产生_循环等式_ $beta = unit + alpha times beta$，其中 _length_ 的类型为 $beta -> sans("int")$。也就是说，_length_ 具有_主类型方案_：$forall alpha. (mu beta. unit + alpha times beta) -> sans("int")$，或者等价地，主约束类型方案：$forall alpha beta [beta = unit + alpha times beta]. beta -> sans("int")$。#footnote[译注　原式漏量化 $beta$。这里的模式同时量化元素类型 $alpha$ 和满足递归方程的列表类型 $beta$。下面的 OCaml 原例在 `length` 后多写了一个形参 `x`，这里也已删去。]刻画列表的这个循环等式，程序员从未写出，是推断出来的。

#sf[OCaml] 只在用户明确要求时才启用等价递归类型，即用命令 `ocaml -rectypes` 启动交互会话：
```ocaml
type ('a, 'b) sum = Left of 'a | Right of 'b
(* type ('a, 'b) sum = Left of 'a | Right of 'b *)
let rec length = function Left () -> 0 | Right (y, z) -> 1 + length z
(* val length : ((unit, 'b * 'a) sum as 'a) -> int = <fun> *)
```
注意，`-rectypes` 只是一个选项，默认并不开启。等价递归类型简单而强大，但在实践中也许_表达力过强_。仍在 `-rectypes` 选项下：
```ocaml
let rec map f = function [] -> [] | y :: z -> map f y :: map f z
(* val map : 'a -> ('b list as 'b) -> ('c list as 'c) = <fun> *)
map (fun x -> x + 1) [ 1; 2 ]
(* This expression has type int but is used with type 'a list as 'a *)
map () [[]; [[]]]
(* - : 'a list as 'a = [[]; [[]]] *)
```
有了等价递归类型，这个荒谬的 map 版本也会被接受，程序员的错误因此要推迟到后面才会发现。所以，#sf[OCaml] 类型检查器默认拒绝不经过对象类型或变体类型的类型循环。不过，在普通的 #sf[OCaml] 会话中（不使用 `-rectypes`），下面的代码仍被接受：
```ocaml
let f x = x#hello x;;
(* val f : (< hello : 'a -> 'b; .. > as 'a) -> 'b = <fun> *)
```
#sf[OCaml] 实现了一种在对象类型和变体类型处停止的部分出现检查：只要每条无限路径都穿过一个对象类型或变体类型，就允许等价递归类型。

=== 同构递归类型

在同构递归方法中，用户可以通过（可能相互递归的）_声明_引入新的_类型构造子_ $D$：
$ D space arrow(alpha) approx tau #h(3em) ("其中" ftv(tau) subset.eq macron(alpha)) $
每个这样的声明都添加一个一元构造子 $sans("fold") D$ 和一个一元析构子 $bl(sans("unfold")) D$，具有如下类型和新的归约规则：
$
  sans("fold") D : forall macron(alpha). tau -> D space arrow(alpha) #h(3em)
  bl(sans("unfold")) D : forall macron(alpha). D space arrow(alpha) -> tau #h(3em)
  bl(sans("unfold")) D space (sans("fold") D space v) --> v
$
理想情况下，同构递归类型不应带来任何运行时开销。一种解决方案是让目标语言使用等价递归类型，在编译到目标语言时消去这些构造子和析构子。另一种解决方案是把同构递归类型看作等价递归类型的一种限制：源语言中没有等价递归类型，但有两个一元析构子 $sans("fold") D$ 和 $bl(sans("unfold")) D$，其语义都是恒等函数。此时，主体归约在源语言中不成立，只在允许等价递归类型的完整语言中成立。#footnote[译注　原文此处写作 iso-recursive。把折叠或展开擦除为恒等函数，需要在目标语言中将递归类型与其展开视为相等。]析构子的应用也可以在编译期归约掉。

注意同构递归类型的表达力不如等价递归类型，因为没有与定型规则 #rule-name("Uniqueness") 相对应的机制。

例如，同构递归列表可以定义如下。参数化的同构递归列表类型是：$List alpha approx unit + alpha times List alpha$。空列表是：
#bl($sans("foldlist")$) $(sans("inj")_1 ()) : forall alpha. List alpha$。计算列表长度的函数是：
$
  mu(italic("length")). lambda italic("xs"). sans("case") (#bl($sans("unfold list")$) italic("xs")) sans("of") lambda(). 0 diamond.small lambda(x, italic("xs")). 1 + italic("length") space italic("xs") quad : quad forall alpha. List alpha -> sans("int")
$
_构造时折叠_，_析构时展开_。

在同构递归方法中，_类型始终是有限的_。类型 $List alpha$ 不过是把类型构造子应用于类型变量。因此，_类型推断不受影响_，出现检查仍然保留。

=== 代数数据类型

_代数数据类型_把同构递归类型与带标签的结构化积类型、和类型融为一体。这样既免去了显式折叠和展开的_冗长_，也避免了数字下标的_脆弱_和不便，改用具名的_记录字段_和_数据构造子_。例如，
$
  sans("foldlist") (sans("inj")_1 ()) quad "被替换为" quad italic("Nil") ()
$
代数数据类型构造子 $D$ 通过_记录类型_或_变体类型_定义引入：
$
  D space arrow(alpha) approx product_(ell in L) ell : tau_ell #h(5em) "或" #h(5em)
  D space arrow(alpha) approx sum_(ell in L) ell : tau_ell
$
$L$ 是由记录标签或数据构造子构成的有限集合 ${ell_1 dots ell_n}$，在给定的定义中是固定的。代数数据类型定义可以是相互递归的。

记录类型定义 $D space arrow(alpha) approx product_(ell in L) ell : tau_ell$ 引入一个 $n$ 元记录_构造子_和 $n$ 个一元记录_析构子_，具有如下类型：
$
  C & ::= dots | {ell_1 = dot, dots ell_n = dot} & #h(4em) d & ::= dots | (dot. ell_1) | dots | (dot. ell_n) \
  {ell_1 = dot, dots ell_n = dot} & : forall arrow(alpha). tau_(ell_1) -> dots tau_(ell_n) -> D space arrow(alpha) & dot. ell & : forall arrow(alpha). D space arrow(alpha) -> tau_ell
$
变体类型定义 $D space arrow(alpha) approx sum_(ell in L) ell : tau_ell$ 引入一元变体构造子和元数为 $n + 1$ 的变体析构子，具有如下类型：
$
  C ::= dots | (ell dot) #h(3em) d ::= dots | sans("case") dot sans("of") [ell_1 : dot diamond.small dots ell_n : dot] #h(3em) ell : forall arrow(alpha). tau_ell -> D space arrow(alpha) \
  sans("case") dot sans("of") [ell_1 : dot diamond.small dots ell_n : dot] : forall arrow(alpha) beta. D space arrow(alpha) -> (tau_(ell_1) -> beta) -> dots (tau_(ell_n) -> beta) -> beta
$
例如，列表的代数数据类型 $List alpha approx italic("Nil") : unit + italic("Cons") : alpha times List alpha$ 产生#footnote[译注　原文此处的列表析构子误留有一般形式中的省略号 $dots$，已删去。]：
$
  sans("case") dot sans("of") [italic("Nil") : dot diamond.small italic("Cons") : dot] & : quad forall alpha beta. List alpha -> (unit -> beta) -> ((alpha times List alpha) -> beta) -> beta \
  italic("Nil") & : quad forall alpha. unit -> List alpha \
  italic("Cons") & : quad forall alpha. (alpha times List alpha) -> List alpha
$
计算列表长度的函数是：
$
  mu(italic("length")). lambda x. sans("case") x sans("of") italic("Nil") : lambda(). 0 diamond.small italic("Cons") : lambda(y, z). 1 + italic("length") space z quad : quad forall alpha. List alpha -> sans("int")
$

#[*可变记录字段*] 在 #sf[OCaml] 中，记录字段可以声明为_可变的_。这会额外引入一个用来写入该字段的二元析构子 $(dot. ell <- dot)$，类型为 $forall arrow(alpha). D space arrow(alpha) -> tau_ell -> unit$。#footnote[译注　原文这里把 $D$ 的参数写作 $g$，此处按记录类型定义改为 $arrow(alpha)$。]然而，这样一来，记录构造也变成了析构子，因为它完全应用时_不是值_，而是会分配一块存储并返回其位置。因此，根据值限制，这类表达式的类型不能泛化。

== #sf[HM(X)]

如果像 Odersky et al. (1999) 引入的语言 #sf[HM(X)] 那样，采用_基于约束的_类型系统规范，类型推断的可靠性与完备性其实更容易证明。

在 #sf[HM(X)] 中，判断具有形式 $C, Gamma tack a : tau$，称为带约束的定型判断，读作_在假设 $C$ 和类型环境 $Gamma$ 之下，程序 $a$ 具有类型 $tau$_。这里，$C$ 约束判断中的自由类型变量，$Gamma$ 则给出 $a$ 的自由程序变量的类型。约束 $C$ 取遍一阶定型约束，只是要求类型约束不含自由程序变量。#footnote[译注　原文此后还有半句“In a constrained typing judgment $C, Gamma tack a : tau$,”，句子不完整（原文到此中断），此处略去。]

#fig(caption: [HM(X) 的定型规则])[
  #rules(
    rule(name: "hm-Var", $sigma = Gamma(x)$, $C forces exists sigma$, $C, Gamma tack x : sigma$),
    rule(name: "hm-Abs", $C, (Gamma, x : tau_0) tack a : tau$, $C, Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "hm-App", $C, Gamma tack a_1 : tau_2 -> tau_1$, $C, Gamma tack a_2 : tau_2$,
      $C, Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "hm-Let", $C, Gamma tack a_1 : sigma$, $C, (Gamma, x : sigma) tack a_2 : tau$,
      $C, Gamma tack kl x = a_1 ki a_2 : tau$),
    rule(name: "hm-Gen", $C and C_0, Gamma tack a : tau$, $arrow(alpha) fresh C, Gamma$,
      $C and exists arrow(alpha). C_0, Gamma tack a : forall macron(alpha)[C_0]. tau$),
  )
  #rules(
    rule(name: "hm-Inst", $C, Gamma tack a : forall arrow(alpha)[C_0]. tau$, $C and C_0, Gamma tack a : tau$),
    rule(name: "hm-Sub", $C, Gamma tack a : tau_1$, $C forces tau_1 <= tau_2$, $C, Gamma tack a : tau_2$),
    rule(name: "hm-Exists", $C, Gamma tack a : tau$, $arrow(alpha) fresh Gamma, tau$,
      $exists arrow(alpha). C, Gamma tack a : tau$),
  )
] <fig-hmx>

#sf[HM(X)] 中的参数 #sf[X] 代表约束语言的逻辑。到目前为止，我们只考虑了以相等为谓词的约束。不过，也可以把相等换成非对称的子类型谓词 $<=$，使约束语言更加丰富。

定型规则还用到约束之间的蕴涵谓词 $C forces C'$，它比约束等价更一般。蕴涵的定义符合预期：$C forces C'$ 当且仅当每个满足 $C$ 的 ground assignment 也满足 $C'$。

#sf[HM(X)] 的定型规则见#ref(<fig-hmx>)。此外，只在约束等价意义上不同的判断视为相同。规则 #rule-name("hm-Var") 前提中的约束 $exists sigma$ 是
$exists macron(alpha). C_0$ 的缩写，其中 $sigma$ 是 $forall macron(alpha)[C_0]. tau$。能用这些定型规则推导出来的判断称为有效判断。有效判断中的 $C$ 可能是不可满足的。如果存在某个 $tau$ 和某个_可满足的_约束 $C$，使 $C, Gamma tack a : tau$ 是有效判断，就说程序 $a$ 在环境 $Gamma$ 中是良类型的。

只考虑相等约束时，#sf[HM(=)] 实际上等价于 #sf[ML]：如果 $Gamma$ 和 $tau$ 只包含 Damas-Milner 类型方案，那么 $Gamma tack a : tau$ 在 #sf[ML] 中成立当且仅当 $tru, Gamma tack a : tau$ 在 #sf[HM(X)] 中成立。此外，如果 $C, Gamma tack a : tau$ 在 #sf[HM(X)] 中成立，且 $theta$ 是 $C$ 的一个幂等解，那么在 #sf[HM(X)] 中有 $tru, Gamma_theta tack a : tau_theta$，其中 $(dot)_theta$ 把 #sf[HM(X)] 的类型方案翻译为 #sf[ML] 的类型方案，并在翻译时顺带施加代换 $theta$。#footnote[译注　本段中后几处原文写作 #sf[HM(X)]，在只考虑相等约束的上下文中即指 #sf[HM(=)]。]

与 #sf[ML] 一样，这些定型规则有等价的语法制导表述。不过，既然约束中可以出现程序变量，就可以更进一步，把约束 $C$（不含自由程序变量）和类型环境 $Gamma$ 合并为单一的约束 $C$，其中可能含有自由程序变量。这样，判断具有形式 $C tack a : tau$，其中 $C$ 既约束类型变量，又为程序变量指派约束类型方案。这个类型系统称为 #sf[PCB(X)]，见#ref(<fig-pcbx>)#footnote[译注　原图 #rule-name("pcb-Abs") 的结论漏写了 $lambda x.$，这里依上面的恒等函数推导补出。]。它与 #sf[HM(X)] 等价，精确的比较参见 Pottier and Rémy (2005)。

下面是 #sf[PCB(X)] 中推导的一个例子#footnote[译注　原文在此推导树中将抽象规则标作 #rule-name("Fun")，而#ref(<fig-pcbx>) 中对应的规则名为 #rule-name("pcb-Abs")（其余规则名则直接省去 `pcb-` 前缀）。]，令 $a$ 为 $kl y = lambda x. x ki y space y$：
#{
  set text(size: 0.88em)
  rules(rule(name: "Exists",
    rule(name: "Let",
      rule(name: "Fun", rule(name: "Var", $x prec.eq alpha tack x : alpha$),
        $kl x : alpha_0 ki x prec.eq alpha tack lambda x. x : alpha_0 -> alpha$),
      rule(name: "App",
        rule(name: "Var", $y prec.eq beta_2 -> beta_1 tack y : beta_2 -> beta_1$),
        rule(name: "Var", $y prec.eq beta_2 tack y : beta_2$),
        $y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 tack y space y : beta_1$),
      $C tack a : beta_1$),
    $exists beta_2. C tack a : beta_1$))
}
其中 $C$ 为
$ kl y : forall alpha alpha_0 [kl x : alpha_0 ki x prec.eq alpha]. alpha_0 -> alpha ki y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 $

#fig(caption: [PCB(X) 的定型规则])[
  #rules(
    rule(name: "pcb-Var", $C forces x prec.eq tau$, $C tack x : tau$),
    rule(name: "pcb-Abs", $C tack a : tau$, $kl x : tau_0 ki C tack lambda x. a : tau_0 -> tau$),
    rule(name: "pcb-App", $C_1 tack a_1 : tau_2 -> tau_1$, $C_2 tack a_2 : tau_2$,
      $C_1 and C_2 tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "pcb-Let", $C_1 tack a_1 : tau_1$, $C_2 tack a_2 : tau_2$,
      $kl x : forall cal(V)[C_1]. tau_1 ki C_2 tack kl x = a_1 ki a_2 : tau_2$),
    rule(name: "pcb-Sub", $C tack a : tau_1$, $C and tau_1 <= tau_2 tack a : tau_2$),
    rule(name: "pcb-Exists", $C tack a : tau$, $alpha fresh tau$, $exists alpha. C tack a : tau$),
  )
] <fig-pcbx>

约束 $exists beta_2. C$ 可以化简如下：
$
  exists beta_2. C & = exists beta_2. kl y : forall alpha alpha_0 [alpha_0 = alpha]. alpha_0 -> alpha ki y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 \
  & equiv exists beta_2. kl y : forall alpha. alpha -> alpha ki y prec.eq beta_2 -> beta_1 and y prec.eq beta_2 \
  & equiv exists beta_2 alpha_1 alpha_2. quad alpha_1 -> alpha_1 = beta_2 -> beta_1 quad and quad alpha_2 -> alpha_2 = beta_2 \
  & equiv exists alpha. space beta_1 = alpha -> alpha
$
因此，我们也有 $exists alpha. space beta_1 = alpha -> alpha tack a : beta_1$。这个判断是有效的；其约束可满足，但并非对每个 $beta_1$ 都成立。#footnote[译注　原文称该判断“not a satisfiable one”，混淆了约束可满足（对某个赋值成立）与恒成立（等价于 $tru$）。令 $beta_1$ 取任一形如 $gt -> gt$ 的 ground type，该约束即有解。]然而，由规则 #rule-name("pcb-Sub") 和 #rule-name("pcb-Exists")，我们有 $exists beta_1. ((exists alpha. space beta_1 = alpha -> alpha) and beta_1 = beta -> beta) tack a : beta -> beta$#footnote[译注　原文漏掉了“$=$”和一个括号。]，它等价于 $tru tack a : beta -> beta$，这个判断既有效，其约束又对所有 $beta$ 恒成立。#footnote[译注　原文作“both valid and satisfiable”。]

#sf[ML] 的类型推断算法对 #sf[PCB(X)] 是可靠且完备的：
- _可靠性：_ $cg(a : tau) tack a : tau$。推断出的约束足以导出相应的定型判断。
- _完备性：_若 $C tack a : tau$，则 $C forces cg(a : tau)$。任何足以导出该定型判断的约束都蕴涵推断出的约束。

#[*注*] 我们对 #sf[HM(X)] 的介绍并不完整。#sf[HM(X)] 的较新表述另见 Skalka 和 Pottier (2002)，#sf[HM(X)] 若干变体的详细表述见 Pottier 和 Rémy (2005)。

我们对 #sf[ML] 类型可靠性的证明只适用于 #sf[HM(=)]。在一般情形下，只要逻辑 #sf[X] 满足一条公理，即箭头类型构造子在子类型关系下（对参数类型）是逆变的，就可以证明 #sf[HM(X)] 的类型可靠性。参见 Pottier 和 Rémy (2005)。

== System #sf[F] 中的类型重建

显式类型 System #sf[F] 的类型检查很容易，只是实现中施加类型代换时，必须仔细处理变量绑定和重命名。然而，正如我们所见，用完全显式的类型编程是不切实际的。

System #sf[F] 的完全类型推断长期悬而未决，直到 Wells (1999) 证明该问题不可判定：他证明它等价于半合一问题，而后者早先已被证明不可判定。（注意，完全类型推断问题与二阶合一并无直接关系，而是与半合一相关。）

因此，在 System #sf[F] 中只能做_部分类型推断_：要么类型推断是不完备的，要么必须提供一定数量的类型标注。实践中有几种方案，可以省去大量冗余的类型标注。

=== 基于二阶合一的类型推断

完全类型推断等价于半合一。然而，如果类型抽象和类型应用的所有位置都显式写出，只有类型本身是隐式的，类型推断就等价于二阶合一。此时项的语法为
$ M ::= x | lambda x : ?. M | M space M | Lambda ?. M | M space ? $
其中问号代表待推断的类型变量和类型。尽管二阶合一问题不可判定，但有一些半算法在常见情况下往往表现良好。这一方法由 Pfenning (1988) 提出。

事实上，基于二阶合一的部分类型推断可以与类型检查混合使用：一方面，像显式类型 System #sf[F] 那样重新引入显式多态；另一方面，由程序员显式指明何处需要隐式实例化，再像上面那样用二阶合一求解。源语言为：
$
  M ::= x | lambda x : tau. M | M space M | Lambda alpha. M | M space tau | lambda x : ?. M | M space ? | kl f = Lambda^? alpha_1. dots Lambda^? alpha_n. M ki M
$
新的 let 绑定形式用来声明哪些类型参数是隐式的。这样，每次使用所绑定的变量 $f$ 时，都会在相应位置自动插入类型应用的空位，再用二阶合一推断其中省略的类型实参。也就是说，新的 let 绑定形式可以理解为：
$
  kl f = Lambda^? alpha_1. dots Lambda^? alpha_n. M_1 ki M_2 quad eq.delta quad
  kl f = Lambda alpha_1. dots Lambda alpha_n. M_1 ki [f |-> f space ? dots ?] M_2
$
这一语言中的类型推断仍可归结为二阶合一。

=== 双向类型推断

#let up = sym.arrow.t.double
#let dn = sym.arrow.b.double
显式的简单类型 $lambda$-演算的类型检查很容易，因为定型规则有算法解读。这不仅意味着规则是语法制导的，还意味着判断可以读作函数，部分参数是输入，其余是输出。在隐式演算中，规则仍是语法制导的，但其中一些没有显而易见的算法解读。通常，在判断 $Gamma tack a : tau$ 中，$Gamma$ 和 $a$ 是输入，$tau$ 是输出，可以表示为 $Gamma^arrow.t tack a^arrow.t : tau^arrow.b$。然而，在抽象的规则中：
#rules(rule(name: "Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$))
类型 $tau_0$ 在前提中用作输入，在结论中却用作输出。因此，隐式简单类型 $lambda$-演算的类型检查并不简单。不过，在某些情况下，函数的类型是已知的，_例如_把它作为参数传给一个类型已知的表达式时。这时只需检查给定的类型确实正确即可。

#fig(caption: [简单类型 $lambda$-演算的双向类型检查])[
  #rules(
    rule(name: "Var-I", $tau = Gamma(x)$, $Gamma tack x up tau$),
    rule(name: "Abs-C", $Gamma, x : tau_0 tack a dn tau$, $Gamma tack lambda x. a dn tau_0 -> tau$),
    rule(name: "App-I", $Gamma tack a_1 up tau_2 -> tau_1$, $Gamma tack a_2 dn tau_2$,
      $Gamma tack a_1 space a_2 up tau_1$),
    rule(name: "I-C", $Gamma tack a up tau$, $Gamma tack a dn tau$),
  )
  #rules(
    rule(name: "Annot-I", $Gamma tack a dn tau$, $Gamma tack (a : tau) up tau$),
    rule(name: "Abs-I", $Gamma, x : tau_0 tack a up tau$, $Gamma tack lambda x : tau_0. a up tau_0 -> tau$),
  )
] <fig-bidir>

#fig(caption: [双向推导的例子])[
  #rules(rule(name: "Abs-C",
    rule(name: "I-C",
      rule(name: "App-I",
        rule(name: "Var-I", $Gamma tack f up tau$),
        rule(name: "Abs-C",
          rule(name: "I-C", rule(name: "Var-I", $Gamma, x : tau_1 tack x up tau_1$),
            $Gamma, x : tau_1 tack x dn tau_1$),
          $Gamma tack lambda x. x dn tau_1 -> tau_1$),
        $Gamma tack f space (lambda x. x) up tau_2$),
      $Gamma tack f space (lambda x. x) dn tau_2$),
    $emptyset tack lambda f. f space (lambda x. x) dn tau -> tau_2$))
] <fig-bidir-ex>

形式上，需要根据返回类型已知还是未知，对定型判断作不同的算法解读。我们可以把定型判断 $Gamma tack a : tau$ 拆分为两个判断：$Gamma tack a dn tau$ 检查 $a$ 是否可以具有类型 $tau$，$Gamma tack a up tau$ 推断 $a$ 的类型 $tau$（标明信息流向，则写作 $Gamma^arrow.t tack a^arrow.t dn tau^arrow.t$ 和 $Gamma^arrow.t tack a^arrow.t up tau^arrow.b$）。两个判断都由#ref(<fig-bidir>) 的规则递归定义：检查模式在需要时可以调用推断模式；反过来，标注可以把推断模式切换为检查模式。（作为特例，抽象上的类型标注可以启用推断模式。）

#ref(<fig-bidir-ex>) 给出了一个双向推导的例子。类型 $tau$ 代表 $(tau_1 -> tau_1) -> tau_2$，环境 $Gamma$ 是 $f : tau$。#footnote[译注　按#ref(<fig-bidir>)，内层从推断转为检查的规则名为 I-C，最外层的 Abs-C 检查未标注形参的抽象。原图分别写作 C-I 和 $lambda f : tau$。]

双向方法可以扩展，用来处理多态类型，但会更复杂。这一思想源自 Cardelli (1993)，因 Pierce 和 Turner (2000) 以及 Odersky et al. (2001) 而广为人知，至今仍在改进（Dunfield, 2009）。

#[*直谓多态*] 带直谓多态的双向类型推断是一个有趣的特例。直谓多态是对 System #sf[F] 中非直谓多态的一种限制：在直谓多态中，类型是分层的，多态类型只能用简单类型实例化。

有趣的是，此时部分类型推断仍可归结为混合前缀下的定型约束（Rémy, 2005; Jones et al., 2006）。遗憾的是，直谓多态限制太强，不适合程序设计语言：多态值常常需要放进数据结构中，而这些数据结构的构造子是多态的，直谓多态却不允许用多态类型隐式地实例化多态构造子#footnote[译注　原文此处作“impredicative”，按文意应为“predicative”。]。

也可以使用有层次的类型：秩为 $n$ 的多态类型可以用秩严格更低的多态类型实例化。这提高了表达力，但 #sf[F] 的表达力仍强于所有 $sans("F")^n$ 的并。

基于一阶约束的类型推断不适用于更高的秩。

#[*局部类型推断*] 有一种方法比_全局_双向类型推断更简单，由 Pierce 和 Turner 提出，Odersky et al. 加以改进：_局部地_做双向类型推断，_即_对每个节点只考察其周围的一小块上下文。

#[*子类型*] 有趣的是，双向类型推断很容易扩展到带子类型的情形，基于二阶合一的方法则不然。

=== #sf[MLF] 中的部分类型推断 <gloss-mlf>

语言 #sf[MLF]（Le Botlan and Rémy, 2009; Rémy and Yakobowski, 2008）是 System #sf[F] 的一个扩展，专为部分类型推断而设计，确切地说，是为了在 System #sf[F] 中做 #sf[ML] 风格的类型推断。也就是说，推断算法同样执行一阶合一和激进的 #sf[ML] 风格 let 泛化，只是类型可以是二阶的。有趣的是，在 #sf[MLF] 中，只有以多态方式使用的函数参数才需要标注；类型抽象和类型应用总是隐式的#footnote[译注　原文作“type abstractions and type annotation”，按文意应为类型应用。]。然而，为了类型推断，#sf[MLF] 引入了更丰富的类型，能让更多表达式具有主类型（原文所谓“more principal types”），但这些类型也更难读懂。#sf[MLF] 的类型推断方法可以看作把 #sf[ML] 基于约束的类型推断推广到多态类型。

#pagebreak(weak: true)
== 证明与习题解答

#proofsec("proof-cg-sound")[定理 22 的证明]

我们对 $a$ 作归纳，证明 $phi.alt tack cg(Gamma tack a : tau)$ 当且仅当 $phi.alt Gamma tack a : phi.alt tau$。两个方向的论证相似，但往往不完全相同，直接用等价关系推理容易出错，因此我们分别证明两个方向的蕴涵。这样证明稍长，但所有情形都很容易。#footnote[译注　原文在应用与抽象两种情形中混用了若干类型和赋值记号。这里依#ref(<fig-cg-stlc>) 对 $Gamma$ 和 $tau$ 选取新鲜类型变量，保证更新赋值后两者的解释不变。]

_情形 $a$ 为 $x$_：设 $phi.alt Gamma tack a : phi.alt tau$。由定型的反演，这个判断必定由规则 #rule-name("Var") 推出。因此
$phi.alt tau = phi.alt Gamma(x)$。由满足关系的定义，这蕴涵 $phi.alt tack tau = Gamma(x)$。由类型约束的定义，这就是 $phi.alt tack cg(Gamma tack a : tau)$。

反过来，设 $phi.alt tack cg(Gamma tack a : tau)$。由类型约束的定义，这就是 $phi.alt tack tau = Gamma(x)$。由满足关系的反演，必有
$phi.alt tau = phi.alt Gamma(x)$。因此，由规则 #rule-name("Var")，有 $phi.alt Gamma tack a : phi.alt tau$。

_情形 $a$ 为 $a_1 space a_2$_：设 $phi.alt Gamma tack a : phi.alt tau$。由规则 #rule-name("App")，可取 ground type $tau_2$ 使得 $phi.alt Gamma tack a_1 : tau_2 -> phi.alt tau$ 且 $phi.alt Gamma tack a_2 : tau_2$。选取 $beta fresh Gamma, tau$，令 $phi.alt' = phi.alt[beta |-> tau_2]$。我们有 $phi.alt' Gamma tack a_1 : phi.alt' beta -> phi.alt' tau$ 且 $phi.alt' Gamma tack a_2 : phi.alt' beta$。因此，由归纳假设，$phi.alt' tack cg(Gamma tack a_1 : beta -> tau)$ 且 $phi.alt' tack cg(Gamma tack a_2 : beta)$。于是，$phi.alt tack exists beta. (cg(Gamma tack a_1 : beta -> tau) and cg(Gamma tack a_2 : beta))$，_即_ $phi.alt tack cg(Gamma tack a : tau)$。

反过来，设 $phi.alt tack cg(Gamma tack a : tau)$。我们有 $phi.alt tack exists beta. (cg(Gamma tack a_2 : beta) and cg(Gamma tack a_1 : beta -> tau))$。根据约束生成的条件可取 $beta fresh Gamma, tau$。按存在量化的解释，存在 ground type $tau_2$，使更新后的指派 $phi.alt' = phi.alt[beta |-> tau_2]$ 满足 $cg(Gamma tack a_2 : beta) and cg(Gamma tack a_1 : beta -> tau)$。由归纳假设，这蕴涵 $phi.alt' Gamma tack a_2 : phi.alt' beta$ 且 $phi.alt' Gamma tack a_1 : phi.alt' beta -> phi.alt' tau$，_即_ $phi.alt Gamma tack a_2 : tau_2$ 且 $phi.alt Gamma tack a_1 : tau_2 -> phi.alt tau$。由规则 #rule-name("App")，有 $phi.alt Gamma tack a_1 space a_2 : phi.alt tau$。

_情形 $a$ 为 $lambda x. a_1$_：设 $phi.alt Gamma tack a : phi.alt tau$。_不失一般性_地可以假定 $x fresh Gamma$。由抽象规则 #rule-name("Abs")#footnote[译注　原文在此称作 #rule-name("Fun")。]，必定存在 $tau_1$ 和 $tau_2$ 使得 $phi.alt Gamma, x : tau_2 tack a_1 : tau_1$ 且 $phi.alt tau = tau_2 -> tau_1$。选取相异的 $beta_1, beta_2 fresh Gamma, tau$，令 $phi.alt' = phi.alt[beta_2 |-> tau_2, beta_1 |-> tau_1]$。则 $phi.alt'(Gamma, x : beta_2) tack a_1 : phi.alt' beta_1$ 和 $phi.alt' tau = phi.alt'(beta_2 -> beta_1)$ 都成立。前者由归纳假设给出 $phi.alt' tack cg(Gamma, x : beta_2 tack a_1 : beta_1)$，后者给出 $phi.alt' tack tau = beta_2 -> beta_1$。因此，$phi.alt tack exists beta_1 beta_2. (cg(Gamma, x : beta_2 tack a_1 : beta_1) and tau = beta_2 -> beta_1)$。即 $phi.alt tack cg(Gamma tack a : tau)$。

反过来，设 $phi.alt tack cg(Gamma tack a : tau)$。由约束的定义，对某个不在 $Gamma$ 的定义域中的 $x$，有 $phi.alt tack exists beta_1 beta_2. (cg(Gamma, x : beta_2 tack a_1 : beta_1) and tau = beta_2 -> beta_1)$。可以选取相异的 $beta_1, beta_2 fresh Gamma, tau$。按存在量化的解释，存在 ground type $tau_1$、$tau_2$，使更新后的指派 $phi.alt' = phi.alt[beta_2 |-> tau_2, beta_1 |-> tau_1]$ 同时满足 $cg(Gamma, x : beta_2 tack a_1 : beta_1)$ 和 $tau = beta_2 -> beta_1$。由归纳假设，$phi.alt'(Gamma, x : beta_2) tack a_1 : phi.alt' beta_1$ 且 $phi.alt' tau = phi.alt'(beta_2 -> beta_1)$。即 $phi.alt Gamma, x : tau_2 tack a_1 : tau_1$ 且 $phi.alt tau = tau_2 -> tau_1$。因此，由规则 #rule-name("Abs")，有 $phi.alt Gamma tack a : phi.alt tau$。

#solution(id: "minimal-deriv")[参见 Bjørner (1994)。]

#solution(id: "closed-types")[
  考虑模块 $sans("struct") f = kl f = lambda x. x ki f space f sans("end")$。在核心 ML 中，该表达式具有主类型 $alpha -> alpha$，但 $alpha$ 不能泛化。因此，$sans("sig") f : forall alpha. alpha -> alpha sans("end")$ 不是该模块的签名；$sans("sig") f : alpha -> alpha sans("end")$ 也不是，因为它不是良构的。对任意闭类型 $tau$，#footnote[译注　原文作“for any $tau$”，此处补出“闭”字：签名中的 $tau$ 须是不含类型变量的类型，签名才是良构的。]一个正确的签名是 $sans("sig") f : tau -> tau sans("end")$，但这些签名中没有最一般的。
]
