#import "../common.typ": *

= 细化的环境分类器：用可变单元生成类型安全、作用域安全的代码 <oleg-refined-classif>

#note[原文：#link("https://okmij.org/ftp/meta-programming/calculi.html#refined-classif")[Refined Environment Classifiers: Type- and Scope-Safe Code Generation with Mutable Cells]，摘自作者最后更新于 2026 年 3 月 2 日的网页。]

另一个更能揭示实质的标题：#emph[自由变量的区域内存管理]。

生成高性能代码，在循环体和函数体内施行常见的优化，都要移动或存储开代码，留待以后使用，而到时候所处的绑定环境往往已经不同了。变量有的是机会落得无人绑定，或者意外地被捕获。一个由来已久的难题是，怎样静态地保证尽管如此，生成的代码仍然依其构造就是良类型的，#emph[作用域也是正确的]：我们所操纵和存储的代码片段里的一切自由变量，最终都得由原本就该绑定它们的绑定子来绑定。

我们给出一个用可变状态生成代码的演算，第一次做到了无须任何特设的限制，就能保证类型安全和卫生。这个演算酷似基于区域的内存管理，证明却简单了几个数量级。它对自由变量采用了抽象程度恰到好处的表示：同自然演绎中的假设一样，自由变量免去了类型环境或编号约定强加的那些语法上的繁文缛节。

虽说这个演算是为了形式化而设计的，有意做得极其简陋，到头来却很容易实现，用它写实际程序也不太麻烦。

本文是与 Yukiyoshi Kameyama 和 Yuto Sudo 的合作成果。

== 参考文献

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/master.pdf")[`master.pdf`]（139K） \
论文发表于 Springer 的 LNCS 第 10017 卷，即第 14 届亚洲程序设计语言与系统研讨会（APLAS 2016）论文集。2016 年 11 月 21–23 日，越南河内。 \
#link("http://doi.org/10.1007/978-3-319-47958-3_15")[doi:10.1007/978-3-319-47958-3_15]

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/APLAS-talk.pdf")[`APLAS-talk.pdf`]（86K） \
2016 年 11 月 22 日在越南河内举行的 APLAS 2016 上所作报告的带注解幻灯片

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/metaNJ.ml")[`metaNJ.ml`]（14K） \
在 OCaml 中嵌入 `<NJ>` 演算，附有许多例子
