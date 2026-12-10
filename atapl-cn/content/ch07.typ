#import "figures/rules.typ": added, derivation, grammar, infer, rule-figure, section

#let cx = math.class("relation", $attach(=, br: "ctx")$)
#let et = math.class("relation", sym.amp)
#let term = math.class("normal", $arrow.b$)
#let red = math.class("relation", $arrow.r.squiggly$)
#let step = math.class("relation", $-->$)
#let lolli = math.class("relation", $multimap$)
#let ex(X, T) = ${exists #X, #T}$
#let pk(S, t, E) = ${* #S, #t} "as" #E$
#let unpk(X, x, v, t) = $"let" {* #X, #x} = #v "in" #t$
#let lett(x, t1, t2) = $"let" #x = #t1 "in" #t2$
#let fun(f, x, T1, t, T2) = $"fun" #f (#x : #T1) = #t : #T2$
#let rcd(..fs) = ${#fs.pos().join($, $)}$
#let Int = $"Int"$
#let Bool = $"Bool"$
#let Gnd = $"Gnd"$
#let Id = $"Id"$
#let tf = $"true"$
#let ff = $"false"$
#let ftv = $"ftv"$
#let fv = $"fv"$
#let Typeof = $"Typeof"$
#let eqn(n, body) = math.equation(block: true, numbering: _ => "(" + n + ")", body)
#let ii = $""^(i in 1..n)$
#let ciu = math.class("relation", $attach(=, br: "ciu")$)
#let R = $cal(R)$
#let Rel(r) = $tack t #r t' : T$
#let Term = $"Term"$
#let Val = $"Val"$
#let Stack = $"Stack"$
#let TRel = $"TRel"$
#let VRel = $"VRel"$
#let SRel = $"SRel"$
#let Typ = $"Typ"$
#let funr = $"fun"$
#let rv = $overline(r)$
#let Dl = math.class("relation", $Delta$)
#let st = $""^(s t)$
#let vst = $""^(v s t)$
#let IdG = $"Id"_Gnd$
#let iff = math.class("relation", $<==>$)
#let sb(x, v) = $[#x |-> #v]$

= 第 7 章　有类型操作推理 <atapl-7>

#align(right)[_Andrew Pitts_]

本章的目的是通过例子说明一些推理程序等价性的方法，这些方法直接基于所讨论的程序设计语言的类型系统和操作语义。我们将集中讨论推理抽象数据类型的表示之间的等价性的方法。这提供了一个绝佳的例子：既容易理解这样的方法为什么有用，同时，为了在存在不终止和递归的情况下得到可靠的推理原则，又必须解决一些不平凡的问题。我们不只处理抽象数据类型，而是要涵盖完整的存在类型，所用的程序设计语言把 ML 的一个纯片段（包括记录和递归函数）与 System F 结合在一起。

== 7.1　引言 <atapl-7-1>

正如 TAPL 第 24 章所解释的，涉及存在量化类型变量的类型系统，为解释和联系程序设计语言中与信息隐藏有关的各种特性提供了有用的基础。要确立信息隐藏的这类类型论解释的性质，需要一个关于存在类型表达式的语义等价理论。在这方面，涉及表达式之间的以类型为索引的关系族的方法已被证明非常有用。对有类型演算的关系性质的研究，可以追溯到 Plotkin（1973）和 Statman（1985）中针对简单类型 λ 演算的逻辑关系（第 6 章中讨论过），以及 Reynolds（1983）中针对多态类型的关系参数性概念。与本章所考虑的例子更相关的，是 Mitchell 的一条原则，它用两个实现之间存在模拟关系来确立涉及高阶函数和抽象数据类型的不同实现的程序的指称等价（Mitchell，1991a）。Plotkin 和 Abadi（1993）把这一原则加以推广，使之涵盖 Girard–Reynolds 多态 λ 演算的所有（可能是非直谓的）存在类型。

这些工作的一个特点是，它们为程序设计语言的指称模型发展证明原则。这样的原则与程序的操作行为之间的关联，依赖于联系操作语义和指称语义的“吻合度”结果（有些已发表，有些没有）。上述工作的另一个特点是，它们不处理一般递归定义的使用；因此所考虑的语言都不是图灵完备的。学界流传着这样一个共识：存在类型上指称相等的证明原则，若以某些模拟关系的存在来表述，那么只要对关系的概念施加某些可容许性条件，即使有递归定义的高阶类型函数，它也依然有效。事实上，利用 Pitts（2000）中发展的定义基于操作的逻辑关系的技术，我们将在本章中看到：对关系的适当的可容许性条件，以及存在类型上操作等价的相应证明原则，可以直接而且相当简单地用一个把存在类型与递归定义的高阶函数结合起来的程序设计语言的语法和操作语义来表述。我们所用的程序设计语言把 ML 的一个纯片段（包括记录和递归函数）与 Girard（1972）和 Reynolds（1974）的多态 λ 演算结合在一起。

== 7.2　概览 <atapl-7-2>

为了充分利用本章，你应当对 TAPL 第 23 和 24 章有一定的了解。本章的材料在技术上相当错综复杂（特别是 §7.6 中逻辑关系的定义和性质），很容易只见树木不见森林。所以下面先给出本章的一个概览。

*程序的等价*　程序设计语言形式语义的一个应用，是用数学上精确的定义说明：一个程序与另一个程序语义相等，究竟是什么意思。本章使用操作语义，并讨论一个称为*上下文等价*的程序等价概念（§7.5）。

*外延性原则*　要对程序等价进行推理，先确立相应证明方法的有效性是有益的。最基本的方法是利用同余性质——以“等量代换等量”的方式推理——上下文等价按构造就具有这一性质。在 §7.3#footnote[原书此处误作“§7.1”。——译者注]中，我们非形式地讨论证明抽象数据类型的实现之间上下文等价的一些方法。讨论以外延性原则 7.3.6 告终。本章的一个目标，就是给出这一原则的数学上精确的表述，并确立它的有效性。

*逻辑关系*　外延性原则是用我们的示例语言的项之间的尊重类型的关系来表述的。为了精确地表述这一原则并加以证明，我们用某个“逻辑关系”（§7.6）给出上下文等价的另一种刻画。我们的语言中各种特性的组合——高阶递归函数和完全非直谓的多态类型——迫使我们使用一种定义相当困难的逻辑关系形式。第 6 章介绍了逻辑关系的另一种用法，其定义较为简单；因此，那一章为本章提供了有益的热身。

== 7.3　示例与动机 <atapl-7-3>

本节通过给出一些例子，来说明用逻辑关系推理存在类型的动机。

首先，让我们回忆 TAPL 第 24 章中涉及存在量化类型变量的表达式的语法。如果 $T$ 是一个类型表达式，$X$ 是一个类型变量，那么我们写 $ex(X, T)$ 表示相应的存在量化类型。$X$ 在 $T$ 中的自由出现在这个类型表达式中成为约束的。我们写 $sb(X, S) T$ 表示把类型 $S$ 代换 $T$ 中 $X$ 的所有自由出现的结果，必要时对约束类型变量改名以避免捕获。#footnote[在本章中，我们总是把只在绑定变量名上有区别的表达式（无论是类型还是项）视为同一。]如果 $t$ 是一个类型为 $sb(X, S) T$ 的项，那么我们可以把类型 $S$ 和项 $t$ “打包”在一起，得到具有所示存在类型的项

#eqn("7.1", $ pk(S, t, ex(X, T)) $)

为了消去这样的项，我们使用形式

#eqn("7.2", $ unpk(X, x, t_1, t_2) $)

这是一个绑定构造：类型变量 $X$ 和值变量 $x$ 在 $t_2$ 中的自由出现在该项中成为约束的。这种项的定型如下：

#pad(x: 2em)[如果 $t_1$ 的类型为 $ex(X, T)$，并且在假设变量 $x$ 的类型为 $T$ 时 $t_2$ 的类型为 $T_2$，那么_只要 $X$ 不在 $T_2$ 中自由出现_，我们就可以断定 (7.2) 中的项的类型为 $T_2$。]

（这样的规则最好用符号来表述，但我们把这一点推迟到下一节给出所用语言的形式定义时再做。）上面规则中关于 $X$ 在 $T_2$ 中自由出现的那条加了强调的限制，正是存在类型区别于以类型为索引的依赖和类型之处；在后者中，对“打包”项的类型分量和项分量都可以自由访问：关于这一点的讨论，参见 Mitchell 和 Plotkin（1988）第 474 页及以后。

由于我们希望在一个类 ML 语言的背景下考虑存在类型，我们对 (7.1) 和 (7.2) 这样的表达式采用及早求值策略。因此，为了求值前者，先把 $t$ 求值为典范形式，比如说 $v$，然后返回典范形式 $pk(S, v, ex(X, T))$；为了求值后者，先把 $t_1$ 求值为典范形式，比如说 $pk(S, v, ex(X, T))$，然后求值 $sb(X, S) sb(x, v) t_2$。

*7.3.1　例*　考虑存在量化的记录类型

```
type Counter = {∃X, {mk:X, inc:X→X, get:X→Int}}
```

其中 Int 是整数类型。类型 Counter 的值由某个类型，连同实现 mk、inc 和 get 的具有合适类型的值组成。例如

```
val counter1 = {*Int, {mk  = 0,
                       inc = λx:Int.x+1,
                       get = λx:Int.x  } as Counter
```

和

```
val counter2 = {*Int, {mk  = 0,
                       inc = λx:Int.x-1,
                       get = λx:Int.0-x } as Counter
```

都是类型 Counter 的值。项

```
let {*X,x} = counter1 in x.get(x.inc(x.mk))
let {*X,x} = counter2 in x.get(x.inc(x.mk))
```

（其中我们用语法 `r.f` 选取记录 `r` 的字段 `f`）都是类型 Int 的项，它们都求值为 1。相比之下，在项

```
let {*X,x} = counter1 in x.get(x.inc(1))
let {*X,x} = counter2 in x.get(x.inc(1))
```

中，前者求值为 2，而后者求值为 0；但在这种情况下，两个项都不是良型的。事实上，任何含有项 counter1 的出现的良型闭项，如果把这些出现替换为 counter2，都将表现出完全相同的求值行为。换言之，counter1 和 counter2 在下述意义上是等价的。□

*7.3.2　定义〔上下文等价，非形式的〕*　我们写 $t_1 cx t_2 : T$ 表示同一类型 $T$ 的两个项 $t_1$ 和 $t_2$ 是*上下文等价*的。按定义，这意味着：对于所有含有 $t_1$ 的实例的良型项 $t[t_1]$，如果 $t[t_2]$ 是把这些实例替换为 $t_2$ 所得的项，那么 $t[t_1]$ 和 $t[t_2]$ 求值时给出完全相同的可观察结果。□

这个程序等价概念假定我们已经确定了项求值的“可观察结果”的定义。它还预先假定：一个良型项的意义应当只依赖于对它求值的最终结果（如果有的话）。对于确定性的、非交互式的程序设计而言，这是合理的，即使存在带副作用的状态或抛出异常这样的计算效应，只要我们把这些效应作为求值的可观察结果的一部分即可。毫无疑问，上下文等价是文献中广泛使用的程序等价概念，也是我们在这里采用的概念。

对于例 7.3.1 中的项，有

#eqn("7.3", $ "counter1" cx "counter2" : "Counter" $)

但是 $cx$ 的定义中对所有可能的上下文 $t[-]$ 的量化，使得直接证明这一事实以及类似的事实相当困难。于是人们会问：是否存在关于上下文等价的证明原则，使得证明存在类型上的这类等价更易处理？由于给定存在类型 $ex(X, T)$ 的值 $pk(S, v, ex(X, T))$ 是由数据对 $S$ 和 $v$ 确定的，作为这种证明原则的第一次尝试，人们可能会试试逐分量的等价。第二个分量上的等价当然就意味着上下文等价；但在第一个分量上，所涉及的表达式是类型，等价应当意味着什么呢？如果我们把它取为语法同一 $=$（对我们而言，它包括绑定变量的改名），就得到如下的证明原则。#footnote[这一条以及后面关于 $ex(X, T)$ 的证明原则之所以称为*外延性原则*，是与人们熟悉的函数外延性原则相类比；这是一个方便的术语，但这种类比也许有些牵强。]

*7.3.3　原则〔∃ 类型的外延性，版本一〕*　对于存在类型 $E eq.def ex(X, T)$、类型 $T_1$、$T_2$ 以及值 $v_1$、$v_2$，若 $T_1 = T_2$ 且 $v_1 cx v_2 : sb(X, T_2) T$，则 $(pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T)$。□

原则 7.3.3 的假设太强，因而用处不大。例如，它不能用来证明 (7.3)，因为在这种情况下 $T_1 = Int = T_2$，但是

```
val v1 = {mk=0, inc=λx:Int.x+1, get=λx:Int.x}
```

和

```
val v2 = {mk=0, inc=λx:Int.x-1, get=λx:Int.0-x}
```

显然不是记录类型

$ {"mk" : Int, "inc" : Int -> Int, "get" : Int -> Int} $

的上下文等价的值（例如，当 $t[-]$ 为 $(-."inc") 0$ 时，求值 $t[v_1]$ 和 $t[v_2]$ 会得到不同的整数）。然而，如果在第二个项中使用一种正负角色互换的整数变体，它们就变得上下文等价了。这样的“整数”当然与通常的整数之间存在双射，这就引出了存在类型的外延性原则的第二个版本——其中作为类型等价概念的语法同一，被更灵活的双射概念所取代。

双射 $i : T_1 tilde.equiv T_2$ 指的是这样一个闭项 $i : T_1 -> T_2$：存在闭项 $i^(-1) : T_2 -> T_1$，它在上下文等价的意义下是 $i$ 的双边逆：$i^(-1)(i thin x_1) cx x_1 : T_1$ 且 $i(i^(-1) x_2) cx x_2 : T_2$。

*7.3.4　原则〔∃ 类型的外延性，版本二〕*　对于每个存在类型 $E eq.def ex(X, T)$、类型 $T_1$、$T_2$ 以及值 $v_1$、$v_2$，若存在双射 $i : T_1 tilde.equiv T_2$，使得 $T(i) thin v_1 cx v_2 : sb(X, T_2) T$，则

$ (pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T) $

在陈述这一原则时，我们用了记号 $T(i)$ 表示类型 $T$ 在双射 $i$ 上的“作用”：给定一个可能含有类型变量 $X$ 的自由出现的类型 $T$，可以定义一个诱导的双射 $T(i) : sb(X, T_1) T tilde.equiv sb(X, T_2) T$（其逆为 $T(i^(-1))$）。例如，如果 $T$ 是类型

$ {"mk" : X, "inc" : X -> X, "get" : X -> Int} $

那么 $T(i)$ 为

```
λx:{ mk:T1, inc:T1→T1, get:T1→Int}.
  { mk  = i(x.mk),
    inc = λx2:T2.i(x.inc(i⁻¹ x2)),
    get = λx2:T2.x.get(i⁻¹ x2)) }
```

而 $T(i^(-1))$ 为

```
λx:{ mk:T2, inc:T2→T2, get:T2→Int}.
  { mk  = i⁻¹(x.mk),
    inc = λx1:T1.i⁻¹(x.inc(i x1)),
    get = λx1:T1.x.get(i x1)) }.
```

（一般地，如果 $T$ 是简单类型，那么 $T(i)$ 和 $T(i^(-1))$ 的定义可以对 $T$ 的结构归纳地进行；对于递归定义的类型，诱导双射的定义就不那么直截了当了。）□

我们可以利用存在类型外延性原则的这第二个版本，借助双射

$ i eq.def (lambda x : Int . 0 - x) : Int tilde.equiv Int $

来证明 (7.3) 中的上下文等价。当 $v_1$、$v_2$ 和 $T$ 如上定义时，它确实满足 $T(i) thin v_1 cx v_2 : Int$。#footnote[此处的类型 Int 疑应为 $sb(X, Int) T$。——译者注]（当然，这些上下文等价，乃至这个特定的项 $i$ 是一个双射这一事实，都需要证明；但本章发展的方法使之变得直截了当。）然而，对于证明抽象数据类型实现之间上下文等价的许多常见例子而言，使用类型之间的双射仍然限制过多，例如下面这个例子。

