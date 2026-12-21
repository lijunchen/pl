#import "../common.typ": *

= XML 与 Scheme <oleg-xml>

#note[原文：#link("https://okmij.org/ftp/Scheme/xml.html")[XML and Scheme]，作者最后更新于 2014 年 5 月 7 日。]

#strong[工具：SSAX、SXML、SXPath、SXSLT]

- #link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[解析 XML 文档的函数式框架]
- #link("https://okmij.org/ftp/Scheme/xml.html#SXML-spec")[SXML 规范]
- #link("https://okmij.org/ftp/Scheme/xml.html#SXPath")[SXPath]——SXML 查询语言，XPath 的实现
- #link("https://okmij.org/ftp/Scheme/xml.html#SXSLT")[SXML 的遍历与变换]
- #link("https://okmij.org/ftp/Scheme/xml.html#typed-SXML")[HSXML：有类型的 SXML]

#strong[应用、例子与示例代码]

- 撰写网页、XML 文档和（PDF）论文
  - #link("https://okmij.org/ftp/Scheme/xml.html#XML-authoring")[用 SXML 作一门表达力更强的高阶标记语言]
  - #link("https://okmij.org/ftp/Scheme/xml.html#Math-authoring")[用 SXML 撰写 LaTeX/PDF 数学论文]
  - #link("https://okmij.org/ftp/Scheme/xml.html#SXML-diff")[用更新游标联合处理两个不可变的 SXML 文档]
  - #link("https://okmij.org/ftp/Scheme/xml.html#SXML-as-database")[用 SXML 作规范化的数据库]
- #link("https://okmij.org/ftp/Scheme/xml.html#literate-DTD")[文学式 XML/DTD 编程]
- SSAX 解析工具包的应用
  - #link("https://okmij.org/ftp/Scheme/xml.html#SSAX-parsing-examples")[流式（SAX）解析与 DOM 解析的完整示例]
  - 解析与反解析一个用到许多命名空间的 XML 文档：DAML/RDF
  - #link("https://okmij.org/ftp/Scheme/xml.html#SSAX-pull")[XML 的#emph[拉取式解析]与 `SSAX`]
  - #link("https://okmij.org/ftp/Scheme/xml.html#parent-ptr")[论 SXML 树中的父指针]
  - #link("https://okmij.org/ftp/Scheme/xml.html#validation")[在 SSAX 解析时做有限的 XML 文档类型验证与数据类型转换]
  - #link("https://okmij.org/ftp/Scheme/xml.html#HTML-parser")[宽松地解析或许不合法的 HTML]
- #link("https://okmij.org/ftp/Scheme/xml.html#SXSLT-examples")[实用的（上下文有关的）SXML 变换的完整示例]

#link("https://okmij.org/ftp/Scheme/xml.html#Papers")[论文与报告]

#link("http://lists.sourceforge.net/lists/listinfo/ssax-sxml")[SSAX-SXML 邮件列表]　#link("http://ssax.sourceforge.net/")[SSAX-SXML 在 SourceForge 上的项目]

#strong[杂篇]

- #link("https://okmij.org/ftp/Scheme/xml.html#PCDATA-ANY")[`CDATA`、`#PCDATA` 与 `ANY`]
- #link("https://okmij.org/ftp/Scheme/xml.html#SOAP-SXML")[SOAP 1.2 与 SXML]
- #link("https://okmij.org/ftp/Scheme/xml.html#eval-SXML")[对 SXML #emph[求值]]
- #link("https://okmij.org/ftp/Scheme/xml.html#executable-XML")[XEXPR、SXML 与“可执行的”XML 代码]

== 论文与报告

#link("https://okmij.org/ftp/Scheme/SXML-short-paper.html")[SXML 简介] \
2000 年 9 月 17 日在蒙特利尔举行的 Workshop on Scheme and Functional Programming 2000 上的一个微型报告。

A better XML parser through functional programming \
#link("http://link.springer.de/link/service/series/0558/tocs/t2257.htm") \
#link("https://okmij.org/ftp/papers/XML-parsing.ps.gz")[`XML-parsing.ps.gz`]（69K） \
#link("https://okmij.org/ftp/papers/XML-parsing-talk.ps.gz")[`XML-parsing-talk.ps.gz`]（93K） \
论文发表于 LNCS 第 2257 卷，版权归 Springer-Verlag 所有。文件 `XML-parsing.ps.gz` 是这篇有版权的论文的本地副本。文件 `XML-parsing-talk.ps.gz` 是在 PADL 2002（第四届声明式语言实用方面国际研讨会）上所作报告的讲稿。报告的主题是 SSAX API 的推导，以及 SSAX 与其他函数式 XML 解析器、与 Expat 的比较。

#link("https://okmij.org/ftp/Scheme/xml.html#SXML-spec")[SXML Specification，有 SXML、HTML、LaTeX 和 PDF 四种格式] \
ACM SIGPLAN Notices, v.37(6), pp. 52-58, June 2002.

XML, XPath, XSLT implementations as SXML, SXPath, and SXSLT \
#link("https://okmij.org/ftp/papers/SXs.pdf")[`SXs.pdf`]（175K） \
#link("https://okmij.org/ftp/papers/SXs-talk.pdf")[`SXs-talk.pdf`]（200K） \
2002 年 10 月 27 至 31 日在 International Lisp Conference 2002 上发表的论文，以及与论文相辅相成的一份报告的讲稿。

SXSLT: Manipulation Language for XML \
#link("http://link.springer.de/link/service/series/0558/tocs/t2562.htm") \
#link("https://okmij.org/ftp/papers/SXSLT.ps.gz")[`SXSLT.ps.gz`]（68K） \
#link("https://okmij.org/ftp/papers/SXSLT-talk.pdf")[`SXSLT-talk.pdf`]（331K） \
论文（与 Shriram Krishnamurthi 合著）发表于 LNCS 第 2562 卷，版权归 Springer-Verlag 所有。文件 `SXSLT.ps.gz` 是这篇有版权的论文的本地副本。文件 `SXSLT-talk.pdf` 是在 PADL 2003（第五届声明式语言实用方面国际研讨会）上所作报告的讲稿。论文介绍 SXSLT，并把它与 XSLT 作了比较。我们的经验和用户的评论都表明，SXSLT 表达力强而且易用。我们认为，之所以如此，是因为 SXSLT 为 XML 变换提供了恰当的抽象，而且是高阶的、声明式的、可扩展的。

SXSLT 进阶教程 \
#link("https://okmij.org/ftp/Scheme/sxslt-advanced.scm")[`sxslt-advanced.scm`]（16K） \
这个文件用一个有趣的例子讲解 SXSLT 的常见模式。我们演示了高阶标签、前序与后序变换、SXML 元素的常规与特殊改写、按上下文应用改写规则，以及反射。严格地说，这个文件是 Scheme 源代码，其实却是份教程。全文件 357 行，其中 241 行是注释，另有 24 行干脆是空行。

== 函数式 XML 解析框架

#strong[支持 XML 命名空间与验证的 SAX/DOM 和 SXML 解析器]

框架由一个 DOM/SXML 解析器、一个 SAX 解析器以及一个配套的词法与语法分析过程库组成。包中的各个过程也可以单独使用，从 XML 文档的各个部分读出词法单元，或是对它们作语法分析。框架支持 XML 命名空间、字符实体、内部与外部已解析实体、`xml:space`、属性值规范化、处理指令和 CDATA 节。包中还带有一个做部分验证的#emph[SXML 解析器]：这是一个 DOM 模式的解析器，由一个称为 SSAX 的 SAX 解析器实例化而得。

