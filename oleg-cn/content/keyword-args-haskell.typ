#import "../common.typ": *

= Haskell 中的关键字参数 <oleg-keyword-args-haskell>

#note[原文：#link("https://okmij.org/ftp/Haskell/keyword-arguments.lhs")[Keyword arguments]，2004 年 8 月 13 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/polyvariadic.html#keyword-args")[Genuine keyword arguments]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）。]

我们在 Haskell 中实现了关键字参数，它远不止于记录（例如，允许重用标签）。关键字参数看上去的确就像普通的位置参数，不过，关键字参数可以按任意次序出现。而且，可以给某些关键字关联默认值，这样就可以省略相应的参数。省略必需的关键字参数是类型错误，这与用记录来模拟关键字参数的惯常做法形成鲜明对照。同样与记录截然不同的是，关键字标签可以在整个代码中不受限制地重用；在不同的函数中，同一个标签可以与不同类型的参数相关联，而 Haskell 记录的标签不能重用。我们的方案实质上等价于 DSSSL Scheme 的关键字参数，或者 OCaml 的标签。

带关键字参数的函数天然就是多变元的：Haskell 的确支持可变参数！这样的函数可以是多态的，而且像通常一样，可以部分应用。它的缺点是，有时必须指明函数返回值的类型，即当编译器无法自行求出返回类型的时候（如果带关键字参数的函数没有写签名；不写签名是常态，见下文）。这通常只发生在顶层（GHCi 提示符下）使用关键字函数的时候。

我们的方案不需要 Haskell 的特殊扩展，用现有的 Haskell 编译器就行；它在 GHC 6.0.1 上测试过。重叠实例扩展不是必需的（尽管很方便）。

我们实现的要旨在于认识到，函数的类型是由参数类型组成的多态汇集，而且是能够遍历的汇集。因此，本文演示了对函数的一种有限形式的反射。

我们的实现，是对 #link("http://homepages.cwi.nl/~ralf/HList/") 中描述的强类型多态开放记录的平凡扩展。事实上，实现依赖于 HList 库。要运行本文的代码，需要从上述网址下载 HList 库。

HList 论文比较详细地讨论了标签的问题，给出了三种不同的表示。其中一种不需要重叠实例，而且可移植性很好。本文选择的表示依靠泛型的类型相等判断，因此需要 GHC 所实现的重叠实例。这也只是我们非确定性选择的结果。应当强调，还可以作其他选择，它们完全不依赖重叠实例。详情请见 HList 论文。

```haskell
{-# OPTIONS -fglasgow-exts -fallow-undecidable-instances #-}
{-# OPTIONS -fallow-overlapping-instances #-}

module KW where

import FakePrelude hiding (TypeEq,typeEq,proxyEq,TypeCast,typeCast)
import TypeEqGeneric2
import TypeCastGeneric2
import HListPrelude
```

== 例子

我们使用受图形工具包启发的例子，这个领域确实能从关键字参数中得益。首先定义标签和有用的数据类型

```haskell
data Color = Color
data Size  = Size
data Origin  = Origin
data RaisedBorder = RaisedBorder

data CommonColor = Red | Green | Blue deriving Show
data RGBColor = RGBColor Int Int Int deriving Show
```

以及两个函数：

```haskell
make_square Size n Origin (x0,y0) Color (color::CommonColor) =
  unwords ["Square:", show n, "at", show (x0,y0), show color] ++ "\n"

make_rect Size (nx,ny) Origin (x0,y0) Color (color::RGBColor)
       RaisedBorder border =
  unwords ["Rectangle:", show (nx,ny), "at", show (x0,y0),
         show color, if border then "raised border" else ""] ++ "\n"
```

我们在这里并不想真的画正方形和矩形。因此，`make_square` 和 `make_rect` 返回 `String`，可以把它看作传给底层图形库的“命令”。函数 `make_square` 和 `make_rect` 是地道的函数，可以直接使用。它们还不是带关键字参数的函数，但已经搭好了舞台，可以看作关键字参数函数的“接口”。应当注意，这两个函数是多态的，例如，`Size` 可以是任何能显示的值。还必须强调标签的重用：正方形的 `Color` 是枚举类型 `CommonColor` 的值，而矩形的颜色由 RGB 三元组给出。正方形和矩形的大小，其给法也不同，尽管标签一样。

用户写好 `make_square` 和 `make_rect` 之类的函数之后，就能#emph[自动]把它们转换成对应的关键字版本。这个变换由函数 `kw` 来做。用户应当传给它带位置参数的函数（像上面那样带有标签），以及由某些标签的默认值组成的 HList。如果所有的关键字参数都是必需的，后者可以是 `HNil`。

