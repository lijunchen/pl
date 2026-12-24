#import "../common.typ": *

= 生成器：遍历、迭代与非确定性的 API <oleg-generators>

#note[原文：#link("https://okmij.org/ftp/continuations/generators.html")[Generators: the API for traversal, iteration and non-determinism]，作者最后更新于 2026 年 6 月 8 日。]

#note[相关文章：#link("https://okmij.org/ftp/continuations/parallel-loops.html")[Generators and Parallel Loops]（已收入本文集）；#link("https://okmij.org/ftp/continuations/PPYield/")[Simple Generators v. Lazy Evaluation]（已收入本文集）；#link("https://okmij.org/ftp/Streams.html")[Streams and Incremental Processing]。]

生成器（generator，有时也称迭代器 iterator）抽象的是控制，正如函数抽象的是操作。它的普及花了不少时间：它最早出现于 20 世纪 60 年代初，到 70 年代末已完全成熟，而成为主流只是相对晚近的事。其实，简单版本的生成器真的非常简单：本质上就是一次普通的函数调用。它们甚至可以用 C 来实现——事实上，20 世纪 80 年代确实有一个 C 编译器这样实现过。

生成器起初是遍历链式数据结构的一种 API。到 20 世纪 70 年代中期，人们把它与回溯（一般地说，与非确定性）以及模块化的按需处理联系了起来；到 70 年代末，人们公认它是程序设计语言中最一般的控制构造。同样在 70 年代末，人们还认识到了生成器的简单版本：表达力较弱，但实现起来简单得惊人，不需要任何特殊的运行时。

生成器种类繁多，又与流、协程、遍历、枚举、迭代和非确定性有广泛的联系，也许正因如此，人们才需要一些时间去消化吸收。为了帮助理解，这里我们站在拉取流（对应一般的生成器）和推送流（对应简单的生成器）的瞭望台上，俯瞰生成器的全貌——从遍历到非确定性。

== 起源

生成器是枚举汇集的设施（API），每次给出一个元素。它最早出现在 IPL-V 中，这门语言由 Allen Newell、Cliff Shaw 和 Herbert A. Simon 于 1956 年前后开发。这是第一个具有列表、树等链式数据结构的语言（也是 Lisp 的灵感来源）。

生成器及其理论是在 Alphard 语言中完全成熟的，这个语言由 CMU 的 Mary Shaw 小组于 20 世纪 70 年代中期开发。1975 年，生成器以迭代器之名迁移到了 CLU 语言中。Alphard 和 CLU 都强调数据抽象。可以把生成器看作一种 API，用来#emph[高效地]访问汇集，而又不暴露其实现。Alphard 尤其以开发可验证的可靠软件为目标。要让（Hoare 风格的）证明更简单、更模块化，抽象是必不可少的。既然迭代计算无一例外地要在某个汇集（哪怕简单到只是一个整数范围）的元素上循环，那么把对当前元素的操作（循环体）与取得当前元素（循环控制）分离开来就是合理的。其目标是隐藏汇集的细节，封装枚举的状态，使迭代计算模块化，并且更容易证明它会终止、是正确的。正如 Shaw 等人所写：#emph[生成器对控制的抽象，就如同函数对操作的抽象。]

大约两年后，生成器作为唯一的控制结构出现在程序设计语言 Icon 中。和它的前身 SL5 一样，Icon 是一个采用目标导向求值的非确定性程序设计语言。Icon 中的生成器是一个可以按需产生（或产生不出）多个值的表达式。需求由表达式的上下文决定。我们再次看到了取得（候选）值与消费这些值（可能还要求更多值）之间的分离。生成器隐藏了生成候选值的细节，封装了生成的状态。它代表对一个虚拟汇集的遍历，这个汇集的元素是在枚举过程中按需计算出来的。

不管 Alphard 和 Icon 有多大差别，它们都有一个 `for` 循环，其实现借助一个按需产生从 `i` 到 `j` 的整数的生成器——在 Alphard 中称为 `upto(i,j)`，在 Icon 中写作 `i to j`。

