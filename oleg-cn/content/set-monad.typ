#import "../common.typ": *

= 如何限制一个单子而不破坏它 <oleg-set-monad>

#note[原文：#link("https://okmij.org/ftp/Haskell/set-monad.html")[How to restrict a monad without breaking it]，作者最后更新于 2013 年 7 月 4 日。]

#note[相关文章：本文集所收的《LogicT 与公平回溯：带非确定性的单子变换器》，其中“纯函数式的惰性非确定性程序设计”一节也在原页面的目录中列出。]

== 通往 Set 单子的曲折道路

通过消除重复的可能世界，集合单子可以大大加速非确定性计算。但这样高效的单子并不存在——至少人们一直这样认为。我们描述其中的挑战，以及克服它们的两种方法，分别得益于部分求值和单子反射的启示。

== 引言

非确定性是 1959 年在 Rabin 和 Scott 那篇获图灵奖的论文中首次引入计算领域的：“非确定性自动机在其运作的每个阶段，都有若干种可能的动作可供选择……非确定性自动机不是概率机器，而是一种在每一步移动中都有多种选择的机器。在沿着纸带移动的每个阶段，它都可以自由地从若干新的内部状态中选择一个。”Rabin 和 Scott 还引入了一种对这种非确定性机器作确定性推理（并最终实现它们）的方法：跟踪所有当前可能的状态——所有“可能世界”。每个内部状态可以转移到零个、一个或多个新的内部状态。当前可能状态的汇集随着计算的推进而更新。这样的汇集可以是一个表——由此有了著名的 List 单子。然而，如果机器的两个新状态结果相同，同时跟踪两者显然是多余的。可能状态之间的顺序也可能没有意义。当前可能状态的汇集，更好的选择是#emph[集合]。这正是 Rabin 和 Scott 的选择，体现在他们把非确定性有穷自动机转换为确定性自动机的方法中，如今这已是教科书上的内容。

可能世界可以“并行地”（以广度优先的方式）跟踪，也可以一个接一个地跟踪（回溯）。要检测重复的中间状态，就必须保存已经跟踪过的状态。因此，Set 单子可以看作一种记忆化，以空间换时间。当中间状态非常多时，也许应当反过来权衡。在另一些有许多重复的情形中，Set 单子能带来指数级的收益。

也许正是出于这些理论上和情理上的原因，Set 单子的问题在博客和邮件列表上经常被提起。得到的回答却令人失望。在背景一节之后，我们会细说其中的挑战。首先，有一种误解，认为 Set 单子是不可能的；说法是 Set 只能是受限的单子。然而那些限制令人难以接受。原来，真正的、不受限的 Set 单子是存在的——但它朴素的表述只是个笑话。它的 CPS 版本效率高一些，但也有限度。它确实说明了一点：受限的单子可以实现为普通的、没有限制的 continuation 单子。然而效率可能受损。有些在 Set 单子中应当只需线性时间的计算，在朴素的 CPS 版本中却需要指数时间。而且，这种低效似乎是固有的，我们无能为力。

最后两节介绍达到预期效率的方法。第一个洞见来自部分求值：利用并传播静态已知的信息。例如，选择 `choose [1,2]` 表明，在计算中这一点上的#emph[所有]中间值都是整数，因而可以收集在一个集合中。第二个洞见是：单子反射与具体化的复合常常是一种优化。高效而不受限的 Set 单子终究是存在的。

=== 参考文献

Michael O. Rabin and Dana Scott: Finite Automata and Their Decision Problems \
IBM Journal of Research and Development 3 (2), April 1959, pp. 114-125. \
#link("http://dx.doi.org/10.1147/rd.32.0114")[doi:10.1147/rd.32.0114]

Michal Armoni and Mordechai Ben-Ari: The concept of nondeterminism: its development and implications for teaching \
ACM SIGCSE Bulletin, 41(2), June 2009, pp. 141-160. \
#link("http://dx.doi.org/10.1145/1595453.1595495")[10.1145/1595453.1595495]

== 非确定性单子与 List 单子

为便于查阅，我们回顾一下 Haskell 中用于非确定性计算的 `MonadPlus` 抽象，及其最知名的实现 List 单子。贯穿全文的例子将展示可能世界的重复，在其中一个例子里，这种重复明显地爆炸了。本页后面描述的高效 Set 单子能把这类计算指数级地加速。

