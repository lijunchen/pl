#import "../common.typ": *

= 顺着样板代码一路粉碎：怎样遍历不存在的项 <oleg-smash-along>

#note[原文：#link("https://okmij.org/ftp/Haskell/smash-along.txt")[Smash along your boilerplate; how to traverse a non-existent term]，2007 年 6 月 5 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/generics.html#Smash")[Smash along your boilerplate]（已收入本文集的《Haskell 中的数据泛型与数据可扩展程序设计》）。]

我们把“Smash your boilerplate”这种泛型编程方法推广到可扩展的遍历策略。在预先定义好的 `gmap`、归并、两个项同步遍历等策略之外，程序员随时可以添加一类新的遍历。本文展示这样一个扩展，即惰性的 `gmap`，并用它来映射不存在的项。由此可以实现 `gminimum` 和 `gmaximum`，它们遍历 `undefined`，产生所要类型的完全有定义的最小（或最大）项：

```haskell
gminimum () :: (Maybe Int,Either Bool (Maybe Char))
 ==> (Nothing,Left False)
gmaximum () :: (Maybe Int,Either Bool (Maybe Char))
 ==> (Just 2147483647,Right (Just '\1114111'))
```

遍历 `(undefined::(Maybe Int,Either Bool (Maybe Char)))` 的结果是 `(Nothing,Left False)`。能对不存在的项作有意义的遍历，这是 Haskell 的非严格性带来的又一个好处。

完整的代码见

#link("http://darcs.haskell.org/generics/comparison/SmashA/")

其中包括示例应用和例子，放在 Alexey Rodriguez Yakushev、Alex Gerdes 和 Johan Jeuring 的泛型编程比较框架中。代码在 GHC 6.4.1 和 6.6 下测试过。

Smash 方法的基础，是定义在 `Syb4A.hs` 开头的函数 `stapply`。它类似于 typecase，表达（或者说具体化）了 Haskell 自身的类型类选取机制：

```haskell
stapply :: spec -> a -> d -> w
```

给定一个由函数 `ai->wi` 组成的异质列表 `spec`（列表中各函数的 `ai` 和 `wi` 可以不同），以及类型为 `a` 的数据，我们检查表中有没有参数类型 `ai` 等于 `a` 的函数。有，就把它应用于该数据，返回类型为 `wi` 的结果；没有，就返回所给的默认值，其类型为 `d`。所以，`stapply` 的结果类型 `w` 是类型 `spec`、`a` 和 `d` 的（类型层面的）函数。`stapply` 与类型类对偶。例如，下面这个类型类方法

```haskell
class C a where fn :: a -> Int
instance C Bool where fn x = if x then 10 else 20
instance C Char where fn x = fromEnum x
```

的对偶是

```haskell
data ResFailure
testtyc_fn x =
    stapply ((\ (x::Bool) -> if x then (10::Int) else 20) :+:
             (\ (x::Char) -> fromEnum x) :+:
            HNil)
            x
            (undefined::ResFailure)

testtyc_fn1 = testtyc_fn True
testtyc_fn2 = testtyc_fn 'x'
-- testtyc_fn3 = show $ testtyc_fn () -- 类型错误，ResFailure 不能 show
```

这里 `ResFailure` 是一个抽象数据类型，除底之外没有任何值，也没有定义任何操作。一旦真的去用它，就会引发类型错误。（有人会说，`testtyc_fn` 对应的是封闭的类型类。就上面这个定义而言，的确如此。不过 HList 也可以是开放的。）

我们最一般的泛型函数是 `gapp`，它把一个泛型函数应用于一个项。泛型函数（毫不夸张地说）由两部分组成。第一部分是项的遍历策略，由#emph[标签] `tlab` 标识。一种策略是用所给的归并函数来“归并”项（参见对树的 fold），另一种策略则是重建项。第二部分是 `spec`，即“例外”的列表。`spec` 的每个成分都是一个函数，说明怎样变换某个特定类型的项。例外优先于泛型的遍历。

函数 `gapp` 是以泛型的方式定义的。下面的代码说的是：先看有没有例外适用，没有就作泛型遍历。

```haskell
class (STApply spec a df w, LDat tlab spec a df)
    => GAPP tlab spec a df w | tlab spec a -> df w where
    gapp :: tlab -> spec -> a -> w

instance (STApply spec a df w, LDat tlab spec a df)
    => GAPP tlab spec a df w where
    gapp tlab spec x = stapply spec x (gin tlab spec x)
```

