#import "../common.typ": *

= 反类型检查器：从类型转换到项 <oleg-de-typechecker>

#note[原文：#link("https://okmij.org/ftp/Haskell/de-typechecker.lhs")[De-typechecker: converting from a type to a term]，2005 年 3 月 1 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#de-typechecker")[Reversing Haskell typechecker: converting from undefined to defined]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

本文给出一些多态函数，它们从给定的类型推导出项，适用于一类完全多态的函数，即真组合子和非真组合子。看个例子就更明白了：

```haskell
rtest4 f g = rr (undefined::(b -> c) -> (a -> b) -> a -> c) HNil f g
*HC> rtest4 (:[]) Just 'x'
[Just 'x']
*HC> rtest4 Just Right True
Just (Right True)
```

我们请 Haskell 的类型检查器推导出具有指定类型的函数。得到的是真正的函数，可以把它应用于各种参数。返回的结果确实表现得像“复合”，这正是类型所规定的。通俗地说，我们把“未定义”（`undefined`）转换成了有定义。

必须强调，这不需要修改 Haskell 编译器，也不依赖任何外部程序。特别是，尽管看来令人惊讶，我们不用 `eval` 就办到了，因为 Haskell 已经内建了反射的设施。

本文含有完整的代码，可以原封不动地装入 GHCi，在 GHCi 6.2.1 至 6.4.1 上测试过。不过，装入可能需要一会儿。把测试注释掉，装入就更快。

== 两个转换器

本文给出从类型到项的两个不同的转换器。两者都从规格（即类型）推导出程序（即项），适用于一类完全多态的函数。第一个转换器刚才已经演示过。#footnote[译注　从正文的代码来看，刚才演示的 `rr` 在后文中称为“第二个具体化器”，而下面例子中的 `reify` 称为第一个。]它相当有限，因为必须“多态地”使用推导出的函数，即不同的类型变量必须实例化为不同的类型（或者说，用户应当先实例化类型，再推导项）。第二个转换器有用得多：它能让我们“看见”具有特定类型的函数可能在做什么。例如，类型为

```haskell
(((a -> b -> c) -> (a -> b) -> a -> c) ->
 (t3 -> t1 -> t2 -> t3) -> t) -> t)
```

的函数是做什么的，也许不是一眼就能看清的。下文的测试说

```haskell
test9 = reify (undefined::(((a -> b -> c) -> (a -> b) -> a -> c) ->
                       (t3 -> t1 -> t2 -> t3) -> t) -> t) gamma0

*HC> test9
\y -> y (\d h p -> d p (h p)) (\d h p -> d)
```

也就是说，所说的函数是 X 组合子中的一个。它是非真组合子。

一种特别的应用，是把无点形式的函数转换成有点形式，以便真正理解前者。例如，理解下面这个表达式可能要花些时间

```haskell
pz = (((. head . uncurry zip . splitAt 1 . repeat) . uncurry) .) . (.) . flip
```

它是 Stephan Hohe 推导出来的，见

#link("http://www.haskell.org/pipermail/haskell-cafe/2005-February/009146.html")

我们的系统说

```haskell
test_pz = reify (undefined `asTypeOf` pz) gamma0
*HC> test_pz
\h p y -> h y (p y)
```

所以，`pz` 就是 S 组合子。

下文的一个例子表明，试图为类型 `a->b` 推导出项，会不出所料地失败。类型错误消息的意思，实质上是 `a |- b` 不可推导。

我们的系统对一类具有多态类型的函数，解决了类型居留问题。从另一个角度看，这个系统是直觉主义逻辑的蕴涵片段的证明器。实质上，我们把#emph[类型]变成逻辑程序，即一组 Horn 子句，再用 SLD 归结来求解。看到 Haskell 的类型类能胜任这项任务，实在令人欣慰。

