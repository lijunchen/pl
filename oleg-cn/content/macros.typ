#import "../common.typ": *

= Scheme 中的低层和高层宏程序设计 <oleg-macros>

#note[原文：#link("https://okmij.org/ftp/Scheme/macros.html")[Low- and high-level macro programming in Scheme]（页面标题 Scheme Macro Programming），作者最后更新于 2013 年 7 月 4 日。]

- #link("https://okmij.org/ftp/Scheme/macros.html#ck-macros")[应用式的 syntax-rules：更容易组合的宏]
- #link("https://okmij.org/ftp/Scheme/macros.html#match-case-simple")[一个简单的线性模式匹配器]
- #link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[系统地编写宏]
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[写成 R5RS 宏的 lambda 演算器]
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-rules-compiler")[一个从 Scheme 到 syntax-rules 的编译器]
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-symbol-p")[怎样用 syntax-rules 写 `symbol?`]
- #link("https://okmij.org/ftp/Scheme/macros.html#R5RS-macro-pitfalls")[编写嵌套的 R5RS 宏时的两个陷阱]
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-rule-dark-corner")[R5RS 宏的一个阴暗角落，规范没有说清楚的地方]
- #link("https://okmij.org/ftp/Scheme/macros.html#keyword-args")[带关键字参数（带标号的参数）的宏]
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-expand-time-env")[宏展开时的环境和用作标识符的 S 表达式]
- #link("https://okmij.org/ftp/Scheme/macros.html#dirty-macros")[怎样用 syntax-rules 写出看似不卫生、引用不透明的宏]
- #link("https://okmij.org/ftp/Scheme/macros.html#map-set")[怎样对 `set!` 做 `map`]
- #link("https://okmij.org/ftp/Scheme/macros.html#proof-assistant")[用 syntax-rules 做 CPS 变换和 β 正规化：把宏展开器当作证明辅助工具]
- #link("https://okmij.org/ftp/Scheme/macros.html#quote")[把 `quote` 写成宏]
- #link("https://okmij.org/ftp/Scheme/macros.html#first-class-macros")[把运行时宏当作模式匹配库]
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-param")[参数化的语法：运行时没有解释开销的解释器]
- #link("https://okmij.org/ftp/Scheme/macros.html#setf")[把 `setf`——一个多态的、通用的赋值器——写成一个简单的 Scheme 宏]
- #link("https://okmij.org/ftp/Scheme/macros.html#Macro-lambda")[syntax-rule 层面的 `??!lambda` 和 `??!apply`]
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-trace")[可移植的 R5RS syntax-rule 跟踪器]
- #link("https://okmij.org/ftp/Scheme/macros.html#turing-completeness-hygiene")[syntax-rules 的图灵完备性与卫生性]
- #link("https://okmij.org/ftp/Scheme/macros.html#lambda-derived")[把 `lambda` 当作库语法]
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-rule-stress-test")[对 syntax-rule 宏展开器的压力测试]

以下各项另有文档：

- #link("https://okmij.org/ftp/Scheme/misc.html#lazy-stream")[把 Haskell 函数写成 CL/Scheme 宏]
- #link("https://okmij.org/ftp/Scheme/universally-CooL-symbols.html")[可移植的、区分大小写的符号，以及标识符的意义]
- #link("https://okmij.org/ftp/Scheme/define-struct.html")[怎样用 syntax-rules 构造“标识符”]
- #link("https://okmij.org/ftp/Scheme/util.html#assert")[一个 `assert` 宏]，失败时给出有用的报告，既有用 syntax-rule 写的，也有用 defmacro 写的。
- #link("https://okmij.org/ftp/Scheme/util.html#myenv")[一个 `cond-expand` 宏]：用低层宏实现 SRFI-0
- #link("https://okmij.org/ftp/Scheme/util.html#define-opt")[`define-opt`]：带可选参数和默认值的简洁的定义形式
- #link("https://okmij.org/ftp/Scheme/util.html#LAND")[一个 `and-let*` 特殊形式]：带守卫的 `let*` 形式
- #link("https://okmij.org/ftp/meta-programming/implementations.html#meta-scheme")[MetaScheme，或者说，无类型的 MetaOCaml]，以及它所用的 α 转换宏

== 应用式的 syntax-rules：更容易组合的宏

R5RS 的 syntax-rule 宏系统似乎只能应付简单的宏。要写出可以组合的宏，从已经写好、测试过的部件组装出复杂的宏，十分困难。以往使 syntax-rules 可以组合的办法，无论在记法上还是在计算上，都很笨重。本文介绍另一种轻量级的写法，基于 CK 抽象机来写可以组合的 syntax-rules。

我们演示递归的、高阶的应用式宏。定义这些宏的风格看起来很像 ML 或（严格的）Haskell。我们写出可以组合的、类似于按值调用的宏，用不着求助于 continuation 传递风格，因而也无须宏层面的 lambda。语法仍然是直接风格，容许嵌套应用。

syntax-rules 之所以难以组合，在于它们的求值顺序：调用宏时，并不展开它的参数。这一点本身并不妨碍函数复合，因为正规序的 lambda 演算和 Haskell 这样的非严格语言，也不对函数应用的参数求值。不过，lambda 演算有一等的匿名抽象。Haskell 还有 `case` 形式，它强迫对表达式求值，求到足以在各个模式匹配子句之间作出选择为止。syntax-rules 则没有任何这样的补偿。一般说来，syntax-rule 拿不到它的参数表达式展开的结果。本页“系统地编写宏”一文详细解释了这个可组合性问题。迄今唯一的出路是用 continuation 传递风格（CPS）来写宏，实际上改变了求值顺序。然而，CPS 代码很难读。此外，构造 continuation 需要一种记法来表示一等的、最好是匿名的 syntax-rule 抽象。这种抽象虽说可以模拟，结果却写起来难看，算起来费力。有些宏展开器在展开带匿名抽象的 CPS 宏时，耗费的时间和内存多得惊人。

这个项目的灵感来自 Dan Friedman 在 2009 年 3 月提出的一个问题：

#quote(block: true)[写一个宏 `permute`，接受任意个数的参数，返回由这些参数的所有排列组成的表：

```scheme
(permute a b c) ==> ((a b c) (b a c) (b c a) (a c b) (c a b) (c b a))
```

表中各项的顺序无关紧要。写 `permute` 不许用 CPS。]

我们的答案是把标准的 Haskell 代码直译过来。这段代码用最直接的算法求出所有排列：

```haskell
perm :: [a] -> [[a]]
perm [] = [[]]
perm (h:t) = concatMap (ins h) (perm t)

ins :: a -> [a] -> [[a]]
ins x [] = [[x]]
ins x (h:t) = (x:h:t) : map (h:) (ins x t)
```

我们就会看到，我们的代码看上去和上面的差不多，只是括号多了些。

我们的宏按 #emph[CK 风格]编写。我们区分#emph[值]和一般的应用式表达式。值总是像 `'(1 2 3)` 这样加了引号。一般的应用式表达式则可能含有嵌套的应用，例如 `(c-append '(1) (c-cons '2 '(3 4)))`。值被看作 CK 求值的结果。这里是第一个例子，CK 风格的宏 `cons`：

```scheme
(define-syntax c-cons
  (syntax-rules (quote)
    ((c-cons s 'h 't) (ck s '(h . t)))))
```

CK 宏总是多收一个参数，放在第一位，通常叫 `s`。宏绝不应该查看 `s`，只把它传给下面要讲的宏 `ck`。CK 宏的参数，除了 `s` 以外，一律是值，宏可以随意对它们做模式匹配。CK 宏总是展开为对宏 `ck` 的调用，传给它参数 `s`，随后是产生的值，或者是将会产生结果值的表达式。宏 `c-cons` 产生一个值，因此加了引号。

现在我们来演示递归和函数复合，或者说，嵌套应用。我们用刚定义的 `c-cons` 来定义一个宏 `c-append`。

```scheme
(define-syntax c-append
  (syntax-rules (quote)
    ((c-append s '() 'l2)       (ck s 'l2))
    ((c-append s '(h . t) 'l2)
      (ck s (c-cons 'h (c-append 't 'l2))))
))
```

