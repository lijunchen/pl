#import "../exam.typ": *

#let dyn = sym.square.stroked
#let to = math.class("relation", sym.triangle.stroked.small.r)
#let cast(a, b) = $lr(⦇ #a to #b ⦈)$
#let compat = math.class("relation", sym.tilde.eq)
#let rd = sym.arrow.r.squiggly
#let kint = math.bold("int")
#let kbool = math.bold("bool")
#let kif = math.bold("if")
#let kthen = math.bold("then")
#let kelse = math.bold("else")
#let kerr = math.bold("error")
#let id = math.sans("id")
#let fail = math.sans("fail")
#let up(t) = $#t !$
#let down(t) = $#t ?$
#let co(..k) = $chevron.l #margs(k) chevron.r$
#let GTL = math.sans("GTL")
#let GTLC = math.sans("GTLC")

#exam([渐进类型的函数式语言],
  kind: [MPRI 2-4 期末考试],
  date: [2020/03/06],
  duration: [3 小时],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文作答。])

程序员可能希望在无类型的环境中为程序做原型，以便沿着从编辑到执行的最直接路径前进。为此，动态语言提供了一种动态检查的定型形式，其中错误只在运行时才被发现。在这些语言中，程序员对程序的执行完全没有静态保证。

渐进类型（gradually-typed）的语言允许在同一个程序中混合静态检查和动态检查的项。程序员通过给项标注类型来控制静态检查的程度：一旦某个项被完全标注并且是良类型的，它就不会卡住。

在这次考试中，我们研究渐进类型的 $lambda$ 演算 $GTL$。在第 1 部分，我们先介绍 $GTL$ 的语法和类型系统。$GTL$ 的动态语义通过 elaboration 到另一种称为 $GTLC$ 的语言来定义，后者把_类型转换_（cast），即对值的类型的动态检查，显式地表示出来。在第 2 部分，我们用强制转换（coercion）来实现这些类型转换。然后在第 3 部分，我们引入带强制转换的渐进类型 $lambda$ 演算 $GTLC$，并把 $GTL$ 翻译到 $GTLC$。

回答一个问题时，你可以假定前面问题的结果成立，即使你没有做那些问题。

== 渐进类型的 $lambda$ 演算 $GTL$

渐进类型 $lambda$ 演算 $GTL$ 的项和类型的语法由如下文法给出：
#bnf(
  ([], $t$, $x$, [变量]),
  ([], [], $t space t$, [应用]),
  ([], [], $lambda (x : T). t$, [抽象]),
  ([], [], $kif t kthen t kelse t$, [条件表达式]),
  ([], [], $p(overline(t))$, [原语]),
  ([], [], $c$, [常量]),
  ([], $T$, $dyn$, [未知类型]),
  ([], [], $epsilon$, [原始类型]),
  ([], [], $T -> T$, [箭头类型]),
)
项的语法与带常量、条件表达式和完全应用的原语的简单类型 $lambda$ 演算相同。我们假定原始类型 $epsilon$ 包括 #strong[int] 和 #strong[bool]，常量包括整数和布尔值，原语包括基本的算术运算和比较。

$GTL$ 与简单类型 $lambda$ 演算唯一的语法差别在于类型代数。在 $GTL$ 中，类型包括一个未知类型，它表示关于一个值（的某一部分）没有类型信息。新的构造 $dyn$ 表示所谓的动态类型，即这样一种项的类型：它与上下文的相容性只在运行时检查。

直观地说，渐进类型系统只承诺检查关于项的静态已知的信息。换句话说，每个具有静态未知类型的项都被类型检查器忽略：因此，它的求值可能产生运行时错误。

例如，项
$ lambda (x : kbool). (x + 1) $
被类型检查器拒绝，只要 $t_1 + t_2$ 在 $t_1$ 和 $t_2$ 都具有类型 #strong[int] 时才具有类型 #strong[int]。相反，项
$ lambda (x : dyn). (x + 1) $
被类型检查器接受，因为 $x$ 的类型是静态未知的。

我们引入以下定义：
- $sans("app") : (kint -> kint) -> kint -> kint$，定义为 $lambda (f : kint -> kint). lambda (x : kint). f space x$，
- $sans("succ") : kint -> kint$，定义为 $lambda (x : kint). x + 1$，以及
- $sans("k") : kbool -> kint$，定义为 $lambda (x : kbool). kif x kthen 1 kelse 0$。

