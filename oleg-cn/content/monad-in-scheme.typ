#import "../common.typ": *

= Scheme 中的单子式程序设计 <oleg-monad-in-scheme>

#note[原文：#link("https://okmij.org/ftp/Scheme/monad-in-Scheme.html")[Monadic Programming in Scheme]，作者最后更新于 2005 年 7 月 4 日。]

+ 引言
+ Scheme 中的顺序编号单子
+ 例子
+ 推广到多个单子
+ 参考文献及进一步讨论的线索

这是在 Scheme 中做单子式程序设计的一个例子，把某个状态单子的 Haskell 代码和相应的 Scheme 代码并排列出来对照。

== 引言

本文缘起于 comp.lang.functional 上的一个提问：怎样构造节点都标上唯一整数的树。提问者说：“理想情况下，每个项（节点）都要在构造时就关联上自己的 id。要以这种（引用透明的）方式实现它，一个显而易见的办法是弄一组状态，一直把它传给每一个函数。但这似乎相当烦琐。”

命令式的解法显而易见：引入一个全局变量 `current_id`，用它的值来标记每个新分配的树节点，然后让这个变量加一。函数式的解法也比较直截了当：每个创建树或操作树的函数都必须多接受一个参数，即标记计数器的当前值。函数应当返回多个值：计算的结果，以及计数器的值（也许已经加过一）。后一种解法确实显得烦琐，要用到多值，而且难看。有没有办法既纯函数式#emph[又]优雅地解决这个问题呢？

有人提出了一个 Haskell 解法 \[SN-monad\]，靠单子把存放新节点标记的计数器藏起来。这个解法看来确实达到了目的：构造带标记的树，看上去和构造不带标记的树一样简单。计数器变量藏得好好的。然而它确实存在，#emph[不露痕迹地]贯穿所有的计算。把这个解法用 Scheme 写出来，应该挺有意思。

== Scheme 中的顺序编号单子

我们会在 Scheme 代码中引用 Haskell 代码，以便对照，也起说明作用。Haskell 代码以 `;--` 注释标出。

我们先为带整数标记的值定义一个数据类型。可以用记录或关联表，不过一个简单的点对就够了：

```scheme
             ;-- type Numbered a = (Int,a)
     (define (make-numbered-value tag val) (cons tag val))
             ; 值的各分量的取值器
     (define (nvalue-tag tv) (car tv))
     (define (nvalue-val tv) (cdr tv))
```

我们需要定义一个计数单子及其两个基本操作：`bind`（又写作 `>>=`）和 `return`。在 Haskell 中这样写：

```scheme
     ;-- newtype NumberedM a = NumberedM (Int -> Numbered a)
     ;-- instance Monad NumberedM where
     ;--    NumberedM m >>= f = NumberedM $ \n -> let (n1,v)       = (m n)
     ;--                                              NumberedM m' = f v
     ;--                                              (n1',v')     = (m' n1)
     ;--                                          in (n1',v')
     ;--    return x = NumberedM $ \n -> (n,x)
```

用 Scheme 表达它有两种办法。本节讨论容易的那一种，只要我们只用一个单子，或者不把不同单子的对象混在一起，它就够用了。这时，Haskell 解法里看得到的那些类型标记都不需要。我们的单子就是一个函数 `Int -> Numbered a`。单子是一个延迟的计算，在我们这里就是一个 lambda 表达式。它接受计数器的值，完成它该做的计算，返回用（也许已经加过一的）计数器标记的结果。

两个基本操作这样引入：

```scheme
             ;-- return:: a -> NumberedM a
     (define (return val)
       (lambda (curr_counter)
         (make-numbered-value curr_counter val)))
```

以及

```scheme
           ;-- (>>=):: NumberedM a -> (a -> NumberedM b) -> NumberedM b
     (define (>>= m f)
       (lambda (curr_counter)
         (let* ((m_result (m curr_counter))
                (n1 (nvalue-tag m_result))   ; m 所代表的延迟计算
                (v  (nvalue-val m_result))   ; 的结果

                (m1 (f v))                   ; 把结果喂给 f，得到另一个 m1
                )
           (m1 n1))))                        ; 更大的单子的结果
```

