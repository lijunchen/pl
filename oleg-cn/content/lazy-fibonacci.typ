#import "../common.typ": *

= Scheme 中的惰性斐波那契数列 <oleg-lazy-fibonacci>

#note[原文：#link("https://okmij.org/ftp/Scheme/lazy-Fibonacci.txt")[Lazy Fibonacci Scheme]，1998 年 12 月 23 日发布在新闻组 comp.lang.scheme 和 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#lazy-stream")[Lazy Fibonacci stream in Scheme: a value or a macro]（已收入本文集的《Scheme 小小奇趣》）。]

（可能无穷的）流虽然没有内建在 Scheme 中，却很容易模拟，本文就试图说明这一点。本文给出斐波那契数列的“流”线型写法，改写自先前有人发布的 Haskell 代码，那段代码真是漂亮。这两个代码片段之间的差别，就在括号的数目。

先给出一个不那么通用但更优化的解法：

```scheme
        ; 它其实是在两个惰性表（“流”）上作 map
(define (pointwise f L1 L2)
    (let ((L1 (force L1)) (L2 (force L2)))
     (cond
     ((null? L1) '())
     ((null? L2) '())
     (else (cons (f (car L1) (car L2))
                 (delay (pointwise f (cdr L1) (cdr L2))))))))

(define fibs (cons 1 (cons 1 (delay (pointwise + fibs (cdr fibs))))))

        ; 给出惰性表的第 n 个元素
(define (n-th L n)
    (let ((L (force L)))
      (if (positive? n) (n-th (cdr L) (- n 1))
        (car L))))

(n-th fibs 0) => 1
(n-th fibs 1) => 1
(n-th fibs 2) => 2
(n-th fibs 3) => 3
(n-th fibs 4) => 5

(do ((i 0 (+ 1 i))) ((> i 10) (newline))
  (display (n-th fibs i)) (display #\space))
1 1 2 3 5 8 13 21 34 55 89
```

```
(time (n-th fibs 300))
    31 ms real time
    20 ms cpu time (20 user, 0 system)
    no collections
    100744 bytes allocated
    no minor faults
    no major faults
359579325206583560961765665172189099052367214309267232255589801
(time (n-th fibs 300))
    13 ms real time
    10 ms cpu time (10 user, 0 system)
    no collections
    26488 bytes allocated
    no minor faults
    no major faults
359579325206583560961765665172189099052367214309267232255589801
```

第二次确实快了。懒惰是有回报的！再用宏来增添一点情趣：

```scheme
                ; 惰性的 cons
(define-macro (l-cons x y) `(cons ,x (delay ,y)))

                ; 急切的 null?、car 和 cdr
                ; 注意，Gambit 的 null?、car 和 cdr 默认就会强制参数。
                ; 下面的宏也可以写成普通函数。

(define-macro (e-null? x) `(null? (force ,x)))
(define-macro (e-car x) `(car (force ,x)))
(define-macro (e-cdr x) `(cdr (force ,x)))
```

下面，我把惰性的 Scheme 代码直接写在 Art Duncan 原文的 Haskell 代码之下。

#quote(block: true)[
假定已经有一个惰性函数 `pointwise`，定义为

```haskell
pointwise f  []     _     = []
pointwise f  _      []    = []
pointwise f (x:xs) (y:ys) = f x y : pointwise f xs ys
```
]

```scheme
(define (pointwise f L1 L2)
     (cond
     ((e-null? L1) '())
     ((e-null? L2) '())
     (else (l-cons (f (e-car L1) (e-car L2))
                   (pointwise f (e-cdr L1) (e-cdr L2))))))
```

#quote(block: true)[
于是可以这样定义斐波那契数：

```haskell
fibs = 1 : 1 : pointwise (+) fibs (tail fibs)
```
]

```scheme
(define fibs (l-cons 1 (l-cons 1 (pointwise + fibs (e-cdr fibs)))
```

我想，这里用普通的 `cdr` 也够了。

```scheme
(define (n-th L n)
    (if (positive? n) (n-th (e-cdr L) (- n 1)) (e-car L)))

(do ((i 0 (+ 1 i))) ((> i 10) (newline))
  (display (n-th fibs i)) (display #\space))
1 1 2 3 5 8 13 21 34 55 89
```

下面这篇短文给出另一个例子，惰性的表压平器：

#link("https://okmij.org/ftp/Scheme/misc.html#lazy-flattener")（已收入本文集的《Scheme 小小奇趣》）

这个压平器不仅是真正尾递归的，而且还是“尾传染”的，像病毒一样工作。它甚至能处理循环“表”这种真正无穷的数据结构。我不大明白代码是怎么做到的，反正它管用。
