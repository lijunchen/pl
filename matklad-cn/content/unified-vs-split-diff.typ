#import "../common.typ": *

= 合并式 diff 与分栏式 diff <matklad-unified-vs-split-diff>

#note[原文：#link("https://matklad.github.io/2023/10/23/unified-vs-split-diff.html")[Unified Versus Split Diff]，2023 年 10 月 23 日发布。]

对代码评审来说，合并式 diff 和分栏式 diff，哪种更好？

对我来说，分栏式 diff 是这样的：

#pic(image("figures/unified-vs-split-diff-277481233-026508cf-47ed-4897-934a-fee18b708553.png", alt: ""))

而这是合并式的：

#pic(image("figures/unified-vs-split-diff-277481510-12ee62af-0305-412b-9f37-57a37744751b.png", alt: ""))

如果改动简单而小，两种视图都不错。但对更大、更复杂的改动，两种对我都没用。

对于大型改动，我不想作“diff 评审”，而想对代码库在特定时刻的状态作真正的代码评审，特别注意最近改动过的区域，但大体上只是作一般的评审，就像我在写这些代码一样。我需要运行测试，使用转到定义和其他编辑器导航功能，应用局部的改动来检查有些东西能否写得不同，查看更广的上下文以注意到#emph[本应]改动的东西，以及总的来说，注意到代码库中任何可能不太对劲的地方，而不管代码是沿着怎样的历史路径到达当前状态的。

所以，对我来说，理想的 diff 视图会是这样的：

#pic(image("figures/unified-vs-split-diff-277485436-5e9ff9d5-325b-4e2c-8285-4acb6a8c088b.png", alt: ""))

左边是代码的当前状态（也就是磁盘上的状态），改动在页边含蓄地高亮出来。右边是当前在左边可见的那部分代码库的合并式 diff。

可惜，工具对这种评审形式的支持不佳：似乎人人都乐于评审 diff，而不是真正的代码？

对这种风格的评审，我有一套技术含量很低、相当低效的工作流程。用 #link("https://github.com/matklad/config/blob/master/xtool/src/gpr.rs")[`gpr` 脚本]在本地签出 pull request：

```console
$ gpr 1234 --review
```

在内部，它大致执行

```console
$ git fetch upstream refs/pull/1234/head
$ git switch --detach FETCH_HEAD
$ git reset $(git merge-base HEAD main)
```

最后一行是关键：它抹去了 pull request 的所有提交，但保留了所有的改动。这使我可以滥用自己暂存和提交的工作流程来作代码评审：#link("https://github.com/kahole/edamagit")[edamagit] 显示改动文件的列表，我在编辑器中可以使用“转到下一处/上一处改动”的快捷键，甚至可以用暂存区来标记我评审过的改动块。

我唯一得#emph[不到]的，是 magit 状态缓冲区与编辑器中当前打开的文件之间的自动同步。也就是说，要查看当前文件并在旁边查看 diff，就得手工打开 diff，并滚动到我当前正在看的位置。

我希望有更容易的办法来这样贴近代码，而不必构建定制的临时工具！

又及：本文讲的是怎样评审代码，但评审代码不一定是代码评审的主要目标。见这篇相关的文章：#link("https://matklad.github.io/2021/01/03/two-kinds-of-code-review.html")[#emph[两种代码评审]]。
