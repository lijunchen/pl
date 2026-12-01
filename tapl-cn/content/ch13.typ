= 第 13 章　引用 <tapl-13>

至此我们考察了多种纯语言特性，包括函数抽象、自然数和布尔值等基类型，以及记录和变体等结构化类型。这些特性构成了绝大多数程序设计语言的骨架，无论是 Haskell 一类纯函数式语言，ML 一类“大体上是函数式”的语言，C 一类命令式语言，还是 Java 一类面向对象的语言。

多数实际的语言还包含各种非纯特性，迄今所用的简单语义框架不足以描述它们。在这些语言中，对项求值除了产生结果之外，还可以给可变变量（引用单元、数组、可变记录字段等）赋值，在文件、显示设备或网络连接上进行输入输出，通过异常、跳转或 continuation 实现非局部控制转移，参与进程间的同步和通信，等等。在程序设计语言文献中，这些“副作用”统称为计算效应（computational effects）。

本章研究如何在此前考察的演算中加入一种计算效应，即可变引用。#footnote[本章研究带有 Unit 和引用的简单类型 λ 演算（图 13-1）。相应的 OCaml 实现是 `fullref`。]主要的扩展是显式处理存储（亦称堆）。给出这项扩展的定义十分直接，最有趣的是需要怎样调整类型保持性定理（13.5.3）的表述。第 14 章将考察另一类效应，即异常与非局部控制转移。

== 13.1　引言 <tapl-13-1>

几乎每种程序设计语言#footnote[即便是 Haskell 这样的“纯函数式”语言，也可以通过单子等扩展做到这一点。]都提供某种赋值操作，用来改变一块已分配存储的内容。有些语言，尤其是 ML 及其近亲，将名字绑定机制与赋值机制分开。变量 `x` 的值可以是数 5，而变量 `y` 的值可以是指向某个可变单元的引用（或指针），该单元当前保存着 5。程序员能看到这个区别。我们可以把 `x` 加到另一个数上，却不能对它赋值。可以直接用 `y` 给它所指向的单元赋予新值（写成 `y:=84`），却不能直接把 `y` 当作加法的参数。要取得单元的当前内容，必须显式地解引用，写成 `!y`。在大多数其他语言中，特别是在包括 Java 在内的整个 C 语言家族中，每个变量名都指向一个可变单元，对变量解引用以取得其当前内容的操作是隐式的。#footnote[严格说来，C 的指针变量和 Java 的引用变量都可以取空值。若 $T$ 表示相应的非空值类型，就应把这样的变量看作指向 $op("Option")(T)$ 型存储单元的指针。单元中既可能是普通的 $T$ 型值，也可能是特殊值 `null`。]

形式化研究中，将这两种机制分开很有用。#footnote[从语言设计的角度看，这种区分也有充分的理由。使用可变单元须由程序员显式选择，这会鼓励采用以函数式为主、节制使用引用的编程风格。这样的程序通常明显更容易编写、维护和推理，尤其是在语言还具有并发等特性时。]本章将紧随 ML 的模型。要把这里的结论用到类 C 语言上，只须将这里分开处理的机制合起来，并将解引用等操作改为隐式。

=== 基本操作

引用有三种基本操作，即分配、解引用和赋值。分配引用时，使用 `ref` 算子，并给出新单元的初值。

```
r = ref 5;
▶ r : Ref Nat
```

类型检查器的回应表明，`r` 的值是一个引用，它所指的单元将始终存放一个数。用解引用算子 `!` 可以读出这个单元的当前值。

```
!r;
▶ 5 : Nat
```

要改变单元中保存的值，就用赋值算子。

```
r := 7;
▶ unit : Unit
```

赋值的结果是平凡值 `unit`，见 §11.2。再对 `r` 解引用，就看到了更新后的值。

```
!r;
▶ 7 : Nat
```

=== 副作用与顺序执行

赋值表达式以平凡值 `unit` 为结果，正好可以配合 §11.3 定义的顺序记法。要依次求值两个表达式并返回第二个的值，可以写成

```
(r:=succ(!r); !r);
▶ 8 : Nat
```

也可以使用等价但较繁琐的写法。

```
(λ_:Unit. !r) (r := succ(!r));
▶ 9 : Nat
```

将第一个表达式的类型限制为 `Unit`，使得只有在能够保证第一个值确实平凡时才可以丢弃它，从而帮助类型检查器发现一些低级错误。

注意，若第二个表达式也是赋值，整个序列的类型仍为 `Unit`，因此可以把它放到另一个分号的左边，组成更长的赋值序列。

