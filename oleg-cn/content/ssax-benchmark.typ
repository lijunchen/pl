#import "../common.typ": *

= 比较 SSAX 与 Expat 这两个 XML 解析器的功能与性能 <oleg-ssax-benchmark>

#note[原文：#link("https://okmij.org/ftp/Scheme/SSAX-benchmark-1.html")[Comparing SSAX and Expat XML parsers in features and performance]，作者最后更新于 2003 年 5 月 9 日。]

+ 基准测试简介
+ Expat 与 SSAX
+ 性能基准测试结果汇总
+ 为什么用 SSAX？
  + SSAX 的 API 更好
+ 对评论的答复
  + 为什么选 XML 树作为基准测试的输入文件
  + 这个基准测试对 Expat 公平吗？
  + SSAX 真的是引用透明的吗？
  + 如果把 Expat 包装进 Scheme，性能会怎样？
+ 参考文献

本文用一个基准测试比较 C 和 Scheme 的 XML 解析器的性能，并给出结果。从中可以看出，与最好的 C 代码相比，Scheme 的性能如何。我们还讨论 SSAX 与 Expat 在功能和用户接口上的差别。

本页最初汇编自 2001 年 11 月 1 日和 5 日贴在 comp.lang.scheme 新闻组上的两篇文章，又补充了对常见评论的答复。本页报告的是最新的基准测试结果，针对的是撰写本文时 SSAX 的当前版本。

== 基准测试简介

这个基准测试是给一个表示满二叉树的 XML 文档“去标签”，文档形如

```xml
     <node><node><node><node><leaf>0</leaf><leaf>1</leaf></node>
                       <node><leaf>2</leaf><leaf>3</leaf></node></node>
                 <node><node><leaf>4</leaf><leaf>5</leaf></node>
                       <node><leaf>6</leaf><leaf>7</leaf></node></node></node>
           <node><node><node><leaf>8</leaf><leaf>9</leaf></node>
                       <node><leaf>0</leaf><leaf>1</leaf></node></node>
                 <node><node><leaf>2</leaf><leaf>3</leaf></node>
                       <node><leaf>4</leaf><leaf>5</leaf></node></node>
     </node></node>
```

叶节点的内容是一个只有一位数字的串。说得高深一点，我们计算的是文档根的 `string-value`。

== Expat 与 SSAX

为了让比较有意义，需要先讨论 Expat 和 SSAX 的输入模型。

Expat 是#emph[最]快的 XML 解析器 \[Expat-tutorial\]，由 James Clark 用 C 写成。它是个 SAX 解析器。使用 Expat 的应用程序必须打开 XML 文件或流，把其中的数据一块块读进内存，再把这些块交给 Expat，同时指明块的大小以及是否为文档的最后一块。应用程序也可以把整个文档都载入内存，作为单独一块交给 Expat。解析器专门针对这种情形做了优化，因为 Expat 尽可能地使用共享子串。第一个基准测试程序 `string-value.c` 把整个文档读进内存，交给 Expat，请解析器计算串值。表示一棵深度为 15 的满二叉树（32768 个叶节点，总大小 884,723 字节）的 XML 文档，`string-value.c` 处理它只花了 0.05 秒用户时间。这确实很快。

Expat 的输入模式假定调用它的应用程序必须知道文档在哪里结束。否则应用程序就无法从流中读取文档，不论是整个读还是分块读。如果输入文档是从普通文件中读出的，要知道什么时候读完很容易，操作系统会告诉我们。如果 XML 文档包在 MIME 或其他信封里，要确定它在哪里结束就不那么容易了。再者，如果从（tcp）管道中取文档，可能无法立即判断什么时候该停止读取。而且，如果一不留神多读了一个字符，就会阻塞，甚至可能死锁。

SSAX 也是个 SAX 解析器 \[SSAX\]，完全用 Scheme 写成。SSAX 采用另一种输入模型：它不靠应用程序给它喂数据，而是自己从给定的输入端口读取字符。SSAX 最多只往前多读一个字符，而且只在解析器确信这个要预读的字符一定可得时才这么做。不必告诉 SSAX 文档在哪里结束；相反，SSAX 解析完一个根元素（或其他元素）时会告诉你。因此，SSAX 可以放心地用在管道上，用来处理一个文件中的多个文档，或者处理文档中选定的部分。

