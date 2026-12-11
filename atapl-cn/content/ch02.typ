#import "figures/rules.typ": added, derivation, grammar, infer, rule-figure, section

#let LF = $lambda_"LF"$
#let kd = math.class("relation", $::$)
// 算法式判断的十字转门 ⊢▶
#let atk = math.class("relation", $tack#h(-0.1em)scripts(triangle.filled.small.r)$)
#let wh = math.class("relation", $equiv_"wh"$)
#let stb = $scripts(-->)_beta$
#let stw = $scripts(-->)_"wh"$

= 第 2 章　依赖类型 <atapl-2>

#align(right)[_David Aspinall、Martin Hofmann_]

在最一般的意义上，依赖类型就是取值为类型的函数。按照这个定义，$F_omega$ 中像 `Pair` 这样的类型算子也算在内：把 `Pair` 应用于两个类型 `S` 和 `T`，就得到类型 `Pair S T`，其元素是由 `S` 的元素 `s` 和 `T` 的元素 `t` 组成的序对 `(s, t)`（见 TAPL 第 29 章）。不过，“依赖类型”这个术语通常专指其中的一类，即把*项*映为类型的函数。本章研究的就是这种依赖关系。#footnote[本章研究的系统是依赖类型 λ 演算 $LF$（图 2-1、2-2），并扩展了 Σ 类型（图 2-5）和构造演算（图 2-7）。相应的 OCaml 实现名为 `deptypes`，可在本书网站上找到。]

== 2.1　动机 <atapl-2-1>

我们先看几个有代表性的例子，了解类型对项的依赖会在哪些地方自然出现。

=== 向量与格式串的程序设计

用依赖类型编程，最典型的例子要从向量（一维数组）的类型族讲起：

```
Vector :: Nat → ∗
```

这个 kinding 断言是说，`Vector` 把自然数 `k:Nat` 映为一个类型。其想法是，类型 `Vector k` 包含长度为 `k`、元素属于某个固定类型（比如 `data`）的向量。

要使用向量，先得有引入向量的方式。一个有用的初始化函数接受长度 `n` 和一个 `data` 类型的值 `t`，返回一个向量，其 `n` 个元素全都置为 `t`。这样一个 `init` 函数的定型写作

```
init : Πn:Nat. data → Vector n
```

而应用 `init k t` 具有类型 `Vector k`。

`init` 的类型引入了*依赖积类型*（或称“Pi 类型”），写作 $Pi x : S . T$。这个类型推广了简单类型 λ 演算的箭头类型：具有该类型的函数，把元素 $s : S$ 映为 $[x |-> s] T$ 的元素。与简单类型的情形不同，具有 Π 类型的函数，其结果类型可以随所给的实参而变化。据 Seldin（2002）所说，Π 类型可以追溯到 Curry，因而几乎与 λ 演算本身一样古老。

构造向量还有一种更有意思的方式，即用空向量常量 `empty : Vector 0`，加上一个构造更长向量的构造子：

```
cons : Πn:Nat. data → Vector n → Vector (n+1).
```

`cons` 的定型表明，`cons` 接受三个实参：一个自然数 `n`、一个 `data` 类型的元素和一个长度为 `n` 的向量，结果是一个长度为 `n+1` 的向量。例如，若 `v : Vector 5` 且 `x : data`，则 `cons 5 x v : Vector 6`。

依赖积类型 $Pi x : S . T$ 与 System F 的全称类型 $forall X . T$ 有几分相似。类型为 $forall X . T$ 的项 $t$，应用后的类型也随所给的实参而变化；只不过对类型抽象来说，实参是类型而不是项：若 $A$ 是类型，则 $t thin A : [X |-> A] T$。在 System F（以及 $F_omega$）中，类型只随类型实参而变化；而在依赖类型论中，类型可以随项层面的实参而变化。

熟悉普通数组编程的读者会想到，如果用数组类型代替向量，就可以避免依赖定型。一维数组的初始化函数可以赋予简单类型 `Nat → data → Array`，其中 `Array` 是元素类型为 `data` 的数组的类型。依赖定型的意义在于，它更多地揭示了项的行为；利用这些信息，类型系统可以给出更精确的定型，排除更多行为不良的项。例如，有了向量的依赖类型，就可以为返回非空向量第一个元素的函数定型：

```
first : Πn:Nat.Vector(n+1) → data
```

函数 `first` 永远不可能应用于空向量——类型系统本身就表达了非空性！这是一项有用的收获。如果用普通数组代替依赖类型的向量，就需要某种特殊的办法，来处理把 `first` 应用于空数组的情形：可以返回一个临时拼凑的默认元素，也可以借助语言提供的异常机制来指示错误。无论哪种办法，都不如干脆不让程序员写出 `first` 的非法应用来得利落。

我们说过，$Pi x : S . T$ 推广了简单类型 λ 演算的函数空间 $S -> T$。事实上，可以直接把 $S -> T$ 当作一个缩写：

$ S -> T = Pi x : S . T quad "其中" x "不在" T "中自由出现" $

例如，$Pi x : "Nat" . "Nat"$ 与 $"Nat" -> "Nat"$ 完全等价。为了便于阅读，只要可能，我们就继续使用箭头 $->$。

依赖定型对函数很有用，另一个常为人津津乐道的例子是 C 语言的 `sprintf`。#footnote[如果格式不用字符串表示，而用适当的高阶函数表示，那么在 ML 中不用依赖类型也可以为类似 `sprintf` 的格式化函数定型。详见 Danvy（1998）。]回忆一下，`sprintf` 接受一个格式串和一列实参，实参的类型必须与格式串中的声明相符。它把所给的实参转换为字符串并返回。`sprintf` 的一种简化形式可以有如下定型：

```
sprintf : Πf:Format. Data(f) → String
```

这里假定 `Format` 是有效打印格式的类型（例如看作字符列表），`Data(f)` 是与格式 `f` 相对应的数据的类型。函数 `Data(f)` 计算格式串所描述的类型，其定义可能包括下面这样的子句：

```
Data([])         = Unit
Data("%d"::cs)   = Nat * Data(cs)
Data("%s"::cs)   = String * Data(cs)
Data(c::cs)      = Data(cs)
```

这个例子与向量的情形颇为不同。向量是*一致*的：我们引入的操作以长度 `n` 为参数，类型族 `Vector n` 以 `n` 为索引。而对格式串，我们通过对值作情形分析来构造类型 `Data(f)`，它可以以任意的方式依赖于 `f`。不出所料，在实用的程序设计类型系统中，这种不一致的依赖类型更难处理。

*2.1.1　习题〔★〕*　为一些熟悉的数据类型及其操作设想依赖定型。例如，考虑大小为 $n * m$ 的矩阵以及矩阵乘法的定型，再考虑一种日期类型，其中“日”的取值范围随月份而定。□

=== Curry–Howard 对应

依赖定型还有一个颇为不同的来源，即 Curry–Howard 对应，也就是“命题即类型”这一口号（Howard，1980）。在这一对应之下，简单类型对应于构造性逻辑蕴涵片段中的命题。一个公式有证明，当且仅当相应的类型有居留项。例如，公式

$ ((A -> B) -> A) -> (A -> B) -> B $

在构造性逻辑中是有效的，同时也有居留项，即 $lambda f . lambda u . u (f thin u)$。这一对应背后的哲学思想是：蕴涵 $A ==> B$ 的构造性证明，应当理解为一个过程，它把 $A$ 的任意给定证明变换为 $B$ 的证明。

如果命题是类型，那么证明就是项。我们可以引入一个类型构造子 `Prf`，它把公式 $A$（理解为类型）映为其证明的类型 $"Prf" A$；于是 $A ==> B$ 的证明就成了一个类型为 $"Prf" A -> "Prf" B$ 的 λ 项。类型构造子 `Prf` 常常省略不写，在记号上把命题与其证明的类型等同起来。这样，$A ==> B$ 的证明就是任意一个类型为 $A -> B$ 的项。

把这一对应推广到一阶谓词逻辑，自然就引出依赖类型：类型 $A$ 上的谓词 $B$ 看作 $A$ 上取值为类型的函数；全称量化 $forall x : A . B(x)$#footnote[原书误作 $forall x : A . B(a)$。——译者注]的证明，在构造性的意义下是这样一个过程：给定类型 $A$ 的任意元素 $x$，它产生 $B(x)$ 的证明。因此，在 Curry–Howard 对应之下，我们应当把全称量化等同于依赖积：$forall x : A . B(x)$ 的证明是 $Pi x : A . B(x)$ 的成员。事实上，依赖定型的主角之一 Per Martin-Löf（1984）正是受到这一推广的启发。特别是，他引入了存在量化和相等在类型论中的对应物，即 Σ 类型和恒等类型，下一个例子会用到它们。

Curry–Howard 对应有一项重要应用：可以自由地混用命题与（程序设计语言的）类型。例如，访问长度为 $n$ 的向量元素的索引函数 $"ith"(n)$，可以赋予类型

$ Pi n : "Nat" . Pi l : "Nat" . "Lt"(l, n) -> "Vector"(n) -> T $

其中 $"Lt"(l, n)$ 是断言 $l$ 小于 $n$ 的命题。或许更有意思的是，我们可以把类型与限制其元素的公理打包在一起。例如，对某个类型 $T$，由 $T$ 上满足结合律的二元运算构成的类型可以写成

$ Sigma m : T -> T -> T . Pi x : T . Pi y : T . Pi z : T . "Id" thin (m(x, m(y, z))) thin (m(m(x, y), z)) $

这里 $Sigma x : A . B(x)$ 是由序对 $(a, b)$ 构成的类型，其中 $a : A$ 且 $b : B(a)$；$"Id" t_1 thin t_2$ 是等式 $t_1 = t_2$ 的证明的类型。在 Martin-Löf 类型论中，存在量化用 Σ 类型来表示，其想法是：$exists x : A . B(x)$ 的构造性证明由两部分组成，一是类型 $A$ 的一个成员 $a$，二是 $B(a)$ 的一个证明，也就是 $B(a)$ 的一个成员；换言之，这样的证明就是 $Sigma a : A . B(a)$ 的一个元素。

*2.1.2　习题〔★〕*　写出一个类型，表示选择公理的一个构造性版本。该公理说的是：如果对类型 $A$ 的每个元素 $a$，都存在 $B$ 的一个元素 $b$ 使得 $P(a, b)$，那么存在一个函数 $f$，它把任意 $x : A$ 映为 $B$ 的一个元素，使得 $P(x, f thin x)$。□

*2.1.3　习题〔★〕*　设 $f : A -> C$、$g : B -> C$ 是两个陪域相同的函数。用集合论记号，可以构造它们的拉回 ${(a, b) in A times B | f thin a = g thin b}$。用 $Sigma$ 和 $"Id"$ 定义一个类似的类型。□

=== 逻辑框架

依赖类型还可以用来表示其他类型论和形式系统。假设我们有一个依赖类型的实现，想借它快速得到一个简单类型 λ 演算的类型检查器，粗糙些也无妨，那么可以作如下声明：

```
Ty    :: ∗
Tm    :: Ty → ∗
base  : Ty
arrow : Ty → Ty → Ty
app   : ΠA:Ty.ΠB:Ty.Tm(arrow A B) → Tm A → Tm B
lam   : ΠA:Ty.ΠB:Ty.(Tm A → Tm B) → Tm(arrow A B)
```

这里 `Ty` 是简单类型表达式的类型；对于 `A:Ty`，`Tm A` 是类型为 `A` 的 λ 项的类型。常量 `base:Ty` 表示基类型，函数 `arrow` 表示箭头类型的构成。至于项，函数 `app` 接受两个类型 `A`、`B`，一个类型为 `arrow A B` 的项和一个类型为 `A` 的项，产生一个类型为 `B` 的项，即前一项对后一项的应用。

颇为有趣的是，与 λ 抽象相对应的函数 `lam` 接受一个“函数”，这个“函数”把类型为 `A` 的项映为类型为 `B` 的项；`lam` 返回的则是一个类型为 `arrow A B` 的项。这种做法是用一个层次上的函数来表示另一个层次上的依赖关系，在表示带绑定子的语法时尤其有用，这一技术称为*高阶抽象语法*。

现在，我们可以表示一些熟悉的项，例如 `A:Ty` 上的恒等函数：

```
idA = lam A A (λx:Tm A.x)
```

又如类型 `A` 上的 Church 数 2：

```
two = λA:Ty.lam A (arrow (arrow A A) A)
        (λx:Tm A.lam _ _ (λf:Tm(arrow A A).
                     app _ _ f (app _ _ f x)))
```

（为了便于阅读，一些显然的类型实参用下划线代替了。）

一门逻辑由语法和证明系统构成，*逻辑框架*就是提供机制来表示这二者的系统。具体的表示机制随框架而异，但爱丁堡逻辑框架（Harper、Honsell 和 Plotkin，1993）所体现的一种方法可以用“判断即类型”这一口号来概括：用类型来刻画逻辑中的判断。#footnote[判断是一门逻辑或一个类型系统中的陈述，例如良构性、可推导性、良类型性。在 LF 中，这些判断表示为类型，判断的推导则表示为这些类型的成员。]

*2.1.4　习题〔★〕*　上面给出了简单类型项的表示。写出一些定型声明，为这种表示引入一个表达求值关系的判断。你应当从一个类型族 `Eval` 开始，它以简单类型 `A` 和两个类型为 `Tm A` 的项为参数；然后声明四个项，分别表示定义单步 β 归约相容闭包的各条规则。□