```
(r:=succ(!r); r:=succ(!r); r:=succ(!r); r:=succ(!r); !r);
▶ 13 : Nat
```

=== 引用与别名

要区分 `r` 所绑定的引用和它所指向的存储单元。

#align(center)[`r` $=$ $arrow.long$ #box(stroke: 0.5pt, inset: 4pt)[13]]

若复制 `r`，例如将它的值绑定到另一个变量 `s`，

```
s = r;
▶ s : Ref Nat
```

复制的只是引用（图中的箭头），单元本身仍只有一个。

#align(center)[`r` $=$ $arrow.long$ #box(stroke: 0.5pt, inset: 4pt)[13] $arrow.l.long$ $=$ `s`]

可以验证这一点。先通过 `s` 赋予新值，

```
s := 82;
▶ unit : Unit
```

再通过 `r` 读出这个值。

```
!r;
▶ 82 : Nat
```

称引用 `r` 和 `s` 是同一单元的*别名*。

*13.1.1　习题［★］*　画出类似的图，展示表达式 `a = {ref 0, ref 0}` 和 `b = (λx:Ref Nat. {x,x}) (ref 0)` 的求值效果。

=== 共享状态

由于可能有别名，对带引用的程序做推理常常相当棘手。例如，表达式 `(r:=1; r:=!s)` 先向 `r` 指向的单元写入 1，随即读出 `s` 所指单元的当前值，覆盖刚写入的 1。它的效果与单独赋值 `r:=!s` 完全一样，除非表达式出现在一个 `r` 和 `s` 是同一单元别名的上下文中。

当然，引用之所以有用，很大程度上也在于允许别名。特别是，我们可以在程序的不同部分之间建立“隐式通信通道”，也就是共享状态。例如，定义一个引用单元，再定义两个操作其内容的函数。

```
c = ref 0;
▶ c : Ref Nat
incc = λx:Unit. (c := succ (!c); !c);
▶ incc : Unit → Nat
decc = λx:Unit. (c := pred (!c); !c);
▶ decc : Unit → Nat
```

调用 `incc`，

```
incc unit;
▶ 1 : Nat
```

会改变 `c` 的内容，而这个改变可以通过调用 `decc` 观察到。

```
decc unit;
▶ 0 : Nat
```

若将 `incc` 和 `decc` 一起封装进记录，

```
o = {i = incc, d = decc};
▶ o : {i:Unit→Nat, d:Unit→Nat}
```

就可以把整个结构作为一个整体传递，利用它的分量对 `c` 中的共享状态执行递增和递减操作。实际上，我们已经构造出了一种简单的对象。第 18 章将详细展开这一想法。

=== 指向复合类型的引用

引用单元里可以存放的不只有数。上述原语允许我们对包括函数在内的任何类型的值创建引用。例如，借助对函数的引用，可以如下实现数值数组，当然效率不高。用 `NatArray` 表示类型 `Ref (Nat→Nat)`。

```
NatArray = Ref (Nat→Nat);
```

构造一个新数组时，分配一个引用单元，并在其中写入一个对任何下标都返回 0 的函数。

```
newarray = λ_:Unit. ref (λn:Nat.0);
▶ newarray : Unit → NatArray
```

查询数组元素时，只须将函数应用于所需下标。

```
lookup = λa:NatArray. λn:Nat. (!a) n;
▶ lookup : NatArray → Nat → Nat
```

这一编码中有趣的是 `update` 函数。它接收一个数组、一个下标和要存到该下标处的新值，随后构造一个新函数并存入引用单元。若查询的正是刚更新的下标，新函数就返回传给 `update` 的值。遇到其他下标，它便交由更新前保存在单元里的函数处理。

```
update = λa:NatArray. λm:Nat. λv:Nat.
           let oldf = !a in
           a := (λn:Nat. if equal m n then v else oldf n);
▶ update : NatArray → Nat → Nat → Unit
```

*13.1.2　习题［★★］*　若用下面这种更紧凑的写法定义 `update`，它的行为还会相同吗？

```
update = λa:NatArray. λm:Nat. λv:Nat.
           a := (λn:Nat. if equal m n then v else (!a) n);
```

如果被引用的值本身又含有其他引用，这种引用也很有用，可用来定义可变列表和可变树等数据结构。（这种结构通常还涉及第 20 章将介绍的递归类型。）

=== 垃圾回收

