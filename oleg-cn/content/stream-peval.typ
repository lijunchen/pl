#import "../common.typ": *

= 全的流处理器，以及在无穷多个无穷流上的量化 <oleg-stream-peval>

#note[原文：#link("https://okmij.org/ftp/Haskell/StreamPEval.lhs")[Total stream processors and quantification over infinite number of infinite streams]，2007 年 10 月 2 日。索引页条目见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#total-sp")[Total stream processors and their applications to all infinite streams]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）。]

Martín Escardó 最近有一篇文章，讨论全的可计算谓词在所有 Cantor 数上的可满足性。本文用显式的流和限定深度的深度优先搜索，来重新表述那篇文章。从这个不同的角度，也许更容易看出，为什么可满足性问题是可判定的。本文还说明怎样给流谓词加上透明的记忆化：#emph[不改变谓词的代码]，就能让谓词先应用于现有的部分数据，并产生剩余的谓词。对于稠密的谓词，我们的代码比 Martín Escardó 最精巧的代码大约快 9 倍。在报告不可满足时，我们的方法尤其快。

本文的完整代码见

#link("https://okmij.org/ftp/Haskell/StreamPEval.hs")

== 谜底

Martín Escardó 在最近的文章中写到，可以判定地检查全的可计算谓词在 Cantor 数上是否可满足。Cantor 数表示无穷的位串，即 `[0,1]` 之内的实数。

#link("http://math.andrej.com/2007/09/28/seemingly-impossible-functional-programs/")

Martín Escardó 的技术能#emph[在有限时间内]判断，给定的全的可计算谓词在所有可能的无穷位串上是否可满足。（Cantor 数的集合，其基数大于自然数集合的基数。）而且，对于#emph[稀疏]谓词（定义见下文），Martín Escardó 的技术非常快。

只要注意到所说的谓词必须是全的、可计算的，Martín Escardó 文章之谜就解开了。Cantor 数（即无穷位串）上的任何谓词 `p`，都可以表示为函数 `[Bit] -> Maybe Bool`。给定无穷位串的有限前缀，谓词要么返回 `True` 或 `False`，要么请求更长的前缀。我们假定所有的谓词都是单调的，即一旦谓词对某个前缀返回 `Just True` 或 `Just False`，对任何更长的前缀都会返回同样的结果。`p` 不可判定，有两种表现形式。第一，谓词可能根本不返回结果，因为它陷入循环，或者引发栈溢出之类的运行时错误。第二，谓词可能不断返回 `Nothing`，要求越来越长的前缀。全的可计算谓词没有上述任何一种毛病：给定一个前缀，它总能（在有限时间内）给出回答。而且，对每个这样的谓词都存在一个数 `N`，使得谓词对任何长度为 `N` 的前缀都返回 `Just True` 或 `Just False`。换句话说，给定越来越长的前缀，全的可计算谓词只会给出有限多次 `Nothing`。

于是就很清楚，我们能够检查全的可计算谓词在#emph[所有] Cantor 数上的可满足性，例如使用迭代加深策略。既然保证存在一个深度（前缀长度），使谓词返回 `True` 或 `False`，而且进一步增加深度也不会改变结果，这种策略就是完备的。

可惜，有些“显而易见”的谓词不属于全的可计算谓词。例如，两个 Cantor 数是否相等。从数学上说，我们能够判断任意两个 Cantor 数是相同还是不同；如果连对象都不能辨别，恐怕就很难建立任何数学理论。从计算上说，相等只是半可判定的。如果两个 Cantor 数不同，它们至少有一位不同，而这一位的下标是有限的，因此能在有限时间内检测出差别。而判断两个数（无穷的位流）相同，一般是不可计算的。更准确地说，论文

G. Rosu, Equality of streams is a Pi^0_2-Complete Problem, ICFP06

证明了，判定两个无穷（位）流是否相等，等价于停机问题#footnote[译注　论文标题说的是 $Pi_2^0$ 完全。它比停机问题（$Sigma_1^0$ 完全）还要难；“等价于停机问题”的说法并不准确。]。就 Martín Escardó 的文章而言，可以定义二元的相等谓词 `ceq` 和（一元的）谓词 `badp1`：

```haskell
ceq c1 c2 = foldr (\i r -> r && c1 i == c2 i) True [0..]
badp1 a = ceq (Zero # a) a
```

如果把这段代码加进 Martín Escardó 文章的代码，并用他的量词 `forsome` 来检查 `badp1` 的可满足性，即 `(forsome badp1)`，就会得到栈溢出错误。然而，从#emph[数学上]说，`badp1` 是可满足的，由全零位组成的无穷串所表示的 Cantor 数就满足它。我们遇到了不完备性：`badp1` 可满足是真的，但我们算不出来。

== 表示

Martín Escardó 原来的文章，把 Cantor 数表示为从位的下标到位值的函数。我们选择了不同的方法：一个有限的前缀，加上一个用来延长前缀的函数。有限前缀不用位的列表，而用有限映射（从位的下标到位值）来表示。

