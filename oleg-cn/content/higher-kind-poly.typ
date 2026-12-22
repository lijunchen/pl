#import "../common.typ": *

= 有界的高阶 kind 多态 <oleg-higher-kind-poly>

#note[原文：#link("https://okmij.org/ftp/ML/higher-kind-poly.html")[Higher-kinded bounded polymorphism]，作者最后更新于 2026 年 7 月 3 日。]

#note[相关文章：本文集所收的《代数》《类型类的实现与理解》。]

高阶 kind 多态——对一个类型#emph[构造子]作抽象，稍后再给它提供参数——常常是需要的：用来表达汇集上的泛型操作，或者嵌入有类型的 DSL，特别是以 tagless-final 风格嵌入。通常，被抽象的类型构造子不是任意的，而是必须实现某个特定的接口（例如抽象的序列）——即所谓的有界多态。

OCaml 不直接支持高阶 kind 多态：OCaml 的类型变量取值范围是类型而不是类型构造子，类型构造子不应用于正确个数的参数就不能出现在类型表达式中。尽管如此，高阶 kind 多态在 OCaml 中是可以表达的——事实上，有好几种或多或少有些笨拙的方式。其中不那么笨拙的方式尤其鲜为人知，一再被人重新发现。本页总结了表达高阶 kind 多态（偶尔也包括规避它）的各种方式。它们收集自多年来的学术论文和 caml-list 上的邮件——并经过调整以融入本文的叙述，解释也有所不同。

== 引言

“多态抽象类型，正如函数抽象值。高阶 kind 多态更进一步，同时抽象类型和类型构造子，正如高阶函数同时抽象一阶值和函数。”——Yallop 和 White（FLOPS 2014）如是写道。

这段极为简洁的概括值得展开说说，以演示（有界的）高阶 kind 多态是如何出现的。这里引入的例子贯穿全页。

对数求和在实践中经常出现；从具体的数中抽象出来，就得到一个函数——一个可以一致地施加于任何数的汇集（表）的操作：

```ocaml
        let rec sumi : int list -> int = function [] -> 0 | h::t -> h + sumi t
```

我们还可以进一步对 `0` 和操作 `+` 作抽象，后者本身就是一个函数（可以说是一个带参数的值）。结果是一个高阶函数：

```ocaml
        let rec foldi (f: int->int->int) (z: int) : int list -> int =
            function [] -> z | h::t -> f h (foldi f z t)
```

对比如说浮点数的表作折叠，过程也类似，所以我们可以再作一次抽象——这回不是对值，而是对类型 `int`，把它换成一个类型变量：

```ocaml
        let rec fold (f: 'a->'a->'a) (z: 'a) : 'a list -> 'a =
            function [] -> z | h::t -> f h (fold f z t)
```

这样就得到了多态函数：它所描述的操作可以一致地施加于各种类型的表。操作 `f` 和值 `z` 可以收集到一个带参数的记录中

```ocaml
        type 'a monoid = {op: 'a->'a->'a; unit: 'a}
```

于是前面的 `fold` 变成

```ocaml
        let rec foldm (m: 'a monoid) : 'a list -> 'a =
            function [] -> m.unit | h::t -> m.op h (foldm m t)
```

把 `foldm` 用于一个具体的、类型为 `t list` 的表时，类型变量 `'a` 被实例化为这个表的元素类型 `t`。不过，这个类型并不是完全任意的：必须存在一个值 `t monoid`，作为参数传给 `foldm`。我们说，类型 `t` 必须（至少）实现/支持 `'a monoid` 接口；`t monoid` 值则是 `t` 确实如此的见证。因此，`foldm` 中的多态是#emph[有界的]。

#emph[习题]：如果 `'a monoid` 真的描述一个幺半群，那么 `op x unit = x` 成立。利用这个恒等式，写出 `foldm`（及其后续变体）的一个更优的版本。

文件、字符串、数组、序列——都可以用同样的方式折叠。任何汇集只要支持解构操作，就是可折叠的；解构操作告诉我们汇集是否为空，或者给出它的一个元素和序列的其余部分。人们很想再作一次抽象——这回不是对 `int` 或 `int list` 这样的普通类型，而是对 `list` 这样的类型构造子——并引入

```ocaml
        type ('a,'F) seq = {decon: 'a 'F -> ('a * 'a 'F) option}
```

这是假想中的 OCaml：类型变量 `'F`（名字是大写的）要实例化的不是类型，而是单参数的类型构造子：用术语说，它具有#emph[高阶 kind] `* -> *`，而不是类型以及 `'a` 这类普通类型变量的普通 kind `*`。因此，记录 `seq` 是高阶 kind 多态的。于是函数 `foldm` 推广为

```ocaml
        let rec folds (m: 'a monoid) (s: ('a,'F) seq) : 'a 'F -> 'a = fun c ->
            match s.decon c with None -> m.unit | Some (h,t) -> m.op h (folds m s t)
```

同样，`'F` 不是用随便哪个类型构造子来实例化，而只能用那些我们能为之找到值 `('a,'F) seq` 的类型构造子；因此 `folds` 表现出#emph[有界的高阶 kind] 多态。

