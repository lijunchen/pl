#import "../common.typ": *

= 带两个洞的 zipper，以及不同隔离级别的事务 <oleg-zipper-transactions>

#note[原文：#link("https://okmij.org/ftp/Haskell/Zipper2.lhs")[Two-hole zippers and transactions of various isolation modes]，2005 年 5 月 10 日发布在 Haskell 邮件列表上，2011 年 2 月改用 delimcc 库。本文是《作为定界 continuation 的 zipper》的续篇。索引页条目见 #link("https://okmij.org/ftp/continuations/zipper.html#zipper2")[Zippers with several holes]（已收入本文集的《通用 zipper：遍历的上下文》）。]

关于带两个洞的 zipper，这一部分讨论 zipper 与不同隔离级别的（数据库）事务的关系。这里的枚举器和相应的 zipper 可以边枚举边更新，最大限度地保持共享，还能走遍带有向环的项。用 zipper 能把（顺序的）映射转换成折叠。

== 两个洞是什么意思？

首先需要确定，带两个洞的 zipper，即指向同一数据结构内部的两个能更新的游标，究竟是什么意思。下面是几种说得通的语义：

+ 先用一个 zipper 遍历并更新数据结构；完成之后，在结果上“打开”另一个游标，再作一次带更新的遍历。
+ 把项当作每个子项都可变来处理。每个游标都可以走到任何子项，并修改它。
+ 两个游标实质上操作同一数据结构的两份独立副本。一个游标的移动和更新，对另一个没有影响。这种语义是完全隔离，把数据结构处理得#emph[仿佛]存在两份独立的副本，第一部分已经实现了。这里提到它，只是为了完整：我们通常不希望数据分叉成不同的版本，因此两个带更新的遍历之间需要有某种相互作用。

语义 1 对应于所谓的可串行化隔离级别，两个事务实质上是先后运行的。这里的难题在于，既要允许两个事务并行运行，又要保证可串行化的语义。

语义 2 对应于所谓的“脏读”（ANSI 的“未提交读”）隔离级别，也就是完全不隔离。一个事务所作的更新，其他事务立刻就能看见。

两者之间还有居中的级别。在“已提交读”中，一个事务所作的更新，要到它提交之后，其他事务才能看见。在“可重复读”中，只有在事务 1 尚未访问过的那部分结构中，事务 1 才会看见已提交的事务 2 所作的更新。也就是说，不能影响过去。

显然，可串行化隔离级别所允许的并发最少，哪怕要允许一点点并发都是难题。脏读级别所允许的并发最多，但往往会给程序员带来危险。的确，设想一下，如果用一个游标修改子项，又用另一个游标在根部把项截断，会发生什么？第一个游标该回到哪里去？数据库手册里充满了恐怖故事：一个事务想要修改的行，已被并发运行的另一个事务删除（见 PostgreSQL 8.0 的文档，第 12.2 节，特别是第 12.4 节）。

== 用 zipper 实现隔离级别

zipper 其实能支持所有这些隔离级别，甚至粒度还可以更细，即支持子事务。的确可以把项遍历得#emph[仿佛]所有子项都可变，尽管没有一个真的可变。既可以用“推送”模式，即一个游标把自己的更新广播给其他游标，也可以用拉取模式。游标可以选择在自己任意选定的检查点，广播积累起来的更新（而不是每作一次更新就广播一次）。游标可以查看另一个游标所作的更新，也许忽略其中一些，或者换个次序，在自己的更新之后再应用。这里多少有些不加区分地使用 zipper、游标和事务这几个术语，理由是，通过 zipper 所作的任何更新都可以“即时”撤销。只要记住 zipper 在开始时或别的合适时刻的值，就能立刻回到那个时刻的数据状态。此外，有了定界 continuation，就能把单线程的系统看作协作式多线程的系统。

有些数据库管理系统的实现，确实与 zipper 式的遍历有相似之处。例如，在 Illustra（PostgreSQL 的一个更富有却短命的兄弟）中，更新是函数式的，而不是破坏性的。旧版本的数据会保留下来，以便实现隔离级别、回滚和时间旅行。不过，垃圾回收（即 vacuum）不是自动的。

