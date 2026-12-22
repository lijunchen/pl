#import "../common.typ": *

= Continuation 与定界控制 <oleg-continuations>

#note[原文：#link("https://okmij.org/ftp/continuations/")[Continuations and Delimited Control]，作者最后更新于 2024 年 10 月 5 日。原页面是一组短文的合集，各节注明了各自的版本。]

原页面的目录列出了以下各项：

- 用 shift 和 reset 编程入门
- #link("https://okmij.org/ftp/continuations/implementations.html")[#strong[OCaml、Haskell 和 Scheme 中定界控制的实现]]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
- 定界 continuation 的一个子结构类型系统
- #link("https://okmij.org/ftp/Streams.html")[流与 Iteratee]（已收入本文集的《流与增量处理》）
- 怎样去掉动态提示符：静态与动态定界 continuation 操作符的表达力相同
- #link("https://okmij.org/ftp/continuations/against-callcc.html")[反对 call/cc 的理由]（已收入本文集）
- #link("https://okmij.org/ftp/continuations/zipper.html")[通用 zipper：遍历的上下文]（已收入本文集）
- #link("https://okmij.org/ftp/continuations/zipper.html#context-OS")[操作系统中的定界 continuation]（已收入本文集的《通用 zipper：遍历的上下文》）
- 定界控制与广度优先、深度优先和迭代加深搜索
- #link("https://okmij.org/ftp/Denotational.html#eff")[在 OCaml 中直接实现 Eff]（已收入本文集的《为语义一辩》）
- #link("https://okmij.org/ftp/Computation/dynamic-binding.html#DDBinding")[动态绑定与定界控制效应]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）
- 轻轻松松修改回答类型：有类型的定界控制操作符的提示符传递风格翻译
- #link("https://okmij.org/ftp/continuations/undelimited.html#iter-recur")[由迭代得到递归]（已收入本文集的《不定界 continuation 是余值而不是函数》）：一道程序推导练习
- #link("https://okmij.org/ftp/continuations/map-story.html")[一个时间旅行的故事]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT：公平而表达力强的回溯单子变换器]（已收入本文集的《Haskell 等语言中的单子》）
- #link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[纯函数式的惰性非确定性程序设计]（已收入本文集的《Haskell 等语言中的单子》）
- #link("https://okmij.org/ftp/ML/myawk/index.html")[shell 管道的本质]（已收入本文集的《在 OCaml 中写类似 shell、AWK、Perl 的脚本》），或者说，CPS 也可以用起来很方便
- #link("https://okmij.org/ftp/continuations/undelimited.html")[不定界 continuation 不是函数]（已收入本文集的《不定界 continuation 是余值而不是函数》）
- #link("https://okmij.org/ftp/formalizations/index.html#shift")[定界控制的类型可靠性的机械化证明]（已收入本文集的《语言的形式化与类型可靠性等元理论证明的机械化》）
- 带嵌套事务的 CGI 程序设计所用的可持久化的定界 continuation
- #link("https://okmij.org/ftp/Streams.html#zip-folds")[如何 zip 两个 fold]（已收入本文集的《流与增量处理》）：一个完整的表库，表表示为两个 continuation
- 带定界控制（提示符有类型）的简单类型 lambda 演算不是强正规化的
- #link("https://okmij.org/ftp/continuations/implementations.html#denot")[多提示符定界控制的可执行的直接指称语义]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
- 借助定界 continuation 得到一般递归类型
- #link("https://okmij.org/ftp/ML/ML.html#amb")[OCaml 中的非确定性选择（amb）]（已收入本文集的《ML 程序设计》）
- 从有类型的 prompt/control 得到不动点组合子
- #link("https://okmij.org/ftp/kakuritu/Hansei.html")[OCaml 中的嵌入式概率程序设计]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）
- #link("https://okmij.org/ftp/lift-reduce/lift-reduce.html")[通过求值对循环体做正规化]（已收入本文集的《通过求值把循环体正规化》）：多提示符定界 continuation 的一个应用
- Slide-Effect：幻灯片的叠层与定界控制
- #link("https://okmij.org/ftp/meta-programming/index.html#let-insert")[插入 let，无须痛苦、害怕或内疚]（已收入本文集的《分阶段、程序生成与元程序设计》）
- #link("https://okmij.org/ftp/meta-programming/calculi.html#circle-shift")[带定界控制的分阶段]（已收入本文集的《可靠的代码生成：定义、模型、挑战》）
- #link("https://okmij.org/ftp/meta-future/")[有类型的分阶段 future]（已收入本文集的《把半隐式的成批远程代码执行看作分阶段》）：把半隐式的成批远程代码执行看作分阶段
- #link("https://okmij.org/ftp/continuations/implementations.html#dynamic-wind")[定界 continuation 也能做 dynamic-wind]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
- #link("https://okmij.org/ftp/Haskell/polyvariadic.html")[多变元函数与关键字参数：对上下文的类型做模式匹配]（已收入本文集）
- #link("https://okmij.org/ftp/ML/ML.html#poly-exn")[把提示符看作局部异常]（已收入本文集的《ML 程序设计》）
- ML 中的#link("https://okmij.org/ftp/ML/ML.html#resumable-exn")[可恢复异常]（已收入本文集的《ML 程序设计》）
- #link("https://okmij.org/ftp/continuations/green-fork.html")[把 shift 看作 green fork]（已收入本文集）
- #link("https://okmij.org/ftp/continuations/shift-v-fork.html")[POSIX C 与 OCaml 中的概率程序设计]（已收入本文集的《POSIX C 与 OCaml 中的概率程序设计：shift 与 fork》）：`shift` 与 `fork(2)` 的比较
- #link("https://okmij.org/ftp/continuations/differentiating-parsers.html")[对语法分析器求导]（已收入本文集）
- 按名调用的有类型 shift/reset 演算
- #link("https://okmij.org/ftp/gengo/index.html#hier")[Continuation 层级与量词辖域]（已收入本文集的《自然语言语义学》）：灵活的 continuation 层级
- #link("https://okmij.org/ftp/continuations/undelimited.html#fix-callcc")[自应用是 call/cc 的不动点]（已收入本文集的《不定界 continuation 是余值而不是函数》）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#total-sp")[全的流处理器及其在所有无穷流上的应用]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/meta-programming/Generative.html#bti")[为什么用 CPS 写的程序特化得更好]（已收入本文集的《分阶段、程序生成与元程序设计》）
- #link("https://okmij.org/ftp/continuations/stack-env.html")[以栈作变量绑定环境]（已收入本文集的《以栈作变量绑定环境：借动态绑定实现词法绑定，严格的与惰性的》）
- #link("https://okmij.org/ftp/gengo/")[自然语言语义中的定界 continuation]（已收入本文集的《自然语言语义学》）

