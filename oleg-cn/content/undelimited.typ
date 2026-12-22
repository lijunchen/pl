#import "../common.typ": *

= 不定界 continuation 是余值而不是函数 <oleg-undelimited>

#note[原文：#link("https://okmij.org/ftp/continuations/undelimited.html")[Undelimited continuations are co-values rather than functions]，作者最后更新于 2014 年 10 月 24 日。]

#note[相关文章：本文集所收的《反对 call/cc 的理由》。]

== 不定界 continuation 不是函数

程序的一部分在求值、产生结果的时候，程序的其余部分正等着消费这个结果。例如，在程序 `print 1 + 2*3` 中，上下文 `print []` 是加法结果的消费者，`print 1 + []` 是乘法结果的消费者。值是表达式的意义，而（不定界）continuation 是上下文的意义。continuation 无处不在而又隐而不显；当程序被转换为 continuation-passing style（CPS），或者被 `call/cc` 这样的控制操作符捕获时，它才显现出来。显式的 continuation 常常表示为函数，可以被应用。但必须记住，不定界 continuation #emph[不是]真正的函数。它#emph[不会返回]，因此无法有意义地组合。

我们要提醒人们注意一种误解：把显式的（或者说一等的）不定界 continuation 当作普通函数。这种混淆流传甚广，例如 Haskell 单子变换器库中 `Cont` 单子的说明和代码就是如此。我们主张一种更好的 `call/cc` 接口，希望能减少人们对这个控制操作符常有的困惑。我们描述真正的不定界 continuation 单子，并指出 Haskell 的 `Cont` 其实是#emph[定界] continuation 的单子。定界 continuation 与不定界 continuation 大不相同。定界 continuation 与函数同构，它确实会返回结果，也可以组合。我们要强调，类型对理解 continuation、避免它带来的意外大有帮助。

把一等不定界 continuation 误当作函数，也许要怪 Scheme 的 `call/cc`：在 `(call/cc (lambda (k) ...))` 中捕获的不定界 continuation `k` 看上去确实像函数，也可以应用于一个值。但它并不是真正的函数。表达式 `(k (k 1))` 虽然形式良好，却毫无意义。组合捕获的不定界 continuation，就跟组合 `abort` 或 `exit` 这样的“函数”一样说不通。SML 中的 `call/cc` 接口要有用得多：

```sml
         type 'a cont
         val callcc: ('a cont -> 'a) -> 'a
         val throw: 'a cont -> 'a -> 'b
```

捕获的 continuation 表示为抽象类型 `'a cont` 的值。既然它不是函数，就需要一个操作符 `throw`，把要消费的值传给 continuation，让它“继续”下去。`throw` 的类型与抛出异常的 `raise` 的类型相似，表明这两个“函数”都不会返回。

无类型的 CPS 变换也可能让不定界 continuation 显得像函数。毕竟，它们确实表示为函数——在元语言中。必须把#emph[用来]编写 CPS 代码的元语言，与#emph[对其]做 CPS 变换的对象语言清楚地区分开。类型能让这一区分一目了然。类型为 `Int` 的对象语言表达式，其 CPS 变换具有元语言类型 `(Int->w)->w`，其中 `w` 是“回答类型”。一个对象语言函数，比如 `Int->Bool`，在 CPS 中表示为类型为 `(Bool->w) -> (Int->w)` 的元语言值。接收 `Int` 值的对象层 continuation 具有元语言类型 `Int->w`。对象语言的 continuation 表示为元语言的函数，但它的类型使它有别于对象语言函数的表示。

区分不定界 continuation 与函数，不仅能减少混淆，还能让我们深入洞察计算的对偶性。continuation 是一个余值（co-value）。项是生产者，其类型为 `t`；而项的上下文——消费者，或者说余项（co-term）——可以赋予类型 `NOT t`，它同构于 `t -> Falsum`。回答类型 `Falsum` 没有构造子：非形式地说，它描述的是一台崩溃了的计算机的结果。不定界 continuation 的类型 `t -> Falsum` 表明：continuation 虽然看上去像函数，却永远不会返回，因为没有办法创建 `Falsum` 值。换句话说，不定界 continuation 的“结果”永远不可能被程序本身使用；它是“身后之事”。因此，类型为 `t -> Falsum` 的值见证了产生类型为 `t` 的值是不可能的。类型 `t -> Falsum` 表示的命题是 `t` 所表示命题的否定。

