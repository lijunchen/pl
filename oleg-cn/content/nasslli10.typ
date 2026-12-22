#import "../common.typ": *

= Lambda：句法与语义的终极接口 <oleg-nasslli10>

#note[原文：#link("https://okmij.org/ftp/gengo/NASSLLI10/")[Lambda: the ultimate syntax-semantics interface]，作者最后更新于 2013 年 9 月 1 日。]

电子表格和 Matlab 之所以流行，是因为领域专家能用熟悉的说法把问题写下来，很快就可以拿各种可能的解法试一试。研究自然语言语义的人有一件更好的工具。它能显示真值条件、推断类型、化简项、计算产出的串。它的模块化手段让人很容易试验语言片段，把片段扩大，并把编码细节从语义理论中抽象出去。

这件工具不只是语义学家中间的小众实验，而是一套久经考验的技术组合，用的是一门成熟的通用程序设计语言。它是函数式程序员新近造出来的，可他们和大多数语义学家一样，并不知道它能用在语义学上。我们这门动手实践的课程同时向语言学家和程序员讲授这种用法，好在两个圈子之间架起桥梁。我们从命题逻辑和上下文无关文法讲起，一路讲到用动态的办法和 continuation 的办法处理量化和回指。

这门计算的 Montague 语义学课程，我和单中杰一起在下面几所暑期学校讲过。每次讲的略有不同，但核心内容是一样的。

- 五天的课程，2013 年 8 月 5 日至 9 日，第 25 届欧洲逻辑、语言与信息暑期学校（ESSLLI 2013），德国杜塞尔多夫。 \
  #link("http://esslli2013.de/")
- 五天的课程，北美逻辑、语言与信息暑期学校 NASSLLI 2012，美国得克萨斯州奥斯汀，得克萨斯大学，2012 年 6 月 18 日至 22 日。 \
  #link("http://nasslli2012.com/courses/lambda-the-ultimate")
- 两天的短期课程，NASSLLI 2010，印第安纳州布卢明顿，2010 年 6 月。

本页各节：

- 课程的目标
- 概览
- 主要思想
- 把上下文无关文法（CFG）的推导作为嵌入 Haskell 的领域专用语言
- 语义的句法与解释
- CFG 推导的多种解释
- 带量词的上下文无关文法
- 表情达意成分
- 动态逻辑与驴子照应
- 参考文献与延伸阅读

== 课程的目标

这门课程想把两个截然不同的圈子拉到一起：一是程序员（计算机科学家、计算语言学家），他们对自然语言语义所知甚少；二是语言学家（语义学家、语言哲学家），他们对任何一门程序设计语言都所知甚少。

我们希望，两方一起动手把英语片段嵌入 Haskell、实现它们的语义，每一方都会体会到对方的观点，同时学到在本行工作中用得上的东西：

- 程序员会学到一套系统的方法，用来构造、解释和变换领域专用语言。此外，他们会得到语言学的视角：把每个程序、库或 API 都看作某种语言的嵌入，琢磨自己想要传达什么，自己的语言又是什么意思。
- 语言学家会发现，他们对语言和逻辑的直觉有助于读懂计算机程序：程序设计语言的表现其实相当合乎直觉。语言学家和逻辑学家会看到，Haskell 能用来表达他们的想法和理论（且不说它在分析语料、统计词频等方面显而易见的用处），可以补充平常用纸笔构建理论的做法。语言学家和哲学家会学到计算机科学的几个概念，比如语言的嵌入、有类型的程序变换、continuation——这些他们也许正在不知不觉地重新发明。程序设计和自然语言语义的共通之处，远不止无类型 lambda 演算。

最重要的是，我们希望语言学家和程序员都能领会对方的用意，愿意合作。

