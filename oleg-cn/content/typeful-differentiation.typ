#import "../common.typ": *

= 对编译后的函数作有类型的符号微分 <oleg-typeful-differentiation>

#note[原文：#link("https://okmij.org/ftp/Haskell/differentiation/differentiation.lhs")[Typeful symbolic differentiation of compiled functions]，2004 年 11 月 24 日发布在 Haskell 邮件列表上；此处的代码稍有改动，去掉了 `Num` 和 `Show`。索引页条目见 #link("https://okmij.org/ftp/meta-programming/#diff-typeclass")[Type(class)-directed symbolic differentiation]（已收入本文集的《分阶段、程序生成与元程序设计》）。]

2004 年 11 月 24 日，Jacques Carette 在 Lambda the Ultimate 上写道：

#quote(block: true)[
既然说到这里，就考虑一下符号微分吧。如果把这个“函数”叫作 `diff`，并且有 `diff(sin(x),x) == cos(x)` 之类的等式，`diff` 的类型是什么？更有意思的是，如果有 `D(\x -> sin(x) ) == \x -> cos(x)`，`D` 的类型又是什么？它能用 OCaml 或 Haskell 实现吗？［答案：据我所知，不能。不过在我看来，这是因为 `D` 在 System F 中根本就不可能存在。不可能有像 `D` 这样操作不透明 lambda 项的东西。］但是 Maple 和 Mathematica 都能做到，用 LISP 或 Scheme 我也写得出来。
]

本文为 Haskell 函数的一个子集（涵盖算术和一点三角函数）开发“符号”微分器。我们可以写出

```haskell
test1f x = x * x + fromInteger 1
test1 = test1f (2.0::Float)
test2f = diff_fn test1f
test2 = test2f (3.0::Float)
```

我们可以对函数作#emph[数值]求值，也可以对它们作#emph[符号]微分，还支持偏导数。回答 Jacques Carette 的问题：导数算子（它就是普通的函数）的类型是

```haskell
diff_fn :: D b => (forall a. D a => a -> a) -> b -> b
```

其中类 `D` 包括 `Float`，还可以加入精确实数和其他类似的东西。关键的洞见是，Haskell98 支持某种反射，确切地说，支持类型导向的部分求值，因而支持项的重建。人们以为类型是计算机代数和反射系统的一大障碍；而事实证明，要#emph[从符号上]操作哪怕是#emph[编译后的]项，类型恰恰不可或缺。

必须指出，我们特意#emph[不]把项表示为代数数据类型。我们的项就是普通的 Haskell 项，可以编译！这与 Scheme 之类形成鲜明的对照：虽然在相当的限制之下，Scheme 或许允许重建项，但编译后的代码不具备这种能力。一般说来，我们无法拿一个#emph[编译后的]函数 `Float->Float`，从符号上算出它的导数，得到另一个 `Float->Float` 函数。顺便说一句，即使是解释执行的代码，R5RS 也不保证类型导向的部分求值会成功。

Jacques Carette 提到了“无用的反射／具体化”。Walid Taha、Henning Makholm 和 John Hughes 的论文“Tag Elimination and Jones-Optimality”引入了新颖的标签消除分析，用来去除所有的解释开销。本文#emph[不]使用那项技术，而是利用另一种想法，其渊源可以追溯到 Forth。Haskell 竟然允许这种技术，真是了不起。

我们的方法还有其他特点：微分规则的数据库可以扩展；用类型类来模拟 GADT。

本文就是完整的代码。

```haskell
{-# OPTIONS -fglasgow-exts -fallow-undecidable-instances #-}

module Diff where
import Prelude hiding ((+), (-), (*), (/), (^), sin, cos, fromInteger)
import qualified Prelude
```

== 可微函数的论域

首先声明（我们）“可微的”函数的论域

```haskell
class Show a => D a where
    (+):: a -> a -> a
    (*):: a -> a -> a
    (-):: a -> a -> a
    (/):: a -> a -> a
    (^):: a -> Int -> a
    sin:: a -> a
    cos:: a -> a
    fromInteger:: Integer -> a
```