== 用 shift 和 reset 编程入门

这份关于定界 continuation 的教程，是我和日本御茶水女子大学的浅井健一（Kenichi Asai）在 2011 年 Continuation Workshop 的前一天晚上一起讲的。

在程序设计中，continuation 这个概念是自然而然地出现的：条件分支从两种可能的未来中选定一个 continuation；抛出异常就丢掉了 continuation 的一部分；尾调用或 `goto` 则沿着原来的 continuation 继续下去。虽然每种语言都在隐式地操纵 continuation，把它当作一等对象来显式操纵的做法却很少见，因为人们觉得这很难。

这份教程想领大家轻松跨进 continuation 的门槛，尝尝用控制操作符 `shift` 和 `reset`、用一等定界 continuation 编程的滋味。教程不假定听众对 continuation 已有所知，要帮助大家动手写出简单的协程和非确定性搜索。有了这番准备，CW 2011 的报告听起来应该更容易懂，也更能领略其中的妙处。

我们假定听众对函数式程序设计语言，如 OCaml、Standard ML、Scheme 和 Haskell，有起码的了解。无须事先懂得 continuation。欢迎大家带上笔记本电脑跟着写程序。

=== 版本

当前版本为 2011 年 9 月 27 日。

=== 参考文献

CW2011 Tutorial Session. 2011 年 9 月 23 日 \
#link("http://logic.cs.tsukuba.ac.jp/cw2011/tutorial.html") \
#link("http://pllab.is.ocha.ac.jp/~asai/cw2011tutorial/")

OchaCaml 和 Haskell 的教程讲义 \
#link("http://pllab.is.ocha.ac.jp/~asai/cw2011tutorial/main-e.pdf") \
#link("https://okmij.org/ftp/continuations/Haskell-tutorial.pdf")[`Haskell-tutorial.pdf`]（86K）

#link("https://okmij.org/ftp/continuations/ContExample.hs")[`ContExample.hs`]（4K） \
用 Haskell 的 `Cont` 单子——定界控制的单子——写的 shift/reset 示例代码

#link("https://okmij.org/ftp/continuations/ContTutorial.hs")[`ContTutorial.hs`]（9K） \
教程中 Haskell 部分的完整代码

== Slide-Effect：幻灯片的叠层与定界控制

凡是用 PowerPoint、Beamer，乃至老式的普通幻灯片做过报告的人，恐怕都试过叠层（overlay）：逐步显露或隐去一张幻灯片的部分内容，就能简单地做出动画效果。不过，意识到自己这样做就在体验定界控制的人，想来不多。怎么回事呢？本文就来细说。我们将会看到，定界控制相当普遍。即使程序设计语言或系统没有专门的定界控制设施，也能实现定界控制。我们还要看看，当真有这种设施——定界控制操作符——时，它能带来什么。即便是定界控制的行家，在这里也许也能看到点新鲜东西：一个可多次调用的定界控制的实际例子。人们以为这种定界控制既少有人用，也少有用处，以至于有些系统干脆不提供它。

贯穿全文的例子是一张相当典型的带叠层的 Beamer 幻灯片：

```latex
\begin{frame}{My Slide}

This is my talk

It has several points

\begin{itemize}
\item First, me have to mention this
\only<2,3,4>{\item Then it comes to that}
\only<3>{\item We have to stress that}
\only<4>{\item Or, to put it better,}
\end{itemize}

\note<1>{To expand on 1}
\note<2,3,4>{Note on 2}
\note<4>{Note on 4}
\note<3,4>{Note on 3}
\end{frame}
```

