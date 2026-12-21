#import "../common.typ": *

= Haskell 等语言中的单子 <oleg-logict>

#note[原文：#link("https://okmij.org/ftp/Computation/monads.html")[Monads in Haskell and other languages]，作者最后更新于 2022 年 2 月 1 日。各节注明了各自的版本。本文集其他文章里提到的《LogicT 与公平回溯：带非确定性的单子变换器》即本篇的前三节。]

- #link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT：带公平操作和剪枝的回溯单子变换器]
- #link("https://okmij.org/ftp/Computation/monads.html#fair-bt-stream")[简单的公平且终止的回溯单子变换器]
- #link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[纯函数式的惰性非确定性程序设计]
- #link("https://okmij.org/ftp/Computation/generators.html")[生成器：遍历、迭代与非确定性的 API]
- #link("https://okmij.org/ftp/Computation/monads.html#param-monad")[参数化的“单子”]
- #link("https://okmij.org/ftp/Haskell/extensible/")[可扩展效应：单子变换器的替代方案]
- #link("https://okmij.org/ftp/Denotational.html#exteff")[用可扩展效应推理]，证明非确定性的许多定律
- #link("https://okmij.org/ftp/Computation/monads.html#monadplus")[MonadPlus 的定律]
- #link("https://okmij.org/ftp/Computation/monadic-shell.html")[作为 IO 单子的 UNIX 管道。单子式输入输出与 UNIX shell 程序设计]
- #link("https://okmij.org/ftp/Haskell/regions.html")[单子式区域]
- #link("https://okmij.org/ftp/Haskell/set-monad.html")[高效的 Set 单子]
- #link("https://okmij.org/ftp/Computation/free-monad.html")[自由单子与 freer 单子：把单子收回柜子里]
- #link("https://okmij.org/ftp/Computation/IO-monad-history.html")[1965 年就已实现的 IO 单子]
- #link("https://okmij.org/ftp/Scheme/monad-in-Scheme.html")[Scheme 中的单子]
- #link("https://okmij.org/ftp/Haskell/types.html#restricted-datatypes")[受限单子]
- #link("https://okmij.org/ftp/Haskell/types.html#state-algebra")[作为项代数的 State 单子]
- #link("https://okmij.org/ftp/Computation/having-effect.html")[产生效应]
- #link("https://okmij.org/ftp/continuations/undelimited.html#proper-contM")[不定界 continuation 的单子]
- #link("https://okmij.org/ftp/formalizations/index.html#monadic-SystemF")[把扩充了单子的 System F 形式化]，并机械地证明其类型可靠性
- #link("https://okmij.org/ftp/Computation/monads.html#random-var-monad")[Monte Carlo 单子：“概率数”的算术]
- #link("https://okmij.org/ftp/Scheme/misc.html#multiple-value-effect")[把 Scheme 的多值看作效应]。单子的反射与具体化
- #link("https://okmij.org/ftp/tagless-final/nondet-effect.html")[不用单子的效应：把非确定性看作一种 DSL]
- #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#iteratee")[Iteratee IO]：作为单子的 iteratee
- #link("https://okmij.org/ftp/Computation/monads.html#serially-numbering-monad")[依次编号的单子]
- #link("https://okmij.org/ftp/continuations/implementations.html#CC-monads")[多提示符定界控制的三种单子变换器]
- #link("http://www.cas.mcmaster.ca/~carette/pa_monad/")[OCaml 中类似 Haskell 的单子式 `do` 记法]（与 Jacques Carette 和 Lydia E. van Dijk 合作）
- #link("https://okmij.org/ftp/Haskell/misc.html#catch-MonadIO")[在一般的 `MonadIO` 中捕获异常]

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

== 参数化的“单子”

大家熟悉的 State 单子让我们能表示带状态的计算，状态可以查询，也可以更新。不过，在整个计算过程中，状态的类型必须始终如一。有时我们希望表述这样一种计算：不光状态的值可以更新，连它的类型也可以更新——还要保持静态类型。我们想要的，是一种参数化的“单子”，每个单子式类型都以初始的（类型）状态和最终的（类型）状态为索引。这样一来，带效应的计算究竟有什么#emph[效应]，从计算的类型上一望便知，因而也就能静态地对它推理了。

