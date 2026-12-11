#import "../exam.typ": *

#let nw(x) = text(fill: red, x)
#let pr = math.sans("pr")
#let unit = math.sans("unit")
#let newp = math.sans("new_prompt")
#let control = math.sans("control")
#let hs = math.class("unary", sym.hash)
#let FC = $F_C$
#let iFC = $ceil(F_C)$
#let red = sym.arrow.r.long
#let reds = $attach(red, tr: star)$
#let st = math.class("binary", "/")
#let hole = $[thin]$
#let klet = math.sans("let")
#let kin = math.sans("in")
#let cell = math.italic("cell")
#let refat = math.italic("refat")
#let reify(x) = $lr(chevron.l #x chevron.r)$
#let cdot = math.class("binary", sym.dot.op)

#exam([System F 中的定界控制],
  kind: [MPRI 2-4 期中考试],
  date: [2020/12/02],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文或英文作答——如果法文是你的母语，建议用法文作答。

  第 3 部分较难，建议在完成其他部分之后再做。])

在这道大题中，我们研究一种称为_定界控制_（delimited control）的计算机制，它与异常机制有些相似，但比异常机制更一般。与异常类似，定界控制允许挂起当前的控制流，跳转到先前放置了 handler 的某个执行点；但它还会在中止之前捕获由 handler 界定的 continuation，这样，经过某些处理之后，计算可以在它中止的位置恢复。

== 语法和语义

假定给定可数多个原子提示符（prompt）$pi in cal(P)$。我们把用新的控制构造（红色部分）扩展显式类型 System F 所得的系统称为 $FC$：
$
  M & ::= V | M space M | M space tau | #nw($hs M space M$) | #nw($control M space M$) \
  V & ::= x | () | lambda x : tau. M | Lambda alpha. V | #nw($pi$) | #nw($newp tau$) \
  tau & ::= alpha | unit | tau -> tau | forall alpha. tau | #nw($pr tau$)
$
表达式 $()$ 的类型是 #sf[unit]。直观地看，新构造的行为如下：
- $newp tau space ()$ 分配并返回一个新鲜的提示符（类型为 $pr tau$）；
- $hs M_1 space M_2$ 把 $M_1$ 求值为一个提示符 $pi$，然后在 $pi$ 之下求值 $M_2$；#footnote[译注　原文本段把 $M_1$、$M_2$ 写作 $a_1$、$a_2$。]
- $control M_1 space M_2$ 把 $M_1$ 求值为一个提示符 $pi$，把 $M_2$ 求值为一个值 $v$，然后捕获（并移除）直到提示符 $pi$ 为止的求值上下文，把它变为一个函数传给 $v$。

形式地，我们给出通常的从左到右求值顺序的按值调用语义。我们需要一个存储 $mu$ 来记录已分配的提示符。因此，语义是形如 $M st mu$ 的格局上的归约关系。

深度为 1 的求值上下文记作 $E$，由如下文法定义：
$
  E & ::= hole M | V hole | hole tau \
  & #h(0.7em) | #h(0.7em) #nw($hs hole M | hs V hole | control hole M | control V hole$)
$
给定一个具体的提示符 $pi$，我们用 $E_pi$ 表示不同于 $hs pi hole$ 的深度为 1 的上下文。（这样的上下文可以是 $hs pi' hole$，其中 $pi$ 和 $pi'$ 是不同的提示符。）任意深的求值上下文 $F$，以及从根到洞的路径上不含 $hs pi hole$ 的求值上下文 $F_pi$，定义如下：
$ F ::= hole | F[E] #h(4em) "以及" #h(4em) F_pi ::= hole | F_pi [E_pi] $

#question[
  写出这一设定下 System F 标准构造的归约规则（即回顾它们）。
]

新的归约规则是
$
  newp tau space () st mu & red pi st mu union {pi} && quad pi in.not mu && quad #rule-name("New") \
  hs pi space V st mu & red V st mu && && quad #rule-name("Return") \
  hs pi space (F_pi [control pi space V]) st mu & red V space (lambda x. F_pi [x]) st mu && quad x in.not F_pi && quad #rule-name("Control")
$

#question[
  $newp tau$ 能否作为一个常量来处理？如果能，它是构造子还是析构子，元数是多少？$hs \_ space \_$ 能否作为一个构造子来处理？（简要论证，只需一两句话。）
]

#question[
  提出一个可以施加于格局的良构性质。解释为什么这个性质在归约过程中得以保持。
]

