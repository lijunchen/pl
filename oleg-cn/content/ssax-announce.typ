#import "../common.typ": *

= SSAX：从 XML 词法分析器到支持命名空间的解析器 <oleg-ssax-announce>

#note[原文：#link("https://okmij.org/ftp/Scheme/SSAX-v1.txt")[A simple XML \_lexer\_ in Scheme]、#link("https://okmij.org/ftp/Scheme/SSAX-v4.txt")[SAX/DOM/SXML parsers with support for XML Namespaces and validation] 与 #link("https://okmij.org/ftp/Scheme/PCDATA.txt")[Re: XEXPR needs Schemers' help]。前两篇分别于 1999 年 11 月 28 日和 2001 年 3 月 15 日发布在新闻组 comp.lang.scheme 和 comp.text.xml 上，后一篇于 2001 年 1 月 5 日发布在 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[Functional XML parsing framework SAX/DOM and SXML parsers with support for XML Namespaces and validation]（已收入本文集的《XML 与 Scheme》）。]

== 一个简单的 XML 词法分析器

现在宣布一个用 Scheme 写的小型 XML #emph[词法分析器]。它把 XML 文档分解成词法“单位”：字符数据和标记。软件包为 XML 推荐标准中定义的各种产生式实现了一组中低层解析器。因此，这个词法分析器既不是 SAX（Simple API for XML）解析器，也不是文档对象模型（DOM）解析器。它是一个框架，是一套“乐高积木”，可以用来搭建 SAX 或 DOM 解析器，也可以用来为特定的文档类型搭建专门的轻量解析器。本文就顺便展示了这种专用解析器的一个片段，它针对的是气象观测格式（OMF XML）文档。

目前这个 XML 词法分析器既有 SAX 的“顺序”感，又有 DOM 的“函数式风格”。像 SAX 解析器一样，词法分析器只扫描文档一遍，并允许增量处理。按次序处理文档元素的应用程序，可以运行得尽可能高效。#emph[不同于] SAX 解析器的是，XML 词法分析器并不要求应用程序注册有状态的回调函数，再把控制权交给解析器，而是由应用程序来驱动词法分析器：应用程序调用词法分析器的函数，取得当前的词法元素或语法元素。除了输入端口之外，这些函数不维护也不变更任何状态。因此，词法分析器允许以纯函数式的风格来解析 XML，而输入端口就是单子（或者说是线性的、只读一次的参数）。

XML 词法分析器是一组函数，可以划分为几个层次。低层的扫描器处理名字（Name）、标记词法单元、CDATA 段、字符引用、`Attributes*`、`ExternalID` 等 XML 产生式。高层的函数 `SSAX:read-root-element`、`SSAX:read-content-norm-ws` 和 `SSAX:read-ANY-body-norm-ws` 解析更一般的产生式，它们描述文档的序言、元素及其内容。这些函数展开字符引用，并规范化空白。

位于层次结构最底部的，是词法单元的基本解析器：`next-token`、`next-token-of`、`skip-while`、`skip-until` 和 `find-string-from-port?`。它们构成输入解析库。这些通用的词法分析器可以帮助解析任何种类的输入流。这个库是本着极简主义精神构建的。我力图提炼出最常用的词法扫描函数中最有力的那些，同时使它们的数目尽可能少，这样我就能全部记住。XML 词法分析器看来证明了，这个库足够胜任。

解析 XML 比看上去稍微复杂一些。例如，来看“属性”（Attribute）产生式：

```
[41] Attribute ::= Name Eq AttValue
[10] AttValue ::=  '"' ([^<&"] | Reference)* '"'
                 | "'" ([^<&'] | Reference)* "'"
[25] Eq ::= S? '=' S?
```

（方括号中的数字指 XML 推荐标准中的产生式，见 #link("http://www.w3.org/TR/1998/REC-xml-19980210.html")。）这个文法看来很规则，照着做也很容易。可是，还必须牢记 XML 推荐标准中用普通英语表述的“规范化规则”：

#quote(block: true)[
在把属性的值传给应用程序或检查其有效性之前，XML 处理器必须按如下方式对它作规范化：

- 处理字符引用的办法是，把所引用的字符附加到属性值；
- 处理实体引用的办法是，递归地处理实体的替换文本［假定命名实体 amp、lt、gt、quot、apos 已预先声明］；
- 处理空白字符（\#x20、\#xD、\#xA、\#x9）的办法是，把 \#x20 附加到规范化的值，除非……［略］。
]

