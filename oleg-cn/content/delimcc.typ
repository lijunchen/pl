#import "../common.typ": *

= OCaml、Haskell 和 Scheme 中定界控制的实现 <oleg-delimcc>

#note[原文：#link("https://okmij.org/ftp/continuations/implementations.html")[Implementations of delimited control in OCaml, Haskell, Scheme]（页面标题 Implementing Delimited Control），作者最后更新于 2023 年 6 月 17 日。各节注明了各自的版本。]

原页面的目录列出了以下各项：

- #link("https://okmij.org/ftp/continuations/implementations.html#delimcc-paper")[OCaml 中的定界控制，抽象地讲和具体地讲]
- OCaml
  - #link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[字节码和本机码 OCaml 中定界 continuation 的直接实现]
  - #link("https://okmij.org/ftp/continuations/implementations.html#denot")[多提示符定界控制的可执行的直接指称语义]
- Haskell
  - #link("https://okmij.org/ftp/continuations/implementations.html#CC-monads")[多提示符定界控制的三个新单子变换器]
  - #link("https://okmij.org/ftp/continuations/implementations.html#genuine-shift")[兼有效应定型、完全可靠性、回答类型修改和多态的定界 continuation]
- Scheme
  - #link("https://okmij.org/ftp/continuations/implementations.html#delimcc-scheme")[R5RS Scheme 中的多提示符定界控制]
  - #link("https://okmij.org/ftp/continuations/implementations.html#generic-control")[四个 `*F*` 操作符的通用实现：从 control0 到 shift]
  - #link("https://okmij.org/ftp/continuations/implementations.html#dynamic-wind")[定界 continuation 确实能做 dynamic-wind]
  - #link("https://okmij.org/ftp/continuations/against-callcc.html")[反对 call/cc 的理由]

== OCaml 中的定界控制，抽象地讲和具体地讲

我们描述 OCaml 中多提示符定界控制操作符的第一个#emph[直接]实现。说它直接，是因为它只捕获控制栈中用得着的那一段。这个实现是个库，无须改动 OCaml 的编译器或运行时系统，因而与现有的 OCaml 源代码和二进制代码完全兼容。从 2006 年起，这个库在实践中就用得很有成效。

我们从给出定义的那台机器出发，逐步细化，导出一台抽象机，再把这个库作为抽象机的实现来介绍。从抽象机的角度看，我们得以提炼出一套极小的 API，叫作 scAPI，实现多提示符定界控制，有它就够了。我们论证，一个语言系统只要支持异常处理和栈溢出处理，就支持 scAPI。以 OCaml 的字节码系统和本机码系统为例，我们的库说明了如何用 scAPI 在一门有类型的语言里实现多提示符定界控制。这个办法是通用的，已经有人用它给别的现有语言系统添上了多提示符定界控制。

=== 版本

当前版本为 2012 年 2 月

=== 参考文献

#link("https://okmij.org/ftp/continuations/caml-shift-journal.pdf")[`caml-shift-journal.pdf`]（278K） \
发表于 #emph[Theoretical Computer Science], v435, 1 June 2012, pp. 56-76 的论文的作者版本。#link("http://dx.doi.org/10.1016/j.tcs.2012.02.025")[doi:10.1016/j.tcs.2012.02.025] \
这是论文大幅扩充后的期刊版，初稿发表于 Proc. FLOPS 2010, pp. 304-320。

#link("https://okmij.org/ftp/continuations/caml-shift-talk.pdf")[`caml-shift-talk.pdf`]（182K） \
2010 年 4 月 21 日在 FLOPS10 上所作报告的幻灯片

#link("https://okmij.org/ftp/continuations/green-fork.html")[shift as a green fork(2)] \
报告中用来引出 delimcc 库的例子

#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[delimcc 库的发行包]

== 字节码和本机码 OCaml 中定界 continuation 的直接实现

#emph[delimcc] 是 OCaml 的多提示符定界控制操作符库。它实现了 Dybvig、Peyton Jones 和 Sabry 的接口的一个超集，提供 `shift`/`reset`、`control`/`prompt`、`shift0`、`control0` 这些定界 continuation 操作符，容许有多个提示符，提示符的类型任意。从 2006 年起，这个库就用得很有成效，用来实现（定界）动态绑定、概率程序设计、带嵌套事务的 CGI 程序设计、高效易懂的直接风格代码生成器、通过求值对 MapReduce 循环体做正规化，以及自动把 RPC 请求打包。本网站详细介绍了这些以及别的使用 delimcc 的例子。

