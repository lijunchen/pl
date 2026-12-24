#import "../common.typ": *

= Scheme 的数据库接口 <oleg-db-interface>

#note[原文：#link("https://okmij.org/ftp/Scheme/prim-db-intf.txt")[The most primitive and nearly universal database interface] 与 #link("https://okmij.org/ftp/Scheme/db-interface.txt")[Platform-independent higher-order distributed SQL database interface]，分别于 1997 年 10 月 31 日发布在新闻组 comp.lang.scheme 上，1998 年 11 月 15 日发布在 comp.lang.scheme、comp.lang.lisp 和 comp.databases 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/#db.scripting")[The most primitive and nearly universal database interface]（已收入本文集的《Scheme 杂集》）。]

== 最原始而又几乎通用的数据库接口

本新闻组中有人想了解免费的关系数据库或对象数据库接口，以及现成可用的软件包。我想介绍一种唾手可得的穷人的解法。它的扩展版本，也就是客户端－服务器、网关之类的东西，也会给出（以 Informix On-Line 为例）。

要点如下：

```scheme
; 配置参数，针对 Illustra RDBMS
; 这一特定情形
(define DB:RUN-SQL-CMD
  "/usr/local/ill/bin/nsql -U miadmin -n -w 0 -T ndb")

; 把给定的 SQL 语句交给数据库运行，
; 以词法单元（字段）的表返回结果
; 假定 SQL 输出中的不同字段
; 用字符 '%' 分隔
(define (DB:run-sql-statement stmt)
  (with-input-from-file
   (string-append DB:RUN-SQL-CMD " -c \"" stmt "\" | ")
    (lambda ()
      (do ((result '()
                      (cons (next-token '(#\space #\% #\tab #\newline)
                                             '(#\% #\newline *eof*))
                             result)))
            ((eof-object? (skip-while '(#\newline))) (reverse result))))))
```

它很丑，很平凡，却几乎通用：#emph[任何]带有用户前端的 RDBMS，都可以用这种方式与 Scheme 接口。

的确，给定 SQL 语句，这个接口只是把它传给前端解释器，取得结果，切分成词法单元，返回由所查询的全部字段的值组成的表。例如，如果查询返回三行，每行两个字段，结果就是由 6 个字符串组成的表。很容易修改函数，把属于同一行的字段归入子表，不过我发现平坦的表更便于处理。当然，要真正把 SQL 前端吐出的文本行分成字段，需要确保字段的值有适当的分隔。`nsql` 在输出中用空白来分隔字段，可惜字符字段自身可能含有空白。这时，下面的花招很有帮助：

```scheme
(define (describe id)
  (DB:run-sql-statement
   (string-append
  "select unique term_id::text || '%', name || '%', context_t "
  "from Terms where term_id='"id "';")))
```

这样执行的 SQL 语句显然不应太长。不过在实际中，这个限制并不很碍事：我有一次交给 `DB:run-sql-statement` 的语句长达 17 行。我还用这个接口计算过两个表的传递闭包（“物料清单”一类的问题，又因零件可以互换而更为复杂）。尽管极其低效，对 CGI 脚本来说，这个接口的响应时间仍然令人满意。

可以很容易地在 Scheme 中以真正的客户端－服务器方式操纵前端 SQL 解释器。这时，SQL 语句的大小完全没有额外的限制。此外，按照真正的客户端－服务器精神，每次会话只建立一次数据库连接，会话期间可以作许多次查询和更新。下面的例子使用 Informix 7.2 On-Line。

