#import "../common.typ": *

= Scheme 小小奇趣 <oleg-scheme-misc>

#note[原文：#link("https://okmij.org/ftp/Scheme/misc.html")[Little Oddities]，作者最后更新于 2007 年 11 月 4 日。]

- 单子、Scheme 与 `IO`
- 用计算机语言表达形式证明：Y Scheme
- 用惰性病毒把一张（循环的）表摊平
- Scheme 中的惰性 Fibonacci #emph[流]：值还是宏
- 自我传播的（#emph[有传染性]的）Lisp 代码
- #link("https://okmij.org/ftp/continuations/undelimited.html#fix-callcc")[自应用是 `call/cc` 的不动点]（已收入本文集的《不定界 continuation 是余值而不是函数》）
- 把多值看作一种效应。单子式反射与具体化
- Scheme 中的 zipper
- #link("https://okmij.org/ftp/continuations/implementations.html#generic-control")[从 `control0` 经 `control` 到 `shift`]：一个通用的 R5RS 实现（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
- 实现关键字参数和默认参数，函数的资源数据库
- #link("https://okmij.org/ftp/c++-digest/Lambda-CPP-more.html")[C++ 与 Scheme 中的 lambda 抽象之比较]（已收入本文集）
- CL/Scheme 的四个求值器及其 `bottom` 项
- 静态类型与动态类型相交融：在 ML 中用 Scheme 编程
- #link("https://okmij.org/ftp/Scheme/closure-eqv.html")[“可变”闭包的等价性]（已收入本文集的《“可变”闭包的等价性，以及 Scheme 代码中避免捕获的自由变量改名》），以及避免捕获的自由变量改名
- #link("https://okmij.org/ftp/c++-digest/index.html#pointer-closure")[充当闭包的 C 指针]（已收入本文集的《C++ 帖子选集》）
- 关于闭包的两个误解
- 对开放代码作 `eval` 求值
- 把 `IF` 当作纯函数
- 逻辑程序设计的滋味
- 计算 Scheme 对象树中的点对和其他叶子有多少
- 柯里化、去柯里化与 `fold` 组合子
- 作为自指集合的单位类型
- Alpha 编辑器的 Scheme 模式
- #link("https://okmij.org/ftp/c++-digest/computable-include.txt")[用 C 预处理器#emph[搞点 Scheme 式的花样]：可计算的 `#include`]：一篇讲 `C` 的文章，但带着 `Scheme` 的弦外之音
- #link("https://okmij.org/ftp/Computation/index.html")[（函数式）程序设计与计算]（另一组文档）（已收入本文集的《程序设计与计算》）
- #link("https://okmij.org/ftp/Algorithms.html#Eratosthenes-sieve")[埃拉托色尼筛法及其他数筛]（已收入本文集的《算法与数据结构》）
- #link("http://conway.rutgers.edu/~ccshan/wiki/blog/posts/Quines/")[自我引用的不动点]：Scheme 和 MetaOCaml 中的 quine（另一个网站）

== 摊平（循环的）表时的惰性求值与惰性递归

摊平一张表的非传统办法：让它感染一种#emph[惰性病毒]。这个算法真正只用常数的工作空间。原表的每个原子元素恰好访问一次；元素既不克隆、不复制，甚至在内存里都不挪动。这个摊平器是真正的尾递归，还有#emph[尾传染性]。它也能处理循环表这种“无穷”的数据结构。

=== 版本

当前版本为 1.1，1997 年 10 月 20 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/flatten-list.scm")[flatten-list.scm]（3K） \
源代码

#link("https://okmij.org/ftp/Scheme/virus-flattener.txt")[Flattening a (cyclic) list by a lazy virus]（已收入本文集的《用惰性病毒压平（循环）表》）（纯文本文件） \
介绍这个技巧的文章，1997 年 10 月 20 日星期一 18:19:12 GMT 贴在新闻组 `comp.lang.scheme` 上

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）

== 单子、Scheme 与 `IO`