delimcc 库是第一个在有类型、成熟的主流语言中#emph[直接]实现定界控制的库。它只捕获当前 continuation 中用得着的前缀，无须做代码变换，与语言原生的异常也配合得来。异常 handler 可以随定界 continuation 一起捕获（装入捕获的 continuation 时也就一并恢复），而异常会沿途撤掉提示符。这个实现没有定型上的问题，没有古怪的 `'a cont` 类型，也用不着什么魔法。

delimcc 库是个纯粹的库，对 OCaml 系统#emph[不作任何]改动，既不改编译器，也不改运行时系统。因此，这个库与任何 OCaml 程序和任何（编译好的）OCaml 库都完全兼容。对于不捕获定界 continuation 的代码，delimcc 库无论在性能上还是在别的方面都没有影响。

库的本机码版与字节码版实现的接口完全相同，见 `delimcc.mli`。两个版本共用同一份 OCaml 代码。字节码和本机码之间有差异的，只是实现 scAPI 的那几个 C 代码文件。本机码版 delimcc 用起来和字节码版一模一样，唯一的改动是构建工程时调用 ocamlopt 编译器。

delimcc 库的字节码版支持把捕获的 continuation 序列化。库中还定义了一个方便调试的原语 `show_val`，能勾勒出任意 OCaml 值的结构。

单就捕获和重新装入定界 continuation 这个操作而言，字节码总会比本机码快。捕获的字节码 continuation 是由值和代码指针组成的、格式统一的序列。相比之下，相应的本机码定界 continuation——C 栈的一段——不但比较大，还含有非装箱值。哪些栈槽里放的是堆指针，得查帧表才知道。为了让垃圾收集器满意，操纵栈的时候要格外小心，多费些功夫。捕获的本机码 continuation 中，装箱值与非装箱值混在一起，因而它不是普通的 OCaml 值，需要专门的垃圾收集扫描函数。多亏了垃圾收集器提供的钩子，不用改动 OCaml 就能模拟需要专门扫描的数据类型。可惜，这样的模拟看来效率不高。

这个库已在 i386 和 amd64 的 Linux 和 FreeBSD 平台上，用 OCaml 3.08 至 3.12.0、4.00.1、4.04、4.06、4.07、4.11.1 和 4.14.1 测试过（编译 C 代码用的是 GCC 5.3、7.2、8.2、11.2 和 clang 5.0.1）。OCaml 的字节码是可移植的，因而字节码版的 delimcc 应当在 OCaml 支持的任何体系结构上都能用。本机码部分大概在别的栈向下增长的体系结构上也能用。库中没有手写的汇编代码，编写时就把它当作 OCaml 运行时系统的一个可移植的客户程序。

这个库按 MIT 许可证发行。

=== 版本

当前版本为 2023 年 6 月

=== 参考文献

#link("https://okmij.org/ftp/continuations/caml-shift.tar.gz")[`caml-shift.tar.gz`]（85K） \
delimcc 的发行包：库的代码、示例和基准测试代码，以及验证测试。回归测试集 `testd0.ml` 中有许多使用定界控制的简单例子。 \
感谢 Andrej Bauer、Jim Pryor、Paul Snively、Anthony Tavener 和 Gabriel Scherer 帮忙测试。Jeremy Yallop 建议为 OCaml 4.04 做了一处调整。我要感谢 Christophe Deleuze 提出的许多意见和建议，以及他提供的并发基准测试的最初版本。

R. Kent Dybvig, Simon Peyton Jones, and Amr Sabry: A Monadic Framework for Delimited Continuations \
J. Functional Programming, v17, N6, pp. 687--730, 2007

#link("https://okmij.org/ftp/continuations/implementations.html#delimcc-paper")[Delimited Control in OCaml, Abstractly and Concretely] \
实现技术的说明

#link("https://okmij.org/ftp/ML/ML.html#persistent-delim2cc")[Persistent twice-delimited continuations] \
说明如何把捕获的定界 continuation 序列化

#link("https://okmij.org/ftp/continuations/cc-monad.ml")[`cc-monad.ml`]（8K） \
留作史料：最初的间接的、单子风格的实现。2005 年 10 月 27 日。

== 多提示符定界控制的可执行的直接指称语义

