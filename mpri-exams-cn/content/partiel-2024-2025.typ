#import "../exam.typ": *

#let tt(x) = raw(x)
#let rd = sym.arrow.r.squiggly
#let rds = $attach(rd, tr: *)$
#let S(v, t) = $S(#v : #t)$
#let tr = $attach(tack, br: r)$
#let eqv = math.class("relation", sym.tilde.equiv)
#let sub(x, v) = $[#x := #v]$
#let ppf(body) = block(width: 100%, above: 0.6em, below: 0.6em, {
  set par(first-line-indent: 0pt)
  emph[证明。]
  h(0.3em)
  body
})

#exam([证明某些参数性结果的一种简单技术],
  kind: [MPRI 2-4 期中考试（2024–2025 学年）],
  intro: [译注　原卷没有给出考试信息，此处按文件名标出学年。原卷是一篇以论文导读形式写成的题目，问题后附有证明。])

== 引言

在课程中，我们见过证明类型系统相关结果的语法方法。我们也学习过逻辑关系，这是一种更“语义的”（数学的）方法，用于在存在多态时得到高级的结果，包括关系性质。

在这道考题中，你将研究 Karl Crary#footnote[Karl Crary 是卡内基梅隆大学的程序设计语言（PL）研究者，该校是美国 PL 研究实力很强的团体之一。]在 1999 年发表的一篇研究论文。对于一部分类似逻辑关系的结果，这篇论文给出了一种可以替代逻辑关系的简单证明方法：

#block(inset: (left: 2em))[A Simple Proof Technique for Certain Parametricity Results, Karl Crary, ICFP 1999]

（当然，我们并不期望你了解这篇论文，或者能在考试中读它，所以我们会描述它，并以自成一体的方式表述我们的问题。）

=== 背景

Karl Crary 当时在研究一种_有类型汇编语言_，这是一种表示机器指令的低级语言，但带有一个强大而精确的类型系统。在他的语言中，${tt("r1") : tau}$ 是这样一段代码的地址的类型：只要机器寄存器 `r1` 存放一个类型为 $tau$ 的值，这段代码就能正确执行。

汇编程序用某种 continuation-passing style 写成：调用一个函数时，需要在一个特定的寄存器 `ra` 中给它提供一个_返回地址_，函数通过_跳转_到这个返回地址来“返回”。例如，一个期望整数并返回布尔值的函数可以表示为类型为 ${tt("r1") : tt("int"), tt("ra") : {tt("r1") : tt("bool")}}$ 的代码地址：调用者必须在寄存器 `r1` 中提供一个类型为 `int` 的值，并在寄存器 `ra` 中提供一个返回地址；这个返回地址本身也是代码地址，执行它时 `r1` 中会有一个类型为 `bool` 的值。

现在考虑一个类型为
$ forall rho, {tt("r1") : tau_1, tt("sp") : rho, tt("ra") : {tt("r1") : tau_2, tt("sp") : rho}} $
的函数 `f`。这个函数期望 `r1` 中有一个类型为 $tau_1$ 的参数，并带着 `r1` 中一个类型为 $tau_2$ 的参数跳转到它的返回地址 `ra`。它还期望 `sp`（栈指针）寄存器中有一个类型为 $rho$ 的“输入值”，并向 `ra` 处的返回代码提供一个“输出值” $tt("sp") : rho$。Karl Crary 注意到：
+ `f` 的类型表明，`sp` 的输出值与 `sp` 的输入值类型相同，都是 $rho$。但如果 `f` 真的对 $rho$ 是多态的，那么输出值实际上应当与输入值*相同*：没有其他方法构造类型为 $rho$ 的值。
+ 要形式地证明这一点，标准做法会是为这个有类型汇编语言定义一个逻辑关系，并证明基本引理。但这个语言比 System F 大得多：可能有几十条汇编指令、不终止、可变状态等等。在 1998 年，还没有人为如此复杂的语言定义出一个（带步数索引的）逻辑关系。#footnote[为有类型汇编语言定义带步数索引的逻辑关系以证明参数性，是后来在“Semantic foundations for typed assembly languages”（Ahmed, Appel, Richards, Swadi, Tan and Wang, 2010）中完成的。]

Karl Crary 没有尝试为这个可怕的语言用逻辑关系证明参数性结果，而是提出了一个巧妙的技巧：在类型系统的语法中引入更多的类型，来表示某些有限的语义信息，然后只需把多态类型实例化为这些额外的类型，就能推出一些参数性结果。

=== 技巧

Karl Crary 提议用*单例类型*（singleton type）扩展类型系统。单例类型 $S(v : tau)$ 是所有与 $v$ 等价的、类型为 $tau$ 的值的类型。例如，我们有 $3 : tt("int")$，也有 $3 : S(3 : tt("int"))$，但 $2$ 不具有类型 $S(3 : tt("int"))$。

技巧是把这些单例类型用作证明参数性引理的中间步骤。例如，考虑一个多态函数 $f : forall alpha. alpha -> alpha$。我们希望证明：对任意闭值 $v : tau$，函数应用 $f space [tau] space v$ 等价于 $v$。非形式地，证明如下：

#block(inset: (left: 2em))[
  $f space [tau] space v$ \
  #h(3em) 除类型标注（它们不影响计算）外，与以下项相同： \
  $f space [S(v : tau)] space v$ \
  #h(3em) 它具有类型 $S(v : tau)$，因此等价于 \
  $v$
]

在这道考题中，我们将把这个粗略的论证变成一个精确的形式论证。

== System F 与增广的 System F

