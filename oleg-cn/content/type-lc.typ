#import "../common.typ": *

= 可计算的类型（一）：有类型的 lambda 与类型闭包 <oleg-type-lc>

#note[原文：#link("https://okmij.org/ftp/Haskell/TypeLC.lhs")[On computable types. I. Typed lambda and type closures]，2006 年 9 月 14 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/dependent-types.html#computable-types")[Applications of computable types]（已收入本文集的《近似的依赖类型程序设计》）。]

这一系列帖子讨论，在现今的 Haskell 中作任意的类型／kind 层面的计算，并用这样算出的类型给项赋予签名，以及驱动重载函数的选择。本文是第一篇。我们可以把类型 `TD N` 定义为深度为 `fib(N)` 的树的类型，再为这个类型的树实例化 `read` 函数。类型计算大体上用一门函数式语言来表达，它与 Haskell 本身不无相似之处。

本文实现按值调用的 lambda 演算，带有布尔值、自然数和分情形分析。我们的实现除了简单，还有一个突出的特点：居于首位的是类型应用，而不是抽象。尽管如此，闭包和高阶函数表示起来却轻而易举。函数的参数使用正式的名字（而不是 de Bruijn 索引），却不需要生成新名字、比较名字和 α 转换。没有显式的环境，因而不需要传播和搜索环境，却可以部分应用函数。

我们的实现从根本上依赖于多态与抽象的联系，并充分利用 Haskell 中隐含的类型 lambda。代码之所以平凡，是因为实现 lambda 演算所需的大部分工作，类型检查器已经做了。

代码的确相当简单，通用的部分只有三行：

```haskell
instance E (F x) (F x)
instance (E y y', A (F x) y' r) => E ((F x) :< y) r
instance (E (x :< y) r', E (r' :< z) r) => E ((x :< y) :< z) r
```

第一行说，抽象求值为自身；第二行执行可约式；第三行递归地寻找可约式。尽管如此，我们仍能写出（而且已经写出了）部分应用、不动点组合子、Fibonacci 函数，以及 S 和 K 组合子。顺便说一句，S 组合子的实现也是三行，其中两行构造闭包（部分应用），第三行执行大家熟悉的 S 规则。

```haskell
instance A (F CombS) f (F (CombS,f))
instance A (F (CombS,f)) g (F (CombS,f,g))
instance E (f :< x :< (g :< x)) r => A (F (CombS,f,g)) x r
```

再顺便说一句，这段代码看来是如下事实的最短证明：带有 undecidable instances（不可判定的实例）扩展的 Haskell 类型系统，的确是图灵完备的。不动点组合子需要这个扩展，而不动点组合子也出现在 Luca Cardelli 1988 年的手稿所描述的系统中：

#link("http://lucacardelli.name/Papers/PhaseDistinctions.pdf")

他写道：“这里我们推广了常量表达式的语言，使之包含有类型的 lambda 抽象、应用和递归（由于有递归，我们不要求编译时的计算一定终止）。”［第 9 页］

本文就是全部的代码，它能在 GHC 6.4.1 至 6.8.2 上运行（本来在 Hugs 中也很可能可以运行，可惜 Hugs 不喜欢 `:<` 这样的中缀类型构造子）。

```haskell
{-# LANGUAGE TypeOperators, PatternSignatures, EmptyDataDecls, Rank2Types #-}
{-# LANGUAGE FlexibleContexts, FlexibleInstances, ScopedTypeVariables  #-}
{-# LANGUAGE MultiParamTypeClasses, FunctionalDependencies #-}
{-# LANGUAGE UndecidableInstances #-}
module TypeLC where
```

== 函数与应用

首先定义几个常量

```haskell
data HTrue  = HTrue
data HFalse = HFalse

data Zero = Zero
data Su a = Su a
```

函数（即可应用的东西）的标记：

```haskell
data F x
```

以及应用器

```haskell
class A l a b | l a -> b
```

`A l a b` 的意思是，`l` 所表示的可应用的东西应用于 `a`，得到 `b`。

令人惊讶的是，这就已经能用了。我们来定义布尔函数 Not

```haskell
data FNot
```

用分情形分析：

```haskell
instance A (F FNot) HTrue  HFalse
instance A (F FNot) HFalse HTrue
```

下一个函数是布尔函数 And。它接受两个参数，因此现在必须处理柯里化。

```haskell
data FAnd
```

把 And 应用于一个参数，就造出闭包，等待第二个参数。

```haskell
instance A (F FAnd) x (F (FAnd,x))
```

收到第二个参数时，就能够产生结果了。仍然用分情形分析。

```haskell
instance A (F (FAnd,HTrue))  a  a
instance A (F (FAnd,HFalse)) a  HFalse
```

人们普遍认为抽象“更基本”，流行语“终极 lambda”（Lambda the Ultimate）就反映了这一点。在我们的系统中，基本的是应用。抽象是尚未应用的应用，而它本身是一等的值。类 `A` 定义函数的意义，`A` 的实例就成了函数（子句）的定义。

