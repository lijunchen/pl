#import "../common.typ": *

= 增量的多层输入处理与汇集枚举 <oleg-iteratee>

#note[原文：#link("https://okmij.org/ftp/Haskell/Iteratee/")[Incremental multi-level input processing and collection enumeration]，作者最后更新于 2016 年 12 月 30 日。]

Iteratee/Enumeratee 是一种处理数据的方式，处理的可以是文件字节、网络数据报或矩阵元素；处理是增量的、声明式的，对资源的控制也很严格。这种方法的灵感来自 `fold`、语法分析器／打印器组合子以及电路图。基于 iteratee 的 I/O 有好几个变体，有的是 Hackage 上的独立库，有的是 Web 服务器等较大应用的一部分。本文给出动机、理由和解释，并指出更早的版本、实验性的版本以及相关项目。

- Iteratee IO：安全、实用、声明式的输入处理
- iteratee 的设计
- 组合流的生产者
- 随机 IO 与二进制 IO：读取 TIFF
- iteratee 的并行组合：一个源，多个汇
- 流的并行组合：多个源，一个汇
- 把单子式区域与 iteratee 结合起来
- #link("https://okmij.org/ftp/Haskell/Reflection.html")[Reflection without Remorse]（已收入本文集的《把概念上的序列变成实在而高效的数据结构》），或者说，给 iteratee 提速
- 错误报告良好的语法分析组合子
- Iteratee fork：无需回溯的非确定性
- 常数空间的 XML 处理，兼做良构性检查
- 增量式 XML 语法分析器与 XML 语法分析框架
- #link("https://okmij.org/ftp/Streams.html")[#strong[流与增量处理]]（已收入本文集）
- 探求最好的汇集遍历接口
- 从 enumerator 到游标：把左 fold 里外翻转
- 为输入处理中的分层流辩护
- #link("https://okmij.org/ftp/Haskell/misc.html#takusen")[Takusen]（已收入本文集的《Haskell 程序设计杂篇》）：围绕左 fold enumerator 构建的 DBMS 访问库

== Iteratee IO：安全、实用、声明式的输入处理

Iteratee IO 是一种增量处理输入的风格，对资源有精确的控制。这种风格鼓励从一组可由用户扩充的原语出发，通过串接、分层、配对等组合方式构建输入处理器。需要的时候，程序员仍然可以精确地控制前瞻、缓冲区的分配、文件描述符以及其他资源。这种风格特别适合处理通信流、大量的数据，以及经过多层编码（如序列化、压缩、分块、分帧）的数据。它已被用来编写高性能的（HTTP）服务器和 Web 框架，也用在计算语言学和金融交易中。

我们阐述用 iteratee 编程，并把它与惰性 IO、与基于句柄的类 `stdio` IO 相对照。我们把 iteratee 与在线语法分析组合子联系起来。我们给出一个简单的实现，即把 iteratee 实现为自由单子，这样就能对 iteratee 作形式推理。作为例子，我们验证了若干等式定律，并用它们来优化 iteratee 程序。这个简单的实现有助于理解 iteratee 的现有实现，也有助于推导出新的实现。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/describe.pdf")[`describe.pdf`]（334K） \
在 FLOPS 2012 上发表的论文的完整版。较短的版本发表于 FLOPS 论文集，Springer 的 LNCS 7294，第 166–181 页。

#link("https://okmij.org/ftp/Haskell/Iteratee/IterDemo.hs")[`IterDemo.hs`]（14K） \
#link("https://okmij.org/ftp/Haskell/Iteratee/IterDemo1.hs")[`IterDemo1.hs`]（28K） \
通过一系列由小到大的例子演示 Iteratee IO。第二个演示即论文中所描述的那个，它把 Iteratee IO 与惰性 IO、句柄 IO 相对照。

#link("https://okmij.org/ftp/Haskell/Iteratee/IterDeriv.hs")[`IterDeriv.hs`]（11K） \
#link("https://okmij.org/ftp/Haskell/Iteratee/IterDerivM.hs")[`IterDerivM.hs`]（17K） \
推导一个简单的 Iteratee IO。两个推导都用到自由单子，并把 iteratee 看作终余代数。第二个文件推导的是带效应的 iteratee，还含有论文中所述 iteratee 等式定律的完整证明。这两个文件也演示了 iteratee 作为语法分析组合子的用法。

#link("https://okmij.org/ftp/Haskell/Iteratee/talk-FLOPS.pdf")[`talk-FLOPS.pdf`]（175K） \
2012 年 5 月 24 日在日本神户 FLOPS 2012 上所作报告的讲稿，附有注解。

#link("https://okmij.org/ftp/Haskell/Iteratee/IterDem.hs")[`IterDem.hs`]（16K） \
为了更好地讲解 iteratee，报告在 IterateeM 外面包了一层薄薄的外衣。这个文件是报告所用的全部代码。

#link("https://okmij.org/ftp/Haskell/Iteratee/IterateeIO-talk.pdf")[`IterateeIO-talk.pdf`]（159K） \
#link("https://okmij.org/ftp/Haskell/Iteratee/IterateeIO-talk-notes.pdf")[`IterateeIO-talk-notes.pdf`]（194K） \
关于 Iteratee IO 的旧报告 \
报告的第一版是在 2008 年 9 月 27 日于加拿大维多利亚举行的 DEFUN08（ACM SIGPLAN 2008 函数式程序设计开发者专场）上作的。 \
现在这一版（2009 年 12 月 17 日在乌得勒支大学信息与计算科学系软件技术中心的研究讨论会上所作）讲的是 2009 年 12 月版的 Iteratee IO。 \
讲稿已按 2010 年 11 月版的 IterateeM 更新过。 \
报告面向不怕 Haskell 的实践者，特别是写服务器的程序员。也就是说，这些程序员编写长时间运行的分布式应用，对从套接字读数据、延迟、缓冲、层层解码、正确处置资源和承受高负载等问题有切肤之痛。

#link("https://okmij.org/ftp/Haskell/Iteratee/README.dr")[`README.dr`]（4K） \
Iteratee IO 库以及报告所附代码的说明。

#link("https://okmij.org/ftp/Haskell/Iteratee/Lazy-vs-correct.txt")[`Lazy-vs-correct.txt`]（5K） \
惰性 IO 与正确的 IO：一则讨论 Iteratee IO 的可组合性与性能的消息，2008 年 9 月 18 日（周四）23:51:59 -0700 (PDT) 发在 Haskell-Cafe 邮件列表上。 \
我们表明，Iteratee IO 库虽然完全没有优化，性能却已经超过惰性 IO。最后一个基准测试统计全部 GHC 文档中的单词，它显示了惰性 IO 与 Iteratee IO 的差别：Iteratee IO 跑完了测试，惰性 IO 却耗尽了文件描述符。

#link("https://okmij.org/ftp/Haskell/index.html#lazyIO-not-True")[Lazy IO breaks equational reasoning]（已收入本文集的《Haskell 程序设计杂篇》）

== iteratee 的设计

主角是 Stream、Iteratee、Enumerator，还有它们的后代 Enumeratee。Stream 运载数据，Iteratee 消费数据，Enumerator 生产数据。Enumeratee 既是消费者又是生产者：它增量地解码外层流，产生解码后数据构成的嵌套流。Enumerator 组合起来得到更大的生产者，效果上就是把数据源连接起来。Iteratee 可以串行组合，也可以并行组合。Iteratee 还可以嵌套，从而增量地处理嵌套的流或者多个流。

```haskell
data Stream el = EOF (Maybe ErrMsg) | Chunk [el]
```

#emph[Stream] 是一个（持续着的）元素序列，元素打包成一个个块（Chunk）。`EOF` 变体表示不会再有数据到来：流已经耗尽，原因或者是文件结束，或者是出了某种错误。`Chunk [a]` 给出流中当前可得的部分。特别地，`Chunk []` 表示流中暂时没有可得的数据，但流仍在继续。流处理器收到这样的空块时，应当“挂起自己”——表明自己还想要更多数据。

```haskell
data Iteratee el m a = IE_done a
                     | IE_cont (Maybe ErrMsg)
                               (Stream el -> m (Iteratee el m a, Stream el))
```

#emph[Iteratee] 是通用的流处理器——它就是在流上被 fold 的那个东西。一个 iteratee 处于以下三种状态之一：

- 完成状态：iteratee 已经算出结果，不再需要更多数据；
- 需要更多数据的状态，此时它持有一个 continuation（“步进函数”），用来处理一块数据并产生新的状态；
- 发给流生产者的消息（比如要求倒回流），或者错误指示。

控制／错误消息也包含 continuation，用来处理流生产者可能给出的答复。因此，就像 Common Lisp 那样，iteratee 的所有错误都可能是#emph[可重启的]。

我们假定所有 iteratee 都是“好的”：给定有界的输入，它们只做有界的工作量，只占有界的资源。给定一个已终止的流，iteratee 应当转入完成状态，返回到目前为止算出的结果。

