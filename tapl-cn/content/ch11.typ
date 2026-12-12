#import "figures/rules.typ": added, derivation, elided, grammar, infer, rule-figure, section

= 第 11 章　简单扩展 <tapl-11>

简单类型 λ 演算已有足够的结构，使其理论性质颇具研究价值，但它还远算不上一门真正的程序设计语言。本章将引入若干常见且在类型层面易于处理的特性，开始拉近它与常见语言之间的距离。贯穿本章的一个重要主题是*派生形式*的概念。#footnote[本章研究的系统是纯有类型 λ 演算（图 9-1）的各种扩展。配套的 OCaml 实现 `fullsimple` 包含本章的大部分扩展，其中以元组和变体分别表示序对和二元和，§11.12 的列表则只在正文中给出规则。（译注：原书说 `fullsimple` 包含本章的全部扩展。作者勘误指出列表并未实现；序对和二元和的情况见 §11.6、§11.9 的脚注。译文据此改写。）]

== 11.1　基类型 <tapl-11-1>

每种程序设计语言都提供若干*基类型*——由数、布尔值或字符等无内部结构的简单值组成的集合——以及用于操作这些值的相应原始运算。我们已详细考察过自然数和布尔值；语言设计者完全可以用同样的方法，按需加入任意多的其他基类型。

除 `Bool` 和 `Nat` 外，为了让本书其余部分的示例更加丰富多彩，我们偶尔还会用到基类型 `String`（元素如 `"hello"`）和 `Float`（元素如 `3.14159`）。

出于理论研究的需要，我们常常希望抽去特定基类型及其运算的细节，转而只假设语言配备了一个由*未解释的*（或*未知的*）基类型构成的集合 $cal(A)$，其上没有任何原始运算。只需将 $cal(A)$ 的各元素（由元变量 $A$ 遍历）纳入类型集合即可，如图 11-1 所示。我们用字母 $cal(A)$ 而非 $cal(B)$ 表示基类型，以免与表示系统中含有布尔值的符号 $bb(B)$ 混淆。$cal(A)$ 也可以理解为代表*原子类型*（atomic types）——这是基类型常用的另一个名称，因为就类型系统而言，它们没有内部结构。我们用 `A`、`B`、`C` 等作为基类型的名称。注意，与前面处理变量和类型变量时一样，我们既把 $A$ 用作具体的基类型，又把它用作遍历基类型的元变量，具体含义依上下文而定。

#rule-figure("11-1", [未解释基类型], [$-> A$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($T$, [类型：], (($dots.h$, []), ($A$, [基类型]))),
)
]

未解释的类型毫无用处吗？绝非如此。尽管无法直接为它的元素命名，我们仍可以绑定遍历该基类型元素的变量。例如，函数#footnote[从现在起，在显示求值结果时，为节省篇幅，我们将省去 λ 抽象的函数体，只写作 `<fun>`。]
```
λx:A. x;
▶ <fun> : A → A
```
是 `A` 上元素的恒等函数，无论这些元素究竟是什么。同理，
```
λx:B. x;
▶ <fun> : B → B
```
是 `B` 上的恒等函数，而
```
λf:A→A. λx:A. f(f(x));
▶ <fun> : (A→A) → A → A
```
则是将给定函数 `f` 的行为在实参 `x` 上重复两次的函数。

== 11.2　单位类型 <tapl-11-2>

图 11-2 所示的单元素类型 `Unit` 是另一种有用的基类型，在 ML 家族语言中尤为常见。与上一节未解释的基类型不同，我们以最简单的方式赋予它解释：显式引入唯一元素——项常量 `unit`（以小写 `u` 开头）——再通过一条定型规则将 `unit` 规定为 `Unit` 的元素。我们还将 `unit` 加入计算可能产生的结果值集合；事实上，`unit` 是类型为 `Unit` 的表达式求值后*唯一*可能的结果。

#rule-figure("11-2", [`Unit` 类型], [$-> "Unit"$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"unit"$, [单元常量]))),
  ($v$, [值：], (($dots.h$, []), ($"unit"$, [单元常量]))),
  ($T$, [类型：], (($dots.h$, []), ($"Unit"$, [单位类型]))),
)
#section[新增定型规则][$Gamma tack t : T$]
$ Gamma tack "unit" : "Unit" quad ("T-Unit") $
#section[新增派生形式]
$ t_1 ; t_2 quad eq.def quad (lambda x : "Unit".t_2) thin t_1 quad "其中" x in.not italic("FV")(t_2) $
]

即使在纯函数式语言里，`Unit` 也并非索然无味，#footnote[读者或许会喜欢下面这个小谜题。*11.2.1　习题〔★★★〕*　在*仅*含基类型 `Unit` 的简单类型 λ 演算中，能否构造项序列 $t_1,t_2,dots$，使对每个 $n$，项 $t_n$ 的大小至多为 $O(n)$，求值到正规形却至少需要 $O(2^n)$ 步？□]但它的主要用途还是在有副作用的语言中，例如涉及引用单元赋值的语言（第 13 章将回到这个主题）。在这类语言中，我们关心的往往是表达式的副作用而非其结果，`Unit` 正适合作这类表达式的结果类型。

`Unit` 的这一用途与 C 和 Java 等语言中 `void` 类型所扮演的角色类似。`void` 这个名字容易让人联想到空类型 `Bot`（参见 §15.4），但它的实际用法其实更接近这里的 `Unit`。

== 11.3　派生形式：顺序执行与通配符 <tapl-11-3>

在有副作用的语言中，依次求值两个或更多表达式往往很有用。*顺序执行*记号 `t₁;t₂` 的效果是先求值 $t_1$，丢弃其平凡结果，再接着求值 $t_2$。

顺序执行其实有两种形式化方式。一种是沿用其他语法形式的惯例：把 `t₁;t₂` 作为新分支加入项的语法，再添上两条求值规则和一条定型规则，刻画 `;` 的预期行为。
$ frac(t_1 --> t'_1, t_1\; t_2 --> t'_1\; t_2) quad ("E-Seq") $
$ v_1 ; t_2 --> t_2 quad ("E-SeqNext") $
$ frac(Gamma tack t_1 : "Unit" quad Gamma tack t_2 : T_2, Gamma tack t_1\; t_2 : T_2) quad ("T-Seq") $
对于良类型的顺序表达式，左侧的值 $v_1$ 只能是 `unit`。

另一种方式则是直接把 `t₁;t₂` 视为项 `(λx:Unit.t₂) t₁` 的*缩写*，其中变量 $x$ 取*新鲜*变量——即不同于 $t_2$ 中所有自由变量的变量。

从程序员的角度直观来看，顺序执行的这两种表述说的是同一回事：顺序执行的高层定型规则和求值规则都可以从将 `t₁;t₂` 缩写为 `(λx:Unit.t₂) t₁` 的定义*推导*出来。更形式化地说，无论定型还是求值，都与展开缩写这一操作“可交换”。

*11.3.1　定理〔顺序执行是派生形式〕*　用 $lambda^E$（“$E$”表示*外部语言*）记带有 `Unit` 类型、顺序执行构造以及规则 E-Seq、E-SeqNext 和 T-Seq 的简单类型 λ 演算，用 $lambda^I$（“$I$”表示*内部语言*）记仅带有 `Unit` 的简单类型 λ 演算。令 $e in lambda^E -> lambda^I$ 为从外部语言翻译到内部语言的 *elaboration* 函数，它将每处 `t₁;t₂` 替换为 `(λx:Unit.t₂) t₁`，每次均选取新鲜的 $x$。于是，对 $lambda^E$ 的每个项 $t$ 都有

