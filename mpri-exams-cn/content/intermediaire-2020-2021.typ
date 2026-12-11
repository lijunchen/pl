#import "../exam.typ": *

#let vs = sym.sigma.alt
#let ovr = math.class("relation", sym.arrow.l.double)
#let rd = sym.arrow.r.squiggly
#let rds = $attach(rd, tr: star)$
#let rdp = $attach(rd, tr: +)$
#let rdl(n) = $attach(rd, t: #text(size: 0.7em, style: "italic", n))$
#let marg = math.sans("arg")
#let mval = math.sans("val")
#let unit = math.sans("unit")
#let dfn = math.class("relation", sym.eq.delta)

#exam([对象演算],
  kind: [MPRI 2-4 第二次期中考试],
  date: [2021/01/06],
  duration: [1 小时 45 分],
  intro: [译注　原卷用法文写成，此处据法文译出。])

我们研究 $vs$ 演算，它可以为面向对象语言的基本构造建模。$vs$ 演算的表达式由如下文法定义：
$ a ::= x | {(ell_i = vs(x) space a_i)^(i in I)} | a.ell | a.ell ovr vs(x) space a $
因此，除了变量 $x$ 之外，还有三种语法构造，分别表示：对象的构造，由其方法的列表给出（$I$ 是一个下标集合，可能为空，通常是从 1 到 $n$ 的整数集合）；对象 $a$ 的方法 $ell$ 的调用；以及对象 $a$ 的方法 $ell$ 的重定义。构造 $vs(x) space a$ 在表达式 $a$ 中绑定变量 $x$（因此表达式在绑定变量的重命名下视为相等）。非形式地说，变量 $x$ 表示对象本身（“self”）。方法除了对象本身之外不接受任何参数。

$vs$ 演算的语义由以下归约规则给出，其中 $j$ 属于 $I$：
$
  {(ell_i = vs(x) space a_i)^(i in I)}.ell_j & rd a_j [x <- {(ell_i = vs(x) space a_i)^(i in I)}] && #h(3em) #rule-name("R-Send") \
  {(ell_i = vs(x) space a_i)^(i in I)}.ell_j ovr vs(x) space a' & rd {(ell_i = vs(x) space a_i)^(i in I without {j}), ell_j = vs(x) space a'} && #h(3em) #rule-name("R-Over") \
  E[a] & rd E[a'] quad "若" a rd a' && #h(3em) #rule-name("R-Context")
$
值 $v$ 和归约上下文定义为：
$
  v & ::= {ell_i = vs(x) space a_i^(i in I)} \
  E & ::= [thin].ell | [thin].ell ovr vs(x) space a
$
为了减轻记号负担，当 $x$ 在 $a$ 中不自由出现时，我们把 $vs(x) space a$ 写作 $a$。我们定义如下表达式：
$
  a_0 & dfn {ell = vs(x) space x.ell}.ell \
  a_1 & dfn {ell_0 = a_0; ell_1 = vs(x) space (x.ell_0 ovr {}).ell_0}.ell_1
$

#question[
  *a)* 给出表达式 $a_0$ 和 $a_1$ 的归约序列。

  *b)* 给出一个卡住的程序的例子。
]

我们为 $vs$ 演算配备一个简单类型系统。类型和类型环境如下：
$
  tau & ::= {ell_i = tau_i^(i in I)} && #h(6em) "类型" \
  Gamma & ::= emptyset | Gamma, x : tau && #h(6em) "环境"
$
注意没有类型变量。因此我们只处理闭类型。

我们把判断 $Gamma tack a : tau$ 定义为满足以下规则的最小关系：
#rules(
  rule(name: "Object", $tau = {(ell_i : tau_i)^(i in I)}$, $forall i in I quad Gamma, x : tau tack a_i : tau_i$, $Gamma tack {(ell_i = vs(x) space a_i)^(i in I)} : tau$),
  rule(name: "Send", $Gamma tack a : {(ell_i : tau_i)^(i in I)}$, $j in I$, $Gamma tack a.ell_j : tau_j$),
)
#rules(
  rule(name: "Over", $tau = {(ell_i : tau_i)^(i in I)}$, $Gamma tack a : tau$, $Gamma, x : tau tack a' : tau_j$, $j in I$, $Gamma tack a.ell_j ovr vs(x) space a' : tau$),
  rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
)

