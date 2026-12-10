#import "../common.typ": *

= 无类型 $lambda$-演算

在本课程中，$lambda$-演算是底层的计算语言。$lambda$-演算支持对许多程序设计语言的_自然_编码
(Landin, 1965)，因此为研究类型系统提供了合适的环境。根据 Church 论题，任何图灵完备的语言都可以用来编码任何程序设计语言。然而，要借助编码来理解被编码语言的定型规则，所用的编码还得足够自然、简单。借助
$lambda$-演算，我们的大部分结果也可以应用于其他语言（Java、汇编语言_等_）。

无类型 $lambda$-演算，以及在它上面加入程序设计语言主要构造所得的扩展，已在 Xavier Leroy 讲授的课程第一部分中介绍过。下面我们只回顾本部分课程中用到的一些记号和概念。

== 语法 <gloss-hoas>

设项变量构成一个可数无限集，用字母 $x$ 代表任意项变量。于是 _$lambda$-项_（也称_项_和_表达式_）由如下文法给出：
$ a ::= x | lambda x. a | a space a | dots $
这个定义表示，表达式 $a$ 是变量 $x$、抽象 $lambda x. a$ 或应用 $a_1 space a_2$。“$dots$”只是一个占位符，代表稍后将引入的更多项构造。形式上，在当前的表达式定义中“$dots$”取为空。不过，我们以后可以扩展表达式，例如用元记号加入 let 绑定：
$ a ::= dots | tlet x = a tin a $
这意味着新的表达式集合应理解为：
$ a ::= #old($x | lambda x. a | a space a$) | tlet x = a tin a $

表达式 $lambda x. a$ 在 $a$ 中_绑定_变量 $x$。我们用 $[x |-> a_0] a$ 表示在 $a$ 中用 $a_0$ 对 $x$ 进行避免捕获的代换。仅在绑定变量的命名上有差别的项视为相等。也就是说，$lambda x_1. lambda x_2. x_1 space (x_1 space x_2)$ 与 $lambda y. lambda x. y space (y space x)$ 实际上是同一个项。而当 $y$ 不在 $a$ 中_自由_出现时，$lambda x. lambda x. a$ 等于 $lambda y. lambda x. a$。

在考察项的结构时，我们常常需要打开一个 $lambda$-抽象 $lambda x. a$，以考察其函数体 $a$。此时 $a$ 通常含有
$x$ 的自由出现（它们在 $lambda x. a$ 中是受约束的）。给定任意有限的变量集，我们总可以_不失一般性地_#footnote[英文常缩写为 w.l.o.g.，即 without loss of generality。（译注　原脚注只有“without lost of generality.”一句，拼写有误；此处改正并作了说明。）]选取对该集合_新鲜_的绑定变量 $x$，即 $x$ 不在该集合中。

#[*具体语法与抽象语法*] 在元理论研究中，我们关心的是表达式的抽象语法，而不是其具体语法。因此，我们倾向于把表达式看作它们的_抽象语法树_。不过，我们仍需要在纸上书写表达式，_即_字符串，因此需要某种项的具体语法。折中的办法是采用一种与抽象语法一一对应的具体语法。

#grid(columns: (1fr, auto), column-gutter: 1.5em,
[
具体记号下的表达式，_例如_ $lambda x. lambda y. x space y$，必须理解为它的抽象语法树（见右侧）。

为方便起见，我们有时会引入语法糖作为简写；此时应按照其展开后的某种原始形式来理解它。例如，我们可以引入多参数函数 $lambda x y. a$ 作为 $lambda x. lambda y. a$ 的简写，这只是为了纸面记号的简洁或例子的可读性，而并没有在抽象语法中引入新的表达式形式。（尽管研究多参数函数也是可能的，那时它就不再是语法糖了，但这不是我们在此采取的路线。）
],
web-drawing(box(width: 4.2cm, height: 4.6cm, {
  let node(x, y, body) = place(top + left, dx: x - 0.6cm, dy: y - 0.25cm,
    box(width: 1.2cm, height: 0.5cm, align(center + horizon, body)))
  let edge(x1, y1, x2, y2) = place(top + left, line(start: (x1, y1), end: (x2, y2), stroke: 0.4pt))
  node(1.2cm, 0.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $lambda \_ . \_$))
  edge(1.0cm, 0.55cm, 0.4cm, 1.1cm); node(0.3cm, 1.3cm, $x$)
  edge(1.4cm, 0.55cm, 2.2cm, 1.1cm)
  node(2.4cm, 1.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $lambda \_ . \_$))
  edge(2.2cm, 1.55cm, 1.6cm, 2.1cm); node(1.5cm, 2.3cm, $y$)
  edge(2.6cm, 1.55cm, 3.3cm, 2.1cm)
  node(3.4cm, 2.3cm, box(stroke: 0.4pt, radius: 2pt, inset: (x: 4pt, y: 2pt), move(dy: -2.5pt, $\_ thick \_$)))
  edge(3.2cm, 2.55cm, 2.6cm, 3.1cm); edge(3.6cm, 2.55cm, 4.0cm, 3.1cm)
  node(2.6cm, 3.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $dot$))
  node(4.0cm, 3.3cm, box(stroke: 0.4pt, radius: 2pt, inset: 2pt, $dot$))
  edge(2.6cm, 3.55cm, 2.6cm, 4.0cm); edge(4.0cm, 3.55cm, 4.0cm, 4.0cm)
  node(2.6cm, 4.25cm, $x$); node(4.0cm, 4.25cm, $y$)
})))

