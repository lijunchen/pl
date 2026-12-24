#import "../common.typ": *

= 不打补丁，在链接时从用户层截获系统调用、介入库函数 <oleg-syscall-interpose>

#note[原文：#link("https://okmij.org/ftp/syscall-interpose.html")[Patch-free User-level Link-time intercepting of system calls and interposing on library functions]，作者最后更新于 2008 年 12 月 5 日。]

#strong[目录]

+ 引言
+ 问题的陈述
+ 解法
  + Linux 2.x 与 GNU `ld`
  + HP-UX 10.x 与系统自带的 `ld`
  + Solaris 2.6 与系统自带的 `ld`
  + FreeBSD 3.2 与 GNU `ld`
+ 应用：扩展文件名与虚拟文件系统

本文说明一种技术，可以#emph[实际上]“替换”（“改名”“介入”）libc 函数 `open(2)` 或其他类似的函数和系统调用。这种技术

- #emph[不]依赖动态加载或 `LD_PRELOAD` 之类的花招；
- #emph[不]需要修改 `libc` 或其他任何系统文件、用户文件；
- #emph[不]需要任何超级用户权限。

然而应用程序打开文件的一切企图，都会转到我自己的那个 `open()` 版本，它在某些情况下可以再去调用常规的 `open()`。

这种技术已经在 GNU/Linux 2.0.27+ 和 2.2.10+、gcc 2.7.2.3 和 egcs 2.91.66（Slackware 和 S.u.S.E. 发行版）上测试可用。由此可知，在其他任何平台上，只要用 GNU `ld`，这个花招都行得通。这种技术在 SunSparc/Solaris 2.6 上用 Sun 自带的 `ld`、在 HP-UX 9000/770 B.10.10 上用 HP 自带的 `ld`（HP-PA 不允许用 GNU `ld`）也都可用。这个方法在其他 UNIX 平台上也行得通，只是要完成这个花招所需的 `ld` 标志，各家 UNIX 和 `ld` 厂商可能各不相同。

== 问题的陈述

假设文件 `mc_open.o` 实现了函数 `mc_open()`，其接口与 POSIX 标准函数 `open(2)` 相同。比如说，`mc_open()` 可以检查要打开的文件名和打开方式，查一查“访问控制表”，最后调用 `open(2)`，传给它原样的#emph[或]修改过、替换过的文件名和打开方式。

假设目标文件 `vendian_io.o` 直接或间接地调用 `open(2)`，例如 `vendian_io.o` 可能使用 `fopen()` 或 C++ 的 `fstream`。

我们要把 `vendian_io.o` 和 `mc_open.o` 链接起来，使得 `vendian_io.o` 每次（直接或间接）调用 `open(2)`，调用都转给 `mc_open()`。`mc_open()` 可以检查参数，最后自己去调用真正的 `open(2)`。

== 解法 1：用 Linux 2.x 和 GNU `ld`

注意，`vendian_io.o` 和 `mc_open.o` 的源代码都#emph[不]需要：我们只同已经编译好的目标代码打交道。

=== 第 1 步

创建文件 `mc_open_glue.c`：

```c
/*
 ************************************************************
 * 这是一段胶水代码，把我们的 mc_open()“改名”为 open()，
 * 使我们的 mc_open() 取代（介入）
 * 普通的 open(2) 系统调用。
 ************************************************************/

extern int mc_open(const char *filename, const int mode, const int mask);
int open();     /* 抑制错误，因为在 GNU/Linux 和 FreeBSD 上……
                   open(2) 声明为变长参数…… */

int open(const char *filename, const int mode, const int mask)
{
#if !defined(DEBUG)
  return mc_open(filename,mode,mask);
#else
  int result;  printf("\nOpening '%s'...",filename);
  result = mc_open(filename,mode,mask); printf("\nresult... %d",result);
  if(result < 0 )
     perror("opening error");
  return result;
#endif
}
```

除非定义了 `DEBUG`，这个胶水函数只是转到 `mc_open()`。

=== 第 2 步

