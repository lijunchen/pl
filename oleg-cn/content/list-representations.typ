#import "../common.typ": *

= 列表的种种表示及其类型 <oleg-list-representations>

#note[原文：#link("https://okmij.org/ftp/Computation/list-representations.txt")[Re: Lists vs. Monads]，2005 年 7 月 21 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#predecessor")[Predecessor and lists are not representable in simply typed lambda calculus]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

Jonathan Cast 写道：

#quote(block: true)[
#quote(block: true)[一般说来，没有递归的（或归纳的）数据类型，就定义不出大多数初始模型，因为初始模型是归纳地定义的。

用 MonadPlus 的签名定义不出 `head`、`tail` 或 `foldr`。]

好吧，没错。我忘了 Church 编码。]

恐怕在有类型的环境里，只用 Church 编码，而完全不用递归［或高秩］数据类型，会有问题。

我们来看序对的标准 Church 编码：

```haskell
{-# OPTIONS -fglasgow-exts #-}
module Foo where

cons x y p = p x y
car p = p true
cdr p = p false

true x y = x
false x y = y
```

由它可以构造列表的编码。为简单起见，这个例子里假定列表的元素都是非负数，这样 `nil` 就可以简单地编码为

```haskell
nil = cons 0 0
isnil l = car l == 0
```

我们能构造一个简单的列表：

```haskell
l1 = cons 1 (cons 2 (cons 3 nil))
```

也能取出列表的第二个元素：

```haskell
cadr = car . cdr
t11 = cadr l1
```

可是，列表上的通用函数一个也写不出来，例如取列表的第 n 个元素，更不用说对列表做 fold 了：

```haskell
nth 0 l = car l
-- nth n l = nth (n-1) (cdr l)

-- fldr f z l = if (isnil l) then z else f (car l) (fldr f z (cdr l))
```

那两行注释掉的代码，只要放开任何一行，就会出错：

