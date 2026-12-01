= 第 11 章　简单扩展 <tapl-11>

简单类型 λ 演算的结构已经足以产生值得研究的理论问题，但离我们实际使用的程序设计语言还有相当距离。本章开始缩短它与熟悉的语言之间的距离，引入一系列常见且容易在类型层面处理的特性。贯穿本章的一个重要主题是*派生形式*。#footnote[本章研究纯类型化 λ 演算（图 9-1）的各种扩展。配套的 OCaml 实现 `fullsimple` 包含本章的大部分扩展，用元组和变体分别表示序对和二元和。§11.12 的列表只在正文中给出规则。]

== 11.1　基类型 <tapl-11-1>

每种程序设计语言都提供若干基类型，即由数、布尔值或字符等无内部结构的简单值组成的集合，以及操作这些值的适当原始运算。我们已详细考察自然数和布尔值，语言设计者还可以用完全相同的方法加入任意多的其他基类型。

除 `Bool`、`Nat` 外，为使示例多些变化，本书后面偶尔还用 `String`（元素如 `"hello"`）与 `Float`（元素如 `3.14159`）这两个基类型。

为理论研究之便，常可抽去特定基类型及其运算的细节，只假设语言配备一个由*未解释的*或*未知的*基类型组成的集合 $cal(A)$，这些类型上没有任何原始运算。只需将 $cal(A)$ 的各元素（用元变量 $A$ 遍历）纳入类型集合即可，如图 11-1 所示。选 $A$ 代表基类型，乃是为了避免与表示系统中含有布尔值的符号 B 混淆。$A$ 可以理解为 atomic types，即*原子类型*，基类型常有这个别名，因为从类型系统来看，它们没有内部结构。我们用 $A,B,C$ 等命名基类型。注意，和前面使用变量名时一样，$A$ 同时用作基类型和遍历基类型的元变量，具体含义由上下文确定。

#block(breakable: false)[
#align(center)[$arrow A$　扩展 $lambda_arrow$（图 9-1）。新增类型语法 $T ::= dots | A$（基类型）。\
图 11-1　未解释基类型]
]

未解释的基类型有什么用呢？尽管无法直接为它的某个元素命名，仍可以绑定一个这种类型的变量。例如函数#footnote[从现在起，显示求值结果时，为节约篇幅省去 λ 抽象的体，只写 `<fun>`。]
```
λx:A. x;
▶ <fun> : A → A
```
是 $A$ 的元素上的恒等函数，无论这些元素究竟是什么。同理，
```
λx:B. x;
▶ <fun> : B → B
```
是 $B$ 上的恒等函数，而
```
λf:A→A. λx:A. f(f(x));
▶ <fun> : (A→A) → A → A
```
则是将给定函数 $f$ 的行为在实参 $x$ 上重复两次的函数。

== 11.2　单元类型 <tapl-11-2>

另一个有用的基类型，尤其常见于 ML 家族语言，是图 11-2 所述的单元素类型 `Unit`。不同于上一节的未解释基类型，我们以最简单的方式解释它，显式引入一个元素，即项常量 `unit`（以小写 u 开头），并以一条类型规则将它指定为 `Unit` 的元素。还要把 `unit` 加入计算可能得到的结果值集合。事实上，`unit` 是 `Unit` 类型表达式求值后唯一可能的结果。

#block(breakable: false)[
*→ `Unit`　扩展 $lambda_arrow$（图 9-1）*
```
项       t ::= … | unit         单元常量
值       v ::= … | unit         单元常量
类型     T ::= … | Unit         单元类型
赋型     Γ ⊢ unit : Unit                             (T-Unit)
派生形式 t₁;t₂ ≝ (λx:Unit.t₂) t₁，其中 x ∉ FV(t₂)
```
#align(center)[图 11-2　单元类型]
]

即使在纯函数式语言里，`Unit` 也有可玩味之处，#footnote[读者或许会喜欢下面这个小谜题。*11.2.1　习题〔★★★〕*　在只含基类型 `Unit` 的简单类型 λ 演算里，能否构造项的序列 $t_1,t_2,dots$，使每个 $t_n$ 的大小至多是 $O(n)$，到达正规形所需的求值步数却至少按 $2^n$ 的量级增长？□]不过它的主要用途在有副作用的语言中，例如可以对引用单元赋值的语言（第 13 章将回到这个主题）。在这些语言中，我们常常只关心表达式的副作用，`Unit` 正适合作它的结果类型。

`Unit` 的这一用途与 C、Java 等语言的 `void` 扮演的角色类似。`void` 这个名字让人想到空类型 `Bot`（参见 §15.4），但它的实际用法更接近这里的 `Unit`。

== 11.3　派生形式：顺序执行与通配符 <tapl-11-3>

在有副作用的语言中，依次求值两个或更多表达式往往很有用。顺序记号 `t₁;t₂` 表示先求值 $t_1$，丢掉其平凡结果，再求值 $t_2$。

顺序执行有两种形式化方法。一种是沿用其他语法形式的模式，把 `t₁;t₂` 加入项的语法，再给出两条求值规则和一条类型规则，刻画分号的预期行为。
```
t₁ → t₁′              ⇒ t₁;t₂ → t₁′;t₂               (E-Seq)
                         v₁;t₂ → t₂                   (E-SeqNext)
Γ ⊢ t₁ : Unit, Γ ⊢ t₂ : T₂   ⇒ Γ ⊢ t₁;t₂ : T₂       (T-Seq)
```

对于良类型的顺序表达式，左侧的值 $v_1$ 只能是 `unit`。另一种方法是直接把 `t₁;t₂` 看作 `(λx:Unit.t₂) t₁` 的缩写，$x$ 选择新鲜变量，即与 $t_2$ 中所有自由变量不同。

从程序员的角度直观地看，两种表述说的是同一回事。顺序执行的高层类型与求值规则都可以从缩写展开得到。更形式地说，无论赋型还是求值，都与展开缩写这一操作“可交换”。

*11.3.1　定理〔顺序执行是派生形式〕*　以 $lambda^E$（E 代表外部语言）表示有 `Unit` 类型、顺序执行构造及规则 E-Seq、E-SeqNext、T-Seq 的简单类型 λ 演算。以 $lambda^I$（I 表示内部语言）表示只加了 `Unit` 的简单类型 λ 演算。令 $e in lambda^E -> lambda^I$ 为从外部语言翻译到内部语言的 *elaboration* 函数，把每处 `t₁;t₂` 替换为 `(λx:Unit.t₂) t₁`，每次选择新鲜的 $x$。对 $lambda^E$ 的每个项 $t$ 有

