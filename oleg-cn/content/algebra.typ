#import "../common.typ": *

= 代数 <oleg-algebra>

#note[原文：#link("https://okmij.org/ftp/tagless-final/Algebra.html")[Algebras]，作者最后更新于 2019 年 12 月 13 日。]

代数效应或代数数据类型究竟“代数”在哪里？哪些模块／对象签名才真正是代数的？代数到底是什么？自由代数的“自由”在哪里？什么是初始代数，它有什么用处，又如何实际证明初始性？对于 tagless-final 风格的 DSL 嵌入及其解释器的正确性，我们能说出什么确切的东西吗？又如何证实这些关于正确性的断言？

本文以讲义的形式写成，是为回答这类问题而写（并仍在续写）的。它介绍泛代数领域的标准入门材料——不过，材料是专门为程序员，特别是对 tagless-final 方法感兴趣的程序员挑选和编排的。我们只用程序设计的例子，并尽可能使用一门具体程序设计语言的记法，而不是数学记法。#footnote[译注　原文目录中还列有“自由代数”和“等式（恒等式）、等式定律、等式理论”两节，但尚未写出，也没有链接。]

== 引言

什么是代数？今天称为泛代数的这一领域的创始人 Garrett Birkhoff#footnote[译注　原文此处误作 Garett。] 说过：

#quote(block: true)[“粗略地说，所谓‘抽象代数’，是指任何由元素和运算构成的系统，比如环、域、群或布尔代数。”（Birkhoff，1935）]

接着他给出了一个“尝试性的形式定义”，这个定义至今仍在使用（我们后面会回顾它）。

泛代数是数学的一个领域。泛代数课程和教科书中有相当大一部分讲的是格和组合学。看起来，它与常见的程序设计任务没有多少联系。然而联系是有的。自动机理论（有限状态机、Kleene 代数、正则表达式等）是代数在计算机科学中最早的应用之一。据 Goguen 等人（1977）说，Burstall 和 Landin 的“Programs and their proofs: An algebraic approach”（1969）最早在程序设计语言语义中使用了泛代数以及（隐含地）初始性。F. L. Morris（“Correctness of translations of programming languages”，斯坦福大学博士论文，1972）引入了多类别代数，这正是程序设计语言中最常关心的代数。ADJ 合作小组（J. A. Goguen、J. W. Thatcher、E. G. Wagner 和 J. B. Wright）全面地把代数方法和范畴论方法引入了计算机科学，并由此发展出代数数据类型、模块系统和代数规约。特别是，Goguen 等人（1977）展示了初始代数语义如何统一大量的语义形式体系，并优雅地回答了什么是语法、什么是语义的问题。近来，代数效应再次把代数推到了聚光灯下。tagless-final 方法是代数的另一项应用，与初始代数语义关系非常密切。

本文意在作为一份参考资料，汇集泛代数中计算机科学家、特别是 tagless-final 程序员最感兴趣的定义和标准结果。与程序设计相关这一总目标决定了材料的取舍和记法的选择。我们只用程序设计的例子和一门具体程序设计语言（即 OCaml）的记法。标准的数学做法依赖大量的上标和下标，还广泛地、有时令人困惑地重载记号，以免写出嵌套更深的下标。程序设计语言的记法更规整，歧义更少——而且可以由编译器“机械地检查”。

OCaml 的模块记法恰好够用，这一点也不奇怪：Joseph Goguen 对 ML 模块系统的设计有过重大影响。

=== 参考文献

Martin Wirsing: Algebraic specifications \
Handbook of Theoretical Computer Science B, 1990, J. van Leeuwen, Ed. Elsevier. pp 675-788 \
内容全面，但相当数学化、范畴论化。我们的大多数定义借自此文，只是改换了记法。

Stanley Burris and H. P. Sankappanavar: A Course in Universal Algebra \
Graduate Texts in Mathematics, 1981, v. 78 #link("http://doi.org/10.1007/978-1-4613-8130-3")[10.1007/978-1-4613-8130-3] \
在线版本：#link("http://www.math.uwaterloo.ca/~snburris/htdocs/UALG/univ-algebra2012.pdf") \
标准而详尽的研究生教材，面向数学专业的研究生。初始代数只在一则附注中提到，作为生成元集为空的自由代数的特例。

