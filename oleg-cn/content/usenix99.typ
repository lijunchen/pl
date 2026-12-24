#import "../common.typ": *

= 基于 HTTP 的网络文件系统：远程访问和修改文件与“文件” <oleg-usenix99>

#note[原文：#link("https://okmij.org/ftp/USENIX99/")[A network file system over HTTP: remote access and modification of files and _files_]，作者最后更新于 1999 年 6 月 25 日。]

== 摘要

HTTPFS 项目的目标，是让人通过一条 HTTP 管道访问远程的文件、目录和其他容器。HTTPFS 系统允许取回、#emph[创建]和#emph[修改]这些资源，就像它们是本地文件系统上的普通文件和目录一样。远程主机可以是#emph[任何]能运行 Perl CGI 脚本的 UNIX 或 Win9x/WinNT 机器，可以直接访问，也可以经由 Web 代理或网关访问。HTTPFS 完全在用户空间运行。

目前的实现完全支持读取远程 HTTP 主机上的文件，以及创建、写入、追加和截断文件。对于并发的文件访问，HTTPFS 提供的隔离级别比 POSIX 文件系统语义所规定的更强，更接近 AFS。它既提供 API，即大家熟悉的 open()、read()、write()、close() 等调用，也提供交互界面，即通过流行的文件浏览器 Midnight Commander 来使用。

本文档合并了在 #emph[1999 年 USENIX 年度技术会议]（1999 年 6 月 6–11 日，美国加利福尼亚州蒙特雷）Freenix 分会上发表的一篇论文和所作的报告。

- 概述
- #link("https://okmij.org/ftp/USENIX99/Example-MCHFS-API.html")[使用示例]（已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》）〔在另外几份文档中〕
  + #link("https://okmij.org/ftp/USENIX99/Example-MCHFS-API.html")[通过 POSIX 文件 API 访问 HTTPFS（MCHFS 服务器）]（已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》）
  + #link("https://okmij.org/ftp/USENIX99/Example-HFS822-API.html")[RFC822“文件”系统的 POSIX API]（已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》）
  + #link("https://okmij.org/ftp/USENIX99/Example-MCHFS-MC.html")[MCHFS 服务器与 Midnight Commander]（已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》）
  + #link("https://okmij.org/ftp/USENIX99/Example-HFS822-MC.html")[RFC822 伪文件系统与 Midnight Commander]（已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》）
- 超文本传输协议
- HTTPFS 的实现：客户端
- HTTPFS 的实现：服务器
- 透明地替换系统调用
- 挑战极限与安全漏洞
- 相关工作
- 获取与安装
- 小结：操作系统#emph[就是]浏览器 \
  HTTPFS 有志于成为 #emph[9P]
- 参考文献
- 致谢
- #link("https://okmij.org/ftp/USENIX99/FS-HTTP-map.html")[附录 A]（已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》） \
  文件系统 API 与 HTTP 请求和响应之间的对应
- #link("https://okmij.org/ftp/USENIX99/HTTPFS-Paper.pdf")[论文原文]（`.pdf` 文件） \
  刊于 USENIX'99 Freenix 分会论文集

== 概述

与 NFS 和 AFS 不同，从 IBM 大型机到 PalmPilot 和手机，几乎所有平台都支持 HTTP，而且有一套部署广泛的代理、网关和缓存基础设施。HTTP 通常也能穿过防火墙。用标准的 HTTP GET、PUT、HEAD 和 DELETE 请求方法，就可以做出一个简陋的网络文件系统，它跨平台（如 Linux、Solaris、HP-UX 和 Windows NT）运行在各种现成的 HTTP 服务器上：Apache、Netscape 和 IIS。HTTPFS 既可以通过程序使用，也可以通过交互界面使用。

