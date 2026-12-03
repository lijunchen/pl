#import "figures/rules.typ": added, grammar, rule-figure, section

= 第 23 章　全称类型 <tapl-23>

上一章研究了 ML 中那种简单的 let 多态。本章将在一个表达能力很强的演算——System F——的框架下，考察更为一般的多态。#footnote[本章大部分内容研究纯 System F（图 23-1）；§23.4 的例子还会用到此前学过的若干语言扩展。配套的 OCaml 实现为 `fullpoly`。（涉及序对和列表的例子需要使用 `fullomega` 检查器。）]

== 23.1　动机 <tapl-23-1>

正如 §22.7 所说，在简单类型 λ 演算中，我们可以写出无穷多个把函数连续作用两次的函数：

```
doubleNat = λf:Nat→Nat. λx:Nat. f (f x);
doubleRcd = λf:{l:Bool}→{l:Bool}. λx:{l:Bool}. f (f x);
doubleFun = λf:(Nat→Nat)→(Nat→Nat). λx:Nat→Nat. f (f x);
```

这些函数各自适用于不同类型的实参，行为却完全一致（实际上，除类型标注外，连程序文本也一模一样）。若要在同一程序中对不同类型的实参执行这一操作，就得为每个类型 $T$ 单独写出 $"double"T$ 的定义。这种复制粘贴式的编程违背了软件工程的一条基本原则：

#quote(block: true)[*抽象原则*　程序中每一项实质性功能，在源代码中都只应实现于一处。当不同的代码片段完成相似功能时，通常值得将其中变化的部分抽象出来，把它们合而为一。]

这里变化的部分恰恰是类型！因此，我们需要一种机制，能将类型从项中抽象出来，随后再用具体的类型标注实例化这个抽象项。

== 23.2　多态的种类 <tapl-23-2>

凡是允许同一段代码以多种类型使用的类型系统，统称为*多态*系统（poly 意为“多”，morph 意为“形态”）。现代语言中可见多种形式的多态（以下分类源自 Strachey，1967，以及 Cardelli 和 Wegner，1985）。

*参数多态*是本章的主题。它允许我们用变量代替实际类型，给同一段代码赋予“泛型”的类型，再按需用特定类型实例化。参数化定义具有一致性：它的所有实例行为完全相同。

参数多态最强的形式是本章展开讨论的非直谓多态，也称一等多态。实践中更常见的是 ML 风格的多态（即 let 多态）：它将多态限于 `let` 绑定（量词位于最外层），禁止函数接受多态值作为实参，由此换来一种方便自然的自动类型重建方法（第 22 章）。一等参数多态在程序设计语言中也日益流行，并构成了 ML 等语言强大模块系统的技术基础（见 Harper 和 Stone，2000）。

与之相对，*特设多态*允许同一个多态值在不同类型下表现出不同的行为。最常见的例子是*重载*，它把同一个函数符号关联到多种实现；每次应用该函数时，编译器（或运行时系统，取决于重载是在静态还是动态解析）会根据实参的类型选用恰当的实现。

函数重载的推广构成了 CLOS（Bobrow 等，1988；Kiczales 等，1991）和 Cecil（Chambers，1992；Chambers 和 Leavens，1994）等语言中*多方法分派*的基础。Castagna、Ghelli 和 Longo 的 `λ-&` 演算（1995；另见 Castagna，1997）对这一机制进行了形式化。

一种更强的特设多态称为*内涵多态*（Harper 和 Morrisett，1995；Crary、Weirich 和 Morrisett，1998），它允许在运行时对类型进行受限的计算。内涵多态是多态语言诸多高级实现技术的关键支撑，包括无标签垃圾回收、“未装箱”函数实参、多态数据编组，以及节省空间的“扁平化”数据结构。

借助 `typecase` 原语还可以构造更强的特设多态：它允许在运行时对类型信息做任意模式匹配（Abadi、Cardelli、Pierce 和 Rémy，1995；Abadi、Cardelli、Pierce 和 Plotkin，1991b；Henglein，1994；Leroy 和 Mauny，1991；Thatte，1990）。Java 的 `instanceof` 检验等语言特性可视作受限形式的 `typecase`。

第 15 章讨论的*子类型多态*借助 subsumption 规则为同一个项赋予多种类型，使我们得以选择性地“遗忘”关于该项行为的部分信息。

这些类别并非互斥：同一语言可以混合多种形式的多态。例如，Standard ML 既提供参数多态，也支持内置算术运算的简单重载，却不含子类型；Java 则包含子类型、重载和简单的特设多态（`instanceof`），但在本书写作时尚无参数多态。为 Java 添加参数多态的提案已有若干，其中最著名的是 GJ（Bracha、Odersky、Stoutamire 和 Wadler，1998）。

不加限定地单说“多态”，在不同程序设计语言社群之间颇易引起混淆。在函数式程序员（即 ML、Haskell 等语言的使用者或设计者）口中，它几乎总是指参数多态；而在面向对象程序员口中，它几乎总是指子类型多态，参数多态则另称为“泛型性”（genericity）或“泛型”（generics）。

== 23.3　System F <tapl-23-3>

本章研究的类型系统通常称为*System F*，最初由 Jean-Yves Girard（1972）在逻辑学的证明论研究中发现。稍后，计算机科学家 John Reynolds（1974）独立提出了一个表达能力基本相同的类型系统，称之为*多态 λ 演算*。该系统广泛用作多态基础研究的理论载体，也成为众多程序设计语言的设计基石。它有时还被称为*二阶 λ 演算*，因为按 Curry–Howard 对应，它恰好对应于二阶直觉主义逻辑——这种逻辑不仅允许量化个体（项），还允许量化谓词（类型）。

System F 是简单类型 λ 演算 $lambda_arrow$ 的直接扩展。在 $lambda_arrow$ 中，λ 抽象用于从项中抽象出项，应用则用于为抽象出的部分提供值。如今我们需要一种从项中抽象出类型、随后再行填入的机制，为此引入一种新的抽象，写作 `λX.t`，其参数是类型；并引入一种新的应用，写作 `t [T]`，其实参是类型表达式。前者称为*类型抽象*，后者称为*类型应用*（也称*实例化*）。

求值时，一旦类型抽象遇到类型应用，二者便构成一个可约式，情形与 $lambda_arrow$ 中相同。为此我们新增一条归约规则，与普通抽象和应用的归约规则相对应：