```haskell
data Bit = Zero | One deriving (Eq,Show)
type Prefix = M.IntMap Bit
data Cantor = Cantor Prefix (Prefix -> Cantor)
```

下面是一个 Cantor 数，即 1 和 0 交替出现的流。

```haskell
twothirds = twothirds1 0 M.empty
 where
 twothirds0 i pr = Cantor (M.insert i Zero pr) (twothirds1 (succ i))
 twothirds1 i pr = Cantor (M.insert i One pr)  (twothirds0 (succ i))
```

前面已经提到，Cantor 数上的函数接受有限的前缀，要么产生值，要么报告“失败”（因此类型是单子式的）：

```haskell
type CantorFN m a = Prefix -> m a
```

失败的意思是，给定的数据还不足以算出结果，因此应当用更长的前缀来调用函数。如果所说的单子是 `Maybe` 单子（用 `Nothing` 表示失败），就可以把函数对 Cantor 数的应用定义如下：

```haskell
capply1 :: CantorFN Maybe a -> Cantor -> a
capply1 f (Cantor pr next) = maybe (capply1 f (next pr)) id (f pr)
```

毫不夸张地说，我们喂给函数越来越长的前缀，直到函数成功并产生值为止。对于全的可计算函数，这个时刻迟早会到来。

可以定义 Cantor 数上的几个样例函数。为了更便于书写，我们假定，只要 `a` 属于 `Num`，`(m a)` 也属于 `Num`。我们还定义一个方法，从前缀中取出一位，取不到就失败。

```haskell
class Monad m => GetBit m where
    getbit :: Prefix -> Int -> m Natural
```

对于 `Maybe` 单子，有

```haskell
instance Num a => Num (Maybe a) where
    (+) = liftM2 (+)
    (-) = liftM2 (-)
    (*) = liftM2 (*)
    fromInteger = return . fromInteger

instance GetBit Maybe where
    getbit pr i = liftM coerce (M.lookup i pr)
```

Cantor 数上的第一个样例函数是

```haskell
proj i = \pr -> getbit pr i
```

它返回数的第 i 位。更复杂的是下面几个函数，它们最初是在 Martín Escardó 的文章中引入的。我们在注释中保留了原来的记法，以便对照他的记法与我们的记法。

```haskell
-- f, g, h :: Cantor -> Integer
f,g,h :: (GetBit m, Num (m Natural)) => CantorFN m Natural

-- f a = coerce(a(7 * coerce(a 4) +  4 * (coerce(a 7)) + 4))
f a = getbit a =<< (7 * (getbit a 4) +  4 * (getbit a 7) + 4)

-- g a = coerce(a(coerce(a 4) + 11 * (coerce(a 7))))
g a = getbit a =<< (getbit a 4 + 11 * (getbit a 7))

-- h a = if a 7 == Zero
--       then if a 4 == Zero then coerce(a  4) else coerce(a 11)
--       else if a 4 == One  then coerce(a 15) else coerce(a  8)

h a = ifm ((== 0) `liftM` getbit a 7)
          (ifm ((== 0) `liftM` getbit a 4) (getbit a 4) (getbit a 11))
          (ifm ((== 1) `liftM` getbit a 4) (getbit a 15) (getbit a 8))
ifm test tb eb = do b <- test; if b then tb else eb
```

下面的函数是 Martín Escardó 的文章中没有的。它把 Cantor 数的宽度为 `w` 的前缀转换成 `Integer`。这个函数也是全的，而且是#emph[稠密]的：直到某个界限为止，它用到了参数的所有的位。相反，`(proj i)` 是极端的“稀疏”函数：在给定前缀的所有位中，它的结果只用到一位。

```haskell
-- ton w a = foldl (\ac i -> 2*ac + coerce (a i)) 0 [0..w-1]
ton w a = foldl (\ac i -> 2*ac + getbit a i) 0 [0..w-1]
```

例如，`capply1 (ton 5) twothirds` 给出答案 21（用二进制写就是 10101）。

== 量化

现在来看量化：给定全的可计算谓词 `CantorFN Maybe Bool`，检查它是否可满足。如果可满足，就返回见证，即使谓词成功并得到值 `True` 的 Cantor 数。下面的代码#footnote[译注　原文误作“下面的谓词”。]使用标准的递归深度优先搜索，不带记忆化。

```haskell
search1 :: CantorFN Maybe Bool -> Maybe Cantor
search1 p = s0 M.empty 0
 where s0 pr i = let pr' = M.insert i Zero pr
                     i'  = succ i
                 in case p pr' of
                     Just True  -> Just $ Cantor pr' (zeros i')
                     Nothing | c@(Just _) <- s0 pr' i' -> c
                     _ -> s1 pr i
       s1 pr i = let pr' = M.insert i One pr
                     i'  = succ i
                 in case p pr' of
                     Just True  -> Just $ Cantor pr' (zeros i')
                     Nothing    -> s0 pr' i'
                     Just False -> Nothing
```