和以前一样，所有的 zipper 对数据结构都是通用的：推导不依赖于所涉及的项的数据构造子。此外，能处理的项不限于树，可以是带有向环的一般的图。

设计空间相当大，没有希望在这篇帖子里全都讲到。因此，本文给出作为所有 zipper 基础的、带更新的遍历函数，以及一个笨 zipper，再在它上面构造更聪明的单洞和双洞 zipper。本文的双洞 zipper 不算很好，但它最显式，也最容易解释（何况这段代码写得最早，是几个星期以前写的）。其他帖子（如果有的话）将给出内建了智能的单洞 zipper，那时就能实现各种隔离级别的双洞 zipper，包括最难的那些。更聪明的 zipper 的确以不平凡的方式使用了多提示符的定界 continuation，让一个定界 continuation 捕获另一个的#emph[一部分]。

== 最大限度保持共享的遍历

底层的遍历函数有多好，zipper 就有多好。因此，先来改进项的枚举器，使它最大限度地保持共享。如果没有更新，遍历的结果就是原来的项本身，而不是它的副本；而且，对每个子项也是如此。新的遍历函数允许按先序、中序或后序来操作子项。更重要的是，有了它，实际上能为项张成一棵“典范”生成树，无歧义地标识每个节点。（子）项上不要求有相等判断。

```haskell
-- Haskell98!
module Zipper2 where

-- 导入 delimcc，见
-- http://okmij.org/ftp/continuations/implementations.html#CC-monads
import CCExc
-- import CCCxce  -- 用它也行

import Control.Monad.Identity
import Control.Monad.Trans
```

所用的项与第一部分相同：

```haskell
data Term = Var String | A Term Term | L String Term
data Direction = Down | DownRight | Up | Next deriving (Eq, Show)
```

也可以不用走向 `Down` 和 `DownRight`，而定义单独一个走向 `Down Int`，其中 `Down 0` 表示下降到第一个子项，`Down 1` 表示下降到第二个子项，依此类推。走向 `Next` 表示按“自然的”（深度优先）次序继续。

下面的函数在任意单子中对 `term` 作带更新的遍历。用户提供的函数 `tf` 接受当前的项，以及当前的项是沿哪个走向到达的；这个走向绝不会是 `Next`。对复合项，`tf` 通常会受到多次调用：一次的走向是 `Down` 或 `DownRight`（首次下降到这个项时），另有一次或多次的走向是 `Up`（走完它的每个子项之后）。函数 `tf` 返回序对，由 `Maybe newTerm` 和新的 `Direction` 组成。`newTerm` 替换当前的项；新的 `Direction` 告知随后往哪里走。

```haskell
traverse :: (Monad m) =>
          (Direction -> Term -> m (Maybe Term, Direction)) -> Term -> m Term
traverse tf term = traverse' id Down term >>= maybeM term id
  where
  traverse' next_dir init_dir term = do
    (term', direction) <- tf init_dir term
    let new_term = maybe term id term'
    select (next_dir direction) new_term >>= maybeM term' Just
  select Up t = return Nothing
  select Next t@(Var _) = return Nothing
  select dir t@(L v t1) | dir == Next || dir == Down = do
    t' <- traverse' id Down t1 >>= (return . fmap (L v))
    traverse' (next Up) Up (maybe t id t') >>= maybeM t' Just
  select DownRight t@(A t1 t2) = do
    t' <- traverse' id DownRight t2 >>= (return . fmap (\t2'->(A t1 t2')))
    traverse' (next Up) Up (maybe t id t') >>= maybeM t' Just
  select dir t@(A t1 t2) | dir == Next || dir == Down = do
      t' <- traverse' id Down t1 >>= (return . fmap (\t1'->(A t1' t2)))
      traverse' (next DownRight) Up (maybe t id t') >>= maybeM t' Just

  next next_dir dir = if dir == Next then next_dir else dir
  maybeM onn onj v = return $ maybe onn onj v
```

