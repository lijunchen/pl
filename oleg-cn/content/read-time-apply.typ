#import "../common.typ": *

= 读时应用，以及用它实现的 cond-expand <oleg-read-time-apply>

#note[原文：#link("https://okmij.org/ftp/Scheme/read-time-apply.txt")[Announce: Read-time \_apply\_ and its usual and unusual applications] 与 #link("https://okmij.org/ftp/Scheme/cond-expand.txt")[SRFI-0 and \#+/\#- "clones" as read-time applications]，分别于 1999 年 7 月 5 日和 7 月 16 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/#read-apply")[A read-time application: a value/code constructor]（已收入本文集的《Scheme 杂集》）。]

== 读时应用及其寻常与不寻常的用途

本新闻组先前讨论过的读时应用机制（reader-ctor，读取器构造子）已经实现，可以马上拿来试验。这种机制为 Scheme 值的外部表示提供了一种可扩展的、既新又旧的方式：读时#emph[应用]。先前的提案

#link("http://www.deja.com/[ST_rn=ps]/viewthread.xp?AN=465207316&search=thread&recnum=%3c7er28h$5i0$1@nnrp1.dejanews.com%3e%231/3")

讨论了动机、反对意见和有关的问题，也提到了读时求值（即 CL 的行话所说的 sharp-dot）与读时应用的区别。这个题目虽然惹来的争论多于热情，我还是把读取器构造子实现了出来。本文给出使用示例，讨论实现问题；还要指出，除了为结构（记录）提供可读的外部表示之外，读取器构造子另有用途。特别是，用读时应用可以轻而易举地实现 SRFI-0 的 `cond-expand` 构造（进而实现 SRFI-7，即“基于特性的程序配置语言”）。

提醒一下，Scheme 读取器在输入流中遇到下面的字符序列时，就发生读时应用：

```scheme
#,(tag arg1 ...)
```

其中 `tag` 必须是标识符（的外部表示），`arg1` 等是某些值的外部表示，这些值本身也可以是读时应用。最初的提案用 `#` 加反引号作为这种形式的记法。不出所料，这个字符组合遭到一致反对，所以本文改用 `#,` 来表示读时应用。

遇到 `#,` 外部形式时，`read` 过程应当找到与 `tag` 关联的读取器构造子，读入参数 `arg1` 等，再把构造子应用于这些参数。应用的结果就是与该 `#,` 外部形式对应的值。要定义符号标签与读取器构造子过程之间的关联，应当使用

```
过程： define-reader-ctor SYMBOL PROC
```

例子：

```scheme
        ; 为标准的 Scheme 数据类型和其他 _值_
        ; 提供另一种可读的表示
(define-reader-ctor 'list list)
(with-input-from-string "#,(list 1 2 #f \"4 5\")" read)
        ==> (1 2 #f "4 5")

(define-reader-ctor '+ +)
(with-input-from-string "#,(+ 1 2)" read) ==> 3
```

的确，（加上适当的“前缀”之后）可以把“`(+ 1 2)`”读成数 3，本论坛的一位参与者就曾希望如此。

```scheme
(with-input-from-string "#,(+ 1 (+ 2 3))" read) ==> 错误：不能把数 1 与
                表 '(+ 2 3) 相加
(with-input-from-string "#,(+ 1 #,(+ 2 3))" read) ==> 6

        ; 为结构（记录）提供可读的表示
(define-reader-ctor 'my-vector
  (lambda x (apply vector (cons 'my-vector-tag x))))
(with-input-from-string "#,(my-vector (my-vector 1 2))" read)
        ==> 一个向量，其第二个元素是由符号 my-vector、
        数 1 和数 2 组成的表
(with-input-from-string "#,(my-vector #,(my-vector 1 2))" read)
        ==> 一个向量，其第二个元素是由数 1 和数 2
        构造的 my-vector
(with-input-from-string "#,(my-vector #,(my-vector #,(+ 9 -4)))" read)
        ==> '#(my-vector-tag #(my-vector-tag 5))

        ; 为（SRFI-4 的）同质向量提供可读的解释。
        ; 顺便说一句，这正是读取器构造子提案
        ; 最初的动因
(define-reader-ctor 'f32 f32vector)
(with-input-from-string "#,(f32 1.0 2.0 3.0)" read)
        ==> 有三个元素的 f32 同质向量

;; 加载含有读时应用的文件：
  (define (temp-proc)
     (let ((v '#,(f32 1.0 2.0 3.0)))
       (f32vector-ref v 1)))
;; 定义了过程 temp-proc
        (pretty-print temp-proc)
        ==> (lambda () (let ((v '#f32(1. 2. 3.))) (f32vector-ref v 1)))
```

