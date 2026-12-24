#import "../common.typ": *

= 重写中的抽象，或 lambda：终极模式宏 <oleg-rewriting-lambda>

#note[原文：#link("https://okmij.org/ftp/Computation/rewriting-rule-lambda.txt")[Re-writing abstractions, or Lambda: the ultimate pattern macro]，2001 年 12 月 16 日发布在新闻组 comp.lang.functional 和 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[Lambda-calculator as a R5RS macro]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

本文有个实用的目的：让人能更直观地为基于模式的重写系统编程。在从头部开始（head-first）的这类系统里，要用简单的重写规则搭出复杂的规则，绝非易事。大家熟悉的“函数调用”和函数复合这些惯用写法不大用得上，更不用说 fold 之类更高层的组合子了。

本文提出一个解决办法：continuation 传递风格（CPS）加上宏层面的 lambda。有了它，组合重写规则、使用高阶的规则组合子就都轻而易举。编写重写规则，也可以用传统的、人们早已透彻理解的应用式编程惯用法。这个办法的关键，是用一等的对象来指称将来要做的重写。

本文将用几个例子来演示这项技术，从实用的到怪异的都有。最复杂的例子是无类型 lambda 演算的正规序求值器，实现为一个 R5RS 宏。更实用的例子见较早的一篇文章［1］，它的目标是让重写系统（R5RS 宏）的程序设计更像一门手艺，而不是巫术。

这篇文章里有好几种 lambda：lambda 演算的 lambda、重写规则的 lambda，以及 Scheme 的 lambda。它们各由自己的求值器处理，看起来却相似。事实上，第一种和最后一种 lambda 形式完全相同。无论在哪种情形下，lambda 形式的作用都一样：#emph[指称]将来的一次带参数的求值。求值的方式各不相同，但推迟一个动作、把它的许诺当作一等对象传递，这个想法是普适的。

- R5RS 宏——从头部开始、基于模式的重写系统
- 为什么从头部开始、基于模式的重写系统这么难编程
- 宏 CPS 程序设计
- 写成 R5RS 宏的 lambda 演算器
- 相关工作
- 参考文献

== R5RS 宏——从头部开始、基于模式的重写系统

从头部开始、基于模式的重写系统，这里以 R5RS 宏为代表。R5RS 宏是 Scheme “正统”的宏机制，由 Revised5 Report on Scheme（R5RS）［2］定义。它们也叫高层宏、`define-syntax` 宏或卫生宏，以区别于 `defmacro` 机制。后者承自 Lisp。`defmacro` 的展开器就是 Scheme 求值器本身，所以 `defmacro` 实质上是在编译时运行的 Scheme 代码。

R5RS 宏系统则是一种完全不同的语言。它是基于模式匹配的重写系统。Scheme 求值器是按值调用的，R5RS 宏展开器则按正规序作归约，也就是最左优先。一步归约就是拿表达式与一组模式匹配，并用一个模板替换匹配上的表达式。没有什么能保证给定的表达式有正规形；即使有，也不保证宏展开器总能找到。

可以说，R5RS 宏系统或许更接近 Haskell（的类型检查器），而不是 Scheme。模式是线性的，匹配依据的是（深层）相等。可惜，R5RS 的模式不能带守卫或其他约束。另一方面，R5RS 的模式有一个特殊的 `...` 模式。此外，R5RS 宏是卫生的：

#quote(block: true)[出现在模板中、但既不是模式变量也不是标识符 `...` 的标识符，作为字面标识符插入到输出中。字面标识符若作为自由标识符插入，指的就是 `syntax-rules` 的这个实例所在之处，该标识符在作用域内的绑定；若作为受绑定的标识符插入，实际上就会改名，以防无意中捕获自由标识符。［4］]

本文把这种改名称作给标识符“着色”［3］。R5RS 宏系统的定义见［4］。

== 为什么从头部开始、基于模式的重写系统这么难编程

连“函数调用”这样基本的惯用写法，都无法直接用于我们的重写系统。fold 之类的高阶组合子也一样。

例如，考虑这样一个函数：

```haskell
app_rev:: ([a] -> b, [a]) -> b
```

它接受两个参数，把第一个参数应用于第二个参数所给列表的反转。在大多数程序设计语言里，这个函数很简单：

```haskell
app_rev (f,lst) = f (reverse lst)
```

我们确信，等到 f 要用参数的值时，lst 的反转一定已经算好；有的求值器还会算得更早一些。

对 R5RS 宏来说，事情就没那么简单了。反转一个表的宏很容易定义：

