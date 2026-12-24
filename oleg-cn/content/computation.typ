#import "../common.typ": *

= 程序设计与计算 <oleg-computation>

#note[原文：#link("https://okmij.org/ftp/Computation/")[Programming and Computation]，作者最后更新于 2023 年 10 月 5 日。]

- #link("https://okmij.org/ftp/Computation/types.html")[#strong[类型]]（已收入本文集的《类型杂谈》）
- #link("https://okmij.org/ftp/meta-programming/")[#strong[元程序设计]]（已收入本文集的《分阶段、程序生成与元程序设计》）
- #link("https://okmij.org/ftp/Computation/lambda-calc.html")[#strong[lambda 演算]]（已收入本文集的《Lambda 演算与 lambda 演算器》）
- #link("https://okmij.org/ftp/Computation/monads.html")[#strong[Haskell 和其他语言中的单子]]（已收入本文集的《Haskell 等语言中的单子》）
- #link("https://okmij.org/ftp/continuations/")[#strong[continuation 与定界控制]]（已收入本文集的《Continuation 与定界控制》）

- #link("https://okmij.org/ftp/Streams.html")[流]（已收入本文集的《流与增量处理》）
- #link("https://okmij.org/ftp/continuations/zipper.html")[通用 zipper 与基于 zipper 的文件系统]（已收入本文集的《通用 zipper：遍历的上下文》）
- #link("https://okmij.org/ftp/Computation/fixed-point-combinators.html")[不动点组合子的多副面孔]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/having-effect.html")[产生效应]（已收入本文集）

- #link("https://okmij.org/ftp/Prolog/Prolog.html#pure-arithm")[加法和乘法的做法居然还有新发现]（已收入本文集的《Prolog 与逻辑程序设计》）
- #link("https://okmij.org/ftp/Computation/limits-of-information.html")[对信息这一概念的疑问]（已收入本文集的《信息有多基本？》），兼谈 Shannon 熵公式的一个初等推导
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#tdd")[测试驱动开发的奇特案例]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- 把程序设计看作协作指称

- 把 Sendmail 当作图灵机
- Standard ML 中的图灵机
- #link("https://okmij.org/ftp/Scheme/macros.html#turing-completeness-hygiene")[保持卫生性的宏中的图灵机]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#ck-macros")[CK 机：更便于组合的宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- 马尔可夫算法

- #link("https://okmij.org/ftp/Algorithms/grasping-all-apples-at-once.html")[一把抓起“所有苹果”]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/ARPL.html")[用词语刻画数据流的模式]（已收入本文集）：撇开 APL 的语法来学 APL 的思想

- #link("https://okmij.org/ftp/tagless-final/Compiler/index.html")[编译器：循序渐进，自始至终用 tagless-final 风格]（已收入本文集的《逐步构造可扩展的编译器》）
- #link("https://okmij.org/ftp/Babel/index.html#RTRAN")[R 技术]（已收入本文集的《程序设计语言忆旧》）：一种来自 20 世纪 60 年代的程序设计方法，叫你眼下多动脑筋，日后少调试
- #link("https://okmij.org/ftp/Computation/simple-encodings.html")[把 System T/PCF 看作一种表达力出人意料的程序设计语言]（已收入本文集的《简单类型编码：把 PCF 看作一种表达力出人意料的程序设计语言》）

- #link("https://okmij.org/ftp/gengo/index.html#LGCS")[写给计算机科学家的 Lambek 文法]（已收入本文集的《自然语言语义学》）
- #link("https://okmij.org/ftp/meta-programming/mutable-var.html")[可变变量与引用类型]（已收入本文集的《可变变量与引用类型：揭开左值的面纱，劝大家别再用它》）：揭开左值的面纱，劝大家别再用它

- #link("https://okmij.org/ftp/Computation/relatively-prime-prob.html")[随机互素]（已收入本文集的《随机选取的整数互素的概率》）：随机选取的整数互素的概率
- #link("https://okmij.org/ftp/Computation/dynamic-binding.html")[定界动态绑定]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）
- #link("https://okmij.org/ftp/gengo/NASSLLI10/index.html")[Lambda：句法与语义的终极接口]（已收入本文集）
- 严格和惰性的纯函数式语言中的自引用值与反向指针

