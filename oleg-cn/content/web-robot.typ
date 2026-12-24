#import "../common.typ": *

= Tcl、Perl 与 Scheme：网络机器人与去除 HTML 标签 <oleg-web-robot>

#note[原文：#link("https://okmij.org/ftp/Scheme/web-robot.txt")[Tcl, Scheme, Web, robot] 与 #link("https://okmij.org/ftp/Scheme/dehtmlize.txt")[HTTP fetching]，分别于 1999 年 12 月 26 日和 2001 年 2 月 27 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/web.html#web-agent")[get-url and web agents]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）。]

== Tcl 与 Scheme 的网络机器人

USENIX ;login: 杂志 1999 年 12 月号的“The Tclsh spot”栏目，介绍了一个取得某只股票最近成交价的简单的网络机器人。机器人发出 HTTP 请求，从充斥着广告和其他多余 HTML 的答复网页中提取两小块信息。这段优雅的 Tcl 代码引在下面的清单 1 中。我不禁好奇，用 Scheme 怎样解决这个问题。清单 2 给出了结果。Scheme 适合做什么、不适合做什么，为什么 Scheme 没有得到它应有的流行，这些问题正在讨论之中，而这个比较看来与此有关。

比较清单 1 与清单 2 时，必须记住两者在自带文档和错误处理方面的差别。Tcl 代码基本上两样都没有。以“`robot.tcl sunw xxx`”调用它时，它写出：

```
SUNW last traded at 74 9/16
xxx last traded at 74 9/16
```

这给人以#emph[错误的]印象，以为 xxx 是有效的股票代码。设想这是一个交易代理：它也许会告诉你，它给你买了一家其实并不存在的公司的股票……我实在不忍心让 Scheme 代码也这样掩盖错误、公然撒谎，哪怕只是为了举例说明。

Scheme 代码不需要任何 HTTP 软件包。事实上，函数 `get-url` 就明明白白地写在清单 2 中。这段代码紧凑而有力，既能处理直接连接，也能处理经由 HTTP 代理的连接。函数可以独立使用，从网络服务器取得网页或文件。说到代码的紧凑，把 `...tcl8.0/http2.0/http.tcl` 的 466 行与清单 2 的 `get-url` 比较一下，很有启发。诚然，`get-url` 没有那么通用，但两者通用性的差距#emph[显然]没有行数之比所暗示的那么大。

清单 1 与清单 2 还有其他重要的差别。Tcl 代码先把整个网页载入一个字符串，然后对它应用正则表达式。Scheme 代码没有这样做。清单 2 在服务器的答复到来时逐个字符地处理它，而且只处理一遍。这遵循了一种函数式的、引用透明的输入处理风格（输入端口是唯一有状态的参数，并以线性逻辑的方式使用）。再者，Scheme 代码没有使用正则表达式，简单的解析原语就绰绰有余了。

清单 2 还演示了 `and-let*` 形式（已收入本文集的《LAND\*：带局部绑定的 AND》），用它来执行一连串的步骤，其中每一步都可能失败。如果某一步不成功，就应当放弃其余的计算。`and-let*` 形式干净利落地表达了这种有守卫的计算，而#emph[不必]求助于 `call/cc`、异常之类昂贵的手段。

我在防火墙内外都运行过清单 2 的 Scheme 代码，看来工作得很好。这段代码与“Sherlock”有几分相似；令人沮丧的是，Apple 把 Sherlock 吹捧为自 Finder 以来最好的东西。Sherlock 对网页所用的模式匹配，与清单 2 一样简陋。

看来有不少人头脑中预先定义了下面这样一组关联，其人数之多令人不安：

```scheme
'((CGI Perl ASP JSP) (ASP VB) (DHTML JavaScript VB) (Tk Tcl)
  (Expect Tcl) (Hot "J.*" "V.*" "X.*" ".*X$"))
```

正如本文力图指出的，现实#emph[远]比这大得多，而且可以说也更好。

附：同一期 ;login: 上还有一段发人深省的代码。第 57 页给出一个 C 程序，是一位#emph[聪明]人写的，它用 `memcpy` 把#emph[一个]字节存入内存〈深深地、深深地叹气〉。

