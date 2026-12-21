#import "../common.typ": *

= Haskell 程序设计杂篇 <oleg-haskell-misc>

#note[原文：#link("https://okmij.org/ftp/Haskell/index.html")[Haskell Programming]，作者最后更新于 2018 年 4 月 1 日。]

- #link("https://okmij.org/ftp/Haskell/types.html")[引人入胜的类型]：依赖类型、高秩类型、存在类型等，以及类型层面的逻辑程序设计
- #link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[纯函数式的惰性非确定性程序设计]
- #link("https://okmij.org/ftp/Computation/monads.html")[回溯、continuation、随机、区域等单子]
- #link("https://okmij.org/ftp/Haskell/extensible/")[可扩展效应：单子变换器的替代方案]
- #link("https://okmij.org/ftp/Haskell/Iteratee/")[Iteratee IO]：处理输入时，除了 Handle 和惰性 IO，还有这种实用又安全的选择
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html")[算法与数据结构]和#link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html")[第二部分]
- #link("https://okmij.org/ftp/Computation/lambda-calc.html#lambda-calculator-haskell")[嵌入 Haskell 的实用 lambda 演算器]
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[把类型解释为抽象值]：Hindley–Milner 类型推断教程
- #link("https://okmij.org/ftp/Computation/fixed-point-combinators.html#Poly-variadic")[多变元不动点组合子]
- #link("https://okmij.org/ftp/Computation/free-monad.html")[自由单子与 freer 单子：把单子收回柜子里]
- #link("https://okmij.org/ftp/continuations/zipper.html#traversable")[由任意 Traversable 得到 zipper]
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#perfect-shuffle")[可证明完美的随机洗牌及其纯函数式实现]
- #link("https://okmij.org/ftp/Haskell/#AIS")[位级的、不用单子和 applicative 的 AIS 船舶报告解析]
- #link("https://okmij.org/ftp/Computation/dynamic-binding.html#implicit-parameter-neq-dynvar")[隐式参数不具有动态作用域]
- #link("https://okmij.org/ftp/Haskell/#making-function-strict")[如何不改函数体而使函数严格]
- #link("https://okmij.org/ftp/Haskell/generics.html")[数据泛型与数据可扩展程序设计]
- #link("https://okmij.org/ftp/Haskell/#memo-off")[在（AI）搜索问题中阻止记忆化]
- #link("https://okmij.org/ftp/Haskell/#lazyIO-not-True")[惰性 IO 破坏等式推理]
- #link("https://okmij.org/ftp/Haskell/#unsafeInterleaveST")[用 `unsafeInterleaveST` 打破引用透明性]
- #link("https://okmij.org/ftp/Haskell/#observe-strictness")[观察严格性]
- #link("https://okmij.org/ftp/Haskell/#NewerCGI")[更新的 FastCGI 与节省内存的 IO 接口]
- #link("https://okmij.org/ftp/Haskell/#catch-MonadIO")[在一般的 `MonadIO` 中捕获异常]
- #link("https://okmij.org/ftp/Haskell/#sys_open")[简单可靠的单向与双向管道]
- #link("https://okmij.org/ftp/Haskell/#both-true")[如何不用模式匹配实现 `AND`]
- #link("https://okmij.org/ftp/Haskell/#takusen")[Takusen：围绕左 fold 枚举器构建的数据库访问库]

== 在（AI）搜索问题中阻止记忆化

在惰性求值中，表达式除非其结果被需要，否则不会被求值。表达式一旦被求值，其结果就会被记住，即记忆化，以备再次需要同一表达式的值。这种按需求值和记忆化是透明地、“免费”发生的，省去了我们显式编写这些功能的麻烦。惰性求值的另一大吸引力在于有可能改进算法复杂度：正如 Bird 等人所写，“至少对某些问题而言——惰性求值器严格地比及早求值器更强大。”

然而，隐式的记忆化是一种权衡。我们用存储表达式结果的空间，换取避免重复计算所节省的时间。如果结果占用的内存比表达式的闭包（thunk）所需的内存少得多，这种权衡就特别值得。数值代码往往就是这种情况。非确定性程序设计、概率程序设计以及一般的 AI 搜索问题则是相反的情况。一个非确定性表达式通常表示为一棵惰性的搜索树，即使对于很小的表达式，这棵树也往往极其庞大。这时，重新对表达式求值，比用结果填满所有内存，是更好的权衡。

可惜，GHC 是为相反的权衡而设计的。因此，即使用 Haskell 解决简单的搜索问题也颇具挑战，因为记忆化会碍事。阻止记忆化出奇地困难，因为 GHC 非常善于发现记忆化的机会，甚至在 thunk 内部也是如此。本文用一个典型的非确定性搜索例子来说明惰性求值带来的问题，并描述几种阻止记忆化的技巧。其中有些出人意料。

我们的贯穿示例使用三个无穷整数流 `from 1`，计算并打印无穷的勾股数三元组流 `pyth` 的前 `n` 个元素。和典型的非确定性程序一样，这个例子生成候选解，并拒绝其中的大部分。

```haskell
         from :: MonadPlus m => Int -> m Int
         from i = return i `mplus` from (i+1)

         pyth :: MonadPlus m => m (Int,Int,Int)
         pyth = do
           x <- from 1
           y <- from 1
           z <- from 1
           if x*x + y*y == z*z then return (x,y,z) else mzero
```

三个无穷流的交错排除了 List 单子（深度优先搜索），见下文。我们不用惰性表，而用一棵搜索树来表示非确定性计算的结果：

```haskell
         data Tree1 a = Fail1 | Val1 a | Node1 (Tree1 a) (Tree1 a)
```

我们依靠 Haskell 的非严格性来阻止对树结点求值，直到遍历到它们为止：毕竟，树可能是无穷的——就像我们例子中的情况。`Tree1` 是 Monad 和 MonadPlus 的实例；下面是这些实例中最复杂的部分（其余部分见配套代码）：

```haskell
         Node1 e1 e2 >>= f = Node1 (e1 >>= f) (e2 >>= f)
         mplus = Node1
```

