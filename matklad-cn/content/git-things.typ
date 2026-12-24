#import "../common.typ": *

= git 杂谈 <matklad-git-things>

#note[原文：#link("https://matklad.github.io/2023/12/31/git-things.html")[Git Things]，2023 年 12 月 31 日发布。]

一些与 git 有关、不太常有人谈及的零碎想法。

== “不是火箭科学”法则适用于合并提交

每个提交都应当通过测试吗？如果应当，那么你所实现的#link("https://graydon2.dreamwidth.org/1597.html")[“不是火箭科学”法则]，就必须验证这个性质。它多半没有，只测试了把特性分支合并到主分支的最终结果。

所以，在典型的项目中，把 pull request #emph[合并]到主分支是有用的：合并提交的线性序列，就是历次成功的 CI 运行的记录，也正是你想用 `git bisect` 来搜索的提交集合。

在特性分支内部，不一定每个提交都能通过测试（甚至不一定能构建），而这是有用的性质！下面是利用它的一些方法：

- 修正 bug 时，先用一个单独的提交加入会失败的测试。这样，任何人都很容易验证，没有后续的修正，测试确实会失败。

  相关的建议：我经常看到有人把目前失败、或者留待以后修正的测试注释掉。这不好，因为注释掉的代码腐烂得比当红的 JavaScript 框架还快。应当调整断言，让它们锁定当前的（错误的）行为，并加上清楚的 `// TODO:` 注释，说明正确的结果应该是什么。这样既能防止这类测试腐烂，又能在不相关的改动碰巧修正了这种行为时及时发现。

- 如果要重构一个用法很多的 API，就把工作拆成两个提交。在第一个提交中，改动 API 本身，但不碰用法。在第二个提交中，机械地调整所有调用处。

  这样，评审时就很容易把有意义的改动与庞大但没什么内容的 diff 分开。

- `git mv` 是假的。很长一段时间里，我以为 `git mv` 会加入某种特殊的 git 元数据，说明文件移动过，让 `diff` 或 `blame` 能明白。并非如此：`git mv` 本质上就是先 `mv` 再 `git add`。git 并不专门记录文件的移动，“移动过”只是 diff 工具造成的错觉：它用启发式的方法，比较仓库在两个时间点的状态。

  因此，如果想把重构时的文件移动可靠地记录在 git 中，就应当作两个提交：第一个提交#emph[只]移动文件，不作任何改动；第二个提交再作所有必需的修补。

  说到移动，可以考虑把下面这些加到 `gitconfig` 中：

  ```
  [diff]
    colormoved = "default"
    colormovedws = "allow-indentation-change"
  ```

  这样，移动过的行在 `diff` 中会以不同的颜色显示，不会与添加和删除混淆，评审起来更容易。我不明白为什么这不是默认设置，也不明白为什么 GitHub 的 UI 中没有这个选项。

“合并到主分支，但对特性分支作 rebase”，git 新手可能不容易理解这条规则。幸好，很容易用“不是火箭科学”法则来保证它得到遵守。历史与源代码一样，都是项目的一部分。可以写一个测试，调用 git 命令，检查历史中的合并提交是否都来自合并机器人。既然如此，不妨也检查一下仓库中有没有大文件：仓库只会越来越大，以后想把大型 blob 从仓库中去掉可不容易！

== 提交信息

我要用最容易挑起争端的方式来说这件事 :)

如果你的项目的提交信息非常棒，既有简短而精确的摘要行，又有长篇而详细的正文，这多半意味着你的 CI 和代码评审流程很烂。

改动与改动并不相同。在典型的项目中，#emph[应当]作的改动大多小而琐碎：改几个名字，收紧可见性，对用户可见的功能作些注重细节的打磨。

可是，在典型的项目中，合并一个琐碎的改动很慢。修正注释中 `it's/its` 的笔误，要花多久？推送改动本身多半要 30 秒，等 CI 结果要 30 分钟，评审往返一次要 3 小时。

改动的固定成本极其巨大。主分支的把关，使人很不愿意作琐碎的改动。结果，这样的改动要么根本没有人做，要么作为附赠品，顺手粘在较大的改动上。无论如何，提交和 PR 的总数都会下降。而你之所以会把提交信息写得像小说一样，是因为反正得等前一个 PR 合并进去。