编译上面的 `mc_open_glue.c`，得到 `mc_open_glue.o`。

=== 第 3 步

按如下方式做出目标文件 `open_ext.o`：

```sh
  ar xv /usr/lib/libc.a open.o sysdep.o
  ld -r -x -wrap open -defsym __wrap_open=__libc_open \
  -defsym __open=mc_open \
  mc_open.o open.o sysdep.o -o open_ext.o
```

=== 第 4 步

把 `vendian_io.o` 同上面两步做出的 `mc_open_glue.o` 和 `open_ext.o` 链接起来，得到最终的可执行文件：

```sh
  gcc vendian_io.o mc_open_glue.o open_ext.o -o vendian_io -lm
```

注意，`libc` 是动态链接的，默认通常就是这样；`mc_open.o` 也可以动态链接进来。

== 解法 2：用 HP-UX 10.x 和系统自带的 `ld`

与上面的解法 1 唯一的不同在第 3 步，现在应当是：

=== 第 3 步

按如下方式做出目标文件 `open_ext.o`：

```sh
  ar xv /usr/lib/libc.a t_open.o
  ld -r -h open -v -B immediate mc_open.o t_open.o -o open_ext.o
```

其余步骤完全相同。

== 解法 3：用 Solaris 2.6 和系统自带的 `ld`

与上面的解法 1 唯一的不同在第 3 步，现在应当是：

=== 第 3 步

按如下方式做出目标文件 `open_ext.o`：

```sh
  ar xv /usr/lib/libc.a libc_open.o open.o open64.o
  ld -r -B local -z redlocsym mc_open.o libc_open.o open.o open64.o -o open_ext.o
```

其余步骤完全相同。

== 解法 4：FreeBSD 3.2 和 GNU `ld`

上面解法 1 的第 1 步和第 3 步须修改如下：

=== 第 1 步

创建文件 `mc_open_glue.c`：

```c
/*
 ************************************************************
 * 这是一段胶水代码，把我们的 mc_open()“改名”为 open()，
 * 使我们的 mc_open() 取代（介入）
 * 普通的 open(2) 系统调用。
 ************************************************************/

extern int mc_open(const char *filename, const int mode, const int mask);
int open();     /* 抑制错误，因为在 GNU/Linux 和 FreeBSD 上……
                   open(2) 声明为变长参数…… */

#if defined(__FreeBSD__)
/* 把 mc_open() 中被包装的 open() 重定向到 _open()，
   由后者真正陷入内核。 */
int __wrap_open(const char *filename, const int mode, const int mask)
{ return _open(filename, mode, mask); }
#endif

int open(const char *filename, const int mode, const int mask)
{
#if !defined(DEBUG)
  return mc_open(filename,mode,mask);
#else
  int result;  printf("\nOpening '%s'...",filename);
  result = mc_open(filename,mode,mask); printf("\nresult... %d",result);
  if(result < 0 )
     perror("opening error");
  return result;
#endif
}
```

=== 第 3 步

按下面的方式做出目标文件 `open_ext.o`：

```sh
  ld -r -x -wrap open mc_open.o -o open_ext.o
```

其他步骤相同。

== 应用：扩展文件名与虚拟文件系统

扩展文件名是可以含有“管道”的文件名，例如 \
#h(1em)`"gunzip < /tmp/aa.gz |"` \
#h(1em)`" | gzip -best > file.gz "`，甚至 \
#h(1em)`" cat file-name | tee transcript |"` \
扩展文件名的另一个例子是 `"tcp://localhost:13"`。这些都是“文件”的#emph[名字]，因此可以传给 `open()`、`fopen()`、`fstream()`、`with-input-from-file` 等等。

这种文件名扩展是在尽可能低的层次上实现的：就在打开文件的请求经由系统调用 `open(2)` 交给内核之前。函数 `sys_open()`（在源文件 `sys_open.c` 中）起着“补丁”的作用：如果用 `sys_open()` 代替 `open()` 打开文件，就能得到 `open()` 的全部功能，外加扩展文件名。注意，内核、libc、任何用户或系统的文件和库，#emph[都]没有以任何方式真正打过补丁或修改过。