为了“运行”非确定性计算并产生三元组流，我们遍历 `Tree`，从 `Val` 叶子中取出成功产生的结果，作为惰性表返回。不同的树遍历对应于不同的非确定性搜索策略。深度优先遍历（DFS）最高效，检查深度为 `d` 的结点只需要 `O(d)` 的空间。可惜，树中的一条无穷分支会困住 DFS。在我们的 `pyth` 树中，DFS 会困在追逐一条无穷的 `Fail` 链上。相比之下，广度优先遍历（BFS）只要给它时间，就能访问树中的任何结点。BFS 是一种完备的策略：如果存在解（叶子 `Val`），BFS 就会找到它。可惜，BFS 需要大量空间来维护作业队列，即搜索的前沿。在搜索深度 `d` 处，前沿可能占用 `O(2^d)` 的空间。迭代加深是一种混合方法，它像 BFS 一样完备，所需的工作空间却和 DFS 一样少。迭代加深用 DFS 探索树的逐渐变长的“前缀”。每个新的探索阶段都重复之前对较浅前缀的所有探索工作。迭代加深显然是用时间换空间。尽管它极其浪费，这种方法却相当流行，例如在自动定理证明中。它的权衡已被证明是值得的。

下面是计算并打印前 `n` 个勾股数三元组的结果。代码由 GHC 7.0.4 以 `-O2` 优化编译。

#table(
  columns: 5,
  align: (left, right, right, right, right),
  [], [mutator 时间（秒）], [GC 时间（秒）], [使用中的内存（MB）], [平均驻留（KB）],
  [BFS，n=30], [13.0], [5.0], [3], [465],
  [迭代加深，n=30], [0.15], [0.06], [5], [1506],
  [迭代加深，n=100], [4.8], [1.3], [56], [20832],
)

我们预期迭代加深比 BFS 花更多的时间，但内存少得多。我们观察到的恰恰相反。

回想一下，迭代加深不断地重新遍历树。每个探索周期都重做之前所有的探索。看起来，惰性求值帮了忙。当我们第一次到达 `Node e1 e2` 时，我们对结点中未经求值地存放的 `e1` 和 `e2` 求值（否则我们在构造这棵无穷的树时就会发散）。惰性求值用它们的结果替换 `e1` 和 `e2`。当迭代加深在新的周期中遇到同一个结点时，它立即就得到 `e1` 和 `e2` 的结果。这看起来是件好事，直到我们看看空间。随着迭代加深探索 `Tree`，它需要越来越多的内存来存放已探索的前缀，其大小约为 BFS 前沿的两倍。因此，惰性求值挫败了迭代加深的目的，即重新计算被再次访问的树结点以免存储它们。惰性求值做的恰恰是错误的事。

在严格语言中，我们会用 thunk 来表示无穷树。如果树结点存放的是 thunk，惰性求值就会记忆化 thunk——而 thunk 求值得到的是它们自身，而不是树。因此，下面的修改似乎应当能阻止惰性求值干预迭代加深。

```haskell
         data Tree2 a = Fail2 | Val2 a | Node2 (() -> Tree2 a) (() -> Tree2 a)
         Node2 e1 e2 >>= f = Node2 (\() -> e1 () >>= f) (\() -> e2 () >>= f)
         mplus e1 e2 = Node2 (\() -> e1) (\() -> e2)
```

每当我们需要穿过一个 `Node` 时，就得强制 thunk 求值，重新计算分支。至少理论上如此。下面是实践。

#table(
  columns: 5,
  align: (left, right, right, right, right),
  [], [mutator 时间（秒）], [GC 时间（秒）], [使用中的内存（MB）], [平均驻留（KB）],
  [BFS，n=30], [13.0], [5.0], [3], [509],
  [迭代加深，n=30], [0.3], [0.1], [8], [2964],
  [迭代加深，n=100], [10.6], [1.7], [96], [39244],
)

本应帮助迭代加深的修正反而使它更糟了。

这样出人意料的结果真是个谜。看来 GHC 实在太聪明了。显然它注意到，thunk `(\() -> e)` 只能被应用于同一个参数。因此，thunk 第一次通过应用于 `()` 而被强制求值时，结果就可以正当地被记忆化：下一次 thunk 还是会被应用于同一个 `()`，因此无论如何都会给出同样的结果。

新的修正是故意迷惑 GHC。我们用辅助函数 `app` 和 `app1` 来混淆构造树的操作 `(>>=)` 和 `mplus`。

```haskell
         Node3 e1 e2 >>= f = Node3 (app1 e1 f) (app1 e2 f)
         mplus e1 e2 = Node3 (app e1) (app e2)

         {-# NOINLINE app #-}
         app e () = e

         {-# NOINLINE app1 #-}
         app1 e f () = e () >>= f
```

这就奏效了。结果如下。

#table(
  columns: 5,
  align: (left, right, right, right, right),
  [], [mutator 时间（秒）], [GC 时间（秒）], [使用中的内存（MB）], [平均驻留（KB）],
  [BFS，n=30], [13.2], [4.7], [3], [413],
  [迭代加深，n=30], [0.4], [0.03], [2], [78],
  [迭代加深，n=100], [13.4], [0.9], [2], [413],
)

终于，我们看到了与预期相符的结果。迭代加深现在计算前 100 个勾股数三元组只需要 2MB（第一次尝试时是 56MB）。我们现在可以尝试更大的搜索了。

我们看到，惰性求值是一种权衡，在某些情况下可能有害，特别是在大型数据结构上的搜索问题中，这时重新计算结果往往比存储它更有利。阻止惰性求值是可能的，但出奇地棘手。

=== 版本

当前版本为 2012 年 5 月。

=== 参考文献

Richard S. Bird, Geraint Jones and Oege de Moor: More Haste, Less Speed: Lazy versus Eager Evaluation \
J. Functional Programming, 1997, v7(5), pp. 541--547

#link("https://okmij.org/ftp/Haskell/STrees.hs")[`STrees.hs`]（11K） \
我们的例子和基准测试的完整代码。

