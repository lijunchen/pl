#import "../common.typ": *

= 以类为参数的类，以及类型层面的对数 <oleg-peano-arithm>

#note[原文：#link("https://okmij.org/ftp/Haskell/PeanoArithm.lhs")[Class-parameterized classes, and the type-level logarithm]，2006 年 2 月 2 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/TypeClass.html#peano-arithm")[Class-parameterized classes, and the type-level logarithm]（已收入本文集的《把类型类用到极致》）。]

类型层面的 Peano 数码上，可以定义三元的加法、乘法和乘方关系，它们可逆而且终止，#emph[任何]两个运算数都决定第三个。我们还给出可逆的阶乘关系。这样就有了 Peano 数码上的全部常见算术运算，包括以 n 为底的离散对数、n 次方根和阶乘的逆。求逆的方法可以用于（类型层面的）数码的任何表示，不论是二进制还是十进制。

此外，求逆器本身是通用的：它是类型类函数，也就是说，是以所要“求逆”的类型类为参数的类型类。Haskell′ 上曾有提议，要给类型和类以平等的权利。在 Haskell98 加多参数类型类中，从实用的角度说，类已经是一等的了。很容易定义类型类上的（可能是高阶的）类型函数。

Ashley Yakeley 写道：

#quote(block: true)[
我知道，至少对自然数通常的 Peano 表示，可以用带有两个函数依赖的单个类来表示加法和减法（因为类表示类型之间的关系，而不是类型上的函数）。
]

甚至对十进制的类型数码也能这样做，参看关于以数为参数的类型的论文（已收入本文集的《以数为参数的类型》）。不过还可以做得更好：可以有#emph[三个]函数依赖，使类型类的任何两个运算数都决定第三个。关键的洞见，来自 2003 年 11 月 10 日晚上与单中杰和 Gregory Price 的一次谈话。

虽然对 ground 数码，我们的计算算法保证终止，但是往往需要对实例作全局分析才能看出这一点。因此，只好求助于不可判定实例的扩展。

```haskell
{-# OPTIONS -fglasgow-exts #-}
{-# OPTIONS -fallow-undecidable-instances #-}

module PeanoArithm where

data Z
data S a
__ = __
```

== 加法

首先定义半和关系，它只有两个函数依赖：

```haskell
class Sum2 a b c | a b -> c, a c -> b
instance Sum2 Z a a
instance Sum2 a b c => Sum2 (S a) b (S c)
```

再加上第三个依赖。就这么简单。

```haskell
class Sum a b c | a b -> c, a c -> b, b c -> a
instance (Sum2 a b c, Sum2 b a c) => Sum a b c
```

定义几个数之后，

```haskell
add:: Sum a b c => a -> b -> c
add = __

type One = S Z
type Two = S (S Z)

zero = __ :: Z
one = __ :: One
two = __ :: Two
three = add one two
n4    = add two two
```

就可以看到，类型检查器的确会做加减法：

```haskell
ta1 = \x -> (add three x `asTypeOf` three)
ta2 = \x -> (add x two `asTypeOf` three)
-- ta3 = \x -> (add three x `asTypeOf` two)  -- 失败
```

```haskell
*PeanoArithm> :t ta1
ta1 :: Z -> S (S (S Z))
*PeanoArithm> :t ta2
ta2 :: S Z -> S (S (S Z))
```

== 乘法与通用的求逆器

转到乘积之前，先引入几个工具

```haskell
class NLE x y
instance Sum2 x a y => NLE x y

class Mul a b c | a b -> c  -- 单个依赖的乘法
instance Mul Z b Z
instance (Mul a b c', Sum c' b c) => Mul (S a) b c  -- (a+1)*b = a*b + b
```

关系 `NLE x y` 成立，是指 `x` 小于或等于 `y`，也就是说，存在数码 `a`，它与 `x` 之和是 `y`。

现在引入通用的求逆器，它对定义在全体自然数上的算术函数求逆。求逆器以所要求逆的数值函数（即类型类）为参数。这些类的类型，由下面的类来定义。它把类型映射到类（另见 HList 论文）：

```haskell
class Registry clas a b c | clas a b -> c
```

求逆器，即那个类型类函数，平凡得让我都不好意思讨论它。它就是简单的 for 循环。

```haskell
class Inv clas init limit a b c | clas init a b -> c
instance (NLE x limit, Registry clas x b a', Sum2 a' r a,
          Inv' r clas x limit a b c)
    => Inv clas x limit a b c
class Inv' r clas x limit a b c | r clas x a b -> c
instance Inv' Z clas x limit a b x            -- 找到了
instance Inv clas (S x) limit a b c           -- 尝试下一个 x
    => Inv' (S r) clas x limit a b c
```

