#import "figures/rules.typ": added, derivation, grammar, infer, rule-figure, section

#let lin = $"lin"$
#let un = $"un"$
#let ord = $"ord"$
#let split = $"split"$
#let msplit = math.class("binary", $compose$)
#let cdiff = math.class("binary", $div$)
#let qle = math.class("relation", $subset.eq.sq$)
#let pair(..xs) = $chevron.l #xs.pos().join(",") chevron.r$
#let dealloc(q) = math.class("relation", $attach(tilde, t: #q)$)

= 第 1 章　子结构类型系统 <atapl-1>

#align(right)[_David Walker_]

借助高级类型系统，可以限制对数据结构的访问，也可以限制新定义的操作的使用方式。这类访问控制常常是通过在某个模块的控制下定义新的抽象类型来实现的。例如，考虑下面这个简化的文件系统接口。

```
type file
val open   : string → file option
val read   : file → string * file
val append : file * string → file
val write  : file * string → file
val close  : file → unit
```

把类型 `file` 声明为抽象类型，模块的实现者就能严格控制文件的表示。客户无从意外地（或恶意地）破坏文件表示的不变式。因此，实现者可以假定：他或她在打开文件时建立的不变式，在任何 `read`、`append`、`write` 或 `close` 之前都成立。

抽象类型虽然是控制数据结构的有力手段，却不足以限制接口中函数的使用顺序和使用次数。无论怎么努力，我们都没有（静态的）办法防止文件在关闭之后被读取。同样，我们也无法阻止客户把一个文件关闭两次，或者忘记关闭文件。

本章介绍*子结构类型系统*。它在标准的类型抽象机制之上，增加了控制数据结构或操作的使用次数与使用顺序的能力。对于提供文件、锁、内存等系统资源访问的接口，子结构类型系统尤其适合用来约束其用法。这些资源在其整个生命周期中都要经历一系列状态变化。如我们所见，文件可以处于打开或关闭状态；锁可以处于被持有或未被持有的状态；内存可以已分配或已释放。子结构类型系统提供了可靠的静态机制，专门用来跟踪这类状态变化，并防止对处于无效状态的对象执行操作。

本章大部分篇幅着眼于把子结构类型系统应用于内存资源的控制。内存是一种无处不在的资源，在任何程序设计系统中都必须小心管理，因此是极好的研究对象。不过，我们所确立的一般原则同样可以应用于其他种类的资源。

== 1.1　结构性质 <atapl-1-1>

本书中的大多数类型系统都允许无限制地使用类型检查上下文中的变量。例如，每个变量可以使用一次、两次、三次，或者根本不用。对这类变量的性质作精确的分析，将启发出一整族新的类型系统。

作为探索的开端，我们先来分析图 1-1 中回顾的简单类型 λ 演算。在这里的讨论中，我们会特别留意定型上下文 $Gamma$ 的形式。我们把这种上下文看作由变量–类型对组成的简单列表。“$,$”运算符把一个对追加到列表末尾。我们还用 $(Gamma_1, Gamma_2)$ 表示把 $Gamma_2$ 追加到 $Gamma_1$ 末尾所得的列表。与通常一样，我们规定一个变量在上下文中至多出现一次；为了维持这一不变式，在把绑定变量放进上下文之前，我们隐式地对它作 α 变换。

现在可以来考察我们的简单类型 λ 演算所满足的三条基本结构性质了。第一条性质是*交换*，它表明我们在上下文中写下变量的顺序无关紧要。交换的一个推论是：如果能在上下文 $Gamma$ 下对一个项作类型检查，那么在 $Gamma$ 中变量的任意置换下也都能对该项作类型检查。第二条性质是*弱化*，它表明向上下文中添加额外的、不需要的假设，并不妨碍一个项通过类型检查。最后，第三条性质*收缩*是说：如果用两个相同的假设（$x_2 : T_1$ 和 $x_3 : T_1$）能对一个项作类型检查，那么只用一个假设也能检查同一个项。

*1.1.1　引理〔交换〕*　若 $Gamma_1, x_1 : T_1, x_2 : T_2, Gamma_2 tack t : T$，则 $Gamma_1, x_2 : T_2, x_1 : T_1, Gamma_2 tack t : T$。□

*1.1.2　引理〔弱化〕*　若 $Gamma_1, Gamma_2 tack t : T$，则 $Gamma_1, x_1 : T_1, Gamma_2 tack t : T$。□

#rule-figure("1-1", [带布尔值的简单类型 λ 演算], [])[
#section[语法]
#grammar(
  ($b$, [布尔值：], (($"true"$, [真]), ($"false"$, [假]))),
  ($t$, [项：], (($x$, [变量]), ($b$, [布尔值]), ($"if" t "then" t "else" t$, [条件]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]))),
  ($T$, [类型：], (($"Bool"$, [布尔类型]), ($T -> T$, [函数类型]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]))),
)
#section[定型][$Gamma tack t : T$]
$ Gamma_1, x : T, Gamma_2 tack x : T quad ("T-Var") $
$ Gamma tack b : "Bool" quad ("T-Bool") $
$ (Gamma tack t_1 : "Bool" quad Gamma tack t_2 : T quad Gamma tack t_3 : T) / (Gamma tack "if" t_1 "then" t_2 "else" t_3 : T) quad ("T-If") $
$ (Gamma, x : T_1 tack t_2 : T_2) / (Gamma tack lambda x : T_1 . t_2 : T_1 -> T_2) quad ("T-Abs") $
$ (Gamma tack t_1 : T_11 -> T_12 quad Gamma tack t_2 : T_11) / (Gamma tack t_1 thin t_2 : T_12) quad ("T-App") $
]

*1.1.3　引理〔收缩〕*　若 $Gamma_1, x_2 : T_1, x_3 : T_1, Gamma_2 tack t : T_2$，则 $Gamma_1, x_1 : T_1, Gamma_2 tack [x_2 |-> x_1][x_3 |-> x_1] t : T_2$。□

*1.1.4　习题〔推荐，★〕*　证明交换、弱化和收缩引理对简单类型 λ 演算成立。□

所谓*子结构类型系统*，就是有意设计成使一条或多条结构性质不成立的类型系统。去掉不同的性质，就得到不同的子结构类型系统。

- *线性*类型系统允许交换，但不允许弱化或收缩，从而保证每个变量恰好使用一次。
- *仿射*类型系统允许交换和弱化，但不允许收缩，从而保证每个变量至多使用一次。
- *相关*类型系统允许交换和收缩，但不允许弱化，从而保证每个变量至少使用一次。
- *有序*类型系统保证每个变量恰好使用一次，并且按照引入的顺序使用。有序类型系统不允许任何结构性质。

下图可以帮助记忆这些系统之间的关系。图中最下方的系统（有序类型系统）不具备任何结构性质。在图中自下而上，我们逐步加入结构性质：E 代表交换，W 代表弱化，C 代表收缩。也许可以定义包含其他结构性质组合的类型系统，例如只有收缩或只有弱化，但迄今为止研究者还没有为这些组合找到应用。因此，我们把它们排除在图外。

#align(center, block(inset: (y: 0.5em), grid(columns: 3, column-gutter: 1.2em, row-gutter: 0.9em, align: center,
  [], [无限制（E,W,C）], [],
  [仿射（E,W）], [], [相关（E,C）],
  [], [线性（E）], [],
  [], [有序（无）], [],
)))

这幅图可以表示为系统之间的一种关系。当系统 $q_1$ 具备的结构规则比系统 $q_2$ 少时，我们说 $q_1$ *比* $q_2$ *更严格*，记作 $q_1 qle q_2$。图 1-2 给出了这一关系的定义，我们将在本章后面几节中用到它。

#rule-figure("1-2", [子结构类型系统之间的一种关系], [])[
#grammar(
  ($q$, [系统：], (($ord$, [有序]), ($lin$, [线性]), ($"rel"$, [相关]), ($"aff"$, [仿射]), ($un$, [无限制]))),
)
$ ord qle lin quad ("Q-OrdLin") $
$ lin qle "rel" quad ("Q-LinRel") $
$ lin qle "aff" quad ("Q-LinAff") $
$ "rel" qle un quad ("Q-RelUn") $
$ "aff" qle un quad ("Q-AffUn") $
$ q qle q quad ("Q-Reflex") $
$ (q_1 qle q_2 quad q_2 qle q_3) / (q_1 qle q_3) quad ("Q-Trans") $
]

== 1.2　线性类型系统 <atapl-1-2>

为了安全地释放数据，我们需要知道被释放的数据将来再也不会被使用。遗憾的是，一般而言，我们无法推断执行越过某个程序点之后数据是否还会被使用：这个问题显然是不可判定的。不过，有许多可靠而又实用的近似解法。其中一种可以借助线性类型系统来实现。线性类型系统保证对象恰好被使用一次，因此显而易见，对象一经使用，就可以安全地释放。

=== 语法

图 1-3 给出了我们的线性语言的语法，它是简单类型 λ 演算的扩展。此时需要留意的主要新增成分，是为所有数据结构的引入形式作注解的*类型限定符* $q$。线性限定符（$lin$）表示相应的数据结构在程序中将恰好被使用一次（即恰好出现在相应的消去形式中一次）。在操作上，这些线性值一经使用便立即释放。无限制限定符（$un$）表示相应的数据结构的行为与标准简单类型 λ 演算中的相同。换言之，无限制的数据可以随意使用任意多次，其内存资源将由某种语言之外的机制（常规的垃圾回收器）自动回收。

除了限定符之外，唯一有些不寻常的语法形式是序对的消去形式。项 $split t_1 "as" x,y "in" t_2$ 从序对 $t_1$ 中取出第一和第二个分量，并在 $t_2$ 中分别称之为 $x$ 和 $y$。这种 split 操作让我们能取出两个分量，而只算作对序对的一次使用。用更常规的投影 $pi_1 t_1$ 和 $pi_2 t_1$ 取出两个分量，则需要对序对 $t_1$ 使用两次。（也可以提供常规的投影，只是要费些心思。）

为了避免语法过于繁重，本节的例子采用几项缩写。第一，我们省略所有无限制限定符，只为程序标注线性限定符。第二，除序对之外，我们还随意使用 $n$ 元组（三元组、四元组、unit 等），并允许多参数函数。后者可以定义为以线性序对（三元组等）为参数的单参数函数，在进入函数体时立即将参数拆开。第三，在方便的地方，我们常常使用 ML 风格的类型声明、值声明和 let 表达式，它们的含义都是显然的。

#rule-figure("1-3", [线性 λ 演算：语法], [])[
#grammar(
  ($q$, [限定符：], (($lin$, [线性]), ($un$, [无限制]))),
  ($b$, [布尔值：], (($"true"$, [真]), ($"false"$, [假]))),
  ($t$, [项：], (($x$, [变量]), ($q thin b$, [布尔值]), ($"if" t "then" t "else" t$, [条件]), ($q pair(t, t)$, [序对]), ($split t "as" x,y "in" t$, [拆分]), ($q thin lambda x : T . t$, [抽象]), ($t thin t$, [应用]))),
  ($P$, [前类型：], (($"Bool"$, [布尔类型]), ($T * T$, [序对类型]), ($T -> T$, [函数类型]))),
  ($T$, [类型：], (($q thin P$, [带限定的前类型]),)),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]))),
)
]

=== 定型

为保证线性对象恰好被使用一次，我们的类型系统维持两条重要的不变式。

+ 线性变量在每条控制流路径上恰好被使用一次。
+ 无限制的数据结构不得包含线性的数据结构。更一般地说，类型限制较少的数据结构不得包含类型限制较多的数据结构。

为了理解这两条不变式为何有用，不妨设想其中任一条被打破时会发生什么。考虑第一条不变式时，假设我们已经构造了一个函数 `free`，它使用自己的参数，然后将其释放。现在，如果允许一个线性变量（比如 `x`）出现两次，程序员就可能写出 `<free x,free x>`，或者稍微隐蔽一点，写成

```
(λz.λy.<free z,free y>) x x
```

无论哪种情形，程序最终都会在 `x` 已被释放之后再去使用并释放它，导致程序崩溃。

再考虑第二条不变式。假设允许一个线性数据结构（称之为 `x`）出现在无限制的序对（`un <x,3>`）之中。我们可以多次使用这个无限制的数据结构，得到与上面完全相同的效果：

```
let z = un <x,3> in
split z as x1,_ in
split z as x2,_ in
<free x1,free x2>
```

