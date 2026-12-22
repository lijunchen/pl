#import "../common.typ": *

= 嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断 <oleg-hansei-lib>

#note[原文：#link("https://okmij.org/ftp/kakuritu/Hansei.html")[Embedded probabilistic domain-specific language HANSEI (discrete distributions, importance sampling, nested inference)]，作者最后更新于 2016 年 3 月 1 日。]

- 引言
- HANSEI 的实现
- 嵌入式概率程序设计
- 用广义协程做单语言概率程序设计
- 用一等存储和一等 continuation 做概率程序设计
- 入门例子与回归测试
- 例子：彩球
- 例子：血型
- 例子：隐马尔可夫模型（HMM）
- 例子：带噪声的 `OR`
- 现实的例子：古典音乐中的动机发展
- 现实的例子：多目标跟踪
- 现实的例子：有序表
- 用于会话含义的有限理性心智理论
- 相关的记忆化与惰性排列
- #link("https://okmij.org/ftp/kakuritu/logic-programming.html")[把 HANSEI 用作声明式逻辑程序设计语言]（已收入本文集）
- #link("https://okmij.org/ftp/kakuritu/logic-programming.html#many")[最长匹配、承诺选择与嵌套推断]（已收入本文集的《把 HANSEI 用作声明式逻辑程序设计语言》）
- #link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[纯函数式的惰性非确定性程序设计]（已收入本文集的《Haskell 等语言中的单子》）

== 引言

HANSEI 是用于概率程序设计的嵌入式领域专用语言：可以用它编写可能无限的离散分布模型，并做精确推断、重要性采样以及对推断的推断。

HANSEI 是一个普通的 OCaml 库，概率分布就用普通的 OCaml 程序表示。借助定界 continuation，我们可以把非确定性程序具体化为惰性搜索树，然后遍历、探索这棵树，或者从中采样。这样一来，推断过程与模型就像协程那样互相调用。多亏了定界控制，确定性的表达式看上去与普通的 OCaml 表达式一模一样，求值时也就按普通表达式求值，没有任何额外开销。

推断过程和概率模型都是普通的 OCaml 函数。两者都可以由库的用户定义和扩展，也都可以出现在对方的代码里。如果模型里调用了推断过程，再对这个模型做推断，我们就能用分布来参数化分布，推断过程也能衡量自身的准确度。一个应用是为这样的智能体建模：它们对彼此有限的推理能力进行推理。

这是与单中杰（Chung-chieh Shan）合作的成果。

=== 参考文献

#link("https://okmij.org/ftp/continuations/shift-v-fork.html#introduction")[Probabilistic modeling in a general-purpose programming language]（已收入本文集的《POSIX C 与 OCaml 中的概率程序设计：shift 与 fork》） \
那个网页还说明了用定界 continuation 表示非确定性计算和随机计算的好处。

#link("https://okmij.org/ftp/kakuritu/nips2008.pdf")[`nips2008.pdf`]（266K） \
NIPS2008 研讨会“Probabilistic Programming: Universal Languages, Systems and Applications”上的海报摘要

== 嵌入式概率程序设计

［论文摘要］ \
要以较小的开销实现领域专用语言（DSL），有两种通用的技术：对象程序的#emph[finally-tagless] 嵌入，以及副作用的#emph[直接风格]表示。我们用这两种技术构建一个用于概率程序设计的 DSL，用来表达可数的概率模型，并在模型上做精确推断和重要性采样。我们的语言作为普通的 OCaml 库嵌入，用普通的 OCaml 程序表示概率分布。我们用定界 continuation 把概率程序具体化为惰性搜索树，推断算法可以遍历这棵树，却不给模型的确定性部分带来任何解释开销。于是，我们借助现有的 OCaml 实现，取得了有竞争力的性能，用起来也方便。推断算法本身也很容易嵌入概率程序中。

