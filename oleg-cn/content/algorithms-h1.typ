#import "../common.typ": *

= 用 Haskell 讲更多的算法与数据结构 <oleg-algorithms-h1>

#note[原文：#link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html")[More Algorithms and Data Structures, using Haskell]，作者最后更新于 2022 年 8 月 8 日。原页面是“用 Haskell 演示的通用算法与数据结构”的第二部分；其目录中的 Reflection without Remorse 一项即本文集所收的《把概念上的序列变成实在而高效的数据结构》，第一部分见 #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html")[AlgorithmsH.html]。]

== 测试驱动开发的奇特案例

测试驱动开发（TDD）流行起来了——这是幸事。在写代码之前先写测试，不仅能指导实现，还能让人相信实现是对的——至少在某些情形下如此。TDD 最大的好处也许是促使我们思考程序的正确性。在开始写代码之前，我们必须对代码要做什么有一个相当具体的想法：我们必须构想出理想的程序，以及检查完成的代码是否与之相符的方法。测试是检查相符性的一种方式——只能检查到一定程度，而不能完全检查：“测试只能表明错误的存在，而不能表明错误的不存在。”和许多格言一样，Dijkstra 的这句话听起来很抽象，脱离现实生活：正确得过了头，反倒不像有用的话。直到我们真正遇到一段经过充分测试的代码莫名其妙、令人难堪地失败的情况，才开始明白 Dijkstra 当初想说的是什么。我们都听说过英特尔的 FDIV 以及许多类似的故事。这种事可能发生在任何人身上，任何地方。本文讲述一个特别清楚的例证——它再一次让人想到：测试应当辅以其他判断程序正确性的标准。

示例问题来自一次程序设计竞赛；它也完全可以作为面试题。它的核心——大数的模算术——也是密码学库的核心。问题是：给定一个可以大到 `10^6` 的自然数 `n`，打印 `n!` 去掉末尾的零之后最右边的九位十进制数字。虽然最终的代码是 C 写的，但整个开发过程我们都用 Haskell。

我们选择 Haskell，是因为它让我们能轻松写下定义明确、无歧义的规约：

```haskell
        spec :: Int -> Int
        spec = fromIntegral . lastnz9 . fact . fromIntegral

        fact :: Integer -> Integer          -- n!
        fact n = product [1..n]

        lastnz9 :: Integral a => a -> a     -- 一个数的最后 9 位十进制数字，不计末尾的零
        lastnz9 n = drop0s n `mod` 10^9

        drop0s n | (q,0) <- quotRem n 10 = drop0s q
                 | otherwise = n
```

这里 `fact` 计算阶乘，`drop0s` 去掉数的十进制表示末尾的零（即不断地把数除以 10，直到不能整除为止），`mod` 运算给出结果的最后九位十进制数字（如果有那么多位的话）。这就是我们的理想程序。Haskell 的另一个好处是规约是可执行的——至少在某些情况下。因此，我们可以在单元测试中把它用作“基准真相”。

规约 `spec` 作为理想程序是完美的，它清楚地描述了预期的结果。它也能运行。然而，它不是我们想在现实中运行的东西：`spec 10^6` 会花费大量的时间和极其大量的空间。确实，`10^6!` 大约是 `(2*10^5)^(10^6)`，至少有 500 万位十进制数字。

作为第一步，着眼于最终 C 代码中的 for 循环，我们把 `fact` 改写为累加器传递风格（一路传递下去的累加器对应于 C 中的可变变量）：

```haskell
        fact_accum' :: Int -> Int -> Integer -> Integer
        fact_accum' n i acc
          | i > n     = acc
          | otherwise = fact_accum' n (i+1) (acc * fromIntegral i)

        fact_accum n = fact_accum' n 1 1
```

由于我们只需要不计末尾零的最右边九位数字，那就只累积这些：

```haskell
        fact_accum_9' :: Int -> Int -> Int -> Int
        fact_accum_9' n i acc
          | i > n     = acc
          | otherwise = fact_accum_9' n (i+1) (lastnz9 (acc * i))

        fact_accum_9 n = fact_accum_9' n 1 1
```

为了看看 `fact_accum_9` 是否符合理想的 `spec`，我们在几个样本数上测试它：37、53、100。我们得到了正确的结果。而且，我们做了“smallcheck”：对较小的 `n` 值作穷举检查：

```haskell
        all (\n -> spec n == fact_accum_9 n) [0..21]
```

Small Check 的思想是，如果有错误，它们往往会在小参数上显现出来。上面的测试返回 `True`。看来我们大功告成了：可以把解答用 C 重写，作为答案提交。

竞赛的评测软件判定我们的解答错误，没有给出任何细节。我们做了越来越多的测试，幸运的是，终于碰上了问题所在：尽管 `fact_accum_9 n` 对非常多的 `n` 都给出与 `spec n` 相同的答案，但对某些特殊的、孤立的 `n` 它偏离了理想，例如 `25`：

```haskell
        *FactLimit> spec 25
        330985984
        *FactLimit> fact_accum_9 25
        80985984
```

哪里出错了？我们仔细看看 `fact_accum_9`。显然，它是从 `spec` 推导出来的：代入累加器传递的实现 `fact_accum`，并把操作 `lastnz9` 推到“里面”。因此我们假定了 `lastnz9` 对乘法可分配：

```haskell
        lastnz9 (i*y) === lastnz9 (i * lastnz9 y)
```

其中 `i` 小于 `10^9`。这看起来是对的：`lastnz9` 底层的 `mod` 确实具有所需的性质。如果 `i` 有因子 `10`，它们会被 `lastnz9` 中的 `drop0s` 去掉。然而，我们取 `i` 为 `25`，`y` 能被 `4` 整除且末尾没有零，即对某个 `k>=0` 和 `0 < 4r < 10^9`，把 `y` 表示为 `k*10^9 + 4r`。那么

```haskell
        lastnz9 (25 * (k*10^9 + 4r)) === lastnz9 (100 * (k*10^9/4 + r))
         === lastnz9 (k*10^9/4 + r)
         | === r if k is divisible by 4
         | === lastnz9 (k*25*10^7 + r) otherwise
        lastnz9 (25 * lastnz9 (k*10^9 + 4r)) === lastnz9 (25 * 4r) === r
```

