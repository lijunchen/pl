#import "../common.typ": *

= 嵌套循环与并行循环：作用域与控制的故事 <oleg-parallel-loops>

#note[原文：#link("https://okmij.org/ftp/continuations/parallel-loops.html")[Nested and parallel loops: a story of scope and control]，作者最后更新于 2012 年 7 月 4 日。]

- 引言
- 嵌套的作用域与嵌套的循环
- 并行的绑定与并行的循环
- 并肩运行生成器

== 引言

生成器为写循环而生。生成器是 20 世纪 70 年代中期发展起来的，是对迭代的终极抽象。本文展示生成器抽象带来的一点洞见：循环变量的绑定作用域，与它所绑定的生成器的控制作用域（求值上下文）相互对应。这是一个关于嵌套循环和并行循环的故事，灵感来自 Olin Shivers#footnote[译注　原文作 Olin Shiver's，人名应为 Olin Shivers。] 在 ICFP 2005 上的论文“The Anatomy of a Loop”。生成器让 Olin Shivers 的故事更加生动。

我们故事里的生成器来自公式 `yield = exceptions + non-determinism`（yield = 异常 + 非确定性）。我们主要用 Haskell 实现，因为它的类型更能说明问题；移植到 OCaml 或其他语言是直截了当的。基本的生成器接口定义一个（抽象）类型 `GenT e m a` 和两个函数，分别用于产出和迭代，另外还有一个观察函数。

```haskell
         -- 基本接口

         type GenT e m a  -- 抽象的
         instance Monad m => Monad (GenT e m)
         instance MonadTrans (GenT e)

         type LoopBody e m = e -> m ()

         yield    :: Monad m => e -> GenT e m ()
         for_loop :: (MonadTrans t, Monad m, Monad (t m)) => GenT e (t m) () -> LoopBody e (t m) -> t m ()

         observe :: (MonadTrans t, Monad m) => t m a -> m a
```

`Gen e m a`#footnote[译注　原文如此，按上面的接口应为 `GenT e m a`。] 是这样一种计算的类型：它在单子 `m` 中产出类型为 `e` 的值，最终返回类型为 `a` 的值。这里所用的这种生成器实现要求单子 `m` 是 `MonadPlus`。同样，`for_loop` 和 `observe` 的签名中出现的单子变换器 `t` 必须是 `LogicT`。基本生成器接口的其他实现没有这些要求。

有了原始生成器 `yield`（再加上 `Gen e m` 是单子这一事实），就能写出别的生成器。本文要用到两个。一个生成器枚举给定范围内的值。与人们熟悉的 `Enum a => enumFromTo :: a -> a -> [a]` 相比，这个生成器不创建任何列表，哪怕是惰性的列表也不创建，而是边枚举边产出元素：

```haskell
         enumFromToG :: (MonadPlus m, Enum a) => a -> a -> GenT a m ()
         enumFromToG xbeg xend | fromEnum xbeg <= fromEnum xend =
            yield xbeg >> enumFromToG (succ xbeg) xend
         enumFromToG xbeg xend = return ()
```

第二个示例生成器按中序遍历一棵叶子以整数为标号的树，产出各个标号。这个生成器在先前一篇讲生成器的文章里已经出现过许多次了。

```haskell
         type Label = Int
         in_order2 :: (MonadIO m, MonadPlus m) => Tree -> GenT Label m ()
```

要进行迭代，就要把生成器与所生成的值的消费者——也就是循环体——连接起来。示例循环

```haskell
         sl1 = for_loop (enumFromToG 'a' 'e') $ \i -> lift . print $ i
```

相当于 Pascal 中的 for 循环

```pascal
         for i:='a' to 'e' do writeln(i)
```

第二个示例循环

```haskell
         for_loop (in_order2 (make_full_tree 3)) $ \i -> lift . print $ i
```

没法用地道的 Pascal 表达。不过在有生成器的 CLU 里，大致可以照这个样子写出来。要执行整个迭代计算，得在 `IO` 之类的基础单子中 `observe` 它。