再把浮点数注入这个论域

```haskell
instance D Float where
    (+) = (Prelude.+)
    (-) = (Prelude.-)
    (*) = (Prelude.*)
    (/) = (Prelude./)
    (^) = (Prelude.^)
    sin = Prelude.sin
    cos = Prelude.cos
    fromInteger = Prelude.fromInteger
```

要作符号操作，就需要表示（重建出的）项

```haskell
-- 这里，reflect 是标签消除器，或者说“编译器”
class Term t a | t -> a where
    reflect :: t -> a -> a
```

应当指出，这些项是完全带有类型的。

```haskell
newtype Const a = Const a deriving Show
data Var a   = Var     deriving Show
data Add x y = Add x y deriving Show
data Sub x y = Sub x y deriving Show
data Mul x y = Mul x y deriving Show
data Div x y = Div x y deriving Show
data Pow x   = Pow x Int deriving Show
newtype Sin x   = Sin x   deriving Show
newtype Cos x   = Cos x   deriving Show
```

现在可以用下面这种直截了当的方式，来描述项的表示的文法：

```haskell
instance Term (Const a) a where reflect (Const a) = const a

instance Term (Var a) a where reflect _ = id

instance (D a, Term x a, Term y a) => Term (Add x y) a
    where
    reflect (Add x y) = \a -> (reflect x a) + (reflect y a)

instance (D a, Term x a) => Term (Sin x) a
    where
    reflect (Sin x) = sin . reflect x
```

其他实例见附录。这就是对 GADT 的直截了当的模拟。函数 `reflect` 在符号微分之后去除“标签”。其实 `Sin` 是 `newtype` 的构造子，因此在这种情形下，并没有运行时的标签要消除。

必须强调，这里没有 `reify`（具体化）函数。可以说，它已经内建在 Haskell 之中了。

只需声明具体化之后的代码的数据类型

```haskell
data Code a = forall t. (Show t, Term t a, DiffRules t a) => Code t
instance Show a => Show (Code a) where show (Code t) = show t
reflect_code (Code c) = reflect c
```

把具体化的代码注入论域 `D`

```haskell
instance D a => D (Code a) where
    Code x + Code y = Code $ Add x y
    Code x - Code y = Code $ Sub x y
    Code x * Code y = Code $ Mul x y
    (Code x) / (Code y) = Code $ Div x y
    (Code x) ^ n    = Code $ Pow x n
    sin (Code x)    = Code $ Sin x
    cos (Code x)    = Code $ Cos x
    fromInteger n   = Code $ Const $ fromInteger n
```

第一部分就完成了。

可以定义函数

```haskell
test1f x = x * x + fromInteger 1
test1 = test1f (2.0::Float)
```

甚至可以编译它。在任何时候，都可以把它具体化

```haskell
test1c = test1f (Code Var :: Code Float)
```

再反射回来：

```haskell
test1fr = reflect_code test1c
test1r = test1fr (2.0::Float)
```

```haskell
*Diff> test1
5.0
*Diff> test1r
5.0
*Diff> test1c
Add (Mul Var Var) (Const 1.0)
```

== 微分

微分的部分相当直截了当。声明微分规则的类

```haskell
class (Term t a,D a) => DiffRules t a | t -> a where
    diff :: t -> Code a
```

规则就是类 `DiffRules` 的实例

```haskell
instance D a => DiffRules (Const a) a where
    diff _ = Code $ Const $ fromInteger 0

instance D a => DiffRules (Var a) a where
    diff _ = Code $ Const $ fromInteger 1

instance (Show x, Show y, DiffRules x a, DiffRules y a)
    => DiffRules (Mul x y) a where
    diff (Mul x y) = case (diff x,diff y) of
               (Code x'::Code a,Code y') ->
                Code $ Add (Mul (x::x) y') (Mul x' (y::y))

instance (Show x, Show a, DiffRules x a)
    => DiffRules (Sin x) a where
    diff (Sin x) = case diff x of
               (Code x'::Code a) ->
                Code $ Mul x' (Cos x)
```

其他实例见附录。

