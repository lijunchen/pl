#import "../common.typ": *

= Eratosthenes 筛法：从 Scheme 过程到 syntax-rules 宏 <oleg-eratosthenes-sieve>

#note[原文：#link("https://okmij.org/ftp/Scheme/Eratosthenes-sieve.txt")[Even better Eratosthenes sieve] 与 #link("https://okmij.org/ftp/Scheme/Eratosthenes-sieve-macro.txt")[Scheme-\>syntax-rules]，分别于 2001 年 11 月 13 日和 2002 年 7 月 15 日发布在新闻组 comp.lang.scheme 上；前者后来增补了第二个算法。索引页条目见 #link("https://okmij.org/ftp/Algorithms.html#Eratosthenes-sieve")[Eratosthenes and other number sieves]（已收入本文集的《算法与数据结构》）。]

== 不那么朴素的 Eratosthenes 筛法

关于两个随机整数互素的概率的那个讨论串扯得太远了，为表忏悔，我谨在此提交一篇只谈 Scheme 的帖子。本文给出 Eratosthenes 筛法的一种不那么朴素的实现。代码计算不超过给定数 N 的素数序列，速度相当快。这个算法的精妙之处，在于不在偶数上浪费时间和空间。本文还给出一个用精确有理数计算的例子。

Eratosthenes 筛法的说明见 #link("http://mathworld.wolfram.com/SieveofEratosthenes.html")。

在朴素的实现中，我们使用大小为 N+1 的向量 `v`。`v[i]` 是布尔值，表示整数 i（i=0..N）的状态。如果整数 i 已被消去（从筛子里漏掉了），`v[i]` 就是 `#f`。起初 `v` 的元素全部置为 `#t`，只有 `v[0]=v[1]=#f`（0 和 1 显然不是素数）。我们先找到第一个使 `v[i]` 为 `#t` 的 i（大于上一个找到的素数），把 i 加入#footnote[译注　原文此处作“把 `v[i]` 加入”，应是把 i 本身加入。]已找到的素数的列表，并消去 i 的所有倍数，也就是把 `v[2i]`、`v[3i]` 等都置为 `#f`。如此重复，直到没有什么可消去的为止。

除了 2，所有素数都是奇数，所以连考虑偶数都是浪费。现在，我们把 `v[i]` 解释为数 n(i) = (2\*i)+3 的状态。起初向量的所有元素都置为 `#t`。我们在 `v` 尚未检查的部分中找到第一个使 `v[i]` 为 `#t` 的 i，它对应于数 p(i) = (2\*i)+3。把这个数加入已找到的素数的列表，并消去它的所有倍数。由于不考虑偶数，只需消去奇数倍，即 (2k+1)\*(2\*i+3)，k=1, 2, …。也就是说，要把

```
v[ ( (2k+1)*(2*i+3) - 3 ) / 2 ] 置为 #f
```

即

```
v[ k*p(i) + i] = #f
```

算法就成为

```scheme
(define (prime-sieve N)
  (let* ((max-index (quotient (- N 3) 2))
         (v (make-vector (+ 1 max-index) #t)))
    ; i 是纸带上的当前下标
    ; primes 是已找到的素数的列表，次序相反
    (let loop ((i 0) (primes '(2)))
      (cond
       ((> i max-index) (reverse primes))
       ((vector-ref v i)
        (let ((prime (+ i i 3)))        ; 新找到的素数
          (do ((j (+ i prime) (+ j prime)))
              ((> j max-index))
            (vector-set! v j #f))
          (loop (+ 1 i) (cons prime primes))))
       (else
        (loop (+ 1 i) primes))))))
```

这个算法的主循环中没有乘法，更不用说除法了。

堪萨斯大学的 George Kangas 指出，如果允许一般的乘法，就可以免去把 `v` 的元素重复置为 `#f`。一旦发现素数 p(i) = (2\*i)+3，消去这一遍，即把 `v[ k*p(i) + i]` 置为 `#f`，可以从 k=i+1 开始，而不必从 k=1 开始；也就是说，从对应于素数平方的元素开始消去。`v` 中在这个下标之前的所有合数元素，在先前各遍中已经消去了。他还指出，对应于素数平方的元素一旦超出数组 `v`，就不可能再有什么有效的消去。这时就可以停下来，扫描向量 `v`，找出仍为 `#t` 的元素，收集相应的素数。