#question[
  *a)* 举一个不是良类型的表达式的例子（不必论证）。

  *b)* 给出表达式 $a_0$ 和 $a_1$ 的类型和定型推导。（可以利用 $tack a : tau$ 蕴涵 $Gamma tack a : tau$ 这一事实。）
]

我们承认代换引理，其陈述如下：_若 $Gamma, x : tau', Gamma' tack a : tau$ 且 $Gamma tack a' : tau'$，则 $Gamma, Gamma' tack a[x <- a'] : tau$。_

#question[
  我们想证明归约规则 #rule-name("R-Send") 保持定型。*a)* 陈述这一性质。*b)* 证明它。
]

如果可以给出一个保持语义的全翻译函数 $sem(dot)$，就说从语言 $L_1$ 到语言 $L_2$ 的这个翻译是_互模拟_（bisimulation）。保持语义是指：
- $L_1$ 的值被翻译为 $L_2$ 的值；
- 若在 $L_1$ 中 $a rd a'$，则在 $L_2$ 中 $sem(a) rdp sem(a')$；
- 若在 $L_2$ 中 $sem(a) rd e$，则在 $L_1$ 中 $a rd a'$，并且 $e rds sem(a')$。

#question[
  考虑只带一个单位常量 $()$（类型为 #sf[unit]）的简单类型 $lambda$ 演算。能否给出从简单类型 $vs$ 演算到这个演算的翻译，使之成为互模拟？（简要论证你的回答。）
]

反过来，我们定义如下从 $lambda$ 演算到 $vs$ 演算的翻译，其中 #sf[val] 和 #sf[arg] 是两个固定的、互不相同的任意标签。我们用 $e$ 表示隐式类型、简单类型的 $lambda$ 演算的表达式，这个演算只扩展了一个类型为 #sf[unit] 的单位常量 $()$。
$
  sem(()) dfn {} #h(3em) sem(x) dfn x.marg #h(3em) sem(lambda x. e) dfn {marg = bot, mval = vs(x) space sem(e)} \
  sem(e_1 space e_2) dfn (sem(e_1).marg ovr sem(e_2)).mval
$
其中 $bot$ 是 $vs$ 演算中一个具有所有类型的项。

#question[
  $bot$ 可以取什么项？
]

#question[
  记 $e_1$ 为 $lambda$ 演算的项 $(lambda x. x) space ()$。

  *a)* 逐步给出 $sem(e_1)$ 的归约，直到得到 $vs$ 演算的一个值 $v$。

  *b)* 这个归约包含多少个基本步骤？

  *c)* 联系互模拟的定义，这个例子提示了什么？
]

#question[
  对等于 $(lambda x. lambda z. x) space ()$ 的项 $e_2$，回答与上一题相同的三个问题。
]

#question[
  这个到 $vs$ 演算的翻译实现了 $lambda$ 演算的哪种求值策略？（简要论证你的回答。）
]

现在我们想证明上面给出的翻译保持定型。我们用 $sigma$ 表示简单类型 $lambda$ 演算的类型，定义为：
$ sigma ::= unit | sigma -> sigma $

#question[
  给出从 $lambda$ 演算的类型到 $vs$ 演算的类型的翻译。
]

我们用 $Delta$ 表示 $lambda$ 演算的类型环境，并通过公理 #rule-name("Unit")：$Delta tack () : unit$ 把常量 $()$ 当作原始构造处理。其他定型规则是简单类型 $lambda$ 演算的规则。我们想证明定型的保持：若 $tack e : sigma$，则 $tack sem(e) : sem(sigma)$。为此，我们需要把这一性质加强到开项。然而，翻译 $sem(Delta)$ 不是单个类型环境，而是类型环境的集合（原因留给你去发现）。于是可以证明：

_若 $Delta tack e : sigma$，则对 $sem(Delta)$ 中的任意 $Gamma$，有 $Gamma tack sem(e) : sem(sigma)$。_

#question[
  *a)* 给出 $sem(Delta)$ 的一个定义，使得上述性质可以证明。

  *b)* 证明上述性质。（应清楚地给出证明的框架，但可以只处理变量和抽象的情形。）
]

#question[
  *a)* 这个翻译虽然是良类型的，为什么并不完全令人满意？

  *b)* 我们可以对类型系统有什么期待？
]

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  *a)*
  $
    a_0 & rdl("Send") a_0 rdl("Send") dots \
    a_1 & rdl("Send") (a_1.ell_0 ovr {}).ell_0 rdl("Over") {ell_0 = {}, ell_1 = vs(x) space (x.ell_0 ovr {}).ell_0}.ell_0 rdl("Send") {}
  $
  *b)* 表达式 ${}.ell$ 不能归约，但它不是值。
]