多提示符定界控制的直接指称语义（即不以 CPS 为基础的指称语义），起先是为了理论上的需要而发展出来的：要证明“在 OCaml 中直接实现 Eff”这个嵌入是正确的。不过，既然它是一份可执行的、“基于解释器”的指称语义，它本身也就是定界控制的一个实现，尽可用在实际程序里。结果发现，性能与 delimcc 大致相当。这份语义用 OCaml 作写指称的元语言，因而这份可执行的语义就是 OCaml 中定界控制的一个实现。

这份可执行语义采取的是嵌入式 DSL 的形式，专门用来写定界控制。因此，代码也得照一定的程式来写，如下所示。说到底，这份语义本来是为了理论上的需要才发展出来的，故而力求精简：操作越少、越简单，证明也就越简单、越短。

我们拿 Danvy 和 Filinski 那个出名的定界控制测试作例子。用 Scheme 写是这样：

```scheme
(+ 10 (reset (+ 2 (shift k (+ 100 (k (k 3)))))))
; --> 117
```

（用 shift0 也行。）在可执行的指称语义里，这个例子就成了：

```ocaml
module ExDF(D:Delimcc) = struct
 open D    (* D 是 delimcc 这个 DSL 的接口 *)

 (* 先加一点语法糖。D 这个 DSL 实在很简陋，
    而且在类型上也区分表达式和值。
 *)

 (* 以计算作实参的宏。($$) 则以值作实参。 *)
 let ($$>) v e = let_ e (fun x -> v $$ x)

 (* 把一个表达式加到一个整数值上 *)
 let (++%) v e =
   let_ (add $$ v) (fun fv -> let_ e (fun ev -> fv $$ ev))

 (* 例子本身 *)
 let ans =
  let_ (newpr ()) @@ fun p0 ->
  int 10 ++%
    pushpr p0 (int 2 ++% sh0 p0 (fun sk ->
      int 100 ++% (sk $$> (sk $$ int 3))))
end
```

要运行这个例子，我们提供 `Delimcc` 接口的一个实现，它用 OCaml 的函数和数据类型给出 `Delimcc` 各个操作的指称：

```ocaml
let module M = ExDF(RDelimcc) in M.ans
```

`M.ans` 的指称算出来是 OCaml 的整数 117，正如所料。

对照一下，同一个例子用 delimcc 库写出来是这样的：

```ocaml
let test5 =
  let p0 = new_prompt () in
  10 + push_prompt p0 @@ fun () ->
   2 + shift0 p0 (fun sk -> 100 + sk (sk 3))
```

delimcc 库能和现有的 OCaml 代码原样一起用，什么都无须嵌入，也不必照什么程式来写。控制操作直接给出 OCaml 的值，没有任何包装，因而要给 `shift0` 的结果加上一个数，用普通的 OCaml 加法就行。

再来对照一下，同一个例子用 Haskell 写，采用本页另处介绍的 `CCExc` 实现：

```haskell
test5 = runIdentity . runCC $
  incr 10 . pushPrompt ps $
     incr 2 . shiftP ps $ \sk -> incr 100 $ sk =<< (sk 3)
 where
  incr :: Monad m => Int -> m Int -> m Int
  incr n = ((return . (n +)) =<<)
```

总的说来，可执行的指称语义在实践中不算难用，事实上并不比在 Haskell 里用定界控制单子更麻烦。

=== 版本

当前版本为 2018 年 12 月

=== 参考文献

#link("https://okmij.org/ftp/Denotational.html#eff")[Eff Directly in OCaml]

#link("https://okmij.org/ftp/continuations/Eff/delimcc_semantics.ml")[`delimcc_semantics.ml`]（7K） \
可执行的指称语义，外加两个测试（使用它的示例代码）

#link("https://okmij.org/ftp/continuations/Eff/bench_nondet.ml")[`bench_nondet.ml`]（9K） \
Gasbichler 和 Sperber 的定界控制微基准测试（实现 amb 操作符）。可执行的指称语义在性能上与 delimcc 相当接近。

== 多提示符定界控制的三个新单子变换器

Dybvig、Peyton Jones 和 Sabry 的论文（JFP 2007）所描述的定界 continuation 的单子框架已经有了许多应用，例如公平回溯搜索、final 风格的 zipper 和概率程序设计。积累了丰富的经验以后，我们看出还有些地方可以改进，既能提高效率，更主要的是能方便程序员。下面三个新库是这个增强了的框架的几种新实现。例如，现在提示符可以绑定到顶层标识符上，再也不必显式地传来传去，也不必借助额外的 Reader 单子来传了。在好几个平台上实现定界控制的经验，也使这些新库受益匪浅。

