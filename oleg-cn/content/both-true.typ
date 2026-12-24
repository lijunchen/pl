#import "../common.typ": *

= 不用模式匹配实现“与” <oleg-both-true>

#note[原文：#link("https://okmij.org/ftp/Haskell/bothTrue.txt")[Re: bothTrue]，2001 年 7 月 13 日发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Haskell/index.html#both-true")[How to implement AND without pattern-matching]（已收入本文集的《Haskell 程序设计杂篇》）。]

问题是实现函数 `bothtruth`，它当且仅当两个参数都为 `True` 时返回 `True`，但不许用函数 `(&&)`，也不许用 Haskell 的模式匹配机制。注意，Prelude 中的函数 `not` 和 `(||)` 是用模式匹配定义的。`if` 或许也依赖模式匹配。

一种解法：

```haskell
bothtruth1:: Bool -> Bool -> Bool
bothtruth1 a b = (fromEnum a) + (fromEnum b) == 2
```

`fromEnum` 没有#emph[显式地]使用模式匹配（不过在编译器自动导出的代码里，可能会隐式地用到）。

另一种解法：

```haskell
bothtruth':: Bool -> Bool -> Bool
bothtruth' a b = (a,b) == (True,True)
```

据 Hugs 的 prelude，元组的相等比较函数是编译器内建的。

下面是一种“更好的”解法，看来连隐式的模式匹配也不需要。它要求用 Hugs：

```haskell
primitive ptr_to_int "unsafePtrToInt" :: a -> Int
bothtruth2:: Bool -> Bool -> Bool
bothtruth2 a b = a `seq` b `seq` (ptr_to_int a - ptr_to_int False) +
                                 (ptr_to_int b - ptr_to_int False) ==
                                 2*(ptr_to_int True - ptr_to_int False)
```

验证：

```haskell
bothtruth2 True True -- --> True
bothtruth2 (1==1) True -- --> True
bothtruth2 (1==2) (1==2) -- --> False
bothtruth2 (1==1) (2==2) -- --> True
bothtruth2 (odd 2) (2==2) -- --> False
bothtruth2 (odd 1) ("Haskell" == "Haskell") -- --> True
```
