#import "../common.typ": *

= 重载

== 概览

程序中某处用到一个标识符，而它的多个定义在该处可能同时可见，这就是_重载_。要解释程序的含义（运行程序就更不用说了），必须为标识符的这处出现选定适用的定义。这称为重载_消解_。重载消解可以采用相当不同的策略和技术。各类标识符都可能重载：变量、标签、构造子、类型等。

不要把重载与正常作用域规则下的标识符遮蔽混为一谈：遮蔽时，一个定义只是暂时被另一个定义挡住而无法访问，可见的只有最后一个定义。

=== 为什么使用重载？ <gloss-polytypic-function>

使用重载有几个原因。

重载可能只是命名上的便利，允许相似但不同的操作复用同一个标识符。这样就不必使用 name mangling，例如给相似的名字加上表示类型的后缀：打印函数 `print_int`、`print_string` 等；数值运算符 `(+)`、`.+` 等；数值常量 `0`、`0.` 等。在这方面，重载可能有助于模块化。没有重载时，命名规范（包括 name mangling 约定）必须_全局_统一，才能避免名字冲突，这就破坏了组合性。而不遵循特定命名约定的孤立标识符，在各自独立开发的程序之间仍可能发生名字冲突，除非使用完全限定名，否则无法一起使用。有了重载，这个问题并不会消失，但只要重载没有歧义，就可以降到最低。因此，在某种意义上，重载让人能更抽象地思考：着眼于操作，而不是具体实现。例如，调用 `to_string` 转换时，系统会根据参数的类型检查是否有可用的定义。

重载的定义也可以用来提供依赖于类型的函数。也就是说，一个函数可以对所有类型 $tau[alpha]$ 都有定义，而实现随 $alpha$ 所取的类型而异，方法是为不同的类型 $tau[tau_i]$ 提供多个重载定义。例如，一个类型为 $forall alpha. alpha -> sans("string")$ 的编组（marshaling）函数可以对每个基类型 $alpha$ 执行不同的代码。

各个重载定义可以是_特设的_，_即_不同类型上的定义毫无关联，也可以只是共享同一个类型方案。例如，`0` 可以表示整数零或空列表，$times$ 可以表示整数乘法或字符串连接。

反过来，重载的定义也可以只依赖于_类型结构_（_即_参数是和、积_等等_），从而可以由基类型上的定义机械地推导出所有类型上的定义。这样的重载函数称为 polytypic function。典型的例子是编组函数，或者像 #sf[Haskell] 的 #link("http://en.wikipedia.org/wiki/QuickCheck")[#sf[QuickCheck]] 工具那样，为任意类型生成随机值。不过，polytypic 定义常常需要在某些特定类型上特化。例如，可以用 polytypic 定义让所有类型都能打印，同时为某些特定类型定义专门的打印版本。

=== 不同形式的重载

重载有许多变体，可以按重载如何_引入_、如何_消解_来分类。

分类的第一个要素是对重载定义所加的限制。任意的定义都可以重载吗？例如，数值可以重载吗？同一个符号的所有重载定义都是一个共同类型方案的实例吗？这些类型方案是任意的吗？重载定义是原始的（预先存在的）、自动的（由其他定义机械生成的），还是用户定义的？重载定义可以重叠吗？重载定义可以有局部作用域吗？

然而，分类的主要依据仍是消解策略，而消解策略也可能间接地限制重载的引入方式。我们区分_静态_和_动态_消解策略。

静态重载消解的语义非常简单：只要静态地为每个重载符号确定应使用哪个实际定义，就能确定程序的含义。也就是说，重载符号的每次出现都替换为相应类型上的实际实现。所以静态重载本身并不增加表达力，因为用户本可以一开始就选用适当的实现。不过，静态重载可以使程序简洁许多，并且如上所述，有助于模块化和抽象。

动态消解则增加了表达力，因为选择哪个实现，现在可以取决于程序执行时的动态情况。然而，它也复杂得多，因为语言的语义通常需要额外的机制来支持动态消解。例如，多态函数的某处出现如何消解，可能取决于其参数的类型，这样，在不同类型上调用该函数就可以做出不同的选择。消解由运行时可用的信息驱动：最坏情况下可能需要完整的类型信息。在一定限制下，部分类型信息可能就够了，有时还可以用某些与类型相关的信息代替类型本身，例如标签、字典_等等_。这些信息可以附在值上（如面向对象语言中的标签），也可以作为额外的参数在运行时传递（如 #sf[Haskell] 中的字典）。

=== 静态重载

#sf[SML] 语言有一种非常有限的重载形式，其中的重载定义是原始的：数值运算符有哪些重载定义，已全部列出；此外还为所有记录访问器自动生成重载定义。消解是静态的；如果到最外层 let 定义处仍无法无歧义地消解重载，就采用默认类型。例如，`fun twice x = x + x` 在 #sf[SML] 顶层会特化为类型 `int -> int`。#footnote[译注　原文在结果类型中多写了一个 `int ->`。`twice` 只接受一个参数。]

在 Java 语言中，重载不是原始的，而是随子类型自动产生的：子类若用另一组参数类型定义与父类同名的方法，继承的方法仍然可见，二者就构成重载。这种重载随后静态消解，办法是选择最具体的定义；就静态信息而言，总存在一个最佳选择。除了这种静态重载消解，Java 还有方法调用的动态分派，这常常让程序员困惑：他们往往以为重载是动态消解的，结果误解了程序的语义。例如，实参的运行时类型可能是编译期所能确定的最精确类型的子类型，如果重载是动态消解的，也许就可以使用更具体的定义。

静态重载消解虽然方便，但相当有限，而且与一等函数和多态配合得不好。事实上，在静态重载下，如果 $+$ 是重载的，$lambda x. x + x$ 就会遭到拒绝，因为其中的 $+$ 无法消解。必须手工把函数特化到某个定义了 $+$ 的类型上。因此，我们需要某种形式的动态重载，把重载符号的消解至少推迟到多态函数充分特化之后。

=== 带类型传递语义的动态消解 <gloss-typecase>

要支持动态重载，雄心最大的方法是在运行时传递类型，并用一般的 typecase 构造按运行时类型分派。

运行时类型分派是最一般的方法，因为它对引入重载定义的限制很少。具体做法是选用具有类型传递语义的显式类型演算（如 System #sf[F]），并为其增添 typecase 构造。然而，除非大幅限制类型模式，否则 typecase 的运行时代价可能很高。此外，即使不使用重载也要付出代价，因为类型总是要四处传递——除非编译器通过激进的程序分析识别出这些情形，并优化掉相应的类型计算。这时也可以用单态化来实现更多的静态消解。在这种设定下，保证类型匹配的穷尽性往往很困难。

Castagna (1997) 的 #sf[ML&] 演算提供了一种基于类型分派的一般重载机制。它是 System #sf[F] 的扩展，加入了交类型、子类型和类型匹配。它的类型系统表达力很强，负责跟踪穷尽性；类型匹配函数是一等的，可以扩展或覆盖。该语言允许重叠的定义，消解时采用最佳匹配策略。

=== 带类型擦除语义的动态重载

为了避免 typecase 的高昂代价，可以限制重载定义，使重载消解不需要完整的类型信息，只需类型的某种近似（例如标签）。以_方法即重载函数_的范式实现面向对象，就可以采用这种做法：用对象的类来动态选择适当的方法。某些 Scheme 方言也采用这种机制，称为_泛型函数_（generics）。

事实上，可以把标签与值分开，把标签作为额外的运行时参数来传递，从而获得更多自由；传递组织成字典的实际实现，效果也几乎一样。这种方法还有一个附带的好处：语义可以描述为一个 elaboration 过程，为重载符号的实现引入抽象和应用，而无须改变运行时环境（_即_值的表示）。大体说来，就是把未消解的重载符号变换为额外的抽象，并把实际实现（或实现的抽象）作为额外参数四处传递，期望重载符号的类型充分特化之后，它在实际用到之前就能消解。

例如，程序上下文 $sans("let") f = lambda x. x + x sans("in") [thin]$ 可以展开为
$sans("let") f = lambda(+). lambda x. x + x sans("in") [thin]$。如果把 $f space 1.0$ 放进这个原始程序上下文的洞中，它就可以展开为
$f space (+.) space 1.0$，再将它填入展开后的程序上下文。elaboration 可以在类型检查之后进行，做法是翻译定型推导。elaboration 之后，不再需要类型，可以擦除。单态化或其他化简可以减少重载消解所引入的抽象和应用。

这一技术已在 ML 的背景下从不同侧面得到广泛研究：Wadler 和 Blott (1989) 很早就引入的类型类，至今仍是最流行、使用最广的框架。同一时期，Rouaix (1990) 和 Kaes (1992) 提出了其他解决方案。Odersky et al. (1995) 也提出了类型类的一种简化，但因限制过多而没有流行开来。关于类型类的研究仍在继续 (Morris and Jones, 2010)。

在本章余下部分，我们介绍一个名为 #sf[Mini Haskell] 的小语言，它刻画了 #sf[Haskell] 类型类的本质；最后还讨论_隐式参数_：用它也可以在程序设计语言中引入动态重载，这种方式结构性较弱，但更简单。

== #sf[Mini Haskell]

#sf[Mini Haskell]（简称 #sf[MH]）是 #sf[Haskell] 的简化，避开了类型类的大部分困难，但保留了其本质：只有单参数类型类，并且没有重叠的实例定义。它在表达力和简单性上接近 Odersky et al. 的 _A second look at overloading_，但风格上更接近 #sf[Haskell]；而且只要取消这些限制，就可以轻松推广，无须改变框架。

#sf[MH] 是显式类型语言。在本节中，我们首先给出 #sf[MH] 中的一些例子，然后描述该语言及其到 System #sf[F] 的 elaboration。下一节介绍 #sf[MH] 的一个隐式类型版本及其 elaboration。

=== #sf[MH] 中的例子