=== 参考文献

Pierre-Louis Curien and Hugo Herbelin: The duality of computation. ICFP 2000 \
#link("http://pauillac.inria.fr/~herbelin/publis/icfp-CuHer00-duality+errata.pdf")

== 定界与不定界 continuation 的巨大差别

不定界 continuation 是整个上下文的意义，而定界 continuation 是上下文某个前缀的意义，它把一个上下文映射到一个更大的上下文。二者听上去差不多，却有#emph[质]的不同。定界 continuation 既然是上下文之间的映射，就可以是真正的函数，会返回，也可以组合。不定界 continuation 则不是真正的函数。不定界与定界 continuation 在表达力上也不同，而且这一差别已经得到证明。一等#emph[定界] continuation 能表达#emph[任何]可表达的计算效应，包括异常和可变状态。确切地说，凡是能通过变换整个程序（变换为状态传递风格、返回 `Either` 的风格等）来模拟的效应，都可以用一等定界 continuation 来表达，而无须做全局变换，见 Filinski 的《Representing Monads》。相反，一等不定界 continuation #emph[不能]表达异常的抛出与捕获。不仅如此，一等不定界 continuation 即使借助异常，也#emph[不能]表达可变状态。不定界 continuation 表达力的局限已由 Hayo Thielecke 证明，见下面的参考文献及其摘要。

人们有时会听到一种误导性的说法：“可以用 Scheme 的 `call/cc` 和 `letrec` 实现 Scheme 的 `set!`。”这一说法曲解了 Alan Bawden 的观察：按照 Scheme 标准和通常的做法，`letrec` 是用 `set!` 实现的；这个隐藏的 `set!` 可以用 `call/cc` “撬开”。当然，`letrec` 可以不用 `set!` 来实现，例如借助不动点组合子。这样一来，`call/cc` 无法表达可变状态就很清楚了。Friedman 和 Sabry 的《Recursion is a Computational Effect》第 4.4 节有详细的解释。

那么人们也许要问，一等不定界 continuation 到底有什么用？问得好。许多使用 `call/cc` 的应用中也有存放 continuation 的可变单元，这暴露出它们用的正是众所周知的 Filinski 的做法：借助 `call/cc` 和一个可变单元来模拟定界控制。不定界 continuation 本身几乎没有什么实际用处。单用 `call/cc` 的非平凡应用中，最好的一个属于 Nick Benton 的《Undoing Dynamic Typing》那一路。这篇论文在结尾提到，在实践中，“撤销”应当在事务边界之内进行。而这就需要定界 continuation。一等定界 continuation——常常借助 `call/cc` 加 `set!` 来模拟——的表达力严格强于不定界 continuation，在实践中也用得最多；有鉴于此，人们会认为 `call/cc` 早该被某个定界控制操作符取代了。

=== 参考文献

Andrzej Filinski: Representing Monads. POPL 1994. \
#link("http://www.diku.dk/~andrzej/papers/RM-abstract.html")

Hayo Thielecke: Contrasting Exceptions and Continuations. 2001 \
#link("http://www.cs.bham.ac.uk/~hxt/research/exncontjournal.pdf") \
摘要：“异常和一等 continuation 是程序设计语言中最强大的控制形式。二者虽然都是一种非局部跳转，却有着根本的不同。我们证明一个在有异常时成立、而在有 continuation 时不成立的上下文等价，以此把这一差别形式化；反过来，我们也证明一个在有 continuation 时成立、而在有异常时不成立的等价。用同样的技术，我们还表明：异常与 continuation 合在一起不能产生状态，异常与状态合在一起也不能产生 continuation。”

