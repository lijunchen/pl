#import "../common.typ": *

= 对语法分析器求导 <oleg-differentiating-parsers>

#note[原文：#link("https://okmij.org/ftp/continuations/differentiating-parsers.html")[Differentiating Parsers]，作者最后更新于 2009 年 12 月 5 日。]

#note[原页面的目录还链接了以下几篇别处的文章：#link("https://okmij.org/ftp/Streams.html")[Incremental multi-level input processing and collection enumeration]（已收入本文集的《流与增量处理》）；#link("https://okmij.org/ftp/Scheme/xml.html#SSAX-pull")[XML pull parser as a derivative of the DOM parser SSAX]（已收入本文集的《XML 与 Scheme》）；#link("https://okmij.org/ftp/Scheme/misc.html#zipper")[Zipper in Scheme]。]

本文说明怎样对语法分析器关于输入流求导。由此得到增量式的分析器：随着更多输入的到来，它#emph[随即]产出分析结果（的片段）。求导所得的分析器还可以撤销：在任何时候，例如遇到分析错误时，都可以退回先前记下的某个检查点，丢弃其后的输入，换一份输入继续分析。

== 借助定界控制对现成的分析器求导

本节用字节码 OCaml 演示，怎样把普通的分析器转换成增量式的分析器。转换之后，只知道流的一部分时就能分析它：分析器报告目前能报告的东西，并请求更多的输入；提供了更多输入，分析就接着进行。这样的分析器不仅是增量式的，还可以撤销、可以重启。如果它吞下一块输入之后报告了问题，可以“退回去”，提供另一块输入。

转换过程是自动的，在很大程度上与分析器的实现无关。分析器要么没有可见的副作用，要么它的全局可变状态是可以访问的。除此之外，别无要求：编写分析器时可以完全没有考虑增量式分析，手头也可以只有它编译后的形式。转换依赖于控制反转，用 delimcc 库提供的定界 continuation 来完成。

本节的例子是 OCaml 标准库中的 `Genlex.make_lexer`。还用到了 `Stream.iter`、`Stream.from` 以及其他 OCaml 库函数，同样是原样使用，即标准库中编译后的形式。OCaml 系统的任何部分都#emph[没有]修改。下面给出完整的代码和一次增量式分析的示例会话。

这个例子以交互的方式逐步写成：把定义和表达式提交给 OCaml 解释器（顶层），观察它的响应。在下面的记录中，响应是缩进的，其中总有为表达式或定义推断出的类型。这里假定 #link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[delimcc 库]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》）已经安装好了。

=== 预备：一个非增量式的示例分析器

首先是预备工作：

```ocaml
         open Delimcc;;
         open Stream;;
         open Printf;;
```

先定义示例分析器（确切地说是词法分析器），看看它通常怎样非增量式地运作。用户提供一个字符串，由它构建示例流，交给词法分析器，再用标准库函数 `Stream.iter` 打印出所产生的词法单元。

```ocaml
         let lexer = Genlex.make_lexer ["+";"-";"*";"/";"let";"="; "("; ")"];;
              val lexer : char Stream.t -> Genlex.token Stream.t = <fun>

          (* 供 Stream.from 使用的类似 getChar 的函数，从用户提供的 *)
          (* 字符串 str 中读取字符                                   *)
         let stream_fn1 str = fun pos ->
           (* printf "stream_fn1: asked for char #%d\n" pos; *)
           if pos < String.length str then Some str.[pos] else None;;
              val stream_fn1 : string -> int -> char option = <fun>

         let show_token_stream = Stream.iter (function
           | Genlex.Kwd s    -> printf "Stream elem: Kwd %s\n" s
           | Genlex.Ident s  -> printf "Stream elem: Ident %s\n" s
           | Genlex.Int d    -> printf "Stream elem: int %d\n" d
           | Genlex.Float f  -> printf "Stream elem: float %g\n" f
           | Genlex.String s -> printf "Stream elem: \"%s\"\n" s
           | Genlex.Char c   -> printf "Stream elem: '%c'\n" c
         );;
              val show_token_stream : Genlex.token Stream.t -> unit = <fun>
```

每个定义之后缩进的一行是 OCaml 顶层的响应，给出为每个函数推断出的类型。试试这个词法分析器：