第一个子句产生一个值，加了引号。第二个子句产生一个表达式，其中有嵌套的应用。这段代码看上去确实很像地道的 Haskell 代码：

```haskell
append [] l2    = l2
append (h:t) l2 = h : (append t l2)
```

CK 风格的核心是 CK 抽象机。它在应用式表达式上聚焦，再重新聚焦，靠用户定义的 CK 宏来做（基本的）归约。这部机器实现为一条 syntax-rule，即 `ck`。它在栈（所有 CK 宏的第一个参数）上操作。栈由形如 `(op va ... [] ea ...)` 的帧构成，在下面的代码中表示为 `((op va ...) ea ...)`。这里 `op` 是做归约的 CK 宏的名字，零个或多个 `va` 必须全是值，零个或多个 `ea` 则是任意表达式。

```scheme
(define-syntax ck
  (syntax-rules (quote)
    ((ck () 'v) v)                      ; 栈空，交出值

    ((ck (((op ...) ea ...) . s) 'v)    ; 重新聚焦到另一个参数 ea
      (ck s "arg" (op ... 'v) ea ...))

    ((ck s "arg" (op va ...))           ; 所有参数都已求值，
      (op s va ...))                    ; 归约这个可约式

    ((ck s "arg" (op ...) 'v ea1 ...)   ; 第一个 ea 已经是值时
      (ck s "arg" (op ... 'v) ea1 ...)) ; 所作的优化

    ((ck s "arg" (op ...) ea ea1 ...)   ; 聚焦到 ea 上，对它求值
      (ck (((op ...) ea1 ...) . s) ea))

    ((ck s (op ea ...))                 ; 聚焦：处理一个应用，
      (ck s "arg" (op) ea ...))         ; 检查参数是不是值
))
```

为了开动机器，我们展开 `(ck () exp)`，在初始的空栈上对 CK 表达式 `exp` 求值。不出所料的话，Scheme 表达式 `(ck () (c-append '(1 2 3) '(4 5)))` 经宏展开会得到 `(1 2 3 4 5)`。Scheme 表达式求值器会试着对它求值，结果报错，因为 1 不是过程。只想看宏展开的结果，不再做任何求值，就得给结果加上引号：

```scheme
(define-syntax c-quote
  (syntax-rules (quote)
    ((c-quote s 'x) (ck s ''x))))
```

我们运行第一个应用式宏，得到的结果见下面的注释。

```scheme
(ck () (c-quote (c-append '(1 2 3) '(4 5))))
; ==> (1 2 3 4 5)
```

高阶的 `map` 宏把一个闭包作为第一个（不算 `s`）参数，把它应用到第二个参数所给的表的每一个元素上。

```scheme
(define-syntax c-map
  (syntax-rules (quote)
    ((c-map s 'f '())            (ck s '()))
    ((c-map s '(f ...) '(h . t))
      (ck s (c-cons (f ... 'h) (c-map '(f ...) 't))))
))
```

下面的测试把 10 添到参数表的每个元素的前面。

```scheme
(ck () (c-quote (c-map '(c-cons '10) '((1) (2) (3) (4)))))
; ==> ((10 1) (10 2) (10 3) (10 4))
```

类似的 `concatMap` 把映射的结果拼接起来：

```scheme
(define-syntax c-concatMap
  (syntax-rules (quote)
    ((c-concatMap s 'f '())
      (ck s '()))
    ((c-concatMap s '(f ...) '(h . t))
      (ck s (c-append (f ... 'h) (c-concatMap '(f ...) 't))))
))

(ck () (c-quote (c-concatMap '(c-cons '10) '((1) (2) (3) (4)))))
; ==> (10 1 10 2 10 3 10 4)
```

我们为 syntax-rule 的表处理库定义的东西已经够多了，足以解答 Dan Friedman 的问题：

```scheme
(define-syntax c-perm
  (syntax-rules (quote)
    ((c-perm s '())      (ck s '(())))
    ((c-perm s '(h . t))
      (ck s (c-concatMap '(c-ins 'h) (c-perm 't))))))

(define-syntax c-ins
  (syntax-rules (quote)
    ((c-ins s 'x '())
      (ck s '((x))))
    ((c-ins s 'x '(h . t))
      (ck s (c-cons '(x h . t)
                    (c-map '(c-cons 'h) (c-ins 'x 't)))))))

; 下面的宏是调用 c-perm 的语法糖
(define-syntax perm
  (syntax-rules ()
    ((perm . args) (ck () (c-quote (c-perm 'args))))))
```

我们确实算出了给定的表的所有排列：

```scheme
(perm 1 2 3)
; ==> ((1 2 3) (2 1 3) (2 3 1) (1 3 2) (3 1 2) (3 2 1))
```

=== 版本

当前版本为 1.1，2011 年 4 月。最初的版本为 2009 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/CK.scm")[`CK.scm`]（9K） \
这个例子的完整 R5RS 代码。 \
代码还包括另外几个例子：少不了的阶乘，以及一个实用些的例子，从关联表里删掉一个元素。这后两个例子取自关于 CPS 宏的报告。把这里直接风格的应用式宏和 2002 年那场报告里的 CPS 版本比较一下，很有启发。

Matthias Felleisen 和 Daniel P. Friedman: Control operators, the SECD machine, and the lambda-calculus. \
载 Martin Wirsing 编，Formal Description of Programming Concepts III，第 193–217 页。Elsevier，Amsterdam，1986。 \
那篇论文引入了 CK 机。

#link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[Composable macros in the Continuation-passing style]

== 一个简单的线性模式匹配器

宏 `match-case-simple` 是一个匹配线性模式的简单的模式匹配器。它既小又高效。早在 2005 年，把定理证明器 leanTAP 翻译成 miniKanren 时，就开发了它，用来把一阶逻辑公式变换成否定正规式。在任何 R5RS 和 R6RS Scheme 系统上它都应该能用。这个宏是 Bigloo 的功能十分强大的特殊形式 `match-case` 的一个大为简化的版本。Bigloo 的 `match-case` 是内置的，并不是宏。

为了领略一下这个模式匹配器的味道，我们写一个描述值的函数：

```scheme
(define (test-match x)
  (match-case-simple x
    (,x (number? x) "number")
    (() ()          "nil")
    (#t ()          "bool")
    (#f ()          "bool")
    ((,x . ,y) ()
      (string-append "pair of " (test-match x)
                     " and " (test-match y)))
    (__ ()           "something else")))
```

形式地说，`match-case-simple` 的语法和语义如下。

```
(match-case-simple exp <clause> ...[<else-clause>])
<clause> ::= (<pattern> <guard> exp ...)
<else-clause> ::= (else exp ...)
<guard> ::= boolean exp | ()
<pattern> :: =
       ,var  -- 总是匹配，并绑定 var
                模式必须是线性的！这里不作检查
        __   -- 总是匹配
       'exp  -- 与 exp 比较（用 equal?）
       exp   -- 与 exp 比较（用 equal?）
       (<pattern1> <pattern2> ...) -- 按这些模式匹配表
       (<pattern1> . <pattern2>)  -- 同上
       ()    -- 匹配空表
```

作为一个更有趣的例子，我们给出 Scheme 的一个小子集的元循环解释器：

```scheme
(define (int code env)
 (match-case-simple code
   (('quote ,x) () x)
   ((let ((,x ,e)) ,body) (symbol? x)
     (let ((xv (int e env)))
       (int body (cons (cons x xv) env))))
   ((lambda () ,body) ()                 ; thunk
     (lambda () (int body env)))         ; 闭包捕获了 env
   ((lambda ,argl ,body) (symbol? argl)  ; 参数表
     (lambda arglv
       (int body (cons (cons argl arglv) env))))
   ((lambda (,x) ,body) (symbol? x)      ; 单参数函数
     (lambda (xv)
       (int body (cons (cons x xv) env))))
      ; 为使例子简短，略去一般的 lambda 情形
   ((,op . ,args) ()
     (let* ((opv (int op env))
            (argvs (map (lambda (c) (int c env)) args)))
       (apply opv argvs)))
   (,x (symbol? x) (lookup x env))
   (,x () x)                           ; 大概是数、字符串之类
))
```

=== 版本