Daniel P. Friedman and Amr Sabry: Recursion is a Computational Effect. \
Tech. Rep. TR546, Computer Science Department, Indiana University, December 2000. \
#link("http://www.cs.indiana.edu/~sabry/papers/recursion-monads-tr.pdf")

Nick Benton: Undoing Dynamic Typing. FLOPS 2008. \
#link("http://research.microsoft.com/~nick/newtrans.pdf")

== 不定界 continuation 的单子

正确地实现#emph[不定界] continuation，难得出人意料。特别地，Haskell 单子变换器库中的 `Cont` 单子就有几处缺陷。我们理想中的不定界 continuation 单子应当：(i) 在其操作的语法和类型中明白地表示出，不定界 continuation 不能当作函数对待；(ii) 静态地阻止构造或执行那些破坏不定界 continuation 抽象、依赖于回答类型的计算。我们最终给出两个同时满足这两项要求的实现；第二个与 `Cont` 几乎相同，关键的区别在于 `runCont` 具有高秩类型。

流行的 Haskell 单子变换器库中的 `Cont` 单子并不满足这些要求。捕获的 continuation 具有单子函数的类型。`Cont` 的文档（直到当前的 2.0.1.0 版）也认可这种看法，它说：“计算由嵌套的 continuation 序列构成，以一个最终的 continuation（通常是 id）结束，它产生最终结果。既然 continuation 是代表计算之未来的函数……”我们已经论证过，不定界 continuation 不是函数，应当忘掉“最终结果”。有类型的语言理应静态地强制这种遗忘。顺便说一句，有了一等不定界 continuation，计算就不能再看作“嵌套的 continuation 序列”了。正如 Peter Landin 所说：“你可以进一次房间，却出来两次。”我们的代码会给出一个简单的例子。

回想一下，单子是把一种不纯的对象语言嵌入纯函数式（元）语言的技术。对于带控制效应的对象语言，众所周知的嵌入技术是 continuation-passing style（CPS）——我们所有的单子实现的都是它。在 CPS 中，对象语言中基本对象类型为 `a` 的表达式，表示为类型为 `(a -> w) -> w` 的 Haskell 值，其中 `w` 是所谓的“回答类型”，稍后讨论。对象语言的 `a->b` 函数表示为 Haskell 的 `a -> ((b->w) -> w)` 函数。对象语言中类型为 `a` 的余值，即消费 `a` 值的 continuation，在 Haskell 中表示为类型为 `a->w` 的值。我们要强调，对象语言 continuation 的表示虽然是 Haskell 函数，但在类型上与任何对象语言函数的表示都不同。构造基本计算、扩展计算、捕获不定界 continuation 以及调用它的 CPS 操作具有如下形式：

```haskell
         return x  = \k -> k x
         m >>= f   = \k -> m (\v -> f v k)
         callCC f  = \k -> f k k
         throw k x = \_ -> k x
```

除了 `newtype` 带来的转换之外，我们所有的单子都共用上面的代码。各个单子的不同之处在于如何对待回答类型 `w`。对象语言的计算无从知道 `w` 是什么；对它而言，`w` 是任意的。由这一事实得到第一个实现，其单子值和 continuation 的类型如下：

```haskell
         newtype CPS1 a = CPS1{unCPS1:: forall w. (a -> w) -> w}
         type K1 a = forall w. a -> w
```

可惜，我们写不出 `callCC`：

```haskell
         callCC1 :: (K1 a -> CPS1 a) -> CPS1 a
         callCC1 f = CPS1 $ \k -> unCPS1 (f k) k
```

类型检查器不停地抱怨：`callCC` 的代码把 `CPS1` 的类型中量化的 `w` 与 `K1` 的类型中量化的 `w` 等同起来了。类型检查器说得有道理。回答类型是崩溃了的计算机所得值的类型；程序无法使用这个值，也不能关心这个类型。表面上看，类型 `CPS1` 和 `K1` 说的正是这一点：回答类型是任意的。但它又不能完全任意：由 `callCC` 捕获的 continuation，与被捕获了 continuation 的那个计算，最终导向同一个崩溃了的计算机的值。`callCC1` 的代码说的是：捕获的 `K1` 的回答类型必须与 `CPS1` 的相同。而 `callCC1` 的签名无法表达这个约束。

