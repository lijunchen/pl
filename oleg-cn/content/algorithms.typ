#import "../common.typ": *

= 算法与数据结构 <oleg-algorithms>

#note[原文：#link("https://okmij.org/ftp/Algorithms.html")[Algorithms and Data Structures]，作者最后更新于 2024 年 9 月 5 日。]

- #link("https://okmij.org/ftp/continuations/zipper.html")[通用 zipper 及其应用]（已收入本文集的《通用 zipper：遍历的上下文》）
- #link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT]（已收入本文集的《Haskell 等语言中的单子》）——带公平操作和剪枝的回溯单子变换器。LogicT 的代码中有传教士与食人族问题的解法，还有用极小极大搜索和启发式方法下井字棋的程序。
- #link("https://okmij.org/ftp/tagless-final/cookbook.html#ski")[从 lambda 到 SKI：第一个组合式的翻译]（已收入本文集的《tagless-final 风格：应用与例子》）
- #link("https://okmij.org/ftp/Haskell/polyvariadic.html#fast-forth")[终于有了真正能用的后缀语言嵌入]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）
- #link("https://okmij.org/ftp/continuations/PPYield/index.html#pp")[增量的、线性的美化打印]（已收入本文集的《简单生成器：惰性求值的替代方案》）
- #link("https://okmij.org/ftp/Algorithms/secure-count.html")[安全计数]（已收入本文集的《安全计数与投票》）：数出一个子集有多少个成员，而不泄露他们的身份
- #link("https://okmij.org/ftp/Computation/lambda-calc.html")[把 lambda 项的正规序求值看作自底向上的语法分析]（已收入本文集的《Lambda 演算与 lambda 演算器》）
- #link("https://okmij.org/ftp/Haskell/misc.html#perfect-shuffle")[可证明完美的随机洗牌]（已收入本文集的《可证明完美的随机洗牌及其纯函数式实现》）及其纯函数式实现
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#iterated-zipping")[反复做 zip 的谜题]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#tree-annot")[事后给树加注]（已收入本文集的《用 Haskell 讲算法与数据结构》）
- #link("https://okmij.org/ftp/Algorithms/BFN.html")[广度优先标号]（已收入本文集）
- 埃拉托色尼筛法及其他数筛
- #link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html#cdr-fstream")[怎样取函数式流的 `tail`]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）
- 动态认知逻辑谜题
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#total-sp")[全的流处理器及其在所有无穷流上的应用]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/Algorithms/map-monoid-reduce.html")[并行地做 fold]（已收入本文集的《幺半群与并行之乐》）
- 用动态规划使文本两端对齐得最好
- 推导计算所有大小为 N 的子集的快速函数
- #link("https://okmij.org/ftp/Streams.html#zip-folds")[怎样把两个 fold 做 zip]（已收入本文集的《流与增量处理》）：以 fold 表示列表的一套完整的库
- 表示关于知识的知识：“S 先生与 P 先生”谜题
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#foldl")[左 fold 与右 fold：理论与实践]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/Scheme/PostL-paper.html")[用应用序的项重写系统生成高效的中值滤波器]（已收入本文集的《用于代码生成的应用序项重写系统及其终止性分析》）
- #link("https://okmij.org/ftp/Scheme/xml.html#Papers")[累积式的树遍历，一种更好的树 fold]（已收入本文集的《XML 与 Scheme》），及其在 XML 解析中的应用
- #link("https://okmij.org/ftp/Algorithms/grasping-all-apples-at-once.html")[一把抓起“所有苹果”]（已收入本文集）
- #link("https://okmij.org/ftp/Prolog/Prolog.html#pure-arithm")[递归枚举二进制算术关系]（已收入本文集的《Prolog 与逻辑程序设计》）——从加法到对数——把它们表为合取与析取
- #link("https://okmij.org/ftp/Algorithms/circle-segments-intersect-p.html")[判定圆上两段弧是否相交]（已收入本文集的《判定地球上两块区域是否相交》），或判定地球表面上两个经纬度矩形是否相交，附正确性证明
- #link("https://okmij.org/ftp/Communications.html#cpp.advio")[算术压缩]（已收入本文集的《通信》）
- #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#enumerator-stream")[探求最好的汇集遍历接口]（已收入本文集的《增量的多层输入处理与汇集枚举》）：从 enumerator 到游标
- #link("https://okmij.org/ftp/Scheme/xml.html#parent-ptr")[谈树中的父指针]（已收入本文集的《XML 与 Scheme》）
- #link("https://okmij.org/ftp/Computation/dynamic-binding.html#tree-outline")[打印剪枝后的树的大纲]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）
- 序列的笛卡儿积
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#FTCQueue")[出奇简单的快速类型对齐队列]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/Scheme/misc.html#meta-lang")[证明优先队列的一种实现的复杂度]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/index.html#treaps")[树堆]（已收入本文集的《Scheme 杂集》）：一种基于随机化搜索树的有序字典数据结构
- 一趟选出树中一个随机节点：从证明到代码
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#pure-cyclic-list")[纯函数式、无变更、高效的双向链表]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- 带环图的纯函数式变换：#link("https://okmij.org/ftp/Scheme/misc.html#lazy-flattener")[病毒式展平]与#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#ccard-transform")[信用卡变换]（已收入本文集的《带环图的纯函数式变换与信用卡变换》）
- #link("https://okmij.org/ftp/cpp-digest/index.html#sched")[国际象棋比赛的赛程安排]（已收入本文集的《C++ 帖子选集》）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#random-term")[生成有趣的 lambda 项]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）

