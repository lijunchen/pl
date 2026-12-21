#import "../common.typ": *

= 广度优先标号 <oleg-bfn>

#note[原文：#link("https://okmij.org/ftp/Algorithms/BFN.html")[Breadth-first labeling]，作者最后更新于 2020 年 4 月 11 日。]

#note[相关文章：本文集所收的《通用 zipper：遍历的上下文》。]

Chris Okasaki 在他那篇如今颇为知名的 ICFP 2000 论文中写道，广度优先标号是一个有趣的玩具问题，它暴露了也许是大多数函数式程序员共有的一个盲点。结果发现，盲点还不止一个。这个问题之所以常常浮上我的心头，还有个人交往方面的原因。

== 预备知识：表上的编号、标号与累积映射

主要问题虽然是关于树的，但它在表上就可以描述清楚，也容易理解。我们先回顾表上几个常见的（以及不那么常见的）操作，下文会一直用到它们。

最基本、最熟悉的表操作之一是映射，在 OCaml 标准库 `List` 中定义为

```ocaml
        val map : ('a -> 'b) -> 'a list -> 'b list
```

它变换一个表而保持其形状（即长度），用给定的映射函数 `'a->'b` 来变换元素。对元素的变换只取决于元素的值：映射函数应当是纯的。无论如何，把映射函数应用于各个表元素的顺序明确地留作未指定。

下一个重要的操作，有人称之为“访问”；OCaml 标准库 `List` 称它为

```ocaml
        val iter : ('a -> unit) -> 'a list -> unit
```

它依次访问参数表的每个元素，应用给定的（有效应的）函数 `'a -> unit`。这回应用的顺序是指定的：严格按照表的顺序。

`List` 库还定义了左折叠，即累积遍历（也称为“reduce”）：

```ocaml
        val fold_left : ('z -> 'a -> 'z) -> 'z -> 'a list -> 'z
```

它可以看作访问的“纯函数式”接口。确实，这两个操作可以相互实现，表明它们是同一个算法的两副面孔：

```ocaml
        let iter : ('a -> unit) -> 'a list -> unit = fun f l ->
          fold_left (fun _ x -> f x) () l

        let fold_left : ('z -> 'a -> 'z) -> 'z -> 'a list -> 'z = fun f z l ->
          let zr = ref z in iter (fun x -> zr := f !zr x) l; !zr
```

`iter` 中隐含的状态（或者说“堆”）传递，在左折叠接口中变成了显式的。

Okasaki 所说的“编号”（numbering），是这样一种操作：它接受一个容器，构建一个同样形状的新容器，其中每个元素都换成它在某种遍历（访问）顺序中的序号。对表而言，这个操作的签名是：

```ocaml
        val list_num : int -> 'a list -> int list
```

其中第一个参数设定第一个元素的序号。人们也可能想保留原来的元素，把它们与序号配对

```ocaml
        val list_lab : int -> 'a list -> (int * 'a) list
```

我们把这样的操作称为“标号”（labeling）。例如，`list_lab 101 [2;3;5;7;11]` 应当返回 `[(101,2);(102,3);(103,5);(104,7);(105,11)]`。还可以把标号进一步推广，用作标号的不只是连续的整数，而可以是任何流或足够长的表。

以上所有操作都是一个一般操作的实例：累积映射，或称“有状态的”映射。在有效应的面貌下，它把一个（有效应的）变换器严格按顺序应用于表的每个元素，把结果收集到输出表中——在 Haskell 中这称为 `mapM`：

```ocaml
        let rec map_accum' : ('a -> 'b) -> 'a list -> 'b list = fun f -> function
            | []   -> []
            | h::t -> let h' = f h in h'::map_accum' f t
```

纯函数式的版本把状态传递显式地写出来。映射函数以状态（累积量）为第一个参数，返回最终的累积量以及映射的结果：

```ocaml
        let rec map_accum : ('z -> 'a -> ('z*'b)) -> 'z -> 'a list -> ('z*'b list) = fun f z -> function
            | []   -> (z,[])
            | h::t -> let (z,h') = f z h in let (z,t') = map_accum f z t in (z,h'::t')
```

编号和标号都是累积映射的特例。例如：