这篇论文特别展示了怎样一步步地把 finally-tagless 嵌入细化为概率 DSL 的#emph[非常浅]的嵌入。也就是说，概率函数嵌入为宿主语言的函数，对它们的调用嵌入为宿主语言的函数调用，随机整数可以用宿主语言的加法运算相加。这种做法让我们得以利用宿主语言现有的基础设施，同时减少记法上和解释上的开销。

这是与单中杰（Chung-chieh Shan）合作的成果。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/dsl-paper.pdf")[`dsl-paper.pdf`]（189K） \
收入 IFIP 领域专用语言工作会议论文集，Walid Taha 编。LNCS 5658，Springer，2009，第 360–384 页。

#link("https://okmij.org/ftp/continuations/index.html#reify-search")[Delimited control and breadth-first, depth-first, and iterative deepening search]（已收入本文集的《Continuation 与定界控制》） \
另一个示例，只不过用的是 Haskell 而不是 OCaml，也不涉及概率

== 用广义协程做单语言概率程序设计

［论文摘要］ \
概率程序设计语言和建模工具包是构建、复用随机模型和推断过程的两种模块化途径。我们兼取两者之长，在#emph[同一种]通用语言中把模型和推断都表达为广义协程。我们利用这门语言现有的设施，如丰富的库、优化编译器和类型，开发出简洁、声明式而又贴近现实的模型，在精确推断和近似推断上都有不逊于人的性能。特别是，相当多的模型可以借助记忆化来表达。由于模型的确定性部分全速运行，定制的推断过程很容易加进来，推断过程也能对自身进行推理而没有解释开销。在这个框架下，我们提出一种新的、通用的带前瞻的重要性采样算法。

这是与单中杰（Chung-chieh Shan）合作的成果。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/embedpp.pdf")[`embedpp.pdf`]（125K） \
收入第 25 届人工智能中的不确定性会议（UAI）论文集，2009 年。

== 用一等存储和一等 continuation 做概率程序设计

［概要］ \
在科学和工程的许多领域，概率推断都是处理不确定性的常用办法。我们遵循声明式的做法，把#emph[概率模型]和#emph[推断算法]表达为各自独立、可以复用的模块，以 OCaml 库的形式构建了一门#emph[概率程序设计语言]，并把它用于几个问题。我们以飞机跟踪为例介绍这门嵌入式领域专用语言，着重讲怎样用#emph[一等存储]和一等 continuation 来加快推断（靠#emph[局部惰性]和#emph[全速的确定性计算]），并表达更多的模型（靠#emph[随机记忆化]和#emph[嵌套推断]）。

这是与单中杰（Chung-chieh Shan）合作的成果。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/ML2010.pdf")[`ML2010.pdf`]（60K） \
扩展摘要，发表于 2010 ACM SIGPLAN Workshop on ML 的非正式论文集。

== HANSEI 的实现

HANSEI 语言浅嵌入 OCaml，因而就是一个普通的 OCaml 库。代码如下。

=== 版本

当前版本为 2009 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/ptypes.mli")[`ptypes.mli`]（\<1K） \
库的类型声明

#link("https://okmij.org/ftp/kakuritu/probM.mli")[`probM.mli`]（4K） \
库的接口：HANSEI 的“语法”

#link("https://okmij.org/ftp/kakuritu/probM.ml")[`probM.ml`]（18K） \
库核心部分的实现：`dist` 函数、证据断言、具体化与反射、按需调用求值、共享与记忆化、嵌套作用域中的具体化与记忆化

#link("https://okmij.org/ftp/kakuritu/inference.mli")[`inference.mli`]（3K） \
#link("https://okmij.org/ftp/kakuritu/inference.ml")[`inference.ml`]（13K） \
精确推断过程和近似推断过程：它们探索把概率程序具体化后得到的惰性搜索树