这个解析框架支持 XML 验证，可以做完全的验证，也可以验证到用户指定的任意程度。框架中的过程本身就能检测出大量违反有效性约束的错误，以及几乎所有违反良构性约束的错误。此外，用户还有机会设置自己的处理器来捕获其余的错误。验证内容所依据的约束由用户指定，用户可以从 DTD、XML Schema 或其他与之竞争的文档类型规范格式中得出这些约束。

SSAX 是个功能齐全、算法上最优的纯函数式解析器，可以充当流处理器。SSAX 是个高效而#emph[易用]的 SAX 解析器。用户提供的各个事件处理器之间不得不共享的、特定于应用的状态，SSAX 把它减到了最少。有了 SSAX，就用不着再为自己的应用维护一个元素栈了，几类常见的错误也就随之消失了。SSAX 是用 Scheme 的一个纯函数式子集写的。因此，事件处理器是引用透明的，程序员写起来、推理起来都要容易些。事件驱动的 XML 解析之所以能有这样一个表达力更强、更可靠而又更易用的应用接口，是因为我们把解析引擎实现成了一个增强的树 fold 组合子。它把深度优先遍历树的控制模式刻画得淋漓尽致。

=== 平台

这个包已在 PLT Scheme（103 版和 200 版）、Bigloo 2.4b、GambitC 3.0、Chicken、Guile、SCM、MIT Scheme 7.5.2、Gauche 和 Petite Chez Scheme 6.0a 上测试过。

=== 版本

当前版本为 5.1，2004 年 9 月 16 日。

=== 参考文献

#link("http://ssax.sourceforge.net")[ssax.sourceforge.net] \
SourceForge 上的 SSAX 与 SXML

SourceForge 上的#link("http://sourceforge.net/cvs/?group_id=30687")[CVS 树] \
CVS 树中有 SSAX/SXML 的完整代码及其所依赖的全部代码、一些文档、验证测试，还有若干#emph[示范应用、基准测试和能拿来就用的例子]。用任何一种 Web 浏览器都可以浏览 CVS 树中的文件。

#link("https://okmij.org/ftp/Scheme/lib/SSAX.scm")[`SSAX.scm`]（122K） \
包的源代码，注释详尽。代码附有一大套自测，既检查行为是否正确，也检查违反约束时能否检测出来。

#link("http://metapaper.net/xml/ssax/") \
SSAX 到各种 Scheme 系统（包括 Bigloo、Guile、Chicken 和 PLT Scheme）的移植的当前版本。承蒙 Kirill Lisovsky 维护这些版本，十分感谢他为此付出的劳动。

#link("https://okmij.org/ftp/Scheme/xml.html#Papers")[论文与报告]

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#xml")[XML 解析框架的 Haskell Iteratee 版本]

#link("http://lists.sourceforge.net/lists/listinfo/ssax-sxml")[SSAX/SXML 邮件列表]

#link("https://okmij.org/ftp/Scheme/SSAX-benchmark-1.html")[比较 SSAX 与 Expat 这两个 XML 解析器的功能与性能]

#link("https://okmij.org/ftp/Scheme/SSAX-v4.txt")[SAX/DOM/SXML parsers with support for XML Namespaces and validation]（纯文本文件） \
2001 年 3 月 15 日（星期四）19:31:16 GMT 贴在 comp.lang.scheme 和 comp.text.xml 新闻组上的一篇文章。

#link("https://okmij.org/ftp/Scheme/SSAX-v1.txt")[A simple XML #emph[lexer] in Scheme]（纯文本文件） \
SSAX 第 1 版的发布公告。1999 年 11 月 28 日（星期日）23:12:50 GMT 贴在 comp.lang.scheme 和 comp.text.xml 新闻组上的一篇文章。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]

== SXML 规范

SXML 是 XML 文档的抽象语法树。SXML 也是 XML 信息集（Infoset）的一种具体表示，形式是 S 表达式。SXML 的树结构很一般，正适合用一个小巧的组合子库来查询和变换 SXML。

SXML 规范的主文件就是用 SXML 自己写的。用适当的样式表，便把这个主文件转换成了一个网页和一个 LaTeX 文件。后者又经处理得到一份 PDF 文档。

=== 版本

当前版本为 3.0，2004 年 3 月 12 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/SXML.scm")[`SXML.scm`]（52K） \
用 SXML 写的主文件。文件的第二部分是一份样式表，供把规范排成 HTML 之用。

#link("https://okmij.org/ftp/Scheme/SXML.html")[`SXML.html`]（51K） \
规范的网页，由上述 SXML 转换而来。

#link("https://okmij.org/ftp/Scheme/SXML-paper.tex")[`SXML-paper.tex`]（40K） \
LaTeX 形式的规范，由上述 SXML 转换而来。

#link("https://okmij.org/ftp/Scheme/SXML-paper.scm")[`SXML-paper.scm`]（16K） \
从 SXML 转到 LaTeX 的转换样式表。

#link("https://okmij.org/ftp/papers/SXML-paper.pdf")[`SXML-paper.pdf`]（71K） \
PDF 格式的规范。

ACM SIGPLAN Notices, v.37(6), pp. 52-58, June 2002.

== SXPath——SXML 查询语言，XPath 的实现

SXPath 是 SXML 的查询语言。SXML 是 XML 信息集（Infoset）的一个实例，形式是 S 表达式。另一方面，SXPath 又是 XPath 的一个实现：有一种把 XPath 改写成 SXPath 的形式化方法。撇开分隔符和括号，简写的 SXPath 表达式看起来与简写的 XPath 表达式一样。W3C 的 XSLT 与 XPointer 两项推荐标准都以 XPath 为基础。

完整形式的 SXPath 记法是一个查询 SXML 的#emph[组合子库]。它由几个原始转换器组成，用少数几个强有力的组合子就能把这些转换器接起来。原始转换器和复合转换器与 XPath 的位置路径密切对应。这就使 SXPath 成了 XPath 的#emph[虚拟机]。

新版的 `SXPath.scm` 有更多、更好的注释，也有更多的转换器和组合子。它支持 XPath 的 `following-sibling::` 和 `preceding-sibling::` 两条轴。`SXPath.scm` 文件中大半的篇幅（第 463 到 1154 行）是内置的测试套件。这些测试确保 XPath 推荐标准里举的例子在 SXPath 中的确行得通。回归测试展示了完整形式的 XPath 表达式、简写的 XPath 表达式以及 SXPath 中相应的记法之间的对应。其中有一个例子是用来说明和检验 `//para[1]` 与 `/descendant::para[1]` 的区别的。XPath 推荐标准第 2.5 节的一条注释解释了这一区别。经过了相当多的练习，我如今只要把那条注释读上两三遍，就能记起这区别是什么了。SXPath 居然也能把这一区别重现出来。

=== 平台

我在 Gambit-C 3.0、SCM 5d2 和 Bigloo 2.4b 上测试过。

=== 版本

当前版本为 3.5，2001 年 1 月 12 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/xml.html#Papers")[论文与报告]

#link("https://okmij.org/ftp/Scheme/lib/SXPath.scm")[`SXPath.scm`]（41K） \
完整的源代码，注释相当详尽，内有大量的验证测试。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]

== SXML 的遍历与变换

