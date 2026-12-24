#import "../common.typ": *

= 理清输入流 <oleg-scheme-parsing>

#note[原文：#link("https://okmij.org/ftp/Scheme/parsing.html")[Making sense of an input stream]，作者最后更新于 2006 年 4 月 1 日。]

解析输入流时，下面这几个简单的函数往往出人意料地就够用了。它们或者跳过字符，或者按包含语义或定界符语义构造并返回词法单元。预期哪些字符、包含哪些字符、在哪些字符处断开，这些字符表每次调用都可以不同。有了这一点，这些函数连上下文有关的语言也能轻松解析。

`EOF` 一般不受待见，碰上了就要报错。不过有时#emph[可以]预料到 EOF 这个“符号”：它可以出现在断开字符表里，写成符号 `*eof*`。

要解析的输入流以 `PORT` 给出，通常是最后一个（可选的）参数。省略时默认为当前输入端口。

=== 导入

这个包依赖一个函数 #strong[parser-error]，必须由包的使用者定义。该函数的签名如下：

```
         parser-error PORT MESSAGE SPECIALISING-MSG*
```

这个包里的许多过程调用 `parser-error` 来报告解析错误。第一个参数是端口，通常指向出错的字符或其附近。大多数 Scheme 系统都允许用户向 PORT 查询当前位置。MESSAGE 是对错误的描述。其余参数提供问题的更多细节。

- 在顺序输入流中查找串
- 输入解析原语 \
  `assert-curr-char`、`skip-until`、`skip-while`、`peek-next-char`
- 流的词法分析器 \
  `next-token`、`next-token-of`、`read-text-line`、`read-string`
- 示例代码
  - 统计文件中某个模式出现的次数
  - 简陋而实用的 HTML 到文本的转换器
  - 怎样把整个文件或端口读进一个串
  - 嵌套串的穷尽解析
  - 从带注释的文件中读数
  - 读取逗号分隔值（CSV）
- #link("https://okmij.org/ftp/Scheme/web.html#parsing.query-string")[CGI:url-unquote]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）：供 CGI 脚本解析 `QUERY_STRING` 的实用工具
- #link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[解析 XML/HTML 文档的函数式框架]（已收入本文集的《XML 与 Scheme》）

== 在顺序输入流中查找串

`find-string-from-port? STR IN-PORT [MAX-NO-CHARS]`

- 在输入端口 `IN-PORT` 的前 `MAX-NO-CHARS` 个字符里查找串 `STR`
- `MAX-NO-CHARS` 可以省略，这时查找范围只受输入流末尾的限制
- 找到了串，函数就返回它从端口读了多少个字符，端口则停在紧接着（也就是 `STR` 之后）的第一个字符上
- 找不到 `STR`，函数返回 `#f`

注意，函数#strong[#emph[严格]]按顺序读端口，不做任何缓冲。因此，端口即使开在管道或其他通信信道上，也可以用这个函数。

=== 平台

这个包在 Gambit-C 3.0、SCM 5d2、Bigloo 2.2b 和 MIT Scheme 7.5.2 上测试过。函数 `find-string-from-port?` 是 SLIB 的一部分，因此 SLIB 支持的所有平台上都有它。

=== 版本

当前版本为 1.3，1996 年 1 月 18 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/look-for-str.scm")[look-for-str.scm]（5K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vinput-parse.scm")[vinput-parse.scm]（18K） \
验证代码。

== 输入解析原语

`assert-curr-char CHAR-LIST STRING [PORT]` \
从 `PORT` 读一个字符，在期待的字符表 `CHAR-LIST` 里查找它。读到的字符在期待之列，就返回它；否则过程以 `STRING` 为说明写一条难看的消息，然后退出。

`skip-until CHAR-LIST [PORT]` \
从 `PORT` 读入并跳过字符，直到遇上某个断开字符为止，返回这个断开字符。断开字符由 `CHAR-LIST` 给出。这个表可以包含 `EOF`，写成符号 `*eof*`。

