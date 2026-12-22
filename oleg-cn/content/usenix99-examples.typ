#import "../common.typ": *

= 基于 HTTP 的网络文件系统：使用示例与附录 <oleg-usenix99-examples>

#note[原文：#link("https://okmij.org/ftp/USENIX99/Example-MCHFS-API.html")[Usage Example 1]、#link("https://okmij.org/ftp/USENIX99/Example-HFS822-API.html")[Usage Example 2]、#link("https://okmij.org/ftp/USENIX99/Example-MCHFS-MC.html")[Usage Example 3]、#link("https://okmij.org/ftp/USENIX99/Example-HFS822-MC.html")[Usage Example 4]、#link("https://okmij.org/ftp/USENIX99/FS-HTTP-map.html")[Mapping between file system API and HTTP requests and responses]，作者最后更新于 1999 年 6 月 25 日。]

这五个页面是论文#link("https://okmij.org/ftp/USENIX99/")[A network file system over HTTP: remote access and modification of files and #emph[files]]（已收入本文集的《基于 HTTP 的网络文件系统：远程访问和修改文件与“文件”》）的附属文档：前四节是论文所说的使用示例，最后一节是论文的附录 A。

== 使用示例 1：通过 POSIX 文件 API 访问 HTTPFS（MCHFS 服务器）

我得先请听众包涵：为了交代背景，我需要展示几段相当乏味的代码，但愿到最后多少会有点意思。这些代码算是文件系统 API 的一组测试用例：

```c
static const char pattern [] = "1234\n467\r\n\007A!\177";
static const char pattern1 [] = "Yet another pattern";

static void do_test(const char filename[])
{
  printf("\nTesting File API using file name >%s<\n", filename);
  {
    int fd;
    printf("\n\tWriting a pattern to the file...");
    do_well( fd =
    open(filename,O_WRONLY|O_CREAT|O_TRUNC,0777) );
    assert( write(fd,pattern,sizeof(pattern))
    == sizeof(pattern) );
    do_well( close(fd) );
  }
  ...
```

给定文件名，第一个测试用例打开该文件，往里写入一个样式串。

第二个测试用例确认文件确实存在，并且大小正确：

```c
 {
    printf("\n\tMaking sure the file we created exists
        and has size %d...",sizeof(pattern));
    do_well( lstat(filename,&buf) );
    assert( buf.st_size == sizeof(pattern) );
    assert( S_ISREG(buf.st_mode) );
    /* ……用 stat() 再做一遍同样的检查…… */
 }
```

第三个用例把文件读回来，核对写进去的内容。后面的代码一样乏味，所以我只列出各个测试用例的梗概，不再展示代码本身：

```c
 {
   open(filename,O_WRONLY|O_CREAT|O_EXCL,0777)
    must fail
 }
```

```c
 {
        Appending to the FILE
    assert( (fp = fopen(filename,"ab")) != (FILE*)0 );
    fprintf(fp, "%s", pattern1); do_well( fclose(fp) );
 }

 { ... reading back and verifying... }

 {
        Truncating the FILE to pattern1
   assert( (fp = fopen(filename,"wb")) != (FILE*)0 );
   fprintf(fp, "%s", pattern1); do_well( fclose(fp) );
 }
```

（梗概中的 “must fail” 意为“必定失败”；“Appending to the FILE” 是“向文件追加”，“reading back and verifying” 是“读回并核对”，“Truncating the FILE to pattern1” 是“把文件截断，只留下 pattern1”。）

注意这些用例用了 `fopen()`，打开方式也多种多样。

```c
 {
        Update: over-writing the second byte
   assert( (fp = fopen(filename,"r+b")) != (FILE*)0 );
   for(i=0; i<strlen(pattern1); i++)
       assert( getc(fp) == pattern1[i] );
   do_well( fseek(fp,1,SEEK_SET) );
   fputc('\275',fp);
   do_well( fclose(fp) );
 }
 {  ... reading back and verifying... }
```

（“Update: over-writing the second byte” 意为“更新：改写第二个字节”。）同样，请注意打开方式，还有 `fseek()`。

下面是 `main()` 函数，它给上面的测试驱动程序传入一个文件名：

```c
int main(void)
{
  do_test("/tmp/x1");
  ...
```

这是一段普通、平淡、乏味的 C 代码，没有什么玄机，所以上面的测试用例显然全都通过。不那么显然的是，第二条语句同样顺利完成：

