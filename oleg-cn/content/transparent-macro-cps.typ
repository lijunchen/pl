#import "../common.typ": *

= 透明的宏 CPS 编程 <oleg-transparent-macro-cps>

#note[原文：#link("https://okmij.org/ftp/Scheme/syntax-rule-CPS-lambda.txt")[Transparent macro-CPS programming]，2001 年 11 月 30 日发布在新闻组 comp.lang.scheme 上。此后作者有过修订：2001 年 12 月 13 日美化了 `??!apply`；2002 年 4 月 7 日把 `??!apply` 的实现分离到 `macro-lambda.scm`；2003 年 3 月 30 日提及完整的源代码 `syntax-rule-CPS-lambda.scm`。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[Systematic Macro programming]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

编写 R5RS 宏是一门艺术。能不能让它更像一门手艺？能不能针对合适的问题域，先写出普通的 Scheme 代码，再（最好是机械地）把它变换成 R5RS 宏？

这正是下面这篇文章的目标：

Erik Hilsdale 和 Daniel P. Friedman. #link("http://www.ccs.neu.edu/home/matthias/Scheme2000/hilsdale.ps")[Writing macros in continuation-passing style] \
Scheme and Functional Programming 2000，2000 年 9 月。

正如报告人（Erik Hilsdale）在结论中所说，这个目标仍然难以企及。把 CPS 代码变换成 R5RS 宏既复杂又晦涩，因为最显而易见的变换行不通：

#quote(block: true)[要把这些过程变换成宏，自然的办法是假定存在两个宏，它们的行为分别像 lambda 和 apply。这个语法层面的 lambda，或者（既然它只用来创建 continuation）叫它 `syn-cont`，可以接受一个形式参数和一个表达式体，并冻结表达式体的展开，直到用 `apply-syn-cont` 把这个 `syn-cont` 应用到某个表达式为止。

……

可惜，由于卫生性，这行不通。考虑用 `let-syntax` 定义的宏：

```scheme
(syntax-rules ()
 ((f Formal ...) Body))
```

R5RS 宏系统保证引入的 `Formal` 标识符不会被 `Body` 捕获，要得到通用的 `syn-cont` 宏，也就没有希望了。不过，即便它行得通，实参的代换也会天真地沿用 R5RS 宏系统标准的宏模板代换机制。这个机制并不知道我们想要的作用域；它把体中形式参数的所有出现都代换成值，哪怕某个出现本应被另一个 `syn-cont` 遮蔽。不幸的是，情况比这更糟：如果允许的话，它竟会把内层 `syn-cont` 的形式参数本身也代换成值：

```scheme
(apply-syn-cont
 (syn-cont (X)
  (context
    (syn-cont (X)
       (context X))))
        (V W))
```

会展开为

```scheme
(context
  (syn-cont ((V W))
      (context (V W))))
```

所以看来，我们写不出一个宏来表达这些语法层面的 continuation。]

本文要说明，语法层面的“lambda”和“apply”仍然是可能的。借助它们，几乎可以机械地把普通的 Scheme 代码变换成 R5RS 宏。文中举了几个例子，其中一个就取自上面那篇论文。

从代码到宏的变换只适用于操纵表或向量的 Scheme 代码（因为这才是 R5RS 宏的本行）。有些数值代码也能处理，但太难看了，这里不予考虑。变换的第一阶段是 CPS，这种机械变换人们早已理解得很透彻。第二阶段则一定要有办法来表达并应用语法层面的 lambda 项。

最近在相关讨论串里介绍的 `global-sub` 宏在这里帮了大忙。首先为 lambda 形式定义一种表示，选的是最显而易见的一种：

```scheme
(??!lambda (bound-var) (body body ...))
```

这里 `body` 是一个表达式，`bound-var` 是一个变量，而 `??!lambda` 只是个符号。它不是宏，也不是特殊语法，只是一个（特意挑出来的）符号，没有绑定到任何东西。`body` 可以含有形式 `(??! bound-var)`。lambda 形式只是一个形式，由语法 `??!apply` 来解释。确切地说，

```scheme
(??!apply (??!lambda (bound-var) body) arg)
```

