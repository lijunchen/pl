#import "../common.typ": *

= 反对 call/cc 的理由 <oleg-against-callcc>

#note[原文：#link("https://okmij.org/ftp/continuations/against-callcc.html")[An argument against call/cc]，当前版本为 1.2 版，2012 年 8 月，作者最后更新于 2012 年 8 月 9 日。]

我们反对把 `call/cc` 当作语言的核心特性，即当作唯一要原生实现、其余一概交给库去实现的那个特殊控制操作。原语 `call/cc` 是一个#emph[糟糕的抽象]——下文会从“糟糕”的种种含义上说明这一点——而它捕获整个程序的 continuation，这在实际中并没有用处。费尽力气高效地捕获整个 continuation，唯一的回报是还得再费更多的力气，去绕开对整个 continuation 的捕获。无论对使用者还是实现者，更好的是一组精心挑选、一般程度各异、彼此的交互经过深思熟虑的控制原语。

== 引言

`call-with-current-continuation`，即 `call/cc`，作为控制的终极抽象，其一般性很诱人。这一个操作符似乎就能表达全套控制特性：异常、线程、协程、生成器、`amb`、非确定性。既然 `call/cc` 能白白送来这一切，又何必花时间去实现异常或生成器？回报如此可观，提供 `call/cc` 原语便成了绝对命令，成了理所当然该做的事。

这种一般性，或许还有“进一次房间却出来两次”的那种迷人魔力，又或许是 `call/cc` 让人轻易就能写出无法局部推理、令人费解的代码——这些让 `call/cc` 成了一种膜拜的象征，成了每个#emph[酷]的实现者都要追求的东西。本文意在提个醒：指出这一控制抽象之糟糕，揭示实现和使用它时的种种陷阱。下面概括本页其余部分将要阐述的反对理由。

/ 即便在理论上，`call/cc` 的表达力也不强: 单凭 `call/cc` 这一个控制操作符，可以证明连异常都实现不了，更不用说其他控制特性了，见 #link("https://okmij.org/ftp/continuations/undelimited.html#delim-vs-undelim")[Vast difference between delimited and undelimited continuations]（亦见本文集所收的《不定界 continuation 是余值而不是函数》）。

/ 缺乏可组合性: 不定界 continuation 不能组合——#link("https://okmij.org/ftp/continuations/undelimited.html#introduction")[不定界 continuation 不是函数]（已收入本文集的《不定界 continuation 是余值而不是函数》）。捕获的不定界 continuation 本质上是一个向后的标签，可以不顾任何词法作用域地 `goto` 过去，即使当前过程已经结束也照样可以。用 `call/cc` 编程，比 Dijkstra 那封著名的信所抨击的 Fortran 和 Algol 中的 `goto` 还要缺乏结构。

/ 内存泄漏: 使用 `call/cc`——无论是直接使用，还是包含在库函数中——很容易泄漏大量内存。如何以可移植的方式堵住这些漏洞，尚不清楚。

/ 无法避免的性能损失: 通过 `call/cc` 把控制特性实现为库，会带来严重而无法避免的性能损失：`call/cc` 捕获的是所谓可多次调用（multi-shot）的逃逸 continuation，对大多数其他控制特性来说都是杀鸡用牛刀。用 `call/cc` 实现线程或生成器，就好比借助 shell 转义来实现 IO 库。

/ `call/cc` 能实现 `shift`？问得好: 所谓 `call/cc` 加一个可变单元就能实现其他一切控制操作符，这个说法#emph[只有]在严苛的条件下才成立。其他一切控制操作都必须严格按照规定的方式用 `call/cc` 来实现，而这些方式效率低下、浪费资源。常见的用引用单元实现动态绑定的做法被排除在外。就连 `call/cc` 本身也不许独立使用。只要违反这些苛刻的条件，`call/cc` 就无法按照生成器、线程、`shift` 等的语义来实现它们，于是就无法在保持抽象、隐藏实现细节的前提下对程序进行推理。

