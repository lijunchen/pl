#import "../common.typ": *

= 用 Y 覆盖自应用 <oleg-overriding-selfapplication>

#note[原文：#link("https://okmij.org/ftp/Computation/overriding-selfapplication.html")[Y overriding self-application]，作者最后更新于 2004 年 8 月 1 日。]

显式地使用不动点组合子，不只有理论上的意义。用显式的 `Y` 写递归，我们就有机会在以后覆盖自应用，比如透明地加入记忆化。论文［McAdam］就演示了这一点。本页展示一种类似的技术——不过用的是 Scheme，不动点组合子也不一样。本页根据一份 2000 年 3 月写成、未发表的手稿整理而成——与 McAdam 那篇论文大致同时。

用 OOP 的行话来说，显式地使用不动点组合子，就能“扩展”一个函数，或者说给它“派生子类”，并“覆盖”其中的自应用。

本页使用不动点组合子 U［U-comb］，定义如下：

```scheme
(define (U f) (f f))
```

我们的贯穿例子是一向好用的 Fibonacci 函数。更有意思、更实用的例子见［staged-memo］。由于要显式地使用不动点组合子，我们把 Fibonacci 函数写得稍有不同：引入一个额外的参数 `f`，意为“自身”。每当想递归地应用 `fib-nr`，我们就改写成 `(f f)`。这样，函数体中就完全没有显式地提到 `fib-nr`。因此，下面的代码显然不是递归的。

```scheme
(define (fib-nr f)
  (lambda (n)
    (if (< n 2) 1 (+ ((f f) (- n 1)) ((f f) (- n 2))))))
```

可以这样运行这个函数，比如求第 35 个 Fibonacci 数：

```scheme
((U fib-nr) 35) ;==> 14930352
```

运行时间为 31.35 秒（在 2GHz 的 Pentium 4 上用 Scheme48）。

现在我们引入一个更一般的不动点组合子：

```scheme
(define (UM myapply f)
  (define (g v)
    (lambda args (myapply (f v) args)))
  (f g))
```

它以函数 `myapply` 为参数。这个函数就像一个过滤器，夹在函数 `f` 的各次自应用之间。我们可以利用选择 `myapply` 的自由，比如#emph[透明地]插入记忆化。

```scheme
(define (make-memoizer)
  (let ((application-cache '()))
    (lambda (function args)
      (cond
        ((assoc args application-cache) => cdr)
        (else
          (let ((result (apply function args)))
            (set! application-cache
              (cons (cons args result) application-cache))
            result))))))
```

现在，`((UM (make-memoizer) fib-nr) 35)` 给出同样的结果 14930352，用时不到 0.01 秒。函数 `fib_nr` 一点也不用改。

用 OOP 的行话来说，我们从一个函数“继承”，并“覆盖”了它的自应用。顺便一提，基于对象的程序设计与 Y 之间有着深刻的联系：给定一个状态变换函数

```haskell
transform:: State -> Message -> State
```

类型为递归类型 `Object = Message -> Object` 的对象，就是下面这个不动点：

```haskell
((Y (\self state msg -> self (transform state msg)) init-state)
```

论文［staged-memo］描述了一种类似的技术，用来把动态规划算法和 FFT 分阶段。那里的不动点组合子用在单子的背景下，所用的单子是状态加 CPS 单子。状态就是记忆化表，它帮助我们在生成的特化代码中避免代码重复。

== 参考文献

［LTU-message］Y in Practical Programs. \
#link("http://lambda-the-ultimate.org/classic/message5463.html") \
发到 Lambda-the-Ultimate 列表上的一则消息，发表于格林尼治时间 2002 年 12 月 31 日（星期二）07:02:20

［McAdam］Bruce McAdam. Y in Practical Programs. 在 FICS 2001 上报告的扩展摘要。 \
#link("http://www.scms.rgu.ac.uk/staff/bjm/doc/#fics2001")

［staged-memo］A Methodology for Generating Verified Combinatorial Circuits. \
与 Kedar N. Swadi 和 Walid Taha 的合作研究。 \
将发表于 Proc. of EMSOFT'04, the Fourth ACM International Conference on Embedded Software, September 27–29, 2004, Pisa, Italy. \
#link("http://www.cs.rice.edu/~taha/publications/conference/emsoft04.pdf")

［U-comb］#link("https://okmij.org/ftp/Computation/fixed-point-combinators.html")[Fixed-point combinators other than Y]（已收入本文集的《不动点组合子的多副面孔》，见其中“自应用与递归：U 组合子”一节）