和其他效应一样，非确定性在 Haskell 中表示为一个单子。非确定性计算由标准的单子操作 `return` 和 `(>>=)` 以及两个原语构建：`mplus m1 m2` 表示在计算 `m1` 和 `m2` 之间作非确定性选择；`mzero` 表示失败，即在零个备选项中作选择。类型类 `MonadPlus` 规定这两个操作为

```haskell
         class Monad m => MonadPlus m where
           mzero :: m a
           mplus :: m a -> m a -> m a
```

由此定义了“非确定性单子”。我们所有的 Set 单子（受限的版本除外）都是 `MonadPlus` 的实例。从若干值中非确定地 `choose` 一个值的操作，可以通用地定义为

```haskell
         choose :: MonadPlus m => [a] -> m a
         choose = foldr (\x c -> return x `mplus` c) mzero
```

（也可以选 `choose` 作为非确定性的原语操作。）第一个贯穿全文的例子计算前 30 个三角形数中，哪些能表示为两个三角形数之和，返回它们的下标：

```haskell
         ptriang :: MonadPlus m => m Int
         ptriang = do
           let triang n = n * (n+1) `div` 2
           k <- choose [1..30]
           i <- choose [1..k]
           j <- choose [1..i]
           if triang i + triang j == triang k then return k else mzero
```

这个例子是针对任何 `MonadPlus` 实现通用地定义的。代码直白地对应于这个毕达哥拉斯式三角形数问题的描述：挑出两个三角形数，使其和也是三角形数，返回后者的下标。不走运的选择就是失败。这种表达上的清晰，正是引入非确定性的主要动机：“这些［非确定性］机器的主要优点，是在许多情况下它们所需的内部状态很少，而且描述特定的机器很容易”（Rabin 和 Scott，1959 年）。

非确定性的一种实现，是把所有“状态”——计算中某一点上所有可能产生的值——收集到一个表中。由此有了 List 单子：

```haskell
         instance Monad [] where
           return x = [x]
           m >>= f = concatMap f m

         instance MonadPlus [] where
           mzero = []
           mplus = (++)
```

List 单子有许多可取之处，简单尤其是其一。多亏了惰性，可能世界是一次跟踪一个的；因此 List 单子把非确定性实现为回溯。在这种实现中，我们的例子给出

```haskell
         ptriang_list :: [Int]
         ptriang_list = ptriang
         -- [3,6,8,10,11,13,15,16,18,20,21,21,23,23,23,26,27,28,28,28]
```

注释中给出的结果有许多重复：有些三角形数能以不止一种方式分解为两个三角形数之和。既然我们只关心分解是否存在，计算这些重复就是浪费。这种浪费，即跟踪重复的可能世界，可能会爆炸，Petr Pudlák 的下面这个例子就清楚地说明了这一点。

```haskell
         step :: MonadPlus m => Int -> m Int
         step i = choose [i, i+1]

         stepN :: MonadPlus m => Int -> m Int
         stepN 0 = return 0
         stepN n = stepN (n-1) >>= step
```

在这个类似 Pascal 三角形的例子中，`stepN n` 实质上就是 `choose [0..n]`，它是把 `step` 迭代 `n` 次得到的：

```haskell
         stepN5_list :: [Int]
         stepN5_list = stepN 5
         -- [0,1,1,2,1,2,2,3,1,2,2,3,2,3,3,4,1,2,2,3,2,3,3,4,2,3,3,4,3,4,4,5]
```

例如，选出 `2` 的方式就有许许多多。跟踪这么多冗余的选择是有害的，会导致指数爆炸：

```haskell
         stepN18len_list = length $ stepN 18
         -- 262144
         -- (0.39 secs, 284107216 bytes)

         stepN19len_list = length $ stepN 19
         -- 524288
         -- (0.78 secs, 567120392 bytes)
```

把可能的状态（在某一点上达到的值）收集到集合中是很自然的。Rabin 和 Scott 在 1959 年的论文中正是这样做的。他们研究的是有穷自动机，其状态很容易按标号比较。一般而言，比较可能很困难，甚至不可能。

== 受限的 Set“单子”