/ dynamic-wind 问题: 要写出能自行清理、不泄漏资源的健壮的库，`call/cc` 必须辅以另一个原语：`dynamic-wind`。而加上 `dynamic-wind`，又加剧了 `call/cc` 在推理上，尤其是在性能上的问题。

/ 不定界 continuation 在实践中并不存在: `call/cc` 捕获的 continuation 总是在 REPL 或会话边界处定界。因此，实践中的 `call/cc` 可以用定界控制来表达，不必作为核心特性来支持。

无论理论还是实践，都不足以支持把 `call/cc` 实现为语言的核心特性。这个控制操作符并没有白白送给我们什么，也没有省下任何实现工作，反而带来问题、缺陷，以及更多的问题。

== 前人之言

`call/cc` 的好处早有人质疑，最著名的是 Matthias Felleisen，早在 2000 年。他的那条消息值得全文引用：

#quote(block: true)[
  你们当中有多少人在大型程序中使用 call/cc 和 continuation 对象（而不是用 lambda 来模拟 continuation）？“我们”真的用它来实现协程、回溯、线程以及别的什么吗？

  Scheme 真的需要 call/cc 吗？

  ［别开枪。关于 call/cc 的方方面面我写过许多论文，但如今我们在构建大型系统，应当重新审视这些问题。我很希望自己在这里是错的。］
]

其他语言使用 `call/cc` 的经验也引起了类似的怀疑，甚至是反对。Ruby 解释器的开发者之一、Ruby 虚拟机的开发者 Koichi Sasada（笹田耕一），在 Continuation Fest 2008 上作了一个关于 Ruby 中 `call/cc` 的报告，他这样总结：

- Ruby 的完整 continuation 有害
  - 产生大量大量的缺陷
  - 除了实验性代码，没有人使用 `callcc` 方法
- Ruby 1.9 及以后的版本把 `callcc` 特性踢到了库里，以此解决这个问题
  - Ruby 2.0 会包含这个库吗？

他的报告不厌其详地讲述了 call/cc 给语言开发者带来的痛苦，并且表明（还有其他一些内容），用 `call/cc` 实现线程在实践中效果非常糟糕。

最近，在讨论 Scheme 修订#super[7]报告草案时，人们又争论了是否废弃 call/cc。本页概括并扩展了其中的主要论点。

=== 参考文献

Matthias Felleisen: Re: continuations and threads \
2000 年 3 月 18 日发布在 SRFI-18 讨论列表上的消息。 \
#link("http://srfi.schemers.org/srfi-18/mail-archive/msg00013.html")

Koichi Sasada: Ruby Continuation (or: Ruby continuation considered harmful) \
2008 年 4 月 13 日在日本东京 Continuation Fest 2008 上所作的报告。 \
#link("http://www.atdot.net/~ko1/pub/ContinuationFest-ruby.pdf")

R7RSWG1 Proposal: Clarifying and potentially removing call/cc \
R7RS 邮件列表上的讨论，2012 年 2 月至 3 月。 \
#link("http://scheme-reports.org/mail/scheme-reports/msg02780.html")

== 内存泄漏

`call/cc` 有一个一眼就能看出的实际问题：内存泄漏。实际只需要 continuation 的一个前缀，却捕获了整个 continuation，这就使得 continuation 中那段不需要的后缀所引用的对象无法被垃圾回收。

这个问题在最直截了当的情形中就已出现，比如用 `call/cc` 实现生成器的标准做法。把一个生成器转换为流（惰性列表），再以尾递归的方式枚举它、不积累任何数据，几秒钟之内内存就会耗尽。相反，如果用不会泄漏的 `shift` 来写这个生成器，同样的流转换和枚举代码只需常量内存。用 `call/cc` 时，所枚举的流的头部被捕获的完整 continuation 中那段不需要的部分引用着。于是新生成的流元素无法被垃圾回收，最终填满整个内存。

在可移植的 R#super[n]RS Scheme 中如何堵住这一内存泄漏，似乎没有好的答案。蹦床（trampoline）虽能修复泄漏，却会改变程序的行为，导致不断地进行动态的回卷与重卷（unwinding and rewinding），影响动态环境、当前端口等。下一节会提到几个例子。