```ocaml
        let ilabeling : int -> 'a -> int * (int*'a) = fun z x -> (z+1,(z,x))

        let list_lab : int -> 'a list -> (int * 'a) list = fun z l ->
          map_accum ilabeling z l |> snd
```

（这个特定的累积变换器 `ilabeling` 会在下面许多例子中出现。）其他操作也可以用 `map_accum` 来表达，例如与一个足够长的表做 zip。可惜累积映射没有得到应有的重视，标准库中也不常提供。

正如 `iter` 和 `fold_left` 一样，`map_accum` 和 `map_accum'` 也可以相互实现。例如：

```ocaml
        let map_accum : ('z -> 'a -> ('z*'b)) -> 'z -> 'a list -> ('z*'b list) = fun f z l ->
           let zr = ref z in
           let l' = map_accum' (fun x -> let (z,b) = f !zr x in zr := z; b) l in
           (!zr,l')
```

因此，可以把前面纯的 `map_accum` 代码看作这样得来的：在上面的代码中内联 `map_accum'`，再把 `zr` 的传递“推演”出来，最终消解掉变更。

用有效应的 `map_accum'` 来实现“纯的”接口 `map_accum`，是我们将遵循的模式。只要状态最终能被妥善封装，我们并不回避有状态的代码。显式传递状态的“纯函数式”实现（如原来的 `map_accum`）并没有把状态从算法中消除，只是让代码充斥着显式的状态传递。在内部函数中使用可变状态，能让我们专注于算法中有意思的部分。

== 问题

总的目标是在树上按广度优先的遍历顺序实现编号、标号——一般地说，累积映射。

考虑一棵叶子和结点上都带有 `'a` 类型值的二叉树——例如，用下面的 OCaml 数据类型表示：

```ocaml
        type 'a tree = Leaf of 'a | Node of 'a * 'a tree * 'a tree
```

`Leaf` 和 `Node` 我们都称为树结点。下面是一棵示例树，其载荷是整数：

```ocaml
        let tree1 =
          Node (1, Node (2, Leaf  3,
                            Node (4,  Leaf 5,
                                      Leaf 6)),
                   Node (12,Node (14, Leaf 15,
                                      Leaf 16),
                            Leaf 13))
```

问题是写出树上的累积映射，或者说有效应的映射：

```ocaml
        val bfa' : ('a -> 'b) -> 'a tree -> 'b tree
        val bfa  : ('z -> 'a -> 'z*'b) -> 'z -> 'a tree -> ('z*'b tree)
```

它广度优先地遍历树，依次把载荷变换器应用于每个树结点的值，最后返回变换后的、形状相同的树。此外，整个变换的运行时间应当与树的大小成线性关系。这是问题最一般的表述，涵盖了前面考虑过的所有较简单的变体。

由于 `bfa'` 和 `bfa`（就像前面的 `map_accum'` 和 `map_accum` 一样）可以相互表达，只需实现其中一个即可。（可以变换有效应的 `bfa'` 的代码，显式地传递累积量，从而得到没有变更的 `bfa`。也可以满足于把状态封装在表面上纯的 `bfa` 内部。）

读者不妨停下来，自己试着写写 `bfa` 或 `bfa'`。至少也应当试着实现更简单的深度优先累积映射。

累积映射的一个例子是标号：对于我们的示例树 `tree1`，`bfa ilabeling 101 tree1` 应当产生下面这棵树

```ocaml
        Node ((101, 1), Node ((102, 2), Leaf  (104, 3),
                                        Node ((105, 4),  Leaf (108, 5),
                                                         Leaf (109, 6))),
                        Node ((103, 12),Node ((106, 14), Leaf (110, 15),
                                                         Leaf (111, 16)),
                                        Leaf  (107, 13)))
```

本文推导并比较几种解法：有变更的和没有变更的，严格的和惰性的，有些在 Okasaki 的论文中描述过，有些则没有。

=== 参考文献

Chris Okasaki: Breadth-first numbering: lessons from a small exercise in algorithm design \
ICFP 2000, #link("http://doi.org/10.1145/351240.351253")[doi:10.1145/351240.351253] \
提出（较简单的）编号问题并给出几种解法的原始论文。该论文所用的树数据类型只有 `Node` 带载荷值，叶子不带值。

