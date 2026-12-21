#import "../common.typ": *

= Canonical structures：可编程的类型类与 implicits <oleg-canonical>

#note[原文：#link("https://okmij.org/ftp/ML/canonical.html")[Canonical Structures: Programmable type classes and implicits]，当前版本为 2019 年 9 月，作者最后更新于 2021 年 5 月 14 日。]

#note[相关文章：本文集所收的《类型类的实现与理解》，特别是其中“内涵类型分析”一节——借助内涵类型分析来解析类型类，与 canonical structures 有许多相通之处。]

Canonical structures 是一种取得给定类型的值的设施——例如，类型为 `int->string` 的值，即“显示”整数的函数。由于这样的函数有许多，用户必须登记这个类型的“典范”值。在最简单的情形中，取得典范值不过是在已登记值的数据库中查找。不过，数据库提供的也可以不是典范值本身，而是一条规则，说明如何由其他已登记的值造出它来：例如，如果能显示一个序对的两个分量，如何显示这个序对。查询这个由事实和规则构成的数据库，与求解一个逻辑程序设计的查询颇为相像。

从 Curry–Howard 对应的角度看，找出给定类型的项，就是找出某个命题的证明。这一设施最初在 Coq 中正是这样发展起来的：作为一种用于证明搜索的可编程类型推断。它其实是一种一般而灵活的重载解析技术，理应在更广泛的程序设计中为人所知、为人所用。

== 引言

重载——在几种也许彼此相关的意义上使用同一个名字——在自然语言和程序设计语言中都很常见：例如“相等”一词和 `=` 号。我们的经验和实验都表明，精确可能会妨碍（人的）理解，因为它把重要的东西淹没在细节之中。一定程度的歧义似乎是必要的。

不管重载对简洁的交流多么有用，接收的一方终归要确定某个有歧义的词究竟指的是什么——也就是要解析重载。关键在于上下文，这话一点不假。可以把重载解析看作在可能所指对象的数据库中做“智能”搜索，数据库以上下文的某种表示（常常是类型）为索引。换一种说法，重载解析在概念上就是求解一个逻辑程序设计的查询。这一观点统一了程序设计中各种形式的重载：特设重载（C++、CLOS 以及其他许多语言）、类型类（Haskell）、implicits（Scala，如今还有其他语言）。

本页讲的是 canonical structures，它最早作为一种可编程的合一出现在 Coq 中。在这种形式的重载中，解析不仅在概念上是运行一个类 Prolog 的查询，而且在字面上就是如此。不仅如此，这个逻辑程序——由事实和规则构成的数据库——可以由用户编程。解析算法的细节也是如此：可以允许“重叠实例”，也可以禁止它们，坚持重载必须能唯一地解析。可以让搜索完全确定，或者完全非确定，或者介于二者之间。

本文及附带的代码旨在用普通的 OCaml 讲解并实现 canonical structures，鼓励读者动手实验。本文的标题本可以叫作“写给 OCaml（元）程序员的 canonical structures”。OCaml 中已经有了 canonical structures 的雏形，即为用户定义的类型登记打印函数的机制：`#install_printer`。不过它只在顶层（top-level）可用，并且与顶层深深交织在一起。作为一个不大的实际好处，这一设施如今以一个普通、短小、自足的库的形式提供给所有程序使用，不借助编译器或其他任何魔法。我们已在一个实际的项目中使用了这个库：一个用于面向服务程序设计的、带会话类型的嵌入式 DSL。

虽然 canonical structures 在现有的 OCaml 中已被证明有用，但如果运行时类型能得到编译器的支持，它们会更加方便。Canonical structures 在 MetaOCaml 中也很有用：它们本质上就是一种元程序设计设施。

=== 参考文献

Thomas Wasow, Amy Perfors an David Beaver: The Puzzle of Ambiguity \
#link("http://www.stanford.edu/~wasow/Lapointe.pdf")

#link("https://okmij.org/ftp/Computation/index.html#collaborative-PL")[Programming as collaborative reference]（已收入本文集的《程序设计与计算》）

