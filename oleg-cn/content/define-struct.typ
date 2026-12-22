#import "../common.typ": *

= 怎样用 syntax-rules 构造“标识符” <oleg-define-struct>

#note[原文：#link("https://okmij.org/ftp/Scheme/define-struct.html")[How to build ‘identifiers’ with syntax-rules]，作者最后更新于 2004 年 10 月 1 日。]

+ 动机
+ 引言
+ 洞见与示例
  + 取值器和设值器是一等的
+ 解释
+ 可移植的实现
+ “关键字”
+ 其他做法
+ 参考文献

== 动机

人们常常抱怨 syntax rules，其中一条是：它们看上去无法构造名字符合指定模式的标识符。例如，人们认为 R5RS 宏实现不了 define-structure 形式，比如 Gambit-C 3.0 手册里描述的这一种：

#quote(block: true)[
特殊形式：`define-structure name field...` \
define-structure 展开为一组定义，定义下列过程：

- `make-name`——一个 `k` 参数的过程，用 `k` 个字段的值构造一个新记录。
- `name?`——一个过程，检验它唯一的参数是否属于给定的记录类型。
- `name-field`——每个 `field` 对应一个过程，接受一个给定记录类型的值作为唯一的参数，返回记录相应字段的内容。
- `name-field-set!`——每个 `field` 对应一个两参数的过程，第一个参数是给定记录类型的值。第二个参数赋给记录的相应字段，返回 void 对象。

例如：

```scheme
         > (define-structure point x y color)
         > (define p (make-point 3 5 'red))
         > (point-x p)
         3
         > (point-color p)
         red
         > (point-color-set! p 'black)
```
]

`(define-structure point x y color)` 的展开引入了 `point-x`、`point-color-set!` 这样的标识符。这些标识符先前并不存在，而且它们的名字是从 `define-structure` 形式的参数#emph[派生]出来的。R5RS 宏看来合成不了标识符。

== 引言

有时我们确实想写这样一个宏：它的展开定义一些函数，函数名以宏的某个参数为基础。例如，Peter Keller 在 2002 年 12 月 14 日贴到 comp.lang.scheme 上的消息里，想要的正是这个。他想要一个宏 `define-frobnicate`，使得 `(define-frobnicate foo)` 的展开定义函数 `foo-ref` 和 `foo-set!`。他得到的是标准答复：R5RS 宏系统里不可能有参数化的标识符。

真的不可能吗？本页说明怎样写一个 syntax-rule 宏，与 Gambit 的 define-structure 几乎一模一样。字段访问表达式看起来几乎与 `(point-x p)` 相同，只差#strong[一个]字符！而且，在我们的结构里取字段和设字段，与 Gambit 中相应的操作同样高效。我们的取值器和设值器是#emph[一等]值。我们的 define-structure 是 define-record-type 之上的语法糖：记录数据类型的实际实现依靠 SRFI-9。

== 洞见与示例

我们从那个永恒的问题开始：“名字里有什么？”像 `point-x` 这样的字段访问器的名字代表一个（过程）值。我们应用的、存进数据结构的、作为参数或结果传递的，正是这个值。当然还有别的办法指称这个值，例如把它作为一个高阶分派过程的结果。要访问结构 `point` 的字段 `x`，可以写

```scheme
         ((point-dispatcher 'x) p)
         ((point-dispatcher 'x 'set!) 5.0)
```

这种记法有点难看，多了一对括号和几个引号。何况它还带来运行时开销：分派到访问过程这件事现在要在运行时做。这正是宏的用武之地。

宏和下面两个例子的完整定义都在 \[def-struct-code\] 里。第一个例子是：

```scheme
         (display "Example from Gambit-C") (newline)

         (define-structure point x y color)

         (let ((p (make point 3 5 'red)))  ; 比较 (make-point 3 5 'red)
           (display (point x p))           ; 比较 (point-x p)
           (newline)
           (display (point color p))       ; 比较 (point-color p)
           (newline)
           (point color set! p 'black)     ; (point-color-set! p 'black)
           (display (point color p))       ; 比较 (point-color p)
           (newline)
         )
```

要访问 point 的字段，我们写 `(point x p)` 和 `(point color p)`，而不是像 Gambit 中那样写 `(point-x p)` 和 `(point-color p)`。正如许诺的，只差一个字符。我们还写 `make point` 而不写 `make-point`。我们的设值器看起来也和 Gambit 的相似，只是把连字符换成了空格。

=== 取值器和设值器是一等的

