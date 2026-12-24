#import "../common.typ": *

= 有类型的 SXML：把 Haskell 用作标记语言 <oleg-typed-sxml>

#note[原文：#link("https://okmij.org/ftp/Haskell/Typed-SXML.txt")[Typed SXML] 与 #link("https://okmij.org/ftp/Haskell/HSXML/Description.txt")[Haskell as a markup language]。前者于 2006 年 12 月 18 日发布在 SSAX-SXML 邮件列表上，2011 年 7 月更新过链接；后者是 HSXML 软件包的说明。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#typed-SXML")[HSXML: Typed SXML]（已收入本文集的《XML 与 Scheme》）。]

== 有类型的 SXML

SXML 把半结构化数据（XML 信息集）表示为 Scheme 的树，或者说，表示为 Scheme 代码。所以，对 SXML 文档既可以遍历，也可以求值。无论哪种操作，结果都可以是查询到的值的表、变换后的 SXML 文档，或者一组字符串，即文档渲染成 HTML、XML、LaTeX、Wiki 等格式的样子。

迄今为止，这些处理全都是无类型的。在有类型的环境里，SXML 以及上述变换能实现到什么程度？除了类型系统十分先进的实验性系统之外，到底有没有可能实现？有类型的 SXML 处理会给程序员带来多少麻烦，要写多少类型标注？类型推断（如果真能做到）和类型检查要花多长时间？有类型的 SXML 处理能带来哪些静态保证，它们值不值得多费这番工夫？这些都是有意思的问题。

本文报告用 Haskell 做的几个实验，来回答这些问题。结论是：现成的 Haskell 就能用符合 SXML 的语法表示半结构化数据，“标签”的集合可以扩展，内容模型的限制可以静态地强制执行。查询、变换，以及精细地渲染成 HTML 和 XML，都能做到。用 HSXML 编写（目前为止是中等复杂的）网页的经验表明，有类型的 SXML 是可以实际使用的。

把类似 XML 的文档表示为有类型的数据结构或 Haskell 代码，好处是能静态地拒绝坏文档——不仅包括含有未声明标签的文档，还包括元素出现在错误上下文中的文档。以类似 HTML 的 HSXML 为例，在 P 元素中含有 H1 的文档会判为无效而遭拒绝。任何 HSXML 变换都不可能引入嵌套的 Hn 或 P 元素，否则代码就会因类型错误而无法编译。因此，生成的 XML 或 HTML 文档不仅是格式良好的，还满足一些有效性约束。HTML/XML DTD 的许多（全部？）内容模型约束，都可以用类型来表达，因而可以强制执行。类型还能指导查询、变换和渲染，使它们对上下文敏感。例如，`br` 在元素内容和属性内容中都可以出现，但渲染方式不同，在后一种情形下可以渲染成换行符。用 Haskell 来规定这些上下文敏感的变换，看来更容易。表达力这么强的类型，也是可以推断的。其实大多数情形根本不需要类型标注，在余下的少数情形中，“标注”采取特殊的顶层项的形式，如 `as_block`。用 GHC(i) 做类型推断和类型检查确实要花时间（比如，中等复杂的 HSXML 页面要 15 秒，通常约 3 秒），不过 HSXML 变换代码运行起来很快。GHC 从来没有为编译速度优化过，总的来说相当慢。

静态类型并不妨碍可扩展性。HSXML 库的用户随时可以定义新的“标签”、新的变换规则和新的上下文。静态类型也不限制变换的复杂程度。同一个文档可以按前序、后序、累积或其他方式处理，甚至可以在同一次变换中混用。文档既可以用纯函数处理，也可以用单子动作处理，包括 IO 动作。在后一种情形下，我们可以比如说一边生成 HTML 文档，一边验证其中的 URL。

完整的代码见

#link("https://okmij.org/ftp/Haskell/HSXML/")

除非另有说明，本文提到的文件都在上述目录中。

下面是第一个 HSXML 例子，受 Haskell.org 网站启发：

```haskell
(document
 (head
  [title "Haskell" longdash "HaskellWiki"]
  [meta_tag [description "All about the language" br "Haskell"]])
(body
 [h1 "Haskell"]
 [div (attr [title "titleline"])
  [p
   [[a (attr [href (FileURL "/haskellwiki/Image:Haskelllogo.jpg")])
     "Haskell" br "A <purely functional> language"]]
   br
  ]
  [p "Haskell is a general purpose,"
   [[em [[strong "purely"]] "functional"]] "programming language"]]))
```