```scheme
(define-syntax m-reverse
  (syntax-rules ()
    ((m-reverse lst)            ; 模式
     (letrec-syntax
         ((loop
           (syntax-rules ()
             ((loop () accum)             ; 模式
              accum)                      ;    重写成这个
             ((loop (x . rest) accum)     ; 另一个模式
              (loop rest (x . accum)))))) ; 模板
       (loop lst ())))))
```

这里靠一条辅助的尾递归重写规则 `loop`，它把元素从第一个参数搬到第二个参数，即累加器中。Scheme 中的模式 `(x . tail)` 等同于 Haskell 中的 `(x:tail)`。

```scheme
(m-reverse (1 2 3 4 5)) ; ==expands-to==> (5 4 3 2 1)
```

于是我们就想把 `app_rev` 定义为

```scheme
(define-syntax app_rev
  (syntax-rules ()
    ((app_rev f lst)            ; 模式
     (f (m-reverse lst))        ; 重写后表达式的模板
   )))
```

展开 `(app_rev quote (1 2 3 4 5))`，也许以为会看到 `'(5 4 3 2 1)`，实际得到的却是 `'(m-reverse (1 2 3 4 5))`。也许还希望

```scheme
(app_rev m-reverse (1 2 3 4 5))
```

展开成原来的表 `(1 2 3 4 5)`。实际上，

```scheme
(app_rev m-reverse (1 2 3 4 5))
```

重写成

```scheme
(m-reverse (m-reverse (1 2 3 4 5)))
```

再重写成

```scheme
((1 2 3 4 5) m-reverse)
```

而最后这个表达式会引发错误，因为语法 `m-reverse` 用得不对。

问题在于：在许多程序设计语言里，函数只要用到参数的值，就能迫使参数表达式求值。严格语言则总是在调用时就对参数表达式求值。在从头部开始的重写系统里，一条规则要迫使子规则展开，只有一个办法，就是把子规则放到重写后表达式的头部。可这样一来，外层规则就拿不到子规则的结果了。一条重写规则#emph[无法]“调用”另一条规则，再让控制带着结果返回。

从头部开始的重写系统是反函数式的（反应用式的）。用较简单的规则组合出更复杂的规则，绝非易事，至关重要的模块化原则就此丧失。正因如此，写 R5RS 宏才那么复杂；正因如此，即使在简单的情形下，也不得不拐弯抹角、耍花招（见 R5RS 第 7.3 节）。

现在请终极的 lambda 登场。它使 R5RS 宏成为函数式的，恢复了模块化原则，甚至让高阶组合子成为可能。

== 宏 CPS 程序设计

灵丹妙药是下面这样一个形式，它指称一个参数化的、将来的重写动作：

```scheme
(??!lambda (bound-var) body)
```

这里 `body` 是一个表达式，`bound-var` 是一个变量，而 `??!lambda` 只是个符号。不是宏，不是特殊语法，只是个符号。`body` 可以含有形式 `(??! bound-var)`。`??!lambda` 形式只是一个形式，由重写规则 `??!apply` 来解释。确切地说，

```scheme
(??!apply (??!lambda (bound-var) body) arg)
```

展开为 `body`，其中所有未受遮蔽的 `(??! bound-var)` 都替换为 `arg`。

在 Scheme 里，问号和感叹号都算普通字符。因此 `??!lambda`、`??!apply` 和 `??!` 都是普通的符号，不过看起来古怪，这是故意的。

`??!apply` 的定义见［1］。再说一遍，`??!lambda` 不是宏，不是特殊语法，只是个普通的、未绑定的符号。

第二味药是 continuation 传递风格（CPS）。重写规则要多接受一个参数，即 continuation。规则算出自己的展开结果之后，应当用 `??!apply` 把收到的 continuation 应用于这个结果。有了这个约定，就有了函数复合和函数调用。如果规则 `foo` 想“调用”规则 `bar`，它就应当展开为 `(bar args continuation)`，并把需要对 `bar` 的结果所做的一切处理都编码进 `continuation` 这个参数。有了 `??!lambda` 形式，要编码这种将来的参数化处理就轻而易举了。

用宏 lambda 来改写前面的例子：

```scheme
(define-syntax ?reverse ; CPS 形式的 reverse
  (syntax-rules ()
    ((_ _lst _k)
     (letrec-syntax
         ((loop
           (syntax-rules ()
             ((loop () accum k)         ; 模式
              (??!apply k accum))       ; 它的展开
             ((loop (x . rest) accum k) ; 第二个模式
              (loop rest (x . accum) k))))) ; 它的展开
       (loop _lst () _k)))))
```