生成器还出现在 20 世纪 70 年代初的许多 AI 语言中，如 SAIL、CONNIVER、QLISP/INTRELISP、POPLER——与回溯、协程以及其他控制设施并存。Icon 的突出之处在于系统地把生成器用作基本的控制结构，回溯和其他控制设施都建立在它之上。

感谢 Richard O'Keefe 向我指出早期的 AI 语言。

关于术语要提醒一句：“生成器”有时也称为“迭代器”（例如在 CLU 中）；它的语义和表达力，以及它是推送式还是拉取式的（见下文），都因程序设计语言而异（以 Python 为例，还因 Python 的版本而异）。

=== 参考文献

Allen Newell and Fred M. Tonge. An Introduction to Information Processing Language V. Communications of the ACM, v3, N4, 1960, pp. 205-211 \
Allen Newell, Ed. IPL-V Programmers Reference Manual. RAND Corporation, 1963

Mary Shaw, William A. Wulf and Ralph L. London. Abstraction and verification in Alphard: defining and specifying iteration and generators. \
Communications of the ACM, v20, N8, pp. 553-564. August 1977

Barbara Liskov. A History of CLU. \
MIT LCS Technical Report 561. April 1992. Section 3.10. Iterators.

Ralph E. Griswold. An Overview of the Icon Programming Language; Version 9. March 2, 1996. Section 2.2. Generators. #link("http://www.cs.arizona.edu/icon/docs/ipd266.htm")

Daniel G. Bobrow and Bertram Raphael. New Programming languages for AI research. Xerox Palo Alto Research Center Report CSL-73-2. August 20, 1973 \
#link("http://www.bitsavers.org/pdf/xerox/parc/techReports/CSL-73-2_New_Programming_Languages_For_AI_Research.pdf")

== 推送与拉取

要把握生成器的种种样貌，一个好办法是区分推送（push）与拉取（pull），本节就来讲解这一区分。这一区分也与流处理相关：毕竟，流也是一种遍历的 API。本节集中讨论生成器的语义；熟悉的 `yield` 和 `for` 语法放在后文“for–yield 接口”一节讨论。

推送生成器是“主动的”：它自己遍历汇集，对遇到的每个元素调用用户提供的函数，即“访问者”（visitor）。相反，拉取生成器只在有人要时，才提供下一个元素（或报告没有元素了）。推送生成器封装了遍历循环，而使用拉取生成器时，必须由程序员来写循环，一次次地拉取生成器。我们将会看到，常与生成器联系在一起的 `yield`／`for` 循环接口，用推送生成器或拉取生成器都能实现。

=== 推送生成器

前面已经说过，推送生成器自己驱动对汇集的遍历，依次对汇集的每个元素调用用户提供的函数——“访问者”。可以说，生成器把元素推送给访问者。例如 Scheme 中的 `for-each` 函数，或 OCaml 中的 `iter` 函数：

```ocaml
        val List.iter : ('a -> unit) -> 'a list -> unit
        val Array.iter : ('a -> unit) -> 'a array -> unit
```

（序列 `Seq`、字符串、集合以及 OCaml 的其他所有容器也都有 `iter` 函数。）

因此，推送生成器具有如下类型（其中 `'a` 是元素的类型）：

```ocaml
        type 'a push_gen = ('a -> unit) -> unit
```

所有的容器（在 OCaml 中如此，其他许多语言也类似）都已经提供了这个类型的操作。也可以为新引入的容器，或者为可以看作容器的东西，编写自己的生成器。例如，枚举从 `lo` 到 `hi`（含两端）的整数范围的生成器 `upto lo hi`：

```ocaml
        let upto (lo:int) (hi:int) : int push_gen = fun visitor ->
          for i = lo to hi do visitor i done
```

这个生成器枚举整数范围，却不把它具体地构造出来，也就是说，只用常量内存。它里面确实有一个循环。下面是一个用法示例，借自一本老手册：枚举这个范围，打印每个元素的平方。

```ocaml
        upto 1 5 (fun i -> Printf.printf "%d squared is %d\n" i (i*i))
```

这让你想起了什么吗？