顺便说一句，它也是有效的 SXML，可以当作 SXML 来处理，例如渲染成 HTML。相应的 Scheme 代码在文件 `sample1c.scm` 中，可以与 Haskell 代码 `sample1c.hs` 对照。

作为引用起来的 Scheme 表达式（许多 Scheme 系统把方括号当作圆括号，这里就假定如此），上面的文档得到一棵树，即一个异质表，其中又含有别的异质表。作为 Haskell 表达式，这个文档同样求值为一个异质列表，其子项也可能含有异质列表。应当注意，Haskell 的列表是同质的，写作 `[1,2]` 或 `1:2:[]`。令人愉快的是，HSXML 不需要逗号分隔，还允许异质的元素。HSXML 又是有类型的。上面的表达式没有任何类型标注，其类型由编译器推断。把 `sample1c.hs` 装入 GHCi，让它显示表达式的类型，就能看到。

可以看到，`br` 能用在多种上下文中：元素的字符内容和属性的字符内容（后者见 `description`）。但是，如果把属性 `description` 中的 `"Haskell"` 换成 `[[em "Haskell"]]`，就会得到错误：

```
Couldn't match `CT_attr' against `CT_inline'
  Expected type: CT_attr
  Inferred type: CT_inline
```

只有某些东西（例如字符串和 `br`）才能用作属性值。

另一方面，`h1` 元素中的字符串 `"Haskell"` 可以换成 `[[em "Haskell"]]`。然而，如果输入

```haskell
(h1 [[h1 "Haskell"]])
```

就会得到类型错误

```
Couldn't match `CT_inline' against `CT_block'
```

的确，元素 `H1` 不允许出现在 `inline` 上下文中，所以 Hn 元素不能嵌套。

这些有效性错误是在#emph[编译]时发现的，不管编译的是 HSXML 代码，还是把一个 HSXML 表达式变换成另一个的代码。错误在 HSXML 变换开始之前很久就报告出来了，那时还没有产生任何输出。静态验证就是这个意思。HSXML/ 中的变换代码不使用动态类型，也不用变体数据类型来表示元素或属性，所以运行时绝无可能出现模式匹配失败。

上面的 HSXML 数据结构可以作种种变换（例如，提取所有标题、给各节重新编号，等等），也可以渲染成 HTML。结果不难预料：

```html
<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0 Transitional//EN"
 "http://www.w3.org/TR/REC-html40/loose.dtd">
<html><head><title>Haskell&mdash; HaskellWiki</title>
<meta name="description" content="All about the language
Haskell"></head>
<body bgcolor="#FFFFFF"><h1>Haskell</h1>
<div title="titleline"><p><a href="/haskellwiki/Image:Haskelllogo.jpg">Haskell
<br>
A &lt;purely functional&gt; language</a>
<br>
</p>
<p>Haskell is a general purpose, <em><strong>purely</strong> functional</em> programming language</p></div></body></html>
```

在属性的字符内容和元素的字符内容中出现的 BR 元素，确实根据上下文渲染成了不同的样子。

Scheme 与 Haskell 的 SXML 处理有一个小区别，就是对相邻字符串的处理。Haskell 库会在两个相邻的字符串或 `em` 之类的其他行内元素之间插入一个空格。特殊的伪元素 `nosp` 可以抑制这种行为。插入空格的做法借自 LAML，事实证明相当方便。

=== 更复杂的例子

如果 SXML 作为字面量写在 Scheme 代码中，就可以把 Scheme 求值器和准引用当作“宏”机制来用，例如避免重复常见的片段：

```scheme
(define sxml-doc
  (let ((abstr "levels of abstraction")
        (qu (lambda (x) `("`" ,x "'"))))
 `(p "In the words of John Reynolds, a type system is a "
    "syntactic discipline for enforcing " ,abstr ". "
    "By " ,@(qu abstr) " we mean ...")))
```

HSXML 也能做到：

```haskell
-- From http://www.cs.cmu.edu/~rwh/research.htm
what_is_a_type_system = as_block $
    p "In the words of John Reynolds, a type system is a"
      "syntactic discipline for enforcing" abstr dot
      "By" (qu abstr) "we mean the clean separation between conceptually"
      "distinct data objects that may, in a particular program or compiler,"
      "have the same or similar representations."
  where
    dot   = [[tspan nosp "."]]
    abstr = "levels of abstraction"
    qu x  = [[tspan "`" nosp x nosp "'"]]