HTTPFS 是一个用户层文件系统，在客户端由一个 C++ 类库实现，在远程端由一个 Perl CGI 脚本实现。VNode、VNode_list、HTTPTransaction、MIMEDiscreteEntity 等类组成的 C++ 框架可以直接使用。另一种办法是让任意应用程序与一个库链接，这个库透明地替换标准的文件系统调用（如 `open()`、`stat()` 和 `close()`），从而把 HTTPFS 的功能扩展到这些应用程序。这样做既不给内核或系统库打补丁，也不需要系统管理员权限。被介入的函数调用默认的实现，除非访问的文件带有“`http://`”前缀；后一种情形由 HTTPFS 客户端框架处理。这样，凡是需要普通文件名的地方，都可以用 URL：作为 `open()`、`fopen()`、`fstream()` 的参数，或者作为文件工具的命令行参数。任何源代码都无须修改，甚至无须重新编译。

HTTPFS 的一个重要特点，是能为远程的资源和容器提供以文件为中心的视图，而这些资源和容器不一定是远程计算机上的文件或目录。凡是 HTTPFS 服务器能对它施用 GET、PUT、DELETE 方法，并具有时间戳和大小属性的东西，都可以当作文件来访问和操纵。有了 HTTPFS，一个现成的应用程序可以 `open()`、`read()`、`write()` 一个“文件”，而它实际上可能是数据库中的一张表、XML 文档中的一个元素、注册表中的一项属性、ARP 缓存中的一个条目，或者某个进程的输入或输出。

借用数据库的术语来说，HTTPFS 为并发的文件事务提供“可重复读”（Repeatable Read）的隔离级别：一个进程打开文件以后，就看不到其他并发运行的进程对该文件所做的改动。这种隔离不同于标准的 POSIX 语义，后者提供的是“脏读”（Dirty Read）隔离：其他进程对文件的更新，在文件关闭之前就看得见。语义上的这一差别很重要，但只在文件被并发读取和修改时才显现。上面提到，HTTPFS 可以允许以文件的方式访问关系数据库中的表。在这种特定情形下，“可重复读”的隔离级别是恰当的，因为它正是符合 ANSI 标准的数据库的默认级别。

== #link("https://okmij.org/ftp/USENIX99/Example-MCHFS-API.html")[使用示例]

在另一份文档中，全文已收入本文集的《基于 HTTP 的网络文件系统：使用示例与附录》。

== 超文本传输协议

HTTP 是用于分布式、协作式超媒体信息系统的应用层协议 \[HTTP\]。它是一种请求／响应协议：客户端向服务器提交请求，服务器处理请求，再向客户端发送响应。HTTP 是开放的，允许定义新的请求／响应对。它的消息格式与多用途互联网邮件扩展（MIME）所用的格式相似。

HTTP 事务在某种意义上就是一次远程过程调用。一条 HTTP 消息既指明操作，也指明施加操作的数据。协议提供了交换数据（参数和结果）和元数据的设施。元数据用来细化请求和响应，携带认证信息和凭据，或者给内容加注解。大多数 HTTP 事务是同步的，不过 HTTP/1.1 也规定了异步模式和批处理模式。此外，HTTP 允许在请求—应答链中插入中介（缓存、代理）。

HTTP 请求包含要施加的操作的名字和资源的名字。如果需要其他参数，就通过请求头或请求体传递。请求体可以是任意的字节流。HTTP/1.1 标准定义了 GET、HEAD、POST、PUT、DELETE、OPTIONS 和 TRACE 方法，具体的服务器还可以进一步扩展。

- GET 方法取回所请求的数据，连同关于这些数据的一些元信息。数据由 URI（统一资源标识符）指明。GET 方法可以是有条件的：如果资源自指定日期以来没有修改过，就不返回数据。资源已有缓存副本时，这种形式很有用。
- HEAD 方法与 GET 方法类似，只是服务器仅返回描述资源属性的元数据。
- PUT 方法把提供的数据存到指定的 URI。数据一经 PUT，以后就可以用 GET 取到。

