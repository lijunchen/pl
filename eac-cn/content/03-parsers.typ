#import "../common.typ": *
#import "figures/ch03.typ" as figs

= 第 3 章　语法分析器

#ch-abstract([
  语法分析器的任务是判断输入程序（表示为词法分析器产生的已分类单词流）是不是程序设计语言的合法句子。为此，语法分析器试图在描述该语言的文法中为输入程序构建一个推导。

  本章介绍用上下文无关文法描述程序设计语言的语法，讲述自顶向下和自底向上两类语法分析技术以及如何自动构造这两类语法分析器，最后探讨构造语法分析器时出现的一些实际问题。
], [
  语法分析（Parsing），文法（Grammar），LL(1)，LR(1)，递归下降（Recursive Descent）
])

== 3.1　引言

语法分析是编译器前端的第二个阶段。语法分析器处理的是经词法分析器切分为词法单元（token）的程序；它看到的是单词流，每个单词都标有语法类别（类似于自然语言中的词性）。语法分析器为程序推导出语法结构，把单词纳入源语言的文法模型。如果判定输入流是合法程序，语法分析器就为程序构造一个具体的模型，即一种中间表示，供编译器其余部分使用；如果发现错误，就向用户报告问题及其位置。

语法分析与扫描（词法分析）颇为相似。与扫描一样，语法分析也得到了广泛的研究，现代语法分析器就建立在这一理论基础之上。速度至关重要；我们要学的所有技术，运行时间都与程序及其表示的规模成正比。低层的实现细节同样影响性能，扫描中的那些实现权衡在语法分析中也会出现。本章的技术既适用于表驱动的语法分析器，也适用于直接编码的和手写的语法分析器。词法分析器常常是手写的；语法分析器则不同，工具生成的比手写的更常见。

==== 概念路线图

语法分析器的首要任务是判定输入程序是不是源语言中语法合法的句子。要构造能回答这个问题的语法分析器，我们既需要一种描述源语言语法的形式化机制，也需要一种系统的方法，判定一个字符串是否属于这样形式化描述的语言。只要把源语言限制在一类称为上下文无关语言的语言之内，就可以保证有高效的算法回答成员判定问题。上下文无关文法（CFG）就是描述上下文无关语言的记法。

人们已经提出了许多解决 CFG 成员判定问题的算法。本章考察两种截然不同的方法：自顶向下语法分析与自底向上语法分析。这两种语法分析器的思路和构造差别很大，但都能处理一大类文法，足以涵盖现代语言中的大多数程序设计语言构造。同样重要的是，编译器编写者手头有大量现成的工具，可以帮助构建自顶向下或自底向上的语法分析器。本章既探讨这两类语法分析技术，也介绍自动构造语法分析器的方法。

==== 概览

编译器的语法分析器主要负责识别语法，即判定所编译的程序是不是该语言语法模型中的合法句子。这个模型用形式文法 $G$ 表达；如果单词串 $s$ 属于 $G$ 定义的语言，我们就说 $G$ 推导出 $s$。对于单词流 $s$ 和文法 $G$，语法分析器试图构造性地证明 $s$ 能在 $G$ 中推导出来，这个过程称为#it[语法分析];（parsing）。

#margin-term([语法分析（Parsing）], [给定单词流 $s$ 和文法 $G$，在 $G$ 中找出能够生成 $s$ 的一个推导。])

语法分析算法大致分为两类。自顶向下语法分析器每一步都预测下一个单词，试图把输入流与文法的产生式匹配起来。对于一类受限的文法，这种预测既准确又高效。第 3.3 节探讨自顶向下语法分析器的原理和构造技术，包括递归下降语法分析器与 LL(1) 语法分析器的构造。自底向上语法分析器则从低层的细节，即实际的单词序列出发，不断积累上下文信息，直到推导变得明朗。同样，有一类受限的文法可以生成高效的自底向上语法分析器。第 3.4 节考察一种具体的自底向上语法分析器，即表驱动的 LR(1) 语法分析器，以及生成这类高效语法分析器的技术。本章最后几节探讨构造语法分析器时出现的一些实际问题。

#margin-term([递归下降语法分析器（Recursive-descent parsers）], [手写的自顶向下语法分析器，可以写得紧凑而高效。])

#margin-term([LL(1) 语法分析器（LL(1) parsers）], [表驱动的自顶向下语法分析器，能识别的文法类涵盖了绝大多数重要的程序设计语言特性。])

#margin-term([LR(1) 语法分析器（LR(1) parsers）], [表驱动的自底向上语法分析器，能识别的文法类比 LL(1) 语法分析器更大。])

==== 略谈“时间”

语法分析器的设计、构建与使用横跨编译过程的各个时间段。在#it[设计时];（design time），编译器编写者选定语法分析方法和工具，再按所选工具的输入格式为源语言写出 CFG。

在#it[构建时];（build time），编译器编写者的开发工具构建出可执行的语法分析器。手写的语法分析器直接编译；工具生成的语法分析器，构建过程要调用语法分析器生成器，由 CFG 及其标注生成语法分析器，再编译生成的代码，得到可执行的语法分析器。

最后，在#it[编译时];（compile time），语法分析器分析经词法分析器切分为词法单元的源程序。它把已分类的单词流映射到 CFG 上，找出源程序与 CFG 不相符的地方（如果有的话）。如果输入程序正确，它就生成供编译器其余部分使用的中间表示；如果输入有错，就向程序员报告这些错误。

== 3.2　表达语法

语法分析器的任务是判定单词流是否符合源语言的语法。这句话隐含着一个前提：我们能够描述语法，并能检查它。要真正做到这一点，就需要一种记法，用来描述人们编写计算机程序所用语言的语法。第 2 章已经用过一种这样的记法，即正则表达式（RE）。RE 为描述有限类型的语法提供了简洁的记法，由 RE 描述可以导出高效的识别器。遗憾的是，RE 的表达能力不足以刻画大多数程序设计语言的完整语法。

绝大多数程序设计语言的语法都用 CFG 来表达。本节介绍 CFG，探讨如何用它们检查语法，说明如何把含义编码在语法与结构之中，最后引出后面各节高效语法分析技术背后的核心思想。

=== 3.2.1　为何不用正则表达式？

为了引出 CFG，考虑这样一个问题：识别由变量名和运算符 `+`、`-`、`×`、`÷` 组成的代数表达式。我们可以把“name”（变量名）定义为匹配正则表达式 $[a dots.h z]([a dots.h z] bar [0 dots.h 9])^*$ 的任意字符串，这是 Algol 标识符的一个全小写的简化版本。于是表达式可以定义为：

#align(center)[
  $[a dots.h z]([a dots.h z] bar [0 dots.h 9])^* ((+ bar - bar times bar div) [a dots.h z]([a dots.h z] bar [0 dots.h 9])^*)^*$
]

这个 RE 能匹配“#tt("a + b × c")”和“#tt("e ÷ f × g")”，但它完全没有运算符优先级的概念：在“#tt("a + b × c")”中，`+` 和 `×` 哪个先算？代数的标准规则规定 `×` 和 `÷` 的优先级高于 `+` 和 `-`。要指定别的求值顺序，通常的代数记法使用圆括号。

能不能在表达式的 RE 中，凡是圆括号可以合法出现的地方都加上圆括号？表达式可以以 #underline[#tt("(")] 开头，所以 RE 需要一个可选的开头 #underline[#tt("(")]；同样，它也需要一个可选的结尾 #underline[#tt(")")]。

#margin-note[我们给 #underline[#tt("(")] 和 #underline[#tt(")")] 加下划线，以便在视觉上与正则表达式中用于分组的 `(` 和 `)` 区分开。]

#align(center)[
  $\(#box[#underline[#tt("(")]] bar epsilon.alt\) [a dots.h z]([a dots.h z] bar [0 dots.h 9])^*$ \
  $((+ bar - bar times bar div) [a dots.h z]([a dots.h z] bar [0 dots.h 9])^*)^* \(#box[#underline[#tt(")")]] bar epsilon.alt\)$
]

这个 RE 能生成整个用括号括起来的表达式，却不能生成内部用括号标明优先级的表达式。内部的 #underline[#tt("(")] 都出现在变量名之前，内部的 #underline[#tt(")")] 都出现在变量名之后，由此我们想到下面这个 RE：

#align(center)[
  $#box[#underline[#tt("(")]]^* [a dots.h z]([a dots.h z] bar [0 dots.h 9])^* #box[#underline[#tt(")")]]^*$ \
  $((+ bar - bar times bar div) #box[#underline[#tt("(")]]^* [a dots.h z]([a dots.h z] bar [0 dots.h 9])^* #box[#underline[#tt(")")]]^*)^*$
]

这个 RE 既能匹配“#tt("a + b × c")”，也能匹配“#tt("( a + b ) × c")”，凡是由变量名和这四个运算符组成、括号配对正确的表达式，它都能匹配。不幸的是，它也会匹配许多语法错误的表达式，例如“#tt("a + ( b × c")”和“#tt("a + b ) × c )")”。事实上，我们根本写不出一个恰好匹配所有括号配平的表达式的 RE。（成对出现的构造，如 `begin` 与 `end`、`then` 与 `else`，在大多数程序设计语言中都很重要。）

无法匹配成对的定界符，无论是 #underline[#tt("(")] #underline[#tt(")")]、#underline[#tt("{")] #underline[#tt("}")] 还是 `begin` 与 `end`，是正则表达式的根本局限：相应的识别器只有有限个状态，没法计数。语言 $#box[#underline[#tt("(")]]^n #box[#underline[#tt(")")]]^n$ 不是正则的。从原理上说，DFA 就无法计数。它很适合刻画微语法（microsyntax），却不适合描述某些重要的程序设计语言特性。

#margin-note[$a^n b^n$ 是自动机理论教学中用来讲授泵引理的经典例子。]

=== 3.2.2　上下文无关文法

#margin-term([上下文无关文法（Context-free grammar）], [对于语言 $L$，其上下文无关文法（CFG）定义了在 $L$ 中合法的符号串集合。])

要描述程序设计语言的语法，我们需要一种比正则表达式更强、又仍能导出高效识别器的记法。

#digression([巴科斯-诺尔范式（Backus-Naur Form）], [
  计算机科学家用来表示上下文无关文法的传统记法称为#it[巴科斯-诺尔范式];（Backus-Naur form），简称 BNF。在 BNF 中，非终结符用尖括号括起来，如 $chevron.l sans("SheepNoise") chevron.r$；终结符则加下划线，如 #underline[#tt("baa")]；符号 `::=` 意为“推导出”，符号 `|` 意为“也可推导出”。用 BNF 写出羊叫声文法，结果为：

  #align(center, table(
    columns: (auto, auto, auto),
    align: (left, center, left),
    stroke: none,
    inset: (x: 0.45em, y: 0.2em),
    [$chevron.l sans("SheepNoise") chevron.r$], [`::=`], [#underline[#tt("baa")] $chevron.l sans("SheepNoise") chevron.r$],
    [], [`|`], [#underline[#tt("baa")]],
  ))

  BNF 起源于 20 世纪 50 年代末至 60 年代初 \[282\]。之所以采用尖括号、下划线、`::=` 和 `|` 这些语法约定，是因为当时编译器编写者能用的排版手段非常有限（例如可参阅 David Gries 的著作《数字计算机的编译器构造》（#it[Compiler Construction for Digital Computers]）\[181\]）。

  本书通篇采用一种在排版上改良过的 BNF。非终结符用倾斜的无衬线字体排印（中文版在正文与文法中用斜体）；终结符用等宽字体排印。字体的差别不易看出时（例如 #tt(")")），我们还给字符加下划线，记作 #underline[#tt(")")]。我们用符号 $arrow.r$ 表示“推导出”，用 `|` 表示“也可推导出”。
])

传统的解决办法是使用 CFG。好在 CFG 有许多很大的子类具有良好的性质，能够导出高效的识别器。

#margin-term([产生式（Production）], [CFG 中的每一条规则都称为一条#it[产生式];。])

#margin-term([句子（Sentence）], [可以由文法规则推导出的符号串。])

CFG $G$ 是一组描述如何构成句子的规则，即#it[产生式];（production）。能由 $G$ 推导出的句子的集合称为 $G$ 定义的语言，记作 $L(G)$。所有 CFG 所能定义的语言组成上下文无关语言类。举个例子，考虑下面的文法，我们称之为 $italic("SN")$：

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.5em, y: 0.25em),
  fill: (x, y) => if x == 0 { luma(90%) } else { none },
  [1], [#it[SheepNoise]], [$arrow.r$], [`baa` #it[SheepNoise]],
  [2], [], [$bar$], [`baa`],
))

第一条规则（产生式）读作：“#it[SheepNoise] 可以推导出单词 `baa` 后跟另一个 #it[SheepNoise]。”这里的 #it[SheepNoise] 是语法变量，代表能由该文法推导出的字符串集合。我们把这种语法变量称为#it[非终结符];（nonterminal symbol）。语言中的每个单词（如 `baa`）是文法的#it[终结符];（terminal symbol）。第二条规则读作：“#it[SheepNoise] 也可以推导出单词 `baa`。”

#margin-term([非终结符（Nonterminal symbol）], [在文法产生式中使用的语法变量。])

#margin-term([终结符（Terminal symbol）], [可以出现在句子中的单词。

每个单词由一个词素及其语法类别组成。单词在文法中以其语法类别来表示。])

要理解文法 $italic("SN")$ 与语言 $L(italic("SN"))$ 的关系，需要说明如何运用 $italic("SN")$ 的规则推导出 $L(italic("SN"))$ 中的句子。首先必须确定 $italic("SN")$ 的开始符号，它代表 $L(italic("SN"))$ 中所有字符串的集合。

#digression([上下文无关文法], [
  形式上，一个上下文无关文法 $G$ 是一个四元组 $(T, italic("NT"), S, P)$，其中：

  #table(
    columns: (auto, 1fr),
    align: (left, left),
    stroke: none,
    inset: (x: 0.45em, y: 0.3em),
    [$T$], [是语言 $L(G)$ 的终结符（即单词）的集合。终结符对应于词法分析器返回的语法类别。],
    [$italic("NT")$], [是非终结符的集合，即为了在 $G$ 的产生式中提供抽象与结构而引入的语法变量。],
    [$S$], [是指定为文法#it[开始符号];（start symbol）或#it[目标符号];（goal symbol）的非终结符。$S$ 代表 $L(G)$ 中句子的集合。],
    [$P$], [是 $G$ 的产生式（或称重写规则）的集合。$P$ 中的每条规则都形如 $italic("NT") arrow.r (T union italic("NT"))^+$，即把一个非终结符替换为由一个或多个文法符号组成的串。],
  )

  集合 $T$ 和 $italic("NT")$ 可以直接从产生式中得出。开始符号可能一目了然（如 #it[SheepNoise] 文法），也可能并不明显，例如下面这个文法：

  #align(center, table(
    columns: (auto, auto, auto, 2em, auto, auto, auto),
    align: (left, center, left, center, left, center, left),
    stroke: none,
    inset: (x: 0.4em, y: 0.2em),
    [#it[Paren]], [$arrow.r$], [#underline[#tt("(")] #it[Bracket] #underline[#tt(")")]], [], [#it[Bracket]], [$arrow.r$], [#underline[#tt("[")] #it[Paren] #underline[#tt("]")]],
    [], [$bar$], [#underline[#tt("(")] #underline[#tt(")")]], [], [], [$bar$], [#underline[#tt("[")] #underline[#tt("]")]],
  ))

  这时，开始符号的选择决定了最外层括号的类型。从 #it[Paren] 开始，最外层括号一定是圆括号；从 #it[Bracket] 开始，最外层一定是方括号。要两者都允许，编译器编写者可以引入一个新的非终结符 $S$ 以及两条产生式 $S arrow.r #it[Paren] bar #it[Bracket]$。

  有些处理文法的工具要求 $S$ 不出现在任何产生式的右部，以便识别 $S$。
])

因此，开始符号不能是语言中的单词，而必须是为了给语言增添结构与抽象而引入的某个非终结符。$italic("SN")$ 只有一个非终结符，所以 #it[SheepNoise] 就是开始符号。

要推导一个句子，我们从只含开始符号的原型串（prototype string）出发，反复执行下面的过程：(1) 在原型串中选一个非终结符 $alpha$；(2) 选一条文法规则 $alpha arrow.r beta$；(3) 用 $beta$ 重写 $alpha$。原型串中只剩终结符时，推导终止，此时原型串已被重写为该语言的一个句子。

#margin-term([推导（Derivation）], [从文法的开始符号出发、以语言的一个句子结束的一串重写步骤。])

推导的每一步，原型串都是终结符和非终结符组成的序列。这样的串作为合法推导中的一步出现时，称为#it[句型];（sentential form）。任何句型都能从开始符号经零步或多步推导出来；反过来，从任何句型出发，都能经零步或多步推导出一个合法句子。因此，如果从 #it[SheepNoise] 开始，用这两条规则接连重写，那么每一步得到的串都是句型。到串中只剩终结符时，它就是 $L(italic("SN"))$ 中的句子。

#margin-term([句型（Sentential form）], [作为合法推导中某一步出现的符号串。])

要在 $italic("SN")$ 中推导一个句子，我们从只含一个符号 #it[SheepNoise] 的串出发。可以用规则 1 或规则 2 重写 #it[SheepNoise]。如果用规则 2，串就变成 `baa`，无法再重写；这次重写表明 `baa` 是 $L(italic("SN"))$ 中的合法句子。另一种选择是用规则 1 重写初始串，得到含两个符号的串 `baa` #it[SheepNoise]。其中还剩一个非终结符；用规则 2 重写它，得到 `baa baa`，这也是 $L(italic("SN"))$ 中的句子。这些推导可以写成表格：

#panels(
  cols: 2,
  [
    #table(
      columns: (auto, auto),
      align: (center, left),
      stroke: none,
      inset: (x: 0.65em, y: 0.25em),
      fill: (_, y) => if y == 0 { luma(86%) } else { none },
      table.header([*规则*], [*句型*]),
      [], [#it[SheepNoise]],
      [2], [`baa`],
    )
    使用规则 2 进行重写
  ],
  [
    #table(
      columns: (auto, auto),
      align: (center, left),
      stroke: none,
      inset: (x: 0.65em, y: 0.25em),
      fill: (_, y) => if y == 0 { luma(86%) } else { none },
      table.header([*规则*], [*句型*]),
      [], [#it[SheepNoise]],
      [1], [`baa` #it[SheepNoise]],
      [2], [`baa baa`],
    )
    先使用规则 1 再使用规则 2 进行重写
  ],
)

为了记法上的方便，我们用 $scripts(arrow.r)^+$ 表示“经一步或多步推导出”。因此，$#it[SheepNoise] scripts(arrow.r)^+ #tt("baa")$，且 $#it[SheepNoise] scripts(arrow.r)^+ #tt("baa baa")$。

规则 1 使句型变长，规则 2 消去非终结符 #it[SheepNoise]。（句型中的 #it[SheepNoise] 永远不会超过一个。）$italic("SN")$ 中的所有推导都是先用零次或多次规则 1，最后用一次规则 2。连用 $k$ 次规则 1 再用规则 2，生成含 $k + 1$ 个 `baa` 的字符串。

