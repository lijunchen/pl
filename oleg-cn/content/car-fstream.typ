#import "../common.typ": *

= 怎样取函数式流的尾部 <oleg-car-fstream>

#note[原文：#link("https://okmij.org/ftp/Haskell/car-fstream.lhs")[How to take a TAIL of a functional stream]，1.3 版，2012 年 4 月 4 日。索引页条目见 #link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html#cdr-fstream")[How to take the tail of a functional stream]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）。]

怎样取函数式流的尾部？或者说，怎样取得函数式流（成功／失败 continuation 的流）的前几个元素，而不必先把它转换成普通的 Cons/Nil 流？后一种转换并不可靠：对于严格单子上的单子式函数流，它会发散。我们的技术即使在这种情形下也能工作。

```haskell
{-# LANGUAGE Rank2Types #-}
module Streams where
import Control.Monad.Identity
```

== 流的两种表示

表示（可能无穷的）流，最常用的办法是使用下面这种#emph[递归]类型的数据结构：

```haskell
data Stream a = Nil | Cons a (() -> Stream a)
```

其中的 thunk 是显式的，因此这个定义也适用于严格的语言。流还可以纯函数式地表示。下面的类型#emph[不是]递归类型，而是高秩类型。

```haskell
newtype FStream a = SFK (forall ans. SK a ans -> FK ans -> ans)
type FK ans = () -> ans            -- 失败 continuation
type SK a ans = a -> FK ans -> ans -- 成功 continuation
unSFK (SFK a) = a
```

如果不管 `newtype` 的标签（在 Haskell 中要正确处理高秩类型，就需要它），`FStream` 就是接受两个 continuation 的函数，一个是成功 continuation，一个是失败 continuation。如果流没有元素，就调用后者。如果流至少有一个元素，就调用成功 continuation，它接受这个元素，以及另一个用来索取更多元素的失败 continuation。这种函数式流的例子，见 Ralf Hinze 的“Deriving Backtracking Monad Transformers”（ICFP'00）。

显然，两种表示之间存在对应关系。例如：

```haskell
fstream_to_stream fstream = unSFK fstream sk fk
   where fk () = Nil
         sk a fk' = Cons a fk'

stream_to_fstream Nil = SFK( \sk fk -> fk () )
stream_to_fstream (Cons a rest) =
    SFK(\sk fk ->
          sk a (\ () -> unSFK (stream_to_fstream (rest ())) sk fk))
```

一个测试用的数据流

```haskell
s1  = Cons 'a' (\ () -> Cons 'b' (\ () -> Cons 'c' (\ () -> Nil)))
f1  = stream_to_fstream s1
s1' = fstream_to_stream f1

test1 = unSFK f1 (\a k -> a:(k())) (\() -> [])
```

```haskell
*Streams> test1
"abc"
```

Mitch Wand 和 D. Vaillancourt（见 ICFP'04）更形式化地描述了这种对应关系。

== 难题

然而，两种表示之间有一个明显的差别。求 `Stream` 的前两个元素很容易：

```haskell
stream_take:: Int -> Stream a -> [a]
stream_take 0 _ = []
stream_take n (Cons a r) = a : (stream_take (n-1) $ r ())
```

要求 `FStream` 的前两个元素，看来几乎不可能不先把它全部转换成 `Stream`。如果是单子式的函数流，这种转换就成了问题：

```haskell
newtype MFStream m a = MSFK (forall ans. MSK m a ans -> MFK m ans -> m ans)
type MFK m ans = m ans                     -- 失败 continuation
type MSK m a ans = a -> MFK m ans -> m ans -- 成功 continuation
unMSFK (MSFK a) = a


mfstream_to_stream:: (Monad m) => MFStream m a -> m (Stream a)
mfstream_to_stream mfstream = unMSFK mfstream sk fk
   where fk = return Nil
         sk a fk' = fk' >>= (\rest -> return (Cons a (\ () -> rest)))
```

如果 `m` 是严格的单子，而函数流是无穷的，转换成 `Stream` 就会发散。的确，

```haskell
nats = nats' 0 where
  nats' n = MSFK (\sk fk -> sk n (unMSFK (nats' (n+1)) sk fk))

test2 = runIdentity (mfstream_to_stream nats >>= (return . stream_take 5))
```

```haskell
*Streams> test2
[0,1,2,3,4]
```

但是对 IO 这样的严格单子：

```haskell
test3 = mfstream_to_stream nats >>= (print . stream_take 5)
```

它什么也不打印就发散了。的确，哪怕只打印 `nats` 的第一个元素，也必须先把它全部转换成流。

== 拆分函数式流

原来，可以拆分函数式流，就好像它是数据结构一样。下面的函数返回至多只有一项的 `FStream`。这一项是序对，由原来的流的头部和#emph[其余部分的流]组成

```haskell
split_fstream :: FStream a -> FStream (a, FStream a)
split_fstream fstream = unSFK fstream ssk caseB
 where caseB () = SFK(\a b -> b ())
       ssk v fk = SFK(\a b ->
                    a (v, (SFK (\s' f' ->
                                unSFK (fk ())
                                (\ (v'',x) _ -> s' v''
                                 (\ () -> unSFK x s' f'))
                                f')))
                      (\ () -> b ()))

f11 = split_fstream f1
e1  = unSFK f11 (\ (a,_) _ -> a)  undefined
f1r = unSFK f11 (\ (_,r) _ -> r)  undefined
f1rs = split_fstream f1r
e2   = unSFK f1rs (\ (a,_) _ -> a)  undefined
```

的确，可以从有限的流 `f1` 取得前两个元素

```haskell
*Streams> e1
'a'
*Streams> e2
'b'
```

单子式的情形（几乎是直接引自与单中杰、Amr A. Sabry 和 Daniel P. Friedman 合作的论文）

```haskell
split_mfstream :: Monad m => MFStream m a -> m (MFStream m (a, MFStream m a))
split_mfstream m = unMSFK m ssk caseB
 where caseB =    return $ MSFK(\a b -> b)
       ssk v fk = return $ MSFK(\a b ->
                    a (v, (MSFK (\s' f' ->
                                fk >>= (\r -> unMSFK r
                                (\ (v'',x) _ -> s' v'' (unMSFK x s' f'))
                                f'))))
                      b)
```

```haskell
mfstream_take:: Monad m => Int -> MFStream m a -> m [a]
mfstream_take 0 _ = return []
mfstream_take n m = do
                    m' <- split_mfstream m
                    (v,rs) <- unMSFK m' (\ (v,rs) _ -> return (v,rs) )
                              undefined
                    rl <- mfstream_take (n-1) rs
                    return (v:rl)

test2' = runIdentity (mfstream_take 5 nats)
```

```haskell
*Streams> test2'
[0,1,2,3,4]
```

```haskell
test3' = mfstream_take 5 nats >>= print
```

而现在还有

```haskell
*Streams> test3'
[0,1,2,3,4]
```