`skip-until NUMBER [PORT]` \
从 `PORT` 跳过指定个数（`NUMBER`）的字符，返回 `#f`。

`skip-while CHAR-LIST [PORT]` \
把 `PORT` 推进到第一个#emph[不]属于 `CHAR-LIST` 的字符，或者推进到 EOF，看哪个先到。返回这个字符或 EOF 对象。这个字符留在流上。

`peek-next-char [PORT]` \
前进到 `PORT` 的下一个字符，并窥看它。解析 LR(1) 类的语言（向前多读一个字符）时，这个函数很有用。

=== 平台

这个包在 Gambit-C 3.0、SCM 5d2、Bigloo 2.2b 和 MIT Scheme 7.5.2 上测试过。

=== 版本

当前版本为 3.1，2001 年 3 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/input-parse.scm")[input-parse.scm]（14K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vinput-parse.scm")[vinput-parse.scm]（18K） \
详尽的验证代码。

== 流的词法分析器

下面的词法分析器对词法单元既支持定界语义，也支持包含语义。

`next-token PREFIX-CHAR-LIST BREAK-CHAR-LIST [COMMENT-STRING] [PORT]`

跳过任意多个前缀字符（`PREFIX-CHAR-LIST` 的成员；可以没有），然后读入一串字符，直到断开字符（`BREAK-CHAR-LIST` 中的某一个）为止，不含断开字符。返回这样读到的字符组成的串。断开字符留在输入流上。

断开字符表可以包含 `EOF`，写成符号 `*eof*`。否则遇到 `EOF` 就是致命错误，生成的错误消息里含有指定的 `COMMENT-STRING`（如果给了的话）。

正在读的词法单元最终有多长，我们无法事先知道，于是先猜一个长度，预先分配一个串，必要时按份额增长。份额总是缓冲区上一次扩展之前的长度。这相当于斐波那契式的扩展，已经证明是最优的。

内部过程 `input-parse:init-buffer` 决定初始缓冲区的分配策略。默认策略是重用一个静态分配的缓冲区。对于没有抢占式线程、也没有共享子串的 Scheme 系统，实践证明这个策略是最优的。

同一过程的另一个实现是 `next-token-list-based`，它把词法单元的字符累积在表里，而不是放进可扩展的串缓冲区。实际上，表版本和上面的串缓冲区版本跑得一样快，但表版本多分配 50% 的内存，垃圾回收的次数也要多一半（Gambit-C 3.0）。

```scheme
         ; 例子：CGI:url-unquote 中的一段
         (let ((read-primitive-token
                (lambda ()
                  (if (eof-object? (peek-char)) ""
                    (next-token '() '(#\= #\+ #\& #\% *eof*)
                           "URL-unquoting"))))) )
           ...)

         ; 解析逗号分隔的表
         (let loop ()
           (cons (next-token '(#\space) '(#\, *eof*) "" port)
            (if (eof-object? (read-char port)) '() (loop))))
```

`next-token-of INC-CHARSET [PORT]`

从 `PORT` 读入属于字符表 `INC-CHARSET` 的字符，遇到第一个不属于这个集合的字符就停下。这个字符留在流上。读到的所有字符以串的形式返回。

`next-token-of PRED [PORT]`

从 `PORT` 读入使 `PRED`（单参数的过程）返回非 `#f` 的字符，遇到第一个使 `PRED` 返回 `#f` 的字符就停下。那个字符留在流上。在出现 `#f` 之前对 `PRED` 求值的所有结果，以串的形式返回。

`PRED` 是一个过程，接受一个参数（字符或 `EOF` 对象），返回一个字符或 `#f`。返回的字符不必与 `PRED` 的输入参数相同。例如，

```scheme
         (next-token-of
          (lambda (c)
            (cond
              ((eof-object? c) #f)
              ((char-alphabetic? c) (char-downcase c))
              (else #f))))
```

会尝试从当前输入端口读一个由字母组成的词法单元，并以小写形式返回。

`read-text-line [PORT]`

