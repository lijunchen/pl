#import "figures/rules.typ": added, grammar, rule-figure, section

= 第 13 章　引用 <tapl-13>

至此，我们已经考察了多种*纯*语言特性，包括函数抽象、数和布尔值等基本类型，以及记录和变体等结构化类型。这些特性构成了大多数程序设计语言的骨架——无论是 Haskell 一类纯函数式语言、ML 一类“大体上是函数式”的语言、C 一类命令式语言，还是 Java 一类面向对象语言。

大多数实用程序设计语言还包含各种*非纯*特性，迄今所用的简单语义框架不足以描述它们。具体而言，在这些语言中，对项求值除了产生结果之外，还可能给可变变量（引用单元、数组、可变记录字段等）赋值，经由文件、显示设备或网络连接执行输入输出，借助异常、跳转或 continuation 实现非局部控制转移，以及参与进程间同步与通信，等等。在程序设计语言文献中，这类计算的“副作用”更一般地称为*计算效应*（computational effects）。

本章将探讨如何在此前考察的演算中加入一种计算效应——可变引用。#footnote[本章研究的系统是带有 `Unit` 和引用的简单类型 λ 演算（图 13-1）。相应的 OCaml 实现是 `fullref`。]主要的扩展在于显式处理*存储*（亦称*堆*）。这项扩展定义起来十分直接；最有意思之处，在于需要相应细化类型保持性定理（13.5.3）的表述。第 14 章将考察另一类效应——异常与非局部控制转移。

== 13.1　引言 <tapl-13-1>

几乎每种程序设计语言#footnote[即便是 Haskell 这样的“纯函数式”语言，也借助*单子*（monad）等扩展提供了赋值能力。]都提供某种*赋值*操作，用以改变一块已分配存储的内容。有些语言——尤其是 ML 及其近亲——将名字绑定机制与赋值机制分离开来。变量 `x` 的值可以是数 5，变量 `y` 的值则可以是指向某个可变单元的*引用*（或*指针*），该单元当前存着 5，这种区别对程序员是可见的。我们可以把 `x` 与另一个数相加，却不能对它赋值；可以直接用 `y` 给它所指的单元赋予新值（写作 `y:=84`），却不能直接把 `y` 作为实参传给 `plus`，而必须显式地*解引用*，写作 `!y`，以取得单元的当前内容。在大多数其他语言中——特别是在包括 Java 在内的整个 C 语言家族中——每个变量名都指向一个可变单元，对变量解引用以取得当前内容的操作则是隐式的。#footnote[严格说来，C 或 Java 中大多数类型为 $T$ 的变量，实际上都应看作指向存放 $op("Option")(T)$ 型值的单元的指针，以反映变量的内容既可以是真正的值，也可以是特殊值 `null`。]

做形式化研究时，把这两种机制分开是有好处的；#footnote[从语言设计的角度看，这种分离也有充分的理由。将使用可变单元设为显式选择而非默认行为，有助于鼓励以函数式为主、节制使用引用的编程风格；这种做法往往让程序明显更易于编写、维护和推理，在存在并发等特性时尤甚。]本章的展开将紧随 ML 的模型。要把这里所得的认识应用到类 C 语言上，只需把若干区分合而为一，并将解引用等操作由显式改为隐式即可。

=== 基本操作

引用的基本操作有三：*分配*、*解引用*和*赋值*。分配引用时，使用 `ref` 算子，并为新单元提供初值。

```
r = ref 5;
▶ r : Ref Nat
```

类型检查器的回应表明，`r` 的值是一个引用，指向一个始终存放数的单元。要读取该单元的当前值，使用解引用算子 `!`。

```
!r;
▶ 5 : Nat
```

要改变单元中保存的值，就使用赋值算子。

```
r := 7;
▶ unit : Unit
```

（赋值的结果是平凡值 `unit`，见 §11.2。）若再次对 `r` 解引用，便会看到更新后的值。

```
!r;
▶ 7 : Nat
```

=== 副作用与顺序执行

赋值表达式的结果是平凡值 `unit`，这与 §11.3 定义的*顺序执行*记法契合得恰到好处：要依次求值两个表达式并返回第二个表达式的值，我们可以写成

```
(r:=succ(!r); !r);
▶ 8 : Nat
```

而不必采用等价却更繁琐的写法：

```
(λ_:Unit. !r) (r := succ(!r));
▶ 9 : Nat
```

将第一个表达式的类型限制为 `Unit`，只有在确实能保证第一个值平凡无用时才允许丢弃它，这有助于类型检查器捕获一些低级错误。

注意，若第二个表达式也是赋值，整个序列的类型仍为 `Unit`，因此可以合法地将它放在另一个 `;` 的左边，构成更长的赋值序列：

