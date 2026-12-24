#import "../common.typ": *

= 求给定大小的所有子集：最快的纯函数式解法 <oleg-subsets-size-n>

#note[原文：#link("https://okmij.org/ftp/Scheme/subsets-size-n-part1.txt")[Subsets of a list] 与 #link("https://okmij.org/ftp/Scheme/subsets-size-n-part2.txt")[The FASTEST subsets function]，两篇都于 2002 年 1 月 12 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Algorithms.html#subsets-n")[Deriving fast functions to compute all subsets of size N]（已收入本文集的《算法与数据结构》）。]

== 第一部分：系统的优化

给定一个集合，求其中给定大小的所有子集：本文试图为这个问题设计最快的解法。我们从问题的数学定义出发，由此得到一个简单、正确但效率很低的解法；然后设法系统地优化这个函数，直到得出最快的函数，它明显快于迄今提出的其他解法。最终的、最快的解法仍然是纯函数式的。我们还说明，解释器的选择确实会影响各种算法的相对性能。

先给出问题的定义：给定集合 `l` 和数 `n`，返回 `l` 的所有基数为 `n` 的子集的集合。集合用列表表示。

假设函数 `subsets LIST N` 是一个解。它应当具有以下性质，这些性质都可以从定义推出：

```scheme
(subsets l 0)   ==> '(()); 大小（基数）为 0 的子集只有空集。
                  注意 l 可以是空集：空集是它自己的（非真）子集。

(subsets '() n) if n>0 ==> '() ; 空集没有非空子集

(subsets (a . tail) n) ==> { (a . x) | x <- (subsets tail (n-1)) } Union
                        (subsets tail n)
也就是说，大小为 n 的子集或者含有元素 a，或者不含。
```

对于 n=1 的特殊情形，由最后一条性质得到：

```scheme
(subsets '() 1) ==>  '()
(subsets (a . tail) 1) ==> {a} Union (subsets tail 1)
```

换句话说，

```scheme
(subsets l 1) ==> { {x} | x <- l }
```

所以 `(subsets l 1)` 就是所有单元素子集的集合。

这个数学定义可以直接翻译成 Scheme：

```scheme
(define (subsets-v0 l n)
  (cond
   ((<= n 0) '(()))
   ((null? l) '())
   ((= n 1) (map list l))
   (else
    (append
     (let ((hd (car l)))
       (map
        (lambda (lst) (cons hd lst))
        (subsets-v0 (cdr l) (- n 1))))
     (subsets-v0 (cdr l) n)))))
```

接下来要设计一组验证测试。

```scheme
(subset '(1 2 3 4) 0) ===> (())
(subset '(1 2 3 4) 1) ===> ((1) (2) (3) (4))
(subset '(1 2 3 4) 2) ===> ((1 2) (1 3) (1 4) (2 3) (2 4) (3 4))
(subset '(1 2 3 4) 3) ===> ((1 2 3) (1 2 4) (1 3 4) (2 3 4))
(subset '(1 2 3 4) 4) ===> ((1 2 3 4))
(subset '(1 2 3 4) 5) ===> ()
```

测试驱动程序 `verify` 见附录。函数 `subsets-v0` 通过了测试。

性能基准采用 John David Stone 的建议：求 20 元集合的所有大小为 10 的子集。

```scheme
(let ((n (time (subsets
        '(1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20) 10))))
#f)
```

以 Thomas Baruchel 的函数为基线：

```scheme
(define (subsets-v1 l n)
  (let ((subsets* '()))
    (letrec ((subsets0 (lambda (l2 l* n2)
                (if (zero? n2) (set! subsets* (cons l* subsets*))
                  (do ((i 0 (+ i 1)))
                      ((> i (- (length l2) n2)) subsets*)
                    (subsets0 (list-tail l2 (+ i 1))
                            (cons (list-ref l2 i) l*) (- n2 1)))))))
      (subsets0 l '() n))))
```

