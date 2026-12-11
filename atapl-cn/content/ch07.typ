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

本章的目的是通过例子说明一些推理程序等价性的方法，这些方法直接基于所讨论的程序设计语言的类型系统和操作语义。我们将集中讨论如何推理抽象数据类型的不同表示之间的等价性。这是一个绝佳的例子：这类方法为什么有用，一看便知；而在存在不终止和递归的情况下，要得到可靠的推理原则，又必须解决一些不平凡的问题。我们不只处理抽象数据类型，而是涵盖完整的存在类型，所用的程序设计语言把 ML 的一个纯片段（包括记录和递归函数）与 System F 结合在一起。

== 7.1　引言 <atapl-7-1>

正如 TAPL 第 24 章所解释的，程序设计语言有各种与信息隐藏有关的特性，要解释它们、弄清它们之间的联系，涉及存在量化类型变量的类型系统是一个有用的基础。要确立这类对信息隐藏的类型论解释具有哪些性质，就需要一套关于存在类型表达式的语义等价理论。在这方面，使用表达式之间以类型为索引的关系族的方法已被证明非常有用。对有类型演算的关系性质的研究，可以追溯到 Plotkin（1973）和 Statman（1985）针对简单类型 λ 演算提出的逻辑关系（第 6 章中讨论过），以及 Reynolds（1983）针对多态类型提出的关系参数性概念。与本章的例子更相关的，是 Mitchell 的一条原则：如果两个程序涉及高阶函数，并使用了同一抽象数据类型的不同实现，那么只要这些实现之间存在模拟关系，就可以确立两个程序的指称等价（Mitchell，1991a）。Plotkin 和 Abadi（1993）推广了这一原则，使之涵盖 Girard–Reynolds 多态 λ 演算的所有（可能是非直谓的）存在类型。

这些工作的一个特点是，它们针对程序设计语言的指称模型建立证明原则。这样的原则与程序的操作行为是否相关，取决于把操作语义和指称语义联系起来的“吻合度”结果（有些已发表，有些没有）。上述工作的另一个特点是，它们不处理一般递归定义的使用，因此所考虑的语言都不是图灵完备的。学界流传着一个共识：有一种证明存在类型上指称相等的原则，以某些模拟关系的存在来表述；即使语言中有递归定义的高阶类型函数，只要对关系的概念施加某些可容许性条件，这一原则也依然有效。事实上，Pitts（2000）给出了定义基于操作的逻辑关系的技术；我们将在本章中看到，利用这些技术，关系应满足的可容许性条件，以及存在类型上操作等价的相应证明原则，都可以直接而且相当简单地用程序设计语言的语法和操作语义来表述，而这个语言把存在类型与递归定义的高阶函数结合在一起。我们所用的程序设计语言把 ML 的一个纯片段（包括记录和递归函数）与 Girard（1972）和 Reynolds（1974）的多态 λ 演算结合在一起。

== 7.2　概览 <atapl-7-2>

要充分利用本章，你应当对 TAPL 第 23 和 24 章有一定的了解。本章的材料在技术上相当错综复杂（特别是 §7.6 中逻辑关系的定义和性质），很容易只见树木不见森林。所以下面先给出本章的一个概览。

*程序的等价*　程序设计语言的形式语义有一个应用，就是用数学上精确的定义说明：一个程序与另一个程序语义相等，究竟是什么意思。本章使用操作语义，并讨论一个称为*上下文等价*的程序等价概念（§7.5）。

*外延性原则*　要推理程序等价，最好先确立相应证明方法的有效性。最基本的方法是利用同余性质，即以“等量代换等量”的方式推理；上下文等价按构造就具有这一性质。在 §7.3#footnote[原书此处误作“§7.1”。——译者注]中，我们非形式地讨论证明抽象数据类型的实现之间上下文等价的一些方法。讨论最终得出外延性原则 7.3.6。本章的一个目标，就是用数学上精确的方式表述这一原则，并确立它的有效性。

*逻辑关系*　外延性原则是用示例语言的项之间尊重类型的关系来表述的。为了精确地表述并证明这一原则，我们用某个“逻辑关系”（§7.6）给出上下文等价的另一种刻画。我们的语言把高阶递归函数与完全非直谓的多态类型结合在一起，这迫使我们采用一种定义相当困难的逻辑关系。第 6 章介绍了逻辑关系的另一种用法，其定义较为简单，正好可以作为本章的热身。

== 7.3　示例与动机 <atapl-7-3>

本节给出一些例子，说明为什么要用逻辑关系来推理存在类型。

首先，让我们回忆 TAPL 第 24 章中涉及存在量化类型变量的表达式的语法。如果 $T$ 是一个类型表达式，$X$ 是一个类型变量，那么我们写 $ex(X, T)$ 表示相应的存在量化类型。$X$ 在 $T$ 中的自由出现，在这个类型表达式中成为绑定出现。我们写 $sb(X, S) T$ 表示用类型 $S$ 代换 $T$ 中 $X$ 的所有自由出现的结果，必要时对绑定类型变量改名以避免捕获。#footnote[在本章中，我们总是把只在绑定变量名上有区别的表达式（无论是类型还是项）视为同一。]如果 $t$ 是一个类型为 $sb(X, S) T$ 的项，那么我们可以把类型 $S$ 和项 $t$ “打包”在一起，得到具有所示存在类型的项

#eqn("7.1", $ pk(S, t, ex(X, T)) $)

为了消去这样的项，我们使用形式

#eqn("7.2", $ unpk(X, x, t_1, t_2) $)

这是一个绑定构造：类型变量 $X$ 和值变量 $x$ 在 $t_2$ 中的自由出现，在整个项中成为绑定出现。这种项的定型如下：

#pad(x: 2em)[如果 $t_1$ 的类型为 $ex(X, T)$，并且假设变量 $x$ 的类型为 $T$ 时 $t_2$ 的类型为 $T_2$，那么_只要 $X$ 不在 $T_2$ 中自由出现_，我们就可以断定 (7.2) 中的项的类型为 $T_2$。]

（这样的规则最好用符号来表述，不过我们要到下一节形式地定义所用的语言时再这样做。）上面规则中加了强调的那条限制，即 $X$ 不在 $T_2$ 中自由出现，正是存在类型与以类型为索引的依赖和类型的区别所在；在后者中，“打包”项的类型分量和项分量都可以自由访问。关于这一点的讨论，参见 Mitchell 和 Plotkin（1988）第 474 页及以后。

由于我们希望在一个类 ML 语言中考虑存在类型，对 (7.1) 和 (7.2) 这样的表达式，我们采用及早求值策略。因此，求值 (7.1) 时，先把 $t$ 求值为典范形式（设为 $v$），再返回典范形式 $pk(S, v, ex(X, T))$；求值 (7.2) 时，先把 $t_1$ 求值为典范形式（设为 $pk(S, v, ex(X, T))$），再求值 $sb(X, S) sb(x, v) t_2$。

*7.3.1　例*　考虑存在量化的记录类型

```
type Counter = {∃X, {mk:X, inc:X→X, get:X→Int}}
```

其中 Int 是整数类型。类型 Counter 的值由两部分组成：某个类型，以及实现 mk、inc 和 get 的、具有相应类型的值。例如#footnote[下面的 `counter1` 和 `counter2`，以及例 7.3.5 中的 `semaphore1` 和 `semaphore2`，原书末尾都漏印了一个右花括号。——译者注]

```
val counter1 = {*Int, {mk  = 0,
                       inc = λx:Int.x+1,
                       get = λx:Int.x  }} as Counter
```

和

```
val counter2 = {*Int, {mk  = 0,
                       inc = λx:Int.x-1,
                       get = λx:Int.0-x }} as Counter
```

都是类型 Counter 的值。项

```
let {*X,x} = counter1 in x.get(x.inc(x.mk))
let {*X,x} = counter2 in x.get(x.inc(x.mk))
```

（其中语法 `r.f` 表示选取记录 `r` 的字段 `f`）都是类型 Int 的项，它们都求值为 1。相比之下，在项

```
let {*X,x} = counter1 in x.get(x.inc(1))
let {*X,x} = counter2 in x.get(x.inc(1))
```

中，前者求值为 2，而后者求值为 0；但在这种情况下，两个项都不是良类型的。事实上，任何含有项 counter1 的良类型闭项，如果把其中出现的 counter1 都替换为 counter2，求值行为将完全相同。换言之，counter1 和 counter2 在下述意义上是等价的。□

*7.3.2　定义〔上下文等价，非形式的〕*　我们写 $t_1 cx t_2 : T$ 表示同一类型 $T$ 的两个项 $t_1$ 和 $t_2$ 是*上下文等价*的。按定义，这意味着：对于任何含有 $t_1$ 的实例的良类型项 $t[t_1]$，设 $t[t_2]$ 是把这些实例替换为 $t_2$ 所得的项，则 $t[t_1]$ 和 $t[t_2]$ 求值时给出完全相同的可观察结果。□

这个程序等价概念假定我们已经确定了什么是项求值的“可观察结果”。它还预先假定：一个良类型项的意义应当只依赖于对它求值的最终结果（如果有的话）。对于确定性的、非交互式的程序设计，这是合理的；即使存在带副作用的状态、抛出异常等计算效应，只要把这些效应也算作求值的可观察结果的一部分，它依然合理。无论如何，上下文等价是文献中广泛使用的程序等价概念，也是我们在这里采用的概念。

对于例 7.3.1 中的项，有

#eqn("7.3", $ "counter1" cx "counter2" : "Counter" $)

但是 $cx$ 的定义中对所有可能的上下文 $t[-]$ 的量化，使得直接证明这类事实相当困难。于是自然会问：是否存在关于上下文等价的证明原则，能让存在类型上的这类等价更容易证明？给定存在类型 $ex(X, T)$ 的值 $pk(S, v, ex(X, T))$ 由 $S$ 和 $v$ 这一对数据确定，因此第一个想法，是试试逐分量的等价。第二个分量上的等价当然就是指上下文等价；但在第一个分量上，所涉及的表达式是类型，等价应当指什么呢？如果取语法同一 $=$（对我们而言，只在绑定变量名上有区别也算同一），就得到如下的证明原则。#footnote[这一条以及后面关于 $ex(X, T)$ 的证明原则之所以称为*外延性原则*，是类比人们熟悉的函数外延性原则；这个术语用起来方便，不过这种类比也许有些牵强。]

*7.3.3　原则〔∃ 类型的外延性，版本一〕*　对于存在类型 $E eq.def ex(X, T)$、类型 $T_1$、$T_2$ 以及值 $v_1$、$v_2$，若 $T_1 = T_2$ 且 $v_1 cx v_2 : sb(X, T_2) T$，则 $(pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T)$。□

原则 7.3.3 的假设太强，因而用处不大。例如，它不能用来证明 (7.3)，因为此时虽然 $T_1 = Int = T_2$，但是

```
val v1 = {mk=0, inc=λx:Int.x+1, get=λx:Int.x}
```

和

```
val v2 = {mk=0, inc=λx:Int.x-1, get=λx:Int.0-x}
```

显然不是记录类型

$ {"mk" : Int, "inc" : Int -> Int, "get" : Int -> Int} $

的上下文等价的值（例如，当 $t[-]$ 为 $(-."inc") 0$ 时，求值 $t[v_1]$ 和 $t[v_2]$ 会得到不同的整数）。然而，如果在第二个项中换用一种正负角色互换的整数，它们就上下文等价了。这样的“整数”与通常的整数之间当然存在双射，这就引出了存在类型外延性原则的第二个版本：用更灵活的双射代替语法同一，作为类型等价的概念。

双射 $i : T_1 tilde.equiv T_2$ 指的是这样一个闭项 $i : T_1 -> T_2$：存在闭项 $i^(-1) : T_2 -> T_1$，它在上下文等价的意义下是 $i$ 的双边逆：$i^(-1)(i thin x_1) cx x_1 : T_1$ 且 $i(i^(-1) x_2) cx x_2 : T_2$。

*7.3.4　原则〔∃ 类型的外延性，版本二〕*　对于每个存在类型 $E eq.def ex(X, T)$、类型 $T_1$、$T_2$ 以及值 $v_1$、$v_2$，若存在双射 $i : T_1 tilde.equiv T_2$，使得 $T(i) thin v_1 cx v_2 : sb(X, T_2) T$，则

$ (pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T) $

上述原则用记号 $T(i)$ 表示类型 $T$ 在双射 $i$ 上的“作用”：给定类型 $T$，其中类型变量 $X$ 可以自由出现，就可以定义一个诱导的双射 $T(i) : sb(X, T_1) T tilde.equiv sb(X, T_2) T$（其逆为 $T(i^(-1))$）。例如，如果 $T$ 是类型