假设下降到项 `A t1 t2`，`tf` 没有修改它；随后遍历 `t1` 和 `t2`，同样没有更新；再次检查 `A t1 t2`，仍然不作任何修改。那么结果就是原来的子项 `A t1 t2` 本身，而不是它的副本。如果 `tf` 的确返回新的项，就必须重建一些子项，但只限于必要的最小范围。新的项会尽可能多地与原来的项共享。

样例项有两个，一个是 P 数 p2，即 `term1`，打印出来是

```
\f.\x.((f \f.(f \f.\x.x)) ((f \f.\x.x) x))
```

另一个是在深度和广度上都无限伸展的树：

```haskell
term2 = L "f" (A (A f (A term2 f)) (A term2 f)) where f = Var "f"
```

如果用 lambda 演算来解释，这个项满足等式

```haskell
term2 f = f (term2 f) (term2 f)
```

因此它是某种“宽的” Y 组合子，其递归用共享来实现。最好不要打印 `term2`。

可以在 `Identity` 单子中遍历 `term1`

```haskell
testt1 = runIdentity (traverse (\_ term -> return (Nothing,Next)) term1)
```

也可以在 IO 单子中遍历，这样能打印出遇到的子项，更能说明问题：

```haskell
testt2 = traverse tf term1
    where tf dir term = do print dir; print term; return (Nothing,Next)
```

还可以修改项：

```haskell
testt4 = runIdentity (traverse tf term1)
    where tf _ (L "x" (Var "x")) = return (Just (L "y" (Var "y")),Up)
          tf _ _ = return (Nothing,Next)
```

结果是 `term1`，其中 `\x.x` 的所有出现都替换成了 `\y.y`。

== 单洞 zipper

无限的 `term2` 更难遍历（还要避免陷入循环）。zipper 对此要合适得多。一般说来，`traverse` 这样的枚举器更适合与上下文无关的批量变换，而 zipper 更适合少量的、与上下文高度相关的更新。

zipper 是指向数据结构内部的、能更新的游标：

```haskell
data Zipper m term dir =
    Zipper dir term ((Maybe term, dir) -> CCW m (Zipper m term dir))
  | ZipDone term
```

遍历所用的单子，是把 delimcc 的 `CC` 变换器应用于基单子 `m`。这里使用提示符风味 `PS`。这种风味只有一个提示符，绑定到全局变量 `ps`，答案类型固定为 `Zipper m term dir`（这个答案类型是递归的）。

```haskell
type CCM m term dir a = CC (PS (Zipper m term dir)) m a
type CCW m w = CC (PS w) m w
```

`ZipDone` 这个选择表示“文件结束”。与第一部分一样，`Zipper` 是递归数据类型，表示遍历的定界 continuation。与 Gérard Huet 的 zipper 不同，这个 zipper 对项和遍历的走向都是完全多态的。它是遍历函数的导数，而不是数据结构本身的导数：

```haskell
zip'term :: (Monad m) =>
  ((dir -> term -> CCM m term dir (Maybe term, dir))
        -> term -> CCM m term dir term)
  -> term -> CCW m (Zipper m term dir)
zip'term trav term = pushPrompt ps (trav tf term >>= return . ZipDone)
    where tf dir term = shift0P ps (\k -> return (Zipper dir term k))
```

用 zipper 来作完整的遍历，打印出子项：

```haskell
lprint x = liftIO $ print x

zip'through (ZipDone term) = lprint "Done" >> lprint term
zip'through (Zipper dir term k) = do
  lprint dir; lprint term
  nz <- k (Nothing,Next)
  zip'through nz

tz1 :: IO ()
tz1 = runCC $ zip'term traverse term1 >>= zip'through
```

不过，带更新的部分遍历更能说明问题。`term2` 是个特别好的例子，因为对它作完整的遍历是不现实的。