- 若 $t scripts(-->)_E t'$，则 $e(t) scripts(-->)_I e(t')$；反之，若 $e(t) scripts(-->)_I u$，则存在某个外部语言项 $t'$，使得 $t scripts(-->)_E t'$ 且 $u=e(t')$。
- $Gamma scripts(tack)^E t : T$ 当且仅当 $Gamma scripts(tack)^I e(t) : T$。

其中 $E$ 和 $I$ 分别标记 $lambda^E$ 和 $lambda^I$ 的求值关系与定型关系。□

*证明*　求值和定型两条性质的两个方向均可直接对 $t$ 的结构作归纳。□

定理 11.3.1 说明了我们为何使用“派生形式”一词：它表明，顺序执行构造的定型与求值行为均可由抽象和应用这两种更基本的运算推导出来。将顺序执行等特性引入为派生形式而非完整的语言构造，好处在于可以扩展表层语法（即程序员实际编写程序所用的语言），而不给内部语言增加任何复杂度——类型安全等定理只需针对内部语言加以证明。这种分层描述语言特性的方法早在 Algol 60 报告（Naur 等，1963）中便已出现，并在许多较晚近的语言定义中广为采用，其中尤为著名的是《Standard ML 的定义》（Milner、Tofte 和 Harper，1990；Milner、Tofte、Harper 和 MacQueen，1997）。

沿用 Landin 的说法，派生形式常称为*语法糖*。把派生形式替换为其底层定义称为*脱糖*。

后续示例中还将用到另一种派生形式，即变量绑定子的“通配符”约定。我们常常需要写一个“虚设”的 λ 抽象，其参数变量在抽象体中根本用不到（例如对顺序执行脱糖后得到的项）。此时还得显式给绑定变量起名，未免繁琐；不如用写作 `_` 的*通配*绑定子代之。也就是说，我们用 `λ_:S.t` 简记 `λx:S.t`，其中 $x$ 是未在 $t$ 中出现的某个变量。

*11.3.2　习题〔★〕*　给出通配抽象的定型规则和求值规则，并证明这些规则可由上面的缩写推导出来。□

== 11.4　type ascription <tapl-11-4>

另一项后面经常用到的简单特性是 *type ascription*，即允许显式地给给定项指定某个特定类型（也就是说，在程序文本中记录一条断言，声明该项具有此类型）。我们写作 `t as T`，表示“将类型 $T$ 指定给项 $t$”。这一构造的定型规则 T-Ascribe（见图 11-3）只需验证所指定的类型 $T$ 确实是 $t$ 的类型。求值规则 E-Ascribe1 和 E-Ascribe 同样直接：先照常对 $t$ 求值，待其归约为值后便丢弃外层的 `as T`。#footnote[译注：原书只说 E-Ascribe 丢掉 type ascription，让 $t$ 照常求值；译文按图 11-3 中 E-Ascribe1 与 E-Ascribe 两条规则的实际作用改写。]

#rule-figure("11-3", [type ascription], [$-> "as"$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($t "as" T$, [type ascription]))),
)
#section[新增求值规则][$t --> t'$]
$ v_1 "as" T --> v_1 quad ("E-Ascribe") $
$ frac(t_1 --> t'_1, t_1 "as" T --> t'_1 "as" T) quad ("E-Ascribe1") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T, Gamma tack t_1 "as" T : T) quad ("T-Ascribe") $
]

Type ascription 在编程中有多种用途，常见的一种是充当文档。面对庞大的复合表达式，读者有时很难始终理清各个子表达式的类型，恰当地使用 type ascription 能让这类程序易读得多。同样，在特别复杂的表达式中，就连编写者自己也未必能清楚记住每个子表达式的类型；在其中穿插几处 type ascription，既有助于厘清思路，有时也是定位令人费解的类型错误根源的有力帮手。

Type ascription 的另一项用途是控制复杂类型的*打印*。用于检查本书示例的类型检查器，以及配套的、名称以 `full` 为前缀的 OCaml 实现，都提供了一种简单机制，可为冗长复杂的类型表达式引入缩写。（其他实现为便于阅读和修改，略去了这一缩写机制。）例如，声明
```
UU = Unit→Unit;
```
使 `UU` 成为后文中 `Unit→Unit` 的缩写；凡见 `UU`，皆理解为 `Unit→Unit`。例如可以写：
```
(λf:UU. f unit) (λx:Unit. x);
```
类型检查期间，这些缩写会按需自动展开。反过来，类型检查器也会尽可能把类型折叠回缩写。（具体而言，每当算出某个子项的类型时，检查器都会核对它是否与当前已定义的某个缩写完全匹配，若是便以该缩写代之。）通常这样就能给出合理的结果，但有时我们希望类型以不同的方式打印，原因可能是这种简单的匹配策略让类型检查器错过了折叠缩写的机会（例如，在允许置换记录类型字段的系统中，它无法识别 `{a:Bool,b:Nat}` 与 `{b:Nat,a:Bool}` 可互换），也可能是出于其他考虑。例如，在
```
λf:Unit→Unit. f;
▶ <fun> : (Unit→Unit) → UU
```
中，缩写 `UU` 在函数返回类型中得到了折叠，但在参数类型中却没有。若希望打印为 `UU→UU`，既可以修改抽象上的类型标注
```
λf:UU. f;
▶ <fun> : UU → UU
```
也可以为整个抽象加上 type ascription：
```
(λf:Unit→Unit. f) as UU→UU;
▶ <fun> : UU → UU
```
类型检查器处理 `t as T` 时，在核验 $t$ 具有类型 $T$ 的过程中会展开 $T$ 中的所有缩写，但随后会将原样写下的 $T$ 作为整个 type ascription 表达式的类型返回。用 type ascription 控制类型的打印，在一定程度上是本书实现方式的特色。在完整的程序设计语言中，缩写和类型打印机制或者没有必要（例如 Java，按其设计构造，所有类型本就都以简短名称表示，参见第 19 章），或者与语言结合得更加紧密（例如 OCaml，参见 Rémy 和 Vouillon，1998；Vouillon，2000）。

Type ascription 的最后一项用途是充当抽象机制，§15.5 将对此详加讨论。在同一个项 $t$ 可以具有多种类型的系统中（例如带有子类型的系统），可以告诉类型检查器将 $t$ 视为只具有一个更小的类型集合，借此“隐藏”它原有的部分类型。§15.5 还将讨论 type ascription 与类型转换的关系。

*11.4.1　习题〔推荐，★★〕*　（1）说明如何将 type ascription 表述为派生形式，并证明本节给出的“正式”定型规则与求值规则在适当意义下对应于你的定义。（2）假设用一条“急切”的规则 `t₁ as T → t₁`（E-AscribeEager）替代 E-Ascribe 和 E-Ascribe1，一遇到 type ascription 就立即将其丢弃。此时还能把它视为派生形式吗？□

== 11.5　let 绑定 <tapl-11-5>

编写复杂表达式时，给其中某些子表达式命名既能避免重复，又能提高可读性。大多数语言都提供一种或多种命名方式。例如在 ML 中，写作 `let x=t₁ in t₂`，意为“先求值表达式 $t_1$，并在求值 $t_2$ 期间将名称 $x$ 绑定到所得的值”。

#rule-figure("11-4", [`let` 绑定], [$-> "let"$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"let" x = t "in" t$, [let 绑定]))),
)
#section[新增求值规则][$t --> t'$]
$ "let" x = v_1 "in" t_2 --> [x |-> v_1] t_2 quad ("E-LetV") $
$ frac(t_1 --> t'_1, "let" x = t_1 "in" t_2 --> "let" x = t'_1 "in" t_2) quad ("E-Let") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T_1 quad Gamma"," x : T_1 tack t_2 : T_2, Gamma tack "let" x = t_1 "in" t_2 : T_2) quad ("T-Let") $
]

图 11-4 给出的 `let` 绑定子沿用 ML 的做法，采用按值调用的求值顺序：必须先将 `let` 绑定的项完全求值，才能开始对 `let` 主体求值。定型规则 T-Let 表明，要计算 `let` 表达式的类型，先求出所绑定项的类型，以带有该类型的绑定扩充上下文，再在扩充后的上下文中计算主体的类型，所得结果即为整个 `let` 表达式的类型。

*11.5.1　习题〔推荐，★★★〕*　本书网站上的 `letexercise` 类型检查器是 `let` 表达式的不完整实现：它提供了基本的语法分析和打印函数，但 `eval1` 和 `typeof` 中缺少 `TmLet` 分支（原有位置上是匹配一切、并以断言失败令程序崩溃的占位分支）。请补全这个实现。□

`let` 也能定义为派生形式吗？正如 Landin 所表明的，答案是肯定的，不过细节比顺序执行和 type ascription 更为微妙。粗看起来，用抽象和应用组合出 `let` 绑定的效果显而易见：
```
let x=t₁ in t₂ ≝ (λx:T₁.t₂) t₁
```
但请注意，缩写右端出现了左端所没有的类型标注 $T_1$。倘若设想编译器在语法分析阶段就对派生形式脱糖，我们就要问：语法分析器从何得知，应当为脱糖后内部语言项中的 λ 生成类型标注 $T_1$？

