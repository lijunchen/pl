#import "../common.typ": *

= 简单类型 $lambda$-演算

本章介绍有类型语言的入门知识。这里的形式化将被下一章 System #sf[F] 的形式化所涵盖。出于教学目的，我们仍在这个较简单的设定下给出全部定义和主要结果的证明；以后在更一般的 System #sf[F] 中推广这些结论时，理解起来就会更容易。

== 语法

我们给出的是简单类型 $lambda$-演算的显式类型版本，因此要修改 $lambda$-演算的语法，为函数的参数加上类型标注。为避免混淆，显式类型的表达式写作 $M$，而不写作 $a$。
$ M ::= x | lambda x : tau. M | M space M | dots $
与之前一样，“$dots$”是语言后续扩展的占位符。类型用字母 $tau$ 表示，由如下文法定义：
$ tau ::= alpha | tau -> tau | dots $
其中 $alpha$ 表示类型变量，并假定给定一个可数无限的类型变量集合。这个定义表示，类型 $tau$ 要么是类型变量
$alpha$，要么是箭头类型 $tau_1 -> tau_2$。

== 动态语义

函数参数加上类型标注后，$lambda$-演算的动态语义只需作显而易见的修改，就成为简单类型 $lambda$-演算的动态语义；归约时直接忽略这些标注。值和求值上下文变为：
$ V ::= lambda x : tau. M | dots #h(4em) E ::= [thin] space M | V space [thin] | dots $
_归约关系_ $M_1 --> M_2$ 归纳定义如下：
#rules(
  rule(name: $beta_v$, $(lambda x : tau. M) space V --> [x |-> V] M$),
  rule(name: "Context", $M --> M'$, $E[M] --> E[M']$),
)
显然，简单类型 $lambda$-演算的语义是类型擦除的，下一节（§3.3）将说明这一点。

== 类型系统

在有类型的 $lambda$-演算中，语法上良构的程序并不都被接受——只有良类型的程序才被接受。良类型性定义为一个三元谓词 $Gamma tack M : tau$，称为_定型判断_。

_定型上下文_ $Gamma$（也称类型环境）是一个有限的绑定序列，每个绑定把一个程序变量绑定到一个类型。空上下文记为 $emptyset$。在 $Gamma$ 中加入新绑定，把 $x$ 绑定到 $tau$，所得的定型上下文记作 $Gamma, x : tau$。为避免新绑定与 $Gamma$
中可能出现的其他绑定相混淆，我们不允许定型上下文多次绑定同一个变量。这并不构成限制，因为在源程序中总可以重命名绑定变量，避免名字冲突。于是定型上下文可以看作从程序变量到其类型的有限函数。我们用 $dom(Gamma)$
表示 $Gamma$ 所绑定的变量的集合，用 $Gamma(x)$ 表示 $x$ 在 $Gamma$ 中绑定到的类型 $tau$，后一记号蕴涵 $x$ 属于
$dom(Gamma)$。我们用 $x : tau in Gamma$ 表示 $Gamma$ 把 $x$ 映射到 $tau$，用 $x fresh dom(Gamma)$ 表示
$x in.not dom(Gamma)$。

定型判断由如下推理规则归纳定义：
#rules(
  rule(name: "Var", $Gamma tack x : Gamma(x)$),
  rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
  rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$, $Gamma tack M_1 space M_2 : tau_2$),
)
按照定型上下文良构性的约定，规则 #rule-name("Abs") 的前提隐含假设 $x fresh dom(Gamma)$。这一条件总能满足，因为 $x$ 在表达式 $lambda x : tau. M$ 中是被绑定的，必要时可以重命名。

注意，这一规范极其简单。在简单类型 $lambda$-演算中，该定义是_语法制导的_。也就是说，对一个表达式至多只有一条规则适用；因此，要证明判断 $Gamma tack M : tau$，推导树的形状完全由表达式 $M$ 的形状决定。并非所有类型系统都是如此。

定型推导是一棵证明树，用来见证某个定型判断有效：每个节点都是某条定型规则的一次应用。证明树要么是单个公理节点（即一条没有前提的定型规则），要么由一条定型规则及若干子证明树构成，该规则有几个定型判断前提，就有几棵子树。

例如，下面是复合函数在空环境中的一个_定型推导_，其中 $Gamma$ 代表
$f : tau_1 -> tau_2; g : tau_0 -> tau_1; x : tau_0$。
#rules(
  rule(name: "Abs",
    rule(name: "Abs",
      rule(name: "Abs",
        rule(name: "App",
          rule(name: "Var", $Gamma tack f : tau_1 -> tau_2$),
          rule(name: "App",
            rule(name: "Var", $Gamma tack g : tau_0 -> tau_1$),
            rule(name: "Var", $Gamma tack x : tau_0$),
            $Gamma tack g space x : tau_1$),
          $Gamma tack f space (g space x) : tau_2$),
        $f : tau_1 -> tau_2, g : tau_0 -> tau_1 tack lambda x : tau_0. f space (g space x) : tau_0 -> tau_2$),
      $f : tau_1 -> tau_2 tack lambda g : tau_0 -> tau_1. lambda x : tau_0. f space (g space x) : (tau_0 -> tau_1) -> tau_0 -> tau_2$),
    $emptyset tack lambda f : tau_1 -> tau_2. lambda g : tau_0 -> tau_1. lambda x : tau_0. f space (g space x) : (tau_1 -> tau_2) -> (tau_0 -> tau_1) -> tau_0 -> tau_2$),
)
任取 $tau_0$、$tau_1$ 和 $tau_2$，这一推导都有效。反过来，这个项的每个推导都必定对某些 $tau_0$、$tau_1$ 和 $tau_2$ 具有上述形状。#footnote[译注　原文列举类型参数时漏了 $tau_0$。]

由此可以想到一种类型推断过程：先根据表达式的形状构造推导的形状，再求解类型上的约束，使推导有效。这个寻找可能推导的过程是非形式的，它的形式依据是_反演_引理；该引理说明良类型项的各个子项可以如何定型。

#lemma(name: "定型规则的反演")[
  设 $Gamma tack M : tau$。
  - 若 $M$ 是变量 $x$，则 $x in dom(Gamma)$ 且 $Gamma(x) = tau$。
  - 若 $M$ 是 $M_1 space M_2$，则对某个类型 $tau_2$ 有 $Gamma tack M_1 : tau_2 -> tau$ 且
    $Gamma tack M_2 : tau_2$。
  - 若 $M$ 是 $lambda x : tau_0. M_1$，则 $tau$ 具有形式 $tau_0 -> tau_1$，且
    $Gamma, x : tau_0 tack M_1 : tau_1$。
]

反演引理是一个基本性质，对项作归纳推理时，许多地方都会用到。在我们这个简单的设定中它是平凡的，但明确陈述出来，可以避免在证明中作非形式推理；在更一般的设定中，它可能是一个困难的引理，需要重组定型推导才能证明。

在我们的设定中，定型规则是_语法制导的_，也就是说，对任何给定的良构表达式，至多只有一条定型规则可能适用。于是定型推导树的形状是唯一的，完全由项的形状决定。

此外，在给定的定型上下文中，每个良类型项实际上都只有一个类型，因此它的定型推导也是唯一的。对项的结构直接归纳即可证明。

因此，显式类型的项可以精确而简洁地描述定型推导（定型上下文除外），因为语言的项有具体语法。这样就可以对项作归纳推理；这往往比对定型推导作归纳更轻松，因为项是具体对象，而推导处于数学的元语言之中。

类型检查也因此成为一个平凡的递归函数：对每个表达式，检查唯一的候选定型规则能否正确实例化。

当然，能有语法制导的定型规则，靠的是源项中的类型信息。如果某些类型信息是隐式的，定型推导的唯一性就很容易丧失。在极端情形下，类型可以完全隐式，只出现在定型推导中；此时同一个项会有许多不同的推导。

#[*显式类型还是隐式类型？*] 我们表述的简单类型 $lambda$-演算是_显式类型的_（也称 _Church 风格_），因为抽象的参数都标注了类型。简单类型 $lambda$-演算也可以是_隐式类型的_（也称 _Curry 风格_），即抽象的参数不加标注，就像普通 $lambda$-演算那样。

丢弃类型标注，就可以轻松地把显式类型的表达式翻译为隐式类型的表达式。这称为_类型擦除_。我们用
$ceil(M)$ 表示 $M$ 的类型擦除，它按 $M$ 的结构归纳定义：
$
  ceil(x) & eq.delta x \
  ceil(lambda x : tau. M) & eq.delta lambda x. ceil(M) \
  ceil(M_1 space M_2) & eq.delta ceil(M_1) space ceil(M_2)
$
擦除简单类型 $lambda$-演算的项 $M$ 中的类型标注，得到的是无类型 $lambda$-项 $a$。#footnote[译注　原文此处写作 System #sf[F]。本节给出的擦除定义针对简单类型 $lambda$-演算。]