“Implicits for the masses” \
本文的最初版本，2019 年 9 月 5 日发布在 caml-list 上。

== Coq 中的 canonical structures

#quote(block: true)[
  “数学文本之所以简洁、易懂，关键因素之一是使用记法约定，有时甚至是滥用记法约定。这些记法约定通常是某个数学共同体的专家们经过数十年的实践塑造而成的……因此，训练有素的读者在阅读一个排印出来的数学公式时，很容易从上下文中推断出公式中没有明写、但对精确描述所涉及的数学对象又必不可少的全部信息。”

  “用证明助手把一页数学形式化，所需的对象和证明的描述，其详细程度要比人类读者理解这些描述所需的详细程度高出几个数量级。本文讨论的技术，能在形式的层面上重现数学作者所享有的便利：他们本该提供的部分信息可以省略，因为这些信息可以推断出来……”
]

Mahboubi 和 Tassi 那篇出色的论文就是这样开头的，它正是本页的灵感来源。这篇论文是一份浅显的教程，讲解了如何把省略的细节的推断纳入类型推断，类型在其中起什么作用，这一切与证明搜索有什么关系，以及如何以一种令人联想到 Prolog 的方式对这种类型推断编程。（可惜论文没有详细阐述最后这一点，也没有给出任何 Horn 子句。）Mahboubi 和 Tassi 的教程虽然浅显，却是面向 Coq 用户的 Coq 教程。然而他们的洞见超出了 Coq 的范围，理应更广为人知。

受 Mahboubi 和 Tassi 论文的启发，本页试图从程序设计而非定理证明的角度讲解 canonical structures，用普通的 OCaml 加以演示，并详细阐述它与逻辑程序设计的联系。我们会显式地给出 Horn 子句，把它们嵌入 OCaml，并给出一个非常简单、易于修改的类 Prolog 解释器。我们把 Mahboubi 和 Tassi 贯穿全文的例子由 `Eq` 换成了 `Show`。

=== 参考文献

Assia Mahboubi, Enrico Tassi: Canonical Structures for the working Coq user \
#link("http://doi.org/10.1007/978-3-642-39634-2_5")[doi:10.1007/978-3-642-39634-2_5]

== OCaml 中的 canonical structures：浅显的介绍

我们分两步用普通的 OCaml 开发一个玩具实现，以此讲解 canonical structures。这里的实现针对的是一个特定的重载函数：show。下一节给出一个一般而灵活的 canonical structures 库。

我们要实现重载的 `show` 函数，把不同类型的值转换为字符串：相当于 Haskell 的 `Show` 类。换一种说法，给定某个类型 `t`，我们希望找到一个类型为 `t -> string` 的函数。这个类型会经常出现，我们给它引入一个缩写：

```ocaml
        type 'a show_dict = 'a -> string
```

所需的函数，称之为 `find_show`，接收一个类型 `t`，找出并返回相应的，即“典范”的、类型为 `t show_dict` 的值。然而类型不能作为参数传递：OCaml 不是依赖类型语言。能传递的是一个表示类型的值：见另一篇文章《类型表示》（本文最后一节）。设 `t trep` 是表示类型 `t` 的值的类型。

于是，我们的目标是实现函数 `find_show : 'a trep -> 'a show_dict`。通用的重载 `show` 就是

```ocaml
        let show trep x = (find_show trep) x
           val show: 'a trep -> 'a -> string = <fun>
```

用法如下：

```ocaml
        let ex1 = show Int 4
        let ex2 = show (Pair (Int,(Pair (Int,Int)))) (10,(11,12))
```