据说与 List 单子类似的 Set 单子是不可能的。我们最多只能把 Set 定义为一个#emph[受限的]非确定性单子。它的效率符合预期。然而，它根本不是单子。后面几节将揭示，Set 单子并不像看上去那么不可能。

List 单子跟踪非确定性计算在某一点上——从起点一直到完成——可能产生的所有值。重复的值意味着冗余的跟踪。要消除重复，就应当把中间值收集到集合而不是表中。仿照 List 单子，我们需要 Set 单子。可惜我们无法写出 `instance Monad Set`，因为无法定义它所要求的方法 `return :: a -> Set a`。只有可比较的值才能放进集合；因此 `Set a` 要求 `Ord a` 约束。然而在单子中，`return` 必须是多态的，不带任何约束（毕竟，`return` 理应是一个自然变换）。

因此，人们常常听到受限单子的说法——其 `return` 和 `(>>=)` 操作不是完全多态的；它们参数的类型受到约束，例如必须是某些类的成员。可以把 `Set a` 数据类型做成受限单子的实例。顺带一提，Set 是受限单子的主要（而且似乎是唯一的）动机。人们提出过受限单子的几种实现。我们不偏向其中任何一种，只把 return 和 bind 操作定义为普通的函数，而不是方法。

```haskell
         retS :: Ord a => a -> Set a
         retS = S.singleton

         bindS :: (Ord a, Ord b) => Set a -> (a -> Set b) -> Set b
         bindS m f = S.foldr (\x r -> f x `union` r) S.empty m
```

这里以及本页各处的 `Set` 都是指 `Data.Set` 中的那个；模块名简写为 `S`。`step` 例子变为：

```haskell
         stepS :: Int -> Set Int
         stepS i = fromAscList [i, i+1]

         stepNS :: Int -> Set Int
         stepNS 0 = retS 0
         stepNS n = stepNS (n-1) `bindS` stepS

         stepNS5 :: Set Int
         stepNS5 = stepNS 5
         -- fromList [0,1,2,3,4,5]
```

`stepNS 5` 的结果不再有任何重复。与上一节的 List 单子实现相比，这个例子运行得快得多：

```haskell
         stepNS18len = S.size $ stepNS 18
         -- 19
         -- (0.00 secs, 1102168 bytes)

         stepNS19len = S.size $ stepNS 19
         -- 20
         -- (0.00 secs, 1641352 bytes)
```

正如所料，把中间结果的可能选择收集到集合中，消除了冗余的计算，提高了效率。

然而，受限的 Set 单子，和任何受限单子一样，限制颇多。它根本不是单子。例如，单子定律 `return x >>= f == f x` 一般并不成立：对任何 `x::a` 和 `f :: a -> m b`，右边都是类型正确的，而左边只有当 `x` 属于某些受限的类型时才是类型正确的。许多单子的惯用法和函数都变得不可能了——例如函数 `ap :: Monad m => m (a -> b) -> m a -> m b`，它用在 #raw("return f `ap` x1 `ap` ... `ap` xn") 这样的模式中。由于函数一般是不可比较的，我们无法 `return` 它们。

然而，我们不必牺牲单子定律。下面将在不施加限制的情况下达到受限 Set 单子的效率。我们可以拥有不受限的非确定性单子，同时也消除重复。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/types.html#restricted-datatypes")[Restricted Monads]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）

== 不受限但低效的 Set 单子

正如刚才所见，我们无法使 `Data.Set.Set` 成为 `Monad` 类型类的实例。然而，集合单子——产生可能结果之集合的非确定性单子——确实存在。我们给出两个。其中一个是笑话；另一个效率高一些。两者都可以显著加速，同时仍保持为普通的、不受限的单子。加速是后两节的主题。本节是起点。它表明，受限的单子，即对所产生值的类型有限制的单子，可以实现为普通的 continuation 单子。受限单子是可以避免的。

我们从 List 单子出发，它把当前可能的值收集到表中，并产生可能结果的表。把后者转换成集合，就得到一个以集合的形式观察结果的非确定性单子。

```haskell
         runSnaive :: Ord a => [a] -> Set a
         runSnaive = fromList

         ptriang_naive :: Set Int
         ptriang_naive = runSnaive ptriang
         -- fromList [3,6,8,10,11,13,15,16,18,20,21,23,26,27,28]
```

