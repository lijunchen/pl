#import "../common.typ": *

= 可移植的、区分大小写的符号，以及标识符的意义 <oleg-cool-symbols>

#note[原文：#link("https://okmij.org/ftp/Scheme/universally-CooL-symbols.html")[Portable case-sensitive symbols, and the meaning of identifiers]，作者最后更新于 2013 年 4 月 2 日。]

好几个实际项目都需要可移植的、区分大小写的符号。最自然的答案是一种保守的词法扩展：为区分大小写的符号定一种可移植的记法。这种记法完全保持 R5RS Scheme 的词法结构，可以在任何 R5RS 系统上使用。用这种记法表示的区分大小写的符号，由一个#emph[可移植的宏]转写成真正区分大小写的符号。我们考察两种实现：一种用低层宏，另一种用 syntax-rule，通用性稍差。在 comp.lang.scheme 新闻组上对这种记法及其转写的讨论，引出了出人意料的深刻见解：关于 Scheme 的可移植词法扩展，关于把代码当作数据，关于 syntax-rules 宏的能力，以及关于标识符的意义本身。

本页已由 Webhostinghub.com（#link("http://www.webhostinghub.com/")）的 Maria Ramos 译成#link("http://www.webhostinghub.com/support/es/misc/una-notacion-cool")[西班牙文]。

+ 引言
+ `'"CooL"` 记法及其转写
  + 规定
  + 用低层宏实现
  + 用 syntax-rule 宏实现
  + 例子
+ `'"CooL"` 记法的 syntax-rule 转写器
+ 区分大小写的符号的又一用例
+ 不寻常的情形与标识符的意义
+ 参考文献

== 引言

R5RS 说：“除了在字符常量和串常量中，字母的大写和小写形式从不区分。”然而，确有一些正当的应用能从区分大小写的符号中获益良多。其中之一是基于 S 表达式的 XML 形式 \[SXML\]。PLT 的 XML 库、SXML 以及其他所有类似的项目都把标签名映射为标识符。这种表示非常恰当，因为标签名通常不可变，却大量用于同一性比较。用 S 表达式描述半结构化数据时需要区分大小写的标识符，这一点 DSSSL 早已认识到了。

很多 Scheme 系统已经提供了区分大小写的读取器，通常要通过编译选项或编译指示来启用。网页 \[Scheme-case-sensitivity\] 详细讨论了各种 Scheme 系统的大小写敏感性。

== `'"CooL"` 记法及其转写

本节介绍的记法及其实现，首先在文章 \[CooL-symbols\] 中提出。

按照 R5RS，由 `string->symbols`#footnote[译注　原文如此，R5RS 中的过程名为 `string->symbol`。] 创建的符号，例如

```scheme
         (string->symbol "ASymbol")
```

保留其大小写；而 `read` 读入的或按字面写出的符号

```scheme
         (with-input-from-string "ASymbol" read)
         'ASymbol
```

在许多 Scheme 系统上可能被改变大小写。因此，下面的表达式

```scheme
         (eq? (string->symbol "ASymbol") 'ASymbol)
```

在许多 Scheme 系统上求值为 `#f`，例如 SCM（它把所有字面符号转成小写）和 Bigloo（它把它们转成大写）。

SSAX XML 解析器 \[SSAX\] 依靠 `string->symbol` 把标签名和属性名变成区分大小写的符号。然而，这个解析器的测试套件需要一种按字面写出这类区分大小写的符号的办法。测试用例嵌在 SSAX 代码中，总是包在特殊形式 `run-test` 里：

```scheme
         (run-test (test1) (test2) ...)
```

用户要运行自测试，就把这个形式定义为

```scheme
         (define-macro run-test (lambda body `(begin (display "\n-->Test\n") ,@body)))
```

否则就把 `run-test` 定义为

```scheme
         (define-macro run-test (lambda body '(begin #f)))
```

这实际上关掉了所有测试。这种凑巧的安排提示我们，`run-test` 能做的可以不止是展开成一个 `begin` 形式。`run-test` 形式可以带来真正可移植、真正简洁的区分大小写的符号。

=== 规定

我们引入记法 `'"ASymbol"`——一个加了引号的串——来表示#emph[区分]大小写的 `ASymbol`。这种记法只在 `run-test` 或类似形式的体内有效。

=== 用低层宏实现

这种记法的实现办法是：扫描 run-test 的体，把每一处 `(quote "str")` 换成 `(string->symbol "str")` 的结果。为使实现更通用，我们把扫描和替换的任务分出来，交给宏 `sensitize-case`。

```scheme
         (define-macro sensitize-case
           (lambda (body)
             (define (re-write body)
               (cond
                ((vector? body)
                 (list->vector (re-write (vector->list body))))
                ((not (pair? body)) body)
                ((and (eq? 'quote (car body)) (pair? (cdr body))
                      (string? (cadr body)))
                 (string->symbol (cadr body)))
                (else (cons (re-write (car body)) (re-write (cdr body))))))
             (re-write body)))

         (define-macro run-test
           (lambda body
             `(sensitize-case (begin ,@body))))