在 #sf[Mini Haskell] 中，可以如下定义一个相等类及其若干实例：
```
class Eq (X)  { equal : X -> X -> Bool }
inst  Eq (Int)  { equal = primEqInt }
inst  Eq (Char) { equal = primEqChar }
inst  Lam(X) Eq (X) => Eq (List (X))
  { equal = lam(l_1 : List X) lam(l_2 : List X) match l_1, l_2 with
      | [],[] -> true | [], _ | _,[] -> false
      | h_1::t_1, h_2::t_2 -> equal X h_1 h_2 && equal (List X) t_1 t_2 }
```
这段代码声明了一个以 `X` 为参数的类 `Eq`。类型为 `Eq(X)` 的字典包含 $sans("equal") : X -> X -> italic("Bool")$ 的定义。代码还创建了类型分别为 `Eq(Int)` 和 `Eq(Char)` 的两个具体实例（字典），以及一个函数：给定 `Eq(X)` 的字典，该函数就能构建 `Eq(List X)` 的字典。把字典显式构建为函数记录，这段代码就可以展开为：#footnote[译注　因 `EqList` 在函数体中递归调用自身（按 §10.2.3，实例定义展开为递归绑定），此处补出 `rec`；并按源程序把原文中重复的 `[], _` 分支改为 `_, []`。]
```
type Eq (X) = { equal : X -> X -> Bool }
let equal X (EqX : Eq X) : X -> X -> Bool = EqX.equal
let EqInt : Eq Int = { equal = ( primEqInt : Int -> Int -> Bool ) }
let EqChar : Eq Char = { equal = primEqChar }
let rec EqList X (EqX : Eq X) : Eq (List X) =
  { equal = lam(l_1 : List X) lam(l_2 : List X) match l_1, l_2 with
      | [],[] -> true | [], _ | _, [] -> false
      | h_1::t_1, h_2::t_2 ->
          equal X EqX h_1 h_2 && equal (List X) (EqList X EqX) t_1 t_2 }
```
类本身可以依赖于其他类（称为超类），这样就实现了一种类继承。
```
class Eq (X) => Ord (X) { lt : X -> X -> Bool }
inst Ord (Int) { lt = (<) }
```
这个类定义声明了新的类 _Ord_($X$)。它的字典包含超类字典 _Eq_($X$) 和方法 $sans("lt") : X -> X -> italic("Bool")$。实例定义用现有的字典 _Eq_ _Int_ 和充当 #sf[lt] 的原语 ($<$) 构建字典 _Ord_(_Int_)。这两个声明展开为：
```
type Ord (X) = { Eq : Eq (X); lt : X -> X -> Bool }
let EqOrd X (OrdX : Ord X) : Eq X = OrdX.Eq
let lt X (OrdX : Ord X) : X -> X -> Bool = OrdX.lt
let OrdInt : Ord Int = { Eq = EqInt; lt = (<) }
```
到目前为止，我们只定义了类型类和一些实例。下面写一个使用这些重载定义的函数。如果重载无法静态消解，函数就要对一个或多个额外的参数作抽象；这些参数称为字典，携带未消解的重载符号的适当定义。例如，考虑 #sf[Mini Haskell] 中的如下定义：#footnote[译注　在显式类型的 #sf[MH] 中，多态方法调用需显式给出类型实参（如前例的 `equal X h_1 h_2`、本例中的 `search X x t` 以及下文展开后的 `equal X` 与 `lt X`）；原文此处 `equal x h` 和 `lt h x` 省略了类型实参 `X`，严格应写作 `equal X x h` 与 `lt X h x`。]
```
let rec search : All(X) Ord X => X -> List X -> Bool =
  Lam(X) lam(x : X) lam(l : List X)
    match l with [] -> false | h::t -> equal x h || (lt h x && search X x t)
```
这段代码展开为：
```
let rec search X (OrdX : Ord X) (x : X) (l : List X) : Bool =
  match l with [] -> false
    | h::t -> equal X (EqOrd X OrdX) x h || (lt X OrdX h x && search X OrdX x t)
```
于是，对重载函数的使用，例如 `search Int 1 [1; 2; 3]`，会展开为代码 `search Int OrdInt 1 [1; 2; 3]`，其中构建了适当类型的字典 #sf[OrdInt]，并作为额外参数传入。这里，目标语言是显式类型的 System #sf[F]，它具有类型擦除语义，因此类型参数 _Int_ 可以丢弃，而字典参数 #sf[OrdInt] 则要保留：实际执行的代码因此是 `search OrdInt 1 [1; 2; 3]`（其中 #sf[OrdInt] 本身的类型信息也已去掉）。

#let KK = math.upright(math.sans(symbol("K")))
#let GG = math.upright(math.sans(symbol("G")))
#fig(caption: [#sf[MH] 表达式和类型的语法])[
  #grid(columns: 2, column-gutter: 4em,
  $
    p & ::= H_1 dots H_p space h_1 dots h_q space M \
    H & ::= sans("class") arrow(P) => KK space alpha space {rho} \
    rho & ::= u_1 : tau_1, dots u_n : tau_n \
    h & ::= sans("inst") forall arrow(beta). space arrow(P) => KK space (GG space arrow(beta)) space {r} \
    r & ::= u_1 = M_1, dots u_n = M_n
  $,
  $
    P & ::= KK space alpha \
    arrow(P) & ::= P_1, dots P_n \
    Q & ::= KK space tau \
    arrow(Q) & ::= Q_1, dots Q_n \
    sigma & ::= forall arrow(alpha). arrow(Q) => T \
    T & ::= tau | Q
  $)
] <fig-mh-syntax>

=== #sf[Mini Haskell] 的定义

类声明和实例定义只能出现在顶层，作用域是整个程序。在实践中，程序 $p$ 由一系列类声明、实例定义和函数定义组成，顺序任意，最后以一个表达式结尾。为了简化，我们假定实例定义不依赖于函数定义，于是函数定义可以放在最后，作为表达式中递归 let 绑定的一部分。

实例定义按递归方式解释，定义的顺序无关紧要。_不失一般性_，我们可以假定实例定义都出现在所有类声明之后。类声明的顺序则是重要的，因为类声明只能引用先前已定义的类构造子。

为了简化，我们限于单参数类。#sf[MH] 程序的语法定义在#ref(<fig-mh-syntax>) 中。字母 $p$ 取遍源程序。程序 $p$ 是一个序列
$H_1 dots H_p space h_1 dots h_q space M$，由类声明 $H_1 dots H_p$、实例定义 $h_1 dots h_q$ 以及最后的表达式 $M$ 依次组成。

类声明 $H$ 具有形式 $sans("class") arrow(P) => KK space alpha space {rho}$。它定义一个以 $alpha$ 为参数的新类（构造子）#sf[K]。每个类（构造子）#sf[K] 必须由一个类声明定义，且只能由一个类声明定义。所以我们可以说 $H$ 是 #sf[K] 的声明，并写作 $H_KK$。

字母 $u$ 取遍_重载符号_，也称_方法_。形如 $u_1 : tau_1, dots u_n : tau_n$ 的行 $rho$ 声明了类 #sf[K] 的重载符号 $u_i$。同一个重载符号在一个程序中不能声明两次：既不能在同一个类中重复（因此映射 $i |-> u_i$ 是单射的），也不能在两个不同的类中声明。行 $rho$（以及它的每个字段类型
$tau_i$）不能包含 $alpha$ 以外的任何其他自由变量。

#let leads = sym.arrow.squiggly
#let kl = math.sans("let")
#let ki = math.sans("in")
类声明列出的超类约束组成序列 $arrow(P)$，形如 $KK_1 space alpha, dots KK_n space alpha$，称为_定型上下文_。#footnote[译注　原文作“The class depends on a sequence of subclasses $arrow(P)$”，即称 $arrow(P)$ 为“子类”序列；但下文说 $KK_i$ 是 #sf[K] 的超类，此处按超类译出。]每个子句 $KK_i space alpha$ 可以读作一个假设_“给定类 $KK_i$ 在类型 $alpha$ 上的一个实例”_，$arrow(P)$ 则是这些假设的合取。我们说类 $KK_i$ 是 #sf[K] 的超类，写作 $KK_i prec KK$。超类必须已在前面定义，这保证了关系 $prec$ 无环。我们要求各个 $KK_i$ 彼此独立，_即_不存在 $i$ 和 $j$ 使得 $KK_j prec KK_i$。

实例定义 $h$ 具有形式 $sans("inst") forall arrow(beta). space arrow(P) => KK space (GG space arrow(beta)) space {r}$。它定义了类 #sf[K] 在类型
$GG space arrow(beta)$ 上的一个实例，其中 #sf[G] 是数据类型构造子，_即_不是类构造子。类构造子 #sf[K] 可以出现在 $T$ 中但不能出现在
$tau$ 中。实例定义在所要求的类型上_定义_类的方法：$r$ 是由方法构成的记录 $u_1 = M_1, dots u_n = M_n$。

实例定义也以一个形如 $KK_1 space alpha_1, dots KK_k space alpha_k$ 的定型上下文 $arrow(P)$ 为参数，其中变量 $alpha_i$ 都取自 $arrow(beta)$。这个定型上下文与相应类声明 $H_KK$ 的定型上下文无关，而是取决于方法的实现依赖哪些类。

#[*限制*] 把定型上下文和类声明中的类型限于形如 $KK' space alpha'$，把实例中的类型限于形如 $KK' space (GG' space arrow(alpha'))$，都是为了简单。这些限制可以放宽，稍后讨论（§10.4）。

=== #sf[Mini Haskell] 的语义

为了给出 #sf[Mini Haskell] 的语义，我们把源程序展开到 System #sf[F]，并为后者加上记录类型和递归定义。记录类型以数据类型的形式提供，用来表示字典；记录标签用来编码重载标识符 $u$。我们也把重载符号当作变量使用：这相当于保留一组以重载符号为下标的变量 $x_u$，并把 $x_u$ 简写为 $u$。展开后的项用字母 $N$ 而不是 $M$ 表示，以区别于源项。为方便起见，在 System #sf[F] 中，如果参数是（表示）字典（的记录），我们就把 $->$ 写作 $=>$，两者含义相同。目标语言中的类型方案具有#ref(<fig-mh-syntax>) 中描述的形式 $sigma$。注意类型 $T$ 是分层的：要么是字典类型 $KK space tau$，要么是不含字典类型的普通类型 $tau$。

#[*类声明*] 形如 $sans("class") KK_1 space alpha, dots KK_n space alpha => KK space alpha space {rho}$ 的类声明 $H_KK$ 的 elaboration 由几个部分组成。首先声明一个用作字典的记录类型，它同时携带方法和_直接_超类的字典。类不需要递归地包含所有子字典：如果 $KK_j prec KK_i$，那么 $KK_i$ 的字典已经包含 $KK_j$ 的子字典，#sf[K] 可以通过 $KK_i$ 访问它，自己无须再存一份。类定义的行 $rho$ 只列出类的方法。因此，我们为它加上子字典的字段，并定义记录类型：
$
  KK space alpha approx {rho^KK} #h(4em) "其中" rho^KK "是" u_(KK_1)^KK : KK_1 space alpha, dots u_(KK_n)^KK : KK_n space alpha, rho.
$
这些记录类型声明收集在一起，放在程序开头的声明区。

然后，对 $rho^KK$ 中的每个 $u : T_u$，我们定义程序上下文：
$
  cal(R)_u eq.delta kl u : sigma_u = N_u ki [thin] #h(4em)
  "其中" sigma_u eq.delta forall alpha. KK space alpha => T_u "且" N_u eq.delta Lambda alpha. lambda z : KK space alpha. (z. u)
$
两个上下文的复合 $cal(R)_1 compose cal(R)_2$，定义为把 $cal(R)_2$ 放进 $cal(R)_1$ 的洞中所得的上下文 $cal(R)_1 [cal(R)_2]$。单个类声明 $H_KK$ 的 elaboration $sem(H_KK)$ 是如下复合：
$
  sem(H_KK) eq.delta cal(R)_(u_1) compose dots cal(R)_(u_n) #h(4em) "其中" KK space alpha approx {u_1 : T_1, dots u_n : T_n}
$
它为类字典的每个字段定义访问函数。我们还把类型环境 $Gamma_(H_KK)$ 定义为 $u_1 : sigma_(u_1), dots u_n : sigma_(u_n)$ 的缩写。

所有类定义的 elaboration $sem(H_1 dots H_p)$ 是各自 elaboration 的复合 $sem(H_1) compose dots sem(H_p)$。我们还把 $Gamma_(H_1 dots H_n)$ 定义为各个类型环境的连接 $Gamma_(H_1), dots Gamma_(H_n)$。

#[*实例定义*] 在形如 $sans("inst") forall arrow(beta). space arrow(P) => KK space (GG space arrow(beta)) space {r}$ 的实例声明 $h$ 中，定型上下文 $arrow(P)$ 描述了这样一些字典：要构造字典 $KK space (GG space arrow(beta))$，它们必须在类型参数 $arrow(beta)$ 上可用，但又因为依赖于 $arrow(beta)$ 中的某个未知类型 $beta$，现在还无法构建。

如上所述，$arrow(P)$ 与类声明 $H_KK$ 的定型上下文无关。要看清这一点，设类 $KK'$ 是 #sf[K] 的直接超类，因而创建字典 $KK space alpha$ 需要有字典 $KK' space alpha$。那么，实例声明 $KK space GG$（其中 #sf[G] 是零元的）不需要以类型为 $KK' space GG$ 的字典为参数：实例定义是递归定义的，所有实例都已可见，因此这样的字典要么已经可以构建，实例定义无须把它作为参数；要么永远无法构建，这时必须拒绝该程序。

