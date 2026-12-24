#import "../common.typ": *

= 开源不会协调 <matklad-open-source-cant-coordinate>

#note[原文：#link("https://matklad.github.io/2025/05/20/open-source-cant-coordinate.html")[Open Source Can't Coordinate]，2025 年 5 月 20 日发布。]

今天早上淋浴时，我在琢磨#link("https://matklad.github.io/2025/05/19/profiling-challenge-results.html")[昨天的问题]：我#emph[怀疑]自己的 Linux 剖析器 #link("https://github.com/KDAB/hotspot")[hotspot] 版本过时了，但又不能直接去 GitHub 下载新的版本，因为 hotspot 是 KDE 应用程序，而我用的是 NixOS。NixOS 倒不是问题，它是解决办法。

Linux 桌面是一座摇摇欲坠的高塔，由相互竞争的库、协议和标准搭成，永远处于某种埃舍尔式的运动之中，既在起飞，又在坠落。要欣赏它，最好的办法是拍一张照片，把它定格在某一刻。

根本的原因在于，编写桌面程序时，没有一组统一的基线 API。不像 Windows 和 MacOS，Linux 没有谁能来协调这套 API。

可是这样的话，Linux 怎么可能存在？这与“绝不破坏用户空间”又怎样相符？你可以先琢磨一下，不过，让我先讲一个故事，它来自一个我自认为是专家的领域。

== LSP 晚来总比不来好

过去十年中，我们编写软件的方式发生了巨大的转变：基本水平的“交互式静态分析”成了常态，处处都能转到定义。令人惊讶的是，这个转变晚了十年！

促成转变的，是 Microsoft 发布了语言服务器协议（Language Server Protocol）的规格说明。但协议本身没有多少价值。它的实现#link("https://matklad.github.io/2023/10/12/lsp-could-have-been-better.html")[平平无奇]，完全比不上#link("https://htmlpreview.github.io/?https://github.com/dart-lang/sdk/blob/8e6a02d899ef62ef5b8405518b36340e609198e2/pkg/analysis_server/doc/api.html")[当时的最高水平]，而它的#link("https://github.com/microsoft/language-server-protocol/pull/2027#issuecomment-2822857896")[治理糟糕透顶]。LSP 唯一了不起的地方，就是它存在！

十年前，只要你离 JetBrains 不太远，就会觉得这一点再明显不过：基本的 IDE 功能没有普及，白白浪费了大量的价值，而多进程的 IPC 架构就是该走的路（JetBrains 就为 Rider 做了 IPC）。但 JetBrains 为什么没有做 LSP，也同样清楚：他们凭什么要做呢？从技术上说，这固然是正确的解决办法，但技术上正确并不能给你带来收入。可悲的是，要从自己创造的价值中分得一部分，就免不了一定程度的#link("https://en.wikipedia.org/wiki/Deadweight_loss")[无谓损失]，而只有分得到价值，才有钱去投资！所以，世界只好等到 Microsoft 决定把整个开发者生态系统当作投资一口吞下，由它来填补这个空缺。

开源软件有十年的机会，可以围绕一种 IDE 协议协调起来，但这没有发生，因为开源软件不善于协调。

== 为什么有 Linux？

可是这样的话，为什么会有 Linux，它又是怎么来的？我认为，部分原因是它相当独特的治理结构：对 API 有集中的控制，对公开接口有坚定的承诺。但更大的原因是 POSIX。我们之所以有 Linux、各种 BSD 和 XNU，是因为它们都提供同一套基线 API，而这套 API 是从外部定义的。协调的问题事先已经解决，剩下的只是填入实现。但 Linux 桌面，没有人来协调。