这里，`\only<numbers>{content}` 表示 `content` 只出现在 `numbers` 列出的那些叠层上（`\note<X>{Y}` 基本上就是 `\only<X>{\note{Y}}` 的简写）。因此，这张幻灯片有四个叠层（提到的叠层编号最大是 4）。在第一个叠层上，分项列举的清单里只有最上面那一项（附有第一条备注，显不显示备注取决于 Beamer 的设置）。这一项和它上面的文字一直保留到最后。第二个叠层添了清单的第二项（和相应的备注），也一直保留下去。下一个叠层又添了第三项，到最后一个叠层，这一项就被换掉了。当然，Beamer 还有别的叠层操作符，不过它们要么能用 `\only` 实现，要么实现方式与之相仿。因此我们只考虑 `\only`。

我们要介绍并比较 `\only` 的两种实现，一种不用定界控制，一种用。Beamer 是用 TeX 写的，而 TeX 这门语言不太适合用来表述算法（泛泛地说，也不太适合用来编程）。我们改用 OCaml。OCaml（至少到 4.14 版为止）有通用的定界控制设施（`delimcc` 库），第二种实现要用到它。

Beamer 读进上面这张幻灯片的 TeX 代码，输出若干页 PDF，每个叠层一页。在 OCaml 的实现里，我们专注于叠层的展开，略去排版和 PDF 的绘制。也就是说，给定一个带叠层操作符的帧，把它展开成一张由“画好”的帧组成的表，里面不再有叠层操作符。帧在 OCaml 里的表示，恐怕是能想到的最朴素的了，就是一个 `frame` 数据结构：

```ocaml
type frame = Frame of string * content list
 and content =
  | Lit of string
  | List of content list
  | Note of content
  | Empty

let frame t c = Frame(t,c)
```

帧的内容由字面字符串、分项清单和备注组成，刚好够我们的例子用。要把它排成 Markdown、HTML 或别的什么格式都很容易。

至于叠层，我们假定只有这么一个最小的接口：

```ocaml
module type framer = sig
  val make_overlays : (unit -> frame) -> frame list
  val only : int list -> content -> content
end
```

函数 `make_overlays` 接受一个帧#emph[表达式]（用 thunk 表示），其中可以有 `only`，返回一张由完整的帧组成的表，每个叠层一帧。叠层表达式中可以出现的函数 `only`，只在列出的那些叠层上显示它的 `content`。上面那张 Beamer 幻灯片在 OCaml 中表示如下。这里用的实际上是一门简单的嵌入式 DSL，用来写带叠层的幻灯片。

```ocaml
module Ex(S:framer) = struct
  open S

  let r = make_overlays @@ fun () ->
  frame "My Slide" [
   Lit "This is my talk";
   Lit "It has several points";

   List [
     Lit "First, we have to mention this";
     only [2;3;4] @@ Lit "Then it comes to that";
     only [3] @@ Lit "We have to stress that";
     only [4] @@ Lit "Or, to put it better,";
   ];

   only [1] @@ Note (Lit "To expand on 1");
   only [2;3;4] @@ Note (Lit "Note on 2");
   only [4] @@ Note (Lit "Note on 4");
   only [3;4] @@ Note (Lit "Note on 3");
 ]
end
```

显然，用 OCaml 写幻灯片远不如用 TeX 方便（用带可选参数的智能构造子，或者更好些，用 `ppx` 预处理器，可以多少弥补一点）。我们把 `framer` 接口的实现显式地做成了这段代码的参数，因为要有两种实现。

`framer` 的第一种实现，很可能就是 Beamer 实现叠层展开的办法。想法很简单：反复执行帧表达式，每次换一个动态环境，也就是换一个当前叠层编号。操作符 `\only<numbers>{content}`（OCaml 中的 `only [numbers] content`#footnote[译注　原文此处作 `note [numbers] content`，据上下文和代码改。]）略去它的 `content`，除非 `numbers` 列出了当前叠层的编号。

```ocaml
module FramerState : framer = struct
  let curr_frame = ref 0
  let max_frames = ref 0

  let make_overlays th =
    curr_frame := 1;
    max_frames := 1;
    let rec loop f =
      if !curr_frame >= !max_frames then [f] else
      (incr curr_frame; f :: loop (th ()))
    in loop (th ())

  let only ixs c =
    let mx = List.fold_left max 1 ixs in
    if !max_frames < mx then max_frames := mx;
    if List.mem !curr_frame ixs then c else Empty
end
```

`FramerState` 不折不扣地实现了这个想法，是一份可执行的规格说明。唯一麻烦的一点在于叠层的数目事先不知道，要在展开的过程中才能确定，也就是 `only` 中提到的最大的叠层编号。

弊病也是明摆着的：全局可变状态。想想要是在帧的内容里递归调用 `make_overlays`，会出什么事。这可能是一时失手，也可能完全正当，比如要排一个“小帧”。多花点功夫虽能把可变状态藏起来，可它终究少不了，因为它是 `make_overlays` 和 `only` 之间的通信渠道。

