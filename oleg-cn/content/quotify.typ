#import "../common.typ": *

= 从 Scheme 过程到 R5RS 宏：以 quotify 为例 <oleg-quotify>

#note[原文：#link("https://okmij.org/ftp/Scheme/quotify.txt")[Scheme procedure -\> R5RS macro, by example of quotify]，2002 年 2 月 6 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[Systematic Macro programming]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）。]

最近有人发帖询问怎样写一个 `quotify` 宏，这正好是个机会，可以演示怎样#emph[系统地]构造复杂的 R5RS 宏。我们先把所需的 S 表达式变换算法实现为普通的 Scheme 过程。Scheme 过程比较容易测试和调试。算法测试通过之后，再大体上#emph[机械地]把 Scheme 过程转换成 R5RS 宏。得到的宏也许效率不太高；尽管如此，算上总的开发时间，这种办法还是值得的，因为宏是出了名的难调试。为完整起见，也为了比较，我们还给出 `quotify` 的低级宏实现。

应当强调，得到的 R5RS 宏是模块化的，由一个个可以独立编写和测试的小片段构成。

从过程到宏的转换确实做得相当机械。昨晚我很累，转换时没怎么动脑筋。即使如此，所有的 R5RS 宏要么一次就成功，要么改正几处笔误和其他小错（比如本想打 `kf` 却打成 `kt`）之后就能工作。通常，R5RS 宏需要的调试，远不止改正拼写错误这么简单。

本文其余部分安排如下：

- 问题的陈述
- 过程式的解法：`quotify-fn`
- 把 `quotify-fn` 转换成低级宏 `quotify-ll`
- 用 CPS 改写 `quotify-fn`，并转换成 R5RS 宏 `?quotify`
  - CPS 原语 `cons-cps`、`car-cps`、`cdr-cps`、`ifpair?` 及其对应的 R5RS 宏
  - CPS 原语 `ifeq?` 及其对应的 R5RS 宏 `?ifeq?`
  - 使用原语：CPS 函数 `memq-cps` 及其对应的 R5RS 宏 `?memq`
  - CPS 高阶组合子 `map-cps` 及其对应的 R5RS 宏 `?map`
  - CPS 函数 `quotify-cps` 及其对应的 R5RS 宏 `?quotify`

所有代码都在 Bigloo 2.4b 上测试过。

== 问题的陈述

我们要写一个宏 `quotify`，它应当这样工作：