因此，要有意义地比较 SSAX 与 Expat，需要另一个基准测试程序：`string-value-by-one.c`。它先把 XML 文档载入一块内存缓冲区，然后把缓冲区的内容一次一个字符地交给 Expat。处理与上面相同的 XML 文档（深度为 15 的满二叉树），`string-value-by-one.c` 花了 0.34 秒用户时间。

SSAX 的基准测试 `string-value-ssax.scm` 与 `string-value-by-one.c` 完全等价。这段 Scheme 代码同样载入 XML 文档，把那块内存缓冲区作为串端口打开，再把端口交给 SSAX。处理同一个文档，它花了 0.32 秒用户时间。

基准测试 `string-value-ssax-ss.scm` 也是 Scheme 代码：它是 `string-value-ssax` 的一个变体，依靠一个自定义函数 `substring->symbol`。如果这个符号已经见过，该函数就不再复制子串。\[SSAX-benchmarks\] 中的文件 substring-symbol.c、read-NCName-ss.scm 和 string-value-ssax-ss.scm 给出了更多细节。

基准测试的完整代码是 SourceForge 上 SSAX 项目的一部分 \[SSAX-benchmarks\]。

== 性能基准测试结果汇总

#align(center, table(
  columns: 5,
  align: right,
  stroke: none,
  [], [string-value], [string-value \ -by-one], [string-value \ -ssax], [string-value \ -ssax-ss],
  [bench1-file15.xml \ `884,723` 字节], [`0.05s` \ `241`], [`0.34s` \ `25`], [`0.32s` \ `842`], [`0.28s` \ `1503`],
  [bench1-file16.xml \ `1,769,459` 字节], [`0.09s` \ `483`], [`0.68s` \ `49`], [`0.65s` \ `2353`], [`0.57s` \ `3744`],
  [bench1-file17.xml \ `3,538,931` 字节], [`0.18s` \ `963`], [`1.38s` \ `97`], [`1.31s` \ `5311`], [`1.12s` \ `8391`],
  [bench1-file18.xml \ `7,077,875` 字节], [`0.36s` \ `1926`], [`2.74s` \ `193`], [`2.58s` \ `10283`], [`2.24s` \ `14431`],
  [bench1-file19.xml \ `14,155,763` 字节], [`0.73s` \ `3850`], [`5.52s` \ `385`], [`5.52s` \ `16381`], [`4.61s` \ `20846`],
  [bench1-file20.xml \ `28,311,539` 字节], [`1.43s` \ `7698`], [`11.04s` \ `770`], [`11.17s` \ `26513`], [`9.64s` \ `32411`],
))

上表中的所有数都是先热身运行两次、再连续运行三次所得结果的中位数。上面的数是用户时间，单位为秒；下面的数是 `getrusage()` 报告的页回收次数。页回收次数与进程的内存需求有关（虽然不是直接相关）。用户时间和页回收次数只反映解析器所用的资源；应用程序启动以及把文档载入内存时所用的资源不计在内。

计时是精确的：由 `getrusage()` 报告，用的是微秒级的虚拟时钟。系统时间微不足道。例如，基准测试 string-value-ssax-ss 处理文件 bench1-file20.xml 的系统时间#footnote[译注　原文作 “system type”，按文意应为 “system time”。]是 0.22 秒，约占总时间的 2%。所有基准测试都在一台 FreeBSD 4.6.2-RELEASE 系统上运行，CPU 为 Pentium IV 2GHz，内存 1GB。上面的数所反映的活动完全在内存中进行，没有任何 I/O——既没有应用程序的 I/O，也没有与虚拟内存相关的 I/O。没有发生缺页。Scheme 程序的页回收次数很多，多半是因为初始的堆分配。堆增长到某个阈值之后，增速就明显放慢了：请注意，Scheme 基准测试处理大的 XML 文件时，页回收次数的增长是次线性的。

