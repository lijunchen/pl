#import "../common.typ": *

= 双消费者的去森林化 <oleg-de-biforestation>

#note[原文：#link("https://okmij.org/ftp/Haskell/de-biforestation.lhs")[De-biforestation]，1.2 版，2002 年 12 月；较早的版本于 2002 年 12 月 3 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#de-biforestation")[De-biforestation]（已收入本文集的《用 Haskell 讲算法与数据结构》）。]

去森林化通常定义为，消除单个生产者与单个消费者之间的中间数据结构。Jorge Adriano［1］举了一个有趣的例子：一个生产者供给两个独立的消费者。两条数据流相互依赖。而且，生产的速率并不均匀：在一条流中生成一个元素，可能需要在另一条流中生成上万亿个数据项。如果正在求值的是第一个消费者，它就会驱使生产者求值，直到生产者产出一项为止。顺带在另一条流中产生的上万亿个数据项，就得存在某个地方。用更偏向操作系统的说法，求值器一般不能并行地归约两个表达式。如果它选定了一个流消费者，另一个就搁置一旁。第一个流消费者“等待”值的时候，第二个流消费者“阻塞”着，因此相应的流必须缓冲起来，有时代价很大。

［1］ #link("http://www.haskell.org/pipermail/haskell-cafe/2002-November/003546.html")

下面考虑一般情形下一个生产者、两个消费者的问题，推导出去森林化的版本，已产生的数据项一概不必缓冲。内存驻留剖析显示没有空间泄漏。文中还考虑把流“并行地”写入两个不同的文件，解法是安全的，而 I/O 实际上又是交错进行的。去森林化的解法，的确是经过一系列等价变换#emph[推导]出来的。事实上，推导出的代码第一次试就运行成功了。

== 问题

在原来的例子中，两个消费者把收到的数据写入各自的文件。先把问题一般化。首先假定，两条相互递归的流由#emph[前流]（pre-stream）状态上的转移函数

```haskell
transition:: (a,b) -> (a,b)
```

来规定。前流的状态是一对值。把前流拆成 `fst` 分量和 `snd` 分量，再分别应用两个不同的过滤器，就得到所说的两条流。正是过滤这一步，使得生产的速率不均匀。

```haskell
import IO

infixr 0 $^$
-- 不能用模式匹配来拆解 state，
-- 因为模式匹配是及早的！
(f,g) $^$ state = (f $ fst state, g $ snd state)

stream transition (p,q) state@(xstate,ystate) =
 ((filter p) . (xstate :), (filter q) . (ystate :)) $^$
 (stream transition (p,q) $ transition state)
```

为了说明，试用下面的转移函数和过滤器：

```haskell
trans1 (x,y) = (y+1,x)
st_p x = x `mod` 1997 == 0
st_q = const True
```

不加过滤时，两条流是：

```haskell
Main> take 9 $ fst $ stream trans1 (\x->True,\x->True) (0,0)
[0,1,1,2,2,3,3,4,4]
Main> take 9 $ snd $ stream trans1 (\x->True,\x->True) (0,0)
[0,0,1,1,2,2,3,3,4]
```

加上过滤，则是：

```haskell
Main> take 9 $ snd $ stream trans1 (st_p,st_q) (0,0)
[0,0,1,1,2,2,3,3,4]
(443 reductions, 782 cells)
Main> take 9 $ fst $ stream trans1 (st_p,st_q) (0,0)
[0,1997,1997,3994,3994,5991,5991,7988,7988]
(6262603 reductions, 9198209 cells, 42 garbage collections)
```

在第一条流中生成每一项，的确要在第二条流中生成许多（几千个）项。

在第一个例子中，消费者对相应的流求和：

```haskell
consumers_sum stream n = (f,f) $^$ stream trans1 (st_p,st_q) (0,0)
  where f = sum . take n
```

更一般地，可以用函数 `sfoldl`（流的 fold）来写消费者。它类似于普通的 `foldl`，但可以应用于无穷的流（因此需要一个谓词来判断是否终止）。

```haskell
sfoldl sf st z (x:_) | sf x z = z
sfoldl sf st z (x:xs) = sfoldl sf st (st z x) xs
```

函数 `consumers_sum` 就可以写作

```haskell
consumers_sum' stream n =
    (fst,fst) $^$ (f,f) $^$ stream trans1 (st_p,st_q) (0,0)
 where
    f = sfoldl sf st (0,0)
    sf x (_,count) = count >= n
    st (sum,count) val = (val+sum,count+1)
```

== 推导

一般说来，生产和消费两条流的实质，可以用一个表达式来刻画。推导就从它开始：

```haskell
        (sfoldl sf1 st1 z1, sfoldl sf2 st2 z2) $^$ stream trans (p,q) (x,y)
===     { stream 的定义 }
===     (sfoldl sf1 st1 z1, sfoldl sf2 st2 z2) $^$
        ( ((filter p) . (x :), (filter q) . (y :)) $^$
          stream trans (p,q) $ trans (x,y) )
===     { 已知 a$(b$c) === (a.b) $ c
          类似地，
                  a $^$ (b $^$ c) === ((((.),(.)) $^$ a) $^$ b) $^$ c
          或者，用不那么古怪的记法
                  a $^$ (b $^$ c) === ((fst a . fst b),(snd a . snd b)) $^$ c
        }
===
        ((sfoldl sf1 st1 z1) . (filter p) . (x :),
         (sfoldl sf2 st2 z2) . (filter q) . (y :)) $^$
        stream trans (p,q) $ trans (x,y)
```

