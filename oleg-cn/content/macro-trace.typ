#import "../common.typ": *

= 查看宏展开的结果 <oleg-macro-trace>

#note[原文：#link("https://okmij.org/ftp/Scheme/macro-trace.txt")[Re: See results of macro expansion]，2004 年 11 月 2 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#macro-trace")[portable, R5RS syntax-rule tracer]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

Hans Oesterholt-Dijkema 写道：

#quote(block: true)[有没有办法看到 Scheme 表达式宏展开的结果？]

Petite Chez Scheme 有过程 `expand`，SCM 有过程 `macroexpand`，Scheme48 有#emph[命令] `expand`，Bigloo 有编译标志 `-syntax`，能产生宏展开后的文件。还可以用 Al Petrofsky 的 alexpander 来展开某个形式。

下面给出一个可移植的 R5RS `syntax-rules` 跟踪器。它并不完美，但往往很有用。

```scheme
(define-syntax mtrace
  (syntax-rules ()
    ((mtrace x)
     (begin
      (display "Trace: ") (write 'x) (newline)
      x))))
```

就这么多。假设你的宏是

```scheme
(define-syntax test
  (syntax-rules ()
    ((test name a1 ...)
     (define (name a1 ...) (apply * (list a1 ...))))))
```

把它改写成

```scheme
(define-syntax test
  (syntax-rules ()
    ((test name a1 ...)
     (mtrace
      (define (name a1 ...) (apply * (list a1 ...)))))))
```

也就是说，只要把感兴趣的那个子句的模板用 `mtrace` 包起来就行了：

```scheme
> (test h a b c)
Trace: (define (h a b c) (apply * (list a b c)))
> (h 1 2 3)
6
```

下面是一个更有意思的例子，跟踪一个递归宏，即原封不动取自 R5RS 的 `letrec`。为避免名字冲突，我们把它改名为 `rletrec`：

```scheme
(define-syntax rletrec1
  (syntax-rules ()
    ((_ ((var1 init1) ...) body ...)
     (rletrec "generate temp names"
       (var1 ...)
       ()
       ((var1 init1) ...)
       body ...))
    ((_ "generate temp names"
       ()
       (temp1 ...)
       ((var1 init1) ...)
       body ...)
     (let ((var1 #f) ...)
       (let ((temp1 init1) ...)
         (set! var1 temp1)
         ...
         body ...)))
    ((_ "generate temp names"
       (x y ...)
       (temp ...)
       ((var1 init1) ...)
       body ...)
     (rletrec "generate temp names"
       (y ...)
       (newtemp temp ...)
       ((var1 init1) ...)
       body ...))))
```

实际上，我们把顶层的宏 `rletrec` 改名为 `rletrec1`，再加上下面这个简单的宏：

```scheme
(define-syntax rletrec
  (syntax-rules ()
    ((rletrec . args)
     (mtrace (rletrec1 . args)))))
```

于是，下面的代码

```scheme
(rletrec ((a 1) (b (lambda () a))
          (c (lambda (f) (if f (c #f) (b)))))
   (c #t))
```

产生的输出是：

```
Trace: (rletrec1 ((a 1) (b (lambda () a)) (c (lambda (f) (if f (c #f)
(b))))) (c #t))
Trace: (rletrec1 "generate temp names" (a b c) () ((a 1) (b (lambda ()
a)) (c (lambda (f) (if f (c #f) (b))))) (c #t))
Trace: (rletrec1 "generate temp names" (b c) (newtemp) ((a 1) (b
(lambda () a)) (c (lambda (f) (if f (c #f) (b))))) (c #t))
Trace: (rletrec1 "generate temp names" (c) (newtemp newtemp) ((a 1) (b
(lambda () a)) (c (lambda (f) (if f (c #f) (b))))) (c #t))
Trace: (rletrec1 "generate temp names" () (newtemp newtemp newtemp)
((a 1) (b (lambda () a)) (c (lambda (f) (if f (c #f) (b))))) (c #t))
1
```

可以看出一个明显的缺点：打印出来的标识符没有颜色。可惜，这个问题无法以可移植的方式解决。