不关心提示符的分配时，我们用 $M red M'$ 表示：对某个存储 $mu$，有 $M st emptyset red M' st mu$。

我们用 $iFC$ 表示 $FC$ 的隐式类型版本。我们用 $M$、$N$ 表示显式类型的项，用 $a$、$b$ 表示隐式类型的项；用 $v$ 表示隐式类型的值。（我们重载上下文的记号，不区分隐式类型的上下文和显式类型的上下文。）

对于隐式类型的项，我们把 let 表达式 $klet x = a_1 kin a_2$ 用作 $(lambda x. a_2) space a_1$ 的语法糖。当 $k$ 对 $a$ 是新鲜的时，我们可以把 $lambda k. a$ 写作 $lambda \_. a$。在例子中，我们也可以使用整数和数值运算，以及布尔值和条件表达式。

本节余下部分在 $iFC$ 中进行，即我们省略源项上的类型标注。

#question[
  给出以下格局的逐步归约（_即_每次一个可约式）：
  $ klet y = newp space () kin 4 - hs y space (1 - control y space (lambda k. (2 - k space 3))) st emptyset $
]

#question[
  设 $F$、$F_1$ 和 $F_2$ 是 System F 的求值上下文，_即_不含控制操作的求值上下文；设 $v$、$v_1$ 和 $v_2$ 是 System F 的值，使得 $F_1[v]$ 归约到 $v_1$，$F_2[v]$ 归约到 $v_2$。

  设 $a$ 是如下的项：
  $ F lr([ space mat(delim: #none, align: #left,
    klet p = newp space () kin;
    klet q = newp space () kin;
    klet italic("return") = lambda x. (control q space (lambda \_. x)) kin;
    klet italic("handle") = lambda x. F_2[x] kin;
    hs q space (italic("handle") space (hs p space (italic("return") space (F_1[control p space (lambda \_. v)]))))
  ) space ]) $
  其中变量 $x$ 对 $F_2$ 是新鲜的。

  a) 给出一个格局 $a' st mu$，使得 $a st emptyset reds a' st mu$，其中 $a'$ 应尽可能地归约；由于不知道上下文和值的确切形式，$a'$ 不一定能完全求值。（不必给出中间的求值步骤。）

  b) 给出一个表达式 $a_1$，它使用课上介绍的简单异常机制，而不是新的控制操作，并且行为与 $a$ 非常相似。
]

#question[
  假定给定某个固定类型 $tau_(e x n)$ 的提示符 $pi$。为了把前面的对应说得更明确，我们希望在 $FC$ 中（_即_不使用异常）写出两个函数 #sf[myraise] 和 #sf[mytry]，使得 $sans("myraise") space a$ 的行为如同 $sans("raise") space a$，而 $sans("mytry") space (lambda \_. a) space b$ 的行为如同 $sans("try") space a sans("with") b$。注意，表达式 $a$ 是“包在一个 thunk 里”以 $lambda \_. a$ 的形式传给 #sf[mytry] 的。为什么要这样？给出 #sf[myraise] 和 #sf[mytry] 的代码。
]

== 类型可靠性

以下是与定界控制操作符相关的一些新定型规则：
#rules(
  rule(name: "Void", $Gamma tack () : unit$),
  rule(name: "NewPrompt", $Gamma tack newp tau : unit -> pr tau$),
  rule(name: "Set", $Gamma tack M_1 : pr tau$, $Gamma tack M_2 : tau$, $Gamma tack hs M_1 space M_2 : tau$),
)
#rules(rule(name: "Control", $Gamma tack M_1 : pr tau$, $Gamma tack M_2 : space ?$, $Gamma tack control M_1 space M_2 : sigma$))

#question(name: "定型规则")[
  _（容易，但请注意其他问题依赖于这一题。）_

  给出定型规则 #rule-name("Control") 中缺失的前提。
]

我们希望证明这一扩展的类型可靠性。与引用的情形一样，我们需要为格局定义一个定型判断，它使用一个把提示符绑定到类型的存储定型 $Sigma$，定型规则如下：
#rules(
  rule(name: "Prompt", $Sigma(pi) = tau$, $macron(alpha), Sigma, Gamma tack pi : pr tau$),
  rule(name: "Config", $macron(alpha), Sigma tack M : tau$, $macron(alpha) tack mu : Sigma$, $macron(alpha) tack M st mu : tau$),
  rule(name: "Store", $mu subset.eq dom Sigma$, $macron(alpha) tack Sigma$, $macron(alpha) tack mu : Sigma$),
)
其中 $macron(alpha) tack Sigma$ 表示良构性，如课上所定义，它要求 $Sigma$ 的所有自由类型变量都包含在 $macron(alpha)$ 中。

