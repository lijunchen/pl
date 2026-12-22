#import "../common.typ": *

= 用于概率程序设计的嵌入式领域专用语言 <oleg-hansei>

#note[原文：#link("https://okmij.org/ftp/kakuritu/")[Embedded domain-specific languages for probabilistic programming]（页面标题 Probabilistic Programming），作者最后更新于 2019 年 12 月 30 日。]

- 引言
- #link("https://okmij.org/ftp/kakuritu/Hansei.html")[#strong[Hansei]]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）：嵌入式概率 DSL，支持离散分布、重要性采样和嵌套推断
- #link("https://okmij.org/ftp/kakuritu/Hakaru10/")[#strong[Hakaru10]]：嵌入式概率 DSL，支持离散分布和连续分布、MCMC（MH）采样（已收入本文集的《嵌入式概率领域专用语言 Hakaru10：离散分布与连续分布、MCMC（MH）采样》）
- 概率程序设计的轻量级实现存在的问题
- 混合条件分布的 Metropolis–Hastings 算法
- 用于统计机器学习的元程序设计
- #link("https://okmij.org/ftp/lift-reduce/lift-reduce.html#derivation")[提升推断：通过求值把循环正规化]（已收入本文集的《通过求值把循环体正规化》）

== 引言

泛泛地说，概率程序设计语言用来表达带有不同程度的不确定性的计算。这种不确定性或是来自输入数据不精确、知识不完备，或是所研究的领域本身固有的。更确切地说，概率程序设计语言的目标是表示#emph[概率模型]并把对它们的推理自动化。概率模型描述不确定的量——随机变量——以及它们之间的关系。一个典型的例子是草地模型，其中有三个随机变量，分别表示下雨、洒水器开着和草是湿的这三个事件。据估计，前两个事件的（先验）概率分别为 30% 和 50%。概率是非负实数，可以看作赋予非确定性选择的权重。下雨几乎肯定会把草打湿（概率为 90%）。洒水器也会把草打湿，概率为 80%。草湿还可能另有缘故。建模的人把这种未曾考虑到的事件发生的可能性定为 10%。这个模型常画成一张有向无环图（DAG）——所谓贝叶斯网络，或称信念网络——节点表示随机变量，边表示条件依赖关系。每个节点要么配有一个分布（比如 Bernoulli 分布，即掷一枚不均匀的硬币），要么配有一个从该节点的输入算出分布的函数（比如带噪声的析取 `nor`）。

我们想对模型做的推理，是求出其中某些随机变量的概率分布。例如，从这个模型可以算出，草湿的概率为 60.6%。这种推理叫作概率#emph[推断]。往往我们感兴趣的是，在已观察到某些随机变量取特定值这一条件下的分布。在我们的例子中，观察到草是湿的，想知道那天下过雨的可能性有多大。关于统计建模和推断的背景，请读者参阅 Pearl 的经典著作和 Getoor 与 Taskar 编的文集。

=== 参考文献

Judea Pearl. Probabilistic Reasoning in Intelligent Systems: Networks of Plausible Inference \
Morgan Kaufmann. Revised 2nd printing, 1998

Lise Getoor and Ben Taskar. Introduction to Statistical Relational Learning \
MIT Press, 2007.

== 概率程序设计的轻量级实现存在的问题

我们指出，Wingate 等人的概率程序设计轻量级实现技术有两个问题，另有一个有待研究的开放问题。几个简单的例子就能表明，常见的、理应保持语义的程序变换，竟会使程序的行为大变。我们简要介绍另一种技术，它的确经得起程序重构。还有一个问题：怎样才能真正地、形式化地确信 MCMC 的接受比算对了，尤其是在模型里既有条件化又有分支的情形下？

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/Hakaru10/PPS2016.pdf")[`PPS2016.pdf`]（141K） \
扩展摘要，发表于 2016 ACM SIGPLAN Workshop on Probabilistic Programming Semantics（PPS2016）的非正式论文集。2016 年 1 月 23 日。

David Wingate, Andreas Stuhlmueller and Noah D. Goodman: Lightweight Implementations of Probabilistic Programming Languages Via Transformational Compilation \
AISTATS 2011. Revision 3. February 8, 2014

== 混合条件分布的 Metropolis–Hastings 算法