上面的例子展示的都是完全多态的类型，即带有#emph[未实例化的]、隐含地全称量化的类型变量的类型。也就是说，我们的类型类不仅能具体化类型，还能具体化类型方案。人们常常希望能操作和比较带有#emph[未实例化的]类型变量的#emph[非 ground] 类型，却很少如愿。本文的贡献，就是一组对非 ground 类型作名义相等比较和解构的原语。先前，曾用这些工具以类型安全的方式实现嵌套的单子式区域，而不必给区域强加全序。单子式区域见 M. Fluet 和 G. Morrisett 的论文（ICFP04）。

== 类型方案上的相等谓词

这里简短地说说类型方案上的相等谓词，更详细的论述将另文给出。

要得到相等，需要下面的重叠实例扩展

```haskell
{-# OPTIONS -fglasgow-exts #-}
{-# OPTIONS -fallow-undecidable-instances #-}
{-# OPTIONS -fallow-overlapping-instances #-}
{-# OPTIONS -fallow-incoherent-instances #-}

module HC where
```

必须指出，扩展 `-fallow-overlapping-instances` 和 `-fallow-incoherent-instances` #emph[只]用于测试类型相等。有了这些扩展以及下列声明

```haskell
class C a where op:: a -> Int
instance C a where ...
instance C Bool where ...
data W  = forall a. W a
```

表达式

```haskell
case W () of W x -> op x
```

就是良类型的，所选的实例是 `instance C a`。对 `TypeEq` 来说，这种行为保证了，量化变量只与自身相等，不与任何别的东西相等。因此，这段代码对重叠实例的使用，是定义良好而且可靠的。

这个非凡特性的存在，是由实现它的 Simon Peyton-Jones 指出的。

本文末尾的代码，在量化的类型变量上定义名义相等：量化变量只与自身相等。不妨把这种类型变量想象成 Skolem 化了的。幸好，GHC 好心地替我们作了全部的 Skolem 化。例如，

```haskell
*FP> type'eq id id
HFalse
```

因为恒等函数的类型 `a->a` 的意思是 `forall a. a->a`，Skolem 化之后，它就变成 `sk1 -> sk1`；而上式中第二个 `id` 的类型变成 `sk2 -> sk2`。所以，两个类型不相等。的确，如果请 GHC 显示上述表达式推断出的类型

```haskell
*FP> :t type'eq id id
type'eq id id :: forall a a1 b. (TypeEq (a -> a) (a1 -> a1) b) => b
```

就能非常清楚地看到 Skolem 化。

另一方面，

```haskell
*FP> let f x = (x,x) in case f id of (u,v) -> type'eq u v
HTrue
```

因为

```haskell
*FP> :t let f x = (x,x) in case f id of (u,v) -> type'eq u v
let f x ...  :: forall a b. (TypeEq (a -> a) (a -> a) b) => b
```

也就是说，两个 `id` 的类型合一了（但它们仍然是非 ground 的）。

== 两个从类型到项的具体化器

前面说过，我们引入两个类型具体化器。第一个把类型转换成下面的项：

```haskell
data Term = Var Int | L Int Term | A Term Term -- deriving Show
```

它的定制 `Show` 实例见本文末尾。第二个具体化器把类型转换成真正的 Haskell 项。两者的差别，类似于同质列表与异质列表（HList）的差别。前一个具体化器要好解释得多。

== 把函数类型当作逻辑程序：用 SLD 归结来解类型居留问题

要解类型居留问题，即为表示成类型的命题找出项（即证明），我们使用 SLD 归结。不妨把整个过程想象成，把类型（命题）转换成由 Horn 子句组成的逻辑程序，再用 Prolog 式的求值器来求解这个程序。下面举几个类型及相应逻辑程序的例子。

对类型 `a->b->a` 应用两次蕴涵消去规则，得到下面的程序：

```prolog
t2t(a, var(1)).
t2t(b, var(2)).
?- t2t(a,X), Term = lambda(1,(lambda(2,X))).
% 解：lambda(1, lambda(2, var(1)))，即 \x y -> x
```

（复合函数的）类型 `(b -> c) -> (a -> b) -> a -> c` 对应于下面的程序：

