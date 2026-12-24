#import "../common.typ": *

= 通信 <oleg-communications>

#note[原文：#link("https://okmij.org/ftp/Communications.html")[Communication]，作者最后更新于 2008 年 5 月 4 日。]

#strong[目录]

+ 高级 I/O、网络与算术压缩类库
+ 转发 TCP 分组
+ #link("https://okmij.org/ftp/HTTP-VFS.html")[HTTP 虚拟文件系统]（已收入本文集）〔另一份文档〕
+ #link("https://okmij.org/ftp/syscall-interpose.html#Application")[把单向管道、双向管道和 TCP 管道当作普通文件]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》）
+ 用 #emph[sh] 写代理：通过管道对话
+ `TCPStream`——TCP 信道上的 C++ 标准 `iostream`
+ #emph[tcp-transactor]——一个 shell 工具
+ #link("http://www.usenix.org/publications/login/2000-4/features/speaking.html")[Speaking HTTP: A File-Uploader Tool]（说 HTTP：一个文件上传工具）， \
  USENIX ;login:，第 25 卷第 2 期，2000 年 4 月，第 6–14 页。〔在另一个网站上〕
+ 通过 HTTP 管道#emph[推送]气象产品〔在另一个网站上〕
+ Metcast 推送频道：一个针对#emph[事物]的发布—搜索—订阅系统〔另一个网站上的另一份文档〕
+ #link("https://okmij.org/ftp/Rem-http-sh.html")[基于 HTTP 的远程“命令提示符”（#emph[rsh]、伪 telnet）]（已收入本文集的《基于 HTTP 的远程“命令提示符”（伪 telnet）》）〔另一份文档〕
+ TLT30G 的网络（UDP）传输层
+ Web #strong[就是]一台#emph[计算机]，HTML 是它的语言（由一个爱推送的 Scheme CGI 来启动）
+ #link("https://okmij.org/ftp/Scheme/web.html#web-agent")[Scheme 中的 `get-url` 与 Web 代理]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）〔另一份文档〕
+ #link("https://okmij.org/ftp/Streams.html")[流]（已收入本文集的《流与增量处理》）
+ #link("https://okmij.org/ftp/continuations/index.html#shift-cgi")[用于带嵌套事务的 CGI 程序设计的持久定界 continuation]（已收入本文集的《Continuation 与定界控制》）

== 转发 TCP 分组

一段转发 TCP 分组的简单代码。可以拿它来说明 TCP 信道上的“异步”I/O。代码中还有一台有限状态机，由它实际完成流的泵送，并处理相关的错误和特殊情况。程序包含一组类，用来打开主动／被动 TCP 连接、做正向／反向 DNS 查询以及处理其他网络杂务。代码注释很多。

=== 平台

Sun/Solaris 2.4，HP-UX B.10.10，g++ v2.7.2

=== 版本

当前版本为 1.3，1995 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/packages/tcp_relay.shar.gz")[从本站下载完整的源代码包]（`.shar.gz`，8K）

=== 其他参考文献

#emph[Handling multiple TCP Connections in C++] \
C/C++ Users Journal，第 14 卷第 5 期，1996 年 5 月，第 17–23 页。 \
这篇文章更详细地介绍了本 `tcp_relay` 代码中所含的 `TCP API class library`。

comp.sources.misc \
第 47 卷，第 103 期

#link("https://okmij.org/ftp/c++-digest/tcp_relay.txt")["Async relaying of TCP packets by a Finite Automaton \[small example\]"]（用有限自动机异步转发 TCP 分组〔小例子〕）（纯文本文件） \
1995 年 2 月 1 日（星期三）09:11:48 CST 贴在新闻组 `comp.lang.c++` 上的 USENET 文章

== 高级 I/O、网络与算术压缩类库

一组类（`C++ streams`），它们完成下列工作：

- 整数序列的变长比特编码（包括#emph[算术压缩]），
- 在几个流之间共享一个流缓冲区（一个“文件”）的技巧，
- 处理#emph[扩展文件名]，例如 \
  `EndianOut stream("| compress > /tmp/aa.Z");` \
  `FILE * fp = fopen("tcp://localhost:7","r");` \
  `fstream fp("| cat | cat",ios::in|ios::out);` \
  这项功能也可以单独取用，见下文
- 处理整数流时显式指定字节序
- #emph[TCP 流]
- TCP transactor，一个类似 RPC 的 shell 工具
- 一个简陋的日志服务
- 一个 Vocabulary 包，即带动态“继承”路径的（多态／同态）字典，一个#emph[嵌入式 OO 系统]

另外还有几个方便使用的函数和类。代码以可移植的方式编写，注释相当多，还附有验证测试。

=== 平台