展开为 `body`，其中所有未受遮蔽的（自由的）`(??! bound-var)` 都替换为 `arg`。之所以要区分出自由出现，是因为一个 `??!lambda` 表达式的体又可能含有绑定同一个变量的 `(??!lambda (var) (body body ...))` 形式。

［`??!apply` 的实现见 #link("https://okmij.org/ftp/Scheme/macro-lambda.scm")[`macro-lambda.scm`]］

下面的例子演示了几个嵌套 lambda 形式的嵌套应用。

```scheme
(??!apply (??!lambda (x)
         (list (??!apply (??!lambda (x) (list '(??! x) 5 '(??! x))) (1 2))
                           '(??! x))) (3 4))
===expands-to===> (list (list '(1 2) 5 '(1 2)) '(3 4))
```

由于凡是要代换的变量，每一处出现都必须专门标记出来，前面引用的 Erik Hilsdale 论文中提到的危险，在我们这里并不存在。

演示从代码到宏的变换的第一个例子取自 Erik Hilsdale 的论文。任务是写一个宏，把表深度反转。作为参数的表可以含有任意嵌套的子表，所有子表也都要反转。论文给出了相应的 Scheme 代码，已经是 CPS 形式：

```scheme
(define (reverse*-cps x k)
  (cond
   ((not (pair? x)) (k x))
   ((pair? (car x))
    (reverse*-cps (cdr x)
      (lambda (new-tail)
        (reverse*-cps (car x)
          (lambda (new-head)
            (anoc-cps new-tail new-head k))))))
   (else
    (reverse*-cps (cdr x)
      (lambda (new-tail)
        (anoc-cps new-tail (car x) k))))))

(define (anoc-cps la x k)
  (k (append la (list x))))
```

现在应用我们的方法，把代码转换成宏：

```scheme
(define-syntax sreverse*
  (syntax-rules ()
    ((_ () k) (??!apply k ()))
    ((_ ((hdhd . hdtl) . tail) k)
     (sreverse* tail
       (??!lambda (new-tail)
         (sreverse* (hdhd . hdtl)
           (??!lambda (new-head)
             (sanon (??! new-tail) (??! new-head) k))))))
    ((_ (head . tail) k)
     (sreverse* tail
       (??!lambda (new-tail)
         (sanon (??! new-tail) head k))))))

(define-syntax sanon
  (syntax-rules ()
    ((_ (l ...) x k) (??!apply k (l ... x)))
    ((_ () x k) (??!apply k (x)))
))
```

如你所见，这很直截了当。

```scheme
(sreverse* (1 (2 3) (4 (5)) 6 7)
           (??!lambda (x) (begin (display '(??! x)) (newline))))

===prints===> (7 6 ((5) 4) (3 2) 1)
```

打印发生在运行时，深度反转却是在宏展开时完成的。你可以让 Bigloo 在宏展开阶段之后停下来。输出的代码会清楚地显示出那个已经反转的表，`display` 过程打印的就是它。

第二个例子是计算阶乘。谁也躲不开阶乘。我们用 Peano–Church 数来计算阶乘。也就是说，空表 `()` 表示数 0；含有一个空表的表表示数 1；依此类推。例如，表 `((( () )))` 代表数 3。这种表示让人想起 Peano 整数。换个角度看，形式 `((( ... () ...)))` 就是把函数 `list` 反复应用到空表上。

我们从实现 Peano–Church 数的算术运算开始。这些过程我们直接用 CPS 来写。当然也可以先写“直接风格”的 Scheme 代码，然后再做 CPS 变换。