```

伪元素 `tdiv` 和 `tspan` 可以用来把一组元素拼接到块级或行内上下文中。和前面一样，我们静态地保证上下文有效。文件 `sample-sxml-simple.hs` 讨论了一个更复杂的例子，出自 shelarcy。

以上例子是多阶段重写的简单实例：从一个 SXML 表达式重写到另一个，直到最终渲染。（本网站的）网页制作就涉及许多这样的分阶段重写，见写作库的代码 `SSAX/lib/SXML-to-HTML-ext.scm`（Scheme）和 `HSXML_ext.hs`（Haskell）。

`HSXML-to-RSS.txt` 中所述的代码 `RSS.hs`，演示了对用 HSXML 标记的数据作不平凡的变换，把数据渲染成 HTML 和 RSS/XML。得到的文档与原来的标记结构不同：层次可能压平，一些数据可能在元素之间重新安排。某个标记元素的渲染可以真正做到上下文敏感，例如从父元素中提取数据。此外，创建 RSS 文档还需要“从属的” HTML 渲染。我们还演示了用逐次重写来作标记变换（又名“高阶标签”），以及怎样轻松定义新的标签。

最后，`sample-code.hs` 展示了可扩展性：定义新的元素、新的上下文和新的遍历策略。目标是在 HSXML 文档中包含 Haskell 源代码，正确地渲染它，#emph[并且]渲染它的求值结果。我们真的对 HSXML 文档中引用的代码片段求值。

在许多情形下，要处理的半结构化数据并不是我们自己写成的 Haskell 代码，而是从（远程）客户端收到的数据。借助 hs-plugins，仍然可以把这些数据当作代码，用类型检查来作验证。这是一个有意思的领域，看来可行，值得今后研究。

== 把 Haskell 用作标记语言

用 Haskell 就能简洁地表示半结构化文档及其处理规则。实际上，Haskell 能实现 SXML（ssax.sourceforge.net），包括它的语法和可扩展的“标签”集合。Haskell 还带来静态类型保证的好处，例如禁止 H1 元素出现在其他元素的字符内容中。规定各种前序、后序和上下文敏感的遍历，用 Haskell 似乎比用 Scheme 更简洁。

我们的框架有以下特点。

- 可扩展性：用户可以增添新的“标签”、新的上下文，以及新的变换方式和遍历方式。
- 静态安全：不使用动态类型，也不用变体数据类型来表示元素或属性，所以运行时绝无可能出现模式匹配失败。
- 静态保证：框架静态地确保“块级元素”不会出现在行内（即字符）内容中，字符内容的实体也不会出现在纯元素内容中。框架允许上下文多态：`title` 既可以是块级元素，也可以是属性。生成的 XML 或 HTML 文档不仅格式良好，还满足一些有效性约束。框架中还可以加入更多的有效性约束。
- 遍历灵活：同一个文档可以按前序、后序、累积或其他方式变换，甚至可以在同一次处理中混用。文档既可以用纯函数处理，也可以用单子动作处理，包括 IO 动作。在后一种情形下，我们可以比如说一边生成 HTML 文档，一边验证其中的 URL。“标签”怎样变换，可以取决于变换方式和标签的上下文：例如，同一个表达式 `(title "title")` 既可以作为属性出现，也可以作为元素出现，(X)HTML 序列化器会给出不同的渲染结果。
- 令人愉快的语法，与 SXML 非常相似。可以写 `(p "string" "string1" br "string3")`，没有多余的逗号，也没有其他分散注意力的语法。我们把多变元函数提到了新的层次（双关是有意的）。我们还利用了按实例指定的函数依赖，这项技术非常有用，可惜很少有人用。

框架的开发经过了几次迭代。较早的 2006 年版真的用异质数据结构即 HList 来表示半结构化数据。现在的框架采用“final tagless”方法，与最早的版本颇为相似，那个版本把半结构化数据表示为对渲染单子多态的单子值。不过现在用的不是单子，而是幺半群。确切地说，我们用的是一个幺半群（称为 `MDoc`），它带有注入字符串的操作和定义标记的操作（`emit_elem`、`emit_attr`）。普通的 `String` 就是这种幺半群的一个实例，便于调试。另一个实例是 `(IO ())`，以 `putStr` 为注入字符串的操作；有了它，就能增量地输出标记文档。

`MDoc` 元素在上下文中构造：

```haskell
newtype DC ctx d = DC{unDC :: d}
   deriving (Monoid, MDoc, TextD, StringMonoid)
