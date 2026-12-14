#import "../common.typ": *

= 多态与 System #sf[F]

== 多态 <gloss-inhabitant>

_多态_是指一个项可以_同时_具有多个不同的类型。多态_不可或缺_（Reynolds, 1974）：如果一个列表排序函数与元素的类型无关，就应当能直接应用于整数列表、布尔列表等。简言之，它应当具有多态类型：
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
把 $alpha$ 分别取为整数、布尔等类型，就得到相应的单态_实例_：
$
  (sans("int") -> sans("int") -> sans("bool")) -> sans("list") space sans("int") -> sans("list") space sans("int") \
  (sans("bool") -> sans("bool") -> sans("bool")) -> sans("list") space sans("bool") -> sans("list") space sans("bool") #h(2em) dots
$
如果没有多态，要达到这一效果只有两条路：一是为每种类型手工复制一份列表排序函数（_万万不可！_）；二是使用子类型，宣称该函数能给元素为_任意_类型的列表排序：
$ (top -> top -> sans("bool")) -> sans("list") space top -> sans("list") space top $
（类型 $top$ 是所有值的类型，也是所有类型的超类型。）这样做会_丢失信息_，随后就得引入不安全的_向下转换_操作。Java 在 1.5 版引入泛型之前，采用的正是这种方法。

此外，多态看起来几乎是白得的，因为它已经隐含在简单类型 $lambda$-演算之中。事实上，复合函数的所有类型都具有如下形式：
$ (tau_1 -> tau_2) -> (tau_0 -> tau_1) -> tau_0 -> tau_2 $
其中包括
$ (alpha_1 -> alpha_2) -> (alpha_0 -> alpha_1) -> alpha_0 -> alpha_2 $
这个类型是主类型，因为实例化其中的变量就能得到其余所有类型。如果我们说该项具有多态类型
$ forall alpha_0 alpha_1 alpha_2. (alpha_1 -> alpha_2) -> (alpha_0 -> alpha_1) -> alpha_0 -> alpha_2 $
就把多态纳入了类型系统_内部_#footnote[译注　原文漏写了量词绑定的 $alpha_0$。]。

多态是迈向_类型抽象_的一步。直观上，如果一个列表排序函数具有多态类型
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
那么它对 $alpha$ _一无所知_（它关于 $alpha$ 是_参数化的_），因此只能_抽象地_操作列表元素：可以到处复制元素，可以把元素作为参数传给比较函数，但不能直接检查元素的结构。简言之，在列表排序函数的代码中，变量 $alpha$ 是一个_抽象类型_。

#[*参数性*] 有多态（且没有效应）时，仅凭一个类型，就能推知具有该类型的项（居留项）的许多性质。例如，多态类型
$forall alpha. alpha -> alpha$ 只有一个居留项，即恒等函数。类似地，列表排序函数的类型
$ forall alpha. (alpha -> alpha -> sans("bool")) -> sans("list") space alpha -> sans("list") space alpha $
给出了一个描述其行为的 _free theorem_！大体上说，只要 $f$ 保序，排序就与 $(italic("map") space f)$ 可交换。注意，这个类型有许多居留项（例如按逆序排序的函数、去除重复项的函数），但它们都满足这个 free theorem。Reynolds (1983) 和 Wadler (1989; 2007) 等人研究过这一现象；Pitts (2000) 给出了基于操作语义的阐述。

#[*_特设_多态与_参数_多态*] 这里先说几句题外话。“多态”一词可追溯到 Strachey 1967 年的一篇论文（Strachey, 2000），其中区分了_特设多态_和_参数多态_。两者的区别有两种不同的（有时互不相容的）定义方式：

- 在参数多态中，一个项可以具有多个类型，这些类型都是同一个多态类型的_实例_。例如，$sans("int") -> sans("int")$、$sans("bool") -> sans("bool")$ 等都是 $forall alpha. alpha -> alpha$ 的实例。

  在特设多态中，一个项可以具有一组_互不相关_的类型，例如 $sans("int") -> sans("int") -> sans("int")$、$sans("float") -> sans("float") -> sans("float")$ 等，但_不具有_类型 $forall alpha. alpha -> alpha -> alpha$。

- 在参数多态中，_无类型程序具有良定义的语义_（想想恒等函数）。类型只用来排除不安全的程序。

  在特设多态中，无类型程序没有语义：_项的含义可能依赖于它的类型_（例如 $2 + 2$），更糟的是，还可能_依赖于它的定型推导_（例如 $lambda x. italic("show") space (italic("read") space x)$）。

按照第一种定义，Haskell 的_类型类_（Hudak et al., 2007）是一种（有界的）参数多态：项具有_主（限定）类型方案_，例如
$ forall alpha. sans("Num") space alpha => alpha -> alpha -> alpha $
然而按照第二种定义，类型类是一种特设多态：无类型程序没有语义。题外话到此结束。

== 多态 $lambda$-演算

System #sf[F]（也称多态 $lambda$-演算、二阶 $lambda$-演算或 $F_2$）由 Girard (1972) 和 Reynolds (1974) 各自独立定义。

=== 类型与定型规则

我们在简单类型 $lambda$-演算的类型文法中加入多态类型#footnote[译注　原文此式将函数类型的箭头 $->$ 印作 $=>$。]：
$ tau ::= #old($alpha | tau -> tau$) | forall alpha. tau $
项的语法和语义又该如何扩展？这有几种变体，取决于项采用_隐式类型_还是_显式类型_的表述，以及语义采用_类型传递_还是_类型擦除_。

显式类型的变体（Reynolds, 1974）在项一级有引入和消去全称量词的构造（简单类型 $lambda$-演算原有的规则用灰色重列）：
$ M ::= #old($x | lambda x : tau. M | M space M$) | Lambda alpha. M | M space tau $
我们用 #sf[F] 表示显式类型项的集合。

类型变量需要显式绑定，并出现在类型环境中：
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

先前关于如何构成环境的约定也随之扩展：$Gamma, alpha$ 表示在 $Gamma$ 中加入新变量 $alpha$，前提是 $alpha fresh Gamma$，_即_ $alpha$ 既不属于 $Gamma$ 的定义域，也不在其中任何绑定的类型中自由出现#footnote[译注　原文作“既不在 $Gamma$ 的定义域中，也不在其像（image）中”，此处按其含义译出。]。我们还要求环境关于类型变量是闭的，也就是说，构成 $Gamma, x : tau$ 时要求 $ftv(tau) subset.eq dom(Gamma)$#footnote[译注　原文此式写作 $ftv(T)$，$T$ 即这里的 $tau$。]。这一额外要求只是为了方便：不允许使用开上下文，合法的判断就少一些。不过，只要把开上下文的自由类型变量排成一列，作为前缀加在前面，就总能把它变成闭的。因此也可以去掉这一要求，采用较宽松的上下文定义，两者的差别无关紧要。

环境和类型的良构性可以用推理规则（递归地）定义（规则 #rule-name("WfEnvVar") 依赖于类型的良构性，而规则 #rule-name("WfTypeVar") 依赖于环境的良构性）：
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
注意规则 #rule-name("WfEnvVar") 中没有前提 $tack Gamma$，因为 $tau$ 在 $Gamma$ 中良构已经递归地蕴涵 $Gamma$ 良构。类似地，规则 #rule-name("WfTypeVar") 要求 $Gamma$ 良构，而规则 #rule-name("WfTypeArrow") 和 #rule-name("WfTypeForall") 不需要写出这一要求。

在定型规则中，环境的良构性可以显式写出，也可以不写出来，留作隐含条件。

