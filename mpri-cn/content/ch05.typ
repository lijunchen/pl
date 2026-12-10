#import "../common.typ": *

= 存在类型 <gloss-cps>

如果每一种中间语言都采用_显式类型_，且每个编译阶段都将有类型的程序转换为下一种中间语言中的有类型程序，就称这样的编译为_保类型编译_。

保类型编译有多种用途。它有助于调试编译器，类型可以指导优化，也可以用于生成_携带证明的代码_。证明编译保持类型，还可以作为证明编译保持_语义_的第一步 (Chlipala, 2007)。

此外，保类型编译颇具挑战性，因为它揭示出：在目标语言中编码源语言的构造，通常需要更丰富的类型系统。有时，一种编码后来会成为源语言中直接使用的编程惯用法。这样的例子有好几个：闭包转换需要用存在类型扩展语言，而存在类型本身恰好非常有用。闭包本身就是一种简单形式的对象。去函数化可以在某些特定程序上手工完成，_例如_在 Web 应用中用于监控计算。

Morrisett _et al._ (1999) 的一篇经典论文展示了如何从 System #sf[F] 一路编译到“有类型汇编语言”，并沿途保持类型。其主要阶段有：
+ _CPS 转换_确定求值顺序，为中间计算命名，并使所有函数调用成为尾调用。
+ _闭包转换_使环境和闭包显式化，得到的程序中每个函数都是闭的。
+ 显式表示元组的分配和初始化。
+ 显式表示调用约定，并用机器寄存器替换变量（寄存器的数目没有上限）。

一般而言，一个保类型的编译阶段不仅涉及_项_的翻译（把 $M$ 映射为 $sem(M)$），还涉及_类型_的翻译（把 $tau$ 映射为
$sem(tau)$），并具有如下性质：
$ Gamma tack M : tau quad "蕴涵" quad sem(Gamma) tack sem(M) : sem(tau) $
类型翻译蕴含了丰富的信息，仅凭它通常就能推知项的翻译形式。

== 走向有类型的闭包转换 <gloss-closure-passing>

一等函数可以出现在其他函数的体中，因此它们自己的体可能包含自由变量；求值时，这些变量在执行环境里绑定到值。由于一等函数可以作为值返回，从而在定义它的环境之外被使用，函数值中必须保存其执行环境。_闭包_就是把一等函数的代码与其运行时环境打包在一起，使所得的函数值成为闭项，_即_独立于运行时环境，从而可以传给另一个函数，在不同的运行时环境中调用。闭包也可以用来表示递归函数，以及 object-as-record-of-methods 范式中的对象。

下面，_源_演算具有_一元_ $lambda$-抽象，它们可以有自由变量；而_目标_演算具有_二元_ $lambda$-抽象，它们必须是
_闭的_。在目标语言中，我们还使用元组上的模式匹配。这一翻译是朴素的，因为它不对多参数函数作特殊处理。有人会说这是特性而非局限，而且（如果需要）“去柯里化”无论如何都应作为单独的保类型阶段来做。不过，闭包转换也很容易扩展到
$n$ 元函数。

闭包转换至少有两种变体：在 _closure-passing_ 变体中，闭包和环境是同一个内存块；在 _environment-passing_ 变体中，环境是一个单独的块，闭包指向它。这一选择对项的翻译影响很小。closure-passing 能更好地支持简单的递归函数，但对相互递归的函数就不那么显然了。closure-passing 优化了闭函数的情形：不必创建闭包——可以直接传递代码指针 (Steckler and Wand, 1997)。然而，这一选择对类型翻译的影响更大：closure-passing 变体需要更多的类型论机制（_递归类型_和_行_）。