在着手形式化之前，我们还应当谈一谈存储释放。我们没有提供在引用单元用完后将其释放的原语。和 ML、Java 等许多现代语言一样，我们依靠运行时系统执行垃圾回收，收集并重新利用程序已经无法到达的单元。这不仅仅是语言设计上的偏好。有了显式的释放操作，类型安全极难保证。原因就是人们熟知的悬空引用问题。分配一个存数的单元，将指向它的引用保存在某个数据结构中，使用一段时间后释放它，然后又分配一个存布尔值的新单元，这时两次分配就可能用到同一块存储。现在我们对同一存储单元可能有两个名字，一个具有类型 `Ref Nat`，另一个具有类型 `Ref Bool`。

*13.1.3　习题［★★］*　说明这样做如何导致类型安全遭到破坏。

== 13.2　定型 <tapl-13-2>

从 `ref`、`:=` 和 `!` 的上述行为可以直接得出它们的定型规则。

$ frac(Gamma tack.r t_1 : T_1, Gamma tack.r "ref" space t_1 : "Ref" space T_1) quad ("T-Ref") $
$ frac(Gamma tack.r t_1 : "Ref" space T_1, Gamma tack.r !t_1 : T_1) quad ("T-Deref") $
$ frac(Gamma tack.r t_1 : "Ref" space T_1 quad Gamma tack.r t_2 : T_1, Gamma tack.r t_1 := t_2 : "Unit") quad ("T-Assign") $

== 13.3　求值 <tapl-13-3>

当我们试图将引用的操作行为形式化时，会遇到更微妙的问题。可以先问问，“`Ref T` 类型的值应该是什么？”要紧的是，求值 `ref` 算子应该实际完成一件事，即分配一块存储，而操作的结果应当是对这块存储的引用。

那么，引用究竟是什么？

在大多数程序设计语言的实现里，运行时存储就像一个巨大的字节数组。运行时系统跟踪数组的哪些部分正在使用。要分配新的引用单元时，就在空闲区域中分配足够大的一段（整型单元占 4 字节，存放浮点数的单元占 8 字节，等等），标记为已用，并返回这块新区域的起始下标（通常是 32 位或 64 位整数）。这些下标就是引用。

这里用不着这样具体。我们可以把存储想成一个由值构成的数组，略去不同值的运行时表示所占空间的差异。我们还可以进一步抽象，略去引用（数组下标）本身是数这一细节。设有一个抽象的存储位置集合 $cal(L)$，取其元素作为引用，并简单地把存储看作从位置 $l$ 到值的偏函数。元变量 $mu$ 遍历存储。于是引用就是位置，即存储的抽象下标。下文采用“位置”一词代替“引用”或“指针”，以突出它的抽象性质。#footnote[这样抽象地处理位置，便无法模拟 C 等低级语言中的指针算术。这是有意为之。指针算术偶尔很有用（特别是在实现垃圾回收器等运行时系统的底层组件时），但多数类型系统都无法追踪它。知道存储中的位置 $n$ 含有浮点数，不能帮助我们确定位置 $n + 4$ 的类型。在 C 中，指针算术是破坏类型安全的一个臭名昭著的根源。]

接下来，需要扩展操作语义，把存储纳入考虑。由于表达式的求值结果通常依赖于求值时存储里的内容，求值规则除了项还须以存储为参数。又因为项的求值可能对存储产生副作用，影响以后其他项的求值，求值规则还须返回新存储。因此，单步求值关系由 $t arrow.long t'$ 变为 $t bar.v mu arrow.long t' bar.v mu'$，其中 $mu$ 和 $mu'$ 是存储的初态和终态。我们实际上扩充了抽象机的概念，使得机器状态包含程序计数器（用项表示）和存储的当前内容。

为落实这个改变，首先将存储加入已有的全部求值规则。

$ (lambda x : T_11 . t_12) space v_2 bar.v mu arrow.long [x arrow.bar v_2]t_12 bar.v mu quad ("E-AppAbs") $
$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 space t_2 bar.v mu arrow.long t'_1 space t_2 bar.v mu') quad ("E-App1") $
$ frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 space t_2 bar.v mu arrow.long v_1 space t'_2 bar.v mu') quad ("E-App2") $

第一条规则原样返回存储 $mu$，因为函数应用本身并无副作用。另两条规则只是将前提的副作用传递到结论中。

其次，还要扩充项的语法。对 `ref` 表达式求值得到一个新位置。既然位置可以是求值的结果，就要把它列入值的语法。

