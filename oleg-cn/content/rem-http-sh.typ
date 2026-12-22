#import "../common.typ": *

= 基于 HTTP 的远程“命令提示符”（伪 telnet） <oleg-rem-http-sh>

#note[原文：#link("https://okmij.org/ftp/Rem-http-sh.html")[Remote "command prompt" (pseudo-telnet) over HTTP]，作者最后更新于 1999 年 7 月 4 日。]

HTTP 能做的远不止提供网页。说实在的，它就是寻常百姓用的 #emph[9P]。例如，HTTP 可以轻而易举地支持“远程 shell”连接，即便是在异种平台（如 Mac、UNIX、WinNT）之间。实现如此简单，着实令人着迷——想想它提供的能力，就更是如此。

下面的“框架集”是一次远程 shell 会话的快照：Mac 上运行的浏览器显示着从一台 Linux 机器上取来的网页表单；表单的 `ACTION` 是 WinNT 服务器上由 IIS 执行的 CGI 脚本 `do-sh.pl`。

和普通的 #emph[rsh] 一样，这个设施并不维持真正的远程会话，没有持久的当前目录和其他环境。不过 `do-sh.pl` 确实会记一份会话日志，记下所有执行过的命令及其结果。这个脚本在 UNIX 和 WinNT 下都能运行。在一定程度上，它让你可以通过 Web 界面管理一台远程计算机（例如 WinNT 计算机）：从#emph[任何] Web 浏览器，都可以在目标计算机上输入‘`net view`’‘`net users`’‘`net share`’‘`dir \\enterprise\temp`’‘`del`’等 WinNT 命令。前提是目标机器给了 `do-sh.pl` 必要的权限。好在授权、认证之类的负担用不着我们自己来扛——只需依靠每个 HTTP 服务器都已内置的大量设施。

（原文此处嵌着一个网页表单，提交到 `http://your.host/cgi-bin/admin/do-sh.pl`，结果显示在名为 `sh-result` 的框架中。表单有这几项：会话文件名（“Your session file”）；显示会话文件的最后几行（“Display … lines of your session file”，默认 20 行）；一个复选框“运行命令前清空日志”（“Clear the log before running the command”）；一个输入命令的文本区，预填着 `dir \\enterprise\temp`；以及 do-tail、提交和重置三个按钮。表单下面是一次会话的输出：）

```
>>>> net view
Server Name            Remark
----------------------------------------------------------------
\\DOUG
\\ENTERPRISE
\\NT-NITES
\\PCGINT
The command completed successfully.


>>>> dir \\enterprise\temp
 Volume in drive \\enterprise\temp is MICRON
 Volume Serial Number is 4109-1B07
 Directory of \\enterprise\temp

09/02/97  01:08a        <DIR>          .
09/02/97  01:08a        <DIR>           ..
04/28/98  04:49p                10,752 ~DFD6F2.tmp
04/27/98  04:22p                10,752 ~DF6E4A.tmp
04/28/98  06:34a                     0 ~DFD760.tmp
03/09/98  11:45a                 1,099 mso254.csv
12/23/97  08:05a        <DIR>           VBE
04/29/98  06:36a                10,752 ~DF8987.tmp
04/29/98  06:36a                     0 ~DF89C3.tmp
```

== 版本

当前版本为 1.3，1998 年 5 月。

== 参考文献

#link("https://okmij.org/ftp/Perl/do-sh.pl-txt")[`do-sh.pl` 脚本本身]（`.pl`，5K）

本页的源文件里有一个网页表单，可以从那里调用上面的 CGI 脚本。

=== 其他参考文献

“Announce: HTTP VFS: Midnight Commanding remote \*WinNT\* files”， \
发表在 `comp.os.linux.development.system, comp.infosystems.www.misc, comp.os.linux.misc, comp.client-server, comp.os.misc, comp.os.ms-windows.networking.misc` 新闻组上的一篇 USENET 文章，1998 年 5 月 17 日（星期日）19:55:18 GMT。