可惜，OCaml 中不可能有高阶 kind 的类型变量。下一节解释原因。再往后几节讲在 OCaml 中可以怎么做。有好几种替代方案。在其中一些方案里，最终的结果看上去几乎与上面想象的高阶 kind 多态代码一模一样。

== 为什么 OCaml 不直接支持高阶 kind 多态

OCaml 不支持高阶 kind 的类型变量。Yallop 和 White 的 FLOPS 2014 论文（第 1.1 节）解释了原因：一言以蔽之，类型别名。为完整起见，我们在这里复述他们的解释，并有所修改。

考虑下面两个模块：

```ocaml
        module Tree = struct
          type 'a t = Leaf | Branch of 'a t * 'a * 'a t
        end

        module TreeA : dcont = struct
          type 'a t = ('a * 'a) Tree.t
        end
```

这里，`'a Tree.t` 是一个数据类型：一个新的类型，与所有其他已有类型都不同。另一方面，`'a TreeA.t` 是一个别名：正如其声明所说，它等于一个已有的类型，即 `('a * 'a) Tree.t`。

假设 OCaml 有 `* -> *` 这种高阶 kind 的类型变量，比如上一节假想的 `'F`。类型检查归根结底是求解/检查类型等式，比如 `'a 'F = 'b 'G`。如果高阶 kind 的类型变量的取值范围只是#emph[数据类型]构造子，解就很容易：`'a = 'b` 且 `'F = 'G`：数据类型是新的，因而只等于它自己。Haskell 中就是这种情况。为了确保只有数据类型构造子才能代入高阶 kind 的类型变量，Haskell 编译器会跟踪类型别名，甚至跨越模块边界。Haskell 的模块系统相当简单，所以这样的跟踪不成问题。

相比之下，ML 的模块系统是复杂精巧的。它有函子、签名等等，而且大量依赖类型别名，例如：

```ocaml
        module F(T: sig type 'a t  val empty: 'a t end) = struct
          type 'a ft = 'a T.t
        end
```

如果我们禁止把类型别名代入高阶 kind 的类型变量，就会严重限制表达能力。例如，上面的 `'a ft` 是一个类型别名；因此 `F(Tree).ft` 不能代入高阶 kind 的类型变量，尽管人们可能觉得 `F(Tree).ft` 和可以代入的 `Tree.t` 是一回事。#footnote[译注　原文两处均误作 `F(TRee)`。]

另一方面，如果允许把类型别名代入高阶 kind 的类型变量，`'a 'F = 'b 'G` 与 `'a = 'b, 'F = 'G` 之间的等价就不成立了。事实上，考虑 `(int*int) 'F = int 'G`。这个方程现在有解：`'F = Tree.t` 且 `'G = TreeA.t`。像 `'a TreeA.t` 这样带参数的类型别名是类型函数，而像 `int TreeA.t` 这样的类型表达式是这些函数的应用，展开为别名声明的右边，并把 `'a` 代换为 `int`。因此，有了类型别名，类型等式问题就成了高阶合一问题，而后者是不可判定的。

=== 参考文献

Jeremy Yallop and Leo White: Lightweight higher-kinded polymorphism. FLOPS 2014.

== 用函子表示高阶 kind 函数

OCaml 虽然不支持高阶 kind 的类型变量，高阶 kind 多态却并非不可能。还有别的方式可以用类型构造子作参数：首先想到的就是模块系统的（函子）抽象。不过它相当啰嗦和笨拙。我们来看一看。

现在我们把前面“引言”一节末尾那段假想的高阶 kind 多态 OCaml 代码，用真正的 OCaml 重写——可以说是把层次从项层提升到模块层。假想的记录

```ocaml
        type ('a,'F) seq = {decon: 'a 'F -> ('a * 'a 'F) option}
```

变成模块签名

```ocaml
        module type seq_i = sig
          type 'a t                                (* 序列类型 *)
          val decon : 'a t -> ('a * 'a t) option
        end
```

它把 OCaml 不支持的高阶 kind 类型变量 `'F` 表示为一个普通的类型构造子 `t`（类型常量）。`seq_i` 的不同实现（例如下面的 `ListS`）各自以自己的方式实例化 `'a t`；因此 `t` 实际上确实起着变量的作用。假想的高阶 kind 多态函数

```ocaml
        let rec folds (m: 'a monoid) (s: ('a,'F) seq) : 'a 'F -> 'a = fun c ->
            match s.decon c with None -> m.unit | Some (h,t) -> m.op h (folds m s t)
```

变成以签名 `seq_i` 为参数的函子：

```ocaml
        module FoldS(S:seq_i) = struct
          let rec fold (m: 'a monoid) : 'a S.t -> 'a = fun c ->
            match S.decon c with None -> m.unit | Some (h,t) -> m.op h (fold m t)
        end
```

我们得到了想要的东西：对序列的抽象。要用它来定义其他高阶 kind 多态函数，比如对序列求和的 `sums`，我们同样需要函子。可以说，函子是有传染性的。

```ocaml
        module SumS(S:seq_i) = struct
          open S
          open FoldS(S)
          let sum : int t -> int = fold monoid_plus
        end
```