```c
int main(void)
{
  do_test("/tmp/x1");
  do_test("http://sun-server/cgi-bin/admin/
          MCHFS-server.pl/DeepestRoot/tmp/x2");
  ...
```

这一次调用测试驱动程序，在一台#emph[远程]的 Sun/Solaris 计算机（运行 Apache Web 服务器）上#emph[创建]、#emph[读取]、#emph[写入]、#emph[截断]、#emph[修改]文件 `/tmp/x2`，并取得它的状态。为了保护无辜，只改动了主机名。

对测试驱动程序的下一次调用

```c
  ...
 do_test("http://winnt-server/cgi-bin/admin/
         MCHFS-server.pl/wwwroot/x2");

 printf("\nAll Done\n");
 return 0;
}
```

也顺利完成，它访问并修改了一台远程 WinNT 计算机上的文件。

这个 `main` 函数本身在 Sun/Solaris 和 Linux/i686 计算机上运行过。这个示例的全部代码——文件 `vhttpfs.c`——是 HTTPFS 发行包里测试套件的一部分。

== 使用示例 2：通过 POSIX 文件 API 访问 HTTPFS（HFS822 服务器）

再举一个例子：用大家熟悉的 `open()`、`fopen()` 等 POSIX 调用读取并查询远程#emph[文件]。从这个例子可以看到，#emph[当作]文件来操纵的远程资源，不一定是远程计算机文件系统上的文件。

```c
int main(void)
{
  show_stat("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/message1");
  show_file("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/message1");
  ...
```

其中 `show_stat()` 函数对它的参数（文件名）做 `stat()`，并打印结果；`show_file()` 用 `fopen()` 打开给定的文件名，把文件内容复制到 `stdout`。上面的 `show_stat()` 产生如下输出：

```
Information for a file 'http://sunhost/cgi-bin/admin/
     HFS822-server.pl/DeepestRoot/tmp/message1'...
        The file is a regular file, permission flags 644
        devno:ino           8388614:12      nlinks  1
        uid:gid             760:60
        size                1851     blocks  4
        Last access time:   Sun May 16 22:09:46 1999
        Last modif time:    Sun May 16 21:56:25 1999
        inode time:         Sun May 16 22:09:40 1999
```

这条消息的内容（由 `show_file()` 函数打印）如下。消息来自尊敬的 Freenix 分会主席。为了让他免受垃圾邮件之扰，有些主机名和 IP 地址改动过。请注意熟悉的消息头部，后面跟着消息体。

```
A 1851-byte long file 'http://sunhost/cgi-bin/admin/
     HFS822-server.pl/DeepestRoot/tmp/message1' is as follows
>>>From jkh@his.com Tue Mar 30 03:01:19 1999
Received: by chai (Postfix, from userid 201)
        id E4FAC6472; Mon, 29 Mar 1999 18:48:02 -0500 (EST)
Date: Mon, 29 Mar 1999 15:48:00 -0800 (PST)
From: "Jordan K. Hubbard" <jkh@his.com>
Message-Id: <199903292348.PAA42143@his.com>
To: oleg
Subject: final confirmation for FREENIX track
Content-Length: 1167
Status: OR

This message is just a final confirmation that you or one of
your co-conspirators have had a paper accepted at this year's
FREENIX track at the USENIX annual technical conference on
June 6th - June 11th.
...
<<<
```

（消息正文大意：本函仅为最后确认，您或您的某位“同谋”的论文已被今年 6 月 6 日至 11 日 USENIX 年度技术会议的 FREENIX 分会录用。）

我们稍稍变个花样：

```c
 ...
  show_stat("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/message1/");
  show_stat("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/message1/.");
  ...
```

注意 `message1` 末尾的斜杠。这两次调用产生同样的输出：

```
Information for a file 'http://sunhost/cgi-bin/admin/
     HFS822-server.pl/DeepestRoot/tmp/message1/'...
        The file is a directory, permission flags 644
        devno:ino           -12:1      nlinks  2
        uid:gid             760:60
        size                1851     blocks  4
        Last access time:   Sun May 16 22:10:08 1999
        Last modif time:    Tue Mar 30 03:01:19 1999
        inode time:         Tue Mar 30 03:01:19 1999
```

这回 `stat()` 函数报告说 `/tmp/message1`#strong[`/`] 是一个目录。注意它的修改时间：那正是这条消息#emph[收到]的时间。