- 若 $t scripts(-->)_E t'$，则 $e(t) scripts(-->)_I e(t')$。反过来，若 $e(t) scripts(-->)_I u$，则存在某个外部语言项 $t'$，使得 $t scripts(-->)_E t'$ 且 $u=e(t')$。
- $Gamma scripts(tack)^E t : T$ 当且仅当 $Gamma scripts(tack)^I e(t) : T$。

其中 E、I 分别标记外部语言和内部语言的求值关系与 typing relation。#footnote[译注：据作者勘误，E-SeqNext 的左项应为任意值，以便与内部语言的 E-AppAbs 相符。展开可能把不同的外部项映到同一个内部项，因此反向的求值结论只断言存在这样的 $t'$。]□

*证明*　求值和赋型的两个方向均可直接对 $t$ 的结构作归纳。□

定理 11.3.1 说明了为何可以称其为“派生形式”，因为顺序执行的赋型与求值行为都可以从更基本的抽象和应用操作推导出来。将顺序执行等特性作为派生形式引入的好处是，可以扩展表层语法（程序员实际写程序的语言），而内部语言仍然一样简单。类型安全等定理只需对内部语言证明。这种把语言特性的描述分解开来的方法，早在 Algol 60 报告（Naur 等，1963）中就出现过，在许多较新的语言定义中也大量使用，尤以《Standard ML 的定义》（Milner、Tofte 与 Harper，1990；Milner、Tofte、Harper 与 MacQueen，1997）为代表。

沿用 Landin 的说法，派生形式常称为*语法糖*。把一个派生形式换成其低层定义称为*脱糖*。

另一种在后续示例中有用的派生形式是变量绑定子的“通配符”约定。我们常想写一个“虚设”的 λ 抽象，其参数变量在抽象体中完全用不到（例如对顺序执行脱糖后得到的项）。这时还得给绑定变量显式取名，颇为麻烦。我们用下划线 `_` 写通配绑定子，以 `λ_:S.t` 简记 `λx:S.t`，其中 $x$ 是某个未在 $t$ 中出现的变量。

*11.3.2　习题〔★〕*　给出通配抽象的类型和求值规则，并证明这些规则可由上面的缩写推导出来。□

== 11.4　type ascription <tapl-11-4>

*Type ascription* 是一种简单的特性，后面会经常用到。程序员可以在程序中写下 `t as T`，显式断言项 $t$ 具有类型 $T$。类型规则 T-Ascribe（见图 11-3）只需验证 $T$ 确实是 $t$ 的类型。求值时照常对 $t$ 求值。待它成为值，规则 E-Ascribe 便去掉外层的 `as T`。

#block(breakable: false)[
*→ `as`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | t as T                           type ascription
v₁ as T → v₁                                  (E-Ascribe)
t₁ → t₁′      ⇒ t₁ as T → t₁′ as T            (E-Ascribe1)
Γ ⊢ t₁ : T    ⇒ Γ ⊢ t₁ as T : T               (T-Ascribe)
```
#align(center)[图 11-3　type ascription]
]

Type ascription 在编程时有多种用途。常见的一种是充当文档。读者有时很难始终跟上大复合表达式中各个子表达式的类型，在几处写出预期类型会让程序容易理解得多。同样，表达式特别复杂时，甚至作者也未必清楚所有子表达式的类型。穿插几处 type ascription 有助于厘清思路，有时还能帮助找出类型错误的根源。

Type ascription 还可以用来控制复杂类型的打印。检查本书示例的类型检查器及配套的名字以 `full` 开头的 OCaml 实现，都提供了简单的缩写机制，可以为冗长复杂的类型表达式取简称。（其他实现为便于阅读和修改，略去了缩写机制。）例如声明
```
UU = Unit→Unit;
```
让 `UU` 成为后文中 `Unit→Unit` 的缩写。看到 `UU` 就理解为 `Unit→Unit`。例如可以写
```
(λf:UU. f unit) (λx:Unit. x);
```
类型检查期间，缩写按需要自动展开。反过来，检查器也尽可能把类型折叠回缩写。（具体而言，每次算出子项的类型，便检查该类型是否恰与当前定义的某个缩写匹配，若是即以缩写代替。）通常这样就能给出合理结果，但有时希望类型打印成其他样子，可能是简单匹配策略漏掉了折叠的机会（例如允许调换记录类型字段时，它认不出 `{a:Bool,b:Nat}` 与 `{b:Nat,a:Bool}` 可互换），也可能另有原因。比如
```
λf:Unit→Unit. f;
▶ <fun> : (Unit→Unit) → UU
```
缩写 `UU` 在函数结果中得到折叠，实参中却没有。要打印为 `UU→UU`，可以改抽象的类型标注
```
λf:UU. f;
▶ <fun> : UU → UU
```
或为整个抽象加上 type ascription。
```
(λf:Unit→Unit. f) as UU→UU;
▶ <fun> : UU → UU
```
检查器处理 `t as T` 时，在核实 $t$ 具有类型 $T$ 的过程中展开 $T$ 中的所有缩写，随后将原样写下的 $T$ 作为整个表达式的类型返回。用 type ascription 来控制类型打印，在一定程度上是本书实现方式的特色。在完整语言中，缩写和类型打印机制或者没有必要（例如 Java 本来就为各类型使用简短的名字，参见第 19 章），或者更紧密地集成在语言中（如 OCaml，参见 Rémy 与 Vouillon，1998；Vouillon，2000）。

Type ascription 的最后一项用途是提供抽象机制，§15.5 将详细讨论。在一个项 $t$ 可能具有多种类型的系统中（例如有子类型的系统），可以告诉检查器只考虑 $t$ 的一部分类型，借此“隐藏”其余类型。§15.5 也讨论 type ascription 与 cast 的关系。

*11.4.1　习题〔推荐，★★〕*　（1）说明如何把 type ascription 表述为派生形式。证明本节给出的“正式”类型与求值规则在适当意义下对应于你的定义。（2）假设用一条“急切”的规则 `t₁ as T → t₁`（E-AscribeEager）替代 E-Ascribe 与 E-Ascribe1，一遇到 type ascription 就丢掉外层的 `as T`。此时还能将它视为派生形式吗？□

== 11.5　let 绑定 <tapl-11-5>

写复杂表达式时，为某些子表达式命名既能避免重复，又可提高可读性。大多数语言提供一种或多种方法。例如在 ML 中，写 `let x=t₁ in t₂` 表示“对表达式 $t_1$ 求值，并在求值 $t_2$ 期间把名字 $x$ 绑定到结果值”。

#block(breakable: false)[
*→ `let`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | let x=t in t                        let 绑定
let x=v₁ in t₂ → [x ↦ v₁]t₂                      (E-LetV)
t₁ → t₁′ ⇒ let x=t₁ in t₂ → let x=t₁′ in t₂      (E-Let)
Γ ⊢ t₁ : T₁, Γ,x:T₁ ⊢ t₂ : T₂
         ⇒ Γ ⊢ let x=t₁ in t₂ : T₂               (T-Let)
```
#align(center)[图 11-4　let 绑定]
]

这里的 let 绑定（图 11-4）与 ML 一样采用按值调用的求值顺序，必须把绑定项完全求值后，才能对体开始求值。类型规则 T-Let 说明，先算出绑定项的类型，以这个类型的绑定扩充上下文，在扩充后的上下文计算体的类型，所得即整个 let 表达式的类型。

*11.5.1　习题〔推荐，★★★〕*　书籍网站上的 `letexercise` 类型检查器是 let 表达式的不完整实现。它提供了基本的语法分析和打印函数，但 `eval1` 与 `typeof` 缺少 `TmLet` 分支（代之以匹配一切并触发断言失败而终止程序的占位分支）。补全它。□

let 也能定义为派生形式吗？Landin 已表明答案是肯定的，不过细节比顺序执行和 type ascription 更微妙些。乍看之下，用抽象和应用组合出 let 绑定的效果很清楚：
```
let x=t₁ in t₂ ≝ (λx:T₁.t₂) t₁
```
但缩写右端含有左端未出现的类型标注 $T_1$。若设想编译器在语法分析阶段就展开派生形式，便要问语法分析器从何得知，应给脱糖后的内部语言项中的 λ 生成标注 $T_1$。