是 `next-token` 的一个具体应用。它从 `PORT` 读一行文本，以串的形式返回。一行是以 `CR`、`CRLF` 或 `LF`（甚至文件末尾）结束的一串字符（可以为空）。 \
结束字符（或 `CRLF` 组合）从输入流上移除，也不属于返回的串。 \
读到任何字符之前就遇上 `EOF`，返回值是 EOF。 \
这个函数从前叫 `read-line`。许多 Scheme 实现定义了一个相似而不尽相同的函数，为免冲突，改了名字。

`read-string N [PORT]`

从 `PORT` 读 `N` 个字符，以串的形式返回。读满 `N` 个字符之前就遇上 `EOF`，返回的串会短一些。 \
`N` 不是正数时，返回空串。

=== 平台

这个包在 Gambit-C 3.0、SCM 5d2、Bigloo 2.2b 和 MIT Scheme 7.5.2 上测试过。

=== 版本

当前版本为 3.3，2001 年 7 月 11 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/input-parse.scm")[input-parse.scm]（14K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vinput-parse.scm")[vinput-parse.scm]（18K） \
详尽的验证代码。

== 示例代码

=== 统计文件中某个模式出现的次数

统计串模式 `pat` 在文件 `filename` 中出现的次数：

```scheme
         (define (count-occurrences pat filename)
           (call-with-input-file filename
             (lambda (port)
               (let loop ((count 0))
                (if (find-string-from-port? pat port)
                    (loop (+ 1 count))
                    count)))))
```

或者更简洁些：

```scheme
         (define (count-occurrences-do pat filename)
           (call-with-input-file filename
             (lambda (port)
               (do ((count 0 (+ 1 count)))
                   ((not (find-string-from-port? pat port)) count)))))
```

如果文件 `/tmp/a.t` 的内容是

```
         ab abra   abracadabra
                abracadabra
         abracaDabracadabra abracadabraabracadabra
```

那么

```scheme
         (count-occurrences "abracadabra" "/tmp/a.t")
         (count-occurrences-do "abracadabra" "/tmp/a.t")
```

都返回 5。 \
用不着按行读。事实上，不管输入文件有多大，内存里都不必存放超过 `(string-length pat)` 个字符。

=== 简陋而实用的 HTML 到文本的转换器

`dehtmlize port` \
给定一个（可能）含有 HTML 或 XML 文本的输入端口，这个函数把去掉“标签”的文本复制到 `current-output-port`。确切地说，函数不复制 `<` 与 `>` 之间的任何内容，也不复制这两个尖括号本身。注释 `<!-- ... -->` 也一并略去。注意，注释里可以含有嵌套的标签。

```scheme
         (define (dehtmlize port)
           (let loop ()
             (let ((token (next-token '() '(#\< *eof*) "opening tag" port)))
               (display token)
               (and (eq? #\< (read-char port))
               (or (and (eq? #\! (peek-char port))  ; 检查是否可能是注释
                    (eq? #\- (peek-next-char port))
                    (eq? #\- (peek-next-char port))
                    (find-string-from-port? "-->" port)
                    (loop))
                   (and
                (find-string-from-port? ">" port)
                (loop)))))))
```

==== 参考文献

#link("https://okmij.org/ftp/Scheme/dehtmlize.txt")[A quick comparison of Scheme and Perl regarding parsing of input]（已收入本文集的《Tcl、Perl 与 Scheme：网络机器人与去除 HTML 标签》）（纯文本文件） \
文章本身。原以“HTTP fetching”为题，于 2001 年 2 月 28 日 03:07:49 +0100 贴在新闻组 `comp.lang.scheme` 上。

=== 怎样把整个文件或端口读进一个串

任务是写一个函数 `read-all`，它接受一个输入端口，从端口读字符一直读到文件末尾，返回由读到的全部字符组成的串。端口可以开在文件、终端或通信信道上。

#strong[最直截了当的解法：构造字符表]

最直截了当（甚至可以说天真）的实现，是把读到的字符按逆序累积到一个表里，到最后再把表反转，转换成串：