首先必须指出，这个过程有错。验证测试（过程 `verify`）表明，n 为 0 时，`subsets-v1` 返回 `<void>`（即未规定的结果），而不是预期的 `'(())`#footnote[译注　原文此处作 `'()`；按上文的定义和测试用例，应为 `'(())`。]。

在 Pentium III Xeon 500 MHz/128 MB、FreeBSD 4.0-RELEASE、Gambit-C 3.0 #emph[解释器]上，`subsets-v1` 的基准测试结果是：CPU 时间 6295 毫秒，分配内存 54.6 MB。

`subsets-v0` 的基准测试结果是：CPU 时间 285023 毫秒，分配内存 263.1 MB。

`subsets-v0` 显然有问题。罪魁祸首不难找：`map` 和 `append` 反复扫描列表，一路产生垃圾。如果用累加器传递风格重写递归等式，`map` 和 `append` 都能避免。也就是说，我们不返回子集的列表，而是接受一个累加器，返回累加器与找到的子集的并集。于是引入函数

```
        (loop l n prev-els accum)
===> accum U { prev-els U x | x <- (subsets l n) }
```

可以看出

```
        (loop (a . tail) n prev-els accum)
===> accum U { prev-els U x | x <- (subsets (a . tail) n) }
        ……见上面 (subsets (a . tail) n) 的定义……
===> accum U { prev-els U {a} U x | x <- (subsets tail (n-1)) } U
             { prev-els U x | x <- (subsets tail n) }
===> accum U { (prev-els U {a}) U x | x <- (subsets tail (n-1)) } U
             { prev-els U x | x <- (subsets tail n) }
         ……loop 的定义……
===> (loop tail (n-1) (prev-els U {a}) accum) U
        { prev-els U x | x <- (subsets tail n) }
===> (loop tail n prev-els accum')
        其中 accum' = (loop tail (n-1) (prev-els U {a}) accum)
```

于是可以把 `subsets-v0` 变换成 `subsets-v20`：

```scheme
(define (subsets-v20 l n)
  (let loop ((l l) (n n) (prev-els '()) (accum '()))
    (cond
     ((<= n 0) (cons prev-els accum))
     ((null? l) accum)
     ((= n 1)
      (let fold ((l l) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (cons (car l) prev-els) accum)))))
     (else
      (loop (cdr l) n prev-els
            ; 新的 accum
            (loop (cdr l) (- n 1) (cons (car l) prev-els) accum))))))
```

注意，我们还变换了 `(map list l)`（用于 n = 1 的情形）。不出所料，在累加器传递风格中，`map` 变成了 `fold`。我相信，利用融合性质，可以#emph[机械地]把 `subsets-v0` 翻译成 `subsets-v20`。不过今天就不做了。

函数 `subsets-v20` 通过了验证。基准测试结果：CPU 时间 14090 毫秒，分配内存 317.9 MB。把 `subsets-v0` 改写成累加器传递风格，性能提高到 20 倍！可是还不足以打败命令式的基线 `subsets-v1`。

John David Stone 提出了下面的函数：

```scheme
(define (subsets-v3 l n)
  (letrec ((subsets0 (lambda (l2 l* n2 acc)
                       (if (zero? n2)
                           (cons l* acc)
                           (do ((rest l2 (cdr rest))
                                (available (length l2) (- available 1))
                                (acc acc (subsets0 (cdr rest)
                                                   (cons (car rest) l*)
                                                   (- n2 1)
                                                   acc)))
                               ((< available n2) acc))))))
    (subsets0 l '() n '())))
```

在他的文章里，这个函数叫作 `combos`。它完全通过了验证。基准测试的 CPU 时间为 8070 毫秒，分配内存 162.1 MB。

比较 `subsets-v3` 与 `subsets-v0` 可以看出，两个函数相当相似。不过 `subsets-v3` 多用了一项优化：它利用了一条更强的性质，

```scheme
(subsets l n) ==> '() 只要 n > (length l)
```