```scheme
(define (plc-zero k) (k '()))
(define (plc-succ c k) (k (list c)))
(define (plc-pred c k) (k (car c)))

(define (plc-zero? c k-on-zero k-on-pos)
  (cond
   ((null? c) (k-on-zero c))
   (else (k-on-pos c))))

(define (plc-add c1 c2 k)
  (plc-zero? c1
    (lambda (c1) (k c2))  ; 若 c1 是零
    (lambda (c1)
      (plc-succ c2
        (lambda (c2+1)
          (plc-pred c1
             (lambda (c1-1)
               (plc-add c1-1 c2+1 k))))))))

(define (plc-mul c1 c2 k)
  (letrec ((loop
     (lambda (c1 accum k)
       (plc-zero? c1
         (lambda (c1) (k accum))
         (lambda (c1)
           (plc-pred c1
             (lambda (c1-1)
               (plc-add c2 accum
                  (lambda (new-accum)
                    (loop c1-1 new-accum k))))))))))
    (plc-zero
     (lambda (accum) (loop c1 accum k)))))

(define (plc-display c)
  (display "The result is: ")
  (display c)
  (newline) (display "In other words: ")
  (let loop ((c c) (n 0))
    (if (null? c) (display n) (loop (car c) (+ 1 n))))
  (newline))

(define (plc-fact c k)
  (plc-zero? c
    (lambda (c) (plc-succ c k))
    (lambda (c)
      (plc-pred c
        (lambda (c-1)
          (plc-fact c-1
            (lambda (c-1-fact)
              (plc-mul c c-1-fact k))))))))

(plc-fact '((((( () ))))) plc-display)
===prints===>
```

```
The result is: ((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((()))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
In other words: 120
```

现在把上面的 Scheme 代码转换成 R5RS 宏。

```scheme
(define-syntax ?plc-zero
  (syntax-rules ()
    ((_ k) (??!apply k ()))))

(define-syntax ?plc-succ
  (syntax-rules ()
    ((_ c k) (??!apply k (c)))))

(define-syntax ?plc-pred
  (syntax-rules ()
    ((_ (c) k) (??!apply k c))))

(define-syntax ?plc-zero?
  (syntax-rules ()
    ((_ () k-on-zero k-on-pos)
     (??!apply k-on-zero ()))
    ((_ c k-on-zero k-on-pos)
     (??!apply k-on-pos c))
    ))

(define-syntax ?plc-add
  (syntax-rules ()
    ((_ c1 c2 k)
     (?plc-zero? c1
         (??!lambda (vc1) (??!apply k c2))
         (??!lambda (vc1)
           (?plc-succ c2
             (??!lambda (c2+1)
               (?plc-pred (??! vc1)
                 (??!lambda (c1-1)
                   (?plc-add (??! c1-1) (??! c2+1) k))))))))))

; 测试用例
(?plc-add (( () )) ((( () )))
           (??!lambda (c) (plc-display '(??! c))))

===prints===>
The result is: (((((())))))
In other words: 5
```

```scheme
(define-syntax ?plc-mul
  (syntax-rules ()
    ((_ c1 c2 _k)
     (letrec-syntax
         ((?loop
           (syntax-rules ()
             ((_ c accum k)
              (?plc-zero? c
                 (??!lambda (vc1) (??!apply k accum))
                 (??!lambda (vc1)
                   (?plc-pred (??! vc1)
                      (??!lambda (c1-1)
                         (?plc-add c2 accum
                            (??!lambda (new-accum)
                               (?loop (??! c1-1) (??! new-accum) k)))))))))))
       (?plc-zero
        (??!lambda (accum) (?loop c1 (??! accum) _k)))))))

; 测试用例
(?plc-mul (( () )) ((( () )))
           (??!lambda (c) (plc-display '(??! c))))

===prints===>
The result is: ((((((()))))))
In other words: 6
```

```scheme
(define-syntax ?plc-fact
  (syntax-rules ()
    ((_ co k)
     (?plc-zero? co
       (??!lambda (c) (?plc-succ (??! c) k))
       (??!lambda (c)
          (?plc-pred (??! c)
             (??!lambda (c-1)
               (?plc-fact (??! c-1)
                  (??!lambda (c-1-fact)
                     (?plc-mul (??! c) (??! c-1-fact) k))))))))))


(?plc-fact ((( () )))
           (??!lambda (c) (plc-display '(??! c))))
===prints===>
The result is: ((((((()))))))
In other words: 6

(?plc-fact (((( () ))))
           (??!lambda (c) (plc-display '(??! c))))

===经过明显的延迟之后，打印出===>
The result is: ((((((((((((((((((((((((()))))))))))))))))))))))))
In other words: 24
```

这个变换异常直截了当。

本文完整的源代码见文件 #link("https://okmij.org/ftp/Scheme/syntax-rule-CPS-lambda.scm")[`syntax-rule-CPS-lambda.scm`]。
