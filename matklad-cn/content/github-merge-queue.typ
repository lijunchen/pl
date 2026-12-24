#import "../common.typ": *

= GitHub 合并队列 <matklad-github-merge-queue>

#note[原文：#link("https://matklad.github.io/2023/06/18/GitHub-merge-queue.html")[GitHub Merge Queue]，2023 年 6 月 18 日发布。]

关于 #link("https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue")[GitHub 合并队列]的简短的、未经编辑的笔记。

太长不看版：#link("https://bors.tech") 的体验明显更好，虽然它吃亏在是第三方集成。

具体的不满：

#emph[复杂性]。这是一种模糊的感觉，但合并队列给人的感觉像是由贩卖复杂性的人构建的：有许多不清楚的设置，还有卷帙浩繁、错综复杂的文档。这有利于为构建工程争取额外的预算，却不利于真正的构建工程。

#emph[只能用 GUI 配置]。Bors 用仓库中的 bors.toml 来设置，合并队列则要在 Web GUI 上点来点去。为了与其他维护者分享配置，我只能把页面缩小之后截图。

#emph[不清楚有哪些检查]。合并队列的目的是执行软件工程的“不是火箭科学”法则，即确保主分支中的代码满足某些质量不变式（所有测试都通过）。但不可能弄清楚合并队列究竟强制执行了什么。典型的情形是，启用合并队列之后，你会发现它其实什么都合并，完全没有任何检查。

#emph[双倍延迟]。对高速推进的项目来说，合并队列的最大好处之一是它的#emph[异步性]。提交 PR 之后，可以作评审并安排合并 PR，#emph[不必]等待 CI 完成。这一点非常重要：它把所需的人的注意力减少到二分之一。没有队列时，需要看 PR 两次：一次作评审，另一次在出现绿色对勾之后点击合并。有了队列，只需要评审，绿色对勾会异步地到来。只不过，使用 GitHub 合并队列时，在得到绿色对勾之前，其实不能把 PR 加入队列。实际上，这仍然需要 2 倍的注意力，而且 PR 还要把同样的 CI 检查运行两遍（没错，合并队列和 PR 可以有各自的检查。不，这不是好主意，这是复杂性和无谓的忙碌）。

#emph[缺少委托]。使用 bors 时，可以用 `bors delegate+` 把单个特定 pull request 的合并委托给它的作者。这有助于提高贡献者的参与度，并把“改掉小问题之后就 LGTM”这种批准正式化（这又减少了人与人之间往返的次数）。

你仍然应当使用 GitHub 合并队列，而不是 bors-ng，因为它现在是第一方的功能。尽管如此，理解事情#emph[应当]怎样工作仍然很重要，这样才能在以后某个时候改进现状。
