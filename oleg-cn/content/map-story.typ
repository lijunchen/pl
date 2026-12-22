#import "../common.typ": *

= 一个时间旅行的故事 <oleg-map-story>

#note[原文：#link("https://okmij.org/ftp/continuations/map-story.html")[A Time-Travel Story]，作者最后更新于 2017 年 7 月 11 日。]

== 引言

这是个真实的故事，有据可查，我本人也牵涉其中。故事讲的是回到过去，做出不同的选择。出人意料的是，一件私事由此曝光：一个被认为绝对安全的秘密。

时间旅行的故事，讲的常常是改变过去带来的惊人后果。这个故事也不例外。它意外地揭露了一个肮脏的把戏，一个谁也看不见的可疑操作。然而……我们还是从头说起。

有一次，我收到一位 Hansei 用户的来信：他的概率程序给出了明显错误的结果。（Hansei 是一个用于 OCaml 概率程序设计的库。它的工作方式是改变过去的选择，并统计各种不同的历史。）他最终把问题追查到库函数 `List.map`：他自己写一个表映射函数，问题就消失了。我很困惑。对表做映射如此简单，bug 根本无处藏身。来信者提到他用的是 Batteries，即那个几乎是标准的 OCaml 替代库。我去 Batteries 的代码库看了源代码，发现了下面这些东西：

=== 版本

当前版本为 2014 年 9 月。

=== 参考文献

Why List.map does not be implemented \
Caml-List 上的讨论串，2014 年 9 月 29 日至 10 月 1 日

#link("https://okmij.org/ftp/kakuritu/Hansei.html")[HANSEI: Embedded Probabilistic Programming]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）

Hayo Thielecke: Using a Continuation Twice and Its Implications for the Expressive Power of call/cc \
Higher-Order and Symbolic Computation, volume 12, April 1999,pp. 47-73. \
更多关于时间旅行带来意外后果的故事。例如，原来即使不改变过去的任何东西，时间旅行也是可以察觉的（见“幂等性假设的反驳”）。

== `List.map` 的小秘密

Batteries 中的 `List.map` 并不是人们所预期的那样……

标准的、熟悉的 `List.map` 函数：

```ocaml
         let rec map : ('a -> 'b) -> 'a list -> 'b list = fun f -> function
         | []     -> []
         | h :: t -> f h :: map f t
```

不是尾递归的。因此它消耗的栈空间与输入表的大小成正比。对很长的表做映射时，程序可能耗尽栈空间（或引起费时的栈重新分配），因为栈通常比堆小得多。

OCaml Batteries 是一个优化得很好的库。它的 `List.map` 是尾递归的，在常量的栈空间中运行。严格说来，这是不可能高效地做到的。秘密就在这里。我们来看看源代码。去掉语法糖之后，它是：

```ocaml
         type 'a mut_list = {
             hd: 'a;
             mutable tl: 'a list
           }

         let map_mut : ('a -> 'b) -> 'a list -> 'b list = fun f -> function
           | []     -> []
           | h :: t ->
               let rec loop dst = function
                 | []     -> ()
                 | h :: t ->
                     let cell = {hd = f h; tl = []} in
                     dst.tl <- Obj.magic cell;
                     loop cell t
               in
               let r = {hd = f h; tl = []} in
               loop r t;
               Obj.magic r
```

函数 `loop` 显然是尾递归的。同样显然的是，这里有魔法。我们来设法理解这段代码——办法是自己把它推导出来。

`List.map` 把输入的一个元素映射为输出的一个元素。它不需要缓冲区，原则上可以在常量空间中工作。不过，它应当保持表的顺序。因此，如果它从输入表的头部取出一个元素，就应当把变换后的结果加到输出表的#emph[末尾]。

```ocaml
         module V1 = struct
           let snoc : 'a -> 'a list -> 'a list = fun x l -> l @ [x]

           let map : ('a -> 'b) -> 'a list -> 'b list = fun f l ->
             let rec loop acc = function
               | []     -> acc
               | h :: t -> loop (snoc (f h) acc) t
             in loop [] l
         end
```

表映射的这个版本 V1 是尾递归的，它依靠 `snoc` 把元素加到表尾。可惜 `snoc` 所需的空间与输入表的大小成正比。我们的目标是让 `snoc` 在常量时间内运行。