#link("https://okmij.org/ftp/Algorithms/bfn.ml")[`bfn.ml`]（17K） \
本文所附的完整 OCaml 代码

== 为什么有意思

这个问题虽是玩具，却并不显然。累积映射是访问与重建的合体。访问（遍历）一棵树，无论深度优先还是广度优先都很容易；重建则是深度优先容易得多。确实，看看下面这个树映射函数：它深度优先地遍历一棵树并重建它。多亏了结构递归，代码清楚得无以复加。

```ocaml
        let rec tree_map : ('a -> 'b) -> 'a tree -> 'b tree = fun f -> function
          | Leaf x       -> Leaf (f x)
          | Node (x,l,r) -> Node (f x, tree_map f l, tree_map f r)
```

广度优先遍历虽然也很直接，却不是结构递归的。（用 Gibbons 和 Jones 的话说：“深度优先遍历顺着树的纹理走，广度优先遍历则逆着纹理走。”）我们来仔细看看它，因为它以后会有用。

与 `List.iter` 相对应的，是按广度优先顺序遍历一棵树，对每个访问到的载荷值执行一个有效应的操作：

```ocaml
        val bfi : ('a -> unit) -> 'a tree -> unit
```

广度优先地遍历树 `Node (x,l,r)` 时，先访问 `x`，再访问 `l` 的根，然后是 `r` 的根，然后是由 `l` 和 `r` 的孩子构成的序列中各棵树的根，依此类推。显然，我们需要一个更一般的操作：广度优先地遍历一个树的序列（或者说森林）：

```ocaml
        val bfi_forest : ('a -> unit) -> 'a tree list -> unit
```

下面是这些操作的第一个实现，我们称之为“分层方法”：

```ocaml
        let rec bfi_forest : ('a -> unit) -> 'a tree list -> unit = fun f -> function
           | []     -> ()
           | forest ->
              let () = List.iter (function Leaf x | Node (x,_,_) -> f x) forest in
              map_concat (function Leaf _ -> [] | Node (_,l,r) -> [l;r]) forest |>
              bfi_forest f

        let bfi : ('a -> unit) -> 'a tree -> unit = fun f t -> bfi_forest f [t]
```

也就是说，要广度优先地遍历森林中的树，先访问各棵树的根，然后“砍掉树根”，把剩下的枝条按顺序组成一个新的森林，再遍历它。对于我们的示例树，`bfi (Printf.printf "%d ") tree1` 打印出 `1 2 12 3 4 14 13 5 6 15 16`。

这段代码是为了易于理解而写的，不是为了效率。尽管如此，它在渐近意义上是最优的：遍历所需时间与树的大小成线性关系。显然可以把对 `forest` 的多次遍历融合起来，使之提速一倍。

在考虑这样的融合时，人们会注意到 `bfi_forest` 同时处理两个森林，分别表示当前层（根所在的层）和下一层（孩子所在的层）。我们从森林中取出一棵树，访问它的根，再把它的孩子（如果有的话）加入第二个森林。如果用表（后进先出的数据结构）来表示森林，那么以逆序累积第二个森林会更方便。等到转去访问它的时候，再把它排成正确的顺序。总之，我们得到下面这个同样是线性的算法：

```ocaml
        let rec bfi_forests :
            ('a -> unit) -> 'a tree list * 'a tree list -> unit = fun f -> function
          | ([],[])   -> ()
          | ([],next) -> bfi_forests f (List.rev next,[])
          | (Leaf x::t,next)       -> f x; bfi_forests f (t,next)
          | (Node (x,l,r)::t,next) -> f x; bfi_forests f (t,r::l::next)

        let bfi : ('a -> unit) -> 'a tree -> unit = fun f t -> bfi_forests f ([t],[])
```

一对顺序相反的表，是众所周知的队列的纯函数式实现。这不奇怪：在 `bfi_forests` 中很容易看出教科书上那个用树的队列做广度优先遍历的算法：访问队首那棵树的根，把它的孩子枝条推入队列的另一端。也可以先写出 `bfi_forests`（我们称之为“队列方法”），再通过“成批地”访问所有的根，推导出前面的“分层方法”。

