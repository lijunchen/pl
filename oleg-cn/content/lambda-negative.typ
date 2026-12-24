#import "../common.typ": *

= lambda 演算中的负数、减法、除法与对数 <oleg-lambda-negative>

#note[原文：#link("https://okmij.org/ftp/Computation/lambda-calc-div-neg.txt")[Negativism and division in lambda-calculus] 与 #link("https://okmij.org/ftp/Computation/lambda-calc-opposites.txt")[Subtraction, division, logarithms and other opposites in Lambda calculus]，分别于 2001 年 5 月 13 日和 5 月 29 日发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#neg")[Negative numbers, subtraction and division in lambda calculus]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

== lambda 演算中的负数与除法

本文演示非负整数和负整数上的基本算术运算——比较、加法、减法、乘法和除法。整数和整数上的运算都表示成纯无类型 lambda 演算中的项。仅有的构造块是标识符、抽象和应用，不用常量，也不用 δ 规则。归约只遵循大家熟悉的 β 代换和 η 规则。所有例子都能在一个 lambda 演算器上运行，你可以把它当作普通计算器来用。诚然，袖珍的德州仪器计算器更实用，尤其是在算大数的时候；不过 lambda 演算器更有艺术性，也更能给人启发。

lambda 演算中的负数看起来令人费解。自然数 n 有一个非常直观的表示：迭代子 cn，它把一个函数应用 n 次。下一个自然数 (succ cn) 把函数多应用一次。那么 cn 的前驱就该把函数少应用一次。可是，怎样才能#emph[撤销]一次函数应用呢？零的前驱又是什么意思？

本文将演示实现前驱的两种特设的办法和两种系统的办法。系统的办法会引入负数。其中一种偏理论；另一种则引出了任意整数上相当实用的运算。按照后一种办法，两个数的减法和除法都可以直截了当地定义出来。有意思的是，这些算术运算没有一个用到 Y 组合子，就连除法也不需要 Y。

下面所有的例子都采用一个实用 lambda 演算器［1］的记法。它是无类型 lambda 演算的正规序解释器。这个解释器允许给项起“简写”。简写不是一等的，也不改变 lambda 演算的语义，但有了它们，复杂的项定义起来、应用起来都容易得多。

先定义后继和几个 Church 数：

```scheme
(X Define %I (L x x))            ; I 组合子
(X Define %c0 (L f (L x x)))
(X Define %succ (L c (L f (L x (f (c f x))))))
(X Define* %c1 (%succ %c0))
(X Define* %c2 (%succ %c1))
```

这些以及其他众所周知的项可以在［2］中找到。`Define` 命令引入一个新的简写。星号 `*` 是严格的标记：`Define*` 先把第二个参数归约到正规形，再把它和简写关联起来。这样以后应用时就能省去一些归约。简写背后的项随时可以查看。例如，`(X expand-shortcuts %c2)` 打印出 `(L f (L x (f (f x))))`，正如所料。

现在来求正数 cn 的前驱，办法是把 cn 本身应用于特意选取的函数 f 和值 v：

```
(predp cn) ==defined-as== cn f v
```

f 要这样定义，使 (f z) 实际上相当于

```
if z == v then c0 else (succ z)
```

已知 z 要么是某个数 cn，要么是特殊值 v。所有 Church 数都有一个性质：(cn I) 就是 I，也就是说，恒等组合子是每个数的不动点。因此 ((cn I) (succ cn)) 归约为 (succ cn)。只需选取值 v，使 ((v I) (succ v)) 得出 c0。完整的解答如下：

```scheme
(X Define* %predp
   (L c (c
         (L z (z %I (%succ z))) ; 函数 f(z)
         (L a (L x %c0)))))     ; 值 v
```

前驱的这个定义是否真的管用？让演算器求值

```scheme
(%predp %c1) ;==> %c0
(%predp %c3) ;==> (L f (L x (f (f x))))
```

得到的分别是 Church 数 c0 和 c2。这一点自己就能看出来；还可以问演算器两个项是否等价，即它们的正规形是否相同（不计 α 转换）：

