#import "../common.typ": *

= 自应用是 call/cc 的不动点 <oleg-callcc-fixpoint>

#note[原文：#link("https://okmij.org/ftp/Scheme/callcc-fixpoint.txt")[Self-application as the fixpoint of call/cc]，2003 年 9 月 18 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[Lambda-calculator as a R5RS macro]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

本文说明 `(call/cc call/cc)` 在何种意义上等价于 `(lambda (x) (x x))`，并说明怎样通过 `call/cc` 来表达 Y。结果有一个显著的特点：#emph[不必]借助显式的自应用，也能表达 Y。我们还将演示怎样用 `syntax-rules` 来证明定理。

*定理 1.* 以下表达式

```scheme
- ((call/cc ... (call/cc call/cc)) p)
- ((call/cc ... (call/cc (call/cc id))) p)
- ((lambda (x) (x x)) p)
```

（其中 `p` 是值）的按值调用 CPS 变换是 beta 等价的。

这里 `(call/cc ...)` 表示零次或多次应用 `call/cc`，`id` 是恒等函数 `(lambda (x) x)`。

换句话说，

```scheme
- (lambda (p)  ((call/cc ... (call/cc call/cc)) p))
- (lambda (p)  ((call/cc ... (call/cc (call/cc id))) p))
- (lambda (p)  ((lambda (x) (x x)) p))
```

是按值调用观察等价的。

举例说明（采用高阶语法）：

```scheme
   (define (p x) (if (eq? x p) '(p p) `(p ,x)))

   ((lambda (x) (x x)) p)
求值得到===> (p p)
   ((call/cc call/cc) p)
求值得到===> (p p)
   ((call/cc (call/cc call/cc)) p)
求值得到===> (p p)
   ((call/cc (call/cc (call/cc (call/cc (call/cc (lambda (x) x)))))) p)
求值得到===> (p p)
```

一句朗朗上口的话：自应用是 `call/cc` 的不动点。

*推论 1.* 通过 `call/cc` 定义的 Y 组合子，它不含显式的自应用：

```scheme
(define (Y f)
  ((lambda (u) (u (lambda (x) (lambda (n) ((f (u x)) n)))))
   (call/cc (call/cc (lambda (x) x)))))
```

这里我们利用了一个事实，即

```scheme
((lambda (u) (u p)) (call/cc call/cc))
```

与

```scheme
((lambda (u) (u p)) (lambda (x) (x x)))
```

观察等价。

*推论 2.* 通过 `call/cc` 计算阶乘：

```scheme
(define fact
  (lambda (f) (lambda (n)
    (if (<= n 0) 1 (* n (f (- n 1)))))))
