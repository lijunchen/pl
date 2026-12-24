#import "../common.typ": *

= 消除实例声明中无害的歧义 <oleg-instance-ambiguity>

#note[原文：#link("https://okmij.org/ftp/Haskell/instance-ambiguity-resolution.lhs")[Re: technique to allow innocuous ambiguity in instance declarations?]，2006 年 7 月 11 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/typecast.html#ambiguity-resolution")[Resolving overloading ambiguity]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）。]

Nicolas Frisby 提出了一个问题：怎样控制实例选择规则的次序（或者说，类型改进规则的应用次序）。

给定下面的代码

```haskell
newtype IdL a = IdL a
newtype IdR a = IdR a

class C f g where nest :: f a -> g a

instance C IdL IdR where nest (IdL x) = IdR x

newtype TransR f a = TransR (f a)
newtype TransL f a = TransL (f a)

instance C f g => C (TransL f) g where -- 实例 1
nest (TransL x) = nest x

instance C f g => C f (TransR g) where -- 实例 2
nest x = TransR (nest x)
```

我们可以顺利地写出

```haskell
test1 :: TransL IdL a -> IdR a
test1 = nest
```

同样可以写出

```haskell
test2 :: IdL a -> TransR IdR a
test2 = nest
```

却不能写

```haskell
testx :: TransL IdL a -> TransR IdR a
testx = nest
```

因为类型检查器不知道选择哪个实例。可以先选实例 1，尝试这样改进约束

```
C (TransL IdL) (TransR IdR) --> C IdL (TransR IdR) -->
         C IdL IdR
```

也可以先选实例 2：

```
C (TransL IdL) (TransR IdR) --> C (TransL IdL) IdR -->
         C IdL IdR
```

可以看到，最终的结果完全一样。可是，类型检查器并不知道这些实例是可交换的，因此它报告歧义，就此罢手。假设我们确实知道这几个特定的实例可交换，怎样把这个知识传授给类型检查器呢？或者，干脆告诉类型检查器先选实例 1，从而消除歧义，又该怎么做？

原来有一个简单的办法，它又一次依靠 `TypeCast` 这个相当有用的机关。想法是引入最一般的实例 `C f g`。如果没有更特殊的实例适用，类型检查器就会选择它。然后，我们检查 `f` 和 `g`，看看得到了什么，再决定怎样继续。这时，先改进什么就由我们来决定。这个想法与下文所描述的类似：

#link("https://okmij.org/ftp/Haskell/typecast.html")（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）

下面是完整的代码。现在 `testx` 能通过类型检查了。

```haskell
{-# OPTIONS -fglasgow-exts #-}
{-# OPTIONS -fallow-undecidable-instances #-}
{-# OPTIONS -fallow-overlapping-instances #-}

module N where

newtype IdL a = IdL a
newtype IdR a = IdR a

class C f g where nest :: f a -> g a

instance C IdL IdR where nest (IdL x) = IdR x

newtype TransR f a = TransR (f a)
newtype TransL f a = TransL (f a)

instance (IsTransL f b, C' b f g) => C f g where
    nest = nest' (undefined::b)

class C' b f g where nest' :: b -> f a -> g a

instance C f g => C' HTrue (TransL f) g where
    nest' _ (TransL x) = nest x

instance C f g => C' HFalse f (TransR g) where
    nest' _ x = TransR (nest x)

{- 取自第一次尝试
instance C f g => C (TransL f) g where
    nest (TransL x) = nest x

instance C f g => C f (TransR g) where
    nest x = TransR (nest x)
-}

test1 :: TransL IdL a -> IdR a
test1 = nest

test2 :: IdL a -> TransR IdR a
test2 = nest


testx :: TransL IdL a -> TransR IdR a
testx = nest

data HTrue
data HFalse

class IsTransL (a :: * -> * ) b | a -> b
instance TypeCast f HTrue => IsTransL (TransL y) f
instance TypeCast f HFalse => IsTransL a f
```

```haskell
-- 我们的银弹

class TypeCast   a b   | a -> b, b->a   where typeCast   :: a -> b
class TypeCast'  t a b | t a -> b, t b -> a where typeCast'  :: t->a->b
class TypeCast'' t a b | t a -> b, t b -> a where typeCast'' :: t->a->b
instance TypeCast'  () a b => TypeCast a b where typeCast x = typeCast' () x
instance TypeCast'' t a b => TypeCast' t a b where typeCast' = typeCast''
instance TypeCast'' () a a where typeCast'' _ x  = x
```