```prolog
t2t(c,app(var(1),X)) :- t2t(b,X).
t2t(b,app(var(2),X)) :- t2t(a,X).
t2t(a,var(3)).
?- t2t(c,X), Term = lambda(1,lambda(2,lambda(3,X))).
% 解：
% lambda(1, lambda(2, lambda(3, app(var(1), app(var(2), var(3))))))
% 即 \x y z -> x (y z)
```

有一个 X 组合子［1］（它是非真组合子），类型是

```haskell
forall t a b c t1 t2 t3.
(((a -> b -> c) -> (a -> b) -> a -> c) -> (t3 -> t1 -> t2 -> t3) -> t)
-> t
```

它对应于逻辑程序

```prolog
t2t(t, app(app(var(1),X),Y)) :- t2t(u1,X), t2t(u2,Y).

% u1 表示 (a -> b -> c) -> (a -> b) -> a -> c
t2t(u1,X) :- t2t(c,Y), X = lambda(3,lambda(4,lambda(5,Y))).
t2t(c,app(app(var(3),X),Y)) :- t2t(a,X), t2t(b,Y).
t2t(b,app(var(4),X)) :- t2t(a,X).
t2t(a,var(5)).

% u2 表示 t3 -> t1 -> t2 -> t3
t2t(u2,X) :- t2t(t3,Y), X = lambda(6,lambda(7,lambda(8,Y))).
t2t(t3,var(6)).
t2t(t1,var(7)).
t2t(t2,var(8)).

?- t2t(t,X), Term = lambda(1,X).
```

后者的解，用好看的形式打印出来就是

```haskell
\f -> f (\a b c -> (a c) (b c)) (\x y z -> x)
```

我们构造这样的程序，并用普通的 SLD 归结来求解，只不过用的是 Haskell 的类型类，而不是 Prolog。

［1］ Jeroen Fokker, The Systematic Construction of a One-combinator Basis for Lambda-Terms. \
Formal Aspects of Computing 4 (1992), pp. 776-780. \
#link("http://www.cs.uu.nl/people/jeroen/article/combinat/combinat.ps")

== 更多的例子

具体化函数的一个参数是环境，即初始的假设。它往往是这样的：

```haskell
gamma0 = G HNil 0
```

其他的环境可以用来具体化#emph[开]项。

先看几个简单的例子：

```haskell
test1 = let term = \x y -> x in reify term gamma0
test2 = let term = \x y -> y in reify term gamma0
test3 = let term = \f x y -> f x in reify term gamma0

-- \f x y -> f y x
test4 = reify (__::(t -> t1 -> t2) -> t1 -> t -> t2) gamma0

-- \f g a b -> f (g a b)
test5 = let term = (.) (.) (.) in reify (undefined `asTypeOf` term) gamma0

pz = (((. head . uncurry zip . splitAt 1 . repeat) . uncurry) .) . (.) . flip
test_pz = reify (undefined `asTypeOf` pz) gamma0

-- \f g h x y -> f (g x) (h y)
test7 = let term = ((flip . ((.) .)) .) . (.) in reify term gamma0
```

非真组合子更复杂：

```haskell
-- \f -> f (\x -> x)
test6 = reify (__::((a->a)->b) -> b) gamma0

-- X 组合子
{-- 注释掉，以加快装入
test8 = let term = \a b c d -> c d (a (\x -> d))
        in reify (undefined `asTypeOf` term) gamma0

test9 = reify (undefined::(((a -> b -> c) -> (a -> b) -> a -> c) ->
                           (t3 -> t1 -> t2 -> t3) -> t) -> t) gamma0
--}
```

其他可以试试的项：

```haskell
((((.) . (.)) . (.)) . (.))
((flip .) . (((flip .) .) . (((.) . (.)) . (((.) . (.)) .))))
reify const gamma0
reify (.) gamma0
reify (asTypeOf __ (.)) gamma0
```