i686/FreeBSD 4.9，gcc 3.2 \
i686/Linux 2.4.21，gcc 3.2.3（据报告，Fedora Core 2 配 gcc 3.3.3 和 3.4.0 也可以） \
i686/FreeBSD 4.0，gcc 2.95.2 \
多种商用 UNIX（Sun/Solaris 2.6，HP-UX B.10.10），配 gcc 2.95.2 \
Mac 和 PowerMac：CodeWarrior 11 \
Win95/WinNT：Visual C++ 6.0 \
BEOS R4b4

=== 许可证类型

公有领域

=== 版本

当前版本为 2.7，2005 年 6 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/cppadvio.README.txt")[README 文件]（已收入本文集的《c++advio：高级输入输出、算术压缩与网络的 C++ 类库》）（纯文本文件）

#link("https://okmij.org/ftp/packages/cppadvio.tar.gz")[完整的源代码包]（`.tar.gz`，77K）

#link("https://okmij.org/ftp/layered-io.txt")[关于分层 I/O 的说明]（已收入本文集的《分层的输入输出》）

#link("https://okmij.org/ftp/syscall-interpose.html")[打开扩展文件名]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》）

后文“`TCPStream`——TCP 信道上的 C++ 标准 `iostream`”一节

== 用 #emph[sh] 写代理：通过管道对话

`exec_with_piped` 这个工具能把任何 UNIX 交互式应用程序变成服务器：它作为单个后台进程运行，接受若干客户（应用程序或脚本）发来的命令序列。`telnet` 就是 UNIX 交互式应用程序的一例：这样一来，就能给#emph[远程]守护进程写脚本了。

执行一条从命名 FIFO 管道读取输入的 shell 命令轻而易举，#emph[只是]有一个陷阱，文章“Scripting daemons through pipes; e.g.: newsreader in sh? (yes!)”对此作了解释。文章还展示了几个 `sh` 代理，它们与守护进程及其他 UNIX 交互式程序交谈（还会#emph[回嘴]）。

=== 版本

当前版本为 1.4，1997 年 11 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/packages/pipe_scripting.shar")[`pipe_scripting.shar`]（10K） \
其中包含

- `exec_with_piped.c`，脚本工具本身
- `nntp_scripting.sh`，一个 #emph[shell 新闻代理]——用 `exec_with_piped` 给远程 NNTP 守护进程（经由 #emph[telnet] 访问）写脚本的例子

#link("https://okmij.org/ftp/piped_agents.txt")["Scripting daemons through pipes; e.g.: newsreader in sh? (yes!)"]（已收入本文集的《通过管道操纵守护进程：用 sh 写新闻阅读器？可以！》）（通过管道给守护进程写脚本；比如，用 sh 写新闻阅读器？行！）（纯文本文件） \
一篇解释这一技术的 USENET 文章，1996 年 1 月 24 日贴在新闻组 `comp.unix.programmer, comp.unix.admin, comp.unix.internals, comp.unix.shell` 上。

#link("https://okmij.org/ftp/Scheme/index.html#db.scripting")["The most primitive and nearly universal database interface"]（最原始而又几乎通用的数据库接口）（已收入本文集的《Scheme 杂集》）， \
把 `exec_with_piped` 用作数据库“桥”，让应用程序或脚本#emph[不用] ODBC 驱动、嵌入式 SQL 等就能访问 SQL 服务器。

== `TCPStream`——TCP 信道上的 C++ 标准 `iostream`

`TCPStream` 是一个标准 C++ 流，用来向 TCP 连接推送数据、从 TCP 连接取数据。不妨说，`TCPStream` 假定的是半双工模式。面向事务或面向请求—应答的 TCP 协议，如 HTTP、SMTP、POP、NNTP、基于 TCP 的 RPC，全都在这种模式下工作。这种模式意味着对信道的读和写可以共享同一个缓冲区。“get”操作会悄悄地把先前的“put”操作存入的数据全部冲刷出去。同样，“put”操作会丢弃先前读入但尚未消费的所有数据。

`TCPStream` 的功能与 `fstream` 完全相同：唯一的区别是，TCP 信道上的 I/O 操作可能要过好一阵才能完成。让整个应用程序干等是不合理的。因此，应用程序有机会告诉正在创建的 TCP 缓冲区，它不想让网络 I/O 阻塞。应用程序的做法是派生并实例化一个 `NetCallback` 对象。如果当前注册的 `NetCallback::async_io_hint()` 返回 `true`，新创建的 TCP 套接字就被设成（POSIX）非阻塞模式；流要冲刷或填充缓冲区而操作又不能立即完成时，流就调用 `NetCallback::yield()`。这个函数返回后，流再试一次输入／输出操作。

有了 `TCPStream`，你可以这样查看 POP3 邮件：