```
(r:=succ(!r); r:=succ(!r); r:=succ(!r); r:=succ(!r); !r);
▶ 13 : Nat
```

=== 引用与别名

务必牢记绑定到 `r` 的*引用*与它所指向的存储*单元*之间的区别。

#align(center)[`r` $=$ $arrow.long$ #box(stroke: 0.5pt, inset: 4pt)[13]]

若复制 `r`，例如将它的值绑定到另一个变量 `s`，

```
s = r;
▶ s : Ref Nat
```

复制的只是引用（图中的*箭头*），并非存储单元本身：

#align(center)[`r` $=$ $arrow.long$ #box(stroke: 0.5pt, inset: 4pt)[13] $arrow.l.long$ $=$ `s`]

我们可以通过给 `s` 赋新值

```
s := 82;
▶ unit : Unit
```

再经由 `r` 读出该值来验证这一点：

```
!r;
▶ 82 : Nat
```

我们称引用 `r` 和 `s` 是同一单元的*别名*。

*13.1.1　习题〔★〕*　画出类似的图，展示表达式 `a = {ref 0, ref 0}` 和 `b = (λx:Ref Nat. {x,x}) (ref 0)` 的求值效果。□

=== 共享状态

别名的可能性会让带引用的程序相当难以推理。例如，表达式 `(r:=1; r:=!s)` 先向 `r` 写入 1，随即用 `s` 的当前值将其覆盖；其效果与单独赋值 `r:=!s` 完全相同——*除非*该表达式出现在 `r` 和 `s` 互为同一单元别名的语境中。

当然，别名也是引用如此有用的重要原因。特别地，它使我们得以在程序的不同部分之间建立“隐式通信通道”——即共享状态。例如，设想我们定义一个引用单元和两个操纵其内容的函数：

```
c = ref 0;
▶ c : Ref Nat
incc = λx:Unit. (c := succ (!c); !c);
▶ incc : Unit → Nat
decc = λx:Unit. (c := pred (!c); !c);
▶ decc : Unit → Nat
```

调用 `incc`

```
incc unit;
▶ 1 : Nat
```

会改变 `c` 的内容，而这一变化可通过调用 `decc` 观察到：

```
decc unit;
▶ 0 : Nat
```

若将 `incc` 和 `decc` 一起封装进记录

```
o = {i = incc, d = decc};
▶ o : {i:Unit→Nat, d:Unit→Nat}
```

就可以将整个结构作为一个整体四处传递，并借助其分量对 `c` 中的共享状态执行递增与递减操作。实际上，我们已经构造出一种简单的对象。第 18 章将详细展开这一思路。

=== 指向复合类型的引用

引用单元不必只存放数：上述原语允许我们为任意类型的值（包括函数）创建引用。例如，借助指向函数的引用，可以如下给出数值数组的一种实现（尽管效率不高）。记类型 `Ref (Nat→Nat)` 为 `NatArray`。

```
NatArray = Ref (Nat→Nat);
```

要构造新数组，我们分配一个引用单元，填入一个对任意下标都返回 0 的函数。

```
newarray = λ_:Unit. ref (λn:Nat.0);
▶ newarray : Unit → NatArray
```

查询数组元素时，只需将该函数应用于所需下标。

```
lookup = λa:NatArray. λn:Nat. (!a) n;
▶ lookup : NatArray → Nat → Nat
```

这一编码中最有趣的是 `update` 函数。它接受一个数组、一个下标和待存入该下标的新值，其做法是构造一个新函数（并存入引用单元）：每当被查询的正是这个下标时，新函数返回传给 `update` 的新值；对于其他所有下标，则将查询转交给原先保存在引用中的函数。

```
update = λa:NatArray. λm:Nat. λv:Nat.
           let oldf = !a in
           a := (λn:Nat. if equal m n then v else oldf n);
▶ update : NatArray → Nat → Nat → Unit
```

*13.1.2　习题〔★★〕*　若用下面这种更紧凑的写法定义 `update`，它的行为还会相同吗？

```
update = λa:NatArray. λm:Nat. λv:Nat.
           a := (λn:Nat. if equal m n then v else (!a) n);
```
□

若被引用的值本身又包含其他引用，这类引用同样大有用处，可用于定义可变列表和可变树等数据结构。（这类结构通常还涉及第 20 章将介绍的递归类型。）

=== 垃圾回收

在着手形式化引用之前，还有最后一个问题值得一提，即存储释放。我们没有提供用于在引用单元不再需要时释放它的原语；相反，与 ML、Java 等许多现代语言一样，我们依靠运行时系统执行*垃圾回收*，收集并复用程序再也无法到达的单元。这不仅是语言设计品味的问题：一旦引入显式释放操作，类型安全就极难保证。原因正是人们熟知的*悬空引用*问题：先分配一个存数的单元，把指向它的引用存入某个数据结构，使用一段时间后将其释放，再分配一个存布尔值的新单元，此时就有可能复用了同一块存储。于是同一存储单元便可能拥有两个名字——一个类型为 `Ref Nat`，另一个类型为 `Ref Bool`。