#link("https://okmij.org/ftp/kakuritu/pMap.ml")[`pMap.ml`]（7K） \
#link("https://okmij.org/ftp/kakuritu/pMap.mli")[`pMap.mli`]（5K） \
依赖项：PMap——多态映射，作者 Xavier Leroy、Nicolas Cannasse 和 Markus Mottl。原代码中添加了函数 `insert_with`

依赖项：#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[Delimited continuations in OCaml]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）

#link("https://okmij.org/ftp/kakuritu/Makefile")[`Makefile`]（3K） \
怎样编译这个库，怎样运行测试和例子

== 入门例子与回归测试

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/paper_examples.ml")[`paper_examples.ml`]（4K） \
草地模型：一个简单的贝叶斯网络。初尝嵌套推断

#link("https://okmij.org/ftp/kakuritu/exactInfM.ml")[`exactInfM.ml`]（11K） \
精确推断、变量消去，与 IBAL 的比较

#link("https://okmij.org/ftp/kakuritu/samplingM.ml")[`samplingM.ml`]（16K） \
带前瞻的重要性采样：一种新的、通用的近似推断算法；与拒绝采样的对比

#link("https://okmij.org/ftp/kakuritu/slazy.ml")[`slazy.ml`]（27K） \
惰性求值（或者说按需拉取证据）与共享。概率上下文无关文法。随机函数的记忆化

#link("https://okmij.org/ftp/kakuritu/nested.ml")[`nested.ml`]（16K） \
嵌套推断以及嵌套的按需调用概率计算的许多例子和回归测试

== 例子：彩球

这是一个很漂亮的例子：模型中对象的数目不定，各个对象的“真实”身份又观察不到。这个例子是种群大小估计的简化版。它在 HANSEI 中的实现说明了为什么要把随机函数记忆化。最早介绍这个例子的是 Milch 等人写的关于 BLOG 的一章，见其中的例 1.1：

#quote(block: true)[
  一只瓮里装有数目不详的球——不妨说，这个数目是按 Poisson 分布或均匀分布选定的。每只球是蓝色和绿色的可能性相同。我们从瓮里抽若干次球，每次看一看球的颜色，就把球放回去。两个颜色相同的球我们分辨不出；而且，观察到的颜色还有 0.2 的概率是错的。瓮里有多少只球？有没有哪只球被抽到过两次？
]

=== 参考文献

Brian Milch, Bhaskara Marthi, Stuart Russell, David Sontag, Daniel L. Ong, Andrey Kolobov. BLOG: Probabilistic Models with Unknown Objects. \
In: Lise Getoor and Ben Taskar, eds. Introduction to Statistical Relational Learning. MIT Press, 2007 -- pp. 373--398 \
#link("http://people.csail.mit.edu/milch/papers/blog-chapter.pdf")

#link("https://okmij.org/ftp/kakuritu/blip/colored_balls.ml")[`colored_balls.ml`]（5K） \
模型的实现和几个推断的例子。譬如，已知我们抽了十次球，看起来都是蓝色的，求瓮里球的数目的后验分布。我们的结果似乎与 BLOG 的结果吻合得非常好。

== 例子：血型

这个例子出自 Manfred Jaeger 为概率逻辑语言和系统编的基准测试：“一个简单的遗传模型，描述血型在家谱中的遗传。输入域由家谱组成，其中有个体以及父亲、母亲关系。参考模型来自 Balios。”隐变量是从母亲和父亲那里继承来的染色体上有没有基因 A 和 B。观察变量是血型，它是基因型的随机函数。典型的查询是求某个人的血型分布，条件可能是某些祖先的基因型已知。

=== 参考文献

Manfred Jaeger: Comparative Study of Probabilistic Logic Languages and Systems. \
#link("http://www.cs.aau.dk/~jaeger/plsystems/models.html")

#link("https://okmij.org/ftp/kakuritu/bloodtype/bloodtype.ml")[`bloodtype.ml`]（9K） \
模型和几个推断例子的代码，注释详尽