突然之间，读取属性值就变成了递归的工作，需要处理外部实体或内部实体（它们又可以引用其他的外部实体、内部实体或字符实体）。

解析库和 XML 词法分析器都不使用正则表达式。这是有意为之。首先，Olin Shivers 出色的正则表达式软件包还没有成为定稿的 SRFI（更不用说得到普遍支持了）。另一个原因是效率。诚然，用正则表达式（特别是 Perl 风格的）来解析 XML 文档，看似容易，我自己也这样做过。麻烦在于，这些表达式比它们的名字所提示的更有力；例如，它们可能涉及回溯。因此，不能把 Perl 风格的正则表达式#emph[直接]应用于严格顺序的输入流，而必须先把流读入缓冲区。于是，就必须对元素的最大尺寸作出假设（以便恰当地设置输入缓冲区的低水位线），或者准备应付溢出。目前这个 XML 词法分析器和输入解析库是专门设计的，它们严格按顺序读取输入端口，没有任何回溯。开发 XML 词法分析器，使我对 XML 和 XML 委员会钦佩之至：他们设计的语言，只需向前看一个字符就能轻松解析。单是有了这份钦佩和领悟，所有的辛苦就都值得了。

=== 参考资料

#link("https://okmij.org/ftp/Scheme/SSAX.scm") \
代码内置了回归测试，旨在验证所有的主要函数。我还没有解析 DTD，因为我处理的文档，按其构造方式就是有效的（只要它们是良构的，也就是说，只要生成器成功结束）。

解析库 \
#link("https://okmij.org/ftp/Scheme/parsing.html")（已收入本文集的《理清输入流》）

我用这个词法分析器来解析 OMF 文档，把信息存回数据库（从而把 Metcast 服务器的工作倒过来做）： \
#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/OMF.html")

下面是该应用程序的一个顶层函数，看来相当通用。

```scheme
(call-with-input-file omf-file-name
  (lambda (port)
    (let ((root-element (SSAX:read-root-element 'OMF port)))
      (let loop ((counter 0)
                 (token (SSAX:read-content-norm-ws port)))
           (cond
            ((not (xml-token? token))
             (esc-file "Error: OMF-PARSE expected a START or END tag,"
                       "rather than '" token "'\n"))
            ((eq? 'START (xml-token-kind token))
             (cond
              ((assq (xml-token-head token)
                     OMF-PARSE:OMF-ITEM-handlers) =>
                     (lambda (handler-assoc)
                       ((cdr handler-assoc) token port)
                       (loop (++ counter)
                             (SSAX:read-content-norm-ws port))))
              (else
               (esc-file "Error: Unrecognized element: " token
                         "\nin the content of the root element"))))
            (else
             (SSAX:assert-token token 'END
                                (xml-token-head root-element))
             (cerr "\nProcessed elements: " counter nl)))))))
```

== 第 4 版：支持 XML 命名空间和有效性验证

现在宣布 SSAX 第 4 版。这是一个从低层到高层的词法分析和解析过程的软件包，把这些过程组合起来，可以得到 SAX 解析器、DOM 解析器、验证解析器，或者针对特定文档类型的解析器。

这一版的显著特点是：#emph[完全]支持 XML 命名空间；支持 `xml:space`；支持字符实体，以及外部和内部的已解析实体，并能检测违反非递归约束的情形；支持元素内容和属性内容的验证。先前的版本已经能处理属性值规范化、处理指令和 CDATA 段。解析器自身能检测出很多有效性错误和几乎所有的良构性错误；用户则有机会设置自己的处理器，捕获其余的错误。内容是按用户指定的约束来验证的，用户可以从 DTD、XML 模式或其他与之竞争的文档类型规范格式中导出这些约束。SSAX 的低层和中层过程可以帮助解析这些文档类型格式。

软件包中的过程可以单独使用，对 XML 文档的各个部分作词法分析或解析。这个软件包旨在成为一个框架，一套“乐高积木”，用来搭建遵循 DOM、SAX 或其他规则，并在任意程度上执行验证的解析器。

作为搭建这种解析器的一个例子，软件包包含一个半验证的 SXML 解析器。它把 XML 转换成 SXML，后者是用 S 表达式表示的 XML 信息集的实例，是 XML 文档的抽象语法树。如下面所引的网页所说明的，SXML 可以（以 XPath 的风格）查询、变换和求值。