最后是实例化和使用高阶 kind 多态函数的一个例子：对一个表求和。首先我们需要表的 `seq_i` 实例：即表是序列的见证。

```ocaml
        module ListS = struct
          type 'a t = 'a list
          let decon = function [] -> None | h::t -> Some (h,t)
        end
```

再把它传给函子 `SumS`：

```ocaml
        let 6 =
          let module M = SumS(ListS) in M.sum [1;2;3]
```

所附代码给出了另一个例子：用同一个 `SumS` 对数组求和，数组也可以做成序列。

因此，在这种方法中，所有高阶 kind 多态函数都是函子，这就导致了啰嗦、别扭和样板代码。例如，我们甚至不能把 `SumS` 的应用写成 `SumS(ListS).sum [1;2;3]`；而必须使用上面那个啰嗦的表达式。

=== 参考文献

#link("https://okmij.org/ftp/ML/HKPoly_seq.ml")[`HKPoly_seq.ml`]（11K） \
完整代码，含测试和其他例子

== Yallop 和 White 的轻量级高阶 kind 多态

也许出人意料的是，高阶 kind 多态总可以归约为普通的多态，Yallop 和 White 的 FLOPS 2014 论文巧妙地证明了这一点。他们把自己的方法解释为去函数化。这里我们复述这一方法，并换一种方式来解释。

再来考虑类型 `'a list`。它是一个带参数的类型：`'a` 是元素的类型，`list` 是汇集的名字：可以说是“基本名”。元素类型与基本名的组合可以用别的方式表达，例如表达为 `('a,list_name) app`，其中 `('a,'b) app` 是某个固定的类型，`list_name` 是给出基本名的普通类型。两种表示是等价的，这一事实由双射来见证：

```ocaml
        inj: 'a list -> ('a,list_name) app
        prj: ('a,list_name) app -> 'a list
```

下面是一种实现方式。首先，我们引入专门的“配对”数据类型。它是可扩展的，以便我们按需定义任意多的配对。

```ocaml
        type ('a,'b) app = ..
```

对于 `'a list`，有：

```ocaml
        type list_name
        type ('a,'b) app += List_name : 'a list -> ('a,list_name) app
```

在这种情形下，双射 `'a list <-> ('a,list_name) app` 是：

```ocaml
        let inj x = List_name x and
        let prj (List_name x) = x
```

这两个函数确实互为逆函数。

#emph[习题]：其实，上面的 `inj` 和 `prj` 互为逆函数，并不是那么显然。这需要一个附加条件，在我们的情形中它是满足的。请把它表述出来。

在多态表的这种新表示 `('a,list_name) app` 中，基本名 `list_name` 是普通的（kind 为 `*` 的）类型。对它作抽象是直截了当的：换成一个类型变量即可。因此，对基本名的多态就是普通的多态。于是，我们可以写出想要的、对序列多态的 `folds`，与前面“引言”一节末尾的假想代码几乎一字不差：

```ocaml
        type ('a,'n) seq = {decon: ('a,'n) app -> ('a * ('a,'n) app) option}

        let rec folds (m: 'a monoid) (s: ('a,'n) seq) : ('a,'n) app -> 'a = fun c ->
            match s.decon c with None -> m.unit | Some (h,t) -> m.op h (folds m s t)
```

我们不写 `'a 'F`，而写 `('a,'n) app`。仅此而已。在其他高阶 kind 函数中使用 `folds` 也是直截了当的，就好像它是一个普通的多态函数（它实际上就是）：

```ocaml
        let sums s c = folds monoid_plus s c
         (* val sums : (int, 'a) seq -> (int, 'a) app -> int = <fun> *)
```

类型标注不是必需的：类型推断能够胜任。下面是一个使用的例子，对一个表求和：

```ocaml
        let list_seq : ('a,list_name) seq =
          {decon = fun (List_name l) ->
           match l with [] -> None | h::t -> Some (h,List_name t)}

        let 6 = sums list_seq (List_name [1;2;3])
```

仍有一点别扭之处：用户得自己想出像 `list_name` 这样的基本名和像 `List_name` 这样的标签，并确保其唯一性。Yallop 和 White 借助模块系统把这一步自动化了，见本页所附代码，或者 Yallop 和 White 的论文（以及 Opam 包 `higher`）。

本页稍后还会回到 Yallop 和 White 的方法，换一个角度，给出另一种实现。

=== 参考文献

Jeremy Yallop and Leo White: Lightweight higher-kinded polymorphism. FLOPS 2014.

#link("https://okmij.org/ftp/ML/HKPoly_seq.ml")[`HKPoly_seq.ml`]（11K） \
完整代码，含测试和其他例子

== 绕开高阶 kind 多态

有时，高阶 kind 多态可以完全避免：仔细考察一下，可能会发现手头的问题其实并不需要高阶 kind 多态。事实上，我们贯穿全文的例子就是这样的问题。

我们来审视一下序列接口，它既以序列元素的类型为参数，又以序列本身为参数。首先想到的定义（见前面“引言”一节）是下面这样的，但它在 OCaml 中无法照原样写出：

```ocaml
        type ('a,'F) seq = {decon: 'a 'F -> ('a * 'a 'F) option}
```