$ (lambda X . t_12) thin [T_2] --> [X |-> T_2] t_12 quad ("E-TappTabs") $
$ (lambda x : T_11 . t_12) thin v_2 --> [x |-> v_2] t_12 quad ("E-AppAbs") $

例如，将多态恒等函数 `id = λX. λx:X. x;` 应用于 `Nat`（写作 `id [Nat]`），所得结果是 $[X |-> "Nat"](lambda x:X. x)$，即自然数上的恒等函数 `λx:Nat.x`。

最后，还需要规定多态抽象的类型。我们用 `Nat→Nat` 之类的类型给 `λx:Nat.x` 等普通函数分类；如今要给 `id` 这样的多态函数分类，就需要另一种定义域为类型的“箭头类型”。注意，对于作为实参传入的每个类型 $T$，`id` 都会产生一个类型为 $T arrow T$ 的函数；也就是说，`id` 的结果类型取决于实际传入的类型实参。为刻画这一依赖关系，我们将 `id` 的类型记作 `∀X.X→X`。多态抽象与应用的定型规则与项层次的相应规则类似：

$ frac(Gamma"," X tack t_2 : T_2, Gamma tack lambda X . t_2 : forall X . T_2) quad ("T-TAbs") $
$ frac(Gamma tack t_1 : forall X . T_12 quad "FV"(T_2) subset.eq "dom"(Gamma), Gamma tack t_1 thin [T_2] : [X |-> T_2] T_12) quad ("T-TApp") $

注意，在关于 $t_2$ 的子推导中，上下文里加入了类型变量 $X$。我们沿用约定 5.3.4：所选变量（项变量或类型变量）的名字须与 $Gamma$ 中已绑定的所有名字不同，且 λ 绑定的类型变量可按需重命名以满足这一条件。（在 System F 的某些表述中，这一新鲜性要求作为 T-TAbs 的显式附加条件给出，而不像本书这样内置于上下文的构造规则之中。）眼下，上下文中类型变量的唯一作用就是记录作用域，并确保同一个类型变量不会被重复加入上下文：将 $x:T$ 加入 $Gamma$ 时，$T$ 的自由类型变量都须已在 $Gamma$ 中绑定；同样，T-TApp 中的类型实参 $T_2$ 也须在 $Gamma$ 下良构。#footnote[译注：原书此处正文与图 23-1 均未列出这两项作用域条件，此处依作者勘误补入。图中的 `FV` 表示自由类型变量的集合。]后续章节中，我们还会为类型变量标注各种信息，例如界（第 26 章）和 kind（第 29 章）。

#rule-figure("23-1", [多态 λ 演算（System F）], [$->$ #added[$forall$]], basis: [基于 $lambda_arrow$（图 9-1）])[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]), (added($lambda X . t$), added[类型抽象]), (added($t thin [T]$), added[类型应用]))),
  ($v$, [值：], (($lambda x : T . t$, [抽象值]), (added($lambda X . t$), added[类型抽象值]))),
  ($T$, [类型：], ((added($X$), added[类型变量]), ($T -> T$, [函数类型]), (added($forall X . T$), added[全称类型]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]), (added($Gamma, X$), added[类型变量绑定]))),
)
#section[求值][$t --> t'$]
$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad ("E-App1") $
$ frac(t_2 --> t'_2, v_1 thin t_2 --> v_1 thin t'_2) quad ("E-App2") $
$ (lambda x : T_11 . t_12) thin v_2 --> [x |-> v_2] t_12 quad ("E-AppAbs") $
$ #added[$display(frac(t_1 --> t'_1, t_1 thin [T_2] --> t'_1 thin [T_2]))$] quad ("E-TApp") $
$ #added[$(lambda X . t_12) thin [T_2] --> [X |-> T_2] t_12$] quad ("E-TappTabs") $
#section[定型][$Gamma tack t : T$]
$ frac(x : T in Gamma, Gamma tack x : T) quad ("T-Var") $
$ frac(Gamma"," x : T_1 tack t_2 : T_2, Gamma tack lambda x : T_1 . t_2 : T_1 -> T_2) quad ("T-Abs") $
$ frac(Gamma tack t_1 : T_11 -> T_12 quad Gamma tack t_2 : T_11, Gamma tack t_1 thin t_2 : T_12) quad ("T-App") $
$ #added[$display(frac(Gamma"," X tack t_2 : T_2, Gamma tack lambda X . t_2 : forall X . T_2))$] quad ("T-TAbs") $
$ #added[$display(frac(Gamma tack t_1 : forall X . T_12 quad "FV"(T_2) subset.eq "dom"(Gamma), Gamma tack t_1 thin [T_2] : [X |-> T_2] T_12))$] quad ("T-TApp") $
]

图 23-1 给出了多态 λ 演算的完整定义。与 $lambda_arrow$ 相比，图中新增了类型变量与全称类型、类型抽象及其值、类型应用、上下文中的类型变量绑定，以及相应的求值与定型规则。一如既往，此汇总仅定义纯演算，略去了记录等其他类型构造子、`Nat` 和 `Bool` 等基类型，以及 `let` 和 `fix` 等项语言扩展。这些额外构造都可以直接加入纯系统，后续示例将自由使用它们。

== 23.4　例子 <tapl-23-4>

下面来看若干多态编程的例子。先以几个短小却渐趋巧妙的例子热身，展示 System F 的部分表达能力；随后回顾使用列表、树等结构进行“普通”多态编程的基本思想。最后两小节将为布尔值、数、列表等简单代数数据类型给出有类型的 Church 编码（第 5 章曾介绍它们在无类型 λ 演算中的版本）。尽管这些编码的实用价值不大——把这些重要特性作为原语内置于高级程序设计语言，更容易编译出高效代码——但它们是理解 System F 精微之处与强大表达力的极佳练习。第 24 章还将展示多态在模块化编程与抽象数据类型领域的更多应用。

=== 热身

我们已经看到，借助类型抽象与类型应用，只需定义一个多态恒等函数，再按需实例化，便能得到任一具体的恒等函数：

```
id = λX. λx:X. x;
▶ id : ∀X. X → X
id [Nat];
▶ <fun> : Nat → Nat
id [Nat] 0;
▶ 0 : Nat
```

一个更有用的例子是将函数连续作用两次的多态函数：

```
double = λX. λf:X→X. λa:X. f (f a);
▶ double : ∀X. (X→X) → X → X
```

由于对类型 $X$ 做了抽象，只需用不同的类型实参实例化 `double`，即可得到适用于具体类型的版本：