用单子做 I/O、调用 C 函数以及其他#emph[交互]，其魅力在 Haskell 里展现得最为光彩夺目。不过，用单子表达的#emph[惰性 I/O] 更多是个风格问题，在别的语言里也能惟妙惟肖地模拟。例如 Scheme 既允许毫无约束的、带副作用的交互，也允许“纯的”单子式 IO——所有对外界的效应都只由一个特定的执行者来完成。

“lazy string-append and HTML generation”这条消息给出了单子的另一个例子，用在串的拼接上。与其把 `string-append` 应用于一张串的表，不如“假定”这个操作已经做了，让串的表保持原样。如果还要拼接更多的串，就把相应的表连接起来。连接操作也可以假定已经做了：`(append l1 l2)` 就用 `(list l1 l2)` 来表示。这样得到的一棵串片段树#emph[指称]拼接后的串：`string-append` 动作是隐含的，并没有真正执行。说不定我们根本就不需要显式的 `string-append`：如果得到的串是要写出去的，那就改为遍历这棵树，按顺序 `display` 各个片段。

在这种表述中，`list` 扮演单子的角色，确切地说是 `IO ()`。把两个原子或两棵树 x 和 y 放进一张表，就#emph[指称]先写 `x` 再写 `y` 的动作，但并不执行这个动作。单子公理都满足。

=== 版本

当前版本为 1.1，1998 年 3 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/monadic-io.txt")[展示这种单子式方案的 USENET 文章]（已收入本文集的《Scheme 中的单子式 I/O》）（纯文本文件） \
文章“Monadic scheme of I/O”，1998 年 3 月 29 日星期日 21:45:07 GMT 贴在新闻组 `comp.lang.scheme`、`comp.lang.lisp`、`comp.lang.functional` 上

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》） \
其中定义了 `cout`

Philip Wadler, How to Declare an Imperative - ACM Computing Surveys, 1997, v. 29, N3, pp. 240-263.

#link("http://srfi.schemers.org/srfi-13/mail-archive/msg00072.html")[lazy string-append and HTML generation] \
2000 年 2 月 9 日星期三 20:47:58 GMT 发到 SRFI-13 讨论邮件列表上的一条消息。

#link("https://okmij.org/ftp/Scheme/monad-in-Scheme.html")[Scheme 中的单子式程序设计]（已收入本文集） \
在 Scheme 中做单子式程序设计的一个例子，把某个状态单子的 Haskell 代码和相应的 Scheme 代码并排列出。

== 用计算机语言表达形式证明：Y Scheme

看来，一门算法语言不仅能实现算法，还能陈述关于实现的复杂度及其他性质的命题，并表达这些命题的严格证明的逻辑。下面所引的两篇 USENET 文章表明，可以用 Scheme 对它自己的代码作形式推理。

第一篇文章对某个优先队列算法提出一个断言，并给出形式证明。这为下一篇文章铺好了背景：那篇文章对这个形式证明作了#emph[反思]。我觉得不可思议的是，用的竟是同一门语言——Scheme——来：

- 实现一个算法，
- 写下一个命题，说明该算法在某种特定情形下构造出的树是什么形状，
- 表达这个命题的#emph[严格的]归纳证明。

2003 年 9 月贴出的另一篇文章表明，Scheme 的宏展开器是个很好的证明辅助工具。

#emph[真的可以用 Scheme 来思考。]

=== 参考文献

#link("https://okmij.org/ftp/Scheme/priority-queue-complexity.txt")[一篇 USENET 文章，形式证明某个优先队列实现的复杂度。]（已收入本文集的《优先队列与树堆：效率和复杂度证明》）（纯文本文件） \
文章以“Can one prove complexity of priority queues?”为题，于 1998 年 10 月 12 日星期一 23:51:39 GMT 贴在新闻组 `comp.lang.scheme` 上