```scheme
                ; 配置参数
(define DB:PIPE-TO-SQL "/tmp/sql-to")
(define DB:PIPE-FROM-SQL "/tmp/sql-from")
(define DB:NAME "sysmaster")    ; 供查询的样例数据库
                                ; 顺便说一句，它是 Informix On-Line
                                ; RDBMS 的系统目录
(when #t
(cerr nl "Launching an SQL middle-server..." nl)
(OS:remove DB:PIPE-TO-SQL)
(OS:remove DB:PIPE-FROM-SQL)
(OS:system (string-append "/etc/mknod " DB:PIPE-TO-SQL " p "))
(OS:system (string-append "/etc/mknod " DB:PIPE-FROM-SQL " p "))
(OS:system (string-append "exec_with_piped " DB:PIPE-TO-SQL
    " 'dbaccess " DB:NAME " - > /tmp/log 2>&1' &"))
)
        ; 把给定的 SQL 语句交给数据库运行，
        ; 以词法单元的表返回结果；
        ; 假定 SQL 输出中的不同字段
        ; 用字符 '%' 分隔
        ; 这个函数的参数个数可变，所有的参数
        ; “拼接”起来构成一条 SQL 语句
(define (DB:run-sql-statement stmt1 . stmt-others)
  (with-output-to-file DB:PIPE-TO-SQL
    (lambda ()
      (display "unload to ")
      (display DB:PIPE-FROM-SQL)
      (display " delimiter '%' ")
      (display stmt1)
      (for-each (lambda (stmt) (display stmt)) stmt-others)))
  (with-input-from-file DB:PIPE-FROM-SQL
    (lambda ()
      (do ((result '()
                   (cons (next-token '(#\space #\% #\tab #\newline)
                                     '(#\% #\newline *eof*))
                         result)))
          ((eof-object? (skip-while '(#\newline #\%))) (reverse result))))))


        ; 演示过程：根据名字（模式）查找表，
        ; 并打印它的行数
(define (lookup-table-by-patname table-pat-name)
  (cout nl "Information for tables " table-pat-name nl)
  (let ((result
        (DB:run-sql-statement
            "select N.tabname, I.ti_nrows from systabnames N, systabinfo I "
            "where N.partnum = I.ti_partnum AND tabname LIKE '"
            table-pat-name "' ORDER BY 2;")))
    (do ((result result (cddr result)))
        ((null? result) (newline))
        (cout "Table " (car result) " has " (cadr result) " row(s)" nl))))

(lookup-table-by-patname "%auth%")
(lookup-table-by-patname "%systa%")
```

附：`next-token`、`skip-while` 等 Scheme 原语，以及 `exec_with_piped`，都是我的另一些穷人的小玩意。源代码和详情见

#link("https://okmij.org/ftp/Scheme/")（已收入本文集的《Scheme 杂集》） \
#link("https://okmij.org/ftp/Communications.html#sh-agents")（已收入本文集的《通过管道操纵守护进程：用 sh 写新闻阅读器？可以！》）

== 平台无关的高阶分布式 SQL 数据库接口

下面介绍 SQL 数据库的一个高阶 Scheme 接口。它在精神上类似于 ChezSybase 或 WB-tree，主要的区别在于，这个接口及其实现与数据库和平台无关。它可以用于任何提供命令行 SQL 访问的数据库，任何支持 POSIX 管道的平台，任何带有某种 POSIX 接口的 Scheme 系统。而且，数据库访问工具不必安装在运行 Scheme 客户端应用程序的那台计算机上，更不用说数据库服务器了，本节最后几段会说明这一点。因此，这个接口真正是分布式的。

人们熟悉的 X/Open SQL 调用层接口（CLI）是 ODBC 的一部分，层次相当低。你提交查询，得到“结果集”，然后不断地调用它的 `next-row` 方法，直到结果集耗尽。Scheme 作为高阶语言，可以把迭代做得更好，不必把内部的迭代上下文，即结果集，交给应用程序。用户如果从来拿不到结果集，就没有机会把它弄坏，或者把它传给错误的方法，或者在错误的时候传递。因此，数据库访问驱动程序也就完全不必费心检查从用户那里得到的结果集是否有效。

例子：

```scheme
                ; 找出名字与 table-pat-name 匹配的表
(let ((table-names-rows       ; 表名与行数的关联表
      (DB:for-each
        (lambda (tab-name nrows)
          (cout "Table " tab-name " has " nrows " row(s)\n")
          (assert (string->number nrows))
          (cons tab-name (string->number nrows)))
          "select trim(N.dbsname) || ':' || N.owner || '.' || N.tabname, "
          " I.ti_nrows from sysmaster:informix.systabnames N,"
          " sysmaster:informix.systabinfo I "
          "where N.partnum = I.ti_partnum AND tabname LIKE '"
          table-pat-name "' ORDER BY 2;"))) ...)

; 执行由 query-strings 指定的查询，
; 把答复格式化成一组 HTML OPTIONS 字符串。
; 预期查询返回一行或几行，每行两列：id 和 descr，
; 其中 descr 是与 id 关联的某个字符串。
; 对返回的每一行，写出一个 HTML OPTION 标签
; <OPTION VALUE=id>descr
(define (query->OPTIONS . query-strings)
  (apply DB:for-each
    `(,(lambda (id descr)
      (cout "\n<OPTION VALUE=\"" id "\">" descr)
      '())
    ,@query-strings)))