在形式化地研究程序设计语言时，核心语言通常保持尽可能小，避免引入那些已能用现有构造表达——或只是现有构造的平凡变体——的新构造。事实上，冗余的构造常常会掩盖语言语义的本质。

#exercise(id: "term")[
  定义一个数据类型 `term` 来表示无类型 $lambda$-演算的抽象语法。
]

#exercise(id: "hoas", auto-sol: false)[
  高阶抽象语法（HOAS）利用宿主语言（这里是 OCaml）的绑定和 $alpha$-变换机制，来实现所表示语言的绑定和 $alpha$-变换。#footnote[译注　原文作“of the concrete language”，指被表示的对象语言，此处按原意译出。]HOAS 的参数化版本还以变量的类型作为参数。
  ```ocaml
  type 'a pterm =
    | PVar of 'a
    | PFun of ('a -> 'a pterm)
    | PApp of 'a pterm * 'a pterm
  ```
  例如，我们可以定义
  ```ocaml
  let h = PApp (PFun (fun f -> PApp (PVar f, PVar f)), PFun (fun x -> PVar x))
  ```
  注意 $h$ 对项变量的类型是多态的。它表示 $lambda$-演算的哪个项？#h(1fr)#box(link(label("sol-hoas"), text(size: 0.75em, upright-han[（解答见#pref("sol-hoas")）])))

  写一个函数 `to_term`，把以 HOAS 表示的项（类型为 `pterm`）转换成以具体语法表示的项（类型为 `term`）。#h(1fr)#box(link(label("sol-hoas-2"), text(size: 0.75em, upright-han[（解答见#pref("sol-hoas-2")）])))
]

== 语义

$lambda$-演算的语义由_小步操作_语义给出，_即_ $lambda$-项之间的一个归约关系。它也称为_动态_语义，因为它描述了程序在_运行时_的行为，_即_程序执行时的行为。

=== 强归约策略与弱归约策略

对于纯 $lambda$-演算，可以允许_完全_归约，_即_归约可以在任何上下文中进行，特别是在 $lambda$-抽象之下。这意味着一个项可以按许多不同的方式归约，取决于先归约哪个可约式。尽管如此，$lambda$-演算的归约是合流的。特别地，若一个项是强正规化的（_即_不存在从它出发的无限归约路径），则不论按什么次序归约到底，最终都会得到同一个正规形。

与之相反，程序设计语言通常采用_弱_归约策略，_即_不在抽象之下进行归约。这样选择主要是为了让归约简单而高效。

最常用的策略是_按值调用_（call-by-value），即先把实参归约为值，再用这个值代换函数的形参。有些语言使用_按名调用_（call-by-name）策略，将实参的求值推迟到实际使用时。在实现这种延迟求值时，人们通常采用_按需调用_（call-by-need）。它像按名调用一样推迟求值，又像按值调用一样共享求值结果。第一次用到实参时才对它求值，以后再用到它时可以直接使用这个结果。按需调用在形式化上更为微妙，人们常用按名调用语义作为它的近似。

虽然程序设计语言实现的是弱归约策略，但也可以分两步定义其语义，先使用完全归约，再限制归约路径以得到实际的策略。完全归约可以用来刻画某些在编译期进行的程序变换，例如部分求值。这种两步方法的另一个好处是，弱归约策略是完全归约的特例。对于限制归约路径后仍然成立的性质，#footnote[译注　原文作“(positive) properties”，此处按其含义（限制归约路径后仍保持成立的性质）意译。]只需针对完全归约证明一次，就可以将结论用于按值调用、按名调用等弱归约策略。

