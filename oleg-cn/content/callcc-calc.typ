#import "../common.typ": *

= 用 syntax-rules 写的正规序直接风格 β 求值器，以及 call/cc 的反复应用 <oleg-callcc-calc>

#note[原文：#link("https://okmij.org/ftp/Scheme/callcc-calc-page.html")[Normal-order direct-style beta-evaluator with syntax-rules, and the repeated applications of call/cc]，作者最后更新于 2005 年 2 月 5 日。]

这是在 2004 年 12 月 4 日于印第安纳州布卢明顿举行的研讨会“Daniel P. Friedman: A Celebration”上所作的报告。

== 用 syntax-rules 写的正规序直接风格 β 求值器，以及 call/cc 的反复应用

- 形式地看 `call/cc` 的反复应用
- 写成 syntax-rules 的正规序直接风格 β 正规化器
- 用（2）证明（1）
- 几个不那么常见的例子

报告的题目展开来说，就是#emph[这个]。我们要谈 call/cc 和卫生的 Scheme 宏的一些不常提起的应用。例如，我们会把宏当作一种证明辅助工具，帮我们做繁琐的 lambda 演算。你们会看到，我们要谈的是不定界和定界的 continuation、continuation 传递风格变换，中间还绕道谈谈卫生宏和 β 正规化。所有这些话题都直接受到 Dan Friedman 的影响，这应该不足为奇——事实上，它们都是直接为回应他提出的挑战而做的。不过他本人可能并不知道。

== call/cc 挑战

```scheme
         ((call/cc call/cc) (call/cc call/cc))
```

```scheme
         (call/cc call/cc) ==> ??
         (call/cc (call/cc call/cc)) ==> ??
         (call/cc ... (call/cc call/cc)) ==> ??
         (call/cc ... (call/cc id)) ==> ??
```

```scheme
         (define (p x) (if (eq? x p) '(p p) `(p ,x)))
         ((call/cc (call/cc call/cc)) p)  ===> (p p)
```

一切始于大约两年前，对这句著名咒语的一番冥思。这句咒语是 Shriram 在 USENET 上披露的。把 call/cc 应用于它自身，得到什么？再来一次呢？再多来几次呢？要是换成恒等函数呢？

当然，一方面，这些问题似乎不值一提。只要把这些东西应用于一个合适的函数，像这样，答案很容易找到。这个函数会告诉我们什么被应用于什么。顺便说一句，这是类型导向的部分求值的一个实例。于是我们轻松发现，所有这些表达式都不过是自应用。更有意思的问题是：对 p 有没有附加条件？我们能证明吗？我们知道，一等 continuation 这个领域相当耐人寻味，足以让人有理由怀疑自己的直觉，转而依靠形式证明。顺便说一句，这里有一处意外，后面会讲到。

== call/cc 定理

定理 1. 表达式

- `((call/cc ... (call/cc call/cc)) p)`
- `((call/cc ... (call/cc (call/cc id))) p)`
- `((lambda (x) (x x)) p)`

（其中 `p` 是值）

经按值调用的 CPS 变换后，所得的项都 `beta` 等价。

醒目的口号 1. \
#emph[自应用是 call/cc 的不动点]

这里 (call/cc ...) 表示零次或多次应用 call/cc，id 是恒等函数 (lambda (x) x)。

为避免可能的误解，要弄清这个定理说了什么，特别是没说什么。定理说的是：只要 `p` 是值，表达式 `((call/cc call/cc) p)` 和 `((lambda (x) (x x)) p)` 在按值调用下观察等价。定理断然#emph[没有]说 `(call/cc call/cc)` 和 `(lambda (x) (x x))` 观察等价——因为一般说来它们并不等价。等价只在特定的上下文中成立，其中之一是应用于一个值。下面的引理会把这一点说清楚。这里有几个例子：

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

对 `(exp1)` 求值打印 `OKOK!`，而对 `(exp2)` 和 `(exp3)` 求值只打印 `OK!`。显然，`(exp1)` 不可能与 `(exp2)` 等价。

也就是说，对 `(call/cc call/cc)` 做 η 展开不是可靠的操作。一等 continuation 可能很棘手。正因如此，形式化才有用处。

== 证明定理：CPS

```scheme
         (define-syntax CPS
           (syntax-rules (lambda call/cc p)
             ((CPS (?e1 ?e2))
               (lambda (k) ((CPS ?e1) (lambda (f)
                  ((CPS ?e2) (lambda (a) ((f a) k)))))))
             ((CPS (lambda (x) ?e))
               (lambda (k) (k (lambda (x) (CPS ?e)))))
             ((CPS call/cc)
               (lambda (k0)
                 (k0 (lambda (p) (lambda (k)
                       ((p (lambda (a)
                             (lambda (k1) (k a)))) k))))))
             ((CPS p)
               (lambda (k) (k pv)))
             ((CPS ?x)
               (lambda (k) (k ?x)))))