如果显式写出，那么凡是结论中的环境或某个类型没有在任何前提中出现的规则，都要加上相应的良构性前提，即：
#rules(
  rule(name: "Var", $x : tau in Gamma$, text(fill: blue, $tack Gamma$), $Gamma tack x : tau$),
  rule(name: "Tapp", $Gamma tack M : forall alpha. tau$, text(fill: blue, $Gamma tack tau'$),
    $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
显式写法更精确，更适合机械化证明，对（更）复杂的类型系统也推荐采用。不过，用在 System #sf[F] 上就有些冗长，容易分散注意力。两种风格其实等价。在形式上，我们选择让良构性保持隐含；但为了便于查阅，定义定型规则时仍会标出良构性前提。

=== 语义

类型抽象需要如下归约：
#tagged($(iota)$, $(Lambda alpha. M) space tau --> [alpha |-> tau] M$)
接下来需要选择：类型抽象应当阻断求值，还是允许归约在其内部继续。

#[*类型传递语义*] 在 System #sf[F] 的大多数表述中，类型抽象阻断求值，定义如下：
$
  E ::= #old($[thin] space M | V space [thin]$) | [thin] space tau #h(4em)
  V ::= #old($lambda x : tau. M$) | Lambda alpha. M
$
这是一种_类型传递_语义。事实上，$Lambda alpha. ((lambda y : alpha. y) space V)$ 是一个值，而它的类型擦除
$(lambda y. y) space ceil(V)$ 却不是值，还可以进一步归约。

在按值调用的语言中，类型传递语义也许更自然，因为类型抽象同值抽象完全一样，都会阻断求值。

然而，它不符合我们的观点：_无类型语义应当先于类型存在_，类型系统只是一个谓词，用来选出一部分行为良好的项；而在类型传递语义中，类型抽象改变了语义。

特别是，它造成了单态类型与多态类型之间的不连续。例如，设 $L space tau$ 表示列表类型 $sans("list") space tau$，用 $L^2 space tau$、$L^3 space tau$ 分别表示两重、三重列表。设 $f$ 是类型为 $forall alpha. L^2 space alpha -> L space alpha$ 的列表展平原语，$compose$ 是复合函数
$ Lambda alpha_1. Lambda alpha_0. Lambda alpha_2. lambda f : alpha_0 -> alpha_2. lambda g : alpha_1 -> alpha_0. lambda x : alpha_1. f space (g space x) $
那么单态函数
$ (compose) space (L^3 space sans("int")) space (L^2 space sans("int")) space (L space sans("int")) space (f space sans("int")) space (f space (L space sans("int"))) $
归约为 $lambda x : L^3 space sans("int"). f space sans("int") space (f space (L space sans("int")) space x)$，而它更一般的多态版本#footnote[译注　原文第 55 页的复合函数体及示例的类型实参有误。这里按 $f$ 的类型写出完整的前缀应用，两次展平将三重列表变为一重列表。]
$ Lambda alpha. (compose) space (L^3 space alpha) space (L^2 space alpha) space (L space alpha) space (f space alpha) space (f space (L space alpha)) $
却是不可归约的。这种不连续令人不安，尤其是在 #sf[ML] 这样的隐式类型语言中：类型推断推出的是最一般的版本，而它的运行效率反而低于不那么一般的单态版本。

此外，类型传递语义要求值和类型在运行时都存在，因此可能导致_机制的重复_。比较一下类型传递风格（Minamide et al., 1996）和类型擦除风格（Morrisett et al., 1999）的保类型闭包转换，便可看出这一点。

#[*类型擦除语义*] 要恢复类型擦除语义（也称_无类型语义_），就需要允许在类型抽象之下求值：
$
  E ::= #old($[thin] space M | V space [thin]$) | [thin] space tau | Lambda alpha. [thin] #h(4em)
  V ::= #old($lambda x : tau. M$) | Lambda alpha. V
$
相应地，$iota$-归约只需要一个较弱的版本：
#tagged($(iota_v)$, $(Lambda alpha. V) space tau --> [alpha |-> tau] V$)
现在我们有：
$ Lambda alpha. (lambda y : alpha. y) space V --> Lambda alpha. V $
下文将证明，这样定义的确实是类型擦除语义。

类型擦除语义看似有一个缺点：不支持 _typecase_。不过，把运行时的_类型描述_视为_值_，就可以模拟 typecase（Crary et al., 2002）。

另一方面，_类型擦除_语义有若干优点：它不改变无类型项的语义；它与 #sf[ML] 的语义一致，而且更一般地，与大多数程序设计语言的语义一致。此外，加入副作用会带来一些困难，类型擦除语义会让这些困难显露出来，类型传递语义却把它们掩盖住。

出于所有这些原因，我们偏爱类型擦除语义，并在本课程余下部分采用它。注意，我们是因为选择了类型擦除语义，才允许在类型抽象之下求值，而不是反过来。

把类型抽象的主体限制为值形式（包括值和变量），就可以调和这两种观点，也就是说，只有 $M$ 本身是值形式时，才允许构造 $Lambda alpha. M$。在这一限制下，类型传递语义与类型擦除语义一致。事实上，此时闭的类型抽象总是对值的抽象，即使允许在类型抽象之下求值，也永远用不上。在为语言添加副作用时，我们将采用这一限制来保持类型可靠性。

#[*隐式类型变体与显式类型变体*] 我们给出的是 System #sf[F] 的_显式类型_变体。它便于元理论研究，而隐式类型版本，特别是其中很有意思的 #sf[ML] 子集，在实践中用起来可能更方便。幸好，显式类型版本的大多数元理论性质随后都可以转移到隐式类型版本，因此把理论付诸实践时，不必换一个设定重做证明！

=== 带数据类型的扩展 System #sf[F]

System #sf[F] 的表达力相当强，可以编码数据结构。例如，无类型 $lambda$-演算中序对的 Church 编码，在 System #sf[F] 中其实是良类型的：
$
  italic("Pair") & eq.delta Lambda alpha_1. Lambda alpha_2. lambda x_1 : alpha_1. lambda x_2 : alpha_2. Lambda beta. lambda y : alpha_1 -> alpha_2 -> beta. y space x_1 space x_2 \
  italic("proj")_i & eq.delta Lambda alpha_1. Lambda alpha_2. lambda y : forall beta. (alpha_1 -> alpha_2 -> beta) -> beta. y space alpha_i space (lambda x_1 : alpha_1. lambda x_2 : alpha_2. x_i) \
  ceil(italic("Pair")) & eq.delta lambda x_1. lambda x_2. lambda y. y space x_1 space x_2 \
  ceil(italic("proj")_i) & eq.delta lambda y. y space (lambda x_1. lambda x_2. x_i)
$
注意 $italic("proj")_i$ 的定义用到了一等多态。数据类型的编码普遍如此。

自然数、列表_等_也可以编码。

单位类型、序对、和类型_等_也可以作为原语加入 System #sf[F]，然后照简单类型 $lambda$-演算的办法处理。不过，System #sf[F] 的类型系统表达力强，利用这一点可以更优雅地处理这类扩展：借助多态，我们不必为每个扩展添加新的定型规则，而只需为常量添加一条定型规则，并把常量的初始类型环境 $Delta$ 作为整个定义的参数。这样，不同的扩展就可以共用同一套元理论。

#[*添加原始序对*] 我们先以原始序对为例，说明如何向 System #sf[F] 添加数据类型；然后再推广这一表述，按上面提示的方式把扩展参数化。

我们引入一个元数为 2 的新类型构造子 $(dot times dot)$，用作序对的类型：
$ tau ::= #old($alpha | tau -> tau | forall alpha. tau$) | tau times tau $
表达式则增加一个构造子 $(dot, dot)$ 和两个析构子 $sans("proj")_1$、$sans("proj")_2$，它们的签名分别为：
$
  italic("Pair") : & quad forall alpha_1. forall alpha_2. alpha_1 -> alpha_2 -> alpha_1 times alpha_2 \
  italic("proj")_i : & quad forall alpha_1. forall alpha_2. alpha_1 times alpha_2 -> alpha_i
$
这些签名构成初始类型环境 $Delta$。我们不需要添加任何新的定型规则，只要在初始环境 $Delta$ 中给程序定型即可。

这样就可以写出构造子和析构子的部分应用。因此，值扩展如下：
$
  V ::= dots & | italic("Pair") | italic("Pair") space tau | italic("Pair") space tau space tau | italic("Pair") space tau space tau space V | italic("Pair") space tau space tau space V space V \
  & | italic("proj")_i | italic("proj")_i space tau | italic("proj")_i space tau space tau
$
我们添加如下两条归约规则（$i$ 取 1 或 2）：
#tagged($(delta_(italic("pair")))$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) --> V_i$)
注意，在良类型的程序中，$tau_i$ 与 $tau'_i$ 总是相等的，但归约不会在运行时检查这一点。如果要强制检查，可以把 $delta_(italic("pair"))$ 替换为如下规则：
#tagged($(delta'_(italic("pair")))$, $italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau_1 space tau_2 space V_1 space V_2) --> V_i$)
两种语义在良类型项上一致，但在类型错误的项上不同：规则 $delta_(italic("pair"))$ 会无视类型错误继续归约，而 $delta'_(italic("pair"))$ 在同样的地方可能卡住。有趣的是，改用 $delta'_(italic("pair"))$ 会减轻主体归约的证明义务，却给进展性带来更强的证明义务。

注意，序对是把序对构造子应用于两个参数得到的，因此程序员必须先指明各分量的类型，尽管这些类型可以由序对的参数唯一确定。这比严格必要的写法略显冗长，但在显式类型的表述中不应视为问题，因为去除冗余的类型标注是类型重建的任务。

#[*一般方法*] 布尔、整数、字符串、列表、树_等_其他数据类型以及它们的操作，都可以用类似的办法添加。不过，所有这些扩展都大同小异。因此，我们提出一种向 System #sf[F] 添加常量的一般方法，可以分别（或同时）实例化为上述各种情形：只要常量的动态语义与静态语义相符（要实例化一般方法，必须满足某些要求），扩展后的可靠性就自动成立。

设有一组常量，用 $c$ 表示其中任一常量。每个常量都有固定的元数，记为 $sans("arity") (c)$。常量其实还必须分成两类：构造子（记为 $C$）和析构子（记为 $d$）；此外，我们不允许零元析构子#footnote[如果允许零元多态析构子，为了保持语义的类型擦除性，就得处理一些病态情形，而换来的好处微乎其微。]。

在表达式的文法中加入常量 $c$：
$ M ::= #old($x | lambda x : tau. M | M space M | Lambda alpha. M | M space tau$) | c $
构造子与析构子的区别在于：构造子的完全应用是值，而析构子的完全应用不是值，必须归约。常量的部分应用总是值。因此，值的定义如下：
$
  V ::= #old($lambda x : tau. M | Lambda alpha. V$) | C space tau_1 dots tau_i space V_1 dots V_n | d space tau_1 dots tau_j space V_1 dots V_k
$
其中 $n$ 小于或等于 $C$ 的元数，$k$ 严格小于 $d$ 的元数。要给出常量的语义，只需为每个析构子 $d$ 指定一个关系 $delta_d$，这个关系由一组如下形式的 $delta$-规则定义#footnote[译注　原文下面规则的左边写作 $V_1 dots V_k$；但上文约定 $k$ 严格小于 $d$ 的元数，而 $delta$-规则针对的是完全应用，故译文改为 $V_1 dots V_n$，其中 $n = sans("arity") (d)$。]：
#tagged($(delta_d)$, $d space tau_1 dots tau_j space V_1 dots V_n --> M$)

再设有一组类型构造子，用 #sf[G] 表示其中任一类型构造子。每个类型构造子都有各自的元数，记为 $sans("arity") (sans("G"))$。类型扩展如下：
$ tau ::= dots | sans("G") space tau_1 dots tau_n $
我们假定类型遵守类型构造子的元数，_即_表达式 $sans("G") space tau_1 dots tau_n$ 中的 $n$ 等于 $sans("arity") (sans("G"))$。

常量的定型由初始类型环境 $Delta$ 给出：$Delta$ 把每个元数为 $n$ 的常量 $c$ 绑定到形如 $forall alpha_1. space dots forall alpha_j. tau_1 -> dots -> tau_n -> tau$ 的类型#footnote[译注　原文此式写作 $forall alpha_1. space dots forall alpha_j. tau_1 -> dots tau_n -> tau$，漏了 $dots$ 后的箭头；下文 $forall alpha_1 dots alpha_p. tau'_1 -> dots -> tau'_q -> tau$ 处同此。]。如果 $c$ 是构造子 $C$，则要求 $tau$ 最顶层的类型构造子不是箭头，而是某个类型构造子 #sf[G]；此时称 $C$ 是一个 #sf[G]-构造子。我们还要求 $Delta$ 在空环境中是良构的（因而是闭的）。常量的定型与变量相同，只是其类型要到 $Delta$ 中查找：
#rules(rule(name: "Cst", $c : tau in Delta$, text(fill: blue, $tack Gamma$), $Gamma tack c : tau$))
如果把定型约束考虑在内，对良类型的值还可以给出更严格的刻画：在上面的表述中，$i$ 至多是构造子类型方案中量化变量的数目，而且只要 $n$ 非零，$i$ 就等于这个数目。析构子也类似。例如，设构造子 $C$（或析构子 $d$）的元数为 $q$，类型为 $forall alpha_1 dots alpha_p. tau'_1 -> dots -> tau'_q -> tau$。对 $C$ 而言，以下各项都是值：
$
  C | C space tau_1 | dots | C space tau_1 dots tau_p | C space tau_1 dots tau_p space V_1 | dots | C space tau_1 dots tau_p space V_1 dots V_q
$
对 $d$ 而言，值最多只能取到第 $q - 1$ 个值实参#footnote[译注　原文此行将析构子 $d$ 写作 $c$。]：
$
  d | d space tau_1 | dots | d space tau_1 dots tau_p | d space tau_1 dots tau_p space V_1 | dots | d space tau_1 dots tau_p space V_1 dots V_(q-1)
$
当然，常量的定型与归约之间的联系还需要靠一些假设来建立。

#definition[
  _若 $delta$-归约保持定型，并保证原语的进展性，则称 $delta$-归约是可靠的，即：_
  - _若 $arrow(alpha) tack M_1 : tau$ 且 $M_1 scripts(-->)_delta M_2$，则 $arrow(alpha) tack M_2 : tau$。_
  - _若 $arrow(alpha) tack M_1 : tau$ 且 $M_1$ 具有形式
    $d space tau_1 dots tau_k space V_1 dots V_n$，其中 $n = upright(sans("arity")) (d)$，则存在 $M_2$ 使得 $M_1 scripts(-->)_delta M_2$。_
]

直观上，常量的进展性是说：析构子的定义域不得小于 $Delta$ 中其类型所规定的范围。

下文将证明，只要 $delta$-规则可靠，就足以保证扩展可靠。

例如，要添加单位常量，只需引入类型常量 $sans("unit")$，以及元数为 0、类型为 $sans("unit")$ 的构造子 $()$。由于没有添加原语，$delta$-归约显然是可靠的。因此，用单位类型扩展 System #sf[F] 是可靠的。

#exercise(id: "pairs-cst", name: "作为常量的序对")[
  把序对作为常量，重新表述 System #sf[F] 的序对扩展。检查 $delta$-规则的可靠性。
]

#exercise(id: "cond-cst", name: "条件式")[
  把布尔值连同条件式作为常量，给出相应的表述。这个扩展可靠吗？是不是有什么地方不对？你知道该如何修正吗？
]

#exercise(id: "list-cst", name: "列表")[
  1) 把列表作为常量，表述 System #sf[F] 的列表扩展。2) 验证这一扩展是可靠的。
]

#[*用不动点扩展 System #sf[F]*] 按值调用的不动点组合子 $Z$（见 §2）在 System #sf[F] 中不可定型：否则程序就可能陷入循环，而 System #sf[F] 中所有程序都会终止。

不过，我们可以引入不动点，把它作为一个二元原语，其定型假设为：
#tagged($in Delta$, $sans("fix") : forall alpha. forall beta. ((alpha -> beta) -> alpha -> beta) -> alpha -> beta$)
归约规则为：
#tagged($(delta_sans("fix"))$, $sans("fix") space tau_1 space tau_2 space V_1 space V_2 --> V_1 space (sans("fix") space tau_1 space tau_2 space V_1) space V_2$)
这一扩展的可靠性很容易检查。进展性由构造即可保证，因为 fix 并不析构值。至于主体归约，设 $Gamma tack sans("fix") space tau_1 space tau_2 space V_1 space V_2 : tau$。由定型规则的反演，$tau$ 必定等于 $tau_2$，而 $V_1$ 和 $V_2$ 在定型上下文 $Gamma$ 中的类型必定分别为 $(tau_1 -> tau_2) -> tau_1 -> tau_2$ 和 $tau_1$。于是不难构造出判断 $Gamma tack V_1 space (sans("fix") space tau_1 space tau_2 space V_1) space V_2 : tau$ 的推导。

#exercise(id: "any", name: "借助数据类型的递归")[
  在 #sf[ML] 中，只有一个构造子的数据类型可以用来模拟递归类型，这里是指这样一个类型 $sans("any")$：类型为 $sans("any") -> sans("any")$ 的值可以转换为类型为 $sans("any")$ 的值，反之亦然。给出这个类型在 #sf[ML] 中的定义。以添加新常量的形式描述这一扩展。验证 $delta$-规则的可靠性。

  利用这一扩展，在 #sf[ML] 中定义一个按值调用的不动点算子，其类型为
  $
    ((sans("any") -> sans("any")) -> sans("any") -> sans("any")) -> sans("any") -> sans("any")
  $
  要求既不使用 `let rec`，也不使用隐式递归类型（`-rectypes` 选项）。（不动点在 $lambda$-演算中或在带递归类型的 #sf[ML] 中的定义，参见习题 7。）
]

== 类型可靠性

下面证明带常量的 System #sf[F] 的类型可靠性，前提是 $delta$-归约可靠。

证明的结构与简单类型 $lambda$-演算的情形相似，也是由主体归约和进展性得出类型可靠性。主体归约用到以下辅助引理：定型规则的反演（引理 13）、置换（引理 14）、弱化（引理 15）、表达式代换（引理 16）、类型代换（引理 17）以及定型的组合性（引理 18）。

#lemma(name: "定型规则的反演")[
  设 $Gamma tack M : tau$。
  #text(fill: luma(130))[
  - 若 $M$ 是变量 $x$，则 $x in dom(Gamma)$ 且 $Gamma(x) = tau$。
  - 若 $M$ 是 $lambda x : tau_0. M_1$，则 $tau$ 具有形式 $tau_0 -> tau_1$，且
    $Gamma, x : tau_0 tack M_1 : tau_1$。
  - 若 $M$ 是 $M_1 space M_2$，则存在某个类型 $tau_2$，使得 $Gamma tack M_1 : tau_2 -> tau$ 且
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
  形式上，证明是对 $M$ 作归纳。关键在于注意到：如果 $Gamma$ 和 $Gamma'$ 都良构且互为置换，那么两者作为部分函数是等价的，_即_给出相同的绑定，并且能以相同的方式扩展。
]

#lemma(name: "弱化")[
  若 $Gamma tack M : tau$ 且 $tack Gamma, Gamma'$，则 $Gamma, Gamma' tack M : tau$。
]

