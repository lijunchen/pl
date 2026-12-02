#import "figures/rules.typ": added, grammar, rule-figure, section

#import "figures/drawing.typ": fit
#import "figures/levels.typ"

= 第 29 章　类型算子与 kinding <tapl-29>

前面各章常用 `CBool = ∀X. X → X → X;` 和 `Pair Y Z = ∀X. (Y→Z→X) → X;` 这类缩写，以使示例更易读；例如，写 `λx:Pair Nat Bool. x` 就比冗长的 `λx:∀X.(Nat→Bool→X)→X. x` 方便得多。#footnote[本章引入的系统是带类型算子的纯简单类型 λ 演算 $lambda_omega$（图 29-1）。示例还用到数与布尔值（图 8-2）以及全称类型（图 23-1）。配套的 OCaml 实现为 `fullomega`。]

`CBool` 是简单缩写，在例子中见到它时，只需将其替换为定义的右端即可。`Pair` 则是*参数化缩写*：遇到 `Pair S T` 时，须用实际类型 $S$ 和 $T$ 代换定义中的形参 $Y$ 和 $Z$。换言之，`Pair` 这类缩写为定义类型表达式层次的函数提供了一种非形式化记法。

我们也曾用到 `Array T` 和 `Ref T` 之类的类型层表达式，其中包含*类型构造子* `Array` 与 `Ref`。这些构造子虽由语言内置而非由程序员定义，本质上同样是类型层次的函数。例如，可以把 `Ref` 看作这样一个函数：对每个类型 $T$，给出存放 $T$ 型元素的引用单元的类型。

本章和随后两章将更形式化地研究这些类型层函数，统称为*类型算子*。本章在类型层次引入基本的抽象与应用机制，精确刻画两个类型表达式何时应视为等价，并引入称为 *kinding* 的良构性关系，以防止写出无意义的类型表达式。第 30 章更进一步，将类型算子视作*一等公民*——即可以作为实参传入函数的实体——由此引入著名的 System $F_omega$，将 System F 中对类型的量化（第 23 章）推广为对类型算子的*高阶量化*。第 31 章将考察类型算子、高阶量化与子类型三者的结合。

== 29.1　直观认识 <tapl-29-1>

要研究类型层次的函数，首先需要确定抽象和应用的记法。惯常做法是沿用与项层次*相同*的记法：以 λ 表示抽象，以并置表示应用。#footnote[这种精简记法的唯一弊端在于，指称不同类别表达式的术语有时会略显拗口。具体而言，“类型抽象”如今既可能指期望以类型为实参的抽象（即如 `λX.t` 这样的项），也可能指类型层次上的抽象（即如 `λX.{a:X}` 这样的类型表达式）。在两种含义都可能出现的语境下，人们通常把前者称作“多态函数”，把后者称作“类型层抽象”或“算子抽象”。]例如，`λX.{a:X,b:X}` 表示给定类型 $T$ 后生成记录类型 `{a:T,b:T}` 的函数；将它应用于实参 `Bool`，写作 `(λX.{a:X,b:X}) Bool`。

与普通函数一样，多参数的类型函数也可以通过*柯里化*由单参数函数构造而来。例如，类型表达式 `λY. λZ. ∀X. (Y→Z→X) → X` 表示一个双参数函数——严格来说，它是一个单参数函数，应用于类型 $S$ 后得到另一个单参数函数，后者应用于类型 $T$ 后便给出类型 `∀X.(S→T→X)→X`。

我们将继续为较长的类型表达式（包括类型算子）使用非形式化缩写。例如，本章余下部分假设有如下缩写：

```
Pair = λY. λZ. ∀X. (Y→Z→X) → X;
```

示例中写作 `Pair S T` 时，实际意指 `(λY. λZ. ∀X. (Y→Z→X) → X) S T`。换言之，我们将先前沿用的参数化缩写这一非形式化约定，替换成了两部分：一边是更基础的非形式化约定（每逢简单缩写即展开为定义右端），另一边则是类型算子定义与实例化的形式化机制。定义和展开缩写的操作本身也可以形式化——使其成为对象语言中的操作，而非元语言中的约定——但本书不在此展开。有兴趣的读者可参阅带*定义*或 *singleton kind* 的类型系统文献，参见 Severi 和 Poll（1994）、Stone 和 Harper（2000）、Crary（2000）及其中引用的其他著作。

在类型层次引入抽象与应用后，同一个类型便可以有多种写法。例如，若 `Id` 是类型算子 `λX.X` 的缩写，则下列各表达式指的都是同一个箭头类型：