closure-passing 变体如下：
#let bl(x) = text(fill: blue, x)
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(#bl($italic("clo")$), x). sans("let") (\_, x_1, dots, x_n) = #bl($italic("clo")$) sans("in") sem(a) sans("in") \
  & quad #bl($(italic("code"), x_1, dots, x_n)$) \
  \
  sem(a_1 space a_2) & = sans("let") #bl($italic("clo")$) = sem(a_1) sans("in") \
  & quad sans("let") italic("code") = sans("proj")_0 #bl($italic("clo")$) sans("in") \
  & quad italic("code") space (#bl($italic("clo")$), sem(a_2))
$
其中 ${x_1, dots, x_n}$ 是 $fv(lambda x. a)$（_code_ 和 _clo_ 须选用新鲜变量，以免发生捕获）。注意，环境的布局只需要在闭包分配处知道，而不需要在调用处知道。特别地，$sans("proj")_0 italic("clo")$ 不需要知道 _clo_ 的大小。

environment-passing 变体如下：
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(#bl($italic("env")$), x). sans("let") (x_1, dots, x_n) = #bl($italic("env")$) sans("in") sem(a) sans("in") \
  & quad (italic("code"), #bl($(x_1, dots, x_n)$)) \
  \
  sem(a_1 space a_2) & = sans("let") (italic("code"), #bl($italic("env")$)) = sem(a_1) sans("in") \
  & quad italic("code") space (#bl($italic("env")$), sem(a_2))
$
其中 ${x_1, dots, x_n} = fv(lambda x. a)$。

为了理解保类型的闭包转换，我们先关注 environment-passing 变体。如何使闭包转换_保类型_？关键问题是为类型翻译找到一个合理的定义。特别地，函数类型的翻译 $sem(tau_1 -> tau_2)$ 是什么？我们再来考察闭包分配代码。设
$Gamma tack lambda x. a : tau_1 -> tau_2$。不失一般性地（见注记 5）假设 $dom(Gamma)$ 恰好是 $fv(lambda x. a)$，_即_
${x_1, dots, x_n}$。若 $Gamma$ 是 $x_1 : tau'_1; dots; x_n : tau'_n$，我们把
$x_1 : sem(tau'_1); dots; x_n : sem(tau'_n)$ 写作 $sem(Gamma)$。滥用记号，我们也在类型位置上用 $sem(Gamma)$ 表示元组类型 $sem(tau'_1) times dots times sem(tau'_n)$。

由假设，我们有 $sem(Gamma), x : sem(tau_1) tack sem(a) : sem(tau_2)$，所以 _env_ 的类型为 $sem(Gamma)$，_code_ 的类型为 $(sem(Gamma) times sem(tau_1)) -> sem(tau_2)$，整个闭包的类型为
$((sem(Gamma) times sem(tau_1)) -> sem(tau_2)) times sem(Gamma)$。那么，我们能否采用
$((sem(Gamma) times sem(tau_1)) -> sem(tau_2)) times sem(Gamma)$ 作为 $sem(tau_1 -> tau_2)$ 的定义？

当然不能。$Gamma$ 不能凭空出现在右端，否则类型翻译就没有良好定义。函数类型的翻译 $sem(tau_1 -> tau_2)$ 不能依赖于 $a$ 的自由变量的类型。事实上，_我们需要统一的类型翻译_，不只是因为这样更好，而是因为它描述了一种_统一的调用约定_。如果具有不同环境大小或布局的闭包得到不同的类型，那么我们将无法翻译良类型的代码：$sans("if") dots sans("then") lambda x. x + y sans("else") lambda x. x$。此外，我们希望函数调用被统一地翻译，而不需要知道闭包环境的大小和布局。

唯一合理的解决方案是：$exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$。对环境类型的_存在量化_
抽象掉了大小和布局上的差异。保留下来的信息恰好足以保证把代码应用于环境是合法的：这通过让变量 $alpha$ 在右侧出现两次来表达。

存在量化还提供了一种_安全性_。调用者除了把环境作为参数传给代码之外，不能对它做任何事。特别地，它不能检查或修改环境。例如，在源语言中，下面的编码风格保证了无论 $f$ 被如何使用，引用 $x$ 中存放的整数始终为偶数：
$ sans("let") f = sans("let") x = sans("ref") 0 sans("in") lambda(). x := (! x + 2); ! x $
闭包转换之后，引用 $x$ 可以通过 $f$ 的闭包访问到。一个恶意的、无类型的客户端可以向 $x$ 写入一个奇数值。然而，一个
_良类型的_客户端却无法做到。这一编码不仅是保类型的，而且是_完全抽象的_：它保持（一个有类型版本的）观察等价（Ahmed and Blume, 2008）。

#remark[
  为了在每个 $lambda$-抽象处支持假设 $dom(Gamma) = fv(lambda x. a)$，可以引入一条（可容许的）_弱化_规则：
  #rules(rule(name: "Weakening", $Gamma_1; Gamma_2 tack a : tau$, $x fresh a$,
    $Gamma_1; x : tau'; Gamma_2 tack a : tau$))
  从结论向上构造推导时，在每个 $lambda$-抽象处优先用弱化规则去掉未使用的绑定，即可满足这一假设，使闭包具有_最小环境_。（有时也可能有意不使用最小环境，_例如_为了让多个闭包共享环境。）
]

== 存在类型

除了全称类型之外，还可以用_存在类型_扩展 System #sf[F]：
$ tau ::= dots | exists alpha. tau $
与全称类型的情形一样，项和定型规则有_类型传递_和_类型擦除_两种解释，而在后一种解释中又有_显式_和_隐式_两种版本。我们先来看类型擦除的解释，并用显式记号引入和消去存在类型。

=== Church 风格（显式类型）的存在类型

存在量词的引入和消去如下：
#rules(
  rule(name: "Pack", $Gamma tack M : [alpha |-> tau'] tau$,
    $Gamma tack sans("pack") tau', M sans("as") exists alpha. tau : exists alpha. tau$),
  rule(name: "Unpack", $Gamma tack M_1 : exists alpha. tau_1$, $Gamma, alpha, x : tau_1 tack M_2 : tau_2$,
    text(fill: blue, $alpha fresh tau_2$),
    $Gamma tack sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2 : tau_2$),
)
附加条件 #text(fill: blue, $alpha fresh tau_2$) 在这里是_必需的_，用以保证结论的良构性。若在判断中显式写出良构性条件，就可以用 $Gamma tack tau_2$ 代替这个附加条件。第二个前提要求 $alpha fresh Gamma$，而在 $Gamma$ 中良构的 $tau_2$ 自然不能含有自由的 $alpha$。

注意存在类型与全称类型之间_并不完美_的对偶性，回顾如下：
#rules(
  rule(name: "TAbs", $Gamma, alpha tack M : tau$, $Gamma tack Lambda alpha. M : forall alpha. tau$),
  rule(name: "TApp", $Gamma tack M : forall alpha. tau$, $Gamma tack M space tau' : [alpha |-> tau'] tau$),
)
这提示了一种更简单的消去形式，大概像这样：
#tagged(text(fill: blue, upright-han[错误！]),
  rule($Gamma tack M : exists alpha. tau$, $Gamma, alpha tack sans("unpack") M : tau$))
非形式地，这可以表示：如果 $M$ 对某个_未知的_ $alpha$ 具有类型 $tau$，那么它就具有类型 $tau$，其中 $alpha$ 是“新鲜的”。遗憾的是，这是一条错误的规则，因为我们可以立即对 $alpha$ 进行_全称_量化，得出 $Gamma tack Lambda alpha. sans("unpack") M : forall alpha. tau$。这是荒谬的！这就把包中某个未知的见证类型当成了任意类型。#footnote[译注　原文此判断写作 $Gamma tack M : forall alpha. tau$，把整个项简写为 $M$，此处改为 $Gamma tack Lambda alpha. sans("unpack") M : forall alpha. tau$。“这就把……当成了任意类型”一句为译者所加。下句所讨论的前提 $Gamma, alpha tack M : exists alpha. tau$ 与上面规则所列的前提也有出入，此处照原文译出。]把前提 $Gamma, alpha tack M : exists alpha. tau$ 替换为 $Gamma tack M : exists alpha. tau$ 与
$alpha in dom(Gamma)$ 的合取，只会使规则更加宽松，所以无济于事。

正确的消去规则必须迫使存在包的_使用_方式不依赖于 $alpha$ 的具体取值。因此，消去规则必须控制包的_使用者_或 _continuation_（后续计算）——也就是项 $M_2$。限制 $alpha fresh tau_2$ 阻止了写出“$sans("let") alpha, x = sans("unpack") M_1 sans("in") x$”，它等价于上面讨论的不可靠的“$sans("unpack") M$”。$alpha$ 在 $M_2$ 内被绑定，这就迫使 $M_2$ 抽象地对待它。事实上，$M_2$
必须对 $alpha$ 是_多态的_。规则可以写成：
#rules(rule($Gamma tack M_1 : exists alpha. tau_1$,
  $Gamma tack Lambda alpha. lambda x. M_2 : forall alpha. tau_1 -> tau_2$, $alpha fresh tau_2$,
  $Gamma tack sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2 : tau_2$))
或者，更经济地：
#rules(rule($Gamma tack M_1 : exists alpha. tau_1$, $Gamma tack M_0 : forall alpha. tau_1 -> tau_2$,
  $alpha fresh tau_2$, $Gamma tack sans("unpack") M_1 space M_0 : tau_2$))
其中 $M_0$ 会求值为形如 $Lambda alpha. lambda x. M_2$ 的值。

甚至可以把“$sans("unpack")$”看作一个_常量_，它具有所有类型
$(exists alpha. tau_1) -> (forall alpha. (tau_1 -> tau_2)) -> tau_2$，也可以用 $beta$ 代表任意结果类型 $tau_2$，写成
$forall beta. (exists alpha. tau) -> (forall alpha. (tau -> beta)) -> beta$，还可进一步写成
$(exists alpha. tau) -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$，因为 $beta$ 不应在 $tau$ 中自由出现。于是我们引入一个常量_族_“$sans("unpack")_(exists alpha. tau)$”，其类型为
$(exists alpha. tau) -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$。#footnote[译注　原文此处及上一处均写作 $exists alpha. tau -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$，此处为 $exists alpha. tau$ 加上括号以明确其辖域。]注意代表 $tau_2$ 的变量 $beta$ 在 $alpha$
之前被绑定，所以它自然不能被实例化为一个提及 $alpha$ 的类型。这反映了附加条件 $alpha fresh tau_2$。如果需要，“$sans("pack")_(exists alpha. tau)$”也可以看作一个类型为 $forall alpha. (tau -> exists alpha. tau)$ 的常量。类似地，我们可以引入一个具有所有类型 $[alpha |-> tau'] tau -> exists alpha. tau$ 的常量 $sans("pack")$，这些类型可以合并为类型 $forall alpha. (tau -> exists alpha. tau)$。

总之，带存在类型的 System #sf[F] 也可以用以下两个常量族来表述。#footnote[译注　原文作“two families of constants of constants”，“of constants”重复。下面 $sans("unpack")_(exists alpha. tau)$ 的类型原文写作 $exists alpha. tau -> forall beta. ((forall alpha. (tau -> beta)) -> beta)$，此处为 $exists alpha. tau$ 加上括号。]
#tagged($(Delta_exists)$, $
  sans("pack")_(exists alpha. tau) & : forall alpha. (tau -> exists alpha. tau) \
  sans("unpack")_(exists alpha. tau) & : (exists alpha. tau) -> forall beta. ((forall alpha. (tau -> beta)) -> beta)
$)
它们可以这样读：对_任意_ $alpha$，如果你有一个 $tau$，那么对_某个_ $alpha$，你就有一个 $tau$；反过来，如果对_某个_
$alpha$，你有一个 $tau$，那么（对任意 $beta$）如果你想从 $exists alpha. tau$ 得到一个 $beta$，你必须提供一个函数，它对
_任意_ $alpha$ 都能从一个 $tau$ 得到一个 $beta$。这有点让人想起普通一阶逻辑中的事实：$exists x. F$ 等价于（并且可以定义为）$not (forall x. not F)$。