```
doubleNat = double [Nat];
▶ doubleNat : (Nat→Nat) → Nat → Nat
doubleNatArrowNat = double [Nat→Nat];
▶ doubleNatArrowNat : ((Nat→Nat)→Nat→Nat) →
                         (Nat→Nat) → Nat → Nat
```

用类型实参实例化后，`double` 便可进一步应用于类型匹配的具体函数与实参：

```
double [Nat] (λx:Nat. succ(succ(x))) 3;
▶ 7 : Nat
```

再看一个稍巧一些的例子：多态自应用。回想在简单类型 λ 演算中，无类型项 `λx. x x` 是无法定型的（习题 9.3.2）。而在 System F 中，只要给 $x$ 赋予多态类型并作恰当实例化，这个项就变得可定型了：

```
selfApp = λx:∀X.X→X. x [∀X.X→X] x;
▶ selfApp : (∀X. X→X) → (∀X. X → X)
```

作为自应用一个（略微）更实用的例子，我们可以把多态函数 `double` 应用于自身，得到一个把函数连续作用四次的多态函数：

```
quadruple = λX. double [X→X] (double [X]);
▶ quadruple : ∀X. (X→X) → X → X
```

*23.4.1　习题〔★，↛〕*　用图 23-1 的定型规则核实上述各项确实具有给出的类型。□

=== 多态列表

现实中的多态编程大多比上面这些巧妙的例子平实得多。来看一个直截了当的例子：假设语言配有类型构造子 `List` 以及对应常用列表操作原语的一组项构造子，它们的类型如下：

```
▶ nil   : ∀X. List X
  cons  : ∀X. X → List X → List X
  isnil : ∀X. List X → Bool
  head  : ∀X. List X → X
  tail  : ∀X. List X → List X
```

§11.12 初次引入列表时，我们不得不编写“定制”的推理规则，使这些操作能应用于任意元素类型的列表。如今，我们只需给这些操作赋予多态类型，就能准确表达完全相同的约束——也就是说，列表不再需要“内置”于核心语言，而只需看作一个提供若干特定多态类型常量的库。第 13 章的 `Ref` 类型与引用单元原语，以及许多常见的数据结构和控制结构，均可如此处理。

利用这些原语，我们可以自行定义多态列表操作。例如，下面的多态 `map` 函数接受一个从 $X$ 到 $Y$ 的函数以及一个元素类型为 $X$ 的列表，返回一个元素类型为 $Y$ 的列表：

```
map = λX. λY. λf:X→Y.
        (fix (λm:(List X)→(List Y). λl:List X.
          if isnil [X] l
          then nil [Y]
          else cons [Y] (f (head [X] l)) (m (tail [X] l))));
▶ map : ∀X. ∀Y. (X→Y) → List X → List Y
l = cons [Nat] 4 (cons [Nat] 3 (cons [Nat] 2 (nil [Nat])));
▶ l : List Nat
head [Nat] (map [Nat] [Nat] (λx:Nat. succ x) l);
▶ 5 : Nat
```

*23.4.2　习题〔★，↛〕*　核实 `map` 确实具有上面所示的类型。□

*23.4.3　习题〔推荐，★★〕*　仿照 `map`，编写一个多态的列表反转函数 `reverse : ∀X. List X → List X`。这道题最好上机完成：使用 `fullomega` 检查器，并将 `fullomega` 目录下 `test.f` 的内容复制到自己输入文件的开头。（该文件定义了 `List` 构造子及相关操作，其中用到了 System $F_omega$ 强大的抽象机制，详见第 29 章与第 30 章；完成本题时不必理解它们的具体原理。）□

*23.4.4　习题〔★★，↛〕*　编写一个简单的多态排序函数 `sort : ∀X. (X→X→Bool) → (List X) → List X`，其中第一个实参用于比较类型为 $X$ 的元素。□

=== Church 编码

§5.2 展示了如何在纯无类型 λ 演算中用函数编码布尔值、数、列表等基本数据值。本节说明这些 Church 编码同样可以在 System F 中实现。读者不妨先回顾 §5.2，重温 Church 编码背后的直觉。

这些编码有两点值得关注。第一，它们能充分锤炼我们对类型抽象与类型应用的理解。第二，它们表明 System F 与纯无类型 λ 演算一样，在计算上十分丰富——纯系统本身便能表达大批数据结构与控制结构。这意味着，日后若以 System F 为核心设计一门完整的程序设计语言，我们便可以将这些特性作为原语加入（既可提高效率，又便于提供更称手的具体语法），而不致破坏核心语言的基本性质。当然，并非所有有趣的高级语言特性都如此。例如，若像第 13 章扩展 $lambda_arrow$ 那样为 System F 引入引用，就会实质性地改变系统根本的计算性质。

先来看 Church 布尔值。回想在无类型 λ 演算中，我们用如下定义的 λ 项 `tru` 和 `fls` 来表示布尔常量 `true` 和 `false`：

```
tru = λt. λf. t;
fls = λt. λf. f;
```

这两个项各取两个实参并返回其一。要为 `tru` 和 `fls` 指派公共类型，最好假设两个实参类型相同（因为调用方不知道面对的是 `tru` 还是 `fls`），但这个类型可以是任意的（因为 `tru` 和 `fls` 除了返回其中一个实参之外，无需对它们做任何操作）。由此便得到 `tru` 和 `fls` 的类型：

```
CBool = ∀X.X→X→X;
```

给上述无类型版本加上适当的类型标注，即得 System F 中的 `tru` 和 `fls`：

```
tru = λX. λt:X. λf:X. t;
▶ tru : CBool
fls = λX. λt:X. λf:X. f;
▶ fls : CBool
```

像 `not` 这样的常用布尔运算，可以通过构造一个新的布尔值来实现——它借助已有的布尔值来决定返回哪一个实参：

```
not = λb:CBool. λX. λt:X. λf:X. b [X] f t;
▶ not : CBool → CBool
```

*23.4.5　习题〔推荐，★〕*　编写一个项 `and`，它接受两个 `CBool` 类型的实参，并计算它们的合取。□

数也可以如法炮制。§5.2 引入的 Church 数将每个自然数 $n$ 编码为一个函数，它接受两个实参 $s$ 和 $z$，并将 $s$ 依次作用于 $z$ 共 $n$ 次：

```
c₀ = λs. λz. z;
c₁ = λs. λz. s z;
c₂ = λs. λz. s (s z);
c₃ = λs. λz. s (s (s z));
```