答案当然是类型检查器提供这个信息！只需计算 $t_1$ 的类型，就找到所需的标注。形式上，这说明 let 与先前的派生形式略有不同。它应视为对*类型推导*的变换（或对检查器已经用分析结果装饰过的项的变换）。含 let 的推导
```
   ⋮                  ⋮
Γ ⊢ t₁ : T₁      Γ,x:T₁ ⊢ t₂ : T₂
─────────────────────────────── (T-Let)
       Γ ⊢ let x=t₁ in t₂ : T₂
```
变换成使用抽象和应用的推导。
```
          ⋮
    Γ,x:T₁ ⊢ t₂ : T₂
───────────────────── (T-Abs)       ⋮
Γ ⊢ λx:T₁.t₂ : T₁→T₂           Γ ⊢ t₁ : T₁
────────────────────────────────────── (T-App)
          Γ ⊢ (λx:T₁.t₂) t₁ : T₂
```
因此，let 的“派生程度”比先前的形式稍低。脱糖可以导出其求值行为，但内部语言必须内建对其赋型行为的支持。

第 22 章还会看到不把 let 当作派生形式的另一个原因。在带 Hindley–Milner 多态（即基于合一的多态）的语言中，类型检查器专门处理 let 构造，用它泛化多态定义，从而得到普通 λ 抽象和应用模拟不了的赋型。

*11.5.2　习题〔★★〕*　定义 let 为派生形式的另一种可能是通过立即“执行”它来脱糖，即把 `let x=t₁ in t₂` 看成已代入的体 `[x ↦ t₁]t₂` 的缩写。这是个好主意吗？□

== 11.6　序对 <tapl-11-6>

大多数程序设计语言都提供多种构造复合数据结构的方法。最简单的是把两个值组成序对，再推广一步，就得到任意个值组成的元组。本节处理序对，§11.7 与 §11.8 再处理更一般的元组与带标签记录。#footnote[由于元组更加一般，`fullsimple` 实际没有提供这里描述的专门的序对语法。]

序对很容易形式化。读到这里，读者大概已经能像读文字叙述一样轻松地读懂图 11-5 中的规则。不过，为突出共同模式，还是简要看一下定义的各部分。

#block(breakable: false)[
*→ `×`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | {t,t} | t.1 | t.2       配对、第一投影、第二投影
值 v ::= … | {v,v}                   序对值
类型 T ::= … | T₁×T₂                 积类型
{v₁,v₂}.1 → v₁                              (E-PairBeta1)
{v₁,v₂}.2 → v₂                              (E-PairBeta2)
t₁ → t₁′  ⇒ t₁.1 → t₁′.1                    (E-Proj1)
t₁ → t₁′  ⇒ t₁.2 → t₁′.2                    (E-Proj2)
t₁ → t₁′  ⇒ {t₁,t₂} → {t₁′,t₂}              (E-Pair1)
t₂ → t₂′  ⇒ {v₁,t₂} → {v₁,t₂′}              (E-Pair2)
Γ ⊢ t₁ : T₁, Γ ⊢ t₂ : T₂  ⇒ Γ ⊢ {t₁,t₂} : T₁×T₂    (T-Pair)
Γ ⊢ t₁ : T₁₁×T₁₂          ⇒ Γ ⊢ t₁.1 : T₁₁           (T-Proj1)
Γ ⊢ t₁ : T₁₁×T₁₂          ⇒ Γ ⊢ t₁.2 : T₁₂           (T-Proj2)
```
#align(center)[图 11-5　序对]
]

给简单类型 λ 演算加上序对，需要两种新的项形式，即配对 `{t₁,t₂}`，以及投影（`t.1`、`t.2` 分别取第一、第二分量），还要加一个新的类型构造子 $T_1 times T_2$，称为 $T_1$ 和 $T_2$ 的*积*（或*笛卡尔积*）。用花括号#footnote[用花括号表示序对与元组有点遗憾，因为容易让人想到数学中的集合。ML 等常用语言和研究文献都更常用圆括号，也有人用方括号或尖括号。]是为了突出与 §11.8 的记录的联系。

求值需要几条新规则来规定配对与投影的行为。E-PairBeta1 与 E-PairBeta2 规定，一个完全求值的序对遇到第一或第二投影时，结果是相应分量。若被投影的项还未完全求值，E-Proj1 与 E-Proj2 允许在投影下继续归约。E-Pair1 和 E-Pair2 则对序对的组成部分求值，先求左边，待左边成为值后再求右边。

这些规则中 $v$ 和 $t$ 的选用确定了序对从左到右的求值策略。例如，以下复合项只能沿如下路径求值。
```
{pred 4, if true then false else false}.1
→ {3, if true then false else false}.1
→ {3, false}.1
→ 3
```
值的定义还需加一条，规定 `{v₁,v₂}` 为值。序对值的分量自身也须是值，因此把序对作为实参传给函数时，会在函数体开始执行前将其完全求值。例如
```
(λx:Nat×Nat. x.2) {pred 4, pred 5}
→ (λx:Nat×Nat. x.2) {3, pred 5}
→ (λx:Nat×Nat. x.2) {3,4}
→ {3,4}.2
→ 4
```
序对与投影的类型规则很直接。引入规则 T-Pair 说，若 $t_1 : T_1$、$t_2 : T_2$，则 `{t₁,t₂}` 的类型为 $T_1 times T_2$。反过来，消去规则 T-Proj1 与 T-Proj2 告诉我们，若 $t_1$ 有积类型 $T_11 times T_12$（即它会求值为序对），则两个投影的类型分别为 $T_11,T_12$。

== 11.7　元组 <tapl-11-7>

很容易把上一节的二元积推广到 $n$ 元积，通常称为*元组*。例如 `{1,2,true}` 是含两个数与一个布尔值的三元组，类型写成 `{Nat,Nat,Bool}`。

这一推广唯一的代价是，形式化时得引入统一描述任意元数结构的记号。这类记号总有点费劲，因为严谨和易读之间难免有些冲突。用 $\{t_i^(i in 1 ".." n)\}$ 表示由 $t_1$ 至 $t_n$ 构成的 $n$ 元组，以 $\{T_i^(i in 1 ".." n)\}$ 表示其类型。允许 $n=0$，此时范围 1..n 为空，所得 `{}` 是空元组。另外注意，裸值 `5` 和单元素元组 `{5}` 有别，对后者唯一合法的操作是投影其第一分量。

#block(breakable: false)[
*→ `{}`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | {t₁,…,tₙ} | t.i        元组、投影
值 v ::= … | {v₁,…,vₙ}              元组值
类型 T ::= … | {T₁,…,Tₙ}            元组类型
{v₁,…,vₙ}.j → vⱼ                                   (E-ProjTuple)
t₁ → t₁′  ⇒ t₁.i → t₁′.i                           (E-Proj)
tⱼ → tⱼ′  ⇒ {v₁,…,vⱼ₋₁,tⱼ,tⱼ₊₁,…,tₙ}
                 → {v₁,…,vⱼ₋₁,tⱼ′,tⱼ₊₁,…,tₙ}        (E-Tuple)
对每个 i 有 Γ ⊢ tᵢ : Tᵢ ⇒ Γ ⊢ {t₁,…,tₙ} : {T₁,…,Tₙ}   (T-Tuple)
Γ ⊢ t₁ : {T₁,…,Tₙ}     ⇒ Γ ⊢ t₁.j : Tⱼ               (T-Proj)
```
#align(center)[图 11-6　元组]
]

