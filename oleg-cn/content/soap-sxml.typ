#import "../common.typ": *

= SOAP 1.2 并不要求 XML <oleg-soap-sxml>

#note[原文：#link("https://okmij.org/ftp/Scheme/soap-sxml.txt")[SOAP 1.2]，2003 年 5 月 26 日发布在 ssax-sxml 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Scheme/xml.html#SOAP-SXML")[SOAP 1.2 and SXML]（已收入本文集的《XML 与 Scheme》）。]

两周前，SOAP 1.2（以前称为 XML 协议）成为 W3C 提议推荐标准。SOAP 1.2 与 SOAP 1.1 和 XML-RPC 很不相同。特别是，“SOAP”这个名字不再是缩写（大概因为它并不简单，也绝非对象所专有）。#footnote[译注　SOAP 原是 Simple Object Access Protocol（简单对象访问协议）的缩写。]SOAP 1.2 最有意思的部分，是它允许 SXML（S 表达式）消息系统声称符合 SOAP 1.2。的确，SOAP #emph[不]要求 XML！

推荐标准的规范性部分是第 1 部分“消息框架”：#link("http://www.w3.org/TR/soap12-part1/")。第 2 部分“附加内容”以举例的方式，指导人们定义自己的特性、消息交换模式和协议绑定：#link("http://www.w3.org/TR/soap12-part2/")。

SOAP 1.2 第 1 部分（规范性的）第 1.3 节说：

#quote(block: true)[
SOAP 消息规定为 XML 信息集［XML InfoSet］。本文档中的所有 SOAP 消息示例都以 XML 1.0［XML 1.0］语法给出，但在节点之间传输 SOAP 消息时，*可以*使用其他表示（见第 4 节“SOAP 协议绑定框架”）。

……

4.2 绑定框架

如第 5 节“SOAP 消息构造”所述，每个 SOAP 消息都规定为一个 XML 信息集，它由文档信息项组成，该信息项恰有一个子项：SOAP Envelope 元素信息项。因此，绑定在传输消息时最低限度的责任，是规定用什么手段把 SOAP 消息信息集传送到接收方 SOAP 节点并由那里的绑定重建出来，以及规定怎样利用底层协议的设施来传输信封。

绑定框架并不要求每个绑定都使用 XML 1.0［XML 1.0］序列化作为 XML 信息集“在线路上”的表示；适当时可以使用压缩的、加密的、分段的表示等。如果绑定使用 XML 信息集的 XML 1.0 序列化，则*可以*强制要求使用特定的字符编码或一组编码。
]

换句话说，W3C 明确地让应用程序来选择 XML 信息集在线路上的适当表示。S 表达式是 XML 信息集的一种实现。因此，用 SXML 来序列化 SOAP 消息是明确允许的。的确，有理由把 S 表达式说成 XML 信息集的“压缩表示”。

SOAP 1.2 的符合性要求并不严格：

#quote(block: true)[
实现要声称符合 SOAP 1.2 规范，*必须*正确地实现 SOAP 1.2 规范第 1 部分（本文档）中与所执行的活动有关的所有强制性（“必须”）要求。注意，并不强求实现去实现所有［原文如此！］的强制性要求。例如，从不发送 SOAP 头部块的专用实现，只要正确地实现了与它确实发送的消息有关的强制性要求，就可以声称符合规范。
]

此外，SOAP 请求正文的处理完全由应用程序决定：

#quote(block: true)[
2.5 SOAP 正文的结构和解释

SOAP 最终接收方*必须*正确地处理 SOAP 正文的直接子项（见 5.3“SOAP 正文”）。不过，除了 SOAP 错误（见 5.4“SOAP 错误”）之外，本规范第 1 部分（本文档）不对这些元素规定特定的结构或解释，也不提供标准的手段来规定所要作的处理。
]

应当指出，特定的 SOAP 头部和 SOAP Body 元素的特定子元素，可以使用自己的编码（序列化），只要用适当的 `encodingStyle` 属性注明。例如，下面的消息（仿照 SOAP 推荐标准第 1 部分的例 1）符合 SOAP 1.2：

```xml
<env:Envelope xmlns:env="http://www.w3.org/2003/05/soap-envelope">
 <env:Header>
  <n:alertcontrol xmlns:n="http://example.org/alertcontrol"
     env:encodingStyle="uri:s-expression">
     (priority 1)
     (expires (from "2001-06-22T14:00") (to "2001-06-22T14:05"))
  </n:alertcontrol>
 </env:Header>
 <env:Body>
  <alert env:encodingStyle="uri:s-expression">
   (msg "Pick up Mary at school at 2pm")
  </alert>
 </env:Body>
</env:Envelope>
```

SOAP 1.2 第 2 部分除其他内容外，还描述了 SOAP 1.2 到 HTTP 的绑定。该文档特别说明：“SOAP HTTP 绑定是可选的，*不要求* SOAP 节点实现它。SOAP 1.2 规范不排除开发到 HTTP 的其他绑定，或到其他协议的绑定。”即使是所描述的那个绑定，也这样说：

#quote(block: true)[
7.1.4 HTTP 媒体类型

本绑定的符合规范的实现：

+ *必须*能够发送和接收以媒体类型“application/soap+xml”序列化的消息，该类型的正确用法和参数见附录 A“application/soap+xml 媒体类型”。
+ *可以*使用其他媒体类型发送请求和响应，只要这种媒体类型至少能传送 SOAP XML 信息集。
+ 发送请求时，*可以*提供 HTTP Accept 头部字段。这个头部字段：
  - *应当*表明至少能够接受“application/soap+xml”；
  - *可以*另外表明愿意接受满足上述第 2 条的其他媒体类型。
]

也就是说，就连这个示例性的 HTTP 绑定，也明确地允许用其他方式来序列化 XML 信息集。例如，可以使用 MIME 类型 `text/x-sxml`。这个绑定的符合规范的服务器实现，可以既接受 XML 的 SOAP 消息，也接受 SXML 的 SOAP 消息。如果客户端没有表明愿意接受 `text/x-sxml`，服务器只需发送一条 XML 的 SOAP 错误消息。这种情景完全符合 SOAP 1.2 和 SOAP 1.2 HTTP 绑定。
