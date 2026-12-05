#import "../common.typ": *

= 多态与 System #sf[F]

== 多态 <gloss-inhabitant>

_多态_是一个项_同时_具有多个不同类型的能力。多态是_不可或缺的_（Reynolds, 1974）：如果一个列表排序函数与元素的类型无关，那么它应当可以直接应用于整数列表、布尔列表等。简言之，它应当具有多态类型：
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
把 $alpha$ 分别取为整数、布尔等类型，就得到相应的单态_实例_：
$
  (sans("int") -> sans("int") -> sans("bool")) -> sans("list") space sans("int") -> sans("list") space sans("int") #h(2em)
  (sans("bool") -> sans("bool") -> sans("bool")) -> sans("list") space sans("bool") -> sans("list") space sans("bool") #h(2em) dots
$
要在没有多态的情况下达到这一效果，只有两条路：针对每种类型手工复制列表排序函数（_万万不可！_），或使用子类型，宣称该函数可以对元素具有_任意_类型的列表排序：
$ (top -> top -> sans("bool")) -> sans("list") space top -> sans("list") space top $
（类型 $top$ 是所有值的类型，也是所有类型的超类型。）这会导致_信息丢失_，进而需要引入一个不安全的_向下转换_
操作。这正是 Java 在 1.5 版引入泛型之前所采用的方法。

此外，多态看起来几乎是免费的，因为它在简单类型 $lambda$-演算中已经隐式存在。事实上，复合函数的所有类型都具有如下形式：
$ (tau_1 -> tau_2) -> (tau_0 -> tau_1) -> tau_0 -> tau_2 $
其中包括
$ (alpha_1 -> alpha_2) -> (alpha_0 -> alpha_1) -> alpha_0 -> alpha_2 $
后者是主类型，因为实例化其中的变量就能得到其余所有类型。把下面的多态类型赋给该项，
$ forall alpha_0 alpha_1 alpha_2. (alpha_1 -> alpha_2) -> (alpha_0 -> alpha_1) -> alpha_0 -> alpha_2 $
就把多态纳入了类型系统_内部_#footnote[译注　原文漏写了量词绑定的 $alpha_0$。]。

多态是通往_类型抽象_道路上的一步。直观上，如果一个对列表排序的函数具有多态类型
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
那么它对 $alpha$ _一无所知_——它对 $alpha$ 是_参数化的_——因此它必须_抽象地_操作列表元素：它可以随意复制它们，可以把它们作为参数传给比较函数，但不能直接检查它们的结构。简言之，在列表排序函数的代码中，变量 $alpha$
是一个_抽象类型_。

#[*参数性*] 在有多态且无效应的语言中，仅凭类型就能推知具有该类型的项（居留项）的许多性质。例如，多态类型
$forall alpha. alpha -> alpha$ 只有一个居留项，即恒等函数。类似地，列表排序函数的类型
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
给出了一个描述其行为的 _free theorem_！大体上，只要 $f$ 保序，排序就与 $(italic("map") space f)$ 可交换。注意，这个类型有许多居留项（例如按逆序排序的函数，或去除重复项的函数），但它们都满足这个 free theorem。这一现象已由 Reynolds (1983)
和 Wadler (1989; 2007) 等人研究过；Pitts (2000) 给出了基于操作语义的阐述。

#[*_特设_多态与_参数_多态*] 我们先简短地离题一下。“多态”一词可追溯到 Strachey 1967 年的一篇论文（Strachey, 2000），其中区分了_特设多态_和_参数多态_。界定这一区别有两种不同（有时互不相容）的方式：

- 在参数多态中，一个项可以具有多个类型，这些类型都是同一个多态类型的_实例_。例如，$sans("int") -> sans("int")$、$sans("bool") -> sans("bool")$ 等都是 $forall alpha. alpha -> alpha$ 的实例。

  在特设多态中，一个项可以具有一组_互不相关_的类型：$sans("int") -> sans("int") -> sans("int")$、$sans("float") -> sans("float") -> sans("float")$、$dots$，但_不具有_ $forall alpha. alpha -> alpha -> alpha$。

- 在参数多态中，_无类型程序具有良定义的语义。_（想想恒等函数。）类型只被用来排除不安全的程序。

  在特设多态中，无类型程序没有语义：_项的含义可能依赖于它的类型_（例如 $2 + 2$），甚至更糟，_依赖于它的定型推导_（例如 $lambda x. italic("show") space (italic("read") space x)$）。

按照第一种定义，Haskell 的_类型类_（Hudak et al., 2007）是一种（有界的）参数多态：项具有_主（限定）类型方案_，例如
$ forall alpha. sans("Num") space alpha => alpha -> alpha -> alpha $
然而按照第二种定义，类型类是一种特设多态：无类型程序没有语义。题外话到此结束。

== 多态 $lambda$-演算

System #sf[F]（也称多态 $lambda$-演算、二阶 $lambda$-演算、$F_2$）由 Girard (1972) 和 Reynolds (1974)
各自独立定义。

=== 类型与定型规则

我们在简单类型 $lambda$-演算的类型文法中加入多态类型#footnote[译注　原文此式将函数类型的箭头 $->$ 印作 $=>$。]：
$ tau ::= #old($alpha | tau -> tau$) | forall alpha. tau $
项的语法和语义如何扩展？有几种变体，取决于对项采用_隐式类型_还是_显式类型_的表述，以及采用_类型传递_
还是_类型擦除_的语义。

在显式类型的变体中（Reynolds, 1974），有用于引入和消去全称量词的项级构造（我们用灰色重述简单类型
$lambda$-演算原有的规则）：
$ M ::= #old($x | lambda x : tau. M | M space M$) | Lambda alpha. M | M space tau $
我们用 #sf[F] 表示显式类型项的集合。

类型变量被显式绑定，并出现在类型环境中：
$ Gamma ::= #old($emptyset | Gamma, x : tau$) | Gamma, alpha $

#fig(caption: [System #sf[F] 的定型规则])[
  #set text(fill: luma(120))
  #rules(
    rule(name: "Var", $Gamma tack x : Gamma(x)$),
    rule(name: "Abs", $Gamma, x : tau_1 tack M : tau_2$, $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$),
    rule(name: "App", $Gamma tack M_1 : tau_1 -> tau_2$, $Gamma tack M_2 : tau_1$, $Gamma tack M_1 space M_2 : tau_2$),
  )
  #set text(fill: black)
  #rules(
    rule(name: "Tabs", $Gamma, alpha tack M : tau$, $Gamma tack Lambda alpha. M : forall alpha. tau$),
    rule(name: "Tapp", $Gamma tack M : forall alpha. tau$, $Gamma tack M space tau' : [alpha |-> tau'] tau$),
  )
] <fig-sysf>

我们扩展先前关于环境构成的约定：$Gamma, alpha$ 用一个新变量 $alpha$ 扩展 $Gamma$，前提是 $alpha fresh Gamma$，_即_ $alpha$ 既不属于 $Gamma$ 的定义域，也不在其中任何绑定的类型中自由出现#footnote[译注　原文作“既不在 $Gamma$ 的定义域中，也不在其像（image）中”，此处按其含义译出。]。我们还要求环境关于类型变量是封闭的。也就是说，构成
$Gamma, x : tau$ 时要求 $ftv(tau) subset.eq dom(Gamma)$#footnote[译注　原文此式写作 $ftv(T)$，$T$ 即这里的 $tau$。]。这一额外要求只是为了方便：它排除了带有开上下文的判断，从而减少了需要考虑的判断。然而，开上下文总可以通过添加一个由其自由类型变量序列构成的前缀而变成闭的。因此，也可以使用一个较宽松的上下文定义（没有这一要求），差别无关紧要。

环境和类型的良构性可以（递归地）由推理规则定义（规则 #rule-name("WfEnvVar") 依赖于类型的良构性，而规则
#rule-name("WfTypeVar") 依赖于环境的良构性）：
#rules(
  rule(name: "WfEnvEmpty", $tack emptyset$),
  rule(name: "WfEnvTvar", $tack Gamma$, $alpha in.not dom(Gamma)$, $tack Gamma, alpha$),
  rule(name: "WfEnvVar", $Gamma tack tau$, $x in.not dom(Gamma)$, $tack Gamma, x : tau$),
)
#rules(
  rule(name: "WfTypeVar", $tack Gamma$, $alpha in Gamma$, $Gamma tack alpha$),
  rule(name: "WfTypeArrow", $Gamma tack tau_1$, $Gamma tack tau_2$, $Gamma tack tau_1 -> tau_2$),
  rule(name: "WfTypeForall", $Gamma, alpha tack tau$, $Gamma tack forall alpha. tau$),
)
注意规则 #rule-name("WfEnvVar") 中没有前提 $tack Gamma$，因为 $Gamma$ 的良构性已由 $tau$ 在 $Gamma$ 中的良构性递归地蕴涵。类似地，规则 #rule-name("WfTypeVar") 要求 $Gamma$ 的良构性，而规则 #rule-name("WfTypeArrow") 和
#rule-name("WfTypeForall") 则不要求。

在定型规则中，环境的良构性是显式给出还是隐式保留，可以有所选择。

显式良构性是指：凡是结论中的环境或某个类型没有在任何前提中出现的规则，都要加上相应的良构性前提，即：
#rules(
  rule(name: "Var", $x : tau in Gamma$, text(fill: blue, $tack Gamma$), $Gamma tack x : tau$),
  rule(name: "Tapp", $Gamma tack M : forall alpha. tau$, text(fill: blue, $Gamma tack tau'$),
    $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
显式良构性更精确，更适合机械化证明。对于（更）复杂的类型系统也推荐使用它。然而，对 System #sf[F] 来说它有些冗长，容易分散注意力。两种风格实际上是等价的。形式上，我们选择保持良构性隐式。不过，为了说明的目的，我们会在定型规则的定义中标出良构性前提。

=== 语义

我们需要如下关于类型抽象的归约：
#tagged($(iota)$, $(Lambda alpha. M) space tau --> [alpha |-> tau] M$)
接下来需要选择：类型抽象是应当阻断求值，还是允许在其下继续归约。

#[*类型传递语义*] 在 System #sf[F] 的大多数表述中，类型抽象会阻断求值，定义如下：
$
  E ::= #old($[thin] space M | V space [thin]$) | [thin] space tau #h(4em)
  V ::= #old($lambda x : tau. M$) | Lambda alpha. M
$
这是一种_类型传递_语义。事实上，$Lambda alpha. ((lambda y : alpha. y) space V)$ 是一个值，而它的类型擦除
$(lambda y. y) space ceil(V)$ 却不是——还可以进一步归约。

在按值调用的语言中，类型传递语义也许更自然，因为类型抽象恰如值抽象那样阻断求值。

然而，它不符合我们的观点：_无类型语义应当先于类型存在_，类型系统只是一个从行为良好的项中选出子集的谓词；而在类型传递语义中，类型抽象改变了语义。

特别地，它在单态类型与多态类型之间引入了不连续性。例如，设 $L space tau$ 表示列表类型 $sans("list") space tau$，用 $L^2 space tau$、$L^3 space tau$ 分别表示两重、三重列表。设 $f$ 是类型为 $forall alpha. L^2 space alpha -> L space alpha$ 的列表展平原语，$compose$ 是复合函数
$ Lambda alpha_1. Lambda alpha_0. Lambda alpha_2. lambda f : alpha_0 -> alpha_2. lambda g : alpha_1 -> alpha_0. lambda x : alpha_1. f space (g space x) $
那么，由两个展平函数复合而成的单态函数
$ (compose) space (L^3 space sans("int")) space (L^2 space sans("int")) space (L space sans("int")) space (f space sans("int")) space (f space (L space sans("int"))) $
归约为 $lambda x : L^3 space sans("int"). f space sans("int") space (f space (L space sans("int")) space x)$，而它更一般的多态版本#footnote[译注　原文第 55 页的复合函数体及示例的类型实参有误。这里按 $f$ 的类型写出完整的前缀应用，两次展平将三重列表变为一重列表。]
$ Lambda alpha. (compose) space (L^3 space alpha) space (L^2 space alpha) space (L space alpha) space (f space alpha) space (f space (L space alpha)) $
却是不可归约的。这种不连续性令人不安，尤其是在 #sf[ML] 这样的隐式类型语言中：类型推断推出的是最一般的版本，而它的运行效率反而低于适用范围较窄的单态版本。

此外，由于类型传递语义要求值和类型在运行时都存在，它可能导致_机制的重复_。比较类型传递风格（Minamide et al.,
1996）和类型擦除风格（Morrisett et al., 1999）下的保类型闭包转换即可看出。

#[*类型擦除语义*] 为了恢复类型擦除语义（也称_无类型语义_），我们需要允许在类型抽象之下求值：
$
  E ::= #old($[thin] space M | V space [thin]$) | [thin] space tau | Lambda alpha. [thin] #h(4em)
  V ::= #old($lambda x : tau. M$) | Lambda alpha. V
$
相应地，我们只需要一个较弱版本的 $iota$-归约：
#tagged($(iota_v)$, $(Lambda alpha. V) space tau --> [alpha |-> tau] V$)
现在我们有：
$ Lambda alpha. (lambda y : alpha. y) space V --> Lambda alpha. V $
我们将在下面证明，这确实定义了一个类型擦除的语义。

一个表面上的缺点是，类型擦除语义不支持 _typecase_；不过，可以把运行时的_类型描述_视为_值_来模拟 typecase
（Crary et al., 2002）。

相反，_类型擦除_语义有若干优点：它不改变无类型项的语义；它与 #sf[ML] 的语义一致——更一般地，与大多数程序设计语言的语义一致。加入副作用时，它会把困难暴露出来，而类型传递语义则会把这些困难掩盖起来。

出于所有这些原因，我们偏爱类型擦除语义，并在本课程余下部分采用它。注意，我们允许在类型抽象之下求值，是选择类型擦除语义的结果——而不是反过来。

把类型抽象的主体限制为值形式（包括值和变量），就可以调和这两种观点。只有当 $M$ 本身是值形式时，才允许构造 $Lambda alpha. M$。在这一限制下，类型传递语义与类型擦除语义一致。事实上，此时闭的类型抽象总是对值的类型抽象，在类型抽象之下的求值即使被允许也永远用不到。在为语言添加副作用时，我们将采用这一限制来保持类型可靠性。

#[*隐式类型变体与显式类型变体*] 我们给出的是 System #sf[F] 的_显式类型_变体。它更便于元理论研究，而隐式类型版本，特别是其中有趣的 #sf[ML] 子集，在实践中可能更方便使用。幸运的是，显式类型版本的大多数元理论性质都可以转移到隐式类型版本——因此在把理论付诸实践时，不必在另一个设定中重做证明！

=== 带数据类型的扩展 System #sf[F]

System #sf[F] 相当有表达力：它允许对数据结构进行编码。例如，无类型 $lambda$-演算中序对的 Church 编码在
System #sf[F] 中实际上是良类型的：
$
  italic("Pair") & eq.delta Lambda alpha_1. Lambda alpha_2. lambda x_1 : alpha_1. lambda x_2 : alpha_2. Lambda beta. lambda y : alpha_1 -> alpha_2 -> beta. y space x_1 space x_2 \
  italic("proj")_i & eq.delta Lambda alpha_1. Lambda alpha_2. lambda y : forall beta. (alpha_1 -> alpha_2 -> beta) -> beta. y space alpha_i space (lambda x_1 : alpha_1. lambda x_2 : alpha_2. x_i) \
  ceil(italic("Pair")) & eq.delta lambda x_1. lambda x_2. lambda y. y space x_1 space x_2 \
  ceil(italic("proj")_i) & eq.delta lambda y. y space (lambda x_1. lambda x_2. x_i)
$
注意 $italic("proj")_i$ 的定义中使用了一等多态。这在数据类型的编码中是普遍的。

自然数、列表等也都可以编码。

单位类型、序对、和类型_等等_也可以作为原语添加到 System #sf[F] 中。之后我们可以像对简单类型 $lambda$-演算那样处理。然而，我们也可以利用 System #sf[F] 富有表达力的类型系统，以更优雅的方式处理这类扩展：借助多态，我们不必为每个扩展添加新的定型规则。我们可以改为添加一条关于常量的定型规则，并以常量的初始类型环境 $Delta$ 为定义的参数。这样，各种扩展就可以共用同一套元理论证明。

#[*添加原始序对*] 我们先用一个例子来说明数据类型：向 System #sf[F] 添加原始序对。然后我们再推广这一表述，按上面所提示的方式对扩展进行参数化。

我们引入一个元数为 2 的新类型构造子 $(dot times dot)$ 来表示序对的类型：
$ tau ::= #old($alpha | tau -> tau | forall alpha. tau$) | tau times tau $
我们在表达式中加入一个构造子 $(dot, dot)$ 和两个析构子 $sans("proj")_1$ 与 $sans("proj")_2$，各自的签名为：
$
  italic("Pair") : & quad forall alpha_1. forall alpha_2. alpha_1 -> alpha_2 -> alpha_1 times alpha_2 \
  italic("proj")_i : & quad forall alpha_1. forall alpha_2. alpha_1 times alpha_2 -> alpha_i
$
它们构成初始类型环境 $Delta$。我们不需要添加任何新的定型规则，而是在初始环境 $Delta$ 中对程序定型。

这允许形成构造子和析构子的部分应用。因此，值扩展如下：
$
  V ::= dots & | italic("Pair") | italic("Pair") space tau | italic("Pair") space tau space tau | italic("Pair") space tau space tau space V | italic("Pair") space tau space tau space V space V \
  & | italic("proj")_i | italic("proj")_i space tau | italic("proj")_i space tau space tau
$
我们添加如下归约规则（$i$ 取 1 或 2，实为两条）：
#tagged($(delta_(italic("pair")))$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) --> V_i$)
注意，对于良类型的程序，$tau_i$ 与 $tau'_i$ 总是相等的，但归约不会在运行时检查这一点。如果要强制检查，可以把 $delta_(italic("pair"))$
替换为如下规则：
#tagged($(delta'_(italic("pair")))$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau_1 space tau_2 space V_1 space V_2) --> V_i$)
两种语义在良类型项上一致，但在类型错误的项上不同：规则 $delta_(italic("pair"))$ 会无视类型错误继续归约，而 $delta'_(italic("pair"))$ 在同样的地方可能卡住。有趣的是，使用 $delta'_(italic("pair"))$ 简化了主体归约中的证明义务，却给进展性引入了更强的证明义务。

注意，由于序对是通过把序对构造子应用于两个参数来定义的，程序员必须先指明分量的类型，尽管它们可以由参数唯一确定。这比严格必要的写法要冗长一些，但在显式类型的表述中不算问题，因为去除冗余的类型标注是类型重建的任务。

#[*一般方法*] 添加其他数据类型，如布尔、整数、字符串、列表、树_等等_以及它们上面的操作，都可以类似地完成。然而，所有这些扩展都相当相似。因此，我们提出一种向 System #sf[F] 添加常量的一般方法，它可以分别——或同时——实例化为前面的每一种情形：只要常量的动态语义与其静态语义相符（实例化一般方法时必须满足某些要求），扩展的可靠性就会自动随之得出。

设有一组常量，用 $c$ 表示其中任一常量。每个常量都有固定的元数，记为 $sans("arity") (c)$。常量实际上必须划分为构造子（记为 $C$）和析构子（记为 $d$）；此外，我们不允许零元析构子#footnote[零元多态析构子会为保持语义的类型擦除性引入病态情形——却几乎没有回报。]。

在表达式的文法中加入常量 $c$。
$ M ::= #old($x | lambda x : tau. M | M space M | Lambda alpha. M | M space tau$) | c $
构造子与析构子的区别在于：构造子的完全应用是值，而析构子的完全应用不是值——它们必须被归约。常量的部分应用总是值。因此，值的定义如下：
$
  V ::= #old($lambda x : tau. M | Lambda alpha. V$) | C space tau_1 dots tau_i space V_1 dots V_n | d space tau_1 dots tau_j space V_1 dots V_k
$
其中 $n$ 小于或等于 $C$ 的元数，$k$ 严格小于 $d$ 的元数。常量的语义这样给出：为每个析构子 $d$ 指定一个关系 $delta_d$，它由如下形式的
$delta$-规则集合定义#footnote[译注　原文下面规则的左边写作 $V_1 dots V_k$；但上文约定 $k$ 严格小于 $d$ 的元数，而 $delta$-规则针对的是完全应用，故译文改为 $V_1 dots V_n$，其中 $n = sans("arity") (d)$。]：
#tagged($(delta_d)$, $d space tau_1 dots tau_j space V_1 dots V_n --> M$)

设有一组类型构造子，每个构造子都有确定的元数。以 #sf[G] 表示其中任一类型构造子，其元数记为 $sans("arity") (sans("G"))$。类型扩展如下。
$ tau ::= dots | sans("G") space tau_1 dots tau_n $
我们假定类型遵守类型构造子的元数，_即_在表达式 $sans("G") space tau_1 dots tau_n$ 中 $n$ 等于
$sans("arity") (sans("G"))$。

常量的定型由初始类型环境 $Delta$ 给出，它把每个元数为 $n$ 的常量 $c$ 绑定到形如
$forall alpha_1. space dots forall alpha_j. tau_1 -> dots -> tau_n -> tau$ 的类型#footnote[译注　原文此式写作 $forall alpha_1. space dots forall alpha_j. tau_1 -> dots tau_n -> tau$，漏了 $dots$ 后的箭头；下文 $forall alpha_1 dots alpha_p. tau'_1 -> dots -> tau'_q -> tau$ 处同此。]。当 $c$ 是构造子 $C$ 时，我们要求
$tau$ 最顶层的类型构造子不是箭头，而是某个类型构造子 #sf[G]。此时我们称 $C$ 是一个 #sf[G]-构造子。我们要求
$Delta$ 是良构的（在空环境中，因此是封闭的）。常量像变量一样被定型，只是它们的类型在 $Delta$ 中查找：
#rules(rule(name: "Cst", $c : tau in Delta$, text(fill: blue, $tack Gamma$), $Gamma tack c : tau$))
考虑到类型约束，我们可以更精确地刻画良类型的值：在上面的表述中，$i$ 至多是构造子类型方案中量化变量的数目，而且只要 $n$ 非零，$i$ 就等于这个数目。析构子也类似。例如，设构造子 $C$ 和析构子 $d$ 的元数均为 $q$，类型均形如
$forall alpha_1 dots alpha_p. tau'_1 -> dots -> tau'_q -> tau$。对 $C$ 而言，以下各项都是值：
$
  C | C space tau_1 | dots | C space tau_1 dots tau_p | C space tau_1 dots tau_p space V_1 | dots | C space tau_1 dots tau_p space V_1 dots V_q
$
对 $d$ 而言，值最多只能取到第 $q - 1$ 个值实参#footnote[译注　原文此行将析构子 $d$ 写作 $c$。]：
$
  d | d space tau_1 | dots | d space tau_1 dots tau_p | d space tau_1 dots tau_p space V_1 | dots | d space tau_1 dots tau_p space V_1 dots V_(q-1)
$
当然，我们需要一些假设把常量的定型与归约联系起来。

#definition[
  _若 $delta$-归约保持定型并保证原语的进展性，则称它是可靠的。即_
  - _若 $arrow(alpha) tack M_1 : tau$ 且 $M_1 scripts(-->)_delta M_2$，则 $arrow(alpha) tack M_2 : tau$。_
  - _若 $arrow(alpha) tack M_1 : tau$ 且 $M_1$ 具有形式
    $d space tau_1 dots tau_k space V_1 dots V_n$，其中 $n = upright(sans("arity")) (d)$，则存在 $M_2$ 使得 $M_1 scripts(-->)_delta M_2$。_
]

直观上，常量的进展性是说：析构子的定义域至少要像 $Delta$ 中它们的类型所规定的那样大。

我们将在下面证明，$delta$-规则的可靠性足以保证扩展的可靠性。

例如，要添加单位常量，我们只需引入一个类型常量 $sans("unit")$ 和一个元数为 0、类型为 $sans("unit")$ 的构造子
$()$。由于没有添加需要归约的原语，$delta$-归约显然是可靠的。因此，System #sf[F] 用单位类型进行的扩展是可靠的。

#exercise(id: "pairs-cst", name: "作为常量的序对")[
  用常量重新表述 System #sf[F] 的序对扩展。检查 $delta$-规则的可靠性。
]