没有子类型：例如，在期望 #strong[bool] 类型的值的地方使用 #strong[int] 类型的值会产生运行时错误。我们用 $Gamma_0$ 表示包含这些定义的类型环境（$sans("app") : (kint -> kint) -> kint -> kint, sans("succ") : kint -> kint, sans("k") : kbool -> kint$）。

#question[
  对以下每个项，它应当被类型检查器拒绝吗？它的求值应当产生运行时错误吗？不必论证你的回答。
  + $(lambda (x : dyn). x) space 0$
  + $sans("app") space (lambda (x : dyn). sans("succ") space x) space 0$
  + $sans("app") space (lambda (x : dyn). sans("k") space x) space 0$
  + $sans("app") space (lambda (x : kbool). sans("k") space x) space 0$
]

渐进类型系统不能用纯粹语法上的相等来判断两个类型是否相容。我们写 $T compat T'$，读作“$T$ 与 $T'$ 相容”，表示由以下规则归纳定义的二元关系：
#rules(
  rule($T compat T$),
  rule($dyn compat T$),
  rule($T compat dyn$),
  rule($T_1 compat T'_1$, $T_2 compat T'_2$, $T_1 -> T_2 compat T'_1 -> T'_2$),
)

#question[
  $compat$ 是等价关系吗？论证你的回答。
]

类型环境照常定义为 $Gamma ::= bullet | Gamma, (x : T)$。我们省略判断 $(x : T) in Gamma$ 的定义。我们假定每个常量都有一条定型规则。以下定型规则定义了 $GTL$ 的判断 $Gamma tack t : T$：
#rules(
  rule(name: "Var", $(x : T) in Gamma$, $Gamma tack x : T$),
  rule(name: "If", $Gamma tack t_1 : kbool$, $Gamma tack t_2 : T$, $Gamma tack t_3 : T$, $Gamma tack kif t_1 kthen t_2 kelse t_3 : T$),
)
#rules(
  rule(name: "Primitive", $p : T_1 times dots times T_n -> T_p$, $forall i in [1..n], space Gamma tack t_i : T_i$, $Gamma tack p(t_1, dots, t_n) : T_p$),
  rule(name: "Lam", $Gamma, (x : T_1) tack t : T_2$, $Gamma tack lambda (x : T_1). t : T_1 -> T_2$),
)
#rules(
  rule(name: "App1", $Gamma tack t_1 : dyn$, $Gamma tack t_2 : T$, $Gamma tack t_1 space t_2 : dyn$),
  rule(name: "App2", $Gamma tack t_1 : T_1 -> T_2$, $Gamma tack t_2 : T_3$, $T_1 compat T_3$, $Gamma tack t_1 space t_2 : T_2$),
)
如果存在类型 $T$ 使得 $Gamma tack t : T$，我们就说项 $t$ 在 $Gamma$ 中是良类型的。

#question[
  比较“$sans("succ") space sans("true")$”和“$((lambda (x : dyn). x) space sans("succ")) space sans("true")$”在环境 $Gamma_0$ 中的可定型性。
]

我们用 $M$ 表示不带常量的无类型 $lambda$ 演算的项，即符合如下文法的项：
$ M ::= x | lambda x. M | M space M $

#question[
  严格地说，能否说无类型 $lambda$ 演算的任意闭项 $M$ 都可以作为 $GTL$ 的闭的良类型项被接受（假定 $lambda x. M$ 被翻译为 $lambda (x : dyn). M$）？论证你的回答。
]

#question[
  给出 $sem(bullet)$ 的一个归纳定义，使得若 $M$ 是闭的，则 $sem(M)$ 是 $GTL$ 的一个与 $M$ 观察等价的闭的良类型项。不必论证你的回答。
]

#question[
  带常量的简单类型 $lambda$ 演算的闭的良类型项，是否包含在 $GTL$ 的闭的良类型项之中？论证你的回答。
]

== 强制转换演算

现在我们关注一种强制转换语言。强制转换是表示两个类型之间的运行时转换的项。强制转换项的语法定义如下：
#bnf(
  ([], $kappa$, $id$, [恒等]),
  ([], [], $up(T)$, [向上转换]),
  ([], [], $down(T)$, [向下转换]),
  ([], [], $kappa -> kappa$, [箭头]),
  ([], [], $kappa; kappa$, [序列]),
  ([], [], $fail$, [失败]),
)
强制转换可以表示：对类型没有影响的恒等 #sf[id]；从 $T$ 转换到 $dyn$ 的向上转换 $up(T)$；试图从 $dyn$ 转换到 $T$ 的向下转换 $down(T)$；或者箭头转换 $kappa_1 -> kappa_2$，它用 $kappa_1$ 转换函数的输入，用 $kappa_2$ 转换函数的输出。复合 $kappa_1; kappa_2$ 先用 $kappa_1$ 转换类型，再用 $kappa_2$ 转换所得的类型。最后，强制转换失败记作 #sf[fail]。这样的失败会使程序的执行停止。

