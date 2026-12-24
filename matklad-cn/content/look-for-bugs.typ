#import "../common.typ": *

= 留心 bug <matklad-look-for-bugs>

#note[原文：#link("https://matklad.github.io/2025/09/04/look-for-bugs.html")[Look Out For Bugs]，2025 年 9 月 4 日发布。]

在职业生涯的中期，我写代码的方式有过一次很大的转变，就是真正接受了这篇文章的想法：#display[#link("https://www.teamten.com/lawrence/programming/dont-write-bugs.html")[#emph[Don’t Write Bugs]]]

以前，我写代码注重的是迭代：先写出程序的草稿，设置某种测试来验证它做了该做的事，然后就快速迭代，直到通过所有检查。

刚学编程时，这种做法好极了：当时与我无关的东西，可以靠迭代对付过去，专心于重要的东西。在“паблик статик войд мэйн стринг а-эр-джи-эс”#footnote[译注　用俄语字母拼写的“public static void main String args”的读音。]中，是 `String args` 还是 `String[] args`，谁在乎呢，反正只是某种晦涩的咒语，与我正在做的走迷宫的小玩意毫不相干！

过了学习阶段还沿用这种做法，就错了。正如 Lawrence 所指出的，虽然#emph[可以]花时间在新写的代码中追查 bug，但如果着力于一开始就少写 bug（而不只是缩短迭代时间），bug 的数量就能大幅减少。这感觉就像是超能力（现在仍然如此）！

但怎样不制造 bug，已经有一篇非常好的文章了，我不打算重复。我想分享的是另一种与此相关的超能力：

#quote(block: true)[
只靠读代码，就能找到 bug。
]

我还记得第一次感受到这种超能力的时候。当时我在研究各种绳索（rope）的实现，其中看了 `ImmutableText.java`，这是 IntelliJ 所用的实现，是非常古老的、久经考验的代码。而仅仅通过阅读代码，我就发现了一个 bug，#link("https://github.com/JetBrains/intellij-community/commit/b16987177e6023cd971d22a503663b7d63691bb2")[后来已经修正]。这并不难，原来的代码只有 500 行啰嗦的 Java（没错，能用于生产的绳索只需要这么多）。而且我甚至没有#emph[刻意去]找 bug，我只是想弄懂代码怎样工作，它就自己跳到了我眼前。

也就是说，你可以找一个现有的软件，仔细地浏览其实现，发现真正的、可以修正的问题。对#emph[你自己的]软件也可以这样做！只要重读去年写的模块，就可能会发现微妙的问题。

我经常只是在 #link("https://www.youtube.com/watch?v=hPUL8Xo6MJw&list=PL9eL-xg48OM3pnVqFSRyBFleHtBBw-nmZ")[IronBeetle] 上讲解某个主题，就发现了 TigerBeetle 的问题：#link("https://youtu.be/2_IJJZFMH2M?si=oNnqd8oCckXo8OLf&t=1691")[直播中发现 bug]、#link("https://youtu.be/2_IJJZFMH2M?si=hluxJXQuK3XtDT3I&t=2090")[修正]、#link("https://github.com/tigerbeetle/tigerbeetle/pull/3194")[合并 PR]。

要做得更好，有一些诀窍：

关键是仔细地、慢慢地读。你真正在做的，是在头脑中建立程序的思维模型，阅读源代码只是手段。这一点怎么强调都不为过：编程就是在头脑中建立精确的理解，然后寻找你的大脑与 git 中的内容之间的 diff。

不要放过多读代码的机会。评审 PR 时，不要#emph[只]评审 diff，要评审整个子系统。写代码时，不妨随时停下来，探查一下周围，体会一下上下文。用 `git blame` 或 `git log -S` 来弄清代码在历史上的“为什么”。

阅读时，#emph[基本上]不要管文本的次序，不要只是从头到尾地读每个源文件。应当换用下面两种读法：

/ 跟随控制流: 从 `main` 或子系统中相当于 `main` 的地方开始，用“转到定义”来跟随想象中的程序计数器。

/ 盯住状态: 找出关键的数据结构和字段，搜索创建和修改它们的所有地方。

你要看到的，是贯穿空间与时间、状态与控制流的切片（参看#link("https://matklad.github.io/2021/04/26/concurrent-expression-problem.html")[#emph[并发的表达式问题]]）。

就在今天早些时候，我用第二种读法调试了一个还不能重现的问题。我找出了最近引入的关键赋值 #display[`connection.peer = header_peer;`，]然后用 #kbd("ctrl + f") 查找 `connection.peer`，立即就发现了自己思维模型中的一处空白。注意，这有赖于一个事实：所讨论的东西，即 `connection`，在源代码中始终叫这个名字！如果你的语言允许，就不要用 `self`，而要用恰当的名字。

找出并收集代码中容易出错的特定模式或一般的坏味道。在 Zig 中，如果同一个作用域中既有分配器又有 `try`，就#link("https://matklad.github.io/2025/08/16/reserve-first.html")[需要非常小心]。如果只是一个孤立的棘手函数，多半没问题。如果是函数之间的#emph[相互作用]很棘手，那就是坏味道，里面藏着 bug。

#divider

总之，要主动发现问题，读代码出奇地高效。给自己留出静心阅读的空间。阅读时，要想办法快速建立思维模型，这并不那么容易。
