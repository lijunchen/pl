#import "../common.typ": *

= 并发的与可串行化的计算 <oleg-serialization>

#note[原文：#link("https://okmij.org/ftp/Computation/serialization.html")[Concurrent and serializable computations]，作者最后更新于 2000 年 4 月 7 日。]

== 兼论函数参数与函数体的求值顺序

可串行化与并发这两个概念乍一看是矛盾的：一个似乎排斥另一个。本文旨在弄清楚，真正并发运行的进程何时是可串行化的。起因是下面这段话，它描述了每个合乎规范的 Scheme 系统中参数的求值顺序（R5RS 第 4.1.3 节）：

#quote(block: true)[
注：与 Lisp 的其他方言不同，求值顺序是未规定的，而且算子表达式和运算数表达式总是用同样的求值规则求值。

注：虽然求值顺序在其他方面未作规定，但算子表达式和运算数表达式的任何并发求值的效果，都被约束为与某种顺序求值的次序一致。每次过程调用都可以选择不同的求值顺序。
]

看起来，第一条注允许并行地对参数表达式求值，而第二条注似乎又坚持求值要顺序进行。

我们以两个进程 P1 和 P2 为例。

=== 例 Ex1

两个进程要进行如下计算：

#table(
  columns: 2,
  stroke: none,
  [P1：], [P2：],
  [`(load (r 0) (constant 1))` \ `(store (r 0) (location 'A))`],
  [`(load (r 0) (constant 2))` \ `(store (r 0) (location 'B))`],
)

这些例子中我们使用某种“可移植的”汇编。`(r n)` 表示寄存器 `n`，它是一个“进程局部变量”，是进程上下文的一部分。P1 中的 `(r 0)` 与 P2 中的 `(r 0)` 毫无关系。`(location sym)` 表示共享内存中的位置。我们假定 load、store 等操作是原子的。进程只能在一个操作完成之后、另一个操作开始之前被中断（并被迫让出 CPU）。#emph[决不会]出现比如 load 操作只执行了一半，即只装载了一个值的部分位的情况。老式 CPU 确实都只在 ALU 完成工作时才检查中断。较新的 CPU 要复杂得多，但它们也力图给人同样的印象。

执行 P1 和 P2 可以有两种顺序调度，列在下表中。表中还给出了一种并行调度：

#table(
  columns: 3,
  [*调度*], [*操作*], [*结果*],
  [顺序 SS1], [P1 `then` P2], [`'((A 1) (B 2))`],
  [顺序 SS2], [P2 `then` P1], [`'((A 1) (B 2))`],
  [并行 PS1], [`P1::load, P2::load, P2::store, P1::store`], [`'((A 1) (B 2))`],
)

容易看出，任何其他的并行调度都给出同样的结果。不论对共享内存的 load 和 store 的次序如何，结果总是与 SS1 的相同。

=== 例 Ex2

两个进程要执行：

#table(
  columns: 2,
  stroke: none,
  [P1：], [P2：],
  [`(load (r 0) (constant 1))` \ `(store (r 0) (location 'A))`],
  [`(load (r 0) (constant 2))` \ `(store (r 0) (location 'A))`],
)

#table(
  columns: 3,
  [*调度*], [*操作*], [*结果*],
  [顺序 SS1], [P1 `then` P2], [`'((A 2))`],
  [顺序 SS2], [P2 `then` P1], [`'((A 1))`],
  [并行 PS1], [`P1::load, P2::load, P2::store, P1::store`], [`'((A 1))`],
  [并行 PS2], [`P1::load, P2::load, P1::store, P2::store`], [`'((A 2))`],
)

显然，任何其他并行调度给出的结果，不是 SS1 的结果，就是 SS2 的结果。在这个例子中，对每个并行调度，都存在一个给出相同结果的顺序调度。

=== 例 Ex3

#table(
  columns: 2,
  stroke: none,
  [P1：], [P2：],
  [`(load (r 0) (location 'A))` \ `(add (r 0) (constant 1))` \ `(store (r 0) (location 'A))`],
  [`(load (r 0) (constant 2))` \ `(store (r 0) (location 'A))`],
)

原来的存储：`'((A 0))`

#table(
  columns: 3,
  [*调度*], [*操作*], [*结果*],
  [顺序 SS1], [P1 `then` P2], [`'((A 2))`],
  [顺序 SS2], [P2 `then` P1], [`'((A 3))`],
  [并行 PS1], [`P1::load, P1::add, P2::load, P1::store, P2::store`], [`'((A 2))`],
  [并行 PS2], [`P1::load, P1::add, P2::load, P2::store, P1::store`], [`'((A 1))`],
)