```haskell
test9 = reify (undefined::(((a -> b -> c) -> (a -> b) -> a -> c) ->
                   (t3 -> t1 -> t2 -> t3) -> t) -> t) gamma0

term1B = reify (undefined:: t4 -> (t3 -> t4 -> t5 -> t1) -> t6 -> t3 ->
                 (t4 -> t -> t -> t5 -> t1 -> t2) -> t -> t5 -> t2) gamma0
```

不过，类型 `a->b` 没有居留项。如果去掉下面这行的注释标记，

```haskell
--test_not_derivable = reify (__::a -> b) gamma0
```

就会得到类型错误：

```
No instances for (Resolve (Gamma (:*: (T2T (:*: a HNil)) HNil)) assum',
                  HLookup rt HNil (:*: rt assum))
  arising from use of `reify' at ...
```

也就是说，`a |- rt` 不可证明。

== 代码

=== 预备

`undefined` 会非常频繁地出现，下面是它的缩写记法

```haskell
__ = __
```

异质列表

```haskell
data HTrue
data HFalse
instance Show HTrue  where show _ = "HTrue"
instance Show HFalse where show _ = "HFalse"

data HNil = HNil deriving Show
data HCons a b = HCons a b deriving Show

-- 来自 HList 库的语法糖。感谢 Ralf Laemmel
infixr 2 :*:
infixr 2 .*.
type e :*: l = HCons e l
a .*. b = HCons a b
```

环境：`hs` 是假设，即由 `T2T` 组成的 HList，每个 `T2T` 陈述一条假设，即类型与项的关联

```haskell
data Gamma hs = G hs Int deriving Show
newtype T2T t = T2T Term deriving Show
```

把蕴涵转换成由假设组成的类型列表，次序相反

```haskell
class I2L t tl | t -> tl where
    i2l :: t -> tl
    i2l = undefined -- 它是类型层面的函数