- 把 Makefile 看作函数式语言程序
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#fp-arrays-assembly")[指令调度与命令式的函数式程序设计的相似之处]（已收入本文集的《用 Haskell 讲算法与数据结构》）
- #link("https://okmij.org/ftp/Computation/decidable-halt.html")[`halt` 可判定的一种非平凡语言]（已收入本文集的《停机可判定的一类非平凡函数》）

- 谓词执行的发明人 Konrad Zuse
- #link("https://okmij.org/ftp/Computation/Subtyping/")[子类型、子类化与 OOP 的麻烦]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/uncountable-sets.html")[非循环的表、不可数的树与超实数]（已收入本文集的《非循环的表与不可数的树》）
- #link("https://okmij.org/ftp/Computation/serialization.html")[并发的与可串行化的计算]（已收入本文集）
- 把选择公理看作集合的黑箱式游标 API
- #link("https://okmij.org/ftp/Scheme/misc.html#closure-misconceptions")[关于闭包的两个误解]（已收入本文集的《Scheme 小小奇趣》）

- 会议、报告与论文的#link("https://okmij.org/ftp/Computation/Impressions/")[评论、印象和摘要]（已收入本文集的《我对会议、报告和论文的评论、印象与综述》）
- 函数式与逻辑程序设计研讨会 FLOPS 2016 论文选辑
- 用代数效应和效应 handler 编程与推理

== 把程序设计看作协作指称

我们主张，程序设计语言理论应该正视这样一个实际情况：人是通过与计算机实时交互来开发软件的。这种交互既有赖于程序设计语言的核心设计及其工具，又反过来影响二者，因而不该把它留给 Eclipse 插件和 StackOverflow 去管。我们还举例说明，怎样借鉴自然语言对话方面已有的研究，具体说来是协作指称方面的研究，改进这种交互。

重载解析就是一个现成的应用。一方面，多态可以玩出种种花样，另一方面，又得四处写上长长的类型标注。协作指称可以化解这一矛盾。用户交上一段很少有、甚至全然没有标注的源代码。编译器要是卡住了——比如，重载有歧义——就向用户讨个提示。对话圆满结束时，编译器把有关的上下文统统保存下来，或是插入类型标注，或是给源代码附上一棵证明树。日后重读这段代码时，原来的程序员，或是另一位程序员，可以就推断出来的类型，以及何以在几种重载中作了这样的选择，向编译器提问。我们主张，在设计类型系统的时候就应当把这种交互式重载解析考虑进去（比如，用预言机）。

与单中杰（Chung-chieh Shan）合作的工作。

=== 版本

当前版本为 2012 年 1 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/programming-collaborative-ref.pdf")[`programming-collaborative-ref.pdf`]（131K） \
投给 POPL 2012 附设的 “Off-the-beaten track” 研讨会的扩展摘要。

== 马尔可夫算法

要是请人举出几种计算模型，常听到的答案会是图灵机、lambda 演算，兴许还有寄存器机。听到 Post 系统或马尔可夫算法的机会就小得多了。这很可惜。在逻辑和理论计算机科学中大家再熟悉不过的推理规则，就是 Post 系统的一种表现形式。模板引擎、EBNF 规则、XSLT，乃至宏，也都是。仔细看看这些系统，看看关于它们的表达力的那些颇为出人意料的结果，也许会有所启发。毕竟，Chomsky 就从中得了启发；他的上下文无关文法和其他生成文法都受了 Post 系统的影响。计算模型也不光有理论上的趣味。马尔可夫算法催生了一门实实在在的程序设计语言 Refal，早在模式匹配成为寻常事以前，它就以模式匹配为基础了。窥孔优化器也是马尔可夫算法。