显然，实参 $z$ 的类型应当与 $s$ 的定义域相同，而 $s$ 返回的结果也应具有这一类型。由此得到 System F 中 Church 数的类型：

```
CNat = ∀X. (X→X) → X → X;
```

给无类型 Church 数加上适当的类型标注，就得到这一类型的元素：

```
c₀ = λX. λs:X→X. λz:X. z;
▶ c₀ : CNat
c₁ = λX. λs:X→X. λz:X. s z;
▶ c₁ : CNat
c₂ = λX. λs:X→X. λz:X. s (s z);
▶ c₂ : CNat
```

Church 数上有类型的后继函数可定义如下：

```
csucc = λn:CNat. λX. λs:X→X. λz:X. s (n [X] s z);
▶ csucc : CNat → CNat
```

也就是说，`csucc n` 返回 `CNat` 的一个元素：给定 $s$ 和 $z$，它先通过将 $n$ 应用于 $s$ 和 $z$ 把 $s$ 作用于 $z$ 共 $n$ 次，然后再多作用一次。其他算术运算也可以类似定义。例如，加法既可以借助后继定义，也可以更直接地写出：

```
cplus = λm:CNat. λn:CNat. m [CNat] csucc n;
▶ cplus : CNat → CNat → CNat

cplus = λm:CNat. λn:CNat. λX. λs:X→X. λz:X. m [X] s (n [X] s z);
▶ cplus : CNat → CNat → CNat
```

若语言还包含原生的数（图 8-2），便可用下面的函数将 Church 数转换为普通数，并借此检验我们在 Church 数上定义的操作确实计算了预期的算术函数：

```
cnat2nat = λm:CNat. m [Nat] (λx:Nat. succ(x)) 0;
▶ cnat2nat : CNat → Nat
cnat2nat (cplus (csucc c₀) (csucc (csucc c₀)));
▶ 3 : Nat
```

*23.4.6　习题〔推荐，★★〕*　编写一个函数 `iszro`#footnote[译注：原书此处写作 `iszero`；译本改作 `iszro` 以与 §5.2 及附录 A 解答一致，避免与 `fullpoly` 中的内置原语 `iszero` 冲突。]，当应用于 Church 数 `c₀` 时返回 `tru`，否则返回 `fls`。□

*23.4.7　习题〔★★，↛〕*　验证下面两个项具有标出的类型，并给出非形式化论证，说明它们分别实现了算术乘法与乘方运算。

```
ctimes = λm:CNat. λn:CNat. λX. λs:X→X. n [X] (m [X] s);
▶ ctimes : CNat → CNat → CNat
cexp = λm:CNat. λn:CNat. λX. n [X→X] (m [X]);
▶ cexp : CNat → CNat → CNat
```
□

*23.4.8　习题〔推荐，★★〕*　说明类型 `PairNat = ∀X. (CNat→CNat→X) → X` 可用于表示数的序对：为此编写以下函数，分别从一对数构造该类型的元素，以及访问其第一、第二个分量。

```
pairNat : CNat→CNat→PairNat;
fstNat  : PairNat→CNat;
sndNat  : PairNat→CNat;
```
□

*23.4.9　习题〔推荐，★★★〕*　利用习题 23.4.8 中定义的函数编写一个函数 `prd`#footnote[译注：原书此处写作 `pred`；译本改作 `prd` 以与 §5.2 及附录 A 解答一致，避免与 `fullpoly` 中的内置原语 `pred` 冲突。]，计算 Church 数的前驱（输入 0 时返回 0）。提示：核心思路见 §5.2 的例子。定义函数 `f : PairNat→PairNat`，将序对 $(i, j)$ 映为 $(i + 1, i)$——即丢弃实参的第二个分量，把第一个分量复制到第二个位置，再将第一个分量加一。从初始序对 $(0, 0)$ 出发将 `f` 连续应用 $n$ 次，便得到序对 $(n, n - 1)$（对 $n = 0$，第二分量仍为 0），投影其第二个分量即得 $n$ 的前驱。□

*23.4.10　习题〔★★★〕*　计算 Church 数的前驱还有另一种方法。设 `k` 代表无类型 λ 项 `λx. λy. x`，`i` 代表 `λx. x`。下面这个无类型 λ 项（取自 Barendregt，1992，该书将其归功于 J. Velmans）可以计算无类型 Church 数的前驱：

```
vpred = λn. λs. λz. n (λp. λq. q (p s)) (k z) i
```

按需添加类型抽象与类型应用，并为无类型项中的绑定变量加上适当的类型标注，从而证明该项可在 System F 中定型。附加题：解释它为何有效！□

=== 列表的编码

作为最后一个例子，我们来将数的 Church 编码推广到列表。这一构造很好地展示了纯 System F 的表达能力：上一小节中关于多态列表操作的所有编程示例，实际上都能在纯语言中表达。（为图方便，我们确实用到了 `fix` 构造来定义一般递归函数，但基本相同的构造完全可以不用它就实现；参见习题 23.4.11 和 23.4.12。）

习题 5.2.8 表明，无类型 λ 演算中列表的编码与自然数的编码十分相似。实际上，一进制表示的数就好比由虚设元素构成的列表。将这一思路推广到任意类型的元素，便得到列表的 Church 编码：一个含有元素 $x$、$y$、$z$ 的列表表示为一个函数，给定任意函数 $f$ 与初值 $v$，它计算 `f x (f y (f z v))`。按 OCaml 的术语，每个列表就由它自身的 `fold_right` 函数来表示。元素类型为 $X$ 的列表类型 `List X` 定义如下：

```
List X = ∀R. (X→R→R) → R → R;
```

在这种表示下很容易写出 `nil`：#footnote[这里的 `as` 子句有助于类型检查器以可读的形式打印 `nil` 的类型。正如 §11.4 所说，本书的类型检查器在打印类型前都会执行一步简单的缩写折叠，但这一操作还不足以自动处理 `List` 这样的“参数化缩写”。]

```
nil = λX. (λR. λc:X→R→R. λn:R. n) as List X;
▶ nil : ∀X. List X
```

`cons` 和 `isnil` 同样不难写出：

```
cons = λX. λhd:X. λtl:List X.
         (λR. λc:X→R→R. λn:R. c hd (tl [R] c n)) as List X;
▶ cons : ∀X. X → List X → List X
isnil = λX. λl:List X. l [Bool] (λhd:X. λtl:Bool. false) true;
▶ isnil : ∀X. List X → Bool
```

