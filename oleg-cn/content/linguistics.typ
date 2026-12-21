#import "../common.typ": *

= 自然语言语义学 <oleg-linguistics>

#note[原文：#link("https://okmij.org/ftp/gengo/")[Semantics of Natural Languages]（页面标题 Natural Language Semantics），作者最后更新于 2025 年 12 月 8 日。]

- #link("https://okmij.org/ftp/gengo/#same")[“相同”“不同”“总共”的组合语义]
- #link("https://okmij.org/ftp/gengo/#LGCFG")[就一切实际用途而言，Lambek 文法与上下文无关文法强等价]
- #link("https://okmij.org/ftp/gengo/#new-PLA")[静态的正统一阶逻辑中的回指]
- #link("https://okmij.org/ftp/gengo/#hier")[Continuation 层级与量词辖域]
- #link("https://okmij.org/ftp/gengo/NASSLLI10/")[Lambda：句法与语义的终极接口]
- #link("https://okmij.org/ftp/gengo/poly-event/")[多项式事件语义：一种无变量的事件语义]
- #link("https://okmij.org/ftp/gengo/#semantics-styles")[两种风格的语义分析：证明搜索与计算]
- #link("https://okmij.org/ftp/gengo/transformational-semantics/")[变换语义（TS）]
- #link("https://okmij.org/ftp/gengo/LG-algebra.html")[把 Lambek 文法作为嵌入式 DSL：语义学家的工具]
- #link("https://okmij.org/ftp/gengo/#Scala-trace")[Montague 语义与 Scala 程序设计]
- #link("https://okmij.org/ftp/gengo/#LGCS")[讲给计算机科学家听的 Lambek 文法]
- #link("https://okmij.org/ftp/gengo/#coord")[典型的成分与非典型的并列：范畴语法的一个简单解释]
- #link("https://okmij.org/ftp/gengo/#applicative")[Applicative 抽象范畴语法]
- #link("https://okmij.org/ftp/gengo/#nl-cbe")[以“通过求值来编译”作为句法与语义的接口]
- #link("https://okmij.org/ftp/gengo/#tohoku-talk")[报告：计算机科学和语言学中的定界 continuation]

== Montague 语义与 Scala 程序设计

Scala 程序设计语言有个特性，在自然语言里很显眼。把这个特性引入 Scala，或许就是为了让我们的语言直觉指引我们写程序。

我说的这个特性是匿名函数的记法：下划线。看来，在 Scala 里，

- `_`（单独一条下划线）是恒等函数 \
  `f => f` 的简写
- `((_:Integer).intValue)` 是 \
  `((x:Integer) => x.intValue)` 的简写
- `(Integer.valueOf(_))` 是 \
  `(x => Integer.valueOf(x))` 的简写
- `anObject.method(_ ~ xxx ~ yyy)` 是 \
  `anObject.method(f => f ~ xxx ~ yyy)` 的简写

让我们简短地回顾一下自然语言的 Montague 语义。像下面这样的陈述句

```
(1) John saw Mary.
```

指称一个命题，当且仅当 John 这个名字所指称的人确实看到了 Mary 这个名字所指称的人时，这个命题为真。我们可以把这个命题写成简单类型论（STT）里的一个公式：

```
(2) see mary john
```

其中 `mary` 和 `john` 是两个个体（类型为 `e`），名字分别叫 Mary 和 John。`see` 是及物动词 “see”（看见）的意义，是类型为 `e -> e -> t` 的函数符号。这里 `t` 是命题的类型。（在 Church 的 STT 中，类型 `e` 叫作 `i`，类型 `t` 叫作 `o`。）

来看这个句子

```
(3) It was Mary who John saw.
```

（John 看见的正是 Mary。）或者更简单些，

```
(4) Mary, John saw.
```

（Mary，John 看见了。）我们想写出一个逻辑公式，表示（4）的意义。我们希望语义是组合的：一个句子的意义应当由其各部分的意义组合而成。这样，我们就得弄清楚 “John saw” 这一部分的意义。及物动词需要两个论元，先是宾语，再是主语。“John saw” 这个短语似乎缺了宾语。为了处理这种少了一个论元的动词短语（VP），语言学家引入了所谓的“语迹”（trace），常写作一条下划线。语迹被认为是无声的（不发音）。于是句子（4）应当写成

