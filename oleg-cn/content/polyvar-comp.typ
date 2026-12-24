#import "../common.typ": *

= mcomp：多变元复合 <oleg-polyvar-comp>

#note[原文：#link("https://okmij.org/ftp/Haskell/polyvar-comp.lhs")[mcomp: polyvariadic composition]，2002 年 10 月 30 日以 Re: composition 为题发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Haskell/polyvariadic.html#polyvar-comp")[Polyvariadic composition]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）。]

多变元的复合组合子 `mcomp` 规定如下：如果

```
f:: a1->a2->.... ->cp
g:: cp->d
那么
   f `mcomp` g:: a1->a2->.... ->d
```

这个规格有歧义，因为 `x->y->z` 既可以“解析”为

```
a1->a2->cp （其中 cp 是 z）
```

也可以解析为

```
a1->cp （其中 a1 是 x，cp 是 y->z）
```

不过，如果假定 `cp` 不是函数类型，解析就是唯一的。

算法是归纳的。基本情形就是普通的复合：

```
f::(a1->cp) `mcomp` g::(cp->d) :: a1->d = g . f
```

其中 `cp` 不是函数类型。归纳情形是：

```
f::(a1->(a2->...cp)) `mcomp` g::(cp->d) =
\xa1 -> (f xa1) `mcomp` g
```

== 实现

下面是文学式的 Haskell98 代码，#emph[另加扩展]：需要多参数类和函数依赖。

在下面的类定义中，我们假定以下两者之一成立：

- `f2` 是非函数类型，并且 `f2 === cp`；
- `f2` 的形式是 `a1->a2->...->cp`。

各个（基本情形的）实例声明应当遵守（从而强制）第一个约束。唯一的归纳定义遵守（并强制）第二个约束。

```haskell
class MCompose f1 f2 cp gresult result | f1 f2 cp gresult -> result, f2->cp
 where
 mcomp:: (f1->f2) -> (cp->gresult) -> result
```

类的实例。请记住，`cp` 必须是非函数类型，而且 `f2` 和 `cp` 必须相同。这些实例列举基本情形。

```haskell
instance MCompose a (Maybe b) (Maybe b) c (a->c) where
--mcomp f::(a->(Maybe b)) g::((Maybe b)->c) :: a->c
 mcomp f g = g . f

instance MCompose a [b] [b] c (a->c) where
--mcomp f::(a->[b]) g::([b]->c) :: a->c
  mcomp f g = g . f

instance MCompose a Int Int c (a->c) where
--mcomp f::(a->Int) g::(Int->c) :: a->c
  mcomp f g = g . f
```

还可以添加更多这样的实例。

归纳情形：

```haskell
instance (MCompose f1 f2 cp gresult result) =>
         MCompose a (f1->f2) cp gresult (a->result) where
  mcomp f g = \a -> mcomp (f a) g
```

== 测试用例

```haskell
f1 x = Just x
f2 x y = Just (f1 y)
f3 x y z = Just (f2 y z)
f4 x y z u = Just (x + y + z + u)

g (Just x) = show x
```

由此得到：

```haskell
mcomp f1 g :: Show a => a -> [Char]
mcomp f2 g :: Show (Maybe a) => b -> a -> [Char]
mcomp f3 g :: Show (Maybe (Maybe a)) => b -> c -> a -> [Char]
mcomp f4 g :: Num a => a -> a -> a -> a -> [Char]
```

类型看来是正确的，结果也正确：

```haskell
Main> mcomp f1 g () --==> "()"
Main> mcomp f2 g () 1 --==> "Just 1"
Main> mcomp f3 g () 1 'c' --==> "Just (Just 'c')"
Main> mcomp f4 g 1 2 3 4 --==> "10"
```

```haskell
s1 x = x
s2 x y = x * y
s3 x y z = x * y * z
s4 x y z u = x * y * z * u
```

```haskell
Main> mcomp s3 show (1::Int) 2 3 --==> "6"
Main> (s4 `mcomp` show) (1::Int) 2 3 4 --==> "24"
```

再看一个例子：

```haskell
Main> ((\a b c d -> [a,b,c,d]) `mcomp` sum) 1 2 3 4 --==> 10
```