函数 `gin` 作泛型遍历。项若有子项（而且遍历策略要求遍历它们），`gin` 就（可能）对子项调用 `gapp`。下面这个类与 SYB 的 `Data` 类相似：

```haskell
class LDat tlab spec x w | tlab spec x -> w where
    gin :: tlab -> spec -> x -> w
```

不过，在 `Data` 中，不同的遍历策略是该类的不同方法：`gfold`、`gunfold`、`gmapT` 等等；在这里，不同的策略由标签 `tlab` 标识，因此策略的集合是#emph[可扩展的]。在 SYB 中，每有一个新数据类型，就要定义一个带有好几个方法的 `Data` 实例；在这里，则要为每个新数据类型定义几个 `LDat` 实例，每个只有一个方法。

可扩展的策略，是在推广原来 Smash 方法中的类 `Dat` 和 `TDat` 时发现的。文件 `Syb4A.hs` 定义了下列常用策略。

- 重建项，用于泛型映射：

```haskell
data TL_recon = TL_recon
```

- 归并项，用于对项做 fold：

```haskell
newtype TL_red w = TL_red ([w]->w)
```

- 同上，但归并函数还接受项的构造子的名字（一个字符串）。它用于泛型的 `show`：

```haskell
newtype TL_red_ctr w = TL_red_ctr (String -> [w]->w)
```

- 同步遍历并归并两个项：遍历项 `(Couple x y)`，其中 `x` 和 `y` 类型相同，再用所给的函数 `f` 归并结果。它用于泛型的相等比较：

```haskell
data Couple a = Couple a a
data TL_red_lockstep w = TL_red_lockstep w ([w] -> w)
```

策略 `TL_recon` 是 `fmap` 的推广。下面是它的几个实例，分别针对一个原语类型、积，以及递归的和（列表）。它与 `fmap` 的类似应当一目了然。同样一目了然的是，下面的实例可以根据数据类型的定义自动产生，也就是说，`LDat` 实例可以自动导出。

```haskell
instance LDat TL_recon spec Int Int where
    gin _ spec x = x
instance (GAPP TL_recon spec a dfa wa, GAPP TL_recon spec b dfb wb)
    => LDat TL_recon spec (a,b) (wa,wb) where
    gin tlab spec (x,y) = (gapp tlab spec x, gapp tlab spec y)
instance (GAPP TL_recon spec [a] [w] [w], GAPP TL_recon spec a dfa w)
    => LDat TL_recon spec [a] [w] where
    gin tlab spec []     = []
    gin tlab spec (x:xs) = (gapp tlab spec x):(gapp tlab spec xs)
```

只用一行就能定义泛型的 `gmap`：

```haskell
gmap f = gapp TL_recon (f :+: HNil)
```

它接受一个函数 `f::a->b` 和一个项，返回的项中，所有类型为 `a` 的值都换成了相应的类型为 `b` 的值。结果的类型是计算出来的。输入项是列表时，`gmap` 就是普通的 `map`。

给定项

```haskell
termc = (["ab"],(Just 'c', Just 'd'))
```

可以把所有 `Char` 换成对应的 `Int`：

```haskell
testc1 = gmap ord termc where ord (c::Char) = fromEnum c
        *SmashA.Syb4A> testc1
        ([[97,98]],(Just 99,Just 100))
```

也可以只替换出现在 `Maybe Char` 中的 `Char`：

```haskell
testc2 = gmap maybeord termc
    where maybeord (Just (c::Char)) = Right (fromEnum c)
          maybeord Nothing = Left 0
        *SmashA.Syb4A> testc2
        (["ab"],(Right 99,Right 100))
```

普通的 `fmap` 做不到的是，我们可以把两次遍历融合起来：

```haskell
testc3 = gapp TL_recon (ord :+: maybeord :+: HNil) termc
    where maybeord (Just (c::Char)) = Right (fromEnum c)
          maybeord Nothing = Left 0
          ord (c::Char) = fromEnum c
```

甚至可以深入到函数里面去遍历和替换：

```haskell
testt3 = gmap (\x -> if x then 'a' else 'b')
              ([not], (True,('2',[(&&),(||)])))
```

推断出的类型是

```haskell
*SmashA.Syb4A> :t testt3
testt3 :: ([Bool -> Char], (Char, (Char, [Bool -> Bool -> Char])))
```

源代码中还有嵌套数据类型上的相等比较，以及各种归并（对项中所有 `Int` 求和；求项的大小；打印项，但字符串与其他列表区别对待；等等）。