#proof[
  只需证明 $Gamma'$ 为 $x : tau'$ 或 $alpha$ 时引理成立，再对 $Gamma'$ 的长度作归纳，即得一般情形。这两种情形可以一并证明，证明是对 $M$ 作归纳。证明与简单类型 $lambda$-演算的相似，只是情形更多。值抽象和类型抽象的情形要用到置换引理。具体如下#footnote[译注　原文本证明中变量名多处混用（$x$/$y$、$M_1$/$M_2$、$alpha$/$beta$，常量情形中把 $c : tau$ 写作 $y : tau$，值抽象情形中把 $Gamma, y : tau_1$ 写作 $Gamma, y : tau$），译文已按上下文统一。]：

  _情形 $M$ 为 $y$_：由定型的反演，判断必定由规则 #rule-name("Var") 推出，因此 $y : tau$ 在 $Gamma$ 中，当然也在 $Gamma, Gamma'$ 中。于是由规则 #rule-name("Var") 得出结论。

  _情形 $M$ 为 $c$_：由定型的反演，判断必定由规则 #rule-name("Cst") 推出，因此 $c : tau$ 在 $Delta$ 中，由规则 #rule-name("Cst") 得出结论。

  _情形 $M$ 为 $lambda y : tau_1. M_1$_：_不失一般性_，可以选取 $y$，使之与 $Gamma$ 和 $Gamma'$ 不相交（*1*）。由定型的反演，判断必定由规则 #rule-name("Abs") 推出，因此 $Gamma, y : tau_1 tack M_1 : tau_2$，其中 $tau$ 为
  $tau_1 -> tau_2$。因为 $Gamma, y : tau_1$ 是良构的，所以由 (1)，$Gamma, y : tau_1, Gamma'$ 和
  $Gamma, Gamma', y : tau_1$ 都是良构的（*2*）。由归纳假设，有 $Gamma, y : tau_1, Gamma' tack M_1 : tau_2$。利用置换引理和 (2)，有 $Gamma, Gamma', y : tau_1 tack M_1 : tau_2$。由规则 #rule-name("Abs") 得出结论。

  _情形 $M$ 为 $Lambda beta. M_1$_：_不失一般性_，可以选取 $beta$，使之与 $Gamma$ 和 $Gamma'$ 不相交（*3*）。由定型的反演，判断必定由规则 #rule-name("Tabs") 推出，因此 $Gamma, beta tack M_1 : tau_1$，其中
  $forall beta. tau_1$ 等于 $tau$。因为 $Gamma, beta$ 是良构的，所以由 (3)，$Gamma, beta, Gamma'$ 和
  $Gamma, Gamma', beta$ 都是良构的（*4*）。由归纳假设，有 $Gamma, beta, Gamma' tack M_1 : tau_1$。利用置换引理，得 $Gamma, Gamma', beta tack M_1 : tau_1$，再由规则 #rule-name("Tabs") 得出结论。

  _情形 $M$ 为 $M_1 space M_2$ 或 $M_1 space tau_1$_：先对定型作反演，再对各前提应用归纳假设，最后由规则 #rule-name("App") 或 #rule-name("Tapp") 得出结论。
]

#lemma(name: "表达式代换，加强形式")[\
  若 $Gamma, x : tau_0, Gamma' tack M : tau$ 且 $Gamma tack M_0 : tau_0$，则
  $Gamma, Gamma' tack [x |-> M_0] M : tau$。
]

与简单类型 $lambda$-演算中一样，这里加强了引理，允许任意上下文 $Gamma'$。我们还推广了引理，允许左侧有任意上下文 $Gamma$，并允许用任意表达式 $M_0$ 代换 $x$#footnote[译注　原文写作“任意表达式 $M$”。]，因为这样做不会使证明变得复杂（而且后面要用到这个更强的结果）。证明与简单类型 $lambda$-演算的相似，只是多了几种情形。#details("proof-expr-subst")

#exercise[写出证明的细节。]

#lemma(name: "类型代换，加强形式")[\
  若 $Gamma, alpha, Gamma' tack M : tau$ 且 $Gamma tack tau_0$，则 $Gamma, theta Gamma' tack theta M : theta tau$，其中 $theta$ 为 $[alpha |-> tau_0]$。
]

与表达式代换一样，我们加强了这个引理，并把空环境推广为任意环境，因为这不会使证明变得复杂，却能得到更强的结果。这个引理与表达式代换引理相似，但代换还必须作用于环境 $Gamma'$ 和结果类型 $tau$，因为 $alpha$ 可能在其中自由出现。

证明是对 $M$ 作归纳。值得注意的是类型抽象和值抽象的情形，它们需要引理的加强形式，即右侧允许有任意定型上下文 $Gamma'$。有了加强形式，证明就很直接了。#details("proof-type-subst")

#exercise[写出证明的细节。]

#lemma(name: "组合性")[
  若 $Gamma tack E[M] : tau$，则存在一个类型变量序列 $arrow(alpha)$ 和一个类型 $tau'$，使得
  $Gamma, arrow(alpha) tack M : tau'$，并且凡是满足 $Gamma, arrow(alpha) tack M' : tau'$ 的 $M'$，也都满足
  $Gamma tack E[M'] : tau$。
]

#proof[
  证明是对 $E$ 作情形分析。每种情形都很容易。与简单类型 $lambda$-演算的主要区别在于，类型抽象
  $Lambda alpha. E_0$ 的情形需要在环境中加入类型变量。
]

注意，对 $M'$ 作类型检查时，所用的上下文是 $Gamma$ 加上 $arrow(alpha)$，因为上下文 $E$ 中的洞可能位于类型抽象之下。记号 $arrow(alpha)$ 表示（可能为空的）类型变量序列。

#theorem(name: "主体归约")[
  归约保持定型。\
  若 $Gamma tack M : tau$ 且 $M --> M'$，则 $Gamma tack M' : tau$。
]

证明是对 $M --> M'$ 的推导作归纳。利用前面的引理以及 $delta$-归约的主体归约假设，证明很直接。

#proof[
  证明是对 $M --> M'$ 的推导作归纳，再对 $Gamma tack M : tau$（*1*）的定型推导作反演。

  _情形 $(lambda x : tau'. M_1) space V --> [x |-> V] M_1$_：由反演，(1) 的定型推导具有如下形式#footnote[译注　原文此情形标题中写作 $lambda x : tau_1. M_1$，而推导树中写作 $tau'$，译文统一为 $tau'$；下文原文称“值代换引理”（value-substitution Lemma），译文按实际所用的引理 16 译为“表达式代换引理”。]：
  #rules(rule(name: "App",
    rule(name: "Abs", $Gamma, x : tau' tack M_1 : tau #h(0.2em) bold((2))$,
      $Gamma tack (lambda x : tau'. M_1) : tau' -> tau$),
    $Gamma tack V : tau' #h(0.2em) bold((3))$,
    $Gamma tack (lambda x : tau'. M_1) space V : tau #h(0.2em) (1)$))
  对 (2) 和 (3) 应用表达式代换引理（引理 16），即得所需结果。

  _情形 $(Lambda alpha. V) space tau_0 --> [alpha |-> tau_0] V$_：由 (1) 的反演，有
  $Gamma, alpha tack V : tau_1$（*4*），其中 $tau$ 为 $[alpha |-> tau_0] tau_1$。对 (4) 应用类型代换引理，即得所需结果 $Gamma tack [alpha |-> tau_0] V : tau$。

  _情形 $E[M_0] --> E[M'_0]$_：假设是 $M_0 --> M'_0$。设 $Gamma tack E[M_0] : tau$。由组合性，存在某个类型
  $tau_0$ 和类型变量序列 $arrow(alpha)$，使得 $Gamma, arrow(alpha) tack M_0 : tau_0$（*5*），并且对所有满足
  $Gamma, arrow(alpha) tack M'_0 : tau_0$ 的 $M'_0$，都有 $Gamma tack E[M'_0] : tau$。因此只需证明
  $Gamma, arrow(alpha) tack M'_0 : tau_0$，而对 (5) 应用归纳假设即得此式。
]

值的分类引理是证明进展性的关键；考虑到多态类型和构造类型，这里要对它稍作修改。因为允许在类型抽象之下求值，引理必须针对任意一组类型变量 $arrow(alpha)$ 来陈述，而不能只针对空上下文。

#lemma(name: "分类")[
  设 $arrow(alpha) tack V : tau$。
  - 若 $tau$ 是箭头类型，则 $V$ 要么是函数，_要么是常量对值的部分应用。_
  - 若 $tau$ 是多态类型，则 $V$ 要么是对值的类型抽象，_要么是常量对类型的部分应用。_
  - 若 $tau$ 是构造类型，则 $V$ 是由构造子构造的值。

  如果把构造子按各自关联的类型构造子分组，最后一种情形还可以细化：若 $tau$ 最顶层的类型构造子是 #sf[G]，则 $V$ 是用某个
  #sf[G]-构造子构造的值。
]

证明与简单类型 $lambda$-演算的相似。

进展性重新陈述如下：

#theorem(name: "进展性，加强形式")[
  良类型、不可归约的闭项（不含自由的项变量）是值：若 $arrow(alpha) tack M : tau$ 且 $M arrow.r.not$，则 $M$ 是某个值 $V$。
]

该定理作了加强：定型上下文是类型变量序列 $arrow(alpha)$，而不是空环境。这样就可以对 $M$ 作归纳和情形分析来证明，主要依靠值的分类引理和 $delta$-归约的进展性假设。

#proof[
  证明是对 $M$（的定型推导）作归纳。设 $arrow(alpha) tack M : tau$ 且 $M$ 不可归约。

  _情形 $M$ 为 $x$_：这种情形不可能出现，因为 $x$ 在 $arrow(alpha)$ 中不是良类型的。

  _情形 $M$ 为 $c$_：此时 $M$ 是值，符合预期。若 $c$ 是构造子，部分应用和完全应用都是值；若 $c$ 是析构子，其元数大于零，故尚未完全应用。#footnote[译注　原文此情形仅作“此时 $M$ 是值（完全应用的构造子或部分应用的析构子），符合预期”；译文将括号中的说明展开为按构造子/析构子分别讨论，并补上了构造子的部分应用。]

  _情形 $M$ 为 $lambda x : tau. M_1$_：此时 $M$ 是一个值，符合预期。#footnote[译注　原文此处复用 $tau$ 作为参数的类型标注，与开头假设 $arrow(alpha) tack M : tau$ 中 $M$ 整体的箭头类型 $tau$ 重名，严谨起见应记为 $tau_0$ 等新变量。]

  _情形 $M$ 为 $M_1 space M_2$_：此时 $arrow(alpha) tack M_1 : tau_2 -> tau$#footnote[译注　原文作 $arrow(alpha) tack M_1 : tau_2 -> tau_1$；按应用规则，结果类型应为 $tau$，故译文改正。]且 $arrow(alpha) tack M_2 : tau_2$。$[thin] space M_2$ 是求值上下文，所以 $M_1$ 不可归约；由归纳假设，$M_1$ 是值。既然 $M_1$ 是值，$M_1 space [thin]$ 也是求值上下文，所以 $M_2$ 不可归约；由归纳假设，$M_2$ 也是值。应用 $M_1 space M_2$ 本身不能归约，所以 $M_1$ 不是函数；但 $M_1$ 具有箭头类型，由分类引理，它是常量对值的部分应用。因此 $M$ 本身是常量对值的应用。$M$ 不能归约，所以由 $delta$-规则的进展性假设，$M$ 不是析构子的完全应用。因此，$M$ 要么是构造子的完全应用，要么是常量对值的部分应用。两种情况下 $M$ 都是值。

  _情形 $M$ 为 $Lambda beta. M_1$_：此时 $arrow(alpha), beta tack M_1 : tau_1$。类型抽象是求值上下文，所以 $M_1$ 不可归约。由归纳假设，$M_1$ 是值，因此 $M$ 也是值。

  _情形 $M$ 为 $M_1 space tau_1$_：此时 $arrow(alpha) tack M_1 : forall alpha. tau_2$，且 $tau$ 等于
  $[alpha |-> tau_1] tau_2$。类型应用是求值上下文，所以 $M_1$ 不可归约；由归纳假设，$M_1$ 是值。因为 $M$ 不可归约，所以 $M_1$ 不是类型抽象；但 $M_1$ 具有多态类型，由分类引理，$M_1$ 是某个常量 $c$ 对类型的应用，从而 $M$ 本身也是 $c$ 对类型的应用。因为 $M$ 不可归约，所以由 $delta$-规则的进展性假设，要么 $c$ 是构造子，要么这个应用是部分应用。两种情况下 $M$ 都是值#footnote[译注　原文此处将“构造子”写成了“析构子”。]。
]

#theorem(name: "正规化")[在纯 System #sf[F] 中，归约总会终止。]

不仅按值调用的归约如此，任意归约也都会终止。这个定理的证明很难，它推广了简单类型 $lambda$-演算的证明方法；证明出自 Girard (1972)（另见 Girard et al. (1990)）。

== 类型擦除语义

前面给出的是 System #sf[F] 的显式类型变体。本节验证其语义确实是类型擦除的，因此 System #sf[F] 也有隐式类型的表述。

=== 隐式类型 System #sf[F]

System #sf[F] 的隐式类型版本可以定义如下。项的语法和动态语义与带常量的无类型 $lambda$-演算相同，但我们只接受 $lambda$-演算的一部分项，即能由 #sf[F] 中的项经类型擦除得到的那些。

我们用 $ceil(sans("F"))$ 表示隐式类型项的集合，用 #sf[F] 表示显式类型项的集合；用字母 $a$、$v$ 和 $e$ 分别表示隐式类型的项、值和求值上下文，沿用无类型 $lambda$-演算的记号。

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

这个项集也可以用直接作用于无标注项的定型规则来刻画。把 #sf[F] 的定型规则里项中的类型信息全部去掉，就得到这些规则，列于#ref(<fig-if>)。规则名加前缀 #rule-name("iF-")，以区别于显式 System #sf[F] 的定型规则。

不出所料，擦除了项中的类型信息之后，引入和消去全称量词的规则就不再是语法制导的了。

#remark[
  注意，规则 #rule-name("iF-Tabs") 的前提显式引入了变量 $alpha$；按照关于如何构成类型环境的约定，这隐含着一个附加条件 $alpha fresh Gamma$。#footnote[译注　本注记中原文两处称规则 Tabs，下文又称 Tabs-Bis；所指实为#ref(<fig-if>)中的隐式定型规则，译文统一写作 #rule-name("iF-Tabs") 与 #rule-name("iF-Tabs-Bis")。]

  在隐式类型 System #sf[F] 中，与 #sf[ML] 一样，往往不在定型上下文中写明类型变量的引入。（在 System #sf[F] 的某些扩展中，类型变量可能带有 kind 或界，这时必须显式引入。）如果我们也这样做，就需要给规则 #rule-name("iF-Tabs") 加上一个显式的附加条件：
  #rules(rule(name: "iF-Tabs-Bis", $Gamma tack a : tau$, text(fill: blue, $alpha fresh Gamma$),
    $Gamma tack a : forall alpha. tau$))
  省略这一附加条件会导致_不可靠_。下面第一棵树是任意类型间的_强制转换_（#sf[OCaml] 中的 `Obj.magic`）的定型推导。这等价于使用非良构的上下文，如第二棵树所示，它是显式类型系统中的相应推导。记 $Gamma_0 = alpha_1, alpha_2$，$N = (Lambda alpha_1. x) space alpha_2$。#footnote[译注　原文第二棵树省略了项中的类型抽象和类型应用，且颠倒了结论中 $x$ 和 $alpha_1$ 的位置。这里补全了显式项和外层类型变量的上下文（引入 $Gamma_0$ 与 $N$），并把两棵树根部的规则名（原文分别为 iF-Tabs-Bis 与 Tabs）加上上标 2，表示连用两次。原文此句作“下面左侧是一个类型强制转换（#sf[OCaml] 中的 _Obj.magic_）的定型推导，它等价于使用非良构的上下文（右侧）”，译文按两棵树的内容改写。]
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
  不妨这样直观地理解：判断 $Gamma tack a : tau$ 对应于逻辑断言 $forall macron(alpha). (Gamma => (a : tau))$，其中
  $macron(alpha)$ 是该判断的自由类型变量，次序任意。照此理解，#rule-name("iF-Tabs-Bis") 对应于公理：
  #tagged([若 $alpha fresh P$], $forall alpha. (P => Q) quad equiv quad P => (forall alpha. Q)$)
  如果没有附加条件，这条公理显然不成立。
]

