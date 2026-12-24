#import "../common.typ": *

= 用 Haskell 讲算法与数据结构 <oleg-algorithms-h>

#note[原文：#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html")[Algorithms and Data Structures, using Haskell]，作者最后更新于 2013 年 11 月 5 日。原页面前三节已分别收入本文集，这里只保留标题和指向这些文章的链接。第二部分见本文集所收的《用 Haskell 讲更多的算法与数据结构》。]

用 Haskell 演示的通用算法与数据结构

- 可证明完美的随机洗牌及其纯函数式实现
- 带环图的纯函数式变换与信用卡变换
- 事后给树加注
- #link("https://okmij.org/ftp/Algorithms.html#dyn-epistemology")[动态认知逻辑谜题]（已收入本文集的《算法与数据结构》）
- #link("https://okmij.org/ftp/Algorithms.html#mr-s-p")[表示关于知识的知识：“S 先生与 P 先生”谜题]（已收入本文集的《算法与数据结构》）
- 把类型解释为抽象值：Hindley–Milner 类型推断教程
- #link("https://okmij.org/ftp/Streams.html#zip-folds")[怎样给 fold 作 zip]（已收入本文集的《流与增量处理》）：一个 fold 变换器（流）库
- 双消费者的去森林化
- 为推理而优化的 Haskell 逻辑程序设计
- #link("https://okmij.org/ftp/continuations/undelimited.html#iter-recur")[由迭代得递归]（已收入本文集的《不定界 continuation 是余值而不是函数》）：一个程序推导的练习
- 指令调度与命令式的函数式程序设计的相似之处
- 受控的记忆化
- 一份省字符的 Mastermind 游戏代码
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html")[*更多……*]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）

== 可证明完美的随机洗牌及其纯函数式实现

本节内容见#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#perfect-shuffle")[Provably perfect random shuffling and its pure functional implementations]（已收入本文集的《可证明完美的随机洗牌及其纯函数式实现》）。

== 把类型解释为抽象值：Hindley–Milner 类型推断教程

本节内容见#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[Interpreting types as abstract values: a tutorial on Hindley-Milner type inference]（已收入本文集的《把类型解释为抽象值：Hindley–Milner 类型推断教程》）。

== 带环图的纯函数式变换与信用卡变换

本节内容见#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#ccard-transform")[Pure-functional transformations of cyclic graphs and the Credit Card Transform]（已收入本文集的《带环图的纯函数式变换与信用卡变换》）。

== 双消费者的去森林化

去森林化通常定义为消除中间数据结构，这种数据结构往往是一组数据项，由单个生产者发送给单个消费者。Jorge Adriano 举了一个有趣的例子：一个生产者供给两个独立的消费者。两条数据流相互依赖。而且，生产的速率并不均匀：在一条流中生成一个元素，可能需要在另一条流中生成上万亿个数据项。如果正在求值的是第一个消费者，它就会驱使生产者求值，直到生产者产出一项为止。顺带在另一条流中产生的上万亿个数据项，就得存在某个地方。用更偏向操作系统的说法，求值器一般不能并行地归约两个表达式。一个流消费者在运行时，另一个消费者就在就绪队列里待着。因此，发给第二个消费者的数据必须缓冲起来，有时代价很大。

本文在一般的情形下考虑一个生产者、两个消费者的问题，推导出一个去森林化的版本，它不再需要缓冲任何已产生的数据项。运行这个版本时，内存驻留剖析显示没有空间泄漏。文中还讨论了把几条流“并行地”写入两个不同文件的问题。解法是安全的，而 I/O 实际上又是交错进行的。去森林化的解法是经过一系列等价变换#emph[推导]出来的。推导出的代码一次就运行成功了。

=== 版本

当前版本为 1.2，2002 年 12 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/de-biforestation.lhs")[`de-biforestation.lhs`]（已收入本文集的《双消费者的去森林化》）（12K） \
以注释详尽的文学式 Haskell 代码写成的文章 \
较早的版本于 2002 年 12 月 3 日（星期二）22:05:05 -0800 (PST) 发布在 Haskell-Cafe 邮件列表上。

Jorge Adriano: #link("http://www.haskell.org/pipermail/haskell-cafe/2002-November/003546.html")[producing and consuming lists] \
2002 年 11 月 5 日（星期二）16:04:58 +0000 发布在 Haskell-Cafe 邮件列表上的消息。消息描述了消费两条相互依赖的流而又避免空间泄漏的问题。

== 为推理而优化的 Haskell 逻辑程序设计

这是确定逻辑程序求值的可执行模型，对以定义树形式给出的 Horn 子句作归结。这个实现 `DefinitionTree` 又是一个把 Prolog 嵌入 Haskell 的实现。它的特色不在速度，也不在方便，而在于它专门为形式化 SLD、SLD 交错等求值策略而设计，更便于推理，因而有助于证明这些求值策略的终止性和其他性质。`DefinitionTree` 与其他把 Prolog 嵌入 Haskell 的实现的主要区别在于#emph[没有生成名字的效应]。要保证逻辑变量的名字唯一，既不需要 `gensym`，也不需要状态单子。命名与求值完全分离，求值策略就不必再操心生成新名字，因而更容易用等式推理。