还可以更进一步，把存在类型完全编码为全称类型。这一编码实际上是保类型翻译的一个小例子！类型翻译就是_双重否定_：
#tagged([若 $beta fresh tau$], $sem(exists alpha. tau) = forall beta. ((forall alpha. (sem(tau) -> beta)) -> beta)$)
如果翻译要保类型，那么项的翻译实际上几乎没有选择余地：
$
  sem(sans("pack")_(exists alpha. tau)) & : forall alpha. (sem(tau) -> sem(exists alpha. tau)) \
  & = #bl($Lambda alpha. lambda x : sem(tau). Lambda beta. lambda k : forall alpha. (sem(tau) -> beta). k space alpha space x$) \
  sem(sans("unpack")_(exists alpha. tau)) & : sem(exists alpha. tau) -> forall beta. ((forall alpha. (sem(tau) -> beta)) -> beta) \
  & = #bl($lambda x : sem(exists alpha. tau). x$)
$
这一编码是一种_continuation 传递变换_（CPS 变换）。它源自 Reynolds (1983)，不过在逻辑中还有更古老的渊源。

当存在类型被表述为常量时，其语义是把 $sans("pack")_(exists alpha. tau)$ 看作一元构造子、把
$sans("unpack")_(exists alpha. tau)$ 看作一元析构子来定义的，归约规则如下：
#tagged($(delta_exists)$, $
  sans("unpack")_(exists alpha. tau_0) (sans("pack")_(exists alpha. tau) space tau' space V) quad --> quad
  Lambda beta. lambda y : forall alpha. tau -> beta. y space tau' space V
$)

#exercise(id: "exists-delta")[
  证明这条 $delta$-规则对于类型属于 $Delta_exists$ 的常量满足进展性和主体归约的假设。（你可以假定标准引理仍然成立。）
]

#exercise(id: "exists-delta-strict")[
  存在类型的 $delta_exists$ 归约是宽松的，它允许归约类型错误的项。给出该规则的一个更严格的版本。关于 $delta$-规则的主体归约和进展性的证明（习题 35）需要做哪些修改？
]

注意，我们的 $delta_exists$-归约把“对 pack 的结果执行 unpack”归约为一个多态函数，它把自己的参数应用于被打包的值。这仍然是一种 CPS 编码。似乎更自然的做法是把 $sans("unpack")_(exists alpha. tau)$ 当作二元析构子，从而避免这一中间步骤，得到更直观的归约规则：
#tagged($(delta_exists)$, $
  sans("unpack")_(exists alpha. tau_0) (sans("pack")_(exists alpha. tau) space tau' space V) space tau_1 space (Lambda alpha. lambda x : tau. M)
  quad --> quad [x |-> V][alpha |-> tau'] M
$)
然而，这不符合我们的框架及其常量元数的概念：在那里，所有类型参数都必须先于值参数传入，二者不能交错。我们的框架可以扩展以容纳上述 $delta$-规则，但表述会变得繁琐。

或者，如果存在类型是原始的，其语义通过如下扩展值和求值上下文来定义：
$
  V ::= dots | sans("pack") tau', V sans("as") tau #h(3em)
  E ::= dots | sans("pack") tau', [thin] sans("as") tau | sans("let") alpha, x = sans("unpack") [thin] sans("in") M
$
并添加如下归约规则：
$
  sans("let") alpha, x = sans("unpack") (sans("pack") tau', V sans("as") tau) sans("in") M --> [alpha |-> tau'][x |-> V] M
$

#exercise[
  检查 System #sf[F] 的主体归约和进展性证明可以扩展到存在类型。（只需检查新情形，假定标准引理仍然成立。）
]

存在类型的归约规则会析构它的参数。因此，只有当 $M_1$ 本身是一个打包表达式时——$M_1$ 是值（或处于头正规形）时正是如此——
$sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 才能被归约。这与 $sans("let") x : tau = M_1 sans("in") M_2$ 形成对比，在后者中 $M_1$ 不必被求值，可以是一个应用（_例如_在按名调用或强归约中）。

#exercise(id: "unpack-nonvalue")[
  当 $M_1$ 不是值时，$sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 的归约可能有问题。用一个例子说明这一点。（提示可倒过来读：式达表件条用使。）
]

人们可能会问，pack 构造是否过于冗长：规则 #rule-name("Pack") 中的类型见证标注 $tau'$ 难道不是多余的吗？$M$ 的类型
$tau_0$ 完全由 $M$ 以及被打包的值的给定类型 $exists alpha. tau$ 决定。#footnote[译注　原文此处如此表述；严格说，$M$ 的类型 $tau_0$ 仅由 $M$（在当前上下文中）决定，而见证类型 $tau'$ 则由 $tau_0$ 与给定的 $exists alpha. tau$ 通过匹配确定。]检查 $tau_0$ 是否具有形式 $[alpha |-> tau'] tau$
是一个二阶类型匹配问题，并不难。然而，归约规则需要见证类型 $tau'$。如果它不可用，就必须在归约过程中计算它。那样归约规则就不再是纯粹的重写。为了简单，显式类型的语言保留见证类型；而在表层语言中可以省略它，并通过二阶匹配重建。

=== 隐式类型的存在类型

直观上，pack 和 unpack 只是可以被类型擦除丢弃的类型信息。更确切地说，$sans("pack") tau', M sans("as") exists alpha. tau$ 的擦除是 $ceil(M)$#footnote[译注　原文此处 $exists alpha. tau$ 重复了一次。]，而
$sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 的擦除是 let 绑定 $sans("let") x = ceil(M_1) sans("in") ceil(M_2)$。#footnote[译注　原文此处的擦除结果写作 $M$ 和 $sans("let") x = M_1 sans("in") M_2$，未加擦除记号；此处写作 $ceil(M)$、$ceil(M_1)$、$ceil(M_2)$ 以明确是子项的擦除。]类型擦除之后，隐式类型 System #sf[F] 中存在类型的定型规则如下：
#rules(
  rule(name: "iF-Unpack", $Gamma tack a_1 : exists alpha. tau_1$,
    $Gamma, alpha, x : tau_1 tack a_2 : tau_2$, $alpha fresh tau_2$,
    $Gamma tack sans("let") x = a_1 sans("in") a_2 : tau_2$),
  rule(name: "iF-Pack", $Gamma tack a : [alpha |-> tau'] tau$, $Gamma tack a : exists alpha. tau$),
)
注意，这里的 let 绑定并不是当作立即应用的语法糖来类型检查的。它的语义保持不变：#footnote[译注　原文求值上下文文法中漏写了“$|$”。]
$
  E ::= dots | sans("let") x = [thin] sans("in") M #h(4em)
  sans("let") x = V sans("in") M --> [x |-> V] M
$
语义仍然是类型擦除的吗？是的，但有一个微妙之处！这只在按值调用中成立。在按名调用语义中，let 绑定的表达式在参数代换之前不会被归约，也就是说，规则会是：
$ sans("let") x = a_1 sans("in") a_2 --> [x |-> a_1] a_2 $
在有存在类型的情况下，这会破坏主体归约！这最早是由 Sørensen 和 Urzyczyn (2006) 注意到的。另见 Fujita and Schubert (2009, §9)。

为了看清这一点，令 $tau_0$ 为 $exists alpha. (alpha -> alpha) -> (alpha -> alpha)$，令 $v_0$ 为类型 $sans("bool")$ 的一个值。然后，令 $v_1$ 和 $v_2$ 为类型 $tau_0$ 的两个值，具有不相容的见证类型，例如取
$lambda f. lambda x. 1 + (f space (1 + x))$ 和
$lambda f. lambda x. italic("not") space (f space (italic("not") space x))$。令 $v$ 为类型 $sans("bool") -> tau_0$ 的函数 $lambda b. sans("if") b sans("then") v_1 sans("else") v_2$，它根据参数 $b$ 返回 $v_1$ 或 $v_2$ 之一#footnote[译注　原文此处大写为 $V_1$、$V_2$，与前文的 $v_1$、$v_2$ 不一致。]。于是我们有归约
$
  a_1 quad = quad sans("let") x = v space v_0 sans("in") x space (x space (lambda y. y)) quad --> quad
  v space v_0 space (v space v_0 space (lambda y. y)) quad = quad a_2
$
定型判断 $emptyset tack a_1 : exists alpha. alpha -> alpha$ 成立，而对任何 $tau$，$emptyset tack a_2 : tau$ 都不成立。事实上，项 $a_1$ 是良类型的，因为 $v space v_0$ 具有类型 $tau_0$，因此可以假定 $x$ 对某个未知类型 $beta$ 具有类型
$(beta -> beta) -> (beta -> beta)$，而 $lambda y. y$ 具有类型 $beta -> beta$。然而，没有外层的存在类型时，$v space v_0$ 只能被定型为 $(forall alpha. alpha -> alpha) -> exists alpha. (alpha -> alpha)$，因为函数返回的值需要
$alpha$ 的不同见证。这对其参数要求过高：外层应用要求实参具有全称类型，但内层应用得到的只是存在类型，因此外层应用不是良类型的。

是否可以允许_隐式解包_呢？例如，可以规定：如果某个表达式是一个良类型 let 绑定的展开，那么它也是良类型的：
#rules(rule($Gamma tack a_1 : exists alpha. tau_1$, $Gamma, alpha, x : tau_1 tack a_2 : tau_2$,
  $alpha fresh tau_2$, $Gamma tack [x |-> a_1] a_2 : tau_2$))