不过，我更愿意把一对顺序相反的表看作 Huet 的 zipper，而不是队列。过程 `bfi_forests` 在源森林上拉动 zipper，同时累积出新的森林。

访问的纯函数式面貌是（左）折叠，用前面的 `bfi` 实现起来轻而易举（这再次说明，访问与折叠只是同一遍历过程的两种接口）：

```ocaml
        let bf_fold_left : ('z -> 'a -> 'z) -> 'z -> 'a tree -> 'z = fun f z t ->
          let zr = ref z in
          bfi (fun x -> zr := f !zr x) t;
          !zr
```

无论用 `bfi` 的分层实现还是队列实现，都可以把“堆传递”推演进 `bfi` 中，从而消除变更。`bf_fold_left` 的这种无变更实现留给读者作为练习（不过请参看所附代码）。

=== 参考文献

Jeremy Gibbons and Geraint Jones: The under-appreciated unfold. IFCP 1998, #link("http://doi.org/10.1145/291251.289455")[doi:10.1145/291251.289455]#footnote[译注　“IFCP”应为 ICFP，原文如此。下文同一条目也是这样。] \
这篇论文用 fold、unfold 和长 zip 推导出基于分层的遍历。我们的分层方法 `bfi_forest` 在函数式的设定下也出现在其中，那是 Bernhard Möller 大约在 1993 年告诉两位作者的。

== 朴素的解法

第一个解法显然很笨，而且由于使用了变更，（在某些人眼里）是该受谴责的。它显然也是正确的，并且具有所要求的时间复杂度。

```ocaml
        let bfa'_naive : ('a -> 'b) -> 'a tree -> 'b tree = fun f t ->
          let t' = tree_map (fun x -> (ref None,x)) t in
          bfi (fun (rf,x) -> rf := Some (f x)) t';
          tree_map (fun ({contents = Some b},_) -> b) t'
```

既然广度优先地重建一棵树很复杂（事实上，我们还根本没有尝试过），那就深度优先地构建树——这是大致的思路。说得详细些：

+ 深度优先地给树结点编号。新分配的引用单元的地址就是这样的唯一结点标识；
+ 广度优先地遍历树，计算出一个映射，把结点标识关联到（尚待构建的）结果树中的载荷；
+ 最后，再深度优先地遍历一遍树，构建形状相同的结果，并用上述映射确定每个结点的载荷。

这样表述之后，`bfa'_naive` 就可以不用变更来写——只要用适当的数据结构来表示那个映射，时间复杂度就能保持。

顺带一提，`bfa'_naive` 实质上对树做了三遍处理——这在其他解法中也会经常看到。

朴素的解法虽然看起来低人一等，却会以一种曲折的方式重新回到我们面前。眼下，先来看看可以称为“经典”的解法。

== 借助队列/zipper 的广度优先标号

当我们硬着头皮考虑广度优先地重建树时，就出现了另一组解法。我们已经写出了广度优先访问的代码：`bfi` 和 `bf_fold_left`——事实上有两个版本，分别用分层方法和队列方法。能否设法调整这些代码，使之不仅访问一个树枝，还返回一个形状相同的新树枝？

先看 `bfi` 的队列实现。回想“为什么有意思”一节，其中关键的数据结构是树森林的 zipper（一对树森林）

```ocaml
        type 'a forest_zipper = 'a tree list * 'a tree list
```

关键的操作是

```ocaml
        val bfi_forests : ('a -> unit) -> 'a forest_zipper -> unit
```

它遍历 zipper，用给定的函数依次访问每个结点。要把访问变成重建（映射），我们需要具有如下签名的操作：

```ocaml
        val bfa_forests : ('a -> 'b) -> 'a forest_zipper -> 'b forest_zipper
```

它应当接受一个（可能有效应的）映射函数，按广度优先的顺序把它应用于 zipper 所表示的森林，返回重建后的森林的 zipper。需要保持的关键不变式是：返回的 zipper 与输入的 zipper 形状相同（也就是说，除了树结点载荷的差别之外，两个 zipper 必须相等）。

我们来看看能否调整 `bfi_forests` 的代码，得到保持所需不变式的 `bfa_forests`。结果相当容易：

