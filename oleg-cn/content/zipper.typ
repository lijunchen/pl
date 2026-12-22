#import "../common.typ": *

= 通用 zipper：遍历的上下文 <oleg-zipper>

#note[原文：#link("https://okmij.org/ftp/continuations/zipper.html")[Generic Zipper: the context of a traversal]，作者最后更新于 2015 年 4 月 11 日。]

#note[相关文章：#link("https://okmij.org/ftp/Haskell/polyvariadic.html#ZipN")[Double-generic zipWith, for any number of any collections]（见本文集所收的《多变元函数与关键字参数：对上下文的类型做模式匹配》）；#link("https://okmij.org/ftp/Haskell/extensible/index.html#crossover")[Generic crossover: zipping two zippers]（见本文集所收的《可扩展效应：单子变换器的替代方案》）。]

== Zipper：数据结构或其映射的导数

Zipper 是指向数据结构内部的函数式游标。借助它，我们能导航到深埋在树或嵌套记录中的某一项，并且不靠修改（mutation）就能改变它。结果是一个新的数据结构，与旧的共享大部分组成部分。旧的数据结构仍然可用，因而改动可以即时回滚。于是，zipper 实现了对数据结构的#emph[写时复制]（copy-on-write）更新。

Zipper 这种指向数据结构内部的函数式游标，本身也是一个数据结构，由原数据结构#emph[导出]。递归数据类型 `D` 的导出数据类型 `D'`，就是恰好带一个洞的 `D`。把洞填上——对洞的所有位置做积分——就得回数据类型 `D`。Zipper 就是数据类型的#emph[导数]，与微积分中的导数相差无几。把 zipper 看作数据类型是最初的表述，见 Huet（JFP，1997）以及 Hinze 和 Jeuring（JFP，2001）的描述；数据结构的导数则由 McBride 加以阐发。

我们提倡另一种观点：它强调的不是导航到数据结构中所需的项并把它取出来这一结果，而是导航的过程。每个数据结构都带有一种枚举其组成部分的方法，把数据结构表示为一个#emph[流]，由枚举时访问到的节点组成。为了让用户能聚焦于某一项并提交更新，枚举过程每到达一项，都应当把控制交给用户。协程恰好提供了合适的交出控制的机制。正如单中杰（Chung-chieh Shan）一语中的：“zipper 就是一次挂起的行走。”

数据类型导数式的 zipper 必然依赖于数据类型（不同的数据类型有不同的导数），而挂起行走式的 zipper 与数据类型无关。我们只需要一个遍历过程，它把给定的函数应用于数据结构的每一项。提供一个会 `yield` 的映射函数，就得到了 zipper。既然遍历过程能通用地处理许多数据类型（想想 `map`），zipper 也就能。我们的 zipper 类型只依赖于遍历函数的接口。

关于 zipper 的这两种观点是对偶的：二者都把 zipper 看作数据结构遍历的上下文。这个上下文既可以表示为函数形式（遍历的挂起，即遍历的定界 continuation），也可以表示为去函数化的形式，即一个数据结构。

=== 参考文献

zipper 数据结构：#link("http://www.nist.gov/dads/HTML/zipper.html")

Ralf Hinze and Johan Jeuring: Weaving a Web \
Journal of Functional Programming 11(6), pages 681 - 689, 2001. Technical report ICS Utrecht University, UU-CS-2001-33.

== 由任意 Traversable 得到 zipper

Huet 的 zipper 必然依赖于所要遍历的数据类型：毕竟，不同的数据类型有不同的导数。相反，我们的“挂起行走”式 zipper 对任何数据类型都具有相同的形式。此外，我们的方法不仅对（广义）代数数据类型通用，对抽象类型（其结构是隐藏的），以及函数、动作这类根本不是数据类型的类型，也同样通用。只需要支持 `Data.Traversable` 接口#footnote[译注　原文误作 `Data.Traversible`。]——至少提供类似 `mapM` 的东西。

我们为 `Data.Map` 导出 zipper，以此表明 zipper 就是挂起的遍历。`Data.Map` 是 Haskell 中有限映射的标准抽象数据类型。这个例子有点牵强，因为 `Data.Map` 的接口非常丰富，有许多访问和更新映射元素的方法。另一方面，`Data.Map` 是标准库中定义的唯一一个非平凡的 `Traversable` 实例。更有意思的 zipper 见 `Zipper1.lhs`，它在 lambda 演算项中上下行走。深入嵌套映射（嵌套映射是文件系统的一种模型）的 zipper 见后文“基于 zipper 的文件服务器／操作系统”一节（ZipperFS）。

