#import "../common.typ": *

= 用计算机语言表达形式证明：以 Scheme 论 Scheme <oleg-scheme-meta-language>

#note[原文：#link("https://okmij.org/ftp/Scheme/Scheme-meta-language.txt")[Expressing formal proofs in a computer language: Y Scheme]，1998 年 10 月 18 日发布在新闻组 comp.lang.scheme、comp.theory 和 sci.logic 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#meta-lang")[Expressing formal proofs in a computer language: Y Scheme]（已收入本文集的《Scheme 小小奇趣》）。]

本文要谈的，是用来谈论语言的语言：怎样推理一个短语，即一段代码的含义？怎样证明算法的实现是正确的？我们用什么样的语汇？ML 有一种美妙的性质：它是一门很容易表达关于自身机制的推理的语言。本文想说明，Scheme 也能享有同样的名声：Scheme 算法的形式证明，可以用 Scheme 来书写、来完成，因此 Scheme 也是它自己的元语言。

首先，我们通常怎样推理算法和程序？随便举两个例子。

- FFT 算法。Cooley 和 Tukey 的原始论文用标准的数学记法推导出一个最优美的算法，其中有许多求和符号和两三层的下标。任何 FFT 实现，只要忠实地按正确次序算出论文所规定的所有和与积，就判定为正确。
- Dijkstra 最短路径算法。解释这个算法时，是在纸上画出图、已到达的顶点集合等等；形式证明则使用集合论的记法。同样，实现要正确，只需“照着证明来做”。

这些典型的例子表明，人们通常用一般的代数或集合论语言来书写命题、作构造性证明，然后用另一种语言，即算法语言，把这些构造编码给计算机。似乎还有一种更直接的办法，就是自始至终使用#emph[同一门语言]：用它表达算法，用它陈述关于算法及其正确性的命题，还用它证明这些命题。

前几天，我试图形式地#emph[证明]某一段构造优先队列（堆）的 Scheme 代码的空间复杂度和时间复杂度。我断言，如果输入数据凑巧不利，算法构造的数据结构，即一棵二叉树，就会倾斜。这个猜想当然需要证明。由于本文只关心证明的形式，这里不讨论证明的内容。完整的证明发布在 comp.lang.scheme 上，也可以在这里找到：

#link("https://okmij.org/ftp/Scheme/priority-queue-complexity.txt")（已收入本文集的《优先队列与树堆：效率和复杂度证明》）

我一开始采用“传统”的办法，针对一些特例画出树来。后来我意识到，可以把猜想简洁地表示为：

```scheme
(PQ n) = (list 1 '(2 () ()) (PQ-map plus2 (PQ (- n 2))), n>2
(PQ 1) = '(1 () ())
(PQ 2) = '(1 (2 () ()) ())
```

假如这是写给期刊的论文，我会把 `(PQ n)` 写成 PQ#sub[n]，定义为依次加入元素 1 到 n 之后得到的优先队列。我会给 `PQ-map` 和 `plus2` 换上更花哨的符号，也许还会把 `list` 那个子句画成树的节点。这样，上面的断言看起来就与普通的数学记法没有两样。可是有一个极大的区别。`(PQ n)` 和 `(PQ-map)` 的定义是

```scheme
(define (PQ k)
  (if (zero? k) priqueue-nil
    (priqueue-insert k (PQ (- k 1)))))

(define (PQ-map f pq)
  (if (null? pq) '()
   (list (f (car pq)) (PQ-map f (cadr pq)) (PQ-map f (caddr pq)))))
```

它们是#emph[合法的 Scheme 函数]。`priqueue-insert` 就是所研究的函数，它构造堆，我要证明的正是它的性质。所以，猜想本身就是合法的 Scheme 代码，可以求值，当然只能针对 n 的特定值。我也#emph[真的]这样做了。开始形式证明之前，我想快速抽查一下，好确认自己的论断不是彻头彻尾的谎言。于是我求值：

```scheme
(equal?
  (PQ 42)
  (list 1 '(2 () ()) (PQ-map plus2 (PQ 40))))
```

Scheme 解释器说 `#t`。我接着用归纳法来证明：假定 `(PQ k)` 具有上述特定形式，手工跟踪 `(priqueue-insert (+ k 1) (PQ k))` 的执行。实质上，我是在“部分地”或“符号地”求值 `(PQ (+ k 1))`，其中 k 是一个“自由”标识符，即归纳变量。我跟踪代码，也就是跟随控制流，绑定变量，在分支处作出判断，并确保这些判断都能证明，这样就完成了 Scheme 解释器的大部分工作。既然定理的陈述是用 Scheme 写的，证明也是用 Scheme 写的，那么 Scheme 解释器能不能派上用场？当然，解释器在作判断的地方需要人的指引，特别是遇到“自由标识符”的时候。这个问题我确实想到过，但没有回答。再说，本文不是讨论形式定理证明器的，而是用一个例子说明，怎样用#emph[算法]语言来表达和完成#emph[形式]证明。人真的可以用 Scheme 来#emph[思考]。这样做的好处是，对某些特定的或更形式化的情形，可以请 Scheme 解释器来帮忙。

很抱歉，本文结束时没有给出更积极或更一般的结论。它只是一番沉思，而沉思往往如此。
