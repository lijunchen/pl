#import "../common.typ": *

= S 先生与 P 先生之谜 <oleg-mr-s-p>

#note[原文：#link("https://okmij.org/ftp/Haskell/Mr-S-P.lhs")[Solving the "Mr.S and Mr.P" puzzle by John McCarthy]，1.3 版，2006 年 6 月 23 日。索引页条目见 #link("https://okmij.org/ftp/Algorithms.html#mr-s-p")[Representing knowledge about knowledge: \`\`Mr.S and Mr.P'' puzzle]（已收入本文集的《算法与数据结构》）。]

本文求解 John McCarthy 的“S 先生与 P 先生”之谜：

John McCarthy: Formalization of two Puzzles Involving Knowledge. 1987 \
#link("http://www-formal.stanford.edu/jmc/puzzles.html")

我们挑两个数 a 和 b，使得 a >= b，而且两个数都在 \[2,99\] 这个范围内。把积 a\*b 告诉 P 先生，把和 a+b 告诉 S 先生。

于是有了下面这段对话：

- P 先生：我不知道这两个数。
- S 先生：我早知道你不知道。我也不知道。
- P 先生：现在我知道这两个数了。
- S 先生：现在我也知道了。

我们能找出 a 和 b 吗？

下面是文学式的 Haskell 代码，可以原封不动地装入 Hugs 或 GHCi。计算需要一点时间。优化直截了当，不过我们有意选择了最简单的代码。编译过的版本应当更快。

单中杰指出了下面这篇论文：

Hans P. van Ditmarsch, Ji Ruan and Rineke Verbrugge \
Sum and Product in Dynamic Epistemic Logic \
Journal of Logic and Computation, 2008, v18, N4, pp.563--588.

它详尽地讨论了这个谜题的历史、怎样用模态的“公开宣告逻辑”来建模，以及怎样用认知模型检查器来求解。

```haskell
module MrSP where
```

首先，定义好数

```haskell
good_nums = [2..99]::[Int]
```

给定数 p，找出所有的好因子 a 和 b（a >= b），以列表返回它们（组成的序对）。我们使用显而易见、直截了当的记忆化（制表）：

```haskell
good_factors_table = map gf [0..]
 where
  gf p = [ (a,b) | a<-good_nums, b<-good_nums, a >= b, a*b==p ]

good_factors p = good_factors_table !! p
```

给定数 s，找出所有的好加数 a 和 b（a >= b），以列表返回它们组成的序对：

```haskell
good_summands_table = map gs [0..]
 where
  gs s = [ (a,b) | a<-good_nums, b<-good_nums, a >= b, a+b==s ]

good_summands s = good_summands_table !! s
```

```haskell
-- 判断列表是否恰有一个元素
singleton_p [_] = True
singleton_p _   = False
```

编码第一个事实：P 先生不知道这两个数。如果积恰有一种好的因子分解，P 先生本该知道这两个数：

```haskell
fact1 (a,b) = not (singleton_p $ good_factors $ a*b)
```

编码第二个事实：S 先生不知道这两个数。

```haskell
fact2 (a,b) = not (singleton_p $ good_summands $ a+b)
```

编码第三个事实：S 先生知道 P 先生不知道这两个数。换句话说，对凑成 a+b 的所有可能的加数，P 先生都不能确定这两个数。

```haskell
fact3 (a,b) = all fact1 (good_summands $ a+b)
```

编码第四个事实：P 先生#emph[现在]知道 `fact3` 为真，并且能够求出这两个数。也就是说，在 a\*b 的所有因子分解中，只有一种使 `fact3` 为真。

```haskell
fact4 (a,b) =  singleton_p $ filter fact3 (good_factors $ a*b)
```

第五个事实是，S 先生知道 P 先生找出了这两个数：在 a+b 的所有可能的拆分中，只有一种使 `fact4` 为真。

```haskell
fact5 (a,b) = singleton_p $ filter fact4 (good_summands $ a+b)
```

最后，计算使 `fact1` 到 `fact5` 都成立的所有数的列表：

```haskell
result = [(a,b) | a<-good_nums, b<-good_nums, a >= b,
          all ($ (a,b)) [fact1,fact2,fact3,fact4,fact5] ]
```

答案是

```haskell
*Main> result
[(13,4)]
```

也就是说，答案是唯一的。请注意，与 McCarthy 论文中的记法相比，Haskell 的记法何等简洁。