*7.3.5　例*　考虑下面的存在量化记录类型，其中 Bool 是布尔值类型。

```
type Semaphore = {∃X, {bit:X, flip:X→X, read:X→Bool}}
```

下面的项具有类型 Semaphore：

```
val semaphore1 =
  {*Bool, {bit  = true,
           flip = λx:Bool.not x,
           read = λx:Bool.x } as Semaphore;
val semaphore2 =
  {*Int,  {bit  = 1,
           flip = λx:Int.0-2*x,
           read = λx:Int.x >= 0} as Semaphore
```

不存在双射 $Bool tilde.equiv Int$，因此不能用原则 7.3.4 来证明

#eqn("7.4", $ "semaphore1" cx "semaphore2" : "Semaphore" $)

尽管如此，这个上下文等价确实成立。对此的一个非形式论证用到了类型 Bool 的值与类型 Int 的值之间的如下关系 $r : Bool <-> Int$：

$ r eq.def & {(tf, m) | m = (-2)^n "对某个偶数" n >= 0} \
  union & {(ff, m) | m = (-2)^n "对某个奇数" n >= 0} $

记 $s_i$ 为 $"semaphore"_i$ 的第二个分量（$i = 1, 2$）。那么

- $s_1."bit"$ 求值为 $tf$；$s_2."bit"$ 求值为 1；并且 $(tf, 1) in r$；
- 若 $(t_1, t_2) in r$，则 $(s_1."flip") t_1$ 和 $(s_2."flip") t_2$ 求值为一对仍然 $r$ 相关的值；
- 若 $(t_1, t_2) in r$，则 $(s_1."read") t_1$ 和 $(s_2."read") t_2$ 求值为同一个布尔值。

上下文等价 (7.4) 的非形式论证如下：“任何上下文 $t[-]$，只要它的洞 ‘$-$’ 被填入类型 Semaphore 的项时就是良型的，那么它只能这样使用放进洞中的项：把它作为抽象序对 ${X, x}$ 打开，并以某种组合方式应用方法 bit、flip 和 read；因此，上面关于 $r$ 的观察足以表明 $t["semaphore1"]$ 和 $t["semaphore2"]$ 总是具有相同的求值行为。”□

这个非形式论证的有效性，特别是它对上下文“使用”其洞的方式所作的假设，远非显然，需要形式的论证。把这一点留待后面，我们至少可以把这一关系性原则陈述得更精确一些。

*7.3.6　原则〔∃ 类型的外延性，最终版本〕*　对于每个存在类型 $E eq.def ex(X, T)$、类型 $T_1$、$T_2$ 以及值 $v_1$、$v_2$，若存在类型 $T_1$ 的项与类型 $T_2$ 的项之间的一个关系 $r : T_1 <-> T_2$，使得 $(v_1, v_2) in T[r]$，则 $(pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T)$。□

显然，这一原则预先假定存在类型在项关系上的一种“作用”，它把关系 $r : T_1 <-> T_2$ 映为关系 $T[r] : sb(X, T_1) T <-> sb(X, T_2) T$，并具有某些其他性质。问题的核心正在于这一作用的定义。它必须仔细地加以表述，才能使上面的外延性原则对涉及求值不终止的语言（例如由于存在不动点递归）有效。我们将在 §7.6（定义 7.6.9）中，针对一个在项的层次上把非直谓多态与不动点递归结合起来的语言给出精确的定义。在存在类型层次上的递归时，如何最好地定义这样的关系作用，仍是一个研究课题（见习题 7.8.1）。

*7.3.7　注*　原则 7.3.4 推广了原则 7.3.3，因为若 $T_1 = T_2$，则恒等函数 $i eq.def lambda x : T_1 . x$ 是一个满足

$ (T(i) thin v) cx v quad ("对任何" v) $

的双射 $T_1 tilde.equiv T_2$，所以 $v_1 cx v_2$ 蕴涵 $(T(i) thin v_1) cx v_2$。原则 7.3.6 推广了原则 7.3.4，因为每个双射 $i : T_1 tilde.equiv T_2$ 都可以替换为它的图像

$ r_i eq.def {(u_1, u_2) | i thin u_1 cx u_2} $

它实际上具有这样的性质：$(v_1, v_2) in T[r_i]$ 当且仅当 $(T(i) thin v_1)$ 与 $v_2$ 上下文等价。□

正如引言中所提到的，原则 7.3.6 是简单类型 λ 演算上抽象数据类型的指称语义（Mitchell，1991a）以及多态 λ 演算的关系参数模型（Plotkin 和 Abadi，1993）的类似原则在操作上的推广。它使存在类型上上下文等价的许多例子可以相当容易地得到证明。尽管如此，我们将在 §7.7 中看到，对于我们在这里考虑的这个特定的类 ML 语言，它是不完备的，其意义是：即使不存在使 $(v_1, v_2) in T[r]$ 成立的关系 $r$，$(pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T)$ 也可能成立（见例 7.7.4）。

== 7.4　语言 <atapl-7-4>

本节定义一个小型的类 ML 程序设计语言，我们将在本章其余部分使用它。它把 Girard 的 System F（1972）（换言之，Reynolds［1974］的多态 λ 演算）与递归定义的函数、记录类型和 ground type 结合在一起；与 ML（Milner、Tofte、Harper 和 MacQueen，1997）相同，求值顺序是严格的（即从左到右、按值调用）。我们把这个语言称为 *FML*。它的语法和类型系统在图 7-1 中给出，操作语义在图 7-2 中给出。

=== 语法

在图 7-1 中，$X$ 和 $x$ 分别取值于两个互不相交的可数无穷集合：类型变量集合和值变量集合；$l$ 取值于一个可数无穷的字段标签集合；$c$ 取值于常量 $tf$、$ff$ 和 $n$（$n in ZZ$）；$Gnd$ 或者是布尔类型 Bool，或者是整数类型 Int；$"op"$ 取值于一个固定的算术和布尔运算的集合（例如 $+$、$=$、$"not"$ 等）。

为了简化语言操作语义的定义，我们采用了一种现在相当常见的手段：使用“简约”（或称“A 正规”）形式的项语法，所有顺序求值都通过 let 表达式来表示。例如，（从左到右、按值调用的）函数应用的一般形式编码为

#eqn("7.5", $ t_1 thin t_2 eq.def lett(x_1, t_1, (lett(x_2, t_2, x_1 thin x_2))) $)

#rule-figure("7-1", [FML 的语法与定型], [FML], breakable: true)[
#grammar(
  ($t$, [项：], (
    ($v$, [值]),
    ($"if" v "then" t "else" t$, [条件]),
    ($"op"(v_i ii)$, [运算]),
    ($v thin v$, [应用]),
    ($v.l$, [投影]),
    ($v thin T$, [类型应用]),
    ($unpk(X, x, v, t)$, [拆包]),
    ($lett(x, t, t)$, [顺序]),
  )),
  ($v$, [值：], (
    ($x$, [值变量]),
    ($c$, [常量]),
    ($fun(x, x, T, t, T)$, [递归函数]),
    ($rcd(l_i = v_i ii)$, [记录值]),
    ($lambda X . v$, [类型抽象]),
    ($pk(T, v, ex(X, T))$, [包值]),
  )),
  ($T$, [类型：], (
    ($X$, [类型变量]),
    ($Gnd$, [ground type]),
    ($T -> T$, [函数类型]),
    ($rcd(l_i : T_i ii)$, [记录类型]),
    ($forall X . T$, [全称量化类型]),
    ($ex(X, T)$, [存在量化类型]),
  )),
  ($Gamma$, [定型上下文：], (
    ($emptyset$, [空上下文]),
    ($Gamma, x : T$, [非空上下文]),
    ($Gamma, X$, [非空上下文]),
  )),
)
#section[项的定型][$Gamma tack t : T$]
$ (x : T in Gamma) / (Gamma tack x : T) quad ("T-Var") quad quad Gamma tack c : Typeof(c) quad ("T-Const") $
$ (Gamma, f : T, x : T_1 tack t : T_2 quad T = T_1 -> T_2) / (Gamma tack fun(f, x, T_1, t, T_2) : T) quad ("T-Fun") quad quad ((Gamma tack v_i : T_i) ii) / (Gamma tack rcd(l_i = v_i ii) : rcd(l_i : T_i ii)) quad ("T-Rcd") $
$ (Gamma, X tack v : T quad X in.not ftv(Gamma)) / (Gamma tack lambda X . v : forall X . T) quad ("T-Tabs") quad quad (Gamma tack v_1 : sb(X, T_1) T quad T' = ex(X, T)) / (Gamma tack pk(T_1, v_1, T') : T') quad ("T-Pack") $
$ (Gamma tack v : Bool quad Gamma tack t_1 : T quad Gamma tack t_2 : T) / (Gamma tack "if" v "then" t_1 "else" t_2 : T) quad ("T-If") $
$ ("op" : Gnd_1, ..., Gnd_n -> Gnd quad (Gamma tack v_i : Gnd_i) ii) / (Gamma tack "op"(v_i ii) : Gnd) quad ("T-Op") $
$ (Gamma tack v_1 : T_1 -> T_2 quad Gamma tack v_2 : T_1) / (Gamma tack v_1 thin v_2 : T_2) quad ("T-App") quad quad (Gamma tack v : rcd(l_i : T_i ii)) / (Gamma tack v.l_j : T_j) quad ("T-Proj") $
$ (Gamma tack v : forall X . T) / (Gamma tack v thin T_1 : sb(X, T_1) T) quad ("T-Tapp") $
$ (Gamma, X, x : T tack t : T_1 quad X in.not ftv(Gamma, T_1) quad Gamma tack v : ex(X, T)) / (Gamma tack unpk(X, x, v, t) : T_1) quad ("T-Unpack") $
$ (Gamma tack t_1 : T_1 quad Gamma, x : T_1 tack t_2 : T_2) / (Gamma tack lett(x, t_1, t_2) : T_2) quad ("T-Seq") $
]

作为进一步的简化，函数抽象和递归函数声明被合并为一种形式 $fun(f, x, T_1, t, T_2)$，它对应于表达式

```
let fun f (x:T1) = t:T2 in f end      （Standard ML 中）
```

或

```
let rec f (x:T1) = t:T2 in f          （OCaml 中）
```

普通的函数抽象可以编码为

#eqn("7.6", $ lambda x : T_1 . t eq.def fun(f, x, T_1, t, T_2) $)

其中 $f$ 不在 $t$ 中自由出现（而 $T_2$ 是在给定 $f$ 的类型为 $T_1 -> T_2$、$x$ 的类型为 $T_1$ 时 $t$ 的类型）。下文中我们将不加说明地使用缩写 (7.5) 和 (7.6)。对于常量算术和布尔运算符（如 $+$、$=$ 等）的应用，我们也将使用中缀记法。

*7.4.1　注〔值限制〕*　注意，多态泛化运算 $lambda X . (-)$ 被限制为只能应用于值。这是一个实实在在的限制，因为对于非值项 $t$，不能把 $lambda X . t$ 定义为项 $lett(x, t, lambda X . x)$，因为后者一般是不良型的。在类 ML 语言中，若 $t$ 不是值，则 $lambda X . t$ 尚未完全求值；于是求值必须深入到类型抽象 $lambda X . (-)$ 之下，处理类型中含有自由类型变量的项。通过施加“只有当 $t$ 是值时 $lambda X . t$ 才是良构的”这一限制，我们可以只关注闭类型的闭项的求值，从而简化技术上的展开。在实践中，这一限制似乎并不影响 FML 的表达能力，它可以与 1997 年修订版 Standard ML（Milner et al.，1997）和 Objective Caml（Leroy，2000）中对 let 绑定多态所用的“值限制”相比。然而，这一限制确实对 FML 的性质有影响。例如，有了这一限制，类型 $forall X . X$ 不含闭值（见习题 7.7.6）；而如果没有这一限制，该类型就会有闭值，例如 $lambda X . (fun(f, x, Bool, f thin x, X)) tf$。$forall X . X$ 的“空性”在例 7.7.4 和注 7.7.7 所探讨的性质中起着作用。□

=== 操作语义

FML 的操作语义本可以按照 Standard ML 定义（Milner、Tofte、Harper 和 MacQueen，1997）的风格，给成项与值之间的一个语法制导的归纳定义的关系，不过我们并没有这样做。#footnote[那个定义使用为值变量指派值的环境。出于技术上的方便，我们通过把环境代换进项中来消除环境的使用，只考虑闭项与值之间的求值关系。]在这里，我们主要关心的是上下文等价的概念（定义 7.3.2），它由这一求值关系确定，方式是观察项在上下文中的求值结果。由于 FML 中的求值是严格的，并且语言具有足够丰富的析构值的构造，结果表明，选择观察求值的哪个方面，对上下文等价的概念影响不大。大多数合理的选择都会产生与我们采用的等价相同的等价（见下面的习题 7.5.10），我们采用的等价基于对终止的观察：一个项是否求值为某个值，至于是哪个值我们并不关心。因此，我们不去定义项与值之间的求值关系，而是直接定义 FML 的终止关系 $t term$。它在图 7-2 中给出，用到了*帧栈*这一辅助概念。（图 7-2 中与绑定、自由变量和代换有关的约定和记号总结在图 7-3 中。）

#rule-figure("7-2", [FML 的操作语义], [], breakable: true)[
#section[帧栈语法]
#grammar(
  ($S$, [帧栈：], (($Id$, [空栈]), ($S compose (x.t)$, [栈的 cons]))),
)
#section[帧栈的定型][$Gamma tack S : T_1 lolli T_2$]
$ Gamma tack Id : T lolli T quad ("S-Nil") quad quad (Gamma, x : T_1 tack t : T_2 quad Gamma tack S : T_2 lolli T_3) / (Gamma tack S compose (x.t) : T_1 lolli T_3) quad ("S-Cons") $
#section[基本归约][$t_1 red t_2$]
$ "if" tf "then" t_1 "else" t_2 red t_1 quad ("R-IfTrue") quad quad "if" ff "then" t_1 "else" t_2 red t_2 quad ("R-IfFalse") $
$ ("op"(c_i ii) "的值为" c) / ("op"(c_i ii) red c) quad ("R-Op") quad quad (v_1 "为" fun(f, x, T_1, t, T_2)) / (v_1 thin v_2 red sb(f, v_1) sb(x, v_2) t) quad ("R-AppAbs") $
$ rcd(l_i = v_i ii).l_j red v_j quad ("R-ProjRcd") quad quad (lambda X . v) thin T red sb(X, T) v quad ("R-TappTabs") $
$ (v "为" pk(T_1, v_1, ex(X, T))) / (unpk(X, x, v, t) red sb(X, T_1) sb(x, v_1) t) quad ("R-UnpackPack") $
#section[终止][$chevron.l S, t chevron.r term$ 与 $t term$]
$ chevron.l Id, v chevron.r term quad ("S-NilVal") quad quad (chevron.l S, sb(x, v) t chevron.r term) / (chevron.l S compose (x.t), v chevron.r term) quad ("S-ConsVal") quad quad (chevron.l S compose (x.t_2), t_1 chevron.r term) / (chevron.l S, lett(x, t_1, t_2) chevron.r term) quad ("S-Seq") $
$ (t_1 red t_2 quad chevron.l S, t_2 chevron.r term) / (chevron.l S, t_1 chevron.r term) quad ("S-Red") quad quad (chevron.l Id, t chevron.r term) / (t term) quad ("Term") $
]

