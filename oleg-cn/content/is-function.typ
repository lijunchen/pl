#import "../common.typ": *

= 区分函数与非函数：函数依赖的一个难题 <oleg-is-function>

#note[原文：#link("https://okmij.org/ftp/Haskell/isFunction.lhs")[Problem with fundeps]，2005 年 1 月 3 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/typecast.html#is-function-type")[How to write an instance for not-a-function]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）。]

2005 年 1 月 2 日，有位读者写道：

#quote(block: true)[
我有一个用于#emph[抽象]量子计算的旧程序包，想把它推广。包中的态矢量定义为函数对象，其陪域上有某种算术。很容易看出，可以定义 `(f <+> g) = \x -> f x + g x` 等等。应当能够把它进一步柯里化，因此我定义了

```haskell
class Vspace a v | v -> a
where
 (<+>) :: v -> v -> v
 (*>)  :: a -> v -> v
 -- etc.
```

对给定的矢量集合，相关联的标量是唯一的：

```haskell
instance Vspace a a where
(<+>) = (+)
(*>)  = (*)
-- 等等，没有问题。

instance (Vspace a v) => Vspace a (c->v) where
 -- ...
```

GHCi 的回答是

```
Cannot unify the type-signature variable `v' with the type `c -> v'
When using functional dependencies to combine
  Vspace a a, arising from the instance declaration at ./Qutils.hs:30
  Vspace a (c -> v),
    arising from the instance declaration at ./Qutils.hs:38
```
]

Marcin ‘Qrczak’ Kowalczyk 评论道：

#quote(block: true)[
在实例 `Vspace a a` 中，编译器并不知道 `a` 只应当是标量。它也与矢量类型（函数）匹配。

加上上下文也无济于事。形如 `instance Ctx a => Cls (T a)` 的实例，意思是“`T a` 总可以用作 `Cls` 的实例，这样使用时，会产生必须满足的进一步要求 `Ctx a`”，而不是“只要 `Ctx a` 成立，`T a` 就可以用作 `Cls` 的实例”。特别是，它会与任何头部能与 `Cls (T a)` 合一的其他实例重叠。判断实例是否重叠时，不考虑实例的上下文，只考虑实例的头部。
]

Henning Thielemann 指出，新的 Haskell numeric prelude 中也有同样的问题：

#link("http://www.haskell.org/pipermail/haskell-cafe/2005-January/008227.html")

== 解法

这个问题已经有了一般的解法，请见关于关键字参数的帖子：

#link("http://www.haskell.org/pipermail/haskell/2004-August/014416.html")（已收入本文集的《Haskell 中的关键字参数》）

函数依赖#emph[仍然]保留。下面是其中一个测试

```haskell
test4 = ((\x y -> x <+> y) <+> (\x y -> ((2 *> x) <+> (3 *> y))))
        (1::Int) (2::Int)
```

它能通过类型检查，也能计算。也许这个解法也能解决 numeric prelude 中的问题。所用的编译器是 GHCi 6.2.1 和 GHCi 6.4。

```haskell
{-# OPTIONS -fglasgow-exts #-}
{-# OPTIONS -fallow-undecidable-instances #-}
{-# OPTIONS -fallow-overlapping-instances #-}

module Q where

class Vspace a v | v -> a
    where
    (<+>) :: v -> v -> v
    (*>)  :: a -> v -> v


instance (IsFunction v f, Vspace' f a v) => Vspace a v
  where
  (<+>) = doplus (undefined::f)
  (*>)  = dostar (undefined::f)

class Vspace' f a v | f v -> a
    where
    doplus :: f -> v -> v -> v
    dostar :: f -> a -> v -> v

instance Num a => Vspace' HFalse a a where
 doplus _ = (+)
 dostar _  = (*)
 -- 等等，没有问题。

instance (IsFunction v f, Vspace' f a v, Vspace a v)
    => Vspace' HTrue a (c->v) where
 doplus _ f g = \x -> f x <+> g x
 dostar _ a f x = a *> (f x)
```

```haskell
test1 = (1::Int) <+> 2
test2 = ((\x -> x <+> (10::Int)) <+> (\x -> x <+> (10::Int))) 1
test3 = ((\x y -> x <+> y) <+> (\x y -> (x <+> y) <+> x)) (1::Int) (2::Int)

test4 = ((\x y -> x <+> y) <+> (\x y -> ((2 *> x) <+> (3 *> y))))
      (1::Int) (2::Int)
```

```haskell
data HTrue
data HFalse

class IsFunction a b | a -> b
instance TypeCast f HTrue => IsFunction (x->y) f
instance TypeCast f HFalse => IsFunction a f

-- 原样取自 HList 库
class TypeCast   a b   | a -> b, b->a   where typeCast   :: a -> b
class TypeCast'  t a b | t a -> b, t b -> a where typeCast'  :: t->a->b
class TypeCast'' t a b | t a -> b, t b -> a where typeCast'' :: t->a->b
instance TypeCast'  () a b => TypeCast a b where typeCast x = typeCast' () x
instance TypeCast'' t a b => TypeCast' t a b where typeCast' = typeCast''
instance TypeCast'' () a a where typeCast'' _ x  = x
```