#sol(2)[
  *a)* ${}.ell$ 不是良类型的。

  *b)* 对任意 $tau_0$，可以推出 $tack a_0 : tau_0$：
  #rules(rule(name: "Send", rule(name: "Object", rule(name: "Send", rule(name: "Var", $x : {ell : tau_0} tack x : {ell : tau_0}$), $x : {ell : tau_0} tack x.ell : tau_0$), $tack {ell = vs(x) space x.ell} : {ell : tau_0}$), $tack {ell = vs(x) space x.ell}.ell : tau_0$))
  #footnote[译注　原卷倒数第二行的类型写作 $tau_0$。这里按规则 #rule-name("Object") 订正。]特别地，我们可以选择 $tau_0 dfn {}$。记 $tau_1$ 为类型 ${ell_0 : tau_0, ell_1 : tau_0}$。可以推出 $tack a_1 : tau_0$，即 $tack a_1 : {}$，推导如下：
  #rules(rule(name: "Send",
    rule(name: "Object",
      $x : tau_1 tack a_0 : tau_0 space bold((1))$,
      rule(name: "Send", rule(name: "Over", rule(name: "Var", $x : tau_1 tack x : tau_1$), rule(name: "Object", $x : tau_1, z : tau_1 tack {} : tau_0$), $x : tau_1 tack x.ell_0 ovr vs(z) space {} : tau_1$), $x : tau_1 tack (x.ell_0 ovr vs(z) space {}).ell_0 : tau_0$),
      $tack {ell_0 = a_0; ell_1 = vs(x) space (x.ell_0 ovr vs(z) space {}).ell_0} : tau_1$),
    $tack a_1 : tau_0$))
  #footnote[译注　原卷在此推导的结论中漏写了 $tack$。]
  判断 (1) 由前面关于 $tack a_0 : tau_0$ 的推导得出。
]

#sol(3)[
  *a) 事实*　对任意形如 ${(ell_i = vs(x) space a_i)^(i in I)}$ #h(0.3em) $bold((1))$ 的 $v$ 和 $j in I$ #h(0.3em) $bold((2))$，若 $Gamma tack v.ell_j : tau$ #h(0.3em) $bold((3))$，则 $Gamma tack a_j [x <- v] : tau$ #h(0.3em) $bold((4))$。

  *b) 证明*　由定型反演，(3) 的推导具有如下形式：
  #rules(rule(name: "Send", rule(name: "Object", $(Gamma, x : sigma tack a_i : tau_i)^(i in I) space bold((5))$, $Gamma tack v : sigma space bold((6))$), $(2)$, $Gamma tack v.ell_j : tau_j$))
  其中 $sigma$ 等于 ${(ell_i : tau_i)^(i in I)}$，$tau_j$ 等于 $tau$。于是结论 (4) 直接由代换引理应用于 (6) 以及性质 (5) 中下标为 $j$ 的前提得出。
]

#sol(4)[
  不能，因为 $a_0$ 发散，这蕴涵它的翻译也发散（由第二条），而这在简单类型 $lambda$ 演算中是不可能的（因为没有不动点组合子）。
]

#sol(5)[
  $a_0$。
]

#sol(6)[
  *a)*
  $
    sem(e_1) & dfn sem((lambda x. x) space ()) \
    & = ({marg = bot, mval = vs(x) space x.marg}.marg ovr {}).mval \
    & rd {marg = {}, mval = vs(x) space x.marg}.mval && quad #rule-name("Over") \
    & dfn w.mval \
    & rd x.marg [x <- w] && quad #rule-name("Send") \
    & = w.marg \
    & rd {} && quad #rule-name("Send") \
    & = sem(())
  $
  *b)* 3。

  *c)* 在这个例子中，在 $lambda$ 演算中有 $e_1 rds w_1$，在 $vs$ 演算中有 $sem(e_1) rds sem(w_1)$，这提示这个翻译是一个互模拟。
]