当前版本为 1.2，2013 年 7 月。最初的版本为 2002 年。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/match-case-simple.scm")[`match-case-simple.scm`]（5K） \
这个例子的完整 R5RS/R6RS 代码。 \
文件里有元循环解释器的完整代码和几个测试。 \
这个宏以现在的形式出现于 2005 年 8 月写成的 leanTAP 定理证明器的 miniKanren 译本中。它以 SSAX 的 SourceForge 仓库里 `SSAX/examples/pull-punct-sxml.scm` 这个例子所用的 `match-tree` 为基础，后者的第一个版本提交于 2002 年。

== 编写嵌套的 R5RS 宏时的两个陷阱

Al Petrofsky 详细讲解了怎样写高级的 syntax-rule 宏，本文是接着他那篇指南写的。这里讨论嵌套使用 syntax-rules 的宏，也就是展开式里含有其他宏的定义的宏，可能遇到的两个微妙的陷阱。第一个陷阱和词法作用域及遮蔽有关：模式变量不起遮蔽作用。第二个陷阱和给子宏传参数有关。

只要留神这两个陷阱，再用上 CPS 和尾调用，你就会发现——说来出人意料——写 R5RS 宏和写普通的尾递归 Scheme 过程相当像。

=== 版本

当前版本为 1.0，2002 年 3 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/r5rs-macros-pitfalls.txt")[给出更多例子和实现的 USENET 文章]（纯文本文件） \
题为 Re: An Advanced Syntax-Rules Primer for the Mildly Insane，发表于 comp.lang.scheme 新闻组，2002 年 3 月 5 日（星期二）13:46:54 -0800。

Al Petrofsky. #link("http://groups.google.com/groups?selm=87it8db0um.fsf%40radish.petrofsky.org")[An Advanced Syntax-Rules Primer for the Mildly Insane] \
对 R5RS 宏展开极为详尽而有见地的讲解。发表于 comp.lang.scheme 新闻组，2002 年 3 月 3 日 17:03:50 PST。

== syntax-rule 层面的 `??!lambda` 和 `??!apply`

R5RS 的宏 lambda 是一种记法，把一个参数化的、将来要做的宏展开动作表示为一等对象：

```scheme
(??!lambda (bound-var ...) body)
```

这里 `bound-var` 是标识符，`body` 是一个可以含有 `(??! bound-var)` 形式的表达式，而 `??!lambda` 只是个符号。务必强调，`??!lambda` 既不是语法变量，也不是被绑定的变量。`??!lambda` 形式看上去也许像宏应用，却并非宏应用。这个区别至关重要：Hilsdale 和 Friedman 想找一个宏来充当宏层面的 lambda，没有成功。我们的宏层面的抽象本身并不是宏。`??!lambda` 形式是一等的：可以传给 R5RS 宏，可以由 R5RS 宏返回，也可以嵌套。

`??!lambda` 形式由一个宏 `??!apply` 来解释。确切地说，我们规定下面的宏应用

```scheme
(??!apply (??!lambda (bound-var ...) body) arg ...)
```

展开为 `body`，其中所有未受遮蔽的 `(??! bound-var)` 都以卫生的方式替换为 `arg`。在 Scheme 里，问号和感叹号都算普通字符。因此 `??!lambda`、`??!apply` 和 `??!` 都是普通的符号——不过看起来古怪，故意如此。一个 `??!lambda` 形式可以有一个或几个绑定变量，相应的 `??!apply` 形式应该有同样多个参数。

=== 版本

当前版本为 3.0，2002 年 4 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/macro-lambda.scm")[`macro-lambda.scm`]（6K） \
满足上述规格的 R5RS 宏 `??!apply` 的一个实现。

#link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[Systematic Macro programming]

Erik Hilsdale 和 Daniel P. Friedman. #link("http://www.ccs.neu.edu/home/matthias/Scheme2000/hilsdale.ps")[Writing macros in continuation-passing style] \
Scheme and Functional Programming 2000，2000 年 9 月。

== 系统地编写宏

嵌入一种领域专用记法，或者用别的办法在语法上扩充一种核心语言，往往需要相当精巧的宏。一件复杂的东西，如果能用较小的、分别设计和测试的部件组合起来，就比较容易开发。R5RS Scheme 宏和 Camlp4 的引用式等宏系统是从头部开始、按名调用或者说正规序的重写系统。这样的系统一般不具有组合性。我们熟悉的函数调用和函数复合的惯用写法，在这里都不大用得上，更不用说 fold 之类更高层的组合子了。因此，宏往往是铁板一块，到处递归，为应付眼前的问题而写，写出来得靠灵机一动，读懂也得靠同样的灵机一动。正如 R5RS 第 7.3 节所示，即使在简单的情形下，我们也不得不拐弯抹角，耍些小花招。

然而，用 continuation 传递风格（CPS）写的宏总能组合。要让 CPS 宏切实可用，还得给宏的 continuation 找到一种编码。想通了怎样在宏层面做匿名抽象，我们就找到了这块缺失的拼图。这种传递抽象的技术是一般的，对 Camlp4、Tcl 等从头部开始的代码生成系统也适用。

具体到 R5RS 宏，我们给出一个更强的结果：从相应的 Scheme 过程翻译过来，就能系统地开发 R5RS 宏。这个结果出人意料，因为通常 R5RS 宏和普通的 Scheme 过程看起来一点也不像。

下面的几个例子说明怎样构造总能组合的宏。有时，我们甚至能同没按这套方法写的“遗留”宏组合。附带的好处是，这种技术使 R5RS 宏成了函数式的，恢复了模块化原则，甚至使高阶组合子也成为可能。

另外几个例子详述了借道 CPS 变换把 Scheme 过程翻译成 R5RS 宏的办法。一个从 Scheme 到 syntax-rules 的编译器可以机械地做这种翻译。

=== 版本

当前版本为 1.3，2002 年 4 月 7 日。

=== 参考文献

Macros that Compose: Systematic Macro Programming \
#link("http://link.springer.de/link/service/series/0558/tocs/t2487.htm") \
#link("https://okmij.org/ftp/Scheme/CPS-Macros.ps.gz")[`CPS-Macros.ps.gz`]（58K） \
#link("https://okmij.org/ftp/Scheme/Macros-talk.pdf")[`Macros-talk.pdf`]（102K） \
论文发表于 LNCS 第 2487 卷，版权归 Springer-Verlag 所有。文件 `CPS-Macros.ps.gz` 是这篇有版权的论文在本站的副本。文件 `Macros-talk.pdf` 是 2002 年 10 月 7 日在 GPCE 2002 上所作报告的记录。报告里贯穿始终的那个例子选得更好。论文的完整出处：载 Don Batory、Charles Consel、Walid Taha 编，Generative Programming and Component Engineering: ACM SIGPLAN/SIGSOFT Conference, GPCE 2002. Pittsburgh, PA, USA, October 6–8, 2002. Lecture Notes in Computer Science，第 2487 卷，第 202–217 页。Springer-Verlag，2002 年 10 月。

#link("https://okmij.org/ftp/Scheme/syntax-rule-CPS-lambda.txt")[USENET 文章 Transparent macro-CPS programming]（纯文本文件） \
发表于 comp.lang.scheme 新闻组，2001 年 11 月 30 日（星期五）17:24:21 -0800。 \
文章举了几个例子，说明怎样通过组合来开发复杂的宏。其中一个例子是在编译时实现 Peano–Church 数码的阶乘。得到的宏 `?plc-fact` 是真正模块化的：它是用分别定义和测试过的算术宏（`?plc-pred`、`?plc-mul`）和比较宏搭起来的。

#link("https://okmij.org/ftp/Scheme/quotify.txt")[USENET 文章 Scheme procedure -> R5RS macro, by example of quotify]（纯文本文件） \
发表于 comp.lang.scheme 新闻组，2002 年 2 月 6 日（星期三）16:21:50 -0800。 \
系统地构造 R5RS 宏的又一个例子。这篇文章把系统的方法用来解决 comp.lang.scheme 上提出的一个实际问题。我们先把所需的 S 表达式变换算法实现为一个普通的 Scheme 过程。等算法测试好了，就机械地把 Scheme 过程转换成一个 R5RS 宏。为清楚起见，文章中我们手工做这一步转换。机械的翻译则是那个从 Scheme 到 syntax-rules 的编译器的一个测试用例。