既然 `/tmp/message1` 现在扮演目录，里面就该有文件。我们试试其中一个：

```c
 ...
  show_stat("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/
    message1/date");
  ...
```

它打印出：

```
Information for a file 'http://sunhost/cgi-bin/admin/
     HFS822-server.pl/DeepestRoot/tmp/message1/date'...
        The file is a regular file, permission flags 644
        devno:ino           -12:9      nlinks  1
        uid:gid             760:60
        size                37       blocks  4
        Last access time:   Sun May 16 22:10:08 1999
        Last modif time:    Tue Mar 30 03:01:19 1999
        inode time:         Tue Mar 30 03:01:19 1999
```

这是一个普通文件，37 字节。再请注意修改时间。要查看这个文件的内容，我们调用

```c
 ...
  show_file("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/
    message1/Date");
  ...
```

得到的是：

```
A 37-byte long file 'http://sunhost/cgi-bin/admin/
     HFS822-server.pl/DeepestRoot/tmp/message1/Date' is as follows

>>>Mon, 29 Mar 1999 15:48:00 -0800 (PST)
<<<
```

这恰好就是原 RFC822 消息的 `Date` 头部。注意 HFS822 文件系统不区分大小写。

示例代码中的其余语句

```c
 ...
  show_file("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/
    message1/Subject");
  show_file("http://sunhost/cgi-bin/admin/
    HFS822-server.pl/DeepestRoot/tmp/
    message1/body");
  return 0;
}
```

也完全如预期那样工作。body 是一个特殊的“头部”，装的是消息体。

这个特定的 HTTPFS 服务器允许把一份远程的#emph[结构化]文档当作目录来访问，把文档中各个独立的实体当作文件来访问。可以用大家熟悉的 `open()`、`fopen()`、`ifstream`、`with-input-from-file` 等系统调用和库函数打开这些文件。

我本可以轻而易举地写一个 HTTPFS 服务器，用来访问、大概还能修改一份远程 XML 文档。那会是个更好的例子。不过，解析 XML 文档比解析 RFC822 消息要麻烦一点——我实在没有时间。整个 RFC822 服务器，连同 200 行注释兼规格说明，是一个晚上从头写出来的。

这个 `main` 函数本身在 Sun/Solaris 和 Linux/i686 计算机上运行过。这个示例的全部代码——文件 `vhttp822.c`——是 HTTPFS 发行包里测试套件的一部分。

== 使用示例 3：HTTPFS 与 Midnight Commander 的快照

Midnight Commander 是用于类 Unix 操作系统的目录浏览器兼文件管理器（见论文参考文献中的 \[MC\]）。它的界面与 John Socha 为 DOS 写的 Norton Commander 相似，也与 Microsoft Windows 的资源管理器相似。Midnight Commander（MC）可以同时显示两个目录的内容。除了文件名，视图还可以显示大小、类型、修改日期等文件属性。在 MC 里，可以从当前视图中选中一组文件，只需按一两个键或点一两下鼠标，就能对当前文件或选中的文件执行多种操作（复制、改名、查看、编辑等）。

MC 通过 MCFS 支持远程文件访问。MCFS 是一种远程文件访问协议，要求远程机器上运行一个 MCFS 服务器。我提供了一个“适配器”——一个与 HTTPFS 客户端链接在一起的 MCFS 服务器——它把 MCFS 的指令翻译成 HTTPFS 请求。这样，Midnight Commander #emph[不必对代码作任何修改]，就白白获得了通过 HTTPFS 访问远程文件的能力。

下面这个示例会话，希望能说明 HTTPFS 与 MC 联手能做些什么。这是 Linux/i686 计算机上一次真实会话的记录，只改动了主机名。

首先启动 Midnight Commander 应用程序 `mc`。任何 Linux 发行版都带有这个程序（我们这里用的是 S.u.S.E. 发行版第 5 版和第 6 版）。Midnight Commander #emph[没有]作过任何修改。

在 MC 的提示符下，输入下面这条切换目录的命令：

```
     cd mc:sol-server/winnt-server:80/
           cgi-bin/admin/MCHFS-server.pl/wwwroot
```

我们看到的是（原文用 HTML 表格模拟 MC 的屏幕，这里改用字符画）：