HTTPFS 把这些方法映射为相应的文件访问操作，同时完全保持 HTTP/1.1 文档所定义的这些方法的语义。

特别值得一提的是 HTTP 协议的可扩展性。客户端可以提交任意的头部，相应的 Web 服务器都能拿到。服务器也可以把任意的元数据作为响应头发送回来。此外，客户端和服务器还可以通过标准的 `Content-Type:` 头部中的“`name=value`”属性对交换元信息。

== HTTPFS 的实现：客户端

HTTPFS 客户端由一个 C++ 框架实现。它与服务器进行 HTTP 事务，并在本地缓存取来的文件和目录列表。打开文件以供读取或修改时，先用一次 GET 事务从服务器取来文件。不过，如果文件已在缓存中，就发出一个有条件的 GET 请求，核实缓存副本是否最新，不是最新就重新载入。打开文件以供写入时，GET 请求中会多带一个 `Pragma:` 头部，把打开方式告诉服务器：`O_RDWR`、`O_WRONLY`、`O_CREAT`、`O_EXCL`、`O_TRUNC` 或 `O_APPEND`。服务器于是可以创建、截断或锁定该资源。服务器的响应转换为 `open()` 调用的结果。此后对已打开文件的读写都导向本地副本。`close()` 时，如果本地副本修改过，就用 PUT 写回去。

`stat()`、`lstat()`、`readlink()` 等状态查询通过提交 HEAD 请求实现，由 `Pragma:` 请求头告诉服务器要查询资源的哪项状态信息。

扫描目录（`opendir()`、`readdir()`、`closedir()`）与访问文件类似：对目录的 URI 发出 GET 请求，得到的目录列表缓存在本地。

附录 A 详细给出了文件系统 API 与 HTTP 请求和响应之间的对应。

== HTTPFS 的实现：服务器

MCHFS 服务器是一种特定的 HTTPFS 服务器。它是一个 Perl CGI 脚本，执行 HTTPFS 请求，提供对资源和容器的访问。就 MCHFS 而言，资源和容器恰好就是运行这个 CGI 脚本的计算机上的普通文件和目录。因此，这个脚本列出它所在服务器上的目录，发送文件，并为原有的或新创建的文件接收新内容。

按照惯例，HTTP 服务器在 `chroot` 过的环境中运行。例如，请求取回资源 `http://hostname/README.html` 时，服务器发送位于 `$DOCUMENT_ROOT/README.html` 的文件（如果存在的话），其中 `$DOCUMENT_ROOT` 类似于 `/opt/apache/htdocs`。MCHFS 遵守这一约定：

```c
  open("http://hostname/cgi-bin/admin/
        MCHFS-server.pl/README.html", O_RDWR);
```

让你访问的就是同一个 `$DOCUMENT_ROOT/README.html` 文件。不过，MCHFS 也提供了逃出 `chroot` 禁区、访问其文件系统中任何位置的文件的办法：使用一个特别的路径成分 `DeepestRoot`，它指称服务器文件系统的根。例如：

```c
  open("http://hostname/cgi-bin/admin/
         MCHFS-server.pl/DeepestRoot/etc/passwd", O_RDONLY);
  open("http://hostname/cgi-bin/admin/MCHFS-server.pl/DeepestRoot/
         WinNT/Profiles/Administrator/NTusers.dat", O_RDONLY);
```

后文“挑战极限与安全漏洞”一节还会进一步讨论这一点。

MCHFS 允许任何 Web 浏览器查看目录列表和文件。对目录的请求以纯文本返回，格式类似于‘`ls -l`’的列表。由于 MCHFS 懂得普通的 GET 请求，可以用 Web 浏览器来检验 MCHFS 是否已经装好、运转正常。其他任何用户代理——Wget 或普通的 telnet——也都可以用。

== 透明地替换系统调用

