#import "../common.typ": *

= 怎样 map 一个 set! <oleg-map-set>

#note[原文：#link("https://okmij.org/ftp/Scheme/map-set.txt")[How to map a set!]，2002 年 6 月 23 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#map-set")[How to map set!]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

本文的主题，是设法让

```scheme
(for-each (lambda (v val) (set! v val)) (list x y z) (list 1 2 3))
```

执行完毕后，先前已绑定的变量 `x`、`y`、`z` 的值分别变成 1、2、3。

写作本文的起因，是 Thomas Baruchel 的一个梦想：

#quote(block: true)[
梦想写出这样的东西：

```scheme
(set! (if #t x y) 3.14)
```
]

要圆这个梦似乎很难，不过第一步先作一个小小的改动：`(set-car! (if #t x y) 3.14)`，解法马上就出现了：

```scheme
(let ((x (list 1)) (y (list 2)))
  (for-each display
    (list "Before: " "x= " (car x) " and y= " (car y) #\newline))
  (set-car! (if #t x y) 3.1415)
  (for-each display
    (list "After: " "x= " (car x) " and y= " (car y) #\newline))
)
```

运行它，得到预期的结果。这个解法遵循一条普遍的原理：凡是可判定的计算机科学问题，没有不能靠多加一层间接来解决的。

Thomas Baruchel 想用的是 `set!`，而不是 `set-car!`。下面说明怎样做到。

上例中多出来的一层间接，是把值包在表里实现的。更干净的办法是用专门的记录类型（见 SRFI-9）：

```scheme
(define-record-type refcell
  (ref val)   ; 构造子
  ref?        ; 谓词
  (val ref-ref ref-set!)) ; 一个字段及其访问器
```

记录声明创建了一个（近乎）独一无二的类型。要访问包在 `refcell` `x` 中的值，一般得写 `(ref-ref x)`，这不方便。所以，下面重载 `+`、`-` 等严格的运算，让它们悄悄地对单元解引用：

```scheme
(define (! val) (if (ref? val) (ref-ref val) val))
```

为了不必对每个运算 `op` 手工书写

```scheme
(set! op (let ((op op)) (lambda args (apply op (map ! args)))))
```

我们请宏来帮忙：

```scheme
(define-syntax !ize
  (syntax-rules ()
    ((_ op) (set! op    ; 在 Scheme 48 中，把这个 set! 换成 define
               (let ((op op))
                 (lambda args (apply op (map ! args))))))))

(!ize +) (!ize -) (!ize *) (!ize /) (!ize <) (!ize <=) (!ize >=) (!ize >)
(!ize display)
```

要给引用单元 `x` 赋新值，通常得写 `(ref-set! x new-val)`，这同样不方便。我们希望用熟悉的 `set!` 来做这件事，同时仍能用 `set!` 来变更不是引用单元的绑定。有了下面这一小撮黑魔法，就能重载 `set!`：

```scheme
; Petrofsky 提取法。可在 groups.google.com 上搜索 "dirty macro"
(define-syntax extract
  (syntax-rules ()
    ((_ symb body _cont)
      (letrec-syntax
        ((tr
           (syntax-rules (symb)
              ((_ x symb tail (cont-head symb-l . cont-args))
               (cont-head (x . symb-l) . cont-args)) ; symb 出现了
              ((_ d (x . y) tail cont)   ; 如果 body 是复合形式，
               (tr x x (y . tail) cont)) ; 就往里看
              ((_ d1 d2 () (cont-head  symb-l . cont-args))
               (cont-head (symb . symb-l) . cont-args)) ; symb 没有出现
              ((_ d1 d2 (x . y) cont)
               (tr x x y cont)))))
        (tr body body () _cont)))))

(define-syntax with-ext-set!
  (syntax-rules ()
    ((_ . _body)
     (let-syntax
       ((bind-set       ; extract 的 continuation
         (syntax-rules ()
            ((_ (set-symb) body)
             (let-syntax
                 ((set-symb
                   (syntax-rules ()
                     ((_ (?exp . ?args) ?val)
                      (ref-set! (?exp . ?args) (! ?val)))
                     ((_ ?var ?val)
                      (let ((val (! ?val)))
                        (if (ref? ?var) (ref-set! ?var val)
                            (set! ?var val))))
                     )))
               . body)))))
     (extract set! _body (bind-set () _body))))))
```

现在来看最后的例子：

```scheme
(with-ext-set!
 (let ((x (ref 11)) (y (ref 12)) (z (ref 13)) (u 14))
  (for-each display
     (list "Before: " "x= " x ", y= " y ", z= " z ", u= " u
           #\newline))
  (map (lambda (var val) (set! var val))
       (list x y z) (list 1 2 3))
  (set! u (+ x y))
  (for-each display
     (list "After: " "x= " x ", y= " y ", z= " z ", u= " u
           #\newline))
  (set! (if (< x y) x y) 3.1415)
  (for-each display
     (list "Finally: " "x= " x ", y= " y ", z= " z ", u= " u
           #\newline))

))
```

打印的结果是：

```
Before: x= 11, y= 12, z= 13, u= 14
After: x= 1, y= 2, z= 3, u= 3
Finally: x= 3.1415, y= 2, z= 3, u= 3
```

所有例子都用 Bigloo 2.4b 和 Scheme48 测试过。

可以看到，自始至终都不必对单元显式地解引用。变量 `x` 的表现，就好像它直接绑定到一个值，与普通变量 `u` 一样。

请注意这条语句：

```scheme
(map (lambda (var val) (set! var val))
  (list x y z) (list 1 2 3))
```

打印结果表明，它的确做到了我们想要的事。还请注意，`set!` 是重载了，而不只是替换掉：仍然可以用 `set!` 来变更普通的绑定，如 `(set! u (+ x y))`。语句 `(set! (if (< x y) x y) 3.1415)` 则显示出，扩展后的 `set!` 的确很有表达力。

相关工作：不难看出，这里的引用单元与 C++ 的引用行为相似。C++ 的引用本身既不能变更也不能读取，能变更和读取的只是它所引用的值。OCaml 的引用单元，正是用只有一个字段的可变记录来实现的。把 `(let ((x val)) ...)` 变换为 `(let ((x (ref val))) ...)`，是编译 Scheme 程序时十分常见的一步。这种变换使绑定及其汇集（即环境）成为不可变的，因而可以共享。