反过来，能否把隐式类型的表达式转换回显式类型的表达式，也就是重建缺失的类型信息？这等价于为隐式类型的项寻找定型推导，称为_类型重建_（或_类型推断_）。它比单纯检查显式类型项的类型复杂得多——参见类型推断一章（§9）。

#[*无类型语义*] 注意，归约在运行时虽然携带着类型，类型实际上并不参与归约。直观上，项的语义与其类型擦除的语义相同。

形式上则必须更加小心，因为项与其擦除并不处于同一个世界。不过，可以在两种语义之间建立对应，借此说明二者一致。

源项的任何归约步骤，如果都能在无类型语言中由相应的类型擦除重现（正向模拟），并且反过来，类型擦除之后的归约步骤也都能在有类型语言中追溯为相应源项之间的归约步骤（逆向模拟），就称该语义是_无类型的_或_类型擦除的_。形式上，这可以陈述如下：

#lemma(name: "正向模拟")[若 $M_1 --> M_2$，则 $ceil(M_1) --> ceil(M_2)$。]

#lemma(name: "逆向模拟")[
  若 $ceil(M) --> a$，则存在 $M'$ 使得 $M --> M'$ 且 $ceil(M') = a$。
]

用图表示，就是
#let simdiag(direct, caption) = web-drawing(box(width: 2.8cm, height: 3.2cm, {
  let at(x, y, body) = place(top + left, dx: x, dy: y, body)
  dnode(1.4, 0.15, $beta$)
  at(0.3cm, 0.4cm, $M_1$); at(2.0cm, 0.4cm, $M_2$)
  at(0.3cm, 1.8cm, $a_1$); at(2.0cm, 1.8cm, $a_2$)
  dnode(1.4, 2.4, $beta$)
  at(0cm, 1.1cm, $ceil(space)$); at(2.4cm, 1.1cm, $ceil(space)$)
  darrow(0.85, 0.55, 1.95, 0.55, paint: red, dash: if not direct { "dashed" })
  darrow(0.85, 1.95, 1.95, 1.95, paint: blue, dash: if direct { "dashed" })
  darrow(0.5, 0.9, 0.5, 1.7, paint: green.darken(20%), dash: if direct { "dashed" })
  darrow(2.2, 0.9, 2.2, 1.7, paint: green.darken(20%), dash: "dashed")
  at(0cm, 2.75cm, box(width: 2.8cm, align(center, caption)))
}))
#align(center, grid(columns: 2, column-gutter: 4cm,
  simdiag(true)[正向模拟], simdiag(false)[逆向模拟]))

两个引理合起来，就在显式类型的项与隐式类型的项之间建立了_互模拟_。

在这个简单的设定中，两侧的归约步骤一一对应，证明很直接，没有多少趣味；我们将在更一般的 System #sf[F] 中给出证明。一般而言（System #sf[F] 中就会如此），源项上可能有一些归约步骤只涉及类型，在编译后的项上没有对应。此时可以拆分归约关系：$scripts(-->)_iota$ 负责这些在类型擦除上没有对应的步骤，其他步骤（例如
$scripts(-->)_beta$）则会在类型擦除上重现。$iota$-归约必须是终止的（见 §4.4.5 关于 System #sf[F] 互模拟的陈述）。

#exercise(id: "iota", name: "简短但困难")[
  如果存在 $iota$-步骤，前面两个引理应当怎样写？假如 $iota$-归约不终止，可能会发生什么？
]

具有_类型擦除语义_是语言的一个重要性质：语义不依赖于类型，语言的元理论研究因而更简单。这也意味着在运行时可以忽略类型。

要注意，隐式类型的语言并不一定具有类型擦除语义。例如在 #sf[Haskell] 中，类型虽然是推断出来的，却会通过类型类实例的选择左右语义。事实上，#sf[Haskell] 的表层程序要经过 elaboration，翻译到一种有类型的内部语言，类型类在这个过程中被编译掉；内部语言本身才具有类型擦除语义。

== 类型可靠性

人们常用 Milner 的口号来概括类型可靠性：“良类型的表达式不会出错”（“Well-typed expressions do not go wrong”）。怎样形式化地陈述它呢？按定义，若闭项 $M$ 在空环境中具有某个类型 $tau$，则称 $M$ 是_良类型的_。按定义，不可归约的闭项要么是值，要么是_卡住的_。一个闭项要么_收敛_到一个值，要么_发散_，要么归约到一个卡住的项，即_出错_。于是 Milner 的口号有了形式意义：

#theorem(name: "类型可靠性")[良类型的表达式不会出错。]

把_主体归约_（定理 2）和_进展性_（定理 3）结合起来，就证明了类型可靠性。#footnote[译注　原文此处误作“引理 2”“引理 3”。]这种语法证明方法出自 Wright 和
Felleisen (1994)。

#theorem(name: "主体归约")[
  归约保持类型：若 $M_1 --> M_2$，则对任何使 $emptyset tack M_1 : tau$ 成立的类型 $tau$，也有
  $emptyset tack M_2 : tau$。
]

#theorem(name: "进展性")[
  良类型的闭项要么可归约，要么是值：若 $emptyset tack M : tau$，则存在 $M'$ 使得 $M --> M'$，或者 $M$
  是一个值。
]

由进展性可知，_卡住的闭项不可能是良类型的_。#footnote[译注　原文作“no stuck term is well-typed”，未出现“闭”字；按前文“卡住”只针对闭项的定义，此处译作“卡住的闭项”。]我们有时使用进展性的一个等价表述：_良类型的不可归约闭项是值_，_即_若 $emptyset tack M : tau$ 且 $M arrow.r.not$，则 $M$ 是一个值。

=== 主体归约的证明

主体归约的证明是对假设 $M_1 --> M_2$ 作_归纳_，因此每条归约规则对应一种情形。在纯的简单类型
$lambda$-演算中，归约规则只有两条：$beta$-归约和求值上下文下的归约。

==== $beta$-归约保持类型。

在主体归约证明的 $beta$-归约情形中，假设为
$
  (lambda x : tau. M) space V --> [x |-> V] M quad bold((1)) #h(4em)
  emptyset tack (lambda x : tau. M) space V : tau_0 quad bold((2))
$
目标是 $emptyset tack [x |-> V] M : tau_0$ *(3)*。

接下来，我们_分解_假设 (2)：根据反演（引理 1），(2) 的推导必定具有如下形式：
#rules(
  rule(name: "App",
    rule(name: "Abs", $x : tau tack M : tau_0 #h(0.3em) bold((4))$,
      $emptyset tack (lambda x : tau. M) : tau -> tau_0$),
    $emptyset tack V : tau #h(0.3em) bold((5))$,
    $emptyset tack (lambda x : tau. M) space V : tau_0 #h(0.3em) (2)$),
)
我们预期目标 (3) 可由 (4) 和 (5) 得出。事实上，有了下面的引理就能得出结论：

#lemma(name: "值代换")[
  若 $x : tau tack M : tau_0$ 且 $emptyset tack V : tau$，则 $emptyset tack [x |-> V] M : tau_0$。
]

通俗地说，用类型相容的实际参数替换形式参数，类型保持不变。不出所料，这个引理必须适当推广，才能对 $M$ 的定型推导作_结构归纳_来证明：

#lemma(name: "值代换，加强形式")[
  若 $x : tau, Gamma tack M : tau_0$ 且 $emptyset tack V : tau$，则 $Gamma tack [x |-> V] M : tau_0$。
]

只要有一个_弱化_引理（见下文）来处理变量的情形，证明就很直接。（在抽象的情形中，参数的变量名可以——也必须——选得与变量 $x$ 不同。）这就完成了类型保持证明中 $beta$-归约的情形。

#exercise[写出值代换证明的全部细节。]

上面证明 $beta$-归约保持类型时用到的弱化引理是：

#lemma(name: "弱化")[若 $emptyset tack V : tau_1$，则 $Gamma tack V : tau_1$。]

其实只需证明一个简化版本，每次只添加一个绑定，一般情形就是它的推论。不过，这个引理也必须加强。

#remark[
  本课程关心的性质常常需要加强。这些性质针对显式类型的项（或等价地，针对定型推导），用_结构归纳_证明，_即_
  对项（或其推导）的_结构_作_归纳_和情形分析；而判断子项是否良类型时，用到的定型上下文可能比外围项的更大。因此，关于项 $M$ 的性质，不能只对给 $M$ 定型的某个特定上下文成立，而必须对该上下文的所有扩展都成立。
]

#lemma(name: "弱化，加强形式")[
  若 $Gamma tack M : tau$ 且 $y in.not dom(Gamma)$，则 $Gamma, y : tau' tack M : tau$。
]