#table(columns: (auto, auto), stroke: none, align: (left, left),
  [$v ::= $], [值],
  [$lambda x : T . t$], [抽象值],
  [`unit`], [单位值],
  [$l$], [存储位置],
)

因为所有值也都是项，所以项的集合也应包含位置。

#let syntax-terms = table(columns: (auto, auto), stroke: none, align: left,
  [$t ::= $], [项], [$x$], [变量], [$lambda x : T . t$], [抽象],
  [$t space t$], [应用], [`unit`], [常量 unit], [`ref` $t$], [创建引用],
  [$!t$], [解引用], [$t := t$], [赋值], [$l$], [存储位置])
#syntax-terms

当然，扩充项的语法并不意味着程序员会写出显式包含具体位置的项。这样的项只会作为求值的中间结果出现。实际上，本章的项语言应看作一种中间语言的形式化，其中部分特性并不直接向程序员开放。

借助扩充后的语法，就能给出新构造操作位置与存储的求值规则。首先，要求值解引用表达式 $!t_1$，须先归约 $t_1$，直到它成为值。

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', !t_1 bar.v mu arrow.long !t'_1 bar.v mu') quad ("E-Deref") $

当 $t_1$ 归约完毕，得到的应是形如 $!l$ 的表达式，其中 $l$ 是某个位置。尝试对其他种类的值（如函数或 `unit`）解引用的项是错误的。在这种情况下，求值规则会卡住。§13.5 的类型安全性质保证良类型项绝不会这样出错。

$ frac(mu(l) = v, !l bar.v mu arrow.long v bar.v mu) quad ("E-DerefLoc") $

其次，要求值赋值表达式 $t_1 := t_2$，先求值 $t_1$ 直到得到一个值（即一个位置），

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 := t_2 bar.v mu arrow.long t'_1 := t_2 bar.v mu') quad ("E-Assign1") $

再求值 $t_2$ 直到得到一个值（可以是任何种类）。

$ frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 := t_2 bar.v mu arrow.long v_1 := t'_2 bar.v mu') quad ("E-Assign2") $

两者都求值完毕，就得到形如 $l := v_2$ 的表达式。执行它会更新存储，使位置 $l$ 的内容变为 $v_2$。

$ l := v_2 bar.v mu arrow.long "unit" bar.v [l arrow.bar v_2]mu quad ("E-Assign") $

记号 $[l arrow.bar v_2]mu$ 表示把 $l$ 映到 $v_2$、把其他位置都映到与 $mu$ 相同的值的存储。注意，这一步得到的项仅仅是 `unit`，值得关注的结果是更新后的存储。

最后，要求值形如 `ref` $t_1$ 的表达式，先对 $t_1$ 求值直到它成为值。

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', "ref" space t_1 bar.v mu arrow.long "ref" space t'_1 bar.v mu') quad ("E-Ref") $

再求值 `ref` 本身，选取一个新位置 $l$（即尚未包含在 $mu$ 的定义域中的位置），在 $mu$ 中增添绑定 $l arrow.bar v_1$，得到新存储。

$ frac(l in.not op("dom")(mu), "ref" space v_1 bar.v mu arrow.long l bar.v (mu, l arrow.bar v_1)) quad ("E-RefV") $

这一步得到的项是新分配位置的名字 $l$。

注意，这些求值规则没有执行任何垃圾回收。我们允许存储随着求值的进行而无限增长。这不会影响求值结果的正确性（毕竟，“垃圾”的定义正是再也无法到达、因而无法再对求值起作用的存储部分）。不过，朴素实现的求值器有时会耗尽内存，而设计更精良的求值器可以重新利用其内容已变成垃圾的位置，从而继续运行。

*13.3.1　习题［★★★］*　怎样细化求值规则来模拟垃圾回收？为论证这项改动是正确的，还需要证明什么定理？

== 13.4　store typing <tapl-13-4>

为了容纳引用，我们已经扩展了语法和求值规则。接下来要为新构造写出定型规则，并验证这些规则满足 soundness。核心问题自然是，“位置的类型是什么？”

求值一个包含具体位置的项时，结果的类型依赖于初始存储的内容。例如，在存储 $(l_1 arrow.bar "unit", l_2 arrow.bar "unit")$ 中求值 $!l_2$，结果是 `unit`。若在存储 $(l_1 arrow.bar "unit", l_2 arrow.bar lambda x : "Unit" . x)$ 中求值同一项，结果则是 `λx:Unit.x`。对于前一个存储，位置 $l_2$ 中的值具有类型 `Unit`，对于后一个，它具有类型 `Unit→Unit`。由此，自然可以先尝试写出如下位置定型规则。