一个更有意思的例子（同样借自那本老手册，此后许多教程都用过）是遍历一棵在节点中存放值的二叉树。

```ocaml
        type label = int
        type tree = Leaf | Node of label * tree * tree
```

代码再直白不过了：实际上，它就是中序遍历的规格说明本身：

```ocaml
        let rec inorder (t:tree) : label push_gen = fun visitor ->
          match t with
            | Leaf -> ()
            | Node (label, left, right) ->
                inorder left visitor;
                visitor label;
                inorder right visitor
```

要访问一棵树，就按所需的顺序访问左分支、节点的值和右分支。

从访问者函数的类型 `'a -> unit` 应当能看清楚，调用它纯粹是为了它的副作用。一个清楚的例子是累加器，它积累或汇总遍历到的元素。例如，下面的函数把所有元素收集到一个列表中（这对编写测试等很有用）。

```ocaml
        let to_list (g:'a push_gen) : 'a list =
          let l = ref [] in
          g (fun i -> l := i :: !l); List.rev !l
```

生成器的一个显著优点是，组合或调整现有的生成器，就能轻松得到新的生成器：生成器易于组合。可以写出一整套生成器操作的库。例如，

```ocaml
        let map : ('a -> 'b) -> 'a push_gen -> 'b push_gen = fun f g -> fun visitor ->
          g (f >> visitor)

        let filter (pred:('a -> bool)) (g:'a push_gen) : 'a push_gen = fun visitor ->
          g (fun i -> if pred i then visitor i)

        let append (g1:'a push_gen) (g2:'a push_gen) : 'a push_gen = fun visitor ->
          g1 visitor; g2 visitor

        let cartesian (g1:'a push_gen) (g2:'b push_gen) : ('a*'b) push_gen =
          fun visitor ->
            g1 (fun i -> g2 (fun j -> visitor (i,j)))
```

这里 `>>` 是从左到右的函数复合。`append` 的代码清楚得无以复加。操作 `cartesian` 演示了嵌套：嵌套的循环。所有这些代码展示的都是常量空间的处理。其中没有列表之类大小可变的中间数据结构：当前元素立即得到处理，而不是先藏起来留待以后处理。这就是所谓的“融合”（fusion），在生成器中它是自动的。

由于推送生成器自己驱动枚举，要提前终止，就需要从访问者向遍历循环提供某种反馈——在最简单的情形下，就是非局部退出，如异常或 goto 等。例如，下面的函数从汇集中取出第一个元素（如果有的话）。（Alphard 在 1977 年就已经有这样的语言构造了。）

```ocaml
        let first_opt : type a. a push_gen -> a option = fun g ->
          let exception Found of a in
          match g (fun i -> raise (Found i)) with
            | exception Found x -> Some x
            | _ -> None
```

操作 `take n`（把遍历限制在前 `n` 个元素）与之类似；实现起来有点微妙（留作练习）。下面是一个测试示例：

```ocaml
        let [1;2;4] =
          upto 1 10 |> filter (fun x -> x mod 3 <> 0) |> take 3 |> to_list
```

其中 `|>` 是 OCaml 中的管道操作符：参数写在左边的函数应用。为了确认对整数范围的枚举确实提前终止了，我们在管道中插入一步：每个元素最初发出时就把它打印出来。

```ocaml
        let [1;2;4] =
          upto 1 10 |> map (fun i -> Printf.printf "emitted %d\n" i; i) |>
          filter (fun x -> x mod 3 <> 0) |> take 3 |> to_list
```

最后一个有意思的例子（受 Icon 教程的启发）是检查两个汇集是否有共同的元素（如果有，就返回它）。

```ocaml
        let common (g1:'a push_gen) (g2:'a push_gen) : 'a option =
          cartesian g1 g2 |> filter (fun (x,y) -> x = y) |> map fst |> first_opt

        let (Some 4) = common (upto 4 10) (inorder tree1)
```

这就是所谓的嵌套循环连接（当然不是连接汇集的最优方式，但作为例子不错）。和前面一样，很容易确认，一旦找到共同的元素，对两个汇集的遍历都会终止。