编写 `head` 操作则要多费些心思。第一个困难在于如何处理空列表的头。回想只要语言备有一般的不动点算子，就能用它构造任意类型的表达式。事实上，借助类型抽象，我们还能更进一步，写出一个单一而统一的函数：给定类型 $X$，它返回一个从 `Unit` 到 $X$ 的函数，后者一旦应用于 `unit` 便发散：

```
diverge = λX. λ_:Unit. fix (λx:X. x);
▶ diverge : ∀X. Unit → X
```

现在可以用 `diverge [X] unit` 充当对空列表取表头时的“结果”：

```
head = λX. λl:List X. l [X] (λhd:X. λtl:X. hd) (diverge [X] unit);
▶ head : ∀X. List X → X
```

遗憾的是，这个定义还不尽如人意：哪怕应用于非空列表，它也会一概发散。为获得正确行为，须稍作调整，使 `diverge [X]` 作为实参传给 $l$ 时还不真正接收它的 `Unit` 实参。做法是将 `unit` 实参移到外层（推迟到折叠结束后再施加），并相应调整传给 $l$ 的第一个实参的类型：

```
head = λX. λl:List X.
         (l [Unit→X] (λhd:X. λtl:Unit→X. λ_:Unit. hd) (diverge [X]))
         unit;
▶ head : ∀X. List X → X
```

也就是说，将 $l$ 应用于类型为 `X→(Unit→X)→(Unit→X)` 的函数以及类型为 `Unit→X` 的基值后，它会构造出一个类型为 `Unit→X` 的函数。当 $l$ 表示空列表时，结果就是 `diverge [X]`；当 $l$ 表示非空列表时，结果则是一个接受 `unit` 并返回 $l$ 头元素的函数。最后再将 $l$ 返回的函数应用于 `unit`，从而取出真正的头元素（运气不好便发散），于是 `head` 便具有了预期的类型。

对于 `tail` 函数，我们用缩写 `Pair X Y`（对习题 23.4.8 中 `PairNat` 类型的推广）表示第一、第二个分量类型分别为 $X$ 和 $Y$ 的序对的 Church 编码，相应的序对操作则是前述 `PairNat` 操作的直接推广：

```
Pair X Y = ∀R. (X→Y→R) → R;
▶ pair : ∀X. ∀Y. X → Y → Pair X Y
  fst  : ∀X. ∀Y. Pair X Y → X
  snd  : ∀X. ∀Y. Pair X Y → Y
```

现在 `tail` 函数就可以写作：

```
tail = λX. λl:List X.
         (fst [List X] [List X] (
           l [Pair (List X) (List X)]
             (λhd:X. λtl:Pair (List X) (List X).
                pair [List X] [List X]
                  (snd [List X] [List X] tl)
                  (cons [X] hd (snd [List X] [List X] tl)))
             (pair [List X] [List X] (nil [X]) (nil [X]))));
▶ tail : ∀X. List X → List X
```

*23.4.11　习题〔★★〕*　严格说来，本小节的例子并未完全在纯 System F 中表达，因为我们使用了 `fix` 算子来构造 `head` 应用于空列表时要“返回”的值。请另写一个版本的 `head`，多接收一个参数，在列表为空时返回该参数（而非发散）。□

*23.4.12　习题〔推荐，★★★〕*　在纯 System F 中（不使用 `fix`）编写一个函数 `insert : ∀X. (X→X→Bool) → List X → X → List X`，它接收一个比较函数、一个已排序列表和一个新元素，并将该元素插入列表的适当位置（即排在所有比它小的元素之后）。然后利用 `insert` 在纯 System F 中构造一个列表排序函数。□

== 23.5　基本性质 <tapl-23-5>

System F 的基本性质与简单类型 λ 演算十分相似。特别是，类型保持性与进展性的证明都是第 9 章对应证明的直接推广。

*23.5.1　定理〔保持性〕*　若 $Gamma tack.r t : T$ 且 $t --> t'$，则 $Gamma tack.r t' : T$。□

*证明*　留作习题〔推荐，★★★〕。□

*23.5.2　定理〔进展性〕*　若 $t$ 是良类型的闭项，则 $t$ 要么是值，要么存在某个 $t'$ 使得 $t --> t'$。□

*证明*　留作习题〔推荐，★★★〕。□

System F 也与 $lambda_arrow$ 一样具有*正规化*性质，即每个良类型程序的求值都会终止。#footnote[实际上，采用基于完全 β 归约的更宽松操作语义的 System F 表述还具有*强正规化*性质：从良类型项出发的每条归约路径都必然终止。]与上述类型安全定理不同，正规化性质相当难以证明（想想看，我们在习题 23.4.12 中甚至不借助 `fix` 就能在纯语言中写出排序函数，这一性质竟然依然成立，本身就颇为惊人）。该证明基于第 12 章所介绍方法的推广，是 Girard 博士论文的主要成果之一（1972；另见 Girard、Lafont 和 Taylor，1989）。此后，许多研究者对他的证明技术进行了剖析与改写，参见 Gallier（1990）。

*23.5.3　定理〔正规化〕*　System F 中的良类型项均可正规化。□

== 23.6　擦除、可定型性与类型重建 <tapl-23-6>

如同 §9.5 对 $lambda_arrow$ 所做的那样，我们可以定义一个*类型擦除*函数，剥去 System F 项中的所有类型标注（包括所有类型抽象与类型应用），将其映为无类型 λ 项：

```
erase(x)           = x
erase(λx:T₁. t₂)   = λx. erase(t₂)
erase(t₁ t₂)       = erase(t₁) erase(t₂)
erase(λX. t₂)      = erase(t₂)
erase(t₁ [T₂])     = erase(t₁)
```

若存在 System F 的良类型项 $t$ 使得 $"erase"(t) = m$，则称无类型 λ 演算中的项 $m$ 在 System F 中是*可定型*的。*类型重建*问题则是：给定无类型项 $m$，能否找到某个擦除后等于 $m$ 的良类型项？

System F 的类型重建曾是程序设计语言文献中悬而未决最久的问题之一：它自 20 世纪 70 年代初起一直悬而未决，直到 90 年代初才由 Wells 给出了否定解答。

*23.6.1　定理〔Wells，1994〕*　给定无类型 λ 演算的闭项 $m$，是否存在 System F 的良类型项 $t$ 使得 $"erase"(t) = m$，这一问题是不可判定的。□