除法定义为乘法的逆：

```haskell
data RegMul
instance Mul a b c => Registry RegMul a b c

class Div m n q | m n -> q          -- m = n * q
instance Inv RegMul Z m m n q => Div m n q
```

把 `Inv` 部分应用于合适的运算数，就得到 `Div` 关系。

```haskell
pdiv :: Div a b c => a -> b -> c
pdiv = __

-- 只有所有的依赖都存在时……
class Product a b c | a b -> c, a c -> b, b c -> a
instance (Mul a b c, Div c b a, Div c a b) => Product a b c

prod:: Product a b c => a -> b -> c
prod = __
```

现在类型检查器会做乘除法了

```haskell
n6 = prod two three
tm1 = \x -> (prod three x `asTypeOf` n6)
tm2 = \x -> (prod x two `asTypeOf` n6)
-- tm3 = \x -> (prod x n4 `asTypeOf` n6)
tm4 = \x -> (prod x n6 `asTypeOf` n6)
-- tm5 = \x -> (prod x zero `asTypeOf` n6)
tm6 = \x -> (prod x zero `asTypeOf` zero)
```

推断出的类型是

```haskell
tm1 :: S (S Z) -> S (S (S (S (S (S Z)))))
tm2 :: S (S (S Z)) -> S (S (S (S (S (S Z)))))
tm4 :: S Z -> S (S (S (S (S (S Z)))))
```

注释掉的测试会引起类型错误。

== 乘方、对数和方根

乘方轻而易举：

```haskell
class Raise b e c | b e -> c  -- c = b ^ e
instance Raise a Z (S Z)
instance (Raise b e c', Mul b c' c) => Raise b (S e) c
```

对数和 n 次方根，是（部分应用了的）乘方的两个逆。定义每个只需要几行

```haskell
data RegRaiseI
instance Raise b a c => Registry RegRaiseI a b c

class Log n b e | n b -> e  -- e = log_b n
instance Inv RegRaiseI Z n n b e => Log n b e

data RegRaise
instance Raise a b c => Registry RegRaise a b c

class Root a b c | a b -> c  -- c 是 a 的 b 次方根
instance Inv RegRaise Z a a b c => Root a b c
```

引入完整的乘方关系

```haskell
class Exp b e c | b e -> c, b c -> e, e c -> b
instance (Raise b e c, Log c b e, Root c e b) => Exp b e c

pexp:: Exp a b c => a -> b -> c
pexp = __
```

并测试它

```haskell
n8 = add n4 n4
n9 = prod three three
te1 = pexp three two
te2 = \x -> (pexp two x `asTypeOf` (add n8 n8))
te3 = \x -> (pexp x three `asTypeOf` n8)
-- te4 = \x -> (pexp x three `asTypeOf` n6)
te5 = \x -> (pexp three x `asTypeOf` three)
```

```haskell
*PeanoArithm> :t te2
te2 :: S (S (S (S Z)))
       -> S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S Z)))))))))))))))
*PeanoArithm> :t te3
te3 :: S (S Z) -> S (S (S (S (S (S (S (S Z)))))))
```

的确，4 是 16 的以 2 为底的对数，2 是 8 的立方根。

== 阶乘

走到这一步，就不可能避开阶乘及其逆了（作为 Haskell 程序员进一步进化的证据）

```haskell
class FactF a b | a -> b
instance FactF Z (S Z)
instance (FactF a b', Mul (S a) b' b) => FactF (S a) b

data RegFact
instance FactF a c => Registry RegFact a b c

class FactR a c | a -> c    -- Fact 的逆
instance Inv RegFact (S Z) a a Z c => FactR a c

class Fact a b | a -> b, b -> a
instance (FactF a b, FactR b a) => Fact a b

fact :: Fact a b => a -> b
fact = __
```

```haskell
-- :t fact n4

*PeanoArithm> :t \x -> (fact x  `asTypeOf` (prod n4 n6))
\x -> (fact x  `asTypeOf` (prod n4 n6)) :: S (S (S (S Z)))
           -> S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S (S Z)))))))))))))))))))))))
```

的确，24 的逆阶乘是 4。它只花了一瞬间。

这个习题的实际成果，是给 Haskell 的类型检查器创建了一套基准测试，例如计算 720 的逆阶乘。也许编程语言性能大赛（shoot-out）应当增设类型检查速度的项目。

在类型层面上实现 RSA，就留待将来吧。

```haskell
-- 这只用于打印
class Nat a where nat :: Num b => a -> b
instance Nat Z where nat _ = 0
instance Nat a => Nat (S a) where nat _ = 1 + (nat (__::a))
```
