#import "../common.typ": *

= 可证明完美的随机洗牌及其纯函数式实现 <oleg-perfect-shuffle>

#note[原文：#link("https://okmij.org/ftp/Haskell/perfect-shuffle.txt")[\_Provably\_ perfect shuffle algorithms]，最初于 2001 年 9 月 3 日（星期一）13:59:46 -0700 发布在新闻组 comp.lang.functional 上，此后作者有过修订：2002 年 7 月 14 日补充了基于排序的洗牌算法的缺陷一节；2008 年 12 月 30 日加上“随机”这个限定词和关于扑克牌完美洗牌的附注；2009 年 4 月 23 日做了显而易见的优化，加入压力测试及其结果；2012 年 9 月 19 日说明输入序列非空。索引页条目见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#perfect-shuffle")[Provably perfect random shuffling and its pure functional implementations]。]

本文给出两个纯函数式程序，它们能#emph[完美地]、随机而均匀地对由任意元素组成的序列进行洗牌。我们证明这两个算法是正确的。算法用 Haskell 实现，可以轻而易举地改写为其他（函数式）语言。我们还讨论为什么一种常用的基于排序的洗牌算法达不到完美洗牌。

- 什么是完美的随机洗牌
- 命令式实现：交换
- 基于排序的算法及其批评
- 纯函数式的完美洗牌算法
  - 朴素的——清晰但低效的——实现
  - 基于完全二叉树的高效实现
  - 性能测试
- 关于随机数序列中重复的附注
- 关于扑克牌完美洗牌的附注

== 什么是完美的（理想的）随机洗牌

考虑一个由 n 个元素组成的非空序列：(e1, e2, ...en)，n >= 1。直观地说，完美的随机洗牌就是从所有 n! 种可能的排列构成的集合中均匀随机地选出的一个排列。设 (b1, b2, ... bn) 就是这样一个随机排列。在全部 n! 种排列中，有 (n-1)! 种把 e1 放在第一个位置，另有 (n-1)! 种把元素 e2 放在第一个位置，依此类推。因此，在完美的随机洗牌 (b1, b2, ... bn) 中，b1 是从 {e1, ... en} 中均匀随机地选出的。洗牌后序列的第二个元素 b2 是从 {e1, ... en} - {b1} 中均匀随机地选出的。洗牌结果的第三个元素 b3 是从 {e1, ... en} - {b1, b2} 中均匀随机地选出的，依此类推。因此，要进行完美的随机洗牌，我们需要一个数的序列 (r1, r2, ... rn)，其中 r1 是在 [0..n-1] 内均匀分布的随机量的一个样本，r2 是在 [0..n-2] 内均匀分布的随机量的一个独立样本，最后 rn 是 0。容易看出，(r1, r2, ... rn) 的联合概率是 1/n \* 1/(n-1) \* ... 1 = 1/n!——这正在意料之中。

== 命令式实现：交换

这个算法的命令式实现是众所周知的。把输入的非空序列 (e1, e2, ...en) 放进数组 'a'，使得一开始 a[i] = ei，i=1..n。第 1 步，从 [0..n-1] 中均匀地选出一个随机数 r1。于是 a[1+r1] 就是排列后样本的第一个元素 b1。交换 a[1+r1] 和 a[1]。这样 a[1] 中就是 b1。第 2 步，从 [0..n-2] 中均匀地选出一个随机数 r2。a[2+r2] 将是 {e1..en} - {b1} 中的一个均匀样本。交换 a[2] 和 a[2+r2] 之后，a[2] 就是 b2，而 a[3..n] 中是原序列余下的元素 {e1..en} - {b1,b2}。n-1 步之后，就完成了。这个讨论串里已经有人贴出了这个命令式算法的 OCaml 版本。

== 基于排序的算法及其批评

一种常用的洗牌算法给序列的各个元素附上随机标签，然后按标签对序列排序。虽然这个算法在实践中表现良好，但它达不到完美的随机洗牌。

