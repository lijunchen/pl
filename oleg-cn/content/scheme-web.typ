#import "../common.typ": *

= Scheme 中的 Web 与 CGI 程序设计 <oleg-scheme-web>

#note[原文：#link("https://okmij.org/ftp/Scheme/web.html")[Web and CGI Programming in Scheme]，作者最后更新于 2002 年 10 月 11 日。]

在 Scheme 中做 HTML、XML、FORM、HTTP 和 CGI 程序设计的工具和实际可用的例子。

- CGI 处理实用工具
- `CGI:url-unquote`：供 CGI 脚本解析 `QUERY_STRING` 和 `POST` 消息的实用工具
- MIME 实体的解析
- 进行一次 HTTP 事务
- `get-url` 与 Web 代理
- 验证 URL：检查网页是否存在，确定它的大小
- 把网页表单与脚本合为一体，检索气象观测站数据库
- `tail-f`：监视文件的 CGI 脚本，用#emph[服务器推送]发送更新
- #link("https://okmij.org/ftp/Scheme/xml.html")[XML 与 Scheme]（已收入本文集）

== 检索气象观测站数据库

一个示例 CGI 脚本，演示了：

- 带“记忆”的网页表单
- 用 SXML 构造网页表单，#emph[并]解析提交来的结果、检查其类型
- 在#emph[伪框架]中呈现查询的答案
- Web 服务

这个脚本已投入实际使用，用来检索空军气象局（Air Weather Service）的主站库目录（Master Station Library Catalog）——一个收录了所有气象观测站的数据库。想看脚本实际运行，可以点下面通往 #emph[metnet] 网站的链接。

脚本里有大量通用的代码，用于 Web 服务和常见的表单处理杂务。我的其他许多 CGI 脚本都是克隆这个脚本、再作相应修改写成的。

=== 版本

当前版本为 3.3，2002 年 9 月 28 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/search-mslib.scm")[search-mslib.scm]（16K） \
带注释的源代码

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）

后文“CGI 处理实用工具”一节

以及本站介绍过的其他过程：串的解析、POSIX 接口等等。

== `get-url` 与 Web 代理

Web 代理是代表用户在网上冲浪的应用程序；它们做的事情之一，是从塞满广告和其他废话的 HTML 页面里摘出有用的信息。下面那篇文章介绍并讨论了一个这样的 Web 机器人。它抓取指定股票的最新成交价，格式便于进一步处理或分析。代理的代码实现了一个函数 `get-url`。这个通用的函数也可以单独使用，从 Web 服务器上取回一个网页或文件。它能处理直接连接，也能处理经过代理服务器的连接。

=== 版本

当前版本为 1.1，1999 年 12 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/web-robot.txt")[Tcl, Scheme, Web, robot \[Re: Why Scheme?\]]（已收入本文集的《Tcl、Perl 与 Scheme：网络机器人与去除 HTML 标签》）（纯文本文件） \
1999 年 12 月 26 日星期日 22:50:47 GMT 贴在新闻组 comp.lang.scheme 上的文章。文中有这个股票报价机器人的 Scheme 和 Tcl 源代码。Scheme 代码中包括 `get-url` 函数的源代码。

#link("https://okmij.org/ftp/syscall-interpose.html")[把单向、双向和 TCP 管道当作普通文件]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》） \
详细解释这个技巧及其应用。

#link("https://okmij.org/ftp/Scheme/tests/vext-io.scm")[vext-io.scm]（18K） \
演示并验证扩展文件名、单向和双向管道以及类似 `tcp://` 的管道的代码。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）

== 验证 URL

这段简单的 Scheme 代码根据 URL 检查资源是否存在。如果资源（例如一个网页）确实存在，代码就确定并打印出资源的大小。

这段代码是个例子，演示怎样完全在 Scheme 中提交 HTTP 请求、解析 HTTP 响应。

=== 版本

当前版本为 1.1，1999 年 2 月 21 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/extended_file_names.txt")[Way extended handling of files and "files"]（已收入本文集的《文件名里有什么：大大扩展对文件与“文件”的处理》）（纯文本文件） \
1999 年 2 月 21 日星期日 22:57:26 GMT 贴在新闻组 comp.lang.scheme 上的文章

#link("https://okmij.org/ftp/syscall-interpose.html")[把单向、双向和 TCP 管道当作普通文件]（已收入本文集的《不打补丁，在链接时从用户层截获系统调用、介入库函数》） \
详细解释这个技巧及其应用。