原来 iteratee 构成一个单子，也构成一个单子变换器。毕竟，Stream 是一个逐渐被消耗的状态；要读下一块数据，iteratee 得向流生产者发出一次“操作系统调用”。Iteratee 是 State 单子和 Cont 单子，因而也是 Error 单子。我们可以用熟悉的 `do` 记法编写 iteratee。上面给出的 iteratee 类型并不是唯一可能的选择；源代码的注释讨论了另外两种选择。

```haskell
type Enumerator el m a = Iteratee el m a -> m (Iteratee el m a)
```

#emph[Enumerator] 封装了一个数据源，即流的生产者——它就是把 iteratee fold 到流上的那个东西。Enumerator 接收一个 iteratee，在流数据产生的同时把 iteratee 应用于这些数据，直到数据源耗尽，或者 iteratee 表示已经够了。Enumerator 处置掉缓冲区以及其他消耗数据源的资源之后，返回 iteratee 的最终值。因此，enumerator 是 #emph[iteratee 变换器]。

Iteratee 和 enumerator 在基单子 `m` 之上运作，生产者和消费者借此执行带副作用的动作来获取和消化数据（比如读文件或写文件）。基单子常常是 `IO`，但这不是唯一的选择：`Iteratee el IO` 也是单子，它也可以充当基单子。在 `Enumerator el m a` 的类型中把 `m` 取为 iteratee 单子，就得到了 #emph[Enumeratee]：

```haskell
type Enumeratee elo eli m a =
  Iteratee eli m a -> Iteratee elo m (Iteratee eli m a)
```

Enumeratee 和别的 enumerator 一样，产生一个流，流的元素类型为 `eli`。由于 enumeratee 在单子 `Iteratee el IO` 中运作，它可以抓取一块块 `elo` 元素，把它们用作自己的流的来源。因此，enumeratee 是通用的#emph[流解码器]。流解码，或者说嵌套的语法分析，相当常见：缓冲、字符编码、压缩、加密、SSL 不过是其中几个例子。TIFF 库就依靠 enumeratee，把 TIFF 文件的字节流解码成 2 字节或 4 字节有符号整数的流，进而再解码成（比如）有理数的流（图像分辨率）。

关注点确实分离了：enumerator 知道怎样得到下一个元素；iteratee 知道拿下一个元素做什么。Iteratee 的特点在于封装了输入处理的各个层次，这些层次可以自由组合。

2010 年 11 月版的代码增加了编写简单 iteratee 和 enumerator 的指南。这个库用单子绑定等标准组合子来构建 iteratee 链；不再有 `$$` 和 `>>==`。

=== 版本

当前版本为 2010 年 11 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/Iteratee.hs")[`Iteratee.hs`]（25K） \
纯的 iteratee 和语法分析组合子。设计决策的理由。对以分块编码嵌在另一个流中的流作语法分析。

#link("https://okmij.org/ftp/Haskell/Iteratee/IterateeM.hs")[`IterateeM.hs`]（54K） \
单子式的、一般的 iteratee：主库。分块解码和 IO 多路复用的例子。

#link("https://okmij.org/ftp/Haskell/Iteratee/Wc.hs")[`Wc.hs`]（12K） \
对输入流作嵌套处理和并行处理的许多例子。

#link("https://okmij.org/ftp/Haskell/Iteratee/IterateeMCPS.hs")[`IterateeMCPS.hs`]（39K） \
2010 年 1 月版 `IterateeM.hs` 的 CPS 变体

前文“Iteratee IO：安全、实用、声明式的输入处理”一节

后文“iteratee 的并行组合：一个源，多个汇”一节

后文“流的并行组合：多个源，一个汇”一节 \
把 Iteratee 用作基单子，以不同的速度、相互依赖地处理多个流。

== 组合流的生产者

Iteratee IO 的一个显著特点是可组合性：把较简单的流操作组合成复杂的流操作。Iteratee（流的消费者）是单子，可以通过绑定原语 iteratee 来构建，通常用 `do` 记法。组合 enumerator（流的生产者）得到连接起来的流的生产者。流变换器，即 enumeratee，同时是消费者和生产者，因此常被认为很复杂。换一个更一般的视角看 Iteratee IO，图景就简单了：流的消费者是单子，流的生产者是幺半群。流组合子数量变少了，语义却更清楚了——下面组合（一列）流生产者的三种不同方式的例子说明了这一点。

Iteratee 类似于标准库 `System.IO` 中的 `getChar` 和 `getLine`，它们对隐含的、类似 `stdin` 的流作语法分析。和 `getChar` 一样，iteratee 透明地处理缓冲和错误。流的“句柄”总是隐含的，因而不会被提前关闭。Iteratee 比 `System.IO` 的读取函数更一般，因为 iteratee 的 `stdin` 不限于字符流。Iteratee 流元素的类型 `e` 是 Iteratee 类型的一部分。比较一下两个对应函数的签名，它们都取出流的当前元素：

```haskell
System.IO.getChar :: IO Char
IterateeM.head    :: Monad m => Iteratee e m e
```

Iteratee 也不限于 IO 单子：上面的 iteratee `head` 在任何单子中都能工作，因此是纯的。我们给 iteratee 起一个简短的别名，这个名字的由来很快就会清楚：

```haskell
type R e m = Iteratee e m
```

编写 iteratee 程序应该和编写 `System.IO` 程序一样熟悉，只是没有了对流元素类型和单子的限制。

`getChar` 消费的流由 Haskell 运行时系统产生，运行时系统属于 Haskell 环境而不属于 Haskell 程序。Iteratee IO 把生产者搬了进来，让程序自己产生流，并把生产者和消费者连接起来。流的生产者接收一个消费者（它把 `e` 的流分析成某个类型 `a` 的值），把流数据喂给它，然后返回得到的消费者。

```haskell
type Enumerator e m a = R e m a -> m (R e m a)
```

生产者封装流的生成；消费者封装流的分析。只要生产者生成的流类型对，消费者就应当能与之配合；相应地，只要流的类型匹配，生产者就应当以统一的方式与任何消费者配合。我们要求 enumerator 对语法分析结果的类型 `a` 是参数多态的，以此强制这条抽象边界。于是，一般的流生产者具有如下类型。

```haskell
newtype L e mi mo = L{unL :: forall a. R e mi a -> mo (R e mi a)}
```

Enumerator 是 `L e mi mo` 在 `mi` 与 `mo` 相同时的特例。

一般的流生产者 `L e mi mo` 是一个幺半群：

```haskell
instance (Monad mi, Monad mo) => Monoid (L e mi mo) where
   mempty = L return
   mappend (L e1) (L e2) = L $ \i -> e1 i >>= e2
```

于是可以直观地看出，组合（或者说 `mappend`）enumerator 的效果就是把它们的流连接起来。`L e mi mo` 的参数 `mi` 和 `mo` 是单子；而且 `mo` 应当与 `mi` 相同或者比 `mi`“大”：生产者应当执行消费者的全部效应，或许还要再多执行几个。下面的类型类建立起单子上的偏序，说明“大”是什么意思：

```haskell
class (Monad m1, Monad m2) => m1 :>=: m2 where
   promote :: m2 a -> m1 a
```

它至少有以下两个显而易见的实例。

```haskell
instance Monad m => m :>=: m where 
   promote = id
instance (Monad m, MonadTrans t, Monad (t m)) => t m :>=: m where 
   promote = lift
```

`L e mi mo` 有一个值得注意的特例：外层单子 `mo` 为 `R e' m`。类型 `L e m (R e' m)` 描述的生产者通过读另一个流（`e'` 的流）获取数据，把一个或多个 `e'` 变换成一个或多个 `e`。因此，类型 `L e m (R e' m)` 描述的是流变换器——enumeratee！于是 enumerator 和 enumeratee 在一般的流生产者中统一起来了。

生产者与消费者的连接就是普通的函数应用（拆掉 `L` 的包装之后）。为方便起见，我们引入一个右结合的中缀运算符

```haskell
L f ||| x = f x
```

由于 enumeratee 是外层流（`e'` 的流）的消费者，它可以与这个流的生产者相连。连起来的结果就充当内层流的生产者。我们得到一个组合子，用来把 enumeratee 与 enumerator 组合，或者把 enumeratee 彼此组合：

```haskell
compL :: (mo :>=: m) => L e m mo -> L e' m (R e m)  -> L e' m mo
compL (L e12) (L e23) = L (\ie' -> e12 (e23 ie') >>= promote . run)
```

我们用一个简单的贯穿始终的例子来演示各种组合：组合一列 `take` enumeratee。

```haskell
takes = [takeL 2, takeL 3, takeL 4]
```

（其中 `takeL` 是包在 `L` 里的 `IterateeM.take`。）诚然，这个例子有点刻意：通常我们要组合的是各种各样的 enumeratee，而不是单单一个 take。另一方面，用 `take n` 作例子更干净利落。

第一种方式：`takeL` 和任何流生产者一样是幺半群，可以 `mappend`：