得承认，`FramerState` 最大的毛病在于不美：一遍又一遍从头重画所有的东西，总让人觉得不对劲。在例子里，清单的第一项和上面的文字始终不动。这一部分总可以只画一次，让输出的各页共享吧？同样，清单的第二项出现在第 2、3、4 个叠层上。要是把到这一项为止的部分只画一次，在输出中共享，岂不很好？

顺着这个思路就走到了定界控制。再来看看贯穿全文的那个帧表达式，重抄在下面：

```ocaml
frame "My Slide" [
 Lit "This is my talk";
 Lit "It has several points";

 List [
  Lit "First, we have to mention this";
  only [2;3;4] @@ Lit "Then it comes to that";
  only [3] @@ Lit "We have to stress that";
  ...
 ]
```

按从左到右的顺序求值时，先求 `Lit "This is my talk"`，再求 `Lit "It has several points"`，然后进入 `List` 表达式，对它的第一项求值。求值在堆上构造 `content` 数据结构，把它们连起来，从栈上引用它们。现在到了第一个 `only`。各叠层的公共部分到这里为止：有些叠层接下来有 `Lit "Then it comes to that";`，有些则没有。不论哪种情形，到此为止的栈是共享的。从一个选择点恢复计算，同时共享此前得到的结果——定界控制恰好就是干这个的。

```ocaml
module FramerCont : framer = struct
  open Delimcc
  type req = Done of frame
           | OnlyAt of int list * content * (content -> req)

  let p = new_prompt ()
  let only ixs c = shift0 p (fun k -> OnlyAt (ixs,c,k))
...
```

与 `FramerState` 一样，`make_overlays` 和 `only` 这两个操作也要通信，这一回用的是控制而不是可变状态。（顺便说一句，很早就有人指出，可变状态可以用定界控制模拟。）通信是单向的，很简单：`only` 把它的参数报告给接收方（也叫 handler，是 `make_overlays` 的一部分），把活儿全交给它干。要紧的是，`only` 在它被求值的那一点捕获栈的一部分，作为 continuation `k`。一旦调用这个 continuation，帧表达式的求值就从保存下来的那一点继续进行。这个 continuation 可以调用好几次，每次恢复计算，都从同一个共享的栈开始。

函数 `make_overlays` 试着从 `only numbers content` 接着往下求值两次：一次是为 `numbers` 中列出的那些叠层（因而包括 `content`），一次是为没列出的那些叠层。`only` 的 continuation 中还可能有另一个 `only`，又是一个选择点。不过，并非所有选择都可行，因为沿着 `only` 的一个选择继续下去，就对叠层编号加上了约束。函数 `make_overlays` 跟踪这些约束，细节见源代码。总之，`FramerCont` 构造叠层时保持了共享，避免了无谓的重复求值。

要强调的是，`only` 的 continuation `k` 被调用（重新装入）了两次，这就是所谓可多次调用（multi-shot）的定界控制。从第 5 版起，OCaml 以代数效应的形式提供定界控制，不过是“一次性”（one-shot）的：捕获的 continuation 只能重新装入一次（往往几乎是当即就装入）。这的确是定界控制最常见的用法。要表示非确定性，可多次调用的定界控制必不可少（见概率程序设计库 Hansei），而一般人以为它也就只有这个用处。看到可多次调用的定界控制还另有用处，多少让人（包括我在内）有点意外。

PDF 本身就有叠层，或者说转场，不过除 Acrobat 之外，似乎很少有阅读器实现它。要是有人想写个支持转场的 PDF 阅读器，本文或许可以作个参考。说不定还会想用用定界控制……

=== 版本

当前版本为 2024 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/slide_effect.ml")[`slide_effect.ml`]（13K） \
本文的 OCaml 代码，附测试和求值跟踪。其中一部分需要 #link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[delimcc 库]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）。

#link("https://okmij.org/ftp/kakuritu/Hansei.html")[Hansei]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）：OCaml 中的嵌入式概率程序设计 \
这门嵌入式概率程序设计语言的关键就在于用了（可多次调用的）定界控制。

David Wingate, Andreas Stuhlmüller and Noah D. Goodman: Lightweight Implementations of Probabilistic Programming Languages Via Transformational Compilation. AISTATS 2011, Revision 3. February 8, 2014 \
这篇论文提出了一种基于反复重新求值的概率程序设计语言实现技术。这项技术无须定界控制或别的高级特性，在许多已有的系统上都能用，论文本身就演示了一个随机版的 Matlab。还有许多概率语言也用了这项技术。

#link("https://okmij.org/ftp/kakuritu/Hakaru10/index.html")[嵌入式概率领域专用语言 Hakaru10]（已收入本文集的《嵌入式概率领域专用语言 Hakaru10：离散分布与连续分布、MCMC（MH）采样》） \
它也用反复求值，不过加上了记忆化和依赖关系的跟踪，所以只对必要的部分重新求值。

== 定界控制与广度优先、深度优先和迭代加深搜索

这份教程式的 Haskell 代码举例说明定界控制在非确定性搜索中的应用。对于同一个非确定性程序，我们能换用不同的搜索策略，而无须改写程序。办法是把非确定性计算#emph[具体化]为一棵惰性搜索树，随后就能以不同的方式考察这棵树。于是，非确定性搜索的策略写出来就是标准的深度优先、广度优先等等的树遍历。