== 表示关于知识的知识：“S 先生与 P 先生”谜题

“S 先生与 P 先生”谜题，用 Haskell 来解十分简洁。我们用的是模态的多世界语义，编码起来很直截了当。

John McCarthy 是这样出题的。我们挑两个数 `a` 和 `b`，使得 `a>=b`，两个数都在 \[2,99\] 这个范围内。把积 `a*b` 告诉 P 先生，把和 `a+b` 告诉 S 先生。于是有了下面这段对话：

- P 先生：我不知道这两个数。
- S 先生：我早知道你不知道。我也不知道。
- P 先生：现在我知道这两个数了。
- S 先生：现在我也知道了。

我们能找出 `a` 和 `b` 吗？

下面的 Haskell 代码演示了一种通用的编码方法，既能编码事实，也能编码关于事实的知识、关于知识的知识，等等。顺便说一句，和 McCarthy 论文中的记法一比，Haskell 的记法就显得分外简洁。

单中杰（Chung-chieh Shan）评论道：“基本想法是，设想有一个可能世界的集合。对每一个人（我们正在给他的知识建模），都有这个集合的一个划分与他对应。划分的每一块包含一个或多个这个人分辨不出来的世界。一个人知道某个事实，就是说，在这个人分辨不出来的所有可能世界中，这个事实都成立。Alice 知道 Bob 不知道天气如何，就是说，Alice 的每一个可能世界（相对于现实世界而言），都落在 Bob 的划分的这样一块里：这一块里各个世界的天气并不全都一样。”

=== 版本

当前版本为 1.3，2006 年 6 月 23 日。

=== 参考文献

John McCarthy: Formalization of two Puzzles Involving Knowledge. 1987 \
#link("http://www-formal.stanford.edu/jmc/puzzles.html")

#link("https://okmij.org/ftp/Haskell/Mr-S-P.lhs")[`Mr-S-P.lhs`]（已收入本文集的《S 先生与 P 先生之谜》）（4K） \
完整的文学程序设计风格的 Haskell98 代码。 \
最早提到这段代码的是 2003 年 1 月 27 日贴在 Lambda-the-Ultimate 上的一则消息。这一版加上了简单的记忆化。

Hans P. van Ditmarsch, Ji Ruan and Rineke Verbrugge: Sum and Product in Dynamic Epistemic Logic \
Journal of Logic and Computation, 2008, v18, N4, pp. 563--588. \
论文详尽地讨论了这道谜题的来历、怎样在模态的“公开宣告逻辑”中给它建模，以及怎样用认知逻辑模型检查器求解。

后文“动态认知逻辑谜题”一节

== 动态认知逻辑谜题

受 Hans van Ditmarsch 在 NASSLLI 2010 上讲授的动态认知逻辑教程的启发，我们给出一个十分简陋的模型论框架，用来解下面这样的谜题：

#quote(block: true)[
  Anne、Bill 和 Cath 的额头上各写着一个正整数。每个人都只能看到另外两人的额头。其中一个数是另外两个数的和。以上这些是公共知识。接下来有这么一段对话，大家说的都是真话：

  - Anne：我不知道我的数。
  - Bill：我不知道我的数。
  - Cath：我不知道我的数。
  - Anne：现在我知道我的数了，是 50。

  Bill 和 Cath 的数各是多少？

  这是 Math Horizons 2004 年 11 月号上的第 182 题。
]

我们把题意编码成可能世界上的一个过滤器。和题意相容的可能世界就是解。“主体 `A` 不知道命题 `phi` 是否成立”，我们这样解释：把和 `A` 目前已知的命题相容的世界都拿来，在其中一些世界里 `phi` 为真，在另一些世界里却为假。

=== 版本

当前版本为 1.1，2010 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/DynEpistemology.hs")[`DynEpistemology.hs`]（10K） \
完整的、带注释的 Haskell98 代码