我们用的 Expat 库是 1.95.5 版，作为 FreeBSD 软件包安装。FreeBSD 的其他几个组件也依赖这个库。C 代码用 gcc 2.95.3 编译，选项为 -O2。我们用的 Scheme 系统是 Bigloo 2.4b，它本身是用标志 `-O3 -fomit-frame-pointer -mcpu=i686` 编译的。完整的选项及其他编译细节列在 Makefile 中 \[SSAX-benchmarks\]。

最引人注目的是 string-value-by-one 和 string-value-ssax-ss 这两列的对比：一个大型的、有实际意义的 #strong[Scheme] 程序，即一个 XML 解析器，跑得比写得很好的等价 C 程序可测地#strong[更快]！一些 XML 性能基准测试 \[Parser-benchmark\] 表明，即便最快的 Java XML 解析器（XP）也比 Expat 慢一个数量级；基于 Expat 的 Perl 和 Python 解析器\[原文如此！\]（对大文件）比 Expat 慢 20–25 倍。可见 SSAX 解析器在性能上颇有竞争力。非常感谢 Manuel Serrano 和他出色的优化编译器 Bigloo。我还必须强调，SSAX 是个纯函数式解析器。整个解析器及其所有处理器都是完全引用透明的。

== 为什么用 SSAX？

尽管 SSAX 与 Expat 有些相似之处（这连我自己都感到意外），SSAX #emph[并不是] Expat 的 Scheme 翻版。SSAX 意在成为一个工具箱，用来完成各种与标记相关的任务。最近演示过一个例子：解析（或许不合法的）HTML \[HTML-parsing\]。用 SSAX 写一个 HTML 解析器／词法分析器真是太容易了。不过，SSAX 与 Expat 的主要差别在于 SSAX 的接口更好。

=== SSAX 的 API 更好

SSAX 的应用接口比 Expat 的 API 有几项优势。用户提供的各个事件处理器之间不得不共享的、特定于应用的状态，SSAX 把它减到了最少。特别是，有了 SSAX，就用不着维护元素栈了，几类常见的错误也就随之消失了。SSAX 是用 Scheme 的一个纯函数式子集写的。因此，事件处理器是引用透明的，程序员写起来、推理起来都要容易些。事件驱动的 XML 解析之所以能有这样一个表达力更强、更可靠而又更易用的应用接口，是因为解析引擎实现成了一个增强的树 fold 组合子，它完整地刻画了深度优先树遍历的控制模式。

一篇关于 Expat 的教程文章 \[Expat-tutorial\] 把 Expat 该怎么用讲得很清楚。用户的应用程序几乎肯定得有

#quote(block: true)[一个良好的栈机制，以便记住当前的上下文……你可能想放在栈上的东西，是当前打开的元素及其属性。在开始处理器中把这些信息压入栈，在结束处理器中把它弹出。]

把这段描述与下面这个 SSAX 应用程序比较一下。它把 XML 文档转换成（为清楚起见而简化的）SXML：

```scheme
     (define (simple-XML->SXML port)
       (reverse
        ((SSAX:make-parser
          NEW-LEVEL-SEED
          (lambda (elem-gi attributes namespaces expected-content seed)
          '())

          FINISH-ELEMENT
          (lambda (elem-gi attributes namespaces parent-seed seed)
            (cons (cons elem-gi (reverse seed)) parent-seed))

          CHAR-DATA-HANDLER
          (lambda (string1 string2 seed)
            (if (string-null? string2) (cons string1 seed)
                (cons* string2 string1 seed)))

         )
         port '())))
```

可以看到，`simple-XML->SXML` 不需要任何栈来记住当前的上下文，也就用不着在多次回调之间维护栈，检查下溢等错误。SSAX 的回调几乎什么也不用做。处理器越简单，写起来、推理起来就越容易。

== 对评论的答复

=== 为什么选 XML 树作为基准测试的输入文件

用 XML 表示的树有许多深层#emph[嵌套的元素]。处理这样的文档能让解析引擎得到充分的锻炼。相比之下，加了标记的莎士比亚戏剧（另一种常用的基准测试输入文件）大部分是字符数据，用不上多少元素解析引擎的功夫。

=== 这个基准测试对 Expat 公平吗？

