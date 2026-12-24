#import "../common.typ": *

= Haskell 中参数个数可变的函数 <oleg-vararg-fn>

#note[原文：#link("https://okmij.org/ftp/Haskell/vararg-fn.lhs")[Functions with the variable number of (variously typed) arguments]，由 2004 年 6 月 1 日至 8 日发布在 Haskell 和 Haskell-Cafe 邮件列表上的几篇帖子整理而成。索引页条目见 #link("https://okmij.org/ftp/Haskell/polyvariadic.html#polyvar-fn")[Functions with the variable number of (variously typed) arguments]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）。]

== 动机

2004 年 6 月 1 日，Ben Yu 在 Haskell 邮件列表的帖子“how to write a list builder? fixpoint?”中写道：

#quote(block: true)[
能不能写一个构造列表 `[a]` 的函数，使我可以把 `[a,b,c,d]` 写成 `getBuilt $ build a b c d`？
]

这个问题实质上是问，在 Haskell 中能不能写多变元函数。乍一看，答案似乎是否定的。的确，Ralf Hinze 和 Johan Jeuring 的文章“The Web”（JFP，Functional Pearl）脚注 2 说：“由于 Haskell 目前不支持定义参数个数可变的函数，Web 库只提供 con0，……，con_max，其中 max 是某个固定的上界。”本文表明，带有最常见扩展（多参数类型类和函数依赖）的 Haskell，其实一直都支持参数个数不定的函数。

而且，实现只需要寥寥几行。

== 实现

```haskell
{-# OPTIONS -fglasgow-exts #-}

module VarArg where
import Data.FiniteMap   -- 用于下面的一个例子

class BuildList a r  | r-> a where
    build' :: [a] -> a -> r

instance BuildList a [a] where
    build' l x = reverse$ x:l

instance BuildList a r => BuildList a (a->r) where
    build' l x y = build'(x:l) y

--build :: forall r a. (BuildList a r) => a -> r
build x = build' [] x
```

全部代码就是这些。它在 GHC 和 Hugs 中都能运行。

```haskell
*VarArg> build True :: [Bool]
[True]

*VarArg> build True False :: [Bool]
[True,False]

*VarArg> build True False False ++ build True False False
[True,False,False,True,False,False]

*VarArg> build 'a' 'b' 'c' 'd' 'e' :: [Char]
"abcde"

*VarArg> build (1::Int) (2::Int) :: [Int]
[1,2]

*VarArg> build (1::Int) (2::Int) (3::Int) :: [Int]
[1,2,3]
```

注意，末尾的类型标注 `[Bool]`，或者类似的提示，是必需的：它是列表的定界符。谁能想到，类型标注竟能扮演 `Nil` 的角色……

还必须注意，对于函数 `build'`，决定其参数类型的，是它的 continuation 的类型。

== 多变元函数是一等的

多变元函数是一等的，可以作为参数传给其他函数。不过应当记住，多变元函数其实是类方法，因此是多态的。接受多态函数并且多态地使用它的函数，具有高秩类型。高秩类型（一般说来）无法推断，必须显式声明。单中杰的综述“Sexy types in action”（ACM SIGPLAN Notices 39(5):15-22, 2004）非常详细地讨论了这个问题：

#link("http://www.eecs.harvard.edu/~ccshan/cs252/usage.pdf")

下面的代码演示怎样把上面的函数 `build` 作为参数传给其他函数，并以可变的参数个数来使用这个参数。

```haskell
-- 高秩类型，必须写出签名
use_build::(forall r a. (BuildList a r) => a -> r)
           -> x -> x -> x -> x -> [[x]]
use_build bb a b c d =
  let t1 = bb a
      t2 = bb a b
      t3 = bb a b c
      t4 = bb a b c d
      t5 = bb a b c d a
 in [t1,t2,t3,t4,t5]

test_ub = use_build build 'a' 'b' 'c' 'd'

-- *VarArg> test_ub
-- ["a","ab","abc","abcd","abcda"]
```

下面的例子演示 `build` 作为一等对象的另一个侧面，即把它存放在数据结构中。这段代码所需的签名也更少。在这个例子中，`build` 构造它自己。这个函数真是有不少面孔……

```haskell
data W = W (forall r a. (BuildList a r) => (a->r))

test2 = let t1 = build (W build)
            t2 = build (W build) (W build)
            t3 = t1 ++ t2
            f (W b) = b (1::Int) ++
                      b (1::Int) (2::Int) ++
                      b (1::Int) (2::Int) (3::Int)
        in map f t3
```