我们引入 System F 的通常规则，并加上单例类型 $S(v : tau)$ 的引入形式。System F 的项将_不带_类型标注书写，类型标注可以从定型推导中重建。
#grid(columns: 2, column-gutter: 2em,
  $
    "类型" quad & tau ::= alpha | tau_1 -> tau_2 | forall alpha. tau | S(v : tau) \
    "项" quad & t, u ::= x | lambda x. t | t space u \
    "（开）值" quad & v, w ::= x | lambda x. t
  $,
  $
    "求值上下文" quad & E ::= square | E space u | t space E \
    "类型环境" quad & Gamma ::= emptyset | Gamma, alpha | Gamma, x : tau \
    "只含类型的类型环境" quad & Delta ::= emptyset | Delta, alpha
  $)
#rules(
  rule(name: "Lam", $Gamma, x : tau tack t : tau'$, $Gamma tack lambda x. t : tau -> tau'$),
  rule(name: "App", $Gamma tack t : tau -> tau'$, $Gamma tack u : tau$, $Gamma tack t space u : tau'$),
  rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
)
#rules(
  rule(name: "Forall", $Gamma, alpha tack t : tau$, $Gamma tack t : forall alpha. tau$),
  rule(name: "Instance", $Gamma tack t : forall alpha. tau$, $Gamma tack t : tau sub(alpha, tau')$),
  rule(name: "Singleton", $Gamma tack v : tau$, $Gamma tack v : S(v : tau)$),
)
#rules(
  $(lambda x. t) space v rd t sub(x, v)$,
  rule($t rd t'$, $E[t] rd E[t']$),
)
注意，规则 #rule-name("Instance") 的前提是 $t : forall alpha. tau$，而结论是 $t : tau sub(alpha, tau')$，而不是 $t space [tau'] : tau sub(alpha, tau')$。事实上，项是完全无类型的。我们把这种使用无类型项的表述称为 _Curry 风格_或_外在类型_（extrinsically-typed）的系统，而把另一种使用带类型项的表述称为 _Church 风格_或_内在类型_（intrinsically-typed）的系统。#footnote[以有影响的数学家 Haskell Curry（1900–1982）和 Alonzo Church（1903–1995）命名。]两种系统中的定型推导之间存在一一对应，所以既无所得也无所失。

如果你愿意，仍然可以在项中写 $t space [tau']$ 作为类型标注。有时这能提高可读性。

上面描述的类型系统是“带单例类型的 System F”：我们为单例类型 $S(v : tau)$ 加入了规则 #rule-name("Singleton")，它只能应用于值 $v$ 本身。注意 $v$ 可以是变量。

我们将_承认_以下引理，它们的证明很繁琐。（一般而言，本题中的引理和定理都直接承认，你只需完成各个问题。）

*引理 2.1（归约中的值代换）*　若 $t rd u$，则 $t sub(x, v) rd u sub(x, v)$。

*引理 2.2（类型代换）*　若 $Gamma, alpha tack t : tau'$，则 $Gamma tack t : tau' sub(alpha, tau)$。

*引理 2.3（值代换）*　若 $Gamma, x : tau tack t : tau'$ 且 $Gamma tack u : tau$，则 $Gamma tack t sub(x, u) : tau' sub(x, u)$。

注意，单例类型 $S(v : tau)$ 中有项（值）出现在类型里，所以在引理 2.3（值代换）中，我们也必须在结果类型 $tau'$ 中代换 $sub(x, u)$。

作为这些结果的一个标准推论，我们有主体归约：

*定理 2.4（主体归约）*　若 $Gamma tack t : tau$ 且 $t rd t'$，则 $Gamma tack t' : tau$。

#question[
  写出判断 $emptyset tack lambda x. x : forall alpha. alpha -> alpha$ 的一个闭推导。
]

=== 关于闭值的推理

在这一（小）节中，我们证明一些关于形如 $emptyset tack v : tau$ 的推导，_即_针对闭值（没有自由变量）的定型推导的结果。

Curry 风格表述的一个难处是，对定型推导做反演来推理变得更难了。在 Church 风格的表述中，如果你看到一个形如 $emptyset tack v : tau_1 -> tau_2$ 的推导，那么你可以很容易地推出 $v$ 必定形如 $lambda x. u$——#rule-name("Lam") 是这个类型的闭值唯一适用的定型规则。但在 Curry 风格的系统中情况并非如此，推导的根_总是_可以是规则 #rule-name("Instance")。

为了严格地推理形如 $emptyset tack v : tau$ 的推导，我们将引入一个_受限的_值判断 $Delta tr v : tau$，它不允许规则 #rule-name("Instance") 紧接在规则 #rule-name("Forall") 之下出现。
#rules(
  rule(name: "R-Lam", $Delta, x : tau tack t : tau'$, $Delta tr lambda x. t : tau -> tau'$),
  rule(name: "R-Singleton", $Delta tack v : tau$, $Delta tr v : S(v : tau)$),
  rule(name: "R-Forall", $Delta, alpha tr v : tau$, $Delta tr v : forall alpha. tau$),
)
受限系统使用完整系统规则的一个严格子集，所以显然若 $Delta tr v : tau$，则 $Delta tack v : tau$ 也成立。注意，我们只使用只含类型变量 $alpha$、不含项变量 $x : tau$ 的上下文 $Delta$。事实上，我们的（开）值文法包含项变量 $x$，所以在一般的上下文中，为完整起见我们需要一条变量规则。

下面是一个重要结果的例子，它对于（受限的）推导 $emptyset tr v : tau$ 很容易证明，而对于（不受限的）推导 $emptyset tack v : tau$ 要难证明得多。