这种方法可以扩展：以后可以在其他模块中添加更多的规则。

差不多就是这些了：

```haskell
diff_code (Code c) = diff c
```

微分算子简单得不能再简单。

```haskell
diff_fn :: D b => (forall a. D a => a -> a) -> b -> b
diff_fn f =
    let code = f (Code Var)
    in reflect_code $ diff_code code
```

可以试试

```haskell
test1f' x = diff_fn test1f x
test1' = test1f' (3.0::Float) -- 6.0
```

甚至可以从符号上看看微分的结果：

```haskell
*Diff> diff_code test1c
Add (Add (Mul Var (Const 1.0)) (Mul (Const 1.0) Var)) (Const 0.0)
```

函数 `test1f'` 还可以进一步微分

```haskell
test1f'' x = diff_fn test1f' x
test1'' = test1f'' (10.0::Float) -- 2.0
```

诚然，非常需要化简。不过，完整的计算机代数系统有点太大，一个晚上开发不出来。再说，三个小时以前我就想回家了。

下面的例子稍微复杂一些：

```haskell
test5f x = sin (fromInteger 5*x) + cos(fromInteger 1 / x)
test5c = test5f (Code Var :: Code Float)

test5 = test5f (pi::Float)
test5d = diff_code test5c

test6 = diff_fn test5f (pi::Float)
```

可以对函数 `test5f` 作数值求值，对它作符号微分，检查微分的结果，并立即对结果作数值求值。

甚至可以求偏导数：

```haskell
test3f x y = (x*y + ((fromInteger 5)*(x^2))) / y

test3c1 = test3f (Code Var :: Code Float) (fromInteger 10)

test4x y = diff_fn (\x -> test3f x (fromInteger y))
test4y x = diff_fn (test3f (fromInteger x))
```

```haskell
-- *Diff> test4x 1 (2::Float) -- 对 x 的偏导数
-- 21.0
-- *Diff> test4y 5 (5::Float) -- 对 y 的偏导数
-- -5.0
```

== 附录

```haskell
instance (D a, Term x a, Term y a) => Term (Sub x y) a
    where
    reflect (Sub x y) = \a -> (reflect x a) - (reflect y a)

instance (D a, Term x a, Term y a) => Term (Mul x y) a
    where
    reflect (Mul x y) = \a -> (reflect x a) * (reflect y a)

instance (D a, Term x a, Term y a) => Term (Div x y) a
    where
    reflect (Div x y) = \a -> (reflect x a) / (reflect y a)

instance (D a, Term x a) => Term (Pow x) a
    where
    reflect (Pow x n) = (^ n) . reflect x

instance (D a, Term x a) => Term (Cos x) a
    where
    reflect (Cos x) = cos . reflect x
```

```haskell
instance (Show x, Show y, DiffRules x a, DiffRules y a)
    => DiffRules (Add x y) a where
    diff (Add x y) = case (diff x,diff y) of
               (Code x'::Code a,Code y') ->
                Code $ Add x' y'

instance (Show x, Show y, Show a, DiffRules x a, DiffRules y a)
    => DiffRules (Sub x y) a where
    diff (Sub x y) = case (diff x,diff y) of
               (Code x'::Code a,Code y') ->
                Code $ Sub x' y'

instance (Show x, Show y, Show a, DiffRules x a, DiffRules y a)
    => DiffRules (Div x y) a where
    diff (Div x y) = case (diff x,diff y) of
               (Code x'::Code a,Code y') ->
                Code $
                Div (Sub (Mul x' y) (Mul x y'))
                    (Pow y 2)

instance (Show x, Show a, DiffRules x a)
    => DiffRules (Pow x) a where
    diff (Pow x n) = case diff x of
               (Code x'::Code a) ->
                Code $ Mul (Const (fromInteger $ toInteger n))
                      (Mul x' (Pow x (n Prelude.- 1)))
instance (Show x, Show a, DiffRules x a)
    => DiffRules (Cos x) a where
    diff (Cos x) = case diff x of
               (Code x'::Code a) ->
                Code $ Mul x' (Sub (Const $ fromInteger 0) (Sin x))
```