图 11-6 给出元组的形式化定义。与积的定义（图 11-5）类似，只是每条配对规则推广到 $n$ 元情形，第一、第二投影各一条的地方改为元组任一投影都适用的一条。只有 E-Tuple 值得特别说明，它合并并推广了图 11-5 的 E-Pair1、E-Pair2。其含义是，若元组中字段 $j$ 左边的所有字段都已归约为值，则可以把这个字段求值一步，从 $t_j$ 变为 $t'_j$。同样，元变量的选用强制了从左到右的求值策略。

== 11.8　记录 <tapl-11-8>

从 $n$ 元组推广到带标签记录同样直接。只需给每个字段 $t_i$ 标上从预先规定的集合 $cal(L)$ 中取出的标签 $l_i$。例如 `{x=5}` 与 `{partno=5524,cost=30.27}` 都是记录值，类型分别为 `{x:Nat}` 和 `{partno:Nat,cost:Float}`。一个记录项或记录类型中要求所有标签各不相同。

#block(breakable: false)[
*→ `{}`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | {l₁=t₁,…,lₙ=tₙ} | t.l      记录、投影
值 v ::= … | {l₁=v₁,…,lₙ=vₙ}            记录值
类型 T ::= … | {l₁:T₁,…,lₙ:Tₙ}          记录类型
{l₁=v₁,…,lₙ=vₙ}.lⱼ → vⱼ                  (E-ProjRcd)
t₁ → t₁′  ⇒ t₁.l → t₁′.l                 (E-Proj)
tⱼ → tⱼ′  ⇒ {l₁=v₁,…,lⱼ=tⱼ,…,lₙ=tₙ}
              → {l₁=v₁,…,lⱼ=tⱼ′,…,lₙ=tₙ} (E-Rcd)
            （j 左侧皆为值，右侧为任意项）
对每个 i 有 Γ ⊢ tᵢ : Tᵢ
      ⇒ Γ ⊢ {l₁=t₁,…,lₙ=tₙ} : {l₁:T₁,…,lₙ:Tₙ}       (T-Rcd)
Γ ⊢ t₁ : {l₁:T₁,…,lₙ:Tₙ} ⇒ Γ ⊢ t₁.lⱼ : Tⱼ           (T-Proj)
```
#align(center)[图 11-7　记录]
]

图 11-7 给出记录的规则。值得一提的只有 E-ProjRcd，因为它用了稍欠形式化的约定。这条规则的意思是：若 `{l₁=v₁,…,lₙ=vₙ}` 为记录，$l_j$ 是其第 $j$ 个字段的标签，则对 $l_j$ 的投影一步求值为第 $j$ 个值 $v_j$。把规则写得更显式可以消除这一约定（以及 E-ProjTuple 的类似约定），但可读性上的代价相当高。

*11.8.1　习题〔★，↛〕*　把 E-ProjRcd 写得更显式，以作比较。□

注意，两个定义左上角的特性列表都用了同一个“特性符号” `{}`。实际上，只要允许标签既取字母标识符又取自然数，就能把元组作为记录的特例。然后，若记录第 $i$ 个字段的标签恰为 $i$，就省去标签。例如把 `{Bool,Nat,Bool}` 视为 `{1:Bool,2:Nat,3:Bool}` 的缩写。（这一约定实际上容许混合命名字段和位置字段，比如用 `{a:Bool,Nat,c:Bool}` 简写 `{a:Bool,2:Nat,c:Bool}`，尽管实践中大概用处不大。）许多语言用不同记号区分元组与记录还有一个更实际的理由，即编译器以不同方式实现它们。

程序设计语言处理记录字段次序的方式各不相同。在许多语言中，记录值和记录类型的字段次序都不影响含义。即 `{partno=5524,cost=30.27}` 与 `{cost=30.27,partno=5524}` 含义和类型相同，类型可写成 `{partno:Nat,cost:Float}`，也可写成 `{cost:Float,partno:Nat}`。我们选另一种做法，将二者看成不同记录值，分别具有上述两种类型。第 15 章将通过引入子类型关系，采用较宽松的次序观点，使两种类型等价（各为对方的子类型），让一种类型的项能出现在期待另一种类型的任意上下文中。（有子类型时，有序记录与无序记录之间的选择对性能有重要影响，详见 §15.6。不过一旦决定使用无序记录，是从一开始就把记录视为无序，还是把字段原初地看成有序、再用规则允许忽略次序，纯属口味问题。我们采用后一种方法，便于讨论两种变体。）

*11.8.2　习题〔★★★〕*　在上面对记录的表述中，投影一次只取出一个字段。许多高级语言还提供*模式匹配*语法，一次取出全部字段，让某些程序写得简洁得多。模式通常还可以嵌套，方便从复杂的嵌套数据结构中提取各部分。

可以为带记录的无类型 λ 演算增添简单的模式匹配，只需加一个新的语法类别“模式”，并在项的语法中增添一项（模式匹配构造本身），见图 11-8。

#block(breakable: false)[
```
→ {} let p（无类型）　扩展图 11-7 与图 11-4
模式 p ::= x | {l₁=p₁,…,lₙ=pₙ}              变量模式、记录模式
项 t ::= … | let p=t in t                   模式绑定
匹配
match(x,v) = [x ↦ v]                        (M-Var)
对每个 i，match(pᵢ,vᵢ) = σᵢ
 ⇒ match({l₁=p₁,…,lₙ=pₙ},{l₁=v₁,…,lₙ=vₙ})
     = σ₁ ∘ … ∘ σₙ                          (M-Rcd)