#question(name: "典范单例形式——受限版")[
  证明：若 $emptyset tr v : S(v' : tau)$，则 $v = v'$。

  #ppf[由反演：在形如 $S(v' : tau)$ 的目标上唯一适用的受限规则是 #rule-name("R-Singleton")，所以我们有 $v = v'$。]
]

*引理 2.1.5（受限的类型代换）*　若 $Delta, alpha tr v : tau'$，则 $Delta tr v : tau' sub(alpha, tau)$。

#question(name: "受限的实例化")[
  证明：若 $Delta tr v : forall alpha. tau$ 可推导，则 $Delta tr v : tau sub(alpha, tau')$ 也可推导。

  #ppf[判断 $Delta tr v : forall alpha. tau$ 的推导的根必定是如下规则：
    #rules(rule($Delta, alpha tr v : tau$, $Delta tr v : forall alpha. tau$))
    所以我们有 $Delta, alpha tr v : tau$，于是由引理 2.1.5（受限的类型代换），我们有 $Delta tr v : tau sub(alpha, tau')$。]
]

#question(name: "去除限制")[
  证明：若 $Delta tack v : tau$ 成立，则 $Delta tr v : tau$ 成立。

  #ppf[对定型推导进行归纳。对规则 #rule-name("Lam") 和 #rule-name("Singleton") 的情形是直接的。规则 #rule-name("Var") 不可能出现，因为 $Delta$ 不含项变量；规则 #rule-name("App") 也不可能出现，因为我们面对的是一个值 $v$ 而不是任意的项。只剩下规则 #rule-name("Forall") 和 #rule-name("Instance")：
    #rules(
      rule($Delta, alpha tack v : tau$, $Delta tack v : forall alpha. tau$),
      rule($Delta tack v : forall alpha. tau$, $Delta tack v : tau sub(alpha, tau')$),
    )
    对于 #rule-name("Forall")，我们用归纳假设推出 $Delta, alpha tr v : tau$，再应用 #rule-name("R-Forall") 得出结论。对于 #rule-name("Instance")，我们用归纳假设推出 $Delta tr v : forall alpha. tau$，然后用问题 3（受限的实例化）推出 $Delta tr v : tau sub(alpha, tau')$。]
]

*推论 2.1.6（受限的反演）*　若判断 $Delta tack v : tau$ 可证，则它有一个根不是规则 #rule-name("Instance") 的推导。

#question(name: "典范单例形式")[
  证明：若 $emptyset tack v : S(v' : tau)$，则 $v = v'$。

  #ppf[证明这个结果有两种稍有不同的方法。
    + 我们可以把问题 2（典范单例形式——受限版）当作引理使用。这需要一个（受限的）推导 $emptyset tr v : S(v' : tau)$，我们由假设通过问题 4（去除限制）得到它。
    + 我们可以借助推论 2.1.6（受限的反演）通过反演直接证明，这更接近于本文其余部分中这类结果的证明方式。形如 $emptyset tack v : S(v' : tau)$ 的判断的根上的规则不可能是 #rule-name("Var") 或 #rule-name("App")（它们不能用于闭值），不可能是 #rule-name("Lam") 或 #rule-name("Forall")（它们产生不相容的类型），由推论 2.1.6（受限的反演）也不可能是 #rule-name("Instance")，因此它必定是 #rule-name("Singleton")，结果是直接的。]
]

== 你的第一批语法参数性结果

#question(name: "恒等")[
  证明：若 $emptyset tack f : forall alpha. alpha -> alpha$、$emptyset tack v : tau$ 且 $f space v rds v'$，则 $v' = v$。

  #ppf[把 $f : forall alpha. alpha -> alpha$ 在类型 $alpha := tau$ 上实例化，我们有 $f : tau -> tau$，我们还有 $emptyset tack v : tau$，所以我们有 $emptyset tack f space v : tau$。把它在 $alpha := S(v : tau)$ 上实例化，我们有 $emptyset tack f : S(v : tau) -> S(v : tau)$，并且我们还有 $emptyset tack v : S(v : tau)$，所以我们有 $emptyset tack f space v : S(v : tau)$。由主体归约，我们有 $emptyset tack v' : S(v : tau)$。因此，由问题 5（典范单例形式），我们有 $v' = v$。]
]

#question(name: "交换")[
  在这一题中，假定我们加入了积类型 $tau_1 times tau_2$，以及项 $(t_1, t_2)$、值 $(v_1, v_2)$、求值上下文 $(E, t)$ 和 $(t, E)$，以及积的通常的定型规则。

  证明：若 $emptyset tack f : forall alpha beta. alpha times beta -> beta times alpha$、$emptyset tack v_1 : tau_1$、$emptyset tack v_2 : tau_2$ 且 $f space (v_1, v_2) rds v'$，则 $v' = (v_2, v_1)$。

  #ppf[我们首先指出积类型的一个典范性结果：若 $emptyset tack v : tau_1 times tau_2$，则 $v = v_1 times v_2$#footnote[译注　原文如此，应为 $v = (v_1, v_2)$。]，其中 $v_1, v_2$ 满足 $emptyset tack v_1 : tau_1$ 和 $emptyset tack v_2 : tau_2$。

    在类型 $alpha := S(v_1 : tau_1)$ 和 $beta := S(v_2 : tau_2)$ 上实例化 $f$，我们有 $emptyset tack f space (v_1, v_2) : S(v_2 : tau_2) times S(v_1 : tau_1)$。由积类型的典范性，$v'$ 必定形如 $(v'_2, v'_1)$，其中 $v'_2 : S(v_2 : tau_2)$ 且 $v'_1 : S(v_1 : tau_1)$。由问题 5（典范单例形式），我们有 $v'_1 = v_1$ 和 $v'_2 = v_2$，所以 $v' = (v_2, v_1)$。]
]

