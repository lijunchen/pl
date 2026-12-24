#import "../common.typ": *

= 现在就能用的受限数据类型 <oleg-restricted-monad>

#note[原文：#link("https://okmij.org/ftp/Haskell/RestrictedMonad.lhs")[Restricted Data Types Now]，2006 年 2 月 8 日发布在 haskell-prime 等邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#restricted-datatypes")[Restricted Monads]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

看来，在现有的 Haskell 中就能模拟受限的数据类型。这种模拟已经足以运行本邮件列表上最近提出的例子。因此，我们可以开始积累使用这一特性的经验了。

模拟需要把 `Monad` 类稍作推广，这同时也处理了 Amr Sabry 所关心的问题（#link("http://www.haskell.org/pipermail/haskell/2005-January/015113.html")），即定义类似单子的东西，但是给值加上额外的约束。`Monad` 类的这种推广看来是向后兼容的：

```haskell
{-# OPTIONS -fglasgow-exts #-}

module RestrictedMonad where

import List

class MN2 m a where
    ret2  :: a -> m a
    fail2 :: String -> m a

class (MN2 m a, MN2 m b) => MN3 m a b where
    bind2 :: m a -> (a -> m b) -> m b
```

也就是说，我们引入两个类，并把单子计算所产生的值的类型明明白白地写出来。

单子的标准用法看来都能工作，至少在试过的情形下如此。例如，可以按传统的方式定义 `Maybe` 单子

```haskell
instance MN2 Maybe a where
    ret2 = Just
    fail2 _ = Nothing

instance MN3 Maybe a b where
    bind2 (Just x) f = f x
    bind2 Nothing _ = Nothing
```

并写出普通的代码

```haskell
test3f () =  bind2 (ret2 "a") (\x -> ret2 $ "b" ++ x)
test3f' () =  bind2 (fail2 "") (\x -> ret2 $ "b" ++ x)
```

推断出的类型是

```haskell
*RestrictedMonad> :t test3f
test3f :: (MN3 m [Char] [Char]) => () -> m [Char]
```

相当合理。可以把它实例化到 `Maybe` 单子：

```haskell
test3:: Maybe String = test3f ()
```

```haskell
*RestrictedMonad> test3
Just "ba"
```

== Set 单子

现在来运行 John Meacham 建议的例子

```haskell
data Eq a => Set a = Set [a] deriving Show
unSet (Set x) = x

singleton :: Eq a => a -> Set a
singleton x = Set [x]
```

顺便说一句，`singleton` 签名中的约束 `Eq` 是强加给我们的。如果写签名，就必须写上这个约束。不过，也可以省略签名，它会自动推断出来。

```haskell
instance Eq a => MN2 Set a where
    ret2 = singleton

instance (Eq a,Eq b) => MN3 Set a b where
    bind2 (Set x) f = Set (nub . concatMap (unSet . f) $ x)
```

同样，不能忘了约束 `Eq`，因为类型检查器会抱怨（而且会准确地告诉我们忘了什么）。

现在可以把先前写好的函数 `test3f` 实例化到这个 `Set` 单子：

```haskell
test4 :: Set String = test3f ()
```

```haskell
*RestrictedMonad> test4
Set ["ba"]
```

下面的代码表明，（`nub` 所要求的）约束 `Eq` 的确是由“单子”提供的，尽管函数 `test3f` #emph[没有]任何 `Eq` 约束。

```haskell
test5 = case test3f () of Set x -> nub x
```

再看一个类似的例子。同样，`test6` 本身没有 `Eq` 约束（而且它对值的类型 `a` 是多态的）

```haskell
test6 x = bind2 (ret2 x) (\x -> ret2 x)
test7  = case test6 True of Set x -> nub x
test7' = case test6 True of Just x -> x
```

```haskell
*RestrictedMonad> :t test6
test6 :: (MN3 m a a) => a -> m a
```

== 另一个例子

下面是 Ashley Yakeley 最近给出的例子：

```haskell
class HasInt a where
    getInt :: a -> Int
instance HasInt Int where
    getInt = id
instance HasInt Bool where
    getInt = const 1

data HasInt a => T a = T Int a deriving Show

-- 强加的约束
instance HasInt a => MN2 T a where
      ret2 a = T (getInt a) a

instance (HasInt a, HasInt b) => MN3 T a b where     -- 强加的约束
      bind2 (T i1 i2) f = let (T _ b) = f i2 in T i1 b

foo () = bind2 (ret2 True) (const (ret2 3))

fooT :: T Int
fooT = foo ()
```