$ frac(Gamma tack.r mu(l) : T_1, Gamma tack.r l : "Ref" space T_1) $

也就是说，若要求位置 $l$ 的类型，先在存储中查出 $l$ 的当前内容，再算出这个内容的类型 $T_1$，位置的类型随即为 `Ref` $T_1$。

从这里出发，还需再走一步才能使整个系统一致。项的类型一旦依赖于存储，typing relation 就从上下文、项、类型三者间的三元关系变成了上下文、存储、项、类型四者间的四元关系。直观地说，计算项的类型时，存储也是环境的一部分，因此将它写在转门符号的左边，记作 $Gamma bar.v mu tack.r t : T$。此时引用的定型规则变为

$ frac(Gamma bar.v mu tack.r mu(l) : T_1, Gamma bar.v mu tack.r l : "Ref" space T_1), $

系统中的其余规则也都相应地增添存储。它们只须将存储从前提传递到结论。

不过，这条规则有两个问题。首先，类型检查的效率很低。要计算位置 $l$ 的类型，就必须计算其当前内容 $v$ 的类型。如果 $l$ 在项 $t$ 中出现多次，在构造 $t$ 的定型推导时就会反复计算 $v$ 的类型。更糟的是，若 $v$ 本身包含位置，这些位置每次出现也都要重算类型。例如，假设存储的内容如下。

```
(l₁ ↦ λx:Nat. 999,
 l₂ ↦ λx:Nat. (!l₁) x,
 l₃ ↦ λx:Nat. (!l₂) x,
 l₄ ↦ λx:Nat. (!l₃) x,
 l₅ ↦ λx:Nat. (!l₄) x)
```

那么计算 $l_5$ 的类型涉及计算 $l_4, l_3, l_2, l_1$ 的类型。

其次，若存储含有环，拟议的位置定型规则甚至可能什么也推不出来。例如，相对于如下存储，位置 $l_2$ 没有有限的定型推导。

```
(l₁ ↦ λx:Nat. (!l₂) x,
 l₂ ↦ λx:Nat. (!l₁) x)
```

因为求 $l_2$ 的类型需要先求 $l_1$ 的类型，而这又涉及 $l_2$，如此循环。循环引用结构确实会在实践中出现（例如构造双向链表时），我们希望类型系统能够处理它们。

*13.4.1　习题［★］*　能否找到一个项，使其求值过程恰好创建出上述循环存储？

两个问题有同一个起因。按这条规则，项中每次提到一个位置，都要重算它的类型。直观而言，这应当是多余的。创建位置时，我们知道存入的初值的类型。此后尽管可能会向这个位置存入别的值，它们却总是与初值同型。换句话说，对于存储中的每个位置，我们心中都有一个唯一确定的类型，在分配该位置时就已固定。把这些预期的类型汇集起来，就得到一个 *store typing*，即从位置到类型的有限映射。用元变量 $Sigma$ 表示这样的映射。

假设给定 store typing $Sigma$，它描述某项 $t$ 所要在其中求值的存储 $mu$。我们就可以仅用 $Sigma$ 算出 $t$ 的结果类型，而不必直接查看 $mu$。例如，若 $Sigma$ 为 $(l_1 arrow.bar "Unit", l_2 arrow.bar "Unit" arrow "Unit")$，就能立即推断 $!l_2$ 的类型为 `Unit→Unit`。更一般地，可以用 store typing 重新表述位置的定型规则。

$ frac(Sigma(l) = T_1, Gamma bar.v Sigma tack.r l : "Ref" space T_1) quad ("T-Loc") $

typing relation 仍是四元关系，只是原来表示存储的参数现在改为 store typing。其余定型规则也要加上这一参数。

当然，只有求值时使用的具体存储确实符合类型检查时假定的 store typing，这些规则才能准确预言求值的结果。这一前提与此前各个演算中自由变量的情形完全对应。替换引理（9.3.8）保证，若 $Gamma tack.r t : T$，则可以用 $Gamma$ 中所列类型的值代替 $t$ 中的自由变量，从而得到类型为 $T$ 的闭项。根据类型保持性定理（9.3.9），该闭项只要能求出最终结果，其类型就是 $T$。§13.5 将说明如何对存储与 store typing 形式化类似的直观认识。

