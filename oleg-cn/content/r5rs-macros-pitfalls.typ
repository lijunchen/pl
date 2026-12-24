#import "../common.typ": *

= R5RS 宏的两个隐蔽陷阱 <oleg-r5rs-macros-pitfalls>

#note[原文：#link("https://okmij.org/ftp/Scheme/r5rs-macros-pitfalls.txt")[Re: An Advanced Syntax-Rules Primer for the Mildly Insane]，2002 年 3 月 5 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#R5RS-macro-pitfalls")[Two pitfalls in programming nested R5RS macros]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

Al Petrofsky 写了一篇很棒的文章：

#link("http://groups.google.com/groups?selm=87it8db0um.fsf%40radish.petrofsky.org")

这篇文章非常有意思，也非常详细！

我想提一下写 R5RS 宏时应当留意的两个不太显眼的陷阱。两个陷阱我都掉进去过，希望我的例子能让别人免蹈覆辙。为便于说明，例子稍有简化，但陷阱是千真万确的。

第一个陷阱与词法作用域和遮蔽有关。模式变量不会遮蔽！

来看一个简单的函数：

```scheme
(define foo-f
  (lambda (x)
    (let ((id (lambda (x) x)))
      (id (+ 1 x)))))
(display (foo-f 4)) ; 打印 5
(newline)
```

`foo-f` 的参数名叫 `x`，`id` 的参数也叫 `x`。这不会混淆，因为后者遮蔽了前者。假设要把 `foo-f` 改写成宏（比如为了效率），可以照字面来写：

```scheme
(define-syntax foo-m
  (syntax-rules ()
    ((_ x)
     (let-syntax
         ((id
           (syntax-rules ()
             ((_ x) x))))
       (id (+ x 1))))))

(display (foo-m 4))
(newline)
```

糟糕，出错了：

```
"Use of macro does not match definition -- ((id~1 (+~1 4 1)))"
```

手工展开 `(foo-m 4)`，看看是怎么回事。第一次迭代时，`(foo-m 4)` 展开成

```scheme
(let-syntax
 ((id
   (syntax-rules ()
     ((_ 4) 4))))
  (id (+ 4 1)))
```

模式变量 `x` 匹配了数 4，因此模板中所有的 `x` 都换成了 4。毫无例外的所有！宏展开器遇到 `(id (+ 4 1))` 时，发现这个表达式与唯一给出的模式 `(_ 4)` 不匹配，于是报错。能得到错误，这还是最好的情形。最坏的情形是没有任何错误，而宏展开的结果却莫名其妙。

要解决这个问题，就应当始终保证，互不相关的模式变量都有各自唯一的名字：

```scheme
(define-syntax foo-m-fixed
  (syntax-rules ()
    ((_ x)
     (let-syntax
         ((id
           (syntax-rules ()
             ((_ y) y))))
       (id (+ x 1))))))

(display (foo-m-fixed 4)) ; 打印 5
```

模式变量不会互相遮蔽！

第二个陷阱与怎样给子宏传递参数有关。可以通过实参传递，也可以通过“环境”传递。最好把这个“或”当作#emph[异]或，不要混用两种技术！Al Petrofsky 的原文已经讲过这个陷阱，我用一个更简单的例子再说一遍。

```scheme
(define (bar-f x y)
  (let ((helper
         (lambda (u) (+ x u))))
    (helper y)))
(display (bar-f 4 1)) ; 打印 5
```

“子函数” `helper` 的体对两个变量 `x` 和 `u` 的值求和。`x` 的值取自包围 `helper` 的词法环境，即 `bar-f` 函数体的词法环境；`u` 的值则作为参数传给 `helper`。假设要把 `bar-f` 改写成宏：

```scheme
(define-syntax bar-m
  (syntax-rules ()
    ((_ x y)
     (let-syntax
         ((helper
           (syntax-rules ()
             ((_ u) (+ x u)))))
       (helper y)))))

(display (bar-m 4 1)) ; 打印 5
```

它管用。那么陷阱在哪里呢？

来看一个非常相似的宏：

```scheme
(define-syntax bar-m2
  (syntax-rules ()
    ((_ var body)
     (let-syntax
         ((helper
           (syntax-rules ()
             ((_ bdy) (lambda (var) bdy)))))
       (helper body)))))

(display ((bar-m2 z (+ z 1)) 4))
(newline)
```

求值 `display` 形式，会得到运行时错误“Unbound variable -- z”（未绑定的变量 `z`）。Al Petrofsky 非常详细地解释了原因。要解决这个问题，给子宏 `helper` 传递参数时，要么都通过“环境”：

```scheme
(define-syntax bar-m1
  (syntax-rules ()
    ((_ var body)
     (let-syntax
         ((helper
           (syntax-rules ()
             ((_) (lambda (var) body)))))
       (helper)))))

(display ((bar-m1 z (+ z 1)) 4)) ; 打印 5
```

要么都通过实参：

```scheme
(define-syntax bar-m3
  (syntax-rules ()
    ((_ var body)
     (let-syntax
         ((helper
           (syntax-rules ()
             ((_ vvar bbody) (lambda (vvar) bbody)))))
       (helper var body)))))

(display ((bar-m3 z (+ z 1)) 4)) ; 打印 5
```

再说一遍，不要混用给子宏传递参数的两种方式！

只要留心这些陷阱，再使用 CPS 和尾调用，你就会惊奇地发现，写 R5RS 宏与写普通的尾递归 Scheme 过程非常相像。