#exercise(id: "cond-cst", name: "条件式")[
  用常量表示布尔值和条件式。这是可靠的吗？是不是有什么地方不对？你知道如何修正吗？
]

#exercise(id: "list-cst", name: "列表")[
  1) 用常量表述 System #sf[F] 的列表扩展。2) 验证这一扩展的可靠性。
]

#[*用不动点扩展 System #sf[F]*] 按值调用的不动点组合子 $Z$（见 §2）在 System #sf[F] 中不可定型。否则就能构造出不终止的良类型程序，而 System #sf[F] 中所有良类型程序都会终止。

不过，我们可以把不动点作为一个二元原语引入，其类型假设为：
#tagged($in Delta$, $sans("fix") : forall alpha. forall beta. ((alpha -> beta) -> alpha -> beta) -> alpha -> beta$)
归约规则为：
#tagged($(delta_sans("fix"))$, $sans("fix") space tau_1 space tau_2 space V_1 space V_2 --> V_1 space (sans("fix") space tau_1 space tau_2 space V_1) space V_2$)
检查这一扩展的可靠性很直接：进展性由构造即可保证，因为 fix 并不析构值。至于主体归约，设
$Gamma tack sans("fix") space tau_1 space tau_2 space V_1 space V_2 : tau$。由定型规则的反演，$tau$ 必定等于
$tau_2$，$V_1$ 和 $V_2$ 在定型上下文 $Gamma$ 中的类型必定分别为 $(tau_1 -> tau_2) -> tau_1 -> tau_2$ 和
$tau_1$。于是我们可以很容易地构造判断
$Gamma tack V_1 space (sans("fix") space tau_1 space tau_2 space V_1) space V_2 : tau$ 的推导。

#exercise(id: "any", name: "借助数据类型的递归")[
  在 #sf[ML] 中，单构造子数据类型可用于模拟递归类型，即一个类型 $sans("any")$，使得类型为
  $sans("any") -> sans("any")$ 的值可以转换为类型为 $sans("any")$ 的值，反之亦然。给出它在 #sf[ML] 中的定义。把这一扩展描述为添加新的常量。验证 $delta$-规则的可靠性。

  用这一扩展在 #sf[ML] 中定义一个按值调用的不动点算子，其类型为
  $
    ((sans("any") -> sans("any")) -> sans("any") -> sans("any")) -> sans("any") -> sans("any")
  $
  不使用 `let rec` 或隐式递归类型（`-rectypes` 选项）。（关于不动点在 $lambda$-演算中或在带递归类型的
  #sf[ML] 中的定义，参见习题 7。）
]

== 类型可靠性

我们在假定 $delta$-归约可靠的前提下，证明带常量的 System #sf[F] 的类型可靠性。

证明的结构与简单类型 $lambda$-演算的情形相似，由主体归约和进展性得出。主体归约用到以下辅助引理：定型规则的反演（引理 13）、置换（引理 14）、弱化（引理 15）、表达式代换（引理 16）、类型代换（引理 17）以及定型的组合性（引理 18）。

#lemma(name: "定型规则的反演")[
  设 $Gamma tack M : tau$。
  #text(fill: luma(130))[
  - 若 $M$ 是变量 $x$，则 $x in dom(Gamma)$ 且 $Gamma(x) = tau$。
  - 若 $M$ 是 $lambda x : tau_0. M_1$，则 $tau$ 具有形式 $tau_0 -> tau_1$，且
    $Gamma, x : tau_0 tack M_1 : tau_1$。
  - 若 $M$ 是 $M_1 space M_2$，则对某个类型 $tau_2$ 有 $Gamma tack M_1 : tau_2 -> tau$ 且
    $Gamma tack M_2 : tau_2$。
  ]
  - 若 $M$ 是常量 $c$，则 $c in dom(Delta)$ 且 $Delta(c) = tau$#footnote[译注　原文误作 $Delta(x)$。]。
  - 若 $M$ 是 $M_1 space tau_2$，则 $tau$ 具有形式 $[alpha |-> tau_2] tau_1$，且
    $Gamma tack M_1 : forall alpha. tau_1$。
  - 若 $M$ 是 $Lambda alpha. M_1$，则 $tau$ 具有形式 $forall alpha. tau_1$，且 $Gamma, alpha tack M_1 : tau_1$。
]

#lemma(name: "置换")[
  若 $Gamma$ 和 $Gamma'$ 是良构的环境，且一个是另一个的置换，则 $Gamma tack M : tau$ 当且仅当 $Gamma' tack M : tau$#footnote[译注　原文“当且仅当”两侧都写作 $Gamma$。]。
]

#proof[
  形式上，证明是对 $M$ 进行归纳。关键在于观察到：当 $Gamma$ 和 $Gamma'$ 都良构且互为置换时，它们作为部分函数是等价的，_即_它们给出相同的绑定，并且可以以相同的方式扩展。
]

#lemma(name: "弱化")[
  若 $Gamma tack M : tau$ 且 $tack Gamma, Gamma'$，则 $Gamma, Gamma' tack M : tau$。
]

#proof[
  只需在 $Gamma'$ 为 $x : tau'$ 或 $alpha$ 时证明该引理，一般情形由对 $Gamma'$ 长度的归纳得出。对 $M$ 归纳即可同时证明这两种情形。证明与简单类型 $lambda$-演算的情形相似——只是情形更多。值抽象和类型抽象的情形要用到置换引理。更确切地说#footnote[译注　原文本证明中变量名多处混用（$x$/$y$、$M_1$/$M_2$、$alpha$/$beta$，常量情形中把 $c : tau$ 写作 $y : tau$，值抽象情形中把 $Gamma, y : tau_1$ 写作 $Gamma, y : tau$），译文已按上下文统一。]：

  _情形 $M$ 为 $y$_：由定型的反演，判断必定由规则 #rule-name("Var") 推出，因此 $y : tau$ 在 $Gamma$ 中，从而
  $y : tau$ 也在 $Gamma, Gamma'$ 中。于是可由规则 #rule-name("Var") 得出结论。

  _情形 $M$ 为 $c$_：由定型的反演，判断必定由规则 #rule-name("Cst") 推出，因此 $c : tau$ 在 $Delta$ 中，可由规则 #rule-name("Cst") 得出结论。

  _情形 $M$ 为 $lambda y : tau_1. M_1$_：_不失一般性_，我们可以选择与 $Gamma$ 和 $Gamma'$ 不相交的 $y$（*1*）。由定型的反演，判断必定由规则 #rule-name("Abs") 推出，因此 $Gamma, y : tau_1 tack M_1 : tau_2$，其中 $tau$ 为
  $tau_1 -> tau_2$。由于 $Gamma, y : tau_1$ 是良构的，由 (1)，$Gamma, y : tau_1, Gamma'$ 和
  $Gamma, Gamma', y : tau_1$ 都是良构的（*2*）。由归纳假设，有 $Gamma, y : tau_1, Gamma' tack M_1 : tau_2$。利用置换引理和 (2)，有 $Gamma, Gamma', y : tau_1 tack M_1 : tau_2$。由规则 #rule-name("Abs") 得出结论。

  _情形 $M$ 为 $Lambda beta. M_1$_：_不失一般性_，我们可以选择与 $Gamma$ 和 $Gamma'$ 不相交的 $beta$（*3*）。由定型的反演，判断必定由规则 #rule-name("Tabs") 推出，因此 $Gamma, beta tack M_1 : tau_1$，其中
  $forall beta. tau_1$ 等于 $tau$。由于 $Gamma, beta$ 是良构的，由 (3)，$Gamma, beta, Gamma'$ 和
  $Gamma, Gamma', beta$ 都是良构的（*4*）。由归纳假设，有 $Gamma, beta, Gamma' tack M_1 : tau_1$。我们用置换引理得到 $Gamma, Gamma', beta tack M_1 : tau_1$，再由规则 #rule-name("Tabs") 得出结论。

  _情形 $M$ 为 $M_1 space M_2$ 或 $M_1 space tau_1$_：由定型的反演，对前提应用归纳假设，再用
  #rule-name("App") 或 #rule-name("Tapp") 得出结论。
]

#lemma(name: "表达式代换，加强形式")[\
  若 $Gamma, x : tau_0, Gamma' tack M : tau$ 且 $Gamma tack M_0 : tau_0$，则
  $Gamma, Gamma' tack [x |-> M_0] M : tau$。
]

与简单类型 $lambda$-演算一样，我们用任意上下文 $Gamma'$ 加强了该引理。我们还把左侧推广为任意上下文 $Gamma$，并允许用任意表达式 $M_0$ 代入 $x$#footnote[译注　原文写作“任意表达式 $M$”。]，因为这并不会使证明复杂化（而且之后会用到更强的结果）。证明与简单类型 $lambda$-演算的证明相似，只是多了几种情形。#details("proof-expr-subst")

#exercise[写出证明的细节。]

#lemma(name: "类型代换，加强形式")[\
  若 $Gamma, alpha, Gamma' tack M : tau$ 且 $Gamma tack tau_0$，则 $Gamma, theta Gamma' tack theta M : theta tau$，其中 $theta$ 为 $[alpha |-> tau_0]$。
]

与表达式代换一样，我们加强了该引理，并把空环境推广为任意环境，因为这不会使证明复杂化，却能得到更强的结果。这个引理与表达式代换的引理相似。然而，代换还必须作用于环境 $Gamma'$ 和结果类型 $tau$，因为 $alpha$ 可能在其中自由出现。

证明是对 $M$ 进行归纳。有意思的情形是类型抽象和值抽象，这两种情形需要引理的加强形式，即右侧允许有任意定型上下文 $Gamma'$。之后证明就很直接了。#details("proof-type-subst")

#exercise[写出证明的细节。]

#lemma(name: "组合性")[
  若 $Gamma tack E[M] : tau$，则存在一个类型变量序列 $arrow(alpha)$ 和一个类型 $tau'$，使得
  $Gamma, arrow(alpha) tack M : tau'$，并且所有满足 $Gamma, arrow(alpha) tack M' : tau'$ 的 $M'$ 也满足
  $Gamma tack E[M'] : tau$。
]

#proof[
  证明是对 $E$ 进行情形分析。每种情形都很容易。与简单类型 $lambda$-演算的主要区别在于，类型抽象
  $Lambda alpha. E_0$ 的情形需要用类型变量扩展环境。
]

注意 $M'$ 是在用 $arrow(alpha)$ 扩展的上下文 $Gamma$ 中进行类型检查的，因为上下文 $E$ 中的洞可能位于类型抽象之下。我们用记号 $arrow(alpha)$ 表示（可能为空的）类型变量序列。

#theorem(name: "主体归约")[
  归约保持定型。\
  若 $Gamma tack M : tau$ 且 $M --> M'$，则 $Gamma tack M' : tau$。
]

证明是对 $M --> M'$ 的推导进行归纳。利用前面的引理以及 $delta$-归约的主体归约假设，证明是直接的。