```haskell
    class Monadish m where
        gret  :: a -> m p p a
        gbind :: m p q a -> (a -> m q r b) -> m p r b
```

在普通的单子里，`m` 是一个参数的类型构造子。这里的 `m` 有三个类型参数，`p`、`q` 和 `a`。参数 `a` 是单子式计算所产生的值的类型。另两个参数分别描述执行计算之前和之后计算状态的类型。和普通单子一样，要求 `gbind` 满足结合律，`gret` 既是 `gbind` 的左单位又是它的右单位。显然，所有普通单子都是 Monadish 的特例。和普通的 Monad 类一样，Monadish 在 Haskell98 中就能实现。

在许多场合，人们都察觉到了对这种以类型状态为索引的“单子”的需要。举例来说，我们可以引入一个 Monadish `LIO p q a`，其中 `p` 和 `q` 各为 `Locked` 或 `Unlocked`，表示某一把锁的状态。单看计算的类型，就能知道这个计算是取得了锁（推断出的类型为 `LIO Unlocked Locked a`），取得锁又释放了它（类型为 `LIO Unlocked Unlocked a`），还是根本没用这把锁（类型为 `LIO p p a`，对 `p` 多态）。要#emph[静态地]保证只有持有锁时才能释放它，就容易了。用普通单子也能解决加锁问题（定义一个像 `with_lock` 那样的函数，在逆变位置用到这个单子）。后一种解法麻烦些。我们想要表示的效应越复杂，比方说要表示能改变回答类型的定界控制操作符所引起的控制效应，它也就越发麻烦。

Robert Atkey 在 MSFP 2006 上对这种状态可变的参数化“单子”作过透彻的研究。下面这封信是独立的发现。

=== 版本

当前版本为 1.1，2006 年 12 月 18 日

=== 参考文献

#link("https://okmij.org/ftp/Computation/VarStateM.hs")[`VarStateM.hs`]（5K） \
完整的 Haskell98 代码，定义了参数化的单子，并用它实现了状态可变的单子，以及一种类似 IO、静态地强制遵守加锁协议的单子。 \
代码的第一部分最初以 Simple variable-state ‘monad’ 为题，于 2006 年 12 月 18 日星期一 00:02:02 EST 贴在 Haskell 邮件列表上。

Robert Atkey: Parameterised Notions of Computation. MSFP2006

#link("https://okmij.org/ftp/Haskell/number-parameterized-types.html#ls-resources")[Lightweight static resources, for safe embedded and systems programming] \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/RealTime.hs")[`RealTime.hs`]（8K） \
写设备驱动程序及其生成器时，用 Monadish 静态地跟踪时钟滴答数，来强制满足时序和协议的限制。

#link("https://okmij.org/ftp/continuations/implementations.html#genuine-shift")[Delimited continuations with effect typing, full soundness, answer-type modification and polymorphism] \
用参数化的单子实现真正的 shift/reset 控制操作符。

Matthieu Sozeau: Type-safe printf using delimited continuations, in Coq（2008 年 1 月） \
#link("http://lambda-the-ultimate.org/node/2626") \
参数化的“单子”（在这里叫 GMonad）在 Coq 中的实现。Coq 代码不光定义了 `gret` 和 `gbind` 两个操作，还写出了它们的定律。对每个 GMonad 实例，Coq 都会验证这些定律。

#link("https://okmij.org/ftp/Haskell/regions.html#light-weight")[Lightweight monadic regions] \
论文第 6 节描述了一个手工管理资源的 Haskell 库。资源的释放是显式的，安全性由一种线性类型来保证。我们在 Haskell 中借助幻影类型和参数化的单子，静态地跟踪资源的类型状态，从而实现线性类型。

#link("https://okmij.org/ftp/tagless-final/cookbook.html#linear")[Linear and affine lambda-calculi] \
tagless-final 编码用状态可变的“单子”跟踪与绑定变量相关联的资源，强制对变量的引用满足线性要求。

#link("https://okmij.org/ftp/Haskell/regions.html#dynlock")[Tracking dynamic values in types]

== MonadPlus 的定律

除了众所周知的 `Monad` 类型类

```haskell
    class Monad m where
      return :: a -> m a
      (>>=)  :: m a -> (a -> m b) -> m b
```

《Haskell 报告》还引入了

```haskell
    class Monad m => MonadPlus m where
      mzero :: m a
      mplus :: m a -> m a -> m a
```