#link("https://okmij.org/ftp/Scheme/quotify.scm")[`quotify.scm`]（10K） \
上文的代码。在 Bigloo 2.4b 和 Scheme48 下测试过。

#link("https://okmij.org/ftp/Scheme/macros.html#syntax-rules-compiler")[A Scheme -to- syntax-rules compiler]

#link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[Lambda-calculator as a R5RS macro] \
一个更有挑战性的 R5RS 宏：无类型 lambda 演算的正规序求值器。难处在于避免捕获的代换和反复找出最左可约式。求值器是真正模块化的：它用到一个单独设计和测试过的单步 β 代换器，以及一个高阶宏组合子 `map`。用 CPS 和宏层面的抽象，保证了各个部件都能组合。

#link("https://okmij.org/ftp/Scheme/macros.html#Macro-lambda")[Syntax-rule-level `??!lambda` and `??!apply`]

Erik Hilsdale 和 Daniel P. Friedman. #link("http://www.ccs.neu.edu/home/matthias/Scheme2000/hilsdale.ps")[Writing macros in continuation-passing style] \
Scheme and Functional Programming 2000，2000 年 9 月。本文提出了一个改进：给出了匿名宏抽象的一种设计。

#link("https://okmij.org/ftp/Scheme/macros.html#ck-macros")[Applicative syntax-rules: macros that compose better]

== 写成 R5RS 宏的 lambda 演算器

本文介绍编译时的（元）lambda 演算器，即无类型 lambda 演算的正规序求值器。这些演算器把纯无类型 lambda 演算的项化为正规形。其结果可以在带常量的按值调用 lambda 演算（即 Scheme）里编译并求值。lambda 演算器起的是部分求值器的作用。

因此，代码里有三种 lambda：源语言的、变换器所用元语言的，以及目标语言的。三者各有各的求值器来处理，看起来却相似。事实上，第一种和最后一种 lambda 形式完全相同。无论哪一种，lambda 形式的作用都一样：给将来一次参数化的求值一个#emph[指称]。求值的方式虽各不相同，推迟一个动作，把它的许诺当作一等对象传递，这个想法却处处适用。

=== CPS 风格：2001 年 12 月版

这个演算器用 CPS 实现。它是一个颇有挑战性的 R5RS 宏的例子，借助 CPS、宏 lambda 和高阶组合子，以模块化的方式系统地设计而成。难处在于避免捕获的代换和反复找出最左可约式。

=== 直接风格：2004 年 12 月版

2004 年 12 月版以#emph[直接]风格实现了正规序的 β 正规化器。这个版本是#emph[单独一个]短小、快速、自成一体的宏。它不直接做 α 改名，也不直接做代换。一切都与正规化融为一体，一切都推迟到尽可能晚的时刻。这里唯一的递归是通过 `NORM` 自己做的。

这个版本的演算器遵循显式代换演算，同自底向上的语法分析十分相像。演算器给定一个项栈和一个环境栈，把一个项化为正规形，两个栈起初都是空的。有两个栈，也就有两种移进和两种归约。应用移进项栈。遇到可约式，就归约项栈，移进环境栈。变量则从环境栈上归约。

这个简短、独立的 syntax-rule 宏清楚地表明，lambda 演算的确很简单——从表面上看。

=== 版本

当前版本为 2004 年 12 月。

=== 平台

演算器应该能在任何 R5RS Scheme 系统上运行。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/callcc-calc-page.html")[Normal-order direct-style beta-evaluator with syntax-rules, and the repeated applications of call/cc]

#link("https://okmij.org/ftp/Scheme/callcc-fixpoint.txt")[`callcc-fixpoint.txt`]（纯文本文件） \
那篇文章的附录给出了正规化器的完整代码，展示了它的许多测试和例子。

#link("https://okmij.org/ftp/Computation/rewriting-rule-lambda.txt")[USENET 文章 Re-writing abstractions, or Lambda: the ultimate pattern macro]（纯文本文件） \
发表于 comp.lang.functional 和 comp.lang.scheme 新闻组，2001 年 12 月 16 日（星期日）13:14:02 -0800。 \
文章除了有详尽的讨论之外，还给出了元语言的 lambda 求值器的源代码，附有回归测试。

#link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[Systematic Macro programming]

#link("https://okmij.org/ftp/Computation/lambda-calc.html")[Lambda Calculus and Lambda Calculators]（已收入本文集的《Lambda 演算与 lambda 演算器》）

== 一个从 Scheme 到 syntax-rules 的编译器

有一种更系统的写 syntax-rule 宏的办法，就是机械地把相应的 Scheme 过程变换成宏。开发和调试 Scheme 函数容易得多。一旦确信我们的 Scheme 代码能用，就把过程交给一个从 Scheme 到 syntax-rules 的编译器——结果只管用，别去看。

这个从 Scheme 到 syntax-rules 的编译器把（脱了糖的）纯函数式 Scheme 过程机械地转换成相应的 CPS 风格的 syntax-rule 宏。目前，编译到 syntax-rules 的过程几乎没做优化。结果很慢。一般说来，Bigloo 和其他许多系统上 syntax-rules 的实现都很费时间和内存。正因如此，Bigloo 默认关掉了它：要在 Bigloo 上启用 syntax-rule 宏，得特别指定一个 `-hygien` 选项。看来没人费心去优化宏展开器，因为没人提出过这个要求。

不过我们得强调，用系统的方法#emph[写]宏有多快。我们所有的开发和测试都用普通的 Scheme 过程来做。一旦写对了过程，翻译出来的 syntax-rule 宏就#emph[拿来就能用]。

=== 版本

当前版本为 2.2，2002 年 7 月 15 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/cps-macro-conv.scm")[`cps-macro-conv.scm`]（25K） \
编译器的源代码和几个示例程序。代码大量使用了 Bigloo 系统提供的一个 `match-case` 形式。

#link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[Systematic Macro programming]

== 对 syntax-rule 宏展开器的压力测试

不同的 Scheme 系统，syntax-rule 宏展开器的性能可以相差多达三个数量级。这是给下面这个 syntax-rule 压力测试计时得出的结论。对测试程序求值，会打印出符号 `'prime`，意思是数 5 是素数。素性检验本身是在宏展开时做的。所用算法是埃拉托斯特尼筛法的一个纯函数式实现（见宏 `?sieve`）。这个测试是用从 Scheme 到 syntax-rules 的编译器把 Scheme 过程翻译成 syntax-rules 的一次练习的“副作用”。

不妨把下面的文件装入你最喜欢的 Scheme 系统试试。在能力相当的硬件上，结果可能相差几个数量级：从 0.9 秒（最新版的 Chez Scheme）到 15 分钟不等。

承蒙 R. Kent Dybvig 寄来在 Linux 上用 1.2MHz 的 Athlon CPU、512MB 内存运行 Chez Scheme 的结果。最新版的 Chez Scheme（6.9a 版）用内置的宏展开器，0.920 秒（用户时间）就做完了压力测试。商业版 Chez Scheme 和免费的 Petite Chez Scheme 的 6.9 版都用了 5.6 秒用户时间做完测试，引起 400–500 次缺页。两次测试都用内置的宏展开器，以 3 级优化编译。换成可移植的宏展开器，Chez Scheme 6.9 版用 9.7 秒用户时间做完测试，Petite Chez Scheme 则需要 62.6 秒用户时间。最后一种情形慢下来，是因为展开器本身是解释执行的，其他几种情形则是编译过的。局部宏，也就是用 `let-syntax` 和 `letrec-syntax` 引入的宏，总是解释执行的。顶层宏在 Chez Scheme 里编译，在 Petite Chez Scheme 里解释执行。即使是旧版的 Petite Chez Scheme，6.0 版，用内置展开器也在 30 秒内做完了测试（尽管用了约 70 MB 内存）。作为比较，在能力强一倍的平台上（2GHz Pentium 4，1GB 内存，FreeBSD），SCM 5d6 用 5.2 秒用户时间做完测试，常驻内存 2MB。Bigloo 2.4b 用了 36.3 秒，常驻内存 34 MB。给 Scheme 48 v0.57 一亿字的堆空间，它花了 652.9 秒。

