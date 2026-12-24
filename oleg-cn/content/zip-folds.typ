#import "../common.typ": *

= 怎样把 fold 拉链式地合并：一个 fold 变换器库 <oleg-zip-folds>

#note[原文：#link("https://okmij.org/ftp/Haskell/zip-folds.lhs")[How to zip folds: A library of fold transformers]，2005 年 10 月 11 日发布在 Haskell 邮件列表上，2008 年 6 月 16 日更新。索引页条目见 #link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds: A library of fold transformers (streams)]（已收入本文集的《流与增量处理》）。]

我们说明怎样把两个 fold “逐元素”地合并成另一个 fold。此外，还给出一个（可能无穷的）“列表”的库，其中的列表用 fold（又名流，又名基于成功—失败 continuation 的生成器）来表示。标准 Prelude 中的 `map` 和 `take` 等函数变换的是列表，而我们变换的是 fold。我们实现一系列逐渐复杂的变换器：从 `map`、`filter`、`takeWhile` 到 `take`，再到 `drop` 和 `dropWhile`，最后是 `zip` 和 `zipWith`。标准的列表 API 也提供了。

需要强调的是，我们从不把流转换成列表，因此从不使用递归，也不使用递归类型。所有的迭代处理都由 fold 本身来驱动。

`zip` 的实现也解决了“并行循环”的问题。可以把 fold 看作带累积的循环。嵌套循环很容易表示成嵌套的 fold；而要把并行循环表示成 fold，就是个难题，本文末尾给出答案。

这个库是受了 Greg Buchholz 发在 Haskell-Cafe 邮件列表上的帖子的启发，意在回答那篇帖子末尾提出的未决问题：

#link("http://www.haskell.org/pipermail/haskell-cafe/2005-October/011575.html")

本文是完整的文学式 Haskell 代码。

```haskell
{-# LANGUAGE Rank2Types #-}
module Folds where
```

== 用 fold 表示列表

首先定义用 fold 表示的列表：

```haskell
newtype FR a = FR (forall ans. (a -> ans -> ans) -> ans -> ans)
unFR (FR x) = x
```

它具有 2 阶类型。定义它的等式是：如果 `flst` 是类型 `FR a` 的值，那么

```haskell
unFR flst f z = z 如果 flst 表示空列表
unFR flst f z = f e (unFR flst' f z)
                如果 flst 表示头部为 e 的列表，
                而 flst' 表示该列表的其余部分
```

从另一个角度看，可以把 `unFR flst` 看作#emph[流]，它接受两个参数：类型为 `a -> ans -> ans` 的成功 continuation，以及类型为 `ans` 的失败 continuation。这就是列表在（非简单类型的）lambda 演算中的编码。LogicT 论文详细讨论了这类类型，并说明怎样求出那个“列表的其余部分” `flst'`。单中杰在 ICFP05 上报告的幻灯片，指出了这方面更多的相关工作。

不过，我们在这里要做的是 `drop`、`take`、`dropWhile` 等等。我们的函数接受流，返回类型为 `FR a` 的另一个流，它表示截断、过滤等之后的源流。

定义两个样例流，一个有限，一个无限：

```haskell
stream1 :: FR Char
stream1 = FR (\f unit -> foldr f unit ['a'..'i'])
stream2 :: FR Int
stream2 = FR (\f unit -> foldr f unit [1..])
```

也可以把整数看作流（由它的所有前驱组成，直到零为止）：

```haskell
nstream :: (Ord a, Enum a, Num a) => a -> FR a
nstream n = FR (fold_num n)
 where fold_num n f unit | n <= 0 = unit
       fold_num n f unit = let n' = pred n in f n' (fold_num n' f unit)
```

内部函数 `fold_num` 是原始递归的。它也不妨像 `foldr` 那样作为原语。

再定义显示流的方法。只有在这里，才把 `FR a` 转换成列表，以便更容易显示它。

```haskell
instance Show a => Show (FR a) where
  show l = show $ unFR l (:) []

*Folds> show stream1
"\"abcdefghi\""
*Folds> show (nstream 5)
"[4,3,2,1,0]"
```

== 列表的原始操作

先实现列表的原始操作，即构造子和析构子：

```haskell
scons :: a -> FR a -> FR a
scons x l = FR(\f z -> f x (unFR l f z))

sempty :: FR a
sempty = FR (\f z -> z)

snull :: FR a -> Bool
snull l = unFR l (\a z -> False) True

shead :: FR a -> Maybe a
shead l = unFR l (\a z -> Just a) Nothing

stail :: FR a -> FR a
stail = sdrop 1                       -- 见下文
```

与 `Data.List` 中的相应函数不同，函数 `shead` 和 `stail` 是全函数。函数 `shead` 的结果类型是 `Maybe`，列表为空时返回 `Nothing`；`stail` 应用于空列表时返回空列表。函数 `sdrop` 的定义见下文。下面是另一个流：

