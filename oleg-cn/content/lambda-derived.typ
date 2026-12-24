#import "../common.typ": *

= 作为库语法的 lambda <oleg-lambda-derived>

#note[原文：#link("https://okmij.org/ftp/Scheme/lambda-derived.txt")[lambda as a \_library\_ syntax]，2003 年 12 月 28 日发布在新闻组 comp.lang.scheme 上，后来增补了 Joe Marshall 和 Matthias Radestock 的评论。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#lambda-derived")[lambda as a library syntax]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

R5RS 区分原语表达式类型和派生表达式类型，见第 4 节和第 7.3 节。`let`、`cond` 之类的派生形式可以定义成宏，所以归为“库语法”。原语形式的核心，是最根本的绑定形式，我们信仰的象征，也就是 `lambda`。

可是它真的那么根本吗？能不能用别的东西来实现 `lambda`？本文说明这是可以的，因而我们能够重载顶层的 `lambda`，用来跟踪，或者用来恶作剧。R5RS 宏系统又一次超出了我们的预期。

本文落在 R5RS 的灰色地带。R5RS 并不承诺我们的 `lambda` 重载在每个 Scheme 系统上都管用；另一方面，R5RS 也没有宣布我们的方法是错误的。套用 Niels Bohr 的说法，重载 `lambda` 的技巧可以称为“非平凡的”。照现在的样子，这个技巧在 Scheme48 和 Bigloo 2.4b 上管用。稍作修改，下面的例子也能在 Petite Chez Scheme 上运行（之所以要改，是因为 (Petite) Chez Scheme 没有实现 R5RS 的一项要求）［见文末的评论］。

［在 USENET 的讨论串中，Joe Marshall 指出，这个技巧在 PLT Scheme 上也管用。而 MIT Scheme 在这一点上的表现与 Chez Scheme 一样。］

能够重载顶层的 `lambda`，恶作剧的潜力就大大增强。例如，关于肮脏宏的论文常常受到这样的批评：“DEFILE 宏必须套在受害者的代码外面，否则就不起作用……把顶层的 LAMBDA 形式重新定义成给函数体套上 DEFILE，可能超出了 R5RS 宏的能力范围。”不管是好是坏，它并没有超出。

适逢节日，下面给出重载顶层 `lambda` 的一个无害的应用。我们重载 `lambda`，以便跟踪所有显式的和隐式的 lambda 应用。隐式的应用由各种 `let` 形式产生。

我们的技巧短得出奇：

```scheme
(define-syntax make-lambda
  (syntax-rules ()
    ((make-lambda bindings body ...)
      (let-syntax () (define (proc . bindings) body ...)
        proc))))

(define-syntax lambda
  (syntax-rules ()
    ((lambda bindings body1 body2 ...)
     (make-lambda bindings
       (display "Entering lambda: ") (display 'bindings)
       (display " of values ") (display (list . bindings))
       (display "Happy Holidays!") (newline)
       (begin body1 body2 ...)))))
```

现在可以定义各种 `let` 形式了，它们会使用上面定义的 `lambda`：

```scheme
(define-syntax let              ; let，直接取自 R5RS
  (syntax-rules ()
    ((let ((name val) ...) body1 body2 ...)
     ((lambda (name ...) body1 body2 ...) val ...))
    ((let tag ((name val) ...) body1 body2 ...)
     ((letrec ((tag
                (lambda (name ...) body1 body2 ...))) tag) val ...))))

(define-syntax let*             ; let*，直接取自 R5RS
  (syntax-rules ()
    ((let* () body1 body2 ...)
     (let () body1 body2 ...))
    ((let* ((name1 val1) (name2 val2) ...) body1 body2 ...)
     (let ((name1 val1)) (let* ((name2 val2) ...) body1 body2 ...)))))

; letrec 的较短的实现，见
; "Re: Widespread bug (arguably) in letrec when an initializer returns twice"
; comp.lang.scheme, 2001-05-21 10:30:34 PST and 2001-05-21 14:56:49 PST
;http://google.com/groups?selm=7eb8ac3e.0105210930.21542605%40posting.google.com
;http://google.com/groups?selm=87ae468j7x.fsf%40app.dial.idiom.com

(define-syntax letrec
  (syntax-rules ()
    ((letrec ((var init) ...) . body)
     (let ((var 'undefined) ...)
       (let* ((temp (list init ...))
              (temp (begin (set! var (car temp)) (cdr temp)))
               ...)
         . body)))))
```