#link("https://okmij.org/ftp/continuations/index.html")[Delimited control and breadth-first, depth-first, and iterative deepening search] \
关于 BFS 和迭代加深的更多细节

== 用 `unsafeInterleaveST` 打破引用透明性

在不安全的函数中，`unsafeInterleaveST`（以及它的近亲，或者说特化版本，`unsafeInterleaveIO`）常被看作“基本无害”。函数 `unsafeInterleaveIO` 是惰性 IO 的基础，而惰性 IO 是一个（不幸地）被广泛使用的特性。交错函数几乎没有背上任何恶名。恰恰相反：Hackage 上有专门的 `monad-interleave` 包，鼓励使用它们。

不幸的是，引入 `interleaveST` 的人们的告诫没有得到重视。在 1995 年的论文“State in Haskell”中，Launchbury 和 Peyton Jones 写道：“现在应该清楚了，`interleaveST` 有非常不好的性质。它复制和丢弃状态，这会引起一类非常微妙的程序错误。到目前为止，我们还没能开发出推理其正确性的好技术”［第 10.5 节］。他们的担忧是有道理的：`unsafeInterleaveST` #emph[确实]不安全。它让我们能写出带有可观察的可变状态副作用的 `Bool` 表达式，从而证明 `True` 等于 `False`。换句话说，引用透明性，即等量替换，即使对 `Bool` 表达式也可能失效。

我们的例子是关于布尔相等的，其定义为

```haskell
         (==) :: Bool -> Bool -> Bool
         True  == True  = True
         False == False = True
         _     == _     = False
```

GHC 标准 Prelude 中派生出的定义与此相同。显然，它是对称的，相等就应该如此：`x == y` 与 `y == x` 相同——即使 `x::Bool` 或 `y::Bool`（或两者）未定义也是如此。

然而，存在一个能区分 `x == y` 和 `y == x` 的上下文。也就是说，存在

```haskell
         bad_ctx :: ((Bool,Bool) -> Bool) -> Bool
```

使得

```haskell
         *R> bad_ctx $ \(x,y) -> x == y
         True
         *R> bad_ctx $ \(x,y) -> y == x
         False
```

下面是完整的代码：

```haskell
         module R where

         import Control.Monad.ST.Lazy (runST)
         import Control.Monad.ST.Lazy.Unsafe (unsafeInterleaveST)
         import Data.STRef.Lazy

         bad_ctx :: ((Bool,Bool) -> Bool) -> Bool
         bad_ctx body = body $ runST (do
            r <- newSTRef False
            x <- unsafeInterleaveST (writeSTRef r True >> return True)
            y <- readSTRef r
            return (x,y))

         t1 = bad_ctx $ \(x,y) -> x == y
         t2 = bad_ctx $ \(x,y) -> y == x
```

为了看清这有多糟，回想 Launchbury 和 Peyton Jones 论文中关于 `ST` 的论断，以下摘自其第 1 节：

- “完全的引用透明性得以保持……此外，我们还保证状态以单线程的方式使用。因此，最终状态可以通过原地修改输入状态来构造。这种高效的实现尊重状态变换函数的纯函数式语义，因此所有推理函数式程序的常用技术都继续有效。类似地，有状态的程序可以接受编译器施加的全部程序变换，没有特殊情形，也没有附加条件。”
- “可以把有状态的计算封装起来，使它们在程序的其余部分看来是纯的（无状态的）函数，类型系统保证它们与其他计算（无论是否有状态）没有任何交互（当然，通过参数和结果的值除外）。”
- “有状态的计算甚至可以惰性地执行而不失安全性。”

函数 `unsafeInterleaveST` 打破了其中的每一条论断。它是不安全的。（作者把安全性定义为 Church–Rosser 性质：只要尊重数据依赖，无论求值顺序如何，程序都给出相同的结果；见第 10 节开头。）Launchbury 和 Peyton Jones 对此非常清楚。事后看来，`bad_ctx` 的例子与他们论文第 10.2 节中的唯一值供应树的例子有着相同的坏核心。作者们指出了那段代码中的一个微妙之处，承认他们自己也掉进了这个陷阱。`unsafeInterleaveST` 不安全、危险，而又显然有用，这一事实使作者们在第 10.5 节悲观地总结道：“我们担心，也许不存在绝对安全的系统——即保证 Church–Rosser 性质的系统——同时又有足够的表达能力来描述（至少是）系统程序员想写的程序，比如上面那些。不过，我们确实认为 `interleaveST` 主要对系统程序员有用。”

函数 `unsafeInterleaveST` 应当背负与 `unsafePerformIO` 同样的恶名。毕竟，两者都把有副作用的计算伪装成纯的。两者都破坏了等式推理，那是 Haskell 最大的财富。

=== 版本

当前版本为 2013 年 4 月。

=== 参考文献

John Launchbury and Simon L. Peyton Jones: State in Haskell \
Lisp and Symbolic Computation, 1995, v8 N4, pp. 293-341. \
这篇论文引入了 `ST` 单子，也引入了惰性 IO。

== 观察严格性

严格性测试接受一个函数，如果该函数是严格的就返回 `True`，否则返回 `False`。本文给出这个测试的几种实现。在简要回顾严格性之后，我们解释为什么严格性测试在 Haskell 中不可能实现。尽管如此，还是存在几种实现——这应当提醒我们，GHC 和 Haskell 的哪些特性值得警惕。

在非严格语言中，函数接收的参数一般是一个未经求值的计算，而不是一个值。如果一个函数不执行参数计算——不真正需要参数的值——就能产生结果值，就称这个函数是非严格的。否则它就是严格的。例如，函数 `const 1 :: Int -> Int` 是非严格的（因为它不看参数就返回 `1`），而 `succ :: Int -> Int` 是严格的，因为它需要那个值来加一。函数 `id :: Int -> Int` 也是严格的：得到结果的#emph[值]（弱头正规形）需要参数的值。一个著名的非严格函数是 `cons`，即 `(:)`。至于原因，见催生了惰性求值的那篇著名论文，它论述了为什么 `cons` 不应对其参数求值。