#question(name: "终止性")[
  在 $FC$ 中归约序列可能是无穷的吗？（简要论证。）
]

#question(name: "值限制")[
  这个语言有值限制。a) 说明它是什么。b) 举一个良类型项 $M_1$ 的例子，如果没有这一限制，它会归约到一个卡住的项。_（注：这一题可能较难，但其他问题不依赖于它。）_
]

#question(name: "主体归约")[
  为了帮助证明主体归约，我们希望单独证明归约规则 #rule-name("Control") 保持定型。

  精确地陈述这一性质，并给出包含全部细节的证明。

  你可以承认基本引理，但需要指出它们的名称。如有需要，你也可以使用组合性的加强版本：

  _（组合性，加强版）_ _若 $macron(alpha), Sigma, Gamma tack F[M] : tau$，则存在 $sigma$，使得 $macron(alpha), Sigma, Gamma tack M : sigma$，并且对任意 $M'$，以及任意只用表达式变量绑定扩展 $Gamma$ 所得的 $Gamma'$，只要 $macron(alpha), Sigma, Gamma' tack M' : sigma$，就有 $macron(alpha), Sigma, Gamma' tack F[M'] : tau$。_
]

#question(name: "进展性")[
  陈述进展引理并加以证明：你应当仔细描述证明的结构，并只详细处理 $hs a_1 space a_2$ 的情形；其他情形可以直接略去。你可以承认基本引理，但需要指出它们的名称。
]

== 引用的编码

这一部分的目标是证明，用一个数据类型扩展的 $FC$ 可以编码引用。我们实际上又在 $iFC$ 中进行。给定两个求值上下文 $F_1$ 和 $F_2$，我们把 $F_1[F_2]$ 写作 $F_1 cdot F_2$。注意 $cdot$ 是结合的，这使得可以用不同的方式分解上下文。我们还把上下文 $hs pi hole$ 写作 $hs_pi$。

我们用 $rho$ 而不是 $mu$ 表示定义引用的存储，以免与定义提示符的存储混淆。思路是把格局 $F[a] st rho$ 表示为 $S_rho cdot F[a]$。也就是说，存储被编码为一个放在普通求值上下文 $F$ 前面的求值上下文 $S_rho$。这样，存储在 $F[a]$ 的整个计算过程中都是可访问的。我们让存储在左边增长，只是因为这样做更容易。

因此，为了让存储增长，我们需要访问顶层；办法是在一个特别的顶层提示符 $t$ 之下运行程序。于是，我们将归约形如 $hs_t cdot S_rho cdot F$ 的格局。上下文 $S_rho$（简记为 $S$）本身是由一个个小的单元上下文组成的序列，形如：
$ C_(hs_(ell_1)) cdot hs_(ell_1) cdot #nw($A_t$) cdot quad dots quad C_(hs_(ell_n)) cdot hs_(ell_n) cdot #nw($A_t$) $
每个 $C_(hs_(ell_i)) cdot hs_(ell_i) cdot #nw($A_t$)$ 编码一小块存储 $ell_i |-> v_i$，而 $C_(hs_(ell_1)) cdot hs_(ell_1) cdot #nw($A_t$)$ 是最后分配的那一块。你现在可以忽略那一小段上下文 #nw($A_t$)——只需知道它不设置任何提示符。

分配新单元的操作（暂时以一个（顶层）提示符 $t$ 为参数）将执行如下归约：
$ #nw($hs_t$) cdot S cdot F[refat space t space v] reds hs_t cdot C_v cdot hs_ell cdot #nw($A_t$) cdot S cdot F[ell] #h(4em) italic("（其中 " ell " 是新鲜的提示符）") $
实际上我们不需要区分 $S$ 和 $F$，可以把 $S cdot F$ 当作一个不设置 $t$ 的简单上下文 $F_t$。于是我们将有：
$ #nw($hs_t$) cdot F_t [refat space t space v] reds #nw($hs_t$) cdot C_v cdot hs_ell cdot #nw($A_t$) cdot F_t [ell] #h(4em) (ell "新鲜") #h(4em) #text(fill: blue, rule-name("Refat")) $
我们稍后再回到 $refat$ 的实现。