为了准备优化，我们把空表的情形分离出来，使 `snoc` 只处理非空表：

```ocaml
         module V2 = struct
           let snoc : 'a -> 'a list -> 'a list = fun x l -> l @ [x]

           let map : ('a -> 'b) -> 'a list -> 'b list = fun f -> function
             | []     -> []
             | h :: t ->
                 let rec loop acc = function
                   | []     -> acc
                   | h :: t -> loop (snoc (f h) acc) t
                 in loop [f h] t
         end
```

接下来我们非常仔细地考察 `map`，看看它真正需要哪些表操作——并把它们抽象到非空表的模块 `NList` 中：

```ocaml
         module type NList = sig
           type 'a t
           val singleton : 'a -> 'a t
           val to_list : 'a t -> 'a list
           val snoc : 'a -> 'a t -> 'a t
         end
```

用 `NList` 来表达，表映射具有下面的一般形式——本页余下的部分都将使用它：

```ocaml
         module ListMap(NL:NList) = struct
           let map : ('a -> 'b) -> 'a list -> 'b list = fun f -> function
             | []     -> []
             | h :: t ->
                 let rec loop acc = function
                   | []     -> NL.to_list acc
                   | h :: t -> loop (NL.snoc (f h) acc) t
                 in loop (NL.singleton (f h)) t
         end
```

普通的表是 `NList` 的一种朴素的实现：

```ocaml
         module NL_list : NList = struct
           type 'a t = 'a list
           let singleton x = [x]
           let to_list x = x
           let snoc x l = l @ [x]
         end
```

`ListMap(NL_list)` 就是前面那个低效的版本 V2。我们来找一个更好的 `NList` 实现。模块化的抽象保证了表示独立性：map 的代码无从知道、也无法依赖某个特定的 `NList` 实现。我们可以自由地改变非空表的表示，让 `snoc` 变得简单。

我们试试技术面试中熟悉的链表：由带可变尾部的链节组成的链（出于历史原因，下面称为 cons 单元）。一个表由链中第一个和最后一个链节构成的对来表示。

```ocaml
         module NL_twocons : NList = struct
           type 'a cons = {hd : 'a; mutable tl : 'a cons option}
           type 'a t = 'a cons * 'a cons

           let new_cell : 'a -> 'a cons = fun x -> {hd=x; tl=None}
           let singleton x = let l = new_cell x in (l,l)

           let to_list (first,_) =
             let rec go = function
               | {hd;tl=Some t} -> hd :: go t
               | {hd;tl=None}   -> [hd]
             in go first

           let snoc x (first, last) =
             let cell = new_cell x in
             last.tl <- Some cell;
             (first,cell)
         end
```

添加到表尾变成了对最后一个 cons 单元中 `tl` 指针的简单变更，让它指向新的单元。可惜，现已最优的 `snoc` 带来的好处，被 `to_list` 抵消了。

要让 `to_list` 也在常量时间内完成，需要一些秘传的知识：

```ocaml
         module NL_magic : NList = struct
           type 'a cons = {hd : 'a; mutable tl : 'a list}
           type 'a t = 'a cons * 'a cons

           let from_cons : 'a cons -> 'a list = Obj.magic

           let new_cell : 'a -> 'a cons = fun x -> {hd=x; tl=[]}

           let singleton x = let l = new_cell x in (l,l)
           let to_list (first,_) = from_cons first

           let snoc x (first, last) =
             let cell = new_cell x in
             last.tl <- from_cons cell;
             (first,cell)
         end
```

结构 `'a NL_magic.cons` 与普通表的 cons 单元 `h :: t` 具有相同的内存布局。因此我们可以在两者之间“强制转换”。（严格说来，从不可变的 `h :: t` 强制转换为 `'a cons` 是不安全的：OCaml 编译器在优化时确实会考虑不可变性。但我们只需要另一个方向，那是安全的。）`NList` 的所有操作都只需常量时间，我们达到了目标。本节开头的 `map_mut` 代码，就是 `ListMap(NL_magic).map` 经过内联和简单优化（这些本可以由编译器来做）之后的结果。

