#import "../common.typ": *

= HTTP 虚拟文件系统的首次发布公告 <oleg-mc-httpfs>

#note[原文：#link("https://okmij.org/ftp/MC-HTTPFS.html")[HTTP Virtual File System: The First Announcement]，作者最后更新于 1999 年 6 月 4 日。]

这里发布一个供 Midnight Commander（MC）使用的 HTTP 虚拟文件系统。它的用途是“挂载”远程站点上的#emph[任何]目录，查看文件，在远程目录与本地目录之间、远程目录相互之间复制文件。这与大家熟悉的 NFS 相似，也与 MC 自带的 `mcfs` 和 `ftps` 相似。不过，这个 VFS 通过 HTTP 工作，在远程站点上只需极少的安装（只要一个容易配置的 sh 脚本），能穿过防火墙，还有其他一些优点，见下文。

本文于 1998 年 2 月 2 日（星期一）发表在 comp.os.linux.development.system、comp.infosystems.www.misc、comp.os.linux.misc、comp.os.research 新闻组上。

#strong[注意。]自这次发布以来，HTTP 文件系统已有了相当大的扩展和发展。它不再局限于 Midnight Commander，可以与任何 POSIX 应用程序或代码配合使用。最新信息请看 HTTP 虚拟文件系统的页面。

- 使用示例
- 骨架与内脏
- 与 FTPFS、MCFS 和 NFS 的比较
- 安全方面的考虑与访问控制的灵活性
- #emph[到哪里获取，怎样安装]
- 浏览器就是操作系统？操作系统就是浏览器！
- 进一步的开发
- 文章发表时的头部
- #link("https://okmij.org/ftp/HTTP-VFS.html")[#strong[HTTP 文件系统的页面]]（已收入本文集的《HTTP 虚拟文件系统》）

== 举个例子，你可以这样做

- `cd http:day-2^DeepestRoot^tmp`
- 在 MC 的一个窗格中查看远程（HP-UX）计算机 `day-2` 上 `/tmp` 目录的列表
- 选中一个文件，用 MC 内置的查看器查看
- 把这个文件复制到本地目录（假定列在 MC 的另一个窗格中）
- 在那里编辑这个文件
- 把文件复制回 `day-2:/tmp` 目录
- `cd http:mday-1`
- 查看另一台 HP-UX 机器 `mday-1`（在防火墙的另一侧）上 #emph[DocumentRoot] 目录的列表
- 把选中的一个（或几个）文件，从 MC 一个窗格中列出的 `day-2:/tmp` 目录复制到另一个窗格中列出的 `mday-1` 上。

这样，远程计算机上的目录用起来、看上去都像是运行 MC 会话的那台机器上的本地文件夹。这个场景确实能行，你可以亲眼看看（关于获取与安装，见下文）。远程主机可以是任何有 HTTP 服务器和 sh 的东西，甚至可以是 WinNT 服务器。本地机器也可以是任何能运行 MC 的东西；不过，如果它不是 Linux386，就得用所给的源代码自己编译 vfs-client。

== HTTP 虚拟文件系统由以下几层构成

- Midnight Commander 本身，它向自己的虚拟文件系统索取文件和目录的列表；
- MC 的 `extfs` 虚拟文件系统，它把这些指令翻译成对外部可执行程序的调用（传给它们参数以及要发送或接收的文件）；
- http `vfs-client`，就是这样一个可执行程序，它进一步把 MC 的指令翻译成 HTTP `GET` 或 `PUT` 请求；
- `VFS-server.sh`，在远程计算机上运行的一个 CGI 脚本，它执行这些请求：列出自己所在服务器上的目录，发送文件，并为原有的或新建的文件接收新内容。

源代码中的注释#emph[非常详尽]（尤其是 `VFS-server.sh` 和 `vfs-client.cc`），#emph[确切地]说明了指令怎样翻译和执行、发出哪些 HTTP 请求、这些请求又怎样得到答复和确认。顺便说一句，注释里把 #emph[DeepestRoot] 的事也全讲了。

== 与 FTPFS、MCFS 和 NFS 的比较

HTTP VFS 与 FTPFS 颇为相似，后者是 MC 内置的虚拟文件系统，用来访问远程 FTP 站点。它与 NFS 以及 MC 自己的 NFS 版本 MCFS 也惊人地相似。不过，HTTPFS 与它们有许多不同之处：

- HTTPFS 通过 TCP 信道、用 HTTP 工作；HTTP 是一种简单、无状态、可靠的协议（比 ftp 简单）。
- HTTPFS 可以同任何运行 HTTP 服务器和 `VFS-server.sh` CGI 脚本的主机对话（这个脚本可以调整到能在 WinNT 上运行，若用 MacPerl 重写，甚至能在 Mac 上运行）。
- HTTPFS 能透明地穿过防火墙、HTTP 代理和 Web 缓存；Web 网关常用的各种缓存方案，以及负载均衡和复制设施，HTTPFS 也都能从中得益。
- HTTPFS 可以依靠 Web 服务器已有的认证机制。此外，它还可以自己做认证，见下文。
- HTTPFS 可以提供即时编造出来的“文件”，列出即时编造出来的“目录”。#emph[特别是，有了 HTTPFS，就可以像浏览本地文件系统那样浏览远程的\_数据库\_！]
- 每当文件或目录被访问或修改，HTTPFS 都可以启动触发器、调用钩子（用 ftp 很难做到这一点）。
- HTTPFS 可以使用 HTTP 1.1 的高级特性，即只传送文件的选定部分（`Range`:），以及 `If-Match:`、`Keep-Alive` 等头部。