幸而，我们的类型系统保证上述情形都不会发生。我们通过对上下文的谨慎管理来维持第一条不变式。在对含有两个或更多子项的项作类型检查时，我们把上下文中所有的无限制变量传给每个子项，而把线性变量在各子项之间进行划分，以保证每个变量恰好被使用一次。图 1-4 定义了一个关系 $Gamma = Gamma_1 msplit Gamma_2$，它描述了如何把规则结论中的单个上下文（$Gamma$）拆分成两个上下文（$Gamma_1$ 和 $Gamma_2$），以便在规则前提中分别用来为不同的子项定型。

#rule-figure("1-4", [线性 λ 演算：上下文拆分], [])[
#section[上下文拆分][$Gamma = Gamma_1 msplit Gamma_2$]
$ emptyset = emptyset msplit emptyset quad ("M-Empty") $
$ (Gamma = Gamma_1 msplit Gamma_2) / (Gamma, x : un P = (Gamma_1, x : un P) msplit (Gamma_2, x : un P)) quad ("M-Un") $
$ (Gamma = Gamma_1 msplit Gamma_2) / (Gamma, x : lin P = (Gamma_1, x : lin P) msplit Gamma_2) quad ("M-Lin1") $
$ (Gamma = Gamma_1 msplit Gamma_2) / (Gamma, x : lin P = Gamma_1 msplit (Gamma_2, x : lin P)) quad ("M-Lin2") $
]

为了检查第二条不变式，我们定义谓词 $q(T)$（及其在上下文上的推广 $q(Gamma)$），来刻画可以出现在以 $q$ 限定的数据结构中的类型 $T$。这些*包含规则*规定：线性数据结构可以容纳线性类型或无限制类型的对象，而无限制的数据结构只能容纳无限制类型的对象。

- $q(T)$ 当且仅当 $T = q' P$ 且 $q qle q'$
- $q(Gamma)$ 当且仅当 $(x : T) in Gamma$ 蕴涵 $q(T)$

回忆一下，我们已经定义了 $q qle q'$，使之自反、传递，并且 $lin qle un$。

定义了包含规则和上下文拆分规则之后，就可以给出定型规则本身了，见图 1-5。请记住，构造这些规则时预先设想的是按值调用的操作语义。

#rule-figure("1-5", [线性 λ 演算：定型], [])[
#section[定型][$Gamma tack t : T$]
$ (un (Gamma_1, Gamma_2)) / (Gamma_1, x : T, Gamma_2 tack x : T) quad ("T-Var") $
$ (un (Gamma)) / (Gamma tack q thin b : q "Bool") quad ("T-Bool") $
$ (Gamma_1 tack t_1 : q "Bool" quad Gamma_2 tack t_2 : T quad Gamma_2 tack t_3 : T) / (Gamma_1 msplit Gamma_2 tack "if" t_1 "then" t_2 "else" t_3 : T) quad ("T-If") $
$ (Gamma_1 tack t_1 : T_1 quad Gamma_2 tack t_2 : T_2 quad q(T_1) quad q(T_2)) / (Gamma_1 msplit Gamma_2 tack q pair(t_1, t_2) : q (T_1 * T_2)) quad ("T-Pair") $
$ (Gamma_1 tack t_1 : q (T_1 * T_2) quad Gamma_2, x : T_1, y : T_2 tack t_2 : T) / (Gamma_1 msplit Gamma_2 tack split t_1 "as" x,y "in" t_2 : T) quad ("T-Split") $
$ (q(Gamma) quad Gamma, x : T_1 tack t_2 : T_2) / (Gamma tack q thin lambda x : T_1 . t_2 : q thin T_1 -> T_2) quad ("T-Abs") $
$ (Gamma_1 tack t_1 : q thin T_11 -> T_12 quad Gamma_2 tack t_2 : T_11) / (Gamma_1 msplit Gamma_2 tack t_1 thin t_2 : T_12) quad ("T-App") $
]

设计类型系统时，关于基本情形——变量和常量——的规则通常不值一提。然而在子结构类型系统中，这些情形对于确定类型系统的性质起着特殊的作用，细微的改动就可能带来天壤之别。在我们的线性系统中，基本情形必须保证没有线性变量未经使用就被丢弃。为了在规则（T-Var）中强制这一不变式，我们用条件 $un (Gamma_1, Gamma_2)$ 显式地检查 $Gamma_1$ 和 $Gamma_2$ 中不含线性变量。规则（T-Bool）中也作了类似的检查。还请注意，规则（T-Var）写得很仔细，允许变量 $x$ 出现在上下文中的任何位置，而不仅仅是开头或末尾。

*1.2.1　习题〔★〕*　如果把变量规则改写成下面这样，会有什么效果？

$ (un (Gamma)) / (Gamma, x : T tack x : T) quad ("T-BrokenVar") $
□

定型关系的归纳情形都小心地用上下文拆分在各子项之间划分线性变量。例如，规则（T-If）把传入的上下文拆成两部分，一部分用来检查子项 $t_1$，另一部分同时用来检查 $t_2$ 和 $t_3$。因此，某个线性变量会在 $t_2$ 中出现一次，在 $t_3$ 中也出现一次。然而，由于 $t_2$ 和 $t_3$ 中只有一个会被执行，绑定到该变量的线性对象在运行时恰好被使用（因而被释放）一次。

构造序对和函数的规则用到了包含规则。在这两种情形中，数据结构的限定符 $q$ 都出现在定型规则的前提里，用来限制它所能包含的对象的种类。例如，在规则（T-Abs）中，如果限定符 $q$ 是 $un$，那么 $Gamma$ 中的变量（它们将驻留在函数闭包中）必须满足 $un (Gamma)$。换言之，它们都必须具有无限制类型。如果省去这一约束，我们就能写出下面这两个行为不良的函数。（为清楚起见，这个例子保留了无限制限定符，没有省略。）

```
type T = un (un bool → lin bool)

val discard =
  lin λx:lin bool.
    (lin λf:T.lin true) (un λy:un bool.x)

val duplicate =
  lin λx:lin bool.
    (lin λf:T.lin <f (un true),f (un true)>) (un λy:un bool.x)
```

第一个函数不使用线性参数 `x` 就把它丢弃了；第二个函数复制了一个线性参数，并把它的两份拷贝放在一个序对中返回。于是，在第一种情形中，我们没能释放 `x`；在第二种情形中，后续的函数可能取出序对的两个元素，从而两次使用 `x`——而 `x` 在第一次使用后就会被立即释放，这将导致内存错误。幸好，包含约束不允许线性变量 `x` 出现在无限制函数（`λy:bool. x`）之中。

定义了类型系统之后，我们应当验证预期的结构性质：所有变量满足交换性，无限制变量满足弱化和收缩。

*1.2.2　引理〔交换〕*　若 $Gamma_1, x_1 : T_1, x_2 : T_2, Gamma_2 tack t : T$，则 $Gamma_1, x_2 : T_2, x_1 : T_1, Gamma_2 tack t : T$。□

*1.2.3　引理〔无限制弱化〕*　若 $Gamma tack t : T$，则 $Gamma, x_1 : un P_1 tack t : T$。□

*1.2.4　引理〔无限制收缩〕*　若 $Gamma, x_2 : un P_1, x_3 : un P_1 tack t : T_3$，则 $Gamma, x_1 : un P_1 tack [x_2 |-> x_1][x_3 |-> x_1] t : T_3$。□

*证明*　三条引理均可对相应的定型推导的结构作归纳证明。□

=== 算法式线性类型检查

上一小节给出的推理规则，对线性定型的程序给出了清晰而简洁的规格说明。然而，这些规则也是高度非确定的，无法直接实现。主要的困难在于，为了实现非确定的拆分操作 $Gamma = Gamma_1 msplit Gamma_2$，我们必须猜测如何把输入上下文 $Gamma$ 拆成两部分。幸好，重新组织类型检查规则以避免这类猜测相对比较直接。这样的重组可以直接导出一个实用的类型检查算法。

核心思想是：在检查由若干子表达式组成的复杂表达式之前，不必先把上下文拆成几部分；我们可以把整个上下文作为输入传给第一个子表达式，让它把未用掉的部分作为输出返回。这个输出又可以用来检查下一个子表达式，后者同样可以把上下文中未用掉的部分作为输出返回，依此类推。图 1-6 把这些想法具体化了。它定义了一种新的算法式类型检查判断，形如 $Gamma_"in" tack t : T ; Gamma_"out"$，其中 $Gamma_"in"$ 是输入上下文，其中一部分将在对 $t$ 作类型检查的过程中被消耗；$Gamma_"out"$ 是输出上下文，它与类型 $T$ 一同被合成出来。

#rule-figure("1-6", [线性 λ 演算：算法式类型检查], [])[
#section[算法式定型][$Gamma_"in" tack t : T ; Gamma_"out"$]
$ Gamma_1, x : un P, Gamma_2 tack x : un P ; Gamma_1, x : un P, Gamma_2 quad ("A-UVar") $
$ Gamma_1, x : lin P, Gamma_2 tack x : lin P ; Gamma_1, Gamma_2 quad ("A-LVar") $
$ Gamma tack q thin b : q "Bool" ; Gamma quad ("A-Bool") $
$ (Gamma_1 tack t_1 : q "Bool" ; Gamma_2 quad Gamma_2 tack t_2 : T ; Gamma_3 quad Gamma_2 tack t_3 : T ; Gamma_3) / (Gamma_1 tack "if" t_1 "then" t_2 "else" t_3 : T ; Gamma_3) quad ("A-If") $
$ (Gamma_1 tack t_1 : T_1 ; Gamma_2 quad Gamma_2 tack t_2 : T_2 ; Gamma_3 quad q(T_1) quad q(T_2)) / (Gamma_1 tack q pair(t_1, t_2) : q (T_1 * T_2) ; Gamma_3) quad ("A-Pair") $
$ (Gamma_1 tack t_1 : q (T_1 * T_2) ; Gamma_2 quad Gamma_2, x : T_1, y : T_2 tack t_2 : T ; Gamma_3) / (Gamma_1 tack split t_1 "as" x,y "in" t_2 : T ; Gamma_3 cdiff (x : T_1, y : T_2)) quad ("A-Split") $
$ (q = un => Gamma_1 = Gamma_2 cdiff (x : T_1) quad Gamma_1, x : T_1 tack t_2 : T_2 ; Gamma_2) / (Gamma_1 tack q thin lambda x : T_1 . t_2 : q thin T_1 -> T_2 ; Gamma_2 cdiff (x : T_1)) quad ("A-Abs") $
$ (Gamma_1 tack t_1 : q thin T_11 -> T_12 ; Gamma_2 quad Gamma_2 tack t_2 : T_11 ; Gamma_3) / (Gamma_1 tack t_1 thin t_2 : T_12 ; Gamma_3) quad ("A-App") $
]

改写后的系统有几处关键的变化。首先，变量和常量这两种基本情形允许任意上下文穿过判断，而不再限制出现在其中的线性变量的个数。为了保证线性变量都被使用，我们把这些检查挪到引入变量的规则中。例如，考虑规则（A-Split）。它的第二个前提形如

$ Gamma_2, x : T_1, y : T_2 tack t_2 : T ; Gamma_3 $

如果 $T_1$ 和 $T_2$ 是线性的，那么它们应当在 $t_2$ 中被用掉，不应出现在 $Gamma_3$ 中。反之，如果 $T_1$ 和 $T_2$ 是无限制的，那么它们总会出现在 $Gamma_3$ 中，但我们应当把它们从规则最终输出的上下文中删去，以保证这些变量遵守通常的作用域规则。为了同时处理“线性变量不出现”的检查和无限制变量的删除，我们使用一种特殊的“上下文差”运算符（$cdiff$）。借助这个运算符，规则（A-Split）最终输出的上下文定义为 $Gamma_3 cdiff (x : T_1, y : T_2)$。上下文差的形式定义如下。

$ Gamma cdiff emptyset = Gamma $
$ (Gamma_1 cdiff Gamma_2 = Gamma_3 quad (x : lin P) in.not Gamma_3) / (Gamma_1 cdiff (Gamma_2, x : lin P) = Gamma_3) $
$ (Gamma_1 cdiff Gamma_2 = Gamma_3 quad Gamma_3 = Gamma_4, x : un P, Gamma_5) / (Gamma_1 cdiff (Gamma_2, x : un P) = Gamma_4, Gamma_5) $

