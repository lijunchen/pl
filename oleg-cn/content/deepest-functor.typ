#import "../common.typ": *

= 最深的函子：任意嵌套汇集上的 fmap <oleg-deepest-functor>

#note[原文：#link("https://okmij.org/ftp/Haskell/deepest-functor.lhs")[Deepest functor]，2006 年 3 月 14 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/typecast.html#deepest-functor")[Deepest functor: fmap over arbitrarily nested collections]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）。]

Greg Buchholz 写道：

#quote(block: true)[
能不能写一个类似 `Functor` 的类型类，它有一个函数（比如叫 `f_map`），能用于无穷的类型层级 `([],[[]],[[[]]],...)`？
]

你当然明白，这需要重叠实例吧？因为类型 `[[Bool]]` 仍然是列表。一般说来，与类型 `[[a]]` 匹配的实例，也会与 `[[[a]]]` 等等匹配。这时，类似 `IsFunction` 的技巧就派上用场了（已收入本文集的《区分函数与非函数：函数依赖的一个难题》）。请注意，只有实现 `IsCollection` 谓词时才需要重叠实例，深层 `Funct` 的类型类并不需要。

下面的代码比所要求的更一般。它还是通用的，适用于任何 `Functor` 以及 `Functor` 的任何组合。它在任意深的“汇集”上执行 `fmap`，例如由 `Maybe` 组成的列表，由映射组成的 `IO`，等等，即任意嵌套的、可以 `fmap` 的东西。

```haskell
test3 = f_map not (Just [Just True, Nothing])
test4 = f_map not (print "here" >>
                   return (Just (Just [Just [True], Nothing])))
        >>= print
```

```haskell
{-# OPTIONS -fglasgow-exts #-}
{-# OPTIONS -fallow-undecidable-instances #-}
{-# OPTIONS -fallow-overlapping-instances #-}

module FMAP where

data Atom

-- 检查类型是否为汇集类型。只有这个类型类
-- 需要重叠实例
class IsCollection  t coll | t -> coll
instance IsCollection (m a)       (m ())
instance TypeCast Atom coll => IsCollection t coll

-- 我们常用的主力
class TypeCast   a b   | a -> b, b->a   where typeCast   :: a -> b
class TypeCast'  t a b | t a -> b, t b -> a where typeCast'  :: t->a->b
class TypeCast'' t a b | t a -> b, t b -> a where typeCast'' :: t->a->b
instance TypeCast'  () a b => TypeCast a b where typeCast x = typeCast' () x
instance TypeCast'' t a b => TypeCast' t a b where typeCast' = typeCast''
instance TypeCast'' () a a where typeCast'' _ x  = x

-- 所要的深层函子。不需要重叠实例
class Funct a b c1 c2 | c1 -> a, c1 b -> c2 where
    f_map :: (a -> b) -> c1 -> c2

instance (IsCollection c1 coll, Funct' coll a b c1 c2)
    => Funct a b c1 c2 where
    f_map = f_map' (undefined::coll)

class Funct' coll a b c1 c2 | coll c1 -> a, coll c1 b -> c2 where
    f_map' :: coll -> (a -> b) -> c1 -> c2

instance Funct' Atom a b a b where
    f_map' _ = id

instance (Functor m, Funct a b c d) => Funct' (m ()) a b (m c) (m d) where
    f_map' _ = fmap . f_map


test1 = f_map (+1) [[[1::Int,2,3]]]
test2 = f_map not [[True], [False]]
test3 = f_map not (Just [Just True, Nothing])
test4 = f_map not (print "here" >>
                   return (Just (Just [Just [True], Nothing])))
        >>= print
```
