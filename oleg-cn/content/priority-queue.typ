#import "../common.typ": *

= 优先队列与树堆：效率和复杂度证明 <oleg-priority-queue>

#note[原文：#link("https://okmij.org/ftp/Scheme/treap-post.txt")[Treaps in Scheme]、#link("https://okmij.org/ftp/Scheme/priority-queue.txt")[\_Always\_ efficient priority queues] 与 #link("https://okmij.org/ftp/Scheme/priority-queue-complexity.txt")[Can one prove complexity of priority queues?]，分别于 1997 年 9 月 22 日、1998 年 10 月 8 日和 10 月 12 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/#treaps")[Treaps]（已收入本文集的《Scheme 杂集》）。]

== Scheme 中的树堆

我要大声宣布树堆（treap）的一个 Scheme 实现。树堆是一种有序字典数据结构，基于 Seidel 和 Aragon 的随机搜索树：

#quote(block: true)[R. Seidel and C. R. Aragon. Randomized Search Trees. Algorithmica, 16(4/5):464-497, 1996.]

树堆兼有通用排序例程、优先队列、散列表、栈和普通队列的功能。

这段代码定义了一个树堆对象，实现从键到值的有序字典映射。对象能响应各种查询和更新消息，其中包括高效的方法，用来查找最小键和最大键及其关联的值，以及按键的升序或降序遍历树堆。查找任意键或最小、最大键，以及删除最小、最大键，所需的键比较次数都不超过树堆的深度，即 O(log n)，其中 n 是树堆中键的总数。任意键的删除和插入，#emph[摊还]时间为 O(log n)。

代码受到 Stefan Nilsson 的文章“Treaps in Java”（Dr. Dobb's Journal, July 1997, p. 40-44）及其中所述 Java 实现的启发。不过，这份 Scheme 代码完全是从头开发的，依据的是文章对算法的描述，以及研究 Java 源代码得到的领悟。有些差别只是因为 Scheme 是与 Java 不同的语言，而我尽量利用 Scheme 的特性。例如，树堆的遍历在 Scheme 中实现为类似 `for-each` 的迭代#emph[器]（iterat-OR，而在 Java 中是用乱得多的 Enumeration 来做的）。此外，还有一些更深的差别：文章所述的（也是 Java 代码所实现的）插入和删除算法似乎可以优化。在树堆中插入或删除关联时，这份 Scheme 代码的赋值次数和优先级比较次数平均只有原来的一半。详细的讨论见代码开头的注释。

代码见

#link("https://okmij.org/ftp/Scheme/treap.scm") \
#link("https://okmij.org/ftp/Scheme/vtreap.scm")

我的 Scheme 代码中使用的 `++`、`--!` 等宏以及过程 `cout` 和 `cerr`，定义见 #link("https://okmij.org/ftp/Scheme/myenv.scm")；说明见 #link("https://okmij.org/ftp/Scheme/")（已收入本文集的《Scheme 杂集》）。

`treap.scm` 是代码本身，开头有 240 行注释，试图解释，嗯，一切。第二个文件 `vtreap.scm` 是验证代码：它检查#emph[所有]的树堆方法是否管用、是否合理，例如，`delete!` 确实删除关联，重复执行则失败（或返回默认值）；`put!` 在关联不存在时确实加入新的关联，存在时则替换原有的关联；`get-min` 与 `delete-min!` 返回相同的结果，但后者有副作用；等等。这个树堆软件包是用 Gambit 2.5 开发的，不过源代码中几乎没有什么 Gambit 专用的东西。

== 始终高效的优先队列

Phil Bewig 于 10 月 4 日在这里发布的那个简单的优先队列实现很巧妙，用于更新不频繁的小队列，效果会很好。它的低效之处在于，插入一个新元素可能要花线性时间。例如，考虑把数 1、2、3、4、5 插入空队列，或者求值 `(list->priqueue '(5 4 3 2 1))`。在这种不走运的情形下，后一过程的算法要用平方时间和线性的栈空间，因为 `list->priqueue` 和 `priqueue-merge` 都不是尾递归的。Phil Bewig 的算法有一个优点，就是从队首取元素很简单（时间和空间都是常量）。但删除该元素可能退化成 O(n) 的重新排列。例如，考虑从下面的队列中删除队首元素：