注意，当我们试图对两个含有同一线性变量绑定（$x : lin P$）的上下文 $Gamma_1$ 和 $Gamma_2$ 取差时，这个运算符没有定义。如果没有定义的商 $Gamma_1 cdiff Gamma_2$ 出现在某条定型规则中的任何地方，这条规则本身就视为没有定义，不能成为有效定型推导的一部分。

抽象规则（A-Abs）也引入变量，因此它同样用上下文差来处理规则的输出上下文。抽象还必须满足相应的包含条件。换言之，规则（A-Abs）必须检查无限制函数不含线性变量。为了完成这最后一项检查，我们验证：当函数限定符是无限制的时，检查函数体所用的输入上下文与得到的输出上下文相同。这样的相等性检查就足够了，因为如果某个线性变量在无限制函数的函数体中被使用（从而被函数闭包捕获），这个线性变量就不会出现在输出上下文中。

不难验证，这个算法式系统中的每条规则都是语法制导的，并且所有辅助函数，包括上下文成员测试和上下文差，都很容易计算。因此，只需证明这个算法式系统与上一节给出的更简单、更优雅的声明式系统等价。等价性的证明可以分解为两个标准部分：算法式系统相对于声明式系统的可靠性和完备性。不过，在得到主要结果之前，我们需要证明这个算法式系统本身满足一些基本的结构性质。在下面的引理中，我们用记号 $L(Gamma)$ 和 $U(Gamma)$ 分别表示 $Gamma$ 中线性假设的列表和无限制假设的列表。

*1.2.5　引理〔算法单调性〕*　若 $Gamma tack t : T ; Gamma'$，则 $U(Gamma') = U(Gamma)$ 且 $L(Gamma') subset.eq L(Gamma)$。□

*1.2.6　引理〔算法交换〕*　若 $Gamma_1, x_1 : T_1, x_2 : T_2, Gamma_2 tack t : T ; Gamma_3$，则 $Gamma_1, x_2 : T_2, x_1 : T_1, Gamma_2 tack t : T ; Gamma'_3$，且 $Gamma_3$ 与 $Gamma'_3$ 至多相差 $x_1$ 与 $x_2$ 两个绑定的对调。□

*1.2.7　引理〔算法弱化〕*　若 $Gamma tack t : T ; Gamma'$，则 $Gamma, x : T' tack t : T ; Gamma', x : T'$。□

*1.2.8　引理〔算法线性强化〕*　若 $Gamma, x : lin P tack t : T ; Gamma', x : lin P$，则 $Gamma tack t : T ; Gamma'$。□

这几条引理都可以直接对最初的定型推导作归纳来证明。算法式系统也满足一条收缩引理，但由于证明可靠性和完备性时用不到它，这里就不列出了。

*1.2.9　定理〔算法可靠性〕*　若 $Gamma_1 tack t : T ; Gamma_2$ 且 $L(Gamma_2) = emptyset$，则 $Gamma_1 tack t : T$。□

*证明*　照例对定型推导作归纳。要完成证明，需要用到刚才证明的几条结构引理，但大体上是直截了当的。□

*1.2.10　定理〔算法完备性〕*　若 $Gamma_1 tack t : T$，则 $Gamma_1 tack t : T ; Gamma_2$ 且 $L(Gamma_2) = emptyset$。□

*证明*　对定型推导作归纳。□

=== 操作语义

为了把语言的内存管理性质讲清楚，我们将在一台带显式存储的抽象机中对项求值。如图 1-7 所示，存储是由变量–值对组成的序列。我们隐式地假定，任何变量至多在一个对的左侧出现一次，因此这个序列可以看作有限的部分映射。

值是一个限定符与一份数据（*前值* $w$）组成的对。为了对称起见，我们还假定所有值都存放在存储中，连布尔值这样的基本类型也不例外。因此，任何序对的两个分量都是指针（变量）。

我们用基于上下文的小步语义来定义这台抽象机的运作。图 1-7 定义了计算上下文 $E$，它们是带有一个洞的项。上下文规定了项的求值顺序——它们指明了项中可以进行计算的位置。在我们这里，求值是从左到右的，因为例如有形如 $E thin t$ 的上下文，表明可以先归约函数位置上的项，再归约实参位置上的项。然而，没有形如 $t thin E$ 的上下文。取而代之的只有更受限的上下文 $x thin E$，表明必须先把函数位置上的项归约为指针 $x$，然后才能着手对实参位置上的项求值。我们用记号 $E[t]$ 表示用计算 $t$ 填入上下文 $E$ 的洞所得的项。

#rule-figure("1-7", [线性 λ 演算：运行时数据], [])[
#grammar(
  ($w$, [前值：], (($b$, [布尔值]), ($pair(x, y)$, [序对]), ($lambda x : T . t$, [抽象]))),
  ($v$, [值：], (($q thin w$, [带限定的前值]),)),
  ($S$, [存储：], (($emptyset$, [空存储]), ($S, x |-> v$, [存储绑定]))),
  ($E$, [求值上下文：], (($[thin]$, [上下文的洞]), ($"if" E "then" t "else" t$, [if 上下文]), ($q pair(E, t)$, [第一分量上下文]), ($q pair(x, E)$, [第二分量上下文]), ($split E "as" x,y "in" t$, [split 上下文]), ($E thin t$, [函数上下文]), ($x thin E$, [实参上下文]))),
)
]

图 1-8 定义的操作语义分为两个关系。第一个关系 $(S ; t) --> (S' ; t')$ 挑出一个子计算来求值。第二个关系 $(S ; t) scripts(-->)_beta (S' ; t')$ 完成所有实际的工作。为了避免写出两套操作规则——一套用于使用后即被释放的线性数据，一套用于从不释放的无限制数据——我们定义一个辅助函数 $S dealloc(q) x$ 来处理二者的差别。

$ (S_1, x |-> v, S_2) dealloc(lin) x = S_1, S_2 \
  S dealloc(un) x = S $

除了这些细节之外，这一操作语义是标准的。

#rule-figure("1-8", [线性 λ 演算：操作语义], [])[
#section[顶层求值][$(S ; t) --> (S' ; t')$]
$ ((S ; t) scripts(-->)_beta (S ; t')) / ((S ; E[t]) --> (S ; E[t'])) quad ("E-Ctxt") $
#section[求值][$(S ; t) scripts(-->)_beta (S' ; t')$]
$ (S ; q thin b) scripts(-->)_beta (S, x |-> q thin b ; x) quad ("E-Bool") $
$ (S(x) = q "true") / ((S ; "if" x "then" t_1 "else" t_2) scripts(-->)_beta (S dealloc(q) x ; t_1)) quad ("E-If1") $
$ (S(x) = q "false") / ((S ; "if" x "then" t_1 "else" t_2) scripts(-->)_beta (S dealloc(q) x ; t_2)) quad ("E-If2") $
$ (S ; q pair(y, z)) scripts(-->)_beta (S, x |-> q pair(y, z) ; x) quad ("E-Pair") $
$ (S(x) = q pair(y_1, z_1)) / ((S ; split x "as" y,z "in" t) scripts(-->)_beta (S dealloc(q) x ; [y |-> y_1][z |-> z_1] t)) quad ("E-Split") $
$ (S ; q thin lambda y : T . t) scripts(-->)_beta (S, x |-> q thin lambda y : T . t ; x) quad ("E-Fun") $
$ (S(x_1) = q thin lambda y : T . t) / ((S ; x_1 thin x_2) scripts(-->)_beta (S dealloc(q) x_1 ; [y |-> x_2] t)) quad ("E-App") $
]

=== 保持性与进展性

为了证明我们的语言具有标准的安全性质，需要能够证明程序在每一步求值之后都是良构的。因此，我们将为抽象机定义定型规则。由于这些定型规则只在证明可靠性时才需要，在实现中没有用处，我们将扩展声明式定型规则，而不是算法式定型规则。

图 1-9 用两个判断给出了抽象机的定型规则，一个针对存储，另一个针对程序。存储定型规则生成一个上下文，描述存储中可用的绑定。程序定型规则用这些生成的绑定来检查即将执行的表达式。

#rule-figure("1-9", [线性 λ 演算：程序定型], [])[
#section[存储定型][$tack S : Gamma$]
$ tack emptyset : emptyset quad ("T-EmptyS") $
$ (tack S : Gamma_1 msplit Gamma_2 quad Gamma_1 tack lin w : T) / (tack S, x |-> lin w : Gamma_2, x : T) quad ("T-NextlinS") $
$ (tack S : Gamma_1 msplit Gamma_2 quad Gamma_1 tack un w : T) / (tack S, x |-> un w : Gamma_2, x : T) quad ("T-NextunS") $
#section[程序定型][$tack (S ; t)$]
$ (tack S : Gamma quad Gamma tack t : T) / (tack (S ; t)) quad ("T-Prog") $
]

有了这套新的机制，我们就能证明标准的进展性定理与保持性定理。

*1.2.11　定理〔保持性〕*　若 $tack (S ; t)$ 且 $(S ; t) --> (S' ; t')$，则 $tack (S' ; t')$。□

*1.2.12　定理〔进展性〕*　若 $tack (S ; t)$，则 $(S ; t) --> (S' ; t')$，或者 $t$ 是值。□

*1.2.13　习题〔推荐，★〕*　要完成保持性的证明，需要一条代换引理。下面这条是否合适？

*猜想*：设 $Gamma_3 = Gamma_1 msplit Gamma_2$。若 $Gamma_1, x : T tack t_1 : T_1$ 且 $Gamma_2 tack t : T$，则 $Gamma_3 tack [x |-> t] t_1 : T_1$。□

*1.2.14　习题〔★★★，↛〕*　以 TAPL 第 9 章和第 13 章为大致的参照，证明进展性与保持性。□

== 1.3　扩展与变体 <atapl-1-3>

现代程序设计语言中的大多数特性，都可以通过适当的定义，与线性类型系统顺利地协同工作，尽管其中有些比另一些更棘手。本节将考虑对我们这个简单的线性 λ 演算的各种实用扩展。

=== 和类型与递归类型

复杂的数据结构，例如类 ML 语言中的递归数据类型，对线性语言来说并不构成什么问题。为了展示其中涉及的核心思想，我们为线性 λ 演算的语法扩充和类型与递归类型的标准引入形式与消去形式。细节见图 1-10。

和类型的值由注入 $q thin "inl"_P t$ 或 $q thin "inr"_P t$ 引入，其中 $P$ 是 $T_1 + T_2$，即该项所得的前类型。在第一种情形中，底下的项 $t$ 必须具有类型 $T_1$；在第二种情形中，底下的项 $t$ 必须具有类型 $T_2$。限定符 $q$ 表示参数的线性性，方式与序对完全相同。若 case 表达式的主参数是左注入，就执行第一个分支；若是右注入，就执行第二个分支。我们假定 $+$ 的结合力比 $->$ 强，但比 $*$ 弱。

递归类型由表达式 $"roll"_P t$ 引入，其中 $P$ 是该表达式将要取得的递归前类型。与其他所有引入形式不同，roll 表达式不带限定符注解，而是沿用底下表达式 $t$ 的限定符。之所以如此区别对待，是因为我们将把这种引入形式视作一种没有实际操作效果的定型强制转换。与函数、序对或和不同，递归数据类型自身并没有数据，因此不需要单独的限定符来控制其分配行为。为了减少和类型与递归类型的记号负担，我们在例子中通常省略它们引入形式上的类型注解。

#rule-figure("1-10", [线性 λ 演算：和类型与递归类型], [])[
#grammar(
  ($t$, [项：], (($dots$, [同前]), ($q thin "inl"_P t$, [左注入]), ($q thin "inr"_P t$, [右注入]), ($"case" t thin ("inl" x => t | "inr" y => t)$, [case]), ($"roll"_P t$, [卷入递归类型]), ($"unroll" t$, [从递归类型展开]), ($"fun" f(x : T_1) : T_2 . t$, [递归函数]))),
  ($P$, [前类型：], (($dots$, [同前]), ($a$, [前类型变量]), ($T_1 + T_2$, [和类型]), ($"rec" a . T$, [递归类型]))),
)
#section[定型][$Gamma tack t : T$]
$ (Gamma tack t : T_1 quad q(T_1) quad q(T_2)) / (Gamma tack q thin "inl"_(T_1 + T_2) t : q (T_1 + T_2)) quad ("T-Inl") $
$ (Gamma tack t : T_2 quad q(T_1) quad q(T_2)) / (Gamma tack q thin "inr"_(T_1 + T_2) t : q (T_1 + T_2)) quad ("T-Inr") $
$ (Gamma_1 tack t : q (T_1 + T_2) quad Gamma_2, x : T_1 tack t_1 : T quad Gamma_2, y : T_2 tack t_2 : T) / (Gamma_1 msplit Gamma_2 tack "case" t thin ("inl" x => t_1 | "inr" y => t_2) : T) quad ("T-Case") $
$ (Gamma tack t : [a |-> P] q thin P_1 quad P = "rec" a . q thin P_1) / (Gamma tack "roll"_P t : q thin P) quad ("T-Roll") $
$ (Gamma tack t : P quad P = "rec" a . q thin P_1) / (Gamma tack "unroll" t : [a |-> P] q thin P_1) quad ("T-Unroll") $
$ (un (Gamma) quad Gamma, f : un T_1 -> T_2, x : T_1 tack t : T_2) / (Gamma tack "fun" f(x : T_1) : T_2 . t : un T_1 -> T_2) quad ("T-TFun") $
]

