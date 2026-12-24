#import "../common.typ": *

= Scheme 中的 zipper：遍历函数的导数 <oleg-zipper-in-scheme>

#note[原文：#link("https://okmij.org/ftp/Scheme/zipper-in-scheme.txt")[Zipper in scheme]，2004 年 10 月 24 日发布在新闻组 comp.lang.scheme 上，2006 年 6 月 7 日增补。索引页条目见 #link("https://okmij.org/ftp/Scheme/misc.html#zipper")[Zipper in Scheme]（已收入本文集的《Scheme 小小奇趣》）。]

zipper 是一种很方便的数据结构，有了它，不作任何变更，就能替换复杂数据结构（如树或项）深处的一个项目。得到的数据结构与旧结构共享尽可能多的组成部分［见文末的增补］。旧的数据结构仍然可用（如果以后想“撤销”操作，这就很方便）。zipper 实质上是指向数据结构内部的游标，“可以更新”，却又是纯函数式的。

有用的参考资料：

#link("http://www.nist.gov/dads/HTML/zipper.html") \
#link("http://citeseer.ist.psu.edu/hinze01web.html")

zipper 就是具体化为数据结构的#emph[定界 continuation]。不知为什么，关于 zipper 的文献很少谈到这个想法。由于 Scheme 有一等的定界 continuation，我们可以容易得多地推导和使用 zipper。

下面给出 zipper 的推导及其应用的一个例子：交换两棵树的两个分支。这是遗传编程中典型的交叉操作。

Noel Welsh 写道：

#quote(block: true)[
我想以纯函数式的方式来做交叉。我设想的算法是：

- 数出两棵树各自的节点数；
- 在 0 到（节点数 − 1）之间随机选一个整数，这就是发生交叉的节点。
]

前面已经有人指出，要从树中随机选一个节点，用不着计数。选好节点之后，可以用 `eq?` 测试，一路 zip 到树中的这个节点。不过，为简单起见，下面略去随机选择，按节点在深度优先次序中的下标来选。

要推导 zipper，先写出人们熟悉的深度优先遍历例程：

```scheme
Welcome to Scheme 48 1.1
> ,open srfi-9
> ,open escapes signals
> ,load /usr/local/lib/scheme48/misc/shift-reset.scm

; 确定性的、从左到右的 map
(define (map* f l)
  (if (null? l) l
    (cons (f (car l)) (map* f (cdr l)))))

(define (depth-first handle tree)
  (cond
    ((null? tree) tree)
    ((handle tree) => (lambda (new-tree) new-tree))
    ; 节点没有得到处理：继续往下走
    ((not (pair? tree)) tree) ; 原子
    (else
      (cons (car tree)                  ; 节点名
        (map* (lambda (kid) (depth-first handle kid)) (cdr tree))))))
```

`depth-first` 的第一个参数，即函数 `handle`，接受一个节点，应当产生一个节点或 `#f`。在前一种情形下，返回的节点替换结果树中原有的节点。如果 `handle` 返回 `#f`，就是谢绝处理该节点，于是我们保留该节点，并在可能时继续往下走。

为了看清它怎样工作，我们定义两棵示例树，并打印它们的节点：

```scheme
(define tree1 '(a (b) (c (d 1 2)) e))
(define tree2 '(z (u) (v (w 10 12)) y))

(depth-first (lambda (node) (display node) (newline) #f) tree1)
==> 打印
  (a (b) (c (d 1 2)) e)
  (b)
  (c (d 1 2))
  (d 1 2)
  1
  2
  e
==> 产生
'(a (b) (c (d 1 2)) e)
```

现在可以定义 zipper 数据结构：

```scheme
(define-record-type zzipper
  (zipper curr-node k)
  zipper?
  (curr-node z-curr-node)
  (k z-k))
```

它含有两个字段：树的当前节点和 continuation。continuation 应当接受一个节点或 `#f`。在前一种情形下，收到的节点将替换现有的节点；在后一种情形下，保留现有的节点，继续遍历。continuation 返回一个新的 zipper，或者（如果遍历已经结束）返回一棵树。可以看出，zipper 在某种意义上是函数 `handle` 的“逆”。

