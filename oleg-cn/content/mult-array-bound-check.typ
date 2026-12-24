#import "../common.typ": *

= 不用依赖类型消除多个数组的边界检查 <oleg-mult-array-bound-check>

#note[原文：#link("https://okmij.org/ftp/Computation/lightweight-guarantees/eliminating-mult-array-bound-check.lhs")[Eliminating Multiple-Array Bound Checking through Non-dependent types]，2006 年 2 月 10 日发布在 Haskell 邮件列表上。本文是《不用依赖类型消除数组边界检查》的第二部分。索引页条目见 #link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html#multiple")[Eliminating array bound checking in multiple arrays]（已收入本文集的《安全而高效，现在就能做到》）。]

本文再给出一个不平凡的例子，说明怎样用现今的函数式语言写出具有不平凡静态保证的代码。例子涉及原生的 Haskell 数组、下标计算和一般递归。所有的数组下标操作都静态地保证是安全的，因此可以放心地使用高效的 `unsafeAt`，GHC 似乎正是为此而提供它的。代码是高效的，遍历数组的主循环中的静态保证没有任何运行时开销。例子只使用 Haskell98 加高秩类型，没有引入新的类型类。安全性的基础是：Haskell 的类型系统、量化的类型变量，以及一个紧凑的、通用的可信内核。感谢 Daniel Yokomizo 提出这个难题。

我们的例子，是在多个#emph[大小不一]的数组上作 fold。这就像数组上的 fold，只是推广到任意多个数组，它们的下标范围不必相同（也不必重叠）。在真正的依赖类型系统中给这个例子定型，恐怕相当有挑战性。

我们的目标是实现函数

```haskell
marray_fold :: (Ix i, Integral i) =>
                (seed -> [e] -> seed) -> seed -> [Array i e] -> seed
```

它的第三个参数是数组的列表。这些数组的元素类型和下标类型全都相同，实际的大小（即下界和上界）则可以不同。列表中有些数组甚至可以是空的（下界高于上界）。函数 `marray_fold` 像左 fold 一样，把它左边的参数应用于从各数组的相应位置取出的值。由于各数组的大小和边界可以不同，`marray_fold` 在各个参数数组下标范围的交集上操作。

例如：

```haskell
dot a1 a2 = marray_fold (\seed l -> product l + seed) 0 [a1,a2]
```

计算两个数组的点积。

诚然，这个例子有点牵强：在实践中，人们多半会使用“元数固定”的多数组 fold（类似于 `zipWith`、`zipWith3` 等等），它们更高效，也更容易实现。处理边界相同的数组也很简单（如果发现边界不同，就调用错误 continuation），那时就不需要计算范围的交集，也不需要调整烙印。不过，眼下的例子更有挑战性，因而也更有意思。

== 实现

下面是完整的实现（假定已有后面将要解释的、短小的可信烙印库）。

```haskell
{-# OPTIONS -fglasgow-exts #-}
module MDep where
import Data.Array

marray_fold :: (Ix i, Integral i) =>
               (seed -> [e] -> seed) -> seed -> [Array i e] -> seed
marray_fold _ seed [] = seed          -- 没有数组，就没有 fold
marray_fold f seed arrs = brands arrs (marray_fold' f seed) seed

marray_fold' f seed (barrs, bl, bh) = loop (bl2i bl) seed
  where loop bi seed = bsucc bh bi (\bi' -> loop bi' seed') seed'
         where seed' = f seed (map (!. bi) barrs)

brands :: (Ix i, Integral i) => [Array i e]
                  -> (forall s. ([BArray s i e], BLow s i, BHi s i) -> w)
                  -> w -> w
brands [arr] consumer onempty =
    brand arr (\ (barr,bl,bh) -> consumer ([barr],bl,bh)) onempty
brands (a:arrs) consumer onempty =
    brands arrs (\bbars -> brand_merge bbars a consumer onempty) onempty
```

函数 `brands` 计算给定各数组下标范围的交集，并给每个数组和这个交集范围打上烙印。范围以序对 `(BLow s i, BHi s i)` 的形式给出。量化的（因而不可伪造的）类型变量 `s` 代表烙印。函数 `brands` 具有高秩类型，因此必须写出签名。顺便说一句，这样的函数比较少见；处理同一烙印的数组列表的函数，都不需要写签名（参看 `marray_fold'`）。

fold 循环中下标比较的次数，正是算法所需的最低限度，即每次迭代只有一次。运算符 `(!.)` 是静态安全的数组下标运算符。类型系统和下面那个内核的可信性质保证，在表达式 `arr !. m` 中，下标 `m` 确实在数组 `arr` 的边界之内。

