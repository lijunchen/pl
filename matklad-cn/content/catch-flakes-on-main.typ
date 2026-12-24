#import "../common.typ": *

= 在主分支上捕捉时好时坏的测试 <matklad-catch-flakes-on-main>

#note[原文：#link("https://matklad.github.io/2026/05/14/catch-flakes-on-main.html")[Catch Flakes On Main]，2026 年 5 月 14 日发布。]

今天是一个小小的#link("https://matklad.github.io/2025/12/06/mechanical-habits.html")[#emph[机械的习惯]]：

#quote(block: true)[
使用“不是火箭科学”法则/合并队列时，继续在主分支上多余地运行完整的测试集。维护一份容易访问的近期主分支失败的列表：它们就是需要根除的时好时坏的测试。
]

例子见 #display[#link("https://devhub.tigerbeetle.com")]上的“Flakes”链接

#pic(image("figures/catch-flakes-on-main-09dffa9e-cdae-48e2-a4ed-80278da53bb2.png", alt: ""))

时好时坏的测试是间歇性失败的测试，每运行一千次失败一次。这可能是由于真正的 bug（关于调度的假设#emph[大多]成立），也可能是由于底层基础设施的不稳定（例如，不能从 GitHub 下载发布版本，或在 Windows 上不能删除文件夹）。不论哪种情形，时好时坏的测试都会极大地消耗生产力：随着测试集的规模和复杂性增长，越来越多的 CI 运行会无端失败，即使每个单独的测试几乎总是通过。

时好时坏的测试很难对付：如果你在努力合入 PR，而 CI 由于明显的偶发失败而失败，只重新运行一次测试集的诱惑是巨大的，特别是如果对基础设施的稳定性本来就有某种隐约的不满。

而如果你有心消灭一些时好时坏的测试，你的 PR 就会偏偏全都变绿，故意气你！而要从其他人的 PR 着手，首先就需要把偶发失败与真正的失败分开。

这就是合并队列强大的原因：如果保证主分支上的每个提交都通过测试，那么按照定义，主分支上的每次失败都是偶发失败。把所有这样的失败收集到单个列表中，可以压缩时间，可以优先处理影响最大的不稳定来源，还可以揭示各次失败之间的相关性。