```
(4') Mary, John saw _.
```

带语迹的句子很常见。譬如疑问词移到前面的问句和关系从句：

```
(5) Who did John see _.
(6) I know whom John saw _.
(7) The person John saw _ ran away.
```

（5）John 看见了谁？（6）我知道 John 看见了谁。（7）John 看见的那个人跑掉了。

有些量词辖域理论用语迹来解释，像 “someone”（某人）这样的量词怎么会影响整个句子的意义——怎么会“把整个句子纳入自己的辖域”。这种所谓的“量词提升”假定，像下面这样的句子

```
Alice thinks someone left.
```

（Alice 认为有人走了。）分析时应当把它看成这样：

```
someone (Alice thinks _ left).
```

（有这么一个人，Alice 认为他走了。）

把 “John saw \_” 的意义取为

```ocaml
(8) fun x -> see x john
```

看来是个好主意。于是，由（4'）各部分的意义就能组合出它的意义：

```ocaml
(9) (fun x -> see x john) mary
```

再做一次 β 归约，就得到了（2）。Chomsky 或许会说，从话语的表层形式（4'）变换到隐而不见的逻辑形式（2），其间 Mary #emph[移位]到了语迹占据的位置。

现在的问题是，语迹的意义是什么，怎么用这个意义，从 “John saw \_” 组合地推导出（8）。我们注意到，“John saw \_” 看起来就是从 “John saw Mary” 里抽掉了 “Mary”。因而 “John saw \_” 是个#emph[上下文]，一个带洞的项，语迹指称那个洞。continuation 就是上下文的意义。“John saw \_” 是较大的句子（4'）里的一个子短语，因而我们的上下文只是部分的——或者说，是定界的——它的意义是一个定界 continuation。用定界控制操作符 `shift` 就能捕获定界 continuation：

```ocaml
reset (see (shift (fun k -> k)) john)
```

确实归约到

```ocaml
fun x -> see x john
```

因此，可以把语迹的意义取为 `(shift (fun k -> k))`。#footnote[译注　原文此处在 `k -> k` 之前多了一个左括号。]要给这个表达式定型，我们需要能修改回答类型的 shift。

关于自然语言中的定界控制，单中杰（Chung-chieh Shan）在一章题为“语言的副作用”（Linguistic Side Effects）的文章中有极详细的讨论。他分析了更复杂的句子，譬如：

```
(10) Who _ saw his mother?
```

（谁看见了他的母亲？）

代词可以像语迹一样处理。这样一来，句子（10）里就有三个带副作用的成分：疑问词、语迹和代词。单中杰解释了它们如何相互作用。

再回到 Scala 上来，看来 `_` 就是语迹，表达式的边界就是 reset。

自然语言和程序设计语言竟能相互启发，实在有意思。不管有心还是无意，Scala 似乎是两者相互促进的最好例子。

=== 版本

当前版本为 2009 年 11 月 2 日。

=== 参考文献

Chung-chieh Shan: Linguistic Side Effects. \
In “Direct compositionality,” ed. Chris Barker and Pauline Jacobson, pp. 132-163. Oxford University Press, 2007.

== 就一切实际用途而言，Lambek 文法与上下文无关文法强等价

我们证明，就一切实际用途而言，Lambek 文法（LG）与上下文无关文法（CFG）#emph[强]等价，因而也与二阶抽象范畴语法（ACG）强等价。确切地说，对任意 Lambek 文法 LG，都存在一个有二阶词典的二阶 ACG，使得 LG 的推导的集合（对引入规则的“嵌套”深度给定一个界）就是这个 ACG 的抽象语言，而这些推导产出的串的集合就是它的对象语言。再者，LG 的词典在 ACG 的抽象签名中表示出来，一个词条也无须重复。给引入规则的嵌套深度定一个很小的常数界，对自然语言来说似乎已经够用了。因此可以说，ACG 与 LG 不仅表达能力相同，而且强等价。

关键在于用代数来描述 Lambek 文法的推导，#emph[避开]与 lambda 演算的 Curry–Howard 对应。

换个说法，对任意 LG 和自然数 $n$，都存在一个 CFG，其推导恰好就是 hyp-rank 为 $n$ 的全部 LG 推导。再者，LG 的词典原封不动地进入 CFG，无须重复，更谈不上指数爆炸。于是，hyp-rank 有界的 LG（对自然语言来说已经够用）与 CFG #emph[强]等价。