基本接口是对#emph[简单生成器]的抽象，CLU 中的生成器就属于此类，它们在许多情况下够用了。然而并行循环需要更强大的生成器，由下面的高级接口来描述。基本接口原本就是从高级接口抽象出来的。高级接口暴露出生成器的实现方式：`yield = exceptions + non-determinism`。

```haskell
         -- 高级接口
         type GenT e m a = MonadPlus m => ErrorT e m a    -- 现在是具体类型了

         yield :: MonadPlus m => e -> GenT e m ()
         yield x = raise x `mplus` return ()

         for_loop :: (LogicT t, MonadPlus (t m), Monad m) => GenT e (t m) () -> LoopBody e (t m) -> t m ()
         for_loop gen body = iter Nothing $ catchError' gen >>= body

         catchError' :: MonadPlus m => GenT e m () -> m e

         iter:: (LogicT t, MonadPlus (t m), Monad m) => Maybe Int -> t m () -> t m ()

         msplit :: (LogicT t, MonadPlus (t m), Monad m) =>
             t m a -> t m (Maybe (a, t m a))
```

生成器结合了异常（`ErrorT` 单子）和非确定性（`LogicT` 单子），因而继承了这两个单子的操作。具体地说，`catchError'` 是 `catch` 的一个实例，它取得生成器产出的值。组合子 `iter` 是 `bagOfN` 的特例，它接受一个非确定性计算 `t m ()`，逐一执行它的所有选择。如果 `iter` 的第一个参数是 `Just n`，就只执行前 `n` 个选择，其余的丢弃。实际上，`iter` 就是“运行”一个非确定性计算，把它所有的非确定选择都付诸实现。例如，把第一个示例循环脱糖，得到下面的高级代码：

```haskell
         iter Nothing $ do
                i <- catchError' $ enumFromToG 'a' 'e'
                lift . print $ i
```

循环体非确定地取得生成器产出的值，并把它打印出来。`iter Nothing` 那一行——不妨说是循环头——让循环体遍历所有的选择，也就是所有生成的值。

=== 参考文献

Olin Shivers: The Anatomy of a Loop. A story of scope and control \
ICFP 2005

#link("https://okmij.org/ftp/Computation/generators.html")[Generators: the API for traversal, iteration and non-determinism]（已收入本文集的《生成器：遍历、迭代与非确定性的 API》） \
对本文所用生成器的详细描述

#link("https://okmij.org/ftp/continuations/GenLoop.hs")[`GenLoop.hs`]（5K） \
本文的完整代码

== 嵌套的作用域与嵌套的循环

我们的故事从把一个循环放进另一个循环的体内开始。例如，把两个示例循环嵌套起来：

```haskell
         nl1 = observe $
                for_loop (in_order2 (make_full_tree 3)) $ \i ->
                  for_loop (enumFromToG 'a' 'e') $ \j ->
                    lift . print $ (i,j)
```

打印结果证实了——虽然我们从未怀疑过——对 `i` 的每个值，`j` 都取遍它所有可能的值。

内层的 `j` 循环位于 `i` 循环的体内，所以变量 `i` 的作用域覆盖整个内层循环，包括内层循环的生成器。也就是说，内层循环的生成器可以引用外层循环的变量，循环之间的依赖一目了然：

```haskell
         nl2 = observe $
                for_loop (in_order2 (make_full_tree 3)) $ \i ->
                  for_loop (enumFromToG i 3) $ \j ->
                   lift . print $ (i,j)
```

循环变量的绑定作用域与相应循环的迭代范围相吻合。

把嵌套循环 `nl1` 脱糖，再用等式推理重新整理代码，故事就有了进展。我们得到另一种写嵌套循环的方式，这次用的是高级接口：

```haskell
         nl1' = observe $
                 iter Nothing $ do               -- 循环头
                   i <- catchError' (in_order2 (make_full_tree 3))
                   j <- catchError' (enumFromToG 'a' 'e')
                   lift . print $ (i,j)          -- 循环体
```