因此，如果 `k` 不能被 `4` 整除，这个假定就不成立。在我们的例子中，#raw("drop0s (fact 24) `div` 10^9") 是 `62044840173`，它确实不能被四整除。因此，我们视为理所当然的性质实际上并不成立。更糟的是，它只在相当特殊的情况下才失效，这需要一些数学才能发现。

我们来作几点观察：

+ `mod` 运算对乘法可分配：#raw("(x*y) `mod` p === ((x `mod` p) * (y `mod` p)) `mod` p")。如果 `p=10^9`，我们只需处理不超过 `10^9` 的数，它们完全可以放进 32 位有符号整数，再用一个 64 位的累加器存放乘法的中间结果。前面程序中的问题是 `mod` 与 `drop0s` 之间微妙的相互作用。
+ 如果 `n!` 有因子 `5`，它就有更多的因子 `2`。也就是说，`drop0s n!` 能被 `2` 整除，但不能被 `5` 整除。
+ `n!` 末尾所有的零都来自乘数 `n`、`n-1`、`n-2`……贡献的因子 `5`。如果我们在累积过程中抑制因子 `5`，`drop0s` 就变得多余了。我们就可以充分利用第 1 点。
+ 详细说明上一点：假设我们已经算出了 `drop0s n!`。根据第 2 点，它可以表示为 `2^k * r` 的形式，其中 `r` 是某个不能被 `5` 整除的奇数。假设 `n+1` 分解为 `2^i * 5^j * s`，其中 `s` 同样是不能被 `5` 整除的奇数。那么 `drop (n+1)!` 就是 `2^(k+i-j) * (r*s)`。根据第 2 点，我们确信 `k+i>j`。利用第 1 点中 `mod` 的性质，只需计算 `r`、`s` 以及它们的乘积 `mod 10^9`。

这些观察导出了如下算法：

```haskell
        -- 返回 (n',k)，使得 n == n'*f^k
        factors n f = go 0 n
         where go k n | (q,0) <- quotRem n f = go (k+1) q
                      | otherwise = (n,k)

        modulus = 10^9

        factl :: Int -> Int
        factl n = go 2 0 1
         where
           go i twos acc | i > n = shifts acc twos
           go i twos acc =
             let (i1,k1) = factors i 2
                 (i2,k2) = factors i1 5
             in go (i+1) (twos + k1 - k2) (acc * i2 `mod` modulus)

           -- 计算 (acc * 2^twos) `mod` modulus
           shifts acc 0 = acc
           shifts acc twos
             | twos >= 4 = shifts ((acc `shift` 4) `mod` modulus) (twos - 4)
             | otherwise = (shift acc twos) `mod` modulus
```

函数 `shifts` 通过一系列移位，执行被推迟的乘以 `2^twos` 的运算。我们再次依靠 `mod` 的性质，把所有运算的精度限制在九位十进制数字。为了速度，我们每批移四位。

把上面的算法转写成 C 相当容易（见下文）。C 代码第一次尝试就能工作，并被接受为这道题的答案。

因此，测试——以及类型——是必要的，应当使用，作为对边界情况以及把想法转写成代码时所犯的愚蠢错误的抽查。测试和类型固然有用，但对于验证来说，它们是不够的。它们必须由其他确信代码正确的方式来补充，比如从数学上思考问题。证明也是不够的，必须用测试来补充，以抽查其假设是否符合实际、其结论是否恰当。总而言之，通往正确代码没有捷径——似乎根本就没有路——就像通往发明或发现没有捷径一样。

=== 版本

当前版本为 2015 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/FactLimit.hs")[`FactLimit.hs`]（3K） \
本文所用的 Haskell 代码

#link("https://okmij.org/ftp/Haskell/factlimit.c")[`factlimit.c`]（\<1K） \
基于最优 Haskell 算法的正确版本的 C 代码

Robert P. Colwell. The Pentium Chronicles: The people, passion and politics behind Intel's landmark chips \
IEEE Society Press, 2006. Published by John Wiley & Sons, Inc. 187pp.

Bob Colwell 是英特尔内部第一个得知 FDIV 问题的经理，当时他团队的一名成员演示了奔腾中的这个缺陷（但他的 P6 中没有）。通过与奔腾的开发者交谈，Bob Colwell 弄清了这个缺陷是怎么来的。原来，对 FDIV 的改动是在奔腾设计过程的很晚阶段引入的，为的是响应节省芯片面积的号召。改动后的算法确实能放进更小的芯片面积（然而这无关紧要，因为节省出来的空间位于一个已经布好局的模块内部）。管理层起初不愿意在这么晚的阶段加入这一改动。但他们被正确性的数学证明说服了。这个证明也使验证人员在测试这一改动时没那么紧张。可惜，证明后来被发现是错误的。

FDIV 问题之后，英特尔对自动形式定理证明产生了浓厚的兴趣，这大概不是巧合。

我们很幸运，没有经过太多尝试就找到了出问题的情形。对于浮点计算（用于英特尔的 FPU），可能引起问题的数是罕见而特殊的。找到它们是一个数学问题，就像下面这篇论文所处理的那样： \
John Harrison: Isolating critical cases for reciprocals using integer factorization. \
Proc. 16th IEEE Symposium on Computer Arithmetic, Santiago de Compostela, Spain 2003, IEEE Computer Society Press, pp. 148-157 2003.

== 左 fold 与右 fold：理论与实践

理论与实践之间的差别是许多笑话的笑柄，因此也标志着一个深刻的难题。我们如何把一个理论洞见——比如说，左 fold 可以用右 fold 写出来——应用到设计数据结构遍历库这一实际问题上？我们是否应当采取人们时常遇到的那种立场：左 fold 在理论上是多余的，在设计良好的库中没有它的位置？把（道德和政治理论中的）理论洞见应用于纷乱的现实，也曾让康德等人忧虑。在 1793 年关于理论与实践的论文中，康德强调，理论规则“被设想为具有一定普遍性的原则，因而是从众多条件中抽象出来的，而这些条件却必然影响它们的应用”。因此需要判断力来辨别何时抽象是正当的、规则因而适用，何时不是。本文将阐发这一点，提醒大家：使左 fold 成为多余的那个理论，把内存消耗和运行时间中（往往很可观的）常数因子抽象掉了。内存耗尽和 k 倍的减速确实让我们担忧。因此，在实践中左 fold 并不多余，应当在数据遍历库中与右 fold 一起提供（以带提前终止的形式）。然而，抽象的理论在实践中也绝非徒劳：它指导程序变换和推理。这些在 GHC 中实现的变换，确实使得 `Prelude.foldr` 即使在实践中也能涵盖左 fold。

