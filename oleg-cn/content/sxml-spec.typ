#import "../common.typ": *

= SXML 规范 <oleg-sxml-spec>

#note[原文：#link("https://okmij.org/ftp/Scheme/SXML.html")[SXML]，作者最后更新于 2004 年 3 月 12 日。]

// 文法记号：粗体括号表示 S 表达式的括号，斜体表示 Scheme 符号字面量。
#let sx-o = strong(raw("("))
#let sx-c = strong(raw(")"))
#let sx-ob = strong(raw("{"))
#let sx-cb = strong(raw("}"))
#let sx-dot = strong(raw("."))
#let sx-sym(s) = emph(raw(s))
#let sx-ms = [#strong(emph(raw("make-symbol")))#strong(raw("("))]
#let sx-rules(..rows) = table(
  columns: (auto, auto, auto, 1fr),
  stroke: none,
  align: (right, right, center, left),
  ..rows,
)

本页规定 SXML 的#strong[第 3.0 版]。SXML 是 XML 文档的抽象语法树，也是 XML Infoset 以 S 表达式形式给出的具体表示。SXML 的树结构是通用的，因而只需一个小巧的组合子库，就能查询和变换 SXML。

#quote(block: true)[
SXML 规范的主文件本身就是用 SXML 写的。本网页是用相应的“样式表”翻译那份 SXML 代码的结果。主文件、它的 HTML 及其他格式的版本，以及相应的样式表，都可以在 \<#link("https://okmij.org/ftp/Scheme/xml.html")[xml.html]\> 找到（已收入本文集的《XML 与 Scheme》）。
]

+ 引言
+ 记号
+ 文法
+ 标注
+ SXML 树
+ 命名空间
+ SXML 名字的大小写敏感性
+ 规范化的 SXML
+ 例子
+ 致谢
+ 参考文献
+ 与上一版相比的改动

== 引言

XML 文档本质上是树结构。根元素的开始标签和结束标签包住文档的内容，其中可以有别的元素，也可以有任意的字符数据。带着我们熟悉的尖括号的文本，是 XML 文档的外部表示。应用程序应当处理的是一种内部化的形式：XML 信息集（Information Set），或者它的特化。有了这种形式，应用程序就能找到特定的数据，或者把一棵 XML 树变换成另一棵树，再输出为 XML、HTML、PDF 等格式的文档。

XML 信息集（Infoset）\[XML Infoset\] 是一个抽象数据类型，描述良构的 XML 文档中可得的信息。Infoset 由“信息项”构成，信息项表示文档的元素、属性、字符数据、处理指令以及其他组成部分。每个信息项都有若干关联的属性，比如名字、命名空间 URI。有些属性——例如‘children’和‘attributes’——是其他信息项的集合。Infoset 只描述 XML 文档中与应用程序相关的信息。DTD 中声明的属性默认值、参数实体、开始标签内属性的次序，以及其他仅供解析或验证之用的数据，都不包括在内。严格说来，Infoset 是为 XML 制定的，但它大体上也适用于其他半结构化数据格式，特别是 HTML。

由文本串和其他容器组成的容器层次，非常适合用 S 表达式来描述。S 表达式 \[McCarthy\] 很容易解析成便于遍历的内部表示。它们的外部记法很简单（尽管括号多了点），就算手写也比较容易。S 表达式还有一个长处：#emph[只要]设计得当，它们就能表示可供求值的 Scheme 代码。这种代码与数据的二元性，是 Lisp 和 Scheme 的一大特色。

SXML 是 XML Infoset 的一个具体实例。Infoset 的目标是以某种形式呈现所有相关的数据片段，以及它们彼此之间#emph[抽象的]容器—槽关系。SXML 把这套层层嵌套的容器具体实现为 S 表达式，并提供访问各项及其属性的手段。SXML 是 XPath \[XPath\] 和 DOM \[DOM\] 的“亲戚”，这两者的数据模型是 XML Infoset 的另外两个实例。SXML 特别适合用来以 Scheme 撰写 XML/HTML、做 SXPath 查询和树变换。用 John Hughes 的术语来说 \[Hughes-PP\]#footnote[译注　参考文献一节中并没有 \[Hughes-PP\] 这一条，所指的应是 \[Hughes1995\]。]，SXML 是 XML 文档求值的项实现（term implementation）。

== 记号

我们采用 XML 推荐标准 \[XML\] 所用的扩展 BNF 记法（EBNF）。下表汇总了这套记法。