三个库提供的都是单子变换器，都有捕获和重新装入定界 continuation 的基本操作：`pushPrompt`、`shift`、`shift0`、`control`、`takeSubCont/pushSubCont`。三个库都支持多个有类型的提示符，跟 Dybvig、Peyton Jones、Sabry 论文中最初的实现都大不一样。比方说，这些新库没有一个用到 `unsafeCoerce`。三个实现都是从定界控制的规格说明推导出来的，有的从归约语义，有的从定义性解释器。新库更快。

新库之间的差别在于性能、容易理解的程度、对基础单子或提示符类型的约束、提示符的种类以及对全局提示符的支持。三个库名叫 `CCRef`、`CCExc` 和 `CCCxe`。

`CCRef` 库跟 Dybvig、Peyton Jones 和 Sabry 的接口最接近。它是从定义性解释器推导出来的，用的是 FLOPS 2010 论文中介绍并论证过的实现技术。`CCRef` 所实现的单子变换器 `CC` 要求基础单子支持引用单元。换句话说，基础单子必须是类型类 `Mutable` 的成员，也就是必须是 `IO`、`ST`、`STM` 或它们经变换所得的单子。`CCRef` 在原接口上添了常用的 `abortP`，把它作为原语。

从名字也猜得出，`CCExc` 和 `CCCxe` 两个库关系密切。`CCCxe` 是从 `CCExc` 推导出来的 CPS 版。`CCCxe` 有时效率较高，却总是较难看懂。两个库提供的接口一模一样，可以互换。看来 `CCExc` 做定界控制较快，给普通代码带来的开销却较大，`CCCxe` 刚好相反。代码中若有大段大段的确定性计算，其间偶尔停下来又重新启动，用 `CCCxe` 就很划算。

`CCExc` 库是多提示符定界控制的冒泡归约语义最直接的实现。这个库与众不同之处就在于它#emph[不]以 continuation 单子为基础。`CCExc` 的单子是 Error 单子的扩充，是个可重启异常的单子。这个库提供的不是一个单子变换器，而是一族 `(CC p)`，以提示符的种类 `p` 为参数。库里定义了好几种提示符，也欢迎用户自己定义。

提示符的种类与异常的种类本来就相像（FLOPS 2010 论文甚至把提示符叫作“异常类型”或“异常信封”）。`Control.Exception` 定义了像 `BlockedOnDeadMVar` 这样独一无二的全局异常。有些全局异常，如 `ErrorCall`，以出错信息字符串为参数。有些是封闭的全局变体，如 `ArithException`，有固定数目的备选分支。还有个 `SomeException`，可能有任意多个备选分支。用户可以定义自己的异常类型，把它们的可见范围限制在一个模块或一个包之内。最后，甚至还有办法动态地生成各不相同的异常类型#footnote[译注　原文此处作 expression types，据上下文当为 exception types。]，虽然很少有这个需要。

`CCExc` 和 `CCCxe` 两个库支持所有这些种类。处在一个极端的是 `PS w` 这一种。这一种只有一个提示符 `ps`，全局定义，无须传来传去。于是，单子变换器 `(CC (PS w))` 就是普通的单提示符定界 continuation 的单子变换器，回答类型为 `w`。Danvy 和 Filinski 的测试用 Scheme 写是

```scheme
(display (+ 10 (reset (+ 2 (shift k (+ 100 (k (k 3))))))))
```

用 Haskell 写则是

```haskell
test5 = (print =<<) . runCC $
  incr 10 . pushPrompt ps $
     incr 2 . shiftP ps $ \sk -> incr 100 $ sk =<< (sk 3)
```

其中

```haskell
incr :: Monad m => Int -> m Int -> m Int
incr n = ((return . (n +)) =<<)
```

操作符 `(=<<)` 是把参数顺序调过来的 bind，应当读成“按值调用的应用”，类似于 Scheme 这样的按值调用语言里的应用。应用 `f =<< e` 先对参数 `e` 求值，做完它的效应，再把结果传给 `f`，接着对后者求值。应用 `sk 3` 是 `sk =<< (return 3)` 的优化版。

从 `print` 的出现可以看出，`test5` 是个 IO 计算。要是想把 `test5` 的结果当作纯值（一个整数）来取，只须把 `runIdentity` 应用到那个 `runCC` 表达式上。

