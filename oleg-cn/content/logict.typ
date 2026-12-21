#import "../common.typ": *

= LogicT 与公平回溯：带非确定性的单子变换器 <oleg-logict>

#note[原文：#link("https://okmij.org/ftp/Computation/monads.html")[Monads in Haskell and other languages] 中的三节：#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT - backtracking monad transformer with fair operations and pruning]、#link("https://okmij.org/ftp/Computation/monads.html#fair-bt-stream")[Simple fair and terminating backtracking Monad Transformer] 和 #link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[Purely Functional Lazy Non-deterministic Programming]。原页面由作者最后更新于 2022 年 2 月 1 日；各节注明了各自的版本。]

#note[相关文章：本文集所收的《可扩展效应：单子变换器的替代方案》、《不用单子的效应：非确定性——回到元语言》、《生成器：遍历、迭代与非确定性的 API》和《自由单子与 freer 单子：把单子收回柜子里》。]

== LogicT：带公平操作和剪枝的回溯单子变换器

我们设计并实现了一个库，可以给任何 Haskell 单子添加回溯计算。受逻辑程序设计的启发，我们的库除了 `MonadPlus` 接口所要求的操作之外，还提供公平析取、公平合取、条件、剪枝等构造，以及一个表达力强的顶层接口。在基于流的回溯模型中，实现这些额外的构造是众所周知的，但在基于 continuation 的模型中，此前并不知道能否实现。我们表明，所有这些额外的构造都可以用一个我们称为 `msplit` 的原语#emph[通用地]、单子式地实现。我们给出这个库的两种实现：一种使用成功 continuation 和失败 continuation；另一种使用操纵定界 continuation 的控制操作符。

与 `msplit` 相似（但不完全相同）的东西，似乎此前至少被发现过两次：名为 `unbuild`（Andrew Gill，1996）和 `destroy`（Josef Svenningsson，ICFP02）。我们的函数 `reflect` 也与 `unfoldr` 有关。Kanren 的一个早期版本确实实现过类似 `destroy` 的东西，在内部使用普通的列表构造子来拆分一个流。

然而，这里的函数 `msplit` 要一般得多：它与 Haskell 列表毫无关系，即使在内部也从不使用任何列表构造子。函数 `msplit` 和 `reflect` 适用于任何基础单子之上的任何回溯计算。基础单子的存在使事情变得更棘手，因为现在必须确保不重复效应。因此，与 Josef Svenningsson 的 destroy/unfoldr 规则 `destroy . unfoldr === id`#footnote[译注　原文此处误作 destroy/infoldr。] 相当的，用“小步语义”来表述是：

```haskell
        rr (lift m >> mzero)     ===  lift m >> mzero
        rr (lift m `mplus` tma)  ===  lift m `mplus` (rr tma)
        where rr tm      =   msplit tm >>= reflect
```

可以把 `mzero` 和 `mplus` 读作推广的列表构造子 `[]` 和 `(:)`，把 `(>>=)` 读作参数顺序颠倒的应用。更复杂的那些定律确保效应不被重复。可以公允地说，foldr/build 和 destroy/unfoldr 融合技术适用于 Haskell 列表，而 LogicT 论文中的 msplit/reflect 则是适用于任意（甚至可能是严格的）基础单子之上的一般回溯计算的#emph[融合律]。那种计算可能看上去完全不像列表；事实上，LogicT 论文给出了一个用定界 continuation 的例子，其中 `abort` 扮演 `nil` 的角色，`shift` 扮演 `cons` 的角色。

本文是与单中杰（Chung-chieh Shan）、Dan Friedman 和 Amr Sabry 的合作成果。

=== 版本

当前版本为 1.3，2010 年 9 月

=== 参考文献

#link("https://okmij.org/ftp/Computation/LogicT.pdf")[`LogicT.pdf`]（186K） \
Backtracking, Interleaving, and Terminating Monad Transformers \
在 ICFP 2005 上报告的 Functional Pearl 论文。

#link("https://okmij.org/ftp/Haskell/extensible/index.html#introduction")[LogicT as an extensible effect]（已收入本文集的《可扩展效应：单子变换器的替代方案》） \
Haskell Symposium 2015 的论文在第 5 节中描述了 LogicT 的可扩展效应实现。

#link("https://okmij.org/ftp/Haskell/LogicT.tar.gz")[`LogicT.tar.gz`]（12K） \
论文配套的 Haskell 代码 \
代码包含 `LogicT` 的两种实现：一种基于流的双 continuation 模型，另一种是使用一等定界 continuation 的直接风格实现，用到 `CCCxe` 或 `CCExc` 库。代码有两个较大的例子：传教士与食人者问题，以及用极小化极大搜索和两种启发式下井字棋。后者在相当程度上基于 Andrew Bromage 的代码。

#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html#cdr-fstream")[How to take a `tail` of a functional stream]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》） \
对拆分函数式流的简短的、去掉语法糖的解释

下一节“简单的公平且终止的回溯单子变换器” \
LogicT 的一个更高效的实现

Josef Svenningsson: Shortcut Fusion for Accumulating Parameters and Zip-like Functions. \
Proc. ICFP'02, 2002, pp. 124-132

== 简单的公平且终止的回溯单子变换器