它有一个特别之处：唯一的操作 `decon` 消耗和产生的序列类型相同，都是 `'a 'F`（即同一种序列，元素类型也相同）。也就是说，`'F` 总是以类型 `'a 'F` 的形式出现，其中 `'a` 是 `seq` 的参数：`'a` 和 `'F` 并不独立变化。因此，这里其实根本没有高阶 kind 多态。序列接口可以简单地写成

```ocaml
        type ('a,'t) seq = {decon: 't -> ('a * 't) option}
```

而 `folds` 的形式#emph[恰好]就是我们想要的：

```ocaml
        let rec folds (m: 'a monoid) (s: ('a,'t) seq) : 't -> 'a = fun c ->
            match s.decon c with None -> m.unit | Some (h,t) -> m.op h (folds m s t)
```

它是普通的多态函数。用它来定义其他这样的对序列多态的函数毫无问题，例如：

```ocaml
        let sums s c = folds monoid_plus s c
        (* val folds : 'a monoid -> ('a, 't) seq -> 't -> 'a = <fun> *)
```

并把它应用于比如说一个表：

```ocaml
        let list_seq : ('a,'a list) seq =
          {decon = function [] -> None | h::t -> Some (h,t)}

        let 6 = sums list_seq [1;2;3]
```

#emph[习题]：在带有高阶 kind 类型变量的假想 OCaml 中，考虑可以“映射”的汇集的接口：

```ocaml
        type ('a,'b,'F) ftor = {map: ('a->'b) -> ('a 'F -> 'b 'F)}
```

现在 `'F` 被应用于不同的类型。这个接口还能用普通的多态表达吗，还是说这里确实需要高阶 kind 多态？

非常仔细地对比高阶 kind 多态的接口 `('a,'F) seq` 和普通多态的 `('a,'t) seq`，可能会注意到后者更大。高阶 kind 接口只描述像 `'a list` 这样的多态序列，而 `('a,'t) seq` 还适用于文件、字符串、缓冲区等等。这样的扩大在这里是受欢迎的：我们可以把同一个 `folds` 应用于结构针对其元素类型作了优化的序列。用 Haskell 的话说，`('a,'t) seq` 对应于“数据族”，这是 Haskell 后来的一个扩展。下面是一个例子，把 `folds` 应用于字符串，它不是多态序列：

```ocaml
        let string_seq : (char,int*string) seq =
          {decon = fun (i,s) ->
            if i >= String.length s || i < 0 then None else Some (s.[i], (i+1, s))}

        let 'c' = folds monoid_maxchar string_seq (0,"bca")
```

因此，对于任何汇集，不论是不是多态的，只要有 `('a,'t) seq` 接口的实现，就可以对它使用 `folds`。我们遇到了一个古老而非常有用的诀窍：把类型扩大，但通过要求能定义 `('a,'t) seq` 这样的“见证”来限制其值的集合。

#emph[习题]：Yallop 和 White 的方法也能处理非多态的汇集。用它来实现 `string_seq`。

=== 参考文献

#link("https://okmij.org/ftp/ML/HKPoly_seq.ml")[`HKPoly_seq.ml`]（11K） \
完整代码，含测试和其他例子

== 代数

贯穿全文的例子，即 `seq` 接口，讲的是序列的解构：用术语说，是关于余代数的。现在我们转向构造：用一组固定的操作构建值，这可以看作一个嵌入式 DSL。对 DSL 实现作抽象就产生了多态。如果嵌入式 DSL 是有类型的，多态就成了高阶 kind 的——这在 tagless-final 风格的 DSL 嵌入中很常见。

这里我们简要复述高阶 kind 多态是如何在 DSL 嵌入中出现的，以及如何把它隐藏起来。关键的想法是初始代数，按定义，它就是对同一签名的任何具体代数的抽象，即对 DSL 实现的抽象。

本节贯穿始终的例子是一个带整数和布尔值的简单程序设计语言：Pierce 的《类型与程序设计语言》（TAPL）第 3 章所用语言的一种方言。下面是 OCaml 中熟悉的 tagless-final 嵌入。语言的文法表示为一个 OCaml 签名：

```ocaml
        module type sym = sig
          type 'a repr
          val int    : int -> int repr
          val add    : int repr -> int repr -> int repr
          val iszero : int repr -> bool repr
          val if_    : bool repr -> 'a repr -> 'a repr -> 'a repr
        end
```

这个语言是有类型的；因此，表示 DSL 项的类型 `'a repr` 以项的类型（`int` 或 `bool`）为索引。签名 `sym` 也定义了 DSL 的类型系统：几乎和 TAPL 中的一样，只是定型规则写得更节省纵向空间。

下面是这个 DSL 的一个示例项：

```ocaml
        module SymEx1(I:sym) = struct
          open I
          let t1 = add (add (int 1) (int 2)) (int 3) (* 中间绑定 *)
          let res = if_ (iszero t1) (int 0) (add t1 (int 1))
        end
```

它写成一个以 `sym` 为参数的函子：DSL 的实现被抽象出来了。这个项对 `sym` 是多态的，因而可以在 DSL 的任何实现中求值。由于 `sym` 含有高阶 kind 的类型 `repr`，这种多态是高阶 kind 的。