我们把它简写成

```haskell
         nl1' = observe $
                 iter Nothing $ do
                   i <- e1
                   j <- e2
                   body
```

现在绑定作用域和控制作用域都不那么容易看出来了。回想一下，Haskell 的写法

```haskell
         do
           i <- e1
           j <- e2
           body
```

是下式的语法糖

```haskell
         e1 >>= (\i -> e2 >>= (\j -> body))
```

由此可见，`i` 的作用域覆盖 `body` 和 `e2`——与原来的 `nl1` 一样。重复的 `do` 绑定相当于其他语言所说的“嵌套 let”或“重复 let”：

```ocaml
         let i = e1 in
         let j = e2 in
         body
```

看一看第一个生成器 `e1` 的求值上下文，控制作用域也就清楚了：

```haskell
         do
           i <- []
           j <- e2
           body
```

这个上下文包含生成器 `e2`。非确定性表达式 `e1` 复制它的上下文：把产出的第一个值填进上下文的第一个副本，第二个值填进第二个副本，依此类推。每个副本里都有一份 `e2`，即 `j` 循环的生成器，它在每个复制出来的副本中都重新运行一遍。因此，`body` 在 `i` 的取值范围与 `j` 的取值范围的笛卡儿积的每一点上都执行一次。循环 `nl1'` 的行为确实与原来的 `nl1` 相同。循环变量的绑定作用域与控制作用域——生成器的求值上下文——依然吻合。

把 `nl2` 脱糖，再次说明了这一点：第二个生成器处在与第一个生成器相关联的循环变量 `i` 的绑定作用域之内。

```haskell
         nl2' = observe $
                 iter Nothing $ do               -- 循环头
                   i <- catchError' (in_order2 (make_full_tree 3))
                   j <- catchError' (enumFromToG i 3)
                   lift . print $ (i,j)          -- 循环体
```

绑定作用域是词法的，因而比控制作用域容易看出来。既然两种作用域吻合，我们就能通过考察循环变量的绑定作用域，判断哪个生成器控制着哪个生成器。

`for_loop` 脱糖后的形式虽然不那么好看，却更有启发。循环变量只有一种绑定形式：`do` 绑定，它其实就是 lambda 绑定。lambda 提供绑定，生成器提供迭代。循环变量的绑定作用域与迭代的控制作用域相吻合。

== 并行的绑定与并行的循环

我们已经看到，以生成器为绑定表达式的嵌套 `let` 绑定或 `do` 绑定对应于嵌套循环。许多程序设计语言提供所谓的并行绑定，例如下面这种 OCaml 形式：

```ocaml
         let i = e1 and j = e2 in body
```

`i` 的作用域仍然覆盖 `body`，却不再覆盖 `e2`。如果 `e2` 中出现了 `i`，这个 `i` 就仍然是自由的。下面两个表达式有助于看清绑定作用域的差别：

```ocaml
         let i = 1 in
           let i = i + 1 in let j = i + i in (i,j)

         let i = 1 in
           let i = i + 1 and j = i + i in (i,j)
```

前一个全是嵌套的 `let`，求值结果为 `(2,4)`；后一个的结果为 `(2,2)`。

这样的绑定之所以称为并行的，是因为 `e1` 和 `e2` 之间不再有任何数据依赖，可以按任意次序求值：求 `e2` 的值不必等待绑定给 `i` 的值。`e1` 和 `e2` 甚至可以并行求值，而程序应该察觉不到——也理应察觉不到。

我们的故事来到了关键之处。能否实现并行绑定（先在 Haskell 中实现），不仅保持 `e1` 和 `e2` 在数据上相互独立，还保持它们在控制上相互独立？能否用并行绑定来实现并行循环？

