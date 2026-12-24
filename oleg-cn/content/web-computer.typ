#import "../common.typ": *

= 网络就是计算机，HTML 是它的语言 <oleg-web-computer>

#note[原文：#link("https://okmij.org/ftp/web-computer.txt")[the Web IS a \_computer\_, HTML its language (and a pushy Scheme CGI setting it off)]，1997 年 3 月 25 日发布在新闻组 comp.lang.scheme、comp.programming、comp.infosystems.www.authoring.cgi 和 comp.infosystems.www.misc 上。索引页条目见 #link("https://okmij.org/ftp/Communications.html#web-computer")[The Web IS a computer, HTML its language (and a pushy Scheme CGI setting it off)]（已收入本文集的《通信》）。]

标题老套，请见谅；不过我说的就是#emph[字面上的意思]。本文要描述一台计算机（一台多线程的有限状态机）：网络是它的“硬件”，HTTP 服务器和浏览器是它的#emph[两台]引擎，携带 HTML 内容的 HTTP 消息是它的数据，URL 是它的程序计数器。这一大套东西真的能自行执行一连串的步骤，查询并改变全局状态：它确实在#emph[计算]。顺便说一句，启动整个过程的 CGI 脚本还能服务于#emph[真正]的目的，比如监视操作系统的日志。

不久前，comp.programming 上讨论过 HTML 是不是程序设计［语言］。浏览器与 HTTP 服务器的交互，通常就是浏览器发送请求，服务器答复，然后两者都不再作声；说这是计算，未免牵强。这就好比按下计算器上的“PI”键，就说它“算出”了 3.141592。许多人可不会这么慷慨，把简单的取数称作计算。不过，有些计算器（在适当编程并启动之后）能#emph[自动地]执行#emph[一连串]步骤，查询和修改全局环境，得出某种（可见的）结果。我们马上就要说明，整个 HTTP 网络也能如此。因为携带着全局状态到处走、并告诉浏览器切换到另一个状态的，正是 HTML 代码，所以称 HTML 为程序设计语言是理所应当的。

本文的标题中提到时髦词“push”，并非无缘无故：CGI 脚本真正干活时，做的正是服务器推送。而且没错，这个 CGI 脚本完全是用 Scheme 写的。但愿这也回答了（最近发布在 comp.lang.scheme 上的）一个问题：Scheme 到底有没有真正的用处。

要启动网络计算，请“打开 URL”

```
http://your.host/cgi-bin/tail-f
```

也可以顺便指定参数（特别是当 URL 要嵌入链接时）：

```
http://your.host/cgi-bin/tail-f?period=600&file=/w/web/ns-home/httpd-80/logs/access
```

顾名思义，这个脚本监视给定的 `file`，把它最后的 `nlines` 行发送给客户端。脚本看了文件一眼之后并不退出，而是继续监视，每隔 `period` 秒检查一次。用户代理（即浏览器）关闭连接时，例如用户按下“停止”按钮时，监视就停止。当然，如果文件消失了，监视也会终止。总之，它类似于大家熟悉的 UNIX 命令“tail -f”，只是跨网络工作。

打开 tail-f 的 URL，就启动了由服务器、网络和浏览器组成的有限自动机。它停下来时，你会看到计算的结果：一组框架，上面是 HTML 表单，下面是 `file` 的最后几行（如果 URL 中指定了文件名）。表单（上面的框架）给出脚本的参数，即文件名、监视周期和 `nlines`，以及它们的指定值或默认值。可以直接在表单上输入或修改，然后点击“watch”按钮。下面的框架显示文件的末尾（或者说明为什么做不到，例如文件不存在或无法读取）。

除了参数 `file`、`nlines` 和 `period`，脚本还使用一个“内部”参数 `send`，它携带自动机的状态，并在自动机的两台引擎，即服务器与浏览器之间传递。自动机一共有四个状态：

- 初始状态（\#0）：没有参数 `send`。脚本只输出总体结构（各个框架）。它的第一个框架（或 `<NOFRAMES>` 的主体）将以 `send=form` 再次调用本脚本，第二个框架将以 `send=watch` 调用本脚本（这样，计算就分叉成两个并行的“线程”了）！
- 制作主体：`send=form`。制作一个带有当前 tail-f 参数的表单，发送给客户端。表单的 ACTION 就是带有 `send=watch` 的本脚本。
- 启动对文件的监视：`send=watch`。找到文件，让用户知道监视即将开始。
- 真正监视文件：`send=watching`。

一旦启动，自动机就会走过所有这些状态，不需要用户的任何干预。做有用工作的是最后的终止状态：它检查文件，用“服务器推送”把文件的最后几行发送给用户。