H.P. van Ditmarsch, W. van der Hoek, and B.P. Kooi: Dynamic Epistemic Logic and Knowledge Puzzles \
Proc. 15th International Conference on Conceptual Structures (ICCS). LNCS 4604, pp. 45--58, Springer, 2007.

前面“表示关于知识的知识：‘S 先生与 P 先生’谜题”一节

== 一趟选出树中一个随机节点：从证明到代码

怎样从一棵树中随机选出一个节点，使每个节点选中的概率都一样？下面的过程就能做到。我们只遍历一遍树，事先也不知道树中有多少个节点。这个可证明正确的算法是蓄水池抽样的一个实例。

过程用 R5RS Scheme 的纯函数式子集写成，附有正确性证明。得强调一下，证明不是写完代码以后补上的，而是和实现一起做出来的。按我们的经验，琢磨该怎样证明，再把证明写下来，对设计算法和写代码着实大有帮助。证明一写完，代码立刻就有了，而且一次就跑通了。

=== 版本

当前版本为 2003 年 4 月 15 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/random-tree-node.scm")[`random-tree-node.scm`]（6K） \
完整的源代码、算法的证明和验证测试。 \
代码最初见于 2003 年 4 月 15 日星期二 22:17:15 -0700 贴在新闻组 comp.lang.scheme 上的文章 Re: random node in tree。

== 用动态规划使文本两端对齐得最好

这段代码以在等宽字体的打印机上美观地排印一段文字为例，演示动态规划。给定依次排列的 `n` 个词，我们要把它们紧凑地排在版心之内，使整段话看起来尽量齐整些。说得精确一点，把每行行尾的空格数取三次方，再把除末行以外各行的这些数加起来，我们想让这个和尽可能小。详情见代码中的注释。

算法的时间和空间复杂度都是 $O(n^2)$。

=== 版本

当前版本为 2.0，2001 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/packages/word_layout.cc")[`word_layout.cc`]（9K） \
带注释的 C++ 源代码和输出样例，附有大量说明。

Z. Galil, K. Park: A linear-time algorithm for concave one-dimensional dynamic programming \
Information Processing Letters, v33, N6, 309--311, 1990. \
David Eppstein（livejournal.com 用户 11011110）指出，本题是凹的一维动态规划的一个实例，有线性时间的解法。

== 推导计算所有大小为 N 的子集的快速函数

下面这篇分上下两部分的文章试图给这样一个问题设计出最快的解法：给定一个集合，找出它的所有给定大小的子集。确切地说，给定集合 `L` 和数 `N`，返回 `L` 的所有基数为 `N` 的子集组成的集合。集合用列表表示。我们用 R5RS Scheme。

上篇从问题的数学定义出发，得到一个简单、正确、效率却不高的解法。然后我们试着有系统地优化这个函数，直到得到最快的函数，比迄今提出的其他解法都快得多。最后的解法仍然是纯函数式的。我们还演示了，各种算法相比谁快谁慢，选用哪个 Scheme 解释器还真有关系。

下篇又从问题的数学定义出发，得到一个简单、正确、效率高得惊人的解法。最后的解法，迄今为止最快的解法，仍然是纯函数式的。关键在于选对了定义。

讨论中，Doug Quale 给出了用 Haskell 和 Scheme 写的惰性流实现，并同上面的解法作了比较。Eli Barzilay 描述了几种记忆化的版本，性能还要更好。两个 USENET 讨论串里有 Doug Quale 和 Eli Barzilay 关于记忆化与惰性各自长短的精彩讨论。其中还有许多计时比较。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/subsets-size-n-part1.txt")[`subsets-size-n-part1.txt`]（已收入本文集的《求给定大小的所有子集：最快的纯函数式解法》）（13K） \
上篇。最初以 Re: Subsets of a list 为题，于 2002 年 1 月 12 日星期六 00:52:23 -0800 贴在新闻组 comp.lang.scheme 上。

#link("https://okmij.org/ftp/Scheme/subsets-size-n-part2.txt")[`subsets-size-n-part2.txt`]（已收入本文集的《求给定大小的所有子集：最快的纯函数式解法》）（9K） \
下篇。最初以 The FASTEST subsets function \[Was: Subsets of a list\] 为题，于 2002 年 1 月 12 日星期六 00:56:01 -0800 贴在新闻组 comp.lang.scheme 上。 \
文章后来又补上了一个进一步优化的解法，编译后性能应当更好。

以上述标题展开的讨论串，comp.lang.scheme，2002 年 1 月 9 日至 18 日。

== 埃拉托色尼筛法及其他数筛