```haskell
c1 :: Monad m => L e m (R e m)
c1 = foldl1 mappend takes
```

用 `foldr1` 也完全可以：`mappend` 满足结合律。`mappend` 生产者就是“连接”它们的源。因此 `c1 == take (2+3+4)`。为了演示这个等式，我们在样例输入流 `[1..15]` 上运行 `c1`，以 `stream2list` 为消费者，它读完整个流，把它作为列表返回。

```haskell
c1r = runIdentity $ run =<< (enum1chunkL [1..15] `compL` c1) ||| stream2list
-- [1,2,3,4,5,6,7,8,9]
```

我们把 `c1` 与 enumerator `enum1chunkL` 组合，得到前缀流的 enumerator，然后把它接到 iteratee `stream2list` 上。注释中的结果表明，`c1` 的行为确实就像 `take 9`。运行 `c1` 的代码也可以写成另一种等价的形式

```haskell
c1r' = runIdentity $ run =<< 
      enum1chunkL [1..15] ||| (runI =<< c1 ||| stream2list)
-- [1,2,3,4,5,6,7,8,9]
```

这回我们没有把 `c1` 与右边的生产者 `enum1chunkL` 组合，而是与左边的消费者 `stream2list` 组合。这就引出了组合 `takes` 的另一种方式。

组合 enumeratee 的第二种方式是把每个 enumeratee 分别应用于一个消费者，再把结果组合起来。如果 `e_j` 是生产者，`i` 是（内层流的）iteratee，那么 `(e_i ||| i)`#footnote[译注　原文此处写作 `e_i`，与前面的 `e_j` 指的是同一个生产者。]就是外层流的 iteratee。这样的一列 iteratee 有几种组合方法。可以顺序组合：

```haskell
c2s :: Monad m => R e m a -> R e m [a]
c2s = \i -> sequence $ map (\e -> runI =<< e ||| i) takes

c2sr = runIdentity $ run =<< enum1chunkL [1..15] ||| c2s stream2list
-- [[1,2],[3,4,5],[6,7,8,9]]
```

也可以并行组合：

```haskell
c2p :: Monad m => R e m a -> R e m [a]
c2p = \i -> parallel $ map (\e -> runI =<< e ||| i) takes
 where
 parallel [i] = liftM (: []) i
 parallel (i:t) = do
   (iv,tv) <- enumPair i (parallel t)
   return (iv:tv)

c2pr = runIdentity $ run =<< enum1chunkL [1..15] ||| c2p stream2list
-- [[1,2],[1,2,3],[1,2,3,4]]
```

最后，enumeratee 还可以“望远镜式”地组合：enumeratee 是流变换器，可以用 `compL` 排成一条流水线——很像 Unix shell 的管道——对流元素作一步又一步的变换。我们已经在项 `c1r` 中见过 `compL` 的作用：它把流 `e'` 的 enumerator 与一个从 `e'` 到 `e` 的 enumeratee 组合，得到流 `e` 的 enumerator。

```haskell
-- 与 c1 比较：compL 对 mappend
c4  = foldl1 compL takes
```

（同样，`foldr1` 也完全可以。）把 `take n_j` 一个接一个用管道连起来并不怎么有趣。很容易看出，结果等价于单独一个 `take (minimum [n_1,...n_j])`。确实，`c4` 的行为就像 `take (minimum [2,3,4]) == take 2`：

```haskell
c4r = runIdentity $ run =<< enum1chunkL [1..15] `compL` c4' ||| stream2list
-- [1,2]
```

我们给出了看待 Iteratee IO 的一个一般视角，它把 enumerator 和 enumeratee 统一为一般的流生产者。iteratee（流的消费者）是单子和单子变换器，而流的生产者是幺半群——这给了我们组合它们的许多方式。

=== 版本

当前版本为 2012 年 1 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/ComposeAdv.hs")[`ComposeAdv.hs`]（6K） \
带注释的代码，演示各种组合

#link("https://okmij.org/ftp/Haskell/Iteratee/Compose.hs")[`Compose.hs`]（5K） \
较早的代码，直接使用 Iteratee 库，没有任何修饰。最初以 Re: Composing a list of Enumeratees 为题，于 2011 年 10 月 7 日（周五）23:27:40 -0700 (PDT) 发在 Haskell-Cafe 邮件列表上。

== 随机 IO 与二进制 IO：读取 TIFF

Iteratee 以顺序处理为前提。而通用的输入方法还必须支持随机 IO：从任意位置处理一个可定位的输入流，在流中来回跳转。我们演示用 iteratee 做随机 IO，还演示读取非文本文件，把原始字节转换成多字节的量，如整数、有理数和 TIFF 字典。定位输入流的做法让人联想到定界 continuation。

我们用随机 IO 和二进制 IO 编写了一个通用的 TIFF 库。这个库强调增量处理，依靠 iteratee 和 enumerator 按需读取标签值。库中大量使用嵌套的流，悄无声息地把文件中原始字节的流转换成整数、有理数以及其他方便用户使用的数据项的流。不论像素矩阵如何分成条带、物理上如何排列，它都呈现为一个连续的流。

我们给出这个库的一个有代表性的应用：读取一个样例 TIFF 文件，打印 TIFF 字典中选定的值，核对选定像素的值，并计算像素值的直方图。像素核对过程一旦核对完所有指定的像素值，就停止读取像素矩阵。直方图累计确实要读完整个矩阵，但读法是增量的。两个像素矩阵处理过程都不会把整个矩阵装进内存。实际上，我们读入并保留的原始数据从不超过一个 IO 缓冲区。

库的 2.0 版演示了用可重启异常在流中定位（也就是控制位置）。

=== 版本

当前版本为 2010 年 11 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/RandomIO.hs")[`RandomIO.hs`]（10K） \
用 iteratee 做随机 IO 和二进制 IO \
代码实现了可定位流的 enumerator，以及以大端和小端格式读取多字节整数量的 iteratee。

#link("https://okmij.org/ftp/Haskell/Iteratee/Tiff.hs")[`Tiff.hs`]（19K） \
TIFF 库

#link("https://okmij.org/ftp/Haskell/Iteratee/TiffTest.hs")[`TiffTest.hs`]（8K） \
TIFF 库的一个样例应用

#link("https://okmij.org/ftp/Scheme/binary-io.html#tiff")[Binary IO and the TIFF library in Scheme]（已收入本文集的《二进制 I/O 及其应用》）

== iteratee 的并行组合：一个源，多个汇

Iteratee 有一个引人注目的应用：由多个消费者并行地、在#emph[常数内存]中增量处理同一个流。

从同一个流给多个并行的消费者喂数据，是相当常见的事。例子有 Unix 的 `tee`、`tcpdump` 以及类似的窃听命令；还有读入一个数的流，计算平均值和方差，这需要同时记录数的个数、它们的和以及平方和。我们贯穿始终的例子更为人熟知：Unix 的 `wc` 命令，它报告输入流或文件中的行数、单词数和字符数。

输入数据可能来自网络或管道，没法倒回去重读。我们要处理的输入量大，还要处理得快；把收到的数据存进内存或文件再处理，也不是办法。我们确实得增量地、并行地处理数据。

组合子 `enumPair` 把两个 iteratee 并行组合，把一对 iteratee 变成一个返回它们结果对的 iteratee：

```haskell
enumPair :: Monad m => Iteratee el m a -> Iteratee el m b ->
            Iteratee el m (a,b)
enumPair i1 i2 = enum2 i1 i2 >>= runI2
```

不要把 `enumPair` 与提升后的序对混为一谈：`enumPair i1 i2` 并行地组合 iteratee `i1` 和 `i2`，把同一块输入同时喂给两者。相反，`liftM2 (,) i1 i2` 顺序地组合两个 iteratee，只把流喂给 `i1`，`i2` 得到的是 `i1` 完成后剩下的部分。

组合子 `enumPair` 是用 `enum2` 表达的。`enum2` 是一个类似信号分配器的 enumeratee，有一个源和两个汇。

```haskell
enum2 :: Monad m => Iteratee el m a -> Iteratee el m b ->
         Iteratee el m (Iteratee el m a, Iteratee el m b)
```

这个 enumeratee 不作任何缓冲地分流：收到一块数据就把它传给两个 iteratee，然后再去要下一块。只要流中还有数据，并且至少有一个 iteratee 还想要数据，这个 enumeratee 就继续下去。

我们贯穿始终的例子类似 `wc`，报告给定文件中的单词数和字符数。用惰性 IO 可以把它写得很优雅：

```haskell
main_words_char_lazy = do
   name:_ <- getArgs
   file   <- readFile name
   print $ (length $ words file, length file)
```

下面是用 iteratee 写的同样的代码：

```haskell
main_words_char_iter = do
   name:_  <- getArgs
   counter <- run =<< enum_file name 
     ((runI =<< enum_words stream_count) `enumPair` stream_count)
   print counter
```

