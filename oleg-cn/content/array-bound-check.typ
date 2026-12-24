#import "../common.typ": *

= 不用依赖类型消除数组边界检查 <oleg-array-bound-check>

#note[原文：#link("https://okmij.org/ftp/Computation/lightweight-guarantees/eliminating-array-bound-check.lhs")[Eliminating Array Bound Checking through Non-dependent types]，2004 年 8 月 5 日发布在 Haskell 邮件列表上，后经修正。索引页条目见 #link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html#safe-array-access")[Eliminating array bound checks]（已收入本文集的《安全而高效，现在就能做到》）。]

有一种观点认为，要获得静态的保证，例如数组下标总在范围之内，或者取尾部的操作只应用于非空列表，就必须放弃某种重要的东西：放弃数组之类的数据结构（代之以嵌套的元组），放弃一般递归，放弃不写标注的程序设计，放弃代码的清晰，或者放弃得到良好支持的程序设计语言。其实不必如此。本文给出一个不平凡的例子，涉及原生的 Haskell 数组、下标计算和一般递归。所有的数组下标操作都静态地保证是安全的，因此可以放心地使用高效的 `unsafeAt`，GHC 似乎正是为此而提供它的。代码是高效的，静态保证没有任何运行时开销。例子只使用 Haskell98 加高秩类型，没有引入新的类型类。安全性的基础是：Haskell 的类型系统、量化的类型变量，以及一个紧凑的、通用的可信内核。

我们的例子是 `bsearch`，取自 Hongwei Xi 和 Frank Pfenning 的著名论文“Eliminating Array Bound Checking Through Dependent Types”（PLDI'98）。Hongwei Xi 的代码是用扩展了受限依赖类型的 SML 写成的。下面是这个例子的原始代码（取自那篇论文的图 3，另见 #link("http://www-2.cs.cmu.edu/~hwxi/DML/examples/")）：

```sml
datatype 'a answer = NONE | SOME of int * 'a

assert sub <| {n:nat, i:nat | i < n } 'a array(n) * int(i) -> 'a
assert length  <| {n:nat} 'a array(n) -> int(n)

fun('a){size:nat}
bsearch cmp (key, arr) =
let
    fun look(lo, hi) =
        if hi >= lo then
            let
                val m = (hi + lo) div 2
                val x = sub(arr, m)
            in
                case cmp(key, x) of
                    LESS => look(lo, m-1)
                  | EQUAL => (SOME(m, x))
                  | GREATER => look(m+1, hi)
            end
        else NONE
    where look <|
    {l:nat, h:int | 0 <= l <= size /\ 0 <= h+1 <= size } int(l) * int(h)
            -> 'a answer
in
    look (0, length arr - 1)
end
where bsearch <| ('a * 'a -> order) -> 'a * 'a array(size) -> 'a answer
```

`<|` 之后的文字是依赖类型标注。它们#emph[必须]由程序员给出，就连 `look` 这样的内部函数也不例外。

下面是我们的代码，有意写得接近 Hongwei Xi 的代码（本文就是完整的代码）。文件 `eliminating-array-bound-check-literally.hs` 用 Haskell98 加高秩类型，给出了同一段 `bsearch` 代码的另一种更直译的版本。

```haskell
{-# OPTIONS -fglasgow-exts #-}
module Dep where
import Data.Array

bsearch cmp (key, arr)
    = brand arr (\arrb -> bsearch' cmp (key, arrb)) Nothing

bsearch' cmp (key,(arr,lo,hi)) = look lo hi
 where
      look lo hi = let m = bmiddle lo hi
                       x = arr !. m
                 in case cmp (key,x) of
                    LT -> bpred lo m (look lo) Nothing
                    EQ -> Just (unbi m, x)
                    GT -> bsucc hi m (\m' -> look m' hi) Nothing
```

从算法上看，这段代码与依赖 SML 的代码同样高效：每次迭代计算一次中间下标，比较一次元素，比较一次下标，增减一次下标。这里没有类型标注，因为根本不需要。运算符 `(!.)` 是静态安全的数组下标运算符。类型系统和下面那个内核的可信性质保证，在表达式 `arr !. m` 中，下标 `m` 确实在数组 `arr` 的边界之内。

```haskell
barr1 = listArray (5,5 + (length s)-1) s where s = "abcdefgh"
btest1 = bsearch (uncurry compare) ('c',barr1)
btest2 = bsearch (uncurry compare) ('x',barr1)
btest3 = bsearch (uncurry compare) ('x',listArray (0,-10) [])
```