== 2.2　纯一阶依赖类型 <atapl-2-2>

本节介绍最简单的依赖类型系统之一，这里的表述称为 $LF$。顾名思义，它的基础是上面提到的爱丁堡 LF 所依托的类型系统，只是作了简化。$LF$ 类型论推广了简单类型 λ 演算：用依赖积类型 $Pi x : S . T$ 代替箭头类型 $S -> T$，并引入类型族。它是*纯*的，即只有 Π 类型；又是*一阶*的，即不包含像 $F_omega$ 中那样的高阶类型算子。在 Curry–Howard 对应之下，这个系统对应于一阶谓词演算的 $forall, ->$ 片段。

=== 语法

$LF$ 的主要定义见图 2-1 和图 2-2。项与简单类型 λ 演算 $lambda_->$ 的项相同。类型包括类型变量 $X$，它们可以在上下文中声明，但从不作为绑定变量出现。类型变量既可以代表真类型，也可以代表 $"Vector" kd "Nat" -> *$ 这样的类型族。我们可以在某个固定的初始上下文中声明类型变量和项变量，用来模拟程序设计语言的内建类型与运算符。#footnote[严格地说，我们应当把*签名*看作上下文的一种特殊形式，并把其中声明的项变量和类型变量看作语言的常量。后面转向能够定义数据类型的更丰富的类型论时，就不必这样做了。]除了变量之外，类型还可以是依赖积或类型族应用。类型族应用把类型族实例化，例如对于 $k : "Nat"$ 给出 $"Vector" k$ 这样的类型。

真类型与类型族用 kind 来区分：真类型具有 kind $*$，类型族则具有形如 $Pi x : T . K$ 的依赖积 kind。

上下文可以绑定项变量和类型变量。

#rule-figure("2-1", [一阶依赖类型（$LF$）], [$LF$], breakable: true)[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]))),
  ($T$, [类型：], (($X$, [类型／类型族变量]), ($Pi x : T . T$, [依赖积类型]), ($T thin t$, [类型族应用]))),
  ($K$, [kind：], (($*$, [真类型的 kind]), ($Pi x : T . K$, [类型族的 kind]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]), ($Gamma, X kd K$, [类型变量绑定]))),
)
#section[良构 kind][$Gamma tack K$]
$ Gamma tack * quad ("Wf-Star") $
$ (Gamma tack T kd * quad Gamma, x : T tack K) / (Gamma tack Pi x : T . K) quad ("Wf-Pi") $
#section[kinding][$Gamma tack T kd K$]
$ (X kd K in Gamma quad Gamma tack K) / (Gamma tack X kd K) quad ("K-Var") $
$ (Gamma tack T_1 kd * quad Gamma, x : T_1 tack T_2 kd *) / (Gamma tack Pi x : T_1 . T_2 kd *) quad ("K-Pi") $
$ (Gamma tack S kd Pi x : T . K quad Gamma tack t : T) / (Gamma tack S thin t kd [x |-> t] K) quad ("K-App") #box[#footnote[这里的 $kd$ 原书误作“$:$”；下文的规则 QT-App、QT-Refl、KA-App、DML-K-App 和引理 2.4.4 第 2 条中有同样的笔误，一并改正。——译者注]] $
$ (Gamma tack T kd K quad Gamma tack K equiv K') / (Gamma tack T kd K') quad ("K-Conv") $
#section[定型][$Gamma tack t : T$]
$ (x : T in Gamma quad Gamma tack T kd *) / (Gamma tack x : T) quad ("T-Var") $
$ (Gamma tack S kd * quad Gamma, x : S tack t : T) / (Gamma tack lambda x : S . t : Pi x : S . T) quad ("T-Abs") $
$ (Gamma tack t_1 : Pi x : S . T quad Gamma tack t_2 : S) / (Gamma tack t_1 thin t_2 : [x |-> t_2] T) quad ("T-App") $
$ (Gamma tack t : T quad Gamma tack T equiv T' kd *) / (Gamma tack t : T') quad ("T-Conv") $
]

#rule-figure("2-2", [一阶依赖类型（$LF$）——等价规则], [$LF$], breakable: true)[
#section[kind 等价][$Gamma tack K equiv K'$]
$ (Gamma tack T_1 equiv T_2 kd * quad Gamma, x : T_1 tack K_1 equiv K_2) / (Gamma tack Pi x : T_1 . K_1 equiv Pi x : T_2 . K_2) quad ("QK-Pi") $
$ (Gamma tack K) / (Gamma tack K equiv K) quad ("QK-Refl") $
$ (Gamma tack K_1 equiv K_2) / (Gamma tack K_2 equiv K_1) quad ("QK-Sym") $
$ (Gamma tack K_1 equiv K_2 quad Gamma tack K_2 equiv K_3) / (Gamma tack K_1 equiv K_3) quad ("QK-Trans") $
#section[类型等价][$Gamma tack S equiv T kd K$]
$ (Gamma tack S_1 equiv T_1 kd * quad Gamma, x : T_1 tack S_2 equiv T_2 kd *) / (Gamma tack Pi x : S_1 . S_2 equiv Pi x : T_1 . T_2 kd *) quad ("QT-Pi") $
$ (Gamma tack S_1 equiv S_2 kd Pi x : T . K quad Gamma tack t_1 equiv t_2 : T) / (Gamma tack S_1 thin t_1 equiv S_2 thin t_2 kd [x |-> t_1] K) quad ("QT-App") $
$ (Gamma tack T kd K) / (Gamma tack T equiv T kd K) quad ("QT-Refl") $
$ (Gamma tack T equiv S kd K) / (Gamma tack S equiv T kd K) quad ("QT-Sym") $
$ (Gamma tack S equiv U kd K quad Gamma tack U equiv T kd K) / (Gamma tack S equiv T kd K) quad ("QT-Trans") $
#section[项等价][$Gamma tack t_1 equiv t_2 : T$]
$ (Gamma tack S_1 equiv S_2 kd * quad Gamma, x : S_1 tack t_1 equiv t_2 : T) / (Gamma tack lambda x : S_1 . t_1 equiv lambda x : S_2 . t_2 : Pi x : S_1 . T) quad ("Q-Abs") $
$ (Gamma tack t_1 equiv s_1 : Pi x : S . T quad Gamma tack t_2 equiv s_2 : S) / (Gamma tack t_1 thin t_2 equiv s_1 thin s_2 : [x |-> t_2] T) quad ("Q-App") $
$ (Gamma, x : S tack t : T quad Gamma tack s : S) / (Gamma tack (lambda x : S . t) thin s equiv [x |-> s] t : [x |-> s] T) quad ("Q-Beta") $
$ (Gamma tack t : Pi x : S . T quad x in.not "FV"(t)) / (Gamma tack lambda x : S . t thin x equiv t : Pi x : S . T) quad ("Q-Eta") #box[#footnote[原书左边误作 $lambda x : T . t thin x$。——译者注]] $
$ (Gamma tack t : T) / (Gamma tack t equiv t : T) quad ("Q-Refl") $
$ (Gamma tack t equiv s : T) / (Gamma tack s equiv t : T) quad ("Q-Sym") $
$ (Gamma tack s equiv u : T quad Gamma tack u equiv t : T) / (Gamma tack s equiv t : T) quad ("Q-Trans") $
]

=== 类型检查规则

图 2-1 中的规则定义了三种判断形式，分别用于检查 kind 的构成、kinding 和定型。

这个系统中最具特色的定型规则，是项的抽象规则和应用规则，二者都改用了 Π 类型。抽象规则引入依赖积类型，并检查定义域类型 $S$ 是良构的：

$ (Gamma tack S kd * quad Gamma, x : S tack t : T) / (Gamma tack lambda x : S . t : Pi x : S . T) quad ("T-Abs") $

项应用规则消去具有这种类型的项，把操作数代换进 Π 类型：

$ (Gamma tack t_1 : Pi x : S . T quad Gamma tack t_2 : S) / (Gamma tack t_1 thin t_2 : [x |-> t_2] T) quad ("T-App") $

T-Abs 中的良构性检查利用 kinding 规则来确保 $S$ 是一个类型。注意，这一检查可能又会调用定型规则，因为规则 K-App 要检查类型族的实例化。kind 构成判断也会检查类型的良构性（在 Wf-Pi 的第一个前提中），因此这三种判断形式实际上是相互定义的。由此带来的一个后果是，要证明这个系统的性质，通常得对不同的判断形式同时进行，以推导高度作为总的度量，或者采用同时的结构归纳。

有两条转换规则 K-Conv 和 T-Conv，用来把一个 kind 或类型替换为与之等价的另一个。

kind 的一般形式是 $Pi x_1 : T_1 . dots x_n : T_n . *$，但在定型规则中，只需要检查某个类型是不是 kind 为 $*$ 的真类型。尽管如此，我们还是加入了 K-Conv，以确保 kinding 对 $T_i$ 内部的转换封闭。系统中没有借助抽象来构成 kind 的机制，所以 kind 不是 $*$ 的对象只能在上下文中声明，别无其他构造方式。

=== 等价规则

任何类型系统都要回答一个主要问题：两个类型何时应当视为等价？应用规则 T-App 和 K-App 尤其需要类型等价：要说明某个实参的类型可以为函数或类型族所接受，可能需要用规则 T-Conv 来转换类型。事实上，后面引入的算法式定型规则表明，只有这里才需要类型等价。

那么，类型等价的概念应当是什么呢？如果不加入特殊的相等公理，可以考虑由类型结构自然产生的相等概念。有了依赖类型，一个自然的想法是：如果两个类型只在其项成分上有所不同，而这些项成分本身应当视为相等，就把这两个类型等同起来。于是，问题就归结为考虑项相等的概念。

第一个例子是含有 β 可约式的类型族应用：我们认为 β 等价的 λ 项是相等的，所以 $T thin ((lambda x : S . x) thin z) equiv T thin z$。一个稍有不同、也更具体的例子是 `Vector` 族的两个不同的应用：$"Vector" (3 + 4) equiv "Vector" 7$。这两对类型，类型检查器都应当认作等价，这看来是合理的。但我们很快就会遇到更复杂的等价，其中涉及更多的计算，一般情形下甚至需要证明。例如，假设 $x$ 是类型为 `Nat` 的未知值，$f : "Nat" -> "Nat"$ 是一个行为已知的函数。如果恰好对所有 $x$ 都有 $f thin x = 7$，那么 $"Vector" (f thin x) equiv "Vector" 7$ 成立，但要把这个等式加进自动类型检查器就比较难了。

因此，在依赖类型系统中纳入何种形式的类型等价，是系统设计中的核心考量。人们研究过许多不同的选择，得到了性质根本不同的系统。各系统之间最显著的区别在于类型检查是否可判定。

第一种选择是只纳入显而易见的基本等式。这是 Martin-Löf 所偏爱的观点，他认为*定义相等*才是恰当的等价概念。上面的前两个等式都是定义相等：按照加法的计算规则，$3 + 4$ 定义相等于 $7$。另一种选择是纳入尽可能多的等式，使理论更强大。例如，NuPrl 系统（1986）所实现的类型论就采用了这种做法。这种类型论包含像上面第三个例子那样的类型等价，要确立这样的等价，可能需要任意的计算或证明。在这样的类型系统中，类型检查是不可判定的。

对于 $LF$，我们基于类型结构把定义相等公理化，其中包括 λ 项上的 β 相等和 η 相等。也可以先用无类型归约的相容闭包定义一个相等关系，再借助它来定义定义相等（这是纯类型系统所采用的方法，见 §2.7）。我们则改用一种声明式的、有类型的等价定义，其规则的模式与定型规则相同。这种方法的优点在于，它比“无类型”的方法更易扩展，而且无需建立无类型归约的性质。对这些问题的进一步解释，见本书第 6 章。

等价规则见图 2-2。同样有三种判断，分别对应于项、类型和 kind 这三个语法范畴的等价。唯一值得注意的规则是 Q-Beta 和 Q-Eta，它们在项上引入 β 等价和 η 等价；其余规则都是纯结构性的，表明等价是一种同余关系。

== 2.3　性质 <atapl-2-3>

本节介绍 $LF$ 的一些基本性质。这里不作深入讨论：§2.4 将引入 $LF$ 的一种算法式表述，借助它来证明更多的性质，虽然间接，却容易得多。

=== 基本性质

下面这些性质要用到一些额外的记号。上下文之间的包含关系定义为：$Gamma subset.eq Delta$ 当且仅当 $x : T in Gamma$ 蕴涵 $x : T in Delta$；换言之，$Gamma subset.eq Delta$ 意味着 $Delta$ 是 $Gamma$ 的某个扩展的一个置换。我们用 $Gamma tack cal(J)$ 表示图 2-1 和图 2-2 所定义的六种判断中的任意一个。我们用 $Gamma tack K, K'$ 同时表示 $Gamma tack K$ 和 $Gamma tack K'$，其他判断也类似。

*2.3.1　引理〔置换与弱化〕*　设 $Gamma subset.eq Delta$，则 $Gamma tack cal(J)$ 蕴涵 $Delta tack cal(J)$。□

*2.3.2　引理〔代换〕*　若 $Gamma, x : S, Delta tack cal(J)$ 且 $Gamma tack s : S$，则 $Gamma, [x |-> s] Delta tack [x |-> s] cal(J)$。□

*2.3.3　引理〔一致性〕*　系统中的判断在如下意义上是一致的：