#proof[
  对 $M$ 作结构归纳，并应用反演引理：

  _情形 $M$ 为 $x$_：此时 $x$ 在 $Gamma$ 中必定绑定到 $tau$，因此在 $Gamma, y : tau'$ 中也绑定到 $tau$。由规则 #rule-name("Var") 得出结论。

  _情形 $M$ 为 $lambda x : tau_2. M_1$_：_不失一般性_，可以选取 $x$ 使得 $x in.not dom(Gamma)$ 且 $x != y$。我们有 $Gamma, x : tau_2 tack M_1 : tau_1$，其中 $tau_2 -> tau_1$ 等于 $tau$。由归纳假设，有
  $Gamma, x : tau_2, y : tau' tack M_1 : tau_1$。由_置换_引理，有
  $Gamma, y : tau', x : tau_2 tack M_1 : tau_1$，再由规则 #rule-name("Abs") 得出结论。

  _情形 $M$ 为 $M_1 space M_2$_：容易。
]

#exercise(id: "weak-app")[写出弱化引理中应用情形的细节。]

#exercise(id: "weak-unstrengthened")[
  尝试证明未加强的版本，看看会在哪里卡住。
]

#lemma(name: "置换引理")[
  若 $Gamma tack M : tau$ 且 $Gamma'$ 是 $Gamma$ 的一个置换，则 $Gamma' tack M : tau$。
]

这个结果是显然的：置换 $Gamma$ 不改变它作为有限函数的解释，而到目前为止，定型规则用到的也只有这一点（以后在 $Gamma$ 中加入类型变量声明时，情况就不再如此）。形式上，证明是对 $M$ 作归纳。

==== 求值上下文下的归约保持类型。

第一个假设是 $M --> M'$ *(1)*；由归纳假设，这一步归约保持类型 *(2)*。第二个假设是
$emptyset tack E[M] : tau$ *(3)*，其中 $E$ 是一个_求值上下文_。目标是 $emptyset tack E[M'] : tau$ *(4)*。

注意，类型检查是_组合式的_：重要的只是洞中子表达式的类型，而不是它的具体形式。下面的组合性引理说的就是这一点。上下文情形可由组合性直接得出，主体归约的证明至此完成。

#lemma(name: "组合性")[
  若 $emptyset tack E[M] : tau$，则存在 $tau'$ 使得：
  - $emptyset tack M : tau'$，并且
  - 对每个满足 $emptyset tack M' : tau'$ 的项 $M'$，有 $emptyset tack E[M'] : tau$。
]

证明是对 $E$ 作情形分析，每种情形都很直接。

#remark[
  非形式地说，上下文 $E$ 本身的类型为 $tau$，$tau'$ 则是其中洞的类型；可以写成伪判断
  $emptyset tack E[tau'] : tau$。（当然，这个判断也可以用形式的定型规则来定义。）
]

=== 进展性的证明 <gloss-typing>

进展性（定理 3）是说，（闭的）良类型项要么可归约，要么是值。证明是对项 $M$ 作_结构归纳_，因此项语法中的每个构造对应一种情形。

在纯 $lambda$-演算中只有三种情形：变量、$lambda$-抽象和应用。变量的情形不会出现，因为变量在空环境中绝不是良类型的。$lambda$-抽象的情形立即成立，因为 $lambda$-抽象是值。剩下的只有应用，我们证明这时 $M$
总是可归约的。

设 $emptyset tack M : tau_1$ 且 $M$ 是应用 $M_1 space M_2$。由定型规则的反演，存在类型 $tau_2$#footnote[译注　原文作“there exist types $tau_1$ and $tau_2$”；$tau_1$ 已在前面给定，此处只保留 $tau_2$。]使得 $emptyset tack M_1 : tau_2 -> tau_1$ 且 $emptyset tack M_2 : tau_2$。由归纳假设，$M_1$ 要么可归约，要么是值 $V_1$。如果 $M_1$ 可归约，由于 $[thin] space M_2$ 是求值上下文，$M$ 也可归约，结论成立。否则，再由归纳假设，$M_2$ 要么可归约，要么是值 $V_2$。如果 $M_2$ 可归约，由于 $V_1 space [thin]$ 是求值上下文，$M$ 也可归约，结论成立。否则，由于 $V_1$ 是类型为 $tau_2 -> tau_1$#footnote[译注　原文此处作 $tau_1 -> tau_2$，与前文 $M_1 : tau_2 -> tau_1$ 不一致，据上下文改正。]的值，根据值的分类（下面的引理 10），它必定是 $lambda$-抽象，因此 $V_1 space V_2$ 是 $beta$-可约式，从而可归约。

有趣的是，这个证明是构造性的，它对应于一个算法：在良类型项中寻找当前活跃的可约式。

在最后一种情形中，我们用到了下面的性质：

#lemma(name: "值的分类")[
  设 $emptyset tack V : tau$。则
  - 若 $tau$ 是箭头类型，则 $V$ 是一个 $lambda$-抽象；
  - $dots$
]

#proof[
  对 $V$ 作情形分析：
  - 若 $V$ 是 $lambda$-抽象，则 $tau$ 必定是箭头类型；
  - $dots$

  不同种类的值，其类型的头部构造子也不同，因此从值的种类到类型头部构造子的这一分类是单射的，可以反过来用：由类型的形状推出值的形状，这恰好就是引理的结论。
]

在纯 $lambda$-演算中，分类是平凡的，因为_每个值都是 $lambda$-抽象_。即使去掉良类型的假设，_即_在无类型 $lambda$-演算中，进展性也成立，因为_闭项绝不会卡住！_#footnote[译注　原文作“no term is ever stuck!”（没有项会卡住！），未限定为闭项；此处加上“闭”字，因为含自由变量的项（如 $x space M$）是不可归约的非值。]

然而，程序设计语言及其类型系统加入新特性后，类型可靠性就不再平凡了。大多数类型可靠性证明并不深，但篇幅庞大。作者们常常想跳过“容易”的情形，但其中可能暗藏陷阱！

这就需要机械化证明：它能确保覆盖所有情形，平凡的情形则应当能自动处理。

#[*警告！*] 有时，两个特性单独来看都是可靠的，_组合_起来却_不可靠_。这很麻烦，因为研究者喜欢孤立地研究每个特性，未必能预见到组合起来会出什么问题。本课程将用 ML 中引用与多态的交互来说明这一点。

事实上，有几种这样的组合已经实现、部署并使用了一段时间，才被发现是不可靠的！例如，SML/NJ 中的
call/cc + 多态（Harper and Lillibridge, 1991），以及 Cyclone 中带存在量化的可变记录（Grossman, 2006）就是如此。

#[*可靠性与完备性*] $lambda$-演算是图灵完备的程序设计语言，因此一个程序是否会出错是_不可判定的_
性质。（这里假定确实可能出错，_即_该演算不是纯 $lambda$-演算；因为如上所述，在 $lambda$-演算中，进展性即使对无类型程序也成立。）因此，_任何可靠且可判定的类型系统都必定是不完备的_，也就是说，它必定会拒绝某些有效的程序。

类型系统可以通过编码相互_比较_，因此有时可以证明一个类型系统比另一个表达力更强。然而，一个类型系统的表达力“在实践中是否足够”，只能用_经验_手段来评估；要作出这种判断，可能需要大量的直觉和经验。

#exercise(id: "typings")[
  主体归约常常表述为“#text(style: "normal")[归约保持 typing]”。项 $M$ 的一个 typing 是使
  $Gamma tack M : tau$ 成立的一对 $(Gamma, tau)$。利用 typing 定义项之间的关系 $subset.eq.sq$，使得
  $M subset.eq.sq M'$ 表示 $M$ 的每个 typing 也都是 $M'$ 的 typing。用关系 $subset.eq.sq$ 重新陈述主体归约并证明它。#footnote[译注　原文作“Define a relation $subset.eq.sq$ on typings such that $M subset.eq.sq M'$ means …”，字面上把关系定义在 typing 上，随后却用它来比较项 $M$ 和 $M'$。此处按其实际用法译出。]
]

== 简单扩展

本节为演算引入一些简单的扩展，主要是添加新的常量和新的原语。这些扩展彼此非常相似，以后在 System #sf[F] 中将看到如何统一处理。

=== 单位类型

这是最简单的扩展之一，只引入一个新类型 $sans("unit")$ 以及该类型的一个常量值 $()$。
$ tau ::= dots | sans("unit") #h(3em) V ::= dots | () #h(3em) M ::= dots | () $
归约规则不变，因为 $()$ 已经是一个值。引入如下定型规则：
#rules(rule(name: "Unit", [], $Gamma tack () : sans("unit")$))

#exercise(id: "unit")[验证类型可靠性仍然成立。]

注意，值的分类引理不再是退化的。

=== 布尔类型

$
  V ::= dots | sans("true") | sans("false") #h(3em)
  M ::= dots | sans("true") | sans("false") | sans("if") M sans("then") M sans("else") M