Iteratee `stream_count` 统计流中元素的个数；我们把它用于 `enum_file` 产生的字符流，也用于解码字符流得到的单词流。

一运行代码，惰性 IO 丑陋的一面就露出来了。随着输入文件的大小从 2.4MB 增加到 4.9MB、再到 24.8MB，惰性 IO 代码的峰值内存占用也随之增加：从 43MB 到 78MB，最后到 337MB。最大驻留内存也在增长：从 20MB 到 37MB，再到 163MB。这个程序一定是把整个文件读进了内存。这是不能接受的：数一个 25MB 文件的单词和字符，不应该需要三分之一 GB 的内存。

相比之下，基于 iteratee 的代码在常数内存中计数：峰值内存占用为 2MB，最大驻留内存为 108KB——#emph[不论]输入文件多大。

感谢 John Lato 引入并行组合并阐述了它的优点。

=== 版本

当前版本为 2010 年 11 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/Wc.hs")[`Wc.hs`]（12K） \
基准测试代码及结果。代码还测试了统计大量文件中的单词，表明基于 iteratee 的代码对文件描述符也很节俭，只需要一个。

== 流的并行组合：多个源，一个汇

Iteratee 是通用的流处理器，是在流上被 fold 的那个东西——在#emph[一个]流上。这样看来，Haskell 标准的基于句柄的 IO 似乎更一般，它让我们同时从多个流读取。我们不但可以把两个文件 zip 在一起，还可以以不同的进度读两个文件。不仅如此，从一个文件读多少，可以取决于从另一个文件读到了什么。所有这些能不能用 iteratee 做到，同时保持 iteratee 的长处：增量处理、精确的资源控制以及防止资源泄漏？原来可以。更令人意外的是，做起来轻而易举。我们既不必改动 Iteratee 库，也不必知道 iteratee 是怎么实现的。Iteratee 库中的单子式语法分析组合子就足够了。

回想一下，`Iteratee el m` 是单子，因而可以用作另一个 iteratee 的基单子。enumeratee 就是这样推导出来的。现在我们注意到，`Iteratee el` 还是一个单子变换器。我们可以把任何单子变换成 Iteratee 单子——包括 iteratee 单子本身。把 iteratee 单子变换器一层层叠起来，就能同时访问多个流。

举一个简单的例子来说明：返回两个流各自的第一个元素。两个流都不应被读到第一个元素之后。最朴素的代码就行：

```haskell
i1 :: Monad m => Iteratee el1 (Iteratee el2 m) (el1, el2)
i1 = do
     e1 <- head 
     e2 <- lift head
     return (e1,e2)
```

以下所有签名都可以推断出来，也确实是推断出来的；我们写出它们是为了清楚。签名确实清楚地表明，iteratee `i1` 从内层流取得类型为 `el1` 的元素，从基单子取得类型为 `el2` 的元素；基单子碰巧也是 iteratee，因而可以从（它自己的）流读取。

由于 `i1` 是 iteratee，我们可以把它传给一个 enumerator。流的嵌套在（推断出的）签名中显露出来：内层流包含 `Int`，外层流的元素类型为 `el2`。

```haskell
t11 :: (Monad m) => Iteratee el2 m (Iteratee Int (Iteratee el2 m) (Int, el2))
t11 = enum_pure_1chunk [1::Int,2,3,4] i1
```

运行内层枚举，使之完成。`t12` 的类型表明，结果是外层流的一个 iteratee。我们可以把它传给一个合适的 enumerator（见 `t13`）并运行之：

```haskell
t12 :: (Monad m) => Iteratee el2 m (Int, el2)
t12 = run =<< enum_pure_1chunk [1::Int,2,3,4] i1

t13 :: (Monad m) => m (Iteratee Char m (Int, Char))
t13 = enum_pure_1chunk "5678" $ run =<< enum_pure_1chunk [1::Int,2,3,4] i1

t14 :: (Monad m) => m (Int, Char)
t14 = run =<< (enum_pure_1chunk "5678" $
                 run =<< enum_pure_1chunk [1::Int,2,3,4] i1)
```

运行完整的例子 `runIdentity t14`，得到序对 `(1,'5')`，即两个流的头元素。换用别的 enumerator，可以验证两个流都没有被读到第一个元素之后。

我们甚至可以相互依赖地处理两个流，增量地、以不同的量读取。从一个流读多少，可以取决于从另一个流读到了什么。例如，我们读出文件 `test2.txt` 中的第 `n` 个单词，然后在文件 `test1.txt` 中找出含有这个单词的第一行，返回该行与单词组成的序对。

```haskell
zwl :: (MonadIO m) => Int -> Iteratee String (Iteratee Line m) (Line, String)
zwl n = do
        drop n     -- 从单词流中丢掉我们想要的
        w <- head  -- 第 n 个单词之前的单词
        liftIO $ putStrLn $ "Got the word: " ++ w
                   -- 从行流中丢掉
                   -- 不含单词 w 的行
        lift $ dropWhile (not . isInfixOf w)
                   -- 读出第一个含有 w 的行
        l <- lift $ head
        return (l,w)
```

我们先把双流 iteratee `zwl` 传给内层单词流的 enumerator，得到 `tzwlI`，再传给外层行流的 enumerator，得到 `tzwlO`。运行整个计算并打印结果：

```haskell
tzwlI :: (MonadIO m) => Int -> Iteratee Line m (Line, String)
tzwlI n = run =<< enum_file_gen "test2.txt" (runI =<< enum_words (zwl n))

tzwlO :: (MonadIO m) => Int -> m (Line, String)
tzwlO n = run =<< enum_file_gen "test1.txt" (runI =<< enum_lines (tzwlI n))

tzwlO5 = tzwlO 5 >>= print
```

读操作的跟踪记录表明，两个文件都是增量地、交错地读取的，并且只读到需要的地方为止。

把 iteratee 变换器一层层迭代，让人想起轻量级单子式区域：后者是通过迭代类似 `ST` 单子的变换器得到的。多流 iteratee 与区域有许多相似之处，包括分配和处置流资源时那种类似区域的纪律。

=== 版本

当前版本为 2010 年 11 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/IterateeN.hs")[`IterateeN.hs`]（7K） \
上面展示的以及其他的多流处理例子

#link("https://okmij.org/ftp/Haskell/Iteratee/Merge.hs")[`Merge.hs`]（8K） \
双头 enumeratee：把两个有序流归并成一个有序流 \
这个问题很好地说明了以不同进度读取两个流。从一个流读多少，只能根据从两个流读到的数据动态决定。我们设计的不仅是一个有两个输入流的 iteratee，而是一个 #emph[enumeratee]。因此我们真正把两个输入流归并成了一个流，内层 iteratee 可以像处理任何别的流一样处理它。我们还按块而不是逐个元素地处理两个输入流。如果一个流能一次给出好几份数据，我们就利用这一点来提高性能。

#link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds: A library of fold transformers (streams)]（已收入本文集的《流与增量处理》） \
并行处理多个流的问题，很像用列表 fold 表达列表 `zipWith` 的问题。（回想一下，iteratee 和 enumerator 源于左 fold。）如果取得列表元素的唯一方式是在列表上 fold，我们能表达 zip 函数吗？乍一看似乎不可能：毕竟 zip 需要同时处理两个列表，而列表 fold 至多只能给我们嵌套的处理。然而，正如所引的文章所解释的，我们只用 fold 来解构列表，也能写出 zip。

#link("https://okmij.org/ftp/Haskell/regions.html#light-weight")[Lightweight monadic regions]（已收入本文集的《基于区域的资源管理》）

== 把单子式区域与 iteratee 结合起来

区域是一种自动的资源管理技术，它静态地保证所有分配的资源都会被释放，并且已释放的资源不会被使用。区域还有助于效率：它帮助组织计算，使资源能尽早地、成批地释放。区域是异常安全的。因此，区域特别适合文件句柄、数据库连接或网络连接之类的稀缺资源。2008 年 Haskell Symposium 的论文描述了一个轻量级单子式区域库；代码可以在 Hackage 上获得。

Iteratee IO 的目标之一也是封装文件句柄、网络连接之类的资源，保证安全地使用、及时地处置它们。人们也许会问，iteratee 与区域有多少共同之处，这些共同之处能不能提取出来。

把区域与 iteratee 结合起来，似乎有好几种方法。我们描述最直接的一种尝试：把一个单子式区域库（基本保持原样）与一个 Iteratee IO 库（也基本保持原样）结合起来。我们用单子式区域管理文件句柄或文件描述符，保证文件句柄总会被关闭，即使发生 `IOError` 和其他异步异常也是如此。`enumFile` 之类的 enumerator 原本就为它的句柄提供了类似的保证。（由于 enumerator 把句柄留给自己，iteratee 不会误用它们。）有了单子式区域库，enumerator 的代码变得更简单：我们不必再操心异常。单子式区域库的主要好处是管理由 iteratee 打开的文件。iteratee 会被传来传去，它们的资源因此更难追踪。