又附：清单 2 中提到的 `string-split` 有渺茫的机会成为 SRFI-13 的一部分，如果它得到足够的票数的话。迄今为止它只有一票。顺便说一句，SRFI-13 还在讨论之中，Olin 肯定会感激大家的评论、投票和建议。它们可以起作用：套用黑格尔（？）的话说，什么样的人配用什么样的编程语言。

清单 1：

```tcl
package require http

foreach symbol $argv {
set url "http://www.newsalert.com/free/stocknews?Symbol=$symbol"

set id [::http::geturl $url]
set data [::http::data $id]
regexp {arts\?Symbol=(.*?)">(.*?)<} $data match symbol price

puts "$symbol last traded at $price"
}
```

引自 Clif Flynt, "The tclsh spot", ";login:", vol. 24, N6, pp. 68-73。所有评论都宜直接寄给该文的作者或 ;login: 的编辑。所引代码只是 ;login: 文章的很小一部分，引在这里是为了比较、批评和讨论，希望这符合合理使用。

清单 2：

```scheme
#! /usr/local/bin/gsi -f
(define docstrings '(
""
"    这是一个 Scheme 机器人，用来取得一只或几只股票"
" 当前的交易价格。这些股票的代码应当作为"
" 本脚本的命令行参数给出。"
" 如果你的浏览器需要配置代理，运行本脚本之前"
" 就需要把环境变量 http_proxy 设为 proxyhost 或 proxyhost:proxyport。"
" proxyport 默认为 80。"
""
" 例子："
"  fetch-quote.scm sunw APPL"
""
"$Id: fetch-quote.scm,v 1.1 1999/12/26 21:46:14 oleg Exp oleg $"
""))

(include "myenv.scm")
;(include "and-let.scm") ; SRFI-2
(define service-url "http://www.newsalert.com/free/stocknews?Symbol=")

; 给定 URL，用 GET 方法取得它。返回可从中读取答复的端口。
; 如果设置了环境变量 http_proxy，就使用该代理

(define (get-url url)
  (define (do-fetch schema dummy host resource)
    (let* ((proxy (OS:getenv "http_proxy"))
           (target-host (or proxy host))
           (http-port (##open-input-output-file
                       (string-append "tcp://" target-host
                         (if (string-index target-host #\:) "" ":80")))))
      (for-each (lambda (str) (display str http-port))
       `("GET "
         ,@(if proxy (list url) (list "/" resource))
         " HTTP/1.0\r\n"
         "Host: " ,host "\r\n"
         "User-agent: Scheming-puppy/1.1\r\n"
         "\r\n"         ; 空行结束请求
         ))
      (flush-output http-port)
      http-port))

  (apply do-fetch (string-split url '(#\/) 4)))


; 根函数……

(let ((args (argv)))
  (cond
   ((or (null? args) (null? (cdr args)))  ; 完全没有给出参数
    (for-each (lambda (docstring) (cerr docstring nl)) docstrings)
    (exit 4))
   (else
    (for-each
     (lambda (ticker-symbol)
       (or (and-let* (
          (reply-port (get-url (string-append service-url ticker-symbol)))
          ;((port-copy reply-port (current-output-port)))
          ((find-string-from-port? "arts?Symbol=" reply-port))
          (found-ticker-symbol
            (next-token '() '(#\" *eof*) "" reply-port))
          ((eq? #\" (read-char reply-port)))
          ((eq? #\> (read-char reply-port)))
          (price
            (next-token '(#\space) '(#\< *eof*) "" reply-port))
          )
         (cout found-ticker-symbol " last traded at " price nl)
         #t)            ; and-let* 结束
         (cout "Failed to fetch a stock quote for " ticker-symbol nl)))
     (cdr args)))))
```

`and-let*` 就是 SRFI-2。其他输入解析原语的解释见 #link("https://okmij.org/ftp/Scheme/parsing.html")（已收入本文集的《理清输入流》）。唯一扯得远的扩展，是对“`tcp://`”文件名的处理。其实，Scheme 系统把这样的字符串当作普通的文件名，魔法来自 open(2) 的一个“扩展”版本：#link("https://okmij.org/ftp/syscall-interpose.html")。可以赋予任何语言系统或应用程序这种扩展的文件打开能力，不需要重新编译（在某些情形下也不需要重新链接，这要感谢 `LD_PRELOAD`）。

== Perl 与 Scheme：去除 HTML 标签

下面就解析输入这个问题，对 Scheme 和 Perl 作一个快速的比较：以简单粗糙的方式去除 HTML 标签和注释。

问题是这样的：

#quote(block: true)[
我有下面这个简短的 Perl 脚本：

```perl
#!/usr/bin/perl -w

use LWP::UserAgent;
use HTTP::Request;
use strict;
sub get_url {
    my $url = shift or die "Need URL!";
    my $ua  = new LWP::UserAgent;
    my $req = new HTTP::Request 'GET', $url;
    $ua->timeout(30);
    my $src = $ua->request($req);
    return $src->content unless (!$src->is_success);
    return 0;
}

sub dehtmlize {
    my $src = shift or die "Need HTML!";
    $src =~ s/<.*?>//g;
    $src =~ s|<!--\s+.*?\s+-->||g;
    print $src . "\n";
}

dehtmlize(get_url('http://www.scheme.org'));
```

给它一个 URL，这个脚本就去除其中的 HTML（不完美，但够用了）。我的问题是，用任何 Scheme 环境（只要能免费得到），怎样写出等价的程序？
]

下面的代码就能满足你的愿望。与 Perl 代码相比，Scheme 代码有一个显著的优点：能够“随到随处理”地去除输入流中的 HTML。你所引的 Perl 代码把要处理的文档全文载入内存（字符串 `$src->content`）。任何 Perl 代码都必须这样做，因为不能对端口应用正则表达式替换：输入端口一般不允许任意数量的“回溯”。Scheme 代码则使用严格顺序的输入端口；它需要的内存，只与最长的词法单元一样大，远小于整个文档。Perl 代码要对整个输入作四遍处理（一遍把它全部读入内存；两遍执行 `dehtmlize` 中指定的正则表达式替换；还有一遍写出结果）。Scheme 代码只用一遍就完成了所有的工作。它的长度与 Perl 代码不相上下，而且还明明白白地写出了 `get-url` 方法。代码在 Gambit 3.0 下测试过。

```scheme
; port 可能含有 HTML 文本
; 这个函数去除 < 与 > 之间的一切
; （以及尖括号本身）。
; 代码也去除注释 <!-- ... -->（其中可以
; 含有嵌套的标签）。
; 这是把 HTML 转换成纯文本的初步近似。
; 更高级的例子，可使用 SSAX 解析器，它真正地解析
; 流：SSAX.scm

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


(include "myenv.scm")

; 给定 URL，用 GET 方法取得它。返回可从中读取答复的端口。
; 如果设置了环境变量 http_proxy，就使用该代理

; Gambit 3.0
(define (get-url url)
  (define (do-fetch schema dummy host resource)
    (let* ((proxy (OS:getenv "http_proxy"))
           (target-host (or proxy host))
           (http-port (##open-input-output-file
                       (string-append "tcp://" target-host
                         (if (string-index target-host #\:) "" ":80")))))
      (for-each (lambda (str) (display str http-port))
       `("GET "
         ,@(if proxy (list url) (list "/" resource))
         " HTTP/1.0\r\n"
         "Host: " ,host "\r\n"
         "User-agent: Scheming-puppy/1.1\r\n"
         "\r\n"         ; 空行结束请求
         ))
      (flush-output http-port)
      (cerr "\nrequest sent...\n")
      (let ((ret-code (begin (read http-port) (read http-port))))
        (case ret-code
          ((200)                ; 现在跳过头部
           (let loop ()         ; read-text-line 把 CR、LF 和 CRLF
                                ; 都作为行终止符处理
             (let ((header (read-text-line http-port)))
               (cerr "Header: " header nl)
               (cond
                ((eof-object? header)
                 (error "unexpected EOF while reading the headers"))
                ((equal? "" header) ; 读入头部之后的空行
                 http-port)
                (else (loop))))))
          (else (error "Bad return code: " ret-code))))
      ))

  (apply do-fetch (string-split url '(#\/) 4)))

(dehtmlize (get-url "http://www.schemers.org/"))
```

输入解析原语的解释，见 #link("https://okmij.org/ftp/Scheme/parsing.html")（已收入本文集的《理清输入流》）。`find-string-from-port?` 也是 SLIB 的一部分。唯一扯得远的扩展，仍是前一节所说的对“`tcp://`”文件名的处理。
