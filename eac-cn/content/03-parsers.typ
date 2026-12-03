#import "../common.typ": *
#import "figures/ch03.typ" as figs

= 第 3 章　语法分析器

#ch-abstract([
  语法分析器的任务是判断输入程序——由词法分析器生成的已分类单词流表示——是否为程序设计语言中的合法句子。为此，语法分析器尝试在描述该程序设计语言的文法中为输入程序构建一个推导。

  本章引入上下文无关文法来描述程序设计语言的语法，阐述自顶向下和自底向上两类语法分析技术，介绍如何自动构造这两类语法分析器，并在最后探讨语法分析器构造中出现的若干实际问题。
], [
  语法分析（Parsing），文法（Grammar），LL(1)，LR(1)，递归下降（Recursive Descent）
])

== 3.1　引言

语法分析是编译器前端的第二个阶段。语法分析器处理由词法分析器切分为词法单元（token）后的程序；它看到的是标有各自语法类别（类似于自然语言中的词性）的单词流。语法分析器为程序推导出语法结构，将单词纳入源程序设计语言的文法模型之中。如果语法分析器判定输入流是一个合法程序，就会为程序构造一个具体模型——即一种中间表示，供编译器的其余部分使用；如果发现错误，则向用户报告出错问题及其位置。

语法分析与扫描（词法分析）颇为相似。与扫描一样，语法分析也经过了广泛研究，现代语法分析器正是建立在这一理论基础之上。速度至关重要；我们将学习的所有技术，其运行时间都与程序及其表示的规模成正比。底层实现细节同样会影响性能；语法分析中也会出现与扫描中相同的实现权衡。本章介绍的技术既适用于表驱动语法分析器，也适用于直接编码语法分析器和手工编写的语法分析器。与词法分析器常见手工编写不同，由工具生成的语法分析器在实际中比手工编写更为常见。

==== 概念路线图

语法分析器的首要任务是判定输入程序在源语言中是否为语法合法的句子。在构造出能够回答这一问题的语法分析器之前，我们既需要一种用于描述源语言语法的形式化机制，也需要一种判定字符串是否属于这一形式化指定语言的系统性方法。通过把源语言的形式限制为一类称为上下文无关语言的集合，我们可以确保存在高效算法来回答成员判定问题。上下文无关文法（CFG）正是用来描述上下文无关语言的记法。

学界已经提出了许多算法来解决 CFG 的成员判定问题。本章考察两种截然不同的方法：自顶向下语法分析器和自底向上语法分析器。这两种风格的语法分析器在实现思路和具体构造上差异显著；不过，两者都能处理包含现代语言中大多数程序设计语言构造的一大类文法。同样重要的是，编译器编写者手头有大量现成工具，可用于辅助构建自顶向下或自底向上的语法分析器。本章既探讨这两类语法分析技术，也介绍用于自动构造语法分析器的方法。

==== 概览

编译器的语法分析器主要负责识别语法——也就是说，判定正在编译的程序是否为该程序设计语言语法模型中的合法句子。该模型由形式文法 $G$ 表达；如果某个单词串 $s$ 属于 $G$ 所定义的语言，我们就说 $G$ 推导出 $s$。对于单词流 $s$ 和文法 $G$，语法分析器尝试构造一个关于 $s$ 能在 $G$ 中推导出来的构造性证明——这一过程称为#it[语法分析];（parsing）。

#margin-term([语法分析（Parsing）], [给定单词流 $s$ 和文法 $G$，在 $G$ 中找出能够生成 $s$ 的一个推导。])

语法分析算法大致分为两类。自顶向下语法分析器通过在每一步预测下一个单词，尝试将输入流与文法的产生式匹配起来。对于一类受限的文法，这种预测既准确又高效。第 3.3 节探讨自顶向下语法分析器的工作原理及其构造技术，涵盖递归下降语法分析器与 LL(1) 语法分析器的构造。自底向上语法分析器则从底层细节——实际的单词序列——出发，不断累积上下文信息，直至推导过程明朗。同样地，存在一类受限文法，使我们能够为其生成高效的自底向上语法分析器。第 3.4 节考察其中一种特定的自底向上语法分析器——表驱动 LR(1) 语法分析器，以及生成这类高效语法分析器的技术。本章最后几节探讨语法分析器构造中涌现的若干实际问题。

#margin-term([递归下降语法分析器（Recursive-descent parsers）], [递归下降语法分析器是手工编写的自顶向下语法分析器，可以做到结构紧凑且运行高效。])

#margin-term([LL(1) 语法分析器（LL(1) parsers）], [LL(1) 语法分析器是表驱动的自顶向下语法分析器，能够识别包含绝大多数重要程序设计语言特性的文法类。])

#margin-term([LR(1) 语法分析器（LR(1) parsers）], [LR(1) 语法分析器是表驱动的自底向上语法分析器，其能识别的文法类比 LL(1) 语法分析器更大。])

==== 略谈“时间”

语法分析器的设计、构建与使用跨越了编译过程的整个时间连续谱。在#it[设计时];（design time），编译器编写者选定语法分析方法与工具集，然后依照所选工具的输入格式为源语言编写一个 CFG。

在#it[构建时];（build time），编译器编写者的开发工具构建出可执行的语法分析器。对于手工编写的语法分析器，代码直接被编译；对于由工具生成的语法分析器，构建过程会调用语法分析器生成器，根据 CFG 及其标注生成语法分析器，随后再编译所生成的代码以得到可执行的语法分析器。

最后，在#it[编译时];（compile time），语法分析器分析经词法分析器切分为词法单元的源程序。它将已分类的单词流映射到 CFG 中，并识别源程序与 CFG 之间的任何不匹配。如果输入程序正确，它便生成供编译器其余部分使用的中间表示；如果输入包含错误，语法分析器便向程序员报告这些错误。

== 3.2　表达语法

语法分析器的任务是判定某个单词流是否符合该语法分析器所针对源语言的语法。这一描述隐含着一个前提：我们能够描述语法并加以检查；在实际中，我们需要一种记法来描述人们用来编写计算机程序的语言语法。第 2 章中，我们已经用过一种这样的记法——正则表达式（RE）。RE 为描述受限类型的语法提供了简洁记法，基于 RE 的描述也能导出高效的识别器。遗憾的是，RE 缺乏足够的表达能力来刻画大多数程序设计语言的完整语法。

对于绝大多数程序设计语言，其语法是用 CFG 来表达的。本节介绍 CFG 并探讨它们在语法检查中的运用，展示如何将含义编码进语法与结构之中，并在最后引出支撑后续各节高效语法分析技术的核心思想。

=== 3.2.1　为何不用正则表达式？

为了引出 CFG，考虑这样一个问题：识别由变量名以及运算符 `+`、`-`、`×`、`÷` 构成的代数表达式。我们可以将“name”（变量名）定义为匹配正则表达式 $[a dots.h z]([a dots.h z] bar [0 dots.h 9])^*$ 的任意字符串，它是 Algol 标识符的一个简化的全小写版本。现在，我们可以如下定义表达式：

#align(center)[
  $[a dots.h z]([a dots.h z] bar [0 dots.h 9])^* ((+ bar - bar times bar div) [a dots.h z]([a dots.h z] bar [0 dots.h 9])^*)^*$
]

这一 RE 能够匹配“#tt("a + b × c")”和“#tt("e ÷ f × g")”。但该 RE 丝毫没有体现运算符优先级的概念；在“#tt("a + b × c")”中，`+` 和 `×` 哪个运算符先执行？代数中的标准规则规定 `×` 和 `÷` 的优先级高于 `+` 和 `-`。为了强制指定其他的求值顺序，通常的代数记法会引入圆括号。

我们能否把圆括号加到表达式的 RE 中那些圆括号合法出现的位置上？表达式可以以 #underline[#tt("(")] 开头，因此该 RE 需要一个可选的起始 #underline[#tt("(")]；类似地，它也需要一个可选的末尾 #underline[#tt(")")]。

#margin-note[我们为 #underline[#tt("(")] 和 #underline[#tt(")")] 加上下划线，以在视觉上将它们与正则表达式中用于分组的 `(` 和 `)` 区分开来。]

#align(center)[
  $\(#box[#underline[#tt("(")]] bar epsilon\) [a dots.h z]([a dots.h z] bar [0 dots.h 9])^*$ \
  $((+ bar - bar times bar div) [a dots.h z]([a dots.h z] bar [0 dots.h 9])^*)^* \(#box[#underline[#tt(")")]] bar epsilon\)$
]

这个 RE 可以生成整体被括号括起来的表达式，但无法生成内部带有括号以标明优先级的表达式。内部出现的 #underline[#tt("(")] 全都位于变量名之前，而内部出现的 #underline[#tt(")")] 全都位于变量名之后，这启发我们写出下面这个 RE：

#align(center)[
  $#box[#underline[#tt("(")]]^* [a dots.h z]([a dots.h z] bar [0 dots.h 9])^* #box[#underline[#tt(")")]]^*$ \
  $((+ bar - bar times bar div) #box[#underline[#tt("(")]]^* [a dots.h z]([a dots.h z] bar [0 dots.h 9])^* #box[#underline[#tt(")")]]^*)^*$
]

这个 RE 既能匹配“#tt("a + b × c")”，也能匹配“#tt("( a + b ) × c")”。它能够匹配由变量名和这四个运算符组成、且括号配对正确的任意表达式。不幸的是，它同时也会匹配许多语法错误的表达式，例如“#tt("a + ( b × c")”和“#tt("a + b ) × c )")”。事实上，我们无法写出一个 RE 来精确匹配所有括号平衡的表达式。（成对出现的构造，如 `begin` 与 `end`、或 `then` 与 `else`，在大多数程序设计语言中都起着重要作用。）

无法匹配成对的定界符——无论是 #underline[#tt("(")] #underline[#tt(")")]、#underline[#tt("{")] #underline[#tt("}")] 还是 `begin` 与 `end`——是正则表达式的一条根本局限；其对应的识别器无法计数，因为它们只有有限个状态。语言 $#box[#underline[#tt("(")]]^n #box[#underline[#tt(")")]]^n$ 不是正则语言。从原理上讲，DFA 无法计数。尽管 DFA 很适合刻画微语法（microsyntax），但它们不适合用来描述某些重要的程序设计语言特性。

#margin-note[$a^n b^n$ 是自动机理论教学中用来讲授泵引理的经典例子。]

=== 3.2.2　上下文无关文法

#margin-term([上下文无关文法（Context-free grammar）], [对于语言 $L$，其上下文无关文法（CFG）定义了在 $L$ 中合法的符号串集合。])

为了描述程序设计语言的语法，我们需要一种比正则表达式更强大、同时仍然能够导出高效识别器的记法。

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

  BNF 起源于 20 世纪 50 年代末至 60 年代初 \[282\]。尖括号、下划线、`::=` 与 `|` 这些语法约定，源于当时编译器编写者所能使用的排版手段非常有限（例如，可参阅 David Gries 的著作《数字计算机的编译器构造》（#it[Compiler Construction for Digital Computers]）\[181\]）。

  本书通篇采用一种在排版上经过改良的 BNF 形式。非终结符以倾斜的无衬线字体排印（本中文版在正文与文法中以斜体表示）；终结符以等宽字体排印。当字体的变化不易察觉时（例如 #tt(")")），我们还会为该字符加上下划线，记作 #underline[#tt(")")]。我们用符号 $arrow.r$ 表示“推导出”，用 `|` 表示“也可推导出”。
])

传统的解决方案是使用 CFG。所幸，CFG 的诸多大子类都具有能够导出高效识别器的良好性质。

#margin-term([产生式（Production）], [CFG 中的每一条规则都称为一条#it[产生式];。])

#margin-term([句子（Sentence）], [可以由文法规则推导出的符号串。])

一个 CFG $G$ 是一组描述如何构成句子的规则，或称#it[产生式];（production）。可由 $G$ 推导出的句子的集合称为由 $G$ 定义的语言，记作 $L(G)$。所有可能的 CFG 所能定义的语言集合称为上下文无关语言集。下面通过一个例子加以说明。考察如下文法，我们称之为 $italic("SN")$：

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.5em, y: 0.25em),
  fill: (x, y) => if x == 0 { luma(90%) } else { none },
  [1], [#it[SheepNoise]], [$arrow.r$], [`baa` #it[SheepNoise]],
  [2], [], [$bar$], [`baa`],
))

第一条规则（或称产生式）读作：“#it[SheepNoise] 可以推导出单词 `baa` 后跟另一个 #it[SheepNoise]。”这里的 #it[SheepNoise] 是一个语法变量，代表可由该文法推导出的字符串集合。我们把这种语法变量称为#it[非终结符];（nonterminal symbol）。语言中的每一个单词（如 `baa`）则是文法中的一个#it[终结符];（terminal symbol）。第二条规则读作：“#it[SheepNoise] 也可以推导出单词 `baa`。”

#margin-term([非终结符（Nonterminal symbol）], [在文法产生式中使用的语法变量。])

#margin-term([终结符（Terminal symbol）], [可以出现在句子中的单词。

每个单词由一个词素及其语法类别组成。单词在文法中以其语法类别来表示。])

要理解文法 $italic("SN")$ 与语言 $L(italic("SN"))$ 之间的关系，我们需要阐明如何应用 $italic("SN")$ 中的规则来推导出 $L(italic("SN"))$ 中的句子。首先，我们必须确定 $italic("SN")$ 的开始符号。它代表 $L(italic("SN"))$ 中所有字符串的集合。

#digression([上下文无关文法], [
  形式上，一个上下文无关文法 $G$ 是一个四元组 $(T, italic("NT"), S, P)$，其中：

  #table(
    columns: (auto, 1fr),
    align: (left, left),
    stroke: none,
    inset: (x: 0.45em, y: 0.3em),
    [$T$], [是语言 $L(G)$ 中终结符（即单词）的集合。终结符对应于词法分析器返回的语法类别。],
    [$italic("NT")$], [是非终结符的集合。它们是为了在 $G$ 的产生式中提供抽象与结构而引入的语法变量。],
    [$S$], [是一个被指定为文法#it[开始符号];（start symbol）或#it[目标符号];（goal symbol）的非终结符。$S$ 代表 $L(G)$ 中的句子集合。],
    [$P$], [是 $G$ 中产生式（或称重写规则）的集合。$P$ 中的每条规则都具有形式 $italic("NT") arrow.r (T union italic("NT"))^+$；也就是说，它将单个非终结符替换为由一个或多个文法符号组成的串。],
  )

  集合 $T$ 和 $italic("NT")$ 可以直接从产生式中得出。开始符号可能毫不含糊（如 #it[SheepNoise] 文法），也可能并不显然，例如下面这个文法：

  #align(center, table(
    columns: (auto, auto, auto, 2em, auto, auto, auto),
    align: (left, center, left, center, left, center, left),
    stroke: none,
    inset: (x: 0.4em, y: 0.2em),
    [#it[Paren]], [$arrow.r$], [#underline[#tt("(")] #it[Bracket] #underline[#tt(")")]], [], [#it[Bracket]], [$arrow.r$], [#underline[#tt("[")] #it[Paren] #underline[#tt("]")]],
    [], [$bar$], [#underline[#tt("(")] #underline[#tt(")")]], [], [], [$bar$], [#underline[#tt("[")] #underline[#tt("]")]],
  ))

  在这种情况下，开始符号的选择决定了最外层的括号类型。从 #it[Paren] 开始将确保最外层括号是圆括号，而从 #it[Bracket] 开始则会强制最外层为方括号。若要两者兼许，编译器编写者可以引入一个新的非终结符 $S$ 及两条产生式 $S arrow.r #it[Paren] bar #it[Bracket]$。

  某些处理文法的工具要求 $S$ 不得出现在任何产生式的右部，从而使 $S$ 易于辨识。
])

因此，开始符号不能是语言中的某个单词；相反，它必须是为语言增添结构与抽象而引入的某个非终结符。由于 $italic("SN")$ 只有一个非终结符，所以 #it[SheepNoise] 就是开始符号。

为了推导出一个句子，我们从只包含开始符号的一个原型串（prototype string）出发，然后不断重复如下过程：(1) 在原型串中选取一个非终结符 $alpha$；(2) 选择一条文法规则 $alpha arrow.r beta$；(3) 用 $beta$ 重写 $alpha$。当原型串中仅包含终结符时，推导终止，此时原型串已被重写为该语言中的一个句子。

#margin-term([推导（Derivation）], [从文法的开始符号出发、以语言中的一个句子结束的重写步骤序列。])

在推导的每一步中，原型串都由终结符和非终结符序列组成。当这样一个串作为合法推导中的一个步骤出现时，它被称为一个#it[句型];（sentential form）。任何句型都可以从开始符号经零步或多步推导出来；类似地，从任何句型出发，我们都可以经零步或多步推导出一个合法句子。于是，如果我们从 #it[SheepNoise] 开始，并利用这两条规则连续重写，那么在这一过程中每一步得到的串都是一个句型。当到达串中仅包含终结符的时刻，该串便是 $L(italic("SN"))$ 中的一个句子。

#margin-term([句型（Sentential form）], [在合法推导中作为其中一步出现的符号串。])

要在 $italic("SN")$ 中推导出一个句子，我们从仅含单个符号 #it[SheepNoise] 的串出发。我们可以用规则 1 或规则 2 来重写 #it[SheepNoise]。如果用规则 2 重写 #it[SheepNoise]，串就变成 `baa`，不再有进一步重写的机会；这次重写表明 `baa` 是 $L(italic("SN"))$ 中的一个合法句子。另一种选择是用规则 1 重写初始串，得到包含两个符号的串：`baa` #it[SheepNoise]。该串还剩下一个非终结符；用规则 2 重写它便得到串 `baa baa`，这同样是 $L(italic("SN"))$ 中的一个句子。我们可以把这些推导写成表格形式：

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

规则 1 会加长句型，而规则 2 则消除非终结符 #it[SheepNoise]。（句型中永远不会包含超过一个 #it[SheepNoise] 实例。）$italic("SN")$ 中的所有推导都从零次或多次应用规则 1 开始，并以规则 2 结束。连续应用规则 1 共 $k$ 次后再应用规则 2，会生成包含 $k + 1$ 个 `baa` 的字符串。

请注意，$L(italic("SN"))$ 也可以用正则表达式记作 $(#tt("baa"))^+$。$L(italic("SN"))$ 是一种#it[正则语言];（regular language）——属于可用正则表达式描述的那部分 CFG 子集（参见原书第 135 页的“上下文无关文法的类别”）。

=== 3.2.3　更复杂的例子

#it[SheepNoise] 文法过于简单，不足以展现 CFG 的表达能力与复杂性。因此，我们不妨重温那个暴露出 RE 局限性的例子：带圆括号的表达式语言。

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

从开始符号 #it[Expr] 出发，该文法会生成两种子项：用规则 1 生成带括号的子项，或用规则 2 生成不带括号的普通子项。为了生成句子 `(a + b) × c`，我们可以采用重写序列 $(2, 3, 6, 1, 2, 3, 4, 3)$，如图 3.1(a) 所示。图 3.1(b) 展示了相应的#it[语法分析树];（parse tree）——即推导过程的图形表示。

#margin-term([语法分析树（Parse tree）], [表示一个推导过程的图；也称为#it[语法树];（syntax tree）。])

这个简单的表达式 CFG 无法生成括号不平衡或嵌套不当的句子。只有规则 1 能够生成 #underline[#tt("(")]，而同一条规则也会生成与之配对的 #underline[#tt(")")]。因此，它无法生成诸如 `a + ( b × c` 或 `a + b ) × c )` 这样的字符串，基于该文法构造的语法分析器也不会接受此类字符串。（第 3.2.1 节中最好的那个 RE 却匹配了这两个字符串。）显然，CFG 具备描述 RE 所无法表达的语法构造的能力。

图 3.1(a) 中对 `(a + b) × c` 的推导，在每一步都重写剩余的最右非终结符。这种系统性的做法是一种选择，我们也可以采取其他选择。一个显而易见的替代方案是在每一步重写最左边的非终结符。采用最左选择会为同一个句子生成不同的推导序列。图 3.1 的面板 (c) 和 (d) 展示了这一最左推导。

#margin-term([最右推导（Rightmost derivation）], [在每一步中都重写最右非终结符的推导。])

#margin-term([最左推导（Leftmost derivation）], [在每一步中都重写最左非终结符的推导。])

最左推导和最右推导使用的是同一组规则，只是应用这些规则的顺序不同。由于语法树只表示应用了哪些规则，而不表示应用规则的顺序，所以这两个推导对应的语法分析树完全相同。

从编译器的角度来看，重要的是让 CFG 所定义语言中的每个句子都具有唯一的最右（或最左）推导。如果某个句子存在多个最右（或最左）推导，那么在推导过程中的某些位置上，对最右（或最左）非终结符进行多种不同的重写都能得出同一个句子。存在某句拥有不止一个最右（或最左）推导的文法称为#it[二义文法];（ambiguous grammar）。二义文法可以产生多个推导和多棵语法分析树。

#margin-term([二义性（Ambiguity）], [如果 $L(G)$ 中的某个句子存在不止一个最右（或最左）推导，则称文法 $G$ 是#it[二义的];。等价地，如果 $L(G)$ 中的某个句子对应不止一棵语法分析树，则称文法 $G$ 是二义的。])

对于二义文法，某些输入会产生多种推导和多种含义。程序必须具有单一确定的含义；否则，编译器无法知道应当生成什么代码。因此，二义性是程序设计语言中的不良性质。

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

程序设计语言构造中二义文法的经典例子，是许多类 Algol 语言中的 `if–then–else` 构造。针对 `if–then–else` 的直观文法可能是：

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

其中 #it[Other] 代表除 `if–then` 和 `if–then–else` 之外可以出现在语句列表中的所有其他语句。该文法表明 `else` 子句是可选的。遗憾的是，句子

#align(center)[
  `if` #it[Expr]#sub[1] `then` `if` #it[Expr]#sub[2] `then` #it[Other]#sub[1] `else` #it[Other]#sub[2]
]

