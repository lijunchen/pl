#import "../common.typ": *

= 操作系统与系统程序设计 <oleg-os>

#note[原文：#link("https://okmij.org/ftp/OS.html")[Operating Systems and Systems Programming]，作者最后更新于 2020 年 11 月 4 日。]

原页面的目录列出了以下各项：

- #link("https://okmij.org/ftp/continuations/zipper.html#context-OS")[操作系统中的定界 continuation]（已收入本文集的《通用 zipper：遍历的上下文》）
- #link("https://okmij.org/ftp/continuations/zipper.html#zipper-fs")[基于 zipper 的文件服务器／操作系统]（已收入本文集的《通用 zipper：遍历的上下文》）
- #link("https://okmij.org/ftp/HTTP-VFS.html")[建立在 HTTP 之上的可扩展虚拟文件系统／网络文件系统]（已收入本文集的《HTTP 虚拟文件系统》）
- #link("https://okmij.org/ftp/syscall-interpose.html")[打开扩展文件名]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》），以及如何不打补丁，在链接时从用户层截获系统调用、介入库函数的调用
- #link("https://okmij.org/ftp/ML/myawk/index.html")[不用进程、管道或 shell 实现 shell 的流水线]（已收入本文集的《在 OCaml 中写类似 shell、AWK、Perl 的脚本》）
- #link("https://okmij.org/ftp/Streams.html")[分层 I/O：增量的多层输入处理]（已收入本文集的《流与增量处理》）
- #link("https://okmij.org/ftp/DreamOS.html")[终极操作系统之梦]（已收入本文集）
- #link("https://okmij.org/ftp/Communications.html")[网络与通信]（已收入本文集的《通信》）
- 用 C++ 写的简单操作系统内核
- Macintosh 软件

== 用 C++ 写的简单操作系统内核

这又是一个类 UNIX 的玩具操作系统，运行在仿真的硬件上。它是由一个课程项目扩充而来的，所以体系结构、指令集和要实现哪些系统调用，都由不得我选择。

要点：带信号量、虚拟内存和异步 I/O 的类 UNIX 操作系统内核，硬件仿真器，操作系统和硬件都采用“总线”这一范式，可以扩展到多处理器体系结构。

这个项目是 1992 年秋天做的。

=== 版本

当前版本为 1.1，1992 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/cpp-digest/toy_OS.txt")[`toy_OS.txt`]（已收入本文集的《C++ 的确适合写操作系统内核：玩具操作系统 toy_OS》）（8K） \
C++ is good for writing OS kernels. Here's an example（C++ 很适合写操作系统内核，下面就是一例） \
1994 年 9 月 13 日（星期二）09:43:22 CDT 贴在新闻组 comp.lang.c++ 上的文章

#link("https://okmij.org/ftp/packages/toyOS.cpp.tar.gz")[`toyOS.cpp.tar.gz`]（158K） \
完整的源代码包、示例程序、执行踪迹及其分析 \
发表于 comp.sources.misc，第 44 卷，第 53–56 期

== Macintosh 软件

=== 检测卷的挂载

检测到有新卷挂上来，就“双击”该卷上某个“标准”位置的文档或应用程序。可以用这个应用程序告诉用户（学生）某个卷上新添了些什么，或者该怎么用这个卷。每当这个（文件服务器上的）卷挂载上来，被“点击”的文档可以是一则简单的今日消息，也可以是一个应用程序，帮学生做些使用该卷前的准备工作。一个与众不同的特点是动态地给系统陷阱打上临时补丁——不必重新启动系统，守护进程退出时补丁就卸掉了。1994 年 3 月。

#link("https://okmij.org/ftp/packages/DetectNewVolume.cpt.hqx")[`DetectNewVolume.cpt.hqx`]（80K）

=== 保存和恢复 PRAM 与扩展 PRAM

极为详尽地说明 `xPRAM` 是什么，里面有什么，怎么读写。

#link("https://okmij.org/ftp/xPRAM.html")[`xPRAM.html`]（已收入本文集的《扩展 PRAM》）

=== 由 AliasRecord 得到文件的全路径名

由相应的 `AliasRecord` 或 `FSSpec` 确定文件的全路径名。在处理 `odoc`、`pdoc` 或其他任何与文件有关的 AppleEvent 时，这个函数特别有用。1996 年 6 月。

#link("https://okmij.org/ftp/packages/alias_to_fname.cc")[`alias_to_fname.cc`]（6K）

=== 从正在运行的程序里“双击”文件

给这个简单的函数一个文件名，它就启动该文件的创建者应用程序，让那个程序来处理这个文件。也就是说，它让 Finder 做你双击图标时 Finder 通常会做的事。要打开的文件或文件夹的名字可以指定为 ASCII 的 C 字符串，也可以指定为 `FSSpec`。此外还有把 `FSSpec` 转换成全路径名，以及找出 `System Folder` 的全路径名的代码。1996 年 6 月。

#link("https://okmij.org/ftp/packages/launch-creator.cpt.hqx")[`launch-creator.cpt.hqx`]（24K）

=== 我自己的“标准”程序设计环境

处理 Mac 上几件常见杂务的 C++ 实用函数和类。其中有发送同步和异步通知，在警告框里做 `printf()`，以及自动把 C 字符串转换成 Pascal 字符串。还包括处理必须支持的 Apple 事件 `OpenApplication`、`{Open|Print}Document` 和 `Quit` 的代码，以及取得拖放到应用程序上的那些文件的模板。

#link("https://okmij.org/ftp/packages/mymenv-notify.cpt.hqx")[`mymenv-notify.cpt.hqx`]（40K）

=== 随机挑一个声音来播放

从一个装着声音文件的文件夹里，或从一个或几个资源包（suitcase）里挑出声音。用来做开机时运行的应用程序倒不错。1993 年 11 月。

#link("https://okmij.org/ftp/packages/sound-at-random.cpt.hqx")[`sound-at-random.cpt.hqx`]（87K）
