#import "../common.typ": *

= 简单类型编码：把 PCF 看作一种表达力出人意料的程序设计语言 <oleg-simple-encodings>

#note[原文：#link("https://okmij.org/ftp/Computation/simple-encodings.html")[Simply-typed encodings: PCF considered as unexpectedly expressive programming language]，作者最后更新于 2022 年 1 月 1 日。原页面目录中还列有“树”“堆、闭包与命令式程序”“对象”“一般的（含逆变出现的）递归类型”几节，但尚未写成。]

#note[相关文章：本文集所收的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》。]

我们描述一些鲜为人知、出人意料的宏表达能力：在 PCF——带整数和不动点的#emph[简单类型] lambda 演算——中实现对、和、表、树、对象、一般的递归数据类型以及命令式程序。这些实现都是“宏”（函数），不需要任何全局的程序变换。它们保持类型可靠性，不引入偏性。事实上，许多实现并不需要不动点，因而在 System T 甚至更弱的系统中就已成立。这些实现也不会引起指数爆炸。

== 引言

简单类型 lambda 演算的语义简单而合乎逻辑，这有助于验证和有保障的程序开发。但它在计算能力上有欠缺：纯演算（不带常量）连整数的前驱都表示不了，更不用说对象这样更复杂的东西了。

提高表达能力的常见办法是把类型弄复杂。System F，即多态演算，能表示整数算术——还能借助 Böhm–Berarducci（或 Gödel）编码表示表和树这样的归纳数据结构。System F 是强正规化的，保持着与逻辑的联系——但它的语义要复杂得多。而且，Böhm–Berarducci 编码（更不用说 Gödel 编码）本质上是低效的。也可以通过加入递归类型来把类型系统弄复杂，这样就能嵌入无类型 lambda 演算，表示任何东西，而且是高效地表示——代价是语义更加复杂。

另一个方向是保持简单类型，但加入常量。只要加入布尔值（或者整数字面量加上判零分支，而对整数没有别的操作），就能定义对与和——这个结果早已有人知道，只是知道的人不多。如果再加入后继或加法等等，还能表达什么呢？

如果加入基本的整数数据类型，以及后继、前驱、判零分支和不动点这些常量，我们就得到称为 PCF 的演算。它的函数一般是偏的，但它确实有相当直截了当的语义：著名的 Scott 的 LCF 就是其中之一。PCF 是著名的 Gödel System T 的扩展，后者只允许在整数上做原始递归。PCF 是计算完备的（例如，它是 Kleene 的偏递归函数的一个模型），因而原则上能表示任何可计算的东西。不过必须区分两种编码：一种借助全局变换（continuation 传递变换，或编码成图灵机或偏递归函数）对整个程序编码；另一种用 PCF 原语把各个操作#emph[局部地]编码为宏或过程。本页关注的是后者：宏表达能力。在 PCF 中，这不是理所当然的，有时还出人意料。我们的编码是类型可靠的，不引入偏性。事实上，其中许多在 System T 甚至更弱的系统中就已成立。这些编码也相当高效，没有指数爆炸。

PCF 是一种真正的程序设计语言：它是 OCaml 这类有类型的函数式程序设计语言的一个子集。本页描述的所有编码都已用 OCaml 实现并测试过：见所附的完整代码。本页也用 OCaml 的记法来展示 PCF 代码。

促使我开发这些 PCF 编码的，是 2011 年 9 月与小林直树（Naoki Kobayashi）的几次令人受益匪浅的讨论，讨论的背景是借助高阶递归方案（HORS）的程序验证。当时所用的 HORS 版本处理不了多态类型和递归类型，因此需要寻找简单类型的编码。这里介绍的许多编码都是那时开发的。我还要感谢 Sam Lindley 和 John Longley 提供的文献。

=== 参考文献

Gordon Plotkin: LCF considered as a programming language \
Theoretical Computer Science, 1977, 5(3), 223–255.

#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding: Boehm-Berarducci isomorphism of algebraic data types and polymorphic lambda-terms]（已收入本文集）

== 术语与基本事实：编码，并

这个热身的小节介绍贯穿本页的术语、演算和基本事实。一个特别有用的事实与不加区分的并有关，也就是读者在 C 语言里应当熟悉的那种并。和在 C 中一样，它们用来把几种类型的值当作同一类型的值来传递。

