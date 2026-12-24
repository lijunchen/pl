#import "../common.typ": *

= c++advio：高级输入输出、算术压缩与网络的 C++ 类库 <oleg-cppadvio>

#note[原文：#link("https://okmij.org/ftp/cppadvio.README.txt")[Service C++ functions and classes: “advanced” i/o, (arithmetic) compression, and networking]，2.7 版，2005 年 6 月 26 日。索引页条目见 #link("https://okmij.org/ftp/Communications.html#cpp.advio")[Advanced i/o, Networking, and Arithmetic Compression classlib]（已收入本文集的《通信》）。]

== 平台

我亲自在下列平台上编译并测试过这个软件包：

- i686/FreeBSD 4.9，gcc 3.2 和 gcc 2.95.2
- i686/Linux 2.4.21，gcc 3.2.3

我收到报告说，这个库能在 Fedora Core 2 上用 GCC 3.3.3 和 3.4.0 编译并通过测试。

先前的版本（2.6）还能在下列平台上工作：

```
Sun Ultra-2/Solaris 2.6, gcc 2.95.2
i686/FreeBSD 4.0, gcc 2.95.2
i686/Linux 2.2.14, gcc 2.95.2
WinNT, Visual C++ 6.0

BEOS R4b4
SunSparc20/Solaris 2.4, gcc 2.7.2, libg++ 2.7.1
SunSparc20/Solaris 2.3, SunPro C++ compiler
HP 9000/{750,770,712}, HP/UX 9.0.5, 9.0.7 and 10.0,
                        gcc 2.7.2, libg++ 2.7.2
PowerMac 7100/80, 8500/132,
Metrowerk's CodeWarrior C++, v. 7 - 11
Intel, Windows95, Borland C++ 4.5/5.0
（二进制后来在 Windows NT 4.0 beta 下运行）
```

据我所知，软件包也能在 DEC Alpha 和 Concurrent Maxion 8000/RTU 6.2V25 上工作（都用 gcc 2.7.2 编译器）。

== 验证文件

验证文件是 vmyenv、vendian_io、vendian_io_ext、vhistogram、varithm、vTCPstream、vTCPstream_server 和 vvoc。

请别忘了编译并运行它们，详情见 Makefile 中的注释。验证代码检查软件包中的所有函数是否都已编译并正确运行。这些代码也可以充当例子，说明怎样使用软件包中的类和函数。

发行版为每个验证程序附带一个相应的 `*.lst` 文件，含有该验证代码在某个平台（确切地说是 Sun Ultra-2/Solaris 2.6）上产生的输出。这些文件可供参考，也可以作为回归测试的基准。

== 亮点与惯用法

=== 扩展文件名

软件包增加了对“扩展”文件名的支持，即开头或末尾带有管道符号（“`|`”），或以前缀“`tcp://`”或“`ltcp://`”开头的文件名。可以打开这些“文件”来读、写，甚至又读#emph[又]写。

```cpp
EndianIn istream;
istream.open("gunzip < /tmp/aa.gz |");
EndianOut stream("| compress > /tmp/aa.Z");
image.write_pgm("| xv -");
FILE * fp = fopen("tcp://localhost:7","r");
fstream fp("| cat | cat",ios::in|ios::out);
```

“管道”可以是单向的，也可以是双向的。“管道式的”文件名其实是命令，传给在子进程中启动的 `/bin/sh`。进程的 stdin、stdout 或两者都接到管道或双向套接字上，并作为“文件描述符”返回给用户。代码 `vendian_io.cc` 展示了使用各种扩展文件名的许多例子。

这项扩展是在尽可能低的层次上实现的，恰好在打开文件的请求到达操作系统之前。函数 `sys_open()`（在源文件 `sys_open.c` 中）充当“补丁”：也就是说，如果用 `sys_open()` 代替 `open()` 来打开文件，就会得到 `open()` 的全部功能，外加扩展文件名。

Makefile 中有一些“黑魔法”，说明怎样不改动任何系统代码，就用 `sys_open()` 实际上“替换”标准的 `open(2)` 函数（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》）。这种替换完全安全，除了普通用户已有的权限之外，不需要任何额外的特权或许可。有了这种替换，#emph[不管]怎样打开文件，是用 `open()`、`fopen()`、`fstream()` 还是其他，都可以给出扩展文件名，享受它们的功能。