答案自然是：这一信息来自类型检查器！只需计算 $t_1$ 的类型，就能得知所需的类型标注。更形式化地说，这意味着 `let` 构造是一种与此前所见略有不同的派生形式：不应将其视为项上的脱糖变换，而应视为*定型推导*上的变换（或者说，对经类型检查器以其分析结果装饰后的项所作的变换），把涉及 `let` 的推导
#derivation(
  infer($Gamma tack "let" x = t_1 "in" t_2 : T_2$, name: [T-Let],
    elided($Gamma tack t_1 : T_1$), elided($Gamma, x : T_1 tack t_2 : T_2$))
)
映射为使用抽象和应用的推导：
#derivation(
  infer($Gamma tack (lambda x : T_1 . t_2) thin t_1 : T_2$, name: [T-App],
    infer($Gamma tack lambda x : T_1 . t_2 : T_1 -> T_2$, name: [T-Abs], elided($Gamma, x : T_1 tack t_2 : T_2$)),
    elided($Gamma tack t_1 : T_1$))
)
因此，`let` 的“派生程度”比先前的派生形式略低：它的求值行为可以通过脱糖导出，但定型行为必须内建于内部语言之中。

第 22 章还将看到不把 `let` 当作派生形式的另一个原因：在带有 Hindley–Milner 多态（即基于合一的多态）的语言中，类型检查器会对 `let` 构造作特殊处理，利用它来*泛化*多态定义，从而获得普通 λ 抽象和应用无法模拟的定型。

*11.5.2　习题〔★★〕*　将 `let` 定义为派生形式的另一种思路是通过立即“执行”它来脱糖，即把 `let x=t₁ in t₂` 视为代换后的主体 `[x ↦ t₁]t₂` 的缩写。这是个好主意吗？□

== 11.6　序对 <tapl-11-6>

大多数程序设计语言都提供多种构造复合数据结构的方式。其中最简单的是由值构成的*序对*，更一般地则是*元组*。本节先讨论序对，§11.7 和 §11.8 再讨论更一般的元组与带标签记录。#footnote[由于元组本身更一般，`fullsimple` 实现实际上并未提供此处所述的专门配对语法。]

序对的形式化几乎简单得不值一提——读到这里，读者直接看懂图 11-5 中的规则，大概和读完一段传达同样信息的文字一样轻松。不过，为了突出其中的共同模式，我们还是简要过一遍定义的各个部分。

#rule-figure("11-5", [序对], [$-> times$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), (${t, t}$, [序对]), ($t.1$, [第一投影]), ($t.2$, [第二投影]))),
  ($v$, [值：], (($dots.h$, []), (${v, v}$, [序对值]))),
  ($T$, [类型：], (($dots.h$, []), ($T_1 times T_2$, [积类型]))),
)
#section[新增求值规则][$t --> t'$]
$ {v_1, v_2}.1 --> v_1 quad ("E-PairBeta1") $
$ {v_1, v_2}.2 --> v_2 quad ("E-PairBeta2") $
$ frac(t_1 --> t'_1, t_(1).1 --> t'_(1).1) quad ("E-Proj1") $
$ frac(t_1 --> t'_1, t_(1).2 --> t'_(1).2) quad ("E-Proj2") $
$ frac(t_1 --> t'_1, {t_1, t_2} --> {t'_1, t_2}) quad ("E-Pair1") $
$ frac(t_2 --> t'_2, {v_1, t_2} --> {v_1, t'_2}) quad ("E-Pair2") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T_1 quad Gamma tack t_2 : T_2, Gamma tack {t_1, t_2} : T_1 times T_2) quad ("T-Pair") $
$ frac(Gamma tack t_1 : T_11 times T_12, Gamma tack t_(1).1 : T_11) quad ("T-Proj1") $
$ frac(Gamma tack t_1 : T_11 times T_12, Gamma tack t_(1).2 : T_12) quad ("T-Proj2") $
]

给简单类型 λ 演算加入序对，需要引入两种新的项形式——配对 `{t₁,t₂}`，以及投影（`t.1` 和 `t.2` 分别取 $t$ 的第一和第二投影）——以及一个新的类型构造子 $T_1 times T_2$，称为 $T_1$ 和 $T_2$ 的*积*（有时亦称*笛卡尔积*）。序对使用花括号#footnote[用花括号表示序对和元组略有遗憾，因为它容易让人联想到数学中的集合记号。无论是在 ML 等主流语言还是在研究文献中，更常见的做法都是用圆括号括起序对和元组，也有人使用方括号或尖括号。]来表示，是为了突出它与 §11.8 中记录的联系。

求值方面需要几条新规则，用来规定配对和投影的行为。E-PairBeta1 和 E-PairBeta2 规定，当完全求值的序对遇到第一或第二投影时，结果为相应分量。若被投影的项尚未完全求值，E-Proj1 和 E-Proj2 允许在投影下继续归约。E-Pair1 和 E-Pair2 则对序对的各个部分求值：先求左部，待左部归约为值后再求右部。

这些规则对元变量 $v$ 和 $t$ 的使用方式决定了求值次序，强制序对按从左到右的策略求值。例如，复合项 `{pred 4, if true then false else false}.1`（只能）按如下步骤求值：
```
{pred 4, if true then false else false}.1
→ {3, if true then false else false}.1
→ {3, false}.1
→ 3
```
值的定义还需增补一条，规定 `{v₁,v₂}` 为值。序对值的分量自身也须是值，这就保证了将序对作为实参传给函数时，会在函数体开始执行前将其完全求值。例如：
```
(λx:Nat×Nat. x.2) {pred 4, pred 5}
→ (λx:Nat×Nat. x.2) {3, pred 5}
→ (λx:Nat×Nat. x.2) {3,4}
→ {3,4}.2
→ 4
```
序对与投影的定型规则十分直接。引入规则 T-Pair 指出，若 $t_1$ 具有类型 $T_1$ 且 $t_2$ 具有类型 $T_2$，则 `{t₁,t₂}` 具有类型 $T_1 times T_2$。反过来，消去规则 T-Proj1 和 T-Proj2 表明，若 $t_1$ 具有积类型 $T_11 times T_12$（也就是说，它会求值为一个序对），则该序对两个投影的类型分别为 $T_11$ 和 $T_12$。

== 11.7　元组 <tapl-11-7>

将上一节的二元积推广到 $n$ 元积——通常称为*元组*——十分容易。例如 `{1,2,true}` 是一个包含两个数和一个布尔值的三元组，其类型写作 `{Nat,Nat,Bool}`。

这一推广唯一的代价在于，形式化时必须引入能统一描述任意元数结构的记号；这类记号总有些棘手，因为严谨与易读之间难免存在张力。我们用 $\{t_i^(i in 1..n)\}$（在后文图示中也展开写作 `{t₁,…,tₙ}`）表示由 $t_1$ 至 $t_n$ 构成的 $n$ 元组，用 $\{T_i^(i in 1..n)\}$ 表示其类型。注意这里允许 $n=0$，此时范围 $1..n$ 为空，$\{t_i^(i in 1..n)\}$ 即空元组 `{}`。此外还要注意裸值 `5` 与单元素元组 `{5}` 的区别：对后者唯一合法的操作是投影其第一分量。

#rule-figure("11-6", [元组], [$-> {}$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), (${t_i^(i in 1..n)}$, [元组]), ($t.i$, [投影]))),
  ($v$, [值：], (($dots.h$, []), (${v_i^(i in 1..n)}$, [元组值]))),
  ($T$, [类型：], (($dots.h$, []), (${T_i^(i in 1..n)}$, [元组类型]))),
)
#section[新增求值规则][$t --> t'$]
$ {v_i^(i in 1..n)}.j --> v_j quad ("E-ProjTuple") $
$ frac(t_1 --> t'_1, t_1.i --> t'_1.i) quad ("E-Proj") $
$ frac(t_j --> t'_j, {v_i^(i in 1..j-1), t_j, t_k^(k in j+1..n)} --> {v_i^(i in 1..j-1), t'_j, t_k^(k in j+1..n)}) quad ("E-Tuple") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac("对每个" i quad Gamma tack t_i : T_i, Gamma tack {t_i^(i in 1..n)} : {T_i^(i in 1..n)}) quad ("T-Tuple") $
$ frac(Gamma tack t_1 : {T_i^(i in 1..n)}, Gamma tack t_1.j : T_j) quad ("T-Proj") $
]

图 11-6 给出元组的形式化定义。它与积的定义（图 11-5）类似，只是每条配对规则都推广到了 $n$ 元情形，而各对分别处理第一、第二投影的规则也均合并为适用于元组任意投影的单条规则。唯一值得特别一提的是 E-Tuple，它合并并推广了图 11-5 中的 E-Pair1 和 E-Pair2。其含义是：若元组中字段 $j$ 左侧的所有字段都已归约为值，则可将第 $j$ 个字段求值一步，从 $t_j$ 变为 $t'_j$。同样，元变量的选用强制规定了从左到右的求值策略。

