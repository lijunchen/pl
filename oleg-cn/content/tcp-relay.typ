#import "../common.typ": *

= 用有限自动机异步转发 TCP 分组 <oleg-tcp-relay>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/tcp_relay.txt")[async relaying of TCP packets by a Finite Automaton \[small example\]]，1995 年 2 月 1 日发布在新闻组 comp.lang.c++ 上。索引页条目见 #link("https://okmij.org/ftp/Communications.html#tcp-relay")[Relaying TCP packets]（已收入本文集的《通信》）。]

这是一段既简单又高级（而且能工作）的代码，在两台不同的计算机（或两个不同的端口）之间转发 TCP 分组。说它“高级”，是因为它使用信号驱动的 I/O 和有限状态机。其余部分都很简单：程序监听端口 `Listen_port`。得到连接之后，它自己连接到 `Target_host:Target_port`；如果一切顺利，就在两个连接之间转发分组，并把收到和发送的所有分组记入日志。两个连接都（正常或接近正常地）关闭之后，程序重新监听。

程序可能的用途：把分组从一个端口转发到另一个端口（比如，有些网络纳粹站点企图阻止人们玩 MUD，愚蠢地用防火墙拦住通往“可疑”端口的所有连接，通常是 6000 以上的端口）。于是，可以在（防火墙外面的）某台计算机上运行这个程序，让它从某个合法的端口（如 25 或 119）接收分组，再转发到 MUD 机器上“真正的”端口，如 9000 左右。

另一种可能的用途（其实这正是我写这个程序时所想的），是窥探协议，比如取得两台主机之间 HTTP 交谈的“副本”（顺便说一句，这很能说明问题）。

这个程序的特色是异步地（在收到 SIGIO 时）读取通信通道。程序大部分时间都在睡觉（不占用任何 CPU 时间），只有当某个通道中出现分组时才醒来。代码还含有一个相当完整的 TCP（流）套接字类库。代码的另一个特色，是用有限状态机来作转发并处理所有可能的特殊情况。

实现了如下的 TCP 类层次结构：

```
IPaddress -> SocketAddr -> StreamSocket -> {Listen,ConnectingSocket}
```

构造这些对象时，会适当地、透明地完成域名解析、创建套接字、绑定和监听。所以，上面这些类可以省去一些枯燥的杂务。

代码的“高级”特性，是以类方法作为 SIGIO 信号处理器，以及在有限状态机“程序”中使用方法指针（作为 FSM 步骤的“演员”）。此外，代码中到处都是这样的东西：

```cpp
StreamSocket::ReadResult read_result =
  (id == id_sock1 ? sock1 : sock2).read(buffer,IO_buffer_size);
```

（我这样写，是为了追忆 Algol-68〈叹气〉或 ML）。

代码已发布到 comp.sources.misc，也可从 #link("ftp://replicant.csci.unt.edu/pub/oleg/tcp_relay.shar") 取得。但愿它能充当一个有用的小例子。