开头的问号和下划线在语法上并没有特别的意义。问号在 Scheme 里是普通的“字母”，可以出现在标识符的任何位置。

上一节的 `app_rev` 函数现在可以很容易地定义为

```scheme
(define-syntax ?app_rev
  (syntax-rules ()
    ((_ f lst k)
     (?reverse lst (??!lambda (reversed) (f (??! reversed) k))))))
```

形式

```scheme
(?reverse (1 2 3 4 5)
   (??!lambda (result) (display '(??! result))))
==expands-to==> (display '(5 4 3 2 1))
```

而

```scheme
(?app_rev ?reverse (1 2 3 4 5)
   (??!lambda (result) (display '(??! result))))
==expands-to==> (display '(1 2 3 4 5))
```

正如所料。

［1］讨论了两个更复杂的例子。其中一个是在编译时对 Peano–Church 数计算阶乘。没有算过阶乘的计算机科学论文是不完整的。下面就是阶乘宏本身：

```scheme
(define-syntax ?plc-fact
  (syntax-rules ()
    ((?plc-fact co k)                        ; 模式
     (?plc-zero? co
       (??!lambda (c) (?plc-succ (??! c) k)) ; c 为零时的 k
       (??!lambda (c)                        ; c 非零时的 k
          (?plc-pred (??! c)                 ; 前驱
             (??!lambda (c-1)
               (?plc-fact (??! c-1)
                  (??!lambda (c-1-fact)
                     (?plc-mul (??! c) (??! c-1-fact) k))))))))))
```

形式

```scheme
(?plc-fact (((( () ))))
           (??!lambda (c) (plc-display '(??! c))))
```

稍有延迟之后打印出

```
The result is: ((((((((((((((((((((((((()))))))))))))))))))))))))
In other words: 24
```

延迟完全来自编译（宏展开）。一旦编译完，代码瞬间就打印出答案。

这个例子的完整代码见［1］。这里引用这个片段，是为了说明模块化：阶乘“函数”依靠的是事先定义好的算术宏（`?plc-pred`、`?plc-mul`）和比较宏。选择形式（如 `?plc-zero?`）接受几个 continuation 参数，把结果交给其中一个。

== 写成 R5RS 宏的 lambda 演算器

本文讨论一个更复杂的例子：lambda 演算的正规序求值器。这个例子相当有挑战性：避免捕获的代换，以及反复找出要归约的最左可约式，都不那么简单。我们用普通的 Scheme 记法作为演算器的输入语言：具体地说，普通的 Scheme lambda 形式

```scheme
(lambda (x) expr)
```

在我们的演算中表示抽象。这个例子展现了编译时的 lambda 与运行时的 lambda 之间有趣的相互作用。

首先引入几条实用的重写规则：

```scheme
; CPS 形式的 cons
; ?cons A LST K
; 把 (A . LST) 传给 K

(define-syntax ?cons
  (syntax-rules ()
    ((_ x y k)
     (??!apply k (x . y)))))

; CPS 形式的 append
; ?append LIST1 LIST2 K
; 把 (append LIST1 LIST2) 传给 K

(define-syntax ?append
  (syntax-rules ()
    ((_ () x k)
     (??!apply k x))
    ((_  x () k)
     (??!apply k x))
    ((_ (x ...) (y ...) k)
     (??!apply k (x ... y ...)))))

; CPS 形式的 map
; ?map F (X Y ...) K
; 把 ((f X) (f Y) ...) 传给 K
; 这里 F 是一个 CPS（语法）函数 F X KX，它把 (f x) 传给 KX

; 算法：
; map f () => ()
; map f (x . tail) => (f x . map f tail)

(define-syntax ?map
  (syntax-rules ()
    ((_ f () k)
     (??!apply k ()))
    ((_ f (x . rest) k)
     (f x
      (??!lambda (new-x)
         (?map f rest
           (??!lambda (new-rest)
             (?cons (??! new-x) (??! new-rest) k))))))))
```

注意，`?map` 就是重写规则的高阶组合子的一个例子。

现在可以实现卫生的（即避免捕获自由变量的）代换器了。

