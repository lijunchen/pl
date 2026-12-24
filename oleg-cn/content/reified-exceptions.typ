#import "../common.typ": *

= 具体化的异常：给 (car '()) 加 1 <oleg-reified-exceptions>

#note[原文：#link("https://okmij.org/ftp/Scheme/reified-exceptions.txt")[Reified exceptions and lexically-scoped exception handling]，2002 年 6 月 10 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#multiple-value-effect")[Multiple values as an effect. Monadic reflection and reification]（已收入本文集的《Scheme 小小奇趣》）。]

本文演示，词法作用域的异常处理在某种程度上是可能的。我们还将说明，怎样给 `(car '())` 的#emph[值]加 1，并把结果存起来，而不终止计算。

可以认为本文的技术符合 R5RS。上一句的“可以”完全出自 R5RS。R5RS 第 6.4 节明确地说：“对不是 promise 的对象调用 `force`，可以简单地返回该对象；有些实现可以实现‘隐式强制’，由 `cdr` 和 `+` 等原语过程强制 promise 的值。”这样的实现确实存在。例如，在 Gambit-3.0 中，把 `force` 应用于不是 promise 的值，就直接返回该值。带上一个未写入文档的标志，Gambit-3.0 #emph[编译器]还能隐式地强制 promise。本文使用 Bigloo 2.4b 系统，这两种扩展它都不支持，所以必须适当地推广 `force`

```scheme
(set! force
      (let ((force force))
        (lambda (x) (if (procedure? x) (force x) x))))
```

并显式地让过程 `+`、`-`、`car`、`cdr`（但不包括 `cons` 和 `vector`）强制其参数。我们还假定有 SRFI-12（它已为 Bigloo 和 Gambit 实现，见 #link("https://okmij.org/ftp/Scheme/util.html#srfi-12")（已收入本文集的《Scheme 实用函数》）；Chicken 也支持 SRFI-12）。

```scheme
(define (force-catch proc . args)
  (handle-exceptions exc
     (begin (cerr "Exception: " exc nl) (delay (abort exc)))
     (apply proc (map force args))))


(define (if-error x thunk)
  (handle-exceptions exc (thunk) (force x)))

(set! + (let ((+ +)) (lambda args (apply force-catch (cons + args)))))
(set! - (let ((- -)) (lambda args (apply force-catch (cons - args)))))
(set! * (let ((* *)) (lambda args (apply force-catch (cons * args)))))
(set! / (let ((/ /)) (lambda args (apply force-catch (cons / args)))))
(set! car (let ((car car))
     (lambda args (apply force-catch (cons car args)))))
(set! cdr (let ((cdr cdr)) (lambda args (apply force-catch
     (cons cdr args)))))
```

准备工作完成了，好戏开始。

```scheme
(display "Fun Begins") (newline)

(display (+ 4 (/ 1 1))) (newline)

(display
 (if-error (+ 4 (/ 1 0))
           (lambda () "error")))
```

可以看到打印出 5 和 `error`。也许有人会说，这有什么了不起？不过是产生一个异常，再在适当的时机捕获它。好，再输入下面的定义：

```scheme
(define wv (vector 1 (/ 1 0) (car '())))
(display "OK\n")
```

计算顺利完成，没有任何错误！还可以更进一步，给上面向量的每个元素都加 1：

```scheme
(define wl (map (lambda (x) (+ 1 x)) (vector->list wv)))
(display "OK\n")
```

依然没有问题。甚至可以打印得到的结果：

```scheme
(display (if-error (car wl) (lambda () "error")))
(newline)
```

它打印出预期的结果。只有

```scheme
(display (if-error (cadr wl) (lambda () "error")))
(newline)
```

才会打印 `error`。这些例子在 Bigloo 2.4b 和 Gambit 3.0 上测试过。

所以，我们既可以有异常，又可以按词法作用域来处理它们。
