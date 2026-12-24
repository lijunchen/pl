#import "../common.typ": *

= 积与 max3：Haskell 中范畴意义上的积 <oleg-categorical-max3>

#note[原文：#link("https://okmij.org/ftp/Haskell/categorical-max3.txt")[Re: On products and max3]，2001 年 4 月 11 日发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Haskell/polyvariadic.html#categorical-max3")[Categorical products in Haskell]（已收入本文集的《多变元函数与关键字参数：对上下文的类型做模式匹配》）。]

#quote(block: true)[可是 Haskell 并不会自动把这些扩展到函数上，至少我看不出怎样（不提及元素而）做到这一点。所以没法这样写（比如）：

```haskell
max3 :: a -> a -> a -> a
max3 = max . (Pair (max) (id)),
```
]

但是可以这样写：

```haskell
prod x y = \(argx,argy) -> ((x argx),(y argy))
max2 x y = if x < y then y else x

max3:: Ord a => a->a->a->a
max3 = (curry (curry ((uncurry max2) .  ((uncurry max2) `prod` id))))
max3 "Bush" "Clinton" "Roosevelt" --=> "Roosevelt"
```

要在末尾（确切地说是开头）放上恰当个数的 `curry`，很快就会变得笨拙累赘。可惜，这个过程看来无法自动化。就这个问题而言，（多）参数类反而会带来更多麻烦。

尽管如此，我们还是希望让 Haskell 系统自己把复杂的元组参数压平。例如，

```haskell
max31:: Ord a => [a]->a
max31 = flatten ((uncurry2 max2) `comp`  ((uncurry2 max2) `prodt` idt))
```

这对应于范畴论记法

```
max3 = max . (max * id)
```

我们也可以轻易地改走交换图的另一条路

```
max3 = max . (id * max)
```

写成

```haskell
max32:: Ord a => [a]->a
max32 = flatten ((uncurry2 max2) `comp`  (idt `prodt` (uncurry2 max2)))
```

容易验证 `max31` 与 `max32` 给出相同的结果：

```haskell
max32 [3.14, 2.78, 0.301] ---> 3.14
```

把上述做法推广，得到

```haskell
max41:: Ord a => [a]->a
max41 = flatten
    ((uncurry2 max2) `comp` ((uncurry2 max2) `prodt` (uncurry2 max2)))
```

它对应于

```
max4 = max . (max2 * max2)
```

以及

```haskell
max42:: Ord a => [a]->a
max42 = flatten
    ((uncurry2 max2) `comp` (idt `prodt` (uncurry3l max31)))
```

它对应于

```
max4 = max . (id * max3)
```

例如

```haskell
max41 ['c','#','a','h'] ---> 'h'
```

现在来看难看的部分。要让上面的组合天衣无缝地工作，幕后得干些脏活：

```haskell
data Sig a b = N1 (a->a) | N11 ((a,a)->b) | N11_1 (((a,a),a)->b)
        | N1_11 ((a,(a,a))->b)
        | N1_1_11 ((a,(a,(a,a)))->b)
        | N1_11_1 ((a,((a,a),a))->b)
        | N11_11 (((a,a),(a,a))->b)
        | N11_11_1 (((a,a),((a,a),a))->b)

idt = N1 id
uncurry2 f = N11 (\(x,y) -> f x y)
uncurry3l f = N11_1 (\((x,y),z) -> f [x,y,z])

prodt (N1 f) (N11 g) = N1_11 (\(argx,argy) -> ((f argx),(g argy)))
prodt (N1 f) (N11_1 g) = N1_11_1 (\(argx,argy) -> ((f argx),(g argy)))
prodt (N11 f) (N1 g) = N11_1 (\(argx,argy) -> ((f argx),(g argy)))
prodt (N11 f) (N11 g) = N11_11 (\(argx,argy) -> ((f argx),(g argy)))
prodt (N11 f) (N11_1 g) = N11_11_1 (\(argx,argy) -> ((f argx),(g argy)))

comp (N11 g) (N1_11 f) = N1_11 (\x->g(f x))
comp (N11 g) (N11_1 f) = N11_1 (\x->g(f x))
comp (N11 g) (N11_11 f) = N11_11 (\x->g(f x))
comp (N11 g) (N1_11_1 f) = N1_11_1 (\x->g(f x))
comp (N11 g) (N11_11_1 f) = N11_11_1 (\x->g(f x))

flatten (N1 f) [x] = f x
flatten (N11 f) [x,y] = f (x,y)
flatten (N11_1 f) [x,y,z] = f ((x,y),z)
flatten (N1_11 f) [x,y,z] = f (x,(y,z))
flatten (N11_11 f) [x,y,z,u] = f ((x,y),(z,u))
flatten (N11_11 f) [x,y,z,u] = f ((x,y),(z,u))
flatten (N1_11_1 f) [x,y,z,u] = f (x,((y,z),u))
```

实际上，我们是在编译器的类型推断之外，自己又并行地做了一套轻量级的类型推断。顺便说一句，我发现这个系统里的类型错误倒还更容易看懂一些。
