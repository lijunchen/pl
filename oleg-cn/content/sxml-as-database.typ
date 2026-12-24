#import "../common.typ": *

= 用 S 表达式文件作关系数据库 <oleg-sxml-as-database>

#note[原文：#link("https://okmij.org/ftp/Scheme/SXML-as-database.txt")[Re: s-expressions as a file format?]，2001 年 8 月 29 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#SXML-as-database")[SXML as a normalized database]（已收入本文集的《XML 与 Scheme》）。]

以 S 表达式为基础的文件，不仅便于编写网页，还可以用来构建 XML 文档。下面是一个并非杜撰、也不那么平凡的例子。把“`<tag>data</tag>`”转换成 `(tag "data")`，或者反过来，都很简单，SSAX 解析器和 SXML 处理工具都能轻松做到。然而，把#emph[关系型]的数据源导出为 XML，往往会遇到阻抗失配，因为 XML 天生是层次数据库。下面举一个例子，从 S 表达式生成 XML 需要用到反规范化、“表的连接”和三阶标签。结果表明，S 表达式格式不仅更容易理解，更能说明问题，而且更简洁，只有四分之一大小。

背景是这样的：DISA（www.disa.mil）负责为国防部门维护 XML 注册库。注册库接受 XML 格式的提交，即由 DTD/Schema 文档、文字说明、样例代码等组成的集合。每个提交的包都必须有 `Manifest.xml` 文件，描述所提交的所有文档，以及每个元素（“标签”）和它的属性。

下面是有代表性的样例，描述了一个示例 XML 文档、一个元素和该元素的一个属性。这些 XML 片段不是开玩笑：`Manifest.xml` 真的必须写成这个样子。顺便说一句，我不在 DISA 工作，`Manifest.xml` 的格式也不是我的主意。片段取自真实的清单 #link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/Manifest.xml")，为简短起见作了删节。它们看上去依然很丑，我为此表示歉意。我们很快就会看到，怎样以简洁悦目的方式来表示这段丑陋的代码。

对样例 XML 文档的描述：

```xml
<AddTransaction><EffectiveDate>27 February 2001</EffectiveDate>
<Definition>OMF Example: METAR/SYNOP/SPECI</Definition>
<Namespace>MET</Namespace>
<InformationResourceName>OMF-sample.xml</InformationResourceName>
<InformationResourceVersion>OMF2.2</InformationResourceVersion>
<InformationResourceTypeXMLSample><InformationResourceLocation>OMF-sample.xml</InformationResourceLocation>
<Relationships><DescribedBy><Namespace>MET</Namespace>
<InformationResourceName>OMF-SYNOP.html</InformationResourceName>
<InformationResourceVersion>OMF2.2</InformationResourceVersion>
</DescribedBy>
</Relationships>
</InformationResourceTypeXMLSample>
</AddTransaction>
```

对所提交的集合中一个 XML 元素（元素 `BTSC`）的描述：

```xml
<AddTransaction><EffectiveDate>12 April 2000</EffectiveDate>
<Definition>an observation report on temperature, salinity and
currents at one particular location on the ocean surface, or in
subsurface layers</Definition>
<Namespace>MET</Namespace>
<InformationResourceName>BTSC</InformationResourceName>
<InformationResourceVersion>OMF4.1</InformationResourceVersion>
<InformationResourceTypeXMLElement><DataTypeContainer><Contains><Namespace>MET</Namespace>
<Contains><Namespace>MET</Namespace>
<InformationResourceName>BTLEVELS</InformationResourceName>
<InformationResourceVersion>OMF4.1</InformationResourceVersion>
</Contains>
</DataTypeContainer>
<Relationships><IsQualifiedByAttribute><Namespace>MET</Namespace>
<InformationResourceName>TStamp</InformationResourceName>
<InformationResourceVersion>OMF4.1</InformationResourceVersion>
</IsQualifiedByAttribute>
<IsQualifiedByAttribute><Namespace>MET</Namespace>
<InformationResourceName>Depth</InformationResourceName>
<InformationResourceVersion>OMF4.1</InformationResourceVersion>
</IsQualifiedByAttribute>
<DescribedBy><Namespace>MET</Namespace>
<InformationResourceName>OMF-BATHY.html</InformationResourceName>
<InformationResourceVersion>OMF1.4</InformationResourceVersion>
</DescribedBy>
</Relationships>
</InformationResourceTypeXMLElement>
</AddTransaction>
```

对标注 `BTSC` 元素的一个属性（`TStamp`）的描述：