我们给出函数 $cell$ 的一个（不完整的）OCaml 实现，使得上下文 $C_v hole$ 等价于 $cell space v hole$。
$
  & bold("let rec") cell space v space (italic("cmd") : italic("'a command")) = \
  & quad bold("match") italic("cmd") bold("with") \
  & quad | italic("Read") space k #h(2.2em) -> #nw($a_(r e a d)$) \
  & quad | italic("Write") space (w, k) -> #nw($a_(w r i t e)$)
$
它使用一个类型 $sans("command") alpha$，在 OCaml 中定义如下（为保持一致而使用后缀记法）：
$ bold("type") sans("command") alpha = italic("Read") bold("of") #nw($tau_(r e a d)$) | italic("Write") bold("of") #nw($tau_(w r i t e)$) $
操作 $(!)$ 和 $(:=)$ 的行为应当如下：
$
  C_v cdot hs_ell cdot F_ell [! ell] & reds C_v cdot hs_ell cdot F_ell [v] \
  C_v cdot hs_ell cdot F_ell [ell := w] & reds C_v cdot hs_ell cdot F_ell [()]
$
其中上下文 $F_ell$ 的形式为 $#nw($A_t$) cdot S_ell cdot F$，_即_它包含 $A_t$，并且可能包含一串先前分配的单元 $S_ell$（因而不设置提示符 $ell$），以及一个不设置任何提示符的纯上下文 $F$。

事实上，更细致地看，这些归约应当具有如下中间状态：
$
  C_v cdot hs_ell cdot F_ell [! ell] & reds C_v cdot italic("Read") reify(hs_ell cdot F_ell) & reds C_v cdot hs_ell cdot F_ell [v] \
  C_v cdot hs_ell cdot F_ell [ell := w] & reds C_v cdot italic("Write") (w, reify(hs_ell cdot F_ell)) & reds C_w cdot hs_ell cdot F_ell [()]
$
其中 $reify(F)$ 只是把上下文具体化为函数 $lambda x. F[x]$ 的缩写。也就是说，一个接收到当前 continuation 及其提示符的命令被传给这个小小的单元解释器，然后计算才恢复。

#question[
  操作 $control pi space v$ 捕获直到提示符 $pi$ 为止的 continuation，但不包括 $pi$。定义一个函数 $italic("deepcontrol")$，其行为如下：
  $ hs pi space (F_pi [italic("deepcontrol") space pi space v]) st mu reds v space (lambda x. hs pi space (F_pi [x])) st mu #h(4em) #rule-name("Deep-Control") $
]

#question(name: "使用引用单元")[
  给出操作 $(!)$ 和 $(:=)$ 的定义。
]

#question(name: "实现单元")[
  给出表达式 $a_(w r i t e)$ 和 $a_(r e a d)$。
]

#question(name: "辅助数据类型")[
  给出类型 $tau_(w r i t e)$ 和 $tau_(r e a d)$。
]

#question(name: "隐藏存储")[
  现在回到那一小段以顶层提示符为参数的上下文 #nw($A_t$)，它在每次分配单元之后添加，如规则 #rule-name("Refat") 所述。它的作用实际上是：在计算正常返回时，通过中止到顶层提示符来跳过存储解释器。

  给出一个（二元）函数 $italic("abort")$，使得 $italic("abort") space t hole$ 等价于 $A_t$。
]

#question(name: "分配新单元")[
  写出满足上面给出的规则 #rule-name("Refat") 的函数 $refat$。
]

#question(name: "收尾")[
  最后，我们需要把程序的执行包在一个顶层提示符中。

  写一个函数 $italic("run")$，使得程序 $italic("run") space (lambda italic("ref"). a)$ 的行为如同带原始引用的 $a$。（注意 $a$ 应当用 $italic("ref")$ 而不是 $refat$ 来分配引用单元。）
]

#question[
  _不必解出前面所有问题也能回答这一题。_

  引用的这种编码，是否告诉了你关于最初定义的 $FC$ 中程序终止性的某些事情？（简要论证。）
]

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  #grid(columns: 2, column-gutter: 3em, align: horizon,
    $
      (lambda x : tau. M) space V st mu & red M[x <- V] st mu \
      (Lambda alpha. V) space tau st mu & red V[alpha <- tau] st mu
    $,
    rule($M st mu red M' st mu'$, $E[M] st mu red E[M'] st mu'$))
]

#sol(2)[
  可以把它作为常量处理，更确切地说，作为一个元数为 1 的析构子：应用于单位值时，它归约到一个新分配的提示符。

  $hs \_ space \_$ 不能作为构造子处理，因为当它被完全应用于两个值时，它会归约。（此外，它还与 $control \_ space \_$ 相互作用。）
]