```haskell
         data Zipper t a = ZDone (t a)
                         | Z a (Maybe a -> Zipper t a)

         make_zipper :: T.Traversable t => t a -> Zipper t a
         make_zipper t = reset $ T.mapM f t >>= return . ZDone
          where
          f a = shift (\k -> return $ Z a (k . maybe a id))
```

实现 zipper 只需要上面这几行。活动“指针” `Z a k` 包含映射中当前聚焦的元素，以及用来向前移动的函数 `k`。求值 `k Nothing` 返回指向下一个元素的游标；求值 `k v` 把当前元素替换为 `v`，并把游标向前移动。下面所列的完整代码定义了函数 `tmod`，用来交互地遍历映射：它逐个显示元素，并让用户修改当前元素或退出遍历。下面是一次交互的示例：

```
         Current element: 1
         Enter Return, q or the replacement value:

         Current element: 2
         Enter Return, q or the replacement value:

         Current element: 6
         Enter Return, q or the replacement value:
         42
         Current element: 24
         Enter Return, q or the replacement value:
         q
         Done:
         fromList [(1,1),(2,2),(3,42),(4,24),(5,120),(6,720),(7,5040),(8,40320),(9,362880),(10,3628800)]
```

映射的第三个元素确实被替换成了 `42`。

当前版本为 2011 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/ZipperTraversable.hs")[`ZipperTraversable.hs`]（3K） \
完整的 Haskell 2010 代码 \
这段代码最初以“Zippers from any traversable”为题，于 2009 年 3 月 31 日（星期二）23:59:46 -0700 (PDT) 发布在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Haskell/Zipper1.lhs")[`Zipper1.lhs`]（12K） \
把通用 zipper 作为定界 continuation 的入门介绍 \
这段代码最初以“Zipper as a delimited continuation”为题，于 2005 年 4 月 27 日（星期三）16:17:04 -0700 (PDT) 发布在 Haskell 邮件列表上。 \
新版本的代码演示了由另一个遍历函数导出 zipper，这个遍历函数是 Ron de Bruijn 建议的，接口更直观。Zipper 的声明和导航函数保持不变：基于定界控制的 zipper 确实是通用的。新版本的代码依赖于 Haskell 中的定界控制库 delimcc。

Chung-chieh Shan: From walking to zipping, Part 3: Caught in a zipper \
#link("http://conway.rutgers.edu/~ccshan/wiki/blog/posts/WalkZip3/") \
我们的 `Data.Map` zipper 只能向前移动。单中杰详细解释了如何把任何单向的 zipper 变成双向的，而且同样是通用的做法。

#link("https://okmij.org/ftp/Scheme/misc.html#zipper")[Zipper in Scheme]（已收入本文集的《Scheme 小小奇趣》） \
一个早期的推导，用 call/cc 实现定界控制来模拟挂起。

== 基于 zipper 的文件服务器／操作系统

我们给出一个文件服务器／操作系统，其线程和异常都借助定界 continuation 实现。文件系统建模为嵌套的有限映射，靠 zipper 来导航和更新。结果看上去很像 Unix 文件系统，但语义有所改进：事务；任何文件和目录操作都可撤销；快照；静态地保证客户端处于最强的“可重复读”隔离级别；对文件和目录普遍采用写时复制；内建的遍历设施；循环目录引用的行为合乎预期。

我们可以轻松地修改这个文件服务器，使之支持 NFS、9P 或其他分布式文件系统协议。我们能遍历的项也不限于以字符串为键的有限映射，可以更丰富。特别地，可以把 lambda 项当作文件系统：在 `bash` 中就可以 `cd` 进一个 lambda 项。

ZipperFS 的实现没有不安全的操作，没有 GHC 线程，更没有 Unix 线程，也没有并发问题。我们的线程甚至不能做 IO，也不能修改任何全局状态——而且#emph[由类型系统来保证这一点]。由此我们展示了：即使整个程序最终在 IO 单子中运行，定界 continuation 也能让我们静态地隔离效应。

当前版本为 2011 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/ZFS/zfs-talk.pdf")[`zfs-talk.pdf`]（98K） \
带演示的扩充版报告。最初作为 2005 年 Haskell Workshop 上的一个附加演示发表。

#link("https://okmij.org/ftp/continuations/ZFS/ZFS.hs")[`ZFS.hs`]（18K） \
中断处理程序、调度循环和 shell 的带注释源代码。 \
代码已在 FreeBSD 和 Linux 上用 GHC 6.4–6.10 测试过。

#link("https://okmij.org/ftp/continuations/ZFS/ZipperM.hs")[`ZipperM.hs`]（8K） \
嵌套 Map 上的 zipper，带路径积累和共享保持

#link("https://okmij.org/ftp/continuations/ZFS/LowLevelIO.hs")[`LowLevelIO.hs`]（4K） \
底层 IO 操作，特别是 `select` \
（Iteratee 库也用到它）