现在可以运行例子了。在顶层运行！

```scheme
(let ((p (lambda (x y z) (list x y z))))
  (display (p 1 2 3)))
(newline)

(display
  (let loop ((n 5))
    (if (zero? n) 1 (* n (loop (- n 1))))))
(newline)

(letrec
  ((if-even? (lambda (n) (or (zero? n) (if-odd? (- n 1)))))
   (if-odd?  (lambda (no) (and (> no 0) (if-even? (- no 1))))))
  (display (if-even? 10)))
(newline)
```

其中第二个例子打印出：

```
Entering lambda: (loop) of values (undefined)Happy Holidays!
Entering lambda: (temp) of values ((#<procedure:8190c7c.1>))Happy Holidays!
Entering lambda: (temp) of values (())Happy Holidays!
Entering lambda: () of values ()Happy Holidays!
Entering lambda: (n) of values (5)Happy Holidays!
Entering lambda: (n) of values (4)Happy Holidays!
Entering lambda: (n) of values (3)Happy Holidays!
Entering lambda: (n) of values (2)Happy Holidays!
Entering lambda: (n) of values (1)Happy Holidays!
Entering lambda: (n) of values (0)Happy Holidays!
120
```

所以，`lambda` 只不过是一种库语法……

要让这些例子在 Petite Chez Scheme 上运行，就得放弃对 `let` 的跟踪，把 `(let-syntax () ...)` 换成 `(let () ...)`，于是 `make-lambda` 变成下面这样：

```scheme
(define-syntax make-lambda
  (syntax-rules ()
    ((make-lambda bindings body ...)
      (let () (define (proc . bindings) body ...)
        proc))))
```

之所以需要这样改，是因为 Petite Chez Scheme 不完全符合 R5RS。给定表达式

```scheme
(foo (let-syntax () (define a 1) a))
```

Petite 说

```
Error: invalid context for definition (define (a) 1).
```

这违反了 R5RS 第 5.2.2 节：

#quote(block: true)[
5.2.2　内部定义

定义可以出现在 `<body>` 的开头（即 `lambda`、`let`、`let*`、`letrec`、`let-syntax` 或 `letrec-syntax` 表达式的体，或者适当形式的定义的体）。
]

因此，可以提出下面这个 R5RS 符合性测试：

```scheme
(let ((foo (lambda (x) x)))
  (list
    (foo ((lambda () (define a 1) a)))
    (foo (let ()  (define a 1) a))
    (foo (let* ()  (define a 1) a))
    (foo (letrec ()  (define a 1) a))
    (foo (letrec ()  (define (b) (define a 1) a) (b)))
    (foo (let-syntax () (define a 1) a))
    (foo (letrec-syntax () (define a 1) a))
))
```

根据 R5RS，这个测试必须能够无错误地求值，结果为 `'(1 1 1 1 1 1 1)`。在 Scheme48、Bigloo 2.4b、Gambit-C 3.0（装入 `syntax-case.scm`）和 SCM 上都是这样，但在 Petite Chez Scheme 上失败了。

2003 年 12 月 29 日，Matthias Radestock 在 comp.lang.scheme 上跟帖指出：

#quote(block: true)[Petite Chez Scheme 使用的 psyntax #emph[有意]把 `let-syntax` 和 `letrec-syntax` 处理成拼接构造，psyntax 的介绍中指出了这一点。据 Kent Dybvig 说，1998 年时实现者们普遍认为这样做才对，不过它当然违反了 R5RS 的字面规定。要得到不拼接的行为，就得像你的修正那样，把构造包在 `(let () ...)` 里。据我所知，你的代码是第一个例子，表明这一改动会造成表达力的损失。]
