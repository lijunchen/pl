#import "../common.typ": *

= 作为定界 continuation 的 zipper <oleg-zipper-delimited>

#note[原文：#link("https://okmij.org/ftp/Haskell/Zipper1.lhs")[Zipper as a delimited continuation]，2005 年 4 月 27 日发布在 Haskell 邮件列表上；2009 年 8 月 26 日增补，2011 年 2 月改用 delimcc 库。索引页条目见 #link("https://okmij.org/ftp/continuations/zipper.html#traversable")[Zipper from any Traversable]（已收入本文集的《通用 zipper：遍历的上下文》）。]

4 月 13 日，Oktaviandi Hadi Nugraha 在本邮件列表上询问带两个焦点的 zipper。这是答复的第一部分，介绍回答问题所需的框架。

本文处理 zipper 的方式，与 Huet（JFP，1997）以及 Hinze 和 Jeuring（JFP，2001）大不相同。这里的 zipper 对所要遍历的数据结构是多态的；创建 zipper 的过程是通用的，完全不依赖于数据结构。不同的数据结构，或者同一抽象数据结构的不同实现，都可以使用同一种 zipper，以及同样的创建和操纵 zipper 的函数。zipper 的类型只依赖于遍历函数的接口（而不是实现！）。这样的 zipper 是遍历函数的导数，而不是数据结构本身的导数。

用 zipper 这种构造，可以替换复杂数据结构（例如树或者项）深处的某一项，而不作任何修改。得到的数据结构，会尽可能多地与旧结构共享组成部分。旧的数据结构仍然可用（如果以后想“撤销”操作，这就很方便）。zipper 本质上是指向数据结构内部的游标，它“可以更新”，却是纯函数式的。

zipper 又是具体化为数据结构的定界 continuation。在这篇帖子里，我们直接用定界 continuation 来导出 zipper。所用的定界 continuation 库是 delimcc，它既允许单个提示符，也允许多个提示符。

```haskell
-- Haskell98!
module Zipper1 where

-- 导入 delimcc，见
-- http://okmij.org/ftp/continuations/implementations.html#CC-monads
import CCExc
-- import CCCxce  -- 用它也行

import Control.Monad.Identity
import Control.Monad.Trans
```

== 从遍历函数开始

导出 zipper，要从项的遍历函数开始。遍历函数有多好、多强大，zipper 就有多好、多强大。本文的例子，就用大家熟悉而喜爱的数据结构：

```haskell
data Term = Var String | A Term Term | L String Term
            deriving (Eq)
instance Show Term where
  show term = showt 0 term
   where showt _ (Var s)   = s
         showt p (A e1 e2) = paren (p > 10)
                              (showt 10 e1 ++ " " ++ showt 11 e2)
         showt p (L v e)   = paren (p > 0) ("L" ++ v ++ ". " ++ showt 0 e)
         paren True  s = "(" ++ s ++ ")"
         paren False s = s
```

遍历 lambda 项，这里选用下面的函数：

```haskell
data Direction = Down | DownRight | Up | Next deriving (Eq, Show)
traverse :: Monad m => (Term -> m (Maybe Term, Direction)) -> Term -> m Term
traverse tf term = do
  (term', direction) <- tf term
  let new_term = maybe term id term'
  let select Up t = return t
      select Next t@(Var _) = return t
      select dir t@(L v t1) | dir == Next || dir == Down = do
        t1' <- traverse tf t1
        return $ L v t1'
      select DownRight t@(A t1 t2) = do
        t2' <- traverse tf t2
        return $ A t1 t2'
      select dir t@(A t1 t2) | dir == Next || dir == Down = do
        t1' <- traverse tf t1
        t2' <- traverse tf t2
        return $ A t1' t2'
  select direction new_term
```

函数 `traverse` 接受遍历函数 `tf` 和 lambda 项，在 `tf` 的引导下，边走边#emph[更新]这个项。遍历函数接受当前的子项，应当返回一个序对。如果序对的第一分量是 `(Just t')`，就用 `t'` 替换当前的子项；第二分量是接下来的走向。走向 `Next` 表示按深度优先的次序继续；其他走向可以用来跳过项的某些部分，从而不必走遍整个项。这个函数写成单子式的（对任意的单子 `m`），这一点以后会用到。