$
我们只增加一个求值上下文，因为只有条件部分应当归约：
$ E ::= dots | sans("if") [thin] sans("then") M sans("else") M $
特别地，$sans("if") V sans("then") E sans("else") M$ 或 $sans("if") V sans("then") M sans("else") E$ 都不是求值上下文，因为在条件式确定取哪个分支之前，不得对两个分支求值。#footnote[译注　原文把两个上下文都写作 $sans("if") V sans("then") E sans("else") M$，并称两个分支为“$M$ 和 $N$”，此处据上下文改正。]条件一旦成为值，就可以用下面两条新归约规则之一，把条件式归约为相应的分支，丢弃另一个分支：
$
  sans("if") sans("true") sans("then") M_1 sans("else") M_2 --> M_1 #h(4em)
  sans("if") sans("false") sans("then") M_1 sans("else") M_2 --> M_2
$
我们还引入一个新类型 $sans("bool")$ 来对布尔值进行分类。
$ tau ::= dots | sans("bool") $
新的定型规则为：
#rules(
  rule(name: "True", [], $Gamma tack sans("true") : sans("bool")$),
  rule(name: "False", [], $Gamma tack sans("false") : sans("bool")$),
  rule(name: "IfThenElse", $Gamma tack M_0 : sans("bool")$, $Gamma tack M_1 : tau$,
    $Gamma tack M_2 : tau$, $Gamma tack sans("if") M_0 sans("then") M_1 sans("else") M_2 : tau$),
)

#exercise(id: "bool-classif")[
  给出值的分类引理的新情形（无需证明）。验证进展性仍然成立。
]

#exercise(id: "arith")[
  说明如何为 $lambda$-演算加入整数、加法和乘法。（不要求重新检查元理论，只要求像上面处理布尔类型那样，给出语法以及静态和动态语义的改动。）
]

=== 序对

要在简单类型 $lambda$-演算中加入序对，我们按如下方式扩展值、表达式和求值上下文：
$
  i & ::= 1 | 2 & #h(4em) V & ::= dots | (V, V) \
  M & ::= dots | (M, M) | sans("proj")_i M & E & ::= dots | ([thin], M) | (V, [thin]) | sans("proj")_i [thin]
$
注意，序对的分量是从左到右求值的。现阶段语言还是纯的，这一点可以不作规定。不过，以后为语言加入副作用时，就应当把次序固定下来——即使用户本应避免在序对分量的求值中产生副作用。选择从左到右有些任意——但比相反的顺序更直观！

我们引入一条新的归约规则（如果把 $i$ 内联，实际上是两条规则）：
$ sans("proj")_i (V_1, V_2) --> V_i $
引入积类型来对序对进行分类，同时引入两条新的定型规则：
#rules(
  $tau ::= dots | tau times tau$,
  rule(name: "Pair", $Gamma tack M_1 : tau_1$, $Gamma tack M_2 : tau_2$,
    $Gamma tack (M_1, M_2) : tau_1 times tau_2$),
  rule(name: "Proj", $Gamma tack M : tau_1 times tau_2$, $Gamma tack sans("proj")_i M : tau_i$),
)

#exercise(id: "pairs-sr")[验证加入序对后主体归约仍然成立。]

#exercise(id: "pairs-rl")[
  修改语义，使序对从右到左求值。这样是否可靠？是否仍是按值调用？
]

=== 和类型

扩展值、表达式和求值上下文：
$
  M ::= dots | sans("inj")_i M | sans("case") M sans("of") V diamond.small V #h(3em)
  V & ::= dots | sans("inj")_i V \
  E & ::= dots | sans("inj")_i [thin] | sans("case") [thin] sans("of") V diamond.small V
$
引入一条新的归约规则：
$ sans("case") sans("inj")_i V sans("of") V_1 diamond.small V_2 --> V_i space V $
添加和类型来对和进行分类：
$ tau ::= dots | tau + tau $
引入两条新的定型规则：
#rules(
  rule(name: "Inj", $Gamma tack M : tau_i$, $Gamma tack sans("inj")_i M : tau_1 + tau_2$),
  rule(name: "Case", $Gamma tack M : tau_1 + tau_2$, $Gamma tack V_1 : tau_1 -> tau$,
    $Gamma tack V_2 : tau_2 -> tau$,
    $Gamma tack sans("case") M sans("of") V_1 diamond.small V_2 : tau$),
)

#[*注意*] 简单类型 $lambda$-演算有一个性质丧失了：表达式不再有唯一的类型，_即_表达式的类型不再总是由表达式本身决定。不过，在注入中加上类型标注，就可以恢复类型的唯一性：
$ V ::= dots | sans("inj")_i V sans("as") tau $
并相应地修改定型规则和归约规则。#footnote[译注　原文此处仅给出了值的文法 $V ::= dots | sans("inj")_i V sans("as") tau$；完整起见，表达式与求值上下文的文法也应相应加上类型标注，即 $M ::= dots | sans("inj")_i M sans("as") tau$ 与 $E ::= dots | sans("inj")_i [thin] sans("as") tau$。]后一种变体更冗长（因此实践中不采用），但更易于处理，所以元理论研究通常选用它。

#exercise[描述如何在演算中加入 option 类型。]

=== 扩展的模块性

前面三个扩展非常相似。#footnote[译注　原文此处写作“前面三个扩展”，下文亦只列举单位、序对与和类型，漏算了 §3.5.2 的布尔类型。]每个扩展都引入了：
- 一个新的类型构造子，用于对新形状的值进行分类；
- 新的表达式，用于_构造_和_析构_新形状的值；
- 新形式表达式的定型规则；
- 新的归约规则，规定新形状的值如何析构；
- 新的求值上下文，但仅用于在新构造子之下传播归约。

于是，在每种情形中，
- 主体归约仍然成立，因为新的归约规则保持新可约式的类型；
- 进展性仍然成立，因为类型系统保证，新的析构子只能作用于至少适用一条新归约规则的值。

此外，这些扩展是相互独立的：可以单独加入 $lambda$-演算，也可以混合使用。事实上，我们从未对其他扩展（“$dots$”）作过任何假设，唯一的例外是值的分类引理；非形式地说，它要求_其他形状的值具有其他形状的类型_。在我们给出的扩展中显然如此：单位值具有单位类型，序对具有积类型，经注入构造的值具有和类型。

事实上，所有这些扩展都可以看作同一个更一般的扩展的实例，即为 $lambda$-演算加入常量；只要常量的定型规则与归约规则之间满足合理的假设，就可以统一地证明类型可靠性。下一章（§4）将采用这种方法。

=== 递归函数

简单类型 $lambda$-演算中的程序总是终止的。特别地，无类型 $lambda$-演算中的不动点组合子在这里不能定型。#footnote[译注　原文作“fix points of the $lambda$-calculus cannot be typed”，此处按其所指（第 2 章的不动点组合子 $Y$、$Z$）解释性译出。]为了恢复递归，可以按如下方式引入递归函数。在值和表达式中加入一个不动点构造：
$ V ::= dots | mu f : tau. lambda x. M #h(4em) M ::= dots | mu f : tau. lambda x. M $
引入一条新的归约规则来展开递归调用：
$ (mu f : tau. lambda x. M) space V --> [f |-> mu f : tau. lambda x. M][x |-> V] M $
类型_不作_扩展，因为我们已经有函数类型，_即_类型不区分函数和递归函数。引入一条新的定型规则：
#rules(rule(name: "FixAbs", $Gamma, f : tau_1 -> tau_2 tack lambda x : tau_1. M : tau_1 -> tau_2$,
  $Gamma tack mu f : tau_1 -> tau_2. lambda x. M : tau_1 -> tau_2$))
在前提中，类型 $tau_1 -> tau_2$ 既是假设又是目标。这是递归定义的典型特征。

注意，我们在语法上规定只有函数才能递归定义。也可以允许定义递归值。然而，如果递归表达式在语法上不是值，定义起来就更困难，因为它的语义可能没有定义，高效编译也成问题——目前还没有找到好的解决方案。

=== 一个派生构造：let 绑定

let 绑定构造“$sans("let") x : tau = M_1 sans("in") M_2$”可以看作 $beta$-可约式“$(lambda x : tau. M_2) space M_1$”
的语法糖。后者_只能_用如下形状的推导来定型：
#rules(rule(name: "App",
  rule(name: "Abs", $Gamma, x : tau_1 tack M_2 : tau_2$,
    $Gamma tack lambda x : tau_1. M_2 : tau_1 -> tau_2$),
  $Gamma tack M_1 : tau_1$,
  $Gamma tack (lambda x : tau_1. M_2) space M_1 : tau_2$))
因此，下面的_派生规则_对 let 绑定是可靠且_完备的_（派生规则是推导树某个前缀的缩写）：
#rules(rule(name: "LetMono", $Gamma tack M_1 : tau_1$, $Gamma, x : tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let") x : tau_1 = M_1 sans("in") M_2 : tau_2$))
在派生形式 $sans("let") x : tau_1 = M_1 sans("in") M_2$ 中，$M_1$ 的类型必须显式给出；但根据类型的唯一性，这个类型完全由表达式 $M_1$ 决定，因而是冗余的。如果用原始形式 $sans("let") x = M_1 sans("in") M_2$
取代派生形式，就可以使用如下的原始定型规则：
#rules(rule(name: "LetMono", $Gamma tack M_1 : tau_1$, $Gamma, x : tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let") x = M_1 sans("in") M_2 : tau_2$))