须提醒读者，最新版 Chez Scheme 的这些加速，当然是就这项压力测试而言的。用宏用得不那么厉害时，性能的差别就没那么显著了。不过有一点倒可以断定：从相应的 Scheme 函数机械地导出 syntax-rule 宏，是可行的。得到的宏在有些平台上展开起来也许很慢，但它们并非天生就慢。精心设计、优化过的宏展开器，应付这些编译成 syntax-rule 的宏并不费什么劲。

=== 版本

当前版本为 1.1，2002 年 9 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/syntax-rule-stress-test.scm")[`syntax-rule-stress-test.scm`]（7K） \
压力测试的源代码，装入 Scheme 系统或送给它作为输入即可。

#link("https://okmij.org/ftp/Scheme/Eratosthenes-sieve-macro.txt")[USENET 文章 Scheme->syntax-rules \[Was: hygienic macro primality tester\]]（纯文本文件） \
发表于 comp.lang.scheme 新闻组，2002 年 7 月 15 日（星期一）20:25:53 -0700。 \
文章解释了埃拉托斯特尼筛法在 Scheme 中的非纯函数式和纯函数式的实现，用从 Scheme 到 syntax-rules 的编译器把纯函数式的实现转换成 syntax-rules。

#link("https://okmij.org/ftp/Scheme/macros.html#syntax-rules-compiler")[A Scheme -to- syntax-rules compiler]

#link("http://www.scheme.com/")[www.scheme.com] \
Cadence Research Systems 和 Chez Scheme 的主页。从这里可以得到 Chez Scheme 的免费版（Petite Chez Scheme）。

== 怎样用 syntax-rules 写出看似不卫生、引用不透明的宏

这篇论文详细说明，人们口耳相传的关于 R5RS 宏的卫生性和引用透明性的说法，怎样经不起一番系统的攻击。我们演示的 syntax-rules 似乎能捕获用户的标识符，又容许最近的词法绑定捕获它们自己的标识符。换句话说，我们写出了一些 R5RS 宏，做成了通常认为不可能的事。我们所用的基本手法来自 Petrofsky，即从宏的参数中抽出变量。本文把 Petrofsky 的想法加以推广，用来攻击引用透明性。

这篇论文还说明怎样遮蔽 `lambda` 形式。被遮蔽的 `lambda` 表现得像是染上了病毒。病毒在 `lambda` 体内传播，依次感染别的 `lambda`。每有一次绑定，病毒就重新定义那个正在伪装的宏。这种重定义是使引用在整体上不透明的关键所在。尽管我们到头来把所有绑定形式都颠覆了，却仍然保持了 R5RS 所给出的 Scheme 语义。

本文的新结果在于表明，R5RS 宏的表达力虽说受到了有意的限制，威力仍然大得惊人。我们揭示了人们普遍接受的关于 syntax-rule 宏的非形式化断言中的错误和不确切之处，指出有必要认真地做一番形式化。对实际写程序的人，这篇论文倒是一种鼓励：看来，越来越强有力的 R5RS 宏都是可以写出来的。

=== 版本

当前版本为 2003 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/Dirty-Macros.pdf")[`Dirty-Macros.pdf`]（223K） \
在 ACM SIGPLAN 赞助的第三届 Scheme and Functional Programming 研讨会上发表的论文的扩充版。2002 年 10 月 3 日，美国宾夕法尼亚州匹兹堡。

#link("https://okmij.org/ftp/Scheme/Dirty-Macros-talk.pdf")[`Dirty-Macros-talk.pdf`]（104K） \
在这次研讨会上的报告。2002 年 10 月 3 日，宾夕法尼亚州匹兹堡。

== 把 `setf`——一个多态的、通用的赋值器——写成一个简单的 Scheme 宏

一篇讨论怎样在 Scheme 中使用和实现类似 LISP 的 `setf` 特殊形式的文章。下面是 `setf!` 的例子：

```scheme
> (define al '((1 "one") (2 "two")))
> (assv 1 al)
(1 "one")
> (setf! (cadr (assv 1 al)) "-one-")
> (assv 1 al)
(1 "-one-")
```

```scheme
> (tree-ref tree #f #f)
a
> (setf!
     (tree-ref tree #f #f) 'x)
> (tree-ref tree #f #f)
x
```

文章里还有更多例子，并给出了 `setf!` 的完整实现，写成一个简单的 Scheme 宏。

=== 版本

当前版本为 1.0，1998 年 7 月 7 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/setf.txt")[给出更多例子和实现的 USENET 文章]（纯文本文件） \
题为 setf -- a polymorphic, generic setter -- as a simple Scheme macro，发表于 comp.lang.scheme 新闻组，1998 年 7 月 7 日（星期二）16:18:18 GMT。

#link("https://okmij.org/ftp/Scheme/macros.html#map-set")[How to map `set!`]

== R5RS 宏的一个阴暗角落，规范没有说清楚的地方

R5RS 对 syntax-rules 的行为——特别是对那些将在顶层出现的标识符的改名——没有规定完全。宏展开器的不同实现在这方面很不相同。

下面有个能说明问题的测试。它是一条定义 `letrec` 的 syntax-rule（从 R5RS 第 7.3 节原样取来），只改了一个地方：把片段

```scheme
(let ((var1 <undefined>) ...)
         (let ((temp1 init1) ...)
           (set! var1 temp1)
           ...
           body ...)
```

换成“等价”的代码：

```scheme
(begin
  (define var1 #f) ...
  (define temp1 init1) ...
  (set! var1 temp1) ...
  body ...))
```

我们还把名字改成了 `letrec1`，以免和标准的 `letrec` 混淆。如果在顶层使用 `letrec1`，而且不计较它对全局名字空间的污染，我们大概会期待 `letrec1` 和 `letrec` 在语义上等价。

果真如此吗？为了检验这个说法，我们对下面的表达式求值：

```scheme
(letrec1 ((x 1) (y 2)) (display (+ x y)) (newline))
```

结果，这个表达式可能打印 3，可能打印 4，也可能报变量未绑定的错。你不妨把下面提到的文件装入自己的 Scheme 系统试试。就这项测试而言，现有的 Scheme 系统几乎平均分成了三类。

- 打印 `3` 的有：Scheme48、Chez Scheme、MIT Scheme 7.7.1、Chicken。
- 打印 `4` 的有：PLT Scheme 202、SCM（用自带的宏展开器）、Gauche Scheme、Gambit（用 Hieb 和 Dybvig 实现的 syntax-rules/syntax-case）、Al Petrofsky 的可移植宏展开器。
- 报变量未绑定的错的有：用 Will Clinger 的展开器（又叫 Macros that work）的 SCM、Petite Chez Scheme 6.0a、Bigloo 2.4b。

不但如此，Richard Kelsey 在讨论中还提出，这种“非确定性”的行为是与生俱来的，根源在于顶层定义到底算不算绑定出现，R5RS 认可这里可以不确定。不过得指出，SCM 随所用宏展开器的不同而给出两个不同的答案。看来，要紧的不是 Scheme 系统怎样对待顶层的 `define`，而是宏展开器#emph[以为]底下那个系统怎样对待顶层的 `define`。

Scheme 的顶层的确规定得不够清楚，处处是陷阱。好在现在我们倒可以借此追溯各种 Scheme 实现里的宏展开器的谱系了。

=== 版本

当前版本为 1.1，2002 年 12 月 19 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/syntax-rule-dark-corner.scm")[`syntax-rule-dark-corner.scm`]（3K） \
测试的源代码。

#link("http://groups.google.com/groups?th=b17b7b498cb83075")[Google 上的讨论] \
从讨论中可以看出这道谜题的来历。

== 把 `quote` 写成宏

`quote` 到底有多基本？真能把 `quote` 实现为宏，一点儿也不作弊吗？下面的文章给出了肯定的答复。我们定义了一个低层宏 `my-quote`，行为和 `quote` 一模一样，自己却不用 `quote`。也不用任何别的特殊形式，除了原样的或加了语法糖的 `lambda`（即 `let`、`cond`）。这个宏用到一个 R5RS 函数 `string->symbol`，那是个普通的 Scheme 函数。

这样，文章就说明了 `quote` #emph[不是]一个原始构造。因此，实现者尽可以从他的 Scheme 系统的核心中去掉 `quote`。