程序员可以引入新的遍历策略。为了说明这一点，我们来定义策略 `TL_recon`#footnote[译注　原文此处作 `TL_con`，应为 `TL_recon`。]的惰性版本。动机是求出给定类型的最小项或最大项。这样的泛型最小值，初步可以写成

```haskell
gmin x = gmap (\ (x::Bool) -> False) x
```

它把样本项 `x` 中的所有 `Bool` 都换成最小的 `Bool`。例如，`gmin (True,False)` 应当给出 `(False,False)`。映射函数对参数显然不是严格的，所以把 `gmin` 应用于样本项 `(undefined::Bool,undefined::Bool)`，也能得到同样的结果。样本项只不过给出了所要类型的结构，也就是要遍历的结构。

也许你已经看出来，连这个也不需要！可以把 `gmin` 应用于样本项 `(undefined::(Bool,Bool))`，于是根本不必提供真正的样本项。关键在于，`(fst (undefined::(Bool,Bool)))` 是正确的表达式，求值为 `(undefined::Bool)`。所以，`undefined` 是可以拆解、可以遍历的，它能代表我们所要的任何结构的项。只要映射函数和遍历函数不是严格的，就能对它作遍历和映射，得到实实在在的结果。

然而，上面的 `TL_recon` 策略是严格的，从 `LDat` 的序对实例就能看出来：

```haskell
gin tlab spec (x,y) = (gapp tlab spec x, gapp tlab spec y)
```

这很好办，只要把 `(x,y)` 换成不可反驳的匹配 `~(x,y)`。可惜，对于和类型，问题要复杂一些（参见上面列表的 `LDat` 实例）：

```haskell
gin tlab spec []     = []
gin tlab spec (x:xs) = (gapp tlab spec x):(gapp tlab spec xs)
```

如果把模式换成不可反驳的匹配 `~[]` 和 `~(x:xs)`，第一个分支就总能匹配，第二个子句永远不起作用。应当认识到，和类型让我们面临选择。我们应当把这种选择交还给用户：报告有哪些可选的分支，让用户来选。由此得到下面的设计，它在上述 DARCS 仓库的 `Syb4ABuild.hs` 中实现。我们定义一个新的遍历标签

```haskell
newtype TL_recon_lazy = TL_recon_lazy (forall a. [a] -> a)
```

其中 `TL_recon_lazy` 的参数是用户提供的选择函数。

序对的实例很简单，因为这里没有选择的余地：

```haskell
instance (GAPP TL_recon_lazy spec a dfa wa,
        GAPP TL_recon_lazy spec b dfb wb)
    => LDat TL_recon_lazy spec (a,b) (wa,wb) where
    gin tlab@(TL_recon_lazy f) spec ~(x,y) =
      f [(gapp tlab spec x, gapp tlab spec y)]
```

和类型就有选择了，例如列表：

```haskell
instance (GAPP TL_recon_lazy spec [a] [w] [w],
          GAPP TL_recon_lazy spec a dfa w)
    => LDat TL_recon_lazy spec [a] [w] where
    gin tlab@(TL_recon_lazy f) spec x =
      f [[],
         (gapp tlab spec (head x)):(gapp tlab spec (tail x))]
```

要遍历的项既可能是空列表，也可能是非空列表。对后一种情形，我们推测式地映射它的头部和尾部，然后让用户来选。由于非严格性，除非真的需要，否则实际上什么也不会遍历。这样，泛型最小值就可以简单地定义为

```haskell
__ = error "nonexistent"
gminimum () = r
  where r = gapp (TL_recon_lazy head) lst (__ `asTypeOf` r)
        lst = (mb (__::Int)) :+: (mb (__::Bool)) :+: (mb (__::Char))
              :+: HNil
        mb :: Bounded t => t -> t -> t
        mb _ _ = minBound
```

`gmaximum` 的定义与此类似，只需把 `minBound` 换成 `maxBound`，把 `head` 换成 `last`。这就得到了开头提到的结果。再举几个例子：

```haskell
test_gmin3 = gminimum () :: (Maybe Int,[Bool])
        *SmashA.Syb4ABuild> test_gmin3
        (Nothing,[])
test_gmax1 = take 5 $ gmaximum () :: [Bool]
        *SmashA.Syb4ABuild> test_gmax1
        [True,True,True,True,True]
```

其中的 `take 5` 很说明问题。类型 `[Bool]` 的最大项是由 `True` 组成的无穷列表，而 `gmaximum` 忠实地算出了它。

函数 `gminimum` 与反类型检查器相似，两者都把“无定义”变成“有定义”。反类型检查器只产生多态函数，`gminimum` 则产生数据（包括单态函数）。
