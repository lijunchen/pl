#import "../common.typ": *

= XML 与 Scheme：一个微型报告 <oleg-sxml-short-paper>

#note[原文：#link("https://okmij.org/ftp/Scheme/SXML-short-paper.html")[XML and Scheme]，作者最后更新于 2001 年 3 月 4 日。]

在 Workshop on Scheme and Functional Programming 2000 上所作的一个微型报告 \
蒙特利尔，2000 年 9 月 17 日

本报告将为 W3C 的几项推荐标准——XML Infoset、XPath 查询语言以及 XSL 变换（XSLT）的一个小子集——提出与之一致或相符的 Scheme 实现。

== XML 的语义

下面是 W3 联盟所阐述的 XML 语义观：

- XML Infoset
  - XML 文档
  - XPath
    - XSLT
  - DOM

层次的顶端是 XML 信息集，即 Infoset \[XML Infoset\]：一个抽象的数据集，描述良构的 XML 文档中所含的信息。Infoset 的目标是以某种形式呈现所有相关的数据片段，以及它们彼此之间#emph[抽象的]容器—槽关系。这套层层嵌套的容器如何实现，以及用什么手段访问其中的项和属性，都不在 Infoset 规范的范围之内。用我们熟悉的尖括号写出标签的 XML 文档，是 XML Infoset 的具体实例之一。两者之间通过解析与反解析相互转换。

XML 路径语言 XPath \[XPath\] 让 XML Infoset 的树结构变得显式，也更实用。例如，XPath 把字符信息项归并成串。不过 XPath 的树模型仍然只是概念上的，并不强求任何特定的实现。XPath 是针对 XPath 树的一门查询语言。文档对象模型（DOM）是 Infoset 的另一种特化。它不仅描述文档的树状视图，还通过一组接口让这棵树对应用程序成为实实在在的东西：借助这些接口，应用程序可以在树中导航，查询或更新树的节点。XML 样式表语言变换 XSLT \[XSLT\] 建立在 XPath 树之上，描述从一棵树的分支和叶子到另一棵树的变换。

本报告将以 Scheme 为实现语言，给出这个大体上抽象的层次的一个#emph[相符的实例]。XML Infoset 和 XPath 树是数据结构，由 Scheme 来表示；XPath 查询和树变换也用 Scheme 来表达。

== XML 与 SXML 示例

这是个微型报告，因此只简略展示几个简单的例子。更详细的文档见参考文献一节。

下面是一个 XML 文档示例，整个报告都会用到它。

```xml
  <Forecasts TStamp='958082142'>

  <TAF TStamp='958066200' LatLon='36.583, -121.850'
    BId='724915' SName='KMRY, MONTEREY PENINSULA'>

  <VALID TRange='958068000, 958154400'>111730Z 111818</VALID>

  <PERIOD TRange='958068000, 958078800'>
   <PREVAILING>31010KT P6SM FEW030</PREVAILING></PERIOD>

  <PERIOD TRange='958078800, 958104000' Title='FM2100'>
   <PREVAILING>29016KT P6SM FEW040</PREVAILING></PERIOD>

  <PERIOD TRange='958104000, 958154400' Title='FM0400'>
   <PREVAILING>29010KT P6SM SCT200</PREVAILING>
   <VAR Title='BECMG 0708' TRange='958114800, 958118400'>
      VRB05KT</VAR>

  </PERIOD></TAF>
  </Forecasts>
```

下面是它的 SXML \[SXML\] 表示：

```scheme
  (Forecasts (@ (TStamp  "958082142"))
   (TAF (@ (SName  "KMRY, MONTEREY PENINSULA")(BId  "724915")
           (LatLon  "36.583, -121.850")(TStamp  "958066200"))
    (VALID (@ (TRange  "958068000, 958154400"))
        "111730Z 111818")

    (PERIOD (@ (TRange  "958068000, 958078800"))
       (PREVAILING  "31010KT P6SM FEW030"))

    (PERIOD (@ (Title  "FM2100")
               (TRange  "958078800, 958104000"))
       (PREVAILING  "29016KT P6SM FEW040"))

    (PERIOD (@ (Title  "FM0400")
               (TRange  "958104000, 958154400"))
       (PREVAILING  "29010KT P6SM SCT200")
       (VAR (@ (TRange  "958114800, 958118400")
               (Title  "BECMG 0708"))
          "VRB05KT"))))
```

这个 SXML 数据结构由四行代码——一个 XML 解析器——生成：

```scheme
  (call-with-input-string doc-string
    (lambda (port)
      (SSAX:element->SXML
        (SSAX:read-content-norm-ws port) port)))
```

SXML 形式看上去要简洁一些。对于没有外部已解析实体、只用单一命名空间的文档，SXML 符合 XML 信息集规范。

== XPath 与 SXPath

我们来考虑对上面这棵树的查询。上面的 SXML 数据结构（在整个报告中都假定它绑定到标识符 `tree1`）含有三个 `PERIOD` 元素。第一个查询要取出第二个 `PERIOD` 中 `PREVAILING` 元素的体。

下面是用 XPath 缩写记法表达的查询： \
`//PERIOD[2]/PREVAILING/text()`

下面这一行是用 SXPath \[SXPath\] 表达的同一查询（由 `sxpath` 解释器求值）： \
`((sxpath '(// (PERIOD 2) PREVAILING *text*)) tree1)`

下面这段代码是用完全记法写的 SXML 查询。它是可执行的 Scheme 代码。

```scheme
  ((node-reduce
      (node-closure (node-typeof? 'PERIOD))
      (node-pos 2)
      (select-kids (node-typeof? 'PREVAILING))
      (select-kids (node-typeof? '*text*))
   ) tree1)
```