［增补］我想，`Up`、`Down` 等本该取更好的名字。例如，从 `traverse` 的代码可以看出，`Up` 的意思是这个项处理完了，而 `Next` 和 `Down` 几乎是同义词。要移到子项的父项，几乎总得走两步 `Up`。大概我当时想象走向，依据的不是终点，而是起点：从当前的项出发往哪里去，要不要遍历它的子项。本文最后给出另一种步子走向的选择。

下面的项是本文一直要用的例子：

```haskell
-- P 数 p2
term1 = L "f" (L "x" (A (A f (L "f" (A f (L "f" (L "x" x)))))
                        (A (A f (L "f" (L "x" x))) x)))
 where [f,x] = map Var ["f","x"]
```

第一个测试只是遍历整个项，不作改动，返回这个项（的副本）：

```haskell
testt1 = runIdentity (traverse (\term -> return (Nothing,Next)) term1)

-- *Zipper1> testt1 == term1
-- True
```

为了确信真的遍历了这个项，可以打印出遇到的所有子项：

```haskell
testt2 = traverse tf term1
    where tf term = print term >> return (Nothing,Next)
```

这一次，`traverse` 实例化到 IO 单子。遍历时可以跳过项的某些部分：

```haskell
testt3 = traverse tf term1
    where
    tf term@(A (Var "f") _)  = do
                               print "cutting" >> print term
                               return (Nothing,Up)
    tf term = print term >> return (Nothing,Next)
```

也可以修改项

```haskell
testt4 = runIdentity (traverse tf term1)
    where tf (L "x" (Var "x")) = return (Just (L "y" (Var "y")),Next)
          tf _ = return (Nothing,Next)
```

它的确返回 `term1`，其中 `(L "x" (Var "x"))` 的所有出现都替换成了 `(L "y" (Var "y"))`。

== 引入 zipper

现在可以引入 zipper 了：

```haskell
data Zipper m term dir =
    Zipper term ((Maybe term, dir) -> CCW m (Zipper m term dir))
  | ZipDone term
```

遍历所用的单子，是把 delimcc 的 `CC` 变换器应用于基单子 `m`。提示符风味（flavor）用的是 `PS`。这种风味只有一个提示符，绑定到全局变量 `ps`，答案类型固定为 `Zipper m term dir`（这个答案类型是递归的）。

```haskell
type CCM m term dir a = CC (PS (Zipper m term dir)) m a
type CCW m w = CC (PS w) m w
```

`Zipper` 的确对所要遍历的项是多态的（对源单子 `m` 也是如此）。只要数据结构能用类似 `traverse` 的函数来遍历，这个 `Zipper` 就能原封不动地用于#emph[任何]这样的数据结构。

创建 zipper 也同样通用：

```haskell
zip'term :: (Monad m) =>
  ((term -> CCM m term dir (Maybe term, dir)) -> term -> CCM m term dir term)
  -> term -> CCW m (Zipper m term dir)
zip'term trav term = pushPrompt ps (trav tf term >>= return . ZipDone)
    where tf term = shift0P ps (\k -> return (Zipper term k))
```

`Zipper` 及其创建函数，都既不依赖于项的表示，也不依赖于遍历策略。关于数据结构及其遍历的全部信息，都封装在单独一个函数 `trav` 中。

现在可以逐个子项地查看 `term1`，用的是游标（即 zipper），而不是枚举器（即 `traverse`）：

```haskell
zip'through (ZipDone term) = liftIO (print "Done" >> print term)
zip'through (Zipper term k) = do
  liftIO $ print term
  k (Nothing,Next) >>= zip'through
tz1 :: IO ()
tz1 = runCC $ zip'term traverse term1 >>= zip'through
```

这实际上是把遍历项的操作“颠倒”了过来。有了游标，从遍历的一步到下一步，就可以保持任意的状态。

== 更新

zipper 所提供的游标是可以更新的。我们可以下降（或者说走）到所要的节点，替换它，然后把结果拉上拉链，得到更新后的项：