我们写 $kappa : T_1 to T_2$ 表示 $kappa$ 从 $T_1$ 转换到 $T_2$ 这一事实。

#question[
  为 $kappa = fail$ 时的 $kappa : T_1 to T_2$ 给出一条规则。
]

#question[
  给出判断 $kappa : T_1 to T_2$ 的其他规则。
]

任何强制转换都编码了从一个类型到另一个类型的潜在类型转换。反过来，任何从 $T_1$ 到 $T_2$ 的类型转换都可以用函数 $cast(T_1, T_2)$ 编码为一个强制转换：
#grid(columns: 2, column-gutter: 2em, align: horizon,
  $
    cast(epsilon_2, epsilon_1) & = id && quad "若" epsilon_1 = epsilon_2 \
    cast(epsilon_2, epsilon_1) & = fail && quad "若" epsilon_1 != epsilon_2 \
    cast(dyn, dyn) & = id \
    cast(epsilon, dyn) & = up(epsilon)
  $,
  $
    cast(dyn, epsilon) & = down(epsilon) \
    cast(T_1 -> T_2, epsilon) & = fail \
    cast(epsilon, T_1 -> T_2) & = fail \
    cast(T_1 -> T_2, dyn) & = up((T_1 -> T_2)) \
    cast(dyn, T_1 -> T_2) & = down((T_1 -> T_2))
  $)
$
  cast(T_1 -> T_2, T'_1 -> T'_2) = cases(
    fail & quad "若" cast(T'_1, T_1) = fail "或" cast(T_2, T'_2) = fail,
    id & quad "若" cast(T'_1, T_1) = id "且" cast(T_2, T'_2) = id,
    cast(T'_1, T_1) -> cast(T_2, T'_2) & quad "其他情况"
  )
$

#question[
  $cast(T_1, T_2) : T_1 to T_2$ 成立吗？论证你的回答。
]

我们为强制转换配备一种归约，由判断 $kappa_1 rd kappa_2$ 定义：
#grid(columns: 2, column-gutter: 1.5em, align: horizon,
  $
    up(T_1); down(T_2) & rd cast(T_1, T_2) \
    (kappa_1 -> kappa_2); (kappa'_1 -> kappa'_2) & rd (kappa'_1; kappa_1 -> kappa_2; kappa'_2) \
    id; kappa & rd kappa \
    kappa; id & rd kappa
  $,
  $
    fail; kappa & rd fail \
    kappa; fail & rd fail \
    fail -> kappa & rd fail \
    kappa -> fail & rd fail
  $)
为了补全这些（收缩）规则，我们引入强制转换上下文 $KK$，定义为 $KK ::= [thin] | KK; kappa | kappa; KK | KK -> kappa | kappa -> KK$，以及在上下文中的归约：
#rules(rule($kappa_1 tilde.equiv KK[kappa'_1]$, $kappa_2 tilde.equiv KK[kappa'_2]$, $kappa'_1 rd kappa'_2$, $kappa_1 rd kappa_2$))
其中 $tilde.equiv$ 是在序列算子“;”的结合律意义下的相等。#footnote[译注　原卷将第二个前提的左端印成了 $kappa_1$。这里按规则结论中的归约目标订为 $kappa_2$。]

#question[
  归约以下强制转换项：
  + $(down(kint) -> up(kbool)); (up(kint) -> down(kbool))$
  + $(down(kbool) -> up(kbool)); (up(kint) -> down(kbool))$
]

#question[
  证明如下引理。

  #lemma[若 $kappa : T_1 to T_2$ 且 $kappa rd kappa'$ 成立，则 $kappa' : T_1 to T_2$ 成立。]
]

#question[
  不加证明地假定强制转换演算的归约是正规化的。强制转换演算的良类型正规形是什么？
]

我们用元变量 $g$ 取遍不是 #sf[fail] 或 #sf[id] 的、良类型的正规形强制转换。

== $GTLC$：带强制转换的渐进类型 $lambda$ 演算

