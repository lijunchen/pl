#import "../common.typ": *

= 永远要追溯 <matklad-always-be-blaming>

#note[原文：#link("https://matklad.github.io/2026/05/18/always-be-blaming.html")[Always Be Blaming]，2026 年 5 月 18 日发布。]

几条诀窍，把你的代码理解力提升到四维。

我以前写过阅读代码有多重要：#display[#link("https://matklad.github.io/2025/09/04/look-for-bugs.html")[#emph[留心 bug]]]我默认的读法是“预测式的”：并不真的逐行阅读，而是先弄明白代码想解决什么问题，想象自己会怎样解决，再去读脑中所想与编辑器中所见之间的“diff”。“diff”不为空，意味着要么我的理解有 bug，要么代码有改进的机会。

这是二维的阅读，理解的是代码定格在某一刻的快照。要发现“这感觉有点怪”的反常之处，值得进一步追查，这通常就足够了。

理想的代码是无记忆的：它恰好解决手头的问题。真实的代码则大多是马尔可夫的：代码在时刻 `T` 的样子，不仅取决于问题本身，还取决于它在时刻 `T - 1` 的样子。第三维，就是追踪代码随时间的演化：#link("https://en.wikipedia.org/wiki/Where_Do_We_Come_From%3F_What_Are_We%3F_Where_Are_We_Going%3F#/media/File:Paul_Gauguin_-_D'ou_venons-nous.jpg")[《我们从哪里来？我们是谁？我们往哪里去？》]。

再下一步，是理解#emph[为什么]。当初写这段代码时，我们是怎么想的？这时，“心智理论”这个概念就派得上用场了。我自己很晚才知道这个术语，所以在这里为#link("https://xkcd.com/1053/")[今天幸运的一万人]简单介绍一下。心智理论，是想象自己置身他人内心的能力。不只是站在他人的位置上（“换作是我，肯定不会这么做”），而是用他人的头脑去想（“#emph[我]不会那样做，但我明白#emph[他们]为什么那样做”）。这种能力是人们后天学会的。相关的实验是这样的：让一个孩子待在有玩具的房间里，房间的另一头坐着一个娃娃，然后问孩子：“娃娃看到了什么？”年龄较小的孩子描述的是#emph[自己]看到的房间，较大的孩子则渐渐能体会到，娃娃看到的是另一番样子。

所以，阅读代码的目标就是#emph[这个]：理解原作者当时在想#emph[什么]，以及#emph[为什么]这样想。

#divider

玄乎的话到此为止，来说些实用的建议。首先，读一读 #display[#link("https://mislav.net/2014/02/hidden-documentation/")[《Every line of code is always documented》]，]它非常好。

其次，确保自己可以#emph[毫不费力地]查出一段代码是怎样演化而来的。这比看上去要难！只有 `git blame` 是不够的：容易解决的问题与需要解决的问题之间，隔着一条沟。

`git blame` 回答的是空间上的问题：“这个文件的每一行分别是怎么来的”，因为这种问题的界面比较好做：给每一行标注提交散列值就行。但大多数时候，你问的不是这个！你关心的不是整个文件，而是中间的一小段代码，你想知道的是#emph[它]在时间上的历史。

虽然我#link("https://tigerbeetle.com/blog/2025-08-04-code-review-can-be-better/")[不喜欢在浏览器中工作]，但 GitHub 的网页追溯界面，多半比本地默认的要好用。首先是 #kbd("y") 快捷键，它把这样的符号引用

```
https://github.com/tigerbeetle/tigerbeetle/blob/main/src/vsr/replica.zig
```

解析为 URL 中带有提交散列值的引用：

```
https://github.com/tigerbeetle/tigerbeetle/blob/c54f613a2eb2a127a0ba212704e3fa988c42e5cb/src/vsr/replica.zig
```

这个提交散列值至关重要，因为它锚定了整个仓库：如果从网页上打开另一个文件，看到的就是它在那个提交时的样子。这样，你就不会目光短浅地只盯着眼前的 diff，而能看清那个时间点上的全部上下文。

所以，我平常的网页工作流程是：

- 用 #kbd("ctrl+f") 找到感兴趣的那一行
- 用 #kbd("b") 切换追溯视图
- 点几次“blame prior to change”（追溯此改动之前），每次都重新 #kbd("ctrl+f")，回到我好奇的那段代码
- 用 #kbd("cmd") 加点击，在新标签页中打开可能相关的提交，这样提交散列值就固定在 URL 里了
- 然后，在提交页面上，点“Browse files”按钮，再按 #kbd("t") 转到其他文件。或者用 #kbd("cmd+l") 聚焦浏览器的地址栏，按需作 `s/commit/tree/`（或反过来！），在 diff 视图与快照视图之间切换

再说一遍，我的目标不是在文件上标注 diff，而是得到那个值得关注的提交的“虚拟签出”。

在职业生涯的大部分时间里，我用的都是网页上的这套做法，但现在终于找到了在本地复现它的办法。要点是让追溯“就地”进行：不用 `git blame` 来标注代码行，而是直接切换到历史提交。我有下面这一组快捷键，堪称#link("https://susam.github.io/devil/")[恶魔]般的#link("https://github.com/abo-abo/hydra")[九头蛇]：

#kbd(", b l") 追溯行。它记下光标所在的 `$line`，运行 #display[`git blame -L $line,$line`]来找出引入这一行的 `$commit`，然后运行 #display[`git switch --detach $commit`]来签出它。我有一个#link("https://matklad.github.io/2024/07/25/git-worktrees.html")[专门的 worktree]用于代码考古，所以不担心会弄坏手头的工作。我还马马虎虎地试过保持“逻辑上的”光标位置，但效果不太好。有没有哪个 git 命令能直接告诉我“`$sha-A` 中的 `$file:$line:column`，在 `$sha-B` 中对应哪里”？

#kbd(", b p") 追溯父提交。它就是切换到当前 `HEAD` 的父提交，也就是 GitHub 上“blame before this change”所做的事（细节略有不同，因为它假定上一个命令是 #kbd(", b l")）。

#kbd(", b u") 撤销上一次追溯，回到前一个位置。我#emph[非常]喜欢网页上的一点：用 #kbd("cmd") 加点击，就能另开一条探索的分支。理论上本地也能做到，但我更愿意在磁盘上的一棵工作树上直接改来改去。偏爱就地追溯的一大理由是，LSP、`./zig/zig build test`、`rg` 之类的直接就能用。对我来说，这比小径分岔的花园更重要，而有撤销可用，也算说得过去。

最后，#kbd(", b w") 复制指向当前提交和当前行的 GitHub 链接，供我粘贴到浏览器中。现代版本控制有一个#emph[巨大]的问题：代码评审的评论是绝对关键的信息，却不在 git 仓库里，而是锁在别人的专有数据库中。我#link("https://tigerbeetle.com/blog/2025-08-04-code-review-can-be-better/")[没能用一个周末解决]这个问题，只好不情愿地迁就它。在浏览器中打开提交，就能找到对应的 PR 及其中的讨论。

要实现这种追溯流程，需要#link("https://github.com/matklad/config/blob/801d0781b005db574e6b42b813058741dd8ef390/tools/my-code/src/blame.ts")[一点定制的代码]。欢迎取用，但要当心，它有些粗糙，特别是在保持光标位置方面。把它做到可以正式投入使用的程度，听起来是个有趣的项目 ;-)