```haskell
*VarArg> test2
[[1,1,2,1,2,3],[1,1,2,1,2,3],[1,1,2,1,2,3]]
```

== 参数个数可变、类型有别

下面这个简单的变体，定义了构造关联列表或有限映射的多变元函数：

```haskell
class Builder2 c a b r | r -> a where
  build2 :: (a->b->c a b->c a b) -> c a b -> a -> b -> r
instance Builder2 c k v (c k v) where
  build2 acc seed k v = acc k v seed
instance Builder2 c a b r => Builder2 c a b (a->b->r) where
  build2 acc seed a b x y = build2 acc (acc a b seed) x y

newtype AL a b = AL [(a,b)] deriving Show

test_bb1::AL String Bool
test_bb1 = build2 (\x y (AL l) -> AL $ (x,y):l) (AL []) "a" True "b" False

test_bb2:: FiniteMap String Bool
test_bb2 = build2 (\x y m -> addToFM m x y) emptyFM
           "a" True "b" False "c" True
```

函数 `build2` 不仅参数个数可变，而且这些参数甚至不必具有相同的类型。

== 参数个数可变、类型真正各异

参数个数可变而类型各异的函数，在创建列表、记录等强类型的异质汇集时尤其有用：

#link("http://homepages.cwi.nl/~ralf/HList/")

下面是 HList 论文（Haskell Workshop，2004）所附源代码的一个片段：

```haskell
HList> let x = hBuild True in hEnd x
HCons True HNil

HList> let x = hBuild True 'a' in hEnd x
HCons True (HCons 'a' HNil)

HList> let x = hBuild True 'a' "ok" in hEnd x
HCons True (HCons 'a' (HCons "ok" HNil))

HList> hEnd (hBuild (Key 42) (Name "Angus") Cow (Price 75.5))
HCons (Key 42) (HCons (Name "Angus") (HCons Cow (HCons (Price 75.5) HNil)))

HList> hEnd (hBuild (Key 42) (Name "Angus") Cow (Price 75.5)) == angus
True
```

这里用了平凡的函数 `hEnd` 来终止列表：

```haskell
hEnd t@(HCons x y) = t
```

注意：

- `x :: HCons a b` 的意思是 `forall a b. x :: HCons a b`；
- `hEnd x` 的意思是 `exists a b. x :: HCons a b`。

== 它是怎样工作的？

#quote(block: true)[
看来关键在于，类型检查器能够区分函数应用与表达式的其他用法？
]

的确，诀窍很简单，不过是基本的类型检查而已。回想一下 `build'` 的定义

```haskell
class BuildList a r  | r-> a where
build' :: [a] -> a -> r

instance BuildList a [a] where
build' l x = reverse$ x:l

instance BuildList a r => BuildList a (a->r) where
build' l x y = build'(x:l) y
```

考虑表达式

```haskell
build' [] 'a' 'b' ++ []
```

或者用更抽象的语法来写

```haskell
(++) ((build' [] 'a') 'b') []
```

我们使用大家熟悉的定型规则

```
G |- e1: t1->t2    G |- e2: t1  <===> G |- (e1 e2) : t2
```

其中 G 是定型环境（它把类型与表达式 `e1` 和 `e2` 中自由出现的变量联系起来）。这条定型规则可以在两个方向上应用。

运算符 `(++)` 的类型是 `[t1] -> [t1] -> [t1]`。根据这一事实，应用两次定型规则，就推断出 `((build' [] 'a') 'b')` 的类型是 `[t1]`，`[]` 的类型是 `[t1]`，因此整个表达式的类型是 `[t1]`。我们已经推断出

```haskell
((build' [] 'a') 'b') :: [t1]
```

反方向应用这条规则，就得到

```haskell
(build' [] 'a'):: t3->[t1]   'b':: t3
```

又因为 `'b'` 的类型是 `Char`，`t3` 与 `Char` 合一，得到

```haskell
(build' [] 'a') :: Char->[t1]
```

再应用几次定型规则，就得到

```haskell
[]:: t4
'a' :: t5
build':: t4 -> t5 -> (Char->[t1])
```

或者

```haskell
[]::t4
build' :: t4 -> Char -> (Char->[t1])
```

由类 `BuildList` 的声明可知

```haskell
build' :: [a] -> a -> r
```

让这两个签名合一，得到

```haskell
build' :: [Char] -> Char -> (Char->[t1])
```