右 fold，比如表上的 `foldr`

```haskell
        foldr :: (a -> b -> b) -> b -> [a] -> b
        foldr f z []     = z
        foldr f z (x:xs) = f x (foldr f z xs)
```

是处理数据结构最常见、最基本的模式之一。事实上，一个数据结构可以由它的右 fold 忠实地表示——与之同构。例如，整个表处理库，从 `head` 和 `tail` 到 `drop` 和 `take`，甚至 `zipWith`，都可以完全用 `foldr` 写出来。左 fold，常被称为“reduce”，

```haskell
        foldl :: (b -> a -> b) -> b -> [a] -> b
        foldl f z []     = z
        foldl f z (x:xs) = foldl f (f z x) xs
```

同样可以写成右 fold：

```haskell
        foldl_via_foldr f z l = foldr (\e a z -> a (f z e)) id l z
```

因此，在同一个库中同时提供两种 fold 似乎是多余的。然而，我们再看一眼 `foldl_via_foldr`：那个表达式中的 `foldr` 是所谓的“二阶 fold”，它构建一个闭包，然后把闭包应用于 `z`。为了体会其代价，我们考虑一个简单例子 `foldl_via_foldr f z [e1,e2,e3]` 的求值，其中 `f`、`z` 和三个表元素是任意的，分别在按名/按需和按值调用下求值。

在按名调用（按需调用也一样）下，我们的例子如下求值：

```haskell
        foldl_via_foldr f z [e1,e2,e3]
       ===
        foldr (\e a z -> a (f z e)) id [e1,e2,e3] z
       === -- 构造 thunk (foldr (\e a z -> a (f z e)) id [e2,e3])
        (\a z -> a (f z e1)) (foldr (\e a z -> a (f z e)) id [e2,e3]) z
       ===  -- 以及一个 thunk (f z e1)
        foldr (\e a z -> a (f z e)) id [e2,e3] (f z e1)
```

我们已经构造了两个 thunk，正要强制求值第一个，把 `foldr` 再展开一次。再走几步就得到

```haskell
        === -- 一个复制了原表的大 thunk
         f (f (f z e1) e2) e3
```

这个 thunk 的结构与原表 `[e1,e2,e3]` 如出一辙。我们实质上复制了这个表——比复制还糟，因为一个 thunk（闭包）通常比一个 cons 单元占用更多的空间。我们还没完：还得把这个 thunk 归约到弱头正规形。如果 `f` 在其左参数上是严格的（比如加法），我们就得归约 `(f z e1)`，然后 `(f (f z e1) e2)`，等等——实际上又遍历了一次原表，这一次是为了计算 `f` 归约的结果。

为了比较，我们用原生的左 fold 对同一个例子求值，实际上用的是它的严格版本 `foldl'`：

```haskell
        foldl' :: (b -> a -> b) -> b -> [a] -> b
        foldl' f !z []     = z
        foldl' f !z (x:xs) = foldl' f (f z x) xs
```

归约过程，同样在按名调用下，如下所示：

```haskell
        foldl' f z [e1,e2,e3]
       ===
        foldl' f (f z e1) [e2,e3]
       === -- 强制求值 f z x
        let !v1 = f z e1 in
        foldl' f v1 [e2,e3]
       === {- ... -}
        let !v1 = f z e1 in
        let !v2 = f v1 e2 in
        let !v3 = f v2 e3 in
        v3
```

没有构造任何闭包或 thunk；我们先计算 `f z e1` 得 `v1`，然后计算 `f v1 e2`，等等——以常数空间逐个元素地归约表。相比之下，`foldl_via_foldr` 构建了两组 thunk（其大小与表的长度成正比），实际上遍历了表两次。通过给 `foldl_via_foldr` 加一个严格性标注，可以用 `foldr` 表达 `foldl'`。这样，像 `f z e1` 这样的应用会被立即归约；但 thunk `foldr (\e a z -> a (f z e)) id [e2,e3]` 等仍然要构建。配套代码中的基准测试证实了这些结论。严格的左 fold `foldl'` 是用严格函数归约表最快、最节省空间的方式：无论是解释执行 Haskell 代码，还是开启所有优化编译。在后一种情况下，`foldl'` 归约比 `foldr` 和 `foldl_via_foldr` 归约快一个数量级以上，比 `foldl'_via_foldr` 快三倍。而且，用 `foldl'` 对整数表求和真正以常数空间运行，没有任何分配。相比之下，通过 `foldr` 模拟 `foldl` 或 `foldl'`，从分配的内存量来看，就像复制了原表。（不过 `Prelude.foldr` 的情况见下文。）在数据遍历库中把 `foldl'` 作为原语提供，理由是令人信服的。

在严格语言中，支持左 fold 的理由就更加令人信服了。我们归约三元素表的例子在按值调用下这样运行：

```haskell
        foldl_via_foldr f z [e1,e2,e3]
       ===
        foldr (\e a z -> a (f z e)) id [e1,e2,e3] z
       ===
        (\a z -> a (f z e1)) (foldr (\e a z -> a (f z e)) id [e2,e3]) z
```

在应用 `(\a z -> a (f z e1))` 能够进行之前，必须先对参数 `(foldr (\e a z -> a (f z e)) id [e2,e3])` 求值，把待进行的应用压入栈中：

```haskell
        ===                    -- 对参数求值，应用压在栈上
         let f23 = foldr (\e a z -> a (f z e)) id [e2,e3] in
         (\a z -> a (f z e1)) f23 z
        === {- ... -}
         let f0 = foldr (\e a z -> a (f z e)) id [] in
         let f3 = (\a z -> a (f z e3)) f0 in
         let f23 = (\a z -> a (f z e2)) f3 in
         (\a z -> a (f z e1)) f23 z
```

此时栈看起来与原表本身十分相像，只是表元素放在闭包里而不是 cons 单元里。我们实际上把整个表复制到了栈上。对于长表，栈溢出迫在眉睫。现在我们必须展开栈：

