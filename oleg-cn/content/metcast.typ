#import "../common.typ": *

= 通过 HTTP 管道分发气象产品 <oleg-metcast>

#note[原文：#link("https://okmij.org/ftp/JMV-TNG/")[Distributing Weather Products through an HTTP pipe]，作者最后更新于 2004 年 2 月 12 日。]

#strong[概论]

+ 特性
+ Metcast 的“API”
+ Metcast 与 Marimba/Pointcast 的比较
+ Metcast 与 NNTP（网络新闻协议）的比较
+ 推送技术

#link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html")[#strong[Metcast 频道]]

+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#Intro")[引言与概述]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#Request-Delivery")[#emph[事物]的请求与递送]
+ #link("https://okmij.org/ftp/JMV-TNG/Publishing.html")[把产品发布到频道中]
+ #link("https://okmij.org/ftp/JMV-TNG/Publishing.html#Push-Files")[通过 Metcast 频道#emph[上传]文件]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#Compare")[Metcast 频道与类似技术的比较]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#Scenarios")[使用场景]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#MC-TOC")[Metcast 频道的目录]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#Access-Restrictions")[认证与访问限制]
+ #link("https://okmij.org/ftp/JMV-TNG/Channel-adm.html")[Metcast 频道管理协议]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#Implementation")[实现细节]
+ #link("https://okmij.org/ftp/JMV-TNG/Metcast-Channels.html#References")[参考资料]：URL、源代码、可执行程序、文档

#link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html")[#strong[气象观测定义格式（OMF）]]

+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#Introduction")[动机]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#Definition")[OMF 文档的结构]
  + #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#Basic.Attr")[基本属性与元素]
  + #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#Elem.Reports")[`Reports` 元素]
    + #link("https://okmij.org/ftp/JMV-TNG/XML/OMF-SYNOP.html")[`SYN`]：用 `METAR`、`SPECI`、`SYNOP`、`SHIP` 或 `BUOY` 电码编写的陆地或海面天气报告
    + #link("https://okmij.org/ftp/JMV-TNG/XML/OMF-UAR.html")[`UAR` 报告]
    + #link("https://okmij.org/ftp/JMV-TNG/XML/OMF-BATHY.html")[`BTSC` 报告]（深水温度与盐度观测）
+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF-SIGMET.html")[航空器气象警示（SIGMET、AIRMET）]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF-TAF.html")[机场终端区预报（TAF）]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF-MSG.html")[纯文本的 WMO 报文]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#OMF-in-JMV")[为 JMV 对 OMF 文档作后处理]
  + #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#OMF-in-JMV.flight-cat")[计算飞行类别]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#References")[参考文献]
  - #link("https://okmij.org/ftp/JMV-TNG/XML/OMF.html#References.wx-data")[全面天气查询]：用 XSL 样式表重建并呈现 METAR、SPECI、SYNOP 和 TAF 报告

#link("https://okmij.org/ftp/JMV-TNG/XML/MTOC.html")[#strong[Metcast 目录（MTOC）]]

+ 动机与原则
+ 潜在的目录与实际的目录
+ MTOC 文档的结构
+ 基本元素与属性
+ #link("https://okmij.org/ftp/JMV-TNG/XML/CTOC.html")[Metcast 频道目录（CTOC）]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/MTOC-grids.html")[格点产品的 Metcast 目录（MTOC-grids）]
+ #link("https://okmij.org/ftp/JMV-TNG/XML/MTOC.dtd")[MTOC 的 DTD]
+ 示例与样本文档

#link("https://okmij.org/ftp/JMV-TNG/XML/JMGRIB.html")[#strong[联合气象海洋格点段的 XML 标记：JMGRIB]]

#strong[技术规格与说明]

+ #strong[Metcast 协议]
  + #link("https://okmij.org/ftp/JMV-TNG/Met-Cast-HTTP.html")[Metcast 所用的 HTTP]
  + #link("https://okmij.org/ftp/JMV-TNG/Request-Lang.html")[请求语言]
  + #link("https://okmij.org/ftp/JMV-TNG/XML/MTOC.html")[Metcast 目录（MTOC）]
  + #link("https://okmij.org/ftp/JMV-TNG/Authorization.html")[授权与一个信任管理系统]