为了编写处理递归类型的计算，我们还为语言加入递归函数声明。由于递归函数闭包中的自由变量在每次递归调用时都会被使用，我们不能允许闭包包含线性变量。因此，所有递归函数都是无限制的数据结构。

一种简单而有用的数据结构是元素类型为 `T` 的线性列表：

```
type T llist = rec a.lin (unit + lin (T * lin a))
```

这里，整个表脊（除了末尾的 unit 类型值）都是线性的，而底下的 `T` 对象既可以是线性的，也可以是无限制的。要得到完全无限制的列表，只需省去构成列表表脊的和与序对上的线性限定符：

```
type T list = rec a.unit + T * a
```

定义了线性列表之后，注重内存的程序员就能用极少的空间写出许多熟悉的列表处理函数。例如，下面是把一个无限制函数映射到线性列表上的写法。请记住，多参数函数是以线性序对为参数的函数的缩写。

```
fun nil(_:unit) : T2 llist =
  roll (lin inl ())
fun cons(hd:T2, tl:T2 llist) : T2 llist =
  roll (lin inr (lin <hd,tl>))

fun map(f:T1→T2, xs:T1 llist) : T2 llist =
  case unroll xs (
    inl _  ⇒ nil()
  | inr xs ⇒
      split xs as hd,tl in
      cons(f hd,map lin <f,tl>))
```

在这个 `map` 的实现中可以看到，在循环的每一次迭代中，split 或 case 操作释放的空间，都可以留给函数体中随后的分配操作（在对 `nil` 和 `cons` 的调用之内）重新使用。

因此，乍看之下，`map` 执行时似乎只需要常数的额外空间。可惜，`map` 执行时还有一些隐藏的开销。典型的实现在作递归调用之前，会把局部变量和临时值存放在栈上。在这个例子中，`f hd` 的结果会在 `map` 沿列表向下迭代期间一直存放在栈上。因此，我们的 `map` 实现并不是只有常数的空间开销，而是有 $O(n)$ 的开销，其中 $n$ 是列表的长度。这还不算太糟，但我们可以做得更好。

为了做得更好，需要避免每次迭代递归函数体时隐式地在栈上分配数据。幸好，许多函数式程序设计语言保证：如果函数中的最后一个操作本身是一次函数调用，那么语言实现会在调用新函数之前释放当前的栈帧。我们把这样的函数调用称为*尾调用*，并且说任何保证在尾调用之前释放当前栈帧的语言实现都是*尾调用优化*的。

假定我们的语言是尾调用优化的，现在就可以改写 `map`，使之只用常数的额外空间执行。主要的技巧在于，我们显式地同时跟踪输入列表中尚待处理的部分和已经处理完的输出列表。输出列表最终是逆序的，因此我们在最后把它反转过来。代码中的两个循环 `mapRev` 和 `reverse` 都是尾递归函数，也就是说，它们以尾调用结束，因而有节省空间的实现。

```
fun map(f:T1→T2, input:T1 llist) : T2 llist =
  reverse(mapRev(f,input,nil()),nil())

and mapRev(f:T1→T2,
           input:T1 llist,
           output:T2 llist) : T2 llist =
  case unroll input (
    inl _  ⇒ output
  | inr xs ⇒
      split xs as hd,tl in
      mapRev (f,tl,cons(f hd,output)))

and reverse(input:T2 llist, output:T2 llist)
  case unroll input (
    inl _  ⇒ output
  | inr xs ⇒
      split xs as hd,tl in
      reverse(tl,cons(hd,output)))
```

这种链接反转算法是用常数空间遍历列表的一种著名方法。它只是早在线性类型发明之前就已发展出来的一类算法中的一个。Deutsch、Schorr 和 Waite 发明过一个类似的算法，用常数空间遍历树和图。这种常数空间遍历是标记–清除垃圾回收器的关键部分——在垃圾回收时没有额外的空间来存放栈，因此对堆的任何遍历都必须在常数空间内完成。

*1.3.1　习题〔★★★〕*　定义一个递归类型，描述在内部节点中存放 `T` 类型数据（叶子上什么都没有）的线性二叉树。编写一个常数空间的函数 `treeMap`，使其输出的树与输入的树形状相同，只是对树的每个元素施加了函数 `f`。可以随意使用对我们的线性 λ 演算的合理扩展，包括相互递归函数、$n$ 元组和 $n$ 元和。□

=== 多态

参数多态几乎是任何函数式语言的一项关键特性，我们的线性 λ 演算也不例外。在我们的设定中，多态的主要作用是支持两种不同的代码复用。

+ 复用代码，在形状不同的数据上执行同一个算法。
+ 复用代码，在受不同内存管理策略支配的数据上执行同一个算法。

为了支持第一种多态，我们允许对前类型进行量化。为了支持第二种多态，我们允许对限定符进行量化。多态 `map` 函数的定义就是这两种多态的一个好例子。在下面的代码中，我们像上一节那样用 `a` 和 `b` 表示前类型变量，用 `p` 表示限定符变量。

```
type (p1,p2,a) list =
  rec a.p1 (unit + p1 (p2 a * (p1,p2,a) list))

map :
  ∀a,b.
  ∀pa,pb.
  lin ((pa a → pb b)*(lin,pa,a) list)→(lin,pb,b) list
```

第一行的类型定义用三个参数来定义列表。第一个参数 `p1` 给出列表表脊的使用模式（线性或无限制），第二个参数给出列表元素的使用模式。第三个参数是前类型参数，给出列表元素的（前）类型。`map` 函数在列表的参数元素类型（`a`）和结果元素类型（`b`）上是多态的；它在这些元素的使用方式上（通过参数 `pa` 和 `pb`）也是多态的。总的来说，这个函数把表脊为线性的列表映射为表脊为线性的列表。

开发多态的线性类型推断系统是一个富有挑战的研究课题，超出了本书的范围，因此我们假定：与 ML 不同，多态函数用语法 $Lambda a . t$ 或 $Lambda p . t$ 显式引入。这里，$a$ 和 $p$ 是函数体为 $t$ 的函数的类型参数。函数体不必像在 ML 中那样是值，因为每当一个前类型或限定符作为实参传给多态函数时，我们都会运行这个函数。语法 $t' [P]$ 或 $t' [q]$ 把函数 $t'$ 应用于它的前类型实参或限定符实参。图 1-11 汇总了对语言所作的语法扩展。

#rule-figure("1-11", [线性 λ 演算：多态的语法], [])[
#grammar(
  ($q$, [限定符：], (($dots$, [同前]), ($p$, [多态限定符]))),
  ($t$, [项：], (($dots$, [同前]), ($q thin Lambda a . t$, [前类型抽象]), ($t [P]$, [前类型应用]), ($q thin Lambda p . t$, [限定符抽象]), ($t [q]$, [限定符应用]))),
  ($P$, [前类型：], (($dots$, [同前]), ($forall a . T$, [前类型多态]), ($forall p . T$, [限定符多态]))),
)
]

在着手编写 `map` 函数之前，我们先看看线性列表的多态构造子。与列表的类型定义一样，这些函数接受一个前类型参数和两个限定符参数。#footnote[下面代码中的第二个构造子，原书名为 `list`，但后文的 `map` 以 `cons` 之名使用它；这里照录原书。——译者注]

```
val nil : ∀a,p2.(lin,p2,a) list =
  Λa,p2.roll (lin inl ())

val list :
  ∀a,p2.lin (p2 a * (lin,p2,a) list)→(lin,p2,a) list =
  Λa,p2.
    λcell : lin (p2 a * (lin,p2,a) list).
      roll (lin inr (lin cell))
```

现在，最具多态性的 `map` 函数可以写成下面这样。

```
val map =
  Λa,b. Λpa,pb.
    fun aux(f:(pa a → pb b),
            xs:(lin,pa,a) list)) : (lin,pb,b) list =
      case unroll xs (
        inl _  ⇒ nil [b,pb] ()
      | inr xs ⇒ split xs as hd,tl in
                 cons [b,pb] (pb <f hd,map (lin <f,tl>)>))
```

为了保证类型系统在有前类型多态时仍然可靠，我们加入显然的定型规则，其他地方几乎不作改动。然而，像我们这样加入限定符多态，就要复杂一些。在给出定型规则本身之前，我们需要调整一些基本定义，以顾及可能是线性也可能是无限制的抽象限定符。

首先，我们需要保证，含有抽象限定符的上下文能安全地通过系统中的其他定型规则传递。最重要的是，我们为上一节定义的上下文操作规则增加新的情形。我们需要保证线性假设不被复制，因此不能冒险复制未知的限定符，因为它们可能会是线性的。图 1-12 给出了细节。

#rule-figure("1-12", [线性上下文操作规则], [])[
#section[上下文拆分][$Gamma = Gamma_1 msplit Gamma_2$]
$ (Gamma = Gamma_1 msplit Gamma_2) / (Gamma, x : p thin P = (Gamma_1, x : p thin P) msplit Gamma_2) quad ("M-Abs1") $
$ (Gamma = Gamma_1 msplit Gamma_2) / (Gamma, x : p thin P = Gamma_1 msplit (Gamma_2, x : p thin P)) quad ("M-Abs2") $
]

#rule-figure("1-13", [线性 λ 演算：多态定型], [])[
#grammar(
  ($Delta$, [类型上下文：], (($emptyset$, [空]), ($Delta, a$, [前类型变量]), ($Delta, p$, [限定符变量]))),
)
#section[定型][$Delta ; Gamma tack t : T$]
$ (q(Gamma) quad Delta, a ; Gamma tack t : T) / (Delta ; Gamma tack q thin Lambda a . t : q forall a . T) quad ("T-PAbs") $
$ (Delta ; Gamma tack t : q forall a . T quad "FV"(P) subset.eq Delta) / (Delta ; Gamma tack t [P] : [a |-> P] T) quad ("T-PApp") $
$ (q(Gamma) quad Delta, p ; Gamma tack t : T) / (Delta ; Gamma tack q thin Lambda p . t : q forall p . T) quad ("T-QAbs") $
$ (Delta ; Gamma tack t : q_1 forall p . T quad "FV"(q) subset.eq Delta) / (Delta ; Gamma tack t [q] : [p |-> q] T) quad ("T-QApp") $
]

其次，我们需要保守地扩展类型限定符上的关系 $q_1 qle q_2$，使之在有限定符多态时仍然可靠。由于线性限定符是当前系统中最小的限定符，下面这条规则应当成立。

$ lin qle p quad ("Q-LinP") $

同样，由于 $un$ 是系统中最大的限定符，我们可以确信下面这条规则是可靠的。

$ p qle un quad ("Q-PUn") $

除了这两条规则之外，对于抽象限定符 $p$，我们只能通过一般的自反规则推出它与自身相关。因此，线性数据结构可以包含抽象的数据结构；抽象的数据结构可以包含无限制的数据结构；限定符为 $p$ 的数据结构可以包含其他限定符为 $p$ 的数据。

为了定义多态线性 λ 演算本身的定型规则，我们需要改变判断形式，以记录允许在项中自由出现的类型变量。新的判断为此使用类型上下文 $Delta$。现在，两种多态各自的引入形式与消去形式的定型规则都相当直接，见图 1-13。

我们已见过的其他构造的定型规则几乎不变。一处相对较小的改动是：传入的类型上下文 $Delta$ 要在规则中传递下去，以顾及自由的类型变量。与项变量不同，类型变量总可以无限制地使用；很难理解把一个类型变量的使用限制在类型或项中的一处会有什么意义。因此，$Delta$ 的所有部分都从任何规则的结论传到所有前提。我们偶尔还需要附加条件，以检查程序员写下一个类型时，它的自由变量都包含在当前的类型上下文 $Delta$ 中。例如，函数抽象和应用的规则现在写成下面这样。