*13.1.3　习题〔★★〕*　说明这种情况如何导致类型安全遭到破坏。□

== 13.2　定型 <tapl-13-2>

由上述行为，可以直接得出 `ref`、`:=` 和 `!` 的定型规则。

$ frac(Gamma tack.r t_1 : T_1, Gamma tack.r "ref" space t_1 : "Ref" space T_1) quad ("T-Ref") $
$ frac(Gamma tack.r t_1 : "Ref" space T_1, Gamma tack.r !t_1 : T_1) quad ("T-Deref") $
$ frac(Gamma tack.r t_1 : "Ref" space T_1 quad Gamma tack.r t_2 : T_1, Gamma tack.r t_1 := t_2 : "Unit") quad ("T-Assign") $

== 13.3　求值 <tapl-13-3>

考虑如何形式化引用的操作行为时，事情就微妙起来了。不妨先问一句：“`Ref` $T$ 类型的*值*应该是什么？”这里必须顾及一个关键事实：对 `ref` 算子求值应当实际*做*一件事——即分配一块存储——而该操作的结果则应当是指向这块存储的引用。

那么，引用究竟是什么？

在大多数程序设计语言的实现中，运行时存储本质上就是一个巨大的字节数组。运行时系统记录数组的哪些部分当前正在使用；每当需要分配新的引用单元时，便从存储的空闲区域中划出足够大的一段（整型单元占 4 字节，存放 `Float` 的单元占 8 字节，等等），将其标记为已用，并返回这段新分配区域的起始下标（通常是 32 位或 64 位整数）。这些下标就是引用。

就本章的目的而言，不必如此具体。我们可以把存储看作由*值*而非字节构成的数组，从而抽象掉不同值的运行时表示所占大小的差异。进一步地，还可以抽象掉引用（即数组下标）本身是数这一事实：我们取某个未解释的*存储位置*集合 $cal(L)$ 的元素作为引用，而把存储简单地看作从位置 $l$ 到值的偏函数，并用元变量 $mu$ 遍历存储。如此一来，引用就是一个位置——即存储的抽象下标。下文将用*位置*一词代替*引用*或*指针*，以突出这种抽象性质。#footnote[以这种抽象方式处理位置，使我们无法对 C 等低级语言中的*指针算术*建模。这一限制是有意为之的。指针算术偶尔非常有用（特别是在实现垃圾回收器等运行时系统的底层组件时），但大多数类型系统都无法追踪它：知道存储中的位置 $n$ 存放着 `Float`，并不能提供关于位置 $n + 4$ 类型的任何有用信息。在 C 语言中，指针算术正是破坏类型安全的臭名昭著的根源。]

接下来，需要扩展操作语义，将存储纳入考虑。由于表达式的求值结果通常取决于求值时存储的内容，求值规则不仅要以项为参数，还须以存储为参数。又因为对项求值可能对存储产生副作用，进而影响后续其他项的求值，求值规则还须返回新存储。因此，单步求值关系的形式由 $t arrow.long t'$ 变为 $t bar.v mu arrow.long t' bar.v mu'$，其中 $mu$ 和 $mu'$ 分别是存储的初态与终态。我们实际上丰富了抽象机的概念，使机器状态不再仅仅是程序计数器（用项表示），而是程序计数器加上存储的当前内容。

为落实这一改动，首先将存储加入已有的全部求值规则：

$ (lambda x : T_11 . t_12) space v_2 bar.v mu arrow.long [x arrow.bar v_2]t_12 bar.v mu quad ("E-AppAbs") $
$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 space t_2 bar.v mu arrow.long t'_1 space t_2 bar.v mu') quad ("E-App1") $
$ frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 space t_2 bar.v mu arrow.long v_1 space t'_2 bar.v mu') quad ("E-App2") $

注意，第一条规则原样返回存储 $mu$：函数应用本身并无副作用。另两条规则只是将副作用从前提传递到结论。

其次，我们对项的语法稍作扩充。对 `ref` 表达式求值会得到一个新位置，因此必须把位置纳入能够作为求值结果的集合——即值的集合：

#grammar(
  ($v$, [值：], (
    ($lambda x : T . t$, [抽象值]),
    ($"unit"$, [单位值]),
    ($l$, [存储位置]),
  )),
)

因为所有值也都是项，所以项的集合也应包含位置。

#grammar(
  ($t$, [项：], (
    ($x$, [变量]),
    ($lambda x : T . t$, [抽象]),
    ($t thin t$, [应用]),
    ($"unit"$, [常量 `unit`]),
    ($"ref" t$, [创建引用]),
    ($!t$, [解引用]),
    ($t := t$, [赋值]),
    ($l$, [存储位置]),
  )),
)