```

给定上面 Y 的定义，

```scheme
(list ((Y fact) 5) ((Y fact) 6) ((Y fact) 7))
```

的确返回

```scheme
'(120 720 5040)
```

另可参考：

#link("http://google.com/groups?selm=7eb8ac3e.0302131759.4735faf3%40posting.google.com")

为避免误解，务必弄清定理说了什么，特别是没有说什么。定理说的是，只要 `p` 是值，`((call/cc call/cc) p)` 与 `((lambda (x) (x x)) p)` 就是按值调用观察等价的。定理绝对#emph[没有]说 `(call/cc call/cc)` 与 `(lambda (x) (x x))` 观察等价，因为一般说来它们并不等价。等价只在特定的上下文中成立，应用于值就是其中之一。下面的引理应当能说清楚这一点。先举几个例子：

```scheme
(define (foo self)
  (if (procedure? self) (self #f)
      (begin (display "!") (newline))))

(define (exp1)
  (let ((f (call/cc call/cc)))
     (f (begin (display "OK") foo))))


(define (exp2)
  (let ((f (lambda (x) (x x))))
     (f (begin (display "OK") foo))))


(define (exp3)
  (let ((f (lambda (y) ((call/cc call/cc) y))))
     (f (begin (display "OK") foo))))
```

求值 `(exp1)` 打印 `OKOK!`，而求值 `(exp2)` 和 `(exp3)` 只打印 `OK!`。显然，`(exp1)` 不可能等价于 `(exp2)`。

也就是说，对 `(call/cc call/cc)` 作 eta 展开不是可靠的操作。一等 continuation 可能很微妙，所以形式化会有帮助。

== 定理 1 的证明

我们将使用 CPS 变换，其等式原封不动地取自 Danvy 和 Filinski 的“Abstracting Control”（第 2 页）。CPS 是源到源的翻译，因此理当使用 Scheme 的语法变换器。

```scheme
(define-syntax CPS
  (syntax-rules (lambda call/cc p)
    ((CPS (?e1 ?e2))                    ; 应用
      (lambda (k) ((CPS ?e1) (lambda (f) ((CPS ?e2) (lambda (a) ((f a) k)))))))
    ((CPS (lambda (x) ?e))              ; 抽象
      (lambda (k) (k (lambda (x) (CPS ?e)))))
    ((CPS call/cc)
      (lambda (k0)
        (k0 (lambda (p) (lambda (k)
                          ((p (lambda (a) (lambda (k1) (k a))))
                          k))))))
    ((CPS p)     ; 代表 *任意* 值的 Skolem 常量
      (lambda (k) (k pv)))
    ((CPS ?x)
      (lambda (k) (k ?x)))))
```

我们使用 Petite Chez Scheme，它提供形式 `(expand e)`，用来对表达式 `e` 作宏展开。

例如，

```scheme
> (expand '(CPS (lambda (x) (x x))))
(lambda (#:k)
  (#:k (lambda (#:x)
         (lambda (#:k)
           ((lambda (#:k) (#:k #:x))
            (lambda (#:f)
              ((lambda (#:k) (#:k #:x))
               (lambda (#:a) ((#:f #:a) #:k)))))))))
```

问题显而易见：lambda 太多了，其中一些本来可以归约掉。这些是行政 lambda。我们这里的所有表达式都肯定会终止，所以可以作完全的正规化，见附录。附录中定义的正是正规序的 lambda 计算器。所用的算法（把正规化看作 yacc 式的语法分析）详见

#link("https://okmij.org/ftp/Haskell/Lambda_calc.lhs")（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》）

```scheme
> (expand `(NORM ,(expand '(CPS (lambda (x) (x x))))))
(lambda (#:k)
  (#:k (lambda (#:x) (lambda (#:k) (#:x #:x #:k)))))
```

这个项看起来小多了，而且的确与手工推导的结果相符。

不过，这种嵌套的 `expand` 不好看，打起字来就更麻烦了。可以把 `NORM` 整合到 `CPS` 之中（实质上就是作毁林优化）。

```scheme
(define-syntax CPS
  (syntax-rules (lambda call/cc p)
    ((CPS (?e1 ?e2) . args)                     ; 应用
      (NORM (lambda (k) ((CPS ?e1) (lambda (f) ((CPS ?e2) (lambda (a)
      ((f a) k)))))) . args))
    ((CPS (lambda (x) ?e) . args)               ; 抽象
      (NORM (lambda (k) (k (lambda (x) (CPS ?e)))) . args))
    ((CPS call/cc . args)
      (NORM (lambda (k0)
        (k0 (lambda (p) (lambda (k)
                          ((p (lambda (a) (lambda (k1) (k a)))) k)))))
                          . args))
    ((CPS p . args)     ; 代表 *任意* 值的 Skolem 常量
      (NORM (lambda (k) (k pv)) . args))
    ((CPS ?x . args)
      (NORM (lambda (k) (k ?x)) . args))))

(define-syntax NORM
  (syntax-rules (lambda CPS)
    ((NORM t) (NORM t () ()))
    ((NORM (CPS e) env stack) (CPS e env stack))
    ((NORM (lambda (x) e) env ())
     (let-syntax ((ren (syntax-rules ()
            ((ren ?x ?e ?env) (lambda (x) (NORM ?e ((?x () x) . ?env) ()))))))
       (ren x e env)))
    ((NORM (lambda (x) b) env ((enve e) . stack))
      (NORM b ((x enve e) . env) stack))
    ((NORM (e1 e2) env stack)
      (NORM e1 env ((env e2) . stack)))
    ((NORM x () ()) x)
    ((NORM x () ((enve e) ...))
      (x (NORM e enve ()) ...))
    ((NORM x env stack)
      (let-syntax
        ((find
           (syntax-rules (x)
             ((find ?x ((x ?envs ?es) . _) ?stack) (NORM ?es ?envs ?stack))
             ((find ?x (_ . ?env) ?stack) (NORM ?x ?env ?stack)))))
        (find x env stack)))
    ))

> (expand `(CPS (lambda (x) (x x))))
(lambda (#:k)
  (#:k (lambda (#:x) (lambda (#:k) (#:x #:x #:k)))))
```

现在，在任何 Scheme 系统中，哪怕宏展开器只是二等的（如 Scheme48），也能看到结果。我们给 `NORM` 增加了一条规则，用来迫使未展开的 `CPS` 展开。

顺便说一句，我们本可以区分行政 lambda 与真正的 lambda。行政 lambda 是由 `CPS` 宏引入的，可以给它们换一个名字，让正规化器只归约它们，而把真正的 lambda 当作黑盒。不过这里不这样做，因为证明定理还需要归约一些“正经”的 lambda。反正我们是把这个 `CPS` 当作证明助理来用：如果花的时间太长，总还可以按 Control-C。

*引理 1.* `((lambda (x) (x x)) p)` 的 CPS 变换是 `(lambda (k) (pv pv k))`。

证明：

```scheme
> (expand '(CPS ((lambda (x) (x x)) p)))
(lambda (#:k) (pv pv #:k))
```

*引理 2.* `(call/cc call/cc)` 的 CPS 变换是 `(lambda (k) (k (lambda (a) (lambda (k1) (k a)))))`。

证明：

```scheme
> (expand '(CPS (call/cc call/cc)))
(lambda (#:k)
  (#:k (lambda (#:a) (lambda (#:k1) (#:k #:a)))))
```

它的确与手工推导的结果相符。

*引理 3.* `(call/cc (call/cc call/cc))` 的 CPS 变换与 `(call/cc call/cc)` 的相同。

证明：

```scheme
> (expand '(CPS (call/cc (call/cc call/cc))))
(lambda (#:k)
  (#:k (lambda (#:a) (lambda (#:k1) (#:k #:a)))))
```

*引理 4.* `(call/cc (call/cc id))` 的 CPS 变换与 `(call/cc call/cc)` 的相同。

证明：

```scheme
> (expand '(CPS (call/cc (call/cc (lambda (u) u)))))
(lambda (#:k)
  (#:k (lambda (#:a) (lambda (#:k1) (#:k #:a)))))
```

*引理 5.* `((call/cc call/cc) p)` 的 CPS 变换与 `((lambda (x) (x x)) p)` 的相同。

证明：

```scheme
> (expand '(CPS ((call/cc call/cc) p)))
(lambda (#:k) (pv pv #:k))
```

再参见引理 1。

另外还有几对等价的表达式：

```scheme
(expand '(CPS (lambda (u) ((lambda (x) (x x)) u))))
(expand '(CPS (lambda (u) ((call/cc call/cc) u))))
```

两者共同的变换结果是：

```scheme
(lambda (#:k)
 (#:k (lambda (#:u) (lambda (#:k) (#:u #:u #:k)))))
```

以及

```scheme
(expand '(CPS ((lambda (u) (u p)) (call/cc call/cc))))
(expand '(CPS ((lambda (u) (u p)) (lambda (x) (x x)))))
```

两者共同的变换结果是：

```scheme
(lambda (#:k) (pv pv #:k))
```

*主定理的证明.* 设 `p` 是项，M 是 `((call/cc call/cc) p)`，N 是 `((lambda (x) (x x)) p)`。

根据 Plotkin 的模拟定理，

```
CPS_transform_v{eval_v{M}} = eval_v{CPS_transform{M} (lambda (x) x)}
```

其中 `=` 表示观察等价。由引理 5，`CPS_transform{M}` 与 `CPS_transform{N}` 完全相同。所以，

```
CPS_transform_v{eval_v{M}}  = CPS_transform_v{eval_v{N}}
```

证毕。

关于“不动点”的证明，由引理 2–4 作简单的归纳即得。

再详细说说观察等价。设 `C[]` 是按值调用的上下文，N 是项，且 `C[N] -*>v V`（即项 `C[N]` 按值调用归约为值），那么 `(CPS_transform{C[N]} \x.x)` 在任何策略下都求值为值。反过来，如果 `C[N]` 按值调用不能求值为值，那么 `(CPS_transform{C[N]} \x.x)` 在任何策略下也不能求值为值（见 Danvy/Filinski 的定理 2）。注意

```
CPS_transform{C[N]} = CPS_transform{N} k
```

（见 Danvy/Filinski 第 2.5 节，第 9 页末到第 10 页初的等式）。所以，CPS 变换相同的项是按值调用观察等价的，也就是说，把它们代入任何按值调用的上下文，终止行为都相同。

== 附录：用简单的 syntax-rules 宏写成的 lambda 计算器

第一次尝试：

```scheme
;(define-syntax NORM
;  (syntax-rules ()
;    ((NORM . args)
;      (mtrace (NORM1 . args)))))

(define-syntax NORM
  (syntax-rules (lambda)
    ((NORM e) (NORM e ()))
    ((NORM (lambda (x) e) ())
      (lambda (x) (NORM e ())))
    ((NORM t ((lambda x) . stack)) ; 把 lambda 当作高优先级的应用
     (NORM (lambda (x) t) stack))
    ((NORM (lambda (x) b) (e . stack)) ; 可约式
      (letrec-syntax
        ((ren
           (syntax-rules ()
             ((ren ynew y z ?x ?e ?stack)
              (let-syntax
                ((alpha
                  (syntax-rules ()
                   ((alpha y ??e)
                    (beta z ?x ??e ((lambda y) . ?stack))))))
                (alpha ynew ?e)))))
         (beta
           (syntax-rules (lambda x)
             ((beta x ?x ?e ?stack) (NORM ?e ?stack))
             ((beta (lambda (x) z) ?x ?e ?stack)
              (NORM (lambda (?x) z) ?stack))
             ((beta (lambda (y) z) ?x ?e ?stack)
              (let-syntax
                ((gensym (syntax-rules ()
                   ((gensym . args) (ren y . args)))))
              (gensym y z ?x ?e ?stack)))
             ((beta (?e1 ?e2) ?b ?e ?stack)
              (NORM (((lambda (x) ?e1) ?e)
                     ((lambda (x) ?e2) ?e)) ?stack))
             ((beta y ?x ?e ?stack) (NORM y ?stack)))))
        (beta b x e stack)))
    ((NORM (e1 e2) stack)
      (NORM e1 (e2 . stack)))
    ((NORM x ()) x)
    ((NORM x stack) (unwind x stack))
))


(define-syntax unwind
  (syntax-rules ()
    ((unwind t (t1 ...))
      (t (NORM t1 ()) ...))))
```

一些测试：

```scheme
,expand (NORM ((lambda (x) (x x)) (lambda (y) (y z))))
==> '(z z)

,expand (NORM ((lambda (x) (lambda (x) x)) 1))
==> (lambda (x) x)

,expand (NORM ((lambda (x) (lambda (y) (((f x) y) y))) (g y)))
==> (lambda (z) (f (g y) z z))


,expand (NORM (lambda (a) ((lambda (x) (lambda (a) (a x))) (a x))))
==> (lambda (a) (lambda (a1) (a1 (a x))))
,expand (NORM (lambda (a) ((lambda (x) (lambda (a) (x a))) a)))
==>        (z^z),
,expand (NORM (lambda (a) ((lambda (x) (lambda (b) (x a))) a)))
=>          (a^b^a#a)


,expand (NORM ((((lambda (a) (lambda (x) (lambda (a) (a x)))) (a x)) 1) 2))
==> (2 1)
,expand (NORM (((lambda (a) (lambda (x) (a (x a)))) 1) 2))
==> (1 (2 1))
,expand (NORM (((lambda (a) ((lambda (x)(lambda (a) (a x))) (a x))) 1) list))
==> (list (1 x))

对卫生性的一个很好的测试
,expand (NORM (((lambda (a) ((lambda (x) (lambda (a) (x a))) a)) list) 1))
==> (list 1) 求值得到 (1)
说明它的确是正规序求值器
,expand (NORM (((lambda (f) (lambda (x) x))
               ((lambda (x) (x x)) (lambda (x) (x x)))) 1))
==> 1
,expand (NORM ((lambda (c) (lambda (f) (lambda (x) (f ((c f) x)))))
               (lambda (f) f)))

,expand (NORM ((((lambda (c) (lambda (f) (lambda (x) (f ((c f) x)))))
               (lambda (f) f)) list) 0))

(((NORM ((lambda (c) (lambda (f) (lambda (x) (f ((c f) x)))))
               (lambda (f) f))) (lambda (u) (+ 1 u))) 0)
==> 2
```

这个正规化器是可靠的。但是，惰性代换

```scheme
(((lambda (x) ?e1) ?e) ((lambda (x) ?e2) ?e))
```

会复制 `?e`，造出越来越大的项。`?e1` 中很可能根本不出现 `x`，在这种情形下，一路带着 `?e` 纯属浪费。结果，对于复杂的表达式，正规化器很快就耗尽内存。问题不在于我们代换得太懒，而在于还不够懒。

第二次尝试：

```scheme
(define-syntax NORM
  (syntax-rules (lambda)
    ((NORM t) (NORM t () ()))
    ((NORM (lambda (x) e) env ())
     (let-syntax ((ren (syntax-rules ()
            ((ren ?x ?e ?env) (lambda (x) (NORM ?e ((?x () x) . ?env) ()))))))
       (ren x e env)))
    ((NORM (lambda (x) b) env ((enve e) . stack))
      (NORM b ((x enve e) . env) stack))
    ((NORM (e1 e2) env stack)
      (NORM e1 env ((env e2) . stack)))
    ((NORM x () ()) x)
    ((NORM x () ((enve e) ...))
      (x (NORM e enve ()) ...))
    ((NORM x env stack)
      (let-syntax
        ((find
           (syntax-rules (x)
             ((find ?x ((x ?envs ?es) . _) ?stack) (NORM ?es ?envs ?stack))
             ((find ?x (_ . ?env) ?stack) (NORM ?x ?env ?stack)))))
        (find x env stack)))
    ))
```

可以看到，`NORM` 有两种“归约”：

- 表达式相对于栈归约；
- 变量相对于环境归约。

可以看出，我们的确：

- 为每个可约式找到了最左最内的上下文；
- 正确地作 beta 归约（约束变量实际上都改了名）。

现在来研究 `(shift shift)` 等等。我们定义的 `shift` 与 `call/cc` 具有相同的签名：

```scheme
(define (shift* p) (shift f (p f)))
```

```scheme
(define-syntax CPS
  (syntax-rules (lambda call/cc shift*)
    ((CPS (?e1 ?e2) . args)                     ; 应用
      (NORM (lambda (k) ((CPS ?e1) (lambda (f) ((CPS ?e2) (lambda (a)
      ((f a) k)))))) . args))
    ((CPS (lambda (x) ?e) . args )              ; 抽象
      (NORM (lambda (k) (k (lambda (x) (CPS ?e)))) . args))
    ((CPS call/cc . args)
      (NORM (lambda (k0)
        (k0 (lambda (p) (lambda (k)
                          ((p (lambda (a) (lambda (k1) (k a)))) k)))))
                          . args))
    ((CPS shift* . args)
     (NORM
        (lambda (k0)
          (k0 (lambda (p) (lambda (c)
            ((p (lambda (x) (lambda (c2) (c2 (c x)))))
             (lambda (v) v))))))
            . args))
    ((CPS ?x . args)
      (NORM (lambda (k) (k ?x)) . args))))

> (expand '(CPS (shift* shift*)))
(lambda (#:k)
  (#:k (lambda (#:x) (lambda (#:c2) (#:c2 #:x)))))
> (expand '(CPS ((shift* shift*) p)))
(lambda (#:k) (#:k p))
> (expand '(CPS ((lambda (x) x) p)))
(lambda (#:k) (#:k p))
```

所以，`(shift* shift*)` 就是恒等函数。