帧栈是由单个“求值帧”组成的有限列表。它们为求值上下文 $E[-]$（Felleisen 和 Hieb，1992；Wright 和 Felleisen，1994）的概念提供了一种方便的语法。每个闭项都可以唯一地分解为 $E[t]$ 的形式，其中求值上下文 $E[-]$ 是一个只有一个洞 $(-)$ 的上下文，洞出现在下一步求值（图 7-2 中称为*基本归约*）将要发生（如果有的话）的位置上。在 FML 的简约语法下，这样的求值上下文其实就是 let 构造的嵌套序列

$ E[-] = lett(x_1, (... (lett(x_n, (-), t_n)) ...), t_1) $

相应的帧栈

$ S = Id compose (x_1.t_1) compose dots.c compose (x_n.t_n) $

把这个序列记录为求值帧 $x_i.t_i$ 的列表（$x_i$ 在 $t_i$ 中的自由出现在 $x_i.t_i$ 中是约束的）。在这一对应下可以证明：$E[t]$ 在标准的求值式（或称“大步”）结构化操作语义中求值为某个值，当且仅当对于图 7-2 中定义的关系 $chevron.l -, - chevron.r term$，$chevron.l S, t chevron.r term$ 成立。帧栈的使用不仅使终止的定义可以方便地采用语法制导的归纳形式，而且在 §7.6 中定义用来确立 FML 上下文等价的性质的逻辑关系时，帧栈也起着重要作用。

#figure(caption: [绑定、自由变量与代换], supplement: [图], numbering: _ => "7-3", kind: "atapl-fig",
block(width: 100%, stroke: (top: 1pt, bottom: 0.5pt), inset: (y: 6pt), align(left)[
#set par(justify: false)
#grid(columns: (1fr, 1fr), column-gutter: 1.5em, row-gutter: 0.8em,
[
*绑定构造*

$unpk(X, x, v, (-))$ \
$lett(x, t, (-))$ \
$"fun" f(x : T_1) = (- : T_2)$ \
$lambda X . (-)$ \
$forall X . (-)$ \
$ex(X, (-))$ \
$S compose (x.(-))$

我们把只在约束值变量和类型变量名上有区别的表达式视为同一。

*自由变量集合的记号*

$ftv(E)$ 是表达式 $E$（类型、项或帧栈）的自由类型变量的有限集合；

$fv(E)$ 是表达式 $E$（项或帧栈，但不是类型，因为类型中不含值变量的出现）的自由值变量的有限集合。
],
[
*闭的类型、项和帧栈*

若 $ftv(T) = emptyset$，则类型 $T$ 是闭的。

若 $fv(E) = emptyset$，则项或帧栈 $E$ 是闭的（即使 $ftv(E) != emptyset$）。

*代换的记号*

$sb(X, T) E$ 表示把类型 $T$ 避免捕获地代换 $E$（类型、项或帧栈）中类型变量 $X$ 的所有自由出现的结果；

$sb(x, v) E$ 表示把值 $v$ 避免捕获地代换项或帧栈 $E$ 中值变量 $x$ 的所有自由出现的结果。

（注意，顾名思义，值变量代表未知的值——用非值的项代换变量在语法上是没有意义的，因为它可能产生不良构的表达式。）
])
]))

*7.4.2　习题〔推荐，★★〕*　考虑关系 $chevron.l S_1, t_1 chevron.r step chevron.l S_2, t_2 chevron.r$，它按照项 $t_1$ 和帧栈 $S_1$ 的结构分情形定义如下：

- $chevron.l S compose (x.t), v chevron.r step chevron.l S, sb(x, v) t chevron.r$
- $chevron.l S, lett(x, t_1, t_2) chevron.r step chevron.l S compose (x.t_2), t_1 chevron.r$
- $chevron.l S, t_1 chevron.r step chevron.l S, t_2 chevron.r$，若 $t_1 red t_2$。

证明

#eqn("7.7", $ chevron.l S' @ S, t chevron.r term quad <==> quad (exists v) thin chevron.l S, t chevron.r step^* chevron.l Id, v chevron.r et chevron.l S', v chevron.r term $)

其中 $step^*$ 表示 $step$ 关系的自反传递闭包，$S' @ S$ 是把两个求值帧列表 $S'$ 和 $S$ 连接起来所得的帧栈。由此推出：$t term$ 成立当且仅当存在某个值 $v$ 使得 $chevron.l Id, t chevron.r step^* chevron.l Id, v chevron.r$。□

=== 定型

我们只对良型的帧栈和项考虑终止关系。如果对某个类型 $T$ 可以用图 7-1 中的规则推导出定型判断

#eqn("7.8", $ Gamma tack t : T $)

那么项 $t$ 就是关于特定的定型上下文 $Gamma$ 良型的。如果两个定型上下文 $Gamma$ 只是组成假设（“$X$”或“$x : X$”）的排列次序不同，或者消除重复后相同，我们就把它们视为同一。因此，一个典型的定型上下文形如

$ Gamma = X_1, ..., X_m, x_1 : T_1, ..., x_n : T_n $

其中类型变量 $X_i$ 和值变量 $x_j$ 都是互不相同的（允许 $m = 0$ 或 $n = 0$）。可由规则推导出的定型判断都具有这样的性质：$T$ 和每个 $T_j$ 的自由类型变量都出现在集合 ${X_1, ..., X_m}$ 中，$t$ 的自由值变量都出现在集合 ${x_1, ..., x_n}$ 中。这是通过在定型规则 (T-Tabs)#footnote[原书此处误作 (T-Abs)。——译者注] 和 (T-Unpack) 中包含一些关于自由变量出现的显式附加条件来保证的。在 TAPL 第 23 和 24 章中，这样的附加条件是隐式的，被定型判断的额外的良构性条件所涵盖。此外，我们选择在项中包含足够的显式类型信息，以保证对于任何给定的 $Gamma$ 和 $t$，至多有一个 $T$ 使 (7.8) 成立。除了这些细微差别之外，图 7-1 中归纳生成有效的 FML 定型判断的规则都是相当标准的。

帧栈的定型判断形如

#eqn("7.9", $ Gamma tack S : T_1 lolli T_2 $)

用与 $S$ 相对应的求值上下文来说，$T_2$ 是在洞的类型为 $T_1$ 时整个上下文的类型。生成这一判断的规则在图 7-2 中给出。与项不同，我们没有在帧栈的语法中包含显式的类型信息；例如，$Id$ 没有标注类型。然而不难看出，给定 $Gamma$、$S$ 和 $T_1$，至多有一个 $T_2$ 使 (7.9) 成立。这一性质对于我们的目的已经足够，因为在我们使用帧栈的任何特定场合，它的参数类型总是会给出的。

*7.4.3　习题〔★，↛〕*　写 $Gamma tack chevron.l S, t chevron.r : T$ 表示对某个类型 $T'$，$Gamma tack S : T' lolli T$ 和 $Gamma tack t : T'$ 成立。利用习题 7.4.2 中的关系 $step$，证明：若 $emptyset tack chevron.l S_1, t_1 chevron.r : T$ 且 $chevron.l S_1, t_1 chevron.r step chevron.l S_2, t_2 chevron.r$，则 $emptyset tack chevron.l S_2, t_2 chevron.r : T$。□

=== 递归函数的展开

下文中我们需要递归定义的函数关于终止关系的一个有限性性质。这个所谓的*展开*性质，是如下事实在语法上的类似物：递归定义的函数的指称，是从底指称（即完全无定义的偏函数）出发、逐次展开其定义而得到的有限近似的最小上界（lub）。这在指称语义中引出了有用的 *Scott 归纳*原则：给定指称的一个可容许的性质（即在递增链的最小上界的形成下封闭的性质），为了证明它对递归定义的数据的指称成立，只需证明它对底成立，并且在把数据定义为不动点的那个函数的应用下封闭。在这里，我们对递归定义的函数 $fun(f, x, T_1, u, T_2)$ 使用 Scott 归纳在语法上的类似物，来证明 §7.6 中所构造的逻辑关系的“基本性质”（引理 7.6.17）。

由于我们用帧栈给出了终止的语法制导定义，这里给出的展开性质的证明变得更容易了。关于类似性质的陈述和证明，可参见例如：Mason、Smith 和 Talcott（1996）第 4.3 节，Pitts 和 Stark（1998）定理 3.2，Birkedal 和 Harper（1999）第 3.1 节，以及 Lassen（1998）第 4.5 节。

*7.4.4　定理〔展开〕*　给定任何形如 $fun(f, x, T_1, u, T_2)$ 的闭递归函数值 $F$，定义如下缩写：#footnote[注意，在 $F_(n+1)$ 的定义中，$f$ 的外层绑定实例是一个哑元，因为 $f$ 不在 $sb(f, F_n) u$ 中自由出现。]

$ F_0 & eq.def fun(f, x, T_1, (f thin x), T_2) \
  F_(n+1) & eq.def fun(f, x, T_1, sb(f, F_n) u, T_2) $

因此，$F_0$ 是一个闭函数值，描述一个类型为 $T_1 -> T_2$ 的函数，它应用于任何参数都发散；而 $F_n$ 是从它出发，反复代换原函数值 $F$ 的函数体 $u$ 中的值变量 $f$ 而得到的。那么，对于所有至多含 $f$ 为自由变量的项 $t$，有 $sb(f, F) t term$ 当且仅当 $(exists n) thin sb(f, F_n) t term$。□

*证明*　根据关系 $t term$ 借助关系 $chevron.l S, t chevron.r term$ 的定义（经由图 7-2 中的规则 (Term)），只需证明更一般的性质：对所有（至多含 $f$ 为自由变量的）项 $t$ 和帧栈 $S$，有

#eqn("7.10", $ chevron.l sb(f, F) S, sb(f, F) t chevron.r term quad <==> quad (exists n) thin chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term $)

(7.10) 的证明需要一系列直截了当（尽管有些乏味）的归纳，我们把它留作习题。□

*7.4.5　习题〔★★★，↛〕*　本习题引导你完成 (7.10) 的证明。首先，对 $chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term$ 由图 7-2 中的规则所得的推导作归纳，证明

#eqn("7.11", $ chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term ==> chevron.l sb(f, F) S, sb(f, F) t chevron.r term $)

对所有 $n$、$S$ 和 $t$ 成立。反过来，对 $chevron.l sb(f, F) S, sb(f, F) t chevron.r term$ 由规则所得的推导作归纳，证明

#eqn("7.12", $ chevron.l sb(f, F) S, sb(f, F) t chevron.r term ==> (exists n) thin chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term $)

对所有 $S$ 和 $t$ 成立。为此，你首先需要对 $n$ 作归纳，证明

#eqn("7.13", $ chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term ==> chevron.l sb(f, F_(n+1)) S, sb(f, F_(n+1)) t chevron.r term $)

对所有 $n$、$S$ 和 $t$ 成立；其中基础情形 $n = 0$ 还涉及另一个归纳，这次是对 $chevron.l sb(f, F_0) S, sb(f, F_0) t chevron.r term$ 由规则所得的推导作归纳。□

== 7.5　上下文等价 <atapl-7-5>

定义 7.3.2 给出了适用于任何（有类型的）程序设计语言的上下文等价概念的非形式定义。在为 FML 语言给出这一概念的精确定义时，我们将采用 Gordon（1998）和 Lassen（1998）的更抽象的关系方法，它避免显式使用程序上下文 $t[-]$，而代之以同余关系。一方面，程序上下文这一概念过于具体，使用不便，因为把项 $t'$ 代入上下文 $t[-]$ 的洞“$-$”以产生项 $t[t']$ 时，可能会使 $t'$ 中的自由变量被 $t[-]$ 中的绑定者捕获。例如，当我们把上下文 $"fun" f(x : T) = f [-]$ 中的洞“$-$”替换为项 $f thin x$ 时，它的自由值变量被 fun 绑定者捕获了。因此，上下文必须比项处理得更具体，因为对它们的绑定变量改名可能不保持其意义。例如，如果我们把 $"fun" f(x : T) = f [-]$ 与 $"fun" g(x : T) = g [-]$（其中 $f$ 和 $g$ 是不同的值变量）视为同一，那么我们就必须把用 $f thin x$ 填洞的结果视为同一，也就是说，必须把语法上不相等的项 $"fun" f(x : T) = f(f thin x)$ 与 $"fun" g(x : T) = g(f thin x)$ 视为同一。但更重要的是，我们所用的上下文等价的抽象处理，把注意力集中到这类程序相等的关键特征上，即：它是一个同余关系，并且对于观察终止是“充分的”。简而言之，我们将把上下文等价定义为 FML 项之间对于观察终止是充分的、最大的尊重类型的同余关系。

*7.5.1　定义*　FML 项之间的一个*尊重类型的二元关系*是一个四元组 $(Gamma, t, t', T)$ 的集合 $R$，其中每个四元组由一个定型上下文、两个项和一个类型组成，满足 $Gamma tack t : T$ 和 $Gamma tack t' : T$。图 7-4 定义了这种关系的自反性、对称性、传递性、可代换性和相容性等性质；如果 $R$ 在图中相应标题下的公理和规则下封闭，那么它就具有相应的性质。在这些图中以及其他地方，我们写 $Gamma tack t R t' : T$ 代替 $(Gamma, t, t', T) in R$。我们说 $R$ 是

- *等价关系*，如果它具有自反性、对称性和传递性；
- *同余关系*，如果它是具有可代换性和相容性的等价关系；
- （对于图 7-2 中定义的终止关系 $term$）*充分*的，如果只要 $emptyset tack t R t' : T$ 成立，就有 $t term$ 成立当且仅当 $t' term$ 成立。□

#rule-figure("7-4", [FML 项之间尊重类型的关系 $R$ 的性质], [], breakable: true)[
#section[自反性]
$ (Gamma tack t : T) / (Gamma tack t R t : T) $
#section[对称性]
$ (Gamma tack t R t' : T) / (Gamma tack t' R t : T) $
#section[传递性]
$ (Gamma tack t R t' : T quad Gamma tack t' R t'' : T) / (Gamma tack t R t'' : T) $
#section[可代换性]
$ (Gamma tack v R v' : T_1 quad Gamma, x : T_1 tack t R t' : T_2) / (Gamma tack sb(x, v) t R sb(x, v') t' : T_2) quad quad (Gamma, X tack t R t' : T) / (Gamma tack sb(X, T_1) t R sb(X, T_1) t' : sb(X, T_1) T) $
#section[相容性]
$ ((x : T) in Gamma) / (Gamma tack x R x : T) quad quad Gamma tack c R c : Typeof(c) quad quad (Gamma, f : T_1 -> T_2, x : T_1 tack t R t' : T_2) / (Gamma tack fun(f, x, T_1, t, T_2) R fun(f, x, T_1, t', T_2) : T_1 -> T_2) $
$ ((Gamma tack v_i R v'_i : T_i) ii) / (Gamma tack rcd(l_i = v_i ii) R rcd(l_i = v'_i ii) : rcd(l_i : T_i ii)) quad quad (Gamma, X tack v R v' : T quad X in.not ftv(Gamma)) / (Gamma tack lambda X . v R lambda X . v' : forall X . T) $
$ (Gamma tack v_1 R v'_1 : sb(X, T_1) T) / (Gamma tack pk(T_1, v_1, ex(X, T)) R pk(T_1, v'_1, ex(X, T)) : ex(X, T)) $
$ (Gamma tack v R v' : Bool quad Gamma tack t_1 R t'_1 : T quad Gamma tack t_2 R t'_2 : T) / (Gamma tack "if" v "then" t_1 "else" t_2 R "if" v' "then" t'_1 "else" t'_2 : T) $
$ ("op" : Gnd_1, ..., Gnd_n -> Gnd quad (Gamma tack v_i R v'_i : Gnd_i) ii) / (Gamma tack "op"(v_i ii) R "op"(v'_i ii) : Gnd) quad quad (Gamma tack v_1 R v'_1 : T_1 -> T_2 quad Gamma tack v_2 R v'_2 : T_1) / (Gamma tack v_1 thin v_2 R v'_1 thin v'_2 : T_2) $
$ (Gamma tack v R v' : rcd(l_i : T_i ii)) / (Gamma tack v.l_j R v'.l_j : T_j) quad quad (Gamma tack v R v' : forall X . T) / (Gamma tack v thin T_1 R v' thin T_1 : sb(X, T_1) T) $
$ (Gamma, X, x : T tack t R t' : T_1 quad X in.not ftv(Gamma, T_1) quad Gamma tack v R v' : ex(X, T)) / (Gamma tack unpk(X, x, v, t) R unpk(X, x, v', t') : T_1) $
$ (Gamma tack t_1 R t'_1 : T_1 quad Gamma, x : T_1 tack t_2 R t'_2 : T_2) / (Gamma tack lett(x, t_1, t_2) R lett(x, t'_1, t'_2) : T_2) $
]