== 例子：隐马尔可夫模型（HMM）

一个简单的 HMM 模型，只有一个 8 状态的隐变量。我们的实现演示了怎样在 OCaml 顶层的交互会话中考察推断的时间复杂度，以及怎样引入变量消去来改写模型，使推断指数级地加快。

=== 参考文献

Manfred Jaeger: Comparative Study of Probabilistic Logic Languages and Systems. \
#link("http://www.cs.aau.dk/~jaeger/plsystems/models.html")

#link("https://okmij.org/ftp/kakuritu/HMM/hmm.ml")[`hmm.ml`]（11K） \
模型的代码，注释详尽，并记录了时间复杂度的考察和优化过程

== 例子：带噪声的 `OR`

这是 Manfred Jaeger 基准测试中的另一个问题：“一个非常基本的模型，用带噪声的或（noisy-or）函数组合几个起因输入。输入结构是有向无环图，图上一个随机的一元属性从根节点往下传播。参考模型来自 Primula。”

我们写的模型与图的结构无关。典型的查询是问某个节点上属性的值（的分布）。因此，我们把属性的传播反过来表达：不是规定一个节点的属性怎样传给它的后代，而是描述一个节点怎样从它的祖先那里得到属性。这个过程在 OCaml 里写起来毫不费事：一个递归函数，给定一个非根节点，找出它的祖先，再用带噪声的或把祖先的属性组合起来。我们还很容易给这个函数加上对已有证据的断言，以支持条件查询。

图中虽然没有有向环，无向环却很多。往回追溯时，同一个节点可能碰到好几次，而每次这个节点的随机属性必须取同一个值。所以我们得用记忆化。

=== 参考文献

Manfred Jaeger: Comparative Study of Probabilistic Logic Languages and Systems. \
#link("http://www.cs.aau.dk/~jaeger/plsystems/models.html")

#link("https://okmij.org/ftp/kakuritu/noisy-or/noisy_or.ml")[`noisy_or.ml`]（8K） \
这个模型几种变体的代码，注释详尽。总的来说，我们的精确推断能扩展到这个基准测试中有 19 个节点的大规模版本。

== 现实的例子：古典音乐中的动机发展

这个模型是 Avi Pfeffer 设计的，据说复杂程度贴近现实。它展示了 IBAL 先进得令人赞叹的重要性采样。模型把古典音乐中旋律动机的变化描述为移调、倒影、删除和插入几种操作的组合。操作的个数和次序都是随机的，移调对每个音符的效果也是随机的。给定两个动机（音符序列），我们想确定一个动机由另一个发展而来的可能性有多大。

搜索空间非常大，证据的概率又非常低，精确推断和拒绝采样都毫无希望。IBAL 靠一套非常巧妙、非常全面的模型代码分析才处理得了这个模型。HANSEI 嵌入在 OCaml 中，只是个普通的 OCaml 库，拿不到整个程序的代码。结果表明，把具体化和惰性求值结合起来，我们也能处理这个模型，准确度与 IBAL 大致相当。

=== 参考文献

Avi Pfeffer: A General Importance Sampling Algorithm for Probabilistic Programs. \
Harvard University Technical Report TR-12-07, 2007. Dagstuhl Seminar 07161. \
#link("ftp://ftp.deas.harvard.edu/techreports/tr-12-07.pdf")

#link("https://okmij.org/ftp/kakuritu/music1a.ml")[`music1a.ml`]（6K） \
热身：在随机的位置把音符序列分成两段，对两段各施加一个随机选定的操作（删除、不变，或者按不同的音程移调）。关键在于，这个简化的模型不会递归地细分和变换序列，因此状态空间小得连精确推断都做得了。惰性求值是必不可少的。

#link("https://okmij.org/ftp/kakuritu/music2.ml")[`music2.ml`]（16K） \
带递归细分的完整模型。状态空间非常大，证据的概率非常低，在 10^(-7) 量级。只有重要性采样可行。