PS1 给出的结果与顺序调度 SS1 相同，而 PS2 产生的结果是任何顺序调度都无法产生的。R5RS 第 4.1.3 节明确禁止这种调度。但 PS1 是允许的——所以函数调用中的参数表达式终究#emph[可以]并行求值。

像 Ex2 中 {P1, P2} 这样的计算称为#emph[可串行化的]：不论如何并发地运行这些进程，总有办法在单个 CPU 上顺序执行这些进程而得到同样的最终结果。像 Ex3 中那样的计算是不可串行化的：存在一个并行调度，其最终结果是任何顺序计算都无法得到的。例如在数据库中，不可串行化的事务被视为大恶，肇事者要被当众鞭笞（或者说理应如此）。

可以在 P1 和 P2::`store` 周围定义一个#emph[临界区]，使例 Ex3 成为可串行化的。这个例子仍将允许一定程度的并发：P2::`load` 可以与 P1::`load` 并行运行，但之后 P2 必须等待 P1 完成。

Jeffrey Ullman 的《Principles of Database Systems》（第 2 版，1982 年）第 11.1 章“并发的基本概念”非常详细地讨论了这些问题。这本书的出色之处不止一端。它现在已经出了第 3 版。

=== 参数表达式的求值顺序

例 1 到例 3 应当有助于理解本页开头所引的 R5RS 那段话。不过，必须区分

- 一个参数表达式与另一个参数表达式之间的求值顺序，
- 函数体的求值与参数表达式的计算之间的顺序

假定

```scheme
    (define (adder x)
      (lambda (y z) (+ x y z)))
```

考虑下面的表达式：\
`((adder 3) (- 4 5) (* 4 5))`

要得到最终结果，我们必须进行四次求值：

```
    Ev#1: (adder 3) ==> (lambda (y z) (+ 3 y z))
    Ev#2: (- 4 5) ==> -1
    Ev#3: (* 4 5) ==> 20
    Ev#4: applying the result of Ev#1 to the results of Ev#2 and Ev#3:
            (apply (lambda (y z) (+ 3 y z)) -1 20) ==> 22
```

按照 R5RS，`Ev#1`、`Ev#2` 和 `Ev#3` 可以按任何顺序进行：例如 `Ev#1 - Ev#2 - Ev#3`，或 `Ev#3 - Ev#2 - Ev#1`。这个顺序甚至可以在同一过程的一次调用与另一次调用之间改变。而且，`Ev#1`、`Ev#2` 和 `Ev#3` 还可以并行进行（有并发运行的多个 CPU 的话，就在这些 CPU 上并行）——只要它们是可串行化的：即存在一个给出相同最终结果的顺序调度。

无论如何，`Ev#4` #emph[只能]在 `Ev#1`、`Ev#2` 和 `Ev#3` 全部完成之后才开始。这是 Scheme 严格的、按值调用的语义所要求的：过程体只有在它的所有参数都产生了值之后才求值。如果某个参数的求值永不结束，过程体就永远没有机会运行——即使过程并不需要那个参数的值。

注意，Scheme 实际上还有其他求值器，其中有些具有非严格的语义。例证见“#link("https://okmij.org/ftp/Scheme/misc.html#bottom-terms")[Four evaluators of CL/Scheme and their `bottom` terms]（已收入本文集的《Scheme 小小奇趣》）”。

本页汇编了 2000 年 1 月 5 日和 1 月 8 日发在 comp.lang.scheme 新闻组上的两篇文章。

=== 文章的投稿信头

```
    From: oleg
    Message-ID: <856bda$quc$1@nnrp1.deja.com>
    Subject: Concurrent and serializable computations [Re: Order of evaluations of arguments...]
    Date: Sat, 08 Jan 2000 03:37:15 GMT
    Newsgroups: comp.lang.scheme
    X-Article-Creation-Date: Sat Jan 08 03:37:15 2000 GMT

    From: oleg
    Message-Id: <84u6ua$t7q$1@nnrp1.deja.com>
    Subject: Order of evaluations of arguments and bodies [Re: question about Scheme standards and SRFI process
    Date: Wed, 05 Jan 2000 01:31:54 GMT
    Newsgroups: comp.lang.scheme
    References: <RT5hONljzGn0S30mwmVXTGmMOBES@personalnews.de.uu.net> <B48A883C9668315CC0@0.0.0.0> <946211855.7638.0.nnrp-14.9e987a3c@news.demon.co.uk> <B491ADFC96683F4844@hearsay.demon.co.uk> <946643419.27673.0.nnrp-01.9e987a3c@news.demon.co.uk>
    X-Article-Creation-Date: Wed Jan 05 01:31:54 2000 GMT
```