下面是另一个非常简单的例子，它依赖于 Filinski（POPL 1994）用 `call/cc` 实现 `shift` 的标准做法。

```scheme
         (define (leak-test1 identity-thunk)
           (let loop ((id (lambda (x) x)))
               (loop (id (identity-thunk)))))
```

按照定界控制的语义，`(reset (shift k k))` 是恒等函数。求值 `(leak-test1 (lambda () (lambda (x) x)))` 会在常量内存中一直循环下去。然而，如果求值 `(leak-test1 (lambda () (reset (shift k k))))`，程序在几秒之内就会崩溃：它已分配了半个 GB 的内存，还在索要更多。解释其中的问题，留给读者作练习。

因此，Scheme48 收入了一份修正过的 POPL 1994 代码——用了所谓的 JAR hack——其中使用了#emph[内部]过程 `with-continuation` 和 `null-continuation`。这些内部原语的出现，第一次让人怀疑：用 `call/cc` 把定界控制实现为库特性，在实践中是否真的可行。

=== 参考文献

#link("https://okmij.org/ftp/continuations/gen-leak.scm")[`gen-leak.scm`]（2K） \
可移植的 Scheme 代码，演示捕获完整的（比需要的更长的）continuation 所造成的内存泄漏。

#link("https://okmij.org/ftp/continuations/shift-reset.scm")[`shift-reset.scm`]（\<1K） \
POPL 1994 中用 `call/cc` 实现 `shift` 的代码。

== `call/cc` 能实现 `shift`？问得好

Filinski 在 POPL 1994 的论文中表明：“可组合 continuation 构造本身可以用普通的、不可组合的一等 continuation 加上一份状态来表示。”简而言之，`shift` 可以用 `call/cc` 和一个可变单元来实现。在 Scheme、SML 或其他系统中，`shift` 通常确实就是这样实现的。一等不定界 continuation 加上可变单元就能表达一等定界控制——这一事实已成为常识，常被用来为 `call/cc` 作为核心控制操作符的存在辩护。

遗憾的是，POPL 94 这一出色结果的背景、目标和适用范围，从而其附带条件，常常被人遗忘。POPL 94 的结论常被用到其预定的适用范围之外，造成种种问题和混乱。本文重提 POPL 94 的动机和限制。实际的语言系统无一例外地违反了这些附带条件，使 POPL 94 的结果不再适用。这时再用 POPL 94 中以 `call/cc` 实现 `shift` 的做法，就会造成混乱，因为这个实现不再符合 `shift` 的语义。我们给出两个简单的反例，展示依据 `shift` 的语义预测的结果与实际观察到的结果之间的差异。

问题恰恰出在 `call/cc` 捕获的是整个 continuation，而不是它的一个前缀。在 POPL 94 的框架内，`call/cc` 的这一行为不成问题，因为这个框架预设 `shift` #emph[是唯一的效应]（其他效应都用它来实现）。#emph[就连] `call/cc` 也只能出现在 `shift` 的实现中，不能另作他用。而在实践中，异常或动态绑定等带效应的操作是独立实现的，这就打破了 POPL 94 的主要假设，暴露出捕获整个 continuation 的问题。在这样的实际情形下，`call/cc` 实现不了 `shift` 或其他控制特性。它们必须作为原语来提供。

回顾一下 `shift` 和 `reset` 的标准小步归约语义：

```scheme
         E[ (reset v) ]              ---> E[v]
         E[ (reset C[ shift k e ]) ] --->
                E[(reset
                    (let ((k (lambda (x) (reset (C[x])))))
                    e))]
```

其中 `e` 是任意表达式，`v` 是值，`E[]` 是任意求值上下文，`C[]` 是不含 `(reset [])` 的求值上下文。正如 POPL 94 所写：“`shift` 捕获（并抹去）直到动态地包围它的最近的 `reset` 为止的求值上下文（每个程序都在一个隐式的、包围一切的 `reset` 中运行），并把这个上下文作为普通函数传给它的参数。”关于这一小步语义的讨论，可参见例如 Asai 和 Kameyama 在 APLAS 2007 上的论文。POPL 94 用的是 `shift` 和 `reset` 的 CPS 语义，它与小步语义一致。

