#import "../common.typ": *

= System $sans("F")^omega$：高阶 kind 与高阶类型

#let gn(x) = box(fill: rgb("#d9f7d9"), outset: (y: 2pt), inset: (x: 1pt), x)
#let rd(x) = box(fill: rgb("#fbdcdc"), outset: (y: 2pt), inset: (x: 1pt), x)
#let kk = $::$

== 引言

#[*从 #sf[ML] 到 System #sf[F]。*] 简单类型缺乏多态，因此许多函数不得不针对不同类型重复编写；而 #sf[ML] 风格的_前束_
（或秩 1）多态已经是一个相当大的改进，避免了大部分代码重复。

事实上，这主要归功于_顶层_多态。#sf[ML] 虽然也允许_局部_ let 绑定的多态，但它并不那么关键，因此 #sf[Haskell] 可以要求为局部多态提供显式标注。当然，核心 #sf[ML] 仍然缺乏一等多态（即高秩多态）以及原始的存在类型。存在类型的缺失在一定程度上由 #sf[ML] 模块系统弥补了，模块系统允许类型抽象——这是大规模编程的一个关键特性。如今，#sf[ML] 也具有一等模块，它使得可以编码一等存在类型。最近，随着 GADT 的加入，也可以表达一等 iso-existential types。

当然，转向 System #sf[F] 使核心语言具有原始的一等存在类型和全称类型，避免了恼人的编码或限制。它能编码数据结构和更多的编程模式，从而提高了表达力。不过，System #sf[F] 的多态仍然有限……

#[*System #sf[F] 的局限。*] 尽管 System #sf[F] 具有高秩多态，它有时仍然相当受限。

我们用函数 #sf[pair_map] 来说明这一局限。它定义为
$lambda f x y. (f space x, space f space y)$，它接收一个函数和一对参数，返回把该函数应用于每个参数所得结果组成的序对。（本可以把参数作为一个序对接收——名字 #sf[pair_map] 即由此而来——但分开接收稍微简单一些。）

这个函数在 System #sf[F] 中可以被赋予如下两个_不相容的_类型：
$
  forall alpha_1. forall alpha_2. quad & (alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2 \
  forall alpha_1. forall alpha_2. & (forall alpha. alpha -> alpha) -> alpha_1 -> alpha_2 -> alpha_1 times alpha_2
$
第一个要求 $x$ 和 $y$ 具有共同的类型，第二个要求 $f$ 是多态的。反过来说，第一个允许函数的定义域和值域任意，第二个允许参数的类型任意。

遗憾的是，在 System #sf[F] 中，无法给 #sf[pair_map] 一个涵盖上述两种情形的类型。要做到这一点，就得描述形如 $forall alpha. tau[alpha] -> sigma[alpha]$ 的函数类型。它们对 $alpha$ 多态，而定义域和值域可以分别由任意的单洞类型上下文 $tau$ 和 $sigma$ 给出。

为了解决这一问题，我们需要对 $sigma$ 和 $tau$ 进行抽象，它们在这里是单洞上下文，_即_ kind 为 $star.op -> star.op$ 的_类型函数_：
$
  forall phi. forall psi. forall alpha_1. forall alpha_2. (forall alpha. phi space alpha -> psi space alpha) -> phi space alpha_1 -> phi space alpha_2 -> psi space alpha_1 times psi space alpha_2
$
这正是 System $sans("F")^omega$ 所提供的。

== 从 System #sf[F] 到 System $sans("F")^omega$ <gloss-kind>

#[*kind。*] 为了突出 System #sf[F] 与 System $sans("F")^omega$ 之间的微小差异，我们首先引入一个带 kind 的 System #sf[F]
的替代表述。这完全不改变表达力：kind 用来对不同 kind 的类型变量进行分类，不过这里仅引入唯一的 kind，即 $*$；我们仍用元变量 $kappa$ 表示任意 kind，尽管它目前只有一个元素。

于是，类型的良构性 $Gamma tack tau$ 可以改写为一个 kinding 判断 $Gamma tack tau : *$，归纳定义如下：
#rules(
  gn(rule($#rd($tack Gamma$)$, $alpha : kappa in Gamma$, $Gamma tack alpha : kappa$)),
  gn(rule($Gamma tack tau_1 : *$, $Gamma tack tau_2 : *$, $Gamma tack tau_1 -> tau_2 : *$)),
  gn(rule($Gamma, alpha : kappa tack tau : *$, $Gamma tack forall alpha kk kappa. tau : *$)),
)
#rules(
  rd($tack emptyset$),
  rd(rule($tack Gamma$, $alpha in.not dom(Gamma)$, $tack Gamma, alpha : kappa$)),
  rd(rule(gn($Gamma tack tau : *$), $x in.not dom(Gamma)$, $tack Gamma, x : tau$)),
)
然后在类型抽象和全称类型中为类型变量加上 kind 标注：
$
  tau ::= dots | forall alpha #gn($kk kappa$). tau #h(5em) M ::= dots | Lambda alpha #gn($kk kappa$). M
$
类型抽象和类型应用的定型规则相应地修改。
#rules(
  rule(name: "Tabs", $Gamma, alpha : kappa tack M : tau$,
    $Gamma tack Lambda alpha #gn($kk kappa$). M : forall alpha #gn($kk kappa$). tau$),
  rule(name: "Tapp", $Gamma tack M : forall alpha #gn($kk kappa$). tau$, gn($Gamma tack tau' : kappa$),
    $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
到目前为止，这仍是 System #sf[F] 的一个等价形式化。

#[*类型函数。*] 现在我们添加类型函数，从 System #sf[F] 走向 System $sans("F")^omega$。为此，我们扩展 kind 的文法，使其也能描述类型函数的 kind：
$ kappa ::= * | #gn($kappa => kappa$) $
注意这不仅引入了新 kind $* => *$，还引入了任意形状的 kind，使得类型函数也可以把其他类型函数作为参数，或把它们作为结果返回。现在我们可以在类型表达式中引入类型函数和类型应用：
$ tau ::= dots | #rd($lambda alpha kk kappa. tau$) | #rd($tau space tau$) $
它们附带如下 kinding 规则：
#rules(
  rule(name: "WfTypeApp", $Gamma tack tau_1 : kappa_2 => kappa_1$, $Gamma tack tau_2 : kappa_2$,
    $Gamma tack tau_1 space tau_2 : kappa_1$),
  rule(name: "WfTypeAbs", $Gamma, alpha : kappa_1 tack tau : kappa_2$,
    $Gamma tack lambda alpha kk kappa_1. tau : kappa_1 => kappa_2$),
)

#[*类型归约。*] 类型还必须配备类型层面的 $beta$-归约：#footnote[译注　原文把归约结果写作 $[alpha |-> tau] sigma$，将被代换的类型与代入的类型写反了。]
$ (lambda alpha. tau) space sigma --> [alpha |-> sigma] tau $
这个规则可以在_任何类型上下文_中应用。也就是说，若 $cal(T)$ 是任意的单洞类型上下文，则
#rules(rule($tau --> tau'$, $cal(T)[tau] --> cal(T)[tau']$))
注意类型语言变得同构于简单类型 $lambda$-演算：原来的类型对应 kind，原来的项对应类型。因此，类型归约就是简单类型 $lambda$-演算中的（完全）归约。于是，类型归约保持 kind#footnote[在前面只对按值调用证明了主体归约，同一性质对完全归约也成立。]。因此，kind 是_可擦除的_：只需在读入类型表达式时检查，之后便可忽略。与类型一样，kind 不参与归约，只是在归约过程中被携带着。

类型归约是强正规化的，它在类型上诱导出一个等价关系，记为 $scripts(equiv)_beta$：两个类型等价当且仅当它们具有相同的正规形。不过，高效的实现可以按需归约。

表达式的定型是在类型等价意义下进行的：
#rules(rule(name: "TConv", $Gamma tack M : tau$, rd($tau scripts(equiv)_beta tau'$), $Gamma tack M : tau'$))
如果项满足 $Gamma tack M : tau$，那么它的类型也满足 kinding 判断 $Gamma tack tau : *$（就像在 System #sf[F] 中保证良构性一样）。注意
System $sans("F")^omega$ 中类型检查的可判定性依赖于类型等价的可判定性，而后者在这里由类型的强正规化得出。

#fig(caption: [System $sans("F")^omega$ 总览])[
  #set align(left)
  *语法*
  $
    kappa & ::= * | kappa => kappa \
    tau & ::= alpha | tau -> tau | forall alpha #gn($kk kappa$). tau | #rd($lambda alpha kk kappa. tau$) | #rd($tau space tau$) \
    M & ::= x | lambda x : tau. M | M space M | Lambda alpha #gn($kk kappa$). M | M space tau
  $
  *kinding 规则*
  #rules(
    rd($tack emptyset$),
    rd(rule($tack Gamma$, $alpha in.not dom(Gamma)$, $tack Gamma, alpha : kappa$)),
    rd(rule($Gamma tack tau : *$, $x in.not dom(Gamma)$, $tack Gamma, x : tau$)),
    rule(name: "KVar", $alpha : kappa in Gamma$, $Gamma tack alpha : kappa$),
  )
  #rules(
    rule(name: "KArrow", $Gamma tack tau_1 : *$, $Gamma tack tau_2 : *$, $Gamma tack tau_1 -> tau_2 : *$),
    rule(name: "WfTypeForall", $Gamma, alpha : kappa tack tau : *$, $Gamma tack forall alpha kk kappa. tau : *$),
    rule(name: "KAbs", $Gamma, alpha : kappa_1 tack tau : kappa_2$,
      $Gamma tack lambda alpha kk kappa_1. tau : kappa_1 => kappa_2$),
    rule(name: "KApp", $Gamma tack tau_1 : kappa_2 => kappa_1$, $Gamma tack tau_2 : kappa_2$,
      $Gamma tack tau_1 space tau_2 : kappa_1$),
  )
  *定型规则*
  #rules(
    rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
    rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
    rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$,
      $Gamma tack M_1 space M_2 : tau_2$),
  )
  #rules(
    rule(name: "Tabs", $Gamma, alpha #gn($: kappa$) tack M : tau$,
      $Gamma tack Lambda alpha #gn($kk kappa$). M : forall alpha #gn($kk kappa$). tau$),
    rule(name: "Tapp", $Gamma tack M : forall alpha #gn($kk kappa$). tau$, gn($Gamma tack tau' : kappa$),
      $Gamma tack M space tau' : [alpha |-> tau'] tau$),
    rd(rule(name: "TEquiv", $Gamma tack M : tau$, $Gamma tack tau scripts(equiv)_beta tau'$,
      $Gamma tack M : tau'$)),
  )
  *动态语义*（不变，只是项中带有 kind 标注）
  #grid(columns: (1fr, auto), align: horizon,
    $
      V & ::= lambda x : tau. M | Lambda alpha kk kappa. V \
      E & ::= [thin] space M | V space [thin] | [thin] space tau | Lambda alpha kk kappa. [thin] \
      \
      (lambda x : tau. M) space V & --> [x |-> V] M \
      (Lambda alpha kk kappa. V) space tau & --> [alpha |-> tau] V
    $,
    rule(name: "Context", $M --> M'$, $E[M] --> E[M']$))
] <fig-fw>