下面的引理说明，$ceil(sans("F"))$ 的两种定义是一致的；换个等价的说法，隐式类型 System #sf[F] 的类型系统与显式类型 System #sf[F] 的类型系统是一致的。证明显而易见。

#lemma[
  在隐式类型 System #sf[F] 中 $Gamma tack a : tau$ 成立，当且仅当存在显式类型表达式 $M$，其擦除为 $a$，且
  $Gamma tack M : tau$。
]

例如，考虑 $ceil(sans("F"))$ 中的项 $a_0 = lambda f x y. (f space x, f space y)$。它的一个带有显式类型抽象和标注的版本是：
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
这就引出一个问题：$tau_1$ 和 $tau_2$ 这两个类型，哪一个更一般？$tau_1$ 要求第二和第三个参数具有共同的类型，而 $tau_2$ 要求第一个参数是多态的。

#exercise(id: "distrib", name: "序对映射的两个不可比类型")[
  找出两个项 $a_1$ 和 $a_2$，使得 $a_1$ 具有类型 $tau_1$ 但不具有类型 $tau_2$，而 $a_2$ 则相反。（只需给出 $a_1$ 和 $a_2$，不必证明它们具有或不具有相应的类型。）
]

这提示我们，这两个类型不可比较，即_任何一个都不可能是另一个的实例_#footnote[译注　习题 30 的原标题为“Distrib pair, disjoint types”（序对分配，不相交的类型），但项 $a_0$ 同时具有这两个类型，二者并非不相交，故译文改题为“序对映射的两个不可比类型”；习题 31 的原标题“Distrib pair in $F^omega$”相应译为“$sans("F")^omega$ 中的序对映射”。]。

直观上，可以从语义的角度，把闭类型看作（_即_解释为）该类型的项的集合，把实例关系看作类型之间的包含关系。照此看来，$tau_1$ 和 $tau_2$ 确实不可比较。这并不意味着 $a_0$ 没有主类型：仍有可能存在一个类型 $tau_0$，它包含 $a_0$，并且包含于 $tau_1$ 和 $tau_2$（的解释）的交集。事实上，在更丰富的系统（例如 System $sans("F")^omega$）中就能做到这一点。

#exercise(id: "distrib-fw", name: [$sans("F")^omega$ 中的序对映射])[
  （了解 System $sans("F")^omega$ 的读者才需要做。）在 System $sans("F")^omega$ 中为 $a_0$ 找一个类型 $tau_0$，使它比 $tau_1$ 和 $tau_2$ 都更一般，_即_由 $tau_0$ 出发，用规则 #rule-name("Inst-Gen") 可以得到 $tau_1$ 和 $tau_2$。
]

=== 类型实例 <gloss-retyping-context>

要作形式推理，首先必须定义 $tau_2$ 是 $tau_1$ 的_实例_是什么意思；等价地说，就是定义 $tau_1$ _比 $tau_2$ 更一般_是什么意思。可以有多种定义。在 System #sf[F] 中，_实例_关系通常由如下规则定义：
#rules(rule(name: "Inst-Gen", $arrow(beta) fresh forall arrow(alpha). tau$,
  $forall arrow(alpha). tau <= forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$))
注意 $arrow(alpha)$ 和 $arrow(beta)$ 代表（可能为空的）类型变量序列。可以证明，若 $tau_1 <= tau_2$，则任何具有类型 $tau_1$ 的项也具有类型 $tau_2$；也就是说，在隐式类型版本中，如下规则是_可容许的_#footnote[如果添加一条规则不改变判断的有效性，则称该规则是_可容许的_。也就是说，这条规则至多只是让原本就有效的判断多出一些推导。]：
#rules(rule(name: "Sub", $Gamma tack a : tau_1$, $tau_1 <= tau_2$, $Gamma tack a : tau_2$))
也许令人惊讶的是，在我们对 System #sf[F] 的表述中，这条规则并不是_可推导的_#footnote[如果一条规则可以用一棵前提和结论都与之相同的子推导树来代替，则称该规则是_可推导的_。]。虽然有如下推导，
#rules(rule(name: [Gen#super[$*$]],
  rule(name: [Inst#super[$*$]], $Gamma, arrow(beta) tack a : forall arrow(alpha). tau$,
    $Gamma, arrow(beta) tack a : [arrow(alpha) |-> arrow(tau)] tau$),
  $Gamma tack a : forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$))
但前提 $Gamma, arrow(beta) tack a : forall arrow(alpha). tau$ 要从假设 $Gamma tack a : forall arrow(alpha). tau$ 得出，只能应用弱化（可以先重命名绑定变量，使 $arrow(beta)$ 对 $Gamma$ 也新鲜，从而保证扩展后的环境良构）。如果不作弱化，单在上下文 $Gamma$ 中，$arrow(tau)$ 未必良构，因为其中可能含有 $arrow(beta)$ 中的变量，而规则 #rule-name("Inst") 要求 $arrow(tau)$ 良构。#footnote[译注　原文把环境的良构性归于规则 #rule-name("Gen")（实为 #rule-name("Inst-Gen")）的附加条件 $arrow(beta) fresh forall arrow(alpha). tau$，此处补上对 $Gamma$ 取新鲜变量的要求，正如下文的条件 (6) 所示；后句要求 $arrow(tau)$ 良构的规则原文亦误作 #rule-name("Gen")，实为实例化规则 #rule-name("Inst")，译文已改正。]

不过，如果 System #sf[F] 的表述不在 $Gamma$ 中显式引入类型变量，那么_类型_变量的弱化就是内建的、隐式的，规则 #rule-name("Sub") 也就变得可推导了。（可见可推导性这个概念有些脆弱，它依赖于规则的表述方式。）

读者也许还想知道，实例关系在显式类型 System #sf[F] 中对应于什么。设 $Gamma tack M : tau_1$ 且 $tau_1 <= tau_2$。怎样才能让 $M$ 以类型 $tau_2$ 出现？显式类型的项具有唯一的类型，所以类型为 $tau_1$ 的项 $M$ 本身不可能又具有类型 $tau_2$。不过，我们可以在 $M$ 外面包上一层 _retyping context_，把类型为 $tau_1$ 的项变换为类型为 $tau_2$ 的项。由于 $tau_1 <= tau_2$，类型 $tau_1$ 和 $tau_2$ 必定分别具有形式 $forall arrow(alpha). tau$ 和 $forall arrow(beta). [arrow(alpha) |-> arrow(tau)] tau$，其中 $arrow(beta) fresh forall arrow(alpha). tau$。_不失一般性_，可以假定 $arrow(beta) fresh Gamma$（*6*），因为只要重命名绑定变量 $arrow(beta)$，总能满足这一点。于是就有下面左侧的伪推导（其中弱化引理用作伪定型规则 #rule-name("Weakening")），它可以缩写为右侧的可容许定型规则 #rule-name("Sub")。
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
在 #sf[F] 中，我们更愿意把子类型写成判断 $Gamma tack tau_1 <= tau_2$，而不写成二元关系 $tau_1 <= tau_2$。这个判断还意味着 $Gamma tack tau_1$ 和 $Gamma tack tau_2$ 成立，因此可以同时跟踪类型的良构性。

在前面的例子中，子类型判断 $Gamma tack tau_1 <= tau_2$ 由包裹上下文 $Lambda arrow(beta). [thin] space arrow(tau)$ 见证。这个上下文只由类型抽象和类型应用组成，会改变放入洞中的项的类型，但不改变其行为，因此称为 _retyping context_。更一般地，可以允许在表达式外面任意包裹类型抽象和类型应用。与例子中一样，这样的包裹永远不会改变类型擦除。因此，retyping context 由如下文法定义：
$ cal(R) ::= [thin] | Lambda alpha. cal(R) | cal(R) space tau $
（注意这里的 retyping context 可以任意深，这与前面定义的单节点求值上下文 $E$ 不同。）

我们还可以为 retyping context 定义定型判断 $Gamma tack cal(R)[tau_1] : tau_2$：当 $x$ 对 $Gamma$ 和 $cal(R)$ 都新鲜#footnote[译注　原文仅要求“$x$ 不出现在 $cal(R)$ 中”；译文补上了对 $Gamma$ 新鲜的条件，以保证 $Gamma, x : tau_1$ 良构。]时，令此判断等价于 $Gamma, x : tau_1 tack cal(R)[x] : tau_2$。也可以用原始定型规则直接定义这个判断。由定型的组合性可得_若 $Gamma tack M : tau_1$ 且 $Gamma tack cal(R)[tau_1] : tau_2$，则 $Gamma tack cal(R)[M] : tau_2$。_

现在可以用 retyping context 给出子类型的另一个等价定义：$Gamma tack tau_1 <= tau_2$ _当且仅当存在 retyping context $cal(R)$，使得 $Gamma tack cal(R)[tau_1] : tau_2$。_

注意 retyping context（_例如_类型实例）只能改变最外层的多态。特别是，它既不能弱化函数的结果类型，也不能强化函数的参数类型。

=== System $sans("F")_eta$ 中的 type containment <gloss-type-containment>

Type containment 是另一种语法上的实例概念，由 Mitchell (1988) 引入。它的表达力更强，还能变换类型的内部。它可以在语法上用如下一组规则定义：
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
采用这个更大的实例关系后，规则 #rule-name("Sub") 就不再是可容许的，因为它能为更多的项定型。不过，这条规则仍然是可靠的，也就是说，把 #rule-name("Sub") 作为原始定型规则加入，并不破坏类型可靠性。所得的类型系统称为 System $sans("F")_eta$，因为它也是 System #sf[F] 在 $eta$-展开下的闭包；也就是说，一个项属于 System $sans("F")_eta$，当且仅当它可以由 System #sf[F] 中的某个项经 $eta$-变换得到。

#exercise(id: "containment")[
  1) 证明当 $alpha in.not ftv(tau)$ 时 $forall alpha. tau equiv tau$。2) 证明规则 #rule-name("Distributivity")
  可以替换为较弱的规则：
  #rules(rule(name: "Distrib-Right", $alpha in.not ftv(tau_1)$,
    $forall alpha. (tau_1 -> tau_2) <= tau_1 -> (forall alpha. tau_2)$))
]

也许有人会问，System $sans("F")_eta$ 带来了什么 System #sf[F] 原本没有的东西。考虑 $ceil(sans("F"))$ 中的恒等函数 _id_；它具有类型 $tau_(italic("id")) eq.delta forall alpha. alpha -> alpha$#footnote[译注　原文未定义记号 $tau_(italic("id"))$，只在下面的式子中直接使用；译文在此处补出其定义。]，但也具有许多其他的、彼此不可比较的类型。例如，它具有类型 $(forall alpha. alpha) -> forall alpha. alpha -> alpha$，尽管这一类型的函数永远无法应用，因为没有类型为 $forall alpha. alpha$ 的值可以作为参数传入；它还具有更有意思的类型 $forall alpha. (forall alpha. alpha -> alpha) -> (alpha -> alpha)$。这些类型在 $ceil(sans("F"))$ 中不可比较，到了 System $sans("F")_eta$ 中就变得可以比较。例如，在 System $sans("F")_eta$ 中有：
$
  tau_(italic("id")) <= mat(delim: "(",
    (forall alpha. alpha) -> (forall alpha. alpha), <=, (forall alpha. alpha) -> tau_(italic("id"));
    forall beta. (beta -> beta) -> (beta -> beta), <=, forall beta. tau_(italic("id")) -> (beta -> beta))
  <= forall beta. (forall alpha. alpha) -> (beta -> beta)
$
类型 $forall alpha. alpha -> alpha$ 实际上是 _id_ 在 System $sans("F")_eta$ 中的主类型。类似地，下面定义的函数 _ch_ 在 System $sans("F")_eta$ 中也有主类型：
$
  italic("ch") quad eq.delta quad lambda x. lambda y. sans("if") space M space sans("then") space x space sans("else") space y
  quad : quad forall beta. beta -> beta -> beta