```xml
<AddTransaction><EffectiveDate>12 April 2000</EffectiveDate>
<Definition>Time Stamp</Definition>
<Namespace>MET</Namespace>
<InformationResourceName>TStamp</InformationResourceName>
<InformationResourceVersion>OMF4.1</InformationResourceVersion>
<InformationResourceTypeXMLAttribute><DataTypeInteger><IntegerLength>10</IntegerLength>
<IntegerUnitMeasure>second</IntegerUnitMeasure>
</DataTypeInteger>
<Relationships><DescribedBy><Namespace>MET</Namespace>
<InformationResourceName>OMF.html</InformationResourceName>
<InformationResourceVersion>OMF2.2</InformationResourceVersion>
</DescribedBy>
</Relationships>
</InformationResourceTypeXMLAttribute>
</AddTransaction>
```

分析 DISA 的文档及其样例代码，可以看出 `Manifest.xml` 文件是资源的集合，这些资源以特定的方式得到描述，并且可以相互关联。那么，把这种表示明确地写出来，似乎就顺理成章了。下面的片段取自文件 `Manifest.scm`（#link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/XML/Manifest.scm")），它对应的内容包括并多于上面的 XML 片段。

```scheme
   (Resource "OMF.html"
             "Weather Observation Definition Format (OMF) Document"
             "10 March 2000" "2.2")
   (DescribeDoc "OMF.html")

   (Resource "OMF-SYNOP.html"
             "Surface Weather Reports from land and sea stations"
             "12 April 2000" "2.2")
   (DescribeDoc "OMF-SYNOP.html")


   (Resource "BTSC" "an observation report on temperature, salinity
and currents at one particular location on the ocean surface, or
in subsurface layers" "12 April 2000" "4.1")
   (Resource "BTID" "identification and position data, which
constitute Section 1 of FM 62 - 64." "12 April 2000" "4.1")
   (Resource "BTLEVELS" "a sequence of BTLEVEL elements for each
particular (sub)surface level described in a whole BTSC report"
"12 April 2000" "4.1")


   (XMLElement "BTSC" (DTContainer "BTID" "BTCODE" "BTLEVELS")
               "OMF-BATHY.html"
               (Attlist "TStamp" "LatLon" "BId" "SName" "Title" "Depth"))

   (XMLElement "BTID" (DTString 40) "OMF-BATHY.html"
               (Attlist "DZ" "Rec" "WS" "Curr-s" "Curr-d" "AV-T" "AV-Sal"
                        "AV-Curr" "Sal"))


   (Resource "TD" "The dew-point temperature" "12 April 2000" "4.1")
   (Resource "TRange" "Time Interval" "12 April 2000" "4.1")
   (Resource "TStamp" "Time Stamp" "12 April 2000" "4.1")

   (XMLAttr "TD" (DTFloat 6 2 "deg C") #f "OMF-SYNOP.html")
   (XMLAttr "TRange" (DTString 30) #f "OMF.html")
   (XMLAttr "TStamp" (DTInt 10 "second") #f "OMF.html")
```

元素 `Resource` 描述一个资源：它的名字、说明、修改日期和版本。在整个 DISA 库中，资源以名字、命名空间标识和版本来引用。在同一份清单文档中，命名空间标识必须相同，版本字符串也应当相同。因此，只用名字就可以引用资源。

更仔细地看看两个 S 表达式：

```scheme
(Resource "OMF-SYNOP.html"
          "Surface Weather Reports from land and sea stations"
          "12 April 2000" "2.2")
(DescribeDoc "OMF-SYNOP.html")
```

如果在 `Manifest.xml` 中搜索“`<Resource>`”或“`<DescribeDoc>`”标签，两个都找不到。S 表达式 `Resource` 只是声明一个资源，并充当其属性的容器。在变换成 XML 的过程中，标签 `Resource` 展开为空，如下面的样式表（改写）规则所示：

```scheme
(Resource
 . ,(lambda (tag name title date version)
      '()))                ; 空展开
```

描述资源的方式因类型而异。例如，

```scheme
(DescribeDoc "OMF-SYNOP.html")
```

表明 `"OMF-SYNOP.html"` 是文本文档。下面是 `DescribeDoc` 的样式表规则：

```scheme
(DescribeDoc       ; 描述文档资源
 . ,(lambda (tag name)
      (generate-XML
       `(AddTransaction
         (Resource-descr ,name)
         (InformationResourceTypeDocument
          (InformationResourceLocation ,name)
          )))
      ))