```

定理的表述里提到了 CPS，所以最好的证明办法就是借助 CPS 变换。CPS 是源到源的翻译，因此我们理应使用 Scheme 的语法变换器。

这个宏一目了然：它就是标准的 CPS 变换，只不过是用拉丁字母而不是希腊字母写的。这里可以看到应用、抽象、call/cc、我们为值设的 Skolem 常量，以及其他值的 CPS。

== 需要更清晰的 CPS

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

我们将使用 Petite Chez Scheme，它很方便地提供了形式 `(expand e)`，可以对表达式 `e` 做宏展开。然而我们看到一个问题：展开的结果不太好看，lambda 有点太多了。我们知道怎么对付：把它们归约掉就行。我们需要一个 β 正规化器。于是，我们绕道去看看 lambda 演算器。

== Hilsdale-Friedman `lambda` 演算器

```scheme
         (define-syntax beta1
           (syntax-rules (lambda)
             ((beta1 (lambda (Formal) Body) SK FK)
              (beta1 Body (beta1-lambda-k SK Formal) FK))
             ((beta1 ((lambda (Formal) Body) Arg) SK FK)
              (lc-subst Arg Formal Body SK))
             ((beta1 (Op Arg) SK FK)
              (beta1 Op (beta1-op-k SK Arg)
                  (beta1 Arg (beta1-arg-k SK Op) FK)))
             ((beta1 X SK FK) (apply-syn-cont FK))))

         (define-syntax beta*
           (syntax-rules ()
             ((beta* Exp K)
               (beta1 Exp (beta*-k K)
                 (apply-syn-cont K Exp)))))

         (define-syntax beta*-k
           (syntax-rules ()
             ((beta*-k K NewExp) (beta* NewExp K))))
```

我们要找的 β 正规化器是一个源到源的变换器——也就是说，又是一个 Scheme 宏。在 2000 年蒙特利尔的 Scheme 研讨会上，Dan Friedman 和 Erik Hilsdale 发表了一篇论文，讲怎样#emph[系统地]编写卫生的 Scheme 宏。原来关键在于 CPS。有了那篇论文，又偶然发现了宏 lambda，人们写了大量 CPS 宏。这里的“大量”，既指这类宏的数量，也指每个这类宏的篇幅。

他们论文里的一个例子是正规序 β 正规化器。这里是一段#emph[简短的]摘录。beta1-lambda-k 和 lc-subst 这类宏的代码，在论文里占了满满一页双栏。

可以看到，这个正规序正规化器试图归约一个项，如果成功，就再归约结果，依此类推。这个算法可以用一句话概括：“煮到熟为止”。我得说，这种方法对我没有吸引力，大概因为我不喜欢下厨。于是我选了另一种算法——自底向上语法分析的算法，用的是 shift 和 reset——我是说，shift 和 reduce（移进和归约）。

== 直接风格的 `lambda` 演算器

```scheme
         (define-syntax NORM
           (syntax-rules (lambda)
             ((NORM t) (NORM t () ()))
             ((NORM (lambda (x) e) env ())
              (let-syntax ((ren (syntax-rules ()
                ((ren ?x ?e ?env)
                  (lambda (x) (NORM ?e ((?x () x) . ?env) ()))))))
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
                      ((find ?x ((x ?envs ?es) . _) ?stack)
                       (NORM ?es ?envs ?stack))
                      ((find ?x (_ . ?env) ?stack)
                       (NORM ?x ?env ?stack)))))
                 (find x env stack)))
             ))