#link("https://okmij.org/ftp/Scheme/tests/vext-io.scm")[vext-io.scm]（18K） \
演示并验证扩展文件名、单向和双向管道以及类似 `tcp://` 的管道的代码。

后文“进行一次 HTTP 事务”一节

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）

== CGI 处理实用工具

一组做常见 CGI 处理的过程，其中最值得一提的是

```
CGI:lookup NAME TYPE [DEFAULT-VALUE]
```

这个过程在 CGI 变量中查找 `NAME`（一个符号），把结果转换成 `TYPE` 类型。如果 `NAME` 没有 CGI 绑定而又指定了 `DEFAULT-VALUE`，过程就返回 `DEFAULT-VALUE`；否则报错。`TYPE` 转换失败也会报错。`TYPE` 是个符号，取以下几种之一：`token`、`tokens`、`string`、`io`、`int`、`number`。源代码中详细的注释说明了过程怎样处理 CGI 参数的全部四种情形：`param=`、`param`、`param=val` 和 `param=val1+val2`。

这组实用工具里还有其他几个有用的过程：从 GET 或 POST 请求中取得查询串，把查询串解析成参数绑定的关联表，确定远程用户的名字，处理 CGI 脚本中引发的信号。

=== 版本

当前版本为 3.4，2002 年 9 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/cgi-util.scm")[cgi-util.scm]（11K） \
带注释的源代码

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）

函数 `CGI:exception-handler` 需要#link("https://okmij.org/ftp/Scheme/util.html#srfi-12")[异常处理 SRFI-12]（已收入本文集的《Scheme 实用函数》）

过程 `OS:getenv`；在许多 Scheme 系统上，可以把它定义为 `getenv`

== 供 CGI 脚本解析 `QUERY_STRING` 的实用工具

——扩展过程：`CGI:url-unquote QUERY-STRING` \
把形如

```
parm1=val1&parm2=val2+val%253+val4&%7Eparm3=&parm4
```

的 CGI 引用串转换成关联表

```
((parm4) (~parm3 "")
 (parm2 "val2" "val%3" "val4")
 (parm1 "val1"))
```

解析由一台#emph[有限状态机]完成，它考虑的是：（i）当前状态：在找参数，还是在找值；（ii）动作前缀：`=`、`+` 或 `&`；（iii）动作前缀之后的词法单元。

这个函数用来解析 `QUERY_STRING`、`POST` 动作消息，或者 HTTP 服务器传给 CGI 脚本的类似参数。

=== 版本

当前版本为 1.2，1997 年 11 月 17 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/CGI-unquote.scm")[CGI-unquote.scm]（5K） \
带注释的源代码，附一组验证测试。 \
前文“CGI 处理实用工具”一节

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）

== MIME 实体的解析

/ 解析 content-type 串：#h(1em)`MIME:parse-content-type CTYPE-STR`: 给定形如 `media-type [; attr=value]*` 的 content-type 串 `CTYPE-STR`，过程返回关联 `(attr . value)` 组成的表，其中 `attr` 是符号，`value` 是串。媒体类型作为一个以 `=mime-type` 为标签的关联返回。Content-Type 串的语法见 RFC2616（HTTP/1.1）的 2.2 节和 3.6 节。 \
  例如，给定 content-type 串

  ```
  text/html; cid=10;name=" val "
  ```

  函数返回表

  ```
  ((=mime-type . "text/html") (cid . "10") (name . " val "))
  ```
/ 从端口读取 MIME 头部：#h(1em)`MIME:read-headers PORT`: 这个过程从 `PORT` 读取 MIME 头部。读完后，端口位于结束头部的那个空行之后。 \
  这个过程可以用来读取电子邮件的头部，或 HTTP 服务器的响应头部。

=== 平台

这个软件包在 Bigloo 2.4b、GambitC 3.0、SCM 5d2 和 MIT Scheme 7.5.2 上测试过。

=== 版本

当前版本为 1.1，2002 年 7 月 8 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/mime.scm")[mime.scm]（6K） \
带注释的源代码

#link("https://okmij.org/ftp/Scheme/tests/vmime.scm")[vmime.scm]（3K） \
带注释的验证代码

后文“进行一次 HTTP 事务”一节

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）

== 进行一次 HTTP 事务

这段代码实现了 HTTP 1.1 文档 \[RFC 2068\] 所定义的 HTTP 事务的基本流程。就是说，这段代码：

- 打开一个 HTTP 连接（直接连接或经过代理服务器），
- 发送请求，
- 等待回复，
- 分析返回码，
- 解析响应头部，
- 分派给处理回复数据的程序，
- 关闭连接。