与前面的 `ptriang_list` 相比，结果中不再有重复。这个“解决方案”只能是个笑话：在计算过程中重复仍然存在，只是到了最后才被去掉。（这就是为什么要求值可比较的 `Ord` 约束只出现在 `run` 函数中。）因此，`stepN n` 的运行时间仍然是 `n` 的指数。下面是一个更简单的例子，相同选择的个数是指数级的：

```haskell
         -- 从 [1,1] 中反复选择
         dups :: MonadPlus m => Int -> m Int
         dups 0 = return 1
         dups n = choose [1,1] >> dups (n-1)
```

`runSnaive (dups n)` 虽然返回的是单元素集合，运行时间却是 `O(2^n)`。

如果把这个单子变成 continuation 传递风格，朴素就不那么明显了：

```haskell
         -- 这就是 Ord r => Cont (Set r)
         newtype SetC a =
           SetC{unSetC :: forall r. Ord r => (a -> Set r) -> Set r}
```

`SetC` 就是我们熟悉的普通 `Cont` 单子，以集合为回答类型。`Ord` 约束的是回答类型，而#emph[不是]所产生值的类型 `a`。运行函数提供初始的 continuation `singleton` 和 `Ord` 约束，构建出回答集合：

```haskell
         runSetC :: Ord r => SetC r -> Set r
         runSetC m = unSetC m singleton
```

失败的计算 `mzero` 产生空集，非确定性选择 `mplus` 对两个备选项都加以追踪，并求结果的并集。

```haskell
         instance MonadPlus SetC where
            mzero = SetC $ \k -> empty
            mplus m1 m2 = SetC $ \k -> unSetC m1 k `union` unSetC m2 k
```

这样，我们就把受限的 Set 单子转换成了一个普通的、不受限的单子。

`SetC` 单子看上去可能和非 CPS 的朴素版本是同样的笑话。我们的例子的输出虽然没有重复，例子本身却丝毫没有跑得更快。其实这并不完全对。`SetC` 单子中的有些例子可以跑得指数级地快。在某些情况下，`dups` 这个例子在 GHC 中确实跑得更快。

在朴素的 Set 单子中，稍作内联和代换，可得：

```haskell
         runSnaive (dups (n+1))
         === fromList (choose [1,1] >> dups n)
         === fromList (dups n ++ dups n)
         {由聪明的优化器做公共子表达式消除}
         === let x = dups n
             in fromList (x ++ x)
```

最后一步依赖于一个聪明的优化器注意到 `dups n :: [Int]` 的两次出现，并把这个公共子表达式提取出来。可惜这对总的时间复杂度并无帮助。虽然有 `2^(n+1)` 个元素的表 `x ++ x` 会算得更快，`fromList` 在转换为集合时仍然要完整地遍历它。总的复杂度仍是 `O(2^n)`。真正能帮上忙的是 `S.fromList` 和集合并的性质，它们给出 `fromList (x++x) === fromList x`。可惜，通用的优化器并不掌握这种领域特定的知识。

在 CPS 版本 `SetC` 中运行同一个例子，情况发生了有趣的转折：

```haskell
         runSetC (dups (n+1))
         === unSetC (choose [1,1] >> dups n) singleton
         === let k _ = unSetC (dups n) singleton
             in unSetC (choose [1,1]) >>= k ()
         === let k _ = runSetC (dups n)
             in k () `union` k ()
             {由聪明的优化器做公共子表达式消除}
         === let k _ = runSetC (dups n)
                 x = k ()
             in x `union` x
```

由于对任何 `n`，`runSetC (dups n)` 都是单元素集合，#raw("x `union` x") 只需常量时间。因此 `runSetC (dups (n+1))` 在线性时间内运行。现在，消除公共子表达式 `k ()` 对时间复杂度产生了巨大的影响。GHC 的优化器在某些情况下（当回答类型被特化时）确实会做这样的公共子表达式消除。

不幸的是，像上面这样走运的情形只是个别的。`stepN` 例子在 `SetC` 中照样指数爆炸。原因不难看出：`runSetC (stepN n)` 要计算 `runSetC (choose [0,1] >>= k)`，即 #raw("runSetC (k 0) `union` runSetC (k 1)")。这里不再有公共子表达式；`runSetC (k i)` 实质上是 `runSetC (stepN (n-1))`，对不同的 `i` 产生不同的（尽管大部分重叠的）结果。