应用程序使用文件系统 API，要么通过低层的 open/read/write/close 调用，要么通过抽象的文件系统接口（如标准 I/O、流 I/O 或端口）。后者在底下也是借 open/read/write/close 实现的。一旦冒名顶替了这些低层函数（并扩展它们，使之能处理 `http://`“文件名”），任何应用程序都能用上 HTTPFS，而无须修改应用程序的源代码。

要截获 POSIX 文件系统 API 调用，并不需要给内核或系统库打补丁。只要把应用程序与这些低层 API 函数的替代版本链接起来，就能安全地做到，而且不需要系统管理员权限。做法如下：

- 编译一个桩函数，名字与被替换的例程相同；
- 把这个桩与被截获函数的默认实现做部分的静态链接；
- 把结果与应用程序、HTTPFS 客户端库以及必需的标准库链接起来；链接方式可以是静态的、动态的或混合的。

不需要应用程序的源代码，只需要它的目标（编译过的）形式；应用程序也不必知道自己在使用 HTTPFS。

网页 \[Intercept\] 详细说明了这一技术，还讨论了这种截获方法的另一种用途：把进程实现为文件。

== 挑战极限与安全漏洞

显然，MCHFS 脚本把宿主计算机的文件系统向全世界敞开了。而且，如果某个 HTTPFS 服务器选择把 GET/PUT 请求解释为某个应用程序（尤其是 `sh`）的输出／输入，整个系统就暴露了。这显然未必是我们想要的。因此，也许需要把对 MCHFS 的访问限制在可信的主机或用户范围内。这些认证／授权策略是 Web 服务器管理员的职责，MCHFS 不必知道它们。

此外，MCHFS 服务器可以实施自己的资源限制策略。例如，它可以拒绝 PUT 请求，这实际上就使导出的文件系统成为只读的。MCHFS 可以只允许修改或列出某些文件，或者禁止在文件路径中使用 `DeepestRoot` 和“`..`”，从而把用户限制在文件系统树的有限部分。

== 相关工作

HTTPFS 与 FTPFS 相似，后者是 Midnight Commander、Emacs 和 KDE 用来访问远程 FTP 站点的虚拟文件系统。它与 NFS 也有相似之处。不过，HTTPFS 与它们有许多不同之处：

- HTTPFS 通过 TCP 信道、用 HTTP 工作；HTTP 是一种简单、无状态、可靠的协议，比 FTP 更节省资源。
- HTTPFS 可以同#emph[任何]运行 HTTP 服务器、能执行 Perl CGI 脚本的主机对话。客户端不仅能在 Linux（它提供了 `userfs` 这样的好东西）上运行，在 Solaris 和 HP-UX 上也能运行。
- HTTPFS 能透明地穿过防火墙、HTTP 代理和 Web 缓存。
- HTTPFS 还能受益于 Web 网关提供的各种缓存、负载均衡和复制设施。
- 除了自己的访问控制，HTTPFS 还可以依靠 Web 服务器已经内置的认证机制（如 Secure HTTP）。
- HTTPFS 可以提供即时生成的“文件”，列出即时生成的“目录”。特别是，HTTPFS 允许像浏览本地文件系统那样浏览远程#emph[数据库]。
- 每当远程文件或目录被访问或修改，HTTPFS 都可以同步地启动触发器、运行钩子。这用 FTP 很难做到。

另一种建立在 HTTP 的丰富功能之上的数据分发服务，见 \[Metcast\] 中的介绍。\[HL\] 讨论了在 WebDAV、userfs 和 perlfs 的背景下设计一个 Linux 专用的、基于 HTTP 的文件系统。

== 获取与安装

MCFS/HTTPFS 适配器的发行包可以从 HTTPFS 的网页免费获取： \
#h(2em)#link("https://okmij.org/ftp/HTTP-VFS.html")[HTTP-VFS.html]（已收入本文集的《HTTP 虚拟文件系统》） \
发行存档里有服务器和适配器完整、自足的源代码，以及一份 INSTALL 文档。一个清单文件说明其他各个文件的用途。