搜索树就是普通的树数据类型，分支按需构造。树可以是无穷的，下面的例子就是如此。

```haskell
data SearchTree a = Leaf a | Node [() -> SearchTree a]
```

我们实现三种树遍历，把叶节点的值收集到一张表里：

```haskell
dfs, bfs, iter_deepening :: SearchTree a -> [a]
```

（实际上，广度优先搜索我们用了好几个版本，优化的程度各不相同。）

借助标准单子变换器库中的 `Cont` 单子及其操作 `shift` 和 `reset`，我们实现两个原语：从一张有限表中非确定性地选出一个值，以及把一个计算具体化为一棵 `SearchTree`：

```haskell
choose :: [a] -> Cont (SearchTree w) a
reify  :: Cont (SearchTree a) a -> SearchTree a
```

别的非确定性操作——`failure`、`mplus`（把两个计算合在一起）、`choose'`（从一张可能无穷的表里选择）——都是用 `choose` 写的。

贯穿始终的例子是一个实际的归纳程序设计问题的简化版：给定一串输入输出对 `[(Int,Int)]`，求一个具有这种输入输出行为的 `Int->Int` 函数。搜索范围内的函数由下面的数据结构表示：

```haskell
data Exp =
  K Int                                 -- 常函数
  | X                                   -- 恒等函数
  | Exp :+ Exp                          -- \x -> f x + g x
  | Exp :* Exp                          -- \x -> f x * g x
```

解法就是大家熟悉的生成加检验：

```haskell
induct io = reify $ do
  exp <- an_exp
  if all (\ (i,o) -> eval exp i == o) io then return exp else failure
```

这里，`an_exp` 生成一个候选函数的表示，if 表达式检验在给定输入上对它求值是否给出所要的输出。生成 `Exp` 表达式的程序如下：

```haskell
an_exp =
  (fmap K $ choose numbers)   `mplus`
  (return X)                  `mplus`
  (liftM2 (:+) an_exp an_exp) `mplus`
  (liftM2 (:*) an_exp an_exp)
 where numbers = [-2..2]
```

搜索树无穷，深度优先搜索便用不得。广度优先和迭代加深都是完备的策略，只要有解就都找得着。例如，给定输入输出对序列 `[(0,1), (1,1), (2,3)]`，我们找到 `K 1 :+ (X :* (K (-1) :+ X))`（对应于函数 `1 + x*(x-1)`），它的行为的确如所给的那样。在稍大一点的问题 `[(0,1), (1,1), (2,3), (-1,3)]` 上做基准测试，优化过的广度优先搜索耗用 303MB 内存，迭代加深则用 64MB（时间大致一样）。这个归纳程序设计问题虽说是个玩具，却并不简单。给定输入输出对 `[(0,1), (1,3), (-1,3), (2,15)]`，广度优先搜索很快就分配了 8GB 内存，被内核杀掉了。迭代加深分配得慢得多，最后还是到了 8GB，也送了命。

=== 版本

当前版本为 2022 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/Searches.hs")[`Searches.hs`]（14K） \
完整的 Haskell 代码，附有大量注释、说明和测试。注释解释了搜索树何以要这样定义，里面为什么要有一个 thunk。

#link("https://okmij.org/ftp/kakuritu/Hansei.html#derivation")[Embedded probabilistic programming]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》） \
论文解释了如何把非确定性程序具体化为惰性搜索树。这里用的是同样的技术，只是改用 Haskell 而不用 OCaml，也不涉及概率。

#link("https://okmij.org/ftp/Haskell/index.html#memo-off")[Preventing memoization in (AI) search problems]（已收入本文集的《Haskell 程序设计杂篇》） \
讲解避免不合心意的隐式记忆化的诀窍。

Joachim Breitner: dup -- Explicit un-sharing in Haskell \
2012 年 7 月。#link("https://arxiv.org/abs/1207.2017") \
详细讨论不想要的记忆化以及如何避免它。

== 怎样去掉动态提示符：静态与动态定界 continuation 操作符的表达力相同

这份技术报告表明，定界 continuation 操作符 `shift`、`control`、`shift0` 等#emph[全都]可以相互宏表达。不仅如此，`shift`、`control`、`control0`、`shift0` 这几个操作符属于同一个参数化的家族，标准的 CPS 就足以表达它们的指称语义。

报告形式地证明了用 `shift` 实现的 `control` 的确有它的标准归约语义。

报告给出了已知最简单的 `control`、`shift0` 和 `control0`（类似 `cupto`）的 Scheme 实现。用报告里的方法我们还能再设计出 700 个定界控制操作符，随心所欲地切分和组合栈片段。

=== 参考文献

#link("https://okmij.org/ftp/continuations/impromptu-shift-tr.pdf")[`impromptu-shift-tr.pdf`]（136K） \
#link("http://www.cs.indiana.edu/cgi-bin/techreports/TRNNN.cgi?trnum=TR611") \
Technical Report TR611, Department of Computer Science, Indiana University, 2005

#link("https://okmij.org/ftp/Scheme/delim-cont.scm")[`delim-cont.scm`]（10K） \
用 `shift`/`reset` 实现 `control`、`shift0` 和 `control0` 的最简单的 Scheme 代码。代码中有大量测试用例。