```haskell
tz3 :: IO ()
tz3 = runCC $ do
  zipper <- zip'term traverse term2
  let max_depth = 5
  t <- traverse_replace max_depth zipper 0
  lprint "Final"; lprint t
 where
  traverse_replace max_depth (Zipper dir term k) depth = do
    let new_depth = update_depth dir depth
    let loop z = traverse_replace max_depth z new_depth
    if new_depth <= max_depth then k (Nothing, Next) >>= loop
      else case term of
       L "f" _ -> k (Just (L "f" (Var "f")),Up) >>= loop
       _       -> k (Nothing, Next) >>= loop
  traverse_replace max_depth (ZipDone term) depth = return term

  update_depth Up = (+ (-1))
  update_depth _  = (+ 1)
```

测试 `tz3` 在深度 5 处截断 `term2`，也就是说，凡出现在 5 层以下的 `\f.某某` 形式，都只用 `\f.f` 来代替。结果

```
\f.((f (\f.((f (\f.f f)) (\f.f f)) f)) (\f.((f (\f.f f)) (\f.f f)) f))
```

是一个有限的项，是“部分展开”的结果。这就是与上下文高度相关的更新的例子：必须跟踪上下文（子项的深度），而且只更新出现在特定深度的特定子项。

== 把映射转换成折叠

例子 `tz3`，尤其是其中的函数 `traverse_replace`，说明怎样用 zipper 来实现数据结构上的折叠。遍历的状态，即当前的深度，显式地携带着。相反，原来的枚举器 `traverse` #emph[不]允许函数 `tf` 在各次调用之间传递任何状态。看来，zipper 能把映射转换成折叠！这似乎是个悖论，因为映射毕竟是可以并行求值的。其实，只有特定的一种映射才能转换成折叠，即单子式的（又叫顺序的，或者串行的）映射。在这样的映射中，本来就有状态从映射函数的一次调用传到下一次。这个状态就是“栈”，它是每个函数的隐含参数。有了定界 continuation，这个贯穿始终的参数就变得显式，可以把自己的状态搭载上去。

== 跟踪路径

当前在项中的位置，就是这种状态的一个例子。记下 `tf` 的参数 `dir` 的值，用来计算当前节点的路径，即从根到当前节点的一串 `Down` 或 `DownRight` 走步。

定义“高阶” zipper：

```haskell
data ZipperD m term dir = ZD{ zd_z:: Zipper m term dir,
                              zd_path :: [dir] }
zd_term ZD{ zd_z = Zipper _ term _ } = term
zd_dir  ZD{ zd_z = Zipper dir _ _ }  = dir

type MoveZipperD m term dir =
 ZipperD m term dir -> CCM m term dir (ZipperD m term dir)
```

构造它的函数：

```haskell
zipd'term enumerator term =
  zip'term enumerator term >>= (\z -> return $ ZD z [])
```

以及移动和更新游标，同时跟踪路径的函数：

```haskell
zipd'move :: Monad m =>
 Direction -> Maybe term -> MoveZipperD m term Direction
zipd'move dir nt ZD{zd_z = Zipper _ _ k, zd_path = path} = do
  z1 <- k (nt,dir)
  return $ case (z1,path) of
    (Zipper Up _ _,(_:rpath)) -> ZD z1 rpath
    (Zipper dir _ _,_)        -> ZD z1 (dir:path)
    (ZipDone _,[])            -> ZD z1 []
```

还有“文件结束”函数：

```haskell
zipd'result :: ZipperD m term dir -> Maybe term
zipd'result ZD{zd_z = ZipDone term} = Just term
zipd'result _ = Nothing
```

现在可以遍历项，在深度优先遍历的过程中打印到每个节点的路径。

```haskell
tz4 :: IO ()
tz4 = runCC $ do
  zd <- zipd'term traverse term1
  let loop zd = maybe (traverse zd) final (zipd'result zd)
      final term = do lprint "Finished"; lprint term
      traverse zd@ZD{zd_z = Zipper dir term _, zd_path = path} = do
          lprint $ (show dir) ++ "->" ++ (show path)
          lprint term
          zipd'move Next Nothing zd >>= loop
  loop zd
```