Post 系统（不妨想想生成文法）变换串的办法，是反复代换，把子串换成别的串；代换还可以依赖于上下文。代换用有限的一列规则（文法的产生式）表示。应用规则的次序并无规定。马尔可夫正规算法，顾名思义，是基于规则的代换系统的一种受限的“正规”形式。代换按严格规定的次序进行，且不理会周围的上下文。整个串变换过程是确定的，一套简单的机构——一台“机器”——就能完成。马尔可夫正规算法无愧于“算法”之名。（这里有个在英文里看不出来的文字游戏：“算法”在俄文里是“алгоритм”。马尔可夫把他的系统叫作“алгорифм”。）

所以，马尔可夫正规算法就是一台机器，按有次序的一列改写规则反复改写给定的输入串。每条规则是一对串：原串 `src` 和替换串 `rplc`，两者都可以是空串。有些规则可以标成终止规则。机器的工作循环如下：在这一列规则中找出#emph[第一条]适用的规则，即其 `src` 作为子串出现在输入串里的规则。把#emph[最左边]那一次出现的 `src` 换成这条规则的 `rplc`。若是终止规则，就停机。否则，以刚改写好的串为输入，从头开始下一轮。若一条规则也用不上，就停机。

举例说，下面这一列规则写成了 OCaml 数组。它把一个高位在前的二进制数（由 `0` 和 `1` 组成的串）变成一串竖线，用一进制表示同一个数。

```ocaml
let bin_to_unary = [|
 rule "1"   "0|";
 rule "|0"  "0||";
 rule "0"   "";
  |]
```

例如，用下文所附的 OCaml 代码，`run bin_to_unary "110"` 得到由六条竖线组成的串 `"||||||"`。代码还打印出规则触发的踪迹和各步的中间结果，让人看清这个巧妙的算法是怎样工作的。

好奇的读者不妨琢磨一下，下面这些规则

```ocaml
let gcd = [|
  rule "aA"  "Aa";
  rule "a#a" "A#";
  rule "a#"  "#B";
  rule "B"   "a";
  rule "A"   "C";
  rule "C"   "a";
  rule "#"   "";
  |]
```

怎么就能把先是 $i$ 个字母 `a`、接着一个 `#`、再跟着 $j$ 个字母 `a` 的串，改写成 $k$ 个字母 `a` 的串，其中 $k = gcd(i, j)$。

马尔可夫证明了，已知的用有限的一列改写规则完成的各类串变换，都能表示成正规算法（也就是说，都是“可正规化的”）。他由此提出，#emph[一切算法都是可正规化的]。他为自己的论题给出的论据，比 Turing 和 Church 各自为相应的 Church–Turing 论题给出的还要多。V. M. Glushkov 是这样叙述这些论据的（引自英译本）：

#quote(block: true)[
  这条［马尔可夫正规化］原理之所以成立，首先依据的是这样一个事实：目前已知的一切算法都是可正规化的。在精密科学发展的漫长历史中，人们已经设计出相当多的不同算法，因而这一说法本身就很有说服力。

  其实，说服力还要强些。我们能够证明，目前已知的、使人能从已有算法构造新算法的各种算法组合方法，都没有超出可正规化算法这一类的范围。……

  然而这还不是全部。一连有好些科学家作了专门的尝试，要构造形式更为一般的算法，所有这些尝试都没能超出可正规化算法这一类的范围。
]

关于 A. A. 马尔可夫究竟是在什么时候建立起他的算法理论的，我想澄清一个常见的误解。我见过的英文资料无一例外都说，马尔可夫算法是 20 世纪 60 年代的工作——多半是根据马尔可夫著作那篇极简短的英译本的出版日期推断的。然而，这一理论用俄文发表却早了不少。据 A. A. 马尔可夫的著作目录（见下面的参考文献），第一篇题为《算法理论》的论文于 1951 年刊登在斯捷克洛夫数学研究所的学报上。三年后，即 1954 年，A. A. 马尔可夫出版了同名的、厚达 376 页的专著。早在 1947 年，他就在研究串算法了，正是那一年他发表了著名的结果：半群的字问题不可判定。