刚才介绍的（tagless-final）DSL 嵌入，遵循的是前面“用函子表示高阶 kind 函数”一节描述的方法。下面我们从函子转向普通的项。其实，我们从未真正摆脱函子，只是借助一等模块把它们藏在项里。正如我们所见，像 `SymEx1` 这样类型为 `int` 的 DSL 项，就是函子

```ocaml
        functor (I:sym) -> sig val res : int I.repr end
```

为了对 `int` 作抽象，我们把它包进一个模块

```ocaml
        module type symF = sig
          type a
          module Term(I:sym) : sig val res : a I.repr end
        end
```

然后它可以变成普通的多态类型：

```ocaml
        type 'a sym_term = (module (symF with type a = 'a))
```

这让我们可以把函子 `SymEx1` 表示为一个普通的 OCaml 值：

```ocaml
        let sym_ex1 : _ sym_term =
          (module struct type a = int module Term = SymEx1 end)
```

这里需要类型标注。不过，我们把项的类型写成 `_`，作为模式变量。OCaml 推断出它是 `int`。如果我们有 `sym` 的一个实现，比如模块 `R`，就可以用它来运行这个例子（得到 `sym_ex1` 在 `R` 的解释下的值）：

```ocaml
        let _ = let module N = (val sym_ex1) in
                let module M = N.Term(R) in M.res
```

类型 `'a sym_term` 本身也可以实现签名 `sym`，以一种“同义反复”的方式：

```ocaml
        module SymSelf : (sym with type 'a repr = 'a sym_term) = struct
          type 'a repr = 'a sym_term
          let int : int -> int repr = fun n ->
            let module M(I:sym) = struct let res = I.int n end in
            (module struct type a = int module Term = M end)
          let add : int repr -> int repr -> int repr = fun (module E1) (module E2) ->
            let module M(I:sym) =
              struct module E1T = E1.Term(I) module E2T = E2.Term(I)
                     let res = I.add (E1T.res) (E2T.res)
              end in
            (module struct type a = int module Term = M end)
           ...
        end
```

真是一大串。但写 `sym` DSL 的项变得容易多了，既没有函子，也没有类型标注。前面的 `sym_ex1` 现在可以写成

```ocaml
        let sym_ex1 =
          let open SymSelf in
          let t1 = add (add (int 1) (int 2)) (int 3) in (* 中间绑定 *)
          if_ (iszero t1) (int 0) (add t1 (int 1))
```

它可以像前面那样在 `R` 或其他实现中求值。

用术语说，`SymSelf` 是初始代数：DSL 的一个实现，可以映射到任何其他实现，而且映射是唯一的。这意味着它的项，如 `sym_ex1`，可以在任何 `sym` DSL 实现中求值：它们对 DSL 实现是多态的。

不好的一面是，我们有了 `SymSelf`，它是样板代码的典型：极其平凡而又冗长、却不得不写的代码。好的一面是，写 DSL 项再容易不过了：没有类型标注，没有函子，不用传递实现——也没有明显的多态，无论是高阶 kind 的还是普通 kind 的。而这些项仍然可以在 DSL 的任何实现中求值。

#emph[习题]：把 Yallop 和 White 的方法应用于这个 DSL 例子。提示：Yallop 和 White 论文中的第一个例子，即单子的表示，就是 tagless-final 风格的 DSL 嵌入的一个例子。

=== 参考文献

#link("https://okmij.org/ftp/ML/HKPoly_tf.ml")[`HKPoly_tf.ml`]（13K） \
完整代码，含测试和详细的推导过程

#link("https://okmij.org/ftp/tagless-final/Algebra.html#init")[Initial Algebra]（已收入本文集的《代数》） \
在单类别代数（对应于无类型的 DSL）的情形下，用一等函子构造初始代数

Stephen Dolan: phantom type. 2015 年 4 月 27 日（星期一）12:51:11 +0100 发在 caml-list 上的消息

== 高阶 kind 类型的名字里有什么

现在我们换一个角度，回顾 Yallop 和 White 把高阶 kind 多态归约为普通多态的方法。这即使没有带来新的洞见，至少带来了新的实现。

像 `'a list` 这样的多态类型表示一个类型族，以一个类型（在这个例子中是表元素的类型）为索引。像 `'a 'F` 这样的高阶 kind 类型抽象（其中 `'F` 是高阶 kind 类型变量，在 OCaml 中只是假想的），可以说是对族名的抽象，同时仍然记着索引。下面是实现这种抽象的另一种方式。

考虑存在类型 `exists a. a list`（在 OCaml 中有几种实现方式，只是不能用这里所示的记法。为清晰起见，我们保留这种记法）。这个存在类型现在是普通的、kind 为 `*` 的类型，可以抽象成一个类型变量，比如 `'d`。#footnote[译注　原文此处写作 “rank `*` type”，按上下文应为 kind。]因此，“族名”就是隐藏了索引的族类型。不过，这样就丢失了索引的信息。于是我们把它再附加回去，最终得到类型 `('a,'d) hk`。于是 `(t,exists a. a list) hk` 意在与 `t list` 相同（对任何类型 `t`）。

