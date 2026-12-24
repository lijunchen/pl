#import "../common.typ": *

= 把多值看作效应 <oleg-multiple-values-effect>

#note[原文：#link("https://okmij.org/ftp/Scheme/multiple-values-effect.txt")[Multiple values as an effect]，2003 年 10 月 21 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#multiple-value-effect")[Multiple values as an effect. Monadic reflection and reification]（已收入本文集的《Scheme 小小奇趣》）。]

多值已有四十年的历史［1］。本新闻组最近的讨论表明，Scheme 的多值让人相当烦恼。发帖的人经常提到多值的一个令人不安的特点：它们看来是二等的。的确，函数 `values` 的参数个数不是一个时，其结果不能绑定到变量，不能存放在数据结构中，也不能传给 `call-with-values` 以外的函数。

我认为，有一种看待多值的方式，或许不那么令人困惑和不安。多值就是一种计算上的#emph[异常]。调用函数 `values` 时，如果参数多于或少于一个，函数根本就不返回，而是抛出异常。我们可以定义如下的翻译，把 R5RS Scheme 翻译成没有多值但有 SRFI-12 异常［2］的 Scheme：

```scheme
(define (values . args)
  (if (= 1 (length args)) (car args)
    (abort (make-property-condition '*MV* 'mvalues args))))
```

大多数非尾位置的表达式（包括所有参数表达式）都要包在形式 `single` 中：

```scheme
(define-syntax single
  (syntax-rules ()
    ((single exp)
      (handle-exceptions
        exc
        (if ((condition-predicate '*MV*) exc)
          (abort (make-property-condition 'exn ; 运行时错误
                   'message
                   "multiple values for a single-value continuation"))
          (abort exc))                         ; 重新抛出
        exp))))
```

尾表达式不包起来：它们把尾调用的值和效应向上传播。函数 `call-with-values` 的实现如下：

```scheme
(define (call-with-values producer consumer)
  (apply consumer
    (handle-exceptions
      exc
      (if ((condition-predicate '*MV*) exc)
        ((condition-property-accessor '*MV* 'mvalues) exc)
        (abort exc)                     ; 重新抛出
        )
      (list (producer)))))
```

只有在这里，参数表达式 `(producer)` 没有包在 `single` 中。

下面是测试。第一个是 R5RS 中 `call-with-values` 的例子，显示数 5。

```scheme
(display
  (single
    (call-with-values
      (single (lambda () ((single values)
                           (single 4) (single 5))))
      (single (lambda (a b) (single b))))))
(newline)

; R5RS 中 call-with-values 的另一个例子。显示 -1
(display (single (call-with-values (single *) (single -))))
(newline)

; 异常的传播。代码打印 42
(define (my-apply-2 fn arg1 arg2)
        ; 尾调用：不把 (fn arg1 arg2) 包在 single 中
  ((single fn) (single arg1) (single arg2)))

(display
  (single
    (call-with-values
      (single           ; 异常在 my-apply-2 内部产生
        (lambda () ((single my-apply-2)
                     (single values) (single 43) (single 1))))
      (single -))))
(newline)
```

可以看到，出现在单值上下文中的每个表达式都包在形式 `single` 中。这个形式捕获 `*MV*` 异常，把它们作为运行时错误重新抛出，这种操作在 Java 中好像叫作“链接”（chaining）。只有函数 `call-with-values` 真正处理 `*MV*` 异常。

不足为奇，R5RS 第 7.2 节中 Scheme 的指称语义也采取类似的观点：许多 continuation（特别是参数表达式、`if` 的测试、`set!` 的值的 continuation）都用辅助函数 `single` 标记为只接受单个值。

把多值看作异常，也使常见扩展的设计选择变得清楚。例如，可以规范化表达式，把

```scheme
(single ((single exp1) (single exp2) (single exp3)))
```

转换成

```scheme
(single (exp1 exp2 exp3))
```

从而减少检查异常的次数。另一方面，也可以改动形式 `single`，让它从 `*MV*` 异常中取出第一个值（如果没有值，就取 `#f`），忽略其余的值。这样，就多值而言，Scheme 就更接近 CL 了。

现在来看多值的二等性质。在我们的解释中，把 `values` 应用于多于或少于一个参数时，它不产生值，而是执行计算效应。和任何效应一样，我们不能轻易地把它存放在数据结构中或传给函数。但是，可以把效应转换成它的指称，即一个纯的值。这个值是一等的，可以存放在数据结构中，也可以传给函数、从函数返回。还可以把效应的指称变回效应本身，也就是执行所指称的效应。第一种操作，即从效应到其指称，称为（单子的）具体化（reification）；反过来就是（单子的）反射（reflection）。Scheme 有构造这样一对具体化与反射的工具，即 `delay` 和 `force`。的确，`(delay exp)` 是一等的值，指称 `exp` 中可能潜藏的任何效应；过程 `force` 强制 promise，促使效应得到执行。可惜，如果 `exp` 返回多于或少于一个值，R5RS 就没有规定 `(delay exp)` 的行为。幸好，R5RS 还给了我们另一种工具，可以为多值效应构造一对反射与具体化。先定义一个记录（SRFI-9）`mv-record`，作为效应的指称：