我们要求定型上下文 $KK_1 space alpha_1, dots KK_k space alpha_k$ 是_典范的_#anchor("mh-canonical-context")，即满足以下两个条件：(1) $alpha_i$ 是 $arrow(beta)$ 中的某个
$beta_j$；(2) 若两个不同位置 $i$ 和 $j$ 上的 $KK_i$ 和 $KK_j$ 相关，_即_ $KK_i prec KK_j$ 或 $KK_j prec KK_i$ 或 $KK_i = KK_j$，则 $alpha_i$ 和 $alpha_j$ 不同。有了后一个条件，就不会同时出现 $KK_i space beta$ 和 $KK_j space beta$ 两个字典；例如 $KK_i prec KK_j$ 时，前者已包含在后者之中。

实例声明 $h$ 的 elaboration 结果是一个三元组 $(z_h, N^h, sigma_h)$，其中标识符 $z_h$ 用来引用展开后的实例体 $N^h$，$N^h$ 的类型为
$
  sigma_h eq.delta forall beta_1 dots beta_p. KK_1 space alpha_1 => dots KK_k space alpha_k => KK space (GG space arrow(beta))
$
（变量 $alpha_1, dots alpha_k$ 取自 $beta_1, dots beta_p$，并且如上所述，可能有重复。）给定 $k$ 个（$k$ 可以为_零_）类型分别为 $KK_1 space alpha_1, dots KK_k space alpha_k$ 的字典#footnote[译注　原文此处的字典类型作 $KK_1 space beta_1, dots KK_k space beta_k$，与上面的 $sigma_h$ 和下面 $N^h$ 中的字典参数类型 $KK_i space alpha_i$ 不一致，此处按后者译出。]，表达式 $N^h$ 就构建一个类型为 $KK space (GG space arrow(beta))$ 的字典，定义为：
$
  N^h eq.delta & Lambda beta_1. space dots Lambda beta_p. space lambda(z_1 : KK_1 space alpha_1). space dots lambda(z_k : KK_k space alpha_k). \
  & {u_(KK'_1)^KK = q_1, dots u_(KK'_n)^KK = q_n, space u_1 = N_1^h, dots u_m = N_m^h}
$
各字段的类型就是类定义 #sf[K] 所规定的类型，只是特化到了类型 $GG space arrow(beta)$ 上。也就是说，$q_i$ 是一个类型为 $KK'_i space (GG space arrow(beta))$ 的字典表达式，其确切定义推迟到 §10.2.6 中的字典 elaboration。项 $N_i^h$ 是 $M_i$ 的 elaboration，其中 $u_1 = M_1, dots u_m = M_m$ 是 $r$；它在下一节（§10.2.4）中描述。为清楚起见，变量绑定的是字典或构建字典的函数时，我们写 $z$ 而不是 $x$。注意表达式 $q_i$ 和 $N_i^h$ 可以看到类型变量
$beta_1, dots beta_p$ 以及字典参数 $z_1 : KK_1 space alpha_1, dots z_k : KK_k space alpha_k$。

所有实例定义的 elaboration 是程序上下文：
$ sem(arrow(h)) eq.delta kl sans("rec") (arrow(z)_h : arrow(sigma)_h) = arrow(N)^h ki [thin] $
它递归地绑定所有实例定义，使其在洞中（以及彼此的定义中）可见。

#[*程序*] 最后，完整程序 $arrow(H) space arrow(h) space M$ 的 elaboration 是
$
  sem(arrow(H) space arrow(h) space M) eq.delta (sem(arrow(H)) compose sem(arrow(h)))[N] quad = quad
  kl arrow(u) : arrow(sigma)_u = arrow(N)_u ki kl sans("rec") (arrow(z)_h : arrow(sigma)_h) = arrow(N)^h ki N
$
这里 $N$ 是 $M$ 的 elaboration。#footnote[译注　原式在上下文的洞中填入了源项 $M$，应当填入右端的目标项 $N$。] $N$ 和所有实例体 $N^h$ 都在环境 $Gamma_(arrow(H) arrow(h)) = Gamma_(arrow(H)), Gamma_(arrow(h))$ 中定型和展开。环境 $Gamma_(arrow(H))$ 声明用来访问字典各组成部分（包括子字典和重载符号的定义）的函数，环境 $Gamma_(arrow(h))$ 则声明用来构建字典的函数。

#fig(caption: [表达式的 elaboration])[
  #rules(
    rule(name: "Var", $x : sigma in Gamma$, $Gamma tack x leads x : sigma$),
    rule(name: "Inst", $Gamma tack M leads N : forall alpha. sigma$,
      $Gamma tack M space tau leads N space tau : [alpha |-> tau] sigma$),
    rule(name: "Gen", $Gamma, alpha tack M leads N : sigma$,
      $Gamma tack Lambda alpha. M leads Lambda alpha. N : forall alpha. sigma$),
  )
  #rules(
    rule(name: "Let", $Gamma tack M_1 leads N_1 : sigma$, $Gamma, x : sigma tack M_2 leads N_2 : tau$,
      $Gamma tack kl x : sigma = M_1 ki M_2 leads kl x : sigma = N_1 ki N_2 : tau$),
    rule(name: "Abs", $Gamma, x : tau' tack M leads N : tau$,
      $Gamma tack lambda x : tau'. M leads lambda x : tau'. N : tau' -> tau$),
  )
  #rules(
    rule(name: "App", $Gamma tack M_1 leads N_1 : tau_2 -> tau_1$, $Gamma tack M_2 leads N_2 : tau_2$,
      $Gamma tack M_1 space M_2 leads N_1 space N_2 : tau_1$),
    rule(name: "OAbs", $Gamma, x : Q tack M leads N : sigma$, $x fresh M$,
      $Gamma tack M leads lambda x : Q. N : Q => sigma$),
  )
  #rules(rule(name: "OApp", $Gamma tack M leads N : Q => sigma$, $Gamma tack q : Q$,
    $Gamma tack M leads N space q : sigma$))
] <fig-mh-elab>

=== 表达式的 elaboration <gloss-elaboration>

表达式的 elaboration 由判断 $Gamma tack M leads N : sigma$ 定义，其中 $Gamma$ 是一个 System #sf[F] 定型上下文，$M$ 是源表达式，$N$ 是展开后的表达式，$sigma$ 是它在 $Gamma$ 中的类型。特别地，$Gamma tack M leads N : sigma$ 蕴涵 System #sf[F] 中的 $Gamma tack N : sigma$。

我们用 $q$ 表示字典项，即 System #sf[F] 项的如下子集：
$ q ::= u | z | q space tau | q space q $
变量 $u$ 和 $z$ 只是变量 $x$ 的特例。变量 $u$ 用于方法（以及访问子字典），而变量 $z$ 用于字典参数和类实例，_即_字典或构建字典的函数。

表达式的 elaboration 规则见#ref(<fig-mh-elab>)。其中大多数规则只是把子表达式的 elaboration 包装起来。在规则 #rule-name("Let") 中，我们要求 $sigma$ 是典范的，_即_具有形式
$forall arrow(alpha). arrow(P) => T$，其中 $arrow(P)$ 为空或满足#pref("mh-canonical-context")的典范性条件。规则 #rule-name("App") 和 #rule-name("Abs") 不适用于类型为 $sigma$ 的重载表达式，只适用于类型为 $tau$ 的简单表达式。

值得关注的是重载表达式的 elaboration 规则，特别是补出源程序所省略的字典抽象（规则 #rule-name("OAbs")）和字典应用（规则 #rule-name("OApp")）的两条规则。规则 #rule-name("OAbs") 按期望类型的要求，把字典抽象压入上下文 $Gamma$。规则 #rule-name("OApp") 则反过来，寻找一个合适的字典构建函数，并把它应用于所需的子字典。

规则 #rule-name("OApp") 的前提 $Gamma tack q : Q$ 也触发字典的 elaboration。这个判断就是 System #sf[F] 中的可定型性，只是限于字典表达式。也就是说，它寻找一个良类型的字典表达式。正因为限于字典表达式，在合理条件下，这一搜索才保证是可判定的，而且是相干的。字典的 elaboration 把 System #sf[F] 中涉及字典的那部分定型规则读作一个算法，其中 $Gamma$ 和 $Q$ 是给定的，$q$ 是推断出来的。详见 §10.2.6。

按构造，elaboration 产生良类型的表达式：也就是说，$Gamma_(arrow(H) arrow(h)) tack M leads N : tau$ 蕴涵 $Gamma_(arrow(H) arrow(h)) tack N : tau$。

=== elaboration 小结

考虑如下形式的实例声明 $h$。
$
  sans("inst") forall arrow(beta). KK_1 space alpha_1, dots KK_k space alpha_k => KK space (GG space arrow(beta)) space {u_1 = M_1, dots u_m = M_m}
$
它展开为以下字典构造函数。#footnote[译注　按 §10.2.3 补全类型参数抽象。原式记录中多出的字符和最后一个字典参数的下标也已订正；原式中的 $KK space g$ 按 §10.2.3 写作 $KK space (GG space arrow(beta))$，超类字段的类型记作 $Q_i$。]
$
  Lambda beta_1. space dots Lambda beta_p. space lambda(z_1 : KK_1 space alpha_1). space dots lambda(z_k : KK_k space alpha_k). \
  {u_(KK'_1)^KK = q_1, dots u_(KK'_n)^KK = q_n, space u_1 = N_1, dots u_m = N_m}
