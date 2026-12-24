#import "../common.typ": *

= 文件名里有什么：大大扩展对文件与“文件”的处理 <oleg-extended-file-names>

#note[原文：#link("https://okmij.org/ftp/Scheme/extended_file_names.txt")[Way extended handling of files and "files"]，1999 年 2 月 21 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/web.html#validate-url")[Validating a URL]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）。]

本文讨论文件和#emph[“文件”]的读、写和“更新”。文中虽有 Scheme 代码，题目却并非专门针对 Scheme，为此我表示歉意。

但愿下面的 Scheme 代码说得比我清楚：

```scheme
(cerr "当前日期是："
        (lambda (port) (with-input-from-file "tcp://localhost:13"
                         (lambda () (port-copy (current-input-port) port)))))

(cerr "一种特别邪门的字符串替换法……\n")
(let ((orig-string "Foo foofs here...")
      (subst-string "bar barfs here...")
  (file-name "| while read i; do echo $i | sed 's/[Ff]oo/bar/g'; done "))
    (cerr "\n\tPerforming a string substitution via sed ..."
          "\n\t\tOpening a file '" file-name "'\n")
    (let ((io-port (##open-input-output-file file-name)))
      (cerr "\t\tsending pattern: " orig-string nl)
      (display orig-string io-port)
      (display #\newline io-port)
      (flush-output io-port)
      (cerr "\n\t\tdone sending...\n")
      (with-input-from-port io-port
        (lambda ()
          (let ((read-str (next-token '() '(#\newline *eof*))))
            (cerr "\n\t\tread: " read-str nl)
            (assert (equal? read-str subst-string))
            (assert-curr-char '(#\newline) ""))))
      (cerr "\n\t\tone more time... [elided]\n")))
```

```scheme
(define (validate-url url)

  (define (split-url url handler)
  (with-input-from-string url
    (lambda ()
      (assert (equal? "http:" (next-token '() '(#\/))))
      (assert-curr-char '(#\/) "")
      (assert-curr-char '(#\/) "")
      (let* ((hostname (next-token '() '(#\/ *eof*)))
              (resource (next-token '() '(*eof*))))
        (handler hostname resource)))))

 (define (validate hostname resource)
  (let ((io-port (##open-input-output-file
                  (string-append "tcp://" hostname ":80"))))
    (display "HEAD " io-port) (display resource io-port)
    (display " HTTP/1.0\r\n\r\n" io-port)
    (flush-output io-port)
    (with-input-from-port io-port
      (lambda ()
        (let* ((proto-id (read)) (resp-code (read)))
          (cond
           ((= resp-code 200)
            (cerr "resource " resource " found at " hostname " length "
                  (let loop ((token
                              (next-token '(#\return #\newline)
                                     '(#\return #\newline #\: *eof*))))
                    (cond
                     ((eof-object?
                (skip-while '(#\return #\newline #\: *eof*))) "unknown")
                     ((string-ci=? token "content-length")
                      (read))
                     (else
                      (loop (next-token '()
                             '(#\return #\newline #\: *eof*)))))) nl))
           (else
            (cerr "\nA bummer:")
            (port-copy (current-input-port) (current-output-port)))))))))

        (split-url url validate))

(validate-url "http://www.iro.umontreal.ca/~gambit/") ==>
resource /~gambit/ found at www.iro.umontreal.ca length 11598
```

为清楚起见，最后一个例子略有简化。

“`tcp://localhost:13`”和“`| while read i; do echo $i | sed 's/[Ff]oo/bar/g'; done `”看上去像是别的东西，但它们都是普通的文件名，至少在 Gambit 看来如此。当然，这些文件名的确看上去像别的东西，用起来也确实是别的东西。#link("https://okmij.org/ftp/Scheme/vext-io.scm") 中有更多的例子。

注意，Gambit 有一个特殊函数 `##open-input-output-pipe`。它的实现（`.../gambc30/lib/os.c`）中有这样一段：

```c
default: /* ___IO_INPUT_OUTPUT */
  ___free_mem (stream);
  return 0; /* 不允许双向管道 */
```

正如上面的 Scheme 片段所示，命运还是开恩，允许了双向管道。还要注意，看来根本不需要单独的函数 `open-input-output-pipe`，普通的 `with-input-from-file` 等就够了。

非常感谢 Marc Feeley 提供了 Gambit 及其扩展的 I/O 函数，并公开了源代码。代码开头的那些扩展文件名并非 Scheme 所专有（所以我才道歉）。下面是用另一种语言写的类似代码：

```cpp
     // 在文件名 "tcp://hostname:7" 上创建 fstream，
     // 并测试通过这个流的回显
 strstream filename; filename << "tcp://" << hostname << ":7" << ends;
 cout << "\tEchoing: opening a fstream '" << filename.str()
      << "'" << endl;
 fstream fp(filename.str(),ios::in|ios::out);
 if( !fp.good() )
   perror("Opening failed"), _error("Failure");
 const char pattern [] = "1234567\r\n\007\r\n";
 char reply [sizeof(pattern)];
 cout <<"\t\tsending " << pattern << "..." << endl;
 fp << pattern; fp.flush(); assert( fp.good() );
 cout << "\t\treceiving...";
// ［下略，见 https://okmij.org/ftp/packages/vendian_io.cc］
```

这段代码使用#emph[原封不动的]（未经修改的）GNU libstdc++.a，它是静态链接的。没有以任何方式改动系统库或操作系统内核，不需要任何特权，也不需要 C++ 流库或系统库的源代码。我在 HP-PA B10.10、Sun/Solaris 2.6 和 Linux 2.0.33 上运行过这段代码。整个花招都建立在一个函数 `sys_open.c` 上：#link("https://okmij.org/ftp/packages/sys_open.c")。这个函数用起来与普通的 open(2) 一样，但允许（大大）“扩展的”文件名：单向管道、双向管道和 TCP 管道。实现 Scheme 或自己喜欢的任何其他语言时，可以调用这个函数来代替普通的 `open()`。不过，其实不必修改源代码，甚至不需要源代码，因为可以“不打补丁，在用户层、在链接时拦截系统调用并介入库函数”：#link("https://okmij.org/ftp/syscall-interpose.html")（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》）。虽然该网页没有提到 Sun/Solaris，这个花招在该平台上也管用，只是我还没有更新网页。

注意，在 Linux 上甚至可以玩更大的花招。例如 `fopen("tcp://hostname:13")`，就像这样：

```cpp
strstream filename; filename << "tcp://" << hostname << ":13" << ends;
 cout << "\tReading from a datetime port: opening a FILE '"
      << filename.str() << "'" << endl;
 FILE * fp = fopen(filename.str(),"r");
 if( fp == 0 )
   perror("Opening failed"), _error("Failure");
 cout << "\t\tthe result is: ";
 int c;
 while( (c = fgetc(fp)) != EOF )
   cout << (char)c;
 fclose(fp);
```

这当然不是查询系统日期的最快方法。不过这个例子说明，名为“`tcp://hostname:13`”的“文件”一旦打开，在 C、Scheme 和任何其他语言看来，就与任何普通的 `FILE*` 一样。同样，这里没有修改任何系统库、用户库或源代码。

我在 Scheme 代码中使用伪装成文件名的 TCP 管道，与远程的 CGI 脚本（也是用 Scheme 写的）通信，也就是作某种远程方法调用。这个题目看来很迷人，关于扩展文件名，我几乎可以滔滔不绝地说下去。但是过去的教训告诉我，最好就此打住。