```scheme
(X equal?* (%predp %c1) %c0)
(X equal?* (%predp %c3) %c2)
```

两条命令都打印出预期的值 `#t`。

文件 `lambda-arithm-neg.scm`［3］还考察了另一种定义前驱的特设办法，以及第一种系统的办法。后者先引入 -1，把它定义为项 `(L b (%succ (%add b b)))` 的不动点：方程 b + b + 1 = b 的解的确是 -1。为简短起见，这里略过这些办法，转而介绍一种实用的方法，来定义整数和整数上的整套运算。

回想一下，Church 数 cn 的类型是 N，用 Haskell 的说法就是

```haskell
type N a = (a->a)->a->a
```

整数 `in` 定义为类型 Z 的值：

```haskell
type Z a = Sign a -> N a
type Sign a = a->a
```

整数 `in` 是在自然数之上的抽象：

```
in sign ==> cn，          对非负整数
in sign ==> sign . cn，   对负整数
```

所以，`in` 就是自然数加上一层对符号位的抽象。

```scheme
(X Define* %i0 (L sign %c0))    ; 整数零
(X Define* %i1 (L sign %c1))    ; 整数 +1
(X Define* %i-1 (L sign (L f (L x (sign (f x))))))      ; -1
```

我们引入

```scheme
(X Define* %c->i (L c (L sign c))) ; N a -> Z a
(X Define* %abs (L i (i %I)))      ; Z a -> N a
```

后一个定义依据的是这样一点：把恒等函数作为符号项传进去，实际上就去掉了符号。

按符号分情形的函数要复杂一些。它接受一个整数和三个项，根据整数的符号返回其中一个项。

```scheme
(X Define* %sign-case
   (L i (L on-positive (L on-zero (L on-negative
       (i
          (L _ on-negative)
          (L _ on-positive)
          on-zero))))))
```

分支就是把整数应用于三个适当选取的项。上面这个项中的下划线 `_` 是个普普通通的标识符，没有什么特别。现在可以引入第一个不等谓词 `negative?`：

```scheme
(X Define* %negative?
   (L i (%sign-case i %false %false %true)))
```

以及取反函数：

```scheme
; 给定一个非零自然数，把它变成负整数
(X Define* %c-negate (L m (L sign (L f (L x (sign (m f x)))))))

; Z a -> Z a
(X Define* %i-negate
   (L i (%sign-case i (%c-negate (%abs i)) %i0 (%c->i (%abs i)))))
```

顺便说一句，可惜 Haskell 无法给上面这个函数定型。不过若是在 Hugs 里试一试，会得到一条相当壮观的错误消息。

现在可以定义整数上的算术函数了。先从加一函数开始：

```scheme
; Z a -> Z a
; 整数 a 的后继
(X Define* %i-succ
   (L a
      (%sign-case a
       ; 如果这个数是正数
       (%c->i (%succ (%abs a)))
       ; 如果这个数是零
       %i1
       ; 如果这个数是负数
       (%i-negate
        (%c->i (%predp (%abs a)))))))
```

然后是加法函数：

```scheme
; Z a -> Z a -> Z a
; 两个整数 a 与 b 相加
(X Define* %i-add
  (L a (L b
    (%sign-case a
       ; a > 0
       (%sign-case b
         ; b > 0
           (%c->i (%add (%abs a) (%abs b)))
         ; b = 0
           a
         ; b < 0：把 b 加一，共 a 次
           ((%abs a) %i-succ b)
           )
       ; a = 0
       b
       ; a < 0
       (%sign-case b
         ; b > 0：把 a 加一，共 b 次
           ((%abs b) %i-succ a)
         ; b = 0
           a
         ; b < 0
           (%c-negate (%add (%abs a) (%abs b))))
))))
```

例如，要把 -2 和 +1 相加，就求值 `(%i-add (%c-negate %c2) %i1)`，得到 `(L sign (L f (L x (sign (f x)))))`，也就是 `%i-1`。