当然，这样扩充项的语法，并不意味着我们打算让程序员写出显式包含具体位置的项：这类项只会作为求值的中间结果出现。实际上，本章的项语言应看作对一种中间语言的形式化，其中部分特性并不直接向程序员开放。

借助这一扩充后的语法，便可以为操纵位置与存储的新构造给出求值规则。首先，要对解引用表达式 $!t_1$ 求值，须先归约 $t_1$ 直到它成为值：

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', !t_1 bar.v mu arrow.long !t'_1 bar.v mu') quad ("E-Deref") $

一旦 $t_1$ 归约完毕，我们就应得到形如 $!l$ 的表达式，其中 $l$ 为某个位置。任何试图对其他种类的值（如函数或 `unit`）解引用的项都是错误的；遇到这种情况，求值规则会直接卡住。§13.5 的类型安全性质向我们保证，良类型项绝不会发生这类错误行为。

$ frac(mu(l) = v, !l bar.v mu arrow.long v bar.v mu) quad ("E-DerefLoc") $

其次，要对赋值表达式 $t_1 := t_2$ 求值，须先求值 $t_1$ 直到它成为值（即一个位置），

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 := t_2 bar.v mu arrow.long t'_1 := t_2 bar.v mu') quad ("E-Assign1") $

再求值 $t_2$ 直到它成为值（可以是任意种类）：

$ frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 := t_2 bar.v mu arrow.long v_1 := t'_2 bar.v mu') quad ("E-Assign2") $

待 $t_1$ 和 $t_2$ 都求值完毕，便得到形如 $l := v_2$ 的表达式；我们通过更新存储来执行它，使位置 $l$ 存放 $v_2$：

$ l := v_2 bar.v mu arrow.long "unit" bar.v [l arrow.bar v_2]mu quad ("E-Assign") $

（这里的记号 $[l arrow.bar v_2]mu$ 表示“将 $l$ 映到 $v_2$、并将其余所有位置都映到与 $mu$ 相同之值的存储”。注意，这一求值步产生的项仅仅是 `unit`；真正有意思的结果是更新后的存储。）

最后，要对形如 `ref` $t_1$ 的表达式求值，先对 $t_1$ 求值直到它成为值：

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', "ref" space t_1 bar.v mu arrow.long "ref" space t'_1 bar.v mu') quad ("E-Ref") $

随后，为对 `ref` 本身求值，我们选取一个新位置 $l$（即尚不在 $mu$ 的定义域中的位置），并返回一个以新绑定 $l arrow.bar v_1$ 扩展 $mu$ 而得的新存储。

$ frac(l in.not op("dom")(mu), "ref" space v_1 bar.v mu arrow.long l bar.v (mu, l arrow.bar v_1)) quad ("E-RefV") $

这一步产生的项就是新分配位置的名字 $l$。

注意，这些求值规则并不执行任何形式的垃圾回收：随着求值的推进，我们索性任由存储无限增长。这不影响求值结果的正确性（毕竟，“垃圾”的定义正是存储中再也无法到达、因而在后续求值中不再起任何作用的部分），却意味着对这一求值器的朴素实现有时会耗尽内存，而在同样情形下，设计更精良的求值器能够复用内容已成垃圾的位置，从而继续运行。

*13.3.1　习题〔★★★〕*　可以怎样细化求值规则来对垃圾回收建模？为论证这项细化的正确性，随之需要证明什么定理？□

== 13.4　存储定型 <tapl-13-4>

为了容纳引用，我们已经扩展了语法和求值规则；剩下的工作便是为新构造写出定型规则——当然，还要检验它们的可靠性。核心问题自然是：“位置的类型是什么？”

求值一个包含具体位置的项时，结果的类型依赖于初始存储的内容。例如，在存储 $(l_1 arrow.bar "unit", l_2 arrow.bar "unit")$ 中求值 $!l_2$，结果是 `unit`；若在存储 $(l_1 arrow.bar "unit", l_2 arrow.bar lambda x : "Unit" . x)$ 中求值同一项，结果则是 `λx:Unit.x`。对于前一个存储，位置 $l_2$ 中存放的值具有类型 `Unit`；对于后一个存储，它具有类型 `Unit→Unit`。这一观察立刻引导我们对位置的定型规则作出如下初步尝试：

$ frac(Gamma tack.r mu(l) : T_1, Gamma tack.r l : "Ref" space T_1) $

也就是说，要确定位置 $l$ 的类型，我们在存储中查出 $l$ 的当前内容，算出该内容的类型 $T_1$，位置的类型随之便是 `Ref` $T_1$。