```scheme
         (define (read-all port)
           (let loop ((accum '()))
             (let ((c (read-char port)))
               (if (eof-object? c)
                   (apply string (reverse accum))
                   (loop (cons c accum))))))
```

这种方法笨拙而缓慢：从端口读到的所有字符，反转表时要再扫描一遍，构造串时还要再扫描一遍。何况把函数（这里是 `string`）应用于很长的参数表，效率很低。有些 Scheme 系统甚至限制传给函数的参数个数。

#strong[按块读端口]

不一个字符一个字符地读端口，而是按块读。我们把块放进一个表，最后反转这个表，再把各元素连接起来。

```scheme
         (define (read-all port)
           (let ((quantum 8192))
             (let loop ((chunks-rev '()))
               (let ((chunk (read-string quantum port)))
                 (if (or (eof-object? chunk) (zero? (string-length chunk)))
                     (string-concatenate-reverse chunks-rev)
                     (loop (cons chunk chunks-rev)))))))
```

其中 `read-string` 是许多系统上都实现了的“标准”函数之一，也是上面那个解析库的一部分。函数 `string-concatenate-reverse` 见 SRFI-13。为完整起见，这里给出该函数的代码：

```scheme
         ; 详见 SRFI-13
         (define (string-concatenate-reverse string-list)
           (let* ((final-size
                  ; 求 string-list 中各串长度之和
                   (let loop ((size 0) (lst string-list))
                     (if (pair? lst)
                         (loop (+ size (string-length (car lst))) (cdr lst))
                         size)))
                  (final-str (make-string final-size))
                  (dest-i (- final-size 1)))
             (let outer ((lst string-list))
               (if (pair? lst)
                   (let ((str (car lst)))
                     (do ((i (- (string-length str) 1) (- i 1)))
                         ((negative? i) (outer (cdr lst)))
                       (string-set! final-str dest-i (string-ref str i))
                       (set! dest-i (- dest-i 1))))
                   final-str))))
```

#strong[用 `next-token`]

```scheme
         (define (read-all port)
           (next-token '() '(*eof*) "reading string" port))
```

与上面按块读的过程相比，这一版 `read-all` 的实耗时间快 4 倍，CPU 时间快 3 倍，分配的内存只有三分之一。基准测试用 Gambit-C 3.0 解释器运行，机器是 Pentium III Xeon 500 MHz，主存 128 MB，操作系统为 FreeBSD 4.0-RELEASE。

#strong[已知端口的大小或其上界时]

如果输入端口开在文件上，而我们恰好知道文件的大小，或者知道文件大小的一个上界，那么只需调用一次 read-string：

```scheme
         (define (read-all port)
           (read-string (get-upper-bound-size-estimate) port))
```

这个过程不产生垃圾，速度是前一个（用 next-token 的那个）的两倍。

#strong[用 `port-copy`]

最后，如果有函数 `port-copy` 可用，也可以用它：

```scheme
         (define (read-all port)
           (call-with-output-string
             (lambda (o-port)
               (port-copy port o-port))))
```

这一版比上面基于 `read-string` 的实现慢 20% 左右，但不需要对端口的大小作任何估计。

==== 参考文献

文章 Re: Nicest and most efficient way to (read-all port)=>string，于 2001 年 11 月 2 日星期五 11:31:14 -0800 贴在新闻组 `comp.lang.scheme` 上。

函数 `port-copy`：#link("https://okmij.org/ftp/Scheme/OS-interf.html#enhanced-port-io")[端口与增强的 I/O]（已收入本文集的《文件、目录、网络及其他 OS/POSIX 接口》）

函数 `next-token` 和 `read-string`：前文“流的词法分析器”一节

=== 嵌套串的穷尽解析

这个问题是 2002 年 6 月在 comp.lang.scheme 上提出的，要求提取由圆括号定界的#emph[所有]子串。通常只要求解析器找出最长或最短的匹配。由圆括号定界的串里可以含有由圆括号定界的子串，嵌套深度任意。例如，给定输入串

