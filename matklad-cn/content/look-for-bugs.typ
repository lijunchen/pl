#import "../common.typ": *

= 留心 bug <matklad-look-for-bugs>

#note[原文：#link("https://matklad.github.io/2025/09/04/look-for-bugs.html")[Look Out For Bugs]，2025 年 9 月 4 日发布。]

在职业生涯的中期，我编写代码的方式发生的最大转变之一，是内化了这篇文章的想法：#display[#link("https://www.teamten.com/lawrence/programming/dont-write-bugs.html")[#emph[Don’t Write Bugs]]]

以前，我以专注于迭代的心态来对待编码：写出程序的草稿，设置某种测试来验证它做到了想做的事，然后就快速迭代草稿，直到结果通过所有检查。

在我刚学编码时，这是极好的做法，因为它使我能够通过迭代越过当时对我无关紧要的东西，而专注于重要的东西。在“паблик статик войд мэйн стринг а-эр-джи-эс”#footnote[译注　用俄语字母拼写的“public static void main String args”的读音。]中，是 `String args` 还是 `String[] args`，谁在乎呢，反正只是某种晦涩的咒语，与我正在做的走迷宫的小玩意毫不相干！

在学习阶段之后仍沿用这种做法，是错误的。正如 Lawrence 所指出的，虽然#emph[可以]花时间在新写的代码中追查 bug，但如果专注于优化一开始引入的 bug 数量（而不只是迭代时间），就可以大幅减少它。这感觉像是（现在仍然感觉像是）超能力！

但已经有一篇非常好的文章讲怎样不制造 bug 了，所以我不打算重复。我想分享的是一种相关但不同的超能力：

#quote(block: true)[
只靠阅读代码就可以找到 bug。
]

我记得第一次感受到这种超能力的时候。我在调查各种绳索（rope）实现，其中查看了 `ImmutableText.java`，它是驱动 IntelliJ 的实现，是非常古老的、久经考验的代码。而仅仅通过阅读代码，我就发现了一个 bug，#link("https://github.com/JetBrains/intellij-community/commit/b16987177e6023cd971d22a503663b7d63691bb2")[后来已经修正]。这并不难，原来的代码只有 500 行啰嗦的 Java（没错，可用于生产的绳索只需要这么多）。而且我甚至没有#emph[试图]寻找 bug，它只是在我试图理解代码怎样工作时，自己跳到了我眼前。

也就是说，可以找一个现有的软件，仔细地浏览其实现，并发现可以修正的真正的问题。对#emph[你自己的]软件也可以这样做！只要重读去年编写的模块，就可能会发现微妙的问题。

我经常只是在 #link("https://www.youtube.com/watch?v=hPUL8Xo6MJw&list=PL9eL-xg48OM3pnVqFSRyBFleHtBBw-nmZ")[IronBeetle] 上讲解这个或那个主题时，就发现了 TigerBeetle 的问题：#link("https://youtu.be/2_IJJZFMH2M?si=oNnqd8oCckXo8OLf&t=1691")[直播中发现 bug]、#link("https://youtu.be/2_IJJZFMH2M?si=hluxJXQuK3XtDT3I&t=2090")[修正]、#link("https://github.com/tigerbeetle/tigerbeetle/pull/3194")[并合并 PR]。

下面是一些在这方面做得更好的诀窍：

关键是仔细的、缓慢的阅读。你真正在做的，是在头脑中建立程序的思维模型。阅读源代码只是达到这个目标的手段。这一点怎么强调都不为过：编程就是要在头脑中建立精确的理解，然后寻找你的大脑与 git 中的内容之间的 diff。

不要回避多读代码的机会。如果在评审 PR，不要#emph[只]评审 diff，而要评审整个子系统。编写代码时，不要犹豫，停下来探查和感受周围的上下文。用 `git blame` 或 `git log -S` 来理解代码在历史上的“为什么”。

阅读时，要#emph[基本上]忽略文本的次序，不要只是从头到尾地阅读每个源文件。应当使用另外两种框架：

/ 跟随控制流: 从 `main` 或子系统的等价物开始，用“转到定义”来跟随想象中的程序计数器。

/ 盯住状态: 找出关键的数据结构和字段，并搜索创建和修改它们的所有地方。

你想看到贯穿空间与时间、状态与控制流的切片（参看#link("https://matklad.github.io/2021/04/26/concurrent-expression-problem.html")[#emph[并发的表达式问题]]）。

就在今天早些时候，我用第二种技巧调试了一个还不能重现的问题。我找出 #display[`connection.peer = header_peer;`]是最近引入的关键赋值，然后用 #kbd("ctrl + f") 查找 `connection.peer`，这立即揭示了我的思维模型中的一处空白。注意，这有赖于一个事实：所讨论的东西，即 `connection`，在源代码中总是叫这个名字！如果你的语言允许，应当避免使用 `self`，而使用恰当的名字。

找出并收集代码中特定的易出错模式或一般的坏味道。在 Zig 中，如果同一个作用域中既有分配器又有 `try`，就#link("https://matklad.github.io/2025/08/16/reserve-first.html")[需要非常小心]。如果有孤立的棘手函数，多半没问题。如果函数之间有棘手的#emph[交互]，那就是坏味道，有些 bug 就潜伏在那里。

#divider

总之：在主动揭示问题方面，阅读代码出奇地高效。为平静的阅读创造空间。阅读时，要找到快速建立思维模型的方法，这并不完全是平凡的。