```ocaml
         let test1 = show_token_stream (lexer (Stream.from (stream_fn1
            "let x = 1 + 2 in (* comment *) \"xxx\" ^ x")));;

              Stream elem: Kwd let
              Stream elem: Ident x
              Stream elem: Kwd =
              Stream elem: int 1
              Stream elem: Kwd +
              Stream elem: int 2
              Stream elem: Ident in
              Stream elem: "xxx"
              Stream elem: Ident ^
              Stream elem: Ident x
              val test1 : unit = ()
```

=== 求导

现在用下面两行把分析器反转过来，也就是定义一个新的 getChar“回调”，它使用定界控制操作符 `shift`：

```ocaml
         type stream_req = ReqDone | ReqChar of int * (char option -> stream_req);;
         let stream_inv p = fun pos -> shift p (fun sk -> ReqChar (pos,sk));;
              val stream_inv : stream_req Delimcc.prompt -> int -> char option = <fun>
```

如果希望向用户成块地索取输入，而不是一次一个字符，就需要一个简单的缓冲层。

```ocaml
         let rec filler buffer buffer_pos = function ReqDone -> ReqDone
           | ReqChar (pos,k) as req ->
           let pos_rel = pos - buffer_pos in
           let _ =
             (* 我们不累积已经用空的缓冲区。也可以累积。 *)
             assert (pos_rel >= 0) in
           if pos_rel < String.length buffer then
             (* 所要的字符已经在缓冲区中 *)
             filler buffer buffer_pos (k (Some buffer.[pos_rel]))
             else
             (* 缓冲区下溢。请用户填充缓冲区 *)
             req
         ;;
              val filler : string -> int -> stream_req -> stream_req = <fun>

         let cont str (ReqChar (pos,k) as req) = filler str pos req;;
              val cont : string -> stream_req -> stream_req = <fun>

         let finish (ReqChar (pos,k)) = filler "" pos (k None);;
              val finish : stream_req -> stream_req = <fun>
```

=== 与导出的增量式分析器交互

一切准备就绪。请把下面的迭代器与上面的 `test1` 比较一下。复合 `show_token_stream (lexer (Stream.from ... ))` 与之前完全一样，只是把类似 getChar 的函数 `stream_fn` 换成了 `stream_inv`。

```ocaml
         let test2c0 =
           let p = new_prompt () in
           push_prompt p (fun () ->
             filler "" 0 (
             show_token_stream (lexer (Stream.from (stream_inv p))); ReqDone))
         ;;
              val test2c0 : stream_req = ReqChar (0, <fun>)
```

同样，每条语句下面缩进的一行是 OCaml 顶层的响应。上面的响应说，分析器已挂起，正在等待第 0 号字符。现在把输入一块一块地喂给分析器。这些块不必包含完整的词素。例如，一条注释可以在一块中开始，在另一块中结束。

```ocaml
         let test2c1 = cont "let x = 1 + 2 " test2c0;;

              Stream elem: Kwd let
              Stream elem: Ident x
              Stream elem: Kwd =
              Stream elem: int 1
              Stream elem: Kwd +
              Stream elem: int 2
              val test2c1 : stream_req = ReqChar (14, <fun>)
```

可以看到，分析器吃下了这一块，产生了一些词法单元，并等待更多的输入。再给它一些：

```ocaml
         let test2c2 = cont "in (* com " test2c1;;

              Stream elem: Ident in
              val test2c2 : stream_req = ReqChar (24, <fun>)
```

所提供的这一块含有一条未结束的注释，将在下一块中闭合：

```ocaml
         let test2c3 = cont "ment *) " test2c2;;
              val test2c3 : stream_req = ReqChar (32, <fun>)

         let test2c4 = cont "\"xx" test2c3;;
              val test2c4 : stream_req = ReqChar (35, <fun>)

         let test2c5 = cont "x\" " test2c4;;
              Stream elem: "xxx"
              val test2c5 : stream_req = ReqChar (38, <fun>)
```

分析器终于产生了点东西，因为它得到了配对的双引号。喂进最后一块：

```ocaml
         let test2c6 = cont " ^ x" test2c5;;
              Stream elem: Ident ^
              val test2c6 : stream_req = ReqChar (42, <fun>)

         let test2c7 = finish test2c6;;
              Stream elem: Ident x
              val test2c7 : stream_req = ReqDone
```