+ 若 $Gamma tack T kd K$，则 $Gamma tack K$。
+ 若 $Gamma tack t : T$，则 $Gamma tack T kd *$。
+ 若 $Gamma tack K equiv K'$，则 $Gamma tack K, K'$。
+ 若 $Gamma tack T equiv T' kd K$，则 $Gamma tack T, T' kd K$。
+ 若 $Gamma tack t equiv t' : T$，则 $Gamma tack t, t' : T$。□

*2.3.4　习题〔★★，↛〕*　证明上面的引理。□

=== 强正规化

现在引入一般的 β 归约，它允许在抽象的作用域内归约。后面证明算法式类型检查的可靠性和完备性时，要用它作辅助工具。

我们用下面四条规则定义 $LF$ 项上的 β 归约：

$ (t_1 stb t'_1) / (lambda x : T_1 . t_1 stb lambda x : T_1 . t'_1) quad ("Beta-Abs") $
$ (t_1 stb t'_1) / (t_1 thin t_2 stb t'_1 thin t_2) quad ("Beta-App1") $
$ (t_2 stb t'_2) / (t_1 thin t_2 stb t_1 thin t'_2) quad ("Beta-App2") $
$ (lambda x : T_1 . t_1) thin t_2 stb [x |-> t_2] t_1 quad ("Beta-AppAbs") $

注意，这一归约不深入 λ 抽象的类型标注内部。

下一节将证明类型检查的完备性与终止性，为此需要下面这个核心结果。

*2.3.5　定理〔强正规化〕*　关系 $stb$ 在良类型的项上是强正规化的。更确切地说，若 $Gamma tack t : T$，则不存在无穷的项序列 $(t_i)_(i >= 1)$，使得 $t = t_1$ 且对 $i >= 1$ 有 $t_i stb t_(i+1)$。□

*证明*　可以定义一个从 $LF$ 到简单类型 λ 演算的翻译，并让它保持归约，由此证明这一点。做法如下。首先，对每个类型变量 $X$，不论其 kind 为何，引入一个简单类型变量 $X^natural$。其次，对每个类型表达式 $T$，不论其 kind 为何，定义一个简单类型表达式 $T^natural$：$(Pi x : S . T)^natural = S^natural -> T^natural$，$(T thin t)^natural = T^natural$。最后，把映射 $-^natural$ 作用于项和上下文中出现的所有类型表达式，从而把它扩展到项和上下文上。

现在，对 $LF$ 中的定型推导作归纳，可以证明 $Gamma tack t : T$ 蕴涵 $Gamma^natural tack t^natural : T^natural$；由简单类型 λ 演算 β 归约的强正规化定理，即得所需结论。□

由于 $stb$ 是有限分支的，由此可知，对每个项 $t$，存在一个数 $mu(t)$，使得若 $(t_i)_(1 <= i <= k)$ 是从 $t$ 开始的归约序列，即 $t = t_1$ 且对 $1 <= i < k$ 有 $t_i stb t_(i+1)$，则 $k <= mu(t)$。满足 $t stb^* t'$ 且 $t' scripts(arrow.not)_beta$ 的项 $t'$ 称为 $t$ 的（β）正规形。由于 $stb$ 是合流的（见下文），正规形是唯一的，我们可以写 $t' = "nf"(t)$。

*2.3.6　定理*　关系 $stb$ 是合流的。□

*2.3.7　习题〔★★★，↛〕*　按如下方式证明该定理：首先证明 $stb$ 是*局部合流*的，即若 $t stb t_1$ 且 $t stb^* t_2$，则存在某个 $t'$ 使得 $t_1 stb^* t'$ 且 $t_2 stb t'$。#footnote[此处的局部合流条件照录原书。通常的表述是：若 $t stb t_1$ 且 $t stb t_2$，则存在 $t'$ 使得 $t_1 stb^* t'$ 且 $t_2 stb^* t'$。——译者注]然后利用 $stb$ 强正规化这一事实推出合流性。后一部分是项重写理论中的一个标准结果，称为 Newman 引理。

或者，也可以用 Tait–Martin-Löf 的平行归约方法直接证明合流性，见 TAPL 第 30 章。□

== 2.4　算法式定型与相等 <atapl-2-4>

要实现 $LF$，需要找到一种更接近算法的系统表述。与通常一样，我们把规则改写成语法制导的，使之可以用来定义一个从前提走向结论的算法（见 §2.9 中对实现的描述）。我们还需要一个判定类型等价的算法。

$LF$ 的算法式表述见图 2-3 和图 2-4。这些判断与定义性表述一一对应，只是增加了一个上下文检查判断。（它只用于检查初始上下文：除此之外，从结论走向前提、扩展上下文时，规则自会维持上下文的良构性。）

规则 K-Conv 和 T-Conv 不是语法制导的，已经删去。为了取代 T-Conv，我们在应用的算法式规则 KA-App 和 TA-App 中加入等价测试。

图 2-4 中的等价测试规则假定只对良类型的语法短语调用它们。在纯 $LF$ 的规则中，上下文在等价测试中不起作用；我们仍然写出上下文 $Gamma$，是为了便于扩展到依赖于类型的等式，或扩展到上下文中的定义（实现中用到了后者）。

这些规则给出了项上的等价测试算法，它与第 6 章描述的算法类似，但我们不利用类型信息。（类似地，类型等价规则也不记录 kind。）任意项之间的算法式判断 $Gamma atk s equiv t$，与弱头正规形之间的判断 $Gamma atk s wh t$ 相互定义。*弱头归约*是 β 归约 $stb$ 的一个子集，由下列规则定义：

$ (t_1 stw t'_1) / (t_1 thin t_2 stw t'_1 thin t_2) quad ("WH-App1") $
$ (lambda x : T_1 . t_1) thin t_2 stw [x |-> t_2] t_1 quad ("WH-AppAbs") $

弱头归约只在头部位置施行 β 归约。§2.9 中描述的实现在这一归约中加入了定义的展开；具体做法见第 9 章的详尽讨论。

*2.4.1　定理〔弱头正规形〕*　若 $Gamma tack t : T$，则存在唯一的项 $t' = "whnf"(t)$，使得 $t stw^* t' arrow.not_"wh"$。□

由定理 2.3.5，再加上 $stw$ 是确定性的（即一个部分函数），立即得到这个定理。

#rule-figure("2-3", [$LF$ 的算法式表述], [$LF$], breakable: true)[
#section[算法式 kind 构成][$Gamma atk K$]
$ Gamma atk * quad ("WFA-Star") $
$ (Gamma atk T kd * quad Gamma, x : T atk K) / (Gamma atk Pi x : T . K) quad ("WFA-Pi") $
#section[算法式 kinding][$Gamma atk T kd K$]
$ (X kd K in Gamma) / (Gamma atk X kd K) quad ("KA-Var") $
$ (Gamma atk T_1 kd * quad Gamma, x : T_1 atk T_2 kd *) / (Gamma atk Pi x : T_1 . T_2 kd *) quad ("KA-Pi") $
$ (Gamma atk S kd Pi x : T_1 . K quad Gamma atk t : T_2 quad Gamma atk T_1 equiv T_2) / (Gamma atk S thin t kd [x |-> t] K) quad ("KA-App") $
#section[算法式定型][$Gamma atk t : T$]
$ (x : T in Gamma) / (Gamma atk x : T) quad ("TA-Var") $
$ (Gamma atk S kd * quad Gamma, x : S atk t : T) / (Gamma atk lambda x : S . t : Pi x : S . T) quad ("TA-Abs") $
$ (Gamma atk t_1 : Pi x : S_1 . T quad Gamma atk t_2 : S_2 quad Gamma atk S_1 equiv S_2) / (Gamma atk t_1 thin t_2 : [x |-> t_2] T) quad ("TA-App") $
]

#rule-figure("2-4", [$LF$ 的算法式表述——等价规则], [$LF$], breakable: true)[
#section[算法式 kind 等价][$Gamma atk K equiv K'$]
$ Gamma atk * equiv * quad ("QKA-Star") $
$ (Gamma atk T_1 equiv T_2 quad Gamma, x : T_1 atk K_1 equiv K_2) / (Gamma atk Pi x : T_1 . K_1 equiv Pi x : T_2 . K_2) quad ("QKA-Pi") $
#section[算法式类型等价][$Gamma atk S equiv T$]
$ Gamma atk X equiv X quad ("QTA-Var") $
$ (Gamma atk S_1 equiv T_1 quad Gamma, x : T_1 atk S_2 equiv T_2) / (Gamma atk Pi x : S_1 . S_2 equiv Pi x : T_1 . T_2) quad ("QTA-Pi") $
$ (Gamma atk S_1 equiv S_2 quad Gamma atk t_1 equiv t_2) / (Gamma atk S_1 thin t_1 equiv S_2 thin t_2) quad ("QTA-App") $
#section[算法式项等价][$Gamma atk s equiv t$]
$ (Gamma atk "whnf"(s) wh "whnf"(t)) / (Gamma atk s equiv t) quad ("QA-WH") $
$ Gamma atk x wh x quad ("QA-Var") $
$ (Gamma, x : S atk t_1 equiv t_2) / (Gamma atk lambda x : S . t_1 wh lambda x : S . t_2) quad ("QA-Abs") $
$ (Gamma atk s_1 wh s_2 quad Gamma atk t_1 equiv t_2) / (Gamma atk s_1 thin t_1 wh s_2 thin t_2) quad ("QA-App") #box[#footnote[原书第二个前提误作 $Gamma atk t_1 wh t_2$；$t_1$、$t_2$ 未必是弱头正规形。——译者注]] $
$ (Gamma, x : S atk s thin x equiv t quad s "不是" lambda) / (Gamma atk s wh lambda x : S . t) quad ("QA-Nabs1") $
$ (Gamma, x : S atk s equiv t thin x quad t "不是" lambda) / (Gamma atk lambda x : S . s wh t) quad ("QA-Nabs2") $
]

=== 算法的正确性

现在我们来证明，由算法式规则定义的类型检查算法是可靠的、完备的，并且对所有输入都终止。

算法只在扩展上下文时才对上下文作检查，而且（出于效率考虑）不检查叶子处变量的类型，所以只能指望对良构的上下文证明可靠性。可靠性引理用到一个关于上下文构成的辅助算法式判断：

$ atk emptyset quad ("WFA-Empty") $
$ (atk Gamma quad Gamma atk T kd *) / (atk Gamma, x : T) quad ("WFA-Tm") $
$ (atk Gamma quad Gamma atk K) / (atk Gamma, X kd K) quad ("WFA-Ty") $

*2.4.2　引理〔算法式 $LF$ 的可靠性〕*　每个算法式判断在如下意义上都是可靠的：

+ 若 $Gamma atk K$，则 $Gamma tack K$。
+ 若 $Gamma atk T kd K$，则 $Gamma tack T kd K$。
+ 若 $Gamma atk t : T$，则 $Gamma tack t : T$。
+ 若 $Gamma atk K, K'$ 且 $Gamma atk K equiv K'$，则 $Gamma tack K equiv K'$。
+ 若 $Gamma atk T, T' kd K$ 且 $Gamma atk T equiv T'$，则 $Gamma tack T equiv T' kd K$。
+ 若 $Gamma atk t, t' : T$ 且 $Gamma atk t equiv t'$，则 $Gamma tack t equiv t' : T$。#footnote[原书误作 $Gamma tack t equiv t' kd K$。——译者注]

其中每种情形都额外假定 $atk Gamma$。□

*证明*　对算法式推导作归纳。□

为了建立算法式类型检查的完备性#footnote[原书误作“算法式子类型的完备性”（completeness of algorithmic subtyping）；本章的系统没有子类型。——译者注]以及之后的终止性，我们需要对正规化序列的长度作归纳。下面把这一点形式化。

回忆一下，$mu(s)$ 表示从 $s$ 开始的任何 $stb$ 归约序列长度的一个上界。我们用 $abs(s)$ 表示项 $s$ 的大小。

*2.4.3　定义*　对于相等判断的可能推导中出现的每个判断，我们赋予它一个取值于 $omega^2$ 的权重：

$ w(Delta atk s_1 equiv s_2) &= w(Delta atk s_1 wh s_2) + 1 \
  w(Delta atk s_1 wh s_2) &= omega dot (mu(s_1) + mu(s_2)) + abs(s_1) + abs(s_2) + 1. $
□

*2.4.4　引理〔算法式 $LF$ 的完备性〕*　每个算法式判断在如下意义上都是完备的：

+ 若 $Gamma tack K$，则 $Gamma atk K$。
+ 若 $Gamma tack T kd K$，则对某个 $K'$，有 $Gamma atk T kd K'$、$Gamma atk K equiv K'$ 且 $Gamma atk K'$。
+ 若 $Gamma tack t : T$，则对某个 $T'$，有 $Gamma atk t : T'$、$Gamma atk T equiv T'$ 且 $Gamma atk T' kd *$。
+ 若 $Gamma tack t_1 equiv t_2 : T$，则 $Gamma atk t_1 equiv t_2$。
+ 若 $Gamma tack T_1 equiv T_2 kd K$，则 $Gamma atk T_1 equiv T_2$。□

*证明*　首先证明每条声明式规则在算法式系统中都是可容许的，然后对声明式系统中的推导作归纳，即得结论。不能一眼看出的只有两处：一是 kind、类型和项等价的传递规则，二是规则 Q-App。这两处留作附有解答的习题。□