我们无法（轻易地）为推送生成器实现的操作是 `zip`：见下文的讨论。

从推送生成器的类型（以及所有的代码）已经可以看出，推送生成器是高阶函数：它接受一个访问者函数作为参数。因此，程序设计语言必须在某种程度上支持把函数作为参数传递。不过，并不需要完全支持一等函数（包括返回函数或把函数赋给可变变量）。不逃逸的闭包，或者向下传递函数——就像老的 Algol 68 中的过程传递，或现代 C++ 中的 lambda 抽象——就够了。因此，推送生成器不需要任何特殊的运行时、堆分配或垃圾回收。它们可以编译到单个标准栈上，甚至可以用 C 来实现（后面会讨论）。

推送生成器执行其访问者函数，纯粹是为了它的副作用，而不是为了它的值；甚至不指望访问者返回任何值。生成器同样什么也不返回。很容易想到一些推广：让访问者返回一个值，再把这些值汇总起来，例如在某个幺半群中；或者让一个显式的状态贯穿访问者，最后返回最终状态。后一种变体通常称为“左折叠”（left fold）。例如，对数组有：

```ocaml
        val Array.fold_left : ('acc -> 'a -> 'acc) -> 'acc -> 'a array -> 'acc
```

=== 拉取生成器

拉取生成器是一个对象，表示汇集遍历的当前状态：它有一个取得当前元素的方法或属性，还有一个推进遍历的方法，通常叫 `next` 之类的名字；如果枚举尚未结束、因而 `current` 属性有效，`next` 就返回 `true`。我们刚才描述的，是 20 世纪 70 年代的程序设计语言（Alphard）中的生成器——碰巧它也就是当今 .NET 中的 `IEnumerator` 接口。（Alphard 的生成器一旦成功构造就是有效的，而 .NET 的枚举器得先调用一次 `next`，即 `MoveNext`。）Alphard 的生成器还带有前置条件、后置条件和不变式，以便验证循环。拉取生成器也会让人想起 C 中的 FILE i/o：一个 `FILE` 句柄，以及基本操作 `feof` 和 `fgetc`。或者让人想起输出状态机：`next` 就是状态转移函数。

在有 option 类型的语言中，拉取生成器的接口可以简化为单个方法，称之为 `read`，它返回当前元素（如果有的话），并推进遍历（如果可能的话）。形式地说，生成器接口由下面的签名描述：

```ocaml
        module type pull_gen_imperative = sig
          type e                                (* 元素类型 *)
          type h                                (* 生成器的类型：“句柄” *)
          val  h : h                            (* 句柄本身 *)
          val read : h -> e option
        end
```

对 OCaml 来说更方便的是一个等价但非破坏性的接口：`read` 方法不修改句柄，而是连同元素一起返回新的句柄值，它代表遍历的下一个状态。

```ocaml
        module type pull_gen = sig
          type e
          type h
          val  h : h
          val read : h -> (e * h) option
        end
        type 'a pull_gen = (module pull_gen with type e = 'a)
```

我们还定义了类型 `'a pull_gen`，用来指称这个接口的实现。

枚举从 `lo` 到 `hi`（含两端）的整数范围的拉取生成器 `upto lo hi` 具有如下形式：

```ocaml
        let upto (lo:int) (hi:int) : int pull_gen =
          (module struct
            type e = int
            type h = int
            let  h = lo
            let read i = if i <= hi then Some (i, i+1) else None
          end)
```

它与引入生成器的那篇 Alphard 论文中的代码几乎相同（语法上的天壤之别不算）。

打印整数范围内各数平方的例子，现在必须包含一个循环：推送生成器自己运行，而拉取生成器必须被反复轮询，即拉取。

```ocaml
        let module M = (val upto 1 5) in
        let rec loop h = match M.read h with
            | None -> ()
            | Some (i,h) ->
                Printf.printf "%d squared is %d\n" i (i*i);
                loop h
        in loop M.h
```

每次都写这样一个循环很烦人；因此，值得定义一个操作，用拉取生成器完成整个遍历：