+ #strong[Metcast 客户端]
  + #link("https://okmij.org/ftp/JMV-TNG/Retriever.html")[Retriever：一个 Metcast 客户端应用程序]
  + #link("https://okmij.org/ftp/JMV-TNG/Helpers.html")[MIME 辅助程序——气象内容消息的解码器]
  + #link("https://okmij.org/ftp/JMV-TNG/Retriever-conf.html")[Retriever 的配置文件]
  + #link("https://okmij.org/ftp/JMV-TNG/Mailcaps.html")[`mailcap`：为 MIME 消息配上辅助程序]
  + #link("https://okmij.org/ftp/JMV-TNG/History-MClient-Lite.html")[穷人的 Metcast 客户端]：把 Web 浏览器当作 Metcast 客户端
  + #link("http://www.metnet.navy.mil/Metcast/Code/fetch-grid.pl")[fetch-grid.pl] 与 #link("http://www.metnet.navy.mil/Metcast/Code/Code/fetch-grid.py")[fetch-grid.py] 脚本
+ #strong[服务器]
  + #link("https://okmij.org/ftp/JMV-TNG/Metcast-Server.html")[Metcast 服务器]
  + #link("https://okmij.org/ftp/JMV-TNG/Metcast-Taker.html")[Metcast Taker]
  + #link("https://okmij.org/ftp/JMV-TNG/Grid-use-cases.html")[Metcast 处理格点数据的用例]
  + #link("https://okmij.org/ftp/JMV-TNG/Grid-demos.html")[Grid Datablade 的现场演示]
+ #link("https://okmij.org/ftp/JMV-TNG/HTTP-Ref.html")[HTTP 1.1 协议简明参考]
+ #link("https://okmij.org/ftp/JMV-TNG/References.html")[参考文献]

#strong[项目的历史]

+ #link("https://okmij.org/ftp/JMV-TNG/MigrationPath.html")[从 JMV 到 Metcast]
+ #link("https://okmij.org/ftp/JMV-TNG/History-JMVTNG-prop.html")[最初的 JMV-TNG 提案]
+ #link("https://okmij.org/ftp/JMV-TNG/History-WebNODDS-prop.html")[最初的 WebNODDS 提案]

#emph[Metcast] 是一个分发气象信息的请求—应答兼订阅（#emph[频道]）系统。

#emph[Metcast] 是 MIME 和 HTTP（SMTP）在气象领域中的#emph[投影]。

#emph[Metcast] 把气象产品打包成 MIME 消息并解释这些消息，依靠一系列现有的标准通信协议和技术来分发、散发、发布和广播它们。

== 概要

Metcast 客户端通过 HTTP 向 Web 服务器提交请求，索取一种或几种产品。Web 服务器把请求转给 Metcast 应用服务器。后者通常藏在防火墙后面。Web 服务器经由一条受信任的连接与 Metcast 服务器通信：防火墙上专门开的一个洞（只对特定的一对主机有效）。这条连接也可以用 `ssh` 或类似的 VPN 技术建立。再说，在防火墙上打洞也并非绝对必要。

产品请求用一门领域专用的请求语言 MBL 来表述。这门语言在精神上与 XML 相似，不过用的是一种缩略的记法，更容易解析。请求语言#strong[不是]通用的查询语言：在请求语言中#emph[不可能]表述 SQL 查询（更不用说 UPDATE 或 DELETE 操作了）。因此，即便 Web 服务器与 Metcast 服务器之间的专用连接被劫持，Metcast 或数据库的完整性也不会受损。不仅如此，由于请求语言与 SQL 相去甚远，数据库查询这部分对客户端是隐藏的。Metcast 客户端不知道服务器用的是哪个数据库，那个数据库的模式是什么——甚至不知道到底有没有用数据库。你可以更换底层的数据库及其格式，而任何 Metcast 客户端都不会察觉。

Metcast 服务器的答复是一条单部分或多部分的消息，取决于请求的产品数目。可以索取大量格点、观测、图像和文本产品。所有这些产品都放在一条（多部分）消息中递送。格点产品用 GRIB 格式发送，图像用 TIFF 或 JPEG，观测数据用 OMF XML。内容附有元数据，说明数据的格式（grib、tiff 等）以及其他属性（例如最后修改的时间戳）。

