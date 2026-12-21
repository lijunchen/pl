#import "../common.typ": *

= 对语法分析器求导 <oleg-differentiating-parsers>

#note[原文：#link("https://okmij.org/ftp/continuations/differentiating-parsers.html")[Differentiating Parsers]，作者最后更新于 2009 年 12 月 5 日。]

#note[原页面的目录还链接了以下几篇别处的文章：#link("https://okmij.org/ftp/Streams.html")[Incremental multi-level input processing and collection enumeration]（已收入本文集的《流与增量处理》）；#link("https://okmij.org/ftp/Scheme/xml.html#SSAX-pull")[XML pull parser as a derivative of the DOM parser SSAX]（已收入本文集的《XML 与 Scheme》）；#link("https://okmij.org/ftp/Scheme/misc.html#zipper")[Zipper in Scheme]。]

我们描述如何对语法分析器关于输入流求导。由此得到增量式的分析器，它们在有更多输入可用#emph[之时]，就产出（片段的）分析结果。求导所得的分析器是可撤销的：在任何时候，例如遇到分析错误时，我们都可以丢弃输入中直到先前记下的某个检查点为止的部分，提供另一份输入，继续分析。

== 借助定界控制对现成的分析器求导

我们在字节码 OCaml 中演示如何把一个普通的分析器转换成增量式的分析器。转换得到的增量式分析器让我们能从一个只有部分已知的流中做分析。分析器可以报告它能报告的东西，并请求更多的输入。提供了更多输入之后，分析就接着进行。转换得到的分析器不仅是增量式的，而且是可撤销、可重启的。如果分析器吞下一块输入之后报告了问题，我们可以“退回去”，提供另一块输入。

转换过程是自动的，在很大程度上与分析器的实现无关。分析器要么应当在编写时不带可见的副作用，要么我们应当能访问它的全局可变状态。除此之外，分析器在编写时可以完全没有考虑增量式分析，我们手头也可以只有它编译后的形式。转换过程依赖于控制反转，借助 delimcc 库提供的定界 continuation 来完成。

本节以 OCaml 标准库中的 `Genlex.make_lexer` 为例演示这一转换。我们还使用了 `Stream.iter`、`Stream.from` 以及其他 OCaml 库函数——同样是原样使用，即标准库中编译后的形式。我们对 OCaml 系统的任何部分都#emph[没有]做修改。下面给出完整的代码和一次增量式分析的示例会话。

我们以交互的方式发展这个例子：把定义和表达式提交给 OCaml 解释器（顶层），观察它的响应。在下面的记录中，响应是缩进的。响应总是包括为表达式或定义推断出的类型。我们假定 #link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[delimcc 库]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）已经安装好了。

=== 预备：一个非增量式的示例分析器

首先是预备工作：

```ocaml
         open Delimcc;;
         open Stream;;
         open Printf;;
```

我们定义一个示例分析器（确切地说是一个词法分析器），并演示它通常的、非增量式的运作。我们把词法分析器应用于一个由用户提供的字符串构建的示例流，借助标准库函数 `Stream.iter` 打印出所产生的词法单元。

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

每个定义之后缩进的一行是 OCaml 顶层的响应，给出为每个函数推断出的类型。我们可以试试这个词法分析器：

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

现在我们用下面两行把分析器反转过来。我们定义一个新的 getChar“回调”，它使用定界控制操作符 `shift`：

```ocaml
         type stream_req = ReqDone | ReqChar of int * (char option -> stream_req);;
         let stream_inv p = fun pos -> shift p (fun sk -> ReqChar (pos,sk));;
              val stream_inv : stream_req Delimcc.prompt -> int -> char option = <fun>
```

如果我们希望向用户成块地索取输入，而不是一次一个字符，就需要一个简单的缓冲层。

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

一切准备就绪。请把下面的迭代器与上面的 `test1` 比较一下。复合 `show_token_stream (lexer (Stream.from ... ))` 与之前完全一样。我们只是把类似 getChar 的函数 `stream_fn` 换成了 `stream_inv`。