```scheme
(temp-proc) ==> 2.0


        ; 为其他“复杂”的数据类型（如 _端口_）
        ; 提供可读的解释
(define-reader-ctor 'file open-input-file)
(with-input-from-string "#,(file \"/tmp/a\")"
   (lambda () (read-char (read)))
        ==> 返回文件 "/tmp/a" 的第一个字符

        ; 在 #,(tag arg...) 形式中，标签本身也可以是
        ; 读时应用
(define-reader-ctor 'plus-or-list
  (let ((flag #t))
    (lambda () (begin0 (if flag '+ 'list) (set! flag (not flag))))))
读入 "#,(#,(plus-or-list) 1 2)" => 3，符合预期
读入 "#,(#,(plus-or-list) 1 2)" => (1 2)，符合预期
读入 "#,(#,(plus-or-list) 1 2)" => 3，符合预期
```

也就是说，“`#,(#,(plus-or-list) 1 2)`”#emph[有时]读作数 3，有时读作两个数组成的表。这就演示了怎样造出一个“摇摆不定的读取器”。

这些例子真的管用。读者可以运行验证代码 #link("https://okmij.org/ftp/Scheme/vread-apply.scm") 自己看看（详见代码开头的注释）。这份代码还检查 `#,` 形式中的语法错误和语义错误能否正确地检测和报告。

目前，读时应用是这样实现的：在运行时临时地、局部地“颠覆”Gambit 的读取器，介入它的一个函数。这种办法很容易推广到其他 Scheme 系统。目前这个实现的目标，是尽可能少干预读取器的代码，并且无论如何要避免重新构建整个 Gambit 系统。

Gambit 秉承真正的 Lisp 精神，把与输入解析有关的各种参数（例如具名字符 `#\tab` 等条目的列表）收集在一个专门的结构中，即读取表（readtable）。读取表的最后一个槽是字符处理器的表。读取器的流中遇到特定的字符（如 `#\#`、`#\(`、`#\\`）时，就调用相应的字符处理器。处理器处理该字符（可能还有后面的几个字符），返回相应的 Scheme 对象。我用一个修改过的版本替换了井号处理器，它检测并处理字符组合 `#,`。全部细节见 #link("https://okmij.org/ftp/Scheme/read-apply.scm")。

我还得决定，标签与读取器构造子过程的关联应存放在哪里。最合适的地方是读取表。在正规的实现中，读取表结构应当有专门的槽来存放读取器构造子的关联。可是，扩展读取表会改变它的大小，从而需要完全重新构建 Gambit 系统，这不可接受。所以，目前的实现把读取器构造子表藏在井号处理器内部，反正只有它才使用这张表。原来的井号处理器是普通过程，新的处理器则是闭包。显然，我们需要有办法把新的关联加入藏在闭包内部的读取器构造子表。Gambit 的读取器总是用两个参数来调用井号处理器。修改过的处理器还接受另外两个#emph[可选]参数，用来维护读取器构造子表。增加可选参数#emph[不]改变读取器与字符处理器之间原有的接口；可以把这种扩展看作某种“派生”或“继承”。

只有在第一次调用 `define-reader-ctor` 时，才会颠覆 Gambit 的读取器。仅仅加载或包含 `read-apply.scm`，本身并不改变 Gambit 读取器的任何数据或结构。因此，读取器构造子补丁是轻量的、临时的、透明的。顺便说一句，这也符合我的全面颠覆的志趣，比如颠覆 POSIX 系统调用。迄今为止，我已经能以可移植的方式介入 `open()`、`close()`、`stat()` 和 `lstat()`，不必修改内核、任何系统库或应用程序的源代码，也不需要 `LD_PRELOAD`。

前面提到，读时应用可以轻而易举地实现 SRFI-0 的 `cond-expand`，下一节就来说明。

== 用读时应用实现 SRFI-0 和类似 \#+、\#- 的构造

如前所许诺，本节说明 SRFI-0 引入的“基于特性的条件展开构造”可以#emph[很容易]地实现为读时应用。由此立即可知，SRFI-7，即“基于特性的程序配置语言”，也可以看作读时应用。本文讨论的 `cond-expand` 形式其实更通用一些，因为不再要求它是程序的顶层表达式。所以，这种形式可以用来模拟 Common Lisp 的“特性表达式”（读取器宏 `#+` 和 `#-`）。希望本文能说明，读时应用远不只是“记录”的可打印表示，而要通用得多。

实现 `cond-expand` 的读取器构造子代码相当短，似乎适合在本文中引用（见下文）。代码直接依据 SRFI-0 给出的文法，看上去与参考实现中 `cond-expand` 的语法规则很相似。我们假定，当前有效的“特性标识符”都在表 `ALL-FEATURES` 中。这个表应当由 Scheme 系统预先定义，或者在读入相关代码之前以别的方式定义好，例如可以使用各种开关、配置文件、.rc 文件或类似的初始化代码。但愿下面的读取器构造子和读时应用代码能够表明，实现 `cond-expand` 只需对读取器作微小而直截了当的改动，与 SRFI-0 的设想正相反。