这段代码具有常见的“初始化模式”：一个刚分配的结构有一些未初始化的（在我们这里是设为 `[]` 的）字段，之后通过变更填上。然后这个结构被“冻结”，变成不可变的。操作 `from_cons` 就是这样的“冻结”。只要尚未填好的结构不暴露给别人，只要保持唯一的所有权，这种推迟的原地初始化就是安全的。在我们这里，`'a cons` 是 `NL_magic` 内部的；在 `ListMap(NL_magic)` 之外看不到任何指向它的指针。对私有数据的变更真的是个秘密。然而它还是曝光了。怎么曝光的？

=== 参考文献

#link("https://okmij.org/ftp/continuations/maps.ml")[`maps.ml`]（6K） \
推导过程的完整 OCaml 代码，附有测试。

== 时间旅行与多重世界

时间旅行与多重世界并不是科幻：它是非确定性程序设计的现实。改变过去的选择，即回溯，让我们能统计各种不同的历史。我们故事里的概率程序设计库 Hansei 就是这样工作的。`List.map` 的问题最初就是在那里发现的。Caml-list 上的讨论也用了 Hansei。不过在本文中，我们用一个简单得多的库来解释这个问题，它只有两个操作：

```ocaml
         val choose : 'a -> 'a -> 'a
         val top    : (unit -> 'a) -> 'a list
```

这里，`choose x y` 非确定地选择 `x` 或 `y`；`top thunk` 给出 `thunk` 在所有可能的历史中的结果构成的表。例如，

```ocaml
         top (fun () -> not (choose false true))
```

对应于两种可能的选择，产生 `[true;false]`。

回溯必须捕获程序的状态，即上下文，以便以后恢复它。时间旅行总是涉及 continuation。`choose` 和 `top` 正可以这样实现：用 delimcc 库的定界控制操作符，几行代码就够了：

```ocaml
         open Delimcc
         let p = new_prompt ()

         let choose : 'a -> 'a -> 'a = fun x y ->
           shift p (fun k -> k x @ k y)

         let top : (unit -> 'a) -> 'a list = fun th ->
           push_prompt p (fun () -> [th ()])
```

抛硬币 `choose false true` 先把上下文捕获到 `k` 中，并做出 `false` 的选择：整个表达式 `choose false true` 被替换为 `false`，程序照常继续，最终产生 `[true]`。然后我们回溯并做出另一个选择，重新运行程序，这回得到 `[false]`。最后把结果收集起来。

我们来看一个更复杂的例子，有两个独立的选择：

```ocaml
         top (fun () -> map (fun _ -> choose false true) [1;2])
         (* [[false; false]; [true; false]; [false; true]; [true; true]] *)
```

注释中的结果显示了两次独立的抛硬币的四种可能结果。我们用的是标准库中的 `List.map`。任何一个低效的版本——V1、V2、`ListMap(NL_list)`——都给出同样的结果。然而，高效的尾递归版本 `ListMap(NL_magic)` 或 `map_mut` 却不同：

```ocaml
         top (fun () -> let module M = ListMap(NL_magic) in
                        M.map (fun _ -> choose false true) [1;2])
         (* [[false; false]; [false; false]; [true; false]; [true; false]] *)
```

两次抛硬币再也不会同时出现 `true` 了！简而言之，这就是那位 Hansei 用户报告的问题。

哪里出错了？我们再看看 `ListMap`：

```ocaml
         module ListMap(NL:NList) = struct
           let map : ('a -> 'b) -> 'a list -> 'b list = fun f -> function
             | []     -> []
             | h :: t ->
                 let rec loop acc = function
                   | []     -> NL.to_list acc
                   | h :: t -> loop (NL.snoc (f h) acc) t
                 in loop (NL.singleton (f h)) t
         end
```

如果 `f h` 中的函数做了一个选择，回溯后又做了另一个选择，那么 `NL.snoc (f h) acc` 就会被执行#emph[两次]：`f h` 不同，`acc` 却是同一个。如果 `snoc` 像优化版本中那样做变更：

```ocaml
         let snoc x (first, last) =
           let cell = new_cell x in
           last.tl <- from_cons cell;
           (first,cell)
```

那么第二次执行赋值就会覆盖并破坏第一次的结果。`true` 的选择就是这样丢失的。

认为 `choose false true`“分裂了世界”（很像量子力学多世界诠释中的实验），这种想法并没有错。在一个世界里，`choose false true` 返回 `false`，在另一个世界里返回 `true`。然而，分裂出的世界共享同一个堆。因此，一个世界中的变更在所有其他世界中都可见。用程序设计语言的话说，定界 continuation 捕获了栈，却没有捕获堆。如果所捕获的 continuation 修改了堆，恢复它就会带来竞争条件。再换个角度看，分裂出的各个世界中的 `map` 共享同一个尚未构造完的输出表。只有当这个表被唯一地拥有时，变更才是安全的。世界分裂之后，私有的仍是私有的，却不再是唯一的了。

