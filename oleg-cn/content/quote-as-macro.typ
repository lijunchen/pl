#import "../common.typ": *

= 把 quote 定义成宏 <oleg-quote-as-macro>

#note[原文：#link("https://okmij.org/ftp/Scheme/quote-as-macro.txt")[Quote as a macro]，2001 年 5 月 9 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#quote")[quote -- as a macro]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

Rob Warnock 写道：

#quote(block: true)[去掉空白和注释之后，我通常认为有九种“原语语法”……加引号的字面量……]

本文说明，`quote` 并不是原语构造。如果某个 Scheme 实现碰巧没有它，很容易自己定义一个 ;)

说正经的，这个例子给了 Scheme 实现者一种选择：可以把 `quote` 排除在 Scheme 系统（即虚拟机）的核心之外。

```scheme
(define-macro
  my-quote
  (lambda (body)
    (let ((s-list (string->symbol "list"))
          (s-cons (string->symbol "cons"))
          (s-vector (string->symbol "vector"))
          (s-my-quote (string->symbol "my-quote"))
          (s-string->symbol (string->symbol "string->symbol"))
          )
    (cond
     ((null? body) (list s-list))       ; 展开成：(list)
     ((list? body) (cons s-list         ; 展开成：(list (my-quote el1) ...)
                         (map (lambda (el) (list s-my-quote el))
                              body)))
     ((pair? body) (list s-cons
                         (list s-my-quote (car body))
                         (list s-my-quote (cdr body))))
     ((vector? body) (cons s-vector   ; 展开成：(vector (my-quote el1) ...)
                           (map (lambda (el) (list s-my-quote el))
                                (vector->list body))))
     ((symbol? body) (list s-string->symbol (symbol->string body)))
     (else body)))))

; 下列语句都打印出预期的结果：

(display (append (my-quote (1 2 3)) (my-quote ()) (my-quote (4))))
(newline)

(write (my-quote "string"))
(newline)

(write (my-quote (1 . 2)))
(newline)

(write (my-quote (1 2 a 4 . 5)))
(newline)

(write (my-quote #(1 #\2 xyz)))
(newline)

(write (vector-length (my-quote #(1 2 3))))
(newline)

; my-quote 里面的 quote 失去了意义，理应如此
(write (my-quote (1 #(1 2) '4 xyz #t)))
(newline)

(write (symbol? (my-quote abcdef)))
(newline)
```

在 Gambit-C 3.0、Bigloo 2.4b、Gauche 0.6.3 和 SCM 5d6 上测试过。在 SCM 上，应当先装入我的前置文件 `myenv-scm.scm`。

宏真是强大得要命。