```
         aa(AA(BB)CC)aaaa((DD)EE)aaa(FF(GG))aaa(HH)aaa
```

应当得出串的表 `(AA(BB)CC) (BB) (DD) ((DD)EE) (FF(GG)) (GG) (HH)`。

下面给出一个解法，在 Gambit-C 3.0、Bigloo 2.4b 和 SCM 5d6 上测试过。假定已经装入了 myenv-bigloo.scm 或类似的平台专用前奏，以及 input-parse.scm。

`parse-nested-strs port accum`

这个函数完成解析任务。它从 `port` 读输入串，把找到的带括号的串组成的表加到 `accum` 上。`accum` 是迄今见到的以括号定界的串的表，起初应为空表。

```scheme
         (define (parse-nested-strs port accum)
           (if (eof-object? (skip-until '(#\( *eof*) port))
               accum ; 读完了，再没遇到左括号
               ; 我们已经看到并读入了左括号
               (let ((accum
                      (read-accum-within-paren port '("(") accum)))
                 (parse-nested-strs port accum))))
```

`read-accum-within-paren port fragments accum`

函数 `read-accum-within-paren` 是个辅助函数，在看到左括号时调用。它读 `port`，直到对应的右括号为止，返回更新后的 `accum`。如果有嵌套的以括号定界的串，它们也会加进 `accum`。返回的 accum 的顶上是最长的以括号定界的串。参数 `fragments` 是已经看到的文本片段的表，按逆序排列。

```scheme
         (define (read-accum-within-paren port fragments accum)
           (let* ((token (next-token '() '(#\( #\) ) "reading body" port))
                  (delim (read-char port)) ; 词法单元之后看到的字符
                  (fragments (cons token fragments)) ; 更新片段表
                  )
             (case delim
               ((#\) ) ; 看到了配对的右括号；
                       ; 返回得到的结果
                (cons (apply string-append (reverse (cons ")" fragments))) accum)
                )
               (else   ; 看到了左括号：递归
                (let ((accum (read-accum-within-paren port '("(") accum)))
                  (read-accum-within-paren port
                                           (cons (car accum) fragments)
                                           accum))))))
```

作为测试，下面的代码

```scheme
         (write (call-with-input-string
           "aa(AA(B(X())(Y)B)CC)aaaa((DD)EE)aaa(FF(GG))aaa(HH)aaa"
           (lambda (port)
             (parse-nested-strs port '()))))
```

打印出预期的结果：

```scheme
         ("(HH)" "(FF(GG))" "(GG)" "((DD)EE)" "(DD)" "(AA(B(X())(Y)B)CC)"
          "(B(X())(Y)B)" "(Y)" "(X())" "()")
```

==== 参考文献

文章 Re: Parsing of nested strings, help needed，于 2002 年 7 月 1 日 19:17:48 -0700 贴在新闻组 `comp.lang.scheme` 上。

函数 `next-token` 和 `read-string`：前文“流的词法分析器”一节

=== 从带注释的文件中读数

这个问题是 2003 年 8 月在 comp.lang.scheme 上提出的：从文件中读（浮点）数，以表的形式返回。文件里可以有注释，注释以位于行首的字符 `#\#` 标记，一直延续到行尾。这种结构的文件常用作数值计算代码的配置文件。给定内容如下的示例文件 `/tmp/a.txt`

```
         # comment
         # another line of comment
          1.23
          1.223e12  1.e0
               2.3e23
         # comment again
         2.344
         -1.223e23  2.2334
         +1.23e0
         #
         #
```

表达式 `(call-with-input-file "/tmp/a.txt" read-numbers)` 应当得出

```scheme
         (1.23 1.223e12 1.0 2.3e23 2.344 -1.223e23 2.2334 1.23)
```

下面给出函数 `read-numbers`。它是可移植的，应该能在任何 R5RS 系统上运行。代码对数和注释的分布不作任何假定。代码对输入#emph[恰好]扫描一遍，用不着先读成串再扫描一遍。

