#import "../common.typ": *

= 局部函数依赖 <oleg-local-fundeps>

#note[原文：#link("https://okmij.org/ftp/Haskell/local-func-dependency.lhs")[Local Fundeps]，2006 年 4 月 13 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/typecast.html#local-fd")[Local functional dependency]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）。]

Creighton Hogg 提出了下面的问题。给定一段相当直截了当的矩阵乘法代码

```haskell
-- 元素和大小
data Vec a = Vec (Array Int a) Int deriving (Show,Eq)
type Matrix a = (Vec (Vec a))
class MatrixProduct a b c | a b -> c where
(<*>) :: a -> b -> c
instance (Num a) => MatrixProduct a (Vec a) (Vec a) where
(<*>) num (Vec a s) = Vec (fmap (*num) a) s
vector n elms = Vec (array (0,n-1) $ zip [0..n-1] elms) n
```

我们希望下面这个直截了当的测试能够编译：

```haskell
test = 10 <*> (vector 10 [0..9])
```

麻烦的是它编译不了：函数 `(<*>)` 的类型是 `a->b->c`，因此标量的类型不必与矩阵的类型有任何先验的关系（这样做，是为了允许特定种类的矩阵有高效的表示）。`(<*>)` 的类型如此一般，意味着测试表达式并没有约束 `10` 与矩阵元素具有相同的数值类型。于是，为 `test` 推断出的类型是

```haskell
test :: (Num a, Num b, MatrixProduct a (Vec b) c) => c
```

这个约束必须得到解决（因为它在顶层，受单态限制），却又无法解决，因为没有实例

```haskell
MatrixProduct a (Vec b) c
```

只有一个更特殊的实例，与它不匹配。

有解决的办法：修改 `test`，使标量的类型与矢量的基类型相同：

```haskell
test1 = (10::Int) <*> (vector 10 [0..9::Int])
test2 = let n = 10 in n <*> (vector 10 [0..(9 `asTypeOf` n)])
```

或者用别的方式添加类型标注。但这很恼人。

Creighton Hogg 问有没有别的办法。有。把实例改成

```haskell
instance (Num a,Num b,TypeCast a b) => MatrixProduct a (Vec b) (Vec b) where
(<*>) num (Vec a s) = Vec (fmap (* (typeCast num)) a) s
```

差别很微妙，却很重要：有了这样一般的实例，解决 `MatrixProduct a (Vec b) c` 的尝试就会成功。选择实例时只看头部的类型，不考虑约束。匹配成功之后，GHC 就认定这个实例，再去检查约束。其中一个约束 `TypeCast a b` 说，类型 `a` 必须与 `b` 相同。由于 `a` 和 `b` 只是类型变量（可以实例化），这个约束成功，任务也就完成了。

现在，原来的测试不仅能定型，也能工作。

简而言之：给定实例 `C a a` 和约束 `C a b`，我们看到的是失败，因为 `C a a` 不能匹配 `C a b`。后者的类型变量不会受到实例化：这是匹配，而不是完全的合一。改写后的实例 `TypeCast a b => C a b`，实际上描述了同一个类型集合。然而现在，`C a b` 与这个实例匹配，而约束 `TypeCast` 又强制 `a` 与 `b` 相同。这种#emph[局部的]、属于单个实例的函数依赖，显著增强了实例选择的能力：从单纯的匹配，提高到带有某种类型改进（朝完全的合一迈进）。最终的结果是，用户需要写的类型标注更少了。也许有人会觉得它有用。

完整的代码：

```haskell
{-# OPTIONS -fglasgow-exts #-}
{-# OPTIONS -fallow-undecidable-instances #-}
module Foo where

import Array
data Vec a = Vec (Array Int a) Int deriving (Show,Eq)
type Matrix a = (Vec (Vec a))
class MatrixProduct a b c | a b -> c where
    (<*>) :: a -> b -> c

{- 先前是：
instance (Num a) => MatrixProduct a (Vec a) (Vec a) where
    (<*>) num (Vec a s) = Vec (fmap (*num) a) s
-}
instance (Num a,Num b,TypeCast a b) => MatrixProduct a (Vec b) (Vec b) where
    (<*>) num (Vec a s) = Vec (fmap (* (typeCast num)) a) s

vector n elms = Vec (array (0,n-1) $ zip [0..n-1] elms) n

test = 10 <*> (vector 10 [0..9])
test1 = (10::Int) <*> (vector 10 [0..9::Int])
test2 = let n = 10 in n <*> (vector 10 [0..(9 `asTypeOf` n)])
```

```haskell
class TypeCast   a b   | a -> b, b->a   where typeCast   :: a -> b
class TypeCast'  t a b | t a -> b, t b -> a where typeCast'  :: t->a->b
class TypeCast'' t a b | t a -> b, t b -> a where typeCast'' :: t->a->b
instance TypeCast'  () a b => TypeCast a b where typeCast x = typeCast' () x
instance TypeCast'' t a b => TypeCast' t a b where typeCast' = typeCast''
instance TypeCast'' () a a where typeCast'' _ x  = x
```
