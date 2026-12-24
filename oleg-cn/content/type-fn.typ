#import "../common.typ": *

= 可计算的类型（二）：翻转箭头 <oleg-type-fn>

#note[原文：#link("https://okmij.org/ftp/Haskell/TypeFN.lhs")[On computable types. II. Flipping the arrow]，2006 年 9 月 14 日发布在 Haskell 邮件列表上。本文是《可计算的类型（一）：有类型的 lambda 与类型闭包》的续篇。索引页条目见 #link("https://okmij.org/ftp/Haskell/dependent-types.html#computable-types")[Applications of computable types]（已收入本文集的《近似的依赖类型程序设计》）。]

本系列的第一部分介绍了类型层面的函数式语言，它的记法类似于带有分情形、不动点递归等等的 lambda 演算。除了语法上略带一点酸涩，这门类型函数的语言看上去甚至几乎就像纯的 Haskell。本文说明可计算类型的应用，即给项赋予签名，以及驱动重载函数的选择。我们可以计算深度为 `fib(N)` 的树的类型，或者复杂的 XML 类型，再实例化 `read` 函数，使它只读取那种形状的树。

有一个例子很能说明这种方法的威力：不仅可以把 `(a->)`，还可以把 `(->a)` 用作一元的类型函数。前者就是 `(->) a`，后者则一般认为不可能。在我们的方法中，`(->a)` 几乎可以照字面写成 `(flip (->) a)`。

这一系列帖子，是受了 Luca Cardelli 1988 年的手稿“Phase Distinctions in Type Theory”

#link("http://lucacardelli.name/Papers/PhaseDistinctions.pdf")

以及 Simon Peyton Jones 和 Erik Meijer 的“Henk: A Typed Intermediate Language”

#link("http://www.research.microsoft.com/~simonpj/Papers/henk.ps.gz")

的启发。后者用现代的术语，以出色的教程文体阐述了许多相同的概念。

非常感谢单中杰向我指出这些论文，也感谢他的那些发人深省的讨论。

```haskell
{-# LANGUAGE KindSignatures, TypeOperators, EmptyDataDecls, Rank2Types #-}
{-# LANGUAGE FlexibleContexts, FlexibleInstances, TypeSynonymInstances  #-}
{-# LANGUAGE MultiParamTypeClasses, FunctionalDependencies #-}
{-# LANGUAGE UndecidableInstances #-}
module TypeFN where

import TypeLC                 -- 装入本系列的第一部分（上一篇帖子）
```

== n 元命题的类型

第一个例子来自 Cardelli 的论文：定义 n 元命题的类型 `Prop(n)`。也就是说，

- `Prop(2)` 应当是类型 `Bool -> Bool -> Bool`；
- `Prop(3)` 是函数类型 `Bool -> Bool -> Bool -> Bool`；

依此类推。

Cardelli 的论文（第 10 页）把这个类型写作

```
let Prop:: AllKK(N:: NatK) Type =
     recK(F:: AllKK(N:: NatK) Type)
         funKK(N:: NatK) caseK N of 0K => Bool; succK(M) => Bool -> F(M);

let and2: Prop(2K) =
     fun(a: Bool) fun(b: Bool) a & b;
```

这里 `0K` 和 `2K` 是 kind 为 `NatK` 的类型层面的数，`recK` 是类型层面的不动点组合子。算出的类型 `Prop(2)` 就是项 `and2` 的类型。

在我们的系统中，这个例子是这样的：

```haskell
data Prop'
instance A (F Prop') f (F (Prop',f))
instance A (F (Prop',f)) Zero Bool
instance E (f :< m) r => A (F (Prop',f)) (Su m) (Bool -> r)
type Prop  = Rec (F Prop')

type Prop2 = E (F Prop :< N2) r => r
and2 = (\x y -> x && y) `asTypeOf` (undefined:: Prop2)
```

正如应用普通函数可以计算值一样，应用类型函数可以计算类型。我们来定义 kind 为 `NAT -> Type` 的 `StrangeProp`：`StrangeProp(n)` 是元数为 m 的命题的类型，其中 m 是 `fib(n)`。把已经定义的类型函数 `Prop` 与上一篇帖子中的类型函数 `Fib` 复合起来就行：

```haskell
data StrangeProp
instance E (F Prop :< (F Fib :< n)) r => A (F StrangeProp) n r

oddand4t :: E (F StrangeProp :< (F FSum :< N2 :< N2)) r => r
oddand4t = undefined

oddand5 = (\x1 x2 x3 x4 -> ((x1 && x2 && x3) &&) . and2 x4)
   `asTypeOf` oddand4t
```

```haskell
*DepType> :t oddand4t
oddand4t :: Bool -> Bool -> Bool -> Bool -> Bool -> Bool
```

== 高阶的类型函数

借助高阶的类型函数，还可以做得更好。首先，把几个标准的 Haskell 类型常量声明为我们演算中的常量，求值规则都很平凡

```haskell
instance E Bool Bool
instance E Int Int
instance E String String
instance E (a->b) (a->b)              -- 也不妨在它们的
instance E (a,b) (a,b)                -- 内部求值
```

