#import "../common.typ": *

= 作为函数的 if：Scheme 与 Python <oleg-if-function>

#note[原文：#link("https://okmij.org/ftp/Scheme/if-function.txt")['if' as a \_function\_, in Scheme and Python]，1999 年 8 月 19 日发布在新闻组 comp.lang.functional、comp.lang.scheme 和 comp.lang.python 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#if-function")[IF as a pure function]（已收入本文集的《Scheme 小小奇趣》）。]

在大多数语言中，`if` 都有特殊的地位：它是语句，或者是特殊的语法形式。人们不禁会问，`if` 能不能是普通函数？这个问题对 Python 尤其有意义，因为 Python 没有条件表达式（即 C 中的三元 `?:` 运算符）#footnote[译注　Python 从 2006 年的 2.5 版起有了条件表达式 `x if c else y`。]。只要能设法推迟对“分支”参数的求值，IF #emph[可以]是普通函数。Haskell 之类的惰性语言从不急于对函数调用的参数求值；在这些语言中，IF 确实与其他函数没有两样。在急切的、按值调用的语言中，推迟求值就得明确写出来。

例如，在 Scheme 中：

```scheme
(define (my-if condition then-branch else-branch)
   ((or (and condition then-branch) else-branch)))
```

约定这个函数的分支参数都要包在 lambda 表达式里（即写成 thunk）：

```scheme
(my-if (> 2 0) (lambda () (+ 2 3)) (lambda () (/ 1 0)))
(my-if (pair? x) (lambda () (car x)) (lambda () #f))
```

顺便说一句，上面 `my-if` 的定义中，`and` 和 `or` 也可以是普通函数，不必是特殊形式。为了看得更清楚，我把 `my-if` 改写成

```scheme
(define (my-if condition then-branch else-branch)
   ((cdr (assq (eq? condition #f)
        (list (cons #t else-branch) (cons #f then-branch))))))
```

这个定义是#emph[纯]函数式的：`my-if` 只由普通函数构成，不含任何特殊形式。

令人惊奇的是，同样的技巧可以#emph[原样]搬到 Python。在这门语言中，“if 函数”就不只有学术意义了，因为 Python 的 `if` 语句不是表达式（即不产生值），又没有三元 `?:` 运算符。不过，下面的表达式可以弥补：

```python
x = eval((lambda: exp1, lambda: exp2)[not condition].func_code,vars())
```

它等价于

```python
if condition: x = exp1
else: x = exp2
```

无论 `condition` 是什么对象或产生什么对象，`not condition` 总是 0 或 1；当且仅当 `condition` 求值为“假对象”时，它的值为 1。与 Scheme 的 `my-if` 函数一样，上面的 Python 表达式也是纯函数式的，不含 `or` 之类的短路运算符。这个“if”表达式看起来如此复杂，是因为 Python 缺乏真正的词法作用域。不过，可以通过默认参数把个别局部绑定引入嵌套函数。上面那个使用 `eval` 的技巧，是模拟嵌套的词法或动态作用域的一种更通用的做法。`eval` 函数的开销应该不大，因为传给它的是已经编译好的表达式（代码对象）。在这里，`eval` 的作用就是一种推广了的函数调用。

下面是一个更复杂的真实例子：

```python
   http.putrequest('POST',
     eval((lambda: "http://%s:%d%s" % (remote_host, remote_port,
server_url),
           lambda:  server_url)[not proxy_name].func_code,vars())
```

在这个例子中，条件表达式省去了一个临时变量，否则就得分配这个变量并给它赋值。条件表达式有助于减少对命名空间的污染。