拥有两个截然不同的最右推导。两者之间的区别很简单。第一个推导让 #it[Other]#sub[2] 受控于内层的 `if`，因此当 #it[Expr]#sub[1] 为真且 #it[Expr]#sub[2] 为假时执行 #it[Other]#sub[2]：

#figs.ch03-p1-if-inner

第二个推导将 `else` 子句与第一个 `if` 关联起来，因此只要 #it[Expr]#sub[1] 为假，无论 #it[Expr]#sub[2] 的值为何，都会执行 #it[Other]#sub[2]：

#figs.ch03-p1-if-outer

这两个推导产生了两种截然不同的含义。

为了消除这种二义性，我们必须修改文法，将一条决定由哪个 `if` 控制 `else` 的规则编码进去。解决 `if–then–else` 二义性的经典做法是将文法改写如下：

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

这一解决方案限制了 `if–then–else` 构造中 `then` 部分能够出现的语句集合。它接受与原文法完全相同的句子集合，但能确保每个 `else` 都无歧义地匹配到某个特定的 `if`。它将一条简单的规则编码进了文法之中——将每个 `else` 绑定到最内层尚未匹配的 `if`。对于前面的例子，改写后的文法仅存在一个最右推导，它对应于上面的第一棵语法分析树。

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

`if–then–else` 的二义性源于原文法中的一项缺陷。上述解法通过施加一条程序员容易记住的规则消除了这一二义性。在第 3.5.3 节中，我们将考察其他类型的二义性以及处理它们的系统性方法。

=== 3.2.4　将含义编码进结构

`if–then–else` 二义性揭示了含义与文法结构之间的关系。然而，二义性并非含义与文法结构相互作用的唯一情形。考察针对简单表达式

#align(center)[`a + b × c`]

通过最右推导构建出的语法分析树。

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

对表达式求值的一种自然方式是采用简单的后序树遍历。这种遍历会先计算 `a + b`，再把结果乘以 `c`，从而得出 `(a + b) × c` 的结果。这一求值顺序与经典的代数优先级规则相抵触——按标准代数优先级应当将其求值为 `a + (b × c)`。既然对表达式做语法分析的最终目的就是生成能够实现它的代码，那么表达式文法应当具备这样一条性质：它所构建的语法树经“自然”的树遍历求值后能够得出正确结果。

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

真正的问题出在第 3.2.3 节（原书第 92 页）那个文法的结构上。它将所有算术运算符一视同仁，忽略了优先级。对 `a + b × c` 做最右推导所生成的语法分析树，与对同一串做最左推导所生成的语法分析树并不相同——该文法是二义的。

图 3.1 中的例子展示的是一个带有圆括号的串。圆括号迫使最左推导和最右推导落入同一棵语法分析树中。文法中多出的那条产生式为语法分析树增加了一个层级，进而无论采用何种推导顺序都强制锁定了相同的求值顺序。

我们可以利用这一效应，把优先级层次编码进文法中。首先，我们必须确定需要多少个优先级层次。这个简单的表达式文法需要三个优先级层次：#underline[#tt("(")] #underline[#tt(")")] 处于最高优先级，`×` 与 `÷` 处于中等优先级，`+` 与 `-` 处于最低优先级。接下来，我们把不同层次的运算符分别归组，并用一个非终结符将该部分文法隔离开来。图 3.2 展示了由此得到的文法；它还增加了一个开始符号 #it[Goal]，以及一条针对终结符 `num` 的产生式。

在这个经典表达式文法中，#it[Expr] 构成对应 `+` 和 `-` 的层级，#it[Term] 构成对应 `×` 和 `÷` 的层级，而 #it[Factor] 则构成对应 #underline[#tt("(")] #underline[#tt(")")] 的层级。修改后的文法为 `a + b × c` 推导出的语法分析树准确地建模了标准的代数优先级。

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

#digression([表示算符优先级], [
  Thompson 构造必须按照与正则表达式中算符优先级一致的顺序应用其三种变换。为了表示这一顺序，Thompson 构造的一个实现可以构建一棵表示该正则表达式及其内部优先级的树。RE $a(b|c)^*$ 会产生如下树：

  #figs.ch03-p1-re-tree

  其中 `+` 表示连接，`|` 表示选择（alternation），`*` 表示闭包。圆括号已经折叠进了树的结构之中，因此没有显式的节点表示。

  该构造过程在树上按后序遍历依次应用各个变换。由于各变换对应于各个算符，后序遍历将依次构造出如下 NFA 序列：$a$、$b$、$c$、$b|c$、$(b|c)^*$，以及最终的 $a(b|c)^*$。第 5.3 节将讨论构建表达式树的一种机制。
])

对该语法分析树做后序树遍历，会先对 `b × c` 求值，然后再把结果加到 `a` 上。该文法强制执行了标准的算术优先级规则。此文法是无二义的：最左推导也会产生完全相同的语法分析树。

这些改动影响了推导长度和语法分析树的规模。用以强制优先级的新非终结符增加了推导的步骤数和树中的内部节点数；与此同时，把运算符直接内联进产生式又为每个运算符消去了一条产生式和一个树节点。

其他一些运算需要更高的优先级。例如，数组下标运算应当在标准算术运算之前执行。这能确保像 `a + b[i]` 这样的表达式先将 `b[i]` 求值为一个值，再把它加到 `a` 上，而不是把 `i` 当作按 `a + b` 算出位置的某个数组的下标。类似地，改变值类型的运算——在 C 或 JAVA 等语言中称为#it[类型强制转换];（type cast）——其优先级高于算术运算，但低于圆括号或下标运算。

如果语言允许在表达式内部出现赋值，赋值运算符应当具有较低优先级。这可确保代码在执行赋值之前，完整地对赋值的左部和右部求值。例如，如果赋值（`←`）与加法具有相同的优先级，那么从左向右求值 `a ← b + c` 时，就会先把 `b` 的值赋给 `a`，而不是先计算 `b + c` 再把该结果赋给 `a`。

=== 3.2.5　为输入串寻找推导

至此，我们已经了解了如何将 CFG $G$ 用作重写系统，以生成属于 $L(G)$ 的句子。相反地，语法分析器接收一个据称属于 $L(G)$ 的输入串，并为其寻找一个推导。从给定输入句子出发构造推导的过程，就称为#it[语法分析];（parsing）。

语法分析器看到的程序是从词法分析器增量传出的：一个附带有语法类别标注的单词流。因此，对于 `a + b × c`，语法分析器看到的是 $chevron.l #tt("name,a") chevron.r med #tt("+") med chevron.l #tt("name,b") chevron.r med #tt("×") med chevron.l #tt("name,c") chevron.r$。作为输出，语法分析器需要产生输入程序的一个推导，或者产生一条指出程序不合法的出错信息。

把语法分析器看作是在构造一棵语法分析树会大有裨益。语法分析树的根是已知的，它代表文法的开始符号；语法分析树的叶节点也是已知的，它们对应词法分析器返回的单词流。语法分析的难点在于找出连接叶节点与根节点之间的结构。由此自然浮现出两种截然相反的建树策略：

#margin-note[对于无二义文法，语法分析树与推导是等价的。]

1. #b[自顶向下语法分析器];（Top-Down Parsers）从根节点出发，向着叶节点方向生长语法分析树。在每一步中，自顶向下语法分析器在部分建成的树下边缘选取某个非终结符节点，并用代表重写该非终结符的某条产生式右部的子树将其向下扩展。
2. #b[自底向上语法分析器];（Bottom-Up Parsers）从叶节点出发，向着根节点方向生长语法分析树。在每一步中，自底向上语法分析器在部分建成的语法分析树上边缘寻找与某条产生式右部相匹配的一个子串；随后为该规则的左部创建一个节点，并将其接入树中。

无论采用哪种策略，语法分析器都要对应用哪些产生式作出一系列选择。语法分析中绝大多数智力上的复杂性，都集中于作出这些选择的机制之上。第 3.3 节探讨自顶向下语法分析，而第 3.4 节考察自底向上语法分析。

#section-review([
  语言设计者与编译器编写者使用上下文无关文法来表达程序设计语言的语法。这些文法能够刻画结构与形式，并且实践已证明它们足以表达几乎所有经受住检验的有用程序设计语言特性。

  本节定义了上下文无关文法，并展示了如何利用它们来编码诸如成块结构与优先级等有用结构；介绍了二义性以及经典的二义性例子——`if–then–else` 文法；最后引入了推导与语法分析这一对偶概念——这也正是本章其余部分探讨的主题。
], [
  + 编写一个上下文无关文法来描述巴科斯-诺尔范式（BNF）。
  + 考察经典表达式文法。文法和输入程序的哪些性质决定了推导的长度？
])

== 3.3　自顶向下语法分析

自顶向下语法分析器从语法分析树的根节点出发，系统地向下扩展整棵树，直到所有叶节点与词法分析器返回的单词序列相匹配。在每一步中，这一过程都会审视当前已部分构造出的语法分析树：它从树下边缘（lower fringe）选取一个非终结符，并用对应于该非终结符某条产生式右部的子节点来扩展这条边缘；它无法从终结符继续向下扩展前沿（frontier）。这一过程持续进行，直到出现以下两种情形之一：

#enum(
  numbering: "a.",
  [语法分析树的边缘仅包含终结符，且输入流已被耗尽；或],
  [部分构造出的语法分析树边缘与输入流之间出现了明确的不匹配。],
)

在第一种情形下，语法分析成功。在第二种情形下，则存在两种可能：语法分析器可能在之前某一步选错了产生式，此时它可以进行#it[回溯];（backtrack），系统地重新审视先前的决策。如果输入串是一个合法句子，回溯最终会引导语法分析器找到一串正确的选择序列，并构造出正确的语法分析树；反之，如果输入串不是合法句子，回溯将会失败，语法分析器应当向用户报告语法错误。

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

有一项关键洞见使自顶向下语法分析得以高效进行：#it[上下文无关文法中存在一个很大的子集，可以在不回溯的情况下完成语法分析];。第 3.3.1 节将展示若干文法变换，这些变换通常能将任意文法转换为适合无回溯自顶向下语法分析的形式。随后的两节则介绍两类自顶向下语法分析器：手工编写的递归下降语法分析器，以及自动生成的 LL(1) 语法分析器。

#margin-note[自顶向下语法分析器构造最左推导，以匹配词法分析器对输入进行的从左到右扫描。]

为使上述讨论更加具体，图 3.3 勾勒了一个构造最左推导的自顶向下语法分析器的高层算法。该算法构造一棵语法分析树，其根节点锚定在变量 #it[root] 上，并借助一个栈来跟踪部分构造的语法分析树下边缘中尚未匹配的部分。

该语法分析器的主体是一个 `while` 循环，每次检查部分构造的语法分析树下边缘上最左侧的未匹配符号——它保存在 #it[focus] 中。若 #it[focus] 保存的是非终结符，语法分析器便向下扩展该树：选取一条产生式，为右部构造子节点，并将右部最左侧的符号赋给 #it[focus]。若 #it[focus] 是终结符，则将 #it[focus] 与输入中的下一个单词进行比较；一旦匹配，便将 #it[focus] 移至边缘上的下一个符号，并读入下一个单词。

若 #it[focus] 是终结符但却与输入不匹配，语法分析器就必须回溯。它将 #it[focus] 设回其在部分构造的语法分析树中的父节点，断开该父节点的子节点连接并将其丢弃。如果以 #it[focus] 为左部的规则中还有尚未尝试过的规则，语法分析器便用该规则重新展开 #it[focus]：它为右部的每个符号创建子节点，按从右到左的次序将这些符号压入栈中，并将 #it[focus] 指向第一个子节点。若已无未尝试的规则，语法分析器则再向上退回一层继续尝试。当穷尽所有可能仍无法匹配时，便报告语法错误并退出。回溯会增大语法分析的渐近时间开销；在实践中，它是一种代价高昂的语法错误发现方式。

#margin-note[为便于寻找“下一条”规则，语法分析器可以在展开某非终结符节点时将规则编号存储在该节点中。]

发生回溯时，语法分析器还必须回退输入流。所幸部分构造的语法分析树中蕴含着足够的信息，使这一操作能够高效完成。语法分析器只需将废弃产生式中所有已匹配的终结符重新放回输入流——它在遍历废弃子节点并将其从语法分析树中断开的同时即可顺便完成这一动作。

=== 3.3.1　变换文法

自顶向下语法分析器的效率在很大程度上取决于它在每次展开非终结符时能否选出正确的产生式。如果语法分析器总是选择正确，自顶向下分析就会非常高效；如果选择不当，分析代价便会攀升。本节考察可能使上下文无关文法不适用于自顶向下语法分析器的结构性问题，并介绍编译器编写者可以施加于文法以规避这些问题的变换方法。

==== 带先知选择的自顶向下语法分析器

作为初步练习，不妨考察图 3.3 的语法分析器配合图 3.2 中的经典表达式文法，在输入串 `a + b × c` 上的行为。暂且假设该语法分析器拥有一位“先知”（oracle），在分析的每一步都能挑出正确的产生式。在先知选择（oracular choice）下，分析过程如图 3.4 所示。最右一列展示输入串，并用记号 `↑` 标出语法分析器在串中的当前位置；规则列中的符号 `→` 表示语法分析器将终结符与输入串成功匹配并向前推进输入的一步。在每一步中，句型列都表示部分构造的语法分析树的当前下边缘。对于 `a + b × c`，语法分析器共应用了八条规则，并匹配了五个单词。

#margin-term([前瞻符号（Lookahead symbol）], [语法分析器正试图匹配的单词。在图 3.4 中，前瞻符号是紧跟在 $arrow.t$ 后面的单词。])

然而不难注意到，先知的选择并不是一致的（inconsistent）。在前两步中，#it[focus] 持有的都是非终结符 #it[Expr];。第一步时，它应用了规则 1，即 $italic("Expr") arrow.r italic("Expr") med #tt("+") med italic("Term")$；第二步时，#it[focus] 依然是 #it[Expr];，前瞻符号也依然是 `name`，而这一次它却应用了规则 3，即 $italic("Expr") arrow.r italic("Term")$。先知在匹配名称时同样前后不一：从 #it[Term] 匹配 `a` 时使用了规则序列 `(6, 9)`，而从 #it[Term] 匹配 `b` 时却使用了规则序列 `(4, 6, 9)`。对于这一版本的表达式文法，很难让自顶向下语法分析器靠一致的、算法化的选择很好地运转起来。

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

经典表达式文法在配合自顶向下最左语法分析器使用时存在多个问题。其中或许最棘手的问题源于它使用了#it[左递归];（left recursion）——也就是说，它包含形如 $italic("Expr") arrow.r italic("Expr") med #tt("+") med italic("Term")$ 这样右部以左部非终结符本身开头的产生式。

#margin-term([左递归（Left recursion）], [对于某个 $A in italic("NT")$ 与 $beta in (T union italic("NT"))^star$，若存在推导 $A scripts(arrow.r)^+ A beta$，则称该上下文无关文法是#it[左递归];的。也就是说，经过一步或多步推导，该文法能从 $A$ 推导出以 $A$ 开头的句型。在单步推导中发生的称为#it[直接左递归];（direct left recursion）；需要多步推导才发生的称为#it[间接左递归];（indirect left recursion）。])

设想若图 3.3 的自顶向下语法分析器始终按产生式在文法中出现的先后顺序来应用规则，它在输入 `a + b × c` 上的头几步动作将会是：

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

分析器从 #it[Expr] 开始并试图匹配 `a`。它应用规则 1，在边缘上生成句型 #it[Expr] `+` #it[Term]。此刻，它面临的依然是非终结符 #it[Expr] 和输入单词 `a`。出于一致选择，它再次应用规则 1 将 #it[Expr] 替换为 #it[Expr] `+` #it[Term]，结果面对的仍然是非终结符 #it[Expr] 与输入单词 `a`。对于这一文法和一致选择，语法分析器会无休止地扩展边缘下去。根本问题在于，用 #it[Expr] `+` #it[Term] 进行展开永远无法生成前导终结符。

#margin-term([右递归（Right recursion）], [对于某个 $A in italic("NT")$ 与 $beta in (T union italic("NT"))^star$，若存在推导 $A scripts(arrow.r)^+ beta A$，则称该上下文无关文法是#it[右递归];的。])

这一问题源自产生式 1 和 2 对左递归的使用，产生式 4 和 5 也存在同样的问题。使用左递归文法时，自顶向下语法分析器会无限扩展前沿，却不生成任何可供分析器匹配或拒绝的前导终结符。为解决这一问题，编译器编写者可以将左递归文法改写为仅使用#it[右递归];（right-recursion）的形式。

从左递归到右递归的转换是机械的。下面这个例子演示了针对直接左递归的变换过程：左侧是一个简单的左递归文法，右侧展示变换后的文法；新文法定义了与原文法相同的语言。

#align(center, table(
  columns: (auto, auto, auto, 3em, auto, auto, auto),
  align: (left, center, left, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.22em),
  [#it[Fee]], [$arrow.r$], [#it[Fee] $alpha$], [], [#it[Fee]], [$arrow.r$], [$beta$ $italic("Fee")'$],
  [], [$bar$], [$beta$], [], [$italic("Fee")'$], [$arrow.r$], [$alpha$ $italic("Fee")'$],
  [], [], [], [], [], [$bar$], [$epsilon$],
))