```cpp
   TCPstream link;
   link.connect(SocketAddr("hostname",110));
   if( !link.is_open() || !link )
      _error("Failed to establish the connection");
   link << "USER " << user_name << endl;
   int resp_code; char buffer[100];
   link >> resp_code;
   if( ! link.get(buffer,sizeof(buffer)-1,'\r').good() )
      _error("error reading a response line from the link");
   if( resp_code >= 300 )
      _error("bummer");
   ...etc...
```

更多的例子见验证代码文件 vTCPstream.cc。

TCP 流在服务器端也很有用。`vTCPstream_server.cc` 是一个（派生子进程的）示例服务器。

=== 版本

当前版本为 2.6，2000 年 11 月 19 日。

=== 参考文献

前面“高级 I/O、网络与算术压缩类库”一节 \
包含 `TCPStream` 类及其实现的软件包

#link("https://okmij.org/ftp/HTTP-VFS.html")[HTTP 虚拟文件系统]（已收入本文集） \
用到了 `TCPStream` 类的一个项目

== #emph[tcp-transactor]——一个 shell 工具

这段代码是一个脚本工具，可以与任何 TCP 服务器交谈：HTTP 守护进程、finger 守护进程，或者其他任何类似 RPC 的服务。这个工具把 TCPStream 类的好处带到命令行、`sh` 或其他脚本中。

这段代码与 TCP 管道另一端的“服务器”完成单次事务——一次请求／应答交换。工具建立到服务器的连接，发送请求，听取应答，并把应答打印到标准输出上。

例子：

`tcp-trans localhost:79 user-name` \
模拟 `finger`

`tcp-trans proxyhost:80 "GET http://some.host/ HTTP/1.1"` \
`    "Host: some.host:80" "User-Agent: $LOGNAME" ""` \
通过 Web 代理服务器取回 `some.host` 上的根网页

`tcp-trans some.host:25 "expn <postmaster>" "quit"` \
揭示 postmaster 背后的真人

`tcp-trans some.host:13` \
打印 `some.host` 上的当前时间戳

=== 平台

多种 UNIX `(Sun/Solaris 2.6, HP-UX B.10.xx)`，FreeBSD 4.0，Linux 2.2.xx，Win9x/WinNT，BeOS

=== 版本

当前版本为 1.2，2000 年 1 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/packages/tcp-trans.cc")[从本站下载源代码]（`.cc`，4K）

#strong[需要] \
前面“`TCPStream`——TCP 信道上的 C++ 标准 `iostream`”一节

== TLT30G 的网络（UDP）传输层

这是 DDJ 文章“Distributing Data Using TLT30G”所附的源代码包。TLT30G 是一个软件系统，从一个中心位置经由单向的、有噪声的、通常还很慢的通信链路，向若干客户分发文件。这个代码包自成一体，实现了 TLT30G 广播系统中的一种传输层。这个#emph[链路访问插件]（Link Access Plugin）把 TLT30G 的分段作为 UDP 数据报在 TCP/IP 网络上传输。在 TCP/IP 协议族的所有协议中，UDP 最适合没有任何反馈的、面向分组的广播。

下面代码包中的代码定义并实现了基本的网络类（`IPaddress`、`SocketAddr`）、UDP 类（`UDPsocket`、`UDPsocketIn`、`UDPsocketOut`）、用来组装和拆卸 UDP 数据报的#emph[数据报流]，以及 TLT30G 的 LAP 接口本身。

=== 平台

Sun/Solaris 2.4，HP-UX B.10.10，g++ v2.7.2

=== 版本

当前版本为 1.2，1996 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/packages/LAPNet.tar.gz")[从本站下载 LAPNet 源代码包]（`.tar.gz`，12K）

=== 其他参考文献

#emph[Distributing Data Using TLT30G] \
Dr.Dobb's Journal，\#289，1998 年 9 月，第 34–40、92–93 页。

#emph[Speaking in Iostreams-ese] \
C/C++ Users Journal，第 15 卷第 5 期，1997 年 5 月，第 47–55 页。

== Web #strong[就是]一台#emph[计算机]，HTML 是它的语言（由一个爱推送的 Scheme CGI 来启动）

这篇文章展示了一个 `tail-f` CGI 脚本，它启动一台由服务器、网络和浏览器构成的#strong[超计算机]。文章认为，Web 本身就可以充当某种分布式、多线程的超计算机。

`Keywords:` Finite Automaton, FSM, HTTP, Scheme, CGI, Computation, WWW, Push

=== 版本

当前版本为 2.0，1997 年 3 月 21 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/web.html#tail-f")[`tail-f.scm` 脚本]的说明（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）

#link("https://okmij.org/ftp/web-computer.txt")[一篇解释这一技术的 USENET 文章]（已收入本文集的《网络就是计算机，HTML 是它的语言》）（纯文本文件）， \
1997 年 3 月 25 日（星期二）13:17:13 CST 贴在新闻组 `comp.lang.scheme, comp.programming, comp.infosystems.www.authoring.cgi, comp.infosystems.www.misc` 上。