$ (q(Gamma) quad "FV"(T_1) subset.eq Delta quad Delta ; Gamma, x : T_1 tack t_2 : T_2) / (Delta ; Gamma tack q thin lambda x : T_1 . t_2 : q thin T_1 -> T_2) quad ("T-Abs") $
$ (Delta ; Gamma_1 tack t_1 : q thin T_1 -> T_2 quad Delta ; Gamma_2 tack t_2 : T_1) / (Delta ; Gamma_1 msplit Gamma_2 tack t_1 thin t_2 : T_2) quad ("T-App") $

检验我们的系统有无缺陷，最重要的办法是证明类型代换引理。特别地，这个证明将表明，我们对抽象类型限定符的用法所作的假设是安全的。

*1.3.2　引理〔类型代换〕*

+ 若 $Delta, p ; Gamma tack t : T$ 且 $"FV"(q) in Delta$，则 $Delta ; [p |-> q] Gamma tack [p |-> q] t : [p |-> q] T$。
+ 若 $Delta, a ; Gamma tack t : T$ 且 $"FV"(P) in Delta$，则 $Delta ; [a |-> P] Gamma tack [a |-> P] t : [a |-> P] T$。□

*1.3.3　习题〔★〕*　概述类型代换引理的证明。完成证明需要哪些结构规则？□

在操作上，我们选择用代换来实现多态实例化。因此，操作语义几乎不变。我们只需给出新的计算上下文，并像图 1-14 那样加入多态函数及其应用的求值规则。

#rule-figure("1-14", [线性 λ 演算：多态的操作语义], [])[
#grammar(
  ($E$, [求值上下文：], (($E [P]$, [前类型应用上下文]), ($E [q]$, [限定符应用上下文]))),
)
$ (S ; q thin Lambda a . t) scripts(-->)_beta (S, x |-> q thin Lambda a . t ; x) quad ("E-PFun") $
$ (S(x) = q thin Lambda a . t) / ((S ; x [P]) scripts(-->)_beta (S dealloc(q) x ; [a |-> P] t)) quad ("E-PApp") $
$ (S ; q thin Lambda p . t) scripts(-->)_beta (S, x |-> q thin Lambda p . t ; x) quad ("E-QFun") $
$ (S(x) = q thin Lambda p . t) / ((S ; x [q_1]) scripts(-->)_beta (S dealloc(q) x ; [p |-> q_1] t)) quad ("E-QApp") $
]

=== 数组

数组给线性类型语言带来了一个特殊的问题。如果试图以通常的方式提供从数组中取出元素的操作，比如用数组下标表达式 `a[i]`，我们就需要反映这样一个事实：数组的第 `i` 个元素（且只有第 `i` 个元素）已经被“使用”了。然而，在数组的类型中没有简单的办法反映这种变化，因为通常形式的数组类型（`array(T)`）没有提供任何机制来区分数组中不同元素的性质。

构造元组操作时，我们通过定义一个同时取出元组所有元素的模式匹配构造，避开了这个问题。遗憾的是，对数组却不能如法炮制，因为在 Java 和 ML 这样的现代语言中，数组的长度（因而模式的大小）在编译时是未知的。

另一个行不通的办法，是加入一个特殊的内建迭代器，一次处理数组中的所有元素。然而，这样一来，程序员就无法把数组当作高效的、常数时间随机访问的数据结构来使用；那还不如直接用列表。

摆脱这一困境的一条出路，是把核心的数组访问操作设计成与普通的“get”和“set”操作不同：它们保持指向数组的指针数目，以及指向数组中每个元素的指针数目。由于数组数据结构没有发生需要在类型系统中反映的变化，问题便迎刃而解。利用这一思想，我们将允许程序员定义能容纳任意多个线性对象的线性数组。不仅如此，程序员还能借助便利的、常数时间的随机访问机制，一次一个地访问其中任何一个线性对象。

那么，这些神奇的、保持指针数目的数组访问操作是什么呢？其实我们只需要一个：形如 `swap (a[i],t)` 的交换操作。`swap` 把数组 `a` 的第 `i` 个元素（称之为 `t′`）替换为 `t`，并返回一个（线性的）序对，其中包含新的数组和 `t′`。注意，在这一操作过程中，指向 `t` 和 `t′` 的指针数目都不变。如果调用之前有一个指向 `t` 的指针（作为 `swap` 的实参），那么调用之后也有一个指向 `t` 的指针（来自数组 `a` 内部），`t′` 的情形反之亦然。此外，如果 `a` 的所有元素在交换之前各有一个指向它的指针，那么在交换之后它们也仍然各有一个指向它的指针。因此我们会发现，即便交换操作作用于存放线性对象的线性数组，为它定型也很容易。

除了 `swap`，我们还提供以下函数：根据元素列表分配数组（`array`），确定数组长度（`length`），以及释放数组（`free`）。最后这个操作有些不寻常，它接受两个参数 `a` 和 `f`，其中 `a` 是类型为 `lin array(T)` 的数组，`f` 是类型为 `T→unit` 的函数，它会在数组的每个元素上运行。可以把这个函数看作元素的终结器（finalizer）；它可以用来释放数组元素中的线性成分，从而维持单指针性质。

我们对数组的定义与上一小节的多态系统是兼容的，但为简单起见，我们在简单类型 λ 演算的框架内将其形式化（见图 1-15）。

*1.3.4　习题〔推荐，★〕*　数组分配的定型规则（T-Array）含有标准的包含检查，以保证无限制的数组不能包含线性对象。如果省去这项检查，会出现哪些错误？□

*1.3.5　习题〔★★，↛〕*　有了可变数据结构，就可能在存储中造成环。应当如何修改存储定型规则来考虑这种情况？□

`swap` 和 `free` 函数是相对低级的操作。幸好，用它们构造更便利的高级抽象很容易。例如，下面的代码定义了一些操作由无限制整数组成的线性矩阵的简单函数。

```
type iArray = lin array(int)
type matrix = lin array(iArray)

fun dummy(x:unit):iArray = lin array()
fun freeElem(x:int):unit = ()
fun freeArray(a:iArray):unit = free(a,freeElem)
fun freeMatrix(m:matrix):unit = free(m,freeArray)

fun get(a:matrix,i:int,j:int):lin (matrix * int) =
  split swap(a[i],dummy()) as a,b in
  split swap(b[j],0) as b,k in
  split swap(b[j],k) as b,_ in
  split swap(a[i],b) as a,junk in
  freeArray(junk);
  lin <a,k>

fun set(a:matrix,i:int,j:int,e:int):matrix =
  split swap(a[i],dummy()) as a,b in
  split swap(b[j],e) as b,_ in
  split swap(a[i],b) as a,junk in
  freeArray(junk);
  a
```

#rule-figure("1-15", [线性 λ 演算：数组], [], breakable: true)[
#grammar(
  ($P$, [前类型：], (($dots$, [同前]), ($"array"(T)$, [数组前类型]))),
  ($t$, [项：], (($dots$, [同前]), ($q "array"(t, dots, t)$, [创建数组]), ($"swap"(t[t], t)$, [交换]), ($"length"(t)$, [长度]), ($"free"(t, t)$, [释放]))),
  ($w$, [前值：], (($dots$, [同前]), ($"array"[n, x, dots, x]$, [数组]))),
  ($E$, [求值上下文：], (($dots$, [同前]), ($q "array"(v, dots, v, E, t, dots, t)$, [数组上下文]), ($"swap"(E(t), t)$, [swap 上下文]), ($"swap"(v(E), t)$, [swap 上下文]), ($"swap"(v(v), E)$, [swap 上下文]), ($"length"(E)$, [length 上下文]), ($"free"(E, t)$, [free 上下文]), ($"free"(v, E)$, [free 上下文]))),
)
#section[定型][$Gamma tack t : T$]
$ (q(T) quad Gamma tack t_i : T quad (1 <= i <= n)) / (Gamma tack q "array"(t_1, dots, t_n) : q "array"(T)) quad ("T-Array") $
$ (Gamma tack t_1 : q_1 "array"(T_1) quad Gamma tack t_2 : q_2 "int" quad Gamma tack t_3 : T_1) / (Gamma tack "swap"(t_1[t_2], t_3) : lin (q_1 "array"(T_1) * T_1)) quad ("T-Swap") $
$ (Gamma tack t : q "array"(T)) / (Gamma tack "length"(t) : lin (q "array"(T) * "int")) quad ("T-Length") $
$ (Gamma tack t_1 : q "array"(T) quad Gamma tack t_2 : T -> "unit") / (Gamma tack "free"(t_1, t_2) : "unit") quad ("T-Free") $
#section[求值][$(S ; t) scripts(-->)_beta (S' ; t')$]
$ (S ; q "array"(x_0, dots, x_(n-1))) scripts(-->)_beta (S, x |-> q "array"[n, x_0, dots, x_(n-1)] ; x) quad ("E-Array") $
$ (#math.vec(delim: none, gap: 0.5em, math.display($S(x_i) = q_i j$), math.display($S = S_1, x_a |-> q "array"[n, dots, x_j, dots], S_2$), math.display($S' = S_1, x_a |-> q "array"[n, dots, x_e, dots], S_2$))) / ((S ; "swap"(x_a [x_i], x_e)) scripts(-->)_beta (S' dealloc(q_i) x_i ; lin pair(x_a, x_j))) quad ("E-Swap") $
$ (S(x) = q "array"[n, x_0, dots, x_(n-1)]) / ((S ; "length"(x)) scripts(-->)_beta (S ; lin pair(x, un n))) quad ("E-Length") $
$ (S(x_a) = q "array"[n, x_0, dots, x_(n-1)]) / ((S ; "free"(x_a, x_f)) scripts(-->)_beta (S dealloc(q) x_a ; "App"(x_f, x_0, dots, x_(n-1)))) quad ("E-Free") $
其中
$ "App"(x_f, dot) = () \
  "App"(x_f, x_0, dots) = x_f thin x_0 ; "App"(x_f, dots) $
]

*1.3.6　习题〔★★，↛〕*　用上面提供的函数编写矩阵乘法。你的乘法函数应当返回一个整数，并在此过程中释放两个数组。可以使用任何必要的标准整数运算。□

在上面的例子中，我们需要某种哑值，交换进数组以顶替想要取出的值。对整数和数组来说，找一个哑值很容易。然而，在处理多态类型或抽象类型时，可能无法凭空变出一个类型合适的值。因此，对于某个抽象类型 `a`，我们可能不操作类型为 `q array(a)` 的数组，而操作类型为 `q array(a + unit)` 的选项数组。这样，在需要读出一个值时，我们总有另一个值（`inr ()`）可以换进去顶替它。这类操作通常称为*破坏性读*；在管理结构复杂的数据时，它们是维持单指针性质的常用手段。

=== 引用计数

数组交换和破坏性读都是动态技术，有助于弥补编译时对某个对象使用次数的了解之不足。*引用计数*是另一种目的相似的动态技术。我们不再把指向一个对象的指针数目限制为恰好一个，而是允许任意多个指针指向该对象，并动态地记录这个数目。只有在最后一个引用被使用时，对象才会被释放。

把引用计数整合进当前系统有多种方式。这里我们选择最简单的一种：为引用计数的数据结构增加一个新的限定符 `rc`，并增加允许程序员显式增加（`inc`）和减少（`dec`）计数的操作（见图 1-16）。

具体而言，增加操作接受一个指针参数，把它所指对象的引用计数加一，并在一个（线性的）序对中返回该指针的两份拷贝。减少操作接受两个参数——一个指针和一个函数——其工作方式如下。若所指对象（称之为 `x`）在减少之前的引用计数为 1，就以 `x` 为线性实参执行该函数。由于函数线性地对待 `x`，它会在结束之前释放 `x`。另一种情形，即 `x` 的引用计数大于 1 时，只是把引用计数减一，并不调用函数；该操作返回 unit 作为结果。