本页讨论的是#emph[简单类型]，即具有如下形式的类型

```
        t ::= int | t -> t
```

我们用元变量 `t`，有时也用 `u` 和 `s`，来指称简单类型。

我们还要和简单类型 lambda 演算打交道。它们都有变量、lambda 抽象和应用——以及 `int` 类型的常量：数码 `0`、`1` 等等。这些演算的区别在于还有些什么。称为 `L0` 的演算别的什么都没有。演算 `LB` 有一族常量 `if0: int -> t -> t -> t`（每个类型 `t` 一个），转换规则如下

```
        if0 0 e1 e2 = e1      if0 n e1 e2 = e2, for any n other than 0
```

对同一类型的任意项 `e1`、`e2` 成立。我们把应用 `if0 n e1 e2` 写成更熟悉的形式：`if n=0 then e1 else e2`。演算 `LB`（更不用说 `L0`）不支持整数上的任何其他操作：连后继也没有。接下来是 System T，它有整数上的后继操作，以及常量族 `R: t -> (t->int->t) -> int -> t`（Gödel 递归子），转换规则为

```
        R e1 e2 0 = e1     R e1 e2 n = e2 (R e1 e2 m) m,  where n is a successor of m
```

现在我们可以做整数算术了：加法、乘法等等。容易看出，项

```
        fun n x y -> R x (fun x' y' -> y) n
```

（其中 `fun x -> e` 表示 lambda 抽象）“表现得就像 `if0`”：它与 `if0` 类型相同，把它应用于三个参数，（用 beta 转换和 R 转换）转换起来也像 `if0`。我们说：`if0` 在 System T 中是#emph[可宏表达的]（有人说“可定义的”）（因而 System T 包含 `LB`）。本页的主题，就是描述其他更有趣的宏表达能力。由于我们只关心宏表达能力，下文常常省去“宏”字。最后是 PCF：它有作为常量的后继和前驱，以及一族常量 `fix: (t->t) -> t`（每个类型 `t` 一个），转换规则为

```
        fix e = e (fix e)
```

PCF 支持（即能表达）整数上的一切算术；它也能表达 `R`。它也是这几个演算中第一个有偏性的：在其他演算中，任何项只要应用于个数正确、类型正确（其他方面任意）的参数，都能转换为一个数码。在 PCF 中则不然。

本节其余部分讨论演算 `L0`，它包含在所有其他演算之中。因此，这里描述的基本事实是最一般的。

第一个非常一般而有用的事实是：每个简单类型都有居留项：对任何 `t`，都有一个该类型的闭项。确实，对 `int` 有项 `0`。任何其他类型都可以写成 `t1 -> ... -> int` 的形式，因而有常函数 `fun x ... -> 0` 作为居留项。我们用 `t_in` 表示类型 `t` 的任意一个居留项。

下一个有用的概念是编码，即注入/投影对。如果对类型 `t` 的所有项 `e`，`prj (inj e)` 都能转换为 `e`，就称两个项 `inj: t -> u` 和 `prj: u -> t` 为注入/投影对。我们常说：复合 `prj . inj` 是恒等函数。换句话说，`t` 可以编码为 `u`，`inj` 负责编码，`prj` 负责解码。要求 `prj . inj` 为恒等函数，就是说编码的东西可以解码回来。用数学的话说，`t` 称为 `u` 的收缩核，相应的一对项 `inj` 和 `prj` 称为收缩，记作 `t < u`。顺带一提，如果 `inj . prj` 也是恒等函数，那么 `inj` 和 `prj` 就称为双射，类型 `t` 和 `u` 是同构的。然而，对一般的收缩而言，`inj` 不是满射：类型 `u` 中有些项，不论 `e` 是什么，都不能转换为任何 `inj e`（也就是说，`u` 中并非一切都是某个 `t` 的编码）。

关于收缩，有一个有用的事实（称为 (F)，马上就要用到）：如果 `t < u` 且 `t' < u'`，那么 `(t->t') < (u->u')`。仔细看：就这么简单，没有逆变。因此，`(t'->t) < (u'->u)` 也成立。证明很简单：如果 `inj_t, prj_t` 是收缩 `t < u`，`inj_t', prj_t'` 是收缩 `t' < u'`，那么收缩 `(t->t') < (u->u')` 定义为

