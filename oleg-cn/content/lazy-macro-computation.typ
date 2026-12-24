#import "../common.typ": *

= 把 Haskell 函数写成 CL 或 Scheme 的宏 <oleg-lazy-macro-computation>

#note[原文：#link("https://okmij.org/ftp/Scheme/lazy-macro-computation.txt")[Haskell functions as CL/Scheme macros]，2002 年 2 月 15 日发布在新闻组 comp.lang.functional 和 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#lazy-stream")[Lazy Fibonacci stream in Scheme: a value or a macro]（已收入本文集的《Scheme 小小奇趣》）。]

CL 或 Scheme 的宏，原来与 Haskell 的函数颇为相似。宏展开按正规序进行，也就是说，是非严格的，所以宏与 Haskell 函数十分相像。不过，要用 CL 宏真正模拟 Haskell 的运行时行为，还需要一种办法，在需要值的时候强制计算。幸好，CL 和某些版本的 Scheme 提供了形式 `macroexpand`，它起着“严格性”标注的作用。

下面在无穷列表上作惰性计算的例子，都能在 Scheme 系统 SCM 上运行。SCM 虽然是 Scheme 的实现，其宏系统却与 CL 的完全相同。把这些例子改写成 CL 很容易。

先看一个无穷列表的简单例子：

```scheme
; Haskell: ones = 1:ones

(defmacro ones () '(1 . (ones)))

; Haskell:
; take 0 _             = []
; take _ []            = []
; take n (x:xs) | n>0  = x : take (n-1) xs

; SCM:

(defmacro take (n lst)
  (cond
   ((zero? n) '())
   ((null? lst) '())
   (else
    (let ((lst (macroexpand lst)))
      (cons (car lst) `(take ,(- n 1) ,(cdr lst)))))))
```

翻译得很直接。

要看它怎样工作，还需要一个真正打印东西的严格函数。不妨把下面的宏 `printl-strict` 看作 Haskell 中针对列表的 `show` 函数的类似物。

```scheme
(defmacro printl-strict (lst)
  (let loop ((lst lst) (result '()))
    (let ((lst (macroexpand lst)))
      (if (null? lst) `(begin #f ,@(reverse result))
          (loop (cdr lst) (cons `(begin (display ,(car lst)) (newline))
                                result))))))

==> (printl-strict (take 2 (ones)))
打印
   1
   1
```

不出所料。要看看究竟发生了什么，可以求值

```scheme
==> (macroexpand '(printl-strict (take 2 (ones))))
```

得到

```scheme
(begin #f (begin (display 1) (newline)) (begin (display 1) (newline)))
```

这很容易。再来试试斐波那契数：

```haskell
-- Haskell: fibs = 1:1:(zipWith (+) fibs (tail fibs))
```

首先要定义宏 `add`、`tail` 和 `zipWith`：

```scheme
(defmacro tail (lst)
  (cdr (macroexpand lst)))

(defmacro add (a b)
  (+ (macroexpand a) (macroexpand b)))


(defmacro zipWith (op lst1 lst2)
  (let ((lst1 (macroexpand lst1))
        (lst2 (macroexpand lst2)))
    (cond
     ((null? lst1) '())
     ((null? lst2) '())
     (else
      (cons (macroexpand `(,op ,(car lst1) ,(car lst2)))
            `(zipWith ,op ,(cdr lst1) ,(cdr lst2)))))))
```

请注意，`zipWith` 是高阶函数（呃，高阶宏）。

现在可以写

```scheme
(defmacro fibs () '(1 1 . (zipWith add (fibs) (tail (fibs)))))
```

如你所见，除了括号和一些语法之外，代码与 Haskell 的等价代码完全相同。

```scheme
==> (printl-strict (take 7 (fibs)))
1
1
2
3
5
8
13
;Evaluation took 7 mSec (0 in gc) 476 cells work, 1638 env, 33 bytes other
```

正如所料。计算是在宏展开时进行的。表达式 `(printl-strict (take 7 (fibs)))` 宏展开成代码

```scheme
(begin #f (begin (display 1) (newline)) (begin (display 1) (newline))
(begin (display 2) (newline)) (begin (display 3) (newline)) (begin
(display 5) (newline)) (begin (display 8) (newline)) (begin (display
13) (newline)))
```

然后再由 SCM 求值。

附言：在这个框架中实现匿名函数更有挑战性。就此而言，CPS 的办法更有利，见

#link("https://okmij.org/ftp/Computation/rewriting-rule-lambda.txt")（已收入本文集的《重写中的抽象，或 lambda：终极模式宏》）
