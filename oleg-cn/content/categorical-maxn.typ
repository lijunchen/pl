#import "../common.typ": *

= 深度去柯里化的积：范畴论者会喜欢的写法 <oleg-categorical-maxn>

#note[原文：#link("https://okmij.org/ftp/Haskell/categorical-maxn.lhs")[Deeply uncurried products, as categorists might like them]，2003 年 4 月 30 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/polyvariadic.html#categorical-max3")[Categorical products in Haskell]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）。]

两年前，新闻组 comp.lang.functional 上有人提出了一个与 Haskell 和范畴都有关的问题［1］，这是一份迟到的答复：

#quote(block: true)[
在（比如说）范畴论中，常常写

```
]  max3 = max . (max * id)
```
]

能不能用 Haskell 写出这个式子？具体说，能不能写出更复杂的式子：

```
max7 = max3 . ((max2 * max3) * max2)
```

我们说明这是可以的，而且记法完全一样（不计 α 转换）。一个也许有用的副产品，是对任意复杂的序对，例如 `((1,2),(3,(4,5)))`，作深度的去柯里化。

== 积

最简单的 `max3` 可以用所要的形式写出来#footnote[译注　这就是作者两年前给出的答案，见《积与 max3：Haskell 中范畴意义上的积》。]：

```haskell
prod x y = \(argx,argy) -> ((x argx),(y argy))
max2 x y = if x < y then y else x

max3:: Ord a => a->a->a->a
max3 = (curry (curry ((uncurry max2) .  ((uncurry max2) `prod` id))))
```

可惜，这个解法用了太多 `curry`，难以入口。要推广到更长的函数，更是伤透脑筋。因此，问题就在于，怎样让编译器（GHC）自动地添上和去掉恰当数目的 `curry`。

看来，多变元的复合组合子［2］能帮上忙。这个组合子的规格如下：给定

```
    f:: a1->a2->.... ->cp，其中 cp 不是函数类型
和   g:: cp->d
则
    f `mcomp` g:: a1->a2->.... ->d
```

其含义显而易见。在最简单的情形 `f::a->b`（`b` 不是函数类型）下，``f `mcomp` g = g . f``。由于某个我已经想不起来的理由，与普通的复合相比，`mcomp` 的参数次序是反的。有了这样的组合子（定义见附录），就可以引入范畴积

```haskell
prod f g = f `mcomp` (\fresult -> g `mcomp` (\gresult -> (fresult,gresult)))
```

或者，经过几次 η 归约之后，

```haskell
prod f g = mcomp f ((mcomp g) . (,))
```

给定两个函数

```
f:: a1->a2->...->an->c   | c、d 不是指数类型
g:: b1->b2->...->bn->d
```

它们的积是 ``f `prod` g:: a1->a2->...->an->b1->b2->...->bn->(c,d)``。其中 a 和 b 的个数都是任意的。

对 `prod` 的表达式还可以作更多的 η 归约，得到下面这个紧凑的组合式定义：

```haskell
prod:: (MCompose a b (c -> d) e, MCompose f g (b,g) d) =>
       (h -> a) -> (c -> f) -> h -> e
prod = (. ((. (,)) . mcomp)) . mcomp
```

`prod` 的类型中的约束错综复杂地联系在一起。`prod` 最后的表达式与 Unlambda 代码有几分相似。也许这是因为，Unlambda 和范畴论都不用“元素”，而偏爱箭头的组合。大概还有其他相似之处。

== 求最大值的函数

现在可以定义各个求最大值的函数了。要使我们的方法真正多态，反而必须先用下面的声明加以限制。其实这算不上什么限制，因为包装之下的类型可以是任何类型。可惜，类的实例遵循直觉主义逻辑，因此不能直接说“forall x. (NOT Constraint x)”。于是只好这样绕弯子：

```haskell
newtype W a = W a deriving Show
```

还需要投影后的恒等函数和基本的 `max`：

```haskell
tid:: (Ord a) => (W a)->(W a)
tid = id
max2 (W x) (W y) = if x < y then W y else W x
```

又需要“逆转” `prod` 操作，即对任意复杂的序对作深度的去柯里化。