SXSLT 是一门实用的 XML 变换语言。它是一门基于灵活的树遍历的#emph[高阶]纯函数式变换语言。SXSLT 实现为一个库，用的是 Scheme 的一个纯函数式子集。这个库的核心是函数 `pre-post-order`，它接受一棵 SXML 树和一份样式表，返回一棵变换过的树。

`pre-post-order:: TREE x BINDINGS -> TREE`

其中

```
type TREE = SXML-NODE | SXML-NODELIST
type BINDINGS = (BINDING ...)
type BINDING = (TRIGGER-SYMB *preorder* . HANDLER)
             | (TRIGGER-SYMB *macro* . HANDLER)
             | (TRIGGER-SYMB NEW-BINDINGS . HANDLER)
             | (TRIGGER-SYMB . HANDLER)
type TRIGGER-SYMB = SXML-NAME | *text* | *default*
type NEW-BINDINGS = BINDINGS
type HANDLER = TRIGGER-SYMB x TREE -> TREE
```

函数 `pre-post-order` 遍历一棵 `TREE`。`TREE` 或者是 `SXML-NODE`，或者是 `SXML-NODELIST`。对每个形如 `(SXML-NAME SXML-NODE...)` 的 `SXML-NODE`，函数在其 `BINDINGS` 中查找与给定的 `SXML-NAME` 关联的项。若找不到，函数就试着找 `*default*` 绑定。后一次尝试也失败便是错误。

找到绑定后，函数 `pre-post-order` 首先检查这个绑定是否指定了前序遍历。若是，就把处理器“应用”于当前结点。否则，函数 `pre-post-order` 先在当前绑定的前头添上 `NEW-BINDINGS`，对当前结点的每个孩子递归调用自身。然后把处理器应用于当前结点的头和变换过的孩子。处理器的结果也应当是一棵 `TREE`，它成为变换后的树的一个 `SXML-NODE`。若当前的 `SXML-NODE` 是个文本串，就查找特殊的 `*text*` 绑定。

出现在 `(TRIGGER-SYMB NEW-BINDINGS . HANDLER)` 中的 `NEW-BINDINGS` 与 `BINDINGS` 同形。`NEW-BINDINGS` 是一份局部样式表。只有在遍历某个特定结点（其名为 `TRIGGER-SYMBOL`）的孩子时，它才生效。`NEW-BINDINGS` 中的绑定优先于“父”样式表中的绑定。

`*macro*` 绑定指定的也是前序遍历。`*macro*` 绑定的处理器应用于当前结点。可是，所得结果并不成为输出树中的结点，还要对它再遍历一遍。这样，`*macro*` 绑定就相当于 Scheme 中的语法绑定。固然可以把 `*macro*` 写成 `*preorder*` 绑定，让它的处理器递归调用 `pre-post-order`，但事实证明，这个模式出现得相当频繁，值得为它专设一种记法。“宏”这个字眼突出了不动点的计算：我们把一个 SXML 结点接连改写成别的结点，直到得到表示目标 HTML、XML 或 LaTeX 文档的文本片段为止。

`SRV:send-reply:: FRAGMENT x FRAGMENT ... -> BOOL`

`FRAGMENT` 是由串、字符、数、thunk、`#f`——以及别的片段——组成的表。这个函数按深度优先的前序遍历 `FRAGMENT` 的树，写出串和字符，执行 thunk，略过 `#f` 和 `'()`。只要写出过什么，函数就返回 `#t`。

`replace-range:: BEG-PRED x END-PRED x FOREST -> FOREST`

函数 `replace-range` 深度优先地遍历 `FOREST`，把一段段结点剪掉或替换掉。这里

```
type FOREST = (NODE ...)
type NODE = Atom | (Name . FOREST) | FOREST
beg-pred:: NODE -> #f | FOREST
end-pred:: NODE -> #f | FOREST
```

要剪掉或替换的结点区间由两个谓词 `beg-pred` 和 `end-pred` 指定。划定区间的两个结点不必有同一个直接父结点，不必在同一层，区间的终止结点甚至可以不存在。过程 `replace-range` 从区间的起始结点起，直到终止结点（不包括它）为止，移去其间的结点。此外还可以用一个结点或一张结点表来替换区间的起始结点。剪去一段结点，是在深度优先遍历森林的过程中做的。一个结点若被剪光了枝条，这个结点也就被移去了。这个过程可以从一片森林里剪去若干段互不相交的结点。

=== 平台

我在 Bigloo 2.4b、Gambit-C 3.0 和 SCM 5d6 上测试过。

=== 版本

当前版本为 1.8，2003 年 3 月 24 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/SXML-tree-trans.scm")[`SXML-tree-trans.scm`]（10K） \
SXML 表达式树变换器

#link("https://okmij.org/ftp/Scheme/tests/vSXML-tree-trans.scm")[`vSXML-tree-trans.scm`]（3K） \
验证代码

#link("https://okmij.org/ftp/Scheme/xml.html#SXML-spec")[SXML 规范] \
SXML 规范主文件中的 HTML 转换样式表很好地例示了 `*preorder*`、局部样式表和 `*macro*` 三种绑定。

#link("https://okmij.org/ftp/Scheme/apply-templates.scm")[`apply-templates.scm`]（11K） \
另一种做 SXML 变换的办法，取意于 XSLT。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]

== HSXML：有类型的 SXML

这封信报告了在 Haskell 中做的几个实验，想要弄清楚，在主流函数式语言中用有类型的 SXML 是否可行，利弊何在。结果表明，现成的 Haskell 就能以#emph[符合 SXML 规范的语法]表示半结构化数据，“标签”集是可扩展的，内容模型的限制则#emph[静态地强制实施]。查询、变换，以及用高级手段排成 HTML 和 XML，也都办得到。用 HSXML 写过许多有相当规模和复杂程度的网页之后，经验表明，有类型的 SXML 在实践中是用得上的。

把类 XML 文档表示成有类型的数据结构，也就是 Haskell 代码，好处是可以静态地拒绝有毛病的文档——既包括用了未声明的标签的文档，也包括元素出现在不当的上下文里的文档。以类似 HTML 的 HSXML 为例，若 `P` 元素里出现了 `H1`，文档就会被判为无效而遭拒绝。任何 HSXML 变换都不可能引入嵌套的 `Hn` 或 `P` 元素，否则代码会因类型错误而编译不过。因此，生成的 XML 或 HTML 文档不光是良构的，还满足某些有效性约束。类型还指导查询、变换与排版，使它们随上下文而异。表达力这样强的类型也是能推断的。事实上，HSXML 文档里连一个类型标注也不必写。过去，在 GHC(i) 里做类型推断和类型检查颇费时间。最新版相当快。静态定型不妨碍扩展。HSXML 库的用户随时可以定义新的“标签”、新的变换规则和新的上下文。

=== 版本

当前版本为 3.1，2014 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/HSXML/Description.txt")[`Description.txt`]（8K） \
HSXML 的 Haskell 库、示例代码与说明

Takahiro Kido (shelarcy): Typed S-expression-based XML \
#link("http://page.freett.com/shelarcy/log/2012/diary_12.html#typed_s_expression_xml") \
详尽而易懂的 HSXML 入门（日文）

#link("https://okmij.org/ftp/Haskell/Typed-SXML.txt")[Typed SXML]（纯文本文件） \
2006 年 12 月 18 日（星期一）18:02:01 -0800（PST）发到 SSAX-SXML 邮件列表上的一封#emph[旧]信。信中描述的是 1.0 版。如今的 HSXML 已经不用方括号了，看起来跟 SXML 几乎一样，参见下面的例子。