“Lambda the Ultimate”上的讨论串，尤其是关于定界上下文的含义的讨论 \
#link("http://lambda-the-ultimate.org/node/view/606")

#link("https://okmij.org/ftp/Scheme/impromptu-shift-tr.scm")[`impromptu-shift-tr.scm`]（61K） \
报告的 SXML 主文件

#link("https://okmij.org/ftp/Scheme/xml.html#Math-authoring")[Writing LaTeX/PDF mathematical papers with SXML]（已收入本文集的《XML 与 Scheme》）

== 轻轻松松修改回答类型：有类型的定界控制操作符的提示符传递风格翻译

定界控制操作符有个突出特点，能在计算过程中修改回答类型。有了这个特点，即回答类型修改（简称 ATM），各种有意思的程序，如有类型的 printf，都可以表达得简洁漂亮。不过，要把这些操作符嵌入标准的函数式语言也就难了。这篇论文给出一个有类型的翻译，把带 ATM 的定界控制操作符 shift 和 reset 翻译到一门熟悉的语言中去。那门语言有多提示符的 shift 和 reset，却没有 ATM。这样一来，在标准语言里不改动类型系统也能用上 ATM。我们的翻译推广了 Kiselyov 用直接风格实现有类型的 printf 的做法：用两个提示符来模拟回答类型的修改，在计算过程中传递这两个提示符。我们证明了这个翻译保持定型。由于朴素的提示符传递风格翻译即使遇到纯的项也会生成并传递许多提示符，我们又给出一个优化过的翻译，只在有需要时才生成提示符，同样保持定型。最后，我们给出一个 tagless-final 风格的实现，单凭构造方式就保证了定型正确。

这是与 Ikuo Kobori 和 Yukiyoshi Kameyama 的合作研究。

=== 版本

当前版本为 2016 年 6 月。

=== 参考文献

Electronic Proceedings in Theoretical Computer Science EPTCS 212 (Post-Proceedings of the Workshop on Continuations 2015) June 20, 2016, pp. 36-52 #link("http://doi.org/10.4204/EPTCS.212.3")[doi:10.4204/EPTCS.212.3]

== 带嵌套事务的 CGI 程序设计所用的可持久化的定界 continuation

我们介绍一个简单的 CGI 框架，用来编写带嵌套事务的 Web 程序。框架用的是原封不动的 OCaml 系统，配上任意一个也原封不动的 Web 服务器（如 Apache）。有了这个库，写 Web 应用（CGI 脚本）就跟用 read 和 printf 写交互式控制台程序一样直截了当。脚本写起来，像讲故事似的，自自然然地一问一答，尽可以用词法作用域、异常、可变数据和别的命令式特性（要是用得着的话）。脚本甚至能当作交互式控制台应用来编译、运行。给基本的读写原语换个实现，控制台程序就成了 CGI 脚本。

我们的库依赖于提供可持久化的定界 continuation 的 delimcc 库。捕获的定界 continuation 可以存到磁盘上，留待日后在另一个进程中加载和恢复。也可以把捕获的 continuation 序列化，编码成字符串，嵌到响应所返回的网页表单的隐藏字段中。用了 continuation，我们就可以免去迭代，靠“后退”按钮来办。定界 continuation 自然地支持“线程局部”的作用域，序列化出来也很紧凑。这个库在现成的 OCaml 系统上就能用，系统不必做任何改动。

定界 continuation 还帮我们实现了嵌套事务。一个简单的博客应用演示了用户怎样在编辑和预览博文之间任意往返，甚至可以开好几个窗口。写好的文章却只能提交一次。

=== 版本

当前版本为 1.7，2008 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/Fest2008-talk.pdf")[`Fest2008-talk.pdf`]（204K） \
#link("https://okmij.org/ftp/continuations/Fest2008-talk-notes.pdf")[`Fest2008-talk-notes.pdf`]（244K） \
在 Continuation Fest 2008 上对这个库的演示。报告的扩充版 “Clicking on Delimited Continuations” 于 2008 年 7 月在 FLOLAC 上讲过。扩充版包括了一份关于定界 continuation 的详细入门介绍。

#link("https://okmij.org/ftp/ML/caml-web.tar.gz")[`caml-web.tar.gz`]（16K） \
这个基于定界 continuation 的 CGI 程序设计库的源代码，带表单验证和嵌套事务。库中包括 Continuation Fest 上各个演示的完整代码。

== 带定界控制（提示符有类型）的简单类型 lambda 演算不是强正规化的

简单类型 lambda 演算具有强正规化性质：任何项的任何归约序列都会终止。要是加上接受有类型的提示符的定界控制操作符（例如 `cupto`），强正规化性质就不再成立了。只一个有类型的提示符就足以导致不终止。下面这个例子是单中杰（Chung-chieh Shan）从带动态绑定的简单类型 lambda 演算不终止的例子设计出来的。它用到 OCaml 的定界控制库。函数 `loop` 实质上就是 `fun () -> Omega`，推断出来的类型为 `unit -> 'a`。于是，对 `loop ()` 求值就会无休无止地循环。