沿着这一思路，还需再推进一步才能使整个系统保持一致。项的类型一旦依赖于存储，定型关系实际上便从三元关系（上下文、项和类型之间）变成了四元关系（上下文、*存储*、项和类型之间）。直观而言，存储也是计算项类型时所处环境的一部分，因此将它写在转门符号的左边，记作 $Gamma bar.v mu tack.r t : T$。此时引用的定型规则形如

$ frac(Gamma bar.v mu tack.r mu(l) : T_1, Gamma bar.v mu tack.r l : "Ref" space T_1) $

系统中的其余定型规则也都类似地加上存储；这些规则无需对存储作任何特别处理，只需将其从前提传递到结论即可。

不过，这条规则存在两个问题。首先，类型检查的效率相当低：要计算位置 $l$ 的类型，就得计算 $l$ 当前内容 $v$ 的类型。如果 $l$ 在项 $t$ 中出现多次，在为 $t$ 构造定型推导的过程中，我们就会反复计算 $v$ 的类型。更糟的是，若 $v$ 本身还包含位置，则每当这些位置出现时，我们又得重新计算*它们*的类型。例如，若存储包含

```
(l₁ ↦ λx:Nat. 999,
 l₂ ↦ λx:Nat. (!l₁) x,
 l₃ ↦ λx:Nat. (!l₂) x,
 l₄ ↦ λx:Nat. (!l₃) x,
 l₅ ↦ λx:Nat. (!l₄) x)
```

那么计算 $l_5$ 的类型就会牵涉到计算 $l_4$、$l_3$、$l_2$ 和 $l_1$ 的类型。

其次，若存储中含有*环*，这条拟议的位置定型规则甚至可能什么也推导不出来。例如，相对于如下存储，位置 $l_2$ 不存在有限的定型推导：

```
(l₁ ↦ λx:Nat. (!l₂) x,
 l₂ ↦ λx:Nat. (!l₁) x)
```

因为求 $l_2$ 的类型需要先求 $l_1$ 的类型，而这反过来又涉及 $l_2$，如此循环往复。循环引用结构在实践中确实会出现（例如可用于构造双向链表），我们自然希望类型系统能够处理它们。

*13.4.1　习题〔★〕*　能否找到一个项，使其求值恰好创建出上述循环存储？□

这两个问题源于同一个事实：拟议的位置定型规则要求我们在项中每提到一个位置，都重新计算它的类型。直观而言，这应当毫无必要。毕竟，初次创建位置时，我们就知道存入其中的初值的类型；而且，尽管日后可能会向该位置存入其他值，这些值始终与初值同型。换言之，对存储中的每个位置，我们心中始终有一个唯一确定的类型，它在分配该位置时便已固定。把这些预期类型汇集起来，就得到一个*存储定型*——从位置到类型的有限函数。我们用元变量 $Sigma$ 遍历这类函数。

假设*给定*存储定型 $Sigma$，它描述某项 $t$ 将要在其中求值的存储 $mu$。于是我们可以用 $Sigma$ 计算 $t$ 的结果类型，而根本不必直接查看 $mu$。例如，若 $Sigma$ 为 $(l_1 arrow.bar "Unit", l_2 arrow.bar "Unit" arrow "Unit")$，便可立即推出 $!l_2$ 具有类型 `Unit→Unit`。更一般地，我们可以借助存储定型将位置的定型规则改写如下：

$ frac(Sigma(l) = T_1, Gamma bar.v Sigma tack.r l : "Ref" space T_1) quad ("T-Loc") $

定型关系依然是四元关系，只不过其参数换成了存储*定型*，而非具体的存储。其余定型规则也类似地添上存储定型。

当然，只有当求值时实际使用的具体存储确实符合类型检查所假定的存储定型时，这些定型规则才能准确预言求值的结果。这一前提与此前所见各演算中自由变量的情形完全平行：代换引理（9.3.8）保证，若 $Gamma tack.r t : T$，便可用 $Gamma$ 中所列类型的值代换 $t$ 中的自由变量，得到类型为 $T$ 的闭项；再据类型保持性定理（9.3.9），只要该闭项求值有最终结果，其结果的类型便是 $T$。§13.5 将展示如何对存储与存储定型形式化类似的直觉。

最后请注意，对程序员实际编写的项做类型检查时，我们并不需要煞费苦心地猜测该用哪一个存储定型。如前所述，具体的位置常量只出现在作为求值中间结果的项中，并不属于程序员书写代码所用的语言。因此，只需相对于*空的*存储定型检查程序员的项即可。随着求值推进、新位置不断创建，只要查看存入新分配单元的初值类型，我们总能看出应当如何扩展存储定型；这一直觉在下文的类型保持性定理（13.5.3）的表述中得到形式化。