求值
let p=v₁ in t₂ → match(p,v₁) t₂             (E-LetV)
t₁ → t₁′ ⇒ let p=t₁ in t₂ → let p=t₁′ in t₂   (E-Let)
```
#align(center)[图 11-8　无类型记录模式]
]

模式匹配的计算规则推广了图 11-4 中的 let 绑定规则。给定模式 $p$ 与值 $v$，辅助“匹配”函数或者失败（表示 $v$ 不匹配 $p$），或者返回一个代换，将 $p$ 中出现的变量映到 $v$ 的相应部分。例如 `match({x,y},{5,true})` 返回 `[x ↦ 5,y ↦ true]`，`match(x,{5,true})` 返回 `[x ↦ {5,true}]`，而 `match({x},{5,true})` 失败。E-LetV 使用 match 为 $p$ 的变量算出合适的代换。

match 本身由另一组推理规则定义。M-Var 说，变量模式总是成功，并返回把该变量映到被匹配的整个值的代换。M-Rcd 说，要使记录模式与有相同长度、相同标签的记录值匹配，分别把每个子模式 $p_i$ 与对应值 $v_i$ 匹配，得到代换 $sigma_i$，再将这些代换复合起来。（要求一个变量在模式中至多出现一次，故此处代换的复合就是它们的并。）

说明如何为这个系统添加类型。

+ 给出 *pattern typing* 的规则，并为引入模式的 `let` 写出相应的类型规则（可以按需要修改语法）。
+ 为整个演算勾勒类型保持性与进展性的证明。（无需写出完整证明，只须按适当顺序陈述所需的引理。）□

== 11.9　和类型 <tapl-11-9>

许多程序需要处理由不同种类的值构成的集合。例如二叉树的节点可以是叶子，也可以是有两个子节点的内部节点。类似地，列表单元可以是 nil，或是携带头和尾的 cons 单元。#footnote[这些例子与变体类型在实际中的大部分用途一样，还涉及递归类型，例如列表的尾部本身又是列表。第 20 章将回到递归类型。]编译器中抽象语法树的节点可以代表变量、抽象、应用等等。支持这种编程方式的类型论机制叫作*变体类型*。

在 §11.10 全面引入变体前，先考察更简单的*二元和类型*。和类型描述从恰好两个给定类型中取出的值。例如，假设用类型
```
PhysicalAddr = {firstlast:String, addr:String};
VirtualAddr = {name:String, email:String};
```
表示不同的通讯录记录。若想统一操作两种记录（例如构造同时含有两类记录的列表），可以引入和类型#footnote[`fullsimple` 实际支持的是下节所述的更一般的变体，并未单独提供这里讨论的二元和构造。]
```
Addr = PhysicalAddr + VirtualAddr;
```
它的每个元素或者来自 `PhysicalAddr`，或者来自 `VirtualAddr`。

通过给分量类型 `PhysicalAddr` 与 `VirtualAddr` 的元素加标签来创建该类型的元素。例如若 `pa` 是 `PhysicalAddr`，则 `inl pa` 是 `Addr`。（标签名 `inl`、`inr` 来自把它们看成如下函数的想法，
```
inl : PhysicalAddr → PhysicalAddr+VirtualAddr
inr : VirtualAddr  → PhysicalAddr+VirtualAddr
```
把两种地址的元素分别“注入”和类型 `Addr` 的左、右分量。不过在我们的表述中，它们作为基本构造处理。）

一般而言，$T_1+T_2$ 的每个值都属于两种情形之一。它或者是带 `inl` 标签的 $T_1$ 值，或者是带 `inr` 标签的 $T_2$ 值。

为了使用和类型的元素，引入 `case` 构造，让我们区分某个值来自和的左支还是右支。例如，从 `Addr` 提取姓名可以写成
```
getName = λa:Addr.
  case a of
    inl x ⇒ x.firstlast
  | inr y ⇒ y.name;
```
参数 `a` 若是标为 `inl` 的 `PhysicalAddr`，case 就选择第一支，把变量 `x` 绑定到该 `PhysicalAddr`；第一支的体随后从 `x` 取出 `firstlast` 字段并返回。类似地，若 `a` 是标为 `inr` 的 `VirtualAddr` 值，就选第二支，返回它的 `name` 字段。因此整个 `getName` 的类型是 `Addr→String`。

#block(breakable: false)[
*→ `+`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | inl t | inr t | case t of inl x⇒t | inr x⇒t
值 v ::= … | inl v | inr v                 左、右标记值
类型 T ::= … | T+T                         和类型
求值（令 B 表示分支 inl x₁⇒t₁ | inr x₂⇒t₂）
case (inl v₀) of B → [x₁ ↦ v₀]t₁                    (E-CaseInl)
case (inr v₀) of B → [x₂ ↦ v₀]t₂                    (E-CaseInr)
t₀ → t₀′  ⇒ case t₀ of B → case t₀′ of B            (E-Case)
t₁ → t₁′  ⇒ inl t₁ → inl t₁′                        (E-Inl)
t₁ → t₁′  ⇒ inr t₁ → inr t₁′                        (E-Inr)
赋型
Γ ⊢ t₁ : T₁ ⇒ Γ ⊢ inl t₁ : T₁+T₂                    (T-Inl)
Γ ⊢ t₁ : T₂ ⇒ Γ ⊢ inr t₁ : T₁+T₂                    (T-Inr)
Γ ⊢ t₀ : T₁+T₂, Γ,x₁:T₁ ⊢ t₁ : T, Γ,x₂:T₂ ⊢ t₂ : T
            ⇒ Γ ⊢ case t₀ of B : T                  (T-Case)
```
#align(center)[图 11-9　和类型]
]

图 11-9 将上述直观形式化。给项的语法加上左右注入和 case 构造，给类型加上和构造子。求值方面，case 有两条“β 归约”规则，分别处理第一个子项已归约为 `inl v₀` 或 `inr v₀` 的情形。两种情形都选择相应分支体，并用 $v_0$ 替换绑定变量。其余求值规则负责在 case 的第一个子项中及 `inl`、`inr` 标签之下求值。

加标签的类型规则很直接：为证明 `inl t₁` 具有和类型 $T_1+T_2$，只需证明 $t_1$ 属于左加项 $T_1$，对 `inr` 类似。对 case，先检查第一个子项有和类型 $T_1+T_2$，然后分别假设各分支绑定的变量 $x_1,x_2$ 具有类型 $T_1,T_2$，检查两个体 $t_1,t_2$ 具有同一结果类型 $T$。整个 case 的结果类型即 $T$。与前面各定义的约定一样，图 11-9 未显式说明变量 $x_1,x_2$ 的作用域是各自的分支体 $t_1,t_2$，但从 T-Case 扩充上下文的方式就可读出这一点。

*11.9.1　习题〔★★〕*　注意 case 的类型规则与图 8-1 的 if 规则的相似之处。可以把 if 看作不向分支传递任何信息的退化 case。用和类型与 `Unit` 将 `true`、`false` 和 `if` 定义为派生形式，以形式化这一直觉。□

=== 和类型与类型唯一性

在纯 $lambda_arrow$ 演算中，typing relation 的大多数性质（参见 §9.3）都能扩展到带和类型的系统，但一项重要性质失效，即类型唯一性定理（9.3.3）。困难来自标签构造 `inl` 和 `inr`。例如 T-Inl 表明，一旦证明 $t_1$ 属于 $T_1$，对*任意*类型 $T_2$，都能推出 `inl t₁` 属于 $T_1+T_2$。因此能同时推出 `inl 5 : Nat+Nat` 和 `inl 5 : Nat+Bool`（以及无穷多个其他类型）。类型不唯一意味着不能像对迄今的各项特性那样，仅仅“从下往上读规则”就构造出类型检查算法。现在有几种选择。

+ 可以把类型检查算法变复杂，让它设法“猜测” $T_2$ 的取值。具体而言，先让 $T_2$ 保持未定，以后再尝试发现这里应填的类型。第 22 章讨论 type reconstruction 时将详述这种技术。
+ 可以细化类型语言，使 $T_2$ 的所有可能取值能以某种方式统一表示。第 15 章讨论子类型时考察这一选项。
+ 可以要求程序员显式标注所指的类型 $T_2$。这一替代方案最为简单，而且实践上没有乍看之下那么不切实际，因为在完整的语言设计中，显式标注往往能“搭载”于其他语言构造上，基本不露痕迹（下一节再谈）。目前选用此法。

#block(breakable: false)[
```
→ +　相对图 11-9 的改动
项 t ::= … | inl t as T | inr t as T
值 v ::= … | inl v as T | inr v as T
令 B 为 inl x₁⇒t₁ | inr x₂⇒t₂
case (inl v₀ as T₀) of B → [x₁ ↦ v₀]t₁              (E-CaseInl)
case (inr v₀ as T₀) of B → [x₂ ↦ v₀]t₂              (E-CaseInr)
t₁ → t₁′ ⇒ inl t₁ as T₂ → inl t₁′ as T₂             (E-Inl)
t₁ → t₁′ ⇒ inr t₁ as T₂ → inr t₁′ as T₂             (E-Inr)
Γ ⊢ t₁ : T₁ ⇒ Γ ⊢ inl t₁ as T₁+T₂ : T₁+T₂           (T-Inl)
Γ ⊢ t₁ : T₂ ⇒ Γ ⊢ inr t₁ as T₁+T₂ : T₁+T₂           (T-Inr)
```
#align(center)[图 11-10　和类型（类型唯一）]
]