$ {"mk" : X, "inc" : X -> X, "get" : X -> Int} $

那么 $T(i)$ 为

```
λx:{ mk:T1, inc:T1→T1, get:T1→Int}.
  { mk  = i(x.mk),
    inc = λx2:T2.i(x.inc(i⁻¹ x2)),
    get = λx2:T2.x.get(i⁻¹ x2) }
```

而 $T(i^(-1))$ 为#footnote[原书这两个项的 `get` 字段末尾都多印了一个右圆括号。——译者注]

```
λx:{ mk:T2, inc:T2→T2, get:T2→Int}.
  { mk  = i⁻¹(x.mk),
    inc = λx1:T1.i⁻¹(x.inc(i x1)),
    get = λx1:T1.x.get(i x1) }
```

（一般地，如果 $T$ 是简单类型，那么 $T(i)$ 和 $T(i^(-1))$ 可以对 $T$ 的结构归纳地定义；对于递归定义的类型，诱导双射的定义就没有这么直截了当了。）□

利用存在类型外延性原则的第二个版本，借助双射

$ i eq.def (lambda x : Int . 0 - x) : Int tilde.equiv Int $

就可以证明 (7.3) 中的上下文等价。当 $v_1$、$v_2$ 和 $T$ 如上定义时，$i$ 确实满足 $T(i) thin v_1 cx v_2 : Int$。#footnote[此处的类型 Int 疑应为 $sb(X, Int) T$。——译者注]（当然，这些上下文等价都需要证明，就连这个特定的项 $i$ 是双射也需要证明；不过有了本章建立的方法，这些证明都很直截了当。）然而，要证明抽象数据类型的实现之间上下文等价，类型之间的双射仍然限制过多，许多常见的例子都不能用它来证明，例如下面这个。

*7.3.5　例*　考虑下面的存在量化记录类型，其中 Bool 是布尔值类型。

```
type Semaphore = {∃X, {bit:X, flip:X→X, read:X→Bool}}
```

下面的项具有类型 Semaphore：

```
val semaphore1 =
  {*Bool, {bit  = true,
           flip = λx:Bool.not x,
           read = λx:Bool.x }} as Semaphore;
val semaphore2 =
  {*Int,  {bit  = 1,
           flip = λx:Int.0-2*x,
           read = λx:Int.x >= 0}} as Semaphore
```

不存在双射 $Bool tilde.equiv Int$，因此不能用原则 7.3.4 来证明

#eqn("7.4", $ "semaphore1" cx "semaphore2" : "Semaphore" $)

尽管如此，这个上下文等价确实成立。对此可以给出一个非形式论证，它用到类型 Bool 的值与类型 Int 的值之间的如下关系 $r : Bool <-> Int$：

$ r eq.def & {(tf, m) | m = (-2)^n "对某个偶数" n >= 0} \
  union & {(ff, m) | m = (-2)^n "对某个奇数" n >= 0} $

记 $s_i$ 为 $"semaphore"_i$ 的第二个分量（$i = 1, 2$）。那么

- $s_1."bit"$ 求值为 $tf$；$s_2."bit"$ 求值为 1；并且 $(tf, 1) in r$；
- 若 $(t_1, t_2) in r$，则 $(s_1."flip") t_1$ 和 $(s_2."flip") t_2$ 求值为一对仍然 $r$ 相关的值；
- 若 $(t_1, t_2) in r$，则 $(s_1."read") t_1$ 和 $(s_2."read") t_2$ 求值为同一个布尔值。

上下文等价 (7.4) 的非形式论证如下：“考虑任何上下文 $t[-]$，它的洞 ‘$-$’ 中填入类型 Semaphore 的项时总是良类型的。这样的上下文要使用放进洞中的项，只有一种办法：把它作为抽象序对 ${X, x}$ 打开，并以某种组合方式应用方法 bit、flip 和 read；因此，上面关于 $r$ 的观察足以表明 $t["semaphore1"]$ 和 $t["semaphore2"]$ 总是具有相同的求值行为。”□

这个非形式论证是否有效，特别是它对上下文如何“使用”其洞所作的假设是否成立，都远非显然，需要形式的论证。这个问题留待后面解决，眼下我们至少可以把这一关系性原则陈述得更精确一些。

*7.3.6　原则〔∃ 类型的外延性，最终版本〕*　对于每个存在类型 $E eq.def ex(X, T)$、类型 $T_1$、$T_2$ 以及值 $v_1$、$v_2$，若存在类型 $T_1$ 的项与类型 $T_2$ 的项之间的一个关系 $r : T_1 <-> T_2$，使得 $(v_1, v_2) in T[r]$，则 $(pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T)$。□

显然，这一原则预先假定类型在项关系上有一种“作用”，它把关系 $r : T_1 <-> T_2$ 映为关系 $T[r] : sb(X, T_1) T <-> sb(X, T_2) T$，并具有某些其他性质。问题的核心正在于如何定义这一作用。如果语言中的求值可能不终止（例如由于存在不动点递归），那么只有仔细地表述这一作用，上面的外延性原则才会有效。我们将在 §7.6（定义 7.6.9）中给出精确的定义，所针对的语言在项的层次上把非直谓多态与不动点递归结合在一起。如果类型的层次上也有递归，那么如何最好地定义这样的关系作用，仍是一个研究课题（见习题 7.8.1）。

*7.3.7　注*　原则 7.3.4 推广了原则 7.3.3，因为若 $T_1 = T_2$，则恒等函数 $i eq.def lambda x : T_1 . x$ 是一个满足

$ (T(i) thin v) cx v quad ("对任何" v) $

的双射 $T_1 tilde.equiv T_2$，所以 $v_1 cx v_2$ 蕴涵 $(T(i) thin v_1) cx v_2$。原则 7.3.6 推广了原则 7.3.4，因为每个双射 $i : T_1 tilde.equiv T_2$ 都可以替换为它的图像

$ r_i eq.def {(u_1, u_2) | i thin u_1 cx u_2} $

它实际上具有这样的性质：$(v_1, v_2) in T[r_i]$ 当且仅当 $(T(i) thin v_1)$ 与 $v_2$ 上下文等价。□

正如引言中所提到的，抽象数据类型在简单类型 λ 演算上的指称语义（Mitchell，1991a）以及多态 λ 演算的关系参数模型（Plotkin 和 Abadi，1993）都有类似的原则，原则 7.3.6 是它们在操作语义方面的推广。有了它，存在类型上许多上下文等价的例子都相当容易证明。尽管如此，我们将在 §7.7 中看到，对于我们在这里考虑的这个特定的类 ML 语言，它是不完备的，也就是说，即使不存在使 $(v_1, v_2) in T[r]$ 成立的关系 $r$，$(pk(T_1, v_1, E)) cx (pk(T_2, v_2, E)) : ex(X, T)$ 也可能成立（见例 7.7.4）。

== 7.4　语言 <atapl-7-4>

本节定义一个小型的类 ML 程序设计语言，供本章其余部分使用。它把 Girard 的 System F（1972）（换言之，Reynolds［1974］的多态 λ 演算）与递归定义的函数、记录类型和 ground type 结合在一起；与 ML（Milner、Tofte、Harper 和 MacQueen，1997）一样，它的求值顺序是严格的（即从左到右、按值调用）。我们把这个语言称为 *FML*。它的语法和类型系统在图 7-1 中给出，操作语义在图 7-2 中给出。

=== 语法

在图 7-1 中，$X$ 和 $x$ 分别取值于两个互不相交的可数无穷集合：类型变量集合和值变量集合；$l$ 取值于一个可数无穷的字段标签集合；$c$ 取值于常量 $tf$、$ff$ 和 $n$（$n in ZZ$）；$Gnd$ 或者是布尔类型 Bool，或者是整数类型 Int；$"op"$ 取值于一个固定的算术和布尔运算的集合（例如 $+$、$=$、$"not"$ 等）。

为了简化语言操作语义的定义，我们采用了一种现在相当常见的手段：项的语法取“简约”形式（或称“A 正规”形式），所有顺序求值都用 let 表达式来表示。例如，（从左到右、按值调用的）函数应用的一般形式编码为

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

为了进一步简化，我们把函数抽象和递归函数声明合并为一种形式 $fun(f, x, T_1, t, T_2)$，它对应于表达式

```
let fun f (x:T1) = t:T2 in f end      （Standard ML 中）
```

或

```
let rec f (x:T1) = t:T2 in f          （OCaml 中）
```

普通的函数抽象可以编码为

#eqn("7.6", $ lambda x : T_1 . t eq.def fun(f, x, T_1, t, T_2) $)

其中 $f$ 不在 $t$ 中自由出现（而 $T_2$ 是在给定 $f$ 的类型为 $T_1 -> T_2$、$x$ 的类型为 $T_1$ 时 $t$ 的类型）。下文将不加说明地使用缩写 (7.5) 和 (7.6)。应用常量算术和布尔运算符（如 $+$、$=$ 等）时，我们也将使用中缀记法。

*7.4.1　注〔值限制〕*　注意，多态泛化运算 $lambda X . (-)$ 只能应用于值。这是一个实实在在的限制：对于非值项 $t$，不能把 $lambda X . t$ 定义为项 $lett(x, t, lambda X . x)$，因为后者一般不是良类型的。在类 ML 语言中，若 $t$ 不是值，则 $lambda X . t$ 尚未完全求值；于是求值必须深入到类型抽象 $lambda X . (-)$ 之下，处理类型中含有自由类型变量的项。规定只有当 $t$ 是值时 $lambda X . t$ 才是良构的，我们就可以只关注闭类型的闭项的求值，从而简化技术上的展开。在实践中，这一限制似乎并不影响 FML 的表达能力；1997 年修订版 Standard ML（Milner et al.，1997）和 Objective Caml（Leroy，2000）对 let 绑定的多态也有类似的“值限制”。然而，这一限制确实对 FML 的性质有影响。例如，有了这一限制，类型 $forall X . X$ 不含闭值（见习题 7.7.6）；而如果没有这一限制，该类型就会有闭值，例如 $lambda X . (fun(f, x, Bool, f thin x, X)) tf$。例 7.7.4 和注 7.7.7 探讨的性质就与 $forall X . X$ 的“空性”有关。□

=== 操作语义

FML 的操作语义本可以仿照 Standard ML 定义（Milner、Tofte、Harper 和 MacQueen，1997）的风格，给成一个项与值之间的关系，用语法制导的归纳来定义，不过我们并没有这样做。#footnote[那份定义使用环境为值变量指派值。出于技术上的方便，我们把环境代换进项中，从而不再需要环境，只考虑闭项与值之间的求值关系。]在这里，我们主要关心的是上下文等价的概念（定义 7.3.2），它由这一求值关系确定，方式是观察项在上下文中的求值结果。FML 中的求值是严格的，语言又有足够丰富的析构值的构造，因此，选择观察求值的哪个方面，其实对上下文等价的概念影响不大。大多数合理的选择都与我们采用的选择产生相同的等价（见下面的习题 7.5.10）。我们采用的等价基于对终止的观察：只看一个项是否求值为某个值，并不关心是哪个值。因此，我们不去定义项与值之间的求值关系，而是直接定义 FML 的终止关系 $t term$。它在图 7-2 中给出，用到了*帧栈*这一辅助概念。（图 7-2 中与绑定、自由变量和代换有关的约定和记号总结在图 7-3 中。）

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

帧栈是由一个个“求值帧”组成的有限列表，它为求值上下文 $E[-]$（Felleisen 和 Hieb，1992；Wright 和 Felleisen，1994）的概念提供了一种方便的语法。每个闭项都可以唯一地分解为 $E[t]$ 的形式，其中求值上下文 $E[-]$ 是一个只有一个洞 $(-)$ 的上下文；如果求值还有下一步（图 7-2 中称为*基本归约*），洞的位置就是这一步将要发生的地方。在 FML 的简约语法下，这样的求值上下文其实就是 let 构造的嵌套序列

$ E[-] = lett(x_1, (... (lett(x_n, (-), t_n)) ...), t_1) $

相应的帧栈

$ S = Id compose (x_1.t_1) compose dots.c compose (x_n.t_n) $

把这个序列记录为求值帧 $x_i.t_i$ 的列表（$x_i$ 在 $t_i$ 中的自由出现，在 $x_i.t_i$ 中是绑定出现）。在这一对应下可以证明：$E[t]$ 在标准的求值式（或称“大步”）结构操作语义中求值为某个值，当且仅当 $chevron.l S, t chevron.r term$ 成立，其中 $chevron.l -, - chevron.r term$ 是图 7-2 中定义的关系。使用帧栈，不仅可以方便地以语法制导的方式归纳定义终止；在 §7.6 中，我们要定义一个逻辑关系来确立 FML 上下文等价的性质，那时帧栈也起着重要作用。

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