论文还形式地证明了 Lambek 文法可以看作代数。

与 Hoshino Yuya 的合作研究。

=== 版本

当前版本为 2020 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/LambekACG.pdf")[`LambekACG.pdf`]（450K） \
Lambek Grammars as Second-order Abstract Categorial Grammars \
New Frontiers in Artificial Intelligence. JSAI-isAI 2019. Lecture Notes in Computer Science, vol 12331, 2020, pp. 231-243. Springer. #link("http://doi.org/10.1007/978-3-030-58790-1_15")[doi:10.1007/978-3-030-58790-1_15]

#link("https://okmij.org/ftp/gengo/LambekACG-talk.pdf")[`LambekACG-talk.pdf`]（257K） \
2019 年 11 月 12 日在日本横滨举行的 LENLS 2019 上所作的报告。

#link("https://okmij.org/ftp/gengo/LG-algebra.html")[Lambek Grammars as an embedded DSL: a tool for semanticists]

#link("https://okmij.org/ftp/gengo/#LGCS")[Lambek Grammars for Computer Scientists] \
这份报告从直观上说明了，为什么把 Lambek 文法和上下文无关文法联系起来这么难。

== “相同”“不同”“总共”的组合语义

对于 #emph[same]（相同）、#emph[different]（不同）之类的对称谓词的内部解读，以及 #emph[a total of]（总共）之类的求和短语，我们提出一种严格组合的统一处理办法。我们的分析容许对称谓词和求和谓词在同一句中出现多次，还可伴有多个量化成分。我们把对称谓词和求和短语当作对选择函数作量化的、宽辖域的广义存在量词。和 Barker 的寄生辖域一样，我们把对称表达式和求和表达式看成广义量词，并把它们和全称量化联系起来。不过，我们的量词取宽辖域，无须寄生，也就避开了 Barker 对全称量化的非标准解释。

我们借助熟悉的量词提升框架来介绍这些分析。我们把这个框架说得更精确些，把它当作类型逻辑语法的一个不那么形式化的版本。

=== 版本

当前版本为 2015 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/NLsame.pdf")[`NLsame.pdf`]（213K） \
论文发表于 ESSLLI 2015 专题讨论会 Empirical Advances in Categorial Grammar（CG2015）的论文集。会议于 2015 年 8 月 10 至 14 日在西班牙巴塞罗那举行。

#link("https://okmij.org/ftp/gengo/NLsame-talk.pdf")[`NLsame-talk.pdf`]（218K） \
2015 年 8 月 14 日在 CG2015 专题讨论会上所作报告的幻灯片，附注解。

== 静态的正统一阶逻辑中的回指

本文演示如何在正统的一阶谓词逻辑里，用完全标准的语法和语义来表示代词回指。具体地说，我们说明如何在平常的逻辑公式中表示指代尚未确定的代词，随后又如何把确定下来的指代关系记录下来（加上索引）。我们的方案是静态的，采用简单类型，力求用最少的手段，量化、约束和辖域都一如传统。用的只是 20 世纪 20 年代的逻辑，既适用于经典逻辑也适用于直觉主义逻辑——特别是，蕴涵照原样处理。我们的灵感来自直觉主义 Skolem 化，而且在很大程度上依靠它。

我们以句内和句间的代词回指、约束变项回指、条件式的驴子句、带关系从句的驴子句、带比例量词的驴子句，以及量化从属为例，演示这个方法。

这个方法旨在把语用上的考虑从意义的组合中分离出来：无须事先标好索引，也无论语境如何，都能逐个短语、逐个小句地把句法结构映到表示意义的逻辑公式上。代词指代的消解留给下一步的语用分析，在所得公式的基础上进行。虽然把标索引的事交给了语用学，逻辑公式却会制约索引的标法，既能帮助消解，又能作出预测，指出哪些词不能充当先行词。

=== 参考文献

#link("https://okmij.org/ftp/gengo/new-PLA-talk.pdf")[`new-PLA-talk.pdf`]（181K） \
2025 年 11 月 29 日在日本名古屋举行的 LENLS 21 上所作报告的幻灯片。

== 两种风格的语义分析：证明搜索与计算