```haskell
        ===
         let f0 = id in
         let f3 = (\a z -> a (f z e3)) f0 in
         let f23 = (\a z -> a (f z e2)) f3 in
         (\a z -> a (f z e1)) f23 z
        ===
         let f3 = (\z -> id (f z e3)) in       -- 构造闭包，一个值
         let f23 = (\a z -> a (f z e2)) f3 in
         (\a z -> a (f z e1)) f23 z
        ===
         let f3 = (\z -> id (f z e3)) in       -- 构造闭包，一个值
         let f23 = (\z -> f3 (f z e2)) in      -- 构造闭包，一个值
         (\a z -> a (f z e1)) f23 z
```

展开栈构建了闭包 `f3` 和 `f23`。表又被复制了一次，从栈复制到堆上，成为闭包。应用 `(\a z -> a (f z e1))` 可以进行了，表再被遍历一次，这一次是计算 `f` 归约：

```haskell
        ===
         let f3  = (\z -> id (f z e3)) in
         let f23 = (\z -> f3 (f z e2)) in
         f23 (f z e1)                          -- 对 (f z e1) 求值
        ===
         let f3  = (\z -> id (f z e3)) in
         let f23 = (\z -> f3 (f z e2)) in
         let v1 = f z e1 in
         f23 v1
        === {- ... -}
         let f3  = (\z -> id (f z e3)) in
         let f23 = (\z -> f3 (f z e2)) in
         let v1 = f z e1 in
         let v2 = f v1 e2 in
         let v3 = f v2 e3 in
         v3
```

总代价是：把表复制到栈上，然后又复制到堆上，需要 O(N) 的栈空间和堆空间，实际上遍历了三次。另一方面，原语的左 fold 以常数空间、只遍历表一次就完成了工作。因此，在实践中通过右 fold 模拟左 fold 是个坏主意。

一个有趣的变化是用非严格函数作 fold。例如，表的索引

```haskell
        index :: Int -> [a] -> a
        index _ []     = error $ "No such index"
        index 0 (x:_)  = x
        index n (_:xs) = index (n-1) xs
```

在理论上也可以用右 fold 表达：

```haskell
        index_foldr :: Int -> [a] -> a
        index_foldr n xs =
          foldr
            (\x r n -> if n == 0 then x else r (n - 1))
            (const (error $ "No such index"))
            xs
            n
```

与针对左 fold 的论证类似的论证可以说服我们，由于构造闭包和额外遍历的代价，通过 `foldr` 写 `index` 在实践中并不好。用 `foldl` 写 `index` 也不是好主意，因为左 fold 总是把表遍历到底。像 `index` 这样的查询函数应当在找到所需元素后立即停止扫描数据结构。因此，我们需要类似带提前终止的 `foldl` 的东西——这正是 iteratee。在严格语言中，fold 一般都是有效应的，那也许是唯一的选择。然而在 Haskell 中，还有另一个出人意料的选择。

我们已经看到，`foldl_via_foldr` 在实践中不可行，因此 `foldl'` 最好由数据处理库提供。然而，忽略内存消耗的理论在实践中也并非徒劳。在 GHC 中，专门使用 Prelude 的 `foldr` 并开启全部优化来编译 `foldl_via_foldr`，产生的代码与手写的、带显式递归的 `foldl` 相同。GHC 实现了理论上有根据的变换，#emph[可以]从标准库中去掉 `foldl` 和 `foldl'`，而不损失任何性能。

不过，我们必须把 `foldr` 改写成下面这样，这也是它在标准 Prelude 中的写法：

```haskell
        foldr_Prelude :: (a -> b -> b) -> b -> [a] -> b
        foldr_Prelude f z = go
         where
           go [] = z
           go (x:xs) = f x (go xs)
```

我们应用了一种保持等价的变换，称为“lambda 下降”（lambda-dropping），它是“lambda 提升”（lambda-lifting）的逆变换。lambda 下降的正确性已在理论上得到证明。lambda 提升在编译高阶语言时无处不在；lambda 下降的适用范围有限，因此不会自动进行。GHC 的作者们不得不手写 `foldr_Prelude`。

编译 `foldl_via_foldr` 时，GHC 先内联 `foldr_Prelude`，得到：

```haskell
        foldl_via_foldr f z l = go l z
         where
           go [] = id
           go (x:xs) = (\e a z -> a (f z e)) x (go xs)
```

下一步是两次 beta 归约，其中第二次代入了 `go xs`。一般来说，只有在按名/按需下，或者当我们能证明表达式无效应且终止时，代换一个表达式才是可靠的。在这个特定的情形中，代换显然总是有效的。（不清楚一个按值调用的编译器要多聪明才能看出这一点。）结果：

```haskell
        foldl_via_foldr f z l = go l z
         where
           go [] = id
           go (x:xs) = \z -> (go xs) (f z x)
```

或者等价地

```haskell
        foldl_via_foldr f z l = go l z
         where
           go [] z     = z
           go (x:xs) z = (go xs) (f z x)
```

这字面上就是左 fold。查看 GHC 产生的 Core 代码可以看到，`foldl_via_foldr` 和 `foldl` 编译成了相同的代码。经过内联和代码代入，GHC 推导出了左 fold。类似地，GHC 从 `index_foldr` 推导出了最优的、手写的 `index`。

把理论应用于实践确实是件麻烦事。人们必须了解理论的假设，运用自己的判断力。理论上左 fold 可以用右 fold 表达，但这一点通常并不适用于实践，因为在实践中我们关心内存耗尽和 k 倍的减速。因此，左 fold 虽然在理论上是多余的，仍应当在数据结构库中与右 fold 一起提供，特别是在按值调用的语言中。在后一种情况下，带提前终止的左 fold 是更好的原语。

我们还看到，把内存消耗和常数因子抽象掉的理论在实践中也绝非无用。这种抽象揭示了 `foldr` 的本质，并帮助推导出非常强大的优化，这些优化确实使得左 fold 在某些情况下终究成为多余，即使在实践中也是如此。以康德的两段话作结似乎很合适：“一般规则必须辅以判断的行为，借此实践者区分规则适用的情形与不适用的情形。……没有人能够一面假装精通某门知识的实践，一面又蔑视理论，而不暴露出他在这门学科上是个无知之人。”

=== 版本