函数 `sys_open()` 是 `open(2)` 的预处理器，能处理“`cmd |`”“`| cmd`”或 `"tcp://hostname:port"` 这样的扩展文件名，其中 `cmd` 可以是能传给 `/bin/sh` 的#emph[任何东西]。这个函数在子进程中启动 shell `/bin/sh` 来解释 `cmd`；shell 的 `stdin`、`stdout` 或#emph[两者]就成了这个函数所“打开”的文件。在其他一切方面，`sys_open()` 都等同于 `open(2)`。

必须强调的是，有了这种替换，#emph[不论]用什么办法打开文件——`open()`、`fopen()`、`ofstream()` 等等——都可以交给它扩展文件名，享用扩展文件名的功能。你不需要 Perl 或 Expect：带管道的文件名真的可以出现在打开文件的#emph[任何地方]。

还可以把文件名进一步“扩展”，允许 `http://` 前缀或 `host:port||` 后缀。在后一种情形下，“open”会先做 `listen()`。

扩展文件名和 `open()` 替换是 C++“高级”I/O 与算术压缩类库的一部分。它的 Makefile 会运行一段验证代码，检验介入是否真的起作用。

=== 例子

```
  FILE * fp = fdopen(sys_open(" | gzip -best > file.gz ",
         O_WRONLY | O_CREAT | O_TRUNC,0777),"wb");

  (with-input-from-file
   (string-append "   cat " file-name "|  tee transcript  |") ...)

  cout << "\tReading from a datetime port" << endl;
  FILE * fp = fopen("tcp://localhost:13","r");
  if( fp == 0 )
    perror("Opening failed"), _error("Failure");
  cout << "\t\tthe result is: ";
  int c;
  while( (c = fgetc(fp)) != EOF )
    cout << (char)c;
  fclose(fp);

  (let ((io-port (##open-input-output-file
           "| while read i; do echo $i | sed 's/[Ff]oo/bar/g'; done ")))
    (cerr "\t\tsending pattern: " orig-string nl)
    (display orig-string io-port)
    (display #\newline io-port)
    (flush-output io-port)
    (cerr "\n\t\tdone sending; receiving the result\n")
    (with-input-from-port io-port
      (lambda () [elided])))
```

=== 版本

当前版本为 2013 年 2 月。

=== 参考文献

- #link("https://okmij.org/ftp/Communications.html#cpp.advio")[c++advio: Advanced i/o and arithmetic compression classlib]（已收入本文集的《通信》）
- #link("https://okmij.org/ftp/packages/sys_open.c")[本站的完整源代码存档]（`.c`，20K）
- #link("https://okmij.org/ftp/packages/vendian_io.cc")[验证代码]（`.cc`，15K）， \
  演示怎样在 `fstream` 和 `fopen()` 中使用扩展文件名
- #link("https://okmij.org/ftp/Scheme/tests/vext-io.scm")[一段 Scheme 代码]（`.scm`，6K） \
  展示并验证扩展文件名，以及单向、双向和类似 `"tcp://"`、`"ltcp://"` 的管道
- #link("https://okmij.org/ftp/Scheme/extended_file_names.txt")[Way extended handling of files and "files"]（已收入本文集的《文件名里有什么：大大扩展对文件与“文件”的处理》）（纯文本文件） \
  1999 年 2 月 21 日（星期日）22:57:26 GMT 发表在 comp.lang.scheme 新闻组上的一篇文章
- #link("https://okmij.org/ftp/Haskell/misc.html#sys_open")[Haskell 中的扩展文件名]（已收入本文集的《Haskell 程序设计杂篇》），附有与 `sort` 双向通信的例子（`sort` 代表那些并非专为交互使用而设计的程序）
- #link("https://okmij.org/ftp/HTTP-VFS.html")[Extensible virtual/network file system over HTTP]（已收入本文集的《HTTP 虚拟文件系统》）