最后请注意，对程序员实际写下的项做类型检查时，无需费力猜测该使用哪一个 store typing。如前所述，具体的位置常量只会出现在求值的中间结果，而程序员编写程序的语言没有这些常量。因此，对程序员的项做类型检查时，store typing 取空即可。求值过程中每创建一个新位置，只要查看写入新单元的初值类型，总能看出应该怎样扩展 store typing。下面的类型保持性定理（13.5.3）把这一直观认识形式化。

处理了位置，其他新语法形式的定型规则就很直接了。创建指向类型为 $T_1$ 的值的引用时，引用本身的类型为 `Ref` $T_1$。

$ frac(Gamma bar.v Sigma tack.r t_1 : T_1, Gamma bar.v Sigma tack.r "ref" space t_1 : "Ref" space T_1) quad ("T-Ref") $

这条规则沿用原来的 store typing，因为新位置的名字要到运行时才能确定，而 $Sigma$ 只记录已经分配的单元及其类型之间的关联。

反过来，若 $t_1$ 求值为类型是 `Ref` $T_11$ 的位置，则对 $t_1$ 解引用一定得到一个类型为 $T_11$ 的值。

$ frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11, Gamma bar.v Sigma tack.r !t_1 : T_11) quad ("T-Deref") $

最后，若 $t_1$ 是类型为 `Ref` $T_11$ 的引用，只要 $t_2$ 的类型也是 $T_11$，就可以把 $t_2$ 求得的值存入它所指的单元。

$ frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11 quad Gamma bar.v Sigma tack.r t_2 : T_11, Gamma bar.v Sigma tack.r t_1 := t_2 : "Unit") quad ("T-Assign") $

图 13-1 汇总了带引用的简单类型 λ 演算的定型规则，并列出语法与求值规则以便查阅。

*图 13-1　引用*　扩展了带 Unit 的 $lambda_(arrow)$（图 9-1 和图 11-2）。

*语法*

#syntax-terms
#table(columns: (auto, auto), stroke: none, align: left,
  [$v ::= $], [值], [$lambda x : T.t$], [抽象值], [`unit`], [单位值], [$l$], [存储位置],
  [$T ::= $], [类型], [$T arrow T$], [函数类型], [`Unit`], [单位类型], [`Ref` $T$], [引用单元类型],
  [$Gamma ::= $], [上下文], [$emptyset$], [空上下文], [$Gamma, x : T$], [项变量绑定],
  [$mu ::= $], [存储], [$emptyset$], [空存储], [$mu, l = v$], [位置绑定],
  [$Sigma ::= $], [store typing], [$emptyset$], [空的 store typing], [$Sigma, l : T$], [给位置指定类型],
)

*求值*　$t bar.v mu arrow.long t' bar.v mu'$

$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 space t_2 bar.v mu arrow.long t'_1 space t_2 bar.v mu') quad ("E-App1") $
$ frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 space t_2 bar.v mu arrow.long v_1 space t'_2 bar.v mu') quad ("E-App2") $
$ (lambda x : T_11 . t_12) space v_2 bar.v mu arrow.long [x arrow.bar v_2]t_12 bar.v mu quad ("E-AppAbs") $
$ frac(l in.not op("dom")(mu), "ref" space v_1 bar.v mu arrow.long l bar.v (mu, l arrow.bar v_1)) quad ("E-RefV") $
$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', "ref" space t_1 bar.v mu arrow.long "ref" space t'_1 bar.v mu') quad ("E-Ref") $
$ frac(mu(l) = v, !l bar.v mu arrow.long v bar.v mu) quad ("E-DerefLoc") $
$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', !t_1 bar.v mu arrow.long !t'_1 bar.v mu') quad ("E-Deref") $
$ l := v_2 bar.v mu arrow.long "unit" bar.v [l arrow.bar v_2]mu quad ("E-Assign") $
$ frac(t_1 bar.v mu arrow.long t'_1 bar.v mu', t_1 := t_2 bar.v mu arrow.long t'_1 := t_2 bar.v mu') quad ("E-Assign1") $
$ frac(t_2 bar.v mu arrow.long t'_2 bar.v mu', v_1 := t_2 bar.v mu arrow.long v_1 := t'_2 bar.v mu') quad ("E-Assign2") $

*定型*　$Gamma bar.v Sigma tack.r t : T$