我们把只在绑定值变量名和绑定类型变量名上有区别的表达式视为同一。

*自由变量集合的记号*

$ftv(E)$ 是表达式 $E$（类型、项或帧栈）的自由类型变量的有限集合；

$fv(E)$ 是表达式 $E$（项或帧栈，但不是类型，因为类型中不含值变量的出现）的自由值变量的有限集合。
],
[
*闭的类型、项和帧栈*

若 $ftv(T) = emptyset$，则类型 $T$ 是闭的。

若 $fv(E) = emptyset$，则项或帧栈 $E$ 是闭的（即使 $ftv(E) != emptyset$）。

*代换的记号*

$sb(X, T) E$ 表示用类型 $T$ 以避免捕获的方式代换 $E$（类型、项或帧栈）中类型变量 $X$ 的所有自由出现的结果；

$sb(x, v) E$ 表示用值 $v$ 以避免捕获的方式代换项或帧栈 $E$ 中值变量 $x$ 的所有自由出现的结果。

（注意，顾名思义，值变量代表未知的值——用非值的项代换变量在语法上是没有意义的，因为它可能产生不良构的表达式。）
])
]))

*7.4.2　习题〔推荐，★★〕*　关系 $chevron.l S_1, t_1 chevron.r step chevron.l S_2, t_2 chevron.r$ 按照项 $t_1$ 和帧栈 $S_1$ 的结构分情形定义如下：

- $chevron.l S compose (x.t), v chevron.r step chevron.l S, sb(x, v) t chevron.r$
- $chevron.l S, lett(x, t_1, t_2) chevron.r step chevron.l S compose (x.t_2), t_1 chevron.r$
- $chevron.l S, t_1 chevron.r step chevron.l S, t_2 chevron.r$，若 $t_1 red t_2$。

证明

#eqn("7.7", $ chevron.l S' @ S, t chevron.r term quad <==> quad (exists v) thin chevron.l S, t chevron.r step^* chevron.l Id, v chevron.r et chevron.l S', v chevron.r term $)

其中 $step^*$ 表示 $step$ 关系的自反传递闭包，$S' @ S$ 是把两个求值帧列表 $S'$ 和 $S$ 连接起来所得的帧栈。并由此推出：$t term$ 成立当且仅当存在某个值 $v$ 使得 $chevron.l Id, t chevron.r step^* chevron.l Id, v chevron.r$。□

=== 定型

我们只对良类型的帧栈和项考虑终止关系。如果用图 7-1 中的规则，可以对某个类型 $T$ 推导出定型判断

#eqn("7.8", $ Gamma tack t : T $)

那么就称项 $t$ 关于定型上下文 $Gamma$ 是良类型的。如果两个定型上下文 $Gamma$ 只是组成假设（“$X$”或“$x : T$”#footnote[原书误作 $x : X$；图 7-1 中值变量的假设形如 $x : T$。——译者注]）的排列次序不同，或者消除重复后相同，我们就把它们视为同一。因此，一个典型的定型上下文形如

$ Gamma = X_1, ..., X_m, x_1 : T_1, ..., x_n : T_n $

其中类型变量 $X_i$ 和值变量 $x_j$ 都是互不相同的（允许 $m = 0$ 或 $n = 0$）。可由规则推导出的定型判断都具有这样的性质：$T$ 和每个 $T_j$ 的自由类型变量都出现在集合 ${X_1, ..., X_m}$ 中，$t$ 的自由值变量都出现在集合 ${x_1, ..., x_n}$ 中。定型规则 (T-Tabs)#footnote[原书此处误作 (T-Abs)。——译者注] 和 (T-Unpack) 中有一些关于自由变量出现的显式附加条件，保证了这一性质。在 TAPL 第 23 和 24 章中，这样的附加条件是隐式的，包含在定型判断额外的良构性条件之中。此外，我们让项带有足够的显式类型信息，从而保证对于任何给定的 $Gamma$ 和 $t$，至多有一个 $T$ 使 (7.8) 成立。除了这些细微差别之外，图 7-1 中归纳生成有效的 FML 定型判断的规则都是相当标准的。

帧栈的定型判断形如

#eqn("7.9", $ Gamma tack S : T_1 lolli T_2 $)

就与 $S$ 对应的求值上下文而言，这个判断的意思是：洞的类型为 $T_1$ 时，整个上下文的类型为 $T_2$。生成这一判断的规则在图 7-2 中给出。与项不同，帧栈的语法中没有包含显式的类型信息；例如，$Id$ 没有标注类型。然而不难看出，给定 $Gamma$、$S$ 和 $T_1$，至多有一个 $T_2$ 使 (7.9) 成立。对于我们的目的，这一性质已经足够，因为在任何使用帧栈的具体场合，它的参数类型总是已知的。

*7.4.3　习题〔★，↛〕*　我们用 $Gamma tack chevron.l S, t chevron.r : T$ 表示：存在某个类型 $T'$，使得 $Gamma tack S : T' lolli T$ 和 $Gamma tack t : T'$ 成立。利用习题 7.4.2 中的关系 $step$，证明：若 $emptyset tack chevron.l S_1, t_1 chevron.r : T$ 且 $chevron.l S_1, t_1 chevron.r step chevron.l S_2, t_2 chevron.r$，则 $emptyset tack chevron.l S_2, t_2 chevron.r : T$。□

=== 递归函数的展开

就终止关系而言，递归定义的函数具有某种有限性，下文将要用到它。这一性质称为*展开*性质，是指称语义中如下事实在语法上的类似物：要构造递归定义的函数的指称，可以从底指称（即完全无定义的偏函数）出发，逐次展开函数的定义，得到一系列有限近似，再取它们的最小上界（lub）。在指称语义中，由此可以得到有用的 *Scott 归纳*原则。设指称的某个性质是可容许的，即对递增链取最小上界封闭；那么，要证明它对递归定义的数据的指称成立，只需证明它对底成立，并且应用那个把该数据定义为不动点的函数之后，它仍然成立。在这里，我们对递归定义的函数 $fun(f, x, T_1, u, T_2)$ 使用 Scott 归纳在语法上的类似物，来证明 §7.6 中所构造的逻辑关系的“基本性质”（引理 7.6.17）。

我们用帧栈给出了终止的语法制导定义，因此下面对展开性质的证明较为容易。类似性质的陈述和证明，可参见例如：Mason、Smith 和 Talcott（1996）第 4.3 节，Pitts 和 Stark（1998）定理 3.2，Birkedal 和 Harper（1999）第 3.1 节，以及 Lassen（1998）第 4.5 节。

*7.4.4　定理〔展开〕*　给定任何形如 $fun(f, x, T_1, u, T_2)$ 的闭递归函数值 $F$，定义如下缩写：#footnote[注意，在 $F_(n+1)$ 的定义中，$f$ 的外层绑定实例是一个哑元，因为 $f$ 不在 $sb(f, F_n) u$ 中自由出现。]

$ F_0 & eq.def fun(f, x, T_1, (f thin x), T_2) \
  F_(n+1) & eq.def fun(f, x, T_1, sb(f, F_n) u, T_2) $

因此，$F_0$ 是一个闭函数值，描述一个类型为 $T_1 -> T_2$ 的函数，它应用于任何参数都发散；从 $F_0$ 出发，反复代换原函数值 $F$ 的函数体 $u$ 中的值变量 $f$，就得到各个 $F_n$。那么，对于所有至多以 $f$ 为自由变量的项 $t$，有 $sb(f, F) t term$ 当且仅当 $(exists n) thin sb(f, F_n) t term$。□

*证明*　关系 $t term$ 是借助关系 $chevron.l S, t chevron.r term$ 定义的（见图 7-2 中的规则 (Term)），因此只需证明更一般的性质：对所有（至多以 $f$ 为自由变量的）项 $t$ 和帧栈 $S$，有

#eqn("7.10", $ chevron.l sb(f, F) S, sb(f, F) t chevron.r term quad <==> quad (exists n) thin chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term $)

(7.10) 的证明需要一系列直截了当（尽管有些乏味）的归纳，我们把它留作习题。□

*7.4.5　习题〔★★★，↛〕*　本习题引导你完成 (7.10) 的证明。首先，对用图 7-2 中的规则推导 $chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term$ 的过程作归纳，证明

#eqn("7.11", $ chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term ==> chevron.l sb(f, F) S, sb(f, F) t chevron.r term $)

对所有 $n$、$S$ 和 $t$ 成立。反过来，对用这些规则推导 $chevron.l sb(f, F) S, sb(f, F) t chevron.r term$ 的过程作归纳，证明

#eqn("7.12", $ chevron.l sb(f, F) S, sb(f, F) t chevron.r term ==> (exists n) thin chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term $)

对所有 $S$ 和 $t$ 成立。为此，你首先需要对 $n$ 作归纳，证明

#eqn("7.13", $ chevron.l sb(f, F_n) S, sb(f, F_n) t chevron.r term ==> chevron.l sb(f, F_(n+1)) S, sb(f, F_(n+1)) t chevron.r term $)

对所有 $n$、$S$ 和 $t$ 成立；其中基础情形 $n = 0$ 还涉及另一个归纳，这次是对用这些规则推导 $chevron.l sb(f, F_0) S, sb(f, F_0) t chevron.r term$ 的过程作归纳。□

== 7.5　上下文等价 <atapl-7-5>

定义 7.3.2 给出了上下文等价的非形式定义，适用于任何（有类型的）程序设计语言。现在要为 FML 给出这一概念的精确定义，我们将采用 Gordon（1998）和 Lassen（1998）更抽象的关系方法，它避免显式使用程序上下文 $t[-]$，而代之以同余关系。一个原因是，程序上下文这一概念过于具体，使用不便：把项 $t'$ 代入上下文 $t[-]$ 的洞“$-$”，得到项 $t[t']$ 时，$t'$ 中的自由变量可能会被 $t[-]$ 中的绑定子捕获。例如，把上下文 $"fun" f(x : T) = f [-]$ 中的洞“$-$”替换为项 $f thin x$ 时，后者的自由值变量就被 fun 绑定子捕获了。因此，上下文必须处理得比项更具体，因为对它们的绑定变量改名可能会改变其意义。例如，如果我们把 $"fun" f(x : T) = f [-]$ 与 $"fun" g(x : T) = g [-]$（其中 $f$ 和 $g$ 是不同的值变量）视为同一，那么用 $f thin x$ 填洞的结果也必须视为同一，也就是说，必须把语法上不相等的项 $"fun" f(x : T) = f(f thin x)$ 与 $"fun" g(x : T) = g(f thin x)$ 视为同一。但更重要的是，我们所用的抽象处理把注意力集中到这类程序相等的关键特征上，即：它是一个同余关系，并且对于观察终止是“充分的”。简而言之，我们将把上下文等价定义为满足以下条件的最大关系：它是 FML 项之间尊重类型的同余关系，并且对于观察终止是充分的。