当前版本为 2014 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Folds.hs")[`Folds.hs`]（9K） \
本文的完整代码，带有详细的推导和几个基准测试

#link("https://okmij.org/ftp/tagless-final/datatypes.html#data-type")[Algebraic data types and measuring strictness]（已收入本文集的《代数数据类型与模式匹配》） \
这篇文章针对不同的求值策略和表的严格性，统计了不同 fold（包括通过右 fold 实现的左 fold）的闭包和 cons 分配次数

Tim Sheard and Leonidas Fegaras: A Fold for All Seasons. FPCA 1993

#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding: Boehm-Berarducci isomorphism of algebraic data types and polymorphic lambda-terms]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》） \
Boehm 和 Berarducci 的动机是把带数据结构的程序翻译成只有函数的纯 System F 程序。

Jeremy Gibbons and Geraint Jones: The Under-Appreciated Unfold. ICFP 1998 \
这篇论文的论点之一是反对把 foldr 当作万能大锤。考察其他组合子，比如 unfold，能导出富有洞察力而高效的代码。

Olivier Danvy and Ulrik P. Schultz. Lambda-Dropping: Transforming Recursive Equations into Programs with Block Structure \
BRICS Report Series 1999, RS-99-27 \
#link("http://www.brics.dk/RS/99/27/BRICS-RS-99-27.pdf")

#link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds: A library of fold transformers (streams)]（已收入本文集的《流与增量处理》） 完全用右 fold 实现的表处理库

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#fold-stream")[From enumerators to cursors: turning the left fold inside out]（已收入本文集的《增量的多层输入处理与汇集枚举》） \
较早的一篇论证，主张把带提前终止的左 fold 作为遍历原语

Immanuel Kant: Theory and Practice \
（完整的标题，从德文直译：“论俗语：这在理论上可能是正确的，但在实践上是行不通的”） \
几段重要的引文

#quote(block: true)[
一套规则，即使是实践规则，只要这些规则被设想为具有一定普遍性的原则，因而是从众多条件中抽象出来的，而这些条件却必然影响它们的应用，就称为理论。反之，并非每一种操作［Hantierung］都是实践［Praxis］；只有那些被设想为遵循某些普遍设想的［vorgestellten］程序［Verfahrens］原则而实现的目的，才称为实践。

因为在包含规则的知性概念之上，还必须加上判断的行为，实践者借此判定某物是否是规则的一个实例。而由于并不总能再添加更多的规则来指导判断力的归摄（那会无穷无尽），所以可能有些理论家，由于缺乏判断力，一辈子都无法成为实践者。
]

引自 Jeffrie G. Murphy: Kant on Theory and Practice \
#link("http://homepages.law.asu.edu/~jeffriem/kantarticlea.htm")

#quote(block: true)[
一般规则必须辅以判断的行为，借此实践者区分规则适用的情形与不适用的情形。

没有人能够一面假装精通某门知识的实践，一面又蔑视理论，而不暴露出他在这门学科上是个无知之人。
]

引自 James Rachels: Theory and Practice \
Encyclopedia of Ethics, 2nd edition, vol. 3, pp. 1706-1708. \
#link("http://www.jamesrachels.org/theory.pdf")

== 纯函数式、无变更、高效的双向链表

为一个破坏性地操作数据结构的命令式算法写出纯函数式而高效的实现，总是一个有趣的挑战。函数式实现的显著好处是便于等式推理，并且具有模块性。我们可以理解算法而不必把隐含的全局状态记在心里。无变更的函数式实现也有实际的好处：很容易添加检查点、撤销和重做。没有变更，代码就是多线程安全的，这也有助于移植到分布式或非共享内存的并行体系结构上。另一方面，命令式实现有最优性的优势：变更复杂数据结构中的一个成分是常数时间操作，至少在常规的体系结构上如此。命令式代码使共享变得显式，因而允许高效地实现带环的数据结构。

我们给出一个简单的例子，在纯函数式程序中获得命令式数据结构的所有好处——包括共享和更新的效率。我们的数据结构是一个双向链接、可能带环的表，支持以下标准操作：添加、删除和更新元素；双向遍历表；在表上迭代并检测环。这段代码：

- 统一地处理带环的表和有终点的表；
- 更新时不重建整个表；
- 更新当前节点中的值所需的时间以一个小常数为界；
- 不使用也不提及任何单子；
- 不使用任何 `IORef`、`STRef`、`TVars` 或任何其他破坏性更新；
- 允许对更新作日志记录、撤销和重做，以及设置检查点；
- 很容易推广到二维网格。

算法本质上是命令式的——因此支持同一性检查和原地“更新”——但以纯函数式的方式实现。尽管代码依赖许多#emph[局部的]、类型安全的“堆”，但绝对没有全局堆，也没有全局状态。

Haskell 被称为最好的命令式语言，不是没有道理的。命令式算法可以原样实现——而且是真正函数式的，无需借助单子子语言，而是充分利用子句式定义、模式守卫和惰性。

=== 版本

当前版本为 1.2，2009 年 1 月 7 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/FDList.hs")[`FDList.hs`]（8K） \
完整的、带注释的 Haskell98 代码和许多测试

Haskell-Cafe 上的讨论“Updating doubly linked lists”。2009 年 1 月。

== 出奇简单的快速类型对齐队列

我们给出一种纯函数式的队列数据结构，具有如下操作：

- 在左边或右边添加元素：`cons` 和 `snoc`；
- 拼接；
- 判空；
- 从左端取出：得到头部和尾部。

最后一个操作，即左端解构，花费摊还常数时间。其他操作——包括拼接——都以真正的常数时间运行，而且时间很短。

这个实现以其极度的简单——因而时间和空间上的高效——而引人注目：它就是普通的树，左端解构操作使它越来越向左倾斜。

这个队列也能容纳不同类型的元素。然而，与“自由地”异质的数据结构不同，我们的队列是#emph[类型对齐的]：每个元素的类型都具有 `r ai bi` 的形式，其中 `r` 是一个二元类型构造子，并且 `ai = b{i-1}`、`bi = a{i+1}`。类型对齐最好用例子来解释：假设 `r` 是箭头类型构造子。那么一个有 `n` 个元素的类型对齐队列按如下顺序包含如下类型的函数：

```haskell
        a0 -> a1, a1 -> a2, ... a{n-2} -> a{n-1}, a{n-1} -> an
```