```
  Left     File     Command     Options     Right
┌─.../admin/MCHFS-server.pl/wwwroot──┐┌─~──────────────────────────────────┐
│Name               Size MTime       ││Name               Size MTime       │
│/..                   0 May 18 13:22││/..                1024 May  4 20:12│
│/NTAdmin              0 Jan  8  1998││/.ncftp            1024 Dec 18 09:58│
│/samples              0 Jan  8  1998││/http-vfs          1024 May  7 16:56│
│ back1.jpg          999 May 15  1998││*.bash_profile     1555 Mar 30 14:00│
│ default.htm       4051 Aug  9  1996││ extfs.ini          194 Jan 22 16:05│
│                                    ││ lilo1.conf         487 Mar 11 16:20│
├────────────────────────────────────┤├────────────────────────────────────┤
│ default.htm                        ││/..                                 │
└────────────────────────────────────┘└────────────────────────────────────┘
Hint: VFS coolness: tap enter on a tar file to examine its contents.
~> 
1Help 2Menu 3View 4Edit 5Copy 6RenMov 7Mkdir 8Delete 9PullDn 10Quit
```

上面的 `cd` 命令让 MC 显示远程计算机 `winnt-server` 上 `wwwroot` 目录的列表，那台计算机运行着 IIS。注意左上角的窗口标题。上面“目录名”中的 `mc:sol-server` 部分指的是一台执行 MC/HTTPFS 适配器的计算机。适配器可以与 MC 运行在同一台计算机上，也可以与 HTTPFS 服务器放在一起，还可以在别的站点上运行。

远程的 `wwwroot` 目录树可以照常浏览。例如，可以下到 `/NTAdmin` 或 `/samples` 目录，再爬回来。选中一个文件（例如 `default.htm`）后按 F3，就会启动一个查看器，显示那个远程文件的内容。

```
File: default.htm         Col 0     2715 bytes  [grow]                    0%

                  Microsoft Internet Information Server

              The Web Server Designed For Windows NT Server

     _Why not add the [1]latest features to your Internet Information
                                 Server?_

  [INLINE]
  [2]Documentation
  Microsoft. Internet Information Server (IIS) makes it easier to do
  business with internal or external customers down the hall or around
  the world. To learn more about how Internet Information Server will
  help you in your business, browse the IIS [3]online documentation.

1Help 2UnWrap 3Quit 4Hex 5Line 6RxSrch 7Search 8Raw 9Format 10Quit
```

具有讽刺意味的是，启动来显示 `default.htm` 的应用程序是 #emph[`lynx`]——MC 查看 HTML 内容的标准查看器。

我们切换到 MC 的另一个窗格，再切换一次目录：

```
     cd mc:sol-server/sol-server/cgi-bin/
           admin/MCHFS-server.pl/DeepestRoot/tmp
```

这条命令让 MC 显示远程计算机 `sol-server`（SunSparc/Solaris 2.6）上 `/tmp` 目录的列表。

```
  Left     File     Command     Options     Right
┌─.../admin/MCHFS-server.pl/wwwroot──┐┌─...CHFS-server.pl/DeepestRoot/tmp──┐
│Name               Size MTime       ││Name               Size MTime       │
│/..                   0 May 18 13:22││/..                1024 May 14 21:33│
│/NTAdmin              0 Jan  8  1998││/.X11-pipe          512 May 20 17:15│
│/samples              0 Jan  8  1998││ SurfaceOb.java    4912 May 17 23:18│
│ back1.jpg          999 May 15  1998││ XMLGener~or.java   997 May 17 23:18│
│ default.htm       4051 Aug  9  1996││ mailcap           1554 May 17 21:52│
│                                    ││=psb_back_socket      0 May 14 18:23│
├────────────────────────────────────┤├────────────────────────────────────┤
│ default.htm                        ││ mailcap                            │
└────────────────────────────────────┘└────────────────────────────────────┘
Hint: Need to quote a character? Use Control-q and the character.
~> 
1Help 2Menu 3View 4Edit 5Copy 6RenMov 7Mkdir 8Delete 9PullDn 10Quit
```

同样，可以像浏览本地文件系统树那样浏览这个远程目录。当前文件是 `mailcap`。按 F4 会启动内置的编辑器，于是可以说是“就地”编辑一个远程文件：