我们已经看到了两个真正的 Set 单子，朴素的版本及其 CPS 版本。后者不那么像笑话，能利用集合加速某些计算。说受限的 Set 单子可以转换为真正的、不受限的单子，这一论断得到了一点支持——到目前为止只是一点点。两个 Set 单子的主要缺陷，在于从非确定性选择分叉出去的各个计算是相互独立地跟踪的。分叉出的计算可能经过许多共同的状态，但这些状态没有共享。因此性能仍然不是最优的。下面两节解决这个问题。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/SetMonad.hs")[`SetMonad.hs`]（9K） \
本文的完整代码

Petr Pudlák: Constructing efficient monad instances on ‘Set’ (and other containers with constraints) using the continuation monad \
#link("http://stackoverflow.com/q/12183656/1333025")

#link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[Purely Functional Lazy Non-deterministic Programming]（JFP 2011；已收入本文集的《LogicT 与公平回溯：带非确定性的单子变换器》）

== 借助知识传播的高效 Set 单子

改进朴素 Set 单子的第一种方法从部分求值中得到启发：利用静态可得的知识并加以传播。本节发展出第一个高效而不受限的 Set 单子。

朴素的 Set 单子之所以是个笑话，是因为集合直到计算结束时才产生。可能的中间结果是收集在表中的，这让重复得以累积。要去掉重复，就应当能够比较可能的中间结果。然而它们可能是函数，或者其他不可比较的数据。因此，我们必须区分已知可比较的值和可能不可比较的值。可能中间结果的汇集必须是“一种混合”，即集合与表的不交并：

```haskell
         data SetM a where
            SMOrd :: Ord a => S.Set a -> SetM a
            SMAny :: [a] -> SetM a
```

`SetM` 是一个 GADT：`Ord a` 约束所收集值的类型，但只在 `SMOrd` 这个备选项之内。和 List 一样，`SetM` 是一个普通的、不受限的单子：

```haskell
         instance Monad SetM where
            return x = SMAny [x]
            m >>= f = collect . Prelude.map f $ setMtoList m

         setMtoList :: SetM a -> [a]
         setMtoList (SMOrd x) = S.toList x
         setMtoList (SMAny x) = x
```

操作 `(>>=)` 与 List 单子的颇为相像，它对 `m` 的每个可能世界计算结果，再把它们汇集起来。汇集并不完全是连接：

```haskell
         collect :: [SetM a] -> SetM a
         collect []  = SMAny []
         collect [x] = x
         collect ((SMOrd x):t) = case collect t of
                                  SMOrd y -> SMOrd (S.union x y)
                                  SMAny y -> SMOrd (union x (fromList y))
         collect ((SMAny x):t) = case collect t of
                                  SMOrd y -> SMOrd (union y (fromList x))
                                  SMAny y -> SMAny (x ++ y)
```

如果表 `[SetM a]` 中所有的 `SetM a` 都是 `SMAny`，那么汇集确实就是连接。如果其中至少有一个是 `SMOrd`，我们就知道#emph[所有] `a` 类型的值都是可比较的，连 `SMAny` 中所含的值也不例外。换句话说，如果我们以某种方式知道当前可能的中间值中#emph[有些]是可比较的，那么#emph[所有]中间值都是可比较的。这就是知识传播的原理。`MonadPlus` 实例也用到了这一原理：

```haskell
         instance MonadPlus SetM where
            mzero = SMAny []
            mplus (SMAny x) (SMAny y) = SMAny (x ++ y)
            mplus (SMAny x) (SMOrd y) = SMOrd (union y (fromList x))
            mplus (SMOrd x) (SMAny y) = SMOrd (union x (fromList y))
            mplus (SMOrd x) (SMOrd y) = SMOrd (union x y)
```

如果至少有一个选择产生可比较的结果，那么另一个选择的结果也是可比较的，即使我们直到此刻才知道这一点（见 `SMAny` 备选项）。

哪些中间结果是可比较的，要由程序员告诉我们。我们请程序员在可比较的备选项之间作选择时，使用优化过的 `choose` 版本：