```ocaml
        let every : type a. a pull_gen -> (a -> unit) -> unit = fun (module M) ->
          fun visitor ->
            let rec loop h = match M.read h with
              | None -> ()
              | Some (i,h) -> visitor i; loop h
            in loop M.h
```

这个类型应当看着眼熟；事实上，它可以写成

```ocaml
        val every : 'a pull_gen -> 'a push_gen
```

因此，操作 `every` 构造性地证明了：每个拉取生成器都可以转换为推送生成器。

第二个贯穿始终的例子，即二叉树的中序遍历，用拉取生成器写出来是这样的：

```ocaml
        let rec inorder (tree:tree) : label pull_gen =
          (module struct
            type e = label
            type frame = V of label | T of tree
            type h = frame list
            let h = [T tree]
            let rec read : frame list -> (label * frame list) option = function
              | [] -> None
              | T Leaf :: t -> read t
              | V i :: t -> Some (i,t)
              | T (Node (i, left, right)) :: t ->
                  T left :: V i :: T right :: t |> read
          end)
```

也许有人会说，这段代码（读上几遍之后）也很清楚；但代码更多了，这一点无可争辩。

拉取生成器和推送生成器一样可以组合；同样可以构建拉取生成器组合子的库，例如：

```ocaml
        let map : type a b. (a -> b) -> a pull_gen -> b pull_gen =
          fun f (module M) ->
            (module struct
              include M
              type e = b
              let read h = match M.read h with Some (i,h) -> Some (f i,h) | _ -> None
            end)

        let append : type a. a pull_gen -> a pull_gen -> a pull_gen =
          fun (module M1) (module M2) ->
            (module struct
              type e = a
              type h = (M1.h, M2.h) Either.t
              open Either
              let h = Left M1.h
              let rec read = function
                | Left h1 -> begin match M1.read h1 with
                    | Some (i,h1) -> Some (i, Left h1)
                    | None -> read (Right M2.h)
                end
                | Right h2 -> begin match M2.read h2 with
                    | Some (i,h2) -> Some (i, Right h2)
                    | None -> None
                end
            end)
```

融合同样是自动的。与推送生成器的组合子作一比较，就很能说明问题，尤其是 `append`。（`cartesian` 原则上虽然也能实现，但要管理两个生成器的状态，笨拙得连想都不愿去想。这留给勇敢的读者作为挑战。）

用拉取生成器提前终止很简单：做完了，就不再拉取。（不过，释放资源是另一个问题。）

```ocaml
        let first_opt : type a. a pull_gen -> a option = fun (module M) ->
          M.read M.h |> Option.map fst
```

操作 `take` 也很直截了当，不再微妙，只是有些笨重。

与推送生成器不同，拉取生成器能做并行循环，即 zip：并排遍历两个汇集。

```ocaml
        let zip : type a b. a pull_gen -> b pull_gen -> (a*b) pull_gen =
          fun (module M1) (module M2) ->
            (module struct
              type e = a*b
              type h = M1.h * M2.h
              let h = (M1.h,M2.h)
              let read (h1,h2) = match (M1.read h1, M2.read h2) with
                | (Some (i1,h1), Some (i2,h2)) -> Some ((i1,i2),(h1,h2))
                | _ -> None
            end)
```

现在就能确定两个汇集按遍历顺序在何处首次出现不同：这是著名的同边缘问题的一个变体。#footnote[译注　原文作 same-margin problem，指的应是通常所说的 same-fringe problem（同边缘问题）：判断两棵树按顺序排列的叶子是否相同。]

=== 推送与拉取的对比

总结一下，推送生成器和拉取生成器是把对汇集的遍历抽象出来的两种不同方式：可以说，推送生成器是自顶向下的，拉取生成器是自底向上的。二者都抽象了遍历，都有自动的融合。比较前两节的代码会注意到，推送生成器一般没那么累赘；其代码更清楚、更短（性能也应当更好）。使用拉取生成器时，遍历的状态是“摊开的”，更难维护，也更难推理。拉取生成器给人一种“里外翻转”的感觉（后面会看到，这个类比比乍看之下更为贴切）。