```

这条规则把 `DescribeDoc` 展开成一组 DISA 元素（如 `InformationResourceTypeDocument`，它们以名字冗长笨拙而著称），以及 `(Resource-descr "OMF-SYNOP.html")`。在第二遍中，样式表变换器将按下面的规则展开 `Resource-descr`：

```scheme
; 找到具名资源，展开成它的完整描述。
; 我们在版本字符串前面加上字符串 OMF，使资源引用
; 在 MET 命名空间中为 OMF 所独有。
(Resource-descr
 . ,(lambda (tag name)
      (let-values* (((name title date version)
                    (lookup-res name)))
        (generate-XML
         (list
          (list 'EffectiveDate date)
          (list 'Definition title)
          '(Namespace "MET")
          (list 'InformationResourceName name)
          (list 'InformationResourceVersion "OMF" version))))))
```

最终的结果，就是本文开头那种难读的 XML 片段。展开 `(Resource-descr "OMF-SYNOP.html")` 时，会在 `Manifest.scm` 中扫描 `(Resource "OMF-SYNOP.html" ...)`，用它的属性生成相应的资源描述。用数据库的术语说，展开 `(DescribeDoc "OMF-SYNOP.html")` 涉及两个表的连接。标签 `InformationResourceName` 是 DISA 的基本标签。标签 `Resource-descr` 的展开结果含有 `InformationResourceName`，因此是二阶标签。于是，标签 `DescribeDoc` 就是三阶标签。

`XMLElement` 的展开与此颇为相似。它的样式表规则是：

```scheme
(XMLElement        ; 描述 XML 元素
 . ,(lambda (tag name content descr-by . attlist)
      (generate-XML
       `(AddTransaction
         (Resource-descr ,name)
         (InformationResourceTypeXMLElement
          ,content
          (Relationships
           ,@attlist
           (DescribedBy
            (Resource-ref ,descr-by))
           ))))))
```

样式表应用器，即 SXML 变换器，是应用序的求值器。也就是说，到了即将展开表达式

```scheme
(XMLElement "BTSC" (DTContainer "BTID" "BTCODE" "BTLEVELS")
            "OMF-BATHY.html"
            (Attlist "TStamp" "LatLon" "BId" "SName" "Title" "Depth"))
```

中的 `XMLElement` 时，嵌套的 S 表达式 `(Attlist "TStamp" "LatLon" "BId" "SName" "Title" "Depth")` 已经由下面的规则处理过了：

```scheme
(Attlist
  . ,(lambda (tag . attr-names)
   (map (lambda (attr-name)
          (list 'IsQualifiedByAttribute
                (list 'Resource-ref attr-name)))
   attr-names)))
```

二阶标签 `Resource-ref` 将在递归调用 `generate-XML` 时处理。结果就是本文开头的 XML 片段，其中的资源引用采用 DISA 格式。

`Manifest.scm` 中那组 `(Resource ...)` S 表达式，表示一个嵌入的（关系）表。在变换过程中，这个表与其他表连接，产生最终的 XML 文档（而这份文档到了 DISA，又会经过解析和规范化，存入一组 Oracle 表）。

依我之见，`Manifest.scm` 以更可读、更好懂的方式描述了 OMF 资源的集合。比较一下 `Manifest.scm` 和 `Manifest.xml` 的文件大小，很有启发：

- `Manifest.scm`：25831 字节（其中 9220 字节是变换样式表及有关代码）
- `Manifest.xml`：90377 字节

OMF XML 格式已经提交给 DISA，`Manifest.scm` 是提交内容的一部分。可以用 #link("http://diides.ncr.disa.mil/xmlreg/user/search.cfm?adv=yes") 上的表单搜索“OMF”或“Manifest.scm”。确切地说，`Manifest.scm` 的 URL 是

#link("http://diides.ncr.disa.mil/xmlreg/package_docs/Public/MET/OMF_package/997725059053/Manifest.scm")

（执行到 XML 的变换的）样式表在 `Manifest.scm` 的末尾。没错，disa.mil 域中有 Scheme 代码……

Ray Blaak 写道：

#quote(block: true)[
我建议：

```scheme
(Date-Revision (year 2001) (month 08) (day 14))
(Date-Creation (year 2001) (month 04) (day 16))
(keywords "XML" "GRIB" "grid" "WMO" "FM92")
```

这样，客户端的处理就既简单又稳健了。
]

好主意，谢谢。S 表达式的表达力和威力的确极大，我还在不断地发现。