取值器、设值器和谓词都是一等值，可以存进数据结构，可以作为参数传给过程。例如：

```scheme
         (display "Example with higher-order functions") (newline)

         (define-structure wish adj noun punct)

         (let ((w (make wish #f #f #f)))
            (for-each
              (lambda (setter value) (setter w value))
              (list (wish adj set!) (wish noun set!) (wish punct set!))
              (list "Happy" "Holidays" "!"))
           (for-each
             (lambda (pred getter)
               (if (pred w) (display (getter w)) (display #\space)))
             `(,(wish ?) ,(lambda (_) #f) ,(wish ?) ,(wish ?))
             `(,(wish adj) #f ,(wish noun) ,(wish punct)))
           (newline)
         )
```

我们要特别指出这一行

```scheme
         `(,(wish adj) #f ,(wish noun) ,(wish punct))
```

这里，访问器 `(wish adj)` 是一个一等值，存进了一个数据结构（表），而这个表又传给了高阶组合子 `for-each`。同样，我们也可以 `apply` 引入的这些“标识符”（Al Petrofsky 在讨论中指出了这一点）：

```scheme
         (define-structure point x y color)
         (make point 3 5 'red)            ; => 一个 point
         (apply (make point) '(3 5 red))  ; => 一个等价的 point
```

这些例子在 Scheme48 上运行。在其他 Scheme 系统上运行这些例子，见下文。

== 解释

宏 `(define-structure point x y color)` 展开为宏 `point` 的定义，以及 point 这个 SRFI-9 记录类型的声明：

```scheme
         (define-record-type rectype
            (maker~2 x y color) predicate~3
            (x getter~4 setter~4)
            (y getter~5 setter~5)
            (color getter~6 setter~6)
         )
```

```scheme
         (define-syntax point
           (syntax-rules (set!~1 color y x ?~3 *make*~2)
             ((point color set!~1) setter~6)
             ((point color set!~1 rec~6 new-val~6) (setter~6 rec~6 new-val~6))
             ((point color) getter~6)
             ((point color arg~6) (getter~6 arg~6))
             ((point y set!~1) setter~5)
             ((point y set!~1 rec~5 new-val~5) (setter~5 rec~5 new-val~5))
             ((point y) getter~5)
             ((point y arg~5) (getter~5 arg~5))
             ((point x set!~1) setter~4)
             ((point x set!~1 rec~4 new-val~4) (setter~4 rec~4 new-val~4))
             ((point x) getter~4)
             ((point x arg~4) (getter~4 arg~4))
             ((point ?~3) predicate~3)
             ((point ?~3 arg~3) (predicate~3 arg~3))
             ((point *make*~2) maker~2)
             ((point *make*~2 . args~2) (maker~2 . args~2))))
```

Scheme48 和其他一些系统允许我们查看宏的展开结果：

```scheme
         > ,expand (point x p)
         '(#{Generated getter 252} p)
```

也就是说，`(point x p)` 展开成对相应取值过程的调用。到取值器的分派在#emph[宏展开]时就完成了。因此，我们的 `(point x p)` 形式在运行时与 Gambit 中的 `(point-x p)` 同样高效。

```scheme
         > ,expand (point x)
         #{Generated getter 252}
```

得到的是一个#emph[标识符]，它绑定到取值过程。我们可以把这个值存进数据结构，作为参数或结果传递。

== 可移植的实现

可惜，上面的例子只能在 Scheme48 上运行。看来我们碰上了 R5RS 宏系统一个规定不清的阴暗角落。详见 \[syntax-rule-dark-corner\]，那里有一个简单的说明性测试。

如果放弃那个靠不住、又规定不清的顶层，就能让例子在任何 R5RS 系统上运行（至少在我电脑上装的四个 R5RS 系统上可以）。改动很小，完整代码见 \[def-struct1-code\]。该文件的注释还说明了怎样在 Scheme48、SCM、Bigloo 和 Chez Scheme 上装入并运行代码。例子现在的样子是：

```scheme
         (define-structure wish (adj noun punct)
         (let ((w (make wish #f #f #f)))
            (for-each
              (lambda (setter value) (setter w value))
              (list (wish adj set!) (wish noun set!) (wish punct set!))
              (list "Happy" "Holidays" "!"))
           (for-each
             (lambda (pred getter)
               (if (pred w) (display (getter w)) (display #\space)))
             `(,(wish ?) ,(lambda (_) #f) ,(wish ?) ,(wish ?))
             `(,(wish adj) #f ,(wish noun) ,(wish punct)))
           (newline)
         ))
```

它与先前的代码只差一个括号的位置，能可移植地打印出想要的结果。

== “关键字”

define-structure 宏与“关键字”配合得天衣无缝——即使在不支持 DSSSL 的 Scheme 系统上也是如此。

在原文章的讨论中 \[Usenet-discussion\]，Al Petrofsky 写道：

#quote(block: true)[
我认为这种技术最大的缺点……是不能把字段名用作局部变量，例如：

```scheme
         (let ((x (point-x foo)))
           (if (= x (point-x bar))
             <something>))
```

要让 `(point x bar)` 这样的宏调用起作用，`x` 就不能被遮蔽。因此，你的系统并不比单纯的 srfi-9 好多少，至少在这一点上是如此：结构类型的每个字段都要用掉顶层地址空间里的一个名字。
]

这正是“关键字”的用武之地。关键字——至少真正的 DSSSL 关键字——本来就不该用作标识符，而是用作符号标号，特别是参数表标号和字段标号。因此，使用“关键字”并不消耗标识符的供应。而且，用“关键字”作字段标号，代码也更好看。还是用前面那份代码 \[def-struct1-code\]，下面的片段能运行并打印出预期的结果——在 SCM（它没有 DSSSL 关键字）、Petite Chez Scheme（不支持关键字）和 Bigloo（它#emph[确实]支持关键字）上都是如此。类似的代码在 Scheme48（同样不支持关键字）上也能运行。

```scheme
         (define-structure point (x: y: color:)
         (let ((p (make point 3 5 'red)))   ; 比较 (make-point 3 5 'red)
           (display (point x: p))           ; 比较 (point-x p)
           (newline)
           (display (point color: p))       ; 比较 (point-color p)
           (newline)
           (point color: set! p 'black)     ; (point-color-set! p 'black)
           (display (point color: p))       ; 比较 (point-color p)
           (newline)
         ))
```

最妙的是：我们不需要对代码或顶层做任何事情——不需要 DSSSL 支持，在没有关键字的系统上也不需要引入标识符 `x:`、`y:` 等等。它在哪里都#emph[直接就能用]。

== 其他做法

与 Al Petrofsky 关于 CooL 符号的讨论，引出了用 syntax rules 模拟参数化标识符的另一种做法 \[CooL-symbols\]。文章 \[S-exp-as-identifiers\] 展示了怎样用 syntax rules 真正地拼接“标识符”。后一种做法提出了“什么是标识符”这个问题——许多关于卫生宏的论文都讨论过这个问题。这种做法是 Kohlbecker 改名算法顺理成章的产物。该算法依赖于程序的源形式与宏展开后的形式之间的差别——我们可以反过来利用这个差别。例如，源程序中的标识符甚至不必是符号！还要认识到，核心求值器对下面这个表达式

```scheme
          ((lambda (voltage resistance) (/ voltage resistance)) 110 10)
```

和对这个表达式

```scheme
           ((lambda (i~124~10 i~123~10) (/ i~124~10 i~123~10)) 110 10)
```

求值，同样乐意。的确，作为闭项的程序在 α 改名下是不变的。

== 参考文献

\[def-struct-code\] #link("https://okmij.org/ftp/Scheme/def-struct.scm")[def-struct.scm]（5K） \
define-struct 的代码，适用于 Scheme48

\[def-struct1-code\] #link("https://okmij.org/ftp/Scheme/def-struct1.scm")[def-struct1.scm]（6K） \
可移植的 define-struct 代码

\[syntax-rule-dark-corner\] #link("https://okmij.org/ftp/Scheme/macros.html#syntax-rule-dark-corner")[A dark, under-specified corner of R5RS macros]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

\[CooL-symbols\] #link("https://okmij.org/ftp/Scheme/universally-CooL-symbols.html")[Portable case-sensitive symbols, and the meaning of identifiers]（已收入本文集的《可移植的、区分大小写的符号，以及标识符的意义》）

\[S-exp-as-identifiers\] #link("https://okmij.org/ftp/Scheme/macros.html#macro-expand-time-env")[Macro-expand-time environments and S-expressions as identifiers]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

\[Usenet-discussion\] How to build "identifiers" with syntax-rules: define-structure as a R5RS macro \
本页所依据的原文章及其 USENET 讨论。文章于 2002 年 12 月 19 日星期四 13:42:19 -0800 贴在 comp.lang.scheme 上。