要判断一个函数是否严格，我们应当能观察到它对参数的求值。函数是不透明的，我们无法看到它们的内部。因此，判断参数是否已被求值的唯一途径，是观察求值的副作用。然而，参数的类型可能排除了副作用。例如，`Int->Int` 函数的参数具有纯类型 `Int`。在纯语言中，该类型的计算不可能有可观察的副作用。换一种说法：如果 `x::Int` 是一个其求值可被观察的计算，而 `v` 是 `x` 的值，那么 `v` 和 `x` 就不能相互替换，因为如果 `f` 是严格的，`f x` 和 `f v` 就会有可观察的差别。因此，严格性测试应当是不可能的。如果可能，它就会破坏引用透明性。

Haskell 中有一个逃生口：不终止不被视为副作用。因此，类型为 `Int` 的计算可以不求值出任何东西而永远循环下去。Haskell 对这种循环的计算有一个方便的术语：`undefined`。于是我们得到了非严格函数的常规定义：如果 `f undefined` 返回一个值，函数 `f` 就是非严格的。

这个逃生口与严格性不可观察并不矛盾：如果 `f undefined` 要花很长时间才能算出一个值，我们无法确定它真的在循环（而且循环的原因真的是试图对循环的参数求值）。也许 `f` 只是要花很长时间才能结束。简言之，我们无法真正观察到发散——否则我们就解决了停机问题。

然而在实践中，至少有两种方式可以写出严格性测试，因为 GHC 让我们能创建纯类型的、带有可观察副作用的计算，而且 IO 上下文不是引用透明的。惰性 IO 使得在 Haskell98 中就能做这个测试。如果 `str::String` 是 `getContents` 的结果，那么计算 `length str` 就是有副作用的。对 `length str` 求值的副作用是读取文件并关闭句柄。句柄的状态是可以检测的。GHC 带来了不精确异常，从而允许“多个底”。下面是一个用不精确异常实现的简单严格性测试。

```haskell
         import Control.Exception

         handler :: SomeException -> IO Bool
         handler _ = return True

         is_strict :: (Int -> Int) -> IO Bool
         is_strict f = handle handler $
           if f (error "Bang!") > 0 then return False else return False

         main_s = is_strict succ
         -- True

         main_ns = is_strict (const 1)
         -- False
```

最后，即使是像 `unsafeInterleaveST` 这样“轻度不安全”的函数（更不用说真正不安全的函数）也会在任何上下文中破坏引用透明性。下面是基于 `unsafeInterleaveST` 的严格性测试。

```haskell
         import Control.Monad.ST.Lazy
         import Data.STRef.Lazy

         is_strict :: (Int -> Int) -> Bool
         is_strict f = f (snd t4) `seq` fst t4
          where
          t4 = runST (do
           r <- newSTRef False
           y <- unsafeInterleaveST (writeSTRef r True >> return 0)
           x <- readSTRef r
           return (x,y))

         tr1 = is_strict id            -- True
         tr2 = is_strict (const 1)     -- False
```

所演示的严格性测试实现也许在实践中有用，但在理论上令人担忧。

=== 版本

当前版本为 2011 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/StrictnessTestLIO.hs")[`StrictnessTestLIO.hs`]（3K） \
Haskell98 中基于惰性 IO 的严格性测试 \
代码发表在 Haskell-Cafe 邮件列表上的讨论 Strictness is observable 中，2011 年 4 月 1 日星期五 02:23:24 -0700 (PDT)

Daniel P. Friedman and David S. Wise: CONS should not Evaluate its Arguments \
ICALP 1976 and also Indiana University Technical Report TR44. January 1976. \
#link("http://www.cs.indiana.edu/cgi-bin/techreports/TRNNN.cgi?trnum=TR44")

== 惰性 IO 破坏等式推理

惰性 IO 创造了一种诱人的幻象：文件就是普通的 Haskell 字符串，让纯 Haskell 代码能像文件已经载入内存那样处理它。而且，就像普通字符串是惰性构建的一样，文件也可以按需读取。这种幻象有其阴暗面：死锁的真实危险；耗尽文件描述符和类似的稀缺资源；不可预测的、反复无常的、有时过度得令人无法忍受的内存使用。惰性 IO 还有一个根本问题：它破坏了 Haskell 最吸引人的特性，即等式推理。Launchbury 和 Peyton Jones 引入 `ST` 单子、`interleaveST` 和惰性 IO 的论文中已经暗示了这个问题。我们证明，问题正如他们所担心的那样糟。

众所周知 `UnsafePerformIO` 是不安全的，会破坏等式推理；作为惰性 IO 基础的 `unsafeInterleaveIO` 却得到了豁免，因为用它进行的任何计算都必须嵌入 IO 上下文中才能被求值——而对 IO 我们什么都可以预料。但 `unsafeInterleaveIO` 的代码与 `unsafeInterleaveST` 本质上相同：比较一下 `GHC/ST.lhs` 中的 `unsafeInterleaveST` 和 `GHC/IO.hs` 中的 `unsafeDupableInterleaveIO`，同时记住 `IO` 和 `ST` 有相同的表示，正如 `GHC/IO.hs` 中所描述的那样。而 `unsafeInterleaveST` 是真正不安全的——不只是轻度地、有些地或者模糊地不安全。它在纯上下文中破坏等式推理。

惰性 IO 同样有问题：一方面，一个简单的等式证明表明，对所有布尔值 `x` 和 `y`，`x < y` 与 `not (y <= x)` 相同。另一方面，我们展示一个能区分这两个表达式的上下文：把它们插入这个上下文，得到的两个程序打印不同的结果。因此等式推理是不可靠的。