$
其中 $u_(KK'_i)^KK$ 是超类字段。局部环境为 $Gamma^h = arrow(beta), z_1 : KK_1 space alpha_1, dots z_k : KK_k space alpha_k$。若超类字段和方法字段在该实例中的类型分别为 $Q_i$ 和 $tau_j$，则 $Gamma_(arrow(H) arrow(h)), Gamma^h tack q_i : Q_i$，且 $Gamma_(arrow(H) arrow(h)), Gamma^h tack M_j leads N_j : tau_j$。最后，给定程序 $p = arrow(H) space arrow(h) space M$，我们把 $M$ 展开为 $N$，使得 $Gamma_(arrow(H) arrow(h)) tack M leads N : forall macron(alpha). tau$。

注意 $forall macron(alpha). tau$ 是无约束的类型方案。否则，$N$ 可能是对字典的抽象，这会把一个计算变成不再归约的函数，也就不能保持预期的语义。

更一般地，我们必须小心保持源程序的_预期_语义。因此，在按值调用的设定中，不能把应用展开为抽象，因为这可能推迟求值，甚至重复求值。我们采用最直接的解决方案，即限制规则 #rule-name("Let")，要求 $sigma$ 具有形式 $forall macron(alpha). tau$，或者 $M_1$ 是一个值或变量。

在按名调用的语言中，应用直到需要时才求值，因此在应用前面加一个抽象，不应改变 $M_1 space M_2$ 的求值顺序。实际上需要比较：
$
  kl x_1 = lambda y. kl x_2 = V_1 space V_2 ki M_2 ki [x_1 |-> x_1 space q] M_1 && #h(4em) bold((1)) \
  kl x_1 = kl x_2 = lambda y. V_1 space V_2 ki [x_2 |-> x_2 space q] M_2 ki M_1 && #h(4em) bold((2))
$
$V_1 space V_2$ 的求值顺序得以保持。然而，#sf[Haskell] 语言是按需调用而不是按名调用！因此，应用像按名调用那样推迟求值，但结果是共享的，只归约一次。应用 $V_1 space V_2$ 在 (1) 中只归约一次；而在 (2) 中，$x_2$ 在 $M_2$ 里出现多少次，它就要归约多少次。

如果语言没有副作用，两种情况下的最终结果仍然相同，但就复杂度而言，预期的语义可能已经改变。

#[*相干性*] elaboration 可能因若干原因失败：输入表达式可能不满足我们要求的某个限制；对表达式做 elaboration 时可能出现类型错误；或者某个字典无法构建。如果 elaboration 失败，当然要拒绝程序 $p$。

如果 $p$ 的 elaboration 成功，就应当返回一个项 $sem(p)$，它在 #sf[F] 中是良类型的，并定义了 $p$ 的语义。然而，尽管项是显式类型的，elaboration 结果却可能不唯一！正如下面（§10.2.6）将看到的，给定类型的字典可能有多种构建方式。

可以区分两种情况：最坏的情况是，一个源程序可能展开为几个毫不相干的程序；较好的情况是，elaboration 所能产生的程序全都_等价_，这时称 elaboration 是_相干的_，程序具有确定的语义，由任意一个 elaboration 结果给出。

插几句题外话：程序等价是什么意思？程序等价有几种概念：
- 如果程序有指称语义，两个程序等价就应当是指两者的指称相等。
- 作为特例，有共同归约结果的两个程序肯定应当等价。然而，仅靠这一条一般是不完备的：两个值中可能含有不同的函数，而这些函数应用于等价的参数时，也许总会归约到相同的值。
- 由此引出_观察等价_的概念。把两个表达式放进任意一个结果为可观察类型（例如整数）的（良类型）上下文，如果都无法区分，这两个表达式就是观察等价的。

插话结束。

例如，两种 elaboration 算法如果只是一致地改变了字典的表示（_例如_把记录字段倒序排列），而字典的表示又无法观察，它们就可能是等价的。

回到相干性问题，#sf[Mini Haskell] 中唯一的非确定性来源是字典的 elaboration。因此，为了保证相干性，只需保证同一类型的两个字典_值_总是相等的。这并不是说构建字典只有一种方式，而是说所有方式都等价，因为它们最终都返回同一个字典。

=== 字典的 elaboration

字典的 elaboration 基于 System #sf[F] 的定型规则，但只涉及语言的一个子集。相关的定型规则见#ref(<fig-dict>)。#footnote[译注　按#ref(<fig-mh-syntax>) 的语法，$Q_2$ 仅取遍单个字典类型 $KK space tau$，不能表示剩余的字典箭头类型 $arrow(Q) => Q$。因此原文的规则 #rule-name("D-App") 无法为接受多个（$n >= 2$）字典参数的字典构造函数（如#ref(<fig-dict-algo>) 规则 #rule-name("D-OVar-Inst") 所示）定型；与#ref(<fig-mh-elab>) 中的规则 #rule-name("OApp") 类似，此处应将 $Q_2$ 推广为 $sigma$（或 $arrow(Q) => Q$）。]然而，elaboration 与类型推断有显著不同，因为判断
$Gamma tack q : Q$ 的输入是类型 $Q$，要推断的是字典表达式 $q$。这个判断可以读作：在类型环境 $Gamma$ 中，字典表达式 $q$ 可以构造出类型为 $Q$ 的字典。与类型推断一样，为定型规则找到合适的语法制导表述，就可以简化字典的 elaboration，只不过这里由所期望的字典类型的结构来制导，而不是由表达式的结构来制导。

#fig(caption: [字典的定型规则])[
  #rules(
    rule(name: "D-OVar", $x : sigma in Gamma$, $Gamma tack x : sigma$),
    rule(name: "D-Inst", $Gamma tack q : forall alpha. sigma$, $Gamma tack q space tau : [alpha |-> tau] sigma$),
    rule(name: "D-App", $Gamma tack q_1 : Q_1 => Q_2$, $Gamma tack q_2 : Q_1$, $Gamma tack q_1 space q_2 : Q_2$),
  )
] <fig-dict>

#fig(caption: [字典的算法式定型规则])[
  #rules(rule(name: "D-OVar-Inst",
    $z : forall arrow(beta). P_1 => dots P_n => KK space (GG space arrow(beta)) in Gamma$,
    $forall i in 1..n, space Gamma tack q_i : [arrow(beta) |-> g] P_i$,
    $Gamma tack z space g space arrow(q) : KK space (GG space g)$))
  #rules(
    rule(name: "D-Proj", $u : forall alpha. KK' space alpha => KK space alpha in Gamma$, $Gamma tack q : KK' space tau$,
      $Gamma tack u space tau space q : KK space tau$),
    rule(name: "D-Var", $z : KK space alpha in Gamma$, $Gamma tack z : KK space alpha$),
  )
] <fig-dict-algo>

elaboration 也受类型环境中可用绑定的驱动。这些绑定可以是：由实例定义给出的字典构造函数 $z^h$；由类声明给出的字典访问函数 $u^KK$；由局部定型上下文给出的字典参数 $z$。由此可以想到#ref(<fig-dict-algo>) 中的定型规则表述。#footnote[译注　图中 $g$ 表示一列类型实参，$[arrow(beta) |-> g]$ 同时用它们代换相应的类型变量。]

#[*字典值*] 我们首先考虑字典_值_的 elaboration。字典值在不含自由_类型_变量的环境 $Gamma_(arrow(H) arrow(h))$ 中定型，因此规则 #rule-name("D-Var") 不适用。此外，存储在其他字典中的字典，当初必定已经构建过，因此永远不需要规则 #rule-name("D-Proj")。也就是说，只用如下形式的 #rule-name("D-OVar-Inst") 实例就可以构建字典值：
#rules(rule(name: "D-OVar-Inst",
  $z : forall arrow(beta). P_1 => dots P_n => KK space (GG space arrow(beta)) in Gamma_(arrow(h))$,
  $Gamma_(arrow(h)) tack q_i : [arrow(beta) |-> g] P_i$,
  $Gamma_(arrow(h)) tack z space g space arrow(q) : KK space (GG space g)$))
其中前提 $Gamma tack q_i : [arrow(beta) |-> g] P_i$ 本身也以同样的方式递归地构建。这条规则可以读作一个递归定义，其中 $Gamma$ 是常量，$Q$ 是输入，即待构建字典的类型，$q$ 则是输出的字典。如果在 $Gamma$ 中查找 $z : forall arrow(beta). P_1 => dots P_n => KK space (GG space arrow(beta))$ 时没有选择余地，这一读法就是确定的。绑定 $z$ 只能是 $z^h$，即某个类型 $GG space arrow(beta)$ 上的类实例 $h$ 经 elaboration 引入的绑定。#footnote[译注　原文作“at type $Gamma arrow(beta)$”，应为 $GG space arrow(beta)$。]因此，只要_实例定义从不重叠_，$z^h$ 就是唯一确定的；如果递归地每个 $q_i$ 都是唯一的，那么 $z space g space arrow(q)$ 也是唯一的。在这一假设下，elaboration 总是唯一的，因此是相干的。

#definition(name: "重叠的实例")[
  _类 #text(style: "normal")[#sf[K]] 的两个实例_
  $sans("inst") forall arrow(beta)_1. space arrow(P)_1 => KK space (GG_1 space arrow(beta)_1) space {r_1}$
  _与_ $sans("inst") forall arrow(beta)_2. space arrow(P)_2 => KK space (GG_2 space arrow(beta)_2) space {r_2}$
  _重叠，如果类型方案 $forall arrow(beta)_1. KK space (GG_1 space arrow(beta)_1)$ 和 $forall arrow(beta)_2. KK space (GG_2 space arrow(beta)_2)$ 有共同的实例，_
  #text(style: "normal")[即] _在当前设定中，如果 $GG_1$ 和 $GG_2$ 相等。_#footnote[译注　原文中两个实例的定型上下文都写作 $arrow(P)$，类型方案写作 $forall arrow(beta)_1. KK space (GG_1 space g_1)$ 和 $forall arrow(beta)_2. KK space (GG_2 space g_2)$。此处把定型上下文分别记作 $arrow(P)_1$、$arrow(P)_2$，并把 $g_1$、$g_2$ 写作相应实例的类型参数 $arrow(beta)_1$、$arrow(beta)_2$。]
]

重叠的实例必然会造成不相干，因为这意味着对某个类型 $Q$（属于共同实例），可能用两种不同的实现来构建类型为 $Q$ 的字典。

#[*字典表达式*] 字典表达式可以对字典作计算：既可以提取子字典，也可以用作为参数接收的其他字典构建新字典。事实上，在重载的代码中，编译时并不完全知道确切的类型，因此字典必须作为参数传递，超类字典则可以从中提取（实际上必须从中提取，因为我们禁止同时传递一个类及其某个超类的字典）。

字典通常在类型环境 $Gamma_(arrow(H) arrow(h)), Gamma^h$ 中定型，其中 $Gamma^h$ 绑定局部定型上下文，_即_关于作为参数接收的字典的假设
$z : KK' space beta$。因此，规则 #rule-name("D-Proj") 和 #rule-name("D-Var") 现在可能适用，_即_字典的 elaboration 会用到#ref(<fig-dict-algo>) 的全部三条规则。#footnote[译注　原文作“the elaboration of expressions uses the three rules of 10.4”，但这里的三条算法式定型规则处理的是字典，故将 expressions 订正为 dictionaries。]这仍可以读作一个带回溯的证明搜索算法。证明搜索总会终止，因为按“先比较 $tau$ 的高度、再按类继承的逆序比较”的字典序，前提中的 $Q$ 总是严格小于结论中的 $Q$：没有规则适用时，搜索失败；规则 #rule-name("D-Var") 适用时，搜索以一个成功的推导结束；规则 #rule-name("D-Proj") 适用时，从目标 $KK space tau$ 转而搜索前提 $KK' space tau$，类型的高度不变，但 #sf[K] 是 $KK'$ 的超类，即 $KK prec KK'$，按继承关系的逆序，问题变小了；规则 #rule-name("D-OVar-Inst") 适用时，前提要构造类型为 $KK_i space tau_j$ 的字典，其中 $tau_j$ 是 $GG space g$ 的一个类型实参，高度严格更小。#footnote[译注　原文作“$KK' space g$ with $KK' prec KK$”。按本节对超类关系的定义，$KK' prec KK$ 方向相反；这里按规则 #rule-name("D-Proj") 写作从 $KK space tau$ 到 $KK' space tau$，并说明 $KK prec KK'$。原文末句还说 $tau_j$ “is subtype of $g$”，此处译作“$GG space g$ 的一个类型实参”。]

#let gr(x) = text(fill: rgb("#1a9a1a"), x)
#let bl(x) = text(fill: blue, x)
#[*非确定性*] 然而，这时仅仅要求类实例不重叠，已不足以防止非确定性。例如，§10.2.1 的示例定义了两个实例 #gr[EqInt] 和 #gr[OrdInt]，其中后者包含前者的一个实例。因此，类型为 `Eq Int` 的字典既可以直接取 #gr[EqInt]，也可以从 #gr[OrdInt] 中投影出其 `Eq` 子字典，即 `EqOrd Int OrdInt`。#footnote[译注　原文作“a dictionary of type #gr[EqInt] may be obtained … indirectly as #bl[_Eq_] #gr[OrdInt]”，此处把字典类型写作 `Eq Int`，把投影写成 §10.2.1 展开后的代码中的访问函数形式 `EqOrd Int OrdInt`。]事实上，后一种选择可以在编译时归约，与第一种等价。