```haskell
         chooseOrd :: Ord a => [a] -> SetM a
         chooseOrd x = SMOrd (fromList x)
```

可以认为 `choose` 本来就应当总是带有 `Ord` 约束。（我们也可以改为请程序员在适当的地方使用专门的 `mplusOrd :: Ord a -> m a -> m a -> m a`。）剩下的就是把集合提取出来作为最终结果：

```haskell
         runSetM :: Ord a => SetM a -> Set a
         runSetM (SMOrd x) = x
         runSetM (SMAny x) = S.fromList x
```

用高效的 `choose` 改写我们的例子，就会发现它们确实快得多；`stepN n` 正如所料在线性时间内运行。

由此，我们从程序标注——请程序员告诉我们某些值是可比较的——中获得了静态知识。然后我们设法在运行时把这一静态知识传播到整个计算中。正如在部分求值中那样，加速可以是指数级的。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/SetMonad.hs")[`SetMonad.hs`]（9K） \
本文的完整代码

== 借助反射与具体化的高效 Set 单子

通过改进朴素的版本，我们已经发展出一个像样的、高效而不受限的 Set 单子。本节改进 CPS 变体，即 `SetC` 单子，以此演示单子反射与具体化的原理。

#emph[具体化]把一个有效应的计算表示为一个值。例如，一个非确定性计算可以由其选择构成的（惰性的）树来表示——或者由可能结果的集合来表示。`SetC` 单子已经有一个把 `SetC` 计算具体化为集合的函数：

```haskell
         reifySet :: Ord r => SetC r -> Set r
         reifySet = runSetC
```

单子#emph[反射]把计算的表示变回计算本身。例如，反射接受一个值的集合，并非确定地从中选出一个。我们的 `choose` 实质上就是这样的函数：

```haskell
         reflectSet :: Ord r => Set r -> SetC r
         reflectSet s = SetC $ \k -> S.foldr (\x r -> k x `union` r) S.empty s
```

从类型看，`reifySet` 和 `reflectSet` 像是互逆的。它们确实如此，很容易验证。

```haskell
         reifySet . reflectSet $ set == set
         reflectSet . reifySet $ m   ~  m
```

先反射再具体化一个集合，得到相等的集合。先具体化再反射一个计算，得到一个观察等价的计算。任何具体化—反射对都必须满足这些定律。

第二条定律是说，复合 `reflectSet . reifySet` 是一个保持等价的、可靠的程序变换。它常常是一种优化变换。确实，被具体化的计算很可能在各次选择之间做了一些计算。具体化的结果，即一个集合，只记录选择的结果。反射这个集合，得到的计算是在已经算好的结果之间作选择。

我们把这个优化的诀窍应用于 `SetC`。我们不改变单子，而是请程序员在适当的地方加上 `reflectSet . reifySet`“标注”，例如在递归调用的外面。`stepNR` 计算现在写作：

```haskell
         stepNR :: Int -> SetC Int
         stepNR 0 = return 0
         stepNR n = (reflectSet . reifySet $ stepNR (n-1)) >>= step
```

它在线性时间内运行，带来了指数级的改进。

这样，我们给出了第二个真正的、高效的 Set 单子。裸的 `SetC` 单子之所以低效，是因为非确定性选择的结果只在最后才求并集。反射—具体化“标注”把计算切分成块。结果的集合在块的边界处就更早地求并，从而消除了中间结果中的重复。性能正如预期地得到了改进。反射—具体化看上去与第一种优化原理（知识跟踪）很不一样，但它同样是接过程序员留下的提示并贯彻到底。代码中出现 `reflectSet . reifySet`，就是这样的提示，告诉我们程序中那一点上的中间值是可比较的，因而可以检测并去除重复。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/SetMonad.hs")[`SetMonad.hs`]（9K） \
本文的完整代码

Andrzej Filinski: Representing Monads \
POPL 1994 \
这篇论文引入了单子反射与具体化，并用它们以“直接风格”表示单子。

#link("https://okmij.org/ftp/kakuritu/")[Embedded probabilistic programming]（已收入本文集的《用于概率程序设计的嵌入式领域专用语言》） \
论文第 3 节讲述具体化与反射如何加速概率推断