我们心里还有一个更远大的目标。我们希望语言学家能更多地利用副作用、continuation、区域、分阶段（又称 quotation）和依赖类型这些思想。这些思想碰巧在程序设计语言理论中发展得更充分，直到最近才有人有意识地把它们用到自然语言语义上。把它们用到语言学上，必定会推动它们进一步发展，程序设计语言理论也会因此受益。我们也期待计算机科学家向语言学家学习，如何建立关于#emph[程序设计语言能力]（programming language competence）的理论。关于“最好的”程序设计语言的意气之争，应当让位于一种科学的、能作出预测的理论，说明程序员如何理解和运用一门程序设计语言或它的某个特性。

== 概览

我们打算在课上讲句法（上下文无关文法，即 CFG）、语义（简单类型论，即 lambda 演算），以及用计算的办法把两者联系起来。课程以 Haskell 为元语言，所以先简短地介绍一下 Haskell。就像出国前学点外语一样，目标并不是培养出能说流利 Haskell 的人——无论自然语言还是程序设计语言，那都要好几年工夫。目标是对这门语言有个直观的感觉，能自如地读懂“路牌”，猜出许多不认识的部分的意思。

我们通过一系列例子，发展出自然语言和形式语言的许多片段。例子的先后顺序，反映了我们主张怎样表达语言学理论。我们先把 Haskell 当作计算器，把英语一个极小片段的语言学推导表达成程序。这些程序的样子本身就合乎直觉，因为它们和熟悉的记法相像，我们的意图因此一目了然。接着，我们教会这台计算器替我们检查句法范畴。从这一步开始，我们走上了在更高的抽象层次上表达理论的路，用程序和类型来表达我们的直觉。我们演示这台计算器怎样同步地构造形式和意义。

同样的做法——把有效的推导表示成类型正确的程序，并对解释作抽象——也用于形式语言：命题逻辑和高阶谓词逻辑（Ty2）。

然后我们扩充这些语言。我们给上下文无关的英语片段加上量词，并得到对量词的恰当处理。把我们的逻辑，即表达意义的语言，稍加增强，就能写出对表情达意成分和内涵性的常见分析。我们给片段加上代词。为了解释代词的意义，我们扩充逻辑，加入信息状态，再对信息状态作抽象，得到一个带常量“it”的 lambda 演算。我们加入对句子的另一种解释：把句子看作执行信息“更新”的命令式程序。我们讲解 de Groote 用动态逻辑对驴子句的分析。这些逐步的扩展模块化得很，就连我们给“every”写的词条——写的时候压根没考虑回指——也能拿来重用，为驴子句算出化简后的真值条件。Barker 和单中杰对驴子照应的解释，以及 Moortgat 的对称范畴语法，也都能表达出来。

我们用 Haskell 这门程序设计语言，不是为了实现句法和语义的分析器或框架，而是把它当作元语言，直接用它来表达句法和语义的分析或理论。用 Haskell 写出来的分析，样子很像 TeX，却能自动作类型检查，还能化简。

#link("https://okmij.org/ftp/gengo/NASSLLI10/nat-sem.pdf")[`nat-sem.pdf`]（265K） \
介绍这门课程的一篇短文

#link("https://okmij.org/ftp/gengo/NASSLLI10/slides.pdf")[`slides.pdf`]（111K） \
讲课用的幻灯片，含习题

#link("https://okmij.org/ftp/gengo/NASSLLI10/language-map.pdf")[`language-map.pdf`]（19K） \
语言与解释的关系图

== 主要思想

整个课程中，下面几点会反复出现：

/ #emph[Calculemus]: 让我们来计算产出的串和指称。

/ 众多的片段和语言: 课上要谈到许多语言和片段：要分析的自然语言片段，表达意义的语言，以及描述如何构造分析和描述的语言。最后这种语言我们称为元语言。它不是英语，而是 Haskell。毕竟，我们不仅要描述分析，还要让机器把它们执行出来。

/ 多种解释: 同一个 CFG 推导，可以解释成一个英语或日语的文本串、一个音频文件——也可以解释成一个语义指称，即经典逻辑或动态逻辑中的一个公式。

/ 逐步扩充片段和语言: 我们强调对片段、文法和解释逐步求精、使之可扩展。加入新特性时（比如给片段加上量化，给逻辑加上状态），我们保留已有的全部解释，重用以前的工作，而不是从头重写。