#link("https://okmij.org/ftp/Scheme/Scheme-meta-language.txt")[一篇对上文作反思的 USENET 文章]（已收入本文集的《用计算机语言表达形式证明：以 Scheme 论 Scheme》）（纯文本文件） \
文章以“Expressing formal proofs in a computer language: Y Scheme”为题，于 1998 年 10 月 18 日星期日 20:58:45 GMT 贴在新闻组 `comp.lang.scheme`、`comp.theory`、`sci.logic` 上

#link("https://okmij.org/ftp/continuations/undelimited.html#fix-callcc")[自应用是 `call/cc` 的不动点]（已收入本文集的《不定界 continuation 是余值而不是函数》） \
证明关于反复应用 `call/cc` 的那条定理时，宏展开器起了重要作用。证明依靠 CPS 变换，而变换由一个 syntax-rule 宏完成。另一个宏把管理性的可约式归约掉，让项更便于比较。

== 实现关键字参数和默认参数，函数的资源数据库

这篇文章试图以相当一般的方式来谈函数的关键字参数和默认参数：

#quote(block: true)[
  用位置参数调用函数时，函数的参数表就是，嗯，一张表。在 Scheme/Perl 中它确实是一张表；考虑到 stdarg/varargs 机制，在 C/C++ 中某种程度上也是。要允许关键字参数，参数表就应当变成一张关联表，或者说一部“字典”，参数要在里面查找。领会了这一点，在任何语言中都能实现关键字参数和默认参数。
]

文章讨论了几种实现办法，并用 Scheme、C++、Perl 和少许 Haskell 的代码片段加以展示。这些例子都是完整、可运行、自成一体的。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/keyword-arguments.txt")[Implementing keyword and default arguments, function's resource database]（已收入本文集的《实现关键字参数和默认参数：作为环境的参数表》）（纯文本文件） \
1998 年 10 月 27 日星期二 20:55:50 GMT 贴在新闻组 `comp.lang.dylan`、`comp.lang.clos`、`comp.lang.scheme`、`comp.functional` 上的文章

#link("https://okmij.org/ftp/Scheme/macros.html#keyword-args")[带关键字参数（带标号的参数）的宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

#link("https://okmij.org/ftp/Haskell/polyvariadic.html")[Haskell 中真正的关键字参数]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）

#link("https://okmij.org/ftp/papers/Database_as-a_language.ps.gz")[`Database_as-a_language.ps.gz`]（33K） \
Database as-a (OO)P language: late binding, delegation, inheritance, and the Fragile Base Class problem \
查找关键字参数的值，是最简单的一种数据库查询：在符号表中搜索，查询函数的环境。这篇论文认为，形形色色的面向对象“物种”，都源于底层的数据库兼环境的结构各不相同——数据及其标号就存放在这些数据库兼环境中。反过来，对这些数据库的查询怎样表述、怎样执行，与相应的面向对象系统有多强大、多有表达力，关系极大。

#link("https://okmij.org/ftp/Scheme/Request-Language.html")[请求气象产品的一门委托语言及其解释方案]（已收入本文集） \
一个生产系统的例子，它建立在多层默认值和各种范围、各种一般程度的配置之上。

== 关于闭包的两个误解

这篇文章讨论关于闭包的两个误解：

/ “闭包就是一等函数的同义词”: 其实，纯函数式语言可以有一等抽象而没有闭包。闭包只是一种优化技术。
/ “闭包在创建的那一刻捕获其环境，因此不受创建与求值之间状态变化的影响”: 环境与状态并不是一回事。一般说来，闭包并不捕获状态，所以会受状态变化的影响。

=== 版本

当前版本为 1.1，2003 年 5 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/closures-assignment.txt")[文章正文，附示范用的 Scheme 代码。]（已收入本文集的《闭包、赋值与环境》）（纯文本文件） \
文章以“Re: Closures without assignment”为题，分两条消息贴在新闻组 `comp.lang.functional` 上，时间是 2003 年 5 月 28 日星期三 15:45:19 -0700 和 2003 年 5 月 29 日星期四 16:39:58 -0700

