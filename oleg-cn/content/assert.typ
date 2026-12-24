#import "../common.typ": *

= 一个好用的 assert 宏 <oleg-assert>

#note[原文：#link("https://okmij.org/ftp/Scheme/assert.txt")[A good assert macro]，2001 年 9 月 23 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/util.html#assert")[An assert macro with informative reports on failure]（已收入本文集的《Scheme 实用函数》）。]

本文介绍怎样设计和实现#emph[可移植的] `assert` 宏，它报告的信息更详细。断言失败时打印的消息，除其他内容外，还会显示断言条件中用到的、令人感兴趣的变量的绑定。程序员也可以指定当时要打印的任何字符串或其他表达式。失败之后进入 REPL 或调试器，看起来也许是信息最丰富的办法。但它过于笨重，妨碍自动（回归）测试，而且依赖于平台。本文讨论的 `assert` 宏则信息丰富、轻便、可移植。我在 Gambit、Bigloo、SCM 和 MIT Scheme 这四个系统上测试过它。它在这些各不相同的系统上都能工作，所以有把握在更多的平台上也能工作。`assert` 宏必须用低级宏系统来实现，实现一节会说明理由。

`assert` 宏的目的，是检查程序在某一点的运行时状态是否符合我们的预期。例如，我们可以预期，调用阶乘函数时传给它的是非负整数。如果我们的实现是正确的，就可以预期结果是正整数。

如果实际情况不符合预期，就会以某种方式提醒用户或程序员。往往可以通过编译器标志、编译指示或类似的机制来打开或关闭断言检查。在 Bigloo 中，断言检查默认是关闭的。我永远无法理解这样的策略。这就好比只在学车的时候系安全带，学会之后反而不系了。

我很想把 `assert` 宏与类型系统作一番比较，特别是与配合非穷尽模式匹配使用的静态类型系统比较，不过还是算了，那不是本文的主题。

函数的入口和出口尤其适合放置断言。入口处的断言确保调用函数时传给它的是它真正能处理的参数。出口处的断言则让我们更加确信函数的代码写得正确。这些位置上的断言，实质上检查的是函数的前置条件和后置条件。这种做法与契约式设计有关，那又是一个马蜂窝，暂时还是别去捅它。

== 各种系统中的断言检查

`assert` 的基本形式是：

```scheme
assert condition
```

我们对程序状态的预期编码为“条件”，即一个预期会得到非 `#f` 结果的表达式。`assert` 形式对条件求值，并检查其结果。如果条件成立，`assert` 形式就相当于一个空表达式。如果条件求值为 `#f`，就发出错误信号。错误消息指出哪个条件不成立，或许还指出 `assert` 语句在源代码中的位置。消息打印在标准错误上。上述四个 Scheme 系统都有标准错误流的概念，不过各不相同。我们的断言宏不在乎这一点，照样工作。

稍微复杂一点的形式：

```scheme
assert condition condition ...
```

如果给出了几个条件，它们隐含地用 AND 连接。

Bigloo 的 `assert` 形式更先进，也更有帮助。其错误消息会显示失败处的一些绑定：

```scheme
assert (var ...) s-expression
```

“如果表达式 EXP 求值的结果不是 `#t`，就发出错误信号，并在一个把 VAR... 绑定到各自当前值的环境中启动解释器。”

== 一个更好的 assert 宏

```scheme
语法： assert ?expr ?expr ... [report: ?r-exp ...]
```

如果 `(and ?expr ?expr ...)` 求值的结果不是 `#f`，那么结果就是该表达式的值。

如果 `(and ?expr ?expr ...)` 求值为 `#f`，就报告错误。错误消息会显示不成立的表达式，以及选定的变量（或一般的表达式）的值。用户可以显式地指定断言失败时要打印哪些表达式的值，即跟在标识符 `report:` 后面的 `?r-exp`。标识符 `report:` 是普通的符号，只不过名字恰好以冒号结尾。

通常 `?r-exp` 是变量或字符串常量；一般地说，它可以是任意表达式。如果用户没有指定 `?r-exp`，断言失败时就打印 `?expr` 中引用的、令人感兴趣的变量的值。

