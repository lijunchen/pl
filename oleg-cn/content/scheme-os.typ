#import "../common.typ": *

= 文件、目录、网络及其他 OS/POSIX 接口 <oleg-scheme-os>

#note[原文：#link("https://okmij.org/ftp/Scheme/OS-interf.html")[File, directory, network, and other OS/POSIX interfaces]，作者最后更新于 2004 年 7 月 4 日。]

从 Scheme 系统里访问进程、文件、目录、通信管道以及其他外部对象。

- 扫描 `UNIX`（`POSIX`）目录
- 取得文件状态信息
- POSIX 接口 \
  包括进程间“通信” `OS:within-critical-section`，以及经由 TCP、单向和#emph[双]向管道的读写。
- 端口与增强的 I/O
- 信号与线程
- #link("https://okmij.org/ftp/Scheme/web.html")[网络、HTTP 与 CGI 程序设计]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）
- #link("https://okmij.org/ftp/syscall-interpose.html")[把单向、双向和 TCP 管道当作普通文件]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》）来读写

== POSIX 接口

一组#emph[原生的] Scheme 过程，用来访问常见的 POSIX 库功能和 UNIX 系统调用：

/ 时间与计时: `OS:time`、`OS:sleep`、`OS:cftime`（把日期和时间表示成各种格式的串）、`OS:string->time`
/ 文件与目录: `OS:remove`、`OS:rename`、`OS:umask`、`OS:tmpnam`、`OS:file-exists?`、`OS:file-length` \
  `OS:remove-at-exit` \
  `OS:chdir`、`OS:ch-mk-dir`、`OS:ch-parent-dir`、`OS:getcwd` \
  `OS:stderr->file`（把标准错误重定向到一个文件；文件以追加方式打开，必要时新建） \
  `OS:ftell`、`OS:fseek-abs`
/ 进程与环境查询: `OS:getuid`、`OS:geteuid`、`OS:getgid`、`OS:getegid`、`OS:getpid`、`OS:getppid`、`OS:getpgrp` \
  `OS:getenv`、`OS:putenv`
/ 格式化函数: `OS:flonum->sprintf`、`OS:int->sprintf` \
  `OS:strtod`
/ #emph[进程间通信与同步]: `OS:within-critical-section` \
  `OS:within-timeout` \
  `OS:set-keep-alive` \
  `OS:waitpid`
/ 杂项: `OS:strerror`、`OS:system`

源代码里有这些接口的详尽说明。

=== 版本

当前版本为 3.3，2003 年 8 月 11 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/OS-spec.scm")[OS-spec.scm]（24K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vipc.scm")[vipc.scm]（2K） \
验证 `OS:within-critical-section` 和 `OS:within-timeout`。

#link("https://okmij.org/ftp/Scheme/tests/vext-io.scm")[vext-io.scm]（15K） \
验证 `OS:remove-at-exit`，以及经由 TCP、单向和双向管道的读写。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）

== 扫描 `UNIX`（`POSIX`）目录

以及取得文件状态信息

——扩展过程：`OS:for-each-file-in-directory DIR-NAME PROC`

- 逐个扫描给定目录中的文件，对每个文件调用过程 `PROC`
- 返回由 `PROC` 的结果组成的表
- 过程 `PROC`：
  - 拿到的参数是一个 `file-info`“对象”，描述正在扫描的文件
  - 如果 `PROC` 返回
    - `#f`，就终止对目录的扫描
    - `'()`，就继续扫描，\
      但 `OS:for-each-file-in-directory` 累积的 `PROC` 结果表里不添加任何东西
    - 其他任何值，都追加到表里

交给 `PROC` 的 `file-info` 对象是下面这个过程的结果：\
——扩展过程：`OS:make-file-info FILE-PATH`

这个对象接受以下“消息”：

/ `'name`: 返回文件名
/ `'link-count`: 返回文件的链接计数
/ `'directory?`: 文件是目录时为 `#t`
/ `'block-special?`: 文件是块设备特殊文件（如 `/dev/dsk` 下的那些）时为 `#t`
/ `'char-special?`: 文件是字符设备特殊文件（如 `/dev/tty`）时为 `#t`
/ `'regular-file?`: 文件是普通的正规文件时为 `#t`
/ `'pipe?`: 文件是通信（`FIFO`）管道时为 `#t`
/ `'mtime`: 返回文件的修改时间，一个 `BIGNUM`（更一般地说，一个数），即从 1970 年 1 月 1 日起算的秒数（见 `man time(2)`）
/ `'atime`: 返回最后一次（读）访问文件的时间
/ `'ctime`: 返回文件的“创建”时间
/ `'size`: 返回文件大小
/ `'uid`: 返回属主的 `uid`
/ `'gid`: 返回属主的 `gid`（组号）
/ `'perm`: 返回一个谓词。谓词接受两个符号参数：#emph[谁]（`'owner`、`'group` 或 `'others`）和#emph[操作]（`'read`、`'write` 或 `'exec`），回答#emph[谁]能否对该文件做此#emph[操作]