```
Nat→Bool          Nat→Id Bool      Id Nat→Id Bool
Id Nat→Bool       Id (Nat→Bool)    Id (Id (Id Nat→Bool))
```

为使这一直觉精确化，我们在类型上引入*定义等价*关系，记作 $S ≡ T$。该定义中最核心的一条规则为：

$ (lambda X :: K_11 . T_12) thin T_2 equiv [X |-> T_2] T_12 quad ("Q-AppAbs") $

它表明，将类型层抽象应用于实参，等价于在抽象体中以实参代换形参。类型检查借助如下新规则利用定义等价：

$ frac(Gamma tack t : S quad S equiv T, Gamma tack t : T) quad ("T-Eq") $

这恰好刻画了以下直觉：若两个类型等价，则其中一个的所有成员也都是另一个的成员。

抽象与应用机制带来的另一种新可能，是写出毫无意义的类型表达式。例如，将一个 proper type 应用于另一个 proper type，如类型表达式 `(Bool Nat)`，就和在项层次把 `true` 应用于 `6` 一样毫无意义。为杜绝此类荒谬写法，我们引入一套 *kind* 系统，按元数对类型表达式分类，正如箭头类型刻画项的元数一样。

kind 由单个原子 kind `*`（读作“type”）和单个构造子 `⇒` 构成。下面是几个例子：

- `*` 是 proper type（如 `Bool` 和 `Bool→Bool`）的 kind。
- `*⇒*` 是类型算子（即从 proper type 到 proper type 的函数）的 kind。
- `*⇒*⇒*` 是从 proper type 到类型算子的函数（即双参数算子）的 kind。
- `(*⇒*)⇒*` 是从类型算子到 proper type 的函数的 kind。

因此，kind 可以说是“类型的类型”。本质上，kind 系统正是“上移一层”的简单类型 λ 演算。

下文用“类型”泛指一切类型层次的表达式——既包括 `Nat→Nat` 和 `∀X.X→X` 这类普通类型，也包括 `λX.X` 这类类型算子。当需要特指真正用来对项分类的普通类型时，便称其为 *proper type*。

具有 `(*⇒*)⇒*` 这类 kind 的类型表达式称为*高阶类型算子*。项层次的高阶函数往往极其有用，高阶类型算子则颇为冷僻；不过第 32 章将看到一类用到它们的例子。

为简化检查类型表达式是否具有合法 kind 的问题，我们为每个类型层抽象所绑定的变量标上 kind。例如，`Pair` 算子的正式写法如下：

```
Pair = λA::*. λB::*. ∀X. (A→B→X) → X;
```

（注意这里的双冒号。）不过，由于几乎所有这类标注都是 `*`，我们仍将继续把 `λX.T` 作为 `λX::*.T` 的简写。

几幅图或许有助于厘清这些概念。现在语言中的表达式分为三个独立的类别：项、类型和 kind。项层次包含基本数据值（整数、浮点数）、复合数据值（记录等）、值层次的抽象、应用，以及类型抽象和类型应用。

#fit(88%, levels.levels(1))

类型层次包含两类表达式。第一类是 proper type，如 `Nat`、`Nat→Nat`、`Pair Nat Bool` 和 `∀X.X→X`，其中的成员都是项。（当然，并非所有项都有类型，例如 `(λx:Nat.x) true` 就没有。）

#fit(88%, levels.levels(2))

第二类是 `Pair` 与 `λX.X→X` 等类型算子。它们自身不对项分类（问“什么项的类型为 `λX.X→X`？”毫无意义），但可以应用于类型实参，构成 `(λX.X→X) Nat` 这样能对项分类的 proper type。

#fit(88%, levels.levels(3))

注意，proper type（即 kind 为 `*` 的类型表达式）可以包含具有更高阶 kind 的类型算子作为子表达式，如 `(λX.X→X) Nat` 或 `Pair Nat Bool`，恰如属于 `Nat` 等基类型的项也可以包含 λ 抽象作为子表达式，如 `(λx:Nat.x) 5`。

最后是 kind 层次。最简单的 kind 是 `*`，所有 proper type 都是它的成员。

#fit(88%, levels.levels(4))

`λX.X→X` 和 `Pair` 等类型算子属于 `*⇒*`、`*⇒*⇒*` 等 arrow kind。非良构的类型层表达式，如 `Pair Pair`，不属于任何 kind。

#fit(88%, levels.levels(5))

*29.1.1　习题〔★〕*　类型层表达式 `∀X.X→X` 与 `λX.X→X` 在含义上有什么区别？□

*29.1.2　习题〔★〕*　为什么 `Nat→Nat` 这样的箭头类型不具有 `*⇒*` 一类的 arrow kind？□