=== 版本

当前版本为 2019 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/markov.ml")[`markov.ml`]（6K） \
完整的 OCaml 代码，只用标准库。 \
代码实现了“马尔可夫机”，并给出若干例子，包括把二进制变成一进制、一进制数的加减法，以及模拟做一进制加法的图灵机。

#link("https://logic.pdmi.ras.ru/Markov/list.html") \
A. A. 马尔可夫的著作全目

#link("https://logic.pdmi.ras.ru/Markov/index.html") \
Андрей Андреевич Марков (1903-1979) \
这个内容翔实的网站上还有罕见的家庭照片（可以看到 A. A. 马尔可夫的父亲，马尔可夫链的发明人）和 A. A. 马尔可夫写的诗。

Andrey Andreevich Markov 1960. The Theory of Algorithms. \
American Mathematical Society Translations, series 2, 15, 1-14.

В.М.Глушков. Введение в Кибернетику \
Издательство Академии Наук Украинской ССР. Киев, 1964. 324 стр. \
有英译本： \
V.M.Glushkov. Introduction to Cybernetics \
U.S. Air Force Systems Command. Wright-Patterson Air Force Base. Ohio. Translation division. Foreign technology division. FTD-TT-65-942/1+2. AFLC-WPAFB-Mar 66 72. Feb 17, 1966.

V.F.Turchin. The Concept of a Supercompiler \
ACM Transactions on Programming Languages and Systems, 1986, v8, 292--325. #link("http://doi.org/10.1145/5956.5957")[doi:10.1145/5956.5957] \
这篇论文的第 4 节大概要算英文中对 Refal 最好的介绍了，例子很多，还拿它和 Lisp、Prolog 作了比较。Turchin 强调，Refal 是一门纯函数式语言。

== 函数式与逻辑程序设计研讨会 FLOPS 2016 论文选辑

本专辑收入的七篇论文最初在第十三届国际函数式与逻辑程序设计研讨会上报告，这里刊登的是扩充后的期刊版。FLOPS 2016 于 2016 年 3 月 4 日至 6 日在日本高知举行。会议安排了两场特邀报告、14 篇论文报告、三堂各一个半小时的教程，以及一场海报展示。会议结束时，程序委员会选出 8 篇论文，邀请作者提交扩充和改进后的版本。每份稿子都由三位审稿人按严格的期刊标准审阅。最后有七篇入选本专辑。

FLOPS 让从事声明式程序设计的实践者、研究者和实现者聚在一起，讨论彼此感兴趣的成果和共同的问题——理论上的进展，这些进展在语言系统和工具中的实现，以及这些系统在实践中的应用。会议的范围涵盖声明式程序设计的设计、语义、理论、应用、实现和教学的各个方面。FLOPS 尤其希望促进理论与实践之间，以及不同风格的声明式程序设计之间的相互启发。本专辑中的论文也反映出这种广泛的取材和理论与实践的相互作用。

#strong[Logic/Constraint Programming and Concurrency: The Hard-Won Lessons of the Fifth Generation Computer Project]，Kazunori Ueda

FLOPS 2016 以 Kazunori Ueda 的特邀报告开场。他回顾了影响深远的第五代计算机系统计划（1982–1993），以及为其大规模并发硬件开发的声明式语言。Ueda 设计了 Guarded Horn Clauses，Kernel Language 1（KL1）正是在它的影响下成形的。后者既是并行推理机的系统程序设计语言，也是它的通用程序设计语言。他的论文是一部亲历者笔下的 Guarded Horn Clauses 史，叙事的背景是 20 世纪 80 年代的程序设计模型，以及由这一计划发展而来的、今天的基于约束的并发。论文最后借助计划最后一年开发的从 KL1 到 C 的翻译器演示了 KL1。它在现代机器上就能运行，可伸缩性极好。

#strong[Incremental Computing with Data Structures]，Akimasa Morihata