这条性质显而易见，可以从基本等式推出。然而它能省下大量工作。为了看看它是否真的重要，我们试着在 `subsets-v20` 中利用这条性质。当然，我们不想每次需要时都计算 `(length l)`，而是只求一次，此后每次取 `(cdr l)` 时记得减一。

```scheme
(define (subsets-v21 l n)
  (let loop ((l l) (ln (length l)) (n n) (prev-els '()) (accum '()))
    (cond
     ((<= n 0) (cons prev-els accum))
     ((< ln n) accum)
     ((= n 1)
      (let fold ((l l) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (cons (car l) prev-els) accum)))))
     (else
      (loop (cdr l) (- ln 1) n prev-els
            ; 新的 accum
            (loop (cdr l) (- ln 1) (- n 1) (cons (car l) prev-els) accum))))))
```

这个函数通过了验证，基准测试的 CPU 时间为 7660 毫秒，分配内存 164.3 MB。还不坏！我们打败了 `subsets-v3`，虽然还没有打败基线。Gambit 不是 Chez Scheme，它运行 `subsets-v3` 比运行基线还慢。

现在我们碰巧发现了优化的原则：展开，也就是依靠更多特殊的、推导出来的性质。顺便说一句，这个原则与数学上通常的做法正好相反，数学总是力图把一组前提精简到最少。

我们再推导一个特殊情形，并加以利用：

```scheme
(subset l (length l)) ==> (list l)
```

`l` 的基数为 `(length l)` 的子集只有一个，就是 `l` 自身。

```scheme
(define (subsets-v22 l n)
  (let loop ((l l) (ln (length l)) (n n) (prev-els '()) (accum '()))
    (cond
     ((<= n 0) (cons prev-els accum))
     ((< ln n) accum)
     ((= ln n) (cons (append l prev-els) accum))
     ((= n 1)
      (let fold ((l l) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (cons (car l) prev-els) accum)))))
     (else
      (loop (cdr l) (- ln 1) n prev-els
            ; 新的 accum
            (loop (cdr l) (- ln 1) (- n 1) (cons (car l) prev-els) accum))))))
```

这个函数通过了验证，基准测试的 CPU 时间为 4965 毫秒，分配内存 97.2 MB。这是绝对的纪录：我们打败了基线！

再进一步，利用另一个特殊情形：

```
(subset l (- (length l) 1)) ==>
{ l \ {x} | x <- l }
```

用 Scheme 写出来就是

```scheme
(define (subsets-v23 l n)
  (let loop ((l l) (ln (length l)) (n n) (prev-els '()) (accum '()))
    (cond
     ((<= n 0) (cons prev-els accum))
     ((< ln n) accum)
     ((= ln n) (cons (append l prev-els) accum))
     ((= ln (+ 1 n))
      (let fold ((l l) (seen prev-els) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (car l) seen)
                  (cons
                   (append (cdr l) seen)
                   accum)))))
     ((= n 1)
      (let fold ((l l) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (cons (car l) prev-els) accum)))))
     (else
      (loop (cdr l) (- ln 1) n prev-els
            ; 新的 accum
            (loop (cdr l) (- ln 1) (- n 1) (cons (car l) prev-els) accum))))))
```

这个函数通过了验证，CPU 时间为 4132 毫秒，分配内存 72.4 MB。我们比基线快 50%，这是迄今的纪录。

下表汇总了性能基准，数字是以秒计的用户运行时间。表中还给出了另一个 Scheme 解释器 Bigloo 2.4b 的结果：

```bash
/usr/bin/time bigloo -i /tmp/b5.scm
```

后者包括启动解释器的开销。

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  [过程], [Gambit-C 解释器], [Bigloo 2.4b 解释器], [Bigloo 2.4b 编译器（默认标志）], [Bigloo 2.4b 编译器（`-Obench -unsafe`）],
  [`subsets-v0`], [285.0], [11.59], [5.62], [3.14],
  [`subsets-v1`], [6.3], [5.45], [2.22], [0.34],
  [`subsets-v3`], [8.1], [4.78], [0.96], [0.27],
  [`subsets-v20`], [14.1], [5.53], [0.96], [0.26],
  [`subsets-v21`], [7.7], [4.88], [0.66], [0.26],
  [`subsets-v22`], [5.0], [3.18], [0.62], [0.25],
  [`subsets-v23`], [4.1], [2.86], [0.82], [0.25],
)