在 System F 中，不仅完全类型重建不可判定，多种形式的部分类型重建也已知不可判定。例如，考虑下面这个“部分擦除”函数，它保留除类型应用实参之外的所有类型标注：

```
eraseₚ(x)           = x
eraseₚ(λx:T₁. t₂)   = λx:T₁. eraseₚ(t₂)
eraseₚ(t₁ t₂)       = eraseₚ(t₁) eraseₚ(t₂)
eraseₚ(λX. t₂)      = λX. eraseₚ(t₂)
eraseₚ(t₁ [T₂])     = eraseₚ(t₁) []
```

注意，擦除后的项中仍以空方括号标出了类型应用的位置：我们可以看出何处须出现类型应用，却不知道应当填入什么类型。

*23.6.2　原书所述命题（见译注）*　给定闭项 $s$，其中类型应用均已标出但类型实参留空。是否存在 System F 的良类型项 $t$ 使得 $"erase"_p (t) = s$？原书将该问题列为不可判定。#footnote[译注：作者在勘误中指出，原书所引 Boehm（1985，1989）的结论针对另一种部分擦除，Pfenning（1993a）讨论的也是相近变体；这些结果均不能证明这里按 $"erase"_p$ 精确表述的命题。]□

Boehm 证明，他所研究的那种部分类型重建与高阶合一同样困难，因而不可判定。有趣的是，这一否定结果直接催生了一项实用的部分类型重建技术（Pfenning，1988，1993a），其基础正是 Huet 早期关于高阶合一高效半算法的研究（Huet，1975）。这一脉络的后续改进引入了更精细的高阶约束求解算法（Dowek、Hardin、Kirchner 和 Pfenning，1996），排除了不终止或解不唯一等棘手情形。在 LEAP（Pfenning 和 Lee，1991）、Elf（Pfenning，1989）和 FX（O’Toole 和 Gifford，1989）等语言中运用相关算法的实践经验表明，它们在实际使用中表现相当良好。

部分类型重建的另一条思路源自 Perry（1990）的观察：一等存在类型（见第 24 章）可以与 ML 的 `datatype` 机制相结合；Läufer 和 Odersky 进一步发展了这一思想（Läufer，1992；Läufer 和 Odersky，1994）。本质上，数据类型的构造子与析构子可视为显式的类型标注，标明何处须将值注入不交并类型或从中投影、何处须折叠和展开递归类型，以及（引入存在类型后）何处须执行打包与解包。Rémy（1994）将这一思路推广至一等（非直谓）全称量词。Odersky 和 Läufer（1996）后来提出、并经 Garrigue 和 Rémy（1997）进一步发展的方案，则对 ML 风格的类型重建作了保守扩展：它允许程序员为函数参数显式标注类型，而这些标注（不同于可自动推断的标注）可以内嵌全称量词，从而在一定程度上弥合了 ML 与更强的非直谓系统之间的鸿沟。这一族类型重建方法的优点在于相对简洁，且能与 ML 的多态机制自然融合。

针对兼有子类型与非直谓多态的系统，Pierce 和 Turner（1998；另见 Pierce 和 Turner，1997；Hosoya 和 Pierce，1999）提出了一种务实的部分类型重建方法，称为*局部类型推断*（亦称*局部类型重建*）。近年来已有若干语言设计采用了局部类型推断，包括 GJ（Bracha、Odersky、Stoutamire 和 Wadler，1998）与 Funnel（Odersky 和 Zenger，2001），后者还引入了一种更强的形式，称为*着色局部类型推断*（Odersky、Zenger 和 Zenger，2001）。

Cardelli（1993）提出了一种更简单但行为较难预测的*贪心*类型推断算法；类似算法也用于 NuPrl（Howe，1988）和 Lego（Pollack，1990）等依赖类型论的证明检查器。其基本思路是允许程序员省略任意类型标注，由语法分析器为每处省略生成一个新鲜的合一变量 $X$。在类型检查期间，子类型检查算法可能需要检验某个类型 $S$ 是否为 $T$ 的子类型，而 $S$ 与 $T$ 中都可能含有合一变量。子类型检查照常进行，直到遇到形如 $X "<:" T$ 或 $T "<:" X$ 的子目标，此时直接将 $X$ 实例化为 $T$，以最简单的方式满足眼前的约束。然而，令 $X$ 取 $T$ 未必是最佳选择，这可能导致后续涉及 $X$ 的子类型检查失败（而若当初换一种选择，本可以成功）。不过，Cardelli 的实现以及 Pict 语言早期版本（Pierce 和 Turner，2000）中的实践经验再次表明，该算法的贪心选择几乎总是正确的；只是偶尔出错时，它的行为会让程序员颇感困惑——它报出的莫名其妙的错误，往往远离当初做出次优实例化的位置。

*23.6.3　习题〔★★★★〕*　正规化性质意味着无类型项 `omega = (λx. x x) (λy. y y)` 无法在 System F 中定型，因为 `omega` 的归约永远达不到正规形。不过，仅凭定义定型关系的规则，也可以给出一个更直接的“组合论”证明。