```scheme
(list->priqueue '(6 5 4 7 3 8 2 9 1))
```

有些优先队列算法在坏的情形下效率也不会退化，例如基于各种#emph[自平衡]树的算法，尤其是树堆。不论键按什么次序插入，树堆的插入都以 O(log n) 的摊还时间运行。树堆的一个缺点是，查找“优先级”最高或最低的元素要花 O(log n) 时间；不过，删除该元素也总是只花 O(log n) 时间。树堆有一个专门的过程，能让最小或最大的元素出队并返回它。顺便说一句，这个过程是真正尾递归的。发现这种美妙的数据结构，全部功劳归于 R. Seidel 和 C. R. Aragon；Stefan Nilsson 则提供了一个实现（我仔细分析过，并重新写了一遍）。

树堆代码可以原样用作优先队列。验证代码 `vtreap.scm` 含有几个测试用例，分别按顺序、不按顺序，以及按 ASCII 表示的字典序把数加入队列。树堆代码含有 240 行注释。

代码见

#link("https://okmij.org/ftp/Scheme/index.html#treaps")

我曾试图把代码提交给许多公共档案库（Scheme Repository、schemers.org 和 SLIB），都没有得到任何答复（唉）。看来，只有我的网站提供这份树堆代码。

== 能不能证明优先队列的复杂度

Phil Bewig 在 10 月 8 日的回帖中写道：

#quote(block: true)[我的优先队列使用 Sleator 和 Tarjan 发明的斜堆（手边没有文献，需要的话可以去找），任意 n 次连续的插入和删除的总时间为 n log n。代码非常简单，#emph[看上去]像是线性时间，但任何单次操作其实都是摊还对数时间。]

我想反驳这种说法。我将试图证明，在一种#emph[特定]情形下，向 Phil Bewig 的优先队列插入元素要花线性的时间和栈空间，不存在什么摊还。所以，一连串这样的插入要花平方时间。#footnote[译注　斜堆的每次操作确实有 O(log n) 的摊还界，前提是合并时沿右路径交换每个节点的左右子树。所引代码在一个分支中没有作这种交换，因而不是真正的斜堆，下面的反例正利用了这一点。]

先引用 Phil Bewig 原帖中与本文讨论有关的三个函数：

```scheme
(define priqueue-nil '())
(define priqueue-merge
  (lambda (pq-left pq-right)
    (cond
      ((null? pq-left) pq-right)
      ((null? pq-right) pq-left)
      ((< (car pq-left) (car pq-right))
        (list (car pq-left) pq-right
          (priqueue-merge (cadr pq-left) (caddr pq-left))))
      ((null? (cadr pq-right))
        (list (car pq-right) pq-left (caddr pq-right)))
      (else
        (list (car pq-right) (cadr pq-right)
          (priqueue-merge pq-left (caddr pq-right)))))))

(define priqueue-insert
  (lambda (k pq)
    (priqueue-merge (list k priqueue-nil priqueue-nil) pq)))
```

现在来看我的论点。

*定义.*

```scheme
(define (PQ k)
  (if (zero? k) priqueue-nil
    (priqueue-insert k (PQ (- k 1)))))

(define (PQ-map f pq)
  (if (null? pq) '()
   (list (f (car pq)) (PQ-map f (cadr pq)) (PQ-map f (caddr pq)))))

(define (plus2 x) (+ x 2))
```

*定理.* A 部分：`(PQ n)` 具有如下结构：

```
                1
2                               3
                        4                  5
                                6                 7
                                        (n-1)           n
```

这是 n 为奇数时的情形；n 为偶数时与此类似（只是没有最右边的叶子）。换句话说，