语义分析的目的之一是理解，即弄清一句话的意义。分析的对象通常是这句话的某种或多或少抽象了的形式，其中撇开了读音和书写上的种种特性，往往还撇开了变格、变位等等。把这叫作 “spellout” 也未尝不可，不过我们这里还是叫它“抽象形式”。找到恰当的抽象层次是难题之一。

大体上看，可以辨出两种分析的观点。一种是证明搜索：在一个逻辑系统里构造一个推导，使其结论和话语的抽象形式有直接关系。成功地找到了推导，就当作是这句话合乎语法的证据。再从推导中读出意义来。证明搜索的观点在类型逻辑语法中表露无遗，也是一般的范畴语法的基础。把句法分析看作演绎的确很有吸引力，能让人洞悉其中的逻辑。然而，要刻画所有可能的推导所成的空间，往往很难。很难看出，凡是能推导的，说这门母语的人就会认为合乎语法，而凡是他们认为合乎语法的，也都推导得出。要作出否定的预测尤其困难：要证明对某个特定的句子，无论我们怎么费心去构造，确实都不可能有推导。

另一种观点，单中杰在他那几篇论语言副作用的论文里阐述得最为清楚。（话语表示理论（DRT）也属这一脉。）这种观点的出发点是计算而非证明：把原句看成一个程序，它把意义计算出来，结果是一个逻辑公式。像任何程序一样，它也可能失败：引发“异常”，或是还没算出任何结果就停了下来。这样，从计算的观点看，意义是一个过程的结果，这个过程大致是确定性的，本来就有偏性，通常有精确的规约，往往还能机械地执行。正因为是一个算法过程，说它和“现实生活”有关、有生理上的依据，也就颇有几分可信。缺点是，计算过程很死板。况且人又太容易陷进细节里去（控制操作符、单子的实现等等）。本工作从计算的观点出发，力图提高它的抽象层次，略去实现细节，添上“恰到好处”的灵活性。

=== 版本

当前版本为 2016 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/applicative-symantics/AACG1.pdf")[`AACG1.pdf`]（263K） \
Applicative Abstract Categorial Grammars in Full Swing \
发表于 LENLS 2015 论文集，Springer 的 Lecture Notes in Artificial Intelligence 10091，第 66–78 页，2017 年。 \
上文摘自这篇论文的引言。末尾暗示的那种更抽象的计算方法，后来终于发展成了#link("https://okmij.org/ftp/gengo/transformational-semantics/")[变换语义（TS）]。

== Continuation 层级与量词辖域

我们给出一个直接按组合方式进行的、由类型引导的分析，处理量词歧义、辖域岛、取宽辖域的不定名词短语和逆向联结。它以 Danvy 和 Filinski 的 continuation 层级为基础，语义组合规则是确定性的，由显性句法的形成规则#emph[唯一地]决定。于是，无论量词出现在主语、宾语、嵌入的名词短语还是嵌入的小句中，我们都有了一种组合的、统一而简约的处理办法，无须借助逻辑形式（Logical Forms）、Cooper 存储、类型转换或其他临时想出来的机制。

为了把 continuation 层级和量化安全地结合起来，我们赋予一些常用的非形式化手段以精确的逻辑含义，譬如选取一个变量再把它约束起来。变量名由类型推断来确定，“未受约束的语迹”就此绝迹。

在我们的分析里，量词歧义的根源只有一个，就是量词一词多义，或者说有几种不同的强度。借助 continuation 层级，可以给量词指派强度，由此决定它们的辖域。不定词和全称量词在辖域上的表现之所以不同，是因为相应的词项被赋予了不同的强度。介词短语（PP）和嵌入的小句与主句一样，都给其中的量词划定了辖域。不过，与主句不同，它们所划的界只管到层级中的某一级，级别更高的量词就能越出去，取得更宽的辖域。强度和岛这样相互作用，便解释了复杂的量词辖域现象。

我们给出一种节省的“直接风格”，也就是按需使用 continuation 层级。这样，不带量词的词项和短语就能保留原来简单的、未经提升的类型。

与单中杰的合作研究。

=== 版本

当前版本为 2014 年。

=== 参考文献