然而，类型可靠性之类的元理论性质，对于弱归约策略往往更容易建立。尽管用两步法定义程序设计语言的语义有一些优点，我们在此并不采用它，而是直接从弱归约策略开始。不过，我们会在一些地方非形式地讨论：如果采用更一般的方法，哪些性质仍会成立。

=== 按值调用语义

我们选择_按值调用_语义。在涉及_引用_、异常或其他形式的副作用时，这一选择至关重要；除此之外，大部分类型论的机制同样适用于按名调用或按需调用——实际上适用于任何弱归约策略。

在纯 $lambda$-演算中，_值_就是函数：
$ v ::= lambda x. a | dots $
在按值调用 $lambda$-演算中，变量不是值。我们只对闭项求值，因此变量永远不会出现在求值位置上。注意在
_按值调用_ $lambda$-演算中任何函数都是值，其中 $a$ 可以是任意项。若允许强归约，函数体 $a$ 也可以继续归约，因此一个已达正规形的函数，其函数体不含任何 $beta$-可约式。#footnote[译注　原文作“In a strong reduction setting, we could also evaluate the body of the function $a$, and then, $a$ should thus not contain any $beta$-redex”，表述含糊，此处按其意图解释性译出。]

_归约关系_ $a_1 --> a_2$ 归纳定义如下：
#rules(
  rule(name: $beta_v$, $(lambda x. a) space v --> [x |-> v] a$),
  rule(name: "Context", $a --> a'$, $e[a] --> e[a']$),
)
$[x |-> V]$ 是用 $V$ 代换 $x$ 的避免捕获的代换。我们用 $[x |-> V] a$ 表示它作用于项 $a$。#footnote[译注　原文这两句中将值写作大写 $V$，而本章其余部分（如前文值文法、规则 $beta_v$ 及下文求值上下文）均以小写 $v$ 表示值；大写 $V$ 直到第 3 章显式类型演算中才引入。]求值只能在
_按值调用求值上下文_中进行，其定义如下：
$ e ::= [thin] space a | v space [thin] | dots $
注意，由于可以反复应用规则 #rule-name("Context")，我们只需要深度为一的求值上下文。任意深度的求值上下文可以定义为单洞上下文的栈：
$ macron(e) ::= [thin] | e[macron(e)] $

#exercise(id: "cbn")[定义按名调用 $lambda$-演算的语义。]

#exercise(id: "bigstep")[
  给出按值调用 $lambda$-演算的大步操作语义，并将其与小步语义比较。对于不终止的程序，你能说些什么？如何改进？
]

#exercise[
  为按值调用 $lambda$-演算写一个解释器。修改解释器使其具有按名调用语义；再修改为按需调用语义。你可以对求值进行插桩以统计求值步数。
]

==== 递归

递归是 $lambda$-演算固有的，因此归约可能不终止。例如，称为 $Delta$ 的项
$(lambda x. x space x) space (lambda x. x space x)$ 归约到它自身，因而可能永远归约下去。

对 $Delta$ 稍作变化，就得到不动点组合子 $Y$，定义为
$ lambda g. (lambda x. x space x) space (lambda z. g space (z space z)) $
将它应用于泛函 $G$，几步归约后，所得展开式在 $beta$-等价的意义下可写成 $G space (Y space G)$，这还不是一个值。在按值调用下，为了求出实参的值，递归会不断展开，甚至无法进入 $G$ 的函数体。#footnote[译注　原文这两句作“it reduces in a few steps to $G space (Y space G)$, which is not yet a value. In a call-by-value setting, this term actually reduces forever—before even performing any interesting computation step”，即“几步归约到 $G space (Y space G)$……在按值调用下，这个项实际上会永远归约下去——甚至在执行任何有意义的计算步骤之前”。严格说 $Y space G$ 只是与 $G space (Y space G)$ $beta$-等价，并不归约到它，故此处按 $beta$-等价译出，并对后一句作了解释性意译。]因此，我们改用它的 $eta$-展开版本 $Z$，用一个 $lambda$-抽象推迟递归调用：#footnote[译注　原文作“that guards the duplication of the generator $G$”（它保护（推迟）了生成元 $G$ 的复制），此处意译。]
$ lambda g. (lambda x. x space x) space (lambda z. g space (lambda v. z space z space v)) $

#exercise[
  验证 $Y space G$ 会永远归约下去，而 $Z space G$ 不会。再验证 $Z space G space v$ 的行为符合预期，即在对 $G$ 的函数体求值之后才展开递归。
]