```ocaml
        let rec bfa_forests : ('a -> 'b) -> 'a forest_zipper -> 'b forest_zipper = fun f -> function
          | ([],[])   -> ([],[])
          | ([],next) -> let (next',[]) = bfa_forests f (List.rev next,[]) in
                         ([],List.rev next')
          | (Leaf x::t,next) ->
              let v = f x in
              let (t',next') = bfa_forests f (t,next) in
              (Leaf v::t',next')
          | (Node (x,l,r)::t,next) ->
              let v = f x in
              let (t',r'::l'::next') = bfa_forests f (t,r::l::next) in
              (Node (v,l',r')::t',next')
```

不变式得以保持，这一点应当是清楚的（简单的归纳即可）。映射函数 `f:'a->'b` 按广度优先顺序应用，这一点也很清楚（毕竟 `bfa_forests` 只是 `bfi_forests` 的一个变体）。时间复杂度是线性的（相对于输入 zipper 中所有树的大小），这也不难看出。事实上，算上两次 `List.rev`，代码实际上把 zipper 中所有树的结点遍历了三遍。不过，树数据结构中的每个构造子只被检查一次。

所要的 `bfa'` 是一个简单的包装

```ocaml
        let bfa' : ('a -> 'b) -> 'a tree -> 'b tree = fun f t ->
          let ([t'],[]) = bfa_forests f ([t],[]) in t'
```

它的正确性由 `bfa_forests` 的不变式得出。

这实质上就是 Okasaki 的 ICFP 2000 论文图 3 中给出的基于队列的解法（队列实现为一对表）。`bfa'` 中的可变状态很容易通过让流的状态贯穿其中而消除，Okasaki 的代码实质上就是这么做的（Okasaki 考虑的是更简单的广度优先编号问题，在那里状态的贯穿可以换成对初始编号的调整）。

Okasaki 强调，这种基于队列的解法出人意料地少见：他把这个问题拿去问过许多人，只有另外一个人给出了这个解法。这个解法如此少见，确实令人惊讶：对我们来说，它作为标准广度优先遍历的一个简单变体，是自然而然地出现的。

=== 参考文献

Chris Okasaki: Breadth-First Numbering: An Algorithm in Pictures \
#link("http://okasaki.blogspot.com/2008/07/breadth-first-numbering-algorithm-in.html") \
用图解释基于队列的算法

== 基于分层的解法

我们转向基于分层的广度优先访问，把它修改成广度优先的树重建（映射）。

回想“为什么有意思”一节，其中关键的数据结构是树森林（树的表），关键的操作是

```ocaml
        val bfi_forest : ('a -> unit) -> 'a tree list -> unit
```

要把访问变成重建（映射），我们需要具有如下签名的操作：

```ocaml
        val bfa_forest : ('a -> 'b) -> 'a tree list -> 'b tree list
```

它应当接受一个（可能有效应的）映射函数，按广度优先的顺序把它应用于森林，返回重建后的、形状相同的森林。

修改 `bfi_forest` 以得到 `bfa_forest`，与队列/zipper 方法中一样直截了当：

```ocaml
        let rec bfa_forest : ('a -> 'b) -> 'a tree list -> 'b tree list = fun f -> function
          | [] -> []
          | forest ->
              let payload' = map_accum' (function Leaf x | Node (x,_,_) -> f x) forest in
              let next     = map_concat (function Leaf _ -> [] | Node (_,l,r) -> [l;r]) forest in
              let next'    = bfa_forest f next in
              rebuild (forest,payload',next')

        and rebuild : 'a tree list * 'b list * 'b tree list -> 'b tree list = function
          | ([],[],[]) -> []
          | (Leaf _::t, v::payload, children) ->
              Leaf v :: rebuild (t,payload,children)
          | (Node _::t, v::payload, l::r::children) ->
              Node (v,l,r) :: rebuild (t,payload,children)
```

我们先映射森林中各棵树的根，算出结果森林中树根的载荷。然后计算由孩子枝条组成的森林 `next`，并映射它，得到 `next'`。最后重建树，用的是映射后的根载荷、映射后的孩子，以及原来的森林（它给出源森林的顶层形状，因而也是结果森林的顶层形状）。因此森林的形状得以保持，这是清楚的。映射函数的应用顺序继承自 `bfi_forest`，是广度优先的，正如所愿。时间复杂度显然也是线性的；树数据结构中的每个构造子被检查三次（不过其中两遍重复的树遍历很容易融合）。