== Scheme 中的 zipper

zipper 是指向数据结构内部的一种可更新而又纯函数式的游标。用它可以替换数据结构（如树或项）深处的某一项，而无须任何变更（mutation）。结果与旧结构尽可能多地共享组成部分。旧的数据结构仍然可用；如果以后想“撤销”这次操作，这一点很有用。

zipper 是具体化为数据结构的#emph[定界 continuation]。不知为何，讲 zipper 的文献很少讨论这个想法。Scheme 有一等 continuation 和定界 continuation，所以推导和使用 zipper 都容易得多。

下面这篇文章给出 zipper 的 Scheme 实现及用法，例子取自与遗传程序设计相关的一个实际问题。

=== 版本

当前版本为 1.2，2004 年 10 月 25 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/zipper-in-scheme.txt")[Zipper in scheme]（已收入本文集的《Scheme 中的 zipper：遍历函数的导数》）（纯文本文件） \
这篇文章的第一版于 2004 年 10 月 24 日星期日 16:19:36 -0700 贴在新闻组 `comp.lang.scheme` 上

#link("https://okmij.org/ftp/Scheme/xml.html#SXML-diff")[用更新游标联合处理两个不可变的 SXML 文档]（已收入本文集的《XML 与 Scheme》）

#link("https://okmij.org/ftp/continuations/")[Continuation 与定界控制]（已收入本文集）

zipper data structure \
#link("http://www.nist.gov/dads/HTML/zipper.html")

Ralf Hinze and Johan Jeuring. Weaving a Web \
Journal of Functional Programming 11(6), pages 681 - 689, 2001. Technical report ICS Utrecht University, UU-CS-2001-33. \
#link("http://citeseer.ist.psu.edu/hinze01web.html")

Martin Gasbichler and Michael Sperber \
Final Shift for Call/cc: Direct Implementation of Shift and Reset. ICFP 2002, pp. 271-282 \
#link("http://citeseer.ist.psu.edu/gasbichler02final.html") \
这篇文章讲了多方面的内容，其中解释了 Danvy/Filinski 在 R5RS Scheme 中对 shift/reset 的实现。

== 把多值看作一种效应。单子式反射与具体化

怎样看待 Scheme 中的多值？这里换一种看法，希望不那么令人困惑：把多值看作一种计算上的#emph[异常]。函数 `values` 以多于或少于一个参数调用时，根本不返回，而是抛出一个异常。文章定义了一种翻译，把 R5RS Scheme 翻译成一种没有多值、但有 SRFI-12 异常的 Scheme。

和任何效应一样，多值不是一等的。不过，我们可以把效应转换成它的指称。指称是一等值，可以存放在数据结构中，可以传给函数，也可以从函数返回。我们还可以把效应的指称变回效应本身。第一种操作——从效应到其指称——叫作（单子式）具体化；它的逆操作叫作（单子式）反射。文章详细阐述了 R5RS Scheme 中多值效应的这一对反射／具体化操作。

第二篇文章写得更早，演示了其他效应的具体化／反射，例如运行时异常（如对空表取 `car`）。用这种技术，错误处理可以是词法作用域的。我们要指出，用异常编程类似于多线程编程。把异常具体化，就能把对异常的处理挂起，从而引入“临界区”。换句话说，有了具体化／反射，用异常编程就成了“协作式多线程”，而不是“抢占式多线程”。

=== 版本

当前版本为 1.1，2003 年 10 月 21 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/multiple-values-effect.txt")[Multiple values as an effect]（已收入本文集的《把多值看作效应》）（纯文本文件） \
这篇 USENET 文章最初于 2003 年 10 月 21 日星期二 13:11:27 -0700 贴在新闻组 `comp.lang.scheme` 上

#link("https://okmij.org/ftp/Scheme/reified-exceptions.txt")[Reified exceptions]（已收入本文集的《具体化的异常：给 (car '()) 加 1》）（纯文本文件） \
文章表明，其他效应，如除以零或对空表取 `car`，也可以具体化，从而当作一等值来处理。文章最初以“Re: multilambda implementation: recreational macrology challenge!”为题，于 2002 年 6 月 10 日星期一 13:16:23 -0700 贴在新闻组 `comp.lang.scheme` 上