```scheme
; ?lc-beta VAR TERM VALUE K
; 把 TERM 中的 VAR 卫生地代换为 VALUE，
; 并把结果传给 K
; 算法就是对 TERM 的形状作基本的归纳
; 只有两种情形需要小心，即 TERM 是
;  (lambda (var) body) -- 这时 var 被重新绑定，
;                         结果就是该项本身
;  (lambda (var1) body) -- 如果 var1 在 VALUE 中自由出现，
;      直接代换到体中就可能捕获它。
;      因此必须先对 TERM 作 α 转换，把 var1 换成
;      一个独一无二的变量。确切地说，我们把 var1 换成
;      另一种颜色的 var1。怎样生成带颜色的标识符见 [3]。
; 注意，对体作 α 转换用的就是 ?lc-beta 自己！
; 算法会终止，因为体比原来的 lambda 项小

(define-syntax ?lc-beta
  (syntax-rules ()
    ((_ var oterm oval ok)
     (letrec-syntax
         ((subs
           (syntax-rules (lambda var)
             ((_ var val k)
              (??!apply k val))
             ((_ (lambda (var) body) val k) ; var 被遮蔽；不改名
              (??!apply k (lambda (var) body)))
             ((_ (lambda (var1) body) val k) ; 先对 var1 作 α 转换
              (let-syntax               ; α 转换用的就是 lc-beta 自己
                  ((uv
                    (syntax-rules ()
                      ((_ var1- body- val- k-)
                       (?lc-beta var1- body- var1
                          (??!lambda (alpha-converted-body)
                               (subs (??! alpha-converted-body) val-
                                  (??!lambda (new-body)
                                     (??!apply k-
                                        (lambda (var1) (??! new-body))))))))
                      )))
                (uv var1 body val k)))
             ((_ (x . rest) val k)      ; 对应用作 β 归约
              (subs x val               ; 归约头部
                (??!lambda (new-x)
                  (subs rest val        ; 再归约尾部
                    (??!lambda (new-rest)       ; 然后重新组合
                         (?cons (??! new-x) (??! new-rest) k))))))
             ((_ var1 val k)            ; var1 与 var 不同
              (??!apply k var1))
             )))
       (subs oterm oval ok)))))
```

应当注意这个宏的模块性。有意思的是，β 代换器用它自己来做 α 转换。

最后，下面的重写规则就是正规序的 lambda 求值器。它先尝试最左最外的归约。这里利用应用的左结合性：如果 `(a b)` 不是可约式，而 a 不是序对，就尝试归约 b；如果 `(a b)` 不是可约式，而 a 是序对 `(x y)`，就把它展开为 `(x y b)`，再重复。

```scheme
(define-syntax ?lc-calc
  (syntax-rules (lambda)
                ; 顶层是 lambda 项：在里面归约
    ((_ (lambda (var) body) k)
     (?lc-calc body (??!lambda (new-body)
                (??!apply k (lambda (var) (??! new-body))))))
                ; 最顶层最左边是可约式
                ; 归约它，再从顶层重试
    ((_ ((lambda (var) body) exp . rest) k)
     (?lc-beta var body exp
               (??!lambda (result)
                          (?lc-calc ((??! result) . rest) k))))
                ; 最顶层是嵌套的应用
                ; 用结合律展开
    ((_ ((x) . rest) k) (?lc-calc (x . rest) k))
    ((_ ((x y . in-rest) . rest) k)
     (?append (x y . in-rest) rest
       (??!lambda (result)
          (?lc-calc (??! result) k))))
                ; 在最顶层的 (x y z ...) 中，x 既非应用也非抽象
                ; 它等价于 ((x y) z ...)
                ; 尝试分别归约 y、z 等等
    ((_ (x y . rest) k)
     (?map ?lc-calc (y . rest)
           (??!lambda (new-args)
                          (?cons x (??! new-args) k))))
                ; 最顶层是 (x)——去掉多余的括号
    ((_ (term) k) (?lc-calc term k))
    ((_ var k) (??!apply k var))
    ))
```

这就完了。

例如，

```scheme
(?lc-calc
 ((lambda (x) (x x)) (lambda (y) (y z)))
 (??!lambda (result) (display '(??! result)))
)

==expands-to==>
(display '(z z))
```

为了好好检验卫生性，来展开

```scheme
(lambda (a) ((lambda (x) (lambda (a) (x a))) a))
```

结果是

```scheme
(lambda
    (a~2397)
    (lambda (a~5~2398) (a~2397 a~5~2398)))
```

注意，最内层的应用涉及颜色不同（即互不相同）的标识符。要确证这一点，不妨利用 `?lc-calc` 演算的一个特点：其中的抽象，看上去和普通的 Scheme lambda 形式一模一样，因此可以用 Scheme 求值器来“运行”它们。

```scheme
(?lc-calc
 (lambda (a) ((lambda (x) (lambda (a) (x a))) a))
 (??!lambda (result) (write (((??! result) list) 1)))
)

==expands-to==>
(write (((lambda
           (a~2397)
           (lambda (a~5~2398) (a~2397 a~5~2398)))
         list)
        1))
```