注意，$L(italic("SN"))$ 也可以用正则表达式写作 $(#tt("baa"))^+$。$L(italic("SN"))$ 是#it[正则语言];（regular language），属于 CFG 中能用正则表达式描述的那一部分（参见原书第 135 页的“上下文无关文法的分类”）。

=== 3.2.3　更复杂的例子

#it[SheepNoise] 文法太简单，展现不出 CFG 的表达能力与复杂性。我们回到那个暴露 RE 局限的例子：带圆括号的表达式语言。

#align(center, table(
  columns: (auto, auto, auto, auto, 2em, auto, auto, auto, auto),
  align: (center, left, center, left, center, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.24em),
  fill: (x, y) => if (x == 0 and y < 3) or x == 5 { luma(90%) } else { none },
  [1], [#it[Expr]], [$arrow.r$], [#underline[#tt("(")] #it[Expr] #underline[#tt(")")]], [], [4], [#it[Op]], [$arrow.r$], [`+`],
  [2], [], [$bar$], [#it[Expr] #it[Op] #it[Expr]], [], [5], [], [$bar$], [`-`],
  [3], [], [$bar$], [`name`], [], [6], [], [$bar$], [`×`],
  [], [], [], [], [], [7], [], [$bar$], [`÷`],
))

从开始符号 #it[Expr] 出发，这个文法生成两种子项：用规则 1 生成带括号的子项，用规则 2 生成不带括号的普通子项。要生成句子 `(a + b) × c`，可以使用重写序列 $(2, 3, 6, 1, 2, 3, 4, 3)$，如图 3.1(a) 所示。图 3.1(b) 是相应的#it[语法分析树];（parse tree），即推导的图形表示。

#margin-term([语法分析树（Parse tree）], [表示一个推导的图，也称#it[语法树];（syntax tree）。])

这个简单的表达式 CFG 不会生成括号不配对或嵌套不当的句子。只有规则 1 能生成 #underline[#tt("(")]，而它同时生成与之配对的 #underline[#tt(")")]。因此，它生成不了 `a + ( b × c` 或 `a + b ) × c )` 这样的字符串，由这个文法构造的语法分析器也不会接受它们。（第 3.2.1 节中最好的那个 RE 却匹配这两个字符串。）显然，CFG 能描述 RE 无法表达的语法构造。

图 3.1(a) 中 `(a + b) × c` 的推导，每一步都重写剩下的最右边的非终结符。这种系统的做法只是一种选择，也可以有别的选择。一个明显的替代是每一步都重写最左边的非终结符。采用最左的选择，同一个句子会得到不同的推导序列。图 3.1 的 (c) 和 (d) 展示了这个最左推导。

#margin-term([最右推导（Rightmost derivation）], [每一步都重写最右边的非终结符的推导。])

#margin-term([最左推导（Leftmost derivation）], [每一步都重写最左边的非终结符的推导。])

最左推导和最右推导用的是同一组规则，只是应用的顺序不同。语法分析树只表示用了哪些规则，不表示规则的应用顺序，所以这两个推导的语法分析树完全相同。

从编译器的角度看，重要的是 CFG 定义的语言中每个句子都只有唯一的最右（或最左）推导。如果一个句子有多个最右（或最左）推导，那么在推导的某些步骤上，对最右（或最左）非终结符的几种不同重写都能得到同一个句子。如果某个句子有不止一个最右（或最左）推导，这个文法就称为#it[二义文法];（ambiguous grammar）。二义文法可能产生多个推导和多棵语法分析树。

#margin-term([二义性（Ambiguity）], [如果 $L(G)$ 中的某个句子有不止一个最右（或最左）推导，则称文法 $G$ 是#it[二义的];。等价地，如果 $L(G)$ 中的某个句子有不止一棵语法分析树，则 $G$ 是二义的。])

对于二义文法，有些输入会有多种推导、多种含义。程序必须有唯一确定的含义，否则编译器不知道该生成什么代码。因此，二义性是程序设计语言不应有的性质。

#eac-fig("3.1", [`(a + b) × c` 的推导。], panels(
  cols: 2,
  [
    #set text(size: 0.86em)
    #table(
      columns: (auto, auto),
      align: (center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.22em),
      fill: (_, y) => if y == 0 { luma(86%) } else { none },
      table.header([*规则*], [*句型*]),
      [], [#it[Expr]],
      [2], [#it[Expr] #it[Op] #it[Expr]],
      [3], [#it[Expr] #it[Op] `name`],
      [6], [#it[Expr] `× name`],
      [1], [#underline[#tt("(")] #it[Expr] #underline[#tt(")")] `× name`],
      [2], [#underline[#tt("(")] #it[Expr] #it[Op] #it[Expr] #underline[#tt(")")] `× name`],
      [3], [#underline[#tt("(")] #it[Expr] #it[Op] `name` #underline[#tt(")")] `× name`],
      [4], [#underline[#tt("(")] #it[Expr] `+ name` #underline[#tt(")")] `× name`],
      [3], [#underline[#tt("(")] `name + name` #underline[#tt(")")] `× name`],
    )
    (a) `(a + b) × c` 的最右推导
  ],
  [
    #figs.ch03-p1-fig-3-1-b
    (b) 对应的最右语法分析树
  ],
  [
    #set text(size: 0.86em)
    #table(
      columns: (auto, auto),
      align: (center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.22em),
      fill: (_, y) => if y == 0 { luma(86%) } else { none },
      table.header([*规则*], [*句型*]),
      [], [#it[Expr]],
      [2], [#it[Expr] #it[Op] #it[Expr]],
      [1], [#underline[#tt("(")] #it[Expr] #underline[#tt(")")] #it[Op] #it[Expr]],
      [2], [#underline[#tt("(")] #it[Expr] #it[Op] #it[Expr] #underline[#tt(")")] #it[Op] #it[Expr]],
      [3], [#underline[#tt("(")] `name` #it[Op] #it[Expr] #underline[#tt(")")] #it[Op] #it[Expr]],
      [4], [#underline[#tt("(")] `name +` #it[Expr] #underline[#tt(")")] #it[Op] #it[Expr]],
      [3], [#underline[#tt("(")] `name + name` #underline[#tt(")")] #it[Op] #it[Expr]],
      [6], [#underline[#tt("(")] `name + name` #underline[#tt(")")] `×` #it[Expr]],
      [3], [#underline[#tt("(")] `name + name` #underline[#tt(")")] `× name`],
    )
    (c) `(a + b) × c` 的最左推导
  ],
  [
    #figs.ch03-p1-fig-3-1-d
    (d) 对应的最左语法分析树
  ],
))

程序设计语言构造中二义文法的经典例子，是许多类 Algol 语言中的 `if–then–else`。`if–then–else` 的直观文法可能是：

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.5em, y: 0.24em),
  fill: (x, y) => if x == 0 { luma(90%) } else { none },
  [1], [#it[Stmt]], [$arrow.r$], [`if` #it[Expr] `then` #it[Stmt]],
  [2], [], [$bar$], [`if` #it[Expr] `then` #it[Stmt] `else` #it[Stmt]],
  [3], [], [$bar$], [#it[Other]],
))

其中 #it[Other] 代表语句列表中除 `if–then` 和 `if–then–else` 之外的所有其他语句。这个文法表明 `else` 子句是可选的。遗憾的是，句子

#align(center)[
  `if` #it[Expr]#sub[1] `then` `if` #it[Expr]#sub[2] `then` #it[Other]#sub[1] `else` #it[Other]#sub[2]
]

有两个截然不同的最右推导。二者的差别很简单。第一个推导让 #it[Other]#sub[2] 受内层的 `if` 控制，于是当 #it[Expr]#sub[1] 为真且 #it[Expr]#sub[2] 为假时执行 #it[Other]#sub[2]：

#figs.ch03-p1-if-inner

第二个推导把 `else` 子句与第一个 `if` 关联起来，于是只要 #it[Expr]#sub[1] 为假，不论 #it[Expr]#sub[2] 的值如何，都执行 #it[Other]#sub[2]：

#figs.ch03-p1-if-outer

这两个推导产生了两种截然不同的含义。

要消除这种二义性，必须修改文法，把一条决定 `else` 归哪个 `if` 管的规则编码进去。解决 `if–then–else` 二义性的经典做法是把文法改写如下：

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.5em, y: 0.24em),
  fill: (x, y) => if x == 0 { luma(90%) } else { none },
  [1], [#it[Stmt]], [$arrow.r$], [`if` #it[Expr] `then` #it[Stmt]],
  [2], [], [$bar$], [`if` #it[Expr] `then` #it[WithElse] `else` #it[Stmt]],
  [3], [], [$bar$], [#it[Other]],
  [4], [#it[WithElse]], [$arrow.r$], [`if` #it[Expr] `then` #it[WithElse] `else` #it[WithElse]],
  [5], [], [$bar$], [#it[Other]],
))

这个方案限制了 `if–then–else` 的 `then` 部分可以出现哪些语句。它接受的句子集合与原文法完全相同，但保证每个 `else` 都无歧义地匹配某个特定的 `if`。它把一条简单的规则编码进了文法：每个 `else` 都与最内层尚未匹配的 `if` 结合。对于前面的例子，改写后的文法只有一个最右推导，对应上面的第一棵语法分析树。

#block(breakable: false, width: 100%, align(center, table(
  columns: (auto, auto),
  align: (center, left),
  stroke: none,
  inset: (x: 0.65em, y: 0.24em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([*规则*], [*句型*]),
  [], [#it[Stmt]],
  [1], [`if` #it[Expr] `then` #it[Stmt]],
  [2], [`if` #it[Expr] `then` `if` #it[Expr] `then` #it[WithElse] `else` #it[Stmt]],
  [3], [`if` #it[Expr] `then` `if` #it[Expr] `then` #it[WithElse] `else` #it[Other]],
  [5], [`if` #it[Expr] `then` `if` #it[Expr] `then` #it[Other] `else` #it[Other]],
)))

改写后的文法消除了二义性。

`if–then–else` 的二义性源于原文法的一个缺陷。上述解法施加了一条程序员容易记住的规则，从而消除了二义性。第 3.5.3 节将考察其他种类的二义性，以及处理它们的系统方法。

=== 3.2.4　把含义编码在结构中

`if–then–else` 的二义性揭示了含义与文法结构之间的关系。然而，含义与文法结构相互影响的情形并不只有二义性。来看简单表达式 `a + b × c`，以及由它的最右推导构建出的语法分析树。

#panels(
  cols: 2,
  [
    #set text(size: 0.88em)
    #table(
      columns: (auto, auto),
      align: (center, left),
      stroke: none,
      inset: (x: 0.5em, y: 0.22em),
      fill: (_, y) => if y == 0 { luma(86%) } else { none },
      table.header([*规则*], [*句型*]),
      [], [#it[Expr]],
      [2], [#it[Expr] #it[Op] #it[Expr]],
      [3], [#it[Expr] #it[Op] `name`],
      [6], [#it[Expr] `× name`],
      [2], [#it[Expr] #it[Op] #it[Expr] `× name`],
      [3], [#it[Expr] #it[Op] `name × name`],
      [4], [#it[Expr] `+ name × name`],
      [3], [`name + name × name`],
    )
    `a + b × c` 的推导
  ],
  [
    #figs.ch03-p1-abc-wrong
    对应的语法分析树
  ],
)

对表达式求值的一种自然方式是简单的后序树遍历。这样的遍历先算 `a + b`，再把结果乘以 `c`，得到的是 `(a + b) × c` 的值。这个求值顺序违背了经典的代数优先级规则，按照规则应当求值为 `a + (b × c)`。既然对表达式做语法分析的最终目的是生成实现它的代码，表达式文法就应当具有这样的性质：对它构建的语法树做“自然”的遍历求值，能得到正确的结果。

#eac-fig("3.2", [经典表达式文法。], align(center, table(
  columns: (auto, auto, auto, auto, 2em, auto, auto, auto, auto),
  align: (center, left, center, left, center, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.24em),
  fill: (x, y) => if x == 0 or x == 5 { luma(90%) } else { none },
  [0], [#it[Goal]], [$arrow.r$], [#it[Expr]], [], [5], [], [$bar$], [#it[Term] `÷` #it[Factor]],
  [1], [#it[Expr]], [$arrow.r$], [#it[Expr] `+` #it[Term]], [], [6], [], [$bar$], [#it[Factor]],
  [2], [], [$bar$], [#it[Expr] `-` #it[Term]], [], [7], [#it[Factor]], [$arrow.r$], [#underline[#tt("(")] #it[Expr] #underline[#tt(")")]],
  [3], [], [$bar$], [#it[Term]], [], [8], [], [$bar$], [`num`],
  [4], [#it[Term]], [$arrow.r$], [#it[Term] `×` #it[Factor]], [], [9], [], [$bar$], [`name`],
)))

问题其实出在第 3.2.3 节（原书第 92 页）那个文法的结构上。它对所有算术运算符一视同仁，忽略了优先级。`a + b × c` 的最右推导得到的语法分析树与最左推导得到的不同，可见这个文法是二义的。

图 3.1 中的例子是一个带圆括号的串。圆括号迫使最左推导和最右推导得到同一棵语法分析树。文法中多出的那条产生式给语法分析树增加了一层，从而无论按什么顺序推导，求值顺序都一样。

我们可以利用这种效果，把优先级分层编码在文法中。首先要确定需要几层优先级。这个简单的表达式文法需要三层：#underline[#tt("(")] #underline[#tt(")")] 的优先级最高，`×` 与 `÷` 居中，`+` 与 `-` 最低。然后把运算符按层分组，并用一个非终结符把每组对应的那部分文法隔开。图 3.2 是由此得到的文法，它还加了开始符号 #it[Goal] 以及一条终结符 `num` 的产生式。

在这个经典表达式文法中，#it[Expr] 构成 `+` 和 `-` 那一层，#it[Term] 构成 `×` 和 `÷` 那一层，#it[Factor] 构成 #underline[#tt("(")] #underline[#tt(")")] 那一层。修改后的文法为 `a + b × c` 推导出的语法分析树，准确地体现了标准的代数优先级。

#panels(
  cols: 2,
  [
    #set text(size: 0.88em)
    #table(
      columns: (auto, auto),
      align: (center, left),
      stroke: none,
      inset: (x: 0.5em, y: 0.22em),
      fill: (_, y) => if y == 0 { luma(86%) } else { none },
      table.header([*规则*], [*句型*]),
      [0], [#it[Expr]],
      [1], [#it[Expr] `+` #it[Term]],
      [4], [#it[Expr] `+` #it[Term] `×` #it[Factor]],
      [9], [#it[Expr] `+` #it[Term] `× name`],
      [6], [#it[Expr] `+` #it[Factor] `× name`],
      [9], [#it[Expr] `+ name × name`],
      [3], [#it[Term] `+ name × name`],
      [6], [#it[Factor] `+ name × name`],
      [9], [`name + name × name`],
    )
    `a + b × c` 的最右推导
  ],
  [
    #figs.ch03-p1-abc-right
    对应的语法分析树
  ],
)

#digression([表示运算符优先级], [
  Thompson 构造必须按照正则表达式中运算符的优先级来施行它的三种变换。为了表示这一顺序，Thompson 构造的实现可以构建一棵树，表示正则表达式及其内部的优先级。RE $a(b|c)^*$ 得到下面这棵树：

  #figs.ch03-p1-re-tree

  其中 `+` 表示连接，`|` 表示选择（alternation），`*` 表示闭包。圆括号已经体现在树的结构中，所以没有显式的节点。

  构造过程按后序遍历这棵树，依次施行各个变换。各个变换对应各个运算符，因此后序遍历依次构造出这些 NFA：$a$、$b$、$c$、$b|c$、$(b|c)^*$，最后是 $a(b|c)^*$。第 5.3 节将讨论一种构建表达式树的机制。
])

对这棵语法分析树做后序遍历，先求 `b × c` 的值，再把结果加到 `a` 上。这个文法保证了标准的算术优先级。它是无二义的：最左推导得到的也是同一棵语法分析树。

这些改动影响了推导的长度和语法分析树的规模。为保证优先级而新加的非终结符增加了推导的步数和树的内部节点数；而把运算符直接写进产生式，又让每个运算符少了一条产生式和一个树节点。

还有些运算需要更高的优先级。例如，数组下标运算应当在普通算术运算之前执行。这保证像 `a + b[i]` 这样的表达式先求出 `b[i]` 的值，再加到 `a` 上，而不是先算出 `a + b`，把它当作某个数组的地址，再用 `i` 作下标。同样，改变值的类型的运算，即 C 或 JAVA 等语言中的#it[类型转换];（type cast），优先级高于算术运算，但低于圆括号和下标运算。

如果语言允许在表达式中出现赋值，赋值运算符的优先级应当较低，以保证代码在执行赋值之前，已经完整地求出赋值左部和右部的值。例如，如果赋值（`←`）与加法优先级相同，从左到右求值 `a ← b + c` 时就会先把 `b` 的值赋给 `a`，而不是先算 `b + c`，再把结果赋给 `a`。

=== 3.2.5　为输入串寻找推导

至此，我们已经知道如何把 CFG $G$ 当作重写系统，生成属于 $L(G)$ 的句子。语法分析器则相反：它接收一个据称属于 $L(G)$ 的输入串，为它寻找推导。由给定的输入句子构造推导的过程，就称为#it[语法分析];（parsing）。

语法分析器看到的程序由词法分析器逐步送来，是一个标有语法类别的单词流。因此，对于 `a + b × c`，语法分析器看到的是 $chevron.l #tt("name,a") chevron.r med #tt("+") med chevron.l #tt("name,b") chevron.r med #tt("×") med chevron.l #tt("name,c") chevron.r$。语法分析器要输出输入程序的一个推导，或者一条指出程序不合法的出错信息。

不妨把语法分析器看作在构造一棵语法分析树。树根是已知的，代表文法的开始符号；树叶也是已知的，对应词法分析器返回的单词流。语法分析的难点在于找出连接树叶与树根的结构。由此自然产生两种截然相反的建树策略：

#margin-note[对于无二义文法，语法分析树与推导是等价的。]

1. #b[自顶向下语法分析器];（Top-Down Parsers）从根出发，向叶的方向生长语法分析树。每一步，自顶向下语法分析器在部分建成的树的下边缘选一个非终结符节点，用一棵子树把它向下扩展，子树代表重写该非终结符的某条产生式的右部。
2. #b[自底向上语法分析器];（Bottom-Up Parsers）从叶出发，向根的方向生长语法分析树。每一步，自底向上语法分析器在部分建成的语法分析树的上边缘寻找一个与某条产生式右部相匹配的子串，然后为该规则的左部建一个节点，接入树中。

无论哪种策略，语法分析器都要对应用哪些产生式做出一系列选择。语法分析中真正费脑筋的，大多是做出这些选择的机制。第 3.3 节探讨自顶向下语法分析，第 3.4 节考察自底向上语法分析。

#section-review([
  语言设计者和编译器编写者用上下文无关文法表达程序设计语言的语法。这些文法能刻画结构和形式；凡是被证明有用的程序设计语言特性，几乎都可以用它们表达。

  本节定义了上下文无关文法，展示了如何用它们编码块结构和优先级等有用的结构；介绍了二义性及其经典例子，即 `if–then–else` 文法；最后引出推导与语法分析这一对对偶的概念，这正是本章其余部分的主题。
], [
  + 编写一个上下文无关文法来描述巴科斯-诺尔范式（BNF）。
  + 考察经典表达式文法。文法和输入程序的哪些性质决定了推导的长度？
])

== 3.3　自顶向下语法分析

自顶向下语法分析器从语法分析树的根出发，系统地向下扩展这棵树，直到所有叶都与词法分析器返回的单词序列相匹配。每一步，它都考察已经部分构造的语法分析树：从树的下边缘（lower fringe）选一个非终结符，用对应于该非终结符某条产生式右部的子节点扩展这条边缘；终结符则无法再向下扩展。这个过程一直进行，直到出现下面两种情形之一：

#enum(
  numbering: "a.",
  [语法分析树的边缘只含终结符，且输入流已经读完；或],
  [部分构造的语法分析树的边缘与输入流明显不匹配。],
)

第一种情形下，语法分析成功。第二种情形则有两种可能。语法分析器可能在前面某一步选错了产生式，这时它可以#it[回溯];（backtrack），系统地重新考虑先前的决定。如果输入串是合法句子，回溯最终会引导语法分析器找到正确的选择序列，构造出正确的语法分析树；如果输入串不是合法句子，回溯就会失败，语法分析器应当向用户报告语法错误。

#eac-fig("3.3", [自顶向下最左语法分析算法。], algo(
  (0, [$"root" arrow.l$ 开始符号 $S$ 对应的节点]),
  (0, [$"focus" arrow.l "root"$]),
  (0, [将 `null` 压入栈中]),
  (0, [$"word" arrow.l "NextWord()"$]),
  none,
  (0, [*while* (`true`) *do*]),
  (1, [*if*（$"focus"$ 是非终结符）*then*]),
  (2, [选取下一条规则展开 $"focus"$，设为 $A arrow.r beta_1 beta_2 beta_3 dots.h beta_n$]),
  (2, [为 $beta_1 beta_2 beta_3 dots.h beta_n$ 创建节点作为 $"focus"$ 的子节点]),
  (2, [将 $beta_n, beta_(n-1), beta_(n-2), dots.h med beta_2$ 压入栈中]),
  (2, [$"focus" arrow.l beta_1$]),
  (1, [*else if*（$"word"$ 与 $"focus"$ 匹配）*then*]),
  (2, [$"word" arrow.l "NextWord()"$]),
  (2, [$"focus" arrow.l$ 从栈顶弹出]),
  (1, [*else if*（$"word" = #tt("eof")$ *and* $"focus" = #tt("null")$）]),
  (2, [*then* 接受输入并返回 $"root"$]),
  (1, [*else* 回溯]),
))

有一个关键的认识使自顶向下语法分析得以高效：#it[上下文无关文法中有一个很大的子集，可以不用回溯就完成语法分析];。第 3.3.1 节介绍几种文法变换，它们通常能把任意文法转换成适合无回溯自顶向下语法分析的形式。之后两节介绍两类自顶向下语法分析器：手写的递归下降语法分析器，以及自动生成的 LL(1) 语法分析器。

#margin-note[自顶向下语法分析器构造最左推导，与词法分析器从左到右扫描输入相一致。]

为了说得具体些，图 3.3 给出了一个构造最左推导的自顶向下语法分析器的高层算法。它构造一棵语法分析树，树根挂在变量 #it[root] 上，并用一个栈记录部分构造的语法分析树的下边缘中尚未匹配的部分。

语法分析器的主体是一个 `while` 循环，每次检查部分构造的语法分析树下边缘上最左边的未匹配符号，它保存在 #it[focus] 中。如果 #it[focus] 是非终结符，语法分析器就向下扩展树：选一条产生式，为右部建子节点，并把右部最左边的符号赋给 #it[focus]。如果 #it[focus] 是终结符，就把它与输入中的下一个单词比较；如果匹配，就把 #it[focus] 移到边缘上的下一个符号，并读入下一个单词。

如果 #it[focus] 是终结符但与输入不匹配，语法分析器就必须回溯。它把 #it[focus] 退回到部分构造的语法分析树中的父节点，断开并丢弃父节点的子节点。如果以 #it[focus] 为左部的规则中还有没试过的，语法分析器就用它重新展开 #it[focus]：为右部的每个符号建子节点，按从右到左的次序把这些符号压栈，并让 #it[focus] 指向第一个子节点。如果没有没试过的规则了，语法分析器就再往上退一层继续尝试。所有可能都试过仍无法匹配时，就报告语法错误并退出。回溯会增加语法分析的渐近时间开销；在实践中，用回溯来发现语法错误代价很高。

#margin-note[为了便于找到“下一条”规则，语法分析器可以在展开非终结符节点时把规则编号存在节点中。]

回溯时，语法分析器还必须回退输入流。好在部分构造的语法分析树中有足够的信息，可以高效地做到这一点。语法分析器只需把被放弃的产生式中所有已匹配的终结符放回输入流；它在遍历被放弃的子节点、把它们从语法分析树上断开的同时，就可以顺便完成这件事。

=== 3.3.1　变换文法

自顶向下语法分析器的效率在很大程度上取决于每次展开非终结符时能否选对产生式。如果总能选对，自顶向下分析就非常高效；如果选得不好，分析的代价就会上升。本节考察哪些结构上的问题会使上下文无关文法不适合自顶向下语法分析，并介绍编译器编写者可以对文法施行哪些变换来避开这些问题。

==== 有先知相助的自顶向下语法分析器

作为热身，考虑图 3.3 的语法分析器配合图 3.2 的经典表达式文法处理输入串 `a + b × c` 的情形。暂且假定语法分析器有一位“先知”（oracle），在分析的每一步都能选出正确的产生式。有先知选择（oracular choice）时，分析过程如图 3.4 所示。最右一列是输入串，用 `↑` 标出语法分析器在串中的当前位置；规则列中的符号 `→` 表示语法分析器把终结符与输入成功匹配、输入向前推进的一步。每一步的句型列表示部分构造的语法分析树当前的下边缘。对于 `a + b × c`，语法分析器共用了八条规则，匹配了五个单词。

#margin-term([前瞻符号（Lookahead symbol）], [语法分析器正试图匹配的单词。在图 3.4 中，前瞻符号是紧跟在 $arrow.t$ 后面的单词。])

然而，不难看出先知的选择前后不一致（inconsistent）。前两步中，#it[focus] 都是非终结符 #it[Expr];。第一步用的是规则 1，即 $italic("Expr") arrow.r italic("Expr") med #tt("+") med italic("Term")$；第二步 #it[focus] 仍是 #it[Expr];，前瞻符号也仍是 `name`，用的却是规则 3，即 $italic("Expr") arrow.r italic("Term")$。先知匹配名称时同样前后不一：由 #it[Term] 匹配 `a` 用的是规则序列 `(6, 9)`，由 #it[Term] 匹配 `b` 用的却是 `(4, 6, 9)`。对于这个版本的表达式文法，很难让自顶向下语法分析器靠一致的、算法化的选择顺利工作。

#eac-fig("3.4", [带先知选择的 `a + b × c` 的自顶向下最左语法分析。], align(center, table(
  columns: (auto, auto, auto),
  align: (center, left, left),
  stroke: none,
  inset: (x: 0.9em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([*规则*], [*句型*], [*输入*]),
  [], [#it[Expr]], [$arrow.t$ `name + name × name`],
  [1], [#it[Expr] `+` #it[Term]], [$arrow.t$ `name + name × name`],
  [3], [#it[Term] `+` #it[Term]], [$arrow.t$ `name + name × name`],
  [6], [#it[Factor] `+` #it[Term]], [$arrow.t$ `name + name × name`],
  [9], [`name +` #it[Term]], [$arrow.t$ `name + name × name`],
  [$arrow.r$], [`name +` #it[Term]], [`name` $arrow.t$ `+ name × name`],
  [$arrow.r$], [`name +` #it[Term]], [`name +` $arrow.t$ `name × name`],
  [4], [`name +` #it[Term] `×` #it[Factor]], [`name +` $arrow.t$ `name × name`],
  [6], [`name +` #it[Factor] `×` #it[Factor]], [`name +` $arrow.t$ `name × name`],
  [9], [`name + name ×` #it[Factor]], [`name +` $arrow.t$ `name × name`],
  [$arrow.r$], [`name + name ×` #it[Factor]], [`name + name` $arrow.t$ `× name`],
  [$arrow.r$], [`name + name ×` #it[Factor]], [`name + name ×` $arrow.t$ `name`],
  [9], [`name + name × name`], [`name + name ×` $arrow.t$ `name`],
  [$arrow.r$], [`name + name × name`], [`name + name × name` $arrow.t$],
)))

==== 消除左递归

经典表达式文法用于自顶向下最左语法分析器时有好几个问题。其中最棘手的大概是它使用了#it[左递归];（left recursion），即含有 $italic("Expr") arrow.r italic("Expr") med #tt("+") med italic("Term")$ 这样右部以左部非终结符本身开头的产生式。

#margin-term([左递归（Left recursion）], [如果对某个 $A in italic("NT")$ 与 $beta in (T union italic("NT"))^*$ 有推导 $A scripts(arrow.r)^+ A beta$，则称该上下文无关文法是#it[左递归];的。也就是说，经过一步或多步推导，文法能从 $A$ 推导出以 $A$ 开头的句型。一步推导就出现的称为#it[直接左递归];（direct left recursion）；需要多步推导才出现的称为#it[间接左递归];（indirect left recursion）。])

设想图 3.3 的自顶向下语法分析器总是按产生式在文法中出现的顺序应用规则，那么它处理输入 `a + b × c` 的头几步将是：

#align(center, table(
  columns: (auto, auto, auto),
  align: (center, left, left),
  stroke: none,
  inset: (x: 0.9em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([*规则*], [*句型*], [*输入*]),
  [], [#it[Expr]], [$arrow.t$ `name + name × name`],
  [1], [#it[Expr] `+` #it[Term]], [$arrow.t$ `name + name × name`],
  [1], [#it[Expr] `+` #it[Term] `+` #it[Term]], [$arrow.t$ `name + name × name`],
  [1], [$dots.h$], [$arrow.t$ `name + name × name`],
))

语法分析器从 #it[Expr] 开始，试图匹配 `a`。它应用规则 1，边缘上得到句型 #it[Expr] `+` #it[Term]。此时它面对的仍是非终结符 #it[Expr] 和输入单词 `a`。由于选择是一致的，它再次应用规则 1，把 #it[Expr] 换成 #it[Expr] `+` #it[Term]，结果面对的还是 #it[Expr] 和 `a`。对于这个文法和一致的选择，语法分析器会无休止地扩展边缘。根本问题在于，用 #it[Expr] `+` #it[Term] 展开，永远产生不了打头的终结符。

#margin-term([右递归（Right recursion）], [如果对某个 $A in italic("NT")$ 与 $beta in (T union italic("NT"))^*$ 有推导 $A scripts(arrow.r)^+ beta A$，则称该上下文无关文法是#it[右递归];的。])

问题出在产生式 1 和 2 使用了左递归，产生式 4 和 5 也有同样的问题。对于左递归文法，自顶向下语法分析器会无限地扩展边缘，却产生不出可供匹配或拒绝的打头终结符。为解决这个问题，编译器编写者可以把左递归文法改写为只用#it[右递归];（right recursion）的形式。

从左递归到右递归的转换是机械的。下面的例子演示了对直接左递归的变换：左边是一个简单的左递归文法，右边是变换后的文法，新文法定义的语言与原文法相同。

#align(center, table(
  columns: (auto, auto, auto, 3em, auto, auto, auto),
  align: (left, center, left, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.22em),
  [#it[Fee]], [$arrow.r$], [#it[Fee] $alpha$], [], [#it[Fee]], [$arrow.r$], [$beta$ $italic("Fee")'$],
  [], [$bar$], [$beta$], [], [$italic("Fee")'$], [$arrow.r$], [$alpha$ $italic("Fee")'$],
  [], [], [], [], [], [$bar$], [$epsilon.alt$],
))

这个变换引入了新的非终结符 $italic("Fee")'$，把第一条产生式改写为在 $italic("Fee")'$ 上右递归（原书此处误作“左递归”），并把第二条产生式改写为在 $beta$ 之后生成 $italic("Fee")'$。它用产生式 $italic("Fee")' arrow.r epsilon.alt$（$epsilon.alt$ 表示空串）终止递归。这类产生式称为 $epsilon.alt$ #it[产生式];（$epsilon.alt$-production）。

在经典表达式文法中，直接左递归同时出现在 #it[Expr] 和 #it[Term] 的产生式中：

#align(center, table(
  columns: (auto, auto, auto, 2em, auto, auto, auto),
  align: (left, center, left, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.24em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header(
    table.cell(colspan: 3, align: center)[*原文法*],
    [],
    table.cell(colspan: 3, align: center)[*变换后的文法*],
  ),
  [#it[Expr]], [$arrow.r$], [#it[Expr] `+` #it[Term]], [], [#it[Expr]], [$arrow.r$], [#it[Term] $italic("Expr")'$],
  [], [$bar$], [#it[Expr] `-` #it[Term]], [], [$italic("Expr")'$], [$arrow.r$], [`+` #it[Term] $italic("Expr")'$],
  [], [$bar$], [#it[Term]], [], [], [$bar$], [`-` #it[Term] $italic("Expr")'$],
  [], [], [], [], [], [$bar$], [$epsilon.alt$],
  [#it[Term]], [$arrow.r$], [#it[Term] `×` #it[Factor]], [], [#it[Term]], [$arrow.r$], [#it[Factor] $italic("Term")'$],
  [], [$bar$], [#it[Term] `÷` #it[Factor]], [], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$],
  [], [$bar$], [#it[Factor]], [], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$],
  [], [], [], [], [], [$bar$], [$epsilon.alt$],
))

#margin-note[注意，我们并没有简单地将 $italic("Expr") arrow.r italic("Expr") med #tt("+") med italic("Term")$ 改写为 $italic("Expr") arrow.r italic("Term") med #tt("+") med italic("Expr")$。那样改动实际上会改变加法的结合性（见第 5.7.1 节）。]

把变换后的产生式代回原表达式文法，就得到一个定义相同语言的右递归文法，如图 3.5 所示。

#eac-fig("3.5", [经典表达式文法的右递归变体。], align(center, table(
  columns: (auto, auto, auto, auto, 2em, auto, auto, auto, auto),
  align: (center, left, center, left, center, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.25em),
  fill: (x, _) => if x == 0 or x == 5 { luma(88%) } else { none },
  [0], [#it[Goal]], [$arrow.r$], [#it[Expr]], [], [6], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$],
  [1], [#it[Expr]], [$arrow.r$], [#it[Term] $italic("Expr")'$], [], [7], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$],
  [2], [$italic("Expr")'$], [$arrow.r$], [`+` #it[Term] $italic("Expr")'$], [], [8], [], [$bar$], [$epsilon.alt$],
  [3], [], [$bar$], [`-` #it[Term] $italic("Expr")'$], [], [9], [#it[Factor]], [$arrow.r$], [#underline[`(`] #it[Expr] #underline[`)`]],
  [4], [], [$bar$], [$epsilon.alt$], [], [10], [], [$bar$], [`num`],
  [5], [#it[Term]], [$arrow.r$], [#it[Factor] $italic("Term")'$], [], [11], [], [$bar$], [`name`],
)))

上述变换消除了直接左递归。左递归还可能以 $alpha scripts(arrow.r)^+ alpha delta$ 的形式间接出现，例如经由一串规则 $alpha arrow.r beta$、$beta arrow.r gamma$ 和 $gamma arrow.r alpha delta$。间接左递归并不总是显而易见，它可能藏在一长串产生式之中。

要消除全部左递归，需要一种系统的方法。图 3.6 中的算法彻底地运用两种技术来消除文法中的全部左递归：一是用#it[前向代换];（forward substitution）把间接左递归化为直接左递归，二是用前面的变换把直接左递归化为右递归。按这里的写法，算法假定原文法没有环（$A scripts(arrow.r)^+ A$），也没有 $epsilon.alt$ 产生式。

算法给文法的非终结符任意指定一个顺序。外层循环按这个顺序逐个处理非终结符；内层循环查找所有展开 $A_i$、且右部以 $A_s$（$s < i$）开头的产生式。这样的展开可能引起间接左递归。为了避免这种情况，算法把 $A_s$ 替换为 $A_s$ 的所有候选右部。这一过程最终把每一处间接左递归都化为直接左递归。外层循环的最后一步用前面的简单变换，把 $A_i$ 上的所有直接左递归化为右递归。新引入的非终结符都加在末尾，并且只涉及右递归，所以循环可以不管它们，无需再检查和转换。

看一看外层循环的循环不变式，这个过程会更清楚。在外层循环第 $i$ 次迭代开始时：

#align(center)[
  $forall med k < i$，没有任何展开 $A_k$ 的产生式在右部（#it[rhs];）开头包含 $A_s$（其中 $s < k$）。
]

整个过程结束时（$i = n$），所有间接左递归都已经通过前向代换消除，所有直接左递归也已经通过直接左递归变换消除。

#eac-fig("3.6", [消除间接左递归的算法。], algo(
  (0, [为非终结符指定一个顺序 $A_0, A_1, dots.h, A_n$]),
  (0, [*for* $i arrow.l 0$ *to* $n$ *do*]),
  (1, [*for* $s arrow.l 0$ *to* $i - 1$ *do*]),
  (2, [将每条产生式 $A_i arrow.r A_s med gamma$ 替换为 $A_i arrow.r delta_1 gamma bar delta_2 gamma bar dots.h bar delta_k gamma$，]),
  (3, [其中 $A_s arrow.r delta_1 bar delta_2 bar dots.h bar delta_k$ 是当前关于 $A_s$ 的产生式]),
  (1, [使用前述变换消除 $A_i$ 上的所有直接左递归]),
))

#margin-note[原书图 3.6 第 1 行的 $A_n$ 误作 $A_i$，第 5 行的两处 $A_s$ 误作 $A_i$；下面示例中 $i = 0$ 一行的 $italic("Goal")_0 arrow.r italic("Goal")_0 med gamma$ 误作 $italic("Goal")_0 arrow.r italic("Goal")_1 med gamma$。这里均已改正。]

#b[示例]

#margin-figure(caption: [原文法], table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.4em, y: 0.22em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [0], [$italic("Goal")_0$], [$arrow.r$], [$A_1$],
  [1], [$A_1$], [$arrow.r$], [$B_2$ `a`],
  [2], [], [$bar$], [`a`],
  [3], [$B_2$], [$arrow.r$], [$A_1$ `b`],
))

考虑边注中的简单左递归文法。非终结符的下标表示算法采用的顺序。算法的执行步骤如下：

#margin-figure(caption: [变换后的文法], table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.4em, y: 0.22em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [0], [$italic("Goal")_0$], [$arrow.r$], [$A_1$],
  [1], [$A_1$], [$arrow.r$], [$B_2$ `a`],
  [2], [], [$bar$], [`a`],
  [3], [$B_2$], [$arrow.r$], [`a` `b` $C_3$],
  [4], [$C_3$], [$arrow.r$], [`a` `b` $C_3$],
  [5], [], [$bar$], [$epsilon.alt$],
))

#table(
  columns: (auto, 1fr),
  align: (left, left),
  stroke: none,
  inset: (x: 0.6em, y: 0.35em),
  [$i = 0$], [算法不进入内层循环。\ 没有形如 $italic("Goal")_0 arrow.r italic("Goal")_0 med gamma$ 的规则。],
  [$i = 1$ \ $s = 0$], [算法查找形如 $A_1 arrow.r italic("Goal")_0 med gamma$ 的规则。\ 没有这样的规则。],
  [$i = 2$ \ $s = 0$], [算法查找形如 $B_2 arrow.r italic("Goal")_0 med gamma$ 的规则。\ 没有这样的规则。],
  [$i = 2$ \ $s = 1$], [算法查找形如 $B_2 arrow.r A_1 med gamma$ 的规则。它找到规则 3，把它改写为 $B_2 arrow.r B_2 med #tt("a b") bar #tt("a b")$。\ 然后，算法对这些新规则施行消除直接左递归的变换，得到最终文法中的规则 3、4、5，并引入新符号 $C_3$。],
)

==== 带 $epsilon.alt$ 产生式的语法分析

消除左递归的技术引入了 $epsilon.alt$ 产生式。图 3.3 中的自顶向下语法分析器还不会处理 $epsilon.alt$ 产生式。好在扩展它来支持这类产生式只需很小的改动：每当语法分析器选用右部为 $epsilon.alt$ 的产生式，它只需执行 `focus ← pop()`。这个简单的动作把注意力推进到边缘上的下一个节点（无论终结符还是非终结符）。

==== 无回溯的语法分析

图 3.3 中自顶向下语法分析器低效的主要根源在于它可能要回溯。照目前的写法，它没有机制来选出正确的产生式，以扩展部分构造的语法分析树的下边缘（算法只笼统地写了“选取下一条规则……”）。选对了，分析就高效；选错了，边缘就与输入不匹配，于是一轮又一轮地回退边缘、重新展开，直到找到正确的选择，或者穷举之后发现根本没有正确的选择。

要让自顶向下语法分析高效，算法需要一种机制，一步就能确定正确的展开，或者确定没有正确的展开。从某种意义上说，它必须实现“先知选择”。

#margin-figure(caption: [#it[Factor] 的产生式规则], table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.22em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [9], [#it[Factor]], [$arrow.r$], [#underline[`(`] #it[Expr] #underline[`)`]],
  [10], [], [$bar$], [`num`],
  [11], [], [$bar$], [`name`],
))

看表达式文法中展开 #it[Factor] 的规则（边注中重新列出）。自顶向下语法分析器要展开 #it[Factor] 去匹配 `name` 时，必须选规则 11。规则 9、10、11 不论按什么固定顺序尝试，在 #underline[`(`]、`num`、`name` 三个符号中至少有两个会选错（从而回溯）。解决办法似乎很明显：语法分析器应当用下一个输入符号，即前瞻符号，来指导选择。在这种情况下，当前的 #it[focus] 加上前瞻符号就足以选出正确的产生式。

我们可以修改图 3.3 的自顶向下语法分析器，使它处理 #it[Factor] 的文法时总能选出正确的产生式。那么，这种机制能否推广到其他文法呢？

#pad(x: 1.5em)[#it[如果文法具有这样的性质：推导的每一步，前瞻符号都能唯一地确定正确的选择，那么自顶向下语法分析器就总能选出正确的产生式。]]

#margin-term([无回溯文法（Backtrack-free grammar）], [如果自顶向下最左语法分析器总能靠有限长度的前瞻预测出正确的规则，则称该上下文无关文法为无回溯文法。无回溯文法有时也称为#it[预测文法];（predictive grammar）。])

对于这样的文法，自顶向下语法分析器只需当前的 #it[focus] 加上一个符号的前瞻（one-symbol lookahead），就能消除所有选择上的歧义。我们称这类文法是#it[无回溯];（backtrack free）的，并说明它只需一个符号的前瞻。上下文无关文法中有很大一个子集是无回溯的。

要做出高效而确定的选择，对于非终结符 $A$ 的每一种可能的展开，语法分析器都必须知道哪些终结符可以出现在由这个展开推导出的字符串的开头。若 $A arrow.r gamma_1 bar gamma_2 bar dots.h bar gamma_n$，语法分析器需要知道哪些终结符可以出现在由每个 $gamma_i$ 推导出的句型的开头。如果任意两个右部的这种符号集合都不相交，自顶向下语法分析器就总能为 $A$ 选出正确的展开。

这个直觉很清楚。在 #it[Factor] 的文法中，每个右部都以一个不同的终结符开头，所以用于消歧的集合各含一个终结符。然而，如果有些右部以非终结符开头，构造这些集合就要困难一些。

#eac-fig("3.7", [计算文法符号的 FIRST 集。], algo(
  (0, [*for each* $alpha in (T union #tt("eof") union epsilon.alt)$ *do*]),
  (1, [$"FIRST"(alpha) arrow.l alpha$]),
  none,
  (0, [*for each* $A in italic("NT")$ *do*]),
  (1, [$"FIRST"(A) arrow.l emptyset$]),
  none,
  (0, [*while*（FIRST 集仍在变化）*do*]),
  (1, [*for each* 形如 $A arrow.r beta_1 beta_2 dots.h beta_k$ 的 $p in P$ *do*]),
  (2, [$"rhs" arrow.l "FIRST"(beta_1) - {epsilon.alt}$]),
  (2, [$"trailing" arrow.l "true"$]),
  (2, [*for* $i arrow.l 1$ *to* $k - 1$ *do*]),
  (3, [*if* $epsilon.alt in "FIRST"(beta_i)$]),
  (4, [*then* $"rhs" arrow.l "rhs" union ("FIRST"(beta_(i+1)) - {epsilon.alt})$]),
  (3, [*else*]),
  (4, [$"trailing" arrow.l "false"$]),
  (4, [*break*]),
  (2, [*if* $"trailing"$ *and* $epsilon.alt in "FIRST"(beta_k)$ *then*]),
  (3, [$"rhs" arrow.l "rhs" union {epsilon.alt}$]),
  (2, [$"FIRST"(A) arrow.l "FIRST"(A) union "rhs"$]),
))

对每个文法符号 $alpha$，定义集合 $"FIRST"(alpha)$ 如下：一个终结符只要能在由 $alpha$ 推导出的某个句型中作第一个单词，就属于 $"FIRST"(alpha)$。FIRST 的定义域是 ${ italic("NT") union T union epsilon.alt union #tt("eof") }$，即全体文法符号；值域是 ${ T union epsilon.alt union #tt("eof") }$，即全体文法符号除去非终结符。（注意，${ T union #tt("eof") }$ 正是词法分析器会返回的单词集合。）若 $alpha in { T union epsilon.alt union #tt("eof") }$，则 $"FIRST"(alpha) = { alpha }$。对于非终结符 $A$，$"FIRST"(A)$ 包含所有能在由 $A$ 推导出的句型中打头的终结符。

#margin-term([FIRST 集（FIRST set）], [对于文法符号 $alpha$，$"FIRST"(alpha)$ 是可以出现在由 $alpha$ 推导出的句型最左端的终结符集合。])

上面是对单个文法符号定义的 FIRST 集。把 FIRST 的定义从单个符号推广到符号串会很方便。对于符号串 $s = beta_1 beta_2 beta_3 dots.h beta_k$，定义 $"FIRST"(s)$ 为 $beta_1 beta_2 beta_3 dots.h beta_i$ 各符号 FIRST 集的并，其中 $beta_i$ 是第一个 FIRST 集不含 $epsilon.alt$ 的符号。此外，$epsilon.alt in "FIRST"(s)$ 当且仅当对每个 $beta_i$（$1 <= i <= k$）都有 $epsilon.alt in "FIRST"(beta_i)$。

#margin-note[`eof` 隐含地结束每个句子，所以它既在 FIRST 的定义域中，也在值域中。]

图 3.7 是计算 FIRST 集的算法。算法先填好终结符、$epsilon.alt$ 和 `eof` 的 FIRST 集。对于图 3.5 的右递归表达式文法，这一步得到下面的 FIRST 集：

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
  align: center,
  stroke: none,
  inset: (x: 0.45em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([], [`num`], [`name`], [`+`], [`-`], [`×`], [`÷`], [#underline[`(`]], [#underline[`)`]], [`eof`], [$epsilon.alt$]),
  [*FIRST*], [`num`], [`name`], [`+`], [`-`], [`×`], [`÷`], [#underline[`(`]], [#underline[`)`]], [`eof`], [$epsilon.alt$],
))

接着，算法遍历各条产生式。对每条产生式 $A arrow.r beta$，它用推广到符号串的定义计算 $"FIRST"(beta)$：把整个右部的 FIRST 集算到 #it[rhs] 中，再把 #it[rhs] 并入左部非终结符的 FIRST 集。到达不动点时过程停止。对于右递归表达式文法，各非终结符的 FIRST 集为：

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: center,
  stroke: none,
  inset: (x: 0.65em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([], [#it[Expr]], [$italic("Expr")'$], [#it[Term]], [$italic("Term")'$], [#it[Factor]]),
  [*FIRST*], [#underline[`(`], `name`, `num`], [`+`, `-`, $epsilon.alt$], [#underline[`(`], `name`, `num`], [`×`, `÷`, $epsilon.alt$], [#underline[`(`], `name`, `num`],
))

从概念上讲，FIRST 集简化了自顶向下语法分析器的实现。例如，在 #it[Factor] 的子文法中，有了 FIRST 集，各产生式之间该如何选择就一目了然：

#align(center, table(
  columns: (auto, auto, auto, auto, auto),
  align: (center, left, center, left, center),
  stroke: none,
  inset: (x: 0.6em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header(table.cell(colspan: 4, align: center)[*产生式*], [*FIRST 集*]),
  [9], [#it[Factor]], [$arrow.r$], [#underline[`(`] #it[Expr] #underline[`)`]], [{ #underline[`(`] }],
  [10], [], [$bar$], [`num`], [{ `num` }],
  [11], [], [$bar$], [`name`], [{ `name` }],
))

然而，对于 $italic("Term")'$ 的子文法，选择就没那么清楚了：

#align(center, table(
  columns: (auto, auto, auto, auto, auto),
  align: (center, left, center, left, center),
  stroke: none,
  inset: (x: 0.6em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header(table.cell(colspan: 4, align: center)[*产生式*], [*FIRST 集*]),
  [6], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$], [{ `×` }],
  [7], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$], [{ `÷` }],
  [8], [], [$bar$], [$epsilon.alt$], [{ $epsilon.alt$ }],
))

规则 6 和 7 的选择很明确；规则 8 却带来一个更棘手的问题：$"FIRST"(epsilon.alt)$ 与词法分析器返回的任何单词都不匹配。

直观地说，当前瞻符号不属于其他候选产生式的 FIRST 集时（在本例中，即前瞻符号既不是 `×` 也不是 `÷` 时），语法分析器应当应用 $epsilon.alt$ 产生式。但语法分析器不能对任何单词都放行：有些单词能导出合法的推导，另一些则意味着语法错误。为了区分这两种情况，规则 8 对应的集合应当包含这样的单词：合法地应用规则 8 之后，它们可能出现在最前面，也就是能跟在 $italic("Term")'$ 后面的单词。

#eac-fig("3.8", [计算非终结符的 FOLLOW 集。], algo(
  (0, [*for each* $A in italic("NT")$ *do*]),
  (1, [$"FOLLOW"(A) arrow.l emptyset$]),
  (0, [$"FOLLOW"(S) arrow.l { #tt("eof") }$]),
  none,
  (0, [*while*（FOLLOW 集仍在变化）*do*]),
  (1, [*for each* 形如 $A arrow.r beta_1 beta_2 beta_3 dots.h beta_k$ 的 $p in P$ *do*]),
  (2, [$"TRAILER" arrow.l "FOLLOW"(A)$]),
  (2, [*for* $i arrow.l k$ *down to* $1$ *do*]),
  (3, [*if* $beta_i in italic("NT")$ *then*]),
  (4, [$"FOLLOW"(beta_i) arrow.l "FOLLOW"(beta_i) union "TRAILER"$]),
  (4, [*if* $epsilon.alt in "FIRST"(beta_i)$ *then*]),
  (5, [$"TRAILER" arrow.l "TRAILER" union ("FIRST"(beta_i) - epsilon.alt)$]),
  (4, [*else* $"TRAILER" arrow.l "FIRST"(beta_i)$]),
  (3, [*else* $"TRAILER" arrow.l { beta_i }$　`//` $beta_i in T$]),
))

为了刻画这种关于文法结构的知识，我们定义集合 $"FOLLOW"(A)$，它包含所有可以紧接在由 $A$ 推导出的串右边出现的单词。FOLLOW 的定义域是 #it[NT];，值域是 $T union { #tt("eof") }$。图 3.8 是计算文法 FOLLOW 集的算法，它用到了 FIRST 集。

#margin-term([FOLLOW 集（FOLLOW set）], [对于非终结符 $alpha$，$"FOLLOW"(alpha)$ 是在某个句子中可以紧跟在 $alpha$ 之后出现的单词的集合。])

FOLLOW 集算法比 FIRST 集算法更精巧。它先把每个 FOLLOW 集置空，再把开始符号的 FOLLOW 集设为 `{ eof }`。算法主体遍历各条产生式，不断细化 FOLLOW 集，直到它们到达不动点。

这个构造利用右部中的相邻关系，更新右部中各非终结符的 FOLLOW 集。如果某个右部中出现 $beta_i beta_(i+1)$，那么 $"FOLLOW"(beta_i)$ 应当包含 $"FIRST"(beta_(i+1))$。含 $epsilon.alt$ 的规则使情况复杂化：若 $epsilon.alt in "FIRST"(beta_(i+1))$，$"FOLLOW"(beta_i)$ 还应当包含能跟在 $beta_(i+1)$ 后面的符号。

为了体现这一点，算法从 $beta_k$ 到 $beta_1$ 逆序遍历每条产生式 $A arrow.r beta_1 beta_2 dots.h beta_k$ 的右部，对每个后缀

#align(center)[
  $beta_k med ; med beta_(k-1) beta_k med ; med dots.h med ; med beta_1 beta_2 dots.h beta_k$
]

构造相应的 FIRST 集。变量 #it[TRAILER] 保存这些 FIRST 集；如果某个 $beta_i$ 能推导出 $epsilon.alt$，#it[TRAILER] 就带着右边的上下文继续向左推进；如果 $beta_i$ 推导不出 $epsilon.alt$，算法就截断右边的上下文，把 #it[TRAILER] 重置为 $"FIRST"(beta_i)$。

#eac-fig("3.9", [右递归表达式文法的 START 集。], align(center, table(
  columns: (auto, auto, auto, auto),
  align: (left, center, left, center),
  stroke: none,
  inset: (x: 0.7em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header(table.cell(colspan: 3, align: center)[*产生式*], [*START 集*]),
  [#it[Goal]], [$arrow.r$], [#it[Expr]], [{ #underline[`(`], `name`, `num` }],
  [#it[Expr]], [$arrow.r$], [#it[Term] $italic("Expr")'$], [{ #underline[`(`], `name`, `num` }],
  [$italic("Expr")'$], [$arrow.r$], [`+` #it[Term] $italic("Expr")'$], [{ `+` }],
  [], [$bar$], [`-` #it[Term] $italic("Expr")'$], [{ `-` }],
  [], [$bar$], [$epsilon.alt$], [{ `eof`, #underline[`)`] }],
  [#it[Term]], [$arrow.r$], [#it[Factor] $italic("Term")'$], [{ #underline[`(`], `name`, `num` }],
  [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$], [{ `×` }],
  [], [$bar$], [`÷` #it[Factor] $italic("Term")'$], [{ `÷` }],
  [], [$bar$], [$epsilon.alt$], [{ `eof`, `+`, `-`, #underline[`)`] }],
  [#it[Factor]], [$arrow.r$], [#underline[`(`] #it[Expr] #underline[`)`]], [{ #underline[`(`] }],
  [], [$bar$], [`num`], [{ `num` }],
  [], [$bar$], [`name`], [{ `name` }],
)))

右递归表达式文法的 FOLLOW 集如下：

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: center,
  stroke: none,
  inset: (x: 0.65em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([], [#it[Expr]], [$italic("Expr")'$], [#it[Term]], [$italic("Term")'$], [#it[Factor]]),
  [*FOLLOW*], [`eof`, #underline[`)`]], [`eof`, #underline[`)`]], [`eof`, `+`, `-`, #underline[`)`]], [`eof`, `+`, `-`, #underline[`)`]], [`eof`, `+`, `-`, `×`, `÷`, #underline[`)`]],
))

引入 FOLLOW 集，是为了让语法分析器能正确地展开 $epsilon.alt$ 产生式，例如 $italic("Term")'$ 的子文法。语法分析器必须在 $italic("Term")'$ 的三个右部之间做出选择。

#margin-note[
  $"FIRST"(#tt("×") med italic("Factor") med italic("Term")') = { #tt("×") }$ \
  $"FIRST"(#tt("÷") med italic("Factor") med italic("Term")') = { #tt("÷") }$
]

前瞻符号是 `×` 或 `÷` 时，FIRST 集使选择一清二楚。难的是前瞻符号既不是 `×` 也不是 `÷` 的时候：这时语法分析器该用 $epsilon.alt$ 展开，还是报告语法错误？

FOLLOW 集让语法分析器能够做出这个判断。如果前瞻符号 $l in "FOLLOW"(italic("Term")')$，语法分析器就应当用 $epsilon.alt$ 展开；如果 $l$ 既不是 `×` 也不是 `÷`，且 $l in.not "FOLLOW"(italic("Term")')$，那么输入中有语法错误。

把 FIRST 集与 FOLLOW 集结合起来，就能精确地定义语法分析器的正确行为。对于产生式 $A arrow.r beta$：

#align(center)[
  $ "START"(A arrow.r beta) = cases(
    "FIRST"(beta)"," quad & "if" epsilon.alt in.not "FIRST"(beta),
    ("FIRST"(beta) - epsilon.alt) union "FOLLOW"(A)"," quad & italic("otherwise.")
  ) $
]

图 3.9 是右递归表达式文法的 START 集。自顶向下语法分析器可以用 START 集为任意非终结符 $A$ 选出正确的展开：把前瞻符号与 $A$ 各个候选右部的 START 集相比较。

由此得到一个简单有效的检验条件，判断一个文法能否由自顶向下语法分析器从左到右、不回溯地完成分析。文法是无回溯的，当且仅当对于每个有多个右部的非终结符 $A$（$A arrow.r beta_1 bar beta_2 bar dots.h bar beta_n$）：

#align(center)[
  $ "START"(A arrow.r beta_i) inter "START"(A arrow.r beta_j) = emptyset, quad forall med 1 <= i, j <= n, med i != j. $
]

如果文法具有这一性质，自顶向下语法分析器只凭一个符号的前瞻，就总能为非终结符 $A$ 选出正确的展开。这一性质称为 #b[LL(1) 条件];（LL(1) condition），因为满足它的文法可以用 LL(1) 语法分析器来分析（见第 3.3.3 节）。

==== 提取左公因子以消除回溯

并非所有文法都是无回溯的。例如，把表达式文法扩展一下，支持函数调用（用 #underline[`(`] 和 #underline[`)`] 表示）和数组元素引用（用 #underline[`[`] 和 #underline[`]`] 表示）。我们可以把 $italic("Factor") arrow.r #tt("name")$ 扩展为三条规则，并加上描述参数列表的产生式：

#margin-note[$italic("Factor") arrow.r #tt("name")$ 是图 3.5 中的规则 11。]

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.25em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [11], [#it[Factor]], [$arrow.r$], [`name`],
  [12], [], [$bar$], [`name` #underline[`[`] #it[ArgList] #underline[`]`]],
  [13], [], [$bar$], [`name` #underline[`(`] #it[ArgList] #underline[`)`]],
  [15], [#it[ArgList]], [$arrow.r$], [#it[Expr] #it[MoreArgs]],
  [16], [#it[MoreArgs]], [$arrow.r$], [`,` #it[Expr] #it[MoreArgs]],
  [17], [], [$bar$], [$epsilon.alt$],
))

规则 11、12、13 都以 `name` 开头，所以它们的 START 集完全相同。前瞻符号为 `name` 时，语法分析器要展开 #it[Factor]，却没有任何依据在规则 11、12、13 之间做出选择。一个单词的前瞻不足以决定这个选择。这时，可以改写文法，使 START 集互不相交：

#margin-note[两个单词的前瞻足以处理这种情形。然而，无论前瞻多长（只要有限），总能设计出一个文法，使这样长的前瞻仍然不够用。]

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.25em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [11], [#it[Factor]], [$arrow.r$], [`name` #it[Arguments]],
  [12], [#it[Arguments]], [$arrow.r$], [#underline[`[`] #it[ArgList] #underline[`]`]],
  [13], [], [$bar$], [#underline[`(`] #it[ArgList] #underline[`)`]],
  [14], [], [$bar$], [$epsilon.alt$],
))

#margin-term([提取左公因子（Left factoring）], [从一组产生式中把公共前缀提取出来的过程。])

这种改写称为#it[提取左公因子];（left factoring），它把 #it[Factor] 的推导分成两步：第一步匹配原规则 11、12、13 的公共前缀；第二步识别三个不同的后缀：#underline[`[`] #it[ArgList] #underline[`]`]、#underline[`(`] #it[ArgList] #underline[`)`] 和 $epsilon.alt$。为此它新增了非终结符 #it[Arguments];，把 #it[Factor] 的各个候选后缀移到 #it[Arguments] 的展开中。

如果某个非终结符有多个右部共享同一个前缀，就可以提取左公因子，把这个公共前缀之后的识别交给一个新的非终结符。对于下面这样的非终结符及其产生式：

#align(center)[
  $A arrow.r alpha beta_1 bar alpha beta_2 bar dots.h bar alpha beta_n bar gamma_1 bar gamma_2 bar dots.h bar gamma_j$
]

其中 $alpha$ 是公共前缀，各个 $gamma_i$ 是不以 $alpha$ 开头的右部。变换引入一个新的非终结符 $B$，表示 $alpha$ 之后的各个候选后缀，并把原产生式改写为：

#align(center)[
  $A arrow.r alpha B bar gamma_1 bar gamma_2 bar dots.h bar gamma_j$ \
  $B arrow.r beta_1 bar beta_2 bar dots.h bar beta_n$
]

要对整个文法提取左公因子，必须系统地检查每个非终结符，找出公共前缀，施行上述变换。例如，在上面的模式中，还必须考虑对 $B$ 的右部继续提取左公因子，因为其中两个或更多的 $beta_i$ 可能还有公共前缀。所有公共前缀都消除后，过程终止。

提取左公因子往往能消除回溯的需要。然而，有些上下文无关语言根本没有无回溯文法，必须用更通用的技术来分析，例如下一节介绍的 LR(1) 语法分析器。习题 3.10 给出了一个没有无回溯文法、却能由 LR(1) 语法分析器分析的语言。

对于任意上下文无关文法，编译器编写者都可以系统地消除左递归，并对公共前缀提取左公因子。这样改造后可能得到无回溯文法；但一般来说，任意给定一个上下文无关语言，它是否有无回溯文法，是#it[不可判定的];（undecidable）。

=== 3.3.2　自顶向下的递归下降语法分析器

无回溯文法很适合用一种称为#it[递归下降];（recursive descent）的方式做简单高效的语法分析。递归下降语法分析器由一组相互递归的过程组成，文法中的每个非终结符对应一个过程。非终结符 $A$ 的过程负责识别输入流中的一个 $A$；要识别 $A$ 的某个右部中的非终结符 $B$，语法分析器只需调用 $B$ 的过程。于是，文法本身直接指导了语法分析器的实现。

#eac-fig("3.10", [表达式的递归下降语法分析器。], panels(
  cols: 2,
  algo(
    (0, [`Main()` `/*` $italic("Goal") arrow.r italic("Expr")$ `*/`]),
    (1, [$"word" arrow.l "NextWord()"$;]),
    (1, [*if* (`Expr()`) *then*]),
    (2, [*if* (`word = eof`) *then*]),
    (3, [报告成功]),
    (2, [*else* `Fail()`;]),
    (1, [*else* `Fail()`;]),
    none,
    (0, [`Fail()`]),
    (1, [报告语法错误]),
    (1, [尝试错误恢复或退出]),
    none,
    (0, [`Expr()` `/*` $italic("Expr") arrow.r italic("Term") med italic("Expr")'$ `*/`]),
    (1, [*if* (`Term()`) *then*]),
    (2, [*return* `ExprPrime()`;]),
    (1, [*else* `Fail()`;]),
    none,
    (0, [`ExprPrime()`]),
    (1, [`/*` $italic("Expr")' arrow.r #tt("+") med italic("Term") med italic("Expr")'$]),
    (2, [$bar #tt("-") med italic("Term") med italic("Expr")'$ `*/`]),
    (1, [*if* (`word = +` *or* `word = -`) *then*]),
    (2, [$"word" arrow.l "NextWord()"$;]),
    (2, [*if* (`Term()`) *then*]),
    (3, [*return* `ExprPrime()`;]),
    (2, [*else* `Fail()`;]),
    (1, [`/*` $italic("Expr")' arrow.r epsilon.alt$ `*/`]),
    (1, [*else if* (`word =` #underline[`)`] *or* `word = eof`) *then*]),
    (2, [*return true*;]),
    (1, [*else* `Fail()`;]),
    none,
    (0, [`Term()` `/*` $italic("Term") arrow.r italic("Factor") med italic("Term")'$ `*/`]),
    (1, [*if* (`Factor()`) *then*]),
    (2, [*return* `TermPrime()`;]),
    (1, [*else* `Fail()`;]),
  ),
  block(width: 100%, {
    algo(
      (0, [`TermPrime()`]),
      (1, [`/*` $italic("Term")' arrow.r #tt("×") med italic("Factor") med italic("Term")'$]),
      (2, [$bar #tt("÷") med italic("Factor") med italic("Term")'$ `*/`]),
      (1, [*if* (`word = ×` *or* `word = ÷`) *then*]),
      (2, [$"word" arrow.l "NextWord()"$;]),
      (2, [*if* (`Factor()`) *then*]),
      (3, [*return* `TermPrime()`;]),
      (2, [*else* `Fail()`;]),
      (1, [`/*` $italic("Term")' arrow.r epsilon.alt$ `*/`]),
      (1, [*else if* (`word = +` *or* `word = -` *or*]),
      (3, [`word =` #underline[`)`] *or* `word = eof`) *then*]),
      (2, [*return true*;]),
      (1, [*else* `Fail()`;]),
      none,
      (0, [`Factor()`]),
      (1, [`/*` $italic("Factor") arrow.r$ #underline[`(`] $italic("Expr")$ #underline[`)`] `*/`]),
      (1, [*if* (`word =` #underline[`(`]) *then*]),
      (2, [$"word" arrow.l "NextWord()"$;]),
      (2, [*if* (*not* `Expr()`) *then* `Fail()`;]),
      (2, [*if* (`word !=` #underline[`)`]) *then* `Fail()`;]),
      (2, [$"word" arrow.l "NextWord()"$;]),
      (2, [*return true*;]),
      (1, [`/*` $italic("Factor") arrow.r #tt("num") bar #tt("name")$ `*/`]),
      (1, [*else if* (`word = num` *or* `word = name`) *then*]),
      (2, [$"word" arrow.l "NextWord()"$;]),
      (2, [*return true*;]),
      (1, [*else* `Fail()`;]),
    )
    v(4.2em)
  }),
))

回想表达式文法中关于 $italic("Term")'$ 的规则：

#align(center, table(
  columns: (auto, auto, auto, auto, auto),
  align: (center, left, center, left, center),
  stroke: none,
  inset: (x: 0.6em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header(table.cell(colspan: 4, align: center)[*产生式*], [*START 集*]),
  [6], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$], [{ `×` }],
  [7], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$], [{ `÷` }],
  [8], [], [$bar$], [$epsilon.alt$], [{ `eof`, `+`, `-`, #underline[`)`] }],
))

为识别 $italic("Term")'$，我们编写例程 #it[TermPrime()];。它遵循一个简单的模式：根据各右部的 START 集在三条规则（或语法错误）之间选择，然后对选中的右部，在代码中依次直接检查其中的各个符号。

要检查一个非终结符（比如 $A$），代码只需调用 $A$ 的过程；要检查终结符（例如 `name`），代码直接比较，若成功，就调用词法分析器 #it[NextWord()] 推进输入流；匹配 $epsilon.alt$ 产生式时，代码不调用 #it[NextWord()];。图 3.10 给出了表达式递归下降语法分析器的伪代码。看右上角 #it[TermPrime] 的实现：它正是按这个模式，显式地拿各个 START 集中的符号做检查，并把规则 6 和 7 的代码合在了一起。

构造完整的递归下降语法分析器，策略很清楚：为每个非终结符写一个过程，识别它的各个候选右部。这些过程相互调用以识别非终结符，通过直接匹配识别终结符。每个例程要么返回表示成功的标志，要么调用 #it[Fail];。

对于小型文法，编译器编写者可以很快地手写出递归下降语法分析器。递归下降语法分析器能给出准确、有用的错误信息；生成这类信息的自然位置，就是分析器没有找到期望的终结符的地方，在本例中即 #it[ExprPrime];、#it[TermPrime] 和 #it[Factor] 内部。

=== 3.3.3　表驱动的 LL(1) 语法分析器

#eac-fig("3.11", [LL(1) 骨架语法分析器。], algo(
  (0, [$"word" arrow.l "NextWord()"$]),
  (0, [将 `eof` 压入 `Stack`]),
  (0, [将开始符号 $S$ 压入 `Stack`]),
  none,
  (0, [*while* (`true`) *do*]),
  (1, [$"focus" arrow.l "Stack"$ 栈顶元素]),
  (1, [*if*（$"focus" = #tt("eof")$ *and* $"word" = #tt("eof")$）]),
  (2, [*then* 报告成功并跳出循环]),
  (1, [*else if*（$"focus" in T$ *or* $"focus" = #tt("eof")$）*then*]),
  (2, [*if* $"focus"$ 匹配 $"word"$ *then*]),
  (3, [弹出 `Stack` 栈顶]),
  (3, [$"word" arrow.l "NextWord()"$]),
  (2, [*else* 报告在寻找 $"focus"$ 中的符号时出错]),
  (1, [*else* 　`//` $"focus"$ 是非终结符]),
  (2, [*if* `Table[focus, word]` 是 $A arrow.r beta_1 beta_2 dots.h beta_k$ *then*]),
  (3, [弹出 `Stack` 栈顶]),
  (3, [*for* $i arrow.l k$ *to* $1$ *by* $-1$ *do*]),
  (4, [*if*（$beta_i != epsilon.alt$）*then*]),
  (5, [将 $beta_i$ 压入 `Stack`]),
  (2, [*else* 报告展开 $"focus"$ 时出错]),
))

#eac-fig("3.12", [右递归表达式文法的 LL(1) 语法分析表。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
  align: (left, center, center, center, center, center, center, center, center, center),
  stroke: none,
  inset: (x: 0.65em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([], [`eof`], [`+`], [`-`], [`×`], [`÷`], [#underline[`(`]], [#underline[`)`]], [`num`], [`name`]),
  [#it[Goal]], [], [], [], [], [], [0], [], [0], [0],
  [#it[Expr]], [], [], [], [], [], [1], [], [1], [1],
  [$italic("Expr")'$], [4], [2], [3], [], [], [], [4], [], [],
  [#it[Term]], [], [], [], [], [], [5], [], [5], [5],
  [$italic("Term")'$], [8], [8], [8], [6], [7], [], [8], [], [],
  [#it[Factor]], [], [], [], [], [], [9], [], [10], [11],
)))

#margin-term([语法分析器生成器（Parser generator）], [一种根据规格说明（通常是类似 BNF 的文法）来构建语法分析器的工具。])

有了 START 集，就可以为无回溯文法自动生成自顶向下语法分析器。为此，我们构建一种称为#it[语法分析器生成器];（parser generator）的工具，由它构造 FIRST、FOLLOW 和 START 集，再用 START 集构建自顶向下语法分析器。

#margin-note[无回溯文法通常也称为 LL(1) 文法。]

构建自顶向下语法分析器的一种方案，是生成表驱动的 LL(1) 语法分析器。任何无回溯文法都可以用于 LL(1) 语法分析器。“LL(1)”这个名称来自这类语法分析器的特点：从左到右（#underline[L];eft to right）扫描输入，找出最左（#underline[L];eftmost）推导，使用 #underline[1] 个符号的前瞻。

要构建 LL(1) 语法分析器，编译器编写者写出一个右递归的无回溯文法，由语法分析器生成器构建实际的语法分析器。大多数 LL(1) 语法分析器生成器都使用图 3.11 那样的表驱动骨架语法分析器，由生成器构造分析表。图 3.12 是右递归表达式文法的 LL(1) 分析表。

在骨架语法分析器中，变量 #it[focus] 保存部分构造的语法分析树下边缘上下一个必须匹配的文法符号，作用与图 3.3 的自顶向下语法分析器中相同。LL(1) 分析表把（非终结符，前瞻符号）二元组映射为产生式，其中前瞻符号是终结符或 `eof`：给定非终结符 $A$ 和前瞻符号 $w$，$"Table"[A, w]$ 给出正确的展开。

图 3.13(a) 的例子展示了 LL(1) 表达式语法分析器处理输入串 `a + b × c` 的动作。中间一列是分析器栈的内容，即语法分析树下边缘中尚未匹配的部分。语法分析器把 $italic("Expr")'$ 从栈中弹出后，栈顶露出 `eof`，而前瞻符号也（隐含地）是 `eof`，分析成功结束。

#eac-fig("3.13", [LL(1) 语法分析示例。], [
  #figs.ch03-fig-3-13-a
  #v(0.8em)
  #figs.ch03-fig-3-13-b
])

#eac-fig("3.14", [LL(1) 分析表构造算法。], algo(
  (0, [*for each* 非终结符 $A$ *do*]),
  (1, [$"Table"[A, #tt("eof")] arrow.l "error"$]),
  (1, [*for each* 终结符 $w$ *do*]),
  (2, [$"Table"[A, w] arrow.l "error"$]),
  none,
  (1, [*for each* 形如 $A arrow.r beta$ 的产生式 $p$ *do*]),
  (2, [*for each* 终结符 $w in "START"(A arrow.r beta)$ *do*]),
  (3, [$"Table"[A, w] arrow.l p$]),
  (2, [*if* $#tt("eof") in "START"(A arrow.r beta)$]),
  (3, [*then* $"Table"[A, #tt("eof")] arrow.l p$]),
))

如图 3.13(a) 所示，LL(1) 语法分析器是高效的，运行时间与推导的规模成正比。推导中的每个文法符号它都压栈一次、弹栈一次；不可能指望语法分析器用更少的步骤构造出推导。

再看 LL(1) 语法分析器处理非法输入串 `x + ÷ y` 的动作，如图 3.13(b) 所示。它识别出第一个 `name` 和 `+`；这时栈顶是 #it[Term];，前瞻符号是 `÷`，分析表中的相应表项是 #it[error];。

#it[Table] 每个非终结符一行，每个终结符（以及 `eof`）一列。填表的算法很直接，它假定文法的 START 集已经算好。

图 3.14 中的构造算法给每条产生式编号，并把表中每一项初始化为 #it[error];。然后，对每条产生式 $A arrow.r beta$ 和每个符号 $w in "START"(A arrow.r beta)$，把第 $A$ 行、第 $w$ 列的表项设为这条产生式的编号。对于右递归表达式文法，这样得到的就是图 3.12 中的分析表。

对于满足 LL(1) 条件（见第 3.3.1 节，原书第 111 页）的文法，这个算法在 $O(|P| times |T|)$ 时间内生成正确的分析表，其中 $P$ 是产生式集合，$T$ 是终结符集合。

如果算法把多个产生式编号写进同一个表项 $"Table"[A, w]$，就说明 $A$ 有多个右部的 START 集都含有 $w$，违反了 LL(1) 条件。由于 #it[Table] 初始化为 #it[error];，构表程序可以在每次赋值前检查表项是否已经不是 #it[error]，及时报告冲突。

除了表驱动的语法分析器，LL(1) 语法分析器生成器也可以直接输出递归下降语法分析器。过程与构造表驱动的 LL(1) 语法分析器类似：语法分析器生成器先构造 FIRST、FOLLOW 和 START 集，然后遍历文法规则左部出现的每个非终结符，为它生成一个识别其各个右部的小过程，在代码中用 START 集做分支判断。这样的系统既有递归下降语法分析器的速度和局部性，又有由文法自动生成的便利。

#section-review([
  自顶向下语法分析器简单、紧凑、高效。它们可以用多种方式实现，包括手写的递归下降语法分析器和自动生成的 LL(1) 语法分析器。这类语法分析器在分析的每一点都确切地知道合法输入串中下一个可能出现哪些单词，因此能够给出准确而有用的错误信息。

  大多数程序设计语言构造都可以用无回溯文法表达，所以这些技术应用很广。要求同一个非终结符的各个右部的 START 集两两不相交，这一限制并没有严重削弱 LL(1) 文法的实用性。自顶向下预测语法分析器的主要缺陷是无法处理左递归。
], [
  + 要构建高效的自顶向下语法分析器，编译器编写者必须以某种受约束的形式表达源语言。请解释，为了适合高效的自顶向下语法分析，必须对源语言文法施加哪些限制。
  + 请举出手写的递归下降语法分析器相对于自动生成的表驱动 LL(1) 语法分析器的两项可能的优势，以及表驱动 LL(1) 语法分析器相对于递归下降实现的两项优势。
])

== 3.4　自底向上语法分析

自底向上语法分析器从程序中的单词出发，倒推回开始符号 $S$，以此找出输入串的推导。可以把这个过程想象为从语法分析树的叶出发，逐步向上构建，直到树根。对于推导

#align(center)[
  $italic("Start") = gamma_0 arrow.r gamma_1 arrow.r gamma_2 arrow.r dots.h arrow.r gamma_(n-1) arrow.r gamma_n = mono("sentence")$
]

自底向上语法分析器根据当前句型 $gamma_i$ 和文法，反复找出产生式 $A arrow.r beta$ 以及 $gamma_i$ 中的位置 $k$，使得把 $gamma_i$ 中结束于位置 $k$ 的 $beta$ 替换为 $A$，恰好得到推导中的前一个句型 $gamma_(i-1)$。

#eac-fig("3.15", [简单的移进-归约语法分析器。], algo(
  (0, [将 $italic("INVALID")$ 压入栈中]),
  (0, [$italic("word") arrow.l italic("NextWord")()$]),
  (0, [*repeat until*（栈顶 $= S$ *and* $italic("word") = mono("eof")$）*do*]),
  (1, [*if* 栈顶为句柄 $A arrow.r beta$ *then*]),
  (2, [\/\/ 将 $beta$ 归约为 $A$]),
  (2, [从栈中弹出 $|beta|$ 个符号]),
  (2, [将 $A$ 压入栈中]),
  (1, [*else if* $(italic("word") != mono("eof"))$ *then*]),
  (2, [\/\/ 将 $italic("word")$ 移进栈中]),
  (2, [将 $italic("word")$ 压入栈中]),
  (2, [$italic("word") arrow.l italic("NextWord")()$]),
  (1, [*else* \/\/ 语法分析器需要移进，但输入已耗尽]),
  (2, [抛出语法错误]),
  (0, [报告成功]),
))

序对 $chevron.l A arrow.r beta, k chevron.r$ 描述了从 $gamma_i$ 到 $gamma_(i-1)$ 的转换，我们称它为#it[句柄];（handle）。语法分析器反复在当前的边缘上寻找句柄，把 $beta$ 重写为 $A$。在无二义文法的合法推导中，对所有 $0 < i <= n$，每个 $gamma_i$ 都应当恰好有一个句柄。

#margin-term([句柄（Handle）], [句型 $gamma_i$ 的#it[句柄];是一个序对 $chevron.l A arrow.r beta, k chevron.r$：$beta$ 出现在该句型中，右端位于位置 $k$，并且把 $beta$ 替换为 $A$ 得到推导中的前一个句型 $gamma_(i-1)$。])

自底向上语法分析器的工作，就是找出为输入程序定义合法推导的那一串句柄。图 3.15 是移进-归约语法分析器的高层算法。

语法分析器反复执行一个简单的过程：把单词，即词法分析器送来的 $chevron.l #it[词素], #it[语法类别] chevron.r$ 序对，一个个移进栈中，直到栈上出现句柄。句柄总是右端位于栈顶。找到 $A arrow.r beta$ 的句柄时，语法分析器就把 $beta$ 对应的栈条目弹出，把代表 $A$ 的条目压栈。按自底向上语法分析的术语，这称为#it[归约];（reduce）动作。

语法分析器不断移进和归约，直到出现下面两种情况之一：

+ 语法分析器在栈顶发现文法的开始符号 $S$。如果栈顶是 $S$ 且前瞻单词是 #tt("eof")，语法分析成功；如果前瞻单词不是 #tt("eof")，说明还有输入没有处理。
+ 词法分析器返回了 #tt("eof")，而语法分析器还没能把栈归约为 $S$。这时它已经读完全部输入，却没有找到合法推导。语法分析器应当报告#it[语法错误];，即输入程序中有一个或多个错误。

#margin-note[这种发现错误的机制无法准确定位错误。LR(1) 语法分析器则能在出错的位置立即发现错误。]

实用的自底向上语法分析，关键在于能否高效地识别句柄。LR(1) 语法分析器实现了一种特别高效的句柄识别机制。整个第 3.4 节会多次回到句柄与句柄识别的话题。在此之前，我们先把自底向上语法分析器的高层描述说完。

设想把上述移进-归约语法分析器扩展一下，让它真正构造出语法分析树。每次移进都创建一个叶节点表示当前的前瞻符号，再调用词法分析器推进前瞻符号；每次归约都在部分构造的语法分析树顶上加一个代表非终结符的节点。这些代表非终结符的内部节点记录了在推导输入串的过程中发现的语法结构。

在语法分析的任何时刻，部分构造的语法分析树都代表分析的当前状态。每个叶节点代表一个单词；从左到右读这些叶节点，得到输入程序的一个前缀。叶节点上方的内部节点编码了语法分析器已经发现的那部分推导。语法分析器沿着这棵部分构造的语法分析树的上边缘推进，这条边缘恰好对应于正在构建的推导中的当前句型。

为了把边缘向上延伸，语法分析器要找出句柄 $chevron.l A arrow.r beta, k chevron.r$：$beta$ 出现在边缘中，右端位于位置 $k$，把 $beta$ 替换为 $A$ 就在边缘上得到推导中的前一个句型。（若当前边缘表示 $gamma_i$，归约后的边缘就表示 $gamma_(i-1)$。）这个过程倒着构建推导，即从句子推回开始符号，而不是从开始符号推向句子。

我们这个概念上的语法分析器倒着构建最右推导。这个顺序调和了词法分析器从左到右的扫描与语法分析器的最右推导之间的矛盾。在最右推导中，最左边的叶节点最后才展开；把顺序倒过来，自然就得到理想的行为：最左边的叶节点最先处理，最右边的最后处理。

每一步，移进-归约语法分析器都在部分构造的语法分析树的边缘上操作；从栈底到栈顶读栈中的内容，得到的正是推导中相应句型的一个前缀。由于每个句型都来自某个最右推导，栈顶之后尚未看到的后缀全由终结符组成。语法分析器需要更多右上下文时，只需调用词法分析器。

#eac-fig("3.16", [骨架 LR(1) 语法分析器。], algo(
  (0, [将 $chevron.l italic("INVALID"), italic("INVALID") chevron.r$ 压入栈中]),
  (0, [将 $chevron.l italic("start symbol"), s_0 chevron.r$ 压入栈中]),
  (0, [$italic("word") arrow.l italic("NextWord")()$]),
  (0, [*while* $(#tt("true"))$ *do*]),
  (1, [$italic("state") arrow.l$ 栈顶序对中的状态]),
  (1, [*if* $italic("Action")[italic("state"), italic("word")] =$ “#it[reduce] $A arrow.r beta$” *then*]),
  (2, [从栈中弹出 $|beta|$ 个序对]),
  (2, [$italic("state") arrow.l$ 栈顶序对中的状态]),
  (2, [将 $chevron.l A, italic("Goto")[italic("state"), A] chevron.r$ 压入栈中]),
  (1, [*else if* $italic("Action")[italic("state"), italic("word")] =$ “#it[shift] $s_i$” *then*]),
  (2, [将 $chevron.l italic("word"), s_i chevron.r$ 压入栈中]),
  (2, [$italic("word") arrow.l italic("NextWord")()$]),
  (1, [*else if* $italic("Action")[italic("state"), italic("word")] =$ “#it[accept]” *and* $italic("word") = mono("eof")$]),
  (2, [*then* 跳出循环]),
  (1, [*else* 抛出语法错误]),
  (0, [报告成功 `/*` 执行了“accept”分支 `*/`]),
))

对于无二义文法，最右推导是唯一的。对于一大类无二义文法，只凭 $gamma_i$（语法分析树的上边缘）和对输入流的有限前瞻，就能直接确定 $gamma_(i-1)$。换句话说，给定边缘 $gamma_i$ 和有限的前瞻，语法分析器能高效、确定地找出把 $gamma_i$ 归约为 $gamma_(i-1)$ 的句柄。

LR(1) 语法分析器是这类识别句柄的移进-归约语法分析器的一种特别高效的实现。它从左到右扫描输入，倒着构造最右推导；每一步都依据已分析过的历史和至多一个符号的前瞻来做决定。LR(1) 这个名称正来自这些性质：从左到右扫描（#underline[L]eft-to-right scan）、逆序的最右推导（#underline[R]everse rightmost derivation）、#underline[1] 个符号的前瞻（#underline[1] symbol of lookahead）。构造 LR(1) 语法分析器的工具如今已十分普及。

非形式地说，如果分析一个语言时，只需从左到右扫描一遍，并且只凭一个符号的前瞻确定分析动作，就能构造出逆序的最右推导，我们就说这个语言具有 LR(1) 性质。在实践中，检验一个文法是否具有 LR(1) 性质，最简单的办法就是让语法分析器生成器试着为它构造 LR(1) 语法分析器；构造失败，就说明它不是 LR(1) 文法。

本节其余部分详细介绍 LR(1) 语法分析的理论。第 3.4.1 节介绍 LR(1) 语法分析器及其工作过程；第 3.4.2 节给出构造 LR(1) 分析表的算法；最后，第 3.4.3 节说明把这个算法用于非 LR(1) 文法时会发生什么。

#eac-fig("3.17", [括号文法。], panels(
  cols: 2,
  [
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.28em),
      fill: (x, y) => if x == 0 { luma(88%) } else { none },
      [1], [#it[Goal]], [$arrow.r$], [#it[List]],
      [2], [#it[List]], [$arrow.r$], [#it[List] #it[Pair]],
      [3], [], [$bar$], [#it[Pair]],
      [4], [#it[Pair]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[List] #underline(offset: 1.5pt, tt(")"))],
      [5], [], [$bar$], [#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))],
    ))
    #v(0.4em)
    (a) 括号文法
  ],
  [
    #align(center, table(
      columns: (auto, auto, auto, auto, auto, auto),
      align: (center, center, center, center, center, center),
      stroke: (x, y) => if y == 1 { (bottom: 0.6pt + luma(60%)) } else { none },
      inset: (x: 0.55em, y: 0.25em),
      fill: (_, y) => if y < 2 { luma(88%) } else { none },
      table.header(
        [],
        table.cell(colspan: 3)[*Action 表*],
        table.cell(colspan: 2)[*Goto 表*],
        [*状态*], [#tt("eof")], [#underline(offset: 1.5pt, tt("("))], [#underline(offset: 1.5pt, tt(")"))], [#it[List]], [#it[Pair]],
      ),
      [0], [], [s 3], [], [1], [2],
      [1], [acc], [s 3], [], [], [4],
      [2], [r 3], [r 3], [], [], [],
      [3], [], [s 7], [s 8], [5], [6],
      [4], [r 2], [r 2], [], [], [],
      [5], [], [s 7], [s 10], [], [9],
      [6], [], [r 3], [r 3], [], [],
      [7], [], [s 7], [s 12], [11], [6],
      [8], [r 5], [r 5], [], [], [],
      [9], [], [r 2], [r 2], [], [],
      [10], [r 4], [r 4], [], [], [],
      [11], [], [s 7], [s 13], [], [9],
      [12], [], [r 5], [r 5], [], [],
      [13], [], [r 4], [r 4], [], [],
    ))
    #v(0.4em)
    (b) 括号文法的 #it[Action] 与 #it[Goto] 表
  ],
))

=== 3.4.1　LR(1) 语法分析算法

对于自底向上语法分析器（例如表驱动的 LR(1) 语法分析器），最关键的一步是找出下一个句柄。高效地找出句柄，是高效的自底向上语法分析的关键。LR(1) 语法分析器使用一个句柄识别自动机，把它编码为两张表，传统上称为 #it[Action]（动作表）和 #it[Goto]（转移表）。图 3.16 是一个简单的表驱动 LR(1) 语法分析器。

骨架 LR(1) 语法分析器解释 #it[Action] 表和 #it[Goto] 表，逐一找出输入串逆序最右推导中的各个句柄。每找到一个句柄 $chevron.l A arrow.r beta, k chevron.r$，它就在当前句型（即部分构造的语法分析树的上边缘）上把位于 $k$ 处的 $beta$ 归约为 $A$。骨架语法分析器并不显式地构造语法分析树，而是把树的上边缘的前缀保存在栈中。栈的每个条目是一个序对 $chevron.l A, s chevron.r$，其中 $A$ 是文法符号，$s$ 是语法分析器的状态。这些状态把一次次归约连成完整的分析过程。变量 #it[word] 保存前瞻符号，即紧跟在栈中内容之后的第一个单词。

#margin-note[栈上前缀之后的部分全由终结符组成，其中第一个单词就是前瞻符号。]

为了找到下一个句柄，LR(1) 语法分析器不断把符号移进栈中，直到自动机在栈顶发现某个句柄的右端。一旦得到句柄 $A arrow.r beta$，语法分析器就做归约，把 $beta$ 替换为 $A$：从栈中弹出 $beta$ 的所有符号及其状态，再把 $A$ 及其新状态压栈。#it[Action] 表与 #it[Goto] 表协同工作，按文法规定的次序把动作（移进与归约）和状态串起来，从而找出最右推导（如果存在的话）。

#margin-note[借助栈，LR(1) 语法分析器让句柄中的位置 $k$ 恒定不变，因而不必写明。这一简化使句柄的集合成为有限集，从而能用 DFA 识别。]

为了说得具体些，考虑图 3.17(a) 的文法，它描述了正确嵌套的括号组成的语言。(b) 给出了这个文法的 #it[Action] 表与 #it[Goto] 表，它们编码了括号语言的句柄识别自动机。

#eac-fig("3.18", [LR(1) 语法分析器在 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 上的状态变化。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (center, center, center, left, center, center),
  stroke: (x: none, y: 0.4pt + luma(80%)),
  inset: (x: 0.6em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(88%) } else { none },
  table.header([*迭代*], [*状态*], [*单词*], [*栈*], [*句柄*], [*动作*]),
  [0], [—], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [—],
  [1], [0], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 3]],
  [2], [3], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 8]],
  [3], [8], [#tt("eof")], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #underline(offset: 1.5pt, tt(")")) med 8 chevron.r$], [#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))], [#it[reduce 5]],
  [4], [2], [#tt("eof")], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[Pair] med 2 chevron.r$], [#it[Pair]], [#it[reduce 3]],
  [5], [1], [#tt("eof")], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[List] med 1 chevron.r$], [#it[List]], [#it[accept]],
)))

图 3.18 是这个语法分析器处理输入串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”的一系列动作。每一行对应一次迭代；第一行是语法分析器的初始状态；最后一列是分析表为这次迭代指定的动作。

#margin-note[栈中的符号 #tt("$") 代表序对 $chevron.l #it[INVALID], #it[INVALID] chevron.r$。]

第一次迭代开始时，栈上还没有句柄。#it[Action] 表指示语法分析器把 #underline(offset: 1.5pt, tt("(")) 移进栈中，转到状态 3。第二次迭代开始时，栈上仍没有句柄；#it[Action] 表让语法分析器把 #underline(offset: 1.5pt, tt(")")) 移进栈中，转到状态 8。

第三次迭代时，栈上有句柄 $italic("Pair") arrow.r underline(mono("(")) med underline(mono(")"))$，其右端恰在栈顶。#it[Action] 表指示语法分析器把 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 归约为 #it[Pair]。根据栈中 #it[Pair] 下面的状态 0 和符号 #it[Pair]，语法分析器转到状态 $italic("Goto")[0, italic("Pair")] = 2$。

#margin-note[句柄链 $(5, 3, 1)$ 按逆序给出了最右推导。]

第四次迭代时，#it[Pair] 在栈顶。语法分析器找到句柄 $italic("List") arrow.r italic("Pair")$，做归约，转到状态 $italic("Goto")[0, italic("List")] = 1$。最后，在状态 1，语法分析器找到句柄 $italic("Goal") arrow.r italic("List")$，接受输入。

#margin-note[#it[accept] 是一种特殊的动作，表示在前瞻符号为 #tt("eof") 时归约到目标符号。]

对于输入 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))，语法分析器做了两次移进、两次归约和一次接受。一般说来，LR(1) 语法分析器的耗时与输入串的长度（每个单词一次移进）和推导的长度（每步推导一次归约）成正比。因此，推导的长度是语法分析时间的一个下界。

#eac-fig("3.19", [LR(1) 语法分析器在 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 上的状态变化。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (center, center, center, left, center, center),
  stroke: (x: none, y: 0.4pt + luma(80%)),
  inset: (x: 0.55em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(88%) } else { none },
  table.header([*迭代*], [*状态*], [*单词*], [*栈*], [*句柄*], [*动作*]),
  [0], [—], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [—],
  [1], [0], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 3]],
  [2], [3], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 7]],
  [3], [7], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 7 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 12]],
  [4], [12], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 7 chevron.r chevron.l #underline(offset: 1.5pt, tt(")")) med 12 chevron.r$], [#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))], [#it[reduce 5]],
  [5], [6], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #it[Pair] med 6 chevron.r$], [#it[Pair]], [#it[reduce 3]],
  [6], [5], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #it[List] med 5 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 10]],
  [7], [10], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #it[List] med 5 chevron.r chevron.l #underline(offset: 1.5pt, tt(")")) med 10 chevron.r$], [#underline(offset: 1.5pt, tt("(")) #it[List] #underline(offset: 1.5pt, tt(")"))], [#it[reduce 4]],
  [8], [2], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[Pair] med 2 chevron.r$], [#it[Pair]], [#it[reduce 3]],
  [9], [1], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[List] med 1 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 3]],
  [10], [3], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[List] med 1 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 8]],
  [11], [8], [#tt("eof")], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[List] med 1 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #underline(offset: 1.5pt, tt(")")) med 8 chevron.r$], [#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))], [#it[reduce 5]],
  [12], [4], [#tt("eof")], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[List] med 1 chevron.r chevron.l #it[Pair] med 4 chevron.r$], [#it[List] #it[Pair]], [#it[reduce 2]],
  [13], [1], [#tt("eof")], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #it[List] med 1 chevron.r$], [#it[List]], [#it[accept]],
)))

图 3.19 是语法分析器处理输入“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”的情形。它做了六次移进、六次归约和一次接受。图 3.20 给出了第 1 次到第 12 次迭代结束时部分构造的语法分析树。如果需要，接受动作还可以为符号 #it[Goal] 加一个根节点。每幅图顶部标有迭代序号和一个灰色长条，灰条中是部分语法分析树的上边缘，即 LR(1) 语法分析器栈上的符号序列。

==== 句柄识别

LR(1) 语法分析器的运行，核心在于它能在栈上找到句柄。回看图 3.18 中语法分析器处理串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”的动作：第 1、2 次迭代时栈顶没有句柄，所以它移进；第 3、4、5 次迭代时，它都在栈顶找到了句柄。

- *第 3 次迭代（状态 8）*：栈顶的 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 构成了规则 5 的句柄。$italic("Action")\[8, mono("eof")\] = italic("Action")\[8, underline(mono("("))\] = italic("reduce 5")$。
- *第 4 次迭代（状态 2）*：栈顶的 #it[Pair] 构成了规则 3 的句柄。$italic("Action")\[2, mono("eof")\] = italic("Action")\[2, underline(mono("("))\] = italic("reduce 3")$。
- *第 5 次迭代（状态 1）*：若前瞻符号为 #tt("eof")，栈顶的 #it[List] 构成规则 1 的句柄。$italic("Action")\[1, mono("eof")\] = italic("accept")$。对于其他前瞻符号，#it[List] 不是句柄。

#eac-fig("3.20", [为 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 构造的部分语法分析树序列。], figs.ch03-fig-3-20)

在这两个例子中，语法分析器三次把 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 识别为句柄。三次的后续行为各不相同，取决于栈上 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 下面的状态所编码的左上下文。比较这三种情形，就能看出栈上的状态如何编码左上下文，并引导此后的分析。

在图 3.18 的第一个例子中，语法分析器在状态 8 找到句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))，此时前瞻为 #tt("eof")。句柄下面的状态是 0，而 $italic("Goto")[0, italic("Pair")] = 2$。在状态 2，前瞻 #tt("eof") 引起按规则 3 归约，然后接受输入。

如果在状态 2 遇到的前瞻是 #underline(offset: 1.5pt, tt(")")) 而不是 #tt("eof")，语法分析器就会报错；而前瞻 #underline(offset: 1.5pt, tt("(")) 会引起按规则 3 归约，为识别后面更多的括号做准备。

图 3.19 的第二个例子两次找到句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))。第一次在第 4 次迭代：语法分析器处于状态 12，前瞻为 #underline(offset: 1.5pt, tt(")"))，此前它已先后把 #underline(offset: 1.5pt, tt("("))、#underline(offset: 1.5pt, tt("(")) 和 #underline(offset: 1.5pt, tt(")")) 移进栈中。此时 $italic("Action")\[12, underline(mono(")")) \] = italic("reduce 5")$。#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 下面的状态是 3，而 $italic("Goto")\[3, italic("Pair")\] = 6$，在这个状态下，后面再出现 #underline(offset: 1.5pt, tt(")")) 是合法的。句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 还出现在第 11 次迭代：此时栈上 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 下面的状态是 1，且 $italic("Goto")\[1, italic("Pair")\] = 4$。在状态 4，前瞻为 #tt("eof") 或 #underline(offset: 1.5pt, tt("(")) 都会引起把 #it[List] #it[Pair] 归约为 #it[List]，前瞻为 #underline(offset: 1.5pt, tt(")")) 则引发错误。

#it[Action] 表和 #it[Goto] 表与栈配合，使语法分析器能记住先前的左上下文，并根据它采取不同的动作。正是这种上下文信息，使语法分析器三次识别出句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 时都能正确处理。讨论 #it[Action] 表和 #it[Goto] 表的构造时，我们还会回到这个问题。

==== 分析错误的输入串

为了看看 LR(1) 语法分析器如何发现语法错误，考虑它处理输入串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")"))”的一系列动作。

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (center, center, center, left, center, center),
  stroke: (x: none, y: 0.4pt + luma(80%)),
  inset: (x: 0.6em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(88%) } else { none },
  table.header([*迭代*], [*状态*], [*单词*], [*栈*], [*句柄*], [*动作*]),
  [0], [—], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [—],
  [1], [0], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 3]],
  [2], [3], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 8]],
  [3], [8], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #underline(offset: 1.5pt, tt(")")) med 8 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[error]],
))

初始状态和前两次迭代与第一个例子“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”完全相同：语法分析器把 #underline(offset: 1.5pt, tt("(")) 和 #underline(offset: 1.5pt, tt(")")) 移进栈中。在 `while` 循环的第三次迭代，语法分析器读取 $italic("Action")\[8, underline(mono(")")) \]$，发现这是一个无效表项，于是报错。

LR(1) 语法分析器发现语法错误的机制很简单：遇到无效表项。它能在尽可能早的时刻发现错误，即只读入足以证明输入非法的单词，绝不多读。这一性质把错误准确地定位在输入中的特定位置。借助当时可用的上下文和文法知识，LR(1) 语法分析器能给出质量不错的诊断信息。

#margin-note[准确定位错误是 LR(1) 语法分析器的一大优点。]

==== 使用 LR 语法分析器

LR 语法分析的关键在于构造 #it[Action] 表和 #it[Goto] 表。这两张表编码了给定文法的逆序最右推导中可能出现的所有合法的归约序列。这样的序列数量极其庞大，但文法本身约束了归约发生的顺序。

编译器编写者当然可以手工构造 #it[Action] 表和 #it[Goto] 表。然而，构表算法需要一丝不苟、繁琐的簿记，这正是应当自动化、交给计算机去做的那类任务。能自动完成这一构造的程序已经随处可见。下一小节介绍一种构造 LR(1) 分析表的算法。

有了 LR(1) 语法分析器生成器，编译器编写者的职责就是写出文法，并保证它具有 LR(1) 性质。实际上，语法分析器生成器会指出哪些产生式引入了二义性，或者需要多于一个单词的前瞻才能区分移进和归约。学习构表算法时，我们会看到这些问题是怎么产生的，如何解决，以及如何理解 LR(1) 语法分析器生成器给出的各种诊断信息。

==== 使用更多前瞻符号

LR(1) 语法分析器背后的思想，实际上定义了一族按前瞻符号个数区分的语法分析器。LR($k$) 语法分析器至多使用 $k$ 个前瞻符号。额外的前瞻使 LR(2) 语法分析器能识别比 LR(1) 语法分析器更多的文法。看似矛盾的是，增加前瞻并不能扩大这些语法分析器所能识别的#it[语言];：对所有 $k > 1$，LR(1) 语法分析器与 LR($k$) 语法分析器接受的语言完全相同。只不过，同一个语言的 LR(1) 文法可能比 LR(2) 或 LR(3) 文法更复杂。

=== 3.4.2　构造 LR(1) 表

为了给文法构造 #it[Action] 表与 #it[Goto] 表，LR(1) 语法分析器生成器先建立句柄识别自动机的模型，再用它来填这两张表。这个模型称为 #it[LR(1) 规范项目集族];（canonical collection of sets of LR(1) items），它表示语法分析器所有可能的状态以及状态之间的转移。这个构造会让人想起第 2.4.3 节的子集构造。

#margin-figure(caption: [括号文法], [
  #align(center, table(
    columns: (auto, auto, auto, auto),
    align: (center, left, center, left),
    stroke: none,
    inset: (x: 0.45em, y: 0.25em),
    fill: (x, y) => if x == 0 { luma(88%) } else { none },
    [1], [#it[Goal]], [$arrow.r$], [#it[List]],
    [2], [#it[List]], [$arrow.r$], [#it[List] #it[Pair]],
    [3], [], [$bar$], [#it[Pair]],
    [4], [#it[Pair]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[List] #underline(offset: 1.5pt, tt(")"))],
    [5], [], [$bar$], [#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))],
  ))
])

我们用两个例子来说明构表算法。第一个是图 3.17(a) 的括号文法（边注中再次给出）。它足够小，适合作为贯穿本节的例子；又足够大，能展示构造过程的一些复杂之处。第二个例子在第 3.4.3 节，是经典的 if–then–else 二义性的抽象版本。由于这个文法是二义的，构表会失败；这个例子将突出说明哪些情形会导致构表失败。

==== LR(1) 项目

在 LR(1) 语法分析器中，#it[Action] 表和 #it[Goto] 表编码了语法分析每一步中关于句柄和潜在句柄的信息。构表算法用 #it[LR(1) 项目];表示句柄、潜在句柄以及与之关联的前瞻符号。一个 LR(1) 项目 $[A arrow.r beta med bullet med gamma, mono("a")]$ 由以下部分组成：一条产生式 $A arrow.r beta gamma$；一个占位符 $bullet$，用于标明栈顶在产生式右部中所处的位置；以及一个作为前瞻符号的特定终结符 #tt("a")。

#margin-term([LR(1) 项目（LR(1) item）], [$[A arrow.r beta med bullet med gamma, mono("a")]$，其中 $A arrow.r beta gamma$ 是一条文法产生式，$bullet$ 表示语法分析器栈顶的位置，而 #tt("a") 是文法中的一个终结符。])

构表算法构造出 LR(1) 规范项目集族 $cal(C) thin cal(C) = { sans("CC")_0, sans("CC")_1, sans("CC")_2, dots.h, sans("CC")_n }$。每个 $sans("CC")_i in cal(C) thin cal(C)$ 代表 LR(1) 语法分析器的一个有效格局（configuration），即语法分析器的一个状态。它包含一个或多个 LR(1) 项目，表示这个分析状态下的句柄或潜在句柄。在深入构表的细节之前，需要对 LR(1) 项目再做些说明。

对于产生式 $A arrow.r beta gamma$ 和前瞻符号 #tt("a")，占位符 $bullet$ 的位置可以产生三种不同的项目，各有各的含义。无论哪种，规范项目集族中某个集合 $sans("CC")_i$ 包含这个项目，都表明语法分析器到目前为止看到的输入与“文法中出现一个后跟 #tt("a") 的 $A$”相容。$bullet$ 在项目中的位置区分了这三种情形：

#eac-fig("3.21", [括号文法的 LR(1) 项目。], align(center, {
  set text(size: 8.4pt)
  table(
    columns: (auto, auto, auto, auto),
    align: (left, left, left, left),
    stroke: none,
    inset: (x: 0.35em, y: 0.30em),
    [$\[italic("Goal") arrow.r bullet med italic("List"), mono("eof")\]$],
    [$\[italic("List") arrow.r bullet med italic("List") med italic("Pair"), mono("eof")\]$],
    [$\[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")), mono("eof")\]$],
    [$\[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")), mono("eof")\]$],

    [$\[italic("Goal") arrow.r italic("List") med bullet, mono("eof")\]$],
    [$\[italic("List") arrow.r italic("List") med bullet med italic("Pair"), mono("eof")\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")), mono("eof")\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")), mono("eof")\]$],

    [],
    [$\[italic("List") arrow.r italic("List") med italic("Pair") med bullet, mono("eof")\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")), mono("eof")\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, mono("eof")\]$],

    [$\[italic("List") arrow.r bullet med italic("Pair"), mono("eof")\]$],
    [$\[italic("List") arrow.r bullet med italic("List") med italic("Pair"), med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, mono("eof")\]$],
    [$\[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")), med underline(mono("("))\]$],

    [$\[italic("List") arrow.r italic("Pair") med bullet, mono("eof")\]$],
    [$\[italic("List") arrow.r italic("List") med bullet med italic("Pair"), med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")), med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")), med underline(mono("("))\]$],

    [$\[italic("List") arrow.r bullet med italic("Pair"), med underline(mono("("))\]$],
    [$\[italic("List") arrow.r italic("List") med italic("Pair") med bullet, med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")), med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, med underline(mono("("))\]$],

    [$\[italic("List") arrow.r italic("Pair") med bullet, med underline(mono("("))\]$],
    [$\[italic("List") arrow.r bullet med italic("List") med italic("Pair"), med underline(mono(")"))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")), med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")), med underline(mono(")"))\]$],

    [$\[italic("List") arrow.r bullet med italic("Pair"), med underline(mono(")"))\]$],
    [$\[italic("List") arrow.r italic("List") med bullet med italic("Pair"), med underline(mono(")"))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, med underline(mono("("))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")), med underline(mono(")"))\]$],

    [$\[italic("List") arrow.r italic("Pair") med bullet, med underline(mono(")"))\]$],
    [$\[italic("List") arrow.r italic("List") med italic("Pair") med bullet, med underline(mono(")"))\]$],
    [$\[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")), med underline(mono(")"))\]$],
    [$\[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, med underline(mono(")"))\]$],

    [], [],
    [$\[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")), med underline(mono(")"))\]$],
    [],

    [], [],
    [$\[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")), med underline(mono(")"))\]$],
    [],

    [], [],
    [$\[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, med underline(mono(")"))\]$],
    [],
  )
}))

+ $[A arrow.r bullet med beta gamma, mono("a")]$ 表示此处出现 $A$ 是合法的，接下来识别出 $beta$，就朝发现 $A$ 迈进了一步。这种项目称为#it[可能项];（possibility），它表示已见输入的一种可能的延续。
+ $[A arrow.r beta med bullet med gamma, mono("a")]$ 表示语法分析器已经识别出 $beta$，从状态 $[A arrow.r bullet med beta gamma, mono("a")]$ 前进了一步；接下来识别 $gamma$，是一种合法的走法。这种项目称为#it[部分完成项];（partially complete）。
+ $[A arrow.r beta gamma med bullet, mono("a")]$ 表示语法分析器在一个允许 $A$ 后跟 #tt("a") 的上下文中已经完整地找到了 $beta gamma$。如果此时前瞻符号恰好是 #tt("a")，这个项目就是句柄，语法分析器可以把 $beta gamma$ 归约为 $A$。这种项目称为#it[完成项];（complete）。

在 LR(1) 项目中，$bullet$ 左边的符号代表产生式中已识别部分提供的上下文，即#it[左上下文];（left context）。（栈上的状态以某种概括的形式编码了左上下文，实质上就是到目前为止的分析历史。）前瞻符号则提供了一个符号的#it[右上下文];（right context）。如果语法分析器处于一个包含 $[A arrow.r beta gamma med bullet, mono("a")]$ 的状态，而前瞻符号是 #tt("a")，它就有了一个句柄，应当把 $beta gamma$ 归约为 $A$。

图 3.21 列出了括号文法的全部 LR(1) 项目。左上角头两个项目特别值得注意。第一个项目 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 代表语法分析器的初始状态，即寻找一个能归约为 #it[Goal]、后跟 #tt("eof") 的串，每次语法分析都从这里开始。第二个项目 $[italic("Goal") arrow.r italic("List") med bullet, mono("eof")]$ 代表语法分析器期望的终止状态，即找到了一个能归约为 #it[Goal]、后跟 #tt("eof") 的串，它代表每一次成功的语法分析。所有合法的分析过程，都是按文法的指引把一串语法分析器状态连接起来：从包含 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 的状态开始，到包含 $[italic("Goal") arrow.r italic("List") med bullet, mono("eof")]$ 的状态结束。

==== 构造规范项目集族

为了构造 LR(1) 规范项目集族 $cal(C) thin cal(C)$，语法分析器生成器从初始状态 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 出发，建立一个涵盖所有可能转移的模型。算法把语法分析器每个可能的格局（即状态）表示为一个 LR(1) 项目集合，并对这些集合反复施行两种操作：求闭包（taking a closure）和计算转移（computing a transition）。

- `closure` 函数补全一个状态：给定一个核心项目集（core set of items），它把这些项目所蕴含的全部相关 LR(1) 项目加入集合。例如，凡是 $italic("Goal") arrow.r italic("List")$ 合法的地方，所有推导出 #it[List] 的产生式也都合法。因此，项目 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 蕴含 $[italic("List") arrow.r bullet med italic("List") med italic("Pair"), mono("eof")]$ 和 $[italic("List") arrow.r bullet med italic("Pair"), mono("eof")]$。`closure` 找出所有这样的项目，把它们加入该状态。
- `goto` 函数模拟从状态 $s$ 出发、在文法符号 $x$ 上转移的效果。为此，算法检查 $s$ 中的 LR(1) 项目，找出所有 $bullet$ 紧挨在 $x$ 之前的项目，把 $bullet$ 右移越过 $x$，把得到的新项目放进 `goto` 要返回的集合；最后调用 `closure` 补全这个新状态。

为了便于找到开始符号，我们要求文法只有一个开始符号，并且它不出现在任何产生式的右部。在括号文法中，这个符号就是 #it[Goal]。

项目 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 代表括号文法语法分析器的初始状态：每次合法的分析都要识别一个 #it[Goal]，后面紧跟 #tt("eof")。这个项目构成 $cal(C) thin cal(C)$ 中第一个状态 $sans("CC")_0$ 的核心。

#margin-note[如果文法中开始符号有多条产生式，每一条都会在 $sans("CC")_0$ 的核心中加入一个项目。]

==== 计算闭包

要由核心算出语法分析器完整的初始状态 $sans("CC")_0$，算法必须把核心中各项目所蕴含的全部项目加进来。图 3.22(a) 是完成这一计算的算法 `closure`。它遍历集合 $s$ 中的所有项目。如果某个项目中的 $bullet$ 紧挨在某个非终结符 $C$ 之前，那么对于每条推导出 $C$ 的产生式，`closure` 都要加入一个或多个项目，在每个这样构造出的项目中把 $bullet$ 放在右部的开头。

`closure` 背后的道理很清楚。若 $[A arrow.r beta med bullet med C delta, mono("a")] in s$，而语法分析器识别出一个 $C$，后面跟着 $delta mono("a")$，它就应当把 $beta C delta$ 归约为 $A$。`closure` 为每一种这样的可能都往 $s$ 中加入相应的项目。

#margin-note[这里，$beta$ 和 $delta$ 表示可能出现在 $C$ 之前或之后的符号串，二者都可以为空。]

#margin-note[据我们的经验，手工构造 LR(1) 表时，这里对 $"FIRST"(delta mono("a"))$ 的使用是人最容易出错的地方。]

对于产生式 $C arrow.r gamma$，`closure` 为 $"FIRST"(delta mono("a"))$ 中的每个终结符构造一个项目：在 $gamma$ 之前放上 $bullet$，并附上相应的前瞻符号。

#eac-fig("3.22", [LR(1) 表构造的辅助函数。], {
  set par(justify: false)
  set text(size: 7.9pt)
  panels(
    cols: 2,
    [
      #algo(
        (0, [$italic("closure")(s)$]),
        (1, [*while*（$s$ 仍在变化）*do*]),
        (2, [*for each* 项目 $[A arrow.r beta med bullet med C delta, mono("a")] in s$ *do*]),
        (3, [$italic("lookahead") arrow.l delta mono("a")$]),
        (3, [*for each* 产生式 $C arrow.r gamma in P$ *do*]),
        (4, [*for each* $mono("b") in "FIRST"(italic("lookahead"))$ *do*]),
        (5, [$s arrow.l s union {[C arrow.r bullet med gamma, mono("b")]}$]),
        (1, [*return* $s$]),
      )
      #v(0.4em)
      (a) `closure` 函数
    ],
    [
      #algo(
        (0, [$italic("goto")(s, x)$]),
        (1, [$t arrow.l emptyset$]),
        (1, [*for each* 项目 $i in s$ *do*]),
        (2, [*if* $i$ 为 $[alpha arrow.r beta med bullet med x delta, mono("a")]$ *then*]),
        (3, [$t arrow.l t union {[alpha arrow.r beta x med bullet med delta, mono("a")]}$]),
        (1, [*return* $italic("closure")(t)$]),
      )
      #v(0.4em)
      (b) `goto` 函数
    ],
  )
})

对于括号文法，构造过程先建立含有初始项目的集合 ${ \[italic("Goal") arrow.r bullet med italic("List"), mono("eof")\] }$，再求它的闭包，得到 $sans("CC")_0$：

#align(center)[
  $sans("CC")_0 = mat(
    delim: "{", align: #left,
    \[italic("Goal") arrow.r bullet med italic("List") \, med mono("eof")\] med \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med mono("eof")\];
    \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med mono("eof")\];
    \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med mono("eof")\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med mono("eof")\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\]
  )$
]

`closure` 又是一个不动点计算。这个三重嵌套循环要么往 $s$ 中添加项目，要么让 $s$ 保持不变，绝不从 $s$ 中删除项目。LR(1) 项目的总数有限，所以循环必然终止。三重循环看上去代价很高，但仔细一看就会发现，$s$ 中的每个项目其实只需处理一次；采用工作表（worklist）版本的算法就可以利用这一点提高效率。

==== 计算 `goto`

构表中的第二个关键操作是 `goto` 函数。`goto` 的输入是一个代表语法分析器状态的集合（即某个 $sans("CC")_i in cal(C) thin cal(C)$）和一个文法符号 $x$。由 $sans("CC")_i$ 和 $x$，它算出一个模型，表示语法分析器在状态 $sans("CC")_i$ 识别出符号 $x$ 之后所到达的状态。

如图 3.22(b) 所示，`goto` 接受一个 LR(1) 项目集合 $s$ 和一个文法符号 $x$，返回一个新的 LR(1) 项目集合。它遍历 $s$ 中的项目：每找到一个 $bullet$ 紧挨在 $x$ 之前的项目，就把 $bullet$ 右移越过 $x$，构造一个新项目，它代表语法分析器识别出 $x$ 之后的格局。`goto` 把这些新项目放进一个新集合，求闭包以补全语法分析器状态，然后返回这个新状态。

有了前面算出的 $sans("CC")_0$，构造过程就可以计算 $italic("goto")(sans("CC")_0, underline(mono("(")))$，求出语法分析器读入第一个 #underline(offset: 1.5pt, tt("(")) 之后的状态。`goto` 中的循环找出四个含有“$bullet med underline(mono("("))$”的项目。对每个这样的项目，`goto` 把 $bullet$ 移过 #underline(offset: 1.5pt, tt("("))，得到一个新项目。这四个项目构成新集合的核心，即下面最前面的四个项目。然后 `goto` 调用 `closure` 补全这个集合。在这次构造中，它记为 $sans("CC")_3$：

#align(center)[
  $sans("CC")_3 = mat(
    delim: "{", align: #left,
    \[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")) \, med underline(mono("("))\];
    \[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")) \, med underline(mono("("))\];
    \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono(")"))\];
    \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono(")"))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono(")"))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono(")"))\]
  )$
]

前四个项目由 `goto` 直接产生，其余项目由 `closure` 补充加入。

==== 构造算法

为构造 LR(1) 规范项目集族 $cal(C) thin cal(C)$，算法先算出初始集合 $sans("CC")_0$，然后系统地找出从 $sans("CC")_0$ 可达的每个语法分析器状态的项目集，再对每个新加入的集合重复这一过程，直到建出全部可达状态。图 3.23 给出了这个算法。

#eac-fig("3.23", [构造 LR(1) 规范项目集族的算法。], algo(
  (0, [$sans("CC")_0 arrow.l emptyset$]),
  (0, [*for each* 形如 $italic("Goal") arrow.r alpha$ 的产生式 *do*]),
  (1, [$sans("CC")_0 arrow.l sans("CC")_0 union {[italic("Goal") arrow.r bullet med alpha, mono("eof")]}$]),
  (0, [$sans("CC")_0 arrow.l italic("closure")(sans("CC")_0)$]),
  (0, [$cal(C) thin cal(C) arrow.l { sans("CC")_0 }$]),
  (0, [*while*（仍有新集合加入 $cal(C) thin cal(C)$）*do*]),
  (1, [*for each* 未标记的集合 $sans("CC")_i in cal(C) thin cal(C)$ *do*]),
  (2, [将 $sans("CC")_i$ 标记为已处理]),
  (2, [*for each* 在 $sans("CC")_i$ 的某个项目中紧跟在 $bullet$ 之后的 $x$ *do*]),
  (3, [$italic("temp") arrow.l italic("goto")(sans("CC")_i, x)$]),
  (3, [*if* $italic("temp") in.not cal(C) thin cal(C)$ *then*]),
  (4, [$cal(C) thin cal(C) arrow.l cal(C) thin cal(C) union { italic("temp") }$]),
  (3, [记录在 $x$ 上从 $sans("CC")_i$ 到 $italic("temp")$ 的转移]),
))

计算初始状态时，算法为左部是开始符号的每条产生式各构造一个 LR(1) 项目，对这些项目的并求 `closure`，得到 $sans("CC")_0$。

为了找出从 $sans("CC")_0$ 可达的所有状态，算法找出 $sans("CC")_0$ 的项目中紧跟在占位符后面的每个符号 $x$，对每个这样的 $x$ 计算 $italic("goto")(sans("CC")_0, x)$。如果这个集合还不在 $cal(C) thin cal(C)$ 中，就把它加进去。同时，算法还记录从 $sans("CC")_0$ 经 $x$ 到 $italic("goto")(sans("CC")_0, x)$ 的转移。

#eac-fig("3.24", [括号文法上 LR(1) 构造过程的追踪记录。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  align: (center, center, center, center, center, center, center),
  stroke: (x: none, y: 0.4pt + luma(80%)),
  inset: (x: 0.65em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(88%) } else { none },
  table.header([*迭代*], [*集合*], [#it[Goal]], [#it[List]], [#it[Pair]], [#underline(offset: 1.5pt, tt("("))], [#underline(offset: 1.5pt, tt(")"))]),
  [1], [$sans("CC")_0$], [$emptyset$], [$sans("CC")_1$], [$sans("CC")_2$], [$sans("CC")_3$], [$emptyset$],
  [2], [$sans("CC")_1$], [$emptyset$], [$emptyset$], [$sans("CC")_4$], [$sans("CC")_3$], [$emptyset$],
  [], [$sans("CC")_2$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_3$], [$emptyset$], [$sans("CC")_5$], [$sans("CC")_6$], [$sans("CC")_7$], [$sans("CC")_8$],
  [3], [$sans("CC")_4$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_5$], [$emptyset$], [$emptyset$], [$sans("CC")_9$], [$sans("CC")_7$], [$sans("CC")_10$],
  [], [$sans("CC")_6$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_7$], [$emptyset$], [$sans("CC")_11$], [$sans("CC")_6$], [$sans("CC")_7$], [$sans("CC")_12$],
  [], [$sans("CC")_8$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [4], [$sans("CC")_9$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_10$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_11$], [$emptyset$], [$emptyset$], [$sans("CC")_9$], [$sans("CC")_7$], [$sans("CC")_13$],
  [], [$sans("CC")_12$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [5], [$sans("CC")_13$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
)))

为了建出完整的规范项目集族，算法对族中此后的每个集合 $sans("CC")_i$ 重复这一过程。整个过程让人想起子集构造（见第 2.4.3 节；原书误作 2.6 节）。为了保证每个集合 $sans("CC")_i$ 只处理一次，算法采用了一种简单的标记方案：新集合创建时不加标记，处理时再标记，这样大大减少了调用 `goto` 和 `closure` 的次数。

#margin-note[用工作表（worklist）也能达到同样的效果。]

这个构造也是一个不动点计算。规范项目集族 $cal(C) thin cal(C)$ 是全体 LR(1) 项目的幂集的子集。`while` 循环使 $cal(C) thin cal(C)$ 的规模单调增长：它只往 $cal(C) thin cal(C)$ 中添加集合，从不删除。如果 LR(1) 项目共有 $n$ 个，$cal(C) thin cal(C)$ 至多有 $2^n$ 个元素。$2^n$ 是有限的，所以计算必定终止。

规范项目集族规模的这个上界其实相当宽松。例如，括号文法有 38 个 LR(1) 项目，产生的 $cal(C) thin cal(C)$ 却只有 14 个集合，远小于上界 $2^(38)$。对于更复杂的文法，#it[Action] 和 #it[Goto] 表的规模随 $|cal(C) thin cal(C)|$ 增长，$cal(C) thin cal(C)$ 的大小就成了实际问题。第 3.6 节将说明，编译器编写者和语法分析器生成器的开发者都可以设法缩小这些表。

#eac-fig("3.25", [括号文法的 LR(1) 规范项目集族。], align(center, {
  set text(size: 8.4pt)
  $
  sans("CC")_0 &= mat(
    delim: "{", align: #left,
    \[italic("Goal") arrow.r bullet med italic("List") \, med mono("eof")\];
    \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med mono("eof")\] med \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med mono("eof")\] med \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono("("))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\]
  ) \
  sans("CC")_1 &= mat(
    delim: "{", align: #left,
    \[italic("Goal") arrow.r italic("List") med bullet \, med mono("eof")\] med \[italic("List") arrow.r italic("List") med bullet med italic("Pair") \, med mono("eof")\] med \[italic("List") arrow.r italic("List") med bullet med italic("Pair") \, med underline(mono("("))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\]
  ) \
  sans("CC")_2 &= { \[italic("List") arrow.r italic("Pair") med bullet, mono("eof")\] med \[italic("List") arrow.r italic("Pair") med bullet, med underline(mono("("))\] } \
  sans("CC")_3 &= mat(
    delim: "{", align: #left,
    \[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")) \, med underline(mono("("))\];
    \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono(")"))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono(")"))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono(")"))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono(")"))\]
  ) \
  sans("CC")_4 &= { \[italic("List") arrow.r italic("List") med italic("Pair") med bullet, mono("eof")\] med \[italic("List") arrow.r italic("List") med italic("Pair") med bullet, med underline(mono("("))\] } \
  sans("CC")_5 &= mat(
    delim: "{", align: #left,
    \[italic("List") arrow.r italic("List") med bullet med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r italic("List") med bullet med italic("Pair") \, med underline(mono(")"))\] med \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")) \, med mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")) \, med underline(mono("("))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono(")"))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono(")"))\]
  ) \
  sans("CC")_6 &= { \[italic("List") arrow.r italic("Pair") med bullet, med underline(mono("("))\] med \[italic("List") arrow.r italic("Pair") med bullet, med underline(mono(")"))\] } \
  sans("CC")_7 &= mat(
    delim: "{", align: #left,
    \[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med italic("List") med underline(mono(")")) \, med underline(mono(")"))\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r underline(mono("(")) med bullet med underline(mono(")")) \, med underline(mono(")"))\];
    \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("List") med italic("Pair") \, med underline(mono(")"))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r bullet med italic("Pair") \, med underline(mono(")"))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono(")"))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono(")"))\]
  ) \
  sans("CC")_8 &= { \[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, med underline(mono("("))\] } \
  sans("CC")_9 &= { \[italic("List") arrow.r italic("List") med italic("Pair") med bullet, med underline(mono("("))\] med \[italic("List") arrow.r italic("List") med italic("Pair") med bullet, med underline(mono(")"))\] } \
  sans("CC")_10 &= { \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, mono("eof")\] med \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, med underline(mono("("))\] } \
  sans("CC")_11 &= mat(
    delim: "{", align: #left,
    \[italic("List") arrow.r italic("List") med bullet med italic("Pair") \, med underline(mono("("))\] med \[italic("List") arrow.r italic("List") med bullet med italic("Pair") \, med underline(mono(")"))\] med \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med bullet med underline(mono(")")) \, med underline(mono(")"))\];
    \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med italic("List") med underline(mono(")")) \, med underline(mono(")"))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono("("))\] med \[italic("Pair") arrow.r bullet med underline(mono("(")) med underline(mono(")")) \, med underline(mono(")"))\]
  ) \
  sans("CC")_12 &= { \[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, med underline(mono("("))\] med \[italic("Pair") arrow.r underline(mono("(")) med underline(mono(")")) med bullet, med underline(mono(")"))\] } \
  sans("CC")_13 &= { \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, med underline(mono("("))\] med \[italic("Pair") arrow.r underline(mono("(")) med italic("List") med underline(mono(")")) med bullet, med underline(mono(")"))\] }
  $
}))

==== 构造规范项目集族实例

第一个完整的例子是为括号文法构造 $cal(C) thin cal(C)$。图 3.24 概括了算法执行的各个步骤，图 3.25 列出了它建出的各个集合。

算法先计算 $italic("closure")([italic("Goal") arrow.r bullet med italic("List"), mono("eof")])$，得到 $sans("CC")_0$，然后着手构建语法分析器各种可能的格局。从图 3.24 的第 1 次迭代可以看到，$italic("goto")(sans("CC")_0, italic("List"))$ 得到 $sans("CC")_1$，$italic("goto")(sans("CC")_0, italic("Pair"))$ 得到 $sans("CC")_2$，$italic("goto")(sans("CC")_0, underline(mono("(")))$ 得到 $sans("CC")_3$。其余文法符号 #it[Goal] 和 #underline(offset: 1.5pt, tt(")")) 得到空集。在图 3.25 的每个集合 $sans("CC")_i$ 中，第一行是核心项目，其后各行是 `closure` 加入的项目。

#digression([上下文无关文法的分类], [
  可以按语法分析的难易程度，把全体上下文无关文法分成一个层次体系。本章区分了四类文法：任意上下文无关文法（arbitrary CFG）、LR(1) 文法、LL(1) 文法和正则文法（regular grammar，RG）。这些集合的包含关系如下图所示。

  #figs.ch03-dig-cfg-classes

  与限制更多的 LR(1) 文法或 LL(1) 文法相比，任意 CFG 的语法分析需要更多时间。例如，Earley 算法能分析任意 CFG，但最坏情况下的时间为 $O(n^3)$，$n$ 是输入的单词数。历来编译器编写者普遍认为 Earley 算法开销太大，难以实用。

  LR(1) 文法包含了无二义 CFG 中很大的一个子类。LR(1) 文法可以自底向上地分析，只需一遍线性的从左到右扫描和一个单词的前瞻。构造 LR(1) 语法分析器的工具也已广泛普及。

  LL(1) 文法是 LR(1) 文法的一个重要子集。LL(1) 文法可以自顶向下地分析，同样只需一遍线性的从左到右扫描和一个单词的前瞻。构造 LL(1) 语法分析器的工具也有很多；这类文法也很适合手写递归下降语法分析器。许多程序设计语言都可以用 LL(1) 文法描述。

  正则文法（RG）是 CFG 的一个子集，其产生式限于 $A arrow.r mono("a")$ 或 $A arrow.r mono("a") B$ 的形式，其中 $A, B in italic("NT")$，$mono("a") in T$。正则文法表达的语言恰好就是正则表达式表达的语言。

  几乎所有程序设计语言构造都可以写成 LR(1) 或 LL(1) 形式，所以绝大多数编译器使用的语法分析器都基于这两类 CFG 之一。有些语言构造落在 LR(1) 与 LL(1) 之间的缝隙里，但它们在实践中似乎用处不大。（参见习题 3.10 中的 Waite 文法。）
])

此后的迭代按图 3.24 与图 3.25 所示填满 $cal(C) thin cal(C)$ 的其余部分。不再有新集合加入 $cal(C) thin cal(C)$ 时，构造终止。

==== 填写分析表

得到文法的规范项目集族 $cal(C) thin cal(C)$ 之后，语法分析器生成器就可以遍历各个 $sans("CC")_i in cal(C) thin cal(C)$，填写 #it[Action] 表和 #it[Goto] 表。每个 $sans("CC")_i$ 成为一个语法分析器状态，其中的项目决定了 #it[Action] 表相应行中应填移进还是归约。

#eac-fig("3.26", [LR(1) 填表算法。], algo(
  (0, [*for each* $sans("CC")_i in cal(C) thin cal(C)$ *do*]),
  (1, [*for each* 项目 $I in sans("CC")_i$ *do*]),
  (2, [*if* $I$ 为 $[A arrow.r beta med bullet med c gamma, mono("a")]$ *and* $italic("goto")(sans("CC")_i, c) = sans("CC")_j$ *then*]),
  (3, [$italic("Action")[i, c] arrow.l$ “#it[shift] $j$”]),
  (2, [*else if* $I$ 为 $[A arrow.r beta med bullet, mono("a")]$ *then*]),
  (3, [$italic("Action")[i, mono("a")] arrow.l$ “#it[reduce] $A arrow.r beta$”]),
  (2, [*else if* $I$ 为 $[italic("Goal") arrow.r beta med bullet, mono("eof")]$ *then*]),
  (3, [$italic("Action")[i, mono("eof")] arrow.l$ “#it[accept]”]),
  (1, [*for each* $n in italic("NT")$ *do*]),
  (2, [*if* $italic("goto")(sans("CC")_i, n) = sans("CC")_j$ *then*]),
  (3, [$italic("Goto")[i, n] arrow.l j$]),
))

#it[Action] 表与 #it[Goto] 表中的状态转移，直接来自构造规范项目集族时记录的转移，如图 3.24 所示。

有三类项目会在 #it[Action] 表中生成表项：

#margin-note[同前，$beta$ 和 $delta$ 都可以为空，也可以同时为空。]

+ 形如 $[A arrow.r beta med bullet med c delta, mono("a")]$ 的项目表示，在寻找非终结符 $A$ 时，识别终结符 $c$ 是合法的下一步。它在当前状态那一行的 $c$ 列生成一个移进表项，识别器的下一个状态从构造过程的追踪表（图 3.24）中 $sans("CC")_i$ 行、$c$ 列查得。
+ 形如 $[A arrow.r beta med bullet, mono("a")]$ 的项目表示语法分析器已经找到了一个 $beta$。如果前瞻符号是 #tt("a")，这个项目就是句柄。因此，它在当前状态那一行的 #tt("a") 列生成一个按产生式 $A arrow.r beta$ 归约的表项。
+ 形如 $[italic("Goal") arrow.r beta med bullet, mono("eof")]$ 的项目（#it[Goal] 为开始符号）表示接受状态：语法分析器已经把输入流归约为 #it[Goal]，且前瞻符号为 #tt("eof")。它在当前状态那一行的 #tt("eof") 列生成接受（#it[accept]）动作。

#margin-note[填表的动作也可以直接合并到 $cal(C) thin cal(C)$ 的构造中。]

图 3.26 中的算法把这些规则具体化。对于 LR(1) 文法，它应当唯一地确定 #it[Action] 表与 #it[Goto] 表的每个表项。

填写 #it[Goto] 表时，算法不必重新计算 $italic("goto")(sans("CC")_i, n)$，只需查阅构造 $cal(C) thin cal(C)$ 时记录的转移。对于本例，这些信息就记录在图 3.24 的追踪表中。

填表算法不理会 $bullet$ 紧挨在非终结符之前的项目。移进动作在 $bullet$ 位于终结符之前时生成，归约和接受动作在 $bullet$ 位于产生式右端时生成。那么，如果 $sans("CC")_i$ 中有项目 $[A arrow.r beta med bullet med gamma delta, mono("a")]$，其中 $gamma in italic("NT")$，又会怎样？这个项目本身不生成表项，但它出现在集合中，会迫使 `closure` 把能生成表项的项目加进来。`closure` 发现 $bullet$ 紧挨在非终结符 $gamma$ 之前时，就把所有以 $gamma$ 为左部的产生式加入集合，并把 $bullet$ 放在它们右部的最前面。这实际上在 $sans("CC")_i$ 中实例化了 $"FIRST"(gamma)$：`closure` 找出每个 $x in "FIRST"(gamma)$，把相应的项目加入 $sans("CC")_i$，从而为每个这样的 $x$ 生成移进表项。

最终为括号文法生成的分析表见原书第 122 页的图 3.17(b)。这两张表加上骨架 LR(1) 语法分析器，就构成了一个能正常工作的括号语言语法分析器。

在实际中，LR(1) 语法分析器生成器还必须生成骨架 LR(1) 语法分析器所需的其他辅助表。例如，骨架语法分析器按 $A arrow.r beta$ 归约时，需要从栈中弹出 $|beta|$ 个序对，再把 $A$ 压栈。表生成器必须生成数据结构，把 #it[Action] 表的归约表项中记录的产生式（如 $A arrow.r beta$）映射到 $|beta|$ 和 $A$。还需要其他辅助表，例如把表示文法符号的整数编号映射回文本名称的表，以支持调试和诊断信息的输出。

==== 再论句柄识别

LR(1) 语法分析器之所以高效，是因为它在 #it[Action] 表和 #it[Goto] 表中嵌入了一套快速的句柄识别机制。规范项目集族 $cal(C) thin cal(C)$ 实际上就代表了文法的句柄识别 DFA。图 3.27 是括号文法的这个 DFA。

#margin-note[LR(1) 语法分析器把句柄的位置隐含地固定在栈顶，这大大减少了可能的句柄数目。]

既然括号语言不是正则语言，LR(1) 语法分析器为什么能用 DFA 寻找句柄呢？LR(1) 语法分析器依靠一个简单的事实：#it[句柄的集合是有限的];。句柄的集合恰好就是所有完成的 LR(1) 项目，即 $bullet$ 位于产生式最右端的那些项目。只含有限个句子的语言都能用 DFA 识别。产生式和前瞻符号都是有限的，完成项目也就是有限的，所以由句柄组成的语言是正则语言。

LR(1) 语法分析器运行时交替执行两类动作：移进与归约。移进模拟句柄识别 DFA 中的一步转移：语法分析器每把输入流中的一个单词移进栈中，就依据这个单词的语法类别在 DFA 中做一次转移。DFA 到达接受状态时，就引发归约。这时骨架语法分析器把句柄及其 DFA 状态从栈中弹出，露出开始寻找这个句柄之前的那个 DFA 状态，它就在栈上句柄左端的下面。

#margin-note[在图 3.27 中，基于非终结符的转移以灰色显示。]

#eac-fig("3.27", [括号文法的句柄识别 DFA。], figs.ch03-fig-3-27)

归约动作用句柄左部的非终结符在 DFA 中做一次转移：它根据露出的状态和这个非终结符在 #it[Goto] 表中查出转移，把由非终结符和新状态组成的序对压栈。实际上，每遇到分析中的一个新子目标，就相当于递归调用一次句柄识别 DFA；LR(1) 骨架语法分析器正是用归约动作来模拟这种递归调用。

LR(1) 语法分析器在识别句柄与归约之间交替前进。它不断把单词移进栈中，直到 DFA 到达某个接受状态，然后把句柄归约为其左部的非终结符。归约把一个个句柄识别阶段衔接起来：利用栈中露出的状态所编码的左上下文，在反映刚识别出的非终结符的状态下重新启动句柄识别 DFA。在图 3.19 对 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 的分析中，语法分析器为第一个 #underline(offset: 1.5pt, tt("(")) 压栈的状态，与在另一个 #underline(offset: 1.5pt, tt("(")) 之后读入 #underline(offset: 1.5pt, tt("(")) 时压栈的状态不同；正是这些压栈的状态使它能找出正确的句柄。

这个句柄识别 DFA 直接编码在 #it[Action] 表和 #it[Goto] 表中。每条深色边对应一个移进动作；例如 $italic("Action")\[1, underline(mono("(")) \]$ 中的 `shift 3`，在 DFA 中就是一条从 $sans("CC")_1$ 到 $sans("CC")_3$、标签为 #underline(offset: 1.5pt, tt("(")) 的边。每条灰色边对应归约之后的一次转移：若 $i$ 是露出的状态且 $italic("Goto")\[i, x\] = j$，DFA 中就有一条从 $sans("CC")_i$ 到 $sans("CC")_j$、标签为非终结符 $x$ 的灰色边。因此，图 3.27 中的 DFA 可以直接从图 3.17(b) 的 #it[Action] 表与 #it[Goto] 表中读出来。

=== 3.4.3　构表中的错误

LR(1) 构表的第二个例子，是边注中经典 if–then–else 结构的二义文法。为了让 $cal(C) thin cal(C)$ 的规模可控，我们把规则 2 和规则 3 中的“`if` #it[Expr] `then`”换成一个终结符 `ifthen`，把所有其他语句抽象为一个终结符 `assign`。这样得到的文法保留了原书第 93 页（第 3.2.3 节）原文法根本的二义性。

#margin-figure(caption: [简化的 `if-then-else` 文法], [
  #align(center, table(
    columns: (auto, auto, auto, auto),
    align: (center, left, center, left),
    stroke: none,
    inset: (x: 0.45em, y: 0.25em),
    fill: (x, y) => if x == 0 { luma(88%) } else { none },
    [1], [#it[Goal]], [$arrow.r$], [#it[Stmt]],
    [2], [#it[Stmt]], [$arrow.r$], [`ifthen` #it[Stmt]],
    [3], [], [$bar$], [`ifthen` #it[Stmt] `else` #it[Stmt]],
    [4], [], [$bar$], [`assign`],
  ))
])

#eac-fig("3.28", [`if-then-else` 文法上 LR(1) 构造过程的追踪记录。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  align: (center, center, center, center, center, center, center),
  stroke: (x: none, y: 0.4pt + luma(80%)),
  inset: (x: 0.6em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(88%) } else { none },
  table.header([*迭代*], [*项目集*], [#it[Goal]], [#it[Stmt]], [`ifthen`], [`else`], [`assign`]),
  [1], [$sans("CC")_0$], [$emptyset$], [$sans("CC")_1$], [$sans("CC")_2$], [$emptyset$], [$sans("CC")_3$],
  [2], [$sans("CC")_1$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_2$], [$emptyset$], [$sans("CC")_4$], [$sans("CC")_5$], [$emptyset$], [$sans("CC")_6$],
  [], [$sans("CC")_3$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [3], [$sans("CC")_4$], [$emptyset$], [$emptyset$], [$emptyset$], [$sans("CC")_7$], [$emptyset$],
  [], [$sans("CC")_5$], [$emptyset$], [$sans("CC")_8$], [$sans("CC")_5$], [$emptyset$], [$sans("CC")_6$],
  [], [$sans("CC")_6$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [4], [$sans("CC")_7$], [$emptyset$], [$sans("CC")_9$], [$sans("CC")_2$], [$emptyset$], [$sans("CC")_3$],
  [], [$sans("CC")_8$], [$emptyset$], [$emptyset$], [$emptyset$], [$sans("CC")_10$], [$emptyset$],
  [5], [$sans("CC")_9$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
  [], [$sans("CC")_10$], [$emptyset$], [$sans("CC")_11$], [$sans("CC")_5$], [$emptyset$], [$sans("CC")_6$],
  [6], [$sans("CC")_11$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$], [$emptyset$],
)))

规范项目集族的构造从计算 $sans("CC")_0 = italic("closure")([italic("Goal") arrow.r bullet med italic("Stmt"), mono("eof")])$ 开始。图 3.28 是完整构造过程的追踪记录，图 3.29 是得到的 LR(1) 规范项目集族。仔细看看这个文法的规范项目集族，就能明白构表算法如何暴露错误，填表算法又如何发现这些错误。

填表算法起初进展顺利，直到遇见 $sans("CC")_8$：

#align(center)[
  $sans("CC")_8 = mat(
    delim: "{", align: #left,
    1. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet \, med mono("eof")];
    2. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet \, med mono("else")];
    3. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt") \, med mono("eof")];
    4. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt") \, med mono("else")]
  )$
]

每个项目都会在 #it[Action] 表中生成一个表项。不幸的是，它们给 #it[Action] 表的同一个表项下了多重定义：项目 2 把 $italic("Action")[8, mono("else")]$ 设为“`reduce 2`”，项目 3 和项目 4 又都把它设为“`shift 10`”。（原书误称项目 3 把 $italic("Action")[8, mono("eof")]$ 设为“`shift 10`”，与项目 1 的“`reduce 2`”冲突；按图 3.26 的算法，项目 3 的移进填在 `else` 列，`eof` 列并无冲突。）这样的多重定义使构表失败。

这些多重定义正是二义文法的体现：对于某个合法句子，文法有两个不同的最右推导，表现为在某些合法的上下文中，面对同一个前瞻符号，语法分析器既可以移进，也可以归约。

#eac-fig("3.29", [`if-then-else` 文法的 LR(1) 规范项目集族。], align(center, {
  set text(size: 8.6pt)
  $
  sans("CC")_0 &= mat(
    delim: "{", align: #left,
    [italic("Goal") arrow.r bullet med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("eof")];
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("eof")]
  ) \
  sans("CC")_1 &= { [italic("Goal") arrow.r italic("Stmt") med bullet, mono("eof")] } \
  sans("CC")_2 &= mat(
    delim: "{", align: #left,
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("else")] med [italic("Stmt") arrow.r mono("ifthen") med bullet med italic("Stmt") \, med mono("eof")];
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("else")];
    [italic("Stmt") arrow.r mono("ifthen") med bullet med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("else")]
  ) \
  sans("CC")_3 &= { [italic("Stmt") arrow.r mono("assign") med bullet, mono("eof")] } \
  sans("CC")_4 &= { [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet, mono("eof")] med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt"), mono("eof")] } \
  sans("CC")_5 &= mat(
    delim: "{", align: #left,
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("else")] med [italic("Stmt") arrow.r mono("ifthen") med bullet med italic("Stmt") \, med mono("eof")];
    [italic("Stmt") arrow.r mono("ifthen") med bullet med italic("Stmt") \, med mono("else")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")];
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("else")] med [italic("Stmt") arrow.r mono("ifthen") med bullet med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")];
    [italic("Stmt") arrow.r mono("ifthen") med bullet med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("else")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("else")]
  ) \
  sans("CC")_6 &= { [italic("Stmt") arrow.r mono("assign") med bullet, mono("eof")] med [italic("Stmt") arrow.r mono("assign") med bullet, mono("else")] } \
  sans("CC")_7 &= mat(
    delim: "{", align: #left,
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")];
    [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med mono("else") med bullet med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("eof")]
  ) \
  sans("CC")_8 &= mat(
    delim: "{", align: #left,
    [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet \, med mono("eof")] med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet \, med mono("else")];
    [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt") \, med mono("else")]
  ) \
  sans("CC")_9 &= { [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") med bullet, mono("eof")] } \
  sans("CC")_10 &= mat(
    delim: "{", align: #left,
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") \, med mono("else")];
    [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") \, med mono("else")];
    [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med mono("else") med bullet med italic("Stmt") \, med mono("eof")] med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med mono("else") med bullet med italic("Stmt") \, med mono("else")];
    [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("eof")] med [italic("Stmt") arrow.r bullet med mono("assign") \, med mono("else")]
  ) \
  sans("CC")_11 &= { [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") med bullet, mono("eof")] med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med mono("else") med italic("Stmt") med bullet, mono("else")] }
  $
}))

这种冲突称为#it[移进-归约冲突];（shift-reduce conflict）。它的起因是文法中的规则 2 是规则 3 的前缀。编译器编写者需要按第 3.2.3 节的方法消除文法的二义性。

#margin-term([移进-归约错误（Shift-reduce error）], [LR(1) 构表算法试图把 #it[Action] 表的同一个表项同时定义为移进和归约时出现的错误。])

语法分析器生成器遇到这类冲突时，构表就失败了。语法分析器生成器应当向编译器编写者报告这个问题；然而，不提相关的 LR(1) 项目，就很难把这样的错误信息写清楚。因此，大多数语法分析器生成器只给出“#it[shift–reduce error]”之类的简短提示，同时提供某种途径，让用户（通常就是编译器编写者）查看所涉及的 LR(1) 项目。

另一种处理方式是，LR(1) 语法分析器生成器干脆总是偏向移进，以此解决移进-归约冲突。这一选择迫使语法分析器优先识别较长的产生式。对于 if–then–else 文法，这样的决定把每个 `else` 与最内层尚未匹配的 `ifthen` 结合，正是第 3.2.3 节消歧后的文法所规定的规则。

二义文法还可能引起#it[归约-归约冲突];（reduce-reduce conflict）。如果文法中有两条右部相同的产生式 $A arrow.r gamma delta$ 与 $B arrow.r gamma delta$，就会出现这种冲突：若某个状态 $sans("CC")_i$ 同时包含 $[A arrow.r gamma delta med bullet, mono("a")]$ 与 $[B arrow.r gamma delta med bullet, mono("a")]$，它就会为 $italic("Action")[i, mono("a")]$ 生成两个相互冲突的归约动作。同样，这一冲突反映了文法本身根本的二义性，编译器编写者必须消除它（见第 3.5.3 节）。

#margin-term([归约-归约错误（Reduce-reduce error）], [一种二义性错误：算法给 #it[Action] 表的同一个表项指定了两个不同的归约动作。])

手工判定文法是否具有 LR(1) 性质既繁琐又容易出错。既然 LR(1) 语法分析器生成器随处可得，检验文法是否具有 LR(1) 性质的首选办法，就是直接对它运行 LR(1) 语法分析器生成器：构造成功，文法就具有 LR(1) 性质。

#section-review([
  LR(1) 语法分析器广泛用于工业界和学术界构建的编译器。它们能接受很大一类语言，运行时间与所构造推导的规模成正比。许多实现语言都有现成的 LR(1) 语法分析器生成工具。

  LR(1) 构表算法是把理论优雅地用于实践的范例。它系统地为句柄识别 DFA 建立模型，并把它编码在 #it[Action] 表与 #it[Goto] 表中。这一构造需要对细节一丝不苟，正是最适合交给程序去自动完成的那类任务：在严格执行这类计算方面，语法分析器生成器比人可靠得多。尽管如此，熟练的编译器编写者仍应当理解这些算法，因为它们揭示了语法分析器的工作原理，以及生成器可能遇到哪些错误、这些错误如何产生、又该如何修正。
], [
  + 对于输入串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”，写出使用括号文法分析表的骨架 LR(1) 语法分析器每一步的执行情况。
  + 为边注中的 #it[SheepNoise] 文法构造 LR(1) 规范项目集族，再用它构造 #it[Action] 表和 #it[Goto] 表，并写出所得语法分析器处理输入“#underline(offset: 1.5pt, tt("baa")) #underline(offset: 1.5pt, tt("baa")) #underline(offset: 1.5pt, tt("baa"))”的动作序列。

  #margin-figure(caption: [#it[SheepNoise] 文法], [
    #align(center, table(
      columns: (auto, auto, auto),
      align: (left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.25em),
      [#it[SheepNoise]], [$arrow.r$], [`baa` #it[SheepNoise]],
      [], [$bar$], [`baa`],
    ))
  ])
])

== 3.5　实际问题

尽管如今已有高质量的语法分析器生成器，要构建一个好的语法分析器，编译器编写者仍需理解许多实际问题。本节探讨几个在实践中经常出现、对编译器的可用性影响很大的问题。

=== 3.5.1　错误恢复

程序员经常编译有语法错误的代码。事实上，人们公认编译器是发现这类错误最快的途径。在这种用法下，编译器必须在一次语法分析中找出尽可能多的语法错误。因此，编译器编写者希望语法分析器能从出错状态转到一个可以继续分析的状态。

本章前面的示例语法分析器发现语法错误时的行为都一样：报告问题，立即停止。这样做避免了编译器在不正确的程序上继续浪费时间，却使编译器每次编译至多只能发现一个语法错误。用这样的编译器找出一个代码文件中的全部语法错误，将是一个漫长而痛苦的过程。

语法分析器应当在每次编译中发现尽可能多的语法错误。这要求语法分析器有从错误中“恢复”（recover）的机制，即转到一个可以继续分析的状态。常见的做法是选定一个或多个单词，供语法分析器用来使输入流与内部状态重新同步。遇到错误时，语法分析器不断丢弃输入符号，直到找到一个同步词（synchronizing word），再把内部状态重置为与“刚识别出这个同步词”相符的状态。

在类 Algol 语言中，分号通常用作语句分隔符，因此常被选作同步词。出错时，语法分析器反复调用词法分析器，直到找到分号。然后，它不再停留在出错状态，而是转到成功识别一条完整语句（例如非终结符 #it[Stmt]）后本应进入的状态。

在递归下降语法分析器中，代码只需不断丢弃单词，直到遇见分号，然后让控制回到语句分析例程报告成功的那一点。这可能需要操纵运行时栈，或者使用 C 语言中 `setjmp` 和 `longjmp` 那样的非局部跳转。

在 LR(1) 语法分析器中，重新同步要复杂一些。语法分析器先丢弃输入直到遇见分号；然后在语法分析栈中向栈底方向查找，直到找到某个状态 $s$，使 $italic("Goto")[s, italic("Stmt")]$ 是合法的非出错表项。栈中第一个这样的状态代表包含错误的那条语句。错误恢复例程把栈上该状态以上的所有条目弹出，把 $italic("Goto")[s, italic("Stmt")]$ 给出的状态压栈，然后恢复正常的语法分析。

在表驱动的语法分析器（无论 LL(1) 还是 LR(1)）中，编译器编写者需要某种方式告诉语法分析器生成器在哪里同步。这可以用#it[错误产生式];（error production）来实现，即右部含有一个专门标示错误同步点的保留字，以及一个或多个同步词法单元的产生式。有了这样的构造，语法分析器生成器就能实现所期望的错误恢复行为。

当然，编译器不应当试图为有语法错误的程序生成并优化代码。这需要错误恢复机制与依次调用编译器各遍（pass）的驱动程序之间做个简单的握手，在语法分析失败之后终止后面的编译。

=== 3.5.2　一元运算符

经典表达式文法只有二元运算符，而代数记法中还有一元运算符，例如一元负号和绝对值。程序设计语言中还有其他一元运算符，包括自增（autoincrement）、自减（autodecrement）、取地址（address-of）、解引用（dereference）、布尔取反（boolean complement）和类型转换（typecast）。把这类运算符加入表达式文法需要格外小心。

考虑往经典表达式文法中加入一元绝对值运算符 $parallel$。绝对值的优先级应当高于 `×` 和 `÷`，但又要低于 #it[Factor]，以保证先求出括号中表达式的值，再应用 $parallel$。图 3.30(a) 是写这个文法的一种方式。加入这些规则后，文法仍是 LR(1) 的。它允许程序员对任意 #it[Factor] 取绝对值。

图 3.30(b) 是字符串 $parallel med mono("x") - 3$ 的语法分析树。它正确地表明，生成的代码必须先求 $parallel med mono("x")$ 的值，再做减法。这个文法不允许程序员写 $parallel med parallel med mono("x")$，因为这在数学上几乎没有意义。不过，它确实允许写 $parallel med (parallel med mono("x"))$，尽管这和 $parallel med parallel med mono("x")$ 一样没有意义。

#eac-fig("3.30", [向经典表达式文法中添加一元绝对值运算符。], panels(
  cols: 2,
  [
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [0], [#it[Goal]], [$arrow.r$], [#it[Expr]],
      [1], [#it[Expr]], [$arrow.r$], [#it[Expr] `+` #it[Term]],
      [2], [], [$bar$], [#it[Expr] `-` #it[Term]],
      [3], [], [$bar$], [#it[Term]],
      [4], [#it[Term]], [$arrow.r$], [#it[Term] `×` #it[Value]],
      [5], [], [$bar$], [#it[Term] `÷` #it[Value]],
      [6], [], [$bar$], [#it[Value]],
      [7], [#it[Value]], [$arrow.r$], [$parallel$ #it[Factor]],
      [8], [], [$bar$], [#it[Factor]],
      [9], [#it[Factor]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
      [10], [], [$bar$], [`num`],
      [11], [], [$bar$], [`name`],
    ))
    #v(0.4em)
    (a) 文法
  ],
  [
    #figs.ch03-p4-fig-3-30-b
    (b) $parallel med mono("x") - 3$ 的语法分析树
  ],
))

不能写 $parallel med parallel med mono("x")$，几乎不会限制语言的表达能力。然而，对于其他一元运算符，这个问题就严重得多。例如，C 程序员可能需要写 `**p` 来对声明为 `char **p;` 的变量做两次解引用。我们可以为 #it[Value] 加一条解引用产生式：$italic("Value") arrow.r mono("*") med italic("Value")$。得到的文法仍然是 LR(1) 的；即使把 $italic("Term") arrow.r italic("Term") med mono("×") med italic("Value")$ 中的 `×` 换成 `*`（像 C 那样重载运算符“#tt("*")”），它也仍然是 LR(1) 的。同样的方法也适用于一元负号。

=== 3.5.3　处理上下文相关的二义性

用同一个单词表示两种截然不同的含义，可能造成语法上的二义性。FORTRAN、PL/I 和 ADA 等好几种早期程序设计语言都出现过这个问题。这些语言既用圆括号括起数组引用的下标表达式，也用它括起子程序或函数的实参列表。对于 `fee(i,j)` 这样的引用，文法有两个推导：一个把它看作二维数组，另一个把它看作过程调用。要区分这两种情况，需要知道 `fee` 的声明类型，而这类信息在语法表面上看不出来。无论哪种情况，词法分析器都会把 `fee` 归类为 `name`。

经典表达式文法中没有这两种构造。我们可以加上由 #it[Factor] 推导出它们的产生式：

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.24em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [9], [#it[Factor]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
  [10], [], [$bar$], [`num`],
  [11], [], [$bar$], [`name`],
  [12], [], [$bar$], [#it[Subscript]],
  [13], [], [$bar$], [#it[Call]],
  [14], [#it[Subscript]], [$arrow.r$], [`name` #underline(offset: 1.5pt, tt("(")) #it[ArgList] #underline(offset: 1.5pt, tt(")"))],
  [15], [#it[Call]], [$arrow.r$], [`name` #underline(offset: 1.5pt, tt("(")) #it[ArgList] #underline(offset: 1.5pt, tt(")"))],
))

规则 14 和 15 展开成完全相同的右部，所以这个文法是二义的。LR(1) 构表程序会报告这两条产生式之间的归约-归约冲突。

#margin-note[第 3.3.1 节说过，为 #it[Subscript] 和 #it[Call] 使用不同的括号，同样可以消除这种二义性。]

消除这种二义性需要语法以外的知识。在自顶向下的递归下降语法分析器中，编译器编写者可以把 #it[Subscript] 和 #it[Call] 的代码合在一起，再加上检查名称声明类型的代码。而在用语法分析器生成器构建的表驱动语法分析器中，解决办法必须在工具提供的框架之内。

人们用过两种不同的办法。一种是把函数调用与数组引用合并成一条产生式。这把问题推迟到之后的翻译阶段，届时可以利用从声明得到的类型信息来消除歧义。语法分析器必须构造一种表示，保留两种解释所需的全部信息；之后的某一步再把这个引用改写为数组引用或函数调用。

#margin-note[对于自顶向下语法分析器，编译器编写者还需要对 `name` 的出现提取左公因子。]

另一种办法是让词法分析器按标识符的声明类型（而不是微语法）给标识符分类。这需要词法分析器与语法分析器之间的配合；只要源语言有先定义后使用（define-before-use）的规则，这种配合就不难安排。声明在使用之前就已经分析过，所以语法分析器可以把内部的符号表开放给词法分析器，让它把标识符分成不同的类别，例如 `variable-name` 和 `function-name`。这些类别作为不同的终结符（原书误作“非终结符”）出现在文法中。相应的产生式变为：

#margin-term([先定义后使用（Define-before-use）], [许多程序设计语言要求每个名称在代码中使用之前都必须先声明。])

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.24em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [14], [#it[Subscript]], [$arrow.r$], [`variable-name` #underline(offset: 1.5pt, tt("(")) #it[ArgList] #underline(offset: 1.5pt, tt(")"))],
  [15], [#it[Call]], [$arrow.r$], [`function-name` #underline(offset: 1.5pt, tt("(")) #it[ArgList] #underline(offset: 1.5pt, tt(")"))],
))

这样改写后，文法就不再有二义性。词法分析器在两种情况下返回不同的语法类别，语法分析器就能把它们区分开。

当然，语言设计者本来就可以避免这类二义性。C 和 BCPL 等语言为函数调用和数组元素引用规定了不同的语法，从而消除了这种二义性。

#section-review([
  错误定位、错误信息和错误恢复，对编译器用户的使用体验都至关重要。编译器编写者需要确保编译器发现尽可能多的错误，并尽可能清楚地报告错误的原因。

  一元运算符和二义的构造会使程序设计语言的文法变得复杂。编译器编写者可以通过调整文法、改变语法分析器与词法分析器之间的交互，或者二者结合，来处理这些问题。
], [
  + C 语言用方括号表示数组下标，用圆括号表示过程或函数调用。这一设计如何简化了 C 语法分析器的构造？
  + 上面的一元绝对值文法为一元运算符引入了一个新的终结符。考虑往经典表达式文法中加入一元负号：同一个终结符扮演两种截然不同的角色，是否会带来复杂性？请说明理由。
])

== 3.6　高级主题

要构建令人满意的语法分析器，编译器编写者必须理解文法与语法分析器设计的基础知识。有了一个能正常工作的语法分析器之后，往往还有办法进一步提高它的性能。本节探讨语法分析器构造中的两个具体问题。首先，我们考察缩短推导、从而加快语法分析的文法变换，这些思想对自顶向下和自底向上语法分析器都适用。其次，我们讨论如何变换文法以及 #it[Action] 表和 #it[Goto] 表，使表变小；这些技术只适用于 LR 语法分析器。

=== 3.6.1　优化文法

虽然语法分析如今已不占编译时间的主要部分，但编译器仍不应在语法分析上白白浪费时间。文法的具体形式直接影响语法分析所需的工作量。自顶向下和自底向上语法分析器都要构造推导：推导中的每条产生式，自顶向下语法分析器要做一次展开，自底向上语法分析器要做一次归约。因此，推导较短的文法，语法分析耗时也较少。

#eac-fig("3.31", [再看经典表达式文法。], panels(
  cols: 2,
  [
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [0], [#it[Goal]], [$arrow.r$], [#it[Expr]],
      [1], [#it[Expr]], [$arrow.r$], [#it[Expr] `+` #it[Term]],
      [2], [], [$bar$], [#it[Expr] `-` #it[Term]],
      [3], [], [$bar$], [#it[Term]],
      [4], [#it[Term]], [$arrow.r$], [#it[Term] `×` #it[Factor]],
      [5], [], [$bar$], [#it[Term] `÷` #it[Factor]],
      [6], [], [$bar$], [#it[Factor]],
      [7], [#it[Factor]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
      [8], [], [$bar$], [`num`],
      [9], [], [$bar$], [`name`],
    ))
    #v(0.4em)
    (a) 经典表达式文法
  ],
  [
    #figs.ch03-p4-fig-3-31-b
    (b) `a + 2 × b` 的语法分析树
  ],
))

编译器编写者常常可以改写文法，降低语法分析树的高度。这样可以减少自顶向下语法分析器的展开次数和自底向上语法分析器的归约次数。优化文法改变不了语法分析器的渐近时间复杂度，毕竟输入流中的每个符号在语法分析树中都必须有一个叶节点。然而，降低文法中频繁使用的部分（如表达式文法）的常数因子，带来的改善仍可能大到值得花这番工夫。

再看经典的左递归表达式文法，如图 3.31(a) 所示，它的 LR(1) 分析表见图 3.33。即使是简单的表达式，这个文法也会生成相当大的语法分析树。例如，图 3.31(b) 中 `a + 2 × b` 的语法分析树有 14 个节点。其中五个是消不掉的叶节点，因为改写文法不会使输入程序变短。然而，内部节点的数目和分布完全取决于推导。

只有一个子节点的内部节点都是优化的候选。节点序列 $italic("Expr") arrow.r italic("Term") arrow.r italic("Factor") arrow.r chevron.l #tt("name, a") chevron.r$ 为输入流中的一个单词就用了四个节点。把 #it[Factor] 的各个候选展开并入 #it[Term]，至少可以消去一层，即 #it[Factor] 那一层，如图 3.32(a) 所示。这一改动使 #it[Term] 的候选数增加到原来的三倍，却使语法分析树少了一层，如图 3.32(b) 所示。

#eac-fig("3.32", [#it[Term] 的替换产生式。], panels(
  cols: 2,
  [
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [4], [#it[Term]], [$arrow.r$], [#it[Term] `×` #underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
      [5], [], [$bar$], [#it[Term] `×` `name`],
      [6], [], [$bar$], [#it[Term] `×` `num`],
      [7], [], [$bar$], [#it[Term] `÷` #underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
      [8], [], [$bar$], [#it[Term] `÷` `name`],
      [9], [], [$bar$], [#it[Term] `÷` `num`],
      [10], [], [$bar$], [#underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
      [11], [], [$bar$], [`num`],
      [12], [], [$bar$], [`name`],
    ))
    #v(0.4em)
    (a) #it[Term] 的新产生式
  ],
  [
    #figs.ch03-p4-fig-3-32-b
    (b) `a + 2 × b` 的语法分析树
  ],
))

在 LR(1) 语法分析器中，这一改动消去了九次归约中的三次，五次移进则全部保留。对于等价的预测文法，自顶向下的递归下降语法分析器则会少做 14 次过程调用中的 3 次。

一般说来，右部只有一个符号的产生式都可以并掉。这类产生式称为#it[无用产生式];（useless production）。无用产生式有时也有特定的用途：使文法更紧凑，也许更易读，或者迫使推导呈现某种特定的形态。（回想一下，我们最初那个最简单的表达式文法虽然接受 `a + 2 × b`，却没有在语法分析树中编码任何优先级。）

第 5.3 节将讨论把计算与语法分析过程中的特定位置联系起来的方法。在那里，一条在语法上看似无用的产生式可能在翻译中起关键作用：它在推导中提供了一个可以触发特定动作的位置。

并掉无用产生式是有代价的。在 LR(1) 语法分析器中，它会使分析表变大。在我们的例子中，去掉 #it[Factor] 使 #it[Goto] 表少了一列，但为 #it[Term] 增加的产生式使 $cal(C) thin cal(C)$ 从 32 个集合增加到 46 个。于是，分析表少了一列，却多了 14 行。得到的语法分析器归约更少（因而更快），分析表却更大了。

在手写的递归下降语法分析器中，更大的文法可能使展开一个左部之前要比较的候选更多。编译器编写者有时可以合并分支情形来弥补增加的开销。例如，在图 3.10 的递归下降语法分析器中，例程 #it[ExprPrime] 里处理单词 `+` 和 `-` 的代码就合在了一起，因为语法分析器在这两种情况下的动作相同。

=== 3.6.2　缩小 LR(1) 表

遗憾的是，即使是很小的文法，生成的 LR(1) 表也可能相当大。原书第 150 页的图 3.33 是经典表达式文法的 #it[Action] 表和 #it[Goto] 表。缩小 LR(1) 表的技术有很多，本小节介绍其中三种。

==== 缩减文法

编译器编写者常常可以重新编码文法，减少产生式的数目。产生式越少，分析表通常也越小。例如，在经典表达式文法中，数与标识符之间的区别对于 #it[Goal]、#it[Expr]、#it[Term] 和 #it[Factor] 的产生式无关紧要。把两条产生式 $italic("Factor") arrow.r #tt("num")$ 和 $italic("Factor") arrow.r #tt("name")$ 换成一条 $italic("Factor") arrow.r #tt("val")$，文法就少了一条产生式。在 #it[Action] 表中，每个终结符各占一列；把 `num` 和 `name` 合成一个符号 `val`，就去掉了一列。当然，词法分析器也必须相应地为 `num` 和 `name` 返回同一个语法类别（即同一个单词）。

同样的思路也适用于把 `×` 和 `÷` 合成一个终结符 `muldiv`，把 `+` 和 `-` 合成一个终结符 `addsub`。每次这样的替换都减少一个终结符和一条产生式。这三项改动得到图 3.34(a) 中的缩减版表达式文法。这个文法生成的 $cal(C) thin cal(C)$ 更小，分析表的行就更少；终结符更少，列也随之减少。

#margin-note[把 `+` 和 `-` 合成一个类别，效果相当于第 3.6.1 节讨论的在自顶向下递归下降语法分析器中合并分支情形。]

得到的 #it[Action] 表与 #it[Goto] 表如图 3.34(b) 所示。#it[Action] 表有 132 个表项，#it[Goto] 表有 66 个表项，共 198 个。原文法的分析表则有 384 个表项。仅仅修改文法，就使表缩小了 48%。

编译器编写者能否合并产生式，还可能受其他因素限制。特别是，两条相似的产生式可能需要不同的语法制导翻译方案，因而不宜合并（见第 5.3 节）。

#margin-note[原书图 3.33 中归约动作的规则编号从 1 起算，比图 3.31(a) 的编号大 1：例如 r 4 指图 3.31(a) 的规则 3，即 $italic("Expr") arrow.r italic("Term")$。]

#eac-fig("3.33", [经典表达式文法的 #it[Action] 表与 #it[Goto] 表。], {
  set text(size: 0.78em)
  align(center, table(
    columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
    align: center,
    stroke: (x, y) => (
      bottom: if y == 1 { 0.6pt + luma(50%) } else { none },
      right: if x == 0 or x == 9 { 0.6pt + luma(50%) } else { none },
    ),
    inset: (x: 0.36em, y: 0.2em),
    fill: (_, y) => if y < 2 { luma(88%) } else { none },
    table.header(
      [],
      table.cell(colspan: 9)[*Action 表*],
      table.cell(colspan: 3)[*Goto 表*],
      [*状态*], [`eof`], [`+`], [`-`], [`×`], [`÷`], [#tt("(")], [#tt(")")], [`num`], [`name`], [#it[Expr]], [#it[Term]], [#it[Factor]],
    ),
    [0], [], [], [], [], [], [s 4], [], [s 5], [s 6], [1], [2], [3],
    [1], [acc], [s 7], [s 8], [], [], [], [], [], [], [], [], [],
    [2], [r 4], [r 4], [r 4], [s 9], [s 10], [], [], [], [], [], [], [],
    [3], [r 7], [r 7], [r 7], [r 7], [r 7], [], [], [], [], [], [], [],
    [4], [], [], [], [], [], [s 14], [], [s 15], [s 16], [11], [12], [13],
    [5], [r 9], [r 9], [r 9], [r 9], [r 9], [], [], [], [], [], [], [],
    [6], [r 10], [r 10], [r 10], [r 10], [r 10], [], [], [], [], [], [], [],
    [7], [], [], [], [], [], [s 4], [], [s 5], [s 6], [], [17], [3],
    [8], [], [], [], [], [], [s 4], [], [s 5], [s 6], [], [18], [3],
    [9], [], [], [], [], [], [s 4], [], [s 5], [s 6], [], [], [19],
    [10], [], [], [], [], [], [s 4], [], [s 5], [s 6], [], [], [20],
    [11], [], [s 21], [s 22], [], [], [], [s 23], [], [], [], [], [],
    [12], [], [r 4], [r 4], [s 24], [s 25], [], [r 4], [], [], [], [], [],
    [13], [], [r 7], [r 7], [r 7], [r 7], [], [r 7], [], [], [], [], [],
    [14], [], [], [], [], [], [s 14], [], [s 15], [s 16], [26], [12], [13],
    [15], [], [r 9], [r 9], [r 9], [r 9], [], [r 9], [], [], [], [], [],
    [16], [], [r 10], [r 10], [r 10], [r 10], [], [r 10], [], [], [], [], [],
    [17], [r 2], [r 2], [r 2], [s 9], [s 10], [], [], [], [], [], [], [],
    [18], [r 3], [r 3], [r 3], [s 9], [s 10], [], [], [], [], [], [], [],
    [19], [r 5], [r 5], [r 5], [r 5], [r 5], [], [], [], [], [], [], [],
    [20], [r 6], [r 6], [r 6], [r 6], [r 6], [], [], [], [], [], [], [],
    [21], [], [], [], [], [], [s 14], [], [s 15], [s 16], [], [27], [13],
    [22], [], [], [], [], [], [s 14], [], [s 15], [s 16], [], [28], [13],
    [23], [r 8], [r 8], [r 8], [r 8], [r 8], [], [], [], [], [], [], [],
    [24], [], [], [], [], [], [s 14], [], [s 15], [s 16], [], [], [29],
    [25], [], [], [], [], [], [s 14], [], [s 15], [s 16], [], [], [30],
    [26], [], [s 21], [s 22], [], [], [], [s 31], [], [], [], [], [],
    [27], [], [r 2], [r 2], [s 24], [s 25], [], [r 2], [], [], [], [], [],
    [28], [], [r 3], [r 3], [s 24], [s 25], [], [r 3], [], [], [], [], [],
    [29], [], [r 5], [r 5], [r 5], [r 5], [], [r 5], [], [], [], [], [],
    [30], [], [r 6], [r 6], [r 6], [r 6], [], [r 6], [], [], [], [], [],
    [31], [], [r 8], [r 8], [r 8], [r 8], [], [r 8], [], [], [], [], [],
  ))
})

#eac-fig("3.34", [缩减后的表达式文法及其分析表。], [
  #align(center, table(
    columns: (auto, auto, auto, auto),
    align: (center, left, center, left),
    stroke: none,
    inset: (x: 0.45em, y: 0.24em),
    fill: (x, _) => if x == 0 { luma(88%) } else { none },
    [1], [#it[Goal]], [$arrow.r$], [#it[Expr]],
    [2], [#it[Expr]], [$arrow.r$], [#it[Expr] `addsub` #it[Term]],
    [3], [], [$bar$], [#it[Term]],
    [4], [#it[Term]], [$arrow.r$], [#it[Term] `muldiv` #it[Factor]],
    [5], [], [$bar$], [#it[Factor]],
    [6], [#it[Factor]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[Expr] #underline(offset: 1.5pt, tt(")"))],
    [7], [], [$bar$], [`val`],
  ))
  #v(0.3em)
  (a) 缩减后的表达式文法
  #v(0.8em)
  #{
    set text(size: 0.84em)
    align(center, table(
      columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
      align: center,
      stroke: (x, y) => (
        bottom: if y == 1 { 0.6pt + luma(50%) } else { none },
        right: if x == 0 or x == 6 { 0.6pt + luma(50%) } else { none },
      ),
      inset: (x: 0.48em, y: 0.21em),
      fill: (_, y) => if y < 2 { luma(88%) } else { none },
      table.header(
        [],
        table.cell(colspan: 6)[*Action 表*],
        table.cell(colspan: 3)[*Goto 表*],
        [*状态*], [`eof`], [`addsub`], [`muldiv`], [#tt("(")], [#tt(")")], [`val`], [#it[Expr]], [#it[Term]], [#it[Factor]],
      ),
      [0], [], [], [], [s 4], [], [s 5], [1], [2], [3],
      [1], [acc], [s 6], [], [], [], [], [], [], [],
      [2], [r 3], [r 3], [s 7], [], [], [], [], [], [],
      [3], [r 5], [r 5], [r 5], [], [], [], [], [], [],
      [4], [], [], [], [s 11], [], [s 12], [8], [9], [10],
      [5], [r 7], [r 7], [r 7], [], [], [], [], [], [],
      [6], [], [], [], [s 4], [], [s 5], [], [13], [3],
      [7], [], [], [], [s 4], [], [s 5], [], [], [14],
      [8], [], [s 15], [], [], [s 16], [], [], [], [],
      [9], [], [r 3], [s 17], [], [r 3], [], [], [], [],
      [10], [], [r 5], [r 5], [], [r 5], [], [], [], [],
      [11], [], [], [], [s 11], [], [s 12], [18], [9], [10],
      [12], [], [r 7], [r 7], [], [r 7], [], [], [], [],
      [13], [r 2], [r 2], [s 7], [], [], [], [], [], [],
      [14], [r 4], [r 4], [r 4], [], [], [], [], [], [],
      [15], [], [], [], [s 11], [], [s 12], [], [19], [10],
      [16], [r 6], [r 6], [r 6], [], [], [], [], [], [],
      [17], [], [], [], [s 11], [], [s 12], [], [], [20],
      [18], [], [s 15], [], [], [s 21], [], [], [], [],
      [19], [], [r 2], [s 17], [], [r 2], [], [], [], [],
      [20], [], [r 4], [r 4], [], [r 4], [], [], [], [],
      [21], [], [r 6], [r 6], [], [r 6], [], [], [], [],
    ))
  }
  #v(0.3em)
  (b) 缩减后表达式文法的 #it[Action] 表与 #it[Goto] 表
])

==== 合并行或列

缩减文法可以显著缩小 #it[Action] 表和 #it[Goto] 表。即便如此，得到的分析表可能仍有改进的余地。以图 3.34(b) 中的表为例：#it[Action] 表中状态 0、6、7 的行完全相同，状态 4、11、15、17 的行也完全相同。表生成器可以合并相同的行或列，并相应地重新映射状态编号。合并上面两组相同的行之后，图 3.34(b) 中 #it[Action] 表的规模还能从 132 个表项减到 102 个，再缩小 23%。

#margin-note[两种技术合起来，使 #it[Action] 表从 288 个表项缩小到 102 个，降幅达 65%。]

使用合并后的表时，骨架语法分析器需要一张映射表，把语法分析器状态映射为 #it[Action] 表的行下标。表生成器也可以用类似的方法合并相同的列。单独检查 #it[Goto] 表，会得到另一种状态合并方式；特别是，所有全为零的行都应当压缩成一行。

有时，表生成器可以证明两行或两列只在其中一方为“出错”表项（图中以空白表示）的位置上不同。在图 3.33 中，`eof` 列与 `num` 列就只在其中一列为空白的位置上不同。合并这样的列，对正确的输入行为完全相同；但它会改变语法分析器面对错误输入时的行为，可能妨碍语法分析器给出准确而有用的出错信息。

合并行与列的机制，类似于第 2.5.4 节讨论的压缩 DFA 转移表的技术。这些技术能直接缩小表。如果空间的节省要以每次查表多一层间接寻址为代价，就必须在这些内存访问的开销与节省的内存之间直接权衡。表生成器也可以采用其他稀疏矩阵表示技术；同样，实现者必须在内存占用与增加的访问开销之间权衡利弊。

==== 直接编码分析表

最后一种改进办法是，语法分析器生成器可以放弃表驱动的骨架语法分析器，改用直接编码（direct-coded）的实现。每个状态变成一小段 case 语句或一组 if–then–else 语句，检查下一个符号的类型，执行相应的移进、归约、接受或报错动作。#it[Action] 表和 #it[Goto] 表直接换成了代码。（第 2.5.2 节介绍过对词法分析器的类似变换。）

这样得到的语法分析器不必显式表示 #it[Action] 表和 #it[Goto] 表中所有“无关”（don’t care）的状态（图中的空白）。不过，现在每个状态都需要代码，节省的空间可能被膨胀的代码抵消。无论如何，新的语法分析器没有分析表，不查表，也省去了骨架语法分析器的外层循环。它的代码几乎没法让人读懂，但应当比相应的表驱动语法分析器快。配合恰当的代码布局技术，得到的语法分析器在指令缓存和虚拟内存方面都能有很好的局部性。例如，编译器编写者可以把表达式文法的例程放在同一个虚拟内存页中，使它们在指令缓存中互不冲突。

==== 使用其他构造算法

构造 LR 式语法分析器的算法还有好几种，包括 SLR(1) 构造（即简单 LR(1)，#underline(offset: 1.5pt)[s]imple #underline(offset: 1.5pt)[LR(1)]）和 LALR(1) 构造（即前瞻 LR(1)，#underline(offset: 1.5pt)[l]ook#underline(offset: 1.5pt)[a]head #underline(offset: 1.5pt)[LR(1)]）。这两种构造生成的表都比规范 LR(1) 算法小。

SLR(1) 算法接受的文法类比规范 LR(1) 构造小。SLR(1) 文法必须满足一个限制：填表算法只凭 FOLLOW 集就能区分移进表项和归约表项。有了这一限制，项目中就不必保存前瞻符号，因而规范项目集族的状态更少，分析表的行也更少。这种技术能接受许多有实用价值的文法。

LALR(1) 算法基于这样的观察：表示一个状态的集合中，关键的是核心项目，其余项目都可以通过求集合的闭包补出来。LALR(1) 构表先只用核心项目计算规范项目集族，到达不动点后再求闭包。它生成的规范项目集族与 SLR(1) 构造规模相近；二者细节不同，但表的大小大致相当。

#margin-note[回想一下，集合中的#it[核心];项目是由 #it[goto] 函数直接产生的项目。由 #it[closure] 加入的项目不是核心项目。]

本章前面介绍的规范 LR(1) 构造是这些构表算法中最通用的。它生成的表最大，接受的文法类也最广。配合适当的表压缩技术，LR(1) 表的大小可以接近适用范围较窄的技术所生成的表。

SLR(1) 构造接受的文法类小于 LALR(1) 构造，LALR(1) 构造接受的又小于规范 LR(1) 构造。然而，有个有点反直觉的结论：凡是有 LR(1) 文法的语言，也一定有 SLR(1) 文法和 LALR(1) 文法。只不过，为了适应这些限制更强的构造，必须把文法调整成算法能区分移进与归约的形式。

== 3.7　总结与展望

几乎每个编译器都有语法分析器。多年来，语法分析一直是备受关注的研究课题，由此产生了多种构建高效语法分析器的技术。LR(1) 文法族涵盖了所有能确定地进行语法分析的上下文无关文法。相应的工具能生成高效的语法分析器，而且可以证明它们有很强的检错能力。这些长处，加上 LR(1)、SLR(1) 和 LALR(1) 文法的语法分析器生成器的普及，大大降低了人们对其他自底向上语法分析技术（如算符优先分析）的兴趣。

自顶向下的递归下降语法分析器也有自己的长处。它们大概是最容易手写的语法分析器，也非常便于检测和修复语法错误。它们运行高效；事实上，精心构造的自顶向下递归下降语法分析器完全可能比表驱动的 LR(1) 语法分析器快。（LR(1) 的直接编码方案也许可以弥补这一速度差距。）在自顶向下递归下降语法分析器中，编译器编写者还能更容易地巧妙处理源语言中那些会给 LR(1) 语法分析器带来麻烦的二义性，例如有的语言允许关键字同时用作标识符。无论出于什么原因需要手写语法分析器，自顶向下的递归下降方法都是明智的选择。

在 LR(1) 文法与 LL(1) 文法之间如何选择，往往取决于手头有什么工具。在实践中，几乎没有程序设计语言构造会落在 LR(1) 文法与 LL(1) 文法之间的缝隙里。因此，从现成的语法分析器生成器起步，总是胜过从头实现一个语法分析器生成器。

#margin-note[有 LR(1) 文法、却没有等价 LL(1) 文法的语言，例子见习题 3.10。]

虽然还有更通用的语法分析算法，但在实践中，LR(1) 与 LL(1) 对 CFG 施加的限制，似乎并不妨碍语言设计者表达实际程序设计语言中的绝大部分特性。

== 本章注记

最早的编译器使用手写的语法分析器 \[28,238,324\]。ALGOL-60 丰富的语法给早期的编译器编写者出了难题。他们尝试了形形色色的语法分析方案；Randell 与 Russell 综述了 ALGOL-60 编译器所用的方法 \[303\]。

Irons 是最早把语法与翻译分开的人之一 \[214\]。Lucas 似乎最先提出了递归下降语法分析的概念 \[263\]。Conway 把类似的思想用于一个高效的单遍 COBOL 编译器 \[103\]。

LL 和 LR 语法分析背后的思想形成于 20 世纪 60 年代。Lewis 与 Stearns 提出了 LL($k$) 文法 \[253\]，Rosenkrantz 与 Stearns 更深入地刻画了它的性质 \[313\]。

Foster 提出了一个把部分文法变换为 LL(1) 形式的算法 \[161\]。Wood 把提取左公因子的概念形式化，并探讨了把文法变换为 LL(1) 形式所涉及的理论问题 \[365–367\]。

Knuth 奠定了 LR(1) 语法分析的理论基础 \[239\]。DeRemer 等人提出了 SLR(1) 和 LALR(1) 构表算法，使 LR 语法分析器生成器在当时内存极其有限的计算机上切实可用 \[132,133\]。Waite 与 Goos 描述了在 LR(1) 构表算法中自动消去无用产生式的技术 \[352\]。Penello 提出了把分析表直接编码为可执行代码的方案 \[291\]。Aho 与 Ullman 的著作 \[9\] 是 LL 和 LR 语法分析的权威参考书。习题 3.10 中的文法由 Bill Waite 提供。

20 世纪 60 至 70 年代还出现了几种分析任意 CFG 的算法。Cocke 与 Schwartz \[98\]、Earley \[146\]、Kasami \[223\] 以及 Younger \[370\] 都提出了算法，计算复杂度相近。Earley 算法特别值得一提的是它与 LR(1) 构表算法的相似之处。他的算法在语法分析时推导出可能的分析状态集合，而 LR(1) 技术则在语法分析器生成器中预先算好这些集合。从宏观上看，LR(1) 算法就像是 Earley 算法的一种自然的优化。

#margin-note[原书说 Earley 算法“at parse time, rather than at runtime”（在语法分析时，而非运行时）推导状态集合，“而非运行时”与上下文不合，这里略去。作者要对比的是语法分析时的动态推导与构建时的预先计算。]

== 习题

#margin-note[*第 3.2 节*]

#enum(
  start: 1,
  [编写一个用于描述正则表达式语法的上下文无关文法。],
  [一次考试要求定义无二义上下文无关文法，两名学生给出了不同的回答。第一名学生的定义是：“每个句子按最左推导都有唯一语法分析树的文法。”第二名学生的定义是：“每个句子按任意推导都有唯一语法分析树的文法。”哪一个定义正确？],
  [考虑一个接受两种命令的机械臂：$triangle.stroked.b$ 表示往袋子里放一个苹果，$triangle.stroked.t$ 表示从袋子里取出一个苹果。假定机械臂初始时袋子为空。

  在合法的命令序列中，任何一个前缀所含的 $triangle.stroked.t$ 命令都不多于 $triangle.stroked.b$ 命令。因此，$triangle.stroked.b triangle.stroked.b triangle.stroked.t triangle.stroked.t$ 与 $triangle.stroked.b triangle.stroked.t triangle.stroked.b$ 是合法命令序列，而 $triangle.stroked.b triangle.stroked.t triangle.stroked.t triangle.stroked.b$ 与 $triangle.stroked.b triangle.stroked.t triangle.stroked.b triangle.stroked.t triangle.stroked.t$ 则不是。

  请编写一个文法，表示该机械臂的所有合法命令序列。],
)

#margin-note[*第 3.3 节*]

#enum(
  start: 4,
  [下面的文法不适用于自顶向下预测语法分析器。请指出问题所在，改写文法以解决这个问题，并证明新文法满足 LL(1) 条件。
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [1], [#it[L]], [$arrow.r$], [#it[R] `a`],
      [2], [], [$bar$], [#it[Q] `ba`],
      [3], [#it[R]], [$arrow.r$], [`aba`],
      [4], [], [$bar$], [`caba`],
      [5], [], [$bar$], [#it[R] `bc`],
      [6], [#it[Q]], [$arrow.r$], [`bbc`],
      [7], [], [$bar$], [`bc`],
    ))
  ],
  [如果只需从左到右线性扫描、前瞻 $k$ 个单词，就能自顶向下地分析一个文法，这个文法就称为 LL($k$) 文法。正文用 FIRST 集描述了 LL(1) 条件。要描述 LL($k$) 条件，所需的 FIRST 集应当如何定义？],
  [假设有一部电梯受两个命令控制：$arrow.t$ 使电梯上升一层，$arrow.b$ 使电梯下降一层。假定大楼任意高，且电梯初始位于第 $x$ 层。

  请编写一个 LL(1) 文法，生成满足以下条件的任意命令序列：(1) 电梯从不降到第 $x$ 层以下；(2) 序列结束时，电梯总是回到第 $x$ 层。例如，$arrow.t arrow.t arrow.b arrow.b$ 和 $arrow.t arrow.b arrow.t arrow.b$ 是合法命令序列，而 $arrow.t arrow.b arrow.b arrow.t$ 和 $arrow.t arrow.b arrow.b$ 则不是。空序列是合法的。证明你的文法是 LL(1) 文法。],
)

#margin-note[*第 3.4 节*]

#enum(
  start: 7,
  [自顶向下和自底向上语法分析器以不同的次序构造语法分析树。请编写一对程序 `TopDown` 和 `BottomUp`，两者都接受一棵语法分析树，并按构造的先后顺序打印出各个节点。`TopDown` 应当显示自顶向下语法分析器的构造顺序，而 `BottomUp` 应当显示自底向上语法分析器的构造顺序。],
  [#it[ClockNoise] 语言（#it[CN]）由下面的文法表示：
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [1], [#it[Goal]], [$arrow.r$], [#it[ClockNoise]],
      [2], [#it[ClockNoise]], [$arrow.r$], [#it[ClockNoise] `tick tock`],
      [3], [], [$bar$], [`tick tock`],
    ))
    #enum(
      numbering: "a.",
      [#it[CN] 的 LR(1) 项目有哪些？],
      [#it[CN] 的 FIRST 集是什么？],
      [构造 #it[CN] 的 LR(1) 规范项目集族。],
      [导出 #it[Action] 表和 #it[Goto] 表。],
    )
  ],
  [考虑下面的文法：
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [1], [#it[Start]], [$arrow.r$], [#it[S]],
      [2], [#it[S]], [$arrow.r$], [#it[A] `a`],
      [3], [#it[A]], [$arrow.r$], [#it[B] #it[C]],
      [4], [], [$bar$], [#it[B] #it[C] `f`],
      [5], [#it[B]], [$arrow.r$], [`b`],
      [6], [#it[C]], [$arrow.r$], [`c`],
    ))
    #enum(
      numbering: "a.",
      [为该文法构造 LR(1) 规范项目集族。],
      [导出 #it[Action] 表和 #it[Goto] 表。],
      [该文法是 LR(1) 文法吗？],
    )
  ],
  [下面的文法目前没有已知的等价 LL(1) 文法：
    #align(center, table(
      columns: (auto, auto, auto, auto),
      align: (center, left, center, left),
      stroke: none,
      inset: (x: 0.45em, y: 0.24em),
      fill: (x, _) => if x == 0 { luma(88%) } else { none },
      [1], [#it[Start]], [$arrow.r$], [#it[A]],
      [2], [], [$bar$], [#it[B]],
      [3], [#it[A]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[A] #underline(offset: 1.5pt, tt(")"))],
      [4], [], [$bar$], [`a`],
      [5], [#it[B]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[B] #underline(offset: 1.5pt, tt("]"))],
      [6], [], [$bar$], [`b`],
    ))
    证明该文法是 LR(1) 文法。
  ],
)

#margin-note[*第 3.6 节*]

#enum(
  start: 11,
  [编写一个包含二元运算符（`+` 和 `×`）、一元负号（`-`）、自增（`++`）和自减（`--`）的表达式文法，并让它们具有惯常的优先级。假定不允许连续出现多个一元负号，但允许连续出现多个自增与自减运算符。],
)

#margin-note[*第 3.7 节*]

#enum(
  start: 12,
  [考虑为程序设计语言 SCHEME 构建语法分析器的任务。比较采用自顶向下递归下降语法分析器与采用表驱动 LR(1) 语法分析器各需多少工作量。（假定手头已有一个 LR(1) 表生成器。）],
)