#remark[
  不过，原始形式未必是更好的设计选择。派生形式不扩展核心语言，因而更经济，只要可能就应当使用。在显式类型的语言中，尽量减少语言构造的数目，至少与避免多余的类型标注同样重要。此外，去除冗余的类型标注是类型重建的问题，在语言的显式类型版本中不必太在意。
]

#[*顺序执行*] 顺序执行“$M_1; M_2$”是由 let 绑定派生的构造；它可以看作又一种语法糖，展开为
$sans("let") x : sans("unit") = M_1 sans("in") M_2$，其中 $x fresh M_2$。

#exercise[由这一语法糖推出顺序执行的定型规则。]

#[*一个派生构造：let rec*] 构造“$sans("let rec") (f : tau) space x = M_1 sans("in") M_2$”也可以看作“$sans("let") f = mu f : tau. lambda x. M_1 sans("in") M_2$”的语法糖。后者_只能_用如下形式的推导来定型：#footnote[译注　推导中省略了对 $lambda x : tau. M_1$ 应用规则 #rule-name("Abs") 的一步。原文结论中的 $mu f : tau -> tau_2$ 已按前提改正。]
#rules(rule(name: "LetMono",
  rule(name: "FixAbs", $Gamma, f : tau -> tau_1; x : tau tack M_1 : tau_1$,
    $Gamma tack mu f : tau -> tau_1. lambda x. M_1 : tau -> tau_1$),
  $Gamma, f : tau -> tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let") f = mu f : tau -> tau_1. lambda x. M_1 sans("in") M_2 : tau_2$))
因此，下面的_派生规则_是可靠_且_完备的：
#rules(rule(name: "LetRecMono", $Gamma, f : tau -> tau_1; x : tau tack M_1 : tau_1$,
  $Gamma, f : tau -> tau_1 tack M_2 : tau_2$,
  $Gamma tack sans("let rec") (f : tau -> tau_1) space x = M_1 sans("in") M_2 : tau_2$))

== 异常

异常是一种改变正常求值顺序的机制（通常用于发生了某种不正常的情况，但并非一定如此）。

一旦抛出异常，求值就不再照常进行：异常绕过正常的求值规则，沿着求值上下文向上传播，直到遇到某个处理器；处理器收到异常值，求值从那里恢复。如果找不到处理器，异常就到达顶层，求值的结果是该异常，而不是一个值。

由于异常可能打断求值流程，只靠加入新的常量和原语是无法描述它的。

=== 语义

我们为语言加入抛出异常的构造形式和捕获异常的析构形式，并扩展求值上下文：
$
  M ::= dots | sans("raise") M | sans("try") M sans("with") M #h(4em)
  E ::= dots | sans("raise") [thin] | sans("try") [thin] sans("with") M
$
不过，我们并不把 $sans("raise") V$ 当作值，因为它会中止正常的求值顺序。我们另外引入三条归约规则来传播和处理异常：
#rules(
  rule(name: "Raise", $F[sans("raise") V] --> sans("raise") V$),
  rule(name: "Handle-Val", $sans("try") V sans("with") M --> V$),
  rule(name: "Handle-Raise", $sans("try") sans("raise") V sans("with") M --> M space V$),
)
规则 #rule-name("Raise") 把异常在求值上下文中向上传播一层，但不穿过处理器。正因如此，该规则使用的是求值上下文 $F$，它代表除 $sans("try") [thin] sans("with") M$ 之外的任何求值上下文 $E$。

异常的处理则由两条专门的规则负责：规则 #rule-name("Handle-Raise") 把异常值传给处理器；规则
#rule-name("Handle-Val") 去掉包在值外面的处理器。

#[*例*] 设 $K$ 为 $lambda x. lambda y. y$ 且 $M --> V$。我们有如下归约：
$
  & sans("try") K space (sans("raise") M) sans("with") lambda x. x && #h(2.5em) "由" #rule-name("Context") \
  --> & sans("try") K space (sans("raise") V) sans("with") lambda x. x && #h(2.5em) "由" #rule-name("Raise") \
  --> & sans("try") sans("raise") V sans("with") lambda x. x && #h(2.5em) "由" #rule-name("Handle-Raise") \
  --> & (lambda x. x) space V && #h(2.5em) "由" #text(size: 0.7em, fill: luma(90), sym.beta) \
  --> & V
$
特别地，下面的归约序列不成立：$sans("raise") V$ _不是_值，因此 $K space (sans("raise") V)$ 不会归约到 $lambda y. y$：
$
  sans("try") K space (sans("raise") V) sans("with") lambda x. x arrow.r.not
  sans("try") lambda y. y sans("with") lambda x. x --> lambda y. y
$

=== 定型规则

假定异常值有一个固定的类型 $sans("exn")$。新的定型规则为：
#rules(
  rule(name: "Raise", $Gamma tack M : sans("exn")$, $Gamma tack sans("raise") M : tau$),
  rule(name: "Try", $Gamma tack M_1 : tau$, $Gamma tack M_2 : sans("exn") -> tau$,
    $Gamma tack sans("try") M_1 sans("with") M_2 : tau$),
)
这里有一些微妙之处：$sans("raise")$ 把类型为 $sans("exn")$ 的表达式变成异常。与此一致，处理器的类型为 $sans("exn") -> tau$，因为它的参数就是被抛出的 $sans("exn")$ 类型的值。表达式 $sans("raise") M$ 可以具有任何类型，因为当前计算已经中止。在 $sans("try") M_1 sans("with") M_2$ 中，$M_2$ 返回的值必须与 $M_1$ 同类型，因为求值可能走两个分支中的任何一个：$M_1$ 抛出异常时调用处理器，$M_1$ 返回值时直接返回该值。

#[*异常的类型*] $sans("exn")$ 可以选成什么？其实任何类型都可以。选择 $sans("unit")$，异常就不携带任何信息。选择 $sans("int")$，异常就携带一个整数，可用于_例如_报告错误码。选择 $sans("string")$，异常就携带一个字符串，可用于报告错误信息。更好的办法是选择和类型，这样抛出异常时，上述几种都可以任意选用。

这正是 ML 采用的方法。不过，由于异常有哪些并不能事先知道，ML 为异常声明了一个新类型 $sans("exn")$，并允许以后按需向这个和类型添加新的情形。这称为可扩展数据类型。（在 #sf[OCaml] 中，异常类型长期以来是唯一的可扩展数据类型；从 4.02 版起，用户也可以定义自己的可扩展数据类型。）

代价是，以后总可能添加新的情形，因此匹配异常时若没有“捕获其余一切”的分支，就不可能穷尽。注意，虽然可以添加新的构造子，异常的类型在整个程序中却是固定的，即 $sans("exn")$。这对类型可靠性至关重要：这个类型并不随异常一起传递，所以异常的抛出与处理必须在全局上就异常值的类型 $sans("exn")$ 达成一致。

注意，异常构造子必须具有闭类型，因为类型 $sans("exn")$ 没有参数。

#[*类型可靠性*] 既然异常可能未被捕获，类型可靠性该如何陈述？只需说，这是进展性唯一的“例外”：

#theorem(name: "进展性")[
  良类型的不可归约闭项要么是值，要么是未被捕获的异常。#footnote[译注　原文作“A well-typed, irreducible term”，未出现“闭”字；按前提 $emptyset tack M : tau$ 补出。]若 $emptyset tack M : tau$ 且 $M arrow.r.not$，则对某个值 $v$，$M$ 要么是 $v$，要么是 $sans("raise") v$。
]

#exercise(id: "exn-term")[
  有了异常之后，所有良类型的闭程序是否仍然终止？
]

=== 变体 <gloss-latent-effect>

#[*结构化异常*] 上面假定只有一个异常类型，这个类型本身可以是和类型。#footnote[译注　原文作“We have assumed that there is a unique exception, which could itself be a sum type”（我们假定只有唯一一个异常），此处按其所指（唯一的异常类型 $sans("exn")$）译出。]这就模拟了多个异常：每个异常由一个标签标识，不同的异常可以携带不同类型的值。反之，如果把多个异常作为原语，就等于在异常机制内部重新定义和类型；这只会增加复杂性，而没有任何实际收益。

#[*关于未捕获的异常*] 异常在程序中的用法可能差别很大：有些用于致命错误，会中止程序；另一些则可能用在正常计算中，_例如_用于从深层递归调用中快速返回。不过，出现未捕获的异常往往说明程序有错误——即使是用来中止整个程序的异常，通常也必须捕获，以便在退出前报告错误或清理现场。但是，未捕获的异常并不算作应由类型系统检测的静态错误，这也许令人惊讶。

遗憾的是，要检测未捕获的异常，就需要表达力更强的类型系统，而现有的解决方案往往很复杂，收益却有限。因此它们在实践中不常使用。

难点在于处理函数。函数可能在调用时抛出或捕获异常，这种到调用时才发生的效应称为 _latent effect_。要精确分析异常，就必须在函数类型中加入 latent effect，这相当具有侵入性，也会让类型晦涩难懂。

