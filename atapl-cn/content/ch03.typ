#import "figures/rules.typ": added, derivation, grammar, infer, rule-figure, section

#let at = $thin "at" thin$
#let untag = math.class("binary", $thin !thin$)
#let tagged(v, p) = $lr(chevron.l #v chevron.r)_#p$
#let er(t) = $lr(bar.double #t bar.double)$
#let tt = $"tt"$
#let ff = $"ff"$
#let fix = $"fix"$
#let stt = $scripts(-->)^"t"$
#let stBL = $scripts(-->)^"BL"$
#let st1 = $scripts(-->)^"t1"$
#let st2 = $scripts(-->)^"t2"$
// 效应类型 ϕT：效应写在类型左上方。
#let ef(p, T) = $attach(#T, tl: #p)$
#let bul = $bullet$
#let new = $"new"$
#let frv = $"frv"$
#let ra(p) = $⟦#p⟧$
#let ra2(p, q) = $⟦#p, #q⟧$
#let sRAL = $scripts(-->)^"RAL"$
#let evalR = $"eval"_R$
#let bang = $scripts(->)^(*!)$

= 第 3 章　效应类型与基于区域的内存管理 <atapl-3>

#align(right)[_Fritz Henglein、Henning Makholm、Henning Niss_]

*基于类型的程序分析*，是以类型系统的概念、理论和技术为基础的程序分析；这些概念、理论和技术原本是为类型系统而发展，用来定义程序设计语言的。这是一个广阔的研究领域，应用众多，实际影响也相当大。其应用包括严格性分析、数据表示分析、绑定时间分析、软定型（也称动态定型推断）、装箱分析、指针别名分析、值流分析（及其所有应用）、基于区域的内存管理、通信拓扑分析、2000 年问题类型分析、密码协议验证、加锁、竞争检测等；更多应用的概览见 Palsberg（2001）。

本章介绍基于*类型与效应系统*（或称*效应类型系统*）的基于类型的程序分析，并说明它们在基于区域的内存管理中的应用，后者正是本章最终的关注点。经典的类型系统表达值的性质，而不涉及得出这些值的计算；效应类型则描述计算的所有重要效应，而不只是计算的结果。基于区域的内存管理，指的是这样一种编程方式：堆数据分配在一个个单独管理的*区域*中，区域被显式地分配和释放。我们将会看到，最先进的基于区域的内存管理利用效应类型系统来确保*区域安全*，即保证在运行时不会访问未分配或已释放的区域。

== 3.1　引言与概览 <atapl-3-1>

基于区域的内存管理有成熟的理论，经过了面向实践的工程打磨，并已部署在工业级的语言实现和原型系统中。我们对基于区域的内存管理的现状作一个综合性的回顾，并以它为应用领域，逐步建立效应类型系统的基本概念。

=== 值流与简单的效应分析

在 §3.2 中，我们引入 BL，这是一门标准的有类型高阶函数式语言。然后我们给出 BL 的一个扩展 TL，它带有原子*标签* $p$（标记、名字），以及相应的*加标*操作 $t at p$ 和*去标*操作 $t untag p$。对 $t at p$ 求值，会为 $t$ 的值 $v$ 配上标签 $p$，得到加标的值 $tagged(v, p)$；相应地，对 $t untag p'$ 求值，只是在返回 $v$ 之前检查 $t$ 的值 $tagged(v, p)$ 中的 $p$ 是否等于标签 $p'$。我们给出一个类型系统，保证 $t untag p'$ 中的检查总会成功。因此，标签及其操作可以看作注解，借助它们就能追踪值在运行时何处创建、何处使用；底层 BL 程序的值流信息也由此显式地表达出来。只要把标签重新解释为区域，把加标／去标操作重新解释为区域访问操作，TL 及其表达的值流信息就与基于区域的内存管理联系了起来。于是，表达式 $t at p$ 重新解释为“对 $t$ 求值，把结果分配在 $p$ 所绑定的区域中，并返回相应的指针”，$t untag p$ 则重新解释为“对 $t$ 求值，得到一个指向 $p$ 所绑定区域的指针，并从那里取出内容”。剩下的问题是弄清楚何时分配、何时释放一个区域。基本的想法是从定型推导中提取区域 $rho$ 中各个值的生命周期信息：（子）项 $t$ 用到区域 $rho$，但如果 $t$ 定型后，$rho$ 既不出现在定型假设中，也不出现在结果中，我们就据此认为，在对 $t$ 求值之前和之后，$rho$ 都不需要存在。因此，我们可以这样对 $t$ 求值：先分配一个新区域 $rho$，再对 $t$ 求值，最后释放 $rho$。为了表达这一点，我们为 TL 扩充一个构造 $"new" rho . t$，并加入直截了当的求值规则和定型规则，得到语言 STL。§3.2 最后指出 STL 是不可靠的，因为定型判断没有刻画词法闭包的环境部分对区域的访问；也就是说，计算（求值）本身的重要性质，没有反映在这些计算所产生的值（的类型）中。

这种不可靠性促使我们使用效应类型系统来刻画求值期间对区域的访问。在 §3.3 中，我们引入效应类型（类型与效应），把求值的相关效应（对区域的访问）与求值结果的类型一并表示出来。有了显式的效应，用定型判断解释生命周期、据此分配和释放区域的基本做法就是可靠的，因为对区域的所有访问，包括来自词法闭包环境部分的访问，都表示在表达式的效应中。

=== 基于区域的效应分析

§3.2 和 §3.3 着眼于类型、效应、值流信息以及定型判断的生命周期解释在概念上的作用，其中的类型系统是单态的，区域也不能作为参数传递。§3.4 转向实际可用的基于区域的内存管理，在区域注解中加入区域抽象和区域应用，从而为区域多态打下基础；区域多态对实用性至关重要。这一节的关键结果是*条件正确性*：如果一个带区域注解的程序不出错（特别是不访问未分配或已释放的区域），那么它与不带区域注解的底层程序有相同的结果。单凭这个结果就可以知道，区域注解可能在求值期间引入错误，但除此之外不会改变底层程序的语义。值得注意的是，条件正确性对所有带区域注解的项都成立，与任何类型系统无关。

§3.5 给出 TT，即 Tofte–Talpin 区域类型系统，采用简化的形式并适配于我们的设定。这一节的主要结果是*类型可靠性*：任何带 TT 注解的项都不会出错。把可靠性与条件正确性结合起来，就得到*正确性*：带 TT 注解的程序与底层不带注解的程序产生相同的结果。这一节突出了类型系统的作用：它的任务是保证可靠性；条件正确性已经另有保障了。

=== 基于区域的系统：推断与系统

一个给定的底层程序通常有许多不同的、注解良好的版本，它们全都是正确的。它们的效率特征并不相同：有些在执行期间保留区域的时间比另一些长得多。在 §3.6 中，我们转向如何自动推断“好的”区域注解这个问题。区域推断在技术上很复杂。这一节讨论用于 TT 推断以及若干受限情形的算法技术，详细的描述则指引读者参阅相关文献。

Tofte–Talpin 类型系统强制区域的分配与释放遵守栈式纪律，由一种词法作用域的区域创建表达式来驱动。§3.7 介绍对其标准实现的改进，它们能提高词法作用域区域的性能：区域重置，以及延迟分配／提前释放。这一节还讨论区域生命周期子类型，以及区域的分配与释放完全脱钩的系统：用于 continuation-passing style 程序的能力演算，以及命令式区域。

最后，§3.8 综述以静态方式检查的、基于区域的内存管理的各种实现：ML Kit with Regions，一个 Standard ML 编译器；Cyclone 和 Vault，它们是带显式区域管理和其他新颖扩展的类型安全的类 C 语言；以及面向 Java 和 Prolog 的原型系统。这一节还简要回顾另一些支持基于区域编程的系统和库，它们不提供静态的区域安全保证，只有动态的区域错误检测，或者根本没有检测。

== 3.2　借助标签定型刻画值流 <atapl-3-2>

语言 BL，也称为有限 PCF（Jung 和 Stoughton，1993；Loader，2001），是带一般递归（fix）、布尔值和按值调用语义的简单类型 λ 演算。它是底层语言，本节将基于效应类型系统为它建立基于区域的内存管理。其语法和小步操作语义见图 3-1。

#rule-figure("3-1", [基础语言 BL], [BL], breakable: true)[
#section[项]
#grammar(
  ($t$, [项：], (($v$, [值表达式]), ($x$, [变量]), ($t thin t$, [应用]), ($"if" t "then" t "else" t$, [条件]), ($fix x . t$, [递归]))),
  ($v$, [值表达式：], (($lambda x . t$, [抽象]), ($b v$, [真值]))),
  ($b v$, [真值：], (($tt$, [真]), ($ff$, [假]))),
)
#section[求值规则][$t --> t'$]
$ (lambda x . t_12) thin v_2 --> [x |-> v_2] t_12 quad ("E-Beta") $
$ fix x . t --> [x |-> fix x . t] t quad ("E-FixBeta") $
$ "if" tt "then" t_2 "else" t_3 --> t_2 quad ("E-IfTrue") $
$ "if" ff "then" t_2 "else" t_3 --> t_3 quad ("E-IfFalse") $
$ (t_1 --> t'_1) / (t_1 thin t_2 --> t'_1 thin t_2) quad ("E-App1") $
$ (t_2 --> t'_2) / (v_1 thin t_2 --> v_1 thin t'_2) quad ("E-App2") $
$ (t_1 --> t'_1) / ("if" t_1 "then" t_2 "else" t_3 --> "if" t'_1 "then" t_2 "else" t_3) quad ("E-If") $
#section[类型]
#grammar(
  ($T$, [类型：], (($"bool"$, [布尔类型]), ($T -> T$, [函数类型]))),
)
#section[定型规则][$Gamma tack t : T$]
$ (x in.not Gamma') / (Gamma, x : T, Gamma' tack x : T) quad ("T-Var") $
$ Gamma tack b v : "bool" quad ("T-Bool") $
$ (Gamma tack t_1 : "bool" quad Gamma tack t_2 : T quad Gamma tack t_3 : T) / (Gamma tack "if" t_1 "then" t_2 "else" t_3 : T) quad ("T-If") $
$ (Gamma, x : T_1 tack t : T_2) / (Gamma tack lambda x . t : T_1 -> T_2) quad ("T-Abs") $
$ (Gamma tack t_0 : T_1 -> T_2 quad Gamma tack t_1 : T_1) / (Gamma tack t_0 thin t_1 : T_2) quad ("T-App") $
$ (Gamma, x : T tack t : T) / (Gamma tack fix x . t : T) quad ("T-Fix") $
#section[派生形式]
$ "let" x = t_1 "in" t_2 eq.def (lambda x . t_2) thin t_1 $
]

=== 加标语言

本小节介绍 TL，它为 BL 扩充了显式的加标与去标操作。其语法和操作语义见图 3-2，是对图 3-1 中 BL 定义的扩展。

标签变量范畴 $rho$ 指一个可数的标签变量集合 $rho_0, rho_1, dots$。与普通的程序变量一样，标签变量是原子的，没有内部结构。为方便起见，我们可以把*标签表达式*简称为*标签*。目前标签 $p$ 只能由标签变量构成；以后我们会扩展 $p$。考虑到以后要重新解释它们，我们也把标签变量称为*区域变量*，把标签称为*区域*或*位置*。

在操作上，对 $t at p$ 求值就是给 $t$ 的值加上标签 $p$。我们把给值 $v$ 加上标签 $p$ 的结果写作 $tagged(v, p)$。去标操作 $t untag p'$ #footnote[原书此处误作 $t at p'$。——译者注]把 $t$ 求值为一个加标的值 $tagged(v, p)$，检查其标签 $p$ 是否与 $p'$ 相符；若相符，就返回底层的值 $v$。如果标签不相符，求值就会卡住——它*出错*了。我们将会看到，TL 的定型规则保证良类型的项在求值时绝不会以这种方式出错。

#rule-figure("3-2", [加标语言 TL（BL 的扩展）], [TL], basis: [扩展 BL（图 3-1）])[
#section[新增的项]
#grammar(
  ($t$, [项：], (($dots$, []), ($t at p$, [加标]), ($t untag p$, [去标]))),
  ($v$, [值表达式：], (($dots$, []), ($tagged(v, p)$, [加标的值]))),
  ($p$, [标签表达式：], (($rho$, [标签变量]),)),
)
#section[新增的求值规则][$t --> t'$]
$ (t --> t') / (t at rho --> t' at rho) quad ("E-Tag") $
$ v at rho --> tagged(v, rho) quad ("E-TagBeta") $
$ (t --> t') / (t untag rho --> t' untag rho) quad ("E-Untag") $
$ tagged(v, rho) untag rho --> v quad ("E-UntagBeta") $
#section[新增的类型]
#grammar(
  ($T$, [类型：], (($dots$, []), ($T at p$, [加标值类型]))),
)
#section[新增的定型规则][$Gamma tack t : T$]
$ (Gamma tack t : T) / (Gamma tack t at p : T at p) quad ("T-Tag") $
$ (Gamma tack t : T at p) / (Gamma tack t untag p : T) quad ("T-Untag") $
$ (Gamma tack v : T) / (Gamma tack tagged(v, p) : T at p) quad ("T-TagValue") $
]

加标与去标操作的作用，是为某些值的集合命名，并标出这些值在何处构造、在何处使用。注意以下几点：

- 一个项的多个子项可以带有相同的标签。
- 即使一个标签在程序中只出现一次，它在运行时也可能标在多个值上；例如，在 $lambda x_0 . (x_0 at rho_0)$ 中，如果该函数以不同的实参值被调用多次，同一个标签 $rho_0$ 就会标在多个值上。
- 标签让我们能够区分在不同位置产生的值，即使它们在外延上相等；例如，在调用 $f thin (tt at rho_0) thin (tt at rho_1)$ 中，即使两个实参是相同的值，我们也能分别追踪对它们的使用。
- 我们区分 $v at p$ 和 $tagged(v, p)$。前者表示一个尚未求值的表达式，其中 $v$ 还没有加上标签 $p$；后者表示执行加标之后的结果。以后把标签解释为区域时，这一区别将很重要：对前者求值会产生访问区域 $p$ 的效应，而后者则不会。

如果一个项没有变量的自由出现，就称它是*封闭*的。（封闭的项可以有标签变量的自由出现。）封闭的值表达式就是*值*。

如果 $t --> t'$ 可以由 TL 的求值规则（即图 3-1 和图 3-2 两者的求值规则）推出，我们就写 $t stt t'$。如果不存在项 $t'$ 使得 $t stt t'$，就称项 $t$ 是*终止*的（或称*终止状态*）。每个值表达式都是终止的。我们把所有不是值表达式的终止状态称为*卡住*的（或*卡住状态*）。

如果 $t stt^* t'$ 且 $t'$ 是终止的，我们就写 $t arrow.b t'$。如果存在 $t'$ 使得 $t arrow.b t'$，我们就写 $t arrow.b$。如果 $t$ 没有终止状态，因而不会终结，我们就写 $t arrow.t$。

为简单起见，我们把 BL 看作 TL 的一个子集。这样做是合理的，因为所有 BL 项也都是 TL 项，并且 TL 的求值关系和定型关系都是 BL 的相应关系的保守扩展。为了强调，若 $t stt t'$ 且 $t$、$t'$ 都是 BL 项，我们可以写 $t stBL t'$。

=== 作为值流信息的标签

一个 TL 项的*标签擦除*（或简称*擦除*），是把其中出现的所有 $at p$、$untag p$ 和 $tagged(., p)$ 都抹去之后所得的 BL 项。更确切地说，我们如下定义擦除及其逆——补全：

*3.2.1　定义〔擦除，补全〕*　设 $t in "TL"$。项 $t$ 的擦除 $er(t)$ 定义如下：

$ er(x) &= x \
  er(t_1 thin t_2) &= er(t_1) thin er(t_2) \
  er("if" t_1 "then" t_2 "else" t_3) &= "if" er(t_1) "then" er(t_2) "else" er(t_3) \
  er(fix x . t) &= fix x . er(t) \
  er(lambda x . t) &= lambda x . er(t) \
  er(tt) &= tt \
  er(ff) &= ff \
  er(t at p) &= er(t) \
  er(t untag p) &= er(t) \
  er(tagged(v, p)) &= er(v) $