该变换引入了一个新的非终结符 $italic("Fee")'$，将第一条产生式改写为在 $italic("Fee")'$ 上构成右递归（原文此处误印作“左递归”），并将第二条产生式改写为在 $beta$ 之后生成 $italic("Fee")'$。它利用产生式 $italic("Fee")' arrow.r epsilon$（其中 $epsilon$ 表示空串）来终止递归。这类产生式称为 $epsilon$ #it[产生式];（$epsilon$-production）。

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
  [], [], [], [], [], [$bar$], [$epsilon$],
  [#it[Term]], [$arrow.r$], [#it[Term] `×` #it[Factor]], [], [#it[Term]], [$arrow.r$], [#it[Factor] $italic("Term")'$],
  [], [$bar$], [#it[Term] `÷` #it[Factor]], [], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$],
  [], [$bar$], [#it[Factor]], [], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$],
  [], [], [], [], [], [$bar$], [$epsilon$],
))

#margin-note[注意，我们并没有简单地将 $italic("Expr") arrow.r italic("Expr") med #tt("+") med italic("Term")$ 改写为 $italic("Expr") arrow.r italic("Term") med #tt("+") med italic("Expr")$。那样改动实际上会改变加法的结合性（见第 5.7.1 节）。]

将变换后的产生式序列代回原表达式文法，便得到一个定义相同语言的右递归文法。图 3.5 给出了这一右递归文法。

#eac-fig("3.5", [经典表达式文法的右递归变体。], align(center, table(
  columns: (auto, auto, auto, auto, 2em, auto, auto, auto, auto),
  align: (center, left, center, left, center, center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.25em),
  fill: (x, _) => if x == 0 or x == 5 { luma(88%) } else { none },
  [0], [#it[Goal]], [$arrow.r$], [#it[Expr]], [], [6], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$],
  [1], [#it[Expr]], [$arrow.r$], [#it[Term] $italic("Expr")'$], [], [7], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$],
  [2], [$italic("Expr")'$], [$arrow.r$], [`+` #it[Term] $italic("Expr")'$], [], [8], [], [$bar$], [$epsilon$],
  [3], [], [$bar$], [`-` #it[Term] $italic("Expr")'$], [], [9], [#it[Factor]], [$arrow.r$], [#underline[`(`] #it[Expr] #underline[`)`]],
  [4], [], [$bar$], [$epsilon$], [], [10], [], [$bar$], [`num`],
  [5], [#it[Term]], [$arrow.r$], [#it[Factor] $italic("Term")'$], [], [11], [], [$bar$], [`name`],
)))

上述变换消除了直接左递归。左递归还可能以 $alpha scripts(arrow.r)^+ alpha delta$ 的形式间接发生——例如通过一连串规则 $alpha arrow.r beta$、$beta arrow.r gamma$ 与 $gamma arrow.r alpha delta$。间接左递归并非总是显而易见，它可能被一条很长的产生式链所掩盖。

要消除所有的左递归，我们需要一种系统化的方法。图 3.6 中的算法通过彻底运用两项技术来消除文法中的全部左递归：其一是以#it[前向代换];（forward substitution）将间接左递归转化为直接左递归，其二是运用前述变换将直接左递归转换为右递归。按此处给出的形式，该算法假设原文法不含环（$A scripts(arrow.r)^+ A$）且不含 $epsilon$ 产生式。

该算法为文法中的非终结符指定一个任意顺序。外层循环按此顺序逐个遍历非终结符；内层循环则查找所有将 $A_i$ 展开为以 $A_s$（$s < i$）开头之右部的产生式。此类展开可能会引发间接左递归。为避免这种情况，算法把 $A_s$ 的出现替换为 $A_s$ 的全部备选右部。这一过程最终会把每一处间接左递归都转化为直接左递归。外层循环的最后一步利用前文给出的简单变换，将 $A_i$ 上的所有直接左递归转换为右递归。由于新引入的非终结符都追加在末尾且只涉及右递归，循环可以直接忽略它们——它们无需再行检查和转换。

考察外层循环的循环不变式可以让这一过程更加清晰。在第 $i$ 次外层循环迭代开始时：

#align(center)[
  $forall med k < i$，没有任何展开 $A_k$ 的产生式在右部（#it[rhs];）开头包含 $A_s$（其中 $s < k$）。
]

当整个过程结束时（$i = n$），所有间接左递归都已通过前向代换消除，而所有直接左递归也已通过直接左递归变换消除。

#eac-fig("3.6", [消除间接左递归的算法。], algo(
  (0, [为非终结符指定一个顺序 $A_0, A_1, dots.h, A_i$]),
  (0, [*for* $i arrow.l 0$ *to* $n$ *do*]),
  (1, [*for* $s arrow.l 0$ *to* $i - 1$ *do*]),
  (2, [将每条产生式 $A_i arrow.r A_s med gamma$ 替换为 $A_i arrow.r delta_1 gamma bar delta_2 gamma bar dots.h bar delta_k gamma$，]),
  (3, [其中 $A_i arrow.r delta_1 bar delta_2 bar dots.h bar delta_k$ 是当前关于 $A_i$ 的产生式]),
  (1, [使用前述变换消除 $A_i$ 上的所有直接左递归]),
))

#margin-note[按图 3.6 的循环上界 $n$ 与前向代换语义，原书第 1 行“$A_i$”实为 $A_n$，第 5 行两处“$A_i$”实为 $A_s$；同样，下方示例 $i = 0$ 处的“$italic("Goal")_0 arrow.r italic("Goal")_1 med gamma$”实为 $italic("Goal")_0 arrow.r italic("Goal")_0 med gamma$。此处忠实保留原书写法并加以注明。]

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

考察边注中所示的简单左递归文法。非终结符上的下标标明了算法所采用的顺序。算法按如下步骤执行：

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
  [5], [], [$bar$], [$epsilon$],
))

#table(
  columns: (auto, 1fr),
  align: (left, left),
  stroke: none,
  inset: (x: 0.6em, y: 0.35em),
  [$i = 0$], [算法不会进入内层循环。\ 未找到形如 $italic("Goal")_0 arrow.r italic("Goal")_1 med gamma$ 的规则。],
  [$i = 1$ \ $s = 0$], [算法查找形如 $A_1 arrow.r italic("Goal")_0 med gamma$ 的规则。\ 不存在这样的规则。],
  [$i = 2$ \ $s = 0$], [算法查找形如 $B_2 arrow.r italic("Goal")_0 med gamma$ 的规则。\ 不存在这样的规则。],
  [$i = 2$ \ $s = 1$], [算法查找形如 $B_2 arrow.r A_1 med gamma$ 的规则。它找到了规则 3，并将其改写为 $B_2 arrow.r B_2 med #tt("a b") bar #tt("a b")$。\ 随后，算法对这些新规则施加直接左递归消除变换。这一过程生成了最终文法中的规则 3、4 和 5，并引入了新符号 $C_3$。],
)

==== 带 $epsilon$ 产生式的语法分析

消除左递归的技术引入了 $epsilon$ 产生式。图 3.3 中的自顶向下语法分析器还无法理解 $epsilon$ 产生式。幸运的是，扩展它以支持此类产生式的改动非常小。每当语法分析器选取了一步右部为 $epsilon$ 的产生式时，它只需执行 `focus ← pop()` 即可。这一简单的动作会把分析器的注意力推进到边缘上的下一个节点（无论是终结符还是非终结符）。

==== 无回溯语法分析

图 3.3 所示自顶向下语法分析器的主要低效根源在于它可能需要回溯。就其目前所写的实现而言，它缺乏一种机制来挑选正确的产生式以扩展部分构造的语法分析树的下边缘（算法只笼统地写了“选取下一条规则……”）。选对了就会带来高效的分析；而一旦选错，便会导致边缘与输入不匹配，进而引发一轮回退边缘并重新展开的循环，直到找到正确选择，或者穷举发现根本不存在正确选择为止。

为使自顶向下语法分析高效运行，算法需要一种机制，能够在一步之内判定要么是正确的展开方式，要么是不存在任何正确展开。从某种意义上说，它必须实现“先知选择”。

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

考察表达式文法中用于展开 #it[Factor] 的规则（在边注中重新列出）。自顶向下语法分析器在尝试展开 #it[Factor] 以匹配 `name` 时必须选择规则 11。对规则 9、10 和 11 采用任意固定的先后顺序，都会在 #underline[`(`]、`num` 或 `name` 这三个符号中的至少两个上选错（并发生回溯）。解决方案似乎显而易见：语法分析器应当利用下一个输入符号——即前瞻符号——来指导选择。在此情形下，当前的 #it[focus] 与前瞻符号相结合，便足以让它选出正确的产生式。

我们可以修改图 3.3 的自顶向下语法分析器，使其在处理 #it[Factor] 的文法时总能选出正确的产生式。那么，这种机制能否推广到其他文法呢？

#pad(x: 1.5em)[#it[如果一个文法具备如下性质——在推导的每一步中，前瞻符号都能够唯一地指定正确的选择，那么自顶向下语法分析器就能总是选出正确的产生式。]]

#margin-term([无回溯文法（Backtrack-free grammar）], [对于某上下文无关文法，若自顶向下最左语法分析器总是能够依靠有限长度的前瞻预测出正确的规则，则称该文法为无回溯文法。无回溯文法有时也称为#it[预测文法];（predictive grammar）。])

对于这样的文法，自顶向下语法分析器只需结合当前的 #it[focus] 与单符号前瞻（one-symbol lookahead），就能消解所有选择上的歧义。我们称这类文法是#it[无回溯];（backtrack free）的，并指出它仅需单符号前瞻。上下文无关文法中有一个很大的子集都是无回溯的。

为了作出高效且确定的选择，语法分析器必须针对非终结符 $A$ 的每一种可能展开，知道有哪些终结符可以作为由该展开推导出的字符串的首个符号出现。若 $A arrow.r gamma_1 bar gamma_2 bar dots.h bar gamma_n$，语法分析器需要知道哪些终结符可以出现在由每个 $gamma_i$ 推导出的句型开头。如果对于任意一对右部，各自对应的这类符号集合互不相交，那么自顶向下语法分析器就总能为 $A$ 选出正确的展开。

这一直觉非常清晰。在 #it[Factor] 的文法中，每个右部都以一个唯一的终结符开头，因此用于消歧的集合各包含一个终结符。然而，如果某些右部以非终结符开头，构造这些集合就会更加困难。