```
Occurs check: cannot construct the infinite type: t = (t1 -> t1 -> t1) -> t
  Expected type: (t1 -> t1 -> t1) -> (t1 -> t1 -> t1) -> t
  Inferred type: (t1 -> t1 -> t1) -> t
In the first argument of `cdr', namely `l'
In the second argument of `nth', namely `(cdr l)'
```

的确，`cdr` 的类型是

```haskell
cdr :: ((t1 -> t2 -> t2) -> t) -> t
```

如果要让 `(cdr l)` 与 `l` 的类型相同（这样，能用于 `l` 的操作也就能用于 `(cdr l)`），就得把 `((t1 -> t2 -> t2) -> t)` 与 `t` 合一。没有递归类型，这是办不到的。

Church 编码的另一种变体，即把 `[1,2,3]` 表示为 `(1,(2,(3,())))`，也有同样的问题。我们同样可以取出这个列表的第一个或第二个元素，但没有递归类型，就表达不了取第 n 个元素。

在这些编码里，列表的类型反映了列表的结构；而没有类型层面的递归，类型就是良基的。所以这些编码表示不了无穷列表。

有人会说，不必要求 `(cdr lst)` 与 `lst` 类型相同，只要能用于 `lst` 的操作也能用于 `(cdr lst)` 就行。这里说的操作是 `car`、`cdr` 和 `null`，它们可以归结为一个操作，即析构子 `dons`。于是我们定义

```haskell
class L l where
    cdons :: l a -> (forall l'. L l' => a -> l' a -> w) -> w -> w

data Nil a = Nil
data Cons t a = Cons a (t a)

instance L Nil where
    cdons _ oncons onnil = onnil

instance L b => L (Cons b) where
    cdons (Cons h t) oncons onnil = oncons h t
```

也可以对 `Cons a (t a)` 中的 `t` 加以量化，得到同质的列表：

```haskell
class TL l where
    tdons :: l a -> (forall l'. TL l' => a -> l' a -> w) -> w -> w

data DL a = TNil | forall l. TL l => TCons a (l a)

instance TL DL where
    tdons TNil oncons onnil = onnil
    tdons (TCons h t) oncons onnil = oncons h t
```

现在可以写

```haskell
l2 = Cons 1 (Cons 2 (Cons 3 Nil))

cnth :: L l => Int -> l a -> a
cnth 0 l = cdons l (\h t -> h) undefined
cnth n l = cdons l (\h t -> (cnth (n-1) t)) undefined

t21 = cnth 2 l2

cfoldr :: L l => (a->b->b) -> b -> l a -> b
cfoldr f z l = cdons l (\h t -> f h (cfoldr f z t)) z

t22 = cfoldr (+) 0 l2
```

在同质的情形下则是

```haskell
l3 = TCons 1 (TCons 2 (TCons 3 TNil))

tnth :: TL l => Int -> l a -> a
tnth 0 l = tdons l (\h t -> h) undefined
tnth n l = tdons l (\h t -> (tnth (n-1) t)) undefined

t51 = tnth 2 l3
```

后一种编码支持无穷列表：

```haskell
l3i = TCons 1 (TCons 2 (TCons 3 l3i))
t52 = tnth 42 l3i
```

`Cons` 和 `DL` 都不是递归类型。问题解决了吗？别忘了，类型类不过是加了糖衣的字典传递。我们来把糖衣剥掉。

实例 `L Nil` 和 `L b => L (Cons b)` 翻译成如下的字典声明（参见 Hall 等人的论文）：

```haskell
dict'nil = ((), \Nil oncons onnil -> onnil)
dict'cons = \dict -> ((), \ (Cons h t) oncons onnil -> oncons dict h t)
```

字典的结构采用 Hall 等人所述的形式。我们定义类方法的投影函数：

```haskell
dons'm (_,x) = x
```

列表 `l2` 的字典形如

```haskell
l2'd = dict'cons $ dict'cons $ dict'cons $ dict'nil
```

我们可以定义

```haskell
cadr'd dict l = dons'm dict l (\dict h t ->
                  dons'm dict t (\_ h _ -> h) undefined) undefined
t31 = cadr'd l2'd l2
```

再试着定义

```haskell
cnth'd dict 0 l = dons'm dict l (\dict h t -> h) undefined
-- cnth'd dict n l = dons'm dict l (\dict h t -> (cnth'd dict (n-1) t))
--                    undefined
```

如果放开后面注释掉的两行，就会得到那个可怕的错误：

```
Occurs check: cannot construct the infinite type:
  t = (a, t3 -> (t -> t1 -> t2 -> t1) -> a1 -> t1)
  Expected type: (a, t3 -> (t -> t1 -> t2 -> t1) -> a1 -> t1)
  Inferred type: t
In the first argument of `cnth'd', namely `dict'
In a lambda abstraction: \ dict h t -> (cnth'd dict (n - 1) t)
```

的确，传给 `cnth'd` 递归调用的字典，必须与 `cnth'd` 收到的字典有同样的“结构”。没有递归，就无法表达这个事实。顺便说一句，Hall 等人的系统其实并不允许类 `L`，因为他们的目标语言没有递归类型。如果有同构递归类型，字典就可以这样实现：

```haskell
newtype LDict l a = LDict (forall w. l a ->
                      (forall l'. LDict l' a -> a -> l' a -> w) -> w -> w)


ldict'nil = LDict (\Nil oncons onnil -> onnil)
ldict'cons = \dict -> LDict (\ (Cons h t) oncons onnil -> oncons dict h t)

ldons'm :: LDict l a ->
         l a -> (forall l'. LDict l' a -> a -> l' a -> w) -> w -> w
ldons'm (LDict x)  = x

cnth'ld :: LDict l a -> Int -> l a -> a
cnth'ld dict 0 l = ldons'm dict l (\dict h t -> h) undefined
cnth'ld dict n l = ldons'm dict l (\dict h t -> (cnth'ld dict (n-1) t))
                      undefined

l2'ld = ldict'cons $ ldict'cons $ ldict'cons $ ldict'nil
t42 = cnth'ld l2'ld 2 l2
```

可话说回来，要是有递归类型，我们又何必费这么大劲用这种办法实现列表呢……

还有第三条路：把列表表示为 fold：

```haskell
type ListAsFoldR a = forall b. (a -> b -> b) -> b -> b

lfnil f z = z
lfcons a l = \f z -> f a (l f z)

l4 = lfcons 1 $ lfcons 2 $ lfcons 3 $ lfnil
l4i = lfcons 1 $ lfcons 2 $ lfcons 3 $ l4i
```

类型 `ListAsFoldR` 显然不是递归的［但却是高秩的！］。我们可以类似地定义 `ListAsFoldL`。流数据类型

```haskell
newtype FStream a = SFK (forall ans. SK a ans -> FK ans -> ans)
type FK ans = () -> ans            -- 失败 continuation
type SK a ans = a -> FK ans -> ans -- 成功 continuation
unSFK (SFK a) = a
```

也是类似的东西。后面这三种编码都支持无穷列表。

若要定义取第 n 个元素的函数，问题就来了：

```haskell
lflength :: ListAsFoldR a  -> Int
lflength l = l (const (+ 1)) 0

lfnth :: Int -> ListAsFoldR a -> a
lfnth n l = snd $ lfnth' ((lflength l) - n - 1) l
    where
    lfnth' n l = l (\a (c,e) -> if c == n then (c+1,a) else (c+1,e))
                 (0,undefined)

t61 = lfnth 2 l4
```

这段代码管用，但只对有穷列表管用。计算无穷列表的长度，显然是算不完的。要取列表的第 n 个元素，就得把计数器作为状态的一部分，随 fold 一路传递。可惜，传递是从右端开始的，而无穷列表没有右端。`ListAsFoldL` 这种表示也有同样的问题：左 fold 要扫描完整个列表才给出答案，所以只能用于有穷列表。

不过 `ListAsFoldR` 和 `FStream` 还有更大的问题：怎么取尾部？这两个类型之所以不是递归的，是因为成功 continuation（也就是 fold 所用的函数）的第二个参数是类型为 `b` 的东西，而不是列表类型的东西。那么，`FStream` 的尾部本身也是 `FStream`，不求助于递归类型，又该怎样取得它呢？这就引出了 #link("https://okmij.org/ftp/Haskell/car-fstream.lhs")[`car-fstream.lhs`]（已收入本文集的《怎样取函数式流的尾部》）中讨论的问题。可见，这个问题并不那么简单。