```ocaml
        let inj : (t->t') -> (u->u') = fun f -> inj_t' . f . prj_t
        let prj : (u->u') -> (t->t') = fun f -> prj_t' . f . inj_t
```

容易验证 `prj . inj` 确实是恒等函数。

关于简单类型，另一个有用而有趣的事实（称为 (I)）是：`int` 可以编码到任何类型中：`int < t`。证明是简单的归纳。基础情形 `int < int` 是显然的。在归纳情形中，我们要在 `int < u`（收缩为 `inj_u` 和 `prj_u`）的前提下证明 `int < (t->u)`。显然，一个 `int` 总可以变成一个函数：常函数。于是有

```ocaml
        let inj : int -> (t -> u) = fun x -> fun _ -> inj_u x
        let prj : (t -> u) -> int = fun f -> prj_u (f t_in)
```

回想一下，`t_in` 是 `t` 的一个居留项。同样，验证 `prj . inj` 是恒等函数也很容易。

现在来到本节的主要结果：并。对任意两个简单类型 `t` 和 `u`，存在一个简单类型，记作 `t <+> u`，能同时编码两者：`t < (t <+> u)` 且 `u < (t <+> u)`。也就是说，对任意两个类型，都有一个“足够大”、能容纳两者的类型。

证明是直截了当的归纳。不言而喻，如果两个类型相同，它们本身就是并：`t <+> t = t`。收缩是恒等函数——颇有 C 的风格。推而广之，如果 `t < u`，那么 `t <+> u = u`。由于 `int` 可以编码到任何类型中（事实 (I)），唯一需要考虑的情形是 `(t1 -> t2) <+> (u1 -> u2)`，按归纳假设 `t1 <+> u1` 和 `t2 <+> u2` 存在。于是并为

```
        (t1 -> t2) <+> (u1 -> u2)  =  (t1 <+> u1) -> (t2 <+> u2)
```

相应的收缩 `(t1 -> t2) < ((t1 <+> u1) -> (t2 <+> u2))` 和 `(u1 -> u2) < ((t1 <+> u1) -> (t2 <+> u2))` 由关于收缩的基本事实 (F) 得出。

在 OCaml 中，收缩的接口可以表示为签名

```ocaml
        module type retraction = sig
          type t
          type u
          (* 以下必须满足 prj . inj = id *)
          val inj : t -> u
          val prj : u -> t
        end
```

`t1` 与 `t2` 的并则表示为

```ocaml
        module type union = sig
          type t1
          type t2
          type union
          module R1 : (retraction with type t = t1 and type u = union)
          module R2 : (retraction with type t = t2 and type u = union)
        end
```

代码中有按上述归纳规则写成的实现。下一节给出一个例子。

=== 版本

当前版本为 2021 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/systemT_datatype.ml")[`systemT_datatype.ml`]（5K） \
完整的 OCaml 源代码及测试

John Longley and Dag Normann: Higher-Order Computability \
In ‘Theory and Applications of Computability’ series, Springer (2015) \
基本事实 (F) 是书中的命题 4.2.1i(3)。基本事实 (I) 以及并的存在性，可以从书中的命题 4.2.3 推知。该命题实际上处理的是更一般的 lambda 代数和纯类型，理解起来要难一些。它的构造也比我们所需要的复杂。

John Longley: The encodability hierarchy for PCF types \
April 30, 2019 #link("https://arxiv.org/pdf/1806.00344.pdf") \
第一节对这一领域及其术语作了很好的介绍。

== 对

刚才介绍的不加区分的并的编码，导出了对（积）的编码。此外还需要常量 `if0`。因此，这种编码在演算 `LB` 以及包含它的演算中都适用。

在讲编码之前，我们得先讨论结果应当是什么样子。什么是对？一种回答是：具有如下接口的设施：

```ocaml
        type ('a,'b) pair   (* 抽象的 *)
        val pair : 'a -> 'b -> ('a,'b) pair
        val fst : ('a,'b) pair -> 'a
        val snd : ('a,'b) pair -> 'b
```