图 11-10 给出相对图 11-9 所需的扩展。将 `inl t` 或 `inr t` 写成 `inl t as T` 或 `inr t as T`，$T$ 指定希望被注入元素所属的整个和类型。T-Inl 与 T-Inr 检查被注入的项确实属于相应分量后，把声明的和类型用作注入的类型。（为避免在语法中反复写 $T_1+T_2$，规则允许注入标注是任意类型 $T$。类型规则保证，只要注入良类型，标注就必是和类型。）类型标注的语法有意让人联想到 §11.4 的 type ascription。实际上，可把这些标注看作语法强制要求的 type ascription。

== 11.10　变体 <tapl-11-10>

正如积可以推广到带标签的记录，二元和可以推广到带标签的变体。把 $T_1+T_2$ 换成 `<l₁:T₁,l₂:T₂>`，其中 $l_1,l_2$ 是变体的标签。把 `inl t as T₁+T₂` 换成 `<l₁=t> as <l₁:T₁,l₂:T₂>`。case 分支也改用对应和类型的标签。于是上一节的地址示例成为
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
变体的形式定义见图 11-11。与 §11.8 的记录一样，这里变体类型中标签的次序具有意义。

#block(breakable: false)[
*→ `<>`　扩展 $lambda_arrow$（图 9-1）*
```
令 B 为各分支 <lᵢ=xᵢ>⇒tᵢ（i=1,…,n），V 为 <l₁:T₁,…,lₙ:Tₙ>。
项 t ::= … | <l=t> as T | case t of B        加标签、分类讨论
值 v ::= … | <l=v> as T                     带标签的值
类型 T ::= … | <l₁:T₁,…,lₙ:Tₙ>               变体类型
case (<lⱼ=vⱼ> as T) of B → [xⱼ ↦ vⱼ]tⱼ       (E-CaseVariant)
t₀ → t₀′ ⇒ case t₀ of B → case t₀′ of B     (E-Case)
tᵢ → tᵢ′ ⇒ <lᵢ=tᵢ> as T → <lᵢ=tᵢ′> as T     (E-Variant)
Γ ⊢ tⱼ : Tⱼ ⇒ Γ ⊢ <lⱼ=tⱼ> as V : V           (T-Variant)
Γ ⊢ t₀ : V，对每个 i 有 Γ,xᵢ:Tᵢ ⊢ tᵢ : T
           ⇒ Γ ⊢ case t₀ of B : T            (T-Case)
```
#align(center)[图 11-11　变体#footnote[译注：原图漏列了变体值的语法，这里据作者勘误补上。]]
]

=== 可选值

与变体有关的一种很有用的编程惯用法是*可选值*。例如类型
```
OptionalNat = <none:Unit, some:Nat>;
```
的元素是带 `none` 标签的平凡单元值，或是带 `some` 标签的数。换言之，`OptionalNat` 同构于给 `Nat` 增添一个专门表示缺失的值 `none` 后的类型。例如
```
Table = Nat→OptionalNat;
```
可表示从自然数到自然数的偏映射。映射的定义域是所有结果形如 `<some=n>` 的输入构成的集合。空表
```
emptyTable = λn:Nat. <none=unit> as OptionalNat;
▶ emptyTable : Table
```
是对每个输入都返回 none 的常函数。构造子
```
extendTable =
  λt:Table. λm:Nat. λv:Nat.
    λn:Nat. if equal n m then <some=v> as OptionalNat
            else t n;
▶ extendTable : Table → Nat → Nat → Table
```
接收一张表，添加（或覆盖）一个把输入 $m$ 映到输出 `<some=v>` 的条目。（`equal` 的定义见习题 11.11.1 的解答，原书第 510 页。）

用 case 包住查表表达式，就能使用从 `Table` 查询所获的结果。例如查表 $t$ 中键 5 的条目，可以写
```
x = case t(5) of
      <none=u> ⇒ 999
    | <some=v> ⇒ v;
```
从而当 $t$ 在 5 上无定义时，将 999 作为 $x$ 的默认值。

许多语言内建支持可选值。例如 OCaml 预定义了类型构造子 `option`，典型的 OCaml 程序中许多函数都返回可选值。C、C++ 与 Java 等语言中的空值实际上也是一种变相的可选值。这些语言中类型为 $T$ 的变量（其中 $T$ 是“引用类型”，即在堆上分配的东西）实际可以包含特殊值 null，也可以是指向 $T$ 值的指针。也就是说，这种变量的类型实际是 `Ref(Option(T))`，其中 `Option(T)=<none:Unit,some:T>`。第 13 章详细讨论 `Ref` 构造子。

=== 枚举

变体类型的两个“退化情形”颇为实用，值得特别一提，即枚举类型与单字段变体。

*枚举类型*（或称*枚举*）就是各标签所对应的字段类型均为 `Unit` 的变体类型。例如表示一周各工作日的类型可以定义为
```
Weekday = <monday:Unit, tuesday:Unit, wednesday:Unit,
           thursday:Unit, friday:Unit>;
```
这种类型的元素是 `<monday=unit> as Weekday` 这样的项。由于 `Unit` 只有 `unit` 这一个成员，`Weekday` 恰好有五个值，与各工作日一一对应。可用 case 定义作用于枚举的计算。
```
nextBusinessDay = λw:Weekday.
  case w of <monday=x>    ⇒ <tuesday=unit> as Weekday
          | <tuesday=x>   ⇒ <wednesday=unit> as Weekday
          | <wednesday=x> ⇒ <thursday=unit> as Weekday
          | <thursday=x>  ⇒ <friday=unit> as Weekday
          | <friday=x>    ⇒ <monday=unit> as Weekday;
```
显然，我们所用的具体语法并不十分适合读写此类程序。从 Pascal 起，有些语言为声明和使用枚举提供专门语法。另一些语言，如 ML（参见原书第 141 页），则把枚举处理为变体的特例。

=== 单字段变体

另一个有趣的特例是只有一个标签 $l$ 的变体类型：
```
V = <l:T>;
```
乍看用途好像有限，毕竟 $V$ 的元素与字段类型 $T$ 的元素一一对应，$V$ 的每个成员都具有 `<l=t>` 的形式，其中 $t : T$。重要之处在于，若不先拆包，就无法对 $V$ 的元素使用 $T$ 上惯常的操作。因此不会意外把 $V$ 错当成 $T$。