像 `let i = e1 and j = e2 in body` 这样的并行 `let`，粗略地说，可以看作 `(fun (i,j) -> body) (e1,e2)` 的语法糖。Haskell 实现开头很容易：`pair e1 e2 >>= \ (i,j) -> body`。剩下的就是确定一个类似 `zip` 的组合子，把两个生成器配成对。朴素的实现

```haskell
         seq2G :: Monad m => m t -> m t1 -> m (t, t1)
         seq2G e1 e2 = do
           i <- e1
           j <- e2
           return (i,j)
```

可惜并不令人满意：`e2` 处在 `e1` 的求值上下文中，因而在控制上依赖于 `e1`。我们得设法把 `e1` 和 `e2` 各自排除在对方的求值上下文之外，得把 `e1` 和 `e2` 的非确定性效应隔离开，不让它们相互影响。

幸好 `LogicT` 能让我们在一个隔离的“沙箱”中运行非确定性计算。

```haskell
         msplit :: (LogicT t, MonadPlus (t m), Monad m) =>
             t m a -> t m (Maybe (a, t m a))
```

也就是说，`msplit e1` 在沙箱中运行 `e1` 并报告结果：如果 `e1` 失败，就报告 `Nothing`；如果 `e1` 产生了 `x`，就报告 `Just (x,e1')`，其中计算 `e1'` 代表其余的非确定选择。用术语来说，`msplit` 把非确定性效应#emph[具体化]为一个 `Maybe (a, t m a)` 值。并行组合子需要的正是这种沙箱隔离：

```haskell
         par2G :: (LogicT t, MonadPlus (t m), Monad m) =>
              t m t1 -> t m t2 -> t m (t1, t2)
         par2G e1 e2 = do
           iR <- msplit e1
           jR <- msplit e2
           case (iR,jR) of
            (Just (i,e1'), Just (j,e2')) -> return (i,j) `mplus` par2G e1' e2'
            _                            -> mzero
```

我们确定 `e1` 的第一个选择，再另行确定 `e2` 的第一个选择，把两者配成对，作为 `par2G e1 e2` 的第一个选择。

故事以并行循环收尾：

```haskell
         pl1' = observe $
                 iter Nothing $ do              -- 循环头
                   (i,j) <- par2G (catchError' (in_order2 (make_full_tree 3)))
                                  (catchError' (enumFromToG 'a' 'e'))
                   lift . print $ (i,j)         -- 循环体
```

从词法上看，两个生成器表达式都不在任何一个循环变量绑定的作用域之内。打印结果表明，两个生成器确实是并行运行的。两个生成器谁也不在对方的控制作用域之内。绑定作用域与控制作用域又一次吻合。

我们的配对组合子 `par2G` 不报告两个生成器中哪一个先结束。后文介绍一个更一般的组合子。

=== 版本

当前版本为 2012 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/GenLoop.hs")[`GenLoop.hs`]（5K） \
本文的完整代码

== 并肩运行生成器

CLU 的设计者有意限制了迭代器（即生成器）的表达能力，以便在单个栈上高效地实现它们：“yield 实际上是调用循环体，循环体结束后返回到迭代器。”yield 调用的循环体可以包含一个嵌套循环，带有内层的生成器。循环体也可以 yield，即调用某个外层循环的体。因此 CLU 的设计允许迭代器和循环嵌套，却不支持并行循环，即让迭代器并肩运行。许多其他带生成器的语言也做了同样的设计取舍。

本文推导出的 Haskell 和 OCaml 生成器，可以说实际上运行在意面栈（spaghetti stack）上，这是它们从非确定性的实现中继承来的。因此 Haskell 和 OCaml 的生成器能够并肩运行。回想一下，我们的生成器可以表示为——具体化为——一个惰性的流（见 `msplit`）。这样一来，写一个类似 `zipWith`、并行处理两个流的函数就是直截了当的了。