```ocaml
let loop () =
  let p = new_prompt () in
  let delta () = shift p (fun f v -> f v v) () in
  push_prompt p (fun () -> let r = delta () in fun v -> r) delta
```

单中杰还给出了解释：回答类型是个箭头类型，藏着一个递归类型。换句话说，`delta` 的类型 `unit -> 'a` 隐去了回答类型，也隐去了这个函数不纯这一事实。

Olivier Danvy 好意指出，他和 Andrzej Filinski 在 1998 年也设计过一个类似的不终止的例子，用的是他们在 SML/NJ 里实现的那个版本的 shift。他们的例子同样靠的是回答类型为箭头类型。

=== 版本

当前版本为 2006 年 9 月 30 日。

=== 参考文献

Carl A. Gunter, Didier Rémy and Jon G. Riecke: A Generalization of Exceptions and Control in ML-Like Languages \
Proc. Functional Programming Languages and Computer Architecture Conf., June 26-28, 1995, pp. 12-23. \
这篇论文引入了 `cupto`，第一个带有显式定型的提示符的定界控制操作符。

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#DDBinding")[Delimited Dynamic Binding]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》） \
用 shift 和简单类型 lambda 演算重新表述。

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#non-termination")[Simply typed lambda-calculus with dynamic binding is not strongly normalizing]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）

后文“借助定界 continuation 得到一般递归类型”一节 \
换一种说法来证明：表示一般递归类型。

== 定界 continuation 的一个子结构类型系统

我们提出一些类型系统，对小步而非大步操作语义作#emph[抽象]解释。我们把表达式或求值上下文当作一种结构，放在带假设推理的线性逻辑里看待。求值顺序不仅由操作语义里熟悉的聚焦规则来规定，也由类型系统里的结构规则表达出来，于是类型便能更紧密地跟踪控制流。绑定上下文与求值上下文是有联系的，不过后者是线性的。

我们用这些想法为定界 continuation 构造了一个类型系统。它容许控制操作符改变回答类型，也容许它越过动态地包围着它的最近的那个定界符起作用，却无须在判断和箭头类型中另添字段来记录回答类型。对直接风格程序作定型推导，同时也就把它脱糖成了 continuation-passing style。

这是与单中杰（Chung-chieh Shan）的合作研究。

=== 版本

当前版本为 1.1，2007 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/types.html#small-step-typechecking")[Type checking as small-step abstract evaluation]（已收入本文集的《类型杂谈》） \
详细讨论论文的两句主要口号：

- 类型是抽象的表达式（Cousot）
- 冒号是个推导符（Lambek）

#link("https://okmij.org/ftp/continuations/delim-control-logic.pdf")[`delim-control-logic.pdf`]（250K） \
发表于 Proc. of Int. Conf. on Typed Lambda Calculi and Applications (TLCA), Paris, June 26-28, 2007 -- LNCS volume 4583 的论文的扩充版（附有附录）。

#link("https://okmij.org/ftp/Computation/small-step-typechecking.tar.gz")[`small-step-typechecking.tar.gz`]（10K） \
随论文所附的带注释的 Twelf 代码。 \
代码实现了类型检查，先拿简单类型 lambda 演算热身，再处理正题 lambda-xi0 演算，还包括大量测试和推导示例。

== 按名调用的有类型 shift/reset 演算

我们给出一个 Church 风格、按名调用的 lambda 演算，带有定界控制操作符 shift/reset 和一等上下文。除通常的 lambda 抽象——容许代入一般的项，甚至带效应的项——之外，这个演算还支持严格的 lambda 抽象。后者只能应用于值。reset 和严格函数对值的需求决定了求值顺序。这个演算与熟悉的按值调用的 shift/reset 演算最为接近，借助严格函数就能把后者嵌入进来。

这个演算是有类型的，项和上下文都赋有类型。类型对操作语义作抽象解释，因而简明地描述了对项求值时可能出现的一切效应。有的项无论处在什么上下文中，也无论环境给它的自由变量（如果有的话）绑定什么，求值时都不发生效应，即不含 shift 转移；这样的项赋以纯类型。求值时可能含 shift 转移的项则有带效应的类型，它既描述这个项最终的回答类型，也描述对它求值所需的定界上下文。控制操作符可以改变所在上下文的回答类型。

=== 参考文献

#link("https://okmij.org/ftp/gengo/cbn-xi-calc.elf")[`cbn-xi-calc.elf`]（19K） \
实现动态语义（`eval*` 关系）和类型推断（`teval` 关系）的 Twelf 代码。`teval` 关系是确定的，而且终止，从而构造性地证明了我们这个 Church 风格的演算的类型系统是可判定的。代码中有大量给项求值和确定它的类型的例子。

#link("https://okmij.org/ftp/gengo/gengo-side-effects-cbn.pdf")[`gengo-side-effects-cbn.pdf`]（161K） \
Call-by-name linguistic side effects \
ESSLLI 2008 Workshop on Symmetric calculi and Ludics for the semantic interpretation. 4-7 August, 2008. Hamburg, Germany.