示例代码文件 `Generator1.hs` 给出了一个用 `PS` 的例子，LogicT 库的 `SRReifT.hs` 是个更大的例子。示例代码文件 `Generator2.hs` 演示了为什么有时需要几个提示符，类型还可能各不相同。`CCExc` 提供好几种容许有多个提示符的办法：封闭并 `P2` 和开放并 `PP`、`PM`、`PD`。开放并就像 `SomeException`。`PD` 这一种提示符还带有一个整数标识符，用来进一步区分类型相同的提示符。因此，`PD` 提示符可以动态生成，要多少有多少。Dybvig、Peyton Jones 和 Sabry 的框架里要求的正是这一点。

说一点历史。`CCRef` 这个实现其实并不新：第一版早在 2005 年就写好了。它启发了 OCaml 中定界控制的直接实现，后者几经提炼，又从抽象机重新推导出来，成了实现定界控制的一般方法。现在的 `CCRef` 正是这个一般方法的应用（事实上，`CCRef` 的代码大多是从 OCaml 翻译过来的）。可见抽象机的确很抽象，却很有用。

=== 版本

当前版本为 2010 年 9 月

=== 参考文献

Hackage 上的 `CC-delcont-alt`、`CC-delcont-ref`、`CC-delcont-exc` 和 `CC-delcont-cxe` 几个包包含以下全部 Haskell 代码。 \
Kido Takahiro（shelarcy）好意调整了代码，并为 Hackage 打好了包。

#link("https://okmij.org/ftp/continuations/CCmonad/CCExc.hs")[`CCExc.hs`]（9K） \
#link("https://okmij.org/ftp/continuations/CCmonad/CCCxe.hs")[`CCCxe.hs`]（9K） \
#link("https://okmij.org/ftp/continuations/CCmonad/CCRef.hs")[`CCRef.hs`]（20K） \
三个库的实现

#link("https://okmij.org/ftp/continuations/CCmonad/Mutation.hs")[`Mutation.hs`]（小于 1K） \
引用单元的基本接口，供 `CCRef` 使用

#link("https://okmij.org/ftp/continuations/CCmonad/CC_Test.hs")[`CC_Test.hs`]（7K） \
回归测试集，附有使用各种提示符的大量例子

#link("https://okmij.org/ftp/continuations/CCmonad/Bench_nondet.hs")[`Bench_nondet.hs`]（10K） \
用来估计使用定界控制的开销的微基准测试。至于这些库给不用定界控制操作符的代码带来的间接开销，这个基准测试就测不出来了。所以它并不切合实际。

#link("https://okmij.org/ftp/continuations/CCmonad/Generator1.hs")[`Generator1.hs`]（3K） \
#link("https://okmij.org/ftp/continuations/CCmonad/Generator2.hs")[`Generator2.hs`]（7K） \
更有意思的示例代码，实现了像 Python 里那样的生成器。第二个文件说明了为什么一个提示符不够用。

#link("https://okmij.org/ftp/gengo/CAG-talk.pdf")[`CAG-talk.pdf`]（168K） \
PDF 的第 57 页定义了多提示符定界控制的冒泡（自底向上）归约语义，`CCExc` 就照着这个定义原样实现。

#link("https://okmij.org/ftp/continuations/implementations.html#denot")[Executable direct denotational semantics of multiprompt delimited control] \
`CCExc` 库看上去正像是以 Haskell 为元语言的可执行指称语义的一个实现。

#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT - backtracking monad transformer with fair operations and pruning] \
`LogicT` 库已经移植到定界控制的新实现 `CCExc` 和 `CCCxe` 上。示例应用之一让计算机自己跟自己在 5×5 的棋盘上下井字棋，我们把它用作新库的宏基准测试。文件 TicTacToe.hs 末尾汇总了结果。新库更快。

== 兼有效应定型、完全可靠性、回答类型修改和多态的定界 continuation

我们介绍 Asai 和 Kameyama 的多态定界 continuation 演算的几种实现。这个演算兼有效应定型、回答类型修改和多态，有许多求之不得的好性质：强可靠性（良类型项不会引起#emph[任何]运行时异常）、主类型、类型推断、CPS 翻译保持类型和相等性、合流性，以及去掉 fix 之后的子演算的强正规化。

这个演算有一个特别漂亮的应用，就是有类型的 sprintf：`sprintf format_expression arg1 arg2 ...`。类型系统保证 `format_expression` 中格式说明符的数目和类型，与 `arg1` 等参数的数目和类型一一相合。只要控制操作符支持回答类型修改和多态，`sprintf` 就能写成一个普普通通的简单函数。