用拉取生成器提前终止要简单得多。两种生成器都支持嵌套，但只有拉取生成器支持 zip，即以每个元素常量的处理代价并排枚举多个汇集。

拉取生成器需要某种“句柄”或者说对象的概念——表示遍历状态的值。它在用户代码中被传来传去，本意是线性地使用——但大多数程序设计语言都没有强制这一点的机制。句柄可能长时间保持可达（存活），它的资源也就跟着存活。资源泄漏是拉取生成器挥之不去的问题。推送生成器自己完成全部遍历，从开始（分配资源）到结束（释放资源）。资源的生存期是可预测的。

虽然我们没有谈到，但推送生成器与 fold 和 F-代数有关，拉取生成器则与 unfold 和 F-余代数有关。

正如我们已经看到的，每个拉取生成器都可以转换为推送生成器：`every`。反过来就麻烦了：一般需要某种挂起机制（协程、定界控制，这需要运行时的支持）。一个足够一般、足够多态的推送生成器可以不借助定界控制和运行时支持而转换为拉取生成器；然而，每个元素的空间和时间开销就不再是常量了。

==== 参考文献

#link("https://okmij.org/ftp/meta-programming/strymonas.pdf")[`strymonas.pdf`]（614K） \
POPL 2017 论文，第 3 节。讲解推送式与拉取式流处理

Mary Shaw, William A. Wulf and Ralph L. London. Abstraction and verification in Alphard: defining and specifying iteration and generators. \
Communications of the ACM, v20, N8, pp. 553-564. August 1977

#link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds: A library of fold transformers]（已收入本文集的《流与增量处理》）

#link("https://okmij.org/ftp/Haskell/Iteratee/")[Iteratee]（已收入本文集的《增量的多层输入处理与汇集枚举》）：增量式的多层输入处理与汇集枚举

#link("https://okmij.org/ftp/continuations/generators.ml")[`generators.ml`]（17K） \
完整的 OCaml 代码

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#enumerator-stream")[Towards the best collection traversal interface]（已收入本文集的《增量的多层输入处理与汇集枚举》）

== for–yield 接口

一提到“生成器”，人们总会想到 `for` 和 `yield`。这两个构造是使用生成器最常见的方式——在某些语言中是唯一的方式。

回想一下推送生成器：它接受一个访问者函数，依次把它应用于遍历到的每个元素。下面重复一下前面的例子，它用生成器 `upto lo hi` 枚举一个整数范围；访问者打印出整数及其平方。

```ocaml
        upto 1 5 @@ fun i ->
          Printf.printf "%d squared is %d\n" i (i*i)
```

我们把它与普通的 for 循环对照一下：

```ocaml
        for i = 1 to 5 do
          Printf.printf "%d squared is %d\n" i (i*i)
        done
```

下面两块“语法糖”

```ocaml
        let for_ = Fun.id
        let (let-) = Fun.id
```

（后者是所谓的绑定操作符）让我们能把例子写成

```ocaml
        for_ begin let- i = upto 1 5 in
          Printf.printf "%d squared is %d\n" i (i*i)
        end
```

这不只是形似 for 循环。for 循环#emph[就是]生成器的一次应用（语带双关）。#footnote[译注　application 既指函数应用，又指“用途、应用”。]能把 for 循环写成生成器的应用，正是当初在 Alphard 中引入现代生成器的原因。把枚举封装为生成器，循环就模块化了：更容易编写，而对 Alphard 来说，也更容易形式地推理。古老而熟悉的 for 循环记法能如此优雅地扩展到任意的遍历，这一定深深吸引了 CLU 的开发者。正因如此，他们把生成器（改名为迭代器）及与之配套的 for 循环记法定为他们语言中唯一的迭代构造。（据 Liskov 说，生成器最吸引人的特性，是封装了遍历而又不暴露汇集的实现。抽象是 CLU 的卖点。）

Alphard 中的生成器是拉取式的；CLU 中的是推送式的。for 循环记法对两者都适用。用拉取生成器写我们的例子时，`for_` 就不是恒等函数，而是 `every`（即拉取到推送的转换器）。