== 现实的例子：多目标跟踪

Milch 等人关于 BLOG 的那一章的例 1.3 简要描述了用雷达跟踪多架飞机的问题。David Poole 贴出了这个例子一个简单版本的完整 AILog2 代码。去掉其中过度的简化，我们得到下面的模型。

用雷达在一块 10×10 的屏幕上观察空间中的一片平坦区域。有若干架飞机飞过这片区域。每一时间步，飞机的状态（位置和速度）是它在上一时间步的状态的随机函数。雷达以一定的概率探测到飞机，在屏幕上显示一个光点。雷达的分辨率有限，几架飞机可能产生同一个光点。还可能有若干次虚警，每次产生一个光点。我们在几个时刻观察屏幕，记下光点。问题是估计飞机的架数。我们可能还想辨认出每架飞机的航迹。更一般的模型还允许每一时间步都有飞机消失、有新飞机出现。

我们发现，惰性地采样飞机的状态和虚警的位置至关重要。如果探测到的飞机的 x 坐标与观察到的任何光点的 x 坐标都对不上，我们就立即报告矛盾（这个可能世界与证据矛盾），不必再算这架飞机的 y 坐标，更不必算其他飞机和虚警的位置。由于惰性，把模型扩展到三维只会让计算时间增加 50%（而不是在 10×10×10 的网格上增加到十倍）。

另一项必不可少的技术是序贯蒙特卡洛。我们在每一时间步计算所有飞机状态的完整分布，可以用精确推断，也可以用我们的重要性采样。对没有噪声的理想情形，两种我们都做了，结果吻合得很好，即使只用了 1500 个样本。每一时间步计算系统状态的工作量大致相同，所以想跟踪系统的演化多久都行。随着噪声减小，采样结果似乎收敛于“真实情况”（这可以精确地推断出来）。对简单的情形，计算结果与手算结果相符。

代码文件的末尾给出了一般情形的结果：三个光点水平移动。随着时间推移，观察到的证据越来越倾向于有三架飞机。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/blip/blip.ml")[`blip.ml`]（30K） \
成功地表达了这个模型并做了推断。我们系统地、几乎是机械地运用惰性，抵住了“优化”的诱惑。

Brian Milch, Bhaskara Marthi, Stuart Russell, David Sontag, Daniel L. Ong, Andrey Kolobov. BLOG: Probabilistic Models with Unknown Objects. \
In: Lise Getoor and Ben Taskar, eds. Introduction to Statistical Relational Learning. MIT Press, 2007 -- pp. 373--398 \
#link("http://people.csail.mit.edu/milch/papers/blog-chapter.pdf")

David Poole: the AILog2 web page \
#link("http://www.cs.ubc.ca/spider/poole/aibook/code/ailog/ailog2.html") \
这个网页指向飞机光点例子的完整 AILog2 代码。那份代码简化了问题：首先，它把飞机的运动限制在一个平面内；其次，它假定对雷达屏幕的观察不完整：屏幕上可能还有别的光点。后一个假定简化过度了。我们的模型采用 Milch 等人 BLOG 一章例 1.3 所给的观察过程。可惜那份 BLOG 代码没有给出各个先验分布；我们选了自认为合理的先验，尽可能参考 AILog 模型。

#link("https://okmij.org/ftp/kakuritu/blip/blip_ailog.ml")[`blip_ailog.ml`]（9K） \
#link("https://okmij.org/ftp/kakuritu/blip/blip_naive.ml")[`blip_naive.ml`]（13K） \
AILog 代码的重新实现，以及对完整模型的一次朴素的、最终失败的尝试。

== 现实的例子：有序表

这个问题看上去也许平凡得称不上现实。它有意思的地方在于搜索空间大得惊人。问题是 Georges Harik 提出的：

#quote(block: true)[
  从区间 `0..M-1` 内整数的均匀分布中独立地抽取 `N` 个随机样本。这个样本序列有序的概率是多少？
]