引入一个其值无法使用的类型，还有另一种办法：定义一个没有构造子的代数数据类型——空类型（不考虑 bottom）。单子值和 continuation 于是具有如下类型：

```haskell
         data Falsum               -- 没有构造子
         newtype CPS2 a = CPS2{unCPS2:: (a -> Falsum) -> Falsum}
         type K2 a = a -> Falsum
```

回答类型确实相同，都是 `Falsum`。连程序都知道这一点，但它拿不到这个类型的值，因为根本不存在。类型检查器现在接受全部四个操作的定义；我们可以写出任何带不定界控制效应的计算。可惜，这些计算无法执行。要执行一个 `CPS2 a` 计算，需要初始 continuation `a -> Falsum`。而这个类型的值是构造不出来的：`Falsum` 确实没有构造子。初始 continuation（调用它最终会导致计算机崩溃）应当由操作系统或运行时系统提供。GHC 的运行时系统确实提供了它。

作弊总是一条出路。我们可以运行计算，并通过一条旁路取得其结果。既然旁路是一种效应，就需要另一个单子：

```haskell
         newtype CPS3 m a = CPS3{unCPS3:: (a -> m Falsum) -> m Falsum}
         type K3 m a = a -> m Falsum
```

下面的 `run` 操作的代码把 `m` 实例化为 `ST s`，用一个可变单元把计算的结果藏起来。这段代码表现出大量的偏性（partiality），这是固有的，暴露出其中本质上的作弊。也可以不用 `ST s`，而用 Error 单子 `Either a`。

```haskell
         runCPS3 :: (forall m. CPS3 m a) -> a
         runCPS3 m = runST (do
           res <- newSTRef (error "Continuation has escaped!")
           unCPS3 m (\v -> writeSTRef res v >> return undefined)
           readSTRef res)
```

我们强调 `runCPS3` 的高秩类型：引入单子 `m` 只是为了 `runCPS3`。单子计算的其余部分应当远离它。对 `m` 的量化使程序无法以任何方式使用 `m`。

实现 `CPS3` 看上去很像单子变换器库 MTL 中的 `Cont`，旁路单子 `m` 扮演了回答类型 `w` 的角色。这两者都不应被计算查看。我们得到最终的实现：

```haskell
         newtype Cont w a = Cont{unCont:: (a -> w) -> w}
         type K w a = a -> w

         callCC :: (K w a -> Cont w a) -> Cont w a
         callCC f = Cont $ \k -> unCont (f k) k

         throw :: K w a -> a -> Cont w b
         throw k x = Cont $ \ k_ignored -> k x

         runCont :: (forall w. Cont w a) -> a
         runCont m = unCont m id
```

与单子变换器库的第一个不同在于捕获的 continuation 的类型 `K w a`，它不对应任何对象语言函数。因此，调用 continuation 需要一个专门的操作：`throw`。于是，我们的实现在语法和类型上都突出了不定界 continuation 与函数的区别。第二个、也是主要的不同，在于 `runCont` 的高秩类型，它确保计算真的没有查看回答类型。回答类型自始至终是固定的，然而计算无从知道它是什么。因此，`w` 可以随意选择——我们也正是这样做的，在程序构造完成之后。于是，`runCont` 的高秩类型阻止程序在内部用 `runCont` 去运行其计算的某些部分。MTL 的 `runCont` 没有这样的限制，这说明后者是#emph[定界] continuation 的单子。

当前版本为 2011 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/CPSs.hs")[`CPSs.hs`]（7K） \
不定界 continuation 单子的四种实现的完整 Haskell 代码，含若干例子。

== 由迭代得到递归 <oleg-iter-recur>

像 Filinski 那样，我们把循环计算称为#emph[迭代]，把最小不动点组合子等同于#emph[递归]：