#eac-fig("3.7", [计算文法符号的 FIRST 集。], algo(
  (0, [*for each* $alpha in (T union #tt("eof") union epsilon)$ *do*]),
  (1, [$"FIRST"(alpha) arrow.l alpha$]),
  none,
  (0, [*for each* $A in italic("NT")$ *do*]),
  (1, [$"FIRST"(A) arrow.l emptyset$]),
  none,
  (0, [*while*（FIRST 集仍在变化）*do*]),
  (1, [*for each* 形如 $A arrow.r beta_1 beta_2 dots.h beta_k$ 的 $p in P$ *do*]),
  (2, [$"rhs" arrow.l "FIRST"(beta_1) - {epsilon}$]),
  (2, [$"trailing" arrow.l "true"$]),
  (2, [*for* $i arrow.l 1$ *to* $k - 1$ *do*]),
  (3, [*if* $epsilon in "FIRST"(beta_i)$]),
  (4, [*then* $"rhs" arrow.l "rhs" union ("FIRST"(beta_(i+1)) - {epsilon})$]),
  (3, [*else*]),
  (4, [$"trailing" arrow.l "false"$]),
  (4, [*break*]),
  (2, [*if* $"trailing"$ *and* $epsilon in "FIRST"(beta_k)$ *then*]),
  (3, [$"rhs" arrow.l "rhs" union {epsilon}$]),
  (2, [$"FIRST"(A) arrow.l "FIRST"(A) union "rhs"$]),
))

对于每个文法符号 $alpha$，我们定义集合 $"FIRST"(alpha)$ 为能够作为由 $alpha$ 推导出的某个句型的第一个单词出现的终结符集合。FIRST 的定义域是 ${ italic("NT") union T union epsilon union #tt("eof") }$，即全体文法符号的集合；其值域是 ${ T union epsilon union #tt("eof") }$，即全体文法符号集合除去非终结符。（请注意，${ T union #tt("eof") }$ 正是词法分析器会返回的单词集合。）若 $alpha in { T union epsilon union #tt("eof") }$，则 $"FIRST"(alpha) = { alpha }$。对于非终结符 $A$，$"FIRST"(A)$ 包含所有能作为由 $A$ 推导出的句型的首符号出现的终结符的完整集合。

#margin-term([FIRST 集（FIRST set）], [对于文法符号 $alpha$，$"FIRST"(alpha)$ 是可以出现在由 $alpha$ 推导出的句型最左端的终结符集合。])

上面我们针对单个文法符号定义了 FIRST 集。把 FIRST 的定义从单个文法符号推广到符号串会带来很大方便。对于符号串 $s = beta_1 beta_2 beta_3 dots.h beta_k$，我们定义 $"FIRST"(s)$ 为 $beta_1 beta_2 beta_3 dots.h beta_i$ 各符号的 FIRST 集之并，其中 $beta_i$ 是首个其 FIRST 集不含 $epsilon$ 的符号。此外，$epsilon in "FIRST"(s)$ 当且仅当对每一个 $beta_i$（$1 <= i <= k$）都有 $epsilon in "FIRST"(beta_i)$。

#margin-note[`eof` 隐式地结束每一个句子。因此，它既在 FIRST 的定义域中，也在其值域中。]

图 3.7 给出了一个计算 FIRST 集的算法。作为初始步骤，该算法会填好终结符、$epsilon$ 以及 `eof` 的 FIRST 集。对于图 3.5 中的右递归表达式文法，这一初始步骤会生成如下 FIRST 集：

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
  align: center,
  stroke: none,
  inset: (x: 0.45em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([], [`num`], [`name`], [`+`], [`-`], [`×`], [`÷`], [#underline[`(`]], [#underline[`)`]], [`eof`], [$epsilon$]),
  [*FIRST*], [`num`], [`name`], [`+`], [`-`], [`×`], [`÷`], [#underline[`(`]], [#underline[`)`]], [`eof`], [$epsilon$],
))

接下来，算法遍历各条产生式。对于每条产生式 $A arrow.r beta$，它利用从单个符号到符号串的推广来计算 $"FIRST"(beta)$。算法把整个右部的 FIRST 集算入 #it[rhs] 中，再将 #it[rhs] 并入该产生式左部非终结符的 FIRST 集中。这一过程在达到不动点时停止。对于右递归表达式文法，各非终结符的 FIRST 集为：

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: center,
  stroke: none,
  inset: (x: 0.65em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header([], [#it[Expr]], [$italic("Expr")'$], [#it[Term]], [$italic("Term")'$], [#it[Factor]]),
  [*FIRST*], [#underline[`(`], `name`, `num`], [`+`, `-`, $epsilon$], [#underline[`(`], `name`, `num`], [`×`, `÷`, $epsilon$], [#underline[`(`], `name`, `num`],
))

从概念上讲，FIRST 集简化了自顶向下语法分析器的实现。例如，在 #it[Factor] 的子文法中，FIRST 集使各条产生式之间的正确选择一目了然：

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

然而，对于 $italic("Term")'$ 的子文法而言，如何选择就没有那么明朗了：

#align(center, table(
  columns: (auto, auto, auto, auto, auto),
  align: (center, left, center, left, center),
  stroke: none,
  inset: (x: 0.6em, y: 0.25em),
  fill: (_, y) => if y == 0 { luma(86%) } else { none },
  table.header(table.cell(colspan: 4, align: center)[*产生式*], [*FIRST 集*]),
  [6], [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$], [{ `×` }],
  [7], [], [$bar$], [`÷` #it[Factor] $italic("Term")'$], [{ `÷` }],
  [8], [], [$bar$], [$epsilon$], [{ $epsilon$ }],
))

对于规则 6 和 7，选择十分明确；规则 8 却带来了一个更棘手的问题：$"FIRST"(epsilon)$ 并不匹配词法分析器返回的任何单词。

直观上看，当前瞻符号不属于其他备选产生式的 FIRST 集时——在此例中，也就是前瞻符号既不是 `×` 也不是 `÷` 时——语法分析器应当应用 $epsilon$ 产生式。但是，语法分析器不应该对任意单词都放行：有些单词能够导出合法的推导，另一些单词则对应语法错误。为了区分这两种情况，供规则 8 使用的集合应当包含所有在合法应用规则 8 之后可以作为前导符号出现的单词——即能够跟在 $italic("Term")'$ 后面的单词集合。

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
  (4, [*if* $epsilon in "FIRST"(beta_i)$ *then*]),
  (5, [$"TRAILER" arrow.l "TRAILER" union ("FIRST"(beta_i) - epsilon)$]),
  (4, [*else* $"TRAILER" arrow.l "FIRST"(beta_i)$]),
  (3, [*else* $"TRAILER" arrow.l { beta_i }$　`//` $beta_i in T$]),
))

为了刻画这种文法结构知识，我们定义集合 $"FOLLOW"(A)$，令其包含所有可以紧接在由 $A$ 推导出的串右侧出现的单词。FOLLOW 的定义域是 #it[NT];，其值域是 $T union { #tt("eof") }$。图 3.8 给出了计算文法 FOLLOW 集的算法，该算法用到了 FIRST 集。

#margin-term([FOLLOW 集（FOLLOW set）], [对于非终结符 $alpha$，$"FOLLOW"(alpha)$ 包含能够在某个句子中紧跟在 $alpha$ 之后出现的单词集合。])

FOLLOW 集算法比 FIRST 集算法更为精妙。在开始时，它将每个 FOLLOW 集置为空集，然后把开始符号的 FOLLOW 集设为 `{ eof }`。算法主体遍历各条产生式，不断精化各 FOLLOW 集，直至这些集合达到不动点为止。

该构造利用右部中的邻接关系来更新右部里各非终结符的 FOLLOW 集。若某条右部中出现 $beta_i beta_(i+1)$，则 $"FOLLOW"(beta_i)$ 应当包含 $"FIRST"(beta_(i+1))$。带有 $epsilon$ 的规则会使情况复杂化：若 $epsilon in "FIRST"(beta_(i+1))$，那么 $"FOLLOW"(beta_i)$ 还应当包含能够跟在 $beta_(i+1)$ 后面的符号。

为捕捉这种效果，算法从 $beta_k$ 到 $beta_1$ 逆序遍历每条产生式 $A arrow.r beta_1 beta_2 dots.h beta_k$ 的右部。针对每个后缀：

#align(center)[
  $beta_k med ; med beta_(k-1) beta_k med ; med dots.h med ; med beta_1 beta_2 dots.h beta_k$
]

算法构造其对应的 FIRST 集。变量 #it[TRAILER] 保存这些 FIRST 集；若某个 $beta_i$ 可以推导出 $epsilon$，#it[TRAILER] 便将右侧上下文向前传递；若 $beta_i$ 无法推导出 $epsilon$，算法就截断该右侧上下文，并将 #it[TRAILER] 重置为 $"FIRST"(beta_i)$。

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
  [], [$bar$], [$epsilon$], [{ `eof`, #underline[`)`] }],
  [#it[Term]], [$arrow.r$], [#it[Factor] $italic("Term")'$], [{ #underline[`(`], `name`, `num` }],
  [$italic("Term")'$], [$arrow.r$], [`×` #it[Factor] $italic("Term")'$], [{ `×` }],
  [], [$bar$], [`÷` #it[Factor] $italic("Term")'$], [{ `÷` }],
  [], [$bar$], [$epsilon$], [{ `eof`, `+`, `-`, #underline[`)`] }],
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

我们引入 FOLLOW 集，是为了让语法分析器能够正确地展开 $epsilon$ 产生式，例如 $italic("Term")'$ 的子文法。语法分析器必须在 $italic("Term")'$ 的三条右部之间做出选择。

#margin-note[
  $"FIRST"(#tt("×") med italic("Factor") med italic("Term")') = { #tt("×") }$ \
  $"FIRST"(#tt("÷") med italic("Factor") med italic("Term")') = { #tt("÷") }$
]

当前瞻符号为 `×` 或 `÷` 时，FIRST 集使选择一清二楚。真正的难题出现在前瞻符号既非 `×` 又非 `÷` 之时：此时语法分析器究竟应该用 $epsilon$ 进行展开，还是应当抛出语法错误？

FOLLOW 集让语法分析器得以做出这一判断。如果前瞻符号 $l in "FOLLOW"(italic("Term")')$，语法分析器就应该用 $epsilon$ 展开；如果 $l$ 既不是 `×` 也不是 `÷`，且 $l in.not "FOLLOW"(italic("Term")')$，则输入中包含语法错误。

将 FIRST 集与 FOLLOW 集结合起来，就能精确定义语法分析器的正确行为。对于某条产生式 $A arrow.r beta$：

#align(center)[
  $ "START"(A arrow.r beta) = cases(
    "FIRST"(beta)"," quad & "if" epsilon in.not "FIRST"(beta),
    ("FIRST"(beta) - epsilon) union "FOLLOW"(A)"," quad & italic("otherwise.")
  ) $
]

图 3.9 展示了右递归表达式文法的 START 集。自顶向下语法分析器可以利用 START 集，通过将前瞻符号与非终结符 $A$ 各备选右部的 START 集相比较，为任意非终结符 $A$ 挑出正确的展开。

这一观察导出了一个简单而有效的判定条件，用来测试一个文法能否由自顶向下语法分析器按从左到右的顺序在不回溯的情况下完成分析。一个文法是无回溯的，当且仅当对于具有多条右部的任意非终结符 $A$（$A arrow.r beta_1 bar beta_2 bar dots.h bar beta_n$）：

#align(center)[
  $ "START"(A arrow.r beta_i) inter "START"(A arrow.r beta_j) = emptyset, quad forall med 1 <= i, j <= n, med i != j. $
]

如果一个文法满足这一性质，自顶向下语法分析器便总能仅凭单符号前瞻为非终结符 $A$ 选出正确的展开。这一性质被称为 #b[LL(1) 条件];（LL(1) condition），因为满足该条件的文法可以用 LL(1) 语法分析器来分析（见第 3.3.3 节）。

==== 提取左公因子以消除回溯

并非所有文法都是无回溯的。例如，考虑把表达式文法扩展以支持函数调用（用 #underline[`(`] 和 #underline[`)`] 表示）和数组元素引用（用 #underline[`[`] 和 #underline[`]`] 表示）。我们可以将 $italic("Factor") arrow.r #tt("name")$ 扩展为三条规则，并添上描述参数列表的相应产生式：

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
  [17], [], [$bar$], [$epsilon$],
))

由于规则 11、12 和 13 都以 `name` 开头，它们的 START 集完全相同。当语法分析器在前瞻符号为 `name` 时试图展开一个 #it[Factor] 实例，它没有任何依据来在规则 11、12 和 13 之间做抉择。单个单词的前瞻不足以消解这一选择。在此情形下，我们可以通过重写文法来构造出互不相交的 START 集：

#margin-note[两个单词的前瞻足以处理这种情形。然而，对于任意有限长度的前瞻，我们总能设计出使该长度的前瞻仍然不够用的文法。]

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.25em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [11], [#it[Factor]], [$arrow.r$], [`name` #it[Arguments]],
  [12], [#it[Arguments]], [$arrow.r$], [#underline[`[`] #it[ArgList] #underline[`]`]],
  [13], [], [$bar$], [#underline[`(`] #it[ArgList] #underline[`)`]],
  [14], [], [$bar$], [$epsilon$],
))

#margin-term([提取左公因子（Left factoring）], [从一组产生式中提取并分离出公共前缀的过程。])

这种重写方式称为#it[提取左公因子];（left factoring），它将 #it[Factor] 的推导拆分为两步：第一步匹配原先规则 11、12 和 13 的公共前缀；第二步则识别三个互异的后缀：#underline[`[`] #it[ArgList] #underline[`]`]、#underline[`(`] #it[ArgList] #underline[`)`] 以及 $epsilon$。为此它新增了一个非终结符 #it[Arguments];，把 #it[Factor] 的各备选后缀下推到对 #it[Arguments] 的展开之中。

如果某个非终结符的多条右部共享同一公共前缀，我们就可以通过提取左公因子把对该公共前缀的识别转移到一个新的非终结符上。该变换针对如下非终结符及其产生式：

#align(center)[
  $A arrow.r alpha beta_1 bar alpha beta_2 bar dots.h bar alpha beta_n bar gamma_1 bar gamma_2 bar dots.h bar gamma_j$
]

其中 $alpha$ 是公共前缀，而各个 $gamma_i$ 表示不以 $alpha$ 开头的右部。该变换引入一个新非终结符 $B$ 来表示接在 $alpha$ 之后的各备选后缀，并按如下模式重写原产生式：

#align(center)[
  $A arrow.r alpha B bar gamma_1 bar gamma_2 bar dots.h bar gamma_j$ \
  $B arrow.r beta_1 bar beta_2 bar dots.h bar beta_n$
]

要对整个文法提取左公因子，我们必须系统地检查每一个非终结符，找出公共前缀并应用上述变换。例如在上面的模式中，我们还必须考虑对 $B$ 的右部继续提取左公因子，因为其中两个或更多的 $beta_i$ 可能仍共享某个前缀。当所有公共前缀都被消除后，这一过程便终止。

提取左公因子往往能够消除回溯的需要。然而，有些上下文无关语言根本不存在任何无回溯文法，它们必须借助更通用的技术——例如下一节将要介绍的 LR(1) 语法分析器——来分析。练习 3.10 给出了一个没有无回溯文法但能由 LR(1) 语法分析器分析的语言示例。

给定任意上下文无关文法，编译器编写者都可以系统地消除左递归并提取公共前缀的左公因子。这些改造有可能得到一个无回溯文法；然而在一般情况下，判断一个任意上下文无关语言是否存在无回溯文法是#it[不可判定的];（undecidable）。

=== 3.3.2　自顶向下递归下降语法分析器

无回溯文法非常适合采用一种称为#it[递归下降];（recursive descent）的范式进行简单而高效的语法分析。递归下降语法分析器被组织成一组相互递归的过程，文法中的每个非终结符各对应一个过程。对应非终结符 $A$ 的过程负责识别输入流中的一个 $A$ 实例；要识别某条 $A$ 的右部中的非终结符 $B$，语法分析器只需调用对应 $B$ 的过程即可。于是，文法本身直接指引了语法分析器的实现。

#eac-fig("3.10", [表达式的递归下降语法分析器。], panels(
  cols: 2,
  algo(
    (0, [`Main()` `/*` $italic("Goal") arrow.r italic("Expr")$ `*/`]),
    (1, [$"word" arrow.l "NextWord()"$;]),
    (1, [*if* (`Expr()`) *then*]),
    (2, [*if* (`word = eof`) *then*]),
    (3, [报告成功;]),
    (2, [*else* `Fail()`;]),
    (1, [*else* `Fail()`;]),
    none,
    (0, [`Fail()`]),
    (1, [报告语法错误;]),
    (1, [尝试错误恢复或退出;]),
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
    (1, [`/*` $italic("Expr")' arrow.r epsilon$ `*/`]),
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
      (1, [`/*` $italic("Term")' arrow.r epsilon$ `*/`]),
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
  [8], [], [$bar$], [$epsilon$], [{ `eof`, `+`, `-`, #underline[`)`] }],
))

为识别 $italic("Term")'$ 的实例，我们编写一个例程 #it[TermPrime()];。它遵循一个简单的套路：根据各条右部的 START 集在这三条规则（或语法错误）之间进行选择，然后针对每条右部，在代码中直接依次检验后续各个符号。

=== 3.3.3　表驱动的 LL(1) 语法分析器

#margin-note[原书排版将 3.3.3 节标题排印在此处，紧随其后的三段正文实为对图 3.10 中递归下降语法分析器的继续阐释；关于表驱动 LL(1) 语法分析器的正文自“给定 START 集……”一段起。]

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
  (4, [*if*（$beta_i != epsilon$）*then*]),
  (5, [将 $beta_i$ 压入 `Stack`]),
  (2, [*else* 报告展开 $"focus"$ 时出错]),
))

要检验某个非终结符（比如 $A$）是否存在，代码只需调用对应 $A$ 的过程；要检验终结符（例如 `name`），代码执行直接比较，若成功，则调用词法分析器 #it[NextWord()] 推进输入流；若匹配的是 $epsilon$ 产生式，代码不调用 #it[NextWord()];。图 3.10 给出了表达式递归下降语法分析器的伪代码。请看右上角 #it[TermPrime] 的实现：它正是按照这一套路，显式地对照各个 START 集中的符号进行测试，并将规则 6 和 7 的代码合并在了一起。

构造完整递归下降语法分析器的策略十分清晰：为每个非终结符构造一个过程来识别它的各备选右部。这些过程相互调用以识别非终结符，并通过直接匹配来识别终结符。每个例程要么返回一个表示成功的标志，要么调用 #it[Fail];。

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

对于小型文法，编译器编写者可以迅速手工写出递归下降语法分析器。递归下降语法分析器能够给出精准且富有信息量的错误提示；生成这类错误提示的自然位置，正是分析器未能找到期望终结符的地方——在本例中，即在 #it[ExprPrime];、#it[TermPrime] 和 #it[Factor] 内部。

#margin-term([语法分析器生成器（Parser generator）], [一种根据规约（通常是类似 BNF 的文法）来构建语法分析器的工具。])

有了 START 集之后，我们便可以为无回溯文法自动生成自顶向下语法分析器。为此，我们构建一种名为#it[语法分析器生成器];（parser generator）的工具，由它构造 FIRST、FOLLOW 和 START 集，进而利用 START 集来构建自顶向下语法分析器。

#margin-note[无回溯文法通常也称为 LL(1) 文法。]

构建自顶向下语法分析器的一种方案是创建表驱动的 LL(1) 语法分析器。任何无回溯文法都可以用于 LL(1) 语法分析器。“LL(1)”这一名称源于这样一个事实：这类语法分析器从左向右（#underline[L];eft to right）扫描输入、发现最左（#underline[L];eftmost）推导，并使用 #underline[1] 个符号的前瞻。

为了构建 LL(1) 语法分析器，编译器编写者编写一个右递归的无回溯文法，并由语法分析器生成器构建出实际的语法分析器。大多数 LL(1) 语法分析器生成器都采用表驱动的骨架语法分析器，如图 3.11 所示，并由生成器构造出分析表。图 3.12 展示了右递归表达式文法的 LL(1) 分析表。

在骨架语法分析器中，变量 #it[focus] 保存部分构造的语法分析树下边缘上接下来必须匹配的文法符号——其作用与图 3.3 自顶向下语法分析器中的相同。LL(1) 分析表将（非终结符，前瞻符号）二元组（其中前瞻符号为终结符或 `eof`）映射到产生式上：给定非终结符 $A$ 和前瞻符号 $w$，$"Table"[A, w]$ 即指定正确的展开。

图 3.13(a) 中的例子展示了 LL(1) 表达式语法分析器在输入串 `a + b × c` 上的动作。中间一列展示分析器栈的内容，其中保存着语法分析树下边缘尚未匹配的部分。当分析器将 $italic("Expr")'$ 从栈中弹出时，栈中露出 `eof`，且此时前瞻符号也恰好（隐式地）是 `eof`，分析遂圆满结束。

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
  (0, [*for each* 形如 $A arrow.r beta$ 的产生式 $p$ *do*]),
  (1, [*for each* 终结符 $w in "START"(A arrow.r beta)$ *do*]),
  (2, [$"Table"[A, w] arrow.l p$]),
  (1, [*if* $#tt("eof") in "START"(A arrow.r beta)$]),
  (2, [*then* $"Table"[A, #tt("eof")] arrow.l p$]),
))

如图 3.13(a) 所示，LL(1) 语法分析器非常高效，其运行时间与推导规模成正比。它将推导中的每个文法符号压入栈中，随后再逐一弹出——我们不可能指望语法分析器以更少的步骤构造出一段推导。

现在考察 LL(1) 语法分析器在非法输入串 `x + ÷ y` 上的动作，如图 3.13(b) 所示。它识别出第一个 `name` 和 `+` 号；到了那一步时，栈顶是 #it[Term];，而前瞻符号是 `÷`，分析表中对应的表项是 #it[error];。

#it[Table] 为每个非终结符设有一行，为每个终结符（及 `eof`）设有一列。填充该表的算法直截了当，它假定文法的 START 集已经计算完毕。

图 3.14 所示的构造算法为每条产生式分配一个序号，并将表中的每一项初始化为 #it[error];。接着，对于每条产生式 $A arrow.r beta$ 以及每个符号 $w in "START"(A arrow.r beta)$，算法把第 $A$ 行、第 $w$ 列的表项设为该产生式的编号。对于右递归表达式文法，这一过程得到的便是图 3.12 所示的分析表。

对于满足 LL(1) 条件（见第 3.3.1 节，原书第 111 页）的文法，该构造算法将在 $O(|P| times |T|)$ 时间内生成正确的分析表，其中 $P$ 是产生式集合，$T$ 是终结符集合。

如果该构造算法把多个产生式编号写入同一个表项 $"Table"[A, w]$，就说明 $A$ 的多条右部的 START 集中都包含 $w$，违反了 LL(1) 条件。由于 #it[Table] 初始化为 #it[error];，分析表构造器可以在每次赋值之前检查该表项是否不再是 #it[error]，从而及时报告冲突问题。

作为表驱动语法分析器的替代方案，LL(1) 语法分析器生成器也可以直接输出一个递归下降语法分析器。其过程与构造表驱动 LL(1) 语法分析器相似：首先，语法分析器生成器构造出 FIRST、FOLLOW 和 START 集；接着，它遍历文法规则左部出现的所有非终结符，为每个非终结符生成一段用来识别其各条右部的小过程，并在代码中利用 START 集做出分支判断。这样的系统能够兼具递归下降语法分析器的高速度与良好局部性，以及基于文法生成器的便利性。

#section-review([
  自顶向下语法分析器结构简单、紧凑且高效。它们可以通过多种方式实现，包括手工编写的递归下降语法分析器以及自动生成的 LL(1) 语法分析器。由于这类语法分析器在分析的每一点都确切知道合法输入串中下一个可能出现的单词集合，因此它们能够输出准确且有帮助的错误消息。

  大多数程序设计语言构造都可以用无回溯文法来表达，因而这些技术具有广泛的应用。要求同一非终结符的各备选右部具有两两不相交的 START 集这一限制，并未严重削弱 LL(1) 文法的实用性。自顶向下预测语法分析器的主要缺陷在于无法处理左递归。
], [
  + 要构建高效的自顶向下语法分析器，编译器编写者必须用一种受一定约束的形式来表达源语言。请解释为了使源语言文法适用于高效的自顶向下语法分析，必须对文法施加哪些限制。
  + 请分别列举手工编写的递归下降语法分析器相对于自动生成的表驱动 LL(1) 语法分析器的两项潜在优势，以及表驱动 LL(1) 语法分析器相对于递归下降实现的两项优势。
])

== 3.4　自底向上语法分析

自底向上语法分析器从程序中的单词出发，反向朝开始符号 $S$ 推进，以此来发现输入串的推导过程。我们可以将这一过程想象成从语法分析树的叶节点出发，逐步向上构建直到根节点。对于如下推导：

#align(center)[
  $italic("Start") = gamma_0 arrow.r gamma_1 arrow.r gamma_2 arrow.r dots.h arrow.r gamma_(n-1) arrow.r gamma_n = mono("sentence")$
]

自底向上语法分析器根据当前句型 $gamma_i$ 与文法，反复找出产生式 $A arrow.r beta$ 以及 $gamma_i$ 中的位置 $k$，使得将 $gamma_i$ 中结束于位置 $k$ 的子串 $beta$ 替换为 $A$ 后，恰好能得到推导中的前一步句型 $gamma_(i-1)$。

#eac-fig("3.15", [简单的移进-归约语法分析器。], algo(
  (0, [push $italic("INVALID")$ onto the stack]),
  (0, [$italic("word") arrow.l italic("NextWord()")$]),
  (0, [*repeat until* $(#it[top of stack] = S #b[ and ] italic("word") = mono("eof"))$ *do*]),
  (1, [*if* the top of stack is a handle $A arrow.r beta$ *then*]),
  (2, [\/\/ 将 $beta$ 归约为 $A$]),
  (2, [pop $|beta|$ symbols off the stack]),
  (2, [push $A$ onto the stack]),
  (1, [*else if* $(italic("word") != mono("eof"))$ *then*]),
  (2, [\/\/ 将 `word` 移进栈中]),
  (2, [push $italic("word")$ onto the stack]),
  (2, [$italic("word") arrow.l italic("NextWord()")$]),
  (1, [*else* \/\/ 语法分析器需要移进，但输入已耗尽]),
  (2, [throw a syntax error]),
  (0, [report success]),
))

序对 $chevron.l A arrow.r beta, k chevron.r$ 描述了从 $gamma_i$ 到 $gamma_(i-1)$ 的这一转换。我们称该序对为一个#it[句柄];（handle）。语法分析器在当前前沿上反复寻找句柄，并将 $beta$ 重写为 $A$。在基于无二义文法的合法推导中，对于所有 $0 < i <= n$，每个 $gamma_i$ 都应当恰有一个句柄。

#margin-term([句柄（Handle）], [句型 $gamma_i$ 的一个#it[句柄];是一个序对 $chevron.l A arrow.r beta, k chevron.r$，使得 $beta$ 出现在该句型中且其右端位于位置 $k$，并且将 $beta$ 替换为 $A$ 能够得到该推导中的前一步句型 $gamma_(i-1)$。])

自底向上语法分析器正是通过找出能够为输入程序定义合法推导的那一系列句柄来工作的。图 3.15 展示了一个移进-归约语法分析器的高层算法。

该语法分析器不断重复一个简单的过程。它反复地将单词——即来自词法分析器的 $chevron.l #it[词素], #it[语法类别] chevron.r$ 序对——移进一个栈中，直到在栈上找到一个句柄为止。句柄总是以其右端位于栈顶的形式出现。每当找到针对 $A arrow.r beta$ 的句柄时，分析器便将对应于 $beta$ 的栈条目从栈中弹出，并将一个代表 $A$ 的条目压入栈中——按自底向上语法分析的术语，这称为一次#it[归约];（reduce）动作。

语法分析器会持续执行移进与归约，直到出现以下两种情况之一：

+ 语法分析器在栈顶发现了文法的开始符号 $S$。若分析器在栈顶发现 $S$ 且前瞻单词为 #tt("eof")，则语法分析成功。若前瞻单词不是 #tt("eof")，则说明仍有输入尚未处理。
+ 词法分析器返回了 #tt("eof")，而语法分析器尚未将栈归约为 $S$。此时，它已经耗尽全部输入却未能找到合法推导。语法分析器应当报告一个#it[语法错误];——即输入程序中包含一个或多个错误。

#margin-note[这种错误发现机制无法精确定位错误。LR(1) 语法分析器则能在错误发生的位置立即检测到错误。]

实现实用化自底向上语法分析的关键，在于能否高效识别句柄。LR(1) 语法分析器便实现了一种格外高效的句柄识别机制。在整个 3.4 节中，我们将多次回到句柄与句柄识别这一主题。不过在此之前，我们先完成对自底向上语法分析器的高层描述。

不妨考虑对上述移进-归约语法分析器作一扩展，使其实际构造一棵语法分析树。每次移进动作都创建一个叶节点来表示当前前瞻符号，然后调用词法分析器推进前瞻符号；每次归约动作都在已部分构造的语法分析树顶部添加一个代表非终结符的节点。这些代表非终结符的内部节点记录了输入串推导过程中所发现的语法结构。

在语法分析的任意时刻，已部分构造的语法分析树都代表了分析的当前状态。每个叶节点代表一个单词；从左到右读取各叶节点，就得到输入程序的一个前缀。位于叶节点上方的内部节点，则编码了分析器已经发现的那部分推导。语法分析器沿着这棵已部分构造语法分析树的上前沿推进；该前沿恰好对应于分析器正在构建的推导中的当前句型。

为了将前沿向上延伸，语法分析器需找出一个句柄 $chevron.l A arrow.r beta, k chevron.r$。于是，$beta$ 出现在前沿中且其右端位于位置 $k$，分析器知道将 $beta$ 替换为 $A$ 就能沿着前沿构造出推导中的前一步句型。（若当前前沿表示 $gamma_i$，则归约后的前沿将表示 $gamma_(i-1)$。）这一过程以逆序构建推导——也就是说，是从句子推回开始符号，而不是从开始符号推向句子。

我们的概念性语法分析器以逆序构建一个最右推导。这一顺序调和了词法分析器从左到右的扫描方向与语法分析器最右推导之间的矛盾。在最右推导中，最左边的叶节点最后才被展开；将这一顺序反转后，便自然得到了理想的行为：最左边的叶节点最先处理，最右边的叶节点最后处理。

在每一步中，移进-归约语法分析器都在已部分构造语法分析树的前沿上操作；按栈底到栈顶的顺序读取栈中内容，得到的正是推导中对应句型的一个前缀。由于每一个句型都出自某个最右推导，因此位于栈顶之后的未检视后缀完全由终结符组成。每当语法分析器需要更多右上下文时，只需调用词法分析器即可。

#eac-fig("3.16", [骨架 LR(1) 语法分析器。], algo(
  (0, [push $chevron.l italic("INVALID"), italic("INVALID") chevron.r$ onto the stack]),
  (0, [push $chevron.l italic("start symbol"), s_0 chevron.r$ onto the stack]),
  (0, [$italic("word") arrow.l italic("NextWord()")$]),
  (0, [*while* $(#tt("true"))$ *do*]),
  (1, [$italic("state") arrow.l #it[state from pair at top of stack]$]),
  (1, [*if* $italic("Action")[italic("state"), italic("word")] =$ “#it[reduce] $A arrow.r beta$” *then*]),
  (2, [pop $|beta|$ pairs from the stack]),
  (2, [$italic("state") arrow.l #it[state from pair at top of stack]$]),
  (2, [push $chevron.l A, italic("Goto")[italic("state"), A] chevron.r$ onto the stack]),
  (1, [*else if* $italic("Action")[italic("state"), italic("word")] =$ “#it[shift] $s_i$” *then*]),
  (2, [push $chevron.l italic("word"), s_i chevron.r$ onto the stack]),
  (2, [$italic("word") arrow.l italic("NextWord()")$]),
  (1, [*else if* $italic("Action")[italic("state"), italic("word")] =$ “#it[accept]” *and* $italic("word") = mono("eof")$]),
  (2, [*then break*]),
  (1, [*else* throw a syntax error]),
  (0, [report success `/*` 执行了“accept”分支 `*/`]),
))

对于无二义文法而言，最右推导是唯一的。对于一大类无二义文法，仅凭 $gamma_i$（语法分析树的上前沿）以及对输入流有限长度的前瞻，就可以直接确定 $gamma_(i-1)$。换言之，给定前沿 $gamma_i$ 和有限的前瞻信息，语法分析器能够高效且确定地找出将 $gamma_i$ 归约为 $gamma_(i-1)$ 的句柄。

LR(1) 语法分析器正是此类识别句柄的移进-归约语法分析器的一种格外高效的实现。LR(1) 语法分析器从左到右扫描输入，以逆序构造最右推导。在每一步中，它依据已分析的历史信息以及至多一个符号的前瞻来做出决策。LR(1) 这一名称正源自上述性质：从左到右扫描（#underline[L]eft-to-right scan）、逆序最右推导（#underline[R]everse rightmost derivation）以及 #underline[1] 个符号的前瞻（#underline[1] symbol of lookahead）。用于构造 LR(1) 语法分析器的工具如今已十分普及。

非形式化地说，如果一门语言可以通过单遍从左到右的扫描、仅使用一个符号的前瞻来确定语法分析动作并构造出逆序最右推导，我们就称该语言具有 LR(1) 性质。在实践中，检验某个文法是否具有 LR(1) 性质的最简便方法，就是让语法分析器生成器尝试为它构造 LR(1) 语法分析器；若构造失败，则该文法不是 LR(1) 文法。

本节余下部分将详细介绍 LR(1) 语法分析理论。3.4.1 节介绍 LR(1) 语法分析器及其工作过程；3.4.2 节给出构造编码 LR(1) 语法分析器的分析表算法；最后，3.4.3 节展示将该构造算法应用于非 LR(1) 文法时会发生什么情况。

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
        [*State*], [#tt("eof")], [#underline(offset: 1.5pt, tt("("))], [#underline(offset: 1.5pt, tt(")"))], [#it[List]], [#it[Pair]],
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

在表驱动 LR(1) 语法分析器这类自底向上语法分析器中，最关键的步骤就是找出下一个句柄。高效的句柄发现是实现高效自底向上语法分析的关键。LR(1) 语法分析器使用一个句柄识别自动机，并将其编码为两张表，传统上分别称为 #it[Action]（动作表）与 #it[Goto]（转移表）。图 3.16 展示了一个简单的表驱动 LR(1) 语法分析器。

骨架 LR(1) 语法分析器通过解释 #it[Action] 和 #it[Goto] 表，在输入串的逆序最右推导中逐一找出各句柄。每当找到句柄 $chevron.l A arrow.r beta, k chevron.r$ 时，它就在当前句型——即已部分构造语法分析树的上前沿——上将位于 $k$ 处的 $beta$ 归约为 $A$。骨架分析器并不显式构造语法分析树，而是将树的上前沿前缀保存在一个栈中。栈中每个条目都是一个序对 $chevron.l A, s chevron.r$，其中 $A$ 是一个文法符号，$s$ 是一个语法分析器状态。这些状态将各次归约串联成完整的语法分析过程。变量 #it[word] 保存前瞻符号——即紧随栈中内容之后的第一个单词。

#margin-note[栈上前缀之后的区域完全由终结符组成。该区域中的第一个单词就是前瞻符号。]

为了寻找下一个句柄，LR(1) 语法分析器不断将符号移进栈中，直到自动机在栈顶发现某个句柄的右端。一旦得到句柄 $A arrow.r beta$，分析器便执行归约，将 $beta$ 替换为 $A$：它从栈中弹出 $beta$ 中的所有符号及其关联状态，再将 $A$ 及其新状态压入栈中。#it[Action] 表与 #it[Goto] 表协同工作，以文法驱动的次序将动作（移进与归约）和状态串联起来，从而找出一条最右推导（如果存在的话）。

#margin-note[使用栈使得 LR(1) 语法分析器能够让句柄中的位置 $k$ 保持固定且隐式。这一简化使句柄的集合成为有限集，从而可由 DFA 识别。]

为使上述过程具体化，考察图 3.17(a) 中的文法，它描述了正确嵌套的括号语言。面板 (b) 给出了该文法的 #it[Action] 表与 #it[Goto] 表，它们编码了括号语言的句柄识别自动机。

#eac-fig("3.18", [LR(1) 语法分析器在 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 上的状态变化。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (center, center, center, left, center, center),
  stroke: (y: 0.4pt + luma(80%)),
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

图 3.18 展示了该语法分析器在输入串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”上执行的一系列动作。每一行对应分析器的一次迭代；第一行显示分析器的初始状态；最后一列显示该次迭代中由分析表指明的动作。

#margin-note[栈中的符号 #tt("$") 代表序对 $chevron.l #it[INVALID], #it[INVALID] chevron.r$。]

在第一次迭代开始时，栈上还没有形成句柄。#it[Action] 表指示分析器将 #underline(offset: 1.5pt, tt("(")) 移进栈中并转移到状态 3。在第二次迭代开始时，栈上仍无句柄；#it[Action] 表使分析器将 #underline(offset: 1.5pt, tt(")")) 移进栈中并转移到状态 8。

在第三次迭代中，栈上包含了句柄 $italic("Pair") arrow.r underline(mono("(")) med underline(mono(")"))$，其右端正位于栈顶。#it[Action] 表指示分析器将 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 归约为 #it[Pair]。利用栈中位于 #it[Pair] 下方的状态 0 以及符号 #it[Pair]，分析器转移到状态 $italic("Goto")[0, italic("Pair")] = 2$。

#margin-note[句柄链 $(5, 3, 1)$ 按逆序给出了最右推导。]

在第四次迭代中，#it[Pair] 位于栈顶。分析器找到句柄 $italic("List") arrow.r italic("Pair")$，执行归约并转移到状态 $italic("Goto")[0, italic("List")] = 1$。最后，在状态 1 中，分析器找到句柄 $italic("Goal") arrow.r italic("List")$ 并接受输入。

#margin-note[#it[accept] 动作是一种特殊动作，标志着在前瞻符号为 #tt("eof") 时归约到目标符号。]

对于输入 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))，该语法分析器使用了两次移进、两次归约和一次接受。一般而言，LR(1) 语法分析器耗时正比于输入串的长度（每个单词一次移进）以及推导的长度（每个推导步骤一次归约）。因此，推导长度构成了语法分析时间的一个下界。

#eac-fig("3.19", [LR(1) 语法分析器在 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 上的状态变化。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (center, center, center, left, center, center),
  stroke: (y: 0.4pt + luma(80%)),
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

图 3.19 展示了语法分析器在输入“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”上的行为。分析器执行了六次移进、六次归约和一次接受。图 3.20 展示了从第 1 次到第 12 次迭代结束时已部分构造语法分析树的状态。如果需要，接受动作还可以为符号 #it[Goal] 添加一个根节点。每幅图顶部都标有迭代轮次以及一个灰色长条，灰条中容纳了部分语法分析树的上前沿——即 LR(1) 语法分析器栈上的符号序列。

==== 句柄识别

LR(1) 语法分析器在栈上寻找句柄的能力是其运行的核心。回看图 3.18 中分析器在串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”上的动作：第 1 次和第 2 次迭代时栈顶并无句柄，因此它执行移进；在第 3、4、5 次迭代中，它都在栈顶找到了句柄。

- *第 3 次迭代（状态 8）*：栈顶的 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 构成了规则 5 的句柄。$italic("Action")\[8, mono("eof")\] = italic("Action")\[8, underline(mono("("))\] = italic("reduce 5")$。
- *第 4 次迭代（状态 2）*：栈顶的 #it[Pair] 构成了规则 3 的句柄。$italic("Action")\[2, mono("eof")\] = italic("Action")\[2, underline(mono("("))\] = italic("reduce 3")$。
- *第 5 次迭代（状态 1）*：若前瞻符号为 #tt("eof")，栈顶的 #it[List] 构成规则 1 的句柄。$italic("Action")\[1, mono("eof")\] = italic("accept")$。对于其他前瞻符号，#it[List] 不是句柄。

#eac-fig("3.20", [为 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 构造的部分语法分析树序列。], figs.ch03-fig-3-20)

在这两个例子之间，语法分析器三次将 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 识别为句柄。三种情形下的后续行为各不相同，这取决于栈上位于 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 下方的状态所编码的左上下文。比较这三种情形，就能揭示栈上的状态如何编码左上下文并引导后续的语法分析方向。

在图 3.18 的第一个例子中，分析器在状态 8 下找到了句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))，此时前瞻为 #tt("eof")。该句柄下方的状态是 0，而 $italic("Goto")[0, italic("Pair")] = 2$。在状态 2 中，前瞻 #tt("eof") 触发按规则 3 归约，随后接受输入。

如果在状态 2 中遇到的是前瞻 #underline(offset: 1.5pt, tt(")")) 而非 #tt("eof")，语法分析器就会抛出错误；而前瞻 #underline(offset: 1.5pt, tt("(")) 则会触发按规则 3 归约——为识别后续更多嵌套括号做好准备。

图 3.19 的第二个例子则两次找到句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))。第一次出现在第 4 次迭代：分析器处于状态 12，前瞻为 #underline(offset: 1.5pt, tt(")"))，此前它已先后将 #underline(offset: 1.5pt, tt("("))、#underline(offset: 1.5pt, tt("(")) 和 #underline(offset: 1.5pt, tt(")")) 移进栈中。此时 $italic("Action")\[12, underline(mono(")")) \] = italic("reduce 5")$。位于 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 下方的状态是 3，而 $italic("Goto")\[3, italic("Pair")\] = 6$，在这个状态中后续出现更多的 #underline(offset: 1.5pt, tt(")")) 是合法的。句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 还出现在第 11 次迭代中：此时栈上 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 下方的状态是 1，且 $italic("Goto")\[1, italic("Pair")\] = 4$。在状态 4 中，前瞻为 #tt("eof") 或 #underline(offset: 1.5pt, tt("(")) 都会触发将 #it[List] #it[Pair] 归约为 #it[List]，而前瞻 #underline(offset: 1.5pt, tt(")")) 则会引发错误。

#it[Action] 表和 #it[Goto] 表配合栈一起，使语法分析器能够追踪先前的左上下文，并根据该上下文采取不同动作。正是这一上下文信息，让分析器在三次识别到句柄 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 时都能做出正确处理。我们在考察 #it[Action] 表和 #it[Goto] 表的构造时，还会再次讨论这个问题。

==== 分析错误输入串

为观察 LR(1) 语法分析器如何发现语法错误，考察它在输入串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")"))”上采取的动作序列。

#align(center, table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (center, center, center, left, center, center),
  stroke: (y: 0.4pt + luma(80%)),
  inset: (x: 0.6em, y: 0.3em),
  fill: (_, y) => if y == 0 { luma(88%) } else { none },
  table.header([*迭代*], [*状态*], [*单词*], [*栈*], [*句柄*], [*动作*]),
  [0], [—], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [—],
  [1], [0], [#underline(offset: 1.5pt, tt("("))], [$dollar med chevron.l #it[Goal] med 0 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 3]],
  [2], [3], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[shift 8]],
  [3], [8], [#underline(offset: 1.5pt, tt(")"))], [$dollar med chevron.l #it[Goal] med 0 chevron.r chevron.l #underline(offset: 1.5pt, tt("(")) med 3 chevron.r chevron.l #underline(offset: 1.5pt, tt(")")) med 8 chevron.r$], [#text(fill: luma(45%))[#it[— none —]]], [#it[error]],
))

初始状态以及分析的前两次迭代都与第一个例子“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”完全相同：分析器将 #underline(offset: 1.5pt, tt("(")) 和 #underline(offset: 1.5pt, tt(")")) 移进栈中。在 `while` 循环的第三次迭代中，分析器读取 $italic("Action")\[8, underline(mono(")")) \]$ 并发现了一个无效表项。该无效表项促使分析器抛出一个错误。

LR(1) 语法分析器通过一种简单的机制来检测语法错误：发现无效表项。它能够在最早可能时刻检测到错误——在多读取任何超出“足以证明输入非法”所需的单词之前便立刻报错。这一性质将错误精确地定位在输入中的特定位置。借助当前可用的上下文及文法知识，LR(1) 语法分析器能够给出质量良好的诊断错误信息。

#margin-note[错误定位是 LR(1) 语法分析器的一大突出优势。]

==== 使用 LR 语法分析器

LR 语法分析的关键在于 #it[Action] 表和 #it[Goto] 表的构造。这两张表编码了给定文法的逆序最右推导中可能出现的所有合法归约序列。尽管此类序列的数量极为庞大，但文法本身约束了归约得以发生的顺序。

编译器编写者当然可以手工构造 #it[Action] 表和 #it[Goto] 表。然而，表构造算法需要一丝不苟的繁琐簿记；它是那种应当自动化并交由计算机处理的典型任务。能够自动完成这一构造的程序已广泛存在。下一小节将介绍一种可用于构造 LR(1) 分析表的算法。

有了 LR(1) 语法分析器生成器，编译器编写者的职责便是定义文法，并确保该文法具备 LR(1) 性质。在实践中，语法分析器生成器会指出哪些产生式引入了二义性，或者需要超过一个单词的前瞻才能区分移进动作与归约动作。随着我们学习表构造算法，我们将看到这些问题是如何产生的、如何解决它们，以及如何理解 LR(1) 语法分析器生成器给出的各类诊断信息。

==== 使用更多前瞻符号

支撑 LR(1) 语法分析器的思想实际上定义了一个按前瞻符号数量区分的语法分析器家族。LR($k$) 语法分析器至多使用 $k$ 个前瞻符号。额外的前瞻使得 LR(2) 语法分析器能够识别比 LR(1) 语法分析器更广泛的文法集合。略显出人意料的是，增加前瞻并不能扩大这些语法分析器所能识别的#it[语言];集合：对于所有 $k > 1$，LR(1) 语法分析器接受的语言集合与 LR($k$) 语法分析器完全相同。只不过同一语言的 LR(1) 文法可能会比 LR(2) 或 LR(3) 文法更加复杂。

=== 3.4.2　构造 LR(1) 表

为给某个文法构造 #it[Action] 表与 #it[Goto] 表，LR(1) 语法分析器生成器会先建立一个句柄识别自动机的模型，再利用该模型来填充这两张表。这一模型称为 #it[LR(1) 规范项目集族];（canonical collection of sets of LR(1) items），它表示语法分析器所有可能的状态以及这些状态之间的转移。这一构造过程让人联想到 2.4.3 节中的子集构造算法。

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

为阐明表构造算法，我们将使用两个例子。第一个是图 3.17(a) 中的括号文法（在边注中再次给出）。它足够小巧，适合作为贯穿全节的运行示例；同时也足够复杂，能展现出构造过程中的诸多难点。第二个例子将在 3.4.3 节给出，是经典 if–then–else 二义性的抽象版本。由于该文法具有二义性，表构造将会失败；这一示例将突出展示导致表构造过程失败的各种情形。

==== LR(1) 项目

在 LR(1) 语法分析器中，#it[Action] 表和 #it[Goto] 表编码了语法分析每一步中关于句柄和潜在句柄的信息。表构造算法使用 #it[LR(1) 项目];来表示句柄、潜在句柄以及与之关联的前瞻符号。一个 LR(1) 项目 $[A arrow.r beta med bullet med gamma, mono("a")]$ 由以下部分组成：一条产生式 $A arrow.r beta gamma$；一个占位符 $bullet$，用于标明栈顶在产生式右部中所处的位置；以及一个作为前瞻符号的特定终结符 #tt("a")。

#margin-term([LR(1) 项目（LR(1) item）], [$[A arrow.r beta med bullet med gamma, mono("a")]$，其中 $A arrow.r beta gamma$ 是一条文法产生式，$bullet$ 表示语法分析器栈顶的位置，而 #tt("a") 是文法中的一个终结符。])

表构造算法构造出 LR(1) 规范项目集族 $cal(C) thin cal(C) = { sans("CC")_0, sans("CC")_1, sans("CC")_2, dots.h, sans("CC")_n }$。每个 $sans("CC")_i in cal(C) thin cal(C)$ 代表 LR(1) 语法分析器的一个有效格局（configuration），或者说分析器的一个状态。它包含一个或多个 LR(1) 项目，用于表示与该分析状态相对应的句柄或潜在句柄。在深入表构造细节之前，我们需要对 LR(1) 项目做进一步说明。

对于产生式 $A arrow.r beta gamma$ 和前瞻符号 #tt("a")，占位符 $bullet$ 可以衍生出三种截然不同的项目，每种都有其自身含义。在每一种情形下，规范项目集族中某个集合 $sans("CC")_i$ 包含该项目，都表明分析器迄今看到的输入与文法中出现一个后跟 #tt("a") 的 $A$ 是相容的。占位符 $bullet$ 在项目中的位置区分了这三种情形：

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

+ $[A arrow.r bullet med beta gamma, mono("a")]$ 表明此处出现一个 $A$ 是合法的，而接下来识别一个 $beta$ 将向着发现 $A$ 迈出一步。我们把这种项目称为#it[可能项];（possibility）；它表示对已经看到之输入的一种可能补全方式。
+ $[A arrow.r beta med bullet med gamma, mono("a")]$ 表明语法分析器已经通过识别 $beta$ 而从状态 $[A arrow.r bullet med beta gamma, mono("a")]$ 向前推进了一步。接下来的一个合法步骤是识别 $gamma$。我们把这种项目称为#it[部分完成项];（partially complete）。
+ $[A arrow.r beta gamma med bullet, mono("a")]$ 表明语法分析器在允许 $A$ 后跟 #tt("a") 的上下文中已经完整发现了 $beta gamma$。若此时前瞻符号恰好是 #tt("a")，则该项目即为一个句柄，语法分析器可以将 $beta gamma$ 归约为 $A$。我们把这种项目称为#it[完成项];（complete）。

在一个 LR(1) 项目中，占位符 $bullet$ 左侧的符号代表来自产生式已识别部分的上下文——即#it[左上下文];（left context）。（栈上的状态则以某种摘要形式编码了该左上下文——本质上就是迄今为止的语法分析历史。）前瞻符号则提供了#it[右上下文];（right context）——一个符号的右上下文。当语法分析器发现自己处于一个包含 $[A arrow.r beta gamma med bullet, mono("a")]$ 的状态且当前前瞻符号为 #tt("a") 时，它便拥有了一个句柄，应当将 $beta gamma$ 归约为 $A$。

图 3.21 列出了由括号文法生成的全部 LR(1) 项目。左上角最先的两个项目尤为值得注意。第一个项目 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 代表语法分析器的初始状态——即寻找一个能够归约为 #it[Goal] 且后跟 #tt("eof") 的串。每次语法分析都从该状态开始。第二个项目 $[italic("Goal") arrow.r italic("List") med bullet, mono("eof")]$ 代表语法分析器所期望的终止状态——即找到了一个能够归约为 #it[Goal] 且后跟 #tt("eof") 的串。该项目代表每一次成功的语法分析。所有可能的合法分析过程，都是按照文法引导的方式将一系列分析器状态串联起来的序列：起于包含 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 的状态，止于包含 $[italic("Goal") arrow.r italic("List") med bullet, mono("eof")]$ 的状态。

==== 构造规范项目集族

为了构造 LR(1) 规范项目集族 $cal(C) thin cal(C)$，语法分析器生成器从分析器的初始状态 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 出发，构建一个涵盖所有可能转移的模型。该算法将语法分析器的每一个可能格局（即状态）表示为一组 LR(1) 项目的集合，并对这些 LR(1) 项目集合反复施加两种操作：求闭包（taking a closure）与计算转移（computing a transition）。

- `closure` 函数用于补全一个状态；给定某个核心项目集（core set of items），它会将这些项目所蕴含的所有相关 LR(1) 项目添加到该集合中。例如，凡是 $italic("Goal") arrow.r italic("List")$ 合法的地方，所有能够推导出 #it[List] 的产生式同样合法。因此，项目 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 蕴含着 $[italic("List") arrow.r bullet med italic("List") med italic("Pair"), mono("eof")]$ 和 $[italic("List") arrow.r bullet med italic("Pair"), mono("eof")]$。`closure` 会找出所有此类项目并把它们加入该状态。
- `goto` 函数用于建模从某个状态 $s$ 出发、在文法符号 $x$ 上发生转移后的效果。为此，算法检查 $s$ 中的 LR(1) 项目集合，找出其中所有 $bullet$ 恰好位于 $x$ 之前的项目，将 $bullet$ 越过 $x$ 向右移动一格，并把得到的新项目放入 `goto` 将要返回的结果集合中；最后调用 `closure` 补全这个新状态。

为了让开始符号易于定位，我们要求文法具有一个唯一的开始符号，且该开始符号不出现在任何产生式的右部。在括号文法中，这个符号就是 #it[Goal]。

项目 $[italic("Goal") arrow.r bullet med italic("List"), mono("eof")]$ 代表了括号文法语法分析器的初始状态：每次合法分析都要识别一个 #it[Goal]，其后紧跟 #tt("eof")。这一项目构成了 $cal(C) thin cal(C)$ 中第一个状态 $sans("CC")_0$ 的核心。

#margin-note[如果文法针对开始符号有多条产生式，那么其中每一条都会向 $sans("CC")_0$ 的核心中添加一个项目。]

==== 计算闭包

为了从核心计算分析器的完整初始状态 $sans("CC")_0$，算法必须把核心中各项目所蕴含的全部项目加入核心。图 3.22(a) 给出了执行这一计算的算法 `closure`。它遍历集合 $s$ 中的所有项目。如果某个项目里的占位符 $bullet$ 紧邻于某个非终结符 $C$ 之前，那么对于每一条能够推导出 $C$ 的产生式，`closure` 都必须添加一个或多个项目，并将 $bullet$ 置于以此方式构造出的每个项目的右部起始位置。

`closure` 背后的原理非常清晰。若 $[A arrow.r beta med bullet med C delta, mono("a")] in s$，而语法分析器识别出一个 $C$ 后跟 $delta mono("a")$，它就应当把 $beta C delta$ 归约为 $A$。`closure` 为每一种这样的可能性都向 $s$ 添加对应项目。

#margin-note[这里，$beta$ 和 $delta$ 表示可能出现在 $C$ 之前或之后的符号串。$beta$ 和 $delta$ 均可以为空。]

#margin-note[根据我们的经验，在手工构造 LR(1) 表的过程中，此处对 $"FIRST"(delta mono("a"))$ 的使用是人最容易出错的地方。]

对于产生式 $C arrow.r gamma$，`closure` 会针对 $"FIRST"(delta mono("a"))$ 中的每一个终结符构造一个项目：它在 $gamma$ 之前插入占位符 $bullet$，并附上对应的前瞻符号。

#eac-fig("3.22", [LR(1) 表构造的辅助函数。], {
  set par(justify: false)
  set text(size: 7.9pt)
  panels(
    cols: 2,
    [
      #algo(
        (0, [$italic("closure")(s)$]),
        (1, [*while* $(s #it[ is still changing])$ *do*]),
        (2, [*for each item* $[A arrow.r beta med bullet med C delta, mono("a")] in s$ *do*]),
        (3, [$italic("lookahead") arrow.l delta mono("a")$]),
        (3, [*for each production* $C arrow.r gamma in P$ *do*]),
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
        (1, [*for each item* $i in s$ *do*]),
        (2, [*if* $i$ *is* $[alpha arrow.r beta med bullet med x delta, mono("a")]$ *then*]),
        (3, [$t arrow.l t union {[alpha arrow.r beta x med bullet med delta, mono("a")]}$]),
        (1, [*return* $italic("closure")(t)$]),
      )
      #v(0.4em)
      (b) `goto` 函数
    ],
  )
})

对于括号文法，该构造先建立包含初始项目的集合 ${ \[italic("Goal") arrow.r bullet med italic("List"), mono("eof")\] }$，然后计算其闭包，从而得到 $sans("CC")_0$：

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

`closure` 是不动点计算的又一个实例。这个三重嵌套循环要么向 $s$ 中添加项目，要么保持 $s$ 不变，它绝不会从 $s$ 中删除任何项目。由于 LR(1) 项目的总数是有限的，该循环必然终止。三重循环表面上看似代价高昂，但仔细审视便会发现，$s$ 中的每个项目实际上只需处理一次；采用工作表（worklist）版本的算法便可利用这一事实提高效率。

==== 计算 `goto`

表构造中的第二个关键操作是 `goto` 函数。`goto` 接受一个代表语法分析器状态的集合（即某个 $sans("CC")_i in cal(C) thin cal(C)$）以及一个文法符号 $x$ 作为输入。根据 $sans("CC")_i$ 和 $x$，它计算出一个模型，用来表示分析器在状态 $sans("CC")_i$ 下识别出符号 $x$ 后所到达的状态。

如图 3.22(b) 所示，`goto` 函数接受一个 LR(1) 项目集合 $s$ 和一个文法符号 $x$，返回一个新的 LR(1) 项目集合。它遍历 $s$ 中的项目：每当找到一个 $bullet$ 紧邻 $x$ 之前的项目，就通过把 $bullet$ 向右越过 $x$ 来构造一个新项目。这个新项目代表分析器识别出 $x$ 之后的格局。`goto` 将这些新项目放入新集合中，再对其求闭包以补全分析器状态，最后返回这个新状态。

给定前面算出的 $sans("CC")_0$，构造过程便可以通过计算 $italic("goto")(sans("CC")_0, underline(mono("(")))$ 来求得分析器在读入首个 #underline(offset: 1.5pt, tt("(")) 后将到达的状态。`goto` 内部循环

#eac-fig("3.23", [构造 LR(1) 规范项目集族的算法。], algo(
  (0, [$sans("CC")_0 arrow.l emptyset$]),
  (0, [*for each* production of the form $italic("Goal") arrow.r alpha$ *do*]),
  (1, [$sans("CC")_0 arrow.l sans("CC")_0 union {[italic("Goal") arrow.r bullet med alpha, mono("eof")]}$]),
  (0, [$sans("CC")_0 arrow.l italic("closure")(sans("CC")_0)$]),
  (0, [$cal(C) thin cal(C) arrow.l { sans("CC")_0 }$]),
  (0, [*while* $(#it[new sets are still being added to ] cal(C) thin cal(C))$ *do*]),
  (1, [*for each* unmarked set $sans("CC")_i in cal(C) thin cal(C)$ *do*]),
  (2, [mark $sans("CC")_i$ as processed]),
  (2, [*for each* $x$ following a $bullet$ in an item in $sans("CC")_i$ *do*]),
  (3, [$italic("temp") arrow.l italic("goto")(sans("CC")_i, x)$]),
  (3, [*if* $italic("temp") in.not cal(C) thin cal(C)$ *then*]),
  (4, [$cal(C) thin cal(C) arrow.l cal(C) thin cal(C) union { italic("temp") }$]),
  (3, [record transition from $sans("CC")_i$ to $italic("temp")$ on $x$]),
))

会找出 4 个包含“$bullet med underline(mono("("))$”的项目。针对其中每个项目，`goto` 将 $bullet$ 越过 #underline(offset: 1.5pt, tt("(")) 来创建一个新项目。这 4 个项目构成了新集合的核心——即最前面的四个项目。随后 `goto` 调用 `closure` 补全该集合。在此次构造中，该集合记为 $sans("CC")_3$：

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

为构造 LR(1) 规范项目集族 $cal(C) thin cal(C)$，算法先计算初始集合 $sans("CC")_0$，接着系统地找出从 $sans("CC")_0$ 出发可达的每一个语法分析器状态所对应的项目集，再对每个新加入的集合重复这一过程，直到构建出全部可达语法分析器状态的集合。图 3.23 给出了这一算法。

为计算初始状态，算法针对左部为开始符号的每一条产生式各构造一个 LR(1) 项目，并将这些项目的并集求 `closure`，得到 $sans("CC")_0$。

为找出从 $sans("CC")_0$ 可达的所有状态，算法找出 $sans("CC")_0$ 中各项目里紧随占位符之后的每一个符号 $x$。针对每一个这样的 $x$，算法计算 $italic("goto")(sans("CC")_0, x)$。若该集合尚未出现在 $cal(C) thin cal(C)$ 中，就将其加入 $cal(C) thin cal(C)$。同时，算法还记录下从 $sans("CC")_0$ 经由 $x$ 转移到 $italic("goto")(sans("CC")_0, x)$ 的转移边。

#eac-fig("3.24", [括号文法上 LR(1) 构造过程的追踪记录。], align(center, table(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  align: (center, center, center, center, center, center, center),
  stroke: (y: 0.4pt + luma(80%)),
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

为了构建完整的规范项目集族，算法对集族中后续的每一个集合 $sans("CC")_i$ 重复这一过程。整个过程让人联想到子集构造算法（参见 2.6 节）。为确保算法对每个集合 $sans("CC")_i$ 仅处理一次，它采用了一种简单的标记方案：新集合创建时处于未标记状态，而在处理时将其标记，从而大幅减少了调用 `goto` 和 `closure` 的次数。

#margin-note[采用工作表（worklist）形式同样能达到相同效果。]

该构造同样是一个不动点计算。规范项目集族 $cal(C) thin cal(C)$ 是所有 LR(1) 项目集合之幂集的一个子集。`while` 循环关于 $cal(C) thin cal(C)$ 的规模是单调的：它只向 $cal(C) thin cal(C)$ 添加新集合，从不删除集合。如果 LR(1) 项目的集合共有 $n$ 个元素，那么 $cal(C) thin cal(C)$ 最多只能增长到 $2^n$ 个元素。由于 $2^n$ 是有限的，这一计算必定终止。

关于规范项目集族规模的这一上界实际上相当宽松。例如，括号文法共有 38 个 LR(1) 项目，但它产生的 $cal(C) thin cal(C)$ 仅仅包含 14 个集合，而上述上界 $2^(38)$ 则要庞大得多。对于更复杂的文法，由于 #it[Action] 和 #it[Goto] 表的规模随 $|cal(C) thin cal(C)|$ 增长，$cal(C) thin cal(C)$ 的大小便成了一个现实关切。正如 3.6 节所述，编译器编写者和语法分析器生成器的开发者都可以采取措施来缩减这些表的规模。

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

作为第一个完整例子，考察为括号文法构造 $cal(C) thin cal(C)$ 的过程。图 3.24 汇总了算法所执行的各步追踪，图 3.25 则展示了它创建出的各个具体集合。

算法首先计算 $italic("closure")([italic("Goal") arrow.r bullet med italic("List"), mono("eof")])$，得到 $sans("CC")_0$。随后它开始构建各种可能的分析器格局。从图 3.24 的第 1 轮迭代可以看到，$italic("goto")(sans("CC")_0, italic("List"))$ 生成了 $sans("CC")_1$，$italic("goto")(sans("CC")_0, italic("Pair"))$ 生成了 $sans("CC")_2$，而 $italic("goto")(sans("CC")_0, underline(mono("(")))$ 生成了 $sans("CC")_3$。其余文法符号 #it[Goal] 和 #underline(offset: 1.5pt, tt(")")) 则产生空集。在图 3.25 展示的每个集合 $sans("CC")_i$ 中，第一行都包含核心项目，后续各行包含由 `closure` 加入的项目。

#digression([上下文无关文法的分类], [
  我们可以根据文法进行语法分析的难易程度，将上下文无关文法的全集划分为一个层级体系。本章区分了四类文法：任意上下文无关文法（arbitrary CFG）、LR(1) 文法、LL(1) 文法以及正则文法（regular grammar，RG）。这些集合的嵌套关系如下图所示。

  #figs.ch03-dig-cfg-classes

  与受限更多的 LR(1) 文法或 LL(1) 文法相比，任意 CFG 在语法分析时需要更多时间。例如，Earley 算法能够分析任意 CFG，但它的最坏情况时间上界为 $O(n^3)$，其中 $n$ 是输入中的单词数。历史上，编译器编写者普遍认为 Earley 算法开销过高，难以用于实际场景。

  LR(1) 文法集合包含了无二义 CFG 的一大子类。LR(1) 文法能够采用自底向上的方式，在线性的从左到右扫描中仅凭一个单词的前瞻完成语法分析。构造 LR(1) 语法分析器的工具也已广泛普及。

  LL(1) 文法集合是 LR(1) 文法的一个重要子集。LL(1) 文法能够采用自顶向下的方式，在线性的从左到右扫描中仅凭一个单词的前瞻完成语法分析。同样有许多工具可用于构造 LL(1) 语法分析器；这类文法也很适合用于手工编写递归下降语法分析器。许多程序设计语言都可以用 LL(1) 文法来描述。

  正则文法（RG）是 CFG 的一个子集，其产生式的形式被限制为 $A arrow.r mono("a")$ 或 $A arrow.r mono("a") B$，其中 $A, B in italic("NT")$ 且 $mono("a") in T$。正则文法所表达的语言集合恰好与正则表达式完全相同。

  几乎所有的程序设计语言构造都可以写成 LR(1) 或 LL(1) 形式。因此，绝大多数编译器都采用基于这两类 CFG 之一的语法分析器。有些语言构造落在了 LR(1) 与 LL(1) 之间的狭缝中，但它们在实践中似乎并无多大用处。（参见习题 3.10 中的 Waite 文法。）
])

后续迭代按图 3.24 与图 3.25 所示填满 $cal(C) thin cal(C)$ 的其余部分。当不再有新集合被加入 $cal(C) thin cal(C)$ 时，构造过程终止。

==== 填充分析表

在获得文法的规范项目集族 $cal(C) thin cal(C)$ 之后，语法分析器生成器便可以通过遍历各个 $sans("CC")_i in cal(C) thin cal(C)$ 来填充 #it[Action] 表和 #it[Goto] 表。每个 $sans("CC")_i$ 成为一个语法分析器状态，其中的项目指明了相应 #it[Action] 表行中应当填入移进还是归约。

#eac-fig("3.26", [LR(1) 填表算法。], algo(
  (0, [*for each* $sans("CC")_i in cal(C) thin cal(C)$ *do*]),
  (1, [*for each item* $I in sans("CC")_i$ *do*]),
  (2, [*if* $I$ *is* $[A arrow.r beta med bullet med c gamma, mono("a")]$ *and* $italic("goto")(sans("CC")_i, c) = sans("CC")_j$ *then*]),
  (3, [$italic("Action")[i, c] arrow.l$ “#it[shift] $j$”]),
  (2, [*else if* $I$ *is* $[A arrow.r beta med bullet, mono("a")]$ *then*]),
  (3, [$italic("Action")[i, mono("a")] arrow.l$ “#it[reduce] $A arrow.r beta$”]),
  (2, [*else if* $I$ *is* $[italic("Goal") arrow.r beta med bullet, mono("eof")]$ *then*]),
  (3, [$italic("Action")[i, mono("eof")] arrow.l$ “#it[accept]”]),
  (1, [*for each* $n in italic("NT")$ *do*]),
  (2, [*if* $italic("goto")(sans("CC")_i, n) = sans("CC")_j$ *then*]),
  (3, [$italic("Goto")[i, n] arrow.l j$]),
))

#it[Action] 表与 #it[Goto] 表中的状态转移直接来自构造规范项目集族时记录的转移关系，如图 3.24 所示。

有三类项目会在 #it[Action] 表中生成表项：

#margin-note[同前一样，$beta$ 或 $delta$ 均可为空，也可以两者同时为空。]

+ 形如 $[A arrow.r beta med bullet med c delta, mono("a")]$ 的项目表明，在寻找非终结符 $A$ 的过程中，识别出终结符 $c$ 是合法的下一步。它在当前状态对应行中 $c$ 所在的列生成一个移进表项，并从构造追踪表（图 3.24）中 $sans("CC")_i$ 行、$c$ 列处查出识别器的下一状态。
+ 形如 $[A arrow.r beta med bullet, mono("a")]$ 的项目表明语法分析器已经找到了一个 $beta$。如果前瞻符号是 #tt("a")，那么该项目就是一个句柄。因此，它在当前状态对应行中 #tt("a") 所在的列生成一个针对产生式 $A arrow.r beta$ 的归约表项。
+ 形如 $[italic("Goal") arrow.r beta med bullet, mono("eof")]$ 的项目（其中 #it[Goal] 为开始符号）表示一个接受状态。语法分析器已经将输入流归约为 #it[Goal]，且当前前瞻符号为 #tt("eof")。该项目在当前状态对应行的 #tt("eof") 列生成一个接受（#it[accept]）动作。

#margin-note[填表动作也可以直接并入 $cal(C) thin cal(C)$ 的构造过程之中。]

图 3.26 中的算法将上述规则具体化。对于 LR(1) 文法，它应当唯一地确定 #it[Action] 表与 #it[Goto] 表中的各个表项。

要填充 #it[Goto] 表，算法无需重新计算 $italic("goto")(sans("CC")_i, n)$，只需查阅构造 $cal(C) thin cal(C)$ 期间记录下来的转移即可。对于本例而言，这些信息正记录在图 3.24 所示的追踪表中。

填表算法会忽略那些 $bullet$ 紧邻非终结符之前的项目。移进动作是在 $bullet$ 位于终结符之前时生成的，而归约动作和接受动作则是在 $bullet$ 位于产生式右端时生成的。那么如果 $sans("CC")_i$ 中包含一个项目 $[A arrow.r beta med bullet med gamma delta, mono("a")]$，其中 $gamma in italic("NT")$，又该如何呢？该项目本身不生成任何表项，但它出现在集合中会迫使 `closure`

将生成表项的项目纳入其中。当 `closure` 发现一个 $bullet$ 紧邻非终结符 $gamma$ 之前时，它会把所有以 $gamma$ 为左部的产生式加入集合，并让 $bullet$ 置于其右部最前端。这一过程实际上在 $sans("CC")_i$ 中实例化了 $"FIRST"(gamma)$：`closure` 会找出每一个 $x in "FIRST"(gamma)$，并将相应项目加入 $sans("CC")_i$，从而为每一个这样的 $x$ 生成移进表项。

最终为括号文法生成的分析表见原书第 122 页的图 3.17(b)。这两张表连同骨架 LR(1) 语法分析器一起，就构成了一个可正常工作的括号语言语法分析器。

在实际应用中，LR(1) 语法分析器生成器还必须生成骨架 LR(1) 语法分析器所需的其他辅助表。例如，当骨架分析器按 $A arrow.r beta$ 执行归约时，它需要从栈中弹出 $|beta|$ 个序对并将 $A$ 压入栈中。表生成器必须生成数据结构，把 #it[Action] 表的归约表项中记录的产生式（如 $A arrow.r beta$）同时映射到 $|beta|$ 与 $A$。此外，还需要其他辅助表——例如将表示文法符号的整数编号映射回其文本名称的映射表——以支持调试与输出诊断信息。

==== 再论句柄识别

LR(1) 语法分析器之所以高效，是因为它在 #it[Action] 表和 #it[Goto] 表中嵌入了一套快速的句柄识别机制。规范项目集族 $cal(C) thin cal(C)$ 实际上就代表了该文法的句柄识别 DFA。图 3.27 展示了括号文法对应的这一 DFA。

#margin-note[LR(1) 语法分析器使句柄的位置隐式固定在栈顶。这一设计大大减少了可能出现的句柄数量。]

我们已经知道括号语言并不是正则语言，那么 LR(1) 语法分析器为何能够用 DFA 来寻找句柄呢？LR(1) 语法分析器依赖于一个朴素的事实：#it[句柄的集合是有限的];。句柄的集合恰好就是所有完整 LR(1) 项目的集合——即占位符 $bullet$ 位于项目产生式最右端的那些项目。任何只包含有限个句子的语言都可以被 DFA 识别。既然产生式的数量和前瞻符号的数量都是有限的，完整项目的数量也必然是有限的，因此由句柄组成的语言就是一种正则语言。

当 LR(1) 语法分析器运行时，它交替执行两类动作：移进与归约。移进动作模拟句柄识别 DFA 中的转移步：每当分析器将输入流中的一个单词移进分析栈时，它同时依据该单词的语法类别在 DFA 中完成状态转移。当 DFA 到达一个接受状态时，便触发归约动作。此时，骨架分析器将句柄及其对应的 DFA 状态从栈中弹出，从而露出分析器开始寻找当前句柄之前的那个 DFA 状态——该状态正位于栈上句柄左端的下方。

#margin-note[在图 3.27 中，基于非终结符的转移以灰色显示。]

#eac-fig("3.27", [括号文法的句柄识别 DFA。], figs.ch03-fig-3-27)

归约动作利用句柄左部的非终结符在 DFA 中执行一次转移。它在 #it[Goto] 表中根据露出的状态和该非终结符查出这一转移，将该非终结符与新状态压入栈中（注：即把序对压入栈中）。实际上，LR(1) 骨架语法分析器正是利用归约动作来模拟针对各个新子目标的句柄识别 DFA 递归调用。

LR(1) 语法分析器在句柄识别阶段与归约动作之间交替推进。它不断将项目移进栈中，直到抵达 DFA 中的某个终止状态，随后将该句柄归约为其左部的非终结符。归约动作将接连出现的各个句柄识别阶段衔接起来：它们利用栈中露出状态所编码的左上下文，在体现刚识别出之非终结符的状态下重启句柄识别 DFA。在图 3.19 所示对 #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) 的语法分析过程中，分析器为第一个 #underline(offset: 1.5pt, tt("(")) 压入栈中的状态与在另一个 #underline(offset: 1.5pt, tt("(")) 之后读入 #underline(offset: 1.5pt, tt("(")) 时压入的状态并不相同；正是这些入栈的状态使它能够找出正确的句柄。

这个句柄识别 DFA 直接编码在 #it[Action] 表和 #it[Goto] 表中。每一条深色边对应于一个移进动作；例如 $italic("Action")\[1, underline(mono("(")) \]$ 中的 `shift 3` 就在 DFA 中产生了一条从 $sans("CC")_1$ 到 $sans("CC")_3$、标记为 #underline(offset: 1.5pt, tt("(")) 的边。每一条灰色边则对应于一个归约后的转移：若 $i$ 是露出的状态且 $italic("Goto")\[i, x\] = j$，那么 DFA 中就包含一条从 $sans("CC")_i$ 到 $sans("CC")_j$、标记为非终结符 $x$ 的灰色转移边。因此，图 3.27 中的 DFA 可以直接从图 3.17(b) 的 #it[Action] 表与 #it[Goto] 表中读出。

=== 3.4.3　表构造中的错误

作为 LR(1) 表构造的第二个例子，考虑边注中给出的经典 if–then–else 结构的二义文法。为了使 $cal(C) thin cal(C)$ 的规模保持在可控范围内，我们将规则 2 和规则 3 中的“`if` #it[Expr] `then`”部分替换成单一终结符 `ifthen`，并将所有其他语句抽象为单一终结符 `assign`。所得到的文法保留了原书第 93 页（第 3.2.3 节）所示原始文法的根本二义性。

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
  stroke: (y: 0.4pt + luma(80%)),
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

规范项目集族的构造从计算 $sans("CC")_0 = italic("closure")([italic("Goal") arrow.r bullet med italic("Stmt"), mono("eof")])$ 开始。图 3.28 给出了完整构造过程的追踪记录，图 3.29 展示了最终得到的 LR(1) 规范项目集族。仔细检视该文法的规范项目集族，就能看出表构造算法如何显露错误，以及填表算法如何发现这些错误。

填表算法一开始顺利推进，直到遇到 $sans("CC")_8$：

#align(center)[
  $sans("CC")_8 = mat(
    delim: "{", align: #left,
    1. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet \, med mono("eof")];
    2. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet \, med mono("else")];
    3. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt") \, med mono("eof")];
    4. med [italic("Stmt") arrow.r mono("ifthen") med italic("Stmt") med bullet med mono("else") med italic("Stmt") \, med mono("else")]
  )$
]

这些项目中的每一项都会在 #it[Action] 表中生成一个表项。不幸的是，它们对 #it[Action] 表中的同一表项做出了多重定义：$italic("Action")[8, mono("else")]$ 被项目 2 设为“`reduce 2`”，同时又被项目 4 设为“`shift 10`”。类似地，$italic("Action")[8, mono("eof")]$ 被项目 1 设为“`reduce 2`”，同时又被项目 3 设为“`shift 10`”。这些多重表项导致表构造失败。

这些被多重定义的位置正是二义文法的体现：对于某个合法句子，该文法存在两条不同的最右推导，这表现在某些合法上下文中，语法分析器在面对同一个前瞻符号时既可以移进也可以归约。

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

这种特定类型的冲突称为#it[移进-归约冲突];（shift-reduce conflict）。它之所以产生，是因为文法中的规则 2 是规则 3 的一个前缀。编译器编写者需要按照 3.2.3 节所示的方法消除文法的二义性。

#margin-term([移进-归约错误（Shift-reduce error）], [当 LR(1) 表构造算法试图将 #it[Action] 表中的同一表项同时定义为移进与归约时产生的错误。])

当语法分析器生成器遇到这类冲突时，表构造就会失败。语法分析器生成器应当向编译器编写者报告这一问题；然而，若不提及相关的 LR(1) 项目，就很难清晰地写出这样的错误消息。因此，大多数语法分析器生成器只给出诸如“#it[shift–reduce error]”之类的简洁提示，同时提供一种途径让用户（通常就是编译器编写者）查看所涉及的具体 LR(1) 项目。

作为另一种处理方式，LR(1) 语法分析器生成器也可以简单地以偏袒移进动作的方式来解决移进-归约冲突。这一选择会迫使分析器优先识别较长的产生式。对于 if–then–else 文法而言，这种决策会把每个 `else` 绑定到最内层尚未匹配的 `ifthen`——这恰好正是 3.2.3 节中消歧后文法所强制执行的规则。

二义文法还可能引发#it[归约-归约冲突];（reduce-reduce conflict）。如果文法中包含两条具有相同右部的产生式 $A arrow.r gamma delta$ 与 $B arrow.r gamma delta$，就会出现此类冲突：若某个状态 $sans("CC")_i$ 同时包含 $[A arrow.r gamma delta med bullet, mono("a")]$ 与 $[B arrow.r gamma delta med bullet, mono("a")]$，它就会为 $italic("Action")[i, mono("a")]$ 生成两个彼此冲突的归约动作。同样地，这一冲突反映了底层文法中存在的根本二义性，编译器编写者必须将其消除（参见 3.5.3 节）。

#margin-term([归约-归约错误（Reduce-reduce error）], [导致算法向 #it[Action] 表的单个表项指派两个不同归约动作的二义性错误。])

手工判定一个文法是否具有 LR(1) 性质既繁琐又容易出错。既然 LR(1) 语法分析器生成器已随处可得，检验给定文法是否具有 LR(1) 性质的首选方法就是直接对其运行 LR(1) 语法分析器生成器：若构造成功，则该文法具有 LR(1) 性质。

#section-review([
  LR(1) 语法分析器在工业界和学术界构建的编译器中都得到了广泛应用。这类分析器能够接受一大类语言，且其运行时间正比于所构造推导的规模。以各种实现语言编写的 LR(1) 语法分析器生成工具均已广泛普及。

  LR(1) 表构造算法是将形式理论应用于工程实践的典范。它系统地建立句柄识别 DFA 的模型，并将其编码进 #it[Action] 表与 #it[Goto] 表之中。这一构造过程需要对细节一丝不苟的专注，正是那种最适合交由程序自动化完成的任务——在严格执行此类计算方面，语法分析器生成器比人类表现得可靠得多。尽管如此，熟练的编译器编写者仍应当理解这些算法，因为它们揭示了语法分析器的工作原理，以及生成器可能遇到哪些错误、这些错误如何产生又该如何修复。
], [
  + 针对输入串“#underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt(")")) #underline(offset: 1.5pt, tt("(")) #underline(offset: 1.5pt, tt(")"))”，展示配有括号文法分析表的骨架 LR(1) 语法分析器每一步的执行过程。
  + 为边注所示的 #it[SheepNoise] 文法构造 LR(1) 规范项目集族。利用该规范项目集族构造 #it[Action] 表和 #it[Goto] 表，并展示所得语法分析器在输入“#underline(offset: 1.5pt, tt("baa")) #underline(offset: 1.5pt, tt("baa")) #underline(offset: 1.5pt, tt("baa"))”上的动作序列。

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

尽管如今已经有了高质量的语法分析器生成器，但为了构建出一个优质的语法分析器，编译器编写者仍需要理解大量实际问题。本节探讨若干在实践中经常出现、且对编译器可用性有重大影响的问题。

=== 3.5.1　错误恢复

程序员经常编译包含语法错误的代码。事实上，编译器被公认为发现这类错误的最快途径。在这种场景下，编译器必须在单次语法分析尝试中尽可能多地找出语法错误。因此，编译器编写者希望将语法分析器构建得能够从出错状态转移到某个可以继续进行语法分析的状态。

本章前面展示的示例语法分析器在发现语法错误时都表现出相同的行为：报告问题并立即停机。这种行为避免了编译器在一个不正确程序上继续浪费时间，然而却使得编译器在每次编译中至多只能发现一个语法错误。借助这样的编译器去找出代码文件中的所有语法错误，将会是一个漫长而痛苦的过程。

语法分析器应当在每次编译中尽可能多地发现语法错误。这就要求语法分析器具备从错误中“恢复”（recover）的机制——也就是说，转移到一个能够继续开展语法分析的状态。实现这一目标的常见方式是选定一个或多个单词，让语法分析器利用它们将输入流与其内部状态重新同步。当语法分析器遇到错误时，便不断丢弃输入符号，直到找到一个同步词（synchronizing word），然后将其内部状态重置为与“刚识别出该同步词”相一致的状态。

在类 Algol 语言中，通常使用分号作为语句分隔符，因此分号经常被选作同步词。当错误发生时，语法分析器反复调用词法分析器，直到找到一个分号为止。随后，它把状态切换到如果成功识别了一条完整语句（例如非终结符 #it[Stmt]）时本应进入的那个状态，而不是停留在出错状态。

在递归下降语法分析器中，代码只需不断丢弃单词直到遇见分号即可。此时，它可以把控制权返回到负责分析语句的例程报告成功的那个位置。这可能涉及操作运行时栈，或者使用类似 C 语言中 `setjmp` 和 `longjmp` 的非局部跳转。

在 LR(1) 语法分析器中，这种重同步过程更为复杂。语法分析器首先丢弃输入直到遇见分号；接下来，沿语法分析栈向栈底方向回溯查找，直到找到某个状态 $s$，使得 $italic("Goto")[s, italic("Stmt")]$ 是一个合法的非出错表项。栈中第一个满足该条件的状态就代表包含该错误的语句。随后，错误恢复例程将栈上直至该状态之上的所有表项弹出，将 $italic("Goto")[s, italic("Stmt")]$ 给出的状态压入栈中，并恢复正常的语法分析。

在表驱动语法分析器（无论是 LL(1) 还是 LR(1)）中，编译器编写者需要一种方式来告知语法分析器生成器应当在何处进行同步。这可以通过#it[错误产生式];（error production）来实现——即右部包含一个专门指示错误同步点的保留字以及一个或多个同步词法单元的产生式。有了这样的构造，语法分析器生成器便能够实现所期望的错误恢复行为。

当然，编译器不应当试图为一个存在语法错误的程序生成并优化代码。这就要求错误恢复机制与负责依次调用编译器各遍（pass）的驱动程序之间进行简单的握手协调，以便在一次失败的语法分析之后终止后续编译流程。

=== 3.5.2　一元运算符

经典表达式文法仅包含二元运算符。然而，代数记法中还包含一元运算符，例如一元负号与绝对值。程序设计语言中也会出现其他一元运算符，包括自增（autoincrement）、自减（autodecrement）、取地址（address-of）、解引用（dereference）、布尔取反（boolean complement）以及类型强制转换（typecast）。把这类运算符添加到表达式文法中需要格外小心。

考虑向经典表达式文法中添加一元绝对值运算符 $parallel$。绝对值的优先级应当高于 `×` 和 `÷`；不过，它的优先级又需要低于 #it[Factor]，以确保在应用 $parallel$ 之前先对括号内的表达式求值。图 3.30(a) 给出了编写该文法的一种方式。加入这些规则后，该文法仍然是 LR(1) 文法。它允许程序员对任意 #it[Factor] 取绝对值。

图 3.30(b) 展示了字符串 $parallel med mono("x") - 3$ 的语法分析树。它正确地表明生成的代码必须在执行减法之前先求值 $parallel med mono("x")$。该文法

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

禁止程序员写出 $parallel med parallel med mono("x")$，因为这在数学上几乎没有意义。不过，它确实允许写出 $parallel med (parallel med mono("x"))$，尽管这种写法与 $parallel med parallel med mono("x")$ 同样毫无意义。

无法写出 $parallel med parallel med mono("x")$ 几乎不会限制语言的表达能力。然而，对于其他一元运算符而言，这一问题就显得严峻得多。例如，C 程序员可能需要写出 `**p` 来解引用声明为 `char **p;` 的变量。我们也可以为 #it[Value] 添加一条解引用产生式：$italic("Value") arrow.r mono("*") med italic("Value")$。由此得到的文法仍然是一个 LR(1) 文法，甚至当我们将 $italic("Term") arrow.r italic("Term") med mono("×") med italic("Value")$ 中的 `×` 运算符替换为 `*`（从而像 C 语言那样重载运算符“#tt("*")”）时，它依然是 LR(1) 文法。同样的方法也适用于一元负号。

=== 3.5.3　处理上下文相关的二义性

用同一个单词表示两种截然不同的含义可能会制造语法二义性。这一问题的一个例子曾出现在多种早期程序设计语言中，包括 FORTRAN、PL/I 和 ADA。这些语言同时使用圆括号来括起数组引用的下标表达式以及子程序或函数的实参列表。给定一个文本引用，例如 `fee(i,j)`，文法会存在两个推导：一个将其视作二维数组，另一个将其视作过程调用。区分这两种情况需要获知 `fee` 的声明类型——而这类信息在语法表层并不明显。无论在哪种情况下，词法分析器无疑都会将 `fee` 归类为 `name`。

这两种构造都不曾出现在经典表达式文法中。我们可以添加从 #it[Factor] 推导出它们的产生式：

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

由于规则 14 和 15 展开为完全相同的右部，该文法是二义的。LR(1) 表构造器会在两条产生式之间报告一个归约-归约冲突。

#margin-note[在第 3.3.1 节中，我们看到为 #it[Subscript] 和 #it[Call] 使用不同的括号同样可以消除这种二义性。]

消解这种二义性需要借助语法之外的知识。在自顶向下递归下降语法分析器中，编译器编写者可以把 #it[Subscript] 和 #it[Call] 的代码合并起来，并加入检查 `name` 声明类型所需的额外代码。而在用语法分析器生成器构建的表驱动语法分析器中，解决方案必须在工具所提供的框架内运作。

人们采用过两种不同的方案来解决这一问题。编译器编写者可以将函数调用与数组引用合并为同一条产生式。这种方案把问题推迟到后续翻译阶段再处理，届时可以利用由声明推导出的类型信息来消解歧义。语法分析器必须构造出一种能够保留任一消解方案所需全部信息的表示；随后的某个步骤会再把该引用重写为数组引用或函数调用。

#margin-note[对于自顶向下语法分析器，编译器编写者还需要对 `name` 的出现提取左公因子。]

另一种方案是让词法分析器根据标识符的声明类型（而非微语法）来分类标识符。这一方案需要词法分析器与语法分析器之间进行握手协作；只要源语言具备先定义后使用（define-before-use）规则，这种协作就不难安排。声明会在使用发生之前被语法分析，于是语法分析器可以向词法分析器开放其内部符号表，从而将标识符区分为截然不同的类别，例如 `variable-name` 和 `function-name`。这些类别随后作为不同的非终结符出现在文法中。相应的产生式变为：

#margin-term([先定义后使用（Define-before-use）], [许多程序设计语言要求每个名称在代码中被使用前必须先声明。])

#align(center, table(
  columns: (auto, auto, auto, auto),
  align: (center, left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.24em),
  fill: (x, _) => if x == 0 { luma(88%) } else { none },
  [14], [#it[Subscript]], [$arrow.r$], [`variable-name` #underline(offset: 1.5pt, tt("(")) #it[ArgList] #underline(offset: 1.5pt, tt(")"))],
  [15], [#it[Call]], [$arrow.r$], [`function-name` #underline(offset: 1.5pt, tt("(")) #it[ArgList] #underline(offset: 1.5pt, tt(")"))],
))

经此改写后，文法便不再具有二义性。词法分析器在两种情况下各自返回不同的语法类别，语法分析器也就能够将它们区分开来。

当然，语言设计者本身就可以避免此类二义性。诸如 C 和 BCPL 等语言对函数调用和数组元素引用采用了不同的语法，从而从根源上消除了这种二义性。

#section-review([
  错误定位、错误信息以及错误恢复对于编译器用户的使用体验都至关重要。编译器编写者需要确保编译器尽可能多地发现错误，并尽可能清晰地报告引发这些错误的原因。

  一元运算符和二义性构造会给程序设计语言文法带来复杂性。编译器编写者可以通过调整文法、改变语法分析器与词法分析器之间的交互方式，或者将两者结合起来处理这些问题。
], [
  + 程序设计语言 C 使用方括号表示数组下标，使用圆括号表示过程或函数调用。这一设计如何简化了 C 语言语法分析器的构造？
  + 上述一元绝对值文法为一元运算符引入了一个新的终结符。考虑向经典表达式文法中添加一元负号：同一个终结符同时扮演两种截然不同的角色这一事实，是否会引入复杂性？请说明理由。
])

== 3.6　高级主题

为了构建一个令人满意的语法分析器，编译器编写者必须理解设计文法与语法分析器的基础知识。当手头已经有了一个能正常工作的语法分析器时，往往还存在进一步改善其性能的途径。本节探讨语法分析器构造中的两个具体议题。首先，我们考察对文法施加以缩短推导长度、从而加快语法分析速度的变换；这些思想同时适用于自顶向下和自底向上语法分析器。其次，我们讨论对文法以及 #it[Action] 表和 #it[Goto] 表施加以减小表规模的变换；这些技术仅适用于 LR 语法分析器。

=== 3.6.1　优化文法

尽管语法分析如今已不再占据编译时间的主要份额，但编译器仍不应在语法分析上浪费不必要的时间。文法的具体形式直接影响对其实施语法分析所需的工作量。自顶向下和自底向上语法分析器都要构造推导。对于推导中的每一条产生式，自顶向下语法分析器都要执行一次展开，而自底向上语法分析器则要执行一次归约。因此，产生更短推导的文法在语法分析时耗时更少。

#eac-fig("3.31", [重访经典表达式文法。], panels(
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

编译器编写者常常可以改写文法以降低语法分析树的高度。这会减少自顶向下语法分析器中的展开次数，以及自底向上语法分析器中的归约次数。优化文法并不能改变语法分析器的渐近时间复杂度；毕竟，对于输入流中的每一个符号，语法分析树都必须拥有一个叶节点。然而，降低文法中高频使用部分（如表达式文法）的常数因子，仍能带来足以证明其努力物有所值的性能提升。

再次考察经典左递归表达式文法，如图 3.31(a) 所示。其 LR(1) 分析表见图 3.33。即便对于简单的表达式，该文法也会生成相当庞大的语法分析树。例如，图 3.31(b) 所示的 `a + 2 × b` 语法分析树共有 14 个节点。其中五个节点是我们无法消去的叶节点——改写文法并不能缩短输入程序。然而，内部节点的数量及其分布完全取决于推导过程。

任何仅有一个子节点的内部节点都是可以优化的候选对象。节点序列 $italic("Expr") arrow.r italic("Term") arrow.r italic("Factor") arrow.r chevron.l #tt("name, a") chevron.r$ 仅为输入流中的单个单词就耗费了四个节点。我们可以通过把 #it[Factor] 的各备选展开式折叠进 #it[Term]，从而至少消去一层——即 #it[Factor] 节点层，如图 3.32(a) 所示。这一改动使 #it[Term] 的备选分支数量增加为原来的三倍，但将语法分析树缩减了一层，如图 3.32(b) 所示。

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

在 LR(1) 语法分析器中，这项改动消除了九次归约动作中的三次，而保留了全部五次移进动作。在针对等价预测文法的自顶向下递归下降语法分析器中，它则会消除 14 次过程调用中的 3 次。

一般而言，任何右部仅含一个符号的产生式都可以被折叠消去。我们把这类产生式称为#it[无用产生式];（useless production）。有时，无用产生式也能发挥特定作用——让文法更紧凑、或许也更易读，或者强迫推导呈现出某种特定形态。（回想一下，我们最初最简单的表达式文法虽然能接受 `a + 2 × b`，但并未在语法分析树中编码任何优先级概念。）

在第 5.3 节中，我们将讨论把计算绑定到语法分析过程中特定位置的方法。在那种语境下，一条在句法上看似无用的产生式可能在翻译中扮演关键角色——它在推导中创造了一个可以触发特定动作的位置。

折叠消去无用产生式是有代价的。在 LR(1) 语法分析器中，这会使分析表变得更大。在我们的例子中，消去 #it[Factor] 从 #it[Goto] 表中移除了一列，但为 #it[Term] 增加的产生式使 $cal(C) thin cal(C)$ 的规模从 32 个集合增加到 46 个集合。于是，分析表虽然少了一列，却多出了 14 行。由此得到的语法分析器执行的归约更少（因而运行得更快），但分析表体积却变大了。

在手工编写的递归下降语法分析器中，更大的文法可能会增加在展开某个左部之前必须进行比较的备选分支数量。编译器编写者有时可以通过合并分支情况来补偿这笔增加的开销。例如，在图 3.10 的递归下降语法分析器中，例程 #it[ExprPrime] 里针对单词 `+` 和 `-` 的代码就被合并到了一起，因为语法分析器在这两种情况下采取相同的动作。

=== 3.6.2　减小 LR(1) 表的规模

令人遗憾的是，即便针对很小的文法，生成的 LR(1) 表也可能相当庞大。原书第 150 页的图 3.33 展示了经典表达式文法的 #it[Action] 表和 #it[Goto] 表。减小 LR(1) 表规模的技术有很多，本小节介绍其中三种方法。

==== 缩减文法

编译器编写者常常可以重新编码文法以减少产生式的数量。产生式越少，通常导出的分析表也越小。例如，在经典表达式文法中，数字与标识符之间的差异对于 #it[Goal]、#it[Expr]、#it[Term] 和 #it[Factor] 的产生式来说无关紧要。将两条产生式 $italic("Factor") arrow.r #tt("num")$ 和 $italic("Factor") arrow.r #tt("name")$ 替换为单条产生式 $italic("Factor") arrow.r #tt("val")$，就能把文法缩减一条产生式。在 #it[Action] 表中，每个终结符都独占一列；把 `num` 和 `name` 折叠为单个符号 `val` 会移去其中一列。当然，词法分析器必须相应地为 `num` 和 `name` 返回相同的语法类别（即相同的单词）。

类似的思路也适用于将 `×` 和 `÷` 合并为一个终结符 `muldiv`，以及将 `+` 和 `-` 合并为一个终结符 `addsub`。每一次这样的替换都会减少一个终结符和一条产生式。这三项改动产生了图 3.34(a) 所示的缩减版表达式文法。该文法生成的 $cal(C) thin cal(C)$ 更小，从而减少了分析表的行数；同时由于终结符更少，分析表的列数也随之减少。

#margin-note[将 `+` 和 `-` 合并为同一个类别，其效果等同于第 3.6.1 节中讨论的自顶向下递归下降语法分析器里合并分支情况的做法。]

由此得到的 #it[Action] 表与 #it[Goto] 表如图 3.34(b) 所示。其中的 #it[Action] 表包含 132 个表项，#it[Goto] 表包含 66 个表项，共计 198 个表项。与原文法那包含 384 个表项的分析表相比，这显得相当精简——仅通过修改文法就使表的规模缩减了 48%。

其他因素可能会限制编译器编写者合并产生式的能力。特别是，两条看似相似的产生式可能需要不同的语法制导翻译方案，从而使合并它们变得不切实际（参见第 5.3 节）。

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
      [*State*], [`eof`], [`+`], [`-`], [`×`], [`÷`], [#tt("(")], [#tt(")")], [`num`], [`name`], [#it[Expr]], [#it[Term]], [#it[Factor]],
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
        [*State*], [`eof`], [`addsub`], [`muldiv`], [#tt("(")], [#tt(")")], [`val`], [#it[Expr]], [#it[Term]], [#it[Factor]],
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

缩减文法可以显著减小 #it[Action] 表和 #it[Goto] 表的规模。即便如此，所得的分析表依然可能存在进一步改进的空间。以图 3.34(b) 中的表为例：#it[Action] 表中状态 0、6 和 7 的行完全相同，状态 4、11、15 和 17 的行也完全相同。表生成器可以将相同的行或列合并，并相应地重新映射状态编号。将上述两组中的相同行合并后，图 3.34(b) 中 #it[Action] 表的规模还能从 132 个表项进一步缩减到 102 个表项，再减少 23%。

#margin-note[这两项技术合在一起，使表规模从 288 个表项缩减到 102 个表项，降幅达 65%。]

为了使用合并后的表，骨架语法分析器需要一个从语法分析器状态映射到 #it[Action] 表行索引的映射表。表生成器也可以用类似方式合并相同的列。对 #it[Goto] 表单独检查，则会得到另一组不同的状态合并方式——特别是，所有全为零的行都应当压缩为同一行。

在某些情况下，表生成器可以证明两行或两列仅在其中一方为“出错”表项（在我们的插图中以空白表示）的位置上存在差异。在图 3.33 中，`eof` 列与 `num` 列就仅在其中一列为空白的位置上不同。合并这样的列在面对正确输入时会产生完全相同的行为；但它会改变语法分析器面对错误输入时的行为，从而可能妨碍分析器给出准确且有帮助的出错信息。

合并行与列的机制类似于第 2.5.4 节讨论过的缩减 DFA 转移函数表的技术。这些技术能够直接减小表的体积。如果这种空间缩减为每次查表都引入了一层额外的间接寻址，那么这些内存访问操作的开销就必须与所节省的内存空间直接权衡。表生成器也可以采用其他稀疏矩阵表示技术——同样地，实现者必须权衡内存占用与访问开销上升之间的利弊。

==== 直接编码分析表

作为最后的改进手段，语法分析器生成器可以放弃表驱动的骨架语法分析器，转而采用直接编码（direct-coded）的实现方式。每个状态都变成一小段 case 语句或一组 if–then–else 语句，用来测试下一个符号的类型，并执行相应的移进、归约、接受或报错操作。#it[Action] 表和 #it[Goto] 表被直接替换为代码。（我们在第 2.5.2 节中曾见过针对词法分析器的类似变换。）

由此得到的语法分析器避免了对 #it[Action] 和 #it[Goto] 表中所有“无关（don’t care）”状态（在插图中显示为空白）的显式表示。不过，由于现在每个状态都需要代码，这部分节省下来的空间可能会被膨胀的代码体积所抵消。无论如何，新的语法分析器不再包含分析表，不执行任何查表操作，也省去了骨架语法分析器中的外层循环。虽然它的代码结构几乎令人类无法阅读，但其执行速度应当快于对应的表驱动语法分析器。如果配合恰当的代码布局技术，所得语法分析器在指令缓存和虚拟内存方面都能展现出极佳的局部性。例如，编译器编写者可以把表达式文法的相关例程放在同一个虚拟内存页面中，使它们在指令缓存中彼此不发生冲突。

==== 使用其他构造算法

目前还存在若干其他构造 LR 风格语法分析器的算法。其中包括 SLR(1) 构造算法（代表简单 LR(1)，#underline(offset: 1.5pt)[s]imple #underline(offset: 1.5pt)[LR(1)]）和 LALR(1) 构造算法（代表前瞻 LR(1)，#underline(offset: 1.5pt)[l]ook#underline(offset: 1.5pt)[a]head #underline(offset: 1.5pt)[LR(1)]）。这两种构造算法生成的表都比规范 LR(1) 算法更小。

SLR(1) 算法所接受的文法类比规范 LR(1) 构造算法更小。SLR(1) 文法受到限制，使得填表算法能够利用 FOLLOW 集来区分移进表项与归约表项。这一限制消除了在项目中保存前瞻符号的需要，从而使所得的规范项目集族拥有更少的状态，分析表也就拥有更少的行。这一技术能够接受许多具有实用价值的文法。

LALR(1) 算法基于这样一项观察：表示某个状态的集合中，核心项目才是关键，其余项目都可以通过计算该集合的闭包来补齐。LALR(1) 表构造先仅使用核心项目来计算规范项目集族，并在达到不动点后再计算它们的闭包。它生成的规范项目集族在规模上与 SLR(1) 构造算法相近；两者细节有所不同，但表的大小大致相当。

#margin-note[回想一下，一个集合中的#it[核心];项目是指由 #it[goto] 函数直接产生的那些项目。由 #it[closure] 添加进来的项目不是核心项目。]

本章前面介绍的规范 LR(1) 构造算法是这些表构造算法中最为通用的。它生成的表最大，但所能接受的文法类也最广。配合适当的表缩减技术，LR(1) 表的大小可以逼近那些适用范围更窄的技术所生成的表。

SLR(1) 构造算法接受的文法类小于 LALR(1) 构造算法；而 LALR(1) 构造算法接受的文法类又小于规范 LR(1) 构造算法。然而，一个略带反直觉的结论是：任何拥有 LR(1) 文法的语言，同时也一定拥有 SLR(1) 文法和 LALR(1) 文法。只不过，针对这些限制更强的构造算法时，必须将文法调整塑造成能让算法区分移进动作与归约动作的形式。

== 3.7　总结与展望

几乎每一部编译器都包含一个语法分析器。多年来，语法分析一直是备受关注的研究热点，由此催生了多种构建高效语法分析器的技术。LR(1) 文法族涵盖了所有可以确定性进行语法分析的上下文无关文法。相关工具能产出既高效又具备可证明的强检错能力的语法分析器。这一特性组合，加之 LR(1)、SLR(1) 和 LALR(1) 文法的语法分析器生成器广泛普及，已经大大削弱了人们对其他自底向上语法分析技术（如算符优先分析）的兴趣。

自顶向下的递归下降语法分析器也有其独特的优势。它们可以说是手工编写时最容易构造的语法分析器，并提供了极佳的检测和修复语法错误的机会。它们运行高效；事实上，一个精心构造的自顶向下递归下降语法分析器完全可以比表驱动的 LR(1) 语法分析器更快。（LR(1) 的直接编码方案或许可以弥补这一速度差距。）在自顶向下递归下降语法分析器中，编译器编写者还能更轻松地巧妙化解源语言中可能困扰 LR(1) 语法分析器的二义性——例如允许关键字名称同时作为标识符出现的语言。无论出于何种原因需要手工构造语法分析器，自顶向下递归下降方法都是明智之选。

在 LR(1) 文法与 LL(1) 文法之间做选择时，决策往往取决于可用工具的情况。在实践中，很少（甚至几乎没有）程序设计语言构造会落入 LR(1) 文法与 LL(1) 文法之间的夹缝里。因此，基于手头现有的语法分析器生成器开工，总是比从零实现一个语法分析器生成器要明智得多。

#margin-note[关于存在 LR(1) 文法却不存在等价 LL(1) 文法的语言示例，请参见习题 3.10。]

虽然人们也拥有更通用的语法分析算法，但在实践中，LR(1) 与 LL(1) 对 CFG 所施加的限制似乎足以让语言设计者表达出实际程序设计语言中绝大部分特性。

== 本章注记

最早的编译器采用手工编写的语法分析器 \[28,238,324\]。ALGOL-60 丰富的语法向早期编译器编写者发出了挑战。他们尝试了形形色色的语法分析方案；Randell 与 Russell 对 ALGOL-60 编译器中所使用的方法做了综述 \[303\]。

Irons 是最早将语法与翻译相分离的学者之一 \[214\]。Lucas 似乎是最先引入递归下降语法分析概念的人 \[263\]。Conway 将类似的思想应用于一台高效的单遍 COBOL 编译器之中 \[103\]。

LL 与 LR 语法分析背后的思想形成于 20 世纪 60 年代。Lewis 与 Stearns 引入了 LL($k$) 文法 \[253\]，而 Rosenkrantz 与 Stearns 则更深入地刻画了 LL($k$) 文法的性质 \[313\]。

Foster 提出了一种将部分文法变换为 LL(1) 形式的算法 \[161\]。Wood 形式化了文法提取左公因子的概念，并探索了将文法变换为 LL(1) 形式所涉及的理论问题 \[365–367\]。

Knuth 奠定了 LR(1) 语法分析背后的理论基础 \[239\]。DeRemer 等人发展出 SLR(1) 和 LALR(1) 表构造算法，使 LR 语法分析器生成器在当时内存极其有限的计算机上变得切合实际 \[132,133\]。Waite 与 Goos 描述了在 LR(1) 表构造算法中自动消去无用产生式的技术 \[352\]。Penello 提出了将分析表直接编码为可执行代码的方案 \[291\]。Aho 与 Ullman 的著作 \[9\] 是关于 LL 与 LR 语法分析的权威参考书。习题 3.10 中的示例文法由 Bill Waite 提供。

20 世纪 60 至 70 年代还涌现了若干用于分析任意 CFG 的算法。Cocke 与 Schwartz \[98\]、Earley \[146\]、Kasami \[223\] 以及 Younger \[370\] 均独立提出了计算复杂度相近的算法。Earley 算法尤其值得一提的是它与 LR(1) 表构造算法之间的相似性。他的算法在语法分析时（而非运行时）推导出可能的分析状态集合，而 LR(1) 技术则是在语法分析器生成器中预先计算这些状态集合。从宏观视角来看，LR(1) 算法正像是 Earley 算法的一种自然优化。

#margin-note[原文此处印作“at parse time, rather than at runtime”；从上下文看，作者意在将 Earley 算法在“语法分析时”动态推导状态集与 LR(1) 技术在“构建时”（由语法分析器生成器）预先计算状态集相对比。]

== 习题

#margin-note[*第 3.2 节*]

#enum(
  start: 1,
  [编写一个用于描述正则表达式语法的上下文无关文法。],
  [在一次考试中，当被要求定义无二义上下文无关文法时，两名学生给出了不同的回答。第一名学生将其定义为：“对于每个句子，按最左推导都具有唯一语法分析树的文法。”第二名学生将其定义为：“对于每个句子，按任意推导都具有唯一语法分析树的文法。”哪一位学生的回答是正确的？],
  [考虑一个接受两种命令的机械臂：$triangle.stroked.b$ 表示往袋子里放一个苹果，$triangle.stroked.t$ 表示从袋子里取出一个苹果。假定机械臂初始时袋子为空。

  对于该机械臂而言，合法命令序列的任一前缀中所包含的 $triangle.stroked.t$ 命令数都不能多于 $triangle.stroked.b$ 命令数。因此，$triangle.stroked.b triangle.stroked.b triangle.stroked.t triangle.stroked.t$ 与 $triangle.stroked.b triangle.stroked.t triangle.stroked.b$ 是合法命令序列，而 $triangle.stroked.b triangle.stroked.t triangle.stroked.t triangle.stroked.b$ 与 $triangle.stroked.b triangle.stroked.t triangle.stroked.b triangle.stroked.t triangle.stroked.t$ 则不是。

  请编写一个能够表示该机械臂所有合法命令序列的文法。],
)

#margin-note[*第 3.3 节*]

#enum(
  start: 4,
  [下面的文法不适用于自顶向下预测语法分析器。请指出其问题所在，并通过改写文法来修正它。证明你改写后的新文法满足 LL(1) 条件。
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
  [能够自顶向下、从左到右线性扫描、使用 $k$ 个单词前瞻进行语法分析的文法称为 LL($k$) 文法。正文中是以 FIRST 集来刻画 LL(1) 条件的。你会如何定义用于描述 LL($k$) 条件所需的 FIRST 集？],
  [假设有一部电梯受两个命令控制：$arrow.t$ 使电梯上升一层，$arrow.b$ 使电梯下降一层。假定大楼任意高，且电梯初始位于第 $x$ 层。

  请编写一个 LL(1) 文法，生成满足以下条件的任意命令序列：(1) 从不使电梯降到第 $x$ 层以下；(2) 在序列结束时总是使电梯回到第 $x$ 层。例如，$arrow.t arrow.t arrow.b arrow.b$ 和 $arrow.t arrow.b arrow.t arrow.b$ 是合法命令序列，而 $arrow.t arrow.b arrow.b arrow.t$ 和 $arrow.t arrow.b arrow.b$ 则不是。空序列是合法的。证明你的文法是 LL(1) 文法。],
)

#margin-note[*第 3.4 节*]

#enum(
  start: 7,
  [自顶向下和自底向上语法分析器以不同的次序构造语法分析树。请编写一对程序 `TopDown` 和 `BottomUp`，两者都接受一棵语法分析树并按节点的构造顺序打印出来。`TopDown` 应当显示自顶向下语法分析器的构造顺序，而 `BottomUp` 应当显示自底向上语法分析器的构造顺序。],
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
      [4], [], [$bar$], [#underline(offset: 1.5pt, tt("a"))],
      [5], [#it[B]], [$arrow.r$], [#underline(offset: 1.5pt, tt("(")) #it[B] #underline(offset: 1.5pt, tt("]"))],
      [6], [], [$bar$], [#underline(offset: 1.5pt, tt("b"))],
    ))
    证明该文法是 LR(1) 文法。
  ],
)

#margin-note[*第 3.6 节*]

#enum(
  start: 11,
  [编写一个包含二元运算符（`+` 和 `×`）、一元负号（`-`）、自增（`++`）和自减（`--`）的表达式文法，并使它们具备各自惯常的优先级。假定不允许连续出现多个一元负号，但允许连续出现多个自增与自减运算符。],
)

#margin-note[*第 3.7 节*]

#enum(
  start: 12,
  [考虑为程序设计语言 SCHEME 构建语法分析器的任务。对比采用自顶向下递归下降语法分析器与采用表驱动 LR(1) 语法分析器所需付出的工作量。（假定你手头已经拥有一个 LR(1) 表生成器。）],
)