同样，所要的 `bfa'` 是 `bfa_forest` 之上一个更简单的包装。

这实质上就是 Okasaki 的 ICFP 2000 论文中的分层解法（图 5），只是更有章法一些，没有计算长度再除以二之类的取巧做法。因此我们的代码很容易推广到非二叉树。

== 借深度优先实现广度优先

不管对朴素的解法怎么评价，用简单的结构递归来遍历和重建树，这个主意好得不容错过。回想一下，关键在于树结点与它在广度优先遍历顺序中的序号之间的对应——那是通过可变单元，以迂回的方式维持的。我们来更用心地思考一下这种对应。

每个树结点“天然的”标识是它从根出发的路径。路径 `p` 和 `q` 上的广度优先序 `p < q` 定义为

- `length p < length q`，或者
- `length p = length q` 且 `p` 按字典序小于 `q`

这个定义自然地引出了树的一种“广度优先视图”，即层的有序序列

```ocaml
        type 'a bfview = 'a list list
```

一层包含路径长度相同的那些结点的载荷值。视图中的层按路径长度排序：第一层包含树根的载荷（路径长度为 0）；第二层包含树根两个孩子的载荷，依此类推。在一层之内，各值按相应结点路径的字典序排列。

有意思的是，我们可以用结构递归在线性时间内构建 `bfview`，并从 `bfview` 重建树：

```ocaml
        let df_to_bfview : 'a tree -> 'a bfview = fun t ->
          let rec loop : 'a bfview -> 'a tree -> 'a bfview =
          fun (h::lv) -> function
            | Leaf x -> (x::h)::lv
            | Node (x,l,r) ->
                let lvl = loop (if lv = [] then [[]] else lv) l in
                let lvr = loop lvl r in
                (x::h)::lvr
          in
          loop [[]] t |> List.map List.rev
```

仔细看就会发现，内部的 `loop` 几乎就是深度优先的树左折叠。对示例 `tree1` 来说，它的广度优先视图是 `[[1]; [2; 12]; [3; 4; 14; 13]; [5; 6; 15; 16]]`。

重建函数同样是结构递归的，所需时间也是线性的。它需要源树，仅仅是为了给结果提供形状：

```ocaml
        let df_of_bfview : 'a tree -> 'b bfview -> 'b tree = fun t lv ->
          let rec loop : 'b bfview -> 'a tree -> 'b tree * 'b bfview =
          fun ((x::h)::lv) -> function
            | Leaf _ -> (Leaf x, h::lv)
            | Node (_,l,r) ->
                let (l',lvl) = loop lv  l in
                let (r',lvr) = loop lvl r in
                (Node (x,l',r'), h::lvr)
          in
          fst @@ loop lv t
```

内部的 `loop` 实质上是深度优先的树累积映射。不难看出，对所有的 `tree`，`df_of_bfview tree (df_to_bfview tree)` 都等于 `tree`。

最后我们注意到，广度优先的累积映射可以在广度优先视图上轻而易举地完成：

```ocaml
        let bfview_map_accum : ('z -> 'a -> 'z*'b) -> 'z -> 'a bfview -> ('z*'b bfview) = fun f ->
          map_accum (map_accum f)
```

把上面三个函数复合起来，就得到所要的 `bfa`：

```ocaml
        let bfa : ('z -> 'a -> 'z*'b) -> 'z -> 'a tree -> ('z*'b tree) = fun f z t ->
          df_to_bfview t |> bfview_map_accum f z |> (fun (z,lv) -> (z, df_of_bfview t lv))
```

这正是朴素的 `bfa'_naive` 的本质：复合的三个部分对应于 `bfa'_naive` 代码中的三行。它毕竟一点也不笨。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/BFN.hs")[`BFN.hs`]（5K） \
一个精神相近的基于分层的解法，用 Haskell 写成（2009 年 7 月 20 日）