*2.4.5　习题〔★★★〕*　证明规则 QT-Trans 在如下意义上对算法式系统是可容许的：只要对 $i = 1, 2, 3$ 有 $Gamma tack t_i : T$，并且 $Gamma atk t_1 equiv t_2$、$Gamma atk t_2 equiv t_3$，就有 $Gamma atk t_1 equiv t_3$。□

*2.4.6　习题〔★★★〕*　证明规则 Q-App 在如下意义上对算法式系统是可容许的：只要 $Gamma tack t_1 thin t_2 : T$、$Gamma tack s_1 thin s_2 : T$，并且 $Gamma atk t_1 equiv s_1$、$Gamma atk t_2 equiv s_2$，就有 $Gamma atk t_1 thin t_2 equiv s_1 thin s_2$。□

有了可靠性和完备性，我们还想知道算法是否对所有输入都终止。终止性也表明原来那些判断是可判定的。

*2.4.7　定理〔类型检查的终止性〕*　算法式表述给出了一个终止的类型检查算法。□

这里我们着重说明定理 2.4.7 证明中的关键思想；细节留给勤勉的读者（见下面的习题 2.4.9）。如果对非良类型的项（例如 $Omega = Delta thin Delta$，其中 $Delta = lambda x : A . x thin x$）调用等价判断 $Gamma atk t_1 equiv t_2$，弱头正规形的计算就会陷入无限循环，因此这里可能不终止。我们必须小心，确保只对良类型的项调用等价测试。关于项相等，我们所需要的关键终止性质由下面这条引理刻画。

*2.4.8　引理*　设 $Gamma tack t_1 : T_1$ 且 $Gamma tack t_2 : T_2$。那么，以语法制导的方式反向搜索 $Gamma atk t_1 equiv t_2$ 的推导，总会终止。等价地说，不存在以 $Gamma atk t_1 equiv t_2$ 结尾的无穷推导。□

*证明*　我们断言，任何规则的任一前提的权重总小于其结论的权重，这就排除了任何无穷的推导树。换言之，我们对归约序列的长度作归纳，其次对项的大小作归纳。这一性质对 QA-WH、QA-Abs、QA-App 显然成立。至于规则 QA-Nabs1（QA-Nabs2 类似），注意 $s$ 必定形如 $y thin u_1 dots u_n$，因而 $mu(s thin x) = mu(s)$。然而大小减小了，因为 λ 符号消失了。□

*2.4.9　习题〔★★★，↛〕*　完成 2.4.2、2.4.4 和 2.4.7 的证明。□

=== $LF$ 的性质

利用 $LF$ 的算法式表述，可以证明主定义所具有的更多性质。这里只举一个例子：β 归约下的类型保持。

*2.4.10　定理〔保持性〕*　若 $Gamma tack t : T$ 且 $t stb t'$，则 $Gamma tack t' : T$ 也成立。□

*证明*　我们证明该定理的一个稍受限制的形式，即限于良构的上下文 $Gamma$。更确切地说，良构上下文所用的构造规则与 $atk Gamma$ 的规则（见前文“算法的正确性”一小节）相同，只是改在声明式系统中；相应的断言写作 $tack Gamma$。很容易扩展完备性引理，以证明 $tack Gamma$ 蕴涵 $atk Gamma$。

关键的情形是最外层的 β 归约（Beta-AppAbs），这时对某些 $T_1$、$t_1$、$t_2$ 有 $t = (lambda x : T_1 . t_1) thin t_2$。

由引理 2.4.4，我们知道对某个 $T'$ 有 $Gamma atk (lambda x : T_1 . t_1) thin t_2 : T'$，且 $Gamma atk T equiv T'$、$Gamma atk T' kd *$。第一个判断必定是先用 TA-Abs、再用 TA-App 推出的，因此在算法式系统中可以推出

$ Gamma atk T_1 kd * quad Gamma atk T_1 equiv S_1 quad Gamma, x : T_1 atk t_1 : S_2 quad Gamma atk t_2 : S_1 $

其中 $T' = [x |-> t_2] S_2$。

由上述事实以及关于 $Gamma$ 的假设，我们有 $atk Gamma, x : T_1$。因此由引理 2.4.2，可以回到声明式系统，得到上面各判断在声明式系统中的对应判断。其中最后要建立的是等价 $Gamma tack T_1 equiv S_1 kd *$，为此先由引理 2.3.3 得到 $Gamma tack S_1 kd *$，进而得到 $Gamma atk S_1 kd *$。

现在由 T-Conv 有 $Gamma tack t_2 : T_1$，#footnote[原书误作 $Gamma tack t_2 : S_2$。——译者注]于是借助代换（引理 2.3.2）得到 $Gamma tack [x |-> t_2] t_1 : [x |-> t_2] S_2$；再一次使用 T-Conv，并在两个系统之间再转换一次、借助引理 2.3.3 证明等价 $Gamma tack [x |-> t_2] S_2 equiv T kd *$，即得结论。□

*2.4.11　习题〔★★★，↛〕*　把上面的证明推广到任意的上下文 $Gamma$。□

== 2.5　依赖和类型 <atapl-2-5>

图 2-5 扩展 $LF$，加入依赖和类型（或称“Sigma 类型”），写作 $Sigma x : T_1 . T_2$。本章开头已简要说明了引入依赖和的动机。依赖积推广了普通的函数空间；与此类似，依赖和推广了普通的积类型。在退化的非依赖情形中，$x$ 不在 $T_2$ 中自由出现，依赖和就相当于普通的积，写作 $T_1 times T_2$。

我们在图 2-1 给出的 $LF$ 的项和类型中加入序对、投影操作以及该类型构造子本身。注意，序对 $(t_1, t_2)$ 在语法中显式地标注了类型 $Sigma x : T_1 . T_2$，因为仅凭 $t_1$ 和 $t_2$ 的类型，无法重建出这样一个序对的类型。例如，若 $S : T -> *$，$x : T$，$y : S thin x$，则序对 $(x, y)$ 既可以具有类型 $Sigma z : T . S thin z$，也可以具有类型 $Sigma z : T . S thin x$。

#rule-figure("2-5", [依赖和类型], [], basis: [扩展 $LF$（图 2-1 和 2-2）])[
#section[新语法]
#grammar(
  ($t$, [项：], (($dots$, []), ($(t, t : Sigma x : T . T)$, [带类型的序对]), ($t.1$, [第一投影]), ($t.2$, [第二投影]))),
  ($T$, [类型：], (($dots$, []), ($Sigma x : T . T$, [依赖和类型]))),
)
#section[kinding][$Gamma tack T kd K$]
$ (Gamma tack S kd * quad Gamma, x : S tack T kd *) / (Gamma tack Sigma x : S . T kd *) quad ("K-Sigma") $
#section[定型][$Gamma tack t : T$]
$ (Gamma tack Sigma x : S . T kd * quad Gamma tack t_1 : S quad Gamma tack t_2 : [x |-> t_1] T) / (Gamma tack (t_1, t_2 : Sigma x : S . T) : Sigma x : S . T) quad ("T-Pair") $
$ (Gamma tack t : Sigma x : S . T) / (Gamma tack t.1 : S) quad ("T-Proj1") $
$ (Gamma tack t : Sigma x : S . T) / (Gamma tack t.2 : [x |-> t.1] T) quad ("T-Proj2") $
#section[项等价][$Gamma tack t_1 equiv t_2 : T$]
$ (Gamma tack Sigma x : S . T kd * quad Gamma tack t_1 : S quad Gamma tack t_2 : [x |-> t_1] T) / (Gamma tack (t_1, t_2 : Sigma x : S . T).1 equiv t_1 : S) quad ("Q-Proj1") $
$ (Gamma tack Sigma x : S . T kd * quad Gamma tack t_1 : S quad Gamma tack t_2 : [x |-> t_1] T) / (Gamma tack (t_1, t_2 : Sigma x : S . T).2 equiv t_2 : [x |-> t_1] T) quad ("Q-Proj2") $
$ (Gamma tack t : Sigma x : S . T) / (Gamma tack (t.1, t.2 : Sigma x : S . T) equiv t : Sigma x : S . T) quad ("Q-SurjPair") $
]

最繁复的定型规则是引入依赖序对的规则 T-Pair。它必须先检查 Σ 类型本身是允许的，再检查每个分量具有所要求的类型。投影规则很直接：可以把第二投影与图 2-1 中的规则 T-App 比较一下。

项上的相等关系通过三条规则扩展到 Σ 类型。前两条规则定义了投影作用于序对时的消去行为（可与 Π 类型的 β 规则比较）。第三条规则 Q-SurjPair 称为*满射配对*，是 Σ 类型的一种 η 规则：它说明每个序对都可以用序对构造子构成。

=== 带依赖和类型的算法式定型

为了让算法能够处理 Σ 类型，我们首先扩展 β 归约和弱头归约的概念。在这两者中，主要的子句都是对序对的投影。β 归约还允许在序对的分量内部归约。

$ (t_1, t_2 : T).i stb t_i quad ("Beta-ProjPair") $
$ (t stb t') / (t.i stb t'.i) quad ("Beta-Proj") $
$ (t_1 stb t'_1) / ((t_1, t_2 : T) stb (t'_1, t_2 : T)) quad ("Beta-Pair1") $
$ (t_2 stb t'_2) / ((t_1, t_2 : T) stb (t_1, t'_2 : T)) quad ("Beta-Pair2") $

弱头归约只增加了两种新情形：

$ (t_1, t_2 : T).i stw t_i quad ("WH-ProjPair") $
$ (t stw t') / (t.i stw t'.i) quad ("WH-Proj") $

利用弱头归约，再加入图 2-6 中的规则，算法式定型判断与相等判断就能处理 Σ 类型。

#rule-figure("2-6", [Σ 类型的算法式定型], [], basis: [扩展 $LF$ 的算法（图 2-3 和 2-4）])[
#section[算法式 kinding][$Gamma atk T kd K$]
$ (Gamma atk T_1 kd * quad Gamma, x : T_1 atk T_2 kd *) / (Gamma atk Sigma x : T_1 . T_2 kd *) quad ("KA-Sigma") $
#section[算法式定型][$Gamma atk t : T$]
$ (Gamma atk Sigma x : T_1 . T_2 kd * quad Gamma atk t_1 : T'_1 quad Gamma atk T'_1 equiv T_1 quad Gamma atk t_2 : T'_2 quad Gamma atk T'_2 equiv [x |-> t_1] T_2) / (Gamma atk (t_1, t_2 : Sigma x : T_1 . T_2) : Sigma x : T_1 . T_2) quad ("TA-Pair") $
$ (Gamma atk t : Sigma x : T_1 . T_2) / (Gamma atk t.1 : T_1) quad ("TA-Proj1") $
$ (Gamma atk t : Sigma x : T_1 . T_2) / (Gamma atk t.2 : [x |-> t.1] T_2) quad ("TA-Proj2") $
#section[算法式类型等价][$Gamma atk S equiv T$]
$ (Gamma atk S_1 equiv T_1 quad Gamma, x : T_1 atk S_2 equiv T_2) / (Gamma atk Sigma x : S_1 . S_2 equiv Sigma x : T_1 . T_2) quad ("QTA-Sigma") $
#section[算法式项等价][$Gamma atk t wh t'$]
$ (Gamma atk t_i equiv t'_i) / (Gamma atk (t_1, t_2 : T) wh (t'_1, t'_2 : T')) quad ("QA-Pair") $
$ (Gamma atk t_i equiv t.i quad t "不是序对") / (Gamma atk (t_1, t_2 : T) wh t) quad ("QA-Pair-NE") $
$ (Gamma atk t.i equiv t_i quad t "不是序对") / (Gamma atk t wh (t_1, t_2 : T)) quad ("QA-NE-Pair") $
]

*2.5.1　习题〔★★★，↛〕*　把引理 2.4.2、2.4.4 和 2.4.7 扩展到 Σ 类型。（不会有什么意外。）□

== 2.6　构造演算 <atapl-2-6>

构造演算（Calculus of Constructions，CC）是最著名的依赖类型系统之一，由 Coquand 和 Huet（1988）提出，意在为全部构造性数学提供一个框架。虽然后来发现，CC 还需要扩充某些特性（特别是归纳类型［Mohring，1986］），但它如此简洁，却有如此强的表达能力，这是前所未有的。

在我们的框架中，CC 可以表述为 $LF$ 的一个扩展，它有一个新的基类型 `Prop` 和一个新的类型族 `Prf`。类型 `Prop` 的元素表示命题，也表示像自然数类型这样的“数据类型”（我们用“数据类型”一词指通常的程序设计语言类型，以区别于命题的证明所属的类型）。CC 把 Curry–Howard 同构当作恒等，从而把命题与数据类型等同起来。类型族 `Prf` 为每个命题 $p : "Prop"$ 指派其证明的类型 $"Prf" p$；若 $p$ 是数据类型，$"Prf" p$ 则是其成员的类型。CC 有一个新的项构成子 $"all" x : T . t$，以及两条把它与 `Prf` 联系起来的规则。对 $LF$ 所作的增补见图 2-7。