固定 elaboration 策略可以减少非确定性：只在 $Q$ 形如 $P$ 时，即规则 #rule-name("D-OVar-Inst") 不适用时，才允许使用规则 #rule-name("D-Proj")。不过，既然两条 elaboration 路径等价，多出的灵活性并无害处，对编译器来说，这种自由也许还有用。

#[*elaboration 的例子*] 在 §10.2.1 的示例中，类型环境 $Gamma_(arrow(H) arrow(h))$ 包含以下绑定。每一行先给出示例中的名称，再给出对应的形式记号和类型。
$
  #bl($sans("equal")$) & eq.delta u_(e q u a l) & quad : quad & forall alpha. italic("Eq") space alpha => alpha -> alpha -> sans("bool"), \
  #gr($sans("EqInt")$) & eq.delta z_(E q)^(I n t) & : quad & italic("Eq") space sans("int") \
  #gr($sans("EqList")$) & eq.delta z_(E q)^(L i s t) & : quad & forall alpha. italic("Eq") space alpha => italic("Eq") space (sans("List") alpha) \
  \
  #gr($sans("EqOrd")$) & eq.delta u_(E q)^(O r d) & : quad & forall alpha. italic("Ord") space alpha => italic("Eq") space alpha \
  #bl($sans("lt")$) & eq.delta u_(l t) & : quad & forall alpha. italic("Ord") space alpha => alpha -> alpha -> sans("bool")
$
展开 `search` 函数体中的 `equal` 调用时，需要在局部上下文 `X, OrdX : Ord X` 中推断类型为 `Eq X` 的字典，所得表达式是 `EqOrd X OrdX`。用形式记号，令 $Gamma = Gamma_(arrow(H) arrow(h)), alpha, z : italic("Ord") space alpha$。#footnote[译注　原文写作 $Gamma_0, alpha, z : italic("Ord") space alpha$，$Gamma_0$ 即上面的 $Gamma_(arrow(H) arrow(h))$。原文前一句说要“为 #gr[EqOrd] $X$ #gr[OrdX] 推断一个字典”，此处译作推断类型为 `Eq X` 的字典、所得表达式为 `EqOrd X OrdX`。]#gr[EqOrd] 对应 $u_(E q)^(O r d)$，推导如下。#footnote[译注　原文把投影规则的第一个前提误排成含两个类型标记的判断 $Gamma tack z : u_(E q)^(O r d) : italic("Ord") space alpha -> italic("Eq") space alpha$，并标为 #rule-name("D-OVar-Inst")。这里按#ref(<fig-dict-algo>) 写成访问函数在环境中的绑定。]
#rules(rule(name: "D-Proj",
  $u_(E q)^(O r d) : forall beta. italic("Ord") space beta => italic("Eq") space beta in Gamma$,
  rule(name: "D-Var", $Gamma tack z : italic("Ord") space alpha$),
  $Gamma tack u_(E q)^(O r d) space alpha space z : italic("Eq") space alpha$))

== #sf[Mini Haskell] 的类型推断

我们对 #sf[Mini Haskell] 的表述是显式类型的。我们的类型系统仍与 #sf[ML] 类似，类型方案不是一等公民，因此可以省略一部分类型信息。但能省略多少？类声明既定义了字典的结构（一个记录类型定义及其访问函数），又定义了重载符号的类型方案。推断类型方案超出了 ML 式类型推断的能力，所以类声明必须保持显式。实例定义会转换为递归的多态定义，在 #sf[ML] 中这需要类型方案标注，所以实例定义也必须保持显式。幸运的是，其余的核心语言表达式，即实例定义的体和程序最后的表达式，都可以是隐式类型的。

例如，前面的示例程序可以更简洁地重写如下。
```
class Eq (X)  { equal : X -> X -> Bool }
inst Eq (Int)  { equal = primEqInt }
inst Eq (Char) { equal = primEqChar }
inst Lam(X) Eq (X) => Eq (List (X))
  { equal = lam(l_1) lam(l_2) match l_1, l_2 with
      | [],[] -> true | [], _ | _, [] -> false
      | h_1::t_1, h_2::t_2 -> equal h_1 h_2 && equal t_1 t_2 }
class Eq (X) => Ord (X) { lt : X -> X -> Bool }
inst Ord (Int) { lt = (<) }
let rec search x l = match l with [] -> false | h::t -> equal x h || (lt h x && search x t)
let b = search 1 [1; 2; 3];;
```
缺失的类型信息可以通过类型推断重建。#footnote[译注　此处按 §10.2.1 的源程序订正列表相等的方法名、模式分支和有序搜索的递归条件，并省去 `search` 的显式类型实参。]

#[*类型推断*] #sf[Mini Haskell] 的类型推断思路是：字典类型 $KK space tau$ 只能出现在类型方案中，不能出现在类型中，因此可以把它看作一个类型约束，表示_“存在一个类型为 $KK space tau$ 的字典”_。#footnote[译注　原文此处写作 $KK space alpha$，与所讨论的 $KK space tau$ 不一致。]也就是说，我们可以把类型方案 $forall arrow(alpha). arrow(P) => tau$ 读作约束类型方案
$forall arrow(alpha)[arrow(P)]. tau$，其中 $arrow(P)$ 看作类型谓词，不妨称为字典谓词。因此，我们为约束加上字典谓词：
$ C ::= dots | KK space tau $
对于 ground type $gt$，约束 $KK space gt$ 成立，当且仅当能在包含所有类声明和实例声明的初始环境 $Gamma_(arrow(H) arrow(h))$ 中构造一个类型为 $KK space gt$ 的字典。形式上，这要求存在字典表达式 $q$，使得 $Gamma_(arrow(H) arrow(h)) tack q : KK space gt$。于是类成员约束的可满足性如下（右侧是其展开形式）：#footnote[译注　原文右侧前提中的字典误作 $rho$，应为 $q$。]
#rules(
  rule(name: "Instance", $KK space phi.alt tau$, $phi.alt tack KK space tau$),
  rule(name: "Instance", $Gamma_(arrow(H) arrow(h)) tack q : KK space phi.alt tau$, $phi.alt tack KK space tau$),
)
我们借助蕴涵对类成员约束作推理。对每个类声明 $sans("class") KK_1 space alpha, dots KK_n space alpha => KK space alpha space {rho}$，我们有：
#tagged([*(K1)*], $KK space alpha forces KK_1 space alpha and dots KK_n space alpha$)
借助这条规则，可以把任意简单约束集化为典范的约束集。

#proof[
  设 $phi.alt tack KK space alpha$，_即_由规则 #rule-name("Instance")，对某个字典 $q$ 有 $Gamma_(arrow(H) arrow(h)) tack q : KK space (phi.alt alpha)$。由 $Gamma_(arrow(H) arrow(h))$ 中的类声明，我们知道 $KK space alpha$ 是一个记录类型定义，包含类型为 $KK_i space alpha$ 的字段 $u_(KK_i)^KK$。因此，字典值 $q$ 包含类型为 $KK_i space (phi.alt alpha)$ 的字段值。所以，对所有 $1..n$ 中的 $i$ 有 $phi.alt tack KK_i space alpha$，这蕴涵
  $phi.alt tack KK_1 space alpha and dots KK_n space alpha$。
]

对每个实例定义 $sans("inst") forall arrow(beta). KK_1 space beta_1, dots KK_p space beta_p => KK space (GG space arrow(beta)) space {r}$，我们有
#tagged([*(K2)*], $KK space (GG space arrow(beta)) equiv KK_1 space beta_1 and dots KK_p space beta_p$)
借助这条规则，可以把任何类约束分解为简单约束（_即_形如 $KK space alpha$ 的约束）的合取。

#proof[
  令 $h$ 为上述实例定义。我们分别证明两个方向。#footnote[译注　原文混用了 $z_h$ 和 $x_h$。下文统一用 $z_h$ 表示实例的字典构造函数，按判断的结果类型在 $phi.alt arrow(beta)$ 处实例化。]

  _情形 $⫣$_：设对 ${1, dots p}$ 中的 $i$ 有 $phi.alt tack KK_i space beta_i$。由规则 #rule-name("Instance")，对每个 $i$，存在字典 $q_i$ 使得 $Gamma_(arrow(H) arrow(h)) tack q_i : KK_i space (phi.alt beta_i)$。因此，$Gamma_(arrow(H) arrow(h)) tack z_h space (phi.alt arrow(beta)) space q_1 dots q_p : KK space (GG space (phi.alt arrow(beta)))$，_即_由规则 #rule-name("Instance") 得 $phi.alt tack KK space (GG space arrow(beta))$。

  _情形 $forces$_：设 $phi.alt tack KK space (GG space arrow(beta))$，_即_存在字典 $q$ 使得 $Gamma_(arrow(H) arrow(h)) tack q : KK space (GG space (phi.alt arrow(beta)))$。由定型的反演（以及实例声明互不重叠），构建这样的字典的唯一方式是应用 $z_h$。因此，$q$ 必定具有形式 $z_h space (phi.alt arrow(beta)) space q_1 dots q_p$，其中 $Gamma_(arrow(H) arrow(h)) tack q_i : KK_i space (phi.alt beta_i)$。由规则 #rule-name("Instance")，这意味着对每个 $i$ 有 $phi.alt tack KK_i space beta_i$，这蕴涵 $phi.alt tack KK_1 space beta_1 and dots KK_p space beta_p$。
]

注意，在开放世界假设下（即以后可能添加新的实例子句），等价 (K2) 仍然成立，因为将来添加的实例定义不能与已有的重叠。

如果类实例可以重叠，$forces$ 方向就不再成立；此时重写规则
$ KK space (GG space arrow(beta)) --> KK_1 space beta_1 and dots KK_p space beta_p $
仍然可靠（逆向蕴涵成立，因此推断出的 typing 仍可靠），但不完备（类型推断可能漏掉一些 typing）。

我们还使用如下等价。对每个类 #sf[K] 和每个类型构造子 #sf[G]，如果 #sf[G] 上没有 #sf[K] 的实例，则：
#tagged([*(K3)*], $KK space (GG space arrow(beta)) equiv fls$)
借助这条规则，一旦出现形如 $KK space (GG space g)$ 的约束，而 #sf[G] 上没有 #sf[K] 的实例，就可以立即报告失败。

#proof[
  $⫣$ 方向是重言式，因此只需证明 $forces$ 方向。用反证法。设 $phi.alt tack KK space (GG space arrow(beta))$。这蕴涵存在一个字典 $q$ 使得 $Gamma_(arrow(H) arrow(h)) tack q : KK space (GG space (phi.alt arrow(beta)))$。于是，$Gamma$ 中必定有某个 $z_h$，其类型方案具有形式 $forall arrow(beta). arrow(P) => KK space (GG space arrow(beta))$，_即_必定存在类 #sf[K] 在 #sf[G] 上的一个实例。
]

注意，在开放世界假设下，这一等价只剩下逆向蕴涵：#sf[G] 上没有 #sf[K] 的实例时，重写规则 $KK space (GG space arrow(beta)) --> fls$ 仍是可靠的，但不完备。

现在，类型推断所需的一切都已齐备。约束生成不变：见#ref(<fig-cg-sch>)。一个约束类型方案总可以写成 $forall macron(alpha)[P_1 and P_2]. tau$，其中 $ftv(P_1) subset.eq macron(alpha)$ 且 $ftv(P_2) fresh macron(alpha)$。#footnote[译注　原文前者写作 $in$。]于是可以把约束 $P_2$ 外提到外围上下文（如果有的话），只剩下 $P_1$，从而得到一个带定型上下文 $arrow(P)$ 的良构类型方案 $forall arrow(alpha). arrow(P) => tau$。