其中类型为 `int trep` 的 `Int` 是类型 `int` 的表示，`Pair` 是序对表示的构造子。类型检查器当然能推断出 `4` 和 `(10,(11,12))` 的类型，也可以自动合成相应的类型表示 `Int` 和 `Pair (Int,(Pair (Int,Int)))`，省得我们显式地写出它们。（也许在不久的将来，OCaml 真会像 Scala 那样合成这样的类型表示。）类型检查器合成不了的是 `t show_dict` 的值：毕竟，类型为 `t -> string` 的函数一般有许多。用户必须给出提示：哪个函数应当看作#emph[典范的] `t -> string` 函数。`find_show` 的工作就是按照提示找出这个典范函数：实际上就是找出类型 `t->string` 有居留项的#emph[那个]证据。记住 Curry–Howard 对应，`find_show` 做的就是证明搜索。

Coq 的 canonical structures 实现提供了一个全局登记处，即一个数据库，程序员在其中登记那些对给定类型 `t` 应视为典范的、类似 `t show_dict` 的值。下面是我们对这种登记处的第一次尝试。登记项的类型如下：一个类型（通过其代表）与它的典范字典之间的关联。

```ocaml
        type show_reg_entry = Showable : 'a trep * 'a show_dict -> show_reg_entry  (* 'a 是存在量化的 *)
```

在我们的玩具实现中，全局数据库是一个登记项列表：

```ocaml
        let show_registry : show_reg_entry list ref = ref []
```

下面的函数相当于 Coq 的命令 `Canonical Structure`，把一个典范值登记到数据库中。为简单起见，我们省去了检查某个类型是否已经登记了典范值。如果坚持解析的唯一性、不允许“重叠实例”，这项检查是有用的。

```ocaml
        let show_register : 'a trep -> 'a show_dict -> unit = fun trep dict ->
          show_registry := Showable (trep,dict) :: !show_registry
```

最后，`find_show` 是解析函数：它做的是简单的数据库查找。这里 `teq : 'a trep -> 'b trep -> ('a,'b) eq option` 是类型相等比较。如果两个类型表示相等，它就以 GADT `('a,'b) eq` 的形式返回证据，表明这两个类型也相等。

```ocaml
        let find_show : type a. a trep -> a show_dict = fun trep ->
          let rec loop : show_reg_entry list -> a show_dict = function
            | []   -> failwith "find_show: resolution failed"
            | Showable(trep',dict)::t -> match teq trep trep' with
              | Some Refl -> dict
              | _         -> loop t
          in loop !show_registry
```

为整数登记了 `show` 的实例之后：

```ocaml
        let () = show_register Int string_of_int
```

就可以运行第一个例子 `ex1` 了。

回顾一下，我们建立了一个由事实构成的数据库，事实形如：

```prolog
        showable(int,string_of_int).
```

并用 `?- showable(int,X).` 这样的查询来搜索它。有些读者可能会觉得眼熟。

例子 `ex2` 涉及序对。为每一个具体的序对类型 `t1 * t2` 登记典范值可不好玩。我们宁可登记一条规则：如果已经知道如何显示序对的两个分量，如何造出序对的典范 show。换句话说，#emph[只要]能显示序对的分量，就能显示序对——这可以写成 Horn 子句：

```prolog
        showable(pair(X,Y),R) :-
           showable(X,DX), showable(Y,DY), R=make_pair_dict(DX,DY).
```

其中函数 `make_pair_dict` 定义如下：

```ocaml
        let make_pair_dict : 'a show_dict * 'b show_dict -> ('a * 'b) show_dict =
          fun (dx,dy) -> fun (x,y) -> "(" ^ dx x ^ "," ^ dy y ^ ")"
```

剩下的就是在 OCaml 中表示这个 Horn 子句，并相应地修改 `find_show`。不过，上面的 `X`、`Y`、`R` 这些逻辑变量实现起来可能很麻烦。幸好有捷径可走。我们的解析查询总是形如 `?- showable(t,R).`，其中 `t` 是一个具体类型。也就是说，我们总是把 `showable` 关系的第一个参数当作“输入”，第二个当作“输出”。因此，用不着完整的合一，用更简单的匹配就够了。

在第二次尝试中，我们扩展登记项的类型，使它不仅携带关于字典的事实，还携带构造字典的规则。规则的表示看上去颇像一等的模式。