这几个查询的结果都一样：节点集 `("29016KT P6SM FEW040")`

第二个例子要取出那些同时带有 `Title` 属性的 `PERIOD` 的 `TRange` 属性。三个 `PERIOD` 中（见上面的 SXML），只有后两个带 `Title` 属性。我们再把 XPath 与 SXPath 比较一下：

```
  //PERIOD[@Title]/@TRange
  ((sxpath '(// (PERIOD (@ Title)) @ TRange))  tree1)
```

两种情形的结果是同一个节点集： \
`((TRange "958078800, 958104000") (TRange "958104000, 958154400"))`

最后，我们要找这样一个 `PERIOD` 的 `Title` 属性：它的时间范围包含纪元秒 `958104010` 这一时刻。

```scheme
  ((sxpath `(// (PERIOD (@ TRange *text*
     ,(lambda (trange)
        (with-input-from-string trange
          (lambda ()
            (let*
              ((tbegin (read)) (delim (read-char))
               (tend (read)))
             (or (< tbegin 958104010 tend) '()) ))) )
       )) @ Title)) tree1)
==>
   ((Title "FM0400"))
```

SXPath 表达式中可以含有任意 Scheme 代码，充当过滤器。`let*` 块解析 `TRange` 属性，并确认这个范围包含给定的时刻。XPath 中相应的表达式会更复杂（得转到 JavaScript 里去写）。

可见，缩写形式的 SXPath 表达式与 XPath 表达式相比，除了括号和路径分隔符，看上去一模一样。

== 反解析

下面这段代码把 SXML 转换回它的标记形式。这寥寥几行就能处理任何 SXML 树：这段代码是最通用的反解析器。完整的源代码见参考文献。

```scheme
  (SRV:send-reply
    (post-order tree1
     `((@ ((*default* ; 局部覆盖属性的处理
            . ,(lambda (attr-key value)
                 ((enattr attr-key) value))))
        . ,(lambda (trigger value)
             (list '@ value)))
       (*default* . ,(lambda (tag elems)
                      (apply (entag tag) elems)))
       (*text* . ,(lambda (trigger str) str))
  )) )
```

== SXSLT

最后这张幻灯片展示几个 SXML 变换 \[SXmanip\] 的例子：把一棵树改写成另一棵树。在这个具体的例子中，我们把示例 SXML 树改写成一棵扁平的树，其中含有每个 `PERIOD` 元素的 `TRange` 属性。第一个片段用的是 XML 样式表语言变换（XSLT）：

```xml
  <xsl:template match="/">
    <xsl:apply-templates/>
  </xsl:template>
  <xsl:template match="PERIOD/@TRange">
    <xsl:value-of/>
  </xsl:template>
```

下一段代码遍历这棵树，按后序应用各个处理器：

```scheme
  (post-order tree `(
    (PERIOD
       ((TRange
          ((*text* . ,id))
          . ,id))
        . ,id)
    (*text* . ,(lambda (trigger value) '()))
    (*default* . ,id)
  ))
```

大多数处理器只是节点或分支上的恒等变换。处理器 `(lambda (trigger value) '())` 默认抑制所有的文本内容。不过，如果遍历 `PERIOD` 分支时遇到了 `TRange` 节点，在这一上下文中默认行为就被覆盖了。

最后一个片段按#emph[前序]遍历 SXML 树，完成同样的任务。这时用不着写出一大堆恒等变换。引擎不到必要时不会深入分支，也就是说，只有为某个节点或分支指定了处理器，才会深入进去。相比之下，在上面后序遍历的例子中，整棵树总要遍历一遍。请注意 SXSLT 看上去与 XSLT 多么相似。

```scheme
  (apply-templates tree1
    `((PERIOD @ TRange *text*
        . ,(lambda (node) node))))
==>
     ("958068000, 958078800" "958078800, 958104000"
      "958104000, 958154400" "958114800, 958118400")
```

这一切都能运行。本报告的所有例子我都测试过：运行它们，再把结果从 emacs 的 `*scheme*` 窗口粘贴到讲稿里。详情见下面的参考文献一节。

== 结论

我们展示了 XML、XPath 和 XSLT 的一种 S 表达式风格。不过 SXML、SXPath 和 SXSLT 不只是 S 表达式：它们可以指称可执行的 Scheme 代码，可以原样交给 `eval` 函数求值。于是，XML 文档#emph[以及]对它的操作都可以用 Scheme 表达，既可以看作数据结构，也可以看作代码。

== 参考文献

\[XML\] World Wide Web Consortium. Extensible Markup Language (XML) \
Version 1.0. W3C Recommendation 10 February 1998

\[XML Infoset\] World Wide Web Consortium. XML Information Set. \
W3C Working Draft.

\[XPath\] World Wide Web Consortium. XML Path Language (XPath). \
Version 1.0. W3C Recommendation 16 November 1999.

\[XSLT\] World Wide Web Consortium. XSL Transformations (XSLT). \
Version 1.0. W3C Recommendation 16 November 1999.

\[SXML\] SXML 是以 S 表达式形式出现的 XML Infoset 实例，是 XML 文档的抽象语法树。 \
#link("https://okmij.org/ftp/Scheme/SXML.html")[SXML.html]（已收入本文集的《SXML 规范》）

#link("https://okmij.org/ftp/Scheme/xml.html#SXPath")[\[SXPath\]]（已收入本文集的《XML 与 Scheme》）

\[SXmanip\] #link("https://okmij.org/ftp/Scheme/xml.html#eval-SXML")[Evaluating SXML: XSL Transformations in Scheme]（已收入本文集的《XML 与 Scheme》）