怀疑者或许会说，上面的定义看着像 Scheme，和纯 lambda 演算没什么关系。作为回答，让演算器揭示 `%i-add` 这个项背后的正规形。`(X expand-shortcuts %i-add)` 给出：

```scheme
(L a (L b (((a (L _ (((b (L _ (L sign (L f (L x (sign (((a (L x x)) f)
(((b (L x x)) f) x)))))))) (L _ (((b (L x x)) (L a (((a (L _ (((((a (L
x x)) (L z ((z (L x x)) (L f (L x (f ((z f) x))))))) (L g73 (L x (L f
(L x x))))) (L _ (L sign (L f (L x (sign (((((a (L x x)) (L z ((z (L x
x)) (L f (L x (f ((z f) x))))))) (L g74 (L x (L f (L x x))))) f)
x))))))) (L sign (L f (L x x)))))) (L _ (L sign (L f (L x (f (((a (L x
x)) f) x))))))) (L sign (L f f))))) a))) a))) (L _ (((b (L _ (((a (L x
x)) (L a (((a (L _ (((((a (L x x)) (L z ((z (L x x)) (L f (L x (f ((z
f) x))))))) (L g73 (L x (L f (L x x))))) (L _ (L sign (L f (L x (sign
(((((a (L x x)) (L z ((z (L x x)) (L f (L x (f ((z f) x))))))) (L g74
(L x (L f (L x x))))) f) x))))))) (L sign (L f (L x x)))))) (L _ (L
sign (L f (L x (f (((a (L x x)) f) x))))))) (L sign (L f f))))) b)))
(L _ (L sign (L f (L x (((a (L x x)) f) (((b (L x x)) f) x))))))) a)))
b)))
```

你看，这是个地地道道的 lambda 项，只由标识符、抽象和应用组成。印在 T 恤上，或者当壁纸图案，都很不错。睡觉之前对着它冥想，或许也大有裨益。

两个整数的减法相当简单：

```scheme
(X Define* %i-sub
   (L a (L b (%i-add a (%i-negate b)))))
```

两个整数的乘法也不太复杂：

```scheme
    (X Define* %i-mul
      (L a (L b
       ( ; 确定结果的符号
        (%sign-case a
           ; a > 0
           (%sign-case b
             (L x (L n x)) (L _ %i0) (L x (%c-negate x)))
           ; a = 0
           (L _ %i0)
   ; a < 0
   (%sign-case b
     (L x (%c-negate x)) (L _ %i0) (L x (L n x))))
(%mul (%abs a) (%abs b))))))
```

要把 -2 乘以 +3，就求值

```scheme
(%i-mul (%c-negate %c2) (%i-add %i1 (%i-add %i1 %i1)))
```

得到

```scheme
(L sign (L f (L x (sign (f (f (f (f (f (f x))))))))))
```

也就是 -6。

除法稍微麻烦一些。和乘法一样，先分析两个操作数的符号，确定结果的符号，然后作两个正数的除法。算法是经典的：不断从被除数中减去除数，直到结果小于除数，并数一数做了多少次减法。最后的计数就是商。用 Haskell 来说：

```haskell
mydiv dividend divisor = if dividend < divisor
        then 0
        else 1 + (mydiv (dividend - divisor) divisor)
```

类型的算术［4］背后也是这个算法。不过它依赖递归，而这里想避开递归。容易看出，给定正的除数和被除数，最多只需作“被除数”那么多次减法。如果用一个标志来说明减法已经做够了，那么正好迭代“被除数”那么多次也行。稍微形式化一点：

```haskell
mydiv dividend divisor =
      let div_iter (current, flag, accumulator) =
                   if flag || (current < divisor)
                   then (current, True, accumulator) -- 减法做够了
                   else (current-divisor, False, 1+accumulator) -- 继续
      in
      case  ntimes dividend div_iter (dividend,False,0) of
            (_,_,accum) -> accum
      where ntimes n =          -- Church 数 n
              case n of 0 -> (\f seed -> seed)
                        n -> (\f seed -> ntimes (n-1) f (f seed))
```