这样就结束了。

=== 设置检查点，用另一份输入重新分析

导出的增量式分析器可以重启，可以撤销。分析器的流虽已终止，也得到了完整的分析结果 `test2c7`，仍然可以重启分析器。手中既有中间状态 `test2c6`，就可以从那一点重新开始分析，提供另一份输入：

```ocaml
         let test2c71 = cont "yx * 10" test2c6;;
              Stream elem: Ident xyx
              Stream elem: Kwd *
              val test2c71 : stream_req = ReqChar (49, <fun>)

         let test2c8  = finish test2c71;;
              Stream elem: int 10
              val test2c8 : stream_req = ReqDone
```

从而得到“另一种”分析结果。先前记下的任何其他检查点（例如 `test2c1`），也都可以由此继续分析。

=== 求导的直观理解

语法分析器、扫描器以及其他输入处理器常常允许用户指定一个类似 getChar 的“回调”。分析器调用这个回调来读取输入数据。若提供一个特殊的回调，实质上就是 `shift f f`，得到的就是“反转的分析器”，它可能抛出特殊的“异常”，表示需要更多输入。异常中含有恢复函数，它接受输入数据，恢复分析器的运行，产出分析结果或另一个恢复异常。如果分析器有修改状态之类的可见副作用，那份可变状态应当可以访问，以便看到部分结果，并为它设置检查点。原来的函数自己#emph[拉取]输入，反转之后，则由我们向它#emph[推送]输入。这种反转就是求导：一次喂给函数一块输入，同时观察它的行为。

不妨拿调试器来类比。操作 `shift f f` 类似于断点，就像 x86 上的 `INT 3`。在 `parse` 的回调中设置这个断点之后，每当调用回调，也就是每当分析器需要新字符时，就会进入调试器。进入之后，可以检查自己的状态，选一个字符交给分析器，让它继续运行。控制定界符 `push_prompt`（见 `test2c0`）类似于 `try` 块。有了它，就能捕获“调试异常”，可以说是安装自己的 `INT3` handler，从而在自己的程序中为调试器编写脚本。定界 continuation 为我们提供了一个可编写脚本的调试器。与 gdb 那样无所顾忌的调试器不同，定界 continuation 这个调试器尊重抽象，并且是类型可靠的，支持类型系统的静态不变式。

正如微积分中那样，只有对连续函数求导才有意义，这里的连续函数，就是一边消耗输入、一边产生输出的函数。如果结果要在取得全部输入之后才产生，求导就没有帮助。Yacc 生成的分析器允许用户指定“语义动作”。在其中也可以嵌入“断点”，分析器就能增量地产生结果，即一个流，由触发的语义动作和识别出的词法单元构成。例如，这种方法可以把一个 DOM XML 分析器反转为一个流式的、类似拉取的 SAX XML 分析器。

== 对纯的分析器求导

Dan Doel 把上述求导技术应用到了用分析器组合子构建的 Haskell 分析器上。先是作用于普通字符串的纯的分析器；然后是用单子风格写成、消费单子式列表的分析器。所用的定界控制库 CC-delcont，也由 Dan Doel 打包发布到了 Hackage 上。结果见发到 Haskell-Cafe 邮件列表上的两封信［inv-parser-pure］和［inv-parser-monadic］。

在第一封信中，Dan Doel 对基于字符串的纯分析器求导，它是用 Parsec 构建的。这一技术原样适用于任何分析函数，无需用单子风格重写，也无需添加定界 continuation 的类型约束。不足之处，信中有详尽的讨论，下面作一概括。不过，用纯的分析器竟能做到这么多，这一点值得注意。

为了使分析器可恢复，Dan Doel 把它包在一个 CC 单子式函数中，后者用定界控制来请求一块输入——就像前面 OCaml 的例子中所讲的那样。包装函数累积越来越长的输入片段，并把分析器应用于这些片段。如果分析器根据目前的输入已经能分析成功，就把这份输入记为检查点，并把部分分析的结果发送给用户。实际上，包装函数累积的是用户输入的历史以及对部分输入的历次分析。