== 求值

我们已经处理了简单的表达式和可应用的东西。现在来构造一连串的应用，并定义相应的大步语义。引入应用的语法：

```haskell
data f :< x
infixl 1 :<
```

以及大步求值函数：

```haskell
class E a b | a -> b
```

常量求值为自身

```haskell
instance E HTrue HTrue
instance E HFalse HFalse
instance E Zero Zero
```

抽象是值，因此求值为自身

```haskell
instance E (F x) (F x)
```

大家熟悉的应用规则

```haskell
instance (E y y', A (F x) y' r) => E ((F x) :< y) r
instance (E (x :< y) r', E (r' :< z) r) => E ((x :< y) :< z) r
```

其他的特殊规则

```haskell
instance E x x' => E (Su x) (Su x')
```

全部内容就是这些，本文余下的部分是测试。第一个测试在类型层面上等价于下面的函数：

```haskell
testb x = and (not x) (not (not x))
```

在类型层面上，它看上去也没有多大不同：

```haskell
type Testb x =
    E (F FAnd :< (F FNot :< x) :< (F FNot :< (F FNot :< x))) r => r
testb1_t = undefined :: Testb HTrue
testb1_f = undefined :: Testb HFalse
```

== 不动点组合子与加法

引入应用序不动点组合子

```haskell
data Rec l
instance E (l :< (F (Rec l)) :< x) r => A (F (Rec l)) x r
```

再定义两数之和

```haskell
fix f = f (fix f)
vsum = fix (\self n m -> case n of 0 -> m
                                   (n+1) -> 1 + (self n m))
```

在类型层面上，它是这样的

```haskell
data FSum'            -- 先定义非递归的函数

instance A (F FSum') self (F (FSum',self))
instance A (F (FSum',self)) n (F (FSum',self,n)) -- 构造闭包
instance A (F (FSum',self,Zero)) m m
instance E (self :< n :< m) r => A (F (FSum',self,(Su n))) m (Su r)

type FSum  = Rec (F FSum')   -- 现在打好这个结
```

定义几个样例数之后，就可以把它们相加

```haskell
type N0 = Zero; type N1 = Su N0; type N2 = Su N1; type N3 = Su N2
(n0::N0, n1::N1, n2::N2, n3::N3) = undefined

test_sum :: E (F FSum :< x :< y) r => x -> y -> r
test_sum = undefined

test_sum_2_3 = test_sum n2 n3
```

```haskell
*TypeLC> :t test_sum_2_3
test_sum_2_3 :: Su (Su (Su (Su (Su Zero))))
```

最后是标准的测试，即 Fibonacci 数

```haskell
vfib = fix(\self n -> case n of 0 -> 1
                                1 -> 1
                                (n+2) -> (self n) + (self (n+1)))
```

```haskell
data Fib'

instance A (F Fib') self (F (Fib',self))    -- 构造闭包
instance A (F (Fib',self)) Zero (Su Zero)
instance A (F (Fib',self)) (Su Zero) (Su Zero)
instance E (F FSum :< (self :< n) :< (self :< (Su n))) r
    => A (F (Fib',self)) (Su (Su n)) r


type Fib  = Rec (F Fib')
test_fib :: E (F Fib :< n) r => n -> r
test_fib = undefined

test_fib_5 = test_fib (test_sum n3 n2)
```

== S 和 K 组合子

最后，写出 S 和 K 组合子，以演示我们的演算是组合完备的

```haskell
data CombK
instance A (F CombK) a (F (CombK,a))
instance A (F (CombK,a)) b a

data CombS
instance A (F CombS) f (F (CombS,f))
instance A (F (CombS,f)) g (F (CombS,f,g))
instance E (f :< x :< (g :< x)) r => A (F (CombS,f,g)) x r
```

几个例子：SKK 是恒等函数

```haskell
type Test_skk x = E (F CombS :< F CombK :< F CombK :< x) r => r
test_skk1 = undefined:: Test_skk HTrue
```

以及数在 SK 演算中的表示。表达式 `(F FSum :< Su Zero)` 是求和函数对 1 的部分应用。

```haskell
type CombZ   = F CombS :< F CombK
type CombSu  = F CombS :< (F CombS :< (F CombK :< F CombS) :< F CombK)
type CombTwo = CombSu :< (CombSu :< CombZ)
test_ctwo :: E (CombTwo :< (F FSum :< Su Zero) :< Zero) r => r
test_ctwo = undefined
```

== 显示

为了能够显示，定义 `Show` 的实例。定义实例的方式使得并不需要值。

```haskell
instance Show HTrue  where show _ = "HTrue"
instance Show HFalse where show _ = "HFalse"
class Nat a where fromNat :: a -> Integer
instance Nat Zero where fromNat _ = 0
instance Nat x => Nat (Su x) where fromNat _ = succ (fromNat (undefined::x))
instance Show Zero  where show _ = "N0"
instance Nat x => Show (Su x) where
    show x = "N" ++ (show (fromNat x))
```