我们用著名的“同边缘问题”来演示 Haskell 和 OCaml 生成器的并行组合。这个问题是判断两棵二叉树是否有相同的边缘，即按某种特定顺序遍历时，是否产出相同的标号序列。关键在于，一旦发现不匹配，就必须立即停止遍历，并返回这个不匹配。为了清楚地显示遍历提前终止，我们在遍历树时把标号打印出来。打印操作使遍历带有效应，因此排除了使用惰性列表的可能。

我们定义一个并行循环——类似 `zipWith` 的流组合子——来解决这个问题。先给出 Haskell 代码。为了让配对函数能处理长度不等的流，我们把它的参数类型定为 `Maybe a`，用 `Nothing` 表示流的结束：

```haskell
         zipWithL :: (Monad m, LogicT t, MonadPlus (t m)) =>
                     (Maybe a -> Maybe b -> c) -> t m a -> t m b -> t m c
         zipWithL f m1 m2 = do
          r1 <- msplit m1
          r2 <- msplit m2
          case (r1,r2) of
           (Nothing, Nothing)    -> return $ f Nothing Nothing
           (Just (v1,_),Nothing) -> return $ f (Just v1) Nothing
           (Nothing,Just (v2,_)) -> return $ f Nothing (Just v2)
           (Just (v1,t1),Just (v2,t2)) -> return (f (Just v1) (Just v2))
                                          `mplus` zipWithL f t1 t2
```

下面的函数 `same_fringe` 接受两个生成器表达式，让它们并肩运行，生成不匹配的流。只含一个元素 `(Nothing,Nothing)` 的流表示完全匹配。

```haskell
         same_fringe :: (Monad m, LogicT t, MonadPlus (t m), Eq a) =>
                    ErrorT a (t m) () -> ErrorT a (t m) () -> t m (Maybe a, Maybe a)
         same_fringe m1 m2 = zipWithL (,) (catchError' m1) (catchError' m2) >>= check
          where
          check r@(Nothing,_) = return r
          check r@(_,Nothing) = return r
          check r@(Just x,Just y) | x /= y = return r
          check _             = mzero
```

下面的函数比较两棵树的中序标号序列，返回第一个不匹配。

```haskell
         sfringe_test :: MonadIO m => Tree -> Tree -> m (Maybe Label, Maybe Label)
         sfringe_test t1 t2 = observe $ same_fringe (in_order2 t1) (in_order2 t2)
```

前面介绍过的生成器 `in_order2` 会打印遍历的踪迹。踪迹表明，两棵树确实是并肩遍历的；一发现第一个不匹配，遍历就停止。我们也可以打印出，比如说，前三个不匹配。

OCaml 实现与此相同。我们定义一个遍历两个生成器的并行循环：

```ocaml
         let for_loop_2 p gen1 gen2 body : unit =
          let rec loop = function
            | (Nil,Nil)         -> body None None
            | (Cons (v1,_),Nil) -> body (Some v1) None
            | (Nil,Cons (v2,_)) -> body None (Some v2)
            | (Cons (v1,t1), Cons (v2,t2)) ->
            body (Some v1) (Some v2); loop (t1(),t2())
          in loop (msplit p gen1, msplit p gen2)
```

再用它写出一个生成器，产出另外两个生成器 `gen1` 和 `gen2` 之间的不匹配：

```ocaml
         let pmismatch : ('a option * 'a option) stream Delimcc.prompt = new_prompt ()
         let same_fringe p gen1 gen2 =
          for_loop_2 p gen1 gen2 (fun x y ->
            match (x,y) with
            | (None,_) | (_,None) as r              -> yield pmismatch r
            | (Some x,Some y) as r when not (x = y) -> yield pmismatch r
            | _  -> ())
```

`same_fringe` 可以像别的生成器一样运行，得到第一个不匹配或前 `n` 个不匹配。

=== 版本

当前版本为 2011 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/GenCode.hs")[`GenCode.hs`]（15K） \
Haskell 示例的完整代码。

#link("https://okmij.org/ftp/continuations/caml-gen/test_gen.ml")[`test_gen.ml`]（7K） \
OCaml 示例的完整代码。