处理完位置之后，其他新语法形式的定型规则就很直接了。创建指向类型为 $T_1$ 的值的引用时，引用本身的类型为 `Ref` $T_1$。

$ frac(Gamma bar.v Sigma tack.r t_1 : T_1, Gamma bar.v Sigma tack.r "ref" space t_1 : "Ref" space T_1) quad ("T-Ref") $

注意，这里无需扩展存储定型：新位置的*名字*要到运行时才能确定，而 $Sigma$ 只记录已分配存储单元与其类型之间的关联。

反过来，若 $t_1$ 求值为类型为 `Ref` $T_11$ 的位置，则对 $t_1$ 解引用必然得到类型为 $T_11$ 的值。

$ frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11, Gamma bar.v Sigma tack.r !t_1 : T_11) quad ("T-Deref") $

最后，若 $t_1$ 指代一个类型为 `Ref` $T_11$ 的单元，那么只要 $t_2$ 的类型也是 $T_11$，就可以将 $t_2$ 的值存入该单元：

$ frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11 quad Gamma bar.v Sigma tack.r t_2 : T_11, Gamma bar.v Sigma tack.r t_1 := t_2 : "Unit") quad ("T-Assign") $

图 13-1 汇总了带引用的简单类型 λ 演算的定型规则（同时列出语法与求值规则以便查阅）。

#rule-figure("13-1", [引用], [$-> "Unit"$ #added[$"Ref"$]], basis: [扩展带 `Unit` 的 $lambda_arrow$（图 9-1 和图 11-2）], breakable: true)[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]), ($"unit"$, [常量 unit]),
    (added($"ref" t$), added[创建引用]), (added($!t$), added[解引用]), (added($t := t$), added[赋值]), (added($l$), added[存储位置]))),
  ($v$, [值：], (($lambda x : T . t$, [抽象值]), ($"unit"$, [常量 unit]), (added($l$), added[存储位置]))),
  ($T$, [类型：], (($T -> T$, [函数类型]), ($"Unit"$, [单位类型]), (added($"Ref" T$), added[引用单元类型]))),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]))),
  (added($mu$), added[存储：], ((added($emptyset$), added[空存储]), (added($mu, l arrow.bar v$), added[位置绑定]))),
  (added($Sigma$), added[存储定型：], ((added($emptyset$), added[空存储定型]), (added($Sigma, l : T$), added[位置定型]))),
)

#section[求值][$t bar.v mu arrow.long t' bar.v mu'$]