*7.5.2　定义*　我们需要用到尊重类型的二元关系上的如下构造。

(i) *恒等关系*为 $Id eq.def {(Gamma, t, t, T) | Gamma tack t : T}$。

(ii) 关系 $R$ 的*逆*为 $R^"op" eq.def {(Gamma, t', t, T) | Gamma tack t R t' : T}$。

(iii) 关系 $R_1$ 与 $R_2$ 的*复合*为
$ R_1 compose R_2 eq.def {(Gamma, t, t'', T) | exists t'. thin Gamma tack t R_1 t' : T et Gamma tack t' R_2 t'' : T} $

(iv) 关系 $R$ 的*传递闭包*是可数并 $R^+ eq.def union.big_(i in NN) R_i$，其中 $R_0 = R$，$R_(i+1) = R compose R_i$。

(v) 关系 $R$ 的*开扩展*记为 $R^circle.stroked.tiny$，它由所有这样的四元组 $(Gamma, t, t', T)$ 组成：对所有 $Gamma$ 封闭代换 $sigma$，$emptyset tack sigma(t) R sigma(t') : sigma(T)$ 都成立。若 $Gamma = X_1, ..., X_m, x_1 : T_1, ..., x_n : T_n$，则一个 *$Gamma$ 封闭代换*由一个把类型变量 $X_i$ 映为闭类型 $T_i$ 的函数 $[X_i |-> T_i | i = 1..m]$，以及一个把值变量 $x_j$ 映为具有合适类型的闭值 $v_j$——即满足 $emptyset tack v_j : [X_i |-> T_i | i = 1..m] T_j$——的函数 $[x_j |-> v_j | j = 1..n]$ 给出。（注意，$R^circle.stroked.tiny$ 只依赖于 $R$ 中形如 $(emptyset, t, t', T)$ 的四元组。）□

我们希望把上下文等价定义为最大的充分的同余关系，但为什么存在这样一个最大的关系，却并非一目了然。因此我们给出的是一个定理，而不是一个定义。

*7.5.3　定理〔FML 上下文等价，$cx$〕*　存在一个最大的 FML 项之间尊重类型的二元关系，它是同余关系并且是充分的。我们称之为*上下文等价*，记为 $cx$。□

*证明*　证明用到下面一系列事实，其中只有最后一个的证明并不完全直截了当（见习题 7.5.4）。

(i) 恒等关系 $Id$ 是一个充分的同余关系。

(ii) 充分关系的全体在取并下封闭。

(iii) 每个相容关系都是自反的，即包含 $Id$。

(iv) 所有相容关系的集合在复合和取逆运算下封闭；所有可代换关系的集合以及所有充分关系的集合也是如此。

(v) 如果一族非空的相容关系的并是传递的，那么它也是相容的；类似地，如果一族非空的自反且可代换的关系的并是传递的，那么它也是（自反且）可代换的。

令 $cx$ 为所有充分、相容且可代换的关系所组成的族的并。注意，由 (i)，这一族是非空的。由 (ii)，$cx$ 是充分的。因此只需证明它是同余关系。由 (i)，它当然是自反的；而 (iv) 蕴涵它也是对称的和传递的。所以只剩下证明它是相容的和可代换的，这由 (v) 得出，而 (v) 的证明需要 (iii)。□

*7.5.4　习题〔★★〕*　证明上面证明中所陈述的性质 (iii) 和 (v)。□

无论是用定义 7.3.2 中基于上下文的表述，还是用定理 7.5.3 的更抽象的刻画，都不容易证明某一对特定的项是上下文等价的。例如，从这些刻画中不容易看出，处于图 7-2 中基本归约关系中的项是上下文等价的（推论 7.5.8）。这一点之所以成立，是因为 $cx$ 与一个因 Mason 和 Talcott（1991）而广为人知的等价概念重合。

*7.5.5　定义〔ciu 等价，$ciu$〕*　属于同一（闭）类型的两个闭 FML 项，如果当它们与任何帧栈配对（对这些项的一次“使用”［*u*\se］）时具有相同的终止行为，那么它们就是 *ciu 等价*的；这一关系通过封闭代换（或称“封闭实例化”［*c*\losed *i*\nstantiation］）扩展到开项——这样我们就解释了这个等价的颇为晦涩的名称。

更形式地，我们把 $ciu$ 定义为尊重类型的关系 $R^circle.stroked.tiny$（使用定义 7.5.2(v) 中的运算），其中 $R$ 由满足 $emptyset tack t : T$、$emptyset tack t' : T$ 以及 $forall S. thin chevron.l S, t chevron.r term <==> chevron.l S, t' chevron.r term$ 的四元组 $(emptyset, t, t', T)$ 组成。□

*7.5.6　引理*　对于任何帧栈 $S$ 和项 $t$，对栈 $S$ 的长度归纳地定义项 $S[t]$ 如下：

#eqn("7.14", $ Id[t] & eq.def t \
  S compose (x.t')[t] & eq.def S[lett(x, t, t')] $)

那么 $chevron.l S, t chevron.r term$ 当且仅当 $S[t] term$（即 $chevron.l Id, S[t] chevron.r term$）。□

*证明*　对 $S$ 的长度作归纳来证明。基础情形 $S = Id$ 是平凡的。归纳步骤由如下事实得出：$chevron.l S, lett(x, t, t') chevron.r term$ 成立，当且仅当它是用图 7-2#footnote[原书此处误作“图 7-4”。——译者注]中的规则 (S-Seq) 推导出来的，当且仅当 $chevron.l S compose (x.t'), t chevron.r term$ 成立。□

*7.5.7　定理〔FML 的 CIU 定理〕*　上下文等价关系与 ciu 等价关系重合。□

*证明*　我们先证明 $cx$ 包含于 $ciu$。设

#eqn("7.15", $ Gamma tack t cx t' : T $)

由于 $cx$ 满足图 7-4 中的可代换性和自反性，可知对任何 $Gamma$ 封闭代换 $sigma$，有

#eqn("7.16", $ emptyset tack sigma(t) cx sigma(t') : sigma(T) $)

对于任何帧栈 $S$，由于 $cx$ 满足图 7-4 中的相容性（和自反性），由 (7.16) 我们推出 $emptyset tack S[sigma(t)] cx S[sigma(t')] : sigma(T)$（使用 (7.14) 的记号）。由于 $cx$ 是充分的，这意味着 $S[sigma(t)] term$ 当且仅当 $S[sigma(t')] term$；因此由引理 7.5.6，$chevron.l S, sigma(t) chevron.r term$ 当且仅当 $chevron.l S, sigma(t') chevron.r term$。由于这对所有 $sigma$ 和 $S$ 都成立，我们有 $Gamma tack t ciu t' : T$，这正是所要的。

为了完成定理的证明，我们必须反过来证明 $ciu$ 包含于 $cx$。后面我们将用逻辑关系给出 $cx$ 的一个更强的刻画（定理 7.6.25），这一点可以作为它的推论得到；所以我们把这一证明的其余部分推迟到那时。□

*7.5.8　推论〔转换〕*　下列上下文等价都是有效的：

(i) $Gamma tack "if" tf "then" t_1 "else" t_2 cx t_1 : T$ 且 $Gamma tack "if" ff "then" t_1 "else" t_2 cx t_2 : T$，其中对 $i = 1, 2$ 有 $Gamma tack t_i : T$。

(ii) $Gamma tack "op"(c_i ii) cx c : Gnd$，其中 $c$ 是 $"op"(c_i ii)$ 的值，且 $Typeof(c) = Gnd$。

(iii) $Gamma tack v_1 thin v_2 cx sb(f, v_1) sb(x, v_2) t : T_2$，其中 $v_1 = fun(f, x, T_1, t, T_2)$。

(iv) $Gamma tack rcd(l_i = v_i ii).j cx v_j : T_j$，其中 $Gamma tack rcd(l_i = v_i ii) : rcd(l_i : T_i ii)$。

(v) $Gamma tack (lambda X . v) T_1 cx sb(X, T_1) v : sb(X, T_1) T$，其中 $Gamma tack v : forall X . T$。

(vi) $Gamma tack unpk(X, x, (pk(T_1, v_1, ex(X, T))), t) cx sb(X, T_1) sb(x, v_1) t : T_2$，其中 $Gamma, X, x : T tack t : T_2$ 且 $X in.not ftv(Gamma, T_2)$。

(vii) $Gamma tack lett(x, v, t) cx sb(x, v) t : T_2$，其中 $Gamma tack v : T_1$ 且 $Gamma, x : T_1 tack t : T_2$。

(viii) $Gamma tack lett(x_1, t_1, (lett(x_2, t_2, t))) cx lett(x_2, (lett(x_1, t_1, t_2)), t) : T$，其中 $Gamma tack t_1 : T_1$，$Gamma, x_1 : T_1 tack t_2 : T_2$，且 $Gamma, x_2 : T_2 tack t : T$。□

*证明*　这些都是 ciu 等价，所以我们只需应用定理 7.5.7（用到的是该定理中证明被推迟到 §7.6 的那困难的一半！）。除最后一条外，这些 ciu 等价都很容易由终止关系的定义（图 7-2）得出；对于最后一条，可以应用习题 7.4.2 中的性质 (7.7)，把对 $ciu$ 证明 (viii) 化归为 $t_1$ 是值的特殊情形：见下面的习题。□

*7.5.9　习题〔★，↛〕*　给定

$ emptyset tack t_1 : T_1 quad quad x_1 : T_1 tack t_2 : T_2 quad quad x_2 : T_2 tack t : T $

利用性质 (7.7) 证明对所有帧栈 $S$，有

$ chevron.l S compose (x_1 . lett(x_2, t_2, t)), t_1 chevron.r term quad "当且仅当" quad chevron.l S compose (x_2.t) compose (x_1.t_2), t_1 chevron.r term $

由此推出推论 7.5.8 的第 (viii) 部分。□

*7.5.10　习题〔★★〕*　回忆定义 7.5.1 中充分的尊重类型的二元关系的概念。如果只要 $emptyset tack t R t' : Bool$ 成立，就有 $chevron.l Id, t chevron.r step^* chevron.l Id, tf chevron.r$ 成立当且仅当 $chevron.l Id, t' chevron.r step^* chevron.l Id, tf chevron.r$ 成立，我们就称尊重类型的二元关系 $R$ 是 *true 充分*的。这里 $step^*$ 是习题 7.4.2 中定义的关系。可以改造定理 7.5.3 的证明，表明存在一个最大的 FML 项之间尊重类型的二元关系 $attach(=, br: "ctx", tr: "true")$，它是同余关系并且是 true 充分的。证明 $attach(=, br: "ctx", tr: "true")$ 与上下文等价 $cx$ 重合。□

== 7.6　一个基于操作的逻辑关系 <atapl-7-6>

现在我们有了 FML 项上下文等价的精确定义。在证明外延性原则 7.3.6 对 FML 中的存在类型成立之前，我们需要该原则中所提到的类型在项关系上的作用 $r |-> T[r]$ 的精确定义。这就是本节的主题。最终我们将得到 $cx$ 用逻辑关系的一个刻画，由此得出上下文等价的若干有用的外延性性质。

*7.6.1　记号*　令 $Typ$ 表示闭 FML 类型的集合。给定 $T in Typ$，令

- $Term(T)$ 表示类型 $T$ 的闭项的集合，即满足 $emptyset tack t : T$ 的那些项 $t$；
- $Val(T)$ 表示 $Term(T)$ 中由值组成的子集；
- $Stack(T)$ 表示参数类型为 $T$ 的闭帧栈的集合，即对某个 $T' in Typ$ 满足 $emptyset tack S : T lolli T'$ 的那些帧栈 $S$。

给定 $T, T' in Typ$，令

- $TRel(T, T')$ 表示 $Term(T) times Term(T')$ 的所有子集的集合；我们称其元素为*项关系*；
- $VRel(T, T')$ 表示 $Val(T) times Val(T')$ 的所有子集的集合；我们称其元素为*值关系*；
- $SRel(T, T')$ 表示 $Stack(T) times Stack(T')$ 的所有子集的集合；我们称其元素为*栈关系*。□

注意，每个值关系也是项关系（因为值是特殊种类的项）：$VRel(T, T') subset.eq TRel(T, T')$。另一方面，只要把注意力限制在值上，我们就可以从项关系得到值关系：给定 $r in TRel(T, T')$，定义 $r^v in VRel(T, T')$ 为

#eqn("7.17", $ r^v eq.def {(v, v') in Val(T) times Val(T') | (v, v') in r} $)

我们将特别关心这样的项关系 $r$：就终止性质而言，它与其值限制 $r^v$ 不可区分。定义 7.6.3 利用项关系与栈关系之间的一个 Galois 连接使这一点精确化。这个定义可能显得相当神秘；随着我们发展类型在项关系上的作用及其性质，它的本质将逐渐显露出来。首先我们为读者回顾一般意义下“Galois 连接”是什么意思。

*7.6.2　定义*　偏序集 $(P, <=_P)$ 与 $(Q, <=_Q)$ 之间的一个 *Galois 连接*由一对函数 $f : P -> Q$ 和 $g : Q -> P$ 给出，它们满足：对所有 $p in P$ 和 $q in Q$，$q <=_Q f(p)$ 当且仅当 $p <=_P g(q)$。□

*7.6.3　定义〔闭的项关系与可值化的项关系〕*　设 $T in Typ$ 和 $T' in Typ$ 为闭类型。给定项关系 $r in TRel(T, T')$，定义栈关系 $r^s in SRel(T, T')$ 为

#pad(x: 2em)[$(S, S') in r^s$ 当且仅当对所有 $(t, t') in r$，$chevron.l S, t chevron.r term$ 成立当且仅当 $chevron.l S', t' chevron.r term$ 成立。]

反过来，给定栈关系 $s in SRel(T, T')$，定义项关系 $s^t in TRel(T, T')$ 为

#pad(x: 2em)[$(t, t') in s^t$ 当且仅当对所有 $(S, S') in s$，$chevron.l S, t chevron.r term$ 成立当且仅当 $chevron.l S', t' chevron.r term$ 成立。]

如果项关系 $r in TRel(T, T')$ 满足 $r = r^(s t)$，就称它是*闭的*；如果它满足 $r = r^(v s t)$，就称它是*可值化的*。□

*7.6.4　注*　在 Pitts（1998；2000）中，算子 $(-)^(s t)$ 记作 $(-)^(top top)$。□

*7.6.5　引理*　把项关系变为栈关系以及反过来的运算 $(-)^s$ 和 $(-)^t$ 构成一个 Galois 连接：

#eqn("7.18", $ s subset.eq r^s quad "当且仅当" quad r subset.eq s^t $)

因此，项关系上的算子 $(-)^(s t)$ 是单调的（$r_1 subset.eq r_2$ 蕴涵 $(r_1)^(s t) subset.eq (r_2)^(s t)$）、膨胀的（$r subset.eq r^(s t)$）和幂等的（$(r^(s t))^(s t) = r^(s t)$）。□

*证明*　若 $s subset.eq r^s$，则对任何 $(t, t') in r$，对所有 $(S, S') in s$ 都有 $(S, S') in r^s$，所以 $chevron.l S, t chevron.r term$ 当且仅当 $chevron.l S', t' chevron.r term$；因此 $(t, t') in s^t$。于是 $s subset.eq r^s$ 蕴涵 $r subset.eq s^t$。反方向的蕴涵可由类似的论证得出。一旦有了 (7.18)，其他性质就可以由对任何 Galois 连接都成立的标准论证得出；为了照顾以前没见过这些论证的读者，我们把它们给出如下。

于是，对任何项关系 $r$，由于 $r^s subset.eq r^s$，由 (7.18) 我们得出 $r subset.eq r^(s t)$；所以 $(-)^(s t)$ 是膨胀的（对称地，栈关系上的算子 $(-)^(t s)$ 也是如此）。

现在我们可以推出 $(-)^s$ 和 $(-)^t$ 是反序的。因为若 $r_1 subset.eq r_2$，则 $r_1 subset.eq r_2 subset.eq r_2^(s t)$，所以由 (7.18)，$r_2^s subset.eq r_1^s$。类似地，$s_1 subset.eq s_2$ 蕴涵 $s_2^t subset.eq s_1^t$。因此 $(-)^(s t)$ 是单调的（$(-)^(t s)$ 也是如此）。

最后，对于幂等性，鉴于膨胀性，我们只需证明 $(r^(s t))^(s t) subset.eq r^(s t)$。而把 (7.18) 应用于 $r^(s t) subset.eq r^(s t)$，我们得到 $r^s subset.eq (r^(s t))^s$；对此应用反序算子 $(-)^t$，便得到 $(r^(s t))^(s t) subset.eq r^(s t)$，这正是所要的。□

*7.6.6　推论*　每个可值化的项关系特别地也是闭的项关系。□

*证明*　注意，由于 $(-)^(s t)$ 是幂等的（由上面的引理），任何形如 $r^(s t)$ 的项关系都是闭的。于是可值化的项关系（满足 $r = r^(v s t)$ 的项关系）特别地是闭的。□

下面的习题确立了我们后面需要的可值化项关系的一个来源。

*7.6.7　习题〔推荐，★★〕*　给定任何值关系 $r in VRel(T, T')$，证明 $r^(s t)$ 是可值化的，即满足 $r^(s t) = (r^(s t))^(v s t)$。□

闭的项关系（因而也包括可值化的项关系）具有出色的“可容许性”性质，我们把它们记录在下面的引理中。

*7.6.8　引理*　若 $r in TRel(T, T')$ 满足 $r = r^(s t)$（特别地，若它是可值化的），则它具有如下性质。

*尊重等价*　若 $(t, t') in r$，$emptyset tack t ciu t_1 : T$ 且 $emptyset tack t' ciu t'_1 : T$，则 $(t_1, t'_1) in r$。

*可容许性*　给定递归函数值 $F eq.def fun(f, x, T_1, u, T_2)$ 和 $F' eq.def fun(f, x, T_1, u', T_2)$，令 $F_n$ 和 $F'_n$（$n = 0, 1, ...$）为它们如定理 7.4.4 中那样的“展开”。若对所有 $n = 0, 1, ...$ 都有 $(sb(x, F_n) t, sb(x, F'_n) t') in r$，则 $(sb(x, F) t, sb(x, F') t') in r$。□

*证明*　设 $(t, t') in r$，$emptyset tack t ciu t_1 : T$ 且 $emptyset tack t' ciu t'_1 : T$。为了看出 $(t_1, t'_1) in r$，由于 $r = (r^s)^t$，只需证明对所有 $(S, S') in r^s$，$chevron.l S, t_1 chevron.r term$ 当且仅当 $chevron.l S', t'_1 chevron.r term$。而

$ chevron.l S, t_1 chevron.r term & "当且仅当" chevron.l S, t chevron.r term && quad ("因为" emptyset tack t ciu t_1 : T) \
  & "当且仅当" chevron.l S', t' chevron.r term && quad ("因为" (S, S') in r^s "且" (t, t') in r) \
  & "当且仅当" chevron.l S', t'_1 chevron.r term && quad ("因为" emptyset tack t' ciu t'_1 : T) $

对于可容许性，我们应用展开定理。设对所有 $n = 0, 1, ...$，$(sb(x, F_n) t, sb(x, F'_n) t') in r$ 成立。那么对任何 $(S, S') in r^s$，我们有

$ chevron.l S, sb(x, F) t chevron.r term & "当且仅当对某个" n", " chevron.l S, sb(x, F_n) t chevron.r term && quad ("由定理 7.4.4") \
  & "当且仅当对某个" n", " chevron.l S', sb(x, F'_n) t' chevron.r term && quad ("因为" (S, S') in r^s \
  & && quad thick "且" (sb(x, F_n) t, sb(x, F'_n) t') in r) \
  & "当且仅当" chevron.l S', sb(x, F') t' chevron.r term && quad ("再次由定理 7.4.4") #box[#footnote[原书最后一行左边误作 $chevron.l S, sb(x, F') t' chevron.r term$。——译者注]] $

因此 $(sb(x, F) t, sb(x, F') t') in (r^s)^t$；而 $r^(s t) = r$。□

*7.6.9　定义〔类型在项关系上的作用〕*　类型在项关系上的作用具有如下形式：若 $T(overline(X))$ 是一个自由类型变量都在列表 $overline(X) = X_1, ..., X_n$ 之中的类型，那么给定相应的项关系列表 $r_1 in TRel(T_1, T'_1), ..., r_n in TRel(T_n, T'_n)$，我们定义一个项关系 $T[rv] in TRel(sb(overline(X), overline(T)) T, sb(overline(X), overline(T')) T)$。定义对 $T$ 的结构归纳地进行如下。

$ X_i [rv] & eq.def (r_i)^(v s t) \
  Gnd[rv] & eq.def (IdG)^(s t) \
  (T_1 -> T_2)[rv] & eq.def funr(T_1[rv], T_2[rv])^(s t) \
  rcd(l_i : T_i ii)[rv] & eq.def {l_i = T_i [rv] ii}^(s t) \
  (forall X . T)[rv] & eq.def (lambda r . T[r, rv])^(s t) \
  ex(X, T)[rv] & eq.def {exists r, T[r, rv]}^(s t) $

除了定义 7.6.3 中给出的项关系、值关系和栈关系上的运算之外，这些定义还用到了图 7-5 中给出的从项关系构造值关系的运算。□

#figure(caption: [项关系上的类型导向构造], supplement: [图], numbering: _ => "7-5", kind: "atapl-fig",
block(width: 100%, stroke: (top: 1pt, bottom: 0.5pt), inset: (y: 6pt), align(left)[
#set par(justify: false)
#grid(columns: (auto, 1fr), column-gutter: 1.5em, row-gutter: 1.1em,
[$IdG in VRel(Gnd, Gnd)$],
[为 ${(c, c) | Typeof(c) = Gnd}$。],
[$funr(r_1, r_2) in VRel(T_1 -> T_2, T'_1 -> T'_2)$， \ 其中 $r_1 in TRel(T_1, T'_1)$，$r_2 in TRel(T_2, T'_2)$],
[定义为：$(v, v') in funr(r_1, r_2)$ 当且仅当对所有 $(v_1, v'_1) in (r_1)^v$，都有 $(v thin v_1, v' thin v'_1) in r_2$。],
[${l_i = r_i ii} in VRel(rcd(l_i : T_i ii), rcd(l_i : T'_i ii))$， \ 其中 $(r_i in TRel(T_i, T'_i) ii)$],
[定义为：$(v, v') in {l_i = r_i ii}$ 当且仅当对所有 $i in 1..n$，都有 $(v.l_i, v'.l_i) in r_i$。],
[$lambda r . cal(R)(r) in VRel(forall X . T, forall X . T')$， \ 其中对 $r in TRel(T_1, T'_1)$ 和 $T_1, T'_1 in Typ$， \ 给定 $cal(R)(r) in TRel(sb(X, T_1) T, sb(X, T'_1) T')$],
[定义为：$(v, v') in lambda r . cal(R)(r)$ 当且仅当对所有 $T_1, T'_1 in Typ$ 和所有 $r in TRel(T_1, T'_1)$，都有 $(v thin T_1, v' thin T'_1) in cal(R)(r)$。],
[${exists r, cal(R)(r)} in VRel(ex(X, T), ex(X, T'))$， \ 其中对 $r in TRel(T_1, T'_1)$ 和 $T_1, T'_1 in Typ$， \ 给定 $cal(R)(r) in TRel(sb(X, T_1) T, sb(X, T'_1) T')$],
[定义为：$(v, v') in {exists r, cal(R)(r)}$ 当且仅当存在 $T_1, T'_1 in Typ$、$r in TRel(T_1, T'_1)$ 以及 $(v_1, v'_1) in cal(R)(r)$，使得 $v = pk(T_1, v_1, ex(X, T))$ 且 $v' = pk(T'_1, v'_1, ex(X, T'))$。],
)
]))

我们可以利用类型在项关系上的作用来定义开项之间的一个尊重类型的二元关系（在定义 7.5.1 的意义下），办法是要求：如果把相关的项代入自由值变量，那么所得的项仍然是相关的。这一“把相关的东西映为相关的东西”的性质，是自 Plotkin（1973）和 Statman（1985）关于简单类型 λ 演算的开创性工作以来出现的种类繁多的、称为逻辑关系的构造的共同特征；另见第 6 章。

*7.6.10　定义〔逻辑关系 $Delta$〕*　给定 $Gamma tack t : T$ 和 $Gamma tack t' : T$，比如说 $Gamma = X_1, ..., X_m, x_1 : T_1, ..., x_n : T_n$，我们写 $Gamma tack t Dl t' : T$ 表示：对于所有 $Gamma$ 封闭代换 $sigma$、$sigma'$（参见定义 7.5.2(v)）以及所有项关系族 $rv = (r_i in TRel(sigma(X_i), sigma'(X_i)) ii)$#footnote[这里的下标范围应为 $i in 1..m$。——译者注]，若对每个 $j = 1, ..., n$ 都有 $(sigma(x_j), sigma'(x_j)) in T_j [rv]^v$，则 $(sigma(t), sigma'(t')) in T[rv]$。□

*7.6.11　注*　由于定义 7.6.9 和 7.6.10 的形式远非直截了当，它们值得作一些解释。这些定义体现了某些外延性和参数性性质（见 §7.7 和定理 7.7.8），我们希望证明 FML 上下文等价具有这些性质：最终我们证明上面的逻辑关系 $Delta$ 与上下文等价重合（定理 7.6.25）。为了得到这一重合，我们必须这样来表述 $Delta$ 的定义：使它满足下面引理 7.6.17 的关键性质（即所谓逻辑关系的*基本性质*），并且是充分的（引理 7.6.24）。定义 7.6.9 中类型在项关系上的作用的定义经过了仔细的表述，以保证这些性质成立。

首先，注意封闭代换的使用，它把开项的逻辑关系化归为闭项的逻辑关系。这就把我们希望对上下文等价证明的 ciu 等价的“实例化”方面内置于其中。（这也意味着该逻辑关系具有第 6 章中所考虑的逻辑关系的“单调性”性质。）

其次，我们希望 $T[rv]$ 总是闭的项关系，因为这样它就具有引理 7.6.8 中所指出的尊重等价和可容许性性质。这就是定义中使用 $(-)^(s t)$ 的原因。算子 $(-)^s$ 和 $(-)^t$ 在逻辑关系中内置了项与帧栈之间的一种微妙的相互作用。当然，这依赖于 §7.4#footnote[原书此处误作“§7-3”。——译者注]中 FML 操作语义的表述方式：尽管更传统的“大步”或“小步”操作语义会导出相同的终止关系（参见习题 7.4.2），但图 7-2 中定义的帧栈与项之间的配对对于我们的目的来说是理想的。

最后，FML 的按值调用性质决定了多态类型的关系参数性性质应当是关于可值化的项关系的；但在 $(forall X . T)[rv]$ 和 $ex(X, T)[rv]$ 的定义中，我们并没有让 $r$ 取遍这样的关系，而是使用了一种等价的表述：其中 $r$ 取遍所有（具有合适类型的）项关系，但类型变量 $X$ 用值限制算子 $(-)^v$ 的闭包来解释：因为事实上，当 $r$ 取遍所有项关系时，$r^(v s t)$ 恰好取遍所有可值化的项关系。□

本节余下的部分致力于证明上下文等价和 ciu 等价与该逻辑关系重合。

*7.6.12　引理*　定义 7.6.9 中定义的每个项关系 $T[rv]$ 都是可值化的，即满足 $T[rv] = T[rv]^(v s t)$，因而由推论 7.6.6，它特别地是闭的。□

*证明*　由定义立即可知，每个 $T[rv]$ 都对某个值关系 $r$ 具有 $r^(s t)$ 的形式；所以只需应用习题 7.6.7。□

下面的引理有助于涉及函数类型在项关系上的作用的计算。我们详细给出它的证明，因为它是使用由算子 $(-)^s$ 和 $(-)^t$ 给出的 Galois 连接时所需推理的典型。（关于记录类型和 ∀ 类型的相关性质，见习题 7.6.14。）

*7.6.13　引理*　定义 7.6.9 中的运算 $funr(-, -)$ 满足

#eqn("7.19", $ funr(r_1, (r_2)^(s t))^(s t v) = funr(r_1, (r_2)^(s t)) $)
#eqn("7.20", $ funr((r_1)^(v s t), (r_2)^(s t)) = funr(r_1, (r_2)^(s t)) $)
□

*证明*　为了证明 (7.19)，首先注意，由于 $(-)^(s t)$ 是膨胀的（引理 7.6.5），我们有 $funr(r_1, (r_2)^(s t)) subset.eq funr(r_1, (r_2)^(s t))^(s t)$；又由于 $funr(r_1, (r_2)^(s t))$ 是值关系，可知 $funr(r_1, (r_2)^(s t)) subset.eq funr(r_1, (r_2)^(s t))^(s t v)$。对于反方向的包含，只需证明

#eqn("7.21", $ funr(r_1, (r_2)^(s t))^(s t) subset.eq funr(r_1, (r_2)^(s t)) $)

然后对两边应用 $(-)^v$（注意 $funr(r_1, (r_2)^(s t))$ 作为值关系等于 $funr(r_1, (r_2)^(s t))^v$）。对于 (7.21)，我们使用终止关系（图 7-2）关于应用的如下简单性质：

$ chevron.l S compose (f.f thin v_1), v chevron.r term iff chevron.l S, v thin v_1 chevron.r term $

因此

#eqn("7.22", $ (chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term) iff (chevron.l S compose (f.f thin v_1), v chevron.r term iff chevron.l S' compose (f.f thin v'_1), v' chevron.r term) $)

若 $(v, v') in funr(r_1, (r_2)^(s t))$ 且 $(v_1, v'_1) in (r_1)^v$，那么由项关系上 $funr(-, -)$ 运算的定义（图 7-5），我们有 $(v thin v_1, v' thin v'_1) in (r_2^s)^t$。所以若 $(S, S') in (r_2)^s$，则

$ chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term $

因此由 (7.22)，

$ chevron.l S compose (f.f thin v_1), v chevron.r term iff chevron.l S' compose (f.f thin v'_1), v' chevron.r term $

由于这对所有 $(v, v') in funr(r_1, (r_2)^(s t))$ 都成立，我们推出

$ (S, S') in (r_2)^s et (v_1, v'_1) in (r_1)^v ==> (S compose (f.f thin v_1), S' compose (f.f thin v'_1)) in funr(r_1, (r_2)^(s t))^s $

所以对于任何 $(S, S') in (r_2)^s$ 和 $(v_1, v'_1) in (r_1)^v$，由于

$ (S compose (f.f thin v_1), S' compose (f.f thin v'_1)) in funr(r_1, (r_2)^(s t))^s $

可知若

#eqn("7.23", $ (v, v') in funr(r_1, (r_2)^(s t))^(s t) $)

则 $chevron.l S compose (f.f thin v_1), v chevron.r term iff chevron.l S' compose (f.f thin v'_1), v' chevron.r term$，因而由 (7.22) 可知 $chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term$。由于这对所有 $(S, S') in (r_2)^s$ 都成立，可知只要 $(v_1, v'_1) in (r_1)^v$，就有 $(v thin v_1, v' thin v'_1) in (r_2)^(s t)$。所以只要 (7.23) 成立，就有 $(v, v') in funr(r_1, (r_2)^(s t))$；这样我们就证明了 (7.21) 中的包含，这正是所需的。

转到 (7.20) 的证明，首先注意，由于 $(-)^(s t)$ 是膨胀的，我们有 $(r_1)^v subset.eq (r_1)^(v s t)$。所以，由于 $funr(-, -)$ 在第一个参数上显然是反序的，我们有 $funr((r_1)^(v s t), (r_2)^(s t)) subset.eq funr((r_1)^v, (r_2)^(s t))$；而 $funr((r_1)^v, (r_2)^(s t)) = funr(r_1, (r_2)^(s t))$，因为 $funr(-, -)$ 只依赖于其第一个参数所关联的值。因此，为了证明 (7.20)，我们只需证明

#eqn("7.24", $ funr(r_1, (r_2)^(s t)) subset.eq funr((r_1)^(v s t), (r_2)^(s t)) $)

为此，我们使用关于终止的如下事实

$ chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S, v thin v_1 chevron.r term $

它由图 7-2 中的定义立即可得。由此可知

#eqn("7.25", $ (chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term) iff (chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S' compose (x.v' thin x), v'_1 chevron.r term) $)

若 $(v, v') in funr(r_1, (r_2)^(s t))$ 且 $(v_1, v'_1) in (r_1)^v$，那么由 $funr(-, -)$ 的定义，我们有 $(v thin v_1, v' thin v'_1) in (r_2)^(s t)$。所以若 $(S, S') in (r_2)^s$，则

$ chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term $

因此由 (7.25)，我们有

$ chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S' compose (x.v' thin x), v'_1 chevron.r term $

由于这对所有 $(v_1, v'_1) in (r_1)^v$ 都成立，我们推出

$ (S, S') in (r_2)^s et (v, v') in funr(r_1, (r_2)^(s t)) ==> (S compose (x.v thin x), S' compose (x.v' thin x)) in (r_1)^(v s) $

所以对于任何 $(S, S') in (r_2)^s$ 和 $(v, v') in funr(r_1, (r_2)^(s t))$，由于 $(S compose (x.v thin x), S' compose (x.v' thin x)) in (r_1)^(v s)$，可知对任何 $(v_1, v'_1) in ((r_1)^(v s t))^v subset.eq ((r_1)^(v s))^t$，我们有 $chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S' compose (x.v' thin x), v'_1 chevron.r term$，因而由 (7.25) 有 $chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term$。由于这对所有 $(S, S') in (r_2)^s$ 都成立，可知 $(v thin v_1, v' thin v'_1) in (r_2)^(s t)$。因此只要 $(v, v') in funr(r_1, (r_2)^(s t))$，就有 $(v, v') in funr((r_1)^(v s t), (r_2)^(s t))$，这正是 (7.24) 所需的。□

*7.6.14　习题〔推荐，★〕*　证明定义 7.6.9 中的构造 (iii) 和 (iv) 满足

#eqn("7.26", $ {l_i = (r_i)^(s t) ii}^(s t v) = {l_i = (r_i)^(s t) ii} $)
#eqn("7.27", $ (lambda r . cal(R)(r)^(s t))^(s t v) = lambda r . cal(R)(r)^(s t) $)

（参见引理 7.6.13 的证明。）□

*7.6.15　引理*　对所有 ground type $Gnd$，$(IdG)^(s t v) = IdG$。□

*证明*　由于 $(-)^(s t)$ 是幂等的#footnote[此处所用的实为膨胀性。——译者注]（引理 7.6.5），我们有 $IdG subset.eq (IdG)^(s t)$；又由于 $IdG$ 是值关系，可知 $IdG subset.eq (IdG)^(s t v)$。为了证明反方向的包含，对每个类型为 $Gnd$ 的常量 $c$，考虑

$ "diverge" & eq.def (fun(f, b, Bool, f thin b, Bool)) tf \
  S_c & eq.def Id compose (x. "if" x = c "then" tf "else" "diverge") $

注意，对类型 $Gnd$ 的所有常量 $c'$，有

#eqn("7.28", $ chevron.l S_c, c' chevron.r term iff c = c' $)

此外，由于 $(c', c'') in IdG$ 当且仅当 $c' = c''$，我们有 $(S_c, S_c) in (IdG)^s$；所以若常量 $c$ 和 $c'$ 满足 $(c, c') in (IdG)^(s t)$，则我们有 $chevron.l S_c, c chevron.r term iff chevron.l S_c, c' chevron.r term$。所以由 (7.28)，$(c, c') in (IdG)^(s t)$ 蕴涵 $c = c'$；因此 $(IdG)^(s t v) subset.eq IdG$。□

*7.6.16　引理*　定义 7.6.9 中类型在项关系上的作用具有如下代换性质。对于任何满足 $ftv(T) subset.eq X, overline(X)$ 和 $ftv(T') subset.eq overline(X)$ 的类型 $T$ 和 $T'$，有 $(sb(X, T') T)[rv] = T[T'[rv], rv]$。□

*证明*　这由对类型 $T$ 的结构作归纳得出；对于 $T = X$ 的基础情形，使用引理 7.6.12。□

*7.6.17　引理〔逻辑关系的基本性质〕*　定义 7.6.10 的逻辑关系 $Delta$ 具有图 7-4 中定义的可代换性和相容性。□

*证明*　图 7-4 中的第一个可代换性性质（在用值代换值变量下封闭）之所以对 $Delta$ 成立，是因为 $Delta$ 是借助封闭代换来定义的。第二个可代换性性质（在用类型代换类型变量下封闭）之所以对 $Delta$ 成立，是因为引理 7.6.16。

现在考虑图 7-4 中给出的相容性性质。FML 项和值的文法（图 7-1）中的每个子句各对应一条。我们逐一考虑，对其中一些情形给出细节，其余的留作习题（附有解答）。

*值变量*：这一情形由定义 7.6.10 中 $Delta$ 的定义立即可得。

*常量*：我们必须对每个常量 $c$（比如说 $Typeof(c) = Gnd$）证明 $(c, c) in Gnd[rv] = (IdG)^(s t)$。而由 $IdG$ 的定义（图 7-5），$(c, c) in IdG$；并且由引理 7.6.5，$IdG subset.eq (IdG)^(s t)$。

*递归函数*：利用性质 (7.19)，以及每个 $T[rv]$ 都是可值化的因而是闭的这一事实（引理 7.6.12），递归函数的相容性性质化归为证明习题 7.6.18 中的性质。

*记录值*：这一情形由习题 7.6.19 中的性质得出。

*类型抽象*：这一情形由习题 7.6.20 中的性质得出。

*包值*：利用引理 7.6.16，这一情形容易由图 7-5 中 ${exists r, cal(R)(r)}$ 的定义得出。

*条件*：这一情形由习题 7.6.21 中的性质得出。

*运算*：鉴于引理 7.6.15，只要我们对任何（类型合适的）常量 $c_i$ 和运算符 $"op"$ 证明 $("op"(c_i ii), "op"(c_i ii)) in (IdG)^(s t)$，这一相容性性质就得出了。而如果 $"op"(c_i ii)$ 的值是常量 $c$，那么对于任何 $S$，

$ chevron.l S, "op"(c_i ii) chevron.r term iff chevron.l S, c chevron.r term $

因此对于任何 $(S, S') in (IdG')^s$（其中 $Gnd' = Typeof(c)$），我们有

$ chevron.l S, "op"(c_i ii) chevron.r term & iff chevron.l S, c chevron.r term \
  & iff chevron.l S', c chevron.r term && quad ("因为" (c, c) in "Id"_(Gnd')) \
  & iff chevron.l S', "op"(c_i ii) chevron.r term $

所以我们确实有 $("op"(c_i ii), "op"(c_i ii)) in (IdG)^(s t)$。

*应用*：这一情形相当于证明：若递归函数值 $v$ 和 $v'$ 对某些闭的项关系 $r_1$ 和 $r_2$ 满足 $(v, v') in funr(r_1, r_2)^(s t)$，则对任何 $(v_1, v'_1) in r_1$#footnote[此处应为 $(r_1)^v$。——译者注]，都有 $(v thin v_1, v' thin v'_1) in r_2$。而利用引理 7.6.13 的第一部分，这一性质由 $funr(-, -)$ 的定义立即得出：因为

$ (v, v') in funr(r_1, r_2)^(s t v) & = funr(r_1, (r_2)^(s t))^(s t v) && quad ("因为" r_2 "是闭的") \
  & = funr(r_1, (r_2)^(s t)) && quad ("由" (7.19)) \
  & = funr(r_1, r_2) && quad ("因为" r_2 "是闭的") $

*投影*：这一情形与前一情形类似，但使用习题 7.6.14 中的性质 (7.26) 而不是 (7.19)。

*类型应用*：这一情形与前一情形类似，使用习题 7.6.14 中的性质 (7.27)。

*拆包*：这一情形由习题 7.6.22 中的性质得出。

*顺序*：这一情形由习题 7.6.23 中的性质得出。□

*7.6.18　习题〔推荐，★★★〕*　设

$ F & eq.def fun(f, x, T_1, t, T_2) in Val(T_1 -> T_2) \
  F' & eq.def fun(f, x, T'_1, t', T'_2) in Val(T'_1 -> T'_2) \
  r_1 & in TRel(T_1, T'_1) \
  r_2 & in TRel(T_2, T'_2) $

满足 $r_2 = (r_2)^(s t)$ 以及

#eqn("7.29", $ (sb(f, v) sb(x, v_1) t, sb(f, v') sb(x, v'_1) t') in r_2 ", 对所有" (v, v') in funr(r_1, r_2) "和" (v_1, v'_1) in (r_1)^v $)

利用引理 7.6.8 中所确立的可值化项关系的可容许性性质，证明 $(F, F') in funr(r_1, r_2)$。□

*7.6.19　习题〔★★〕*　设对 $i in 1..n$，有 $v_i in Val(T_i)$、$v'_i in Val(T'_i)$ 以及满足 $r_i = (r_i)^(s t)$ 的 $r_i in TRel(T_i, T'_i)$。令

$ v & eq.def rcd(l_i = v_i ii) in Val(rcd(l_i : T_i ii)) \
  v' & eq.def rcd(l_i = v'_i ii) in Val(rcd(l_i : T'_i ii)) $

证明：若对 $i in 1..n$ 有 $(v_i, v'_i) in r_i$，则 $(v, v')$ 属于图 7-5 中定义的值关系 ${l_i = r_i ii}$。□

*7.6.20　习题〔★★〕*　设 $T$ 和 $T'$ 是至多含 $X$ 为自由变量的类型。假设对每个 $T_1, T'_1 in Typ$ 和 $r in TRel(T_1, T'_1)$，给定 $TRel(sb(X, T_1) T, sb(X, T'_1) T')$ 中的一个闭的项关系 $cal(R)(r)$（即 $cal(R)(r) = cal(R)(r)^(s t)$）。证明：若值 $v$ 和 $v'$ 满足

$ X tack v : T quad quad X tack v' : T' quad quad forall T_1, T'_1 in Typ, r in TRel(T_1, T'_1). thin (sb(X, T_1) v, sb(X, T'_1) v') in cal(R)(r) $

则 $(lambda X . v, lambda X . v')$ 属于图 7-5 中定义的值关系 $lambda r . cal(R)(r)$。□

*7.6.21　习题〔★★〕*　设 $(v, v') in ("Id"_Bool)^(s t)$ 且 $(t_1, t'_1), (t_2, t'_2) in r$，其中 $r in TRel(T, T')$ 是闭的（即 $r = r^(s t)$）。证明

$ ("if" v "then" t_1 "else" t_2, "if" v' "then" t'_1 "else" t'_2) $

属于 $r$。□

*7.6.22　习题〔★★〕*　设 $T$ 和 $T'$ 是至多含 $X$ 为自由变量的类型。假设对每个 $T_1, T'_1 in Typ$ 和 $r_1 in TRel(T_1, T'_1)$，给定 $TRel(sb(X, T_1) T, sb(X, T'_1) T')$ 中的一个闭的项关系 $cal(R)(r_1) = cal(R)(r_1)^(s t)$。再假设对某些闭类型 $T_2, T'_2 in Typ$，给定一个闭的项关系 $r_2 = (r_2)^(s t) in TRel(T_2, T'_2)$。证明：若项 $t$、$t'$ 满足

$ X, x : T tack t : T_2 quad quad X, x : T' tack t' : T'_2 $
$ forall T_1, T'_1 in Typ, r_1 in TRel(T_1, T'_1), (v_1, v'_1) in (r_1)^v. thin (sb(X, T_1) sb(x, v_1) t, sb(X, T'_1) sb(x, v'_1) t') in r_2 $

#footnote[原书此处误作 $(sb(X, T_1) sb(x, v_1) t, sb(X, T_1) sb(x, v_1) t)$，且 $(v_1, v'_1)$ 应取自 $cal(R)(r_1)^v$。——译者注]则只要 $(v, v') in {exists r_1, cal(R)(r_1)}^(s t v)$，就有

$ (unpk(X, x, v, t), unpk(X, x, v', t')) $

属于 $r_2$。□

*7.6.23　习题〔★★〕*　设给定 $r_1 in TRel(T_1, T'_1)$ 和 $r_2 in TRel(T_2, T'_2)$，其中 $r_1$ 是可值化的（即 $r_1 = (r_1)^(v s t)$），$r_2$ 是闭的（即 $r_2 = (r_2)^(s t)$）。证明：若项 $t_2$、$t'_2$ 满足

$ x : T_1 tack t_2 : T_2 quad quad x : T'_1 tack t'_2 : T'_2 quad quad forall (v_1, v'_1) in (r_1)^v. thin (sb(x, v_1) t_2, sb(x, v'_1) t'_2) in r_2 $

则只要 $(t_1, t'_1) in r_1$，就有

$ (lett(x, t_1, t_2), lett(x, t'_1, t'_2)) $

属于 $r_2$。□

*7.6.24　引理〔充分性〕*　逻辑关系 $Delta$ 是充分的（定义 7.5.1）。□

*证明*　设 $emptyset tack t Dl t' : T$；我们必须证明 $t term$ 成立当且仅当 $t' term$ 成立，或者等价地，

#eqn("7.30", $ chevron.l Id, t chevron.r term quad "当且仅当" quad chevron.l Id, t' chevron.r term $)

展开定义 7.6.10，闭类型 $T$ 的闭项 $t$ 和 $t'$ 是 $Delta$ 相关的这一假设，意味着 $(t, t') in T[thin]$，后者是类型 $T$ 在空的项关系列表上的作用。由引理 7.6.12，$T[thin]$ 是可值化的；所以 $(t, t') in T[thin]^(v s t)$。因此，为了证明 (7.30)，只需证明 $(Id, Id) in (T[thin]^v)^s$；而对于任何 $(v, v') in T[thin]^v$，

$ chevron.l Id, v chevron.r term quad "当且仅当" quad chevron.l Id, v' chevron.r term $

由图 7-2 中的公理 (S-NilVal) 平凡地成立。□

我们终于可以把所有部分组合起来，证明本节的主要结果了。与此同时，我们也完成了定理 7.5.7 的证明。

*7.6.25　定理〔$cx$ 等于 $Delta$ 等于 $ciu$〕*　FML 上下文等价 $cx$（如定理 7.5.3 所定义）与定义 7.6.10 的逻辑关系 $Delta$ 以及 ciu 等价 $ciu$（定义 7.5.5）重合：$Gamma tack t cx t' : T$ 成立，当且仅当 $Gamma tack t Dl t' : T$ 成立，当且仅当 $Gamma tack t ciu t' : T$ 成立。□

*证明*　只需证明下面的包含链成立：

$ cx class("relation", limits(subset.eq)^((1))) ciu class("relation", limits(subset.eq)^((3))) Dl class("relation", limits(subset.eq)^((2))) cx $

(1) 这是我们已在 §7.5 中证明的定理 7.5.7 的那一半。

(2) 我们还没有证明 $Delta$ 是等价关系；事实上，只有在证明了它与 $cx$ 和 $ciu$（容易看出它们是等价关系）重合之后，我们才能推出这一点。然而，我们已经证明了 $Delta$ 是相容的、可代换的和充分的（引理 7.6.17 和 7.6.24）。在定理 7.5.3 的证明中，我们把 $cx$ 构造为所有这样的尊重类型的关系的并，而不管它们是否也是等价关系；因此 $Delta$ 包含于 $cx$。

(3) 注意到 $ciu$ 和 $Delta$ 是怎样借助代换在开项上定义的，我们可以把引理 7.6.8 的第一部分与引理 7.6.12 结合起来，得到

#eqn("7.31", $ Gamma tack t ciu t' : T et Gamma tack t' Dl t'' : T ==> Gamma tack t Dl t'' : T $)

我们在定理 7.5.3 的证明中指出过，每个相容的项关系都是自反的。（这容易通过对项的结构作归纳来证明。）所以，由于 $Delta$ 是相容的（引理 7.6.17），它特别地是自反的。因此我们可以在 (7.31) 中取 $t' = t''$，推出 $Gamma tack t ciu t' : T$#footnote[原书此处误作 $cx$。——译者注] 蕴涵 $Gamma tack t Dl t' : T$。□

== 7.7　操作外延性 <atapl-7-7>

本节我们发展定理 7.6.25 的一些推论。既然我们知道上下文等价与 ciu 等价重合（定理 7.5.7），在给出 $cx$ 的一般性质时，我们尽可能只关注闭类型的闭项，因为开项的相应性质可以通过封闭代换得到。

*7.7.1　定理〔值的外延性〕*　现在我们给出各种类型的值的外延性原则；对于包值，这一原则是引言中讨论的最后那条原则（原则 7.3.6）的形式化。

+ *常量*：给定同一 ground type（比如说 $Gnd$）的常量 $c$、$c'$，$emptyset tack c cx c' : Gnd$ 成立当且仅当 $c = c'$。
+ *函数*：给定 $f : T_1 -> T_2, x : T_1 tack t : T_2$ 和 $f : T_1 -> T_2, x : T_1 tack t' : T_2$，分别把递归函数值 $fun(f, x, T_1, t, T_2)$ 和 $fun(f, x, T_1, t', T_2)$ 记为 $v$ 和 $v'$，那么 $emptyset tack v cx v' : T_1 -> T_2$ 当且仅当对所有 $emptyset tack v_1 : T_1$，都有 $emptyset tack sb(f, v) sb(x, v_1) t cx sb(f, v') sb(x, v_1) t' : T_2$。
+ *记录*：给定值 $emptyset tack v_i : T_i$ 和 $emptyset tack v'_i : T_i$（$i in 1..n$），那么 $emptyset tack rcd(l_i = v_i ii) cx rcd(l_i = v'_i ii) : rcd(l_i : T_i ii)$ 当且仅当对每个 $i in 1..n$，$emptyset tack v_i cx v'_i : T_i$。
+ *类型抽象*：给定 $X tack v : T$ 和 $X tack v' : T$，那么 $emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当对所有闭类型 $T'$，$emptyset tack sb(X, T') v cx sb(X, T') v' : sb(X, T') T$。
+ *包*：对于任何闭存在类型 $ex(X, T)$、闭类型 $T_1$、$T_2$ 以及值 $emptyset tack v_i : sb(X, T_i) T$（$i = 1, 2$），如果存在某个项关系 $r in TRel(T_1, T_2)$ 使得 $(v_1, v_2) in T[r]$，那么
  $ emptyset tack pk(T_1, v_1, ex(X, T)) cx pk(T_2, v_2, ex(X, T)) : ex(X, T) $
  成立。□

*证明*

+ 常量的性质由引理 7.6.15 与定理 7.6.25 结合得出。
+ 设对所有 $emptyset tack v_1 : T_1$，有
  #eqn("7.32", $ emptyset tack sb(f, v) sb(x, v_1) t cx sb(f, v') sb(x, v_1) t' : T_2 $)
  其中 $v$ 和 $v'$ 如定理的第 2 部分。为了证明 $emptyset tack v cx v' : T_1 -> T_2$，由定理 7.6.25，只需证明 $emptyset tack v Dl v' : T_1 -> T_2$，即 $(v, v') in (T_1 -> T_2)[thin] = funr(T_1[thin], T_2[thin])^(s t)$。事实上我们证明 $(v, v') in funr(T_1[thin], T_2[thin])$。为此我们必须证明：若 $(v_1, v'_1) in T_1[thin]^v$，则 $(v thin v_1, v' thin v'_1) in T_2[thin]$。再次由定理 7.6.25，这等同于证明：若 $emptyset tack v_1 cx v'_1 : T_1$，则 $emptyset tack v thin v_1 cx v' thin v'_1 : T_2$。正如推论 7.5.8 中所指出的，我们可以把函数应用的基本归约变为一个 ciu 等价，因而由定理 7.6.25 变为一个上下文等价：
  #eqn("7.33", $ emptyset tack v thin v_1 cx sb(f, v) sb(x, v_1) t : T_2 $)
  对 $v' thin v'_1$ 也类似。因此我们只需证明：若 $emptyset tack v_1 cx v'_1 : T_1$，则 $emptyset tack sb(f, v) sb(x, v_1) t cx sb(f, v') sb(x, v'_1) t' : T_2$。而这利用 $cx$ 的自反性和可代换性由假设 (7.32) 得出。这样我们就确立了第 2 条性质的一半（困难的那一半）。反过来，若 $emptyset tack v cx v' : T_1 -> T_2$，那么对任何 $emptyset tack v_1 : T_1$，$cx$ 的相容性给出 $emptyset tack v thin v_1 cx v' thin v_1 : T_2$；然后与前面一样，我们可以与 (7.33) 复合，得到 (7.32)。
+ 我们把记录的外延性性质留作习题（7.7.2）。
+ 对于类型抽象的性质，设
  #eqn("7.34", $ forall T' in Typ. quad emptyset tack sb(X, T') v cx sb(X, T') v' : sb(X, T') T $)
  注意，由于 $Delta$ 与 $cx$ 重合（定理 7.6.25），它是自反的，因此 $X tack v Dl v : T$ 成立。按照定义 7.6.10，这意味着对所有 $T_1, T'_1 in Typ$ 和 $r in TRel(T_1, T'_1)$，有 $(sb(X, T_1) v, sb(X, T'_1) v) in T[r]$。由于 $T[r]$ 是闭的（引理 7.6.12），我们可以把 (7.34) 与引理 7.6.8 的第一部分结合起来（凭借定理 7.6.25，用 $cx$ 代替 $ciu$），得出对所有 $r$ 有 $(sb(X, T_1) v, sb(X, T'_1) v') in T[r]$。然后利用推论 7.5.8(v) 中的等价，我们有
  $ forall T_1, T'_1 in Typ, r in TRel(T_1, T'_1). quad ((lambda X . v) T_1, (lambda X . v') T'_1) in T[r] $
  因此 $(lambda X . v, lambda X . v')$ 属于 $lambda r . T[r]$。由于 $lambda r . T[r] subset.eq (lambda r . T[r])^(s t)$，而后者按定义等于 $(forall X . T)[thin]$，我们有 $emptyset tack lambda X . v Dl lambda X . v' : forall X . T$，因而由定理 7.6.25，$emptyset tack lambda X . v cx lambda X . v' : forall X . T$。这样我们就确立了第 4 条性质的一半（困难的那一半）。另一半的论证与性质 2 的论证类似，使用推论 7.5.8(v) 和 $cx$ 的同余性质。
+ 最后，让我们考虑包值的外延性性质。（注意，与其他四条不同，这一条只给出了上下文等价的充分条件；下面的例 7.7.4 表明这一条件不是必要的。）若 $(v_1, v_2) in T[r]$，则由定义 7.6.9 我们有
  $ (pk(T_1, v_1, ex(X, T)), pk(T_2, v_2, ex(X, T))) & in {exists r, T[r]} \
    & subset.eq {exists r, T[r]}^(s t) \
    & = ex(X, T)[thin] $
  于是 $emptyset tack pk(T_1, v_1, ex(X, T)) Dl pk(T_2, v_2, ex(X, T)) : ex(X, T)$，我们可以应用定理 7.6.25 得到所要的上下文等价。□

*7.7.2　习题〔★★，↛〕*　利用定理 7.6.25、推论 7.5.8 以及定义 7.6.9 中项关系 ${l_i = r_i ii}$ 的定义，推出定理 7.7.1 的外延性性质 3。□

为了看看定理 7.7.1(5) 在实践中如何使用，我们将应用它来确立引言中例 7.3.5 的上下文等价。

*7.7.3　例*　回忆例 7.3.5 中的类型 Semaphore 及其值 semaphore1、semaphore2。为了用定理 7.7.1(5) 证明 $emptyset tack "semaphore1" cx "semaphore2" : "Semaphore"$，只需证明 $(v_1, v_2) in T[r]$，其中

$ T & eq.def {"bit" : X, "flip" : X -> X, "read" : X -> Bool} \
  v_1 & eq.def {"bit" = tf, "flip" = lambda x : Bool . "not" x, "read" = lambda x : Bool . x} \
  v_2 & eq.def {"bit" = 1, "flip" = lambda x : Int . 0 - 2 * x, "read" = lambda x : Int . x >= 0} $

#footnote[原书 $v_1$ 中 read 的参数类型误作 Int。——译者注]而 $r in VRel(Bool, Int)$ 为

$ r eq.def & {(tf, m) | m = (-2)^n "对某个偶数" n >= 0} union \
  & {(ff, m) | m = (-2)^n "对某个奇数" n >= 0} $

由于 $r$ 是值关系，我们可以利用引理 7.6.13 把 $T[r]$ 稍加化简：

$ T[r] & eq.def {"bit" = r^(s t), "flip" = funr(r^(s t), r^(s t))^(s t), "read" = funr(r^(s t), "Id"_Bool^(s t))^(s t)}^(s t) \
  & = {"bit" = r^(s t), "flip" = funr(r, r^(s t))^(s t), "read" = funr(r, "Id"_Bool^(s t))^(s t)}^(s t) $

所以，由于 $(-)^(s t)$ 是膨胀的，为了证明 $(v_1, v_2) in T[r]$，只需证明

$ (tf, 1) & in r \
  (lambda x : Bool . "not" x, lambda x : Int . 0 - 2 * x) & in funr(r, r^(s t)) \
  (lambda x : Bool . x, lambda x : Int . x >= 0) & in funr(r, "Id"_Bool^(s t)) $

这些由 $r$ 的定义得出——第一条是平凡的，后两条则需要把 $funr(-, -)$ 的定义与如下事实（引理 7.6.8）结合起来：诸如 $r^(s t)$ 和 $"Id"_Bool^(s t)$ 这样的闭关系尊重 ciu 等价。例如，若 $(v_1, v'_1) in r$，则 $(lambda x : Bool . "not" x) v_1$ 和 $(lambda x : Int . 0 - 2 * x) v'_1$ 分别 ciu 等价于 $r$ 相关的值 $v_2$ 和 $v'_2$；于是，由于 $(v_2, v'_2) in r subset.eq r^(s t)$ 并且后者是闭的，我们有 $((lambda x : Bool . "not" x) v_1, (lambda x : Int . 0 - 2 * x) v'_1) in r^(s t)$。由于这对所有 $(v_1, v'_1) in r$ 都成立，我们得到 $(lambda x : Bool . "not" x, lambda x : Int . 0 - 2 * x)$ 属于 $funr(r, r^(s t))$。□

定理 7.7.1(5) 给出了包值上下文等价的一个充分条件，但这一条件不是必要的：即使不存在使 $(v_1, v_2) in T[r]$ 的 $r in TRel(T_1, T_2)$，$pk(T_1, v_1, ex(X, T))$ 也可能与 $pk(T_2, v_2, ex(X, T))$ 上下文等价。本节其余部分致力于给出这一令人不快的现象的一个例子（它基于 Ian Stark 的一个建议，源自我们在 Pitts 和 Stark（1993）中关于函数和动态分配的名字的逻辑关系的合作研究）。

*7.7.4　例*　考虑下面的类型和项。

$ P & eq.def (X -> Bool) -> Bool \
  Q & eq.def ex(X, P) \
  N & eq.def forall X . X \
  "diverge" & eq.def (fun(f, b, Bool, f thin b, Bool)) tf \
  G & eq.def fun(g, f, N -> Bool, "diverge", Bool) $

```
G′ = fun g(f:Bool→Bool) =
       (if f true then
          if f false then diverge else true
        else diverge) : Bool.
```

因此，$N$ 是一个没有值的类型（习题 7.7.6）；$G$ 是一个应用于类型 $N -> Bool$ 的任何值时都发散的函数；而 $G'$ 是一个应用于类型 $Bool -> Bool$ 的任何值时都发散的函数，除非该值（例如恒等函数）把 $tf$ 映为 $tf$、把 $ff$ 映为 $ff$，这时它返回 $tf$。我们断言

(i) 不存在使 $(G, G') in P[r]$ 成立的 $r in TRel(N, Bool)$，

(ii) 但尽管如此，$emptyset tack pk(N, G, Q) cx pk(Bool, G', Q) : Q$。□

*证明*　对于 (i)，注意 $N$ 的定义蕴涵 $Val(N) = emptyset$，即不存在类型 $N$ 的闭值（习题 7.7.6）。所以任何 $r in TRel(N, Bool)$ 都满足 $r^v = emptyset$。现在

$ P[r]^v & eq.def ((X -> Bool) -> Bool)[r]^v \
  & eq.def funr((X -> Bool)[r], "Id"_Bool^(s t))^(s t v) \
  & = funr((X -> Bool)[r], "Id"_Bool^(s t)) && quad "利用 (7.19)" \
  & eq.def funr(funr(r^(v s t), "Id"_Bool^(s t))^(s t), "Id"_Bool^(s t)) \
  & = funr(funr(r^(v s t), "Id"_Bool^(s t))^(s t v), "Id"_Bool^(s t)) && quad "由" funr(-, -) "的定义" \
  & = funr(funr(r^(v s t), "Id"_Bool^(s t)), "Id"_Bool^(s t)) && quad "利用 (7.19)" \
  & = funr(funr(r, "Id"_Bool^(s t)), "Id"_Bool^(s t)) && quad "利用 (7.20)" \
  & = funr(funr(r^v, "Id"_Bool^(s t)), "Id"_Bool^(s t)) && quad "由" funr(-, -) "的定义" $

由于 $r^v = emptyset$，我们有 $funr(r^v, "Id"_Bool^(s t)) = Val(N -> Bool) times Val(Bool -> Bool)$；并且由定理 7.6.25 我们知道 $"Id"_Bool^(s t)$ 是关系 ${(t, t') | emptyset tack t cx t' : Bool}$。因此

$ P[r]^v = {(v, v') | & emptyset tack v thin v_1 cx v' thin v'_1 : Bool \
  & "对所有" v_1 in Val(N -> Bool) "和" v'_1 in Val(Bool -> Bool) "成立"} $

然而，如果取 $v_1$ 和 $v'_1$ 为值

$ v_1 & eq.def fun(f, x, N, "diverge", Bool) \
  v'_1 & eq.def fun(f, x, Bool, x, Bool) $

那么 $emptyset tack G thin v_1 cx G' thin v'_1 : Bool$ 就不成立，因为 $G thin v_1$ 的求值不终止，而 $G' thin v'_1$ 的求值终止。因此对任何 $r in TRel(N, Bool)$，$(G, G') in.not P[r]^v$。

转到 (ii) 的证明。既然我们知道它不能由定理 7.7.1 中包值的外延性原则推出，我们就只得用蛮力来证明这个上下文等价。图 7-2 中定义的终止关系为证明 ciu 等价、进而证明上下文等价提供了一种可能的策略（尽管相当乏味）——可以称之为*终止归纳*。因此，为了证明 (ii)，只需证明这两个项是 ciu 等价的：

$ forall S. quad chevron.l S, pk(N, G, Q) chevron.r term iff chevron.l S, pk(Bool, G', Q) chevron.r term $

如果试图对终止 $chevron.l -, - chevron.r term$ 的推导作归纳（对所有 $S$ 同时进行）来做到这一点，很快就会意识到需要一个更强的归纳假设：对所有帧栈 $S$ 和项 $t$，证明

$ & chevron.l sb(x, pk(N, G, Q)) S, sb(x, pk(N, G, Q)) t chevron.r term \
  "当且仅当" & chevron.l sb(x, pk(Bool, G', Q)) S, sb(x, pk(Bool, G', Q)) t chevron.r term $

可以对图 7-2 中终止关系的定义作归纳（对所有 $S$ 和 $t$ 同时进行）来证明这一点。我们略去细节，只指出唯一困难的归纳步骤是在 $t$ 形如 $"let" {* X, g} = x "in" t'$ 时的基本归约 (R-UnpackPack)（图 7-2#footnote[原书此处误作“图 7-3”。——译者注]）。对于这一步，可以先对所有帧栈 $S$ 和项 $t$ 证明

$ & chevron.l sb(X, N) sb(g, G) S, sb(X, N) sb(g, G) t chevron.r term \
  "当且仅当" & chevron.l sb(X, Bool) sb(g, G') S, sb(X, Bool) sb(g, G') t chevron.r term $

这也是通过对终止关系的定义作归纳来证明的。我们再次略去细节，只指出现在唯一困难的归纳步骤是在 $t$ 对某个值 $v$ 形如 $g thin v$ 时的基本归约 (R-AppAbs)。为了证明这一步，可以使用下面的引理 7.7.5。这条引理正是 (ii) 中的上下文等价之所以成立的核心原因：如果提供给 $G'$ 的参数是足够多态的（这由存在抽象来保证），那么当它特化到 Bool 时，就不可能具有区分 $G'$ 与 $G$ 的发散行为所需的功能（$tf |-> tf$，$ff |-> ff$）。□

*7.7.5　引理*　对于任何满足 $X, g : P tack v : X -> Bool$ 的值 $v$，$G'(sb(X, Bool) sb(g, G') v)$ 的求值不终止。□

*证明*　为了证明这一点，我们可以使用上一节中的逻辑关系。考虑 $VRel(Bool, Bool)$ 中的如下值关系：

$ r eq.def {(tf, tf), (ff, ff), (tf, ff)} $

注意

#eqn("7.35", $ (X -> Bool)[r]^v eq.def funr(r^(v s t), "Id"_Bool^(s t))^(s t v) limits(=)^((7.20)) funr(r, "Id"_Bool^(s t))^(s t v) limits(=)^((7.19)) funr(r, "Id"_Bool^(s t)) $)

因此

#eqn("7.36", $ P[r]^v & eq.def funr((X -> Bool)[r], "Id"_Bool^(s t))^(s t v) = funr((X -> Bool)[r]^v, "Id"_Bool^(s t))^(s t v) \
  & limits(=)^((7.35)) funr(funr(r, "Id"_Bool^(s t)), "Id"_Bool^(s t))^(s t v) limits(=)^((7.19)) funr(funr(r, "Id"_Bool^(s t)), "Id"_Bool^(s t)) $)

若 $(v_1, v'_1) in funr(r, "Id"_Bool^(s t))$，那么由于 $(tf, tf), (ff, ff) in r$，并且 $"Id"_Bool^(s t)$ 就是上下文等价（定理 7.6.25），我们得到

$ emptyset tack v_1 thin tf cx v'_1 thin tf : Bool quad quad emptyset tack v_1 thin ff cx v'_1 thin ff : Bool $

所以利用推论 7.5.8(iii) 和 $cx$ 的同余性质，我们有

```
G′ v1 =ctx (if v1 true then
              if v1 false then diverge else true
            else diverge)
      =ctx (if v′1 true then
              if v′1 false then diverge else true
            else diverge)
      =ctx G′ v′1
```

因此只要 $(v_1, v'_1) in funr(r, "Id"_Bool^(s t))$，就有 $(G' thin v_1, G' thin v'_1) in "Id"_Bool^(s t)$；所以由 (7.36)，$(G', G') in P[r]^v$。因此利用引理 7.6.17，我们有

$ (sb(X, Bool) sb(g, G') v, sb(X, Bool) sb(g, G') v) & in (X -> Bool)[r]^v \
  & = funr(r, "Id"_Bool^(s t)) quad "由 (7.35)" $

所以，由于 $(tf, ff) in r$，我们得到

$ (sb(X, Bool) sb(g, G') v thin tf, sb(X, Bool) sb(g, G') v thin ff) in "Id"_Bool^(s t) $

于是 $(sb(X, Bool) sb(g, G') v) tf$ 和 $(sb(X, Bool) sb(g, G') v) ff$ 是类型 Bool 的上下文等价的闭项。因此，不可能前者求值为 $tf$ 而后者求值为 $ff$（参见习题 7.5.10）；而在这种情况下，按 $G'$ 的定义，$G'(sb(X, Bool) sb(g, G') v)$ 的求值必定不终止。□

*7.7.6　习题〔★，↛〕*　通过考虑由图 7-1 中的规则可能得到的定型推导，证明不存在满足 $emptyset tack v : forall X . X$ 的值 $v$。（注意，注 7.4.1 中提到的对全称量化类型的值的语法限制在这里起着关键作用。）□

*7.7.7　注〔不终止的作用〕*　例 7.7.4 表明，这里给出的逻辑关系对于证明 FML 中存在类型的值的上下文等价是不完备的。该例子利用了这样一个事实：由于存在递归函数值，FML 项的求值不一定终止。然而，不完备性的根源似乎更多地与没有值的类型（如 $forall X . X$）的存在有关，而不是与不终止有关。Eijiro Sumii（私人通信）提出了例 7.7.4 的如下“终止”版本：

$ P & eq.def (X -> Bool) -> Bool \
  Q & eq.def ex(X, P) \
  N & eq.def forall X . X \
  H & eq.def lambda f : N -> Bool . thin ff $

```
H′ = λf:Bool→Bool.
       (if f true then
          if f false then false else true
        else false) : Bool.
```

考虑只有非递归函数抽象的 FML 版本（即只有 $lambda x : T . t$ 而没有 $fun(f, x, T, t, T')$）。在这个版本中求值是终止的。所以为了不平凡，上下文等价应当用在所有 ground type 的上下文中观察收敛到同一个 ground 值来表述。对项关系和栈关系上的运算 $(-)^s$ 和 $(-)^t$ 的定义作相应的修改，就可以为这个终止的 FML 版本发展出一个逻辑关系。例 7.7.4 中的性质 (i) 和 (ii) 在这个版本中似乎对 $H$ 和 $H'$ 也成立（第一条用我们给出的同样论证，第二条则用一个不同的论证，但它仍然取决于例 7.7.4 的证明末尾的那个观察）。我们把对此的研究作为一个扩展习题留给读者。□

引理 7.7.5 的证明利用了 FML 中多态类型的“关系参数性”性质。事实上，关于类型抽象值的性质，定理 7.6.25 告诉我们的远不止定理 7.7.1(4) 的外延性性质。

*7.7.8　定理〔∀ 类型的关系参数性〕*　给定 $X tack v : T$ 和 $X tack v' : T$，那么 $emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当对所有闭类型 $T_1, T'_1 in Typ$ 和所有项关系 $r in TRel(T_1, T'_1)$，都有 $(sb(X, T_1) v, sb(X, T'_1) v') in T[r]$。□

*证明*　由定理 7.6.25，我们有：$emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当 $emptyset tack lambda X . v Dl lambda X . v' : forall X . T$，即当且仅当 $(lambda X . v, lambda X . v') in (forall X . T)[thin] = (lambda r . T[r])^(s t)$。由于 $lambda X . v$ 和 $lambda X . v'$ 是值，后者成立当且仅当 $(lambda X . v, lambda X . v') in (lambda r . T[r])^(s t v)$，而由引理 7.6.12 和习题 7.6.14，$(lambda r . T[r])^(s t v) = lambda r . T[r]$。因此 $emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当 $(lambda X . v, lambda X . v') in lambda r . T[r]$。按定义（图 7-5），这成立当且仅当对所有闭类型 $T_1, T'_1 in Typ$ 和所有项关系 $r in TRel(T_1, T'_1)$，$((lambda X . v) T_1, (lambda X . v') T'_1) in T[r]$；而后者成立当且仅当 $(sb(X, T_1) v, sb(X, T'_1) v') in T[r]$，因为 $(lambda X . v) T_1 ciu sb(X, T_1) v$ 且 $(lambda X . v') T'_1 ciu sb(X, T'_1) v'$（所以我们可以使用引理 7.6.8 和 7.6.12）。□

定理 7.7.1(4) 的作用在于给出一种方法，用来确立两个类型抽象值是上下文等价的。相比之下，定理 7.7.8 的作用在于给我们提供以类型变量为参数的值族的有用性质。给定这样一个值 $X tack v : T$，由于 $cx$ 是自反的，我们有 $emptyset tack lambda X . v cx lambda X . v : forall X . T$；因此该定理有如下推论。

*7.7.9　推论*　给定值 $X tack v : T$，对所有 $T_1, T'_1 in Typ$ 和所有 $r in TRel(T_1, T'_1)$，都有 $(sb(X, T_1) v, sb(X, T'_1) v) in T[r]$。□

这类“关系参数性”性质常常可以用来证明上下文等价：我们已经在引理 7.7.5 的证明中看到了一个例子，其他例子可以在 Pitts（2000）、Bierman、Pitts 和 Russo（2000）以及 Johann（2002）中找到。然而，FML 中函数应用和类型抽象的严格性意味着它并不满足人们可能期望的所有参数性性质。例如，Pitts（2000）§7 中证明了

$ ex(X, T) tilde.equiv forall Y . (forall X . T -> Y) -> Y $

在该文研究的 PCF（Plotkin，1977）的多态版本中成立（其中 $tilde.equiv$ 是“在上下文等价意义下的双射”——见原则 7.3.4）。然而这一双射对 FML 一般不成立（习题 7.7.10）。

*7.7.10　习题〔★★★〕*　考虑例 7.7.4 中的类型 $N eq.def forall X . X$，你已在习题 7.7.6 中证明了它没有闭值。证明不可能存在值

$ i & in Val(ex(X, N) -> forall Y . (forall X . N -> Y) -> Y) \
  j & in Val((forall Y . (forall X . N -> Y) -> Y) -> ex(X, N)) $

使得它们在如下意义下互逆：

$ p : ex(X, N) & tack j(i thin p) cx p : ex(X, N) \
  y : forall Y . (forall X . N -> Y) -> Y & tack i(j thin y) cx y : forall Y . (forall X . N -> Y) -> Y $
□

*7.7.11　习题〔★★★，↛〕*　验证注 7.3.7 中关于原则 7.3.4 是原则 7.3.6 的特例的断言。为此，你首先必须给出原则 7.3.4 中所提到的 FML 类型在双射上的作用的定义。□

== 7.8　注记 <atapl-7-8>

本章是 Pitts（1998）的修订扩充版，也借鉴了 Pitts（2000）中的材料。

在讨论有类型操作推理时，我们集中讨论了对程序片段的上下文等价的推理。上下文等价按构造是同余关系，因此在推导片段之间的等价时，它允许我们使用通常形式的等式推理（等量代换等量）。然而，它的定义并不便于确立启动这种推理所需的基本定律。为了绕过这个问题，我们研究了上下文等价的两种刻画：ciu 等价（定义 7.5.5）和某种基于操作的逻辑关系（定义 7.6.10）。

上下文等价的非形式概念（定义 7.3.2）已经针对种类繁多的程序设计语言进行了研究。如果语言的操作语义涉及非确定性——通常是因为语言支持某种形式的并发或交互式计算——那么上下文等价往往会把太多的程序视为同一，于是转而使用各种余归纳的互模拟等价概念（例如，参见 Sangiorgi 和 Walker#footnote[即 Davide Sangiorgi 与 David Walker 合著的 _The π-Calculus_；原书此处及参考文献把合著者误记作“David”。——译者注]，2001 的教材）。但即使我们停留在具有确定性操作语义的语言的范围之内，仍然可以问：本章的结果对于添加更多特性——例如递归数据类型、可变状态以及 Objective Caml 风格的面向对象特性——在多大程度上是稳定的。

ciu 等价在这方面具有相当健壮的优点——在存在这些特性的情况下，它仍可以提供上下文等价的一种刻画（Honsell、Mason、Smith 和 Talcott，1995；Talcott，1998）。然而，它的用处主要局限于确立诸如推论 7.5.8 中的转换这样的基本定律；如果不借助我们在例 7.7.4 的证明中简述的那种乏味的“终止归纳”，就不能直接用它来确立诸如定理 7.7.1 中的那些外延性性质。ciu 等价与已应用于函数式语言和基于对象的语言的某些“应用式互模拟等价”概念（Gordon，1995，1998）关系相当密切，因为它们的同余性质都可以用 Howe（1996）的一种巧妙技术来确立。应用式互模拟等价的优点在于它的定义中内置了外延性；所以当它确实与上下文等价重合时，这就提供了一种确立 $cx$ 的某些外延性性质的方法（例如定理 7.7.1 中的 (1)–(4)，但据我所知，不包括包值的性质 (5)）。

本章发展的这种基于操作的逻辑关系，为上下文等价提供了非常强大的分析手段。我们不仅用它证明了 FML 的转换和简单的外延性原则，还证明了 $cx$ 的一些相当微妙的性质，例如定理 7.7.1(5) 和 7.7.8。类似的逻辑关系可以用来证明 ML 式引用以及线性类型的一些性质：参见 Pitts 和 Stark（1998），Bierman、Pitts 和 Russo（2000），以及 Pitts（2002）。遗憾的是，逻辑关系的特征——函数相关当且仅当它们把相关的参数映为相关的结果——使得在存在“递归特性”时很难定义它们。我所说的递归特性，是指这样一些程序设计语言特性：在指称语义中，它们导致人们必须求解这样的论域方程，其中被定义的论域既正向出现（在偶数个函数空间构造的左边），又负向出现（在奇数个函数空间构造的左边）。涉及函数类型的递归数据类型会导致这样的论域方程；ML 中使用指向函数的引用也是如此。利用诸如 Pitts（1996）中的那些技术，可以在具有这些特性的语言的指称语义中定义合适的逻辑关系，但它们告诉我们的是指称相等的性质，而指称相等往往是上下文等价的一个很差的（尽管是安全的）近似。由于这个原因，人们试图发展这些指称逻辑关系在语法上的类似物：参见 Birkedal 和 Harper（1999）。展开定理（定理 7.4.4）为这样的方法提供了基础。然而，要取得进一步的进展，似乎需要一个全新的想法。因此我留下最后一道习题，它的解答不包括在本书中。

*7.8.1　习题〔★★★★…，↛〕*　像 TAPL 第 20 章图 20-1 那样，用同构递归类型 $mu X . T$ 扩展 FML。通过寻找一个如 §7.6 那样基于操作的逻辑关系或者用别的方法，尝试为这一扩展的语言证明我们在本章中为 FML 发展的那类上下文等价的性质。（对于 $T$ 中不含 $X$ 的负向出现的同构递归类型 $mu X . T$ 这一特殊情形，尽管是针对非严格函数式语言的，参见 Johann（2002）。Vouillon 和 Melliès（2004）中递归多态的广义理想模型使用了与我们在 §7.6 中所用的同一种 Galois 连接，很可能有助于阐明这一习题。Sumii 和 Pierce［2005］最近的工作也与之相关。）□