这个问题之所以难以捉摸、引人入胜，是因为它并非源于外部对数据的篡改。篡改是不可能的：map 的私有数据确实无法访问，也篡改不了。毋宁说，map 函数是被诱骗着自己篡改了自己的数据。

=== 参考文献

#link("https://okmij.org/ftp/continuations/maps.ml")[`maps.ml`]（6K） \
推导过程的完整 OCaml 代码，附有测试。

== 时间旅行安全且无锁

非确定性程序设计确实与共享内存的并行颇为相似。我们的问题之所以出现，是因为优化过的 `List.map` 不是线程安全的。因此，下面的修正是一个线程安全且无锁的版本。说它无锁，是因为非确定性的实现不提供任何锁。修正的思路取自 Gabriel Scherer 在 Caml-list 上的一封信。不过这里的实现和解释更简单，不用金丝雀值（canary value）。

幸运的是，非确定性没有一般的共享内存并行那么糟糕。首先，“线程抢占”只可能发生在特定的点上，即调用诸如映射函数之类的回调的时候。更主要的是，我们仍然保证私有数据只由其所有者修改。因此，我们只需考察 `map` 的代码；不必知道回调或结果表的消费者可能做什么。

仔细看看 `NL_magic` 的代码

```ocaml
         let snoc x (first, last) =
           let cell = new_cell x in
           last.tl <- from_cons cell;
           (first,cell)
```

就会发现 `snoc` 有一个我们疏于检查的前置条件：`last` 应当像它的名字所暗示的那样，是表的最后一个 cons 单元。也就是说，`last.tl` 必须是 `[]`。在单线程的版本中，这个前置条件由 `map` 从不对同一个表调用两次 `snoc` 这一事实来保证。

如果对同一个表参数调用两次 `snoc`，它会发现这个表已经被别人延长了。因此 `snoc` 不再是这个表的唯一所有者——毋宁说，它持有的是从 `first` 到 `last` 这个 cons 单元的共享片段。我们应当通过深复制把这个片段变成私有的，从而恢复唯一的所有权。下面的代码实现了这一思路：

```ocaml
         let snoc_simple : 'a -> 'a cons -> 'a cons = fun x dst ->
           let cell = new_cell x in
           dst.tl <- from_cons cell;
           cell

             (* 从 first 复制到 last，包括 last *)
         let deep_copy : 'a t -> 'a t = fun (first,last) ->
           let rec loop first last dst =
             if first == last then dst
             else match first with
             | _ :: ((h :: _) as t) -> loop t last (snoc_simple h dst)
             | _      -> assert false
           in
           let res = new_cell first.hd in
           let last = loop (from_cons first) (from_cons last) res in
           (res,last)

         let snoc x ((first, last) as l) =
           if last.tl = [] then (first,snoc_simple x last)
           else let (first,last) = deep_copy l in
                (first, snoc_simple x last)
```

我们只列出了 `NL_magic` 中改动的部分。新版本在“单线程”的情形下同样快（只是添加了 `last.tl = []` 检查）；在非确定性的情形下没有竞争条件。我们对表的深复制，正是世界分裂时本应做的事，以保持两个新世界相互独立。

=== 参考文献

Gabriel Scherer: Re: Why List.map does not be implemented \
2014 年 10 月 29 日（星期三）发在 Caml-List 上的消息

#link("https://okmij.org/ftp/continuations/maps.ml")[`maps.ml`]（6K） \
推导过程的完整 OCaml 代码，附有测试。

== 结论

前置条件、不变式、表示独立性和隔离，确实有助于写出更好的程序——至少有助于理解和缓解问题。事实上，贯穿全文的这个问题，就是关于一个“显然的”（因而没有明说的）前置条件，它出人意料地并不那么显然。我们还印证了，continuation 常常打破显然的假设。至于时间旅行的复杂之处——去看看 Shane Carruth 的《Primer》（中译《初始者》）吧。

=== 参考文献

#link("https://en.wikipedia.org/wiki/Primer_(film)")