`http-transaction REQ-METHOD REQ-URL REQ-PARMS RESPONSE-HANDLER`

这里，`REQ-METHOD` 是个串，通常是 `"GET"` 或 `"POST"`，不过也可能允许许多别的方法。`REQ-URL` 是 HTTP 服务器的绝对 URL。`REQ-PARMS` 是一个关联表，即由 `(name . value)` 对组成的表；可以把它看作过程 http-transaction 的“关键字参数”。所有关键字参数都是可选的：省略了或者值指定为 `#f`，就使用合适的默认值。支持以下“关键字参数”：`http-proxy`、`user-agent`、`http-req`、`logger`。完整的说明见代码开头的注释。

`RESPONSE-HANDLER` 是一个过程 `RESP-CODE RESP-HEADERS RESP-PORT => ANY`。其中 `RESP-CODE` 是个数，即某个 HTTP 状态码，例如 200、304、404 或 500。参数 `RESP-HEADERS` 是由 `(http-header-name . http-header-val)` 对组成的表，其中 `http-header-name` 是大写的符号。这个表装着 HTTP 服务器的响应头部。除了 HTTP 1.1 定义的标准头部名，还有一个特殊的对 `(HTTP-RESPONSE . the-whole-response-line)`，把完整的 HTTP 响应行告诉响应处理程序。参数 `RESP-PORT` 是个输入端口，回复若有正文，就从这里读。

验证代码给出了几个调用 `http-transaction` 的例子：取回网页，提交网页表单，或者做其他 HTTP 远程过程调用。

=== 平台

这个软件包在 Bigloo 2.4b 和 GambitC 3.0 上测试过。

=== 版本

当前版本为 2.0，2002 年 8 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/http.scm")[http.scm]（11K） \
带注释的源代码

#link("https://okmij.org/ftp/Scheme/tests/vhttp.scm")[vhttp.scm]（4K） \
带注释的验证代码

#link("http://www.usenix.org/publications/login/2000-4/features/speaking.html")[Speaking HTTP: A File-Uploader Tool] \
USENIX ;login: — vol. 25, No. 2 — April 2000, pp. 6-14.

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）

前文“MIME 实体的解析”一节

#link("https://okmij.org/ftp/Scheme/util.html#srfi-12")[异常处理 SRFI-12]（已收入本文集的《Scheme 实用函数》）

== `tail-f`：监视文件的 CGI 脚本

HTTP 服务器处理形如 \
`/cgi-bin/tail-f?period=600&file=/opt/apache/logs/access` \
的 URL 时，会启动这段 CGI 代码。

这段代码监视给定的 `file`，把它的最后 `nlines` 行发给客户端。脚本看过文件一眼之后并不退出，而是持续监视，每隔 `period` 秒检查一次。用户代理（也就是浏览器）关闭连接时（例如用户按了‘停止’按钮），监视就停止；文件消失时，监视也会结束。总之，这类似于大家熟悉的 UNIX 命令 `tail -f`，只不过是跨网络工作的。

打开 `tail-f` 的 URL，就启动了一台由服务器和浏览器构成的#emph[有限自动机]。它不需要用户干预，很快就走过几个状态。这台有限状态机到达终止状态时，把计算的结果留在浏览器窗口里：一个框架集，上面是一个 HTML 表单，下面是 `file` 的末尾几行。上框架的表单列出脚本的参数——文件名、监视周期、nlines——以及它们指定的或隐含的值。你可以直接在表单上输入或修改这些参数，然后点击 watch 按钮。下框架显示文件的末尾，借助#emph[服务器推送]自动更新。

扫描文件时，我们有意不去直接定位文件。一来，`fseek()` 之类的函数在 Scheme 中并不标准；二来，把文件当作纯粹的顺序流，就能处理本身不是普通文件的 `file`：命名（`FIFO`）管道、原始设备、串口等等。

=== 版本

当前版本为 2.0，1997 年 3 月 21 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/tail-f.scm")[注释详尽的源代码。]（纯文本文件） \
代码实现了全部的 CGI 功能、tail-f 功能和服务器推送。它还声明并实现了一个循环缓冲区对象，可以单独使用。

#link("https://okmij.org/ftp/web-computer.txt")[The Web IS a computer, HTML its language (and a pushy Scheme CGI setting it off)]（已收入本文集的《网络就是计算机，HTML 是它的语言》）（纯文本文件） \
1997 年 3 月 25 日星期二 13:17:13 CST 贴在新闻组 comp.lang.scheme、comp.programming、comp.infosystems.www.authoring.cgi 和 comp.infosystems.www.misc 上的 USENET 文章。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）
