#import "../common.typ": *

= 分层的输入输出 <oleg-layered-io>

#note[原文：#link("https://okmij.org/ftp/layered-io.txt")[Layered I/O]，2004 年 9 月 14 日发布在 haskell-cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Communications.html#cpp.advio")[Advanced i/o, Networking, and Arithmetic Compression classlib]（已收入本文集的《通信》）。]

……

关键的特性是分层的（或者说可堆叠的）输入输出。下面附上一封说明理由的信，是我两年前为 Haskell-Cafe 写的，但不知怎么没有发出去。这个雄心勃勃的提案的早期草稿，以 Scheme 为背景，见 #link("https://okmij.org/ftp/Scheme/io.txt")（已收入本文集的《输入输出框架提案》）。

后来还有更完善的草稿，甚至还有原型实现。可惜，一旦看清这些想法行得通，动力也就消散了。

关于国际化输入输出的讨论，突出了对通用叠加流的需要。我们应当能够把处理层放到句柄上，把它剥下来，再放上另一层。这些层可以作字符编码，可以作子范围限定（把流限制为指定数目的基本单位），可以作 base64 及其他解码，可以收集和验证签名，等等。

处理网络服务器的响应，就说明确实需要这种叠加的处理。假定我们已经与网络服务器建立了连接，发送了 GET 或 POST 请求，现在正在读取响应。它的开头如下：

```
HTTP/1.1 200 Have it
Content-type: text/plain; charset=iso-2022-jp
Content-length: 12345
Date: Tuesday, August 13, 2002
<空行>
```

要读取响应行和内容头部，流必须采用 ASCII、Latin-1 或 UTF-8 编码（不论当前的区域设置是什么）。消息的正文以 iso-2022-jp 编码，这种编码可能与当前的区域设置毫不相干。而且，许多字符编码无法可靠地自动检测。因此，读完头部之后，必须强行把流设置成 iso-2022-jp 编码。ISO-2022-JP 是日文字符的编码［#link("http://www.faqs.org/rfcs/rfc1554.html")］，是一种变长的、有状态的编码：日文专用编码的开始由 `\e$B` 标明，此后读取者应当从输入流中读取#emph[两个八位组]（并原样传给应用程序）。服务器已经表明，它发送 12345 个#emph[八位组]的数据。由于编码是变长的，我们一时说不出将读到多少个#emph[字符]的数据。然而，我们绝不能试图去读第 12346 个八位组：HTTP/1.1 连接一般是持久的，我们不能读取多于所发送的数据，否则就会死锁。因此，流必须既能给出日文字符，又能数出八位组。一般来说，HTTP 流在数据的末尾不会给出 EOF。

麻烦还不止于此。假定网络服务器的答复是：

```
Content-type: text/plain; charset=iso-2022-jp
Content-transfer-encoding: chunked
```

我们就应当预期读到一连串如下格式的块：

```
<length> CRLF <body> CRLF
```

其中 `<length>` 是十六进制数，`<body>` 按 Content-type 中所标明的方式编码。因此，读完头部之后，应当让流保持 ASCII 模式，以便读取 `<length>` 字段。然后，应当把编码切换为 ISO-2022-JP。消费了 `<length>` 个八位组之后，应当把流切换回 ASCII，核实末尾的 CRLF，再读取下一块的 `<length>`。ISO-2022-JP 编码有状态，而且是宽编码（一个字符由几个八位组构成）。很可能有某个宽字符跨越两个块：字符的一个八位组在一块中，其余的八位组在下一块中。因此，从 ISO-2022-JP 编码切换到 ASCII 再切换回来时，必须保留编码的状态。

事情还没有完。网络服务器还可能发来多部分的答复：一个多部分 MIME 实体，由若干个 MIME 实体组成，每个都有自己的编码和传输方式。这些编码都与当前的区域设置毫不相干。因此，我们可能需要多次来回切换编码。

如果能在流上叠加不同的处理层，这种复杂的流解码起来就容易多了。我们从 TCP 句柄开始，叠加 ASCII 流来读取头部，然后叠加一个流，它读取指定数目的单位（读够之后就返回 EOF）。在后者之上，放置 ISO-2022-JP 解码器。或者，我们选择 base64 解码器，在上面叠加 PKCS7 签名实体的解码器和签名验证层。

OpenSSL 是提供 I/O 叠加和流复合的一个软件包。在那个领域中，叠加解析器、编码器和散列累加器很常见。我用两种语言实现过这样的机制，例如在原始流上叠加带字节序的流，再叠加位流和算术压缩流。在函数式的世界里，Ensemble 系统（Liu, Kreitz, et al.）［#link("http://citeseer.ist.psu.edu/liu99building.html")］支持这种可堆叠的 I/O。

使用叠加的流时应当记住，所有的层都是同步的。如果写了

```haskell
let iso2022_stream = makeiso2022 hFile
in body
```

那么在 `body` 中，原始的 `hFile` 仍然可用。不加区别地用 `hFile` 和 `iso2022_stream` 读取流，肯定会造成大混乱。Clean 的唯一类型是防范这种错误的出色特性。

如果使用的是 TIFFreader 或 PNG 读取器，而不是 ISO-2022-JP，道理也完全一样。
