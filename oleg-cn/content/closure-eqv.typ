#import "../common.typ": *

= “可变”闭包的等价性，以及 Scheme 代码中避免捕获的自由变量改名 <oleg-closure-eqv>

#note[原文：#link("https://okmij.org/ftp/Scheme/closure-eqv.html")[Equivalence of "mutable" closures and capture-free renaming of free variables in Scheme code]，作者最后更新于 2001 年 1 月 5 日。]

== 问题

#quote(block: true)[
考虑

```scheme
     (define counter
       (let ((n 0))
         (lambda ()
           (begin (set! n (+ 1 n))
                  n))))
```

`set!` 修改了闭包吗？或者更确切地说，它改变了符号 `counter` 的值吗？要是能证明闭包没有变就好了。
]

换句话说：

```scheme
     (let*
        ((counter
           (let ((n 0))
            (lambda () (set! n (+ 1 n)) n)))
         (counter1 counter))

        (counter)    ; 推进计数器
        (the-same? counter counter1)) ==> ?
```

这里有两个问题：表达式 \
`(the-same? counter counter1)` \
的结果是什么，以及谓词 `the-same?` 的确切含义是什么。

== 讨论

我们把这个例子换个写法：

```scheme
     (let*
       ((n 0)
        (counter (lambda () (set! n (+ 1 n)) n))
        (counter1 counter))
       (counter)
       (the-same? counter counter1))
```

这样一来就很明显了：即便还不清楚 `the-same?` 究竟是什么，这个表达式也返回 `#t`。

为了把这种对闭包的改写推广开来，我们引入一个特殊形式 `define-closure`：

```scheme
     (define-macro (define-closure name bindings body)
       `(define ,name (let ,bindings ,body)))
```

这样， \
`(define-closure counter ((n 0)) (lambda () (set! n (+ 1 n)) n))` \
就展开成问题中的那个例子。

现在考虑 `define-closure` 的另一种实现（见后文“自由变量的改名”一节），它把 \
`(define-closure counter ((n 0)) (lambda () (set! n (+ 1 n)) n))` \
展开成

```scheme
     (define hidden-var-name 0)
     (define counter
        (lambda () (set! hidden-var-name (+ 1 hidden-var-name)
           hidden-var-name)))
```

其中 `hidden-var-name` 是只有计数器的体才知道的一个名字。

可以主张，`define-closure` 的这两种实现是#emph[等价的]：用户应当无法区分这两种实现。

这样改写闭包，就把闭包的环境与它的函数体分开了；内部的 `set!` 是否“修改”了闭包，这个问题但愿也就清楚了。

== 判定等价性的途径

我们还没有确定 `the-same?` 究竟是什么。定义 `the-same?` 有哪些途径？我们可能要考虑以下几个因素：

- 同一性与状态。 \
  给定两个对象，可以问它们是否具有相同的同一性，也可以问它们是否处于相同的状态。两个年过 21 岁的人处于相同的状态（成年），但显然具有不同的同一性。另一方面，未成年人在 21 岁生日那天在法律上#emph[成为]成年人，也就是改变了状态，但同一性不变。
- 如果两个对象可以相互替换而不改变程序的行为，它们就具有相同的同一性。
- 如果变更两个可变对象中的一个，另一个也随之发生同样的变化，这两个对象就是同一的。变更一个对象，意思是改变这个对象的状态。

Henry Baker 在他那篇精彩的（而且写得精彩的）论文中详尽地阐述了同一性问题：

#quote(block: true)[
Equal Rights for Functional Objects or, The More Things Change, The More They Are the Same \
Henry G. Baker. \
ACM OOPS Messenger 4, 4 (Oct 1993), 2-27.
]

R5RS 在第 6.1 节“等价谓词”中对此也有说法：

#quote(block: true)[
如果 ……`obj1` 和 `obj2` 是对某些参数会表现出不同行为（返回不同的值，或者有不同的副作用）的过程……，`eqv?` 过程返回 `#f`。 \
`eq?` 和 `eqv?` 保证在……过程……上有相同的行为。
]

R5RS 接着给出了几个例子，比较带局部状态的过程是否等价。其中一个例子几乎就是我们的计数器。

再换一个角度看：Unix、Winxx 或任何其他操作系统上的可执行文件，都包含一个代码段（含 CPU 指令）和一个供代码操作的数据段。同样，与 `counter` 关联的闭包值也有两个通常看不见的部分：一段“可执行”代码，以及一个私有的数据部分，即名为 `n` 的变量到值 0 的绑定。

