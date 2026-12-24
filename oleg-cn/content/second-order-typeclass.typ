#import "../common.typ": *

= 按类型类重载的函数：带回溯的二阶类型类编程 <oleg-second-order-typeclass>

#note[原文：#link("https://okmij.org/ftp/Haskell/poly2.txt")[Type-class overloaded functions: second-order typeclass programming with backtracking]，2006 年 11 月 19 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/TypeClass.html#poly2")[Type-class overloaded functions: second-order typeclass programming with backtracking]（已收入本文集的《把类型类用到极致》）。]

函数可以对一整类类型多态。这样的函数（称为 2-多态函数）的每个实例，都用普通的 1-多态方法，以泛型的方式处理许多类型的值，只要这些类型属于该 2-实例的类型类。这样一来，类型类约束就能当作一等的东西来操作。本文还说明怎样写出带回溯的类型类实例：如果一个实例不适用，类型检查器就选“下一个”实例，这里“下一个”有精确的含义。代码只用到 Haskell 的稳定扩展（不可判定的实例和重叠的实例），在 GHC 6.4.1 至 6.8.2 下测试通过。

本文以一个函数为例，其类型（不计约束）为

```haskell
approx_eq :: a -> b -> Bool
```

它可以应用于任意两个类型的值。如果两个参数类型相同，且都属于 `Fractional`，函数就检查两个值在给定的容差 0.5 之内是否相同。对其他数值类型的值，检查它们相差是否不超过 1。对另一类支持相等比较的类型，则用 `Eq` 的 `(==)` 来比较。对其余一切类型，包括两个参数类型不同的情形，`approx_eq` 都返回 `False`。

本文的完整代码见文件 #link("https://okmij.org/ftp/Haskell/poly2.hs")[`poly2.hs`]。

本文的灵感，首先来自泛型编程。在 SYB1 或 Smash 之类的方案里，处理特定类型的（子）项的函数必须是单态的。例如在 SYB1 中，这个要求源于 `TypeRep` 只支持单态类型（另见 `Data.Dynamic` 文档中的说明）。可是人们会希望，比如说，遍历一个项，把一个多态的数值函数应用于其中所有类型属于 `Num` 类的子项，而不必先把函数单态化。其次，Haskell-Cafe 上常有人求这样的函数：对任何 `Fractional` 做一件事，对 `Num` 做另一件事，对类型属于 `Ord` 类的值又做完全不同的事。对这些问题，通常的办法是单态化，即把所需的类型一一列举出来。这样会产生大量样板代码。理想的是，比如说，用一个多态函数处理所有 `Num` 值，不必为每个 `Num` 类型手工实例化这个函数。通常的办法还有一个缺点：如果又需要一个函数，对 `Fractional` 做一件事，对 `Num` 做另一件事，就得把 `Num` 类和 `Fractional` 类的成员重新列举一遍。

下面说明怎样消除这种冗余。类型的类可以#emph[简洁地]描述，还可以使用并和差。这些类可以是封闭的，也可以是开放的（可扩展的）。描述好之后，就能写出任意多个在这些类上重载的函数。函数针对某个类型类的实例，可以用多态函数以泛型的方式处理该类的所有成员。所以，这样的函数是二阶多态的。

类的成员还是得描述，但只需描述一次，一劳永逸。而且所用的记法表达力相当强，以后还可以再给类增添成员。对本文的例子，定义如下的类型类：

```haskell
type Fractionals = Float :*: Double :*: HNil
type Nums = Int :*: Integer :*: AllOf Fractionals :*: HNil
type Ords = Bool :*: Char :*: AllOf Nums :*: HNil
type Eqs  = AllOf (TypeCl OpenEqs) :*: AllOfBut Ords Fractionals :*: HNil

data OpenEqs
instance TypeCls OpenEqs () HTrue -- 以后可以再加别的
```

具体说来，`Eqs` 规定的类包括除 `Fractionals` 之外的所有 `Ords`，再加上开放的 `OpenEqs`。后者目前只含有 `()`，随时可以再加入别的类型。把 `Fractionals` 排除在 `Eqs` 之外，只是为了说明可以这样做，也是为了提示：对 `Fractionals` 作精确的相等比较不可靠。

顺便说一句，下面这个天真的定义通不过类型检查，

```haskell
type Russel = AllOfBut () Russel :*: HNil
```

因为类型同义词不能递归。不过，更精巧的变体却是行得通的，而且结果正如所料。所以，这里说类型的#emph[类]（而不说类型的#emph[集合]），可不是随口说说。

实现是对 HList 的 `Apply` 类的一个相当简单的扩展：

```haskell
class Apply f a r | f a -> r where
  apply :: f -> a -> r; apply = undefined
```