这篇论文虽属理论研究，讨论的问题却相当实际：输入数据结构更新时，怎样使重新计算的工作量尽可能小。论文把 Jeuring 在代数数据结构上作增量计算的方法推广到伸展树或 zipper 之类的复杂数据结构，并推广到任意自底向上的结构递归计算。

#strong[Embedding the Refinement Calculus in Coq]，Joao Alpuim 和 Wouter Swierstra

作者们追求的是软件工程的圣杯：由规格推导出程序——说得更确切些，把规格精化为程序。精化演算提出已久，可是“徒手”使用起来既容易出错又极其繁琐。Alpuim 和 Swierstra 给出了这一演算在 Coq 中的嵌入，两方面的问题都有所缓解。精化的正确性可以证明，得到的程序也就经过了形式验证。此外，Coq 提供了一个方便的交互环境，自动化程度也相当不错。

#strong[A Coq Library For Internal Verification of Running-Times]，Jay McCarthy、Burke Fetscher、Max S. New、Daniel Feltey 和 Robert Bruce Findler

论文实现了一个单子，用来统计程序（若运行起来）会执行多少次操作。单子式的 Coq 程序事后可以转换成地道的 OCaml 代码。至于操作次数，则可以用来推断程序的性能：论文证明了，红黑树上的插入和查找、若干排序算法、Okasaki 的 Braun 树算法等，都有预期的运行时间。

#strong[Space-efficient Acyclicity Constraints: A Declarative Pearl]，Taus Brock-Nannestad

这当真是一颗明珠：用局部约束给图的无环性编码——出人意料的是，每个节点只要一比特信息。这个办法起初是为平面图提出的，现在推广到了能嵌入亏格更高的曲面（例如环面）的图，还用来给连通性及其他有关的约束编码。

#strong[A modular foreign function interface]，Jeremy Yallop、David Sheets 和 Anil Madhavapeddy

FLOPS 看重理论与实践之间的联系，这一点想必已经很清楚了。剩下的两篇论文格外有力地突出了这一联系。两篇介绍的都是广为使用的库，论文里，库的作者谈了设计的动机，也对设计作了反思。首先，Jeremy Yallop、David Sheets 和 Anil Madhavapeddy 介绍了 OCaml 的现代外部函数接口（FFI），着重说明声明式规格和 ML 风格模块的好处。同一份 FFI 规格既可以用来生成静态的、动态的绑定代码，也可以用来生成同步的、异步的绑定代码。

#strong[Boolean Constraints in SWI-Prolog: A Comprehensive System Description]，Markus Triska

FLOPS 很早就把系统描述单列为一类稿件，鼓励大家投稿——大量的、出色的、有用的、公开可得的实现工作，本身就是一种贡献。Markus Triska 的论文是这类稿件很合适的代表。论文介绍了用纯 Prolog 实现的布尔符号约束求解器，解释了核心算法和实现上的取舍。这个库不靠 SAT，而是对布尔约束系统作类似 BDD 的符号操作，这样做也许更合乎约束逻辑程序设计模型的精神。

感谢各位作者为论文准备了扩充版，又及时回应了审稿人的意见。我们深深感谢各位审稿人为评估和改进稿件所做的全部工作。

与英国肯特大学的 Andy King 共同编辑。

=== 参考文献

Science of Computer Programming, volume 164, 15 October 2018 \
Special Issue of selected papers from FLOPS 2016 \
#link("https://www.sciencedirect.com/journal/science-of-computer-programming/vol/164")

#link("https://okmij.org/ftp/Computation/FLOPS-poster.pdf")[`FLOPS-poster.pdf`]（125K） \
会议海报

== 谓词执行的发明人 Konrad Zuse

Konrad Zuse 的 Z3 远远走在了时代前面。和 ENIAC 不同，它由软件程序控制。Z3 用浮点格式表示数，格式与 IEEE 浮点标准中的极为相似。Z3 有两个算术逻辑单元，因而能并行处理一个数的阶码和尾数。