```
mailcap   [----]  0:  1+ 0=  1/ 34 - *0                           /1554b=105

text/x-omf ;        echo %{area} \; cp %s metar.omf
text/x-omf-advisories ;     echo %{area} \; cp %s taf.omf
text/x-omf-forecasts ;      echo %{area} \; cp %s taf.omf
text/x-omf-uar ;            echo %{area} \; cp %s rto.omf
text/x-omf-btsc ;           echo %{area} \; cp %s rto.omf
text/x-omf-synop ;          echo %{area} \; cp %s rto.omf

image/gif ;     echo %{AREA}\; cp %s %{CLASS}.gif
text/html ;     echo %{AREA}\; cp %s %{CLASS}.html
text/plain ;    echo %{AREA}\; cp %s %{timestamp}.txt

*/* ;   echo \"can't handle %t\"

1Help 2Save 3Mark 4Replac 5Copy 6Move 7Search 8Delete 9PullDn 10Quit
```

提醒一下：MC 的右窗格列出的是 sol-server 上的 `/tmp` 目录，左窗格仍然显示 WinNT 主机 `winnt-server` 上远程目录 `DocumentRoot/wwwroot` 的内容。当前文件仍然是 `mailcap`。按 F5，就开始把这个文件从一台远程计算机复制到另一台：

```
                                 Copy
  Copy file "mailcap" with source mask:
  *                                          [x] using shell Patterns
  to:
  mc:sol-server/winnt-server:80/cgi-bin/admin/MCHFS-server[^]

  [ ] follow sYmlinks          [x] Dive into subdir if exists
  [x] preserve Attributes      [ ] Stable Symlinks

            [ Ok ]       [ Background ]       [ Cancel ]
```

文件复制完以后，MC 的两个窗格是这个样子。注意，这两个远程系统可以有一个在防火墙之外，也可以都在防火墙之外。

```
  Left     File     Command     Options     Right
┌─.../admin/MCHFS-server.pl/wwwroot──┐┌─...CHFS-server.pl/DeepestRoot/tmp──┐
│Name               Size MTime       ││Name               Size MTime       │
│/..                   0 May 18 13:22││/..                1024 May 14 21:33│
│/NTAdmin              0 Jan  8  1998││/.X11-pipe          512 May 20 17:15│
│/samples              0 Jan  8  1998││ SurfaceOb.java    4912 May 17 23:18│
│ back1.jpg          999 May 15  1998││ XMLGener~or.java   997 May 17 23:18│
│ default.htm       4051 Aug  9  1996││ mailcap           1560 May 21 1999 │
│ mailcap           1560 May 21 1999 ││=psb_back_socket      0 May 14 18:23│
├────────────────────────────────────┤├────────────────────────────────────┤
│ default.htm                        ││ mailcap                            │
└────────────────────────────────────┘└────────────────────────────────────┘
Hint: Tired of these messages? Turn them off from the Options/Layout menu.
~> 
1Help 2Menu 3View 4Edit 5Copy 6RenMov 7Mkdir 8Delete 9PullDn 10Quit
```

== 使用示例 4：RFC822 文件系统与 Midnight Commander

与前面的示例 3 一样，本节展示未经修改的 Midnight Commander 怎样通过 HTTP 浏览远程文件系统。这一次，HTTPFS 服务器是 HFS822，它在一份结构化文档——一条 RFC822 消息——之上实现了一个“文件”系统。

和前面一样，我们启动 Midnight Commander，在提示符下输入下面这条切换目录的命令：

```
     cd mc:adapterh/remhost/cgi-bin/
           admin/HFS822-server.pl/
           DeepestRoot/tmp/message1/
```

“目录”名的末尾带有斜杠。这里 `adapterh` 是运行 `mcserv` 的主机，`remhost` 是存放那条 RFC822 消息 `/tmp/message1` 的站点。这条消息就是示例 2 中用过的那一条。

```
  Left     File     Command     Options     Right
┌─...er.pl/DeepestRoot/tmp/message1──┐┌─~──────────────────────────────────┐
│Name               Size MTime       ││Name               Size MTime       │
│/..                3584 May 18 1999 ││/..                1024 May  4 20:12│
│ Body              1168 Mar 30 03:01││/.ncftp            1024 Dec 18 09:58│
│ Content-Length       4 Mar 30 03:01││/http-vfs          1024 May  7 16:56│
│ Date                37 Mar 30 03:01││*.bash_profile     1555 Mar 30 14:00│
│ From                33 Mar 30 03:01││ extfs.ini          194 Jan 22 16:05│
│ Received           378 Mar 30 03:01││ lilo1.conf         487 Mar 11 16:20│
│ Subject             36 Mar 30 03:01││                                    │
│ To                  14 Mar 30 03:01││                                    │
├────────────────────────────────────┤├────────────────────────────────────┤
│ Subject                            ││/..                                 │
└────────────────────────────────────┘└────────────────────────────────────┘
Hint: VFS coolness: tap enter on a tar file to examine its contents.
~> 
1Help 2Menu 3View 4Edit 5Copy 6RenMov 7Mkdir 8Delete 9PullDn 10Quit
```