=== 以显式的字节序读写短整数和长整数

```cpp
EndianOut stream("/tmp/aa");
stream.set_littlendian();
stream.write_long(1);
```

这就是说，1 将作为长整数写出，最低有效字节在前，#emph[不论]代码在哪种计算机（计算机体系结构）上运行。要确保含有算术数据的二进制文件的可移植性，唯一的办法就是像上面这样显式地指定字节序。

注意，把（比如说）-1 或任何其他带符号整数传给 `write_short()` 是完全恰当的，即使 `write_short()` 声明为接受无符号短整数。任何带符号数都可以变换成相应的无符号数，不损失任何精度或范围。如果编译器要求，可以使用强制转换。反方向的变换，即从无符号到带符号，一般是不可能的（比如，32768 不能表示为带符号短整数）。不过，如果知道写出的是带符号整数，就有理由要求读回带符号数，例如

```cpp
const short exponent = (signed short)read_short("reading exp");
```

这里的强制转换确实是必需的。方法 `read_short()`/`write_short()` 有意设计成接受或返回无符号数，以便强调这些方法操作的是 16 位的块。它们移动 16 位的量，而不赋予它们任何特定的意义。一切解释都由用户通过强制转换来提供。

=== 读写浮点数

当然可以用 EndianIO 以可移植的方式读写浮点数。虽然 EndianIn/EndianOut 流目前只支持读写整数，但每个浮点数都可以拆分成指数和尾数两部分，再从这两部分重新构造出来，而且是以可移植的、与平台无关的方式。为此，ANSI C/POSIX 规定了函数 `frexp()`、`ldexp()` 和 `modf()`。例子见文件 `vendian_io.cc` 中的函数 `write_double()` 和 `read_double()`。

这些函数传送浮点数，不损失任何精度。不过，特定的应用程序很可能并不需要全部的精度。如果可以损失一些精度，就能以更紧凑的方式写出数值。例如，如果单精度就够了，只需写出尾数的前 24 位。顺便说一句，如果可以容忍一定的损失，最好的策略是扫描要写出的数组，求出最小值和最大值，从数组的所有元素中减去最小值，再把差归一化到某个范围，比如 [0,255] 或 [0,65535]。然后可以用 ArithmCodingIn/Out 来读写这样归一化的数（利用 c++advio 的这些流内建的（无损）压缩）。

由于高效地存储和传送浮点数的方法与具体应用密切相关，函数 `write_double()` 和 `read_double()` 没有做成 EndianIn/EndianOut 类的成员。

=== 共享流

几个 EndianIn/Out 流可以共享同一个 I/O 缓冲区。如果需要读写“分层的”文件，其中有各种以可变位数编码的数据，间以头部，这就很有用。例如，文件可以以头部开始（说明数据项的总数和归一化因子），后面是数据项的某种可变位数编码，再后面是另一个头部，然后是经过算术压缩的数据流，等等。文件可以像华夫饼那样由许多层构成：每一层用不同的流来解释，而这些流共享同一个文件和同一个文件指针。这种情形类似于父进程和（fork 出来的）子进程共享打开的文件和文件指针。

注意，仅仅在经过 `dup()` 的文件句柄上打开流，或者对流作 `sync()`，并不能完全解决问题。更多的讨论见 `endian_io.cc`。这个软件包以安全而可移植的方式实现了流的共享：它在 Mac 和 WinNT 上，与在各种 UNIX 上工作得一样好。

=== 短整数的简单变长编码

这种编码用来写出一组短整数，其中许多值相当小；不过，有时也会出现大的值，所以不能把编码的长度限制在 16 位以下。这种编码是起止码（start-stop code）的一种变体，起止码见 T. Bell、J. Cleary 和 I. Witten 的《Text Compression》一书的附录 A“Variable-length representations of the integers”，第 290–295 页。这里的编码同时支持负数和正数，并依据所有数的绝对值都不大于 $2^15-1$ 这一事实，以及大多数数的绝对值小于 512 这一假定，作了优化。

=== 整数流的算术压缩