```

上下文的集合可由用户扩展，其中至少包括标准的 HTML 上下文：行内、块级和属性。创建标记文档时，上下文由外向内传播，由元素决定其子元素的上下文。

本目录中的文件 `HSXML_doc.hs`、`HSXML.hs`、`HSXML_HTML.hs` 和 `Tables.hs` 是框架的完整代码；`sample1c.hs` 是示例代码。最早的、以单子为中心的版本在自成一体的文件 `CSXML.hs` 中。

贯穿全文的例子受 Haskell.org 网站启发：

```haskell
test_haskell =
    (document
     (head
      (title "Haskell" longdash "HaskellWiki")
      (meta_tag (description "All about the language" br "Haskell")))
    (body
     (h1 "Haskell")
     (div (attr (title "titleline"))
      (p
       (a (attr (href (FileURL "/haskellwiki/Image:Haskelllogo.jpg")))
         "Haskell" br "A <purely functional> language")
       br
      )
      (p "Haskell is a general purpose,"
       (em (strong "purely") "functional") "programming language"))))
```

没有逗号，这也许让人觉得惊奇。这段 Haskell 代码看上去与 SXML 一模一样。

标记 `br` 可以用在多种上下文中：元素的字符内容和属性的字符内容（后者见 `description`）。但是，如果把属性 `description` 中的 `"Haskell"` 换成 `(em "Haskell")`，就会得到类型错误：

```
Couldn't match `CT_attr' against `CT_inline'
  Expected type: CT_attr
  Inferred type: CT_inline
```

另一方面，`h1` 元素中的字符串 `"Haskell"` 可以换成 `(em "Haskell")`。如果想嵌套 `h1`

```haskell
(h1 (h1 "Haskell"))
```

就会得到类型错误

```
Couldn't match `CT_inline' against `CT_block'
```

标题不允许出现在 `inline` 上下文中。

`test_haskell` 可以作种种变换（例如，提取所有标题、给各节重新编号，等等），也可以渲染成 HTML。结果不难预料，与上一篇中给出的输出相同。#footnote[译注　原文在这里又完整列出了一遍同样的 HTML 输出，此处从略。]

标记 `title` 既可以是元素，也可以是属性，它在不同的上下文中确实渲染成了不同的样子。

添加新标记很容易。例如，标记 `longdash`、`a` 和 `title` 在基础文件 `HSXML.hs` 中没有定义，我们在 `sample1c.hs` 中这样添加这些“标签”。

长破折号可以出现在元素或属性的字符内容中：

```haskell
longdash :: (MDoc d, Check_ia longdash ct) => DC ct d
longdash = emit_lit "&mdash;"
```

我们把 `longdash` 定义为一个 `StringMonoid`（即带有注入字符串的方法 `emit_lit` 的幺半群），它可以出现在满足类 `Check_ia` 的上下文中（也就是上下文 `CT_inline` 和 `CT_attr`）。

锚是带有属性和行内内容的行内元素：

```haskell
a (DC attrs :: DC CT_block d) body = inline_inline tr mempty body
 where tr (DC body) = cdata_sep $
      DC $ emit_elem "a" (Just attrs) (Just body)
```

推断出的类型

```haskell
a :: (Build (DC CT_inline d) (DC CT_inline d) t, MDoc d) =>
     DC CT_block d -> DC CT_inline d -> t
```

清楚地表明，`a` 只能出现在行内上下文中。函数 `cdata_sep` 把锚文档标为带有文本内容的文档；这样的文档拼接起来时，中间会插入一个空格。

`title` 可以是：

- 块级元素，其内容为 `CT_inline`；
- 属性（因而其内容为 `CT_attr`）。

它的渲染是上下文敏感的：

```haskell
class MkTitle ctx where
    mk_title :: MDoc d => DC CT_inline d -> DC ctx d

instance MkTitle CT_block where
    mk_title (DC body) =
      DC $ emit_elem "title" Nothing (Just body)

instance MkTitle CT_battr where
    mk_title (DC body) = DC $ emit_attr "title" body

title = from_inline mk_title dc_empty
```

看来，许多 SXML 变换（见 SSAX 发行包或 CVS 仓库 ssax.sf.net 的 `examples` 目录）都能用 Haskell 写出来。