反过来，若 $er(t') = t$，就称 TL 项 $t'$ 是 BL 项 $t$ 的一个*补全*。□

注意，擦除是 BL 项。还要注意，擦除对代换封闭：

*3.2.2　命题*　$er([x |-> t_2] t_1) = [x |-> er(t_2)] er(t_1)$。□

*构造子／析构子补全*（或简称 *con/decon 补全*）是这样一种补全：每个值表达式都加标，每个析构性的上下文中都去标，标签不得出现在其他任何地方。形式上，con/decon 补全由图 3-3 中的 $t$ 生成。

#rule-figure("3-3", [con/decon 补全], [])[
#section[con/decon 补全模板]
#grammar(
  ($t$, [：], (($v$, []), ($x$, []), ($(t untag p) thin t$, []), ($"if" (t untag p) "then" t "else" t$, []), ($fix x . t$, []))),
  ($v$, [：], (($(lambda x . t) at p$, [抽象]), ($b v at p$, [真值]))),
  ($b v$, [真值：], (($tt$, [真]), ($ff$, [假]))),
)
]

在 con/decon 补全中，每个值一创建就加上标签；而在底层未加标的值被析构之前——也就是当它要用作函数应用中的函数，或用作条件中的布尔测试时——立即检查并去掉这个标签。这样，$t untag p$ 中的标签 $p$ 就告诉我们，$t$ 的值可能是由哪些值表达式构造的。

然而，要使这一点成立，TL 项的求值就不能由于可约式 $tagged(v, rho) untag rho'$ 中标签不匹配而卡住。直观上，原因如下。如果 $t$ 求值为 $tagged(tt, rho_0)$，那么断定对 $t untag rho_1$ 的求值使用了原源程序中由标签为 $rho_1$ 的值表达式构造的值，显然是错误的。不过要注意，$tagged(tt, rho_0) untag rho_1$ 是卡住的，这意味着 $t untag rho_1$ 会卡住。反过来，如果一次求值不卡住，那么它所有形如 $tagged(tt, rho) untag rho'$ 的计算步骤都会成功，而这只有在 $rho = rho'$ 时才可能。这时，子项 $t untag rho$ 就表明 $t$ 的值是由某个标签为 $rho$ 的值表达式构造的。

我们将会看到，TL 的类型系统保证在（良类型的）TL 项的求值过程中不会出现卡住状态。因此，TL 项中的标签信息可以可靠地解释为值流信息。

*3.2.3　例*　考虑 BL 程序 $t_0$：

```
let fst= λu.λv.u in
  (let x = λp.p tt ff in λy.λq.q (x fst) y)
  tt
```

值流分析应当告诉我们：`x` 可能被应用于 `fst`（这很容易看出），`fst` 可能被应用于 `tt`（这从源代码上看并不显然），λ 抽象 `λy.λq.q (x fst) y` 可能被应用于 `tt`，而 `λq.q (x fst) y` 在任何地方都不会被应用。#footnote[原书此处把这两个 λ 抽象误作 `λy.λp.p (x fst) y` 和 `λp.p (x fst) y`，与上面的程序不符。——译者注]

$t_0$ 的如下 con/decon 补全 $t_1$ 刻画了这些信息：

$ & "let" "fst" = lambda_(l_K) u . lambda_(l_b) v . u "in" \
  & quad ("let" x = lambda_(l_x) p . ((p^(l_K) thin tt_(l_t))^(l_b) thin ff_(l_f)) "in" \
  & quad quad lambda_(l_f) y . lambda_(l_c) q . ((q^(l_q) thin (x^(l_x) thin "fst"))^(l_d) thin y)) \
  & quad tt_(l_t) $

为使补全更易读，我们把 $(lambda x . t) at p$ 写作 $lambda_p x . t$，把 $b v at p$ 写作 $b v_p$，把 $(t untag p) thin t'$ 写作 $(t^p thin t')$。□

*3.2.4　习题〔★，↛〕*　给出 $t_1$ 的一个 TL 定型推导，以说明 $t_1$ 是 TL 项。□

*3.2.5　习题〔★，↛〕*　给出一个归约序列 $t_1 stt dots stt t_k$，使得 $t_k$ 是终止的。其中出现了哪些（E-UntagBeta）归约步骤？这些步骤中出现了哪些标签？□

*3.2.6　习题〔★，↛〕*　注意 $t_0$ 是 $t_1$ 的擦除：$er(t_1) = t_0$。给出一个归约序列 $er(t_1) stBL dots stBL t'_m$，使得 $t'_m$ 是终止的。习题 3.2.5 中的 $t_k$ 与 $t'_m$ 有什么关系？从 $t_0$ 到 $t_k$#footnote[原书如此；按题意似应为 $t'_m$。——译者注] 的归约序列与 $t_1$ 的归约序列相比，长度如何？（推广到任意的 TL 项及其擦除。）□

*3.2.7　习题〔★★〕*　设 $S$ 是一个代换，把 $t_1$ 中出现的标签映为（不一定互不相同的）标签。考虑项 $S(t_1)$，它是把 $t_1$ 的标签按 $S$ 代换之后所得的项。$S(t_1)$ 是 TL 可定型的吗？如果是，那么对所有代换的封闭性是否对所有封闭的 TL 项都成立？如果不是，它对封闭 TL 项的哪个子集成立？□

=== 正确性

可以把 TL 项看作底层 BL 项的插桩版本。直观上，这是因为 TL 项求值时，真正的计算步骤与它的擦除（底层的 BL 项）相同，只是其间穿插了辅助的标签归约步骤（E-TagBeta）和（E-UntagBeta）。

正确性意味着 TL 项的求值与其底层 BL 项的求值给出“相同”的结果。它可以分解为两个正交的部分：

+ *条件正确性*：TL 项除非卡住，否则产生与其底层 BL 项相同的结果。条件正确性只是 TL 和 BL 的求值规则的性质，与它们的定型规则无关。
+ *可靠性*：TL 项不会卡住。

不妨先在 TL 这样技术上非常简单的设定中看看这一方法如何运作，所以我们下面就来介绍它。带有效应定型、区域作用域和多态的语言表达力更强，其同样的结果将在后面的 §3.4 和 §3.5 中证明。

*3.2.8　定义*　如下定义 TL 项上的关系 $. st1 .$ 和 $. st2 .$：

+ 若 $t_1 --> t_2$ 是通过应用图 3-2 中的公理（E-TagBeta）或（E-UntagBeta）推出的，则 $t_1 st2 t_2$。
+ 若 $t_1 --> t_2$ 是由图 3-1 和图 3-2 的全部求值规则推出的，但没有应用公理（E-TagBeta）或（E-UntagBeta），则 $t_1 st1 t_2$。□

每个 $st1$ 归约步骤都对应于底层 BL 项中的一个归约步骤，而 $st2$ 归约则完全不改变底层的 BL 项。下面的引理刻画了这一点。

*3.2.9　引理〔模拟〕*　令 $t$、$t_1$、$t_2$ 取值于 TL 项。

+ 若 $v$ 是值表达式，则 $er(v)$ 也是。
+ $st2$ 是强正规化的。
+ 若 $t_1 st1 t_2$，则 $er(t_1) stBL er(t_2)$。
+ 若 $t_1 st2 t_2$，则 $er(t_1) = er(t_2)$。□

*3.2.10　习题〔★★，↛〕*　证明引理 3.2.9。□

利用引理 3.2.9，我们可以证明下面的定理。它说明，在卡住或到达值表达式之前，TL 项的求值所执行的计算步骤基本上与底层 BL 项的相同。

*3.2.11　定理〔条件正确性〕*　对于 TL 项 $t$、$t'$，我们有：

+ 若 $t stt^* t'$，则 $er(t) stBL^* er(t')$。
+ 若 $t arrow.t$，则 $er(t) arrow.t$。
+ 若 $er(t)$ 卡住，则 $t$ 也卡住。□

*3.2.12　习题〔★〕*　证明定理 3.2.11。□

下一条引理说，项的类型在求值下保持不变。

*3.2.13　引理〔主体归约（保持性）〕*　设 $t$、$t'$ 是 TL 项。若 $Gamma tack t : T$ 且 $t stt t'$，则 $Gamma tack t' : T$。□

*3.2.14　习题〔★★，↛〕*　用标准的方式证明引理 3.2.13：对 $t stt t'$ 作归纳，并表述所需的代换引理。□

*3.2.15　引理〔进展性〕*　若 $tack t : T$，则要么对某个值（封闭的值表达式）$v$ 有 $t = v$，要么存在 $t'$ 使得 $t stt t'$。□

*证明*（概要）　该引理可由下述命题推出：对一切可推导的 $Gamma tack t : T$，若 $Gamma = emptyset$，则

+ 存在 $t'$ 使得 $t stt t'$，或者
+ （a）若 $T$ 形如 $T' -> T''$，则对某些 $x$、$t''$ 有 $t = lambda x . t''$；并且（b）若 $T = "bool"$，则 $t in {tt, ff}$。

这一命题可以对 $Gamma tack t : T$ 作规则归纳来证明。□

进展性引理说的是，良类型的封闭项不是卡住的。再由主体归约引理，良类型封闭项的所有归约结果也都是良类型的，所以它永远不会卡住。

*3.2.16　定理〔可靠性〕*　若 $tack t : T$，则 $t$ 的求值不会卡住。□

把条件正确性定理与可靠性定理结合起来，作为推论，就得到 TL 相对于 BL 的正确性：

*3.2.17　推论〔正确性〕*　设 $t$ 是封闭的 TL 项，$v$ 是 TL 值。

+ $t arrow.t$ 当且仅当 $er(t) arrow.t$。
+ $er(t) stBL^* er(v)$ 当且仅当存在 TL 值 $v'$，使得 $er(v') = er(v)$ 且 $t stt^* v'$。□

*3.2.18　习题〔★★〕*　证明推论 3.2.17。□

=== 值流信息的推断

给定 BL 项 $t$，我们希望找到一个 con/decon 补全，以获得关于 $t$ 的值流信息。不过要注意，$t$ 可能有许多不同的 con/decon 补全；虽然每一个都提供可靠的值流信息，但有些提供的信息比另一些更好。例如，让项中每个标签操作都用同一个标签 $rho_h$，就得到平凡补全，它不包含任何有用的值流信息，只是说任何地方创建的任何值都可能在任何地方使用。正确，但平凡。直观上，我们感兴趣的是互不相同的标签个数最多的 con/decon 补全，因为它给出最精细的值流信息。

*3.2.19　习题*　再次考虑 $t_0 =$

```
let fst = λu.λv.u in
  (let x = λp.p tt ff in λy.λq.q (x fst) y)
  tt
```

及其 con/decon 补全 $t_1 =$

$ & "let" "fst" = lambda_(l_K) u . lambda_(l_b) v . u "in" \
  & quad ("let" x = lambda_(l_x) p . ((p^(l_K) thin tt_(l_t))^(l_b) thin ff_(l_f)) "in" \
  & quad quad lambda_(l_f) y . lambda_(l_c) q . ((q^(l_q) thin (x^(l_x) thin "fst"))^(l_d) thin y)) \
  & quad tt_(l_t). $

是否存在 $t_0$ 的另一个带有更多互不相同标签的 con/decon 补全，还是说 $t_1$ 在这个意义上已是最大的？□

事实上可以证明，每个 BL 项都有这样一个 con/decon 补全：对它施加某个标签代换，就能得到该项的任何其他 con/decon 补全。我们称之为给定 BL 项的*主补全*。特别地，主补全具有尽可能多的互不相同的标签。此外，它们在标签改名的意义下是唯一的。

如何推断主补全，我们不深入技术细节，只介绍基本思想。

如果 BL 项 $t$ 的一个 con/decon 补全中每个标签变量恰好出现一次，就称它为 $t$ 的 *con/decon 补全模板*。显然，每个满足 TL 定型规则的 con/decon 补全都是这个模板的一个代换实例（把标签映为标签）。此外可以证明，一个代换产生良类型的 con/decon 补全，当且仅当它满足模板标签之间的一组等式约束。这组约束可以从 con/decon 补全在线性时间内算出，约束的最一般解同样可以在线性时间内算出。最一般解施加于 con/decon 补全模板，就得到一个主补全。上述做法正是简单类型推断的标准方法，即抽取等式约束并求解；例如，简单类型推断见 Wand（1987b）和 Henglein（1989），它在值流分析中的应用见 Mossin（1997，第 2 节）。

等式约束集合处理起来有一些很好的性质，特别是最一般解／主解存在，而且有计算它们的高效增量算法（合一）。因此，有些类型系统的设计不单以语义或逻辑分析为依据，力求刻画相关的语义信息，还在相当程度上受另一个愿望驱使：用高效的合一技术实现自动推断。

=== 作为区域的标签

我们可以设想区域变量绑定到内存区域，并把加标和去标操作（重新）解释如下。值 $tagged(v, p)$ 表示（任意）一个指向区域 $p$ 中存放 $v$ 之处的指针。加标操作 $t at p$ 把 $t$ 的值存入区域 $p$，结果是指向该值存放之处的指针。去标操作 $t untag p$ 把 $t$ 求值为一个指针，检查它是否指向区域 $p$ 之中，如果是，就取出该指针所指的值。TL 类型系统保证所有检查都会成功，因此这些检查在运行时可以省去。

现在考虑程序中某个子项 $t$ 的（可推导的）判断 $Gamma tack t : T$。假设 $t$ 中的加标和／或去标操作用到了 $rho$。如果 $rho$ 不在 $Gamma$ 中出现，那么直观上，$t$ 求值时所处的环境中不包含 $rho$ 中的值，也就是说 $rho$ 是空的。此外，如果 $rho$ 也不在 $T$ 中出现，那么 $t$ 的上下文不需要存放在 $rho$ 中的任何值；$rho$ 中存放的所有值都可以删除。

于是我们引入一种项 $new rho . t$，其中的区域具有（词法）作用域。$new rho . t$ 在 $t$ 中绑定区域变量 $rho$，语义如下：分配一个新区域，把它绑定到 $rho$，对 $t$ 求值，最后释放绑定到 $rho$ 的区域。这样的内存管理遵守面向栈的纪律：最近分配的区域最先释放。

#rule-figure("3-4", [带作用域的加标语言（不可靠）STL], [STL], basis: [基于 TL])[
#section[新增的项]
#grammar(
  ($t$, [项：], (($dots$, []), ($new rho . t$, [区域作用域的项]))),
  ($p$, [标签表达式：], (($bul$, [已删除／不可访问的区域]),)),
)
#section[新增的求值规则][$t scripts(-->)^"ST" t'$]
$ (t --> t') / (new rho . t --> new rho . t') quad ("E-New") $
$ new rho . v --> [rho |-> bul] v quad ("E-NewBeta") $
#section[新增的定型规则][$Gamma tack t : T$]
$ (Gamma tack t : T quad rho in.not frv(Gamma, T)) / (Gamma tack new rho . t : T) quad ("T-NewUnsound") $
]

图 3-4 给出了 $new rho . t$ 及相应的求值规则和定型规则，它们把 TL 扩展为 STL。#footnote[原书图 3-4 中规则（E-New）的结论漏印了撇号，误作 $new rho . t --> new rho . t$。——译者注]在规则（T-NewUnsound）中，函数 $frv(Gamma, T)$ 表示在 $Gamma$ 和 $T$ 中自由出现的区域变量的集合。