`subsets-v1` 是基线，作者 Thomas Baruchel；`subsets-v3` 的作者是 John David Stone（原名 `combos`）。平台是 Pentium III Xeon 500 MHz/128 MB，FreeBSD 4.0-RELEASE。编译代码的运行时间包括启动时间。

从表中可见，不同解释器之间有些差异。`subsets-v3` 在 Gambit-C 上比基线慢，在 Bigloo 上却比基线快。但无论如何，在解释执行时，`subsets-v23` 是迄今绝对的领先者。令人欣慰的是，领先者是纯函数式的，而且是系统地推导出来的。

不过，这些都只是小修小补。请看下一篇文章。

=== 附录：验证框架

```scheme
; 比较两个列表 l1 和 l2，不计元素的次序
; "pred? X Y" 是用来测试 l1 和 l2 的元素是否等价的谓词
(define (set-equal? pred? l1 l2)
  (if (null? l1) (null? l2)
   (let loop ((l2-to-see l2) (l2-seen '()))
     (and (pair? l2-to-see)
          (if (pred? (car l1) (car l2-to-see))
              (set-equal? pred? (cdr l1) (append (cdr l2-to-see) l2-seen))
              (loop (cdr l2-to-see) (cons (car l2-to-see) l2-seen)))))))

; 测试两个幂集是否相等
(define (pset-equal? ps1 ps2)
  (set-equal? (lambda (s1 s2) (set-equal? equal? s1 s2)) ps1 ps2))

(define test-cases
 '( ; 参数        预期结果
   ( ((1 2 3 4) 0)   .    (()) )
   ( ((1 2 3 4) 1)   .    ((1) (2) (3) (4)) )
   ( ((1 2 3 4) 2)   .    ((1 2) (1 3) (1 4) (2 3) (2 4) (3 4)) )
   ( ((1 2 3 4) 3)   .    ((1 2 3) (1 2 4) (1 3 4) (2 3 4)) )
   ( ((1 2 3 4) 4)   .    ((1 2 3 4)) )
   ( ((1 2 3 4) 5)   .    () )
   ))

(define (verify subsets-fn)
  (for-each
   (lambda (tcase)
     (let ((result (apply subsets-fn (car tcase)))
           (expected (cdr tcase)))
       (if (or (not (list? result)) (not (pset-equal? result expected)))
           (for-each display
              (list "Error: for arguments " (car tcase)
                    " expected: " expected
                    " found: " result #\newline)))))
   test-cases))
```

== 第二部分：最快的子集函数

本文展示怎样设计有史以来最快的（解释执行的）子集函数。抱歉，我太激动了。同样，我们从问题的数学定义出发，由此得到一个简单、正确而又高效得惊人的解法。最终的、有史以来最快的解法仍然是纯函数式的。

先给出问题的定义：给定集合 `l` 和数 `n`，返回 `l` 的所有基数为 `n` 的子集的集合。集合用列表表示。

关键在于选择合适的定义。

设 ps(L) 是 L 的幂集，但不包括 {空集}（即以空集为唯一元素的单元素集）。

```scheme
length(ps(L)) = (- (expt 2 (length L)) 1)
```

设 L 是非空集合，L = A U B，其中 A 和 B 是 L 的两个不相交的子集。

显然，

```
ps(L) = ps(A U B) =
ps(A) U ps(B) U { y U x | x <- ps(A), y <- ps(B) }
```

令 `(subsets L n) = (filter (lambda (el) (= n (length el))) ps(L))`。

于是，我们想要的函数 `subsets` 就是过滤后的幂集 ps。这个定义看起来很笨。不过先别急着下结论。请注意，过滤与并可以交换：对集合之并作过滤，等于过滤后的集合之并。所以，由前面的式子得到