$
然而，许多表达式在 System $sans("F")_eta$ 中仍然没有最一般的类型。要看清困难所在，考虑把 _ch_ 应用于 _id_ 所得的 _chid_。它该如何定型？如果让 _id_ 保持多态，那么 _chid_ 的类型为 $(forall alpha. alpha -> alpha) -> (forall alpha. alpha -> alpha)$，记为 $tau_1$；反之，如果将 _id_ 实例化（就像 #sf[ML] 中那样，使用时自动实例化类型方案），那么 _chid_ 的类型为 $forall alpha. (alpha -> alpha) -> (alpha -> alpha)$，记为 $tau_2$。这两个类型在 System #sf[F] 中不可比较。尽管在 System $sans("F")_eta$ 中有 $tau_2 <= tau_1$#footnote[译注　原文误作 $tau_1 <= tau_2$。由 #rule-name("Distributivity") 可得 $tau_2 <= tau_1$，下面的强制转换上下文也正是由类型 $tau_2$ 构造出类型 $tau_1$；反方向因参数位置的逆变而不成立。]
（由强制转换上下文
$lambda x : forall alpha. alpha -> alpha. Lambda alpha. ([tau_2] space alpha) space (x space alpha)$ 见证），因而可以赋予 _chid_ 类型 $tau_2$，同时仍能把它当作类型 $tau_1$ 的项使用，但这多半是碰巧，并非一般情形：如果把 _ch_ 换成在三个参数中作选择的 $italic("ch")_3$，那么 $italic("ch")_3 space italic("id")$ 在 System $sans("F")_eta$ 中就没有主类型。

System $sans("F")_eta$ 扩充了 System #sf[F] 的类型实例关系，从而增强了表达力，而类型语言（以及除 #rule-name("Sub") 之外的其他定型规则）都没有改动。

为了让更多的表达式具有主类型，Le Botlan 和 Rémy (2009) 建议在类型语言中加入一种新的量化形式 $forall alpha >= tau_1. tau_2$。直观上，它表示 $tau$ 取遍 $tau_1$ 的所有实例时，各个类型 $[alpha |-> tau] tau_2$ 组成的集合。这样，实例关系就内化到了类型语言之中。于是可以赋予 _chid_ 类型 $forall (beta >= forall alpha. alpha -> alpha). beta -> beta$，再为 $beta$ 选取 $forall alpha. alpha -> alpha$ 的特定实例，就能重新得到 $(forall alpha. alpha -> alpha) -> (forall alpha. alpha -> alpha)$ 和 $forall alpha. (alpha -> alpha) -> (alpha -> alpha)$。与 System $sans("F")_eta$ 不同，这一方法对更一般的例子 $italic("ch")_3 space italic("id")$ 也适用。

语言 #sf[MLF] 是为部分类型重建设计的，其中的程序只带部分标注：函数的某个参数如果以多态方式使用，用户才需要给出它的类型。类型系统的设计原则是隐式地利用已有的多态，但从不猜测多态。已有的多态要么来自类型泛化（与 #sf[ML] 中一样），要么来自用户提供的类型标注。每个表达式都有主类型，这是相对于给定的类型标注而言的。详见 Le Botlan and Rémy (2009) 与 Rémy and Yakobowski (2008)。

=== 主定型的定义 <gloss-principal-typing>

这里，表达式 $M$ 的 typing 是指使 $Gamma tack M : tau$ 成立的二元组 $(Gamma, tau)$。理想情况下，类型系统应当满足_主定型性质_（Wells, 2002）：
#block(inset: (left: 2em, right: 2em))[
  _每个良类型的项 $M$ 都有一个主定型，其实例恰好是 $M$ 的所有 typing。_
]
这一性质是否成立取决于_实例_的定义。实例关系越宽松，就越有希望拥有主定型。

前面考虑的实例关系都是在语法上定义的。如果按某个语法上的实例定义不存在主定型，原因可能在于实例关系选得不好。为了避免这种任意性，Wells (2002) 引入了一个更偏_语义_的实例概念。他指出，一旦类型系统固定下来，就可以事后定义最宽松的实例概念：
#block(inset: (left: 2em, right: 2em))[
  _一个 typing $theta_1$ 比另一个 typing $theta_2$ 更一般，当且仅当每个具有 $theta_1$ 的项也具有 $theta_2$。_
]
在合理的实例概念中，这是最大的一个：$<=$ 定义为使子类型规则可容许的最大关系。

这一定义可以用来证明，某个系统在_任何_合理的“实例”定义下都_没有_主定型。那么，哪些系统有主定型呢？如果采用基于代换的实例概念，_简单类型 $lambda$-演算具有主定型_（见类型推断一讲）。Wells (2002) 证明了 _System #sf[F] 和 System $sans("F")_eta$ 都没有主定型_。更早的结果还表明，_System $sans("F")_eta$ 的实例关系不可判定_（Wells, 1995; Tiuryn and Urzyczyn, 2002），_System #sf[F] 和 System $sans("F")_eta$ 的类型推断也都不可判定_（Wells, 1999）。

不过也有一些正面的结果。某些_交类型_系统具有主定型（Wells, 2002），但这些系统非常复杂，尚未得到实际应用。

具有_主类型_是一个较弱的性质：给定环境 $Gamma$ 和表达式 $M$，是否存在 $M$ 在 $Gamma$ 中的类型 $tau$，使得 $M$ 在 $Gamma$ 中的所有其他类型都是 $tau$ 的实例？Damas 和 Milner 的类型系统（接下来介绍）没有_主定型_，但有_主类型_和_可判定的类型推断_。

=== 隐式类型 System #sf[F] 的类型可靠性 <gloss-retyping-fn>

主体归约和进展性蕴涵 System #sf[F] _显式_类型版本的可靠性。那么_隐式_类型版本呢？能否复用显式类型版本的可靠性证明？能否把主体归约和进展性从 #sf[F] 拉回到 $ceil(sans("F"))$？

就进展性而言，给定 $ceil(sans("F"))$ 中一个良类型且不含自由项变量#footnote[译注　“且不含自由项变量”为译者所加，原文仅作“良类型的项 $a$”。]的项 $a$，我们能否在 #sf[F] 中找到一个擦除为 $a$ 的项 $M$，使得 $M$
是值或可以归约，从而断定 $a$ 是值或可以归约？就主体归约而言，给定 $ceil(sans("F"))$ 中类型为 $tau$ 且归约到 $a_2$ 的项 $a_1$，我们能否在 #sf[F] 中找到擦除为 $a_1$ 的项 $M_1$，并证明 $M_1$ 归约到某个擦除为 $a_2$ 的项 $M_2$，从而断定 $a_2$ 的类型就是 $a_1$ 的类型？这两种推理都需要_类型擦除_的语义。前面说过显式类型 System #sf[F] 具有擦除语义，现在就来验证这一点。

这里与简单类型 $lambda$-演算有所不同：显式类型项上的类型应用归约在类型擦除后就消失了，因此两种归约不可能_完全_一致。形式化的办法是把归约步骤分为两类：一类是 $beta delta$-步骤，对应于 $beta$ 或 $delta$ 规则，类型擦除必须保持这些步骤；另一类是 $iota$-步骤，对应于类型应用的归约，在类型擦除时消失。这可以概括为下图：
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

我们称这样就在有类型项上的归约与其擦除上的归约之间建立了_忽略 $iota$-步骤的互模拟_。互模拟可以分解为正向模拟和逆向模拟。

#lemma(name: "正向模拟")[
  忽略 $iota$-步骤时，$ceil(sans("F"))$ 中的归约可以模拟 #sf[F] 中的归约。设 $Gamma tack M : tau$。则：\
  1) 若 $M scripts(-->)_iota M'$，则 $ceil(M) = ceil(M')$\
  2) 若 $M scripts(-->)_(beta delta) M'$，则 $ceil(M) scripts(-->)_(beta delta) ceil(M')$
]

逆方向较难陈述，因为类型擦除不是双射：对 $ceil(sans("F"))$ 中给定的表达式，#sf[F] 中通常有许多表达式擦除后都是它。

#lemma(name: "逆向模拟")[
  设 $Gamma tack M : tau$ 且 $ceil(M) --> a$。则存在项 $M'$ 使得 $M scripts(-->)_iota^* scripts(-->)_(beta delta) M'$ 且
  $ceil(M') = a$。
]

当然，只有 $delta$-规则本身不依赖于类型信息，语义才可能是类型擦除的。首先，$delta$-归约需要在类型擦除上有定义。对 $delta$-归约的一些具体例子，可以直接证明这一定理。

不过，为了避免把同样的推理重复多次，最好让 $delta$-归约保持抽象。这样就必须假定：单就 $delta$-归约而言，类型擦除建立了互模拟。

#[*关于 $delta$ 的假设。*] 我们假定，对任何形如 $d space tau_1 dots space tau_j space V_1 dots space V_k$、满足 $Gamma tack M : tau$ 的显式类型项 $M$，下面两条性质都成立：

#block(inset: (left: 1.5em))[
  _（互模拟的正向条件）_若 $M scripts(-->)_delta M'$，则 $ceil(M) scripts(-->)_delta ceil(M')$。

  _（互模拟的逆向条件）_若 $ceil(M) scripts(-->)_delta a$，则存在 $M'$ 使得 $M scripts(-->)_delta M'$ 且 $a$ 是 $M'$ 的类型擦除。
]

在大多数情况下，关于 $delta$-归约的假设一望可知。不过要注意，一般而言，无类型项上的 $delta$-归约比有类型项上 $delta$-归约的投影更大，因为它按值的形状作模式匹配，而不管类型。但如果把 $delta$-归约限制在隐式类型的项上，它通常就与显式类型项上归约的投影一致。

#exercise(id: "pairs-bisim")[
  考虑习题 24（#pref("ex-pairs-cst")）中带序对的显式类型 System #sf[F]。在无类型 $lambda$-演算中添加序对。证明无类型
  $lambda$-演算中的 $delta$-归约关系严格包含#footnote[译注　原文作“更大”（larger）。]显式类型演算中 $delta$-归约在类型擦除下的像。验证类型擦除对 $delta$-归约是互模拟。
]

正向模拟（引理 21）很容易证明。#details("proof-direct-sim")

逆向模拟要微妙一些，因为同一个类型擦除可能有许多原像。为了让证明更清楚，我们先给出几个简单的辅助引理。

#lemma[\
  (1) 擦除为 $macron(e)[a]$ 的项具有形式 $macron(E)[M]$，其中 $ceil(macron(E))$ 是 $macron(e)$，$ceil(M)$ 是
  $a$；此外，可以假定 $M$ 既不以类型抽象开头，也不以类型应用开头。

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

证明是对 $M$ 作归纳。

#lemma(name: "良类型值的类型擦除反演")[
  设 $Gamma tack M : tau$ 且 $M$ 是 $iota$-正规形。若 $ceil(M)$ 是一个值 $v$，则 $M$ 是一个值 $V$。此外，
  - 若 $v$ 是 $lambda x. a_1$，则 $V$ 是 $Lambda arrow(alpha). lambda x : tau_0. M_1$，其中 $tau_0$ 是参数的类型，且 $ceil(M_1) = a_1$。#footnote[译注　原文作 $Lambda arrow(alpha). lambda x : tau. M_1$；为避免与引理假设中的 $tau$ 混淆，译文改记为 $tau_0$，并补充了“其中 $tau_0$ 是参数的类型”一句。]
  - 若 $v$ 是部分应用 $c space v_1 dots space v_n$，则 $V$ 是
    $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。
]

证明是对 $M$ 作归纳：先用类型擦除的反演，再分析定型推导，以限定 retyping context 的形式。
#details("proof-inv-erasure-val")

#corollary[
  设 $M$ 是一个处于 $iota$-正规形、擦除为 $a$ 的良类型项
  - 若 $a$ 是 $(lambda x. a_1) space v$，则 $M$ 具有形式 $cal(R)[(lambda x : tau. M_1) space V]$，其中
    $ceil(M_1)$ 等于 $a_1$，$ceil(V)$ 等于 $v$。
  - 若 $a$ 是完全应用 $c space v_1 dots space v_n$，则 $M$ 具有形式
    $cal(R)[c space arrow(tau) space V_1 dots space V_n]$，且 $ceil(V_i) = v_i$。
  #h(1fr) #text(size: 0.8em, style: "normal")[（证明见#pref("proof-cor-erasure")）]
]

现在可以证明逆向模拟了。只需证明 $M$ 为 $iota$-正规形时引理成立，一般情形随之可得：可以先把 $M$ 经 $iota$-归约化为正规形 $M_0$，由主体归约，定型得以保持，类型擦除也不变；然后对 $M_0$ 而不是 $M$ 应用引理。注意这一推理依赖于 $iota$-归约的终止性。的确，如果 $iota$-归约可能发散，语义就不大可能是类型擦除的。

$iota$-归约的终止性可以由 System #sf[F] 中归约的终止性间接得出。直接证明也很简单，因为 $iota$-归约严格减少类型抽象的数目。

