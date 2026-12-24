#import "../common.typ": *

= 谈 Git 的 ref <matklad-git-ref>

#note[原文：#link("https://matklad.github.io/2026/10/07/git-ref.html")[On Git Refs]，2026 年 10 月 7 日发布。]

我最近对 Git 有了更好的理解。看下面两条 git 命令：

```console
$ git fetch origin master
$ git switch -c my-feature origin/master
```

你明白为什么一条命令中是 `origin master`，另一条中却是 `origin/master` 吗？直到几周之前，我还不明白！

我以前的理解是，git 是按内容寻址的数据库。Git 存储提交，提交由其内容的散列值来标识，而提交的内容主要是：

- 代码库在某个时间点的状态快照，不带任何历史，
- 父提交（的散列值）的列表。

这些 git 知识，对我来说就足够了：能看懂 `git log` 的输出，搞砸了 rebase 也能脱身，而不必重新克隆仓库（在大约一半的职业生涯中，我#emph[确实]都在重新克隆仓库。这没有什么可羞耻的！学习 git 是有用的，但刚起步时，它并不是#emph[最]优先要学的东西）。

#divider

我现在明白，git 不仅自带一个只能追加的（“不可变的”）、按内容寻址的数据库，还是一个乏味的可变键值存储。

Git 有一个可变的映射，键是字符串，值是按内容寻址的对象。键的格式按惯例像文件系统路径，通常列出 `.git/refs` 目录，就能查看这个映射的状态：

```console
$ eza -T .git/refs
.git/refs
├── heads
│   ├── make
│   ├── master
│   ├── my-feature
│   └── pbd-adt
├── origin
├── remotes
│   └── origin
│       ├── context-switches
│       ├── gh-pages
│       ├── HEAD
│       ├── make
│       └── master
└── tags

$ cat .git/refs/heads/master
b59148228e52f7c615ead7fdd4e91001994ad50f

$ git show-ref refs/heads/master
b59148228e52f7c615ead7fdd4e91001994ad50f refs/heads/master
```

这个 `refs` 键值基础设施之所以令人困惑，是因为：

- 它支撑着许多不同的、用户可见的 git 功能，但 ref 本身是实现细节。
- 它是一种有点漏的抽象，在日常使用中，ref #emph[几乎]看不见。
- Git CLI 对 ref 使用简写，又有许多默认参数，所以看不出某个 CLI 参数其实是 ref。
- 而且，git 照例喜欢给同一样东西起好几个名字，又用同一个名字来称呼不同的东西。

分支、标签和 git notes 全都只是 ref！

#divider

一旦把所有的 CLI 简写都展开，结构就清楚多了。原来的命令

```console
$ git fetch origin master
```

就变成

```console
$ git fetch \
    https://github.com/matklad/matklad.github.io \
    refs/heads/master:refs/remotes/origin/master
```

`fetch` 的第一个参数（`https://...`）是远程仓库的位置。Git 会“拨打”那个地址，通过网络把一些数据从那台计算机传到本地。

第二个参数是一对字符串键（ref），形式是 `source:target`。`source` 是远程仓库上的键，`target` 是本地的键名。整个 fetch 就是要求 git 从远程仓库读取一个值，换个名字保存到本地。

为了免得总是输入仓库的 URL，git 给它们起了符号名，主要的远程仓库按惯例叫 `origin`：

```console
$ git fetch origin \
    refs/heads/master:refs/remotes/origin/master
```

`refs/heads/master` 是远程仓库上某个分支完全展开后的名字。也就是说，分支 `my-feature` 就是 #display[`refs/heads/my-feature`]这个 ref。它本来也可以是 #display[`refs/branch/my-feature`，]但它不是 :)

我不知道简写的具体规则，但一般说来，git 允许只写出 ref 的后缀：

```console
$ git fetch origin \
    master:refs/remotes/origin/master
```

`refs/remotes/origin/master` 是本地 ref 的名字，用来存放结果。本地直接用与远程相同的名字，似乎很自然，但只有一个远程仓库时，这才行得通。如果有两个上游仓库（例如你的 fork 和它的原仓库），它们的 ref 名字就会冲突。所以，要把名为 `foo` 的远程仓库的 ref 放在命名空间 `refs/remotes/foo` 之下。而在简单的设置中，`origin` 就是#emph[那个]唯一的远程仓库的惯用名字。

同样，在本地#emph[直接]照搬远程的 ref 结构会更自然：

```
refs/ heads/my-branch -> refs/ remotes/origin/ heads/my-branch
```

但 git 去掉了多余的 heads 部分。这种 `-heads`、`+remotes/$remote` 的映射是内建的，所以命令可以压缩为

```console
$ git fetch origin master
```

值得想一想，它#emph[为什么]这样工作。Git 的模型是离线优先的。而且，它假设有#emph[显式的]同步点。它不会一有网络就在后台与远程仓库同步，而是要求用显式的 `fetch` 和 `push` 操作来通过网络传输数据。在这种范式中，记下上次与对方联系时对方的状态，是有用的。这就是心智理论！

这样一来，git 的本地分支与远程分支，#emph[但愿]就不再令人困惑了。以 `main` 分支为例。它在名为 `origin` 的远程仓库上是 `refs/heads/main`。把本地仓库与 `origin` 同步，就得到 #display[`refs/remotes/origin/main`，]它代表你目前所知的 `origin` 上 `main` 的最新状态。

此外，还有本地的 `refs/heads/main`。它通常一开始与 #display[`refs/remotes/origin/main`]指向同一个提交。但你创建提交时，`refs/heads/main` 会前进，而 #display[`refs/remotes/origin/main`]保持不变。

如果你把本地的提交推送到 origin，而 `origin` 上的 `main` 分支在此期间前进了，就会发生冲突。这时，git 会自动更新 #display[`refs/remotes/origin/main`]（因为它只是远程状态的本地镜像），但接下来要由你来更新 `refs/heads/main`，并再次推送。

再来看完整的例子：

```console
$ git fetch origin master
$ git switch -c my-feature origin/master
```

第一条命令在 `.git/config` 中查找 `origin` 远程仓库的 URL，向那台机器发出网络请求。结果，本地的 `refs/remotes/origin/master` 更新为与远程的 `refs/heads/master` 相同的提交（该提交及其祖先也就传到了本地）。

第二条命令创建 `refs/heads/my-feature` 这个 ref（即分支），其起点是 `refs/remotes/origin/master`。它就是抽象泄漏的一个例子。

其中的第二个参数是 ref（的简写），所以可以这样写

```
$ git switch -c my-feature \
    refs/remotes/origin/master
```

但是，第一个参数虽然#emph[创建]了 ref，本身却不是 ref。换句话说，如果把它也展开

```
$ git switch -c refs/heads/my-feature \
    refs/remotes/origin/master
```

就会得到

```
refs/heads/refs/heads/my-feature
```

就是这些！我相当确信这没有多大用处，但也许很有意思！
