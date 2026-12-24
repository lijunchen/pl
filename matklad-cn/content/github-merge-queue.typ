#import "../common.typ": *

= GitHub 合并队列 <matklad-github-merge-queue>

#note[原文：#link("https://matklad.github.io/2023/06/18/GitHub-merge-queue.html")[GitHub Merge Queue]，2023 年 6 月 18 日发布。]

关于 #link("https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue")[GitHub 合并队列]的简短笔记，未经编辑。

太长不看版：#link("https://bors.tech") 的体验明显更好，虽然它吃亏在是第三方集成。

具体的不满有：

#emph[复杂]。这是一种模糊的感觉，但合并队列就像是贩卖复杂性的人做出来的：许多设置不清不楚，文档又多又绕。要为构建工程争取额外的预算，这很有利；要真正做好构建工程，这就不利了。

#emph[只能用 GUI 配置]。Bors 用仓库中的 bors.toml 来设置，合并队列则要在 Web GUI 上点来点去。为了与其他维护者分享配置，我只能把页面缩小，再截图。

#emph[不清楚有哪些检查]。合并队列的目的是执行软件工程的“不是火箭科学”法则，即确保主分支中的代码满足某些质量上的不变式（所有测试都通过）。可是，你根本没法知道合并队列究竟执行了哪些检查。启用合并队列之后，往往会发现，它其实什么都合并，完全没有任何检查。

#emph[双倍延迟]。对推进很快的项目来说，合并队列最大的好处之一是#emph[异步]。提交 PR 之后，可以马上评审，安排好合并，#emph[不必]等待 CI 完成。这一点非常重要：需要人花的精力减少了一半。没有队列时，每个 PR 都得看两次：一次评审，另一次等绿色对勾出现之后点击合并。有了队列，只需要评审，绿色对勾会异步地到来。可是用 GitHub 合并队列时，在得到绿色对勾之前，其实没法把 PR 加入队列。结果，精力还是要花两份，而且 PR 还要把同样的 CI 检查跑两遍（没错，合并队列和 PR 可以设置各自的检查。不，这不是好主意，这是徒增复杂，白白忙活）。

#emph[不能委托]。使用 bors 时，可以用 `bors delegate+` 把某一个 pull request 的合并委托给它的作者。这有助于提高贡献者的参与度，也让“改掉小问题之后就 LGTM”有了正式的做法（这又减少了人与人之间往返的次数）。

你还是应当使用 GitHub 合并队列，而不是 bors-ng，因为它现在是第一方的功能。尽管如此，弄清楚事情#emph[应当]是什么样子仍然很重要，这样以后才有机会改进现状。