```scheme
(quotify (i j k) (4 k 5 l () (m i) ((('i)))))
==> `(4 ,k 5 l () (m ,i) (((',i))))
```

问题是接受一个表示树的 S 表达式，以非破坏的方式修改选定的叶节点。更确切地说，要接受一个 Scheme 表达式，有选择地对某些符号作反引用（unquote）。

== 过程式的解法：quotify-fn

首先，把所需的变换写成普通的 Scheme 过程。

```scheme
(define (quotify-fn symbs-l tree)
  (define (doit tree)
    (map
     (lambda (node)
       (if (pair? node)
         ; 递归处理子节点
           (doit node)
           (if (memq node symbs-l)
             ; 替换叶节点
               (list 'unquote node)
               node)))
     tree))
  (list 'quasiquote (doit tree)))

; 测试
(display (quotify-fn '(i j k) '(4 k 5 l () (m i) ((('i))))))
(newline)

; 上面的代码打印
        `(4 ,k 5 l () (m ,i) (((',i))))
```

== 把 quotify-fn 转换成低级宏 quotify-ll

```scheme
(define-macro (quotify-ll symbs-l tree)
  (define (doit tree)
    (map
     (lambda (node)
       (if (pair? node)
         ; 递归处理子节点
           (doit node)
           (if (memq node symbs-l)
             ; 替换叶节点
               (list 'unquote node)
               node)))
     tree))
  (list 'quasiquote (doit tree)))
```

为了测试反引用真的有效，我们求值下面的代码：

```scheme
(let ((i 'symbol-i) (j "str-j") (k "str-k"))
  (display (quotify-ll (i j k) (4 k 5 l () (m i) ((('i))))))
  (newline))
```

它打印出

```scheme
(4 str-k 5 l () (m symbol-i) ((('symbol-i))))
```

这证明标识符 `i`、`j` 和 `k` 的确被“反引用”了。

== 用 CPS 改写 quotify-fn，并转换成 R5RS 宏

=== CPS 原语 cons-cps、car-cps、cdr-cps、ifpair? 及其对应的 R5RS 宏

要把 `quotify-fn` 转换成 R5RS 宏，必须把过程改写成 CPS。但首先需要 `car`、`cdr` 等 Scheme 原语的 CPS 版本。我们将并行地开发这些原语和相应的 R5RS 宏。为了便于区分，R5RS 宏的名字都以 `?` 开头。CPS 的 R5RS 宏依靠宏 lambda（具体说来，就是 R5RS 宏 `??!apply` 以及记法 `??!lambda` 和 `??!`），其说明和定义见

#link("https://okmij.org/ftp/Scheme/syntax-rule-CPS-lambda.txt")（已收入本文集的《透明的宏 CPS 编程》）

```scheme
; cons A LST K
; 把 (A . LST) 传给 K

(define (cons-cps a b k)
  (k (cons a b)))

(define-syntax ?cons
  (syntax-rules ()
    ((_ x y k)
     (??!apply k (x . y)))))

; 把给定序对的第一个或第二个元素传给 K

(define (car-cps x k)
  (k (car x)))

(define (cdr-cps x k)
  (k (cdr x)))

(define-syntax ?car
  (syntax-rules ()
    ((_ (x . y) k) (??!apply k x))))

(define-syntax ?cdr
  (syntax-rules ()
    ((_ (x . y) k) (??!apply k y))))

; 检查 x 是不是序对。如果是，把 kt 应用于 x；
; 否则把 kf 应用于 x
(define (ifpair? x kt kf)
  (if (pair? x) (kt x) (kf x)))

(define-syntax ?ifpair?
  (syntax-rules ()
    ((_ (a . b) kt kf)
     (??!apply kt (a . b)))
    ((_ non-pair kt kf)
     (??!apply kf non-pair))))
```

=== CPS 原语 ifeq? 及其对应的 R5RS 宏 ?ifeq?

```scheme
; 如果 (eq? a b)，把 kt 应用于 a
; 否则把 kf 应用于 a

(define (ifeq? a b kt kf)
  (if (eq? a b) (kt a) (kf a)))

; ?ifeq? a b kt kf
; 这里稍微偷了点懒：如果 a 不是符号，
; 就总是认为不匹配。数、字面序对和字符串是否 eq?，
; R5RS 允许各实现自行决定。
; 只有这一段需要小心。不过它很小，可以单独调试，
; 与其他代码无关。

(define-syntax ?ifeq?
  (syntax-rules ()
    ((_ (x . y) b kt kf) ; a 不是符号：总为假
     (??!apply kf (x . y)))
    ((_ () b kt kf) ; a 不是符号：总为假
     (??!apply kf ()))
    ((_ a b _kt _kf)
     (let-syntax
         ((aux
           (syntax-rules (a)
             ((_ a kt kf)
              (??!apply kt a))
             ((_ other kt kf)
              (??!apply kf a)))))
       (aux b _kt _kf)))))

; 测试代码
(?ifeq? i i
       (??!lambda (r) (begin (display "OK:") (display '(??! r)) (newline)))
       (??!lambda (r) (begin (display "FAIL:") (display '(??! r)) (newline)))
)
(?ifeq? i j
       (??!lambda (r) (begin (display "OK:") (display '(??! r)) (newline)))
       (??!lambda (r) (begin (display "FAIL:") (display '(??! r)) (newline)))
)
```

=== 使用原语：CPS 函数 memq-cps 及其对应的 R5RS 宏 ?memq

```scheme
; 如果 a 在 lst 中出现，把子表传给 kt。否则把 () 传给 kf
(define (memq-cps a lst kt kf)
  (ifpair? lst
    (lambda (lst) ; 是序对
      (car-cps lst
        (lambda (x)
          (ifeq? a x
            ; 匹配
            (lambda (_) (kt lst))
            ; 不匹配
            (lambda (_)
              (cdr-cps lst
                (lambda (tail)
                  (memq-cps a tail kt kf))))))))
    (lambda (empty)
      (kf empty))))

; 测试代码
(memq-cps 'i '(j k l)
          (lambda (r) (display "OK:") (display r) (newline))
          (lambda (r) (display "FAIL:") (display r) (newline))
) ; 打印：FAIL:()

(memq-cps 'i '(j i l)
          (lambda (r) (display "OK:") (display r) (newline))
          (lambda (r) (display "FAIL:") (display r) (newline))
) ;  打印：OK:(i l)


(define-syntax ?memq
  (syntax-rules ()
    ((_ a lst kt kf)
     (?ifpair? lst
        (??!lambda (lst) ; 是序对
         (?car lst
          (??!lambda (x)
           (?ifeq? a (??! x)
            ; 匹配
            (??!lambda (_) (??!apply kt (??! lst)))
            ; 不匹配
            (??!lambda (_)
              (?cdr lst
                (??!lambda (tail)
                  (?memq a (??! tail) kt kf))))))))
    (??!lambda (empty)
      (??!apply kf (??! empty)))))))
```

请注意 `memq-cps` 与 `?memq` 多么相似。

```scheme
; 测试代码
(?memq i (j k l)
       (??!lambda (r) (begin (display "OK:") (display '(??! r)) (newline)))
       (??!lambda (r) (begin (display "FAIL:") (display '(??! r)) (newline)))
) ; 打印：FAIL:()

(?memq i (j i l)
       (??!lambda (r) (begin (display "OK:") (display '(??! r)) (newline)))
       (??!lambda (r) (begin (display "FAIL:") (display '(??! r)) (newline)))
) ; 打印：OK:(i l)
```

=== CPS 高阶组合子 map-cps 及其对应的 R5RS 宏 ?map

```scheme
; 把 CPS 函数 f 映射到表上
; map f () => ()
; map f (x . tail) => (f x . map f tail)

(define (map-cps f lst k)
  (ifpair? lst
     ; lst 中还有元素
     (lambda (lst)
       (car-cps lst
          (lambda (x)
            (f x
               (lambda (fx)
                 (cdr-cps lst
                    (lambda (tail)
                      (map-cps f tail
                               (lambda (res)
                                 (cons-cps fx res k))))))))))
     ; lst 是空的
     (lambda (empty)
       (k empty))))

; 测试代码
(map-cps (lambda (x k) (k (+ 1 x))) '(1 2 3 4) display)
(newline)

; ?map 沿用以前写好的代码，
; 它比直接翻译上面的过程稍微优化一些

(define-syntax ?map
  (syntax-rules ()
    ((_ f () k)
     (??!apply k ()))
    ((_ f (x . rest) k)
     (f x
      (??!lambda (new-x)
         (?map f rest
           (??!lambda (new-rest)
             (?cons (??! new-x) (??! new-rest) k))))))))
```

=== CPS 函数 quotify-cps 及其对应的 R5RS 宏 ?quotify

现在，解决问题所需的部件都齐了：

```scheme
(define (quotify-cps symbs-l tree k)
  (define (doit tree k)
    (map-cps
     (lambda (node k)
       (ifpair? node
         ; 递归处理子节点
         (lambda (node)
           (doit node k))
         (lambda (node) ; 节点不是序对
           (memq-cps node symbs-l
             ; 匹配
             (lambda (_) (k (list 'unquote node)))
             ; 不匹配：不动这个节点
             (lambda (_) (k node))))))
     tree
     k))
  (doit tree (lambda (conv-tree) (k (list 'quasiquote conv-tree)))))


; 测试代码
(quotify-cps '(i j k) '(4 k 5 l () (m i) ((('i)))) display)
(newline)
```

代码打印出

```scheme
(quasiquote (4 (unquote k) 5 l () (m (unquote i)) ((((quote (unquote i)))))))
```

对应的 CPS 宏是：

```scheme
(define-syntax ?quotify
  (syntax-rules (quasiquote unquote)
  ((_ symbs-l _tree _k)
   (letrec-syntax
       ((fn                     ; 要映射的函数
         (syntax-rules (unquote)
           ((_ node k)
            (?ifpair? node
                                        ; 递归处理子节点
                (??!lambda (node1)
                    (doit (??! node1) k))
                (??!lambda (node1) ; 节点不是序对
                    (?memq (??! node1) symbs-l
                                        ; 匹配
                      (??!lambda (_) (??!apply k (unquote (??! node1))))
                                        ; 不匹配：不动这个节点
                      (??!lambda (_) (??!apply k (??! node1)))))))))
        (doit
         (syntax-rules ()
           ((_ tree k)
            (?map fn tree k)))))
     (doit _tree
           (??!lambda (conv-tree)
                      (??!apply _k (quasiquote (??! conv-tree)))))))))
```

唯一需要留意的，是模式变量的名字遮蔽。最好避免遮蔽：可以手工给约束变量改名，也可以干脆让代码过一遍 alpha 转换器。

```scheme
; 测试代码
(let ((i 'symbol-i) (j "str-j") (k "str-k"))
  (display (?quotify (i j k) (4 k 5 l () (m i) ((('i))))
                     ; 下面差不多就是 (lambda (x) x)，
                     ; 也就是每个 CPS 函数的
                     ; 顶层 continuation
                     (??!lambda (r) (begin (??! r)))))
  (newline))
```

求值这段测试代码（`bigloo -i -hygien a.scm`），几分钟之后，它打印出所要的结果：

```scheme
(4 str-k 5 l () (m symbol-i) ((((quote symbol-i)))))
```

得到的 R5RS 宏 `?quotify` 并不快。不过，我们还没有对大量使用的底层宏 `??!apply` 作任何优化。

所以，与通常的经验相反，R5RS 宏真的可以看起来就像普通的 Scheme 过程。