#rule-figure("1-16", [线性 λ 演算：引用计数的语法与定型], [])[
#section[语法]
#grammar(
  ($q$, [限定符：], (($dots$, [同前]), ($"rc"$, [引用计数]))),
  ($t$, [项：], (($dots$, [同前]), ($"inc"(t)$, [增加计数]), ($"dec"(t, t)$, [减少计数]))),
)
#section[限定符关系]
$ "rc" qle un quad ("Q-RCUn") $
$ lin qle "rc" quad ("Q-LinRC") $
#section[定型][$Gamma tack t : T$]
$ (Gamma tack t : "rc" P) / (Gamma tack "inc"(t) : lin ("rc" P * "rc" P)) quad ("T-Inc") $
$ (Gamma tack t_1 : "rc" P quad Gamma tack t_2 : lin P -> "unit") / (Gamma tack "dec"(t_1, t_2) : "unit") quad ("T-Dec") $
]

这个系统中主要的定型不变式是：每当一个引用计数的变量出现在静态类型检查上下文中时，就有一份动态的引用计数与之对应。线性定型将保证指向一个对象的引用数目得到正确的维持。

在上下文拆分方面，新的 `rc` 限定符应当与线性限定符同样对待。换言之，引用计数的变量应当恰好放进左侧上下文或右侧上下文中的一个（而不是两个都放）。在包含关系方面，`rc` 限定符介于无限制限定符和线性限定符之间：引用计数的数据结构不能包含在无限制的数据结构中，也不能包含线性的数据结构。图 1-16 给出了为引用计数而增加的相应限定符关系和定型规则。

为了定义引用计数数据结构的执行行为，我们定义一种新的存储值，形如 $"rc"(n) thin w$。整数 $n$ 是引用计数：它记录该值在存储中其他地方或在程序中被引用的次数。

新命令以及引用计数的序对和函数的操作语义汇总在图 1-17 中。为了处理增加和减少引用计数时必须进行的相对复杂的计算，这里出现了几个新的记号。首先，我们稍稍滥用记号，让 $q$ 既可以表示静态限定符 $un$、$lin$ 和 $"rc"$，也可以表示动态限定符 $un$、$lin$ 和 $"rc"(n)$。两种不同的用法可以根据上下文区分。其次，我们扩展记号 $S dealloc(q) x$，使 $q$ 除了 $lin$ 和 $un$ 之外还可以是 $"rc"(n)$。若 $n$ 为 1，则 $S dealloc("rc"(n)) x$ 从 $S$ 中删去绑定 $x |-> "rc"(n) thin w$；否则，$S dealloc("rc"(n)) x$ 把绑定 $x |-> "rc"(n) thin w$ 替换为 $x |-> "rc"(n-1) thin w$。最后，给定存储 $S$ 和变量集合 $X$，我们定义函数 $"incr"(S ; X)$，它产生一个新的存储 $S'$，其中与任何引用计数变量 $x in X$ 对应的引用计数都增加 1。

为了理解引用计数的操作语义如何运作，我们着重看关于序对的规则。线性序对和无限制序对的分配与使用都与之前相同，见规则（E-Pair′）和（E-Split′）。规则（E-PairRC）规定，引用计数序对的分配与其他数据的分配类似，只是动态引用计数必须初始化为 1。当引用计数为 1 时，引用计数序对的使用与其他种类序对的使用完全相同：如规则（E-Split′）所示，我们通过函数 $S dealloc("rc"(n)) x$ 把该序对从存储中删去，并把序对的两个分量代换进项的主体中。当引用计数大于 1 时，规则（E-SplitRC）表明还有额外的复杂之处。更确切地说，如果序对的某个分量（比如 $y_1$）是引用计数的，那么 $y_1$ 的引用计数必须加一，因为 $y_1$ 又有一份拷贝被代换进了 $t$ 的主体中。我们用 incr 函数来处理可能的增加。在大多数方面，引用计数函数的操作规则遵循与引用计数序对相同的原则。增加和减少操作也相对直接。

#rule-figure("1-17", [线性 λ 演算：引用计数的操作语义], [], breakable: true)[
#grammar(
  ($v$, [值：], (($dots$, [同前]), ($"rc"(n) thin w$, [引用计数的值]))),
  ($E$, [求值上下文：], (($dots$, [同前]), ($"inc"(E)$, [inc 上下文]), ($"dec"(E, t)$, [dec 上下文]), ($"dec"(x, E)$, [dec 上下文]))),
)
#section[求值][$(S ; t) scripts(-->)_beta (S' ; t')$]
$ ((q in {un, lin})) / ((S ; q pair(y, z)) scripts(-->)_beta (S, x |-> q pair(y, z) ; x)) quad ("E-Pair'") $
$ (S ; "rc" pair(y, z)) scripts(-->)_beta (S, x |-> "rc"(1) pair(y, z) ; x) quad ("E-PairRC") $
$ (S(x) = q pair(y_1, z_1) quad (q in {un, lin, "rc"(1)})) / ((S ; split x "as" y,z "in" t) scripts(-->)_beta (S dealloc(q) x ; [y |-> y_1][z |-> z_1] t)) quad ("E-Split'") $
$ (S(x) = "rc"(n) pair(y_1, z_1) quad (n > 1) quad "incr"(S ; {y_1, z_1}) = S') / ((S ; split x "as" y,z "in" t) scripts(-->)_beta ((S' dealloc("rc"(n)) x) ; [y |-> y'_1][z |-> z'_1] t)) quad ("E-SplitRC") $
$ ((q in {un, lin})) / ((S ; q thin lambda y : T . t) scripts(-->)_beta (S, x |-> q thin lambda y : T . t ; x)) quad ("E-Fun'") $
$ (S ; "rc" lambda y : T . t) scripts(-->)_beta (S, x |-> "rc"(1) lambda y : T . t ; x) quad ("E-FunRC") $
$ (S(x_1) = q thin lambda y : T . t quad (q in {un, lin, "rc"(1)})) / ((S ; x_1 thin x_2) scripts(-->)_beta (S dealloc(q) x_1 ; [y |-> x_2] t)) quad ("E-App'") $
$ (S(x_1) = "rc"(n) lambda y : T . t quad (n > 1 "且" X = "FV"(lambda y : T . t)) quad "incr"(S ; X) = S') / ((S ; x_1 thin x_2) scripts(-->)_beta (S' dealloc("rc"(n)) x_1 ; [y |-> x_2] t)) quad ("E-AppRC") $
$ ("incr"(S ; {x}) = S') / ((S ; "inc"(x)) scripts(-->)_beta (S' ; lin pair(x, x))) quad ("E-Inc") $
$ ((S(x) = "rc"(n) thin w) quad (n > 1)) / ((S ; "dec"(x, x_f)) scripts(-->)_beta (S dealloc("rc"(n)) x ; un ())) quad ("E-Dec1") $
$ (S = S_1, x |-> "rc"(1) thin w, S_2 quad S' = S_1, x |-> lin w, S_2) / ((S ; "dec"(x, x_f)) scripts(-->)_beta (S' ; x_f thin x)) quad ("E-Dec2") $
]

为了对我们的引用计数语言陈述并证明进展性引理和保持性引理，我们必须对类型系统稍作推广。具体而言，我们的定型上下文必须能够指明：某个引用应当在存储或当前计算中恰好出现 $n$ 次。存储中引用计数的值由这样的上下文描述，上下文拆分关系也作相应的推广。图 1-18 汇总了新增的定型规则。

#rule-figure("1-18", [线性 λ 演算：引用计数的运行时定型], [])[
#section[语法]
#grammar(
  ($Gamma$, [定型上下文：], (($dots$, [同前]), ($Gamma, x : "rc"(n) P$, [rc(n) 上下文]))),
)
#section[存储定型]
$ (tack S : Gamma_1 msplit Gamma_2 quad Gamma_1 tack "rc" w : "rc" P) / (tack S, x |-> "rc"(n) thin w : Gamma_2, x : "rc"(n) P) quad ("T-NextrcS") $
#section[上下文拆分][$Gamma = Gamma_1 msplit Gamma_2$]
$ (Gamma = Gamma_1 msplit Gamma_2 quad n = i + j) / (Gamma, x : "rc"(n) P = (Gamma_1, x : "rc"(i) P) msplit (Gamma_2, x : "rc"(j) P)) quad ("M-RC") $
（当 $i$ 或 $j$ 为 0 时，相应的绑定从上下文中删去）
#section[变量定型]
$ (un (Gamma_1, Gamma_2)) / (Gamma_1, x : "rc"(1) P, Gamma_2 tack x : "rc" P) quad ("T-RCVar") $
]

*1.3.7　习题〔★★★，↛〕*　对带引用计数的简单类型线性 λ 演算（函数与序对）陈述并证明进展性引理与保持性引理。□

== 1.4　有序类型系统 <atapl-1-4>

正如线性类型系统为管理在堆上分配的内存提供了基础，有序类型系统为管理在栈上分配的内存提供了基础。其核心思想是：通过控制交换性质，我们能够保证某些值——在栈上分配的那些值——按先进后出的顺序使用。

为了将这一思想形式化，我们把存储组织成两部分：一是*栈*，它是一个只能从一端（“栈顶”）访问的位置序列；二是*堆*，它就像本章前几节所描述的存储。用无限制或线性限定符引入的序对、函数和其他对象，仍像以前那样在堆上分配。并且与以前一样，线性的序对或函数一经使用就被释放。此外，我们允许程序员在栈上分配简单的数据结构。由于没有交换性质，有序对象只能在它位于栈顶时使用。此时，该有序对象从栈顶弹出。

=== 语法

有序类型系统的整体结构和机制与前几节建立的线性类型系统非常相似。图 1-19 给出了语法。与线性类型系统相比，一个关键的变化是我们引入了显式的顺序执行操作 $"let" x = t_1 "in" t_2$：它先对项 $t_1$ 求值，把结果绑定到 $x$，然后接着对 $t_2$ 求值。这一顺序执行构造让程序员能显式地控制项的求值顺序；既然我们正在引入必须按特定顺序使用的数据，这一点就至关重要。通常可以包含多个嵌套子表达式的项，例如序对的引入和函数应用，在语法上受到限制，使其主要子项都是变量，求值顺序因而一目了然。

另一个主要的新增成分是新的限定符 $ord$，它标记在栈上分配的数据。我们只允许序对和基本类型的值在栈上分配；函数则在无序的堆上分配。因此，我们规定类型 $ord T_1 -> T_2$ 和项 $ord lambda x : T . t$ 在语法上是非良构的。

#rule-figure("1-19", [有序 λ 演算：语法], [])[
#grammar(
  ($q$, [限定符：], (($ord$, [有序]), ($lin$, [线性]), ($un$, [无限制]))),
  ($t$, [项：], (($x$, [变量]), ($q thin b$, [布尔值]), ($"if" t "then" t "else" t$, [条件]), ($q pair(x, y)$, [序对]), ($split t "as" x,y "in" t$, [拆分]), ($q thin lambda x : T . t$, [抽象]), ($x thin y$, [应用]), ($"let" x = t "in" t$, [顺序执行]))),
  ($P$, [前类型：], (($"Bool"$, [布尔类型]), ($T * T$, [序对类型]), ($T -> T$, [函数类型]))),
  ($T$, [类型：], (($q thin P$, [带限定的前类型]),)),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]))),
)
]

有序假设与其他假设一样，在类型检查上下文 $Gamma$ 中记录。然而，它们不服从交换性质。此外，它们在 $Gamma$ 中出现的顺序反映了它们在栈上出现的顺序，最右侧的位置代表栈顶。

=== 定型

建立类型系统的第一步，是确定如何使用假设。与以前一样，无限制假设可以随程序员的意愿多次使用，而线性假设在每条控制流路径上必须恰好使用一次。有序假设在每条控制流路径上必须恰好使用一次，并且按照它们出现的顺序使用。

与以前一样，上下文拆分运算符（$Gamma = Gamma_1 msplit Gamma_2$）帮助正确地传递假设，把上下文 $Gamma$ 分成 $Gamma_1$ 和 $Gamma_2$。从 $Gamma$ 左侧取出的一段有序假设放进 $Gamma_1$，其余的有序假设放进 $Gamma_2$。除此之外，拆分运算符的工作方式与以前相同。在定型规则中，上下文 $Gamma_2$ 由先求值的子表达式使用（因为栈顶在右侧），$Gamma_1$ 则由后求值的子表达式使用。形式上，我们借助两个辅助关系来定义“$=$”关系：“$=_1$”把有序假设放进 $Gamma_1$，“$=_2$”把有序假设放进 $Gamma_2$。见图 1-20。