$ frac(x : T in Gamma, Gamma bar.v Sigma tack.r x : T) quad ("T-Var") $
$ frac(Gamma"," x : T_1 bar.v Sigma tack.r t_2 : T_2, Gamma bar.v Sigma tack.r lambda x : T_1.t_2 : T_1 arrow T_2) quad ("T-Abs") $
$ frac(Gamma bar.v Sigma tack.r t_1 : T_11 arrow T_12 quad Gamma bar.v Sigma tack.r t_2 : T_11, Gamma bar.v Sigma tack.r t_1 space t_2 : T_12) quad ("T-App") $
$ Gamma bar.v Sigma tack.r "unit":"Unit" quad ("T-Unit") $
$ frac(Sigma(l) = T_1, Gamma bar.v Sigma tack.r l : "Ref" space T_1) quad ("T-Loc") $
$ frac(Gamma bar.v Sigma tack.r t_1 : T_1, Gamma bar.v Sigma tack.r "ref" space t_1 : "Ref" space T_1) quad ("T-Ref") $
$ frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11, Gamma bar.v Sigma tack.r !t_1 : T_11) quad ("T-Deref") $
$ frac(Gamma bar.v Sigma tack.r t_1 : "Ref" space T_11 quad Gamma bar.v Sigma tack.r t_2 : T_11, Gamma bar.v Sigma tack.r t_1 := t_2 : "Unit") quad ("T-Assign") $

== 13.5　安全性 <tapl-13-5>

本章最后要检查，在带引用的演算中，标准的类型安全性质依然成立。进展性定理（“良类型项不会卡住”）的表述和证明几乎与原先相同（参见 13.5.7），只需在证明中增加几个处理新构造的简单情形。保持性定理更有意思，先来看它。

我们已经给求值关系增添了初始和最终存储，又给 typing relation 增添了 store typing，保持性的表述也必须加入这些参数。不过，光加上存储和 store typing，丝毫不提它们之间的关系，显然行不通。

#quote[若 $Gamma bar.v Sigma tack.r t : T$ 且 $t bar.v mu arrow.long t' bar.v mu'$，则 $Gamma bar.v Sigma tack.r t':T$。（错！）]

如果依据关于存储中各值类型的一组假设检查类型，求值时的存储却违反这些假设，后果将是灾难性的。我们需要的约束如下。

*13.5.1　定义*　若 $op("dom")(mu) = op("dom")(Sigma)$ 且对每个 $l in op("dom")(mu)$ 有 $Gamma bar.v Sigma tack.r mu(l) : Sigma(l)$，就称存储 $mu$ 相对于定型上下文 $Gamma$ 和 store typing $Sigma$ 是良类型的，记作 $Gamma bar.v Sigma tack.r mu$。

直观地说，若存储中每个位置上的值都具有 $Sigma$ 为该位置指定的类型，存储 $mu$ 就与 store typing $Sigma$ 一致。

*13.5.2　习题［★★］*　能否找到一个上下文 $Gamma$、一个存储 $mu$ 和两个不同的 store typing $Sigma_1, Sigma_2$，使得 $Gamma bar.v Sigma_1 tack.r mu$ 和 $Gamma bar.v Sigma_2 tack.r mu$ 都成立？

现在可以表述一个更接近所需保持性性质的命题。

#quote[若 $Gamma bar.v Sigma tack.r t : T$，$t bar.v mu arrow.long t' bar.v mu'$，且 $Gamma bar.v Sigma tack.r mu$，则 $Gamma bar.v Sigma tack.r t':T$。（接近了。）]

除了分配规则 E-RefV，这一命题适用于所有求值规则。问题在于，分配会产生一个定义域更大的存储，使上述结论失效。E-RefV 为新位置 $l$ 在 $mu'$ 中建立绑定，求值结果 $t'$ 就是 $l$。由于 $l$ 不在原 store typing $Sigma$ 的定义域中，无法用 $Sigma$ 为这个结果定型。

显然，既然存储的规模在求值时可能增大，store typing 也应获准增大。这样便得到类型保持性的最终表述。

*13.5.3　定理［保持性］*　若 $Gamma bar.v Sigma tack.r t : T$，$Gamma bar.v Sigma tack.r mu$，且 $t bar.v mu arrow.long t' bar.v mu'$，则存在 $Sigma' supset.eq Sigma$ 使得
$ Gamma bar.v Sigma' tack.r t':T quad "且" quad Gamma bar.v Sigma' tack.r mu'. $