这里的代码实现了 `MonadPlus`，以及带公平合取和公平析取、具有明显良好的终止性质的 `MonadPlus` 变换器。在较为常规的 `MonadPlus` 实现（例如 `List` 单子）可能发散的地方，这个实现会终止。下面是一个例子：

```haskell
        pythagorean_triples :: MonadPlus m => m (Int,Int,Int)
        pythagorean_triples = do
            let number = (return 0) `mplus` (number >>= (return . (+1)))
            i <- number
            guard $ i > 0
            j <- number
            guard $ j > 0
            k <- number
            guard $ k > 0
            guard $ i*i + j*j == k*k
            return (i,j,k)
        test = take 7 $ runM Nothing pythagorean_triples
```

我们强调，`i`、`j` 和 `k` 都是无穷的数流。如果用标准的 `List` 单子或列表推导式运行这个例子，必定发散，因为回溯会“卡”在 `k` 上。我们的公平流实现会终止。如果去掉 `i>0` 这些守卫，并把 `number` 改成左递归的，我们的实现也会终止，并给出一个由非平凡答案构成的流。见源代码末尾的例子。

我们这个单子的函数 `runM :: Maybe Int -> Stream a -> [a]` 多接受一个参数：`runM (Just n) m` 运行计算 `m` 至多 `n` 个“回溯”步骤。这个限制是改善终止性的另一种方式。

在这个单子中，定律在模答案次序的意义下成立：我们应当把 `runM` 的结果当作多重集，而不是列表。LogicT 论文讨论了这个问题。

我过去以为这个单子的能力不如 LogicT 论文中描述的那些单子。结果发现，FBackTrackT 实现了 LogicT 接口——而且实现得相当平凡。因此，FBackTrackT 是 LogicT 的一个实现，性能相当不错。

=== 版本

当前版本为 1.1.0.1，2005 年 10 月 31 日；2014 年 1 月加入 LogicT

=== 参考文献

#link("https://okmij.org/ftp/Haskell/FBackTrack.hs")[`FBackTrack.hs`]（3K） \
普通单子的完整 Haskell 源代码，以及一个例子

#link("https://okmij.org/ftp/Haskell/FBackTrackT.hs")[`FBackTrackT.hs`]（6K） \
相应的单子变换器（用 Haskell98 写成），附有例子

上一节“LogicT：带公平操作和剪枝的回溯单子变换器”

== 纯函数式的惰性非确定性程序设计

函数式逻辑程序设计和概率程序设计已经展示了把惰性（带结果共享的非严格求值）与非确定性结合起来的广泛好处。然而在函数式程序设计中，人们却很少享受到这些好处，因为函数式语言中现有的非严格性、共享和非确定性特性很难结合在一起。

我们提出一种实用的方法，来编写高效而清晰的纯函数式惰性非确定性程序。为了达到这个目标，我们把程序嵌入到具有高质量实现的现有语言（如 Haskell、SML 和 OCaml）中，惰性地作出选择并用带有非确定性成分的数据来表示数据，使用定制的单子数据类型和搜索策略，并提供等式定律供程序员推理自己的代码。

本文是与 Sebastian Fischer 和单中杰的合作成果。

=== 版本

当前版本为 2011 年 8 月

=== 参考文献

#link("https://okmij.org/ftp/Haskell/FLP/lazy-nondet.pdf")[`lazy-nondet.pdf`]（283K） \
Purely functional lazy nondeterministic programming \
Journal of Functional Programming 21(4-5):413--465, 2011 \
#link("http://doi.org/10.1017/S0956796811000189")[doi:10.1017/S0956796811000189] \
这是大幅扩充的期刊版本，论文最初发表于 Proc. of ICFP 2009, pp. 11-22

带非确定性的共享定律是在“模观察”的意义下陈述的，但这个概念并没有明确定义。这些定律是同余关系的证明，也留待以后的工作。这项工作已经完成：论文 #link("https://okmij.org/ftp/Denotational.html#exteff")[Reasoning with Extensible Effects]（已收入本文集的《为语义一辩》）形式地定义了模 handler（“观察者”）的上下文等价，并引入了证明等式定律是同余关系的框架。

#link("https://okmij.org/ftp/Haskell/FLP/Deriving1.hs")[`Deriving1.hs`]（17K） \
基于另一组定律的可执行小步语义

论文中描述的带显式共享的非确定性定律很简洁，但由于对底值做模式匹配，它们不是构造性的。这里的代码引入了另一组定律。代码实现了一个带非确定性和共享的小型单子语言的小步语义。这个语义基于另一组等式定律的定向版本。因此，这段代码就是这些定律是构造性的证明。

数据类型 `MP a` 表示该语言的语法。函数 `step` 的各个子句以声明的形式定义了归约关系。这个语义是可执行的；有一些函数可以对项求值，需要的话还能观察中间结果。代码包含详尽的测试集。

#link("https://okmij.org/ftp/kakuritu/index.html")[HANSEI: Embedded Probabilistic Programming] \
HANSEI 中非确定性函数的记忆化是按照论文中解释的原理、用线程局部存储实现的。

#link("https://okmij.org/ftp/Haskell/set-monad.html")[Efficient Set monads]（已收入本文集的《如何限制一个单子而不破坏它》） \
共享非确定性计算的可能中间结果的另一种方式