Midnight Commander 窗口的左窗格把 `message1` 显示为一个装满文件的#emph[目录]。消息头部可以当作普通文件来查看（选中一个文件，按 F3）：

```
File: Subject             Col 0     36 bytes  [grow]                    100%

final confirmation for FREENIX track

1Help 2UnWrap 3Quit 4Hex 5Line 6RxSrch 7Search 8Raw 9Format 10Quit
```

我们退出查看器，回到 MC 的双窗格，此时文件 `Subject` 仍是选中的当前文件。接着按 F5，把这个文件从一个窗格复制到另一个窗格：从一个伪文件系统复制到真实的文件系统上。后者也可以是一个远程的 HTTPFS 系统，甚至隔着防火墙。在 Midnight Commander 看来，RFC822 头部 `Subject` #emph[就是]一个文件。下面是复制操作的确认框：

```
                                 Copy
  Copy file "Subject" with source mask:
  *                                          [x] using shell Patterns
  to:
  /usr/local/home/oleg

  [ ] follow sYmlinks          [x] Dive into subdir if exists
                               [ ] Stable Symlinks

            [ Ok ]       [ Background ]       [ Cancel ]
```

下面是复制 `Subject` 文件的结果。这个文件出现在了左窗格中#footnote[译注　原文作“left pane”。从屏幕上看，复制的目标 `/usr/local/home/oleg` 即 `~`，文件出现在右窗格中。]，现在它成了一个普通文件。

```
  Left     File     Command     Options     Right
┌─...er.pl/DeepestRoot/tmp/message1──┐┌─~──────────────────────────────────┐
│Name               Size MTime       ││Name               Size MTime       │
│/..                3584 May 18 1999 ││/..                1024 May  4 20:12│
│ Body              1168 Mar 30 03:01││/.ncftp            1024 Dec 18 09:58│
│ Content-Length       4 Mar 30 03:01││/http-vfs          1024 May  7 16:56│
│ Date                37 Mar 30 03:01││*.bash_profile     1555 Mar 30 14:00│
│ From                33 Mar 30 03:01││ extfs.ini          194 Jan 22 16:05│
│ Received           378 Mar 30 03:01││ lilo1.conf         487 Mar 11 16:20│
│ Subject             36 Mar 30 03:01││ Subject             36 May 18 1999 │
│ To                  14 Mar 30 03:01││                                    │
├────────────────────────────────────┤├────────────────────────────────────┤
│ Subject                            ││/..                                 │
└────────────────────────────────────┘└────────────────────────────────────┘
Hint: You can do anonymous FTP with mc by typing 'cd ftp://machine.edu'
~> 
1Help 2Menu 3View 4Edit 5Copy 6RenMov 7Mkdir 8Delete 9PullDn 10Quit
```

== 附录 A：文件系统 API 与 HTTP 请求和响应之间的对应