因此，类型对齐队列表示上面 `n` 个函数的复合。与普通的函数复合不同，这个队列让我们能访问各个成员，即“反复合”。

需要拆分或剥离函数复合的情况，尤其出现在复合表示抽象机的栈或 continuation 的时候。复合的每个成员代表一个栈帧。于是，在代数效应的 free(er) 单子实现中，类型对齐队列就成为表示有效应操作的 continuation 的理想数据结构。

=== 版本

当前版本为 2015 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/FTCQueue.hs")[`FTCQueue.hs`]（2K） \
完整的 Haskell 实现

#link("https://okmij.org/ftp/Haskell/extensible/FTCQueue1.hs")[`FTCQueue1.hs`]（2K） \
特化到类型为 `a -> m b` 的函数（单子计算的“栈帧”的类型）并作了进一步优化的快速类型对齐队列。它是可扩展效应实现的基础。

#link("https://okmij.org/ftp/Haskell/Reflection.html")[Reflection without Remorse]（已收入本文集的《把概念上的序列变成实在而高效的数据结构》） \
这篇论文也描述了类型对齐队列，它基于 Okasaki 的纯函数式队列。然而那些队列相当重量级。尽管算法复杂度与我们的队列相同，但基于 Okasaki 的类型对齐队列常数因子更大，这使得可扩展效应的第一个 freer 单子实现明显更慢。

== 稀疏网格：多维插值、逼近与积分

稀疏网格是一种多维插值、逼近与积分技术，它提供了一种应对维数灾难的方式，因此能比标准的网格逼近扩展到更多的维数。稀疏网格构造为一维#emph[多尺度]基的张量积（笛卡儿积）。如果我们取 `d` 个有 `N` 个点的普通网格的笛卡儿积，最终会得到 `O(N^d)` 个点（自由度）。稀疏网格构造只给出 `O(N * (log N)^(d−1))` 个自由度，而不牺牲逼近的精度。

稀疏网格最早由苏联数学家 Smolyak 于 1963 年作为一种数值积分技术提出，并于 1990 年代在德国被重新发现，用于求解偏微分方程。现在它被用于积分方程、随机微分方程、插值和逼近，以及许多其他应用。

所附的代码构建帽函数层次基，并对在边界上为零的函数执行稀疏网格插值。代码包含几个测试。它们清楚地表明，插值函数是即时计算的——作为一个按需产生的、逐次更精确的逼近序列，在达到所需精度时截断。

感谢 Viktor Winschel 引我认识稀疏网格，也感谢与他的有益交谈。

=== 版本

当前版本为 2009 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/SparseGrid.hs")[`SparseGrid.hs`]（13K） \
完整的、基本上是 Haskell98 的代码

Hans-Joachim Bungartz and Michael Griebel: Sparse grids \
Acta Numerica (2004), pp. 1–123. DOI: 10.1017/S0962492904000182

Jochen Garcke: Sparse Grid Tutorial. August 2006

== 全的流处理器及其在所有无穷流上的应用

在关于看似不可能的函数式程序的文章中，Martín Escardó 写到了可判定地检查一个全的可计算谓词在 Cantor 数上是否被满足。Cantor 数表示无穷的位串，即 `[0,1]` 中的所有实数。Martín Escardó 的技术能在#emph[有限时间]内判定一个给定的全的可计算谓词是否在#emph[所有]可能的无穷位串上都被满足。而且，对于所谓的稀疏谓词，Martín Escardó 的技术非常快。

我们用流和深度受限的深度优先搜索重新表述这个问题，从而揭开了这件事的神秘面纱：在全体 Cantor 数（它们是不可数的）构成的集合上，判定一个全的可计算谓词是否可满足。

作为额外的贡献，我们展示了如何以一种“自然的”单子风格编写 Cantor 数上的函数，使这些函数能对自身做部分求值。在一个合适的#emph[纯]单子中实例化这些函数，就能得到透明的记忆化，而无需对函数本身作任何改动。所涉及的单子是纯的，不涉及引用单元。

在数上的“稠密”函数（即需要检查其参数的大部分位，直到某个界限的函数）上，我们的技术比 Martín Escardó 最精巧的技术快大约 9 倍。

=== 版本

当前版本为 2007 年 10 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/StreamPEval.lhs")[`StreamPEval.lhs`]（14K） \
全的流处理器以及在无穷多个无穷流上的量化。完整的文章。

#link("https://okmij.org/ftp/Haskell/StreamPEval.hs")[`StreamPEval.hs`]（12K） \
带详尽注释的 Haskell98 代码

Martín Escardó: Seemingly impossible functional programs. \
#link("http://math.andrej.com/2007/09/28/seemingly-impossible-functional-programs/")

== 生成有趣的 lambda 项

借助许多语言系统中都有的最简单的非确定性选择和失败操作，生成 lambda 项是直截了当的。再细心一点，就可以确保任何 lambda 项迟早都会出现在生成的流中。要让有趣的项早些出现，而不是要等很久很久，则需要格外细心。本文给出几点提示，说明如何相对快速地生成有趣的项，比如 S 组合子和 Y 组合子、发散的 omega 项、一个 Church 数及其后继函数。

我们只关注闭项，因为前面提到的所有有趣的项都是闭的。de Bruijn 索引让我们避免浪费时间构建 alpha 等价的项。（为了清楚起见，项会用常规的具名变量记法美化打印出来。）因此，我们要生成的是由如下文法（数据类型声明）描述的项，外加一个附带条件：项必须是闭的。

```haskell
        data Exp = V Int | A Exp Exp | L Exp
```

生成器只是直截了当地应用了 `MonadPlus` 接口中最简单的非确定性操作。

```haskell
        a_term_naive :: MonadPlus m => m Exp
        a_term_naive = L `liftM` go 0
         where
         -- go n：生成一个自由变量为 0..n 的 lambda 项
         go n = choose_var n `mplus` choose_lam n `mplus` choose_app n
         choose_var 0 = return (V 0)
         choose_var n = return (V n) `mplus` choose_var (n-1)
         choose_app n = liftM2 A (go n) (go n)
         choose_lam n = L `liftM` go (n+1)
```

没有常量时，闭的 lambda 项必须以一个 lambda 绑定子开头。其余部分可以是一个变量、两个非确定地选出的项的应用，或者一个带随机体的抽象。