然而，我们的演算没有多态，没有类型变量，连这个接口中的类型都表达不了。不过，如果把 `'a` 和 `'b` 理解为#emph[模式]变量，把这个接口理解为一个模式（参见一阶逻辑中的公理模式），上面对对的定义也没有错。照这样理解，这个接口并不要求有单独一个函数 `pair`，能接受任意两种类型的参数。它规定的是：对任意两个具体的类型 `t1` 和 `t2`，必须有一个类型 `tpair`，以及（全）函数 `pair_t1t2 : t1 -> t2 -> tpair`、`fst_t1t2 : tpair -> t1`、`snd_t1t2 : tpair -> t2`，满足显而易见的性质#footnote[译注　原文写作 `snd : tpair -> t2`，按上下文应为 `snd_t1t2`。]

```
        fst_t1t2 (pair_t1t2 x y) = x          snd_t1t2 (pair_t1t2 x y) = y
```

对类型 `t1` 的任何 `x` 和类型 `t2` 的任何 `y` 成立。

也许要过一会儿才会意识到：既然 `pair_t1t2 : t1 -> t2 -> tpair` 的类型是特定于类型 `t1` 和 `t2` 的，项 `pair_t1t2` 本身也可以随这两个类型而不同。在 OCaml、Haskell 等语言中，对是多态的：存在唯一一个项（配对函数），能#emph[一致地]构建所有可能类型的对。这种多态的对只是一种实现上的选择。另一种选择是特定于类型的配对：`t1` 与 `t2` 的对的表示和构造不是一致的，而是特定于类型 `t1` 和 `t2` 的。（最著名的特定于类型的操作是相等：每种类型都有自己比较其值的方式。）

于是，简单类型的对的接口由下面的 OCaml 签名表达：

```ocaml
        module type pairs = sig
          type t1
          type t2
          type tpair
          val pair : t1 -> t2 -> tpair
          val fst : tpair -> t1
          val snd : tpair -> t2
        end
```

（没有明说但很重要的是，这些函数必须是全的，并满足上面的 fst-pair 和 snd-pair 等式律。）我们来证明，对任何简单类型 `t1` 和 `t2`，这个接口都有实现。

实现是平凡的。回想无类型 lambda 演算中对的编码：

```ocaml
        let pair x y = fun t -> if t = 0 then x else y
```

在有类型的设定下，这样写行不通，因为 `x` 和 `y` 的类型可能不同。这时就用上了并：

```ocaml
        let pair : t1 -> t2 -> (int -> (t1 <+> t2)) = fun x y ->
            fun t -> if t = 0 then inj_t1 x else inj_t2 y
        let fst : (int -> (t1 <+> t2)) -> t1 = fun p -> prj_t1 (p 0)
        let snd : (int -> (t1 <+> t2)) -> t2 = fun p -> prj_t2 (p 1)
```

由于对任何简单类型 `t1` 和 `t2`，并 `t1 <+> t2` 都存在，配对也就存在。这样定义的 `pair`、`fst` 和 `snd` 显然是全的，并满足预期的等式律。下文把类型 `int -> (t1 <+> t2)` 写作 `t1 * t2`。

顺带一提，如果 `t < u`，那么它们的积就是简单类型 `int -> u`。#footnote[译注　原文此处 “if” 误作 “it”。]

在 OCaml 中，这一构造可以实现为一个函子

```ocaml
        module Pair(U:union) = struct
          type t1 = U.t1
          type t2 = U.t2
          type tpair = int -> U.union
          let pair : t1 -> t2 -> tpair = fun x y ->
            fun t -> if t = 0 then U.R1.inj x else U.R2.inj y
          let fst : tpair -> t1 = fun p -> p 0 |> U.R1.prj
          let snd : tpair -> t2 = fun p -> p 1 |> U.R2.prj
        end
```

下面是一个例子。首先为两个 `int` 类型构建 `union` 的实现

```ocaml
        module R_same_int = RSame(struct type t = int end)
        module U_same_int = URetr(R_same_int)   (* URetr 从一个收缩构建 union 的实现 *)
```

以及为类型 `int` 和 `int->int` 构建（由收缩 `int < (int->int)` 得来）

