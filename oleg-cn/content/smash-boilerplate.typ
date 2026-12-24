#import "../common.typ": *

= 粉碎样板代码，不用类，也不用 Typeable <oleg-smash-boilerplate>

#note[原文：#link("https://okmij.org/ftp/Haskell/smash-first.txt")[Smash your boiler-plate without class and Typeable]，2006 年 8 月 10 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/generics.html#Smash")[Smash along your boilerplate]（已收入本文集的《Haskell 中的数据泛型与数据可扩展程序设计》）。]

这是一种新的泛型编程方法。它的威力足以遍历一个项，返回另一个类型不同的项，后者的类型由原来那个项的类型或结构决定。例子是一个泛型函数，它把任意项中的所有 `Float` 都换成 `Double`。

这种方法兼有最初的“Scratch your boilerplate”（SYB1，发表于 TLDI 2003）和它的第三版 SYB3（ICFP05）的特点：

- 像 SYB1 一样，泛型函数是普通函数，而不是类型类的方法。与 SYB3 不同，这个库的最终用户不必定义任何类型类，也不需要递归实例之类的扩展；
- 与 SYB1 不同，既不需要 `Typeable`，也不需要（安全的）类型转换；
- 与 SYB1 和 SYB3 都不同，不需要高秩类型；
- 像 SYB3 一样，库需要重叠的实例和不可判定的实例。与 SYB3 不同，最终用户不需要这些扩展。其实，它们只用在库的一小部分里，也就是 `TypeEq` 的实现。

这种方法的精髓，在于#emph[类型层面的] typecase。它的灵感来自“最深处的函子”：

#link("https://okmij.org/ftp/Haskell/typecast.html#deepest-functor")（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）

本文和代码从与单中杰的讨论中获益良多，标题也是单中杰建议的。

泛型函数由特定部分和泛型部分组成。特定部分说明输入的项恰好是某个特定类型时该怎么办，泛型部分说明其他所有的项该怎么办。特定部分就是由普通函数组成的 HList，各个函数的参数类型不同。如果输入项的类型与列表中某个函数的参数类型相符，就应用那个函数；如果没有特定函数适用，就执行泛型动作，它隐含在遍历策略之中（例如，把泛型函数应用于各个子项，再归并结果）。

最初的 SYB1 论文介绍的泛型编程，引入了两个基本想法：

- 像 `gmapQl op seed f term` 这样的泛型函数：它遍历任意的项，把用户定义的函数 `f` 应用于每个子项，再用左结合的运算符 `op` 归并结果；
- 对任意类型的（子）项作变换的泛型函数 `f`。这种变换由两部分组合而成：若干特定的变换（只适用于某些特定类型的值），以及一个用于其他所有类型的、泛型的默认变换。

在 SYB1 中，函数 `gmapQl` 实现为类 `Data` 的方法，SYB 库为所有（有意思的）类型提供了实例。函数 `f` 则本质上是一个“typecase”运算符，用来把某个特定类型同其余类型区分开。SYB 依靠运行时的 typecase，它取决于类型的运行时表示，而这种表示由类型类 `Typeable` 提供。这个类型类还有一个方法 `cast`，能把“泛型类型”的值安全地转换成特定类型的值。

其实，#emph[类型层面的] typecase 在 Haskell 中一直存在（尽管在 HList 之前，也许没人意识到这一点）。这种 typecase 不需要任何 `cast` 操作，它就是类型相等谓词 `TypeEq`。

这里考虑两类泛型函数。第一类接受一个项，返回某个固定类型的值。例子是泛型的 `size` 函数，它计算项中数据构造子的个数，并为特定类型（如字符串）的值指定特定的大小。第二类接受一个项，返回一个可能不同的项，不仅值不同，类型也可能不同。例如，把 `Float` 换成 `Double` 或反过来，或者把复杂的项中所有整数元组都换成两个元素的数组。

第一个例子用到泛型查询函数 `gmapq`，它按深度优先次序递归地遍历项，并把归并函数应用于由子项结果组成的列表。先定义一个函数，计算任意项中数据构造子和原语类型的值的个数：

```haskell
gsize a = gmapq SNil (\l -> 1 + sum l) a
test1 = gsize (1::Int) -- 1
test2 = gsize [1::Int,2,3] -- 7 == 3 个整数 + 3 个 (:) + 1 个 []
test3 = gsize "abc" -- 7，同上，只是把 Int 换成 Char
test4 = gsize ["abc"] -- 9：多一个 (:) 和一个 []
```

现在对字符串特殊对待：规定每个字符串的大小为 999。只需对 `gsize` 稍作修改：

```haskell
gsize' a = gmapq (SCons (\ (_::String) -> (999::Int)) SNil) (succ . sum) a
test1' = gsize' (1::Int)
test2' = gsize' [1::Int,2,3] -- 7
test3' = gsize' "abc" -- 999
test4' = gsize' ["abc"] -- 1001
```

再看另一个例子：检查给定的数据结构中，是否有某处含有字母 `'a'`（或者编码等于 `'a'` 的整数）：

```haskell
hasa a = gmapq (SCons (== 'a') (SCons (== (fromEnum 'a')) SNil)) or a
testh = (hasa ('x',False),
         hasa ('x',97::Int), hasa 'a', hasa [[["cde"],["abc"]]])
-- (False,True,True,True)
```

至于泛型的项变换，以下面这个项为例：

```haskell
term1 = ([1::Int,2], (True,('2',[(3::Int,4::Int)])))
```

把项中的所有整数加一：

```haskell
inci a = gtmapq (HCons (\ (x::Int) -> x + 1) HNil) a
testi1 = inci term1
-- 结果： ([2,3],(True,('2',[(4,5)])))
```

把所有的 `Int` 元组 `(x,y)` 换成数组 `[x,y]`，并把所有布尔值取反：

```haskell
p2l a = gtmapq (HCons (\ (x::Int,y) -> [x,y]) (HCons not HNil)) a
test_p2l = p2l term1
-- 结果： ([1,2],(False,('2',[[3,4]])))
```

把各处的 `Int` 都换成 `Double`：

```haskell
i2d a = gtmapq (HCons (fromIntegral::Int->Double) HNil) a
test_i2d = i2d term1
-- 结果： ([1.0,2.0],(True,('2',[(3.0,4.0)])))
```

完整的实现连同例子见

#link("https://okmij.org/ftp/Haskell/syb4.hs")

下面是 `gmapq` 实现的关键部分。首先，引入由函数 `a->w` 组成的异质列表，其中所有函数的返回类型都是 `w`，参数类型 `a` 则可以各不相同。返回类型相同这条性质，由数据类型的构造方式来保证。

```haskell
data SNil w = SNil
data SCons a b w = SCons (a->w) (b w)
```

给定类型为 `a` 的数据，先检查函数列表 `spec w` 中有没有参数类型为 `a`、因而能应用于它的函数。有，就应用它；没有，就返回默认值，也就是 `sapply` 的第三个参数。

```haskell
class SApply spec a where
    sapply :: spec w -> a -> w -> w

instance SApply SNil a where
    sapply _ _ deflt = deflt

instance (TypeEq a a' bf, SApply' bf (SCons a' r) a)
    => SApply (SCons a' r) a where
    sapply = sapply' (undefined::bf)

class SApply' bf spec a where
    sapply' :: bf -> spec w -> a -> w -> w

instance SApply' HTrue (SCons a r) a where
    sapply' _ (SCons p _) x _ = p x

instance SApply r a => SApply' HFalse (SCons a' r) a where
    sapply' _ (SCons _ r) x deflt = sapply r x deflt
```