```
(subsets L n) = (subsets (union A B) n)
= (subsets A n) U (subsets B n)
Union{ y U x | x <- (subsets A k), y <- (subsets B (- n k)),
       k=1,n-1 }
```

就是它了。注意，我们没有说怎样把 L 拆成两个不相交的子集 A 和 B，爱怎么拆就怎么拆。例如，可以选择使 `(length B)` 等于 n 的拆法。在最困难的情形，即 n = `(/ (length L) 2)` 时，这可以说就相当于“分而治之”的策略（至少在最初几步是这样）。

下面的 Scheme 代码原封不动地实现了这个想法，采用的是前面讲过的累加器传递风格。

```scheme
(define (subsets-v5 l n)

  ; 初始化函数。检查边界条件
  (define (loop l ln n accum)
    (cond
     ((<= n 0) (cons '() accum))
     ((< ln n) accum)
     ((= ln n) (cons l accum))
     ((= n 1)
      (let fold ((l l) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (cons (car l) '()) accum)))))
     (else
      (split l ln n accum))))

  ; 把 l 拆成 a 和 b 两部分，使 (length b) 为 n
  ; 不变式：(equal? (append a b) l)
  ; ln 是 l 的长度
  (define (split l ln n accum)
    (let loop  ((a '()) (b l) (lna 0) (lnb ln))
      (if (= lnb n) (cont a lna b lnb n accum)
          (loop (cons (car b) a) (cdr b) (+ 1 lna) (- lnb 1)))))

  ; 算法的主体
  (define (cont a lna b lnb n accum)
    (let* ((accum
            (loop a lna n accum))
           (accum       ; 这其实就是 (loop b lnb n accum)
            (cons b accum))
           )
      (let inner ((k 1) (accum accum))
        (if (> k (min lna (- n 1))) ; 不要越过有意义的边界
            accum
            (let ((as (loop a lna k '()))
                  (bs (loop b lnb (- n k) '())))
              (inner (+ 1 k)
                     ; 计算 as 与 bs 的叉积
                     ; 并追加到 accum
                     (let fold ((bs bs) (accum accum))
                       (if (null? bs) accum
                           (fold (cdr bs)
                                 (append
                                  (map (lambda (lst) (append lst (car bs))) as)
                                  accum))))))))))

  (loop l (length l) n '()))
```

在 Gambit-C 解释器上，基准测试的用户时间为 993 毫秒，只分配了 36.5 MB 内存。这是绝对的、令人难以置信的纪录。在 SCM 上：

```
subsets-v3 (called combos by John David Stone)
;Evaluation took 1596 mSec (98 in gc) 657662 cells work, 4721364 env, 97 bytes other

subsets-v5:
;Evaluation took 700 mSec (322 in gc) 1708112 cells work, 610264 env, 105 bytes
other
```

也就是说，快了一倍多。

把上一篇的表接着列下去：

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  [过程], [Gambit-C 解释器], [Bigloo 2.4b 解释器], [Bigloo 2.4b 编译器（默认标志）], [Bigloo 2.4b 编译器（`-Obench -unsafe`）],
  [`subsets-v23`], [4.1], [2.86], [0.82], [0.25],
  [`subsets-v5`], [0.9], [1.56], [1.10], [0.76],
)

编译后的代码倒没有那么快，那是因为 `subsets-v5` 还不够优化。`append` 和 `map` 应当转换成累加器传递风格，这也会减少垃圾。可是现在已经过了午夜。

这番周五之夜的练习，得出的结论平淡得惊人：数学老师说得对，要想得到真正大的改进，就得从算法下手。数学万岁！

=== 附言：进一步的优化

下面摘自给 David Feuer 的一封邮件。上文说要把 `append` 和 `map` 转换成累加器传递风格，我指的是 `subsets-v5` 中的这段代码：

```scheme
(append
   (map (lambda (lst) (append lst (car bs))) as)
 accum)
```

为清楚起见，写作

```scheme
(append
   (map fn lst1)
 lst2)
```