#rule-figure("2-7", [构造演算（CC）], [], basis: [扩展 $LF$（图 2-1 和 2-2）])[
#section[新语法]
#grammar(
  ($t$, [项：], (($dots$, []), ($"all" x : T . t$, [全称量化]))),
  ($T$, [类型：], (($dots$, []), ($"Prop"$, [命题]), ($"Prf"$, [证明族]))),
)
#section[kinding][$Gamma tack T kd K$]
$ Gamma tack "Prop" kd * quad ("K-Prop") $
$ Gamma tack "Prf" kd Pi x : "Prop" . * quad ("K-Prf") $
#section[定型][$Gamma tack t : T$]
$ (Gamma tack T kd * quad Gamma, x : T tack t : "Prop") / (Gamma tack "all" x : T . t : "Prop") quad ("T-All") $
#section[类型等价][$Gamma tack S equiv T kd K$]
$ (Gamma tack T kd * quad Gamma, x : T tack t : "Prop") / (Gamma tack "Prf" ("all" x : T . t) equiv Pi x : T . "Prf" t kd *) quad ("QT-All") $
]

在 CC 的大多数表述和实现中，类型 $"Prf" t$ 与项 $t$ 在记号上不加区分。这样做很方便，也便于阅读；不过为了前后一致，我们不采用这种做法。CC 最初的表述甚至走得更远，对 Π、all、λ 三种绑定子都使用同一个记号，即 $(x : A)$。这丝毫无助于阅读，因此过了一段时间就放弃了！

CC 包含 $F_omega$ 作为子系统，二者之间的翻译显而易见。例如，下面是 CC 中自然数的一种编码的类型：

```
nat = all a:Prop.all z:Prf a.all s:Prf a → Prf a. a
```

回忆一下，$A -> B$ 是 $Pi x : A . B$ 的缩写。

注意，`nat` 是类型 `Prop` 的成员。自然数是类型 `Prf nat` 的居留项。相应地，我们有

```
zero = λa:Prop.λz:Prf a.λs:Prf a → Prf a.z : Prf nat
succ = λn:Prf nat.λa:Prop.λz:Prf a.
         λs:Prf a → Prf a.s(n a z s) : Prf nat → Prf nat
add  = λm:Nat.λn:Nat.m nat n succ : Prf nat → Prf nat → Prf nat
```

至于高阶多态，在 CC 中可以这样定义存在类型：#footnote[原书把代码中的 `Πx:A` 误作 `Πx:Prop`，把习题 2.6.1 中的 $Pi a : A$ 误作 $Pi a : "Prop"$；`f` 的定义域是 `A`，只有 `A=Prop` 时二者才相同。——译者注]

```
exists = λf:A→Prop.all c:Prop.all m:(Πx:A.Prf (f x)→Prf c).c
```

这里 `A` 是任意类型；取 `A=Prop`，就得到 System F 的存在类型；取 `A=Nat`，就得到对自然数的存在量化。

*2.6.1　习题〔★，↛〕*　定义对应于存在引入的项，其类型为 $Pi f : A -> "Prop" . Pi a : A . Pi i : "Prf" (f thin a) . "Prf" ("exists" f)$。□

反过来，存在消去就是把一个类型为 `exists f` 的项应用于一个类型适当的实参。

*2.6.2　习题〔★★★，↛〕*　把从 $F_omega$ 到 CC 的翻译形式化。□

类型依赖与 System F 式的非直谓性结合在一起，产生了惊人的表达能力。例如，我们可以如下定义 Leibniz 相等：

```
eq = λa:Prop.λx:Prf a.λy:Prf a.
       all p:Prf a→Prop.all h:Prf (p x).p y
     : Πa:Prop.Prf a → Prf a → Prop
```

现在，要证明相等的自反性，只需给出类型 `Πa:Prop. Πx:Prf a. Prf (eq a x x)` 的一个居留项。事实上，

```
eqRefl = λa:Prop. λx:Prf a. λp:Prf a → Prop. λh:Prf (p x).h
```

就是这样一个项。

*2.6.3　习题〔★★，↛〕*　陈述并证明相等的对称性与传递性。□

用类似的方法，可以定义其他逻辑原语，例如布尔联结词和量词，进而证明数学定理。有时必须假定额外的公理。例如，自然数的归纳法可以陈述出来，却无法证明；因此，不妨作如下假设：

```
natInd : Πp:Prf nat → Prop.Prf (p zero)
         → (Πx:Prf nat.Prf (p x) → Prf (p(succ x)))
         → Πx:Prf nat.Prf (p x)
```

有了这一假设，就可以证明一些性质。例如，要证明加法的结合律，就是给出以下类型的一个项：

```
Πx:Prf nat.Πy:Prf nat.Πz:Prf nat.
  Prf (eq nat (add x (add y z)) (add (add x y) z))
```

*2.6.4　习题〔★★★〕*　找出这样一个项。□

要寻找居留于某个类型的证明项，可以借助交互式、目标制导的定理证明器，例如 LEGO（Luo 和 Pollack，1992；Pollack，1994）或 Coq（Barras 等，1997），也可以借助结构驱动的程序设计文本编辑器，例如 Agda 或 Alfa（Coquand，1998；Hallgren 和 Ranta，2000）；有了这些工具，这项工作会大为简化。

=== CC 的算法式定型与相等

现在我们来考虑纯 CC 的算法式类型检查。β 归约关系增加一个关于 all 的子句：

$ (t stb t') / ("all" x : T . t stb "all" x : T . t') quad ("Beta-All") $

*2.6.5　定理*　关系 $stb$ 在 CC 的良类型的项上是强正规化的。□

*证明*　可以用 Tait 的可归约性方法直接证明这一点；例如见 Coquand 和 Huet（1988）或 Luo 和 Pollack（1992）。另一种做法是“遗忘”类型依赖，例如把 `eq a t1 t2` 映为 $forall P . P -> P$，由此定义一个从 CC 到 $F_omega$ 的、保持归约的映射。这样，如果 CC 中有无穷归约序列，$F_omega$ 中就也会有。细节超出了这篇综述的范围。□

有了这个结果，现在就可以建立算法式定型的可靠性、完备性和终止性了。算法的新增规则（扩展 $LF$ 的规则）见图 2-8。

#rule-figure("2-8", [CC 的算法式定型], [], basis: [扩展 $LF$ 的算法（图 2-3 和 2-4）])[
#section[算法式 kinding][$Gamma atk T kd K$]
$ Gamma atk "Prop" kd * quad ("KA-Prop") $
$ (Gamma atk t : "Prop") / (Gamma atk "Prf" t kd *) quad ("KA-Prf") $
#section[算法式定型][$Gamma atk t : T$]
$ (Gamma atk T kd * quad Gamma, x : T atk t : "Prop") / (Gamma atk "all" x : T . t : "Prop") quad ("QT-All-E") $
#section[算法式类型等价][$Gamma atk S equiv T$]
$ (t stw "all" x : T_1 . t_2 quad Gamma atk S_1 equiv T_1 quad Gamma, x : S_1 atk S_2 equiv "Prf" t_2) / (Gamma atk Pi x : S_1 . S_2 equiv "Prf" t) quad ("QKA-Pi-Prf") $
$ (Gamma atk Pi x : S_1 . S_2 equiv "Prf" t) / (Gamma atk "Prf" t equiv Pi x : S_1 . S_2) quad ("QKA-Prf-Pi") $
$ (Gamma atk s equiv t) / (Gamma atk "Prf" s equiv "Prf" t) quad ("QKA-Prf") $
#section[算法式项等价][$Gamma atk t wh t'$]
$ (Gamma atk S equiv T quad Gamma, x : S atk s equiv t) / (Gamma atk "all" x : S . s wh "all" x : T . t) quad ("QA-All-E") #box[#footnote[原书前提中的 $S$、$T$ 误作 $S_1$、$T_1$，与结论不符。——译者注]] $
]

=== 归纳构造演算

归纳法无法证明，这是数据类型的非直谓编码的一个缺陷。既然是编码，却还得对它作假设，这不仅不美观；更严重的是，假定了 `natInd`，与进展性定理（见 TAPL §8.3）相对应的结论就不再成立。例如，下面这个项不会归约为典范形式：

```
natInd (λx:Prf nat.nat) zero (λx:Prf nat.λy:Prf nat.zero) zero
```

出于这些原因，Mohring（1986）以及后来的作者（Werner，1994；Altenkirch，1993）把 CC 与归纳定义结合起来；归纳定义最初是 Martin-Löf（1984）为一个直谓系统提出的。由此得到的系统称为*归纳构造演算*（Calculus of Inductive Constructions，CIC），Coq 定理证明器（Barras 等，1997）实现的就是它。在 CIC 中，我们可以把类型 `nat:Prop` 声明为一个归纳类型，其构造子为 `zero:Prf nat` 和 `succ:Prf nat→Prf nat`。这会生成一个常量：

```
natInd : Πp:Prf nat→Prop.Prf (p zero) →
         (Πx:Prf nat.Prf (p x) → Prf (p(succ x))) →
         Πx:Prf nat.Prf (p x)
```

它遵循下面的相等规则：

```
natInd p hz hs zero ≡ hz
natInd p hz hs (succ n) ≡ hs n (natInd p hz hs n)
```

这显然提供了归纳法，而且还可以用来定义原始递归函数，例如加法：

```
add = λx:Prf nat.λy:Prf nat.natInd (λx:nat.nat)
        y (λy:nat.λr:nat.succ r) x
```

注意，这里用常值“谓词” `λx:nat.nat` 实例化了 `natInd`。

归纳定义的机制并不限于 `nat` 这样简单的归纳类型。CIC 以及 Martin-Löf 的直谓系统（在 ALF［Magnusson 和 Nordström，1994］中实现）都还允许归纳地定义类型族。例如，有了 `nat` 之后，我们可以定义一个归纳族

```
vector : Prf nat → Prop
```

其构造子为 `nil : Prf (vector zero)` 和

```
cons : Πx:Prf nat. Prf nat →
         Prf (vector x) → Prf (vector(succ x))
```

于是（自动生成的）归纳原理具有如下定型：#footnote[原书把第四行误作 `Πa:Prf nat.Prf (p y)→Prf (cons x a y)) →`，漏掉了 `p` 的实参。——译者注]

```
vecInd : Πp:Πx:nat.Prf (vector x) → Prop.
           Prf (p zero nil) →
           (Πx:Prf nat.Πy:Prf (vector x).
             Πa:Prf nat.Prf (p x y)→Prf (p (succ x) (cons x a y))) →
           Πx:Prf nat.Πy:Prf (vector x).Prf (p x y)
```

*2.6.6　习题〔★★，↛〕*　仿照 `natInd` 的等式，写出这一归纳原理的相等规则。□

本章开头给出过一个不抛异常的 `first` 函数，现在来看看如何为这些向量定义它。我们先定义一个对任意向量都适用的辅助函数 `first′`：

```
first’ = vecInd (λx:Prf nat.λv:Prf (vector x).nat)
           zero
           (λx:Prf nat.λy:Prf (vector x).
              λa:Prf nat.λprev:Prf nat.a) :
         Πx:Prf nat.Πv:Prf (vector x).Prf nat
```

这个函数满足等式：

```
first’ zero nil = zero
first’ (succ x) (cons x a y) = a
```

通过实例化，就得到所需的函数 `first`：

```
first = λx:Prf nat.λy:Prf (vector (succ x)).
          first’ (succ x) y
```

有些系统（例如 ALF）允许用模式匹配来定义依赖类型的函数，这时默认值 `zero` 可以省去，只需声明 `first` 的类型并写下唯一的模式

```
first x (cons x a y) = a
```

ALF 就能推断出这定义了一个全函数。把模式匹配扩展到依赖类型，始于 Coquand（1992），该文还包含用模式匹配定义证明（而非程序）的漂亮例子。McBride（2000）研究了如何把这种模式匹配翻译为借助 `vecInd` 这类递归／归纳原理的传统定义。

*2.6.7　习题〔★★★，↛〕*　用 `vecInd` 定义一个函数

```
concat : Πx:Prf nat.Πy:Prf nat.Prf (vector x) →
           Prf (vector y) →
           Prf (vector (add x y))
```

它是如何通过类型检查的？□

事实上，CIC 超出了这里勾勒的类型系统：它允许对 kind 作量化，因此，例如 `natInd` 中的“谓词” `p` 可以是任意的类型族。于是，利用常值族 `p = λx:nat.Prop`，可以定义一个函数 `eqZero: Prf nat → Prop`，它应用于 `zero` 时等于 `true`，应用于其他所有实参时等于 `false`。要定义本章开头那个向量上不抛异常的 `first` 函数，这一能力很有用。

CIC 的另一项附加特性，是把命题与数据类型分到两个互不相交的*宇宙* `Prop` 和 `Set` 中。二者的行为都与我们的 `Prop` 相同，区别在于*程序抽取*功能：它把 CIC 中的开发成果翻译为程序，目标语言是 $F_omega$ 加上归纳类型和一般递归。这一翻译会删除位于 `Prop` 中的类型和项，只保留 `Set` 中的类型和项。这样，就可以从形式化的正确性证明中抽取出正确的程序。详见 Paulin-Mohring（1989）。

=== CC 中的 Sigma 类型

把 CC 与 §2.5 和图 2-5 所描述的 Σ 类型结合起来，既没有问题，也很有用。结合之后就可以构成代数结构的类型，例如

```
Semigrp = Σa:Prop.Σop:Prf a → Prf a → Prf a.
            Πx:Prf a.Πy:Prf a.Πz:Prf a.
              Prf (eq a (op x (op y z)) (op (op x y) z));
```