#rule-figure("1-20", [有序 λ 演算：上下文拆分], [])[
#section[上下文拆分][$Gamma = Gamma_1 msplit Gamma_2$]
$ (Gamma =_2 Gamma_1 msplit Gamma_2) / (Gamma = Gamma_1 msplit Gamma_2) quad ("M-Top") $
$ emptyset =_1 emptyset msplit emptyset quad ("M-Empty") $
$ (Gamma =_1 Gamma_1 msplit Gamma_2) / (Gamma, x : ord P =_1 (Gamma_1, x : ord P) msplit Gamma_2) quad ("M-Ord1") $
$ (Gamma =_2 Gamma_1 msplit Gamma_2) / (Gamma, x : ord P =_2 Gamma_1 msplit (Gamma_2, x : ord P)) quad ("M-Ord2") $
$ (Gamma =_1 Gamma_1 msplit Gamma_2) / (Gamma =_2 Gamma_1 msplit Gamma_2) quad ("M-1to2") $
$ (Gamma =_(1,2) Gamma_1 msplit Gamma_2) / (Gamma, x : lin P =_(1,2) (Gamma_1, x : lin P) msplit Gamma_2) quad ("M-LinA") $
$ (Gamma =_(1,2) Gamma_1 msplit Gamma_2) / (Gamma, x : lin P =_(1,2) Gamma_1 msplit (Gamma_2, x : lin P)) quad ("M-LinB") $
$ (Gamma =_(1,2) Gamma_1 msplit Gamma_2) / (Gamma, x : un P =_(1,2) (Gamma_1, x : un P) msplit (Gamma_2, x : un P)) quad ("M-Un") $
]

建立类型系统的第二步，是确定有序数据结构的包含规则。前面我们看到，如果无限制对象可以包含线性对象，程序员就能写出复制或丢弃线性对象的函数，从而破坏系统的核心不变式。如果线性对象或无限制对象可以包含栈对象，也会出现类似的情况；无论哪种情形，栈对象都可能在已经从栈中弹出之后，被不按顺序地使用。定型规则利用规定了 $ord qle lin qle un$ 的限定符关系 $q_1 qle q_2$，来保证不出现这样的问题。

有序 λ 演算的定型规则见图 1-21。在大多数情况下，包含规则和上下文拆分规则已经概括了类型系统中的棘手之处。序对的规则说明了这一点。引入序对的规则（T-OPair）把传入的上下文拆成两部分 $Gamma_1$ 和 $Gamma_2$；$Gamma_2$ 中的任何有序假设所代表的数据都比 $Gamma_1$ 中的更靠近栈顶。因此，如果序对（$x$）及其两个分量 $x_1$ 和 $x_2$ 都在栈上分配，那么指针 $x$ 最终位于栈顶，$x_2$ 在其下，$x_1$ 在最底下。序对的消去规则（T-OSplit）小心地维持上下文的正确顺序。与上面一样，该规则把上下文拆分成 $Gamma_1$ 和 $Gamma_2$，其中代表栈顶数据的 $Gamma_2$ 用于生成序对的计算 $t_1$。上下文 $Gamma_1, x_1 : T_1, x_2 : T_2$ 用来检查 $t_2$。注意，如果序对的两个分量 $x_1$ 和 $x_2$ 在引入序对时都在栈上分配，那么它们会按正确的顺序重新出现在上下文中。

考虑下面这个函数，它接受依次分配在栈顶的一个布尔值和一个序对。布尔值位于栈的最顶端，整数序对紧随其下（栈顶在右侧）。如果布尔值为真，函数就按给定的顺序留下序对的两个分量（两个无限制整数）；否则就交换它们。

```
λx:ord (ord (int * int) * bool).
  split x as p,b in
  if b then
    p
  else
    split p as i1,i2 in
    ord <i2,i1>
```

#rule-figure("1-21", [有序 λ 演算：定型], [])[
#section[定型][$Gamma tack t : T$]
$ (un (Gamma_1, Gamma_2)) / (Gamma_1, x : T, Gamma_2 tack x : T) quad ("T-OVar") $
$ (un (Gamma)) / (Gamma tack q thin b : q "Bool") quad ("T-OBool") $
$ (Gamma_2 tack t_1 : q "Bool" quad Gamma_1 tack t_2 : T quad Gamma_1 tack t_3 : T) / (Gamma_1 msplit Gamma_2 tack "if" t_1 "then" t_2 "else" t_3 : T) quad ("T-OIf") $
$ (Gamma_1 tack x_1 : T_1 quad Gamma_2 tack x_2 : T_2 quad q(T_1) quad q(T_2)) / (Gamma_1 msplit Gamma_2 tack q pair(x_1, x_2) : q (T_1 * T_2)) quad ("T-OPair") $
$ (Gamma_2 tack t_1 : q (T_1 * T_2) quad Gamma_1, x_1 : T_1, x_2 : T_2 tack t_2 : T) / (Gamma_1 msplit Gamma_2 tack split t_1 "as" x_1,x_2 "in" t_2 : T) quad ("T-OSplit") $
$ (q(Gamma) quad Gamma, x : T_1 tack t_2 : T_2) / (Gamma tack q thin lambda x : T_1 . t_2 : q thin T_1 -> T_2) quad ("T-OAbs") $
$ (Gamma_1 tack x_1 : q thin T_11 -> T_12 quad Gamma_2 tack x_2 : T_11) / (Gamma_1 msplit Gamma_2 tack x_1 thin x_2 : T_12) quad ("T-OApp") $
$ (Gamma_2 tack t_1 : T_1 quad Gamma_1, x : T_1 tack t_2 : T_2) / (Gamma_1 msplit Gamma_2 tack "let" x = t_1 "in" t_2 : T_2) quad ("T-OLet") $
]

=== 操作语义

为了给新的有序类型系统定义操作语义，我们把之前的存储分成两部分：堆 $H$ 和栈 $K$。与之前的存储一样，二者都只是绑定的列表（见图 1-22）。我们还定义几个辅助函数。第一个函数说明向存储中加入一个绑定是什么意思。这很直接：无限制绑定和线性绑定加入堆中，有序绑定加入栈顶。

$ (H ; K), x |-> ord w &= (H ; K, x |-> ord w) \
  (H ; K), x |-> lin w &= (H, x |-> lin w ; K) \
  (H ; K), x |-> un w &= (H, x |-> un w ; K) $

第二个函数规定如何从存储中删去一个绑定。注意，有序释放只会删去位于栈顶的对象。

$ (H ; K, x |-> v) dealloc(ord) x &= H ; K \
  (H_1, x |-> v, H_2 ; K) dealloc(lin) x &= H_1, H_2 ; K \
  (H ; K) dealloc(un) x &= H ; K $

有了这些简单的改动，前几节的求值规则基本上可以原封不动地沿用。不过，我们确实需要为顺序执行增加求值上下文（$"let" x = E "in" t$）及其求值规则：

$ (S ; "let" x = x_1 "in" t_2) scripts(-->)_beta (S ; [x |-> x_1] t_2) quad ("E-Let") $#footnote[原书误作 $[x |-> x_1] t_1$。——译者注]

#rule-figure("1-22", [有序 λ 演算：操作语义], [])[
#grammar(
  ($S$, [存储：], (($H ; K$, [完整的存储]),)),
  ($H$, [堆：], (($emptyset$, [空堆]), ($H, x |-> lin w$, [线性堆绑定]), ($H, x |-> un w$, [无限制堆绑定]))),
  ($K$, [栈：], (($emptyset$, [空栈]), ($K, x |-> ord w$, [栈绑定]))),
)
]

*1.4.1　习题〔推荐，★〕*　如果修改序对构造的语法，允许程序员写嵌套的子表达式（即允许项 $ord pair(t_1, t_2)$，而不只是项 $ord pair(x, y)$），会发生什么？写一个程序来说明。□

*1.4.2　习题〔推荐，★★〕*　写一个使用有序函数并且会卡住的良型程序，以说明允许有序函数（即接纳语法 $ord lambda x : T_1 . t$ 和 $ord T_1 -> T_2$）会带来的问题。□

*1.4.3　习题〔★★★〕*　修改语言，使程序员能够使用在栈上分配的有序函数。这个问题有许多解法，其中一些比另一些更精巧。□

== 1.5　更多应用 <atapl-1-5>

内存管理方面的应用很好地说明了引入子结构类型系统的动机，并为研究其性质提供了具体的框架。然而，子结构类型系统，以及它们控制数据与操作的使用次数和使用顺序的能力，在这一领域之外也找到了许多应用。下面我们非形式地讨论其中几个。

=== 控制时间资源

我们已经研究了用子结构类型系统控制内存、文件等物理资源的几种方式。那么时间资源呢？令人惊讶的是，子结构类型系统在这方面同样可以有所作为：精心设计一门带仿射类型系统（值至多使用一次）的语言，可以保证计算在多项式时间内完成。

首先，我们允许这门多项式时间语言包含仿射的布尔值、序对和（非递归的）函数。此外，为了让事情更有意思，我们在语言中加入仿射列表，它有构造子 `nil` 和 `cons`，以及一个在列表类型的对象上递归的特殊迭代器。这样的迭代器形如：

```
iter (stop ⇒ t1 | x with y ⇒ t2)
```

如果 `t1` 具有类型 `T`，`t2`（在假设 `x` 具有类型 `T1`、`y` 具有类型 `T1 list` 时）也具有类型 `T`，我们的迭代器就定义了一个从 `T1` 列表到类型为 `T` 的对象的函数。在操作上，迭代器检查其输入列表是 `nil` 还是 `cons(hd,tl)`，并执行相应的分支。我们可以用两条简单的规则来定义迭代器的操作。#footnote[由于这里我们不关心内存管理，我们简化了本章前几部分的操作语义：删去显式的存储，改用代换。操作判断形如 $t scripts(-->)_beta t'$，其定义方式大体上与 TAPL 中的操作语义类似。]

$ "iter" ("stop" => t_1 | "hd" "with" "rest" => t_2) "nil" scripts(-->)_beta t_1 quad ("E-IterNil") $
$ ("iter" ("stop" => t_1 | "hd" "with" "rest" => t_2) thin v_2 scripts(-->)_beta^* v'_2) / ("iter" ("stop" => t_1 | "hd" "with" "rest" => t_2) "cons"(v_1, v_2) scripts(-->)_beta [ "hd" |-> v_1 ][ "rest" |-> v'_2 ] t_2) quad ("E-IterCons") $

在第二条规则中，迭代器归纳地作用于 $v_2$，得到结果 $v'_2$，它在项 $t_2$ 中被使用。下面这个大家熟悉的 `append` 函数说明了迭代器的用法。

```
val append : T list→T list→T list =
  iter (
    stop ⇒ λ(l:T list).l
  | hd with rest ⇒ λ(l:T list).cons(hd,rest l))
```

把 `append` 应用于列表 `l1` 时，它构造出一个函数，该函数等待第二个列表 `l2`，并把 `l2` 接到 `l1` 的末尾。显然，`append` 是多项式时间的函数，事实上是线性时间的；但在我们目前所定义的语言中，写出指数时间的算法也毫不费力。例如：

```
val double : T list→T list =
  iter (stop ⇒ nil | hd with rest ⇒ cons(hd,cons(hd,rest)))

val exp : T list→T list =
  iter (stop ⇒ nil | hd with rest ⇒ double (cons(hd,rest)))
```

这里的关键问题在于，写出 `double` 这种会增大其参数规模的迭代器轻而易举。构造出一个这样的迭代器之后，我们就可以像 `exp` 那样，把它用作另一个迭代器的内层循环，造成运行时间的指数级膨胀。但这并不是唯一的问题。高阶函数使构造指数时间的算法更加容易：

```
val compose =
  λ(fg:(T list→T list) * (T list→T list)).
    λ(x:T list).
      split fg as f,g in f (g x)

val junk : T

val exp2 : T list→T list→T list =
  iter (
    stop ⇒ λ(l:T list).cons(junk,l)
  | hd with rest ⇒ λ(l:T list).compose <rest,rest> l)
```

幸而，子结构类型系统可以同时消除这两个问题：它让我们能够定义一类*不增大规模*的函数，并阻止构造 `exp2` 这样惹麻烦的高阶函数。

第一步是要求所有用户定义的对象都具有仿射类型。它们可以使用零次或一次，但不能更多。这一限制立即排除了 `exp2` 这样的程序。`cons` 这样由系统定义的运算符则可以多次使用。

下一步是建立机制，防止迭代器增大其输入的规模。为此，可以修改构造子 `cons`，使它只有在能够获得一个类型为 `R` 的特殊*资源*时才能应用。

