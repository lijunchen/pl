#import "../common.typ": *

= 高效地提交 pull request <matklad-effective-pull-requests>

#note[原文：#link("https://matklad.github.io/2018/05/03/effective-pull-requests.html")[Effective Pull Requests]，2018 年 5 月 3 日发布。]

最近我给 GitHub 上的各种项目提了很多 pull request。经过大量试错，我才定下一套 git 工作流，再也不会走到“算了，我直接 `rm -rf` 掉这个文件夹，重新 `git clone` 一份”这一步。本文就来记录这套工作流。简单地说，就是

- 不用 master 分支提 pull request；
- 用 master 分支跟踪上游仓库；
- 自动化。

注意，有一个叫 #link("https://hub.github.com/")[hub] 的工具可以自动处理这些问题。我自己没有用过，倒也没什么特别的理由；你完全应该去看一看！

== 避开 master 分支

提交 pull request 时，很自然的做法是：fork 上游仓库，把自己的 fork 用 `git clone` 克隆到本地，修改，`git commit -am`，再用 `git push` 推送到自己 fork 的 master 分支，然后发 PR。

起初它似乎还挺管用，但遇到以下两种情况就行不通了：

- 想提第二个 PR，却没有一个干净的分支可以作为工作的基础。

- 上游有了更新，你的 PR 不再能干净地合并，需要变基，却没有一个干净的分支可以变基过去。

#emph[提示 1：总是先为 PR 创建一个特性分支：]

```console
$ git clone git@github.com:matklad/cargo.git && cd cargo
$ git checkout -b long-and-descriptive-name-of-the-pr-branch
$ $EDITOR hack-hack-hack
```

不过这一步很容易忘，所以重要的是，在误把代码提交到 master 之后，要能把它挪到单独的分支上。把 `master` 重置到干净的状态也至关重要，否则几天后更新 fork 时，你会遇到一些令人摸不着头脑的合并冲突。

#emph[提示 2：弄混之后，别忘了重置 master：]

```console
$ git clone git@github.com:matklad/cargo.git && cd cargo
$ $EDITOR hack-hack-hack
$ git commit -am'A very important fix'
$ echo "urgh, should have done this on a separate branch"

$ git branch pr-branch
$ git reset --hard origin/master
$ git checkout pr-branch
```

#strong[更新：] 我得知 magit 有一个专门的工具来完成这种“创建分支并把 `master` 重置到干净状态”的流程，即 `git spinoff`。我的实现在#link("https://github.com/matklad/config/blob/514210829551054c982aec71c6d9b11ebae3f22f/xtool/src/git_spinoff.rs")[这里]。

== 与上游同步

如果经常参与某个项目，你会希望自己的 fork 与上游仓库保持同步。一种办法是把上游仓库添加为 git remote，并让本地的 master 分支跟踪上游的 master：

#emph[提示 3：跟踪远程仓库]

```console
$ git clone git@github.com:matklad/cargo.git && cd cargo
$ git remote add upstream git@github.com:rust-lang/cargo.git
$ git fetch upstream
$ git branch --set-upstream-to=upstream/master
```

这样设置之后，如果你的 pull request 因上游的变动而不能干净地合并，就很容易更新：

#strong[提示 4：更新 PR]

```console
$ git checkout master && git pull --rebase
$ git checkout pr-branch
$ git rebase master
```

#strong[更新：] 这也值得自动化，我的 #link("https://github.com/matklad/config/blob/514210829551054c982aec71c6d9b11ebae3f22f/xtool/src/git_refresh.rs")[`git refresh`] 在此。

== 自动化

要把仓库设置妥当，需要好几个步骤，每次都手工做就难免出错，引来莫名其妙的合并冲突。不妨定义一个 shell 函数替你做这件事！它可以是这样的：

```bash
# 调用 `gcf rust-lang/cargo` 会克隆 github.com/matklad/cargo，
# 并正确设置 upstream
function gcf() {
    local userrepo=$1
    local repo=`basename $userrepo`
    git clone git@github.com:matklad/$repo.git
    pushd $repo
    git remote add upstream git@github.com:$userrepo.git
    git fetch upstream
    git checkout master
    git branch --set-upstream-to=upstream/master
    git pull --rebase --force
    popd
}
```

== 附加项

#emph[附加项 1：另一个有用的函数用于评审 PR：]

```bash
# 像 `gpr 9262` 这样调用，会把
# GitHub 的 9262 号 pull request 检出到 `pr-9262` 分支
function gpr() {
    local pr=$1
    git fetch upstream pull/$pr/head:pr-$pr
    git checkout pr-$pr
}
```

#emph[附加项 2：] \
关于 Git 的学习资料很多。但其中不少要么是面面俱到的参考手册，要么只介绍寥寥几个最有用的 git 命令。我有一次偶然读到了《#link("https://jwiegley.github.io/git-from-the-bottom-up/")[Git from the bottom up]》，强烈推荐：这是一篇中等长度的文章，讲解了 Git 的内部机制。