Martín Escardó 论文中更常见的量词，定义起来直截了当：

```haskell
forsome1,forevery1 :: CantorFN Maybe Bool -> Bool
forsome1  p  = maybe False (const True) (search1 p)
forevery1 p = not (forsome1 (liftM not . p))

-- equal :: Eq y => (Cantor -> y) -> (Cantor -> y) -> Bool
equal1 f g = forevery1(\a -> liftM2 (==) (f a) (g a))
```

该测试一下了：

```haskell
tests11 = equal1 (proj 14) (proj 14)
-- Martín Escardó 的 find_i 的结果：(1.82 secs, 39783148 bytes)
-- 我们的结果：(0.42 secs, 22456632 bytes)
tests12 = equal1 (proj 14) (proj 15)
-- Martín Escardó 的 find_i 的结果：(3.64 secs, 79934000 bytes)
-- 我们的结果：(0.00 secs, 0 bytes)
tests13 = equal1 (ton 14) (ton 14)
-- Martín Escardó 的 find_i 的结果：(5.98 secs, 153746524 bytes)
-- 我们的结果：(2.96 secs, 245394268 bytes)
tests14 = equal1 (ton 14) (ton 15)
-- Martín Escardó 的 find_i 的结果：(12.85 secs, 325268744 bytes)
-- ours: (0.00 secs, 0 bytes)
tests15 = equal1 (ton 15) (ton 15)
-- Martín Escardó 的 find_i 的结果：(13.61 secs, 342230580 bytes)
-- 我们的结果：(6.03 secs, 524111536 bytes)
```

从一方面说，测试令人满意。不过，低效也显而易见。如果跟踪每次取位，并求值 `capply1  (ton 3) twothirds`，就会看到

```
bit 0: 1
no bit 1
bit 0: 1
bit 1: 0
no bit 2
bit 0: 1
bit 1: 0
bit 2: 1
5
```

谓词 `ton 3` 请求第 0 位，得到了；接着请求第 1 位，没有得到，于是失败。Cantor 数应请求算出第 1 位，谓词重新受到调用。它再次请求第 0 位和第 1 位。现在它需要第 2 位，于是又失败。Cantor 数算出第 2 位，重新调用谓词，后者又去取已经取过的位。记忆化会有帮助。

== 透明的记忆化

原来，不改变函数的代码，就可以透明地施加记忆化。可以让函数先部分应用于现有的位，并算出结果。为此，我们改进 `Maybe` 单子，使它返回的不仅仅是失败的标记（意思是请求更长的前缀），而是一个接受更长前缀的函数。这个新函数，即 #emph[continuation]，一般说来已经针对看到过的前缀作了特化：

```haskell
data Inc a = Done a | More (Prefix -> Inc a)
```

下面的实例表明，一有数据可用，就能立即使用：

```haskell
instance Monad Inc where
    return = Done
    (Done x) >>= k = k x
    (More f) >>= k = More (\pr -> f pr >>= k)
```

```haskell
instance GetBit Inc where
    getbit pr i =
      maybe (More (\pr -> getbit pr i)) (return . coerce) (M.lookup i pr)
```

应当修改先前的 `capply`，使用剩余的、部分应用过的谓词。与 `capply1` 相比，改动微不足道：

```haskell
capply2 :: CantorFN Inc a -> Cantor -> a
capply2 f (Cantor pr next) = case f pr of
                           Done x -> x
                           More f -> capply2 f (next pr)
```

更重要的是，先前定义的 Cantor 数上的函数，例如 `f`、`h`、`ton`、`proj`，没有一个需要重新定义。它们可以原封不动地使用。求值 `capply2 (ton 3) twothirds`，就能看到差别：

```
bit 0: 1
no bit 1
bit 1: 0
no bit 2
bit 2: 1
5
```

第 i 位一旦请求过并得到了，就不再重新去取。

仿照 `capply2` 修改 `search1` 之后（见完整代码），再作一次压力测试：

```haskell
tests23 = equal2 (ton 14) (ton 14)
-- Martín Escardó 的 find_i 的结果：(5.98 secs, 153746524 bytes)
-- 我们的结果：(0.70 secs, 27485480 bytes)
tests24 = equal2 (ton 14) (ton 15)
-- Martín Escardó 的 find_i 的结果：(12.85 secs, 325268744 bytes)
-- 我们的结果：(0.00 secs, 0 bytes)
tests25 = equal2 (ton 15) (ton 15)
-- Martín Escardó 的 find_i 的结果：(13.61 secs, 342230580 bytes)
-- 我们的结果：(1.41 secs, 55052820 bytes)
```

顺便说一句，即使用最精巧的 `find_vii`，Martín Escardó 的代码 `equal (ton 14) (ton 14)` 仍然需要（6.87 秒，186692916 字节）。因此，在“稠密”函数上，我们的技术大约快 9 倍。