另一个立足于 HTTP 丰富功能的系统（它也能用）的设计，见 #link("http://zowie.metnet.navy.mil/~spawar/JMV-TNG/")（即 Metcast 系统，其文档索引页已收入本文集的《通过 HTTP 管道分发气象产品》）。

== 安全方面的考虑

显然，VFS-server 脚本把主机的文件系统向全世界敞开了。如果 HTTP 守护进程以 root 身份运行，那么任何远程 vfs 客户端都可以对这台主机上的文件为所欲为。这通常显然不是我们想要的。因此，可能需要（通过 `.htaccess` 或 `conf/access.conf`）只让受信任的主机或用户访问这个脚本，并且／或者按通常的 HTTP 方式要求认证。这些访问限制由 `httpd` 负责；HTTPFS 不必为此做任何特别的事（甚至不必知道有这些限制）。

此外，`VFS-server.sh` 脚本还可以实施自己的访问控制。例如，它可以拒绝 `PUT` 请求，这实际上就让导出的文件系统成了只读的。`VFS-server.sh` 脚本可以只允许修改或列出某些文件。脚本可以禁止文件路径中出现 `DeepestRoot` 和“`..`”，从而把用户的访问限制在文件系统树的某一部分。可能性无穷无尽。

== 获取与安装

=== 〔已过时；最新信息请看 HTTPFS 的页面〕

`INSTALL` 文件说明怎样让一切运转起来；`HTTP-vfs.dr` 说明其他文件各有什么用。注意，这个包里有 TCP 流的一个实现，还有用来解析（多部分）MIME 实体、HTTP 头部和几种配置文件的 C++ 代码。后者建立在字典和字符串集合的一个高效实现之上（也包含在包里，连同验证代码）。

把所有文件放到适当的位置以后，就可以启动 mc，输入

#quote(block: true)[`cd http:myhost.com`]

或者

#quote(block: true)[`cd http:myhost.com^DeepestRoot^tmp`]

其中 myhost.com 是你安装了 `VFS-server.sh` CGI 脚本的远程主机。现在就可以像浏览本地文件夹那样浏览远程目录，查看其中的文件，把文件复制到本地文件系统或别的 VFS 上。要把文件复制#emph[进] http VFS，需要用新版的 `extfs.c`（包含在本发行包中）重新编译 Midnight Commander。

意见、问题和故障报告请直接寄给我：

#quote(block: true)[oleg-at-okmij.org]

== 浏览器就是操作系统？恰恰相反！

“浏览器就是操作系统”这句口号早已成了陈词滥调。Netscape 鼓吹这个想法至少已有两年，而占了最大便宜的似乎是微软。活动桌面（Active desktop）让人像查看（远程）网页那样查看本地的文件和目录。这个想法并不新：早在 1995 年夏天，远在微软接入互联网之前，我自己就提到过它：

#quote(block: true)[#link("https://okmij.org/ftp/DreamOS.html")[http://okmij.org/ftp/DreamOS.html]（已收入本文集的《终极操作系统之梦》）]

然而，HTTP VFS 证明事情恰恰相反：#emph[操作系统就是浏览器]！

确实，想想看：在 MC 中输入“`cd http:remote.host`”，选中一个 `index.html` 文件，试着查看它，会发生什么？操作系统（这里是 MC）打开到 `remote.host` 的连接，取来文件，缓存在本地，然后以本地模式启动 `lynx`，解释这个本地文件的 HTML 内容。于是，Web 浏览器中处理联网、缓存等事务的后端，成了操作系统本身的一部分。FTP、DNS、DHCP 都是“标准 TCP 协议栈”的一部分，HTTP 也应该是。这样一来，HTML 排版器，也就是 Web 浏览器的前端，就只是某种特定（HTML）内容的查看器而已，正如 `xv` 是 `image/gif` 内容的查看器，`less` 是 text/plain 文件的默认 `PAGER`。

== 尚待完成

你会注意到，远程文件可以“就地”查看，却不能就地编辑。正如 MC 的一条提示所说：“在非本地的文件系统上，shell 命令不起作用”；而 MC 目前是把文件编辑当作 shell 命令来实现的。原来的 MC4.1 `extfs` 甚至不让你把文件复制进“归档”（更不用说在里面新建文件了）。我只好改动 `extfs.c`，让“归档”真正可以更新。我已把这些改动提交给了 MC 开发组。

另外，我还得考虑把 `http-vfs` 当作操作系统本身的一部分。怎样做到这一切，我有一些想法。我不知道的是，我在本文中写的这些东西，究竟有没有人感兴趣、觉得有吸引力，甚至有没有用；还是我只是在浪费自己和大家的时间……

== 文章发表时的头部

```
From oleg Mon Feb  2 12:07:11 1998
Subject: Announce: HTTP file system. Browser := OS; Midnight Commanding remote files
Date: Mon, 02 Feb 1998 11:11:09 -0600
Keywords: HTTP, MC, VFS, CGI, browser, Web, OS, NFS, virtual file system, remote file system
Message-ID: <886438688.518848522@DEJANEWS.COM>
Newsgroups: comp.os.linux.development.system,comp.infosystems.www.misc,comp.os.linux.misc,comp.os.research
Summary: an HTTP Virtual File System under Midnight Commander
X-Article-Creation-Date: Mon Feb 02 16:58:08 1998 GMT
```