不过，我们不需要归约项内部的类型。类型检查中的类型转换需要类型归约，但这种归约不必在项上进行；项中绑定类型变量所带的 kind 标注保持不变。

=== 性质

主要性质仍然成立，证明与 System #sf[F] 中的证明相似。#footnote[译注　英文原文此处作 System $sans("F")^omega$。按本节上下文，所指应是扩展前的 System #sf[F]。]
- _类型可靠性。_证明通过_主体归约_和_进展性_进行。
- _归约的终止性。_在没有其他可用于引入递归的构造（如递归类型、递归定义，或引用、异常、控制等副作用）时，这一性质成立。
- _类型检查是可判定的。_这需要在类型层面进行归约以检查类型相等。可以用完全归约求出两个类型的正规形并比较，也可以只归约到头正规形。类型的正规形是存在的，因为类型语言是一个简单类型 $lambda$-演算（其中 kind 扮演类型的角色）。

== 表达力

System $sans("F")^omega$ 提高了表达力，并解决了上面讨论的 System #sf[F] 的局限：对类型算子进行抽象可以增强多态性，使更多的项具有主类型。下文用 #sf[pair_map] 展示如何获得更一般的类型，再说明如何抽象单子之类的数据结构，以及如何编码非正则数据类型和类型相等，等等。

kind 标注常常使代码难以阅读。为方便起见，我们经常省略它们：用 $alpha$ 和 $beta$ 表示 kind 为 $*$ 的类型变量，用 $phi$
和 $psi$ 表示 kind 为 $* => *$ 的类型变量，或由上下文给出的某个任意 kind $kappa$ 的类型变量。

=== 序对上的映射 <sec-fw-pair-map>