/ 交互性: 我们强调在“命令行”上测试示例短语和推导，一点一点地发展片段和解释，每加一点新东西就马上测试。我们想让大家感到，GHCi 就是一台句法—语义#emph[计算器]。 \
  课程本身也讲究交互。会有许多习题，有简单的也有深入的，还有分组合作的机会。但愿所有学员也都能“交互”起来。

/ Montague 的传统: 我们希望，我们的讲法可以看作对 Montague 方法的一次“理性重构”。

/ 表示已发表的分析和理论: 课程的第二部分，我们把已发表的分析或理论照原样表示出来，或者说转写出来：Potts 对表情达意成分的处理，de Groote 的动态语义和驴子照应，Pollard 的不可知论可能世界语义（Agnostic possible worlds semantics），以及 Zimmermann 在 NASSLLI 2012 上讲授的内涵性课程和语义学训练营讲义里的例子。

#link("https://okmij.org/ftp/gengo/NASSLLI10/language-map.pdf")[`language-map.pdf`]（19K） \
语言与解释的关系图

== 把上下文无关文法（CFG）的推导作为嵌入 Haskell 的领域专用语言

对不熟悉 Haskell 的语言学家，我们借计算器的直观来介绍这门语言。GHCi 能对数、布尔公式和字符串作计算。这门元语言的一大长处，是能给常常出现的表达式#emph[命名]。这样的定义可以看作快捷方式，或者书签。快捷方式输入得多了，彼此又相像，我们也许就想对它们的差别作抽象——把定义参数化。

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG1EN.hs")[`CFG1EN.hs`]（\<1K） \
定义（或者说“书签”）和类似 CFG 的推导

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG1Sem.hs")[`CFG1Sem.hs`]（\<1K） \
CFG 推导的语义解释

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG2EN.hs")[`CFG2EN.hs`]（\<1K） \
#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG2Sem.hs")[`CFG2Sem.hs`]（\<1K） \
同前，只是加上了类型标注。文件 `CFG2Sem.hs` 试图借语义来补救过于宽松的文法嵌入：“用语义修补句法”

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG2ENDyn.hs")[`CFG2ENDyn.hs`]（2K） \
“在运行时”阻止错误的推导

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG3EN.hs")[`CFG3EN.hs`]（3K） \
引入类型常量；达到目标：我们的项所表示的恰好是全部有效的 CFG 推导，不多也不少

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG3Sem.hs")[`CFG3Sem.hs`]（2K） \
类型函数：从句法范畴到语义类型

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG4.hs")[`CFG4.hs`]（3K） \
统一句法与语义

== 语义的句法与解释

我们表达指称的语言，基本上就是 Church 的“简单类型论”，也叫简单类型 lambda 演算。它是高阶谓词逻辑的一种形式，常称为 Ty2。

前面演示了如何用几种方式解释句法（CFG）推导。同样的做法也用于语义形式：对一个语义公式作解释，可以在某个特定的世界中对它求值，可以把它打印出来，也可以化简它。

#link("https://okmij.org/ftp/gengo/NASSLLI10/Prop.hs")[`Prop.hs`]（6K） \
热身：嵌入命题逻辑，一种表达非常简单的指称的语言

#link("https://okmij.org/ftp/gengo/NASSLLI10/Lambda.hs")[`Lambda.hs`]（3K） \
再热一次身：嵌入纯 lambda 演算，演示高阶抽象语法（HOAS）

#link("https://okmij.org/ftp/gengo/NASSLLI10/Semantics.hs")[`Semantics.hs`]（7K） \
指称语言的文法及其多种解释

== CFG 推导的多种解释

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFG.hs")[`CFG.hs`]（4K） \
tagless-final 风格的上下文无关文法；句法解释（解释为英语短语）和语义解释

#link("https://okmij.org/ftp/gengo/NASSLLI10/RickPerry.hs")[`RickPerry.hs`]（3K） \
给片段加上形容词和系词，用于语义学训练营里一个关于 Rick Perry 的例子