```ocaml
        type show_reg_entry =
          | Fact : 'a trep * 'a show_dict -> show_reg_entry (* 同前 *)
          | Rule : {pat : 'a. 'a trep -> 'a show_dict option} -> show_reg_entry
```

我们添加一个登记规则的函数：

```ocaml
        let show_register' : show_reg_entry -> unit = fun entry ->
          show_registry := entry :: !show_registry
```

新的 `find_show` 做的是一种类似 SLD 归结的解析——只不过采用承诺选择（committed choice），而且模式（mode）固定。

```ocaml
        let find_show : type a. a trep -> a show_dict = fun trep ->
          let rec loop : show_reg_entry list -> a show_dict = function
            | []   -> failwith "find_show: resolution failed"
            | Fact (trep',dict)::t -> begin match teq trep trep' with
              | Some Refl -> dict
              | None      -> loop t
              end
            | Rule {pat}::t -> match pat trep with
              | Some dict -> dict
              | None      -> loop t
          in loop !show_registry
```

显然，我们的解析不做任何回溯：一旦某条规则匹配，我们就认定它，不再往下找。在 Prolog 中，我们的规则看上去是这样的：

```prolog
        showable(T,R) :- T = pair(X,Y), !,
            showable(X,DX), showable(Y,DY), R=make_pair_dict(DX,DY).
```

Coq 中的 canonical structures 也不做回溯。不过，并没有什么能阻止我们支持回溯：这留给读者去实验。

现在可以登记显示任意可显示类型的序对的规则了：

```ocaml
        let () =
            let pat : type b. b trep -> b show_dict option = function
              | Pair (x,y) -> Some (make_pair_dict (find_show x, find_show y))
              | _          -> None
            in
            show_register' @@ Rule {pat}
```

然后就能运行 `ex1` 和 `ex2` 两个例子了。

接下来我们给出这个库的一个“可用于生产”的版本，它不限于 show，也更便于实验。

=== 参考文献

#link("https://okmij.org/ftp/ML/canonical_leadup.ml")[`canonical_leadup.ml`]（8K） \
本教程的完整代码

《类型表示》（本文最后一节）

#link("https://okmij.org/ftp/Computation/typeclass.html#intensional")[Type-class resolution via intensional type analysis]（已收入本文集的《类型类的实现与理解》）：与 canonical structures 有许多相通之处

== 一个 canonical structures 库

现在我们给出 OCaml 中完整的 canonical structures 库，它支持针对任意类型（包括用户定义的类型）的任意重载函数。重载解析既用事实（对某个具体类型用哪个具体函数），也用规则（例如，通用地处理所有序对或所有列表类型）。我们用一系列例子来演示这个库，从熟悉的 show 到 read，再到 read-show，包括 read 与 show 的复合。我们还演示“重叠实例”：布尔值的序对要以特定的方式显示，而不是按通用的方式。

第一个例子是显示各种类型的值，以及类型本身。这是上一节贯穿始终的例子的扩展。我们定义两个重载函数：

```ocaml
        module ShowType = MakeResolve(struct type 'a dict = string end)
        module Show = MakeResolve(struct type 'a dict = 'a -> string end)
```

以及它们的简单实例，即重载的“事实”：

```ocaml
        let () = ShowType.register Int "Int"
        let () = ShowType.register Bool "Bool"

        let () = Show.register Int string_of_int
        let () = Show.register Bool string_of_bool
```

现在就能显示整数了：

```ocaml
        Show.find Int 1
```

由于我们的 canonical structures 完全在编译器之外实现，要查找的值的类型必须显式地指定为数据类型 `'a trep` 的值，它在值的层面上表示类型。例如，值 `Int` 表示类型 `int`（它本身的类型是 `int trep`）。这个数据类型很容易扩展，加入用户定义的数据类型的表示（稍后给出一个例子）。`trep` 值可以看作类型标注；特别地，与其他类型标注一样，如果用户写错了，类型错误随即就会出现。因此，它们并不是额外的出错来源，但仍然很累赘。如果编译器能以某种方式“反射”出表达式推断所得的类型，合成出一个 `trep` 值，这些标注就可以省去。