Metcast 请求可以是有条件的：可以索取在指定时刻之后修改过——即出现在数据库中——的若干产品。服务器的答复中只包含想要的更新（如果有的话）。

== 特性

/ 针对#emph[任何]关注区域、#emph[任何]一组产品提出#emph[临时]请求: 用户可以在地球上划定任何区域，指定自己感兴趣的任何一组产品：各种格点产品、观测报告和预报、卫星图像。NODDS 的用户会觉得宾至如归，因为 Metcast 是 NODDS 的#emph[超集]。\
  如果用户愿意牺牲自行划定区域、自选产品的灵活性，换取查询执行的速度，可以试试预先备好的关注区域请求（又称“缩略图”）。这些预先备好的请求响应最快，因为服务器为相应的答复维护着一个专门的缓存。

/ TCP/IP 协议: 任何 Metcast 客户端都依靠 TCP/IP 协议栈，而这几乎是每个操作系统的标准配置。这让我们不必操心配置、调制解调器脚本、连接服务器、空闲一段时间后拆除连接、重新连接——这一切都由操作系统替我们照管。\
  #emph[只要用户能上网浏览，就能获取 Metcast 的气象产品。]

/ 代理与网关: Metcast 使用与 Web 本身相同的 HTTP 协议，因此可以搭上 Web 庞大基础设施的便车。特别是，气象产品的流量可以经由现有的代理和网关网络传播。网关常用的各种缓存方案，Metcast 也能从中得益。

/ 复制与负载均衡: 有几家商业服务会分析 HTTP 流量的模式，自动进行复制、重定向和动态负载均衡。对 Web 服务器来说，取回一个气象产品与取回一个 HTML 网页看上去毫无二致，所以我们同样可以利用这些复制和负载均衡服务，无须任何额外的编程或配置。

/ 认证与授权: 这项功能 Metcast 同样白白得到。Metcast 可以利用 Web 服务器已有的全部认证机制：按客户端的域名或 IP 地址限制访问；根据 id、口令或其他令牌验证用户；建立安全的传输通道。

/ 用电子邮件递送产品: HTTP 服务器可以#emph[轻而易举地]用电子邮件发送气象产品，因为 HTTP 和电子邮件依靠同一种协议（MIME）来递送丰富的内容。任何符合 MIME 标准的电子邮件客户端都能接收、归档和“查看”（处理）这些数据。编码和压缩的能力也白白得到了：任何合规的电子邮件客户端在把消息呈现给用户或交给辅助程序之前，都会自动、透明地解码经过编码或压缩的消息。详见 MIME 标准 #link("https://okmij.org/ftp/JMV-TNG/References.html#ref-RFC2045")[\[RFC2045\]] 和 HTTP 标准 #link("https://okmij.org/ftp/JMV-TNG/References.html#ref-RFC2068")[\[RFC2068\]] 中对 `transfer-encoding` 头部的讨论。

/ 气象产品的通用解码: 某种类型的气象内容该怎样解码和呈现，由标准的 #link("https://okmij.org/ftp/JMV-TNG/Helpers.html")[`mailcap`] 文件规定。所有电子邮件客户端和 Web 浏览器都用这同一个文件来查明怎样处理收到的某种 MIME 类型的消息。因此，一个气象产品#emph[无论]以何种方式发送或接收——通过电子邮件，由 Web 浏览器从 Web 服务器取得，由 Metcast `retriever` 从 Web 服务器取得，由 `receiver` 从舰队 `broadcaster` 接收，或者其他任何组合——都以完全相同的方式处理和查看。

/ 气象产品的广播: 也顺理成章，无须额外的功夫。要广播一组产品，只需启动一个普通的 Metcast `retriever`，但配上一个特殊的 `mailcap` 文件。它会把取回的、装着气象内容的 MIME 消息不加处理直接送给 `broadcaster`。处理（解码和呈现）则由广播信道另一端的 `receiver` 完成，它大概会用 `metamail` 来理解这些数据。\
  因此，要把 Metcast 从请求—应答模式切换到广播模式，只需换掉几个配置文件。