#proof(name: "逆向模拟")[
  证明是对 $ceil(M)$ 的归约作归纳。假定 $M$ 处于 $iota$-正规形。

  _情形 $ceil(M)$ 为 $(lambda x. a_1) space v$_：由推论 26，$M$ 具有形式 $cal(R)[(lambda x : tau_1. M_1) space V]$。由于 $cal(R)$ 是求值上下文，$M$ 归约为 $cal(R)[[x |-> V] M_1]$，其擦除为 $[x |-> v] a_1$，_即_ $a$。

  _情形 $ceil(M)$ 为 $macron(e)[a_1]$ 且 $a_1 --> a_2$_：由引理 23，$M$ 具有形式 $macron(E)[M_1]$，其中
  $ceil(macron(E))$ 是 $macron(e)$，$ceil(M_1)$ 是 $a_1$。由组合性（引理 18），$M_1$ 是良类型的。由于 $M$ 是
  $iota$-正规形且 $macron(E)$ 是求值上下文，$M_1$ 也是 $iota$-正规形。由归纳假设，$M_1$ 经一步 $beta delta$ 归约到一个擦除为 $a_2$ 的项 $M_2$。因此，由 #rule-name("Context")，$M$ 经一步 $beta delta$ 归约到项 $macron(E)[M_2]$，其擦除为 $macron(e)[a_2]$，_即_ $a$。

  _情形 $ceil(M)$ 为完全应用 $(d space v_1 dots space v_n)$ 并归约到 $a$_：由推论 26，$M$ 具有形式
  $cal(R)[M_0]$，其中 $M_0$ 是 $d space arrow(tau) space V_1 dots V_n$，$ceil(V_i)$ 是 $v_i$。由于
  $ceil(M_0) --> a$，由 $delta$-规则的逆向假设，存在 $M'_0$ 使得 $M_0 scripts(-->)_delta M'_0$ 且 $ceil(M'_0)$ 是 $a$。令 $M'$ 为 $cal(R)[M'_0]$。由于 $cal(R)$ 是求值上下文，有 $M scripts(-->)_delta M'$ 且 $ceil(M')$ 是 $a$。
]

现在可以很容易地把主体归约和进展性从显式类型版本转移到 System #sf[F] 的隐式类型版本#footnote[译注　原文误作“从隐式类型版本转移到隐式类型版本”。]。

#theorem(name: [隐式类型 System #sf[F] 的类型可靠性])[\
  进展性和主体归约在隐式类型 System #sf[F] 中成立。
]

#proof[
  设 $Gamma tack a_1 : tau$。由引理 20，存在项 $M_1$ 使得 $Gamma tack M_1 : tau$ 且 $ceil(M_1)$ 是 $a_1$。

  _进展性_：在进展性的假设下，$Gamma$ 只含类型变量。令 $M_2$ 为 $M_1$ 的 $iota$-正规形。由正向模拟，$ceil(M_2) = a_1$。#footnote[译注　“在进展性的假设下，$Gamma$ 只含类型变量”一句为译者所加。原文此段写作“$ceil(M_2)$ is $a$”及“so does $a$”，此处 $a$ 应为 $a_1$，译文已改正。]由主体归约，有
  $Gamma tack M_2 : tau$。由 #sf[F] 中的进展性，要么 $M_2$ 可以 $beta delta$-归约，从而由正向模拟（引理 21）$a_1$ 也可以归约；要么 $M_2$ 是值，从而其擦除 $a_1$ 也是值（直接观察即知）。

  _主体归约_：设 $a_1 --> a_2$。由逆向模拟（引理 22），存在项 $M_2$ 使得 $M_1 scripts(-->)_iota^* scripts(-->)_(beta delta) M_2$
  且 $ceil(M_2)$ 是 $a_2$。由 #sf[F] 中的主体归约，有 $Gamma tack M_2 : tau$。由引理 20，有
  $Gamma tack a_2 : tau$，符合预期。
]

#[*说明*] 程序设计语言的高级类型系统，通常是以显式类型的版本来设计的，心中预设的是类型擦除语义，但这一点并不总有人详细检查（有时甚至没有讲得很清楚）。正向模拟通常很直接，逆向模拟往往难得多。类型系统越复杂，类型层面的归约也越复杂。类型归约必须终止，_并且_必须足够丰富，绝不阻碍擦除后的项中可能发生的归约；这一点很重要，却并不总是显然的。

例如，Crétin 和 Rémy (2012) 为 System $sans("F")_eta$ 加入了对 retyping function 的抽象，但对类型系统加以约束，以保持类型擦除语义。

对于以小步风格给出的语义，互模拟是证明编译保持语义的标准技术。例如，#link("http://compcert.inria.fr/")[CompCert] 项目（Leroy, 2006）就_大量_使用这一技术，借助 Coq 证明助手证明一个从 C 到汇编代码的编译器的正确性。从 C 到汇编代码的编译被分解为一连串变换，依次经过十几个中间语言；再用互模拟技术证明每个变换都保持语义。

== 多态与引用

本章刚刚介绍了如何用多态扩展简单类型 $lambda$-演算，上一章则介绍了如何用引用扩展简单类型 $lambda$-演算。这两个扩展能结合在一起吗？

添加引用时我们曾指出，类型可靠性依赖于这样一个事实：_每个引用单元（或内存位置）都具有固定的类型。_否则，如果一个位置具有 $sans("ref") tau_1$ 和 $sans("ref") tau_2$ 两个类型，就可以存入类型为 $tau_1$ 的值，再读回类型为 $tau_2$ 的值。同理，如果一个位置可以具有类型 $forall alpha. sans("ref") tau$（其中 $alpha$ 出现在 $tau$ 中），那也是不可靠的，因为这个类型可以特化为 $sans("ref") [alpha |-> tau_1] tau$ 和 $sans("ref") [alpha |-> tau_2] tau$ 两个类型。与此不同，位置 $ell$ 可以具有类型 $sans("ref") (forall alpha. tau)$：这表示 $ell$ 存储的是类型为 $forall alpha. tau$ 的多态值，而 $ell$ 本身作为值，具有的是单态类型 $sans("ref") (forall alpha. tau)$。

=== 一个反例

然而，如果不加考虑地直接为 System #sf[F] 加入引用，就能构造出多态引用，从而破坏主体归约：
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
这个程序是良类型的，却归约到卡住的表达式“_not_ 1”。那么问题出在哪里？如右侧所述，错误在于该位置以类型 $sans("bool") -> sans("bool")$ 写入，又以类型 $sans("int") -> sans("int")$ 读回。之所以允许这样做，是因为该位置具有多态类型
$forall alpha. sans("ref") (alpha -> alpha)$。#footnote[译注　原文此处写作“以类型 $sans("bool")$ 写入、以类型 $sans("int")$ 读回”，多态类型写作 $forall alpha. sans("ref") alpha -> alpha$；译文按上图补全为 $sans("bool") -> sans("bool")$、$sans("int") -> sans("int")$ 和 $forall alpha. sans("ref") (alpha -> alpha)$。]所以这里一定有错。事实上，第一步归约用到了如下规则（其中 $V$ 为 $lambda x : alpha. x$，$tau$ 为 $alpha -> alpha$）：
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
因此，主体归约证明中的上下文情形不再成立。

要为 $Lambda alpha. ell$ 定型，需要形如 $ell : tau$ 的存储定型 $Sigma$，以及如下形式的推导（按下文 §4.5.2 给出的规则 #rule-name("Loc")）：
#rules(rule(name: "Tabs", $Sigma, alpha tack ell : sans("ref") tau$,
  $Sigma tack Lambda alpha. ell : forall alpha. sans("ref") tau$))
然而，定型上下文 $Sigma, alpha$ 不是良构的，因为 $alpha$ 在 $Sigma$ 中自由出现。良构的前提应当更早绑定 $alpha$，写成 $alpha, Sigma tack ell : sans("ref") tau$，但这样就无法应用规则 #rule-name("Tabs") 了。

表达式 $sans("ref") tau space V$ 本身不含内存位置，因此可以在空的 $Sigma$ 中定型。#footnote[译注　原文称该表达式为 pure。这里用到的是它在求值前不含位置，求值本身会分配新的引用单元。]
#rules(rule(name: "Tabs", $alpha tack sans("ref") tau space V : sans("ref") tau$,
  $emptyset tack Lambda alpha. sans("ref") tau space V : forall alpha. sans("ref") tau$))
表达式 $Lambda alpha. ell$ 作为类型错误的项被拒绝，这是正确的，所以 $Lambda alpha. sans("ref") tau space V$ 也应当被拒绝。这个错误有一种修正办法，可以概括为下面这句颇为玄妙的口号：
#block(inset: (left: 2em, right: 2em, y: 0.5em))[
  _如果一个类型变量在项求值后_可能_进入存储定型，就不能对它作抽象。_
]
我们的例子中发生的正是这种情况：类型变量 $alpha$ 出现在 $V$ 的类型中，并在 $sans("ref") tau space V$ 的外面被抽象。$sans("ref") tau space V$ 归约时，$alpha -> alpha$ 成为新位置 $ell$ 的类型，出现在新的存储定型中。道理都对，可是_如何_落实这条口号呢？

对于 ML，历史上曾有过许多相当复杂的方案，综述见 Leroy (1992)。后来 Wright (1995) 提出了一个出奇简单的解决办法，称为_值限制_：只能对_值形式_作类型抽象。
#rules(
  rule(name: "TAbs", $Gamma, alpha tack U : tau$, $Gamma tack Lambda alpha. U : forall alpha. tau$),
  rule(name: "值形式：", $U ::= x | V | Lambda alpha. U | U space tau$),
)
有问题的证明情形就_不复存在_了：现在类型抽象之下永远不会发生 $beta delta$-归约，只可能发生 $iota$-归约。主体归约重新成立。下面就来证明。

=== 格局的内化 <gloss-non-expansive-term>

格局 $M slash mu$ 是内存 $mu$ 中的表达式 $M$。直观上，内存可以看作一个递归的、可扩展的可变记录，格局 $M slash mu$ 则可以看作（值的）递归定义 $sans("let rec") space m : Sigma = mu sans("in") [overline(ell) |-> m. overline(ell)] M$，其中 $Sigma$
是 $mu$ 的存储定型。存储的定型规则与这一看法相符。例如，分配引用是如下形式的归约#footnote[译注　原文下式中新存储写作 $mu, ell |-> v$（小写 $v$），译文改为 $V$。]：
$
  & sans("let rec") space m : Sigma && space = mu && quad sans("in") E[sans("ref") tau space V] \
  --> quad & sans("let rec") space m : Sigma, ell : tau && space = mu, ell |-> V && quad sans("in") E[m. ell]
$
要使这一变换保持良类型性，求值上下文 $E$ 显然不能绑定 $tau$ 中出现的任何类型变量，否则就违反了作用域规则。

格局的定型规则如下。与 §3.7.1 一样，存储及其类型须满足 $dom(mu) = dom(Sigma)$。#footnote[译注　原文此处仅作“我们来明确格局的定型规则”，关于 $dom(mu) = dom(Sigma)$ 的一句为译者所加；此外，原书下列 #rule-name("Config") 规则的第一个前提漏写了 $Sigma$，项中的位置须在与存储相同的 $Sigma$ 中定型，此处已补出。]
#rules(
  rule(name: "Config", $#text(fill: blue, $arrow(alpha)$), Sigma, emptyset tack M : tau$,
    $#text(fill: blue, $arrow(alpha)$) tack mu : Sigma$,
    $#text(fill: blue, $arrow(alpha)$) tack M slash mu : tau$),
  rule(name: "Store", $forall ell in dom(mu), quad arrow(alpha), Sigma, emptyset tack mu(ell) : Sigma(ell)$,
    $arrow(alpha) tack mu : Sigma$),
)
闭格局必须在只由类型变量组成的环境中定型。归约过程中从不引入新的类型变量。这些类型变量可能在归约过程中进入存储定型，因此要放在存储定型前面，不能泛化。

现在判断具有形式 $arrow(alpha), Sigma, Gamma tack M : tau$，不过也可以把 $arrow(alpha), Sigma, Gamma$ 整体看作一个定型上下文 $Gamma'$。对于位置，需要一条新的上下文构成规则：
#rules(rule(name: "WfEnvLoc", $tack Gamma$, $Gamma tack tau$, $ell in.not dom(Gamma)$,
  $tack Gamma, ell : tau$))
这条规则允许位置出现在上下文的任何地方。不过，在闭项的推导中，定型上下文总是具有形式 $arrow(alpha), Sigma, Gamma$，其中 $Sigma$
只绑定位置（到任意类型），而 $Gamma$ 不绑定位置。

内存位置的定型规则（其中 $Gamma$ 具有形式 $arrow(alpha), Sigma, Gamma'$）为：
#rules(rule(name: "Loc", $Gamma tack ell : sans("ref") Gamma(ell)$))
在 System #sf[F] 中，引用的定型规则不必作为原始规则，而可以把引用的操作当作具有如下类型的常量：
$
  sans("ref"): forall alpha. alpha -> sans("ref") alpha #h(3em)
  (!) : forall alpha. sans("ref") alpha -> alpha #h(3em)
  (:=) : forall alpha. sans("ref") alpha -> alpha -> sans("unit")
$
它们都是析构子（连 $sans("ref")$ 也是），元数显而易见。

$delta$-规则也相应修改，带上显式的类型参数：
$
  sans("ref") tau space V slash mu --> ell slash mu[ell |-> V] quad "若" ell in.not dom(mu) \
  ell := (tau) space V slash mu --> () slash mu[ell |-> V] #h(4em) ! tau space ell slash mu --> mu(ell) slash mu
$
现在类型可靠性可以陈述如下。

#lemma[$delta$-规则保持闭格局的良类型性。]

#theorem(name: "主体归约")[
  闭格局的归约保持良类型性。
]

#lemma[
  设闭格局 $M slash mu$ 良类型，且 $M$ 是 #text(style: "normal")[$sans("ref")$]、$(!)$、$(:=)$ 三个常量之一对类型和值的完全应用，则该格局总可以归约。
]

#theorem(name: "进展性")[若闭格局 $M slash mu$ 良类型且不可归约，则 $M$ 是一个值。]

检验一下：那个有问题的程序现在在语法上就不是良构的：
$
  & sans("let") y : forall alpha. sans("ref") (alpha -> alpha) = #text(fill: blue, $Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$) sans("in") \
  & quad (y space sans("bool")) := (sans("bool") -> sans("bool")) space italic("not"); \
  & quad !(sans("int") -> sans("int")) space (y space (sans("int"))) space 1