规则（E-New）表明，对区域作用域的项 $new rho . t$ 求值，就是把 $t$ 归约为值 $v$。在这一归约过程中，区域 $rho$ 可能被访问。求值完成之后，由规则（E-NewBeta），$new rho . v$ 归约为 $[rho |-> bul] v$，即 $v$ 中 $rho$ 的所有出现都代换为 $bul$。特别地，$v$ 中所有形如 $tagged(v', rho)$ 的出现都被替换为 $tagged(v', bul)$。由于图 3-2 中的规则（E-UntagBeta）要求标签是真正的区域变量，对这样的值的任何访问都会卡住。特别要注意，项 $tagged(v', bul) untag bul$ 是卡住的。这样，用 $bul$ 代换 $rho$ 之后，存放在 $rho$ 中的所有值在随后的计算步骤中都不可访问，这就模拟了把 $rho$ 连同其中的值整个删除。

坏消息是 STL 不可靠：可能出现卡住状态。原因在于，即使判断 $Gamma tack t : T$ 可推导，而 $rho$ 既不在 $Gamma$ 中也不在 $T$ 中出现，$t$ 在求值期间仍可能访问区域 $rho$。

*3.2.20　例*　考虑如下 STL 项 $t_f$：

$ new rho_0 . "let" x = tt at rho_0 "in" lambda y . "if" x untag rho_0 "then" y "else" ff at rho_1 $

它的归约过程如下：

$ & new rho_0 . "let" x = tt at rho_0 "in" lambda y . "if" x untag rho_0 "then" y "else" ff at rho_1 \
  --> & new rho_0 . "let" x = tagged(tt, rho_0) "in" lambda y . "if" x untag rho_0 "then" y "else" ff at rho_1 \
  --> & new rho_0 . lambda y . "if" tagged(tt, rho_0) untag rho_0 "then" y "else" ff at rho_1 \
  --> & lambda y . "if" tagged(tt, bul) untag bul "then" y "else" ff at rho_1 $

注意，在执行最后一步归约之前，$rho_0$ 在 $lambda y . "if" tagged(tt, rho_0) untag rho_0 "then" y "else" ff at rho_1$ 中自由出现。然而它的类型 $"bool" at rho_1 -> "bool" at rho_1$ 并未提及 $rho_0$。注意

$ lambda y . "if" tagged(tt, bul) untag bul "then" y "else" ff at rho_1 $

是一个值；它不是卡住的。不过，不难看出它会怎样导致卡住状态。程序 $t_f thin (tt at rho_1)$ 是一个类型为 $"bool" at rho_1$ 的良类型 STL 程序，但其求值会卡住：#footnote[下面最后一行的 then 分支原书如此；按代换，$y$ 应换成实参的值，即 $tagged(tt, rho_1)$，而不是 $ff at rho_1$。这不影响此处的结论。——译者注]

$ & t_f thin (tt at rho_1) \
  scripts(-->)^* & (lambda y . "if" tagged(tt, bul) untag bul "then" y "else" ff at rho_1) thin (tt at rho_1) \
  --> & "if" tagged(tt, bul) untag bul "then" ff at rho_1 "else" ff at rho_1 $

要继续求值，就需要把 $tagged(tt, bul) untag bul$ 归约为一个布尔值；然而 $tagged(tt, bul) untag bul$ 是卡住的。□

在 §3.3 中，我们在类型中引入显式的效应，以刻画求值所需的对区域的访问。这正是 Tofte 和 Talpin（1997）在其关于基于区域的内存管理的开创性工作中所走的道路。

=== 关于值流分析的注记

虽然 Reynolds（1969）最早研究了计算结构化数据的流的问题，并称之为*数据集计算*，但我们沿用 Schwartz（1975）的说法，称为*值流*，以强调它普遍适用于基本数据、结构化数据和高阶数据。Schwartz（1975）在 SETL 的背景下为结构化值发展了值流分析，并最早提出利用基于值流分析的生命周期分析来进行基于区域的内存管理。*闭包分析*（Sestoft（1989）引入的术语）和*控制流分析*（Shivers（1988；1991）使用的术语）着眼于函数值（函数闭包）的流。注意，对于高阶语言，数据流与控制流是相互依赖的；有关讨论见 Mossin（1997，第 1.4 节）。Shivers 创造了 0CFA 一词，在其他文献中它也用于上面那种单变的值流分析（不过它与 Shivers 的 0CFA 有所不同；有关讨论见 Mossin［1997］）。单变值流分析的另一种形式是基于集合的分析（Heintze，1994）。

Palsberg 和 O’Keefe（1995）证明，*安全性分析*（一种基于约束的分析）刻画了 Amadio 和 Cardelli（1993）带递归子类型的类型系统中的可定型性，从而为单变值流分析提供了类型论的刻画。面向对象语言的基于约束的值流分析由 Palsberg 和 Schwartzbach（1990，1994）开创。基于流逻辑和抽象解释的单变值流分析的表述，见 Nielson、Nielson 和 Hankin（1999）。

经典的数据流分析对应于（仅）针对基本数据的值流分析；早在 20 世纪 60 年代初，它就已用于编译器中。其历史见 Aho、Sethi 和 Ullman（1986）。

单变值流分析是有方向的：值从构造点（值表达式）流向使用点，而不会反过来。TL 补全所表达的 BL 的值流信息，对应于一种非常简单（且表达力不强）的值流分析：*等式流分析*，其中值流是对称处理的（Heintze，1995）。直观上，这意味着所有的流都是双向的：值不仅像在单变值流分析（0CFA）中那样从创建点“流”向使用点，还会反过来流动，这多少有些古怪。本节对等式值流分析的基于类型的表述，在很大程度上得益于 Mossin（1997，第 2 节），那里称之为*简单流分析*。

多态值流分析由 Mossin（1997）发展，它扩展了 Dussart、Henglein 和 Mossin（1995）以及 Henglein 和 Mossin（1994）早先关于在绑定时间分析中结合子类型、参数多态和多态递归的工作。多态值流分析是模块化的，渐近计算时间与单态值流分析相同。两者的算法瓶颈都在于传递闭包。高效的算法见 Fähndrich、Rehof 和 Das（2000），Rehof 和 Fähndrich（2001），以及 Gustavsson 和 Svenningsson（2001）。

多态等式值流分析是 Tofte–Talpin 式基于区域的内存管理的基础；见 §3.5。以有方向的值流分析为基础的区域内存管理看来也是可行的，但尚未有人探索。区域推断实际上就是某种形式的值流与依赖分析，这早已是业内共识；Helsen 和 Thiemann（2004）利用这一认识来实现多态特化。不过，从基于类型的值流分析系统地推导出基于区域的内存管理，似乎是新的做法。用 $bul$ 对区域释放所作的语法建模归功于 Helsen 和 Thiemann（2000）以及 Calcagno（2001）。

关于基于区域的内存管理的更多参考文献，见 §3.4 及其后各节。

== 3.3　效应 <atapl-3-3>

我们在上一小节看到，一条定型规则是否可靠，可能不仅取决于求值的结果，还取决于求值本身的某些方面；换言之，不只取决于计算出*哪个*值，还取决于值是*如何*计算出来的。为了刻画求值的性质，我们引入*效应*。

=== 效应类型判断

基本的效应类型判断是

$ Gamma tack t : ef(phi, T) $

其中 $phi$ 是*效应表达式*（以下简称*效应*），$ef(phi, T)$ 是*效应类型*或*类型与效应*。这个判断应当非形式地读作：“在假设 $Gamma$ 之下，$t$ 的求值可能具有可观察的效应 $phi$，并且如果最终产生一个值，该值的类型为 $T$。”就程序分析而言，*可观察的*也可以理解为*我们感兴趣的*。如果一次求值没有可观察的效应，我们就说它具有*空效应*，记作 $emptyset$，并把 $ef(emptyset, T)$ 简写为 $T$。

在按名调用的语言中，$Gamma$ 是形如 $x : ef(phi, T)$ 的效应类型假设的序列，因为 $x$ 可能被绑定到未求值的 thunk；而在按值调用的语言中，我们有形如 $x : T$ 的类型假设，因为变量绑定到值，而值的求值保证总是具有空效应。类似地，在按名调用的语言中，我们有形如 $ef(phi_1, T_1) -> ef(phi_2, T_2)$ 的一般函数类型；而在按值调用的语言中，我们可以只考虑形如 $T_1 -> ef(phi, T_2)$ 的函数类型。#footnote[这里选择 $ef(phi, T)$ 这种语法有几方面的原因：

- 它表明产生一个类型为 $T$ 的值是求值的最后一个“效应”，即它发生在 $phi$ 之后。
- 在按值调用的语言中，函数类型最终写作 $T_1 -> ef(phi, T_2)$，这与文献中把延迟效应 $phi$ 写在函数类型箭头上方的记法是一致的。
- 它与文献中类型与效应系统的单子解释所用的语法 $M^phi T$ 是一致的。]

#rule-figure("3-5", [带作用域的效应定型语言 ETL（可靠）], [ETL], breakable: true)[
#section[项]
#grammar(
  ($t$, [项：], (($v$, [值表达式]), ($x$, [变量]), ($t thin t$, [应用]), ($"if" t "then" t "else" t$, [条件]), ($t at p$, [加标]), ($t untag p$, [去标]), ($new rho . t$, [标签作用域的项]), ($fix x . t$, [递归]))),
  ($v$, [值表达式：], (($lambda x . t$, [抽象]), ($b v$, [真值]), ($tagged(v, p)$, [加标的值]))),
  ($b v$, [真值：], (($tt$, [真]), ($ff$, [假]))),
  ($p$, [标签／区域表达式：], (($rho$, [标签／区域变量]), ($bul$, [已删除／不可访问的标签／区域]))),
)
#section[效应表达式]
#grammar(
  ($phi$, ${rho, dots, rho}$, [效应表达式：]),
)
#section[类型]
#grammar(
  ($T$, [类型：], (($"bool"$, [布尔类型]), ($T -> ef(phi, T)$, [函数类型]), ($T at p$, [加标值类型]))),
)
#section[效应定型规则][$Gamma tack t : ef(phi, T)$]
$ (x in.not Gamma') / (Gamma, x : T, Gamma' tack x : ef(phi, T)) quad ("TE-Var") $
$ Gamma tack b v : ef(phi, "bool") quad ("TE-Bool") $
$ (Gamma tack t_1 : ef(phi, "bool") quad Gamma tack t_2 : ef(phi, T) quad Gamma tack t_3 : ef(phi, T)) / (Gamma tack "if" t_1 "then" t_2 "else" t_3 : ef(phi, T)) quad ("TE-If") $
$ (Gamma, x : T_1 tack t : ef(phi_2, T_2)) / (Gamma tack lambda x . t : ef(phi_1, T_1 -> ef(phi_2, T_2))) quad ("TE-Abs") $
$ (Gamma tack t_0 : ef(phi, T_1 -> ef(phi, T_2)) quad Gamma tack t_1 : ef(phi, T_1)) / (Gamma tack t_0 thin t_1 : ef(phi, T_2)) quad ("TE-App") $
$ (Gamma tack t : ef(phi, T) quad p in phi) / (Gamma tack t at p : ef(phi, T at p)) quad ("TE-At") $
$ (Gamma tack t : ef(phi, T at p) quad p in phi) / (Gamma tack t untag p : ef(phi, T)) quad ("TE-From") $
$ (Gamma tack v : ef(phi, T)) / (Gamma tack tagged(v, p) : ef(phi, T at p)) quad ("TE-Cell") $
$ (Gamma tack t : ef(phi, T) quad rho in.not frv(Gamma, T)) / (Gamma tack new rho . t : ef(phi - {rho}, T)) quad ("TE-New") $
$ (Gamma, x : T tack t : ef(phi, T)) / (Gamma tack fix x . t : ef(phi, T)) quad ("TE-Fix") $
]

=== 效应定型语言 ETL

现在我们为语言 ETL 给出一个效应定型系统。ETL 与 STL 有相同的源项和求值规则。与 STL 唯一的区别在于它的效应类型系统。ETL 的语法和效应定型规则见图 3-5。

效应是区域变量的有限集合。注意它不能包含 $bul$。判断 $Gamma tack t : ef(phi, T)$ 意在表达：假定 $t$ 的自由变量按照 $Gamma$ 绑定到相应类型的值，那么 $t$ 在求值期间访问的区域都包含在 $phi$ 中，并且求值如果终止，其结果具有类型 $T$。

图 3-5 中的定型规则基本上对应于 Tofte–Talpin 系统的单态子集，我们将在 §3.5 中遇到这个系统。#footnote[唯一实质性的区别在于规则（TE-App）。它比相应的规则（RT-App）更严格：对于规则（RT-App）中的 $phi_2 subset.eq phi$，它要求按等式来求解。注意，一般而言，§3.5 中 TT 的定型规则（只）是针对 con/decon 补全的。把规则（TE-From）和（TE-Cell）合并到其他规则中，就可以从 ETL 导出 TT 的规则。]设计这些规则时，我们希望尽可能多地用等式约束求解来处理效应表达式。

我们只关心某个特定区域在项求值期间是否可能被访问，所以我们的效应系统不记录效应发生的顺序，只记录 $t$ 求值期间可能被访问的区域变量的集合。在这个意义上，我们的效应类型系统是*控制流不敏感*的。后面会简要讨论在效应中刻画求值顺序的效应类型系统。

=== 可靠性

有了效应，求值期间访问的区域变量就足够“可见”，从而保证 $new rho . t$ 的定型规则是可靠的。

*3.3.1　例*　再次考虑例 3.2.20 中的项

$ t_f = new rho_0 . "let" x = tt at rho_0 "in" lambda y . "if" x untag rho_0 "then" y "else" ff at rho_1 $

它在 STL 中可定型（尽管应用于实参时会卡住），在 ETL 中却不可定型。要看清这一点，考虑 $t_f$ 内部的 let 表达式 $t_l$：

$ "let" x = tt at rho_0 "in" lambda y . "if" x untag rho_0 "then" y "else" ff at rho_1 $

它的 ETL 效应类型 $T_l$ 是 $ef({rho_0}, ("bool" at rho_1 -> ef({rho_0}, "bool" at rho_1)))$。注意，$rho_0$ 出现在效应中，却既不出现在函数类型的定义域中，也不出现在值域类型中。这说明，应用 $t_l$ 时可能访问区域 $rho_0$。由于 $rho_0 in frv("bool" at rho_1 -> ef({rho_0}, "bool" at rho_1))$，规则（TE-New）不适用，因此无法为 $t_f$ 推出类型；假如能推出，那确实会是不可靠的。□

*3.3.2　习题〔★★，↛〕*　给出 $tack t_l : T_l$ 的推导。论证 $t_l$ 的任何可由 ETL 推出的类型 $T$ 都必定包含 $rho_0$ 的一次出现。□

一般地，我们可以证明下面的可靠性定理。

*3.3.3　定理〔ETL 的可靠性〕*　若 $tack t : ef(phi, T)$，则 $t$ 的求值不会卡住。□

我们这里不证明这个结果。相关技术将在 §3.5 中针对一个更一般的类型系统给出。

*3.3.4　习题〔★★★★，↛〕*　证明 ETL 的正确性。为此，把 TL 的条件正确性定理和可靠性定理扩展到 ETL。□

=== 关于效应类型系统的注记

类型与效应系统由 Lucassen、Gifford 和 Jouvelot 提出（Gifford 和 Lucassen，1986；Lucassen，1987；Lucassen 和 Gifford，1988；Jouvelot 和 Gifford，1989），用来把命令式操作（特别是可更新的引用和控制效应）整合进函数式语言。利用合一技术推断类型与效应，是区域推断的基础，这一方法由 Jouvelot 和 Gifford（1991）以及 Talpin 和 Jouvelot（1992；1994）发展起来。Tofte 和 Talpin（1997）进一步把它发展为区域推断，用于基于区域的内存管理。

Nielson 和 Nielson（1994，1996）开创了带*行为*或*因果效应*的类型与效应系统，其中效应类型为求值的顺序建模。在这类系统中，效应表达式的语言带有顺序复合与选择的运算符，还允许递归定义的效应表达式。顺序复合运算符刻画效应执行的先后顺序；选择运算符表示在两个效应之间择一。这在相当程度上改变了效应的本性：效应基本上变成了进程代数，有其自身非平凡的理论。要刻画并发进程的同步性质，关键就在于为执行顺序建模，这时的原子效应包括发送和接收消息。关于可靠性、推断和应用的参考文献，见 Amtoft、Nielson 和 Nielson（1999）以及 Nielson、Nielson 和 Hankin（1999）。

类型与效应系统的应用包括：通过效应类型检查来验证密码协议（Gordon 和 Jeffrey，2001b，a，2002），面向异步编程的行为类型系统（Igarashi 和 Kobayashi，2001；Rajamani 和 Rehof，2001；Chaki、Rajamani 和 Rehof，2002；Rajamani 和 Rehof，2002），以及并发线程的干扰分析（参考文献见 Flanagan 和 Qadeer［2003］）。

用 Moggi（1989）的计算 λ 演算的话来说，类型与值相关联，效应类型与计算相关联；也就是说，直观上，效应类型 $ef(phi, T)$ 对应于一个（以效应为索引的）单子类型 $M^phi T$。Semmelroth 和 Sabry（1999）、Wadler（2003）以及 Fluet（2004）研究了这一联系。

== 3.4　基于区域的内存管理 <atapl-3-4>