/ 把几个相关的产品捆成一份文摘: 一组气象产品可以捆在一起组成一份#emph[文摘]（digest），作为一条多部分 MIME 消息递送。必要时，文摘的任何部分都可以编码或压缩。文摘是电子邮件的#emph[标准]配置；服务器可以轻易地即时生成文摘消息。

/ 拉取与推送：#emph[频道]: 为了接收格点、观测等数据的更新，Metcast `retriever` 从服务器#emph[拉取]变化。不过在用户看来，这可能像是服务器在#emph[推送]。拉取的效率更高，能支持多得多的并发客户端，对网络资源也节省得多，而且不受防火墙阻碍。\
  大多数商业推送服务（PointCast、Marimba）实际上做的都是拉取。详见下面的脚注“推送技术”。

== Metcast 的“API”

Metcast API 是 HTTP 的一种应用，因此与语言无关。Metcast 的请求语言 MBL 基于 ASCII，不涉及任何复杂的（因而依赖平台的）数据结构。Metcast 并不比 HTTP 更偏爱 Perl 或其他任何特定的语言。任何能读写文件和套接字、能操纵 ASCII 字符串的程序设计语言，都可以用来同 Metcast 服务器通信并接收产品。这意味着真的是#emph[任何]语言，连 Fortran 都行。所有主要的 HTTP 客户端（也就是 Web 浏览器）都是用 C 或 C++ 写的。最初的 Metcast retriever 是用 C++ 写的；OmniRetriever 是一个 Java 应用程序。

确实可以在命令行上同 Metcast 服务器对话。例如，可以用 #link("http://www.metnet.navy.mil/Metcast/Code/Code/fetch-grid.pl")[fetch-grid.pl] 或类似的脚本，甚至用最初的 Metcast retriever；后者是一个 Win32s 控制台应用程序，在 Win9x/WinNT 的命令行窗口或 `.bat` 文件中使用。

不仅如此，不用任何专门的应用程序也能同 Metcast 服务器对话。用普通的 Web 浏览器就行：

#quote(block: true)[
  #link("https://okmij.org/ftp/JMV-TNG/History-MClient-Lite.html")[穷人的 Metcast 客户端] \
  #link("https://okmij.org/ftp/JMV-TNG/Request-Lang.html#cookbook")[MBL 菜谱]
]

甚至可以 telnet 到 Metcast 服务器（80 端口），把请求敲进去。不过得先算出请求的大小，以便设置 `content-length` 头部。这是最笨的办法，可以作为最后的手段，或者用来排查故障：几乎每台计算机上都有 telnet 客户端。

== Metcast 与 Marimba/Pointcast 的比较

下面把 Metcast 与其他互联网推送技术（见后文“推送技术”一节）作个比较。

所有这些“推送”服务，包括 Metcast，都由三大部分组成：

- 订阅，以定期接收相关信息的更新（调到某个频道）
- 轮询服务器，把更新递送给客户端
- 在客户端查看这些信息

那么，我们为什么还需要自己的一套呢？

Marimba 和 Pointcast 带有专有的查看器（applet 和屏幕保护程序），用来显示收到的更新的标题。更新通常是 HTML（网页）、影片、图片、声音——也就是浏览 Web 时常会碰到的那类信息。因此，这些推送服务常常借助 Web 浏览器来完整地显示收到的信息。\
气象产品是一类专门的信息，通常无法用 Netscape 查看。因此，无论用哪种推送服务，都需要 JMV 或类似的查看器来显示收到的气象产品。不仅如此，还需要一套辅助程序，把数据从“频道格式”翻译成那个查看器能理解的东西。这个过程并不属于典型的 Marimba 频道，得另行开发。

Pointcast 对递送的数据使用专有格式。用 Marimba 的 SDK 可以收发任何格式的数据，但打包和解包需要专门编程。因此在这方面，用 Marimba 并不能省下任何开发工作。\
Metcast 用 MIME 协议给产品加标记并打包；Metcast 的 `retriever` 能解开收到的消息，并调用相应的辅助程序。Metcast 的这项功能已经实现并测试过：它已经能用，而且与 JMV 无缝配合。