计算素数既是一件重要的实际工作，也是程序设计语言教程常用的例子。判定素数的算法中，大家最熟悉的大概要数埃拉托色尼筛法了。可惜，不少自称埃拉托色尼筛法的实现，其实实现的并不是那个算法。例如，下面这段经典的 Haskell 代码

```haskell
    primes = sieve [ 2.. ] where
      sieve (p:x) = p : sieve [ n | n <- x, n `mod` p > 0 ]
```

就不是埃拉托色尼筛法。首先，它用到了除法（或者说，`mod`）。埃拉托色尼筛法特意避开了除法和乘法，这两种运算在古时候都颇不容易做。更要紧的是，正如 Melissa O'Neill 在下文解释的，上面这段代码要把#emph[每一个]数都拿来试试，看此前找出的各个素数能不能整除它。真正的埃拉托色尼筛法只碰合数。素数是“剩下来”的，从来不用除法或数值比较去检验它们。

下面给出真正的埃拉托色尼筛法的几个实现，用的是 Scheme、Scheme 宏和 Haskell。通常讲这个算法，是说怎样做记号，怎样划掉记号，自然叫人想到用可变数组作命令式的实现。Scheme 代码就这么做，还用上了 George Kangas 好心告诉我们的两项重要优化。

不过，正如 Scheme 宏和 Haskell 代码所示，埃拉托色尼筛法也可以纯函数式地实现。写这个 Haskell 实现并不求快，求的是纯函数式、能给人启发、简到不能再简，还能推广到别的数筛，比如“幸运数”筛。和别的 Haskell 算法一样，它产生一个素数流。这个 Haskell 实现只存放#emph[代表]数的记号，从来不存数本身。它不光不用乘法、除法和取余，连一般的加法和数的比较也免了。我们#emph[只]用后继、前驱和与零比较。前驱也很容易去掉。因此，这个算法也适用于 Church 数、Peano 数或椭圆环的元素，在那里与零比较和求后继只费常量时间，其他算术运算就要麻烦些。

=== 版本

当前版本为 1.5，2007 年 2 月 12 日。

=== 参考文献

Melissa O'Neill: Re: Genuine Eratosthenes sieve \
几封解释筛法及其与冒牌货的区别的信，2007 年 2 月贴在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Scheme/Eratosthenes-sieve.txt")[`Eratosthenes-sieve.txt`]（已收入本文集的《Eratosthenes 筛法：从 Scheme 过程到 syntax-rules 宏》）（6K） \
Eratosthenes sieve and its optimal implementation \
解释原来的埃拉托色尼筛法及其优化。 \
原文以 Re: arbitrary precision rationals 为题，于 2001 年 11 月 13 日星期二 15:07:34 -0800 贴在新闻组 comp.lang.scheme 上。

#link("https://okmij.org/ftp/Haskell/number-sieve.lhs")[`number-sieve.lhs`]（已收入本文集的《更好的 Eratosthenes 筛法与幸运数》）（4K） \
纯函数式的、极简的埃拉托色尼筛法和幸运数筛法的文学程序设计风格的 Haskell98 源代码。 \
代码最初见于 2007 年 2 月 12 日星期一 18:37:46 -0800（PST）贴在 Haskell-Cafe 邮件列表上的文章 Even better Eratosthenes sieve and lucky numbers。

#link("https://okmij.org/ftp/Scheme/macros.html#syntax-rule-stress-test")[A stress test of the syntax-rule macro-expander]（已收入本文集的《Scheme 中的低层和高层宏程序设计》） \
把埃拉托色尼筛法写成一个 syntax-rule 宏，在宏展开时判定 Church–Peano 数是不是素数。

Lucky numbers: another number sieve \
#link("http://mathworld.wolfram.com/LuckyNumber.html") \
#link("http://www.research.att.com/~njas/sequences/A000959")

#link("https://okmij.org/ftp/Computation/relatively-prime-prob.html")[Random Relative Primes]（已收入本文集的《随机选取的整数互素的概率》）

== 序列的笛卡儿积

这篇文章给出了计算 `n` 个序列的笛卡儿积这个问题的一种解法（用 Scheme）。例如

```scheme
    (cross-product '((0) (0 1 2 3) (1 2)))
```

求值得到

```scheme
    ((0 0 1) (0 0 2) (0 1 1) (0 1 2) (0 2 1) (0 2 2) (0 3 1) (0 3 2))
```

用上标准的（SRFI-1）`append-map` 函数，解法就格外漂亮。

=== 版本

当前版本为 1.1，2001 年 1 月 11 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/cross-product.txt")[`cross-product.txt`]（已收入本文集的《序列的叉积》）（2K） \
Re: combinatorial stuff ?? \
带有完整代码和运行记录的文章，2001 年 1 月 11 日星期四 19:59:45 GMT 贴在新闻组 comp.lang.scheme 上。