#proof[
  对 $M --> M'$ 的推导进行归纳，再对 $Gamma tack M : tau$（*1*）的定型推导进行反演。

  _情形 $(lambda x : tau'. M_1) space V --> [x |-> V] M_1$_：由反演，(1) 的定型推导具有如下形式#footnote[译注　原文此情形标题中写作 $lambda x : tau_1. M_1$，而推导树中写作 $tau'$，译文统一为 $tau'$；下文原文称“值代换引理”（value-substitution Lemma），译文按实际所用的引理 16 译为“表达式代换引理”。]：
  #rules(rule(name: "App",
    rule(name: "Abs", $Gamma, x : tau' tack M_1 : tau #h(0.2em) bold((2))$,
      $Gamma tack (lambda x : tau'. M_1) : tau' -> tau$),
    $Gamma tack V : tau' #h(0.2em) bold((3))$,
    $Gamma tack (lambda x : tau'. M_1) space V : tau #h(0.2em) (1)$))
  把表达式代换引理（引理 16）应用于 (2) 和 (3) 即得到所需结果。

  _情形 $(Lambda alpha. V) space tau_0 --> [alpha |-> tau_0] V$_：由 (1) 的反演，有
  $Gamma, alpha tack V : tau_1$（*4*），其中 $tau$ 为 $[alpha |-> tau_0] tau_1$。把类型代换引理应用于 (4)，即得到所需结果 $Gamma tack [alpha |-> tau_0] V : tau$。

  _情形 $E[M_0] --> E[M'_0]$_：假设是 $M_0 --> M'_0$。设 $Gamma tack E[M_0] : tau$。由组合性，存在某个类型
  $tau_0$ 和类型变量序列 $arrow(alpha)$，使得 $Gamma, arrow(alpha) tack M_0 : tau_0$（*5*），并且对所有满足
  $Gamma, arrow(alpha) tack M'_0 : tau_0$ 的 $M'_0$，有 $Gamma tack E[M'_0] : tau$。因此只需证明
  $Gamma, arrow(alpha) tack M'_0 : tau_0$，而这由对 (5) 应用归纳假设得出。
]

值的分类引理是进展性的关键，需要稍作修改以处理多态类型和构造类型。由于允许在类型抽象之下求值，我们必须在任意类型变量集合 $arrow(alpha)$ 下、而不是在空上下文中陈述该引理。

#lemma(name: "分类")[
  设 $arrow(alpha) tack V : tau$。
  - 若 $tau$ 是箭头类型，则 $V$ 要么是函数，_要么是常量对值的部分应用。_
  - 若 $tau$ 是多态类型，则 $V$ 要么是对值的类型抽象，_要么是常量对类型的部分应用。_
  - 若 $tau$ 是构造类型，则 $V$ 是由构造子构造的值。

  把各个构造子按其关联的类型构造子分组，可以细化最后一种情形：若 $tau$ 最顶层的类型构造子是 #sf[G]，则 $V$ 是用某个
  #sf[G]-构造子构造的值。
]

证明与简单类型 $lambda$-演算的证明相似。

进展性重新陈述如下：

#theorem(name: "进展性，加强形式")[
  良类型、不可归约且没有自由项变量的项是值：若 $arrow(alpha) tack M : tau$ 且 $M arrow.r.not$，则 $M$ 是某个值 $V$。
]

该定理作了加强：定型上下文是类型变量序列 $arrow(alpha)$，而不是空环境。这样就可以通过对 $M$ 进行归纳和情形分析来证明它，主要依靠值的分类引理和 $delta$-归约的进展性假设。

#proof[
  对 $M$ 的定型推导进行归纳。设 $arrow(alpha) tack M : tau$ 且 $M$ 不可归约。

  _情形 $M$ 为 $x$_：这是不可能的，因为 $x$ 在 $arrow(alpha)$ 中不是良类型的。

  _情形 $M$ 为 $c$_：常量本身是值。若它是构造子，部分应用和完全应用都是值。若它是析构子，其元数大于零，故尚未完全应用。#footnote[译注　原文此情形仅作“此时 $M$ 是值（完全应用的构造子或部分应用的析构子），符合预期”；译文将括号中的说明展开为按构造子/析构子分别讨论，并补上了构造子的部分应用。]

  _情形 $M$ 为 $lambda x : tau. M_1$_：此时 $M$ 是一个值，符合预期。#footnote[译注　原文此处复用 $tau$ 作为参数的类型标注，与开头假设 $arrow(alpha) tack M : tau$ 中 $M$ 整体的箭头类型 $tau$ 重名，严谨起见应记为 $tau_0$ 等新变量。]

  _情形 $M$ 为 $M_1 space M_2$_：此时 $arrow(alpha) tack M_1 : tau_2 -> tau$#footnote[译注　原文作 $arrow(alpha) tack M_1 : tau_2 -> tau_1$；按应用规则，结果类型应为 $tau$，故译文改正。]且 $arrow(alpha) tack M_2 : tau_2$。由于 $[thin] space M_2$ 是求值上下文，$M_1$ 不可归约。因此由归纳假设，$M_1$ 是一个值。由于 $M_1 space [thin]$ 此时也是求值上下文，$M_2$ 不可归约。因此由归纳假设，$M_2$ 也是一个值。由于应用 $M_1 space M_2$ 本身不能归约，$M_1$ 不是函数。由于它具有箭头类型，由分类引理，它是常量对值的部分应用。因此 $M$ 本身是常量对值的应用。由于它不能归约，由
  $delta$-规则的进展性假设，它不是析构子的完全应用。因此，它要么是构造子的完全应用，要么是常量对值的部分应用。两种情况下 $M$ 都是值。

  _情形 $M$ 为 $Lambda beta. M_1$_：此时 $arrow(alpha), beta tack M_1 : tau_1$。由于类型抽象是求值上下文，$M_1$ 不可归约。因此由归纳假设，$M_1$ 是一个值，$M$ 也是。

  _情形 $M$ 为 $M_1 space tau_1$_：此时 $arrow(alpha) tack M_1 : forall alpha. tau_2$，且 $tau$ 等于
  $[alpha |-> tau_1] tau_2$。由于类型应用是求值上下文，$M_1$ 不可归约。因此由归纳假设，$M_1$ 是一个值。由于 $M$
  不可归约，$M_1$ 不是类型抽象。由于 $M_1$ 具有多态类型，由分类引理，$M_1$ 是常量 $c$ 对类型的部分应用（因为它不是类型抽象），从而 $M$ 本身也是常量 $c$ 对类型的应用。若 $c$ 是构造子，$M$ 是值；若 $c$ 是析构子，由 $delta$-规则的进展性，它的完全应用可以归约，所以 $M$ 只能是部分应用，同样是值#footnote[译注　原文此处将“构造子”写成了“析构子”。]。
]

#theorem(name: "正规化")[在纯 System #sf[F] 中，归约总会终止。]

这对任意归约都成立，而不仅仅对按值调用归约成立。这是一个困难的证明，它推广了简单类型 $lambda$-演算的证明方法。它源自 Girard (1972)（另见 Girard et al. (1990)）。

== 类型擦除语义

前面给出的是 System #sf[F] 的显式类型变体。本节验证其语义允许擦除类型。因此，System #sf[F] 有一个隐式类型的表述。

=== 隐式类型 System #sf[F]

System #sf[F] 的隐式类型版本可以如下定义。项的语法和动态语义沿用带常量的无类型 $lambda$-演算。我们只接受其中能由 #sf[F] 中的良类型项经类型擦除得到的项。

我们用 $ceil(sans("F"))$ 表示隐式类型项的集合，用 #sf[F] 表示显式类型项的集合。我们用字母 $a$、$v$ 和 $e$ 表示隐式类型的项、值和求值上下文，沿用无类型 $lambda$-演算的记号。

#fig(caption: [隐式类型 System #sf[F] 的定型规则。#footnote[译注　原文图题误作“explicitly-typed”（显式类型）；图中规则作用于无标注项，应为隐式类型。]])[
  #rules(
    rule(name: "iF-Var", $Gamma tack x : Gamma(x)$),
    rule(name: "iF-Cst", $Gamma tack c : Delta(c)$),
    rule(name: "iF-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "iF-App", $Gamma tack a_1 : tau_2 -> tau_1$, $Gamma tack a_2 : tau_2$,
      $Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "iF-Tabs", $Gamma, alpha tack a : tau$, $Gamma tack a : forall alpha. tau$),
    rule(name: "iF-Tapp", $Gamma tack a : forall alpha. tau$, $Gamma tack a : [alpha |-> tau_0] tau$),
  )
] <fig-if>

项的集合也可以用直接作用于无标注项的定型规则来刻画。它们是把 #sf[F] 的定型规则中项里的类型信息全部去掉而得到的，列于#ref(<fig-if>)。我们用前缀 #rule-name("iF-") 把它们与显式 System #sf[F] 的定型规则区分开来。

不出所料，由于擦除了项中的类型信息，引入和消去全称量词的规则不再是语法制导的。

#remark[
  注意，在规则 #rule-name("iF-Tabs") 的前提中显式引入变量 $alpha$，由于关于类型环境构成的假设，隐含了一个附加条件
  $alpha fresh Gamma$。#footnote[译注　本注记中原文两处称规则 Tabs，下文又称 Tabs-Bis；所指实为#ref(<fig-if>)中的隐式定型规则，译文统一写作 #rule-name("iF-Tabs") 与 #rule-name("iF-Tabs-Bis")。]

  在隐式类型 System #sf[F] 中，就像在 #sf[ML] 中一样，在定型上下文中引入类型变量这一步常常是隐式的。（在
  System #sf[F] 的某些扩展中，类型变量可能带有 kind 或界，必须显式引入。）如果省略类型变量的显式声明，就需要在规则
  #rule-name("iF-Tabs") 上加一个显式的附加条件，如下所示：
  #rules(rule(name: "iF-Tabs-Bis", $Gamma tack a : tau$, text(fill: blue, $alpha fresh Gamma$),
    $Gamma tack a : forall alpha. tau$))
  省略这一附加条件会导致_不可靠_。下面第一棵推导树为任意类型间的强制转换（#sf[OCaml] 中的 `Obj.magic`）定型。第二棵树在显式类型系统中给出了相应的推导，错误出在使用了非良构的上下文。记 $Gamma_0 = alpha_1, alpha_2$，$N = (Lambda alpha_1. x) space alpha_2$。#footnote[译注　原文第二棵树省略了项中的类型抽象和类型应用，且颠倒了结论中 $x$ 和 $alpha_1$ 的位置。这里补全了显式项和外层类型变量的上下文（引入 $Gamma_0$ 与 $N$），并把两棵树根部的规则名（原文分别为 iF-Tabs-Bis 与 Tabs）加上上标 2，表示连用两次。原文此句作“下面左侧是一个类型强制转换（#sf[OCaml] 中的 _Obj.magic_）的定型推导，它等价于使用非良构的上下文（右侧）”，译文按两棵树的内容改写。]
  #rules(
    rule(name: [iF-Tabs-Bis#super[2]],
      rule(name: "iF-Abs",
        rule(name: "iF-Tapp",
          rule(name: "Broken iF-Tabs",
            rule(name: "iF-Var", [], $x : alpha_1 tack x : alpha_1$),
            $x : alpha_1 tack x : forall alpha_1. alpha_1$),
          $x : alpha_1 tack x : alpha_2$),
        $emptyset tack lambda x. x : alpha_1 -> alpha_2$),
      $emptyset tack lambda x. x : forall alpha_1. forall alpha_2. alpha_1 -> alpha_2$),
    rule(name: [Tabs#super[2]],
      rule(name: "Abs",
        rule(name: "Tapp",
          rule(name: "Broken Tabs",
            rule(name: "Broken Var", [], $Gamma_0, x : alpha_1, alpha_1 tack x : alpha_1$),
            $Gamma_0, x : alpha_1 tack Lambda alpha_1. x : forall alpha_1. alpha_1$),
          $Gamma_0, x : alpha_1 tack N : alpha_2$),
        $Gamma_0 tack lambda x : alpha_1. N : alpha_1 -> alpha_2$),
      $emptyset tack Lambda alpha_1. Lambda alpha_2. lambda x : alpha_1. N : forall alpha_1. forall alpha_2. alpha_1 -> alpha_2$),
  )
  一个有用的直觉是：判断 $Gamma tack a : tau$ 对应于逻辑断言 $forall macron(alpha). (Gamma => (a : tau))$，其中
  $macron(alpha)$ 是该判断的自由类型变量，以任意顺序排列。按这种观点，#rule-name("iF-Tabs-Bis") 对应于公理：
  #tagged([若 $alpha fresh P$], $forall alpha. (P => Q) quad equiv quad P => (forall alpha. Q)$)
  没有附加条件时，这一等价显然不成立。
]

下面的引理说明 $ceil(sans("F"))$ 的两种定义——或者等价地，隐式类型 System #sf[F] 与显式类型 System #sf[F] 的两个类型系统——是一致的。证明是直接的。

#lemma[
  在隐式类型 System #sf[F] 中 $Gamma tack a : tau$，当且仅当存在一个擦除为 $a$ 的显式类型表达式 $M$ 使得
  $Gamma tack M : tau$。
]

例如，令 $a_0 = lambda f x y. (f space x, f space y)$，这是 $ceil(sans("F"))$ 中的一个项。一个带有显式类型抽象和标注的版本是：
$
  #text(fill: blue, $Lambda alpha_1. Lambda alpha_2.$) lambda f #text(fill: blue, $: alpha_1 -> alpha_2$). lambda x #text(fill: blue, $: alpha_1$). lambda y #text(fill: blue, $: alpha_1$). (f space x, f space y)
$
不出所料，这个项具有多态类型：
$
  tau_1 eq.delta #text(fill: blue, $forall alpha_1. forall alpha_2.$) (alpha_1 -> alpha_2) -> alpha_1 -> alpha_1 -> alpha_2 times alpha_2
$
也许更令人惊讶的是，这个无类型项还可以用另一种方式加上标注：
$
  #text(fill: blue, $Lambda alpha_1. Lambda alpha_2.$) lambda f #text(fill: blue, $: forall alpha. alpha -> alpha$). lambda x #text(fill: blue, $: alpha_1$). lambda y #text(fill: blue, $: alpha_2$). (f space #text(fill: blue, $alpha_1$) space x, f space #text(fill: blue, $alpha_2$) space y)
$
这个项具有多态类型：
$
  tau_2 eq.delta forall alpha_1. forall alpha_2. (#text(fill: blue, $forall alpha. alpha -> alpha$)) -> alpha_1 -> alpha_2 -> alpha_1 times alpha_2
$
这就引出一个问题：两个类型 $tau_1$ 和 $tau_2$ 哪一个更一般？类型 $tau_1$ 要求第二和第三个参数具有共同的类型，而类型 $tau_2$ 要求第一个参数是多态的。

#exercise(id: "distrib", name: "序对映射的两个不可比类型")[
  找出两个项 $a_1$ 和 $a_2$，使得 $a_1$ 具有类型 $tau_1$ 但不具有类型 $tau_2$，而 $a_2$ 则相反。（只需给出项
  $a_1$ 和 $a_2$，不必证明它们各自具有或不具有相应的类型。）
]

这表明两个类型不可比较，即_任何一个都不能是另一个的实例_#footnote[译注　习题 30 的原标题为“Distrib pair, disjoint types”（序对分配，不相交的类型），但项 $a_0$ 同时具有这两个类型，二者并非不相交，故译文改题为“序对映射的两个不可比类型”；习题 31 的原标题“Distrib pair in $F^omega$”相应译为“$sans("F")^omega$ 中的序对映射”。]。

直观上，可以在语义上把一个闭类型看作（_即_解释为）该类型的项的集合，把实例关系看作类型之间的包含关系。按照这一观点，$tau_1$ 和 $tau_2$ 确实是不可比较的。这并不意味着 $a_0$ 没有主类型：可能存在一个类型 $tau_0$，它包含 $a_0$，并且包含于 $tau_1$ 和 $tau_2$（的解释）的交集之中。事实上，在 System $sans("F")^omega$ 这样更丰富的系统中就可以做到这一点。

#exercise(id: "distrib-fw", name: [$sans("F")^omega$ 中的序对映射])[
  仅当你了解 System $sans("F")^omega$ 时：在 System $sans("F")^omega$ 中为 $a_0$ 找一个比 $tau_1$ 和 $tau_2$ 都更一般的类型 $tau_0$，_即_由它可以通过规则 #rule-name("Inst-Gen") 得到 $tau_1$ 和 $tau_2$。
]

=== 类型实例 <gloss-retyping-context>

为了进行形式推理，我们必须首先定义 $tau_2$ 是 $tau_1$ 的一个_实例_——或者等价地，$tau_1$ _比 $tau_2$ 更一般_——是什么意思。可以有多种定义。在 System #sf[F] 中，_是一个实例_通常由如下规则定义：
#rules(rule(name: "Inst-Gen", $arrow(beta) fresh forall arrow(alpha). tau$,
  $forall arrow(alpha). tau <= forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$))
注意 $arrow(alpha)$ 和 $arrow(beta)$ 代表（可能为空的）类型变量序列。可以证明，若 $tau_1 <= tau_2$，则任何具有类型 $tau_1$ 的项也具有类型 $tau_2$；也就是说，在隐式类型版本中如下规则是_可容许的_#footnote[如果添加一条规则不改变判断的有效性，则称该规则是_可容许的_。也就是说，它可能只是为已经有效的判断提供更多推导。]：
#rules(rule(name: "Sub", $Gamma tack a : tau_1$, $tau_1 <= tau_2$, $Gamma tack a : tau_2$))
也许令人惊讶，在我们对 System #sf[F] 的表述中，该规则并不是_可推导的_#footnote[如果一条规则可以被具有相同前提和结论的一棵子推导树所替代，则称该规则是_可推导的_。]。尽管我们有如下推导，
#rules(rule(name: [Gen#super[$*$]],
  rule(name: [Inst#super[$*$]], $Gamma, arrow(beta) tack a : forall arrow(alpha). tau$,
    $Gamma, arrow(beta) tack a : [arrow(alpha) |-> arrow(tau)] tau$),
  $Gamma tack a : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$))
但前提 $Gamma, arrow(beta) tack a : forall arrow(alpha). tau$ 只能通过应用弱化，由假设 $Gamma tack a : forall arrow(alpha). tau$ 得到（可以先重命名绑定变量，使 $arrow(beta)$ 对 $Gamma$ 也新鲜，从而保证扩展后的环境良构）。否则，若不先弱化而仅在 $Gamma$ 中实例化，所用类型 $arrow(tau)$ 未必像规则 #rule-name("Inst") 所要求的那样良构，因为它们可能含有 $arrow(beta)$ 中的变量。#footnote[译注　原文把环境的良构性归于规则 #rule-name("Gen")（实为 #rule-name("Inst-Gen")）的附加条件 $arrow(beta) fresh forall arrow(alpha). tau$，此处补上对 $Gamma$ 取新鲜变量的要求，正如下文的条件 (6) 所示；后句要求 $arrow(tau)$ 良构的规则原文亦误作 #rule-name("Gen")，实为实例化规则 #rule-name("Inst")，译文已改正。]

然而，在一个不在 $Gamma$ 中显式引入类型变量的 System #sf[F] 版本中，_类型_变量的弱化会是内建的、隐式的，规则
#rule-name("Sub") 就会变成可推导的。（这表明可推导性的概念有些脆弱，因为它依赖于规则的表述方式。）

我们也可能想知道实例关系在显式类型 System #sf[F] 中的对应物是什么。设 $Gamma tack M : tau_1$ 且
$tau_1 <= tau_2$。我们如何把 $M$ 看作具有类型 $tau_2$？由于显式类型的项具有唯一类型，类型为 $tau_1$ 的项 $M$
本身不能同时具有类型 $tau_2$。然而，我们可以用一个 _retyping context_ 包裹 $M$，把类型为 $tau_1$ 的项变换为类型为
$tau_2$ 的项。由于 $tau_1 <= tau_2$，类型 $tau_1$ 和 $tau_2$ 必定分别具有形式 $forall arrow(alpha). tau$ 和
$forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$，其中 $arrow(beta) fresh forall arrow(alpha). tau$。_不失一般性_，我们可以假定 $arrow(beta) fresh Gamma$ (6)，因为通过对绑定变量 $arrow(beta)$ 重命名总能满足这一点。于是我们有左侧的伪推导（其中弱化引理被用作伪定型规则 #rule-name("Weakening")），它可以缩写为右侧给出的可容许定型规则 #rule-name("Sub")。
#align(center, grid(columns: 3, column-gutter: 1.5em, align: horizon,
  rule(name: [Tabs#super[$*$]],
    rule(name: [Tapp#super[$*$]],
      rule(name: "Weakening", $Gamma tack M : forall arrow(alpha). tau$,
        rule(name: $(6)$, $arrow(beta) fresh forall arrow(alpha). tau$, $arrow(beta) fresh Gamma$),
        $Gamma, arrow(beta) tack M : forall arrow(alpha). tau$),
      $Gamma, arrow(beta) tack M space arrow(tau) : [arrow(alpha) |-> arrow(tau)] tau$),
    $Gamma tack Lambda arrow(beta). M space arrow(tau) : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$),
  $lr(#box(height: 2.6cm) \})$,
  [可容许规则：
    #v(0.5em)
    #rule(name: "Sub", $Gamma tack M : forall arrow(alpha). tau$,
      text(fill: blue, $arrow(beta) fresh forall arrow(alpha). tau$),
      $Gamma tack Lambda arrow(beta). M space arrow(tau) : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$)],
))
在 #sf[F] 中，我们更愿意把子类型写成判断 $Gamma tack tau_1 <= tau_2$ 而不是二元关系 $tau_1 <= tau_2$，同时表示
$Gamma tack tau_1$ 和 $Gamma tack tau_2$，从而同时跟踪类型的良构性。