```ocaml
         let test2c0 =
           let p = new_prompt () in
           push_prompt p (fun () ->
             filler "" 0 (
             show_token_stream (lexer (Stream.from (stream_inv p))); ReqDone))
         ;;
              val test2c0 : stream_req = ReqChar (0, <fun>)
```

同样，每条语句下面缩进的一行是 OCaml 顶层的响应。上面的响应说，分析器已挂起，正在等待第 0 号字符。现在我们把输入一块一块地喂给分析器。这些块不必包含完整的词素。例如，一条注释可以在一块中开始，在另一块中结束。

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

我们看到，分析器吃下了这一块，产生了一些词法单元，并等待更多的输入。我们再给它一些：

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

分析器终于产生了点东西，因为它得到了配对的双引号。我们喂进最后一块：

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

导出的增量式分析器是可重启、可撤销的。尽管我们已经终止了分析器的流并得到了完整的分析结果 `test2c7`，仍然可以重启分析器。由于我们握有中间状态 `test2c6` 的引用，可以从那一点重新开始分析，提供另一份输入：

```ocaml
         let test2c71 = cont "yx * 10" test2c6;;
              Stream elem: Ident xyx
              Stream elem: Kwd *
              val test2c71 : stream_req = ReqChar (49, <fun>)

         let test2c8  = finish test2c71;;
              Stream elem: int 10
              val test2c8 : stream_req = ReqDone
```

从而得到“另一种”分析结果。我们也可以从先前记下的任何其他检查点（例如 `test2c1`）继续分析。

=== 求导的直观理解

语法分析器、扫描器以及其他输入处理器常常允许用户指定一个类似 getChar 的“回调”。分析器调用这个回调来读取输入数据。提供一个特殊的回调，实质上就是 `shift f f`，我们就得到一个“反转的分析器”，它可能抛出一个特殊的“异常”，表示需要更多输入。这个异常包含一个恢复函数，它接受输入数据并恢复分析器的运行，产出分析结果或另一个恢复异常。如果分析器有变更之类的可见副作用，我们应当能访问那份可变状态，以便看到部分结果并为其设置检查点。这种反转把一个#emph[拉取]其输入的函数，变成了一个由我们向其#emph[推送]输入的函数。这种反转就是求导，它让我们能在一次喂给函数一块输入的同时，观察它的行为。

调试器的类比也许有帮助。操作 `shift f f` 类似于断点，就像 x86 上的 `INT 3`。当我们在 `parse` 的回调中设置这个断点时，每当回调被调用，也就是每当分析器需要一个新字符时，我们就会进入调试器。一旦进入调试器，我们就可以检查自己的状态，并给分析器一个我们选定的字符，让它继续运行。控制定界符 `push_prompt`（见 `test2c0`）类似于 `try` 块。它让我们能捕获“调试异常”——可以说是安装我们自己的 `INT3` handler——从而在我们自己的程序中为调试器编写脚本。定界 continuation 为我们提供了一个可编写脚本的调试器。与 gdb 那样无所顾忌的调试器不同，定界 continuation 这个调试器尊重抽象，并且是类型可靠的，支持类型系统的静态不变式。

正如微积分中那样，只有对连续函数求导才有意义，即随着输入的消耗而产生输出的函数。如果结果要在取得全部输入之后才产生，求导就没有帮助。Yacc 生成的分析器允许用户指定“语义动作”。我们也可以在其中嵌入“断点”，使分析器以触发的语义动作和识别出的词法单元构成的流的形式，增量地产生结果。例如，这种方法可以把一个 DOM XML 分析器反转为一个流式的、类似拉取的 SAX XML 分析器。

== 对纯的分析器求导

Dan Doel 把上述求导技术应用到了用分析器组合子构建的 Haskell 分析器上。他先从一个作用于普通字符串的纯的分析器入手；然后转向一个用单子风格写成、消费单子式表的分析器。他使用了定界控制库 CC-delcont，并把它打包发布到了 Hackage 上。Dan Doel 在发到 Haskell-Cafe 邮件列表上的两封信［inv-parser-pure］和［inv-parser-monadic］中描述了他的结果。