=== 版本

当前版本为 2008 年 1 月。

=== 参考文献

#link("https://okmij.org/ftp/Prolog/Arithm/DefinitionTree.hs")[`DefinitionTree.hs`]（14K） \
带注释的源代码

#link("https://okmij.org/ftp/Prolog/Prolog.html#pure-arithm")[Pure, declarative, and constructive arithmetic relations]（已收入本文集的《Prolog 与逻辑程序设计》） \
`DefinitionTree` 曾用来描述 SLD 和 SLD 交错求值策略，并证明解集的基本性质。

== 受控的记忆化

问题是给一个递归的 `Int->Int` 函数加上记忆化。这看似简单，可随即就会意识到：求这个特定函数在参数 `x` 处的值，需要对较小的参数求函数值，#emph[而且]可能还需要对较大的参数求函数值。因此，直截了当的记忆化会导致一张又大又稀疏的记忆表。正如原帖作者所观察到的，记忆化后的函数比原来的代码更早开始颠簸。

解决办法是在重新计算函数值的代价与维护记忆表并查表的代价之间取得平衡。函数在一些较小的 `x` 处的值用得频繁，值得记忆。对于较大的 `x`，重新计算更好。代码中的参数 `sc_upb` 决定这个平衡点，即仍然加以记忆的最大参数值。简单的基准测试表明，这种受控的记忆化确实同时改善了空间和时间性能。

值得一提的是，受控的记忆化是透明地加进去的：算法的主体基本不变。

=== 版本

当前版本为 1.1，2005 年 3 月 16 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/memo-array.lhs")[`memo-array.lhs`]（已收入本文集的《用数组作受控的记忆化》）（2K） \
文学式 Haskell 代码，附说明和基准测试 \
代码最初以 Re: (Newbie) Dynamic Programming, Memoizing Etc. 为题，于 2005 年 3 月 16 日（星期三）18:57:48 -0800 (PST) 发布在 Haskell-Cafe 邮件列表上

== 事后给树加注

一个常见的问题是：给一棵已经构造好的树（或其他类似的数据结构）的节点加上任意的新数据作为标注。应当接受，原来的树在定义时没有为节点属性留下余地；不应对数据类型的定义作任何改动，甚至不应要求在给节点加标注时重建这棵树。代码必须是纯函数式的；特别是，加了标注的树应当保持原样。最后，解法应当能在有类型的语言中表达，而不求助于 Universal 类型。

这是一个更一般的问题，即属性表问题的一个实例。在 Common Lisp 中，属性表是由任意键值对组成、作为标注附在符号上的表。关键在于，可能的键的集合以及可能与之关联的值的类型都不是事先知道的。随时都可以给符号添加任意的新标注。属性表在编译器中特别方便，有了它，抽象语法树的每个节点都可以标注上源代码位置数据、相应子表达式推断出的类型，或者各种分析的结果。比如，MLton 就为此大量使用属性表。不过，MLton 在添加新标注时会破坏性地修改树，而且求助于 Universal 类型。以纯函数式、有类型的方式实现事后添加的属性表，是一个有意思的问题。

解法的出发点是：（有序）树中的每个节点都可以用一条路径，即一个整数序列来标识。根节点的路径是空序列。路径 `(h:t)` 标识的节点，是由路径 `t` 到达的那个节点的第 `h` 个孩子。路径是每个树节点的“自然”标识；它可以用纯函数式的方式构造和解析。而且，路径上有可判定的同一性和次序概念。要用某个类型的值给树加注，就另外构建一个#emph[单独的]有限映射数据结构，把路径与相应节点上的标注关联起来。要加上另一个类型的标注，就再构建一个映射。

这个解法用在过一段类型检查代码中，给语法树的每个节点标注上类型。每个子表达式都标注上它重构出的类型。标注是附加上去的，既不重新定义表达式的数据类型，也不重建语法树。这段代码是为教学写的，所以清晰很重要，也要避免使用 `STRefs`，更别说 `StableNames` 和任何 IO 了。我们的代码扩展了基本的类型检查器 `TEvalNC.hs`，放在文件 `TEvalNR.hs` 中。

附带的一道练习是修改代码，让类型检查器即使在整个项最终类型不正确时，也返回各子项重构出的类型。这是为了模仿 OCaml：给定一个特殊的标志，OCaml 能把所有子表达式推断出的类型转储出来，即使整体的类型检查失败了也一样。在 Emacs 和 vi 中，可以选中一个表达式或变量，查看它推断出的类型。即使类型检查失败了，也仍然可以考察类型检查器到底弄清楚了些什么。

=== 版本

当前版本为 2008 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/FLOLAC/TEvalNC.hs")[`TEvalNC.hs`]（4K） \
带常量和不动点的简单类型 lambda 演算的类型检查器的完整 Haskell 代码 \
类型重构实现为一个具有非标准语义的求值器。