看来，Z3 走在时代前面的程度，恐怕还超过了我们的想象。Z3 没有分支指令，靠的是谓词执行。这项在最新的高档 CPU 中实现的技术，被誉为“计算机体系结构和编译器设计史上［近来］最重大的进展之一”。看来这一进展一点儿也不新近：早在 1938 年，Konrad Zuse 就发明了它。给 Dr. Dobbs J. 编辑的信里有更多细节。

=== 参考文献

Raul Rojas: Simulating Konrad Zuse's Computers \
Dr. Dobbs J., September 2000, pp. 64-69

#link("https://okmij.org/ftp/Computation/Zuse-accolades.txt")[`Zuse-accolades.txt`]（已收入本文集的《Konrad Zuse 理应得到更多的赞誉》）（6K） \
就上述文章给编辑的信。刊登于 Dr. Dobbs J., December 2000, p. 10

Zuse and Intel: A letter from reader Ben Laurie \
Dr. Dobbs J., August 2001, p. 12 \
Ben Laurie 指出，Acorn 的 ARM 芯片十多年前就有了谓词执行这一功能（不过还是比 Z3 晚得多）。

Konrad Zuse Internet Archive \
#link("http://www.zib.de/zuse/English_Version/index.html")

== 用代数效应和效应 handler 编程与推理

第 146 期湘南研讨会的主题是代数效应和 handler，于 2019 年 3 月 25 日至 29 日在日本神奈川县的湘南国际村中心举行。

用代数效应和效应 handler 表达和组合计算效应的做法越来越流行。Clojure、F\#、Haskell、Idris、JavaScript、OCaml、PureScript、Racket、Scala、Scheme、Standard ML 乃至 C 中，都有代数效应和效应 handler 的实现。围绕效应构建起来的、五脏俱全的语言有 Eff、Frank、Links、Koka 和 Multicore OCaml 等。不仅如此，工业界对效应 handler 的兴趣也与日俱增。比如，Facebook 用来做 JavaScript 用户界面编程的 React 库就直接受到了效应 handler 的启发；Uber 新近发布的概率程序设计与深度学习工具 Pyro 则依赖效应 handler。之所以有这样的兴趣，是因为用了代数效应和效应 handler，就很容易把各自独立开发的组件组合到同一个程序里。

随着越来越多的人采纳和使用代数效应和效应 handler，三个主要问题显露出来，而且日益迫切：#emph[推理]、#emph[性能]和#emph[定型]。考虑到这些问题的复杂程度和重要性，我们相信，让这个研究领域的主要代表人物面对面聚一聚，会有助于解决这些问题。

我们选定了五个具体的应用领域，供与会者围绕上述三大问题讨论：

- 用于并发和分布式程序设计的效应 handler；
- 用于生成性效应的效应 handler（ML 引用、重命名效应、带作用域的效应、模块性、`runST`、存在类型）；
- 带行为类型的效应 handler（参数化单子、分级单子、类型状态、会话类型、回答类型修改、依赖类型）；
- 效应 handler 与资源管理；
- 用于概率程序设计的效应 handler。

为了增进相互理解，我们在安排研讨会时留出了充分的讨论时间。我们看重的是教程、集思广益和分组讨论，不满足于通常学术会议式的报告。

本次研讨会是和 Sam Lindley、Gordon Plotkin 以及 Nicolas Wu 一起组织的。湘南研讨会系列由日本国立信息学研究所（NII）资助。

=== 参考文献

#link("https://effect-handlers.org/events/shonan146.html") \
#link("http://shonan.nii.ac.jp/seminars/146/") \
研讨会的网页

#link("https://okmij.org/ftp/Computation/shonan-handlers-report.pdf")[`shonan-handlers-report.pdf`]（221K） \
最终报告

== 严格和惰性的纯函数式语言中的自引用值与反向指针

Henry Baker 说过，“不用副作用，就不可能建立无穷树——也就是有向环。”本文指出这句话的局限。用纯函数式的风格，不诉诸变更，#emph[是能]构造循环表和其他自引用值的。靠的是惰性求值，可以是语言本身支持的，也可以是模拟出来的。惰性求值甚至允许在调用函数时，传给它一个引用这次调用结果的实参。