```scheme
     (define counter-ref counter)
                ; counter-ref 是同一个过程值的另一个绑定。
                ; 换句话说，在下面的表达式中，'counter-ref'
                ; 出现的每一处都可以换成
                ; 'counter'。
     (eqv? counter-ref counter) ; #t
     (counter)    ; 调用这个过程值。
                        ; 私有数据部分现在含有把 'n' 绑定到
                        ; 值 1 的绑定。原先的绑定
                        ; 被遗忘了。
     (eqv? counter-ref counter) ; #t，因为 counter-ref 仍然绑定在
                ; 同一个过程值上，只是这个过程值中 'n' 的绑定
                ; 已经更新为 1。
```

请注意，接下来不论求值 `(counter)` 还是 `(counter-ref)`（二者择一），返回的结果都一样：2。进一步说，我们连续求值 `(counter)` 若干次，把结果收集成一个序列。即便把其中某些对 `counter` 的调用换成对 `counter-ref` 的调用，最终得到的序列仍然一样。因此，在任意代码中都可以把任何一处 `counter` 换成 `counter-ref`，而不影响程序的行为。

用 Unix 的话来说，这个例子相当于：

```sh
     echo 'date > /tmp/a; cat /tmp/a' > file1
     ln file1 file2
     # file1 和 file2 是同一个文件：两个名字
     # 绑定到同一个 i-node 上
     ./file1
```

再次调用 `./file1` 会打印出不同的结果，而名字 `file1` 和 `file2` 仍然关联着同一个 i-node。也就是说，名字 `file1` 和 `file2` 可以互换使用。

== 自由变量的改名

`define-closure` 的第二种实现得把 lambda 形式中某个自由变量的所有出现都改名。

第一次尝试的解法：