```haskell
         loop :: Monad m => (a -> m a) -> (a -> m b)
         loop g  = \x -> g x >>= loop g

         fix :: Monad m => ((a -> m b) -> (a -> m b)) -> (a -> m b)
         fix f = \x -> f (fix f) x
```

我们写的是单子版本的 `loop`，这样才能从中跳出来（例如通过抛出异常）。从类型看，上面的 `fix` 是应用序的不动点组合子（就像严格语言中通常用的那种），要与 Haskell 中截然不同的惰性的 `mfix` 区分开。用 `fix` 写出 `loop` 轻而易举。反过来行吗？

直觉上应当可以：毕竟，任何递归程序，不管多么一般，最终都要在 CPU 上执行，而 CPU 运行的是一个简单的尾递归循环。细节非常微妙，最终的结果也毫不直观、难以理解。让人纳闷它怎么竟然能行得通。Andrzej Filinski 第一个系统地由迭代推导出了递归，见他在 1992 年 Continuation Workshop 上发表的论文。期刊版本把这个例子发展得更深入，使之成为计算对偶性的绝佳例证。我们给出另一种更短的推导——用 Haskell 而不是 ML，借助单子，并展示正向和反向的等式推理。这个例子也展示了上面开发的真正的不定界 continuation 的 Haskell 库。我们通过等式推导出下面这个命题的构造性证明来解决这个问题：

```haskell
         forall f x k. exists h y. fix f x k = loop h y k
```

它说的是，在 continuation 单子中，`fix` 可以用 `loop` 来表达。

我们先考察一下直觉。如果暂且把 `g . f` 理解为单子复合 `\x -> f x >>= g`，那么展开定义后会发现

```haskell
         loop1 g = ... g . g . g . g
         fix1 f  =     f $ f $ f $ f ...
```

这是二者对偶的第一条线索。CPU 的类比给出第二条线索：要在裸机上运行递归程序，就得显式地处理栈，保存和恢复返回地址。保存了返回地址的栈，正是不定界 continuation 的一种实现。

作为热身，我们看看使用 `fix` 和 `loop` 的简单例子。为了展示 `fix`，我们在任意单子中用开放递归定义阶乘：

```haskell
         fact2 :: Monad m => (Int -> m Int) -> (Int -> m Int)
         fact2 self n = if n == 0 then return 1 else liftM (n *) (self (n-1))

         fact2r = fix fact2 5 >>= print
```

我们把结打上（tie the knot），在 `IO` 单子中运行它，打印出结果。

迭代，即 `loop`，很容易用更一般的递归来表达：

```haskell
         loop' g = fix (\s x -> g x >>= s)
```

证明是简单的等式推理：

```haskell
         loop' g
         = fix (\s x -> g x >>= s)       {- loop' 的定义 -}
         = (\s x -> g x >>= s) (fix (\s x -> g x >>= s)) {- fix 的定义 -}
         = (\s x -> g x >>= s) (loop' g) {- loop' 的定义 -}
         = \x -> g x >>= (loop' g)       {- β 归约 -}
         = loop g                        {- loop 的定义 -}
```

现在我们来寻找用 loop 表达 fix 的式子。我们将使用一个不定界 continuation 的单子：

```haskell
         newtype CPS3 m a = CPS3{unCPS3:: (a -> m Falsum) -> m Falsum}
```

为清楚起见，我们省去 `CPS3` 和 `unCPS3` 转换，它们在操作上反正是恒等的。于是单子操作具有如下形式：

```haskell
         return x  = \k -> k x
         m >>= f   = \k -> m (\v -> f v k)
         callCC f  = \k -> f k k
         throw k x = \_ -> k x
```

我们通过等式推导出下面这个命题的构造性证明来解决问题：

```haskell
         forall f x k. exists h y. fix f x k = loop h y k
```

它说的是，在 continuation 单子中，`fix` 可以用 `loop` 来表达。Skolem 化之后得到

```haskell
         fix f x k = loop (h f x k) (y f x k) k
```

我们需要找到这样的函数 `h` 和 `y`，使上面的等式对任意的 `f`、`x` 和 `k` 都成立。