J.A. Goguen, J.W. Thatcher, E.G. Wagner, and J.B. Wright: Initial Algebra Semantics and Continuous Algebras \
Journal of the ACM, Vol 24, No 1, January 1977, pp 68-95 \
正是这篇论文把初始代数正式引入了计算机科学，特别参见第 1–4 节。

Bart Jacobs and Jan Rutten: A Tutorial on (Co)Algebras and (Co)Induction \
EATCS Bulletin, 1997, 62, pp. 222--259 \
这份面向计算机科学家的教程以从容的节奏详细解释了代数和初始性。它演示了如何以初始性证明来代替归纳证明——这种替代往往更简单、更清晰。该教程用另一种方式表示 Sigma 代数：所谓 F 代数，用多项式函子来表示签名。

Garrett Birkhoff: On the structure of abstract algebras \
Proceedings of the Cambridge Philosophical Society, 1935, v31, 433-454 \
#link("http://math.hawaii.edu/~ralph/Classes/619/birkhoff1935.pdf") \
泛代数这一领域的奠基论文

#link("https://okmij.org/ftp/tagless-final/algebra.ml")[`algebra.ml`]（6K） \
本文配套的完整 OCaml 代码：可执行的规约

== 签名与 Sigma 代数

Birkhoff 把一个（抽象）代数形式地定义为一个类 `A`（今天称为载体集），以及其上的一类运算：每个运算关联着一个由 `A` 的元素序列构成的集合，并把该集合中的每个序列映射到 `A` 的某个元素。我们马上就会看到，这在具体的程序设计术语中意味着什么。

我们要处理的是所谓多类别代数，它的载体集不止一个，而是有若干个。为了区分它们并方便地指称，每个载体集都关联着自己的“类别”（sort）。可以把“类别”看作命名一个载体集的符号。对于多类别代数，习惯上先定义签名——即代数的“类型”。下面是形式定义，随后加以说明。“形式地说，一个（多类别代数）签名 Sigma 是一个二元组 `<S,F>`，其中 `S` 是一个（类别的）集合，`F` 是一个（函数符号的）集合，并且 `F` 配备了映射 `F \mapsto S^n \times S`，其中 `n >=0`。对 `F` 中某个特定的 `f`，这一映射常记作 `f: s_1 ... s_n -> s`，其中 `{s,s_1,...,s_n} \subset S`”（Wirsing，1990）。数 `n` 称为 `f` 的#emph[元数]。元数为零的运算称为常量。

Wirsing 的定义是 Birkhoff 原始定义向多类别情形的直接推广。（它也是一种限制：Birkhoff 的定义允许无穷元的运算，也允许载体和运算不只是无穷集合、而是真类的代数。）

用程序设计的术语来说，多类别代数签名就是模块签名。例如，

```ocaml
        module type NAT = sig
          type nat
          val zero : nat
          val succ : nat -> nat
          val plus : nat * nat -> nat
        end
```

这里，类别集合 `S` 是单元素集合 `{nat}`。集合 `F` 有三个元素：`{zero, succ, plus}`，并配备了映射

```
        zero \mapsto                         nat
        succ \mapsto nat              \times nat
        plus \mapsto (nat \times nat) \times nat
```

这个映射（更清楚地）由 OCaml 声明表示：

```ocaml
        val zero : nat
        val succ : nat -> nat
        val plus : nat * nat -> nat
```

因此，“类别”就是程序设计中可以称为“类型”的东西。（Joseph Goguen 说过，“类型”一词歧义太多，所以选了“类别”。）我们将继续使用“类别”这一术语，不管它在（OCaml）程序员听来多么古怪。

#emph[练习]：举出几个不是代数签名的 OCaml 模块签名的例子。

签名 Sigma 这样定义好之后，“一个 Sigma 代数由一族以 `S` 为类别索引的非空（载体）集合 `{A_s}_{s\in S}`，以及对 `F` 中每个 `f: s_1,\ldots,s_n -> s` 的一个#emph[全]函数 `f^A: A_{s_1},\ldots,A_{s_n} -> A_s` 构成。”（Wirsing，1990）。

下面是一个 `NAT` 代数的例子：