然而有一个问题：`('a,'d) hk` 是一个大得多的类型。我们需要这样的条件：在 `(t,exists a. a list) hk` 中，索引 `t` 恰好就是我们隐藏在存在量化中的那个——我们需要依赖对，而 OCaml 不支持它。不过，记得那个老诀窍吧：只要我们控制住其值的生产者，确保只构建满足条件的值，类型大一些也无妨。具体地说，我们必须确保产生 `('a,'d) hk` 值的唯一途径，是使用像 `inj: 'a list -> ('a, exists a. a list) hk` 这样的函数，它们暴露的索引与它们隐藏的索引相同。在某个时刻，类型检查器会要求一个证明：就是在实现逆映射 `('a, exists a. a list) hk -> 'a list`、把表从存在量化中取出来的时候。给出这个证明有好几种办法。

最简单的办法是由我们自己担保——对实际产生的所有 `('a,'d) hk` 值，这个条件总是成立，而且我们在某张纸上或某个 `.v` 文件中有这一事实的证明。这就导致了一个异常简单的实现，它什么也不做（它的所有操作都是恒等函数）。

```ocaml
        module HK : sig
          type ('a,'d) hk                       (* 抽象的 *)
          module MakeHK : functor (S: sig type 'a t end) -> sig
            type anyt                           (* 也是抽象的 *)
            val inj : 'a S.t -> ('a,anyt) hk
            val prj : ('a,anyt) hk -> 'a S.t
          end
         end = struct
          type ('a,'d) hk = 'd
          module MakeHK(S:sig type 'a t end) = struct
            type anyt = Obj.t
            let inj : 'a S.t -> ('a,anyt) hk = Obj.repr
            let prj : ('a,anyt) hk -> 'a S.t = Obj.obj
          end
        end
```

所附代码给出了另一种实现，也相当简单，而且不用任何 `Obj` 魔法。

给上一节 DSL 的签名 `sym` 添上假的高阶 kind 类型之后：

```ocaml
        module type sym_hk = sig
          include sym
          include module type of HK.MakeHK(struct type 'a t = 'a repr end)
        end
```

我们就可以把前面的 `SymEx1` 例子写成一个函数（一个项），而不是函子：

```ocaml
        let sym_ex1 (type d) (module I:(sym_hk with type anyt=d)) : (_,d) HK.hk =
          let open I in
          let t1 = add (add (int 1) (int 2)) (int 3) |> inj in (* 中间项 *)
          let res = if_ (iszero t1) (int 0) (add t1 (int 1)) in
          inj res
```

它可以简单地这样求值

```ocaml
        sym_ex1 (module RHK) |> RHK.prj
```

其中 `RHK` 是一个实现 `sym_hk` 的模块。顺带一提，如果 `SHK` 是另一个实现 `sym_hk` 的模块，我们试图写 `sym_ex1 (module RHK) |> SHK.prj`，就会发现 `(int,RHK.anyt) hk` 和 `(int,SHK.anyt) hk` 其实是不同的类型。#footnote[译注　原文两处均误作 `bk`。]`HK` 虽然（在运行时）什么也不做，却确实维护了安全性和可靠性。

=== 参考文献

#link("https://okmij.org/ftp/ML/HKPoly_tf.ml")[`HKPoly_tf.ml`]（13K） \
完整代码，含测试和详细的推导过程

== Modular explicits

刚刚发布的 OCaml 5.5 的一个显著特性，是依赖于模块的函数，又称 modular explicits。这是一个受欢迎的新增特性：它让我们能以最简单的方式表达高秩类型，对有类型的 tagless-final 代码尤其有用。依赖于模块的函数是在 Vivien 等人的论文中引入的，论文指出，它们可以用一等函子来编码（见前面“代数”一节中表示为一等模块的 `symF`）。因此，在某种意义上，modular explicits 以前就有了；然而，论文说，一等函子的编码太重，实际上无法使用。

这里我们演示依赖于模块的函数的另一种轻量而通用的编码，它只用 OCaml 5.0 之前就有的设施。与 OCaml 5.5 的 modular explicits 不同，它也适用于静态时#emph[未知]的模块（这正是一等模块的主要用例和动机）。虽然每个模块需要额外的几个定义，定义和应用我们的依赖于模块的函数，与使用 modular explicits 一样直截了当。最后，我们的编码可以看作 Yallop 和 White 的轻量级高阶 kind 多态的一种更方便的形式。

=== 热身

作为热身，我们先考虑依赖于模块的函数的一个更简单的情形，不涉及高阶 kind。假设我们想美化打印一个集合，其签名为 `Stdlib.Set.S`，由函子 `Set.Make` 生成。（这个例子仿照 OCaml 5.5 发布公告中的 `pp_map` 函数；下文把该公告称为 Ann55。）美化打印器 `pp_set` 接收 `Set.S` 的实现作为参数（即一等模块）：

```ocaml
        type 'a printer = Format.formatter->'a->unit

        let pp_set (module M: Set.S) (pp_elt:'a printer)
                   (ppf:Format.formatter) set =
          if M.is_empty set then Format.fprintf ppf "ø" else
          let pp_sep ppf () = Format.fprintf ppf ",@ " in
          Format.fprintf ppf "@[{@ %a@ }@]"
            (Format.pp_print_seq ~pp_sep pp_elt) (M.to_seq set)
```