#link("https://okmij.org/ftp/gengo/index.html#nl-cbe")[Compilation by evaluation as syntax-semantics interface]（已收入本文集的《自然语言语义学》） \
有类型的按名调用的 shift/reset 的第一个有意思的应用，原来出自语言学。这篇论文分几步发展出这个演算，图 3 给出了最后所得演算的语法和动态语义，图 4、5 给出了类型系统。文中详述了几个归约和类型重构的例子，并讨论了相关工作。

前面“定界 continuation 的一个子结构类型系统”一节 \
那篇 TLCA 2007 的论文引入了一种抽象解释技术，用来重构定界控制演算里一个项的效应类型。这种技术把项逐步归约到它的抽象形式，也就是类型。TLCA 论文用的是按值调用的演算，带有所谓动态控制操作符 `shift0`。这里，我们把这种技术用在带静态控制操作符 `shift` 的按名调用演算上。

== 从有类型的 prompt/control 得到不动点组合子

在近作 “Typed Dynamic Control Operators for Delimited Continuations” 中，Kameyama 和 Yonezawa 在他们的多态定型的 prompt/control 演算里展示了一个发散项。因此，他们的这个演算与 Asai 和 Kameyama 的多态定型的 shift/reset 演算不同，不是强正规化的。与无类型的情形不同，有类型的 control 不能用 shift 宏表达。Kameyama 和 Yonezawa 猜想，在他们的演算里也能表达（有类型的）不动点操作符。这个猜想是对的。下面沿用他们论文中的记法，来推导这个不动点组合子。不过，这个组合子的类型并不完全多态，结果类型必须有居留项。

设 `f` 是个类型为 `a -> a` 的纯函数，`d` 是类型为 `a` 的一个值（论文里把 `d` 写成一个黑点）。像论文里一样，我们用 `#` 表示 prompt。表达式

```
#( control k.(f #(k d; k d)) ; control k.(f #(k d; k d)) )
```

看来是良类型的。它归约为

```
#(f #(k d; k d))  where k u = u; control k.(f #(k d; k d))
  然后
#(f #(f #(k d; k d)))
  最后得到
#(f #(f #(f ..... )))
```

我们用的是按值调用的语言，所以上面的结果用处还不太大，好歹是个不错的开端。我们只需做个 η 展开：设 `f` 的类型是 `(a->b) -> (a->b)`。令 `d` 为任意一个类型为 `a->b` 的值，它见证了返回类型有居留项。我们构造项

```
FX = #( control k.(f (\x . #(k d; k d) x)) ; control k.(f (\x . #(k d; k d) x)) )
```

它是良类型的，展开如下：

```
#(f (\x . #(k d; k d) x) ) where k u = u; control k.(f (\x . #(k d; k d) x))
  然后
f (\x . #(k d; k d) x)
```

注意到 `k d` 正是 `control k.(f (\x . #(k d; k d) x))`，我们就得到 `f (\x . FX x)`。

于是，`FX x` 等于 `f (\x . FX x) x`，这就是说，`FX` 是 `f` 的按值调用的不动点。

手头虽没有 Kameyama 和 Yonezawa 的演算的实现，我们仍能用从 cupto 导出的 control 来测试这个表达式。后者在 OCaml 中有实现。我们无法检验这个 fix 的定型，因为 cupto 的类型系统太粗了。不过，我们能检验它的动态行为。为了不必传递结果类型有居留项的见证，我们把结果类型定为 `a->a`，它显然有居留项，就是恒等函数。

=== 版本

当前版本为 1.1，2007 年 10 月 24 日。

=== 参考文献

Yukiyoshi Kameyama and Takuo Yonezawa: Typed Dynamic Control Operators for Delimited Continuations. FLOPS 2008.

Kenichi Asai and Yukiyoshi Kameyama: Polymorphic Delimited Continuations \
Proc. Fifth Asian Symposium on Programming Languages and Systems (APLAS 2007), LNCS \
#link("http://logic.cs.tsukuba.ac.jp/~kam/paper/aplas07.pdf")

== 借助定界 continuation 得到一般递归类型

一般递归类型通常定义为（见 Kameyama 和 Yonezawa）`\mu X. F[X]`，其中 `X` 可以在 `F[X]` 中负出现（即逆变地出现）。如果 `X` 只正出现（如在整数表的类型 `\mu X. (1 + Int * X)` 中），所得的类型常称为归纳类型。

一个一般递归类型，比如 `\mu X. X->Int->Int`，可以用下面的签名来刻画：

```ocaml
module type RecType = sig
 type t     (* 抽象类型 *)
 val wrap   : (t->int->int) -> t
 val unwrap : t -> (t->int->int)
end
```

条件是 `(unwrap . wrap)` 为恒等函数。只要有了这个签名的一个实现，就可以把无类型 lambda 演算中像 `\x. x x` 这样的项抄到有类型的演算里去。

ML 里，利用同构递归（数据）类型就能给出 `RecType` 的一个实现。然而还有另一个实现，用的是 ML 的异常。由于异常是定界控制的特例，我们又得到了一个证明：带有 cupto 一类的定界控制的简单类型 lambda 演算不是强正规化的。

=== 版本

当前版本为 1.1，2007 年 10 月 30 日；1.2，2011 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/ML/delimcc-rectype.ml")[`delimcc-rectype.ml`]（2K） \
带注释的完整 OCaml 代码