```scheme
         (define (read-numbers port)
           ; 我们位于行首。检查第一个字符是不是 #\#，
           ; 看它是否开始一条注释
           (define (state-1 port accum)
             (let ((c (peek-char port)))
               (if (eof-object? c) (finish accum)
                 (case c
                   ((#\#) ; 是注释——跳到行尾
                     (skip-until '(#\newline *eof*) port)
                     (state-1 port accum))               ; 递归
                   (else (state-2 port accum))))))       ; 大概是个数

           ; 我们确知不在注释中。读数。
           ; 记住是否到了行尾
           (define (state-2 port accum)
             (let ((c (skip-while '(#\space) port)))
               (if (or (eof-object? c) (char=? c #\newline))
                 (begin (read-char port) (state-1 port accum))
                 (let ((token
                         (next-token-of
                           (lambda (c)           ; 合法词法单元的识别器
                             (cond
                               ((eof-object? c) #f)
                               ((string-index "0123456789eE+-." c) c)
                               (else #f)))
                           port)))
                   (if (equal? token "")
                     (error "bad number")
                     (state-2 port (cons (string->number token) accum)))))))

           (define (finish accum) (reverse accum))

           ; 让球滚起来
           (state-1 port '()))
```

==== 参考文献

文章 Re: Reading a file in Scheme，于 2003 年 8 月 25 日星期一 12:10:50 -0700 贴在新闻组 `comp.lang.scheme` 上。

函数 `next-token-of`、`skip-until` 和 `skip-while`：前文“流的词法分析器”一节

=== 读取逗号分隔值（CSV）

问题是从逗号分隔值文件中读取数、串和词法单元。输入端口应当含有以逗号分隔的词法单元，其间夹杂任意多的空白。词法单元有：数（即能由 `number->string` 解析的任何东西）#footnote[译注　原文作 `number->string`，按文意应为 `string->number`。]、串，以及其他任何东西。输入文件里也可以有“缺失的”词法单元，即两个相继的逗号或末尾的逗号（其间可以有任意空白）。这种缺失的词法单元看作“符号”，其串表示为空串。输入流中的串词法单元应当是 R5RS 的串数据：串应当用双引号括起来，可以含有（转义的）反斜杠、转义的引号，以及 R5RS 或具体 Scheme 实现所允许的其他转义字符。

`read-csv nan-interp port -> list-of-values`

这里 `nan-interp` 或者是一个 `string-or-symbol -> val` 的过程，或者是一个以串或符号为键的关联表。函数返回读到的值组成的表：数值词法单元转换成数；串和其他任何东西都传给 `nan-interp` 函数，用它的结果作为返回表中的 `val`。如果 `nan-interp` 是关联表，就在这个表里查找。

例如，

```scheme
         (write
          (call-with-input-string
            "    1.223, \"str\" , \"complex \\\\ string, indeed\\\"\"   , 2.23 ,   nil"
            (lambda (port) (read-csv (lambda (x) x) port))))
         ;==> (1.223 "str" "complex \\ string, indeed\"" 2.23 nil)
```

```scheme
         (display
           (call-with-input-string
             "-1,+2,-15e-15,,  nan,   22.3334, 2.23 , ,   \"nil\","
             (lambda (port) (read-csv
                 `((,(string->symbol "") . 0.0) (nan . -999) ("nil" . -1.0)) port))))
         ;==> (-1 2 -1.5e-14 0.0 -999 22.3334 2.23 0.0 -1.0 0.0)
```

后一个例子展示了“跳过的”词法单元：两个相连的逗号和末尾的逗号。按照 `read-csv` 第一个参数那个关联表的规定，跳过的词法单元在结果表中表示为 0.0。

==== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/read-csv.scm")[read-csv.scm]（5K） \
实现和例子。 \
针对一个更简单问题的早期版本代码，以 Re: regexp, parsing 为题，于 2004 年 2 月 3 日星期二 16:40:14 -0800 贴在新闻组 `comp.lang.scheme` 上。