Java 语言会检查未捕获的异常，但程序必须声明这些异常。关于 ML 中未捕获异常的分析，参见 Leroy 和 Pessaux (2000)。

#[*一个小变体*] 异常一旦抛出，就由规则 #rule-name("Raise") 一步一步地传播，直到到达处理器或顶层。语义也可以不这样逐步传播，而是让处理器直接处理项深处的异常。只需把三条归约规则替换为：
#rules(
  rule(name: "Handle-Val'", $sans("try") V sans("with") M --> V$),
  rule(name: "Handle-Raise'", $sans("try") macron(F)[sans("raise") V] sans("with") M --> M space V$),
)
其中 $macron(F)$ 是 $F$-上下文的序列，_即_深度任意、从洞到根的路径上没有异常处理器的求值上下文。这时，未捕获的异常具有形式 $macron(F)[sans("raise") V]$。这种语义也许更直观——但二者是等价的。

#[*带绑定的异常*] Benton 和 Kennedy (2001) 主张把 let 绑定与异常处理合并为一个统一的形式
$sans("let") x = M_1 sans("with") M_2 sans("in") M_3$。首先对表达式 $M_1$ 求值。如果 $M_1$ 返回一个值，就用该值代换 $M_3$ 中的 $x$，如同对 $sans("let") x = M_1 sans("in") M_3$ 求值；否则，_即_如果 $M_1$ 抛出异常
$sans("raise") V$，该异常就由 $M_2$ 处理，如同对 $sans("try") M_1 sans("with") M_2$ 求值。

编程中有一种常见模式，用这一组合形式可以直接写出，否则就没有优雅的写法：#footnote[译注　在本例和下文对应的 OCaml 示例中，原文的函数头末尾均写作 `->`，递归调用的函数名均写作 `read_config`。此处按函数定义的语法和所定义的函数名改正。]
```ocaml
let rec read_config_in_path filename (dir :: dirs) =
  let fd = open_in (Filename.concat dir filename)
  with Sys_error _ -> read_config_in_path filename dirs in
  read_config_from_fd fd
```
正如 Benton 和 Kennedy (2001) 所论证的，这一形式也更适合程序变换。

单独的 let 绑定和单独的异常处理显然都是新组合构造的特例。反过来，用 $sans("let")$ 和 $sans("try")$ 来编码新构造
$sans("let") x = M_1 sans("with") M_2 sans("in") M_3$ 却不那么容易。特别地，它并不等价于 $sans("try") (sans("let") x = M_1 sans("in") M_3) sans("with") M_2$！在后一表达式中，$M_3$ 抛出的异常也会由 $M_2$ 处理，而这并不是我们想要的。

把组合形式编码为简单异常有几种办法，但没有一种可读性好，而且都会带来某种低效。例如，可以用一个和数据类型来指示 $M_1$ 是否抛出了异常：
$
  sans("case") (sans("try") sans("Val") space M_1 sans("with") lambda y. sans("Exc") space y)
  sans("of") (sans("Val"): lambda x. M_3 diamond.small sans("Exc"): M_2)
$
或者，也可以在处理异常时冻结 continuation $M_3$：
$ (sans("try") sans("let") x = M_1 sans("in") lambda(). M_3 sans("with") lambda y. lambda(). M_2 space y) space () $
前一种编码要为和类型的值额外分配内存，后一种要为 continuation 的闭包额外分配内存，这就是低效的来源；把组合形式作为原语，就很容易避免。

#exercise(id: "letwith")[
  形式地描述构造 $sans("let") x = M_1 sans("with") M_2 sans("in") M_3$ 的动态语义。
]

#sf[OCaml] 4.02 版加入了一个类似的构造，可以把异常与模式匹配结合起来。前面的例子现在可以写成：
```ocaml
let rec read_config_in_path filename (dir :: dirs) =
  match open_in (Filename.concat dir filename) with
  | fd -> read_config_from_fd fd
  | exception Sys_error _ -> read_config_in_path filename dirs
```

#exercise(id: "finalize", name: "try finalize")[
  终结器是一段代码，无论求值正常结束还是抛出异常，都应当执行。写一个函数 _finalize_，它接受四个参数 $f$、$x$、$g$ 和
  $y$，返回应用 $f space x$ 的结果，并以 $g space y$ 作为终结代码：_即_无论 $f$ 对 $x$ 的应用是正常结束还是抛出异常，都要先调用 $g space y$，再返回应用的结果。（可以先不用绑定与异常结合的构造来写，再改用这一构造。）#footnote[译注　原文此句末尾多出残缺的“this construct.)”，此处略去。]
]

== 引用

在 ML 的术语中，_引用单元_（也称_引用_）是一块动态分配的内存，其中保存一个值，内容可以随时间改变。引用可以分配并初始化（$sans("ref")$），可以写入（$:=$），也可以读取（$!$）。表达式和求值上下文扩展如下：
$
  M ::= dots | sans("ref") M | M := M | ! M #h(3em)
  E ::= dots | sans("ref") [thin] | [thin] := M | V := [thin] | ! [thin]
$
_引用分配表达式不是值。_假如是值，下面的程序
$ (lambda x : tau. (x := 1; ! x)) space (sans("ref") 3) $
直观上应当得到 1，却会由 $beta$-归约变成
$ (sans("ref") 3) := 1; ! (sans("ref") 3) $
而这个程序直观上得到 3。如何解决这个问题？表达式 $(sans("ref") 3)$ 应当先归约为一个值，即一个新单元的_地址_。也就是说，重要的不只是单元的_内容_，还有单元的地址，因为通过地址的一个副本写入后，以后通过另一个副本读取时应当受到影响。#footnote[译注　原文误作“should not affect”（不应当影响）。结合上文 $(lambda x : tau. (x := 1; ! x)) space (sans("ref") 3)$ 应得 1 的例子，通过同一地址的一个副本进行的写入应当影响之后通过另一个副本进行的读取，此处改正。]

=== 语言定义

形式上，我们在简单类型 $lambda$-演算中加入_内存位置_：#footnote[译注　原文值的文法误作 $V ::= f dots | ell$，多出一个 $f$。]
$ M ::= dots | ell #h(4em) V ::= dots | ell $
内存位置只是一个原子（也就是一个名字）。位置 $ell$ 上的值要通过_内存_（或_存储_）间接取得。内存 $mu$ 是从位置到闭值的有限映射。_格局_是由一个项和一个存储组成的二元组 $M slash mu$。操作语义（见下文）归约的是格局，而不是表达式。

语义维持一个_无悬空指针_不变式：出现在 $M$ 中或 $mu$ 的像中的位置，都属于 $mu$ 的定义域。初始时存储为空；又按照约定，源程序中不能出现内存位置，所以项中不含位置。因此不变式成立。

如果希望从非空存储开始归约，就必须检查初始格局满足_无悬空指针_不变式。由于语义现在归约的是格局，现有的归约规则都要附上一个存储，但这些规则并不触及它：
$
  (lambda x : tau. M) space V slash mu & --> [x |-> V] M slash mu \
  E[M] slash mu & --> E[M'] slash mu' quad "若" M slash mu --> M' slash mu'
$
新增三条归约规则：
$
  sans("ref") V slash mu & --> ell slash mu[ell |-> V] quad "若" ell in.not dom(mu) \
  ell := V slash mu & --> () slash mu[ell |-> V] \
  ! ell slash mu & --> mu(ell) slash mu
$
在后两条规则中，无悬空指针不变式保证了 $ell in dom(mu)$。

类型系统修改如下。扩展类型：
$ tau ::= dots | sans("ref") tau $
引入三条新的定型规则：
#rules(
  rule(name: "Ref", $Gamma tack M : tau$, $Gamma tack sans("ref") M : sans("ref") tau$),
  rule(name: "Set", $Gamma tack M_1 : sans("ref") tau$, $Gamma tack M_2 : tau$,
    $Gamma tack M_1 := M_2 : sans("unit")$),
  rule(name: "Get", $Gamma tack M : sans("ref") tau$, $Gamma tack ! M : tau$),
)
这样就够了吗？上面的设置足以对_源项_作类型检查，但还不能陈述类型可靠性，更不能证明。事实上，有些问题我们还没有回答：内存位置 $ell$ 的类型是什么？格局 $M slash mu$ 何时是良类型的？位置 $ell$ _指向某个类型为 $tau$ 的值时_，具有类型 $sans("ref") tau$。

直观上，这似乎可以用如下形式的定型规则来形式化：
#rules(rule($mu, emptyset tack mu(ell) : tau$, $mu, Gamma tack ell : sans("ref") tau$))
这样，定型判断的形式就成为 $mu, Gamma tack M : tau$。定型判断将不能再_归纳_定义（否则所有循环结构都将是类型错误的），而需要_余归纳_。此外，如果值 $mu(ell)$ 碰巧具有两个不同的类型#footnote[例如，有了和类型（见 §3.5.4），表达式不再有唯一的类型，就可能出现这种情况。] $tau_1$ 和 $tau_2$，那么 $ell$ 就同时具有类型 $sans("ref") tau_1$ 和 $sans("ref") tau_2$。于是可以按类型 $tau_1$ 写入，再按类型 $tau_2$ 读取：这条规则是_不可靠的！_