可惜，我们得到了（对某些人来说）再熟悉不过的错误：

```
        3 |   if M.is_empty set then Format.fprintf ppf "ø" else
                            ^^^
        Error: The value "set" has type "'a" but an expression
               was expected of type "M.t"
               The type constructor "M.t" would escape its scope
```

确实，上面的 `pp_set` 实质上具有类型

```
        (∃τ.{is_empty: τ→Bool; to_seq: τ→α Seq.t}) →
        α printer → τ printer
```

类型变量 `τ`（代表集合的表示类型）是局部量化的，因而不能在其作用域之外被引用。（语言学家可能会指出，这是驴子照应的一个实例。）我们想要的是类型

```
        ∀τ. {is_empty: τ→Bool; to_seq: τ→α Seq.t} →
        α printer → τ printer
```

Vivien 等人的论文把它称为依赖于模块的函数的类型。（这种抽象类型的表示，最早是 Reynolds 在 1980 年代提出的。）要得到它，只需把它作为类型标注显式地写出来：

```ocaml
        let pp_set (type a tau)
              (module M: Set.S with type elt = a and type t = tau)
              (pp_elt:a printer) (ppf:Format.formatter) (set:tau) =
          (* ……代码与前面相同…… *)
```

如果引入

```ocaml
        type ('a,'t) set = (module Set.S with type elt = 'a and type t = 't)
```

标注就简化了。于是这个例子写作

```ocaml
        let pp_set : type a tau. (a,tau) set -> a printer -> tau printer =
          fun (module M) pp_elt ppf set -> (* ……同前…… *)
```

签名让人一眼就能看出 `pp_set` 在做什么——这正是签名的好处之一：签名不只是、也主要不是写给编译器看的。（这就是为什么我坚持给所有顶层定义都写上签名或显式的类型标注，也许最平凡的那些除外。）

我们可以像 Ann55 的例子中使用 `pp_map` 那样使用 `pp_set`：

```ocaml
        module String_set = Set.Make(String)
        let () =
          let m = String_set.of_list ["Zero"; "Zero"; "One"; "Un"] in
          let pp_str = Format.pp_print_string in
          Format.printf "%a@." (pp_set (module String_set) pp_str) m
```

我们对 modular explicits 的这种演绎，不限于 `String_set` 这样静态已知的模块。例如，

```ocaml
        (* 元素类型为 'e 的抽象集合。实现是抽象的 *)
        type 'e aset = (module Set.S with type elt = 'e)

        let f : unit -> int aset = fun () ->
          if Random.bool () then
            (module Set.Make(Int))
          else
            (module Set.Make(struct type t = int
              let compare x y = - Int.compare x y end))
```

函数 `f` 随机地返回两个不同的 `Set` 实现之一（它们的 `Set.t` 类型互不兼容）。虽然 `f` 的结果在静态时未知，它仍可以毫无问题地作为参数传给 `pp_set`。下面是完整的例子：以集合为中间数据结构，把一个整数表按排好序且无重复的方式打印出来。

```ocaml
        let print_as_set : type a. a aset -> a printer -> a list printer  =
          fun (module M) pp ppf lst ->
            pp_set (module M) pp ppf (M.of_list lst)

        let _ = Format.printf "%a@."
            (print_as_set (f ()) Format.pp_print_int) [1;2;3;1]
```

结果确实是 `{ 1, 2, 3 }` 或 `{ 3, 2, 1 }`，取决于骰子怎么掷。

=== 高秩类型

现在我们用 Vivien 等人论文第 1.5 节的例子来处理高秩类型。给定签名 `S`，定义一个函数 `hof`，它接受 `S` 的一个实现 `M`，并把 `M.f` 应用于某个值：

```ocaml
        module type S = sig type _ t val f : 'a -> 'a t end
        let hof x = fun (module M:S) -> M.f x
```

这样定义的 `hof` 随后被应用于 `S` 的一个实现，即 `List`：

```ocaml
        module List = struct type 'a t = 'a list let f x : _ t = [x] end
        let hoapp = hof 3 (module List)
```

这里的困难在于，`hof` 应当具有类型（与上面的 `pp_set` 类比）

```
        ∀ β (Τ:Type→Type). β → {f: ∀α.α→ α Τ} → β Τ
```

其中 `Τ` 不是类型，而是类型构造子（或者说，是更高的 kind `Type→Type` 的变量）。正如我们在前面“为什么 OCaml 不直接支持高阶 kind 多态”一节中解释过的，OCaml 不支持这样的变量。OCaml 5.5 中的 modular explicits 实际上确实引入了一种形式的高秩类型变量（在特定的上下文中）。因此，在 OCaml 5.5 中，`hof` 和 `hoapp` 正是像上面那样定义的，而 `hof` 实质上具有上面所示的高秩类型。“实质上”一词在这里分量很重：#emph[只有]在应用于像 `List` 这样的已知模块时，`hof` 才具有所示的高秩类型。

=== 高阶 kind 变量与依赖于模块的函数的一种轻量级编码