我们要强调，单子式区域#emph[并不]给文件的打开和关闭强加基于栈的（LIFO）次序。最初的内存区域，正是为了绕开栈分配这种 LIFO 策略而发明的：内存分配的模式很复杂，栈分配不够用——一个函数可能分配比它自己活得更久的内存。区域让程序员可以创建任意多个嵌套的区域；父区域中的一切，子区域都能访问。关键在于，子区域可以请求它的任何一个祖先在祖先自己的区域中分配内存。因此，尽管区域是嵌套的，内存却不必按 LIFO 次序分配和释放。同样的原则也适用于单子式区域和文件句柄。

于是我们演示 `enumFile`，特别是 `iterFile`，用于增量地读文件和写文件，同样具有上述安全保证。所有打开的文件#emph[总是]会被关闭，不论打开、读、写或变换过程中出现什么（异步）异常。代码中有许多例子，在流水线的各个阶段、在各个时刻抛出错误。所有文件都被关闭了。

在看 `iterFile` 的代码之前，先看看它能做什么。第一个例子只是把一个文件逐块复制到另一个文件。

```haskell
tIF1 = runSIO $ 
        run =<< unL (enumFile "/etc/motd") (iterFile "/tmp/x")
```

根据跟踪记录

```
opened file /etc/motd
 iterFile: opening /tmp/x
 Closing {handle: /etc/motd}
 Closing {handle: /tmp/x}
```

文件确实都关闭了，但#emph[不是]按 LIFO 次序。这一点很重要，它让一个 iteratee 能写入来自多个源的数据。例如：

```haskell
tIF3 = runSIO $ 
        run =<< unL (enumFile "/etc/motd" `mappend`
             enumFile "/usr/share/dict/words")
        (iterFile "/tmp/x")

   opened file /etc/motd
   iterFile: opening /tmp/x
   Closing {handle: /etc/motd}
   opened file /usr/share/dict/words
   Closing {handle: /usr/share/dict/words}
   Closing {handle: /tmp/x}
```

开关文件的复杂模式值得再强调一遍。例如，文件 `/etc/motd` 最先打开，也最先关闭。这不是栈分配的策略。

即使发生异常，文件也会被关闭：

```haskell
tIF4 = runSIO $ 
        run =<< unL (enumFile "/etc/motd" `mappend`
             enumFile "/nonexistent")
        (iterFile "/tmp/x")

   opened file /etc/motd
   iterFile: opening /tmp/x
   Closing {handle: /etc/motd}
   opened file /nonexistent
   Closing {handle: /tmp/x}
   *** Exception: /nonexistent: openFile: does not exist
```

源代码还演示了对其他异常的处理。所有单子式区域的单子都支持 `shCatch`，因此我们可以编写自己的异常处理代码。

单子式区域简化了 `enumFile` 的代码，它从文件读取数据，喂给一个 iteratee。代码依靠区域库来保证，无论正常退出还是因任何异常退出，打开的文件都会被关闭。

```haskell
enumFile :: (SMonadIO m) => FilePath -> L ByteString m m
enumFile filepath = L $ \iterv -> do
  newRgn $ do
      h <- newSHandle filepath ReadMode
      unL (enumHandle h) iterv
```

更有意思的是异常安全的 `iterFile`，有人曾断言这样的东西写不出来。这个 iteratee 把收到的所有数据增量地存入给定的文件。代码是用#emph[普通的]单子风格写的。文件在上一层区域中打开：因此，一个 enumerator 用完 `iterFile` 之后，文件仍保持打开，另一个 enumerator 可以接着用。退出 `iterFile` 所在的区域时，文件才会被关闭。

```haskell
iterFile :: (SMonad1IO m, m ~ (IORT s' m')) 
        => FilePath -> R ByteString m ()
iterFile fname = lift (newSHandle fname WriteMode) >>= loop
 where
 loop h = getChunk >>= check h
 check h (Chunk s) = lift (mapM (shPut h) s) >> loop h
 check h e  = return ()
```

单子式区域确实可以与 Iteratee 库结合，让 enumerator，主要是 iteratee，不必操心关闭文件，尤其是在发生异常时。区域虽然约束了开关文件的模式，却并不强加 LIFO 次序。整个开关模式甚至不必静态地知道。

=== 版本

当前版本为 2012 年 1 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/IterReg.hs")[`IterReg.hs`]（11K） \
完整的 Haskell 代码 \
最初以 Combining Regions and Iteratees 为题，于 2012 年 1 月 21 日（周六）10:10:23 发在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandles.hs")[`SafeHandles.hs`]（12K） \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandlesTest.hs")[`SafeHandlesTest.hs`]（10K） \
单子式区域库的实现，见#link("https://okmij.org/ftp/Haskell/regions.html#light-weight")[Lightweight monadic regions]（已收入本文集的《基于区域的资源管理》）中的描述

前文“组合流的生产者”一节 \
IterateeM 库更精简的接口

== 增量式 XML 语法分析器与 XML 语法分析框架

忠实的 XML 语法分析——要顾及命名空间、字符实体、内部和外部的已解析实体、属性值正规化、处理指令以及 CDATA 节——是 Iteratee 库较大的应用之一。在线语法分析组合子是理解 iteratee 的一种途径。这个项目虽然是出于实际需要而做的，但也有一个动机：看看 iteratee 单凭自身作为语法分析组合子库究竟有多好。它们能不能应付分析#emph[完整] XML 这一复杂问题——按照 XML 1.0 推荐标准和 XML 命名空间推荐标准的描述，完成规定的正规化，报告规定的良构性错误？实现这个 XML 语法分析框架、并在实际中用它增量地分析大型 XML 文件的经验表明，iteratee 胜任这项任务。

XML 语法分析框架的主要组件是 Enumeratee `xml_enum`，它把 `Char` 流转换成 `XMLStream`，即已解析的 XML 数据的流。也就是说，`xml_enum` 是一个拉取式的 SAX XML 语法分析器。把 `xml_enum` 接上一个简单的 iteratee（见下文），就得到一个 DOM 语法分析器。框架还导出了许多从低层到高层的词法分析和语法分析 iteratee，用来对各种 XML 或 HTML 格式的标记文档作词法切分或语法分析。人们可以用这些“乐高积木”构造遵循任意规范、作任意程度验证的语法分析器。

XML 语法分析器的接口是 `XMLStream`，而不是回调：

```haskell
data XMLStream a = 
    XMLString String String
  | XMLStart  QNameR (AttList QNameR) NameSpaces
  | XMLEnd    QNameR (AttList QNameR) NameSpaces
  | XMLOther a             -- 扩展，供处理指令（PI）处理器用
```

其中 `QNameR` 是解析过的 `QName`，即元素或属性的名字，其命名空间限定已解析（为一个 `URI`）。XML DOM 语法分析器把 XML 文本转换成文档对象模型（DOM）树，它展示了 `xml_enum`，也展示了基于 iteratee 的语法分析器的可组合性——把它们串起来。它短得可以在这里完整描述。DOM 是 XML 文档的树表示：

```haskell
data DOM = 
    DNode QNameR (AttList QNameR) [DOM]
 |  DC String              -- 字符数据
```

Iteratee `xml_dom_iter` 从 `XMLStream` 构建这棵树——它的签名直接说明了这一点。完整代码如下。

```haskell
xml_dom_iter :: Monad m => Iteratee (XMLStream ()) m DOM
xml_dom_iter = head >>= \x -> case x of
   XMLString s "" -> return $ DC s
   XMLStart{}     -> forest []
   -- 不应出现 XMLEnd，也不应出现 EOF
 where
 forest acc = head >>= \x -> case x of
   XMLString s "" -> forest $ DC s : acc
   XMLStart{}     -> forest [] >>= forest . (:acc)
   XMLEnd name attrs _ -> return $ DNode name attrs $ reverse acc
```

把 `xml_enum` 连到 `xml_dom_iter` 上，就得到完整的 DOM 语法分析器：

```haskell
xml_dom :: Monad m => Iteratee Char m DOM
xml_dom = id .| xml_enum default_handlers .| xml_normalize xml_dom_iter
```

参数 `default_handlers` 不提供处理指令（PI）处理器，也不提供预定义的已解析实体或命名空间。流水线中包括 `xml_normalize`，它合并相邻的字符内容，并去掉元素之间的空白。这样的空白虽然几乎总是无关紧要的，去掉它却不合标准。因此它被单独做成一个 enumeratee。

Iteratee XML 语法分析框架以用 Scheme 实现的 SSAX XML 语法分析器为基础。主要的区别在于基于流的接口，它使增量式语法分析用起来容易得多。SSAX 语法分析器依靠回调，而回调必须手工管理自己的内部状态，一遍遍地打包和拆包。因此回调用起来笨拙、容易出错，也难以组合。

=== 版本

当前版本为 2012 年 8 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/XMLIter.hs")[`XMLIter.hs`]（58K） \
语法分析器的主要代码：XML 文档的 enumerator、辅助的正规化函数以及较低层的语法分析器 \
文件的四分之一是单元测试。