Metcast 用标准的 MIME 消息分发数据，所以这些消息可以经由 HTTP 或电子邮件传送，可用的现成 HTTP 服务器和电子邮件服务器（商业的或免费的）种类繁多。这让我们得以利用 HTTP 和 SMTP 服务器及代理中已有的认证、数据复制、负载均衡、转换、缓存等服务。Marimba 和 Pointcast 得从零开始开发所有这些基础设施。Marimba 和 Pointcast 使用 Castanet 之类的专有服务器，每个 TEDS 站点都必须单独取得许可。

客户端向服务器轮询更新时，服务器需要检查自己的数据库，查明有没有这个客户端感兴趣的东西。同样，由于气象信息不是典型的 Web 产品，需要开发代码来解析 METOC 专用的请求，并查询 METOC 数据库。在这件事上，Marimba 和 Pointcast 也都省不下任何开发工作。Marimba 提供了 SDK 来帮助编写这样的服务器（用 Java），但代码还是得自己写。这个服务器必须使用 PointCast 或 Marimba 的专有通信信道和协议，于是就容易受 API 变动（厂商随时可能变动）、缺陷和设计不足（不成熟的产品里相当常见）等因素的影响。另一方面，Metcast 应用服务器使用业界标准的 CGI 协议，它有完善的文档和良好的支持，问世也至少有两三年了。目前，Metcast 已经能查询定制的 ISIS/METAR/SAT 数据库。与 TEDS 对接的代码还需要编写，但无论用哪种推送服务，这些代码都是要写的。

开始 Metcast 项目时，我们仔细考察了其他推送技术，力图取其所长。我们希望尽可能保持开放和标准，不被任何一家厂商束缚。我们相信 Metcast 的方案达到了这个目标。我们还认为，Marimba 和 Pointcast 使用专有的通信协议，是为了保护自己的商业利益。Metcast 不必从商业领域赚钱，因此不必为了保住饭碗而给产品加上种种限制。

== Metcast 与 NNTP（网络新闻协议）的比较

“NNTP 是一种协议，用于在 ARPA-Internet 社群中借助可靠的、基于流的新闻传输，分发、查询、检索和投递新闻文章。NNTP 的设计使新闻文章存放在一个中央数据库中，订阅者只需挑选自己想读的条目。它还提供索引、交叉引用和过期消息的清除。”#link("https://okmij.org/ftp/JMV-TNG/References.html#ref-RFC977")[\[RFC-977\]]

如果只用 NNTP 让一些客户端从一个中央仓库（或几个独立的仓库）获取信息，那么这个协议#emph[在适用范围上]与 HTTP 完全相同。然而：

- 与 HTTP 不同，NNTP 是一种#emph[有状态]的协议，这让客户端与服务器的交互更加复杂。
- Web 服务器有与外部程序交互的途径：CGI、NSAPI 等。这让 HTTP 服务器能发送即时编排出来的#emph[动态]文档（例如把数据库查询的结果排版出来）。\
  NNTP 服务器没有提供这样#emph[标准]而成熟的接口。NNTP 的设计只用于分发#emph[静态]内容，这些内容必须事先创建，之后也不再改变。
- NNTP 把客户端能向仓库提出的所有请求，严格限定在一小组预先定义的简单类型之内，#emph[完全没有扩展的余地]。可以向 NNTP 服务器索要具有特定 ID 的、属于特定新闻组的或在特定日期之后投递的信息（文章）。而指定关注的地理区域、产品的某一层、特定的计量单位等等，在 NNTP 请求的语法中#emph[无法表达]。
- NNTP 在安全和认证方面相当薄弱。只要知道怎么做，任何人都能未经授权就撤销消息，连经过审核的消息乃至整个新闻组都不例外。
- NNTP 服务器的管理也更困难。架设 HTTP 服务器很简单：只需安装一个可执行程序，浏览并修改至多三个配置文件。还有简单的图形界面可用。而要让流行的 NNTP 服务器 `INN` 运转起来，得调整好些配置文件，设置 cron 作业，安排新闻馈送，等等。