*7.5.1　定义*　FML 项之间的一个*尊重类型的二元关系*是一个四元组 $(Gamma, t, t', T)$ 的集合 $R$，其中每个四元组由一个定型上下文、两个项和一个类型组成，满足 $Gamma tack t : T$ 和 $Gamma tack t' : T$。图 7-4 定义了这种关系的自反性、对称性、传递性、可代换性和相容性等性质；如果 $R$ 对图中相应标题下的公理和规则封闭，那么它就具有相应的性质。在该图以及其他地方，我们把 $(Gamma, t, t', T) in R$ 写作 $Gamma tack t R t' : T$。我们说 $R$ 是

- *等价关系*，如果它具有自反性、对称性和传递性；
- *同余关系*，如果它是具有可代换性和相容性的等价关系；
- （对于图 7-2 中定义的终止关系 $term$）*充分*的，如果只要 $emptyset tack t R t' : T$ 成立，$t term$ 就与 $t' term$ 同时成立或同时不成立。□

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

(v) 关系 $R$ 的*开扩展*记为 $R^circle.stroked.tiny$，它由所有这样的四元组 $(Gamma, t, t', T)$ 组成：对所有 $Gamma$ 封闭代换 $sigma$，$emptyset tack sigma(t) R sigma(t') : sigma(T)$ 都成立。若 $Gamma = X_1, ..., X_m, x_1 : T_1, ..., x_n : T_n$，则一个 *$Gamma$ 封闭代换*由两个函数给出：$[X_i |-> T_i | i = 1..m]$ 把类型变量 $X_i$ 映为闭类型 $T_i$；$[x_j |-> v_j | j = 1..n]$ 把值变量 $x_j$ 映为具有合适类型的闭值 $v_j$，即满足 $emptyset tack v_j : [X_i |-> T_i | i = 1..m] T_j$。（注意，$R^circle.stroked.tiny$ 只依赖于 $R$ 中形如 $(emptyset, t, t', T)$ 的四元组。）□

我们希望把上下文等价定义为最大的充分的同余关系，但这样一个最大的关系是否存在，并非一目了然。因此我们给出的是一个定理，而不是一个定义。

*7.5.3　定理〔FML 上下文等价，$cx$〕*　在 FML 项之间尊重类型的二元关系中，存在一个既是同余关系又充分的最大关系。我们称之为*上下文等价*，记为 $cx$。□

*证明*　证明用到下面一系列事实，其中只有最后一个的证明并不完全直截了当（见习题 7.5.4）。

(i) 恒等关系 $Id$ 是一个充分的同余关系。

(ii) 充分关系的全体对取并封闭。

(iii) 每个相容关系都是自反的，即包含 $Id$。

(iv) 所有相容关系的集合对复合运算和取逆运算封闭；所有可代换关系的集合以及所有充分关系的集合也是如此。

(v) 如果一族非空的相容关系的并是传递的，那么它也是相容的；类似地，如果一族非空的自反且可代换的关系的并是传递的，那么它也是（自反且）可代换的。

所有充分、相容且可代换的关系组成一个族，令 $cx$ 为这个族的并。注意，由 (i)，这个族是非空的。由 (ii)，$cx$ 是充分的。因此只需证明它是同余关系。由 (i)，它当然是自反的；而 (iv) 蕴涵它也是对称的和传递的。所以只剩下证明它是相容的和可代换的，这由 (v) 得出，而 (v) 的证明需要 (iii)。□

*7.5.4　习题〔★★〕*　证明上面证明中所陈述的性质 (iii) 和 (v)。□

无论是用定义 7.3.2 中基于上下文的表述，还是用定理 7.5.3 中更抽象的刻画，都不容易证明某一对特定的项上下文等价。例如，从这些刻画中不容易看出，处于图 7-2 的基本归约关系中的两个项是上下文等价的（推论 7.5.8）。这一点之所以成立，是因为 $cx$ 与另一个等价概念重合，后者因 Mason 和 Talcott（1991）而广为人知。

*7.5.5　定义〔ciu 等价，$ciu$〕*　设两个闭 FML 项属于同一（闭）类型。如果它们与任何帧栈配对（即对这些项的一次“使用”［*u*\se］）时，终止行为都相同，那么它们就是 *ciu 等价*的；再通过封闭代换（或称“封闭实例化”［*c*\losed *i*\nstantiation］），把这一关系扩展到开项。这个等价颇为晦涩的名称，就是这样来的。

更形式地，我们把 $ciu$ 定义为尊重类型的关系 $R^circle.stroked.tiny$（使用定义 7.5.2(v) 中的运算），其中 $R$ 由满足 $emptyset tack t : T$、$emptyset tack t' : T$ 以及 $forall S. thin chevron.l S, t chevron.r term <==> chevron.l S, t' chevron.r term$ 的四元组 $(emptyset, t, t', T)$ 组成。□

*7.5.6　引理*　对于任何帧栈 $S$ 和项 $t$，按栈 $S$ 的长度归纳地定义项 $S[t]$ 如下：

#eqn("7.14", $ Id[t] & eq.def t \
  S compose (x.t')[t] & eq.def S[lett(x, t, t')] $)

那么 $chevron.l S, t chevron.r term$ 当且仅当 $S[t] term$（即 $chevron.l Id, S[t] chevron.r term$）。□

*证明*　对 $S$ 的长度作归纳。基础情形 $S = Id$ 是平凡的。归纳步骤由如下事实得出：$chevron.l S, lett(x, t, t') chevron.r term$ 成立，当且仅当它是用图 7-2#footnote[原书此处误作“图 7-4”。——译者注]中的规则 (S-Seq) 推导出来的，当且仅当 $chevron.l S compose (x.t'), t chevron.r term$ 成立。□

*7.5.7　定理〔FML 的 CIU 定理〕*　上下文等价关系与 ciu 等价关系重合。□

*证明*　我们先证明 $cx$ 包含于 $ciu$。设

#eqn("7.15", $ Gamma tack t cx t' : T $)

由于 $cx$ 满足图 7-4 中的可代换性和自反性，可知对任何 $Gamma$ 封闭代换 $sigma$，有

#eqn("7.16", $ emptyset tack sigma(t) cx sigma(t') : sigma(T) $)

对于任何帧栈 $S$，由于 $cx$ 满足图 7-4 中的相容性（和自反性），由 (7.16) 我们推出 $emptyset tack S[sigma(t)] cx S[sigma(t')] : sigma(T)$（使用 (7.14) 的记号）。由于 $cx$ 是充分的，$S[sigma(t)] term$ 当且仅当 $S[sigma(t')] term$；因此由引理 7.5.6，$chevron.l S, sigma(t) chevron.r term$ 当且仅当 $chevron.l S, sigma(t') chevron.r term$。由于这对所有 $sigma$ 和 $S$ 都成立，我们有 $Gamma tack t ciu t' : T$，这正是所要的。

要完成定理的证明，还必须反过来证明 $ciu$ 包含于 $cx$。后面我们将用逻辑关系给出 $cx$ 的一个更强的刻画（定理 7.6.25），并由它推出这一点；所以证明的其余部分推迟到那时再给出。□

*7.5.8　推论〔转换〕*　下列上下文等价都是有效的：

(i) $Gamma tack "if" tf "then" t_1 "else" t_2 cx t_1 : T$ 且 $Gamma tack "if" ff "then" t_1 "else" t_2 cx t_2 : T$，其中对 $i = 1, 2$ 有 $Gamma tack t_i : T$。

(ii) $Gamma tack "op"(c_i ii) cx c : Gnd$，其中 $c$ 是 $"op"(c_i ii)$ 的值，且 $Typeof(c) = Gnd$。

(iii) $Gamma tack v_1 thin v_2 cx sb(f, v_1) sb(x, v_2) t : T_2$，其中 $v_1 = fun(f, x, T_1, t, T_2)$。

(iv) $Gamma tack rcd(l_i = v_i ii).l_j cx v_j : T_j$，#footnote[原书此处以及图 7-2 的规则 (R-ProjRcd) 中的“$.l_j$”均误作“$.j$”。——译者注]其中 $Gamma tack rcd(l_i = v_i ii) : rcd(l_i : T_i ii)$。

(v) $Gamma tack (lambda X . v) T_1 cx sb(X, T_1) v : sb(X, T_1) T$，其中 $Gamma tack v : forall X . T$。

(vi) $Gamma tack unpk(X, x, (pk(T_1, v_1, ex(X, T))), t) cx sb(X, T_1) sb(x, v_1) t : T_2$，其中 $Gamma, X, x : T tack t : T_2$ 且 $X in.not ftv(Gamma, T_2)$。

(vii) $Gamma tack lett(x, v, t) cx sb(x, v) t : T_2$，其中 $Gamma tack v : T_1$ 且 $Gamma, x : T_1 tack t : T_2$。

(viii) $Gamma tack lett(x_1, t_1, (lett(x_2, t_2, t))) cx lett(x_2, (lett(x_1, t_1, t_2)), t) : T$，其中 $Gamma tack t_1 : T_1$，$Gamma, x_1 : T_1 tack t_2 : T_2$，且 $Gamma, x_2 : T_2 tack t : T$。□

*证明*　这些都是 ciu 等价，所以我们只需应用定理 7.5.7（用到的是该定理中困难的那一半，它的证明已经推迟到 §7.6！）。除最后一条外，这些 ciu 等价都很容易由终止关系的定义（图 7-2）得出；最后一条，即证明 (viii) 对 $ciu$ 成立，则可以应用习题 7.4.2 中的性质 (7.7)，归结为 $t_1$ 是值的特殊情形：见下面的习题。□

*7.5.9　习题〔★，↛〕*　给定

$ emptyset tack t_1 : T_1 quad quad x_1 : T_1 tack t_2 : T_2 quad quad x_2 : T_2 tack t : T $

利用性质 (7.7) 证明对所有帧栈 $S$，有

$ chevron.l S compose (x_1 . lett(x_2, t_2, t)), t_1 chevron.r term quad "当且仅当" quad chevron.l S compose (x_2.t) compose (x_1.t_2), t_1 chevron.r term $

由此推出推论 7.5.8 的第 (viii) 部分。□

*7.5.10　习题〔★★〕*　回忆定义 7.5.1 中充分的尊重类型的二元关系的概念。设 $R$ 是一个尊重类型的二元关系。如果只要 $emptyset tack t R t' : Bool$ 成立，$chevron.l Id, t chevron.r step^* chevron.l Id, tf chevron.r$ 就与 $chevron.l Id, t' chevron.r step^* chevron.l Id, tf chevron.r$ 同时成立或同时不成立，我们就称 $R$ 是 *true 充分*的。这里 $step^*$ 是习题 7.4.2 中定义的关系。可以改造定理 7.5.3 的证明，表明在 FML 项之间尊重类型的二元关系中，存在一个既是同余关系又 true 充分的最大关系 $attach(=, br: "ctx", tr: "true")$。证明 $attach(=, br: "ctx", tr: "true")$ 与上下文等价 $cx$ 重合。□

== 7.6　一个基于操作的逻辑关系 <atapl-7-6>

现在我们有了 FML 项上下文等价的精确定义。外延性原则 7.3.6 提到了类型在项关系上的作用 $r |-> T[r]$；要证明这一原则对 FML 中的存在类型成立，还需要先给出这一作用的精确定义。这就是本节的主题。最终我们将用逻辑关系刻画 $cx$，并由此得出上下文等价的若干有用的外延性性质。

*7.6.1　记号*　令 $Typ$ 表示闭 FML 类型的集合。给定 $T in Typ$，令

- $Term(T)$ 表示类型 $T$ 的闭项的集合，即满足 $emptyset tack t : T$ 的那些项 $t$；
- $Val(T)$ 表示 $Term(T)$ 中由值组成的子集；
- $Stack(T)$ 表示参数类型为 $T$ 的闭帧栈的集合，即对某个 $T' in Typ$ 满足 $emptyset tack S : T lolli T'$ 的那些帧栈 $S$。

给定 $T, T' in Typ$，令

- $TRel(T, T')$ 表示 $Term(T) times Term(T')$ 的所有子集的集合；我们称其元素为*项关系*；
- $VRel(T, T')$ 表示 $Val(T) times Val(T')$ 的所有子集的集合；我们称其元素为*值关系*；
- $SRel(T, T')$ 表示 $Stack(T) times Stack(T')$ 的所有子集的集合；我们称其元素为*栈关系*。□

注意，每个值关系也是项关系（因为值是一类特殊的项）：$VRel(T, T') subset.eq TRel(T, T')$。反过来，只保留项关系中的值，就可以得到值关系：给定 $r in TRel(T, T')$，定义 $r^v in VRel(T, T')$ 为

#eqn("7.17", $ r^v eq.def {(v, v') in Val(T) times Val(T') | (v, v') in r} $)

我们特别关心这样的项关系 $r$：就终止性质而言，它与它在值上的限制 $r^v$ 不可区分。定义 7.6.3 利用项关系与栈关系之间的一个 Galois 连接，把这一点精确化。这个定义乍看可能相当神秘；等我们逐步展开类型在项关系上的作用及其性质，它的本质自会显露出来。首先，我们为读者回顾一般意义下“Galois 连接”是什么意思。

*7.6.2　定义*　偏序集 $(P, scripts(<=)_P)$ 与 $(Q, scripts(<=)_Q)$ 之间的一个 *Galois 连接*由一对函数 $f : P -> Q$ 和 $g : Q -> P$ 给出，它们满足：对所有 $p in P$ 和 $q in Q$，$q scripts(<=)_Q f(p)$ 当且仅当 $p scripts(<=)_P g(q)$。□

*7.6.3　定义〔闭的项关系与可值化的项关系〕*　设 $T in Typ$ 和 $T' in Typ$ 为闭类型。给定项关系 $r in TRel(T, T')$，定义栈关系 $r^s in SRel(T, T')$ 为

#pad(x: 2em)[$(S, S') in r^s$ 当且仅当：对所有 $(t, t') in r$，都有 $chevron.l S, t chevron.r term iff chevron.l S', t' chevron.r term$。]

反过来，给定栈关系 $s in SRel(T, T')$，定义项关系 $s^t in TRel(T, T')$ 为

#pad(x: 2em)[$(t, t') in s^t$ 当且仅当：对所有 $(S, S') in s$，都有 $chevron.l S, t chevron.r term iff chevron.l S', t' chevron.r term$。]

如果项关系 $r in TRel(T, T')$ 满足 $r = r^(s t)$，就称它是*闭的*；如果它满足 $r = r^(v s t)$，就称它是*可值化的*。□

*7.6.4　注*　在 Pitts（1998；2000）中，算子 $(-)^(s t)$ 记作 $(-)^(top top)$。□

*7.6.5　引理*　运算 $(-)^s$ 把项关系变为栈关系，$(-)^t$ 把栈关系变为项关系，二者构成一个 Galois 连接：

#eqn("7.18", $ s subset.eq r^s quad "当且仅当" quad r subset.eq s^t $)

因此，项关系上的算子 $(-)^(s t)$ 是单调的（$r_1 subset.eq r_2$ 蕴涵 $(r_1)^(s t) subset.eq (r_2)^(s t)$）、膨胀的（$r subset.eq r^(s t)$）和幂等的（$(r^(s t))^(s t) = r^(s t)$）。□

*证明*　若 $s subset.eq r^s$，则对任何 $(t, t') in r$，对所有 $(S, S') in s$ 都有 $(S, S') in r^s$，所以 $chevron.l S, t chevron.r term$ 当且仅当 $chevron.l S', t' chevron.r term$；因此 $(t, t') in s^t$。于是 $s subset.eq r^s$ 蕴涵 $r subset.eq s^t$。反方向的蕴涵可由类似的论证得出。有了 (7.18)，其他性质都可以用适用于任何 Galois 连接的标准论证得出；考虑到有的读者可能没见过这些论证，我们把它们写在下面。

对任何项关系 $r$，都有 $r^s subset.eq r^s$，因此由 (7.18) 得出 $r subset.eq r^(s t)$；所以 $(-)^(s t)$ 是膨胀的（对称地，栈关系上的算子 $(-)^(t s)$ 也是如此）。

由此可以推出 $(-)^s$ 和 $(-)^t$ 是反序的：若 $r_1 subset.eq r_2$，则 $r_1 subset.eq r_2 subset.eq r_2^(s t)$，所以由 (7.18)，$r_2^s subset.eq r_1^s$。类似地，$s_1 subset.eq s_2$ 蕴涵 $s_2^t subset.eq s_1^t$。因此 $(-)^(s t)$ 是单调的（$(-)^(t s)$ 也是如此）。

最后证明幂等性。由于已有膨胀性，只需证明 $(r^(s t))^(s t) subset.eq r^(s t)$。而把 (7.18) 应用于 $r^(s t) subset.eq r^(s t)$，我们得到 $r^s subset.eq (r^(s t))^s$；对此应用反序算子 $(-)^t$，便得到 $(r^(s t))^(s t) subset.eq r^(s t)$，这正是所要的。□

*7.6.6　推论*　每个可值化的项关系都是闭的项关系。□

*证明*　注意，由于 $(-)^(s t)$ 是幂等的（由上面的引理），任何形如 $r^(s t)$ 的项关系都是闭的。可值化的项关系满足 $r = r^(v s t)$，因此当然也是闭的。□

下面的习题提供了一批可值化的项关系，我们后面会用到。

*7.6.7　习题〔推荐，★★〕*　给定任何值关系 $r in VRel(T, T')$，证明 $r^(s t)$ 是可值化的，即满足 $r^(s t) = (r^(s t))^(v s t)$。□

闭的项关系（因而可值化的项关系也一样）具有出色的“可容许性”，我们把有关性质记录在下面的引理中。

*7.6.8　引理*　若 $r in TRel(T, T')$ 满足 $r = r^(s t)$（特别地，若它是可值化的），则它具有如下性质。

*尊重等价*　若 $(t, t') in r$，$emptyset tack t ciu t_1 : T$ 且 $emptyset tack t' ciu t'_1 : T$，则 $(t_1, t'_1) in r$。

*可容许性*　给定递归函数值 $F eq.def fun(f, x, T_1, u, T_2)$ 和 $F' eq.def fun(f, x, T_1, u', T_2)$，令 $F_n$ 和 $F'_n$（$n = 0, 1, ...$）分别为它们按定理 7.4.4 的方式得到的“展开”。若对所有 $n = 0, 1, ...$ 都有 $(sb(x, F_n) t, sb(x, F'_n) t') in r$，则 $(sb(x, F) t, sb(x, F') t') in r$。□

*证明*　设 $(t, t') in r$，$emptyset tack t ciu t_1 : T$ 且 $emptyset tack t' ciu t'_1 : T$。要证明 $(t_1, t'_1) in r$，由于 $r = (r^s)^t$，只需证明对所有 $(S, S') in r^s$，$chevron.l S, t_1 chevron.r term$ 当且仅当 $chevron.l S', t'_1 chevron.r term$。而

$ chevron.l S, t_1 chevron.r term & "当且仅当" chevron.l S, t chevron.r term && quad ("因为" emptyset tack t ciu t_1 : T) \
  & "当且仅当" chevron.l S', t' chevron.r term && quad ("因为" (S, S') in r^s "且" (t, t') in r) \
  & "当且仅当" chevron.l S', t'_1 chevron.r term && quad ("因为" emptyset tack t' ciu t'_1 : T) $

对于可容许性，我们应用展开定理。设对所有 $n = 0, 1, ...$，$(sb(x, F_n) t, sb(x, F'_n) t') in r$ 成立。那么对任何 $(S, S') in r^s$，我们有

$ chevron.l S, sb(x, F) t chevron.r term & "当且仅当对某个" n", " chevron.l S, sb(x, F_n) t chevron.r term && quad ("由定理 7.4.4") \
  & "当且仅当对某个" n", " chevron.l S', sb(x, F'_n) t' chevron.r term && quad ("因为" (S, S') in r^s \
  & && quad thick "且" (sb(x, F_n) t, sb(x, F'_n) t') in r) \
  & "当且仅当" chevron.l S', sb(x, F') t' chevron.r term && quad ("再次由定理 7.4.4") #box[#footnote[原书最后一行左边误作 $chevron.l S, sb(x, F') t' chevron.r term$。——译者注]] $

因此 $(sb(x, F) t, sb(x, F') t') in (r^s)^t$；而 $r^(s t) = r$。□

*7.6.9　定义〔类型在项关系上的作用〕*　类型在项关系上的作用具有如下形式：设 $T(overline(X))$ 是一个类型，其自由类型变量都在列表 $overline(X) = X_1, ..., X_n$ 之中；给定相应的项关系列表 $r_1 in TRel(T_1, T'_1), ..., r_n in TRel(T_n, T'_n)$，我们定义一个项关系 $T[rv] in TRel(sb(overline(X), overline(T)) T, sb(overline(X), overline(T')) T)$。定义对 $T$ 的结构归纳地进行，如下所示。

$ X_i [rv] & eq.def (r_i)^(v s t) \
  Gnd[rv] & eq.def (IdG)^(s t) \
  (T_1 -> T_2)[rv] & eq.def funr(T_1[rv], T_2[rv])^(s t) \
  rcd(l_i : T_i ii)[rv] & eq.def {l_i = T_i [rv] ii}^(s t) \
  (forall X . T)[rv] & eq.def (lambda r . T[r, rv])^(s t) \
  ex(X, T)[rv] & eq.def {exists r, T[r, rv]}^(s t) $

除了定义 7.6.3 中关于项关系、值关系和栈关系的运算之外，这些定义还用到了图 7-5 中的运算，它们从项关系构造值关系。□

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

利用类型在项关系上的作用，可以定义开项之间的一个尊重类型的二元关系（在定义 7.5.1 的意义下），办法是要求：用相关的项代换自由值变量之后，所得的项仍然相关。自 Plotkin（1973）和 Statman（1985）关于简单类型 λ 演算的开创性工作以来，出现了种类繁多的称为逻辑关系的构造，它们的共同特征正是这种“把相关的东西映为相关的东西”的性质；另见第 6 章。

*7.6.10　定义〔逻辑关系 $Delta$〕*　给定 $Gamma tack t : T$ 和 $Gamma tack t' : T$，设 $Gamma = X_1, ..., X_m, x_1 : T_1, ..., x_n : T_n$，我们写 $Gamma tack t Dl t' : T$ 表示：对于所有 $Gamma$ 封闭代换 $sigma$、$sigma'$（参见定义 7.5.2(v)）以及所有项关系族 $rv = (r_i in TRel(sigma(X_i), sigma'(X_i)) ii)$#footnote[这里的下标范围应为 $i in 1..m$。——译者注]，若对每个 $j = 1, ..., n$ 都有 $(sigma(x_j), sigma'(x_j)) in T_j [rv]^v$，则 $(sigma(t), sigma'(t')) in T[rv]$。□

*7.6.11　注*　定义 7.6.9 和 7.6.10 的形式远非直截了当，值得作一些解释。这些定义体现了某些外延性和参数性性质（见 §7.7 和定理 7.7.8），而我们希望证明 FML 上下文等价具有这些性质：最终我们要证明上面的逻辑关系 $Delta$ 与上下文等价重合（定理 7.6.25）。要让二者重合，$Delta$ 的定义就必须表述得当，使它满足下面引理 7.6.17 的关键性质（即所谓逻辑关系的*基本性质*），并且是充分的（引理 7.6.24）。定义 7.6.9 对类型在项关系上的作用的表述经过仔细斟酌，正是为了保证这些性质成立。

首先，注意定义用封闭代换把开项上的逻辑关系归结为闭项上的逻辑关系。我们希望证明上下文等价具有 ciu 等价的“实例化”特点，这样就把这一特点直接纳入了定义。（这也意味着该逻辑关系具有第 6 章中所考虑的逻辑关系的“单调性”。）

其次，我们希望 $T[rv]$ 总是闭的项关系，因为这样它就具有引理 7.6.8 中所指出的尊重等价和可容许性性质。这就是定义中使用 $(-)^(s t)$ 的原因。算子 $(-)^s$ 和 $(-)^t$ 使项与帧栈在逻辑关系中发生一种微妙的相互作用。当然，这依赖于 §7.4#footnote[原书此处误作“§7-3”。——译者注]中 FML 操作语义的表述方式：更传统的“大步”或“小步”操作语义虽然也会导出相同的终止关系（参见习题 7.4.2），但图 7-2 那样把帧栈与项配对的定义最适合我们的目的。

最后，由于 FML 是按值调用的，多态类型的关系参数性性质应当针对可值化的项关系来表述。但在 $(forall X . T)[rv]$ 和 $ex(X, T)[rv]$ 的定义中，我们并没有让 $r$ 取遍这样的关系，而是使用了一种等价的表述：$r$ 取遍所有（具有合适类型的）项关系，但类型变量 $X$ 用限制到值的算子 $(-)^v$ 的闭包来解释。两种表述等价，是因为当 $r$ 取遍所有项关系时，$r^(v s t)$ 恰好取遍所有可值化的项关系。□

本节余下的部分将证明，上下文等价和 ciu 等价都与这个逻辑关系重合。

*7.6.12　引理*　定义 7.6.9 中定义的每个项关系 $T[rv]$ 都是可值化的，即满足 $T[rv] = T[rv]^(v s t)$，因而由推论 7.6.6，它也是闭的。□

*证明*　由定义立即可知，每个 $T[rv]$ 都对某个值关系 $r$ 具有 $r^(s t)$ 的形式；所以只需应用习题 7.6.7。□

下面的引理有助于计算函数类型在项关系上的作用。我们详细给出它的证明，因为在使用算子 $(-)^s$ 和 $(-)^t$ 给出的 Galois 连接时，所需的推理大多与此类似。（关于记录类型和 ∀ 类型的相关性质，见习题 7.6.14。）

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

由于此式对所有 $(v, v') in funr(r_1, (r_2)^(s t))$ 都成立，我们推出

$ (S, S') in (r_2)^s et (v_1, v'_1) in (r_1)^v ==> (S compose (f.f thin v_1), S' compose (f.f thin v'_1)) in funr(r_1, (r_2)^(s t))^s $

所以对于任何 $(S, S') in (r_2)^s$ 和 $(v_1, v'_1) in (r_1)^v$，由于

$ (S compose (f.f thin v_1), S' compose (f.f thin v'_1)) in funr(r_1, (r_2)^(s t))^s $

可知若

#eqn("7.23", $ (v, v') in funr(r_1, (r_2)^(s t))^(s t) $)

则 $chevron.l S compose (f.f thin v_1), v chevron.r term iff chevron.l S' compose (f.f thin v'_1), v' chevron.r term$，因而由 (7.22) 可知 $chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term$。由于这对所有 $(S, S') in (r_2)^s$ 都成立，可知只要 $(v_1, v'_1) in (r_1)^v$，就有 $(v thin v_1, v' thin v'_1) in (r_2)^(s t)$。所以只要 (7.23) 成立，就有 $(v, v') in funr(r_1, (r_2)^(s t))$；这样我们就证明了 (7.21) 中的包含，这正是所需的。

再来证明 (7.20)。首先注意，由于 $(-)^(s t)$ 是膨胀的，我们有 $(r_1)^v subset.eq (r_1)^(v s t)$。所以，由于 $funr(-, -)$ 在第一个参数上显然是反序的，我们有 $funr((r_1)^(v s t), (r_2)^(s t)) subset.eq funr((r_1)^v, (r_2)^(s t))$；而 $funr((r_1)^v, (r_2)^(s t)) = funr(r_1, (r_2)^(s t))$，因为 $funr(-, -)$ 只取决于第一个参数把哪些值关联起来。因此，为了证明 (7.20)，我们只需证明

#eqn("7.24", $ funr(r_1, (r_2)^(s t)) subset.eq funr((r_1)^(v s t), (r_2)^(s t)) $)

为此，我们使用关于终止的如下事实

$ chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S, v thin v_1 chevron.r term $

它由图 7-2 中的定义立即可得。由此可知

#eqn("7.25", $ (chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term) iff (chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S' compose (x.v' thin x), v'_1 chevron.r term) $)

若 $(v, v') in funr(r_1, (r_2)^(s t))$ 且 $(v_1, v'_1) in (r_1)^v$，那么由 $funr(-, -)$ 的定义，我们有 $(v thin v_1, v' thin v'_1) in (r_2)^(s t)$。所以若 $(S, S') in (r_2)^s$，则

$ chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term $

因此由 (7.25)，我们有

$ chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S' compose (x.v' thin x), v'_1 chevron.r term $

由于此式对所有 $(v_1, v'_1) in (r_1)^v$ 都成立，我们推出

$ (S, S') in (r_2)^s et (v, v') in funr(r_1, (r_2)^(s t)) ==> (S compose (x.v thin x), S' compose (x.v' thin x)) in (r_1)^(v s) $

所以对于任何 $(S, S') in (r_2)^s$ 和 $(v, v') in funr(r_1, (r_2)^(s t))$，由于 $(S compose (x.v thin x), S' compose (x.v' thin x)) in (r_1)^(v s)$，可知对任何 $(v_1, v'_1) in ((r_1)^(v s t))^v subset.eq ((r_1)^(v s))^t$，我们有 $chevron.l S compose (x.v thin x), v_1 chevron.r term iff chevron.l S' compose (x.v' thin x), v'_1 chevron.r term$，因而由 (7.25) 有 $chevron.l S, v thin v_1 chevron.r term iff chevron.l S', v' thin v'_1 chevron.r term$。由于这对所有 $(S, S') in (r_2)^s$ 都成立，可知 $(v thin v_1, v' thin v'_1) in (r_2)^(s t)$。因此只要 $(v, v') in funr(r_1, (r_2)^(s t))$，就有 $(v, v') in funr((r_1)^(v s t), (r_2)^(s t))$，这正是 (7.24) 所需的。□

*7.6.14　习题〔推荐，★〕*　证明图 7-5 中从项关系构造 ${l_i = r_i ii}$ 和 $lambda r . cal(R)(r)$ 的运算#footnote[原书以“定义 7.6.9 的构造 (iii) 和 (iv)”指称这两个运算，但定义 7.6.9 并无编号。——译者注]满足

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

*证明*　对类型 $T$ 的结构作归纳即可得出；$T = X$ 的基础情形使用引理 7.6.12。□

*7.6.17　引理〔逻辑关系的基本性质〕*　定义 7.6.10 的逻辑关系 $Delta$ 具有图 7-4 中定义的可代换性和相容性。□

*证明*　图 7-4 中的第一条可代换性（对于用值代换值变量封闭）对 $Delta$ 成立，是因为 $Delta$ 是借助封闭代换来定义的。第二条可代换性（对于用类型代换类型变量封闭）对 $Delta$ 成立，是因为引理 7.6.16。

现在考虑图 7-4 中的各条相容性。FML 项和值的文法（图 7-1）中每个子句各对应一条。我们逐一考虑，给出其中一些情形的细节，其余的留作习题（附有解答）。

*值变量*：这一情形由定义 7.6.10 中 $Delta$ 的定义立即可得。

*常量*：我们必须对每个常量 $c$（设 $Typeof(c) = Gnd$）证明 $(c, c) in Gnd[rv] = (IdG)^(s t)$。而由 $IdG$ 的定义（图 7-5），$(c, c) in IdG$；并且由引理 7.6.5，$IdG subset.eq (IdG)^(s t)$。

*递归函数*：每个 $T[rv]$ 都是可值化的，因而是闭的（引理 7.6.12）；再利用性质 (7.19)，递归函数的相容性就归结为习题 7.6.18 中的性质。

*记录值*：这一情形由习题 7.6.19 中的性质得出。

*类型抽象*：这一情形由习题 7.6.20 中的性质得出。

*包值*：利用引理 7.6.16，这一情形容易由图 7-5 中 ${exists r, cal(R)(r)}$ 的定义得出。

*条件*：这一情形由习题 7.6.21 中的性质得出。

*运算*：由引理 7.6.15，只要对任何（类型合适的）常量 $c_i$ 和运算符 $"op"$ 证明了 $("op"(c_i ii), "op"(c_i ii)) in (IdG)^(s t)$，就能得出这一相容性。而如果 $"op"(c_i ii)$ 的值是常量 $c$，那么对于任何 $S$，

$ chevron.l S, "op"(c_i ii) chevron.r term iff chevron.l S, c chevron.r term $

因此对于任何 $(S, S') in (IdG')^s$（其中 $Gnd' = Typeof(c)$），我们有

$ chevron.l S, "op"(c_i ii) chevron.r term & iff chevron.l S, c chevron.r term \
  & iff chevron.l S', c chevron.r term && quad ("因为" (c, c) in "Id"_(Gnd')) \
  & iff chevron.l S', "op"(c_i ii) chevron.r term $