#table(
  columns: 2,
  [#strong[文件系统 API 调用]], [#strong[发出的 HTTP 请求]],
  [`open filename-URL oflags mode`],
  [`GET filename-URL` \ `Pragma: httpfs="preopen-xxxx"` \ `If-modified-since: yyyyy`],
  table.cell(colspan: 2)[
    其中 `xxxx` 编码了 oflags 所给出的文件状态标志和文件访问方式：`O_RDONLY`、`O_RDWR`、`O_WRONLY`、`O_CREAT`、`O_EXCL` 和 `O_TRUNC`。HTTPFS 服务器在需要时送出文件，并核实该资源确实可以取回、修改、创建或截断。随后创建一个 `VNodeFile` 来描述打开的资源，它指向一个本地文件，其中存放资源的（缓存）副本。接着打开这个本地文件，把相应的句柄返回给调用者。

    如果文件是为修改而打开的，就设置 `VNodeFile` 的脏位。

    与 `filename-URL` 相应的 `VNodeFile` 可能早已存在于 `VNode` 缓存中。这时，GET 请求会带上一个 `If-modified-since: yyyyy` 头部，其中 `yyyyy` 是 `VNode::last_checked` 字段的值，采用 HTTP 日期格式。
  ],
  [`close cached-file-handle`], [`PUT filename-URL`],
  table.cell(colspan: 2)[
    找到一个 `VNode`，它打开的缓存文件的句柄等于 `cached-file-handle`。

    如果 `filename-URL` 是为写入而打开的（即设置了 `VNodeFile::dirty`），就把缓存文件的内容上传到 HTTPFS 服务器。`VNode` 及其缓存内容并不立即丢弃，而是留着，直到被“垃圾回收”。
  ],
  [`read cached-file-handle buffer count`], [无],
  table.cell(colspan: 2)[对 `cached-file-handle` 执行普通的 `read(2)` 操作。],
  [`write cached-file-handle buffer count`], [无],
  table.cell(colspan: 2)[对 `cached-file-handle` 执行普通的 `write(2)` 操作。],
  [`lseek cached-file-handle offset whence`], [无],
  table.cell(colspan: 2)[对 `cached-file-handle` 执行普通的 `lseek(2)` 操作。],
  [`stat filename-URL struct-stat-buffer`],
  [`HEAD filename-URL` \ `Pragma: httpfs="stat"`],
  table.cell(colspan: 2)[
    先查看给定的 `filename-URL`（如果它原来是个目录，可能还要在末尾加上‘/’）是否有一个有效的 `VNode`。如果找到这样的 `VNode`，就立即返回它缓存的状态信息，不去打扰 HTTPFS 服务器。否则发出 HEAD 请求，根据 `Etag:` 响应头中的 `status-info`（见本节末尾的说明）填写 `struct-stat-buffer`。
  ],
  [`lstat filename-URL struct-stat-buffer`],
  [`HEAD filename-URL` \ `Pragma: httpfs="lstat"`],
  table.cell(colspan: 2)[与上面的 `stat` API 调用类似。],
  [`readlink filename-URL filename-buffer`],
  [`HEAD file-name` \ `Pragma: httpfs="readlink"`],
  table.cell(colspan: 2)[用服务器的响应填写 `filename-buffer`。],
  [`opendir dirname-URL`],
  [`GET dirname-URL` \ `If-modified-since: yyyyy`],
  table.cell(colspan: 2)[
    为 `dirname-URL` 新建一个 `VNodeDir`，除非 `VNode` 缓存中恰好已有相应的有效 `VNodeDir`。在后一种情形下，GET 请求会带上 `If-modified-since: yyyyy` 头部，其中 `yyyyy` 是 `VNode::last_checked` 字段的值。

    服务器返回目录列表：对每个目录项（包括 `.` 和 `..`），服务器写出一行 \
    #h(2em)`name/status-info` \
    这份列表原样写入 `VNodeDir` 的缓存文件。这个 `VNodeDir` 的 `VHandle` 作为 `opendir()` 调用的结果返回。
  ],
  [`readdir VNodeDir-handle`], [无],
  table.cell(colspan: 2)[
    `dir-handle` 应当是某个 `VNodeDir` 的 `VHandle`。找到这个 `VNode`，解析它的缓存文件，并发送给 MCFS 客户端（作为由 `name` 和 `stat-for-the-name` 组成的一串序对）。
  ],
  [`closedir VNodeDir-handle`], [无],
  table.cell(colspan: 2)[`VNodeDir-handle` 应当是某个 `VNodeDir` 的 `VHandle`，于是关闭这个 `VNodeDir`。],
  [`rmdir dirname-URL`], [`DELETE dirname-URL`],
  [`mkdir dirname-URL mode`], [`PUT dirname-URL`],
  [`unlink filename-URL`], [`DELETE filename-URL`],
)

`status-info` 是远程资源的状态信息，它是一个字符串，由 11 个数组成，数与数之间用一个空格分隔：

```
     dev ino mode nlink uid gid size atime mtime ctime blocks
```

除了 `mode` 是八进制，其余的数都用十进制表示。这些数的含义与 `stat` 结构中相应字段的含义相同。另请参看 Perl 文档中的 `stat` 条目。`status-info` 是资源的一个“强验证符”（hard validator），即资源的唯一标识。确实，文件一旦有所改动，至少它的修改时间戳会变。`status-info` 放在 `ETag:` 响应头中传送，HTTP 标准正是指定用这个字段来携带（唯一的）资源标识符。
