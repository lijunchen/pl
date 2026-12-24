#import "../common.typ": *

= Scheme 中的单子式 I/O <oleg-monadic-io>

#note[原文：#link("https://okmij.org/ftp/Scheme/monadic-io.txt")[Monadic scheme of I/O]，1998 年 3 月 29 日发布在新闻组 comp.lang.scheme、comp.lang.lisp 和 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#monadic-io")[Monads, Scheme, and IO]（已收入本文集的《Scheme 小小奇趣》）。]

Haskell 最淋漓尽致地展现了单子在 I/O、调用 C 函数以及其他#emph[交互]中的魅力。不过，其他语言也并非不能分享这些财富。只要采用适当的#emph[风格]，就能很好地模拟单子式 I/O，本文试以 Scheme 为例加以说明。所以，Scheme 既允许无拘无束的、带副作用的交互，也允许“纯”的、单子式的 I/O，其中所有影响外部世界的效应都只由一个特定的执行者来完成。

我从 Philip Wadler 的精彩论文“How to Declare an Imperative”（ACM Computing Surveys, 1997, v. 29, N3, pp. 240-263）中借用一个例子。先看两个故意写错的例子：

```scheme
(let ((x (display "ha")))
  (cout "We said " x "-" x "\n"))
```

正如 Wadler 所说，笑话落到了我们自己头上。运行这段代码，就明白他的意思了：只打印了一个“ha”，那是绑定变量 `x` 时的副作用。这显然不是#emph[正确的]时机。顺便说一句，Wadler 论文中原来的“错误”例子是用 SML 写的，用来说明 SML 的 I/O 引用不透明。在这方面，Scheme 可以一样“透明”。

```scheme
(let ((x (lambda () (display "ha"))))
  (cout "We said " (x) "-" (x) "\n"))
```

现在打印了两个“ha”，但时机还是不对：`hahaWe said #<void>-#<void>`。动作，即打印，发生在对 `cout` 的参数求值的时候，而不是真正“使用”参数值的时候。好在很容易改正：

```scheme
(let ((x (lambda () (display "ha"))))
  (cout "We said " x "-" x "\n"))
```

求值这个表达式，打印出来的正是我们想要的：

```
"We said ha-ha"
```

正如 Wadler 所解释的，`x` 是对交互的抽象#footnote[译注　在 Scheme 中，抽象就是 lambda 表达式，所以作者说这是巧妙的双关。]（用 Scheme 表达出来，这是个巧妙的双关）。所以，`x` 本身不是动作，而只是对动作的“许诺”。只有“应用”单子时，才兑现这个动作，那时世界才会改变。而在那一刻之前，许诺可以当作“纯”值来用：传来传去，从函数中返回，绑定到符号，等等。等到 `cout` 要求兑现收集来的许诺时，“推迟”的动作才按正确的次序执行。

下面是 `cout` 的定义，它就是那个特定的执行者和“收债人”：

```scheme
(define (cout . args)
  (for-each (lambda (x)
              (if (procedure? x) (x) (display x)))
            args))
```

这种单子式 I/O 不只是一种把戏：我经常使用它，例如用 Scheme 编写 CGI 脚本时。CGI 脚本的输出要遵循特殊的约定（即以 HTTP 头部开始）。有了单子，就很容易把“产生输出”与“安排输出”分开。恕我冒昧，下面是我的一些 CGI 代码中的几个片段：

```scheme
; 给定字符串 str，作出一个许诺：以符合 XML 要求的方式
; 写出这个字符串，也就是注意给 #\< 等需要“转义”的
; 字符加上转义
(define (promise-nice-xml-string str)
  (lambda ()
    (do ((i 0 (++ i))) ((>= i (string-length str)))
      (let ((c (string-ref str i)))
        (case c
          ((#\<) (display "&lt;"))
          ((#\>) (display "&gt;"))
          ((#\&) (display "&amp;"))
          ((#\') (display "&apos;"))
          ((#\") (display "&quot;"))
          (else (write-char c)))))))

; 给定 TypesOfThings 表的一行，
; 导出一个 Channel “类型”
    (define (export-a-type type_id mime_type descr)
      (cout "<Channel>\n<Abstract>" (promise-nice-xml-string descr)
             "\n</Abstract>\n<Title VALUE='" type_id "'/>\n"
             (lambda () (export-category-instances type_id mime_type))
             "</Channel>\n"))
```

以及

```scheme
(cout "Content-type: text/html\n\n" "[snipped]"
        "<P><SELECT NAME=type_id><OPTION VALUE=\"\">Select Category"
       (lambda ()
         (query->OPTIONS
            check-them: (cgi#type_id :as-list)
           "SELECT type_id, descr FROM TypesOfThings;"
           ))
       "</SELECT>\n<P><BR>\n"
       "<P>You need to enter a description for the created channel\n"
       "[more snipped]")
```

在下面的例子中，作出了许多许诺，并从一个函数传到另一个函数……

```scheme
; 创建一个 Channel 激活记录，即由多个部分组成的消息；
; 参数是各部分的许诺，即输出消息特定部分的 thunk
(define (pack-car part-promise . other-promises)
  (let ((boundary "boundary-MCCM yradnuob"))
    (cout "Content-Type: text/x-car\n\n"
          "Content-Type: multipart/mixed; boundary=\""
          boundary "\"\n")
    (for-each
      (lambda (part-writer)
        (cout nl "--" boundary nl part-writer))
      (cons part-promise other-promises))
    (cout nl "--" boundary "--" nl)))
   .....
  (pack-car (make-send-file-promise "sub.html" write-html-bookmark)
        (make-send-file-promise "things.mbl"
          (lambda ()
            (cout (list sub-id (list "products"  (cons "DiscreteThings"
cids))))))
        (lambda ()
          (cout "Content-type: text/x-mc-activate; sub-id=\"" sub-id
            "\"\n\n")))
```

不用说，`write-html-bookmark` 也是一个许诺。

我想说的是，单子式编程和面向对象一样，与其说是语言问题，不如说是风格问题。