在前面的例子中，子类型判断 $Gamma tack tau_1 <= tau_2$ 由包裹上下文 $Lambda arrow(beta). [thin] space arrow(tau)$
见证。由于这个上下文只由类型抽象和类型应用组成，它只改变放入洞中的项的类型而不改变其行为，因此称为 _retyping context_。更一般地，我们可以允许在表达式外面任意包裹类型抽象和类型应用。与例子中一样，它们永远不改变类型擦除。因此 retyping context 由如下文法定义：
$ cal(R) ::= [thin] | Lambda alpha. cal(R) | cal(R) space tau $
（注意这里的 retyping context 可以任意深，这与前面定义的单结点求值上下文 $E$ 不同。）

我们也可以为 retyping context 定义定型判断 $Gamma tack cal(R)[tau_1] : tau_2$：当 $x$ 对 $Gamma$ 和 $cal(R)$ 都新鲜#footnote[译注　原文仅要求“$x$ 不出现在 $cal(R)$ 中”；译文补上了对 $Gamma$ 新鲜的条件，以保证 $Gamma, x : tau_1$ 良构。]时，令此判断等价于 $Gamma, x : tau_1 tack cal(R)[x] : tau_2$。也可以用原始定型规则直接定义这个判断。由定型的组合性可得_若 $Gamma tack M : tau_1$ 且 $Gamma tack cal(R)[tau_1] : tau_2$，则 $Gamma tack cal(R)[M] : tau_2$。_

现在我们可以基于 retyping context 给出子类型的另一个等价定义：$Gamma tack tau_1 <= tau_2$ _当且仅当存在一个 retyping context
$cal(R)$ 使得 $Gamma tack cal(R)[tau_1] : tau_2$。_

注意 retyping context（_例如_类型实例）只能改变最外层的多态。特别地，它们不能削弱函数的结果类型，也不能加强其参数的类型。

=== System $sans("F")_eta$ 中的 type containment <gloss-type-containment>

Type containment 是 Mitchell (1988) 引入的另一种更有表达力的语法实例概念，它还能变换类型的内部结构。它可以用如下规则在语法上定义：
#rules(
  rule(name: "Inst-Gen", $arrow(beta) fresh forall arrow(alpha). tau$,
    $forall arrow(alpha). tau <= forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$),
  rule(name: "Distributivity",
    $forall alpha. (tau_1 -> tau_2) <= (forall alpha. tau_1) -> (forall alpha. tau_2)$),
  rule(name: "Congruence-→", $tau_2 <= tau_1$, $tau'_1 <= tau'_2$,
    $tau_1 -> tau'_1 <= tau_2 -> tau'_2$),
)
#rules(
  rule(name: "Congruence-∀", $tau_1 <= tau_2$, $forall alpha. tau_1 <= forall alpha. tau_2$),
  rule(name: "Transitivity", $tau_1 <= tau_2$, $tau_2 <= tau_3$, $tau_1 <= tau_3$),
)
有了这个更大的实例关系，规则 #rule-name("Sub") 就不再是可容许的——因为它允许对更多的项定型。不过，它仍然是可靠的。也就是说，把规则 #rule-name("Sub") 作为原始定型规则加入并不破坏类型可靠性。得到的类型系统称为 System $sans("F")_eta$，因为它也是
System #sf[F] 在 $eta$-展开下的闭包；也就是说，一个项属于 System $sans("F")_eta$ 当且仅当它是 System #sf[F] 中某个项的 $eta$-变换。

#exercise(id: "containment")[
  1) 证明当 $alpha in.not ftv(tau)$ 时 $forall alpha. tau equiv tau$。2) 证明规则 #rule-name("Distributivity")
  可以替换为较弱的规则：
  #rules(rule(name: "Distrib-Right", $alpha in.not ftv(tau_1)$,
    $forall alpha. (tau_1 -> tau_2) <= tau_1 -> (forall alpha. tau_2)$))
]

人们可能会问，System $sans("F")_eta$ 给 System #sf[F] 带来了什么新东西。考虑 $ceil(sans("F"))$ 中的恒等函数
_id_；它具有类型 $tau_(italic("id")) eq.delta forall alpha. alpha -> alpha$#footnote[译注　原文未定义记号 $tau_(italic("id"))$，只在下面的式子中直接使用；译文在此处补出其定义。]，但也具有许多其他不可比较的类型。例如，它具有类型
$(forall alpha. alpha) -> forall alpha. alpha -> alpha$——尽管这一类型的函数永远无法被应用，因为不存在类型为
$forall alpha. alpha$ 的值可以作为参数传入；它还具有更有意思的类型
$forall alpha. (forall alpha. alpha -> alpha) -> (alpha -> alpha)$。这些类型在 $ceil(sans("F"))$ 中不可比较，但在
System $sans("F")_eta$ 中变得可比较。例如，在 System $sans("F")_eta$ 中，我们有：
$
  tau_(italic("id")) <= mat(delim: "(",
    (forall alpha. alpha) -> (forall alpha. alpha), <=, (forall alpha. alpha) -> tau_(italic("id"));
    forall beta. (beta -> beta) -> (beta -> beta), <=, forall beta. tau_(italic("id")) -> (beta -> beta))
  <= forall beta. (forall alpha. alpha) -> (beta -> beta)
$
类型 $forall alpha. alpha -> alpha$ 实际上是 _id_ 在 System $sans("F")_eta$ 中的主类型。类似地，下面定义的函数 _ch_
在 System $sans("F")_eta$ 中有主类型：
$
  italic("ch") quad eq.delta quad lambda x. lambda y. sans("if") space M space sans("then") space x space sans("else") space y
  quad : quad forall beta. beta -> beta -> beta
$
然而，许多表达式在 System $sans("F")_eta$ 中仍没有最一般的类型。为了看清困难所在，考虑 _ch_ 对 _id_ 的应用 _chid_。它如何被定型？如果我们保持 _id_ 为多态，那么 _chid_ 的类型为
$(forall alpha. alpha -> alpha) -> (forall alpha. alpha -> alpha)$，记为 $tau_1$；反之，如果我们实例化 _id_，那么
_chid_ 的类型为 $forall alpha. (alpha -> alpha) -> (alpha -> alpha)$，记为 $tau_2$——就像在 #sf[ML] 中类型方案在使用时自动被实例化那样。这两个类型在 System #sf[F] 中不可比较。尽管在 System $sans("F")_eta$ 中有 $tau_2 <= tau_1$#footnote[译注　原文误作 $tau_1 <= tau_2$。由 #rule-name("Distributivity") 可得 $tau_2 <= tau_1$，下面的强制转换上下文也正是由类型 $tau_2$ 构造出类型 $tau_1$；反方向因参数位置的逆变而不成立。]
（由强制转换上下文
$lambda x : forall alpha. alpha -> alpha. Lambda alpha. ([tau_2] space alpha) space (x space alpha)$ 见证），因而可以赋予 _chid_ 类型 $tau_2$ 并仍以类型 $tau_1$ 使用它，但这只是碰巧如此，并非一般规律：如果把 _ch_ 换成在三个参数间选择的 $italic("ch")_3$，那么 $italic("ch")_3 space italic("id")$ 在 System $sans("F")_eta$ 中就没有主类型。

System $sans("F")_eta$ 通过丰富 System #sf[F] 的类型实例关系来增强其表达力——而不修改类型语言（以及除
#rule-name("Sub") 之外的其他定型规则）。

为了得到更多的主类型，Le Botlan 和 Rémy (2009) 建议用一种新的量化形式 $forall alpha >= tau_1. tau_2$ 来丰富类型语言，直观上表示当 $tau$ 取遍 $tau_1$ 的实例时，类型 $[alpha |-> tau] tau_2$ 组成的集合。这把实例关系内化到了类型语言之中。这使得可以赋予 _chid_ 类型 $forall (beta >= forall alpha. alpha -> alpha). beta -> beta$，并通过为
$beta$ 选取 $forall alpha. alpha -> alpha$ 的特定实例，恢复出
$(forall alpha. alpha -> alpha) -> (forall alpha. alpha -> alpha)$ 和
$forall alpha. (alpha -> alpha) -> (alpha -> alpha)$。与 System $sans("F")_eta$ 不同，这一方法对更一般的
$italic("ch")_3 space italic("id")$ 例子也同样适用。

语言 #sf[MLF] 是为部分类型重建而设计的，其中程序带有部分标注。用户只需提供被多态地使用的函数参数的类型。类型系统的设计原则是：隐式地利用已有的多态，但从不猜测多态。可用的多态要么来自 #sf[ML] 中那样的类型泛化，要么来自用户提供的类型标注。每个表达式都有一个主类型——这是相对于给定的类型标注而言的。详见 Le Botlan and Rémy (2009) 与 Rémy and Yakobowski (2008)。

=== 主定型的定义 <gloss-principal-typing>

这里，表达式 $M$ 的一个 typing 是使 $Gamma tack M : tau$ 成立的一对 $(Gamma, tau)$。理想情况下，一个类型系统应当满足_主定型性质_（Wells, 2002）：
#block(inset: (left: 2em, right: 2em))[
  _每个良类型的项 $M$ 都有一个主定型，其实例恰好是 $M$ 的所有 typings。_
]
这一性质是否成立取决于_实例_的定义。实例关系越宽松，就越有希望拥有主定型。

我们之前考虑的实例关系都是在语法上定义的。如果在某个语法实例定义下不存在主定型，可能只是因为实例关系选得不好。为了避免任意性，Wells (2002) 从_语义_角度给出了实例的定义。他指出，一旦类型系统固定下来，就可以事后定义一个最宽松的实例概念：
#block(inset: (left: 2em, right: 2em))[
  _一个 typing $theta_1$ 比另一个 typing $theta_2$ 更一般，当且仅当每个具有 $theta_1$ 的项也具有 $theta_2$。_
]
这是范围最广的合理定义。按此定义，$<=$ 是使子类型规则可容许的最大关系。

这一定义可以用来证明一个系统在_任何_合理的“实例”定义下都_没有_主定型。那么，哪些系统有主定型呢？在基于代换的实例概念下，_简单类型
$lambda$-演算具有主定型_（见类型推断一讲）。Wells (2002) 证明了 _System #sf[F] 和
System $sans("F")_eta$ 都没有主定型_。更早时已经证明了 _System $sans("F")_eta$ 的实例关系是不可判定的_（Wells, 1995;
Tiuryn and Urzyczyn, 2002），以及 _System #sf[F] 和 System $sans("F")_eta$ 的类型推断都是不可判定的_（Wells, 1999）。

不过也有一些正面的结果。某些_交类型_系统具有主定型（Wells, 2002）——但它们非常复杂，尚未在实践中得到应用。

一个较弱的性质是具有_主类型_：给定环境 $Gamma$ 和表达式 $M$，是否存在 $M$ 在 $Gamma$ 中的一个类型 $tau$，使得
$M$ 在 $Gamma$ 中的所有其他类型都是 $tau$ 的实例？Damas 和 Milner 的类型系统（接下来介绍）没有_主定型_，但它有
_主类型_和_可判定的类型推断_。

=== 隐式类型 System #sf[F] 的类型可靠性 <gloss-retyping-fn>

主体归约和进展性蕴涵 System #sf[F] _显式_类型版本的可靠性。那_隐式_类型版本呢？我们能否复用显式类型版本的可靠性证明？我们能否把主体归约和进展性从 #sf[F] 拉回到 $ceil(sans("F"))$？

对于进展性，给定 $ceil(sans("F"))$ 中一个良类型且不含自由项变量#footnote[译注　“且不含自由项变量”为译者所加，原文仅作“良类型的项 $a$”。]的项 $a$，我们能否在 #sf[F] 中找到一个擦除为 $a$ 的项 $M$，使得 $M$
是值或可以归约，从而断定 $a$ 是值或可以归约？对于主体归约，给定 $ceil(sans("F"))$ 中一个类型为 $tau$ 且归约到 $a_2$
的项 $a_1$，我们能否在 #sf[F] 中找到一个擦除为 $a_1$ 的项 $M_1$，并证明 $M_1$ 归约到一个擦除为 $a_2$ 的项 $M_2$，从而断定 $a_2$ 也具有类型 $tau$？这两种推理都需要_类型擦除_的语义。我们曾声称显式类型
System #sf[F] 具有擦除语义，现在就来验证这一点。

与简单类型 $lambda$-演算不同的是：显式类型项上的类型应用归约在类型擦除后消失了，因此两种归约不可能_完全_一致。形式化这一点的方法是把归约步骤分为两类：对应于 $beta$ 或 $delta$ 规则、必须被类型擦除保持的 $beta delta$-步骤；以及对应于类型应用归约、在类型擦除中消失的 $iota$-步骤。这可以总结为下图：
#align(center, diagram(13.5, 2.6,
  dnode(0.3, 0.6, $M_0$), dnode(1.6, 0.6, $M'_0$), dnode(2.9, 0.6, $M_1$),
  darrow(0.65, 0.6, 1.25, 0.6, paint: blue, dash: "dashed", label: text(fill: blue, $*$)),
  dnode(0.95, 0.95, text(fill: blue, $iota$)),
  darrow(1.95, 0.6, 2.6, 0.6, paint: red, label: none), dnode(2.3, 0.95, $beta delta$),
  dnode(0.8, 2.0, $a_0$), dnode(3.6, 2.0, $a_1$),
  darrow(0.45, 0.85, 0.75, 1.75, paint: red, dash: "dotted"),
  darrow(1.75, 0.85, 0.95, 1.75, paint: red, dash: "dotted"),
  darrow(3.05, 0.85, 3.5, 1.75, paint: red, dash: "dotted"),
  darrow(1.1, 2.0, 3.3, 2.0, paint: red), dnode(2.2, 2.35, $beta delta$),
  dnode(3.75, 1.5, $dots$),
  dnode(4.3, 0.6, $M_j$), dnode(5.6, 0.6, $M'_j$), dnode(6.9, 0.6, $M_(j+1)$),
  darrow(4.65, 0.6, 5.25, 0.6, paint: blue, dash: "dashed", label: text(fill: blue, $*$)),
  dnode(4.95, 0.95, text(fill: blue, $iota$)),
  darrow(5.95, 0.6, 6.5, 0.6, paint: red), dnode(6.25, 0.95, $beta delta$),
  dnode(4.6, 2.0, $a_j$), dnode(7.8, 2.0, $a_(j+1)$),
  darrow(4.4, 0.85, 4.55, 1.75, paint: red, dash: "dotted"),
  darrow(5.7, 0.85, 4.8, 1.75, paint: red, dash: "dotted"),
  darrow(7.0, 0.85, 7.6, 1.75, paint: red, dash: "dotted"),
  darrow(4.9, 2.0, 7.4, 2.0, paint: red), dnode(6.2, 2.35, $beta delta$),
  dnode(8.2, 1.5, $dots$),
  dnode(9.0, 0.6, $M_n$), dnode(10.5, 0.6, $V$),
  darrow(9.35, 0.6, 10.25, 0.6, paint: blue, dash: "dashed", label: text(fill: blue, $*$)),
  dnode(9.8, 0.95, text(fill: blue, $iota$)),
  darrow(10.8, 0.6, 11.8, 0.6, paint: red), dnode(11.3, 0.6, $slash$),
  dnode(9.6, 2.0, $a_n = v$),
  darrow(9.1, 0.85, 9.4, 1.75, paint: red, dash: "dotted"),
  darrow(10.4, 0.85, 9.9, 1.75, paint: red, dash: "dotted"),
  darrow(10.3, 2.0, 11.8, 2.0, paint: red), dnode(11.1, 2.0, $slash$),
))

我们称这两种归约_在忽略 $iota$-步骤时构成互模拟_。互模拟可以分解为正向模拟和逆向模拟。

#lemma(name: "正向模拟")[
  忽略 $iota$-步骤时，$ceil(sans("F"))$ 中的归约可以模拟 #sf[F] 中的归约。设 $Gamma tack M : tau$。则：\
  1) 若 $M scripts(-->)_iota M'$，则 $ceil(M) = ceil(M')$\
  2) 若 $M scripts(-->)_(beta delta) M'$，则 $ceil(M) scripts(-->)_(beta delta) ceil(M')$
]

逆方向更难陈述，因为类型擦除不是双射：通常有许多 #sf[F] 中的表达式，其类型擦除是 $ceil(sans("F"))$ 中同一个给定表达式。

#lemma(name: "逆向模拟")[
  设 $Gamma tack M : tau$ 且 $ceil(M) --> a$。则存在项 $M'$ 使得 $M scripts(-->)_iota^* scripts(-->)_(beta delta) M'$ 且
  $ceil(M') = a$。
]

当然，只有当 $delta$-规则本身不依赖于类型信息时，语义才可能是类型擦除的。首先，我们需要 $delta$-归约在类型擦除上有定义。我们可以针对 $delta$-归约的一些具体例子直接证明该定理。

然而，为了避免多次重复同样的推理，最好保持 $delta$-归约的抽象性。于是我们必须假定：对单独的 $delta$-归约而言，类型擦除建立了一个互模拟。

#[*关于 $delta$ 的假设。*] 我们假定，对任何形如 $d space tau_1 dots space tau_j space V_1 dots space V_k$ 且使
$Gamma tack M : tau$ 成立的显式类型项 $M$，下面两条性质都成立：

#block(inset: (left: 1.5em))[
  _（互模拟的正向条件）_若 $M scripts(-->)_delta M'$，则 $ceil(M) scripts(-->)_delta ceil(M')$。

  _（互模拟的逆向条件）_若 $ceil(M) scripts(-->)_delta a$，则存在 $M'$ 使得 $M scripts(-->)_delta M'$ 且 $a$ 是 $M'$ 的类型擦除。
]

在大多数情况下，关于 $delta$-归约的假设很容易检查。不过要注意，一般而言，无类型项上的 $delta$-归约比有类型项上
$delta$-归约的投影更大，因为它按值的形状进行模式匹配而忽略类型。然而，如果我们把 $delta$-归约限制在隐式类型的项上，它通常就与显式类型项归约的投影一致。

#exercise(id: "pairs-bisim")[
  考虑习题 24（#pref("ex-pairs-cst")）中带序对的显式类型 System #sf[F]。在无类型 $lambda$-演算中添加序对。证明无类型
  $lambda$-演算中的 $delta$-归约关系严格包含#footnote[译注　原文作“更大”（larger）。]显式类型演算中 $delta$-归约在类型擦除下的像。验证类型擦除对 $delta$-归约是一个互模拟。
]

正向模拟（引理 21）的建立是直接的。#details("proof-direct-sim")

逆向模拟要微妙一些，因为一个给定的类型擦除可能有许多原像。我们借助几个简单的辅助引理使证明更清晰。

#lemma[\
  (1) 擦除为 $macron(e)[a]$ 的项具有形式 $macron(E)[M]$，其中 $ceil(macron(E))$ 是 $macron(e)$，$ceil(M)$ 是
  $a$；此外，我们可以假定 $M$ 不以类型抽象或类型应用开头。

  (2) 若 $macron(E)$ 擦除为空上下文，则 $macron(E)$ 是一个 retyping context $cal(R)$。

  (3) 若 $cal(R)[M]$ 处于 $iota$-正规形，则 $cal(R)$ 具有形式 $Lambda arrow(alpha). [thin] space arrow(tau)$。
]