== 11.8　记录 <tapl-11-8>

从 $n$ 元组推广到带标签记录同样直接：只需给每个字段 $t_i$ 附上一个从预先规定的集合 $cal(L)$ 中取出的*标签* $l_i$。例如，`{x=5}` 和 `{partno=5524,cost=30.27}` 都是记录值，类型分别为 `{x:Nat}` 和 `{partno:Nat,cost:Float}`。我们要求同一个记录项或记录类型中的所有标签互不相同。

#rule-figure("11-7", [记录], [$-> {}$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), (${l_i = t_i^(i in 1..n)}$, [记录]), ($t.l$, [投影]))),
  ($v$, [值：], (($dots.h$, []), (${l_i = v_i^(i in 1..n)}$, [记录值]))),
  ($T$, [类型：], (($dots.h$, []), (${l_i : T_i^(i in 1..n)}$, [记录类型]))),
)
#section[新增求值规则][$t --> t'$]
$ {l_i = v_i^(i in 1..n)}.l_j --> v_j quad ("E-ProjRcd") $
$ frac(t_1 --> t'_1, t_1.l --> t'_1.l) quad ("E-Proj") $
$ frac(t_j --> t'_j, {l_i = v_i^(i in 1..j-1), l_j = t_j, l_k = t_k^(k in j+1..n)} --> {l_i = v_i^(i in 1..j-1), l_j = t'_j, l_k = t_k^(k in j+1..n)}) quad ("E-Rcd") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac("对每个" i quad Gamma tack t_i : T_i, Gamma tack {l_i = t_i^(i in 1..n)} : {l_i : T_i^(i in 1..n)}) quad ("T-Rcd") $
$ frac(Gamma tack t_1 : {l_i : T_i^(i in 1..n)}, Gamma tack t_1.l_j : T_j) quad ("T-Proj") $
]

图 11-7 给出了记录的规则。唯一值得一提的是 E-ProjRcd，因为它依赖了一项稍欠形式化的约定。这条规则应当理解为：若 `{l₁=v₁,…,lₙ=vₙ}` 是一个记录，$l_j$ 是其第 $j$ 个字段的标签，则 `{l₁=v₁,…,lₙ=vₙ}.lⱼ` 一步求值为第 $j$ 个值 $v_j$。将规则改写得更显式可以消除这一约定（以及 E-ProjTuple 中所用的类似约定），但在可读性上的代价会相当高。

*11.8.1　习题〔★，↛〕*　将 E-ProjRcd 写得更显式，以资比较。□

注意，元组与记录这两个定义左上角的特性列表都用了同一个“特性符号” `{}`。实际上，只要允许标签集合同时包含字母标识符和自然数，就能把元组作为记录的特例：当记录第 $i$ 个字段的标签恰为 $i$ 时，省去该标签即可。例如，我们可以把 `{Bool,Nat,Bool}` 视为 `{1:Bool,2:Nat,3:Bool}` 的缩写。（这一约定实际上容许混用命名字段和位置字段，比如用 `{a:Bool,Nat,c:Bool}` 简写 `{a:Bool,2:Nat,c:Bool}`，不过这在实践中大概用处不大。）事实上，许多语言在记号上区分元组与记录，是出于一个更实际的原因：编译器对它们的实现方式不同。

程序设计语言处理记录字段次序的方式各不相同。在许多语言中，记录值和记录类型的字段次序都不影响含义——也就是说，项 `{partno=5524,cost=30.27}` 和 `{cost=30.27,partno=5524}` 含义相同且类型相同，其类型既可写作 `{partno:Nat,cost:Float}`，也可写作 `{cost:Float,partno:Nat}`。我们的表述采用了另一种做法：`{partno=5524,cost=30.27}` 与 `{cost=30.27,partno=5524}` 是*不同*的记录值，类型分别为 `{partno:Nat,cost:Float}` 和 `{cost:Float,partno:Nat}`。第 15 章将采取更宽松的次序观，引入子类型关系，使 `{partno:Nat,cost:Float}` 和 `{cost:Float,partno:Nat}` *等价*（互为对方的子类型），从而一种类型的项可以用在期待另一种类型的任意上下文中。（有子类型时，有序记录与无序记录之间的选择对性能有重要影响，详见 §15.6。不过一旦决定使用无序记录，究竟是从一开始就把记录视为无序，还是将字段原初地视为有序、再给出规则允许忽略次序，纯属风格偏好。这里采用后一种做法，便于同时讨论两种变体。）

*11.8.2　习题〔★★★〕*　在我们对记录的表述中，投影操作一次只提取一个字段。许多高级语言另行提供了*模式匹配*语法，可一次提取全部字段，使某些程序写得简洁得多。模式通常还可以嵌套，便于从复杂的嵌套数据结构中轻松提取各部分。

为带记录的无类型 λ 演算增添一种简单的模式匹配，只需引入新的语法类别*模式*，并在项的语法中增加一种情形（即模式匹配构造本身），见图 11-8。