所有 I/O 错误都引发 `##SIGNAL.IO-ERROR`，可以用 `##catch` 捕获。

验证代码 #link("https://okmij.org/ftp/Scheme/tests/vreaddir.scm")[#strong[vreaddir.scm]] 是使用这些函数的好例子；注意其中有个测试用例，用 `OS:for-each-file-in-directory` 冒充 UNIX 命令“`ls -l .`”。

这些函数用到了 Gambit 的 `Scheme/C` 外部函数接口。

当前版本：1997 年 4 月 7 日 \
点击#link("https://okmij.org/ftp/Scheme/lib/readdir.scm")[下载] #strong[readdir.scm] 及验证代码 #link("https://okmij.org/ftp/Scheme/tests/vreaddir.scm")[#strong[vreaddir.scm]]。

== 端口与增强的 I/O

下面这些较高层的 I/O 过程概括了输入输出中几种常见的模式。实践证明它们用起来方便，而且高效：每个过程都有慢速路径和快速路径两种实现。慢速路径的代码适用于任何 I/O 端口，能在任何 R4RS 以上的 Scheme 系统上运行；快速路径专用于 Gambit 和流端口。过程自己会选择正确的（也就是最优的）执行路径。

/ `write-substring STR I J PORT`: 把 `(substring STR I J)` 写到输出端口 `PORT`。`PORT` 是 I/O 流端口时，执行高效的快速路径代码。
/ `write-string STR PORT`: 借助上面的 `write-substring` 过程，把串 `STR` 写到输出端口 `PORT`。
/ `port-copy IN-PORT OUT-PORT [NUMBER]`: 把字符从 `IN-PORT` 复制到 `OUT-PORT`，直到遇上 EOF 或复制满 `NUMBER` 个字符，以先到者为准。遇到 EOF 时，过程返回 eof 对象；否则返回 0（剩余计数）。也可能引发 I/O 错误信号。 \
  `IN-PORT` 和 `OUT-PORT` 都是流端口时，走极其高效的快速路径，数据完全不必在 Scheme 与 C 两个环境之间搬动。

=== 版本

当前版本为 3.0，2001 年 5 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/OS-spec.scm")[OS-spec.scm]（19K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vext-io.scm")[vext-io.scm]（15K） \
验证代码和基准测试。基准测试表明，`port-copy` 的快速路径可以比慢速路径快 100 倍！

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）

== 信号与线程

处理 Unix/Posix 信号，Scheme 并没有标准的办法。不过许多实现（如 Gambit）允许用户指定一个 thunk，每逢信号、定时器中断或其他外部情况发生时就执行它。

顺带一提，这样一来，线程调度系统之类的东西就可以直接用 Scheme 写了。信号处理程序返回时，被中断的计算就会接着运行；所以信号处理程序可以拿自己的 continuation 来切换线程。下面那篇文章里的清单 1 演示了这个想法。它用的是非抢占式的“中断”，所以应该能在每个 Scheme 系统上运行。如果你碰巧有 Gambit-C 系统，还可以把清单 2 插到清单 1 中注明的地方，换来的是：用户定义的信号一到，就#emph[抢占式地]重新调度。用“`kill -USR1 pid`”就能让一个线程切换到另一个线程。

=== 版本

当前版本为 1.1，2000 年 2 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/exceptions-threads.txt")[一篇 USENET 文章，含完整代码和运行记录]（已收入本文集的《用信号处理器切换线程》）（纯文本文件）

=== 其他档案中的资料

新闻组 comp.lang.scheme \
文章“Re: exception handling in scheme”，2000 年 2 月 26 日星期六 02:50:00 GMT 贴出。

== 对 `Gambit-C` 外部函数接口的补充

在 32 位 C 无符号整数与 Scheme 的数之间提供#strong[完整的]映射。#emph[现在]，C 整数一旦大到 Scheme 的 `FIXNUM` 装不下，就创建相应的 `BIGNUM`。反过来，`BIGNUM` 和 `FIXNUM` 都可以转换成 C 的 `unsigned int`（当然得装得下）。 \
当前版本：1996 年 5 月 3 日 \
点击#link("https://okmij.org/ftp/Scheme/c-intf-add.c")[下载] #strong[c-intf-add.c]