#sf[pair_map] 在隐式类型语言中写作 $lambda f x y. (f space x, space f space y)$。现在，只要对 kind 为 $star.op -> star.op$ 的单参数_类型函数_进行抽象，就能给这个项定型。其显式类型版本为
$
  Lambda phi. Lambda psi. Lambda alpha_1. Lambda alpha_2. lambda (f : forall alpha. #text(fill: red, $phi space alpha -> psi space alpha$)). lambda x : phi space alpha_1. lambda y : phi space alpha_2. (f space alpha_1 space x, space f space alpha_2 space y)
$
其类型为：
$
  forall phi. forall psi. forall alpha_1. forall alpha_2. (forall alpha. phi space alpha -> psi space alpha) -> phi space alpha_1 -> phi space alpha_2 -> psi space alpha_1 times psi space alpha_2
$
我们可以通过实例化恢复它在 System #sf[F] 中的两个不可比较的类型：
$
  & Lambda alpha_1. Lambda alpha_2. sans("pair_map") space (lambda alpha. alpha_1) space (lambda alpha. alpha_2) space alpha_1 space alpha_2 \
  & quad : forall alpha_1. forall alpha_2. (forall alpha. alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2
$
以及
$
  & sans("pair_map") space (lambda alpha. alpha) space (lambda alpha. alpha) \
  & quad : forall alpha_1. forall alpha_2. (forall alpha. alpha -> alpha) -> alpha_1 -> alpha_2 -> alpha_1 times alpha_2
$
实际上，前者并不完全是预期的类型：预期的是 $alpha_1 -> alpha_2$ 而不是 $forall alpha. alpha_1 -> alpha_2$，即去掉无用的量词。这可以通过 $eta$-展开得到：#footnote[译注　原文在“by $eta$-expansion:”之后另起一行多出一个“instantiation:”，此处略去。]
$
  & Lambda alpha_1. Lambda alpha_2. lambda f : alpha_1 -> alpha_2. sans("pair_map") space (lambda alpha. alpha_1) space (lambda alpha. alpha_2) space alpha_1 space alpha_2 space (Lambda alpha. f) \
  & quad : forall alpha_1. forall alpha_2. (alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2
$
注意，尽管 #sf[pair_map] 在 System $sans("F")^omega$ 中的类型比这两个类型都更一般，它仍然不是主类型。例如，$phi$ 和 $psi$
可以依赖于两个变量，_即_具有 kind $* => * => *$。

=== 对类型算子的抽象

给定一个类型算子 $phi$，一个单子由下述记录中的两个函数给出。#footnote[译注　原文作“a pair of two functions”（由两个函数组成的一对），而下式实际为一个记录，此处按下式译出。]它们还须满足相应的单子定律。
$
  sans("monad") & eq.delta lambda phi. {sans("ret") : forall alpha. alpha -> phi space alpha; space sans("bind") : forall alpha. forall beta. phi space alpha -> (alpha -> phi space beta) -> phi space beta} \
  & : (* => *) => *
$
注意 #sf[monad] 具有高阶 kind——而不仅仅是 $* -> *$。#footnote[译注　原文此处写作 $* -> *$，沿用了类型层面的箭头，按本章记号应为 kind 箭头 $* => *$（前文及第 #ref(<sec-fw-pair-map>, supplement: none) 节开头所写的 $star.op -> star.op$ 亦同）。]

例如，以单子 $m$ 为参数，可以定义下面的泛型映射函数。#footnote[译注　原式把 $m. sans("ret")$ 实例化在 $alpha$。由于 $f space x$ 的类型为 $beta$，此处的类型实参应为 $beta$。]
$
  sans("fmap") & eq.delta Lambda phi. lambda m : sans("monad") phi. \
  & quad quad Lambda alpha. Lambda beta. lambda f : (alpha -> beta). lambda x : phi space alpha. m. sans("bind") alpha space beta space x space (lambda x : alpha. m. sans("ret") beta space (f space x)) \
  & : forall phi. sans("monad") phi -> forall alpha. forall beta. (alpha -> beta) -> phi space alpha -> phi space beta
$

#[*不带归约的类型算子抽象。*] 事实上，#sf[Haskell] 中已经有对类型算子的类型抽象，但它不处理 $beta$-归约。在这种情况下，类型应用 $phi space alpha$ 表现为一个一阶类型 $sans("App") (phi, alpha)$，其中 #sf[App] 是一个 kind 为
$(kappa_1 => kappa_2) => kappa_1 => kappa_2$ 的二元（应用）符号。也就是说，
$ phi space alpha = psi space beta <==> phi = psi and alpha = beta $
其表达力于是更接近 System #sf[F] 而不是 System $sans("F")^omega$。作为这一限制的回报，这种方法与基于一阶合一的类型推断相容。

这种对类型算子的抽象实际上可以用 #sf[OCaml] 模块编码。参见 Yallop 和 White (2014)（以及 Kiselyov）。与 #sf[Haskell] 中一样，这种编码不处理 $beta$-归约，因此与高阶 kind 上的类型推断相容。

=== 存在类型 <sec-fw-existentials>

我们见过 System #sf[F] 中存在类型的编码：
$ sem(exists alpha. tau) eq.delta forall beta. (forall alpha. tau -> beta) -> beta $
因此，存在类型可以作为一个原语族提供
$
  sem(sans("pack")_(exists alpha. tau)) eq.delta Lambda alpha. lambda x : sem(tau). Lambda beta. lambda k : forall alpha. (sem(tau) -> beta). k space alpha space x
$
（$sem(sans("unpack")_(exists alpha. tau))$ 也有类似的编码）。在 System #sf[F] 中，这需要为每个类型 $tau$ 编写不同的代码。事实上，当 $tau$ 变化时共享这段代码需要对 $tau$ 进行抽象，这在 System #sf[F] 中是不可能的——但在 System
$sans("F")^omega$ 中却很自然！

在 System $sans("F")^omega$ 中，我们允许存在类型对高阶 kind 的变量进行抽象：
$ sem(exists alpha. tau) eq.delta forall beta. (forall alpha. tau -> beta) -> beta $
事实上，我们不必为此引入一个专门的构造 $exists alpha. tau$。我们可以改为引入一个以 $kappa$ 为索引、kind 分别为 $(kappa => *) => *$
的类型常量族 $exists_kappa$#footnote[译注　原文此处误作 $kappa => *$；与下文的定义及 kind 表一致，应为 $(kappa => *) => *$。]。然后把 $exists alpha. tau$ 写成 $exists_kappa (lambda alpha. tau)$。

#let r(x) = text(fill: red, x)
重新审视这一编码，可以看出，这里所需的抽象以 kind 为 $kappa => *$ 的类型算子为参数。下式记这个算子为 $psi$，其参数 $phi$ 的 kind 为 $kappa$。#footnote[译注　原文作“we may now abstract over some type variable $phi$ of kind $kappa => *$”，但下式中 kind 为 $kappa => *$ 的是 $psi$，$phi$ 的 kind 为 $kappa$。此处按下式译出。]
$
  sem(exists (phi #r($kk kappa$)). tau) & eq.delta forall (beta #r($kk *$)). (forall (phi #r($kk kappa$)). tau -> beta) -> beta \
  exists_kappa & eq.delta lambda (psi #r($kk kappa => *$)). forall (beta #r($kk *$)). (forall (phi #r($kk kappa$)). psi space phi -> beta) -> beta \
  sans("pack")_kappa & : forall (psi #r($kk kappa => *$)). forall (phi #r($kk kappa$)). psi space phi -> exists_kappa psi \
  & eq.delta Lambda (psi #r($kk kappa => *$)). Lambda (phi #r($kk kappa$)). \
  & quad quad lambda x : psi space phi. Lambda (beta #r($kk *$)). lambda k : forall (phi #r($kk kappa$)). (psi space phi -> beta). k space phi space x \
  sans("unpack")_kappa & : forall (psi kk kappa => *). exists_kappa psi -> forall (beta kk *). (forall (phi kk kappa). (psi space phi -> beta)) -> beta \
  & eq.delta Lambda (psi #r($kk kappa => *$)). lambda x : exists_kappa psi. x
$
其好处在于，这一编码不必在元层面定义，而可以直接作为 System $sans("F")^omega$ 中的项一劳永逸地给出——只是以 kind 为索引。

#[*利用对类型算子的抽象。*] 由于可以对类型函数进行抽象，System $sans("F")^omega$ 中存在类型的编码得以简化，原始的类型构造也可以用类型常量来代替——只有箭头类型因其特殊地位仍保留为原始构造。
$ tau = alpha | lambda alpha : kappa. tau | tau space tau | tau -> tau | sans("G") $
左栏给出了类型常量族 $sans("G") in cal(G)$ 中各常量的 kind：
#grid(columns: (1fr, 1fr), align: horizon,
$
  times & kk * => * => * \
  + & kk * => * => * \
  forall_kappa & kk (kappa => *) => * \
  exists_kappa & kk (kappa => *) => *
$,
$
  (tau_1 times tau_2) & eq.delta (times) space tau_1 space tau_2 \
  (tau_1 + tau_2) & eq.delta (+) space tau_1 space tau_2 \
  forall (phi #r($kk kappa$)). tau & eq.delta forall_kappa (lambda (phi #r($kk kappa$)). tau) \
  exists (phi #r($kk kappa$)). tau & eq.delta exists_kappa (lambda (phi #r($kk kappa$)). tau)
$)
为书写方便，仍可使用右栏所列的记号。它们都是语法糖。#footnote[译注　原文将 $+$ 的结果 kind 写作 $kappa$，并在右栏积类型与和类型的等式左侧漏掉了下标。此处已与等式右侧统一。]

#[*对 kind 的抽象。*] 尽管这本身不属于 System $sans("F")^omega$，我们也可以允许对 small kind 的直谓抽象（见第 #ref(<sec-fw-kinds>, supplement: none) 节），_即_允许形如 $lambda chi. tau$、kind 为 $forall chi. kappa$ 的类型，其中 $chi$ 对 small kind 进行抽象。于是我们可以写：
#grid(columns: 3, column-gutter: 2em, align: horizon,
$
  hat(forall) & kk forall chi. (chi => *) => * \
  hat(exists) & kk forall chi. (chi => *) => *
$,
$
  forall phi : kappa. tau & eq.delta hat(forall) kappa space (lambda (phi #r($kk kappa$)). tau) \
  exists phi : kappa. tau & eq.delta hat(exists) kappa space (lambda (phi #r($kk kappa$)). tau)
$,
$
  forall phi. tau & eq.delta hat(forall) space (lambda phi. tau) \
  exists phi. tau & eq.delta hat(exists) space (lambda phi. tau)
$)
中间一栏是把类型常量 $hat(forall)$ 和 $hat(exists)$ 先应用于一个 kind、再应用于一个类型，右栏则是省略 kind 时的同样写法。

=== 非正则 ADT 的 Church 编码

_正则_ ADT 可以在 System #sf[F] 中编码。例如，列表数据类型
$
  & sans("type") space sans("List") alpha = \
  & quad | sans("Nil") : forall alpha. sans("List") alpha \
  & quad | sans("Cons") : forall alpha. alpha -> sans("List") alpha -> sans("List") alpha
$
具有如下 Church（CPS 风格）编码：
$
  sans("List") & eq.delta lambda alpha. forall beta. beta -> (alpha -> beta -> beta) -> beta \
  sans("Nil") & eq.delta Lambda alpha. Lambda beta. lambda n : beta. lambda c : (alpha -> beta -> beta). n \
  sans("Cons") & eq.delta Lambda alpha. lambda x : alpha. lambda ell : sans("List") alpha. \
  & quad quad Lambda beta. lambda n : beta. lambda c : (alpha -> beta -> beta). c space x space (ell space beta space n space c) \
  sans("fold") & eq.delta Lambda alpha. Lambda beta. lambda n : beta. lambda c : (alpha -> beta -> beta). lambda ell : sans("List") alpha. ell space beta space n space c
$
它在 System #sf[F] 中是良类型的。

人们也许会尝试推广这个签名，允许 $beta$ 依赖于 $alpha$，从而把 $beta$ 替换为 kind 为 $* => *$ 的算子 $phi$ 对 $alpha$ 的应用 $phi space alpha$：
$
  sans("List") & eq.delta lambda alpha. forall phi. phi space alpha -> (alpha -> phi space alpha -> phi space alpha) -> phi space alpha \
  sans("Nil") & eq.delta Lambda alpha. Lambda phi. lambda n : phi space alpha. lambda c : (alpha -> phi space alpha -> phi space alpha). n \
  sans("Cons") & eq.delta Lambda alpha. lambda x : alpha. lambda ell : sans("List") alpha. \
  & quad quad Lambda phi. lambda n : phi space alpha. lambda c : (alpha -> phi space alpha -> phi space alpha). c space x space (ell space phi space n space c) \
  sans("fold") & eq.delta Lambda alpha. Lambda phi. lambda n : phi space alpha. lambda c : (alpha -> phi space alpha -> phi space alpha). lambda ell : sans("List") alpha. ell space phi space n space c
$
这看起来更抽象，因为 $beta$ 现在是 $phi space alpha$，它可以依赖于 $alpha$。

其实并非如此！要当心无用的过度推广！对于正则 ADT，$phi$ 的每次使用都作用于同一个 $alpha$，因此这个接口并不比前一个更一般。（通过实例化前一个接口，很容易就能恢复这个接口。）然而，这一额外的自由度将是编码非正则 ADT 的关键。

#example[
  举一个更简单的过度推广的例子，取类型为 $forall alpha. alpha -> alpha$ 的恒等函数 _id_。把 _id_ 的类型参数实例化为 $phi space alpha$，再对 $phi$ 和 $alpha$ 抽象，就得到
  $Lambda phi. Lambda alpha. italic("id") space (phi space alpha)$。这个项的类型 $forall phi. forall alpha. phi space alpha -> phi space alpha$ 看起来更一般，却可以直接用原来的 _id_ 构造出来。#footnote[译注　原文对实例化方向的文字说明与公式相反，此处以公式为准。]
]

当然，把类型抽象提升到更高的秩有时是关键所在，#sf[pair_map] 的定型就是一例。

编码非正则 ADT 也是如此。考虑 Okasaki 在其纯函数式高效序列实现中所用的数据类型 #sf[Seq]：
$
  & sans("type") space sans("Seq") alpha = \
  & quad | sans("Nil") : forall alpha. sans("Seq") alpha \
  & quad | sans("Zero") : forall alpha. sans("Seq") (alpha times alpha) -> sans("Seq") alpha \
  & quad | sans("One") : forall alpha. alpha -> sans("Seq") (alpha times alpha) -> sans("Seq") alpha
$
它在 System $sans("F")^omega$ 中的编码如下。各构造子和 $sans("fold")$ 都先给出擦除类型后的项，再给出类型及相应的显式类型项。#footnote[译注　原文在无类型的 $sans("Zero")$ 中多写了 $alpha$，又在显式类型的 $sans("Nil")$ 和 $sans("One")$ 中分别漏掉了 $n$ 和 $s$ 的类型实参 $alpha$。下式已按各分支的类型订正。]
#let b(x) = text(fill: blue, x)
#let SeqT = $forall phi. (forall alpha. phi space alpha) -> (forall alpha. phi space (alpha times alpha) -> phi space alpha) -> (forall alpha. alpha -> phi space (alpha times alpha) -> phi space alpha) -> phi space alpha$
#let SeqArgs = $lambda n : forall alpha. phi space alpha. lambda z : forall alpha. phi space (alpha times alpha) -> phi space alpha. lambda s : forall alpha. alpha -> phi space (alpha times alpha) -> phi space alpha.$
$
  sans("Seq") & eq.delta lambda alpha. #SeqT \
  sans("Nil") & eq.delta lambda n. lambda z. lambda s. space n \
  & : #b($forall alpha. space sans("Seq") alpha$) \
  & = Lambda alpha. space Lambda phi. #SeqArgs space n space alpha \
  sans("Zero") & eq.delta lambda ell. space lambda n. lambda z. lambda s. z space (ell space n space z space s) \
  & : #b($forall alpha. space sans("Seq") (alpha times alpha) -> sans("Seq") alpha$) \
  & = Lambda alpha. lambda ell : sans("Seq") (alpha times alpha). \
  & quad quad Lambda phi. #SeqArgs \
  & quad quad quad z space alpha space (ell space phi space n space z space s) \
  sans("One") & eq.delta lambda x. lambda ell. space lambda n. lambda z. lambda s. s space x space (ell space n space z space s) \
  & : #b($forall alpha. space alpha -> sans("Seq") (alpha times alpha) -> sans("Seq") alpha$) \
  & = Lambda alpha. lambda x : alpha. lambda ell : sans("Seq") (alpha times alpha). \
  & quad quad Lambda phi. #SeqArgs \
  & quad quad quad s space alpha space x space (ell space phi space n space z space s) \
  sans("fold") & eq.delta lambda ell. lambda n. lambda z. lambda s. ell space n space z space s \
  & : #b($forall alpha. sans("Seq") alpha -> #SeqT$) \
  & = Lambda alpha. lambda ell : sans("Seq") alpha. Lambda phi. #SeqArgs \
  & quad quad ell space phi space n space z space s
$
如果没有给出有类型的 Church 编码，可以按如下步骤重建它：
- 首先，构造无类型的 Church 编码：
  - 编码的类型就是按情形析构的类型：它带有参数（对 $alpha$ 多态），并对序列的结果类型进行抽象（对 $phi$ 多态），然后接收与数据类型构造子数目相同的函数，最后返回一个类型为 $phi space alpha$ 的项，因此 $phi$ 和 $alpha$ 都由使用者选择。
  - 然后可以写出无类型的编码：每个构造子只是等待三个析构函数（对应三种构造子的三个动作），并把与自己对应的动作应用于自己的参数。
  - $sans("fold")$ 把 $sans("Seq") alpha$ 的消去形式作 $eta$-展开。它对 $alpha$ 多态，先接收一个类型为 $sans("Seq") alpha$ 的参数 $ell$，然后为每个构造子接收一个动作，把这些动作传给 $ell$。#footnote[译注　原文作“Fold is just the $eta$-expansion of the type of $sans("Seq") alpha$”（$sans("fold")$ 不过是 $sans("Seq") alpha$ 的类型的 $eta$-展开），此处按 $sans("fold")$ 的定义意译。原文又把 $ell$ 的类型展开写作 $lambda alpha. forall phi. (forall alpha. phi space alpha) -> (forall alpha. phi space (alpha times alpha) -> phi space alpha) -> (forall alpha. alpha -> phi space (alpha times alpha) -> phi space alpha) -> phi space alpha A$，有误（多了 $lambda alpha.$ 与末尾的 $A$），此处依上式写为 $sans("Seq") alpha$。]
- 其次，各构造函数的类型与相应构造子的类型完全相同。
- 第三，把无类型编码与编码的类型结合起来，就可以机械地推导出显式类型的编码。

#fig(caption: [#sf[OCaml] 中用 GADT 表示的 Leibniz 相等])[
  #set align(left)
  ```ocaml
  module Eq : EQ = struct
    type ('a, 'b) eq = Eq : ('a, 'a) eq
    let coerce (type a) (type b) (ab : (a,b) eq) (x : a) : b = let Eq = ab in x
    let refl : ('a, 'a) eq = Eq
    (* 使用 GADT 时，类型检查器会自动传播这些等式。 *)
    let symm (type a) (type b) (ab : (a,b) eq) : (b,a) eq = let Eq = ab in ab
    let trans (type a) (type b) (type c)
        (ab : (a,b) eq) (bc : (b,c) eq) : (a,c) eq = let Eq = ab in bc
    let lift (type a) (type b) (ab : (a,b) eq) : (a list, b list) eq =
      let Eq = ab in Eq
  end
  ```
] <fig-leibniz-ocaml>

注意这里高秩是必需的，因为对每个构造子，$phi$ 既要作用于 $alpha$，又要作用于 $alpha times alpha$。这就是非正则 ADT 不能在
System #sf[F] 中编码的原因。

列表数据类型的编码也可以类似地得到，事后再意识到对 $phi$ 多态并无收益，因为 $phi$ 的所有出现总是作用于同一个变量
$alpha$。正则数据类型的 Church 编码总是如此，因此一开始就没有必要这样过度推广。

=== 用显式强制转换编码 GADT

GADT 可以用单一的相等类型、存在类型和非正则数据类型来编码。#ref(<fig-leibniz-ocaml>) 给出了 #sf[OCaml] 中用 GADT 实现的 Leibniz 相等。#footnote[译注　原文正文及图 7.2、图 7.3 的图题均拼作“Leibnitz”，此处统一作 Leibniz。]于是，一个类型为 $(tau, sigma) space sans("Eq.eq")$ 的值可以用作类型 $tau$ 与 $sigma$ 相等的证明。

Leibniz 相等也可以在 System $sans("F")^omega$ 中定义（见 #ref(<fig-leibniz-fw>)）。#footnote[译注　#ref(<fig-leibniz-fw>) 依原图保留了若干排版疏漏与简写：$sans("coerce")$ 的“:”行漏写了类型签名（应为 $forall alpha. forall beta. sans("Eq") alpha space beta -> alpha -> beta$）；$sans("refl")$、$sans("symm")$、$sans("trans")$、$sans("lift")$ 各项在“=”行之前多出一行空白的“:”（其类型实际列在各条最后一行），且缩进的“=”行仅给出函数体而省去了外层绑定子（依次应补上 $Lambda alpha. Lambda phi. lambda x : phi space alpha.$、$Lambda alpha. Lambda beta. lambda p : sans("Eq") alpha space beta.$、$Lambda alpha. Lambda beta. Lambda gamma. lambda p : sans("Eq") alpha space beta. lambda q : sans("Eq") beta space gamma.$ 与 $Lambda alpha. Lambda beta. Lambda phi. lambda p : sans("Eq") alpha space beta.$）。]左栏中带底色的子项与右栏中同色的类型一一对应，便于核对类型检查。#footnote[译注　原文作“we have overlined proof terms and their types”（为证明项及其类型加了上划线），但原图实际用的是底色标记，此处按图译出。]

#let g(x) = box(fill: rgb("#c8f5c8"), outset: (y: 2pt), x)
#fig(caption: [System $sans("F")^omega$ 中的 Leibniz 相等])[
  #set align(left)
  $
    sans("Eq") & eq.delta lambda alpha. lambda beta. forall phi. phi space alpha -> phi space beta & #h(2em) & "因此，" sans("Eq") alpha space beta equiv forall phi. phi space alpha -> phi space beta \
    sans("coerce") & eq.delta lambda p. lambda x. p space x \
    & : \
    & = Lambda alpha. Lambda beta. lambda p : sans("Eq") alpha space beta. lambda x : alpha. p space (lambda gamma. gamma) space x \
    sans("refl") & eq.delta lambda x. space x \
    & quad : \
    & quad = x \
    & : forall alpha. forall phi. phi space alpha -> phi space alpha quad equiv quad forall alpha. sans("Eq") alpha space alpha \
    sans("symm") & eq.delta lambda p. #g($p$) space (sans("refl")) \
    & quad : \
    & quad = #g($p space (lambda gamma. sans("Eq") gamma space alpha)$) space (sans("refl") space alpha) \
    & : forall alpha. forall beta. sans("Eq") alpha space beta -> sans("Eq") beta space alpha & #h(2em) & #g($: sans("Eq") alpha space alpha -> sans("Eq") beta space alpha$) \
    sans("trans") & eq.delta lambda p. lambda q. #g($q$) space p \
    & quad : \
    & quad = #g($q space (sans("Eq") alpha)$) space p \
    & : forall alpha. forall beta. forall gamma. sans("Eq") alpha space beta -> sans("Eq") beta space gamma -> sans("Eq") alpha space gamma & #h(2em) & #g($: sans("Eq") alpha space beta -> sans("Eq") alpha space gamma$) \
    sans("lift") & eq.delta lambda p. #g($p$) space (sans("refl")) \
    & quad : \
    & quad = #g($p space (lambda gamma. sans("Eq") (phi space alpha) space (phi space gamma))$) space (sans("refl") space (phi space alpha)) \
    & : forall alpha. forall beta. forall phi. sans("Eq") alpha space beta -> sans("Eq") (phi space alpha) space (phi space beta) & #h(2em) & #g($: sans("Eq") (phi space alpha) space (phi space alpha) -> sans("Eq") (phi space alpha) space (phi space beta)$)
  $
] <fig-leibniz-fw>

这里只实现了 System #sf[Fc] 的部分强制转换：没有相等的分解（#sf[Lift] 的逆），因为它需要类型算子的单射性，而这不能假定。因此仍缺少一些相等证明。还要注意，在这一编码中，等价和提升必须显式写出，既繁琐又晦涩，而在 GADT 中它们是隐式的。

== 超越 $sans("F")^omega$

=== 分层

我们照常定义 kind 的秩：基本 kind $*$ 的秩为 1，$sans("rank") (kappa_1 => kappa_2)$ 递归地定义为
$max(1 + sans("rank") kappa_1, sans("rank") kappa_2)$。因此，以基本 kind 的类型为参数、kind 为 $* => *$ 或 $* => * => *$ 的类型函数具有秩 2，而以这类类型函数为参数的类型函数，_例如_ kind 为 $(* => *) => *$ 的，具有秩 3。

我们可以定义一个表达力递增的类型系统层级 $F^1 subset.eq F^2 subset.eq F^3 dots subset.eq sans("F")^omega$，其中 $F^n$ 只使用秩不超过 $n$ 的 kind，这个层级的极限是 $sans("F")^omega$。#footnote[译注　原文写作“秩为 $n$”，按上面的包含关系应为“秩不超过 $n$”。]因此，System #sf[F] 就是 $F^1$。实践中使用的大多数例子（以及我们写过的大多数例子）都位于 $F^2$，恰好在 System #sf[F] 之上。（有时秩会偏移一位，从 System #sf[F] 对应 $F^2$ 开始。）

=== kind <sec-fw-kinds>

#[*kind 抽象。*] 在第 #ref(<sec-fw-existentials>, supplement: none) 节中，我们使用了对 kind 的抽象。严格地说，这已超出 System $sans("F")^omega$。这里必须小心，因为 kind 抽象必须是直谓的：首先引入 small kind $k$，然后引入允许对 small kind 进行抽象的 large kind $forall chi. kappa$，_即_其中 $chi$ 只取遍 small kind。
$
  k & ::= chi | * | k => k \
  kappa & ::= k | forall chi. kappa | kappa => kappa \
  tau & ::= alpha | tau -> tau | forall alpha :: kappa. tau | lambda alpha :: kappa. tau | tau space tau
$
其中 $chi$ 是 small kind 变量。#footnote[译注　原文 small kind 的文法漏列了 $chi$。在 $forall chi. kappa$ 中，$chi$ 可以出现在 $kappa$ 中。]直谓的 kind 多态保持 $sans("F")^omega$ 的主要性质。然而，如果我们允许非直谓的 kind 抽象，_即_用多态 kind 实例化 kind 变量，就会陷入
Girard 悖论，类型系统将不再可靠（逻辑上不一致）。#footnote[译注　原文作“the type system would be ill-founded”，此处意译。]

Hurkens (1995) 提出了这一悖论的一个简化形式，Coquand (1996) 对其进行了重新审视。这个悖论可以在允许非直谓 kind 抽象的 $sans("F")^omega$ 扩展中实现。#footnote[参见 #link("https://pauillac.inria.fr/~remy/mpri/hurkens.fw")[`https://pauillac.inria.fr/~remy/mpri/hurkens.fw`]。译注　原文此句写作“impredicative type abstraction”（非直谓类型抽象），按本节上下文指对 kind 的抽象，故译作“非直谓 kind 抽象”。]

有了 kind 多态，第 #ref(<sec-fw-existentials>, supplement: none) 节所示的量词编码就可以用单个常量代替以 kind 为索引的常量族。它还带来了更多的主类型——例如可参见第 #ref(<sec-fw-pair-map>, supplement: none) 节关于 #sf[pair_map] 的讨论。

#[*多个基本 kind*] 我们只使用了单个基本 kind $*$。允许多个基本 kind 不会带来问题。例如，我们可以引入一个额外的 kind #sf[field]，并声明类型构造子：
$
  sans("filled") & : * => sans("field") #h(6em) & sans("box") & : sans("field") => * \
  sans("empty") & : sans("field")
$
这将阻止形成诸如 $sans("box") (alpha -> sans("filled") alpha)$ 之类的类型。这使得可以构造类型为 $sans("box") theta$ 的值
$v$，其中 $theta$ 的 kind 为 #sf[field]，它静态地说明 $v$ 是填有（#sf[filled]）一个类型为 $tau$ 的值，还是为空（#sf[empty]）。#sf[OCaml] 中也用这种 kinding 规则处理对象类型的行，只是表层语法对用户隐藏了 kind：
```ocaml
let get (x : < get : 'a; .. >) : 'a = x#get
```
这里的 `..` 代表一个变量。它属于另一个基本 kind，表示由其余方法类型组成的_行_。

=== 递归 <gloss-equirecursive-kinds>

#[*等价递归类型*] 即使在 System #sf[F] 中，检查两个等价递归类型是否相等也并不简单，因为展开时可能需要 $alpha$-变换来避免变量捕获。（另见
Gauthier 和 Pottier (2004)。）对于高阶类型，情况更加棘手，因为在函数 kind 上展开可能暴露出新的类型可约式。

此外，类型语言会变成带不动点算子的简单类型 $lambda$-演算：类型归约可能不终止。因此类型相等变得不可判定，类型检查也是如此。

一个解决办法是把递归限制在基本 kind $*$ 上。这允许定义递归类型，但不允许递归的类型函数。这样的扩展已被证明是可靠且可判定的，但仅限于等价递归类型的弱形式（有展开规则而没有唯一性规则）——参见 Cai et al. (2016)。

#[*equirecursive kinds*] 递归也可以只发生在 kind 层面，允许 kind 本身是递归的。那样，类型语言就是带递归类型的简单类型 $lambda$-演算，它等价于_无类型_ $lambda$-演算：每个项都可定型。因此，如果不加进一步的限制，类型归约可能不终止，类型相等也无法良好定义。

Pottier 提出的一个解决办法是要求递归 kind 是 productive 的。其做法是沿用 Nakano (2000, 2001) 控制项上递归的思想，但将其提升一个层次。于是类型相等是良定义的，但只是半可判定的。Pottier (2011) 利用这个扩展，给出了从带引用的 System #sf[F] 到带 guarded recursive kinds 的 System $sans("F")^omega$ 的翻译，从而消去了引用。

=== 函子的编码 <gloss-generative-functor>

早期版本的 #sf[OCaml] 采用 _generative functor_：当函子返回一个抽象类型时，把该函子两次应用于完全相同的结构，会产生两个新的、互不相容的抽象类型。相比之下，_applicative functor_ 返回的两个结构的抽象类型是相容的，因而可以互操作。

#[*generative functor*] generative functor 可以在 System #sf[F] 中用存在类型编码（只要我们忽略参数化类型——或者把它们当作原语处理）。其思想是给函子 $F$ 一个如下形式的类型
$ forall macron(alpha). tau[macron(alpha)] -> exists macron(beta). sigma[macron(alpha), macron(beta)] $
这里 $tau[macron(alpha)]$ 表示带有某些抽象类型 $macron(alpha)$ 的参数签名，而 $exists macron(beta). sigma[macron(alpha), macron(beta)]$
表示函子应用结果的签名。也就是说，出现在结果签名中的抽象类型 $macron(alpha)$ 来自参数，并与参数共享；而 $macron(beta)$
是函子应用所创建的抽象类型，具有与参数无关的全新身份。

因此，用_同一个_参数（从而是相同的 $macron(alpha)$）连续两次应用函子，再分别打开两个结果中的存在类型，就会得到两个签名，且其抽象类型 $macron(beta)_1$ 和 $macron(beta)_2$ 互不相容。

示意地说，把函子 `F` 两次应用于同一个结构参数 `X`（如左栏所示）会被定型为右栏所示的形式：
#align(center, grid(columns: 2, column-gutter: 4em, align: left,
$
  & bold("let module") sans("Z")_1 = sans("F")(sans("X")) bold("in") \
  & bold("let module") sans("Z")_2 = sans("F")(sans("X")) bold("in") dots
$,
$
  & bold("let") macron(beta)_1, sans("Z")_1 = sans("unpack") (sans("F") space macron(rho) space sans("X")) bold("in") \
  & bold("let") macron(beta)_2, sans("Z")_2 = sans("unpack") (sans("F") space macron(rho) space sans("X")) bold("in") dots
$))
因此，两个结果结构 $sans("Z")_1$ 和 $sans("Z")_2$ 具有不相容的抽象类型。（典型地，它们分别包含一个类型为 $beta_1$ 和 $beta_2$
的字段，所以比较 $sans("Z")_1.ell = sans("Z")_2.ell$ 会产生类型错误。）#footnote[译注　原文此处写作 $Z.ell = Z'.ell$，此处按上文的结构名 $sans("Z")_1$、$sans("Z")_2$ 写出。]

#[*applicative functor。*] applicative functor 也可以编码，但需要在 System $sans("F")^omega$ 中使用_高阶_存在类型。

为了使函子 `F` 的两次相同应用相容，我们给它一个如下形式的类型：
$ exists macron(phi). forall macron(alpha). tau[macron(alpha)] -> sigma[macron(alpha), macron(phi) space macron(alpha)] $
这里把存在量词移到箭头和全称量词之外。为此，需要将每个 $beta$ 斯科伦化为以 $macron(alpha)$ 为参数的类型函数 $phi$。#footnote[译注　原文将 $phi$ 的参数误写为 $macron(beta)$，此处依上式订正。]

应用函子 `F` 之前先将其解包，得到一组抽象类型函数 $macron(phi)$，以及一个类型为 $forall macron(alpha). tau[macron(alpha)] -> sigma[macron(alpha), macron(phi) space macron(alpha)]$ 的函子。#footnote[译注　原文作“becoming of type $forall macron(alpha). tau[macron(alpha)] -> sigma[macron(alpha), phi space alpha]$ for some unknown $phi$”，漏了上横线；此处与上文的类型形式统一。]与前面一样，先用结构参数的抽象类型 $macron(rho)$ 实例化该函子，再将其应用于结构 $X$，便得到类型为 $sigma[macron(rho), macron(phi) space macron(rho)]$ 的结构 $Z$。

这里 $macron(phi) space macron(rho)$ 是应用所创建的抽象类型。其中每个 $phi space macron(rho)$ 都是一个新的抽象类型。由于类型函数 $phi$ 本身是抽象的，我们不知道其结果类型的具体表示。#footnote[译注　原文作“Each $phi space rho$ is a new abstract type—one we know nothing about, as it is the application of an abstract type to $macron(rho)$”，此处补上 $rho$ 的上横线，并对后半句作了意译。]然而，只要函子只被打开一次、再用于两次应用，以_相同_参数（从而相同的
$macron(rho)$）进行的两次连续应用将创建两个_相容的_结构，其签名具有相同的_共享_抽象类型 $macron(phi) space macron(rho)$。

示意地说，原来的编码（如下方左侧所示）被替换为右侧的编码：#footnote[译注　原书此处左栏写作 $sans("unpack") (sans("F")(sans("X")))$，混用了 #sf[OCaml] 的函子应用语法并省略了抽象类型实参 $macron(rho)$；与上文 generative functor 的编码及右栏一致，应为 $sans("unpack") (sans("F") space macron(rho) space sans("X"))$。]
#align(center, grid(columns: 2, column-gutter: 4em, align: bottom + left,
$
  & bold("let") macron(beta)_1, sans("Z")_1 = sans("unpack") (sans("F")(sans("X"))) bold("in") \
  & bold("let") macron(beta)_2, sans("Z")_2 = sans("unpack") (sans("F")(sans("X"))) bold("in") dots
$,
$
  & bold("let") macron(phi), sans("F") = sans("unpack") sans("F") bold("in") \
  & bold("let") sans("Z")_1 = sans("F") space macron(rho) space sans("X") bold("in") \
  & bold("let") sans("Z")_2 = sans("F") space macron(rho) space sans("X") bold("in") dots
$))
更一般地，函子可以同时有 applicative 部分和 generative 部分，具有如下形式的类型：
$
  exists macron(phi). forall macron(alpha). tau[macron(alpha)] -> exists macron(beta). sigma[macron(alpha), macron(phi) space macron(alpha), macron(beta)]
$
其中 $macron(phi) space macron(alpha)$ 是 applicative 部分共享的抽象类型，$macron(beta)$ 是 generative 部分在每次应用时产生的抽象类型。也可以同时提供两种形式，在 generative functor 和 applicative functor 之间切换。

#slide-hdr[*说明：*]
- 我们使用了斯科伦化，因而借助类型函数把存在类型移到全称类型之外。
- 高阶 kind 的抽象类型对抽象类型的应用可以用来生成新的（部分）抽象类型！

System $sans("F")^omega$ 中 applicative functor 的编码使用这些机制来生成可以共享的抽象类型。更多细节参见 Rossberg et al. (2014) 和
Rossberg (2018)，关于 #sf[OCaml] 模块的形式化另见 Blaudeau et al. (2024, 2025)。

#fig(caption: [用 modular explicits 实现的 #sf[pair_map]])[
  #set align(left)
  ```ocaml
  module type s = sig type t end
  module type op = functor (A:s) -> s

  let dp {F:op} {G:op} {A:s} {B:s} (f:{C:s} -> F(C).t -> G(C).t)
      (x : F(A).t) (y : F(B).t) : G(A).t * G(B).t = f {A} x, f {B} y

  let dp1 (type a) (type b) (f : {C:s} -> C.t -> C.t) : a -> b -> a * b =
    let module F(C:s) = C in let module G = F in
    let module A = struct type t = a end in
    let module B = struct type t = b end in
    dp {F} {G} {A} {B} f

  let dp2 (type a) (type b) (f : a -> b) : a -> a -> b * b =
    let module A = struct type t = a end in
    let module B = struct type t = b end in
    let module F(C:s) = A in let module G(C:s) = B in
    dp {F} {G} {A} {B} (fun {C:s} -> f)
  ```
] <fig-pairmap-implicits>

=== #sf[OCaml] 中的 System $sans("F")^omega$

在 #sf[OCaml] 中，二阶多态并非原生的，但可以用多态方法编码：
```ocaml
let id = object method f : 'a. 'a -> 'a = fun x -> x end
let y (x : < f : 'a. 'a -> 'a >) = x#f x in y id
```
也可以用一等模块编码：
```ocaml
module type S = sig val f : 'a -> 'a end
let id = (module struct let f x = x end : S)
let y (x : (module S)) = let module X = (val x) in X.f x in y id
```
不过，这两种方案都相当冗长。此外，二阶类型并不是一等的。

原则上，也可以用一等模块在 #sf[OCaml] 中获得高秩类型，但由于模块语言中（不必要的）限制，目前还做不到。

modular explicits 是一个原型扩展#footnote[参见 #link("https://github.com/mrmr1993/ocaml")[`https://github.com/mrmr1993/ocaml`]。译注　原文地址写作 `https@github.com:mrmr1993/ocaml`，此处订正。]，它取消了其中一些限制，简化了对一等模块的抽象，并允许对 System $sans("F")^omega$ 进行轻量级编码——仍需一些样板粘合代码。用 modular explicits 实现的
#sf[pair_map] 编码及其两个特化实例见 #ref(<fig-pairmap-implicits>)。#footnote[译注　原文图题作 modular implicits，正文作 modular explicits。示例显式传入各个模块参数。]

System $sans("F")^omega$ 式的高阶多态现在在 #sf[Scala 3] 中也可以使用。例如，单子的例子（签名略有变化）可以定义为：
```scala
trait Monad [F[_]] {
  def pure [A] (x: A) : F[A]
  def flatMap [A, B] (fa: F[A]) (f: A => F[B]) : F[B]
}
```
参见 #link("https://www.baeldung.com/scala/dotty-scala-3")[`https://www.baeldung.com/scala/dotty-scala-3`]。#footnote[译注　原文地址写作 `https://www.baeldung.com/scala/dotty-σ2scala-σ23`，系排版错误，此处订正。]

不过，#sf[Scala 3] 中这一特性并不突出，之前版本的 Scala 也不能直接使用它。此外，Scala 的语法和其他复杂特性也有些令人费解。

#[*下一步是什么？*] 表达力的下一步是依赖类型，见 Barendregt 的 $lambda$-立方体：
#align(center, diagram(10.5, 5.2,
  dnode(3.05, 0.4, text(fill: rgb("#7f7f7f"))[System $sans("F")^omega =$]), dnode(4.6, 0.4, $lambda omega$), dnode(9.2, 0.4, $lambda Pi omega$),
  dnode(1.8, 1.8, text(fill: rgb("#7f7f7f"))[$sans("F") =$]), dnode(2.6, 1.8, $lambda 2$), dnode(7.2, 1.8, $lambda Pi 2$),
  dnode(4.6, 2.8, $lambda underline(omega)$), dnode(9.2, 2.8, $lambda Pi underline(omega)$),
  dnode(2.6, 4.2, $lambda ->$), dnode(7.2, 4.2, $lambda Pi$),
  darrow(2.6, 3.9, 2.6, 2.1, paint: green.darken(30%), label: text(fill: green.darken(30%), $(1)$), lx: -0.35, ly: 0),
  darrow(3.0, 3.92, 4.25, 3.05, paint: blue, dash: "dashed", label: text(fill: blue, $(2)$), lx: 0.25, ly: 0.15),
  darrow(3.0, 4.2, 6.8, 4.2, paint: red, label: text(fill: red, $(3)$), ly: 0.35),
  darrow(4.6, 2.55, 4.6, 0.7, dash: "dashed"), darrow(9.2, 2.55, 9.2, 0.7), darrow(7.2, 3.9, 7.2, 2.1),
  darrow(3.0, 1.52, 4.25, 0.65, paint: blue), darrow(7.6, 1.52, 8.85, 0.65), darrow(7.6, 3.92, 8.85, 3.05),
  darrow(3.0, 1.8, 6.7, 1.8), darrow(5.0, 2.8, 8.6, 2.8, dash: "dashed"), darrow(5.0, 0.4, 8.7, 0.4, paint: red),
))
#block(inset: (left: 2em))[
  #set par(first-line-indent: 0pt)
  (1) 项对类型的抽象，如 System #sf[F]；\
  (2) 类型对类型的抽象，如 System $sans("F")^omega$；\
  (3) 类型对项的抽象：依赖类型 $lambda Pi$、$lambda Pi 2$、$lambda Pi omega$。
]

#sf[Haskell] 中有某种形式的依赖类型，#sf[OCaml] 中则没有。
