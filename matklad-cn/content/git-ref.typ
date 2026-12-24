#import "../common.typ": *

= 谈 Git 的 ref <matklad-git-ref>

#note[原文：#link("https://matklad.github.io/2026/10/07/git-ref.html")[On Git Refs]，2026 年 10 月 7 日发布。]

我最近改进了自己关于 Git 的思维模型。考虑下面两条 git 命令：

```console
$ git fetch origin master
$ git switch -c my-feature origin/master
```

你明白为什么在一条命令中是 `origin master`，而在另一条中是 `origin/master` 吗？直到几周之前，我还不明白！

我以前的理解是，git 是按内容寻址的数据库。Git 存储提交，提交由其内容的散列值来标识，而提交的内容主要是：

- 代码库在给定时间点的状态的无记忆快照，
- 父提交（的散列值）的列表。

对我来说，这些 git 知识就足以理解 `git log` 的输出，并使我从任何搞砸了的 rebase 中脱身，而不必重新克隆仓库（在大约一半的职业生涯中，我#emph[确实]都在重新克隆仓库。这没有什么可羞耻的！学习 git 是有用的，但它不是刚起步时#emph[最]优先要学的东西）。

#divider

我现在明白，git 不仅自带只能追加的（“不可变的”）、按内容寻址的数据库，它还是乏味的可变键值存储。

Git 有一个可变的映射，其键是字符串，其值是按内容寻址的对象。键的格式按惯例就像文件系统路径，通常可以通过列出 `.git/refs` 目录来查看映射的状态：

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

使这个 `refs` 键值基础设施令人困惑的是：

- 它支撑着许多不同的、用户可见的 git 特性，但 ref 本身是实现细节。
- 它有点像有漏洞的抽象，在日常使用中，ref #emph[几乎]是不可见的。
- Git CLI 对 ref 使用简写记法和许多默认参数，这使得某个 CLI 参数是 ref 这件事并不显然。
- 而且，与往常一样，git 喜欢给同一样东西起好几个名字，又把同一个名字重用于不同的东西。

分支、标签和 git notes 全都只是 ref！

#divider

一旦把所有的 CLI 简写都展开，结构就显然得多。原来的命令

```console
$ git fetch origin master
```

就变成

```console
$ git fetch \
    https://github.com/matklad/matklad.github.io \
    refs/heads/master:refs/remotes/origin/master
```

`fetch` 的第一个参数（`https://...`）是远程仓库的位置。Git 会“拨打”那个地址，并通过网络把一些数据从那台计算机传输到本地。

第二个参数是由字符串键（ref）构成的 `source:target` 对。`source` 是远程仓库上的键，`target` 是本地的键的名字，而 fetch 整体上要求 git 从远程仓库读取值，并以不同的名字把它保存到本地。

为了避免总是输入仓库的 URL，git 给它们赋予符号名，其中 `origin` 是主要远程仓库的惯用名字：

```console
$ git fetch origin \
    refs/heads/master:refs/remotes/origin/master
```

`refs/heads/master` 是远程仓库上某个分支的完全展开的名字。也就是说，分支 `my-feature` 就是 #display[`refs/heads/my-feature`]这个 ref。它本来也可以是 #display[`refs/branch/my-feature`，]但它不是 :)

我不知道具体的简写规则，但一般说来，git 允许只拼出 ref 的后缀：

```console
$ git fetch origin \
    master:refs/remotes/origin/master
```

`refs/remotes/origin/master` 是用来存储结果的本地 ref 的名字。在本地使用与远程相同的名字，似乎很自然，但只有当只有单个远程仓库时，这才行得通。如果有两个上游仓库（例如你的 fork 和你从中 fork 的原仓库），它们的 ref 名字就会冲突。这就是为什么我们想把名为 `foo` 的远程仓库的 ref 放在命名空间 `refs/remotes/foo` 之下。而在简单的设置中，`origin` 只是#emph[那个]远程仓库的惯用名字。

同样，在本地#emph[直接]镜像远程的 ref 结构会更自然：

```
refs/ heads/my-branch -> refs/ remotes/origin/ heads/my-branch
```

但 git 去掉了多余的 heads 部分。而这种 `-heads`、`+remotes/$remote` 映射是内建的，这就把命令压缩为

```console
$ git fetch origin master
```

值得反思它#emph[为什么]以这种方式工作。Git 的模型是离线优先的。而且，它假设有#emph[显式的]同步点。git 不是在有网络连接时在后台与远程仓库同步，而是要求显式的 `fetch` 和 `push` 操作来通过线路传输字节。在这种范式中，对远端在我们上次与它对话那一刻的状态建模，是有用的。心智理论！

这#emph[但愿]能消除对 git 的本地分支与远程分支概念的困惑。考虑 `main` 分支。它在名为 `origin` 的远程仓库上以 `refs/heads/main` 的形式存在。当把本地仓库与 `origin` 同步时，就得到 #display[`refs/remotes/origin/main`，]即你目前对 `origin` 上 `main` 的状态的最佳了解。

然后，还有本地的 `refs/heads/main`。它通常一开始与 #display[`refs/remotes/origin/main`]指向同一个提交。但当你创建提交时，`refs/heads/main` 会前进，而 #display[`refs/remotes/origin/main`]保持不变。

当你试图把本地的提交推送到 origin 时，如果 `origin` 上的 `main` 分支在此期间前进了，就会得到冲突。在这种情形，git 会自动更新 #display[`refs/remotes/origin/main`]（因为它只是远程状态的本地镜像），但接下来要由你来更新 `refs/heads/main`，并再次推送。

重温完整的例子：

```console
$ git fetch origin master
$ git switch -c my-feature origin/master
```

第一条命令在 `.git/config` 中查找 `origin` 远程仓库的 URL，并向那台机器发出网络请求。结果，本地的 `refs/remotes/origin/master` 更新为与远程的 `refs/heads/master` 相同的提交（该提交及其祖先因此传输到本地）。

第二条命令创建 `refs/heads/my-feature` 这个 ref（即分支），其起点是 `refs/remotes/origin/master`。它是有漏洞的抽象的一个例子。

那里的第二个参数是 ref（的简写），所以可以这样做

```
$ git switch -c my-feature \
    refs/remotes/origin/master
```

但是，虽然第一个参数#emph[创建]了 ref，它本身却不是 ref。换句话说，如果试图把它也展开

```
$ git switch -c refs/heads/my-feature \
    refs/remotes/origin/master
```

就会得到

```
refs/heads/refs/heads/my-feature
```

就是这些！我相当确信这不是特别有用，但也许很有意思！