== 操作系统中的定界 continuation

［论文摘要］ \
#emph[定界 continuation] 是程序设计语言中定界求值上下文的意义。我们表明，它为系统程序设计中出现的许多情景提供了统一的视角，例如对系统服务的请求、输入输出的事件处理器、进程的快照、正在被读取和更新的文件系统，以及网页。明确认识到定界 continuation 的这些用途，有助于我们设计一个由并发的、彼此隔离的事务构成的系统，快照、撤销、写时复制、协调（reconciliation）和插入（interposition）等理想的特性都随之自然得到。它还让我们能利用程序设计语言研究中的高效实现技术。Zipper 文件系统是这些思想的原型。

与单中杰合作完成。

Olivier Danvy 好意地指出，在进程、作业等边界处定界的操作系统 continuation，最早是在 1974 年 Christopher Strachey 和 Christopher P. Wadsworth 的开创性工作《Continuations: A mathematical semantics for handling full jumps》中提到的（Technical Monograph PRG-11, Programming Research Group, Oxford University Computing Laboratory, 1974；重印于 Higher-Order and Symbolic Computation, 2000, 13(1-2):135-152）。下面是他们论文中的脚注 1：

#quote(block: true)[
  读者也许会问：孤立地看待单个程序，是否比孤立地看待单个命令更有道理？答案当然是否定的。正如需要命令 continuation 来解释程序内部的跳转一样，要给出操作系统的语义，还需要更高层次的 continuation，如进程 continuation、作业 continuation 和操作系统 continuation。最外面的一层（或者也许是几层）根本不在机器之内，而是靠操作员的干预来实现的。本文不再进一步讨论 continuation 在操作系统语义中的用途，因为那需要对操作系统与程序之间的差异有更充分的理解，而这是我们目前尚不具备的。那也会使本文过于冗长……
]

当前版本为 1.2 版，2007 年 6 月 1 日。

=== 参考文献

#link("https://okmij.org/ftp/continuations/ZFS/context-OS.pdf")[`context-OS.pdf`]（134K） \
Proc. CONTEXT2007: 6th International and Interdisciplinary Conference on Modeling and Using Context. Roskilde, Denmark, August 20-24, 2007. Lecture Notes in Artificial Intelligence 4635, pp. 291-302.

2007 年 8 月 22 日在丹麦 Roskilde 大学 CONTEXT 2007 上展示的海报。 \
#link("http://www.cs.rutgers.edu/~ccshan/zipper/poster.ps")

== 同时深入几个数据结构，比较并标注它们

同时深入两个数据结构，把它们并排比较，并标注有差异的组成部分——这是 zipper 一个更有意思、也更实用的应用，突出了增量遍历和函数式更新。这个例子源于一个实际应用：在不考虑行内标记的情况下比较两份 XML 文档。要处理大型 XML 文档，处理必须就地进行，尽量减少对 DOM 树（SXML 文档）的复制和重建。如果两份文档除行内标记外完全相同，比较过程就原样返回原来的文档，不复制 DOM 树或它的任何分支。这个例子是“同边缘问题”（same fringe problem）的一个非平凡的推广——我们不仅检测出某一处差异，还返回更新后的文档，其中每个字符内容有差异的段落都做了标记。

当前版本为 1.1 版，2005 年 8 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/xml.html#SXML-diff")[Joint processing of two immutable SXML documents with update cursors]（已收入本文集的《XML 与 Scheme》）

== 带多个洞的 zipper

挂起对一个项的遍历，就得到这个项的 zipper。挂起对这个项的几个并发遍历，就得到带几个洞的 zipper。并发遍历以定界 continuation 为基础：定界 continuation 让我们能把单线程程序看作协作式多线程程序。我们支持并发遍历的各种隔离级别：从“未提交读”到“可重复读”再到“可串行化”——甚至子事务。我们既可以用推送模式——一个游标把自己的更新广播给其他游标——也可以用拉取模式。游标可以在自己选定的任意检查点广播积累的更新。游标可以查看其他游标所做的更新，也许忽略其中一些——或者换个顺序，在自己的更新之后再应用它们。我们多少有些不加区分地使用 zipper、游标和事务这几个术语：zipper 就是这样一个游标：它默认与其他游标相隔离，所做的更新可以即时撤销。

当前版本为 2011 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Zipper2.lhs")[`Zipper2.lhs`]（22K） \
详细的、带注释的代码，最初以“Two-hole zippers and transactions of various isolation modes”为题，于 2005 年 5 月 10 日（星期二）23:11:06 -0700 (PDT) 发布在 Haskell 邮件列表上。新版本的代码使用 `delimcc` 库。