其中也利用了复合的结合性。注意，两个 fold，即 `sfoldl` 与 `filter` 中隐含的 fold，可以融合：

```haskell
        sfoldlf sf st p z
=def=
        (sfoldl sf st z) . (filter p)

于是  sfoldlf sf st p z (x:xs)
===     (sfoldl sf st z) $ (filter p (x:xs))
===     { filter 的定义，把条件提到外面 }
        if p x then (sfoldl sf st z (x:filter p xs))
        else (sfoldl sf st z (filter p xs))
===     { sfoldlf 的定义 }
        if p x then (sfoldl sf st z (x:filter p xs))
        else sfoldlf sf st p z xs
===     { sfoldl 的定义 }
        if p x then
           if sf x z then z
           else sfoldl sf st (st z x) (filter p xs)
        else sfoldlf sf st p z xs
===
        if p x then
           if sf x z then z
           else sfoldlf sf st p (st z x) xs
        else sfoldlf sf st p z xs
```

这样就得到了 `sfoldlf` 的递归等式。注意，`sfoldlf`（和 `sfoldl` 一样）对空列表没有定义。

现在可以把生产者—消费者问题写作

```haskell
        (sfoldl sf1 st1 z1, sfoldl sf2 st2 z2) $^$ stream trans (p,q) (x,y)
===
        ((sfoldlf sf1 st1 p z1) . (x :),
         (sfoldlf sf2 st2 q z2) . (y :)) $^$
        stream trans (p,q) $ trans (x,y)
```

已经能看到显著的简化：两条流现在以相同的速率生产了！因此，可以用一条由序对组成的流，来代替由两条流组成的序对。

但是还可以做得更好。再看看 `sfoldlf` 的等式

```haskell
        sfoldlf sf st p z (x:xs)
===
        if p x then
           if sf x z then z
           else sfoldlf sf st p (st z x) xs
        else sfoldlf sf st p z xs
```

它提示了 `sfoldl` 的一种有用的推广：

```haskell
sfoldl' sf st z True _ = z
sfoldl' sf st z done (x:xs) | sf x z = sfoldl' sf st z True xs
sfoldl' sf st z done (x:xs) = sfoldl' sf st done (st z x) xs
```

现在可以引入

```haskell
sfoldlf' sf st p done z =def= (sfoldl' sf st done z) . (filter p)
```

它服从等式

```haskell
        sfoldlf' sf st p done z (x:xs)
===
        if done then z
        else
           if p x then
              if sf x z then sfoldlf' sf st z True xs
              else sfoldlf' sf st p done (st z x) xs
           else sfoldlf' sf st p done z xs
===     { 把条件推到里面 }

        sfoldlf' sf st p
                (done || (p x && sf x z))
                (ss sf st p done z x)
                xs
其中
        ss sf st p done z x =
           if done then z
                 else if p x then if sf x z then z else (st z x)
                      else z
```

发生了一件非凡的事：我们得到了左递归！

应当指出，引入参数 `done`，与物理学中的一种常见技巧不无相似之处，那就是借助 Dirac δ 函数把值变成泛函。

现在可以写出

```haskell
        sfoldlfs sf1 st1 done1 z1 sf2 st2 done2 z2 (p,q) trans state@(x,y)
=def=
        (sfoldl' sf1 st1 done1 z1, sfoldl' sf2 st2 done2 z2)
        $^$ stream trans (p,q) (x,y)
===
        ((sfoldl' sf1 st1 done1 z1) . (filter p) . (x :),
         (sfoldl' sf2 st2 done2 z2) . (filter q) . (y :)) $^$
        stream trans (p,q) $ trans (x,y)
===
        (\tail-> sfoldlf' sf1 st1 p done1 z1 (x:tail),
         \tail-> sfoldlf' sf2 st2 q done2 z2 (y:tail) ) $^$
        stream trans (p,q) $ trans (x,y)
===
        (\tail-> sfoldlf' sf1 st1 p (done1 || (p x && sf1 x z1))
                         (ss sf1 st1 p done1 z1 x) tail,
         \tail-> sfoldlf' sf2 st2 q (done2 || (q y && sf2 y z2))
                         (ss sf2 st2 q done2 z2 y) tail ) $^$
        stream trans (p,q) $ trans (x,y)
===     { η 归约 }
        (sfoldlf' sf1 st1 p (done1 || (p x && sf1 x z1))
                         (ss sf1 st1 p done1 z1 x),
         sfoldlf' sf2 st2 q (done2 || (q y && sf2 y z2))
                         (ss sf2 st2 q done2 z2 y) ) $^$
        stream trans (p,q) $ trans (x,y)
===     { sfoldlfs 的定义 }
        sfoldlfs sf1 st1 (done1 || (p x && sf1 x z1))
                         (ss sf1 st1 p done1 z1 x)
                 sf2 st2 (done2 || (q y && sf2 y z2))
                         (ss sf2 st2 q done2 z2 y)
                 (p,q) trans (trans state)
```