作为给出 $GTL$ 语义的最后一步，我们现在引入 $GTLC$，一个带强制转换的渐进类型 $lambda$ 演算：
#bnf(
  ([], $e$, $x$, [变量]),
  ([], [], $e space e$, [应用]),
  ([], [], $lambda (x : T). e$, [抽象]),
  ([], [], $kif e_1 kthen e_2 kelse e_3$, [条件表达式]),
  ([], [], $p(overline(e))$, [原语]),
  ([], [], $c$, [常量]),
  ([], [], $co(kappa) e$, [强制转换]),
  ([], [], $kerr$, [类型转换错误]),
)
$GTL$ 和 $GTLC$ 的类型语法相同，项的语法也几乎相同。$GTLC$ 提供了两个额外的构造：一个用 $kappa$ 对 $e$ 进行显式类型转换，写作 $co(kappa) e$；另一个表示类型转换错误，写作 #strong[error]。

$GTLC$ 的简单值 $s$ 定义为 $s ::= c | lambda (x : T). e$。简单值可以被一个挂起的强制转换包裹。因此，值 $v$ 定义为 $v ::= s | co(g) s$。对每个原语 $p$，我们假定存在 $delta_p$，它把原语 $p$ 解释为从值到值的全函数。

$GTLC$ 的归约规则定义如下：
$
  (lambda (x : T). e) space v & -> e[x |-> v] \
  p(overline(v)) & -> v && quad "若" delta_p (overline(v)) = v \
  kif sans("true") kthen e_1 kelse e_2 & -> e_1 \
  kif sans("false") kthen e_1 kelse e_2 & -> e_2 \
  co(id) s & -> s \
  co(kappa) s & -> co(kappa') s && quad "若" kappa rd kappa' \
  co(kappa) co(g) s & -> co(g; kappa) s \
  co(fail) s & -> kerr \
  (co(kappa_1 -> kappa_2) s) space v & -> co(kappa_2) (s space (co(kappa_1) v))
$

#question[
  为求值上下文给出一个语法，使得 $GTLC$ 的项按照按值调用的弱归约策略求值，并在发生类型转换错误时停止。再给出在求值上下文中对项求值的规则。
]

#question[
  以下项的求值结果是什么？
  + $co(down(kbool)) co(up(kint)) 42$
  + $co(down(kbool)) 42$
]

$GTLC$ 的类型系统复用简单类型 $lambda$ 演算类型系统的规则。不过，必须为类型转换表达式和错误表达式提供规则。

#question[
  为类型转换表达式和错误表达式给出定型规则。
]

#question[
  定义一个类型制导的翻译，把 $GTL$ 中的定型推导翻译为 $GTLC$ 的项。这个翻译必须产生 $GTLC$ 的良类型项。
]

#question[
  假定主体归约成立。通过证明不是值的良类型项的求值进展性，证明 $GTLC$ 的类型可靠性。只需研究良类型项是应用的情形。
]

#heading(level: 2, numbering: none)[解答]

#text(size: 0.9em)[译注　原卷的解答不完整：问题 9、12 和 14 只有标题，问题 13、15、16、17 没有解答，问题 10 的解答标有“TODO bug”。此处照录。]

#sol(1)[
  + 被接受，求值时没有运行时错误。
  + 被接受，求值时没有运行时错误。
  + 被接受，但产生运行时错误。
  + 被拒绝，并且会产生运行时错误。
]

#sol(2)[
  不是，它不是传递的，因为 $kbool compat dyn$ 和 $dyn compat kint$ 并不蕴涵 $kbool compat kint$。
]

#sol(3)[
  第一个项不是良类型的，而第二个项是。事实上，在第一个项中，#sf[succ] 的参数类型 #strong[int] 与实际参数 #sf[true] 的类型 #strong[bool] 冲突。在第二个项中，$beta$ 可约式 $(lambda (x : dyn). x) space sans("succ")$ 可以被赋予静态未知的类型 $dyn$，因此它把项 #sf[succ] 变成了一个动态检查的项。
]

#sol(4)[
  不能。如上一题所示，“$sans("succ") space sans("true")$”被拒绝，而它是一个完全没问题的无类型 $lambda$ 项。
]

#sol(5)[
  $
    sem(x) & = x \
    sem(lambda x. M) & = lambda (x : dyn). sem(M) \
    sem(M_1 space M_2) & = ((lambda (x : dyn). x) space sem(M_1)) space sem(M_2)
  $
]

#sol(6)[
  简单类型 $lambda$ 演算的良类型项包含在 $GTL$ 的良类型项之中。事实上，简单类型 $lambda$ 演算的任何定型推导都可以用 $GTL$ 定型规则的一个子集构造出来。规则 #rule-name("Var")、#rule-name("Primitive") 和 #rule-name("Lam") 在两个系统中语法上完全相同。简单类型 $lambda$ 演算的应用规则是规则 #rule-name("App2") 的一个实例，其中类型相容性判断仅由自反性得到。
]