本软件包提供了 Bell、Cleary 和 Witten 的算术压缩代码的一个干净的 C++ 实现，把模型与编码器清楚地分开。`ArithmCodingIn`/`ArithmCodingOut` 充当输入输出流，对你 `put()` 的带符号短整数编码，在你 `get()` 时对它们解码。创建流时，`ArithmCodingIn/Out` 对象需要类 `Input_Data_Model` 的“插件”。`Input_Data_Model` 对象负责向编解码器提供给定数据项预期出现的概率（频率），以及根据累积频率找出符号。`Input_Data_Model` 还可以修改自身，把新的符号考虑在内。这样，`ArithmCoding` 类就是一种 iostream 类，它向流写出或从流读入数据项，并作编码或解码。算术编码所需的概率，则依靠 `Input_Data_Model` 提供。

当前版本的软件包提供两个 `Input_Data_Model` 插件，两者都对整数流作自适应的“建模”。第一个插件使用简单的 0 阶自适应预测（类似于 Witten 的书中给出的模型）。另一个用直方图来勾勒初始分布，更新模型的方法也稍为精致。它用来压缩图像的小波分解。下面的代码（逐字取自 `varithm.cc`）演示怎样实际使用编码器类。

第一个例子把两个不同的流（模式不同，所以最好分别编码）写入同一个文件：

```cpp
EndianOut stream("/tmp/aa");
stream.set_littlendian();
const int sample_header = 12345;
{
  AdaptiveModel model(-1,4);
  ArithmCodingOut ac(model);
  ac.open(stream);
  for(i=0; i<sizeof(pattern1)/sizeof(pattern1[0]); i++)
    ac.put(pattern1[i]);
}
{
  stream.write_long(sample_header);   // 写出“头部”，
  AdaptiveModel model(-1,4);          // 后面是算术编码的
  ArithmCodingOut ac(model);          // 流
  ac.open(stream);
  for(i=0; i<sizeof(pattern2)/sizeof(pattern2[0]); i++)
    ac.put(pattern2[i]);
}
stream.close();
```

读入与此类似。

第二个例子使用不同的模型插件：

```cpp
static void test_adh(void)
{
  message("\nCreating Histogram ...\n");
  Histogram histogram(-7,7);
  register int i;
  for(i=0; i<MyPattern_size; i++)
    histogram.put(MyPattern[i]);

  message("\nWriting data ...");
  AdaptiveHistModel model(histogram);
  ArithmCodingOut ac(model);
  ac.open("/tmp/aa");
  for(i=0; i<MyPattern_size; i++)
    ac.put(MyPattern[i]);
  ac.close();

  message("\nCoded file /tmp/aa has been created\n");

  AdaptiveHistModel i_model;
  ArithmCodingIn ac1(i_model);
  ac1.open("/tmp/aa");
  for(i=0; i<MyPattern_size; i++)
  {
    register int val_read = ac1.get();
    if( val_read != MyPattern[i] )
      _error("Read value %d of the %d-th integer is not what it is "
             "supposed to be, %d",
             val_read, i, MyPattern[i]);
  }
  ac1.get();
  assert( ac1.is_eof() );
}
```

=== TCP 流

`TCPStream` 是标准的 C++ 流，用来向 TCP 连接推送数据，或从中取出数据。`TCPStream` 假定可以说是半双工的模式。所有面向事务或面向请求与应答的 TCP 协议，都以这种模式工作：HTTP、SMTP、POP、NNTP、TCP 之上的 RPC，这只是其中的几个。这种模式意味着，通道的读和写可以共享同一个缓冲区。“取”操作会默默地冲刷先前的“放”操作所存入的全部数据。同样，“放”操作会丢弃先前读入但尚未消费的所有数据。

`TCPStream` 的功能与 `fstream` 完全相同：唯一的差别在于，TCP 通道上的 I/O 操作可能真的要花不少时间才能完成。让整个应用程序等待是不合理的。所以，应用程序有机会告诉正在创建的 TCP 缓冲区，它不希望网络 I/O 阻塞。为此，应用程序派生并实例化 `NetCallback` 对象。如果当前登记的 `NetCallback::async_io_hint()` 返回真，就把新创建的 TCP 套接字转为（POSIX）非阻塞模式；当流想要冲刷或填充自己的缓冲区，而操作不能立即完成时，流就调用 `NetCallback::yield()`。该函数返回时，流再次尝试输入输出操作。

有了 `TCPStream`，可以这样检查自己的 POP3 邮件：

```cpp
TCPstream link;
link.connect(SocketAddr("hostname",110));
if( !link.is_open() || !link )
   _error("Failed to establish the connection");
link << "USER " << user_name << endl;
int resp_code; char buffer[100];
link >> resp_code;
if( ! link.get(buffer,sizeof(buffer)-1,'\r').good() )
 _error("error reading a response line from the link);
if( resp_code >= 300 )
  _error("bummer");
// ……等等……
```