2-多态函数（以及它们的 1-多态特化）都是 `Apply` 类的实例，都用标签（单元素的数据类型）来标识，理由稍后解释。普通的类型类对类型作匹配；要对类型的类作匹配，就需要一个守卫，即判定成员资格的类型函数。如果守卫失败，还得能够“回溯”，选取另一个实例。

先看一个例子：一个简单的 2-多态函数 `a -> Bool`。如果参数的类型属于前面定义的类 `Eqs`，它返回 `True`；对其他任何类型都返回 `False`。

首先引入这个函数的标签：

```haskell
data IsAnEq = IsAnEq
```

接下来定义一对相配的实例。第一个是下面这个类型类的实例：

```haskell
class GFN n f a pred | n f a -> pred
```

它规定了：名为 `f` 的 2-多态函数应用于类型 `a` 的参数时，第 `n` 号实例的守卫是什么。守卫本身也是一个标签，把它 `Apply` 于 `a`，得到 `HTrue` 或 `HFalse`。为什么需要这么多标签，同样稍后就会明白。

```haskell
instance GFN Z IsAnEq a (Member Eqs)
instance Apply (GFnA Z IsAnEq) a Bool where
    apply _ _ = True
```

这里说的是：名为 `IsAnEq` 的函数，其第 `Z` 号实例的守卫是 `(Member Eqs)`，它检验类型 `a` 是否属于类 `Eqs`。如果守卫成功，就把 `(GFnA Z IsAnEq)` `apply` 于参数，得到所要的结果，在这里是 `True`。

第二个实例负责兜底，在守卫 `(Member Eqs)` 失败时适用：

```haskell
-- 默认实例
instance TypeCast pred Otherwise => GFN n IsAnEq a pred
instance Apply (GFnA n IsAnEq) a Bool where
    apply _ _ = False
```

其中成员资格谓词 `Otherwise` 总是成功。现在写

```haskell
test1 = [apply (GFn IsAnEq) (), apply (GFn IsAnEq) (1.0::Double),
         apply (GFn IsAnEq) 'a']
```

它求值为 `[True,False,True]`。别忘了，前面已经明确地把 `Fractionals` 排除在 `Eqs` 之外。

假设要把上面的函数扩展到序对上，也就是说，给定序对 `(x,y)`，如果 `x` 和 `y` 都属于 `Eqs`，就返回 `True`。最简单的办法是相应地扩展类型类 `Eqs`，反正它特意做成了开放的。不过这里换一种做法，以便说明函数 `IsAnEq` 本身就是可扩展的，还可以递归地应用。

添上下面这对实例：

```haskell
instance GFN (S Z) IsAnEq (x,y) Otherwise
instance (Apply (GFn IsAnEq) x Bool,
          Apply (GFn IsAnEq) y Bool)
    => Apply (GFnA (S Z) IsAnEq) (x,y) Bool where
    apply (GFnA f) (x,y) = apply (GFn f) x && apply (GFn f) y
```

它们插在已有的两个实例“之间”。

```haskell
test2 = [apply (GFn IsAnEq) (True,'a'),
         apply (GFn IsAnEq) (1.0::Double,True)]
-- [True, False]
```

现在来看主要的例子，近似相等：对 `Fractionals` 用容差 0.5 比较，对其他 `Nums` 用容差 1 比较，对 `Eqs` 作精确的相等比较。对所有其他类型的值（包括要比较的两个值类型不同的情形），结果都是 `False`。守卫检验的次序显然很重要，因为所有 `Fractionals` 也都是 `Nums`。要想把 `Fractionals` 区分出来，就得先检验它们。

```haskell
data ApproxEq = ApproxEq                -- 定义标签

data PairOf t                           -- 把成员资格提升到序对
instance Apply t x r => Apply (PairOf t) (x,x) r
instance TypeCast r HFalse => Apply (PairOf t) x r

instance GFN Z ApproxEq (x,x) (PairOf (Member Fractionals))
instance (Fractional x, Ord x) =>
    Apply (GFnA Z ApproxEq) (x,x) Bool where
    apply _ (x,y) = abs (x - y) < 0.5

instance GFN (S Z) ApproxEq (x,x) (PairOf (Member Nums))
instance (Num x, Ord x) =>
    Apply (GFnA (S Z) ApproxEq) (x,x) Bool where
    apply _ (x,y) = abs (x - y) < 2

instance GFN (S (S Z)) ApproxEq (x,x) (PairOf (Member Eqs))
instance (Eq x) =>
    Apply (GFnA (S (S Z)) ApproxEq) (x,x) Bool where
    apply _ (x,y) = x == y
```

（对序对的递归从略……）

```haskell
-- 默认实例
instance TypeCast pred Otherwise => GFN n ApproxEq a pred
instance Apply (GFnA n ApproxEq) a Bool where
    apply _ _ = False

-- 方便的缩写
approx_eq x y = apply (GFn ApproxEq) (x,y)
```