考虑最简单的例子（它恰好是最坏的情形）：两个元素的序列 [a b]。按照“随机键洗牌”算法，我们选出两个二进制随机数，把第一个数与元素 'a' 关联，把第二个数与元素 'b' 关联。这两个数就是序列各元素的标签（键）。然后按键的升序对带键的序列排序。我们假定排序算法是稳定的。两个二进制随机数只有 4 种可能的组合。因此，只有四种可能的带标签序列：

```
        [(0,a) (0,b)]
        [(0,a) (1,b)]
        [(1,a) (0,b)]
        [(1,a) (1,b)]
```

排序之后，这些序列变成：

```
        [(0,a) (0,b)]
        [(0,a) (1,b)]
        [(0,b) (1,a)]
        [(1,a) (1,b)]
```

可以看到，排序之后，序列 [a, b] 出现的可能性是序列 [b, a] 的三倍。这不可能是完美洗牌。

如果使用前两节描述的算法，我们只选一个二进制随机数。如果它是 0，序列 [a, b] 保持原样。如果它是 1，就交换两个元素。两种结果的可能性相等。

此外，如果有一个 N 个元素的序列，给每个元素关联一个键——一个在 [0, M-1] 内均匀分布的随机数（其中 N!>M>=N），那么构型空间的大小是 M^N（即给序列加键有 M^N 种方式）。序列有 N! 种可能的排列。可惜，当 N>2 且 M\<N! 时，M^N 不能被 N! 整除。因此，某些排列的可能性必然比别的略大一些。

== 纯函数式的完美随机洗牌算法

我们来考虑函数式实现。代码的输入是一个非空序列 (r1, r2, ... rn)，n > 0，其中 ri 是在 [0..n-i] 内均匀分布的随机量的一个独立样本。可以取 r[i] 为 rng[i] mod (n-i)，i\<n；r[n] 是 0。这里，rng 是从均匀随机分布 [0..M-1] 中独立抽取的样本序列。rng 可以从放射性衰变的测量或公开发表的随机数表中得到。也可以对一大批被认为随机的事件（按键、以太网数据包的到达时间、来自若干 IP 地址的 TCP 数据包中的校验和等等）应用摘要函数（例如 md5）来计算 rng。有些系统有 /dev/random，它是密码学强度的随机数的来源。最后，rng 也可以是一个合适的伪随机数生成器（PRNG）。注意，PRNG 专门测试过 (rng mod k) 是均匀分布的。这句话并不意味着 (rng mod k) 的直方图是完全平坦的。即使是“真正的”随机数，对于任何有限数目的样本，一般也不会有完全平坦的直方图。重要的是直方图在卡方或 Kolmogorov–Smirnov 判据的意义下“统计地”平坦。Knuth 的一卷书非常详细地讨论了 PRNG 的检验。

=== 朴素的——清晰但低效的——实现

首先是一个朴素的函数式洗牌。注意到在序列 (r1,...rn) 中，rn 总是零。因此，我们传给函数 'shuffle' 的是一个由 n-1 个随机数组成的序列。我们总是假定 n > 0。

```haskell
extract:: Integer -> [a] -> (a,[a])
-- 给定非空列表 l，取出第 j 个元素，返回该元素以及
-- 剩余的列表。我们不关心剩余元素构成的列表的
-- 次序。j>=0。j==0 对应于第一个元素。
extract 0 (h:t) = (h,t)
extract j l = loop j l []
	where
	    loop 0 (h:t) accum = (h,accum ++ t)
	    loop j (h:t) accum = loop (j-1) t (h:accum)

-- 给定要洗牌的序列 (e1,...en)，n > 0，以及数的序列
-- (r1,...r[n-1])，其中 r[i] 是均匀随机分布 [0..n-i]
-- 的一个独立样本，计算输入序列的
-- 相应排列。

shuffle:: [b] -> [Integer] -> [b]
shuffle [e] [] = [e]
shuffle elements (r:r_others) = let (b,rest) = extract r elements
				in b:(shuffle rest r_others)
```

显然，“extract n l”的运行时间是 O(length(l))。因此，shuffle 的运行时间是 O(n^2)。

=== 基于完全二叉树的高效实现

下面是一个更精细的算法：