现在我们来演示，不用 modular explicits，也不用重量级的一等函子编码，就能有效地得到想要的高秩多态类型。我们的编码对任何模块参数都适用，不论它是否静态已知。（只限于静态已知模块的限制很奇怪，实际上破坏了主类型。）

就如其名字所示，像 `list` 或 `S.t` 这样的类型构造子是构造类型的：也就是说，给定某个类型 `e`，`e list` 或 `e S.t` 就是类型——普通的类型，可以用普通的类型变量来命名（参见前面“高阶 kind 类型的名字里有什么”一节）。因此，`Τ:Type->Type` 可以用两个普通的类型变量 `α` 和 `ρ` 以及类型等式约束 `(ρ, α Τ) Type.eq` 来表示。

于是函数 `hof` 将具有类型

```
        ∀ β ρ. β → {∃(Τ:Type→Type). f: ∀α.α→ αΤ; eq: β Τ = ρ} → ρ
```

其中（花括号中的）记录类型就是普通的模块类型。具体地说，用常规的 OCaml 记法，它的类型是

```ocaml
        val hof : 'a -> (module S1 with type e = 'a and type r = 'r) -> 'r
```

其中

```ocaml
        module type S1 = sig
          include S
          type e
          type r
          val eq: (r, e t) Type.eq
        end
```

虽然使用 `Type.eq` 在理论上最令人满意，而且也更快，但换用另一种类型等式见证似乎更方便：双射。

```ocaml
        module type S1 = sig
          include S
          type e
          type r
          (* 见证 e t = r 的双射。它们都是恒等函数 *)
          val unwrap : r -> e t val wrap : e t -> r
        end
```

由于 wrap 和 unwrap 都是恒等函数，它们是通用的：

```ocaml
        module TypeEqu(S:sig type e type r end) = struct
          include S
          let unwrap = Fun.id let wrap = Fun.id
        end
```

于是，在我们的编码中，函数 `hof` 定义为

```ocaml
        let hof (type a b) (x:a) (module M : S1 with type e = a and type r = b) : b =
          M.f x |> M.wrap
```

除了多出来的 `M.wrap`，它与使用 modular explicits 的写法相同。应当把它与依赖于模块的函数的一等函子编码，即 Vivien 等人论文中的例 4，比较一下，后者要多出许多行和定义。

`hof` 的应用也不太复杂，只为 `TypeEqu` 多写一行。

```ocaml
        let hoapp = hof 3 (module struct
          include List
          include TypeEqu(struct type e = int type r = e List.t end)
         end)
```

与 modular explicits 不同，`hof` 可以应用于静态时未知的模块：

```ocaml
        let list (type a) () : (module S1 with type e = a and type r = a list) =
          (module struct
            include List
            include TypeEqu(struct type e = a type r = e List.t end)
         end)

        let hoapp = hof 3 (list ())
```

所附代码展示了如何把我们的编码应用于 Ann55 中的 `pp_map` 例子。

我们这种依赖于模块的函数的轻量级编码，对 tagless-final 方法尤其有益。顺带一提，像 `wrap` 这样的函数在那里会自然地出现：它就是观察函数。

=== 版本

当前版本为 2026 年 6 月。

=== 参考文献

Samuel Vivien, Didier Rémy, Gabriel Scherer. On the design and implementation of Modular Explicits. \
JFLA 2026 – 37es Journées Francophones des Langages Applicatifs, Marie Kerjean; Yannick Zakowski, Jan 2026, Oberbronn, France \
#link("https://hal.science/hal-05428136")

#link("https://okmij.org/ftp/ML/modular_explicits.ml")[`modular_explicits.ml`]（8K） \
本文的完整源代码

John C. Mitchell and Gordon D. Plotkin. Abstract Types Have Existential Type. \
ACM Transactions on Programming Languages and Systems, 1988, v10, N3, pp. 470--502 \
这篇著名的论文引入了如今占主导地位的观点，即把抽象类型看作存在类型。不过，它在第 3.8 节中也提到了用全称类型（以多态记录的形式）编码抽象类型的另一种方式，并将其归功于 Reynolds。依赖于模块的函数就是这种 Reynolds 编码。

#link("https://okmij.org/ftp/meta-programming/index.html#stagingNG")[The Next Stage of Staging]（已收入本文集的《分阶段、程序生成与元程序设计》） \
用抽象类型的 Reynolds 编码，把函子表示为普通函数的一个例子。

#link("https://okmij.org/ftp/ML/tf_higher.ml")[`tf_higher.ml`]（2K） \
把本文介绍的依赖于模块的函数的编码应用于 tagless-final 代码。不再需要函子，代码写起来就更容易了。

== 结论

我们综述了对类型构造子作抽象的各种方式——或者说，在接口涉及多态类型时，编写以接口为参数的项的各种方式。即使语言不直接支持对类型构造子的多态，这种以接口为参数的做法仍然可以实现，方式有：

- 把接口抽象表达为函子抽象；
- 通过在类型构造子与普通类型之间建立双射，把高阶 kind 多态归约为普通多态；
- 把对 DSL 实现的多态隐藏在初始代数后面（如果接口是代数的，在 tagless-final 的 DSL 嵌入中常常如此）；
- 在某些问题中，仔细考察就会发现，其实并不需要高阶 kind 多态。