更多的例子见 `vTCPstream.cc`。这些代码已用在 HTTP VFS（已收入本文集的《HTTP 虚拟文件系统》）和下面的 TCP 事务工具中。

TCP 流在服务器端也很有用。例子见 `vTCPstream_server.cc`。

=== TCP 事务器：类似 RPC 的 shell 工具

`tcp-trans` 应用程序与 TCP 管道另一端的“服务器”执行一次事务，即一次请求与应答的交换。`tcp-trans` 以 `TCPStream`（见上文）为基础，并展示了它的用法。这段代码建立与服务器的连接，发送简单的请求，听取答复，并把它打印到标准输出上。所以，可以用它与任何 TCP 服务器（HTTP 守护进程，或类似 RPC 的服务）交谈。作为（在 sh 或其他脚本中）与 TCP 守护进程交谈的脚本工具，`tcp-trans` 特别有用。例如，

```bash
tcp-trans localhost:80 "GET / HTTP/1.0" ""
```

取得站点的根网页，而

```bash
tcp-trans some.host:25 "expn <postmaster>" "quit"
```

揭示谁是真正的 postmaster。

更多的例子见代码 `tcp-trans.cc` 开头的注释。

=== 日志服务

这是一个简单的服务，帮助把系统的各种活动记录到 stderr，或其他日志流或日志文件。可以这样使用它：

```cpp
Logger() << "Log this message" << "... and this too!" << endl;
```

注意，末尾的 `endl` 不是必需的：析构函数 `~Logger()` 会处理它（只要确实记录了什么）。`Logger` 类力求尽可能轻量，使所有的日志操作都能内联。其他例子：

```cpp
Logger clog;
clog << "\nConnecting to " << connection_parms.q_host_to_connect() << ':'
    << connection_parms.q_port_to_connect() << endl;
...
const int resp_code = read_response_status_line(link);
clog << "\nreceived response code " << resp_code << endl;
...
Logger() << "soft errors will be re-tried " << max_retries_count
         << " times ";
```

=== 方便函数

软件包定义了几个我觉得用起来很方便的函数，如 `message(...)`（等价于 `fprintf(stderr,...)`）和 `_error(...)`（等同于 `message(...), abort();`）。使用它们不需要 `#include <stdio.h>`。

另外还有：

- `xgetenv()`：带有后备子句的 `getenv()`
- `get_file_size()`：同样带有默认子句
- `does_start_with_ci()`：在分析输入时出奇有用的函数

用法的例子见 `vmyenv.cc`。

验证文件 `vmyenv.cc` 还说明怎样捕获中止条件，而不使主进程崩溃（宏 `must_have_failed()`）。

=== 关于可移植性的提示

Borland C++ 4.5 有时不满意类 `BitIn`、`BitOut`（在 `endian_io.h` 中）以及 `ArithmCodingIn`、`ArithmCodingOut`（在 `arithm.h` 中）的派生次序。目前，

```cpp
class BitIn : BitIOBuffer, public EndianIn
```

会惹恼 BC，因为“RTTI 类 BitIn 派生自非 RTTI 类 BitIOBuffer”。我隐约觉得，摆弄 C++ 编译器选项可以避免这样的错误。另一方面，只要交换继承的次序，

```cpp
class BitIn : public EndianIn, BitIOBuffer
```

就能解决问题。`BitOut`、`ArithmCodingIn` 和 `ArithmCodingOut` 也是如此。

== 宏伟计划

考虑一个共享的 BitIO 类，允许自由地切换 ArithmCoding 流，而没有填充位的开销。见 Erik Kruus 2000 年 6 月 23 日的来信。

== 修订历史

*2.7 版，2005 年 6 月*

- 能用 GCC 3.2–3.4 编译。
- 增加了对文件名前缀“`ltcp://`”的支持，用来打开监听套接字并接受一个连接。代码由 Bernhard Mogens Ege 贡献。
- 增加了例子 `simple-proxy.cc`，它确实用作过简单的类似 inetd 的服务器。

*2.6 版，2000 年 11 月*