这个系统包含在 Luo 的扩充构造演算（Extended Calculus of Constructions，ECC）（1994）之中，后者还允许对 kind 作 Π 和 Σ 量化。为了保持一致性（原因下面会简要说明），这需要一个由越来越高的 kind 组成的无穷层次 $*_0, *_1, *_2, dots$。例如，在 ECC 中有

$ Sigma X : *_3 . X : *_4 $

ECC 已在 LEGO 系统中实现（Luo 和 Pollack，1992）。

但是，如果还要仿照处理 all 的方式，把 Σ 类型反射到由数据类型和命题组成的宇宙 `Prop` 中，就完全是另一回事了。很容易想到引入一个项构成子：当 $x : T tack t : "Prop"$ 时，有 $"ex" x : T . t : "Prop"$，#footnote[此处和下式中 ex、Σ 的绑定变量，原书误作 $y$，与假设 $x : T$ 不符。——译者注]并配以一条相等规则，断言

$ "Prf" ("ex" x : T . t) equiv Sigma x : T . "Prf" t. $

Coquand（1986）证明了这样得到的系统是不可靠的：所有类型都有居留项，而且强正规化不成立。直观地说，原因在于，在这个系统中可以定义

```
prop = ex x:Prop.nat
```

于是就有了映射 `i:Prop→Prf prop`，其定义为

```
i = λx:Prop.(x,zero:prop)
```

还有它的左逆 `j:Prf prop → Prop`，由下式给出：

```
j = λx:Prf prop.x.1.
```

这样，我们就把宇宙 `Prop` 反射到了它的一个成员之中。集合论中有一些悖论，说明不可能存在由所有集合构成的集合；有了这种反射，（经过相当的努力）就能把其中之一编码出来。

请注意把它与本节前面定义的非直谓存在量词 `exists` 区别开来。`exists` 与假想的项构成子 `ex` 的不同之处在于，如果存在量词的见证的类型为 `Prop`，`exists` 不允许把见证投影出来。

不提供第一投影和第二投影、而只提供 System F 中那种非直谓消去规则的存在量词，称为*弱和*、*弱 Σ 类型*或*存在类型*。与之相对，带投影的 Σ 类型有时称为*强* Σ 类型。

本节最后指出，在 CC 中加入“小的”强 Σ 类型是没有问题的，即：若 $t_1 : "Prop"$ 且 $x : "Prf" t_1 tack t_2 : "Prop"$，则 $sigma x : "Prf" t_1 . t_2 : "Prop"$，并有等价

$ "Prf"(sigma x : "Prf" t_1 . t_2) equiv Sigma x : "Prf" t_1 . "Prf" t_2. $

*2.6.8　习题〔★★★，↛〕*　$sigma x : "Prf" t_1 . t_2$ 的一种“近似”由下式给出：

$ "exists" = "all" c : "Prop" . "all" b : Pi x : "Prf" t_1 . "Prf" t_2 -> "Prf" c . c. $

为 `exists` 定义配对和第一投影。遗憾的是，无法定义第二投影。□

== 2.7　联系各种抽象：纯类型系统 <atapl-2-7>

构造演算的表达能力很强，但初看起来有些难懂，因为其中混杂着许多不同的定型“层次”（在不写出 `Prf` 的原始表述中尤其如此）。给定一个 λ 项 $lambda x : S . t$，如果不进一步分析 $S$ 和 $t$（这种分析可能很冗长），就无法断定它是项层面的函数、类型抽象、类型族、类型算子，还是别的什么东西。

Barendregt 引入了有类型演算的 *λ 立方*（TAPL 第 30 章对此作了简要介绍），部分目的就是解释 CC 的精细结构。如下图所示：

#align(center, box(width: 16em, height: 11em, {
  let n(x, y, body) = place(top + left, dx: x * 1em - 1em, dy: y * 1em - 0.6em, box(width: 2em, align(center, body)))
  let l(a, b) = place(top + left, line(start: (a.at(0) * 1em, a.at(1) * 1em), end: (b.at(0) * 1em, b.at(1) * 1em), stroke: 0.5pt))
  let (fl, fr, fb, ft) = (1.5, 10.5, 10, 4)
  let (dx, dy) = (4, -3)
  // 前面
  l((fl, fb), (fr, fb)); l((fl, ft), (fr, ft)); l((fl, fb), (fl, ft)); l((fr, fb), (fr, ft))
  // 后面
  l((fl + dx, fb + dy), (fr + dx, fb + dy)); l((fl + dx, ft + dy), (fr + dx, ft + dy)); l((fl + dx, fb + dy), (fl + dx, ft + dy)); l((fr + dx, fb + dy), (fr + dx, ft + dy))
  // 连线
  l((fl, fb), (fl + dx, fb + dy)); l((fr, fb), (fr + dx, fb + dy)); l((fl, ft), (fl + dx, ft + dy)); l((fr, ft), (fr + dx, ft + dy))
  let lab(x, y, body) = place(top + left, dx: x * 1em - 1.2em, dy: y * 1em - 0.55em, box(width: 2.4em, fill: white, align(center, body)))
  lab(fl, fb, $lambda_->$); lab(fr, fb, $lambda P$); lab(fl, ft, $F$); lab(fr, ft, $dot$)
  lab(fl + dx, fb + dy, $dot$); lab(fr + dx, fb + dy, $dot$); lab(fl + dx, ft + dy, $F_omega$); lab(fr + dx, ft + dy, $"CC"$)
}))

这个立方体把先前已知的各种有类型 λ 演算（以统一的语法重新表述）与 CC 联系起来，直观地呈现了抽象的三个“维度”。左下角是 $lambda_->$，它只有普通的项对项的抽象。向右移动，加入依赖类型所特有的类型对项的抽象：$lambda P$ 就是 λ 立方中与我们的 $LF$ 相对应的系统。向上移动，加入 System F 中项对类型的抽象，它刻画了多态。最后，向立方体的后平面移动，加入 $F_omega$ 所特有的高阶抽象，即类型对类型的抽象。

=== 纯类型系统

λ 立方中的类型系统，以及其他许多类型系统，都可以在*纯类型系统*的框架中描述（Terlouw，1989；Berardi，1988；Barendregt，1991，1992；Jutting、McKinna 和 Pollack，1994；McKinna 和 Pollack，1993；Pollack，1994）。纯类型系统（Pure Type System，PTS）有一个简单而优雅的核心定义，只用六条定型规则，就刻画了用 Π 类型构造的一大族系统。有了这种统一的表述，就可以一次为许多系统建立基本性质，还可以考虑类型系统之间的映射（所谓 PTS 态射）。

#rule-figure("2-9", [PTS 风格的一阶依赖类型（$lambda P$）], [$lambda P$])[
#section[语法]
#grammar(
  ($t$, [项：], (($s$, [sort]), ($x$, [变量]), ($lambda x : t . t$, [抽象]), ($t thin t$, [应用]), ($Pi x : t . t$, [依赖积类型]))),
  ($s$, [sort：], (($*$, [真类型的 sort]), ($square$, [kind 的 sort]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [变量绑定]))),
)
#section[定型][$Gamma tack t : T$]
$ Gamma tack * : square quad ("T-Star") $
$ (x : T in Gamma) / (Gamma tack x : T) quad ("T-Var") $
$ (Gamma tack S : * quad Gamma, x : S tack t : T) / (Gamma tack lambda x : S . t : Pi x : S . T) quad ("T-Abs") $
$ (Gamma tack t_1 : Pi x : S . T quad Gamma tack t_2 : S) / (Gamma tack t_1 thin t_2 : [x |-> t_2] T) quad ("T-App") $
$ (Gamma tack S : s_i quad Gamma, x : S tack T : s_j) / (Gamma tack Pi x : S . T : s_j) quad ("T-Pi") $
$ (Gamma tack t : T quad T equiv T' quad Gamma tack T' : s) / (Gamma tack t : T') quad ("T-Conv") $
其中 $(s_i, s_j) in {(*, *), (*, square)}$。
]

$LF$ 作为纯类型系统的表述见图 2-9。

关于 PTS，首先要注意的是，语法范畴只有“项”这一个，类型、项以及各种不同的抽象和应用都由它构成。尽管形式上只有一个语法范畴，为了直观，我们仍沿用以前的元变量。（因此字母 $T$ 和 $K$ 也都取值于项的语法范畴，但系统会分别确定它们是类型和 kind。）

为了区分类型和 kind 的层次，PTS 框架在形式系统内部使用称为 *sort* 的记号，给不同范畴的项分类。系统 $lambda P$ 需要两个 sort：一是 $*$，它与以前一样，是所有真类型的 kind；二是 $square$，它是良构 kind 所属的 sort。形如 $Gamma tack T : *$ 的判断取代了图 2-1 中的 $Gamma tack T kd *$，判断 $Gamma tack K : square$ 则取代了 $Gamma tack K$。

规则 T-Pi 限制可以对哪些 sort 作量化，以此控制 Π 类型的构成；这又限制了 T-Abs 可以引入哪些 λ 抽象。对于 $LF$，λ 抽象有两种实例，Π 构成也有两种实例。在 PTS 表述中，它们由 T-Pi 中允许的两对 sort 刻画：$s_i = s_j = *$ 时，得到一阶依赖积类型；$s_j = square$ 时，得到类型族的 kind。二者分别对应于图 2-1 中的 K-Pi 和 Wf-Pi。

主要的不同之处在于转换规则。纯类型系统中的等价关系 $s equiv t$ 定义在无类型的项之间，是 β 归约的相容闭包。这对元理论有很大的影响。

*2.7.1　习题〔★★★★〕*　从 $LF$ 的语法到 $lambda P$ 的语法有一个显然的映射。利用它给出一个命题，陈述两种表述之间的联系，并试着证明你的命题。□

=== λ 立方中的系统及其他

λ 立方中的其他系统可以用与图 2-9 相同的规则来表达，唯一的区别是 T-Pi 中允许哪些 sort 对 $(s_i, s_j)$ 的组合，由此控制可以在上下文中放入哪种抽象。下表刻画了 λ 立方中的各个系统：

#align(center, table(columns: 2, stroke: none, align: (left, left), inset: (x: 8pt, y: 3pt),
  table.hline(stroke: 0.5pt), [*系统*], [*PTS 构成规则*], table.hline(stroke: 0.4pt),
  $lambda_->$, ${(*, *)}$,
  $lambda P$, ${(*, *), (*, square)}$,
  $F$, ${(*, *), (square, *)}$,
  $F_omega$, ${(*, *), (square, *), (square, square)}$,
  $"CC"$, ${(*, *), (*, square), (square, *), (square, square)}$,
  table.hline(stroke: 0.5pt),
))

调整图 2-9 中的公理 T-Star（它是 PTS 形式定义中的另一个参数），就可以得到更多的 PTS。例如，如果取公理为

$ Gamma tack * : * quad ("T-TypeType") $

（同时把 T-Pi 限制为 ${(*, *)}$），就得到这样一个系统：$*$ 是所有类型（包括它自身）的 sort。在这个系统中，所有类型都有居留项，并且存在不能正规化的项（与 §2.6 中提到的 Coquand（1986）的结果一样）。系统的逻辑解释因此失去了意义；但在某些情形下，这样的系统是否仍可以用作程序设计语言的类型系统，还有争论的余地。

关于纯类型系统的更多细节，请读者参阅本章末尾给出的参考文献。

== 2.8　用依赖类型编程 <atapl-2-8>

如何设计带依赖类型的实用程序设计语言，是当前的一个研究课题。早期的语言包括 Pebble（Lampson 和 Burstall，1988）以及 Cardelli 的 Quest（Cardelli 和 Longo，1991）。如何在 Martin-Löf 类型论中编程，有专著介绍（Smith、Nordström 和 Petersson，1990）。较近的时候，Augustsson 提出了一门名为 Cayenne 的语言（1998），其语法基于函数式程序设计语言 Haskell；Xi 和 Pfenning 则研究了以 Standard ML 的一个片段为基础的语言 Dependent ML（1998；1999）。Cayenne 与 Dependent ML 的区别不只在于所选的底层语言，还体现了用依赖类型作实用编程时一个根本性的设计抉择。

=== 类型检查不可判定的语言

前几节展示了依赖类型的表达能力，既然如此，把依赖类型加进程序设计语言就是自然而又诱人的想法。然而，这种表达能力的代价是类型检查的复杂性。如前所述，对依赖类型作类型检查，有一项子任务是判定项的相等，而这又要求底层的项语言是强正规化的。另一方面，大多数实用程序设计语言都提供可能不终止的一般递归。如果简单地把依赖类型加进一门图灵完备的项语言，类型检查必然不可判定。

当然，类型检查仍然是半可判定的，因此不妨等上一段合理的时间，等不到答案再放弃，关掉类型检查器。Cayenne 采取的基本上就是这种做法，而且出人意料地成功。另一个例子是定理证明器 PVS（1996），它包含一门依赖类型的程序设计语言（在撰写本文时还处于实验阶段），其类型检查也是半可判定的。不过，在 PVS 中可以求助于交互式定理证明来辅助类型检查器。

并不是所有程序设计语言的设计者都喜欢不可判定的类型检查，而且出于可伸缩性等方面的原因，它可能不适合一般的应用。另一条路是围绕标准的程序设计语言特性来设计依赖类型语言，同时保证类型检查算法的复杂度较低。为此，必须牺牲依赖类型的一部分一般性。Dependent ML（DML）就是遵循这一思路的一项方案，本节余下部分将更详细地考察它。Zenger（1997）以“带索引的类型”之名研究过一个面向 Haskell 的类型系统，它与 DML 的类型系统密切相关。