`BuildList` 的两个实例中，显然是第二个匹配。函数依赖 `r->a` 实质上告诉我们，`r` 是选择实例时的主键。也就是说，如果用 `(Char->[t1])` 与实例的第二个参数匹配，并找到了匹配的实例，就可以肯定它是唯一匹配的实例，不管将来还会添加多少实例，也不管其他模块中有多少实例。因此，我们就认定第二个实例，给原来表达式中的 `build'` 赋予类型

```haskell
build'_2 :: [Char] -> Char -> (Char->[t1])
```

然而，`BuildList` 的第二个实例含有项 `build' (x:l) y`，又要给它定型。已知

```haskell
(x:l)::[Char]
(build' (x:l) y)::[t1]
```

用同一条定型规则，由此确定

```haskell
build'::[Char] -> t6 -> [t1]
```

或者，与 `build'` 的签名合一，得到

```haskell
build'::[Char] -> Char -> [t1]
```

再次寻找 `BuildList` 的合适的实例。这一次，第一个实例匹配。我们同样认定它。让 `a` 与 `Char` 合一，`[t1]` 与 `[a]` 合一，就得到

```haskell
build'_1 :: [Char] -> Char -> [Char]
```

于是整个 `(++)` 表达式的类型是 `[Char]`。类型检查成功，而且能够无歧义地选出实例。

实际类型检查算法的细节多半有所不同，但是总的想法和结果是一样的。

== 函数 build 与多态的 Num 常量

#quote(block: true)[
为什么单单写 `build 1 2 3` 或 `build' [] 1 2 3` 就不行？
]

嗯，

```haskell
*VarArg> build 1 ++ []
[1]
*VarArg> :t build 1 ++ []
build 1 ++ [] :: forall a. (Num a) => [a]
```

如预期的那样工作。单独一个 `build 1` 不可能行，因为类型检查器根据返回类型来选择 `BuildList` 的实例。仅仅写 `build 1` 时，返回类型是不确定的：它可能是函数，也可能是列表。类型检查器需要显式的类型说明，例如 `::[Int]`，或者至少需要提示（上面的 `++ []` 就提供了提示）。

如果给出不止一个多态常量，提示就得更精确：

```haskell
*VarArg> build (1::Int) (2::Int) ++ []
```

或者，如果希望常量（因而结果）保持多态：

```haskell
*VarArg> build (1::Num a =>a) (2::Num a =>a) ++ []
[1,2]
*VarArg> build (1::Num a =>a) (2::Num b =>b) (3::Num c=>c)++ []
[1,2,3]
```

有人会质疑这些标注是否必要：既然可以写 `[1,2,3]`，它的类型是 `Num a => [a]`，为什么不能写 `build 1 2 3`，让推断出的类型同样是 `Num a => [a]` 呢？

这里，`[1,2,3]` 是 `1:(2:(3:[]))` 的语法糖。运算符 `(:)` 的类型是

```haskell
(:) :: forall a. a -> [a] -> [a]
```

`(:)` 真的是函数，因此结果的类型（即 `[a]->[a]`）由参数的类型 `a` 无歧义地确定。通俗地说，函数的类型带有函数依赖。

而函数 `build'` 是类的成员，在这个类中，`build'` 的#emph[结果]类型无歧义地决定参数的类型。注意，这里的蕴涵方向正好相反。因此，一旦指明结果的类型，一切就都解决了。事实正是如此：

```haskell
VarArg> build 1 2 3 4 :: [Int]
[1,2,3,4]
```

这是在 Hugs 中。但是在 GHC（6.0.1）中不行。我的印象是，GHC 选择实例时假定实例可能重叠，即使没有给出标志 `-fallow-overlapping-instances`。要让这个例子在 GHC 中工作，就必须用别的办法保证 `build` 的所有参数类型相同，例如使用局部类型变量：

```haskell
*VarArg> let (a::t)=1 in let b=(2::t); c=(3::t) in build a b c a b c ::[t]
[1,2,3,1,2,3]
```

结果其实是多态的，即 `Num t => [t]`。

有人也许会说，给 `build` 的每个多态参数都写上显式的签名，要敲很多键。不过应当记住，这些问题通常只在 GHCi 提示符下输入涉及多态函数的表达式时才会出现。如果在真正的代码中使用同样的表达式，往往有足够的类型信息，使类型检查器能成功地消解重载。例如，人们常常给顶层函数写上签名（为了更好地作文档，为了明确陈述函数的契约，以及出于其他社会原因）。这些签名也会帮助类型检查器。