两个任意整数相除的 lambda 项如下：

```scheme
(X Define* %i-div
  (L a (L b
   ( ; 确定结果的符号
    (%sign-case a
       ; a > 0
       (%sign-case b
         (L x (%c->i x)) (L _ %true) (L x (%c-negate x)))
       ; a = 0
       (L _ %i0)
       ; a < 0
       (%sign-case b
         (L x (%c-negate x)) (L _ %true) (L x (%c->i x))))
    ; 现在用 x 除以 y，x 和 y 是两个正整数
    ((L x (L y
     (%cdr (%cdr
      (x                ; 由被除数驱动迭代
       %I
       (L u
          ((L current (L flag (L accum
              (%if flag u  ; 完成了
                   ((L diff              ; current - y
                       (%sign-case diff
                                        ; diff > 0
                                   (%cons diff (%cons %false (%succ accum)))
                                        ; diff = 0
                                   (%cons diff (%cons %true (%succ accum)))
                                        ; diff < 0
                                   (%cons diff (%cons %true accum))))
                    (%i-sub current y))))))
           (%car u) (%car (%cdr u)) (%cdr (%cdr u))))
       (%cons x (%cons %false %c0)))))))
     (%c->i (%abs a)) (%c->i (%abs b)))))))
```

序对和序对的选择子——`%cons`、`%car`、`%cdr`——采用通常的定义［2］。除以零该怎么办，得由我们决定。我们可以把它定为任何想要的东西，也可以什么都不是（没有正规形）。这里选择让 x/0 返回 `true`。一来，`true` 不是数；二来，`true` 是 `false` 的反面，而在 lambda 演算里，和在 C 与 Perl 里一样，`false` 和 0 是同义词。

几个除法的例子：

```scheme
; 2/3 => (L sign %c0), 即整数 0
(%i-div (%c->i %c2) (%c->i %c3))
; -3/-2 ==> (L sign (L f f)), 即 +1
(%i-div (%i-add %i-1 (%i-add %i-1 %i-1)) (%i-add %i-1 %i-1))
; 5/2 ==> (L sign (L f (L x (f (f x))))), 即 2
(%i-div (%i-succ (%i-mul (%i-add %i1 %i1) (%i-add %i1 %i1)))
        (%i-add %i1 %i1))
```

它们需要大量的归约。和现实生活截然不同，在 lambda 演算里，拆开项要比构造项难得多。

至此，整数的四则运算都实现了，所用的只有 β 归约和 η 归约，而项只由变量、抽象和应用组成。你真的可以用 lambda 演算来报税。不过，如果你用一个 lambda 项来表示应缴的税款，国税局见了恐怕也不会比见到你用一堆一美分硬币来缴税更高兴。

下一篇文章将讨论归纳组合子（又名 fold）、Ackermann 函数，以及不用不动点组合子来实现阶乘函数。

我想用另一幅漂亮的壁纸图案来结束本文：实现两个整数相除的、不加修饰的 lambda 项。它是执行 `(X expand-shortcuts %i-div)` 的结果。可惜网络礼仪不许我这样做：这个项有点儿长。所以我只给出它的链接：

#link("https://okmij.org/ftp/Computation/lambda-arithm-div-term.scm")[`lambda-arithm-div-term.scm`]

你可以把这个图案印到壁纸或者 T 恤上。后者可以用来演示：除法不过是把一些用线连着的布片重新排列一番（当然，你得先把 T 恤适当地撕碎）。重新排列的规则（β 和 η）相当简单，大概连鸟都教得会。

=== 参考文献

［1］#link("https://okmij.org/ftp/Computation/lambda-calc.html#lambda-calculator-scheme")[A practical Lambda-calculator]（已收入本文集的《Lambda 演算与 lambda 演算器》）

［2］#link("https://okmij.org/ftp/Scheme/lambda-arithm-basic.scm")[Basic lambda terms]

［3］#link("https://okmij.org/ftp/Computation/lambda-arithm-neg.scm")[Negative numbers and four arithmetic operations on integers]