为了显示序对，我们登记通用的规则

```ocaml
        let () =
          let open Show in
          let pat : type b. b trep -> b dict option = function
            | Pair (tx,ty) -> Some (fun (x,y) -> "(" ^ find tx x ^ "," ^ find ty y ^ ")")
            | _            -> None
          in
          register_rule {pat}
```

（`ShowType` 的规则从略。）我们的库允许“重叠实例”。为了演示，我们为布尔值的序对登记一个特定的 show。

```ocaml
        let () = Show.register (Pair(Bool,Bool)) @@
            let btos = function true -> "T" | false -> "F" in
            fun (x,y) -> btos x ^ btos y
```

于是，嵌套的序对 `(1,(false,true))` 显示为 `"(1,FT)"`：

```ocaml
        Show.find (Pair(Int, Pair(Bool,Bool))) (1,(false,true))
           (* - : string = "(1,FT)" *)
```

这个库可以用用户定义的数据类型来扩展，例如：

```ocaml
        type my_fancy_datatype = Fancy of int * string * (int -> string)
```

在 trep 库中登记这个类型并添加打印函数之后

```ocaml
        let () = Show.register MyFancy @@ function Fancy(x,y,_) ->
          string_of_int x ^ "/" ^ y ^ "/" ^ "<fun>"
```

就能直接打印含有 fancy 的相当复杂的数据，不必再费周折：

```ocaml
        Show.find (List(List(Pair(MyFancy,Int))))
                 [[(Fancy(1,"fanci",fun x -> "x"),5)];[]]
        (* - : string = "[[(1/fanci/<fun>,5)];[]]" *)
```

用 Mahboubi 和 Tassi 的话说，这就是证明合成在起作用！

下一个例子是类似 Haskell 的 `Read`，用来读入（或者说解析）各种类型的值。这里的重载按返回类型来解析。

```ocaml
        module Read = MakeResolve(struct type 'a dict = Scanf.Scanning.in_channel -> 'a end)

        let () = Read.register Int (fun ch -> Scanf.bscanf ch "%d" Fun.id)
        let () = Read.register Bool (fun ch -> Scanf.bscanf ch "%B" Fun.id)
        let () =
          let open Read in
          let pat : type b. b trep -> b dict option = function
            | Pair (tx,ty) ->
                Some (fun ch -> Scanf.bscanf ch "(%r, %r)" (find tx) (find ty) (fun x y -> (x,y)))
            | _      -> None
          in
          register_rule {pat}
```

下面是一个例子（下方的注释给出求值的结果）：

```ocaml
        Read.find (Pair(Int,Pair(Bool,Bool))) (Scanf.Scanning.from_string "(1, (true, false))")
        (* - : int * (bool * bool) = (1, (true, false)) *)
```

附带的代码给出了最后一个例子：`ReadShow`，演示继承。这个重载函数确保某个类型的 `show` 和 `read` 都可用。而且（只要程序员定义得当）二者是相干的。`ReadShow` 还提供了函数 `norm`，它是 `read` 与 `show` 的复合：把值的打印表示转换为典范形式。

总之，我们给出了 OCaml 中的 canonical structures 库。它的好处（教学价值之外）有：

- 类似 `#install_printer` 的设施，对所有程序可用（而不只是顶层），实现为一个普通、自足的 OCaml 库，不借助编译器或其他任何魔法。
- 便于试验各种类型类、implicits 的解析策略。一切都在“用户层面”，无须了解（更不必修改）编译器的内部。一切都光明正大、有类型：无论想出什么样的解析算法，它都会是好的（至少是保持类型的）。\
  下面是一些可以尝试的实验：禁止重叠，确保至多有一个解析结果；返回最特定的匹配，而不是第一个匹配；实现回溯；尝试类似 Datalog 的自底向上求值（它有助于确保解析的唯一性）；实现“局部”实例（只在某个特定作用域内使用的典范值）。