$ frac(t_1 #added[$bar.v mu$] arrow.long t'_1 #added[$bar.v mu'$], t_1 space t_2 #added[$bar.v mu$] arrow.long t'_1 space t_2 #added[$bar.v mu'$]) quad ("E-App1") $
$ frac(t_2 #added[$bar.v mu$] arrow.long t'_2 #added[$bar.v mu'$], v_1 space t_2 #added[$bar.v mu$] arrow.long v_1 space t'_2 #added[$bar.v mu'$]) quad ("E-App2") $
$ (lambda x : T_11 . t_12) space v_2 #added[$bar.v mu$] arrow.long [x arrow.bar v_2]t_12 #added[$bar.v mu$] quad ("E-AppAbs") $
$ #added[$display(frac(l in.not op("dom")(mu), "ref" space v_1 bar.v mu arrow.long l bar.v (mu, l arrow.bar v_1)))$] quad ("E-RefV") $
$ #added[$display(frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', "ref" space t_1 bar.v mu arrow.long "ref" space t'_1 bar.v mu'))$] quad ("E-Ref") $
$ #added[$display(frac(mu(l) = v, !l bar.v mu arrow.long v bar.v mu))$] quad ("E-DerefLoc") $
$ #added[$display(frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', !t_1 bar.v mu arrow.long !t'_1 bar.v mu'))$] quad ("E-Deref") $
$ #added[$l := v_2 bar.v mu arrow.long "unit" bar.v [l arrow.bar v_2]mu$] quad ("E-Assign") $
$ #added[$display(frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 := t_2 bar.v mu arrow.long t'_1 := t_2 bar.v mu'))$] quad ("E-Assign1") $
$ #added[$display(frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 := t_2 bar.v mu arrow.long v_1 := t'_2 bar.v mu'))$] quad ("E-Assign2") $

#section[定型][$Gamma$ #added[$bar.v Sigma$] $tack.r t : T$]

$ frac(x : T in Gamma, Gamma #added[$bar.v Sigma$] tack.r x : T) quad ("T-Var") $
$ frac(Gamma"," x : T_1 #added[$bar.v Sigma$] tack.r t_2 : T_2, Gamma #added[$bar.v Sigma$] tack.r lambda x : T_1.t_2 : T_1 arrow T_2) quad ("T-Abs") $
$ frac(Gamma #added[$bar.v Sigma$] tack.r t_1 : T_11 arrow T_12 quad Gamma #added[$bar.v Sigma$] tack.r t_2 : T_11, Gamma #added[$bar.v Sigma$] tack.r t_1 space t_2 : T_12) quad ("T-App") $
$ Gamma #added[$bar.v Sigma$] tack.r "unit" : "Unit" quad ("T-Unit") $
$ #added[$display(frac(Sigma(l) = T_1, Gamma bar.v Sigma tack.r l : "Ref" space T_1))$] quad ("T-Loc") $
$ #added[$display(frac(Gamma bar.v Sigma tack.r t_1 : T_1, Gamma bar.v Sigma tack.r "ref" space t_1 : "Ref" space T_1))$] quad ("T-Ref") $
$ #added[$display(frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11, Gamma bar.v Sigma tack.r !t_1 : T_11))$] quad ("T-Deref") $
$ #added[$display(frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11 quad Gamma bar.v Sigma tack.r t_2 : T_11, Gamma bar.v Sigma tack.r t_1 := t_2 : "Unit"))$] quad ("T-Assign") $
]

== 13.5　安全性 <tapl-13-5>

本章最后的工作，是检验标准的类型安全性质在带引用的演算中依然成立。进展性定理（“良类型项不会卡住”）的表述与证明几乎与先前相同（参见 13.5.7），只需在证明中为新构造补上若干直接的情形即可。保持性定理要更有意思一些，我们先来看它。

既然我们既扩展了求值关系（增添了初始存储和最终存储），又扩展了定型关系（增添了存储定型），保持性的表述也必须纳入这些参数。不过，光加上存储和存储定型，却对二者之间的关系只字不提，显然行不通：

#quote(block: true)[若 $Gamma bar.v Sigma tack.r t : T$ 且 $t bar.v mu arrow.long t' bar.v mu'$，则 $Gamma bar.v Sigma tack.r t' : T$。（错！）]

倘若类型检查所依据的是关于存储中各值类型的一组假设，而实际求值所用的存储却违背这些假设，后果必将是灾难性的。下面的要求刻画了我们所需的约束。

*13.5.1　定义*　若 $op("dom")(mu) = op("dom")(Sigma)$ 且对每个 $l in op("dom")(mu)$ 均有 $Gamma bar.v Sigma tack.r mu(l) : Sigma(l)$，就称存储 $mu$ 相对于定型上下文 $Gamma$ 和存储定型 $Sigma$ 是*良类型的*，记作 $Gamma bar.v Sigma tack.r mu$。□

直观地说，若存储中的每个值都具有存储定型 $Sigma$ 所预言的类型，则存储 $mu$ 与 $Sigma$ 一致。

*13.5.2　习题〔★★〕*　能否找到一个上下文 $Gamma$、一个存储 $mu$ 以及两个不同的存储定型 $Sigma_1$ 和 $Sigma_2$，使得 $Gamma bar.v Sigma_1 tack.r mu$ 和 $Gamma bar.v Sigma_2 tack.r mu$ 同时成立？□

现在可以表述一个更接近所需保持性性质的命题：

#quote(block: true)[若 $Gamma bar.v Sigma tack.r t : T$、$t bar.v mu arrow.long t' bar.v mu'$ 且 $Gamma bar.v Sigma tack.r mu$，则 $Gamma bar.v Sigma tack.r t' : T$。（没那么错了。）]

除了分配规则 E-RefV 之外，这一命题适用于所有求值规则。问题在于，这条规则会产生一个定义域大于初始存储的新存储，从而使上述结论失效：若 $mu'$ 包含对新位置 $l$ 的绑定，则 $l$ 不可能在 $Sigma$ 的定义域中，于是（必然提及 $l$ 的）$t'$ 也就不可能在 $Sigma$ 下可定型。

显然，既然存储的规模在求值过程中可能增大，我们也必须允许存储定型随之增大。由此便得到类型保持性的最终（也是正确的）表述：

*13.5.3　定理〔保持性〕*　若 $Gamma bar.v Sigma tack.r t : T$、$Gamma bar.v Sigma tack.r mu$ 且 $t bar.v mu arrow.long t' bar.v mu'$，则存在 $Sigma' supset.eq Sigma$ 使得 $Gamma bar.v Sigma' tack.r t' : T$ 且 $Gamma bar.v Sigma' tack.r mu'$。□

注意，保持性定理仅断言存在*某个*存储定型 $Sigma' supset.eq Sigma$（即它在所有旧位置上的类型都与 $Sigma$ 一致），使新项 $t'$ 相对于 $Sigma'$ 良类型，并没有准确指明 $Sigma'$ 究竟是什么。当然，直观上很清楚，$Sigma'$ 要么就是 $Sigma$，要么恰好是 $(Sigma, l arrow.bar T_1)$，其中 $l$ 是新分配的位置（$mu'$ 定义域中的新元素），$T_1$ 是扩展存储 $(mu, l arrow.bar v_1)$ 中绑定到 $l$ 的初值的类型。但把这一点明写出来只会让定理的表述更复杂，却并不增加它的实用价值：上面这个较弱的版本已经具备恰当的形式（因为它的结论蕴含其自身的前提），足以反复运用，从而推出任意求值步骤*序列*都保持良类型性。再结合进展性，就得到通常的保证——“良类型程序不会出错”。

要证明保持性，还需几条技术性引理。第一条是对标准代换引理（9.3.8）的直接扩展。

*13.5.4　引理〔代换〕*　若 $Gamma, x : S bar.v Sigma tack.r t : T$ 且 $Gamma bar.v Sigma tack.r s : S$，则 $Gamma bar.v Sigma tack.r [x arrow.bar s]t : T$。□

*证明*　同引理 9.3.8。□

下一条说明，用类型恰当的新值替换存储中某单元的内容，不会改变存储的整体类型。

*13.5.5　引理*　若 $Gamma bar.v Sigma tack.r mu$、$Sigma(l) = T$ 且 $Gamma bar.v Sigma tack.r v : T$，则 $Gamma bar.v Sigma tack.r [l arrow.bar v]mu$。□

*证明*　由 $Gamma bar.v Sigma tack.r mu$ 的定义即得。□

最后，还需要一条关于存储定型的弱化引理：若用新位置扩展存储定型，扩展后的存储定型仍能为原先所有可定型的项指派相同的类型。#footnote[译注：原书说的是“关于存储的弱化引理”和“用新位置扩展存储”；而下面的引理 13.5.6 讲的是存储定型 $Sigma$，故译文按引理改写。]

*13.5.6　引理*　若 $Gamma bar.v Sigma tack.r t : T$ 且 $Sigma' supset.eq Sigma$，则 $Gamma bar.v Sigma' tack.r t : T$。□

*证明*　易于归纳证得。□

现在可以证明主要的保持性定理了。

*13.5.3 的证明*　对求值推导直接作归纳，运用上述引理与定型规则的反演性质（9.3.1 的直接扩展）即可。□

进展性定理（9.3.5）的表述也必须扩展，以容纳存储和存储定型：

*13.5.7　定理〔进展性〕*　设 $t$ 是良类型闭项（即存在 $T$ 和 $Sigma$ 使得 $emptyset bar.v Sigma tack.r t : T$）。则 $t$ 要么是值，要么对任意满足 $emptyset bar.v Sigma tack.r mu$ 的存储 $mu$，都存在项 $t'$ 和存储 $mu'$ 使得 $t bar.v mu arrow.long t' bar.v mu'$。□

*证明*　仿照 9.3.5 的模式，对定型推导直接作归纳。（典范形式引理 9.3.4 需增加两种情形，说明类型为 `Ref` $T$ 的值全是位置，类型为 `Unit` 的值全是 `unit`。）□

*13.5.8　习题〔推荐，★★★〕*　本章演算的求值关系对所有良类型项都可正规化吗？若是，请证明；若否，请在当前演算（加上数和布尔值）中写出一个良类型的阶乘函数。□

== 13.6　注记 <tapl-13-6>

本章的表述改编自 Harper（1994，1996）的处理方式。Wright 和 Felleisen（1994）给出了风格相近的阐述。

将引用（或其他计算效应）与 ML 风格的多态类型推断结合起来，会引发若干相当微妙的问题（参见 §22.7），研究文献对此已有大量探讨。参见 Tofte（1990）、Hoang 等（1993）、Jouvelot 和 Gifford（1991）、Talpin 和 Jouvelot（1992）、Leroy 和 Weis（1991）、Wright（1992）、Harper（1994，1996）及其中所引文献。

静态预测可能出现的别名，是编译器实现（在该领域称为*别名分析*）与程序设计语言理论中由来已久的难题。Reynolds（1978，1989）早期一项颇具影响的探索提出了 *syntactic control of interference* 这一术语。这些思想近年来再度焕发活力——参见 O’Hearn 等（1995）和 Smith 等（2000）。关于别名推理的更一般技术，可参阅 Reynolds（1981）、Ishtiaq 和 O’Hearn（2001）及其中所引其他文献。

关于垃圾回收的全面讨论见 Jones 和 Lins（1996）；更偏重语义的处理方式见 Morrisett 等（1995）。

#quote(block: true, attribution: [《哈姆雷特》第二幕第二场，第 101 行])[查明这结果的根由，\
毋宁说，查明这缺陷的根由，\
因为这有缺陷的结果必有根由。]

#quote(block: true, attribution: [佛家语])[指月之指，非月也。]