下面是几个测试用例，即几个数组的点积：

```haskell
dots ars = marray_fold (\seed l -> product l + seed) 0 ars
test1 = dots [listArray (1,5) [1..]]
test2 = dots [listArray (1,5) [1..],listArray (1,5) [1,1..]]
test3 = dots [listArray (1,5) [1..],listArray (5,1) [1,1..]]
test4 = dots [listArray (1,5) [1..],listArray (2,7) [1,1..]]
test5 = dots [listArray (1,5) [1..],listArray (7,7) [1,1..]]
test6 = dots [listArray (1,5) [1..],listArray (5,5) [1,1..],
              listArray (3,7) [3..]]
```

`test3` 演示列表中含有空数组的情形，`test5` 则演示互不重叠的数组。

== 可信内核

代码依赖一个紧凑的、通用的可信内核，下面加以解释。这部分代码应当放进单独的模块。

首先，引入带烙印的数组、带烙印的下标以及带烙印的上下界的标签。

```haskell
    -- 这四个类型的数据构造子“绝不能”导出！
newtype BArray s i a = BArray (Array i a)
newtype BIndex s i   = BIndex i
newtype BLow s i     = BLow i
newtype BHi  s i     = BHi i
unbi (BIndex i) = i
```

它们是 `newtype`，因此没有运行时开销。值得注意的是幻影类型变量 `s`，它标明数组和数组下标的#emph[烙印]。如果下标或界肯定在具有同一烙印的数组的范围之内，它就带有烙印。类型变量 `s` 类似于 `ST` 单子中的那个 `s`。`ST` 单子依靠 `s` 来强制串行化；而我们对 `s` 不加任何线性约束，它可以自由地复制和丢弃（见 `unbi`）。不过，它只在受控的条件下创建。安全性取决于以可信的方式创建带烙印的类型：数据构造子 `BIndex`、`BLow`、`BHi` 和 `BArray` 只能在可信内核中使用，在别处一概不可用。显式的全称量化保证了 `s` 的唯一性，从而防止混用不同的烙印。

必须重申，安全性取决于构造带烙印的值的那些代码是否可靠。由于要求高度可靠，就必须把安全性质表述为命题，并加以证明。幸好，下面的代码既紧凑又直截了当，还是通用的。

=== BArray 的引入规则

```haskell
brand:: (Ix i, Integral i)
 => Array i e
     -> (forall s. (BArray s i e, BLow s i, BHi s i) -> w)
     -> w -> w
brand (a::Array i e) k kempty =
    let (l,h) = bounds a
    in if l <= h then k ((BArray a)::BArray () i e, BLow l, BHi h)
    else kempty
```

这个函数接受一个数组和两个 continuation。如果数组为空，就返回 `kempty`。否则，就调用 continuation `k`，它接受带烙印的数组，以及两个带烙印的下标，分别对应于数组的下界和上界。

命题：对于 continuation `k` 的参数 `(a,l,h)`，带烙印的整数下标 `l` 和 `h` 在带烙印的非空数组 `a` 的边界之内。 \
证明：由函数 `bounds` 和 `inRange` 的语义、整数及整数范围的性质（具体说是连续性）以及代码本身得出。

函数 `brand` 具有高秩类型。正是 `s` 的存在量化，加上 `BArray` 构造子在别处不出现，保证了相同的烙印蕴涵相同的边界。

对于这个例子，还需要 `BArray` 的另一条引入规则：

```haskell
brand_merge :: (Ix i, Integral i) =>
       ([BArray s i e], BLow s i, BHi s i)
       -> Array i e
       -> (forall s'. ([BArray s' i e], BLow s' i, BHi s' i) -> w)
       -> w -> w
brand_merge (bas,(BLow bl),(BHi bh)) (a :: Array i e) k kempty =
    let (l,h) = bounds a
        l' = max l bl
        h' = min h bh
    in if l' <= h' then
             k (((BArray a)::BArray () i e) :
                 (map (\ (BArray a) -> BArray a) bas),
                BLow l', BHi h')
    else kempty
```

函数 `brand_merge` 接受带烙印的数组的列表，以及它们的最大公共边界（由一对带烙印的下标给出），还接受一个没有烙印的数组。我们把新数组添加到已有数组的前面，并调整最大公共边界。结果会带有新的烙印，它表示新的下标 `bl` 和 `bh` 在所有数组的范围之内。