#sol(3)[
  在格局 $M st mu$ 中，出现在 $M$ 中的所有提示符都应当在 $mu$ 中。这个不变式显然在归约规则下得以保持：唯一在项中引入新提示符的规则也把它加入存储，而且没有规则会从 $mu$ 中移除提示符。如果源程序根本不提及提示符，这个不变式在初始格局中也成立。
]

#sol(4)[
  $
    klet p = newp space () kin 4 - hs p space (1 - control p space (lambda k. (2 - k space 3))) st emptyset & red \
    klet p = pi kin 4 - hs p space (1 - control p space (lambda k. (2 - k space 3))) st {pi} & red \
    4 - hs pi space (1 - control pi space (lambda k. (2 - k space 3))) st {pi} & red \
    4 - (lambda k. (2 - k space 3)) space (lambda x. (1 - x)) st {pi} & red \
    4 - (2 - (lambda x. (1 - x)) space 3) st {pi} & red \
    4 - (2 - (1 - 3)) st {pi} & red \
    4 - (2 - (-2)) st {pi} & red \
    4 - 4 st {pi} & red \
    0 st {pi} &
  $
]

#sol(5)[
  它求值为 $F[v_2] st {pi, pi'}$，其中 $pi$ 和 $pi'$ 是某两个提示符。

  $ F[sans("try") F_1[sans("raise") v] sans("with") lambda x. F_2[x]] $
]

#sol(6)[
  计算 $a$ 必须包在一个 thunk 里，因为 $sans("mytry") space a space b$ 不是原始构造，而是一个应用，所以实参 $a$ 和 $b$ 在归约之前就会被求值：特别地，$a$ 会在 handler $b$ 被“安装”之前就被求值。
  $
    sans("myraise") & eq.def lambda x. control pi space (lambda \_. x) \
    sans("mytry") & eq.def lambda x. lambda italic("handle"). \
    & #h(1.5em) klet q = newp space () kin \
    & #h(1.5em) klet italic("return") = lambda x. (control q space (lambda \_. x)) kin \
    & #h(1.5em) hs q space (italic("handle") space (hs pi space (italic("return") space (x space ()))))
  $
]

#sol(7)[
  #rules(rule(name: "Control", $Gamma tack M_1 : pr tau$, $Gamma tack M_2 : (sigma -> tau) -> tau$, $Gamma tack control M_1 space M_2 : sigma$))
]

#sol(8)[
  我们对问题 6 的解答对任意类型 $tau_(e x n)$ 都确实是良类型的。因此，$FC$ 中的归约序列可能是无穷的，因为 $FC$ 可以模拟简单的异常，而正如课上所见，简单的异常使我们能写出不动点。
]

#sol(9)[
  我们只允许对值形式 $V$（它包括变量）进行泛化。

  没有这一限制，我们就会允许多态的提示符，它们可以在一个类型上被设置，却在另一个类型上用于控制。例如，取 $M$ 为：
  $
    & klet p : forall alpha. pr (alpha -> alpha) = Lambda alpha. (newp (alpha -> alpha) space ()) kin \
    & (hs (p space italic("int")) space (klet x : sigma = control (p space italic("bool")) space (lambda (k : tau). italic("not")) kin italic("incr"))) space 0
  $
  其中 $tau$ 是 $(sigma -> (italic("bool") -> italic("bool"))) -> (italic("bool") -> italic("bool"))$，而 $sigma$ 是任意类型。这是良类型的，而 $M st emptyset$ 归约到卡住的格局 $italic("not") space 0 st {pi}$。
]