```

这个演算器是用#emph[直接]风格写的。这里没有上一张幻灯片里的成功 continuation 和失败 continuation。它也是#emph[单独一个]自成一体的宏。它不直接做 α 改名，也不直接做代换。一切都与正规化融为一体，一切都推迟到尽可能晚的时刻。可以看到，这里唯一的递归是通过 `NORM` 自己做的。辅助宏并不直接递归，最后都退回到 `NORM`。

这是我的第二次尝试。第一次用的是代换语义：处理可约式时，正规化器要遍历并重建在其中做代换的那个项。不过那种重建是浅层的：遇到第一个应用就停下。我们不遍历应用的两个子项，而是许诺以后再往下遍历。做出这种许诺的办法，是在两个子项上各构造一个 β 可约式。的确，β 可约式就是代换的具体化。可惜，第一个正规化器还不够惰性——它会构造很大的中间项，很快就会耗尽内存。而且第一次尝试的代码也更大：光是代换部分就和现在整个正规化器一样大。

== 正规化示例

#align(center, table(
  columns: (auto, auto),
  stroke: none,
  align: (left, right),
  column-gutter: 3em,
  [`(\x. x x)(\x. x)`], [`env`#sub[`0`] `stack`#sub[`0`]],
  [#emph[`let`] `s`#sub[`1`]`=(\x. x)e`#sub[`0`]`:s`#sub[`0`] #emph[`in`] `\x.x x`], [`e`#sub[`0`] `s`#sub[`1`]],
  [#emph[`let`] `e`#sub[`1`]`=x.(\x. x)e`#sub[`0`]`:e`#sub[`0`] #emph[`in`] `xx`], [`e`#sub[`1`] `s`#sub[`0`]],
  [#emph[`let`] `s`#sub[`2`]`=x e`#sub[`1`]`:s`#sub[`0`] #emph[`in`] `x`], [`e`#sub[`1`] `s`#sub[`2`]],
  [`\x.x`], [`e`#sub[`0`] `s`#sub[`2`]],
  [#emph[`let`] `e`#sub[`2`]`=x.x e`#sub[`1`]`:e`#sub[`0`] #emph[`in`] `x`], [`e`#sub[`2`] `s`#sub[`0`]],
  [`x`], [`e`#sub[`1`] `s`#sub[`0`]],
  [`\x.x`], [`e`#sub[`0`] `s`#sub[`0`]],
))

如果 `e0` 和 `s0` 为空：

#align(center, table(
  columns: (auto, auto),
  stroke: none,
  align: (left, right),
  column-gutter: 3em,
  [`\x`#sub[`9`]`.`#emph[`let`] `e`#sub[`3`]` = x . x`#sub[`9`]` ()` #emph[`in`] `x`], [`e`#sub[`3`] `()`],
))

为了看清这个宏怎样工作，我们在初始环境 `env0` 和项栈 `stack0` 下，把这个示例项正规化。我们把二者简写为 `e0` 和 `s0`。我说过，这个算法和自底向上语法分析的算法几乎一样。项栈存放的是要应用于当前项的那些项。任何时刻，我们都保持下面的不变式：

#align(center)[`head (term ...`#sub[`stack`]`) =equiv= head term ...`]

除了这个栈，我们还有环境。我们的正规化器实现的是显式代换演算，环境就是那些代换的记录。它其实也是一个栈，用来处理约束变量的遮蔽。

我们的初始项是一个应用。我们把它的实参连同当前起作用的环境 `e0` 一起移进项栈。现在当前项是一个抽象，项栈不空——于是我们有了一个可约式。我们从项栈顶上取下一项，连同它保存的环境，压进环境栈，与约束变量 `x` 相关联。处理可约式要做的就这么多。不额外遍历项，也不做 α 改名。现在当前项是抽象的体，我们照常处理它。代换的事，只有到了不得不做的时候才做。当前项现在是一个应用，`x` 应用于 `x`，我们照前面的办法处理：把实参连同当前环境 `e1` 移进项栈。当前项现在是一个光秃秃的变量——这下不得不做代换了。我们拿这个变量对环境栈做归约：把与之相关联的项连同它的环境移出那个栈，放到当前位置，然后继续。我们的正规化器与自底向上语法分析器的唯一区别，就在这种重新分析。

现在我们又得到一个可约式：从项栈归约，移进环境栈。当前项变成单独一个 `x`，我们从环境归约，得到答案。可以看到，我们从来不为了代换而遍历一个项。代换成了整个正规化的一部分。我们也不做显式的 α 转换。只有在空栈上遇到 lambda 时，我们才潜到它下面去，这时就得把约束变量换成别的名字。我们同样不急于改名，只是在环境上建立一条记录，等到不得不做时，也就是碰上那个约束变量时，再做替换。

== 直接风格的 `lambda` 演算器

```scheme
         (define-syntax NORM
           (syntax-rules (lambda)
             ((NORM t) (NORM t () ()))
             ((NORM (lambda (x) e) env ())
              (let-syntax ((ren (syntax-rules ()
                ((ren ?x ?e ?env)
                  (lambda (x) (NORM ?e ((?x () x) . ?env) ()))))))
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
                      ((find ?x ((x ?envs ?es) . _) ?stack)
                       (NORM ?es ?envs ?stack))
                      ((find ?x (_ . ?env) ?stack)
                       (NORM ?x ?env ?stack)))))
                 (find x env stack)))
             ))