#quote(block: true)[
#emph[最引人注目的结果是，Scheme 应用程序只比一个写得很好的同类 C 应用程序慢 1.4 倍。] \
是啊，可那得先把 C 应用程序拖慢 7 倍才行。
]

与 `string-value.c` 相比，不论 `string-value-by-one.c` 多承受了多少开销，`string-value-ssax-ss` 也同样承受了这些开销。这个基准测试加给 Expat 的开销，并不比加给 SSAX 的多。因此，对两个解析器的比较是公平的，也是有意义的。

SSAX 本可以写得像 Expat 那样，接受任意大小的数据块；也可以把整个文档读进内存，再从内存中解析。正如基准测试所示，从内存解析并避免一切串复制，能把性能提高 7 倍。可是我觉得那种解决办法不能令人满意。我确实要从管道中解析 XML 文档；这些文档常常是即时生成的，所以我不知道文档最终会有多大。在这种情况下，不先对输入流做一番“预解析”，我就无法把文档载入内存。而且，有些文档实在太大，根本载入不了内存，SSAX 却能处理。

我们应当指出，如果某个应用程序需要类似 Expat 的输入模式，在 SSAX 中也能做到。不仅如此，借助一个通用的迭代翻转过程，我们还能把 SSAX 变成一个 XML 拉取式解析器，详见 \[SSAX-pull\]。

=== SSAX 真的是引用透明的吗？

SSAX 的标题注释及其他地方都强调过：输入端口被当作一个线性的、只读一次的参数来对待。这种技巧与 Clean 的做法相似。Clean 中的 I/O #emph[是]引用透明的。

由于 SSAX 把端口当作只读一次的参数，

```scheme
     (let ((result (foo port))) ...)
```

与

```scheme
     (let-values (((result new-port) (foo* port))) ... )
```

等价，如有需要，前者可以#emph[机械地]变换成后者。对于不加节制地使用赋值的代码（也就是不引用透明的代码），一般无法做这类变换。

简而言之，Clean 有多引用透明，SSAX 就有多引用透明——而 Clean 的引用透明性是已经证明了的。

=== 如果把 Expat 包装进 Scheme，性能会怎样？

#quote(block: true)[姑且这么说吧：如果把 Expat 包装成 Scheme 的原始对象，再从解释器里调用 Expat，你认为性能会怎样？]

如果从 Scheme 解释器里调用 Expat，性能应该和 Perl 或 Python 对 Expat 的包装差不多 \[Parser-benchmark\]。

这些包装在文档较小时起步不错；但文档大小增加到 3 MB 左右时，包装后的 Expat 就比原本的 Expat 慢 20–30 倍。原因在于从 Expat 代码中调用 Perl/Python 回调的代价，以及在语言边界两侧转换串和其他数据的相关代价。

== 参考文献

\[Expat-tutorial\] Clark Cooper. Using Expat. September 01, 1999. \
#link("http://www.xml.com/pub/a/1999/09/expat/index.html")

\[SSAX\] SSAX and SXML at SourceForge. \
#link("http://ssax.sourceforge.net/")

\[SSAX-benchmarks\] SSAX and Expat benchmarks. \
#link("http://cvs.sourceforge.net/cgi-bin/viewcvs.cgi/ssax/SSAX/benchmarks/")

\[Parser-benchmark\] Clark Cooper. Summary of XML Parser Performance Testing. May 05, 1999. \
#link("http://www.xml.com/pub/a/Benchmark/exec.html")

\[HTML-parsing\] #link("https://okmij.org/ftp/Scheme/xml.html#HTML-parser")[Permissive parsing of perhaps invalid HTML]（已收入本文集的《XML 与 Scheme》）

\[SSAX-pull\] #link("https://okmij.org/ftp/Scheme/xml.html#SSAX-pull")[XML pull parsing and SSAX]（已收入本文集的《XML 与 Scheme》）

\[Expat-vs-SSAX thread\] Expat vs. SSAX, C vs. Scheme (Bigloo)。2001 年 11 月 1 日（星期四）13:41:22 -0800 和 11 月 5 日（星期一）13:40:16 -0800 贴在 comp.lang.scheme 新闻组上的两篇文章。