为了演示，我们使用一个 R5RS Scheme 系统（如 Petite Chez 和 Scheme48），以及 POPL 94 中用 `call/cc` 实现 `shift` 的原始代码——还有 Scheme48 发行版中收入的、修正了内存泄漏的版本。SML 也写过类似的例子。我们用 R5RS 过程 `with-output-to-file` 把 `display` 的输出重定向到文件。这个过程连同 `current-output-port` 都是动态绑定的实例。我们也可以不用 `with-output-to-file`，而用可移植的通用动态绑定实现 SRFI-39，或者 Scheme48 中的 fluid 之类的内建设施。在所有这些动态绑定的实现中，都会出现同样的问题。

第一个反例表明，在 POPL 94 的代码中，`shift` 对其体求值时并没有移除捕获的 continuation，这与它的小步语义相悖。我们把归约语义应用于下面的代码：

```scheme
         (reset
           (with-output-to-file "/tmp/t" (lambda ()
              (shift k (display "shift")))))
```

上下文 `E[]` 为空，上下文 `C[]` 是 `(with-output-to-file "/tmp/t" (lambda () []))`。这段代码应当一步归约为（去掉对 `k` 的无用绑定）

```scheme
         (reset
           (display "shift"))
```

它在标准输出上打印。然而，对原代码求值，标准输出上却什么也看不到。对代码做一步小步归约，得到的结果与原代码的结果不同。

第二个反例表明，`shift` 捕获的定界 continuation 的行为不像函数。调用这个“函数”时，它会改变其调用的上下文。下面的代码

```scheme
         (reset (begin (shift f f) (display "shift")))
```

捕获定界上下文，把它具体化为函数并返回。按照 `shift` 的小步语义，上下文 `C[]` 是 `(begin [] (display "shift"))`。因此我们预期

```scheme
         (let ((captured-k
                      (reset (begin (shift f f) (display "shift")))))
           (with-output-to-file "/tmp/t" (lambda ()
              (captured-k #f))))
```

与下面的代码行为相同：

```scheme
         (let ((expected-captured-k
                      (lambda (x) (reset (begin x (display "shift"))))))
           (with-output-to-file "/tmp/t" (lambda ()
              (expected-captured-k #f))))
```

然而，对这两个表达式求值，结果并不相同。后一段代码在标准输出上什么也不打印：`display` 的输出如预期那样重定向到了文件。而对前一段代码求值，`display` 的输出出现在标准输出上，文件却是空的。令人不安的还不只是预测结果与观察结果之间的差异：我们达不到一个实际的目标，即在调用捕获的 continuation 时重定向输出。

如果使用可移植的 SRFI-39 动态绑定实现，或者内建的 parameter（Chez Scheme）或 fluid（Scheme48），也会出现同样的两个问题。把 POPL 94 的 SML 代码与 SML 原生的异常混用，同样会导致无法依据 `shift` 的语义预测程序的行为。这些都是实际问题。单中杰（Chung-chieh Shan）在 ICFP 06 上的报告（见 PDF 第 31 页，幻灯片 13）展示了一个 OCaml 示例程序，它用一个以 `shift` 写成的生成器来枚举文件内容。这个程序还依靠异常处理来确保枚举结束时——无论正常结束还是异常结束——文件总会被关闭。如果使用 POPL 94 的 `shift` 实现和 OCaml 原生的异常，文件就可能没有关闭。因此，POPL 94 的实现可能导致极难发现的缺陷。

查看一下 POPL 94 的代码，就能看出问题所在。

```scheme
         (define *shift
           (lambda (f)
             (call-with-current-continuation
               (lambda (k)
                 (*abort (lambda ()
                           (f (lambda (v)
                                (reset (k v))))))))))
```