```

这又是我们的宏。这句简短的咒语是为了让宏展开器给我们一个词干相同的新名字。查看宏展开的结果时——我们会去看的——变量名与原始项中的名字相近，看起来舒服。

所以，有两个栈，也就有两种移进和两种归约。应用移进项栈。可约式归约项栈，移进环境栈。变量从环境栈归约。

再说一遍，lambda 演算的全部，其实就是这单独一个自成一体的宏。我们都知道，lambda 演算从表面上看确实非常简单。

== 带正规化的 CPS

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

```scheme
         > (expand `(NORM
                     ,(expand '(CPS (lambda (x) (x x))))))
         (lambda (#:k)
           (#:k (lambda (#:x)
              (lambda (#:k) (#:x #:x #:k)))))
```

有了正规化器，就可以把它用于 CPS 变换的结果。这是一种做法。可以看到，结果确实好懂多了。

不过，这种嵌套使用 `expand` 的写法并不好看，更别说敲起来麻烦了。我说过，我很懒。我们可以把 `NORM` 并入 CPS——做一次去森林化。

== 真正带正规化的 CPS

```scheme
         (define-syntax CPS
           (syntax-rules (lambda call/cc p)
             ((CPS (?e1 ?e2) . args)
               (NORM (lambda (k) ((CPS ?e1)
                   (lambda (f) ((CPS ?e2) (lambda (a)
                      ((f a) k)))))) . args))
             ((CPS (lambda (x) ?e) . args)
               (NORM (lambda (k)
                  (k (lambda (x) (CPS ?e)))) . args))
             ((CPS call/cc . args)
               (NORM (lambda (k0)
                 (k0 (lambda (p) (lambda (k)
                       ((p (lambda (a)
                             (lambda (k1) (k a)))) k)))))
                                   . args))
             ((CPS p . args)
               (NORM (lambda (k) (k pv)) . args))
             ((CPS ?x . args)
               (NORM (lambda (k) (k ?x)) . args))))
```

```scheme
         (define-syntax NORM
           (syntax-rules (lambda CPS)
             ((NORM (CPS e) env stack) (CPS e env stack))
             ...
```

这相当直截了当。我们给 CPS 变换器加上不透明的正规化状态 args，让它带着走；让变换器在变换之后做正规化。我们还给正规化器加了一条规则，处理推迟的 CPS。CPS 和正规化真正交织在了一起。

顺便说一句，我们很容易标出哪些 lambda 来自源表达式、哪些来自 CPS 本身——这样正规化器就只处理管理性的 lambda。另一方面，为了证明定理，我们还得再做几步归约。所以这里我们不区分管理性的 lambda 和正经的 lambda，能归约的都尽量归约。反正我们只把它当作辅助工具：要是花的时间太长，总还有 Control-C。

== 证明定理 1/3

引理 1. `(\x. x x)p` 的 CPS 变换是 \
`\k.pv pv k`

证明：

```scheme
         > (expand '(CPS ((lambda (x) (x x)) p)))
         (lambda (#:k) (pv pv #:k))
```

引理 2. `call/cc call/cc`#footnote[译注　原网页此处及引理 3—5 中的 call/cc 都排成了 `call` 带下标 `cc` 的样子，大概是转换时把斜杠误当作下标记号所致，这里一律写作 `call/cc`。] 的 CPS 是 \
`\k.k (\a. \k`#sub[`1`]`. k a)`

证明：

```scheme
         > (expand '(CPS (call/cc call/cc)))
         (lambda (#:k)
           (#:k (lambda (#:a) (lambda (#:k1) (#:k #:a)))))
```

证明定理所需的一切都齐备了。我们从上面这两条引理开始。

== 证明定理 2/3

引理 3. `call/cc (call/cc call/cc)` 的 CPS 变换与 `call/cc call/cc` 的相同

证明：

```scheme
         > (expand '(CPS (call/cc (call/cc call/cc))))
         (lambda (#:k)
           (#:k (lambda (#:a) (lambda (#:k1) (#:k #:a)))))
```

引理 4. `call/cc (call/cc id)` 的 CPS 变换与 `call/cc call/cc` 的相同

证明：

```scheme
         > (expand '(CPS (call/cc
                           (call/cc (lambda (u) u)))))
         (lambda (#:k)
           (#:k (lambda (#:a) (lambda (#:k1) (#:k #:a)))))
```

== 证明定理 3/3

引理 5. `(call/cc call/cc)p` 的 CPS 变换与 `(\x. x x)p` 的相同

证明：

```scheme
         > (expand '(CPS ((call/cc call/cc) p)))
         (lambda (#:k) (pv pv #:k))
```

== call/cc 定理

定理 1. 表达式

- `((call/cc ... (call/cc call/cc)) p)`
- `((call/cc ... (call/cc (call/cc id))) p)`
- `((lambda (x) (x x)) p)`

（其中 `p` 是值）

#emph[在按值调用下观察等价。]

由 Plotkin 模拟定理即得

#align(center)[`CPS_transform_v(eval_v M)=eval_v((CPS_transform M) (\x. x))`]

我们的引理，加上对它们平凡的归纳推广，表明这三个表达式的 CPS 变换完全相同。因此，定理由 Plotkin 模拟定理推出。

== 醒目的结论

- #emph[自应用是 call/cc 的不动点]
- #emph[宏展开器是证明辅助工具]
- #emph[直接风格的正规序 syntax-rule lambda 演算器]

#strong[#link("https://okmij.org/ftp/Scheme/callcc-fixpoint.txt")[callcc-fixpoint.txt]]

报告就以这几句醒目的口号作结。

不过，没有一篇计算机科学论文不算一算阶乘或斐波那契数就算完整。我们就来看阶乘。我们已经看到，借助 call/cc 可以得到自应用。而自应用正是 Y 组合子的核心。于是我们有了一个诱人的机会，可以把阶乘函数写成这样。

== 借助 call/cc 的阶乘

```scheme
         (begin
           (define fact
             ((lambda (f)
                ((lambda (u) (u (lambda (x)
                          (lambda (n) ((f (u x)) n)))))
                 (call/cc (call/cc (call/cc
                    (call/cc (call/cc (lambda (x) x))))))))
               (lambda (f) (lambda (n)
                    (if (<= n 0) 1 (* n (f (- n 1))))))))
           (display (map fact '(5 6 7)))
           (newline))
```

注意，这里既没有显式的递归，也没有迭代或自应用。

注意顶层的 `BEGIN`。附加题：它为什么在那里？有没有关系？

答案：对编译器没有关系，但如果代码是“load”进来的，或者是在解释器里敲进去的，就有关系。在大多数解释器（REPL）中——试过的有 Bigloo、Scheme48、Petite Chez、Gambit、Gauche——各条单独的顶层语句外面都隐含着一个提示符，它会截断 call/cc 中的 continuation。注意：cupto 那篇论文有力地论证了 continuation 应当有有限的范围——只在一个“提示符”之内起作用。而这里的技术恰恰依赖于 continuation 真正#emph[不受限]！

== 定界 continuation 的情形

```scheme
         (define (H a b)
           (lambda (on-h) (lambda (on-hv)
               ((on-h a) b))))

         (define (HV v)
           (lambda (on-h) (lambda (on-hv)
               (on-hv v))))

         (define-syntax greset
           (syntax-rules ()
             ((greset hr e) (hr (reset (HV e))))))

         (define-syntax gshift
           (syntax-rules ()
             ((gshift hs f e)
               (shift f* (H (lambda (x) (hs (f* x)))
                            (lambda (f) e))))))
```

我们知道，shift 和 reset 能#strong[宏]表达一切：从 `prompt` 和 `control`，一直到 `shift0`，甚至 `call/cc`——只要把它的提示符看作在无穷远的将来。这种宏表达很简单：这一对宏，随着简单函数 `hr` 和 `hs` 的不同选择，给出从 `shift` 和 `reset` 到 `prompt` 和 `control`，再到越来越不受限的 continuation 的一切。

== 定界 continuation 的情形

```scheme
         (define (hr-stop v)
           ((v
             ; on-h
             (lambda (f) (lambda (x)
                 (greset hr-stop (x f)))))
             ; on-hv
             (lambda (v) v)))
         (define hs-stop hr-stop)

         (define (hr-prop v)
           ((v (lambda (f) (lambda (x)
                 (x f))))
             (lambda (v) v)))

         (define (hs-prop v)
           ((v
             (lambda (f)
               (lambda (x)
                 (shift g
                   (H (lambda (y) (hs-prop (g (f y)))) x)))))
             (lambda (v) v)))

         (define-syntax prompt
           (syntax-rules ()
             ((prompt e) (greset hr-stop e))))
         (define-syntax control
           (syntax-rules ()
             ((control f e) (gshift hs-prop f e))))
```

函数 `hr` 和 `hs` 实际上各有两种选择。这里给出的是 `prompt` 和 `control` 的示例。其他定界 continuation 操作符——从 shift/reset 到 prompt0/control0 和 cupto——只要从这两种选择中为 `hr` 和 `hs` 各挑一种，就都能得到。 \
可以看到，shift 和 reset 确实能#emph[宏]表达 prompt 和 control。定界 continuation 的全部内容就是这些。

有了这些简单的定义，就可以测试下面这个求阶乘的表达式。

== 用 shift 和 control 算阶乘

```scheme
         (prompt
          (let ()
            (define (call/cc p)
              (shift* (lambda (f)
                 (f (p (lambda (x)
                   (shift* (lambda (g) (f x)))))))))

            (let ()
             (define fact
               ((lambda (u)
                  (u (lambda (x)
                       (lambda (n)
                         (if (<= n 0) 1
                               (* n ((u x) (- n 1))))))))

                 (call/cc (call/cc (call/cc
                   (call/cc (call/cc (shift* control*))))))))

               (display (map fact '(5 6 7)))
               (newline))))
```

这里 `shift*` 和 `control*` 是 shift 和 control 的过程版本，就像 call/cc 一样。我本可以把这里的 shift 和 control 对调。不过我喜欢幻灯片上的这种写法——好让你我都想起单中杰（Chung-chieh Shan）在 Scheme 2004 研讨会上发表的论文“Shift to Control”。那篇论文首次表明 shift/reset 和 prompt/control 的表达能力相同，也表明定界 continuation 这个领域仍有东西可以发现。

注：

```scheme
         (define (control* p) (control f (p f)))
```

`(shift* control*)` 等等的合理性，直接来自定界控制的操作语义——上下文归约语义。首先，`(shift* control*)` 就是 `(shift f (control* f))`，也就是 `(shift f (control g (f g)))`。下面令 `X`、`Y` 各为 shift 或 control；`reset?` 在 shift 的情形下为 `reset`，在 control 的情形下什么也没有。

```
         (reset (C [(X f (Y g (f g)))]))
         ==> (reset (Y g (f g)) with f x = (reset? C[x]))
         ==> (reset (f g) with f x = (reset? C[x]) and
                               g x = (reset? [x]))
         ==> (reset (f g) with f x = (reset? C[x]) and g = id)
         ==> (reset (reset? C[id]))
         ==> (reset C[id])
```

就好像 `(X f (Y g (f g)))` 只是 `id` 一样。 \
也容易看出，如果 `X` 是 shift，那么 `Y` 甚至可以是 `shift0` 或 `control0`——最终结果都一样。