```ocaml
        module NatUL = struct
          type nat = unit list
          let zero = []
          let succ x = () :: x
          let plus (x,y) = x @ y
        end
```

由于 `NAT` 只有一个类别，`NatUL` 代数只有一个载体集，即 `unit list` 构成的集合 `{[], [()], [();()], ...}`。常量 `zero` 是空列表，`succ` 把一个列表映射为多一个 `()` 的更长的列表；`plus` 把一对列表映射为它们拼接而成的列表。所有这些运算都如所要求的那样是全的：`succ` 和 `plus` 能处理作为参数提供的任何列表，没有例外。

下面是另一个 `NAT` 代数：

```ocaml
        module NatBool : (NAT with type nat = bool) = struct
          type nat = bool
          let zero = false
          let succ x = not x
          let plus (x,y) = not (x = y)          (* 异或 *)
        end
```

它的载体是布尔值的集合。我们给 `NatBool` 模块加上了签名归属，好让 OCaml 编译器检查 `Nat` 签名所要求的运算是否都已定义。我们公开了载体集的具体类型（也就是抽象类别 `nat` 与具体载体类型之间的关联）。

从现在起，我们将使用 OCaml 记法：用 OCaml 签名表示 Sigma 签名，用实现该签名的 OCaml 模块表示相应的代数。

== 代数同态

代数同态是同一签名的两个代数之间的映射：具体地说，它把一个代数的各个载体映射到另一个代数相应的载体，并且要“保持运算”。形式定义如下：设 `S` 是一个代数签名（类别为 `s1`、`s2`、……、`sk`，运算为 `f1`、`f2`、……、`fm`）。设 `M1: S` 和 `M2: S` 是两个 `S` 代数：两个具有该签名的 OCaml 模块。从 `M1` 到 `M2` 的同态 `H12`（记作 `H12: M1 ~> M2`）是一组函数 `h_s1,...,h_sk`，每个类别一个，可以用下面的 OCaml 签名表示：

```ocaml
        module H12 : sig
          val h_s1: M1.s1 -> M2.s1
          val h_s2: M1.s2 -> M2.s2
          ...
          val h_sk: M1.sk -> M2.sk
        end
```

函数 `h_si`（`i=1..k`）不一定是单射或“满射”——但必须是全的：`h_si : M1.si -> M2.si` 应当能处理作为参数收到的、集合 `M1.si` 中的任何值。函数 `h_si` 还必须“保持运算”：也就是说，对每个元数为 `n` 的运算 `f : s_1 ... s_n -> s`，

```
        h_s (M1.f (a_1, ..., a_n)) = M2.f (h_s1 a_1, ..., h_sn a_n)
```

对所有 `a_1 \in M1.s1, ... a_n \in M1.sn` 成立。

从任何代数到它自身总有一个同态：恒等同态，记作 `Id`。它是载体上的恒等映射（显然保持运算）。

稍微有趣一点的是从 `NatUL` 到 `NatBool` 的同态：

```ocaml
        module HULtoBool : sig val h : NatUL.nat -> NatBool.nat end = struct
          let rec h = function
            | []   -> false
            | _::t -> not (h t)
        end
```

保持运算的条件

```ocaml
        h NatUL.zero         = NatBool.zero
        h (NatUL.succ x)     = NatBool.succ (h x)
        h (NatUL.plus (x,y)) = NatBool.plus (h x,h y)
```

对任何 `unit list` 值 `x` 和 `y` 显然都满足，只要把 `h` 和各运算的定义展开就容易看出。读者不妨亲自验证一下。

#emph[练习]：证明#emph[不存在]从 `NatBool` 到 `NatUL` 的同态。

#emph[练习]：再考虑一个 `NAT` 代数：

```ocaml
        module NatStr : (NAT with type nat = string) = struct
          type nat = string
          let zero = "Z"
          let succ x = "S" ^ x
          let plus (x,y) = "(" ^ x ^ "+" ^ y ^ ")"
        end
```

`NatStr` 与前面介绍的那些代数之间有同态吗？注意，`NatStr` 的载体是所有 OCaml 字符串的集合（其中不仅有 `"SZ"`，还有 `"foo"`）。有没有办法调整 `NatStr`，使得存在一个到 `NatUL` 的同态？