同样直截了当的 `MonadPlus` 实现，即 List 单子，在前 10 000 个项中生成不出任何有趣的东西。不难看出原因。下面是生成的前 8 个项：

```
        Lx.x,  Lx.Ly.x,  Lx.Ly.y,  Lx.Ly.Lz.x,  Lx.Ly.Lz.y,  Lx.Ly.Lz.z,  Lx.Ly.Lz.Lu.x,  Lx.Ly.Lz.Lu.y
```

List 单子实现的是一种不完备的搜索策略：不能保证任何给定的项终究会出现。用 List 单子确实一个应用也出不来。我们需要一个更好的非确定性实现，带有完备的搜索策略：例如迭代加深或 FBackTrack。用迭代加深（在我们的实现中，它产生与广度优先搜索相同的序列，但不会占用 GB 级的内存），生成的前 10 个项

```
        Lx.x,  Lx.Ly.x,  Lx.Ly.y,  Lx.x x,  Lx.Ly.Lz.x,  Lx.Ly.Lz.y,  Lx.Ly.Lz.z, Lx.x (Ly.x), Lx.x (Ly.y), Lx.x (x x)
```

看起来很有希望。在生成的前 10 000 个项中，自应用 `Lx.x x`，即 `delta`，排第 4；第三个 Church 数排第 716，`omega` 排第 3344。可惜，没有后继函数，也没有 S 组合子，更不用说 Y 组合子了。用 FBackTrack 实现，前几个项看起来可能更有希望

```
        Lx.x,  Lx.x x,  Lx.Ly.x,  Lx.x x x,  Lx.Ly.x x,  Lx.x (x x),  Lx.Ly.Lz.x,  Lx.(Ly.x) x,  Lx.x (Ly.x)
```

项 `delta` 排第二，第三个 Church 数排第 695。可惜，在前 99 977 个项中再没有别的有趣的东西出现。生成有趣的项根本不像看起来那么直截了当。即使是精巧的 MonadPlus 实现也帮不上忙。

关键是要认识到，对 lambda 项的直截了当的搜索是有偏向的，而且这种偏向并不有利于有趣的项。一般来说，产生一个项所需的非确定性选择越少，这个项就出现得越早。直截了当的生成器显然偏爱选择子（形如 `Lx.Ly...Lu.x` 的项）和像 `Lx. (x x) (x x)` 这样的简单应用。我们应当给生成抽象踩刹车：每个新的 `L` 都会增加一个新变量，从而急剧增加可能的项的数目。我们应当鼓励生成器多玩玩它已有的变量。为了防止出现一个变量对自身的一串应用，我们应当大体上按项的大小顺序来产生项。目标同样是更均匀地探索搜索空间。人们很想只生成正规形。可惜，Y 组合子和 `omega` 没有正规形。因此，我们确实生成可约式，但只生成有趣的那种（其参数是一个抽象），而且只是偶尔生成。下面的代码融入了这些想法：

```haskell
        a_term :: MonadPlus m => m Exp
        a_term = L `liftM` go 0
         where
         -- go n：生成一个自由变量为 0..n 的 lambda 项
         go n = do
           size <- iota 1
           gen n True size
         -- gen n l s：生成一个自由变量为 0..n、大小恰为 s 的 lambda 项。
         -- 第二个参数说明是否生成抽象
         gen _ _ s | s <= 0 = mzero
         gen n _     1 = choose_var n
         gen n True  2 = choose_lam n 2
         gen n False 2 = mzero
         gen n True  s = choose_app n s `mplus` choose_lam n s
         gen n False s = choose_app n s

         choose_var n = msum . map (return . V) $ [0..n]
         choose_lam n s = penalty (40*n) $ L `liftM` gen (n+1) True (s-1)
         choose_app n s = do
           let s' = s - 1                       -- 计入构造子 'A'
           let gen_redex = do
                           lefts <- range 4 (s' - 3)
                           liftM2 A (choose_lam n lefts) (choose_lam n (s' - lefts))
           let gen_noredex = do
                             lefts <- range 1 (s' - 1)
                             liftM2 A (gen n False lefts) (gen n True (s'-lefts))
           gen_noredex `mplus` penalty 4 gen_redex
```

辅助函数 `iota i` 产生一个大于或等于 `i` 的整数；`range i j` 在 `i` 和 `j`（含两端）之间选择一个整数。操作 `yield`

```haskell
        -- 降低 m 的优先级，使 m 的选择被尝试得少一些
        yield :: MonadPlus m => m a -> m a
        yield m = mzero `mplus` m
```

以及它的 n 次迭代 `penalty n`，在尝试参数计算 `m` 之前产生一串失败。当一个完备的搜索策略看到许多失败时，它往往会转向，把更多注意力放在搜索空间的其他部分上。

下面是精巧的生成器产生的前 10 个项：

```
        Lx.x,  Lx.Ly.y,  Lx.Ly.x,  Lx.x x,  Lx.x (Ly.y),  Lx.Ly.y y,  Lx.Ly.x y,  Lx.x (x x),  Lx.Ly.y x,  Lx.x (Ly.x)
```

项 `delta` 排第四，`omega` 排第 54，Y 组合子排第 303，第三个 Church 数排第 393，S 组合子排第 1763，后继函数排第 4865。

结论虽然事后看来显而易见，但仍发人深省：有趣的 lambda 项真的很难偶然碰到。在可能的 lambda 项的空间中，它们极其稀少，而且分布不均。一只猴子即使在精巧的 lambda 打字机上乱敲，也许能打出 Y 组合子，但在它有生之年不大可能打出哪怕是加法组合子。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/EnumFix.hs")[`EnumFix.hs`]（12K） \
简单生成器和精巧生成器的完整代码，它是搜索不动点组合子的过程的一部分

#link("https://okmij.org/ftp/Haskell/FBackTrack.hs")[`FBackTrack.hs`]（3K） \
简单的公平且终止的回溯单子

#link("https://okmij.org/ftp/continuations/Searches.hs")[`Searches.hs`]（14K） \
迭代加深搜索

== 任意底数下大数的高效整数对数