第一个例子（没有默认值）

```haskell
tests1 :: String =
    kw make_square HNil Size (1::Int) Origin (0::Int,10::Int) Color Red
```

参数可以随意调换次序

```haskell
tests2 :: String =
    kw make_square HNil Color Red Size (1::Int) Origin (0::Int,10::Int)
```

也可以给关键字函数起个名字，或者部分地应用它：

```haskell
tests3 = let f x = kw make_square HNil Color Red x
         in "here: " ++ f Origin (0::Int,10::Int) Size (1::Int)
```

哑参数 `x` 只是为了避开单态限制。下面是更有意思的例子，带有默认值：

```haskell
tests4 = let defaults = Origin .*. (0::Int,10::Int) .*.
                        RaisedBorder .*. True .*.
                        HNil
         in kw make_square defaults Size (1::Int) Color Red ++
            kw make_rect   defaults Color (RGBColor 0 10 255)
                                    Size (1.0::Float, 2.0::Float)
```

这里没有给出参数 `RaisedBorder`，因此使用默认值。当然，也可以覆盖默认值：

```haskell
tests5 = let defaults = Origin .*. (0::Int,10::Int) .*.
                        RaisedBorder .*. True .*.
                        HNil
             sq x = kw make_square defaults Color x
             re x = kw make_rect   defaults x
         in sq Red Size (1::Int) ++
            re Color (RGBColor 0 10 255)
               RaisedBorder False
               Size (1.0::Float, 2.0::Float)
```

我们调换了几个参数的次序，只是为了好玩。可以看到，函数 `kw make_rect defaults` 的确是多变元的。我们选择把函数 `kw make_square defaults` 部分应用于 `Color`，这样函数 `sq` 的第一个参数是位置参数，其余的是关键字参数。

如果省略了必需的参数，就会得到类型错误：

```haskell
testse1 = let f x = kw make_square HNil Color Red x
          in "here: " ++ f Origin (0::Int,10::Int)

  Couldn't match `ErrReqdArgNotFound Size' against `[Char]'
      Expected type: ErrReqdArgNotFound Size
      Inferred type: [Char] ...
```

错误消息看来还算清楚。同样，如果给关键字函数传递它不想要的参数，也会得到错误消息：

```haskell
testse2 = let f x = kw make_square HNil Color Red x
          in "here: " ++ f Origin (0::Int,10::Int) Size (1::Int)
                         RaisedBorder False

  No instances for (Fail (ErrUnexpectedKW RaisedBorder),
                    KWApply [Char] (HCons RaisedBorder (:*: Bool HNil)) [Char])
      arising from use of `f' at ...
    In the second argument of `(++)', namely
        `f Origin (0 :: Int, 10 :: Int) Size (1 :: Int) RaisedBorder False'
```

函数 `kw` 接受带有适当标签的函数（例如 `make_square`），以及由默认值组成的 HList。函数 `kw` 是多态的；重载的消解，既根据用户函数的类型，#emph[又]根据它的 continuation 的类型。continuation 表明后面是否还会有关键字参数。如果没有了，`kw` 就检查所提供的默认值能否给出仍然缺少的参数的值。由此可见，函数类型比看上去的内涵更丰富：函数的类型真的是类型层面上的异质汇集！函数 `kw` 遍历这个汇集，从而对 Haskell 函数作了有限形式的反射。

== 实现概要

实现的一个关键工具是 `kwapply`，它把函数应用于由该函数的参数组成的多态汇集。参数在汇集中的次序无关紧要。`kwapply` 这个机关能处理多态的函数，带标签的参数的个数也可以任意。

例如，如果定义

```haskell
f1 Size n = show n
f2 Size n Color m = unwords ["size:", show n, "color:", show m]
f3 Origin x Color m Size n =
    unwords ["origin:", show x, "size:", show n, "color:",show m]
```

就可以运行

```haskell
katest1  = kwapply f1 (Size .*. () .*. HNil)
katest11 = kwapply f1 (Size .*. "Large" .*. HNil)

katest2  = kwapply f2 (Size .*. (1::Int) .*. Color .*. Red .*. HNil)
katest21 = kwapply f2 (Color .*. Red .*. Size .*. (1::Int) .*.  HNil)

katest3  = kwapply f3 (Size .*. (1::Int) .*. Origin .*. (2.0::Float) .*.
                       Color .*. Red .*. HNil)
```

另一个关键的机关是

```haskell
reflect_fk:: (ReflectFK fn kws) => fn -> Arg kws HNil
reflect_fk _ = Arg HNil
```