模型中嵌有条件化操作——尤其是在条件分支里做条件化——给马尔可夫链蒙特卡洛（MCMC）推断出了个难题。流行的 Wingate 等人的算法及其许多变种都处理不了这类模型。这时怎样计算 MCMC 的接受比，一直是个开放问题。我们先说明为什么需要这样的模型，接着推导出接受比公式。相应的 MH 算法已在 Hakaru10 系统中实现，因而这个系统能处理条件分布的混合。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/Hakaru10/PPS2017.pdf")[`PPS2017.pdf`]（199K） \
扩展摘要，发表于 2017 ACM SIGPLAN Workshop on Probabilistic Programming Semantics（PPS2017）的非正式论文集。2017 年 1 月 17 日。

#link("https://okmij.org/ftp/kakuritu/Hakaru10/PPS2017-poster.pdf")[`PPS2017-poster.pdf`]（98K） \
PPS 2017 上的海报

== 用于统计机器学习的元程序设计

统计机器学习（ML）是机器学习的一个大分支，旨在从本来就不确定的数据中得出结论、进行学习。它“借助概率论和统计学的思想来处理不确定性，同时引入逻辑、数据库和程序设计语言的工具来表示结构”（Getoor、Taskar，2007）。

随着机器学习日益重要，开发机器学习应用时的可扩展性问题也越来越紧迫。如今，要把一项稍具规模的机器学习任务付诸应用，既得精通所建模的领域，又得精通概率推断方法以及这些方法在现代硬件上的高效实现。模型与高效的推断过程紧紧耦合在一起，难以改动，也就谈不上复用。模型一有大的变动，推断过程往往得从头写起。

概率程序设计把建模与推断分开，让两者可以分别编写、组合和复用。它有望使开发新的机器学习任务以及不断调整这些任务变得容易得多，同时让人对结果的准确性更有信心。美国国防高级研究计划局（DARPA）看到了这一前景，发起了一项范围很广的计划“用概率程序设计推进机器学习”（PPAML），从 2013 年 3 月开始，持续到 2017 年。

要发掘概率程序设计的潜力，须用上程序设计语言（PL）研究近年来取得的洞见，例如元程序设计中的超级编译。一个出人意料的难题是正确性。原来，一些著名而广为使用的库和系统，如 STAN，在某些问题上可能给出显然错误的结果（Hur 等人在 FSTTCS 2015 的论文中对此已有很好的说明）。

开发机器学习或概率领域专用语言的人对程序生成与变换明显越来越感兴趣，研究程序设计语言的人对机器学习应用也是如此。为了推动这股兴趣，我们提议举办一次以讨论为主的研讨会。会上要讨论那些尚未解决的难题，以及与 POPL 合办的“概率程序设计语义”系列研讨会上提出的问题，不过要谈得更深、更细。研讨会于 2018 年 5 月 22 至 25 日在日本神奈川县湘南国际村中心举行。

会上反复提到以下几个问题。

#strong[什么是正确性，又怎样衡量它？]

各个研究领域看法不一。在程序设计语言领域，我们说一个程序（例如推断算法的一个实现）正确，是说它满足其规格说明。建模和机器学习界说的正确，则是模型能恰当地表示数据，作出有用的预测。因此，只要有助于评价模型，建模的人就颇能容忍“有毛病的”实现（在某些情形下会出错）。讨论中每谈到一处，我们都得弄得明明白白，说的到底是哪一种正确性。

#strong[怎样表示复杂的数据？]

机器学习界需要表示复杂的数据（例如复杂的图），而许多概率程序设计语言只支持很简单的数据类型（极端的情形是只支持浮点数的汇集）。与此相关的问题是，怎样为这些复杂的数据类型找到合适的记法。

#strong[怎样组合推断算法，又怎样控制它们？]

一方面，我们希望像用库模块拼成程序那样，组合出推断过程，把模块当作黑箱，随意替换（只要它们支持同一接口）。另一方面，有些例子令人信服地说明，我们得知道推断算法的细节，才能“引导”它（例如，给它所用的分布“加权”）。

本次研讨会是与 Tiark Rompf、Jennifer Neville（美国普渡大学）以及 Yukiyoshi Kameyama（日本筑波大学）共同组织的。湘南系列研讨会由日本国立情报学研究所（NII）资助。

=== 参考文献

#link("http://shonan.nii.ac.jp/seminar/113/") \
研讨会的网页

#link("https://okmij.org/ftp/kakuritu/shonan-113-report.pdf")[`shonan-113-report.pdf`]（158K） \
最终报告