宏 `my-quote` 的行为和 Scheme 自带的 `quote` 丝毫不差：

```scheme
(append (my-quote (1 2 3)) (my-quote ()) (my-quote (4))) ;=> (1 2 3 4)
(symbol? (my-quote abcdef)) ; => #t
```

=== 版本

当前版本为 1.0，2001 年 5 月 9 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/quote-as-macro.txt")[给出实现和更多例子的 USENET 文章]（纯文本文件） \
题为 Quote as a macro，发表于 comp.lang.scheme 新闻组，2001 年 5 月 10 日（星期四）01:00:27 +0000。

== 怎样对 `set!` 做 `map`

下面的文章讲怎样#emph[重载] `set!`，让我们能这样写：

```scheme
(set! (if (< x y) x y) 3.1415)
```

我们甚至可以对

```scheme
(map (lambda (var val) (set! var val))
  (list x y z) (list 1 2 3))
```

求值，来改变与变量 `x`、`y`、`z` 关联的值。我们照样可以用 `set!` 去变更普通的绑定，如 `(set! u (+ x y))`。

=== 版本

当前版本为 1.0，2002 年 6 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/map-set.txt")[给出更多例子和实现的 USENET 文章]（纯文本文件） \
题为 How to map a set! \[Was: How to play with the first arg of set! ?\]，发表于 comp.lang.scheme 新闻组，2002 年 6 月 23 日（星期日）19:03:25。

== 带关键字参数（带标号的参数）的宏

许多语言都有带标号的参数（又叫关键字参数），例如 Tcl/Tk、OCaml、Perl。可以说，这也给它们增添了表达力。有些 Scheme 系统实现了 DSSSL 扩展，让我们能把参数按任意顺序，以关键字和值组成的序对传给过程。哪个参数得哪个值，一目了然。写程序的人不必把过程参数的确切顺序背下来。如果默认值合用，甚至可以略去几个参数。

可惜，给宏传参数还是得按位置。即便有 DSSSL 扩展，它也不适用于特殊形式。本文给宏和过程引入了可移植的、#emph[符合 R5RS 的]关键字参数（带标号的参数）。标号与值组成的序对可以任意排列，有默认值的参数可以略去，必需的带标号的参数则一定要给出。我们用一个元宏来实现带标号的参数。它取一个普通宏（按位置传参的宏）的名字和它的参数说明，定义一个新宏，接受带标号的参数。#emph[凡是]可以用来辨认东西的，都能当标号。最简单的情形，标号是个标识符。不过字符串、数、字符、DSSSL 关键字（如果有的话），全都能用作标号。文章举了许多例子。要是给一个参数用字符串作标号，这个字符串就成了该参数的文档。这套办法也可以用在普通过程上。于是，即使系统不支持 DSSSL，我们也能给（一阶）函数用上关键字参数。

下面举几个有意思的例子。第一个例子让一个普通过程接受关键字参数，关键字用的是字符串。关键字的解析在宏展开时完成。

```scheme
(gen:define-labeled-arg-macro llookup
  (lookup
       ; 下面是 lookup 三个参数的描述符
    ("the predicate" eq?) ; 默认值为 eq?
    ("key")               ; 没有默认值：这个参数必不可少
    ("the associative list") ; 同上
))
```

这样一来，应用本身就说明了自己的用法：

```scheme
(llookup
  "the associative list" '((a 1) (b 2))
  "key" 'b)
; ==> (b 2)
```

任何数据都可以当标号，连字符和布尔值也行。用布尔值来标明标准特殊形式 `if` 的两个分支，看来尤其合适：#footnote[译注　下例照录原文。按上文的约定，最后一次调用应当写作 `(lif #t "OK" #\? (positive? x) #f (/ x 0))`，即把 `"OK"` 的右引号从测试表达式之后移到它之前。]

```scheme
(gen:define-labeled-arg-macro lif ; if 的关键字参数变体
  (if         ; 按位置传参的特殊形式：普通的 if
    (#\?)     ; 字符 ? 标明测试表达式
    (#t)      ; then 分支，必需
    (#f 17)   ; else 分支，可选
))

(let ((x 1)) (lif #t "OK #\? (positive? x) " #f (/ x 0)))
; ==> "OK"
```

=== 版本

当前版本为 1.0，2004 年 5 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/keyword-arg-macro.txt")[给出更多例子和自足的实现的 USENET 文章]（纯文本文件） \
全部代码都符合 R5RS，在 Petite Chez Scheme 6.0a、scheme48 和 SCM 上测试过。 \
题为 Macros and procedures with labeled arguments，发表于 comp.lang.scheme 新闻组，2004 年 5 月 2 日（星期日）16:14:04 -0700。

#link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[Functional XML parsing framework] \
处理关键字的元宏 `ssax:define-labeled-arg-macro` 出现在 SSAX XML 解析器的主模块 `SSAX.scm`（5.0 版）中。那个文件给出了一个带标号参数的宏的“工业级”例子，即 `ssax:make-parser`。这个解析器符合 R5RS，能在许多 Scheme 平台上运行。有兴趣的读者在 `SSAX.scm` 里还可以找到另外几个奇特的 R5RS 宏。

#link("https://okmij.org/ftp/Scheme/misc.html#keyword-args")[Implementing keyword and default arguments, function's resource database]

== syntax-rules 的图灵完备性与卫生性

有人声称，syntax-rules 的图灵完备性使得宏的卫生性无法强制保证。人们或许会想，凭借图灵完备的威力，我们可以在 syntax-rules 之上实现一个不卫生的宏展开器。于是，据说我们见到一个宏调用 `(foo expr)`，就无法肯定展开式是否满足卫生条件。

我们形式地证明，上述结论并不能这样推出：即使我们容许一个用图灵完备的系统表达的未知的宏处理我们的代码，也#emph[并非什么都说不准了]。这取决于宏系统。

事实上，考虑 R5RS 宏系统的一个真子集，规定 `define-syntax`、`let-syntax` 和 `letrec-syntax` 不得出现在任何一条 syntax-rule 的模板中。这样，所有语法变换器的集合，在宏展开开始以前就已知道。这样的宏系统保持宏展开的卫生条件。Kohlbecker、Friedman、Felleisen 和 Duba 在 Hygienic macro expansion（1986）中把这个条件定义为：“生成的标识符，若在完全展开的程序中成了绑定出现，就只许绑定在同一转写步骤中生成的变量。”那篇论文对一个同我们这里的等价的宏系统，形式地证明了这个条件。然而，这样的宏系统是图灵完备的：我们可以用受限的 R5RS 宏写一部图灵机。下面的代码展示了这个构造性证明。

所以，即使我们把代码包在一个用图灵完备的系统表达的、我们一无所知的宏里，仍然有可能确信宏展开的卫生条件得到了保持。

=== 版本

当前版本为 1.1，2003 年 9 月 16 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/turing-completeness-limited-macros.scm")[`turing-completeness-limited-macros.scm`]（5K） \
源代码和测试。 \
图灵机的有限控制器是一组简单的 syntax-rules。纸带实现为一对表：一张表描述从纸带开头直到当前位置的部分。另一张表表示从当前位置往后的纸带。详情见代码中的注释。 \
作为例子，代码实现并测试了两部具体的图灵机：一部做自然数加法（用一进制），另一部是判定机。后者判定纸带上两个用作界符的空白之间，记号的个数是偶数还是奇数。

这段代码在 USENET 文章 Turing-completeness of simple syntax-rules 中介绍过。发表于 comp.lang.scheme 新闻组，2003 年 9 月 15 日（星期一）22:14:40 -0700。

== 怎样用 syntax-rules 写 `symbol?`

我们给出一个用 syntax-rule 写的宏谓词，它可以应用于#emph[任意]表达式，正确而可靠地判定这个表达式是不是符号字面量，而不是序对、向量、字符串字面量、数值字面量等等。光是有这么个谓词，就已经出人意料、有悖直觉了。为求完整，也供参考，我们还给出两个检验标识符同一性的宏谓词：`id-eq??` 和 `id-eqv??`。