#link("https://okmij.org/ftp/gengo/inverse-scope.pdf")[`inverse-scope.pdf`]（380K） \
论文作为一章收入 Formal Approaches to Semantics and Pragmatics: Japanese and Beyond（E. McCready、K. Yabushita 和 K. Yoshimoto 编），列入 Studies in Linguistics and Philosophy 丛书。 \
Springer Netherlands, 2014, pp. 105-134. \
#link("http://dx.doi.org/10.1007/978-94-017-8813-7_6")[doi:10.1007/978-94-017-8813-7_6]

#link("https://okmij.org/ftp/gengo/QuanCPS.hs")[`QuanCPS.hs`]（24K） \
随文所附的源代码，可用来验证论文所述的分析，计算指称。 \
代码用 Haskell 写成，采用 tagless-final 风格。

== 讲给计算机科学家听的 Lambek 文法

Lambek 演算和 Lambek 文法虽有坚实的逻辑基础，Lambek 演算还是第一个对资源敏感的演算，比线性逻辑早提出了 30 年，计算机科学的课上却很少讲到它们。论起做文法来，Lambek 文法还比大家熟悉的上下文无关文法（CFG）“好”一些（词汇化了）。顺便一提，AB 文法（Lambek 文法的一个特例）提出得#emph[比 CFG 还早]。

这个报告一半是讲 AB 文法和 Lambek 文法的教程，既交代出处，也培养直观：用算术来描述句法。我们把 AB 文法和 Lambek 文法同 CFG 联系起来，邀大家换个（在计算机科学里）不大有人采用的角度来看文法。

报告的第二部分讲 Chomsky 的一个猜想：Lambek 文法和上下文无关文法等价。我们从直观上来说明，为什么过了 30 年这个问题才解决，最后发现关键又在哪里。解决了这个问题的就是著名的 Pentus 结果，它证明了弱等价。接着我们从一个很不一样的立场出发，证明只消加一个合理的限制（看来至少自然语言满足这个限制），Lambek 文法就同 CFG #emph[强]等价。

=== 参考文献

#link("https://okmij.org/ftp/gengo/LambekCFG-talk.pdf")[`LambekCFG-talk.pdf`]（3682K） \
报告 Lambek Grammars and a New Look to Context-Free Grammars 的幻灯片。这个半教程式的报告是在 AiDL 2022 专题讨论会上作的，2022 年 5 月 11 日，京都。

== Applicative 抽象范畴语法

我们介绍一种描述语法和语义的形式系统——Applicative 抽象范畴语法（AACG）。它以函数式程序设计中的几项新技术为基础：applicative functor、分阶段的语言和有类型语言的 final 嵌入（typed final language embeddings）。AACG 是抽象范畴语法（ACG）的推广。它保留了 ACG 作为语法形式系统的好处，又使得种种语义理论都能方便地表达出来。

我们用 AACG 这个形式系统统一地表述了 Potts 对表情达意成分（expressives）的分析、用动态逻辑对回指的解释，以及用 continuation 塔处理量词强度、量词歧义和辖域岛的办法。若要在 ACG 里做这些分析，就得有所妥协，句法分析的复杂度也跟着大涨，有些分析甚至根本做不了。AACG 带来了模块性和可扩展性：各自独立发展出来的对表情达意成分和量化名词短语（QNP）的分析，原样拿来就可以计算两种成分兼有的句子的真值条件。AACG 给了我们看待语言副作用的另一个角度。它表明，不仅意义是组合的，变换也是组合的。

在后续的论文里，我们让 AACG 好好地显了一番身手，以范围相当广的一组分析来说明它的表达能力，以及它能作出的肯定和否定两方面的预测。这里面有带性别标记的代词、量词歧义、辖域岛和约束、交叉（crossover）、话题化。这些分析，用 ACG 大多还没人试过。

和 ACG 里一样，句子的表层形式、抽象形式（tecto-form）和意义，都统一地表示成有类型的项，或者说树。把一系列基本的、确定性的、但一般是偏的变换复合起来，应用于抽象形式，就得到句子的意义。这些树变换用有类型的 lambda 演算精确地规定，能够机械地执行。AACG 的严谨让我们很容易直接用 Coq、Haskell、Grammatical Framework 等来实现它。把 AACG 看作变换语法的再生也未尝不可，只是这里的表层结构还包括表示意义的逻辑公式，变换也有了精确的描述，写成了实实在在的程序，不再用英语叙述。