#link("https://okmij.org/ftp/gengo/NASSLLI10/CFGJ.hs")[`CFGJ.hs`]（3K） \
把 CFG 推导解释成日语的串

== 带量词的上下文无关文法

我们引入第一个重要的扩展：量词。

#link("https://okmij.org/ftp/gengo/NASSLLI10/QCFG.hs")[`QCFG.hs`]（4K） \
按 Montague 的传统加入量化名词短语（QNP）

#link("https://okmij.org/ftp/gengo/NASSLLI10/QCFGJ.hs")[`QCFGJ.hs`]（2K） \
同样地扩展日语解释

#link("https://okmij.org/ftp/gengo/NASSLLI10/QHCFG.hs")[`QHCFG.hs`]（3K） \
加入量化的另一种办法，依靠高阶抽象语法（HOAS）。我们借此尝试对 Montague 的一般做法——“管理性代词”（administrative pronouns）——作一次“理性重构”；量词提升（QR）就是由这种做法发展而来的。

== 表情达意成分

“I have seen most bloody Monty Python sketches!”这句话，通常（至少在英国听者耳中）#emph[不是]说说话人看过那些血淋淋的 Monty Python 小品中的大部分，而是说说话人看过大部分 Monty Python 小品，并且说话人对 Monty Python 小品抱有负面的态度。这里显然有两个意义维度：主旨内容（at-issue content，即所断言的东西）和关于说话人态度的表情达意内容。否定句“I have not seen most bloody Monty Python sketches!”对看没看过这些小品作出相反的断言，表情达意的内容却一样，都是说话人的不满。重复“bloody”并不多余，而是加重了说话人的恼火。

Christopher Potts 考察了“bloody”之类的表情达意词、“the stupid thing”之类的贬称语（epithet）以及敬语的特点，然后提出一种组合的分析。他的分析把主旨内容和表情达意内容当作意义的两个各自独立、互不作用的维度分别追踪。我们用自己的语义计算器来演示 Potts 的分析。

此前，我们计算真值条件的办法，是把范畴为 `NP` 的文法推导解释成高阶逻辑语言中的公式 `lrepr Entity`；范畴为 `S` 的推导解释成 `lrepr Bool`，范畴为 `VP` 的推导解释成 `lrepr (Entity->Bool)`。现在我们把 `NP` 推导解释成 `i (lrepr Entity)`，其他的也类似。这里的 `i` 是一个 #emph[applicative functor]（简称 Applicative）。和单子一样，Applicative 表示计算效应，比如修改状态、动态绑定、非确定性或输入输出。用单子，我们可以根据前一个计算的结果来选择下一步执行什么计算。Applicative 不给我们这种选择：计算的结构在 applicative 程序运行之前就固定了。分析表情达意成分时，我们选用 Writer applicative，它的副作用是累积态度。

我们的计算演示了 Potts 对表情达意成分的分析中的几条原则。第一，`john` 这样的词项映射到 `forall i. i (lrepr Entity)`。对 `i` 的多态保证了这类词项只对主旨意义有贡献。第二，Applicative 在设计上就保证了 applicative 产生的值不能影响 Applicative 的副作用。换句话说，主旨内容不能影响表情达意的维度。对表情达意维度的贡献，只能来自“bloody”这样的特殊词项，或者来自特殊的组合方式（我们的分析中没有）。

=== 版本

当前版本为 2013 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/NASSLLI10/Expressives.hs")[`Expressives.hs`]（7K） \
在语义计算器中实现 Potts 对表情达意成分的分析

Christopher Potts: The Logic of Conventional Implicatures \
博士论文，UC Santa Cruz，2003 年。 \
#link("http://www.stanford.edu/~cgpotts/dissertation/potts-dissertation-1up.pdf")

Christopher Potts: The expressive dimension \
Theoretical Linguistics 33, (2):165-197, 2007. \
#link("http://www.stanford.edu/~cgpotts/papers/potts-expressives06.pdf")

