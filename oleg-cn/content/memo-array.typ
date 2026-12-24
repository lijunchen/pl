#import "../common.typ": *

= 用数组作受控的记忆化 <oleg-memo-array>

#note[原文：#link("https://okmij.org/ftp/Haskell/memo-array.lhs")[Memoization with an array]，1.1 版，2005 年 3 月发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#controlled-memoization")[Controlled memoization]（已收入本文集的《用 Haskell 讲算法与数据结构》）。]

另见：#link("http://www.haskell.org/pipermail/haskell-cafe/2005-March/009401.html")

Bryce Bockman 写道：

#quote(block: true)[
怎样给下面的代码加上记忆化？

```haskell
simpleCalc :: (Int,Int) -> (Int,Int)
simpleCalc (1,l) = (1,l+1)
simpleCalc (x,l) | (odd x) = simpleCalc (((3*x) + 1), 1 + l)
                 | otherwise = simpleCalc ((x `div` 2), 1 + l)

sCalc x = simpleCalc (x,0)

sCalcListRange a b = map sCalc [a..b]

sCalcListLengthRange a b = map snd (sCalcListRange a b)
```

关键是我需要计算 `maximum (sCalcListLengthRange 1 1000000)`。
]

我们首先看到，`l` 不过是“迭代计数器”，因此代码可以简化。其次，把所有的中间结果都记忆下来，代价可能很高：记忆表（例如列表）会又大又稀疏。在这样的列表中按下标查找，代价可能相当可观。

下面的解法，看来在两种代价之间取得了平衡。修改 `sc_upb` 就能改变平衡点。

```haskell
sc_upb = 100
sc = listArray (1,sc_upb) $ map sc_calc [1..]

sc_get i | i <= sc_upb = sc ! i
sc_get i = sc_calc i

sc_calc :: Int -> (Int,Int)
sc_calc 0 = (0,0)
sc_calc 1 = (1,1)
sc_calc x | odd x = let (r,c) = sc_get  (3*x + 1) in (r, c+1)
sc_calc x = let (r,c) = sc_get  (x `div` 2) in (r, c+1)

sCalcListLengthRange' a b = map (snd . sc_calc) [a..b]
```

```
*Foo> maximum $ sCalcListLengthRange 1 10000
262
(1.57 secs, 82200088 bytes)
*Foo> maximum $ sCalcListLengthRange' 1 10000
262
(1.18 secs, 61043084 bytes)
```

看来确有好处。