绑定操作符 `>>=` 用一个单子 `m` 和一个函数 `f`（应用到一个值上会得出一个单子）造出一个“更大的”单子。这个更大的单子是一个延迟的计算，它包含了 `m` 和 `f` 所代表的两个计算。绑定操作符的任务是把这两个计算合并起来，并负责把状态（在我们这里就是计数器）从一个计算传给另一个计算。绑定操作符的代码先把单子 `m` 应用到 `curr_counter` 上。这就执行了那个延迟的计算，得到它的结果和新的计数器。我们把 `f` 应用到延迟计算 `m` 的结果上，得到另一个单子 `m1`。`m1` 是个函数，把它应用到 `m` 返回的计数器上，就得到一个带标记的值，即组合后的单子的结果。

单子公理成立，这很容易验证。的确，`return` 是 `bind` 的左单位元和右单位元，即

```scheme
     (>>= (return v) f) ==is-the-same-as==> (f v)

     (>>= m (lambda (v) (return v))) ==is-the-same-as==> m
```

的确，直接检查就能看出，`(>>= m (lambda (v) (return v)))` 把 `(m counter)` 的结果拆成两部分，再原样拼回去。

绑定操作显然满足结合律：

```scheme
     (>>= m (lambda (v) (>>= (f v) g)))
       <==is-the-same-as==>
     (>>= (>>= m f) g)  ; v 在 g 和 f 中都不自由出现
```

可见我们确实构造出了一个单子。除了规范的 `return` 和 `bind` 操作，我们还需要一个操作（所谓的态射）：

```scheme
     ;-- 取得当前 id 并加一
     ;-- incr:: NumberedM Int
     ;-- incr = NumberedM $ \n -> (n+1,n)

     (define incr
       (lambda (n)
         (make-numbered-value (+ 1 n) n)))
```

我们还需要一个运行单子的操作，也就是取出单子所代表的延迟计算并执行它。在我们这里，延迟的计算需要一个值，即标记计数器的初始值。

```scheme
     ;-- run_numberedM:: NumberedM a -> Int -> Numbered a
     ;-- run_numberedM (NumberedM m) init_count = m init_count

     (define (runM m init-counter)
       (m init-counter))
```

`runM` 的结果是一个编了号的值，即由计数器的最终值和最终的值组成的点对。

== 例子

现在来看看这个煞费苦心定义出来的单子能为我们做些什么。考虑树：

```scheme
     ;-- data Tree a = Nd a (Forest a) deriving Show
     ;-- type Forest a = [Tree a]
```

用 Scheme 的话来说，节点是 `(value . forest)`，其中 forest 是 `(node ...)`。节点是一张表，表头是节点的值，表尾是它的子节点的表。森林是零个或多个节点组成的表。

我们来定义一个构造节点的函数，构造出的节点标有唯一的整数：

```scheme
     (define (make-node val kids)
       (>>=
        incr
        (lambda (counter)
          (return (cons (make-numbered-value counter val) kids)))))
```

这正是最初的提问者想要的：在构造节点时就给每个节点关联一个唯一的整数。

这段代码一点也不出人意料：我们取得“全局”计数器的值，让计数器加一，再用带标记的值和子节点的表构造一个节点。只不过这里既没有全局计数器，也没有变更。

现在试着构造一棵满二叉树，每个节点的值是该节点的高度：

```scheme
     ;-- make_btree 0 = make_node 0 []
     ;-- make_btree depth = do {
     ;--                        left <- make_btree (depth -1);
     ;--                        right <- make_btree (depth -1);
     ;--                        make_node depth [left, right]
     ;--                        }
```

这个函数接受想要的深度，返回一个单子；这个单子运行时会产生一棵带标记的二叉树。

用 Scheme 写的第一次尝试是：

```scheme
     (define (build-btree-r depth)
       (if (zero? depth) (make-node depth '())
           (>>=
            (build-btree-r (- depth 1))
            (lambda (left-branch)
              (>>=
               (build-btree-r (- depth 1))
               (lambda (right-branch)
                 (make-node depth (list left-branch right-branch))))))))
```