== 例子

```scheme
(let ((n (begin (display "Enter a positive integer:")
                (newline) (read))))
  (assert (integer? n) (> n 0)
          report: "Domain error" n
                  "You should've entered a positive value" #\!)
  (fact n))
```

如果运行这个例子，并在提示处输入 -1，就会看到

```
failed assertion: ((integer? n) (> n 0))
Domain error
n: -1
You should've entered a positive value!
*** ERROR IN (stdin)@3.5 -- assertion failure
```

不过，不必给用户写一首诗。更简单的断言

```scheme
(let ((n (begin (display "Enter a positive integer:")
                (newline) (read))))
  (assert (integer? n) (> n 0))
  (fact n))
```

效果也一样好。在同样的情形下，它会打印：

```
failed assertion: ((integer? n) (> n 0))
bindings
n: -1
*** ERROR IN (stdin)@10.5 -- assertion failure
```

`assert` 在回归测试中尤其有用。SSAX XML 解析器的代码中有大量内建的回归测试，形式都是

```scheme
(let ((expected expected-result)
      (computed (computation)))
   (assert (equal? expected computed)))
```

在开发 SSAX 的过程中，这些测试大有用处。

== 实现

`assert` 宏必须用低级（又名 Lisp 式）宏来实现。要确定表达式中令人感兴趣的变量的集合，所需的算法无法用高级（又名 R5RS）宏来实现。表达式中令人感兴趣的变量，是指用作某个函数的参数的变量。例如，在表达式 `(if (zero? x) 0 (/ y x))` 中，变量 `x` 和 `y` 令人感兴趣，而 `zero?` 和 `/` 则不然，打印后两者的值没有多大意义。

要确定令人感兴趣的变量的集合，就需要检查形式中的一个对象是不是#emph[一个]标识符。R5RS 宏做不到这一点。#footnote[译注　作者两年后发现这其实可以做到，见本文集的《怎样用 syntax-rules 写出 symbol?》。]就此而言，高级宏与低级宏的区别类似于 `case` 与 `cond` 的区别。`case` 可以根据#emph[某些]符号、数或字符分支：

```scheme
(case x
  ((sym) on-symbol-sym)
  ((1 2) on-numbers-1-2)
  (else ...))
```

`cond` 则可以根据#emph[任何、所有]符号、数等等分支。

```scheme
(cond
  ((symbol? x) on-any-symbol)
  ((number? x) on-any-number)
  (else ...))
```

确定令人感兴趣的变量的集合，会遇到一个明显的障碍：怎样处理特殊形式，尤其是用户定义的特殊形式？形式 `(x y (+ z 1))` 看起来像一个应用，标识符 `y` 和 `z` 似乎表示令人感兴趣的变量。但是，如果 `x` 是特殊形式，同样的标识符 `y` 和 `z` 就不一定表示任何变量。而且，特殊形式还可能引入新的变量（从特殊形式的调用中看不出它们的名字）。`assert` 宏本身就是麻烦的特殊形式的一个例子：在 `(assert condition report: x)` 中，符号 `report:` 在某些 Scheme 系统上看起来可能像变量，其实不是。

有一种解决办法是把聪明劲使出三分之二。有些 Scheme 系统有形式 `macroexpand`，其作用正如其名。在断言条件中搜索自由变量之前，先对条件作宏展开，这样就只剩下原语特殊形式，它们数量少，而且已知。只要系统提供了 `macroexpand`，我们就采用这种做法。对于用户定义的特殊形式，我们也可以什么都不做，因为 `assert` 宏允许用户显式地指定要打印的绑定。我们对断言表达式的分析不必精确：就算漏掉了该打印的变量，或者多出了不相干的变量，用户也很容易纠正错误，显式地指定要打印什么。

== 代码

#link("https://okmij.org/ftp/Scheme/myenv.scm")

以及同一目录中的 `myenv-scm.scm`、`myenv-mit.scm` 和 `myenv-bigloo.scm`。验证代码对所有系统其实都是同一份：

#link("https://okmij.org/ftp/Scheme/vmyenv.scm")