如果说 `Monad` 表达式表示一般的带效应计算，`MonadPlus` 就是专门用来表述非确定性选择（`mplus`）和失败（`mzero`）的。《Haskell 报告》列出了任何单子实现的 `(>>=)` 和 `return` 都得满足的等式定律。无数单子教程对这些定律作了极其详尽的说明，许多 T 恤衫上也都印着它们。那么，`MonadPlus` 的定律呢？

常听人说，`mplus` 必须满足结合律，`mzero` 必须是它的左、右单位。照这么说，`mplus` 和 `mzero` 应当满足和表拼接与空表一样的定律——也就是幺半群定律。有一点值得一再强调：《Haskell 报告》对 `MonadPlus` 的定律只字未提。既然也没有别的权威说法，`MonadPlus` 的定律到底算不算数，还说不准。

我们#emph[想要] `MonadPlus` 满足幺半群定律吗？答案复杂得出人意料。简短地说（也就说得叫人糊涂），要思考非确定性、粗略地估计程序的结果，采用交换幺半群的定律也许是合理的。要是不赞成 `mplus` 满足交换律，也就不该要求它满足结合律。本文举几个简单的例子，说明这个复杂的问题。顺便也谈谈，当初我们为什么会想要等式定律。

等式定律断言两样东西相等。例如，`MonadPlus` 的幺半群左单位律说，#raw("mzero `mplus` m") 和 `m` 必须“一样”。这可以理解为，给定 `mzero` 和 `mplus` 的具体定义，对任意的 `m`，表达式 #raw("mzero `mplus` m") 都会归约到 `m`。这样细看相等，从内涵上看相等，在写实现和证明时最有帮助。我们来取下面这个简单的非确定性计算模型：

```haskell
    data NDet a = Fail | One a | Choice (NDet a) (NDet a)
```

`One a` 表示结果为 `a` 的确定性计算，`Fail` 表示失败，`Choice` 表示非确定性选择。把 `mzero` 实现为 `Fail`，按刚才的细读法，左单位律立即就给出了 `mplus` 实现中的一个子句：

```haskell
    instance MonadPlus NDet where
      mzero = Fail
      Fail `mplus` m = m
       -- ……下接
```

`mplus` 的结合律给出第二个子句：

```haskell
    (Choice m1 m2) `mplus` m = Choice m1 (m2 `mplus` m)
```

剩下的就容易了：

```haskell
    (One v) `mplus` m = Choice (One v) m
```

就这样，幺半群定律给了我们一个 `MonadPlus` 的实现。要做一个原型，一份“可执行的规约”，就是写下等式定律的一个很好的理由。用等式定律推导和改进实现，最漂亮、最能启发人的例子，是 Hinze 在 ICFP 2000 上的那篇 Functional Pearl，碰巧讲的正是回溯单子变换器。

等式定律也不必太照字面去读。比如，采用下面这个更明白不过的实例，

```haskell
    instance MonadPlus NDet where
      mzero = Fail
      mplus = Choice
```

表达式 #raw("mzero `mplus` m") 归约到 `Choice Fail m`，显然不同于 `m`。我们还是可以坚持说，这两个表达式“按道理”应当算是一样的。也就是说，对任意的 `m`，在任意上下文里，把 #raw("mzero `mplus` m") 换成 `m` 应当保持#emph[观察等价]：程序的结果不应当改变。现在得给程序的“结果”下个定义了。怎样观察一个 `NDet` 计算呢？通常（例子还可见 Hinze 2000），形如 #raw("return v `mplus` m") 的程序被看作给出结果 `v`，`mzero` 则应当被观察为失败。（推广一下，也可以认为 #raw("return v1 `mplus` (return v2 `mplus` m)") 有两个结果，先是 `v1`，接着是 `v2`。）因此，`NDet` 的观察函数，通常叫 `run`，应当如下定义：

```haskell
    run :: NDet a -> a
    run Fail    = error "failure"
    run (One x) = x   -- One 本来的意思
    run (Choice (One x) m) = x
     -- ……下接
```

如果我们坚持把 #raw("mzero `mplus` m") 换成单单一个 `m` 应当保持观察，就得给 `run` 加上这么一个子句：

```haskell
    run (Choice Fail m) = run m
```

有了 `mplus` 的结合律，就能把定义补全了：