正如微积分中那样，给函数喂越来越长的输入，并观察输出的差异。对纯的全函数而言，计算的过程是不可观察的（如果说观察指的是查看程序的结果），所以可以不累积部分输出，而累积部分输入。这种方法让人想起 Peter Thiemann 的 WASH——它也记住用户输入的全部历史，以实现撤销和恢复。

这种方法有两个主要缺点。从打印出的结果来看，重新分析也许是不可观察的，但它确实要花时间。每当用户提交新的一块输入，就在整个输入上运行一遍分析器，这可能相当费时。更大的问题是怎样检测分析错误。分析器在部分输入上运行，就好像那是完整的输入。如果分析失败，一般无法判断是因为输入不完整，还是因为它已经无法分析了。例如，假设用户提交的一块中有一个左括号，却没有配对的右括号。把这一块当作完整的输入来分析就会失败。提供更多的输入就能“修好”这个问题。另一方面，提交的输入也可能含有一个不配对的右括号。再多的输入也修不好这个分析错误。

真正的求导能解决这两个问题。结果产生#emph[之时]就能看到；累积的是部分输出，而不是部分输入；从部分输入中就能看出分析错误，从而提醒用户输入已经错了。Dan Doel 在信的末尾写道：“至于这是否足以成为把单子进一步推入数据结构的理由，或者干脆抛弃 Haskell，改用 OCaml，到处写隐式单子式的代码，就留给读者作为练习吧。:)”

== 对 Haskell 中的单子式分析器求导

在第二封信［inv-parser-monadic］中，Dan Doel 把分析器改成了单子式的，以便像在 OCaml 中那样应用基于定界控制的反转。分析器的输入不再是普通的字符串，而是一个包含单子值的数据结构，这样就能在需要更多元素#emph[之时]执行效应：

```haskell
         data MList' m a = MNil | MCons a (MList m a)
         type MList m a = m (MList' m a)
```

这种惰性的带效应数据结构（“嵌有效应”的数据结构）在函数式逻辑程序设计中很典型。事实上，［lazy-nondet］中用的正是上面这个 `MList`。

“于是，成功了！词法分析器一识别出词法单元，就立即把它们打印出来，与其他 IO 副作用正确地交织在一起，而且从中间的分析状态恢复也不会造成输出的重复，”他写道。

确实，对分析器求导，就是在输入流中嵌入“断点”，也就是嵌入分析器用来获取下一块输入的那个类似 getChar 的例程中。`MList` 数据结构是嵌入、或者说隐藏 getChar 例程的一种巧妙方式。Dan Doel 提醒说，把列表函数转换为 `MList` 函数时，必须非常小心，不要把副作用执行两次。开发 LogicT 时也必须同样小心。

最后，Dan Doel 指出，列表之类的数据结构若写成函子的不动点，只需改变不动点函子，就能既得到该数据类型的纯版本，又得到嵌入单子的版本。用显式的开放递归来编写递归数据类型有什么好处，见 Tim Sheard 和 Emir Pasalic 的论文 Two-Level Types and Parameterized Modules（JFP v14 (5):547-587, 2004）。

== 历史与参考文献

本页以下面几封信为基础：

Incremental, undoable parsing in OCaml as the general parser inversion \
2007 年 7 月 3 日（星期二）04:38:36 -0700 (PDT) 发在 Caml-list 上。

Parser inversions \[Was: CC-delcont-0.1...\]，2007 年 8 月 1 日（星期三）19:46:45 -0700 (PDT) 发在 Haskell-Cafe 上。

［inv-parser-pure］ \
Dan Doel. Re: ANNOUNCE: CC-delcont-0.1; Delimited continuations for Haskell \
2007 年 7 月 15 日（星期日）06:57:23 EDT 发在 Haskell-Cafe 邮件列表上。

［inv-parser-monadic］ \
Dan Doel. ANNOUNCE: CC-delcont-0.1; Delimited continuations for Haskell \
2007 年 7 月 16 日（星期一）21:59:03 EDT 发在 Haskell-Cafe 邮件列表上。

［lazy-nondet］ \
#link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[Purely Functional Lazy Non-deterministic Programming]（已收入本文集的《LogicT 与公平回溯：带非确定性的单子变换器》）

［delimcc］ \
#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[The delimcc library: delimited continuations in OCaml]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》）