#link("https://okmij.org/ftp/Computation/FLOLAC/TEvalNR.hs")[`TEvalNR.hs`]（4K） \
`TEvalNC.hs` 的一个版本，它不仅报告整个项推断出的类型，还报告每个子项推断出的类型。后者以一棵“虚拟的”有类型 AST 返回，说它虚拟，是因为原来的 AST 并未修改，推断出的类型是附在 AST 节点上的，嗯，虚拟地附上的。

#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[Interpreting types as abstract values: a tutorial on Hindley-Milner type inference]（已收入本文集的《把类型解释为抽象值：Hindley–Milner 类型推断教程》） \
讲解这段类型检查代码的讲义。

MLton: Property Lists \
#link("http://mlton.org/PropertyList")[\< http://mlton.org/PropertyList \>] \
对属性表及其借助变更和 Universal 类型的实现的描述。

== 指令调度与命令式的函数式程序设计的相似之处

本文论证：把典型的命令式代码变换为函数式代码，与现代 CPU 的编译器中所做的数据依赖和控制依赖分析相似。所谓典型的命令式代码，指的是带有嵌套循环和可更新数组的典型数值代码。

这里考虑三个这样的变换的例子，其中包括冒泡排序的两个纯函数式实现。命令式代码相当复杂：嵌套循环，跨迭代的数据依赖，对数组的读和写，取决于数据和迭代历史的条件分支，跨嵌套循环的控制依赖。下面是两个 Haskell 解法。两者都用快速的命令式 `STArrays`；两者都设法把命令式部分与函数式部分分开。命令式部分在单子中执行，函数式部分则用普通的 Haskell 写成。两个解法密切相关，写的时候有意突出了它们的相似之处。其中一个解法是一台极简虚拟机的解释器。

分析跨循环迭代的数据依赖和控制依赖，调度指令并为其结果设置互锁，预取数据，这些都是高级编译器或 CPU 的工作。另一方面，要把计算的函数式部分与命令式部分分开，也得作同样的分析。函数式程序设计似乎比人们想象的更接近“裸机”。

命令式数组代码的依赖分析与从命令式程序中提取函数式程序之间的关系，Andrew W. Appel 在论文“SSA is Functional Programming”中已经阐明。本文为这一论点提供了几个例证：对几段就地更新数组的代码片段手工作依赖分析，再据此提取出命令式程序的纯函数式部分。其余部分需要串行化，可以交给 `ST` 单子处理。

=== 版本

当前版本为 1.2，2002 年 2 月 10 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/fp-arrays-assembly.txt")[`fp-arrays-assembly.txt`]（已收入本文集的《函数式编程与面向超标量 CPU 的汇编编程》）（12K） \
带有完整源代码的文章 \
最初以 FP vs assembly programming for super-scalar CPUs \[Was: Nested Loops in Clean\] 为题，于 2001 年 8 月 16 日（星期四）18:24:24 -0700 发布在新闻组 comp.lang.functional 上

Andrew W. Appel #link("http://www.cs.princeton.edu/~appel/papers/ssafun.ps")[SSA is Functional Programming] \
ACM SIGPLAN Notices v. 33, no. 4, pp. 17-20, April 1998.

== 一份省字符的 Mastermind 游戏代码

下面的代码是 Mastermind（珠玑妙算）游戏的一个省空间的实现。它省的不是堆空间或栈空间，而是源代码文本的空间。原始代码是 Jan Rochel 写的，他把它放在自己的电子邮件签名里，并征求更短的版本。现在这份代码用了另一种算法来计算两个字符串中的精确匹配和非精确匹配。新算法让代码快了一点，但更重要的是短了一点（7%）。新代码也更晦涩，呈现出一些有趣的模式，特别是 `f x=(x\\).(x\\)`。

放进 .signature 的版本（275 个字符）：

```haskell
         import Random;import List;p=putStrLn;u=uncurry;f x=(x\\).(x\\)
         main=mapM(\x->randomRIO(49,54))[1..4]>>=n 0.map toEnum>>=p.("Tries: "++).show
         e=((partition$u(==)).).zip;h(p,q)=['*'|x<-p]++['+'|x<-u f$unzip q]
         n a s=getLine>>=m where{m i|i==s=return a;m i=p(h$e i s)>>n(a+1)s}
```

展开后、更易读的版本：

```haskell
         import Random;import List

         main = mapM(\x->randomRIO(49,54))[1..4]
                >>= n 0 . map toEnum >>= p . ("Tries: "++) . show
         p=putStrLn
         u=uncurry
         e=((partition$u(==)).) . zip
         f x=(x\\).(x\\)
         h(p,q)=['*'|x<-p] ++ ['+'|x<-u f $ unzip q]
         n a s=getLine>>=m a s
         m a s i | i==s = return a
         m a s i = p(h$e i s) >> n(a+1)s
```

代码可在 GHC(i) 上运行。

=== 版本

当前版本为 1.1，2003 年 5 月 24 日。

=== 参考文献

代码最初以 Haskell: Mastermind code for a .sig 为题，于 2003 年 5 月 24 日（星期六）00:04:40 -0700 发布在新闻组 comp.lang.functional 上