主要的辅助引理是：

#lemma(name: "类型擦除的反演")[
  设 $ceil(M) = a$
  - 若 $a$ 是 $x$，则 $M$ 具有形式 $cal(R)[x]$
  - 若 $a$ 是 $c$，则 $M$ 具有形式 $cal(R)[c]$
  - 若 $a$ 是 $lambda x. a_1$，则 $M$ 具有形式 $cal(R)[lambda x : tau. M_1]$，且 $ceil(M_1) = a_1$
  - 若 $a$ 是 $a_1 space a_2$，则 $M$ 具有形式 $cal(R)[M_1 space M_2]$，且 $ceil(M_i) = a_i$
]

证明是对 $M$ 进行归纳。

#lemma(name: "良类型值的类型擦除反演")[
  设 $Gamma tack M : tau$ 且 $M$ 是 $iota$-正规形。若 $ceil(M)$ 是一个值 $v$，则 $M$ 是一个值 $V$。此外，
  - 若 $v$ 是 $lambda x. a_1$，则 $V$ 是 $Lambda arrow(alpha). lambda x : tau_0. M_1$，其中 $tau_0$ 是参数的类型，且 $ceil(M_1) = a_1$。#footnote[译注　原文作 $Lambda arrow(alpha). lambda x : tau. M_1$；为避免与引理假设中的 $tau$ 混淆，译文改记为 $tau_0$，并补充了“其中 $tau_0$ 是参数的类型”一句。]
  - 若 $v$ 是部分应用 $c space v_1 dots space v_n$，则 $V$ 是
    $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。
]

证明是对 $M$ 进行归纳。它先使用类型擦除的反演，再分析定型推导来限定 retyping context 的形式。
#details("proof-inv-erasure-val")

#corollary[
  设 $M$ 是一个处于 $iota$-正规形、擦除为 $a$ 的良类型项
  - 若 $a$ 是 $(lambda x. a_1) space v$，则 $M$ 具有形式 $cal(R)[(lambda x : tau. M_1) space V]$，其中
    $ceil(M_1)$ 等于 $a_1$，$ceil(V)$ 等于 $v$。
  - 若 $a$ 是完全应用 $c space v_1 dots space v_n$，则 $M$ 具有形式
    $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。
  #h(1fr) #text(size: 0.8em, style: "normal")[（证明见#pref("proof-cor-erasure")）]
]

现在我们可以证明逆向模拟。只需在 $M$ 为 $iota$-正规形时证明它即可。一般情形随之得出：可以先把 $M$ 经
$iota$-归约到正规形 $M_0$，由主体归约，定型得以保持，且类型擦除不变；然后对 $M_0$ 而非 $M$ 应用该引理。注意这一推理依赖于
$iota$-归约的终止性。事实上，如果 $iota$-归约可能发散，语义就不太可能是类型擦除的。

$iota$-归约的终止性间接地由 System #sf[F] 中归约的终止性得出。它的直接证明也很简单，因为 $iota$-归约严格减少类型抽象的数目。

#proof(name: "逆向模拟")[
  证明是对 $ceil(M)$ 的归约进行归纳。我们假定 $M$ 处于 $iota$-正规形。

  _情形 $ceil(M)$ 为 $(lambda x. a_1) space v$_：由推论 26，$M$ 具有形式 $cal(R)[(lambda x : tau_1. M_1) space V]$。由于 $cal(R)$ 是求值上下文，$M$ 归约为 $cal(R)[[x |-> V] M_1]$，其擦除为 $[x |-> v] a_1$，_即_ $a$。

  _情形 $ceil(M)$ 为 $e[a_1]$ 且 $a_1 --> a_2$_：由引理 23，$M$ 具有形式 $macron(E)[M_1]$，其中
  $ceil(macron(E))$ 是 $e$，$ceil(M_1)$ 是 $a_1$。由组合性（引理 18），$M_1$ 是良类型的。由于 $M$ 是
  $iota$-正规形且 $macron(E)$ 是求值上下文，$M_1$ 也是 $iota$-正规形。由归纳假设，$M_1$ 经一步 $beta delta$ 归约到一个擦除为 $a_2$ 的项 $M_2$。因此，由 #rule-name("Context")，$M$ 经一步 $beta delta$ 归约到项 $macron(E)[M_2]$，其擦除为 $e[a_2]$，_即_ $a$。

  _情形 $ceil(M)$ 为完全应用 $(d space v_1 dots space v_n)$ 并归约到 $a$_：由推论 26，$M$ 具有形式
  $cal(R)[M_0]$，其中 $M_0$ 是 $d space arrow(tau) space V_1 dots V_n$，$ceil(V_i)$ 是 $v_i$。由于
  $ceil(M_0) --> a$，由 $delta$-规则的逆向假设，存在 $M'_0$ 使得 $M_0 scripts(-->)_delta M'_0$ 且 $ceil(M'_0)$ 是 $a$。令 $M'$ 为 $cal(R)[M'_0]$。由于 $cal(R)$ 是求值上下文，有 $M scripts(-->)_delta M'$ 且 $ceil(M')$ 是 $a$。
]

现在我们可以很容易地把主体归约和进展性从显式类型版本转移到 System #sf[F] 的隐式类型版本#footnote[译注　原文误作“从隐式类型版本转移到隐式类型版本”。]。

#theorem(name: [隐式类型 System #sf[F] 的类型可靠性])[\
  进展性和主体归约在隐式类型 System #sf[F] 中成立。
]

#proof[
  设 $Gamma tack a_1 : tau$。由引理 20，存在项 $M_1$ 使得 $Gamma tack M_1 : tau$ 且 $ceil(M_1)$ 是 $a_1$。

  _进展性_：在进展性的假设下，$Gamma$ 只含类型变量。令 $M_2$ 为 $M_1$ 的 $iota$-正规形。由正向模拟，$ceil(M_2) = a_1$。#footnote[译注　“在进展性的假设下，$Gamma$ 只含类型变量”一句为译者所加。原文此段写作“$ceil(M_2)$ is $a$”及“so does $a$”，此处 $a$ 应为 $a_1$，译文已改正。]由主体归约，有
  $Gamma tack M_2 : tau$。由 #sf[F] 中的进展性，要么 $M_2$ 可以 $beta delta$-归约，从而由正向模拟（引理 21）$a_1$ 也可以归约；要么 $M_2$ 是一个值，其擦除 $a_1$ 也是值（由观察可知）。

  _主体归约_：设 $a_1 --> a_2$。由逆向模拟（引理 22），存在项 $M_2$ 使得 $M_1 scripts(-->)_iota^* scripts(-->)_(beta delta) M_2$
  且 $ceil(M_2)$ 是 $a_2$。由 #sf[F] 中的主体归约，有 $Gamma tack M_2 : tau$。由引理 20，有
  $Gamma tack a_2 : tau$，符合预期。
]

#[*说明*] 程序设计语言高级类型系统的设计通常是在显式类型版本中进行的，并以类型擦除语义为目标，但这一点并不总是被详细检查（有时甚至没有说得很清楚）。正向模拟通常是直接的，而逆向模拟往往更难。随着类型系统变得更复杂，类型层面的归约也变得更复杂。类型层面的归约必须终止，_并且_要足够丰富，以保证擦除后的项能执行的每一步归约，在显式类型项中都有对应步骤；这一点很重要，但并不总是显然的。

例如，Crétin 和 Rémy (2012) 为 System $sans("F")_eta$ 加入了对 retyping function 的抽象，同时约束类型系统以保持类型擦除语义。

对于以小步风格给出的语义，互模拟是证明编译保持语义的标准技术。例如，#link("http://compcert.inria.fr/")[CompCert] 项目（Leroy, 2006）就_大量_使用它，借助 Coq
证明助手证明从 C 到汇编代码的编译器的正确性。从 C 到汇编代码的编译被分解为一系列变换，依次经过十几个中间语言；然后用互模拟技术证明每个变换都是保持语义的。

== 多态与引用

在本章中，我们刚刚展示了如何用多态扩展简单类型 $lambda$-演算。在上一章中，我们展示了如何用引用扩展简单类型
$lambda$-演算。这两个扩展能结合在一起吗？

在添加引用时，我们注意到类型可靠性依赖于这样一个事实：_每个引用单元（或内存位置）都具有固定的类型。_否则，如果一个位置具有两个类型 $sans("ref") tau_1$ 和 $sans("ref") tau_2$，就可以存入一个类型为 $tau_1$ 的值，再读回一个类型为
$tau_2$ 的值。同理，如果一个位置可以具有类型 $forall alpha. sans("ref") tau$（其中 $alpha$ 出现在 $tau$ 中），那也是不可靠的，因为它随后可以被特化为两个类型 $sans("ref") [alpha |-> tau_1] tau$ 和
$sans("ref") [alpha |-> tau_2] tau$。相反，位置 $ell$ 可以具有类型 $sans("ref") (forall alpha. tau)$：这表示 $ell$
存储的是类型为 $forall alpha. tau$ 的多态值，而 $ell$ 作为一个值，被看作具有单态类型 $sans("ref") (forall alpha. tau)$。

=== 一个反例

然而，如果天真地为 System #sf[F] 加入引用，就能构造出多态引用，从而破坏主体归约：
#align(center, grid(columns: 2, column-gutter: 1.5em, row-gutter: 0.5em, align: left,
  $sans("let") y : forall alpha. sans("ref") (alpha -> alpha) =$,
  [(2) 抽象 $alpha$，并把 $ell$ 绑定到类型为 $forall alpha. sans("ref") (alpha -> alpha)$ 的 $y$],
  $quad Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$,
  [(1) 创建并返回一个类型为 $sans("ref") (alpha -> alpha)$ 的位置 $ell$，\
    #h(1.2em) 它绑定到类型为 $alpha -> alpha$ 的恒等函数 $lambda z : alpha. z$],
  $sans("in")$, [],
  $(y space sans("bool")) := (sans("bool") -> sans("bool")) space italic("not");$,
  [(3) 以类型 $sans("bool") -> sans("bool")$ 写入该位置],
  $!(sans("int") -> sans("int")) space (y space (sans("int"))) space 1 quad slash quad emptyset$,
  [(4) 以类型 $sans("int") -> sans("int")$ 读回它],
  $limits(-->)^* quad italic("not") space 1 quad slash quad ell |-> italic("not")$, [],
))
这个程序是良类型的，却归约到卡住的表达式“_not_ 1”。那么哪里出了问题？如右侧所述，错误在于该位置以类型
$sans("bool") -> sans("bool")$ 被写入，又以类型 $sans("int") -> sans("int")$ 被读回。之所以允许这样做，是因为系统给该位置赋予了多态类型
$forall alpha. sans("ref") (alpha -> alpha)$。#footnote[译注　原文此处写作“以类型 $sans("bool")$ 写入、以类型 $sans("int")$ 读回”，多态类型写作 $forall alpha. sans("ref") alpha -> alpha$；译文按上图补全为 $sans("bool") -> sans("bool")$、$sans("int") -> sans("int")$ 和 $forall alpha. sans("ref") (alpha -> alpha)$。]这种定型破坏了可靠性。事实上，第一步归约使用了如下规则（其中 $V$ 为
$lambda x : alpha. x$，$tau$ 为 $alpha -> alpha$）。
#rules(rule(name: "Context",
  $sans("ref") tau space V slash emptyset --> ell slash ell |-> V$,
  $Lambda alpha. sans("ref") tau space V slash emptyset --> Lambda alpha. ell slash ell |-> V$))
在含有 $alpha$ 的上下文中，归约前后的格局都能定型：
$
  alpha tack sans("ref") tau space V slash emptyset : sans("ref") tau #h(4em) "以及" #h(4em)
  alpha tack ell slash ell |-> V : sans("ref") tau
$
但在空上下文中，只有归约前的格局能定型：
$
  tack Lambda alpha. sans("ref") tau space V slash emptyset : forall alpha. sans("ref") tau #h(3em)
  "但没有" #h(3em) tack Lambda alpha. ell slash ell |-> V : forall alpha. sans("ref") tau
$
因此，主体归约的上下文情形失效了。

$Lambda alpha. ell$ 的定型推导需要一个形如 $ell : tau$ 的存储定型 $Sigma$，以及如下形式的推导（按下文第 4.5.2 节给出的规则 #rule-name("Loc")）：
#rules(rule(name: "Tabs", $Sigma, alpha tack ell : sans("ref") tau$,
  $Sigma tack Lambda alpha. ell : forall alpha. sans("ref") tau$))
然而，定型上下文 $Sigma, alpha$ 是非良构的，因为 $alpha$ 在 $Sigma$ 中自由出现。良构的前提应当更早地绑定 $alpha$，如 $alpha, Sigma tack ell : sans("ref") tau$，但那样就无法应用规则 #rule-name("Tabs")。

表达式 $sans("ref") tau space V$ 本身不含内存位置，因此可以在空的 $Sigma$ 中定型。#footnote[译注　原文称该表达式为 pure。这里用到的是它在求值前不含位置，求值本身会分配新的引用单元。]
#rules(rule(name: "Tabs", $alpha tack sans("ref") tau space V : sans("ref") tau$,
  $emptyset tack Lambda alpha. sans("ref") tau space V : forall alpha. sans("ref") tau$))
表达式 $Lambda alpha. ell$ 被正确地拒绝为类型错误，所以 $Lambda alpha. sans("ref") tau space V$ 也应当被拒绝。对这个错误的修正可以概括为下面这句颇为玄妙的口号：
#block(inset: (left: 2em, right: 2em, y: 0.5em))[
  _如果一个类型变量可能在项求值后出现在存储定型中，就不能对它进行抽象。_
]
我们的例子中发生的正是这种情况：出现在 $V$ 的类型中的类型变量 $alpha$，在 $sans("ref") tau space V$ 的外面被抽象了。当 $sans("ref") tau space V$ 归约时，$alpha -> alpha$ 成为新位置 $ell$ 的类型，出现在新的存储定型中。道理是清楚了，但_如何_落实这一口号呢？

在 ML 的背景下，历史上曾采用过许多相当复杂的方法：参见 Leroy (1992) 的综述。后来 Wright (1995) 提出了一个出奇简单的解决方案，称为_值限制_：只有_值形式_才可作为类型抽象的体。
#rules(
  rule(name: "TAbs", $Gamma, alpha tack U : tau$, $Gamma tack Lambda alpha. U : forall alpha. tau$),
  rule(name: "值形式：", $U ::= x | V | Lambda alpha. U | U space tau$),
)
有问题的证明情形_消失了_：现在类型抽象之下永远不会发生 $beta delta$-归约，只可能发生 $iota$-归约。主体归约再次成立。我们来证明它。

=== 格局的内化 <gloss-non-expansive-term>

格局 $M slash mu$ 是内存 $mu$ 中的表达式 $M$。直观上，内存可以看作一个递归的、可扩展的可变记录。格局 $M slash mu$
可以看作（值的）递归定义 $sans("let rec") space m : Sigma = mu sans("in") [overline(ell) |-> m. overline(ell)] M$，其中 $Sigma$
是 $mu$ 的存储定型。存储的定型规则与这一观点是一致的。例如，引用的分配是如下形式的归约#footnote[译注　原文下式中新存储写作 $mu, ell |-> v$（小写 $v$），译文改为 $V$。]：
$
  & sans("let rec") space m : Sigma && space = mu && quad sans("in") E[sans("ref") tau space V] \
  --> quad & sans("let rec") space m : Sigma, ell : tau && space = mu, ell |-> V && quad sans("in") E[m. ell]
$
要使这一变换保持良类型性，显然求值上下文 $E$ 不能绑定任何出现在 $tau$ 中的类型变量；否则就违反了作用域规则。

格局的定型规则如下。与第 3.7.1 节一样，存储及其类型须满足 $dom(mu) = dom(Sigma)$。#footnote[译注　原文此处仅作“我们来明确格局的定型规则”，关于 $dom(mu) = dom(Sigma)$ 的一句为译者所加；此外，原书下列 #rule-name("Config") 规则的第一个前提漏写了 $Sigma$，项中的位置须在与存储相同的 $Sigma$ 中定型，此处已补出。]
#rules(
  rule(name: "Config", $#text(fill: blue, $arrow(alpha)$), Sigma, emptyset tack M : tau$,
    $#text(fill: blue, $arrow(alpha)$) tack mu : Sigma$,
    $#text(fill: blue, $arrow(alpha)$) tack M slash mu : tau$),
  rule(name: "Store", $forall ell in dom(mu), quad arrow(alpha), Sigma, emptyset tack mu(ell) : Sigma(ell)$,
    $arrow(alpha) tack mu : Sigma$),
)
这里的闭格局不含自由项变量，因此其类型环境只含类型变量。归约过程中从不引入新的类型变量。这些类型变量可能在归约过程中进入存储定型，因此它们被放在存储定型前面，不能被泛化。

判断现在具有形式 $arrow(alpha), Sigma, Gamma tack M : tau$，尽管我们可以把 $arrow(alpha), Sigma, Gamma$ 整体看作一个定型上下文 $Gamma'$。对于位置，我们需要一条新的上下文构成规则：
#rules(rule(name: "WfEnvLoc", $tack Gamma$, $Gamma tack tau$, $ell in.not dom(Gamma)$,
  $tack Gamma, ell : tau$))
这允许位置出现在任何地方。不过，在闭项的推导中，定型上下文总是具有形式 $arrow(alpha), Sigma, Gamma$，其中 $Sigma$
只绑定位置（到任意类型），而 $Gamma$ 不绑定位置。

内存位置的定型规则（其中 $Gamma$ 具有形式 $arrow(alpha), Sigma, Gamma'$）为：
#rules(rule(name: "Loc", $Gamma tack ell : sans("ref") Gamma(ell)$))
在 System #sf[F] 中，引用的定型规则不必是原始的。我们可以改为把它们当作具有如下类型的常量：
$
  sans("ref"): forall alpha. alpha -> sans("ref") alpha #h(3em)
  (!) : forall alpha. sans("ref") alpha -> alpha #h(3em)
  (:=) : forall alpha. sans("ref") alpha -> alpha -> sans("unit")
$
它们都是析构子（即使是 $sans("ref")$），元数显而易见。

$delta$-规则改为携带显式的类型参数：
$
  sans("ref") tau space V slash mu --> ell slash mu[ell |-> V] quad "若" ell in.not dom(mu) \
  ell := (tau) space V slash mu --> () slash mu[ell |-> V] #h(4em) ! tau space ell slash mu --> mu(ell) slash mu
$
现在类型可靠性可以陈述为

#lemma[$delta$-规则保持闭格局的良类型性。]

#theorem(name: "主体归约")[
  闭格局的归约保持良类型性。
]

#lemma[
  一个良类型的闭格局 $M slash mu$，若 $M$ 是 #text(style: "normal")[$sans("ref")$]、$(!)$、$(:=)$ 三个常量之一对类型和值的完全应用，则该格局总是可以归约。
]

#theorem(name: "进展性")[若闭格局 $M slash mu$ 良类型且不可归约，则 $M$ 是一个值。]