后续的一篇文章给出了在 ML（OCaml）中模拟自引用值和惰性计算的种种方法。

更有甚者，即便在严格的纯函数式语言里，我们也能建立有向无环图和一般的循环数据结构。下面的文章“论 SXML 树中的父指针”演示了怎样用不同的办法，构造既有正向指针又有反向指针的树状数据结构。这些数据结构有的是带有向环的一般图，有的是有向无环图。然而还有些是货真价实的树。一个递归数据结构，怎么能既有正向指针又有反向指针，而任意两个节点之间仍然只有一条路呢？用一门严格的纯语言又怎么做得到呢？文章和所附的源代码给出了解释。这棵看似矛盾的树是用过程 `add-thunk-parent-pt` 建立的，定义见源代码的 “Solution 3” 一节。这个过程乍看之下简单得很，其实却不然。实现这个算法用了 21 行 Scheme 代码，解释它却用了 26 行（写得满满的）注释。

=== 版本

当前版本为 1.1，2000 年 2 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/functional-selfref.txt")[`functional-selfref.txt`]（已收入本文集的《自引用的值，以及严格语言与非严格语言的表达力》）（3K） \
USENET 文章 #emph[Self-referential values and expressiveness of strict vs. non-strict languages] \
于 2000 年 2 月 14 日（星期一）20:14:49 GMT 发表在新闻组 comp.lang.scheme 和 comp.lang.functional 上。

#link("https://okmij.org/ftp/Scheme/misc.html#unitary-type")[Unitary type as a self-referential set]（已收入本文集的《Scheme 小小奇趣》）

#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#ccard-transform")[Pure-functional transformations of cyclic graphs and the Credit Card Transform]（已收入本文集的《带环图的纯函数式变换与信用卡变换》）

Henry G. Baker: #emph[Equal Rights for Functional Objects or, The More Things Change, The More They Are the Same]

#link("https://okmij.org/ftp/Scheme/xml.html#parent-ptr")[On parent pointers in SXML trees]（已收入本文集的《XML 与 Scheme》） \
这篇文章还解释了不用副作用建立和操纵循环结构有什么实际好处。

== 把 Makefile 看作函数式语言程序

虽然看上去像是闲来无事的遐想，下面这种 Makefile 的用法（或说滥用）却是由一个实际问题引出来的，也确实派上了用场。一个项目要在许多平台上运行许多测试用例，Makefile 的规则数于是急剧膨胀。每个测试目标有自己的一组源代码文件，用来构建该目标。每个（Scheme）平台又各有一套办法，把源代码文件组装成一个项目；在某个平台上构建时，有些源代码文件可能还得略去。原来 GNU `make` 是个函数式程序设计系统，凭这一点，我们把规则数从 `目标数` 乘以 `平台数`，减到了仅仅是 `目标数` #emph[加上] `平台数`。

GNU `make` 的语言的确是函数式的，组合子（`map` 和 `filter`）、应用、匿名抽象一应俱全。没错，GNU `make` 支持 lambda 抽象。下面是那个 Makefile 中的一例，是在 SCM Scheme 系统上构建测试目标的一条规则。源代码文件的表和目标（测试主文件）的名字作为两个实参传给这条规则：

```make
make-scmi= scm -b -l $(LIBDIR)/myenv-scm.scm \
           $(foreach file,$(1),-l $(LIBDIR)/$(file)) \
           -l $(2).scm
```

规则返回一条用来解释或编译这个目标的操作系统命令。调用方法是

```make
$(call make-scmi,util.scm catch-error.scm,vmyenv)
```

和 TeX 一样，函数的参数是编了号的（也可以赋给它们有意义的符号名）。Makefile 的 `foreach` 对应于 Scheme 的 `map`。同相应的 Scheme 代码一比，相似得惊人：

