#import "../common.typ": *

= setf：用简单的 Scheme 宏写成的多态通用设值器 <oleg-setf>

#note[原文：#link("https://okmij.org/ftp/Scheme/setf.txt")[setf -- a polymorphic, generic setter -- as a simple Scheme macro]，1998 年 7 月 7 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#setf")[setf -- a polymorphic, generic setter -- as a simple Scheme macro]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

本文讨论怎样在 Scheme 中使用和实现类似 LISP 的 `setf` 形式。先举几个使用 `setf!` 的例子：

```scheme
> (define al '((1 "one") (2 "two")))
> (assv 1 al)
(1 "one")
> (setf! (cadr (assv 1 al)) "-one-")
> (assv 1 al)
(1 "-one-")
> (setf! (car (assv 1 al)) 3)
> (assv 1 al)
#f
> al
((3 "-one-") (2 "two"))
>

> (define s (string-append "abcd" ""))
> (string-ref s 1)
#\b
> (setf! (string-ref s 1) #\B)
> s
"aBcd"
>

> (define v (vector 1 2 '() ""))
> (vector-ref v 2)
()
> (setf! (vector-ref v 2) (list (vector-ref v 3) 3))
> v
#(1 2 ("" 3) "")
>

        ; 一个更复杂的例子，不得不承认有点做作
> (define tree #f)
> (setf! tree '((a . b) . (c . (e . f))))

(define (tree-ref tree . dirs)
  (if (null? dirs) tree
    (apply tree-ref (cons (if (car dirs) (cdr tree) (car tree)) (cdr dirs)))))

(define (tree-set! tree dirval1 dirval2 . dirs)
  (if (null? dirs) ((if dirval1 set-cdr! set-car!) tree dirval2)
    (apply tree-set! (cons (if dirval1 (cdr tree) (car tree))
                           (cons dirval2 dirs)))))

> (tree-ref tree #f #f)
a
> (setf! (tree-ref tree #f #f) 'x)
> (tree-ref tree #f #f)
x
> (tree-ref tree #f)
(x . b)
        ; 下面修剪这棵树
> (setf! (tree-ref tree #f) 'leaf)
> (tree-ref tree #f)
leaf
        ; 下面又让它长回来
> (setf! (tree-ref tree #f) '((z . u) . v))
> (tree-ref tree #f #f #t)
u
>
```

`setf!` 形式实现为 Scheme 宏。下表说明它所作的代码重写。第一列是可以输入的代码，第二列是宏展开后 Scheme 系统实际执行的代码：

```scheme
(setf! (car L) V)         ==>   (set-car! L V)
(setf! (cdr L) V)         ==>   (set-cdr! L V)
(setf! (car (cdr L)) V)   ==>   (set-car! (cdr L) V)
(setf! (cddr L)) V)       ==>   (set-cdr! (cdr L) V)

(setf! (string-ref s i) c)   ==>   (string-set! s i c)
(setf! (vector-ref v i) c)   ==>   (vector-set! v i c)
```

一般地说，

```scheme
(setf! (ANYTHING-ref v ....) c)   ==>   (ANYTHING-set! v ... c)
```

其中 `ANYTHING` 可以是，嗯，任何东西，即所允许的字符的任意组合。另外，

```scheme
(setf! X V)   ==>   (set! X V)
```

`setf!` 形式的实现如下（Gambit-C 3.0）：

```scheme
; setf! - 多态的通用设值器
(define-macro (setf! F V)
        ; 作 symbol->string 转换，如果末尾有 -ref 就去掉
  (define (-ref-less sym)
    (let* ((str (symbol->string sym)) (suffix "-ref")
           (s-pos (- (string-length str) (string-length suffix))))
      (if (negative? s-pos) str
        (let loop ((i 0))
             (cond
              ((>= i (string-length suffix)) (substring str 0 s-pos))
              ((char=? (string-ref suffix i) (string-ref str (+ i s-pos)))
               (loop (+ 1 i)))
              (else str))))))

  (if (not (pair? F)) `(set! ,F ,V)
    (case (car F)
          ((car) `(set-car! ,@(cdr F) ,V))
          ((cdr) `(set-cdr! ,@(cdr F) ,V))
          ((cadr) `(setf! (car (cdr ,@(cdr F))) ,V))
          ((cddr) `(setf! (cdr (cdr ,@(cdr F))) ,V))
                ; 其他的 cadda 之类也该处理，可是我累了……
          (else `(,(string->symbol (string-append (-ref-less (car F)) "-set!"))
                  ,@(cdr F) ,V)))))
```