顺便说一句，扫描或监视文件时，我们有意不使用文件的直接定位。首先，`fseek()` 等函数在 Scheme 中不是标准的。其次，把文件当作纯粹顺序的流来处理，就能处理本身并非普通文件的“文件”：具名（FIFO）管道、裸设备、串行端口等。例如，可以创建并激活一个 FIFO 管道：

```bash
bash$ mknod /tmp/tf1 p
bash$  while true; do date > /tmp/tf1; sleep 10; done
```

然后打开 URL `http://your.host/cgi-bin/tail-f?file=/tmp/tf1&nlines=2`，或者干脆打开 `http://your.host/cgi-bin/tail-f`，再在表单中输入“`/tmp/tf1`”。此后，每当你瞥一眼屏幕，都会看到下面的框架中有最近的两个时间戳，自动地更新和“滚动”。

这个脚本已在下列环境中测试过：Mac 和 UNIX（HP-UX 10.00、Solaris 2.3）上的 Netscape 3.0，Win95 上的 Netscape 2.01，以及（功能受限的）Win95 上的 IE 3.0。CGI 脚本本身由 Scheme 解释器兼编译器 Gambit 解释执行。脚本也可以编译，即由 GambitC 编译器（gambc24g）翻译成 C，再编译成独立的可执行文件。可惜，我没有可供公众访问的 HP 机器，也没有已经装好 Gambit 或 Scheme 解释器、编译器的其他计算机。

脚本的文本见 #link("https://okmij.org/ftp/Scheme/tail-f.scm")。我的 Scheme 代码中使用的 `++`、`--!` 等宏以及过程 `cout` 和 `cerr`，定义见 #link("https://okmij.org/ftp/Scheme/myenv.scm")，说明见 #link("https://okmij.org/ftp/Scheme/")（已收入本文集的《Scheme 杂集》）。脚本实现了全部的 CGI 功能、tail-f 功能和“服务器推送”。它还定义了把 `QUERY_STRING` 解析成关联表的 `CGI:url-unquote`，声明并实现了循环缓冲区对象。后两部分可以独立使用。

下面的片段取自 `tail-f.scm`，展示用 Scheme 作 CGI 编程究竟是什么样子。顺便说一句，这个片段说明脚本怎样让浏览器在另一个状态中再次调用它自己。片段稍长，请见谅。

```scheme
(let*
  ((query-string (OS:getenv "QUERY_STRING"))
   (query-parms (append (CGI:url-unquote (or query-string ""))
                ; 可选参数的默认值
      '(("period" "5") ("nlines" "10"))))

   (self-url (string-append "http:"
       (or
         (OS:getenv "SCRIPT_NAME")
         (CGI:bail-out "SCRIPT_NAME env parameter expected"))))
  )
                ; 准备监视文件……
(define (TF:prepare-watch)
  (if (or (not file-to-watch) (string=? file-to-watch ""))
    (CGI:bail-out "no file name specified"))
  (if (not (OS:file-exists? file-to-watch))
    (CGI:bail-out "The file " file-to-watch " does not exist<BR>"
      "or is not permitted to read"))
  (let ((self-url-full
        (string-append self-url "?" (or query-string "")
          (if query-string "&" ""))))
    (cout "Content-type: text/html" nl nl
      "<HTML><HEAD><META HTTP-EQUIV=\"Refresh\" CONTENT=\"0; URL="
        self-url-full "send=watching\">"
        "</HEAD><BODY><P>Starting watch of " file-to-watch
       "<P>After the file is completely scanned, this display would "
       "<I>automatically</I> change "
       "and you will see the last " nlines " lines of the file<P><BR>" nl
       "If the change does not seem to be coming for a long time, "
       "your browser may not support "
       "a &lt;META&gt; tag. In this case, please "
        "<A HREF=\"" self-url-full "send=watching\">follow this link</A>"
        "</BODY></HTML>" flush-output)))
```

要运行这个脚本，需要 Gambit（2.4g）或任何其他 Scheme 解释器；我也可以提供 HP-UX 平台的（从 Scheme 翻译成 C 之后）编译好的可执行文件。

提醒一句：凡是脚本能读的文件，它真的都会把末尾告诉你。因此，你的系统上每个 world-readable（人人可读）的文件，嗯，就都成了全#emph[世界]可读的。系统管理员也许不喜欢这个主意。不过，很容易加上某种形式的文件访问控制，例如修改脚本，只允许检查 `/tmp` 目录中的文件。更好的办法是利用 HTTP 服务器已经提供的功能：把 tail-f 脚本放到由 `.htaccess` 控制访问的目录中。