作为检验，那个有问题的程序现在在语法上就是非良构的：
$
  & sans("let") y : forall alpha. sans("ref") (alpha -> alpha) = #text(fill: blue, $Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$) sans("in") \
  & quad (y space sans("bool")) := (sans("bool") -> sans("bool")) space italic("not"); \
  & quad !(sans("int") -> sans("int")) space (y space (sans("int"))) space 1
$
事实上，$sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$ 不是一个值，而是一元析构子对一个值的应用，所以表达式
#text(fill: blue, $Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$) 是不允许的。

#[*后果*] 有了值限制，一些纯程序会变成类型错误的，尽管在没有引用时它们是良类型的。这种在 System #sf[F]（或 ML）中引入引用的方式_不是保守扩展_。

假设函数 _map_ 和 _id_ 的类型分别为 $forall alpha. (alpha -> alpha) -> sans("list") alpha -> sans("list") alpha$ 和
$forall alpha. alpha -> alpha$#footnote[译注　原书给出的 _map_ 类型漏写了函数参数 $alpha -> alpha$。]，那么表达式 $Lambda alpha. italic("map") space alpha space (italic("id") space alpha)$
现在是类型错误的。一种常见的变通办法是手工进行 $eta$-展开
$Lambda alpha. lambda y : sans("list") alpha. italic("map") space alpha space (italic("id") space alpha) space y$。然而，在存在副作用的情况下，$eta$-展开_并不_保持语义，所以不能盲目地这样做。

在实践中，可以把值形式扩大到所谓的 _non-expansive terms_，从而稍稍放宽值限制。这类项在求值时一定不会分配新的引用单元，构成值形式的一个严格超集。Garrigue (2004) 以一种更精巧的方式放宽了值限制，其合理性由一个子类型论证给出。例如，下面的表达式可以是良类型的：
- $Lambda alpha. ((lambda x : tau. U) space U)$，因为内部表达式是 non-expansive term；
- $Lambda alpha. (sans("let") x : tau = U sans("in") U)$，它是前者的语法糖；
- $sans("let") x : forall alpha. sans("list") alpha = Lambda alpha. (M_1 space M_2) sans("in") M$，因为 $alpha$ 只正向地出现在 $M_1 space M_2$ 的类型中#footnote[译注　原文此处为排版残留“eapp$M_1 M_2$”。]。

#sf[OCaml] 实现了这两种改进。

事实上，只有当 $alpha$ 负向地出现在某个 exposed expansive term 的类型中时，才需要禁止 $Lambda alpha. M$。这里，exposed 表示该子项不在任何 $lambda$-抽象之下。例如，表达式
$
  sans("let") x : forall alpha. sans("ref") sans("int") times (sans("list") alpha) times (alpha -> alpha) = \
  quad Lambda alpha. (sans("ref") sans("int") space (1 + 2), space (lambda x : sans("list") alpha. x) space (italic("Nil") space alpha), space lambda x : alpha. x) sans("in") M
$
可以是良类型的，#footnote[译注　按三个分量的预期类型改正了原书的例子。分配所得位置的类型是 $sans("ref") sans("int")$，第二个分量则是列表上的恒等函数应用于空列表。]因为 $alpha$ 只出现在 non-expansive exposed expression $lambda x : alpha. x$ 的类型中，以及正向地出现在 expansive expression $(lambda x : sans("list") alpha. x) space (italic("Nil") space alpha)$ 的结果类型 $sans("list") alpha$ 中。

（不过 #sf[OCaml] 没有实现这一改进。）

#[*说明*] 经验表明，_值限制是可以容忍的。_尽管它不是保守的，人们已基本不再寻找更好的方案。

在类型与效应系统（Lucassen and Gifford, 1988; Talpin and Jouvelot, 1994）或 type-and-capability system（Charguéraud and Pottier,
2008）中，类型系统会指明哪些表达式可能分配新的引用，以及以什么类型分配。在这些系统中，值限制不再必要——但它们很笨重。然而，如果用一种_隐藏_状态的机制（即使在这些系统中它也仍然有用）来扩展 type-and-capability system，对值限制的需求就会再次出现。

Pottier 和 Protzenko (2012) 正在设计一种语言 Mezzo，其中可变状态通过权限、所有权和线性类型被相当精确地追踪，甚至允许一个引用随时间改变其值的类型，这称为_强更新_。

== Damas 与 Milner 的类型系统

Damas 和 Milner 的类型系统（Milner, 1978）提供了一种受限形式的多态，同时避免了与 System #sf[F] 中类型推断相关的困难。这一类型系统是 #sf[Standard ML]、#sf[OCaml] 和 #sf[Haskell] 的核心。

ML 定义背后的思想，是对简单类型 $lambda$-演算作一个小的扩展，使得可以把形如 $[x |-> a_1] a_2$ 的项中同一子表达式
$a_1$ 的多次出现提取出来，写成 let 绑定形式 $sans("let") x = a_1 sans("in") a_2$，从而避免代码重复。

简单类型 $lambda$-演算的表达式用一个原始的 let 绑定加以扩展，这也可以看作是对源程序中某些可约式
$(lambda x. a_2) space a_1$ 加以标注的一种方式。这实际上为 Damas 和 Milner 的类型系统提供了一个简单的直观：_一个闭项具有类型 $tau$，当且仅当它的_ #text(style: "normal")[let-正规形]#emph[在简单类型 $lambda$-演算中具有类型 $tau$。]一个项的 let-正规形是通过在任意上下文中反复应用如下重写规则得到的：
$ sans("let") x = a_1 sans("in") a_2 quad --> quad a_1; [x |-> a_1] a_2 $
注意我们使用以 $a_1$ 开头的顺序组合，而不只是 $[x |-> a_1] a_2$。这是为了在 $x$ 不在 $a_2$ 中自由出现的病态情形下也要求 $a_1$ 良类型。如果我们排除这种病态情形（_例如_良构性可以要求 $x$ 总在 $a_2$ 中出现），那么就可以使用更直观的重写规则：
$ sans("let") x = a_1 sans("in") a_2 quad --> quad [x |-> a_1] a_2 $
这一直观提示了类型检查和类型推断算法。然而，这些算法_不实用_，因为它们具有_内在的_指数复杂度；而且分离编译也使归约到 let-正规形无法进行。

下面，我们研究 Damas 和 Milner 类型系统的一个直接表述，它不涉及 let-正规形。它是_实用的_：它能导出一个高效的类型推断算法（见第 9 章）；并且它支持分离编译。

=== 定义

语言 ML 通常以其隐式类型版本给出，其中_项_为：
$ a ::= x | c | lambda x. a | a space a | #text(fill: blue, $sans("let") x = a sans("in") a$) | dots $
_let_ 构造不再是 $beta$-可约式的语法糖，而是一个将被专门定型的原始形式。

类型语言介于简单类型 $lambda$-演算与 System #sf[F] 之间；它分层为_类型_和_类型方案_。_类型_的语法就是简单类型
$lambda$-演算的语法，但引入了一个单独的_类型方案_类别：
$ tau ::= alpha | tau -> tau | dots #h(5em) sigma ::= tau | forall alpha. sigma $
所有量词都必须出现在_前束位置_，因此类型方案的表达力不如 System-#sf[F] 的类型。我们常用
$forall arrow(alpha). tau$ 简写 $forall alpha_1. space dots forall alpha_n. tau$。把 ML 看作 System #sf[F] 的子集时，应当把_类型方案_视为基本的类型概念，而_类型_只是其子集。

ML 的定型上下文 $Gamma$ 把程序变量绑定到_类型方案_。在隐式类型的表述中，类型变量通常是隐式引入的，不属于 $Gamma$。不过，我们下面保留一个等价的表述，其中类型变量在 $Gamma$ 中声明。判断现在具有形式 $Gamma tack a : sigma$。类型构成类型方案的一个子集，因此类型环境和判断中也可以包含类型。

#sf[ML] 的标准的、非语法制导的表述见#ref(<fig-ml>)。规则 #rule-name("Let") 把一个类型方案移入环境，#rule-name("Var") 可以利用它。规则 #rule-name("Abs") 和 #rule-name("App") 不变。_$lambda$-绑定变量获得单态类型。_规则 #rule-name("Gen")
和 #rule-name("Inst") 与隐式类型 System #sf[F] 中一样，只是_类型变量用单态类型实例化。_

#fig(caption: [#sf[ML] 的定型规则])[
  #rules(
    rule(name: "iML-Var", $Gamma tack x : Gamma(x)$),
    rule(name: "iML-Cst", $Gamma tack c : Delta(c)$),
    rule(name: "iML-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "iML-App", $Gamma tack a_1 : tau_2 -> tau_1$, $Gamma tack a_2 : tau_2$,
      $Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "iML-Let", $Gamma tack a_1 : sigma_1$, $Gamma, x : sigma_1 tack a_2 : sigma_2$,
      $Gamma tack sans("let") x = a_1 sans("in") a_2 : sigma_2$),
    rule(name: "iML-Gen", $Gamma, alpha tack a : sigma$, $Gamma tack a : forall alpha. sigma$),
    rule(name: "iML-Inst", $Gamma tack a : forall alpha. sigma$, $Gamma tack a : [alpha |-> tau] sigma$),
  )
] <fig-ml>

下面的推导展示了一个隐式类型项如何使用多态。这里 $Gamma$ 表示 $f : forall alpha. alpha -> alpha$。推导省略了规则名的前缀 #rule-name("iML-")。#footnote[译注　推导中也省略了两个 #rule-name("App") 节点中给实参 $0$ 和 $sans("true")$ 定型的前提。]
#{
  set text(size: 0.88em)
  rules(rule(name: "Let",
    rule(name: "Gen",
      rule(name: "Abs", rule(name: "Var", [], $alpha, z : alpha tack z : alpha$),
        $alpha tack lambda z. z : alpha -> alpha$),
      $emptyset tack lambda z. z : forall alpha. alpha -> alpha$),
    rule(name: "Pair",
      rule(name: "App",
        rule(name: "Inst", rule(name: "Var", [], $Gamma tack f : forall alpha. alpha -> alpha$),
          $Gamma tack f : sans("int") -> sans("int")$),
        $Gamma tack f space 0 : sans("int")$),
      rule(name: "App",
        rule(name: "Inst", rule(name: "Var", [], $Gamma tack f : forall alpha. alpha -> alpha$),
          $Gamma tack f : sans("bool") -> sans("bool")$),
        $Gamma tack f space sans("true") : sans("bool")$),
      $Gamma tack (f space 0, space f space sans("true")) : sans("int") times sans("bool")$),
    $emptyset tack sans("let") f = lambda z. z sans("in") (f space 0, space f space sans("true")) : sans("int") times sans("bool")$))
}
注意规则 #rule-name("Gen") 紧接在 #rule-name("Let") 之上（左侧），而 #rule-name("Inst") 紧接在 #rule-name("Var") 之下。我们将在下面看到，每个定型推导都可以变换为这种形式。

作为反例，项 $lambda f. (f space 0, space f space sans("true"))$ 是_类型错误的_。事实上，由于它不含“let”构造，它的类型检查与简单类型 $lambda$-演算中完全相同，而在那里它是类型错误的：$f$ 必须被赋予一个类型 $tau$，它必须同时具有形式 $sans("int") -> tau_1$ 和 $sans("bool") -> tau_2$，而这样的类型并不存在。回想一下，这个项在隐式类型 System
#sf[F] 中是良类型的，因为可以为 $f$ 赋予例如多态类型 $forall alpha. alpha -> alpha$。

虽然在程序中我们更愿意使用隐式类型的项，但在证明中我们通常更愿意使用 #sf[ML] 的显式类型表述。因此，我们划出
System #sf[F] 项的一个子集，其类型擦除与 #sf[ML] 的项一致。这个项的子集由如下语法定义：
$
  M in italic(e)sans("ML") ::= x | c | lambda x : #text(fill: blue, $tau$). M | M space M | Lambda #text(fill: blue, $alpha$). M | M space #text(fill: blue, $tau$) | sans("let") x : #text(fill: blue, $sigma$) = M sans("in") M dots
$
其中 $tau$ 和 $sigma$ 是 #sf[ML] 的类型和类型方案，而不是任意的 System-#sf[F] 类型。显式类型项的定型规则见#ref(<fig-eml>)。

它们是 System-#sf[F] 的定型规则在 #sf[ML] 的项和类型上的限制。因此，若 $Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$，则 $Gamma scripts(tack)_sans("F") M : sigma$。特别地，#sf[ML] 的显式类型项具有唯一的定型推导——实际上具有唯一的类型——就像在
System-#sf[F] 中一样。

遗憾的是，反过来并不成立——即使假定 $M$ 在语法上属于 #sf[ML]、并且 $Gamma$ 和 $sigma$ 在 $italic(e)sans("ML")$
中良构，也是如此。因此，关系 $scripts(tack)_(italic(e)sans("ML"))$ 不能定义为 $scripts(tack)_sans("F")$ 在 #sf[ML] 环境、项和类型方案上的限制。

#exercise(id: "eml")[
  找一个在语法上属于 $italic(e)sans("ML")$ 的项 $M$ 和一个类型方案 $sigma$，使得 $Gamma scripts(tack)_sans("F") M : sigma$ 成立但 $Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$ 不成立。
]

#fig(caption: [$italic(e)sans("ML")$（显式类型 #sf[ML]）的定型规则#footnote[译注　原文规则 eML-Let 结论中的标注写作 $sigma$，应为 $sigma_1$。]])[
  #rules(
    rule(name: "eML-Var", $Gamma tack x : Gamma(x)$),
    rule(name: "eML-Cst", $Gamma tack c : Delta(c)$),
    rule(name: "eML-Abs", $Gamma, x : tau_0 tack M : tau$, $Gamma tack lambda x : tau_0. M : tau_0 -> tau$),
    rule(name: "eML-App", $Gamma tack M_1 : tau_2 -> tau_1$, $Gamma tack M_2 : tau_2$,
      $Gamma tack M_1 space M_2 : tau_1$),
  )
  #rules(
    rule(name: "eML-Let", $Gamma tack M_1 : sigma_1$, $Gamma, x : sigma_1 tack M_2 : sigma_2$,
      $Gamma tack sans("let") x : sigma_1 = M_1 sans("in") M_2 : sigma_2$),
    rule(name: "eML-Tabs", $Gamma, alpha tack M : sigma$, $Gamma tack Lambda alpha. M : forall alpha. sigma$),
    rule(name: "eML-Tapp", $Gamma tack M : forall alpha. sigma$, $Gamma tack M space tau : [alpha |-> tau] sigma$),
  )
] <fig-eml>

#fig(caption: [$italic(x)sans("ML")$ 的定型规则])[
  #rules(
    rule(name: "xML-Tabs", $Gamma, arrow(alpha) tack Q : tau$, $Gamma tack Lambda arrow(alpha). Q : forall arrow(alpha). tau$),
    rule(name: "xML-Abs", $Gamma, x : tau_0 tack Q : tau$, $Gamma tack lambda x : tau_0. Q : tau_0 -> tau$),
    rule(name: "xML-App", $Gamma tack Q_1 : tau_2 -> tau_1$, $Gamma tack Q_2 : tau_2$,
      $Gamma tack Q_1 space Q_2 : tau_1$),
  )
  #rules(
    rule(name: "xML-LetGen", $Gamma, arrow(alpha) tack Q_1 : tau_1$,
      $Gamma, x : forall arrow(alpha). tau_1 tack Q_2 : tau_2$,
      $Gamma tack sans("let") x : forall arrow(alpha). tau_1 = Lambda arrow(alpha). Q_1 sans("in") Q_2 : tau_2$),
    rule(name: "xML-VarInst", $forall arrow(alpha). tau = Gamma(x)$,
      $Gamma tack x space arrow(tau) : [arrow(alpha) |-> arrow(tau)] tau$),
    rule(name: "xML-CstInst", $forall arrow(alpha). tau = Delta(c)$,
      $Gamma tack c space arrow(tau) : [arrow(alpha) |-> arrow(tau)] tau$),
  )
] <fig-xml>

=== 语法制导的表述

#sf[ML] 的显式类型项具有唯一的定型推导——实际上具有唯一的类型——就像在 System-#sf[F] 中一样。与显式类型的项不同，隐式类型的项具有多个类型，因为函数的参数没有标注；还具有多个定型推导，因为类型抽象和类型应用的位置也没有指定，这与 System #sf[F] 中的情形非常相似。

有趣的是，隐式类型的 #sf[ML] 项有一个语法制导的表述，其中定型推导的形状完全由项决定，因而是唯一的。从显式类型的角度看，这相当于限制源项，使类型抽象和类型应用的放置位置没有选择余地。

令 $italic(x)sans("ML")$ 为由如下文法定义的显式类型 #sf[ML] 的子集
$
  N in italic(x)sans("ML") & ::= Lambda arrow(alpha). Q \
  Q & ::= x space arrow(tau) | c space arrow(tau) | Q space Q | lambda x : tau. Q | sans("let") x : sigma = N sans("in") Q
$
其中 $tau$ 取遍简单类型，变量或常量出现时都必须完全实例化。#footnote[译注　原书文法漏列了常量 $c$ 的分支，见#ref(<fig-xml>) 的 #rule-name("xML-CstInst") 规则。原文此句作“所有类型变量都被完全实例化”，按下文所指应为（项）变量的出现，译文按此译出。]也就是说，我们要求 $x space arrow(tau)$ 中
$arrow(tau)$ 的元数等于赋给变量 $x$ 的类型方案 $forall arrow(alpha). tau$ 中 $arrow(alpha)$ 的元数。特别地，所有
$Q$-项都用简单类型定型。

把 $italic(e)sans("ML")$ 的定型规则（#ref(<fig-eml>)）特化到 $italic(x)sans("ML")$ 的语法上，就得到#ref(<fig-xml>) 中
$italic(x)sans("ML")$ 的定型规则。按构造，$italic(x)sans("ML")$ 的项是 $italic(e)sans("ML")$ 项的一个语法子集。按构造，我们还有：若 $Gamma scripts(tack)_(italic(x)sans("ML")) M : sigma$，则 $Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$。

#fig(caption: [ML 推导的正规化])[
  #rules(
    rule(name: "norm-Var", $forall arrow(alpha). tau = Gamma(x)$,
      $Gamma tack x : forall arrow(alpha). tau => Lambda arrow(alpha). x space arrow(alpha)$),
    rule(name: "norm-Tabs", $Gamma, alpha tack M : #text(fill: blue, $sigma$) => N$,
      $Gamma tack Lambda alpha. M : forall alpha. #text(fill: blue, $sigma$) => Lambda alpha. N$),
    rule(name: "norm-Tapp", $Gamma tack M : forall alpha. #text(fill: blue, $sigma$) => Lambda alpha. N$,
      $Gamma tack M space tau : [alpha |-> tau] #text(fill: blue, $sigma$) => [alpha |-> tau] N$),
  )
  #rules(rule(name: "norm-Cst", $forall arrow(alpha). tau = Delta(c)$,
    $Gamma tack c : forall arrow(alpha). tau => Lambda arrow(alpha). c space arrow(alpha)$))
  #rules(rule(name: "norm-Let", $Gamma tack M_1 : #text(fill: blue, $sigma_1$) => N_1$,
    $Gamma, x : #text(fill: blue, $sigma_1$) tack M_2 : forall arrow(alpha). tau => Lambda arrow(alpha). Q$,
    $arrow(alpha) fresh N_1, #text(fill: blue, $sigma_1$)$,
    $Gamma tack sans("let") x : #text(fill: blue, $sigma_1$) = M_1 sans("in") M_2 : forall arrow(alpha). tau => Lambda arrow(alpha). sans("let") x : #text(fill: blue, $sigma_1$) = N_1 sans("in") Q$))
  #rules(
    rule(name: "norm-App", $Gamma tack M_1 : tau_2 -> tau_1 => Q_1$, $Gamma tack M_2 : tau_2 => Q_2$,
      $Gamma tack M_1 space M_2 : tau_1 => Q_1 space Q_2$),
    rule(name: "norm-Abs", $Gamma, x : tau_0 tack M : tau => Q$,
      $Gamma tack lambda x : tau_0. M : tau_0 -> tau => lambda x : tau_0. Q$),
  )
] <fig-norm>