#rule-figure("11-8", [（无类型）记录模式], [$-> {} "let" #added[$p$]$（无类型）], basis: [扩展图 11-7 和图 11-4])[
#section[新增语法形式]
#grammar(
  (added($p$), [模式：], ((added($x$), [变量模式]), (added(${l_i = p_i^(i in 1..n)}$), [记录模式]))),
  ($t$, [项：], (($dots.h$, []), ($"let" #added[$p$] = t "in" t$, [#added[模式]绑定]))),
)
#section[匹配规则]
$ #added[$italic("match")(x, v) = [x |-> v]$] quad ("M-Var") $
$ #added[$display(frac("对每个" i quad italic("match")(p_i, v_i) = sigma_i, italic("match")({l_i = p_i^(i in 1..n)}, {l_i = v_i^(i in 1..n)}) = sigma_1 compose dots.c compose sigma_n))$] quad ("M-Rcd") $
#section[新增求值规则][$t --> t'$]
$ "let" #added[$p$] = v_1 "in" t_2 --> #added[$italic("match")(p, v_1)$] thin t_2 quad ("E-LetV") $
$ frac(t_1 --> t'_1, "let" #added[$p$] = t_1 "in" t_2 --> "let" #added[$p$] = t'_1 "in" t_2) quad ("E-Let") $
]

模式匹配的计算规则推广了图 11-4 中的 `let` 绑定规则。它依赖一个辅助“匹配”函数：给定模式 $p$ 和值 $v$，该函数要么失败（表示 $v$ 不匹配 $p$），要么返回一个代换，将 $p$ 中出现的变量映到 $v$ 的相应部分。例如，`match({x,y},{5,true})` 返回代换 `[x ↦ 5,y ↦ true]`，`match(x,{5,true})` 返回 `[x ↦ {5,true}]`，而 `match({x},{5,true})` 失败。E-LetV 使用 `match` 为 $p$ 中的变量算出恰当的代换。

`match` 函数本身由另一组推理规则定义。规则 M-Var 规定，变量模式总是成功，并返回将该变量映到整个被匹配值的代换。规则 M-Rcd 规定，要将记录模式 `{l₁=p₁,…,lₙ=pₙ}` 与（相同长度、相同标签的）记录值 `{l₁=v₁,…,lₙ=vₙ}` 匹配，只需分别将每个子模式 $p_i$ 与对应的值 $v_i$ 匹配得到代换 $sigma_i$，再复合所有这些代换即得最终结果。（我们要求同一变量在模式中至多出现一次，因此这里代换的复合就是它们的并。）

说明如何为这个系统添加类型。

+ 为新构造给出定型规则，即*模式定型*规则以及引入模式的 `let` 定型规则（如有需要，可以酌情修改语法）。
+ 为整个演算勾勒类型保持性与进展性的证明轮廓。（无需写出完整证明，只需按正确顺序陈述所需的各条引理。）□

== 11.9　和类型 <tapl-11-9>

许多程序需要处理*异构*的值集合。例如，二叉树的节点既可能是叶子，也可能是带两个子节点的内部节点；类似地，列表单元既可能是 `nil`，也可能是携带表头和表尾的 `cons` 单元；#footnote[这些例子与变体类型在实际中的大多数用途一样，还涉及*递归类型*——列表的表尾本身又是列表，等等。第 20 章将回到递归类型。]编译器中抽象语法树的节点则可能代表变量、抽象、应用等。支持这类编程方式的类型论机制称为*变体类型*。

在 §11.10 全面引入变体之前，我们先考察更简单的*二元和类型*。和类型描述从恰好两个给定类型中取出的值的集合。例如，假设用类型
```
PhysicalAddr = {firstlast:String, addr:String};
VirtualAddr = {name:String, email:String};
```
表示不同种类的通讯录记录。若想统一操作这两类记录（例如构造同时包含两类记录的列表），可以引入和类型#footnote[`fullsimple` 实现实际上并未单独支持这里讨论的二元和构造，只提供了下节所述的更一般的变体。]
```
Addr = PhysicalAddr + VirtualAddr;
```
它的每个元素要么是 `PhysicalAddr`，要么是 `VirtualAddr`。

我们通过给分量类型 `PhysicalAddr` 和 `VirtualAddr` 的元素加上标签来构造该类型的元素。例如，若 `pa` 是 `PhysicalAddr`，则 `inl pa` 就是一个 `Addr`。（标签名 `inl` 和 `inr` 源于将它们看作如下函数的想法：
```
inl : PhysicalAddr → PhysicalAddr+VirtualAddr
inr : VirtualAddr  → PhysicalAddr+VirtualAddr
```
它们把 `PhysicalAddr` 或 `VirtualAddr` 的元素分别“注入”和类型 `Addr` 的左、右分量。不过请注意，在我们的表述中，它们并不作为函数处理。）

一般而言，类型 $T_1 + T_2$ 的元素由两部分组成：贴有记号 `inl` 的 $T_1$ 元素，以及贴有记号 `inr` 的 $T_2$ 元素。

为了使用和类型的元素，我们引入 `case` 构造，借以区分给定值来自和的左支还是右支。例如，从 `Addr` 中提取姓名可以写成：
```
getName = λa:Addr.
  case a of
    inl x ⇒ x.firstlast
  | inr y ⇒ y.name;
```
当参数 `a` 是贴有 `inl` 的 `PhysicalAddr` 时，`case` 表达式会选择第一支，将变量 `x` 绑定到该 `PhysicalAddr`，随后第一支的主体从 `x` 中取出 `firstlast` 字段并返回。类似地，若 `a` 是贴有 `inr` 的 `VirtualAddr` 值，便会选择第二支并返回该 `VirtualAddr` 的 `name` 字段。因此，整个 `getName` 函数的类型是 `Addr→String`。

#rule-figure("11-9", [和类型], [$-> +$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"inl" t$, [加标签（左）]), ($"inr" t$, [加标签（右）]), ($"case" t "of" "inl" x => t | "inr" x => t$, [分情形]))),
  ($v$, [值：], (($dots.h$, []), ($"inl" v$, [带标签的值（左）]), ($"inr" v$, [带标签的值（右）]))),
  ($T$, [类型：], (($dots.h$, []), ($T + T$, [和类型]))),
)
#section[新增求值规则][$t --> t'$]
$ "case" ("inl" v_0) "of" "inl" x_1 => t_1 | "inr" x_2 => t_2 --> [x_1 |-> v_0] t_1 quad ("E-CaseInl") $
$ "case" ("inr" v_0) "of" "inl" x_1 => t_1 | "inr" x_2 => t_2 --> [x_2 |-> v_0] t_2 quad ("E-CaseInr") $
$ frac(t_0 --> t'_0, "case" t_0 "of" "inl" x_1 => t_1 | "inr" x_2 => t_2 --> "case" t'_0 "of" "inl" x_1 => t_1 | "inr" x_2 => t_2) quad ("E-Case") $
$ frac(t_1 --> t'_1, "inl" t_1 --> "inl" t'_1) quad ("E-Inl") $
$ frac(t_1 --> t'_1, "inr" t_1 --> "inr" t'_1) quad ("E-Inr") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T_1, Gamma tack "inl" t_1 : T_1 + T_2) quad ("T-Inl") $
$ frac(Gamma tack t_1 : T_2, Gamma tack "inr" t_1 : T_1 + T_2) quad ("T-Inr") $
$ frac(Gamma tack t_0 : T_1 + T_2 quad Gamma"," x_1 : T_1 tack t_1 : T quad Gamma"," x_2 : T_2 tack t_2 : T, Gamma tack "case" t_0 "of" "inl" x_1 => t_1 | "inr" x_2 => t_2 : T) quad ("T-Case") $
]

图 11-9 将上述直观想法形式化。我们在项的语法中加入左、右注入和 `case` 构造，在类型中加入和构造子。求值方面，为 `case` 构造加入两条“β 归约”规则，分别处理其第一个子项已归约为贴有 `inl` 或 `inr` 标签的值 $v_0$ 的情形；两种情形都选择相应的分支主体，并用 $v_0$ 代换绑定变量。其余求值规则则在 `case` 的第一个子项以及 `inl`、`inr` 标签之下执行求值。

加标签的定型规则十分直接：要证明 `inl t₁` 具有和类型 $T_1 + T_2$，只需证明 $t_1$ 属于左加项 $T_1$；`inr` 同理。对于 `case` 构造，先检查第一个子项具有和类型 $T_1 + T_2$，然后分别在假设绑定变量 $x_1$ 和 $x_2$ 具有类型 $T_1$ 和 $T_2$ 的条件下，检查两个分支主体 $t_1$ 和 $t_2$ 具有同一结果类型 $T$；整个 `case` 的结果类型即为 $T$。沿用前面各定义的约定，图 11-9 未显式说明变量 $x_1$ 和 $x_2$ 的作用域分别是两个分支主体 $t_1$ 和 $t_2$，但这一点可以从定型规则 T-Case 扩充上下文的方式中直接读出。

*11.9.1　习题〔★★〕*　注意 `case` 的定型规则与图 8-1 中 `if` 规则的相似之处：可以把 `if` 看作不向分支传递任何信息的退化版 `case`。请用和类型与 `Unit` 将 `true`、`false` 和 `if` 定义为派生形式，以形式化这一直觉。□

=== 和类型与类型唯一性

纯 $lambda_arrow$ 演算定型关系的大多数性质（参见 §9.3）都能推广到带和类型的系统中，唯有一项重要性质不再成立，即类型唯一性定理（9.3.3）。困难出在标签构造 `inl` 和 `inr` 上。例如定型规则 T-Inl 指出，一旦证明 $t_1$ 属于 $T_1$，对*任意*类型 $T_2$，都能推出 `inl t₁` 属于 $T_1 + T_2$。于是可以同时推出 `inl 5 : Nat+Nat` 和 `inl 5 : Nat+Bool`（以及无穷多个其他类型）。类型唯一性的失效意味着，我们不能再像此前各项特性那样，单靠“自下而上地读规则”来构造类型检查算法。此时我们有几种选择：

+ 可以把类型检查算法设计得更复杂，让它设法“猜测” $T_2$ 的取值。具体而言，先在此处将 $T_2$ 留作未定，随后再设法找出它原本应取的类型。第 22 章讨论类型重建时将详述这类技术。
+ 可以细化类型语言，使 $T_2$ 的所有可能取值能够以某种方式统一表示。第 15 章讨论子类型时将考察这一选项。
+ 可以要求程序员给出显式标注，指明所指的类型 $T_2$。这一方案最为简单，而且在实践中并不像初看那样不切实际——因为在完整的语言设计中，这类显式标注往往可以“搭载”于其他语言构造之上，几乎隐而不显（下一节再回到这一点）。目前我们采用此法。

