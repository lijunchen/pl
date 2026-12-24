#import "../common.typ": *

= 一等的宏：在运行时作模式匹配 <oleg-run-time-macros>

#note[原文：#link("https://okmij.org/ftp/Scheme/run-time-macros.txt")[First-class macros: pattern-match at run-time]，2004 年 1 月 28 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#first-class-macros")[Run-time macros as a pattern-matching library]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

Matthias Felleisen 写道：

#quote(block: true)[既然宏（谢天谢地！）在运行时并不存在，说“宏是一等的”又能是什么意思呢？我不知道，我也同意，要是有人能解释一下就太好了。]

本文将说明，宏在运行时确实存在。宏，也就是语法变换器和语法对象，可以存放在变量中，可以传给普通过程，也可以在运行时应用。我们给出三个例子。最后一个只使用 `syntax-rules`，而且特意写得在任何方面都不与 R5RS 相抵触。它能在 Scheme48、Petite Chez Scheme、SCM 和 Gauche 上运行，演示了怎样在运行时使用 `syntax-rules` 的模式匹配机制。

宏在运行时可能存在，第一个线索来自 Gambit，其源代码中有如下定义：

```scheme
(define-runtime-macro (define-macro pattern body . rest)
  `(##define-macro ,pattern ,body ,@rest))

(define-runtime-macro (namespace . rest)
  `(##namespace ,@rest))
```

第二个例子依靠 Dybvig、Hieb 等人的可移植宏展开器。我们用 Petite Chez Scheme 来运行下面的代码。

```scheme
Petite Chez Scheme Version 6.0a
Copyright (c) 1998 Cadence Research Systems

> (syntax-rules () ((_ x) 1))
#<procedure>
```

真有意思，`syntax-rules` 看来就是一个普通过程……

不过，这个过程需要语法对象。我们至少需要一个语法对象（别的可以用 `datum->syntax-object` 来造）。这就来：

```scheme
(define a-syntax-object #f)
(let-syntax
  ((set-syntax-object
     (lambda (x)
      (syntax-case x ()
         ((_)
           (begin (set! a-syntax-object #'_) #'#f))))))
  (set-syntax-object))

> a-syntax-object
#3(syntax-object
   set-syntax-object
   ((#f top)
    shift
    #4(ribcage #1(set-syntax-object) #1((top)) #1("i"))
    #4(ribcage ((import-token . *top*)) ())))
```

看来，我们成功地捕获了一个语法值，并把它存进了普通变量。

现在可以造别的语法对象了：

```scheme
(define (syntaxize x)
  (datum->syntax-object a-syntax-object x))

> (syntaxize (list 1 2 3))
#3(syntax-object
   (1 2 3)
   ((#f top)
    shift
    #4(ribcage #1(set-syntax-object) #1((top)) #1("i"))
    #4(ribcage ((import-token . *top*)) ())))
```

看来管用。

我们定义一个普通过程，它在#emph[运行时]把模式应用于目标。

```scheme
(define (run-time-match pattern target)
  (syntax-object->datum (pattern (syntaxize target))))
```

来看看效果如何：

```scheme
(define (test-match target)
  (let ((pattern
        (syntax-rules ()
         ((_ x) one)
         ((_ x y) (one one))
         ((_ x ...) (more (token x) ...)))))
   (run-time-match pattern target)))

(display (test-match (list '_ 1))) (newline)
打印> one


(display (test-match (list '_ 1 2))) (newline)
打印> (one one)

(display (test-match (list '_ 'a 'b 'c))) (newline)
打印> (more (token a) (token b) (token c))
```

看来，一切表现都仿佛语法变换器和语法值真的是一等的。可以把它们传给过程，存进变量，绑定到变量，从过程中返回……根据外延性（又名鸭子测试），语法对象就是一等的。

最后，要在运行时作语法操作（特别是模式匹配），并不需要依靠 `syntax-case`。R5RS 已经给了我们所需的一切工具。

```scheme
(define (compile-pattern name pat)
  (eval
    `(define-syntax ,name
        (syntax-rules ()
          ,pat))
     (interaction-environment)))

(define (apply-pattern name target)
   (eval `(,name ,@target) (interaction-environment)))

(compile-pattern 'foo (list '(_ (x ...) (y ...)) ''((x y) ...)))

(display (apply-pattern 'foo (list (list 10 20 30) (list 1 2 3))))
```

它打印出所要的结果：

```scheme
((10 1) (20 2) (30 3))
```

这个例子在 Scheme48、Petite Chez Scheme、SCM 和 Gauche 上测试过，它们的宏展开器都是各自独立编写的。