我亲自在 HP-UX 和 SunSparc/Solaris 上配合 Netscape 和 Apache HTTP 服务器运行过 MCHFS，也在运行 IIS 的 Windows NT 上运行过。HTTPFS 客户端，尤其是 MC/HTTPFS 适配器，在 Sun/Solaris、HP-UX 和 Linux 平台上都运行过。适配器成功地同一台 Linux 主机上的 Midnight Commander 通了信（MC 版本 4.1.36，即 S.u.S.E. Linux 发行版第 5 版和第 6 版所带的版本）。

我还没有实现 `unlink()`、`rename()`、`mkdir()` 和 `chmod()` 这几个文件系统调用。我还应当研究一下持久的 HTTP 连接，以及只传送所请求文件的选定片段的选项，这是 HTTP 1.1 所允许（并且鼓励）的。

== 小结：操作系统#emph[就是]浏览器

本文介绍了一种穷人的网络文件系统：它简单，可移植性极好，搭建和运行所需的权限最少。给各不相同的资源以统一的、以文件为中心的命名，是 #emph[Plan9] 的一颗明珠；有了 HTTPFS，不需要 Plan9 也能一窥它的光彩。这个文件系统展示了 HTTP 的本领：它能做的远不止传送网页。HTTP 有望成为头号协议，把计算、存储等资源黏合在一起，组成一个分布式系统——就像 #emph[9P] 在 \[Plan9\] 中扮演的角色。

HTTPFS 的设计表明，与一句老话相反，不是浏览器成了操作系统，而是操作系统本身就是浏览器。活动桌面让你像看网页一样查看本地文件和目录，HTTPFS 则让你像访问本地文件一样访问远程网页和其他资源。HTTPFS 具备操作系统组件的一切属性：它实现了文件系统 API（的一个很大的子集）；它维护“vnode”和“缓冲区缓存”；它与持久存储打交道，并为各种远程资源提供统一的、以文件为中心的视图。另一方面，HTTPFS 提供的远程访问服务，是每个 Web 浏览器都不得不自己实现的那些服务的超集。HTTPFS 以及其他本地和网络文件系统负责内容的存储和分发，而 HTML 格式化器连同 `xv`、`ghostscript` 等应用程序负责解释和呈现特定种类的数据。因此，在操作系统看来，查看网页应当与显示 NFS 挂载的磁盘上的一个图像文件同样看待，而搜索 Web 与在本地文件系统上运行 `glimpse` 并无不同。

== 参考文献

\[HTTP\] HTTP Version 1.1, R. Fielding, J. Gettys, J. Mogul, H. Frystyk Nielsen, and T. Berners-Lee, January 1997. RFC-2068

\[Intercept\] Patch-free User-level Link-time intercepting of system calls and interposing on library functions, Oleg Kiselyov \
#link("https://okmij.org/ftp/syscall-interpose.html")[syscall-interpose.html]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》）

\[MC\] The Midnight Commander \
#link("http://www.gnome.org/mc/")[http://www.gnome.org/mc/]

\[Metcast\] Pushing Weather Products via an HTTP pipe. Introduction to Metcast, Oleg Kiselyov \
#link("https://okmij.org/ftp/JMV-TNG/")[JMV-TNG/]（已收入本文集的《通过 HTTP 管道分发气象产品》）

\[HL\] An HTTP filesystem for Linux? \
#link("http://rufus.w3.org/linux/httpfs/")[http://rufus.w3.org/linux/httpfs/]

\[Plan9\] Plan 9 from Bell Labs, Rob Pike, Dave Presotto, Sean Dorward, Bob Flandrena, Ken Thompson, Howard Trickey, Phil Winterbottom \
#link("http://plan9.bell-labs.com/plan9/doc/9.html")[http://plan9.bell-labs.com/plan9/doc/9.html]

== 致谢

衷心感谢 Chris Small 的意见、建议和指导。