同态不过是一组函数，把一个代数的各个载体映射到另一个代数相应的载体。既然是函数，它们就可以复合。我们把函数复合的符号 `\cdot` 也用于同态的复合。

#emph[定理]：若 `H1: M1 ~> M2` 和 `H2: M2 ~> M3` 是两个同态，则它们的复合 `H2 \cdot H1` 也是同态，从 `M1` 到 `M3`。 \
证明：显然，`H2 \cdot H1` 把 `M1` 的载体映射到 `M3` 的载体。至于保持运算，对任何 `f : s_1,...,s_n -> s`，

```
        (H2.hs \cdot H1.hs) M1.f(x_1,...,x_n)
        = H2.hs (H1.hs (M1.f(x_1,...,x_n)))
        = H2.hs (M2.f(H1.hs1 x_1,...,H1.hsn x_n))
        = M3.f(H2.hs1 (H1.hs1 x_1),...,H2.hsn (H1.hsn x_n))
        = M3.f((H2.hs1 \cdot H1.hs1) x_1,...,(H2.hsn \cdot H1.hsn) x_n)
```

如果同态 `H: M1~>M2` 是“满射”——即 `M2` 每个载体集的每个元素都是 `M1` 某个载体中某个元素在 `H` 下的像——则称代数 `M2` 是 `M1` 的同态像。例如，同态 `HULtoBool` 是满射，因此 `NatBool` 是 `NatUL` 的同态像。

如果同态 `H: M1 ~> M2` 中所有映射载体的函数都是一一对应（即既是单射又是满射），则称该同态为同构，称 `M1` 和 `M2` 同构。恒等同态 `Id` 其实就是同构。

#emph[定理]：同态 `H: M1 ~> M2` 是同构，当且仅当还存在一个同态 `H': M2 ~> M1`，使得 `H \cdot H' = Id` 且 `H' \cdot H = Id`。（`H'` 也是同构。）证明留作练习。

== 初始代数

我们已经看到，代数同态并不总是存在。现在我们来构造一个代数，从它到同一签名的任何其他代数总有一个同态。不仅如此，这个同态还是唯一的。我们用贯穿全文的 `NAT` 签名的例子来演示这一构造。设 `TFc` 是如下构造的 OCaml 函子

```ocaml
        module type TF = functor(N:NAT) -> sig val e : N.nat end
```

的集合。函子

```ocaml
        module TFzero(N:NAT) = struct  let e = N.zero  end
```

属于 `TFc`。如果函子 `T1` 属于 `TFc`，那么

```ocaml
        module TS(N:NAT) = struct
          let e = let module M1 = T1(N) in
                  N.succ M1.e
        end
```

也属于 `TFc`。为了简化记法，我们把上式写成

```ocaml
        module TS(N:NAT) = struct  let e = N.succ T1(N).e  end
```

（在当前版本的 OCaml 中，必须把 `T(N).e` 写成 `let module M = T(N) in M.e`；详见配套代码。）如果函子 `T1` 和 `T2` 属于 `TFc`，那么

```ocaml
        module TP(N:NAT) = struct  let e = N.plus (T1(N).e, T2(N).e)  end
```

也属于 `TFc`。最后，除此之外没有别的东西属于 `TFc`。

`TFc` 的元素还有另一种写法，下面的例子可以说明：

```ocaml
        module TFN(N:NAT) = struct
          open N
          (* 只用运算 succ、zero 和 plus 构造的项 *)
          let e = plus (succ zero, succ (succ zero))
        end
```

见过 tagless-final 风格的读者应该会觉得它非常眼熟。

我们以显而易见的方式添上运算，把 `TFc` 变成一个 `NAT` 代数：

```ocaml
        module TFC : (NAT with type nat = (module TF)) = struct
          type nat = (module TF)
          let zero = (module TFzero : TF)
          let succ (module T1:TF) : nat =
            (module (functor (N:NAT) -> struct
              let e = N.succ T1(N).e
            end))
          let plus ((module T1:TF), (module T2:TF)) : nat =
            (module (functor (N:NAT) -> struct
              let e = N.plus (T1(N).e, T2(N).e)
            end))
        end
```

前面展示的示例元素 `TFN` 现在可以写成

```ocaml
        module TFCsample : TF =
          (val let open TFC in plus (succ zero, succ (succ zero)))
```