=== 多重结果

仅有单例类型，我们无法证明类型为 $forall alpha. alpha -> alpha -> alpha$ 的闭函数必定返回它的第一个或第二个参数。Karl Crary 提议进一步用*并类型*（union type）$tau_1 or tau_2$ 扩展他的系统：
#rules(
  rule(name: "Union1", $Gamma tack t : tau_1$, $Gamma tack t : tau_1 or tau_2$),
  rule(name: "Union2", $Gamma tack t : tau_2$, $Gamma tack t : tau_1 or tau_2$),
)
注：有了这些新的定型规则，推论 2.1.6（受限的反演）的结果仍然成立。如果我们用并的定型规则扩展受限系统，重新证明它是容易的。我们建议直接承认这个稍加扩展的结果。

#question(name: "典范并形式")[
  按照问题 5（典范单例形式）的精神，为并类型陈述并证明一个典范性结果。

  #ppf[我们证明：若 $emptyset tack v : tau_1 or tau_2$，则对某个 $i in {1, 2}$，我们有 $emptyset tack v : tau_i$。

    通过对值的定型推导做反演，证明是直接的：在空上下文中只能使用并类型的引入规则，所有其他的引入规则要么用于非值项、要么用于非闭项，要么产生不相容的类型。]
]

要检验你的命题是否合理：它必须能让你形式地证明下面的结论。

#question(name: "布尔")[
  证明：若 $emptyset tack f : forall alpha. alpha -> alpha -> alpha$、$emptyset tack v_1 : tau$、$emptyset tack v_2 : tau$ 且 $f space v_1 space v_2 rds v'$，则 $v' = v_1$ 或 $v' = v_2$。

  #ppf[我们在类型 $alpha := S(v_1 : tau) or S(v_2 : tau)$ 上实例化 $f$；由主体归约，我们有 $emptyset tack v' : S(v_1 : tau) or S(v_2 : tau)$。由问题 8（典范并形式），再由问题 5（典范单例形式），我们得出 $v' = v_1$ 或 $v' = v_2$。]
]

=== 结论

就这些！在他的研究论文的其余部分，Karl Crary#footnote[译注　原卷此处和下文一处都误作 Carl Krary。] 接着应用同样的技术来证明关于他的有类型汇编语言的结果。我们不会让你在这里研究有类型汇编语言，而是用作业余下的部分，在 System F 上进一步探讨这种方法的其他方面。

== 上下文中的自由定理

到目前为止，你建立的参数性结果都只在空上下文中表述。让我们试着为开项建立相应的结果。（我们仍然使用单例类型和并类型。）

#question(name: "开等价")[
  在开项上定义一个等价关系（$Gamma tack t eqv u$），并证明：
  + 若 $v, v'$ 是闭值（没有自由的项变量或类型变量），则 $emptyset tack v eqv v'$ 等价于 $v = v'$。
  + 若我们有 $Gamma tack t : forall alpha. alpha -> alpha$、$Gamma tack v : tau$ 以及 $t space v rds v'$，则我们有 $Gamma tack t space v eqv v$。

  #ppf[我们用 $gamma$ 表示从类型变量到闭类型、从值变量到闭值的代换。若 $gamma$ 是定义在 $Gamma$ 的类型变量和项变量上的代换，并且满足
    $ forall (x : tau) in Gamma, quad emptyset tack gamma(x) : tau[gamma] $
    就记作 $gamma in sem(Gamma)$。我们如下定义 $Gamma tack t eqv u$：
    $ forall gamma in sem(Gamma), exists v_t v_u, quad t[gamma] rds v_t and u[gamma] rds v_u and v_t = v_u $
    我们检查预期的性质成立：
    + 若 $v, v'$ 是闭的，则对任意 $gamma in sem(emptyset)$，$v[gamma] = v$ 且 $v'[gamma] = v'$（$sem(emptyset)$ 中恰好有一个代换：空代换）。特别地，$v[gamma] = v'[gamma]$ 当且仅当 $v = v'$。
    + 若我们有 $Gamma tack t : forall alpha. alpha -> alpha$ 和 $Gamma tack v : tau$，我们必须证明 $Gamma tack t space v eqv v$，即对 $gamma in sem(Gamma)$，我们必须证明 $t[gamma] space v[gamma] rds v[gamma]$。由代换，我们有 $emptyset tack t[gamma] : forall alpha. alpha -> alpha$，以及 $t[gamma] space v[gamma] rds v'[gamma]$ 和 $emptyset tack v[gamma] : tau[gamma]$。我们可以应用问题 6（恒等）的结果，得出 $v'[gamma] = v[gamma]$。]
]

注：当 $t$、$v$ 是开项时，假设 $t space v rds v'$ 是相当强的限制。例如，若上下文是 $x : forall alpha. alpha -> alpha$，则对于 $t := x$，这个结果无法使用，因为 $x space v$ 不归约到一个值。我们将在下一节去掉这个限制，得到一个严格更强的命题（不带这个假设）。

== 扩展正规化证明

到目前为止，我们所有的参数性结果都带有一个形如 $t rds v'$ 的条件：我们只能对_假定_会归约到值的项证明结论。在 Karl Crary 的工作中，这个额外的条件是自然的，因为他想应用这项技术的现实系统（一种有类型汇编语言）*不*终止；在一个不终止的系统中，$f : forall alpha. alpha -> alpha$ 不一定是恒等函数，它也可能不终止，所以参数性定理更弱。