更简单而且可靠的做法是，在分配内存位置时就固定它的类型。为此我们使用_存储定型_ $Sigma$，它是从位置到类型的有限映射。于是，当 $Sigma(ell) = tau$ 时，位置 $ell$ 就具有类型 $sans("ref") tau$。#footnote[译注　原文作“a location $ell$ has type $sans("ref") tau$ ‘when the store typing $Sigma$ says so.’””（“当存储定型 $Sigma$ 这样规定时”），此处按下面的规则 #rule-name("Loc") 具体写出。]
#rules(rule(name: "Loc", $Sigma, Gamma tack ell : sans("ref") Sigma(ell)$))
定型判断现在的形式是 $Sigma, Gamma tack M : tau$。下面是存储和格局的定型规则，它们保证存储定型为每个已分配的位置指定的类型，与其中的值相符。这里要求 $dom(Sigma) = dom(mu)$。#footnote[译注　原文的 #rule-name("Store") 规则未写出两个定义域必须相等的条件。若 $Sigma$ 可以为未分配的位置指定类型，新分配一个位置时便无法保证下文要求的 $Sigma subset.eq Sigma'$。]
#rules(
  rule(name: "Store", $forall ell in dom(mu), quad Sigma, emptyset tack mu(ell) : Sigma(ell)$,
    $tack mu : Sigma$),
  rule(name: "Config", $Sigma, emptyset tack M : tau$, $tack mu : Sigma$,
    $tack M slash mu : tau$),
)

说明：
- 这是一个_归纳_定义。存储定型 $Sigma$ 既是假设（Loc）又是目标（Store）。循环的存储不成问题。
- 只有“良类型格局”的定义和位置的类型检查才用到存储定型。因此，对源程序作类型检查并不需要存储定型，因为此时存储为空，而空存储在空存储定型下总是良类型的。#footnote[译注　原文作“the empty-store configuration is always well-typed”（空存储的格局总是良类型的）。此处译文改为说空存储本身在空存储定型下良类型：对源程序而言，格局 $M slash emptyset$ 良类型当且仅当 $emptyset, emptyset tack M : tau$。]

=== 类型可靠性

有了存储，现在归约的是格局，因此类型可靠性的陈述要略作修改：

#theorem(name: "主体归约")[
  归约保持类型：若 $M slash mu --> M' slash mu'$ 且 $tack M slash mu : tau$，则 $tack M' slash mu' : tau$。
]

#theorem(name: "进展性")[
  若 $M slash mu$ 是一个良类型的不可归约格局，则 $M$ 是一个值。
]

把规则 #rule-name("Config") 内联后，主体归约也可以重新陈述为：

#theorem(name: "主体归约，展开形式")[
  若 $M slash mu --> M' slash mu'$ 且 $Sigma, emptyset tack M : tau$ 且 $tack mu : Sigma$，则存在 $Sigma'$
  使得 $Sigma', emptyset tack M' : tau$ 且 $tack mu' : Sigma'$。
]

这一陈述是正确的，但_太弱_——用归纳法证明时，有一种情形会失败。我们来看上下文下的归约这一情形。假设为：
$
  M slash mu --> M' slash mu' quad "且" quad Sigma, emptyset tack E[M] : tau quad "且" quad
  tack mu : Sigma
$
假定组合性成立，存在 $tau'$ 使得：#footnote[译注　原文此处漏掉了量词，作“and $M'$,”。]
$
  Sigma, emptyset tack M : tau' quad "且" quad forall M', quad
  (Sigma, emptyset tack M' : tau') => (Sigma, emptyset tack E[M'] : tau)
$
然后，由归纳假设，存在 $Sigma'$ 使得：
$ Sigma', emptyset tack M' : tau' quad "且" quad tack mu' : Sigma' $
到这里_我们卡住了_。上下文 $E$ 在 $Sigma$ 下良类型，而项 $M'$ 在 $Sigma'$ 下良类型，因此无法把二者组合起来。我们缺少一个关键性质：_存储定型随时间增长_。也就是说，虽然可以分配新的内存位置，但_已有位置的类型不会改变_。要形式化这个性质，就要加强主体归约的陈述：

#theorem(name: "主体归约，加强形式")[
  若 $M slash mu --> M' slash mu'$ 且 $Sigma, emptyset tack M : tau$ 且 $tack mu : Sigma$，则存在 $Sigma'$
  使得 $Sigma', emptyset tack M' : tau$ 且 $tack mu' : Sigma'$ _且_
  $Sigma subset.eq Sigma'$。
]

在每一步归约中，新的存储定型 $Sigma'$ 都是先前的存储定型 $Sigma$ 的扩展。扩大存储定型，良类型性保持不变（这是弱化引理的推广）：

#lemma(name: "内存分配下的稳定性")[
  若 $Sigma subset.eq Sigma'$ 且 $Sigma, Gamma tack M : tau$，则 $Sigma', Gamma tack M : tau$。
]

由此可以得到组合性的一个加强版本：

#lemma(name: "组合性")[
  设 $Sigma, emptyset tack E[M] : tau$。则存在 $tau'$ 使得：
  - $Sigma, emptyset tack M : tau'$，
  - 对任意 $Sigma'$ 和 $M'$，若 $Sigma subset.eq Sigma'$ 且 $Sigma', emptyset tack M' : tau'$，则
    $Sigma', emptyset tack E[M'] : tau$。
]

现在我们再来看上下文下的归约这一情形。假设为：
$
  Sigma, emptyset tack E[M] : tau quad "且" quad tack mu : Sigma quad "且" quad
  M slash mu --> M' slash mu'
$
由组合性，存在 $tau'$ 使得：#footnote[译注　原文最后的结论误作 $tau'$，按组合性引理应为 $tau$。]
$
  & Sigma, emptyset tack M : tau' \
  & forall Sigma', forall M', quad (Sigma subset.eq Sigma') => (Sigma', emptyset tack M' : tau')
    => (Sigma', emptyset tack E[M'] : tau)
$
由归纳假设，存在 $Sigma'$ 使得：
$
  Sigma', emptyset tack M' : tau' quad "且" quad tack mu' : Sigma' quad "且" quad
  Sigma subset.eq Sigma'
$
目标立即可得。

#exercise[
  对配备了单位类型、序对、和类型、递归函数、异常和引用的简单类型 $lambda$-演算，证明主体归约和进展性。
]

=== 用单子追踪效应

#sf[Haskell] 走的是另一条路：在类型中把有效应的计算区分出来（Peyton Jones and Wadler, 1993; Peyton Jones, 2009）。
$
  "return" : & alpha -> sans("IO") alpha \
  "bind" : & sans("IO") alpha -> (alpha -> sans("IO") beta) -> sans("IO") beta \
  \
  "main" : & sans("IO") () \
  \
  "newIORef" : & alpha -> sans("IO") (sans("IORef") alpha) \
  "readIORef" : & sans("IORef") alpha -> sans("IO") alpha \
  "writeIORef" : & sans("IORef") alpha -> alpha -> sans("IO") ()
$
除 IO 之外，#sf[Haskell] 还提供了许多其他单子。特别地，ST 单子提供了生命周期受静态控制的引用。

=== 内存释放

在 ML 中，内存释放是隐式的。它必须由运行时系统完成，可能还需要编译器的配合。最常见的技术是_垃圾回收_。一种更具雄心的技术是 ML Kit 中实现的编译期_区域分析_（Tofte et al., 2004）。

由于语义具有_无悬空指针_性质，ML 中引用的类型检查很容易。要把内存释放变成显式操作，同时保持类型可靠性，是可能的，但很困难：这需要对_别名_和_所有权_作推理。相关文献见 Charguéraud 和 Pottier (2008) 中的引用。关于专为显式控制资源而设计的语言 Mezzo，参见
Pottier 和 Protzenko (2013)。这类语言的元理论可能变得相当复杂
（Pottier, 2013）。

#heading(level: 2, numbering: none, outlined: false)[延伸阅读]

关于 $lambda$-演算和简单类型的教科书式介绍，参见 Pierce (2002)。关于语法类型可靠性证明的更多细节，参见
Wright 和 Felleisen (1994)。

#pagebreak(weak: true)
== 省略的证明与习题解答

#solution(id: "iota")[
  见 §4.4.5 中关于 System #sf[F] 的互模拟，特别是引理 21（正向模拟）和引理 22（逆向模拟）。#footnote[译注　原文作“lemmas 21 and ??”，第二个引用残缺，且未注明两个引理的名称；此处据 §4.4.5 补全。]
]