我们确实把 AACG 实现成了一台“语义计算器”，这台计算器就是平常用的 Haskell 解释器。用它可以交互地写出语言学家看得懂的语法推导，看到推导产出的串、推断出的类型和计算出的真值条件。我们很容易给语言片段添上更多的词项和操作符，试验语义映射的种种组装办法。有了机械化的手段，语义学家就可以试验更多、更复杂的例子，使对语义理论的实证检验更广泛、更有条理、更系统。

=== 版本

当前版本为 2015 年 11 月。

=== 参考文献

AACG 经过简化、打磨和进一步的发展，成了#link("https://okmij.org/ftp/gengo/transformational-semantics/")[变换语义]。

#link("https://okmij.org/ftp/gengo/applicative-symantics/AACG.pdf")[`AACG.pdf`]（277K） \
论文发表于 NLCS'15: Third Workshop on Natural Language and Computer Science 的论文集 \
#link("http://www.easychair.org/publications/?page=1013557584")[EPiC Volume 32, pp. 29-38, 2015]

#link("https://okmij.org/ftp/gengo/applicative-symantics/AACG1.pdf")[`AACG1.pdf`]（263K） \
后续论文，在 LENLS 2015: Logic and Engineering of Natural Language Semantics 上报告。

#link("https://okmij.org/ftp/gengo/applicative-symantics/Abstract.hs")[`Abstract.hs`]（11K） \
Abstract 语言的定义和它到表层“句法”的映射 \
我们先为一个小片段定义 Abstract，后来又加入了句子合取、回指、量词、代词、虚词等。

#link("https://okmij.org/ftp/gengo/applicative-symantics/Logic.hs")[`Logic.hs`]（6K） \
表示意义的语言：一阶谓词逻辑

#link("https://okmij.org/ftp/gengo/applicative-symantics/SemTr.hs")[`SemTr.hs`]（26K） \
句法与语义的接口 \
我们为那个小片段演示了这个接口，又演示了怎么#emph[模块化地]把它扩展到表情达意成分和两个层次的量化。我们举例说明了怎样分成多个阶段，以组合的方式把 Abstract 一步步重写成意义。

#link("https://okmij.org/ftp/gengo/applicative-symantics/Applicatives.hs")[`Applicatives.hs`]（3K） \
标准的 CPS 和 State applicative，原本可以定义在标准的 applicative 库里

#link("https://okmij.org/ftp/gengo/CAG-talk.pdf")[`CAG-talk.pdf`]（168K） \
在第三届 CAuLD 专题讨论会 Logical Methods for Discourse 上所作报告的幻灯片，附注解。2009 年 12 月 15 日，法国南锡。

#link("http://www.loria.fr/equipes/calligramme/acg/") \
抽象范畴语法主页

== 典型的成分与非典型的并列：范畴语法的一个简单解释

我们给标准的非结合 Lambek 演算稍作变动，配上一个稍稍不标准却又很传统的语义解释。这样一来，竟能既保留短语结构成分，又把种种非典型的并列直接而统一地表达出来。照我们的分析，非典型的并列看上去也一样典型。用范畴语法来分析，往往很难处理空缺（gapping），我们分析起来却和普通的宾语并列一模一样。此外，这个演算还能统一处理任意位置上的量化、量词歧义和辖域岛。并列短语里出现的量词可以取窄辖域，也可以取宽辖域，空缺结构里的情态助动词也是如此。用这个演算，我们给这两种现象都作出了看来再简单不过的解释。

这个演算让我们能用类型来表达标准的隐性移位和类似回指的指代（相当于显性移位），也能描述上下文如何阻止这些移位。

=== 版本

当前版本为 2014 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/NL.pdf")[`NL.pdf`]（269K） \
扩充后的文章 \
稍短一点的论文发表于 LENLS 11（International Workshop on Logic and Engineering of Natural Language Semantics）的论文集。2014 年 11 月 22 至 24 日，日本，第 138–151 页。

#link("https://okmij.org/ftp/gengo/lenls-talk.pdf")[`lenls-talk.pdf`]（216K） \
在 LENLS 11 上所作报告的幻灯片，附注解。2014 年 11 月 23 日，日本庆应义塾大学。

#link("https://okmij.org/ftp/gengo/HOCCG.hs")[`HOCCG.hs`]（28K） \
随文的源代码，供核验论文中所作的分析 \
这份代码检查 NL 推导，算出表示相应句子意义的逻辑公式。代码用 Haskell 以 tagless-final 风格写成。

