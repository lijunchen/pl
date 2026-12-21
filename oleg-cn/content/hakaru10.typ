#import "../common.typ": *

= 嵌入式概率领域专用语言 Hakaru10：离散分布与连续分布、MCMC（MH）采样 <oleg-hakaru10>

#note[原文：#link("https://okmij.org/ftp/kakuritu/Hakaru10/")[Embedded probabilistic domain-specific language Hakaru10 (discrete and continuous distributions, MCMC (MH) sampling)]，作者最后更新于 2018 年 7 月 14 日。]

- 概率程序设计语言及其增量求值
- Hakaru10 的实现
- 入门例子与回归测试
- 例子：彩球
- 例子：鸟类迁徙问题

== 概率程序设计语言及其增量求值

〔论文摘要〕

这篇系统描述论文介绍概率程序设计语言 Hakaru10，它用来表达（一般的）图模型，并在这些模型上做推断。这门语言支持离散分布和连续分布、混合分布以及条件化。Hakaru10 是嵌入 Haskell 的 DSL，支持马尔可夫链蒙特卡洛（MCMC）推断。

设计 Hakaru10 是为了解决概率程序设计的两大难题：性能与正确性。它实现了增量式的 Metropolis–Hastings 方法，避免了一切多余的计算。有了条件分支，要高效地维护依赖关系、正确地计算接受比，就都不是小问题了。Hakaru10 解决了这两个问题。这个实现的独特之处在于，设计时就明确要求它满足概率程序常用的等式律。Hakaru10 是有类型的。具体说来，它的类型系统静态地排除了无意义的条件化，强制要求用作条件的值的确来自模型之外。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/Hakaru10/design.pdf")[`design.pdf`]（315K） \
论文发表于 Springer 的 LNCS 10017，即第 14 届亚洲程序设计语言与系统研讨会（APLAS 2016）论文集。2016 年 11 月 21 至 23 日，越南河内。 \
#link("http://dx.doi.org/10.1007/978-3-319-47958-3_19")[DOI: 10.1007/978-3-319-47958-3\_19]

== Hakaru10 的实现

语言 Hakaru10 在 Haskell 中采用浅嵌入，因而就是一个普通的 Haskell 库。代码如下。

=== 版本

当前版本为 2016 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Metropolis.hs")[`Metropolis.hs`]（52K） \
Metropolis–Hastings（MH）算法，Hakaru10 的主体

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Syntax.hs")[`Syntax.hs`]（12K） \
语法糖，让库用起来更方便

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Distribution.hs")[`Distribution.hs`]（16K） \
原始分布

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Util.hs")[`Util.hs`]（2K） \
实用工具：计算直方图、矩、KL 散度等

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Memory.hs")[`Memory.hs`]（4K） \
一等存储

== 入门例子与回归测试

贝叶斯网络中相当于“阶乘例子”的，是草坪（草地）模型。它有三个随机变量，分别表示下雨、洒水器开着和草是湿的这三个事件。据估计，前两个事件的（先验）概率分别为 30% 和 50%。下雨几乎肯定会把草打湿（概率为 90%）。洒水器也会把草打湿，概率为 80%。草湿还可能另有缘故。建模的人把这种未曾考虑到的事件发生的可能性定为 10%。早晨看见草是湿的，我们想知道夜里下过雨的可能性有多大。这个模型用 Hakaru10 编码如下：

```haskell
grass = do
 rain        <- dist bern 0.3
 sprinkler   <- dist bern 0.5
 --  dist (nor 0.9 0.8 0.1) rain sprinkler
 grass_is_wet <- dist (True `condition` nor 0.9 0.8 0.1) rain sprinkler
 return rain

-- 带噪声的“或”函数
nor :: Double -> Double -> Double -> Bool -> Bool -> Distribution Bool
nor strengthX strengthY noise x y =
  bern $ 1 - nnot (1-strengthX) x * nnot (1-strengthY) y * (1-noise)

-- 带噪声的“非”函数
nnot :: Num a => a -> Bool -> a
nnot p True  = p
nnot p False = 1
```

模型就是一个普通的 Haskell 函数 `grass`，推断出的类型是 `Model Bool`。函数 `nor` 是一个自定义的带参数的分布，即带噪声的“或”函数。从这个模型采样（20000 次）——求值 `mcmC 20000 grass`——数一数 `True` 有多少个，就可以估计出在观察到草湿的条件下 `rain` 的后验概率。关于这个例子的进一步解释，见论文的引言部分。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Examples1.hs")[`Examples1.hs`]（8K） \
论文里的全部例子，外加许多别的例子

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Bench.hs")[`Bench.hs`]（2K） \
基准测试代码

== 例子：彩球

