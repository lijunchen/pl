#import "../common.typ": *

= 序列的叉积 <oleg-cross-product>

#note[原文：#link("https://okmij.org/ftp/Scheme/cross-product.txt")[cross-product of sequences]，2001 年 1 月 11 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Algorithms.html#cross-product")[Cross-product of sequences]（已收入本文集的《算法与数据结构》）。]

要计算 n 个序列的叉积，用 SRFI-1 中定义的函数 `append-map` 来写似乎格外清楚。正如该 SRFI 所说，它等价于

```scheme
(apply append (map f clist1 clist2 ...))
```

叉积函数 `cross-product list-of-seqs` 很容易递归地定义。要计算列表

```scheme
((e1 e2 ...) . rest)
```

的叉积，先要求出 `(cross-product rest)`，它给出由叉积序列组成的列表；然后把 `e1`、`e2` 等分别加到其中每个序列的前面，再把结果收集起来。

```scheme
(define (cross-product llst)
  (if (null? llst) (list '())
      (append-map
       (lambda (x)
         (map (lambda (prev-result) (cons x prev-result))
              (cross-product (cdr llst))))
       (car llst))))

(define (append-map f lst)      ; 见 SRFI-1
  (if (null? lst) lst
      (append (f (car lst)) (append-map f (cdr lst)))))

(cross-product '((1 2) (3)))
==>
((1 3) (2 3))

(cross-product '((0) (0 1 2 3) (1 2)))
==>
((0 0 1) (0 0 2) (0 1 1) (0 1 2) (0 2 1) (0 2 2) (0 3 1) (0 3 2))

(cross-product '((1 2) (3) (4 5) (6) (7 8 9)))
==>
((1 3 4 6 7) (1 3 4 6 8) (1 3 4 6 9) (1 3 5 6 7) (1 3 5 6 8)
 (1 3 5 6 9) (2 3 4 6 7) (2 3 4 6 8) (2 3 4 6 9) (2 3 5 6 7)
 (2 3 5 6 8) (2 3 5 6 9))
```

很久很久以前，我用 Algol-68 编程解决过一个类似的问题。原来，那个解法也用到了递归。