```scheme
(PQ n) = (list 1 '(2 () ()) (PQ-map plus2 (PQ (- n 2))), n>2
(PQ 1) = '(1 () ())
(PQ 2) = '(1 (2 () ()) ())
```

B 部分：如果 `pqn` 绑定到 `(PQ n)`，那么 `(priqueue-insert (+ n 1) pqn)` 需要对 `priqueue-merge` 作 floor(n/2)+1 次嵌套求值。

*证明.* 基础情形：

```scheme
(PQ 3) => (1 (2 () ()) (3 () ()))
即 (list 1 '(2 () ()) (PQ-map plus2 (PQ 1)))
(PQ 4) => (1 (2 () ()) (3 (4 () ()) ()))
即 (list 1 '(2 () ()) (PQ-map plus2 (PQ 2)))
```

`(priqueue-insert 2 (PQ 1))` 对 `priqueue-merge` 求值 1 次；`(priqueue-insert 3 (PQ 2))` 对 `priqueue-merge` 求值 2 次（不计算出 `(PQ 2)` 本身所需的次数）。

归纳假设：假定定理对某个 k>=3 成立，也就是说，队列具有如下形式：

```scheme
(PQ k) = (list 1 '(2 () ()) (PQ-map plus2 (PQ (- k 2)))
```

考虑插入元素 (k+1)。根据 `priqueue-insert` 的定义，结果是

```scheme
(priqueue-merge (list (+ k 1) '() '()) (PQ k)))
```

进入这个 `priqueue-merge` 时，`pq-left` 是 `(list (+ k 1) '() '())`，`pq-right` 是 `(PQ k)`。注意，`(car pq-left)` 是 `(+ k 1)`，`(car pq-right)` 是 1，而 `(cadr pq-right)` 是 `'(2 () ())`，不是空表。因此，将执行 `priqueue-merge` 的 `else` 子句，返回

```scheme
(list 1 '(2 () ())
  (priqueue-merge (list (+ k 1) '() '()) (caddr pq-right)))
```

换句话说，就是

```scheme
(list 1 '(2 () ()) (priqueue-insert (+ k 1) (caddr pq-right)))
```

记住 `pq-right` 就是 `(PQ k)`，再应用归纳假设，可以把后一表达式改写成

```scheme
(list 1 '(2 () ()) (priqueue-insert (+ k 1) (PQ-map plus2 (PQ (- k 2)))))
```

所以，将再次进入 `priqueue-merge`（或者说 `priqueue-insert`）。

操作 `PQ-map` 与 `priqueue-insert`/`priqueue-merge` 显然可以交换，所以后一个 `priqueue-insert` 的结果是

```scheme
(PQ-map plus2 (priqueue-insert (- k 1)  (PQ (- k 2))))
```

根据 `PQ` 的定义，`(priqueue-insert (- k 1) (PQ (- k 2)))` 就是 `(PQ (- k 1))`。所以，`(PQ (+ k 1))`，即 `(priqueue-insert (+ k 1) (PQ k))`，原来就是

```scheme
(list 1 '(2 () ()) (PQ-map plus2 (PQ (- k 1))))
```

证毕。

B 部分，时间复杂度：如上所示，`(priqueue-insert (+ k 1) (PQ k))` 调用 `priqueue-merge`，后者返回

```scheme
(list 1 '(2 () ())
  (priqueue-merge (list (+ k 1) '() '()) (caddr pq-right)))
```

这需要在#emph[非]尾递归的位置上再对 `priqueue-merge` 求值。如上所示，其次数与计算

```scheme
(priqueue-insert (- k 1) (PQ (- k 2)))
```

时对 `priqueue-merge` 求值的次数相同，由归纳假设，即 floor((k-2)/2) + 1。所以，`(priqueue-insert (+ k 1) (PQ k))` 需要对 `priqueue-merge` 作 1 + floor((k-2)/2) + 1 = floor(k/2) + 1 次嵌套求值。证毕。