例如，假设要写一个用多种货币进行财务计算的程序，其中可能有美元与欧元之间的转换函数。若两者都用 `Float` 表示，则函数可能写成
```
dollars2euros = λd:Float. timesfloat d 1.1325;
▶ dollars2euros : Float → Float
euros2dollars = λe:Float. timesfloat e 0.883;
▶ euros2dollars : Float → Float
```
其中 `timesfloat : Float→Float→Float` 计算浮点乘法。从美元金额
```
mybankbalance = 39.50;
```
出发，先转成欧元再转回美元可写成
```
euros2dollars (dollars2euros mybankbalance);
▶ 39.49990125 : Float
```
这样完全说得通。但也很容易作出全无意义的运算，比如把银行余额连续转换成欧元两次：
```
dollars2euros (dollars2euros mybankbalance);
▶ 50.660971875 : Float
```
金额全部用浮点数表示，类型系统无法防范这种错误。不过，若把美元与欧元定义为不同变体类型（底层表示均为浮点数）
```
DollarAmount = <dollars:Float>;
EuroAmount = <euros:Float>;
```
就能定义只接收正确货币金额的安全转换函数。
```
dollars2euros = λd:DollarAmount.
  case d of <dollars=x> ⇒ <euros = timesfloat x 1.1325> as EuroAmount;
▶ dollars2euros : DollarAmount → EuroAmount
euros2dollars = λe:EuroAmount.
  case e of <euros=x> ⇒ <dollars = timesfloat x 0.883> as DollarAmount;
▶ euros2dollars : EuroAmount → DollarAmount
```
现在类型检查器能跟踪计算所使用的货币，并提示如何解释最终结果：
```
mybankbalance = <dollars=39.50> as DollarAmount;
euros2dollars (dollars2euros mybankbalance);
▶ <dollars=39.49990125> as DollarAmount : DollarAmount
```
再写出无意义的二次转换，类型不匹配，程序就会被正确地拒绝。
```
dollars2euros (dollars2euros mybankbalance);
▶ Error: parameter type mismatch
```

=== 变体与数据类型

形如 `<l₁:T₁,…,lₙ:Tₙ>` 的变体类型 $T$ 大致类似于以下 ML 数据类型。#footnote[为与实现章节一致，本节使用 OCaml 的数据类型具体语法。数据类型起源于早期的 ML 方言，在 Standard ML 及 Haskell 等 ML 近亲中也有基本相同的形式。可以说，数据类型与模式匹配是这些语言在日常编程中最实用的优点之一。]
```
type T = l₁ of T₁ | l₂ of T₂ | … | lₙ of Tₙ
```
不过，有几点差异值得留意。

+ 有个细小却可能令人困惑的问题，即我们对标识符大小写的约定不同于 OCaml。在 OCaml 中，类型须以小写字母开头，数据类型构造子（这里称为标签）以大写字母开头，所以上面的声明严格说应写 `type t = L₁ of t₁ | … | Lₙ of tₙ`。为免项 $t$ 和类型 $T$ 混淆，以下仍沿用本书的约定。
+ 最有意思的区别在于，在 OCaml 中用构造子 $l_i$ 将 $T_i$ 的元素注入数据类型 $T$ 时，无需类型标注，只写 `lᵢ(t)` 即可。OCaml 之所以能如此做且保持类型唯一，是因为 $T$ 必须先声明后使用，且同一作用域中声明的其他数据类型不能使用 $T$ 中的标签。于是检查器看到 `lᵢ(t)` 时，就知道标注只能是 $T$，实际上标注“藏”在标签自身之中。这一技巧消除了大量多余标注，但也招致用户的一些抱怨，因为至少在同一模块内不同数据类型无法共用标签。第 15 章将介绍另一种没有这个缺点的省略标注方式。
+ OCaml 的另一项方便技巧是，若数据类型定义中某标签关联的类型只是 `Unit`，可以将它完全省略。例如枚举可写成
  ```
  type Weekday = monday | tuesday | wednesday | thursday | friday
  ```
  取代下面的长写法。
  ```
  type Weekday = monday of Unit | tuesday of Unit | wednesday of Unit
               | thursday of Unit | friday of Unit
  ```
  类似地，标签 `monday` 自身即可视为 `Weekday` 的值，无需将它应用于平凡值 `unit`。
+ 最后，OCaml 的数据类型实际上将变体类型和若干额外特性捆绑起来，后续各章将分别考察它们。
  - 数据类型的定义可以递归，即被定义的类型可以出现在定义体中。例如，在自然数列表的标准定义中，带 `cons` 标签的值是一对值，第二个元素又是 `NatList`。
    ```
    type NatList = nil | cons of Nat * NatList
    ```
  - OCaml 数据类型可以用类型变量参数化，例如列表数据类型的一般定义。
    ```
    type 'a List = nil | cons of 'a * 'a List
    ```
    从类型论角度，`List` 可以看作一种函数，称为*类型算子*，将 `'a` 的每种选择映到具体数据类型，如 `Nat` 映到 `NatList` 等。类型算子是第 29 章的主题。

=== 变体作为不交并

和类型与变体类型有时称为*不交并*。$T_1+T_2$ 是 $T_1$ 和 $T_2$ 的“并”，因为其元素包括二者的所有元素。这一并“不交”，因为二者的元素集在合并前分别打上 `inl` 或 `inr` 标签，使并中的任何给定元素究竟来自哪一边总是明确的。“并类型”一词也用来指没有标签的（非不交的）并类型，见 §15.7。

=== Dynamic 类型

即使在静态类型语言中，也常需处理编译时无法确定其类型的数据。特别是在数据的存续跨越多台机器或跨越编译器的多次运行时，例如数据存放在外部文件系统、数据库中或通过网络传播时，就会出现这种情形。为安全地处理这类数据，许多语言提供在运行时检查值的类型的设施。

一种颇有吸引力的方法是引入类型 `Dynamic`，其值是由值 $v$ 和类型标签 $T$ 组成的序对，其中 $v$ 的类型为 $T$。用显式标签构造建立 `Dynamic` 的实例，再用类型安全的 `typecase` 构造检查它们。实际上，可以将 `Dynamic` 看作以类型作标签的无限不交并。见 Gordon（约 1980）、Mycroft（1983）、Abadi、Cardelli、Pierce 与 Plotkin（1991b）、Leroy 与 Mauny（1991）、Abadi、Cardelli、Pierce 与 Rémy（1995）以及 Henglein（1994）。

== 11.11　一般递归 <tapl-11-11>

大多数程序设计语言的另一种设施是定义递归函数。我们已看到（第 5 章，原书第 65 页），在无类型 λ 演算中，可以借助 `fix` 组合子定义这类函数。

有类型的环境下也能用类似的方法。例如下面的 `iseven` 在实参为偶数时返回 `true`，否则返回 `false`。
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
直观地说，传给 `fix` 的高阶函数 `ff` 是 `iseven` 的*生成器*。若把 `ff` 应用于一个函数 `ie`，它在某个数 $n$ 以内近似 `iseven` 的预期行为（即对小于等于 $n$ 的输入给出正确结果），则返回对 `iseven` 更好的近似，即在 $n+2$ 以内都给出正确结果的函数。把 `fix` 应用于这个生成器得到其*不动点*，即对所有输入 $n$ 都给出预期行为的函数。

不过，这里与无类型情形存在重要差异：`fix` 本身在简单类型 λ 演算中无法定义。第 12 章将看到，任何可能导致非终止计算的表达式都无法仅靠简单类型赋型。#footnote[在后面的第 13 章和第 20 章中，我们将看到简单类型的一些扩展能够恢复在系统内部定义 `fix` 的能力。] 因此，直接把 `fix` 加作新原语，用求值规则模仿无类型 `fix` 组合子的行为，并以类型规则刻画其预期用途。图 11-12 列出这些规则。（`letrec` 缩写稍后讨论。）

带数与 `fix` 的简单类型 λ 演算长期以来深受程序设计语言研究者喜爱，被用作实验对象，因为它是出现完全抽象（Plotkin，1977；Hyland 与 Ong，2000；Abramsky、Jagadeesan 与 Malacaria，2000）等一系列微妙语义现象的最简单语言。它常称为 PCF。