这类类型系统有一项可贵的特点：类型检查是“静态”的，既不依赖于项的执行，也不依赖于对项的等价检查。正因为如此，有些作者根本不愿称它们为“依赖”类型。第 8 章给出的依赖类型定义比我们的定义稍严格一些，并作了这样的对照：一边是 DML 和带索引的类型这样的静态类型语言，另一边是在程序的编译与执行之间缺乏阶段区分的语言（见 §8.4）。

=== Dependent ML 的一个简化版本

DML 背后的关键思想是：类型不能依赖于任意类型的项，只能依赖于某些*索引 sort* 的项。类型检查会产生关于这些项的约束系统，其性质良好。于是，类型检查甚至（在一定程度上）类型推断，都可以归结为索引 sort 上的约束求解问题，而这是可判定的。

Pfenning 和 Xi 考虑了更丰富的可能性，而我们在这里把索引 sort 固定为整数及其线性子集。此外，我们的语言建立在前面所研究的 λ 演算之上，而不是基于某种形式的 Standard ML。

在深入细节之前，我们先看几个关于向量的简单例子。我们用 `int` 表示整数的索引 sort，并假定有一个基类型 `data` 和一个基类型族 `Vector : int→∗`，其中 `Vector[n]` 照常表示 `data` 上长度为 `n` 的数组。注意，例如 `Vector[-1]` 将是空的。接下来，我们引入常量

```
nil  : Vector[0]
cons : Πn:int.data → Vector[n] → Vector[n+1]
```

以及一个遵循如下定型规则的模式匹配构造：

$ (#math.vec(delim: none, gap: 0.5em, math.display($Gamma tack t_1 : "Vector"[i] quad Gamma, i = 0 tack t_2 : T$), math.display($Gamma, n : "int", x : "data", l : "Vector"[n], i = n + 1 tack t_3 : T$))) / (Gamma tack "match" t_1 "with" "nil" -> t_2 | "cons"[n](x, l) -> t_3 : T) quad ("Match-Vector") $

这里有几点值得注意。类型区分普通的非依赖函数空间 $T_1 -> T_2$ 和以索引 sort 为索引的类型族 $Pi x : I . T$。Π 类型的应用用方括号书写。上下文包含索引变量到索引 sort 的绑定、类型变量到类型的绑定，以及关于索引 sort 的项的约束。这里的约束是等式；一般来说，它们可以是某种受限形式的命题，以保持可判定性。

在这里，我们只关心 `nil`、`cons` 和 `match` 的定型行为。我们可以为 `match` 的实例设定显而易见的转换规则，以定义前面研究过的那种项相等判断。但重要的是要认识到，仅就类型检查而言，不必这样做，因为在 DML 式的系统中，项的相等与定型是完全脱钩的。

在例子中，我们允许这样定义递归函数：先声明函数及其类型，然后给出一个相应类型的实现，实现中可以调用正在定义的函数。#footnote[对任意类型 `T`，借助常量 `fixT : (T→T) → T` 即可达到这种效果。]

=== 例：拼接向量

我们想定义一个拼接两个向量的函数。它应当满足如下定型：

```
append : Πm:int.Πn:int.Vector[m] → Vector[n] → Vector[m+n]
```

为此，我们如下定义 `append` 的函数体：#footnote[原书下面代码的末行漏掉了最后一个右括号。——译者注]

```
append-body = λm:int.λn:int.λl:Vector[m].λt:Vector[n].
                match l with
                  nil → t
                | cons[r](x,y) → cons[r+n](x,append[r][n](y,t))
```

我们应当证明 `append-body` 与 `append` 具有相同的类型。令 $Gamma = m : "int", n : "int", l : "Vector"[m], t : "Vector"[n]$。反向应用规则 Match-Vector 之后，我们需要证明

$ Gamma, m = 0 tack t : "Vector"[m + n] $

以及

$ Gamma, r : "int", x : "data", y : "Vector"[r], m = r + 1 tack "cons"[r + n](x, "append"[r][n](y, t)) : "Vector"[m + n] $

对于第一个要求，我们注意到 $Gamma, m = 0 tack n = m + n : "int"$。有一条显然的类型等价规则：如果两个索引项相等，以它们为索引的 `Vector` 实例就等价。

$ (Gamma tack i = j) / (Gamma tack "Vector"[i] = "Vector"[j]) $

这条规则是 QT-App 在 DML 类型族上的一个实例。由它和类型转换规则，即得所需结论。

对于第二个要求，我们首先注意到，假定 `append` 具有所声称的定型，那么其中的 `append` 子项具有类型 `Vector[r+n]`，因而由 `cons` 的定型，整个项具有类型 `Vector[r+n+1]`；而在给定的上下文中，这等于 `Vector[m+n]`，于是再次借助类型转换即得所需的定型。

=== 例：拆分向量

这个例子展示了 DML 中受限形式的 Σ 类型。同样，我们既有以索引 sort 为索引的依赖和，也有非依赖的和（即普通的笛卡儿积）。我们使用如下的类型缩写：

```
T(m) = Σp:int.Σq:{ i | p+i=m }.Vector[p] * Vector[q]
```

类型 `T(m)` 的元素形如 `(p,(q,(k,l)))`，为避免过多的括号，我们把它写作 `(p,q,k,l)`。项 `p` 和 `q` 是整数索引，满足约束 `p + q = m`。

现在可以定义函数 `split`，它把一个向量划分成两段，两段的长度也一并给出：

```
split : Πm:int.Vector[m] → T(m)
split-body = λm:int.λl:Vector[m].
  match l with
    nil ⇒ (0,0,nil,nil) : T(0)
  | cons[r](x,y) ⇒ let (p,q,u,v) = split[r](y) in
      if test(x) then (p+1, q, cons[p](x,u), v) : T(r+1)
                 else (p, q+1, u, cons[q](x,v)) : T(r+1)
```

其中 `test(x)` 是某个未指明的取布尔值的项。`split` 的定型保证：把两个结果向量拼接起来，所得向量的长度与输入相同。注意，我们能够表达存在某一对 `p` 和 `q` 使得 `p+q=m`，其中 `m` 是输入的长度；但由于 DML 中谓词的形式受限，无法表达 `p` 等于输入中使 `test(x)` 为真的元素 `x` 的个数。

来看 `split` 如何定型。令 $Gamma = m : "int", l : "Vector"[m]$。我们有 $Gamma, m = 0 tack T(0) = T(m)$，match 的第一种情形就解决了。对于第二种情形，我们需要证明

$ Gamma, p : "int", q : "int", p + q = r, u : "Vector"[p], v : "Vector"[q], r + 1 = m \
  tack (p + 1, q, "cons"[p](x, u), v) : T(r + 1) = T(m) $

if 语句的 else 分支也类似。同样，由平凡的等式推理，再加上和类型应有的规则，即可得出。

=== 简化的 DML 的定义

图 2-10 汇总了我们这个简化形式的 DML 的语法。大多数定型规则都是常规的，因此我们把完善这个系统的工作留作习题。

DML 的定义与带 Σ 类型的 $LF$ 密切相关，区别在于只能依赖于索引 sort 的特殊项，因此语法也相应地划分为两部分。索引 sort 包括整数以及索引 sort 的子集。构成子集时，只能使用一类受限的谓词。在我们这里，这些谓词是线性不等式的合取（两个索引相等 $i_1 = i_2$ 可以定义为 $i_1 <= i_2 and i_2 <= i_1$）。索引项本身只限于变量、常量、项的加法以及乘以常量。给定索引 sort、命题或索引项 $I$，我们用 $"FIV"(I)$ 表示 $I$ 的自由（索引）变量。索引变量与普通变量使用同一个变量范畴，但从定型上下文可以看出一个变量取值于索引项还是普通项。给定上下文 $Gamma$，令 $"IV"(Gamma)$ 表示 $Gamma$ 中声明的索引变量的集合。索引语法中的项 $I$ 在 $Gamma$ 中是良构的，当且仅当 $"FIV"(I) subset.eq "IV"(Gamma)$；检查索引语法的良构性不需要定型规则。对于上下文，我们照例假定任何变量至多绑定一次，并且声明 $x : I$ 和约束 $P$ 中出现的自由变量都在上下文中更早的位置声明过。

#rule-figure("2-10", [简化的 Dependent ML（DML）], [DML])[
#grammar(
  ($I$, [索引 sort：], (($"int"$, [整数索引 sort]), (${x : I | P}$, [子集 sort]))),
  ($P$, [命题：], (($P and P$, [合取]), ($i <= i$, [索引不等式]))),
  ($i$, [索引项：], (($x$, [变量]), ($q$, [常量 $q in ZZ$]), ($q i$, [乘以 $q in ZZ$]), ($i + i$, [加法]))),
  ($t$, [项：], (($x$, [变量]), ($lambda x : I . t$, [索引抽象]), ($t[i]$, [索引应用]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]), ($(i, t)$, [索引配对]), ($(t, t)$, [项配对]), ($"let" (x, y) = t "in" t$, [投影]))),
  ($T$, [类型：], (($X$, [类型／类型族变量]), ($Pi x : I . T$, [带索引的积]), ($Sigma x : I . T$, [带索引的和]), ($T[i]$, [类型族应用]), ($T_1 -> T_2$, [函数类型]), ($T_1 * T_2$, [笛卡儿积]))),
  ($K$, [kind：], (($*$, [真类型的 kind]), ($Pi x : I . K$, [类型族的 kind]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]), ($Gamma, x : I$, [索引变量绑定]), ($Gamma, P$, [约束]))),
)
]

普通项中，应用的实参位置和序对的第一分量可以是索引项。类型可以依赖于索引项，却不能依赖于普通项。因此，函数空间和笛卡儿积不能定义为 Π 类型和 Σ 类型的特例，而必须作为原语包含进来。kind 与 LF 中的完全一样，只是依赖限于索引 sort $I$。

在定型规则中，我们假定给出两个以语义方式定义的判断：

#align(center, table(columns: 2, stroke: none, inset: (x: 8pt, y: 2pt),
  $Gamma models P$, [$P$ 是 $Gamma$ 的推论],
  $Gamma models i : I$, [$i : I$ 可由 $Gamma$ 中的假设推出],
))

这两个判断只依赖于 $Gamma$ 中的索引假设和命题，其含义应当是清楚的。例如，我们有：

$ x : {y : "int" | y >= 8}, z : "int", z >= 9 models x + z >= 13 $

利用索引语法在 $ZZ$ 中的显然解释，可以形式化地定义这两个判断（见习题 2.8.1）。

在实践中，我们当然关心推导这两个判断的算法。在我们简化的 DML 中，判断 $Gamma models P$ 和 $Gamma models i : I$ 都是可判定的，并且有著名的方法可以用来处理整数上的线性等式。对于更复杂的索引语言，这两个判断可能都不可判定；例如，如果允许索引项相乘，并允许命题中出现存在量化，那么希尔伯特第十问题不可判定，这两个判断也就不可判定。

在定型规则中，每当需要检查一个索引项属于某个索引 sort 时，就使用这一语义判断。例如，类型族应用的规则变为：

$ (Gamma tack S kd Pi x : I . K quad Gamma models i : I) / (Gamma tack S[i] kd [x |-> i] K) quad ("DML-K-App") $

语言其余部分的定型规则与 $LF$ 及简单类型 λ 演算的类似。例如，索引抽象有如下规则：

$ (Gamma, x : I tack t : T) / (Gamma tack lambda x : I . t : Pi x : I . T) quad ("DML-I-Abs") $

而对于普通抽象，我们引入箭头：

$ (Gamma, x : S tack t : T) / (Gamma tack lambda x : S . t : S -> T) quad ("DML-T-Abs") $

配对和投影也同样各有两条规则。对于带索引的序对的投影，我们有依赖的情形：

$ (Gamma tack t : Sigma x : I . T quad Gamma, x : I, y : T tack t' : T') / (Gamma tack "let" (x, y) = t "in" t' : T') quad ("DML-I-Proj") $

也可以仿照 $LF$ 的做法给出定型的算法式版本；区别在于，算法式的类型相等归结为检查索引约束，这可以用约束求解以语义的方式完成，无需任何正规化。特别是，类型检查中完全不掺杂项的相等。算法式相等的关键规则是

$ (Gamma atk S_1 equiv S_2 quad Gamma models i_1 = i_2) / (Gamma atk S_1 thin i_1 equiv S_2 thin i_2) quad ("DML-QIA-App") $

其中第二个判断是语义推论判断 $Gamma models P$ 的一个实例。

*2.8.1　习题〔★★〕*　给出 DML 索引语法的语义解释。只考虑 $Gamma$ 中的索引变量，*索引环境* $eta$ 是一个从索引变量到整数的函数。有了这个概念，就可以把 $Gamma models P$ 定义为 $forall eta . thin eta models Gamma ==> eta models P$。完成这个定义。□

*2.8.2　习题〔★★★，↛〕*　定义类型检查判断，把 DML 的表述补充完整，并给出一个类型检查算法。□

=== 收尾的例子：认证参数

文献中已有几个说明 DML 用途的应用例子，包括消除数组边界检查，以及消除模式匹配中不必要的情形。我们不重复那些例子，而是给出一个稍有不同的例子，说明如何用 DML 式的定型来认证函数的参数满足约束。#footnote[这个例子取自 Mobile Resource Guarantees 项目（EU IST-2001-33149）；见 #link("http://www.lfcs.inf.ed.ac.uk/mrg")。]