对任何 `NAT` 代数 `N`，都存在一个从 `TFC` 到该代数的同态：

```ocaml
        module HTFC(N:NAT) = struct
          let h : TFC.nat -> N.nat = fun (module T:TF) -> T(N).e
        end
```

在下面的论证中，设 `N` 是任意一个 `NAT` 代数，`h` 是 `HTFC(N).h`，即 `fun (module T:TF) -> T(N).e`。显然，`h` 把载体 `TFc` 的每个元素（即每个函子 `TF`）映射到 `N.nat` 的某个元素。例如，映射 `TFN` 的结果是 `TFN(N).e`，即用 `N` 的运算 `zero`、`succ` 和 `plus` 如下计算出的 `N.nat` 值：

```ocaml
        let open N in let e = plus (succ zero, succ (succ zero))
```

既然已经看到 `h` 是全映射，我们来验证它保持运算：

```ocaml
        h TFC.zero         = N.zero
        h (TFC.succ x)     = N.succ (h x)
        h (TFC.plus (x,y)) = N.plus (h x, h y)
```

对 `TFc` 中所有的 `x` 和 `y` 成立。确实，展开定义可得

```ocaml
        h TFC.zero = h (module TFzero) = TFzero(N).e = N.zero
        h (TFC.succ x) =
           let (module T1:TF) = x in
           h (module (functor (N:NAT) -> struct let e = N.succ T1(N).e end))
        =  let (module T1:TF) = x in N.succ T1(N).e
        =  N.succ (h x)
```

（对 `plus` 保持性的验证留给读者。）证明之平淡，说明 `TFC` 从其构造上就保持运算。

现在我们来证明 `h` 是从 `TFC` 到 `N` 的唯一同态。假设还有另一个从 `TFc` 到 `N.nat` 的保持运算的映射，记作 `g`。由于 `h` 和 `g` 都必须保持 `zero` 运算，

```ocaml
        h TFC.zero = N.zero = g TFC.zero
```

也就是说，`h` 和 `g` 在 `TFC.zero` 上一致。如果 `h` 和 `g` 把 `TFc` 的某个 `t` 映射到 `NAT.nat` 的同一个元素，那么

```ocaml
        h (TFC.succ t) = N.succ (h t) = N.succ (g t) = g (TFC.succ t)
```

也就是说，它们在 `TFC.succ t` 上也必须一致。`TFC.plus` 的情形类似。由结构归纳法，`h` 和 `g` 在 `TFc` 的所有元素上一致。因此，`h` 是唯一的。

到同一签名的任何其他代数都有唯一同态的 Sigma 代数，称为#emph[初始代数]。

`TFc` 的构造是标准的，Birkhoff 就已经用它来证明初始代数的存在（实际上他讨论的是自由代数，初始代数是其特例）。像 `TFc` 这样构造出来的载体，称为签名 Sigma 的“Herbrand 域”（参见逻辑程序设计中的 Herbrand 域与 Herbrand 基）。`TFC` 代数本身称为字代数或基项代数。这一构造很容易推广到多类别的情形，从而得到：

#emph[定理]：对任何签名 Sigma，只要它的 Herbrand 域中每个类别都有项，就存在一个初始 Sigma 代数。

#emph[练习]：`NatBool` 不是初始 `NAT` 代数（为什么？）。证明 `NatUL` 也不是初始 `NAT` 代数。（提示：证明不存在从 `NatUL` 到 `TFC` 的同态。）

#emph[练习]（并不完全简单）：虽然 `NatUL` 不是初始 `NAT` 代数，但仍有一个载体集相同（即 `unit list`）的初始 `NAT` 代数。构造出它。

#emph[练习]：用函数代替函子（函数可以接受模块作为参数）来完成初始 `NAT` 代数的构造。