```
operator cons : (R,T,T list) → T list
```

类型为 `R` 的资源没有构造子，因此它们不能凭空生成；我们有多少资源，就只能应用多少次 `cons`。我们还把迭代器的语法修改如下。

```
iter (stop ⇒ t1 | hd with tl and r ⇒ t2)
```

在迭代器的第二个子句中，我们只得到一个资源（`r`）可用来分配数据。因此，在 `t2` 中至多能分配一个 cons 单元。这足以让我们重建一个同样长度的列表，却无法写出把列表长度加倍的 `double` 那样的函数，也写不出造成规模指数增长的 `exp`。为了保证外层作用域中的单个资源不会渗入迭代器、在循环的每次迭代中被重复使用，我们要求迭代器是封闭的，这与本章前面几节为递归函数定义的包含规则相呼应。

尽管只限于多项式时间，我们的语言仍然允许以便利的方式写出许多有用的函数。例如，我们仍然可以几乎像以前那样写出 `append`。在迭代过程中拆解列表所得的资源，可以在之后用来重建列表。

```
val append : T list → T list → T list =
  iter (
    stop ⇒ λ(l:T list).l
  | hd with rest and r ⇒ λ(l:T list). cons(r,hd,rest l))
```

如果输入列表附带了适当的“信用”，即未使用的资源，我们也可以写出 `double`。

```
val double : (T*R) list → T list =
  iter (
    stop ⇒ nil
  | hd with rest and r1 ⇒
      split hd as x,r2 in cons(r1,hd,cons(r2,hd,rest)))
```

幸好，我们永远写不出 `exp`——当然，除非给我们的信用在输入列表的规模上是指数级的。即便如此，就我们的全部输入（包括列表和资源）而言，函数 `exp` 也仍然只以线性时间运行。

要证明这门语言中可以定义的所有（一阶）函数都在多项式时间内运行，需要用到相当多的论域理论，超出了本书的范围。不过，热心的读者可以参阅 §1.6，那里列出了包含这些证明的文献。

=== 编译器优化

如果知道一个函数、表达式或数据结构至多被使用一次或至少被使用一次，就能进行许多编译器优化。如果一个对象至多被使用一次，我们就说该对象具有仿射类型；如果它至少被使用一次，我们就说它具有相关（或严格）类型。下面几类优化直接利用了使用信息；其中有几种已经在 Glasgow Haskell 编译器中实现。

- *浮入绑定*。考虑表达式 `let x = e in (λy....x...)`。把这个绑定浮入 lambda 内部，得到新表达式 `λy.let x = e in (...x...)`，是不是个好主意？答案部分取决于所得的函数会被使用多少次。如果它至多使用一次，这种优化就可能是好的：我们也许能免去计算 `e`，而且绝不会把它计算一次以上。
- *内联表达式*。在上面的例子中，如果我们进一步知道 `x` 本身在函数体中至多被使用一次，那么我们可能想用表达式 `e` 代换 `x`。这可能在 `e` 被使用之处引发进一步的局部优化。此外，如果结果发现 `e` 被使用零次（而不是一次），我们就省去了计算它的麻烦。
- *避免 thunk 更新*。在 Haskell 这样的惰性函数式语言中，函数参数的求值被推迟，直到参数在函数体中实际被使用。为了避免每次使用参数时都重新计算它的值，实现者把每个参数做成一个 *thunk*——一个引用，其中或者存放着需要运行的计算，或者存放着值本身。thunk 第一次被使用时，计算会运行并产生所需的结果。一般而言，这个结果会存回 thunk 中，供以后每次使用该参数时直接取用。然而，如果编译器能够确定这个数据结构至多被使用一次，就可以省去这次 thunk 更新。
- *急切求值*。如果能断定一个 Haskell 表达式至少被使用一次，我们就可以立即对它求值，完全避免创建 thunk。

上面描述的优化可以分两个阶段实现。第一阶段是程序分析，可以实现为仿射和/或相关类型推断。分析阶段之后，编译器利用所得信息来变换程序。把编译器优化表述为类型推断加上类型制导的翻译，与其他技术相比有许多优点。首先，类型语言可以用来跨模块边界传递优化信息。这有助于把过程内优化扩展为过程间优化。其次，在一遍优化中得到的类型信息可以保留下来，传给后续的优化遍，或传给编译器的后端，在那里用来生成第 4 章和第 5 章讨论的有类型汇编语言或携带证明的代码。

== 1.6　注记 <atapl-1-6>

子结构逻辑由来已久，至少可以追溯到 Orlov（1928），他将相关逻辑的蕴涵片段公理化。稍后，Moh（1950）和 Church（1951）为如今称为 *R* 的相关逻辑给出了另外的公理化。同一时期，Church 正在普林斯顿大学发展他的 λ 演算理论，而他的 λI 演算（1941）——它不允许对不在项体中自由出现的变量作抽象——是第一个子结构 λ 演算。Lambek（1958）提出了第一个“有序逻辑”，并用它来推理自然语言的句子结构。较近的时候，Girard（1987）发展了线性逻辑，它既控制收缩又控制弱化，同时又通过无限制模态“!”提供了直觉主义逻辑的全部能力。O’Hearn 和 Pym（1999）表明，bunched 蕴涵逻辑（logic of bunched implications）提供了另一种既能控制结构规则、又能重新获得直觉主义逻辑全部能力的途径。

关于子结构逻辑历史的全面叙述，请参阅 Došen（1993）——一般认为“子结构逻辑”一词是他首创的——或 Restall（2005）。Restall 关于子结构逻辑的教科书（2000）为希望研究这些逻辑的证明论或模型论技术细节的读者提供了良好的起点。

Reynolds 开创了程序设计语言中子结构类型系统的研究，他发展了*干扰的语法控制*（syntactic control of interference）（1978；1989），它防止两个引用绑定到同一个变量，从而便于对 Algol 程序进行推理。后来，Girard 对线性逻辑的发展启发了许多研究者开发带线性类型的函数式语言。这些新类型系统的主要应用之一，是在纯函数式语言中控制效应，并使数组的原地更新成为可能。

Lafont（1988）是最早研究带线性类型的程序设计语言的人之一，他开发了一台线性抽象机。随后有许多其他研究者跟进，其中包括 Baker（1992），他非形式地展示了如何把 Lisp 编译为一种线性汇编语言，其中所有的分配、释放和指针操作都是完全显式的，却又是安全的。另一项有影响的工作出自 Chirimar、Gunter 和 Riecke（1996），他们发展了线性逻辑基于引用计数的一种解释。这里描述的引用计数方案直接受到 Chirimar 等人工作的启发，但技术设定略有不同：我们有显式的操作来增减引用计数，而在 Chirimar 的系统中计数的增减是隐式进行的。证明我们的引用计数系统可靠所用的不变式是 Stephanie Weirich 提出的。Turner 和 Wadler（1999）总结了经由 Curry–Howard 同构直接从 Girard 的线性逻辑中得到的两种计算解释。它们与本章的叙述不同，因为那两种解释都没有做到既有可共享、可使用的数据结构，又有释放操作。遗憾的是，这两项特性同时出现时，似乎与直接由线性逻辑及其单一的无限制模态导出的类型系统不相容。

带两类类型（一类线性的，一类无限制的）的实用线性类型系统的发展，始于 Wadler 在九十年代初的工作（1990）。本章的叙述源自 Wadler 的工作，也受到 Wansbrough 和 Peyton Jones（1999）以及 Walker 和 Watkins（2001）工作的启发。Wansbrough 和 Peyton Jones 在他们的系统中，除了这里描述的许多特性之外，还加入了限定符子类型和有界参数多态。Walker 和 Watkins 在带线性类型的语言中加入了引用计数特性，还加入了内存区域。借助一般的上下文拆分运算符来表述系统的思想，取自 Cervesato 和 Pfenning 对 Linear LF 的表述（2002）。

§1.2 中描述的算法式类型系统，解决了线性逻辑程序设计和定理证明文献中通常所说的*资源管理问题*。本章叙述中的许多想法来自 Cervesato、Hodas 和 Pfenning（2000）的工作，他们解决了考虑线性逻辑的加性联结词时出现的更一般的问题。Hofmann 在解决一门线性定型的函数式语言的类型推断问题时（1997a），采用了与此相关的方法。

这里发展的有序类型系统源自 Polakow 和 Pfenning 的有序逻辑（1999），正如上面提到的实用线性类型系统源自线性逻辑一样。它也受到 Petersen、Harper、Crary 和 Pfenning（2003）的有序 λ 演算的启发，尽管二者在技术上有些差别。Ahmed 和 Walker（2003）以及 Ahmed、Jia 和 Walker（2003）使用一种有序的模态逻辑来刻画内存不变式，并把这些逻辑规格说明整合进了一门低级有类型语言。Igarashi 和 Kobayashi（2002）用有序类型探讨了更一般的资源使用分析问题。此外，他们还为自己的类型系统开发了有效的类型推断算法。

最近，O’Hearn（2003）提出了*bunched 定型*（bunched typing），这是一种新的子结构定型形式，用来控制可变变量之间的干扰，推广了 Reynolds 早先关于干扰的语法控制的工作。这些 bunched 类型源自 O’Hearn 和 Pym（1999）早先关于 bunched 逻辑的工作。Reynolds、Ishtiaq 和 O’Hearn（Reynolds，2000；Ishtiaq 和 O’Hearn，2001）一道，用 bunched 逻辑开发了一个验证显式分配和释放数据的程序的系统。

分析和推理程序的时间与空间复杂度，一直是计算机科学的重要组成部分。然而，利用程序设计语言技术，特别是类型系统，来自动约束程序的复杂度，则是较为晚近的事。例如，Bellantoni 和 Cook（1992）以及 Leivant（1993）发展了控制递归函数的使用及其复杂度的直谓系统。在他们的系统中，恰好可以写出所有的多项式时间函数，而且只能写出这些函数。然而，一般不能复合函数，因此许多“显然”是多项式时间的算法无法在他们的系统中自然地编写。Girard（1998）、Hofmann（2000；1999）以及 Bellantoni、Niggl 和 Schwichtenberg（2000）展示了如何用线性类型系统来缓解其中一些困难。本章介绍的材料源自 Hofmann 的工作。

子结构类型系统在程序设计实践中最成功、最广泛的应用之一，见于 Concurrent Clean 程序设计语言（Nöcker、Smetsers、van Eekelen 和 Plasmeijer，1991）。Clean 是一门商业开发的纯函数式程序设计语言。它使用唯一性类型（uniqueness types）（Barendsen 和 Smetsers，1993）——线性类型的一种变体——以及严格性注解（Nöcker 和 Smetsers，1993），来帮助支持并发、I/O 和数组的原地更新。其实现速度很快，并有广泛的程序开发工具全面支持，包括用于项目管理的集成开发环境和 GUI 库，这些全都是用 Clean 自身开发的。

子结构类型系统在 Glasgow Haskell 编译器的中间语言中也大显身手。例如，Turner、Wadler 和 Mossin（1995）以及 Wansbrough 和 Peyton Jones（1999）展示了如何利用仿射类型和仿射类型推断来优化程序，正如本章前面所讨论的那样。他们还大量使用严格性分析来避免创建 thunk。

最近，研究者开始探索如何把子结构类型系统与依赖类型以及第 2 章和第 3 章所描述的那类效应系统结合起来。依赖类型与子结构类型的结合，为强制实施安全的内存管理以及更一般的资源使用协议提供了非常强大的工具。例如，DeLine 和 Fähndrich 开发了 Vault（2001；2002），这门程序设计语言使用静态能力（Walker、Crary 和 Morrisett，2000）（线性类型与效应的一种混合形式），在 Microsoft Windows 设备驱动程序中强制实施各种不变式，包括加锁协议、内存管理协议等。Cyclone（Jim 等，2002；Grossman 等，2002）是 C 的一个完全类型安全的替代品，它也使用线性类型和效应，让程序员对内存的分配和释放进行细粒度的控制。在这些例子中，作者们都没有拘泥于这里描述的纯线性类型。相反，他们沿着这一课题上一长串研究工作的路线（Wadler，1990；Odersky，1992；Kobayashi，1999；Smith、Walker 和 Morrisett，2000；Aspinall 和 Hofmann，2002；Foster、Terauchi 和 Aiken，2002；Aiken、Foster、Kodumal 和 Terauchi，2003），在语言中加入强制转换，允许线性定型的对象在某些上下文中暂时有别名。