== 逻辑程序设计的滋味

这段代码开发了一个极简的逻辑程序设计系统：刚好够人尝尝这个概念的滋味。贯穿始终的想法是：逻辑程序设计就是逻辑变量与“非确定性函数”（即可以返回多于或少于一个结果的“函数”）的结合。我们还尝试了逻辑程序的多世界语义，把逻辑变量当作量子力学中的量来处理，而合一就是“测量”。 \
这段代码试图把 Kanren 提炼到最简单的形式。

=== 版本

当前版本为 1.1，2006 年 5 月 10 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/sokuza-kanren.scm")[sokuza-kanren.scm]（16K） \
R5RS Scheme 代码。其实代码没多少，文件的大部分是注释。

#link("http://kanren.sourceforge.net")[Kanren]：一个声明式的应用式逻辑程序设计系统 \
Scheme 中一个更完善的逻辑程序设计系统，是《The Reasoned Schemer》一书的基础

== 对开放代码作 `eval` 求值

下面的文章讲把开放代码传给 `eval` 的难处和变通办法。所谓开放代码，指的是含有自由变量的代码，这些变量在 Scheme 报告环境（Scheme report environment）中没有绑定。这些自由变量大概是指主程序——即调用 `eval` 的程序——里的绑定。这样做的动机是：主程序要编译，却仍能用 `eval` 对定制脚本求值（也就是解释执行），并通过绑定在编译过的主代码与解释执行的定制脚本之间交换数据。

第一篇文章表明，R5RS 其实并不保证 `(interaction-environment)` 所指称的环境包含主程序中的全部绑定，甚至一个都不保证。交互环境里放哪些绑定，R5RS 交给实现去决定。我们给出几段代码，说明依赖交互环境的危险：行为可能因主程序是编译执行还是解释执行而不同。

第二篇文章给出一个变通办法：在编译代码与 `eval` 求值的代码之间共享绑定。这个办法在任何 R5RS 系统上都#emph[保证]可行。它隐式地把要求值的代码封闭起来，并隐式地维护这个封闭环境——同时给人一种在对开放代码求值的错觉。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/interaction-env-unreliable.txt")[Re: define-top-level-value]（已收入本文集的《在自定义环境中求值，以及为何不能依赖交互环境》）（纯文本文件） \
2003 年 8 月 10 日星期日 15:51:18 -0700 贴在新闻组 `comp.lang.scheme` 上的文章

#link("https://okmij.org/ftp/Scheme/eval-in-env.txt")[Re: Eval and Define]（已收入本文集的《在自定义环境中求值，以及为何不能依赖交互环境》）（纯文本文件） \
附有代码和运行记录的文章，最初于 2001 年 12 月 30 日星期日 15:41:44 -0800 贴在新闻组 `comp.lang.scheme` 上

== CL/Scheme 的四个求值器及其 `bottom` 项

Common Lisp/Scheme 系统内置的求值器不止一个，而是四个。除了运行时求值器，还有编译时求值器（宏展开器）和读入时求值器。此外，读取输入和按字符分派也可以看作对项求值。这些引擎有的实现的是应用序、按值调用的 lambda 演算，有的则是更强大的正规序求值器。两类求值器的差别，在遇到含 #emph[bottom] 子项的项时格外明显。bottom 项（也许叫“无底”项更恰当）是#emph[专门设计]来让求值器陷入永不停歇的空转的。对应用序求值器来说，`bottom` 即便作为参数嵌在别的项里，也同样致命；正规序求值器有时却能逃脱 `bottom` 的魔掌。