亟需一点语法糖。首先引入 `letM`：

```scheme
     (letM ((name initializer)) expression) ==>
        (>>= initializer (lambda (name) expression))
```

与普通的 `let` 比较一下：

```scheme
     (let ((name initializer)) body) ==>
         (apply (lambda (name) body) (list initializer))
```

不过两者有些区别：一是 `letM` 只接受一个绑定，而普通的 `let` 可以接受多个；`letM` 的体是单个表达式，其求值结果必须是一个单子，而 `let` 的体可以有多个表达式。这些区别有着深刻的原因。如果一个 let 形式有多个绑定，它们的初始化表达式按未规定的顺序求值。单子的世界里没有这种不确定性：我们的单子求值时，要让一个状态#emph[贯穿]所有的计算，所以这些计算必须按精确规定的顺序一个接一个地执行。单子把顺序化（单线程化）引入了函数式的世界。在这个意义上，单子式计算模拟了命令式计算。不过在命令式的世界里，语句按书写的顺序执行，是因为命令式语言的语义就是这样规定的。我们相信系统会遵守语句的顺序，因为变更的执行顺序对于了解系统在任一时刻的全局状态至关重要。相反，单子的世界里并没有真正的全局状态。状态显式地从一个计算传给另一个计算。两个计算之所以按顺序执行，是因为第二个计算需要第一个计算的结果。

```scheme
     (define-macro letM
       (lambda (binding expr)
         (apply
          (lambda (name-val)
            (apply (lambda (name initializer)
                     `(>>= ,initializer (lambda (,name) ,expr)))
                   name-val))
          binding)))
```

我们还可以引入一个更甜的形式 `letM*`：

```scheme
     (letM* (binding binding ...) expr) ==>
     (letM (binding) (letM* (binding ...) expr))
```

它与 `letM` 的关系，恰如 `let*` 与 `let` 的关系。

```scheme
     (define-macro letM*
       (lambda (bindings expr)
         (if (and (pair? bindings) (pair? (cdr bindings)))
             `(letM ,(list (car bindings))
                    (letM* ,(cdr bindings) ,expr))
             `(letM ,bindings ,expr))))