这个框架以纯函数式的风格来解析 XML：把 XML 文本文档看作一棵铺展开来的树，解析就是对它作折叠。输入端口作为线性的、只读一次的参数来处理。框架的代码完全不使用赋值。

平台：SSAX 在 Gambit-C 3.0 上编写和测试，也能在 SCM 5d3 上运行。Kirill Lisovsky（#link("http://pair.com/lisovsky/")）热心地告诉我，他已把 SSAX 移植到 Bigloo、Guile、Chicken 和 PLT Scheme。

许可类型：公有领域。

有一种神话，说解析 XML 很容易。Dr. Dobb's Journal 2000 年 1 月号上的文章“Parsing XML”，就把容易解析当作所谓的事实来陈述。文章的作者想必忽略了一点：XML 不只是 XML 推荐标准中列出的文法。还有属性规范化规则，有良构性约束，更不用说有效性约束了。XML 命名空间又增添了一层复杂性。属性值规范化规则（XML 推荐标准第 3.3.3 节）就是一个例子。要得到属性的值，仅仅读取两个单引号或双引号之间的文本是绝对不够的。解析器应当把 TAB、CR、LF 字符和 CRLF 字符组合都替换为单个空格。解析器应当展开字符引用，如 `&#10;`。解析器应当展开内部实体引用，如 `&lt;`。内部实体展开得到的文本也应当规范化。解析器应当检查替换文本中不含字面的字符 `<`。对于替换文本中可能出现的引号，解析器应当把它们当作没有特殊含义的普通字符。替换文本可以含有对其他字符实体和内部实体的引用，这些引用也必须依次展开和规范化。此外，解析器还必须牢记非递归约束：“已解析实体不得含有对自身的递归引用，无论是直接的还是间接的。”即使是#emph[不作]有效性验证的 XML 解析器，也#emph[必须]遵守所有这些规则。

再举一个例子。下面三个文档中，一个没有问题，另一个良构但无效，还有一个连良构都不是。三个文档的根元素完全相同。

```xml
<!DOCTYPE DIV [
   <!ELEMENT DIV EMPTY>
   <!ATTLIST DIV
      B CDATA #IMPLIED
      xmlns CDATA "URI1"
      A:B CDATA #IMPLIED
      C:B CDATA "xx"
      xmlns:C CDATA "URI1">
]>
<DIV A:B='A' B='B' xmlns:A='URI1' xmlns='URI1' />

<!DOCTYPE DIV [
   <!ELEMENT DIV EMPTY>
   <!ATTLIST DIV
      B CDATA #IMPLIED
      xmlns:A CDATA #FIXED "URI2"
      A:B CDATA #IMPLIED
      C:B CDATA "xx"
      xmlns:C CDATA "URI2">
]>
<DIV A:B='A' B='B' xmlns:A='URI1' xmlns='URI1' />

<!DOCTYPE DIV [
   <!ELEMENT DIV EMPTY>
   <!ATTLIST DIV
      B CDATA #IMPLIED
      xmlns:A CDATA "URI2"
      A:B CDATA #IMPLIED
      C:B CDATA "xx"
      xmlns:C CDATA "URI2">
]>
<DIV A:B='A' B='B' xmlns:A='URI1' xmlns='URI1' />
```

哪个是哪个，留给读者作为练习。SSAX 解析器能够分辨。其实，这些例子就取自它的自测代码。

=== 例子

下面的例子摘自 SSAX 内置的自测代码，给出解析器的输入和输出：

```
输入：" <BR/>"
输出：(BR)

输入："<BR></BR>"
输出：(BR)

输入："   <A HREF='URL' xml:space='preserve'>  link
<I xml:space='default'>itlink </I> &amp;amp;</A>"

输出：(A (@ (XML:space "preserve") (HREF "URL"))
   "  link " (I (@ (XML:space "default")) "itlink") " &amp;")

输入：" <P><?pi1  p1 content ?>?<?pi2 pi2? content? ??></P>"
输出： (P (*PI* pi1 "p1 content ") "?"
        (*PI* pi2 "pi2? content? ?"))

输入：" <P><![CDATA[<BR>\n<![CDATA[<BR>]]&gt;]]></P>"
输出：(P "<BR>\n<![CDATA[<BR>]]>")
```

取自 XML 命名空间推荐标准的一个例子，没有用户定义的前缀：

