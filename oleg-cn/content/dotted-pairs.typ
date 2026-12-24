#import "../common.typ": *

= 点对，以及怎样在树中寻找它们 <oleg-dotted-pairs>

#note[原文：#link("https://okmij.org/ftp/Scheme/dotted-pairs.txt")[Re: Dotted Pairs, and searching for them in trees]，1999 年 4 月 25 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#dotted-pairs")[Counting dotted pairs and other leaves in trees of Scheme objects]（已收入本文集的《Scheme 小小奇趣》）。]

#quote(block: true)[
写一个函数，数出形如 `(a . b)` 的点对的个数，例如

```scheme
(count-dots '(a (b . c) (d . e)))  =  2
```
]

看来，这道习题可以有一个明确的表述：给定一棵由 Scheme 对象组成的树，数出除 `'()` 以外的所有叶子。

我们来定义“非正规序对”，即 `cdr` 既不是序对也不是 `'()` 的序对。于是可以问：从给定的序对出发，能够到达多少个非正规序对？下面的函数回答这个问题：

```scheme
(define (count-dots-v1 obj)
        ; 返回 old-count 加上从 obj 出发
        ; 能到达的非正规序对的个数
  (define (count-improper-pairs obj old-count)
    (if (not (pair? obj)) old-count
        (let ((car-count (count-improper-pairs (car obj) old-count)))
          (cond
           ((pair? (cdr obj))
                (count-improper-pairs (cdr obj) car-count))
           ((null? (cdr obj)) car-count)
           (else (+ 1 car-count))))))
  (count-improper-pairs obj 0))

(count-dots-v1 '())             ==> 0
(count-dots-v1 '(1 2 3))        ==> 0
(count-dots-v1 '(1 2 . 3))      ==> 1
(count-dots-v1 '(a (b . c) (d . e)))    ==> 2
(count-dots-v1 '(((1) (2 . 3) . 4) ((3) (4) (5)) . 6)) ==> 3
```

不过，我们做得还不彻底。开头那个明确的表述说的是由 Scheme 对象组成的树。只要有一种容器，能放进至少两个对象（包括其他容器），就会出现（不平凡的）树。Scheme 有两种这样的通用容器：序对和向量。函数 `count-dots-v1` 应当推广，在寻找非正规序对时也要遍历向量。

```scheme
(define (count-dots obj)
        ; 下面每个函数都返回 old-count 加上
        ; 自己找到的非正规序对的个数
  (define (traverse-pair a-pair old-count)
    (let ((car-count (traverse-tree (car a-pair) old-count)))
      (cond
       ((pair? (cdr a-pair)) (traverse-pair (cdr a-pair) car-count))
       ((null? (cdr a-pair)) car-count)
       (else (traverse-tree (cdr a-pair) (+ 1 car-count))))))

  (define (traverse-tree obj old-count)
    (cond
     ((pair? obj) (traverse-pair obj old-count))
     ((vector? obj) (traverse-vector obj old-count))
     (else old-count)))

  (define (traverse-vector v old-count)
    (let loop ((i 0) (count old-count))
      (if (>= i (vector-length v)) count
          (loop (+ 1 i) (traverse-tree (vector-ref v i) count)))))

  (traverse-tree obj 0))

(define (test obj)
  (write obj) (display ": #dots = ") (display (count-dots obj)) (newline))

> (test '(a (b . c) (d . e)))
(a (b . c) (d . e)): #dots = 2
> (test (vector 1 2 3))
#(1 2 3): #dots = 0
> (test (vector 1 2 (cons 5 6) 7))
#(1 2 (5 . 6) 7): #dots = 1
> (test (vector (cons "." #\.)))
#(("." . #\.)): #dots = 1
> (test '(1 2 (3 . 4) . #("1.b" (1 . b) 4 #(1 2 () (1 . (2 . 3))))))
(1 2 (3 . 4) . #("1.b" (1 . b) 4 #(1 2 () (1 2 . 3)))): #dots = 4
```

注意，`traverse-tree` 实际上数的是对象的书写表示中“单个的点”的数目（作为字符常量的点和字符串中的点不算）。