#link("https://okmij.org/ftp/Haskell/Iteratee/XMLDom.hs")[`XMLDom.hs`]（14K） \
SAX XML 语法分析器的一个样例应用和演示：DOM XML 语法分析器 \
文件的大部分是语法分析器的单元测试，包括对命名空间和已解析实体的测试。

#link("https://okmij.org/ftp/Haskell/Iteratee/SearchString.hs")[`SearchString.hs`]（4K） \
一个通用的 iteratee，在流中查找给定的字符串 \
这个 iteratee 不作任何缓冲，读取（前瞻）的量从不超过找到字符串真正所需。

#link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[Functional XML parsing framework in Scheme:]（已收入本文集的《XML 与 Scheme》）支持 XML 命名空间和验证的 SAX/DOM 及 SXML 语法分析器 \
这个 Scheme 语法分析器是本文 XML Enumerator 的原型和灵感来源。

== 常数空间的 XML 处理，兼做良构性检查

XML、JSON、S 表达式常被用作存储格式或序列化格式。处理以这些格式收到的数据时，可能需要先检查数据是否损坏，验证 XML 等容器是良构的之后，才使用数据。典型的不良构错误是缺少结束标签、花括号或圆括号。因此，只有读到文档末尾才能断定它是良构的。这样看来，常数空间的处理原则上是不可能的。然而，我们可以在常数时间#footnote[译注　原文此处作 constant time，按上下文应为常数空间（constant space）。]内处理序列化数据，同时报告良构性错误，并可选地报告验证错误。本文使用 XML 和增量式 XML 语法分析框架；同样的原则也适用于 JSON、S 表达式和其他类似格式。

这个问题很常见：假设我们通过网络（比如在 HTTP 流中）收到一个 XML 文档。网络连接本质上不可靠，随时可能断开。因此 XML 文档到达时可能被截断，比如缺少根元素的结束标签。按照 XML 推荐标准，这样的文档不是良构的，因而没有 Infoset。相比之下，无效但良构的文档——所有标签都配平了，但本应是整数的数据却分析不成整数——确实有 Infoset。严格说来，在验证 XML 文档是良构的之前，也就是说，在把它完整分析一遍、检查所有结束标签都在位之前，我们不应使用其中的数据。增量式 XML 处理看来是不可能的。

有时人们不作这么严格的解释，能处理到哪里就处理到哪里。例如，用 XML 编码的遥测数据即使缺了根元素的结束标签，也可以认为是有意义的。

即使按严格的解释，只要处理是函数式的，或者处理的副作用可以撤销（比如在一个事务中），仍然可以增量地处理文档。我们演示这样一种增量处理：它总能检测出不良构的 XML，并可选地检测出无效的 XML。毕竟，检测不良构错误、同时处理文档而不必先把整个文档装进内存，是可能的——所用的内存只需能容纳处理器的状态（在我们的例子中只是一个短字符串）。

我们贯穿始终的例子是一个表示有限映射的 XML 文档，即以整数为键的键值对汇集：

```xml
<map>
 <kv><key>1</key><value>v1</value></kv>
 <kv><key>2</key><value>v2</value></kv>
 <kv><key>bad</key><value>v3</value></kv>
```

这个文档既不良构（缺少结束标签），又无效（有一个键是坏的：不能 `read`）。目标是为这样编码的映射编写一个按键查找的函数，它总是报告所有不良构错误。如果查找在遇到 `bad` 键之前就成功了，我们可以选择不报告无效的键。

下面这条流水线就是答案：

```haskell
type Key   = Int
type Value = String
xml_lookup :: Monad m => Key -> Iteratee Char m (Maybe Value)
xml_lookup key = id .| xml_enum default_handlers .| xml_normalize .| kv_enum (lkup key)
```

表达式 `xml_lookup key` 是一个 iteratee，它消费字符，产生与给定 `Key` 关联的 `Value`，查找失败时产生 `Nothing`。此外，这个表达式也可能抛出 iteratee 错误。函数 `xml_lookup` 由几个较小的、分别开发和测试的流水线组件组合而成；其中 XML enumerator `xml_enum` 和 `xml_normalize` 是增量式 XML 语法分析框架的一部分：

```haskell
xml_normalize :: Monad m => Enumeratee (XMLStream x) (XMLStream x) m a
xml_enum   :: Monad m => Handlers x m a -> Enumeratee Char (XMLStream x) m a
```

它们增量地分析 XML 文档，产生分析结果的流——同时检测不良构的文档，引发相应的错误。因此良构性检查由框架负责。

Enumeratee `kv_enum` 同样增量地把分析结果的流变换成键值对的流：

```haskell
kv_enum :: Monad m => Enumeratee (XMLStream ()) (Key,Value) m a
kv_enum = parse_element (name "map") map_parser
 where
 map_parser n iter = 
     parse_many (name "kv") kv1 iter >>=
     finish_element n
 kv1 n iter = do
     key <- parse_element (name "key")   (\n _ -> as_readable n) 0
     val <- parse_element (name "value") (\n _ -> as_str n) ""
     yield_to iter (key,val) >>= finish_element n
```

这个 enumeratee 依靠一个简单的 DTD 语法分析组合子库。这里 `map_parser` 分析流 `(<kv>...</kv>)*</map>`，`kv1` 处理 `<key>`int-key`</key><value>`val`</value>`。这个 enumeratee 把流一直分析到末尾，因此总会报告验证错误，即键无法读作整数。

最后，iteratee `lkup` 在键值对的流中查找给定的键：

```haskell
lkup :: Monad m => Key -> Iteratee (Key,Value) m (Maybe Value)
lkup key = headM >>= check
 where
 check (Just (k,v)) | k == key = return (Just v) -- 提前终止
 check Nothing                 = return Nothing
 check _                       = lkup key
```

把 `xml_lookup 2` 应用于样例 XML 文档，返回错误“XML [43] (EOF) broken for element map. Stream after the error: ""”。如果加上结束标签 `</map>`，我们仍会得到一个错误：“Reading failure. Stream after the error: `[XMLStart value (fromList []) (fromList []),XMLString "v3" "",....]`”，因为键 `bad` 无法分析为整数。如果把 `kv_enum` 稍作修改，让它在客户 iteratee 完成后立即停止分析，那么对加上了 `</map>` 的样例文档，`xml_lookup 2` 返回 `Just "v2"`。查找在遇到坏键之前就成功了。

至此，我们演示了常数空间的处理——在 XML 文档中查找——同时检测所有 XML 语法分析错误。错误报告是“白送的”，由 XML 语法分析框架提供。整个处理是一条由几个阶段组成的流水线，每个阶段都是增量的，各有各的错误报告。

=== 版本

当前版本为 2012 年 12 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/XMLookup.hs")[`XMLookup.hs`]（10K） \
带注释的代码，逐步开发出贯穿始终的例子，并详细演示对畸形文档和无效数据的报告。它依靠增量式 XML 语法分析框架 `XMLIter`。代码中有一个简单的语法分析组合子库，用来表示元素结构（“DTD”）。

== 错误报告良好的语法分析组合子

看待 iteratee 有好几个角度：左 fold、归约器、协程、actor，或者自由单子。Iteratee 也可以看作语法分析组合子。虽然 attoparsec 等各种语法分析框架已经与 iteratee 结合起来，但 iteratee 本身就是语法分析组合子。它们易于组合和嵌套；它们给出增量的、在线的、常数空间的语法分析器；它们能产生带有精确位置信息的错误消息；它们还允许非确定性而不损害增量性。本文以分析 HTTP 服务器日志为例说明这些特性。

Iteratee 日志语法分析器确实简单，而这正是要点所在。它的代码读起来就像日志文件格式的规范。不过有两处有意思的曲折：精确地指出语法分析错误而又不使语法分析器复杂化，以及处理一处出人意料的非确定性。（后者在另一篇文章中描述。）在已经写好的语法分析器上，把位置跟踪作为一个正交的方面加进去，再加上对非确定性的处理，这两者都展示了 iteratee 的并行组合：由多个 iteratee 并排分析同一份输入。

我们的语法分析器针对的是流行的所谓 combined 日志。这种日志由一行行组成，行的格式在 Apache 文档中规定为

```
%h %l %u %t "%r" %>s %b "%{Referer}i" "%{User-agent}i"
```

其中 `%h` 是客户端的主机名或 IP 地址，`%l` 通常是短横线，忽略不计，`%u` 是用户名，等等。`%r`（请求字符串）和 `%t`（时间戳）的格式另有规定。下面是一行日志样例：

```
127.0.0.1 - frank [10/Oct/2000:13:55:36 -0700] "GET /apache_pb.gif HTTP/1.0" 200 2326 "http://www.example.com/start.html" "Mozilla/4.08 [en] (Win98; I ;Nav)"
```

我们的日志语法分析器从一行日志中提取信息，返回

