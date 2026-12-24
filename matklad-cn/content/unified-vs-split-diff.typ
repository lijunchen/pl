#import "../common.typ": *

= 合并式 diff 与分栏式 diff <matklad-unified-vs-split-diff>

#note[原文：#link("https://matklad.github.io/2023/10/23/unified-vs-split-diff.html")[Unified Versus Split Diff]，2023 年 10 月 23 日发布。]

对代码评审来说，合并式 diff 和分栏式 diff，哪种更好？

在我这里，分栏式 diff 是这样的：

#pic(image("figures/unified-vs-split-diff-277481233-026508cf-47ed-4897-934a-fee18b708553.png", alt: ""))

而这是合并式的：

#pic(image("figures/unified-vs-split-diff-277481510-12ee62af-0305-412b-9f37-57a37744751b.png", alt: ""))

如果改动又小又简单，两种视图都不错。但如果改动更大、更复杂，两种对我都没用。

对大型改动，我不想作“diff 评审”，而想针对代码库在某一时刻的状态，作真正的代码评审。最近改动过的地方当然要特别注意，但大体上只是作一般的评审，就好像这些代码是我在写一样。我需要运行测试，使用转到定义等编辑器的导航功能；在本地改一改，看看有些东西能不能换一种写法；看看更大的范围，注意有没有#emph[本应]改动却没有改动的东西；总之，要找出代码库中任何不太对劲的地方，而不管它是怎样一步步变成现在这样的。

所以，对我来说，理想的 diff 视图更像是这样：

#pic(image("figures/unified-vs-split-diff-277485436-5e9ff9d5-325b-4e2c-8285-4acb6a8c088b.png", alt: ""))

左边是代码的当前状态（也就是磁盘上的状态），页边以不起眼的方式标出改动。右边是合并式 diff，只针对左边当前看得见的那部分代码。

可惜，工具对这种评审形式支持不佳：似乎人人都乐于评审 diff，而不是真正的代码？

为了这样评审，我有一套土办法，效率相当低。先用 #link("https://github.com/matklad/config/blob/master/xtool/src/gpr.rs")[`gpr` 脚本]在本地签出 pull request：

```console
$ gpr 1234 --review
```

在内部，它大致执行

```console
$ git fetch upstream refs/pull/1234/head
$ git switch --detach FETCH_HEAD
$ git reset $(git merge-base HEAD main)
```

最后一行是关键：它抹去了 pull request 的所有提交，但保留了所有的改动。这样，我就可以把自己暂存和提交的那套工作流程挪用来作代码评审：#link("https://github.com/kahole/edamagit")[edamagit] 会列出改动过的文件，在编辑器中可以使用“转到下一处/上一处改动”的快捷键，甚至可以用暂存区来标记已经评审过的改动块。

唯一做#emph[不到]的，是让 magit 状态缓冲区与编辑器中当前打开的文件自动同步。也就是说，要想一边看当前文件，一边看 diff，就得手工打开 diff，再滚动到正在看的位置。

真希望不必自己拼凑工具，就能这样贴近代码！

又及：本文讲的是怎样评审代码，但评审代码不一定是代码评审的主要目标。见这篇相关的文章：#link("https://matklad.github.io/2021/01/03/two-kinds-of-code-review.html")[#emph[两种代码评审]]。