```ocaml
        module Ui_ii = URetr(Rint(R_same_int)
                                 (struct type ta = int let inhabitant = 0 end))
```

于是 `int` 与 `int->int` 的对就是

```ocaml
        module Pairi_ii = Pair(Ui_ii)
```

它可以照预期的那样使用：`Pairi_ii.(pair 0 succ |> fst)` 给出 `0`，`Pairi_ii.(pair 0 succ |> snd)` 是后继函数，这可以通过检查 `Pairi_ii.(pair 0 succ |> snd) 10` 求值为 `11` 来验证。所附代码中有更多例子。

=== 版本

当前版本为 2021 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/systemT_datatype.ml")[`systemT_datatype.ml`]（5K） \
完整的 OCaml 源代码及测试

John Longley and Dag Normann: Higher-Order Computability. In ‘Theory and Applications of Computability’ series, Springer (2015) \
积类型在第 4.2.2 节中讨论，但设定要一般得多，目的也不同。我们的对的构造，是命题 4.2.5 中范畴论构造的一个特例。

== 和

和是加以区分的并。要把（前面描述的）不加区分的并变成加以区分的并，就把它与一个区分符配成对——很像 C 中加以区分的（带标签的）并。因此，和与对一样，在 `LB` 中就已经可以实现。

和的接口由下面的 OCaml 签名表达

```ocaml
        module type sums = sig
          type t1
          type t2
          type tsum
          val inl : t1 -> tsum
          val inr : t2 -> tsum
          val is_left  : tsum -> bool
          val is_right : tsum -> bool
          val left  : tsum -> t1
          val right : tsum -> t2
        end
```

（在 `LB` 中，布尔值表示为整数：0 为 `false`，非零为 `true`——和 C 一样。）这些函数必须满足等式律

```
        is_left  (inl x) === true     left  (inl x) === x
        is_right (inr x) === true     right (inr x) === x     is_left === not . is_right
```

严格地说，`left` 和 `right` 操作不必是全的。在我们的实现中它们是全的：`left (inr x)` 不会崩溃，而且确实会返回某个值。实现是直截了当的：把并与区分符配成对，0 表示左备选项，1 表示右备选项。

```ocaml
        module Sum(U:union)(P:pairs with type t1=int and type t2=U.union) = struct
          type t1 = U.t1
          type t2 = U.t2
          type tsum = P.tpair
          let inl : t1 -> tsum = fun x -> U.R1.inj x |> P.pair 0
          let inr : t2 -> tsum = fun x -> U.R2.inj x |> P.pair 1
          let is_left  : tsum -> bool = fun x -> P.fst x = 0
          let is_right : tsum -> bool = fun x -> P.fst x = 1
          let left  : tsum -> t1 = fun x -> P.snd x |> U.R1.prj
          let right : tsum -> t2 = fun x -> P.snd x |> U.R2.prj
        end
```

同样显然，这些操作满足所要求的性质。下文把 `t1` 与 `t2` 的和类型写作 `t1 + t2`。

Longley 和 Normann 的书中（作为习题）提出了和的另一种编码。由于所有简单类型都有居留项，和可以表示为积：和类型 `t1 + t2` 的值，把 `t1` 的值与 `t2` 的任意一个居留项配成对。我们还需要一个区分符，`0` 或 `1`，来指明对的两个分量中哪一个含有“有效的”值。总之，Longley 和 Normann 把 `t1+t2` 表示为 `int * t1 * t2`。这种编码比我们的复杂，但它有一个不错的特例：option 类型。于是 option 类型可以实现为

```ocaml
        type toption  = int * t
        let none : toption      = pair 0 t_in
        let some : t -> toption = pair 1
```

=== 版本

当前版本为 2021 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/systemT_datatype.ml")[`systemT_datatype.ml`]（5K） \
完整的 OCaml 源代码及测试

John Longley and Dag Normann: Higher-Order Computability. In ‘Theory and Applications of Computability’ series, Springer (2015) \
命题 4.2.11。

== 序列：表与数组

序列最简单的形式是 n 元组：反复使用对的构造，就能在 `LB` 中轻松表达它（Cantor 早已指出这一点）。表要复杂一些。n 元组的大小是事先知道的；因此我们可以针对这个特定的大小定义元组的构造函数和访问函数。表则不然，每个表值的长度各不相同。表操作应当能处理任何表，不论其大小。相应地，n 元组的元素可以有不同的类型，而在简单类型的设定下，表的元素必须类型相同。

