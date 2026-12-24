#import "../common.typ": *

= 在自定义环境中求值，以及为何不能依赖交互环境 <oleg-eval-in-env>

#note[原文：#link("https://okmij.org/ftp/Scheme/eval-in-env.txt")[Re: Eval and Define] 与 #link("https://okmij.org/ftp/Scheme/interaction-env-unreliable.txt")[Re: define-top-level-value]，分别于 2001 年 12 月 30 日和 2003 年 8 月 10 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#open-eval")[eval-uating open code]（已收入本文集的《Scheme 小小奇趣》）。]

== 不靠一等环境，也能增添绑定

Ray Dillinger 写道：

#quote(block: true)[我想用某种办法给环境增添绑定，再把这些环境存放在变量中，以便在后面的 `(eval)` 语句中用作环境说明符。]

你想做的事#emph[是]可以做到的，而且是以可移植的方式。代码不需要一等环境（只有少数 Scheme 系统才有），能在#emph[任何] R5RS 系统上工作。

基本的想法，All-in-one Petrofsky 的一封邮件中已经指出：必须求值#emph[封闭的]表达式。例如，假设你想先求值一组绑定

```scheme
(define foo bar)
(define quux zoo)
```

再求值

```scheme
(+ foo quux)
```

你需要做的，是求值

```scheme
(lambda (foo quux) (+ foo quux))
```

再把求值的结果应用于 `(list bar zoo)`。如果要求值的表达式是封闭的（也就是说，除了在 `r5rs-environment` 等环境中定义的变量之外，不含自由变量），环境就无关紧要了。

下面的例子把这个过程自动化。可以看到，只要用 `my-define` 代替 `define`，用 `my-eval` 代替 `eval`（并记得在适当的地方加引号）就行了［1］。甚至还能有“闭包”。这个例子能在 Gambit、Bigloo 和 SCM 上工作。

```scheme
; 我的环境：由序对 (NAME . VALUE) 组成的表
(define my-env '())

; 用新绑定扩展 my-env
(define (my-define name value)
  (cond
   ((assq name my-env) =>
    (lambda (binding)   ; name 已经定义过：更新它的值
      (set-cdr! binding value))) ; 的确，重复的 define 等价于 set!
   (else                ; 加入新的绑定
    (set! my-env
          (cons (cons name value)
                my-env)))))

; 在我的环境中对形式求值
; 切记给 form 加引号
; 我们把 form 翻译成
; (lambda (my-env 中的名字 ...) form)
; 对它求值，再给出相应的值来执行它

(define (my-eval form)
  (let*
      ((names (map car my-env)) ; 所有绑定的名字
       (values (map cdr my-env))
       (lambdaized-form
        (eval `(lambda ,names ,form)
              (scheme-report-environment 5)))
       )
    (apply lambdaized-form values)))

; 例子

(my-define 'add +)
(my-define 'foo 1)
(my-define 'incr    ; 创建闭包
           (my-eval '(lambda (x) (add x foo))))
(my-define 'foo 1000) ; 闭包应当保留 foo 原来的值
(my-define 'bar 2001)
(for-each display
   (list "Happy "
         (my-eval '(incr bar))
         " "
         (my-eval 'foo)
         " times!"
         #\newline))
```

［1］不言而喻，交给 `my-eval` 的表达式不应当试图变更绑定，即不应对先前定义的变量使用 `set!`。不过，变更值是可以的。因此，可以把

```scheme
(define foo 1)
(set! foo 2001)
(+ foo 1)
```

模拟为

```scheme
(my-define 'foo (list 1))
(my-eval '(set-car! foo 2001))
(display (my-eval '(+ 1 (car foo))))
```

也就是说，应当把所有可变数据装箱：许多 Scheme 系统隐式地做的事，我们得显式地做。

== 交互环境不可靠

Matthias Radestock 写道：

#quote(block: true)[
```scheme
(define-syntax define-top-level-value
   (syntax-rules ()
     ((_ name value)
      ((eval '(begin (define name #f)
                     (lambda (val) (set! name val)))
             (interaction-environment))
       value))))
```

“Jim 发布的解法是 PLT 专用的。与它不同，上面的代码在任何符合 R5RS、支持 `interaction-environment`、并能用 EVAL 求值定义的 Scheme 上都能工作。这样的 Scheme 有很多。”
]

对这种说法我有保留。支持 `interaction-environment` 和用 `eval` 求值定义，并不意味着上面的技术就管用。即使在同一个 Scheme 系统上，上面的代码也可能有不同的结果，取决于代码是编译的还是解释执行的。

R5RS 说：

#quote(block: true)[
［［可选过程］］`(interaction-environment)`

这个过程返回一个环境说明符，该环境含有由实现定义的绑定，通常是本报告所列绑定的超集。其意图是，这个过程返回实现对用户动态键入的表达式求值时所用的环境。
]

这段话丝毫没有说，`(interaction-environment)` 所表示的环境包括用户代码中的全部或任何绑定。R5RS 让实现自行决定，交互环境中包括哪些绑定。

来看下面的 Bigloo 代码（请忽略 `(module)` 表达式，它是编译所需的）：

```bash
/tmp> cat b.scm
(module aaa)
(define x 1)
(display (eval 'x (interaction-environment)))
(newline)

/tmp> bigloo -i b.scm # 解释执行
1
/tmp> bigloo b.scm # 编译代码
b.scm:
/tmp> ./a.out

*** ERROR:bigloo:eval:
Unbound variable -- x
```

下面是一个更隐蔽的例子：

```bash
/tmp> cat b.scm
(module aaa)
(define x 1)
(eval '(define x 2) (interaction-environment))
(display x)
(newline)
(display (eval 'x (interaction-environment)))
(newline)

/tmp> bigloo -i b.scm

File "b.scm", line 3, character 34:
#(eval '(define x 2) (interaction-environment))
#       ^
# *** WARNING:bigloo:eval

redefinition of variable -- x
2
2
```

这时，Bigloo 明确地警告说发生了重新定义。

我们来编译同样的代码：

```bash
/tmp> bigloo b.scm
b.scm:
/tmp> ./a.out
1
2
```

这里没有重新定义。可以看到，主程序中 `x` 的绑定与交互环境中 `x` 的绑定完全独立，而这完全符合 R5RS。在 Bigloo 中，如果想在编译代码与解释代码之间共享一个绑定，就必须在 `module` 语句中专门描述该绑定。而且，如果想在解释代码中变更该绑定，也必须在 `module` 语句中说明（这样编译器才会安排把绑定适当地装箱）。总之，要在用 `eval` 求值的代码与外部之间交换数据，唯一可靠的办法是显式地装箱，并且只求值封闭的表达式，如上一节所述。