```scheme
(define (prime-sieve N)
  (let* ((max-index (max 0 (quotient (- N 3) 2)))
         (v (make-vector (+ 1 max-index) #t)))
    (let loop ((i 0))                   ; i 是纸带上的当前下标
      (cond
       ((vector-ref v i)
        (let* ((prime (+ i i 3))        ; 新找到的素数
               (p2i (+ i (* (+ i 1) prime)))) ; prime^2 的下标
          (do ((j p2i (+ j prime)))
              ((> j max-index))
            (vector-set! v j #f))
          (if (> p2i max-index)  ; 再消去下去没有意义，
                                 ; 所以从后往前扫描，收集素数
             (let collect ((i max-index) (primes '()))
               (cond
                ((negative? i) (cons 2 primes))
                ((vector-ref v i) (collect (- i 1) (cons (+ i i 3) primes)))
                (else (collect (- i 1) primes))))
             (loop (+ 1 i)))))
       (else (loop (+ 1 i)))))))
```

例如，`(prime-sieve 10000)` 给出不超过 10000 的所有素数的列表。最前面的 20 个是

```scheme
> (take 20 (prime-sieve 10000))
(2 3 5 7 11 13 17 19 23 29 31 37 41 43 47 53 59 61 67 71)
```

最后的 10 个是

```scheme
> (reverse (take 10 (reverse (prime-sieve 10000))))
(9887 9901 9907 9923 9929 9931 9941 9949 9967 9973)
```

计算不超过一百万的所有素数，Petite Chez #emph[解释器]只用了 0.579 秒 CPU 时间（Pentium IV 2GHz），第二个算法只用了 0.378 秒。顺便说一句，这样的素数有 78498 个，与素数计数函数的近似值 pi(1000000) = `(/ 1000000 (log 1000000))` = 72382 相当吻合。

为了演示精确有理数运算（在 Gambit 中实现），我们来计算 P(K) = Prod{ (1 - 1/p[i]^2), i=1..K}，其中 p[i] 是第 i 个素数（p[1]=2）。

```scheme
(define (approx N)
  (exact->inexact
   (apply *
          (map
           (lambda (p) (- 1 (/ 1 (* p p))))
           (prime-sieve N)))))
```

除了最后的 `exact->inexact`，所有计算都是精确的。

```scheme
> (approx 10)
.626938775510204
> (approx 100)
.6090337253995166
> (approx 200)
.6083818935932919
> (approx 1000)
.6080043073061253
> (approx 10000)
.6079330691140551
```

我们曾论证过，P(K) 收敛于 1/Z[2] = 6/Pi^2：

```scheme
> (let ((pi (* 4 (atan 1))))
    (/ 6 (* pi pi)))
.6079271018540267
```

看来的确如此。

== 把 Scheme 过程编译成 syntax-rules 宏

编写 `syntax-rules` 宏有一种更系统的办法，就是把相应的 Scheme 过程机械地转换过去。Scheme 函数开发和调试起来容易得多。确信 Scheme 代码正确之后，就把过程交给从 Scheme 到 `syntax-rules` 的编译器；结果只管用，不要看。作为例子，本文以 Eratosthenes 筛法为基础，开发一个更一般的素性测试 `syntax-rules` 宏。这种办法对 Joe Marshall 也有帮助，他曾写道：“我需要一个用 SYNTAX-RULES 写的 INTERCAL 编译器。”他只要把现有的 INTERCAL 编译器编译成 `syntax-rules` 就行了。

=== Eratosthenes 筛法

首先要指出，大多数 Eratosthenes 筛法的例子，特别是 Haskell 发行包中的例子，都是不正确的，它们歪曲了筛法。Eratosthenes 筛法的美，就在于完全没有除法（或相关的 `mod`）运算。在古代，不用除法的算法可是很大的优点。正因为如此，我们只用最少的算术就能编码素性测试。

Eratosthenes 筛法以空间换速度。我们在一张纸莎草纸上写下从 2 到所需上限的数。取第一个数，这里是 2，然后每隔一个数打一个孔#footnote[译注　即每数到第二个数就打孔，去掉 2 的倍数。]。再从头扫描，找到下一个没有打孔的数（即 3），从 3 开始，每数到第三个数就打孔。最后，留下的只有素数。照上面的描述，Eratosthenes 筛法带有命令式的味道，人们也常常这样实现它［注 1］。不过，并没有什么妨碍我们用纯函数式的风格改写这个算法，下一节就来说明。

Eratosthenes 筛法可以用来测试数 n 是不是素数。造出从 2 到 n 的数的列表，运行算法。如果列表的最后一个数被“打了孔”，n 就是合数；否则就是素数。

=== 纯函数式的、泛型的 Eratosthenes 筛法

首先要造出从 2 到 n 的数的列表。

```scheme
; 给定数 n，构造列表 (2..n)
(define (iota n)
  (letrec
      ((loop
        (lambda (curr counter)
          (if (less-than-two? counter) '()
              (cons curr (loop (incr curr) (decr counter)))))))
    (loop (number-two) n)))
```