怎样能做得更好？

#emph[第一]，把改动做得更小、更频繁。你很可能做得到。至少，我的提交数往往超过大多数同事（#link("https://github.com/intellij-rust/intellij-rust/graphs/contributors")[例子]）。这不是因为我效率更高，我只是把工作分得更细。

#emph[第二]，让 CI 异步。在工作流程中的任何时候，都不应当干等 CI 通过。应当把改动标记为待合并，转向下一件事，只在 CI 失败时才回来。这一点 bors-ng 做对了：可以在提交 PR 之后立即 `r+`。而 GitHub 的合并队列做错了：在 PR 自身的检查变绿之前，没法把 PR 加入队列。

#emph[第三]，我们的评审流程是反的。评审是在代码进入主分支#emph[之前]作的，但对大多数并非性命攸关的项目来说，这样效率很低。更好的做法是，只要“不是火箭科学”法则允许，就乐观地合并大多数改动，以后再就地评审主分支中的代码。而且，不要在 web ui 中添加评论，而是直接改动代码，发一个新的 PR 并抄送原作者。

#quote(block: true, attribution: [#link("https://rfc.zeromq.org/spec/42/")[Collective Code Construction Contract]])[
14. 维护者#strong[不得]对正确的补丁作价值判断。
15. 维护者#strong[应当]迅速地合并其他贡献者的正确补丁。

……

18. 任何贡献者如果对补丁有价值判断，都#strong[应当]用自己的补丁来表达。
]

我怀疑这种工作流程原样照搬能不能行得通，但 #link("https://zed.dev")[Zed] 的想法，即直接让两个人同时在同一个编辑器中写代码，我持谨慎的乐观态度。我认为它能达到类似的效果，又巧妙地避开了人们的顾虑：不必让代码暂时不经评审就进入主分支。

好了，回到 git！

#emph[第一]，并非每个项目都需要干净的历史。你有没有看过自己的个人博客或 dotfiles 的 git 历史？如果没有，尽可以用 `.` 作提交信息。#display[#link("https://github.com/matklad/matklad.github.io")] 我就是这样做的，到目前为止没有问题。

#emph[第二]，并非每个改动都需要很棒的提交信息。如果改动真的很小，我觉得用 `minor` 作提交信息也无妨！

#emph[第三]，有些改动绝对需要非常详细的提交信息。如果#emph[确实有]背景要交代，务必把它全部写进提交信息（并把一部分作为注释写进源代码）。这时，有一条诀窍：#emph[先写提交信息！]

开发较大的功能时，我先用 #display[`git commit --allow-empty`] 写下自己打算做什么。大多数时候，写到提交信息的第三段，我就会意识到计划有缺陷，于是加以完善。所以，等到真正动手写代码，我已经处于第二次迭代了。做完之后，我只要用 amend 把实际的改动并入这个提交，提交信息已经写好，只需要稍作调整。

关于提交信息，最后还想谈一点：`man git-commit` 说，摘要行应当短于 50 个字符。这感觉显然不对，实在太短了！#link("https://www.kernel.org/doc/html/v4.10/process/submitting-patches.html")[内核文档]建议的上限是 70 到 75，合理得多！而且，看看最近的一些内核提交，50 个显然不够！

```
<---               50 个字符                 --->

get_maintainer: remove stray punctuation when cleaning file emails
get_maintainer: correctly parse UTF-8 encoded names in files
locking/osq_lock: Clarify osq_wait_next()
locking/osq_lock: Clarify osq_wait_next() calling convention
locking/osq_lock: Move the definition of optimistic_spin_node into osq_lock.c
ftrace: Fix modification of direct_function hash while in use
tracing: Fix blocked reader of snapshot buffer
ring-buffer: Fix wake ups when buffer_percent is set to 100
platform/x86/intel/pmc: Move GBE LTR ignore to suspend callback
platform/x86/intel/pmc: Allow reenabling LTRs
platform/x86/intel/pmc: Add suspend callback
platform/x86: p2sb: Allow p2sb_bar() calls during PCI device probe

<---               50 个字符                 --->
```

#strong[更新（2026-02-23）：]给 git 的一个 PR：#link("https://github.com/git/git/pull/2193")[\#2193]。

新年快乐，亲爱的读者！