Conor McBride and Ross Paterson: Applicative Programming with Effects \
Journal of Functional Programming 18:1 (2008), pages 1-13. \
#link("http://www.soi.city.ac.uk/~ross/papers/Applicative.html")

== 动态逻辑与驴子照应

#link("http://www.inria.fr/rocquencourt/rendez-vous/modele-et-algo/dynamic-logic-a-type-theoretic-view") \
Philippe de Groote. Dynamic logic: a type-theoretic view \
在 Rocquencourt 举行的“Le modele et l'algorithme”上所作报告的幻灯片，2010 年。

#link("https://okmij.org/ftp/gengo/NASSLLI10/Dynamics.hs")[`Dynamics.hs`]（5K） \
实现 de Groote 的方法：给片段加上代词，给指称语言加上状态

#link("https://okmij.org/ftp/gengo/NASSLLI10/CCG.hs")[`CCG.hs`]（6K） \
组合范畴语法（CCG）的一个草图

#link("https://okmij.org/ftp/gengo/NASSLLI10/Tower.hs")[`Tower.hs`]（8K） \
单中杰对下面这篇论文中 continuation 语义的实现： \
#h(2em)Chung-chieh Shan and Chris Barker. 2006. Explaining crossover and superiority as left-to-right evaluation. \
#h(2em)Linguistics and Philosophy 29(1):91-134. \
以及下面这篇论文中塔形记法的实现： \
#h(2em)Chris Barker and Chung-chieh Shan. 2008. Donkey anaphora is in-scope binding. Semantics and Pragmatics 1(1):1-46.

== 参考文献与延伸阅读

精神上与本课程密切相关、但主题或元语言不同的：

- Kees Doets and Jan van Eijck: The Haskell Road to Logic, Maths and Programming \
  College Publications, 2004. 444 pp. \
  #link("http://homepages.cwi.nl/~jve/HR/")
- Chris Barker and Jim Pryor: What Philosophers and Linguists Can Learn From Theoretical Computer Science But Didn't Know To \
  语义学／语言哲学研讨课，2010 年秋季在纽约大学讲授。 \
  #link("http://lambda.jimpryor.net/") \
  课程讲义列了许多背景读物。
- Fernando C. N. Pereira and Stuart M. Shieber: Prolog and Natural-Language Analysis \
  Center for the Study of Language and Information, Stanford, CA, 1987 \
  #link("http://www.mtome.com/Publications/PNLA/pnla.html")
- #link("https://okmij.org/ftp/Algorithms.html#dyn-epistemology")[在 Haskell 中嵌入动态认知逻辑]（已收入本文集的《算法与数据结构》，即其中“动态认知逻辑谜题”一节）

主题（语义学）上与本课程密切相关的：

- Lucas Champollion, Joshua Tauberer and Maribel Romero. The Penn Lambda Calculator: Pedagogical software for natural language semantics \
  Proceedings of the grammar engineering across frameworks workshop, 2007 \
  #link("http://www.ling.upenn.edu/lambda/")
- Jan van Eijck and Christina Unger: Computational Semantics with Functional Programming \
  Cambridge University Press, 2010. 418 pp. \
  #link("http://www.computational-semantics.eu")
- Aarne Ranta 及其合作者：Grammatical Framework \
  #link("http://www.grammaticalframework.org/") \
  Grammatical Framework 用 Haskell 实现，但并非#emph[嵌入] Haskell

可扩展的语言嵌入技术，见下列文献：

- #link("https://okmij.org/ftp/tagless-final/index.html#tagless-final")[Finally Tagless, Partially Evaluated: Tagless Staged Interpreters for Simpler Typed Languages]（已收入本文集的《tagless-final 风格》）
- #link("https://okmij.org/ftp/tagless-final/course/")[Typed tagless-final interpretations: Lecture notes]（已收入本文集的《有类型的 tagless-final 解释：入门课》）
- Philippe de Groote, Sylvain Pogodalla and Makoto Kanazawa: Abstract Categorial Grammars \
  #link("http://calligramme.loria.fr/acg/")

=== 版本

当前版本为 2012 年 7 月。