下面是 `tz4` 的一段输出：

```
"DownRight->[DownRight,Down,Down,Down]"
\f.(f \f.\x.x)
"Down->[Down,DownRight,Down,Down,Down]"
(f \f.\x.x)
"Down->[Down,Down,DownRight,Down,Down,Down]"
f
"Up->[Down,DownRight,Down,Down,Down]"
(f \f.\x.x)
"DownRight->[DownRight,Down,DownRight,Down,Down,Down]"
\f.\x.x
```

== 双洞 zipper

下一篇帖子将说明，怎样把积累路径的工作推进 zipper 本身。眼下，就用 `ZipperD` 来实现双洞 zipper。它不是最好的 zipper，但更显式，也更容易解释。这里的 `Zipper2` 是推送模式的 zipper，采用一种特定的隔离级别。它有两个游标。用游标 1 所作的更新，立即传播给游标 2；用游标 2 所作的更新，对游标 1 不可见。使用 `Zipper2` 的人，最好让游标 2 移动得比游标 1 慢：游标 1 能修改游标 2 的过去，从而造成时间悖论。

`Zipper2` 不过是一对 `ZipperD`：

```haskell
data Zipper2 m term dir = Zipper2 (ZipperD m term dir)
                                  (ZipperD m term dir)
type MoveZipper2 m term dir =
  Zipper2 m term dir -> CCM m term dir (Zipper2 m term dir)

make'zip2 term = do z1 <- zipd'term traverse term
                    z2 <- zipd'term traverse term
                    return $ Zipper2 z1 z2
```

我们知道，遍历同一数据结构的两个不同的 zipper 是完全隔离的。现在要打破隔离，让一个 zipper 看见另一个的更新。关键的洞见是，zipper 看得见自己的更新。因此，为了让 `z1` 把更新推送给 `z2`，游标 `z1` 从用户那里接到新的项之后，不仅更新自己的数据结构，还把 `z2` 移到与 `z1` 相应的位置，把更新推进去，再让 `z2` 回到原来的地方。如果 `z1` 修改的子项在 `z2` 的将来，这个做法就是安全的。积累路径是关键：每个游标始终知道自己在哪里，游标 `z1` 还知道 `z2` 在哪里。因此，`z1` 可以在树中任意移动 `z2`，只要最后把它放回原处。游标 `z1` 以最优的方式移动 `z2`，而不是按深度优先遍历的方式。这一切要成立，前提是用户把 `Zipper2` 当作抽象数据类型，比如说，不单独引用 `z1` 和 `z2`。后续的帖子将放宽这个要求，两个看似独立、独立创建的游标也能通信。

下面的代码实现了 `Zipper2` 这个简单的想法：