例子：

打印 SRFI-0 例 1 中经过条件展开的代码

```scheme
#,(cond-expand
        ((and srfi-1 srfi-10) (write 1))
        ((or srfi-1 srfi-10) (write 2))
        (else))
```

```
定义了特性 (srfi-1) 时： (begin (write 2))
定义了特性 (srfi-10) 时： (begin (write 2))
定义了特性 (srfi-1 srfi-10) 时： (begin (write 1))
定义了特性 (srfi-2) 时： (begin)
```

对 SRFI-0 例 2 中的代码作条件展开

```scheme
#,(cond-expand
        (command-line
        (define (program-name) (car (argv)))))
        (pp program-name)
```

```
定义了特性 (command-line) 时： (lambda () (car (argv)))
定义了特性 (srfi-10 command-line) 时：(lambda () (car (argv)))
定义了特性 (srfi-10) 时： *** ERROR IN
        "read-apply.scm"@140.24 -- Unfulfilled cond-expand
```

模拟 CL 的 `#+` 和 `#-`：代码的条件展开类似于 CL 的“24.1.2.1.1 Examples of Feature Expressions”。

解释字符串：

```scheme
(cons #,(cond-expand (spice "Spice") ((not spice) "Lispm")) 'X)
```

```
定义了特性 (spice perq) 时： ("Spice" . X)
定义了特性 (lispm) 时： ("Lispm" . X)
定义了特性 (srfi-10) 时： ("Lispm" . X)
```

解释字符串：

```scheme
'#,(cond-expand ((or spice lispm) (let ((a 3) (b 3)) (foo a)))
        (else (let ((a 3)) (foo a))))
```

```
定义了特性 (spice perq) 时：(begin (let ((a 3) (b 3)) (foo a)))
定义了特性 (lispm) 时： (begin (let ((a 3) (b 3)) (foo a)))
定义了特性 (srfi-10) 时： (begin (let ((a 3)) (foo a)))
```

解释字符串：

```scheme
(cons #,(cond-expand (lispm "Spice") (spice "foo")
        ((not (or lispm spice)) 7)) 'x)
```

```
定义了特性 (spice perq) 时： ("foo" . x)
定义了特性 (lispm) 时： ("Spice" . x)
定义了特性 (srfi-10) 时： (7 . x)
```

以上例子都原样取自验证代码 `vcond-expand.scm` 的输出。给定一串 Scheme 代码，验证程序把它写入文件（可能包上 pretty-print 或类似的函数），再让 Gambit 在特定的特性环境中读入这个文件。

实现 `cond-expand` 的读取器构造子：

```scheme
(define-reader-ctor 'cond-expand
  (lambda clauses

    (define (feature-present? id)
      (memq id ALL-FEATURES))

                ; 解释 <feature requirement>
                ;    --> <feature identifier>
                ;      | (and <feature requirement>*)
                ;      | (or <feature requirement>*)
                ;      | (not <feature requirement>)
    (define (eval-feature-req? feature-req)

      (define (eval-and-clause? req-list)
        (or (null? req-list)
          (and (eval-feature-req? (car req-list))
            (eval-and-clause? (cdr req-list)))))

      (define (eval-or-clause? req-list)
        (and (not (null? req-list))
          (or (eval-feature-req? (car req-list))
            (eval-or-clause? (cdr req-list)))))

      (define (eval-not-clause? req)
        (not (eval-feature-req? req)))

      (cond
        ((not (pair? feature-req))
           (feature-present? feature-req))
        ((eq? 'and (car feature-req))
           (eval-and-clause? (cdr feature-req)))
        ((eq? 'or (car feature-req))
           (eval-or-clause? (cdr feature-req)))
        ((eq? 'not (car feature-req))
           (apply eval-not-clause? (cdr feature-req)))
        (else (error "Invalid <feature requirement>"))))

    (define (do-cond-expand clauses)
      (cond
        ((null? clauses)  (error "Unfulfilled cond-expand"))
        ((not (pair? (car clauses)))
             (error "Invalid <cond-expand clause>"))
        ((eq? 'else (caar clauses))
          (or (null? (cdr clauses))
            (error "else clause is not the final one"))
          (cons 'begin (cdar clauses)))
        ((eval-feature-req? (caar clauses))
          (cons 'begin (cdar clauses)))
        (else (do-cond-expand (cdr clauses)))))

    (do-cond-expand clauses)))
```

=== 参考资料

`cond-expand` 的实现（另见上文） \
#link("https://okmij.org/ftp/Scheme/cond-expand.scm")

验证代码 \
#link("https://okmij.org/ftp/Scheme/vcond-expand.scm")

读取器构造子、读时应用及其实现，前一节已详细讨论。

SRFI-0，“Feature-based conditional expansion construct” \
#link("http://srfi.schemers.org/srfi-0/srfi-0.html")