#emph[定理]：同一签名的两个初始代数同构。 \
证明：设 `M1` 和 `M2` 是两个初始代数。那么存在（唯一的）同态 `H12: M1 ~> M2` 和 `H21: M2 ~> M1`。它们的复合 `H21 \cdot H12: M1 ~> M1` 也必定是同态。另外还有恒等同态 `Id: M1 ~> M1`。由于 `M1` 是初始的，从它到另一个代数（包括它自身）只有一个同态。因此，前面提到的两个从 `M1` 到自身的同态必定相同：`H21 \cdot H12 = Id`。同理可得 `H12 \cdot H21 = Id`。因此 `H12`（以及 `H21`）实际上是同构。这个证明依赖于从初始代数出发的同态的唯一性——即所谓“泛性质”。Jacobs 和 Rutten 的教程展示了更多用初始性完成的证明，他们认为，这类证明往往比相应的归纳证明更清楚。

#emph[定理]：与初始代数同构的代数也是初始的。 \
证明：同态复合定理的简单应用。

== 语法与语义

字代数的构造给人的感觉是不动脑筋地摆弄函数符号，非常“语法”——按照 Goguen 等人（1977）的说法，这恰恰是要点所在。他们请读者把签名 Sigma 看作一门语言的文法，把初始 Sigma 代数 `S` 看作抽象语法，把其他 Sigma 代数 `A` 看作该语言的语义。“语义函数就是唯一确定的同态 `hA : S ~> A`，它给每个语法结构 `s in S`”——即语言中的每个项——“赋予 `A` 中的一个意义 `hA(s)`”。同一签名的初始代数彼此同构，这加强了它们作为“抽象语法”的资格：抽象语法可能有多种呈现方式，但它们“本质上是相同的”。

在贯穿全文的例子中，`NAT` 是一门微小的自然数加法语言的文法；`TFc` 是它的项的集合（`TFN` 或 `TFCsample` 是示例项）；其他 `NAT` 代数提供解释，即语义：`NatUL` 是一元数语义，`NatBool` 是奇偶性语义。

“从这个观点看，显然，形式语义（无论是实践上还是理论上）的一个主要方面，就是为特定的程序设计语言构造预期的语义代数。”（Goguen 等人，1977）

tagless-final 把这句话牢记于心，并且不折不扣地照办。签名一旦确定，就可以立即写出像 `TFN` 这样的示例项。签名的实现提供解释器：即语义。把 `TFN` 函子应用于比如说 `NatUL` 模块，就相当于解释 `TFN` 项，或者说计算它的 `NatUL` 语义。

事实上，定义一个 `NAT` 代数（其载体和运算）的那个模块，比如 `NatUL`，也正是实现 `TFN` 这类 tagless-final 项的解释器的模块——即实现从 `TFC` 出发的同态的模块。因此，一个代数实实在在地由它从字代数出发的同态来定义。#emph[编写 tagless-final 解释器就是定义一个代数，反之亦然。]

== 代数数据类型

再考虑一个代数

```ocaml
        module ADT = struct
          type nat = Z | S of nat | P of nat * nat
          let zero       = Z
          let succ x     = S x
          let plus (x,y) = P (x,y)
        end
```

正如我们在 tagless-final 方法中看到的，`ADT` 就是从 `TFC` 出发的同态。不仅如此，它从 `TFc` 到数据类型 `ADT.nat` 的映射既是单射又是满射。因此它是同构，`ADT` 也是初始代数。

#emph[练习]：给出从 `ADT` 到 `TFC` 的同态，它必定存在。

虽然 `TFC` 和 `ADT` 同构，因而“本质上相同”，它们之间仍可能有有用的呈现上的差别。毕竟，两个对所有相同输入都产生相同输出的程序也“本质上相同”。然而，可能有许多理由让人更喜欢其中一个：一个程序可能更快、更小、用的是熟悉的语言、更容易维护和扩展，等等。

== 上下文无关文法：多类别代数的典范

上下文无关文法（CFG）是多类别代数的范例，Goguen 等人（1977，第 3.1 节）就已经这样描述过它。与 Goguen 等人的一般性阐述不同，我们用一个具体的例子、以程序设计语言的记法来说明 CFG 是代数。

考虑下面这个描述英语一个小子集的 CFG：

```
        S   -> NP VP           DET -> the
        NP  -> DET N           N   -> cat
        VP  -> TV NP           N   -> mouse
        TV  -> TV CTV          TV  -> chased
        CTV -> CRD TV          TV  -> caught
                               CRD -> and
```