```haskell
    run (Choice (Choice m1 m2) m) = run (Choice m1 (Choice m2 m))
```

回顾一下，在这个实现里，#raw("mzero `mplus` m") 并不归约到 `m`。同样，#raw("m1 `mplus` (m2 `mplus` m3)")，也就是 `Choice m1 (Choice m2 m3)`，与 #raw("(m1 `mplus` m2) `mplus` m3")#footnote[译注　原文在这里把等式两边都写成了右结合，依下文改正。] 是结构不同的两个 `NDet` 值。不过，作为程序，#raw("mzero `mplus` m") 和 `m` 产生同样的结果。而且，不管这两个表达式是多大的表达式的一部分，把前者换成后者，整个程序的结果也不变。（对我们的实现来说，这个断言直观上是对的，要形式地证明却很难。证明和对模观察等价的严格讨论见 JFP 2021。）#raw("m1 `mplus` (m2 `mplus` m3)") 和 #raw("(m1 `mplus` m2) `mplus` m3") 也是一样。正因为结果不变，因为有观察等价，编译器、程序员或工具才可以把 #raw("mzero `mplus` m") 优化成 `m`。推导优化并说明优化何以成立，是等式定律的另一个很有说服力的用处。

最后，不管具体实现如何，我们都可以用等式定律来预言和理解程序的行为。看下面两个程序 `ones` 和 `main`：

```haskell
    ones = return 1 `mplus` ones

    main = ones >>= \x -> if x == 1 then mzero else return x
```

回想我们对观察的约定，#raw("return v `mplus` m") 被看作给出结果 `v`。因而 `ones` 的结果是 `1`——第一个结果是 `1`，以后每一个结果也都是 `1`。至于 `main`，

```haskell
    main =
     ones >>= \x -> if x == 1 then mzero else return x
     === {- 展开 ones -}
     (return 1 `mplus` ones) >>= \x -> if x == 1 then mzero else return x
     === {- mplus 与 bind 的分配律 -}
     (return 1 >>= \x -> if x == 1 then mzero else return x)
      `mplus` (ones >>= \x -> if x == 1 then mzero else return x)
     === {- mplus 的第二项正是 main -}
     (return 1 >>= \x -> if x == 1 then mzero else return x) `mplus` main
     === {- 单子定律 -}
     mzero `mplus` main
     === {- 幺半群定律 -}
     main
```

兜了这么一圈等式重写，又回到了原处。显然，怎么重写也好不到哪里去：没法把 `main` 化成 #raw("return v `mplus` something") 的形式，也没法把它化成 `mzero`。这和直觉相符：`ones` 一个劲儿地送上 `1`，`main` 又一概拒收。

现在看看 `onestoo` 和程序 `maintoo`：

```haskell
    onestoo = ones `mplus` return 2
    maintoo = onestoo >>= \x -> if x == 1 then mzero else return x
```

如果 `mplus` 满足结合律，就能这样重写 `onestoo`：

```haskell
    onestoo = ones `mplus` return 2
     === {- 展开 ones -}
     (return 1 `mplus` ones) `mplus` return 2
     === {- 结合律 -}
     return 1 `mplus` (ones `mplus` return 2)
     ===
     return 1 `mplus` onestoo
```

没有别的定律可用，就得认为 `maintoo` 和 `main` 一样发散。这回结论和直觉相悖了。我们愿意把 #raw("m `mplus` return 2") 理解为一个非确定性选择，其中一个选项是 `2`。因而 `maintoo` 也就有机会给出这个结果。要是 `MonadPlus` 的用意在于表示非确定性、实现非确定性搜索，那搜索过程就该是完备的：只要 `maintoo` 有可能给出 `2`，就迟早应当找到这个 `2`。一个 `mplus` 满足结合律的 `MonadPlus` 实例，不可能实现完备的搜索过程，除非我们假定某种形式的交换律。