#block(breakable: false)[
*→ `fix`　扩展 $lambda_arrow$（图 9-1）*
```
项 t ::= … | fix t                                   t 的不动点
fix (λx:T₁.t₂) → [x ↦ (fix (λx:T₁.t₂))]t₂           (E-FixBeta)
t₁ → t₁′  ⇒ fix t₁ → fix t₁′                         (E-Fix)
Γ ⊢ t₁ : T₁→T₁  ⇒ Γ ⊢ fix t₁ : T₁                   (T-Fix)
letrec x:T₁=t₁ in t₂ ≝ let x=fix (λx:T₁.t₁) in t₂
```
#align(center)[图 11-12　一般递归]
]

*11.11.1　习题〔★★〕*　用 `fix` 定义 `equal`、`plus`、`times` 和 `factorial`。□

我们通常用 `fix` 构造函数，此时生成器接收函数，也返回函数。不过，T-Fix 中的 $T_1$ 可以是任意类型。这种额外能力有时很有用。例如，让生成器接收由若干函数组成的记录，再返回同类型的记录。它的不动点便可同时给出一组相互递归的函数。下面 `iseven` 的实现用到辅助函数 `isodd`。两者定义为一个记录的字段，而这个记录的定义对一个记录 `ieio` 作了抽象，`iseven` 和 `isodd` 的体通过它的各个分量进行递归调用。
```
ff = λieio:{iseven:Nat→Bool, isodd:Nat→Bool}.
       {iseven = λx:Nat. if iszero x then true
                          else ieio.isodd (pred x),
        isodd = λx:Nat. if iszero x then false
                         else ieio.iseven (pred x)};
▶ ff : {iseven:Nat→Bool,isodd:Nat→Bool} →
       {iseven:Nat→Bool,isodd:Nat→Bool}
```
函数 `ff` 的不动点是含两个函数的记录。
```
r = fix ff;
▶ r : {iseven:Nat→Bool,isodd:Nat→Bool}
```
投影第一个分量，得到 `iseven` 本身。
```
iseven = r.iseven;
▶ iseven : Nat → Bool
iseven 7;
▶ false : Bool
```

能对任意 $T$ 求 $T -> T$ 型函数的不动点，有一些出人意料的后果。特别是，这意味着每个类型都有居留项，即总能写出具有该类型的闭项。注意对每种类型 $T$，都可以定义函数
```
diverge_T = λ_:Unit. fix (λx:T.x);
▶ diverge_T : Unit → T
```
把 `diverge_T` 应用于单元值 `unit`，就会得到不终止的求值序列，其中反复应用 E-FixBeta，每次都得到同一个项。即对每个类型 $T$，项 `diverge_T unit` 是 $T$ 中一个未定义的元素。

最后还可作一项改进，常常我们希望将变量绑定到递归定义的结果，为这个常见情形引入更方便的具体语法即可。在大多数高级语言中，上文 `iseven` 的第一个定义大致可写成
```
letrec iseven : Nat→Bool =
  λx:Nat. if iszero x then true
          else if iszero (pred x) then false
          else iseven (pred (pred x))
in iseven 7;
▶ false : Bool
```
递归绑定构造 `letrec` 容易定义为派生形式。
```
letrec x:T₁=t₁ in t₂ ≝ let x = fix (λx:T₁.t₁) in t₂
```

*11.11.2　习题〔★〕*　用 `letrec` 代替 `fix`，重写你在习题 11.11.1 中给出的 `plus`、`times` 和 `factorial` 定义。□

关于不动点算子的更多信息见 Klop（1980）与 Winskel（1993）。

== 11.12　列表 <tapl-11-12>

到目前为止看到的类型特性可分为两类，即 `Bool`、`Unit` 等基类型，以及 →、× 等从已有类型构建新类型的类型构造子。另一个有用的类型构造子是 `List`。对每种类型 $T$，`List T` 描述元素取自 $T$ 的有限列表。

图 11-13 汇总列表的语法、语义与类型规则。除语法差异（用 `List T` 代替 `T list` 等）及我们给所有语法形式都加上显式类型标注以外，#footnote[这些显式标注多半可以省去（习题〔★，↛〕：哪些不能省？）。这里保留它们，是为了便于与 §23.4 的列表编码比较。]它们与 ML 及其他函数式语言中的列表基本相同。元素类型为 $T$ 的空列表写作 `nil[T]`。将 $T$ 型新元素 $t_1$ 加到列表 $t_2$ 前面，写为 `cons[T] t₁ t₂`。列表 $t$ 的头和尾分别写作 `head[T] t`、`tail[T] t`。布尔谓词 `isnil[T] t` 当且仅当 $t$ 为空时给出 `true`。#footnote[为简洁起见，这里采用 head、tail、isnil 的表示方法。从语言设计角度，把列表当作数据类型，用 case 表达式拆解也许更好，因为这样能把更多编程错误作为类型错误捕获。]

*11.12.1　习题〔★★★〕*　核实带布尔值与列表的简单类型 λ 演算满足进展定理与保持定理。□

*11.12.2　习题〔★★〕*　这里列表的表述带了很多实际上并不需要的标注，因为类型规则容易从上下文中推导出它们。可以删除所有类型标注吗？□

#block(breakable: false)[
*→ B List　扩展带布尔值（图 8-1）的 $lambda_arrow$（图 9-1）*
```
项 t ::= … | nil[T] | cons[T] t t | isnil[T] t | head[T] t | tail[T] t
             空列表、列表构造、判空、表头、表尾
值 v ::= … | nil[T] | cons[T] v v
类型 T ::= … | List T
求值
t₁ → t₁′ ⇒ cons[T] t₁ t₂ → cons[T] t₁′ t₂            (E-Cons1)
t₂ → t₂′ ⇒ cons[T] v₁ t₂ → cons[T] v₁ t₂′            (E-Cons2)
isnil[S] (nil[T]) → true                            (E-IsnilNil)
isnil[S] (cons[T] v₁ v₂) → false                    (E-IsnilCons)
t₁ → t₁′ ⇒ isnil[T] t₁ → isnil[T] t₁′                (E-Isnil)
head[S] (cons[T] v₁ v₂) → v₁                        (E-HeadCons)
t₁ → t₁′ ⇒ head[T] t₁ → head[T] t₁′                  (E-Head)
tail[S] (cons[T] v₁ v₂) → v₂                        (E-TailCons)
t₁ → t₁′ ⇒ tail[T] t₁ → tail[T] t₁′                  (E-Tail)
赋型
Γ ⊢ nil[T₁] : List T₁                               (T-Nil)
Γ ⊢ t₁ : T₁, Γ ⊢ t₂ : List T₁
    ⇒ Γ ⊢ cons[T₁] t₁ t₂ : List T₁                  (T-Cons)
Γ ⊢ t₁ : List T₁₁ ⇒ Γ ⊢ isnil[T₁₁] t₁ : Bool         (T-Isnil)
Γ ⊢ t₁ : List T₁₁ ⇒ Γ ⊢ head[T₁₁] t₁ : T₁₁           (T-Head)
Γ ⊢ t₁ : List T₁₁ ⇒ Γ ⊢ tail[T₁₁] t₁ : List T₁₁      (T-Tail)
```
#align(center)[图 11-13　列表]
]
