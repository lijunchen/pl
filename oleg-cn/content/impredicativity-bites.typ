#import "../common.typ": *

= 非直谓性 + 单射性 + 类型分情形分析 = 不一致（Russell 悖论） <oleg-impredicativity-bites>

#note[原文：#link("https://okmij.org/ftp/Haskell/impredicativity-bites.html")[Impredicativity + injectivity + type case analysis = inconsistency (Russell paradox)]，作者最后更新于 2012 年 11 月 5 日。]

本页总结了关于一种不一致性的讨论：非直谓性、对类型的分情形分析，以及类型构造子的某种单射性，三者结合就会导致不一致。System F 和 System F#sub[ω] 允许非直谓多态，却仍是强正规化的。加上类型分情形分析和类型构造子的某种单射性，连弱正规化性也保不住了。不借助任何值层或类型层的递归，我们写出一个不可正规化的项，它通过编码 Russell 悖论来见证自身的不存在。

讨论是由 Matthieu Sozeau 于 2010 年 1 月 27 日在 Haskell Cafe 上发起的，他描述了在用 GADT 和 Rank2Types 把最近发现的一个 Coq 悖论编码到 Haskell 中时，类型检查器出现的发散。后续的讨论提炼出了问题的实质，结果发现它与 Coq 和 Agda 上的那个问题不同。本页在 2010 年 1 月 30 日所发消息的基础上扩充而成，讲解系统地推导荒谬项的技术，并在三个类型分情形分析的例子上演示它，分别用 GADT 和类型族。感谢 Dan Doel、Daniel Fischer 和 Martin Sulzmann 在 2010 年 1 月的讨论中提出的意见。非常感谢 Stephanie Weirich 后来的讨论，特别是她对 System FC 中单射性的讲解。

== 背景

为方便查阅，先回顾悖论的三个组成部分：非直谓性、类型构造子的单射性，以及对类型的分情形分析。

一个定义如果不是循环的，就是#emph[直谓的]。与之相反，非直谓的定义通过对一个包含被定义对象的论域作量化，间接地指称被定义的对象本身。下面是类型 `P` 的一个直谓的 Haskell 定义，以及该类型的一个示例项 `prd`：

```haskell
         type P = forall a. a -> [a]
         prd :: P
         prd x = [x]
```

类型 `P` 是多态的；被量化的变量 `a`（隐含地）取值于非多态的类型（单态类型），因而不能用 `P` 来实例化。正因如此，我们不能把 `prd` 应用于其自身。下面这里表面上的自应用

```haskell
         tprd1 = case prd prd of [f] -> f True
```

只是假象：我们并不是把多态函数 `prd` 应用于它自己，而是应用于它自己的一个实例。因此，下面的定义是类型错误的：

```haskell
         tprd2 = case prd prd of [f] -> (f True, f 'a')
            Error: Couldn't match expected type `Bool' with actual type `Char'
```

Haskell 也允许非直谓的定义，例如：

```haskell
         newtype I = I{unI :: forall a. a -> [a]}
         imprd :: I
         imprd = I (\x -> [x])
         tim = case unI imprd imprd of [I f] -> (f True, f 'a')
```

类型 `I` 是单态类型，所以 `I` 的定义中被量化的类型变量 `a` 可以用 `I` 本身来实例化。类型正确的项 `tim` 演示的正是这样的实例化。

类型构造子的#emph[单射性]是指：（由 `data` 声明定义的）类型构造子 `T` 应用于不同的参数时，得到不同的类型。换成逆否的说法：

```haskell
         T a ~ T b  implies a ~ b
```

其中 `~` 是 Haskell 中表示类型相等的符号。例如，两个表的类型相同，则它们的元素类型也相同。

Haskell 有对类型做分情形分析、提取其组成部分的类型函数。这样的类型函数可以通过函数依赖、GADT、类型族或数据族来实现。下面的类型族

```haskell
         type family Elem x :: *
         type instance Elem [a]       = a
         type instance Elem (Maybe a) = a