然而，这条规则不太令人满意，因为它不具有逻辑规则的特点。此外，它修补了前面的例子，但对一般情形无济于事：选取一个在一步归约之后仍不是值的 $a_1$。然后，在 let 展开之后，归约 $a_1$ 的两次出现之一。结果就不再具有形式 $[x |-> a_1] a_2$。

总之，存在类型颇为棘手：如果在被解包的表达式尚未归约到头正规形时就展开 let 绑定，主体归约性质便会失效。#footnote[译注　原文作“The subject reduction property breaks if reduction is not restricted to expressions in head-normal forms”（若归约不限于头正规形的表达式，主体归约性质便会失效），此处按上文讨论的情形意译。]不过不受限制的归约仍然是安全的，因为良类型性最终可以通过进一步的归约得到恢复——因此进展性永远不会失效。

有趣的是，存在类型的 CPS 编码 (1) 要求先将包求值 (2)，然后才能解包 (3) 并进行代换 (4)。
$
  sem(sans("unpack") a_1 space (lambda x. a_2)) & = sem(a_1) space (lambda x. sem(a_2)) && #h(6em) bold((1)) \
  & --> (lambda k. k space sem(a)) space (lambda x. sem(a_2)) && #h(6em) bold((2)) \
  & --> (lambda x. sem(a_2)) space sem(a) && #h(6em) bold((3)) \
  & --> [x |-> sem(a)] sem(a_2) && #h(6em) bold((4))
$
在按值调用设定中，$lambda k. k space sem(a)$ 会来自 $sem(sans("pack") a)$ 的归约，_即_来自
$(lambda x. lambda k. k space x) space sem(a)$ 的归约，所以此时 $a$ 已经是值 $v$。在其他求值策略下，$a$ 本身可以不是值，只须先把 $a_1$ 归约到形如 $lambda k. k space sem(a)$ 的头正规形。#footnote[译注　原文在此将 continuation $k$ 与它的参数写反，打包函数的两个形参也相应颠倒。这里依第 5.2.1 节的编码和第 (3) 步订正。]

=== #sf[ML] 中的存在类型 <gloss-iso-existential-type>

#let cg(x) = $lr(⟪ #x ⟫)$
如果想用存在类型扩展 #sf[ML] 会怎样？存在类型的完全类型推断是不可判定的，就像全称类型的类型推断一样。然而，如果借助用户提供的_标注_来指明在何处打包和解包，在 #sf[ML] 中引入存在类型就很容易。

这种 _iso-existential_ 方法是由 Läufer 和 Odersky (1994) 提出的。iso-existential types 被显式_声明_，很像数据类型：
$
  D space arrow(alpha) approx exists macron(beta). tau #h(3em)
  "若" ftv(tau) subset.eq macron(alpha) union macron(beta) quad "且" quad macron(alpha) fresh macron(beta)
$
这引入了两个常量，具有如下类型方案：
$
  sans("pack")_D : forall macron(alpha) macron(beta). tau -> D space arrow(alpha) #h(4em)
  sans("unpack")_D : forall macron(alpha) gamma. D space arrow(alpha) -> (forall macron(beta). (tau -> gamma)) -> gamma
$
（与基本的同构递归类型比较，在那里 $macron(beta) = emptyset$。）

遗憾的是，$sans("unpack")_D$ 的“类型方案”_不是_ #sf[ML] 的类型方案。一个解决办法是使 $sans("unpack")_D$ 成为一个二元原始构造，而不是常量，并附带一条_特设的_定型规则：
#rules(
  rule(name: [Unpack#sub[$D$]], $Gamma tack M_1 : D space arrow(tau)$,
    $Gamma tack M_2 : forall macron(beta). ([arrow(alpha) |-> arrow(tau)] tau -> tau_2)$,
    $macron(beta) fresh arrow(tau), tau_2$, $Gamma tack sans("unpack")_D thin M_1 space M_2 : tau_2$),
  [其中 $D space arrow(alpha) approx exists macron(beta). tau$],
)
我们之前在 System #sf[F] 中见过这条规则的一个版本；这是一个 #sf[ML] 版本。项 $M_2$ 必须是多态的，这可以由 #rule-name("Gen") 来保证。

iso-existential types 与 #sf[ML] 的类型推断完全相容。常量 $sans("pack")_D$ 具有一个 #sf[ML] 类型方案，因此可以按通常的方法处理。构造
$sans("unpack")_D$ 导出如下约束生成规则（参见 §9）：
$
  cg(sans("unpack")_D thin M_1 space M_2 : tau_2) quad = quad
  exists macron(alpha). (cg(M_1 : D space arrow(alpha)) and forall macron(beta). cg(M_2 : tau -> tau_2))
$
其中 $D space arrow(alpha) approx exists macron(beta). tau$，并且_不失一般性_地
$macron(alpha) macron(beta) fresh M_1, M_2, tau_2$。注意，在_需要_多态的地方出现了一个全称量化的约束。

在实践中，Läufer 和 Odersky 建议把 iso-existential types 与代数数据类型融合起来。Haskell 中相应的语法有些古怪：
$ sans("data") D space arrow(alpha) = sans("forall") macron(beta). ell space tau $
其中 $ell$ 是一个数据构造子。对消去构造 $sans("case") M_1 sans("of") ell space x -> M_2$，可按下式生成类型约束：
$
  cg(sans("case") M_1 sans("of") ell space x -> M_2 : tau_2) quad = quad
  exists macron(alpha). (cg(M_1 : D space arrow(alpha)) and forall macron(beta). sans("def") x : tau sans("in") cg(M_2 : tau_2))
$
其中不失一般性地 $macron(alpha) macron(beta) fresh M_1, M_2, tau_2$。