表究竟是什么？首先想到的是（Lisp 中）熟悉的接口：`nil`、`cons`、`is_empty`、`head` 和 `tail` 操作。然而，当我们试图实现比如说表的反转或连接时，就会意识到还需要别的东西：能够反复应用 `is_empty` 和 `cons`，而次数在静态时未知。也就是说，我们需要递归，因而需要像 PCF 这样丰富的演算。

再想一想，我们注意到表是自然数的推广：想想一进制的数码就明白了。于是表的接口就沿着 System T 的思路得出：对所有简单类型 `t`，存在一个简单类型 `tlist`，带有如下常量

```
        nil  : tlist
        cons : t -> tlist -> tlist
        iter : u -> (u -> t -> tlist -> u) -> tlist -> u
```

其中 `nil` 扮演 `0` 的角色，`cons` 扮演后继的角色，`iter` 扮演 Gödel 递归子 R 的角色（类型 `u` 是任意的简单类型）。#footnote[译注　`iter` 的类型原文写作 `u -> (u -> t -> tlist -> u) -> t -> u`，最后的参数类型应为 `tlist`，与下文的实现一致。]容易看出，`head`、`tail`、`is_empty`、`reverse`、`append`、`zip` 以及表上所有其他熟悉的操作，都可以用这个接口实现。（另见所附代码。）

哪些演算能实现这个表接口，是一个有趣的问题，Cegielski 和 Richard 的论文对此作了详细研究。Gödel 早已给出了一个重要的回答：任何具有表的解码/编码以及自然数比较的演算，都能实现任何原始递归函数——因而能实现完整的算术。因此它的理论是不可判定的。表的理论包含算术，这不应太令人惊讶：毕竟，表是自然数的推广。因此，我们至少需要 System T 才能实现表。事实上，System T 确实足够了，下面就来演示。算术对于表的编码既是必要的又是充分的，这是 Gödel 在证明不完备性定理的过程中证明的。他对数的序列的编码依赖于乘方和因数分解，并不实用。（事实上，不存在把整数表编码到 `int` 中的多项式编码。）

现在我们来演示，在高阶（简单类型的）设定下，System T 足以编码表，而且这种编码是多项式的。事实上，它的复杂度与熟悉的链表相同，甚至更好。想法很简单：表是一个有穷映射，其定义域为 `[0..n-1]`，n 为某个自然数。于是元素类型为 `t` 的表的类型 `tlist` 就是

```
        tlist = int * (int -> t)
```

对的第一个分量是表的长度（它决定了有穷映射的定义域）。第二个分量是这个有穷映射：把下标 `i` 映到表的第 `n-i-1` 个元素，其中 `n` 是表的长度。这种从右往左的编号使许多操作更快。如前所示，对在 System T 中是可表达的。（为清晰起见，下面用 OCaml 的记法表示对。）

于是，表接口的操作可以定义为

```ocaml
        let nil : tlist = (0, fun _ -> t_in)

        let cons : t -> tlist -> tlist = fun x (c,memb) ->
          (c+1, fun i -> if i = c then x else memb i)

        let iter : u -> (u -> t -> tlist -> u) -> tlist -> u = fun z f (c,memb) ->
            recursor z (fun z c -> f z (memb c) (c,memb)) c
```

其中 `recursor` 是 Gödel 递归子（System T 的常量 `R`），`t_in` 是类型 `t` 的一个居留项。

顺带一提，我们对表的实现很容易推广到流：可能无限的表。

=== 版本

当前版本为 2022 年 1 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/systemT_list.ml")[`systemT_list.ml`]（3K） \
所附的完整代码及测试

Patrick Cegielski and Denis Richard. On arithmetical first-order theories allowing encoding and decoding of lists. Theoretical Computer Science, 222(12):55 - 75, 1999. \
论文给出了自然数表的几种编码，包括 Gödel、Ackermann 和 Quine 的历史上的编码。它们都需要加法和一种类似乘法的运算。论文研究了允许表和元组编码/解码的理论的可判定性。