反过来，我们希望证明：$italic(e)sans("ML")$ 中任何可定型的项 $M$ 都可以映射到 $italic(x)sans("ML")$ 中一个具有相同类型擦除的可定型项 $N$。为此，我们在#ref(<fig-norm>) 中用推理规则定义一个正规化判断 $Gamma tack M : sigma => N$，它也可以读作一个执行如下操作的算法：
- 按照变量的类型方案所量化的变量数，对每次变量出现进行类型 $eta$-展开（规则 #rule-name("norm-Var")）。这样，每次项变量出现都被完全实例化，得到单态类型。#footnote[译注　原文此处的规则名写作 #rule-name("Var")（下一条写作 #rule-name("Tapp")），指#ref(<fig-norm>) 中的 #rule-name("norm-Var") 与 #rule-name("norm-Tapp")；原文又说“每次类型变量出现”（every occurrence of a type variable）都被完全特化，按上下文应为项变量，译文已改正。]
- 强 $iota$-归约，_即_类型 $beta$-归约（规则 #rule-name("norm-Tapp")）：这消去类型抽象的类型应用。结果是，elaboration 得到的项不含任何 $iota$-可约式。

这一翻译沿 $italic(e)sans("ML")$ 中的定型推导进行，因此对每个可定型的 $italic(e)sans("ML")$ 项都有定义。形式上，若
$Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$ 成立，则存在 $N$ 使 $Gamma tack M : sigma => N$ 成立。证明是对 $M$ 进行归纳，所有情形都是显然的。

此外，若 $Gamma tack M : sigma => N$ 成立，则 $Gamma scripts(tack)_(italic(x)sans("ML")) N : sigma$，并且 $M$ 和 $N$ 具有相同的擦除。#footnote[译注　原文在这一前提中省略了正规化结果 $N$。]证明同样是对 $M$ 进行归纳。擦除的保持是直接的。$N$ 的良类型性中仅有的非显然情形是
#rule-name("norm-Tapp")（它执行强 $iota$-归约并使用类型代换（引理 17））和 #rule-name("norm-Let")（它把类型抽象外提）。

另一种看待项的正规化的方式，是把它看作对定型推导的重写：使所有 #rule-name("Inst") 的应用紧跟在 #rule-name("Var")
之后，所有 #rule-name("Gen") 的应用紧接在规则 #rule-name("Let") 之上或位于推导的底部——这正是 $italic(x)sans("ML")$
项的文法所要求的，其中 $Q$-项只能具有单态类型。

#fig(caption: [ML 的语法制导规则#footnote[译注　原文将常量实例化规则命名为 #rule-name("ml-VarCst")；对照#ref(<fig-xml>) 中的 #rule-name("xML-CstInst") 与下文 $italic(s)sans("ML")$ 的 #rule-name("sml-CstInst")，该规则为常量 $c$ 定型而非变量，实为 #rule-name("ml-CstInst") 的命名笔误。]])[
  #rules(
    rule(name: "ml-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
    rule(name: "ml-App", $Gamma tack a_2 : tau_2$, $Gamma tack a_1 : tau_2 -> tau_1$,
      $Gamma tack a_1 space a_2 : tau_1$),
  )
  #rules(
    rule(name: "ml-LetGen", $Gamma tack a_1 : tau_1$, text(fill: blue, $arrow(alpha) fresh Gamma$),
      $Gamma, x : forall arrow(alpha). tau_1 tack a_2 : tau_2$,
      $Gamma tack sans("let") x = a_1 sans("in") a_2 : tau_2$),
    rule(name: "ml-VarInst", $forall arrow(alpha). tau = Gamma(x)$,
      $Gamma tack x : [arrow(alpha) |-> arrow(tau)] tau$),
    rule(name: "ml-VarCst", $forall arrow(alpha). tau = Delta(c)$,
      $Gamma tack c : [arrow(alpha) |-> arrow(tau)] tau$),
  )
] <fig-sdml>

总之，$italic(e)sans("ML")$ 中的每个良类型项都可以正规化为一个具有相同类型擦除的 $italic(x)sans("ML")$ 项。通过丢弃
$italic(x)sans("ML")$ 项中的类型信息，我们就得到了隐式类型 #sf[ML] 的一个语法制导表述，称为 $italic(s)sans("ML")$：#footnote[译注　原文此处重复了带显式类型抽象的 #rule-name("xML-Tabs")。取类型擦除后得到下列泛化规则：在推导根部，如果目标类型方案带有前缀量词，就用这条规则引入这些量词。]
#rules(
  rule(name: "sml-Gen", $Gamma, arrow(alpha) tack a : tau$, $Gamma tack a : forall arrow(alpha). tau$),
  rule(name: "sml-Abs", $Gamma, x : tau_0 tack a : tau$, $Gamma tack lambda x. a : tau_0 -> tau$),
  rule(name: "sml-App", $Gamma tack a_2 : tau_2$, $Gamma tack a_1 : tau_2 -> tau_1$,
    $Gamma tack a_1 space a_2 : tau_1$),
)
#rules(
  rule(name: "sml-LetGen", $Gamma, arrow(alpha) tack a_1 : tau_1$,
    $Gamma, x : forall arrow(alpha). tau_1 tack a_2 : tau_2$,
    $Gamma tack sans("let") x = a_1 sans("in") a_2 : tau_2$),
  rule(name: "sml-VarInst", $forall arrow(alpha). tau = Gamma(x)$,
    $Gamma tack x : [arrow(alpha) |-> arrow(tau)] tau$),
  rule(name: "sml-CstInst", $forall arrow(alpha). tau = Delta(c)$,
    $Gamma tack c : [arrow(alpha) |-> arrow(tau)] tau$),
)
于是，判断 $Gamma scripts(tack)_sans("ML") a : tau$ 与 $Gamma scripts(tack)_(italic(s)sans("ML")) a : tau$ 是等价的。

然而，对于类型推断，我们更愿意使用#ref(<fig-sdml>) 中的等价表述，称为 $italic(i)sans("ML")$（或推断类型系统），其中类型变量不在定型上下文中显式声明——因此规则 #rule-name("ml-LetGen") 上有一个关于泛化的附加条件#footnote[译注　原文作“规则 #rule-name("Let")”，指#ref(<fig-sdml>) 中的 #rule-name("ml-LetGen")。]。

在这个最终系统中，我们将用于类型推断的类型代换（引理 17）可以重新陈述如下：

#lemma(name: "类型代换")[
  定型在代换下是稳定的。\
  若 $Gamma tack a : tau$，则对任何代换 $phi$，$phi Gamma tack a : phi tau$。
]

=== ML 的类型可靠性

由于 ML 是 $ceil(sans("F"))$ 的一个子集，而后者已被证明是可靠的，我们知道 ML 是可靠的，_即_ ML 程序不会出错。这也意味着进展性在 ML 中成立。然而，我们并不知道主体归约是否对 ML 成立。此时仍需排除这样一种可能：ML 表达式归约为不属于 ML 子集的 System
#sf[F] 表达式。大多数隐式类型 ML 的主体归约证明都直接处理隐式类型的项。参见例如（Wright and Felleisen, 1994;
Pottier and Rémy, 2005）。

#[*$italic(e)sans("ML")$ 中的主体归约*] 主体归约的证明遵循与 System #sf[F]（定理 9）相同的模式。证明的主体部分几乎不变。然而，它用到的辅助引理（反演、置换、弱化、类型代换、项代换、组合性）都需要重新检查，因为这些引理的结论是 #sf[F]
中的定型判断，而它们在 $italic(e)sans("ML")$ 中未必成立。不出所料，所有证明都很容易调整。

#[*一个复用 System #sf[F] 中主体归约的间接证明*] 我们还给出一个间接证明，它复用 System #sf[F] 中的主体归约和进展性以及 ML 的语法制导表述。

为了在 #sf[ML] 中建立主体归约，设 $a_1$ 是一个隐式类型的 #sf[ML] 项，使得 $arrow(alpha) scripts(tack)_sans("ML") a_1 : sigma$
和 $a_1 --> a_2$ 都成立。存在一个显式类型的项 $M_1$ 使得 $arrow(alpha) scripts(tack)_(italic(e)sans("ML")) M_1 : sigma$ 且
$ceil(M_1) = a_1$。通过正规化，我们可以把 $M_1$ elaborate 为 $italic(x)sans("ML")$ 中的一个项 $N_1$，使得
$arrow(alpha) scripts(tack)_(italic(x)sans("ML")) N_1 : sigma$ 且 $ceil(N_1) = ceil(M_1)$。此外，$N_1$ 按构造是
$iota$-正规形。由于 $italic(x)sans("ML")$ 是 System #sf[F] 的子集，有 $arrow(alpha) scripts(tack)_sans("F") N_1 : sigma$。由
System #sf[F] 中的逆向模拟（引理 22），存在 #sf[F] 中一个类型擦除为 $a_2$ 的 $N_2$，使得 $N_1 scripts(-->)_beta N_2$（因为
$N_1$ 是 $iota$-正规形）。我们在下面证明，对 $N_2$ 施行零步或多步强 $iota$-归约，可以得到 $italic(x)sans("ML")$ 中的一个项 $M_2$，使得
$arrow(alpha) scripts(tack)_(italic(x)sans("ML")) M_2 : sigma$#footnote[译注　原文此处及下一段中该判断的主体均误作 $N_2$，应为 $M_2$。]。因此有 $arrow(alpha) scripts(tack)_(italic(e)sans("ML")) M_2 : sigma$，又因为 $M_2$ 的类型擦除就是 $N_2$ 的，_即_ $a_2$，所以有 $arrow(alpha) scripts(tack)_sans("ML") a_2 : sigma$，符合预期。

剩下要检查的是：给定一个使 $Gamma scripts(tack)_(italic(x)sans("ML")) N_1 : sigma$ 且 $N_1 scripts(-->)_beta N_2$ 的项 $N_1$，存在
$italic(x)sans("ML")$ 中的一个项 $M_2$，它可由 $N_2$ 经零步或多步强 $iota$-归约得到，并且 $Gamma scripts(tack)_(italic(x)sans("ML")) M_2 : sigma$。这可以分解为 $M_2$ 的存在性以及强 $iota$-归约下的类型保持。

$beta$-归约步骤可以发生在任何求值上下文中，并且是两种形式之一。如果它是普通的 $beta$-归约：
$ (lambda x : tau. Q) space V --> [x |-> V] Q $
归约后的项仍属于 $italic(x)sans("ML")$，因为 $x$ 绑定的是一个单态类型，在 $Q$ 中的每次出现都不带类型实参。#footnote[译注　原书此处写作 $italic(e)sans("ML")$，但要证的是规范形子集 $italic(x)sans("ML")$ 在这一步下保持封闭。原文还说 $x$ 在 $M$ 中的出现，按上式应为 $Q$。]然而，如果它是一个 let-归约
$ sans("let") x : forall arrow(alpha). tau = V sans("in") Q --> [x |-> V] Q $
那么 $Q$ 中 $x$ 的出现（形如 $x space arrow(tau)$）就变成 $V space arrow(tau)$，并可能含有 $iota$-可约式——而这在
$italic(x)sans("ML")$ 中是不允许的。幸运的是，$V$ 必定具有形式 $Lambda arrow(alpha). V'$，其中 $arrow(alpha)$ 的元数等于 $arrow(tau)$ 的元数。因此，我们可以立即执行一系列 $iota$-归约，把项带回 $italic(x)sans("ML")$ 中并处于
$iota$-正规形。然而要注意，这个 $iota$-可约式一般不在按值调用的求值上下文中。事实上，$x$ 可能出现在 $Q$ 中的某个抽象之下#footnote[译注　原文作“$M$ 中的某个抽象之下”；上式中并无 $M$，应为 $Q$。]。因此，这是一个强归约步骤。

要完成类型保持部分的证明，还需验证强 $iota$-归约保持类型。这是一个容易的辅助证明——但它不是主体归约的推论，因为我们只对按值调用求值上下文中的归约证明了主体归约。

#pagebreak(weak: true)
== 省略的证明与习题解答

#solution(id: "pairs-cst")[
  与序对作为原语的情形一样，我们引入一个元数为 2 的构造子 $italic("Pair")$（记作 $(dot, dot)$）和两个元数为 1 的析构子 $sans("proj")_1$ 和
  $sans("proj")_2$，它们在 $Delta$ 中的类型如下：
  $
    italic("Pair") : & quad forall alpha_1. forall alpha_2. alpha_1 -> alpha_2 -> alpha_1 times alpha_2 \
    italic("proj")_i : & quad forall alpha_1. forall alpha_2. alpha_1 times alpha_2 -> alpha_i
  $
  以及两条归约规则：
  #tagged($(delta_i)$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) --> V_i$)
  接下来只需验证 $delta_i$ 保持类型并保证进展性。

  _类型保持情形_：设
  $Gamma tack italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) : tau$。由反演，必有 $tau$ 等于 $tau_i$ 且 $Gamma tack V_i : tau_i$ 成立，这保证了我们的目标 $Gamma tack V_i : tau$。

  _进展性情形_：设 $Gamma tack M : tau$ 且 $M$ 具有形式 $italic("proj")_i space tau_1 space tau_2 space V$。由反演引理，$V$ 的类型必定是积类型 $tau_1 times tau_2$，_即_ $Gamma tack V : tau_1 times tau_2$#footnote[译注　原文作“$tau$ 必定是积类型 $tau_1 times tau_2$”，实际上 $tau$ 是 $tau_i$。]。由分类引理，$V$ 必定是一个序对，_即_具有形式 $italic("Pair") space tau_1 space tau_2 space V_1 space V_2$。因此，$M$ 由 $delta_i$ 归约到 $V_i$。
]

#solution(id: "cond-cst")[
  我们引入一个新的类型构造子 $sans("bool")$、两个类型为 $sans("bool")$ 的零元构造子 $sans("true")$ 和 $sans("false")$，以及一个类型为 $forall alpha. sans("bool") -> alpha -> alpha -> alpha$ 的三元析构子 $sans("ifcase")$，并附两条归约规则：
  $
    sans("ifcase") tau sans("true") V_1 space V_2 --> V_1 #h(4em)
    sans("ifcase") tau sans("false") V_1 space V_2 --> V_2
  $
  这一扩展是可靠的。

  然而，它为条件式定义了严格的语义，而我们期望的是惰性语义：事实上，由于析构子是三元的，$sans("ifcase") tau space V_0 space [thin] space M$ 和 $sans("ifcase") tau space V_0 space V_1 space [thin]$ 都是求值上下文，这使得两个分支在选出正确的分支之前就会被归约。

  一个简单的修正是引入 $sans("iflazy") tau space M_0 space M_1 space M_2$ 作为
  $
    (sans("ifcase") space (sans("unit") -> tau) space M_0 space (lambda () : sans("unit"). M_1) space (lambda () : sans("unit"). M_2)) space ()
  $
  的语法糖，并将其提供给用户，同时隐藏原语 $sans("ifcase")$。#footnote[译注　原文将 $sans("ifcase")$ 实例化为 $tau$。这里两个分支都被包装成了类型为 $sans("unit") -> tau$ 的函数，应当使用该函数类型。]
]

#solution(id: "list-cst")[
  1) 我们引入一个新的一元类型构造子 $sans("list")$，以及两个构造子 $sans("Nil")$ 和 $sans("Cons")$，它们的类型分别为
  $forall alpha. sans("list") alpha$ 和 $forall alpha. alpha -> sans("list") alpha -> sans("list") alpha$。析构子 $sans("matchlist")$ 的类型为
  $
    forall alpha beta. sans("list") alpha -> beta -> (alpha -> sans("list") alpha -> beta) -> beta
  $
  它有两条归约规则。#footnote[译注　原书的归约规则漏写了 $sans("matchlist")$ 的第二个类型实参，即匹配结果的类型。]
  $
    sans("matchlist") tau space sigma space (sans("Nil") tau') space V_n space V_c & --> V_n \
    sans("matchlist") tau space sigma space (sans("Cons") tau' space V_h space V_t) space V_n space V_c & --> V_c space V_h space V_t
  $
  2) 略。
]

#solution(id: "any")[
  在 ML 中，我们可以定义数据类型：
  ```ocaml
  type any = Fold of (any -> any)
  ```
  这可以通过添加一个新类型 _any_、一个构造子 _Fold_ 和一个析构子 _unfold_ 来模拟#footnote[译注　原文此处称之为 _Any_ 和 _unany_，与下文的规则和代码不一致。]，它们的类型分别为
  $(sans("any") -> sans("any")) -> sans("any")$ 和 $sans("any") -> (sans("any") -> sans("any"))$，并附如下归约规则：
  #tagged($delta_(italic("any"))$, $sans("unfold") space (sans("Fold") V) --> V$)
  我们来检查这一扩展的可靠性：

  _类型保持情形_：设 $Gamma tack sans("unfold") space (sans("Fold") V) : tau$。由反演，我们知道 $tau$ 是
  $sans("any") -> sans("any")$，并且 $Gamma tack V : sans("any") -> sans("any")$，这就证明了我们的目标
  $Gamma tack V : tau$。

  _进展性情形_：设 $Gamma tack sans("unfold") V : tau$。由反演，$tau$ 必定是 $sans("any") -> sans("any")$，并且
  $Gamma tack V : sans("any")$ 成立。由分类，$V$ 必定是 $sans("Fold") V_0$。因此，$sans("unfold") V$ 可以归约。

  不动点可以在 $lambda$-演算中（或在带递归类型的 #sf[ML] 中）定义为：
  ```ocaml
  let zfix g = (fun x -> x x) (fun z -> g (fun v -> z z v))
  ```
  借助 #sf[ML] 的数据类型，即使不允许隐式的递归类型等式，也可以实现 $sans("zfix")$：
  ```ocaml
  type any = Fold of (any -> any);;
  let unfold (Fold x) = x;;
  let zfix g =
    (fun x -> unfold (x (Fold x)))
      (fun z -> Fold (g (fun v -> unfold ((unfold z) z) v)));;
  ```
]

#proofsec("proof-expr-subst")[引理 16 的证明]

