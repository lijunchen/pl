#import "../common.typ": *

= 开源不会协调 <matklad-open-source-cant-coordinate>

#note[原文：#link("https://matklad.github.io/2025/05/20/open-source-cant-coordinate.html")[Open Source Can't Coordinate]，2025 年 5 月 20 日发布。]

今天早上我在淋浴时，思索着#link("https://matklad.github.io/2025/05/19/profiling-challenge-results.html")[昨天的问题]：我#emph[怀疑]自己的 Linux 剖析器 #link("https://github.com/KDAB/hotspot")[hotspot] 版本过时了，但我不能直接去 GitHub 下载新的版本，因为 hotspot 是 KDE 应用程序，而我使用 NixOS。而 NixOS 不是问题，它是解决办法。

Linux 桌面是由相互竞争的库、协议和标准搭成的摇摇欲坠的高塔，它始终处于某种埃舍尔式的永恒运动之中，既在起飞，同时又在坠落，而欣赏它的最好方式是拍一张照片，即时间中的冻结快照。

背后的力量在于，缺少一组用于编写桌面程序的、统一的基线 API。与 Windows 和 MacOS 不同，没有单个实体可以协调 API。

但那样的话，Linux 怎么可能存在？这与“绝不破坏用户空间”又怎样相符？我会让你琢磨这个问题，但首先让我讲一个故事，它来自我自认为是专家的领域。

== LSP 晚来总比不来好

过去十年中，我们编写软件的方式发生了巨大的转变：基线水平的“交互式静态分析”成了常态，转到定义处处可用。这里令人惊讶的事实是，这个转变晚了十年！

转变是由 Microsoft 发布其语言服务器协议（Language Server Protocol）的规格说明引起的。但协议本身没有多少价值。其实现#link("https://matklad.github.io/2023/10/12/lsp-could-have-been-better.html")[平平无奇]，它严格地劣于#link("https://htmlpreview.github.io/?https://github.com/dart-lang/sdk/blob/8e6a02d899ef62ef5b8405518b36340e609198e2/pkg/analysis_server/doc/api.html")[当时的最高水平]，而其#link("https://github.com/microsoft/language-server-protocol/pull/2027#issuecomment-2822857896")[治理糟糕透顶]。LSP 唯一了不起的地方，就是它存在！

十年前，如果你离 JetBrains 不太远，就会觉得这一点明显得刺眼：由于缺少广泛可用的基本 IDE 功能，大量的价值没有得到利用，而多进程的 IPC 架构就是该走的路（JetBrains 为 Rider 做了 IPC）。但 JetBrains 为什么没有做 LSP，也同样清楚：他们为什么要做呢？虽然从技术上说是正确的解决办法，但技术上正确并不能让你得到报酬。虽然可悲，但要捕获自己所产生的一部分价值，就需要一定程度的#link("https://en.wikipedia.org/wiki/Deadweight_loss")[无谓损失]，而你需要能够捕获价值，才能对事物作投资！所以，世界不得不等待 Microsoft 来填补空缺，那时他们决定把整个开发者生态系统当作投资来吞下。

开源软件有十年的机会来围绕 IDE 协议作协调，但这没有发生，因为开源软件不善于协调。

== 为什么有 Linux？

但那样的话，Linux 为什么存在，又是怎样存在的？我认为，部分原因是相当独特的治理结构，其中对 API 有集中的控制，并对公开接口有强烈的承诺。但更大的原因是 POSIX。我们之所以有 Linux、各种 BSD 和 XNU，是因为它们都提供同样的基线 API，而它是从外部定义的。协调问题预先得到了解决，剩下的只是填入实现。但没有人来协调 Linux 桌面。