```haskell
-- 由叶子和内部节点构成的完全二叉树。
-- 内部节点：Node card l r
-- 其中 card 是该节点下的叶子数目。
-- 不变式：card >=2。所有内部节点总是满的。
data Tree a = Leaf a | Node !Int (Tree a) (Tree a) deriving Show

-- 把非空序列 (e1...en) 转换为完全二叉树
build_tree = grow_level . (map Leaf)
    where
    grow_level [node] = node
    grow_level l = grow_level $ inner l

    inner [] = []
    inner x@[_] = x
    inner (e1:e2:rest) = (join e1 e2) : inner rest

    join l@(Leaf _)       r@(Leaf _)       = Node 2 l r
    join l@(Node ct _ _)  r@(Leaf _)       = Node (ct+1) l r
    join l@(Leaf _)       r@(Node ct _ _)  = Node (ct+1) l r
    join l@(Node ctl _ _) r@(Node ctr _ _) = Node (ctl+ctr) l r

{-
-- 例子：
Main> build_tree ['a','b','c','d','e']
Node 5 (Node 4 (Node 2 (Leaf 'a') (Leaf 'b'))
               (Node 2 (Leaf 'c') (Leaf 'd')))
       (Leaf 'e')

-}

-- 给定要洗牌的非空序列 (e1,...en)，以及数的序列
-- (r1,...r[n-1])，其中 r[i] 是均匀随机分布 [0..n-i]
-- 的一个独立样本，计算输入序列的
-- 相应排列。

shuffle1 :: [a] -> [Int] -> [a]
shuffle1 elements rseq = shuffle1' (build_tree elements) rseq
    where
    shuffle1' (Leaf e) [] = [e]
    shuffle1' tree (ri:r_others) = extract_tree ri tree
				    (\tree -> shuffle1' tree r_others)
	     -- extract_tree n tree
	     -- 从树中取出第 n 个元素，返回
	     -- 该元素，并与删去该元素后的树配对
	     -- （只是不用配对，而是用 CPS）
	     -- 这个函数保持树的完全性这一
	     -- 不变式：所有内部节点总是满的。
	     -- 下面的模式集合有意不完备。
	     -- 缺失的情形都不可能出现（如果出现了，
	     -- 那就是错误。
    extract_tree 0 (Node _ (Leaf e) r) k = e:k r
    extract_tree 1 (Node 2 l@Leaf{} (Leaf r)) k = r:k l
    extract_tree n (Node c l@Leaf{} r) k =
	extract_tree (n-1) r (\new_r -> k $ Node (c-1) l new_r)
    extract_tree n (Node n1 l (Leaf e)) k | n+1 == n1 = e:k l

    extract_tree n (Node c l@(Node cl _ _) r) k
	| n < cl = extract_tree n l (\new_l -> k $ Node (c-1) new_l r)
	| otherwise = extract_tree (n-cl) r (\new_r -> k $ Node (c-1) l new_r)


-- 例子

t1 = shuffle1 ['a','b','c','d','e'] [0,0,0,0]
-- "abcde"
-- 注意，全为零的 rseq 使序列保持不变。

t2 = shuffle1 ['a','b','c','d','e'] [4,3,2,1]
-- "edcba"
-- (n-i | i<-[1..n-1]) 这样的 rseq 把原来的元素序列反转

t3 =  shuffle1 ['a','b','c','d','e'] [2,1,2,0]
-- "cbead"
-- 只是某个随机的洗牌结果。
```

函数 build_tree 构建一棵深度为 ceil(log2(n)) 的完全二叉树。函数 'extract_tree' 遍历这棵树，并重建一条截短的分支。这需要的步数与重建的分支长度相同，至多为 ceil(log2(n))。更精确地说，'extract_tree' 的复杂度是 ceil(log2(size(tree)))，因为 extract_tree 保持树的完全性。函数 shuffle1' 调用 'extract_tree' (n-1) 次。因此总的复杂度是 O(n\*logn)。

=== 性能测试

为了对实现进行压力测试，我们对一个由一百万零一个整数组成的序列洗牌。