但我们知道 System F 是终止的，所以应当能够简单地陈述：若 $Gamma tack t : forall alpha. alpha -> alpha$ 且 $Gamma tack v : tau$，则 $Gamma tack t space v eqv v$。可惜我们手里的已经不_完全_是 System F 了：我们加入了单例类型 $S(v : tau)$ 和并类型 $tau_1 or tau_2$。我们需要证明扩展后的系统仍然是正规化的。

=== 通过擦除证明正规化

第一种方法是擦除新的类型构造子，回到标准的 System F 类型。这对单例类型行得通，但对并类型行不通。在这一小节中，我们暂时忘记并类型。

*定义 5.1.7（类型的擦除）*　我们在类型和上下文上如下定义擦除操作 $floor(tau)$：
#grid(columns: 2, column-gutter: 4em,
  $
    floor(alpha) & := alpha \
    floor(tau_1 -> tau_2) & := floor(tau_1) -> floor(tau_2) \
    floor(forall alpha. tau) & := forall alpha. floor(tau) \
    floor(S(v : tau)) & := floor(tau)
  $,
  $
    floor(emptyset) & := emptyset \
    floor((Gamma, alpha)) & := floor(Gamma), alpha \
    floor((Gamma, x : tau)) & := floor(Gamma), x : floor(tau)
  $)

*引理 5.1.8*　$floor(tau sub(alpha, tau')) = floor(tau) sub(alpha, floor(tau'))$。

#question(name: "项的擦除")[
  证明：若 $Gamma tack t : tau$，则我们有 $floor(Gamma) tack t : floor(tau)$。

  #ppf[对定型推导进行归纳。
    #let er(r) = $lr(floor.l #r floor.r)$
    #align(center, grid(columns: 3, column-gutter: 1em, row-gutter: 1em, align: horizon,
      er(rule($(x : tau) in Gamma$, $Gamma tack x : tau$)), $:=$, rule($(x : floor(tau)) in floor(Gamma)$, $floor(Gamma) tack x : floor(tau)$),
      er(rule($Gamma, x : tau tack t : tau'$, $Gamma tack lambda x. t : tau -> tau'$)), $:=$, rule($floor(Gamma), x : floor(tau) tack t : floor(tau')$, $floor(Gamma) tack lambda x. t : floor(tau) -> floor(tau')$),
      er(rule($Gamma tack t : tau -> tau'$, $Gamma tack u : tau$, $Gamma tack t space u : tau'$)), $:=$, rule($floor(Gamma) tack t : floor(tau) -> floor(tau')$, $floor(Gamma) tack u : floor(tau)$, $floor(Gamma) tack t space u : floor(tau')$),
      er(rule($Gamma, alpha tack t : tau$, $Gamma tack t : forall alpha. tau$)), $:=$, rule($floor(Gamma), alpha tack t : floor(tau)$, $floor(Gamma) tack t : forall alpha. floor(tau)$),
      er(rule($Gamma tack t : forall alpha. tau$, $Gamma tack t : tau sub(alpha, tau')$)), $:=$, rule($floor(Gamma) tack t : forall alpha. floor(tau)$, $floor(Gamma) tack t : floor(tau) sub(alpha, floor(tau'))$),
      er(rule($Gamma tack v : tau$, $Gamma tack v : S(tau : v)$)), $:=$, $floor(Gamma) tack v : floor(tau)$,
    ))
    #footnote[译注　最后一行左侧的 $S(tau : v)$ 原文如此，应为 $S(v : tau)$。]]
]

#question(name: "不带并类型的正规化")[
  推出带单例类型（但不带并类型）的 System F 是正规化的。

  #ppf[若在带单例类型（不带并类型）的 System F 中 $Gamma tack t : tau$，则在标准的 System F 中 $floor(Gamma) tack t : floor(tau)$，所以 $t$ 是正规化的。]
]

=== 通过逻辑关系证明正规化

我们引入单例类型和并类型，是为了不引入逻辑关系就得到参数性结果。但如果我们想要真正好的、不带额外假设的参数性结果，就需要证明正规化，而这样做的最简单的方法又是通过逻辑关系。

我们回顾一下我们为 System F 使用过的一元逻辑关系的一个定义：
$
    sem(alpha)_V (eta) & := eta(alpha) \
    sem(tau_1 -> tau_2)_V (eta) & := {lambda x. t | forall v in sem(tau_1)_V (eta), space ((lambda x. t) space v) in sem(tau_2)_E (eta)} \
    sem(forall alpha. tau)_V (eta) & := {v | forall tau', forall P subset "Values"(tau'), v in sem(tau)_V (eta, alpha |-> P)} \
    sem(tau)_E (eta) & := {t | t rds v and v in sem(tau)_V (eta)} \
    sem(Gamma tack tau) & := {t | forall gamma in sem(Gamma), space t[gamma] in sem(tau[gamma])_E (emptyset)}
$

*定理 5.2.9（System F 的基本引理）*　若在 System F（不带单例类型和并类型）中 $Gamma tack t : tau$，则 $t in sem(Gamma tack tau)$。