Jeremy Gibbons and Geraint Jones: The under-appreciated unfold. IFCP 1998, #link("http://doi.org/10.1145/291251.289455")[doi:10.1145/291251.289455] \
这篇论文用#emph[右]折叠和 unfold 给出了计算 `'a bfview`（该论文中称为“levels”）的其他方法。这些优美的刻画虽然效率较低，但可以（借助累积量传递和去森林化）变换成看上去与我们的 `df_to_bfview` 颇为相像的东西。

== 惰性的解法

琢磨上一节的 `bfa`，人们不禁会想：`bfview_map_accum` 和 `df_of_bfview` 能否融合？能否在重建树的同时对各层做累积映射？可以——只要我们以某种方式知道 `bfview` 中每一层的初始累积量。在下面的代码中，这些初始值收集在一个 `'z list` 中：第一个元素是访问并重建根时所用的累积量；第二个元素是访问并重建根的孩子时所用的起始累积量，依此类推。

```ocaml
        let rec bf_tree_accum : ('z -> 'a -> 'z*'b) -> 'z list -> 'a tree -> ('z list * 'b tree) =
         fun f (z::zs) -> function
           | Leaf x -> let (z',b) = f z x in (z'::zs, Leaf b)
           | Node (x,l,r) ->
               let (z',b) = f z x in
               let (zsl,l') = bf_tree_accum f zs  l in
               let (zsr,r') = bf_tree_accum f zsl r in
               (z'::zsr, Node (b,l',r'))
```

这个函数看上去确实像树上某种特殊的累积映射。累积映射还真是一再出现，不是吗？

要真正使用 `bf_tree_accum`，我们需要 `bfview` 每一层的初始累积量构成的表。读者不妨停下来想想如何计算它。

我们在贯穿全文的例子 `bfa ilabeling 101`（给 `tree1` 标号）上做个小实验。这棵树有四层；每层的初始标号必须是 `[101; 102; 104; 108]`。把这个表作为 `bf_tree_accum` 的参数，`bf_tree_accum ilabeling [101; 102; 104; 108] tree1` 的结果就是所要的标好号的树，以及每层最终累积量构成的表。那个表是 `[102; 104; 108; 112]`。仔细看：结果表去掉最后一个元素，恰好就是参数表的尾部。据 Jeremy Gibbons 说，这是 Geraint Jones 最初的发现。事后看来这是显然的：遍历一层所得的最终累积量，就是下一层的初始累积量。因此，传给 `bf_tree_accum` 的 `'z list` 参数实质上就是该函数自己的结果。人们会想到“打结”（tying the knot）。

剩下的是技术细节。我们需要 OCaml 的 `Lazy` 模块所提供的延迟计算，以及语法形式 `lazy exp`，它返回一个 `'a Lazy.t` 类型的值而不对表达式 `exp` 求值。对这样挂起的表达式的求值由 `Lazy.force : 'a Lazy.t -> 'a` 强制进行。延迟计算可以（在不强制它们的情况下）用下面的函数来变换：

```ocaml
        let lfmap : ('a -> 'b) -> 'a Lazy.t -> 'b Lazy.t =
          fun f x -> lazy (f (Lazy.force x))
```

回馈给 `bf_tree_accum` 的累积量序列必须是一个“惰性”流，它的尾部可能还没有算出来：

```ocaml
        type 'a lstreamv = Cons of 'a * 'a lstream
         and 'a lstream  = 'a lstreamv Lazy.t
```

几个组合子有助于处理惰性值和流：

```ocaml
        val lfst  : ('a * 'b) Lazy.t -> 'a Lazy.t
        val llfst : ('a Lazy.t * 'b) Lazy.t -> 'a Lazy.t
        val lsnd  : ('a * 'b) Lazy.t -> 'b Lazy.t
        val lhd   : 'a lstream -> 'a Lazy.t
        val ltl   : 'a lstream -> 'a lstream
        val lcons : 'a Lazy.t -> 'a lstream -> 'a lstream
```

它们的类型说明了它们应该做什么。

下面是针对累积量的惰性流调整过的 `bf_tree_accum`：