所以我们确实有 $("op"(c_i ii), "op"(c_i ii)) in (IdG)^(s t)$。

*应用*：这一情形相当于证明：设 $r_1$ 和 $r_2$ 是闭的项关系，若递归函数值 $v$ 和 $v'$ 满足 $(v, v') in funr(r_1, r_2)^(s t)$，则对任何 $(v_1, v'_1) in r_1$#footnote[此处应为 $(r_1)^v$。——译者注]，都有 $(v thin v_1, v' thin v'_1) in r_2$。而利用引理 7.6.13 的第一部分，这一性质由 $funr(-, -)$ 的定义立即得出：因为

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

#eqn("7.29", $ (sb(f, v) sb(x, v_1) t, sb(f, v') sb(x, v'_1) t') in r_2, \
  "对所有" (v, v') in funr(r_1, r_2) "和" (v_1, v'_1) in (r_1)^v $)

利用引理 7.6.8 中确立的可值化项关系的可容许性，证明 $(F, F') in funr(r_1, r_2)$。□

*7.6.19　习题〔★★〕*　设对 $i in 1..n$，有 $v_i in Val(T_i)$、$v'_i in Val(T'_i)$ 以及满足 $r_i = (r_i)^(s t)$ 的 $r_i in TRel(T_i, T'_i)$。令

$ v & eq.def rcd(l_i = v_i ii) in Val(rcd(l_i : T_i ii)) \
  v' & eq.def rcd(l_i = v'_i ii) in Val(rcd(l_i : T'_i ii)) $

证明：若对 $i in 1..n$ 有 $(v_i, v'_i) in r_i$，则 $(v, v')$ 属于图 7-5 中定义的值关系 ${l_i = r_i ii}$。□

*7.6.20　习题〔★★〕*　设 $T$ 和 $T'$ 是至多以 $X$ 为自由变量的类型。假设对每个 $T_1, T'_1 in Typ$ 和 $r in TRel(T_1, T'_1)$，给定 $TRel(sb(X, T_1) T, sb(X, T'_1) T')$ 中的一个闭的项关系 $cal(R)(r)$（即 $cal(R)(r) = cal(R)(r)^(s t)$）。证明：若值 $v$ 和 $v'$ 满足

$ X tack v : T quad quad X tack v' : T' quad quad forall T_1, T'_1 in Typ, r in TRel(T_1, T'_1). thin (sb(X, T_1) v, sb(X, T'_1) v') in cal(R)(r) $

则 $(lambda X . v, lambda X . v')$ 属于图 7-5 中定义的值关系 $lambda r . cal(R)(r)$。□

*7.6.21　习题〔★★〕*　设 $(v, v') in ("Id"_Bool)^(s t)$ 且 $(t_1, t'_1), (t_2, t'_2) in r$，其中 $r in TRel(T, T')$ 是闭的（即 $r = r^(s t)$）。证明

$ ("if" v "then" t_1 "else" t_2, "if" v' "then" t'_1 "else" t'_2) $

属于 $r$。□

*7.6.22　习题〔★★〕*　设 $T$ 和 $T'$ 是至多以 $X$ 为自由变量的类型。假设对每个 $T_1, T'_1 in Typ$ 和 $r_1 in TRel(T_1, T'_1)$，给定 $TRel(sb(X, T_1) T, sb(X, T'_1) T')$ 中的一个闭的项关系 $cal(R)(r_1) = cal(R)(r_1)^(s t)$。再假设对某些闭类型 $T_2, T'_2 in Typ$，给定一个闭的项关系 $r_2 = (r_2)^(s t) in TRel(T_2, T'_2)$。证明：若项 $t$、$t'$ 满足#footnote[原书下式末尾误作 $(sb(X, T_1) sb(x, v_1) t, sb(X, T_1) sb(x, v_1) t)$，又把 $cal(R)(r_1)^v$ 误作 $(r_1)^v$。——译者注]

$ X, x : T tack t : T_2 quad quad X, x : T' tack t' : T'_2 $
$ forall T_1, T'_1 in Typ, r_1 in TRel(T_1, T'_1), (v_1, v'_1) in cal(R)(r_1)^v. thin (sb(X, T_1) sb(x, v_1) t, sb(X, T'_1) sb(x, v'_1) t') in r_2 $

则只要 $(v, v') in {exists r_1, cal(R)(r_1)}^(s t v)$，就有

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

按定义 7.6.10 展开，假设闭类型 $T$ 的闭项 $t$ 和 $t'$ 是 $Delta$ 相关的，就意味着 $(t, t') in T[thin]$，其中 $T[thin]$ 是类型 $T$ 在空的项关系列表上的作用。由引理 7.6.12，$T[thin]$ 是可值化的；所以 $(t, t') in T[thin]^(v s t)$。因此，为了证明 (7.30)，只需证明 $(Id, Id) in (T[thin]^v)^s$；而对于任何 $(v, v') in T[thin]^v$，

$ chevron.l Id, v chevron.r term quad "当且仅当" quad chevron.l Id, v' chevron.r term $

由图 7-2 中的公理 (S-NilVal) 平凡地成立。□

终于可以把所有部分组合起来，证明本节的主要结果了。这样也就完成了定理 7.5.7 的证明。

*7.6.25　定理〔$cx$ 等于 $Delta$ 等于 $ciu$〕*　FML 上下文等价 $cx$（如定理 7.5.3 所定义）与定义 7.6.10 的逻辑关系 $Delta$ 以及 ciu 等价 $ciu$（定义 7.5.5）重合：$Gamma tack t cx t' : T$ 成立，当且仅当 $Gamma tack t Dl t' : T$ 成立，当且仅当 $Gamma tack t ciu t' : T$ 成立。□

*证明*　只需证明下面的包含链成立：

$ cx class("relation", limits(subset.eq)^((1))) ciu class("relation", limits(subset.eq)^((3))) Dl class("relation", limits(subset.eq)^((2))) cx $

(1) 这是我们已在 §7.5 中证明的定理 7.5.7 的那一半。

(2) 我们还没有证明 $Delta$ 是等价关系；事实上，只有在证明了它与 $cx$ 和 $ciu$（容易看出它们是等价关系）重合之后，我们才能推出这一点。然而，我们已经证明了 $Delta$ 是相容的、可代换的和充分的（引理 7.6.17 和 7.6.24）。在定理 7.5.3 的证明中，我们构造的 $cx$ 是所有满足这三条的尊重类型的关系的并，并没有要求它们也是等价关系；因此 $Delta$ 包含于 $cx$。

(3) $ciu$ 和 $Delta$ 在开项上都是借助代换定义的。注意到这一点，我们可以把引理 7.6.8 的第一部分与引理 7.6.12 结合起来，得到

#eqn("7.31", $ Gamma tack t ciu t' : T et Gamma tack t' Dl t'' : T ==> Gamma tack t Dl t'' : T $)

我们在定理 7.5.3 的证明中指出过，每个相容的项关系都是自反的。（对项的结构作归纳，很容易证明这一点。）由于 $Delta$ 是相容的（引理 7.6.17），它当然是自反的。因此我们可以在 (7.31) 中取 $t' = t''$，推出 $Gamma tack t ciu t' : T$#footnote[原书此处误作 $cx$。——译者注] 蕴涵 $Gamma tack t Dl t' : T$。□

== 7.7　操作外延性 <atapl-7-7>

本节推导定理 7.6.25 的一些结果。既然我们已经知道上下文等价与 ciu 等价重合（定理 7.5.7），在给出 $cx$ 的一般性质时，我们将尽可能只关注闭类型的闭项，因为用封闭代换就可以得到开项的相应性质。

*7.7.1　定理〔值的外延性〕*　下面给出各种类型的值的外延性原则；其中关于包值的一条，是前面讨论过的最终版本（原则 7.3.6）的形式化。

+ *常量*：给定同一 ground type（设为 $Gnd$）的常量 $c$、$c'$，$emptyset tack c cx c' : Gnd$ 成立当且仅当 $c = c'$。
+ *函数*：给定 $f : T_1 -> T_2, x : T_1 tack t : T_2$ 和 $f : T_1 -> T_2, x : T_1 tack t' : T_2$，分别把递归函数值 $fun(f, x, T_1, t, T_2)$ 和 $fun(f, x, T_1, t', T_2)$ 记为 $v$ 和 $v'$，那么 $emptyset tack v cx v' : T_1 -> T_2$ 当且仅当对所有满足 $emptyset tack v_1 : T_1$ 的 $v_1$，都有 $emptyset tack sb(f, v) sb(x, v_1) t cx sb(f, v') sb(x, v_1) t' : T_2$。
+ *记录*：给定值 $emptyset tack v_i : T_i$ 和 $emptyset tack v'_i : T_i$（$i in 1..n$），那么 $emptyset tack rcd(l_i = v_i ii) cx rcd(l_i = v'_i ii) : rcd(l_i : T_i ii)$ 当且仅当对每个 $i in 1..n$，$emptyset tack v_i cx v'_i : T_i$。
+ *类型抽象*：给定 $X tack v : T$ 和 $X tack v' : T$，那么 $emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当对所有闭类型 $T'$，$emptyset tack sb(X, T') v cx sb(X, T') v' : sb(X, T') T$。
+ *包*：对于任何闭存在类型 $ex(X, T)$、闭类型 $T_1$、$T_2$ 以及值 $emptyset tack v_i : sb(X, T_i) T$（$i = 1, 2$），如果存在某个项关系 $r in TRel(T_1, T_2)$ 使得 $(v_1, v_2) in T[r]$，那么
  $ emptyset tack pk(T_1, v_1, ex(X, T)) cx pk(T_2, v_2, ex(X, T)) : ex(X, T) $
  成立。□

*证明*

+ 常量的性质由引理 7.6.15 与定理 7.6.25 结合得出。
+ 设对所有满足 $emptyset tack v_1 : T_1$ 的 $v_1$，有
  #eqn("7.32", $ emptyset tack sb(f, v) sb(x, v_1) t cx sb(f, v') sb(x, v_1) t' : T_2 $)
  其中 $v$ 和 $v'$ 如定理的第 2 部分。为了证明 $emptyset tack v cx v' : T_1 -> T_2$，由定理 7.6.25，只需证明 $emptyset tack v Dl v' : T_1 -> T_2$，即 $(v, v') in (T_1 -> T_2)[thin] = funr(T_1[thin], T_2[thin])^(s t)$。事实上我们证明 $(v, v') in funr(T_1[thin], T_2[thin])$。为此我们必须证明：若 $(v_1, v'_1) in T_1[thin]^v$，则 $(v thin v_1, v' thin v'_1) in T_2[thin]$。再次由定理 7.6.25，这等同于证明：若 $emptyset tack v_1 cx v'_1 : T_1$，则 $emptyset tack v thin v_1 cx v' thin v'_1 : T_2$。正如推论 7.5.8 中所指出的，我们可以把函数应用的基本归约变为一个 ciu 等价，因而由定理 7.6.25 变为一个上下文等价：
  #eqn("7.33", $ emptyset tack v thin v_1 cx sb(f, v) sb(x, v_1) t : T_2 $)
  对 $v' thin v'_1$ 也类似。因此我们只需证明：若 $emptyset tack v_1 cx v'_1 : T_1$，则 $emptyset tack sb(f, v) sb(x, v_1) t cx sb(f, v') sb(x, v'_1) t' : T_2$。而由假设 (7.32)，利用 $cx$ 的自反性和可代换性，就能得出这一点。这样我们就确立了第 2 条性质的一半（困难的那一半）。反过来，若 $emptyset tack v cx v' : T_1 -> T_2$，那么对任何 $emptyset tack v_1 : T_1$，$cx$ 的相容性给出 $emptyset tack v thin v_1 cx v' thin v_1 : T_2$；然后与前面一样，再与 (7.33) 组合，就得到 (7.32)。
+ 记录的外延性留作习题（7.7.2）。
+ 现在证明类型抽象的性质。设
  #eqn("7.34", $ forall T' in Typ. quad emptyset tack sb(X, T') v cx sb(X, T') v' : sb(X, T') T $)
  注意，由于 $Delta$ 与 $cx$ 重合（定理 7.6.25），它是自反的，因此 $X tack v Dl v : T$ 成立。按照定义 7.6.10，这意味着对所有 $T_1, T'_1 in Typ$ 和 $r in TRel(T_1, T'_1)$，有 $(sb(X, T_1) v, sb(X, T'_1) v) in T[r]$。由于 $T[r]$ 是闭的（引理 7.6.12），我们可以把 (7.34) 与引理 7.6.8 的第一部分结合起来（凭借定理 7.6.25，用 $cx$ 代替 $ciu$），得出对所有 $r$ 有 $(sb(X, T_1) v, sb(X, T'_1) v') in T[r]$。然后利用推论 7.5.8(v) 中的等价，我们有
  $ forall T_1, T'_1 in Typ, r in TRel(T_1, T'_1). quad ((lambda X . v) T_1, (lambda X . v') T'_1) in T[r] $
  因此 $(lambda X . v, lambda X . v')$ 属于 $lambda r . T[r]$。由于 $lambda r . T[r] subset.eq (lambda r . T[r])^(s t)$，而后者按定义等于 $(forall X . T)[thin]$，我们有 $emptyset tack lambda X . v Dl lambda X . v' : forall X . T$，因而由定理 7.6.25，$emptyset tack lambda X . v cx lambda X . v' : forall X . T$。这样我们就确立了第 4 条性质的一半（困难的那一半）。另一半的论证与性质 2 的论证类似，使用推论 7.5.8(v) 和 $cx$ 的同余性质。
+ 最后考虑包值的外延性。（注意，与其他四条不同，这一条只给出了上下文等价的充分条件；下面的例 7.7.4 表明，这一条件不是必要的。）若 $(v_1, v_2) in T[r]$，则由定义 7.6.9 我们有
  $ (pk(T_1, v_1, ex(X, T)), pk(T_2, v_2, ex(X, T))) & in {exists r, T[r]} \
    & subset.eq {exists r, T[r]}^(s t) \
    & = ex(X, T)[thin] $
  于是 $emptyset tack pk(T_1, v_1, ex(X, T)) Dl pk(T_2, v_2, ex(X, T)) : ex(X, T)$，再应用定理 7.6.25，就得到所要的上下文等价。□

*7.7.2　习题〔★★，↛〕*　利用定理 7.6.25、推论 7.5.8 以及定义 7.6.9 中项关系 ${l_i = r_i ii}$ 的定义，推出定理 7.7.1 中的外延性性质 3。□

为了说明定理 7.7.1(5) 在实践中如何使用，我们用它来确立例 7.3.5 中的上下文等价。

*7.7.3　例*　回忆例 7.3.5 中的类型 Semaphore 及其值 semaphore1、semaphore2。为了用定理 7.7.1(5) 证明 $emptyset tack "semaphore1" cx "semaphore2" : "Semaphore"$，只需证明 $(v_1, v_2) in T[r]$，其中#footnote[原书下面 $v_1$ 中 read 的参数类型误作 Int。——译者注]

$ T & eq.def {"bit" : X, "flip" : X -> X, "read" : X -> Bool} \
  v_1 & eq.def {"bit" = tf, "flip" = lambda x : Bool . "not" x, "read" = lambda x : Bool . x} \
  v_2 & eq.def {"bit" = 1, "flip" = lambda x : Int . 0 - 2 * x, "read" = lambda x : Int . x >= 0} $

而 $r in VRel(Bool, Int)$ 为

$ r eq.def & {(tf, m) | m = (-2)^n "对某个偶数" n >= 0} union \
  & {(ff, m) | m = (-2)^n "对某个奇数" n >= 0} $

由于 $r$ 是值关系，我们可以利用引理 7.6.13 把 $T[r]$ 稍加化简：

$ T[r] & eq.def {"bit" = r^(s t), "flip" = funr(r^(s t), r^(s t))^(s t), "read" = funr(r^(s t), "Id"_Bool^(s t))^(s t)}^(s t) \
  & = {"bit" = r^(s t), "flip" = funr(r, r^(s t))^(s t), "read" = funr(r, "Id"_Bool^(s t))^(s t)}^(s t) $

所以，由于 $(-)^(s t)$ 是膨胀的，为了证明 $(v_1, v_2) in T[r]$，只需证明

$ (tf, 1) & in r \
  (lambda x : Bool . "not" x, lambda x : Int . 0 - 2 * x) & in funr(r, r^(s t)) \
  (lambda x : Bool . x, lambda x : Int . x >= 0) & in funr(r, "Id"_Bool^(s t)) $

这些都由 $r$ 的定义得出。第一条是平凡的；后两条还需要用到 $funr(-, -)$ 的定义，以及 $r^(s t)$ 和 $"Id"_Bool^(s t)$ 这样的闭关系尊重 ciu 等价这一事实（引理 7.6.8）。例如，若 $(v_1, v'_1) in r$，则 $(lambda x : Bool . "not" x) v_1$ 和 $(lambda x : Int . 0 - 2 * x) v'_1$ 分别 ciu 等价于 $r$ 相关的值 $v_2$ 和 $v'_2$；于是，由于 $(v_2, v'_2) in r subset.eq r^(s t)$ 并且后者是闭的，我们有 $((lambda x : Bool . "not" x) v_1, (lambda x : Int . 0 - 2 * x) v'_1) in r^(s t)$。由于此式对所有 $(v_1, v'_1) in r$ 都成立，我们得到 $(lambda x : Bool . "not" x, lambda x : Int . 0 - 2 * x)$ 属于 $funr(r, r^(s t))$。□

定理 7.7.1(5) 给出了包值上下文等价的一个充分条件，但这一条件不是必要的：即使不存在使 $(v_1, v_2) in T[r]$ 成立的 $r in TRel(T_1, T_2)$，$pk(T_1, v_1, ex(X, T))$ 也可能与 $pk(T_2, v_2, ex(X, T))$ 上下文等价。本节其余部分就给出一个例子，说明这一令人不快的现象。（这个例子基于 Ian Stark 的一个建议；我们曾合作研究函数和动态分配的名字的逻辑关系，见 Pitts 和 Stark（1993），这个建议就源自那项研究。）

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

因此，$N$ 是一个没有值的类型（习题 7.7.6）。函数 $G$ 应用于类型 $N -> Bool$ 的任何值都发散。函数 $G'$ 应用于类型 $Bool -> Bool$ 的值时，如果该值（例如恒等函数）把 $tf$ 映为 $tf$、把 $ff$ 映为 $ff$，就返回 $tf$；否则一律发散。我们断言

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

再来证明 (ii)。现在我们知道，它不能由定理 7.7.1 中包值的外延性原则推出，因此只得用蛮力来证明这个上下文等价。利用图 7-2 中定义的终止关系，可以得到一种证明 ciu 等价、进而证明上下文等价的策略（尽管相当乏味），不妨称之为*终止归纳*。于是，为了证明 (ii)，只需证明这两个项是 ciu 等价的：

$ forall S. quad chevron.l S, pk(N, G, Q) chevron.r term iff chevron.l S, pk(Bool, G', Q) chevron.r term $

如果试图对终止关系 $chevron.l -, - chevron.r term$ 的推导作归纳（对所有 $S$ 同时进行）来证明它，很快就会意识到需要更强的归纳假设，即对所有帧栈 $S$ 和项 $t$ 证明

$ & chevron.l sb(x, pk(N, G, Q)) S, sb(x, pk(N, G, Q)) t chevron.r term \
  "当且仅当" & chevron.l sb(x, pk(Bool, G', Q)) S, sb(x, pk(Bool, G', Q)) t chevron.r term $

对图 7-2 中终止关系的定义作归纳（对所有 $S$ 和 $t$ 同时进行），就可以证明这一点。细节从略，只指出一点：唯一困难的归纳步骤是基本归约 (R-UnpackPack)（图 7-2#footnote[原书此处误作“图 7-3”。——译者注]）中 $t$ 形如 $"let" {* X, g} = x "in" t'$ 的情形。对于这一步，可以先对所有帧栈 $S$ 和项 $t$ 证明

$ & chevron.l sb(X, N) sb(g, G) S, sb(X, N) sb(g, G) t chevron.r term \
  "当且仅当" & chevron.l sb(X, Bool) sb(g, G') S, sb(X, Bool) sb(g, G') t chevron.r term $

这同样是对终止关系的定义作归纳来证明的。细节仍然从略，只指出现在唯一困难的归纳步骤是基本归约 (R-AppAbs) 中 $t$ 形如 $g thin v$（$v$ 为某个值）的情形。证明这一步可以使用下面的引理 7.7.5。(ii) 中的上下文等价之所以成立，核心原因就在这条引理：如果提供给 $G'$ 的参数足够多态（存在抽象保证了这一点），那么它特化到 Bool 时，就不可能具有（$tf |-> tf$，$ff |-> ff$）这样的功能，而要把 $G'$ 与总是发散的 $G$ 区分开，恰恰需要这一功能。□

*7.7.5　引理*　对于任何满足 $X, g : P tack v : X -> Bool$ 的值 $v$，$G'(sb(X, Bool) sb(g, G') v)$ 的求值不终止。□

*证明*　我们可以使用上一节中的逻辑关系来证明。考虑 $VRel(Bool, Bool)$ 中的如下值关系：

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

于是 $(sb(X, Bool) sb(g, G') v) tf$ 和 $(sb(X, Bool) sb(g, G') v) ff$ 是类型 Bool 的上下文等价的闭项。因此，不可能前者求值为 $tf$ 而后者求值为 $ff$（参见习题 7.5.10）；既然如此，按 $G'$ 的定义，$G'(sb(X, Bool) sb(g, G') v)$ 的求值必定不终止。□

*7.7.6　习题〔★，↛〕*　考察用图 7-1 中的规则可能得到的各种定型推导，由此证明不存在满足 $emptyset tack v : forall X . X$ 的值 $v$。（注意，注 7.4.1 提到，全称量化类型的值在语法上受到限制；这一限制在这里起着关键作用。）□

*7.7.7　注〔不终止的作用〕*　例 7.7.4 表明，要证明 FML 中存在类型的值上下文等价，这里给出的逻辑关系是不完备的。该例子利用了一点：由于存在递归函数值，FML 项的求值不一定终止。然而，不完备性的根源似乎主要不在于求值可能不终止，而在于存在没有值的类型（如 $forall X . X$）。Eijiro Sumii（私人通信）提出了例 7.7.4 的如下“终止”版本：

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

考虑只有非递归函数抽象的 FML 版本（即只有 $lambda x : T . t$ 而没有 $fun(f, x, T, t, T')$）。在这个版本中，求值总是终止的。所以，要使上下文等价不平凡，就应当这样表述：在所有 ground type 的上下文中，观察是否收敛到同一个 ground 值。相应地修改项关系和栈关系上的运算 $(-)^s$ 和 $(-)^t$ 的定义，就可以为这个终止的 FML 版本建立一个逻辑关系。例 7.7.4 中的性质 (i) 和 (ii) 在这个版本中似乎对 $H$ 和 $H'$ 也成立（第一条可用前面给出的同一论证，第二条则需要不同的论证，但关键仍在于例 7.7.4 的证明末尾的那个观察）。这个问题留给读者研究，作为一道扩展习题。□

引理 7.7.5 的证明利用了 FML 中多态类型的“关系参数性”性质。事实上，关于类型抽象值，定理 7.6.25 告诉我们的远不止定理 7.7.1(4) 的外延性。

*7.7.8　定理〔∀ 类型的关系参数性〕*　给定 $X tack v : T$ 和 $X tack v' : T$，那么 $emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当对所有闭类型 $T_1, T'_1 in Typ$ 和所有项关系 $r in TRel(T_1, T'_1)$，都有 $(sb(X, T_1) v, sb(X, T'_1) v') in T[r]$。□

*证明*　由定理 7.6.25，我们有：$emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当 $emptyset tack lambda X . v Dl lambda X . v' : forall X . T$，即当且仅当 $(lambda X . v, lambda X . v') in (forall X . T)[thin] = (lambda r . T[r])^(s t)$。由于 $lambda X . v$ 和 $lambda X . v'$ 是值，后者成立当且仅当 $(lambda X . v, lambda X . v') in (lambda r . T[r])^(s t v)$，而由引理 7.6.12 和习题 7.6.14，$(lambda r . T[r])^(s t v) = lambda r . T[r]$。因此 $emptyset tack lambda X . v cx lambda X . v' : forall X . T$ 当且仅当 $(lambda X . v, lambda X . v') in lambda r . T[r]$。按定义（图 7-5），此式成立当且仅当对所有闭类型 $T_1, T'_1 in Typ$ 和所有项关系 $r in TRel(T_1, T'_1)$，$((lambda X . v) T_1, (lambda X . v') T'_1) in T[r]$；而后者成立当且仅当 $(sb(X, T_1) v, sb(X, T'_1) v') in T[r]$，因为 $(lambda X . v) T_1 ciu sb(X, T_1) v$ 且 $(lambda X . v') T'_1 ciu sb(X, T'_1) v'$（所以我们可以使用引理 7.6.8 和 7.6.12）。□

定理 7.7.1(4) 的作用在于给出一种方法，用来确立两个类型抽象值上下文等价。相比之下，定理 7.7.8 的作用在于，它给出了以类型变量为参数的值族的有用性质。给定这样一个值 $X tack v : T$，由于 $cx$ 是自反的，我们有 $emptyset tack lambda X . v cx lambda X . v : forall X . T$；因此该定理有如下推论。

*7.7.9　推论*　给定值 $X tack v : T$，对所有 $T_1, T'_1 in Typ$ 和所有 $r in TRel(T_1, T'_1)$，都有 $(sb(X, T_1) v, sb(X, T'_1) v) in T[r]$。□

这类“关系参数性”性质常常可以用来证明上下文等价：我们已经在引理 7.7.5 的证明中看到了一个例子，其他例子可以在 Pitts（2000）、Bierman、Pitts 和 Russo（2000）以及 Johann（2002）中找到。然而，FML 中的函数应用和类型抽象是严格的，因此人们可能期望的参数性性质，FML 并不全都满足。例如，Pitts（2000）§7 研究了 PCF（Plotkin，1977）的一个多态版本，并证明了在该版本中

$ ex(X, T) tilde.equiv forall Y . (forall X . T -> Y) -> Y $

成立（其中 $tilde.equiv$ 是“在上下文等价意义下的双射”，见原则 7.3.4）。然而这一双射对 FML 一般不成立（习题 7.7.10）。

*7.7.10　习题〔★★★〕*　考虑例 7.7.4 中的类型 $N eq.def forall X . X$，你已在习题 7.7.6 中证明了它没有闭值。证明不可能存在值

$ i & in Val(ex(X, N) -> forall Y . (forall X . N -> Y) -> Y) \
  j & in Val((forall Y . (forall X . N -> Y) -> Y) -> ex(X, N)) $

使得它们在如下意义下互逆：

$ p : ex(X, N) & tack j(i thin p) cx p : ex(X, N) \
  y : forall Y . (forall X . N -> Y) -> Y & tack i(j thin y) cx y : forall Y . (forall X . N -> Y) -> Y $
□

*7.7.11　习题〔★★★，↛〕*　注 7.3.7 断言原则 7.3.4 是原则 7.3.6 的特例，请验证这一断言。为此，你首先必须定义原则 7.3.4 中提到的作用，即 FML 类型在双射上的作用。□

== 7.8　注记 <atapl-7-8>

本章是 Pitts（1998）的修订扩充版，也借鉴了 Pitts（2000）中的材料。

在讨论有类型操作推理时，我们集中讨论了如何推理程序片段的上下文等价。上下文等价按构造就是同余关系，因此在推导片段之间的等价时，可以使用通常形式的等式推理（等量代换等量）。然而，这种推理要能进行，先得有一些基本定律，而上下文等价的定义并不便于确立这些定律。为了绕过这个问题，我们研究了上下文等价的两种刻画：ciu 等价（定义 7.5.5）和某种基于操作的逻辑关系（定义 7.6.10）。

对于上下文等价的非形式概念（定义 7.3.2），人们已经结合种类繁多的程序设计语言作过研究。如果语言的操作语义涉及非确定性（通常是因为语言支持某种形式的并发或交互式计算），那么上下文等价往往会把太多的程序视为同一，于是人们转而使用各种余归纳的互模拟等价概念（例如，参见 Sangiorgi 和 Walker#footnote[即 Davide Sangiorgi 与 David Walker 合著的 _The π-Calculus_；原书此处及参考文献把合著者误记作“David”。——译者注]，2001 的教材）。但即使只考虑操作语义是确定性的语言，仍然可以问：如果添加更多特性，例如递归数据类型、可变状态以及 Objective Caml 风格的面向对象特性，本章的结果在多大程度上依然成立？

ciu 等价的优点是在这方面相当健壮：即使有了这些特性，它仍可以刻画上下文等价（Honsell、Mason、Smith 和 Talcott，1995；Talcott，1998）。然而，它的用处主要局限于确立推论 7.5.8 中的转换之类的基本定律；如果不借助我们在例 7.7.4 的证明中简述的那种乏味的“终止归纳”，就不能直接用它来确立定理 7.7.1 中那样的外延性性质。有些“应用式互模拟等价”概念已经用于函数式语言和基于对象的语言（Gordon，1995，1998），ciu 等价与它们关系相当密切，因为二者的同余性质都可以用 Howe（1996）的一种巧妙技术来确立。应用式互模拟等价的优点在于，它的定义本身就包含了外延性；所以当它确实与上下文等价重合时，就提供了一种确立 $cx$ 的某些外延性性质的方法（例如定理 7.7.1 中的 (1)–(4)，但据我所知，不包括包值的性质 (5)）。

本章建立的这种基于操作的逻辑关系，为分析上下文等价提供了非常强大的手段。我们不仅用它证明了 FML 的转换和简单的外延性原则，还证明了 $cx$ 的一些相当微妙的性质，例如定理 7.7.1(5) 和 7.7.8。类似的逻辑关系可以用来证明 ML 式引用以及线性类型的一些性质：参见 Pitts 和 Stark（1998），Bierman、Pitts 和 Russo（2000），以及 Pitts（2002）。遗憾的是，逻辑关系的特征是：函数相关，当且仅当它们把相关的参数映为相关的结果。这使得在存在“递归特性”时很难定义逻辑关系。我所说的递归特性，是指这样一些程序设计语言特性：要给出它们的指称语义，就必须求解某种论域方程，其中被定义的论域既正向出现（在偶数个函数空间构造的左边），又负向出现（在奇数个函数空间构造的左边）。涉及函数类型的递归数据类型会导致这样的论域方程；ML 中使用指向函数的引用也是如此。利用 Pitts（1996）等文中的技术，可以在具有这些特性的语言的指称语义中定义合适的逻辑关系，但它们告诉我们的是指称相等的性质，而指称相等往往只是上下文等价的一个很差的（尽管是安全的）近似。因此，人们试图为这些指称逻辑关系寻找语法上的类似物：参见 Birkedal 和 Harper（1999）。展开定理（定理 7.4.4）为这样的方法提供了基础。然而，要取得进一步的进展，似乎需要全新的想法。因此我留下最后一道习题，它的解答不包括在本书中。

*7.8.1　习题〔★★★★…，↛〕*　像 TAPL 第 20 章图 20-1 那样，用同构递归类型 $mu X . T$ 扩展 FML。对于扩展后的语言，试证明本章为 FML 建立的那一类上下文等价的性质；可以像 §7.6 那样寻找一个基于操作的逻辑关系，也可以用别的方法。（如果只考虑 $T$ 中不含 $X$ 的负向出现的同构递归类型 $mu X . T$，这一特殊情形见 Johann（2002），不过那里针对的是非严格函数式语言。Vouillon 和 Melliès（2004）中递归多态的广义理想模型使用了与我们在 §7.6 中所用的同一种 Galois 连接，很可能有助于阐明这一习题。Sumii 和 Pierce［2005］最近的工作也与之相关。）□