注意，保持性定理仅断言存在某个 $Sigma' supset.eq Sigma$（即它在所有旧位置上都与 $Sigma$ 一致），使新项 $t'$ 相对于 $Sigma'$ 良类型，并没有准确给出 $Sigma'$ 的取值。当然，直观上很清楚，$Sigma'$ 要么就是 $Sigma$，要么恰好是 $(Sigma, l arrow.bar T_1)$，其中 $l$ 是新分配的位置（$mu'$ 的定义域中的新元素），$T_1$ 是扩展存储 $(mu, l arrow.bar v_1)$ 中绑定到 $l$ 的初值的类型。但把这一点明写出来会让定理更复杂，而无助于应用它。上面较弱的形式已经足以反复使用（因为它的结论蕴含下一次所需的假设），从而推出任何求值步骤序列都保持良类型性。再结合进展性，就得到通常的保证，即“良类型程序不会出错”。

要证保持性，还需几个技术性引理。第一条只需对标准替换引理（9.3.8）稍加扩展。

*13.5.4　引理［替换］*　若 $Gamma, x : S bar.v Sigma tack.r t : T$ 且 $Gamma bar.v Sigma tack.r s : S$，则 $Gamma bar.v Sigma tack.r [x arrow.bar s]t : T$。

*证明*　同引理 9.3.8。□

下一条说明，用类型恰当的新值替换存储中某单元的内容，得到的存储仍然符合原来的 store typing。

*13.5.5　引理*　若 $Gamma bar.v Sigma tack.r mu$，$Sigma(l) = T$，且 $Gamma bar.v Sigma tack.r v : T$，则 $Gamma bar.v Sigma tack.r [l arrow.bar v]mu$。

*证明*　由 $Gamma bar.v Sigma tack.r mu$ 的定义即得。□

最后需要一条关于存储的弱化引理。若扩充 store typing，为新位置指定类型，原先可定型的项仍具有原来的类型。

*13.5.6　引理*　若 $Gamma bar.v Sigma tack.r t : T$ 且 $Sigma' supset.eq Sigma$，则 $Gamma bar.v Sigma' tack.r t : T$。

*证明*　容易用归纳法证明。□

现在可以证明主要的保持性定理了。

*13.5.3 的证明*　对求值推导直接做归纳，使用上述引理和定型规则的反演性质（对 9.3.1 的直接扩展）。□

进展性定理（9.3.5）的表述也必须扩展，以容纳存储和 store typing。

*13.5.7　定理［进展性］*　设 $t$ 是良类型闭项（即对某些 $T$ 和 $Sigma$ 有 $emptyset bar.v Sigma tack.r t : T$）。则 $t$ 或者是值，或者对任意满足 $emptyset bar.v Sigma tack.r mu$ 的存储 $mu$，都存在项 $t'$ 和存储 $mu'$ 使得 $t bar.v mu arrow.long t' bar.v mu'$。

*证明*　仿照 9.3.5，对定型推导直接做归纳。（典范形式引理 9.3.4 需增加两个情形，说明 `Ref T` 类型的值全都是位置，以及 `Unit` 类型的值全都是 `unit`。）□

*13.5.8　习题［推荐，★★★］*　本章演算中的每个良类型项都可正规化吗？若是，请证明。若否，请在当前的演算中（再加上数和布尔值）写出一个良类型的阶乘函数。

== 13.6　文献说明 <tapl-13-6>

本章的表述改编自 Harper（1994，1996）。Wright 和 Felleisen（1994）采用了相近的叙述方式。

将引用（或其他计算效应）和 ML 风格的多态类型推断结合起来，会引出一些很微妙的问题（参见 §22.7），研究文献对此已有大量讨论。见 Tofte（1990）、Hoang 等（1993）、Jouvelot 和 Gifford（1991）、Talpin 和 Jouvelot（1992）、Leroy 和 Weis（1991）、Wright（1992）、Harper（1994，1996）以及这些文献所引的其他著作。

静态预测可能出现的别名，是编译器实现和程序设计语言理论中长期存在的问题。在编译领域，它被称为别名分析。Reynolds（1978，1989）早期颇具影响的一项尝试提出了 *syntactic control of interference* 这一术语。这些想法近来重新引起广泛关注，见 O’Hearn 等（1995）和 Smith 等（2000）。更一般的别名推理技术可参阅 Reynolds（1981）、Ishtiaq 和 O’Hearn（2001），以及他们所引的其他文献。

关于垃圾回收的全面讨论见 Jones 和 Lins（1996）。更侧重语义的处理见 Morrisett 等（1995）。

#quote[找出这结果的根由，\
或说，找出这缺陷的根由，\
因为这有缺陷的结果总有根由。\
——《哈姆雷特》第二幕第二场，第 101 行]

#quote[指月之指，非为月也。——佛家语]
