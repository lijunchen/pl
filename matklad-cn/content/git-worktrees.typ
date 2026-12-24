#import "../common.typ": *

= 我怎样使用 git worktree <matklad-git-worktrees>

#note[原文：#link("https://matklad.github.io/2024/07/25/git-worktrees.html")[How I Use Git Worktrees]，2024 年 7 月 25 日发布。]

互联网上有许多关于使用 `git worktree` 命令的文章。据我所知，其中大多数主要讲的是用 worktree 来替代或补充 git 分支。不必切换分支，只要切换目录。我最初也是这样使用 worktree 的，但没有坚持下来，就放弃了。但最近我渐渐喜欢上了 worktree，不过我的新用例与分支不同。

== 什么时候一个分支就够了

如果你用 worktree 来替代分支，那很好，不需要改变什么！但让我先解释为什么那种工作流程不适合我。

使用分支的主要问题是，在做某件事的中途很难切换上下文。你有自己的分支、自己的提交，工作树中有一堆改动，其中一些可能已经暂存，一些没有。你无法真正地告诉 Git“保存所有这些上下文，以后再恢复”。Git 在这里建议的解决办法是用 stash，但它很别扭，因为同时 stash 好几样东西，然后又把 stash 应用到错误的分支上，太容易迷失了。

当我意识到暂存区和 stash 就是糟糕的功能，避开它们生活会更轻松时，管理 Git 的状态就容易多了。我改为不管什么都直接提交，以后再处理。所以，当需要在事情的中途切换分支时，我基本上是这样做的：

```console
$ git add .
$ git commit -m.
$ git switch another-branch
```

而要切换回来，

```console
$ git switch -

# 撤销最后一次提交，但把它的改动保留在工作树中
$ git reset HEAD~
```

为了更流畅，我有一个 `ggc` 工具，它原子地完成“以平凡的信息提交所有内容”。

#aside[
提醒：Git 不是版本控制系统，Git 是用来构建版本控制系统的工具箱。务必要有低摩擦的方法，来为常见的 git 操作加入自己的脚本。
]

而且我并不总是 `reset HEAD~`：通常我只是在 Git 日志中带着 `.` 继续写下去，等到对一部分改动满意之后，再修补这个提交

#aside[
提醒：#link("https://magit.vc")[Emacs] 和 #link("https://github.com/kahole/edamagit")[VS Code] 的 magit 非常出色，使这类对提交的“手术”变得容易。特别是，#strong[instant fixup] 非常出色。即使你不使用 magit，也应当在自己的 Git 脚本中有等价于 instant fixup 的东西。
]

这就是我处理切换分支的方法。那么为什么还要 worktree 呢？

== 每项并发活动一个 worktree

有点难以描述，但是：

- 我有固定数目的 worktree（确切地说是 5 个）
- worktree 与分支大体上无关
- 而是对应于我编码期间的并发活动。

具体说来：

- #emph[main] worktree 是只读的，包含远程主分支的最近快照。我用这棵树来把当前正在开发和/或评审的代码与主分支的版本作比较（这包括“构建需要多久”“这个测试的行为是什么”之类的事，所以不只是实际的源代码）。

- #emph[work] worktree 是我写大部分代码的地方。我经常需要写新代码，同时把它与旧代码作比较，但不能真正地并行处理两件不同的事。所以，`main` 和 `work` 是不同的 worktree，而 `work` 又不断地切换分支。

- #emph[review] worktree 是我为代码评审签出代码的地方。虽然我不能同时评审代码和写代码，但总有一件我正在实现的事和一件我正在评审的事，而评审与实现并发地进行。

- 然后是 #emph[fuzz] 树，我在那里对正在积极开发的代码运行长时间的模糊测试任务。我理想化的整体功能开发流程是这样的：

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

  这又是并发的：模糊测试器测试“同样的”代码时，我可以继续在分支上工作。注意，关键在于模糊测试的树以分离头指针的状态运作（`git switch` 的 `-d` 标志）。一般说来，`-d` 对这种风格的 worktree 工作非常有帮助。我也赞同#link("https://martinvonz.github.io/jj/latest/")[这种论证]：与暂存区和 stash 一样，Git 分支也是失败的功能，但我个人还没有下定决心。

- 最后一棵树是 #emph[scratch]：这棵树用于在做别的事情时需要处理的任意杂事。例如，如果我在 `work` 中开发 `matklad/my-feature`，在 `review` 中评审 `#6292`，并且在评审时注意到一处不相关的小笔误，就会在 `scratch` worktree 中迅速准备好修正这处笔误的 PR：

  ```console
  $ cd ../scratch
  $ git switch -c matklad/quick-fix
  $ code . && git add . && git commit -m 'typo' && git push
  $ cd -
  ```

太长不看版：可以考虑不把 worktree 用作分支的替代，而用作管理任务并发的手段。我的并发程度是：

- `main` 用来看原始的代码，
- `work` 用来看我的代码，
- `review` 用来看别人的代码，
- `fuzz` 用来让我的计算机看我的代码，
- `scratch` 用于其他一切！