这段代码的问题在于，`map` 创建了一个列表（变换后的 `lst1`），`append` 把它接到 `lst2` 前面之后就丢弃了，于是 `map` 的结果成了垃圾。既然我们把列表看作集合的模型，这段代码就等价于

```scheme
(append
   (map fn (reverse lst1))
 lst2)
```

后者可以改写成

```scheme
(let fold ((l lst1) (accum lst2))
   (if (null? l) accum
       (fold (cdr l) (cons (fn (car l)) accum))))
```

它不产生这样的垃圾。下面是进一步优化的代码。编译之后它的性能可能更好；解释执行时，它输给上面头脑简单的 `subsets-v5`，因为后者更多地依靠 `append` 之类的内建函数。

```scheme
(define (subsets-v51 l n)

  ; 初始化函数。检查边界条件
  (define (loop l ln n accum)
    (cond
     ((<= n 0) (cons '() accum))
     ((< ln n) accum)
     ((= ln n) (cons l accum))
     ((= n 1)
      (let fold ((l l) (accum accum))
        (if (null? l) accum
            (fold (cdr l) (cons (cons (car l) '()) accum)))))
     ((= ln (+ 1 n))                    ; 此时 l 至少有两个元素
       (let fold2 ((l l) (lp '()) (accum accum))
         (if (null? (cdr l)) (cons lp accum)
           (fold2 (cdr l) (cons (car l) lp) (cons (append lp (cdr l)) accum))))
       )
     (else
      (split l ln n accum))))

  ; 把 l 拆成 a 和 b 两部分，使 (length b) 为 n
  ; 不变式：(equal? (append a b) l)
  ; ln 是 l 的长度
  (define (split l ln n accum)
    (let loop  ((a '()) (b l) (lnb ln))
      (if (= lnb n) (cont a (- ln lnb) b lnb n accum)
          (loop (cons (car b) a) (cdr b) (- lnb 1)))))

  ; 算法的主体
  (define (cont a lna b lnb n accum)
    (let* ((accum
            (loop a lna n accum))
           (accum       ; 这其实就是 (loop b lnb n accum)
            (cons b accum))
           (max-k (min lna (- n 1)))
           )
      ;(if (or (= 1 lna) (= 1 lnb)) (printf "one ~a ~a ~n" lna lnb))
      (let inner ((k 1) (accum accum))
        (if (> k max-k) ; 不要越过有意义的边界
            accum
            (let ((as (loop a lna k '()))
                  (bs (loop b lnb (- n k) '())))
                     ; 计算 as 与 bs 的叉积
                     ; 并追加到 accum
              (let fold ((bs bs) (accum accum))
                (if (null? bs) (inner (+ 1 k) accum)
                  (let foldi ((as as) (accum accum))
                    (if (null? as) (fold (cdr bs) accum)
                      (foldi (cdr as)
                        (cons (append (car as) (car bs)) accum)))))))))
      ))

  (loop l (length l) n '()))


(define (set-equal? pred? l1 l2)
  (if (null? l1) (null? l2)
   (let loop ((l2-to-see l2) (l2-seen '()))
     (and (pair? l2-to-see)
          (if (pred? (car l1) (car l2-to-see))
              (set-equal? pred? (cdr l1) (append (cdr l2-to-see) l2-seen))
              (loop (cdr l2-to-see) (cons (car l2-to-see) l2-seen)))))))

; 测试两个幂集是否相等
(define (pset-equal? ps1 ps2)
  (set-equal? (lambda (s1 s2) (set-equal? equal? s1 s2)) ps1 ps2))

(define (v5-51)
  (let ((l '(1 2 3 4 5 6 7 8 9 10)))
    (let ((n5 (subsets-v5 l 5))
          (n51 (subsets-v51 l 5)))
      (pset-equal? n5 n51))))

(define test-l '(1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20))

(begin (time (subsets-v23 test-l 10)) #f)
(begin (time (subsets-v5 test-l 10)) #f)
(begin (time (subsets-v51 test-l 10)) #f)
```