#table(
  columns: (auto, 1fr),
  stroke: none,
  [thing`?`], [可选的 #emph[thing]],
  [thing`*`], [零个或多个 #emph[thing]],
  [thing`+`], [一个或多个 #emph[thing]],
  [thing1` | `thing2` | `thing3], [在几个 #emph[thing] 中选一个],
  [`<thing>`], [文法的非终结符],
  [`thing`], [文法的终结符，是一个 Scheme 标识符],
  [`"thing"`], [文法的终结符，是一个 Scheme 字符串],
  [#sx-sym("thing")], [一个 Scheme 符号字面量],
  [#sx-o `<A>` `<B>*` `<C>?` #sx-c], [一个 S 表达式，由 `<A>`、其后零个或多个 `<B>`、再其后可选的一个 `<C>` 组成],
  [#sx-ob#sx-sym("A") `<B>*` #sx-cb], [带标签的集合：一个 S 表达式，由 #sx-sym("A") 和其后以任意次序排列的零个或多个 `<B>` 实例组成],
  [#sx-o `<A>` #sx-dot `<B>` #sx-c], [把 `<A>` 加在 `<B>` 所表示的 S 表达式前面而得到的 S 表达式],
  [#sx-ms`<A>`:`<B>`#sx-c], [一个符号，它的串表示依次由拼写 `<A>` 的所有字符、冒号字符和拼写 `<B>` 的字符组成。#sx-ms#sx-c 这一记法可以看作创建符号的元函数],
)

== 文法

#sx-rules(
  [\[1\]], [`<TOP>`], [`::=`], [#sx-o #sx-sym("*TOP*") `<annotations>?` `<PI>*` `<comment>*` `<Element>` #sx-c],
)

这个 S 表达式代表 SXML 树的根，即 Infoset 中的文档信息项。它唯一的子元素是 XML 文档的根元素。

#sx-rules(
  [\[2\]], [`<Element>`], [`::=`], [#sx-o `<name>` `<annot-attributes>?` `<child-of-element>*` #sx-c],
  [\[3\]], [`<annot-attributes>`], [`::=`], [#sx-ob#sx-sym("@") `<attribute>*` `<annotations>?` #sx-cb],
  [\[4\]], [`<attribute>`], [`::=`], [#sx-o `<name>` `"value"?` `<annotations>?` #sx-c],
  [\[5\]], [`<child-of-element>`], [`::=`], [`<Element>`` | ``"character data"`` | ``<PI>`` | ``<comment>`` | ``<entity>`],
)

这些是 SXML 的基本构造。

#sx-rules(
  [\[6\]], [`<PI>`], [`::=`], [#sx-o #sx-sym("*PI*") `pi-target` `<annotations>?` `"processing instruction content string"` #sx-c],
)

XML 推荐标准规定，处理指令（PI）有别于元素和字符数据；处理指令必须传给应用程序。因此在 SXML 中，PI 用专门类型 `*PI*` 的节点表示。DOM Level 2 对处理指令的处理与此类似。

#sx-rules(
  [\[7\]], [`<comment>`], [`::=`], [#sx-o #sx-sym("*COMMENT*") `"comment string"` #sx-c],
  [\[8\]], [`<entity>`], [`::=`], [#sx-o #sx-sym("*ENTITY*") `"public-id"` `"system-id"` #sx-c],
)

列出注释只是为了完整。SSAX XML 解析器 \[SSAX\] 和别的一些解析器都会不声不响地跳过注释。XML 推荐标准容许解析器把注释传给应用程序，也容许完全不理会注释。本 SXML 文法接纳注释节点，但绝不强求它们。 \
`<entity>` 节点表示对一个未展开的外部实体的引用。这种节点对应于 \[XML Infoset\] 第 2.5 节定义的未展开实体引用信息项。内部的已解析实体总是由 XML 处理器在文档正文中引用它们的地方展开。

#sx-rules(
  [\[9\]], [`<name>`], [`::=`], [`<LocalName>`` | ``<ExpName>`],
  [\[10\]], [`<LocalName>`], [`::=`], [`NCName`],
  [\[11\]], [`<ExpName>`], [`::=`], [#sx-ms`<namespace-id>`:`<LocalName>`#sx-c],
  [\[12\]], [`<namespace-id>`], [`::=`], [#sx-ms`"URI"`#sx-c` | ``user-ns-shortcut`],
  [\[13\]], [`<namespaces>`], [`::=`], [#sx-ob#sx-sym("*NAMESPACES*") `<namespace-assoc>*` #sx-cb],
  [\[14\]], [`<namespace-assoc>`], [`::=`], [#sx-o `<namespace-id>` `"URI"` #sx-sym("original-prefix")`?` #sx-c],
)

SXML 的 `<name>` 是单个符号。一般说来它是一个扩展名（expanded name）\[XML-Namespaces\]，概念上由局部名和命名空间 URI 两部分组成。后一部分可以为空，这时 `<name>` 就是一个 `NCName`：一个 Scheme 符号，其拼写符合 XML 命名空间推荐标准 \[XML-Namespaces\] 的产生式 \[4\]。`<ExpName>` 也是一个 Scheme 符号，它的串表示中嵌有一个冒号，把名字的局部部分和命名空间部分连在一起。#sx-ms`"URI"`#sx-c 是把命名空间 URI 串转换成的 Scheme 符号。统一资源标识符（URI）中可能含有 Scheme 标识符中禁用的字符（比如括号）。从 URI 串转换成 `<namespace-id>` 时，这样的字符必须用 % 转义。QName \[XML-Namespaces\] 原来的 XML 命名空间前缀，可以作为 `<namespace-assoc>` 关联中的可选成员 #sx-sym("original-prefix") 保留下来。`user-ns-shortcut` 是应用程序员选定的一个 Scheme 符号，在应用程序中代表一个命名空间 URI。命名空间 URI 往往又长又笨拙，SSAX 解析器让程序员为它们定义（简短好记的）唯一简称。

== 标注

#sx-rules(
  [\[15\]], [`<annotations>`], [`::=`], [#sx-ob#sx-sym("@") `<namespaces>?` `<annotation>*` #sx-cb],
  [\[16\]], [`<annotation>`], [`::=`], [#emph[留待将来定义]],
)

XML 推荐标准及相关标准并没有完全定型，长长的勘误表和 XML 1.1 版就清楚地表明了这一点。因此，SXML 必须能够容纳将来的变化，同时保证向后兼容。SXML 还应当容许应用程序把各种处理信息（比如缓存下来的已解析的 IDREF）存放在 SXML 树中。例如，有了 ID 类型属性的散列表，就能高效地在（SOAP）编码的数组中查找。为了容许这样的扩展，我们引入两种新的节点类型：`<annotations>` 和 `<annotation>`。后者的语义留待 SXML 将来的版本确定。`<annotation>` 可能的例子有元素的唯一 id，或者指向元素父节点的引用。

`<annotations>` 的结构和语义类似于属性表。不妨说，标注是属性表的“属性”。标签 `@` 标记与一个 SXML 节点相关联的一组附属数据。对元素 SXML 节点来说，这组附属数据就是属性。嵌套的 `@` 表因而是一组“第二层”属性——即标注——比如命名空间节点、父指针等等。这样设计似乎合乎 XML 推荐标准的精神：XML 推荐标准把 XML 属性用于两种不同的目的。真正的、有语义的属性给相应的 XML 元素提供附属的描述，例如

```xml
         <weight units='kg'>16</weight>
```

另一方面，`xmlns`、`xml:prefix`、`xml:lang` 和 `xml:space` 这样的属性是辅助性的，或者说是供 XML 自己用的。XML 推荐标准用前缀 `xml` 来区分辅助属性。SXML 把所有这类辅助属性归拢到属性表里面的一个以 `@` 为标签的表中。

XML 属性被当成了垃圾箱。例如，XSLT 推荐标准容许 `xslt:template` 带额外的属性，只要这些属性不在 XSLT 命名空间中。用户因此可以给 XSLT 模板加上自己的属性，XSLT 处理器会悄悄地不理会它们，因为处理器从来不去找这些属性。RELAX/NG 明确容许模式（schema）的作者规定某个元素可以带比模式中给出的更多的属性，只要这些属性来自某个特定的命名空间。这些额外属性的存在，不应影响那些不专门去找它们的 XML 处理应用程序。父指针、源位置信息之类的标注，同样是针对特定应用程序的。其他应用程序不应受标注有无的影响。把标注的集合放在属性表里面，就达到了这个目标。

标注既可以给元素，也可以给元素的某个属性。下面的例子说明这两种标注的区别；例子中的标注都只含一项：指向节点父节点的指针。

```scheme
         (a (@
              (href "http://somewhere/"
                (@ (*parent* a-node))       ; 属性 'href' 的 <annotations>
                )
              (@ (*parent* a-parent-node))) ; 元素 'a' 的 <annotations>
            "link")
```

`<TOP>` 节点也可以含有标注：比如整个文档的 `<namespaces>`，或者 ID 类型属性的索引。

```scheme
         (*TOP* (@ (id-collection id-hash)) (p (@ (id "id1")) "par1"))
```

`<TOP>` 元素的标注看上去和元素的“属性”一模一样。这不会造成混淆，因为 `<TOP>` 不可能有真正的属性。SXML 元素 `<TOP>` 是整个文档的抽象表示，并不对应于任何单个 XML 元素。给 `<TOP>` 元素指派看起来、用起来都像属性表的标注，并不违背 Infoset 推荐标准，因为该标准明确说明它无意穷尽一切。一般不把属性看作其父元素的子节点，所以即便有了我们的标注，`<TOP>` 元素也只有一个子节点——根元素。

== SXML 树

Infoset 的信息项是它各个属性的和。这使得表特别适合用来表示一个项。表头是一个 Scheme 标识符，它给这个项#emph[命名]。对许多项来说，这就是它们的（扩展）名。对表示 XML 元素的信息项来说，相应的表以元素的扩展名开头，后面可选地跟着一组属性和标注。元素项的表的其余部分，是元素的子节点——字符数据、处理指令和其他元素——构成的有序序列。每个子节点都是唯一的；即便内容相同，各项也从不共享子节点。

Infoset 信息项的 `parent` 属性似乎有点麻烦。Infoset 推荐标准 \[XML Infoset\] 规定，元素、属性及其他种类的信息项都有一个属性 `parent`，它的值是在 `children` 属性中包含该项的那个信息项。于是，parent 属性是从子节点指向父节点的向上链接。乍一看，S 表达式在这方面似有欠缺：S 表达式表示有向树，而树不能有向上的链接。文章 \[Parent-pointers\] 讨论并比较了确定 SXML 节点父节点的五种不同方法。SXML 是 XML 信息集的完整模型，SXML 查询语言（SXPath）能完整实现 XPath 推荐标准——要构造性地证明这两点，这些方法的存在是关键的一步。

正如 XPath 的做法，也正如 Infoset 规范明确容许的那样，我们把字符信息项归并成极大的文本串。属性的值通常是串；对于布尔属性，值可以省略（HTML 中的情形），例如 `<option checked>`。

我们把一组属性本身也看作一个信息项，用特殊的名字 `@` 作标签。字符‘@’不能出现在合法的 XML 名字中，所以 `<annot-attributes>` 不会被误认为表示元素的表。XML 文档对属性、处理指令、命名空间说明和其他元数据的写法，与元素标记不同。相比之下，SXML 统一地表示元素内容和元数据——都是带标签的表。RELAX-NG 也力求尽可能像对待元素那样统一地对待属性。James Clark 认为 \[RNG-Design\]#footnote[译注　参考文献一节中并没有 \[RNG-Design\] 这一条，所指的应是 \[Clark2001\]。]，这种统一的处理是简化该语言的一个重要因素。SXML 利用了这样一个事实：每个 XML 名字都是合法的 Scheme 标识符，但并非每个 Scheme 标识符都是合法的 XML 名字。这一观察让我们可以引入 `@`、`*PI*`、`*NAMESPACES*` 这样的管理用名字，而不必担心可能的名字冲突。这一观察也使 XML 与 SXML 之间的关系有了明确的定义。转换成 SXML 的 XML 文档，可以重建成一个（就 Infoset 而言）等价的 XML 文档。此外，由于 Infoset 规范给了实现上的自由，SXML 本身就是 Infoset 的一个实例。

既然 SXML 文档本质上是树结构，第 3 节的 SXML 文法就可以写成下面这种更统一的形式：

#sx-rules(
  [\[N\]], [`<Node>`], [`::=`], [`<Element>`` | ``<annot-attributes>`` | ``<attribute>`` | ``"character data: text string"`` | ``<namespaces>`` | ``<TOP>`` | ``<PI>`` | ``<comment>`` | ``<entity>`` | ``<annotations>`` | ``<annotation>`],
)

也可以写成两个相互递归的数据类型 `Node` 和 `Nodelist`，后者是 `Node` 的表：

#sx-rules(
  [\[N1\]], [`<Node>`], [`::=`], [#sx-o `<name>` #sx-dot `<Nodelist>` #sx-c` | ``"text string"`],
  [\[N2\]], [`<Nodelist>`], [`::=`], [#sx-o `<Node>*` #sx-c],
  [\[N3\]], [`<name>`], [`::=`], [`<LocalName>`` | ``<ExpName>`` | `#sx-sym("@")` | `#sx-sym("*TOP*")` | `#sx-sym("*PI*")` | `#sx-sym("*COMMENT*")` | `#sx-sym("*ENTITY*")` | `#sx-sym("*NAMESPACES*")],
)

SXML 对元素、属性和处理指令的表示是统一的，这简化了查询和变换。按我们的表述，属性和处理指令看上去就像名字与众不同的普通元素。因此，专门处理属性的查询函数和变换函数就成了多余的。

函数式 Scheme XML 解析框架 SSAX \[SSAX\] 中的函数 `SSAX:XML->SXML` 能把 XML 文档或其中良构的一部分转换成相应的 SXML 形式。该解析器支持命名空间、字符实体和已解析实体、属性值规范化、处理指令以及 CDATA 段。

== 命名空间

James Clark 有一篇出色的文章 \[Clark1999\]，解释了 XML 命名空间的动机。他在文中部分地说道：

#quote(block: true)[
XML 命名空间推荐标准试图改善这一局面，办法是扩展数据模型，容许用 URI 来限定元素类型名和属性名。于是，描述汽车零件的文档可以用由一个 URI 限定的 `part`，描述书的各部分的文档则可以用由另一个 URI 限定的 `part`。我把局部名与起限定作用的 URI 的组合称为全称名（universal name）。URI 在全称名中的作用纯粹是让应用程序能够识别这个名字。对于这个 URI 所标识的资源，没有任何保证。XML 命名空间推荐标准并不要求元素类型名和属性名是全称名；它们也可以是局部名。 \
…… \
XML 命名空间推荐标准以一种与 XML 1.0 兼容的间接方式表达全称名。实际上，XML 命名空间推荐标准定义了一个映射，把元素类型名和属性名都是局部名的 XML 1.0 树，映射为元素类型名和属性名可以是全称名的树。这个映射基于前缀的想法。如果元素类型名或属性名含有冒号，映射就把名字中冒号之前的部分当作前缀，冒号之后的部分当作局部名。前缀 `foo` 指的是在 `xmlns:foo` 属性的值中指定的 URI。所以，例如

```xml
         <cars:part xmlns:cars='http://www.cars.com/xml'/>
```

映射为

```xml
         <{http://www.cars.com/xml}part/>
```

注意，`xmlns:cars` 属性被映射去掉了。
]

用 James Clark 的术语来说，由 \[N1\] 定义的 SXML 恰恰就是元素类型名和属性名可以是全称名的那种树。按照产生式 \[N3\] 和 \[9-12\]，全称名 `<name>` 要么是局部名，要么是扩展名。两种名字都是 Scheme 标识符。局部名的拼写中没有冒号。扩展名的拼写中至少有一个冒号，这可能让标识符看起来颇为古怪。在 SXML 中，James Clark 的例子写成这样：

```scheme
         (http://www.cars.com/xml:part)
```

或者有点冗余地写成

```scheme
         (http://www.cars.com/xml:part
           (@ (@ (*NAMESPACES* (http://www.cars.com/xml "http://www.cars.com/xml" cars)))))
```

这样的表示也与命名空间推荐标准 \[XML-Namespaces\] 一致，该标准说：“注意，前缀只起命名空间名的占位符的作用。构造作用域超出所在文档的名字时，应用程序应当使用命名空间名，而不是前缀。”

处理 `http://www.cars.com/xml:part` 这样的标识符可能很不方便。因此，调用 SSAX 解析器的应用程序可以告诉解析器，把 URI `http://www.cars.com/xml` 映射为一个应用程序专用的命名空间简称 `user-ns-shortcut`，比如 `c`。解析器于是会产生

```scheme
         (c:part (@ (@ (*NAMESPACES* (c "http://www.cars.com/xml")))))
```

更确切地说，解析器只会返回

```scheme
         (c:part)
```

既然应用程序告诉过解析器如何映射 `http://www.cars.com/xml`，应用程序自己就能记住这个映射，用不着别的提醒。

另一方面，我们也不必害怕 `http://www.cars.com/xml:part` 这样的 SXML 节点名。这些名字是 Scheme 符号。符号的名字不管多长，都只在符号表中完整拼写一次。这个符号的其他所有出现，都只是指向符号表中相应槽位的短小引用。

必须指出，`user-ns-shortcut` 与相应的命名空间 URI 是一一对应的。XML 命名空间前缀与命名空间 URI 之间一般却并非如此。`user-ns-shortcut` 在文档中唯一地代表相应的命名空间 URI，XML 命名空间前缀则不然。例如，不同的 XML 前缀可以指定同一个命名空间 URI；XML 命名空间前缀还可以在子元素中重新定义。`user-ns-shortcut` 与 XML 命名空间前缀的另一个区别是：后者听凭文档作者随意取定，命名空间简称则由处理 XML 的应用程序定义。简称是命名空间 URI 的语法糖。

命名空间 ID 与命名空间 URI（以及可选的原始 XML 命名空间前缀）之间的关联表，是 `<annotations>` 的一个可选成员。对普通元素来说，`<namespaces>` 只含与该元素相关的那些命名空间声明。不过在大多数情况下，`<annotations>` 中都不会有 `<namespaces>`。

如果 `<namespaces>` 节点作为 `<TOP>` 元素的标注出现，它必须含有整个文档的 `<namespace-assoc>`。在源 XML 文档中，一个命名空间 URI 可能与好几个命名空间前缀相关联。这时就会有好几个相应的 `<namespace-assoc>`，彼此只在 #sx-sym("original-prefix") 部分上不同。

\[Lisovsky-NS\] 和 \[SXML-NS\] 透彻地讨论了 (S)XML 和 (S)XPath 中的命名空间问题。

== SXML 名字的大小写敏感性

XML 是大小写敏感的语言。XML 元素、属性、处理指令目标等的名字，可以仅凭大小写来区分。然而在 SXML 中，这些名字是用 Scheme 标识符表示的。尽管 Scheme 传统上是大小写不敏感的语言，用 Scheme 符号表示 XML 名字并不会引起矛盾。R5RS \[R5RS\] 中写道：

#quote(block: true)[
(symbol-\>string symbol) 以串的形式返回 symbol 的名字。如果这个符号是作为字面量表达式（4.1.2 节）的值返回的对象的一部分，或者是由 read 过程调用返回的对象的一部分，而且它的名字含有字母字符，那么返回的串中的字符将采用实现所偏好的标准大小写——有些实现偏好大写，有些偏好小写。如果这个符号是由 string-\>symbol 返回的，那么返回的串中字符的大小写，与传给 string-\>symbol 的串中的大小写相同。
]

由此可见，R5RS 明确容许大小写敏感的符号：`(string->symbol "a")` 总是不同于 `(string->symbol "A")`。SXML 对所有的 XML 名字都使用这种大小写敏感的符号。符合 SXML 的 XML 解析器在把名字转换成符号时，必须保留所有名字的大小写。解析器可以使用 R5RS 过程 `string->symbol`，也可以使用其他可用的手段。

读写 SXML 文档可能需要格外小心。上面引用的那一节 R5RS 容许 Scheme 系统改变字面量表达式中或从输入端口读入的符号的大小写。在大小写不敏感的系统上输入 SXML 名字，需要用竖线记法、`string->symbol`，或者其他产生大小写敏感符号的标准或非标准的办法。SSAX 内置的测试套件就是输入大小写敏感的 SXML 字面量名字的一个高度可移植的例子。这些变通办法虽然简单，在支持 DSSSL 的 Scheme 系统上却用不着。DSSSL 标准中写道：

#quote(block: true)[
7.3.1. 大小写敏感性。字母的大写形式和小写形式总是加以区分。注 5：传统上，Lisp 系统是大小写不敏感的。
]

此外，许多 Scheme 系统都提供大小写敏感的读入器，往往要通过编译器选项或编译指示（pragma）来启用。网页 \[Scheme-case-sensitivity\]#footnote[译注　参考文献一节中并没有 \[Scheme-case-sensitivity\] 这一条，所指的应是 \[Lisovsky\]（Case sensitivity of Scheme systems）。] 详细讨论了各种 Scheme 系统的大小写敏感性。

== 规范化的 SXML

规范化的 SXML 是 SXML 的一个真子集，为高效处理而优化。规范化形式的 SXML 文档必须满足若干附加限制。这些限制大多涉及 `<Element>` 节点中 `<annot-attributes>` 和 `<annotations>` 的次序与出现与否，即产生式 \[2-4\]。仿照关系数据库模型的精神，我们为 SXML 表达式引入一系列越来越严格的范式。对任何 M\<N，处于第 N 范式的 SXML 文档也处于第 M 范式。较高的范式对 SXML 表达式的结构施加更多约束，作为回报，访问也更快。

最宽松的 0NF 可以看作对 SXML 文法的放宽。这一范式不规定 `<annot-attributes>` 的相对次序。属性表如果有，可以与 `<child-of-element>` 混在一起。SGML 为布尔属性提供两种等价的形式：最小化形式，例如 `<OPTION checked>`；完整形式，`<OPTION checked="checked">`。XML 只认完整形式，HTML 则两者都容许，而偏爱前者。0NF 的 SXML 既支持最小化形式，也支持完整形式：`(OPTION (@ (checked)))` 和 `(OPTION (@ (checked "checked")))`。

在 1NF 中，可选的 `<annot-attributes>` 如果有，必须位于 `<Element>` SXML 节点的所有其他组成部分之前。这就是产生式 \[2\] 所反映的次序。布尔属性必须以完整形式出现，例如 `(OPTION (@ (checked "checked")))`。1NF 是“推荐的”范式。

2NF 使 `<annot-attributes>` 成为 SXML 元素节点的必备组成部分。如果元素既没有属性也没有标注，`<annot-attributes>` 应写成 `(@)`。在 2NF 中，不得有 `<comment>` 和 `<entity>` 节点。已解析实体即便是外部的，也应当展开。

在第三范式 3NF 中，所有文本串都必须合并成极大的文本串：任何 `<Nodelist>` 中都不得有两个相邻的文本串节点。

有了这些范式，就能以高效的方式访问 SXML 中的项。例如，如果已知一个 SXML 文档处于 3NF，应用程序就永远不必检查 `<annot-attributes>` 是否存在。检查子节点和取出文本数据也都简化了。

== 例子

简单的例子：

```scheme
         (some-name)        ; 不带属性的空元素（0NF 和 1NF）
         (some-name (@))    ; 同上，但为规范化（2NF）形式
```

下表给出几个逐步复杂的例子。

#[
#show raw.where(block: true): set text(size: 0.72em)
#table(
  columns: (1fr, 1fr),
  table.header([*XML*], [*SXML*]),
  [```xml
     <WEIGHT unit="pound">
       <NET certified="certified">67</NET>
       <GROSS>95</GROSS>
     </WEIGHT>
```],
  [```scheme
     (WEIGHT (@ (unit "pound"))
       (NET (@ (certified)) 67)
       (GROSS 95)
     )
```],
  [```xml
      <BR/>
```],
  [```scheme
     (BR)
```],
  [```xml
      <BR></BR>
```],
  [```scheme
     (BR)
```],
  [```xml
      <P>
     <![CDATA[<BR>\r\n
     <![CDATA[<BR>]]]]>&gt; </P>
```],
  [```scheme
     (*TOP*
       (P "<BR>\n<![CDATA[<BR>]]> "))
```],
  table.cell(colspan: 2, align: center)[XML 命名空间推荐标准中的一个例子],
  [```xml
     <!-- initially, the default
          namespace is 'books' -->
     <book xmlns='urn:loc.gov:books'
       xmlns:isbn='urn:ISBN:0-395-36341-6'>
       <title>Cheaper by the Dozen</title>
       <isbn:number>1568491379</isbn:number>
       <notes>
       <!-- make HTML the default namespace
            for some commentary -->
          <p xmlns='urn:w3-org-ns:HTML'>
            This is a <i>funny</i> book!
          </p>
       </notes>
     </book>
```],
  [```scheme
     (*TOP*
       (urn:loc.gov:books:book
         (urn:loc.gov:books:title
             "Cheaper by the Dozen")
         (urn:ISBN:0-395-36341-6:number "1568491379")
         (urn:loc.gov:books:notes
           (urn:w3-org-ns:HTML:p
              "This is a "
               (urn:w3-org-ns:HTML:i "funny")
              " book!"))))
```],
  table.cell(colspan: 2, align: center)[XML 命名空间推荐标准中的另一个例子],
  [```xml
     <RESERVATION
       xmlns:HTML=
        'http://www.w3.org/TR/REC-html40'>
     <NAME HTML:CLASS="largeSansSerif">
         Layman, A</NAME>
     <SEAT CLASS='Y'
       HTML:CLASS="largeMonotype">33B</SEAT>
     <HTML:A HREF='/cgi-bin/ResStatus'>
         Check Status</HTML:A>
     <DEPARTURE>1997-05-24T07:55:00+1
     </DEPARTURE></RESERVATION>
```],
  [```scheme
     (*TOP*
       (@ (*NAMESPACES*
            (HTML "http://www.w3.org/TR/REC-html40")))
       (RESERVATION
         (NAME (@ (HTML:CLASS "largeSansSerif"))
           "Layman, A")
         (SEAT (@ (HTML:CLASS "largeMonotype")
                  (CLASS "Y"))
            "33B")
         (HTML:A (@ (HREF "/cgi-bin/ResStatus"))
            "Check Status")
         (DEPARTURE "1997-05-24T07:55:00+1")))
```],
)
]

== 致谢

我要感谢 Kirill Lisovsky 的多次讨论和许多建议。本页也有他的一份功劳。错误都归我。

== 参考文献

\[McCarthy\] John McCarthy. Recursive Functions of Symbolic Expressions and Their Computation by Machine, Part I. Comm. ACM, 3(4):184-195, April 1960. \
\<#link("http://www-formal.stanford.edu/jmc/recursive/recursive.html")\>

\[Clark1999\] Jim Clark. XML Namespaces. February 4, 1999. \
\<#link("http://www.jclark.com/xml/xmlns.htm")\>

\[Clark2001\] James Clark, The Design of RELAX NG. December 6, 2001. \
\<#link("http://www.thaiopensource.com/relaxng/design.html")\>

\[Hughes1995\] John Hughes, The Design of a Pretty-printing Library. Advanced Functional Programming, J. Jeuring and E. Meijer, Eds. Springer Verlag, LNCS 925, 1995, pp. 53-96.

\[R5RS\] R. Kelsey, W. Clinger, J. Rees (eds.), Revised5 Report on the Algorithmic Language Scheme. Higher-Order and Symbolic Computation, Vol. 11, No. 1, September, 1998 and ACM SIGPLAN Notices, Vol. 33, No. 9, October, 1998. \
\<#link("http://www.schemers.org/Documents/Standards/R5RS/")\>

\[SSAX\] Oleg Kiselyov. Functional XML parsing framework: SAX/DOM and SXML parsers with support for XML Namespaces and validation. September 5, 2001. \
\<#link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[xml.html\#XML-parser]\>（已收入本文集的《XML 与 Scheme》）

\[SXML-short-paper\] Oleg Kiselyov. XML and Scheme. An introduction to SXML and SXPath; illustration of SXPath expressiveness and comparison with XPath. September 17, 2000. \
\<#link("https://okmij.org/ftp/Scheme/SXML-short-paper.html")[Scheme/SXML-short-paper.html]\>（已收入本文集的《XML 与 Scheme：一个微型报告》）

\[Parent-pointers\] Oleg Kiselyov. On parent pointers in SXML trees. February 12, 2003. \
\<#link("https://okmij.org/ftp/Scheme/xml.html#parent-ptr")[Scheme/xml.html\#parent-ptr]\>（已收入本文集的《XML 与 Scheme》）

\[Lisovsky\] Kirill Lisovsky. Case sensitivity of Scheme systems. \
\<#link("http://www.metapaper.net/lisovsky/scheme/casesens/index.html")\>

\[Lisovsky-NS\] Kirill Lisovsky. Namespaces in XML and SXML. \
\<#link("http://www.metapaper.net/lisovsky/xml/ns/")\>

\[SXML-NS\] Namespaces in SXML and (S)XPath. SSAX-SXML 邮件列表上的讨论帖，2002 年 5 月 28 日与 2002 年 6 月 7 日。

\[Annotations\] An alternative syntax for aux-list. SSAX-SXML 邮件列表上的讨论帖，2004 年 1 月 5–14 日。

\[DOM\] World Wide Web Consortium. Document Object Model (DOM) Level 1 Specification. W3C Recommendation. \
\<#link("http://www.w3.org/TR/REC-DOM-Level-1")\>

\[XML\] World Wide Web Consortium. Extensible Markup Language (XML) 1.0 (Second Edition). W3C Recommendation. October 6, 2000. \
\<#link("http://www.w3.org/TR/REC-xml")\>

\[XML Infoset\] World Wide Web Consortium. XML Information Set. W3C Recommendation. 24 October 2001. \
\<#link("http://www.w3.org/TR/xml-infoset")\>

\[XML-Namespaces\] World Wide Web Consortium. Namespaces in XML. W3C Recommendation. January 14, 1999. \
\<#link("http://www.w3.org/TR/REC-xml-names/")\>

\[XPath\] World Wide Web Consortium. XML Path Language (XPath). Version 1.0. W3C Recommendation. November 16, 1999. \
\<#link("http://www.w3.org/TR/xpath")\>

== 与上一版相比的改动

根据 Matthias Radestock 的建议，`<aux-list>` 改名为 `<annotations>`，`<aux-node>` 改名为 `<annotation>`。原先叫作 `<attribute-list>` 的东西，现在叫 `<annot-attributes>`。

Jim Bender 建议在 `<PI>` 节点中也容许标注，比如用来记录处理指令在文档源文件中的位置。

我们增加了对单个属性上的标注以及对 `<TOP>` 的标注的详细讨论。

我们引入了带标签的集合的记法 #sx-ob#sx-sym("a") `<B>` `<C>` #sx-cb，以便精确规定 `<annot-attributes>` 和 `<annotations>` 的语法。

以前，SXML 这样定义属性表和 aux-list：

```
         [3]  <attributes-list> ::= ( @ <attribute>* )
         [15] <aux-list> ::= ( @@ <namespaces>? <aux-node>* )
```

两种表看起来很像，都是带标签的关联表。属性表用特殊符号 `@` 作标签，aux-list 用特殊符号 `@@` 作标签。两种表都是其父 SXML 元素的“非正规”子节点。两种表都是可选的。aux-list 含有“辅助”关联，比如有关原始命名空间前缀的信息，或者指向父 SXML 元素的指针。下面是一个既有属性表又有 aux-list 的 SXML 元素的例子：

```scheme
         (tag (@ (attr "val")) (@@ (*parent* val)) kid1 kid2)
```

在规范化的 SXML（2NF）中，两种表都必须出现，并且要在元素的子节点中按正确的次序出现。空属性表必须写成 `(@)`，空 aux-list 必须写成 `(@@)`。

在本版中，`<attributes-list>` 改名为 `<annot-attributes>`，`<aux-list>` 改名为 `<annotations>`。`<annot-attributes>` 和 `<annotations>` 都用同一个符号 `@` 作标签。标注不能再出现在元素的子节点中间，而只能出现在 `<annot-attributes>` 里面和顶层。前面的例子现在写成这样：

```scheme
         (tag (@ (attr "val") (@ (*parent* val))) kid1 kid2)
```

新的标注格式使不需要标注时更容易跳过它们。如果某个 SXML 应用程序只按名字查找属性，语法上的这一变化对它是透明的。标注节点在 SXPath 中是透明的，这正是用同一个符号 `@` 来标记 `<annot-attributes>` 和 `<annotations>` 的一个理由。关于这一点的详细讨论见 \[Annotations\]。现有的 SXML 处理代码看来大多不会受这一变化的影响。把标注放在 `<annot-attributes>` 里面，似乎让 SXSLT 遍历时处理标注更为容易。实际上，这正是改变语法的最初动机。

对大多数元素都既没有标注也没有属性的文档来说，新格式让 SXML 更省空间。的确，一个没有属性和标注的 SXML 节点，以前的 3NF 形式是

```scheme
         (tag (@) (@@) data)
```

现在同一个节点写成 `(tag (@) data)`。

详细的讨论见 \[Annotations\]。

以前，标注在 3NF 中是必备的。节点如果没有标注，它的 aux-list 必须写成 `(@@)`。aux-list 必须出现在固定的位置，即作为 SXML 元素节点的第三个成员，这样不用额外的测试，就能轻易找到节点真正的子节点。在 SXML 的本版中，`<annotations>` 包含在 `<annot-attributes>` 里面。属性表被看作无序的，通常借助 `assq` 来处理。为标注规定固定位置，或者在 3NF 中把标注定为必备，似乎都不再合理，也不会明显加快 SXML 的处理。因此，如果元素没有标注，就没有 `<annotations>`。如果元素也没有属性，在 2NF 及更高的范式中仍必须有空的 `annot-attributes` 表 `(@)`。