```haskell
data Hit = Hit{
  hit_remote_addr :: String,
  hit_remote_user :: Maybe String,
  hit_tstamp      :: UTCTime,
  hit_method      :: HTTP_method,
  hit_url         :: String,
  hit_version     :: (Int,Int),
  ...
```

因此，这个语法分析器是一个 iteratee，它读字符流，产生一个 `Hit`：

```haskell
parse_log_line_proper :: Monad m => Iteratee Char m Hit
parse_log_line_proper = do
  hit_remote_addr <- parse_symbol
  space
  parse_symbol  -- 网络身份，通常忽略
  space
  hit_remote_user <- if_not_dash =<< parse_symbol
  space
  hit_tstamp      <- parse_within_delim '[' ']' parse_tstamp
  space
  (hit_method,hit_url,hit_version) <-
    parse_within_delim '"' '"' $ do
      method <- parse_method
      space
      url    <- parse_symbol
      space
      assert_string "HTTP/"
      major  <- read_num_base 10
      assert_string "."
      minor  <- read_num_base 10
      return (method,url,(fromInteger major, fromInteger minor))
  space
  ...
  return $ Hit{..}
 where
   parse_symbol = break (== ' ')
   if_not_dash "-" = return Nothing
   if_not_dash x   = return $ Just x
   parse_method = ...
```

时间戳和请求字符串的语法分析器是单独的 iteratee，这与 Apache 文档对这两种格式分别作出规定正相契合。请求字符串用双引号括起，时间戳用方括号括起。相应地，它们由 `parse_within_delim` 分析——这是一个高阶语法分析器，它把作为参数的 iteratee 应用于流中位于定界符之间的部分。`parse_within_delim` 不属于 iteratee 库：用户可以轻而易举地自己定义它：

```haskell
parse_within_delim :: (Monad m, Eq e, Show e) => e -> e -> Iteratee e m a -> Iteratee e m a 
parse_within_delim open_delim close_delim iter = do
  assert_string [open_delim]
  res <- id .| take_while (/= close_delim) iter  
  assert_string [close_delim]
  return res
```

我们的语法分析器确实是通过（以单子的方式）把较简单的语法分析器叠起来构建的——这正是语法分析组合子的全部要义。用 Haskell 的抽象来定义语法分析器“宏”，也在意料之中。Iteratee 的表现符合预期，但到目前为止，语法分析任务还很平凡。

现在来看 HTTP 日志语法分析器的第一个复杂之处。服务器日志由许多行组成，并非每一行都是良构的。语法分析失败时，我们应当报告错误，跳过这一行，继续处理下一行。错误报告不应只说时间戳的日期无效或者缺了一个预期的引号。报告还应当显示出错的时间戳字符串及足够的上下文，让我们看出它错在哪里、出现在文件的什么位置。错误恢复和错误报告是出了名的会把简单的语法分析器弄得一团糟：我们得给文法加上位置跟踪和“错误”记号——一般说来，要在许多地方修改现有的语法分析器。我们将会看到，iteratee 语法分析器的分层结构让错误恢复成为白送的。不仅如此，给 `parse_log_line_proper` 的错误报告加上上下文，完全不需要修改这个语法分析器。

不作任何错误报告和恢复时，整个 HTTP 日志的语法分析器如下

```haskell
httplog_enum_no_err_report :: Monad m => Enumeratee Char Hit m a
httplog_enum_no_err_report = sequence_stream (id .| whole_line 
               (parse_log_line_proper))
```

它把行语法分析器应用于输入流中的每一行，把 `Hit` 传给用户提供的 iteratee（比如用来累计访问统计）。高阶组合子 `whole_line` 是 `parse_within_delim` 的退化版本，只有一个定界符，即换行符。这个日志语法分析器写得就好像日志文件无可指摘。不过语法分析错误仍可能产生，比如在

```haskell
assert_string :: (Show e, Eq e, Monad m) => [e] -> Iteratee e m ()
assert_string str = do
     n <- heads str
     if n /= length str
        then parser_error $ "Expected " ++ show str ++ " was not found"
        else return ()
```

中，但这个错误没有得到任何处理；一旦发生，整个日志的语法分析就失败了，累计的全部访问统计都会丢失。这不能接受。修正很容易：用 `en_handle` 捕获语法分析异常，它是 `Control.Exception.handle` 在 iteratee 中的对应物：

```haskell
httplog_enum_poor_err_report :: Monad m =>
   Enumeratee Char (Either String Hit) m a
httplog_enum_poor_err_report = sequence_stream (id .| whole_line 
                (en_handle show parse_log_line_proper))
```

用户的 iteratee 现在收到的不只是 `Hit`，而是 `Either String Hit`，即一行日志分析成功或失败的结果。语法分析的问题不再中止整个文件的处理；用户 iteratee 可以继续累计访问，或许顺便为不良构的行打印诊断信息。错误恢复——跳过坏行直到换行符——是自动的。`whole_line` 的参数虽然不再引发任何 iteratee 异常，却可能只消费了行的一部分，直到某个被 `en_handle` 捕获的异常终止了该行的分析。不必担心：`whole_line` 和 `parse_within_delim` 一样，也和底层的 `take_while` 一样，总是把输入流读过结束定界符，不管内层 iteratee 要不要这些数据。错误恢复是白送的，来自分层的设计：把文件分析成行，再把行分析成日志数据（进而把加引号的部分分析成引号内的数据）。

我们的日志语法分析器现在能报告错误、从错误中恢复了，但报告还很简陋。报告可能会说没找到预期的双引号——却不说错误发生在哪里。给错误消息加上上下文会有帮助。奇妙的是，这完全不用修改日志行的语法分析器。我们只需把 `en_handle` 换成一个更精巧的版本 `parse_error_handler`，它把 `parse_log_line_proper` 与 `stream_suffix :: Monad m => Int -> Iteratee e m [e]` 并行运行。Iteratee `stream_suffix n` 终止时返回其流的最后 `n` 个元素（如果流有那么长的话）。因此，`parse_error_handler` 拿到流的一块数据，就把它传给 `parse_log_line_proper`，同时也传给 `stream_suffix n`。如果前者正常结束，就返回它的结果。如果行语法分析器引发了 iteratee 错误，我们就向 `stream_suffix` 要到目前为止流的最后 `n` 个元素——也就是导致错误的那一段流。（由于 iteratee 一般按块获得流数据，我们得处理没有消费完的块。这可能很麻烦，好在 iteratee 库把它抽象掉了。库的用户完全可以认为 iteratee 一次收到一个流元素。）

举个例子：给定下面这行不良构的日志

```
virus.com - - [10/Jul/2009:02:15:58 -0400] "GET /foo.txt/xxx/yyy.reflect.php? reflect_base=xxx? HTTP/1.1" 404 450 "-" "Mozilla/5.0"
```

`parse_error_handler parse_log_line_proper` 报告 `Expected "HTTP/" was not found`，并给出错误之前的流 `foo.txt/xxx/yyy.reflect.php? ` 和错误之后的流 `reflect_bas`。

总之，我们看到 iteratee 的确表现得像语法分析组合子，让我们能组合原语语法分析器，定义新的组合子：高阶语法分析器。Iteratee 还能以不那么传统的方式组合，去分析其他 iteratee 的结果构成的流。分层不仅使语法分析器清晰直观，也使错误恢复变得简单。并行组合以不同方式处理同一份输入，让我们能真正把错误上下文作为一个正交的方面加入错误消息，而无需对主语法分析器作任何修改。

=== 版本

当前版本为 2014 年 4 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/LogParser.hs")[`LogParser.hs`]（24K） \
HTTP 日志语法分析器的完整代码，附有许多测试和例子

== Iteratee fork：无需回溯的非确定性

Iteratee 语法分析组合子库面向的是前瞻量小而有限的确定性语法分析器。这样的语法分析器速度快，是增量的，在很小的常数内存中工作。Attoparsec 也有类似的设计目标。许多日常的语法分析杂务——从日志文件到网络数据包——都可以用这类语法分析器处理。然而有时候，大量的或无界的前瞻无法避免；这时 LL(1) 语法分析器无论在实践上还是在原理上都行不通。就连分析 HTTP 服务器日志，在一种边缘情形下也成了需要无限前瞻的问题。非确定性选择是处理这类复杂问题的优雅方式（毕竟，选择，或者说多选一，一直是 BNF 记法的主要成分）。原来，iteratee 在设计上就能轻松支持非确定性，既不损害语法分析的增量性，也不需要回溯，也不需要存储无界量的输入数据。

需要无限前瞻的一个简单例子，是按照正则表达式 `(abc)*aby | a(bca)*x` 分析一个字符串。仅仅搜索这个模式是容易的：把正则表达式转换成一个等价的、能用固定的少量前瞻匹配的正则表达式即可。然而我们感兴趣的是语法分析而不是识别，要把语义动作与 `abc` 和 `bca` 关联起来——这超出了确定性的固定前瞻语法分析器的能力。