#solution(id: "weak-app")[
  _情形 $M$ 为 $M_1 space M_2$_：由判断 $Gamma tack M : tau$ 的反演，对某个 $tau_2$ 必有
  $Gamma tack M_1 : tau_2 -> tau$ 且 $Gamma tack M_2 : tau_2$。由归纳假设，分别有
  $Gamma, y : tau' tack M_1 : tau_2 -> tau$ 和 $Gamma, y : tau' tack M_2 : tau_2$。应用规则
  #rule-name("App") 得出结论。
]

#solution(id: "weak-unstrengthened")[
  提示：问题出在抽象的情形上。
]

#solution(id: "typings")[
  $ M subset.eq.sq M' <==> forall Gamma, forall tau, (Gamma tack M : tau ==> Gamma tack M' : tau) $
  于是主体归约可以陈述为 $(-->) subset.eq (subset.eq.sq)$。#footnote[译注　原文此处的关系误作 $(subset.sq)$，与上文定义的 $subset.eq.sq$ 不一致，此处改正。]证明如下：
  #proof[
    由于 $(-->)$ 是满足规则 #rule-name("Beta") 和 #rule-name("Context") 的最小关系，只需证明
    $subset.eq.sq$ 也满足规则 #rule-name("Beta") 和 #rule-name("Context")。

    _情形 #rule-name("Beta")_：设 $Gamma tack (lambda x : tau_0. M) space V : tau$。则由代换引理得
    $Gamma tack [x |-> V] M : tau$。

    _情形 #rule-name("Context")_：设 $M subset.eq.sq M'$。我们证明 $E[M] subset.eq.sq E[M']$。设
    $Gamma tack E[M] : tau$。则由组合性得 $Gamma tack E[M'] : tau$。
  ]
]

#solution(id: "unit")[
  形式上，必须重新检查所有证明。置换和弱化等辅助引理照样成立：结构归纳证明中多了单位表达式这一新情形，应用同一条规则 #rule-name("Unit") 即可证明，只是上下文 $Gamma$ 可能不同。

  主体归约的证明无需任何改动。

  在进展性的证明中，闭表达式有一个新情形，_即_ $()$，它恰好是值，因此目标平凡成立。注意，虽然新增的 $()$ 情形用不到值的分类引理，但应用的情形会用到，所以仍需重新检查这个引理。要补全分类引理的证明，只需在省略号处填入新情形：类型为 $sans("unit")$ 的值必定是 $()$。于是仍然可以把分类反过来用。
]

#solution(id: "bool-classif")[
  值的分类引理的新情形是：类型为 $sans("bool")$ 的值必定是一个布尔值，_即_ $sans("true")$ 或
  $sans("false")$ 之一 *(5)*。

  为证明进展性，设 $emptyset tack M : tau$ *(6)*，我们对 $M$ 作结构归纳，证明 $M$ 要么是值，要么可归约。#footnote[译注　原文此处还有一个残缺的编号“(4??)”，此处略去。]我们有两个新情形：

  _情形 $M$ 为 $sans("true")$ 或 $sans("false")$_：两种情况下 $M$ 都是值。

  _情形 $M$ 为 $sans("if") M_0 sans("then") M_1 sans("else") M_2$_：对 (6) 应用定型规则的反演，有
  $emptyset tack M_0 : sans("bool")$、$emptyset tack M_1 : tau$ 和 $emptyset tack M_2 : tau$。如果 $M_0$
  是值，那么由于它的类型是 $sans("bool")$，由 (5) 它必定是 $sans("true")$ 或 $sans("false")$，两种情况下
  $M$ 都可由两条新规则之一归约。否则，由归纳假设，$M_0$ 必定可归约，又因为
  $sans("if") [thin] sans("then") M_1 sans("else") M_2$ 是一个求值上下文，由规则 #rule-name("Context")，$M$ 也可归约。证明完毕。
]

#solution(id: "arith")[
  和布尔类型的情形类似，这里引入整数类型 $sans("int")$ 和可数的整数常量族 $(macron(n))_(n in ZZ)$。#footnote[译注　原文的常量下标取自然数。此处按题意取全体整数，并统一整数常量及乘号的记法。]
  $ V ::= dots | macron(n) #h(4em) M ::= dots | macron(n) | M + M | M times M $
  新增的求值上下文为
  $ E ::= dots | [thin] + M | V + [thin] | [thin] times M | V times [thin] $
  两条归约规则为：
  $
    macron(n) + macron(m) --> overline(n + m) #h(4em) macron(n) times macron(m) --> overline(n times m)
  $
  以及如下定型规则：
  #rules(
    rule(name: "Int", $Gamma tack macron(n) : sans("int")$),
    rule(name: "Plus", $Gamma tack M_1 : sans("int")$, $Gamma tack M_2 : sans("int")$,
      $Gamma tack M_1 + M_2 : sans("int")$),
    rule(name: "Times", $Gamma tack M_1 : sans("int")$, $Gamma tack M_2 : sans("int")$,
      $Gamma tack M_1 times M_2 : sans("int")$),
  )
]

#solution(id: "pairs-sr")[
  主体归约的证明是对归约规则作情形分析。两个投影各有一条新的归约规则，可以统一写为：
  $ sans("proj")_i (V_1, V_2) --> V_i $
  设 $Gamma tack sans("proj")_i (V_1, V_2) : tau$ *(2)*。由定型判断的反演可知，(2) 的推导必以如下形式结束：
  #rules(rule(name: "Proj",
    rule(name: "Pair", $Gamma tack V_1 : tau_1 #h(0.2em) bold((1))$,
      $Gamma tack V_2 : tau_2 #h(0.2em) bold((3))$, $Gamma tack (V_1, V_2) : tau_1 times tau_2$),
    $(2)$))
  其中 $tau$ 即为 $tau_i$。我们必须证明 $Gamma tack V_i : tau_i$，而这正是假设 (1) 或 (3)
  之一。#footnote[译注　原文此处的归约规则缺少右侧的 $V_i$，并误写作“$tau$ 具有形式 $tau_1 -> tau_2$”和“$Gamma tack V scripts(:)_i tau_i$”，假设编号 (2) 误作“(2??)”，此处均已改正。]
]

#solution(id: "pairs-rl")[
  只需把构造序对时的两个求值上下文改为 $(M, [thin])$ 和 $([thin], V)$。#footnote[译注　原文只说“在求值上下文的定义中交换 $M$ 和 $V$”，此处具体写出。]这当然不会破坏可靠性，语义也仍然是按值调用。
]

#solution(id: "exn-term")[
  并非如此。异常可以隐藏所传递的值的类型，因此可以造出从类型上看不出来的递归。

  例如，取类型 $sans("exn")$ 等于 $tau -> tau$，其中 $tau$ 为 $sans("unit") -> sans("unit")$。于是可以定义从 $tau -> tau$ 到 $tau$ 的强制转换及其左逆：
  $
    sans("fold") & = lambda f : tau -> tau. lambda x : sans("unit"). sans("let") z = sans("raise") f sans("in") () \
    sans("unfold") & = lambda f : tau. sans("try") sans("let") z = f space () sans("in") lambda x : tau. x sans("with") lambda y : tau -> tau. y
  $
  对函数值 $f$，$sans("unfold") space (sans("fold") space f)$ 归约到 $f$。#footnote[译注　原文称这两个转换互逆，且未写出本句；此处只需所述的左逆性质，故改译并补出本句说明。]因此，我们可以把项 $omega$ 定义为 $lambda x. (sans("unfold") space x) space x$，而项
  $omega space (sans("fold") space omega)$ 的归约不会终止。
]

#solution(id: "letwith")[
  我们需要一个新的求值上下文：
  $ E ::= dots | sans("let") x = [thin] sans("with") M_2 sans("in") M_3 $
  新增的这个上下文本身能处理异常，所以不属于传播规则中的 $F$。#footnote[译注　这句说明为译者所加，原文没有。另外，原文把新上下文的空穴写作 $E$。这里沿用前文的单层求值上下文记法。]归约规则如下：
  #rules(
    rule(name: "Raise", $F[sans("raise") V] --> sans("raise") V$),
    rule(name: "Handle-Val", $sans("let") x = V sans("with") M_2 sans("in") M_3 --> [x |-> V] M_3$),
  )
  #rules(rule(name: "Handle-Raise",
    $sans("let") x = sans("raise") V sans("with") M_2 sans("in") M_3 --> M_2 space V$))
]

#solution(id: "finalize")[
  ```ocaml
  let finalize f x g y =
    let result = try f x with exn -> g y; raise exn in
    g y; result
  ```
  这也可以更简洁地写成：
  ```ocaml
  let finalize f x g y =
    match f x with
    | result -> g y; result
    | exception exn -> g y; raise exn
  ```
  还有一种写法，终结代码不重复出现，并且可以内联：
  ```ocaml
  type 'a result = Val of 'a | Exc of exn
  let finalize f x g y =
    let result = try Val (f x) with exn -> Exc exn in
    g y;
    match result with Val x -> x | Exc exn -> raise exn
  ```
  代价是要分配一个中间结果。
]
