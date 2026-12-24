#import "../common.typ": *

= 在 HTTP 文件系统与网络文件系统 MCFS 之间架桥 <oleg-http-mcfs>

#note[原文：#link("https://okmij.org/ftp/http-mcfs.txt")[Bridging HTTP FS and a Network File System MCFS]，1998 年 8 月 21 日发布在新闻组 comp.os.linux.development.system、comp.infosystems.www.misc、comp.os.linux.misc、comp.client-server 和 comp.os.misc 上。索引页条目见 #link("https://okmij.org/ftp/HTTP-VFS.html#history")[History]（已收入本文集的《HTTP 虚拟文件系统》）。]

现在宣布 HTTP 虚拟文件系统与 Midnight Commander 原生的 MCFS 之间的适配器。后者类似于 NFS，是建立在以 TCP 为基础的“RPC”协议之上的文件系统。有了这个适配器，#emph[未经修改的] Midnight Commander（MC）就能查看、写入、复制……远程计算机上的文件，而这台计算机可以是#emph[任何]能运行 Perl CGI 脚本的 UNIX 或 Win95/WinNT 机器。适配器能通过一个 VNode 列表，智能地缓存远程资源，即文件和目录。它完全支持读取远程 HTTP 主机上的文件，也完全支持#emph[写入]、截断和创建。由于 MCFS 实现了普通的文件系统 API，即 `open()`、`opendir()`、`write()`、`read()`、`stat()` 等“调用”，这个适配器可以充当基于 HTTP/CGI 协议的网络文件系统的一个例子。

适配器 `mcserv` 对 MCFS 来说是服务器，对 HTTP VFS 来说是客户端。它把 MC 发出的文件和目录访问命令翻译成 HTTP FS 请求，再把 HTTP VFS 服务器的响应映射回 MCFS 客户端。适配器为取来的文件和目录维护本地缓存，即 VNode。如果请求的是已缓存的资源，适配器就礼貌地向服务器提交 HTTP 头部“`If-modified-since:`”。目前适配器实现了下列 MCFS 命令：

```
open(), read(), write(), lseek(), close(), stat(), lstat(), fstat(),
opendir(), readdir(), closedir(), readlink().
```

适配器完全支持 `open()` 的所有标准模式：`O_RDONLY`，还有 `O_RDWR`、`O_WRONLY`、`O_CREAT`、`O_EXCL`、`O_TRUNC` 和 `O_APPEND`。`mchttp-client.cc` 开头有 180 多行注释，详细解释了上述命令怎样映射成 HTTP 请求，VFS 服务器的响应又怎样翻译回来。

CGI Perl 脚本 `MCHFS-server.pl` 是 HTTP VFS 服务器，它接受来自上述适配器的请求，并做些聪明事。这究竟是什么意思，脚本开头的注释（215 行）有更详细的说明。我在运行 Netscape 和 Apache HTTP 服务器的 HP-UX 机器上，以及运行 IIS 的 WinNT 机器上运行过这个服务器。这样，Linux 机器上的 MC 就能访问这些计算机的文件系统，仿佛它们是 Midnight Commander 的本地文件系统。适配器或者在 Linux 机器本身上运行，或者在第三台（HP-PA）计算机上运行。前面说过，Linux 机器运行的是“原封不动”的 MC 4.1 版（具体说是 S.u.S.E. Linux 发行版所含的那个）。

MC-HTTP-FS 档案含有服务器和适配器的完整的、自足的源代码，以及一份 INSTALL 文档。档案中的文件 `MC-HTTP-FS.dr` 说明所有其他文件的用途。

我还没有实现 VFS 调用 `unlink()`、`rename()`、`mkdir()` 和 `chmod()`。我还应当研究一下 HTTP 1.1 允许并鼓励的持久 HTTP 连接。HTTP 可以只传输所请求文件中选定的部分（字节范围），这个选项看来也很有吸引力。

== 参考资料

MCFS-HTTPFS 适配器的发行版 \
［http-mcfs.tar.gz 的 URL 已失效］［102,407 字节］

HTTP VFS 最初的发布消息 \
#link("https://okmij.org/ftp/HTTP-VFS.html")（已收入本文集的《HTTP 虚拟文件系统》）