要检查程序 $arrow(H) space arrow(h) space a$ 是否良类型，必须检查每个表达式 $a^h$ 以及表达式 $a$，看它们在各自作 elaboration 的环境中是否都是良类型的。这相当于检查：
- $Gamma_(arrow(H) arrow(h)), Gamma^h tack a^h : tau^h$，其中 $tau^h$ 是给定的。即
  $sans("def") Gamma_(arrow(H) arrow(h)), Gamma^h sans("in") sch(a^h) prec.eq tau^h equiv tru$ 成立；
- 对某个 $tau$ 有 $Gamma_(arrow(H) arrow(h)) tack a : tau$。即
  $sans("def") Gamma_(arrow(H) arrow(h)) sans("in") exists alpha. sch(a) prec.eq alpha equiv tru$ 成立。

然而，仅做类型检查是不够的：类型重建还应当返回显式类型项 $M$，满足 $Gamma tack a leads M : tau$。再对 $M$ 做 elaboration，就得到 System #sf[F] 项 $N$。

#[*类型重建*] 类型重建可以按 §9.3.4 所述进行，即在求解过程中保留 persistent constraint。与 #sf[ML] 中一样，程序可能有多种重建方式；为此，可以要求显式类型的项具有典范形式，并且是 principal 的。

#[*相干性*] 源语言采用隐式类型时，从源语言到 System #sf[F] 代码的 elaboration，就是先做类型重建，再对显式类型项作 elaboration。

因此，即使显式类型项的 elaboration 是相干的，隐式类型项的 elaboration 也未必如此。潜在的问题有两个：
- 语言具有主约束类型方案，但 elaboration 要求无约束的类型方案。
- 非主的类型重建可能掩盖歧义，使其漏检。

#[*顶层未消解的约束*] 我们对类声明和实例定义施加的限制，保证了类型系统具有主约束类型方案（以及主类型重建）。

然而，这并不意味着存在主的_无约束_类型方案。例如，设主约束类型方案是 $forall alpha[KK space alpha]. alpha -> alpha$，而类型环境包含类 #sf[K] 的两个实例 $KK space GG_1$ 和 $KK space GG_2$。这个类型方案的无约束实例有 $GG_1 -> GG_1$ 和 $GG_2 -> GG_2$，而 $forall alpha. alpha -> alpha$ 肯定不是。两个选择都不是主的；更糟的是，两者展开后的表达式语义不同，并不等价。这种情况下 elaboration 应当失败。

这个问题可能在 $Gamma_(arrow(H) arrow(h))$ 中检查最终表达式 $a$ 的类型时出现，此时要求得到无约束的类型方案 $forall alpha. tau$。检查实例定义 $h$ 的体时也可能出现，此时要求在 $Gamma_(arrow(H) arrow(h))$ 中有一个显式类型方案 $forall arrow(beta)[arrow(Q)]. tau$，或者等价地，在 $Gamma_(arrow(H) arrow(h)), arrow(beta), arrow(Q)$ 中有一个类型 $tau$。例如，考虑：
```
class Num (X) { 0 : X, (+) : X -> X -> X }
inst Num Int { 0 = Int.(0), (+) = Int.(+) }
inst Num Float { 0 = Float.(0), (+) = Float.(+) }
let zero = 0 + 0;
```
_zero_ 或 _zero_ + _zero_ 的类型是 $forall alpha[italic("Num") space alpha]. alpha$，而 _Num_ $X$ 有若干可能的类实例，因此程序的语义是不确定的。另一个例子是：
```
class Readable (X) { read : descr -> X }
inst Readable (Int) { read = read_int }
inst Readable (Char) { read = read_char }
let v = read (open_in())
```
$v$ 的约束类型方案是 $forall alpha[italic("Readable") space alpha]. alpha$，而类 `Readable` 有多个可选实例。#footnote[译注　原文类型中多写了一层 `unit ->`。这里 `open_in()` 已经被调用并将结果交给 `read`，因此 $v$ 不是函数；带这一层箭头的类型对应 `fun () -> read (open_in())`。]这个程序也被拒绝。

#[*不可访问的约束变量*] 在前面的例子中，不相干性源于必须推断出无约束的顶层类型方案。类型方案中的_孤立_约束也会带来类似的问题。例如，设
$sans("let") x = a_1 sans("in") a_2$ 展开为
$sans("let") x : forall alpha[KK space alpha]. sans("int") -> sans("int") = N_1 sans("in") N_2$。$N_2$ 中每次应用 $x$，都会留下一个未消解的约束 $KK space alpha$，其中 $alpha$ 是新鲜的，因为该应用的参数和上下文都不能确定类型参数 $alpha$ 的值。然而，在 $N_1$ 能够执行之前，必须给出一个类型为 $KK space tau$ 的字典。

$N_2$ 中也可能根本没有用到 $x$，这时表达式的所有 elaboration 也许都是相干的。但我们仍可以报错，因为一个无法使用的局部定义肯定没有用处，很可能是程序员的错误。而且，这样可以直接在定义处报错，不必等到每次使用 $x$ 时再报错。

#[*开放世界的观点*] 如果未消解或孤立约束 $KK space alpha$ 中的类 #sf[K] 只有唯一的实例 $KK space GG$，问题在形式上就消失了，因为所有可能的类型重建都是相干的。

然而，出于模块化的考虑，我们可能仍不接受这种情况，因为再加入一个不重叠的、_正确的_实例声明，就会使程序变得有歧义。

形式上，这相当于要求：不仅程序的当前形式必须是相干的，用良类型的类定义对它作任何可能的扩展之后，也必须是相干的。这就是_开放世界_的观点。

#[*主类型重建的重要性*] 不相干性的一个来源是某个类约束仍未确定。选用某个（通常是任意选取的）较不一般的 elaboration，可能会掩盖这个问题，但源程序仍是不相干的。因此，要检测出语义有歧义的程序，类型重建必须是主的。程序仍然可以特化，但只能在证明其相干之后。这种自由实际上对优化可能非常有用。例如考虑程序
```
let twice = lam(x) x + x in twice (twice 1)
```
其主类型重建是：
```
let twice : All(X) [ Num X ] X -> X = Lam(X) [Num X] lam(x) x + x in
  twice Int (twice Int 1)
```
这个程序是相干的。#footnote[译注　原文把上一行的右括号排在了 `1` 之前，按源项的嵌套调用订正。]它自然地展开为
```
let twice X NumX = lam(x : X) x (plus NumX) x in
  twice Int NumInt (twice Int NumInt 1)
```
然而，它也可以展开为
```
let twice = lam(x : Int) x (plus NumInt) x in twice (twice 1)
```
从而避免了 `twice` 的泛化；此外，重载应用 _plus_ #gr[NumInt] 现在可以静态归约，得到：
```
let twice = lam(x : Int) x Int.(+) x in twice (twice 1)
```

#[*按返回类型重载*] 前面所有有歧义的例子都是按返回类型重载的：例如在 $0 : X$ 中，值 0 的重载类型不受任何参数约束；在 #bl[read] : _descr_ $-> X$ 中，无论参数是什么类型，返回类型都确定不下来。

为了避免这种情况，Odersky et al. 建议禁止按返回类型重载：要求类 $KK space alpha$ 的重载符号具有形如 $alpha -> tau$ 的类型。按照这一要求，上面的例子都会遭到拒绝。

事实上，除了前面的限制，只要再禁止按返回类型重载，就足以保证所有良类型程序都是相干的。此外，这时还可以直接为无类型程序给出语义（当然与通过 elaboration 得到的语义一致）。许多有趣的重载例子实际上都属于这个受限子集。然而，人们发现按返回类型重载在一些场合也很有用；#sf[Haskell] 就允许这样做，并用默认规则来消除歧义。这在 #sf[Haskell] 社区中仍是一个有争议的设计选择。

== #sf[Mini Haskell] 的变体 <gloss-concretization>

#[*改变字典的表示*] 调用类 #sf[K] 的重载方法 $u$，会展开为应用 $u space q$，即把 $u$ 应用于类 #sf[K] 的字典表达式 $q$。函数 $u$ 和字典的表示都在类 #sf[K] 的 elaboration 中定义，调用处不需要知道。这为字典的表示留下了一定的灵活性。例如，我们用记录来表示字典，其实用元组也足够了。

更进一步，字典不必包含方法本身，只需包含足以恢复方法的信息。例如，可以用一棵证明字典存在的推导树代替字典。这棵推导树可以用简洁的形式表示，代替字典本身四处传递，到了调用处再加以解释，分派到方法的适当实现。Furuse (2003b) 采用了这样的方法。

这种表示的改变也可以优雅地解释为对字典的一种保类型编译，称为 concretization，见 Pottier 和 Gauthier (2006)。它与去函数化有几分相似，也要求目标语言配备 GADT。#footnote[译注　原文把 GADT 展开为 Guarded Abstract Data Types；Pottier 与 Gauthier 所用的术语是 guarded algebraic data types，即第 6 章的广义代数数据类型。]

#[*多参数类型类*] 为了支持多参数类型类，我们可以把类定义的语法扩展如下：
$ sans("class") arrow(P) => KK space arrow(alpha) space {rho} $
其中 $arrow(P)$ 的自由变量必须由 $arrow(alpha)$ 绑定。当前框架很容易扩展到多参数类型类。例如，元素类型为 $E$ 的容器（Collection）可以用类型 $C$ 表示，定义如下：
```
class Collection C E { find : C -> E -> Option(E), add : C -> E -> C }
inst Collection (List X) X { find = List.find, add = lam(c)lam(e) e::c }
inst Collection (Set X) X { ... }
```
然而，类 _Collection_ 没有表达出我们的本意：容器应当是同质的，即元素都属于同一类型。事实上，我们可以定义：
```
let add2 c x y = add (add c x) y
add2 : All(C, E, E') Collection C E, Collection C E' => C -> E -> E' -> C
```
这个定义允许同一个容器接受两种类型的元素。虽然我们一般不这样使用容器，但上述类声明并未排除这种可能。#footnote[译注　原文此处作“This is accepted assuming that collections are heterogeneous. Although, this is unlikely the case, no contradiction can be assumed.”，表述不甚通顺，此处按大意译出。]如果只会提供同质容器的实例，这个类型就过于一般。使用容器时常常会留下未消解的类型参数，而只要告诉系统每个容器的元素类型是唯一的，这些参数就能确定下来。

解决办法是添加一个_函数依赖_，声明容器类型 `C` 决定其元素类型 `E`。
```
class Collection C E | C -> E { ... }
```
于是，由于 $C$ 决定 $E$，同一个 $C$ 的两个元素类型 $E$ 和 $E'$ 必须相等。函数依赖还减少了实例声明之间的重叠，#footnote[译注　原文作“overlapping between class declarations”（类声明之间的重叠）。重叠是就实例而言的，此处译作“实例声明之间的重叠”。]因为一个类有意义的实例变少了。因此，一些在无法表达函数依赖时必须拒绝的例子，现在也可以接受了。

#[*关联类型*] 关联类型是函数依赖的一种替代方案，它允许类声明自己的_类型_函数。相应地，实例定义除了为重载符号提供值，还必须为所有关联类型提供定义。

例如，_Collection_ 类变成一个带关联类型定义的单参数类：
```
class Collection C {
  type E : *
  find : C -> E -> Option E
  add : C -> E -> C
}
inst Eq X => Collection (List X) {type E = X, ... }
inst Eq X => Collection (Set X)  {type E = X, ... }
```
关联类型提高了类型类的表达力。#footnote[译注　按上一例的函数依赖 `C -> E`，应以容器 `C` 为类参数，用关联类型给出 `E`。原文颠倒了这两者，列出的两个实例也因而有相同的头部。]