对 `E[ reset(C[ *shift (lambda (g) e) ]) ]` 求值，会捕获 `C[]`，并把它具体化为函数 `(lambda (v) (reset (k v)))`，其中 `k` 代表 `E[reset(C[])]`，即 `shift` 表达式的整个上下文。在某个上下文 `E'[]` 中调用捕获的 continuation 时——即 `E'[(lambda (v) (reset (k v))) v']`——结果是 `E[ reset(C[v']) ]`。调用者的上下文 `E'[]` 被移除了，这不是人们对函数所预期的行为。如果 `C[v]` 抛出一个异常，`E[]` 中有它的处理器而 `E'[]` 中没有，那么小步语义预测这个异常#emph[不会]得到处理。而在 POPL 94 的代码中，这个异常却会得到处理。行为之所以出现分歧，恰恰是因为 `call/cc` 捕获了整个 continuation。

必须强调，这些问题之所以出现，是因为 POPL 94 的代码被用到了其预定范围之外。Filinski 的宏伟目标——他在 POPL 94 和 POPL 99 的论文中成功地实现了它——是证明：只要宿主系统提供 `call/cc` 和一个可变单元，整个单子效应栈就完全可以在用户层面作为库来实现。这一出色的表达力结果只涉及程序的观察等价，对效率和内存需求一概不论。

于是，Filinski 的工作为我们的困境提供了第一种解决办法：所有单子效应都应当按照 POPL 94—POPL 99 框架所规定的方式实现。这样就能用效应的语义对程序进行推理，观察与预测之间不会出现分歧。顺便提一句，ICFP 06 上关于定界动态绑定的论文就演示了这种办法。然而要付出沉重的代价（即使不考虑实践中出现的某些效应组合无法在 POPL 99 框架中表达这一事实）。所有效应都必须严格按照 POPL 99 框架中描述的那样，用 `shift`、最终用 `call/cc` 来实现。异常、动态绑定和状态，即便根本不需要捕获 continuation，也真的必须用 `call/cc` 来实现。每次对可变单元或动态单元解引用都要捕获一次 continuation，性能会糟糕透顶。据我所知，没有哪个系统是（举例来说）通过 continuation 来实现动态绑定的。然而，只要有一种效应设施是在 POPL 99 框架之外实现的，就打破了这个框架的假设，再也不能依赖它了。

另一种办法是原生地实现控制操作，#emph[并且]设法对它们之间的交互进行推理。如果需要 `shift`，就得不依赖 POPL 94 来编写它。ICFP 06 的论文顺带提到了一个能与 Scheme48 动态环境协同工作的 `shift` 实现。这段代码必然要用到 Scheme48 的内部原语，因而不可移植。OCaml 的 `delimcc` 库提供了若干能与 OCaml 原生异常协同工作的控制操作符。这段代码同样依赖于 OCaml 运行时系统的内部原语。

因此，在实践中，如果需要某种形式的定界控制，就必须把它作为原语提供。实践中不能依靠 `call/cc` 加上可变状态。看来 `call/cc` 没有存在的理由。

=== 参考文献

Andrzej Filinski: Representing Monads. POPL 1994

Andrzej Filinski: Representing Layered Monads. POPL 1999

#link("https://okmij.org/ftp/continuations/shift-reset.scm")[`shift-reset.scm`]（\<1K） \
POPL 1994 中用 `call/cc` 实现 `shift` 的代码。

#link("https://okmij.org/ftp/continuations/traps.scm")[`traps.scm`]（3K） \
正文中各例的完整 R5RS 代码。

#link("https://okmij.org/ftp/continuations/traps-srfi.scm")[`traps-srfi.scm`]（5K） \
#link("https://okmij.org/ftp/continuations/traps-s48.scm")[`traps-s48.scm`]（3K） \
另外两个例子的完整代码，用到了动态绑定：或是原生的（fluid），或是作为可移植的库实现的（SRFI-39）。前一个文件应当能在任何 R5RS Scheme 系统上运行。后一个文件使用 Scheme48 的 fluid 变量，以及修正了内存泄漏的 POPL 94 代码（它是 Scheme48 发行版的一部分）。两种情形都会出现同样的问题。

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#DDBinding")[Delimited Dynamic Binding]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》） \
论文第 4.1 节表明，蹦床在语义上并不透明。论文附有为多种语言系统编写的大量代码，演示把动态绑定与用 `call/cc` 实现的定界控制混用时出现的问题。

