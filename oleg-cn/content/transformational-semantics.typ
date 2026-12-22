#import "../common.typ": *

= 变换语义（TS）：把句法逐步变换为语义 <oleg-transformational-semantics>

#note[原文：#link("https://okmij.org/ftp/gengo/transformational-semantics/")[Transformational Semantics (TS): Gradually Transforming Syntax to Semantics]，作者最后更新于 2019 年 1 月 1 日。]

- 引言
- TS 的实现：语义计算器
- 变换方法中的非典型并列
- 在树库上运用变换语义（TS）

== 引言

变换语义（TS）把以量词提升（QR）和变换语法为代表的变换方法形式化，加以约束，使之严格：句子的意义（一个逻辑公式）是从句子一个适当抽象的（tecto）形式出发，经过一系列变换推导出来的。TS 推广了种种“基于单子”或“基于 continuation”的计算方法，把单子之类无关的细节抽象掉，同时克服了这些方法的僵硬和脆弱。与 QR 不同，TS 中的每一个变换都有严格而精确的定义，有类型，而且是确定性的。TS 有所约束，选择点又少（只在于按什么次序应用那些确定性的变换步骤），因此更容易推导出否定的预测，控制过度生成。

TS 起初用于分析量词歧义、辖域岛和约束、交叉（crossover）、话题化和逆向联结。

=== 参考文献

变换语义是对 #link("https://okmij.org/ftp/gengo/index.html#applicative")[Applicative 抽象范畴语法]（已收入本文集的《自然语言语义学》）作概念上的简化而得的成果。

#link("https://okmij.org/ftp/gengo/applicative-symantics/AACG1.pdf")[`AACG1.pdf`]（263K） \
Applicative Abstract Categorial Grammars in Full Swing \
New Frontiers in Artificial Intelligence: JSAI-isAI 2015 Workshops, Kanagawa, Japan, November 16-18, 2015, Revised Selected Papers \
Lecture Notes in Artificial Intelligence, v10091, pp. 66--78, 2017 \
#link("http://dx.doi.org/10.1007/978-3-319-50953-2_6")[doi:10.1007/978-3-319-50953-2_6] \
这篇论文的标题虽然提到 Applicative 抽象范畴语法，讲的其实是 TS。它是关于 TS 的第一篇论文。

#link("https://okmij.org/ftp/gengo/transformational-semantics/NewLandscapes-talk.pdf")[`NewLandscapes-talk.pdf`]（176K） \
Gradually Transforming Syntax to Semantics \
在专题讨论会“New Landscapes in Theoretical Computational Linguistics”上所作的报告。俄亥俄州立大学，2016 年 10 月 16 日。

== TS 的实现：语义计算器

TS 有精确的规定，所以它的变换可以由计算机机械地执行。目前的实现是一个嵌入 Haskell 的领域专用语言。它原本打算用作设计语义理论的辅助工具：交互地试验各种变换，观察它们的结果或失败。它也可以用“批处理模式”运行，全自动地推导出树库中句子的意义及其蕴涵。

TS 源于抽象范畴语法，所以理所当然地用 tagless-final 风格实现。

论文里通常把 TS 的变换写成扩展的自顶向下树转换器（extended top-down tree transducer）：也就是树重写规则，从根开始尝试对树枝作模式匹配。规则中的模式是深的：能匹配出现在当前树枝深处的节点。这种上下文相关的匹配和重写，实际上是自底向上实现的，从原来那棵树的叶子开始，逐步构造出变换后的树。

把经过 TS 变换的抽象形式项写成集合论的逻辑公式，要借助可扩展效应。一个显而易见的效应是生成新鲜的标识符，另一个是累积辅助公式。两个效应合起来，实现的就是所谓“let 插入”：给逻辑公式定义的关系起个名字——实际上实现了集合概括。

=== 版本

当前版本为 2018 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/transformational-semantics/Abstract.hs")[`Abstract.hs`]（11K） \
抽象形式——句子的一种 tecto 文法形式——的定义。这个文件还定义了从抽象形式到表层句法的变换。后来，抽象形式又扩展了量词、代词和各种并列连词。

#link("https://okmij.org/ftp/gengo/transformational-semantics/Syntax.hs")[`Syntax.hs`]（\<1K） \
表层句法的项语言

#link("https://okmij.org/ftp/gengo/transformational-semantics/Sem.hs")[`Sem.hs`]（4K） \
句法与语义的接口：（量词已提升的）抽象形式与逻辑公式之间的对应

#link("https://okmij.org/ftp/gengo/transformational-semantics/Logic.hs")[`Logic.hs`]（17K） \
表达意义的语言：一阶谓词逻辑。逻辑公式可以写成一阶定理证明器常用的 TPTP 格式