#rule-figure("11-10", [和类型（类型唯一）], [$-> +$], basis: [扩展 $lambda_arrow$（图 11-9）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"inl" t #added[$"as" T$]$, [加标签（左）]), ($"inr" t #added[$"as" T$]$, [加标签（右）]))),
  ($v$, [值：], (($dots.h$, []), ($"inl" v #added[$"as" T$]$, [带标签的值（左）]), ($"inr" v #added[$"as" T$]$, [带标签的值（右）]))),
)
#section[新增求值规则][$t --> t'$]
$ "case" ("inl" v_0 #added[$"as" T_0$]) "of" "inl" x_1 => t_1 | "inr" x_2 => t_2 --> [x_1 |-> v_0] t_1 quad ("E-CaseInl") $
$ "case" ("inr" v_0 #added[$"as" T_0$]) "of" "inl" x_1 => t_1 | "inr" x_2 => t_2 --> [x_2 |-> v_0] t_2 quad ("E-CaseInr") $
$ frac(t_1 --> t'_1, "inl" t_1 #added[$"as" T_2$] --> "inl" t'_1 #added[$"as" T_2$]) quad ("E-Inl") $
$ frac(t_1 --> t'_1, "inr" t_1 #added[$"as" T_2$] --> "inr" t'_1 #added[$"as" T_2$]) quad ("E-Inr") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T_1, Gamma tack "inl" t_1 #added[$"as" T_1 + T_2$] : T_1 + T_2) quad ("T-Inl") $
$ frac(Gamma tack t_1 : T_2, Gamma tack "inr" t_1 #added[$"as" T_1 + T_2$] : T_1 + T_2) quad ("T-Inr") $
]

图 11-10 给出了相对图 11-9 所需的扩展。#footnote[译注：原书图 11-10 右上角作“Extends $lambda_arrow$ (11-9)”，实际上图 11-9 为带和类型的扩展（$-> +$），而非纯 $lambda_arrow$（图 9-1）。]我们不再只写 `inl t` 或 `inr t`，而是写 `inl t as T` 或 `inr t as T`，以 $T$ 指明希望被注入元素所属的整个和类型。定型规则 T-Inl 和 T-Inr 在检查被注入项确实属于和的相应分支后，便以声明的和类型作为注入的类型。（为避免在规则中反复写 $T_1 + T_2$，语法规则允许任意类型 $T$ 作为注入上的标注；定型规则会确保，只要注入是良类型的，其标注就必定是和类型。）类型标注的语法有意呼应 §11.4 的 type ascription：实际上，这些标注可以视为语法上强制要求的 type ascription。

== 11.10　变体 <tapl-11-10>

正如积可以推广到带标签的记录，二元和也可以推广到带标签的*变体*。我们用 `<l₁:T₁,l₂:T₂>` 代替 $T_1 + T_2$，其中 $l_1$ 和 $l_2$ 是变体标签；用 `<l₁=t> as <l₁:T₁,l₂:T₂>` 代替 `inl t as T₁+T₂`；`case` 分支也不再以 `inl` 和 `inr` 标记，而是改用对应和类型的标签。经过这些推广，上一节的地址示例变为：
```
Addr = <physical:PhysicalAddr, virtual:VirtualAddr>;
a = <physical=pa> as Addr;
▶ a : Addr
getName = λa:Addr.
  case a of
    <physical=x> ⇒ x.firstlast
  | <virtual=y> ⇒ y.name;
▶ getName : Addr → String
```
变体的形式定义见图 11-11。注意，与 §11.8 中的记录一样，这里变体类型中标签的次序是有意义的。

#rule-figure("11-11", [变体], [$-> chevron.l chevron.r$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($chevron.l l = t chevron.r "as" T$, [加标签]), ($"case" t "of" chevron.l l_i = x_i chevron.r => t_i^(i in 1..n)$, [分情形]))),
  ($v$, [值：], (($dots.h$, []), ($chevron.l l = v chevron.r "as" T$, [带标签的值]))),
  ($T$, [类型：], (($dots.h$, []), ($chevron.l l_i : T_i^(i in 1..n) chevron.r$, [变体类型]))),
)
#section[新增求值规则][$t --> t'$]
$ "case" (chevron.l l_j = v_j chevron.r "as" T) "of" chevron.l l_i = x_i chevron.r => t_i^(i in 1..n) --> [x_j |-> v_j] t_j quad ("E-CaseVariant") $
$ frac(t_0 --> t'_0, "case" t_0 "of" chevron.l l_i = x_i chevron.r => t_i^(i in 1..n) --> "case" t'_0 "of" chevron.l l_i = x_i chevron.r => t_i^(i in 1..n)) quad ("E-Case") $
$ frac(t_i --> t'_i, chevron.l l_i = t_i chevron.r "as" T --> chevron.l l_i = t'_i chevron.r "as" T) quad ("E-Variant") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_j : T_j, Gamma tack chevron.l l_j = t_j chevron.r "as" chevron.l l_i : T_i^(i in 1..n) chevron.r : chevron.l l_i : T_i^(i in 1..n) chevron.r) quad ("T-Variant") $
$ frac(Gamma tack t_0 : chevron.l l_i : T_i^(i in 1..n) chevron.r quad "对每个" i quad Gamma"," x_i : T_i tack t_i : T, Gamma tack "case" t_0 "of" chevron.l l_i = x_i chevron.r => t_i^(i in 1..n) : T) quad ("T-Case") $
]

=== 可选值

与变体有关的一种非常实用的编程惯用法是*可选值*。例如，类型
```
OptionalNat = <none:Unit, some:Nat>;
```
的元素要么是带有 `none` 标签的平凡单位值，要么是带有 `some` 标签的数。换言之，类型 `OptionalNat` 同构于 `Nat` 再添上一个特殊的值 `none`。例如，类型
```
Table = Nat→OptionalNat;
```
可表示从自然数到自然数的偏映射，其定义域是所有结果为形如 `<some=n>` 的输入构成的集合。空表
```
emptyTable = λn:Nat. <none=unit> as OptionalNat;
▶ emptyTable : Table
```
是对每个输入都返回 `none` 的常函数。构造子
```
extendTable =
  λt:Table. λm:Nat. λv:Nat.
    λn:Nat. if equal n m then <some=v> as OptionalNat
            else t n;
▶ extendTable : Table → Nat → Nat → Table
```
接收一张表，添加（或覆盖）一条将输入 `m` 映到输出 `<some=v>` 的条目。（`equal` 函数的定义见习题 11.11.1 的解答。）

用 `case` 包住 `Table` 的查表结果，就能使用查得的值。例如，若 `t` 是我们的表，想查询键 `5` 对应的条目，可以写
```
x = case t(5) of
      <none=u> ⇒ 999
    | <some=v> ⇒ v;
```
从而在 `t` 对 `5` 无定义时，为 `x` 提供默认值 `999`。

许多语言都内建了对可选值的支持。例如 OCaml 预定义了类型构造子 `option`，典型 OCaml 程序中有许多函数返回可选值。此外，C、C++ 和 Java 等语言中的 `null` 值实际上也是一种变相的可选值。在这些语言中，类型为 $T$ 的变量（其中 $T$ 是“引用类型”，即分配在堆上的对象）实际既可以存放特殊值 `null`，也可以存放指向 $T$ 值的指针。也就是说，这类变量的类型实质上是 `Ref(Option(T))`，其中 `Option(T)=<none:Unit,some:T>`。第 13 章将详细讨论 `Ref` 构造子。

=== 枚举

变体类型的两个“退化情形”非常实用，值得特别一提：枚举类型与单字段变体。

*枚举类型*（或称*枚举*）就是每个标签所关联的字段类型均为 `Unit` 的变体类型。例如，表示一周各个工作日的类型可以定义为：
```
Weekday = <monday:Unit, tuesday:Unit, wednesday:Unit,
           thursday:Unit, friday:Unit>;
```
这种类型的元素是 `<monday=unit> as Weekday` 这样的项。事实上，由于 `Unit` 只有 `unit` 这一个成员，`Weekday` 恰好由五个值居留，与各个工作日一一对应。可以用 `case` 构造定义枚举上的计算：
```
nextBusinessDay = λw:Weekday.
  case w of <monday=x>    ⇒ <tuesday=unit> as Weekday
          | <tuesday=x>   ⇒ <wednesday=unit> as Weekday
          | <wednesday=x> ⇒ <thursday=unit> as Weekday
          | <thursday=x>  ⇒ <friday=unit> as Weekday
          | <friday=x>    ⇒ <monday=unit> as Weekday;
```
显然，这里使用的具体语法并不太便于读写此类程序。从 Pascal 起，有些语言为声明和使用枚举提供了专门语法；另一些语言，如 ML（参见下文“变体与数据类型”），则把枚举处理为变体的特例。

=== 单字段变体

另一个有趣的特例是只有一个标签 $l$ 的变体类型：
```
V = <l:T>;
```
乍看之下这种类型似乎用处不大：毕竟 $V$ 的元素与字段类型 $T$ 的元素一一对应，因为 $V$ 的每个成员都恰好形如 `<l=t>`，其中 $t : T$。然而关键在于，若不先将其拆包，就无法把 $T$ 上的常规运算直接用于 $V$ 的元素，因而不会意外地把 $V$ 错当成 $T$。

例如，假设要编写一个涉及多种货币的财务计算程序，其中可能包含美元与欧元之间的转换函数。如果两者都用 `Float` 表示，这些函数大概会写成：
```
dollars2euros = λd:Float. timesfloat d 1.1325;
▶ dollars2euros : Float → Float
euros2dollars = λe:Float. timesfloat e 0.883;
▶ euros2dollars : Float → Float
```
（其中 `timesfloat : Float→Float→Float` 计算浮点乘法。）从美元金额
```
mybankbalance = 39.50;
```
出发，先转成欧元再转回美元可以写成：
```
euros2dollars (dollars2euros mybankbalance);
▶ 39.49990125 : Float
```
这完全合情合理。但我们也同样容易做出毫无意义的运算，比如把银行余额连续转换成欧元两次：
```
dollars2euros (dollars2euros mybankbalance);
▶ 50.660971875 : Float
```
既然所有金额都只用浮点数表示，类型系统就无从防范这类荒谬错误。但是，若把美元和欧元定义为不同的变体类型（底层表示仍为浮点数）
```
DollarAmount = <dollars:Float>;
EuroAmount = <euros:Float>;
```
就能定义只接收正确货币金额的安全转换函数：
```
dollars2euros = λd:DollarAmount.
  case d of <dollars=x> ⇒ <euros = timesfloat x 1.1325> as EuroAmount;
▶ dollars2euros : DollarAmount → EuroAmount
euros2dollars = λe:EuroAmount.
  case e of <euros=x> ⇒ <dollars = timesfloat x 0.883> as DollarAmount;
▶ euros2dollars : EuroAmount → DollarAmount
```
现在类型检查器能够跟踪计算所使用的货币，并提醒我们如何解释最终结果：
```
mybankbalance = <dollars=39.50> as DollarAmount;
euros2dollars (dollars2euros mybankbalance);
▶ <dollars=39.49990125> as DollarAmount : DollarAmount
```
此外，若再写出无意义的二次转换，类型就会不匹配，程序也将（理所当然地）被拒绝：
```
dollars2euros (dollars2euros mybankbalance);
▶ Error: parameter type mismatch
```

=== 变体与数据类型

形如 `<l₁:T₁,…,lₙ:Tₙ>` 的变体类型 $T$ 大致类似于如下 ML 数据类型：#footnote[为与全书其他实现章节一致，本节采用 OCaml 的数据类型具体语法。数据类型起源于早期的 ML 方言，在 Standard ML 以及 Haskell 等 ML 近亲中也都以基本相同的形式出现。可以说，数据类型和模式匹配是这些语言在日常编程中最具实用价值的优势之一。]
```
type T = l₁ of T₁ | l₂ of T₂ | … | lₙ of Tₙ
```
不过，有几点差异值得注意。

+ 一个细小却可能令人困惑的差异在于，我们对标识符大小写的约定不同于 OCaml。在 OCaml 中，类型须以小写字母开头，数据类型构造子（按本书术语即标签）须以大写字母开头，因此严格来说，上面的数据类型声明应写作 `type t = L₁ of t₁ | … | Lₙ of tₙ`。为免项 $t$ 与类型 $T$ 混淆，下面的讨论中我们将忽略 OCaml 的约定，继续沿用本书的约定。
+ 最有意思的区别在于，OCaml 用构造子 $l_i$ 将 $T_i$ 的元素注入数据类型 $T$ 时，无需类型标注，只写 `lᵢ(t)` 即可。OCaml 之所以能这样做（同时保持类型唯一），是因为 $T$ 必须先声明后使用，而且同一作用域中声明的其他数据类型不能使用 $T$ 中的标签。于是类型检查器见到 `lᵢ(t)` 时，便知道标注只能是 $T$——实际上，标注就“隐藏”在标签自身之中。这一技巧省去了大量无谓的标注，但也招致用户的一些抱怨，因为这意味着不同数据类型（至少在同一模块内）不能共用标签。第 15 章将介绍另一种避免这一缺点的省略标注方法。
+ OCaml 还有一个便利的技巧：当数据类型定义中某标签关联的类型只是 `Unit` 时，可以将其完全省略。于是枚举可以写成
  ```
  type Weekday = monday | tuesday | wednesday | thursday | friday
  ```
  而不必写成：
  ```
  type Weekday = monday of Unit | tuesday of Unit | wednesday of Unit
               | thursday of Unit | friday of Unit
  ```
  类似地，标签 `monday` 本身即可视为 `Weekday` 类型的值，无需将它应用于平凡值 `unit`。
+ 最后，OCaml 的数据类型实际上将变体类型与若干额外特性捆绑在了一起，后续各章将分别考察它们。
  - 数据类型的定义可以递归，即被定义的类型可以出现在定义体中。例如，在自然数列表的标准定义中，贴有 `cons` 标签的值是一个序对，其第二个元素又是 `NatList`：
    ```
    type NatList = nil | cons of Nat * NatList
    ```
  - OCaml 数据类型可以用类型变量参数化，例如 `List` 数据类型的一般定义：
    ```
    type 'a List = nil | cons of 'a * 'a List
    ```
    从类型论的角度看，`List` 可以视为一种函数——称为*类型算子*——它将 `'a` 的每种选择映到具体数据类型，如 `Nat` 映到 `NatList` 等。类型算子是第 29 章的主题。

=== 变体作为不交并

和类型与变体类型有时称为*不交并*。类型 $T_1 + T_2$ 是 $T_1$ 和 $T_2$ 的“并”，因为其元素囊括了 $T_1$ 和 $T_2$ 的全部元素。这一并之所以“不交”，是因为 $T_1$ 与 $T_2$ 的元素集在合并之前分别贴上了 `inl` 和 `inr` 标签，从而并中任一给定元素究竟来自 $T_1$ 还是 $T_2$ 总是泾渭分明。*并类型*一词也用来指*无标签的*（非不交的）并类型，见 §15.7。

=== Dynamic 类型

即使在静态类型语言中，也常需处理编译时无法确定其类型的数据。当数据的生命周期跨越多台机器或编译器的多次运行时——例如数据存放在外部文件系统或数据库中，或者通过网络传输时——尤其如此。为了安全地处理这类情况，许多语言提供了在运行时检查值类型的设施。

一种颇具吸引力的做法是引入类型 `Dynamic`，其值是由值 $v$ 和类型标签 $T$ 构成的序对，其中 $v$ 具有类型 $T$。`Dynamic` 的实例通过显式加标签构造来创建，并通过类型安全的 `typecase` 构造来检查。实质上，可以将 `Dynamic` 看作以类型为标签的无限不交并。参见 Gordon（约 1980）、Mycroft（1983）、Abadi、Cardelli、Pierce 和 Plotkin（1991b）、Leroy 和 Mauny（1991）、Abadi、Cardelli、Pierce 和 Rémy（1995）以及 Henglein（1994）。

== 11.11　一般递归 <tapl-11-11>

大多数程序设计语言都具备的另一项设施是定义递归函数的能力。我们在 §5.2 已经看到，在无类型 λ 演算中，可以借助 `fix` 组合子定义这类函数。

在有类型的环境下也能采用类似的方法。例如，下面的函数 `iseven` 在实参为偶数时返回 `true`，否则返回 `false`：
```
ff = λie:Nat→Bool. λx:Nat.
       if iszero x then true
       else if iszero (pred x) then false
       else ie (pred (pred x));
▶ ff : (Nat→Bool) → Nat → Bool
iseven = fix ff;
▶ iseven : Nat → Bool
iseven 7;
▶ false : Bool
```
直观地说，传给 `fix` 的高阶函数 `ff` 是函数 `iseven` 的*生成器*：若将 `ff` 应用于某个在 $n$ 以内近似 `iseven` 预期行为的函数 `ie`（即对所有小于等于 $n$ 的输入都返回正确结果的函数），`ff` 便会返回 `iseven` 的一个更好近似——对直到 $n+2$ 的输入都返回正确结果的函数。将 `fix` 应用于这个生成器，便得到它的*不动点*，即对所有输入 $n$ 都给出预期行为的函数。

不过，这里与无类型情形有一处重要差异：`fix` 本身在简单类型 λ 演算中无法定义。实际上，第 12 章将看到，任何可能导致非终止计算的表达式都无法仅靠简单类型定型。#footnote[在后面的第 13 章和第 20 章中，我们将看到简单类型的一些扩展能够恢复在系统内部定义 `fix` 的能力。]因此，我们不将 `fix` 定义为语言中的一个项，而是直接将其加入为一条新原语，配以模仿无类型 `fix` 组合子行为的求值规则，以及刻画其预期用途的定型规则。图 11-12 列出了这些规则。（`letrec` 缩写将在下文讨论。）

带有数与 `fix` 的简单类型 λ 演算长期以来深受程序设计语言研究者青睐，常被用作实验对象，因为它是出现*完全抽象*（Plotkin，1977；Hyland 和 Ong，2000；Abramsky、Jagadeesan 和 Malacaria，2000）等一系列微妙语义现象的最简单语言。它通常称为 *PCF*。

#rule-figure("11-12", [一般递归], [$-> "fix"$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"fix" t$, [$t$ 的不动点]))),
)
#section[新增求值规则][$t --> t'$]
$ "fix" (lambda x : T_1 . t_2) --> [x |-> ("fix" (lambda x : T_1 . t_2))] t_2 quad ("E-FixBeta") $
$ frac(t_1 --> t'_1, "fix" t_1 --> "fix" t'_1) quad ("E-Fix") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_1 : T_1 -> T_1, Gamma tack "fix" t_1 : T_1) quad ("T-Fix") $
#section[新增派生形式]
$ "letrec" x : T_1 = t_1 "in" t_2 quad eq.def quad "let" x = "fix" (lambda x : T_1 . t_1) "in" t_2 $
]