- 给 `TCPStream` 增加了被动打开，以及相应的验证测试 `vTCPstream_server.cc`。
- 把库 `libserv.a` 改名为 `libcppadvio.a`。
- 细微的修正（主要是让编译器更满意）。

*2.5 版，2000 年 1 月*

- 增加了 `tcp-trans.cc`，即 TCP 事务器，类似 RPC 的 shell 工具。
- 新增关于读写浮点数的一节。
- `open()` 的“改名”在 Solaris 和 FreeBSD 系统上测试过。
- `TCPStream` 的用户可以实例化并登记 `CurrentNetCallback` 对象，从而影响异步 I/O 和错误回调。
- `sys_open()` 支持更多的“扩展”文件名，它们表示 TCP 连接和双向管道。
- 更新了验证代码（`vendian_io.cc`），测试新的功能（特别是 `sys_open()`）。
- 增加了 `double pow(long x, long y)` 和 `double pow(double x, long y)`。
- 几处小的调整，使 Linux、FreeBSD、Solaris 和 BeOS 平台上的 gcc 2.95/egcs 2.xx 满意。

*2.4 版，1998 年 3 月*

- 几处小的调整，使 gcc 2.8.1 和 Visual C++ 5.0 满意。
- 增加了原始的日志服务。
- 增加了 TCP 流。
- 以更通用的方式实现扩展 I/O（通过给 `open(2)`“改名”，不过没有改动任何系统函数）。

*2.3 版，1997 年 3 月*

- 增加了 `xgetenv()`、`does_start_with_ci()` 和 `get_file_size()`。
- 创建了 `vmyenv.cc`，用来验证 `myenv.h` 的函数。
- 几处调整（主要是 `endian_io.h` 和 `arithm.h`），以适应新版 libg++（2.7.2 版）和 Metrowerks CodeWarrior（第 11 版）中 C++ iostream 库实现（和接口，〈叹气〉）的变化。这使 c++advio 更接近（不断演化的）C++ 标准。
- _Vocabulary_（其实是一种嵌入式语言）现在随 c++advio 一起发行，详情见 `voc.h`。

*2.2.3 版，1996 年 3 月*

- `sys_open.cc` 现在接受不止一节的输入管道作为“文件”名。
- `endian_io.*`：增加了方法 `EndianIOData:unshare()`，用来断开流缓冲区的共享（如果有的话）。这个方法只供析构函数使用（使代码更可移植）。
- 仔细处理带符号数与无符号数之间的比较（主要是为了让 gcc 2.7.2 闭嘴）。
- 现在一切都能用 gcc 2.7.2/libg++ 2.7.1 和 Metrowerks CodeWarrior 8 编译。
- `myenv.h` 中的可移植性调整（为缺少 `bool` 的平台声明它）。
- `arithm_modadh.*`：把自适应模型的频率计数器增加不止 1 时，“拉到前面”的方法更合乎逻辑（也更高效）。此外，稍微调整了初始分布。结果，压缩效果好了一点点（至少，算法更合理了）。

*2.2.1 版，1995 年 6 月。* 修正了最后残留的不兼容问题。现在，完全相同的代码既能在 Mac 上用 CodeWarrior 6 编译，也能在 Unix 上用 gcc 2.6.3 编译。

*2.2 版，1995 年 5 月。* 增加了带符号短整数的变长（起止码）编码。增加了对整数值分布的简单直方图的处理。

*2.1 版，1995 年 3 月。* 在适当的地方引入 `bool`（代替 `int`），并增加检查，确保 EndianIn/Out 流成功打开。

*2.0 版，1995 年 2 月。* 大改动：把 `EndianIO` 拆分成 `EndianIn` 和 `EndianOut`，去掉所有 libg++ 特有的东西；现在一切都应当非常可移植。以可移植的方式共享流缓冲区。

*1.4 版，1994 年 2 月。* 为 libg++ 2.5.3 作了更新。

*1.3 版，1993 年 8 月。* 引入一个流附加到另一个流的功能，即几个流共享一个 streambuf。处理了算术编码流的正确终止，办法是在末尾多写几个虚假的位（这样读入时就不会碰到 EOF）。因此，现在可以把几个算术编码流首尾相接。

*1.2 版，1992 年 6 月。* 作了更新，能用 gcc/g++ 2.2.1 编译，并与 libg++ 2.0 一起工作。首次实现算术编码软件包。

*1.1 版，1991 年 11 月至 1992 年 5 月。* 最初的版本。