$
事实上，$sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$ 不是值，而是一元析构子对值的应用，所以表达式
#text(fill: blue, $Lambda alpha. sans("ref") (alpha -> alpha) space (lambda z : alpha. z)$) 是不允许的。

#[*后果*] 有了值限制，一些在没有引用时良类型的纯程序会变成类型错误的。可见，这样在 System #sf[F]（或 ML）中引入引用，_不是保守扩展_。

假设函数 _map_ 和 _id_ 的类型分别为 $forall alpha. (alpha -> alpha) -> sans("list") alpha -> sans("list") alpha$ 和
$forall alpha. alpha -> alpha$#footnote[译注　原书给出的 _map_ 类型漏写了函数参数 $alpha -> alpha$。]，那么表达式 $Lambda alpha. italic("map") space alpha space (italic("id") space alpha)$
现在是类型错误的。常见的变通办法是手工作 $eta$-展开，写成 $Lambda alpha. lambda y : sans("list") alpha. italic("map") space alpha space (italic("id") space alpha) space y$。然而，有副作用时，$eta$-展开_并不_保持语义，所以不能盲目这样做。

在实践中，可以把值形式这一类扩大为语法范畴 _non-expansive terms_，从而稍稍放宽值限制。这类项求值时肯定不会分配新的引用单元，它们构成值形式的严格超集。Garrigue (2004) 以更精巧的方式放宽了值限制，其合理性由子类型论证给出。例如，下面的表达式可以是良类型的：
- $Lambda alpha. ((lambda x : tau. U) space U)$，因为内部表达式是 non-expansive term；
- $Lambda alpha. (sans("let") x : tau = U sans("in") U)$，它是前者的语法糖；
- $sans("let") x : forall alpha. sans("list") alpha = Lambda alpha. (M_1 space M_2) sans("in") M$，因为 $alpha$ 只正向地出现在 $M_1 space M_2$ 的类型中#footnote[译注　原文此处为排版残留“eapp$M_1 M_2$”。]。

#sf[OCaml] 实现了这两种改进。

事实上，只有当 $alpha$ 负向地出现在某个 exposed expansive term 的类型中时，才需要禁止 $Lambda alpha. M$；所谓 exposed 子项，是指不在任何 $lambda$-抽象之下的子项。例如，表达式
$
  sans("let") x : forall alpha. sans("ref") sans("int") times (sans("list") alpha) times (alpha -> alpha) = \
  quad Lambda alpha. (sans("ref") sans("int") space (1 + 2), space (lambda x : sans("list") alpha. x) space (italic("Nil") space alpha), space lambda x : alpha. x) sans("in") M
$
可以是良类型的，#footnote[译注　按三个分量的预期类型改正了原书的例子。分配所得位置的类型是 $sans("ref") sans("int")$，第二个分量则是列表上的恒等函数应用于空列表。]因为 $alpha$ 只出现在 non-expansive exposed expression $lambda x : alpha. x$ 的类型中，以及正向地出现在 expansive expression $(lambda x : sans("list") alpha. x) space (italic("Nil") space alpha)$ 的结果类型 $sans("list") alpha$ 中。

（不过 #sf[OCaml] 没有实现这一改进。）

#[*说明*] 经验表明，_值限制是可以容忍的。_尽管它不是保守的，人们已基本不再寻找更好的方案。

在类型与效应系统（Lucassen and Gifford, 1988; Talpin and Jouvelot, 1994）或 type-and-capability system（Charguéraud and Pottier, 2008）中，类型系统会指明哪些表达式可能分配新的引用，以及以什么类型分配。在这些系统中不再需要值限制，但这些系统很笨重。而且，如果为 type-and-capability system 加入_隐藏_状态的机制（这种机制即使在这些系统中也仍然有用），就又需要值限制了。

Pottier 和 Protzenko (2012) 正在设计 Mezzo 语言。它借助权限、所有权和线性类型相当精确地追踪可变状态，甚至允许引用所存值的类型随时间改变，这称为_强更新_。

== Damas 与 Milner 的类型系统

Damas 和 Milner 的类型系统（Milner, 1978）提供了一种受限形式的多态，同时避开了 System #sf[F] 中类型推断的种种困难。这一类型系统是 #sf[Standard ML]、#sf[OCaml] 和 #sf[Haskell] 的核心。

ML 的定义背后的想法，是对简单类型 $lambda$-演算稍作扩展：对形如 $[x |-> a_1] a_2$ 的项，可以用 let 绑定形式 $sans("let") x = a_1 sans("in") a_2$ 把同一子表达式 $a_1$ 的多次出现提取出来，从而避免代码重复。

简单类型 $lambda$-演算的表达式中加入了原始的 let 绑定，这也可以看作是给源程序中的某些可约式 $(lambda x. a_2) space a_1$ 加上标注。这其实为 Damas 和 Milner 的类型系统提供了一种简单的直观理解：_闭项具有类型 $tau$，当且仅当它的_ #text(style: "normal")[let 正规形]#emph[在简单类型 $lambda$-演算中具有类型 $tau$。]在任意上下文中反复应用如下重写规则，就得到项的 let 正规形：
$ sans("let") x = a_1 sans("in") a_2 quad --> quad a_1; [x |-> a_1] a_2 $
注意，这里用的是以 $a_1$ 开头的顺序执行，而不只是 $[x |-> a_1] a_2$。这样做是为了在 $x$ 不在 $a_2$ 中自由出现的病态情形下，仍然强制要求 $a_1$ 良类型。如果排除这种病态情形（_例如_由良构性要求 $x$ 总在 $a_2$ 中出现），就可以使用更直观的重写规则：
$ sans("let") x = a_1 sans("in") a_2 quad --> quad [x |-> a_1] a_2 $
从这一直观理解可以得出类型检查和类型推断算法。然而，这些算法_不实用_，因为它们的复杂度_本质上_是指数级的；而且有了分离编译，就无法归约到 let 正规形。

下面研究 Damas 和 Milner 类型系统的一种直接表述，它不涉及 let 正规形。这种表述是_实用的_：由它可以得到高效的类型推断算法（见第 9 章），而且它支持分离编译。

=== 定义

语言 ML 通常以隐式类型的版本给出，其_项_为：
$ a ::= x | c | lambda x. a | a space a | #text(fill: blue, $sans("let") x = a sans("in") a$) | dots $
_let_ 构造不再是 $beta$-可约式的语法糖，而是原始形式，有专门的定型规则。

类型语言介于简单类型 $lambda$-演算与 System #sf[F] 之间，分为_类型_和_类型方案_两层。_类型_的语法就是简单类型 $lambda$-演算的语法，另外单独引入_类型方案_这一类：
$ tau ::= alpha | tau -> tau | dots #h(5em) sigma ::= tau | forall alpha. sigma $
所有量词都必须出现在_前束位置_，因此类型方案的表达力不如 System #sf[F] 的类型。我们常用 $forall arrow(alpha). tau$ 简写 $forall alpha_1. space dots forall alpha_n. tau$。把 ML 看作 System #sf[F] 的子集时，必须把_类型方案_看作基本的类型概念，_类型_只是其子集。

ML 的定型上下文 $Gamma$ 把程序变量绑定到_类型方案_。在隐式类型的表述中，类型变量通常隐式引入，不属于 $Gamma$。不过，下面仍采用与之等价的、在 $Gamma$ 中声明类型变量的表述。现在判断具有形式 $Gamma tack a : sigma$。类型是类型方案的子集，因此类型环境和判断中也可以出现类型。

#sf[ML] 的标准的、非语法制导的表述见#ref(<fig-ml>)。规则 #rule-name("Let") 把类型方案放入环境，供 #rule-name("Var") 使用。规则 #rule-name("Abs") 和 #rule-name("App") 不变。_由 $lambda$ 绑定的变量只获得单态类型。_规则 #rule-name("Gen")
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
注意规则 #rule-name("Gen") 用在 #rule-name("Let") 之上（左侧），而 #rule-name("Inst") 用在 #rule-name("Var") 之下。下面将会看到，每个定型推导其实都可以变换为这种形式。

反过来，项 $lambda f. (f space 0, space f space sans("true"))$ 是_类型错误的_。事实上，它不含“let”构造，因此类型检查与简单类型 $lambda$-演算中完全相同，而在简单类型 $lambda$-演算中它是类型错误的：必须给 $f$ 赋予某个类型 $tau$，而 $tau$ 必须同时具有形式 $sans("int") -> tau_1$ 和 $sans("bool") -> tau_2$，这样的类型并不存在。回想一下，这个项在隐式类型 System #sf[F] 中是良类型的，因为可以给 $f$ 赋予多态类型，例如 $forall alpha. alpha -> alpha$。

在程序中，我们更愿意使用隐式类型的项；但在证明中，通常更愿意使用 #sf[ML] 的显式类型表述。因此，我们划出 System #sf[F] 项的一个子集，其类型擦除恰好是 #sf[ML] 的项。这个子集由如下语法定义：
$
  M in italic(e)sans("ML") ::= x | c | lambda x : #text(fill: blue, $tau$). M | M space M | Lambda #text(fill: blue, $alpha$). M | M space #text(fill: blue, $tau$) | sans("let") x : #text(fill: blue, $sigma$) = M sans("in") M dots
$
其中 $tau$ 和 $sigma$ 是 #sf[ML] 的类型和类型方案，而不是任意的 System #sf[F] 类型。显式类型项的定型规则见#ref(<fig-eml>)。

这些规则是 System #sf[F] 的定型规则在 #sf[ML] 的项和类型上的限制。因此，若 $Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$，则 $Gamma scripts(tack)_sans("F") M : sigma$。特别是，与 System #sf[F] 一样，#sf[ML] 的显式类型项具有唯一的定型推导，实际上也具有唯一的类型。

遗憾的是，反过来并不成立，即使 $M$ 在语法上属于 #sf[ML]，$Gamma$ 和 $sigma$ 也在 $italic(e)sans("ML")$ 中良构（这自不待言）。因此，关系 $scripts(tack)_(italic(e)sans("ML"))$ 不能定义为 $scripts(tack)_sans("F")$ 在 #sf[ML] 的环境、项和类型方案上的限制。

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

与 System #sf[F] 一样，#sf[ML] 的显式类型项具有唯一的定型推导，实际上也具有唯一的类型。隐式类型的项则不同：由于函数的参数没有标注，它们具有多个类型；又由于类型抽象和类型应用的位置也没有指定，它们还具有多个定型推导，这与 System #sf[F] 中的情形十分相似。

有意思的是，隐式类型的 #sf[ML] 项有一种语法制导的表述，其中定型推导的形状完全由项决定，因而是唯一的。从显式类型的角度看，这相当于限制源项，使类型抽象和类型应用放在哪里没有选择的余地。

令 $italic(x)sans("ML")$ 为显式类型 #sf[ML] 的子集，由如下文法定义：
$
  N in italic(x)sans("ML") & ::= Lambda arrow(alpha). Q \
  Q & ::= x space arrow(tau) | c space arrow(tau) | Q space Q | lambda x : tau. Q | sans("let") x : sigma = N sans("in") Q
$
其中 $tau$ 取遍简单类型，变量或常量出现时都必须完全实例化。#footnote[译注　原书文法漏列了常量 $c$ 的分支，见#ref(<fig-xml>) 的 #rule-name("xML-CstInst") 规则。原文此句作“所有类型变量都被完全实例化”，按下文所指应为（项）变量的出现，译文按此译出。]也就是说，我们要求 $x space arrow(tau)$ 中 $arrow(tau)$ 的个数，等于变量 $x$ 的类型方案 $forall arrow(alpha). tau$ 中 $arrow(alpha)$ 的个数。特别是，所有 $Q$-项都具有简单类型。

把 $italic(e)sans("ML")$ 的定型规则（#ref(<fig-eml>)）特化到 $italic(x)sans("ML")$ 的语法上，就得到#ref(<fig-xml>) 中
$italic(x)sans("ML")$ 的定型规则。按构造，$italic(x)sans("ML")$ 的项在语法上是 $italic(e)sans("ML")$ 项的子集；同样按构造，若 $Gamma scripts(tack)_(italic(x)sans("ML")) M : sigma$，则 $Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$。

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

反过来，我们希望证明：$italic(e)sans("ML")$ 中任何可定型的项 $M$，都可以映射为 $italic(x)sans("ML")$ 中一个具有相同类型擦除的可定型项 $N$。为此，我们在#ref(<fig-norm>) 中用推理规则定义正规化判断 $Gamma tack M : sigma => N$，它也可以读作一个算法，执行以下操作：
- 按照变量的类型方案中量化变量的个数，对变量的每次出现作类型 $eta$-展开（规则 #rule-name("norm-Var")）。这样，项变量的每次出现都被完全实例化，从而获得单态类型。#footnote[译注　原文此处的规则名写作 #rule-name("Var")（下一条写作 #rule-name("Tapp")），指#ref(<fig-norm>) 中的 #rule-name("norm-Var") 与 #rule-name("norm-Tapp")；原文又说“每次类型变量出现”（every occurrence of a type variable）都被完全特化，按上下文应为项变量，译文已改正。]
- 强 $iota$-归约，_即_类型 $beta$-归约（规则 #rule-name("norm-Tapp")）：消去作用于类型抽象的类型应用。因此，elaboration 所得的项不含任何 $iota$-可约式。

这一翻译沿着 $italic(e)sans("ML")$ 中定型推导的结构进行，因此对所有（可定型的）$italic(e)sans("ML")$ 项都有定义。形式地说，若 $Gamma scripts(tack)_(italic(e)sans("ML")) M : sigma$ 成立，则存在 $N$ 使 $Gamma tack M : sigma => N$ 成立。证明是对 $M$ 作归纳，所有情形都显而易见。