```haskell
stream3 = True `scons` (False `scons` sempty)

*Folds> show stream3
"[True,False]"
*Folds> shead stream3
Just True
*Folds> shead (stail stream3)
Just False
*Folds> shead (stail (stail stream3))
Nothing
*Folds> snull stream3
False
*Folds> snull (stail (stail stream3))
True
```

我们已经支持列表的最小 API（cons、empty、null、head、tail），任务就算完成了。然而，只用这些操作来作任何不平凡的列表处理，都要涉及显式的递归，而这正是我们想避免的。在 Haskell 中，一般不可能静态地把递归定义限制为原始递归。如果避开显式的递归，只依靠 `FR a`，并相信相应的流是良基的，列表处理操作就必定终止。因此，可以把 `FR a` 看作受限制的、“好的”递归形式（是归纳还是余归纳，取决于流）。所以，写列表处理操作时，应当尽量使用 `FR a` 中隐含的 fold，而不用 `shead` 和 `stail`。诚然，有些列表处理操作（不是原始递归的）不借助额外的递归，就无法用 `FR a` 来表达，这时 `shead` 和 `stail` 就有用了。还有一些情形，直接使用 `FR a` 显得相当别扭，这时下面的派生函数 `sdrop`、`szipWith` 等可以帮上忙。最后我们将说明，就连穿插分隔符、计算 Fibonacci 数这些更有意思的列表处理任务，也能用 fold #emph[简单地]表达。

== map、filter 和 takeWhile

`map` 函数轻而易举：

```haskell
smap :: (a->b) -> FR a -> FR b

smap f l = FR(\g -> unFR l (g . f))
```

它也可以写作

```haskell
smap f l = FR((unFR l) . (flip (.) f))
```

例如，

```haskell
test1 = show $ smap succ stream1
```

接下来是 `filter` 函数：

```haskell
sfilter :: (a -> Bool) -> FR a -> FR a
sfilter p l = FR(\f -> unFR l (\e r -> if p e then f e r else r))

test2 = sfilter (not . (`elem` "ch")) stream1
```

函数 `takeWhile` 也相当直截了当

```haskell
stakeWhile :: (a -> Bool) -> FR a -> FR a
stakeWhile p l = FR(\f z -> unFR l (\e r -> if p e then f e r else z) z)

test3  = stakeWhile (< 'z') stream1
test3' = stakeWhile (< 10) stream2
```

可以看到，`stakeWhile` 完全适用于无限的流。

== take、drop 和 dropWhile

函数 `take`、`drop` 和 `dropWhile` 要复杂一些。

```haskell
stake :: (Ord n, Num n) => n -> FR a -> FR a
stake n l = FR(\f z ->
       unFR l (\e r n -> if n <= 0 then z else f e (r (n-1))) (const z) n)

test4    = stake 20 stream1
test4'   = stake 5 stream1
test4''  = stake 11 stream2
test4''' = (stake 11 . smap (^2)) stream2
```

函数 `sdrop` 显露出主要的缺陷：在流的其余部分，始终甩不掉 `(<=0)` 这个测试。在这种情形下，`control` 这样的定界 continuation 运算符能帮上忙，但也只在有限的场合。

```haskell
sdrop :: (Ord n, Num n) => n -> FR a -> FR a
sdrop n l = FR(\f z ->
       unFR l (\e r n -> if n <= 0 then f e (r n) else r (n-1)) (const z) n)

test5    = sdrop 20 stream1
test5'   = sdrop 5 stream1
test5''  = stake 5 $ sdrop 11 stream2
```

函数 `dropWhile` 就变得直截了当了

```haskell
sdropWhile :: (a -> Bool) -> FR a -> FR a
sdropWhile p l = FR(\f z ->
       unFR l (\e r done ->
         if done then f e (r done)
            else if p e then r done else f e (r True)) (const z) False)

test6   = sdropWhile (< 'z') stream1
test6'  = sdropWhile (< 'd') stream1
test6'' = stake 5 $ sdropWhile (< 10) stream2
```

== zip

`zip` 函数也许显得复杂。不过，只要想到我们已经有了 `stake` 和 `sdrop`（因此能把 FR 流“拆成”头元素 `stake 1` 和其余部分 `sdrop 1`），`szipWith` 的代码就轻而易举了：

```haskell
szipWith :: (a->b->c) -> FR a -> FR b -> FR c
szipWith t l1 l2 =
  FR(\f z ->
       unFR l1 (\e1 r r2 ->
        unFR r2 (\e2 _ -> f (t e1 e2) (r (sdrop 1 r2))) z) (const z) l2)
```

```haskell
szip :: FR a -> FR b -> FR (a,b)
szip = szipWith (,)
```