下面这个 Haskell98 实现，第一次在一门随处可用的语言中实现了兼有回答类型修改、多态、效应定型和类型推断的定界 continuation。多亏有了参数化（广义）单子，实现起来只需照着演算的规则直译。还不到一个月，Matthieu Sozeau 便在 Coq 中定义了广义单子的类型类。于是 Coq 也有了类型安全的 sprintf。

=== 版本

当前版本为 2007 年 12 月 12 日

=== 参考文献

Kenichi Asai and Yukiyoshi Kameyama: Polymorphic Delimited Continuations. APLAS 2007 \
#link("http://logic.cs.tsukuba.ac.jp/~kam/paper/aplas07.pdf")

#link("https://okmij.org/ftp/continuations/genuine-shift-reset.txt")[`genuine-shift-reset.txt`]（6K） \
Genuine shift/reset in Haskell98 \
宣布 Haskell 实现的消息，并用参数化（广义）单子来讲解这个实现。2007 年 12 月 12 日（星期三）02:23:52 -0800（PST）发到 Haskell 邮件列表上。

#link("https://okmij.org/ftp/Haskell/ShiftResetGenuine.hs")[`ShiftResetGenuine.hs`]（5K） \
#link("https://okmij.org/ftp/Haskell/SRTest.hs")[`SRTest.hs`]（2K） \
完整的源代码和测试，包括类型安全的 sprintf

#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html")[Type-safe Formatted IO] \
类型安全的 sprintf 和 sscanf 的许多别的实现

#link("https://okmij.org/ftp/Computation/monads.html#param-monad")[Variable (type)state ‘monad’] \
对参数化（广义）单子的描述

Matthieu Sozeau: The Proved Program of The Month - Type-safe printf via delimited continuations \
#link("http://www.lri.fr/perso/~sozeau/repos/coq/misc/shiftreset/GenuineShiftReset.html") \
“在这项工作中，我们定义了广义单子类型类和它的一个特定实例：输入输出类型可变的 continuation 单子。有了后者，就能定义兼有效应定型、回答类型修改和多态的定界控制操作符 shift 和 reset。作为这些操作符的一个应用，我们构造了类型安全的 sprintf。”

#link("https://okmij.org/ftp/Haskell/SRDSL.hs")[`SRDSL.hs`]（4K） \
模拟直接风格 \
OchaCaml 有两大特色，一是 `shift`/`reset` 的类型系统具有回答类型修改和多态，二是控制操作符用的是直接风格。有了前者，就能写出一些用 `Cont` 单子写不出来的定界控制的例子。有了直接风格，就能写出带嵌套应用的表达式，那是应用式程序设计的典型写法。我们试着在 Haskell 中模拟这两个特点，好让 OchaCaml 的例子在 Haskell 里写出来，跟在 OchaCaml 里写的差不多。我们借助 `RebindableSyntax`，尽量把穿针引线、串起参数化单子的那些细节藏起来。

== R5RS Scheme 中的多提示符定界控制

我们展示 OCaml 多提示符定界控制库 delimcc 的 R5RS Scheme 版。从 `cupto` 到 `control`、`shift0`、`shift` 的多提示符版本，这个库把定界控制操作符全都实现了，提供的是 Dybvig、Peyton Jones 和 Sabry 所提接口的一个超集。

这个库靠 `call/cc` 捕获 continuation。凡是用 `call/cc` 来实现定界控制的，包括 Filinski 最初对 shift 的实现，碰上别的效应时都得格外小心，这个库也不例外。这里说的别的效应包括动态绑定、异常，或是另有地方独立使用 `call/cc`。

delimcc 的 Scheme 实现，见证了用 scAPI 来实现定界控制这一办法的通用性。这里的代码是从 `CCRef` 的 Haskell 代码直译过来的。虽然在任何 R5RS Scheme 系统上都能用，但只有在 `call/cc` 实现得很高效的系统上，如 Chez Scheme、Scheme48、Gambit、Larceny，才有理由指望它有好的性能。

把代码特化到只有一个提示符、只有 `shift` 这一个操作符的情形，就得到了 R5RS Scheme 中 `shift`/`reset` 的一种新实现。即便系统对 `call/cc` 的支持很低效，这个实现也有一个好处：#emph[不]泄漏内存。#emph[即使] `call/cc` 复制整个栈，捕获下来、由 `shift` 具体化的 continuation 也只是完整的 continuation 中用得着的那个前缀。换句话说，我们自动得到了所谓的 JAR 技巧（见 Scheme48 发行包里的 shift-reset.scm）。

=== 版本

当前版本为 2009 年 10 月

=== 参考文献

