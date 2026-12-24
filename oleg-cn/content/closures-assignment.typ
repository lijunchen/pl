#import "../common.typ": *

= 闭包、赋值与环境 <oleg-closures-assignment>

#note[原文：#link("https://okmij.org/ftp/Scheme/closures-assignment.txt")[Closures without assignment]，2003 年 5 月 28 日和 29 日发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#closure-misconceptions")[Two misconceptions about closures]（已收入本文集的《Scheme 小小奇趣》）。]

== 没有赋值的闭包

#quote(block: true)[
——能不能举个例子，说明（在纯函数式语言中）有什么事用闭包［原文如此！］能做到，不用闭包就做不到？

——没有什么是离开一等函数［原文如此！］就做不到的。
]

恐怕这里有误解：闭包并不是一等函数的同义词！在 lambda 演算中，抽象是一等的：可以把抽象应用于抽象，得到的结果还是抽象。那里没有闭包，只有代换。诚然，作代换代价很高［\*］，所以推迟代换、按需执行是有道理的。于是人们发明了环境，它就是待作的代换的列表。这样一来，传递抽象时，还要传递那些本应执行却尚未执行的代换，也就是要把环境包（enclose）进去。环境只不过是#emph[惰性的]代换，是一种优化技术。

顺便说一句，即使推迟代换，也不一定需要闭包。只是必须小心，在返回或接受函数对象时，要强制执行待作的代换。这样，函数的部分应用就等价于部分特化。在编译成字节码或即时编译的语言中，这可能是一种可行的策略。

在非纯的语言中，闭包就举足轻重了，因为可变的、被闭包包住的词法变量，可以模拟封装起来的可变状态。Scheme 就是这样起家的：人们发现，带有可变变量的闭包能够模拟 actor。

［\*］代换代价高，原因之一是我们可能对以后要丢弃的项作代换。不过主要的原因在于，朴素地对项 t 作 n 次代换，需要遍历并重建该项 n 次。求值正规化对提高速度大有帮助（往往能消除遍历）。此外，许多系统（如 ACL2）把代换“捆在一起”作。

== 闭包捕获的是什么

David Basil Wildgoose 写道：

#quote(block: true)[我以为，闭包在创建的那一刻就捕获了自己的环境，因此从创建到求值之间状态发生的变化，对它没有影响。这样理解对吗？]

恐怕不完全对。首先要指出，“环境”与“状态”不是同义词。在有些语言中，环境把名字绑定到值；在另一些语言中，环境把名字绑定到位置，位置再绑定到值。可以说这两种映射中的任何一种，或者两者一起，构成了状态。在大多数语言中，状态是可以改变的，或者变更名字与值的绑定，或者改动位置的内容。闭包“捕获”环境，是说它捕获了对相应环境帧的#emph[引用]。如果我们仍然能通过别的引用访问这个环境帧，或者能通过别的绑定访问其中的位置，就能影响闭包。一般来说，闭包并不捕获状态。

```scheme
; 闭包能看到所捕获的环境帧中绑定的变更

(define a 1)

; adda 是闭包，捕获了 a 的绑定
(define adda (lambda (y) (+ a y)))

(display (adda 2)) (newline) ; 打印 3

(define a-old a)
; 变更绑定：a 将绑定到一个新的位置，
; 其中含有值 2
(set! a 2)
(display (eq? a a-old)) (newline) ; 打印 #f：位置变了

(display (adda 2)) (newline) ; 打印 4


; 闭包能看到值的变更（或者说，从位置到值的
; 映射的变更）

; 闭包生成器。返回的结果是一个闭包，它捕获了
; x 与 curry2 第二个参数的绑定
(define (curry2 f x) (lambda (y) (f x y)))

(define cell list)
(define cell-ref car)
(define cell-set! set-car!)

(define b (cell 1))
(define (radd u v) (+ (cell-ref u) (cell-ref v)))

; addb 是闭包。我们看不到 x 的绑定。
; 不过，这个不可访问的名字 x 所绑定的位置，我们可以
; 通过另一个绑定 b 来访问。其实 x 与 b 是别名。
; 对该位置所作的改动，在两个绑定中都能看到。
(define addb (curry2 radd b))

(display (addb (cell 2))) (newline) ; 打印 3

; 变更 b 所指的位置。b 的绑定保持不变，
; 改变的是位置的内容。
(define b-old b)
(cell-set! b 2)
(display (eq? b b-old)) (newline) ; 打印 #t：位置没有变

(display (addb (cell 2))) (newline) ; 打印 4
```