`szipWith` 的代码不是递归的，也不需要递归类型。仔细看看这段代码：乍一看，它像是嵌套的 fold（“嵌套循环”）；可是接着就会看到，内层的表达式操作的是越来越短的列表 `l2`。也就是说，`l2` 的“尾部”成了外层 fold（由 `l1` 表示）的“种子”。

`szipWith` 的代码表明，`unFR l1` 把 `ans` 实例化为 `l2` 的类型，即类型 `FR` 本身。这里确实有非直谓性：`FR` 中量化的类型变量，可以实例化为 `FR` 所定义的那个类型。因此，`FR` 的高秩类型不是锦上添花，也不只是为了安全，而是必不可少。之所以必不可少，是由于一个一般的事实：Church 数的前驱（也就是“尾部”）无法在简单类型 lambda 演算中表达。

很容易证明，对所有有限的流，函数 `szip` 的确与 `zip` 相当。对无限的流，证明还需要更细致的论述。

```haskell
test81 = szip stream1 stream1
test82 = szip stream1 stream2
test83 = szip stream2 stream1
test84 = stake 5 $ szip stream2 (sdrop 10 stream2)
```

正如人们会料到的（或者料不到的），这些测试给出了正确的结果

```
*Folds> test83
[(1,'a'),(2,'b'),(3,'c'),(4,'d'),(5,'e'),(6,'f'),(7,'g'),(8,'h'),(9,'i')]
*Folds> test84
[(1,11),(2,12),(3,13),(4,14),(5,15)]
```

== 为什么要避免 Y

Simon Peyton-Jones 在 2005 年 10 月 28 日发到 Haskell 邮件列表的后续帖子中指出：“John Launchbury 等人有一篇关于超函数（hyper-function）的论文，也处理了 zip 的问题。”

#link("http://citeseer.ist.psu.edu/krstic01hyperfunctions.html")

但是，超函数蕴涵着不动点运算符，而我特别想避免任何形式的 Y！理由有几个：

- 在纯的情形下，就没有什么要证明的了。总能把 FR 列表转换成普通的 Haskell 列表（即余归纳的列表），再转换回来。这是同构，因此 FR 列表的库不过是 Haskell 列表库的平凡推论。可是，一旦摒弃 Y，就再也不能把 Haskell 列表转换成 FR 列表，同构也就破坏了。顺便说一句，如果所有操作都在某个单子 `m` 中进行，而这个单子是严格的，FR 列表与 Haskell 列表之间的同构也不再成立。
- 以构造的方式看看怎样建立羽翼丰满的（FR）列表库，而又避免一般递归，让 FR 列表成为迭代的唯一驱动者，这会很有意思。
- 与上一点有关：怎样建立不用 Y、不用递归类型的列表库。我们只需要高秩类型。

`zip` 函数特别有意思，因为它与“并行循环”有关。在一般的回溯计算中，或者在用定界 continuation 为“列表”建模的直接风格的回溯计算中，它就更有意思了。

== 两个例子

下面两个例子，是受 Neelakantan Krishnaswami 2008 年 6 月 12 日发在 Lambda the Ultimate 上的帖子启发而写的。

给定字符串的列表，我们希望在其间穿插 `", "`，再把结果连接起来。用 SML 可以把这个函数写成

```sml
fun concat [] = ""
  | concat [x] = x
  | concat (x :: xs) = x ^ ", " ^ (concat xs)
```

它有两种基本情形（空列表和单元素列表）。用 fold 来表达这个函数，似乎很别扭。其实不然，因为其中的归纳相当明显。

```haskell
concat_with_commas l =
   case h of
     Nothing -> ""
     Just x | snull t -> x
     Just x -> x ++ unFR t (\e seed -> ", " ++ e ++ seed) ""
 where h = shead l
       t = stail l
```

```haskell
*Folds> concat_with_commas sempty
""
*Folds> concat_with_commas ("s1" `scons` sempty)
"s1"
*Folds> concat_with_commas ("s1" `scons` ("s2" `scons` ("abc" `scons` sempty)))
"s1, s2, abc"
```

第二个例子是 Fibonacci 数

```sml
fun fib 0 = 1
  | fib 1 = 1
  | fib n + 2 = (fib n) + (fib (n + 1))
```

它两次递归地调用自己。不过，这里的归纳仍然一目了然，因此简单的一阶 fold 就够了。

```haskell
sfib :: FR Integer -> Integer
sfib l = fst (unFR l (\_ (a,b) -> (a+b,a)) (1,0))
```

```haskell
*Folds> sfib (nstream 0)
1
*Folds> sfib (nstream 1)
1
*Folds> sfib (nstream 2)
2
*Folds> sfib (nstream 3)
3
*Folds> sfib (nstream 4)
5
*Folds> sfib (nstream 5)
8
*Folds> sfib (nstream 8)
34
```