它对用户提供的函数作反射，把用户函数的#emph[类型]转换成该函数所需关键字的汇集。用这个机关和前一个机关，可以定义某个用户函数的“扩展”版本，使它接受更多的参数，而不必列举原来函数的全部参数。这样一来，我们就侵入了对象系统和模块系统的领地。

余下的实现，只是把 `kw fn defaults` 转换成 `kwapply` 的应用。

== 实现的其余部分

应当指出，整个实现都是用 continuation-passing 风格（CPS）写成的，在项层面上如此，在#emph[类型类层面]上尤其如此。原因之一是避免依赖重叠实例：我们用谓词 `TypeEq x y hbool` 来比较类型，得到类型层面的布尔值，再分派到一个辅助的 continuation 类的两个不重叠的实例。一个实例处理 `HTrue`，另一个处理 `HFalse`。HList 论文对这项技术有更多的讨论。

把类型类彻底写成 CPS，还有另一个同样重要的原因，就是控制约束及其函数依赖的求值次序。这样做的唯一理由，是为了产生有用的错误消息。如果所有的约束都得到满足，约束的次序就无关紧要。可是，如果用户省略了必需的关键字，下面的许多约束就会失败。假如“错误的”约束先失败，得到的错误消息就会完全离谱，对问题所在毫无提示。用 CPS 严格约束次序，就能迫使类型检查器给出有用的错误消息。

=== 预备

```haskell
-- HList 的一点语法糖
infixr 1 :*:
infixr 1 .*.
type e :*: l = HCons e l
(.*.) =  HCons
```

=== 错误

```haskell
data ErrReqdArgNotFound x
data ErrUnexpectedKW x
data Trace x
```

所有的关键字都必须登记

```haskell
class IsKeyFN   t flag | t-> flag
instance IsKeyFN (Color->a->b)  HTrue
instance IsKeyFN (Size->a->b)   HTrue
instance IsKeyFN (Origin->a->b) HTrue
instance IsKeyFN (RaisedBorder->a->b) HTrue
instance TypeCast HFalse flag => IsKeyFN t flag
```

=== KWApply 的实现

```haskell
class KWApply f arg_values r | f arg_values -> r where
    kwapply:: f -> arg_values -> r

instance KWApply r HNil r where
    kwapply f _ = f

instance (TypeEq kw kw' flag,
        KWApply' flag (kw->a->f') (kw' :*: a' :*: tail) r)
    => KWApply (kw->a->f') (kw' :*: a' :*: tail) r where
    kwapply = kwapply' (undefined::flag)

class KWApply' flag f arg_values r  | flag f arg_values -> r  where
    kwapply':: flag -> f -> arg_values -> r

instance  (TypeCast v' v, KWApply f' tail r)
    => KWApply' HTrue (kw->v->f') (kw :*: v' :*: tail) r where
    kwapply' _ f (HCons kw (HCons v' tail)) =
                   kwapply (f kw (typeCast v')) tail

-- 轮转参数列表……
instance  (HAppend tail (kw :*: v :*: HNil) l',
         KWApply f l' r)
    => KWApply' HFalse f (kw :*: v :*: tail) r where
    kwapply' _ f (HCons kw (HCons v tail)) =
      kwapply f (hAppend tail (kw .*. v .*. HNil))
```

下面的数据类型 `Arg` 用来保持关键字的累积状态：还需要哪些关键字，已经得到了哪些关键字和值。`arg_types` 是幻影 HList，由尚待满足的关键字组成。`arg_values` 是 HList `(kw .*. kw_value .*. etc)`，由已经找到的关键字及其值组成。

```haskell
newtype Arg arg_types arg_values = Arg arg_values deriving Show
```

=== 对函数的反射

给定一个函数，返回由它的关键字组成的类型列表

```haskell
class ReflectFK f kws | f -> kws
instance (IsKeyFN f flag, ReflectFK' flag f kws) => ReflectFK f kws
class ReflectFK' flag f kws | flag f -> kws
instance ReflectFK rest kws => ReflectFK' HTrue (kw->a->rest) (HCons kw kws)
instance ReflectFK' HFalse f HNil

-- :t reflect_fk (undefined::Size->Int->Color->CommonColor->String)
-- :t reflect_fk (undefined::Size->Int->()->Int)
```

=== 主要的类：收集并应用关键字参数

```haskell
class KW f arg_desc arg_def r where
    kwdo :: f -> arg_desc -> arg_def -> r

instance (IsKeyFN r rflag, -- Fail (Trace (arg_desc,r)),
          KW' rflag f arg_desc arg_def r)
    => KW f arg_desc arg_def r where
    kwdo = kw' (undefined::rflag)

class KW' rflag f arg_desc arg_def r where
    kw' :: rflag -> f -> arg_desc -> arg_def -> r
```