等式推理被视为纯函数式语言最大的优势：我们可以用初等的中学代数推导程序或证明其正确性。等式推理基于“等量替换”的原则。如果表达式 `e1` 等于 `e2`（我们写作 `e1 === e2`），而 `e1` 作为一个更大的表达式 `e` 的一部分出现（写作 `e[e1]`），那么我们可以把那个 `e1` 替换为 `e2`，得到相等的表达式：`e[e1] === e[e2]`。人们熟悉的相等的对称性和传递性，很容易从替换原则推出。下面再举几个替换的例子：由 `2+2 === 4` 可以推出 `(2+2) * 5 === 4 * 5`、`(\x -> (2 + 2) + x) === (\x -> 4 + x)` 以及 `print (2+2) === print 4`。因此我们可以在函数内部、在动作内部作替换。被替换的表达式可以大到整个程序。因此，我们可以对程序行为作等式推理——这正是等式推理在计算机科学中存在的理由。Haskell 中整个程序的类型是 `IO ()`，它的行为是执行一个可观察的动作，例如打印某些东西。如果等式推理是可靠的，那么被证明相等的程序必须表现相同：打印相同的结果。

作为等式推理的一个例子，我们用初等代数证明，对所有布尔值 `x` 和 `y`，`x < y === not (y <= x)`：

```haskell
         x < y
          === {- Bool 上的全序 -}
         not (x >= y)
          === {- x >= y === y <= x -}
         not (y <= x)
```

我们也可以分情形来证明：只有 4 种情形需要检查。

`x < y` 等于 `not (y <= x)` 这一事实，使我们能在前一个表达式可能出现的任何程序中把它替换为后一个。结果应当是一个相等的程序。可惜，所附的代码展示了一个程序，在其中这样的替换会改变打印的结果。程序

```haskell
         main = counterex_ctx $ \(x,y) -> x < y
```

打印 `True`，而

```haskell
         main = counterex_ctx $ \(x,y) -> not (y <= x)
```

打印 `False`。

有问题的 `counterex_ctx` 使用了惰性 IO，回想一下，惰性 IO 创造了一种文件数据就是 `String` 的幻象。然而，对这样一个字符串作模式匹配可能会引起 IO，以读取文件的一块。IO 有#emph[副]作用，影响上下文中其他的、旁边的表达式。因此，不能随意替换有副作用的表达式。尽管读文件可能看起来是一种良性的效应，它仍然有副作用：文件描述符和缓冲区的分配、加锁、推进文件位置，或者从管道中消费数据。这些都是可观察的。我们的表达式 `x < y` 看起来是纯的，具有#emph[纯]类型 `Bool`，因此替换它似乎是正当的。有了惰性 IO，即使是纯表达式也可能有可观察的副作用。等式推理变得不可靠了。

有人反驳说，IO 本质上就是非确定性的。如果存在竞争条件，一个上次打印 `True` 的程序下次运行时打印 `False`，就不应感到惊讶。因此，IO 的非确定性可以解释为什么 `unsafeInterleaveIO` “没问题”，而 `unsafeInterleaveST` 才是真正不安全的：`ST` 应当是确定性的。

然而回想一下，按照设计，`IO` 只是 `ST` 的一个实例。Launchbury 和 Peyton Jones 在引入 `ST` 和惰性 IO 的论文“State in Haskell”（1995）中，把下面这一点列为贡献之一：“输入/输出作为有状态计算的一种特殊形式各得其所。确实，执行 I/O 的计算的类型是（更多态的）有状态计算类型的一个实例。伴随 I/O 而来的，还有调用以其他语言编写的命令式过程的能力。”

为了展开这一联系，下面是前面 `ST` 演示的 `IO` 版本，它表明布尔值上的相等令人担忧地不是对称的。

```haskell
         import Data.IORef
         import System.IO.Unsafe

         bad_ctx :: ((Bool,Bool) -> Bool) -> IO Bool
         bad_ctx body = do
           r <- newIORef False
           x <- unsafeInterleaveIO (writeIORef r True >> return True)
           y <- unsafeInterleaveIO (readIORef r)
           return $ body (x,y)

         t1 = bad_ctx $ \(x,y) -> x == y
         -- True

         t2 = bad_ctx $ \(x,y) -> y == x
         -- False
```

这段代码没有“真正的”IO，没有与外部非确定性世界的交互。而且，代码中所有的 `IO` 操作都是对应 `ST` 操作的类型特化版本，代码本质上相同。例如，类型 `IORef` 在 `GHC/IORef.hs` 中定义为

```haskell
         newtype IORef a = IORef (STRef RealWorld a)
```

很难相信，本应是确定性的 `ST` 代码，在完全多态的状态类型被实例化为 `RealWorld` 时就变成了非确定性的（回想一下，类型在运行时是被擦除的）。

我们看到，令人不安的是，把一个纯 `Bool` 表达式替换为另一个与之相等的表达式，会改变程序打印的结果。既然现在已经有许多替代惰性 IO 的增量文件处理方法，是时候把惰性 IO 逐出 Haskell 了。

=== 版本

当前版本为 2013 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/LazyIONotTrue.hs")[`LazyIONotTrue.hs`]（4K） \
例子的完整代码

前面“用 `unsafeInterleaveST` 打破引用透明性”一节 \
`unsafeInterleaveST` 是作为惰性 IO 基础的 `unsafeInterleaveIO` 的一般版本。

John O'Donnell, Cordelia Hall, Rex Page: Discrete Mathematics Using a Computer \
Springer, 2006 (Second Edition) Chaper 2. Equational Reasoning

#link("https://okmij.org/ftp/Haskell/Iteratee/describe.pdf")[`describe.pdf`]（334K） \
在 FLOPS 2012 上报告的论文的完整版。较短的版本发表于 FLOPS Proceedings, Springer's LNCS 7294, pp. 166-181。\
论文第 2 节举例说明了惰性 IO 的许多实际问题。

David Sabel and Manfred Schmidt-Schauss: Conservative Concurrency in Haskell \
Logic in Computer Science (LICS), 2012 \
#link("http://www.ki.informatik.uni-frankfurt.de/papers/sabel/chf-conservative-lics.pdf") \
#link("http://www.ki.informatik.uni-frankfurt.de/persons/sabel/chf-conservative.pdf") \
他们的结论是：对纯的、确定性的核心 Haskell（没有 future 或 IO）有效的程序变换，在加入并发（线程）、`MVar` 和 future 之后仍然有效。然而，加入 `unsafeInterleaveIO` 甚至惰性 future 会破坏这种保守性，因为求值顺序变得可以观察了。