```
"<x xmlns:edi='http://ecommerce.org/schema'>
<!-- the 'taxClass' attribute's  ns http://ecommerce.org/schema -->
<lineItem edi:taxClass='exempt'>Baby food</lineItem>
</x>"
输出：
(*TOP*
  (x (lineItem
    (@ (http://ecommerce.org/schema:taxClass "exempt"))
  "Baby food"))))
```

取自 XML 命名空间推荐标准的另一个例子，带有用户定义的命名空间前缀：

```
"<!-- 1 --> <RESERVATION xmlns:HTML='http://www.w3.org/TR/REC-html40'>
 <!-- 2 --> <NAME HTML:CLASS=\"largeSansSerif\">Layman, A</NAME>
 <!-- 3 --> <SEAT CLASS='Y' HTML:CLASS=\"largeMonotype\">33B</SEAT>
 <!-- 4 --> <HTML:A HREF='/cgi-bin/ResStatus'>Check Status</HTML:A>
 <!-- 5 --> <DEPARTURE>1997-05-24T07:55:00+1</DEPARTURE></RESERVATION>"
输出：
(*TOP* (*NAMESPACES* (HTML "http://www.w3.org/TR/REC-html40"))
  (RESERVATION
     (NAME (@ (HTML:CLASS "largeSansSerif")) "Layman, A")
     (SEAT (@ (HTML:CLASS "largeMonotype") (CLASS "Y")) "33B")
     (HTML:A (@ (HREF "/cgi-bin/ResStatus")) "Check Status")
     (DEPARTURE "1997-05-24T07:55:00+1"))))
```

SSAX 的源代码中有更多的例子，包括取自 XML 信息集的一段 RDF（有三个命名空间），以及取自 Daemon News Mall 的 RSS 的 RDF。所有这些例子都是自测套件的一部分。

=== 参考资料

#link("https://okmij.org/ftp/Scheme/SSAX.scm") \
代码附带大量自测，不仅核实行为正确，而且核实能检测出违反约束的情形。

#link("https://okmij.org/ftp/Scheme/SXML.html")（已收入本文集的《SXML 规范》） \
SXML 的定义：以 S 表达式表示的 XML 信息集的实例，XML 文档的抽象语法树。

#link("https://okmij.org/ftp/Scheme/xml.html")（已收入本文集的《XML 与 Scheme》） \
SXPath（SXML 查询）以及 SXML 的变换和求值。

#link("http://pair.com/lisovsky/download/ssax/") \
SSAX 移植到 Bigloo、Guile、Chicken 和 PLT Scheme 的当前版本。

== CDATA 与 \#PCDATA

#quote(block: true)[
——（免得有人在这里学 XML/SGML）我想你指的是 \#CDATA，而不是 \#PCDATA。

——其实我指的就是 \#PCDATA，因为其中会嵌有 XML 标签，它们必须符合 XML 语法。
]

写 `CDATA`，是定义#emph[属性]的类型：字符串类型（XML 推荐标准，产生式［55］）。`CDATA` 前面没有 `#`。写 `#PCDATA`，是定义#emph[元素]的混合内容模型（XML 推荐标准，产生式［51］）。可以说，`CDATA` 与 `#PCDATA` 不能用在同一句话里。例如：

```xml
<!ELEMENT A (#PCDATA)>
<!ATTLIST A A CDATA #REQUIRED>
```

定义了这样的元素：

```xml
<A A="arbitrary char data">arbitrary char data</A>
```

注意，作为元素的内容模型，`#PCDATA` 的意思是“字符数据”。这些字符数据不得含有字符 `<`。因此，元素

```xml
<A>char data char</A>
<B>char &lt;data/&gt; char</B>
```

满足内容模型约束 `(#PCDATA)`，而

```xml
<C>char <data/> char</C>
```

则不满足。不能把 `C` 定义为

```xml
<!ELEMENT C (#PCDATA)>
```

因为那样一来，上面的 `C` 元素就无效了：见 XML 推荐标准中附在产生式［39］上的有效性约束“Element Valid”。

应当把 `C` 定义为

```xml
<!ELEMENT C (#PCDATA | data)* >
```

如果不想事先指定 `C` 的内容中可以出现哪些元素，就写

```xml
<!ELEMENT C ANY>
```

至于“其中会嵌有 XML 标签，它们必须符合 XML 语法”，“嵌入的标签”总是必须符合 XML 语法。特别是，在注释或 CDATA 段之外出现的任何字符 `<`，都必须与字符 `>` 配对，而且两者之间的文本必须能解析为标记（推荐标准第 2.4 节）。
