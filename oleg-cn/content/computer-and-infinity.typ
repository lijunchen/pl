#import "../common.typ": *

= 计算机与无穷 <oleg-computer-and-infinity>

#note[原文：#link("https://okmij.org/ftp/Computation/computer-and-infinity.txt")[Re: Acyclic infinite lists and Cantor]，1999 年 10 月 8 日发布在新闻组 comp.lang.scheme 和 comp.lang.functional 上。相关文章见 #link("https://okmij.org/ftp/Computation/uncountable-sets.html")[Infinite and uncountable data structures]（已收入本文集的《非循环的表与不可数的树》）。]

程序设计语言能不能表达无穷集，乃至不可数集？如果能，又有什么用处？

要判断计算机能不能“处理无穷”，看来有必要回想一下计算究竟是什么。任何计算都不过是符号操作。手头有一串符号，还有一些规则，允许把某种符号组合替换成另一种组合。对输入的符号串反复应用规则，直到没有规则可用为止（或者直到替换得足够多、甚至太多为止）。

算术计算也是符号操作。乘法表就是个好例子：它其实是一组规则，告诉我们怎样把序列“a \* b”替换成另一个符号“c”（这里 a、b、c 是通常用数字或数字串表示的符号，称为数）。

顺便说一句，站在极高处看，“存在”的只有空集，以及含有空集和由空集构成的其他集合的集合。为了#emph[方便]，我们给其中一些集合起了“1”“2”之类的数字名字。照这个观点，一个自然数与全体自然数的集合在概念上没有区别：两者都是集合，只不过前者有个方便的标签（数字），而计算机造出来时就带有处理这些标签的规则。操作自然数似乎比处理基数更“自然”，然而无论在头脑中还是在计算机里，根本的活动是一样的：应用规则。

不过，也可以定义一个特殊的标签（一种位模式）来代表“无穷”，再定义一组涉及这个模式的（重写）规则。IEEE 浮点标准正是这么做的。它给无穷规定了特殊的表示，并定义了这样一些规则：

```
a * Infinity --> Infinity (其中 a 是数，且 a > 0)
-a * Infinity --> -Infinity
a/Infinity  --> 0 (其中 a > 0)
```

等等。这实在很有用。

再举一个例子：在 Mathematica 里键入 `E^(i Pi)`，多半会得到结果 `-1`。可见计算机能够精确地操作超越数 E 和 Pi，还能“理解” i。有人会说，天知道 i 是个什么东西，难怪叫它“虚”数。其实，计算机不过是有一条合适的重写规则罢了……

无穷的字符串、树和序列看上去毫无用处。计算它们，打印它们，比较它们，都要花漫长得没有尽头的时间。但在许多场合，具体的应用只会查看潜在无穷的结构中的一个有穷子集。可惜，往往没法预先知道这个子集有多大，因而不能简单地事先算好。但这并不是说，我们非得先算出整个无穷结构，再把它交给应用。只要在应用索取“下一个”元素时，能够拿得出来就行。惰性计算正是这样一项了不起的发明。

用序对 `State * NextState` 来表示无穷数据结构，其中

```haskell
NextState = State -> Either (State * NextState) State
```

还有另一个好处：有时只要摆弄过程 `NextState`，就能对整个无穷数据结构施加一个操作。例如，

```scheme
(define (succ n)
    (cons n (delay (succ (+ 1 n)))))
(define nat (succ 1))
(define (l-map proc stream)
  (if (null? stream) stream
    (cons (proc (car stream))
      (delay (l-map proc (cdr stream))))))

(define evens (l-map (lambda (x) (* 2 x)) nat))
```

最后一条语句把一个无穷数据序列乘以 2，得到另一个序列。可见，我们差不多可以像操作数那样操作数据序列。注意，经过这样的操作，原来总是产生 `State * NextState` 的过程，可能会变得只产生一个 `State`。这意味着，比如说，可以把两个无穷级数相加，让它们彼此抵消。lambda 演算尤其擅长对“生成函数”做这样的符号操作。例子随后就来（要用我刚写好的、带“简写”的 lambda 演算器）。