== 可信内核

代码依赖一个紧凑的、通用的可信内核，下面加以解释。这部分代码最好放进单独的模块。

首先，引入带烙印的数组和带烙印的下标的标签：

```haskell
    -- 这两个“绝不能”导出！
newtype BArray s i a = BArray (Array i a)
newtype BIndex s i   = BIndex i

unbi (BIndex i) = i
```

它们是 `newtype`，因此没有运行时开销。值得注意的是幻影类型变量 `s`，它标明数组和数组下标的#emph[烙印]。如果下标肯定在具有同一烙印的数组的范围之内，它就带有烙印。类型变量 `s` 类似于 `ST` 单子中的那个 `s`。`ST` 单子依靠 `s` 来强制串行化；而我们对 `s` 不加任何线性约束，它可以自由地复制（见下面的 `brand`#footnote[译注　原文作 `bbounds`，本文的代码中并没有这个函数，应是早先版本的名称。]）和丢弃（见 `unbi`）。不过，它只在受控的条件下创建。安全性取决于以可信的方式创建带烙印的类型：构造子 `BIndex` 和 `BArray` 只应在可信内核中使用，在别处一概不可用。显式的全称量化保证了 `s` 的唯一性，从而防止混用不同的烙印。

必须重申，安全性取决于构造 `BIndex` 值的那些代码是否可靠。由于要求高度可靠，就必须把安全性质表述为命题，并加以证明。幸好，下面的代码既紧凑又直截了当，还是通用的。

先给出 `BArray` 的引入规则：

```haskell
brand:: (Ix i, Integral i) => Array i e
                  -> (forall s. (BArray s i e, BIndex s i, BIndex s i) -> w)
                  -> w -> w
brand (a::Array i e) k kempty =
    let (l,h) = bounds a
    in if l <= h then k ((BArray a)::BArray () i e, BIndex l, BIndex h)
    else kempty
```

这个函数接受一个数组和两个 continuation。如果数组为空（即下界大于上界），就返回 `kempty`。否则，就调用 continuation `k`，它接受带烙印的数组，以及两个带烙印的下标，分别对应于数组的下界和上界。

命题：对于 continuation `k` 的参数 `(a,l,h)`，带烙印的下标 `l` 和 `h` 在带烙印的非空数组 `a` 的边界之内。 \
证明：由函数 `bounds` 的语义（这里当作公理）和代码本身得出。

函数 `brand` 具有高秩类型。正是 `s` 的存在量化，加上 `BArray` 构造子在别处不出现，保证了相同的烙印蕴涵相同的边界。

```haskell
bmiddle:: (Integral i) => BIndex s i -> BIndex s i -> BIndex s i
bmiddle (BIndex i1) (BIndex i2) = BIndex ((i1 + i2) `div` 2)
```

命题：$l <= i_1 <= h$，$l <= i_2 <= h$ $tack$ $l <=$ `` (i1 + i2) `div` 2 `` $<= h$。 \
证明：简单的算术。

应当强调，`bmiddle` 的类型保证了所涉及的全部下标都具有相同的烙印，即相同的下界和上界。烙印 `s` 是下标边界在（类型层面上的）表示。编译时并不知道边界是多少，但是 `s` 的不可伪造性静态地保证了，相同的 `s` 代表相同的边界。

```haskell
bsucc:: (Integral i)
      => BIndex s i -> BIndex s i -> (BIndex s i -> r) -> r -> r
bsucc (BIndex upb) (BIndex i) on_within on_out
      = let i'    = i + 1
        in if i' <= upb then (on_within (BIndex i')) else on_out
```

函数 `bsucc` 接受两个带烙印的下标，它们对应于相同的边界（见变量 `s`），还接受两个 continuation，即 `on_within` 和 `on_out`。第一个下标看作上限。函数把第二个下标加一；如果结果没有超过上限，就调用 `on_within`，把结果传给它；否则就调用 `on_out`。

安全性命题：$l <= "upb" <= h$，$l <= i <= h$，$(i+1) <= "upb"$ $tack$ $l <= (i+1) <= h$。 \
证明：由 $i < (i+1)$ 和不等式的性质得出。 \
这个安全性命题说明，使用数据构造子 `BIndex` 是正当的。

```haskell
bpred:: (Integral i)
      => BIndex s i -> BIndex s i -> (BIndex s i -> r) -> r -> r
bpred (BIndex lwb) (BIndex i) on_within on_out
      = let i'    = i - 1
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