== 位级的、不用单子和 applicative 的 AIS 船舶报告解析

通用船载自动识别系统（AIS）是一种通信系统，“其开发目的是在船舶之间以及船岸之间提供自动报告，通过自主地、连续地交换身份、位置、时间、航向和航速等信息，为航行安全作出贡献并便利交通管理”。A 类船舶的 AIS 设备（大多数商船必须配备）每 2–10 秒（锚泊或系泊时每 3 分钟或更短）自主报告一次位置（消息 1/2/3），每 6 分钟报告一次船舶的静态信息和航次相关信息（消息 5）。源源不断传来的 AIS 数据相当多。

这个旧项目的目标是把收到的 AIS 数据存入数据库，以便应远程客户的请求提供服务。我们还开发了一个 Google Earth 应用来实时显示船舶的位置和航迹。点击船舶的图标就会显示它的目的地、全名、尺寸等。

处理 AIS 消息的第一步是解析它们。这不是件容易的事。AIS 格式是很久以前为当时的通信设备（今天仍在使用）设计的。由于 AIS 消息通常在甚高频海上频段上用时分多址传输，它们必须很紧凑。因此 AIS 的编码是在#emph[位]的层面上，而不是字节。例如，下面两条记录（分开传输，一条接着一条）编码了一条 AIS 消息 5（A 类船舶数据报告）：

```
         !AIVDM,2,1,8,A,577n`T02<teAI88;J20`Tr0d4pN2222222222216@0vB?7?aN?43lU30,0*55,r000006098,1167638398
         !AIVDM,2,2,8,A,CQ8888888888880,2*3E,r000006098,1167638398
```

你能看出什么名堂吗？你大概连船名都看不出来。船名的 6 位 ASCII 字符紧密地打包在消息体中，消息体再经过 ASCII 编码（用一种 AIS 特有的、类似 BASE64 的编码）。下面是解析器返回的该消息的全部数据：

```haskell
         [Destination "PORTLAND",
          Draught 6.0,
          ETAMin 30, ETAHour 9, ETADay 31, ETAMonth 12,
          ShipDimD 15, ShipDimC 18, ShipDimB 62, ShipDimA 128,
          CatShipCargo "CARGO",
          ShipName "JIN KANG", Callsign "VRBB6",
          IMOnumber 9237204, MMSI 477997200, TStampRec 1167638398,
          MsgId 5]
```

为了让人进一步体会这种编码，经度表示为一个有符号的 28 位（！）数，单位为 1/10000 分。纬度编码为一个有符号的 27 位数，单位也是 1/10000 分。

下面的解析器解析 AIS 消息 1 到 5：位置报告以及船舶数据/航次报告。位流解析引擎是通用的，可以很容易地扩展到其他消息。解析器产生一个 CSV 文件，可以直接上传到数据库。

这个解析器是作为“纯”解析的一个实验而写的，不用 applicative 或单子。因此我们可以充分利用（扩展的）模式守卫、子句式定义以及 Haskell 的其他精妙之处。相比之下，单子子语言表达力较弱，也很丑陋。纯解析的问题在于错误报告。错误是预料之中的（而且实际上相当频繁）：毕竟 AIS 消息是通过无线电传输的。为了指示解析错误并中止对当前消息的处理，我们依靠 Haskell 的 `error`，它可以在纯代码中使用。这样的错误虽然优雅，却无法在纯代码中处理。更有意思的是，这样的错误甚至不保证会被抛出！如果在解析一个结果表明对最终结果并不需要的数据时遇到错误，实际上就不会抛出任何错误。因此传需真的很成问题：我们的解析器并不是返回有效的解析数据或一个错误指示，而只是返回数据——它可能是无效的。也就是说，在试图使用这些数据时，可能会碰上解析错误。

幸运的是，这种很晚才报告错误的情况对我们的解析器不是问题。回想一下，它把一行或几行输入转换为一行输出（要载入数据库的 CSV 文件）。在写输出行的时候，求值被强制进行，处理输入消息时遇到的任何问题都会显现出来。为了保证这种“定界的惰性”，我们只需在写一行之前记下输出流中的位置，这样如果写输出行以错误告终，我们就可以回到那里（见代码中的函数 `write_parsed`）。对于这个特定的应用，结果表明大部分代码都可以写在单子之外。

解析器代码还为解析结果设计了一种穷人的可扩展记录：一个字段表。这让我们能轻松地省略一个字段。

这个解析器是在 2007 年 7 月开发的，当时我也评估了它的性能。编译后的 Haskell 程序（在当时一台典型的 2GHz 台式计算机上）解析 100,000 条消息（约为每日数据量的 1/17）并创建输出 CSV 文件用了 59 秒。如果输入已经在文件系统缓存中，解析时间降到 45 秒。输出的 CSV 文件有 78,934 行。未解析的 21% 主要是链路管理消息和专有报告。

=== 版本

当前版本为 2007 年 7 月。

=== 参考文献

An Overview of AIS \
Edition 2.0, June 2016. International Association of Marine Aids to Navigation and Lighthouse Authorities \
#link("https://www.navcen.uscg.gov/pdf/IALA_Guideline_1082_An_Overview_of_AIS.pdf")

#link("https://okmij.org/ftp/Haskell/AISDecoder.hs")[`AISDecoder.hs`]（34K） \
完整的代码，包括许多测试

#link("https://okmij.org/ftp/Haskell/AIS-20070101-small.log")[`AIS-20070101-small.log`]（2K） \
#link("https://okmij.org/ftp/Haskell/AIS-20070101-small.out")[`AIS-20070101-small.out`]（3K） \
#link("https://okmij.org/ftp/Haskell/AIS-20070101-small.csv")[`AIS-20070101-small.csv`]（2K） \
AIS 消息的样本以及相应的解析数据

== 在一般的 `MonadIO` 中捕获异常

［更新］对于下面描述的这个老问题，可扩展效应给出了一个令人满意得多的解决方案。