非终结符用大写，终结符用小写。这个文法恰好是 Chomsky 范式（CNF）的：每个产生式的形式都是 `NONTERM -> NONTERM NONTERM` 或 `NONTERM -> term`。（Chomsky 范式以后会帮助我们把 CFG 与 AB 文法联系起来。它也使代数呈现一目了然。）在这种形式中，文法的产生式分为两类：（真正的）“规则”（上图左栏）和“词库”（右栏）。顺便说一句，每个 CFG 都可以转换为等价的（在识别／生成同一语言的意义上）CNF 文法。

上下文无关文法可以看作生成一门语言的一组规则，所谓语言，即“串”的集合，每个串是文法终结符的一个序列。事实上，每个非终结符都生成它自己的语言。例如，我们这个文法的非终结符 `NP` 只生成两个串：“the cat”和“the mouse”。（为了易读，我们用空格分隔串中的终结符。）另一方面，`S` 的语言是无穷的，包含“the cat chased the mouse”或“the cat chased and chased and caught the mouse”这样的串，等等。每个文法产生式都可以解释为生成相应语言的一个串：`N -> cat` 产生 `N` 语言的串“cat”，`NP -> DET N` 由 `DET` 语言的任意一个串和 `N` 语言的任意一个串组成 `NP` 语言的一个串。这样看来，我们看到的是对象（语言的串）的集合以及定义在这些集合上的运算——与 Birkhoff 原始定义中的代数颇为相像。不过，这里不是只有一个载体集，而是有若干个集合，每个“类别”——即文法的每个非终结符——一个。于是我们得到了一个多类别代数。

我们例子中的代数签名如下，写成 OCaml 模块签名的形式：

```ocaml
        module type CATMOUSE = sig
          type s          type vp
          type np         type tv
          type n          type ctv
          type det        type crd

          val prod1 : np * vp -> s        val the    : det
          val prod2 : det * n -> np       val cat    : n
          val prod3 : tv * np -> vp       val mouse  : n
          val prod4 : tv * ctv -> tv      val chased : tv
          val prod5 : crd * tv -> ctv     val caught : tv
                                          val and_   : crd
        end
```

（由于 `and` 是 OCaml 的保留字，我们写成 `and_`。）与前面例子中的 `NAT` 签名不同，这里明显有许多类别——事实上有八个，对应于我们文法的非终结符。除了产生式左右两边互换之外，这个签名与文法惊人地相似。这种紧密的对应正是 Chomsky 范式的特别优势。唯一显著的变化是给文法的规则附上了 `prod1` 之类的名字。给规则命名常常是有用的。然而，传统的 CFG 记法并没有约定俗成的命名方式。在 CFG 的代数呈现中，命名是不可避免的。另外值得指出的是，文法的每个终结符在代数中都被当作一个元数为零的运算符号。

`CATMOUSE` 签名的一个代数是串代数：

```ocaml
        module CMString = struct
          type s   = string       type vp  = string
          type np  = string       type tv  = string
          type n   = string       type ctv = string
          type det = string       type crd = string

          let ccat : string * string -> string = fun (x,y) -> x ^ " " ^ y

          let prod1 = ccat        let the    = "the"
          let prod2 = ccat        let cat    = "cat"
          let prod3 = ccat        let mouse  = "mouse"
          let prod4 = ccat        let chased = "chased"
          let prod5 = ccat        let caught = "caught"
                                  let and_   = "and"
        end
```

每个非终结符表示一个串的集合，即一门语言。换句话说，以类别 `vp` 为例，它的载体就是以 `VP` 为开始符号的文法所生成的语言。

#emph[练习]：`CMString` 是初始代数吗？

#emph[练习]：可以说，`CMString` 代数实现了把上下文无关文法看作生成语言的一组规则的观点。然而，`CMString` 只说明了如何产生一门语言中的一个串。例如，`prod1` 说明了如何由 `NP` 语言和 `VP` 语言的串生成 `S` 语言的一个串。用 `CMString` 写一个程序，产生 `NP`、`VP`、`S` 等语言的所有串。

读者也许想知道，对于 `CATMOUSE` 签名，与 `TFC`（见前面“初始代数”一节）相当的是什么。它应当是一个多类别代数——称之为 `TFCATMOUSE`——具有类别 `s`、`np`、`vp` 等；以类别 `np` 为例，它的载体集是类型为 `TFCM_np` 的 OCaml 函子的集合：