#sol(7)[
  由于失败会产生错误，静态地把它解释为一个万能的转换是安全的：
  #rules(rule(name: "CC-Failure", $fail : T_1 to T_2$))
]

#sol(8)[
  #rules(
    rule(name: "CC-Id", $id : T to T$),
    rule(name: "CC-UpCast", $up(T) : T to dyn$),
    rule(name: "CC-DownCast", $down(T) : dyn to T$),
    rule(name: "CC-Arrow", $kappa_1 : T_1 to T'_1$, $kappa_2 : T'_2 to T_2$, $kappa_1 -> kappa_2 : T'_1 -> T'_2 to T_1 -> T_2$),
  )
  #footnote[译注　原卷 #rule-name("CC-Arrow") 的第二个前提将 $kappa_2$ 误印为 $kappa_1$。]
  #rules(rule(name: "CC-Seq", $kappa_1 : T_3 to T_2$, $kappa_2 : T_2 to T_1$, $kappa_1; kappa_2 : T_3 to T_1$))
]

#sol(9)[]

#sol(10)[
  TODO bug
  + $
      (up(kint) -> down(kbool)); (down(kint) -> up(kbool)) & rd \
      up(kint); down(kint) -> down(kbool); up(kbool) & rd \
      id -> down(kbool); up(kbool) & rd
    $
  + $
      (up(kbool) -> down(kbool)); (down(kint) -> up(kbool)) & rd \
      up(kbool); down(kint) -> down(kbool); up(kbool) & rd \
      fail -> down(kbool); up(kbool) & rd \
      fail & rd
    $
]

#sol(11)[
  对归约步骤分情形分析。

  _情形_ $up(T_1); down(T_2) rd cast(T_1, T_2)$。由 #rule-name("CC-Seq")，我们有 $up(T_1); down(T_2) : T_1 to T_2$。由问题 9，我们还有 $cast(T_1, T_2) : T_1 to T_2$。#footnote[译注　原卷此处把两处转换的源类型与目标类型写反。]

  _情形_ $(tilde(kappa_1) -> tilde(kappa_2)); (tilde(kappa_1)' -> tilde(kappa_2)') rd (tilde(kappa_1); tilde(kappa_1)' -> tilde(kappa_2); tilde(kappa_2)')$。由假设的反演：
  - $tilde(kappa_1) -> tilde(kappa_2) : T_1 to T_3$ #h(0.2em) $bold((1))$
  - $tilde(kappa_1)' -> tilde(kappa_2)' : T_3 to T_2$ #h(0.2em) $bold((2))$
  由 (1) 的反演：
  - $T_1 = T_11 -> T_12$ #h(0.2em) $bold((3))$，$T_3 = T_31 -> T_32$ #h(0.2em) $bold((4))$。
  - $tilde(kappa_1) : T_11 to T_31$ #h(0.2em) $bold((5))$，$tilde(kappa_2) : T_12 to T_32$ #h(0.2em) $bold((6))$
  由 (2) 的反演：
  - $T_2 = T_21 -> T_22$ #h(0.2em) $bold((7))$，
  - $tilde(kappa_1)' : T_31 to T_21$ #h(0.2em) $bold((8))$，$tilde(kappa_2)' : T_32 to T_22$ #h(0.2em) $bold((9))$
  对 (5) 和 (8) 应用 #rule-name("CC-Seq")，得到 $tilde(kappa_1); tilde(kappa_1)' : T_11 to T_21$ #h(0.2em) $bold((10))$。对 (6) 和 (9) 应用 #rule-name("CC-Seq")，得到 $tilde(kappa_2); tilde(kappa_2)' : T_12 to T_22$ #h(0.2em) $bold((11))$。最后，对 (10) 和 (11) 应用 #rule-name("CC-Arrow")，即得所需结论。

  _情形_ $id; kappa rd kappa$。

  _情形_ $kappa; id rd kappa$。

  这两种情形类似。

  _情形_ $fail; kappa rd fail$。

  _情形_ $kappa; fail rd fail$。

  _情形_ $fail -> kappa rd fail$。

  _情形_ $kappa -> fail rd fail$。

  由于对任意 $T_1$ 和 $T_2$ 都有 $fail : T_2 to T_1$，这些情形都是平凡的。
]

#sol(12)[]

#sol(14)[]