引入组合子 `Ntimes`：`NTimes f x n` 把 `f` 对 `x` 应用 n 次。它是某种在数上的 fold。

```haskell
data Ntimes
instance A (F Ntimes) f (F (Ntimes,f))
instance A (F (Ntimes,f)) x (F (Ntimes,f,x))
instance A (F (Ntimes,f,x)) Zero x
instance E (F Ntimes :< f :< (f :< x) :< n) r => A (F (Ntimes,f,x)) (Su n) r

data ATC1 c
instance A (F (ATC1 c)) x (c x)
```

于是可以用另一种方式写出 n 元命题的类型 `Prop(N)`，即把类型构造子 `(Bool->)` 对 `Bool` 应用 N 次。

```haskell
type PropN' n = E(F Ntimes :< (F (ATC1 ((->) Bool))) :< Bool :< n) r => r
and2' = (\x y -> x && y) `asTypeOf` (undefined:: PropN' N2)
```

推广一下，

```haskell
data ATC2 (c :: * -> * -> *)
instance A (F (ATC2 c)) x (F (ATC1 (c x))) -- 类型构造子的柯里化

type SPropN' n = E(F Ntimes :< (F (ATC2 (->)) :< Bool) :< Bool
                            :< (F Fib :< n)) r => r
test_spn4 = undefined::SPropN' (Su N3)
```

```haskell
*TypeFN> :t test_spn4
test_spn4 :: Bool -> Bool -> Bool -> Bool -> Bool -> Bool
```

比较 `ATC1` 与 `ATC2`，可以看到定义抽象的两种不同方式：写成 `(F x)` 形式的项（即我们演算中的“lambda 项”），或者写成多态类型（即 Haskell 的类型抽象）。这两种方式有着深刻的联系。通过 `(:<)` 作类型应用的记法虽然更啰唆，却也有好处。引入另一个高阶函数之后，

```haskell
data Flip
instance A (F Flip) f (F (Flip,f))
instance A (F (Flip,f)) x (F (Flip,f,x))
instance E (f :< y :< x) r => A (F (Flip,f,x)) y r
```

只需作很小的改动

```haskell
type SSPropN' n = E(F Ntimes :< (F Flip :< (F (ATC2 (->))) :< Bool) :< Bool
                             :< (F Fib :< n)) r => r
test_sspn4 = undefined::SSPropN' (Su N3)
```

就能得到大不相同的结果：

```haskell
*TypeFN> :t test_sspn4
test_sspn4 :: ((((Bool -> Bool) -> Bool) -> Bool) -> Bool) -> Bool
```

实际上，我们不仅能把 `(a->)`，也能把 `(->a)` 用作一元的类型函数。而且，实现后者的办法，几乎就是照字面把 `flip` 函数应用于箭头类型构造子 `(->)`。

利用类型内省的工具（typecast），可以把 `ATC1`、`ATC2` 这一族函数，换成单独一个 kind 多态的多变元函数 `ATC`。这种方法将在后续的帖子中解释。

== 驱动重载函数

可以用算出的类型来驱动 `read` 和 `show` 等重载函数。特别是，经过专门实例化的 `read` 函数，会检查从（远处）收到的序列化值是否符合我们的预期。考虑深度至多为 N 的树的类型。

```haskell
data Node v els = Node v [els] deriving (Read, Show)
type TreeDN v l n = E(F Ntimes :< (F (ATC1 (Node v))) :< l :< n) r => r
instance E (Node v els) (Node v els)

read_tree3 s = (read s) `asTypeOf` (undefined:: TreeDN Int String N3)

*TypeFN> :t read_tree3
read_tree3 :: String -> Node Int (Node Int (Node Int String))

ttree3_1 = read_tree3 "Node 1 [Node 2 []]"
ttree3_2 = read_tree3 "Node 1 [Node 2 [Node 3 [\"ok\"]]]"
ttree3_3 = read_tree3 "Node 0 [Node 1 [Node 2 [Node 3 [\"ok\"]]]]"
```

```haskell
*TypeFN> :t read_tree3
read_tree3 :: String -> Node Int (Node Int (Node Int String))
```

```haskell
*TypeFN> ttree3_2
Node 1 [Node 2 [Node 3 ["ok"]]]
*TypeFN> ttree3_3
*** Exception: Prelude.read: no parse
```

算出的类型能驱动重载函数的选择，这种能力有着更广泛的意义。可以消除对函数依赖的需要，或者在函数依赖不适用时模拟它。例如，可以定义多参数类型类，却不能声明函数依赖，因为并非所有的实例都满足这种依赖。于是，使用这个类的方法时，可能就需要复杂而恼人的类型标注。有了算出的类型，就不必手工写这些标注，类型检查器自己就能算出来。这个主题有待进一步探索。

最后一个例子演示了多态类型的计算。毫不奇怪，多态类型具有类型抽象的形式。我们的演算，正是围绕类型抽象／实例化与函数抽象／应用之间的深刻联系而建立的。