#sol(10)[
  *引理*　若 $macron(alpha) tack hs pi space (F_pi [control pi space v]) st mu : tau$ #h(0.3em) $bold((1))$，则 $macron(alpha) tack v space (lambda x. F_pi [x]) st mu : tau$ #h(0.3em) $bold((2))$。

  *证明*　由格局定型的反演，(1) 蕴涵存在一个定义域为 $mu$ 的存储定型 $Sigma$ #h(0.3em) $bold((3))$，使得 $macron(alpha), Sigma tack hs pi space (F_pi [control pi space v]) : tau$。进而，由定型反演（规则 #rule-name("Set")），这蕴涵 $macron(alpha), Sigma tack pi : pr tau$ 以及 $macron(alpha), Sigma tack F_pi [control pi space v] : tau$ #h(0.3em) $bold((4))$。

  现在我们证明存在 $sigma$，使得 $macron(alpha), Sigma tack control pi space v : sigma$ #h(0.3em) $bold((5))$ 且 $macron(alpha), Sigma, x : sigma tack F_pi [x] : tau$ #h(0.3em) $bold((6))$。这些性质直接由组合性得出：对 (4) 应用组合性，取 $Gamma$ 为 $emptyset$，取 $Gamma'$ 为 $x : sigma$，因为此时 $macron(alpha), Sigma, x : sigma tack x : sigma$。

  对 (5) 应用定型规则 #rule-name("Control") 和 #rule-name("Store") 的反演，我们有 $macron(alpha), Sigma tack v : (sigma -> tau) -> tau$。对 (6) 应用抽象的定型规则，我们有 $macron(alpha), Sigma tack lambda x. F_pi [x] : sigma -> tau$。因此，由应用的定型规则，我们有 $macron(alpha), Sigma tack v space (lambda x. F_pi [x]) : tau$，它与 (3) 一起蕴涵 (2)，正如所期望的。
]

#sol(11)[
  *进展性*　设 $macron(alpha) tack M st mu : tau$ 且 $M st mu$ 不能归约。那么 $M$ 要么是一个值，要么是一个形如 $F_pi [control pi space V]$ 的_未定界的控制效应_。

  *证明*　对 $M$ 进行结构归纳。由假设，经格局定型的反演，我们有 $Gamma tack M : tau$ #h(0.3em) $bold((1))$，其中 $Gamma$ 是 $macron(alpha), Sigma$，$Sigma$ 满足 $dom Sigma = mu$。

  _情形_ $hs M_1 space M_2$。由定型反演，对某个类型 $tau$，我们有 $Gamma tack M_1 : pr tau$ #h(0.3em) $bold((2))$ 和 $Gamma tack M_2 : tau$。格局 $M_1 st mu$ 和 $M_2 st mu$ 在环境 $macron(alpha)$ 中是良类型的。若 $M_1$ 是一个未定界的控制，那么 $M$ 也是。否则，由归纳假设，$M_1$ 是一个值 $V$。对 (2) 应用分类引理，它必定是一个提示符 $pi$。若 $M_2$ 是值，那么 $M st mu$ 由规则 #rule-name("Set") 归约。#footnote[译注　原文如此；按第 1 节，这条归约规则名为 #rule-name("Return")。]否则，由归纳假设，$M_2$ 必定是一个未定界的控制 $F_pi [control pi' space V]$。若 $pi'$ 是 $pi$，那么 $M st mu$ 由规则 #rule-name("Control") 归约。否则，$M st mu$ 也是一个未定界的控制。

  _其他情形：从略。_
]

#sol(12)[
  $ italic("deepcontrol") eq.def lambda p. lambda w. control p space (lambda k. w space (lambda x. hs p space (k space x))) $
]

#sol(13)[
  $
    (!) & eq.def lambda r. #h(2.5em) italic("deepcontrol") space r space (lambda k. italic("Read") space k) \
    (:=) & eq.def lambda r. lambda w. italic("deepcontrol") space r space (lambda k. italic("Write") space (w, k))
  $
]

#sol(14)[
  $
    a_(r e a d) & eq.def cell space v space (k space v) \
    a_(w r i t e) & eq.def cell space w space (k space ())
  $
]

#sol(15)[
  $
    tau_(r e a d) & eq.def alpha -> sans("command") alpha \
    tau_(w r i t e) & eq.def alpha times (unit -> sans("command") alpha)
  $
]

#sol(16)[
  $ italic("abort") eq.def lambda t. lambda x. control t space (lambda \_. x) $
]

#sol(17)[
  $
    & bold("let") refat space t space v = \
    & quad bold("let") r = italic("new_prompt") space () bold("in") \
    & quad italic("control") space t space (lambda k. space italic("set") space t space (cell space v space (italic("set") space r space (italic("abort") space t space (k space r)))))
  $
]

#sol(18)[
  $
    & bold("let") italic("run") space a = \
    & quad bold("let") t = italic("new_prompt") space () bold("in") \
    & quad italic("set") space t space (a space (refat space t))
  $
]

#sol(19)[
  我们能编码引用，所以能写出不终止的程序。然而，这种引用编码使用了递归的数据类型 $sans("command") alpha$。所以它并没有告诉我们关于最初定义的、没有递归类型的 $FC$ 的任何事情。

  （事实上，$sans("command") alpha$ 的定义只使用了递归的正出现，而仅凭这一点恰好不足以引入不终止。）
]