```

从表类型或选项类型中提取元素类型。顺带一提，`Elem` 不是单射的：它把不同的类型 `[Int]` 和 `Maybe Int` 映射到同一个结果 `Int`。

=== 参考文献

Thierry Coquand: Type Theory \
The Stanford Encyclopedia of Philosophy (Spring 2010 Edition), Edward N. Zalta (ed.) \
#link("http://plato.stanford.edu/archives/spr2010/entries/type-theory/") \
该文详细分析了 Russell 悖论以及简单类型论如何避免它。简单类型论虽然禁止自应用，却允许循环的、非直谓的定义。文中讨论了分支类型论，它以牺牲表达力为代价，彻底避免了循环。在允许某些形式的循环与保持一致性之间，存在着微妙的平衡。

== 用 GADT 推导 `absurd`

这一热身性质的小节介绍系统地推导荒谬项、证明 `False` 的技术。为了便于讲解，这里依赖一个比单射性更强的性质，即 System FC 的 `Fst`，某些版本的 GHC 提供了它。下一节会调整推导，只使用标准的单射性。我们先看结果：类型正确却发散的项 `absurd` 的完整代码，其定义#emph[既不]用值递归，#emph[也不]用类型递归。

```haskell
         {-# LANGUAGE GADTs, KindSignatures, EmptyDataDecls #-}
         data False             -- 没有构造子

         data R :: * -> * where
           MkR :: (c (c ()) -> False) -> R (c ())

         cond_false :: R (R ()) -> False
         cond_false x@(MkR f) = f x

         -- 可能使类型检查器发散
         absurd :: False
         absurd = cond_false (MkR cond_false)

         absurd2 :: False
         absurd2 = let x = MkR cond_false in cond_false x
```

在旧版本的 GHC 中，项 `absurd` 可能使类型检查器陷入无限循环。为防止激进的内联而改写过的项 `absurd2`，能被更多版本接受。这段代码适用于 7.4 之前的 GHC 版本，也许到 GHC 7.8 又能工作了。

这段代码是这样推导出来的。我们的目标是通过定义一个递归的（而不仅仅是归纳的）数据类型来编码 Russell 悖论，比如

```haskell
         data R = MkR (R -> False)
```

类型 `R -> False` 可以看作 `R` 的否定。于是 `R` 的值就携带着自身不存在的证明。换个角度看，像 `R` 这样的递归数据类型让我们能表达不动点组合子，从而导致逻辑上的不一致。然而上面 `R` 的定义依赖类型层的递归，而这正是我们想避免的。我们通过给 `R` 加参数来打破递归的结：

```haskell
         data R c = MkR (c -> False)
```

我们希望用 `R` 实例化类型变量 `c`，以重新得到想要的递归类型。非直谓性——用包含 `R c` 本身在内的所有类型的类来定义类型类 `R c`——在这里至关重要。然而我们不能用 `R` 实例化 `c`，因为两者的 kind 不同：`c` 的 kind 是 `*`，而 `R` 是类型构造子，kind 为 `*->*`。一个天真的变通办法

```haskell
         data R c = MkR (c () -> False)
```

行不通：`c` 的 kind 现在虽然是 `*->*`，`R` 的 kind 却是 `(*->*)->*`，不能代入 c。用普通的数据类型，我们就此卡住了——其原因与简单类型 lambda 演算中无法表达自应用#emph[完全]相同。非直谓性本身并不导致不一致。

GADT 前来解围，提供了所需的“相移”。用原始的 GADT 记法写出来就是

```haskell
         data R c' = c' ~ c () => MkR (c () -> False)
```

现在 `c'` 受约束而具有 `c ()` 的形式，其 kind 为 `*`。类型变量 `c` 的 kind 是 `*->*`；`R` 也是这个 kind，因而可以代入 `c`。于是数据类型实例 `R (R ())`（`c'` 实例化为 `R ()`，`c` 成为 `R`）的值是 `MkR (R () -> False)`。这还不完全是悖论：类型为 `R (R ())` 的值携带的只是 `R ()` 的否定。不过这个错位很容易修正：

```haskell
         data R c' = c' ~ c () => MkR (c (c ()) -> False)
```

用 `R` 实例化 `c`，并注意到当 `c'` 为 `R ()` 时 `R (R ())` 与 `R c'` 重合，就得到了想要的恶性循环。

在 `cond_false` 的定义中，参数 `x` 必须具有类型 `R (c ())`，因为它是由数据构造子 `MkR` 构造的。另一方面，`cond_false` 的类型签名赋予 `x` 的类型是 `R (R ())`。我们得到等式 `R (R ()) ~ R (c ())`，由 `R` 的单射性化简为 `R () ~ c ()`。要再往前走，需要 System FC 中称为 `Fst` 的性质：由 `a x ~ b y` 可推出 `a ~ b`，这就给出了想要的实例化 `R ~ c`。性质 `Fst` 在 GHC 7.4 中被去掉了，但据说正在恢复的路上。到那时这个例子就又能工作了。GHC 7.4 给出的错误信息相当有说明力，印证了我们的分析：

```
         Could not deduce (c ~ R)
         from the context (R () ~ c ())
           bound by a pattern with constructor
                      MkR :: forall (c :: * -> *). (c (c ()) -> False) -> R (c ()),
                    in an equation for `cond_false'
```

== 用标准的单射性推导 `absurd`

上一节讲解了如何利用单射性和性质 `Fst` 推导出见证 `False` 的 `absurd` 项。本节去掉对 `Fst` 的依赖。调整后的代码能用任何较新版本的 GHC 编译。此外，Stephanie Weirich 还说明了，把单射性作为公理加入后，这个例子可以翻译到 Coq 中。

回想一下，`Fst` 是说由 `a x ~ b y` 可推出 `a ~ b`；而较弱的、标准的单射性（可以称为 `Snd` 或 `Nth`）则是由 `T a ~ T b` 推出 `a ~ b`。我们依靠 `Fst` 从 `c () ~ R ()` 得到 `c ~ R`。要避免 `Fst` 而只用单射性，就需要把 `c`“移”到参数位置上——例如，对某个单射的类型构造子 `J`，把 `c ()` 换成 `J c`。和往常一样，最难的是准确说出我们想要什么。得到它倒很容易：下面是完整的代码。

```haskell
         {-# LANGUAGE GADTs, KindSignatures, EmptyDataDecls #-}

         data False                         -- 没有构造子

         data J c = J (c ())

         data R :: * -> * where
           MkR :: (c (J c) -> False) -> R (J c)

         cond_false :: R (J R) -> False
         cond_false x@(MkR f) = f x

         absurd :: False
         absurd = cond_false (MkR cond_false)
```

在定义 `cond_false` 中，参数 `x` 必须具有类型 `R (J c)`，因为它由 `MkR` 构造。签名 `R (J R)` 的赋予给出等式 `R (J c) ~ R (J R)`，两次应用单射性之后就得到想要的 `c ~ R`。Stephanie Weirich 指出，GHC 化简器输出的 `cond_false` 的 System FC 项中，确实出现了两次由单射性导出的强制转换（称为 `Nth`）的应用。

借助“由假推出一切”（Ex Falso Quodlibet），这个例子还可以变得更加荒谬：

```haskell
         {-# LANGUAGE GADTs, KindSignatures #-}

         data J c = J (c ())

         data R :: * -> * -> * where
           MkR :: (c (J c) -> a) -> R a (J c)

         cond_false :: R a (J (R a)) -> a
         cond_false x@(MkR f) = f x

         absurd :: a
         absurd = cond_false (MkR cond_false)
```

真的，每个类型都有居民，而 `absurd` 就是证据。

== 用数据族推导 `absurd`

定义非参数化的数据类型——对参数类型做分情形分析的多态数据类型——GADT 并非唯一的办法。数据族是另一种途径。把这个荒谬的例子改写成用数据族的版本是直截了当的。下面是完整的代码。

```haskell
         {-# LANGUAGE TypeFamilies, EmptyDataDecls #-}
         data False             -- 没有构造子
         data J c = J (c ())

         data family R c
         data instance R (J c) = MkR (c (J c) -> False)

         cond_false :: R (J R) -> False
         cond_false x@(MkR f) = f x

         absurd :: False
         absurd = cond_false (MkR cond_false)
```

== 用类型族推导 `absurd`

数据族可以分解为普通的数据类型加上对索引类型的分情形分析。类型族负责分情形分析。下面是荒谬代码的又一个版本。

```haskell
         {-# LANGUAGE TypeFamilies, EmptyDataDecls #-}
         data False             -- 没有构造子

         data J c = J (c ())

         type family Interpret t :: *
         type instance Interpret (J c) = c (J c)

         data R c = MkR (Interpret c -> False)

         cond_false :: R (J R) -> False
         cond_false x@(MkR f) = f x

         absurd :: False
         absurd = cond_false (MkR cond_false)
```

为了解释，我们来构造 `False` 的类型推导，并指出非直谓性、单射性和类型分情形分析分别在哪里起作用。`cond_false` 定义中的模式 `x@(MkR f)` 给出如下的类型指派，其中 `a` 是尚未确定的类型：

```haskell
         x :: R a
         f :: Interpret a -> False
```

数据类型类 `R c` 的定义是非直谓的，因为 `c` 取值于所有类型，可以用 `R` 类本身的成员来实例化。`cond_false` 的类型签名和项 `MkR cond_false` 就做了这样的实例化。`cond_false` 的签名赋予 `x` 类型 `R (J R)`，给出等式 `R a ~ R (J R)`。类型构造子 `R` 的单射性把这个等式变为 `a ~ J R`。在 `f` 的类型中用 `J R` 代换 `a`，得到 `Interpret (J R)`，它与类型族实例相匹配，因而改进为 `R (J R)`。这一改进必须拆开类型 `J R`，提取其组成部分。改进之后，`f` 的参数类型与 `x` 的类型相符，`cond_false` 的类型检查就成功了。在 `absurd` 中，`cond_false` 的参数类型要求 `MkR cond_false` 具有类型 `R (J R)`，由单射性得出 `c` 实例化为 `J R`。应用类型族实例之后，类型检查器断定 `MkR cond_false` 和 `absurd` 都是类型正确的。