在第一封信中，Dan Doel 对一个用 Parsec 构建的、基于字符串的纯分析器求导。这一技术原样适用于任何分析函数，无需用单子风格重写它，也无需添加定界 continuation 的类型约束。其不足之处在他的信中有详尽的讨论，下面作一概括。不过，用纯的分析器竟能做到这么多，这一点值得注意。

为了使分析器可恢复，Dan Doel 把它包在一个 CC 单子式函数中，后者用定界控制来请求一块输入——就像前面 OCaml 的例子中所讲的那样。包装函数累积越来越长的输入片段，并把分析器应用于这些片段。如果分析器根据目前的输入已经能产出成功的结果，就把这份输入记为一个检查点，并把成功的部分分析结果发送给用户。实际上，包装函数累积的是用户输入的历史以及对部分输入的历次分析。

正如微积分中那样，我们给函数喂越来越长的输入，并观察输出的差异。由于对纯的全函数而言，计算的过程是不可观察的（如果说观察指的是查看程序的结果），我们可以不累积部分输出，而累积部分输入。这种方法让人想起 Peter Thiemann 的 WASH——它也记住用户输入的全部历史，以实现撤销和恢复。

这种方法有两个主要缺点。从打印出的结果来看，重新分析也许是不可观察的，但它确实要花时间。每当用户提交新的一块输入，就在整个输入上运行一遍分析器，这可能相当费时。更大的问题是分析错误的检测。我们在部分输入上运行分析器，就好像那是完整的输入。如果分析失败，我们一般无法判断失败是因为输入不完整，还是因为它已经无法分析了。例如，假设用户提交的一块中有一个左括号，却没有配对的右括号。把这一块当作完整的输入来分析就会失败。提供更多的输入就能“修好”这个问题。另一方面，提交的输入也可能含有一个不配对的右括号。再多的输入也修不好这个分析错误。

真正的求导能解决这两个问题。我们可以在结果产生#emph[之时]就看到它们。我们可以累积部分输出，而不是部分输入。我们可以从部分输入中看出分析错误，从而提醒用户输入已经错了。Dan Doel 在信的末尾写道：“至于这是否足以成为把单子进一步推入数据结构的理由，或者干脆抛弃 Haskell，改用 OCaml，到处写隐式单子式的代码，就留给读者作为练习吧。:)”

== 对 Haskell 中的单子式分析器求导

在第二封信［inv-parser-monadic］中，Dan Doel 把分析器改成了单子式的，以便像在 OCaml 中那样应用基于定界控制的反转。分析器的输入不再是普通的字符串，而是一个包含单子值的数据结构，这样就能在需要更多元素#emph[之时]执行效应：

```haskell
         data MList' m a = MNil | MCons a (MList m a)
         type MList m a = m (MList' m a)
```

这种“嵌有效应”的惰性的、有效应的数据结构，在函数式逻辑程序设计中很典型。事实上，［lazy-nondet］中用的正是上面这个 `MList`。

“于是，成功了！词法分析器一识别出词法单元，就立即把它们打印出来，与其他 IO 副作用正确地交织在一起，而且从中间的分析状态恢复也不会造成输出的重复，”他写道。

确实，我们对分析器求导的方式，是在输入流中，也就是在分析器用来获取下一块输入的那个类似 getChar 的例程中，嵌入“断点”。`MList` 数据结构是嵌入、或者说隐藏 getChar 例程的一种巧妙方式。Dan Doel 提醒说，把表函数转换为 `MList` 函数时，必须非常小心，不要把副作用执行两次。开发 LogicT 时也必须同样小心。

最后，Dan Doel 指出，用函子的不动点来编写表之类的数据结构，只需改变不动点函子，就能同时导出该数据类型的纯版本和嵌入单子的版本。用显式的开放递归来编写递归数据类型的好处，在 Tim Sheard 和 Emir Pasalic 的论文 Two-Level Types and Parameterized Modules（JFP v14 (5):547-587, 2004）中有所描述。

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
#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[The delimcc library: delimited continuations in OCaml]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
