#import "../common.typ": *

= XML/DTD 的文学编程 <oleg-literate-dtd>

#note[原文：#link("https://okmij.org/ftp/Scheme/literate-DTD.txt")[Literate XML/DTD programming]，2001 年 5 月 22 日发布在新闻组 comp.text.xml 和 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#literate-DTD")[Literate XML/DTD programming]（已收入本文集的《XML 与 Scheme》）。]

为特定领域设计 XML 格式，不只是为一组元素、属性和实体建立 DTD。格式的一个重要部分是文档。理想的文档带有超链接，它解释背景、动机和设计原则，描述每个标签和属性并作交叉引用，还给出所提议标记的有代表性的例子。本文将演示一种工具，它帮助人们同时设计规范和文档，并让两者保持一致。

文学化的设计文档应当能够变换成版面美观、易于阅读、带有超链接的用户手册。文学化的设计文档应当容易编写。而用户手册又应当足够精确，能从中自动提取形式规范。我们将说明，SXML［1］相当适合 XML 的文学编程。编写 SXML 类似于编写 TeX。SXML 变换则负责“编织”文档类型规范和“排版”用户手册。

DTD 自带的文档工具很差。首先，DTD 中的内容约束很粗糙，不可能规定某个属性的值是一定范围内的整数。所有这类元信息都只能写在注释里。然而，注释只允许出现在 ELEMENT、ATTLIST 等声明之间，而不能出现在声明内部。为一长串枚举选项中的各个词法单元撰写文档很困难。用现成的浏览器显示 DTD 也很困难，要带超链接就更难了。

XML 模式推荐标准缓解了上述文档问题中的一部分，但没有全部解决。推荐标准提供了 `annotation` 元素，可以包含供人阅读的文档字符串和给应用程序的提示。然而，XSD 文件本身绝对谈不上对用户友好。标记让人分心；文档字符串中可能含有的超链接也是死的。推荐标准“XML Schema Part 1: Structures”［2］清楚地说明了，为什么 XSD 文件仍然需要供人阅读的文档。推荐标准的网页［2］是对 XML 模式的模式的描述，便于阅读，带有超链接；它还在附录中包含了形式化的 XSD 规范。尽管 XSD 文档中有不少注解，它显然不能代替供人阅读的手册。

HTML 页面“Schema Part 1: Structures”［2］是从主 XML 文件 `structures.xml`［3］生成的。含有 XSD 规范的附录是这样排版的：

```xml
<eg xml:space="preserve" text="http://www.w3.org/2001/05/XMLSchema.xsd,txt"/>
<note>
<p>And that is the end of the schema for &XSP1;.</p>
</note>
```

也就是说，要展示给用户的 XML 模式的格式定义，是从另一个来源取来的。因此，形式化的描述与供人阅读的描述可能会不同步。如果能从用户手册本身生成形式规范，那就理想了。这个理想是可以达到的。

我们用 JMGRIB［4］作例子，它是用于网格二进制数据的一族 XML 格式（草案）。这些格式目前正由 Joint METOC（气象与海洋）数据格式工作组审议。`JMGRIB.html`［4］是一份（但愿）详尽的、带超链接的用户手册，有动机、解释、图示和适当的参考文献。手册附有一份形式规范，即外部 DTD 子集［5］。

用户手册和 DTD，都是把适当的“样式表”应用于主文档，即 SXML 文件 `JMGRIB.scm`［6］所得的结果。SXML 是用 S 表达式表示的 XML 信息集的实例，是 XML 文档的抽象语法树。因为有后一个性质，编写 SXML 比编写原始的 XML 大约容易一倍。编写 SXML 的确很顺当。`JMGRIB.scm` 文档是在 Emacs 中写的，Emacs 标准的 scm 模式负责适当的缩进和着色。能自动构建元数据元素、导航栏和分层目录的高阶 SXML“标签”，也很有帮助。

下面是摘自 `JMGRIB.scm` 的一个 JMGRIB 元素的定义：

```scheme
(Section 3 "Parameter element")
(DTD
 (comment "An environmental parameter")
 (element "Parameter" "EMPTY"))

(DTD
 (comment "Attributes define a parameter, see Table 2 of GRIB")
 (attlist "Parameter"
   (attr "code" "char(4)" "ID" #t
         "The code that denotes a type of the environmental parameter."
         (note "The code is formed by prepending a letter 'P' to the
                code in the WMO code table 0291. This code is carried
                in PDS Octet 9."
                (br) "ddds counter: 36443")
         (example "P11 -- stands for temperature")
         (domain-expr (code "P1 .. P247")))
   (attr "description" "char(256)" "CDATA" #t
         "The text that describes the environmental parameter"
         )
   (attr "units" "char(35)" "NMTOKEN" #t
         "The units of measure"
         (example (code "m") ", " (code "K") ", " (code "Pa"))
         )))
```

