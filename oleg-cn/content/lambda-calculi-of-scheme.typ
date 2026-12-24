#import "../common.typ": *

= CL 与 Scheme 内建的四个求值器各是什么 lambda 演算 <oleg-lambda-calculi-of-scheme>

#note[原文：#link("https://okmij.org/ftp/Scheme/lambda-calculi-of-Scheme.txt")[Lambda-calculi of four built-in CL/Scheme evaluators]，1999 年 7 月 11 日发布在新闻组 comp.lang.functional、comp.lang.lisp 和 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#bottom-terms")[Four evaluators of CL/Scheme and their bottom terms]（已收入本文集的《Scheme 小小奇趣》）。]

这里有一个简单的观察：CL/Scheme 系统中有四个求值器，即运行时求值器、宏求值器、读取器的语法分析求值器和读取器的词法分析求值器，它们实现了两种不同的 lambda 演算，而且以一种有趣的方式交替出现。

这个层次的一端，是普通的运行时求值器，即解释器。遇到函数应用时，它先对参数求值，然后才执行函数体。也就是说，给定一个含有若干应用的项，先对最内层的应用求值。这种按值调用的 lambda 演算过于急切，因此可能在正规序 lambda 计算器能够成功的地方失败：

```scheme
(define (bottom) (bottom))
(define (first . args) (and (pair? args) (car args)))
(let ((x (first 1 (bottom)))) x)  ==> 不能终止
```

或者用 e-lisp：

```lisp
(defun bottom () (bottom))
(defun first (&rest args) (and (consp args) (car args)))
(let ((x (first 1 (bottom)))) x) ==> Lisp nesting exceeds
max-lisp-eval-depth
```

函数 `first` 其实只使用第一个参数的值，可是运行时解释器仍然对其他参数求值；其中的 `(bottom)` 产生不出任何结果。

Lisp/Scheme 解释器与应用序 lambda 求值器的区别在于，前者总是试图把项归约为值，即归约到不再是应用的东西。遇到应用 `(X Y)`，而 `X` 不是已知的抽象（函数）时，Lisp/Scheme 解释器就失败了。

宏展开器也是 Scheme/Lisp 系统中的求值器，它在编译时工作。有意思的是，它支持另一种求值次序。宏应用并不急于展开自己的参数，而是先展开第一个，即最左边的宏，再重新扫描结果，如果其中还有应用，就依次对它们求值。这种“二次扫描”行为，看来是正规（normal）求值器的特征（双关是有意的）。宏展开器不急于把一切都归约为值：遇到形式 `(X Y)`，而 `X` 不是已知的宏时，展开器就不去动它，正如（正规的）lambda 求值器那样。所以，应用的结果可能是另一个应用，正因为如此，才需要第二遍扫描。

```scheme
(define-macro (bottom) '(bottom))
(define-macro (one) 1)
(define-macro (first . args) (and (pair? args) (car args)))
(define (y) (let ((x (first (one) (bottom)))) x))
(pp y) ==> (lambda () (let ((x 1)) x))
```

可见，前面让按值调用解释器栽了跟头的形式，正规的 lambda 求值器却能归约。

当然，如果在源代码中写

```scheme
(define (z) (let ((x (first (bottom) (one)))) x))
```

编译就永远不会结束。

读取器构造子和井号点（`#.`）也是求值器，只不过在读取时工作。两者都帮助读取器理解特定的字符序列，计算出相应的（内部的）Lisp/Scheme 对象。井号点语法是人们熟悉的 Common Lisp 特性。读取器构造子是它的一种稍受限制的版本，即读取时应用，我正在尝试把它引入 Scheme：

#link("https://okmij.org/ftp/Scheme/read-time-apply.txt")（已收入本文集的《读时应用，以及用它实现的 cond-expand》）

这两个求值器都实现应用序的、按值调用的 lambda 演算，都可能因为急切而吃苦头。

```scheme
; 读取器构造子和相应的井号逗号语法
; 详见上面的链接
(include "read-apply.scm")
(define-reader-ctor 'bottom (letrec ((x (lambda () (x)))) x))
(define-reader-ctor 'one (lambda () 1))
(define-reader-ctor 'first (lambda args (and (pair? args) (car
args))))
(with-input-from-string "#,(first #,(one) 2)" read)
==> 1
(with-input-from-string "#,(first #,(one) #,(bottom))" read)
==> 不能终止
```

所以，连读取你的代码也可能永远不会结束。

同样，与运行时解释器一样，读取时求值器也过于急躁：它们要把每个（读取时的）应用都归约为值，不达目的誓不罢休。

最后，读取器本身又实现了正规序的 lambda 演算。读取和解释输入流，可以看作对下面这个 lambda 演算的项（应用）求值：

```
\c.(p c) #\1 #\2 #\{ #\3 ...
```

其中输入流是 `"12{3..."`，`p` 是解析器抽象。这个项的第一次归约得到应用 `(p #\1)`，它又产生另一个抽象 `\c.(p1 c)`。这里 `p1` 这个函数知道，解析器 `p` 刚刚吃掉了 `#\1`，还想要更多。原来的项变成：

```
\c.(p1 c) #\2 #\{ #\3 ...
```

再归约一次，得到

```
\c.(p12 c) #\{ #\3 ...
```

函数 `p12` 应用于 `#\{` 时，注意到这个定界字符不可能是数的表示的一部分，于是产生：

```
(consume 12 ((p #\{ ) #\3 ... ))
```

这个项含有两个应用：一个是 `consume` 的应用，另一个是 `p` 的应用。正规序计算器从前者开始。如果 `consume` 决定不再读取输入流，就不会去解析字符 `#\{`。相反，按值调用（应用序）的求值器会先设法完整地解析输入流的其余部分。如果字符 `#\{` 是无效的，或者更糟，`#\{` 是一个#emph[底]字符，那就惨了。幸好，Lisp/Scheme 的读取器是正规序计算器，下面的例子可以说明。这个求值器也具有上面提到的、正规求值器特有的“二次扫描”特征，因为读取器宏函数既可以递归地调用 Lisp 读取器，也可以在当前读取的流上回溯。

```lisp
; CL 中的底字符
(set-macro-character #\{
  #'(lambda (stream char)
      (unread-char char)
      (values)))
(read-from-string "12{3") ==> (12 . 2)
```

```scheme
; 在 Gambit 中把 #\{ 变成底字符

(##readtable-char-handler-set!
        (##current-readtable) #\{
                (lambda (re c)
                        (display "damn!\n")
                        (##read-datum re)))
(with-input-from-string "12{3" read) ==> 12
```

请不要试图显式地读取这个底字符，如

```scheme
(with-input-from-string "{3" read)
```

以上例子都在 emacs 中运行过，不过是在不同的缓冲区中（Inferior Gambit 或 `*scratch*`）。
