#import "../common.typ": *

= 带环图的纯函数式变换与信用卡变换 <oleg-credit-card>

#note[原文：#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#ccard-transform")[Pure-functional transformations of cyclic graphs and the Credit Card Transform]，选自 Algorithms and Data Structures, using Haskell，作者最后更新于 2013 年 11 月 5 日。]

在一门纯的、非严格的语言里变换图，环的确叫人为难。源图里有环，就得想个办法给遍历过的节点做记号——可是我们既不能变更节点，甚至也不能用一个通用的（“派生的”）相等操作符来比较节点。目标图里有环，又得记下哪些节点已经构造好了，才好回过头来引用它们。一个显而易见的解法是求助于状态单子或 `IORef`。还有一个不用单子的解法，维护一本已经构造好的节点的字典。后一种解法就没那么显然了：看起来，一个节点总得等到造好了，才能加进字典里去。这样一来，在造它的子孙节点时就用不上更新过的字典了——偏偏这些子孙节点得靠更新过的字典才能连回来。不过，用#emph[信用卡变换]（又名“先买后付”变换），就能克服这个困难。要想不碰上底值，我们只消赶在“到期日”之前“付款”就行了。

为了说明这个办法，下面这篇文章考虑怎样把一个非确定性有限自动机（NFA）打印出来，再把它变换成一个确定性有限自动机（DFA）。NFA 和 DFA 都用带环的图表示。

== 版本

当前版本为 1.3，2002 年 8 月 18 日。

== 参考文献

#link("https://okmij.org/ftp/Haskell/CCard-transform-DFA.lhs")[`CCard-transform-DFA.lhs`]（已收入本文集的《先买后付：把带环的非确定性自动机确定化》）（10K） \
以文学程序设计的方式讲解这项技术的 Haskell 代码。 \
代码最早见于 2002 年 8 月 8 日星期四 16:11:30 -0700 贴在 Haskell-Cafe 邮件列表上的信 Transformations of cyclic graphs \[Was: Efficiency of list indices in definitions\]。

Tying the knot: How to build a cyclic data structure \
Haskell Wiki 上 CommonHaskellIdioms 中的一页。

Trying to tie the knot \
#link("http://www.mail-archive.com/haskell@haskell.org/msg10687.html") \
Haskell 邮件列表上的一封信，讲一个有助于用#emph[向前的链接]打结的不动点组合子。发表于 2002 年 4 月 12 日星期五 18:44:07 -0700。
