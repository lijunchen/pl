#import "../common.typ": *

= 我对会议、报告和论文的评论、印象与综述 <oleg-impressions>

#note[原文：#link("https://okmij.org/ftp/Computation/Impressions/")[My Comments, Impressions, Summaries of conferences, talks, and papers]（页面标题 Summaries and Reviews），作者最后更新于 2026 年 8 月 6 日。]

原页面的目录列出了以下各项：

- #link("https://okmij.org/ftp/Computation/Impressions/PrincipiaMathematica.html")[《数学原理》既现代又深刻]（已收入本文集的《〈数学原理〉既现代又深刻》）
- #link("https://okmij.org/ftp/Computation/Impressions/Clastic.html")[生成纹理的函数式方法]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/Impressions/ACL2.html")[J. Strother Moore：NQTHM 与 ACL2 定理证明器的历史与教训]（已收入本文集的《J. Strother Moore：NQTHM 与 ACL2 定理证明器的历史与教训》）
- Pixar 的软件开发，学术界对工业界有多大用处，以及 USENIX 2006 的其他报告摘要
- Neal Stephenson 的主题报告，逻辑文件系统，以及 USENIX 2003 的其他报告摘要
- 线程的局限，以及 USENIX 2002 的其他报告摘要
- 协议设计，操作系统程序设计中的闭包，以及 USENIX 2001 的其他报告摘要
- #link("https://okmij.org/ftp/Computation/Impressions/ILC02.html")[国际 Lisp 会议 ILC 2002 的一天]（已收入本文集的《国际 Lisp 会议 ILC 2002 的一天》）

== 协议设计，操作系统程序设计中的闭包，以及 USENIX 2001 的其他报告摘要

下面的文档汇集了我对 USENIX 2001 年度技术会议（2001 年 6 月 28–30 日，马萨诸塞州波士顿）的报告摘要和主观印象。Radia Perlman 讲协议设计中的迷思、失误与口耳相传的说法，是这次会议上最好的、让人长见识最多的报告，更不用说也是最有趣的了。我头一回意识到，现有的 TCP/IP 框架从技术上说并非最好的解决办法，而且问题重重（比如与多播有关的问题）。早就有好得多的办法，比如 CLNP。可惜，它们纯粹出于政治原因被否决了。

另一个值得一提的报告是 David Mazieres 讲用户层文件系统工具包。用这个叫作 SFS 的工具包，可以写异步的 RPC 服务器，比如用户层的 NFS 守护进程。异步 RPC 程序设计大体上遵循 continuation-passing style。因此，这个工具包用上了 C++ 模板的种种巧技，来创建（部分求值后的函数的）闭包，捕获 continuation，以及做基于引用计数的自动内存管理。讨论时，有人问，像 SFS 这样既有用又人人需要的工具包，为什么以前没人实现过？David Mazieres 回答说，他起初试着用纯 C 来写 SFS。给闭包和 continuation 做内存管理，复杂得令人咋舌。他只好放弃。David Mazieres 说，直到现在，C++ 有了诸如模板的部分实例化之类的特性，才有可能写出那些管理内存、处理 continuation 的巧妙代码。听了这个回答，人自然要问：何不改用一种更好的语言，一种内建了垃圾回收、闭包和 continuation 的语言？

文档中有以下各篇报告的摘要：

- 主题报告。Linux：一股足以改变格局的战略力量
- #emph[协议设计中的迷思、失误与口耳相传的说法]
- #emph[用户层文件系统工具包]
- LOMAC——让人受得了的强制访问控制（MAC）
- TrustedBSD：给 FreeBSD 加上可信操作系统的特性
- 安全增强的 Linux
- Plan9/Inferno
- 在 PalmOS 上写脚本
- Nickle：语言原理与实用问题
- NetBSD 的 rc.d 系统的设计与实现
- 为 LinuxThreads 程序在用户层设置检查点
- malloc 就没有碎片吗？
- Super-BSD BOF
- WinCE 与 Palm、Newton 的手写识别之比较
- 把应用程序关进沙箱
- 构建安全的 Web 浏览器
- Citrus 项目：让 BSD 操作系统真正支持多种语言
- 对指令编码做逆向工程
- 用于脚本语言扩展的内嵌式出错恢复与调试机制
- 交互式地同时编辑多块文本
- 基于内存的高性能 Web 服务器：内核与用户空间的性能
- 用反向缓存为 Web 服务器加速
- Web 代理的存储管理
- 主动内容：了不起的技术，还是迫在眉睫的灾难？
- 虚拟机的未来：VMware 的看法

=== 版本

当前版本为 1.0，2001 年 7 月 6 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/Impressions/USENIX01-impressions.txt")[`USENIX01-impressions.txt`]（已收入本文集的《USENIX 2001 年度技术会议报告摘要》）（36K） \
报告摘要集（提纲形式）

== 线程的局限，以及 USENIX 2002 的其他报告摘要

下面列出的文档汇集了我对 USENIX 2002 年度技术会议（2002 年 6 月 14–16 日，加州蒙特雷）的报告摘要和主观印象。有好几篇报告都谈到了线程。这些报告也许无意间证实了 John Ousterhout 到底还是对的：就大多数用途而言，线程实在是个馊主意。好几篇报告说明了为什么系统开发者和内核高手应当懂得 continuation。一位 C 程序员，同时也是一位资深的 X Window 开发者，提出了另一个值得注意的看法：单单把形式规约写下来，就真的会冒出好主意来。软件工程师和开源软件开发者应当用数学和逻辑。

文档中有以下各篇报告的摘要：

