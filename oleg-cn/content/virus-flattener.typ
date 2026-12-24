#import "../common.typ": *

= 用惰性病毒压平（循环）表 <oleg-virus-flattener>

#note[原文：#link("https://okmij.org/ftp/Scheme/virus-flattener.txt")[Flattening a (cyclic) list by a lazy virus]，1997 年 10 月 20 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#lazy-flattener")[Lazy evaluation and lazy recursion in flattening of a (cyclic) list]（已收入本文集的《Scheme 小小奇趣》）。]

本新闻组已经用相当长的篇幅讨论过压平表的问题，这里再给出一种做法。问题是：给定一个可能含有嵌套表的表，返回由其中所有原子元素组成的表，不管它们嵌套得多深。

下面的函数用一种，嗯，不那么传统的办法来解决这个问题。它对原表的每个原子元素恰好只访问一次。而且，没有一个原子元素被克隆、复制，甚至没有在内存中移动过。这个压平器返回一个 promise，强制它时，返回由当前原子元素和一个 promise 组成的序对，后者承诺给出更多的元素……注意，这个函数不仅是尾递归的，#emph[而且]还是“尾传染”的。它像病毒一样，把自己插入新造出来的“细胞”#footnote[译注　原文 cell 语义双关，既指细胞，又指序对这种存储单元。]……

```scheme
(define (flatten x)
  (define (does-flatten x)
    (if (not (pair? x)) x
      (cond
        ((null? (car x)) (does-flatten (cdr x)))
        ((not (pair? (car x)))
          (cons (car x) (delay (does-flatten (cdr x)))))
        (else
          (does-flatten
            (cons (caar x) (cons (cdar x) (cdr x))))))))
  (delay (does-flatten x)))
```

有些 Scheme 实现能自动强制 `car`、`cdr` 等的参数（R4RS 允许这样做），那样的话，下面的定义就没有必要了。可惜 Gambit 2.5 不行：它只是触碰（touch）参数，并不强制……

```scheme
(define (fcar x) (car (force x)))
(define (fcdr x) (cdr (force x)))
(define (fnull? x) (null? (force x)))

(define (print-l x)
  (display " (")
  (cond
    ((fnull? x) (display ") "))
    (else
      (display (fcar x))
      (do ((x (fcdr x) (fcdr x))) ((fnull? x) (display ") "))
        (display #\space)
        (display (fcar x))))))
```

下面的例子说明压平器怎样工作：

```scheme
(print-l (flatten '((1 (2)) () (3 (4 (5 (6 7 8 ())))))))
        (1 2 3 4 5 6 7 8)
```

这个压平器甚至能对付任何头脑正常的函数都不会去处理的数据结构，我是说循环表：

```scheme
(define (cyclic-list . x)
  (if (null? x) x
    (do ((head x) (tail x (cdr tail)))
        ((null? (cdr tail)) (set-cdr! tail head) head))))

        ; 最多打印表 x 的 n 个元素
        ; 我们可不想用 display 或其他表函数
        ; 来处理 _无穷的_ 数据结构……
(define (print-n n x)
  (do ((i 0 (++ i)) (x x (fcdr x)))
      ((or (>= i n) (fnull? x)) (newline))
      (cout i ": " (fcar x) nl)))
```

来看看效果……

```scheme
> (define t5 (cyclic-list '() 1 '(2 (3)) 4 '((5 ()))))
> (print-n 20 t5)
0: ()
1: 1
2: (2 (3))
3: 4
4: ((5 ()))
5: ()
6: 1
7: (2 (3))
8: 4
9: ((5 ()))
10: ()
11: 1
12: (2 (3))
13: 4
14: ((5 ()))
15: ()
16: 1
17: (2 (3))
18: 4
19: ((5 ()))
```

在我看来，它确实是循环的。

```scheme
> (print-n 20 (flatten t5))
0: 1
1: 2
2: 3
3: 4
4: 5
5: 1
6: 2
7: 3
8: 4
9: 5
10: 1
11: 2
12: 3
13: 4
14: 5
15: 1
16: 2
17: 3
18: 4
19: 5
```

看来管用……