数 `n` 以 `b` 为底的整数对数是满足 `b^l <= n < b^(l+1)` 的整数 `l`。比以 `b` 为底的整数对数大一的数是 `n` 的大小，即它在 `b` 进制表示中的位数。我们给出一段 Haskell98 代码，它与 GHC 内部的 `GHC.Integer.Logarithms.integerLogBase#` 函数同样高效，却不使用未装箱的数据，不作优化，甚至不经过编译。

朴素地说，整数对数通过反复用 `b` 除 `n` 直到结果达到 1 来计算。这个过程需要 `l` 次除法，其中 `l` 是对数。我们给出两个高效的算法：第一个只用乘法，不超过 `2*log_2 l` 次，并为 `b` 的各次幂使用 `(log_2 l) * sizeof(n)` 的额外内存。第二个算法用 `log_2 l` 次乘法和不超过 `log_2 l` 次整数除法（以及同样多的额外内存）来计算 `l`。

下面是只用乘法的过程，它返回 `l+1`，其中 `l` 是 `n` 以 `b` 为底的整数对数。它是两个函数的复合，两者一起计算 `l` 的各位：`major_bit` 确定上界，`other_bits` 改进它。

```haskell
        data BaseP = BaseP  !Integer -- b^k
                            !Int     -- k

        mul_bp :: BaseP -> BaseP -> BaseP
        mul_bp (BaseP bk1 k1) (BaseP bk2 k2) = BaseP (bk1*bk2) (k1+k2)

        basewidth :: Integer -> Integer -> Int
        basewidth b _ | b < 1 = error "basewidth: base must be greater than 1"
        basewidth b n | n < b = 1
        basewidth b n | n == b = 2
        basewidth b n = major_bit [BaseP b 1]
         where
         major_bit :: [BaseP] -> Int
         major_bit bases@(bp:bps) =
           let bpnext@(BaseP bk2 k2) = bp `mul_bp` bp in
           case compare bk2 n of
             EQ -> k2 + 1                         -- n == b^(2k)
             GT -> other_bits bp bps              -- b^(2k) > n
             LT -> major_bit (bpnext : bases)     -- b^(2k) < n
         other_bits (BaseP _ i) [] = i+1          -- b^i < n < b^(i+1)
         other_bits bp (bphalf:bps) =
           let bpup@(BaseP bik ik) = bp `mul_bp` bphalf in
           case compare bik n of
             EQ -> ik + 1                         -- n == b^(i+k)
             GT -> other_bits bp bps              -- b^i < n < b^(i+k)
             LT -> other_bits bpup bps            -- b^(i+k) < n < b^(i+2k)
```

正确性和复杂度分析由两个辅助函数的不变式得出。在任何调用 `major_bit bases` 中，表 `bases` 都是 `[BaseP b^k k | j <- [d,d-1..0], k=2^j]`，其中 `d` 满足 `n > b^(2^d)`。在第一次调用中，`d` 为 0，并逐步增大，直到找到满足 `b^(2^(d-1)) < n <= b^(2^d)` 的 `d>0`。在任何调用 `other_bits (BaseP bi i) bases` 中，表 `bases` 都是 `[BaseP b^k k | j <- [d,d-1..0], k=2^j]`，其中 `k=2^d`，且 `b^i < n < b^(i+2k)`。每次调用 `other_bits` 都把 `k` 减半，直到它变为一。另一个算法（结果表明它更高效）修改了 `other_bits`，用候选下界 `b^i` 去除 `n`。那个整数对数函数算出第 48 个梅森素数 `2^57885161-1` 的十进制表示有 17425170 位——用时 `1.2` 秒。

=== 版本

当前版本为 2013 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/BaseWidth.hs")[`BaseWidth.hs`]（9K） \
完整的带注释的 Haskell98 源代码和测试

== 快速计算伯努利数

这段 Haskell98 代码能快速计算伯努利数。代码避免了显式递归、显式阶乘以及（大部分的）有理数计算，演示了逐流处理和 CAF 记忆化。例如，下面的片段定义了一张二维表，存放对#emph[所有] `r>=2` 和 `n>1` 预先算好的幂 `r^n`。多亏了惰性求值，表的大小会自动按需确定，无须为了分配表而去猜测它的最大尺寸。

```haskell
        powers = [2..] : map (zipWith (*) (head powers)) powers
```

算法的其余部分也展示了类似的逐流处理，以及用表自身来计算表。

=== 版本

当前版本为 1.1，2003 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Bernoulli.hs")[`Bernoulli.hs`]（3K） \
带注释的 Haskell98 源代码和测试

Damien R. Sullivan、Bill Wood、Andrew J Bromage、Mark P Jones 以及许多其他人于 2003 年 3 月 6–8 日发表在 Haskell-Cafe 邮件列表上的消息 speedup help

== 迭代 zip 的谜题

Haskell-Cafe 上有一个讨论家庭作业式谜题的讨论串，Joe English 最初在其中提出了一道挑战；下面是这道挑战的改进版代码。挑战是：不先把代码加载到 Haskell 解释器里，弄清楚它做什么。

```haskell
        s f g x = f x (g x)

        puzzle = (!!) $ iterate (s (lzw (+)) (0:)) [1] where
            lzw op [] ys = ys
            lzw op (x:xs) (y:ys) = op x y : lzw op xs ys
```

顺便说一句，一个小改动会给出一个不同的数列：

```haskell
        puzzle1 = (!!) $ iterate (s ((lzw (+)).(0:)) (1:)) [] where
            lzw op [] ys = ys
            lzw op (x:xs) (y:ys) = op x y : lzw op xs ys
```

最后，我们怎么能少得了下面这个：

```haskell
        puzzle2 = (!!) $ iterate (s ((lzw (+)).(1:).(0:)) (0:)) [1,1] where
            lzw op xs [] = []
            lzw op (x:xs) (y:ys) = op x y : lzw op xs ys
```

提示：

```haskell
        *Main> puzzle 5
        [1,5,10,10,5,1]
        *Main> puzzle1 5
        [1,2,4,8,16]
        *Main> puzzle2 5
        [1,1,2,3,5,8,13]
```

=== 版本

当前版本为 2003 年 8 月。

=== 参考文献

2003 年 8 月 25 日星期一 18:50:42 -0700 (PDT) 发表在 Haskell-Cafe 邮件列表上的消息 Homework

Thomas Bevan 于 2003 年 8 月 22 日在 Haskell-Cafe 上发起的讨论。