无界前瞻的一个现实例子是分析 Haskell 中的 `do` 记法，例如：

```haskell
do
 [x1,x2,...,xn] <- m
 [x1,x2,...,xn]
```

这里 `[x1,x2,...,xn]` 第一次出现时是模式，第二次出现时是表达式。语法分析器只有扫描到 `<-` 时才能分辨哪个是哪个。另一个出人意料的例子是分析 HTTP Web 服务器的日志。流行的 combined 日志格式把 HTTP `User-Agent` 头的内容放在双引号里。然而 HTTP 推荐标准允许该头中出现加双引号的字符串。于是我们可能在加双引号的字符串中遇到未转义的双引号，这无法用固定前瞻确定性地分析。

非确定性选择是规定这类复杂文法的好办法。我们第一个例子中的正则表达式就是这样写的。竖线是正则表达式中表示选择的记号，对应于语法分析组合子库中的选择组合子。实现选择的一种方法是回溯，这需要把输入流备份下来，以便回溯到那里。另一种方法是把待选的几个语法分析器并排运行。输入流的一块数据一旦喂给了所有竞争的语法分析器，就再也不需要了。这样就无需后备存储。Iteratee 的选择组合子采用的正是这种方法。

本页别处已经描述过让多个 iteratee 从同一份输入取数据、并行运行。剩下的问题是，怎样在选择点把一个 iteratee 语法分析器“分裂”开，得到可以并行运行的各个候选。回想一下，iteratee 可以抛出“异常”，通知它的 enumerator 发生了语法分析错误或其他类似情况。Iteratee 的异常是可恢复的：enumerator 可以尝试“修好”惹恼 iteratee 的东西，再恢复它，让它再试一次。可恢复异常曾帮助我们实现在输入流中重新定位：`seek` 和 `tell`。可恢复异常这回又帮了忙：要在选择点把一个 iteratee 计算分裂开，我们抛出一个可恢复异常，由异常处理器把它恢复两次。

下面这个用于非确定性选择的 iteratee 实现了这一关键想法：

```haskell
iter_fork :: Monad m => Iteratee e m Bool
```

它就像 Unix 的 `fork(2)`，“返回两次”：向父“进程”返回 `False`，向子“进程”返回 `True`。它发出一个可恢复异常，由 `fork_server` 接收并恢复两次。`fork_server` 把父、子两个 iteratee 并排运行，其中任一个终止时就结束。界面更为人熟悉的选择组合子只需再写一个定义：

```haskell
choice :: Monad m => Iteratee e m a -> Iteratee e m a -> Iteratee e m a
choice p1 p2 = iter_fork >>= \case {False -> p1; True  -> p2}
```

有了它，又能轻松写出 `many` 之类常用的组合子：

```haskell
many :: Monad m => (z -> a -> z) -> z -> Iteratee e m a -> Iteratee e m z
many f z i = return z `choice` i >>= \a -> many f (f z a) i
```

`many` 组合子表明，fork 一次之后，父进程或子进程还可能再次 fork。`fork_server` 必须准备好处理嵌套的 fork 请求。有了 `many` 和 `choice`，我们就能实现上面的例子，超越确定性的固定前瞻语法分析。

我们看到了 iteratee 如何支持非确定性选择。实现了 `choice`，iteratee 就成为完整的语法分析组合子库。我们的选择组合子 `iter_fork` 是一个“抛硬币”的 iteratee，与 McCarthy 的 `amb` 密切相关。它的实现不用回溯，也不用为流准备后备存储。实际上，它本质上就是 Unix 的 `fork`。

=== 版本

当前版本为 2014 年 4 月版。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Iteratee/IterFork.hs")[`IterFork.hs`]（10K） \
选择组合子的完整代码，以及许多非确定性语法分析的例子。

== 探求最好的汇集遍历接口

大多数程序设计语言都支持汇集，汇集可以表示为内存中的数据结构、文件、数据库或者生成函数。程序设计语言系统通常给出两种接口之一，用来系统地访问汇集的元素。一种遍历 API 基于 enumerator——比如 `for-each`、`map`、`filter` 这类高阶过程——其中最一般的是 `fold`。第二种方法依靠流，也就是游标、惰性列表。Icon、Ruby 和 Python 中的那种生成器则是一种混合的方法。

众所周知，给定汇集的游标接口，就能实现 enumerator。不太为人所知的是，给定 enumerator 接口，总能推导出游标——而且是自动地。我们对有和没有一等 continuation 的语言都演示了这一通用过程。

既然游标与 enumerator 可以相互转换，汇集的实现者就面临选择：原生地实现两种接口中的哪一种？我们主张，应当把 enumerator 接口作为原生接口提供。论文详细阐述了 enumerator 的优越之处：效率更高；更容易编程；资源使用更可预测，能避免资源泄漏。我们提出了一种整体上最优的汇集遍历接口的设计，它基于一个类似左 fold、支持提前终止的组合子。这一设计已经实现，并在实践中经受了检验。

=== 版本

当前版本为 1.5 版，2003 年 11 月 6 日。

=== 参考文献

#link("https://okmij.org/ftp/papers/LL3-collections-enumerators.txt")[`LL3-collections-enumerators.txt`]（23K） \
Towards the best collection API: an extended abstract \
#link("https://okmij.org/ftp/papers/LL3-collections-talk.pdf")[`LL3-collections-talk.pdf`]（55K） \
在 Lightweight Languages 2003（LL3）研讨会上的扩展摘要和海报展示。2003 年 11 月 8 日，MIT，马萨诸塞州剑桥。

#link("https://okmij.org/ftp/continuations/zipper.html")[Generic Zipper: the context of a traversal]（已收入本文集的《通用 zipper：遍历的上下文》）

#link("https://okmij.org/ftp/Scheme/enumerators-callcc.html")[Enumerating collections: searching for the best iterator]（已收入本文集的《遍历汇集的一般方法》）

#link("https://okmij.org/ftp/continuations/undelimited.html#iter-recur")[Relationship between iterations and continuations]（已收入本文集的《不定界 continuation 是余值而不是函数》）

== 从 enumerator 到游标：把左 fold 里外翻转

本文属于早期的一组文章，这组文章主张 enumerator，即左 fold，是遍历任何汇集（包括文件和通信信道）的更好接口。本文引入了一种非递归的左 fold，并论证它在没有一等定界 continuation 的语言中是最优的遍历接口。利用非递归的左 fold，我们可以：

- 把它实例化为一个支持提前终止的（递归的）左 fold enumerator；
- 把它实例化为一个流／游标。把两个 enumerator 变成流，就能安全地交错这两个流。

两个实例化过程都是通用的，它们的多态类型就是证明。

本文是在讨论 Oracle 的良好数据库接口时产生的。为了可移植，本文以文件为例演示 enumerator 反转技术，把文件看作字符的汇集。Haskell 已经为这种汇集提供了流接口：`hGetChar`。我们实现一个左 fold enumerator，再把它变回流，即完全用左 fold enumerator 实现函数 `myhgetchar`。

=== 版本

当前版本为 1.5 版，2003 年 12 月 31 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/fold-stream.lhs")[`fold-stream.lhs`]（14K） \
本文，以注释详尽的文学式 Haskell98 代码写成。 \
较早的版本于 2003 年 9 月 23 日（周二）23:59:45 -0700 (PDT) 发在 Haskell 邮件列表上。

前文“探求最好的汇集遍历接口”一节 \
这份 LL3 报告的扩展摘要列举了用 enumerator 遍历汇集的优点，并在更广的背景下讨论了 enumerator 反转过程。

前文“流的并行组合：多个源，一个汇”一节 \
交错两个 fold 的另一种更好的方法

== 为输入处理中的分层流辩护

处理许多互联网协议和文件格式——它们描述的是结构化的、经过多重编码的数据——特别需要分层的流处理。例如，最底层的流按块或以太网帧读取数据。其上一层流提供字符或字节的抽象。更高层的流负责 Base64、UTF 及其他解码，把数据组装成单词、数据结构或 Unicode 字符。在较低层的流之上叠一层流，让它至多读 N 个单位（八位组、位等），#emph[常常]很有用。一层流可以透明地累计所读数据的 SHA-1 摘要，事后再检查签名。能在运行时压入和剥离各层，这一点很重要。处理承载 multipart 消息的 HTTP 流时，剥离各层是不可或缺的。

=== 版本

当前版本为 1.1 版，2002 年。

=== 参考文献

#link("https://okmij.org/ftp/layered-io.txt")[`layered-io.txt`]（6K） \
以 HTTP multipart 处理为例，倡导分层 I/O。题为 Layered I/O 的消息，2004 年 9 月 14 日（周二）23:55:25 -0700 (PDT) 发在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Scheme/io.txt")[`io.txt`]（26K） \
一份雄心勃勃的分层 IO 提案的早期草稿，以 Scheme 为背景。还有更完善的草稿，甚至有一个 Scheme 原型实现。遗憾的是，一旦清楚这些想法行得通，动力也就消退了。