从理论上说，`M` 很大（因而不大可能有重复）时，抽到的样本有序的概率是 `1/N!`。任务是在自己喜欢的概率系统中估计这个概率，取 `M` 为一百万，`N` 至少为 10。取这些参数时，搜索空间的大小是 `10^60`。显然，精确推断和拒绝采样连考虑都不必考虑。

Harik 的问题非常适合做基准测试：解释起来简单，建模也容易，预期的结果又是已知的。可是，要得到任何有用的估计都相当困难，尤其是不对推断算法做大量精细调整的话。

下面是用 HANSEI 解这个问题的结果，用的是 HANSEI 库中的重要性采样过程。模型中的数表示成比特的惰性表，这一点事实证明至关重要。运行时间以秒计，机器是 EeePC 701（633 MHz CPU）。

```
M = 2^20, N = 10
 1000 samples  runtime 8 secs   estimated prob is 1.69e-07
 2000 samples  runtime 16 secs  estimated prob is 1.83e-07
 4000 samples  runtime 32 secs  estimated prob is 1.83e-07
 8000 samples  runtime 64 secs  estimated prob is 2.23e-07

    1/10! is 2.76e-07

M = 2^20, N = 20
 24000 samples  runtime 468 secs  estimated prob is 3.64e-20

   1/20! is 4.11e-19
```

收敛得有点慢。需要强调的是，我们用的是#emph[通用的]重要性采样过程，它对数和数的大小次序一无所知，也没有针对手头的问题做过调整。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/sorted.ml")[`sorted.ml`]（9K） \
用 HANSEI 表达的模型的源代码。代码大部分是各种测试。完整的有序问题放在文件快结尾的地方处理。OCaml 注释里给出了几次运行的结果。

== 用于会话含义的有限理性心智理论

［报告摘要］ \
对语用推理的博弈论解释和关联论解释，往往按语句的句法复杂度或处理负担对其施以惩罚，以此实现 Grice 的方式准则。在正在进行的工作中，我们提议把这种惩罚解释为有限理性心智理论中的#emph[误解风险]。这一解释的核心是概率推断的一种可执行表示：概率模型和推断算法表达为同一种语言中相互作用的程序。这样做的好处是，听话人靠解释语句来决定做什么，说话人也可以用同一套认知机制来决定说什么：预测自己可能说出的语句会被听话人怎样解释或误解。

这是与单中杰（Chung-chieh Shan）合作的成果。

=== 参考文献

Chung-chieh Shan. The abstract of the Invited talk at Texas Linguistics Society XII. November 13-15 2009. \
#link("http://uts.cc.utexas.edu/~tls/tls2009/abstracts/invited_shan.pdf")

#link("https://okmij.org/ftp/kakuritu/incite.ml")[`incite.ml`]（17K） \
模型的代码，以及用它做的几个实验

== 相关的记忆化与惰性排列

排列的采样、随机的双射函数、相关随机变量的序列、全不相同（all-different）约束——这些都与同一个问题有关。一个问题有这么多名字，想必很重要，它的高效解法想必也很重要。我们通过一系列简单的例子来讲解这个高效解法，着重讲相关的随机记忆化，然后讨论它与排序的联系，以及在斑马谜题、排列排序等各种谜题上的应用。

于是，我们的目标是构建 `N` 个取值范围相同、两两不同的随机变量组成的序列：从这个序列抽出的一个样本不应有重复。如果每个变量的值是 `0` 到 `N-1` 的整数，问题就成了构建一个随机的双射#emph[函数] `[0..N-1] -> [0..N-1]`。定义一个本身是函数的随机关系需要小心：下面这个朴素的 `[0,1] -> [0,1]` 随机关系 `f1` 就不是函数，Hansei 为元组 `(f1 0, f1 1, f1 0, f1 1)` 算出的概率表把这一点看得清清楚楚。（下面的 OCaml 会话记录中，OCaml 顶层的回应是缩进的。）