```haskell
zip'move dir (Zipper term k) =
  liftIO (print dir >> print term) >> k (Nothing,dir)

zip'upr (Zipper term k) nt = do
  liftIO (print term >> print "replacing with" >> print nt)
  k (Just nt,Up)
zip'all'the'way'up (ZipDone term) = return term
zip'all'the'way'up (Zipper term k) =
  k (Nothing,Up) >>= zip'all'the'way'up

tz2 :: IO ()
tz2 = runCC $ do
  z <- zip'term traverse term1
  z1 <- zip'move Next z
  z1 <- zip'move Next z1
  z2@(Zipper (A _ _) k) <- zip'move DownRight z1
  res <-  zip'upr z2 (A (Var "x") (Var "x")) >>= zip'all'the'way'up
  liftIO $ (print "Result" >> print res)
  --zip'through z1
```

```
*Zipper1> tz2
Next
Lf. Lx. f (Lf. f (Lf. Lx. x)) (f (Lf. Lx. x) x)
Next
Lx. f (Lf. f (Lf. Lx. x)) (f (Lf. Lx. x) x)
DownRight
f (Lf. f (Lf. Lx. x)) (f (Lf. Lx. x) x)
f (Lf. Lx. x) x
"replacing with"
x x
"Result"
Lf. Lx. f (Lf. f (Lf. Lx. x)) (x x)
```

在同一个数据结构上，可以得到任意多个游标。例如在 `tz2` 中，游标 `z1` 到最后仍然有效，仍然指向“第三个”子项；游标 `z2` 也有效。这些游标全都彼此隔离：用游标 `z2` 所作的更新，对游标 `z1` 是不可见的（去掉 `tz2` 最后一条语句的注释标记，就能看到这一点）。本质上，每个游标都在自己的事务中运行。在第二部分（已收入本文集的《带两个洞的 zipper，以及不同隔离级别的事务》），将讨论怎样构造能看见彼此更新的游标。与数据库的传统经验相反，对 zipper 来说，实现较低的隔离级别要比实现较高的难得多。

== 增补：另一种步子走向

现在为遍历的步子实现一种不同的约定。它不那么方便，却更直观，因为走到子项的父项只需要一步。这份增补缘起于与 Ron de Bruijn 的一次谈话，他指出，最初的 `traverse` 中的遍历走向不直观，特别是，要真正到达子项的父项，需要不止一步 `Up`。

```haskell
data Direction1 = FirstKid | RightKid | Parent deriving (Eq, Show)
```

现在，走一步 `Parent` 就到达子项的父项。我们还理清了到达复合项的第一个子项和最后一个子项的步子的名称。

```haskell
traverse1 :: (Monad m) =>
             (Term -> m (Maybe Term, Direction1)) -> Term -> m Term
traverse1 tf term = loop term
 where
 loop term = do
      (term', direction) <- tf term
      let new_term = maybe term id term'
      let select Parent t = return t
          select dir t@(L v t1) | dir == FirstKid || dir == RightKid = do
             t1' <- loop t1
             loop $ L v t1'
          select RightKid t@(A t1 t2) = do
             t2' <- loop t2
             loop $ A t1 t2'
          select FirstKid t@(A t1 t2) = do
             t1' <- loop t1
             loop $ A t1' t2
      select direction new_term
```

zipper 的函数保持原样，丝毫不变。下面的例子演示怎样完整地遍历样例项 `(L "x" (A (Var "a") (Var "b")))`：

```haskell
tz3 :: IO ()
tz3 = runCC $ do
  z <- zip'term traverse1 (L "x" (A (Var "a") (Var "b")))
  z <- zip'move FirstKid z
  z <- zip'move FirstKid z
  z <- zip'move Parent z
  z <- zip'move RightKid z
  z <- zip'move Parent z
  z <- zip'move Parent z
  ZipDone term <- zip'move Parent z
  liftIO $ print "Done:"
  liftIO $ print term
```

```
FirstKid
Lx. a b
FirstKid
a b
Parent
a
RightKid
a b
Parent
b
Parent
a b
Parent
Lx. a b
"Done:"
Lx. a b
```

新的 `traverse1` 或许更直观，却没有那么方便：不再有 `Next` 这一步。