行文至此，一个自然的问题是：“表达式为什么到第三层就停下来？”难道不能继续引入从 kind 到 kind 的函数、kind 层次的应用等等，再添上按功能对 kind 表达式分类的第四层，如此无穷推进吗？*纯类型系统*领域的研究者已经考察过这类系统（Terlouw，1989；Berardi，1988；Barendregt，1991，1992；Jutting、McKinna 和 Pollack，1994；McKinna 和 Pollack，1993；Pollack，1994）。不过就程序设计语言而言，事实证明三层已经足够。

实际上，虽然几乎所有静态类型语言都以某种形式提供类型算子，但语言设计者很少将眼前这套表述的全部表达力都交给程序员。一些语言（如本书写作时的 Java）只提供 `Array` 等少数内置类型算子，没有定义新算子的设施。另一些语言则将类型算子与其他语言特性捆绑在一起；例如 ML 将类型算子作为 `datatype` 机制的一部分，允许定义如下参数化数据类型：#footnote[为便于举例，这里忽略了 ML 对标识符大小写的约定。在 OCaml 中，这一定义实际写作 `type 'a tyop = Tyoptag of ('a -> 'a);`。]

```
type 'a Tyop = tyoptag of ('a → 'a);
```

按本书的记法，这写作 `Tyop = λX. <tyoptag:X→X>;`。换言之，在 ML 中可以定义参数化的变体类型，但不能定义任意的参数化类型。这一限制的好处在于，凡是程序中类型层出现类型算子 `Tyop` 的地方，项层都会出现相应的标签 `tyoptag`——也就是说，类型检查器每次需要借助定义等价关系将 `Tyop Nat` 这类类型替换为归约形式 `Nat→Nat` 时，程序中都有显式出现的 `tyoptag` 加以标记。#footnote[译注：此处讨论的是 `datatype` 声明。按上面的定义，`Tyop Nat` 展开后实际为单分支变体 `<tyoptag:Nat→Nat>`，其中标签所携带的值才具有函数类型 `Nat→Nat`。]这大大简化了类型检查算法。#footnote[这一限制与 §20.1 所讨论的 ML 对递归类型的处理相似。通过把递归类型纳入 `datatype` 定义，将 `fold`／`unfold` 标注隐藏在变体类型的加标签与分情况分析操作之中，程序员便能享有 equi-recursive 类型的便利，而类型检查器则得以保持 iso-recursive 类型的简洁。]

篇幅所限，这里只讨论 kind 上的 `⇒` 构造子，但学界已经研究了众多其他构造子；事实上，用于检查和追踪类型表达式各种性质的 kinding 系统，其丰富程度足以媲美用于分析项性质的类型系统。例如：*record kind* 的元素是“由类型组成的记录”（切勿与“记录的类型”混淆），它为定义相互递归类型系统提供了自然方式；*row kind* 描述“字段行”，可用于在带行变量多态的系统中组装记录类型（见 §22.8）；*power kind*（或称*幂类型*）提供了表述子类型的另一种方式（见 Cardelli，1988a）；*singleton kind* 与*定义*（见 §29.1）以及带*共享*的模块系统（见 §30.5）相关；*dependent kind* 则是 §30.5 所讨论依赖类型“上移一层”的对应物；如此种种，不一而足。

== 29.2　定义 <tapl-29-2>

图 29-1 给出了带类型算子的核心 λ 演算的完整定义。在项层次，该演算仅包含简单类型 λ 演算的变量、抽象和应用（因此称为*带类型算子的简单类型 λ 演算*）。类型层次包括通常的箭头类型和类型变量，另加算子抽象与算子应用。本系统略去了 `∀X.T` 这类量化类型，第 30 章将对此详加讨论。