```ocaml
open ProbM;;
let uniformly_list lst = List.nth lst (uniform (List.length lst));;
    val uniformly_list : 'a list -> 'a = <fun>

exact_reify (fun () ->
  let f1 = function
    | 0 -> uniformly_list [0;1]
    | 1 -> uniformly_list [0;1]
  in
  (f1 0, f1 1, f1 0, f1 1))
    - : (int * int * int * int) Ptypes.pV =
    [(0.0625, Ptypes.V (1, 1, 1, 1)); (0.0625, Ptypes.V (1, 1, 1, 0));
     (0.0625, Ptypes.V (1, 1, 0, 1)); (0.0625, Ptypes.V (1, 1, 0, 0));
     (0.0625, Ptypes.V (1, 0, 1, 1)); (0.0625, Ptypes.V (1, 0, 1, 0));
     (0.0625, Ptypes.V (1, 0, 0, 1)); (0.0625, Ptypes.V (1, 0, 0, 0));
     (0.0625, Ptypes.V (0, 1, 1, 1)); (0.0625, Ptypes.V (0, 1, 1, 0));
     (0.0625, Ptypes.V (0, 1, 0, 1)); (0.0625, Ptypes.V (0, 1, 0, 0));
     (0.0625, Ptypes.V (0, 0, 1, 1)); (0.0625, Ptypes.V (0, 0, 1, 0));
     (0.0625, Ptypes.V (0, 0, 0, 1)); (0.0625, Ptypes.V (0, 0, 0, 0))]
```

这段记录先导入 Hansei 库，定义一个从表中均匀采样的过程。接着算出的概率表清楚地表明，对 `f1 0` 反复求值可能得到不同的结果：`f1` 不是函数。我们必须用 Hansei 的 `memo` 设施来定义#emph[随机函数]，例如 `f2`：

```ocaml
exact_reify (fun () ->
 let f2 = memo (function
   | 0 -> uniformly_list [0;1]
   | 1 -> uniformly_list [0;1])
 in
 (f2 0, f2 1, f2 0, f2 1));;

    - : (int * int * int * int) Ptypes.pV =
    [(0.25, Ptypes.V (1, 1, 1, 1)); (0.25, Ptypes.V (1, 0, 1, 0));
     (0.25, Ptypes.V (0, 1, 0, 1)); (0.25, Ptypes.V (0, 0, 0, 0))]
```

`f2 0` 的值是非确定的：在一个可能世界中可以是 `0`，在另一个中可以是 `1`。不过，`f2 0` 的值一旦选定，就不再改变。所以 `f2` 是函数：把 `f2` 反复作用于同一个实参，得到的值相同。然而随机函数 `f2` 不是单射的：有些可能世界（上表中的第一个和最后一个）里，`f2 0` 和 `f2 1` 的值相同。

要把 `f2` 变成单射函数，最简单的办法是：在哪个世界里它不是单射，就拒绝那个世界。我们定义 `f3`，断言把它作用于不同的实参必定得到不同的值：

```ocaml
exact_reify (fun () ->
 let f2 = memo (function
   | 0 -> uniformly_list [0;1]
   | 1 -> uniformly_list [0;1])
 in
 let f3 x =
   if f2 0 == f2 1 then fail ();
   f2 x
 in
 (f3 0, f3 1, f3 0, f3 1));;

   - : (int * int * int * int) Ptypes.pV =
   [(0.25, Ptypes.V (1, 0, 1, 0)); (0.25, Ptypes.V (0, 1, 0, 1))]
```

我们得到的 `f3` 是随机的，是函数（作用于相同的实参得到相同的值），并且是单射的（作用于不同的实参得到不同的值）。可惜它不高效。结果概率表中的权重之和是 `0.5` 而不是 1，暴露出一半的选择空间都浪费了。我们希望不做那些事后会后悔的选择。我们应当只生成“对的”世界。

