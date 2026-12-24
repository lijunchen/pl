#import "../common.typ": *

= 永远要追溯 <matklad-always-be-blaming>

#note[原文：#link("https://matklad.github.io/2026/05/18/always-be-blaming.html")[Always Be Blaming]，2026 年 5 月 18 日发布。]

几条诀窍，使你的代码理解能力变成四维的。

我以前写过阅读代码的重要性：#display[#link("https://matklad.github.io/2025/09/04/look-for-bugs.html")[#emph[留心 bug]]]我默认的阅读方法是“预测式的”：并不真的逐行阅读代码。而是试着理解它想解决的问题，然后想象自己的解决办法，再阅读头脑中的东西与编辑器中看到的东西之间的“diff”。非空的“diff”意味着，要么是我的理解有 bug，要么是有机会改进代码。

这是二维的阅读，即理解代码在时间中冻结的快照。这通常足以发现“这感觉有点怪”的异常，它们值得进一步调查。

理想的代码是无记忆的：它精确地解决手头的问题。大多数真实的代码是马尔可夫的：代码在时刻 `T` 的形状，不仅取决于问题陈述，还取决于代码在时刻 `T - 1` 的形状。第三维就是追踪代码随时间的演化，#link("https://en.wikipedia.org/wiki/Where_Do_We_Come_From%3F_What_Are_We%3F_Where_Are_We_Going%3F#/media/File:Paul_Gauguin_-_D'ou_venons-nous.jpg")[《我们从哪里来？我们是谁？我们往哪里去？》]。

再下一步是理解#emph[为什么]。当时写这段代码时，我们在想什么？在这里，准备好“心智理论”的概念是有用的。我个人在人生中很晚才得知这个术语，所以让我为#link("https://xkcd.com/1053/")[今天幸运的一万人]作简短的介绍。心智理论是想象自己处于他人之身的能力。不只是设身处地（“在那种情形下，我肯定会采取不同的行动”），而是带着他人的头脑（“#emph[我]不会那样做，但我明白#emph[他们]为什么那样做”）。这是人们后天学会的。其实验设置是，让一个孩子待在有玩具的房间里，有一个娃娃坐在房间靠近另一端的地方，然后问孩子“娃娃看到了什么？”。年龄较小的孩子从#emph[自己的]视角来描述房间，较大的孩子则开始凭直觉知道娃娃的视角是不同的。

所以，#emph[这]就是阅读代码的目标：理解原作者当时在想#emph[什么]，以及#emph[为什么]。

#divider

玄虚的话到此为止，说一些实用的建议。首先，读一读 #display[#link("https://mislav.net/2014/02/hidden-documentation/")[《Every line of code is always documented》]，]它非常好。

其次，确保自己可以#emph[毫不费力地]查出给定的代码片段是怎样演化而来的。这比看起来更难！只用 `git blame` 不是答案：要当心容易解决的问题与需要解决的问题之间的差距。

`git blame` 回答的是“这个文件中的每一行是怎样出现的”这个空间问题，因为它有比较直截了当的 UI：给每一行标注提交散列值。但大多数时候，你问的不是这个问题！你不关心文件！文件中间有一小段代码，你想要的是#emph[它]在时间上的历史。

虽然我#link("https://tigerbeetle.com/blog/2025-08-04-code-review-can-be-better/")[不喜欢在浏览器中工作]，但 GitHub 用于追溯的网页界面，多半比本地默认能得到的更好。它从 #kbd("y") 快捷键开始，该快捷键把这样的符号引用

```
https://github.com/tigerbeetle/tigerbeetle/blob/main/src/vsr/replica.zig
```

解析为 URL 中带有提交散列值的引用：

```
https://github.com/tigerbeetle/tigerbeetle/blob/c54f613a2eb2a127a0ba212704e3fa988c42e5cb/src/vsr/replica.zig
```

这个提交散列值至关重要，因为它锚定了整个仓库：如果从网页 UI 打开另一个文件，会显示它在那个提交时的样子。这使你不会目光短浅地只专注于所讨论的 diff，而可以吸收那个时间点上的全部上下文。

所以，我平常的网页工作流程是：

- 用 #kbd("ctrl+f") 找到感兴趣的那一行
- 用 #kbd("b") 切换追溯视图
- 点击几次“blame prior to change”（追溯此改动之前），并重复 #kbd("ctrl+f")，回到我感到好奇的片段。
- 用 #kbd("cmd") 加点击，在新的标签页中打开可能相关的提交，把它们的提交散列值钉在 URL 中。
- 然后，在提交页面上，用“Browse files”按钮和 #kbd("t") 转到其他文件。或者用 #kbd("cmd+l") 聚焦浏览器的地址栏，并按需作 `s/commit/tree/`（或反过来！），在 diff 视图与快照视图之间切换。

再说一遍，我在这里的目标不是给文件标注 diff，而是得到有意思的那个提交的“虚拟签出”。

在职业生涯的大部分时间里，我使用的都是这种网页的做法，但现在终于找到了在本地复现它的方法。想法是使追溯“就地”进行。不用 `git blame` 来标注代码行，而是直接切换到历史提交。我有以下快捷键的#link("https://susam.github.io/devil/")[恶魔]#link("https://github.com/abo-abo/hydra")[九头蛇]：

#kbd(", b l") 追溯行。它记下光标所在的 `$line`，运行 #display[`git blame -L $line,$line`]来找出引入这一行的 `$commit`，然后运行 #display[`git switch --detach $commit`]来签出它。我有#link("https://matklad.github.io/2024/07/25/git-worktrees.html")[专门的 worktree]用于代码考古，所以不担心会弄坏自己的工作。它还半心半意地尝试维持“逻辑上的”光标位置，但效果不太好。有没有哪个 git 命令能直接告诉我，“`$sha-A` 中的 `$file:$line:column`，在 `$sha-B` 中等价于什么？”

#kbd(", b p") 追溯父提交。它就是切换到当前 `HEAD` 的父提交，即 GitHub 上“blame before this change”所做的事（它的工作方式略有不同，因为它假设前一个命令是 #kbd(", b l")）

#kbd(", b u") 撤销上一次追溯操作，切换到前一个点。我#emph[真的]很喜欢在网页上可以用 #kbd("cmd") 加点击来创建另一条探索的分支。理论上，这可以在本地复现，但我更喜欢破坏性地修改磁盘上单独的一棵工作树。偏爱就地追溯的一大理由是，LSP、`./zig/zig build test`、`rg` 之类的直接就能用。对我来说，这比小径分岔的花园更重要，而撤销是可以接受的变通办法。

最后，#kbd(", b w") 复制指向当前提交和行的 GitHub 链接，我可以把它粘贴到浏览器中。现代版本控制领域的一个#emph[巨大]问题是，以代码评审评论形式存在的绝对关键的信息，不是 git 仓库的一部分，而是锁在别人的专有数据库中。我#link("https://tigerbeetle.com/blog/2025-08-04-code-review-can-be-better/")[没能在一个周末之内解决]这个问题，只好不情愿地适应它。在浏览器中打开提交，也会把你链接到 PR 及其讨论。

实现这种追溯的工作流程，需要#link("https://github.com/matklad/config/blob/801d0781b005db574e6b42b813058741dd8ef390/tools/my-code/src/blame.ts")[一点定制的代码]。请随意使用，但要当心，它有些粗糙，特别是在维持当前光标位置方面。制作它的可用于生产的版本，听起来像是有趣的项目 ;-)