+ 若 System F 中的一个项是变量、抽象 $lambda x:T. t$ 或应用 $t space s$（即它*不是*类型抽象 $lambda X. t$ 或类型应用 $t [S]$），则称该项为*显露项*。证明：若 $t$（在某个上下文中）良类型且 $"erase"(t) = m$，则存在显露项 $s$，使得 $"erase"(s) = m$ 且 $s$ 良类型（上下文可能不同）。
+ 记 $lambda overline(X). t$ 为嵌套类型抽象序列 $lambda X_1. thin dots thin lambda X_n. t$ 的简写；类似地，记 $t \[overline(A)\]$ 为嵌套类型应用序列 $((t [A_1]) thin dots thin [A_(n-1)]) [A_n]$，记 $forall overline(X). T$ 为嵌套多态类型序列 $forall X_1. thin dots thin forall X_n. T$。注意，这些序列允许为空；例如，当 $overline(X)$ 是空类型变量序列时，$forall overline(X). T$ 就是 $T$。证明：若 $"erase"(t) = m$ 且 $Gamma tack.r t : T$，则存在形如 $lambda overline(X). (u \[overline(A)\])$ 的项 $s$（其中 $overline(X)$ 为类型变量序列，$overline(A)$ 为类型序列，$u$ 为显露项），使得 $"erase"(s) = m$ 且 $Gamma tack.r s : T$。
+ 证明：若 $t$ 是 $Gamma$ 下类型为 $T$ 的显露项且 $"erase"(t) = m space n$，则 $t$ 形如 $s space u$，其中 $"erase"(s) = m$、$"erase"(u) = n$，且对某个类型 $U$ 有 $Gamma tack.r s : U arrow T$ 和 $Gamma tack.r u : U$。
+ 设 $x : T in Gamma$。证明：若 $Gamma tack.r u : U$ 且 $"erase"(u) = x space x$，则或者 (a) $T = forall overline(X). X_i$（其中 $X_i in overline(X)$），或者 (b) $T = forall overline(X)_1 overline(X)_2. T_1 arrow T_2$，且存在类型序列 $overline(A)$、$overline(B)$ 和类型变量序列 $overline(Z)$，满足 $abs(overline(A)) = abs(overline(X)_1 overline(X)_2)$、$abs(overline(B)) = abs(overline(X)_1)$ 以及 $\[overline(X)_1 overline(X)_2 |-> overline(A)\] T_1 = \[overline(X)_1 |-> overline(B)\] \(forall overline(Z). T_1 arrow T_2\)$。
+ 证明：若 $"erase"(s) = lambda x. m$ 且 $Gamma tack.r s : S$，则存在 $overline(X)$、$S_1$、$S_2$，使得 $S$ 形如 $forall overline(X). S_1 arrow S_2$。
+ 定义类型 $T$ 的*最左叶子*如下：
  ```
  leftmost-leaf(X)    = X
  leftmost-leaf(S→T)  = leftmost-leaf(S)
  leftmost-leaf(∀X.S) = leftmost-leaf(S)
  ```
  证明：若 $\[overline(X)_1 overline(X)_2 |-> overline(A)\] \(forall overline(Y). T_1\) = \[overline(X)_1 |-> overline(B)\] \(forall overline(Z). \(forall overline(Y). T_1\) arrow T_2\)$，则必存在 $X_i in overline(X)_1 overline(X)_2$ 使得 $"leftmost-leaf"(T_1) = X_i$。
+ 证明 `omega` 在 System F 中不可定型。□

== 23.7　擦除与求值顺序 <tapl-23-7>

图 23-1 为 System F 给出的操作语义是*类型传递语义*：每当多态函数遇到类型实参时，该类型会实际代换进函数体。第 25 章中 System F 的 ML 实现正是如此。

对于基于 System F 的语言，在更贴近实际的解释器或编译器中，于运行时操作类型可能带来可观的开销。此外不难看出，类型标注在运行时并不起实质作用，因为运行期间不会依据类型做出任何决策：任取一个良类型程序，任意改写其中的类型标注，所得程序的行为仍完全相同。出于这些原因，许多多态语言转而采用*类型擦除语义*——在类型检查阶段结束后擦除所有类型，再对得到的*无类型*项进行解释或编译为机器码。#footnote[在某些语言中，类型转换（§15.5）等特性的存在迫使实现采用类型传递。这类语言的高性能实现通常力求在运行时只保留极少量的类型信息，例如仅向确实可能用到类型的多态函数传递类型。]

不过，完整的程序设计语言可能包含可变引用单元、异常等带副作用的特性，因此类型擦除函数的定义必须比 §23.6 的完全擦除更加精细。例如，若为 System F 添加抛出异常的原语 `error`（§14.1），则项

```
let f = (λX.error) in 0;
```

求值得到 0，因为 `λX.error` 是语法值，其体中的 `error` 永远不会被求值；而它擦除后所得的项

```
let f = error in 0;
```

求值时却会抛出异常。#footnote[这与 §22.7 中将引用与 ML 风格 let 多态结合时遇到的可靠性问题有关：那个例子中对 `let` 绑定表达式的*泛化*，正对应于这里的显式类型抽象。]这表明类型抽象*确实*起着重要的语义作用：在按值调用策略下，它会阻止求值继续深入，从而能够推迟乃至避免对含副作用原语的求值。

*23.7.1　习题〔★★〕*　将 #link(<tapl-22-7>)[§22.7] 中说明可靠性失效的例子翻译到扩展了引用（图 13-1）的 System F 中。□

我们可以引入一种适用于按值调用求值的新擦除方式来弥合这一差异，将类型抽象擦除为*项*抽象：

```
eraseᵥ(x)           = x
eraseᵥ(λx:T₁. t₂)   = λx. eraseᵥ(t₂)
eraseᵥ(t₁ t₂)       = eraseᵥ(t₁) eraseᵥ(t₂)
eraseᵥ(λX. t₂)      = λ_. eraseᵥ(t₂)
eraseᵥ(t₁ [T₂])     = eraseᵥ(t₁) dummyv
```

其中 `dummyv` 是任意选定的无类型值（如 `unit`）。#footnote[相比之下，§22.7 中为在存在副作用时恢复 ML 风格类型重建的可靠性而施加的*值限制*，确实擦除了类型抽象（泛化类型变量本质上正是擦除类型抽象的逆过程），但它通过仅在所推断的类型抽象紧邻项抽象或其他语法值构造子时才允许泛化来确保可靠性——因为这些形式同样会阻止求值。]这一新的擦除函数之所以恰当，在于它与无类型求值“可交换”，即擦除与求值可以按任意顺序执行：

*23.7.2　定理*　若 $t$ 是良类型项#footnote[译注：原书此处未显式写出良类型条件。若将类型抽象错误地应用于项实参，原项会卡住，而擦除所得的项仍能继续求值。]且 $"erase"_v (t) = u$，则要么（1）$t$ 与 $u$ 在各自的求值关系下均为正规形，要么（2）$t --> t'$ 且 $u --> u'$，并满足 $"erase"_v (t') = u'$。□

== 23.8　System F 的片段 <tapl-23-8>

System F 简洁优雅、表达力强大，在多态的理论研究中居于核心地位。然而在语言设计中，为了一项很少需要用足全部威力的特性而舍弃类型重建，有时被认为代价过高。由此催生了多种方案，旨在选取 System F 的受限片段，使类型重建问题更易于处理。

其中最流行的是 ML 的 let 多态（§22.7），有时也称为*前束多态*，因为它可以视为 System F 的一个片段：类型变量只能在不含量词的类型（*单态类型*）上取值，而带量词的类型（*多态类型*或*类型方案*）不得出现在箭头的左侧。由于 `let` 在 ML 中扮演着特殊角色，要精确陈述这一对应关系颇有些微妙，详见 Jim（1995）。