请注意这个函数多么通用：它把整数当作抽象数据类型来处理，不关心整数实际上怎样实现。

```scheme
; 筛法本身
; 给定列表 (2..n)，返回筛过的列表，
; 其中所有合数都换成 0

(define (sieve lst)
  (letrec
      ((choose-pivot ; 选出 lst 中第一个非零元素
        (lambda (lst)
          (cond
           ((null? lst) lst)
           ((number-zero? (car lst)) ; 跳过零
            (cons (car lst) (choose-pivot (cdr lst))))
           (else
            (cons (car lst)          ; 用主元来筛，再递归
                  (choose-pivot
                   (do-sieve (car lst) (decr (car lst)) (cdr lst))))))))
       ; 运行筛子
       ; (do-sieve step current lst)
       ; 返回新的 lst，其中每隔 step 个元素就筛掉一个，
       ; 换成 0
       (do-sieve
        (lambda (step current lst)
          (cond
           ((null? lst) lst)
           ((number-zero? current)    ; 把当前元素换成零
            (cons (number-zero) (do-sieve step (decr step) (cdr lst))))
           (else
            (cons (car lst) (do-sieve step (decr current) (cdr lst)))))))
       )
    (choose-pivot lst)))

; 检查给定的数是不是素数：返回 'prime 或 'composite
; 先运行筛子，再检查最后一个元素是否已被筛掉

(define (is-prime n)
  (if (number-zero? (car (reverse (sieve (iota n)))))
      'composite
      'prime))
```

要测试这些函数，需要提供整数的一个实现。先用最方便的表示：

```scheme
(define (number-zero) 0)
(define (number-two) 2)
(define (incr n) (+ 1 n))
(define (decr n) (- n 1))
(define (less-than-two? n) (< n 2))
(define number-zero? zero?)
```

顺便说一句，运行 Eratosthenes 筛法所需的整数“方法”就只有这些。连一般的加法、减法或比较都不需要，更不用说乘法和除法了。下面是测试用例及其输出：

```scheme
(display (iota 5))
   ;==> (2 3 4 5)
(display (sieve (iota 5)))
   ;==> (2 3 0 5)
(display (sieve (iota 25)))
   ;==> (2 3 0 5 0 7 0 0 0 11 0 13 0 0 0 17 0 19 0 0 0 23 0 0)
(display (is-prime 19)) ;==> prime
(display (is-prime 25)) ;==> composite
```

接下来，选用整数的 Peano–Church 表示：

```scheme
(define (number-zero) '() )
(define (number-two) '(( () )) )
(define (incr n) (list n))
(define (decr n) (car n))
(define (less-than-two? n) (or (null? n) (null? (car n))))
(define number-zero? null?)
```

测试变成

```scheme
(display (iota '((((( () ))))) ))
   ;==> (((())) (((()))) ((((())))) (((((()))))))
(display (sieve (iota '((((( () ))))) )))
   ;==> (((())) (((()))) () (((((()))))))
(display (is-prime '((((((((((((((((((( () ))))))))))))))))))) ))
   ;==> prime
(display (is-prime '((((((((((((((((((((((((( () ))))))))))))))))))))))))) ))
   ;==> composite
```

看来一切都符合预期。

=== 编译成 syntax-rules

现在可以把过程 `iota`、`sieve` 和 `is-prime` 机械地编译成 `syntax-rules` 宏了。不过，先要把原语 `number-zero`、`number-two` 等实现为 `syntax-rules` 宏，并加入编译器的初始环境：

```scheme
     ,(lambda (env)
        (env-extend env 'incr '?incr
           applies-directly: #t
           cps-code:
           '(define-syntax ?incr
              (syntax-rules ()
                ((_ n k) (??!apply k  (n) ))))))

     ,(lambda (env)
        (env-extend env 'decr '?decr
           applies-directly: #t
           cps-code:
           '(define-syntax ?decr
              (syntax-rules ()
                ((_ (n) k) (??!apply k  n ))))))


     ,(lambda (env)
        (env-extend env 'less-than-two? '?less-than-two?
           applies-directly: #t
           if-fork: 'ifless-than-two?
           cps-code:
           '(define-syntax ?less-than-two?
              (syntax-rules ()
                ((_ ((n)) k) (??!apply k #f))
                ((_ x k)  (??!apply k #t))))))

; 等等
```

现在，运行编译器就行了：