基本引理是通过证明 System F 的每条定型规则在逻辑关系中都是可容许的来证明的：如果它的前提在关系中，那么它的结论也在关系中：
$
  (t in sem(Gamma, x : tau tack tau')) ==> (lambda x. t) in sem(Gamma tack tau -> tau') #h(3em) t in sem(Gamma, alpha tack tau) ==> t in sem(Gamma tack forall alpha. tau) \
  t in sem(Gamma tack tau -> tau') and u in sem(Gamma tack tau) ==> (t space u) in sem(Gamma tack tau') #h(3em) t in sem(Gamma tack forall alpha. tau) ==> t in sem(Gamma tack tau sub(alpha, tau'))
$
有趣的是，这些可容许性引理在类型系统的温和扩展下仍然正确；它们的证明在扩展了单例类型和并类型的 System F 中原样适用。

为了在有单例类型和并类型时建立基本引理，从而证明其正规化，只需回答下面最后一个问题。

#question[
  为 $sem(S(v : tau))_V (eta)$ 和 $sem(tau_1 or tau_2)_V (eta)$ 给出定义，并证明它们的定型规则的可容许性引理：
  $
    v in sem(Gamma tack tau) & ==> v in sem(Gamma tack S(v : tau)) \
    t in sem(Gamma tack tau_1) & ==> t in sem(Gamma tack tau_1 or tau_2)
  $
  （上面关于 $tau_1 or tau_2$ 的引理来自 #rule-name("Union1")，#rule-name("Union2") 有另一个引理——但如果你对 $sem(tau_1 or tau_2)$ 的定义是对称的，我们只要求证明 $tau_1$ 的情形。）

  #ppf[
    $
      sem(S(v : tau))_V (eta) & := {v} \
      sem(tau_1 or tau_2)_V (eta) & := sem(tau_1)_V (eta) union sem(tau_2)_V (eta)
    $
    $S(v : tau)$ 的可容许性引理：
    $ v in sem(Gamma tack tau) ==> v in sem(Gamma tack S(v : tau)) $
    设 $gamma in sem(Gamma)$。我们需要证明 $v[gamma] in sem(S(v : tau)[gamma])_E (emptyset)$。这由如下计算立即得出：
    $
      & sem(S(v : tau)[gamma])_E (emptyset) \
      = & sem(S(v[gamma] : tau[gamma]))_E (emptyset) \
      supset.eq & sem(S(v[gamma] : tau[gamma]))_V (emptyset) \
      = & {v[gamma]}
    $
    $tau_1 or tau_2$ 的可容许性引理：
    $ t in sem(Gamma tack tau_1) ==> t in sem(Gamma tack tau_1 or tau_2) $
    设 $gamma in sem(Gamma)$。由假设 $t[gamma] in sem(tau_1[gamma])_E (emptyset)$，我们需要证明 $t[gamma] in sem(tau_1[gamma] or tau_2[gamma])_E (emptyset)$。由假设，我们有 $t[gamma] rds v in sem(tau_1[gamma])_V (emptyset)$，所以特别地我们有
    $
      v & in sem(tau_1[gamma])_V (emptyset) union sem(tau_2[gamma])_V (emptyset) \
      & = sem(tau_1[gamma] or tau_2[gamma])_V (emptyset)
    $
    这就证明了我们的目标 $t[gamma] in sem(tau_1[gamma] or tau_2[gamma])_E (emptyset)$。
  ]
]

#let tl(x) = $overline(#x)$
#let tg = math.sans("tt")
#let ign = math.mono("ignore")
#let tunit = math.mono("unit")
#let dn = math.class("relation", sym.arrow.b.dashed)