所映射的函数 `(\ (BArray a) -> BArray a)` 在操作上就是恒等函数。但愿编译器认得出这一点。

命题：给定 `(bas, l, h)`，其中 `[l,h]` 是整数范围，而且对 `bas` 中的每个 `arr`，`[l,h]` 都在 `bounds(arr)` 之内。如果调用了 continuation `k`，它的参数 `(bas',l',h')` 就具有如下性质：

- `bas'` 是非空的列表；
- `[l',h']` 是非空的线性（整数）范围；
- 对 `bas'` 中的每个 `arr`，`[l',h']` 都在 `bounds(arr)` 之内。

证明：由函数 `bounds` 和 `inRange` 的语义、整数及整数范围的性质（具体说是连续性）以及代码本身得出。

=== 带烙印的下标上的操作

```haskell
bl2i:: BLow s i -> BIndex s i
bl2i (BLow i) = BIndex i
```

命题：如果 `bl` 在烙印为 `s` 的数组的边界之内，结果就是在该数组边界之内的 `BIndex`。 \
证明：平凡。

```haskell
bsucc:: (Integral i, Ix i)
      => BHi s i -> BIndex s i -> (BIndex s i -> r) -> r -> r
bsucc (BHi upb) (BIndex i) on_within on_out
      = let i'    = succ i
        in if i' <= upb then (on_within (BIndex i')) else on_out
```

函数 `bsucc` 接受两个带烙印的下标，它们对应于相同的边界（见变量 `s`），还接受两个 continuation，即 `on_within` 和 `on_out`。第一个下标看作上限。函数把第二个下标加一；如果结果没有超过上限，就调用 `on_within`，把结果传给它；否则就调用 `on_out`。

安全性命题：$l <= "upb" <= h$，$l <= i <= h$，$(i+1) <= "upb"$ $tack$ $l <= (i+1) <= h$。 \
证明：由 $i < (i+1)$ 和不等式的性质得出。 \
这个安全性命题说明，使用数据构造子 `BIndex` 是正当的。

```haskell
bpred:: (Ix i, Integral i)
      => BLow s i -> BIndex s i -> (BIndex s i -> r) -> r -> r
bpred (BLow lwb) (BIndex i) on_within on_out
      = let i'    = pred i
        in if i' >= lwb then (on_within (BIndex i')) else on_out
```

它是 `bsucc` 的对偶。

安全性命题：$l <= "lwb" <= h$，$l <= i <= h$，$(i-1) >= "lwb"$ $tack$ $l <= (i-1) <= h$。

带烙印的下标肯定在具有同一烙印的数组的边界之内，因此可以写出

```haskell
infixl 5 !.
(!.):: (Ix i) => BArray s i e -> (BIndex s i) -> e
(BArray a) !. (BIndex i) = a ! i
```

实际上，可以#emph[安全地]用 `unsafeAt a i` 代替 `a ! i`。#footnote[译注　`unsafeAt` 使用从零开始的内部下标，所以严格说来，还要先把 `i` 减去数组的下界。]

== 为什么要求下标是整数？

读者也许注意到了，下标上有一个看似人为的约束 `Integral i`。为什么单有约束 `Ix i` 还不够呢？那样的话，或许就能处理多维数组了。可惜，单有约束 `Ix i` 确实不够，因为 Haskell 所保证的 `Ix` 的定律太弱。例如：

- `inRange (l,h) l` 成立吗？并不总是成立：`inRange (2,1) 2` 得到 `False`。
- 如果 `rangeSize (l,h) > 0`，`inRange (l,h) l` 就成立吗？从现有的定律似乎推不出来。
- 如果 `l <= h`，`inRange (l,h) l` 就成立吗？不成立：`let l = (1,2); h = (2,1) in (l<=h, inRange (l,h) l)` 得到 `(True,False)`。

再看

```haskell
let (bl,bh) = ((1,2),(1,2)) -- 非空的范围
    (l,h)   = ((1,1),(2,1)) -- non-empty range
    l' = max l bl -- (1,2)
    h' = min h bh -- (1,2)
 rangeSize (l',h') 是正数，
 但 inRange (l,h) l' 是 False
```

虽然 `Ord` 是 `Ix` 的超类，却没有要求 `Ord` 的比较操作与范围有任何关系。事实上也的确没有：元组上的比较操作是字典序，对于表示多维范围的元组，这不是最好的选择。

也许本文能够推动未来的 Haskell 标准，更精确地规定各种基本类的定律。