- 在元程序中，即作为代码生成器的一部分使用时，这个库就成为实现 implicits 的一种可行方法。

=== 参考文献

#link("https://okmij.org/ftp/ML/canonical.ml")[`canonical.ml`]（13K） \
库的实现和例子

《类型表示》（本文最后一节）

#link("https://okmij.org/ftp/Computation/types.html#sessions")[Session types without sophistry]（已收入本文集的《类型杂谈》） \
在一个大型实用库中的应用。Canonical structures 用来查找序列化器和反序列化器的代码、打印类型，以及实现 `infer`，推断带有任意多个自由端点变量的进程片段的会话类型。

== 元程序设计中的 canonical structures

我们给出的是 canonical structures 在用户层面的实现。因此，典范值的查找发生在运行时，而不像类型类解析那样发生在编译时。查找失败也在运行时报告。在 Coq 中，canonical structures 是类型检查器的一部分。因此，解析失败就是类型检查错误。而且在 Coq 中，用户不必显式地指定据以解析的类型：它几乎总能推断出来。

如果在元程序（代码生成器）中使用我们的 canonical structures 库，它的这些缺点也就消失了。在#emph[生成器]运行时报告的重载解析错误，从生成的程序的角度看就是“编译时”错误。于是，我们的 canonical structures 库就成了生成的代码所用的类型类／implicits 设施——一个我们可以轻松地（重新）编程的设施。

== 类型表示 <oleg-trep>

类型表示是表示类型的值。在 OCaml 以及类似的采用类型擦除的语言中，类型只在编译时使用。在运行时，函数无法得知其参数的确切类型（也就无法依据这些类型改变自己的行为）。然而，接受不同类型的值作为参数，并依据其类型来处理它们，是很有用的：例如通用打印。在 OCaml 中，这样的函数不仅要接收参数的值，还要接收其类型的某种表示。动态类型值（dynamics）、异构集合、类型安全的转换、类型安全的编组与反序列化等，也都需要类型表示。

因此，多年来人们开发了好几个类型表示库，见下面的参考文献。它们的区别在于对编译器和运行时内部的依赖程度，以及包含多少应用。这里我们给出最简单的库之一。它用纯 OCaml 实现，不依赖于 OCaml 的内部，甚至不需要了解它，也不使用任何不安全的操作。它可以扩展到任意用户定义的数据类型，也支持参数化类型和抽象类型。它是 Haskell 的 `Typeable` 的纯 OCaml 版本。

在我们的库中，类型 `t` 由类型为 `t trep` 的值表示，后者是一个（广义）代数数据类型。它是可扩展的：

```ocaml
        type _ trep = ..
```

初始时包含如下构造子（有删节）：

```ocaml
        type _ trep +=
          | Unit   : unit trep
          | Int    : int trep
          | List   : 'a trep -> 'a list trep
          | Fun    : 'a trep * 'b trep -> ('a -> 'b) trep
```

库中还定义了类型相等比较

```ocaml
        val teq : type a b. a trep -> b trep -> (a,b) eq option
```

其中 `eq` 是类型相等（命题相等）的见证：

```ocaml
        type (_,_) eq = Refl : ('a,'a) eq
```

也就是说，`teq` 比较两个类型表示 `t1 trep` 和 `t2 trep`。如果二者相等，它就返回 `t1` 与 `t2` 是同一类型的见证，可以用来在这两个类型的值之间安全地转换。借助 OCaml 的内部，`teq` 可以通过比较运行时的 `trep` 值一劳永逸地、高效地实现。然而我们的库光明正大，不使用任何内部的魔法。因此，库中提供了为新定义的类型扩展 `teq` 的操作，稍后演示。

与其他库不同，`trep` 不提供打印或构造子内省。这些设施最好借助 canonical structures（又名“implicits for the masses”）来实现。它只提供最基本的功能，旨在作为动态类型值、以类型为索引的异构集合以及 implicits for the masses（即可编程的重载解析）的基础。

下面是一个简单的演示：通用显示。

```ocaml
        val gshow : 'a trep -> 'a -> string
```