#link("https://okmij.org/ftp/gengo/transformational-semantics/Quan.hs")[`Quan.hs`]（15K） \
给抽象语言加上原位的和已提升的量词，并定义量词提升

#link("https://okmij.org/ftp/gengo/transformational-semantics/Pronoun.hs")[`Pronoun.hs`]（5K） \
给抽象语言加上代词，以及消解回指的变换

本项目用到了#link("https://okmij.org/ftp/Haskell/extensible/")[可扩展效应]（已收入本文集的《可扩展效应：单子变换器的替代方案》）

== 变换方法中的非典型并列

我们把 TS 用于右节点提升（RNR）、空缺（gapping）和其他非成分并列的情形。我们的分析直截了当地表达了这样一种直觉：并列的短语在某种意义上必须“平行”，结构要对得上。并列的材料不一定是成分——即便在“表层之下”也不一定是——我们也不假装它是。Kubota、Levine 和 Moot 提出了一个挑战（KLM 问题）：不用有方向的类型来分析 RNR 和空缺，同时又避免大量的过度生成。我们回应了这一挑战，由此把“并列删减”（coordination reduction）这个老想法形式化，并说明怎样让它也适用于广义量词。

=== 版本

当前版本为 2017 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/transformational-semantics/Coord.pdf")[`Coord.pdf`]（241K） \
Non-canonical Coordination in the Transformational Approach \
New Frontiers in Artificial Intelligence: JSAI-isAI 2016 Workshops, Kanagawa, Japan, November 14-16, 2016, Revised Selected Papers \
Lecture Notes in Computer Science, v10247, pp. 33--44, 2017 \
#link("http://dx.doi.org/10.1007/978-3-319-61572-1_3")[doi:10.1007/978-3-319-61572-1_3]

#link("https://okmij.org/ftp/gengo/transformational-semantics/Coord.hs")[`Coord.hs`]（17K） \
用 TS 编写的并列删减变换。代码包含论文中的全部例子。

== 在树库上运用变换语义（TS）

TS 很严格，因而便于由计算机机械地进行分析。我们报告这样一次机械的、全自动的应用：把 TS 用于 FraCAS 文本蕴涵问题的一个树库（广义量词部分）。TS 为输入句子推导出集合论逻辑公式作为它们的意义，再把这些公式交给一个自动的#emph[一阶]定理证明器，来判定蕴涵关系。我们这个方法的一个特点，是把量词歧义以及其他类似的歧义穷举出来。

总的来说，在涉及种种广义量词的推理上，TS 证明了自己与自然逻辑一样能干。如何机械地处理光杆复数，仍是悬而未决的问题。

=== 版本

当前版本为 2018 年 1 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/transformational-semantics/Fracas.pdf")[`Fracas.pdf`]（180K） \
Transformational Semantics on a Tree Bank \
New Frontiers in Artificial Intelligence. JSAI-isAI 2017. Lecture Notes in Computer Science, vol 10838, pp. 241-252. Springer. \
#link("https://doi.org/10.1007/978-3-319-93794-6_17")[doi:10.1007/978-3-319-93794-6_17]

#link("https://okmij.org/ftp/gengo/transformational-semantics/Fracas-talk.pdf")[`Fracas-talk.pdf`]（156K） \
在 LENLS 2017 上所作的报告，日本东京，2017 年 11 月 14 日

#link("https://okmij.org/ftp/gengo/transformational-semantics/PPL-poster.pdf")[`PPL-poster.pdf`]（66K） \
在程序与程序设计语言研讨会（PPL2018）上展示的海报，日本米子，2018 年 3 月 6 日。

#link("https://okmij.org/ftp/gengo/transformational-semantics/TreebankRun.hs")[`TreebankRun.hs`]（29K） \
FraCaS 应用的主函数：选出一个 FraCAS 问题，把其中的句子变换成逻辑公式，再交给定理证明器 E

#link("https://okmij.org/ftp/gengo/transformational-semantics/Treebank.hs")[`Treebank.hs`]（23K） \
这段代码读入按树库标注的句法分析树，把它们转换成写出抽象形式的 Haskell 代码。确切地说，它生成 Template Haskell 项，留待在 `TreebankRun.hs` 中作类型检查和变换

#link("https://okmij.org/ftp/gengo/Fracas.psd")[`Fracas.psd`]（89K） \
按 Penn 历史语料库体系标注的 FraCAS 语料（第一部分：量词），承蒙 Alastair Butler 慷慨提供

#link("https://okmij.org/ftp/gengo/transformational-semantics/SExpParser.hs")[`SExpParser.hs`]（4K） \
标注树库的语法分析器
