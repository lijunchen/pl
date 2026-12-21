#import "../common.typ": *

= 多项式事件语义：一种无变量的事件语义 <oleg-poly-event>

#note[原文：#link("https://okmij.org/ftp/gengo/poly-event/")[Polynomial Event Semantics: A variable-free event semantics]，作者最后更新于 2025 年 1 月 1 日。]

多项式事件语义是新 Davidson 事件语义的一种无变量的方言，最初是为了给（量词的）辖域问题找出一种新的处理办法。后来又把它扩展到否定、否定量化、系词小句、（带量词的）关系从句和回指。

- #link("https://okmij.org/ftp/gengo/poly-event/#polyevent")[妥善处理量词的非 Montague 方法]
- #link("https://okmij.org/ftp/gengo/poly-event/#Negation")[否定]
- #link("https://okmij.org/ftp/gengo/poly-event/#polyfra")[用多项式事件语义处理量化名词短语的文本蕴涵]
- #link("https://okmij.org/ftp/gengo/poly-event/#polyrel")[事件与关系从句]
- #link("https://okmij.org/ftp/gengo/poly-event/#anaphora")[走向事件语义中的回指约束理论]

== 走向事件语义中的回指约束理论

辖域和（回指）约束是事件语义的两个难题。前一个问题倒还有人尝试解决，后一个似乎连试都没人试过。本文在多项式事件语义的背景下作了一番尝试，报告这项仍在进行中的工作。

多项式事件语义是新 Davidson 事件语义的一种无变量的方言，最初是为了给（量词的）辖域问题找出一种新的处理办法。扩展到关系从句时，它不得不面对语迹，而语迹就是回指的一种形式。本文把为语迹提出的机制推广到（名词性）代词上。碰巧，同一机制也适用于话语指称对象。回指约束竟呈现出一种奇特的对称性。不定名词短语和无约束代词之间的密切相似之处也显露出来。

=== 版本

当前版本为 2024 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/poly-event/TowardsAnaphora.pdf")[`TowardsAnaphora.pdf`]（259K） \
LENLS 2023: Logic and Engineering of Natural Language Semantics. Lecture Notes in Computer Science, vol 14569, 2024, pp. 55-67. Springer \
#link("http://doi.org/10.1007/978-3-031-60878-0_4")[doi:10.1007/978-3-031-60878-0_4]

#link("https://okmij.org/ftp/gengo/poly-event/TowardsAnaphora-talk.pdf")[`TowardsAnaphora-talk.pdf`]（248K） \
2023 年 11 月 19 日在大阪大学举行的 LENLS 20 上所作报告的幻灯片。

== 妥善处理量词的非 Montague 方法

我们给事件语义作了一个简单的扩展，它很自然地支持以组合的方式处理量化。我们的分析既不需要量词提升或其他句法移位，也不需要类型提升。指称严格按组合的方式，从词项起自底向上算出，量词则就地分析。我们解释了全称量化、存在量化和计数量化，以及相关的分配式并列，连同伴随而来的量词歧义现象。底下用的机制比 lambda 演算简单得多，是有着直截了当的集合论解释的关系代数。

在我们的方法里，量词歧义的根源在于，存在量化和计数量化各有两种可能的分析。不过，只有在出现另一个非存在量化时，它们固有的歧义才显现出来。

=== 版本

当前版本为 2019 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/poly-event/PolyEvent.pdf")[`PolyEvent.pdf`]（289K） \
论文发表于 New Frontiers in Artificial Intelligence. JSAI-isAI 2018. Lecture Notes in Computer Science, 2019, vol 11717, pp 313-324. Springer. \
#link("http://doi.org/10.1007/978-3-030-31605-1_23")[doi:10.1007/978-3-030-31605-1_23]

#link("https://okmij.org/ftp/gengo/poly-event/PolyEvent-talk.pdf")[`PolyEvent-talk.pdf`]（208K） \
2018 年 11 月 13 日在日本神奈川举行的 LENLS 2018 上所作的报告。