instance (IsFunction t flag, I2L' flag t tl)
    => I2L t tl

class I2L' flag t tl | flag t -> tl

instance I2L' HFalse t (t :*: HNil)

instance (I2L x tlx, I2L y tly, HAppend tly (tlx :*: HNil) tl)
    => I2L' HTrue (x->y) tl

ti1 = i2l (__::a->b->c)
ti2 = i2l (__::(a->b)->a->b)
ti3 = i2l (__::(a -> b -> c) -> (a -> b) -> a -> c)
```

主要的具体化类

```haskell
class Reify t gamma where
    reify :: t -> gamma -> Term

instance (IsFunction t flag, I2L' flag t (rt :*: at),
          AddHyp gamma at gamma',
          Resolve gamma' ((rt :*: HNil) :*: HNil))
    => Reify t gamma where
    reify t gamma = let (varlist, gamma') = add'hyp gamma (__::at) []
                    in foldr (\ (Var v) s -> L v s )
                           (resolve gamma' (((__::rt) .*. HNil) .*. HNil) [])
                           varlist
```

用变量给顶层的假设加标签

```haskell
class AddHyp gamma tl gamma' | gamma tl -> gamma' where
    add'hyp :: gamma -> tl -> [Term] -> ([Term],gamma')

instance AddHyp gamma HNil gamma where
    add'hyp g _ varlist = (varlist,g)

instance AddHyp (Gamma ((T2T t) :*: hs)) r gamma
    => AddHyp (Gamma hs) (t :*: r) gamma where
    add'hyp (G hs varcount) _ varlist =
      let v   = (Var varcount)
          hs' = ((T2T v)::T2T t) .*. hs
      in add'hyp (G hs' (varcount + 1)) (__::r) (v:varlist)
```

=== SLD 归结算法

```haskell
class Resolve gamma goals where
    resolve :: gamma -> goals -> [Term] -> Term

instance Resolve gamma HNil where
    resolve _ _ pt = foldr1 (flip A) pt

instance (HLookup g hs (g :*: assum),
          HReverse assum assum',
          Resolve (Gamma hs) assum',
          Resolve (Gamma hs) gr)
    => Resolve (Gamma hs) ((g :*: HNil) :*: gr) where
    resolve gamma@(G hs _) _ pt =
      let T2T t1 = hlookup (__::g) hs
      in resolve gamma (__::gr) ((resolve gamma (__::assum') [t1]) : pt)

instance (AddHyp (Gamma hs) (gc :*: gcr) gamma',
          AddHyp (Gamma ((T2T gc) :*: hs)) gcr gamma',
          Resolve gamma' ((g :*: HNil) :*: HNil),
          Resolve (Gamma hs) gr)
    => Resolve (Gamma hs) ((g :*: gc :*: gcr) :*: gr) where
    resolve gamma@(G hs _) _ pt =
      let t1 = let (varlist, gamma'::gamma') =
                       add'hyp gamma (__::(gc :*: gcr)) []
               in foldr (\ (Var v) s -> L v s )
                        (resolve gamma' (((__::g) .*. HNil) .*. HNil) [])
                        varlist
      in resolve gamma (__::gr) (t1 : pt)
```

在“关联的”、以类型为索引的列表中查找

```haskell
class HLookup t l w | t l -> w where
    hlookup :: t -> l -> T2T w

instance (TypeEq t t' flag, HLookup' flag t ((T2T (t' :*: at)) :*: r) w)
    => HLookup t ((T2T (t' :*: at)) :*: r) w where
    hlookup = hlookup' (undefined::flag)

class HLookup' flag t l rt | flag t l -> rt where
    hlookup' :: flag -> t -> l -> T2T rt

instance HLookup' HTrue t ((T2T (t :*: at)) :*: r) (t :*: at) where
    hlookup' _ _ (HCons t _) = t

instance HLookup t r w => HLookup' HFalse t ((T2T t') :*: r) w where
    hlookup' _ t (HCons _ r) = hlookup t r
```

```haskell
class HAppend l1 l2 l | l1 l2 -> l where
    happend :: l1 -> l2 -> l
instance HAppend HNil l2 l2 where
    happend _ l2 = l2
instance HAppend l1 l2 l => HAppend (a :*: l1) l2 (a :*: l) where
    happend (HCons a l1) l2 = a .*. (happend l1 l2)

class HReverse l1 l2 | l1 -> l2
instance HReverse HNil HNil
instance (HReverse l1 l1', HAppend l1' (a :*: HNil) l2)
    => HReverse (a :*: l1) l2
```

=== 以好看的方式显示项

```haskell
instance Show Term where
    show (Var i) =
      case divMod i 26 of
                       (0,i) -> simple_var i
                       (j,i) -> simple_var i ++ (show j)
        where simple_var i = ["yphdcbaeijklmnofqrstuvwxgz" !! i]
    show (A e v@(Var i)) = show e ++ " " ++ show v
    show (A e1 e2) = show e1 ++ " " ++ "(" ++ show e2 ++ ")"
    show (L i e) = show' [i] e
      where show' vars (L j e) = show' (j:vars) e
            show' vars e = "\\" ++ unwords (map (show.Var) $ reverse vars) ++
                           " -> " ++ show e
```

== 第二个具体化器：从类型到真正的 Haskell 项

第二个具体化器是第一个的“提升”版本。先前使用普通 Haskell 列表的地方，现在都使用 HList。

```haskell
newtype T2TT tl t = T2TT t deriving Show

class RR t gamma where
    rr :: t -> gamma -> t

instance (IsFunction t flag, RR' flag t gamma)
    => RR t gamma where
    rr = rr' (__::flag)

class RR' flag t gamma where
    rr' :: flag -> t -> gamma -> t

instance (IsFunction x flagx, I2L' flagx x tlx,
          IsFunction y flagy, RR' flagy y ((T2TT tlx x) :*: gamma))
    => RR' HTrue (x->y) gamma where
    rr' _ _ gamma = \ (v::x) -> rr' (__::flagy) (__::y)
                                  (((T2TT v)::T2TT tlx x) .*. gamma)

instance (RResolve gamma ((t :*: HNil) :*: HNil) HNil t)
    => RR' HFalse t gamma where
    rr' _ _ gamma = rresolve gamma (((__::t) .*. HNil) .*. HNil) HNil


class RResolve gamma goals tl t | gamma goals tl -> t where
    rresolve :: gamma -> goals -> tl -> t

instance RResolve gamma HNil (t :*: HNil) t where
    rresolve _ _ (HCons t HNil) = t -- foldr1 (flip A) pt

instance RResolve gamma HNil (t1 :*: tr) (t->r)
    => RResolve gamma HNil (t :*: t1 :*: tr) r where
    rresolve g _ (HCons t r) = (rresolve g HNil r) t

instance (RHLookup g gamma (T2TT (g :*: assum) g'),
          HReverse assum assum',
          RResolve gamma assum' (g' :*: HNil) ra,
          RResolve gamma gr (ra :*: pt) t)
    => RResolve gamma ((g :*: HNil) :*: gr) pt t where
    rresolve gamma _ pt =
      let T2TT t1 = rhlookup (__::g) gamma
          ra :: ra = rresolve gamma (__::assum') (t1 .*. HNil)
      in rresolve gamma (__::gr) (ra .*. pt)
-- 非真组合子的实例留给读者作练习
```

```haskell
-- 在“关联的”、以类型为索引的列表中查找
class RHLookup t l w | t l -> w where
    rhlookup :: t -> l -> w

instance (TypeEq t t' flag,RHLookup' flag t ((T2TT (t' :*: at) tt') :*: r) w)
    => RHLookup t ((T2TT (t' :*: at) tt') :*: r) w where
    rhlookup = rhlookup' (__::flag)

class RHLookup' flag t l w | flag t l -> w where
    rhlookup' :: flag -> t -> l -> w

instance RHLookup' HTrue t ((T2TT (t :*: at) tt) :*: r)
                           (T2TT (t :*: at) tt) where
    rhlookup' _ _ (HCons t _) = t

instance RHLookup t r w => RHLookup' HFalse t ((T2TT tl' t') :*: r) w where
    rhlookup' _ t (HCons _ r) = rhlookup t r
```

几个测试：

```haskell
rtest1 = let f (x::a) (y::b) ::a = rr undefined HNil x y
       in f 1 2
rtest2 = let f x y = rr (undefined::a->b->b) HNil x y
       in f 1 2

-- \f x y -> f x :: forall t t1 t2. (t -> t1) -> t -> t2 -> t1
rtest3 = let t f x y = rr (undefined::(t -> t1) -> t -> t2 -> t1) HNil f x y
       in t Just 1 'c'

rtest4 f g = rr (undefined::(b -> c) -> (a -> b) -> a -> c) HNil f g
-- *HC> rtest4 (:[]) (\x -> (True,x)) 10
-- [(True,10)]
-- 必须是真正多态的！
```

== 类型方案的相等与解构

```haskell
class IsFunction a b | a -> b
instance TypeCast f HTrue => IsFunction (x->y) f
instance TypeCast f HFalse => IsFunction a f

-- 原样取自 HList 库
class TypeCast   a b   | a -> b, b->a   where typeCast   :: a -> b
class TypeCast'  t a b | t a -> b, t b -> a where typeCast'  :: t->a->b
class TypeCast'' t a b | t a -> b, t b -> a where typeCast'' :: t->a->b
instance TypeCast'  () a b => TypeCast a b where typeCast x = typeCast' () x
instance TypeCast'' t a b => TypeCast' t a b where typeCast' = typeCast''
instance TypeCast'' () a a where typeCast'' _ x  = x

class TypeEq' () x y b => TypeEq x y b | x y -> b
    where type'eq :: x -> y -> b
          type'eq _ _ = undefined::b
class TypeEq' q x y b | q x y -> b
class TypeEq'' q x y b | q x y -> b
instance TypeEq' () x y b => TypeEq x y b
instance TypeCast b HTrue => TypeEq' () x x b
instance TypeEq'' q x y b => TypeEq' q x y b
instance TypeEq'' () x y HFalse
```