展开 `fix` 和 `loop`，并内联上面 `(>>=)` 的定义，得到进一步的等式

```haskell
         f (fix f) x k = (h f x k) (y f x k) (\v -> loop (h f x k) v k)

         f (\x1 k1 -> loop (h f x1 k1) (y f x1 k1) k1) x k
           = (h f x k) (y f x k) (\v -> loop (h f x k) v k)
```

我们必须让左边的 `(\x1 k1 -> loop ...)` 与右边的 `(\v -> loop (h f x k) v k)` 相匹配。第一个函数接收两份彼此独立的数据，那么第二个函数也应如此。因此 `v` 必须是一个序对 `(x,k)`；调用它的函数 `h` 会做去柯里化。从底层的角度看，也能得到这样的提示：loop 的参数，即被循环函数反复变换的“状态”，必须是一个序对 `(x,k)`。回想一下，`x` 是递归函数的参数，`k` 是它的 continuation，即放着返回地址的栈。合在一起，`(x,k)` 就是栈帧：参数加上返回地址。在循环中运行的处理器确实是一个栈帧变换器。

让 `v` 是一个序对，得到

```haskell
         f (\x1 k1 -> loop (h f x1 k1) (y f x1 k1) k1) x k
           = (h f x k) (y f x k) (\(x1,k1) -> loop (h f x k) (x1,k1) k)
```

要让括号中的两个 loop 表达式相匹配，必须定义

```haskell
         y f x k = (x,k)
         h f x k = h' f
```

也就是说，`h` 不应依赖于参数 `x` 和 `k`；`h'` 有待确定。代入这些定义，得到

```haskell
         f (\x1 k1 -> loop (h' f) (x1,k1) k1) x k
           = (h' f) (x,k) (\ (x1,k1) -> loop (h' f) (x1,k1) k)
```

我们需要一条辅助引理：

```haskell
         loop g x k = loop g x k1
```

对任意的 `g`、`x`、`k`、`k1` 成立。换句话说，`loop` 从不调用它的 continuation，因此给它什么 continuation 都可以：`loop` 一直循环，永不返回。这条引理很容易用余归纳证明。应用这条引理，得到

```haskell
         f (\x1 k1 -> loop (h' f) (x1,k1) k1) x k
           = (h' f) (x,k) (\ (x1,k1) -> loop (h' f) (x1,k1) k1)
```

（把等式两边对调后）它可以读作所求的 `h'` 的定义：

```haskell
         h' f (x,k) k2 = f (\x1 k1 -> k2 (x1,k1)) x k
```

大功告成。我们还想把结果打磨一下：推导过程中我们打破了单子抽象，把 CPS 单子的 bind 和 return 换成了它们的具体表达式。我们希望恢复抽象，重新引入 `(>>=)` 和 `return`。只有它们是不够的，比较一下这些操作中使用 `k` 的模式与 `h'` 中的模式就能看出来。我们的 `h'` 不只是把收到的 continuation 传来传去或立即调用它，还把 continuation 存放在数据结构（序对）中。我们得到的表达式

```haskell
         fix f x k = loop (h' f) (x,k) k
```

可以利用上面 `callCC` 的定义改写为

```haskell
         fix :: ((a -> CPS3 m b) -> (a -> CPS3 m b)) -> (a -> CPS3 m b)
         fix f x = callCC (\k -> loop (h' f) (x,k))
```

`h'` 的定义同样可以分几步变换：

```haskell
         h' f (x,k) k2 = f (\x1 k1 -> k2 (x1,k1)) x k

         h' f (x,k) k2 = f (\x1 -> callCC (\k1 -> throw k2 (x1,k1))) x (\v -> k v)
```

得到最终的结果：

```haskell
         h' :: ((a -> CPS3 m w) -> (b -> CPS3 m w))
               -> ((b, K3 m w) -> CPS3 m (a, K3 m w))
         h' f (x,k) = callCC (\k2 ->
          f (\x1 -> callCC (\k1 -> throw k2 (x1,k1))) x >>= (\v -> throw k v))
```