```haskell
*Poly2> :t approx_eq
approx_eq :: (Apply (GFn ApproxEq) (a, b) r) => a -> b -> r
```

```haskell
test3 = [approx_eq (1.0::Double) (1.5::Double),
         approx_eq (1.0::Float) (1.1::Float),
         approx_eq (1::Integer) (2::Integer),
         approx_eq (1::Int) True,
         approx_eq (Just ()) [],
         approx_eq ((2::Integer),(2::Integer)) ((1::Integer),(2::Integer)),
         approx_eq ((1::Integer),(2::Integer)) ((1::Integer),(2::Integer)) ]
-- [False,True,True,False,False,True,True]
```

那么，为什么需要这么多标签？为什么要把守卫和实际的计算分放在两个不同的类型类中？

首先，为什么不能像“Smash your boilerplate”中那样，写出下面这样的代码，用真正的函数而不用标签呢？

```haskell
approx_eq2 x y = sapply (scons (undefined::PairOf (Member Fractionals)) eqfrac
                         (scons (undefined::PairOf (Member Nums)) eqnum
                          (scons (undefined::PairOf (Member Eqs))
                           (uncurry (==))
                           snil))) (x,y) False
    where eqfrac (x,y) = abs (x - y) < 0.5
          eqnum (x,y)  = abs (x-y) < 2
```

如果这样写，再写上

```haskell
testeq2 = approx_eq2 (1.0::Double) (1.5::Double)
```

就会得到类型错误：`Ambiguous Eq b constraint`。的确，上面代码中用到 `(==)`，由此产生了约束 `Eq b`。这个 `b` 与 `approx_eq2` 的参数类型没有直接的联系，因为只有守卫 `PairOf (Member Eqs)` 成功时，才会应用函数 `(==)`。所以，一般说来没有直接的办法来实例化类型 `b`，约束 `Eq b` 就一直悬着，最终导致类型错误。

其次，为什么不能把守卫和相应的计算定义在同一个实例里？比如，本可以声明这样一个类型类：

```haskell
class GFN n f a pred b | n f a -> pred, n f a -> b where
    gfn :: n -> f -> a -> b
```

`GFN` 的各个实例把一个 2-多态函数定义为一组子句。子句由参数 `n` 来“编号”，`n` 是一个数码（`Z`、`S Z` 等）。`pred` 是守卫。编号确定了次序，因此如果守卫应用于参数 `a` 时失败（即可以推导出 `Apply guard a HFalse`），就能找到“下一个”实例。可惜，要找到守卫 `pred`，得先选取相应的实例。这里用一连串成功来代替失败：一个接一个地选取实例，直到找到守卫成功的那个。这些实例可能带有约束；一个个选取下来，约束不断累积（构成合取），而这些约束可能相互矛盾。

从这两种行不通的做法，可以看出困难在哪里。2-多态函数分情形定义，每种情形一般是一个 1-多态函数，各自带有一组约束。必须确保，2-多态函数取的是这些约束的#emph[不交]并，而不是交。因此，除非已经选定某个 1-多态情形（守卫成功了），否则就不能去求解相应的约束。本文的办法正是这样。注意在上面 `ApproxEq` 的各个情形中，`GFN` 的实例都不带约束。相应的 `Apply` 实例确实有约束，但幸运的是，只有当守卫成功、选中该实例时，这些约束才起作用。诀窍就在于推迟施加约束。像 `ApproxEq` 这样的标签#emph[代表]一组约束，本身却不带任何实际的约束，这一点正好可以利用。说到底，玩的是记号与指称之间的区别。

守卫和相应的计算必须分散在两个实例里，这一点不那么令人满意。幸好类型系统会监督两者保持一致，也就是说，守卫放行的类型不会超出实际计算所能处理的范围。

最后，用这 14 行实现来结束本文，似乎很合适。带有更多例子的完整代码见上面给出的网址。

```haskell
newtype GFn f    = GFn f
newtype GFnA n f = GFnA f

newtype GFnTest n f flag = GFnTest f

instance (GFN Z f a pred, Apply pred a flag,
          Apply (GFnTest Z f flag) a b)
    => Apply (GFn f) a b where
    apply (GFn f) a = apply ((GFnTest f)::GFnTest Z f flag) a

instance Apply (GFnA n f) a b           -- 守卫成功
    => Apply (GFnTest n f HTrue) a b where
    apply (GFnTest f) a = apply ((GFnA f) :: GFnA n f) a

instance (GFN (S n) f a pred, Apply pred a flag, -- 否则选下一个实例
          Apply (GFnTest (S n) f flag) a b)
    => Apply (GFnTest n f HFalse) a b where
    apply (GFnTest f) a = apply ((GFnTest f)::GFnTest (S n) f flag) a
```