== 以“通过求值来编译”作为句法与语义的接口

我们把自然语言短语同它的意义之间的关系看作两阶段的变换。第一步是 elaboration，把源语言短语，也就是用具体句法写成的自然语言短语，变换成一个中间语言的项。这一步是句法上的事，涉及句法分析、去掉屈折变化，等等。然后把中间语言确定性地编译到 Church 的简单类型论（STT）。我们就把所得的 STT 公式当作原来那个源语言短语的指称，也就是它的意义。

我们用归约规则来规定怎样把中间语言编译到 STT 指称。可见，中间语言就是（按名调用的）lambda 演算，常量是 STT 公式。要把一个中间语言的项#emph[编译]成它的 STT 指称，我们只消对这个项#emph[求值]。编译并不总是组合的：所谓辖域表达式，看到或听到它们的地方，和它们贡献意义的地方并不相同。辖域现象包括广义量化、wh 短语、话题化、焦点、回指和约束。为了解释这些现象，我们的中间语言里有控制操作符 shift 和 reset。这样，我们就能改进以往基于 continuation 的种种分析：量化、约束、疑问词移位和原位的 wh 疑问句、wh 疑问句里的约束，以及优越性效应（superiority）。

中间语言的项并不总能求出 STT 指称来：求值可能会卡住。这时，我们就认为相应的源语言短语不合语法。我们引入一个类型系统，划出这样一批中间语言的项，对它们求值就一定能得到指称。于是，项是否为良类型就成了判别是否合语法的另一个准则。可定型性有个可归约性所没有的好处：单个短语也用得上，无须拿到整个句子。我们的主要结果是，要正确预测带有话题化的 wh 疑问句里的优越性效应和约束，又不借助 thunk 或类型提升，从而保持分析的统一性，定型和按名调用两者缺一不可。

=== 版本

当前版本为 2008 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/gengo-side-effects-cbn.pdf")[`gengo-side-effects-cbn.pdf`]（161K） \
Call-by-name linguistic side effects \
ESSLLI 2008 Workshop on Symmetric calculi and Ludics for the semantic interpretation，2008 年 8 月 4 至 7 日，德国汉堡。

#link("https://okmij.org/ftp/gengo/gengo-cbn-talk.pdf")[`gengo-cbn-talk.pdf`]（224K） \
在这次研讨会上作的报告，2008 年 8 月 6 日，德国汉堡。

#link("https://okmij.org/ftp/gengo/gengo-side-effects-cbn.elf")[`gengo-side-effects-cbn.elf`]（19K） \
完整代码，包含论文里所作的全部分析

#link("https://okmij.org/ftp/continuations/index.html#cbn-shift")[按名调用的有类型 shift/reset 演算] \
我们的中间语言

== 报告：计算机科学和语言学中的定界 continuation

我们详细介绍定界 continuation——部分上下文的意义——并指出在多进程处理、事务和非确定性计算里，哪些地方能见到它们。简略地谈过定界 continuation 的形式系统和逻辑之后，我们集中讲两种特别的用法：放置和取回多个上下文标记（动态绑定、回指），以及元程序设计（生成代码、生成疑问句和疑问小句的指称）。

- 定界 continuation
  - continuation 是求值上下文的意义
  - 控制效应：操作系统中的进程调度
  - 把控制效应看作调试
  - 控制操作符 shift 和 reset
- 查看栈
  - 回指和上下文标记
  - 好几个代词，好几个标记
  - 能指代很远处的先行词的代词
- 来来回回地跳转，生成句子、生成意义
  - 把自然语言的句子看作算出指称的计算机程序
  - 生成疑问句的指称
- CPS 和类型
  - CPS 入门。CPS 和双重否定
  - CPS 转换中的回答类型

与单中杰的合作研究。

=== 版本

当前版本为 2007 年 12 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/gengo/delimcc-tohoku-talk-notes.pdf")[`delimcc-tohoku-talk-notes.pdf`]（246K） \
#link("https://okmij.org/ftp/gengo/delimcc-tohoku-talk.pdf")[`delimcc-tohoku-talk.pdf`]（166K） \
附注解和不附注解的幻灯片 \
2007 年 12 月 4 日在日本仙台东北大学语言、脑与认知研究中心所作报告的幻灯片和讲稿。