```haskell
import System.Random -- 用于测试

-- 给定随机性来源 g 和整数 n>0，产生
-- 数的列表 [r1,...rn]，其中 ri 是均匀随机分布
-- [0..n-i+1] 的一个独立样本

make_rs :: RandomGen g => Int -> g -> ([Int],g)
make_rs n g = loop [] n g
  where
  loop acc 0 g = (reverse acc,g)
  loop acc n g = let (r,g') = randomR (0,n) g
		 in loop (r:acc) (pred n) g'
{-
*Shuffle> make_rs 3 (mkStdGen 800)
([3,2,1],419851139 2103410263)
*Shuffle> make_rs 3 (mkStdGen 80000)
([0,1,0],1034518374 2103410263)
-}

main = let n = 1000000
       in print $ length $ shuffle1 [1..n+1] (fst $ make_rs n (mkStdGen 17))
```

我们这样编译代码

```
   ghc -O2 sh1.hs # GHC 6.8.3, Intel(R) Pentium(R) 4 CPU 2.00GHz
```

并这样运行

```
   /usr/bin/time ./a.out +RTS -tstderr
```

得到

```
  1000001
  <<ghc: 1762688356 bytes, 3399 GCs,
         23738368/77729792 avg/max bytes residency (18 samples),
         217M in use,
         0.00 INIT (0.00 elapsed), 9.30 MUT (9.42 elapsed),
         14.39 GC (14.96 elapsed) :ghc>>
       24.42 real        23.69 user         0.61 sys
```

大部分运行时间（14 秒）花在了垃圾回收上；洗牌算法本身只用了 9.30 秒。还有很多做去森林化（deforestation）的机会（例如用流代替列表）。

== 关于随机数序列中重复的附注

#quote(block: true)[
  #quote(block: true)[……不过你得确保那些随机数各不相同，]
  线性同余生成器就有这个性质。由于它们的形式是 x' \<- (ax + b) mod m，只有当伪随机数生成器循环时才会出现重复。所以周期长的生成器产生的数不会重复。
]

恐怕事实并非如此。确实，线性同余生成器在一个周期之后会#emph[完全]重复：也就是说，对#emph[所有的] i，都有 sample[i] == sample[i+period]。但这并不意味着某个特定的样本不会在一个周期之内重复。假设有一个在 [0..M-1] 内均匀分布的随机数序列。如果第 i 个样本的值是 x，第 (i+1) 个样本也可能是 x。这一事件的概率，与第 (i+1) 个样本是 x+1 或 [0..M-1] 内任何其他给定的数的概率相同。序列中的每个样本都是独立选取的。随机数样本中可能含有子序列 (0,0,0,0)——它与 (1,2,3,4)、(3,1,4,1) 或任何其他给定的四个值的序列可能性相同。事实上，这正是 PRNG 检验之一——确保所有的二元组 (r1,r2) 或三元组 (r1,r2,r3) 出现的可能性相等。臭名昭著的 rand() 生成器通不过三元组检验——G. Forsythe、M. Malcolm、C. Moler 的书对这个生成器多有诟病。顺便说一句，给定一个随机数序列，其中两个相邻的数相同的概率是 1/M。如果要对一个 1600 个元素的序列洗牌，我们关心的是在 [0..1599] 内分布的随机数。要对这个序列洗牌，至少需要抽取 1599 个元素，即 1598 对相邻的抽取。由于两个相邻样本相同的概率是 1/1600，我们倒是应该预期会看到一对这样的样本。精确地说，按二项分布，出现这样一对样本的概率是 1598\*(1/1600)\*(1599/1600)^1597，约为 0.368。#footnote[译注　严格地说，这个表达式是恰好出现一对的概率；至少出现一对的概率是 1-(1599/1600)^1598，约为 0.632。]

== 关于扑克牌完美洗牌的附注

Dave Bayer 好意地指出，在洗扑克牌的语境中，“完美洗牌”（perfect shuffle）指的是把一副牌的两半交错起来的一个确定性过程。关于这种以及其他洗牌方式的更多细节，见

Dave Bayer, Persi Diaconis \
Trailing the dovetail shuffle to its lair \
Ann. Appl. Probab. 2 (1992), no. 2, 294-313
