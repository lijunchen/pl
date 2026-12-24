#import "../common.typ": *

= HTTP 虚拟文件系统 <oleg-http-vfs>

#note[原文：#link("https://okmij.org/ftp/HTTP-VFS.html")[HTTP Virtual File System]，作者最后更新于 1999 年 6 月 4 日。]

HTTPFS 项目的目标，是让人通过一条 HTTP 管道访问远程的文件、目录和其他容器（例如结构化文本文档、操作系统的表）。HTTPFS 系统允许取回、#emph[创建]和#emph[修改]这些资源，就像它们是本地文件系统上的普通文件和目录一样。远程主机可以是任何能运行 Perl CGI 脚本的 UNIX 或 Win9x/WinNT 机器，可以直接访问，也可以经由 Web 代理或网关访问。HTTPFS 完全在用户空间运行。目前的实现完全支持读取远程 HTTP 主机上的文件，以及创建、写入、追加和截断文件。对于并发的文件访问，HTTPFS 提供的隔离级别比 POSIX 文件系统语义所规定的更强，更接近 AFS。它既提供程序接口，即大家熟悉的 `open()`、`read()`、`write()`、`close()` 等调用，也提供交互界面，即通过流行的文件浏览器 Midnight Commander 来使用。

给各不相同的资源以统一的、以文件为中心的命名，是 Plan9 的一颗明珠；有了 HTTPFS，不需要 Plan9 也能一窥它的光彩。这个文件系统展示了 HTTP 的本领：它能做的远不止传送网页。HTTP 有望成为头号协议，把计算、存储等资源黏合在一起，组成一个分布式系统——就像 9P 在 Plan9 中扮演的角色。

HTTPFS 的几篇文章主张：与一句流行的口号#emph[相反]，不是浏览器成了操作系统，而是#emph[操作系统本身]就是浏览器。

- 平台
- 当前版本
- 文章和代码的参考文献
- 项目的历史

== 平台

客户端框架已在 GNU/Linux 2.0.36、HP-UX 10.xx、Sun Ultra-2/Solaris 2.6 上测试过。

HTTPFS 服务器能在任何可以执行 Perl CGI 脚本的东西上运行——这真的意味着#emph[任何东西]。服务器已在以下环境测试过：HP-UX B10.xx 上的 Netscape Server/1.12，Sun/Solaris 2.6 和 Linux 上的 Apache/1.3.x 服务器，以及 WinNT 4.0 上的 Microsoft-IIS。

== 版本

当前版本为 3.3，1999 年 5 月 24 日。

== 参考文献

#link("https://okmij.org/ftp/packages/ehttpvfs.tar.gz")[本站的完整源代码存档]（`.tar.gz`，155K）

#link("https://okmij.org/ftp/USENIX99/")[A network file system over HTTP: remote access and modification of files and #emph[files]]（已收入本文集的《基于 HTTP 的网络文件系统：远程访问和修改文件与“文件”》）〔另一个站点〕 \
USENIX'99 Freenix 分会的一篇论文

Plan 9 from Bell Labs：Rob Pike、Dave Presotto、Sean Dorward、Bob Flandrena、Ken Thompson、Howard Trickey、Phil Winterbottom

GNU Midnight Commander

== 历史

#link("https://okmij.org/ftp/http-mcfs.txt")[Bridging HTTP FS and a Network File System MCFS]（已收入本文集的《在 HTTP 文件系统与网络文件系统 MCFS 之间架桥》）（纯文本文件）， \
发表在 `comp.os.linux.development.system, comp.infosystems.www.misc, comp.os.linux.misc, comp.client-server, comp.os.misc` 新闻组上的一篇 USENET 文章，1998 年 8 月 21 日（星期五）19:59:18 GMT。

#link("https://okmij.org/ftp/USENIX99/US98talk.tar.gz")[HTTP Virtual File System for Midnight Commander]（一组 `.html` 网页） \
进展报告（Work-In-Progress Report），USENIX 1998 年度技术会议，路易斯安那州新奥尔良，1998 年 6 月 15–19 日。

“Announce: HTTP VFS: Midnight Commanding remote \*WinNT\* files”， \
发表在 `comp.os.linux.development.system, comp.infosystems.www.misc, comp.os.linux.misc, comp.client-server, comp.os.misc, comp.os.ms-windows.networking.misc` 新闻组上的一篇 USENET 文章，1998 年 5 月 17 日（星期日）19:55:18 GMT。

#link("https://okmij.org/ftp/MC-HTTPFS.html")[“Announce: HTTP file system. Browser := OS; Midnight Commanding remote files”]（已收入本文集的《HTTP 虚拟文件系统的首次发布公告》）（`.html` 文档）， \
发表在 `comp.os.linux.development.system, comp.infosystems.www.misc, comp.os.linux.misc, comp.os.research` 新闻组上的一篇 USENET 文章，1998 年 2 月 2 日（星期一）11:11:09。