#link("https://okmij.org/ftp/gengo/poly-event/poly.ml")[`poly.ml`]（18K） \
用 OCaml 实现的模型构造，可用来运行报告和论文中的所有例子。

== 否定

多项式事件语义给新 Davidson 语义以一种解释，在这种解释下，棘手的事件量化问题根本就不会出现。指称严格按组合的方式，从词项起自底向上构造，量词则就地分析。事件语义的种种好处，特别是在蕴涵方面的好处，全都保留了下来。先前的工作只处理了涉及全称量化、存在量化和计数量化的肯定极性短语。

现在我们把多项式事件语义推广到带有否定和否定量化的句子，连同副词量化以及伴随而来的种种歧义。分析仍然是组合的，不必假定有什么并不存在的实体或事件。

=== 版本

当前版本为 2021 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/poly-event/PolyNeg.pdf")[`PolyNeg.pdf`]（259K） \
论文发表于 JSAI-isAI 2020: New Frontiers in Artificial Intelligence. Lecture Notes in Computer Science, vol 12758, 2021, pp 82-95. Springer. \
#link("http://doi.org/10.1007/978-3-030-79942-7_6")[doi:10.1007/978-3-030-79942-7_6]

#link("https://okmij.org/ftp/gengo/poly-event/PolyNeg-talk.pdf")[`PolyNeg-talk.pdf`]（178K） \
2020 年 11 月 16 日在 LENLS 2020 上所作的线上报告。

#link("https://okmij.org/ftp/gengo/poly-event/poly.ml")[`poly.ml`]（18K） \
用 OCaml 实现的模型构造，可用来运行报告和论文中的所有例子。

== 用多项式事件语义处理量化名词短语的文本蕴涵

FraCaS 文本蕴涵语料库已成为检验语义理论，特别是量化理论（FraCaS 第 1 节）的标准基准。这里我们用它来检验多项式事件语义。这是把量化与新 Davidson 事件语义结合起来，同时保持组合性和对量词的就地分析的最新办法。FraCaS 的几道题看上去简直是为多项式事件语义量身定做的，但也有难题：形形色色的广义量词（包括“许多”“大多数”和“很少”）、系词、存在和关系从句。本文就来对付这些难题。

与 Haruki Watanabe 的合作研究。

=== 版本

当前版本为 2022 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/poly-event/PolyFra.pdf")[`PolyFra.pdf`]（269K） \
论文发表于 JSAI-isAI 2021: New Frontiers in Artificial Intelligence. Lecture Notes in Computer Science, vol 13856, 2023, pp 198-211. Springer. \
#link("http://doi.org/10.1007/978-3-031-36190-6_14")[doi:10.1007/978-3-031-36190-6_14]

#link("https://okmij.org/ftp/gengo/poly-event/PolyFra-talk.pdf")[`PolyFra-talk.pdf`]（205K） \
2021 年 11 月 13 日在 LENLS 18 上所作的线上报告。

== 事件与关系从句

我们继续发展多项式事件语义（新 Davidson 事件语义的一种方言），拿 FraCaS 文本蕴涵语料库作磨刀石。这一回我们来对付各种各样的、往往很复杂的关系从句。

过去在事件语义中几乎没有人分析过关系从句。简单的情形固然直截了当，一旦从句中有量化、并列或否定，困难就来了。本文就处理这类复杂情形，着眼于蕴涵。

与 Haruki Watanabe 的合作研究。

=== 版本

当前版本为 2023 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/poly-event/PolyRel.pdf")[`PolyRel.pdf`]（238K） \
LENLS 2022: Logic and Engineering of Natural Language Semantics. Lecture Notes in Computer Science, vol 14213, 2023, pp 18–30. Springer \
#link("http://doi.org/10.1007/978-3-031-43977-3_2")[doi:10.1007/978-3-031-43977-3_2]

#link("https://okmij.org/ftp/gengo/poly-event/PolyRel-talk.pdf")[`PolyRel-talk.pdf`]（197K） \
2022 年 11 月 21 日在东京大学举行的 LENLS 19 上所作的报告。