```ocaml
        let rec bfa_lazy' : ('z -> 'a -> 'z*'b) -> 'z lstream -> 'a tree -> 'z lstream * 'b Lazy.t tree =
          fun f zs -> function
            | Leaf x -> let zb = lfmap (fun z -> f z x) (lhd zs) in
                        (lcons (lfst zb) (ltl zs), Leaf (lsnd zb))
            | Node (x,l,r) ->
                let zb = lfmap (fun z -> f z x) (lhd zs) in
                let (zsl,l') = bfa_lazy' f (ltl zs) l in
                let (zsr,r') = bfa_lazy' f zsl r in
                (lcons (lfst zb) zsr, Node (lsnd zb,l',r'))
```

用 OCaml（与 Haskell 不同，它在类型中区分延迟计算）可以清楚地看出：结果树的骨架是及早计算的，而载荷值是惰性计算的。

下面的代码打上了结

```ocaml
        let bfa_lazy : ('z -> 'a -> 'z*'b) -> 'z -> 'a tree -> 'b tree = fun f z t ->
          let rec zst = lazy (bfa_lazy' f (lcons (lazy z) (llfst zst)) t) in
          Lazy.force zst |> snd |> tree_map Lazy.force
```

签名稍有出入：返回最终累积量有点麻烦，留作练习。

这就是广度优先标号的惰性解法（的一般形式），它是 Jones 和 Gibbons 早在 1990 年代初发现的。如今这个解法常常用 Haskell 来展示。Haskell 版本虽然优雅，却遮蔽了数据流，隐藏了内存开销（我们的 `'a tree` 数据类型是完全严格的，没有隐藏的 thunk，可以紧凑地排布在内存中）。

=== 参考文献

Geraint Jones and Jeremy Gibbons. Linear-time breadth-first tree algorithms: An exercise in the arithmetic of folds and zips. Technical Report No. 71, University of Auckland, 1993. (aka IFIP Working Group 2.1 working paper 705 WIN-2) \
#link("http://www.cs.ox.ac.uk/publications/publication2363-abstract.html")

#link("https://okmij.org/ftp/Haskell/BFNLazy.hs")[`BFNLazy.hs`]（2K） \
我在稍有不同的设定下对这个惰性算法的重新发现（2009 年 9 月 8 日）

== 结论

Okasaki 在论文中强调的“盲点”，是函数式程序员首先想到的总是表，而忽视了队列等其他数据结构。也许正因如此，广度优先遍历（以及后来的广度优先标号）的分层实现结果占了压倒性的多数。另一个盲点，Okasaki 的论文没有提到，是对变更的势利态度。隐式的“堆传递”（变更）与显式的堆/状态传递，只是同一个算法的不同面貌。经验表明，在大项目中，隐式的东西太多通常是有害的——不只变更如此，惰性求值、重载和宏也是如此。但这并不是放弃这些便利（或建立在它们之上的抽象）的理由。把状态传递抽象掉、专注于遍历的机制，使我们能同样轻松地运用队列方法或分层方法，并看出它们与 zipper 的联系。认真对待那个朴素而“肮脏”的解法，使我们认识到广度优先的累积遍历可以是结构递归的。最后，我们希望累积映射能得到更多的关注和重视。

== 尾声

我参加了 ICFP 2000。Chris Okasaki 在宣读那篇给出解法的论文之前几天，向听众提出了他的挑战：试着实现广度优先编号。我想了一整晚，想出一个基于跳表的算法。第二天早上我把它讲给 Chris Okasaki 听，他说：“我相信你，它能行。不过这是我听到过的最复杂的解法。”

在 ICFP 2009 上，不知怎么在与穆信成（Shin-Cheng Mu）的交谈中谈起了这个问题。他问起惰性的解法——当晚晚些时候我就想出来了。第二天我把它讲给他听，顺便讲了当年给 Chris Okasaki 看我那个复杂解法的故事，结果穆信成也记得那一幕。我们那时就见过面，只是彼此都不知道。（穆信成在他的个人博客上讲述过这件事。）

同样是在 ICFP 2009 上，我向 Doaitse Swierstra 提起我的惰性广度优先编号。“当然了，”他高声说道——随即在餐巾纸上写下了我这个解法的属性文法表述，并画出了数据流。原来，广度优先标号是 Doaitse Swierstra 最喜欢的问题，用来展示属性文法的威力。Doaitse Swierstra 有着深刻的直觉。我们将深深地怀念他。