syntax-rules 能判定某些参数在字面上是什么类型：序对、向量、空表、布尔值。我们还可以写一条 syntax-rule，检验它的参数是不是#emph[某个特定的]数、#emph[某个特定的]字符、#emph[某个特定的]字符串。一条 syntax-rule 却不能判定它的参数是不是#emph[一个]字符串，或是不是#emph[一个]整数。

很长一段时间里，我一直以为我们写不出一条 syntax-rule 来检验它的参数是不是#emph[一个]符号。具体地说，我想要一个相当于库函数 `symbol?`、却在宏展开时用的东西。为了不和库函数混淆，我们把这个宏叫作 `symbol??`。这个宏应该取三个参数：任意一个语法形式和两个 continuation，即 `kt` 和 `kf`。宏 `symbol??` 当且仅当第一个参数是符号时展开为 `kt`。只要参数是符号以外的#emph[任何东西]，就展开为 `kf`。我一直相信，用 syntax-rules 不可能写出这样一个宏 `symbol??`——直到 2003 年 8 月我把它写了出来。

```scheme
(define-syntax symbol??
  (syntax-rules ()
    ((symbol?? (x . y) kt kf) kf)       ; 是序对，不是符号
    ((symbol?? #(x ...) kt kf) kf)      ; 是向量，不是符号
    ((symbol?? maybe-symbol kt kf)
      (let-syntax
        ((test
           (syntax-rules ()
             ((test maybe-symbol t f) t)
             ((test x t f) f))))
        (test abracadabra kt kf)))))
```

这个宏基于如下观察：设形式 `F` 是一个标识符，syntax-rule 模式 `P` 可以是字面标识符以外的任何东西。那么 `P` 能匹配 `F`，#emph[当且仅当] `P` 是标识符（符号）。这个宏的最终形式采纳了 Al Petrofsky 在 USENET 的一次讨论中提出的一项改进。

=== 版本

当前版本为 1.2，2003 年 10 月 1 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/macro-symbol-p.txt")[How to write symbol? with syntax-rules]（纯文本文件） \
文章里有详细的解释、同 defmacro 和 syntax-case 的比较、源代码和测试用例。 \
发表于 comp.lang.scheme 新闻组，2003 年 9 月 30 日（星期二）12:03:44 -0700。

#link("https://okmij.org/ftp/Scheme/util.html#assert")[An `assert` macro with informative reports on failure] \
有了 `symbol??` 这条 syntax-rule，好的 `assert` 形式终究可以用 R5RS Scheme 写出来了。

#link("https://okmij.org/ftp/Scheme/assert-syntax-rule.txt")[A good assert macro, now as a syntax-rule]（纯文本文件） \
文章举了几个例子来说明 `assert` 宏，并给出完整的实现。代码包括几条通用的 syntax-rules，如 `id-memv??`、`symbol??` 和 `k!reverse`，还包括给定任意 Scheme 表达式、算出其中出现的所有标识符组成的表（不含重复项）的 syntax-rules。我们自始至终用的都是轻量级的 CPS 风格的 syntax-rule 宏。 \
发表于 comp.lang.scheme 新闻组，2003 年 10 月 14 日（星期二）11:53:09 -0700。

== 用 syntax-rules 做 CPS 变换和 β 正规化：把宏展开器当作证明辅助工具

证明关于反复应用 `call/cc` 的那个定理，宏展开器帮了大忙。证明依赖一次相当繁琐的 CPS 变换，几乎到了人的耐心所能忍受的极限。手工做复杂的 CPS 变换，出错容易，查错难。为了简化证明，也为了增加我们对证明的信心，我们写了一个 syntax-rule 宏，对项做 CPS 变换。这个宏很简单，正确性一目了然。可惜，CPS 变换做得简单，就会引入许多管理性的可约式，得到的项很难分析。因此我们又实现了一个 syntax-rule 宏，把项化为正规形，归约掉管理性的可约式。后面这个宏起着 lambda 演算器的作用。

=== 参考文献

#link("https://okmij.org/ftp/continuations/undelimited.html#fix-callcc")[Self-application as the fixpoint of `call/cc`]（已收入本文集的《不定界 continuation 是余值而不是函数》）

== 把 `lambda` 当作库语法

`lambda` 是一种基本的语法形式吗？能不能用别的什么东西来改写 `lambda`？能不能用 syntax-rules 重新实现顶层的 `lambda`？本文说明我们能。这样一来，我们就有办法重载顶层的 `lambda` 了，可以用来跟踪程序，也可以用来捣蛋。R5RS 的宏系统再一次出乎我们的意料。

在文章里，我们重载 `lambda` 来跟踪一切显式的和隐式的 lambda 应用。隐式的应用来自 `let` 形式的使用。我们在顶层这样重载 `lambda`：

```scheme
(define-syntax lambda
  (syntax-rules ()
    ((lambda bindings body1 body2 ...)
     (make-lambda bindings
       (display "Entering lambda: ") (display 'bindings)
       (display " of values ") (display (list . bindings))
       (display "Happy Holidays!") (newline)
       (begin body1 body2 ...)))))
```

这篇文章落在 R5RS 的灰色地带。R5RS 不保证我们重载 lambda 的办法在每个 Scheme 系统上都管用。另一方面，R5RS 也没说我们的办法是错的。套用 Niels Bohr 的话，这种重载 lambda 的手法就可以叫作“非平凡的”了。这个手法在 Scheme48 和 Bigloo 2.4b 上测试过。作些改动，这些例子在 Petite Chez Scheme 上也能用。Matthias Radestock 在一篇回帖中解释了 Chez Scheme 那种行为的缘由：它把顶层的 `let-syntax` 和 `letrec-syntax` 当作拼接构造，和顶层的 `begin` 类似。他指出，这个派生的 lambda 很可能是第一个表明 `let-syntax` 的拼接行为会损失表达力的例子。

=== 版本

当前版本为 1.0，2003 年 12 月 28 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lambda-derived.txt")[给出更多例子和实现的 USENET 文章]（纯文本文件） \
题为 lambda as a \_library\_ syntax，发表于 comp.lang.scheme 新闻组，2003 年 12 月 28 日（星期日）16:05:43 -0800。

== 把运行时宏当作模式匹配库

本文说明，运行时确实有宏。宏——即语法变换器和语法对象——可以存在变量里，传给普通过程，在运行时应用。我们举三个例子。最后一个例子只用 syntax-rules，而且写的时候格外留心，务求没有一处同 R5RS 相抵触。这个例子在 Scheme48、Petite Chez Scheme、SCM 和 Gauche 上都能运行，演示了怎样在运行时使用 syntax-rules 的模式匹配机制。

例如，对下面的表达式求值，就编译了一个变换器，并把结果同名字 `foo` 关联起来：

```scheme
(compile-pattern 'foo (list '(_ (x ...) (y ...)) ''((x y) ...)))
```

以后就可以把 `foo` 应用到一个 S 表达式上，得到变换后的 S 表达式：

```scheme
(display (apply-pattern 'foo (list (list 10 20 30) (list 1 2 3))))
```

这会打印出想要的结果 `((10 1) (20 2) (30 3))`。

=== 版本

当前版本为 1.0，2004 年 1 月 28 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/run-time-macros.txt")[给出更多例子的 USENET 文章]（纯文本文件） \
题为 First-class macros: pattern-match at run-time，发表于 comp.lang.scheme 新闻组，2004 年 1 月 28 日（星期三）20:30:54 -0800。

== 可移植的 R5RS syntax-rule 跟踪器

开发复杂的 syntax-rules 时，我们也许想看看中间几步展开的结果。有些 Scheme 系统可能有跟踪宏的设施，比如 `expand1`。下面介绍一个小窍门，极其简单，也不完全通用，却颇有用，能让我们看到宏展开的中间结果。这个办法应该在任何 R5RS Scheme 中都管用：

```scheme
(define-syntax mtrace
  (syntax-rules ()
    ((mtrace x)
     (begin
      (display "Trace: ") (write 'x) (newline)
      x))))
```

我们可以用 `mtrace` 把一个宏表达式，或者一条 syntax-rule 的模板部分，括起来。下面的文章举例说明了怎样用 `mtrace` 来跟踪一个复杂的递归宏——`letrec`——的展开。

=== 版本