== 无法避免的性能损失

用 `call/cc` 实现控制特性，性能天生就差。操作符 `call/cc` 捕获的是所谓可多次调用的逃逸 continuation，让一次过程调用可以返回好几次。这种一般性要以性能为代价，却很少用得上。例如，异常根本不需要捕获 continuation，更不用说可多次调用的 continuation 了。把异常实现为原语，比用控制操作符来模拟要容易得多，效率也高得多。就连 R7RS Scheme 如今也规定了专门的异常处理设施；而在此之前，可移植的 Scheme 程序只能依靠 `call/cc`。同理，像 CLU 和 Python 中那样的简单生成器，在线性栈上用标准的函数调用就能实现，也不需要捕获 continuation。它们同样应当原生实现，而不是用更强大、更昂贵的控制操作符来模拟。由于 `dynamic-wind` 的缘故，用 `call/cc` 实现线程和协程的代价令人无法接受，下文将会讲到。

人们常常注意到，几乎在所有情况下，捕获的 continuation 至多被调用一次。Dybvig 等人和 Feeley 都表明，一次性（one-shot）continuation 的实现效率要高得多。可多次调用的 continuation 唯一的用武之地，似乎就是非确定性。而更好的非确定性抽象，如生成器，早已见于 Icon 以及 Scheme 的前身之中。

经验表明，`call/cc` 在一般性与性能之间作了糟糕的权衡。用 `call/cc` 把异常和其他一切控制设施实现为库函数，结果是个坏主意。

=== 参考文献

Carl Bruggeman, Oscar Waddell and R. Kent Dybvig: Representing Control in the Presence of One-Shot Continuations \
PLDI, 1996, pp. 99-107 \
#link("http://citeseerx.ist.psu.edu/viewdoc/summary?doi=10.1.1.41.3782")

#link("https://okmij.org/ftp/Computation/generators.html")[Generators: the API for traversal and non-determinism]（本文集所收的《生成器：遍历、迭代与非确定性的 API》）

== dynamic-wind 问题

原语 `dynamic-wind` 被证明是 Scheme 最具争议的特性之一，在 1998 年、2001 年及以后的 comp.lang.scheme 上引发了长时间的争论。这是一个奇怪的原语：没有它不行，有了它也不行。我们将会看到，真正的罪魁祸首是 `call/cc`。dynamic-wind 是为了缓解 `call/cc` 的资源泄漏问题而引入的，它本身却成了问题。

支持 `dynamic-wind` 的理由是，它让人能编写终结器，从而在函数正常或异常退出时释放资源。如果一个函数要处理文件、数据库连接等，它的 continuation 就会包含对这些资源的引用。continuation 一旦被捕获，这些资源就仍被引用着，无法释放——要等到这个 continuation 本身被垃圾回收才行，而那可能很晚才会发生。对数据库连接这类稀缺资源来说，这种泄漏可能是无法接受的。引入操作符 `dynamic-wind`，就是为了让我们能编写在函数局部或非局部退出时调用的终结器，以释放资源。由于在函数内捕获的 continuation 可以再次被调用，`dynamic-wind` 还让我们能编写余终结器（co-finalizer），在重新进入时重新获取资源。`dynamic-wind` 的另一个用途，是把高效的浅动态绑定实现为库函数，见 SRFI-39。

令人意外的是，反对 `dynamic-wind` 的理由与此相同。这个操作符让我们能编写在每次非局部退出时都会调用的终结器。因此，如果用 `call/cc` 来实现“轻量级线程”，那么每一次线程切换——从一个函数非局部地退出，非局部地进入另一个函数——都会触发终结器和余终结器，释放并重新获取资源。即便是被认为重量级的操作系统进程上下文切换，也不会把进程中的所有文件都关闭再重新打开。操作符 `dynamic-wind` 使得用 `call/cc` 实现轻量级线程成为不可能。