这样就得到了原始递归的解，其中根本没有列表。去森林化彻底完成！

== 程序

现在只需把它写成程序：

```haskell
ss:: (x->z->Bool) -> (z->x->z) -> (x->Bool) -> Bool -> z -> x -> z
ss sf st p done z x =
   if done then z
   else if p x then (if sf x z then z else (st z x))
        else z

*> sfoldlfs sf1 st1 True z1 sf2 st2 True z2 (p,q) trans state = (z1,z2)
*> sfoldlfs sf1 st1 done1 z1 sf2 st2 done2 z2 flt@(p,q) trans state@(x,y) =
*>   sfoldlfs sf1 st1 (done1 || (p x && sf1 x z1)) (ss sf1 st1 p done1 z1 x)
*>            sf2 st2 (done2 || (q y && sf2 y z2)) (ss sf2 st2 q done2 z2 y)
*>            flt trans (trans state)
```

或者，把共同的参数提取出来

```haskell
sfoldlfs sf1 st1 done1 z1 sf2 st2 done2 z2 flt@(p,q) trans state =
    aux done1 z1 done2 z2 state
 where
  aux True z1 True z2 _ = (z1,z2)
  aux done1 z1 done2 z2 state@(x,y) =
      aux (done1 || (p x && sf1 x z1)) (ss sf1 st1 p done1 z1 x)
          (done2 || (q y && sf2 y z2)) (ss sf2 st2 q done2 z2 y)
          (trans state)
```

```haskell
consumers_sum'' trans n =
   (fst,fst) $^$
   sfoldlfs sf st False (0,0) sf st False (0,0) (st_p,st_q) trans (0,0)
 where
    sf x (_,count) = count >= n
    st (sum,count) val = (val+sum,count+1)
```

现在用 GHCi 来比较有森林的版本 `consumers_sum'` 与去森林化的版本 `consumers_sum''` 的性能：

```
*Main> consumers_sum' stream 8
(31952,12)
(0.26 secs, 11934436 bytes)
*Main> consumers_sum'' trans1 8
(31952,12)
(0.18 secs, 7695084 bytes)
*Main> consumers_sum' stream 16
(127808,56)
(0.86 secs, 32660328 bytes)
*Main> consumers_sum'' trans1 16
(127808,56)
(0.32 secs, 14354768 bytes)
*Main> consumers_sum'' trans1 16
(127808,56)
(0.32 secs, 14579336 bytes)
*Main> consumers_sum' stream 32
(511232,240)
(3.32 secs, 97786900 bytes)
*Main> consumers_sum'' trans1 32
(511232,240)
(0.69 secs, 28490268 bytes)
```

看来去森林化是值得的。得到的代码需要的内存更少，执行也明显更快。

在另一个测试中，编译代码时开启优化和剖析：

```haskell
main = do
      print $ consumers_sum' stream 32;
      print $ consumers_sum'' trans1 32
```

结果表明，`consumers_sum''` 只占时间的 15.4% 和内存分配的 13.7%（其中大部分来自转移函数）。#footnote[译注　原文此处作 `consumers_sum'`；从上下文看，占比小的应是去森林化的版本 `consumers_sum''`。]更令人振奋的是，`print $ consumers_sum'' trans1 32` 的内存驻留剖析什么也没有显示：没有任何东西驻留。相反，`print $ consumers_sum' stream 32` 的驻留剖析显示出严重的空间泄漏，驻留的内存达 12 MB。

== 写入两个文件

可是，Jorge Adriano 原来的问题呢？能不能把两条流写入两个不同的文件，并且#emph[安全地]交错 I/O？能。我们需要 `sfoldlfs` 的一个版本，让两个消费者共享同一个种子：

```haskell
sfoldlfs1 sf1 st1 done1 sf2 st2 done2 flt@(p,q) trans z state =
    aux done1 done2 z state
 where
  aux True True z _ = z
  aux done1 done2 z state@(x,y) =
      aux (done1 || (p x && sf1 x z)) (done2 || (q y && sf2 y z))
          (ss sf2 st2 q done2 (ss sf1 st1 p done1 z x) y)
          (trans state)
```

```haskell
write_in_two_files file1 file2 trans max =
   (\(h1,h2) -> hClose h1 >> hClose h2) =<<
   sfoldlfs1 sf (st fst) False sf (st snd) False (st_p,st_q) trans
            (do h1 <- openFile file1 WriteMode;
                h2 <- openFile file2 WriteMode;
                return (h1,h2))  (0,0)
 where
    sf x _ = x >= max
    st selector two_handles val =
        do
          handles <- two_handles
          hPrint (selector handles) val;
          return handles

*> main = write_in_two_files "/tmp/a1" "/tmp/a2" trans1 80000
```

剖析表明，I/O 的确是交错进行的。