#link("https://okmij.org/ftp/Scheme/delimcc.scm")[`delimcc.scm`]（10K） \
完整的实现

#link("https://okmij.org/ftp/Scheme/delimcc-tests.scm")[`delimcc-tests.scm`]（6K） \
测试集

#link("https://okmij.org/ftp/Scheme/delimcc-simple.scm")[`delimcc-simple.scm`]（7K） \
R5RS Scheme 中普通的 shift/reset \
这个实现是把多提示符的实现特化到单个提示符和 `shift` 操作符而导出的。代码里附有几个回归测试和两个内存泄漏测试。

#link("https://okmij.org/ftp/Scheme/bench-nondet.scm")[`bench-nondet.scm`]（3K） \
Gasbichler 和 Sperber 的一个微基准测试

== 四个 `*F*` 操作符的通用实现：从 control0 到 shift

我们第一次给出 Friedman 和 Felleisen 的全部四个定界控制操作符的#emph[通用]而直接的实现：从 `-F-`（类似 `cupto`），经 `+F-`（又名 `control`），到 `+F+`（又名 `shift`）。这段 R5RS Scheme 代码以两个布尔标志为参数：`is-shift` 和 `keep-delimiter-upon-effect`。两个标志的四种组合对应四个定界控制操作符。我们可以在运行时改变标志，于是就能在运行时把 `shift` 变成 `control`。回归测试代码正是这么做的，因而四个 `*F*` 操作符它都能测。

代码靠 `call/cc` 捕获不定界 continuation，另用一个全局可变单元。结果，这些东西不但够实现 `shift/reset`（Danvy/Filinski），也够实现 `control/prompt` 和别的 `F` 操作符。跟 Sitaram 和 Felleisen 对 `control` 的实现不同，我们的代码用不着判断 continuation 是否相等，也简单得多。我们对四个 `F` 操作符的实现都是直接实现，不靠模拟，因而性能最好。

从这个实现立刻就能得到 `control`/`prompt` 的一个 CPS 变换，从而证实了单中杰（Chung-chieh Shan）的结果。这个变换跟 Dybvig、Peyton Jones 和 Sabry 论文中讨论的那一个几乎完全相同。

=== 版本

当前版本为 1.2，2005 年 7 月 15 日

=== 参考文献

#link("https://okmij.org/ftp/Scheme/delim-control-n.scm")[`delim-control-n.scm`]（7K） \
完整的 R5RS Scheme 实现，附四个定界控制操作符的回归测试

#link("https://okmij.org/ftp/continuations/implementations.html#delimcc-scheme")[Multi-prompt delimited control in R5RS Scheme]

R. Kent Dybvig, Simon Peyton Jones, and Amr Sabry: A Monadic Framework for Delimited Continuations \
JFP, v17, N6, pp. 687--730, 2007

== 定界 continuation 确实能做 dynamic-wind

为了保证发生非局部控制效应时能够释放（以及重新分配）资源，定界控制也需要像 `dynamic-wind` 这样的东西。幸好，有了定界控制操作符，写应用程序的人就能自己写 `dynamic-wind` 了。这个函数不再是原语，不再难以解释，也不再非由语言实现来提供不可。下面给出一段示例代码，推广一下大家熟悉的把异常重新抛出的做法。

`dynamic-wind` 是 Scheme 中最复杂的过程之一。且不说读懂它要花多少时间，单看 R5RS 或 R7RS 草案里对它的描述有多长，就知道了。可是，要防止资源泄漏，这个过程又是少不了的。看看下面这段代码，它在处理文件数据时用 `call/cc` 作非局部退出：

```scheme
(call/cc (lambda (exit)
 (with-input-from-file "file-name" (lambda ()
   (let ((x (read)))
     (if (some-test x) (exit #f))
     (process x))))))
```

Scheme 过程 `with-input-from-file` 负责打开文件，并在返回时把文件关上。可惜，一旦从非局部出口退了出去，文件就一直开着了。

问题还远不止没关文件这么简单。下面的例子里，一次非局部的控制转移就悄悄地破坏了动态绑定的实现。假定我们在写一个美化打印器，为预定的行宽引入了一个动态绑定的参数。我们用所谓“浅绑定”这种高效的办法来实现这个参数。