```scheme
(define test-Eratosthenes
  '(
    (define (iota n)
        ; 与上面完全相同
    )
   (define (sieve lst)
        ; 与上面完全相同
   )
   (define (is-prime n) ; 与上面完全相同
     (if (number-zero? (car (reverse (sieve (iota n)))))
         'composite
         'prime))
   (define (reverse lst)
     (letrec ((loop
               (lambda (lst accum)
                 (if (null? lst) accum
                     (loop (cdr lst) (cons (car lst) accum))))))
       (loop lst '())))
))

(write-out init-env test-Eratosthenes
           ; 一个测试用例
           '(?iota ((((((( () )))))))
               (??!lambda (x) (?sieve (??! x)
                    (??!lambda (x) (display '(??! x))))))
)
```

完整的代码见

#link("https://okmij.org/ftp/Scheme/cps-macro-conv.scm")

编译产生文件 `/tmp/a.scm`。可以解释执行编译好的代码：

```bash
~> bigloo -i -hygien /tmp/a.scm
```

它打印出结果：

```scheme
(((())) (((()))) () (((((()))))) () (((((((()))))))))
```

如果对代码作宏展开，例如

```bash
~> bigloo -hygien -syntax /tmp/a.scm
```

就会看到，这个结果的确是在宏展开时算出来的。

我不敢把编译结果拿出来示人。好吧，还是给大家看看，不过只看一点点：

```scheme
(define-syntax
  ?is-prime
  (syntax-rules
    ()
    ((_ _?n _?kg1074)
     (?iota _?n
            (??!lambda
              (g1081)
              (?sieve
                (??! g1081)
                (??!lambda
                  (g1080)
                  (?reverse
                    (??! g1080)
                    (??!lambda
                      (g1079)
                      (?car (??! g1079)
                            (??!lambda
                              (g1078)
                              (?number-zero?
                                (??! g1078)
                                (??!lambda
                                  (g1075)
                                  (?iftrue?
                                    (??! g1075)
                                    (??!lambda
                                      (g1076)
                                      (??!apply _?kg1074 composite))
                                    (??!lambda
                                      (g1077)
                                      (??!apply
                                        _?kg1074
                                        prime))))))))))))))))

    (define-syntax
      ?iota
      (syntax-rules
        ()
        ((_ _?n _?kg1029)
         (letrec-syntax
           ((?loop (syntax-rules
                     ()
                     ((_ _?currg1031 _?counterg1032 _?kg1030)
                      (?ifless-than-two?
                        _?counterg1032
                        (??!lambda (g1033) (??!apply _?kg1030 ()))
                        (??!lambda
                          (g1034)
                          (?incr _?currg1031
                                 (??!lambda
                                   (g1036)
                                   (?decr _?counterg1032
                                          (??!lambda
                                            (g1037)
                                            (?loop (??! g1036)
                                                   (??! g1037)
                                                   (??!lambda
                                                     (g1035)
                                                     (?cons _?currg1031
                                                            (??! g1035)
                                                            _?kg1030)))))))))))))
           (?number-two
             (??!lambda
               (g1038)
               (?loop (??! g1038) _?n _?kg1029)))))))
```

汇编代码（呃，CPS 代码）从来都不好看。

为了测试这个素性测试器，我们编译下面的代码

```scheme
(write-out init-env test-Eratosthenes
           '(?is-prime (((((( () ))))))
                    (??!lambda (x) (display '(??! x))))
)
```

它宏展开成 `(display 'composite)`；再编译

```scheme
(write-out init-env test-Eratosthenes
           '(?is-prime ((((( () )))))
                    (??!lambda (x) (display '(??! x))))
)
```

它宏展开成 `(display 'prime)`。的确，6 是合数，5 是素数。

到 `syntax-rules` 的编译几乎没有作优化，结果非常慢。一般来说，Bigloo（以及许多其他系统）的 `syntax-rules` 实现都很慢，还占用大量内存，所以默认是关闭的。在 Bigloo 上，必须指定特殊标志 `-hygien` 才能启用 `syntax-rules` 宏。我猜没有人费心去优化宏展开器，因为没有人提过这个要求。

不过必须强调，这样开发宏非常快。全部开发和测试都用普通的 Scheme 过程来做。这些做完之后，翻译出来的 `syntax-rules` 宏#emph[就是能用]，再也不需要什么“宏学”了。

［注 1］本文第一部分实现了一个经过优化的命令式风格的 Eratosthenes 筛法。大于 2 的偶数都是合数，没有必要存储，该实现利用了这一点，所以时间和空间都省了一半。那里还计算了一百万以内的所有素数，并验证了一个先前已证明的等式 Prod{ (1 - 1/p[i]^2), i=1..K} → 1/Z[2] = 6/Pi^2，其中 p[i] 是第 i 个素数（p[1]=2）。