#[*重叠的实例*] 在实践中，人们可能希望有重叠的实例！这似乎与“重叠实例会导致不相干”相矛盾。例如，可以在元素上有序关系的前提下提供集合的泛型实现，同时为位集提供一个更高效的版本。如果允许重叠实例，就需要进一步的规则来消除重载消解的歧义，并保持相干性，例如采用优先级规则。一种有趣的消解策略是让最具体的匹配优先。

然而，这样一来，语义就依赖于特定的消解策略，变得更加脆弱。有关讨论见 Jones et al. (1997)，较新的提议见 Morris 和 Jones (2010)。例如，定义：
```
inst Eq(X) { equal = (=) }
inst Eq(Int) { equal = primEqInt }
```
展开后可能同时创建一个泛型字典和一个特化字典。
```
let Eq X : Eq X = { equal = (=) }
let EqInt : Eq Int = { equal = primEqInt }
```
这样，#gr[EqInt] 和 #bl[_Eq_] _Int_ 的类型都是 #bl[_Eq_] _Int_，但两个字典的实现不同。

#[*较难取消的限制*] 我们对类型类的定义作了若干限制。其中一些可以取消，代价只是增加一些尚可接受的复杂性；另一些即使放宽在理论上说得通，在实践中也会带来严重困难。

例如，如果把类型方案中的约束从形如 $KK space alpha$ 放宽为形如 $KK space tau$，就会影响语言的许多方面，而且要保证约束求解和字典的 elaboration 都能终止，也会困难得多。

如果允许形如 $sans("inst") forall arrow(beta). space arrow(P) => KK space tau space {r}$#footnote[译注　原文误将方法记录写作行类型 ${rho}$。]的类实例，其中 $tau$ 是 $GG space g$ 而不仅仅是 $GG space arrow(beta)$，就很难检查类实例是否互不重叠。

== modular implicits：类型类的一种替代 <gloss-modular-implicits>

本节我们介绍 #sf[OCaml] 中类型类的一种替代，称为 modular implicits。

==== modular implicits 的由来

类型类实例会展开为由值组成的字典。Dreyer et al. (2007) 由此注意到，可以用 #sf[ML] 的模块和函子来表示和构建类型类的实例，从而在 #sf[ML] 中模拟 #sf[Haskell] 的类型类，只是所有信息都是显式的，_即_写出的就是展开后的代码。#footnote[译注　原文作“the #sf[ML] modules and functions”，此处按 #sf[ML] 模块系统的术语译作“模块和函子”（functors）。]

术语_隐式值_指一种由类型构建值的机制。为此，首先要有办法填充一个定义环境，之后才能利用其中的定义，根据类型构建隐式值。也就是说，有些值应当根据其类型来补全，程序可以为这些值引入隐式或显式的占位符。

隐式值最早在 #sf[Scala] 语言中用于隐式转换。后来 Oliveira et al. (2010) 意识到，隐式值实际上可以模拟 #sf[Haskell] 风格的类型类。这一思想后来脱离 #sf[Scala] 得到进一步发展 (Oliveira et al., 2012)，最近又在隐式演算 COCHIS 中得到形式化 (Schrijvers et al., 2017)。

White et al. (2014) 指出，在 #sf[OCaml] 中，把类型类编码为隐式模块，其实比编码为隐式值更为恰当。他们探索了这样一种机制，称为 modular implicits，并在 #sf[OCaml] 的一个原型扩展中加以实现。这个原型虽然很有前景，却一直搁置，直到最近 modular implicits 才重新受到关注。

==== modular implicits 的分解

#sf[OCaml] 中的 modular implicits，就是使用隐式的_模块_值，而不是隐式的_表达式_值。按这种观点，源程序中的隐式模块应当展开为显式模块。不过，modular implicits 展开到的目标语言仍是 #sf[OCaml] 的一个扩展，称为 modular explicits；展开之后，程序就可以像普通的 #sf[OCaml] 代码那样编译。

更确切地说，modular implicits 的设计可以分解为三步：
- _modular explicits_：模块系统的一个扩展，加入了依赖模块的函数，使核心语言与模块子语言之间的交互更方便。
- _隐式模块_（implicit modules）：利用预先声明的隐式模块数据库和模块应用，根据签名推断出模块。
- _modular implicits_：推断出传给核心语言一等函数的模块参数。难点在于隐式模块的 elaboration 与核心语言类型推断之间的交互。

modular implicits 的 elaboration 当然应当是可靠的，_即_展开后的模块在其上下文中应当是良类型的。elaboration 还应当是相干的，_即_只有所有可能的 elaboration 都观察等价时才成功，从而保证语义良定义。

#[*相干性*] 相干性当然是不可判定的，但可以近似。一个简单的近似是：要求每个隐式模块只有唯一的模块表达式。推断出的模块表达式中，只会出现已声明为可隐式使用的模块及其应用，因此这一限制并不算过分。

不过，为了支持 applicative functor，模块系统已经在近似地跟踪模块身份。可以复用这一机制来接受更多相干的情形：如果两个模块表达式不同，但类型检查能证明两者其实是同一个模块的别名，那么这两个表达式就是等价的，不会引起相干性问题。

#[*类型推断与模块 elaboration 之间的交互*] 借助局部模块绑定或依赖模块的函数，模块可以出现在核心层表达式中，因此模块的签名可能依赖于表达式的类型；反过来，表达式的类型显然依赖于模块的签名。因此，elaboration 与核心语言的类型推断相互依赖。

为了协调这些依赖，可以强制类型推断按某种顺序进行，_例如_使用双向定型，或者像 #sf[OCaml] 处理多态方法和多态函数参数那样，使用 let-directional typing，由 let 绑定决定推断方向。

不过，O’Brien et al. (2025) 提出的 omnidirectional type inference 或许是最好的办法。

==== 原型

支持 modular explicits 的 #sf[OCaml] 实验版本可以如下安装：
```sh
opam repo add modular-variants git+https://github.com/samsa1/modular-compiler-variants.git
opam switch create modular-implicits \
  --repos modular-variants,default 5.5.0+dev+modular-implicits
```
它完整地实现了 modular explicits。然而，modular implicits 的实现仍在进行中，尚不完整：elaboration 目前限于带非参数化抽象类型的模块；目前用语法相等而不是模块身份来检查相干性；终止性检查器的能力仍然有限；与核心语言的交互也还没有协调好，在很大程度上依赖于类型推断的顺序。

下面的例子都是在这个原型中运行的。

=== 依赖模块的函数

#sf[OCaml] 已经支持一等模块，_即_可以把模块打包成一等值，作为参数传给核心语言的函数。相关构造为
- (*module* P : S)，其中 $P$ 是一个模块路径，$S$ 是其签名；该构造把模块 $P$ 打包为类型为 (*module* S) 的核心层值。
- *let module* X = (*val* v : S) *in* $e$ 将类型为 (*module* S) 的一等模块值 $v$ 解包，并在 $e$ 中把所得模块绑定到签名为 $S$ 的 $X$。
- *fun* (*module* X : S) $-> e$ 是 *fun* x $->$ *let module* X = (*val* x : S) *in* $e$ 的简写。
- 如果从上下文可以得知签名 $S$，则可以省略 $S$。

一等模块类型 (*module* S) 的签名 $S$ 实际上必须解析为一个名字路径：要么是路径 $P$，要么是带 *with* 约束的路径，形如
P *with type* $(t_i = tau_i)^(i in I)$。这样就可以方便地把 (*module* S) 当作核心类型来操作。

函数 *fun* (*module* X : S) $-> e$ 以一等模块为参数，其类型形如 (*module* S) $-> tau$。因此，$tau$ 不能引用 $X$ 中定义的类型 $t$，即不能写 $X.t$。modular explicits 为 #sf[OCaml] 加入了依赖模块的函数，允许这种依赖。这时，*fun* (*module* X : S) $-> e$ 的类型是依赖模块的箭头 (*module* X : S) $-> tau$，其中 $X$ 可以出现在 $tau$ 中。#footnote[译注　本小节按 #sf[OCaml] 的实际语法及下文简短记号的说明订正了几处构造。原文分别写作：*let module* X = (*val* v : *module* S) *in* $e$；*fun* (X : *module* S) $-> e$，并说它是 *fun* x $->$ *let* X = (*val* x : S) *in* $e$ 的简写；接受一等模块的函数及依赖模块的函数也写作 *fun* (X : *module* S) $-> e$；依赖模块的箭头写作 (X : *module* S) $-> tau$。]

另一种更简短的语法是：
- *fun* {X : S} $-> e$ 表示依赖模块的函数 *fun* (*module* X : S) $-> e$，
- {X : S} $-> tau$ 表示依赖模块的箭头 (*module* X : S) $-> tau$，
- $e$ {P} 表示依赖模块的应用 $e$ (*module* P)。

不过要注意，记号必须一致：依赖模块的函数如果用简短记号声明，应用时也应当用简短记号。

=== modular implicits 的应用示例

下面的例子用 modular implicits 模拟了类型类所支持的特设而有结构的重载。

==== 模拟 stringable 类型类 #h(1fr) #text(weight: "regular")[（源代码 #link("https://pauillac.inria.fr/~remy/mpri/stringable.ml")[`stringable.ml`]）]

可转为字符串（stringable）的值是类型类最简单的例子之一。借这个例子，可以介绍用 modular implicits 编码类型类的模式。

stringable 模块定义一个类型 $t$，以及一个把类型 $t$ 的值转换为字符串的函数 `to_string`。我们首先定义 stringable 模块的类型：
```ocaml
module type Stringable = sig type t val to_string : t -> string end
```
标准库的模块 `Int` 和 `Bool` 已经满足这个接口。我们声明这两个模块可以隐式使用：
```ocaml
module implicit Int = Int
module implicit Bool = Bool
```
字符串模块没有这样的函数，我们来加一个：
```ocaml
module implicit String = struct include String let to_string s = s end
```
_重载_函数#footnote[按照约定，重载函数的标识符以字符 `_` 结尾，提醒读者它期望一个隐式模块作为参数。（这也可以避免遮蔽不带下划线的同名标识符。）] `to_string_` 不过是一个依赖模块的函数，它期望一个签名为 `Stringable` 的_隐式_模块参数，并返回其 `to_string` 实现：
```ocaml
let to_string_ ?{X : Stringable} x = X.to_string x
```
我们写 `?{X : Stringable}` 而不是 `{X : Stringable}`，表示模块参数是隐式的。现在，同一个函数可以分别应用于整数、字符串和布尔值。#footnote[译注　原文作“apply it both to integers and booleans”，此处按下例补上字符串。]
```ocaml
let hellows = [ to_string_ 1; to_string_ "hellow"; to_string_ true; ]
```
展开后的代码将是#footnote[译注　原代码中第三个元素写作 `to_string ?{Bool} true`，漏了下划线，此处按前两个元素订正为 `to_string_`。]
```ocaml
let hellows = [ to_string_ ?{Int} 1; to_string_ ?{String} "hellow"; to_string_ ?{Bool} true; ]
```
这里，参数外面的花括号表示显式地传递隐式参数。有了 `to_string_`，很容易定义一个重载函数 `show_`，把参数的字符串表示打印到 stdout：
```ocaml
let show_ ?{X : Stringable} (x : X.t) = print_endline (to_string_ x)
```
可以定义一个函子，把 stringable 能力提升到 stringable 类型的序对上：给定两个 stringable 模块 `X` 和 `Y`，它返回类型 `X.t * Y.t` 的 stringable 模块。#footnote[译注　本节按作者配套的 `stringable.ml` 订正以下两个函子：原代码中 `Stringable_Pair` 和 `Stringable_List` 的参数写作隐式参数 `?{X : Stringable}`、`?{Y : Stringable}`，此处按该文件分别改为 `{X : Stringable} {Y : Stringable}` 和 `(X : Stringable)`，并在结构体中加入 `module implicit X = X`（和 `module implicit Y = Y`），将参数显式纳入隐式模块的搜索范围；原代码中的 `(string_ y)` 订正为 `(to_string_ y)`；`String.concat "; " List.map (…) l` 补上了 `List.map (…) l` 外的括号。]
```ocaml
module implicit Stringable_Pair {X : Stringable} {Y : Stringable}
  : Stringable with type t = X.t * Y.t = struct
  module implicit X = X
  module implicit Y = Y
  type t = X.t * Y.t
  let to_string ((x, y) : t) = Printf.sprintf "(%s, %s)" (to_string_ x) (to_string_ y)
end
```
类似地，我们把 stringable 能力扩展到列表：
```ocaml
module implicit Stringable_List (X : Stringable)
  : Stringable with type t = X.t list = struct
  module implicit X = X
  type t = X.t list
  let to_string l =
    Printf.sprintf "[ %s ]" (String.concat "; " (List.map (fun (x : X.t) -> to_string_ x) l))
end
```
我们来试一试：
```ocaml
let () = show_ [ ("Really cool", [0, true; 1, false; 2, true]) ]
```