`dynamic-wind` 的存在本身就宣判了 `call/cc` 的罪状。首先，它表明 `call/cc` 并不是唯一的核心控制原语：语言开发者还得编写 `dynamic-wind`。其次，`dynamic-wind` 使得用 `call/cc` 写成的生成器、线程和其他控制操作的性能代价高得离谱，开发者别无选择，只能把这些控制操作也实现为原语。如果所有有意思的控制操作都实现为原语，又何必需要 `call/cc`？

资源管理中常用的一种纪律是区域。按其本性，区域不应允许跨越它们捕获 continuation：区域给 continuation 定了界。

=== 参考文献

William D Clinger, Matthias Blume and others \
R5RS call/cc & dynamic-wind in terms of r4rs \
comp.lang.scheme 上的讨论串，1998 年 5 月 15 日至 24 日。

dynamic-wind \
comp.lang.scheme 上的讨论串，2001 年 10 月 31 日至 11 月 13 日，共 143 条消息。

#link("https://okmij.org/ftp/continuations/implementations.html#dynamic-wind")[Delimited continuations do dynamic-wind]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）

== 不定界 continuation 在实践中并不存在

不定界 continuation 本身似乎没有什么实际用处：至少，我一直在寻求只用 `call/cc` 的实际应用，却始终没有人给我看过。据我所知，在所有实际的程序中，`call/cc` 都是在尽可能地模拟某种定界控制操作，往往简单到只是异常或生成器。

很能说明问题的是，真实的 Scheme 系统所实现的 `call/cc` 反正从来不会捕获整个 continuation：许多 Scheme 系统在 REPL 或线程周围放置了隐式的控制定界符。这些隐式的定界符很容易察觉：例如，在 Petite Chez 或 Scheme48 中，代码

```scheme
         (let ((k0 #f))
           (call/cc (lambda (k) (set! k0 k)))
           (display 0)
           (k0 #f))
```

会打印出无穷无尽的 0。如果把每个操作单独放在一行（由各自的 REPL 求值）：

```scheme
         (define k0 #f)
         (call/cc (lambda (k) (set! k0 k)))
         (display 0)
         (k0 #f)
```

输出就只是 `0 #f`。

至少在会话边界（也就是调试提示符，即 Chez Scheme 中的“Cafe”）处放置控制定界符——如果不是在每个 REPL 周围的话——是有充分理由的。Alan Bawden 在其论文第 3 节中论证过，由 call/cc 捕获的 continuation 不应“跨越层次”（在会话之间往来）。

因此，捕获直到 REPL 或其他此类边界为止的 continuation 的 `call/cc`，很容易用 `shift` 或其他定界控制操作符写出来。除了接口上表面的差异，只在整个程序外围放一个 `reset` 的 `shift`，其行为就与 `call/cc` 一模一样。事实上，Scheme48 发行版中的文件 `scheme/misc/shift-reset.scm` 就展示了这样一个用 `shift` 实现的 `call/cc`（文件中称为 `cwcc`）。这段代码大约从 1994 年起就在 Scheme48 中了。

=== 参考文献

Alan Bawden: Reification without Evaluation \
AI Memo, AIM-946, 1-Jun-1988 \
#link("http://hdl.handle.net/1721.1/6461")

== 结论

把 `call/cc` 作为核心控制特性提供出来，并用它来实现其他一切控制设施，结果是个坏主意。性能、内存与资源泄漏、实现的难易、使用的难易、推理的难易，无不反对 `call/cc`。如果真有某个特殊的控制特性应当实现为原语、其余的都交给库，那也不是 `call/cc`。

很可能根本没有这样的特性，至少从实践的角度看是这样。一个语言实现可能需要支持好几个控制原语。我们必须想清楚它们是什么，以及如何对它们之间的交互进行推理。我觉得这一设计空间还没有得到充分的探索。在实现、使用各种控制操作符和框架并借助它们进行推理方面，我们还需要更多的经验。