设 $Gamma, x : tau_0, Gamma' tack M : tau$（*1*）且 $Gamma tack M_0 : tau_0$（*2*）。我们通过对 $M$ 进行归纳和情形分析，并对 (1) 应用反演引理，来证明 $Gamma, Gamma' tack [x |-> M_0] M : tau$（*3*）#footnote[译注　原文本证明中有若干记号笔误（抽象情形中标注类型 $tau_1$/$tau_2$ 混用且结论类型漏写参数类型；类型抽象情形中 $x : tau$ 应为 $x : tau_0$，结论环境漏写 $Gamma'$；变量情形中的绑定应属于环境本身，常量情形应使用规则 Cst），译文已按上下文改正。]。

_情形 $M$ 为 $x$_：由 (1)，必有 $tau$ 等于 $tau_0$。因此，目标 (3) 是 $Gamma, Gamma' tack M_0 : tau_0$，它由假设
(2) 经弱化得出。

_情形 $M$ 为 $y$ 且 $y != x$_：由 (1)，$y : tau$ 在上下文 $Gamma, x : tau_0, Gamma'$ 中。由于 $y != x$，去掉 $x$ 的绑定后，$y : tau$ 仍在 $Gamma, Gamma'$ 中。因此目标 (3) 由规则 #rule-name("Var") 得出。

_情形 $M$ 为 $c$_：由 (1)，$c : tau$ 在 $Delta$ 中。因此目标 (3) 由规则 #rule-name("Cst") 得出。

_情形 $M$ 为 $lambda y : tau_2. M_1$_：由 (1)，$tau$ 具有形式 $tau_2 -> tau_1$，且
$Gamma, x : tau_0, Gamma', y : tau_2 tack M_1 : tau_1$ 成立。由归纳假设，有
$Gamma, Gamma', y : tau_2 tack [x |-> M_0] M_1 : tau_1$。由规则 #rule-name("Abs")，有
$Gamma, Gamma' tack lambda y : tau_2. [x |-> M_0] M_1 : tau_2 -> tau_1$，这就是目标 (3)。

_情形 $M$ 为 $Lambda alpha. M_1$_：由 (1)，有 $Gamma, x : tau_0, Gamma', alpha tack M_1 : tau_1$，且 $tau$ 等于
$forall alpha. tau_1$。由归纳假设，有 $Gamma, Gamma', alpha tack [x |-> M_0] M_1 : tau_1$。由规则 #rule-name("Tabs")，有 $Gamma, Gamma' tack Lambda alpha. [x |-> M_0] M_1 : forall alpha. tau_1$，这就是目标 (3)。

_情形 $M$ 为 $M_1 space M_2$ 或 $M$ 为 $M_1 space tau_1$_：直接。

#proofsec("proof-type-subst")[引理 17 的证明]

证明是对 $M$ 进行归纳，并对 $Gamma, alpha, Gamma' tack M : tau$（*1*）的定型推导使用反演。我们把 $[alpha |-> tau_0]$
写作 $theta$#footnote[译注　原文写作 $[alpha |-> tau]$，与被定型的类型 $tau$ 重名；按引理 17 应为 $tau_0$。抽象情形中归纳假设的结论漏写了 $theta$，类型抽象情形的结论 $theta tau$ 应为 $theta tau_1$，均已改正。]。我们必须证明 $Gamma, theta Gamma' tack theta M : theta tau$（*2*）。

_情形 $M$ 为 $x$_：由 (1)，$x : tau$ 必定在 $Gamma, alpha, Gamma'$ 中。若 $x : tau$ 在 $Gamma$ 中，那么由类型的良构性，$alpha$ 不在 $tau$ 中自由出现。因此 $theta tau$ 是 $tau$，且 $x : theta tau$ 在 $Gamma$ 中。否则，$x : tau$ 在 $Gamma'$
中，且 $x : theta tau$ 在 $theta Gamma'$ 中。两种情况下，$x : theta tau$ 都在 $Gamma, theta Gamma'$ 中。因此，结论由规则 #rule-name("Var") 得出。

_情形 $M$ 为 $c$_：由 (1)，$c : tau$ 在 $Delta$ 中且 $tau$ 是闭的。因此 $theta tau$ 等于 $tau$，且 $c : theta tau$ 仍在 $Delta$ 中。于是结论 (2) 由规则 #rule-name("Cst") 得出。

_情形 $M$ 为 $lambda x : tau_2. M_1$_：由 (1) 和反演，有 $Gamma, alpha, Gamma', x : tau_2 tack M_1 : tau_1$，其中 $tau$
为 $tau_2 -> tau_1$。由归纳假设，$Gamma, theta(Gamma', x : tau_2) tack theta M_1 : theta tau_1$，_即_
$Gamma, theta Gamma', x : theta tau_2 tack theta M_1 : theta tau_1$。由规则 #rule-name("Abs")，有
$Gamma, theta Gamma' tack lambda x : theta tau_2. theta M_1 : theta tau_2 -> theta tau_1$，_即_ (2)。

_情形 $M$ 为 $Lambda beta. M_1$_：由 (1) 和反演，有 $Gamma, alpha, Gamma', beta tack M_1 : tau_1$，其中 $tau$ 为
$forall beta. tau_1$。由归纳假设，有 $Gamma, theta(Gamma', beta) tack theta M_1 : theta tau_1$，它等于
$Gamma, theta Gamma', beta tack theta M_1 : theta tau_1$。由规则 #rule-name("Tabs")，有
$Gamma, theta Gamma' tack Lambda beta. theta M_1 : forall beta. theta tau_1$，_即_ (2)。

_情形 $M$ 为 $M_1 space M_2$ 或 $M$ 为 $M_1 space tau_1$_：直接。

#solution(id: "distrib")[
  例如，取 $lambda f. lambda x. lambda y. (f space y, space f space x)$ 作为 $a_1$（注意序对的两个分量交换了次序），取
  $lambda f. lambda x. lambda y. (f space (f space x), space f space (f space y))$ 作为 $a_2$。
]

#solution(id: "distrib-fw")[
  例如，选择
  $
    forall alpha_1. forall alpha_2. forall phi_1. forall phi_2. (forall alpha. phi_1 (alpha) -> phi_2 (alpha)) -> phi_1 (alpha_1) -> phi_1 (alpha_2) -> phi_2 (alpha_1) times phi_2 (alpha_2)
  $
  作为 $tau_0$，其中 $phi_1$ 和 $phi_2$ 都是一元类型函数。#footnote[译注　原文将开头的全称量词写成 $Lambda$，最后一个因子误作 $phi_2 (alpha_1)$。]为 $phi_i$ 选择常函数 $lambda alpha. alpha_i$，所得类型与 $tau_1$ 只差一个空量词，第一个参数的类型是 $forall alpha. alpha_1 -> alpha_2$。#footnote[译注　原文说这一步直接恢复 $tau_1$。还需使用习题 32 中的空量词等价及箭头的相容性，单用顶层的 #rule-name("Inst-Gen") 无法消去这个量词。]为 $phi_1$ 和 $phi_2$ 都选择恒等函数 $lambda alpha. alpha$ 即可恢复 $tau_2$。
]

#solution(id: "containment")[
  1) 两个方向都由规则 #rule-name("Inst-Gen") 得出：正向蕴涵只需应用代换 $alpha |-> alpha$，反向只需对 $alpha$ 进行泛化。

  2) 规则 #rule-name("Distrib-Right") 确实是 #rule-name("Distributivity") 的特例。假定 $alpha in.not ftv(tau_1)$，并使用前面的等价（*1*），我们有
  #rules(rule(name: "Trans",
    rule(name: "Distributivity",
      $forall alpha. (tau_1 -> tau_2) <= (forall alpha. tau_1) -> (forall alpha. tau_2)$),
    rule(name: "Congruence-→", $tau_1 <= forall alpha. tau_1 space (1)$,
      $(forall alpha. tau_1) -> (forall alpha. tau_2) <= tau_1 -> (forall alpha. tau_2)$),
    $forall alpha. (tau_1 -> tau_2) <= tau_1 -> (forall alpha. tau_2)$))
  反过来，先由箭头和全称量词的相容性得到#footnote[译注　原文的反方向写成一棵以 #rule-name("Distrib-Right") 为根、以下面这棵推导为前提的推导树，隐含地使用了传递性；译文将其拆为两步，并显式使用传递性。]
  #rules(rule(name: "Congruence-∀",
    rule(name: "Congruence-→", rule(name: "Inst-Gen", $forall alpha. tau_1 <= tau_1$),
      $tau_1 -> tau_2 <= (forall alpha. tau_1) -> tau_2$),
    $forall alpha. (tau_1 -> tau_2) <= forall alpha. ((forall alpha. tau_1) -> tau_2)$))
  由于 $alpha in.not ftv(forall alpha. tau_1)$，对右端应用 #rule-name("Distrib-Right") 有
  $ forall alpha. ((forall alpha. tau_1) -> tau_2) <= (forall alpha. tau_1) -> (forall alpha. tau_2) $
  两式由传递性相接，即得 #rule-name("Distributivity")。
]

#solution(id: "pairs-bisim")[
  我们为 $lambda$-演算扩展一个二元构造子 $italic("Pair")$ 和两个一元析构子 $italic("proj")_i$（$i in {1, 2}$），并附 $delta$-规则：
  $ italic("proj")_i space (italic("Pair") space v_1 space v_2) scripts(-->)_delta v_i $
  归约
  $italic("proj")_1 space (italic("Pair") space v space (lambda x. (italic("Pair") space x space x) space x)) scripts(-->)_delta v$
  成立，尽管右分量把序对当作函数，无法定型。#footnote[译注　原书用 $lambda x. italic("Pair") space italic("Pair")$ 作右分量。但构造子可部分应用，这个项可以定型。]因此，无类型项上的 $delta$-归约严格包含显式良类型项上 $delta$-归约的擦除像。不过，前者确实包含后者（正向模拟）；而限制于良类型表达式时，它并不多包含任何归约（逆向模拟）。两种情形都很容易证明：
  #proof[
    设 $M$ 具有形式 $italic("proj")_i space tau_1 space tau_2 space V_0$，使得 $Gamma tack M : tau$。由定型规则的反演，$Gamma tack V_0 : tau_1 times tau_2$。由分类引理，$V_0$ 具有形式
    $italic("Pair") space tau_1 space tau_2 space V_1 space V_2$。注意 $M$ 归约到 $V_i$（*1*）；而 $ceil(M)$ 是
    $italic("proj")_i space (italic("Pair") space ceil(V_1) space ceil(V_2))$，它归约到 $ceil(V_i)$（*2*）。

    _正向情形_：设 $M scripts(-->)_delta M'$。则 $M'$ 是 $V_i$，并由 (2)，$ceil(M) scripts(-->)_delta ceil(V_i)$。

    _逆向情形_：设 $ceil(M) scripts(-->)_delta a$。由于无类型演算中的归约是确定性的，$a$ 必定是 $ceil(V_i)$。因此，可以取
    $V_i$ 作为 $M'$。
  ]
]

#proofsec("proof-direct-sim")[引理 21 的证明]

设 $Gamma tack M : tau$ 且 $M --> M'$。我们对归约的推导进行归纳。

_情形 $(Lambda alpha. V) space tau scripts(-->)_iota [alpha |-> tau] V$_：$M$ 和 $M'$ 都擦除为 $ceil(V)$。#footnote[译注　原文此情形写作 $(Lambda(alpha) space M_0) space tau scripts(-->)_iota M_0[tau slash alpha]$，擦除为 $ceil(M_0)$；译文按 $iota_v$ 规则及本书的代换记号改写。]

_情形 $(lambda x : tau_0. M_1) space V_2 scripts(-->)_beta [x |-> V_2] M_1$_：此时 $M$ 擦除为 $(lambda x. ceil(M_1)) space ceil(V_2)$，它归约到 $[x |-> ceil(V_2)] ceil(M_1)$，这正是 $M'$ 的擦除。#footnote[译注　这里按第 4.2.2 节的按值调用规则书写。原文还将擦除后的实参误作 $ceil(M_1)$。]

_情形 $sans("proj")_i space tau_1 space tau_2 space (V_1, V_2) scripts(-->)_delta V_i$_：结论由关于 $delta$-规则的假设得出。

_情形 $M$ 为 $E[N]$、$M'$ 为 $E[N']$ 且 $N scripts(-->)_z N'$_：由归纳假设，我们知道 $ceil(N)$ 与 $ceil(N')$ 之间存在某个关系（当 $z$ 为 $iota$ 时是相等，否则是 $scripts(-->)_z$）。当 $z$ 为 $iota$ 时利用等式的同余性，其余情形使用规则 #rule-name("Context")。这样，$ceil(E)[ceil(N)]$ 与 $ceil(E)[ceil(N')]$ 之间——_即_ $ceil(M)$ 与 $ceil(M')$ 之间——有相同的关系#footnote[译注　原文本段把相关的项写作 $ceil(M)$、$ceil(N)$、$ceil(E[M])$，按论证应为 $ceil(N)$ 与 $ceil(N')$、$ceil(M)$ 与 $ceil(M')$。]。

#proofsec("proof-inv-erasure-val")[引理 25 的证明]

_情形 $v$ 为 $lambda x. a_1$_：由类型擦除的反演，$M$ 具有形式 $cal(R)[lambda x : tau_0. M_1]$，其中 $ceil(M_1)$ 是
$a_1$。由于 $cal(R)$ 是 $iota$-正规形，它具有形式 $Lambda overline(alpha). [thin] space overline(tau)$。由于
$lambda x : tau_0. M_1$ 具有箭头类型#footnote[译注　原文作“is an arrow type”（是箭头类型）。原文本情形中的标注类型写作 $tau$，译文改记为 $tau_0$，与引理 25 的陈述一致，并避免与 $overline(tau)$ 混淆。]，$overline(tau)$ 必定为空。

_情形 $v$ 为部分应用 $c space v_1 dots space v_n$_：#footnote[译注　原文此情形“对 $n$ 归纳”；但需要对 $M_1$、$M_2$ 应用归纳假设，故译文改为沿用对 $M$ 的结构归纳。原文的后续论证为：$cal(R)_1$ 处于求值上下文中故为 $iota$-正规形；由 $c$ 的元数，$M_1$ 的类型是箭头类型，故 $macron(tau)_1$ 为空；由于它被应用于 $M_2$，也不能是类型抽象，故 $cal(R)_1$ 为空；由归纳假设 $M_2$ 是值 $V_n$。其中“由元数得 $macron(tau)_1$ 为空”在尚未传入项实参时不成立，译文改为分两种情况讨论（必要时把 $macron(tau)_1$ 并入 $c$ 的类型实参），并补充了 $M_1$、$M_2$ 为 $iota$-正规形的理由。]我们沿用对 $M$ 的结构归纳，证明此时 $V$ 是
$cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。若 $n$ 为零，由类型擦除的反演，$M$ 具有形式 $cal(R)[c]$，符合预期。否则，由类型擦除的反演，$M$ 是一个应用 $cal(R)_n [M_1 space M_2]$，其中 $ceil(M_1)$ 是部分应用 $c space v_1 dots space v_(n-1)$，$ceil(M_2)$ 是 $v_n$。由于 $M$ 是 $iota$-正规形，函数位置上的 $M_1$ 也是 $iota$-正规形。由归纳假设，$M_1$ 是一个值，具有形式
$cal(R)_1 [c space arrow(tau) space V_1 dots space V_(n-1)]$，且 $ceil(V_i) = v_i$。$cal(R)_1$ 也处于 $iota$-正规形，形如 $Lambda macron(alpha)_1. [thin] space macron(tau)_1$。$M_1$ 应用于 $M_2$，必须具有箭头类型，故 $macron(alpha)_1$ 为空。若已经传入项实参，由 $c$ 的元数可知，该部分应用具有箭头类型，不能再接类型实参。若尚未传入项实参，则可将 $macron(tau)_1$ 并入 $c$ 的类型实参序列。因此可取 $cal(R)_1$ 为空。此时 $M_1$ 已是值，故实参 $M_2$ 也处于 $iota$-正规形。再对 $M_2$ 应用归纳假设，得到它是一个值 $V_n$。从而 $M$ 具有所需的形式
$cal(R)_n [c space arrow(tau) space V_1 dots space V_(n-1) space V_n]$。

#proofsec("proof-cor-erasure")[推论 26 的证明]

由引理 24，$M$ 具有形式 $cal(R)[M_0 space M_2]$#footnote[译注　原文此句把 $ceil(M_0)$ 和 $ceil(M_2)$ 都称为值 $v$，译文按两者在应用中的位置分别说明。]，其中 $ceil(M_0)$ 是函数位置上的值——要么是 $lambda x. a_1$，要么是部分应用 $c space v_1 dots space v_(n-1)$——而 $ceil(M_2)$ 是实参位置上的值（第一种情形中的 $v$ 或第二种情形中的 $v_n$）。由于 $cal(R)$ 是求值上下文，$M_0 space M_2$ 处于
$iota$-正规形。由于 $[thin] space M_2$ 是求值上下文，$M_0$ 处于 $iota$-正规形。由引理 25，$M_0$ 是一个值 $V_0$。由于
$V_0 space [thin]$ 是求值上下文，$M_2$ 处于 $iota$-正规形。由引理 25，它必定是一个值 $V$#footnote[译注　原文误作 $V_0$，与函数部分的值重名。]。

此外，由引理 25，$V_0$ 要么是
- $Lambda overline(alpha). lambda x : tau. M_1$。由于 $V_0$ 处于应用位置，$overline(alpha)$ 实际上必定为空。于是 $M$
  具有形式 $cal(R)[(lambda x : tau. M_1) space V]$，符合预期。
- $cal(R)_0 [c space arrow(tau) space V_1 dots space V_(n-1)]$。由于 $V_0$ 处于求值上下文中，$cal(R)_0$ 是
  $iota$-正规形，因此具有形式 $Lambda arrow(alpha). [thin] space macron(tau)_0$。由于 $V_0$ 处于应用位置，$arrow(alpha)$ 必定为空。同引理 25 的证明，若 $c$ 已有项实参，则该部分应用具有箭头类型，不能再接类型实参。若尚无项实参，则可将 $macron(tau)_0$ 并入 $arrow(tau)$。因此可取 $macron(tau)_0$ 为空。#footnote[译注　原文此处仅作“由 $d$ 的元数，该应用是部分应用且具有箭头类型，因此 $macron(tau)_0$ 必为空”，其中 $d$ 应为 $c$；且尚无项实参时该论证不成立，译文按引理 25 证明的处理方式改写。]于是，取 $V$
  作为 $V_n$，项 $M$ 具有形式 $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，符合预期。

#solution(id: "eml")[
  取 $(lambda x : tau_0. Lambda alpha. lambda y : alpha. y) space M_0$ 作为 $M$#footnote[译注　原文误作 $lambda alpha : y. y$。]，其中 $Gamma tack M_0 : tau_0$。我们有
  $Gamma scripts(tack)_sans("F") M : forall alpha. alpha -> alpha$，其中 $M$ 在语法上属于 #sf[ML]，但不能在 #sf[ML] 中定型，因为函数体不能具有多态类型。
]