这篇文章为全部四个求值器各给出 bottom 项，并说明其中一些求值器怎样应付这种疯狂的输入。读入器／词法分析器的 bottom 项尤其值得一提——它是一个#emph[字符]，读不进来，因为它简直要把读入器逼疯。不过，词法分析器的惰性可以成为它的救星。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lambda-calculi-of-Scheme.txt")[Lambda-calculi of four built-in CL/Scheme evaluators]（已收入本文集的《CL 与 Scheme 内建的四个求值器各是什么 lambda 演算》）（纯文本文件） \
1999 年 7 月 11 日星期日 22:33:16 GMT 贴在新闻组 `comp.lang.functional`、`comp.lang.lisp`、`comp.lang.scheme` 上的文章

== Scheme 中的惰性 Fibonacci #emph[流]：值还是宏

（可能无穷的）流虽然不是 Scheme 内置的，模拟起来却相当容易。下面第一篇文章给出一个#emph[流]式的 Fibonacci 序列，是从先前发表的一段 Haskell 代码改写来的，那段代码确实很漂亮。第二篇文章表明，Scheme/CL 的宏展开模拟了 Haskell 函数的非严格计算。

Haskell 代码（Art Duncan 写的）

```haskell
fibs = 1 : 1 : pointwise (+) fibs (tail fibs)
```

Scheme 代码

```scheme
(define fibs (l-cons 1 (l-cons 1 (pointwise + fibs (e-cdr fibs)))
```

Scheme 宏代码

```scheme
(defmacro fibs () '(1 1 . (zipWith add (fibs) (tail (fibs)))))
```

=== 版本

当前版本为 1.1，1998 年 12 月 23 日及 2002 年 2 月 15 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lazy-Fibonacci.txt")[Lazy Fibonacci Scheme]（已收入本文集的《Scheme 中的惰性斐波那契数列》）（纯文本文件） \
附有完整代码和运行记录的文章，1998 年 12 月 23 日星期三 15:01:28 贴在新闻组 `comp.lang.scheme` 上

前文“摊平（循环的）表时的惰性求值与惰性递归”一节 \
Scheme 中惰性流的又一个例子

#link("https://okmij.org/ftp/Scheme/lazy-macro-computation.txt")[Haskell functions as CL/Scheme macros]（已收入本文集的《把 Haskell 函数写成 CL 或 Scheme 的宏》）（纯文本文件） \
2002 年 2 月 15 日星期五 14:40:19 -0800 贴在新闻组 `comp.lang.functional` 和 `comp.lang.scheme` 上的文章

Art Duncan 的总结“Follow Up: Tail Recursive Fibonacci Programs”，1999 年 1 月 7 日贴出。总结的末尾有一段引人入胜的讨论，讲在严格语言中编写惰性计算的一般规则。

== 静态类型与动态类型相交融：在 ML 中用 Scheme 编程

Robert Harper 说过，动态类型是静态类型的一个特例。这篇文章就是要简单地演示这一事实。我们给出几个例子，用 Scheme 程序的风格写 ML（OCaml）代码，把潜在类型的好处发挥到极致，不写任何类型标注。这些 ML 代码的特色有：

- 内涵多态的函数#footnote[译注　原文此处及下一条作 intentionally（有意地），应为 intensionally（内涵地），与最后一条一致。]：Scheme 的 `display`
- 元素各有不同内涵类型的表
- 带可变个数的多态参数的函数：`*`
- 自应用组合子
- 高阶的、多变元的、内涵多态的函数：Scheme 的 `for-each`

我们只限于 Scheme 的纯函数式子集。引用和一等 continuation 不难添上。“Scheme”过程用高阶语法表达。和真正的 Scheme 一样，嵌入的 Scheme 过程接受参数的表。

有人也许会说，`String`、`Proc` 这样的数据类型构造子的出现，以及显式使用应用函数 `s_app`，让 Scheme 的嵌入不够完美。但我们必须指出，在“Scheme”用户代码里，数据类型构造子只出现在字面量处。可以把 `Str` 缩写成 `S`、`List` 缩写成 `L`、`Int` 缩写成 `I`，写成 `L[S"string"; I(1); L[]]`。然后宣布 `S"..."` 就是串字面量的#emph[语法]，等等。顺带一提，`ocamlbuild` 似乎恰恰采用了这种做法。类型标签既然可以看作字面量语法的一部分，如果真有此意，camlp4 可以让语法更好看些。

