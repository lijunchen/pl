#import "../common.typ": *

= 通过管道操纵守护进程：用 sh 写新闻阅读器？可以！ <oleg-piped-agents>

#note[原文：#link("https://okmij.org/ftp/piped_agents.txt")[scripting daemons through pipes; e.g.: newsreader in sh? (yes!)]，1996 年 1 月 24 日发布在新闻组 comp.unix.programmer、comp.unix.admin、comp.unix.internals 和 comp.unix.shell 上。索引页条目见 #link("https://okmij.org/ftp/Communications.html#sh-agents")[Writing agents in sh: conversing through a pipe]（已收入本文集的《通信》）。]

许多应用程序都设计成 UNIX 式交互的，也就是从 stdin 听取，向 stdout/stderr 答复。甚至许多系统守护进程（ftpd、sendmail、lpd、httpd 等）也可以哄得与人对话。系统管理员（或者普通凡人）常常需要借助代理（shell/perl 脚本）间接地对话。这就要用管道重定向程序或 telnet（与守护进程交谈时）的 stdin（往往还有 stdout）。不过，把 stdin 接到管道上有一个陷阱。本文说明怎样以最省事、最#emph[可移植]的方式绕过它。

一个简单的例子：查明谁是真正的 postmaster（下面有更复杂的例子）。显而易见的解法

```bash
(echo "vrfy <postmaster>"; echo "quit") | telnet localhost 25
```

可惜只能在基于 SVR4 的系统上工作（确切地说是 Solaris 2.4）。在大多数基于 BSD 的系统（SunOS 4.1x、Digital UNIX，乃至 FreeBSD 2.0.5）上，上面的脚本都会失败：不知怎么，telnet 从重定向的输入（管道）得到的第一样东西就是 EOF，迫使它立即退出。使用具名管道的加强版

```bash
mknod mypipe p
telnet localhost 25 < mypipe &
echo "vrfy <postmaster>" > mypipe
```

则总是失败。在 BSD 系统上，它与使用普通管道的版本一样立即退出。在基于 STREAM 的系统（Solaris 2.4）上，它会导致彻底的灾难：除非你足够爱冒险，否则别试（而且要准备好，很可能得从另一个终端杀掉那个 telnet 子进程）。

怎么回事？管道是连接写者与读者的小装置。管道刚刚创建，读者作第一次调用时（它总是应该先调用），就会阻塞：没有数据。假定这时写者向管道中发送了 100 字节（而读者只请求了 70 字节）。读者得到它的 70 字节；下一次请求 70 字节，读到剩下的 30 字节。此后，#emph[任何]读请求都给出 EOF。圈套就在这里：当管道中不再有来自写者的数据时，读者#emph[不会]阻塞，任何读请求都立即返回，带着 EOF。我偶然发现的权宜之计，是让读者一得到第一个 EOF 就重新打开管道。这样，读者消化完写者迄今放进来的所有数据之后，就会再次#emph[等待]更多的数据。

这个简单的想法用#emph[非常]初等的 C 代码实现：

#quote(block: true)[
*名称*

`exec_with_piped`：执行 shell 命令，其输入重定向自具名 FIFO 管道

*用法*

`exec_with_piped Named-pipe-name "Command-to-execute"`

*说明*

`Named-pipe-name` 是特殊文件（FIFO 管道）的名字，可以用 `/etc/mknod File-name p` 创建。`Command-to-execute` 将由 `/bin/sh` 运行。

`exec_with_piped` 启动 `Command-to-execute`，把它从 `Named-pipe` 读到的数据转送到命令的标准输入。当 `Named-pipe` 中不再有数据时，`exec_with_piped` 重新打开管道，等待下一份数据到来。它所运行的命令结束时，`exec_with_piped` 退出。
]

我在 SunSparc Solaris 2.4 和 SunOS 4.1.1、DEC Alpha/Digital Unix V3.2、FreeBSD 2.0.5 以及 Sequent S81/Dynix V3.1.4 上测试过 `exec_with_piped`。最初的代码是在 SGI IRIX 4.x 上写的。代码一直都能工作。有了它，就能做一些不那么简单的事，如下面的例子。

例 1：从 httpd 取得“根”页面，并为它建立索引

```bash
#!/bin/sh
 http_server=replicant.csci.unt.edu
 mknod /tmp/mypipe p
 exec_with_piped /tmp/mypipe "telnet $http_server 80" | indexing-code
                        > index-file &
 echo "GET / HTTP/1.0" > /tmp/mypipe
 echo "" > /tmp/mypipe
 wait
```

同样，也可以从 httpd 取得任何其他页面（或者下载一个网站的所有页面）。

例 2：

```bash
/etc/mknod FIFO-PIPE p
exec_with_piped FIFO-PIPE "rsh some.host Mathematica" &
echo "Mathematica-command-1" > FIFO-PIPE
        # ……在屏幕上查看结果……
echo "Mathematica-command-2" > FIFO-PIPE
        # ……在屏幕上查看结果……
        # ……
cat file-with-Mathematica-commands > FIFO-PIPE
        # ……在屏幕上查看结果……
echo "Quit" > FIFO-PIPE
```

其实，许多年前我就是因为这个才干起管道工这一行的。Mathematica 的行编辑器很讨厌。有了 `exec_with_piped`，我就能使用 tcsh 的历史和行编辑功能了……

最复杂的例子，涉及不那么简单的客户端－服务器交互：通过 telnet 与 NNTP 服务器交谈，打印给定新闻组前 5 篇文章的主题字段。这里，客户端必须真正听取服务器对它的提问所作的答复，再利用先前答复中的信息来拟定下一个提问。也就是说，这个例子展示了“代理”之间真正#emph[双向]的通信。

实现这个例子的 /bin/sh 脚本 `nntp_scripting.sh` 虽然相当小，仍然超过 5 行。它可以（免费）下载，见下文。运行脚本之前，请不要忘记调整 NNTP 主机（即运行 NNTP 服务器的主机）的名字。

再说一遍，要得到所有这些能交谈的代理的功能，只需编译一个简单的 C 代码文件，不需要安装 Tcl（/Expect）等。

顺便说一句，很容易在 `nntp_scripting.sh` 中加上几行，询问用户喜欢哪篇文章。脚本可以把“`head 所选编号`”和“`body`”推入 NNTP 的管道，取得文章的文本并显示。这样，`nntp_scripting.sh` 用起来就像 rn 了。可它只不过是个 Bourne sh 脚本！

`nntp_scripting.sh` 和 `exec_with_piped.c` 的代码可从 #link("https://okmij.org/ftp/packages/pipe_scripting.shar") 下载。该 FTP 站点上还有些什么，见 #link("https://okmij.org/ftp/")。