*11.11.1　习题〔★★〕*　用 `fix` 定义 `equal`、`plus`、`times` 和 `factorial`。□

我们通常用 `fix` 来构造函数（作为从函数到函数的函数的不动点），但值得注意的是，规则 T-Fix 中的类型 $T_1$ 并不限于函数类型。这一额外能力有时十分便利。例如，可以把一个由相互递归的函数构成的*记录*，定义为某个（以函数为字段的）记录上的函数的不动点。下面 `iseven` 的实现用到辅助函数 `isodd`：两者定义为一个记录的字段，该记录的定义对一个记录 `ieio` 作了抽象，而 `iseven` 和 `isodd` 字段的函数体则通过 `ieio` 的各个分量进行递归调用。
```
ff = λieio:{iseven:Nat→Bool, isodd:Nat→Bool}.
       {iseven = λx:Nat. if iszero x then true
                          else ieio.isodd (pred x),
        isodd = λx:Nat. if iszero x then false
                         else ieio.iseven (pred x)};
▶ ff : {iseven:Nat→Bool,isodd:Nat→Bool} →
       {iseven:Nat→Bool,isodd:Nat→Bool}
```
求函数 `ff` 的不动点，就得到一个包含两个函数的记录：
```
r = fix ff;
▶ r : {iseven:Nat→Bool,isodd:Nat→Bool}
```
投影出其中第一个分量，便得到 `iseven` 函数本身：
```
iseven = r.iseven;
▶ iseven : Nat → Bool
iseven 7;
▶ false : Bool
```