如果 continuation `r` 不再许诺提供更多的关键字参数，就应用默认值

```haskell
instance KWMerge arg_needed arg_values arg_def f r
    => KW' HFalse f (Arg arg_needed arg_values) arg_def r where
    kw' _ f args_given arg_def = kwmerge args_given arg_def f
```

否则，收集所提供的关键字及其值，再递归地继续收集：

```haskell
instance KWAcc arg_desc kw a f arg_def r
    => KW' HTrue f arg_desc arg_def (kw->a->r) where
    kw' _ f arg_desc arg_def kw a = kwaccum arg_desc kw a f arg_def
```

从 `arg_def` 中把所需的参数加进 `arg_values`，再继续执行 `kwapply`。也就是说，尝试用默认值来满足缺少的参数。如果还缺少某些必需的参数，就是类型错误。

```haskell
class KWMerge arg_needed arg_values arg_def f r |
              arg_needed arg_values arg_def f -> r  where
    kwmerge:: Arg arg_needed arg_values -> arg_def -> f -> r

instance KWApply f arg_values r
    => KWMerge HNil arg_values arg_def f r where
    kwmerge (Arg arg_values) _ f = kwapply f arg_values

instance KWMerge' kw arg_def atail arg_values arg_def f r
    => KWMerge (HCons kw atail) arg_values arg_def f r where
    kwmerge (Arg arg_values) arg_def =
      kwmerge' (undefined::kw) arg_def
               ((Arg arg_values)::Arg atail arg_values) arg_def

class KWMerge' kw list atail arg_values arg_def f r |
               kw list atail arg_values arg_def f -> r where
    kwmerge':: kw -> list -> (Arg atail arg_values) -> arg_def -> f -> r

instance Fail (ErrReqdArgNotFound kw)
    => KWMerge' kw HNil atail arg_values arg_def f
                (ErrReqdArgNotFound kw) where
    kwmerge' = undefined
instance (TypeEq kw kw' flag,
        KWMerge'' flag kw (kw' :*: etc) atail arg_values arg_def f r)
    => KWMerge' kw (kw' :*: etc) atail arg_values arg_def f r where
    kwmerge' = kwmerge'' (undefined::flag)

class KWMerge'' flag kw list atail arg_values arg_def f r |
                flag kw list atail arg_values arg_def f -> r where
    kwmerge'':: flag -> kw -> list -> (Arg atail arg_values) -> arg_def
              -> f -> r
instance KWMerge atail (kw :*: v :*: arg_values) arg_def f r
    => KWMerge'' HTrue kw (kw :*: v :*: tail)
                 atail arg_values arg_def f r where
    kwmerge'' _ _ (HCons kw (HCons v _)) (Arg arg_values) =
      kwmerge ((Arg (kw .*. v .*. arg_values))::
               (Arg atail (kw :*: v :*: arg_values)))
instance KWMerge' kw tail atail arg_values arg_def f r
    => KWMerge'' HFalse kw (kw' :*: v' :*: tail)
                 atail arg_values arg_def f r where
    kwmerge'' _ kw (HCons _ (HCons _ tail)) = kwmerge' kw tail
```

把真正的参数加进 `Arg` 结构，然后继续

```haskell
class KWAcc arg_desc kw a f arg_def r where
    kwaccum:: arg_desc -> kw -> a -> f -> arg_def -> r

instance (HDelete kw arg_types arg_types',
        KW f (Arg arg_types' (kw :*: a :*: arg_values)) arg_def r)
    => KWAcc (Arg arg_types arg_values) kw a f arg_def r  where
    kwaccum (Arg arg_values) kw a f =
      kwdo f (Arg (kw .*. a .*. arg_values)::
              Arg arg_types' (kw :*: a :*: arg_values))
```

从 `l` 中删除 `e`，得到 `l'`。元素 `e` 必须在 `l` 中出现

```haskell
class HDelete e l l' | e l -> l'
instance Fail (ErrUnexpectedKW e) => HDelete e HNil HNil
instance (TypeEq e e' flag, HDelete' flag e (HCons e' tail) l')
    => HDelete e (HCons e' tail) l'
class HDelete' flag e l l' | flag e l -> l'
instance HDelete' HTrue e (HCons e tail) tail
instance HDelete e tail tail'
    => HDelete' HFalse e (HCons e' tail) (HCons e' tail')
```

最后，

```haskell
kw f = kwdo f (reflect_fk f)
```