#exercise(id: "stringable")[预测输出结果，并写出展开后的代码。]

#[*局部实例*] 在局部重新定义一个实例，就可以事后改变行为。例如，如果想给字符串加上引号再打印，可以这样做：#footnote[译注　原代码写作 `struct type t let to_string x = "\"" ^ x "\"" end`，此处按 `stringable.ml` 订正为 `include String`，并补上第二个 `^`。]
```ocaml
let () =
  let module implicit String = struct include String let to_string x = "\"" ^ x ^ "\"" end in
  show_ [ ("Really cool", [0, true; 1, false; 2, true]) ]
```

==== 模拟 Eq 和 Ord 类 #h(1fr) #text(weight: "regular")[（源代码 #link("https://pauillac.inria.fr/~remy/mpri/eq_ord.ml")[`eq_ord.ml`]）]

我们用 §10.2.1 中 Eq 和 Ord 类型类的例子，说明如何用 modular implicits 模拟继承。首先为支持相等比较的类型定义签名 _Eq_，并引入重载函数 `equal_`：
```ocaml
module type Eq = sig type t val equal : t -> t -> bool end
let equal_ ?{X : Eq} x = X.equal x
```
恰好模块 `Int` 和 `Char` 已经带有函数 `equal`。我们用这两个模块为整数和字符提供相等比较：
```ocaml
module implicit Eq_Int  : Eq with type t = int  = Int
module implicit Eq_Char : Eq with type t = char = Char
```
现在把相等比较提升到列表，递归地定义列表上的相等：
```ocaml
module Eq_list {X : Eq} : Eq with type t = X.t list = struct
  type t = X.t list
  let rec equal x y =
    match x, y with
    | [], [] -> true
    | (hx : X.t) :: tx, hy :: ty -> equal_ hx hy && equal tx ty
    | _ -> false
end
```
事实上，也可以在模块层面使用递归。原则上，应当可以这样写：
```ocaml
module rec implicit Eq_List' {X : Eq} : Eq with type t = X.t list = struct
  type t = X.t list
  let equal (x : t) y =
    match x, y with
    | [], [] -> true
    | hx :: tx, hy :: ty -> equal_ hx hy && equal_ tx ty
    | _ -> false
end
```
然而，目前不能定义隐式的递归模块，只好写成：
```ocaml
module Eq_List' {X : Eq} : Eq with type t = X.t list = struct
  module rec FX : Eq with type t = X.t list = struct
    type t = X.t list
    module implicit FX = FX (* this should be automated *)
    let equal (x : t) y =
      match x, y with
      | [], [] -> true
      | hx :: tx, hy :: ty -> equal_ hx hy && equal_ tx ty
      | _ -> false
  end
  include FX
end
```
还可以在支持相等比较的类型上定义一个重载的搜索函数。#footnote[译注　原文作“on values equipped with an ordering”（在带序的值上），但下面的 `search_` 只要求 `Eq`，此处据代码译出。]
```ocaml
let search_ ?{X : Eq} (x : X.t) =
  let rec search_list l =
    match l with
    | [] -> None
    | h::t -> if equal_ x h then Some t else search_list t
  in search_list
```
并测试它：
```ocaml
let _ = search_ 2 [1; 2; 3; 4], search_ 'x' ['y'; 'e'; 's']
```

#[*继承*] 现在为序关系提供一个模块签名，它继承相等比较，做法是包含一个实现相等比较的子模块。
```ocaml
module type Ord = sig
  type t
  module Eq : Eq with type t = t
  val lt : t -> t -> bool
end
```
我们照常定义一个重载的比较函数。
```ocaml
let lt_ ?{X : Ord} x y = X.lt x y
```
我们还引入一个隐式模块，用来自动从带序的模块中取出相等比较的子模块：
```ocaml
module implicit EqOrd (X:Ord) = X.Eq
```
现在我们为整数、字符和列表实现序：
```ocaml
module implicit Ord_Int =
  struct module Eq = Eq_Int type t = Eq.t let lt = (<) end
module implicit Ord_Char =
  struct module Eq = Eq_Char type t = Eq.t let lt = (<) end

module implicit Ord_List {X : Ord} : Ord with type t = X.t list = struct
  type t = X.t list
  module Eq = Eq_list(X.Eq)
  let rec lt x y =
    match x, y with
    | [], [] -> false
    | (hx : X.t)::tx, hy::ty -> lt_ hx hy || (equal_ hx hy && lt tx ty)
    | _ -> false
end
```
还可以用严格小于和相等定义非严格序（小于等于）。#footnote[译注　原文作“We may defined the non-strict equality on modules with an ordering”，误作“非严格的相等”，此处按代码译为非严格序。上例中的 `lt` 在两个列表中恰有一个为空时总是返回 `false`，因而没有给出列表上的全序。]
```ocaml
let leq_ ?{X : Ord} (x : X.t) y = lt_ x y || equal_ x y
```
作为最后一个例子，我们定义一个单子接口#footnote[译注　原文代码块漏排了首行 `module type Monad = sig`，此处补出。]：
```ocaml
module type Monad = sig
  type 'a t
  val bind : 'a t -> ('a -> 'b t) -> 'b t
  val return : 'a -> 'a t
end
```
例如，我们可以定义异常单子：
```ocaml
module implicit Mexn = struct
  type 'a t = Val of 'a | Exn
  let bind c f = match c with Val x -> f x | Exn -> Exn
  let return v = Val v
end
```
还可以定义一个适用于任意单子的列表折叠函数。
```ocaml
let fold_ ?{M : Monad} f v =
  let ( let* ) = M.bind in
  let rec fold acc = function
    | [] -> M.return acc
    | x::xs ->
        let* acc = f acc x in fold acc xs in
  fold v
```
原则上，应当自动推断出该用哪个单子结构：
```ocaml
let s = fold_ (fun x y -> if y > 0 then Val (x / y) else Exn) 126 [2;3]
```
遗憾的是，原型尚未实现带参数化类型的 elaboration，所以目前必须显式传递单子结构：
```ocaml
let s = fold_ ?{Mexn} (fun x y -> if y > 0 then Val (x / y) else Exn) 126 [2;3]
```

=== 相干性 <gloss-applicative-module>

语义的相干性要求程序所有可能的 elaboration 结果都具有相同的含义。最简单的做法是保证每个隐式参数只有唯一的 elaboration。

然而，这还不够。事实上，按照上面的构造，我们在扩展一个结构时包含了其父结构，同时又允许隐式访问这个子结构。

例如，`Ord_Int` 模块包含其父模块 `Eq_Int`，而用 `EqOrd` 函子就可以隐式地取出这个父模块。因此，要为 `Eq with type t = int` 补全一个模块，就有两个解：`Eq_Int` 和 `EqOrd(Ord_Int)`。#footnote[译注　原文本段和下一段把这两个解写作 `Eq_int` 和 `EqInt(Ord_int)`，此处按上文的模块名和下面的错误信息订正为 `Eq_Int` 和 `EqOrd(Ord_Int)`。]这本应无妨，因为两者返回的是同一个模块，即 `Eq_Int`。

幸运的是，transparent ascription 是对 applicative module 别名机制的一种扩展 (Blaudeau et al., 2024)，它将能更精确地跟踪模块身份，从而静态地推断出 `Eq_Int` 和 `EqOrd(Ord_Int)` 实际上具有相同的身份。

原型中尚未实现这一点，因此下面的表达式会失败：
```ocaml
let b = equal_ 1 2
```
错误信息很冗长，报告的是歧义：
```
91 | let b = equal_ 1 2
             ^^^^^^
Error: Inference of signature sig type t = int val equal : t -> t -> bool end
         failed because inference could not make any more progress.
         Final state was : ?1.
         ?1 awaited an argument of signature:
              sig type t = int val equal : t -> t -> bool end
         It can be filled by either  Eq_Int  or  EqOrd(Ord_Int).
```

#heading(level: 2, numbering: none, outlined: false)[结论] <gloss-ch10-conclusion>

#[*方法即重载函数*] 面向对象的一种做法是把方法看作重载函数：对象携带类标签，运行时可以用它找到最佳匹配的定义。Millstein 和 Chambers (1999) 详细研究了这一方法。另见 Bonniot (2002, 2005)。

#[*小结*] 对多态语言来说，静态重载虽然仍有用处，却不能完全令人满意。动态重载把重载消解推迟到运行时，更有吸引力。

#sf[Haskell] 语言中的类型类已证明相当成功：它是一种实用、通用而强大的动态重载方案，而且与 ML 式的类型推断结合得较好。此后，若干其他语言也采用了类型类。

然而，除了人人认同的最简单的重载情形之外，一些有用的扩展往往带来严重的缺点，怎样的设计折中最好，尚无定论。#sf[Haskell] 的设计决策常常偏向表达力，也就失去了最初极简设计的一些性质，以及那种设计的典范性。

动态重载是 elaboration 的一个典型而优雅的应用。原则上，程序员可以手工写出展开后的程序，显式地构建并四处传递字典，但这既繁琐又棘手，容易出错，还会使代码变得晦涩。elaboration 机制则自动完成这一切：（在极简设计中）不作任意的选择，只作保持源程序结构的局部变换。

隐式值提供了一种一般的重载形式，可以模拟类型类，但本身的结构性较弱，需要用户自行遵循相应的编程模式。

把隐式值限制为模块表达式，就可以借助模块结构中的类型定义，重新获得一定的控制。在这方面，modular implicits 更接近 Coq 中的 canonical structures 和 Scala 中的 implicits，尽管三者的消解策略各不相同。

#[*延伸阅读*] 关于 #sf[Haskell] 风格重载的完整解释，参见 Odersky et al. 的 _The essence of Haskell_。另见 Jones 的专著 _Qualified types: theory and practice_。关于重载的演算，参见 Castagna (1997) 提出的 #sf[ML&] 演算。

Coq 最近也加入了类型类 (Sozeau and Oury, 2008)。有趣的是，证明项的 elaboration 不必是相干的，因此 Coq 中的重载反而更简单。

#pagebreak(weak: true)
== 省略的证明与习题解答

#solution(id: "stringable")[
  结果是在 stdout 上打印如下一行：
  ```
  [ (Really cool, [ (0, true); (1, false); (2, true) ]) ]
  ```
  展开后的代码是：
  ```ocaml
  let () =
    show_ ?{Stringable_List
             (Stringable_Pair (String)
                (Stringable_List (Stringable_Pair (Int) (Bool))))}
      [ ("Really cool", [0, true; 1, false; 2, true]) ]
  ```
]