能够对任意 $T$ 求 $T -> T$ 型函数的不动点，会带来一些出人意料的后果。特别是，这意味着每个类型都有居留项（即存在具有该类型的项）。为看清这一点，不妨对每种类型 $T$ 定义函数 `diverge_T` 如下：
```
diverge_T = λ_:Unit. fix (λx:T.x);
▶ diverge_T : Unit → T
```
每当把 `diverge_T` 应用于单位值 `unit` 时，都会产生一个永不终止的求值序列：其中反复应用 E-FixBeta，每次都得到同一个项。也就是说，对每个类型 $T$，项 `diverge_T unit` 都是 $T$ 中一个未定义的元素。

最后还可以作一项改进：我们常常希望把变量绑定到递归定义的结果，不妨为这一常见情形引入更便利的具体语法。在大多数高级语言中，上文 `iseven` 的第一个定义大致会写成：
```
letrec iseven : Nat→Bool =
  λx:Nat. if iszero x then true
          else if iszero (pred x) then false
          else iseven (pred (pred x))
in iseven 7;
▶ false : Bool
```
递归绑定构造 `letrec` 可以轻松定义为派生形式：
```
letrec x:T₁=t₁ in t₂ ≝ let x = fix (λx:T₁.t₁) in t₂
```

*11.11.2　习题〔★〕*　用 `letrec` 代替 `fix`，重写你在习题 11.11.1 中给出的 `plus`、`times` 和 `factorial` 定义。□

关于不动点算子的更多信息，参见 Klop（1980）和 Winskel（1993）。

== 11.12　列表 <tapl-11-12>

迄今为止看到的类型特性可分为两类：`Bool`、`Unit` 等基类型，以及 $->$、$times$ 等从已有类型构建新类型的类型构造子。另一个有用的类型构造子是 `List`。对每种类型 $T$，类型 `List T` 描述元素取自 $T$ 的有限长列表。

图 11-13 汇总了列表的语法、语义与定型规则。除语法差异（用 `List T` 代替 `T list` 等）以及我们给所有语法形式都加上了显式类型标注外，#footnote[这些显式标注多半其实可以省去（参见习题 11.12.2）。这里保留它们，是为了便于与 §23.4 中的列表编码比较。]这些列表与 ML 及其他函数式语言中的列表本质上完全相同。元素类型为 $T$ 的空列表写作 `nil[T]`；将 $T$ 型新元素 $t_1$ 加到列表 $t_2$ 前端得到的列表写作 `cons[T] t₁ t₂`；列表 $t$ 的表头和表尾分别写作 `head[T] t` 和 `tail[T] t`；布尔谓词 `isnil[T] t` 当且仅当 $t$ 为空时给出 `true`。#footnote[为简洁起见，这里采用 `head`/`tail`/`isnil` 的表示方式。从语言设计角度看，把列表当作数据类型并用 `case` 表达式拆解或许更好，因为这样能将更多编程错误作为类型错误捕获。]

*11.12.1　习题〔★★★〕*　验证带布尔值与列表的简单类型 λ 演算满足进展性定理和保持性定理。□

*11.12.2　习题〔★★〕*　这里对列表的表述包含许多并非真正必需的类型标注，因为定型规则很容易从上下文中推导出它们。可以将所有类型标注都删去吗？□

#rule-figure("11-13", [列表], [$-> bb(B) "List"$], basis: [扩展带布尔值（图 8-1）的 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"nil"[T]$, [空列表]), ($"cons"[T] thin t thin t$, [列表构造子]), ($"isnil"[T] thin t$, [判断列表是否为空]), ($"head"[T] thin t$, [列表的表头]), ($"tail"[T] thin t$, [列表的表尾]))),
  ($v$, [值：], (($dots.h$, []), ($"nil"[T]$, [空列表]), ($"cons"[T] thin v thin v$, [列表构造子]))),
  ($T$, [类型：], (($dots.h$, []), ($"List" T$, [列表类型]))),
)
#section[新增求值规则][$t --> t'$]
$ frac(t_1 --> t'_1, "cons"[T] thin t_1 thin t_2 --> "cons"[T] thin t'_1 thin t_2) quad ("E-Cons1") $
$ frac(t_2 --> t'_2, "cons"[T] thin v_1 thin t_2 --> "cons"[T] thin v_1 thin t'_2) quad ("E-Cons2") $
$ "isnil"[S] thin ("nil"[T]) --> "true" quad ("E-IsnilNil") $
$ "isnil"[S] thin ("cons"[T] thin v_1 thin v_2) --> "false" quad ("E-IsnilCons") $
$ frac(t_1 --> t'_1, "isnil"[T] thin t_1 --> "isnil"[T] thin t'_1) quad ("E-Isnil") $
$ "head"[S] thin ("cons"[T] thin v_1 thin v_2) --> v_1 quad ("E-HeadCons") $
$ frac(t_1 --> t'_1, "head"[T] thin t_1 --> "head"[T] thin t'_1) quad ("E-Head") $
$ "tail"[S] thin ("cons"[T] thin v_1 thin v_2) --> v_2 quad ("E-TailCons") $
$ frac(t_1 --> t'_1, "tail"[T] thin t_1 --> "tail"[T] thin t'_1) quad ("E-Tail") $
#section[新增定型规则][$Gamma tack t : T$]
$ Gamma tack "nil"[T_1] : "List" T_1 quad ("T-Nil") $
$ frac(Gamma tack t_1 : T_1 quad Gamma tack t_2 : "List" T_1, Gamma tack "cons"[T_1] thin t_1 thin t_2 : "List" T_1) quad ("T-Cons") $
$ frac(Gamma tack t_1 : "List" T_11, Gamma tack "isnil"[T_11] thin t_1 : "Bool") quad ("T-Isnil") $
$ frac(Gamma tack t_1 : "List" T_11, Gamma tack "head"[T_11] thin t_1 : T_11) quad ("T-Head") $
$ frac(Gamma tack t_1 : "List" T_11, Gamma tack "tail"[T_11] thin t_1 : "List" T_11) quad ("T-Tail") $
]
