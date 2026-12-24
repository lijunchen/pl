#import "../common.typ": *

= git 杂谈 <matklad-git-things>

#note[原文：#link("https://matklad.github.io/2023/12/31/git-things.html")[Git Things]，2023 年 12 月 31 日发布。]

一堆不太常有人谈及的、与 git 相关的要点。

== “不是火箭科学”法则适用于合并提交

每个提交都应当通过测试吗？如果应当，你的#link("https://graydon2.dreamwidth.org/1597.html")[“不是火箭科学”法则]的实现就必须验证这个性质。它多半没有，而只测试把特性分支合并到主分支的最终结果。

所以，对典型的项目来说，把 pull request #emph[合并]到主分支是有用的：合并提交的线性序列，就是成功的 CI 运行的记录，也是你想用 `git bisect` 来搜索的提交集合。

在特性分支内部，不一定每个提交都能通过测试（甚至不一定能构建），而这是有用的性质！下面是利用它的一些方法：

- 修正 bug 时，先以单独的提交加入一个失败的测试。这样，任何人都很容易验证，没有后续的修正，测试确实会失败。

  相关的建议：我经常看到有人把目前失败的测试，或者将来才会修正的测试注释掉。这不好，因为注释掉的代码腐烂得比当红的 JavaScript 框架还快。应当调整断言，使它们锁定当前的（错误的）行为，并加上清楚的 `// TODO:` 注释，解释正确的结果会是什么。这样既能防止这类测试腐烂，又能捕捉到不相关的改动修正了这种行为的情形。

- 要重构有大量用法的 API，把工作拆成两个提交。在第一个提交中，改动 API 本身，但不碰用法。在第二个提交中，机械地调整所有调用处。

  这样，在评审时很容易把有意义的改动与庞大但平凡的 diff 分开。

- `git mv` 是假的。很长一段时间，我以为 `git mv` 会加入某种特殊的 git 元数据，告诉它文件移动过了，使 `diff` 或 `blame` 能理解。并非如此：`git mv` 本质上就是 `mv` 之后再 `git add`。git 中没有任何东西专门跟踪文件的移动，“移动过”的错觉是由 diff 工具造成的，它以启发式的方法来比较仓库在两个时间点的状态。

  因此，如果想在重构期间把文件移动可靠地记录在 git 中，就应当作两个提交：第一个提交#emph[只]移动文件，不作任何改动，第二个提交进行所有必需的修补。

  说到移动，可以考虑把下面这些加到 `gitconfig` 中：

  ```
  [diff]
    colormoved = "default"
    colormovedws = "allow-indentation-change"
  ```

  这样，移动过的行在 `diff` 中会以不同的颜色显示，代码的移动就不会与添加和删除混淆，更容易评审。我不明白为什么这不是默认设置，也不明白为什么 GitHub 的 UI 中没有这个选项。

“合并到主分支，但对特性分支作 rebase”，对 git 新手来说可能是难以理解的规则。幸好，很容易用“不是火箭科学”法则来强制这个性质。历史与源代码一样，都是项目的一部分。可以写一个测试，调用 git 命令，检查历史中仅有的合并提交都来自合并机器人。既然如此，不妨也测试仓库中没有大文件：仓库的大小只会增长，以后想把大型 blob 从仓库中去掉可不容易！

== 提交信息

让我用最有煽动性的方式来说这件事 :)

如果你的项目有非常棒的提交信息，既有简短而精确的摘要行，又有冗长而详细的正文，这多半意味着你的 CI 和代码评审流程很烂。

并非所有改动都是平等的。在典型的项目中，大多数#emph[应当]作出的改动都小而平凡：一些重命名，收紧可见性，对用户可见功能的“注重细节”的打磨。

然而，在典型的项目中，把平凡的改动合并进去很慢。你要花多久才能修正注释中 `it's/its` 的笔误？推送实际的改动多半要 30 秒，得到 CI 结果要 30 分钟，评审往返一次要 3 小时。

作出改动的固定成本极其巨大。主分支的把关强烈地抑制了平凡的改动。结果，这样的改动要么根本没有人做，要么作为顺手的附赠，粘在较大的改动上。无论如何，提交和 PR 的总数都会下降。而你之所以精心撰写小说般的提交信息，是因为反正得等前一个 PR 合并进去。

怎样能做得更好？

#emph[第一]，使改动更小、更频繁。你很可能做得到。至少，我的提交数往往超过大多数同事（#link("https://github.com/intellij-rust/intellij-rust/graphs/contributors")[例子]）。这不是因为我的生产力更高，我只是以更小的批量来工作。

#emph[第二]，使 CI 异步。在工作流程中的任何时候，都不应当等待 CI 通过。应当把改动标记为待合并，转向下一件事，只在 CI 失败时才回来。这是 bors-ng 做对的一点：可以在提交 PR 之后立即对它 `r+`。这是 GitHub 合并队列做错的一点：在 PR 自身的检查变绿之前，不可能把 PR 加入队列。

#emph[第三]，我们的评审流程是反的。评审是在代码进入主分支#emph[之前]进行的，但对大多数并非性命攸关的项目来说，这没有效率。更好的做法是，只要“不是火箭科学”法则允许，就乐观地合并大多数改动，然后再在主分支中就地评审代码。而且，不是在 web ui 中添加评论，而是直接就地改动代码，发一个新的 PR 并抄送原作者。

#quote(block: true, attribution: [#link("https://rfc.zeromq.org/spec/42/")[Collective Code Construction Contract]])[
14. 维护者#strong[不得]对正确的补丁作价值判断。
15. 维护者#strong[应当]迅速地合并其他贡献者的正确补丁。

……

18. 任何对补丁有价值判断的贡献者，都#strong[应当]通过自己的补丁来表达它们。
]

我怀疑这种工作流程能不能原样地行得通，但对 #link("https://zed.dev")[Zed] 的想法，即直接允许两个人同时在同一个编辑器中写代码，我持谨慎的乐观态度。我认为它达到了类似的效果，并漂亮地避开了对允许暂时未经评审的代码的不安。

好了，回到 git！

#emph[第一]，并非每个项目都需要干净的历史。你有没有看过自己的个人博客或 dotfiles 的 git 历史？如果没有，尽可以用 `.` 作提交信息。我对 #display[#link("https://github.com/matklad/matklad.github.io")] 就是这样做的，到目前为止没有问题。

#emph[第二]，并非每个改动都需要很棒的提交信息。如果改动真的很小，我会说 `minor` 就是可以接受的提交信息！

#emph[第三]，有些改动绝对需要非常详细的提交信息。如果确实#emph[有]背景，务必把它全部写入提交信息（并把一部分作为注释写到源代码中）。对这种情形，有一条诀窍：#emph[先写提交信息！]

我在开发较大的功能时，先用 #display[`git commit --allow-empty`] 写下自己打算做什么。大多数时候，写到提交信息的第三段，我就会意识到自己的计划有缺陷，并加以完善。所以，等到真正动手写代码时，我已经处于第二次迭代了。而完成之后，我只要用实际的改动来修补这个提交，提交信息就已经在那里，只需要稍作调整。

关于提交信息，最后还想谈一点：`man git-commit` 告诉我，摘要行应当短于 50 个字符。这感觉显然不对，实在太短了！#link("https://www.kernel.org/doc/html/v4.10/process/submitting-patches.html")[内核文档]建议的上限是合理得多的 70 到 75！而且，看看最近的一些内核提交，50 个显然不够！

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