要从 `maintoo` 这个例子推出结果 `2`，就得为 `mplus` 添些定律，起码得有 #raw("m `mplus` return v === return v `mplus` m")。甚至可以干脆认为，对任意两个参数 `mplus` 都满足交换律。既交换又结合的 `mplus` 很合乎我们对非确定性选择的直觉。可是它和我们一直沿用的观察概念却有尖锐的冲突：我们说，#raw("return v `mplus` something") 应当被观察为给出结果 `v`。如果 `mplus` 交换，#raw("return 1 `mplus` return 2") 和 #raw("return 2 `mplus` return 1") 就应当相等，观察到的却分别是 `1` 和 `2`。把 `1` 和 `2` 当作同一个观察，怎么也说不过去。我们只好重新定义观察，把 #raw("return v `mplus` m") 看作这样一个程序：在某一次运行中，它#emph[可能]给出结果 `v`。程序也可能以别的结果告终。这样的观察概念虽说很直观，却太弱了，听起来活像惯常的免责条款：我们卖给您的程序兴许什么也不干。嗯，颇有点儿非确定性的味道。

把交换幺半群的定律当作一份宽泛得过了头的#emph[规约]，还是有道理的。规约预言了许许多多可能的答案，一个 `MonadPlus` 实现只要给出其中一个，就应当算是正确的。不过，得明说我们是这样理解的。为了不和通常所说的观察——程序实际上返回了什么——混淆，我们不该说 `MonadPlus` #emph[必须]满足结合律和交换律。程序 #raw("m1 `mplus` (m2 `mplus` m3)") 打印的结果仍可能同 #raw("(m1 `mplus` m2) `mplus` m3") 打印的不同。

那么，`MonadPlus` 到底该遵守哪些定律呢？这要看我们想拿定律做什么，想把程序的行为说得多精确。作为规约，可以把 `mplus` 看作满足结合律。那就也该让它满足交换律，否则它就不表示非确定性选择了。要是它满足交换律，就得大大削弱观察的概念。一般说来，规约本来就只是实际程序行为的一个近似。`MonadPlus` 的特别之处只在于，交换幺半群这份规约近似得也实在太粗了。下面列的 ICFP 2005 和 JFP 2011 论文描述了一个合情合理的替代方案——不满足结合律的 `mplus`，并举了许多用这样的单子作等式推理的例子。

JFP 2021 的论文 Not by Equations Alone 极其详尽地讨论了非确定性的定律，包括证明这些定律是同余。论文走的路与本文恰好相反。本文先假定定律，再推导一个使定律成立的观察函数。论文从给定的观察函数出发，检查哪些等式定律模这个观察成立。这样就看得出，对非确定性，各种常用的观察分别会引出哪些等式定律，以及要得到更丰富的等式理论得牺牲些什么。

=== 版本

当前版本为 2015 年 1 月

=== 参考文献

Ralf Hinze: Deriving Backtracking Monad Transformers. ICFP 2000

#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT - backtracking monad transformer with fair operations and pruning]

#link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[Purely Functional Lazy Non-deterministic Programming]

#link("https://okmij.org/ftp/Denotational.html#exteff")[Not by Equations Alone: Reasoning with Extensible Effects]，JFP 2021

== Monte Carlo 单子：“概率数”的算术

下面这篇文章讨论“模糊”的、带概率的数的一门（子）语言。用这门语言写出的算术表达式看起来和寻常的一样，只不过表达式中的变量指的是随机量。用户可以为每个随机量精确地指定概率分布曲线的形状。模糊数的算术表达式在物理学和统计学中时常出现。物理量往往没法用一个数来描述。由于测量误差，或是由于相应的物理过程本身的性质，它们是随机量。用模糊数的语言，我们可以让误差分析自动进行，并估计所得的分布。

问题比看起来要复杂。一个显而易见的解法是用分布函数表示模糊数。把操作符 `+` 推广一下，让它取两个分布函数作参数，给出和的分布函数。其余算术操作符和函数也相应地提升。正如 Jerzy Karczmarczuk 指出的，这个朴素的办法麻烦重重。例如，模糊数不能成为 Num 类的实例，因为当时 Num 类要求其成员也属于 Eq 类，而函数的比较一般是不可判定的。更直接的问题是，分布的算术远为复杂。分布不是线性的：和的分布是各加数分布的#emph[卷积]。除法尤其麻烦，特别是分母取零的概率不为零的时候。

下面这篇文章另辟蹊径。关键在于看出，我们无须“符号地”摆弄分布。我们用一个#emph[计算]表示一个随机变量。把这个计算执行一遍，就产生一个数。反复执行许多遍，就产生许多数——它的分布的一个样本。我们可以把标准的算术操作符和函数（包括比较）提升到这样的计算上来，写出以这些随机计算为运算对象、看起来和平常一样的算术表达式。然后把所得的表达式执行许多遍，就得到结果量的一个样本分布。凭这个样本，我们可以估计结果量的数学期望、方差以及其他各阶矩。因而我们的方法是用 Monte Carlo 法估计一个复杂的分布。