```

必须强调，`'"ASymbol"` 的行为真正和保留了大小写的 Scheme 符号一样：操作 `(string->symbol "ASymbol")` 是在#emph[宏展开]时而不是在运行时执行的。在原先出现 `'"ASymbol"` 的地方，求值器看不到任何引号或函数调用，看到的是一个货真价实的字面符号。因此，`'"ASymbol"` 可以用在 `case` 语句中只允许字面值的位置上。

=== 用 syntax-rule 宏实现

SSAX 从 5.0 版起，把 `run-test` 实现为一个可移植的、符合 R5RS 的 syntax-rule 宏。

=== 例子

下面的表达式

```scheme
         (run-test
          (and
           (symbol? ''"ASymbol")
           (symbol? (car '('"ASymbol")))
           (eq? (string->symbol "ASymbol") ''"ASymbol")
           (case (string->symbol "ASymbol")
             (('"ASymbol") #t) (else #f)))
         )
```

在 Gambit、SCM、MIT Scheme 和 Bigloo 上都返回 `#t`，也就是说，与 Scheme 系统是否区分大小写无关。请注意一个奇特的记法 `''"ASymbol"`：两个单引号后面跟着一个双引号。

SSAX.scm 的源代码 \[SSAX\] 给出了多得多的例子，例如

```scheme
         (run-test
           ; 定义
           ; test:: XML-string * doctype-defn * expected-SXML-term -> void
           ; 从略

           (test "<BR/>" dummy-doctype-fn '(('"BR")))

           (test "<!DOCTYPE T SYSTEM 'system1' ><!-- comment -->\n<T/>"
                 (lambda (elem-gi seed) (assert (equal? elem-gi ''"T"))
                         (values #f '() '() seed))
                 '(('"T")))
         )
```

== `'"CooL"` 记法的 syntax-rule 转写器

乍看起来，`''"ASymbol"` 记法的转写只能由低层宏完成。高层宏（又叫 R5RS 宏或 syntax-rules）表达不了这种变换。syntax-rules 有意禁止制造符号和标识符，否则就无法保证卫生性。

所以，意识到 syntax-rule 宏居然也能完成（通用性稍差的）转写任务，着实令人吃惊。Al Petrofsky 有一个了不起的洞见：不把加引号的串替换成符号，而是改写出现加引号的串的那些表达式，上一节的例子照样成立。Al Petrofsky 写道 \[Petrofsky\]：

#quote(block: true)[
你的实现虽然支持区分大小写的变量名，但看来你并不真正需要它们，你要的只是区分大小写的字面量。在 r5rs 中，出现字面量的表达式只有三种：quote、quasiquote 和 case。你需要的是让测试在这样一个语法环境里求值：其中这三种语法换成了能理解 `'"ASymbol"` 记法的修改版。卫生性施加的唯一约束是：你必须把将被重新绑定的关键字的名字传给宏（换句话说，run-test 实际上是一个绑定结构，所以被绑定的标识符必须在词法上对使用它们的表达式可见）。

下面是 run-test 的一个实现，它额外接受几个标识符作为参数，这些标识符将绑定到理解 `'"ASymbol"` 的 quote、quasiquote 和 case。调用方式如下：

