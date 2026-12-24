#import "../common.typ": *

= 柯里化、反柯里化与 fold <oleg-curry-fold>

#note[原文：#link("https://okmij.org/ftp/Scheme/curry-fold.txt")[Re: Currying and Uncurrying in Scheme]，2000 年 9 月 2 日发布在新闻组 comp.lang.scheme 上，后来增补了例子。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#curry-fold")[Currying, Uncurrying, and the fold combinator]（已收入本文集的《Scheme 小小奇趣》）。]

在讨论 `curry`、`uncurry` 与 `fold` 的关系（见下文）之前，先来看看你报告的问题，看怎样修正它，又怎样形式地#emph[证明]这样修正确实管用。

Timo Lilja 写道：

#quote(block: true)[
不知道能不能写出类似的 `uncurry` 函数，我想不出来。我的想法是：

```scheme
(define (uncurry-1 f)
  (lambda (x . rest)
    (apply (f x) rest)))

(define (uncurry f n)
  ((repeated uncurry-1 n) f))
```

可是不行，因为 `uncurry-1` 工作得不对。求值下面的表达式时，MzScheme 打印：

```scheme
> ((uncurry (lambda (a) (lambda (b) (lambda (c) (- a b c)))) 3) 5 2 1)
#<procedure>: expects 1 argument, given 0
```
]

来看看计算

```scheme
((uncurry f 2) 5 6)
```

时发生了什么，其中 `f` 是 `(lambda (a) (lambda (b) (+ a b)))`：

```scheme
=>
        ( (uncurry-1 (uncurry-1 f)) 5 6 )
=>
        ( (lambda (x . rest) (apply ((uncurry-1 f) x) rest)) 5 6)
=>
        (apply ((uncurry-1 f) 5) '(6))
=>
        (apply ((lambda (x . rest) (apply (f x) rest)) 5) '(6))
=>
        (apply (apply (f 5) '()) '(6))
=>
        (apply (apply (lambda (b) (+ 5 b)) '()) '(6))
```

问题就在这里：函数 `(lambda (b) (+ 5 b))` 需要一个参数，却应用于一个空表（表示没有参数）。

n = 1 时，错误更加明显：

```scheme
      ((uncurry (lambda (x) (- x)) 1) 42)
=最终归约为=>
        (apply -42 '())
```

解法如下。关键是从后往前拆分参数表，也就是拆成最后一个单元和前面的部分。

```scheme
(define (uncurry-1 f)
   (lambda (x . rest)
     (let* ((args (cons x rest))
            (args-rev (reverse args))
            (last-arg (car args-rev))
            (first-args (reverse (cdr args-rev))))
          ((if (null? first-args) f (apply f first-args))
        last-arg))))
```

于是有

```scheme
((uncurry-1 f) x) => (f x)
((uncurry-1 (uncurry-1 f)) (append rest (list x))) =>
   ( (apply (uncurry-1 f) rest) x )
```

利用这两条归约，可以证明

```scheme
((uncurry-1 (uncurry-1 ... (lambda (x) (lambda (y) body))...))
     a1 a2 ... an)
```

归约为

```scheme
((lambda (x y ...) body) a1 a2 ... an)
```

证明相当简单，对反柯里化操作的次数作归纳即可。

下面说明 `curry`、`uncurry` 与 `fold` 之间的关系：

```scheme
; (uncurry f a1 a2 ...an) => (((f a1) a2) ... an)

(define (uncurry f . arglist)
  (if (null? arglist) f
    (apply uncurry (f (car arglist)) (cdr arglist))))
```

可以注意到，这里的迭代模式与 `fold` 相同：

```scheme
(define (fold kons knil lis1)
  (let lp ((lis lis1) (ans knil))
    (if (null? lis) ans
      (lp (cdr lis) (kons (car lis) ans)))))
```

详见 SRFI-1。

于是 `uncurry` 的定义变得格外优雅：

```scheme
(define (rev-apply-1 arg f) (f arg))

(define (uncurry f . arglist)
  (fold rev-apply-1 f arglist))

(uncurry (lambda (a) (lambda (b) (lambda (c) (+ a b c)))) 5 2 1)
=> 8
(uncurry (lambda (a) (lambda (b) (lambda (c) (< a b c)))) 5 7 9)
#t
```

再回头看柯里化。我们来定义形式 `lambda-curried`，使得

```scheme
; (lambda-curried (a1 a2 ... an) body) =>
; (lambda (a1) (lambda (a2) .... (lambda (an) body)))
```

```scheme
(define-macro (lambda-curried bindings . body)
  (define (fold-right kons knil lis1)
    (let recur ((lis lis1))
       (if (null? lis) knil
            (let ((head (car lis)))
              (kons head (recur (cdr lis)))))))
  (if (null? bindings) `(lambda () ,@body)
    (fold-right (lambda (arg curr-body) `(lambda (,arg) ,curr-body))
         (cons 'begin body) bindings)))

(pp (lambda-curried (x y z) (+ x y z)))
=>
(lambda (x) (lambda (y) (lambda (z) (+ x y z))))
```

Gambit 的 `pp` 过程能打印闭包。

另一个例子：用对角矩阵 diag(1 2 3) 乘方阵 ((4 5 6) (7 8 9) (10 11 12))：

```scheme
(map map (map (lambda-curried (a b) (* a b)) '(1 2 3))
'((4 5 6) (7 8 9) (10 11 12)))
=>
((4 5 6) (14 16 18) (30 33 36))
```