`s_app` 本可以取个更短的名字，或者做成中缀操作符，外观也许会好些。元语言仍然是有类型的，所以万一漏写了 `s_app`，立刻就会得到类型错误。和在 Scheme 中一样，可以写把整数应用于串的式子，不管它多么荒谬：`s_app I(1) L[S"x"]`。这段代码只要从不执行，就不会出错。但不可以写 `I(1) L[S"x"]`，因为那不是合法的对象层表达式。说得不太正式一点，OCaml 的类型检查器强制了嵌入的动态语言的语法……

代码平淡无奇——这正是要点所在。在静态类型语言中定义和使用 Universal 类型，确实容易得让人难为情。代码里没有一个类型标注，看上去和 Scheme 代码一样是动态类型的。源语言仍然是 OCaml，静态类型依然在，程序员随时可用。所以 ML 提供的是动态类型编程与静态类型编程的交融，二者的比例由程序员来定。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/scheme.ml")[scheme.ml]（7K） \
注释完备的 OCaml 源代码 \
最初发表在文章“ML as Scheme: Dynamic typing in a strongly-typed language”中，该文于 2000 年 11 月 29 日星期三 04:32:40 GMT 贴在新闻组 `comp.lang.scheme` 和 `comp.lang.functional` 上

#link("https://okmij.org/ftp/Scheme/scheme-ml.txt")[后续文章]（已收入本文集的《把 ML 当作 Scheme：强类型语言中的动态类型》）（纯文本文件） \
进一步讨论静态类型与动态类型的交融，2000 年 11 月 30 日星期四 03:50:57 GMT 贴出

Nicolas Pouillard：#link("http://gallium.inria.fr/~pouillar/")[ocamlbuild] \
在 OCaml 中嵌入类似 Scheme 的多态表的一个例子。他们不写 `S"..."` 而写 `A"..."`，不写 `L[...]` 而写 `S[...]`。那个 ocamlbuild 插件的例子很能说明问题。

== 柯里化、去柯里化与 `fold` 组合子

这篇文章的主题是实现一个 `uncurry` 组合子：

```scheme
(uncurry f a1 a2 ...an) ==> (((f a1) a2) ... an)
```

以及一个 `lambda-curried` 特殊形式：

```scheme
(lambda-curried (a1 a2 ... an) body) ==>
     (lambda (a1) (lambda (a2) .... (lambda (an) body)))
```

文章起因于这样一个问题：把 `uncurry` 表示成 `uncurry-1` 的重复，并#emph[证明]这种表示是对的。然后我们说明 `uncurry` 和 `curry` 与左折叠、右折叠组合子有什么关系。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/curry-fold.txt")[Re: Currying and Uncurrying in Scheme]（已收入本文集的《柯里化、反柯里化与 fold》）（纯文本文件） \
2000 年 9 月 2 日星期六 00:55:21 GMT 贴在新闻组 `comp.lang.scheme` 上的文章

== 自我传播的（#emph[有传染性]的）Lisp 代码

在严格的 LISP 中实现循环表的一个奇特例子。奇就奇在有个函数每被调用一次，就在表中#emph[传播自己]一步，活像生物病毒的行为。

=== 版本

当前版本为 1.1，1994 年 8 月 11 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/circular-list-infections.txt")[circular-list-infections.txt]（已收入本文集的《感染循环表：会自我感染的代码》）（7K） \
说明和 eLISP 源代码

== 把 `IF` 当作纯函数

在大多数语言中，`IF` 都有特殊的地位：它是语句，或者是特殊的语法形式。人们不禁要问：`IF` 能不能是个普通函数？答案是能，前提是能以某种方式显式指定对分支参数作惰性求值。