［4］#link("https://okmij.org/ftp/Computation/type-arithmetics.html")[Type Arithmetics. Computation based on the theory of types]（已收入本文集的《类型算术》）

== lambda 演算中的减法、除法、对数以及其他反运算

Peter Hancock 写道：

#quote(block: true)[有一件事让我印象深刻：+、\*、^ 和 0 的组合子在组合上是完备的，而且（在 η 相等的意义下）满足一些漂亮的代数性质，让人想去寻找它们的“反运算”。]

看来，只要耍点花招，总能引入“反运算”：

- 给定 Church 数 cn，把 -cn 定义为项 `\x.(x+x+cn)` 的最小不动点；#footnote[译注　原文写作 `\x.(x+x+a)`，其中的 a 应为 cn。]
- 给定两个 Church 数 cn 和 cm，把 cn/cm 定义为项 `\x.(cm*x + (-cn) + x)` 的最小不动点；
- 给定 Church 数 cn，把 sqrt(cn) 定义为项 `\x.((x*x+cn)/c2/x)` 的最小不动点（牛顿法）；
- 给定两个 Church 数 cn 和 cm，把 log(cn,cm)（以 cm 为底）定义为项 `\x.(cm^x - cn + x)` 的最小不动点。

如果所需的不动点不存在，相应的 lambda 项就没有正规形，因而“求值”为“底”。

和许多涉及 Y 组合子的项一样，这些表达式不太实用。抱负小一些、更脚踏实地的算法看来效果更好：

- 定义 cn - cm：数一数要对 cm 应用多少次 succ，结果才不小于 cn；
- 定义 (quotient cn cm)：数一数要给 c0 加上多少次 cm，结果才达到或超过 cn；
- 定义 cn 以 cm 为底的离散对数：数一数要用 cm 乘 c1 多少次，结果才达到或超过 cn。

这些基本上就是前一篇文章背后的算法。它们与不动点的版本呈现出某种对偶性……

后一组算法要求能比较两个 Church 数，而这很容易做到。要看数 a 是否大于数 b，只需取一个“到零为止”的前驱，对 a 应用 b 次。如果结果非零，a 就确实大于 b。还有一种更快、更省内存的算法：让数 a 建一个列表，再让数 b 一个单元一个单元地把它拆掉。如果还有剩下的，a 就大于 b。

用 lambda 演算器的记法来写：

```scheme
; 数 a 用来建立一个列表
; (%cons %true (%cons %true .... (cons %false %false)))
; 其中有多少个 %true 项，a 就是多少

(X Define* %greater?
   (L a (L b
      ; 检查列表是否还有剩余：
      ; 当前单元是不是 nil
     (%car
      (b
       ; 拆解列表。一遇到 nil 就停下
       (L z (%if (%car z) (%cdr z) z))
       ; 建立列表
       (a
        (L z (%cons %true z))
        (%cons %false %false)) ; 初始单元，即 nil
)))))
```

其中 `%cons`、`%car` 和 `%cdr` 按 lambda 演算中通常的方式定义：

```scheme
(X Define %true (L x (L y x)))
(X Define %false (L x (L y y)))
(X Define %cons (L x (L y (L p (p x y)))))
(X Define %car (L p (p %true)))
(X Define %cdr (L p (p %false)))
```

验证一下：

```scheme
(%greater? %c1 %c0) ;==> %true
(%greater? %c0 %c0) ;==> %false
(%greater? %c2 %c3) ;==> %false
(%greater? %c3 %c1) ;==> %true
```

演算器打印出的求值结果的确是 `%true` 或 `%false`，这一点挺不错。下面是不加任何修饰的比较函数 `%greater?`，它只由变量、抽象和应用组合而成：

```scheme
(L a (L b
  (((b (L z (((z (L x (L y x))) (z (L x (L y y)))) z)))
     ((a (L y (L p ((p (L x (L y x))) y))))
      (L p ((p (L x (L y y))) (L x (L y y))))))
   (L x (L y x)))))
```