在 `IO` 本身以外的 `MonadIO` 中通过 `catch`、`bracket`、`catchDyn` 等处理异常，一直是一个相当频繁被要求的特性。这类请求往往反复出现，大概是因为这些函数无法为一般的 `MonadIO` 定义。然而，我们#emph[能够]为 `MonadIO` 的一个庞大而有趣的子集定义泛型的异常处理，这个子集包括用 `ReaderT`、`WriterT`、`ErrorT`、`StateT` 对 IO 的各种（重复的）变换，以及 newtype 包装。

泛型的 `catch` 自 2006 年以来已成功用于数据库库 Takusen，其中许多操作工作在单子 `ReaderT Session IO` 中；数据库会话数据总是作为环境可用。许多其他外部库都围绕会话、连接、库环境来组织，这些都可以封装在一个单子中。尽管如此，我们应当能够处理在这类计算中出现的 IO 错误和用户异常。

早在 2006 年，Jesse Tov 就在一般的单子中实现异常处理方面做了一项令人钦佩的、彻底的工作。他的代码定义了两个类：`EMonad` 和 `EMonadIO`——它们包含了大多数有意思的单子。后者是前者的子类，允许通过 `liftIO` 进行任意的 IO。无论哪种情况，我们都使用 `gthrow`、`gbracket`、`gcatch`、`ghandle`、`gfinally` 等——甚至不用去想我们处在哪个单子中，以及错误处理实际上是如何实现的，是通过 `ErrorT` 还是通过 IO 异常。它普遍适用于大多数有意思的单子。自 2006 年以来在大型生产代码中使用 `EMonadIO` 的经验非常积极。

=== 版本

当前版本为 1.1，2006 年 2 月；1.2，2015 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/index.html#introduction")[Catching dynamic and asynchronous exceptions in the presence of other effects]（见本文集所收的《可扩展效应：单子变换器的替代方案》） \
Haskell Symposium 2015 关于可扩展效应的论文第 6 节描述了一个新的、令人满意得多的解决方案。

#link("https://okmij.org/ftp/Haskell/CaughtMonadIO.lhs")[`CaughtMonadIO.lhs`]（6K） \
［已过时］完整的文学式 Haskell 代码 \
代码包含两个测试，演示在通过多次应用 `ReaderT`、`WriterT` 和 `ErrorT` 从 `IO` 得到的单子中抛出和捕获（动态）异常。\
代码最初以 generic catch in a MonadIO 为题发表在 Haskell 邮件列表上，2006 年 2 月 7 日星期二 22:48:24 EST

Takusen 的 `MonadIO`，带有 `gtry`、`gtryJust`、`gbracket`、`gfinally`。代码同时支持新式和旧式异常。与 Alistair Bayley 合作完成。\
#link("http://code.haskell.org/takusen/Control/Exception/MonadIO.hs")

讨论：

- generic catch in a MonadIO。2006 年 2 月，Haskell 邮件列表。
- Control.Exceptions and MonadIO。2006 年 4 月，Haskell-Cafe。
- Strictness, order of IO operations: NewCGI & HDBC。2006 年 10 月，Haskell-Cafe。
- Exception handling when using STUArray。2008 年 3 月，Haskell-Cafe。

作为上述 Haskell-Cafe 讨论的结果而提出的 Haskell' 工单： \
#link("http://hackage.haskell.org/trac/haskell-prime/ticket/110")

== 如何不改函数体而使函数严格

这是一个简单的技巧，使函数在部分或全部参数上严格，而不影响函数体。

```haskell
         iterate2 f x n | seq f $ seq x $ seq n $ False = undefined
         iterate2 f x n = --- 和以前一样
```

也就是说，我们给函数的定义加上简单的一行，完全不改动函数本来的函数体。我们在前面加一个额外的子句，其守卫总是得出 `False`。然而在失败之前，守卫会强制对函数的选定参数求值。如果需要，可以把 `seq` 换成 `deepSeq`。

使函数的（部分）参数严格，可以使函数以常数空间运行，从而使迭代（上例中是 Runge–Kutta 迭代）能够进行下去而不耗尽（栈）空间。函数 `iterate2`（以及类似的函数 `rk4Next`）被应用于像 `n-1` 和 `y + a1/6` 这样的参数——这是一个危险信号。这些正是导致内存耗尽的那类表达式。也许这是因为 `n-1` 的未求值 thunk 比求值后的 thunk 大得多。看来算术表达式是某种机会主义求值的最佳候选……

=== 版本

当前版本为 1.1，2004 年 10 月。

=== 参考文献

Re: How do I get a long iteration to run in constant space \
#link("http://www.haskell.org/pipermail/haskell-cafe/2004-October/006983.html") \
Haskell-Cafe 邮件列表上的讨论，消息最初发表于 2004 年 10 月 5 日星期二 00:44:40 -0700 (PDT)

#link("https://okmij.org/ftp/Haskell/types.html#partial-sigs")[Partial signatures]（见本文集所收的《Haskell 程序设计：引人入胜的类型》） \
添加一个守卫总是失败的子句这一技巧的另一个应用

== 简单可靠的单向与双向管道

`MySysOpen` 模块提供了一种可靠的、经过检验的方式，通过单向或双向通道与另一个本地或远程进程交互。它支持管道以及 Unix 和 TCP 套接字。`MySysOpen` 是 GHC 运行时系统的多线程 IO 处理的一种简单而显式的替代。这个模块是 `sys_open` 的 Haskell 绑定，`sys_open` 是扩展的、用户层面的文件打开接口。

`MySysOpen.hs` 的后半部分包含几个双向通道交互测试。其中一个检查反复发送和接收数据；接收的数据量有意设得很大，约 510K。另外两个测试与并非专门为交互使用而写的程序交互，比如 `sort`。后者在读完所有输入之前无法产生任何输出，而且除了 EOF 条件之外不接受任何别的输入终止符。一个测试用 `shutdown` 来设置 `EOF`。另一个测试为一个自定义的 `EOF` 指示符编写了处理程序，这个指示符就写在通信管道的文件名里。最后一个例子测试对通信通道在写入中途被强行关闭的处理。

=== 版本

当前版本为 2013 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/MySysOpen.hs")[`MySysOpen.hs`]（9K） \
sys_open 接口的代码和测试