文章给出了 Scheme 中的几种解法，以及它们怎样逐字翻译成 Python。讨论串中还有人指出，Scheme 中的纯 `IF` 函数与 Smalltalk 中的条件表达式惊人地相似。

Barry Margolin 在他的跟帖中对这个话题作了极好的总结：

#quote(block: true)[
  这是一场关于语言设计的讨论：`IF` 需要是特殊形式吗？还是可以用其他已有的原语构造出来？答案是可以，唯一需要的特殊形式是 `lambda`。不错，在这种理论上没有 `IF` 原语的 Scheme 变体中，`IF` 的调用方式得稍有不同；不过这一点可以用宏隐藏起来。
]

=== 参考文献

#link("https://okmij.org/ftp/Scheme/if-function.txt")['if' as a \_function\_, in Scheme and Python]（已收入本文集的《作为函数的 if：Scheme 与 Python》）（纯文本文件） \
1999 年 8 月 19 日星期四 22:31:49 GMT 贴在新闻组 `comp.lang.scheme` 上的文章

== 作为自指集合的单位类型

好几种程序设计语言都定义了一个特别的类型，它只含一个特殊的值。例如 Haskell 中的单位数据类型 `()`，它只有一个非 bottom 的值 `()`。注意，同一个标识符既标示这个类型，又指称它唯一的值。看看怎样在 Scheme 中表达单位类型、它的构造子又是什么样子，是件有趣的事。

接着有一场有趣的讨论：谓词 `eqv?` 怎样作用于过程值，两个过程在什么时候可以说是等价的。

=== 版本

当前版本为 1.1，2000 年 2 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/unitary-type.txt")[Unitary type as a self-referential set]（已收入本文集的《作为自指集合的单元素类型》）（纯文本文件） \
2000 年 2 月 14 日星期一 20:07:43 GMT 贴在新闻组 `comp.lang.scheme`、`comp.lang.functional` 上的文章

#link("http://google.com/groups?threadm=aoUq4.39906%24vi4.95949%40dfw-read.news.verio.net")[关于过程值等价性的讨论串]

== 计算 Scheme 对象树中的点对和其他叶子有多少

问题：给定一棵由 Scheme 对象构成的树，数出其中所有不是 `'()` 的叶子。

文章给出两种解法，分别针对嵌套的（非正规）表和一般的树。第一种解法数的是从给定的对出发可以到达的“非正规对”有多少。“非正规对”定义为 `cdr` 既不是对也不是 `'()` 的对。

更一般的解法遍历用对#emph[和]向量构造的树。这个算法实际上数的是 Scheme 对象的书面表示中“单独的点”有多少（不算作为字符常量的点和字符串中的点）。

=== 版本

当前版本为 1.1，1999 年 4 月 25 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/dotted-pairs.txt")[Re: Dotted Pairs , and searching for them in trees]（已收入本文集的《点对，以及怎样在树中寻找它们》）（纯文本文件） \
附有完整代码和运行记录的文章，1999 年 4 月 25 日星期日 20:39:55 GMT 贴在新闻组 `comp.lang.scheme` 上

== Alpha 编辑器的 Scheme 模式

#emph[Alpha] 是 Mac 上与 `Emacs` 精神相通的兄弟。它是用 `Tcl` 而不是 e-lisp 写的。

Scheme 模式把 Scheme 的语法告诉 Alpha，让 Alpha 能正确识别单词以供选择和高亮，并给关键字和注释作语法着色。Scheme 模式还定义了一个 Tcl 过程，用来查找并标出 Scheme 函数的定义（便于在代码中跳转）。

新版本增加了对一行或多行 Scheme 代码的#emph[electric-tab] 缩进。为了判断一个括号什么时候是真括号、什么时候被转义、引用或注释掉了，#emph[Tcl 解释器本身]被递归地调用。

=== 版本

当前版本为 1996 年 7 月 3 日版。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/SchemeMode.tcl")[SchemeMode.tcl]（6K）