```scheme
(define-record-type mv-record (make-mv-record val)
  mv-record?
  (val mv-record-val)
)

; 把可能带有效应的表达式 exp 具体化为纯的值
(define-syntax mv-reify
  (syntax-rules ()
    ((mv-reify exp)
      (call-with-values (lambda () exp)
        (lambda vals (if (= 1 (length vals)) (car vals)
                       (make-mv-record vals)))))))

; 如果 arg 的值指称多值效应，就执行它，
; 也就是抛出 *MV* 异常
(define (mv-reflect arg)
  (if (mv-record? arg) (apply values (mv-record-val arg)) arg))
```

类型不是 `mv-record` 的表达式，表示纯的（没有多值效应的）计算。对这样的类型，`mv-reify` 就是恒等。类型为 `mv-record` 的值是一等的值，因此可以存放在数据结构中，绑定到变量，传给函数。把 `mv-reflect` 应用于类型为 `mv-record` 的值，就抛出 `*MV*` 异常，从而执行效应。不难看出，具体化与反射在各自的论域上的确互逆：“对于任何类型为 a 的（可能带有效应的）表达式 E 和任何类型为 Ta 的值 V”［3］

```
reify(reflect(V)) === V
reflect(reify(E)) === E
```

举个例子：

```scheme
(define (plus-minus x y) (values (+ x y) (- x y)))
(let ((x1 (mv-reify (plus-minus 21 3)))
      (x2 (mv-reify 7)))
  (display
    (list (+ x2 x2)
      (+ (mv-reflect x2) (mv-reflect x2))
      (call-with-values (lambda () (mv-reflect x1)) +)))
  (newline))
```

`x1` 和 `x2` 都绑定到值。`x2` 绑定到不是 `mv-record` 的值，对这样的值应用 `mv-reflect` 没有任何效应（双关是有意的）。而求值 `(mv-reflect x1)` 则抛出 `*MV*` 异常，它向上传播，最终被（本文开头定义的）`call-with-values` 捕获。

应当指出，这种对多值先具体化再反射的模式相当常见。例如，它出现在下面这个取自 Scheme48 源代码（文件 `scheme/rts/channel-port.scm`）的片段中：

```scheme
(define (call-with-output-file string proc)
  (let* ((port (open-output-file string))
         (results (call-with-values (lambda () (proc port))
                                    list)))
    (close-output-port port)
    (apply values results)))
```

`call-with-values` 把执行 `(proc port)` 的结果具体化，`(apply values results)` 反射这个值。这种反射模式，即 `(apply values results)`，在 Scheme48 的源代码中明明白白地出现了 25 次。

另一篇文章［4］说明，除以零、对空表取 `car` 等其他效应也可以具体化，从而当作值来处理。还应指出，（非信号的）NaN 也是具体化了的效应。

== 参考文献

［1］P. J. Landin. The next 700 programming languages. Comm. ACM, Volume 9, Issue 3 (1966), pp. 157-166. \
#link("http://www.acm.org/pubs/articles/journals/cacm/1966-9-3/p157-landin/p157-landin.pdf") \
这篇论文是在 1965 年 8 月报告的！它是必读之作。下面这段与本文有关：“把参数表当作表的特例。这样，三元函数的参数就可以由分支都是三项列举的条件表达式来提供，或者通过应用一个产生三元表的函数来提供。三项列举作为被定义者出现时，情形也类似。（在长度为一的表上，连 LISP 都在这里栽了跟头。）”另见论文讨论部分中 Abrahams 的提问。

［2］SRFI-12 有现成的实现，可用于 Bigloo 和 Gambit：#link("https://okmij.org/ftp/Scheme/util.html#srfi-12")（已收入本文集的《Scheme 实用函数》）

［3］Andrzej Filinski. Representing monads. In Conference Record of POPL '94: 21st ACM SIGPLAN-SIGACT Symposium on Principles of Programming Languages, Portland, Oregon, pages 446--457. \
#link("http://citeseer.nj.nec.com/filinski94representing.html")

［4］Re: multilambda implementation: recreational macrology challenge!（已收入本文集的《具体化的异常：给 (car '()) 加 1》） \
#link("http://google.com/groups?selm=7eb8ac3e.0206101216.1eb26713%40posting.google.com")