举例来说，我们计算 `sqrt( (Lw - 1/Cw)^2 + R^2)` 的均值和方差。这是一个电路的阻抗，电感为正态随机变量（均值 100，方差 1），频率在 10 到 20 kHz 之间均匀分布。电阻也均匀分布，在 10 到 50 千欧之间，电容则服从正态随机变量取平方根所得的分布。（最后这一点纯粹是为了让例子更有趣些。）

在随后一篇总结性的文章里，Jerzy Karczmarczuk 设计了一种与此互补的方法，用正态分布的线性组合去逼近一个分布。正态分布的算术，我们已经很熟悉了。

=== 版本

当前版本为 1.1，2001 年 10 月 31 日

=== 参考文献

#link("https://okmij.org/ftp/Haskell/random-var-monad.txt")[`random-var-monad.txt`]（6K） \
Re: Non-local arithmetic. \
带源代码和例子的文章，2001 年 10 月 31 日星期三 17:48:33 -0800 贴在新闻组 comp.lang.functional 上。

#link("https://okmij.org/ftp/kakuritu/index.html")[HANSEI]：用于概率模型与（嵌套）推断的嵌入式领域专用语言

== 怎样证明单子定律

引入一个新单子，光定义一个类型构造子和 `bind`、`return` 两个操作是不够的。还得证明三条单子定律：`return` 是 `bind` 的左单位和右单位，`bind` 满足结合律。证明结合律就没那么直截了当了。

下面这篇文章演示了怎样为一个特定的 Error 单子证明结合律。Filinski 的“星号”记法和一种不用变量的结合律表述，帮了相当大的忙。

=== 版本

当前版本为 1.1，2003 年 9 月 2 日

=== 参考文献

#link("https://okmij.org/ftp/Computation/proving-monad-laws.txt")[`proving-monad-laws.txt`]（4K） \
带有完整证明的文章。最初以 Re: proving the monad laws 为题，于 2003 年 9 月 2 日星期二 19:26:39 -0700（PDT）贴在 Haskell 邮件列表上。

== 单子的反射与具体化

一篇短文，谈 Andrzej Filinski 的论文 Representing Monads（POPL 1994），讨论怎样借助单子式效应的反射与具体化来解释 `bind` 操作符。

=== 版本

当前版本为 1.1，2003 年 8 月 26 日

=== 参考文献

#link("https://okmij.org/ftp/Computation/monadic-reflection.txt")[`monadic-reflection.txt`]（3K） \
文章最初以 Re: monads and reflection \[was: overloading\] 为题，于 2003 年 8 月 26 日星期二 12:00:45 -0700 贴在新闻组 comp.lang.scheme 上。

#link("https://okmij.org/ftp/Scheme/misc.html#multiple-value-effect")[Scheme's multiple values as an effect] \
另一处对单子的反射与具体化的讨论

== 依次编号的单子

我们想造一些树，每个节点都标上一个互不相同的整数。最好在构造每个项／节点时就把它的编号和它关联起来。正如原来发问的人所说：“要这样做，有一个显而易见的办法，就是备下一批状态，一路传下去，每个函数都得接着。不过这似乎相当烦琐。”

有没有纯函数式而又漂亮的解法呢？这篇文章提出了一种。它借助单子，把给每个节点标上唯一编号的计数器实实在在地藏了起来。如今造一棵带编号的树，看起来就和造一棵不带编号的树一样简单。计数器变量藏得严严实实。可它又确实在那里，不声不响地贯穿着所有的计算。

=== 版本

当前版本为 1.1，2001 年 10 月 9 日

=== 参考文献

#link("https://okmij.org/ftp/Haskell/numbered-monad.txt")[`numbered-monad.txt`]（4K） \
带源代码的文章。最初以 Re: How to do this functionally? 为题，于 2001 年 10 月 9 日星期二 22:42:03 -0700 贴在新闻组 comp.lang.functional 上。 \
讨论串中还给出了用 GHC 的 State 单子实现这个依次编号的单子的办法。