```

有了这些糖，就可以把 build-btree 改写成

```scheme
     (define (build-btree depth)
       (if (zero? depth) (make-node depth '())
           (letM* ((left-branch (build-btree (- depth 1)))
                   (right-branch (build-btree (- depth 1))))
                  (make-node depth (list left-branch right-branch)))))
```

请注意，这段代码根本没有显式提到任何计数器！来看看它怎样运行：

```scheme
     > (pp (runM (build-btree 3) 100))
     (115
      (114 . 3)
      ((106 . 2)
       ((102 . 1) ((100 . 0)) ((101 . 0)))
       ((105 . 1) ((103 . 0)) ((104 . 0))))
      ((113 . 2)
       ((109 . 1) ((107 . 0)) ((108 . 0)))
       ((112 . 1) ((110 . 0)) ((111 . 0)))))
```

树的每个节点确实都标上了唯一的标记。计数器从 100 开始往上数。节点的值（点对的第二个分量）是该节点的高度。标为 114 的节点是根节点，它的值是 3。数 115 是计数器的最终值。

把 build-btree 的代码与构造普通的、不带标记的满二叉树的代码比较一下，很有意思：

```scheme
     (define (build-btree-c depth)
       (if (zero? depth) (cons depth '())
           (let ((left-branch (build-btree-c (- depth 1)))
                 (right-branch (build-btree-c (- depth 1))))
                  (cons depth (list left-branch right-branch)))))

     > (pp (build-btree-c 3))
     (3 (2 (1 (0) (0)) (1 (0) (0))) (2 (1 (0) (0)) (1 (0) (0))))
```

两者相似得惊人。看来我们达到了目的：构造带标记的树，看上去和构造不带标记的树几乎一模一样。标记计数器藏得严严实实，既不碍事，也不扰乱计算的外观和手感。不过 `letM*` 形式提醒我们，计数器确实存在。这个形式突出了两个函数之间的重要区别。函数 `build-btree-c` 以不确定的顺序构造左右两个分支；如果硬件允许，两个分支甚至可以并行构造。顺序无关紧要，不论先后如何，结果都一样。然而 `letM*` 形式让函数 `build-btree` 中的计算变成了严格顺序的：在那里，右分支严格地在左分支之后构造，然后才是它们的父节点。

== 推广到多个单子

由于有类型类，Haskell 的单子比前几节展示的更一般。我们可以在同一个表达式里混用几个单子：

```haskell
     f = do {
             putStrLn "Enter a number: ";
             n <- readLn;
             all_n <- return [1..n];
             evens <- return $
                             all_n >>= (\i -> if (i `rem` 2) == 0 then return i
                                                                  else fail "odd");
             return evens
             }
     main = f
```

这段傻乎乎的代码“打印”出直到用户输入的那个数为止的所有偶数。这个片段里有两个单子：`IO a` 单子和 `[a]` 单子——表也是单子。表达式 `return [1..n]` 返回 `IO [Int]` 类型的对象，而 `return i` 得出单子 `[Int]`。同一个表达式中外层的 `return` 返回 `IO [Int]`。值得注意的是，Haskell 编译器能推断出每个 `return` 函数得出的是哪个单子。编译器的依据是每处所期望的#emph[结果]的类型。要用 Scheme 表达上面的代码，就得显式地指明各个单子的单子操作：

```scheme
     (define f
       (IO::>> (put-line "Enter a number: ")
        (IO::>>= (read-int)
          (lambda (n)
            (IO::>>= (IO::return (iota 1 n))
              (lambda (all-n)
                (IO::>>=
                  (IO::return
                     (List:>>= all-n
                       (lambda (i)
                         (if (even? i) (List::return i) (List::fail "odd")))))
                  (lambda (evens) (IO::return evens)))))))))
```

不过，即便在这种混得不成样子的情形下，我们也注意到，有些子表达式只用 IO 单子，有一个子表达式只用 List 单子。因此可以这样写：

```scheme
     (define f
      (let ((>>= IO::>>=) (return IO::return)) ; 定义“当前”单子
       (beginM
          (put-line "Enter a number: ")
          (letM*
             ((n (read-int))
              (all-n (return (iota 1 n)))
              (evens (return
                     ; 重新定义当前单子
                     (let ((>>= List::>>=) (return List::return)
                           (fail List::fail))
                       (letM ((i all-n))
                         (if (even? i) (return i) (fail "odd"))))))
             )
             (return evens)))))
```

这不如 Haskell 优雅，但还算可读。再加一点语法糖，加上类似 DrScheme 那样的模块系统，我们甚至可以把

```scheme
     (let ((>>= IO::>>=) (return IO::return))
```

换成 `(using IO)`。

== 参考文献及进一步讨论的线索

\[SN-monad\] A serially-numbering monad. \
#link("https://okmij.org/ftp/Computation/monads.html#serially-numbering-monad")（已收入本文集的《Haskell 等语言中的单子》）

\[monads\] Monads in Haskell and other languages \
#link("https://okmij.org/ftp/Computation/monads.html")（已收入本文集的《Haskell 等语言中的单子》）

\[MShell\] UNIX pipes as IO monads. Monadic i/o and UNIX shell programming. \
#link("https://okmij.org/ftp/Computation/monadic-shell.html")（已收入本文集的《UNIX shell 中的单子式输入输出》）

\[MScheme-IO\] Monadic scheme of I/O \
#link("https://okmij.org/ftp/Scheme/misc.html#monadic-io")（已收入本文集的《Scheme 小小奇趣》）

\[MP-Scheme\] Monadic programming in Scheme: an example. \
2001 年 10 月 10 日星期三 20:27:21 -0700 贴在新闻组 comp.lang.scheme 上的一篇文章。

\[MV-Reif\] Multiple values as an effect. Monadic reflection and reification. \
#link("https://okmij.org/ftp/Scheme/misc.html#multiple-value-effect")（已收入本文集的《Scheme 小小奇趣》）