#link("https://okmij.org/ftp/packages/sys_open.c")[`sys_open.c`]（21K） \
sys_open 的完整的、注释详尽的代码

#link("https://okmij.org/ftp/syscall-interpose.html#Application")[Applications of sys_open]

== 更新的 FastCGI 与节省内存的 IO 接口

我们给出一个用于编写 CGI 和 FastCGI 程序的#emph[高效]库。我们的目标是最低的延迟和最少的内存消耗。这个库是生产环境中的 Web 应用服务器 Metcast 的基础。该服务器自 2007 年 2 月以来一直运行，响应源源不断的请求流，发送大量文本和二进制数据。服务器以#emph[常数]且很小的内存处理一个请求，几乎不带来延迟，一旦数据库交出数据块，就编码并发送给客户。服务器处理数以百计这样的请求而不分配内存；事实上，它的所有 I/O 只用一个 16KB 的缓冲区。除了偶尔出现的秩 2 类型和扩展的模式守卫之外，所有代码都是 #emph[Haskell98]。代码中没有出现一个 unsafeHaskell 函数。

这个库最初基于 Jesse Tov 写的代码，而他的代码又使用了 Bjorn Bringert 等人的 NewCGI。大部分代码都已重写。最大的变化是把状态的量减到最少。这个库以泛化的输入和输出端口为中心：一个简单的 IO 接口，通过单个、大的、只分配一次的缓冲区进行读、写和复制。缓冲区及其尺寸是隐藏的，以免产生别名。我们用这个接口进行与客户之间、与文件或 PostgreSQL 数据库之间的 IO，以及从外部服务器读取。

泛化的输入端口是一个过程，它把至多指定数目的字节读入给定的缓冲区。这个过程应当返回实际读到的字节数，遇到 EOF 时返回 0。如果读取不顺利，它可能抛出各种异常。这个过程就像部分应用于一个句柄的 `hGetBuf`。

```haskell
         newtype Input = Input (forall m. EMonadIO m => Ptr Word8 -> Int -> m Int)
         inputFd       :: Fd -> Input
         inputStr      :: EMonadIO m => String -> m Input
         inputCombined :: EMonadIO m => Input -> Input -> m Input
```

可以从一个 Posix 文件描述符或一个 `String` 构造 `Input`。可以把两个 `Input` 组合成一个，它先从第一个泛化端口读到 EOF，然后从第二个读。经常提到的 `EMonadIO` 是一类单子，它允许 IO 以及抛出#emph[和]捕获任意错误。IO 单子及其大多数变换都属于这一类。`EMonadIO` 让我们能写 `gthrow`、`gcatch`、`gbracket` 等，甚至不用去想当前的单子是什么。

对偶地，泛化的输出端口是一个过程，它从给定的缓冲区写出指定数目的字节。如果写入不顺利，它可能抛出各种异常。

```haskell
         newtype Output = Output (forall m. EMonadIO m => Ptr Word8 -> Int -> m ())
         outputFd :: Fd -> Output
         newtype BCopy = BCopy (forall m. EMonadIO m =>
                                 Input -> Output -> Maybe Int -> m (Maybe Int))
```

CGI 单子把（Fast）CGI 的输出流和错误流作为 `Output` 导出，并让我们以 `Input` 的形式访问请求内容。我们可以用泛化端口读写字符串。不过，这些端口的本意是通过 `BCopy` 连接起来，它从 `Input` 向 `Output` 复制所需数目的字节，或者一直复制到 EOF。

=== 版本

当前版本为 2007 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/NewerCGI.hs")[`NewerCGI.hs`]（29K） \
用于编写 CGI 和 FastCGI 程序的库的带注释源代码 \
这段代码最早在 Haskell-Cafe 邮件列表上的消息 Takusen and large PostgreSQL blobs [was: Handling custom types in Takusen] 中提及，2007 年 7 月 27 日星期五 20:34:29 -0700 (PDT)

#link("https://okmij.org/ftp/Haskell/FastCGI.hsc")[`FastCGI.hsc`]（3K） \
FastCGI C 客户端库的绑定

== Takusen：围绕左 fold 枚举器构建的数据库访问库

Takusen 是与 Alistair Bayley 的合作项目。Takusen 是一个数据库管理系统访问库。它有一个通过 OCI 在 Unix、Linux 或 Windows 上访问 Oracle 的后端，还有一个桩，用来在没有任何数据库的情况下测试库。这套基础设施和桩让人能原生地对接其他数据库。

Takusen 的突出特点是用左 fold 枚举器处理查询结果。用户提供一个 iteratee 函数，它从结果集中一次一行地接收数据行。iteratee 的参数个数是结果集的列数加上种子。结果集中的每一列都有自己的 Haskell 类型。如果某个 iteratee 希望处理 `NULL`，这个类型可以是 `Maybe` 类型。

好处有：更方便、更直观的枚举、迭代和累积（例子见测试）；取回的数据不只是字符串，而是具有原生的 Haskell 类型：`Int`、`Float`、`Date` 等；缓冲区预分配；预取；同时支持枚举器和游标，正确处理包括各种 IO 错误在内的所有错误。没有使用任何不安全的操作。

=== 版本

当前版本为 0.8.6，2009 年。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#fold-stream")[From enumerators to cursors: turning the left fold inside out] \
那篇文章中设计的可反转的非递归枚举器是 Takusen 接口的基础。

#link("http://code.haskell.org/takusen/")

== 如何不用模式匹配实现 `AND`

如何不用显式甚至隐式的模式匹配来实现函数 `AND`，即 `(&&)`？请记住，标准 Prelude 中的 `not` 和 `(||)` 是用模式匹配定义的。下面的文章给出了几个答案。其中一个依赖于 Haskell 中的指针运算。

=== 版本

当前版本为 1.1，2001 年 7 月 13 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/bothTrue.txt")[`bothTrue.txt`]（2K） \
带三种解法源代码的文章。它最初以 Re: bothTrue 为题发表在新闻组 comp.lang.functional 上，2001 年 7 月 13 日星期五 17:45:22 -0700