```haskell
zip2'move1 :: (MonadIO m) =>
  Maybe Term -> Direction -> MoveZipper2 m Term Direction
zip2'move1 Nothing dir (Zipper2 z1 z2) = do
  lprint $ "move z1, no updates, " ++ (show dir) ++ "; path " ++
           (show $ zd_path z1)
  lprint $ zd_term z1
  z1 <- zipd'move dir Nothing z1
  return $ Zipper2 z1 z2

zip2'move1 (Just nt) dir (Zipper2 z1 z2) =  do
  lprint $ "move z1, update, " ++ (show dir); lprint nt
  z2 <- update_z2 z1 z2 nt          -- z1 更新 z2，
  z1 <- zipd'move dir (Just nt) z1  -- 然后再更新自己
  return $ Zipper2 z1 z2

zip2'move2 nt dir (Zipper2 z1 z2) = do
  lprint $ "move z2 " ++ (show dir) ++ "; path " ++ (show $ zd_path z2)
  lprint $ zd_term z2
  z2 <- zipd'move dir nt z2
  return $ Zipper2 z1 z2

update_z2 :: Monad m =>
 ZipperD m Term Direction -> ZipperD m Term Direction -> Term
 -> CCM m Term Direction (ZipperD m Term Direction)
update_z2 z1 z2 nt =
  move_to_path target_path z2 >>=
  zipd'move Up (Just nt)      >>=
  move_to_path orig_path      >>=
  restore_state (zd_dir z2)
 where orig_path = zd_path z2 ; target_path = zd_path z1

move_to_path :: Monad m => [Direction] -> MoveZipperD m term Direction
move_to_path target_path z =
  if target_path == zd_path z then return z
  else if lsp > ltp then zipd'move Up Nothing z >>= move_to_path target_path
  else if lsp < ltp then zipd'move (head target_path) Nothing z >>=
                         move_to_path target_path
  else if lsp == ltp && not (head sp == head target_path) then
    zipd'move Up Nothing z >>=
    move_to_path (tail target_path) >>=
    zipd'move (head target_path) Nothing
  else error $ "irreconcilable paths: " ++ (show sp) ++ " and "
               ++ (show target_path)
  where sp  = zd_path z
        lsp = length sp
        ltp = length target_path

restore_state :: Monad m => Direction -> MoveZipperD m Term Direction
restore_state dir z =
  case (dir, zd_dir z) of
    (Up,Up) -> return z
    (Up,_)  -> zipd'move Down Nothing z >>= zipd'move Up Nothing
    (_,Up)  -> do z <- zipd'move Up Nothing z
                  maybe (zipd'move dir Nothing z) (zipd'term traverse)
                        (zipd'result z)
    _       -> return z
```

只需要两个函数，就能一路走到底

```haskell
zip2'through1 zz@(Zipper2 z1 z2) | Just term <- zipd'result z1 =
    do lprint $ "Done1: " ++ (show term); return zz
zip2'through1 z = zip2'move1 Nothing Next z >>= zip2'through1

zip2'through2 zz@(Zipper2 z1 z2) | Just term <- zipd'result z2 =
    do lprint $ "Done2: " ++ (show term); return zz
zip2'through2 z = zip2'move2 Nothing Next z >>= zip2'through2
```

然后就可以演示一个例子：

```haskell
tt2 :: IO ()
tt2 = runCC (
  make'zip2 term1
   >>= zip2'move1 Nothing Next
   >>= zip2'move2 Nothing Next
   >>= zip2'move1 Nothing Next
   >>= zip2'move1 Nothing Next
   >>= zip2'move1 (Just (A (Var "y") (Var "y"))) Up
   >>= zip2'move2 Nothing Next
   >>= zip2'move2 Nothing Next
   >>= zip2'move2 Nothing Up
   >>= zip2'move2 Nothing Next
   >>= zip2'move2 (Just (A (Var "z") (Var "z"))) Up
   >>= zip2'through1 >>= zip2'through2
   >>  return ())
```

先用游标 1 走到一个子项并更新它，又用游标 2 走动并更新。游标 1 的最终结果是

```
\f.\x.((y y) ((f \f.\x.x) x))
```

而游标 2 的最终结果是

```
\f.\x.((y y) (z z))
```

游标 1 的结果只反映它自己的更新；游标 2 的结果则既反映游标 1 的更新，也反映游标 2 自己的更新。看上去，仿佛先用游标 1 更新了项，然后才用游标 2 更新。然而，打印出来的踪迹表明，更新确实可以说是并发进行的：先移动两个游标；用游标 1 作更新；用游标 2 走动，它已经看得见这个更新；再作一次更新；然后移动游标 1，它#emph[看不见]游标 2 的更新。

== 附录：为完整起见

```haskell
instance Show Term where
    showsPrec _ (Var v) = (v ++)
    showsPrec _ (L v body) = ("\\"++) . (v ++) . ("."++) .
                           (showsPrec 10 body)
    showsPrec _ (A t1 t2) = ("("++) . showsPrec 5 t1 . (" "++) .
                                    showsPrec 5 t2 . (")"++)

term1 = L "f" (L "x" (A (A f (L "f" (A f (L "f" (L "x" x)))))
                        (A (A f (L "f" (L "x" x))) x)))
       where [f,x] = map Var ["f","x"]
```