用 HSXML 撰写网页的例子 \
#link("https://okmij.org/ftp/continuations/undelimited.hs")[`undelimited.hs`]（35K） \
HSXML 主文件 \
#link("https://okmij.org/ftp/continuations/undelimited.html")[排出的网页]

== 应用、例子与示例代码

== 在 Scheme 中撰写 HTML/XML

与 XML 解析相反的过程是 SXML 的#emph[美化打印]：从抽象的 XML 语法翻译到具体的语法，得到 XML 或 HTML 文档。有了美化打印，就可以用 SXML 的形式撰写和组装 XML 文档了。论简洁和表达力，SXML 都胜过原样的标记语言。表示普通 Scheme 代码的 SXML，可以在任何懂 Scheme 的编辑器里输入。作为数据结构——一张表——的 SXML 也同样可以用字面表达式或准字面表达式构造出来。再者，普通的 Scheme 函数也能产生 SXML，这样写起来或许更简练，手段更高明，也不那么烦琐了，下面的代码就说明了这一点。

美化打印分两趟。第一趟按#emph[后]序遍历一棵 S 表达式树，把它变换成一棵 HTML 片段树。把片段树摊平了，连在一起，就得到了最终的 HTML 文档。当然，犯不着真去摊平树、拼接字符串。我们只消深度优先地遍历片段树，逐一写出片段就行了。这样一来，所有字符和其他数据一经创建，就一直待在最初分配给它们的地方。#emph[从头到尾都不复制数据。]像 `string->number` 这样的函数也隐含在这个过程中。

第二趟是前序遍历片段树，由函数 `SRV:send-reply` 来做。这个函数除了写出遇到的字符数据，还执行 thunk，略过 `'()` 和 `#f`。有了这一条，我们就可以把条件式嵌进表示 HTML 的 S 表达式里，例如：

```scheme
(SXML->HTML
 `(p "par1" "par2" ,(and test (list "par3" "par4"))))