- 主题报告：互联网即将迎来寂静的春天
- Tcl 的交互式三维图形应用
- #emph[AGFL 文法实验室]
- Plan9 与 Inferno
- 空中交通管理系统入门
- 未来将至：X Window 系统该往何处去
- XCL：XCB 的 Xlib 兼容层
- Biglook：Scheme 程序设计语言的窗口部件库
- BSD BoF
- NetBSD 操作系统上调度器激活机制的一种实现
- 用 FreeBSD 和 802.1x 在公共无线局域网上做授权和计费
- OpenBSD 有状态分组过滤器（pf）的设计与性能
- 增强 NFS。跨管理域访问
- Ningaui：商用 Linux 集群
- CPCMS：基于密码学名字的配置管理系统
- X 遇上 Z：有 POSIX 线程时如何验证正确性
- Cyclone：C 的一个安全方言
- #emph[无需手工管理栈的协作式多任务]
- 改进嵌入式实时系统中进程间通信的无等待算法
- 特别闭幕报告：苍蝇怎么飞？

=== 版本

当前版本为 1.0，2002 年 8 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/Impressions/USENIX02-impressions.txt")[`USENIX02-impressions.txt`]（已收入本文集的《USENIX 2002 年度技术会议报告摘要》）（58K） \
报告摘要集（提纲形式）

== Neal Stephenson 的主题报告，逻辑文件系统，以及 USENIX 2003 的其他报告摘要

下面汇集了我对 USENIX 2003 年度技术会议（2003 年 6 月 12–14 日，得克萨斯州圣安东尼奥）的报告摘要和主观印象。有两篇报告特别出色。头一篇是 Neal Stephenson 的主题报告。他写了《Cryptonomicon》《Snow Crash》《The Diamond Age》和即将出版的《Quicksilver》。这篇报告很有见地，一开头他就指出，程序员和职业作家颇有些共同之处。特别是，两者都在脑子里构造复杂的结构，然后又都得靠键盘，一次按一个键，把那些结构串行化。Neal Stephenson 批驳了所谓的蒸馏论，讲得很有说服力。这个理论在写软件这一行里，对应于软件开发方法学，或者说#emph[流程]。好书可不是拿一份糟糕的草稿，有系统地一遍遍加工而写成的。同样，指望一群蹩脚的程序员照着一套系统的流程走，到头来能做出好软件来，也是枉然。Neal Stephenson 还强调，得给想法一点时间，让它们在潜意识里成熟。这样一来，浮到意识层面上来的就只有好想法。

最有新意的报告是 Yoann Padioleau 和 Olivier Ridoux 的“逻辑文件系统”。这篇报告试图把文件系统从层次数据库和网状数据库的时代带进关系数据库、进而是#emph[演绎]数据库的时代，同时又把我们熟悉的 `cd`、`ls`、`mkdir`、`mv` 接口、文件路径和 shell 的通配模式都保留下来。中心思想是按最一般、最有意义的属性，自动把查询结果分成一组组可以逐级游历的“子目录”。把 Prolog 解释器嵌入文件系统，把文件路径看作逻辑公式，都很有见地，颇能给人启发。这个文件系统已经实现，实际用过，性能也很好。

文档中有以下各篇报告的摘要：

- 主题报告。#emph[Neal Stephenson：作为作家的程序员。头一回就做对]
- #emph[逻辑文件系统]
- 让操作员也能撤销操作：构建支持撤销的电子邮件存储系统
- 根据连接模式给企业网内主机的角色分类
- 一种协作式互联网备份方案
- 无处不在的网络走向融合：无线网络安全的未来
- 给我们这些普通人讲网络程序设计
- 就地 Rsync：移动和无线设备的文件同步
- 通过检测相似性做应用专用的差分编码
- 在分布式文件系统中择机利用按内容寻址的存储
- StarFish：高可用的块存储
- 安全而灵活的全球文件共享
- 加密磁盘驱动程序
- OpenBSD 密码学框架的设计
- 用二进制重写防御基于栈的缓冲区溢出攻击
- 让 Web 代理更快的内核支持
- 事件驱动程序的多处理器支持
- Linux 上的 POSIX 访问控制表
- Privman：划分应用程序的库
- TrustedBSD MAC 框架：FreeBSD 5.0 的可扩展内核访问控制
- 在 Linux 2.5 内核中对 System V 的进程间通信采用读—复制—更新技术
- NetBSD 操作系统上用户层可重启原子序列的一种实现
- 在可伸缩的 K42 内核上提供 Linux API
- BSD SuperBOF
- Plan9

=== 版本

当前版本为 1.0，2003 年 7 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/Impressions/USENIX03-impressions.txt")[`USENIX03-impressions.txt`]（已收入本文集的《USENIX 2003 年度技术会议报告摘要》）（57K） \
报告摘要集（提纲形式）

== Pixar 的软件开发，学术界对工业界有多大用处，以及 USENIX 2006 的其他报告摘要

这是我参加 USENIX 2006 年度技术会议（2006 年 6 月 1–3 日，马萨诸塞州波士顿）的主观随记。这些笔记概述了特邀报告和专题讨论，特别是 Pixar 动画工作室技术副总裁 Greg Brandeau 的报告。他讲了制作动画电影的整个过程，支撑这个过程的软件和硬件，以及 Pixar 需要软件开发者帮些什么忙。另有两场专题讨论也值得一提，谈的是开源的商业模式，以及大学里（系统方面的）教学和研究对工业界有多大用处。

=== 版本

当前版本为 1.0，2006 年 6 月 17 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/Impressions/USENIX06-impressions.txt")[`USENIX06-impressions.txt`]（已收入本文集的《USENIX 2006 笔记》）（27K） \
报告摘要集（提纲形式）