```scheme
         (run-test '`case
           (and
            (symbol? ''"ASymbol")
            (symbol? (car '('"ASymbol")))
            (eq? (string->symbol "ASymbol") ''"ASymbol")
            (case (string->symbol "ASymbol")
              (('"ASymbol") #t) (else #f))))
         ;=> #t
```
]

`run-test` 的 syntax-rule 实现见 \[Petrofsky\]。`sensitize-case` 的做法和 Petrofsky 的做法有什么不同，看一看一个 `run-test` 示例表达式的展开结果就最清楚了。具体地说，我们考察字面表达式 `'('"a")` 的转写，它是一个字面的单元素表，含有一个区分大小写的符号。

在 Petrofsky 的实现中，

```scheme
         (run-test '`case
           '('"a"))
```

展开成一个#emph[表达式]

```scheme
         (cons (if (string? '"a")
                   (begin (string->symbol '"a"))
                   (begin (cons 'quote (cons '"a" '()))))
               '())
```

而

```scheme
         (sensitize-case
           '('"a"))
```

展开成一个#emph[字面量] `'(a)`。

== 区分大小写的符号的又一用例

Jens Axel Soegaard 指出了区分大小写的符号的又一个用例。他写道（见 \[case-command\]）：

#quote(block: true)[
我用了这个结构

```scheme
         (case command
           ((F !)  (draw distance))
           ((G)    (move distance))
           ((+)    (begin (right (* turns angle)) (set! turns 1)))
```

由于 case 用的是 `eqv?`，我发现 `command` 为符号 `F`（来自一个串）时，哪一个分支都不满足。case 子句里只能用数据，所以我没法把代码改成 `((string->symbol "F") !)` 来补救。
]

上面讨论的两种做法都能解决这个问题。我们确实可以在任何 R5RS Scheme 系统上对符号做区分大小写的 `case` 匹配，只需：（i）把区分大小写的符号写成 `'"SymBol"`（也就是一个单引号，后面跟着拼出该符号的串）；（ii）把这样的代码包在 `sensitize-case` 宏或 Al Petrofsky 的 `run-test` 宏里。

例如，下面的表达式

```scheme
         (sensitize-case
          (let ((command (string->symbol "Go")))
            (case command
              (('"Go" !) (display "Went!"))
              (('"Move") (display "Moved"))
              (else (display "stuck!")))))
```

无论用 Gambit（一个区分大小写的 Scheme 系统）求值，还是用不区分大小写的 SCM 和 MIT Scheme 求值，都打印 `Went!`。

== 不寻常的情形与标识符的意义

文章 \[S-exp-as-identifiers\] 展示了怎样用 syntax rules 真正地拼接“标识符”。

Ray Dillinger \[Dillinger\] 想知道能不能把“非经典”的符号（由 `symbol->string`#footnote[译注　原文如此；按文意，创建符号的应是 `string->symbol`。] 创建，可能含有空格和其他不好的字符）用作标识符。

`sensitize-case` 宏把加引号的串真正替换成对应的符号——即使在特殊形式的绑定位置上也是如此。因此，这个宏可以用来制造极其古怪的绑定。

```scheme
         (sensitize-case
          (define (foo)
            (let (('"1" 5) ('"" 7) ('"(" 25))
              (display (+ '"1" '"" '"1" '"(")))))
```

不管看上去如何，`foo` 是一个正确的过程。在 Gambit-C、Bigloo、SCM 和 MIT Scheme 上，对 `(foo)` 求值确实打印出数 #emph[42]。这个例子在 MIT Scheme 上看起来格外壮观，因为它能把闭包打印出来。输入上面的代码，求值 `(foo)` 确认代码能运行，然后让 MIT Scheme 显示 `foo` 的体，就会看到：

```scheme
         1 ]=> (pp foo)

         (named-lambda (foo)
           (let ((1 5) ( 7) (( 25))
             (display (+ 1  1 ())))
```

数、空串，甚至括号，都可以是合法的 Scheme #emph[标识符]！我最喜欢 `(let ((1 5)) (+ 1 ...))`。这把记法与指称的区别演示得多么漂亮！

== 参考文献

\[Lisovsky\] Kirill Lisovsky: Case sensitivity of Scheme systems. \
#link("http://pair.com/lisovsky/scheme/case-sensitivity.html")#footnote[译注　正文引用此文时用的标记是 \[Scheme-case-sensitivity\]，指的就是这一条。]

\[SXML\] SXML Specification. Section 6. Case-sensitivity of SXML names. \
#link("https://okmij.org/ftp/Scheme/SXML.html")（已收入本文集的《SXML 规范》）

\[SSAX\] Functional XML parsing framework: SAX/DOM and SXML parsers with support for XML Namespaces and validation. \
#link("https://okmij.org/ftp/Scheme/SSAX.scm") \
#link("http://ssax.sourceforge.net/")

\[CooL-symbols\] About ''"CooL": low-level macros considered useful \
comp.lang.scheme 新闻组上的一条消息，2001 年 3 月 29 日星期四 00:32:29 +0000（UTC）发布 \
Message-ID: #raw("<200103290030.QAA99292@adric.cs.nps.navy.mil>") \
#link("http://groups.google.com/groups?selm=200103290030.QAA99292%40adric.cs.nps.navy.mil")

\[Petrofsky\] Al Petrofsky: About '\`case \[was About ''"CooL"\] \
comp.lang.scheme 新闻组上的一条消息，2001 年 4 月 14 日 02:44:34 -0700 发布 \
Message-ID: #raw("<8766g7g6il.fsf@app.dial.idiom.com>") \
#link("http://groups.google.com/groups?selm=8766g7g6il.fsf%40app.dial.idiom.com")

\[case-command\] Portable case-sensitive and insensible identifiers \[Was: Symbols in DrScheme - bug?\] \
comp.lang.scheme 新闻组上的一条消息，2001 年 11 月 5 日星期一 15:03:54 -0800 发布 \
Message-ID: #raw("<7eb8ac3e.0111051503.d8cf750@posting.google.com>") \
#link("http://groups.google.com/groups?selm=7eb8ac3e.0111051503.d8cf750%40posting.google.com")

\[Dillinger\] Ray Dillinger: Re: Symbols \
comp.lang.scheme 新闻组上的一条消息，2002 年 1 月 4 日星期五 03:44:25 GMT 发布 \
Message-ID: #raw("<3C352512.E29484BA@sonic.net>") \
#link("http://groups.google.com/groups?selm=3C352512.E29484BA%40sonic.net")

\[S-exp-as-identifiers\] #link("https://okmij.org/ftp/Scheme/macros.html#macro-expand-time-env")[Macro-expand-time environments and S-expressions as identifiers]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