当前版本为 1.0，2004 年 11 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/macro-trace.txt")[给出更多例子和实现的 USENET 文章]（纯文本文件） \
题为 Re: See results of macro expansion，发表于 comp.lang.scheme 新闻组，2004 年 11 月 2 日（星期二）17:15:22 -0800。

== 宏展开时的环境和用作标识符的 S 表达式

我们引入宏 `make-env`，用它来维护一个宏展开时的环境。我们可以在这个环境中绑定值（把值同键关联起来），再按键查出值来。这个环境用的是词法作用域。我们可以用一个绑定遮蔽另一个。例如：

```scheme
(make-env
 (bind ((a 1))
   (bind ((b 2))
     (list (lookup a) (lookup b)
       (bind ((a 3))
         (list (lookup a) (lookup b)))))))
```

这个例子看起来、用起来，`bind` 都好像就是 `let`。可是，绑定和查找都发生在宏展开时。上面整段代码展开成这样：

```scheme
; ==> (list 1 2 (list 3 2))
```

我们把宏展开时的环境用在了一个不同寻常的地方：写程序时，拿 S 表达式而不是符号当标识符。程序是个闭项。把所有标识符都做 α 改名，程序的意义不变。因此，标识符不必非是符号不可。只要能比较相等，什么都行。是 Al Petrofsky 向我指出了这个关键之处。下面的宏 `make-env1` 把这个想法推广到拿表当标识符：这个宏维护一个语法环境，键是 S 表达式，值是相应的标识符。例如，下面是#emph[正确的] Scheme 代码：

```scheme
(make-env1
 (lambda ((id a b c))
   (lambda ((id a b))
     (list (id a b c) (id a b)
           '(id a b x) '(id a b) 'x))))
```

它的宏展开式等价于

```scheme
(lambda (temp~1)
  (lambda (temp~2)
    (list temp~1 temp~2
       'abx 'ab 'x)))
```

`(lambda ((id a b ...)) body)` 这一形式把键 `(a b c ...)` 绑定到值 `temp~xxx`。这个值是 syntax-rules 宏生成的一个临时的、染了色的标识符。卫生性保证这些标识符是唯一的。宏 `make-env1` 把 `(lambda ((id a b ...)) body)` 改写成 `(lambda (temp~xxx) re-written-body)`。我们确实可以在 lambda 的体里用像 `(id a b ...)` 这样的复合标识符。这里 `id` 和“查找”同义。在#emph[当前环境]（由 `make-env1` 隐式维护）中展开 `id`，就会把 `(id a b ...)` 换成相应的值——标识符 `temp~xxx`——它正是 lambda 所绑定的那一个标识符。这是让整套办法行得通的关键条件。

拿复杂的 S 表达式表示标识符，目的在于这样的表达式可以用 syntax-rules 来操纵。我们真的能写出拼接标识符的 syntax-rule 宏。下面提到的代码做的恰是这件事。

=== 版本

当前版本为 1.2，2002 年 6 月 12 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/Dirty-Macros-talk.pdf")[`Dirty-Macros-talk.pdf`]（104K） \
How to Write Seemingly Unhygienic and Referentially Opaque Macros with Syntax-rules. \
第三届 Scheme and Functional Programming 研讨会上的报告。2002 年 10 月 3 日，宾夕法尼亚州匹兹堡。 \
从第 45 页开始讲宏展开时的环境。

#link("https://okmij.org/ftp/Scheme/dirtier-macros.scm")[`dirtier-macros.scm`]（8K） \
源代码和测试。

#link("https://okmij.org/ftp/Scheme/define-struct.html")[How to build ‘identifiers’ with syntax-rules] \
#link("https://okmij.org/ftp/Scheme/universally-CooL-symbols.html")[Portable case-sensitive symbols, and the meaning of identifiers] \
这两个链接展示了“扩展的”标识符这个想法的实际应用：可移植的、区分大小写的符号，以及用 syntax-rules 实现 `define-structure` 宏。

== 参数化的语法：运行时没有解释开销的解释器

用 Scheme 写解释器，借此实现领域专用语言，是教科书上的典型应用。即使源语言实质上就是 Scheme 本身（的一个子集），我们也可能想写个解释器：也许因为源语言的求值顺序不同于宿主 Scheme 系统的，也许因为我们要加上跟踪的功能，也许因为我们想用非标准的方式解释 Scheme 表达式。部分求值和许多程序分析，比如数据流和控制流分析，都能表述为非标准的、抽象的解释。

解释器在表示成数据结构的源语言表达式上做 fold。因此，运行时它得反复遍历表达式，辨认出原始的表达式形式，再分派给各自的处理例程：这就是“按语法分派”。分派是所谓“解释开销”的一个来源。假如源语言和宿主系统唯一的区别在于标准库函数的语义，我们可以把源语言表达式变成一个 thunk，编译好，再用 `set!` 重新定义标准库函数，然后求值。现在源语言表达式能“全速”运行了——差不多吧。在编译源表达式的时候，必须告诉编译器不要内联标准函数，否则重新定义它们就不起作用了。因此，间接调用标准函数的开销依然存在。要是我们想重新定义 `if`、`lambda` 或应用这样的特殊形式，例如要规定某一种求值顺序，那么这种减少开销的办法就不适用了。

我们说明怎样避免在运行时按语法分派，怎样对特殊形式做抽象，赋予 `lambda`、应用等种种非标准的含义来解释一个表达式。代码用 R5RS Scheme 写成。关键在于把按语法分派放到宏展开时做。我们给出一个 R5RS 宏 `xlate`，它取一个表达式和一个环境。环境是一张关联表，给出了内置构造、库函数和特殊形式（包括应用）的解释。宏 `xlate` 遍历给定的源语言表达式，辨认出原始形式，把环境当作代换，替换这些原始形式。得到的 Scheme 表达式（其中内置构造和特殊形式已有了新的定义）可以照常交给宿主 Scheme 系统求值或编译。为避免在变量环境中查找的开销，我们用高阶抽象语法。

第一个例子是标准解释：我们解释一个 Scheme 表达式，就和宿主 Scheme 系统对它求值一样。下面的翻译就是恒等变换。

```scheme
(define-syntax standard
  (syntax-rules ()
    ((standard exp)
      (let-syntax
        ((id  (syntax-rules () ((id x) x)))
         (app (syntax-rules () ((app x . xs) (x . xs)))))
        (xlate
          (("inj" id) ("*" *) ("sub1" (lambda (x) (- x 1)))
           ("zero?" zero?)
           ("lambda" id) ("app" app) ("seq" begin))
          exp)))))

(standard ((lambda (x) (* (x 2) 3)) (lambda (n) (* n n))))
; 12
```

一个极简单的非标准解释是数一数表达式中“构造子”的个数。现在每个表达式，连同 lambda 表达式在内，求值都得到一个整数。我们不再把抽象当作值。

```scheme
(define-syntax count-ctr
  (syntax-rules ()
    ((count-ctr exp)
      (let ((ctr1 (lambda (x) 1))
            (op   (lambda args (apply + 1 args))))
        (xlate
          (("inj" ctr1) ("*" op) ("sub1" op) ("zero" op)
           ("lambda" (lambda (f) (+ 1 (f 0)))) ; 变量算作 0
           ("app" op) ("seq" op))
          exp)))))

(count-ctr (lambda (x) (* x 2)))
; 3    变量算作 0, lambda 算作 1

(count-ctr ((lambda (x) (* (x 2) 3)) (lambda (n) (* n n))))
; 8
```

在这个非标准解释下，我们一直用的那个例子求值得到 8，因为里面有两个 `lambda`、两个字面常量、两次乘法和两次应用。

我们的主要例子是分别按值调用、按引用调用和按名调用这几种求值策略，对源语言表达式求值。我们还可以做部分求值和 CPS 转换，正如那篇关于 tagless-typed 的论文所述。

=== 版本

当前版本为 1.2，2009 年 7 月 4 日。最初的版本为 2007 年 2 月 1 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/call-by-any.scm")[`call-by-any.scm`]（8K） \
R5RS 源代码和测试。

#link("https://okmij.org/ftp/tagless-final/")[Tagless-Final Style]

#link("https://okmij.org/ftp/tagless-final/cookbook.html#call-by-any")[Parameterizing expressions by the evaluation order]