```scheme
     (defmacro define-closure (name bindings body)
       (let
          ((vars-in-bindings (map car bindings))
           (new-names (map (lambda (x) (gentemp)) bindings))
           (renamer (gentemp))
          )
       `(begin
          ,@(map (lambda (binding new-var)
                   `(define ,new-var ,@(cdr binding)))
               bindings new-names)
           (define-syntax ,renamer
               (syntax-rules ()
                 ((,renamer ,@vars-in-bindings)
                  ,body)))
             (define ,name (,renamer ,@new-names)))))
```

没错，这是一个展开成新式宏的老式宏。新式宏的唯一用途，是把 `body` 中 `old-var` 的每一处出现都换成 `new-var`。这个改名宏自己的名字也是“隐藏”的，以免发生名字冲突。效果好极了：

```
     scm --version
       scm 5d2
     scm -r5 -r4
     ==> ... enter the macro above  ...
     ==>(define-closure counter ((n 0)) (lambda () (set! n (+ 1 n)) n))
     counter
     ==>counter
     #<CLOSURE #f #@lambda (set! scm:G1 (+ 1 scm:G1)) scm:G1>
```

可以看到，闭包体中 `n` 的所有出现都换成了 `scm:G1`，一个“隐藏的”标识符。

可惜这个改名器太卖力了。它确实把 `old-var` 的#emph[每一处]出现都换成了 `new-var`。`new-var` 造得独一无二，不会与任何现有的或将来的变量名冲突。因此，即便 `old-var` 后来又被绑定，把 `old-var` 换成 `new-var` 也总是安全的，例如：

```scheme
     (lambda () (set! old-var (+ 1 old-var))
       ((lambda (old-var) (+ old-var old-var)) old-var) )
```

然而，即便 `old-var` 被引用（quote）了，改名宏也照换不误。这个特性似乎不太可取。于是我们只好硬着头皮自己做代换。写出来的 `rename` 过程短得出奇：

```scheme
     (define-macro (define-closure name bindings body)
        ; 给定表 ((old-var . new-var) ...) 和一个表示
        ; Scheme 表达式的数据结构，把 old-var 的每一处出现
        ; 都换成 new-var，除非 old-var 被引用，或者
        ; 用作 case 形式中的选择符号。
       (define (rename alist expr)
       (cond
         ((null? expr) expr)
         ((symbol? expr)
             (cond ((assq expr alist) => cdr) (else expr)))
         ((and (pair? expr) (eq? 'quote (car expr)))
          expr)
         ((and (pair? expr) (eq? 'case (car expr)))
            (cons 'case (cons (rename alist (cadr expr))
             (map (lambda (one-case)
                (cons (car one-case) (rename alist (cdr one-case))))
              (cddr expr)))))
         ((pair? expr)
            (cons (rename alist (car expr)) (rename alist (cdr expr))))
         (else expr)))
       (let
          ((vars-in-bindings (map car bindings))
           (new-names (map (lambda (x) (gensym)) bindings))
          )
       `(begin
          ,@(map (lambda (binding new-var)
                   `(define ,new-var ,@(cdr binding)))
               bindings new-names)
          (define ,name
             ,(rename (map cons vars-in-bindings new-names) body)))
     ))
```

`rename` 过程不处理准引用（quasiquote），不过这很容易加上。

```scheme
     ; Gambit-C 3.0
     (pp
       (lambda ()
         (let ((x 0))
           (define-closure fib-counter ((v2 1) (v1 1))
             (lambda ()
               (let ((v (+ v2 v1)))
                 (set! v2 v1)
                 (set! v1 v)
                 (case v1    ; 这个刻意造出来的形式只是为了验证对 'case' 的处理
                     ((v1) (dummy dummy dummy))
                     (else (list 'v1 v1 'v2 v2 'v v))))))
             (let* ((r1 (fib-counter)) (r2 (fib-counter)) (r3 (fib-counter)))
             (list r1 r2 r3)))))
     ==>
     (lambda ()
       (let ((x 0))
         (letrec ((g0 1)
                  (g1 1)
                  (fib-counter
                    (lambda ()
                      (let ((v (+ g0 g1)))
                        (set! g0 g1)
                        (set! g1 v)
                        (case g1
                          ((v1) (dummy dummy dummy))
                          (else (list 'v1 g1 'v2 g0 'v v)))))))
           (let ((r1 (fib-counter)))
             (let ((r2 (fib-counter)))
               (let ((r3 (fib-counter))) (list r1 r2 r3)))))))
```

可以看到，`v1` 和 `v2` 确实换成了“隐藏的名字”，只有显式或隐式引用的地方除外。我们还看到，Gambit 的预编译器把内部 `define` 变成了 `letrec`，把 `let*` 变成了层层嵌套的 `let`。这个 Fibonacci 计数器的行为符合预期：调用上面的 thunk，得到 \
`((v1 2 v2 1 v 2) (v1 3 v2 2 v 3) (v1 5 v2 3 v 5))`

=== 参考文献

本页汇编自 2000 年 8 月 17 日和 8 月 24 日贴在 comp.lang.scheme 新闻组上的三篇文章。整个讨论串可在 #link("http://www.deja.com/viewthread.xp?AN=661959036&search=thread&svcclass=dnyr&ST=PS&recnum=%3c8o39v4$b10$1@nereid.worldonline.nl%3e%231/1&group=comp.lang.scheme&frpage=viewthread.xp")[Deja.com] 上找到。

==== 文章的帖子头

```
From: oleg
Subject: Re: binding concepts
Date: 17 Aug 2000 00:00:00 GMT
Message-ID: <8nfl5g$gdk$1@nnrp1.deja.com>
References: <8ncemh$9sv$1@nereid.worldonline.nl> <8nfbjh$1qv$1@nereid.worldonline.nl>
X-Article-Creation-Date: Thu Aug 17 03:11:56 2000 GMT
Newsgroups: comp.lang.scheme
```

```
From: oleg
Subject: Re: bindings, still confused
Date: 24 Aug 2000 00:00:00 GMT
Message-ID: <8o1pm5$t7t$1@nnrp1.deja.com>
References: <8nq2qf$7e$1@nereid.worldonline.nl>
X-Article-Creation-Date: Thu Aug 24 00:19:33 2000 GMT
Newsgroups: comp.lang.scheme
```

```
From: oleg
Subject: Re: bindings, still confused
Date: 24 Aug 2000 00:00:00 GMT
Message-ID: <8o4737$mgl$1@nnrp1.deja.com>
References: <8nq2qf$7e$1@nereid.worldonline.nl> <8o1pm5$t7t$1@nnrp1.deja.com>
X-Article-Creation-Date: Thu Aug 24 22:20:36 2000 GMT
Newsgroups: comp.lang.scheme
```