NNTP 的复杂性来自在相互关联的仓库之间分发信息的需要（#link("https://okmij.org/ftp/JMV-TNG/References.html#ref-RFC977")[\[RFC-977\]]）：

#quote(block: true)[
  想要新消息或有新消息要发送的主机，通常会用 NNTP 联系它的一个或几个邻居。它首先用 NEWGROUPS 命令询问提供服务的主机上是否新建了新闻组。如果有，并且这些新闻组合适或是想要的（依本地站点的规则而定），就可以创建这些新闻组。

  接着，客户端主机用 NEWNEWS 命令询问，在它想接收的全部或部分新闻组中，到了哪些新文章。它会从服务器收到一份新文章的列表，可以请求传送其中它想要而自己还没有的文章。

  最后，客户端可以把自己最近收到的新文章告知服务器。服务器会指出哪些文章它已经有了副本，哪些文章应当发过来，以充实它的收藏。
]

HTTP 服务器用不着做这些事。

有人声称：“主要的工作是把进出的消息流量按特定的舰船、主题等分拣到各个新闻组中”。可这恰恰是 NNTP 的主要弱点。考虑西班牙罗塔（Rota）的一个客户端。它得到与北大西洋有关的全部馈送。假设某个用户想查看太平洋某个特定区域的某种气象产品。他得请 NNTP 管理员（管理员又得去请馈送上游的管理员，如此等等）开通这个区域的“新闻馈送”。经过一段设置时间，太平洋的气象“新闻组”开始一点点流到罗塔。用户现在可以得到所需的数据了。可他并不是长期需要这些数据。然而，无论有没有人读这些传进来的信息，太平洋的馈送都会不断堆积。要关掉它，系统管理员又得把指挥链重走一遍。

有了 Metcast，用户需要某种气象产品，就连接相应的服务器，取得数据，事情就完了。如果用户再次需要这些数据，再问一次就是。向哪个服务器问、多久问一次，总是由客户端决定。Metcast 服务器本身是#emph[无状态]的：它尽力满足任何经过适当授权的客户端的请求。

Metcast 的模型是电视广播：用户可以随意调入、调出任何他能收到的电视台（#emph[频道]）。相比之下，NNTP 的分发模型是杂志订阅。要接收信息，就得专门订阅。之后信息源源不断地寄来，不管你读不读。要停止，就得专门退订。与电视台不同，出版社得投入资源维护订户名单、发行时间表、发行路线等等。

结论是：HTTP 在有限的意义上是 NNTP 的一个子集，它的功能对于分发气象信息恰到好处。NNTP 的复杂性和多余的功能浪费资源，增加开发难度，却没有带来任何额外的价值。而且，NNTP 的设计只用于分发静态的、#emph[已经创建好]的内容，其请求语法#emph[不可扩展]，根本容不下地理查询。相比之下，HTTP 可以承载#strong[可创建]的内容，即针对任意的临时查询即时构建出来的内容。

== 推送技术

“说到底，如果是你的计算机定期去检查变化、发现变化就下载，那真的算是 Web 站点在推送吗？即便数据并非真的被推送，在用户看来也可能像是推送。” \
#emph[Push technologies. Changing the Web experience?]（推送技术：改变 Web 体验？），Infoworld，1997 年 8 月 4 日，第 99 页。

“推送技术可以分为五类，从略带侵扰到不折不扣的强推。

/ 通知: 用户要求按指定的时间间隔，通过自选的媒介自动发送信息

/ 档案: 推送服务根据用户偏好的档案监视信息源，寻找匹配项，并转发信息

/ 自动拉取: 与#emph[档案]类似，但常常根据用户的偏好配置发送整个网页

/ 自动推送: 用户订阅 #emph[Pointcast] 之类的服务器，它用 Web #strong[轮询]软件定期发送信息请求。广播常常在 Web 连接在线时传送

/ 换台器: 用户的桌面上有若干内容频道（体育、财经等），不停地广播”

#emph[Push]（推送），Infoworld，1997 年 8 月 4 日，第 1 页和第 60 页。

== 历史

```
$Id: Metcast-Intro.html,v 3.4 2004/02/13 01:07:58 oleg Exp oleg $
```