基于区域的内存管理，是对程序中动态分配（或者说堆分配）的内存的一种特定管理方式。传统上，堆要么由程序员用 C 的 `malloc` 和 `free` 之类的构造显式地管理，要么由垃圾回收器自动管理，程序员只负责决定何时分配内存。基于区域的内存管理使用显式的指令来分配和释放内存，但显式释放的安全性由类型系统来保证，而且在某些情况下，一种称为“区域推断”（§3.6）的编译时分析可以自动插入分配和释放指令。

基本上，*区域*就是包含若干堆分配值的子堆，而堆是区域的集合。区域起初是空的，在其中分配值就会增长。堆中各个区域可以相互独立地增长；也就是说，在当前可用的任何一个区域中都可以分配值。区域只有在整个释放时才会缩小；单个的值不会单独释放。

总而言之，我们使用三种区域原语：（1）分配一个新区域，（2）在区域中分配一个值，（3）释放整个区域（从而释放在该区域中分配的所有值）。与 §3.2 中的 TL 不同，这里我们干脆省去了解引用。

=== 带区域注解的语言

我们的带区域注解语言 RAL 是带不动点算子和（布尔）常量的 λ 演算，并扩充了显式的区域注解。其语法和求值语义定义在图 3-6 中。与通常一样，$lambda x . t$ 和 $fix x . u$ 分别在 $t$ 和 $u$ 中绑定变量 $x$。类似地，$lambda rho . u$ 和 $new rho . t$ 分别在 $u$ 和 $t$ 中绑定区域变量 $rho$。

#rule-figure("3-6", [带区域注解的语言 RAL], [RAL], breakable: true)[
#section[项]
#grammar(
  ($t$, [项：], (($u$, [值或准值]), ($x$, [变量]), ($"if" t "then" t "else" t$, [条件]), ($fix x . u$, [递归]), ($t thin t$, [应用]), ($t thin ra(p)$, [区域应用]), ($new rho . t$, [区域创建]))),
  ($u$, [准值：], (($v$, [值]), ($(lambda x . t) at p$, [抽象]), ($(lambda rho . u) at p$, [区域抽象]))),
  ($v$, [值表达式：], (($b v$, [真值]), ($tagged(lambda x . t, p)$, [闭包]), ($tagged(lambda rho . u, p)$, [区域闭包]))),
  ($b v$, [真值：], (($tt$, [真]), ($ff$, [假]))),
  ($p$, [位置：], (($rho$, [区域变量]), ($bul$, [已释放]))),
)
#section[求值][$t sRAL t'$]
$ (t_1 --> t'_1) / ("if" t_1 "then" t_2 "else" t_3 --> "if" t'_1 "then" t_2 "else" t_3) quad ("RE-If") $
$ "if" tt "then" t_2 "else" t_3 --> t_2 quad ("RE-IfTrue") $
$ "if" ff "then" t_2 "else" t_3 --> t_3 quad ("RE-IfFalse") $
$ (t_1 --> t'_1) / (t_1 thin t_2 --> t'_1 thin t_2) quad ("RE-App1") $
$ (t_2 --> t'_2) / (v_1 thin t_2 --> v_1 thin t'_2) quad ("RE-App2") $
$ lambda x . t at rho --> tagged(lambda x . t, rho) quad ("RE-Clos") $
$ tagged(lambda x . t, rho) thin v --> [x |-> v] t quad ("RE-Beta") $
$ (u --> u') / (fix x . u --> fix x . u') quad ("RE-Fix") $
$ fix x . v --> [x |-> fix x . v] v quad ("RE-FixBeta") $
$ (t --> t') / (t thin ra(p) --> t' thin ra(p)) quad ("RE-RApp") $
$ lambda rho_1 . u at rho_2 --> tagged(lambda rho_1 . u, rho_2) quad ("RE-RClos") $
$ tagged(lambda rho_1 . u, rho_2) thin ra(p) --> [rho_1 |-> p] u quad ("RE-RBeta") $
$ (t_1 --> t'_1) / (new rho . t_1 --> new rho . t'_1) quad ("RE-New") $
$ new rho . v --> [rho |-> bul] v quad ("RE-Dealloc") $
]

仿照 §3.2，我们为 RAL 定义一些基本的语义概念。如果 $t --> t'$ 可以由图 3-6 中的 RAL 求值规则推出，我们就写 $t sRAL t'$。如果不存在项 $t'$ 使得 $t sRAL t'$，就称 RAL 项 $t$ 是*终止*的。注意，每个值表达式都是终止的。所有其他终止的项都是卡住的。

如果 $t sRAL^* t'$ 且 $t'$ 是终止的，我们就写 $t arrow.b t'$#footnote[原书此处印作 $t -->^* t'$，与后半句的 $t arrow.b t'$ 对不上，这里按 §3.2 的定义改正。——译者注]；如果存在 $t'$ 使得 $t arrow.b t'$，就写 $t arrow.b$。如果 $t$ 没有终止状态，因而不会终结，我们就写 $t arrow.t$。项上的关系 $bang$ 定义为：若 $t sRAL^* t'$ 且 $t'$ 是终止的，则 $t bang t'$。

*3.4.1　定义*　令从项到 ${tt, ff, bot, "wrong"}$ 的函数“$evalR(dot)$”为：

+ $evalR(t_0) = b v$ 当且仅当 $t_0 bang b v$。
+ $evalR(t_0) = bot$ 当且仅当存在无穷序列 $t_1, t_2, dots, t_i, dots$，使得对 $0 <= i$ 有 $t_i sRAL t_(i+1)$。
+ $evalR(t_0) = "wrong"$ 当且仅当 $t_0 bang t$，其中 $t$ 不是值。□

回忆一下，构造 $new rho . t$ 引入一个新的区域变量 $rho$，它可以用来注解 $t$ 中产生值的项。在我们的系统中，新区域的分配是隐式的：执行焦点移入 new 绑定子内部时，分配就自动发生。隐式的 α 转换保证 new 在分配之前不会捕获任何外来的区域变量。释放则在求值语义中显式写出。规则（RE-Dealloc）把区域变量替换为特殊标记 $bul$，以此记录已释放区域中的值不再可用。指向已释放值的“悬空指针”可以随意操作，只要不试图读取它们所指的值。一旦试图读取，执行就会卡住，因为没有归约规则适用于形如“$tagged(lambda x . t, bul) thin v$”的表达式。这类应用通常由规则（RE-Beta）归约，但该规则只在位置是 $rho$ 时适用，而与效应定型语言 ETL 中一样，$rho$ 明确不包括 $bul$。

注意，（RE-Dealloc）中的代换 $[rho |-> bul]$ 既可能影响分配表达式 $(dots) at rho$，也可能影响已分配的值 $tagged(dots, rho)$。在前一种情形中，我们最终会得到“$(dots) at bul$”这样的表达式，它要求在一个已不复存在的区域中分配东西。这当然办不到，但出现这样的子项本身并不是错误。只有当这个表达式最终被执行时才会出错，这时执行会卡住，因为（RE-Clos）和（RE-RClos）要求“at”之后是 $rho$ 而不是 $p$。类似地，$bul$ 也可以作为实际参数出现在区域应用中，而这个应用甚至可以无错地归约。

与前面描述的加标语言相比，带区域注解的语言新在有了*区域抽象*。区域抽象写作“$lambda rho . u$”，其中 $u$ 是“准值”（见图 3-6），取值于普通的值和尚待分配的抽象；它的本意是作为普通抽象在区域层面上的自然对应物。可以把这样的抽象应用于实际的位置参数 $p$，这时求值的过程是：在 $u$ 中用位置 $p$ 代换形式参数 $rho$，然后对代换的结果求值。有了区域抽象，就可以把函数求值所需的区域作为参数；这通常是指存放函数输入的区域，以及应当存放输出的区域。我们说这样的函数在区域参数上是*区域多态*的。

例如，考虑下面这个计算斐波那契数的程序。#footnote[在例子中，我们会使用分配在区域中的整数之类的特性，尽管形式化的部分并不包括它们。]

```
fix fib. λn.
  if n<2 then 1
  else fib(n-2)+fib(n-1)
```

这个程序可以这样加上区域注解（这只是其中一种可能；现在先只看第一行）：#footnote[原书这个程序以及下文改用 letrec 的版本中，条件部分的括号位置有误，作 $new rho . (n < (2 at rho) "then" 1 at rho_o)$，这里均已改正。——译者注]

$ & fix "fib" . (lambda rho_i . (lambda rho_o . (lambda n . \
  & quad "if" new rho . (n < (2 at rho)) "then" 1 at rho_o \
  & quad "else" new rho_1 . \
  & quad quad quad new rho_2 . "fib" ra(rho_2) ra(rho_1) thin (new rho . n -_(at rho_2) (2 at rho)) \
  & quad quad +_(at rho_o) new rho_3 . "fib" ra(rho_3) ra(rho_1) thin (new rho . n -_(at rho_3) (1 at rho)) \
  & ) at rho_i) at rho_i) at rho_f $

关键在于，`fib` 函数在运行时需要两个区域参数：输入 $n$ 存放在 $rho_i$ 中，结果则应由函数存入 $rho_o$。因此，`fib` 的任何调用者都必须为这两个参数选择适当的实际区域，函数体中对 `fib` 的两次调用就是这样做的。

注意，分配和释放区域只能通过 new 构造，所以函数不可能释放与某个参数相关联的区域，同样也不能自己分配这样的区域。其后果是，作为参数传给函数的区域，其生命周期涵盖整个函数调用的生命周期。因此，为了避免庞大而长寿的区域，重要的是允许递归函数的函数体在递归调用中使用与形式参数不同的实际参数。这在文献中称为*区域多态递归*，因为它允许我们在不同的调用中为多态绑定的区域参数选择不同的实例。

在上面的斐波那契例子中，对 `fib` 的两次递归调用可以提供各自的实际参数（这里分别是 $rho_2, rho_1$ 和 $rho_3, rho_1$），这一点至关重要。于是，每次调用的实参都存放在单独的区域中，这些区域只在该次函数调用期间存活。两个结果的生命周期则要稍长一些，因为还需要把它们相加，得出原调用的结果；但它们可以存放在同一个区域中。（这个例子取自 Tofte 和 Talpin［1997］。）

*3.4.2　习题〔★★〕*　如果不允许区域多态递归（即要求递归调用直接以形式区域参数作为实际区域参数），斐波那契程序的区域行为会发生什么变化？□

Tofte 和 Talpin 最初提出的演算（姑且称之为 TT 演算）与我们的 RAL 在许多方面有所不同。最显眼的区别是，区域创建构造“$new rho . t$”写作“$"letregion" rho "in" t$”。一个更微妙的区别是，TT 限制了区域抽象和递归函数定义可以出现的位置。区域抽象只允许出现在递归函数的定义中，而递归函数定义又必须出现在 let 绑定中。这些限制隐含在 TT 的语法之中，它把递归和区域抽象合成了一个构造：

$ t ::= "letrec" f[rho_1, dots, rho_k](x) at rho = t_1 "in" t_2 $

它对应于 RAL 表达式

$ "let" f = fix f . (lambda rho_1, dots, rho_k, rho' . (lambda x . t_1) at rho') at rho "in" t_2 $

把 letrec 当作缩写，我们可以把斐波那契的例子改写为如下程序：

$ & "letrec" "fib"[rho_i, rho_o] thin (n) at rho_f = \
  & quad "if" new rho . (n < (2 at rho)) "then" 1 at rho_o \
  & quad "else" \
  & quad quad new rho_1 . \
  & quad quad quad new rho_2 . "fib"[rho_2, rho_1] thin (new rho . n -_(at rho_2) (2 at rho)) \
  & quad quad +_(at rho_o) new rho_3 . "fib"[rho_3, rho_1] thin (new rho . n -_(at rho_3) (1 at rho)) $

*3.4.3　习题〔★★〕*　对 TT 的 letrec 的这种展开同时对多个区域作抽象，而这其实并不是 RAL 演算的一部分。说明如何用我们的一元区域抽象来模拟 $n$ 元区域抽象。□

*3.4.4　习题〔★〕*　在上面对 TT 的 letrec 构造的 RAL 展开中，参数 $rho'$ 起什么作用？你能猜出它为什么不是原始 TT 语法的一部分吗？□

*3.4.5　习题〔★〕*　letrec 构造中的 $rho$ 起什么作用？它在操作上真的是必需的吗？□

Tofte 和 Talpin（1997）给出的动态语义强调，区域是按照栈式纪律分配和释放的。一个运行时格局包含一个把区域变量映为具体区域（记作 $r$）的区域环境，以及一个把（具体）区域映为其中所存值的存储。于是 $new rho . t$ 的求值过程如下：（1）首先选择一个新的（具体）区域 $r$，用绑定 $rho |-> r$ 扩展区域环境，并用绑定 $r |-> emptyset$ 扩展存储，其中 $emptyset$ 是不含任何值的空区域；（2）然后在这个扩展后的运行时格局中继续对 $t$ 求值；（3）从格局中删去 $rho$ 和 $r$ 的绑定，从而完成整个项的求值。

与我们这里使用的无存储语义相比，那种原始的表述更贴近从操作角度对区域操作的理解。无存储语义则更便于推理，这一技巧归功于 Helsen 和 Thiemann（2000）以及 Calcagno（2001）。两种风格的语义确实等价，其证明见 Calcagno 等（2002）。

=== 重用已释放的内存

直观上，在执行一个区域安全的程序时，重用已释放的内存（由特殊位置 $bul$ 指示）应当是安全的。更形式地说，假设 $t_bul$ 是一个含有已释放值的项，把其中一些已释放值替换为新值，就得到 $t$。那么，如果 $t_bul$ 求值为某个值或无限循环（即它不出错），$t$ 也是如此。

*3.4.6　命题*　令 Val 为值的集合，Dead 为形如“$tagged(dots, bul)$”的值所构成的子集。令项之间的关系 $prec.eq$ 为 $"Dead" times "Val"$ 的相容闭包。也就是说，若 $t$ 是把 $t_bul$ 中的某些（零个或多个）已释放值替换为任意的新值而得到的，则 $t_bul prec.eq t$。

若 $t_bul prec.eq t$ 且 $evalR(t_bul) = Y != "wrong"$，则 $evalR(t) = Y$ 也成立。□

*证明*　留作习题（★★，↛）。□

=== 为程序加上区域注解保持其含义

为程序加上区域注解，就是在程序中添加区域注解，把内存管理显式地写出来（如何自动做到这一点，见 §3.6）。这个过程输入一个 BL 程序，产生一个 RAL 程序。我们当然希望，带区域注解的程序与原程序行为相同；换言之，我们将证明添加区域注解保持程序的含义。本节就来精确地说明这一点，做法是：从一个带区域注解的程序出发，去掉所有区域注解，得到一个 BL 程序（图 3-1），并证明两者行为相同。

与 TL 项的擦除类似，要把带区域注解的语言 RAL 中的项变为底层基础语言 BL 中的项，只需擦除所有的区域注解。

#rule-figure("3-7", [擦除函数的定义], [])[
$ er(b v) &= b v & er("if" t_0 "then" t_1 "else" t_2) &= "if" er(t_0) "then" er(t_1) "else" er(t_2) \
  er(x) &= x & er((lambda x . t) at p) &= lambda x . er(t) \
  er(tagged(lambda x . t, p)) &= lambda x . er(t) & er(t_1 thin t_2) &= er(t_1) thin er(t_2) \
  er(fix x . u) &= fix x . er(u) & er(new rho . t) &= er(t) \
  er((lambda rho . u) at p) &= er(u) & er(tagged(lambda rho . u, p)) &= er(u) \
  er(t thin ra(p)) &= er(t) $
]

*3.4.7　定义*　带区域注解的项 $t$ 的*擦除* $er(t)$，是按图 3-7 去掉区域注解后得到的 BL 项。□

关于保持含义，理想的陈述应当是：对任何带区域注解的程序 $t$，若 $evalR(t) = Y$，则 $"eval"(er(t)) = Y$，反之亦然。遗憾的是这并不成立，因为 $t$ 可能由于内存管理错误（例如试图在值被释放之后读取它）而出错，而这类错误在 $er(t)$ 中没有对应物。不过，我们能够证明下面这条定理：

*3.4.8　定理〔条件正确性〕*　设 $t$ 是带区域注解的程序（即形式上的任意项），并假设 $evalR(t) != "wrong"$，则 $evalR(t) = "eval"(er(t))$。□