```

视 `test` 的值而定，串 "par3" 和 "par4" 要么都出现在加了标记的段落里，要么都不出现。

下面是个更有意思的例子。它会看情形生成“导航栏”，即分别指向前一张和后一张幻灯片的两个链接。显然，第一页和最后一页都只能有一个导航链接。

```scheme
(define (print-slide n max-count)
  (SXML->HTML
   `((h2 "Slide number:" ,n)     ; 注意，这里直接用 n 本身
     ,(and (positive? n)
           `(a (@ (href "base-url&slide=" ,(- n 1))) "prev"))
     ,(and (< (+ n 1) max-count)
           `(a (@ (href "base-url&slide=" ,(+ n 1))) "next"))
     (p "the text of the slide"))))
```

SXML 容许高阶“标签”，让组装 XML 或 HTML 文档更加方便，正如 LaTeX 提供高阶“宏”来帮助排版一样。LaTeX 的宏最终由 TeX 来展开，SXML 的“标签”则由 Scheme 来求值。SXML 规范就是一个这样组装文档的高级例子。讲解 SXML 的网页 `SXML.html` 其实就是用 SXML 自己写的。

要举个更好的#emph[逻辑]标记的例子，不妨看从 `SXML.scm` 中摘出的下面这段。它定义了 SXML 的 `*TOP*` 元素：

```scheme
(productions
     (production 1
       (nonterm "TOP")
       ((sexp
         (term-lit "*TOP*")
         (ebnf-opt (nonterm "aux-list"))
         (ebnf-* (nonterm "PI"))
         (ebnf-* (nonterm "comment"))
         (nonterm "Element")))))
```

转换为 HTML 后，上面那段就成了

```html
<table border=0 bgcolor="#f5dcb3">
<tr valign=top><td align=right><a name="prod-1">[1]</a>&nbsp;</td>
<td align=right><code>&lt;TOP&gt;</code></td>
<td align=center><code> ::= </code></td>
<td align=left><code><strong>(</strong>
<em>*TOP*</em> &lt;aux-list&gt;?
&lt;PI&gt;* &lt;comment&gt;* &lt;Element&gt;
<strong>)</strong></code> </td>
</tr></table>
```

换作 LaTeX，也好看不到哪里去：

```latex
\begin{tabular}{rrcp{2.8in}}
{[}1{]} & \texttt{<TOP>} &  $::=$ &
    \texttt{\textbf{(} {\itshape *TOP*} <aux-list>?
            <PI>* <comment>* <Element> \textbf{)} } \\
\end{tabular}
\\
```

看来还是 SXML 的形式最明白。它也更好打，尤其是在 Emacs 中配上与为 LAML 设计的键绑定相仿的一套键绑定时。

用 SXML 表达自身的文法还有一个重要的好处：很容易对整个 `SXML.scm` 写一个变换或一条 SXPath 查询，查验出现在某条产生式右边的每个 `nonterm` 是否都恰好在一条产生式的左边出现。这样一来，`SXML.scm` 代码既便于灵活地呈现给人看，也便于作形式推理。

事实上，在做 SXML 变换时，我们正用到了既可把 SXML 当作“代码”又可把它当作“数据”的本领。展开一个标签时，可以换一份样式表，重新扫描 SXML 文档。分层的目录就是这样生成的。不像用 LaTeX 时那样，这里用不着写辅助文件，也用不着再跑一遍文档处理程序。

`SXML->HTML` 的定义见下文。这个函数还处理“较高层的”HTML 标签，比如 `html:begin`。有了这些标签，HTML 代码就更加简洁，表达力也更强了，这一点看本页的 SXML 代码就很清楚。本页是用 SXML 写的。本页之内和站内的链接都是自动生成的。

跟 LAML 比起来，我们的做法有这样一个好处：交互环境里一个与标签有关的函数也不定义。HTML 标签仿佛自有一个“命名空间”。函数 `SXML->HTML` 能处理任意一组标签，#emph[不用]预先定义任何标签或属性，它就能工作。反过来，若想做验证，我们可以在 `SXML->HTML` 里为所有允许的标签引入绑定，把通配符 `*default*` 绑定到一个打印出错消息的过程。可见，我们的做法与 LAML 一样灵活，一样富于表达力。另外，SXML 本身还是个数据结构，所以可以存在文件里。或者，把标准的页眉、页脚等模板存在文件里，等用到时再把它们“拉”进来。这种把标准模板包含进来的工作也可以惰性地做，例如，用一个高层的 `include-and-process` 标签。

=== 平台

这个包已在 Gambit-C 3.0、SCM 5d6、Bigloo 2.4b 和 Petite Chez Scheme 6.0a 上测试过。

=== 版本

当前版本为 1.5，2002 年 8 月 10 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/xml.html#SXML-spec")[SXML 规范] \
用 SXML 撰写 HTML 的一个大例子，用了许多高层标签，还自动生成目录。对 `SXML.scm` 文件求值，就生成了网页 `SXML.html`。

#link("https://okmij.org/ftp/Scheme/xml.scm")[`xml.scm`]（60K） \
本页的 SXML 形式。这是本网页的主文件。

#link("https://okmij.org/ftp/Scheme/lib/SXML-to-HTML.scm")[`SXML-to-HTML.scm`]（5K） \
附有注释的源代码，包括顶层的 HTML 变换器、生成标记的 SXML 结点处理器，以及给“坏”字符加转义的辅助函数。

#link("https://okmij.org/ftp/Scheme/tests/vSXML-to-HTML.scm")[`vSXML-to-HTML.scm`]（6K） \
验证（示例）代码

#link("https://okmij.org/ftp/Scheme/lib/SXML-to-HTML-ext.scm")[`SXML-to-HTML-ext.scm`]（15K） \
这里定义了若干函数和高阶的 SXML“标签”，用来组装本站的 HTML 网页。用 LaTeX 的话说，这个文件类似于 `article.cls`。

#link("https://okmij.org/ftp/Scheme/LaXmL.txt")[LaXmL: SXML as a higher-order markup language]（纯文本文件） \
2001 年 4 月 5 日（星期四）20:15:12 GMT 贴在 comp.text.xml 和 comp.lang.scheme 新闻组上的一篇文章。

#link("https://okmij.org/ftp/Scheme/sxslt-advanced.scm")[`sxslt-advanced.scm`]（16K） \
这个例子带有#emph[极详尽]的注释。它把一份类似 SHTML、各节相互嵌套的 SXML 文档变换成一个网页，递归地给节和小节编号。我们用适当的 HTML 标签（H2、H3、……）把节和小节的标题标出来。这个例子还生成一份分层的目录，放在第一节前面。

#link("https://okmij.org/ftp/Scheme/web.html#search-mslib")[用 Scheme 写“动态服务器页面”] \
一个用这里的 HTML 生成办法来编写动态服务器页面的例子，页面中有复杂的、带状态的表单。

#link("http://www.cs.auc.dk/~normark/laml/")[LAML] \
Kurt Normark, "Programming World Wide Web Pages in Scheme," ACM SIGPLAN Notices, vol. 34, No. 12 - December 1999, pp. 37-46.

#link("https://okmij.org/ftp/Scheme/xml.html#typed-SXML")[用有类型的 HSXML 撰写 HTML]

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/xml.html#SXSLT")[SXML 的遍历与变换]

== 用 SXML 撰写 LaTeX/PDF 数学论文

下面这封信讨论一个相当不平凡的例子，讲怎样用 SXML 写一篇理论计算机科学的论文。信中列举了许多段 SXML 以及相应的 LaTeX 代码。SXML 的用处还不止于把（手写的）数学记法誊录下来。连证明本身也是在 Emacs/SXML 里#emph[做]的，而不是在纸上做的。事实表明，做基于等价的证明时，Emacs 和 SXML 搭配起来是个好帮手。

SXML 到 LaTeX 的排版程序跟 SLaTeX 很不一样。我们操心的不是怎样排印 Scheme 代码。我们想用 Scheme 记法给数学记法找一种好输入、好摆弄的实现。最后排出来的还得是惯用的数学记法：`(lambda (x) (f g))` 排成 `$\lambda x. f g$`，`(compose f g h)` 排成 `$f\,\cdot\,g\,\cdot\,h$`，`(let ((x 1)) body)` 排成 `$\mathrm{let}\,x=1 \mathrm{in} body$`，变换后的 A 归约到变换后的 B，即 `(red* *A *B)`，排成 `$\overline{A} \vartriangleright^{*} \overline{B}$`。

我们还说明了，括号放在哪里是个相当不平凡的问题。信中举了许多例子。要决定某个表达式排出来时是否该加括号，我们得知道表达式的性质，还得知道上下文的性质。表达式外面还可能套了任意多层修饰（下标、上划线等等），这就让问题更复杂了。排版程序实现为 SXML 记法的一个#emph[求值器]，混合使用按名调用和按值调用的规则，显式地传递环境。

=== 版本

当前版本为 2005 年 3 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/sxml-math.txt")[Writing LaTeX/PDF mathematical papers with SXML]（纯文本文件） \
这封信举了许多例子，说明怎样用 SXML 写证明、做证明。信中还讨论了括号的问题。2005 年 4 月 26 日（星期二）16:01:30 -0700 发到 SSAX-SXML 邮件列表上。

Technical Report TR611, Department of Computer Science, Indiana University, 2005 \
#link("http://www.cs.indiana.edu/cgi-bin/techreports/TRNNN.cgi?trnum=TR611")

#link("https://okmij.org/ftp/Scheme/impromptu-shift-tr.scm")[`impromptu-shift-tr.scm`]（61K） \
这份报告的 SXML 主文件 \
文件的第一部分是报告的 SXML 源码。第二部分是排版程序，把 SXML 转成 LaTeX（最后再由此生成 PDF）。

== 用更新游标联合处理两个不可变的 SXML 文档

我们举个例子，说明怎样“并排”遍历两个 SXML 文档，并以纯函数式的方式更新沿途遇到的任意结点。这个例子说明了 zipper——不可变数据结构中的更新游标——的好处。

我们这个不那么平凡的例子，是要找出两个 SXML 文档的相应段落在字符内容上的差异。我们假定，这两个 SXML 文档所含的段落数相同。段落外面可能还套有别的元素，诸如 `div`、章等等，套法在两个文档中可能不一样。比较文档时，我们不理会这类差异。段落中含有文本，其间或许夹杂着 `em` 之类的标记。我们比较两个 SXML 文档中相应段落的文本，给有差异的段落标上记号，返回另外两个相应段落都已这样标好记号的 SXML 文档。我们只比较字符内容，#emph[不管]这些内容是怎么分成串的，外面又套了些什么标记元素。例如，下面两段就算作相同：

```scheme
(p "This" " " "is a " (strong "simple") " example!")
(p "This is a simple " (br) (em "example") "!")
```

我们的例子是“同边缘问题”的一个非平凡的推广。

=== 版本

当前版本为 1.1，2005 年 8 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/streams-diff.txt")[Stream-wise processing (differencing) of two SXML documents]（纯文本文件） \
这封信讲解怎样找出两个 SXML 文档中的差异，并举了例子。2005 年 8 月 23 日（星期二）01:47:49 -0700 发到 SSAX-SXML 邮件列表上。

#link("https://okmij.org/ftp/Scheme/streams-diff.scm")[`streams-diff.scm`]（10K） \
zipper、段落求差函数和各个例子的实现。

#link("https://okmij.org/ftp/Scheme/misc.html#zipper")[Scheme 中的 zipper]

== 文学式 XML/DTD 编程

为某个领域设计 XML 格式，远不止是给一组元素、属性和实体写一份 DTD。文档是格式的重要组成部分。理想的是一份带超链接的文档，讲清背景、动机和设计原则，逐一描述各个标签和属性，让它们相互参照，并就所提出的标记举出有代表性的例子。本文要演示一个工具，它能帮助我们同时设计规范和文档——还让两者保持一致。

一份文学式的设计文档应当能变换成一本版面清爽、容易阅读、带有超链接的用户手册。文学式的设计文档应当好写。可是，用户手册又得足够精确，精确到可以从中自动提取出形式规范。我们要演示，SXML 颇适合做文学式 XML 编程。SXML 与 TeX 相仿，写起来、读起来却要容易得多。“编织”出文档类型规范和给用户手册“排版”这两件事，都由 SXML 变换来做。

=== 版本

当前版本为 1.1，2001 年 4 月 19 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/literate-DTD.txt")[Literate XML/DTD programming]（纯文本文件） \
2001 年 5 月 23 日（星期三）04:26:31 GMT 贴在 comp.text.xml 和 comp.lang.scheme 新闻组上的一篇文章。

#link("http://www.metnet.navy.mil/Metcast/XML/JMGRIB.html")[`JMGRIB.html`] \
#link("http://www.metnet.navy.mil/Metcast/XML/JMGRIB.dtd")[`JMGRIB.dtd`] \
#link("http://www.metnet.navy.mil/Metcast/XML/JMGRIB.scm")[`JMGRIB.scm`] \
JMGRIB：用于格点数据的联合气象海洋（METOC）XML 格式。依次是用户手册、DTD 和主文件，即文学式 DTD。

#link("https://okmij.org/ftp/Scheme/xml.html#XML-authoring")[在 Scheme 中撰写 HTML/XML]

== 用 SXML 作规范化的数据库

以 S 表达式为本的文件，方便之处不光在于撰写网页。也可以拿它们来构造 XML 文档。下面这篇文章举了一个实际的、#emph[不那么平凡]的例子。把 `<tag>data</tag>` 转成 `(tag "data")`，或者反过来，都很直接。SSAX 解析器和 SXML 操作工具很容易就能办到。不过，把#emph[关系]数据源导出为 XML，往往会遇到阻抗不匹配的问题：XML 究其实质是个层次数据库。我们将举一个从 S 表达式生成 XML 的例子，其中用到反规范化、“表连接”和三阶标签。结果发现，S 表达式的格式不但更好懂、更能让人看出门道，而且篇幅只有原来的四分之一。

=== 版本

当前版本为 1.1，2001 年 4 月 17 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/SXML-as-database.txt")[Re: s-expressions as a file format?]（纯文本文件） \
2001 年 8 月 29 日（星期三）19:13:29 -0700 贴在 comp.lang.scheme 新闻组上的一篇文章。

#link("https://okmij.org/ftp/Scheme/xml.html#Papers")[论文 `SXs.pdf`] \
这篇论文的第 5 节极其详尽地描述了这个例子。

#link("http://www.metnet.navy.mil/Metcast/XML/Manifest.scm")[`Manifest.scm`]（取自 www.metnet.navy.mil） \
#link("http://diides.ncr.disa.mil/xmlreg/package_docs/Public/MET/OMF_package/997725059053/Manifest.scm")[`Manifest.scm`]（取自 DISA） \
表示一批 OMF 资源的#emph[规范化] SXML 数据库。文件 `Manifest.scm` 还包含一份样式表，把 SXML 数据库转成 XML，并在此过程中“连接”以 S 表达式表示的表。

#link("http://www.metnet.navy.mil/Metcast/XML/Manifest.xml")[`Manifest.xml`]（取自 www.metnet.navy.mil） \
#link("http://diides.ncr.disa.mil/xmlreg/package_docs/Public/MET/OMF_package/997725059053/Manifest.xml")[`Manifest.xml`]（取自 DISA） \
同一批 OMF 资源的#emph[反规范化] XML 数据库，采用 DISA 的 XML 存储库格式。

#link("http://www.metnet.navy.mil/Metcast/XML/OMF.html")[OMF：气象观测标记格式]

#link("https://okmij.org/ftp/Scheme/xml.html#XML-authoring")[在 Scheme 中撰写 HTML/XML]

== 实用的（上下文有关的）SXML 变换的完整示例

下面的例子由浅入深地演示 SXML 变换。高级的例子展示了与上下文有关的变换：一个 SXML 标签的转换结果取决于该标签的上下文，也就是它的兄弟、父亲或后代。我们还演示了高阶标签、前序和后序变换、SXML 元素的常规与特殊改写。最后，我们举例说明 SXSLT 的反射：一条规则能够查询它自己所在的样式表，还能把那份样式表“修改”一下再应用。

=== 版本

当前版本为 2003 年 12 月 31 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/apply-templates.scm")[`apply-templates.scm`]（11K） \
一个类似 XSLT 的 `apply-templates` 形式的例子。

#link("https://okmij.org/ftp/Scheme/sxml-db-conv.scm")[`sxml-db-conv.scm`]（8K） \
用高阶变换器做与上下文有关的变换。这个例子还说明了 SXML 怎样处理 XML 命名空间，以及怎样在把 SXML 美化打印为 XML 时顾及命名空间。

#link("https://okmij.org/ftp/Scheme/pull-punct-sxml.scm")[`pull-punct-sxml.scm`]（9K） \
对 SXML 文档作与上下文有关的递归变换，以及类似广度优先的遍历。

#link("https://okmij.org/ftp/Scheme/sxslt-advanced.scm")[`sxslt-advanced.scm`]（16K） \
一个带有#emph[极详尽]的注释的 SXSLT 例子。这个例子把一份类似 SHTML、各节相互嵌套的 SXML 文档变换成一个网页，递归地给节和小节编号。我们用适当的 HTML 标签（H2、H3、……）把节和小节的标题标出来。这个例子还生成一份分层的目录，放在第一节前面。

#link("https://okmij.org/ftp/Scheme/sxml-nesting-depth-label.scm")[`sxml-nesting-depth-label.scm`]（5K） \
按嵌套深度给 SXML 文档中相互嵌套的各节作标号。这又是一个遍历 SXML 文档的例子，所用的样式表随结点而异。

#link("https://okmij.org/ftp/Scheme/sxml-to-sxml.scm")[`sxml-to-sxml.scm`]（9K） \
把 SXML 变换成 SXML：SXML 变换的复合。代码引入并测试了一个版本的 `pre-post-order`，它把一份 SXML 文档变换成一份#emph[严格符合规范]的 SXML 文档。也就是说，`pre-post-order` 变换的结果可以用 SXPath 来查询，或者再用 SXSLT 来变换。

#link("http://ssax.cvs.sourceforge.net/ssax/SSAX/examples/")[SSAX/SXML 示例] \
各个例子所在的目录，其中还包括运行它们的 Makefile。

== 流式（SAX）解析与 DOM 解析的完整示例

下面的例子演示怎样用 SSAX 库边解析边处理，做流式（SAX）XML 解析。我们也举例说明 DOM 解析，以及怎样处理用到许多命名空间的文档。各个例子都是完整的、拿来就能运行的代码。

=== 版本

当前版本为 2007 年 1 月 6 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/remove-markup.scm")[`remove-markup.scm`]（2K） \
给定一份 XML 文档，去掉全部标记。换句话说，不构造文档的 DOM 树，就算出这棵树的串值。

#link("https://okmij.org/ftp/Scheme/outline.scm")[`outline.scm`]（2K） \
略去字符数据，美化打印 XML 文档的结构。这又是一个在解析 XML 文档的同时就对它做变换的例子。这个例子对应于 Expat 发行包中的 `outline.c`。

#link("https://okmij.org/ftp/Scheme/run-sxml.scm")[`run-sxml.scm`]（不到 1K） \
把 XML 解析成 SXML 的完整示例：用 SSAX 做 DOM 解析。

#link("https://okmij.org/ftp/Scheme/daml-parse-unparse.scm")[`daml-parse-unparse.scm`]（17K） \
对一份用到许多命名空间的 XML 文档做解析和反解析（然后再解析）：DAML/RDF。这个例子说明，解析器和美化打印器维持着不变式 `PARSE . UNPARSE . PARSE == PARSE`。

#link("https://okmij.org/ftp/Scheme/ssax-extraction.scm")[`ssax-extraction.scm`]（7K） \
用 SSAX 解析一份#emph[大型] XML 文档，只记下“感兴趣的”部分，也就是（为数不多的）一部分元素中 CDATA 节的内容。正因为文档大，才尤其不能把它整个读进内存，也不能把不相干的数据留下来。

#link("http://ssax.cvs.sourceforge.net/ssax/SSAX/examples/")[SSAX/SXML 示例] \
各个例子所在的目录，其中还包括运行它们的 Makefile。

#link("https://okmij.org/ftp/Scheme/xml.html#parent-ptr")[论 SXML 树中的父指针]

== 宽松地解析或许不合法的 HTML

SSAX 不光是个 XML 解析器，还是个库，内有各式各样的词法和语法分析器。有时候，我们得宽松地解析（说成“做词法分析”更恰当）HTML 文档或片段，里面或许有配不上的标签、没闭合的标签，或者别的毛病。这时，这个库就派上用场了。正因为浏览器如此宽大，互联网上许多网页的编码都不合规矩。举例来说，FrontPage 编辑器就因为会造出 `<b><i>text</b></i>` 这样的非法序列而出了名。

连标签不配对的 HTML 我们也接受，所以在这个例子里，我们根本不去尝试恢复文档的结构。遇到什么标签就如实记下什么标签，哪个配哪个，留给用户自己去理清。例如，下面这份没写好的示例文档，里头有注释、已解析实体和各种各样的属性：

```html
<html><head><title> </title> <title> whatever </title></head>
  <body> <a href="url">link</a> <p align=center> <ul compact
  style='aa'>
  <p> BLah <!-- comment
<comment> --> <i> italic <b> bold <tt> end </i> still  &lt; bold </b>
  </body>
  <P> But not done yet...
```

解析出来是这样一串词法单元：

```scheme
(#(START html ()) #(START head ()) #(START title ())
  " " #(END title) " " #(START title ()) " whatever " #(END title)
  #(END head) "\n  "
  #(START body ()) " " #(START a ((href . "url"))) "link" #(END a) " "
  #(START p ((align . "center"))) " "
  #(START ul ((compact . "compact") (style . "aa")))
  "\n  " #(START p ()) " BLah  " #(START i ()) " italic "
  #(START b ()) " bold " #(START tt ()) " end " #(END i)
  " still  < bold " #(END b) "\n  " #(END body)
 "\n  " #(START P ()) " But not done yet...")
```

解析器处理了 `&lt;` 等已解析实体引用，原封不动地保留了全部空白，包括换行。显然，HTML 属性的三种可能的写法，解析器全都支持：`<tag name="value">`、`<tag name=value>` 和 `<tag name>`。也容许用单引号。注释一声不响地略过了。

这个例子说明，SSAX 库还可以用来做 XML 解析以外的事情。

=== 版本

当前版本为 1.1，2001 年 11 月 3 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/html-parser.scm")[`html-parser.scm`]（8K） \
解析器的源代码，以及运行上述例子的测试的源代码。

#link("http://ssax.cvs.sourceforge.net/ssax/SSAX/examples/")[SSAX 示例] \
SSAX 示例所在的目录，内有 HTML 解析器，也有运行各个例子的 Makefile。

HtmlPrag: a permissive HTML parser that emits SXML, by Neil W. Van Dyke \
#link("http://www.neilvandyke.org/htmlprag/")

== XML 的拉取式解析与 SSAX

SSAX 解析器可以看作一个类似于 `for-each` 的枚举器。这里的汇集就是 XML 文档本身（说得更确切些，是相应的输入端口）。的确，顺序地读一份 XML 文档，等价于深度优先地遍历相应的 XML 信息集树。General ways to traverse collections 一文已经演示过，每一个 `for-each` 枚举器都可以里外翻个个儿。得到的是一张惰性表，一个按需产生值的生产者，Icon、Python 和 Ruby 等语言称之为生成器。用反转了的 SSAX，用户就不再由解析器推着走了——反过来，用户从反转了的 SSAX 流中#emph[拉取]标记和字符数据。这样一来，便可以机械地把 SSAX 变换成一个拉取式 XML 解析器。

应当指出，设计 SSAX 解析工具包的许多部分时，原本就考虑到了拉取模型。宽松的 HTML 解析器中的函数 `lex-html` 就举例说明了用 SSAX 怎样拉取。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/enumerators-callcc.html")[General ways to traverse collections]

#link("http://www.xmlpull.org/") \
XML Pull: Common API for XML Pull Parsing

#link("https://okmij.org/ftp/Scheme/xml.html#HTML-parser")[宽松地解析或许不合法的 HTML]

#link("https://okmij.org/ftp/continuations/differentiating-parsers.html")[Differentiating Parsers]（已收入本文集的《对语法分析器求导》）

== 论 SXML 树中的父指针

本文讨论和比较了确定一个 SXML 结点的父结点的五种不同方法。要构造性地证明 SXML 是 XML 信息集的一个完整模型、SXPath 是 XPath 推荐标准的一个完整实现，证明存在这样的方法是至关重要的一步。确定父子关系的五种技术中，有四种不需要变更，可以在纯的、严格的函数式语言中实现。五种技术中有三种借助附在 SXML 结点上的标注。标注的性质，以及加上标注和使用标注的时间复杂度，因所用的技术而异。

源代码还给出了几个按 SAX 风格解析 XML 的高级例子：定制的解析器#emph[一边]读文档，#emph[一边]维护结点字典和指向父结点的链接。

=== 版本

当前版本为 1.1，2003 年 2 月 12 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/parent-pointers.txt")[文章本身]（纯文本文件）

#link("https://okmij.org/ftp/Scheme/parent-pointers.scm")[`parent-pointers.scm`]（23K） \
四种技术的完整源代码。

#link("http://sourceforge.net/mailarchive/forum.php?forum=ssax-sxml")[讨论区] \
Dmitry Lizorkin 于 2003 年 2 月 22 日和 27 日贴出的评论特别有意思。他提出了一种办法，在对 (S)XPath 表达式求值时把父指针考虑在内。

== 在 SSAX 解析时做有限的 XML 文档类型验证与数据类型转换

XML Schema 引入了若干种原子的 XML 数据类型和相应的验证规则。同样，SXML 也容许在 SXML 元素和属性的“字符”内容中使用布尔值、数值和其他 Scheme 值#footnote[只要既不是对也不是符号，什么 Scheme 值都可以用在 SXML 元素或属性的“字符”内容中。如果需要在“字符”内容中插入对或符号，就应当用向量或过程把它包起来。]。我们可以边解析文档，边验证源 XML 文档中的字符数据，并把它们反序列化成相应的数值等 Scheme 值。这里的示例代码给出的就是这样一个做数据类型转换和验证的例子。这段代码还演示了元素内容的验证：检查子元素的序列是否与用户指定的模板相配。

为使代码简单明了，我们有意限制了这个例子中验证的范围。可以扩充这段代码，让它处理更复杂的验证规则。

=== 版本

当前版本为 1.1，2003 年 8 月 22 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/validate-doctype-simple.scm")[`validate-doctype-simple.scm`]（12K） \
这份源代码把 SSAX 解析框架实例化，边解析边做文档类型验证和数据类型转换。文件末尾的测试演示了数据类型的转换，以及怎样从原子和结构两个层次上检测出无效的 XML 片段。

== 杂篇

== `CDATA`、`#PCDATA` 与 `ANY`

一篇短文，解释 `CDATA`、`#PCDATA` 与 `ANY` 之间的区别——还有混合内容与#emph[任意]内容的区别。

=== 版本

当前版本为 1.1，2001 年 1 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/PCDATA.txt")[Re: XEXPR needs Schemers' help]（纯文本文件） \
2001 年 1 月 5 日（星期五）22:20:06 GMT 贴在 comp.lang.scheme 新闻组上的一篇文章。

== SOAP 1.2 与 SXML

SOAP 1.2 于 2003 年 6 月 24 日成为 W3C 推荐标准。SOAP 1.2 从前叫作 XML 协议，和 SOAP 1.1、XML-RPC 颇不相同。特别是，SOAP 1.2 容许 SXML（S 表达式）消息系统声称自己符合 SOAP 1.2。的确，SOAP 并#emph[不]要求用 XML！推荐标准是这么说的：

#quote(block: true)[
  SOAP 消息被规定为一个 XML 信息集 \[XML InfoSet\]。虽说本文档中所有的 SOAP 消息示例都是用 XML 1.0 的语法给出的，在结点间传递 SOAP 消息时也可以（MAY）用别的表示（见第 4 节“SOAP 协议绑定框架”）。

  ……

  绑定框架并不要求每种绑定一律用 XML 1.0 的序列化来作 XML 信息集“在线路上”的表示。在适当的场合，可以用压缩过的、加密的、分段的表示，等等。
]

换句话说，万维网联盟特意把选择适当的 XML 信息集传输表示这件事留给了应用。S 表达式是 XML 信息集的一种实现。因此，用 SXML 来序列化 SOAP 消息，是明文准许的。其实，把 S 表达式称作 XML 信息集的一种“压缩表示”，也很说得过去。

=== 版本

当前版本为 1.1，2003 年 5 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/soap-sxml.txt")[SOAP 1.2]（纯文本文件） \
这封信进一步讨论了用 SXML 处理 SOAP 的问题。2003 年 5 月 26 日（星期一）12:53:24 -0700 发到 SSAX-SXML 邮件列表上。

== 对 SXML 求值：Scheme 中的 XSL 变换

试写一个过程 `xml`，使表达式

```scheme
(xml '((url "mypage.html" (name "FirstName LastName's page"))
       (p "my paragraph")))
```

求值得到串

```html
<a href="mypage.html"><name>FirstName LastName's page</name></a>
<p>my paragraph</p>
```

而

```scheme
(define myname '(name "FirstName LastName"))
(xml `( ((p "par1") (p "par2")) (p "This is " ,myname " page") ))
```

求值得到

```html
<p>par1</p><p>par2</p><p>This is <name>FirstName LastName</name> page</p>
```

=== 版本

当前版本为 1.2，2000 年 6 月 7 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/eval-Scheme-to-XML.txt")[Evaluating Scheme to XML/HTML \[Was: eval to invoke a local function?\]]（纯文本文件） \
2000 年 7 月 27 日（星期四）01:41:52 GMT 贴在 comp.lang.scheme 新闻组上的一篇文章，内有上述 `xml` 函数的源代码，还讨论了几种推广。

#link("https://okmij.org/ftp/Scheme/xml.html#SXSLT")[SXML 的遍历与变换]

== XEXPR、SXML 与“可执行的”XML 代码

这两篇文章缘起于 W3C 的一份技术札记。札记介绍了 XEXPR——一门采用 XML 记法的程序设计（脚本）语言。第二篇文章作了详细的批评。要是我们还是想要一门采用 XML 记法的程序设计语言，怎么办呢？这两篇文章考虑了设计这种语言的两条路。一条是把 XML 文档表示成抽象语法树，再赋予它一种可执行的语义，也就是一套归约规则。另一条是从一门现有的程序设计语言出发，引入一套规则，把它的抽象语法树美化打印成 XML 格式。

要是这门程序设计语言是 Scheme，两条路都格外好走。Scheme 的具体语法也基本上就是它的抽象语法。另一方面，SXML——XML 的一种抽象语法——有一种表示，（按照 R5RS 的语法定义）既能解析成 Scheme 的“数据”，又能解析成 Scheme 的“表达式”。在 SXML 里，Scheme 和 XML 的抽象语法合而为一了。

下面两篇文章对这两种办法各举了例子。特别是，第二篇文章表明，SXML 美化打印器足够一般，足以让我们为 Scheme 定义一种明白无歧义的 XML 语法。这可不是件平凡的事，看看下面的 Scheme 表达式或许就知道了：

```scheme
(begin (append a (x y) '(b) '(c "d" 1 (f g) '(h i) `g () '() (()) j)))
```

它在很大程度上依赖于上下文。看上去像是应用的东西，前头若有个引号，实际上就可能是另外一回事。引号里面的引号又失去了它的特殊含义。XML 语法理当能刻画这些微妙之处——文章中也演示了，它的确能。

要看看怎样给 Scheme 配上一种 XML 记法，或者给 XML 配上一种求值语义，不妨考虑这个表达式：

```scheme
(string-join '("foo" "bar" "baz") ":")
```

第一篇文章里的代码把这个表达式美化打印成

```html
<string-join>
  <list> <str>foo</str><str>bar</str><str>baz</str> </list>
  <str>:</str>
</string-join>
```

反过来，我们从这个 XML 串出发，把它交给一个 SSAX 解析器。马上就能看出，输出

```scheme
(string-join (list (str "foo") (str "bar") (str "baz")) (str ":"))
```

可以赋予一种定义明确的求值语义——Scheme 的语义。这确实是个货真价实的 Scheme 表达式，完全可以把它当作 Scheme 表达式来求值。只要把 `str` 定义成恒等函数，结果就会与原表达式的结果相同。

对这个例子，第二篇文章讨论了另一种更一般的 XML 记法：

```html
<apply>
  <var>string-join</var>
     <list> <str>foo</str><str>bar</str><str>baz</str> </list>
     <str>:</str>
</apply>
```

就 SXML 的美化打印和解析而言，这种表示保持着一个更强的不变式。

第一篇文章指出，处在 SXML 美化打印核心地位的函数 `post-order`，也能直接对 Scheme 表达式求值。其实，这个函数#emph[就是] `eval` 的一种实现——或者反过来说，`eval` 就是对 Scheme 表达式树作后序遍历。

=== 版本

当前版本为 1.1，2001 年 1 月 17 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/XML-as-Scheme-1.txt")[XML as Scheme, or Scheme as XML]（纯文本文件） \
第一篇文章，2001 年 1 月 6 日（星期六）02:45:03 GMT 贴在 comp.lang.scheme 和 comp.text.xml 新闻组上。

#link("https://okmij.org/ftp/Scheme/XML-as-Scheme-2.txt")[XML as Scheme, Scheme as XML; XEXPR considered invalid]（纯文本文件） \
第二篇文章，2001 年 1 月 17 日（星期三）06:58:14 GMT 贴在 comp.lang.scheme 和 comp.text.xml 新闻组上。

#link("http://www.w3.org/TR/2000/NOTE-xexpr-20001121")[XEXPR - A Scripting Language for XML]. Gavin Thomas Nicol, Ed. W3C Note 21 November 2000.

#link("http://www.cs.bell-labs.com/who/wadler/papers/next700/next700.pdf")[The Next 700 Markup Languages] by Philip Wadler. \
Invited Talk, Second Conference on Domain Specific Languages (DSL'99), Austin, Texas, October 1999. \
这篇报告讲了不少事情，其中举了一个有意思的例子：一门采用 XML 语法的函数式程序设计语言。

#link("http://groups.google.com/groups?as_q=XEXPR&as_ugroup=comp.lang.scheme&as_drrb=b&as_mind=1&as_minm=1&as_miny=2001&as_maxd=19&as_maxm=1&as_maxy=2001")[关于 XEXPR 和 Scheme 的讨论串]

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/xml.html#XML-authoring")[SXML 表达式树变换器]

#note[原网页由 `SXML->HTML` 从 SXML 转换而来。]