#[*例*] 定义 $sans("Any") approx exists beta. beta$。下面这段试图提取包中原始内容的代码会失败：
$
  cg(sans("unpack")_sans("Any") thin M_1 space (lambda x. x) : tau_2) quad = quad
  cg(M_1 : sans("Any")) and forall beta. cg(lambda x. x : beta -> tau_2) quad forces quad
  forall beta. beta = tau_2 quad equiv quad sans("false")
$
现在，定义 $D space alpha approx exists beta. (beta -> alpha) times beta$。把 $beta$ 当作抽象类型的客户端可以通过类型检查：
$
  & cg(sans("unpack")_D thin M_1 space (lambda(f, y). f space y) : tau) \
  = & exists alpha. (cg(M_1 : D space alpha) and forall beta. cg(lambda(f, y). f space y : ((beta -> alpha) times beta) -> tau)) \
  equiv & exists alpha. (cg(M_1 : D space alpha) and forall beta. sans("def") f : beta -> alpha; y : beta sans("in") cg(f space y : tau)) \
  equiv & exists alpha. (cg(M_1 : D space alpha) and forall beta. tau = alpha) \
  equiv & exists alpha. (cg(M_1 : D space alpha) and tau = alpha) \
  equiv & cg(M_1 : D space tau)
$

#remark[
  我们复用上面定义的冻结计算的类型 $D space alpha approx exists beta. (beta -> alpha) times beta$。设给定一个元素类型为
  $D space tau_1$ 的列表 $l$。设给定一个类型为 $tau_1 -> tau_2$ 的函数 $g$。我们可以把这个列表变换为一个由类型为
  $D space tau_2$ 的冻结计算组成的新列表 $l'$（并不实际运行任何计算）。
  ```ocaml
  List.map (fun (D (f, y)) -> D ((fun z -> g (f z)), y)) l
  ```
  我们可以把这段代码推广为一个高阶函数，以 $g$ 和 $l$ 为参数，返回 $l'$。原文称下面的代码无法通过类型检查。#footnote[译注　两处代码都按上文补入了列表实参 $l$，并用 OCaml 语法表示。采用下一节的 GADT 声明时，OCaml 能推断出 `lift : ('a -> 'b) -> 'a d list -> 'b d list`。见证类型在构造新的 `D` 时再次被隐藏，因而这个例子本身不会发生类型逃逸。]
  ```ocaml
  let lift g l = List.map (fun (D (f, y)) -> D ((fun z -> g (f z)), y)) l
  ```
  原文给出的理由是，在表达式 $sans("let") alpha, x = sans("unpack") M_1 sans("in") M_2$ 中，$x$ 的出现只能传给多态函数，以使
  $x$ 的类型 $alpha$ 不会逃逸出其作用域。也就是说，一等存在类型也要求一等全称类型！
]

Mitchell 和 Plotkin (1988) 指出，存在类型为解释_抽象类型_提供了一种手段。例如，以下类型
$
  exists sans("stack"). {italic("empty") : sans("stack"); space italic("push") : sans("int") times sans("stack") -> sans("stack"); space italic("pop") : sans("stack") -> sans("option") (sans("int") times sans("stack"))}
$
规定了整数栈的一种抽象实现。

遗憾的是，人们很快注意到消去规则太笨拙，单靠存在类型无法设计_模块系统_ (Harper and Pierce, 2005)。Montagu 和 Rémy
(2009) 在若干重要方面使存在类型_更加灵活_，并论证它们最终也许能够解释模块。

=== #sf[OCaml] 中的存在类型

有趣的是，OCaml 最早是通过抽象类型和一等模块提供存在类型的。现在，存在类型也可以作为广义代数数据类型（GADT）的一个退化情形来使用，这与上面描述的方法一致。

例如，可以定义前面冻结计算的数据类型：
```ocaml
type 'a d = D : ('b -> 'a) * 'b -> 'a d
let freeze f x = D (f, x)
let run (D (f, x)) = f x
```
下面是用模块写的等价但更冗长的代码：
```ocaml
module type D = sig type b type a val f : b -> a val x : b end
let freeze (type u) (type v) f x =
  (module struct type b = u type a = v let f = f let x = x end :
    D with type a = v);;
let run (type u) (module M : D with type a = u) = M.f M.x
```

== 有类型的闭包转换

有了存在类型，我们现在可以重新审视有类型的闭包转换。

=== 采用 environment-passing 的闭包转换 <gloss-fix-pack>

回想一下，我们得出的结论是箭头类型的翻译 $sem(tau_1 -> tau_2)$ 必须是
$exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$。我们来证明可以翻译表达式以保持良类型性，_即_
使 $Gamma tack M : tau$ 蕴涵 $sem(Gamma) tack sem(M) : sem(tau)$。设 $Gamma tack lambda x : tau_1. M : tau_1 -> tau_2$ 且
$dom(Gamma) = {x_1, dots, x_n} = fv(lambda x : tau_1. M)$。现在我们可以用一个存在类型隐藏对 $Gamma$ 的依赖：#footnote[译注　原文假设写作 $Gamma tack lambda x. M : tau_1 -> tau_2$ 和 $dom(Gamma) = {x_1, dots x_n}$，此处补上类型标注 $tau_1$ 与逗号，与下文 $sem(lambda x : tau_1. M)$ 一致。下面代码中，原文写作 $sans("let") (x_1, dots x_n : sem(Gamma)) = italic("env")$ 和 $sans("as") exists alpha ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$，此处改为 $sans("let") (x_1, dots, x_n) : sem(Gamma) = italic("env")$，并在 $exists alpha$ 后补上点号。]
#let bl(x) = text(fill: blue, x)
$
  sem(lambda x : tau_1. M) & = sans("let") italic("code") : #bl($(sem(Gamma) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad lambda(italic("env") : #bl($sem(Gamma)$), x : #bl($sem(tau_1)$)). sans("let") (x_1, dots, x_n) : #bl($sem(Gamma)$) = italic("env") sans("in") sem(M) sans("in") \
  & quad #bl($sans("pack") sem(Gamma),$) (italic("code"), (x_1, dots, x_n)) #bl($sans("as") exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$) \
  & : exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha quad = quad sem(tau_1 -> tau_2)
$
在应用的情形中，设 $Gamma tack M : tau_1 -> tau_2$ 且 $Gamma tack M_1 : tau_1$，取：#footnote[译注　原文此处的代码类型漏写了 $tau_2$ 的翻译括号。]
$
  sem(M space M_1) & = sans("let") #bl($alpha$), (italic("code") : #bl($(alpha times sem(tau_1)) -> sem(tau_2)$), italic("env") : #bl($alpha$)) = #bl($sans("unpack")$) sem(M) sans("in") italic("code") space (italic("env"), sem(M_1)) \
  & : sem(tau_2)
$
对于_递归函数_，我们可以使用“fix-code”变体（Morrisett and Harper, 1998）：
$
  sem(mu f. lambda x. a) & = sans("let rec") italic("code") space (italic("env"), x) = \
  & quad quad sans("let") f = sans("pack") (italic("code"), italic("env")) sans("in") sans("let") (x_1, dots, x_n) = italic("env") sans("in") sem(a) sans("in") \
  & quad sans("pack") (italic("code"), (x_1, dots, x_n))
$
其中 ${x_1, dots, x_n} = fv(mu f. lambda x. a)$。应用的翻译不变，因为递归函数和非递归函数具有相同的调用约定。这一翻译构造的是递归的代码而非递归的闭包，因此很容易定型。遗憾的是，代价是每次调用都要分配一个新闭包，这是这一变体的弱点。