```scheme
(define current-line-width 80)
(define (with-new-line-width new-lw thunk)
  (let*
    ((old current-line-width)
     (_ (set! current-line-width new-lw))
     (r (thunk))
     (_ (set! current-line-width old)))
    r))

(define (task title)
  (display title)
  (display "Current line width: ")
  (display current-line-width) (newline))

(define (ex2 flag)
  (task "Begin. ")
  (call/cc (lambda (exit)
   (with-new-line-width 120
     (lambda ()
       (task "Inner1. ")
       (if flag (exit #f))
       (task "Inner2. ")))))
  (task "End. "))
```

“Inner”这项任务在它自己的动态环境中执行，这时 `current-line-width` 从缺省的 80 改绑到 120。运行 `(ex2 #f)` 的记录表明，到最后 `current-line-width` 恢复了原值，可是换了 `(ex2 #t)`，到最后 `current-line-width` 还是 120。非局部的控制转移把这个实现弄坏了。

给动态变量重新绑定的时候必须用 `dynamic-wind`，好让正常退出和“不正常”退出都能恢复旧绑定。

```scheme
(define (with-new-line-width-dw new-lw thunk)
 (let ((old #f))
   (dynamic-wind
     (lambda ()                        ; 进入前的 thunk
       (set! old current-line-width)
       (set! current-line-width new-lw))
     thunk                             ; 正事
     (lambda ()                        ; 退出后的 thunk
       (set! current-line-width old))
     )))
```

经由捕获的 continuation 重新进入动态作用域时，这段代码还会恢复新绑定。例子见所附代码。

显然，要是不用 `call/cc` 而用定界 continuation 操作符来作非局部的控制转移，也会碰到同样的问题。定界控制也需要像 `dynamic-wind` 这样的东西。幸好，定界控制又让我们能自己写出 `dynamic-wind`。

我们不用 `shift`，改用一个跟它完全等价的控制操作符 `yield`。许多用 `shift` 的地方，实际上用的就是 `yield`。（既然 `shift` 能用 `yield` 写出来，反过来也一样，表达力就一点也没损失。）

```scheme
(define (yield-record-tag) yield-record-tag)
(define (make-yield-record v k)
  (list yield-record-tag v k))
(define-syntax try-yield
 (syntax-rules ()
   ((try-yield exp (r on-r) (v k on-y))
     (let ((exp-r exp))
       (if (and (pair? exp-r)
                (eq? (car exp-r) yield-record-tag))
         (let ((v (cadr exp-r)) (k (caddr exp-r))) on-y)
         (let ((r exp-r)) on-r))))))
(define (yield v) (shift k (make-yield-record v k)))
```

下面就是 `dynamic-wind` 的实现，用的是标准接口。

```scheme
(define (dyn-wind-yield before-thunk thunk after-thunk)
 (let loop ((th (lambda () (reset (thunk)))))
   (before-thunk)
   (let ((res (th)))
     (after-thunk)
     (try-yield res
       (r r)                           ; 返回结果
       (v k
         (let ((reenter (yield v)))
           (loop (lambda () (k reenter)))))
       ))))
```

它可以原封不动地顶替 R5RS 的 `dynamic-wind`。的确如此，因为 `call/cc` 也可以用 `yield` 写出来。所附代码演示了把 `call/cc` 和 `dynamic-wind` 都用 `yield` 重新实现以后，以前用它们的那些例子怎样照常工作。

所附代码的最后一个例子展示了一个简单的生成器，或者说两个协程，各有自己的动态环境：

```scheme
(define (ex7)
 (task "Begin. ")
 (for-loop (lambda ()                  ; 生成器
   (with-new-line-width-yl 120
     (lambda ()
       (task "Inner1. ")
       (yield 1)
       (task "Inner2. ")
       (yield 2)
       (task "Inner3. "))))
   (lambda (v)                         ; 循环体
     (display "Yielded value: ") (display v) (newline)
     (task "Loop body. ")))
   (task "End. "))
```

从运行记录可以看到，切换协程也就切换了 `current-line-width` 的绑定，切进来、切出去，如是数次。

我们已经说明，有了定界控制操作符，尤其是 `yield`，就能实现像 `dynamic-wind` 这样的 `finally` 一类的构造。只要记得 `yield` 就像个可以（多次）重启的异常，便会看出，这个实现跟用异常处理原语实现 `finally` 的标准办法十分相似。

=== 版本

当前版本为 2008 年，2012 年 3 月略有修订

=== 参考文献

#link("https://okmij.org/ftp/continuations/dyn-wind.scm")[`dyn-wind.scm`]（9K） \
完整的 Scheme 代码，包含实现和许多例子

#link("https://okmij.org/ftp/continuations/against-callcc.html#dynamic_wind")[The dynamic-wind problem]