```scheme
(define (zip-tree tree)
  (reset (depth-first (lambda (tree) (shift f (zipper tree f))) tree)))
```

正如前面所许诺的，zipper 的确是定界 continuation 的一种表现。

应当指出，zipper 记录和构造函数 `zip-tree` 都是#emph[通用的]。它们本身既不依赖于树的表示，也不依赖于遍历策略。关于树的数据结构及其遍历的所有信息，都封装在一个函数 `depth-first` 中。要从深度优先策略换成广度优先策略，或者把树的实现从嵌套表换成嵌套向量，只需改动 `depth-first`；zipper、`zip-tree` 以及使用 zipper 的任何代码（见下文）都不必修改。我们的 zipper 的这个性质，与 Gérard Huet 对 zipper 的推导形成鲜明对比。在 Gérard Huet 的表述中，zipper 的确依赖于数据类型的具体实现：zipper 是从数据类型推导（求导）出来的（derived，双关是有意的）。不同的数据类型（以及同一抽象数据类型的不同实现），对应的 zipper 结构也不同。在我们的表述中，zipper 则是对遍历函数的#emph[通用]推导（求导，双关是有意的）。zipper 就是遍历函数的导数，而且是可以机械地求出的导数。所以，可以把 `shift`/`reset` 看作对遍历函数求导的算子。

现在可以换一种方式打印树：

```scheme
(define (print-tree tree)
  (do ((cursor (zip-tree tree) ((z-k cursor) #f)))
      ((not (zipper? cursor)))
    (display (z-curr-node cursor))
    (newline)))
```

我们用 zipper 这种游标，逐个节点地检查整棵树。在某种意义上，我们把 `depth-first` 的操作翻转过来了。

```scheme
(print-tree tree1)
; 打印结果与前面相同

(print-tree tree2)
  (z (u) (v (w 10 12)) y)
  (u)
  (v (w 10 12))
  (w 10 12)
  10
  12
  y
```

再引入几个有用的函数：

```scheme
(define (zip-all-the-way-up zipper)
  (if (zipper? zipper) (zip-all-the-way-up ((z-k zipper) (z-curr-node zipper)))
    zipper))

(define (locate-nth-node n tree)
  (do ((i 0 (+ 1 i)) (cursor (zip-tree tree) ((z-k cursor) #f)))
    ((and (= i n)
       (if (zipper? cursor) #t
         (error "too few nodes"))) cursor)
    ))
```

准备就绪，可以行动了：

```scheme
; 把 tree1 的第 3 个节点换成 'xxx
(let ((desired-node (locate-nth-node 3 tree1)))
  (display "Replacing the node: ")
  (display (z-curr-node desired-node))
  (newline)
  (zip-all-the-way-up ((z-k desired-node) 'xxx)))

==> 打印
    Replacing the node: (d 1 2)
==> 产生
    '(a (b) (c xxx) e)
```

它真的替换了，不是吗？

```scheme
; 把 tree1 的第 3 个节点与 tree2 的第 1 个节点交叉
(let* ((desired-node1 (locate-nth-node 3 tree1))
       (_ (begin
            (display "Cross-over the node1: ")
            (display (z-curr-node desired-node1))
            (newline)))
       (desired-node2 (locate-nth-node 1 tree2))
       (_ (begin
            (display "Cross-over the node2: ")
            (display (z-curr-node desired-node2))
            (newline)))
       (new-tree1
         (zip-all-the-way-up ((z-k desired-node1)
                              (z-curr-node desired-node2))))
       (new-tree2
         (zip-all-the-way-up ((z-k desired-node2)
                              (z-curr-node desired-node1))))
        )
  (display "new tree1: ") (display new-tree1) (newline)
  (display "new tree2: ") (display new-tree2) (newline)
)

==> 打印
  Cross-over the node1: (d 1 2)
  Cross-over the node2: (u)
  new tree1: (a (b) (c (u)) e)
  new tree2: (z (d 1 2) (v (w 10 12)) y)
```

嗯，看来管用……

如果交换 `tree1` 的第 3 个节点与 `tree2` 的第 5 个节点，得到