这个结果是通过等式推理得到的，因而由构造保证正确。它确实一次就成功了。

`h'` 的类型在#emph[经典]逻辑中有意义，它表达的命题是

```haskell
         (f1 -> f2) = (NOT f1 -> NOTNOTNOT f2)
```

这里要记住 `K3 m w` 在逻辑上就是 `NOT w`，把 `CPS3 m` 读作双重否定，并利用

```haskell
         K3 m (b -> CPS3 m w)
         ~  NOT (b -> NOTNOT w)
         = NOT (NOT b OR (NOTNOT w)) = b AND (NOT w)
         ~  (b,K m w)
```

剩下有待证明的是，这样得到的不动点是最小的，或者与之相关的普遍性。详见 Filinski 的论文。

本文的最初版本写于 2003 年初，用的是 Scheme，那时我独立地重新发现了借助迭代实现递归。与 Filinski 不同，我们的推导直接用 `call/cc`，而不是用 `C` 操作符。主要的线索大概来自 CPU 的视角。最初的版本同样依靠等式推理。现在的版本用的是 Haskell，它允许直接在代码本身上进行等式推理。我们不再需要把数学翻译成代码；数学就是代码。单子风格也使推导更短。

当前版本：（最初版本）2003 年 2 月；（单子版本）2011 年 2 月。

=== 参考文献

Andrzej Filinski: Recursion from Iteration \
Lisp and Symbolic Computation, vol. 7, no.1, pp. 11-38 (January 1994) \
#link("http://www.diku.dk/hjemmesider/ansatte/andrzej/papers/RfI.ps.gz")

#link("https://okmij.org/ftp/continuations/IterRec.hs")[`IterRec.hs`]（3K） \
文中提到的所有代码片段的完整 Haskell 代码。其中还有 Filinski 论文中提到的另外几个例子：嵌套的不动点和高阶不动点。

自应用是 `call/cc` 的不动点（见下一节） \
在 Scheme 中，单凭 `call/cc` 就能得到一般递归，无须任何循环。类型再次揭示出：把 `call/cc` 应用于恒等函数，得到的是递归类型。

#link("https://okmij.org/ftp/Computation/fixed-point-combinators.html")[Many faces of the fixed-point combinator]（本文集所收的《不动点组合子的多副面孔》） \
该网页介绍了在 OCaml 和 Haskell 中不借助值递归或迭代来定义不动点组合子的几种方法。

== 自应用是 `call/cc` 的不动点

`call/cc` 与不动点组合子 `Y` 确实是一枚硬币的两面。下面这篇文章把这些论断形式化并加以证明。文中的两个例子表明，一等 continuation 确实可能非常棘手，因此形式化是有帮助的。证明依靠 syntax-rules 宏：一个宏做 continuation-passing style（CPS）变换，另一个简单的宏——它其实是一个 lambda 演算器——把变换的结果正规化。

定理：在按值调用的无类型 lambda 演算中，下列表达式是观察等价的。

- `((call/cc ... (call/cc call/cc)) p)`
- `((call/cc ... (call/cc (call/cc id))) p)`
- `((lambda (x) (x x)) p)`

这里 `p` 是一个值；`(call/cc ...)` 表示零次或多次应用 `call/cc`；`id` 是恒等函数。文章还讨论了定界 continuation 操作符的自应用。

在这篇文章中，continuation、不动点、CPS、高阶语法、syntax-rules 宏和 lambda 演算器全都汇聚到了一起。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/callcc-calc-page.html")[Normal-order direct-style beta-evaluator with syntax-rules, and the repeated applications of call/cc]（已收入本文集的《用 syntax-rules 写的正规序直接风格 β 求值器，以及 call/cc 的反复应用》）

#link("https://okmij.org/ftp/Scheme/callcc-fixpoint.txt")[`callcc-fixpoint.txt`]（16K） \
Self-application as the fixpoint of call/cc \
这篇文章的最初版本，2003 年 9 月 18 日（星期四）23:39:02 -0700 发布在新闻组 `comp.lang.scheme` 上。