高阶标签 `attr` 给出属性的名字，定义其内容约束，还包含一行注释，以及更详细的说明、例子和取值范围表达式。内容约束以 DTD 格式和数据定义语言格式给出；后者与 Joint GRIB 数据段相对应。`#t` 这个标志表示该属性是必需的。

“样式表” `JMGRIB-html.scm`［7］把上面的 SXML 片段转换成下面的 HTML 代码。它摘自 JMGRIB 用户手册［4］，为简短起见作了简化：

```html
<a name="Parameter element">&nbsp;</a>
<h3>Parameter element</h3>

<p>An environmental parameter</p>
<table><tr><th>XML DTD</th></tr>
<tr><td><pre>&lt;!ELEMENT Parameter EMPTY&gt;</pre></td></tr>
</table>

<p>Attributes define a parameter, see Table 2 of GRIB</p>
<h4>Attributes</h4>
<table><tr><th colspan="2"><a name="Parameter.code">code</a></th></tr>
<tr>
<td>The code that denotes a type of the environmental parameter.</td>
<td> char(4)   ID  </td></tr>
<tr><td>
The code is formed by prepending a letter 'P' to the code in the WMO code table 0291. This code is carried in PDS Octet 9.
ddds counter: 36443
Example: P11 -- stands for temperature
Domain expr: <code>P1 .. P247</code>
The attribute is required</td></tr>

<tr><th colspan="2"><a name="Parameter.description">description</a></th></tr>
<tr>
<td>The text that describes the environmental parameter</td>
<td> char(256)  CDATA </td></tr>
<tr><td>The attribute is required</td></tr>

<tr><th colspan="2"><a name="Parameter.units">units</a></th></tr>
<tr>
<td>The units of measure</td>
<td> char(35)   NMTOKEN </td></tr>
<tr><td>Example: <code>m</code>, <code>K</code>, <code>Pa</code>
The attribute is required
</td></tr></table>

<table><tr><td><pre>
&lt;!ATTLIST Parameter
        code ID #REQUIRED
        description CDATA #REQUIRED
        units NMTOKEN #REQUIRED
&gt;</pre>
</td></tr></table>
```

必须强调，元素 `Parameter` 的属性表在用户手册中出现了#emph[两次]。第一次带有所有的描述和注释，第二次则与它在 DTD 中的样子完全一样。两种形式都由#emph[同一个] SXML 片段产生。与 XML 模式的手册［3］不同，不必让用户去查另一个可能不同步的文件。

另一个 SXML“样式表” `JMGRIB-dtd.scm`［7］提取样例 SXML 片段中的形式化部分，把它们排成 DTD 格式：

```xml
<!-- An environmental parameter -->
<!ELEMENT Parameter EMPTY>

<!-- Attributes define a parameter, see Table 2 of GRIB -->
<!ATTLIST Parameter
     code ID #REQUIRED
     description CDATA #REQUIRED
     units NMTOKEN #REQUIRED
>
```

完整的 DTD 见［5］。

XML/DTD 的文学编程，这个目标的确可以达到，而且确有实际帮助。目前 JMGRIB 正在讨论之中。

== 参考资料

［1］SXML Specification \
#link("https://okmij.org/ftp/Scheme/SXML.html")（已收入本文集的《SXML 规范》）

［2］XML Schema Part 1: Structures. W3C Recommendation 2 May 2001 \
#link("http://www.w3.org/TR/2001/REC-xmlschema-1-20010502/structures.html")

［3］XML Schema Part 1: Structures. W3C Recommendation 2 May 2001（XML 格式） \
#link("http://www.w3.org/TR/2001/REC-xmlschema-1-20010502/structures.xml")

［4］JMGRIB: Joint METOC XML format for grid data, User Manual \
#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/JMGRIB.html")

［5］JMGRIB: Joint METOC XML format for grid data DTD \
#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/JMGRIB.dtd")

［6］JMGRIB 主文件 \
#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/JMGRIB.scm")

［7］`JMGRIB.scm` 的转换样式表 \
#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/JMGRIB-dtd.scm") \
#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/JMGRIB-html.scm")