```
Cross-over the node1: (d 1 2)
Cross-over the node2: 12
new tree1: (a (b) (c 12) e)
new tree2: (z (u) (v (w 10 (d 1 2))) y)
```

总之，定界 continuation 相当有用。在任何 R5RS Scheme 系统中都能模拟它们，但为了性能，最好有原生支持。Scheme48 就原生支持定界 continuation（Martin Gasbichler and Michael Sperber, ICFP 2002）。如果你喜欢的 Scheme 系统没有默认提供它们，请向实现者抱怨。具体支持哪一种定界 continuation 操作符（`shift`、`control`、`shift0`、`splitter`、`cupto` 等等）都没有关系，它们可以互相表达：

单中杰，Scheme2004 研讨会 \
#link("http://www.eecs.harvard.edu/~ccshan/recur/")

== 增补（2006 年 6 月 7 日）

［受 Andrew Wilcox 的提问启发］更确切地说，底层的枚举器保持多少共享，zipper 就保持多少共享。下面是最大限度保持共享的枚举器，应当用这两个函数替换正文中的相应函数。

```scheme
; 确定性的、从左到右的 map
; 它尽可能地保持共享：也就是说，给定序对
; l == (cons h t)，如果 (and (eq? h (f h)) (eq? t (map* f t)))
; 成立，那么 (eq? (map* f l) l) 也成立
(define (map* f l)
  (if (null? l) l
    (let ((h (car l)) (t (cdr l)))
      (let ((h1 (f h)) (t1 (map* f t)))
        (if (and (eq? h1 h) (eq? t1 t)) l
            (cons h1 t1))))))

(define (depth-first handle tree)
  (cond
    ((null? tree) tree)
    ((handle tree) => (lambda (new-tree) new-tree))
    ; 节点没有得到处理：继续往下走
    ((not (pair? tree)) tree) ; 原子
    (else
      (let ((kids1
             (map* (lambda (kid) (depth-first handle kid)) (cdr tree))))
        (if (eq? kids1 (cdr tree)) tree
            (cons (car tree) ; 节点名
                kids1))))))
```

为了测试新的 `depth-first` 确实保持共享，我们求值

```scheme
(eq? tree1
     (depth-first (lambda (node) (display node) (newline) #f) tree1))
```

它按深度优先次序打印所有节点之后，给出结果 `#t`。这时 `depth-first` 返回的树，确实就是原封不动的原来那棵树。

zipper 的代码不必改动，照旧工作，结果也相同。为了测试共享的保持，先替换 `tree2` 的第 6 个节点（即 `y`），产生一棵树：

```scheme
(define tree2*
  (let ((desired-node (locate-nth-node 6 tree2)))
  (display "Replacing the node: ")
  (display (z-curr-node desired-node))
  (newline)
  (zip-all-the-way-up ((z-k desired-node) 'newy))))
```

结果是 `(z (u) (v (w 10 12)) newy)`。

现在写一个函数，它接受两棵树，同步地遍历它们，打印出节点以及节点是否共享：

```scheme
(define (tree-compare-sharing t1 t2)
  (do ((cursor1 (zip-tree t1) ((z-k cursor1) #f))
       (cursor2 (zip-tree t2) ((z-k cursor2) #f)))
      ((cond
        ((and (zipper? cursor1) (zipper? cursor2)) #f)
        ((zipper? cursor1) (display "t2 finished early") #t)
        ((zipper? cursor2) (display "t1 finished early") #t)
        (else #t)))
      (let ((n1 (z-curr-node cursor1)) (n2 (z-curr-node cursor2)))
        (cond
         ((eq? n1 n2) (display "shared node: ") (display n1))
         (else (display "t1 node: ") (display n1) (newline)
               (display "t2 node: ") (display n2)))
        (newline))))

(tree-compare-sharing tree2 tree2*)
===>
t1 node: (z (u) (v (w 10 12)) y)
t2 node: (z (u) (v (w 10 12)) newy)
shared node: (u)
shared node: (v (w 10 12))
shared node: (w 10 12)
shared node: 10
shared node: 12
t1 node: y
t2 node: newy
```
