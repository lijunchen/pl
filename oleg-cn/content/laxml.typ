#import "../common.typ": *

= LaXmL：用 SXML 作高阶标记语言 <oleg-laxml>

#note[原文：#link("https://okmij.org/ftp/Scheme/LaXmL.txt")[LaXmL]，2001 年 4 月 5 日发布在新闻组 comp.text.xml 和 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#XML-authoring")[HTML/XML authoring in Scheme]（已收入本文集的《XML 与 Scheme》）。]

先前在这些新闻组上宣布过一个 SXML 解析器（已收入本文集的《SSAX：从 XML 词法分析器到支持命名空间的解析器》），它把 XML 转换成 SXML。SXML 是用 S 表达式表示的 XML 信息集的实例，是 XML 文档的抽象语法树。SXML 可以（以 XPath 的方式）查询、变换和求值。

这样的 SXML 求值有助于编写 XML 或 HTML 文档，特别是因为它使高阶“标签”成为可能，正如 LaTeX 以高阶“宏”来帮助排版文档一样。LaTeX 宏最终由 TeX 展开，SXML“标签”则由 Scheme 求值。SXML 规范就是这种高级编写方式的一个例子。描述 SXML 的网页 `SXML.html`，其实就是用 SXML 自身写成的。

#link("https://okmij.org/ftp/Scheme/SXML.html")（已收入本文集的《SXML 规范》） \
#link("https://okmij.org/ftp/Scheme/SXML.scm")

`SXML.scm` 是主文件，由 SXML 数据和用来解释这些数据的代码（“样式表”）组成。这种安排很常见：例如，XML 推荐标准就用 EBNF 描述 XML 的语法，同时给出解释 EBNF 的规则。不过，`SXML.scm` 中的解释规则更精确，因为它们用形式语言 Scheme 来表达。

把 `SXML.scm` 与 `SXML.html` 对照起来看，很有启发。`SXML.scm` 文件的开头如下：

```scheme
(define Content '(
 (html:begin
  (Header
   (title "SXML")
   (description "Definition of SXML: ...")
   (keywords "XML, XML parsing, XML Infoset, XPath, SXML, Scheme")
   (long-title "SXML")
   (Links
    (start "index.html" (title "Scheme Hash"))
    (contents "../README.html")
    (prev "xml.html")
    (home "http://pobox.com/~oleg/ftp/")))

  (body
   (navbar)
   (page-title)
   (p "SXML is an instance of XML Infoset as S-expressions. SXML is an
Abstract Syntax Tree of an XML document.")
   (p (b "Revision: 2.0"))

   (TOC)

   (Section 2 "Introduction")
   (p
    "An XML information set (Infoset) ... XML Infoset is described in "
    (cite "XML Infoset") ". Although technically Infoset is specified for
XML, it largely applies to HTML as well.")
   (p
    "SXML is...")

   (Section 2 "Notation")
   ))))
```

它定义了 `Content`，这是一个#emph[常量]数据结构（注意那个直的撇号）。这个数据结构也可以存放在单独的文件中，需要时再 `(read)` 进来。与 LAML 不同，SXML 代码是数据结构，虽然也可以对它求值，但本例中没有这样做。上面的片段既有普通的 HTML 标签（如 `p` 和 `b`），也有若干高层标签。其中之一是 `Header`，它是有关文档的元信息的集合。这个标签展开成 HTML 元素 `<HEAD>`，带有子元素 `Title`、`Meta` 和 `Link`。`Header` 的子元素 `Links`，还用来生成 HTML 页面顶部的导航栏。在 `Content` 的正文中，导航栏简洁地表示为标签“`(navbar)`”。

同一个标签服务于几种目的，最清楚的例子是自动生成目录。正常处理 `Content` 时，高层标签

```scheme
(Section 2 "Introduction")
```

展开成

```html
<br>&nbsp;<a name="Introduction">&nbsp;</a>
<h2>Introduction</h2>
```

高层标签“`(TOC)`”则引发对 `Content` 的又一次扫描，使用另外一套 SXML 树变换规则。这些规则把同一个标签

```scheme
(Section 2 "Introduction")
```

改写成

```html
<li><a href="#Introduction">Introduction</a>
```

而把其他一切都变换为无（确切地说，是空字符串）。把结果包在“`<div><ol>`”和“`</ol></div>`”之间，目录就生成好了。

另一个有趣的例子是 SXML 产生式规则的呈现。`SXML.html` 中，顶层产生式的 HTML 代码是

```html
<p><table border=0 bgcolor="#f5dcb3">
<tr valign=top><td align=right><a name="prod-1">[1]</a>&nbsp;</td>
<td align=right><code>&lt;TOP&gt;</code></td>
<td align=center><code> ::= </code></td>
<td align=left><code><em>*TOP*</em> &lt;namespaces&gt;? &lt;PI&gt;*
  &lt;comment&gt;* &lt;Element&gt;</code> </td></tr>
</table></p>
```

（取自 `SXML.scm` 的）相应的 SXML 代码是

```scheme
(productions
     (production 1
       (nonterm "TOP")
       ((term-lit "*TOP*")
        (ebnf-opt (nonterm "namespaces"))
        (ebnf-* (nonterm "PI"))
        (ebnf-* (nonterm "comment"))
        (nonterm "Element"))))
```

SXML 代码更容易读，也更容易写。此外，如果有人不喜欢我排印非终结符的方式（我把它们放在尖括号里），只需修改样式表（呃，后序树改写规则）中的一条变换规则

```scheme
(nonterm           ; 文法的非终结符
 . ,(lambda (tag term)
      (list "&lt;" term "&gt;")))
```

再重新求值 `SXML.scm`。

用 SXML 来表达它自己的文法，还有一个重要的优点：可以很容易地写出针对整个 `SXML.scm` 的变换或 SXPath 查询，核实某条产生式的右边提到的每个 `nonterm`，恰好出现在一条产生式的左边。所以，`SXML.scm` 代码不仅适合灵活地呈现给人看，也适合对它作形式推理。

== 参考资料

#link("https://okmij.org/ftp/Scheme/SXML.scm") \
#link("https://okmij.org/ftp/Scheme/SXML.html")（已收入本文集的《SXML 规范》） \
SXML 的定义：以 S 表达式表示的 XML 信息集的实例，XML 文档的抽象语法树。

#link("https://okmij.org/ftp/Scheme/SSAX.scm") \
SSAX 解析器工具包和 XML->SXML 解析器。

#link("https://okmij.org/ftp/Scheme/xml.html")（已收入本文集的《XML 与 Scheme》） \
SXPath（SXML 查询）以及 SXML 的变换和求值。

#link("https://okmij.org/ftp/Scheme/xml.html#XML-authoring") \
用 Scheme 编写 HTML/XML。

#link("http://www.cs.auc.dk/~normark/laml/") \
Kurt Normark, "Programming World Wide Web Pages in Scheme," ACM SIGPLAN Notices, vol. 34, No. 12 - December 1999, pp. 37-46.