与之不同，“fix-pack”变体（Morrisett and Harper, 1998）在环境中使用一个额外的字段来存放指回闭包的指针：
$
  sem(mu f. lambda x. a) & = sans("let") italic("code") = lambda(italic("env"), x). sans("let") (#bl($f$), x_1, dots, x_n) = italic("env") sans("in") sem(a) sans("in") \
  & quad sans("let rec") #bl($italic("clo")$) = (italic("code"), (#bl($italic("clo")$), x_1, dots, x_n)) sans("in") italic("clo")
$
其中 ${x_1, dots, x_n} = fv(mu f. lambda x. a)$。因此，通过创建一个递归闭包，我们避免了在每次调用时重建闭包。然而，这一般需要递归定义的_值_，闭包现在是_循环的_数据结构。

下面是“fix-pack”变体的类型检查方式。设 $Gamma tack mu f : tau_1 -> tau_2. lambda x. M : tau_1 -> tau_2$ 且
$dom(Gamma) = {x_1, dots, x_n} = fv(mu f. lambda x. M)$。#footnote[译注　原文下面代码倒数第二行写作 $sans("as") exists alpha ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha)$，此处在 $exists alpha$ 后补上点号，并删去末尾多余的右括号。]
$
  & sem(mu f : #bl($tau_1 -> tau_2$). lambda x. M) = \
  & quad sans("let") italic("code") : #bl($(sem(f : tau_1 -> tau_2\; Gamma) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad lambda(italic("env") : #bl($sem(f : tau_1 -> tau_2, Gamma)$), x : #bl($sem(tau_1)$)). sans("let") (f, x_1, dots, x_n) : #bl($sem(f : tau_1 -> tau_2, Gamma)$) = italic("env") sans("in") sem(M) sans("in") \
  & quad sans("let rec") italic("clo") : #bl($sem(tau_1 -> tau_2)$) = \
  & quad quad #bl($sans("pack") sem(f : tau_1 -> tau_2, Gamma),$) (italic("code"), (italic("clo"), x_1, dots, x_n)) #bl($sans("as") exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$) \
  & quad sans("in") italic("clo")
$
这实现了单态递归，就像 #sf[ML] 中的默认情况。要让这个递归函数可用于多个类型，可以在递归定义之外对编码结果作泛化：
$
  sem(Lambda arrow(beta). mu f : tau_1 -> tau_2. lambda x. M) = Lambda arrow(beta). sem(mu f : tau_1 -> tau_2. lambda x. M)
$
前提是右侧良定义。这样就能_间接地_编译多态的递归函数，前提是函数体内的递归调用都使用同一个类型。

只需稍加修改，这一编码也能处理函数体内以不同类型调用自身的情形，将多态递归函数_直接_编译为多态闭包。#footnote[译注　原文作“Fortunately, the encoding can be straightforwardly adapted to _directly_ compile polymorphically recursive functions into polymorphic closure.”，此处略作意译。下面代码倒数第二行原文写作 $sans("as") exists alpha ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha)$，此处同样补上点号并删去多余的右括号。]
$
  & sem(mu f : #bl($forall arrow(beta). tau_1 -> tau_2$). lambda x. M) = \
  & quad sans("let") italic("code") : #bl($forall arrow(beta). (sem(f : forall arrow(beta). tau_1 -> tau_2\; Gamma) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad Lambda arrow(beta). lambda(italic("env") : #bl($sem(f : forall arrow(beta). tau_1 -> tau_2, Gamma)$), x : #bl($sem(tau_1)$)). \
  & quad quad quad sans("let") (f, x_1, dots, x_n) : #bl($sem(f : forall arrow(beta). tau_1 -> tau_2, Gamma)$) = italic("env") sans("in") sem(M) sans("in") \
  & quad sans("let rec") italic("clo") : #bl($sem(forall arrow(beta). tau_1 -> tau_2)$) = Lambda arrow(beta). \
  & quad quad #bl($sans("pack") sem(f : forall arrow(beta). tau_1 -> tau_2, Gamma),$) (italic("code") space arrow(beta), (italic("clo"), x_1, dots, x_n)) #bl($sans("as") exists alpha. ((alpha times sem(tau_1)) -> sem(tau_2)) times alpha$) \
  & quad sans("in") italic("clo")
$

总之，采用 environment-passing 的闭包转换很简单，但它需要引入递归的非函数值 $sans("let rec") x = V sans("in") M$。尽管这是一个有用的构造，它确实改变了操作语义，类型可靠性证明也需要相应更新（因为到目前为止还不允许递归的非函数值）。

=== 采用 closure-passing 的闭包转换

#let bl(x) = text(fill: blue, x)
#let Clo = math.sans("Clo")
#let UClo = math.sans("UClo")
回顾 _closure-passing_ 变体：
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(italic("clo"), x). sans("let") (\_, x_1, dots, x_n) = italic("clo") sans("in") sem(a) sans("in") \
  & quad (italic("code"), x_1, dots, x_n) \
  \
  sem(a_1 space a_2) & = sans("let") italic("clo") = sem(a_1) sans("in") sans("let") italic("code") = sans("proj")_0 italic("clo") sans("in") italic("code") space (italic("clo"), sem(a_2))
$
其中 ${x_1, dots, x_n} = fv(lambda x. a)$。

对它进行类型检查有两个困难：第一，闭包是一个元组，它的_第一个_字段（代码指针）应当_暴露_出来，而其余字段（环境）的数目和类型应当保持抽象；第二，闭包的第一个字段包含一个函数，该函数期望_闭包本身_作为它的第一个参数。

为了描述这一点，我们使用两种类型论机制：首先是对元组_尾部_（也称_行_）的存在量化，使环境保持抽象；其次是_递归类型_，使闭包能够指向自身。

#[*元组、行、行变量*] 我们先引入可扩展元组。到目前为止使用的标准元组类型是：
$
  tau & ::= dots | Pi space R & quad & "– 类型" \
  R & ::= epsilon.alt | (tau; R) & quad & "– 行"
$
记号 $(tau_1 times dots times tau_n)$ 是 $Pi space (tau_1; dots; tau_n; epsilon.alt)$ 的语法糖。我们引入_行变量_并允许对它们进行_量化_：
$
  tau & ::= dots | Pi space R | #bl($forall rho. tau$) | #bl($exists rho. tau$) & quad & "– 类型" \
  R & ::= #bl($rho$) | epsilon.alt | (tau; R) & quad & "– 行"
$
这使得可以对长度未知的元组的前几个字段进行推理。元组构造与析构的定型规则为：
#rules(
  rule(name: "Tuple", $forall i in [1, n], quad Gamma tack M_i : tau_i$,
    $Gamma tack (M_1, dots, M_n) : Pi space (tau_1; dots; tau_n; epsilon.alt)$),
  rule(name: "Proj", $Gamma tack M : Pi space (tau_1; dots; tau_i; #bl($R$))$,
    $Gamma tack sans("proj")_i thin M : tau_i$),
)
这些规则无论有无行变量都适用。投影只需知道前 $i$ 个字段的类型。#footnote[译注　原文规则 Tuple 的前提写作“$forall i. in [1, n]$”，此处去掉多余的点。这组规则从 1 开始给字段编号，闭包转换公式则沿用原文的 $sans("proj")_0$ 表示取首字段。]借助行变量，这可以用_参数多态_来表达：$sans("proj")_i : forall alpha_1 dots alpha_i rho. Pi space (alpha_1; dots; alpha_i; rho) -> alpha_i$。

#remark[
  行由 Wand (1988) 发明，并由 Rémy (1994b) 改进，用于为_记录_上的操作赋予精确的类型。这里给出的元组情形更简单。行在
  #sf[OCaml] 中用于描述_对象_（Rémy and Vouillon, 1998）。Pottier 和 Rémy (2005) 对行有深入的解释。
]

#[*回到采用 closure-passing 的闭包转换*] 行和递归类型使得可以定义 closure-passing 变体中类型的翻译：
$
  sem(tau_1 -> tau_2) quad = quad exists rho. mu alpha. Pi space (((alpha times sem(tau_1)) -> sem(tau_2)) space ; rho)
$
$rho$ 描述环境，环境表示为一行字段，且是抽象的；$alpha$ 是闭包的具体类型，用于递归引用；$Pi space (((alpha times sem(tau_1)) -> sem(tau_2)) space ; rho)$ 是一个元组，它以类型为
$(alpha times sem(tau_1)) -> sem(tau_2)$ 的代码指针开头，接着是环境 $rho$。参见 Morrisett 和 Harper (1998) 提出的“fix-type”编码。

注意类型是 $exists rho. mu alpha. tau$ 而不是 $mu alpha. exists rho. tau$：环境的类型一次性固定，不会在每次递归调用时改变。$rho$ 只出现一次，这也许令人惊讶。通常，一个存在类型变量既在正位置又在负位置出现。这里，变量 $alpha$ 只出现在一个负位置上，但这个位置处于类型中可以展开的递归部分里。#footnote[译注　此处原文表述有误：$alpha$ 是递归类型变量，而存在类型变量是 $rho$。$rho$ 在 $mu alpha$ 内部的元组尾部只出现一次，且处于正位置；由于递归变量 $alpha$ 出现在箭头左侧的负位置上，展开 $mu alpha$（将整个递归类型代入 $alpha$）后，$rho$ 便会获得负出现。]

为了帮助检查编码的良类型性，以 $Clo(R)$ 表示环境行是 $R$ 的闭包的具体类型，以 $UClo(R)$ 表示该类型展开一次的结果：
$
  Clo(R) & eq.delta mu alpha. Pi space ((alpha times sem(tau_1)) -> sem(tau_2); R) \
  UClo(R) & eq.delta Pi space ((Clo(R) times sem(tau_1)) -> sem(tau_2); R)
$
箭头类型的编码 $sem(tau_1 -> tau_2)$ 是 $exists rho. Clo(rho)$。抽象和应用的编码为：
$
  sem(lambda x : #bl($tau_1$). M) & = sans("let") italic("code") : #bl($(Clo(sem(Gamma)) times sem(tau_1)) -> sem(tau_2)$) = \
  & quad quad lambda(italic("clo") : #bl($Clo(sem(Gamma))$), x : #bl($sem(tau_1)$)). \
  & quad quad quad sans("let") (\_, x_1, dots, x_n) : #bl($UClo(sem(Gamma))$) = #bl($sans("unfold")$) italic("clo") sans("in") sem(M) sans("in") \
  & quad #bl($sans("pack") sem(Gamma),$) (#bl($sans("fold")$) (italic("code"), x_1, dots, x_n)) #bl($sans("as") exists rho. Clo(rho)$) \
  \
  sem(M_1 space M_2) & = sans("let") #bl($rho$), italic("clo") = #bl($sans("unpack")$) sem(M_1) sans("in") \
  & quad sans("let") italic("code") : #bl($(Clo(rho) times sem(tau_1)) -> sem(tau_2)$) = sans("proj")_0 (#bl($sans("unfold")$) italic("clo")) sans("in") \
  & quad italic("code") space (italic("clo"), sem(M_2))
$
其中 ${x_1, dots, x_n} = fv(lambda x : tau_1. M)$。

在 closure-passing 变体中，递归函数可以翻译如下：
$
  sem(mu f. lambda x. a) & = sans("let") italic("code") = lambda(italic("clo"), x). \
  & quad quad sans("let") f = italic("clo") sans("in") sans("let") (\_, x_1, dots, x_n) = italic("clo") sans("in") sem(a) sans("in") \
  & quad (italic("code"), x_1, dots, x_n)
$
其中 ${x_1, dots, x_n} = fv(mu f. lambda x. a)$。无须额外的字段或额外的工作来存储或构造自由变量 $f$ 的表示：闭包本身就扮演了这一角色。然而，只有当递归是单态的时候，这段无类型代码才能通过类型检查。

#exercise[
  仔细检查上述翻译在单态递归下的良类型性。
]

这一编码难以适用于多态递归，问题在于：$f$ 的递归出现是从当前这次闭包调用中重建的，因而具有相同的类型——闭包是在类型特化之后才被调用的。

相比之下，在 environment-passing 编码中，环境包含一个用于递归调用的多态绑定，它在闭包被调用之前就已填入该闭包，_即_具有多态类型。

我们只需稍改编码，像 environment-passing 的“fix-pack”变体那样使用递归闭包，就能在 System #sf[F] 中进行类型检查。#footnote[译注　原文此处写作 type-passing version。]

#remark[
  人们可能会想到改变闭包类型的编码 $sem(tau_1 -> tau_2)$ 来使编码奏效。然而，尽管在某些更有表达力的类型系统中这应当可行，但似乎没有简单的办法，在 System #sf[F] 中肯定做不到。
]

令 $tau = forall arrow(beta). tau_1 -> tau_2$，令 $Gamma_f = f : tau, Gamma$，并取 $arrow(beta) fresh Gamma$。#footnote[译注　原文在 $tau$ 中误用 $arrow(alpha)$。以下按 $italic("clo")$ 的类型订正了另两处标注：展开闭包所得的元组已经按 $arrow(beta)$ 实例化，而打包的环境行包含 $f$。]
$
  sem(mu f #bl($: tau$). lambda x. M) & = sans("let") italic("code") = \
  & quad quad Lambda arrow(beta). lambda(italic("clo") : Clo(sem(Gamma_f)), x : sem(tau_1)). \
  & quad quad quad sans("let") (\_italic("code"), f, x_1, dots, x_n) : UClo(sem(Gamma_f)) = #bl($sans("unfold")$) italic("clo") sans("in") sem(M) sans("in") \
  & quad sans("let rec") italic("clo") : #bl($forall arrow(beta). exists rho. Clo(rho)$) = \
  & quad quad Lambda arrow(beta). #bl($sans("pack") sem(Gamma_f),$) (#bl($sans("fold")$) (italic("code") space arrow(beta), italic("clo"), x_1, dots, x_n)) #bl($sans("as") exists rho. Clo(rho)$) \
  & quad sans("in") italic("clo")
$
回想 $Clo(R)$ 是 $mu alpha. Pi space ((alpha times sem(tau_1)) -> sem(tau_2); R)$ 的简写。因此，$arrow(beta)$ 是
$Clo(R)$ 的自由变量。这里，多态递归函数被_直接_编译为多态递归闭包。注意闭包的类型不变，因此应用的编码也不变。

#[*优化表示*] closure-passing 和 environment-passing 这两种闭包转换不能混用，因为调用约定（_即_应用的编码）必须是统一的。不过，闭包的表示有一定的灵活性。例如，下面的改动是完全局部的：
$
  sem(lambda x. a) & = sans("let") italic("code") = lambda(#bl($italic("clo")$), x). sans("let") (\_, #bl($(x_1, dots, x_n)$)) = #bl($italic("clo")$) sans("in") sem(a) sans("in") \
  & quad (italic("code"), #bl($(x_1, dots, x_n)$))
$
这样，若多个函数定义捕获同一组变量，即使代码指针不同，它们也可以共用同一个环境元组。#footnote[译注　原文此句不完整且语法有误：“This allows for sharing the closure (or part of it) may be shared when many definitions share the same closure,”，此处按其大意译出。]

=== 相互递归函数 <gloss-object-encoding>

我们能否编译相互递归函数 $mu(f_1, f_2). (lambda x. a_1, lambda x. a_2)$（记为 $a$）？#footnote[译注　这里把两个局部形参都改名为 $x$（原文为 $x_1$、$x_2$），以便用 $x_1, dots, x_n$ 表示要捕获的自由变量。]

environment-passing 编码如下：
$
  sem(a) & = sans("let") italic("code")_i = lambda(italic("env"), x). sans("let") (#bl($f_1, f_2$), x_1, dots, x_n) = italic("env") sans("in") sem(a_i) sans("in") \
  & quad sans("let rec") italic("env") = (#bl($italic("clo")_1, italic("clo")_2$), x_1, dots, x_n) \
  & quad quad sans("and") italic("clo")_1 = (italic("code")_1, #bl($italic("env")$)) \
  & quad quad sans("and") italic("clo")_2 = (italic("code")_2, #bl($italic("env")$)) sans("in") \
  & quad italic("clo")_1, italic("clo")_2
$
注意我们可以在两个闭包之间共享环境。closure-passing 编码为：
$
  sem(a) & = sans("let") italic("code")_i = lambda(italic("clo"), x). sans("let") (\_, f_1, f_2, x_1, dots, x_n) = italic("clo") sans("in") sem(a_i) sans("in") \
  & quad sans("let rec") italic("clo")_1 = (italic("code")_1, italic("clo")_1, italic("clo")_2, x_1, dots, x_n) \
  & quad quad sans("and") italic("clo")_2 = (italic("code")_2, italic("clo")_1, italic("clo")_2, x_1, dots, x_n) \
  & quad sans("in") italic("clo")_1, italic("clo")_2
$
_问题：_当 $n$ 很大时，能否让闭包 $italic("clo")_1$ 和 $italic("clo")_2$ 共享存储空间？#footnote[译注　原文写作闭包 $c_1$ 和 $c_2$，此处按上面代码中的名称改为 $italic("clo")_1$、$italic("clo")_2$。]

这里环境无法在两个闭包之间共享，因为它们属于大小不同的元组；除非运行时系统（特别是垃圾回收器）支持返回元组尾部而无须分配新元组这样的操作。那样的话，我们可以写：
$
  sem(a) & = sans("let") italic("code")_1 = lambda(italic("clo"), x). sans("let") (\_, \_, f_1, f_2, x_1, dots, x_n) = italic("clo") sans("in") sem(a_1) sans("in") \
  & quad sans("let") italic("code")_2 = lambda(italic("clo"), x). sans("let") (\_, f_1, f_2, x_1, dots, x_n) = italic("clo") sans("in") sem(a_2) sans("in") \
  & quad sans("let rec") italic("clo")_1 = (italic("code")_1, italic("code")_2, italic("clo")_1, italic("clo")_2, x_1, dots, x_n) \
  & quad quad sans("and") italic("clo")_2 = #bl($italic("clo")_1"."italic("tail")$) \
  & quad sans("in") italic("clo")_1, italic("clo")_2
$
这里 #bl($italic("clo")_1"."italic("tail")$) 直接返回指向 $italic("clo")_1$ 的尾部
$(italic("code")_2, italic("clo")_1, italic("clo")_2, x_1, dots, x_n)$ 的指针，无须分配新元组。

#[*对象的编码*] 相互递归函数的 closure-passing 表示与 object-as-record-of-functions 范式中的对象表示类似：

类定义是一个对象生成器：
$
  sans("class") c space (x_1, dots, x_q) space {sans("meth") space m_1 = a_1; dots; sans("meth") space m_p = a_p}
$
给定参数 $x_1, dots, x_q$ 的实参，它就构建出递归方法 $m_1, dots, m_p$。一个类可以编译为一个对象闭包：
$
  & sans("let") m = \
  & quad { quad m_1 = lambda(m, x_1, dots, x_q). sem(a_1); \
  & quad quad quad dots.v \
  & quad quad m_p = lambda(m, x_1, dots, x_q). sem(a_p) quad } sans("in") \
  & lambda x_1, dots, x_q. (m, x_1, dots, x_q)
$
每个 $m_i$ 绑定到对应方法的代码。所有代码组合成一个代码记录。于是，调用对象 $p$ 的方法 $m_i$ 写作
$(sans("proj")_0 thin p). m_i space p$。

我们来写出这一编码的有类型版本。令 $tau_i$ 为方法体 $M_i$ 的类型，行 $R$ 描述 $(x_1, dots, x_q)$ 各字段的类型。令
$Clo(R) = mu alpha. Pi space ({(m_i : alpha -> tau_i)^(i in 1..p)}; R)$，$UClo(R)$ 为其展开。

对象类型 $M = exists rho. Clo(rho)$ 隐藏了环境行 $R$。#footnote[译注　原文混用了方法和参数的下标，写对象类型时又漏掉了存在量词。这里统一用 $p$ 表示方法数、$q$ 表示参数数，并按调用处的类型显式展开方法接收的闭包。]
$
  & sans("let") m = \
  & quad { quad m_1 = lambda z : #bl($Clo(R)$). sans("let") (m, x_1, dots, x_q) = #bl($sans("unfold")$) z sans("in") sem(M_1); \
  & quad quad quad dots.v \
  & quad quad m_p = lambda z : #bl($Clo(R)$). sans("let") (m, x_1, dots, x_q) = #bl($sans("unfold")$) z sans("in") sem(M_p) quad } sans("in") \
  & lambda x_1. space dots space lambda x_q. #bl($sans("pack") R,$) #bl($sans("fold")$) (m, x_1, dots, x_q) #bl($sans("as") M$)
$
调用类型为 $M$ 的对象 $p$ 的方法是
$
  p \# m_i quad eq.delta quad sans("let") #bl($rho$), z = #bl($sans("unpack")$) p sans("in") (sans("proj")_0 (#bl($sans("unfold")$) z)). m_i space z
$
对象具有递归类型，但它_不是_递归值。

早在 20 世纪 90 年代，人们就开始研究对象的有类型编码，目的是理解对象在有类型语言中究竟是什么。这些编码实际上是（原始）对象的保类型编译。这些编码有若干变体。各变体的比较见 Bruce et al. (1999)。关于在 #sf[ML]（的一个小扩展）中用 iso-existential types 和全称类型编码对象，参见
Rémy (1994a)。关于原始对象的更多细节，参见 Abadi 和 Cardelli (1996, 1995)。

#heading(level: 2, numbering: none, outlined: false)[小结]

保类型编译相当_有趣_。（是的，真的！）它迫使编译器编写者用类型论的术语把被编译程序的结构_完全显式化_。在实践中，构造显式的定型推导，并保证推导规模较小、能高效地进行类型检查，可能需要大量工作。

由于我们关注的是类型保持，我们只研究了朴素的闭包转换算法。更复杂的闭包转换算法需要程序分析，例如可参见 Steckler 和
Wand (1997)。这些算法也_可以_做到保类型。

去函数化是闭包转换的一种替代方案，它带来一个有意思的挑战，而这个挑战有一个简单的解决方案，例如可参见 Pottier 和 Gauthier
(2006)。为_面向对象语言_设计一个高效的保类型编译器相当具有挑战性，例如可参见 Chen 和 Tarditi (2005)。

人们也许会认为，System #sf[F] 中的引用可以通过把存储显式化而被翻译掉。这确实可以做到，但不是在 System #sf[F] 中，甚至也不是在 System $sans("F")^omega$ 中：这一翻译相当棘手，为了使翻译是良类型的，类型系统必须丰富到能够在存储本身是递归定义的上下文中表达存储的单调性。详见 Pottier (2011)。

#exercise(id: "cps", name: "CPS 转换")[
  下面是按值调用 CPS 转换的一个无类型版本：
  #let ban(x) = $lr(⦇ #x ⦈)$
  #grid(columns: (1fr, 1fr), align: horizon,
    $
      sem(V) & = lambda k. k space ban(V) \
      sem(M_1 space M_2) & = lambda k. sem(M_1) space (lambda x_1. sem(M_2) space (lambda x_2. x_1 space x_2 space k))
    $,
    $
      ban(x) & = x \
      ban(()) & = () \
      ban((V_1, V_2)) & = (ban(V_1), ban(V_2)) \
      ban(lambda x. M) & = lambda x. sem(M)
    $)
  这是一个保类型的变换吗？
]