函数 `gshow` 接受一个值及其类型的表示，返回“显示”这个值的字符串。对类型表示做模式匹配的思想，在下面这个辅助函数中看得很清楚：

```ocaml
        let gshow_init : type a. a trep -> a -> string option = fun t v ->
          match t with
          | Unit   -> Some "()"
          | Int    -> Some (string_of_int v)
          | Bool   -> Some (string_of_bool v)
          ...
```

函数 `gshow` 能处理序对、列表和 option 类型（表达式的结果显示在下方的注释中）：

```ocaml
        gshow (Pair (Int,Bool)) (1,true)
           (* - : string = "(1, true)"  *)

        gshow (List (Pair (Int,Bool))) [(1,true); (2,false)]
           (* - : string = "[(1, true); (2, false)]" *)
```

它还可以为用户定义的数据类型扩展。例如，引入一个新的数据类型

```ocaml
        type 'a myres = R of 'a * int | Err of string
```

并在 trep 库中登记它之后

```ocaml
        type _ trep += MyRes : 'a trep -> 'a myres trep

        let () =
          let teq : type a b. a trep -> b trep -> (a,b) eq option = fun x y ->
            match (x,y) with
            | (MyRes x,MyRes y) ->(match teq x y with Some Refl-> Some Refl | _ -> None)
            | _ -> None
          in teq_extend {teq}
```

就可以扩展 `gshow`：

```ocaml
        let () =
          let gshow : type a. a trep -> a -> string option = function MyRes t ->
            (function R (x,i) -> Some ("R " ^ gshow (Pair (t,Int)) (x,i))
                     | Err s  -> Some ("Err " ^ s))
            | _ -> fun _ -> None
          in gshow_extend {gshow}
```

现在就能显示含有 `myres` 的值了，例如

```ocaml
        let _ = gshow (Pair (Bool,MyRes (List Int))) (true,R ([1;2;3],4))
           (* - : string = "(true, R ([1; 2; 3], 4))" *)
```

应当强调，`gshow` 只是 `trep` 库的一个演示。通用函数用建立在 `trep` 之上的 canonical structures 设施来定义会更方便。

当前版本为 2019 年 7 月。

=== 参考文献

Robert Harper and J. Gregory Morrisett: Compiling Polymorphism Using Intensional Type Analysis. POPL 1995 \
最早讨论类型表示的论文之一。

#link("https://okmij.org/ftp/ML/trep.ml")[`trep.ml`]（3K） \
文中介绍的 trep 库的完整代码

#link("https://okmij.org/ftp/ML/gshow.ml")[`gshow.ml`]（4K） \
trep 库的一个演示：通用 show

Jacques Garrigue and Grégoire Henry: Runtime types in OCaml \
OCaml 2013: The OCaml Users and Developers Workshop \
#link("https://ocaml.org/meetings/ocaml/2013/proposals/runtime-types.pdf") \
讨论类型抽象所带来的问题和艰难抉择的经典论文。

Ivan Gotovchits. Extensible and very efficient type representations in the CMU Binary Analysis Project (BAP) \
caml-list 上的消息，2019 年 9 月 4 日 \
“也许出人意料的是，类型的全集实际上变得相当大，大到对登记处做线性搜索对我们来说已不再可行……我们得到的一条重要教训是：trep 不仅应当可以比较相等，还应当是有序的（甚至是可散列的），这样我们才能把登记处实现为散列表。最好还让它们保持抽象，这样以后扩展它们时就不会破坏用户代码（以便实现内省以及不同的解析方案）。”

Jane Street 库中的类型表示 \
#link("https://github.com/janestreet/base/blob/master/src/type_equal.mli") \
#link("https://github.com/janestreet/typerep") \
它相当完备，依赖于 OCaml 的内部。

Patrik Keller, Marc Lasson: LexiFi Runtime Types. OCaml 2020 Workshop

#link("http://github.com/mirage/repr") \
Mirage 的类型表示库，带有用于泛型程序设计的组合子。