#exercise(id: "zfix")[
  在 OCaml 中定义不动点组合子 $Z$——不使用 `let rec`。为什么需要 `-rectypes` 选项？#footnote[译注　原文误作 `-rectype`。]用 $Z$ 定义阶乘函数（仍不使用 `let rec`）。
]

#pagebreak(weak: true)
== 习题解答

#solution(id: "term")[
  ```ocaml
  type var = string
  type term =
    | Var of var
    | Fun of var * term
    | App of term * term
  ```
  用这一抽象语法定义项 $f u n a a$。#footnote[译注　原书将此项连写为“funaa”，没有进一步说明。]
]

#solution(id: "hoas")[
  $(lambda f. f space f) (lambda x. x)$。
]

#solution(id: "hoas", part: "问题 2")[
  #anchor("sol-hoas-2")
  ```ocaml
  let gensym = let n = ref 0 in fun () -> incr n; "x" ^ string_of_int !n;;
  let rec to_term = function
    | PFun f -> let x = gensym() in Fun (x, to_term (f x))
    | PApp (f, g) -> App (to_term f, to_term g)
    | PVar x -> Var x
  let t = to_term h

  val t : term = App (Fun ("x2", App (Var "x2", Var "x2")), Fun ("x1", Var "x1"))
  ```
]

#solution(id: "cbn")[
  值保持不变。求值上下文只允许在函数位置求值：
  $ e ::= [thin] space a $
  相应地，$beta$-归约不能要求其参数已被求值。因此按名调用的 $beta_n$ 规则为：
  #tagged($(beta_n)$, $(lambda x. a_0) space a --> [x |-> a] a_0$)
]

#solution(id: "bigstep")[
  #note("PED")[求值上下文不是必需的。我同时做了两处修改……需修正/解释] 大步语义定义了一个求值关系
  $cal(E) tack a ~> v$，其中求值环境 $cal(E)$ 把变量映射到值。该关系由以下推理规则定义。
  #rules(
    rule(name: "Eval-Fun", $cal(E) tack lambda x. a ~> lambda x. a$),
    rule(name: "Eval-Var", $x |-> v in cal(E)$, $cal(E) tack x ~> v$),
    rule(name: "Eval-App", $cal(E) tack a_1 ~> lambda x. a$, $cal(E) tack a_2 ~> v_2$,
      $cal(E), x |-> v_2 tack a ~> v$, $cal(E) tack a_1 space a_2 ~> v$),
  )
  规则 #rule-name("Eval-Fun") 表明函数是值，求值结果就是它自身。规则 #rule-name("Eval-App") 对应用的两边求值。如果左边求值为函数 $lambda x. a$，右边求值为 $v_2$，就在原环境中加入绑定 $x |-> v_2$，并在扩展后的环境中对 $a$ 求值。$a$ 的求值结果就是整个应用的求值结果。#footnote[译注　原讲义的规则在调用处的环境中求值函数体，因此采用动态作用域。要与前文的避免捕获代换一致，函数值应携带定义时的环境（即形成闭包），或者应直接把实参的值代入函数体。]

  注意这一定义是部分定义的：如果左边不求值为函数（_例如_它可能是一个自由变量），那么应用的求值就没有定义。类似地，对环境中未绑定的变量的求值也没有定义。

  此外，对于会循环的程序，例如 $(lambda x. x space x) space (lambda x. x space x)$，求值同样没有定义：人们会试图构造一个无限的求值推导，但由于这一过程永不结束，我们在形式上无法对其求值作出任何断言。
]

#solution(id: "zfix")[
  在 `fun x -> x x` 中，由 $lambda$ 绑定的变量 $x$ 被应用于自身。在 OCaml 的默认设置下，这会导致类型错误，因为 $x$ 必须同时具有类型 $alpha$ 和 $alpha -> beta$，也就是说，$alpha$ 必须满足递归类型方程 $alpha = (alpha -> beta)$。#footnote[译注　原文此处写作“这只有在 $alpha$ 是递归类型 $(dots (alpha -> dots) -> alpha)$ 时才可能”，所给形式有误。]使用 `-rectypes` 选项即可定义以下函数。#footnote[译注　原文将该选项误拼为 `-rectype`。]
  ```ocaml
  let zfix g = (fun x -> x x) (fun z -> g (fun v -> z z v))
  let gfact f n = if n > 0 then n * f (n-1) else 1
  let fact = zfix gfact;;
  let six = fact 3;;
  ```
  因此，`six` 的值为整数 6。
]