此外，若 $Gamma tack M : sigma => N$ 成立，则 $Gamma scripts(tack)_(italic(x)sans("ML")) N : sigma$，并且 $M$ 和 $N$ 具有相同的擦除。#footnote[译注　原文在这一前提中省略了正规化结果 $N$。]证明同样是对 $M$ 作归纳。擦除保持不变是显然的。$N$ 的良类型性只有两种情形不那么显然：#rule-name("norm-Tapp")（它执行强 $iota$-归约，要用到类型代换引理 17）和 #rule-name("norm-Let")（它把类型抽象往外提）。

项的正规化也可以看作对定型推导的重写：让 #rule-name("Inst") 的每次应用都紧跟在 #rule-name("Var") 之后，让 #rule-name("Gen") 的每次应用都紧挨在规则 #rule-name("Let") 之上，或者位于推导的底部。这正是 $italic(x)sans("ML")$ 项的文法所要求的，因为其中 $Q$-项只能具有单态类型。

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

总之，$italic(e)sans("ML")$ 中的任何项都可以重新整理为具有相同类型擦除的 $italic(x)sans("ML")$ 项。再丢掉 $italic(x)sans("ML")$ 项中的类型信息，就得到隐式类型 #sf[ML] 的一种语法制导表述，称为 $italic(s)sans("ML")$：#footnote[译注　原文此处重复了带显式类型抽象的 #rule-name("xML-Tabs")。取类型擦除后得到下列泛化规则：在推导根部，如果目标类型方案带有前缀量词，就用这条规则引入这些量词。]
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

不过，做类型推断时，我们更愿意使用#ref(<fig-sdml>) 中的等价表述，称为 $italic(i)sans("ML")$（或推断类型系统）。其中类型变量不在定型上下文中显式声明，所以规则 #rule-name("ml-LetGen") 上带有关于泛化的附加条件#footnote[译注　原文作“规则 #rule-name("Let")”，指#ref(<fig-sdml>) 中的 #rule-name("ml-LetGen")。]。

在这个最终的系统中，类型代换（引理 17）可以重新陈述如下（类型推断要用到它）：

#lemma(name: "类型代换")[
  定型在代换下是稳定的。\
  若 $Gamma tack a : tau$，则对任何代换 $phi$，$phi Gamma tack a : phi tau$。
]

=== ML 的类型可靠性

ML 是 $ceil(sans("F"))$ 的子集，而 $ceil(sans("F"))$ 已被证明是可靠的，所以 ML 也是可靠的，_即_ ML 程序不会出错。这也意味着进展性在 ML 中成立。然而，我们还不知道主体归约对 ML 是否成立：ML 表达式有可能归约为不属于 ML 子集的 System #sf[F] 表达式。隐式类型 ML 的主体归约证明大多直接处理隐式类型的项，例如可参见（Wright and Felleisen, 1994; Pottier and Rémy, 2005）。

#[*$italic(e)sans("ML")$ 中的主体归约*] 主体归约的证明与 System #sf[F]（定理 9）的模式相同，证明的主干几乎不用改动。不过，它用到的辅助引理（反演、置换、弱化、类型代换、项代换、组合性）都需要重新检查，因为这些引理的结论是 #sf[F] 中的定型判断，在 $italic(e)sans("ML")$ 中未必成立。不出所料，所有证明都很容易调整。

#[*复用 System #sf[F] 主体归约的间接证明*] 我们还给出一个间接证明，它复用 System #sf[F] 中的主体归约和进展性，以及 ML 的语法制导表述。

为了在 #sf[ML] 中证明主体归约，设隐式类型的 #sf[ML] 项 $a_1$ 使 $arrow(alpha) scripts(tack)_sans("ML") a_1 : sigma$
和 $a_1 --> a_2$ 都成立。那么存在显式类型的项 $M_1$，使得 $arrow(alpha) scripts(tack)_(italic(e)sans("ML")) M_1 : sigma$ 且
$ceil(M_1) = a_1$。通过正规化，可以把 $M_1$ elaborate 为 $italic(x)sans("ML")$ 中的项 $N_1$，使得
$arrow(alpha) scripts(tack)_(italic(x)sans("ML")) N_1 : sigma$ 且 $ceil(N_1) = ceil(M_1)$。此外，$N_1$ 按构造是
$iota$-正规形。由于 $italic(x)sans("ML")$ 是 System #sf[F] 的子集，有 $arrow(alpha) scripts(tack)_sans("F") N_1 : sigma$。由 System #sf[F] 中的逆向模拟（引理 22），存在 #sf[F] 中类型擦除为 $a_2$ 的 $N_2$，使得 $N_1 scripts(-->)_beta N_2$（因为 $N_1$ 是 $iota$-正规形）。下面将证明，对 $N_2$ 作零步或多步强 $iota$-归约，可以得到 $italic(x)sans("ML")$ 中的项 $M_2$，使得
$arrow(alpha) scripts(tack)_(italic(x)sans("ML")) M_2 : sigma$#footnote[译注　原文此处及下一段中该判断的主体均误作 $N_2$，应为 $M_2$。]。因此有 $arrow(alpha) scripts(tack)_(italic(e)sans("ML")) M_2 : sigma$，又因为 $M_2$ 的类型擦除就是 $N_2$ 的，_即_ $a_2$，所以有 $arrow(alpha) scripts(tack)_sans("ML") a_2 : sigma$，符合预期。

于是只剩下要检查：给定满足 $Gamma scripts(tack)_(italic(x)sans("ML")) N_1 : sigma$ 和 $N_1 scripts(-->)_beta N_2$ 的项 $N_1$，存在 $italic(x)sans("ML")$ 中的项 $M_2$，它可由 $N_2$ 经零步或多步强 $iota$-归约得到，并且 $Gamma scripts(tack)_(italic(x)sans("ML")) M_2 : sigma$。这可以分成两部分：$M_2$ 的存在性，以及强 $iota$-归约保持类型。

$beta$-归约步骤可以发生在任何求值上下文中，有两种形式。如果是普通的 $beta$-归约：
$ (lambda x : tau. Q) space V --> [x |-> V] Q $
归约后的项仍属于 $italic(x)sans("ML")$，因为 $x$ 绑定的是一个单态类型，在 $Q$ 中的每次出现都不带类型实参。#footnote[译注　原书此处写作 $italic(e)sans("ML")$，但要证的是正规形子集 $italic(x)sans("ML")$ 在这一步下保持封闭。原文还说 $x$ 在 $M$ 中的出现，按上式应为 $Q$。]但如果是 let 归约
$ sans("let") x : forall arrow(alpha). tau = V sans("in") Q --> [x |-> V] Q $
那么 $Q$ 中 $x$ 的出现（形如 $x space arrow(tau)$）就变成 $V space arrow(tau)$，并可能含有 $iota$-可约式，而这在 $italic(x)sans("ML")$ 中是不允许的。幸好 $V$ 必定具有形式 $Lambda arrow(alpha). V'$，其中 $arrow(alpha)$ 的个数等于 $arrow(tau)$ 的个数。因此，可以立即执行一连串 $iota$-归约，使项回到 $italic(x)sans("ML")$ 中，并处于 $iota$-正规形。但要注意，这个 $iota$-可约式一般不在按值调用的求值上下文中，因为 $x$ 可能出现在 $Q$ 中的某个抽象之下#footnote[译注　原文作“$M$ 中的某个抽象之下”；上式中并无 $M$，应为 $Q$。]。因此，这是强归约步骤。

至于类型保持，还需验证强 $iota$-归约也保持类型。这个辅助证明很容易，但它不是主体归约的推论，因为主体归约只对按值调用求值上下文中的归约作了证明。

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
  接下来只需验证 $delta_i$ 保持类型，并保证进展性。

  _类型保持情形_：设
  $Gamma tack italic("proj")_i space tau_1 space tau_2 space (italic("Pair") space tau'_1 space tau'_2 space V_1 space V_2) : tau$。由反演，必有 $tau$ 等于 $tau_i$，且 $Gamma tack V_i : tau_i$ 成立，于是目标 $Gamma tack V_i : tau$ 成立。

  _进展性情形_：设 $Gamma tack M : tau$ 且 $M$ 具有形式 $italic("proj")_i space tau_1 space tau_2 space V$。由反演引理，$V$ 的类型必定是积类型 $tau_1 times tau_2$，_即_ $Gamma tack V : tau_1 times tau_2$#footnote[译注　原文作“$tau$ 必定是积类型 $tau_1 times tau_2$”，实际上 $tau$ 是 $tau_i$。]。由分类引理，$V$ 必定是序对，_即_具有形式 $italic("Pair") space tau_1 space tau_2 space V_1 space V_2$。因此，$M$ 由 $delta_i$ 归约到 $V_i$。
]

#solution(id: "cond-cst")[
  我们引入一个新的类型构造子 $sans("bool")$、两个类型为 $sans("bool")$ 的零元构造子 $sans("true")$ 和 $sans("false")$，以及一个类型为 $forall alpha. sans("bool") -> alpha -> alpha -> alpha$ 的三元析构子 $sans("ifcase")$，并附两条归约规则：
  $
    sans("ifcase") tau sans("true") V_1 space V_2 --> V_1 #h(4em)
    sans("ifcase") tau sans("false") V_1 space V_2 --> V_2
  $
  这一扩展是可靠的。

  然而，它给条件式定义的是严格语义，而我们期望的是惰性语义：由于析构子是三元的，$sans("ifcase") tau space V_0 space [thin] space M$ 和 $sans("ifcase") tau space V_0 space V_1 space [thin]$ 都是求值上下文，因此在选出该走的分支之前，两个分支都会被归约。

  一个简单的修正是引入 $sans("iflazy") tau space M_0 space M_1 space M_2$，作为
  $
    (sans("ifcase") space (sans("unit") -> tau) space M_0 space (lambda () : sans("unit"). M_1) space (lambda () : sans("unit"). M_2)) space ()
  $
  的语法糖提供给用户，同时对用户隐藏原语 $sans("ifcase")$。#footnote[译注　原文将 $sans("ifcase")$ 实例化为 $tau$。这里两个分支都被包装成了类型为 $sans("unit") -> tau$ 的函数，应当使用该函数类型。]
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
  要模拟这个数据类型，可以添加新类型 _any_、构造子 _Fold_ 和析构子 _unfold_#footnote[译注　原文此处称之为 _Any_ 和 _unany_，与下文的规则和代码不一致。]，构造子和析构子的类型分别为
  $(sans("any") -> sans("any")) -> sans("any")$ 和 $sans("any") -> (sans("any") -> sans("any"))$，并附如下归约规则：
  #tagged($delta_(italic("any"))$, $sans("unfold") space (sans("Fold") V) --> V$)
  下面检查这一扩展的可靠性。

  _类型保持情形_：设 $Gamma tack sans("unfold") space (sans("Fold") V) : tau$。由反演可知，$tau$ 是 $sans("any") -> sans("any")$，并且 $Gamma tack V : sans("any") -> sans("any")$，于是目标
  $Gamma tack V : tau$ 得证。

  _进展性情形_：设 $Gamma tack sans("unfold") V : tau$。由反演，$tau$ 必定是 $sans("any") -> sans("any")$，并且
  $Gamma tack V : sans("any")$ 成立。由分类，$V$ 必定是 $sans("Fold") V_0$。因此，$sans("unfold") V$ 可以归约。

  不动点可以在 $lambda$-演算中（或在带递归类型的 #sf[ML] 中）定义为：
  ```ocaml
  let zfix g = (fun x -> x x) (fun z -> g (fun v -> z z v))
  ```
  在不带递归类型的 #sf[ML] 中，可以借助数据类型实现 $sans("zfix")$：
  ```ocaml
  type any = Fold of (any -> any);;
  let unfold (Fold x) = x;;
  let zfix g =
    (fun x -> unfold (x (Fold x)))
      (fun z -> Fold (g (fun v -> unfold ((unfold z) z) v)));;
  ```
]

#proofsec("proof-expr-subst")[引理 16 的证明]

设 $Gamma, x : tau_0, Gamma' tack M : tau$（*1*）且 $Gamma tack M_0 : tau_0$（*2*）。下面证明 $Gamma, Gamma' tack [x |-> M_0] M : tau$（*3*）#footnote[译注　原文本证明中有若干记号笔误（抽象情形中标注类型 $tau_1$/$tau_2$ 混用且结论类型漏写参数类型；类型抽象情形中 $x : tau$ 应为 $x : tau_0$，结论环境漏写 $Gamma'$；变量情形中的绑定应属于环境本身，常量情形应使用规则 Cst），译文已按上下文改正。]，证明是对 $M$ 作归纳和情形分析，并对 (1) 应用反演引理。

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

证明是对 $M$ 作归纳，并对 $Gamma, alpha, Gamma' tack M : tau$（*1*）的定型推导作反演。我们把 $[alpha |-> tau_0]$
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
  1) 两个方向都由规则 #rule-name("Inst-Gen") 得出：正向蕴涵只需应用代换 $alpha |-> alpha$，反向只需对 $alpha$ 作泛化。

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
  我们在 $lambda$-演算中加入二元构造子 $italic("Pair")$ 和两个一元析构子 $italic("proj")_i$（$i in {1, 2}$），以及 $delta$-规则：
  $ italic("proj")_i space (italic("Pair") space v_1 space v_2) scripts(-->)_delta v_i $
  归约
  $italic("proj")_1 space (italic("Pair") space v space (lambda x. (italic("Pair") space x space x) space x)) scripts(-->)_delta v$
  成立，尽管右分量把序对当作函数，无法定型。#footnote[译注　原书用 $lambda x. italic("Pair") space italic("Pair")$ 作右分量。但构造子可部分应用，这个项可以定型。]因此，无类型项上的 $delta$-归约严格包含显式良类型项上 $delta$-归约的擦除像。不过，前者确实包含后者（正向模拟）；而限制于良类型表达式时，前者不比后者多出任何归约（逆向模拟）。两种情形都很容易证明：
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

设 $Gamma tack M : tau$ 且 $M --> M'$。证明是对归约的推导作归纳。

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