换言之，带区域注解的程序只要不出错，就与原来不带注解的程序行为相同。我们为带区域注解的程序给出的语义，无法区分内存管理错误造成的出错与普通类型错误造成的出错；不过，要在语义中加入这种区分，进而证明若 $"eval"(er(t)) != "eval"(t)$，则 $"eval"(t)$ 的出错是内存错误而非类型错误，也是直截了当的（尽管很繁琐）。由于我们主要关心良类型的程序，这一点就不再深究了。

定理的证明要经过一系列引理：

*3.4.9　引理*　假设 $t$ 是值 $v$ 或准值 $u$，则 $er(t)$ 是 BL 的值。□

*证明*　对 $t$ 作结构归纳。在区域抽象和闭包（它们在擦除时消失）的情形中要用到归纳假设。（这就是为什么区域抽象的体被限制为准值，而不是任意的项。）□

*3.4.10　引理〔模拟〕*　假设 $t sRAL t'$，则要么（a）$er(t) --> er(t')$，要么（b）$er(t) = er(t')$。□

*证明*　对 $t sRAL t'$ 的推导作归纳。

对于规则（RE-If）、（RE-App1）和（RE-App2），应用归纳假设。如果应用的结果是情形（a），就使用 BL 中相应的上下文规则。在（RE-App2）的情形中，引理 3.4.9 保证函数表达式的擦除仍然是值，从而相应的 BL 规则可用。

对于规则（RE-Fix），首先注意，由于 fix 的体是准值，能够建立归约 $u sRAL u'$ 的规则只有（RE-Clos）和（RE-RClos）。于是，逐一考察这些规则可知 $er(u) = er(u')$，因而也有 $er(fix x . u) = er(fix x . u')$。

对于（RE-IfTrue）、（RE-IfFalse）、（RE-Beta）和（RE-FixBeta），通过相应的 BL 归约，适用 $er(t) --> er(t')$ 的情形。

对于（RE-RApp）和（RE-New），直接使用归纳假设。

对于（RE-Clos）和（RE-RClos），$er(t) = er(t')$ 平凡地成立。（RE-RBeta）和（RE-Dealloc）的情形类似，因为擦除掩盖了区域代换的效果。□

*3.4.11　引理〔模拟的进展〕*　假设 $t sRAL t'$，但并非 $er(t) --> er(t')$，那么在一种把未求值的抽象视为比闭包“更大”（例如两倍大）的大小度量下，$t'$ 严格小于 $t$。□

*证明*　由引理 3.4.10 的证明可知，$t sRAL t'$ 的推导必定由一叠上下文规则构成，顶端是公理（RE-Clos）、（RE-RClos）、（RE-RBeta）或（RE-Dealloc）之一。由于上下文规则本身不会向项中添加内容，只需对这四条公理检查该引理即可。对于（RE-Clos）和（RE-RClos），大小度量正是特意定义得使引理成立的。对于（RE-RBeta）或（RE-Dealloc），区域代换不改变其参数的大小，而这些归约去掉了 λ 或 new 绑定子。□

*3.4.12　引理*　假设 $evalR(t) = b v$，则 $"eval"(er(t)) = b v$ 也成立。□

*证明*　我们有 $t bang b v$。依次对每一步归约应用引理 3.4.10，得到 $er(t) stBL^* er(b v) = b v$。由于 $b v$ 没有后继，$"eval"(er(t)) = b v$。□

*3.4.13　引理*　假设 $evalR(t_0) = bot$，则 $"eval"(er(t_0)) = bot$ 也成立。□

*证明*　由假设，我们有一个无穷的归约序列 $t_0 sRAL t_1 sRAL dots.c sRAL t_i dots$。由引理 3.4.10，对每个 $i >= 0$，要么 $er(t_i) = er(t_(i+1))$，要么 $er(t_i) stBL er(t_(i+1))$。引理 3.4.11 保证不存在这样的 $N$，使得对所有 $i > N$ 都不成立 $er(t_i) stBL er(t_(i+1))$。因此，选取某些 $i$，我们就得到一个无穷的 BL 归约序列 $er(t_0) stBL er(t_(i_1)) stBL dots.c stBL er(t_(i_j)) dots$。所以 $"eval"(er(t_0)) = bot$。□

*证明*（定理 3.4.8）　假设 $evalR(t) != "wrong"$。那么 $evalR(t)$ 或者是 $b v$，或者是 $bot$，由最后两条引理之一即得 $"eval"(er(t)) = evalR(t)$。□

== 3.5　Tofte–Talpin 类型系统 <atapl-3-5>

与其他基于区域的系统（如 Hanson［1990］、Ross［1967］和 Schwartz［1975］）相比，Tofte 和 Talpin 的区域语言的特点之一，在于它有一个类型系统。这个类型系统是可靠的（见本节“语法式类型可靠性”一小节），因此良类型的程序在运行时不会出错。在目前的设定中，这意味着如果项 $t$ 是良类型的，那么 $evalR(t) != "wrong"$。特别地，良类型的程序是内存安全的。而在上面提到的其他系统中，程序员必须自己确保内存安全，这本质上与确保用 malloc/free 的 C 一类程序内存安全一样困难。

在图 3-8 中，我们为 RAL 定义了一个区域类型系统，称为 RTL（意为“区域定型语言”，Region-Typed Language）。判断 $Gamma tack t : ef(phi, T)$ 读作：在类型环境 $Gamma$ 中，项 $t$ 具有类型 $T$ 和效应 $phi$。效应刻画的是，该项求值时要不出内存问题，哪些区域必须是活跃的（即已分配的）。在类型中，$forall X . T$ 在 $T$ 中绑定类型变量 $X$，$Pi rho . ef(phi, T)$ 在 $T$ 和 $phi$ 中绑定区域变量 $rho$，$forall epsilon.alt . T$ 在 $T$ 中绑定效应变量 $epsilon.alt$。我们分别用 $"ftv"(T)$、$frv(T)$ 和 $"fev"(T)$ 表示类型 $T$ 的自由类型变量、自由区域变量和自由效应变量的集合。它们以显然的方式扩展到定型上下文上。我们用 $[X |-> T]$、$[rho |-> p]$ 和 $[epsilon.alt |-> phi]$ 表示避免捕获的代换，分别把类型变量 $X$ 换成类型 $T$、把区域变量 $rho$ 换成位置 $p$、把效应变量 $epsilon.alt$ 换成效应 $phi$。

#rule-figure("3-8", [RTL 区域类型系统], [RTL], breakable: true)[
#section[类型表达式]
#grammar(
  ($p$, $in "Place"$, [位置]),
  ($epsilon.alt$, $in "EffVar"$, [效应变量]),
  ($phi$, $in cal(P)_"fin" ("Place" union "EffVar")$, [效应]),
  ($T$, [类型表达式：], (($X$, [类型变量]), ($"bool"$, [布尔类型]), ($(T -> ef(phi, T), p)$, [函数类型]), ($(Pi rho . ef(phi, T), p)$, [区域函数]), ($forall X . T$, [类型多态]), ($forall epsilon.alt . T$, [效应多态]))),
)
#section[定型规则][$Gamma tack t : ef(phi, T)$]
$ (Gamma(x) = T) / (Gamma tack x : ef(phi, T)) quad ("RT-Var") $
$ Gamma tack b v : ef(phi, "bool") quad ("RT-Bool") $
$ (Gamma tack t_1 : ef(phi, "bool") quad Gamma tack t_2 : ef(phi, T) quad Gamma tack t_3 : ef(phi, T)) / (Gamma tack "if" t_1 "then" t_2 "else" t_3 : ef(phi, T)) quad ("RT-If") $
$ (Gamma, x : T_1 tack t : ef(phi_2, T_2) quad p in phi) / (Gamma tack (lambda x . t) at p : ef(phi, (T_1 -> ef(phi_2, T_2), p))) quad ("RT-Abs") $
$ (Gamma, x : T_1 tack t : ef(phi_2, T_2)) / (Gamma tack tagged(lambda x . t, p) : ef(phi, (T_1 -> ef(phi_2, T_2), p))) quad ("RT-Clos") $
$ (Gamma tack t_0 : ef(phi, (T_1 -> ef(phi_2, T_2), p)) quad Gamma tack t_1 : ef(phi, T_1) quad p in phi quad phi_2 subset.eq phi) / (Gamma tack t_0 thin t_1 : ef(phi, T_2)) quad ("RT-App") $
$ (Gamma, x : T tack u : ef(phi, T)) / (Gamma tack fix x . u : ef(phi, T)) quad ("RT-Fix") $
$ (Gamma tack u : ef(phi', T) quad rho in.not frv(Gamma) quad p in phi) / (Gamma tack (lambda rho . u) at p : ef(phi, (Pi rho . ef(phi', T), p))) quad ("RT-RAbs") $
$ (Gamma tack u : ef(phi', T) quad rho in.not frv(Gamma)) / (Gamma tack tagged(lambda rho . u, p) : ef(phi, (Pi rho . ef(phi', T), p))) quad ("RT-RClos") $
$ (Gamma tack t : ef(phi, (Pi rho . ef(phi', T), p)) quad p in phi quad [rho |-> p'] phi' subset.eq phi) / (Gamma tack t thin ra(p') : ef(phi, [rho |-> p'] T)) quad ("RT-RApp") $
$ (Gamma tack t : ef((phi, rho), T) quad rho in.not frv(Gamma, T)) / (Gamma tack new rho . t : ef(phi, T)) quad ("RT-New") $
$ (Gamma tack t : ef(phi, T) quad X in.not "ftv"(Gamma)) / (Gamma tack t : ef(phi, forall X . T)) quad ("RT-TGen") $
$ (Gamma tack t : ef(phi, forall X . T)) / (Gamma tack t : ef(phi, [X |-> T'] T)) quad ("RT-TInst") $
$ (Gamma tack t : ef(phi, T) quad epsilon.alt in.not "fev"(Gamma, phi)) / (Gamma tack t : ef(phi, forall epsilon.alt . T)) quad ("RT-EGen") $
$ (Gamma tack t : ef(phi, forall epsilon.alt . T)) / (Gamma tack t : ef(phi, [epsilon.alt |-> phi'] T)) quad ("RT-EInst") $
]

图 3-8 中的定型规则自然地扩展了图 3-5 中效应定型语言的定型规则。不过，带区域注解的语言既是类型多态的，也是效应多态的。类型系统包含引入和消去类型多态的标准规则，以及针对效应多态的显然变体。与 System F（TAPL 第 23 章）相比，我们没有用于这些引入和消去的显式语法。如前所述，语言还包含区域多态。区域多态在语法中是显式的，因为它在操作上有意义。

效应多态是类型多态与高阶函数的自然补充。考虑列表 map 这样的高阶多态函数：它以一个函数和一个列表为参数，把该函数应用于列表中的每个元素。在不带区域的基础语言中，map 具有类型 $forall alpha, beta . (alpha -> beta) times alpha "list" -> beta "list"$。在带区域注解的语言中，把与 map 对应的函数应用于这样的参数，效应是什么？它当然必须包括应用参数函数的效应，比如说 $phi$，因此，在带区域注解的 map 函数的类型中，整个函数的 latent effect 必须反映这一点：

$ forall alpha, beta . (alpha -> ef(phi, beta)) times (alpha "list", rho) -> ef({rho, rho'} union phi, (beta "list", rho')) $

（关于列表的定型规则，见本节“扩展”一小节。）然而，这样一来，我们就只能把 map 应用于 latent effect 为 $phi$ 的函数。当然，我们可以检查整个程序，确保所有效应都足够大，这样就不成问题；但这种做法会不必要地让许多区域保持活跃。更好的办法是利用效应多态，把函数参数的效应传播到 map 整个求值的效应中，如 $forall alpha, beta . forall epsilon.alt . (alpha -> ef(epsilon.alt, beta)) times (alpha "list", rho) -> ef({rho, rho'} union epsilon.alt, (beta "list", rho'))$。

RTL 类型系统基于 Tofte 和 Talpin（1997）中 TT 演算的类型系统。#footnote[那篇论文中的类型系统没有显式定义。论文给出了一个从类似于我们的基础语言 BL 的语言到 TT 演算的有类型翻译。可以从这个翻译中抽取出 TT 的一个类型系统。]与 TT 相比，RTL 把效应的扩大移到了推导树的上方，改由公理负责引入真正的效应。规则的表述和可靠性证明都因此稍有简化，而且可以证明类型系统的一条元性质，即允许扩大效应。此外，RTL 系统在类型、区域和效应上具有类似 System F 的多态，比只有 let 多态的 TT 系统更宽松。原系统中的那些限制，是为了简化区域推断算法而设的。

依次应用 RTL 的定型规则，就可以得到 TT 系统中 letrec 构造的定型。回忆一下，TT 的 letrec

$ "letrec" f[rho_1, dots, rho_k](x) at rho = t_1 "in" t_2 $

在 RAL 中表示为

$ "let" f = fix f . (lambda rho_1, dots, rho_k, rho' . (lambda x . t_1) at rho') at rho "in" t_2 $

这个组合构造可以用一叠 RTL 规则来定型：

#let chain(..rows) = context {
  let rs = rows.pos()
  let w = calc.max(..rs.map(r => measure(r.at(0)).width))
  let cells = ()
  for r in rs {
    cells.push(align(center + bottom, r.at(0))); cells.push([])
    if r.at(1) != none { cells.push(line(length: w, stroke: 0.5pt)); cells.push(align(horizon, text(size: 0.85em, r.at(1)))) }
  }
  box(grid(columns: 2, column-gutter: 0.35em, row-gutter: 2.5pt, ..cells))
}

#derivation(
  infer($Gamma tack "letrec" f[rho_1, dots, rho_k](x) at rho = t_1 "in" t_2 : ef(phi, T_2)$, name: [(RT-Let)],
    chain(
      ($Gamma, f |-> T_12, x |-> T tack t_1 : ef(phi_1, T_1)$, [(RT-Abs)]),
      ($Gamma, f |-> T_12 tack t_14 : ef(rho', T_14)$, [(RT-RAbs)]),
      ($Gamma, f |-> T_12 tack t_13 : ef(phi, T_13)$, [(RT-EGen)]),
      ($dots.v$, [(RT-EGen)]),
      ($Gamma, f |-> T_12 tack t_13 : ef(phi, T_12)$, [(RT-Fix)]),
      ($Gamma tack t_11 : ef(phi, T_12)$, [(RT-TGen)]),
      ($dots.v$, [(RT-TGen)]),
      ($Gamma tack t_11 : ef(phi, T_11)$, none),
    ),
    $Gamma, f |-> T_11 tack t_2 : ef(phi, T_2)$)
)

其中

$ t_14 &= (lambda x . t_1) at rho' & quad quad T_14 &= (T -> ef(phi_1, T_1), rho') \
  t_13 &= (lambda rho_1, dots, rho_k, rho' . t_14) at rho & quad quad T_13 &= (Pi rho_1, dots, rho_k, rho' . ef(rho', T_14), rho) \
  & & quad quad T_12 &= forall epsilon.alt_1 . dots forall epsilon.alt_n . T_13 \
  t_11 &= fix f . t_13 & quad quad T_11 &= forall X_1 . dots forall X_m . T_12. $

与 let 多态通常的做法一样，每当 $t_2$ 中提到 $f$ 时，它的类型方案都必须立即完全实例化。这一原则也推广到效应抽象和区域抽象：每当 $t_2$ 或 $t_1$ 中提到 $f$ 时，它们同样必须完全实例化（对区域抽象来说，就是完全应用）。因此，原来的 TT 类型系统不允许任意表达式具有类型 $(Pi rho . ef(phi, T), p)$；特别地，区域抽象不能作为参数传给函数，也不能从函数中返回。

=== 语法式类型可靠性

现在我们来证明可定型的程序是内存安全的。为此，我们建立类型可靠性，即良类型的程序不会出错。类型可靠性的证明按照代换、主体归约和进展性引理这一标准顺序组织。对于基于区域的语言，这种方法由 Helsen 和 Thiemann（2000）首创；Calcagno（2001）看来也针对大步语义独立发现了它。Tofte 和 Talpin（1997）也证明了类型可靠性，不过不是直接证明的，而是作为其区域推断正确性定理的推论，并使用了一种复杂的余归纳证明技术。

与通常一样，我们首先证明推导可以加以整理，使定型上下文只提及项的自由变量，并使推导不以实例化规则结束。

*3.5.1　引理*　若 $Gamma tack t : ef(phi, T)$，$"dom"(Gamma') = "fv"(t)$，并且 $Gamma$ 与 $Gamma'$ 在两者都有定义之处一致，则 $Gamma' tack t : ef(phi, T)$。□

*证明*　对定型推导作直截了当的归纳。□

*3.5.2　引理*　设 $S$ 是形如 $[rho |-> p]$、$[epsilon.alt |-> phi]$ 或 $[X |-> T]$ 的代换。若 $Gamma tack t : ef(phi, T)$ 可以用 $n$ 步推出，则 $S Gamma tack S t : ef(S phi, S T)$ 同样可以用 $n$ 步推出。□

*证明*　留作习题（★）。□

*3.5.3　引理*　假设 $Gamma tack v : ef(phi, T)$ 有一个 $n$ 步的推导，那么它也有一个至多 $n$ 步的推导，其最后所用的规则既不是（RT-TInst）也不是（RT-EInst）。□

*证明*　对 $n$ 作归纳。除（RT-TInst）和（RT-EInst）之外，其余情形或者是直接的，或者是归纳假设的简单应用。因此，假设推导以（RT-EInst）结束（（RT-TInst）的情形类似）。对其前提的推导应用归纳假设，得到另一个推导，其结论中的类型形如 $forall epsilon.alt . T'$，但不以（RT-EInst）或（RT-TInst）结束。它也不可能以（RT-Var）、（RT-If）、（RT-App）、（RT-Fix）、（RT-RApp）或（RT-New）结束，因为变量、条件、应用、不动点、区域应用和区域创建都不是值。能得出 $forall epsilon.alt . T'$ 的唯一其他规则是（RT-EGen），因此整个推导现在必定以下面的形式结束：

#derivation(
  infer($Gamma tack v : ef(phi, T)$, name: [(RT-EInst)],
    infer($Gamma tack v : ef(phi, forall epsilon.alt . T')$, name: [(RT-EGen)],
      $Gamma tack v : ef(phi, T')$, $epsilon.alt in.not "fev"(Gamma, phi)$))
)

其中对某个 $phi'$ 有 $T = [epsilon.alt |-> phi'] T'$。

现在，引理 3.5.2 给出 $[epsilon.alt |-> phi'] Gamma tack v : ef([epsilon.alt |-> phi'] phi, [epsilon.alt |-> phi'] T')$ 的一个 $n - 2$ 步的推导。而由于 $epsilon.alt in.not "fev"(Gamma, phi)$，这个结论与 $Gamma tack v : ef(phi, T)$ 相同，因此我们可以用它代替原来的推导。现在对这个新推导应用归纳假设即可。□

*3.5.4　引理〔典范形式〕*

+ 若 $v$ 是类型为 bool 的值，则 $v$ 形如 $b v$；
+ 若 $v$ 是类型为 $(T_1 -> ef(phi, T_2), p)$ 的值，则 $v$ 形如 $tagged(lambda x . t, p)$；
+ 若 $v$ 是类型为 $(Pi rho . ef(phi, T), p)$ 的值，则 $v$ 形如 $tagged(lambda rho . u, p)$。□

*证明*　留作习题（★，↛）。□

接下来我们证明一些关于效应的引理。第一，总可以扩大一个项所带的效应，得到的定型仍然可推导。第二，如果一个值可以定型，那么它也可以用空效应定型；也就是说，值的求值不会引起任何可观察的效应。

*3.5.5　引理*　若 $Gamma tack t : ef(phi, T)$ 且 $phi subset.eq phi'$，则 $Gamma tack t : ef(phi', T)$。□

*证明*　对定型推导作直截了当的归纳。□

*3.5.6　引理*　设 $v$ 是值。若 $Gamma tack v : ef(phi, T)$，则 $Gamma tack v : ef(emptyset, T)$。□

*证明*　由引理 3.5.3，我们得到 $Gamma tack v : ef(phi, T)$ 的一个既不以（RT-TInst）也不以（RT-EInst）结束的推导。因此，推导必定以关于值的某条定型规则结束。逐一考察关于值的规则（RT-Bool）、（RT-Clos）和（RT-RClos）可知，$Gamma tack v : ef(emptyset, T)$ 的推导可以构造出来（在每种情形中都选择空效应即可）。□

有了这些基本引理，现在可以证明通向类型可靠性结果的几条引理了。

*3.5.7　引理〔代换〕*　若 $Gamma, x_1 : T_1 tack t : ef(phi, T)$ 且 $Gamma tack t_1 : ef(emptyset, T_1)$，则 $Gamma tack [x_1 |-> t_1] t : ef(phi, T)$。□

*证明*　对 $t$ 的定型推导作归纳。所有情形都是标准的，只有 $t = x_1$ 时的（RT-Var）例外。由（RT-Var）本身，$T = T_1$，而由于 $[x_1 |-> t_1] x_1 = t_1$，把第二个假设与引理 3.5.5 结合起来就得到所需的推导。□

*3.5.8　命题〔主体归约〕*　若 $Gamma tack t : ef(phi, T)$ 且 $t sRAL t'$，则 $Gamma tack t' : ef(phi, T)$。□

*证明*　对定型推导作归纳。

规则（RT-Var）、（RT-Bool）、（RT-Clos）和（RT-RClos）不可能出现：按这些规则所要求的 $t$ 的形状，$t sRAL t'$ 不可能成立。

规则（RT-Abs）和（RT-RAbs）的情形是直接的；求值步骤必定由规则（RE-Clos）或（RE-RClos）得出，我们可以立即用（RT-Clos）或（RT-RClos）为归约结果构造定型。

对于规则（RT-If），对 $t sRAL t'$ 的推导的最后一步作情形分析。唯一的可能是（RE-If）、（RE-IfTrue）和（RE-IfFalse）。在后两种情形中，$t'$ 是条件的分支之一，所要的结论已经是（RT-If）的前提之一。在（RE-If）的情形中，对条件的定型应用归纳假设；再重用两个分支已有的定型推导，就能再次用（RT-If）为 $t'$ 构造出定型。

对于规则（RT-App），同样对 $t sRAL t'$ 的推导作情形分析。现在可能的规则是（RE-App1）、（RE-App2）和（RE-Beta）。前两者与上面的（RE-If）类似，因此考虑（RE-Beta）。项 $t$ 必定形如 $tagged(lambda x . t_b, rho) thin v$，而（RT-App）的前提是（1）$Gamma tack tagged(lambda x . t_b, rho) : ef(phi, (T' -> ef(phi', T), rho))$ 和（2）$Gamma tack v : ef(phi, T')$，此外还有 $rho in phi$ 和 $phi' subset.eq phi$。现在，$tagged(lambda x . t_b, rho)$ 是值，因此由引理 3.5.3，存在（1）的一个以（RT-Clos）结束的推导，其中必定包含（3）$Gamma, x : T' tack t_b : ef(phi', T)$ 的一个（子）推导。先对（2）应用引理 3.5.6 得到 $Gamma tack v : ef(emptyset, T')$，再对（3）和这个结果应用引理 3.5.7，就得到所需的 $Gamma tack [x |-> v] t_b : ef(phi', T)$ 的推导，因为 $phi' subset.eq phi$，而我们可以扩大效应（引理 3.5.5）。

对于规则（RT-Fix），归约必定由（RE-Fix）或（RE-FixBeta）得出。同样，（RE-Fix）的情形与（RE-If）类似，因此假设是（RE-FixBeta）。项 $t$ 必定形如 $fix x . v$，定型推导有一个子推导（1）$Gamma, x : T tack v : ef(phi, T)$。首先，应用引理 3.5.6 得到 $Gamma, x : T tack v : ef(emptyset, T)$，并用它和（RT-Fix）构造（2）$Gamma tack fix x . v : ef(emptyset, T)$ 的推导。现在，对（1）和（2）应用引理 3.5.7，就得到 $Gamma tack [x |-> fix x . v] v : ef(phi, T)$。

对于规则（RT-RApp），归约必定由（RE-RApp）（与上面其他上下文规则类似）或（RE-RBeta）得出。项 $t$ 必定形如 $tagged(lambda rho_1 . u, rho) thin ra(p)$，定型推导有一个子推导（1）$Gamma tack tagged(lambda rho_1 . u, rho) : ef(phi, (Pi rho_1 . ef(phi', T'), rho))$，此外还有 $rho in phi$、$[rho_1 |-> p] phi' subset.eq phi$ 以及 $T = [rho_1 |-> p] T'$。现在，$tagged(lambda rho_1 . u, rho)$ 是值，因此由引理 3.5.3，存在（1）的一个以（RT-RClos）结束的推导，其中必定包含（2）$Gamma tack u : ef(phi', T')$ 的一个子推导，其中 $rho_1 in.not frv(Gamma)$。对（2）和 $[rho_1 |-> p]$ 应用引理 3.5.2，我们得到 $[rho_1 |-> p] Gamma tack [rho_1 |-> p] u : ef([rho_1 |-> p] phi', [rho_1 |-> p] T')$ 的推导，这正是所需的，因为 $[rho_1 |-> p] Gamma = Gamma$（由于 $rho_1 in.not frv(Gamma)$），$[rho_1 |-> p] phi' subset.eq phi$ 可以扩大（引理 3.5.5），并且 $T = [rho_1 |-> p] T'$。

对于规则（RT-New），$t$ 由（RE-New）或（RE-Dealloc）归约。只有后一种情形值得关注。项 $t$ 必定形如 $new rho . v$，定型推导必定包含 $Gamma tack v : ef((phi, rho), T)$ 的一个推导，其中 $rho in.not frv(Gamma, T)$。于是由引理 3.5.6，我们有 $Gamma tack v : ef(emptyset, T)$。应用引理 3.5.2，我们因此得到 $[rho |-> bul] Gamma tack [rho |-> bul] v : ef([rho |-> bul] emptyset, [rho |-> bul] T)$ 的推导，也就是 $Gamma tack [rho |-> bul] v : ef(emptyset, T)$（由于 $rho in.not frv(Gamma, T)$）。现在用引理 3.5.5 恢复原来的效应 $phi$ 即可。

对于规则（RT-TGen）（规则（RT-EGen）的情形与之类似），我们有 $Gamma tack t : ef(phi, T')$ 的一个推导，其中 $X in.not "ftv"(Gamma)$ 且 $T = forall X . T'$。对它应用归纳假设，得到 $Gamma tack t' : ef(phi, T')$。由于仍有 $X in.not "ftv"(Gamma)$，我们可以用（RT-TGen）构造 $Gamma tack t' : ef(phi, T)$ 的推导，其中 $T = forall X . T'$，这正是所需的。

对于规则（RT-TInst）（规则（RT-EInst）的情形与之类似），我们有 $Gamma tack t : ef(phi, forall X . T')$ 的一个推导，其中对某个 $T''$ 有 $T = [X |-> T''] T'$。同样对它应用归纳假设，得到 $Gamma tack t' : ef(phi, forall X . T')$，再用（RT-TInst）构造 $Gamma tack t' : ef(phi, T)$ 的推导，其中 $T = [X |-> T''] T'$，这正是所需的。□

*3.5.9　命题〔进展性〕*　若 $emptyset tack t : ef(phi, T)$ 且 $bul in.not phi$，则要么 $t$ 是值，要么存在某个 $t'$ 使得 $t sRAL t'$。□

*证明*　对 $emptyset tack t : ef(phi, T)$ 的定型推导作归纳。

如果推导中的最后一条规则是（RT-TGen）、（RT-EGen）、（RT-TInst）或（RT-EInst），结论可由归纳假设直接得出（因为在每个前提中，定型上下文仍然为空，效应也保持不变）。例如，对于（RT-TGen），我们有 $emptyset tack t : ef(phi, T')$ 的一个推导，其中 $T = forall X . T'$。对它应用归纳假设，我们得到：要么 $t$ 是值，要么存在某个 $t'$ 使得 $t sRAL t'$，这正是所需的。

（RT-Var）的情形是不可能的（因为按假设 $Gamma$ 为空）。

（RT-Bool）、（RT-Clos）和（RT-RClos）的情形是直接的。

对于（RT-Abs）和（RT-RAbs），分别由（RE-Clos）和（RE-RClos）立即得到归约。

对于（RT-Fix）：如果 $fix x . u$ 中的 $u$ 是值 $v$，那么（RE-FixBeta）适用，就有一个归约。如果 $u$ 是抽象或区域抽象，那么它本身可以归约（由（RE-Clos）或（RE-RClos）），于是由（RE-Fix）得到一个归约。非值 $u$ 可能的语法形式至此已穷尽。

对于（RT-App），$t$ 是应用 $t_0 thin t_1$，并且对某个 $p in phi$ 和 $phi_2 subset.eq phi$，我们有 $emptyset tack t_0 : ef(phi, (T_1 -> ef(phi_2, T), p))$ 和 $emptyset tack t_1 : ef(phi, T_1)$ 的推导。对这两者分别应用归纳假设，要么至少其中之一可以归约（这时我们可以由（RE-App1）或（RE-App2）归约 $t$），要么 $t_0$ 和 $t_1$ 都是值。#footnote[原书误作“$t_1$ 和 $t_2$”。——译者注]在后一种情形中，由引理 3.5.4，$t_0$ 必定形如 $tagged(lambda x_0 . t'_0, p)$。而 $p in phi$ 不可能是 $bul$，必定是区域变量，所以可以应用（RE-Beta）规则得到一个归约。

（RT-RApp）和（RT-If）的情形类似，但更简单。

对于（RT-New），$t$ 是 $new rho . t_1$，并且我们有 $emptyset tack t_1 : ef((phi, rho), T)$ 的一个推导。由于 $rho$（按定义）不是 $bul$，归纳假设适用于 $t_1$。我们得到：要么 $t_1$ 是值，这时我们用（RE-Dealloc）得到一个归约；要么 $t_1$ 归约为另一个项 $t'_1$，这时我们用（RE-New）得到一个归约。□

*3.5.10　定理*　若 $emptyset tack t : ef(emptyset, T)$，则要么（1）存在某个值 $v$，使得 $t -->^* v$ 且 $emptyset tack v : ef(emptyset, T)$；要么（2）对每个满足 $t -->^* t'$ 的 $t'$，都存在某个 $t''$ 使得 $t' -->^+ t''$。□

*证明*　这是命题 3.5.8 和 3.5.9 的直接推论。□

*3.5.11　推论〔类型可靠性〕*　若 $emptyset tack t : ef(emptyset, "bool")$，则 $evalR(t) = "wrong"$ 不成立。□

=== 扩展

我们给出的带区域注解的语言只有布尔值和函数，但要加入其他常见的数据类型，大多是直截了当的。作为例子，图 3-9 给出了用列表扩展该系统所需的规则。元性质（特别是类型可靠性和条件正确性）的证明可以沿用到这个扩展系统上，已有的情形无需任何变化。

规则（RT-Cons）意味着，在列表前面添加的新元素必须与已有元素具有相同的类型。这并不奇怪，但要注意，类型中的区域部分也因此必须相同。于是，列表的各个元素总是分配在同一个区域中，会在同一时间释放。只要列表中有一个元素恰好生命周期很长，区域类型系统就会把这一长生命周期传播给所有其他元素！

#rule-figure("3-9", [用列表类型扩展系统], [], breakable: true)[
#section[新增的语法形式]
#grammar(
  ($t$, [项：], (($dots$, []), ($(t :: t) at p$, [列表构造子]), ($"case" t_0 "of" "nil" => t_1 | (x :: x') => t_2$, [列表上的 case]))),
  ($v$, [值：], (($dots$, []), ($tagged(v :: v, p)$, [cons 单元]), ($"nil"$, [空列表]))),
  ($T$, [类型：], (($dots$, []), ($(T "list", p)$, [列表类型]))),
)
#section[新增的擦除规则]
$ er("nil") &= "nil" \
  er((t_1 :: t_2) at p) &= er(t_1) :: er(t_2) \
  er(tagged(t_1 :: t_2, p)) &= er(t_1) :: er(t_2) \
  er("case" t_0 "of" "nil" => t_1 | (x :: x') => t_2) &= "case" er(t_0) "of" "nil" => er(t_1) | (x :: x') => er(t_2) $
#section[新增的求值规则][$t sRAL t'$]
$ (t_1 sRAL t'_1) / ((t_1 :: t_2) at p sRAL (t'_1 :: t_2) at p) quad ("E-Cons1") $
$ (t_2 sRAL t'_2) / ((v_1 :: t_2) at p sRAL (v_1 :: t'_2) at p) quad ("E-Cons2") $
$ (v_1 :: v_2) at rho sRAL tagged(v_1 :: v_2, rho) quad ("E-ConsAlloc") $
$ (t_0 sRAL t'_0) / ("case" t_0 "of" "nil" => t_1 | (x :: x') => t_2 --> "case" t'_0 "of" "nil" => t_1 | (x :: x') => t_2) quad ("E-Case") $
$ "case" "nil" "of" "nil" => t_1 | (x :: x') => t_2 sRAL t_1 quad ("E-CaseNil") $
$ "case" tagged(v :: v', rho) "of" "nil" => t_1 | (x :: x') => t_2 --> [x' |-> v'][x |-> v] t_2 quad ("E-CaseCons") $
#section[新增的定型规则][$Gamma tack t : ef(phi, T)$]
$ Gamma tack "nil" : ef(phi, (T "list", p)) quad ("RT-Nil") $
$ (Gamma tack t_1 : ef(phi, T) quad Gamma tack t_2 : ef(phi, (T "list", p)) quad p in phi) / (Gamma tack (t_1 :: t_2) at p : ef(phi, (T "list", p))) quad ("RT-Cons") $
$ (Gamma tack v_1 : ef(phi, T) quad Gamma tack v_2 : ef(phi, (T "list", p))) / (Gamma tack tagged(v_1 :: v_2, p) : ef(phi, (T "list", p))) quad ("RT-ConsCell") $
$ (Gamma tack t_0 : ef(phi, T') quad T' = (T "list", p) quad p in phi quad Gamma tack t_1 : ef(phi, T'') quad Gamma, x : T, x' : T' tack t_2 : ef(phi, T'')) / (Gamma tack "case" t_0 "of" "nil" => t_1 | (x :: x') => t_2 : ef(phi, T'')) quad ("RT-Case") $
]

*3.5.12　习题〔推荐，★★，↛〕*　仿照图 3-9，选择下列一种或几种特性，写出用它们扩展系统的规则：let 绑定（λ 抽象会在堆上分配闭包，因此 let 绑定不能简单地模拟为 β 可约式）；序对和记录；和与变体；以及一般的递归类型（等价递归或同构递归）。验证对你的规则而言，条件正确性定理和类型可靠性定理仍然成立。□

*3.5.13　习题〔★★★★〕*　把引用加入类型系统很容易，只需类似下面这样的规则：

$ (Gamma tack t : ef(phi, T) quad p in phi) / (Gamma tack "ref" t at p : ef(phi, (T "ref", p))) quad ("RT-Ref") $
$ (Gamma tack t : ef(phi, (T "ref", p)) quad p in phi) / (Gamma tack !t : ef(phi, T)) quad ("RT-Deref") $
$ (Gamma tack t : ef(phi, (T "ref", p)) quad Gamma tack t' : ef(phi, T) quad p in phi) / (Gamma tack t := t' : ef(phi, "unit")) quad ("RT-Assign") $

当然，这些规则需要与针对类型多态和效应多态的通常的值限制结合起来，如 TAPL 第 335–336 页所讨论的那样。要证明这些规则的可靠性，需要对语义和可靠性证明作哪些扩展？□

上面习题中给出的定型规则，与 ML Kit 中处理可更新引用的方式完全一致。注意，规则（RT-Assign）要求引用中所存值的类型与新值的类型相等，因而迫使两个值具有相同的生命周期。对于长寿的引用，例如面向对象程序中容器类里的那些引用，这种做法不够用。不过，迄今还没有人提出更好的解决办法。

== 3.6　区域推断 <atapl-3-6>

到目前为止，我们已经详细谈了区域类型系统，以及带区域注解的程序应当如何执行，但对于区域注解从何而来却几乎只字未提。

一个轻松的回答是：“当然是程序员写的”。可惜，这个回答对程序员来说可不轻松。现实的程序要把数据分布到若干个区域上，同时仍能通过区域定型，通常需要相当多的区域抽象和应用；而且它们究竟应该放在哪里，并不总是显而易见的。用带区域注解的语言写出一个非平凡的良类型程序或许还勉强可能，但要维护它就完全不可能了。

因此，用区域类型系统检查区域注解的安全性，与由自动的编译时分析产生区域注解，这两个想法是相辅相成的。程序员用 BL 编写程序 $t$，编译器则构造一个带区域注解的程序 $t'$，使得 $er(t') = t$ 且 $t'$ 在 RTL 中是良类型的。这一过程称为*区域推断*，因为 Tofte 和 Talpin（1994）把它看作类似于类型重建（“推断”）的问题。

*3.6.1　习题〔推荐，★〕*　有一种平凡的区域推断很容易表述：只需选定一个固定的 $rho$，给输入程序中的每个 λ 抽象（以及其他要分配内存的表达式）加上注解“$at rho$”，然后用一个 new 构造把整个程序包起来。显然，这样总能得到一个带区域注解的程序，它擦除后就是输入程序，但它总是可以用 RTL 定型吗？□

当然，从内存管理的角度看，平凡的区域推断毫无价值：它产生的程序在整个计算结束之前什么也不释放。我们想要的恰恰相反，即区域类型系统一允许就立刻释放数据的区域注解。遗憾的是，人们还不知道这种意义上的“最佳区域注解”是否总是存在，不过已有不错的近似解法。

Tofte 和 Talpin（1994，1997）的文章本身并没有给出区域推断的算法，但他们给出的非确定性区域推断系统，显然在构造时就已考虑到推断算法。推断算法由 Tofte 和 Birkedal（1998）发表。限于篇幅，我们不详细描述它，只通过一个例子来说明它如何工作。考虑项

```
letrec m(f) = if f(0) then 0 else m(λx.f(x+1)) + 1
in m(λx.x=10)
```

我们先假设有神谕告诉我们，$m$ 的“正确的”区域多态类型方案是

$ forall epsilon.alt_1, epsilon.alt_2 . Pi rho_1, rho_2 . ef({rho_2}, (("int" -> ef({epsilon.alt_1}, "bool"), rho_1) -> ef({epsilon.alt_2, epsilon.alt_1, rho_1}, "int"), rho_2)) $

区域推断算法的主线，是尝试为带区域注解的程序构造 RTL 定型树。搜索过程与人们熟悉的算法 W 非常相似，一边进行，一边合一类型、区域变量和效应位置。定型规则中形如 $rho in phi$ 或 $phi subset.eq phi'$ 的前提，我们还不知道该如何处理，因此先收集起来，留待进一步处理。

在分析完子表达式 `m(λx.f(x+1))` 时，基于合一的推断已经构造出了图 3-10 所示的定型树。（为简洁起见，我们假设有一条给整数加一的原始规则——它允许由 $Gamma tack t : ef(phi, "int")$ 得出 $Gamma tack t + 1 : ef(phi, "int")$。）

#figure(caption: [部分完成区域推断的证明树], supplement: [图], numbering: _ => "3-10", kind: "atapl-fig", block(width: 100%)[
#set text(size: 0.9em)
#derivation(
  infer($Gamma tack m thin ra2(rho_4, rho_5) ((lambda x . f(x+1)) at rho_4) : ef(phi, "int")$,
    infer($Gamma tack m thin ra2(rho_4, rho_5) : ef(phi, (("int" -> ef(phi_4, "bool"), rho_4) -> ef(phi_5, "int"), rho_5))$, $dots.v$),
    infer($Gamma tack (lambda x . f(x+1)) at rho_4 : ef(phi, ("int" -> ef(phi_4, "bool"), rho_4))$,
      infer($Gamma' tack f(x+1) : ef(phi_4, "bool")$,
        infer($Gamma' tack f : ef(phi_1, ("int" -> ef(phi_3, "bool"), rho_3))$),
        infer($Gamma' tack x+1 : ef(phi_4, "int")$, infer($Gamma' tack x : ef(phi_4, "int")$)))))
)
#set align(left)
其中 $Gamma$ 是 $m : forall epsilon.alt_1, epsilon.alt_2 . Pi rho_1, rho_2 . ef({rho_2}, (("int" -> ef({epsilon.alt_1}, "bool"), rho_1) -> ef({epsilon.alt_2, epsilon.alt_1, rho_1}, "int"), rho_2)), f : ("int" -> ef(phi_3, "bool"), rho_3)$，$Gamma'$ 是 $Gamma, x : "int"$。收集到的效应约束：$phi_4 subset.eq phi_5$，$rho_4 in phi_5$，${rho_5} subset.eq phi$，$phi_3 subset.eq phi_4$，$rho_3 in phi_4$，$rho_4 in phi$，$phi_5 subset.eq phi$，$rho_5 in phi$。
])

图中还给出了收集到的效应约束的集合。幸运的是，从神谕给出的类型方案中效应多态的形式来看，其中各个效应字段可以如何实例化，能用子集约束和属于约束来描述；在本例中就是 $phi_4 subset.eq phi_5$ 和 $rho_4 in phi_5$。

*3.6.2　习题〔★，↛〕*　收集到的其他约束分别来自证明树的哪个位置？请一一找出。□

只要我们为符号 $phi$、$phi_3$、$phi_4$ 和 $phi_5$ 选择满足约束的具体代换，就得到一个有效的证明。至于证明的是什么，取决于我们为 $phi$ 和 $phi_3$ 选择的代换，因为这两个效应元变量出现在结论中。$phi_4$ 和 $phi_5$ 则不出现在结论中，因此我们可以把它们从约束集中消去，把约束集化简为 ${rho_4 in phi, rho_5 in phi, rho_3 in phi, phi_3 subset.eq phi}$。Tofte 和 Birkedal（1998）的大部分篇幅都在为这类操作给出精确的规则。

现在注意到，这些约束意味着 $rho_4$ 和 $rho_5$ 必须出现在结论的效应位置上，但二者都没有理由出现在类型或环境中。因此，我们可以在这个表达式外面插入一个 new，从而在调用返回之后释放 $m thin ra2(rho_4, rho_5)$ 的闭包以及 $lambda x . f(x+1)$ 的闭包。这样做之后，$rho_4$ 和 $rho_5$ 在表达式之外就不可见了，因此提到它们的约束可以从约束集中删去。$rho_3$ 则还不能这样了结，因为它（显式地）出现在环境 $Gamma$ 中。

因此，分析该表达式的最终结果是判断

$ Gamma tack new rho_4, rho_5 . (m thin ra2(rho_4, rho_5) ((lambda x . f(x+1)) at rho_4)) : ef(phi, "int") $

外加（化简后的）约束集 ${rho_3 in phi, phi_3 subset.eq phi}$。

*3.6.3　习题〔★★〕*　为什么区域推断没有在子表达式 $(lambda x . f(x+1)) at rho_4$ 外面插入 $new rho_5 . dots.c$？□

$m$ 的函数体其余部分分析起来没有什么出人意料之处，最后得到

$ m : dots.c, f : ("int" -> ef(phi_3, "bool"), rho_3) tack "if" f(0) "then" 0 "else" (dots.c) + 1 : ef(phi, "int") $

约束集仍然是 ${rho_3 in phi, phi_3 subset.eq phi}$（对 `f(0)` 的分析又产生了这两条约束各一份副本）。

这就给出了 $m$ 的直接类型 $(("int" -> ef(phi_3, "bool"), rho_3) -> ef(phi, "int"), rho')$，其中 $rho'$ 是由 letrec 构造本身添加的。由于 $rho_3$ 和 $rho'$ 都不出现在 letrec 的（空）环境中，我们可以对它们作抽象，使它们成为区域参数。最后，我们可以对效应作抽象：化简后的约束集中，凡是没有通过子集约束与环境相联系的效应元变量，都为它引入一个效应变量。在效应多态类型中，每个 $phi$ 位置都变成一个集合，由按照约束必须属于该效应的那些效应变量和区域变量组成。#footnote[在已发表的算法表述中，这一步的做法还包括把每个 latent effect 中的某个效应变量视为特殊的；它称为*句柄*，对应于整个效应。句柄与其他效应变量的区分在原始的 TT 演算中就已存在，尽管它在可靠性和正确性证明中并不起特殊作用。]因此，效应抽象只不过是封装了化简后的约束集（的传递闭包）。

原来神谕是对的！$m$ 经抽象后的类型恰好就是神谕所说的那样，其中 $epsilon.alt_1$ 对应于 $phi_3$，$epsilon.alt_2$ 对应于 $phi$，$rho_1$ 对应于 $rho_3$，$rho_2$ 对应于 $rho'$。接下来分析 letrec 的体，同样没有什么出人意料之处；我们得到如下带区域注解的程序：

$ & "letrec" m[rho_1](f) = \
  & quad "if" f(0) "then" 0 \
  & quad "else" new rho_4, rho_5 . (m thin ra(rho_4) at rho_5 ((lambda x . f(x+1)) at rho_4)) + 1 \
  & "in" new rho_6, rho_7 . (m thin ra(rho_6) at rho_7 ((lambda x . x = 10) at rho_6)) $

神谕对 $m$ 的类型的预测是从哪里得来的呢？Tofte 和 Birkedal（1998）通过*Mycroft 迭代*来构造它：首先乐观地假设 $m$ 本身具有类型方案

$ forall epsilon.alt_1, epsilon.alt_2 . Pi rho_1, rho_2 . ef({rho_2}, (("int" -> ef({epsilon.alt_1}, "bool"), rho_1) -> ef({epsilon.alt_2}, "int"), rho_2)) $

即假设多态实例的各个区域部分与效应部分之间没有任何约束，并在这一假设下分析 $m$ 的函数体。如果第一次迭代后构造出的类型方案与之不符（本例中正是如此），就以新的类型方案为假设再进行一次迭代，依此类推，直到达到不动点。

当然，诀窍在于确保最终会达到不动点；迭代完全有可能只是产生一串越来越大的类型方案。原始的区域推断算法（Tofte 和 Birkedal，1998）解决这一问题的办法是：启发式地放弃某些作区域抽象和效应抽象的机会，以保证递归函数类型方案的不动点迭代计算一定终止。这种做法的代价是失去完备性：可以构造出一些示例程序，区域推断算法为它们给出的区域注解并不是最好的。

后来，Birkedal 和 Tofte（2001）用约束求解的方式重新表述了这一算法。改写后的算法似乎在如下意义上是完备的：对任何可以在 TT 中定型的带区域注解的项 $t$，推断算法对 $er(t)$ 的输出，其空间行为至少与 $t$ 一样好。不过，Birkedal 和 Tofte 只证明了一个较弱的“受限完备性”结果；那篇文章没有考虑上述意义上的完全的完备性。

还有一种受限情形，已知其区域推断问题很容易，那就是输入程序可以用一阶类型定型，也就是说，任何函数的参数类型和返回类型本身都不包含函数类型。这时就没有理由使用效应多态，也永远不需要对只出现在 latent effect 中的区域变量作泛化。（因为每个类型中只有一个箭头，这样的变量完全可以由 λ 抽象内部的一个 new 来了结。）由这两个事实可以得到 latent effect 的一种有界表示：对于参数类型和返回类型中的每个 $p$ 位置，我们只需知道实际的 $p$ 是否在 latent effect 中。这就解决了终止问题，而且只要稍加巧思，甚至不需要不动点迭代就能找到最佳的类型方案。

有一种 Prolog 方言天然是一阶的，人们把 Tofte–Talpin 系统改编到这种方言上，并利用上述原则为它推导出了区域推断；见 Makholm（2000，第 10 章）。

*3.6.4　习题〔★〕*　为什么效应多态在一阶程序中没有意义？□

== 3.7　更强大的基于区域的内存管理模型 <atapl-3-7>

遗憾的是，即使有了区域多态递归，Tofte–Talpin 模型（无论表述为 RTL 还是原始的 TT）也还不足以实现合理的对象生命周期。问题恰恰出在 new 的思想本身：区域的生命周期必须与原程序某个子表达式的执行时间一致。要看清这为什么是个问题，我们来看 Tofte–Talpin 系统如何处理经典的“生命游戏”例子。任务是从指定的状态出发，模拟一个元胞自动机运行 $n$ 代。这是迭代式程序设计的典型情形，我们将要看到的问题在迭代程序中普遍存在。

在函数式语言中，编写迭代的标准方式是使用尾递归：

```
let rec nextgen(g) = ⟨读取 g；创建并返回新的一代⟩
let rec life(n,g) = if n=0 then g
                    else life(n-1,nextgen(g))
```

在这里以及下面的讨论中，我们不具体说明 `nextgen` 的细节。为简单起见，我们假设某一代的描述的所有部分都放在同一个区域中；为了便于说明问题，还假设迭代计数 `n` 也需要在堆上分配。

普通的 TT 区域推断算法为生命游戏的例子加上如下注解：

```
letrec nextgen[ρ](g) = ⟨从 ρ 读取 g；在 ρ 中创建新的一代⟩
letrec life[ρn, ρg](n,g) =
  if n=0 then g
  else new ρ'n
       in life[ρ'n, ρg]((n-1) at ρ'n, nextgen[ρg](g))
```

这里有两个主要问题。第一，对 `life` 的递归调用不再是尾调用了，因为 new 结束时还要释放区域。因此，在迭代过程中，所有的 $rho'_n$ 区域都会堆积在调用栈上，直到求出最终结果时才释放。第二，该程序的任何可定型的区域注解，都必须让 `nextgen` 函数在包含其输入的同一个区域中构造其结果。这意味着该程序有严重的空间泄漏：所有中间各代的数据，都要等到迭代结果释放时才会释放。

这两个问题有同一个根源：new 让区域的生命周期与表达式求值的层次结构对齐。人们已经提出了若干解决办法，但它们的形式性质还没有像 TT 演算那样得到透彻的研究，所以我们只简要介绍。

=== ML Kit 中的区域重置

ML Kit 的区域实现（Birkedal 等，1996；Tofte 等，2001b）基于 TT 系统。它解决尾递归问题的办法是*重置*区域，即释放区域的全部内容，而区域本身继续存在。

TT 区域推断完成之后，再运行专门的*存储模式分析*（Birkedal、Tofte 和 Vejlstrup，1996），修改区域注解来控制重置：每个“$at rho$”注解都被替换为“$"atbot" rho$”或“$"attop" rho$”，前者表示先重置区域再分配新对象，新对象于是成为该区域中最老的对象；后者表示只分配而不重置区域。

借助这个系统，可以把原来的生命游戏程序改写如下，以获得更好的区域行为：

```
let rec copy(g) = ⟨读取 g；制作一个新的副本⟩
let rec life'((n,g) as p)
  = if n=0 then p
    else life'(n-1,copy(nextgen(g)))
let rec life(p) = snd (life' (p))
```

其中 `copy`（为简洁起见这里省略了其函数体）拆开一代的描述，构造出一个全新的、完全相同的副本。区域推断和存储模式分析随后会产生如下区域注解：

```
letrec nextgen[ρ, ρ'](g) = ⟨从 ρ 读取 g；在 ρ' 中创建新的一代⟩
letrec copy[ρ', ρ](g) = ⟨从 ρ' 读取 g；在 ρ 中 atbot 制作新副本⟩
letrec life'[ρn, ρg]((n,g) as p)
  = if n=0 then p
    else life'[ρn, ρg]((n-1) atbot ρn,
                       new ρ'g
                       in copy[ρ'g, atbot ρg]
                              (nextgen[ρg, ρ'g](g)))
letrec life[ρn, ρg](p) = snd (life'[ρn, ρg](p))
```

让 `life'` 返回整个 `p` 而不仅仅是 `g`，迫使区域推断把所有的 `n` 都放在 $rho_n$ 中。atbot 分配防止了 $rho_n$ 中的内存泄漏：把 `n-1` 放入区域 $rho_n$ 之前，会先重置该区域。

$rho_g$ 中的内存泄漏则靠引入 `copy` 函数来防止。现在，新的一代可以在临时区域 $rho'_g$ 中构造，这个区域在递归调用之前就会释放；一旦不再需要旧的一代，就以 atbot 模式把新的一代复制到 $rho_g$ 中，旧的一代也随之释放。（在传递区域参数时使用 atbot 注解，是为了让 `copy` 能够真正重置该区域；之所以需要这个额外的注解，与区域变量之间的别名有关。）

存储模式分析的工作方式是：先作简单的局部活性分析，如果发现在类型包含该区域名的值当中，待分配的值是唯一活跃的，就把这次分配的区域注解改为 atbot。文献中还没有出现过存储模式分析的形式定义，也没有出现过其安全性的证明，但 Birkedal、Tofte 和 Vejlstrup（1996）对它作了简要描述，同时还描述了 ML Kit 为高效实现区域模型而使用的其他一些分析。

有了这种解决办法，迭代计算确实能够在常数空间内运行（在生命游戏的例子中，假设单个 `g` 的大小有界）；但是，为什么要改善空间行为，恰好就得对原来未加注解的程序作这些修改，绝非显而易见。此外，在程序中插入这样的区域优化会掩盖原本的算法，妨碍程序的维护。

=== Aiken–Fähndrich–Levien 的提早释放分析

Aiken、Fähndrich 和 Levien（1995）沿另一个方向扩展了 TT 系统：new 构造只负责引入区域变量，区域在运行时的分配与释放则与之脱钩。

在 AFL 系统中，进入一个 new 块会引入一个区域变量，但并不为它分配区域。在 new 的体的求值过程中，一个区域变量恰好经历三种状态：未分配、已分配、最后是已释放。TT 区域推断（可能还有像 ML Kit 中那样的存储模式分析）完成之后，再用一种基于约束的分析，在针对区域变量的高阶数据流分析的引导下，向程序中插入显式的区域分配命令 $ra("alloc" rho)$ 和释放命令 $ra("free" rho)$。理想情况下，$ra("alloc" rho)$ 恰好位于该区域中第一次分配之前，$ra("free" rho)$ 恰好位于最后一次从该区域读取之后；但函数体上的同一组区域注解必须与所有调用点相匹配，所以有时只好把它们放得离理想位置远一些。

借助这个系统，可以改进生命游戏的例子，办法是把原程序改写为

```
let rec copy(g) = ⟨读取 g；制作一个新的副本⟩
let rec life(n,g) = if n=0 then copy(g)
                    else life(n-1,nextgen(g)),
```

即让基本情形返回其输入的一个新副本，而不是输入本身。这个程序的分析结果是#footnote[这里的语法与 Aiken、Fähndrich 和 Levien（1995）所用的并不相同；例如，我们写的“$t thin ra("free" rho)$”，他们写作“$"free_after" rho thin t$”。]

```
letrec nextgen[ρ, ρ'](g)
  = ⟦alloc ρ'⟧ ⟨从 ρ 读取 g；在 ρ' 中创建新的一代⟩ ⟦free ρ⟧
letrec copy[ρ, ρ'](g)
  = ⟦alloc ρ'⟧ ⟨从 ρ 读取 g；在 ρ' 中制作新副本⟩ ⟦free ρ⟧
letrec life[ρn, ρg, ρ'](n,g)
  = if n=0
    then ⟦free ρn⟧ copy[ρg, ρ'](g)
    else new ρ'n, ρ'g
         in life[ρ'n, ρ'g, ρ']
                (⟦alloc ρ'n⟧ (n-1) at ρ'n ⟦free ρn⟧,
                 nextgen[ρg, ρ'g](g))
```

每个区域都是显式释放的，而不是由 new 释放，所以 new 的体是尾调用上下文；一旦算出 `n-1` 和 `nextgen(g)`，就可以释放存放旧的 `n` 和 `g` 的区域。如果不改写原程序，就做不到这一点，因为对于某个输入区域，函数只能要么总是释放它，要么从不释放它。

=== 命令式区域：Henglein–Makholm–Niss 演算

最近，Henglein、Makholm 和 Niss（2001）发表了一个区域系统，它取消了 new 构造，彻底切断了区域生命周期与表达式结构之间的联系。在这个系统中，区域注解构成一个命令式子语言，对区域句柄的操纵与表达式结构不同步。

HMN 系统不像前面概述的两种解决办法那样建立在 Tofte–Talpin 模型及其区域推断算法之上；它有自己的区域类型系统（由 Niss［2002］证明了可靠性）和推断算法（Makholm，2003）。由于是从头做起，这个系统在概念上更简单，同时仍把 ML Kit 式的重置和 AFL 式的提早释放的本质特性作为特殊情形包含在内。不过，这一理论还没有扩展到高阶函数。

在 HMN 系统中，处理生命游戏完全不需要改写。函数既可以把区域作为输出传出（下面用 `o:` 表示），也可以把区域作为输入接收（用 `i:` 表示）；HMN 区域推断产生

```
letrec nextgen[i: ρ; o: ρ'](g)
  = ⟦new ρ'⟧ ⟨从 ρ 读取 g；在 ρ' 中创建新的一代⟩ ⟦release ρ⟧
letrec life[i: ρn, ρg; o: ρ'](n,g)
  = if n=0 then ⟦release ρn⟧ g ⟦ρ' := ρg⟧
    else life[i: ρ'n, ρ'g; o: ρ']
             (⟦new ρ'n⟧ (n-1) at ρ'n ⟦release ρn⟧,
              nextgen[i: ρg; o: ρ'g](g))
```

其中 `life` 的每次迭代自行决定，对于作为第二个参数得到的区域，是释放还是交还给调用者。

$ra(rho' := rho_g)$ 操作的作用与 AFL 解决办法中的 `copy` 操作相同，但运行时代价非常小：它只是把原来称为 $rho_g$ 的区域改名为 $rho'$，然后交还给调用者。

区域既然可以改名，值的带区域注解的类型就可能在程序执行过程中发生变化。为了处理这一点，HMN 区域类型系统以如下形状的定型判断为核心：

$ Psi tack {Delta_1; Gamma_1} thin t : T thin {Delta_2; Gamma_2} $

其中上下文 $Gamma_1$ 和 $Gamma_2$ 描述在 $t$ 求值之前和之后局部变量的类型。区域变量的集合 $Psi$、$Delta_1$ 和 $Delta_2$ 描述可用的区域变量。

HMN 系统的其他高级特性包括：引用计数的区域，其区域句柄遵守线性类型纪律；“常量”区域参数，对应于 Tofte–Talpin 模型中的区域抽象；以及区域的子类型纪律，它允许对悬空指针作各种操作。

=== 其他模型

还有许多更强大的区域模型及相关的区域类型系统已被提出，但都没有配套的推断算法。

Walker、Crary 和 Morrisett（2000）为一种 continuation-passing style 的语言开发了一个带区域类型系统的区域模型，意在用来把 Tofte–Talpin 执行模型翻译成经过认证的机器代码。为了处理区域抽象的 CPS 变换，他们需要一个非常高级的类型系统，能对区域和效应作有界量化。最终得到的系统比 Tofte–Talpin 系统本身强得多，但人们还不太清楚如何让自动区域推断利用这种额外的能力。

Walker 和 Watkins（2001）开发了一个区域类型系统，其中区域引用可以存放在列表之类的数据结构中。区域引用必须具有线性类型（见第 1 章），所以仍然不是完全一等的，但这个系统已足以对异构列表（即元素分配在不同区域中的列表）作推理。

还有一种方式也允许异构结构，但限制更多，见于 Cyclone 系统（Grossman 等，2002）。#footnote[原书此处漏了“Cyclone”一词。——译者注]Cyclone 在区域生命周期上采用了一种子类型关系，效应的概念也更简单：如果区域变量 $rho$ 的生命周期涵盖区域变量 $rho'$ 的生命周期，就说 $rho$ 比 $rho'$ 活得长。在这种情况下，分配在 $rho$ 所指区域中的值，可以安全地代替分配在 $rho'$ 所指区域中的同一个值来使用。Cyclone 按照这一原则支持值的子类型。

== 3.8　实用的基于区域的内存管理系统 <atapl-3-8>

=== ML Kit

ML Kit#footnote[#link("http://www.it-c.dk/research/mlkit")]本质上实现了 §3.4 至 §3.6 所述的理论，并有两个重要的扩展：第一，它包含 §3.7 所述的区域重置和存储模式分析；第二，它包含一种*重数推断*，使编译器可以在运行时栈上分配有限区域（Birkedal、Tofte 和 Vejlstrup，1996）。重数分析是一种基于类型的分析，它确定每个区域是有限的还是无限的。如果分析能够确定只会向某个区域写入一个值，该区域就是有限的；所有其他区域都是无限的。有限区域之所以重要，是因为事先就知道它们有多大，可以在栈上分配。此外，由于 Tofte 和 Talpin 区域语言中的区域遵循与程序表达式结构对齐的栈式纪律，这样的区域甚至可以分配在普通的运行时栈上，从而得到一种特别简单而高效的实现。ML Kit 的最新版本甚至包含了一个垃圾回收器（Hallenberg、Elsman 和 Tofte，2002），如果不便把程序改得对区域更友好，垃圾回收器就很有用。关于在 ML Kit 中用区域编程的全面介绍，见 Tofte 等（2001b）；关于 ML Kit 中理论与实践之间相互作用的综述，见 Tofte 等（2001a）。

=== Cyclone

Cyclone#footnote[#link("http://www.cs.cornell.edu/projects/cyclone/")]是为防止违反安全性而设计的 C 方言，它把区域既用作一种内存管理纪律，又用作（通过类型可靠性）保证安全性的手段。Cyclone 包括三种区域：唯一的全局（或堆）区域；栈区域（对应于由语句块分配的栈帧）；以及动态区域（对应于我们的词法作用域区域）。

Cyclone 不像 Tofte 和 Talpin 的系统那样使用效应变量，而是使用一个类型上的运算符（它没有操作上的意义）。`regions_of` 运算符表示在一个类型中自由出现的区域变量；关键的技巧在于，`regions_of` 作用于类型变量时只是保持抽象，直到该类型变量实例化。直观上，函数参数的效应不再靠效应变量传播，而是靠 `regions_of` 运算符传播。回到 §3.5 中的 map 例子，我们得到 map 的如下 Cyclone 类型：

$ forall alpha, beta . (alpha -> beta) times (alpha "list", rho) -> ef({rho, rho'} union "regions_of"(alpha -> beta), (beta "list", rho')) $

出于实际的原因，Cyclone 设计的一个主要方面，是让 C 程序员能够方便地编写 Cyclone 应用程序，并把遗留的 C 代码移植到 Cyclone。特别地，要求程序员写出本章所见的那种区域注解是根本行不通的。Cyclone 的解决办法，是把区域注解的推断与在许多情形下都适用的默认值结合起来。

Cyclone 起初是一个生成有类型汇编语言（见第 4 章）的编译器，因此可以看作实现携带证明的代码（见第 5 章）的一种方式。Cyclone 的区域方面由 Grossman 等（2002）描述；系统概览由 Jim 等（2002）给出。

=== 其他系统

ML Kit 和 Cyclone 都是成熟的系统。文献中还描述了若干研究原型，用来展示基于区域的内存管理的各种原则。

一种趋势是把 Tofte 和 Talpin 的系统（及其精神）改编到其他语言上。Christiansen 和 Velschow（1998）描述了 RegJava，它是 Java 的一个简单的、带区域注解的核心子集，并附有一个实现。Makholm 和 Sagonas（2002）基于 Henglein、Makholm 和 Niss（2001），为一个 Prolog 编译器扩展了基于区域的内存管理和区域推断。

另一种趋势是改变“区域应当按照栈式纪律分配和释放”这一基本假设。在这个方向上，本章作者为 Henglein 等（2001）的系统构造了一个原型实现，针对的是一个带函数指针（但没有包含自由变量的词法闭包）的小型函数式语言。Cyclone 也可以看作能力演算（Walker、Crary 和 Morrisett，2000）中某些思想的实际实现。

最后，基于区域但没有区域类型来保证内存安全的内存管理，有着悠久的历史。其基本思想是靠批量分配和释放来提高效率，这当然很自然。使用类似区域的抽象来管理内存的系统，最早可以追溯到 1967 年（Ross，1967；Schwartz，1975；Hanson，1990）。与这些专用的区域抽象不同，GNU C 库向应用程序员提供了一种称为 obstack 的抽象（GNU，2001）。

同属这一路线的还有 Gay 和 Aiken 的 RC 编译器（2001），它把带区域注解的 C 程序翻译为普通的 C 程序，并用库来支持区域。在运行时，每个区域都配有一个引用计数，记录指向该区域中对象的（外部）引用的数目。这样，如果试图删除引用计数非零的区域，删除操作就能报告出来。编译器可以利用类型系统去掉一部分引用计数操作，但它并不像本章讨论的类型系统那样保证内存安全。