```scheme
(define make-scmi
   (lambda (arg1 arg2)
        `(scm -b -l ,(mks LIBDIR '/ 'myenv-scm.scm)
           ,@(map (lambda (file) `(-l ,(mks LIBDIR '/ file))) arg1)
          -l ,(mks arg2 '.scm))))
```

=== 版本

当前版本为 4.6，2003 年 10 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/Make-functional.txt")[`Make-functional.txt`]（已收入本文集的《把 Makefile 看作函数式程序》）（3K） \
这封邮件交代了用函数式 Makefile 使回归测试自动化的动机，还举了几个例子。于 2002 年 11 月 18 日（星期一）12:48:41 -0800 发表在 SSAX-SXML 邮件列表上。

#link("https://okmij.org/ftp/Scheme/tests/Makefile")[`Makefile`]（7K） \
上面说的那个 Makefile

`make` 的 info 手册中的 “Functions” 一章

== 把选择公理看作集合的黑箱式游标 API

下面这篇短文提出，可以把选择公理看作集合的一个析构子式（也就是游标式）的 API。相比之下，（受限的）概括公理和替换公理倒更像集合的枚举器 API。选择公理不透露所说的集合是怎样构造出来的。也可以把选择公理看作这样一个断言：集合的成员资格谓词在 Datalog 的意义下是#emph[安全的]。

在较近的一次讨论中，Neelakantan Krishnaswami 引入了函数 `choose`，把它看作 Set 的 API 中不可缺少的一部分，让我们可以用代数的方法、用等式对集合推理。

=== 版本

当前版本为 2004 年 12 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/axiom-of-choice.txt")[`axiom-of-choice.txt`]（已收入本文集的《选择公理：集合的黑箱 API》）（5K） \
上述短文

Neelakantan Krishnaswami: #emph[Re: FP-style map over set] \
于 2005 年 11 月 28 日（星期一）23:45:27 +0000（UTC）发表在新闻组 comp.lang.functional 上的帖子

== 把 Sendmail 当作图灵机

本文用构造的方法证明了 sendmail 的改写规则是图灵完备的。它们的表达力足以实现一台图灵机。文章先介绍改写规则，以便查阅。接着我们解释，怎样把图灵机的格局（纸带的内容和当前位置）映射成一个字符串，把机器的有限控制映射成改写规则。作为例子，我们演示了两台图灵机：两个自然数的加法器和一个奇偶判定函数。我们解释了怎样运行这些例子、查看结果。

=== 版本

当前版本为 2000 年 9 月 10 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/sendmail-as-turing-machine.txt")[`sendmail-as-turing-machine.txt`]（已收入本文集的《把 sendmail 当作图灵机》）（11K） \
文章 #emph[Sendmail as a Turing machine]，于 2000 年 9 月 10 日（星期日）22:26:33 GMT 发表在新闻组 comp.lang.functional 和 comp.mail.sendmail 上。

#link("https://okmij.org/ftp/Computation/sendmail.cf")[`sendmail.cf`]（37K） \
加上了实现图灵机的规则的 sendmail 配置文件（`sendmail.cf`）。这个文件还定义了两台示例图灵机。

== Standard ML 中的图灵机

下面的压缩包里有一个用 Standard ML（SML/NJ）写的简单的图灵机实现。为了说明用法，代码里有三个图灵机程序作例子：后继函数、字符替换函数和判定函数。例如，

```sml
- turing_machine((0,["#","a","a","a","a","a","a"],"#",[]),prog_decision);
val it = (~1,["#","Yes"],"#",["#","#","#","#","#"])
         : int * string list * string * string list
```

这段记录表明，启动判定程序（它判定一个串是否含偶数个字符）时，纸带上是 `#aaaaaa###....`，读写头位于纸带的开头，等到机器停机时（进入状态 -1），留在纸带上的就是 `# "YES" ####...`。也就是说，机器判定了输入串含有偶数个字符。

=== 版本

当前版本为 1992 年 8 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/turing-sml.tar.gz")[`turing-sml.tar.gz`]（3K） \
源代码及其求值记录