#question(name: "带并类型的正规化")[
  _警告：_难题。

  我们说过，第 5.1 节中通过擦除的正规化证明很难扩展到并类型 $tau_1 or tau_2$。你能真的做到吗，即把这种方法扩展到并类型？你可以按如下步骤进行：
  + 给出擦除 $floor(tau_1 or tau_2)$ 的一个定义。
  + 给出问题 11（项的擦除）的一个变体并证明它。
  + 由此证明正规化。

  #ppf[
    并类型的困难在于决定如何擦除 $tau_1 or tau_2$。例如，如果我们决定定义 $floor(tau_1 or tau_2) := floor(tau_1)$，那么擦除在由前提 $t : tau_1$ 引入 $t : tau_1 or tau_2$ 的定型推导中会工作良好，但当前提是 $t : tau_2$ 时，它会破坏良类型性。

    我们转而把 $tau_1 or tau_2$ 擦除为一个单位类型，严格地说是 $forall alpha. alpha -> alpha$。有了这个翻译，当 $Gamma tack t : tau$ 成立时，并不再有 $floor(Gamma) tack t : floor(tau)$，因为 $t : tau_1 or tau_2$ 并不蕴涵 $t : forall alpha. alpha -> alpha$。我们必须把 $t$ 变换为一个稍有不同的项 $t'$，它满足 $floor(Gamma) tack t' : floor(tau)$。我们希望证明：若 $t$ 发散，则 $t'$ 发散，从而由 $t'$ 的正规化得到我们的正规化结果。因此，定义 $t'$ 时必须小心。特别地，如果在 $t$ 中我们把子项 $u : tau_1 or tau_2$ 简单地替换为 $lambda x. x$（类型为 $floor(tau_1 or tau_2)$），那么这个翻译可能擦除不终止的子项 $u$，我们就无法证明发散性得以保持。

    *定义 $floor(tau_1 or tau_2)$*

    我们定义以下常量：
    $
      tunit & := forall alpha. alpha -> alpha \
      tg : tunit & := lambda x. x \
      ign : forall beta. beta -> tunit & := lambda y. tg
    $
    我们把定义 5.1.7（类型的擦除）中类型的擦除 $floor(tau)$ 扩展到并类型：
    $ floor(tau_1 or tau_2) := tunit $

    *把项的擦除扩展为一个关系*

    我们定义一个擦除_判断_ $(Gamma tack t dn tl(t) : tau)$，来刻画项 $Gamma tack t : tau$ 与其擦除 $floor(Gamma) tack tl(t) : floor(tau)$ 之间的关系。（这里 $tl(t)$ 只是表示一个项的元变量的记号，与 $t_1$ 或 $t'$ 一样。）
    #rules(
      rule(name: "Era-Var", $(x : tau) in Gamma$, $Gamma tack x dn x : tau$),
      rule(name: "Era-Lam", $Gamma, x : tau tack t dn tl(t) : tau'$, $Gamma tack lambda x. t dn lambda x. tl(t) : tau -> tau'$),
      rule(name: "Era-App", $Gamma tack t dn tl(t) : tau -> tau'$, $Gamma tack u dn tl(u) : tau$, $Gamma tack t space u dn tl(t) space tl(u) : tau'$),
    )
    #rules(
      rule(name: "Era-Forall", $Gamma, alpha tack t dn tl(t) : tau$, $Gamma tack t dn tl(t) : forall alpha. tau$),
      rule(name: "Era-Instance", $Gamma tack t dn tl(t) : forall alpha. tau$, $Gamma tack t dn tl(t) : tau sub(alpha, tau')$),
    )
    #rules(
      rule(name: "Era-Singleton", $Gamma tack v dn tl(u) : tau$, $Gamma tack v dn tl(u) : S(v : tau)$),
      rule(name: "Era-Union", $Gamma tack t dn tl(t) : tau_i$, $i in {1, 2}$, $Gamma tack t dn ign space tl(t) : tau_1 or tau_2$),
    )
    显然 $Gamma tack t dn tl(t) : tau$ 蕴涵 $Gamma tack t : tau$，并且很容易逐一检查它蕴涵 $floor(Gamma) tack tl(t) : floor(tau)$。后一蕴涵中最有意思的情形如下：
    #align(center, grid(columns: 3, column-gutter: 1em, row-gutter: 1em, align: horizon,
      rule($(x : tau) in Gamma$, $Gamma tack x dn x : tau$), $==>$, rule($(x : floor(tau)) in floor(Gamma)$, $floor(Gamma) tack x : floor(tau)$),
      rule($Gamma tack v dn tl(u) : tau$, $Gamma tack v dn tl(u) : S(v : tau)$), $==>$, $floor(Gamma) tack tl(u) : floor(tau)$,
      rule($Gamma tack t dn tl(t) : tau_i$, $i in {1, 2}$, $Gamma tack t dn ign space tl(t) : tau_1 or tau_2$), $==>$, rule($floor(Gamma) tack tl(t) : floor(tau_i)$, $i in {1, 2}$, $floor(Gamma) tack ign space tl(t) : tunit = floor(tau_1 or tau_2)$),
    ))
    #footnote[译注　原卷这三条蕴涵右侧的后两条写作 $Gamma tack dn tl(u) : tau$ 和 $floor(Gamma) tack dn tl(t) : floor(tau_i)$（旁注 $i in {1, 2}$ 的右括号误作方括号）、$floor(Gamma) tack dn ign space tl(t) : dots$，多了箭头，括号也不配对。这里删去多余的箭头、补齐括号，并按上下文把第二条写成 $floor(Gamma) tack tl(u) : floor(tau)$。]
    注意，在 #rule-name("Era-Singleton") 的情形中，值 $v$ 与一个项 $tl(u)$ 相关，而 $tl(u)$ _不一定_是值，因为翻译引入了 $ign$ 的应用。这不会破坏所需的性质，因为我们只需在类型 $floor(S(v : tau))$，即 $floor(tau)$ 上为 $tl(u)$ 定型，而不要求 $tl(u)$ 是值。不过，我们可以证明存在一个值 $tl(v)$，使得 $tl(u) rds tl(v)$。这通过对 $Gamma tack v dn tl(u)$ 的推导进行归纳来检查，唯一引入归约的情形是求和的情形：
    #rules(rule($Gamma tack v dn tl(u) : tau_i$, $i in {1, 2}$, $Gamma tack v dn ign space tl(u) : tau_1 or tau_2$))
    由归纳假设，对某个值 $v$，我们有 $tl(u) rds tl(v)$，所以我们有 $ign space tl(u) rds ign space tl(v) rd tunit$。#footnote[译注　原文如此，最后一步的结果应为值 $tg$，而不是类型 $tunit$。]

    *证明正规化*

    最后，我们证明：若 $Gamma tack t_0 dn tl(t)_0 : tau_0$ 且 $t_0 rd t_1$，则我们有 $tl(t)_1$，使得 $tl(t)_0 attach(rd, tr: +) tl(t)_1$（至少一步归约）且 $Gamma tack t_1 dn tl(t)_1$。这就足够了，因为这意味着若 $t_0$ 有无穷归约序列，则 $tl(t)_0$ 有无穷归约序列，但 $tl(t)_0$ 在普通的 System F 中可定型，所以它不可能有无穷归约序列。

    *归结到应用的情形*

    Curry 风格表述中的归约都涉及函数应用。我们希望对应用规则 #rule-name("Era-App") 做反演来推理，但推导实际上可能从其他规则开始，例如 #rule-name("Era-Forall")、#rule-name("Era-Instance")、#rule-name("Era-Singleton") 或 #rule-name("Era-Union")。我们先通过归纳证明：如果上述性质对所有以 #rule-name("Era-App") 开始的 $Gamma tack t_0 dn tl(t)_0$ 的推导成立，那么它在一般情形下也成立。我们必须检查所有本身不是 #rule-name("Era-App")、并且左边可能是应用项 $t space u$ 的规则。
    #rules(rule($Gamma, alpha tack t_0 dn tl(t)_0 : tau$, $Gamma tack t_0 dn tl(t)_0 : forall alpha. tau$))
    由归纳假设，我们有满足 $tl(t)_0 rd tl(t)_1$ 的 $tl(t)_1$，以及 $Gamma, alpha tack t_1 dn tl(t)_1 : tau$。再次应用 #rule-name("Era-Forall") 得到 $Gamma tack t_1 dn tl(t)_1 : forall alpha. tau$，即得结论。
    #rules(rule($Gamma tack t_0 dn tl(t)_0 : forall alpha. tau$, $Gamma tack t_0 dn tl(t)_0 : tau sub(alpha, tau')$))
    推理与上面 #rule-name("Era-Forall") 的情形相同。
    #rules(rule($Gamma tack v dn tl(u) : tau$, $Gamma tack v dn tl(u) : S(v : tau)$))
    这种情形不可能出现在推导的开头，因为我们的假设 $t_0 rd t_1$ 要求一个可归约的项，而 $v$ 不可归约。
    #rules(rule($Gamma tack t_0 dn tl(t)'_0 : tau_i$, $i in {1, 2}$, $Gamma tack t_0 dn ign space tl(t)' : tau_1 or tau_2$))
    #footnote[译注　原文如此。结论中的 $tl(t)'$ 应为 $tl(t)'_0$；下一句中的 $Gamma tack t_1 dn tl(t)_1 : tau_i$ 应为 $Gamma tack t_1 dn tl(t)'_1 : tau_i$。]
    由归纳假设，我们有满足 $tl(t)'_0 rd tl(t)'_1$ 的 $tl(t)'_1$，以及 $Gamma tack t_1 dn tl(t)_1 : tau_i$。我们有 $tl(t)_0 = ign space tl(t)'_0$，可以定义 $tl(t)_1 := ign space tl(t)'_1$，它满足 $tl(t)_0 rd tl(t)_1$，并且应用 #rule-name("Era-Union") 还有 $Gamma tack t_1 dn tl(t)_1 : tau_1 or tau_2$，即得结论。

    *首部归约*

    既然我们已经把范围限制在以应用规则开始的 $Gamma tack t_0 dn tl(t)_0$ 的推导上，我们对 $t_0 rd t_1$ 的推导分情形推理。我们先考虑首部归约的情形，其中 $t_0 = (lambda x. t) space v$：
    #rules(rule($(lambda x. t) space v rd t sub(x, v)$))
    由反演，$Gamma tack t_0 dn tl(t)_0 : tau_0$ 的推导因而必定具有如下形式：
    #rules(rule($Gamma tack lambda x. t dn lambda x. tl(t) : tau -> tau'$, $Gamma tack v dn tl(u) : tau'$, $Gamma tack (lambda x. t) space v dn (lambda x. tl(t)) space tl(u) : tau'$))
    注意，左边是一个值 $v$，但与 $v$ 相关的项 $tl(u)$ 不一定是值。我们在前面证明了，对任意这样的 $tl(u)$，存在一个值 $tl(v)$，使得 $tl(u) rds tl(v)$。

    回到归约 $(lambda x. t) space v rd t sub(x, v)$，我们有：
    $
      & floor(Gamma) tack (lambda x. tl(t)) space tl(u) : tau' \
      rds & (lambda x. tl(t)) space tl(v) \
      rd & tl(t) sub(x, tl(v))
    $
    为了得出所需的目标 $Gamma tack t sub(x, v) dn tl(t) sub(x, tl(v)) : tau$，剩下要检查擦除关系在已擦除项的代换下是稳定的，这可以通过直接的归纳来检查。

    *上下文中的归约*

    这对应于 $t_0 = E_0[t]$ 的情形：
    #rules(rule($t rd t'$, $E_0[t] rd E_0[t']$))
    我们知道 $E_0[t]$ 与某个 $tl(t)_0$ 相关；要得出结论，只需证明这个 $tl(t)_0$ 必定形如 $overline(E_0)[tl(t)]$，其中 $overline(E_0)$ 也是一个求值上下文，而 $tl(t)$ 与 $t$ 相关。（这对应于课上见过的上下文分解引理的一个变体。）对 $E_0$ 进行归纳来证明：
    - 若 $E_0$ 是 $square$，这是直接的。
    - 若 $E_0$ 形如 $E space u$，则（由反演）$Gamma tack E[t] space u dn tl(t)_0 : tau$ 必定具有如下形式
      #rules(rule($Gamma tack E[t] dn t' : tau -> tau'$, $Gamma tack u dn tl(u) : tau$, $Gamma tack E[t] space u dn t' space tl(u) : tau'$))
      对第一个前提应用归纳假设，我们得到 $t'$ 必定是 $overline(E)[tl(t)]$，所以可以取 $E_0 := overline(E) space u$ 得出结论。
    - $E_0$ 是 $t space E$ 的证明类似。
    这一点证明之后，由归纳假设我们有
    $
      & t rd t' and Gamma tack t dn tl(t) : tau' \
      ==> & exists tl(t)', space tl(t) rd tl(t)' and Gamma tack t' dn tl(t)' : tau'
    $
    因此我们有
    $ overline(E)[tl(t)] rd overline(E)[tl(t)'] and Gamma tack E[t'] dn E[tl(t)'] : tau $
    正如所期望的。
  ]
]