#rule-figure("29-1", [类型算子与 kinding（$lambda_omega$）], [$-> #added[$arrow.r.double$]$], basis: [扩展 $lambda_arrow$（图 9-1）], breakable: true)[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T.t$, [抽象]), ($t thin t$, [应用]),)),
  ($v$, [值：], (($lambda x : T.t$, [抽象值]),)),
  ($T$, [类型：], ((added($X$), added[类型变量]), (added($lambda X "::" K.T$), added[算子抽象]), (added($T thin T$), added[算子应用]), ($T -> T$, [函数类型]),)),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]), (added($Gamma, X "::" K$), added[类型变量绑定]),)),
  (added($K$), added[kind：], ((added($*$), added[proper type 的 kind]), (added($K => K$), added[类型算子的 kind]),)),
)
#section[求值][$t --> t'$]
$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad ("E-App1") $
$ frac(t_2 --> t'_2, v_1 thin t_2 --> v_1 thin t'_2) quad ("E-App2") $
$ ( lambda x : T_(11).t_(12)) thin v_2 --> [x |-> v_2]t_(12) quad ("E-AppAbs") $
#section[#added[kinding]][#added[$Gamma tack T "::" K$]]
$ #added[$display(frac(X "::" K in Gamma, Gamma tack X "::" K))$] quad ("K-TVar") $
$ #added[$display(frac(Gamma"," X "::" K_1 tack T_2 "::" K_2, Gamma tack lambda X "::" K_1.T_2 "::" K_1 => K_2))$] quad ("K-Abs") $
$ #added[$display(frac(Gamma tack T_1 "::" K_(11) => K_(12) quad Gamma tack T_2 "::" K_(11), Gamma tack T_1 thin T_2 "::" K_(12)))$] quad ("K-App") $
$ #added[$display(frac(Gamma tack T_1 "::" * quad Gamma tack T_2 "::" *, Gamma tack T_1 -> T_2 "::" *))$] quad ("K-Arrow") $
#section[#added[类型等价]][#added[$S equiv T$]]
$ #added[$display(T equiv T)$] quad ("Q-Refl") $
$ #added[$display(frac(T equiv S, S equiv T))$] quad ("Q-Symm") $
$ #added[$display(frac(S equiv U quad U equiv T, S equiv T))$] quad ("Q-Trans") $
$ #added[$display(frac(S_1 equiv T_1 quad S_2 equiv T_2, S_1 -> S_2 equiv T_1 -> T_2))$] quad ("Q-Arrow") $
$ #added[$display(frac(S_2 equiv T_2, lambda X "::" K_1.S_2 equiv lambda X "::" K_1.T_2))$] quad ("Q-Abs") $
$ #added[$display(frac(S_1 equiv T_1 quad S_2 equiv T_2, S_1 thin S_2 equiv T_1 thin T_2))$] quad ("Q-App") $
$ #added[$display(( lambda X "::" K_(11).T_(12)) thin T_2 equiv [X |-> T_2]T_(12))$] quad ("Q-AppAbs") $
#section[定型][$Gamma tack t : T$]
$ frac(x : T in Gamma, Gamma tack x : T) quad ("T-Var") $
$ frac(#added[$Gamma tack T_1 "::" *$] quad Gamma"," x : T_1 tack t_2 : T_2, Gamma tack lambda x : T_1.t_2 : T_1 -> T_2) quad ("T-Abs") $
$ frac(Gamma tack t_1 : T_(11) -> T_(12) quad Gamma tack t_2 : T_(11), Gamma tack t_1 thin t_2 : T_(12)) quad ("T-App") $
$ #added[$display(frac(Gamma tack t : S quad S equiv T quad Gamma tack T "::" *, Gamma tack t : T))$] quad ("T-Eq") $
]

该系统的表述从三个方面扩充了简单类型 λ 演算的框架。首先，我们新添一组 *kinding* 规则，规定如何将类型表达式组合为新的类型表达式。记号 $Γ ⊢ T "::" K$ 表示“在上下文 $Γ$ 中，类型 $T$ 具有 kind $K$”。注意这组 kinding 规则与原始简单类型 λ 演算的定型规则（图 9-1）十分相似。

其次，每当项中出现类型 $T$（如 `λx:T.t`），都必须检查 $T$ 是否良构。为此，在旧的 T-Abs 规则中加入新前提 $Γ ⊢ T "::" ast$。注意 $T$ 必须恰好具有 kind `*`——即必须为 proper type——因为它用于刻画项变量 $x$ 的取值范围。定型规则维持如下不变式：只要上下文中出现的所有类型都具有合法 kind，每当可以推出 $Γ ⊢ t : T$，就同样可以推出 $Γ ⊢ T "::" ast$。§30.3 将对此详加讨论。

最后，我们加入一组规则来定义类型之间的*定义等价*关系。记号 $S ≡ T$ 表示“类型 $S$ 与 $T$ 定义等价”；该关系与项层次的归约关系颇为相似。定义等价对定型的影响由新规则 T-Eq 刻画。其中的 kinding 前提（上一节讨论该规则时曾将其略去）正是为了维持上述不变式，即“可定型的项总具有合法 kind 的类型”。注意这条规则与带子类型系统中的 subsumption 规则（T-Sub）非常相似。

建立这一系统的基本元理论性质需要花些工夫，因为类型等价关系为赋予项的类型“形状”带来了很大灵活性。这部分理论的展开我们留待第 30 章。