```haskell
-- 去柯里化的应用：把积压平
class FApp f a c | a c -> f where
   fapp:: f -> a -> c

instance FApp (Char->c) Char c where
   fapp = ($)

instance FApp ((W a)-> c) (W a) c where
   fapp = ($)

instance (FApp fx a r, FApp r b c) => FApp fx (a,b) c where
   fapp f = uncurry (fapp . (fapp f))
```

```haskell
-- 测试
fappt = fapp (\a b c d e -> [a,b,c,d,e]) (('a','b'),('c',('d','e')))
```

组合子 `fapp` 和 `mcomp` 会一起出现，因此定义

```haskell
fcomp a = (. fapp) (mcomp a)
```

这个表达式可以进一步归约为 `fcomp = (. fapp) . mcomp`。可是，这样做会烧断 GHC 中的 Unlambda 保险丝。

现在真的可以写出求最大值的函数了：

```haskell
max3:: Ord a => W a->W a->W a->W a
max3 = (max2 `prod` tid) `fcomp` max2
```

它看上去与 `max3` 的范畴论表达式几乎一样。

推广起来很容易：

```haskell
max4:: Ord a => W a->W a->W a->W a -> W a
max4 = (max2 `prod` max2) `fcomp` max2
```

用范畴论的记法，它写作

```
max2 . (max2 * max2)
```

我们的记法几乎是直译。对应于交换图的其他分支，`max4` 还有别的表达式：

```haskell
-- max41 = max2 . (max3 * id)
max41:: Ord a => W a->W a->W a->W a -> W a
max41 = (max3 `prod` tid) `fcomp` max2

-- max42 = max2 . (id * max3)
max42:: Ord a => W a->W a->W a->W a -> W a
max42 = (tid `prod` max3) `fcomp` max2

-- max51 = max2 . ((max2 * id) . (max2 * max2))
max51:: Ord a => W a->W a->W a->W a -> W a -> W a
max51 = ((max2 `prod` max2) `fcomp` (max2 `prod` tid)) `fcomp` max2
```

最后，

```haskell
max7:: Ord a => W a->W a->W a->W a->W a->W a->W a->W a
max7 = ((max2 `prod` max3) `prod` max2) `fcomp` max3

max7t = max7 (W 'a') (W 'b') (W 'c') (W 'd') (W 'e') (W 'f') (W 'g')
```

也许包装 `W` 也具有某种范畴论意义。

== 参考文献

［1］ “Re: On products and max3” \
新闻组 comp.lang.functional 上的讨论串，2001 年 4 月 12 日 02:14:27 +0000

［2］ #link("https://okmij.org/ftp/Haskell/polyvar-comp.lhs")（已收入本文集的《mcomp：多变元复合》） \
代码最初以“Re: composition”为题，于 2002 年 10 月 30 日 19:09:32 -0800 发布在新闻组 comp.lang.functional 上。

== 附录：多变元复合

有了它，上面的全部代码才能运行。摘自［2］。编译标志：`-fglasgow-exts`

```haskell
class MCompose f2 cp gresult result | f2 cp gresult -> result, f2->cp
  where
    mcomp:: (f1->f2) -> (cp->gresult) -> (f1 -> result)

-- 类的实例。请记住，cp 必须是非函数类型，
-- 而且 f2 和 cp 必须相同。这些实例列举基本情形。

instance MCompose (Maybe b) (Maybe b) c c where
--mcomp f::(a->(Maybe b)) g::((Maybe b)->c) :: a->c
    mcomp f g = g . f

instance MCompose [b] [b] c c where
--mcomp f::(a->[b]) g::([b]->c) :: a->c
    mcomp f g = g . f

instance MCompose Int Int c c where
--mcomp f::(a->Int) g::(Int->c) :: a->c
    mcomp f g = g . f

instance MCompose Char Char c c where
--mcomp f::(a->Char) g::(Char->c) :: a->c
    mcomp f g = g . f

instance MCompose (W a) (W a) c c where
--mcomp f::(x->(W a)) g::((W a)->c) :: x->c
    mcomp f g = g . f

instance MCompose (a,b) (a,b) c c where
    mcomp f g  =  g . f

-- 归纳情形
instance (MCompose f2 cp gresult result) =>
      MCompose (f1->f2) cp gresult (f1->result) where
    mcomp f g = \a -> mcomp (f a) g
```