求值之后，它打印出 `(1)`。

最后，试一试算术。来计算 a\*(a+b)，其中 a=2、b=1：

```scheme
(?lc-calc
 (      ; 要展开的项，即下列各项的应用……
  (lambda (a) (lambda (b)  ; 表示 a*(a+b) 的 lambda 项
     (lambda (f) (a (lambda (x) ((b f) ((a f) x)))))))

  (lambda (f) (lambda (x) (f (f x))))   ; 数 2，给 a
  (lambda (f) (lambda (x) (f x)))       ; 数 1，给 b
  )
 (??!lambda (result) (display '(??! result)))
)
```

经过大约 2 分钟的编译和 40000 多步归约，展开为

```scheme
(display
  '(lambda
     (f~7~7107)
     (lambda
       (x~21865~24432)
       (f~7~7107
         (f~7~7107
           (f~7~7107
             (f~7~7107 (f~7~7107 (f~7~7107 x~21865~24432)))))))))
```

也就是 Church 数 6。这也许是计算 2\*3 的最昂贵的办法之一了。我还在不断努力提高它的复杂度。

== 相关工作

用 CPS 来写 R5RS 宏，并不是新想法。事实上，正是它催生了 Erik Hilsdale 和 Daniel P. Friedman 的文章“Writing macros in continuation-passing style”［5］。那篇文章指出：“要把这些［CPS］过程变换成宏，自然的办法是假定存在两个宏，它们的行为分别像 lambda 和 apply。……可惜，由于卫生性，这行不通”，此外还有另外几个原因。文章的结论是：“所以看来，我们写不出一个宏来表达这些语法层面的 continuation。”那篇文章选了另一条路，把通常匿名的 continuation 抽象变成普通的、具名的宏。

然而本文说明了，匿名的重写抽象是可能的。关键在于，并不假定存在一个行为像 `lambda` 的宏。这里的重写抽象只是一个表达式，不是宏。

为了更清楚地比较这两种做法，本文和前一篇文章［1］实现了 Erik Hilsdale 论文中的例子。特别是，Erik Hilsdale 的论文也讨论了一个 lambda 求值器。论文中的代码占去了双栏页面的大半页。相比之下，本文的求值器只有 60 行，看来写起来、读起来都更容易。

Erik Hilsdale 的文章承认，他们的风格“近乎用宏的汇编语言来编程，我们不仅放弃了几乎所有的控制结构，只留下一种（模式选择），而且放弃了词法闭包”。本文则把失去的东西又找了回来。

== 参考文献

［1］Transparent macro-CPS programming \
#link("https://okmij.org/ftp/Scheme/syntax-rule-CPS-lambda.txt")（已收入本文集的《透明的宏 CPS 编程》） \
较早的那篇文章，2001 年 11 月 30 日（星期五）17:24:21 -0800 发布在 comp.lang.scheme 上。

［2］R. Kelsey, W. Clinger, J. Rees (eds.), Revised5 Report on the Algorithmic Language Scheme, J. Higher-Order and Symbolic Computation, Vol. 11, No. 1, September, 1998 \
#link("http://www.schemers.org/Documents/Standards/R5RS/")

［3］标识符的着色。琢磨下面这段代码，很有启发：

```scheme
(define-syntax tid-3
  (syntax-rules ()
    ((_ x)
     (let-syntax
       ((foo
         (syntax-rules ()
           ((_ y) (lambda (x) y)))))
       (foo x)))))

(tid-3 a) ; ==expands-to==> (lambda (a~2~3) a)
```

而

```scheme
(define-syntax tid-31
  (syntax-rules ()
    ((_ x)
     (let-syntax
       ((foo
         (syntax-rules ()
           ((_ x y) (lambda (x) y)))))
       (foo x x)))))

(tid-31 a) ; ==expands-to==>  (lambda (a~3) a~3)
```

这里 `a~3` 和 `a~2~3` 表示标识符 `a` 染上了不同的色调。颜色不同的符号在代码中用作变量时，是互不相同的。

［4］R5RS，第 4.3.2 节，Pattern language \
#link("http://www.schemers.org/Documents/Standards/R5RS/HTML/r5rs-Z-H-7.html#%_sec_4.3")

［5］Erik Hilsdale 和 Daniel P. Friedman. #link("http://www.ccs.neu.edu/home/matthias/Scheme2000/hilsdale.ps")[Writing macros in continuation-passing style]. Scheme and Functional Programming 2000. September 2000.