```ocaml
        module type TFCM_np = functor(CM:CATMOUSE) -> sig val e : CM.np end
        module type TFCM_s  = functor(CM:CATMOUSE) -> sig val e : CM.s end
```

同样，类别 `s` 的载体集包含类型为 `TFCM_s` 的函子。下面是这些载体集的两个典型元素：

```ocaml
        module TFcm_thecat(CM:CATMOUSE) = struct
          open CM
          let e = prod2 (the,cat)
        end

        module TFcm_chase(CM:CATMOUSE) = struct
          open CM
          let e =
            prod1(prod2(the,cat),
                  prod3( prod4(chased, prod5(and_, prod4(chased, prod5(and_, caught)))),
                         prod2 (the,mouse)))
        end
```

它们是仿照前面一节的 `TFN` 构造的。

#emph[练习]：以 `TFC` 为例，把 `TFCATMOUSE` 显式地写成 OCaml 模块。

#emph[练习]：仍以 `TFC` 为例，证明 `TFCATMOUSE` 是初始代数。作为前提条件，先证明 `TFCATMOUSE` 的所有载体集都非空。

我们来仔细看看 `TFCATMOUSE` 载体中的元素，比如 `TFcm_chase`。项 `TFcm_chase.e` 是只用代数的常量和运算构建的项。用 CFG 的术语来说，它展示了 CFG 产生式的一种特定应用方式。也就是说，`TFcm_chase.e` 表示 `CATMOUSE` 文法的一棵语法分析树（推导树）。如果把 `TFcm_chase` 模块输入 OCaml，会看到它被类型检查器接受。这意味着 `TFcm_chase.e` 是良类型的——也就是说，它表示 CFG 产生式的一种有效应用，或者说，它表示一棵有效的语法分析树。

于是，我们得出了 Goguen 等人（1977）所陈述的结论：表示一个 CFG 的签名的初始代数，其载体就是该文法中从各个非终结符出发的推导的语法分析树。

此外，如果像 `TFcm_chase` 那样写出初始代数或其载体元素，推导（语法分析树）的有效性就可以由 OCaml 类型检查器机械地检查。

由于 `TFCATMOUSE` 是初始代数，从它到同一签名的任何其他代数（比如 `CMString`）都有唯一的同态。它把 `TFCATMOUSE` 的载体元素映射为 `CMString` 的载体元素（即一个串），如下：

```ocaml
        let module M = TFcm_chase(CMString) in M.e
            - : string = "the cat chased and chased and caught the mouse"
```

（缩进的那一行是求值结果。）换句话说，从 `TFCATMOUSE` 到 `CMString` 的同态计算相应语法分析树的产物（yield）——即该语法分析树所推导出的那个串。

#emph[练习]：从 `TFCATMOUSE` 到 `CMString` 的同态是单射吗？是满射吗？这个同态的单射性与文法的二义性有什么关系？

Goguen 等人（1977）写道，一般地，若 `G` 是一个 CFG，`TG` 是该文法的签名的初始代数，则同一签名的任何其他代数 `S` 都为 `G` 所生成的上下文无关语言提供了语义。“`TG` 是初始的，因而给出唯一的同态 `hs : TG ~> S`，它为语言中所有语法上合式的短语赋予 `S` 中的‘意义’。”

#emph[练习]：作为进一步的例子，Goguen 等人（1977）概述了如何把 Knuth 的属性文法看作为 CFG 推导赋予意义的代数（“不过 Knuth 的定义和记法似乎比必要的更复杂”）。这些代数的载体是元组的集合：综合属性。（继承属性需要更多的推敲。）为 `CATMOUSE` 设想一个属性文法，并把它实现为一个 `CATMOUSE` 代数。

最后，经典的指称语义不过是 CFG 的初始代数语义的又一个例子。Goguen 等人指出，Scott 的“Data types as lattices”以“把 BNF 扩展到语义”这句格言开篇。Scott 和 Strachey 在“Towards a mathematical semantics for computer languages”中写道：“语义定义是语法制导的，因为它遵循同样的子句次序，把每个语言构造变换为对其各部分意义的预期运算。”Goguen 等人说：“这实质上是说，语法是上下文无关的，而语义是一个同态。”
