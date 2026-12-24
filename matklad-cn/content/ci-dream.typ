#import "../common.typ": *

= CI 之梦 <matklad-ci-dream>

#note[原文：#link("https://matklad.github.io/2023/12/24/ci-dream.html")[CI Dream]，2023 年 12 月 24 日发布。]

与其说这是连贯的文章，不如说是仿生人之梦（有独角兽的那种），但请容我放肆一回。至少它很短！

几年前，像 Travis CI 或 GitHub Actions 这样的东西，作为技术产品和作为生意来存在都很合理。在当年，维护一大批机器很难。所以，你可以把放牧它们的工作揽到自己身上，并给用户和客户提供一个 API 来运行测试。

但今天还是这样吗？我不精通云方面的东西，但我的印象是，今天机器可以作为商品来租用。云提供商给你一台按使用量付费的分布式计算机。

在这样的世界里，作为 SaaS 的 CI 感觉像是#link("https://lwn.net/Articles/336262/")[中间层错误]那一类的偶然复杂性。能让它更简单吗？能不能说，CI 只是用于分布式计算机的“程序”？于是，在你的项目仓库中，有一个 `./ci` 文件夹，装着这样的程序：一批 Docker 文件，或者 .yaml，或者不管什么“云的程序设计语言”。然后，你让（比如说）AWS 指向它，告诉它“运行这个，这是我的凭证”，就得到了整套 CI 基础设施，包括“不是火箭科学”法则、持续的模糊测试、发布，诸如此类。而且关键的是，可以有项目所需的任何特有逻辑：AWS 不在乎自己运行的是什么，一切都在你的掌控之下。

当然，这需要相当多的逻辑：与代码托管平台的 webhook 交互，通过 \@magic 评论（也许还有带 HTML GUI 的 web 服务器）提供的 UI，对存储的管理（以确保跨构建的缓存就在近处），对计算和幂等性的管理（以便在便宜的竞价实例上运行），也许还有上千个其他的 CI 问题。

但感觉这一切都可以想象成一个库（甚至是由相互竞争的项目构成的生态系统）？

如果我想要合并队列，为什么我的选择是这些？：

- GitHub 合并队列，它#link("https://matklad.github.io/2023/06/18/GitHub-merge-queue.html")[不好]。
- #link("https://mergify.com")[Mergify]，由于“这是一个产品”的气息太浓，我连试都不太愿意试。
- 自己托管 #link("https://github.com/bors-ng/bors-ng")[bors-ng]，把单独一台服务器当宠物来管理。

为什么我们所处的世界不是这样的？：

```console
$ cd ci
$ cargo add protection-agency
```

#strong[更新（2024-01-01）：]如果你喜欢本文，也请阅读 #display[#link("https://gregoryszorc.com/blog/2021/04/07/modern-ci-is-too-complex-and-misdirected/")]

虽然那篇文章对#link("https://open.spotify.com/track/7DklRKMUGf8D9anitG68kj")[菲利普·迪克]的引用要少得多，但在其他每个方面都更胜一筹。