设想我们正在为一个嵌入式系统编程，该系统为汽车上的车载计算机提供安全功能。现有一个系统调用可用：

```
brake : int * int → unit
```

每次以参数 `(x,y)` 调用 `brake`，都必须满足某个命题 $P(x, y)$，例如若干线性不等式的合取，它描述某种“安全窗口”；这一点对安全至关重要。

为了保证这一点，我们应当假定 `brake` 具有如下定型，并试着在这一假定下为主程序定型。注意，`brake` 是作为系统调用提供的，因此可以为它假定任意的定型。

```
brake : {(x,y) : int * int | P} → unit
```

其中 `P` 编码了 $P(x, y)$。遗憾的是，这个定型并不完全符合 DML 的框架，因为它不恰当地混用了索引 sort 和普通类型。为此，我们引入一个类型族 `Int : int → ∗`，其直观含义是：`Int(x)` 是只含整数 `x` 的 singleton 类型，这里的 `x` 是“运行时”的整数，而不是索引项。我们还需要运行时整数的特殊定型：

```
0      : Int(0)
1      : Int(1)
plus   : Πx,y:int.Int(x) → Int(y) → Int(x+y)
timesq : Πx:int.Int(x) → Int(qx)
```

其中 `q` 是一个固定的整数。有了这些定型，就可以在普通项中反映索引项。此外，我们还需要一个类型族 `Bool:int→∗`，其直观含义是：若 `1<=x`，则 `Bool(x)` 包含 `true`；若 `x<=0`，则 `Bool(x)` 包含 `false`。现在我们可以设定常量：

```
true  : Πx:int|1<=x. Bool(x)
false : Πx:int|x<=0. Bool(x)
leq   : Πx,y:int. Int(x) → Int(y) → Bool(1+y-x)
```

（其中 `Πx:int|P.T` 是 `Πx:{x:int | P}. T` 的缩写。）

我们还需要一个遵循如下定型规则的情形区分构造：

$ (Gamma tack t_1 : "Bool"(i) quad Gamma, 1 <= i tack t_2 : T quad Gamma, i <= 0 tack t_3 : T) / (Gamma tack "if" t_1 "then" t_2 "else" t_3 : T) $

注意，如果借助 if-then-else 来定义布尔否定，就会得到定型：

```
not : Πx:int. Bool(x) → Bool(1-x)
```

因为 `1<=x |= 1-x<=0` 且 `x<=0 |= 1<=1-x`。遗憾的是，导出的合取与析取的定型相当弱：

```
andalso,orelse : Πx,y:int.Bool(x)→Bool(y) → Σz:int.Bool(z)
```

Xi 为布尔值引入了一个单独的索引 sort，并在索引层面上配以通常的运算。这样，布尔运算就有了更精确的定型，例如

```
orelse : Πx,y:bool.Bool(x)→Bool(y)→Bool(x ∧ y).
```

代价是，两种理论组合起来之后，约束求解要复杂得多。

回到系统调用的例子。假设线性约束 `P` 就是 `x+y<=10`，而主函数只是 `brake` 的一个包装，确保约束确实得到满足，即

```
main(x,y) = if x+y<=10 then call brake(x,y) else call brake(0,0)
```

下面是相应的 DML 版本。我们假定系统调用 `brake` 满足定型

```
brake : Πx,y:int|x+y<=10.Int(x) → Int(y) → unit

main : Πx,y:int.Int(x) → Int(y) → unit
main-body = λx,y:int.λxx:Int(x).λyy:Int(y).
              if leq[x+y,10](plus[x,y](xx,yy))
              then brake[x,y](xx,yy)
              else brake[0,0](0,0)
```

这个例子虽然相当简单，却说明了把索引 sort 约束与函数调用联系起来的一般技术。只要这个定义是类型正确的，对 `brake` 的调用就必定总是处在所要求的安全窗口之内。

=== 小结与展望

本节介绍了 DML 一个简化片段的理论。Pfenning 和 Xi 的 DML 有一项重要特性：类型检查归结为约束求解（例如在整数论域中），而不是对项作正规化。因此，即使有一般递归，类型检查也仍有可能保持可判定。

DML 的例子表明，索引注解相当繁重。幸好，其中大多数可以自动推断出来，这个过程称为 elaboration。在上面的例子中，看来可以这样重建注解：先用关于作用域内索引变量的待定线性项代替注解，再解出其中的系数。Xi 的博士论文（1998）把 elaboration 详细地表述为一个逻辑程序，其风格与我们的算法式类型检查类似。#footnote[原书此处也误作“算法式子类型”。——译者注]

最初的 DML 有一条设计准则，就是允许在普通的 Standard ML 程序中添加额外的类型注解。当前面向程序设计的依赖类型系统研究，寻求在程序设计语言层面上取得进一步的进展，目标是为应用依赖类型论提供更舒适的高级记法和新的程序设计语言抽象。一个例子是丰富模式匹配，见 McBride（2000）以及 McBride 和 McKinna（2004）。

就此而言，CIC 这样的底层类型论，表达能力绰绰有余；难的是让这些系统更便于使用，为此需要加入程序设计语言构造、简便的记号和高级的推断技术。现有的实现面向数学上的交互式证明开发，要用于程序设计语言，还需加以调整。这些激动人心的发展，让人对用依赖类型编程的未来充满期待。

== 2.9　依赖类型的实现 <atapl-2-9>

最后，本节描述前几节所述依赖类型论的一个 OCaml 实现。该实现允许对项和类型作声明和定义；一旦给出声明或定义，就立即作类型检查。给出项时可以附带类型，这时会检查该类型；也可以不附带类型，这时会推断出类型。kind 也是如此。此外，还可以要求把良类型的项正规化。

类型检查算法的做法，就是对图 2-3 和图 2-4 中的规则，以及后面扩展这些判断的各图中的规则求值。更确切地说，我们有如下（同时定义的）函数：#footnote[原书把最后两个函数的类型误作 `context → ty → ty → bool`，与 `tyeqv` 相同。——译者注]

```
val whnf      : term → term
val typeof    : context → term → ty
val kindof    : context → ty → kind
val checkkind : context → kind → unit
val tyeqv     : context → ty → ty → bool
val kindeqv   : context → kind → kind → bool
val tmeqv     : context → term → term → bool
```

这些函数是用模式匹配编码算法式规则来实现的。例如，`tmeqv` 的定义开头如下：

```
tmeqv ctx tm1 tm2 =
  let tm1’ = whred true ctx tm1 in
  let tm2’ = whred true ctx tm2 in
  match (tm1’,tm2’) with
    (TmVar(fi,i,j), TmVar(fi’,i’,j’)) → i=i’
  | (TmAbs(_,x,tyS1,tmS2),TmAbs(_,y,tyT1,tmT2)) →
      let ctx’ = addbinding ctx x (VarBind(tyS1)) in
      tmeqv ctx’ tmS2 tmT2
  ...
```

（`whred` 的第一个参数是一个标志，表示是否允许展开上下文中的定义。）

我们强调，这个实现是对前面所述语法和规则的直接翻译。有许多理想的特性能让依赖类型编程更为便利，例如实参合成（Harper 和 Pollack，1991），或交互式、目标制导的项构造；这些特性它一概没有。不过，正因为实现简单，在其上试验各种扩展应当不难。该程序建立在 TAPL 的 $F_omega$ 实现之上，采用了相同的设计和数据结构（见 TAPL 第 6、7 和 30 章）。

下面用一些例子来说明这个实现的用法。注意，要得到像 $Pi x : A . B$ 这样的类型，应当向系统输入 ASCII 文本 `Pi x:A.B`。

=== 例子

用命令

```
A : ∗;
Nat : ∗;
zero : Nat;
succ : Πn:Nat.Nat;
Vector : Πn:Nat.∗;
```

我们声明变量 `A` 和 `Nat`、常量 `zero` 和 `succ`（意在表示自然数的零和后继），以及一个依赖于类型 `Nat` 的类型 `Vector`。注意，这个实现不支持 $->$，必须始终使用 Π 类型。接下来，我们用

```
nil  : Vector zero
cons : Πn:Nat. Πx:A. Πv:Vector n. Vector (succ n)
```

声明构成向量的函数，这样就可以定义一个构成长度为三的向量的函数：

```
one = succ zero;two = succ one;
mkthree = λx:A.λy:A.λz:A.
            cons two z (cons one y (cons zero x nil));
```

实现会推断出 `mkthree` 的类型，作出回应：

```
mkthree : Πx:A. Πy:A. Πz:A. Vector (succ two)
```

现在我们可以把 `mkthree` 部分应用于两个类型为 `A` 的元素：

```
a:A; b:A;
mkthree a b;
```

得到的回应是

```
λz:A.
  cons (succ (succ zero)) z
    (cons (succ zero) b (cons zero a nil)) :
  Πz:A.Vector(succ (succ (succ zero)))
```

这个回应暴露了该实现的两个弱点。第一，结果中的定义总会展开，在实践中，这样的输出几乎总是没法读。第二，`cons` 的第一个实参必须显式给出，而且会打印出来，尽管它本可以从后面实参的类型推断出来。#footnote[原书作“第二个实参的类型”；按 `cons` 的声明，其第二个实参是元素 `x:A`，能据以推断 `n` 的是第三个实参 `v:Vector n`。——译者注]依赖类型的实用实现克服了这两个问题。例如，在 LEGO（Luo 和 Pollack，1992）中，`mkthree` 将（用我们的记号）定义为

```
mkthree = λx:A.λy:A.λz:A. cons z (cons y (cons x nil));
```

而对 `mkthree a b` 的回应将是

```
λz:A.cons z (cons b (cons a nil)) :
  Πz:A.Vector three
```

为了让 LEGO 知道 `cons` 的第一个实参是隐式的，我们必须这样声明 `cons`：

```
Πn|Nat. Πx:A. Πv:Vector n. Vector (succ n)
```

其中的竖线表示该实参是隐式的，由实参合成机制补出。

回到我们的实验性检查器，下面演示 Σ 类型。我们声明三个类型

```
A:∗; B:Πx:A.∗; C:Πx:A.Πy:B x.∗;
```

并定义

```
S = Σx:A.Σy:B x.C x y;
```

假设

```
a:A; b:B a; c: C a b;
```

那么可以构成

```
(a,(b,c:Σy:B a.C a y):S);
```

它是 `S` 的一个元素。第一个类型注解实际上是多余的，该实现允许把上式缩写为

```
(a,b,c:S)
```

如果我们声明

```
Q : Πx:S.∗;
x:S; y:Q x;
```

那么下面的类型转换（typecast）会成功

```
y:Q (x.1,x.2.1,x.2.2:S);
```

这说明了内建的满射配对。

最后，下面是 CC 中自然数的定义：

```
nat = all a:Prop.all z:Prf a.all s:Πx:Prf a.Prf a. a;
```

注意，在这个实现中 `Prf` 总是需要加括号。

我们还要指出，在默认情况下，该实现打印输入项的弱头正规形。项 `t` 的 β 正规形可以用命令 `Normal t` 打印。

== 2.10　延伸阅读 <atapl-2-10>

依赖类型论已得到广泛的研究，其中很多发展都建立在 Per Martin-Löf 的开创性工作之上。这里无意全面综述文献，只为与本章内容相关的工作提供一些线索。

爱丁堡逻辑框架及其类型系统见 Harper、Honsell 和 Plotkin（1993）的描述。我们的 $LF$ 具有相同的类型结构，但省略了签名，并且用的是声明式的相等判断，而不是无类型的等价关系。Harper 和 Pfenning（2004）给出了更完整、也较新的表述，其中同样包含相等判断。

许多文献考虑了比 LF 更丰富的类型论。构造演算由 Coquand 和 Huet（1988）提出，并在相关的类型论中得到进一步发展（Mohring，1986；Luo，1994；Pollack，1994）。依赖类型的类型检查算法最早由 Coquand（1991）、Cardelli（1986；1988b）研究，de Bruijn 的 AUTOMATH 系统（1980）与此密切相关，其中也研究过这类算法。

关于纯类型系统，最好的综述仍然是 Barendregt 的手册文章（1992），其中包括对 λ 立方的描述。虽然 PTS 的定义简洁优雅，但发展 PTS 的元理论却出人意料地困难。自 Barendregt 的文章以来，人们取得了若干重要的结果和改进。例如，Pollack（1994）研究了在类型论自身之中形式化 PTS 的元理论，Poll（1998）对具有正规化性质的 PTS 建立了展开延迟性质，Zwanenburg（1999）研究了在 PTS 中加入子类型。

对于纯 CC，只要把它翻译到一个具有正规化性质的简单类型系统，就能轻松证明正规化。CIC 这样的类型论既有归纳类型，又允许对 kind 作量化，这种办法就行不通了，强正规化必须从头证明。迄今为止，对 Coq 中实现的 CIC 只发表过部分的证明；目前最接近的工作是 Miquel 近来的博士论文（2001）。对于 LEGO 中实现的 UTT，Goguen（1994）给出了强正规化证明，其中引入了*有类型操作语义*的思想，作为在有类型的环境中管理归约的一种更受控的方式。

本章没有讨论依赖类型的语义。这方面已有相当多的研究；Hofmann（1997b）介绍了其中一种方法，并与其他文献作了一些比较。值得注意的贡献包括 Cartmell（1986）、Erhard（1988）、Streicher（1991）和 Jacobs（1999）。