#sol(7)[
  *a)*
  $
    sem(e_2) & dfn sem((lambda x. lambda z. x) space ()) \
    & = ({marg = bot, mval = vs(x) space {mval = vs(z) space x.marg}}.marg ovr {}).mval \
    & rd {marg = {}, mval = vs(x) space {mval = vs(z) space x.marg}}.mval && quad #rule-name("Over") \
    & dfn w.mval \
    & rd {marg = bot, mval = vs(z) space w.marg} && quad #rule-name("Send") \
    & != {marg = bot, mval = vs(z) space {}} \
    & = sem(lambda z. ())
  $
  *b)* 2。

  *c)* 在这个例子中，在 $lambda$ 演算中有 $e_2 rds w_2$，但在 $vs$ 演算中 $sem(e_2) rds v_2 != sem(w_2)$。这提示这个翻译不是上面所定义意义下的互模拟。

  差别在于 #sf[val] 字段：一个等于 $vs(z) space w.marg$，它会归约到 ${}$；另一个等于 $vs(z) space {}$（它也会归约到 ${}$）。这两个对象是观察等价的，但在语法上不同。
]

#sol(8)[
  这种编码对应按名调用的求值策略。事实上，应用的实参不在应用时求值（计算挂起在一个 $vs$ 之下），而是每次使用时才求值。
]

#sol(9)[
  $ sem(unit) = {} #h(4em) sem(sigma_1 -> sigma_2) = {marg : sem(sigma_1), mval : sem(sigma_2)} $
]

#sol(10)[
  a) $sem(Delta)$ 归纳定义如下：
  $ sem(emptyset) = {emptyset} #h(4em) sem(Delta, x : sigma) = {Gamma, x : {marg : sem(sigma); mval : tau} | Gamma in sem(Delta) "且" tau "任意"} $#footnote[译注　原卷此处把 $sem(Delta)$ 写作 $Delta$。]

  b) 我们对 (1) 的定型推导进行归纳，证明若 $Delta tack e : sigma$ #h(0.3em) $bold((1))$，则对 $sem(Delta)$ 中的任意 $Gamma$，有 $Gamma tack sem(e) : sem(sigma)$ #h(0.3em) $bold((2))$。

  *情形 Var*　(1) 变为 $Delta tack x : sigma$。由定型反演，我们有 $x : sigma in Delta$。因此，对 $sem(Delta)$ 中的任意 $Gamma$，$Gamma$ 中有 $x : {marg : sem(sigma); mval : sigma'}$，#footnote[译注　原卷此处交换了 #sf[arg] 与 #sf[val]，这里按 a) 中的定义订正。]这由规则 #rule-name("Var") 蕴涵 $Gamma tack x : {marg : sem(sigma); mval : sigma'}$；结论 (2) 写作 $Gamma tack x.marg : sem(sigma)$，由规则 #rule-name("Send") 得到满足。

  *情形 Lam*　(1) 变为 $Delta tack lambda x. e_1 : sigma$。由定型反演，我们知道 $Delta, x : sigma_0 tack e_1 : sigma_1$ #h(0.3em) $bold((3))$，其中 $sigma$ 等于 $sigma_0 -> sigma_1$。注意 $sem(sigma)$ 等于 ${marg : sem(sigma_0); mval : sem(sigma_1)}$。设 $Gamma$ 属于 $sem(Delta)$。我们有 $Gamma, x : sem(sigma)$ 属于 $sem(Delta, x : sigma_0)$。对 (3) 应用归纳假设，我们推出 $Gamma, x : sem(sigma) tack sem(e_1) : sem(sigma_1)$。另一方面，由于 $bot$ 具有所有类型，由规则 #rule-name("Object") 我们推出 $Gamma tack {marg = bot; mval = vs(x) space sem(e_1)} : sem(sigma)$，这正是结论 (2)。#footnote[译注　原卷此处漏写了 #sf[val] 方法的绑定符 $vs(x)$，并将结果类型写成了 $sem(tau)$。]

  *情形 Unit 和 App* 从略。
]

#sol(11)[
  这个翻译用一个循环（项 $bot$）来编码一个未定义的字段。由编码得到的表达式永远不会在这个字段被重定义之前访问它，否则程序就会无限循环。这一良好行为由翻译保证，但不由类型保证。特别地，如果把由翻译得到的表达式与直接写出的表达式组合起来，就可能触发一个循环，而这个循环实际上掩盖了一个“越界访问”之类的错误。

  更可取的是让类型系统允许 $lambda$ 抽象（的编码）不定义 #sf[arg] 字段，同时保证在任何对 #sf[val] 方法的调用（它又可能引发对 #sf[arg] 方法的调用）之前，这个字段一定已经被定义。但为此需要给 $vs$ 演算配备一个更复杂的类型系统。
]