作为 for 记法一个稍有意思些的例子，我们重新实现求两个汇集的共同元素。在前面“推送生成器”一节中，这个例子是用组合子风格写的，重复如下：

```ocaml
        let cartesian (g1:'a push_gen) (g2:'b push_gen) : ('a*'b) push_gen =
          fun visitor ->
            g1 (fun i -> g2 (fun j -> visitor (i,j)))
        let common (g1:'a push_gen) (g2:'a push_gen) : 'a option =
          cartesian g1 g2 |> filter (fun (x,y) -> x = y) |> map fst |> first_opt
```

用 for 记法，代码是这样的：

```ocaml
        let common (g1:'a push_gen) (g2:'a push_gen) : 'a option =
          with_break @@ fun break ->
          for_ begin let- i = g1 in
          for_ begin let- j = g2 in
          if i = j then break i
          end
          end
```

其中 `with_break` 封装了一个非局部退出（借助一个局部异常）。用非局部退出来终止生成器，最早也出现在 CLU 中。

顺便提一句，Alphard 不仅引入了借助生成器的一般 for 循环，还引入了所谓的 `first` 循环，用来找出遍历中第一个满足给定条件的元素。这一构造在递归函数论中很突出。然而，几乎没有哪个语言把它作为语法提供。

=== yield

`yield` 已成为生成器最容易辨认的标志。它几乎从一开始就伴随着生成器。Alphard 没有 yield。生成器必须写成显式的状态机，就像我们在前面“拉取生成器”一节中所做的那样。CLU 借用生成器时，把它从拉取式简化为推送式，并第一次引入了 `yield` 来帮助编写生成器。灵感来自 Simula 67 的协程。（Icon 有一个类似的形式，称为 `suspend`，借自 SL5，同样受到 Simula 协程的启发。）CLU 表明，`yield` 可以高效地编译为一次普通的函数调用。（据 Liskov 回忆，CLU 的开发者之一 Russ Atkinson 在访问 CMU 的 Mary Shaw 小组、了解了生成器之后，在从匹兹堡飞往波士顿的飞机上就把这一切都搞定了。）

随着时间的推移，以 `yield` 为标志的生成器传播到了其他语言中。Python 从 2.2 版起就有了生成器和关键字 `yield`。下面这个例子引自 David Mertz 的 Charming Python 专栏文章，是一个优雅而堪称典范的生成器。

```python
        >>>> # A recursive generator that generates Tree leaves in in-order.
        >>> def inorder(t):
        ...     if t:
        ...         for x in inorder(t.left):
        ...             yield x
        ...         yield t.label
        ...         for x in inorder(t.right):
        ...             yield x
```

谈论协程和挂起，可能会让 `yield` 听起来像魔法：需要特殊的编译器支持和特殊的运行时。不过，让我们回想一下前面“推送生成器”一节中用普通 OCaml 写的 `inorder` 生成器，把变量 `visitor` 改个名字（再插入一点恒等的语法糖）：

```ocaml
        let rec inorder (t:tree) : label push_gen = fun yield ->
          match t with
            | Leaf -> ()
            | Node (label, left, right) ->
                for_ begin let- x = inorder left in
                     yield x end;
                yield label;
                for_ begin let- x = inorder right in
                     yield x end
```

我想无须多加评论了。

为了再演示一下 `yield` 在构建和组合生成器时的便利，我们定义 `commons`，返回由生成器 `g1` 和 `g2` 所代表的两个汇集的全部共同元素。

```ocaml
        let commons (g1:'a push_gen) (g2:'a push_gen) : 'a push_gen = fun yield ->
          for_ begin let- i = g1 in
          for_ begin let- j = g2 in
          if i = j then yield i
          end
          end
```

==== 参考文献

David Mertz. Charming Python: Iterators and simple generators. \
Autodidact, Gnosis Software, Inc. September 2001

Barbara Liskov. A History of CLU. \
MIT LCS Technical Report 561. April 1992. Section 3.10. Iterators.

#link("https://okmij.org/ftp/continuations/generators.ml")[`generators.ml`]（17K） \
完整的 OCaml 代码