(cout "<H3>You are currently subscribed to</H3><SELECT NAME=cid SIZE=10>"
  (lambda ()
    (query->OPTIONS
      "SELECT class_id, descr FROM ClassesOfThings WHERE class_id IN "
      (list-intersperse (cgi#subscribed :as-list) ",") ";" ))
 "</SELECT>\n<BR>You may select a channel and ...")
```

接口由主要过程 `DB:for-each` 和它的几个小变体组成，后者为常见的特殊情形作了优化：`DB:for-singleton` 预期查询至多返回一行，`DB:assoc-val` 预期结果至多一行一列。还有一个过程 `DB:imperative-stmt`，根本不预期任何结果，用于 INSERT、UPDATE、SET 等语句和 DDL 语句。

主要过程 `DB:for-each` 类似于 `for-each` 或 `map` 原语。类似，但不相同：`DB:for-each` 返回的表，元素可以少于所处理的行数；而处理的行数，又可以少于结果表的行数。

#link("https://okmij.org/ftp/Scheme/db-util.scm") 含有完整的说明和实现。实现既可以把数据库连接放入连接池，也可以每次会话都重新建立连接。默认是后者；实现连接池的那些代码，用专门的注释标出。

实现依赖于数据库的命令行访问工具，它能从标准输入（管道）读取 SQL 语句，并能把结果表“卸载”到文件（它也是具名管道）中。几乎任何 RDBMS 都有这样一个基本的命令行访问工具。查询的结果表真的是“流”入管道，由 `DB:for-each` 当作列值的流来处理。这与 JDBC 2.0 有几分相似。

#link("https://okmij.org/ftp/Scheme/vdbaccess.scm") 是验证代码。它利用了一个事实：每个 RDBMS 都有一个特殊的数据库，用来描述自己的表。可惜，每个 RDBMS 给这个数据库取的名字都不一样，在 Informix 中叫作 `sysmaster`。如果把 `vdbaccess.scm` 用于其他 RDBMS，就需要作一些简单的调整。验证代码对 `sysmaster` 数据库执行若干查询，预期分别返回几行、一行或根本不返回行。如果得到某个结果的办法不止一种，就都试一遍并加以比较。验证代码还试着对不存在的表和列执行查询，以及执行（语法上）完全错误的查询。

更多的细节和参考资料见 #link("https://okmij.org/ftp/Scheme/index.html#databases")（已收入本文集的《Scheme 杂集》）。该网页指向一份完整的、能工作的代码，可以实际看到它运行。

我用过这个系统的环境有：Sun/Solaris 上的 Illustra 和 Informix，HP-UX 和 Linux 上的 Informix IDS。在后一种情形中，Informix 数据库服务器在另一台计算机（HP-UX 机器）上运行；而且，Informix 的 SQL 工具 `dbaccess` 没有 Linux 版本。但这不成问题：不去打开“文件”

```
| dbaccess DBname - > /tmp/error-log
```

而只需打开“文件”

```
| rsh another-computer "dbaccess DBname - > /tmp/error-log"
```

把

```
UNLOAD to '/tmp/sql-from' SELECT ...
```

写进去，再打开另一个“文件”

```
rsh another-computer "cat /tmp/sql-from" |
```

从中读取。`/tmp/sql-from` 当然是具名管道。为了增强安全性和身份认证，可以使用 ssh。

这个系统已经用了将近一年，管理着全球气象观测报告、预报和警报的数据库。性能看来相当令人满意：例如，在 HP J210（HP-PA，120 MHz）上，解码 661 份 METAR 报告用了 31 秒。这个时间包括读取报告、解码、写日志等，还包括 661 次查询机场呼号的数据库查询。解码器用 Gambit Scheme 写成，并且是解释执行的。这说明，数据库访问的开销#emph[远]小于每次查询 50 毫秒。