System F 另一种研究颇多的受限片段是*秩 2 多态*，由 Leivant（1983）引入，此后经多位研究者深入探讨（见 Jim，1995，1996）。将类型画成一棵树，若从树根通往任一 $forall$ 量词的路径都不会两次或更多次经过箭头的左分支，就称该类型为*秩 2* 类型。例如，`(∀X.X→X)→Nat`、`Nat→Nat` 与 `Nat→(∀X.X→X)→Nat→Nat` 都是秩 2 类型，而 `((∀X.X→X)→Nat)→Nat` 则不是。在秩 2 系统中，所有类型都限定为秩 2 类型。该系统比前束（ML）片段略强，能为更多的无类型 λ 项赋予类型。

Kfoury 和 Tiuryn（1990）证明，System F 的秩 2 片段与 ML 在类型重建上的复杂度完全相同（均为 DEXPTIME 完全）。Kfoury 和 Wells（1994）给出了秩 2 系统的首个直接类型重建算法，并证明 System F 中秩 3 及更高秩片段的类型重建不可判定。#footnote[译注：初版此处误引 1999 年论文。参见 Kfoury 和 Wells 于 1994 年发表的#link("https://doi.org/10.1145/182590.182456")[论文]。]

秩 2 限制也可施加于量词之外的其他强大类型构造子。例如，对于交类型（见 §15.7），只要排除交出现在两个或更多箭头左侧的类型，即可将其限制为秩 2（Kfoury、Mairson、Turbak 和 Wells，1999）。System F 的秩 2 片段与一阶交类型系统的秩 2 片段关系密切；实际上，Jim（1995）证明了二者能够定型的无类型项完全相同。

== 23.9　参数性 <tapl-23-9>

回顾 §23.4 中 Church 布尔类型 `CBool` 及其常量 `tru` 与 `fls` 的定义：

```
CBool = ∀X.X→X→X;
tru = λX. λt:X. λf:X. t;
▶ tru : CBool
fls = λX. λt:X. λf:X. f;
▶ fls : CBool
```

给定类型 `CBool`，只需考察其结构，便几乎能机械地写出 `tru` 和 `fls` 的定义。由于 `CBool` 以 $forall$ 开头，该类型的任意值都必然是类型抽象，因而 `tru` 和 `fls` 都必须以 `λX.` 开头。接着，`CBool` 的量词体是箭头类型 $X arrow X arrow X$，该类型的每个值都必须接收两个类型为 $X$ 的实参——也就是说，`tru` 和 `fls` 的函数体都必须以 `λt:X.λf:X.` 开头。最后，由于 `CBool` 的结果类型是 $X$，任何类型为 `CBool` 的值都必须返回一个 $X$ 类型的元素；但 $X$ 是一个类型参数，我们可能返回的该类型的值只有绑定变量 $t$ 和 $f$，我们别无他法自行获取或构造这一类型的值。换言之，`tru` 和 `fls` 本质上是类型 `CBool` 仅有的成员。严格来说，`CBool` 中还包含 `(λb:CBool.b) tru` 这样的项，但直观上显而易见，其中每一项的行为都必然等同于 `tru` 或 `fls`。

这一观察是一条强大原理——*参数性*——的直接推论，该原理形式化地刻画了多态程序行为的一致性。参数性由 Reynolds（1974，1983）提出，此后对这一原理及相关概念作进一步探讨的学者包括 Reynolds（1984）、Reynolds 和 Plotkin（1993）、Bainbridge 等（1990）、Ma（1992）、Mitchell（1986）、Mitchell 和 Meyer（1985）、Hasegawa（1991）、Pitts（1987，1989，2000）、Abadi、Cardelli、Curien 和 Plotkin（Abadi、Cardelli 和 Curien，1993；Plotkin 和 Abadi，1993；Plotkin、Abadi 和 Cardelli，1994）、Wadler（1989，2001）等。通俗的入门介绍可参见 Wadler（1989）。

== 23.10　非直谓性 <tapl-23-10>

System F 的多态常称为*非直谓*的。一般而言，如果一个定义（如集合、类型等的定义）涉及某个量词，且该量词的论域包含正在定义的这个对象本身，就称该定义是“非直谓的”。例如，在 System F 的类型 $T = forall X. X arrow X$ 中，类型变量 $X$ 的取值遍历所有类型，包括 $T$ 自身（因此我们可以将类型为 $T$ 的项在类型 $T$ 处实例化，得到一个从 $T$ 到 $T$ 的函数）。相比之下，ML 中的多态常称为*直谓*多态（或*分层*多态），因为类型变量的取值仅限于不含量词的单态类型。

“直谓”与“非直谓”这两个术语源于逻辑学。Quine（1987）对它们的历史作了清晰的概述：

#quote(block: true)[在与 Henri Poincaré 的交流中……Russell 暂且把〔罗素〕悖论归因于他所谓的恶性循环谬误。所谓“谬误”，是指用一个成员资格条件来规定一个类，而该条件直接或间接地提及了一组类，其中之一正是正在规定的那个类。例如，罗素悖论背后的成员资格条件就是非自身隶属：$x$ 不是 $x$ 的成员。悖论的根源，就在于我们让该条件中的 $x$ 除了可以取其他对象之外，还可以取这个条件所定义的那个类本身。Russell 和 Poincaré 后来将这样的成员资格条件称为*非直谓*的，并取消了它作为规定类之手段的资格。罗素悖论及其他集合论悖论就这样被化解了……

说起术语，“直谓”和“非直谓”从何而来？关于类与成员资格条件，曾有一句早已千疮百孔的老生常谈——用 Russell 的话说，就是“每个谓词都确定一个类”；而他应对这句老话破产的办法，就是把“谓词”的称号从那些不再被视为能确定类的成员资格条件身上撤回。因此，“直谓”原本并不特指分层的方法，也不专指逐层构造这一比喻；分层只是 Russell 和 Poincaré 关于哪些成员资格条件可被接受为能产生类（即“直谓”）的具体方案。但不久之后，这一具体方案反倒喧宾夺主。今天，直谓集合论就是构造性集合论，而非直谓定义则严格按上一段所述来理解，无论人们愿意承认哪些成员资格条件能够确定类。]

== 23.11　注记 <tapl-23-11>

关于 System F，可进一步阅读 Reynolds 的介绍性文章（1990）以及他的著作《程序设计语言理论》（1998b）。
