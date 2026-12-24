#import "../common.typ": *

= 我怎样使用 git worktree <matklad-git-worktrees>

#note[原文：#link("https://matklad.github.io/2024/07/25/git-worktrees.html")[How I Use Git Worktrees]，2024 年 7 月 25 日发布。]

互联网上有许多文章讲 `git worktree` 命令的用法。据我所知，它们大多讲的是用 worktree 来替代或补充 git 分支：不必切换分支，只要切换目录。我最初也是这样使用 worktree 的，但没有坚持下来，就放弃了。不过最近，我渐渐喜欢上了 worktree，只是新的用法与分支不同。

== 什么时候一个分支就够了

如果你用 worktree 来替代分支，那很好，什么都不必改！但让我先解释一下，为什么那种工作流程不适合我。

使用分支的主要问题是，事情做到一半，很难切换上下文。你有自己的分支、自己的提交，工作树中有一堆改动，有些可能已经暂存，有些没有。你没法告诉 Git“把这些上下文全都存起来，以后再恢复”。Git 建议的解决办法是用 stash，但它很别扭，因为同时 stash 了好几样东西，又把 stash 应用到错误的分支上，太容易乱套了。

后来我意识到，暂存区和 stash 就是糟糕的功能，避开它们会轻松得多。从那以后，管理 Git 的状态就容易多了。我现在不管什么都直接提交，以后再处理。所以，需要在中途切换分支时，我基本上是这样做的：

```console
$ git add .
$ git commit -m.
$ git switch another-branch
```

要切换回来，就

```console
$ git switch -

# 撤销最后一次提交，但把它的改动保留在工作树中
$ git reset HEAD~
```

为了更顺手，我有一个 `ggc` 工具，它能一步完成“提交所有内容，随便写个提交信息”。

#aside[
提醒：Git 不是版本控制系统，Git 是用来构建版本控制系统的工具箱。务必要让自己能毫不费力地为常见的 git 操作添加脚本。
]

而且我并不总是 `reset HEAD~`：通常我就让 Git 日志中留着那个 `.`，继续写下去，等到对一部分改动满意了，再 amend 这个提交。

#aside[
提醒：#link("https://magit.vc")[Emacs] 和 #link("https://github.com/kahole/edamagit")[VS Code] 的 magit 非常出色，能让这类对提交的“手术”变得容易。特别是，#strong[instant fixup] 非常出色。即使你不使用 magit，也应当在自己的 Git 脚本中备有类似 instant fixup 的东西。
]

我就是这样切换分支的。那么，为什么还要用 worktree 呢？

== 每项并发的活动用一个 worktree

这有点难以描述，但是：

- 我有固定数目的 worktree（确切地说是 5 个），
- worktree 与分支大体上无关，
- 而是与我写代码时同时进行的几项活动相对应。

具体说来：

- #emph[main] worktree 是只读的，存放远程主分支的最近快照。我用它来把正在开发或评审的代码与主分支的版本作比较（包括“构建需要多久”“这个测试的行为是什么”之类的事，所以不只是比较源代码本身）。

- #emph[work] worktree 是我写大部分代码的地方。我经常一边写新代码，一边与旧代码作比较，但不能真正地并行处理两件不同的事。所以，`main` 和 `work` 是不同的 worktree，而 `work` 又不断地切换分支。

- #emph[review] worktree 用来检出要评审的代码。虽然我不能一边评审代码一边写代码，但总有一件事正在实现，另一件事正在评审，两者交替进行。

- 然后是 #emph[fuzz] 树，用来对正在开发的代码运行长时间的模糊测试任务。理想情况下，我开发功能的整个流程是这样的：

  ```console
  # 进入 `work` worktree
  $ cd ~/projects/tigerbeetle/work

  # 创建新的分支。由于我们用的是集中的仓库，
  # 而不是个人的 fork，我往往给自己的分支名
  # 加上前缀 `matklad/`
  $ git switch -c matklad/awesome-feature

  # 从比较干净的状态开始。
  # 实际上，我还有另一个脚本，用来从 main 远程分支
  # 新开一个分支，但这个 reset 作为近似已经足够好。
  $ git reset --hard origin/main

  # 对较复杂的功能，我从空的提交开始，
  # 在动手之前*先*写提交信息。
  # 这是整理思路的好办法，能比以每分钟 80 词的速度
  # 编码时撞上南墙更从容地发现死胡同。
  $ git commit --allow-empty

  # 拼命地写用完即弃的代码。
  $ code .

  # 到这时，我有了希望能用、
  # 但不好意思给任何人看的东西！
  # 所以这是启动模糊测试的好时机。

  # 首先，提交到目前为止的一切。
  # 记住，我有 `ggc` 可以一行完成：
  $ git add . && git commit -m.

  # 现在进入 `fuzz` worktree 并启动模糊测试。
  # 我通常在这里分屏。
  # 在左边，复制当前提交的散列值。
  # 在右边，切换到模糊测试的 worktree，
  # 切换到所复制的提交，并开始模糊测试：

  $ git add . && git commit -m.  |
  $ git rev-parse HEAD | ctrlc   | $ cd ../fuzz
  $                              | $ git switch -d $(ctrlv)
  $                              | $ ./zig/zig build fuzz
  $                              |

  # 模糊测试器在右边嗡嗡作响时，我在左边继续拼命地
  # 重构代码，并把写着一厢情愿的信息的空提交，
  # 以及信息为 `.` 的凌乱代码提交，
  # 锤打成像样的、干净的 git 历史

  $ code .
  $ magit-goes-brrrrr

  # 到这时，在 work 树中，我对代码和 Git 历史都满意了，
  # 所以，如果右边的模糊测试器也满意，
  # 就可以开 PR 了！

  $                              |
  $ git push --force-with-lease  | $ ./zig/zig build fuzz
  $ gh pr create --web           | # 仍然没有失败
  $                              |
  ```

  这也是并发的：模糊测试器在测试代码，而我可以继续改动“同一份”代码。注意，模糊测试的树必须处于分离头指针的状态（`git switch` 的 `-d` 标志），这很关键。一般说来，这样使用 worktree 时，`-d` 非常有用。#link("https://martinvonz.github.io/jj/latest/")[有人主张]，Git 分支与暂存区和 stash 一样，也是失败的功能，我也有同感，但还没有下定决心照办。

- 最后一棵树是 #emph[scratch]：做别的事情时，难免要处理一些杂事，就在这里做。例如，我正在 `work` 中开发 `matklad/my-feature`，在 `review` 中评审 `#6292`，评审时注意到一处不相关的小笔误，那就在 `scratch` worktree 中迅速准备好修正它的 PR：

  ```console
  $ cd ../scratch
  $ git switch -c matklad/quick-fix
  $ code . && git add . && git commit -m 'typo' && git push
  $ cd -
  ```

太长不看版：不妨不用 worktree 来替代分支，而用它来管理同时进行的多项任务。我的并发程度是：

- `main` 用来看未经改动的代码，
- `work` 用来看我的代码，
- `review` 用来看别人的代码，
- `fuzz` 用来让我的计算机看我的代码，
- `scratch` 用于其他一切！