当对象的数目不定，“真实”身份又无从观察时，这是一个很漂亮的模型例子。这个例子是种群大小估计的简化版。它在 HANSEI 中的实现说明了为什么要把随机函数记忆化。最早介绍这个例子的是 Milch 等人写的关于 BLOG 的一章，见其中的例 1.1：

#quote(block: true)[
  一只瓮里装有数目不详的球——不妨说，这个数目是按 Poisson 分布或均匀分布选定的。每只球是蓝色和绿色的可能性相同。我们从瓮里抽若干次球，每次看一看球的颜色，就把球放回去。两个颜色相同的球我们分辨不出。何况，观察到的颜色还有 0.2 的概率是错的。瓮里有多少只球？有没有哪只球被抽到过两次？
]

=== 参考文献

Brian Milch, Bhaskara Marthi, Stuart Russell, David Sontag, Daniel L. Ong, Andrey Kolobov. BLOG: Probabilistic Models with Unknown Objects. \
In: Lise Getoor and Ben Taskar, eds. Introduction to Statistical Relational Learning. MIT Press, 2007 -- pp. 373--398 \
#link("http://people.csail.mit.edu/milch/papers/blog-chapter.pdf")

#link("https://okmij.org/ftp/kakuritu/Hakaru10/ColoredBalls.hs")[`ColoredBalls.hs`]（7K） \
模型的实现和几个推断的例子。譬如，已知我们抽了十次球，看起来都是蓝色的，求瓮里球的数目的后验分布。我们的结果似乎与 BLOG 的结果吻合得非常好。

== 例子：鸟类迁徙问题

鸟类迁徙问题是 DARPA 的 PPAML（用概率程序设计推进机器学习）计划提出的挑战题之一。目标是从三十年间对鸟类迁徙的观测数据中估计模型参数。这个迁徙模型是一个带四个参数的对数线性模型，给出在指定条件下一只鸟从格子 `i` 飞到格子 `j` 的概率。

鸟类迁徙问题也是 Sasaki Shoichiro 2018 年的学士论文题目。他的任务是学会 Haskell 和 Hakaru10，试着实现模型、估计参数，再对自己所做的工作作一番反思。他的论文的第一个结论是，鸟类迁徙模型用 Hakaru10 表达得出来——而且写出来的样子和模型的规格说明颇为相像：

```haskell
model :: Features -> ObsData -> Model [Double]
model features obs = do
  b1  <- abs <$> dist normal 0 10 -- b1 到 b4 四个参数的先验分布
  b2  <- abs <$> dist normal 0 10 -- 见问题描述第 9 页
  b3  <- abs <$> dist normal 0 10
  b4  <- abs <$> dist normal 0 10
  let bs = collect [b1,b2,b3,b4]
  forM_ [1..nYears] $ \year -> do -- 逐年
    foldM_ (\n day -> do -- 每天（1 到 nDays-1）鸟在格子 n 中
      let trans n bs =
            [ (j,theta year day n j features bs) | j<-neighbors n]
      -- n' 是鸟在 day+1 那天所在的格子
      let day' = day + 1
      n' <- dist categorical $ liftA2 trans n bs
      forM_ [1..nCells] $ \i ->
        dist (fromIntegral (obs ! (year,day',i)) `condition` poisson)
           ((\nv -> if i==nv then 1 else 0) <$> n')
      return n'
      ) (1 :: SExp Int) [1..nDays-1]
  return bs
```

其中，`theta` 算出参数向量与有关年份那一天的特征向量的点积，再对结果取指数。由于时间极为紧迫，这道挑战题的三个部分只实现了第一部分，即只有一只鸟的数据集那一部分。

第二个结论是，原来在一个月内学会 Haskell 和 Hakaru10 是办得到的，而且还有时间实现并运行模型，分析结果，与别的解法（BLOG）比较。要习惯 Hakaru10 的“applicative”性质，恰当地使用 `liftA` 和 applicative 组合子，确实花了些时间。第三个结论是，Hakaru10 的性能原来相当好：在他的 Mac 笔记本电脑上，不到 9 分钟他就能从 MCMC 链上取得 100 万个样本。即便取 1000 万个样本也很轻松，因而有了足够的材料考察和验证收敛性。相比之下，同一问题已经发表的 BLOG 解法，在同一台笔记本电脑上取 1000 个样本就要 49 分钟。

总之，我们得出结论：Hakaru10 至少拿来做学士论文是不错的。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/Hakaru10/BirdMigrationProblem.pdf")[`BirdMigrationProblem.pdf`]（715K） \
Tom Dietterich and Shahed Sorower: PPAML Challenge Problem: Bird Migration \
问题描述。第 6 版，2014 年 8 月 30 日。

#link("https://okmij.org/ftp/kakuritu/Hakaru10/Birds1.hs")[`Birds1.hs`]（7K） \
Hakaru10 鸟类迁徙模型和主要的推断模块