单射且满射的函数 `[0..N-1] -> [0..N-1]` 就是序列 `[0..N-1]` 的一个排列。因此，只需算出这个序列的所有排列，再从中采样（用已经定义好的 `uniformly_list`）。`N=2` 时只有两个排列，于是得到 `f4`（这里 `letlazy` 是 `memo` 专门用于 thunk 的版本）：

```ocaml
exact_reify (fun () ->
 let perms = letlazy (fun () -> uniformly_list [ [0;1]; [1;0] ]) in
 let f4 = List.nth (perms ())
 in
 (f4 0, f4 1, f4 0, f4 1));;

  - : (int * int * int * int) Ptypes.pV =
  [(0.5, Ptypes.V (1, 0, 1, 0)); (0.5, Ptypes.V (0, 1, 0, 1))]
```

函数 `f4` 是随机的，是函数，是单射的，而且定义时没有浪费任何选择。可我们仍不满意。对一般的 `N`，为了从序列 `[0..N-1]` 的所有排列中采样，就得把它们全部生成出来。`f4` 第一次作用于任何实参 `x` 时，都要从 `N!` 个选择中采样。（以后再应用 `f4` 时，用的是已经做出的选择。）如果 `f4 x` 的值与这个世界上进一步的约束不相容，我们要拒绝的就不只是导致 `f4 x` 的那个选择，还有导致所有其他实参 `y` 上的 `f4 y` 的 `(N-1)!` 个选择。我们会浪费大量的选择空间。

按需计算排列可以减少这种浪费。我们引入函数 `lazy_permutation : 'a list -> (unit -> 'a) list`，它把值的表 `lst` 映射为随机变量的表。这些变量是#emph[相关的]。对第一个随机变量采样，得到从 `lst` 中均匀选取的一个值；对第二个变量采样，得到 `lst` 中与第一个变量所选的值不同的一个元素，依此类推。对所有随机变量采样，就得到 `lst` 的一个排列。关键在于，如果拒绝了某个随机变量的样本，后面的随机变量就都不再采样：排列只算到需要的程度。如果把 `lazy_permutation` 的结果当作表，按顺序处理，就能省下相当多的选择。下面的源代码表明，`lazy_permutation` 的确是从所有排列中#emph[均匀地]采样。代码定义了惰性的随机单射函数 `f5`，确定 `f5 0` 只需 `N` 个选择，确定 `f5 1` 需 N\*(N-1) 个选择，依此类推。

`lazy_permutation` 的代码依靠函数 `uniformly_uncons : 'a list -> 'a * 'a list`，它从表中均匀地选出一个元素，返回这个元素和表的其余部分。因此，这段代码也印证了 Dylan Thurston 和单中杰的一个敏锐的观察：排序算法对应于排列算法。为了进一步说明这种关系，代码还实现了一个基于插入排序的惰性排列函数，它把元素一个一个非确定地插入初始为空的表中。结果它比基于选择排序的排列要慢。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/lazy_permutations.mli")[`lazy_permutations.mli`]（2K） \
#link("https://okmij.org/ftp/kakuritu/lazy_permutations.ml")[`lazy_permutations.ml`]（12K） \
完整的源代码和测试

#link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[Purely Functional Lazy Non-deterministic Programming]（已收入本文集的《Haskell 等语言中的单子》） \
所引的论文描述了惰性排列的另一种实现，它对应于插入排序而不是选择排序。这种做法需要定义一种尾部非确定的表数据结构。它更一般，因为它还能表示长度随机的表。另一方面，这里基于选择排序的做法用的是 OCaml 的普通表，而且更快。

#link("https://okmij.org/ftp/kakuritu/logic-programming.html#zebra")[用全不相同的随机变量序列解斑马谜题]（已收入本文集的《把 HANSEI 用作声明式逻辑程序设计语言》）
