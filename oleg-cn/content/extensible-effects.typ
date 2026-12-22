#import "../common.typ": *

= 可扩展效应：单子变换器的替代方案 <oleg-extensible-effects>

#note[原文：#link("https://okmij.org/ftp/Haskell/extensible/index.html")[Extensible Effects: an alternative to Monad Transformers]，作者最后更新于 2021 年 12 月 30 日。]

#note[相关文章：#link("https://okmij.org/ftp/Haskell/extensible/tutorial.html")[Extensible Effects: understanding them, implementing them, using them]——教程；#link("https://okmij.org/ftp/Denotational.html#exteff")[Not by Equations Alone: Reasoning with Extensible Effects]；#link("https://okmij.org/ftp/Haskell/extensible/extensible-a-la-carte.html")[Effects à la Carte]；#link("https://okmij.org/ftp/Computation/free-monad.html")[Free and Freer Monads]（已收入本文集）；本文集所收的《产生效应》。]

我们描述 Cartwright 和 Felleisen 处理效应的模块化、可组合的方法，讨论其扩展，并给出它在 Haskell 中的实现。用 Cartwright 和 Felleisen 自己的话说，其主要思想是：

- “效应最容易理解为子表达式与一个管理程序全局资源的中央机构之间的交互。”
- “效应可以看作发给中央机构的一条消息，外加足以恢复被挂起的计算的信息。”

我们用效应封装和类型扩展了这一方法。其结果是一个灵活的效应处理框架，它涵盖了单子变换器，并克服了它们的局限。得益于 Freer 单子构造，以及把 continuation 表示为高效的序列结构，可扩展效应即使在单子栈相对较短时也有良好的性能，而在单子栈较长时，其性能在算法上优于单子变换器。

设计程序时，我们应当首先考虑想要达到什么效应，而不是用哪个单子变换器。不要一上来就用 `StateT` 之类，而应当确定我们希望对世界及其资源施加什么样的变换。形式地写出来，这一变换常常就是一个效应 handler。我们的框架正是围绕这样的 handler 设计的，它鼓励为程序片段定制效应并组合它们。

== 引言

我们设计并实现了一个库，它解决了一个由来已久的问题：在不对效应之间的交互施加限制（如静态的次序）的前提下组合效应。效应产生于客户端与效应 handler（解释器）之间的交互；交互可以在整个程序中变化，并动态地适应执行条件。依赖于单子变换器的现有代码，只需少量修改就能与我们的库一起使用，并在单子栈较长时获得效率上的提升。此外，我们的库表达力更强，能支持一些实用的惯用法，而它们用单子变换器来写要么效率低下，要么极其累赘。

我们用来替代单子变换器栈的，是单一的单子，它用于客户端与其 handler 之间类似协程的通信。它的类型反映了可能的请求，即计算可能的效应。为了支持任意的效应及其组合，请求是一个可扩展并类型的值，这种并类型允许添加、特别是还允许减去加项（summand）。可能请求的并的扩展，以及在处理时的收缩，都反映在它的类型中，从而为 Haskell 提供了一个类型与效应系统。这个库是轻量级的，它把可扩展的异常处理推广到其他效应，并在类型中准确地跟踪它们。

在后续的论文中，我们对上述可扩展效应作了理性重构：它是种种让带效应计算得以组合的努力汇合而成的结果。随着越来越多的样板代码被抽象掉，自由单子、继而可扩展效应，便从带效应计算的直截了当的项表示中浮现出来。这一推广过程进而导出了 freer 单子，它的构造不需要 Functor 约束。freer 单子中暴露出来的 continuation 于是可以表示为一种高效的类型对齐（type-aligned）数据结构。最终的结果是一个在算法上高效的可扩展效应库，它不仅更易于理解，而且比早先的实现更快。

作为新库的演示，我们展示三个简单得出人意料的应用：带承诺选择的非确定性（LogicT）、在有其他效应的情况下捕获 IO 异常，以及借助单子区域半自动地管理文件句柄和其他资源。

我们大量使用并提倡一种新的“惰性”，它是左 Kan 扩张的基础：不去执行一个操作，而是保留它的运算对象，假装它已经做完了。

我们的雄心是让 `Eff` 成为 Haskell 中唯一的单子。程序员不再定义新的单子，而是定义新的效应，即效应解释器。

与 Amr Sabry、Cameron Swords 和 Hiromi Ishii 合作完成。

当前版本为 2015 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/more.pdf")[`more.pdf`]（291K） \
Freer Monads, More Extensible Effects \
发表于 Proceedings of the 2015 ACM SIGPLAN symposium on Haskell, pp. 94-105. Vancouver, BC, Canada. September 3-4, 2015 #link("http://doi.org/10.1145/2804302.2804319")[doi:10.1145/2804302.2804319] \
2015 年 9 月 4 日在 Haskell Symposium 2015 上的报告集中讲论文的第一部分，即教学性的部分：推导和理解可扩展效应的单子。报告有录像，应当可以在 YouTube 上找到。

#link("https://okmij.org/ftp/Haskell/extensible/exteff.pdf")[`exteff.pdf`]（286K） \
Extensible Effects: An Alternative to Monad Transformers \
发表于 Proceedings of the 2013 ACM SIGPLAN symposium on Haskell, pp. 59-70. Boston, MA, USA. September 23-24, 2013 #link("http://doi.org/10.1145/2503778.2503791")[doi:10.1145/2503778.2503791]

#link("https://okmij.org/ftp/Haskell/extensible/talk.pdf")[`talk.pdf`]（231K） \
2013 年 9 月 23 日在波士顿 Haskell Symposium 2013 上所作报告的带注释的幻灯片

#link("https://okmij.org/ftp/Haskell/extensible/Eff1.hs")[`Eff1.hs`]（39K） \
#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion51.hs")[`OpenUnion51.hs`]（5K） \
#link("https://okmij.org/ftp/Haskell/extensible/FTCQueue1.hs")[`FTCQueue1.hs`]（2K） \
可扩展效应的完整、自足的实现 \
文件 `Eff1.hs`（它导入一个开放并的实现）定义并实现了可扩展效应的 API：作为可扩展效应的 `EFF` 单子。它还实现了标准的单子效应，如异常、状态和非确定性。文件中有许多例子和测试代码。2015 年 12 月的版本引入了若干特化 RULE 和内联指令，显著地提高了性能。

为每种效应定义一个新的类（如 `MonadState`）是可以的，但完全不必要。在单子变换器中，每种效应一个类，是为了隐藏单子变换器栈中各变换器层的次序。效应库本身就把实现细节抽象掉了。拐杖——额外的类——就变得不必要了。

出于教学的目的，我们还演示了把 State 效应实现为现有的、但以不同方式解释的 Reader 效应和 Writer 效应的组合。效应的意义确实就是它的解释。

#link("https://okmij.org/ftp/Haskell/extensible/EffDynCatch.hs")[`EffDynCatch.hs`]（5K） \
在有其他效应的情况下捕获动态异常和异步异常——MonadCatchIO 问题的解决方案。这段代码配合论文第 6 节。

#link("https://okmij.org/ftp/Haskell/extensible/EffRegion.hs")[`EffRegion.hs`]（11K） \
#link("https://okmij.org/ftp/Haskell/extensible/EffRegionTest.hs")[`EffRegionTest.hs`]（10K） \
借助可扩展效应实现的单子区域：配合论文第 7 节的代码。测试代码与最初的 Monad Regions 实现的测试代码基本相同。

#link("https://okmij.org/ftp/Haskell/extensible/Benchmarks.hs")[`Benchmarks.hs`]（21K） \
#link("https://okmij.org/ftp/Haskell/extensible/Bench_nondet.hs")[`Bench_nondet.hs`]（13K） \
几个微基准测试

#link("https://okmij.org/ftp/Haskell/extensible/Eff.hs")[`Eff.hs`]（30K） \
最初（2013 年）实现的代码，现已过时

#link("https://okmij.org/ftp/Haskell/extensible/Reader00.hs")[`Reader00.hs`]（3K） \
#link("https://okmij.org/ftp/Haskell/extensible/Reader0.hs")[`Reader0.hs`]（4K） \
热身的例子：把单个 `Reader` 效应看作与一个机构的交互。这是 2013 年论文第 3.1 节的代码。`Reader00.hs` 描述单个 `Reader Int` 效应；另一个文件推广到环境类型任意的环境单子。

#link("https://okmij.org/ftp/Haskell/extensible/ExtMTL.hs")[`ExtMTL.hs`]（9K） \
`Eff.hs` 的一个变体，模拟 MTL 的单子变换器类。可扩展效应的框架确实能定义 `MonadError`、`MonadReader`、`MonadState` 等的实例。这些实例在用户代码中需要的标注更少；另一方面，它们不那么一般，强制规定某一特定种类的效应只能有一层。

== 单子变换器的局限

单子变换器的表达力严格弱于可扩展效应。

单子变换器已成为 Haskell 不可或缺的一部分，相关的教程很多。变换器的缺点却很少有人提及。《Real World Haskell》第 18 章是一个难得的例外，它指出了每一层单子变换器带来的开销、偶尔需要的笨拙的显式提升（lifting），以及构建单子变换器库的困难：添加一个新的变换器时，必须显式地规定“提升”，即它与所有其他变换器的交互。可惜，单子变换器最大的缺点几乎根本没有被提到。

单子变换器有一个#emph[固有的]局限：它们强制规定效应层的静态次序，因而效应之间的交互也是静态固定的。有些具有实际意义的计算需要效应交错进行。《Delimited Dynamic Binding》（ICFP 2006）最早提出了这一点。《Extensible Effects》论文用新的例子扩展了这一讨论。其第 5 节描述了一些简单而常见的程序设计模式，由于效应层的静态次序不够灵活，它们对单子变换器来说尤其成问题。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/transf.hs")[`transf.hs`]（10K） \
单子变换器表达力有限的两个例子：论文第 5 节的完整代码

Bryan O'Sullivan, Don Stewart, and John Goerzen: Real World Haskell \
Chapter 18. Monad transformers \
#link("http://book.realworldhaskell.org/read/monad-transformers.html#id6594")

== 开放并

可扩展效应，以及可扩展解释器（Liang 等人的《Monad Transformers and Modular Interpreters》，以及后来 Swierstra 的《Data types à la carte》），都依赖于有类型的开放并（open union），即开放的、以类型为索引的余积。开放并以多态变体之名成为 OCaml 的一部分，并且被证明是很受欢迎的特性。它们的用途之一同样是可扩展解释器。也许是时候让 Haskell 像 OCaml 那样支持有类型的开放并了。我们描述所希望的接口、它实际的和可能的实现，以及整个设计空间。我们以可扩展效应作为贯穿始终的例子，部分是为了说明一个很少有人考虑、却常常至关重要的函数——正交分解——的必要性。

开放并早期一个令人信服的用例是可扩展异常，它们成为 Haskell 的一部分已有多年（Simon Marlow，Haskell Workshop 2006）。为了允许抛出任意多种类型的异常，被抛出的异常值是一个开放并（见 `Control.Exception` 中的 `SomeException`）。抛出异常就是把某个特定的异常值放入——注入——开放并。处理异常时则做投影：检查被抛出的异常是否属于某个特定的所需类型。（可扩展效应以同样的方式运作；此外还支持恢复“异常”。）因此，开放并的核心是：它应当让我们能把任意类型的值#emph[注入]并中，并能从并中#emph[投影]出某个类型，也就是查明并值先前是否是以某个特定类型注入的。这些操作在 OOP 中是人们熟悉的向下转换和向上转换。

异常的开放并类型 `SomeException`（或 ML 中类似的 `exn`）没有给出可能的加项的任何信息——也就是说，并中可能有哪些特定的异常类型。因此，无论 Haskell 还是 ML，都无法确保一个程序处理了它执行期间可能抛出的所有异常。

要做得更好，开放并的类型应当标注上#emph[可能加项的集合]。注入函数会把被注入值的类型加入并类型中，除非它已经在那里了。类型向来如此：开放并的类型只是其中所含值的类型的近似。考虑最简单的并 `Either Int Bool`：在运行时，并值要么是一个 `Int`，要么是一个 `Bool`。并类型是一个近似：一般来说，我们无法在编译时确定存放在并中的值的具体类型。但我们可以确定这个类型不是 `String`，因此试图从 `Either Int Bool` 并中投影出一个 `String` 值是编译时错误。这样带类型标注的并称为以类型为索引的余积。

人们熟悉的数据类型 `(Either a b)` 是有类型并的最简单的例子，但它不可扩展。构造子 `Left` 和 `Right` 是注入，投影则通过模式匹配来实现：

```haskell
        prj1:: Either a b -> Maybe a
        prj1 (Left x) = Just x
        prj1 _        = Nothing
```

类型检查器不允许我们把 `a` 和 `b` 以外类型的值注入 `Either a b`，从而把注入限制在参与并的那些值上。我们只能在类型 `a` 和 `b` 上做投影——`Either a b` 恰好是两个类型的并，因而不可扩展。不仅如此，它也不是抽象的：我们必须知道并的确切结构，才能选择正确的注入，`Left` 或 `Right`。类型 `Either Int Bool` 与 `Either Bool Int` 不同，尽管从道理上说它们是同一个并。

吸取 `Either` 的这些缺点，我们得到开放并的如下接口：

```haskell
        data Union (r :: [*]) -- 抽象的

        type family Member (t :: *) (r :: [*]) :: Constraint

        inj :: Member t r => t -> Union r
        prj :: Member t r => Union r -> Maybe t
        decomp :: Union (t ': r) -> Either (Union r) t
```

并类型 `Union r` 带有标记 `r`，它本意是加项的集合。由于缺少类型层的集合，它实现为一个种类为 `[*]` 的类型层列表。注入 `inj` 和投影 `prj` 确保要注入或投影的类型 `t` 必须是集合 `r` 的成员，这由类型层函数 `Member t r` 来判定。函数 `decomp` 做正交分解。它检查作为参数给出的并值是否是类型 `t` 的值。如果是，就以 `Right t` 的形式返回这个值。否则，我们就得知所收到的并值实际上并不包含类型 `t` 的值。于是返回这个并，并调整它的类型，使之不再含有 `t`。因此，函数 `decomp` 把开放并分解为两个正交的“空间”：一个含有类型 `t`，另一个不含。这个收缩开放并类型的分解操作，是我们的接口与以往的设计（Liang 等人 1995，Swierstra 2008，OCaml 的多态变体）的关键区别。正是这个用来“减去”已处理的异常或效应的分解操作，保证了所有的效应都得到处理。约束 `Member t r` 可以看作一方面是 `inj` 和 `prj`、另一方面是 `decomp` 之间的接口：对类型 `t` 的每一次注入或投影，都应当有一个针对类型 `t` 的 `decomp` 操作。

开放并的这一基本接口有好几种变体和实现。其中之一是 `OpenUnion1`，见 Haskell 2013 的可扩展效应论文。它基本上就是 2004 年发表的 HList 论文完整版附录 C 中描述的那个。在可扩展效应所用的版本中，开放并的加项的种类是 `* -> *` 而不是 `*`。这个实现用 `Dynamic` 作为开放并。因此，所有操作都只需常量时间——这一点与 OCaml 的多态变体相同，而与 Liang 等人 1995 年和 Swierstra 2008 年所用的开放并不同。

人们也许会注意到上面的接口有点不对称。函数 `inj` 和 `prj` 真正把开放并的索引 `r` 当作类型的#emph[集合]来对待。这两个操作断言要注入或投影的类型 `t` 是集合的成员，而不规定 `t` 究竟出现在 `r` 的具体表示中的什么位置。另一方面，`decomp` 规定类型 `t` 必须位于表示加项类型集合的那个列表的头部。这并不令人满意，尽管到目前为止它还没有给可扩展效应造成问题。如果真的出了问题，可以用一个很容易定义的转换函数来解决，其类型为 `conv :: SameSet r r' => Union r -> Union r'`，它类似于一个标注。这个问题的其他解决方案（例如基于约束种类的方案）要重量级得多，需要多得多的标注。也许隐式参数能有所帮助：

```haskell
        e1 = if ?x then ?y else (0::Int)
        -- 推断出：e1 :: (?x::Bool, ?y::Int) => Int

        f :: ((?x::Bool) => r) -> r             -- 必须显式给出签名
        f x = let ?x = True in x

        t1 = f e1
        -- 推断出：t1 :: (?y::Int) => Int
```

`t1` 推断出的类型中不再含有约束 `?x::Bool`，它就这样被减去了。“减法函数” `f`，即 handler，其类型只提到被去掉的约束，对其他约束、乃至是否还有其他约束都只字不提。绑定一个隐式参数会构建字典，并使约束消失。人们会希望真正的约束也能这样。

人们也许会注意到，开放并的接口，特别是函数 `decomp`，并不检查加项集合 `r` 中是否有重复。这项检查加起来轻而易举——事实上，HList 中以类型为索引的余积的实现就有这样的检查，因而实现的是真正的并，而不是不交并。就可扩展效应而言，重复是无害的，它让我们能嵌套同一类型的效应 handler。动态上最近的 handler 胜出——这看来是合适的：想想定界控制中的 reset。`Eff.hs` 中甚至有一个嵌套 handler 的测试用例。

`OpenUnion1` 这一实现引起了很大的争议，常常使关于可扩展效应的讨论偏离正题，而可扩展效应本可以与任何开放并实现一起工作。`OpenUnion1` 虽然提供常量时间的操作，却依赖于 `Dynamic`，这就要求在可扩展效应中处处都带上 `Typeable` 约束。虽然除少数例外，这只是个小小的烦恼，但终究是个烦恼。`OpenUnion1` 所用的 `OverlappingInstances` 扩展也受到反对，尽管理由并不充分，因为这一扩展不会从开放并的实现泄漏到其余的代码中。为了回应这些担忧，我们开发了 `OpenUnion41`。它与 `OpenUnion1` 的接口相同，但既不用 `Typeable`，也不用 `OverlappingInstances`。它依赖于 GADT 和封闭类型族。可惜，在最坏情况下，它的操作所需的时间与并中加项的个数成正比。最近的 `OpenUnion5` 实现又恢复了常量时间的并操作。它实现的是“强和”（strong sum）：有限类型全集上的、不隐藏所含值的类型的存在类型。

这样，我们看到了有类型开放并的设计空间以及几个示例实现。但愿更多的经验能帮助我们选出最优的实现，并把它引入 Haskell。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion5.hs")[`OpenUnion5.hs`]（4K） \
#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion51.hs")[`OpenUnion51.hs`]（5K） \
开放并的最新实现，操作只需常量时间，而且不用 `Typeable`。它依赖于这样一个事实：类型参数 `r`，即可能的加项类型的列表，实际上是一个类型全集。该列表中的整数下标很适合作为被索引类型在值层面上的表示。`OpenUnion5` 依赖于封闭类型族，而 `OpenUnion51` 使用重叠实例。后者甚至能对非 ground 的类型做出解析，而封闭类型族要受到严格的分离性（apartness）条件的约束。

#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion41.hs")[`OpenUnion41.hs`]（4K） \
开放并的另一种实现，既不用 `Typeable`，也不用重叠实例。不用 `Typeable` 的代价是注入和投影不再是常量时间。不过，更常用的分解只需很短的常量时间。这个实现的接口与其他实现完全相同，可以在任何可扩展效应代码中直接替换 `OpenUnion1` 之类更有争议的实现。

#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion1.hs")[`OpenUnion1.hs`]（3K） \
论文中所用的开放并代码。它与 HList 论文中的实现很接近。它依赖于 Typeable，并借助仅限于该模块的重叠实例扩展来模拟封闭类型族。

#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion2.hs")[`OpenUnion2.hs`]（3K） \
不用任何重叠实例、直接使用封闭类型族的开放并版本。

#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion3.hs")[`OpenUnion3.hs`]（3K） \
另一种在某种程度上对偶的实现，依赖于全称类型而不是存在类型

#link("https://okmij.org/ftp/Haskell/extensible/TList.hs")[`TList.hs`]（2K） \
开放并的旧实现，#emph[不用]重叠实例，也不用 Typeable

== 参数化的可扩展效应与会话类型

参数化单子超越了单子，它让我们能表示类型状态（type-state）。计算所执行的一个效应，可能会改变它此后允许执行的效应的集合。我们描述如何“加上”和“减去”这样的类型状态效应——这件事起初看来直截了当，后来看来不可能，最终发现是可以做到的。参数化单子常用来实现会话类型。我们指出，可扩展的类型状态效应本身就是会话类型的一种形式——特别是内部选择的会话类型。

值的类型决定了可以对它施行的操作的集合。这个集合还可能受到计算状态的进一步限制：例如，打开的文件句柄和关闭的文件句柄虽然类型相同，可以对它们施行的有意义的操作的集合却大不相同。#emph[类型状态]是对类型概念的精化，用来刻画这样的限制。近来颇受关注的会话类型，就是类型状态的一种体现。单子表示有状态的计算，而类型状态需要#emph[参数化单子]，作为穷人的子结构类型系统。跟踪类型状态似乎需要相当高级的类型（与效应）系统，特别是模态或子结构类型系统。这些高级类型系统在主流的 Haskell 中一个都没有。

单子变换器——以及近来的代数效应、可扩展效应和其他“效应”——让我们能在同一个程序中组合独立开发的单子计算，每个计算都有自己的副作用。这些效应可能需要以受控的方式交互。类似地组合参数化单子的问题至今尚未得到解决。我们将从几次失败的尝试中看到，这个问题并不简单。最终，我们沿着可扩展效应的思路给出解决方案。推断出的类型奇妙地像会话类型。

为清楚起见，这篇摘要使用一个相当具体的例子：两个可变单元。推广到其他效应和真正开放的并，以及各种优化，都是可以做到的，也已经有过描述。我们略去它们，以便以最纯粹、最朴素的形式展示问题及其解决方案。

组合单子计算的种种方法，似乎应当可以直截了当地推广到类型状态（参数化单子）。结果并非如此。事后看来，绊脚石很容易看清。考虑两个带不同效应的表达式 `m1` 和 `m2`，我们希望在同一个程序中组合它们。最能说明问题的是下面的组合：

```haskell
        m12 = if test then m1 else m2
```

其中 `test :: Bool` 是某个判定过程。显然，`m12` 执行的是进程演算中所谓的#emph[内部选择]。效应可以看作与上下文的交互（通信）。因此，表达式 `m12` 可以依据一个内部的决定，像 `m1` 那样交互，或者像 `m2` 那样交互。

表达式的类型应当描述它#emph[可能]（潜在地）进行哪些交互。因此，`m12` 的类型应当表示 `m1` 与 `m2` 的效应的并。在可扩展效应的框架中，`m1` 的类型是 `Eff r1 a`，`m2` 的类型是 `Eff r2 a`；那么 `m12` 的类型基本上就是 `Eff (union r1 r2) a`。难怪开放并的实现是任何可扩展效应库的关键部分。

`Eff r a` 是一个普通的单子，`r` 可以看作一个退化的会话类型：例如，计算 `m :: Eff [Read Int, Write String] Bool` 表明，`m` 如果终止，就产生一个布尔值，并且可以发出 `Read Int` 或 `Write String` 请求——次数不定，次序任意。类型状态则加以约束：例如，一个类型状态计算可以要求任何 `Write String` 请求之前都必须先有一个 `Read Int` 请求。普通的单子无法表达这样的计算，参数化单子则可以：`m1 :: EffP [Read Int] [Write String] Bool` 表明计算 `m1` 可以发出一个 `Read Int` 请求。如果它真的发出了，那么#emph[此后]它可以发出一个 `Write String` 请求（或者产生一个值）。假设 `m2` 的类型是 `EffP [Writer String] [Read Int] Bool`——它可以发出一个 `Write String` 请求，此后再发出 `Read Int`。

如果像贯穿始终的例子那样，把 `m1` 和 `m2` 组合成 `m12`，那么 `m12` 的类型是什么？它应当是 `EffP [Read Int, Write String] ?? Bool` 之类的东西——表明这个计算可以做 `Read Int` 或 `Write String`。但此后的类型状态是什么呢？如果 `m12` #emph[实际上]作了第一种选择，那它就应当是 `Write String`，否则就是 `Read Int`。看来我们需要依赖和！把可扩展效应推广到参数化单子，起初看来直截了当，却出乎意料地陷入了这一困境。

当前版本为 2016 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/param-eff.pdf")[`param-eff.pdf`]（158K） \
扩展摘要，发表于 Proceedings of the 1st International Workshop on Type-Driven Development (TyDe 2016), pp. 41-42. Nara, Japan. September 18, 2016 #link("http://doi.org/10.1145/2976022.2976034")[doi:10.1145/2976022.2976034]

#link("https://okmij.org/ftp/Haskell/extensible/ParamEff1.hs")[`ParamEff1.hs`]（12K） \
配套的完整源代码

== 借助可扩展效应实现通用交叉

我们给出通用交叉（crossover）——在两个代数数据结构之间交换片段。我们的“外科手术”库能在任意位置切开一个结构并嫁接上新的分支，它支持多种交叉，例如来自三个亲本的交叉。这个库展示了可扩展效应：定义一个新的效应（了解 SYB 的协程），并把它与两个标准效应——状态和非确定性——组合起来。

在遗传学中，交叉是在同一“类型”（或者说同源）的两条染色体之间交换片段。遗传算法借用这一术语，指在两个表示优化参数集合的结构之间交换片段。这些数据结构也称为染色体，参数或者说特征也称为基因。下面是一个例子，两条染色体是整数列表（我们用显式的 `(::)` 和 `[]` 记法书写）。

```
        1  ::  2 ::  3  :: []
        10 :: 20 :: []
```

首先把每个列表切成两段

```
        1  ::  2 ::  _      and    3 :: []
        10 ::  _            and   20 :: []
```

其中 `_` 代表洞，它留在被切掉的分支原来的位置上。然后交换分支，把从一个列表切下的分支嫁接到另一个列表的洞里。

```
        1  ::  2 ::  20 :: []
        10 ::  3 :: []
```

第二个例子

```
        1  ::  _ ::  3  :: []   and    2
        _ :: 20 :: []           and   10
```

切下的是叶子：从第一个列表切下 `2`，从第二个列表切下叶子 `10`。交换之后得到

```
        1  :: 10 ::  3 :: []
        2  :: 20 :: []
```

并非每一次切割都能产生可交换的分支：例如，第一个列表的叶子 `1` 与第二个列表的分支 `3::[]` 不能互换，因为它们的类型不相容。我们刚才展示的是所谓的切割–拼接交叉（cut-and-splice crossover）。其他变体（两条染色体用同一个切点，用两个切点，等等）也很容易用我们的库写出来。

我们的代码实现了上述切割和嫁接的手术。首先，我们用 Scrap-your-boilerplate 泛型程序设计库（SYB）编写带分支替换的通用遍历。其次，我们对这个遍历求导，得到在任意位置切下一个分支的过程。最后，把从两个数据结构上切下的分支互换、嫁接回去，就得到了交叉。分支的类型必须匹配，但整个结构的类型可以不同。我们需要效应：协程效应用于对遍历求导，非确定性用于选择切割的位置。我们还需要状态，来记录对一个结构所做切割的次数。

最有意思的部分是遍历及其求导。具有下面签名的遍历函数接收一个数据结构，以及一个能检查某个分支、并可能替换它的函数。

```haskell
        newtype Updates = Updates Int  -- 更新计数
        traverse :: Member (State Updates) r =>
              (forall a. (Data a) => a -> Eff r a) ->
              (forall a. (Data a) => a -> Eff r a)
```

在替换的情形下，那个函数应当递增更新计数，这个计数由对所有分支的遍历共享。计数超过某个阈值时，遍历就终止。`traverse` 本身是对 SYB 的 `gfoldl` 的一层包装，它统计对各分支的更新。

```haskell
        traverse f = check_done $ \x -> f x >>= check_done traverse_children
         where
         threshold = 1
         check_done go x = get >>= \case
           Updates n | n >= threshold -> return x
           _                          -> go x
         traverse_children = gfoldl traverse_child return
         traverse_child builda x = liftM2 ($) builda (traverse f x)
```

要对遍历求导——在遇到的每个分支处挂起遍历——我们需要一个协程效应。各个分支的类型可能不同：例如，遍历整数列表时会遇到类型为 `Int` 和 `[Int]` 的分支。因此需要一个定制的协程效应，它把分支的类型抽象掉，并确保分支支持 `Data` 接口。

```haskell
        data YieldD v = forall a. Data a => YieldD a (Maybe a -> v)
        yieldD :: (Data a, Member (State Updates) r, Member YieldD r) =>
                  a -> Eff r a
        yieldD x = send (inj . YieldD x) >>= \case
                    Nothing -> return x
                    Just x  -> modify (\ (Updates n) -> Updates (n+1)) >> return x
```

请求 `YieldD` 把一个值发送给它的效应 handler，然后等待被恢复，恢复时可能带回一个新值；这时先递增更新计数，新值再成为 `yieldD x` 的结果。如果挂起恢复时没有新值，`yieldD x` 就直接返回 `x`。请求 `YieldD` 很容易变成对一个被切下分支的结构的描述。类型为 `a`、带一个类型为 `b` 的洞的结构，表示为函数 `Maybe b -> (Eff r (Cut r a))`，它等待一个用来填洞的值，然后产生一个新的 `Cut`：

```haskell
        data Cut r a = CDone a | Cut (YieldD (Eff r (Cut r a)))
```

要对 `traverse` 求导，只需把它应用于 `yieldD`，得到

```haskell
        traverse_diff :: Data a => a -> Eff r (Cut r (a,Updates))
```

下一步是在随机的位置切开一个数据结构，这也很容易：从整个遍历过程中遇到的众多切点里非确定地选一个即可。

```haskell
        random_walk :: (Member Choose r, Data a) => a -> Eff r (Cut r (a,Updates))
        random_walk a = traverse_diff a >>= check
          where
            check y@CDone{}            = return y
            check y@(Cut (YieldD x k)) = return y `mplus` (k Nothing >>= check)
```

最后，`crossover` 在两个数据结构上各自非确定地选一个位置切开，并交换切下的分支，前提是分支的类型合适。

```haskell
        crossover :: (Member Choose r, Data a, Data b) => a -> b -> Eff r (a,b)
        crossover x y = do
          tx <- random_walk x
          ty <- random_walk y
          case (tx,ty) of
            (Cut (YieldD x kx), Cut (YieldD y ky)) | Just x' <- cast x, Just y' <- cast y -> do
              (xnew,_) <- zip_up =<< kx (Just y')
              (ynew,_) <- zip_up =<< ky (Just x')
              return (xnew,ynew)
            _ -> mzero
```

举个例子，把 `[1,2,3]` 与 `Just 10` 交叉，得到三种可能的结果：`([10,2,3],Just 1)`、`([1,10,3],Just 2)` 和 `([1,2,10],Just 3)`。交叉 `[1,2,3]` 和 `[10,20]` 有 18 种可能的方式，包括前面描述的两种情形。代码中还有更多的例子，包括两棵树之间的交叉。

我们给出了一个在两个任意的代数数据结构之间做通用交叉的库。这个库是可扩展效应的一个展示，它表明为给定问题定义定制的效应、并把它与标准效应一起使用是多么容易。我们免去了单子变换器中典型的那种恼人的提升。抛出和处理效应，就像在 ML 或其他不纯的语言中使用带副作用的操作一样简单。但与 ML 不同的是，函数的效应可以从它的类型中看出来，而且类型检查器会监督所有的效应最终都得到处理。

当前版本为 2014 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/Crossover.hs")[`Crossover.hs`]（6K） \
库的源代码，含许多交叉的例子

== 惰性状态

有人声称，惰性状态、反向状态以及类似的关键地依赖于惰性的效应，是可扩展效应——乃至一般的类自由单子——所无法企及的。事实证明，惰性状态很微妙，就连人们熟悉的单子变换器库（MTL）也不能完全掌握它。随后我们将表明，可扩展效应不仅能表示惰性状态计算和反向状态计算，还能更进一步。

惰性状态最好通过一个令人愉快的谜题般的例子来理解，它是 Albert Y.C. Lai 设计、经 Edward Kmett 推广开来的。在 MTL 中，它是这样写的：

```haskell
        lzs = do
          lzs
          modify ((1::Int):)
```

人们也许纳闷，这样的左递归能得出什么结果。在严格语言中，肯定什么也得不出：`lzs` 会一直循环。要看看在 Haskell 中能得到什么，我们来看它的类型：`lzs :: Monad m => StateT [Int] m ()`。这是一个以整数列表为状态的计算。设 `s` 是 `lzs` 的最终状态。这个计算首先调用自身；按照假设，返回时状态将是 `s`；然后在状态前面加上 `1` 来修改它。于是得到方程 `s = 1:s`，它在 Haskell 中的解是由 1 组成的无穷序列。检验一下：

```haskell
        *Main> take 5 . snd $ runState lzs undefined
        [1,1,1,1,1]
```

`lzs` 确实结束于状态 `[1,1,..]`。

MTL 和可扩展效应一样，其动机也是希望组合和扩展带效应的计算。从推断出的类型 `lzs :: Monad m => StateT [Int] m ()` 来看，`lzs` 确实是可扩展的：它是建立在任意带效应的 `m` 之上的状态计算。我们把 `m` 取为 Error 单子。`lzs` 本身虽然不抛出异常，却可以作为一个会抛出异常的更大程序的一部分来使用。

```haskell
        lzseRun :: Either String ((), [Int])
        lzseRun = runIdentity $ runErrorT $ runStateT lzs undefined
```

可惜，`lzseRun` 陷入了无穷循环。再说一遍，`lzs` 本身原封未动，并没有用到底层的 Error 单子。然而这个单子却彻底改变了 `lzs` 的行为。（我们将会看到，可扩展效应能做得更好。）

从这个实验中我们得到两条教训。第一，在惰性上耍小聪明，总会反咬一口。只要以错误的方式看一眼程序，它就可能陷入无穷循环。第二，惰性状态本质上就不容易扩展。它并不是反驳以易扩展为重的可扩展效应的好反例。

不过，挑战依然存在：我们能用可扩展效应写出 `lzs` 这样的按需有状态计算吗？乍看之下，答案是否定的。首先，`Eff` 库提供的状态效应有意设计成严格的，以防止空间泄漏。还有另一个原因，留给读者作练习。（解出它会让下面的解释更容易理解。）

如果再仔细想想惰性状态，就会意识到，把对 `lzs` 的递归调用推迟到其状态被需要时，是多么关键。`lzs` 中的 `modify` 操作获取当前状态，却并不需要它的值。正因如此，`lzs` 才不会发散。要用可扩展效应写出 `lzs`，就必须把隐式的推迟变成显式的。我们已经看到了惰性状态的微妙和脆弱；把它显式化看来是个好主意。由此得到惰性状态效应的如下声明：

```haskell
        data LazyState s v where
          LGet  :: LazyState s s
          LPut  :: s -> LazyState s ()
          Delay :: Eff '[LazyState s] a  -> LazyState s a
```

`LGet` 和 `LPut` 操作无须多加解释；要不是 `Eff` 库中已有的 `State` 效应是严格的，我们本可以复用它。`Delay` 是这样一种效应：把给定的有状态计算推迟到它的结果或状态被需要时。人们熟悉的状态操作借助发送效应请求来定义：

```haskell
        lget      = send LGet
        lput      = send . LPut
        lmodify f = do {s <- lget; lput (f s)}

        onDemand :: Member (LazyState s) r => Eff '[LazyState s] v -> Eff r v
        onDemand = send . Delay
```

`onDemand` 的参数是一个“效应封闭”的计算，它只有 `LazyState` 这一种效应。正如我们已经看到的，这种封闭性是惰性状态所固有的——等讲到 `LazyState` 的 handler 时就很容易理解了。不过，`onDemand e` 本身可以与任意的其他效应一起使用，后面会展示。

`LazyState` 的 handler 几乎是常规的：用当前状态 `s` 回复 `LGet` 请求，`LPut s` 则把 `s` 作为新的状态。（回想一下，在 Eff 库中，`handle_relay_s` 是“深”handler。）

```haskell
        runStateLazy :: s -> Eff (LazyState s ': r) a -> Eff r (a,s)
        runStateLazy s = handle_relay_s s (\s x -> return (x,s))
                           (\s req k -> case req of
                               LGet    -> k s s -- 用 s 回复，并在状态 s 中继续
                               LPut s  -> k s ()
                               Delay m -> let ~(x,s1) = run $ runStateLazy s m
                                          in k s1 x)
```

有意思的是对 `Delay` 的处理——运行参数计算 `m`，然后带着它的结果继续。然而在非严格语言中，除非需要它的状态 `s1` 或结果 `x`，否则 `runStateLazy s m` 实际上并不会执行。这正是我们希望惰性状态具有的行为。这也说明了为什么需要静态地知道被推迟的计算的所有效应：我们应当能够把它们全部运行起来。

整个实现就是这些。Edward Kmett 的例子写出来是这样的，它产生预期的结果：

```haskell
        lex3 = do
          onDemand lex3
          lmodify ((1::Int):)

        ex3Run = let (x,s) = run $ runStateLazy (undefined::[Int]) lex3
                 in (x,take 5 s)
        -- ((),[1,1,1,1,1])
```

还不止于此：惰性状态计算可以在同一个程序中与真正执行其他效应（如抛出异常）的计算组合在一起：

```haskell
        lex31 :: Member (LazyState [Int]) r => Eff r ()
        lex31 = do
          onDemand (lex31 :: Eff '[LazyState [Int]] ())
          lmodify ((1::Int):)

        lex5 = do
          lex31
          x <- lget
          throwError ((take 5 x)::[Int])

        ex5Run :: Either [Int] a
        ex5Run = fst . run . runStateLazy (undefined::[Int]) . runError $ lex5
        -- Left [1,1,1,1,1]

        ex51Run :: Either [Int] (a,[Int])
        ex51Run = run . runError . runStateLazy (undefined::[Int]) $ lex5
        -- Left [1,1,1,1,1]
```

与前面的 `lzseRun` 不同，`ex5Run` 和 `ex51Run` 都会终止，结果见注释。`lex31` 虽然不抛出异常，却可以与 `LazyState` 之外的任何其他效应一起使用，正如它的签名所表明的。它确实可以，而且与 `LazyState` 和其他效应被处理的次序无关。在给 `lex31` 写签名、为递归调用提供类型标注时，我们耍了一个小小的花招。请读者猜一猜它的意义何在。

相比之下，反向状态很平常：就是普普通通的惰性，用不着推迟的花招。提醒一下，在普通的（正向的）状态计算中，`get` 返回的是最近一次 `put` #emph[过]的值。而在反向状态中，`get` 返回的是下一次#emph[将要] `put` 的值。没错，这是倒着来的。一个例子应当能说清楚：

```haskell
        st = do
          x <- lget
          lput (1::Int)
          lput (1::Int)
          y <- lget
          lput (2::Int)
          lput (3::Int)
          z <- lget
          lput (4::Int)
          return (x,y,z)
```

要像通常那样“正向”运行它，我们提供初始状态，比如 `0`，得到结果和来自最后一次 `put` 的最终状态：

```haskell
        stF :: ((Int,Int,Int),Int)
        stF = run $ runStateLazy (0::Int) st
        -- ((0,1,3),4)
```

我们用的是前面描述的 `runStateLazy`。同一个 `st` 也可以反向运行，得到结果和来自第一次 `put` 的状态：

```haskell
        stB :: ((Int,Int,Int),Int)
        stB = runStateBack st
        -- ((1,2,4),1)
```

每一次 `get` 都从紧随其后的 `put` 取得值。

我们可以修改尚未得到的状态，来玩无穷的游戏：

```haskell
        ones :: [Int]
        ones = snd $ runStateBack $ do
          s <- lget
          lput ((1::Int):s)

        take 5 ones
        -- [1,1,1,1,1]
```

作为最后的练习，请读者用类似的方式表示电影《Primer》的故事情节。#footnote[译注　《Primer》（2004）是一部情节错综复杂的时间旅行电影。]

`runStateBack` 的实现平淡无奇。和所有惰性的花招一样，它最好通过属性文法来理解。整个状态用两个属性来表示：继承属性 `getAttr` 和综合属性 `putAttr`。`get` 操作只是取出 `getAttr` 中的值。所有的动作都发生在表达式树的 `put s` 节点处：

```
        this.getAttr = child.putAttr
        this.putAttr = s
```

在根节点处，`putAttr` 成为 `getAttr`，把结打上。配套的源代码以标准的方式实现这一算法：继承属性作为 handler 的参数（即“环境”），综合属性作为 handler 的结果。代码还给出了另一种实现，它利用 Haskell 的惰性，让 `putAttr` 在技术上也成为继承属性，用来积累更新的序列。这一实现与深 handler 相容，让我们可以玩味“反向”的不同概念。

总之，我们实现了一种效应：把一个带效应的计算推迟到它的主结果或副结果被需要时。我们用可扩展效应演示了惰性状态以及类似属性文法的计算。我们的实现把关键的推迟点显式化了。而且，被推迟的计算虽然在效应上不可扩展，整个计算却是可扩展的。

当前版本：2015 年 7 月，2016 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/LazyState.hs")[`LazyState.hs`]（5K） \
配套的源代码，含更多例子，使用 Eff1 库

Edward Kmett: Comment on the r/haskell thread “Are extensible effects a complete replacement for mtl?” \
2015 年 6 月。

== 一点历史

讲一点历史，也许有助于与相关工作作比较。Cartwright 和 Felleisen 提出可扩展指称语言规格说明、从而提出了单子变换器的一种替代方案的那篇论文，发表于 1994 年 4 月——比 Liang 等人关于单子变换器的论文早了大约 8 个月。非常不幸的是，Cartwright 和 Felleisen 的论文没有得到应有的关注，基本上被遗忘了。我在 2004 年知道了这篇论文，觉得它极富启发性。它的 Haskell 译本——带有一个关键的区别（机构不再是中央的，而是分布式的）——大约在 2006 年发布在本网站上。与 Haskell Symposium 论文中所描述的版本相近的一个可扩展效应版本写于 2012 年 2 月，曾私下给人看过。

=== 参考文献

可扩展解释器——单子变换器的替代方案（见下一节） \
可扩展效应的早期实现，其形式接近 Cartwright 和 Felleisen 1994 年论文中的阐述。

#link("https://okmij.org/ftp/Haskell/extensible/Nondet.hs")[`Nondet.hs`]（3K） \
#link("https://okmij.org/ftp/Haskell/extensible/Exceptions.hs")[`Exceptions.hs`]（2K） \
#link("https://okmij.org/ftp/Haskell/extensible/Extensible.hs")[`Extensible.hs`]（12K） \
#link("https://okmij.org/ftp/Haskell/extensible/TList.hs")[`TList.hs`]（2K） \
可扩展效应的第一个现代实现（2012 年 2 月）。前两个文件是热身的例子，引向完整的实现。

== 可扩展解释器——单子变换器的替代方案

Cartwright 和 Felleisen 描述了一种组合解释器的技术，它是单子变换器的一种替代方案。他们的技术（下称 EDLS）的一个独特优点是：在解释器的组合次序无关紧要的地方，根本不必规定这个次序。事实上，与单子变换器不同，我们不必认定一个单一的、静态确定的子解释器次序。更重要的是，对象程序是以“直接”风格书写的，而不是以单子风格（即几乎不加掩饰的 continuation-passing style）书写的。continuation-passing style 有许多众所周知的易用性和性能问题。Cartwright 和 Felleisen 的方法还有一个理论上的优点：为表达式提供所谓的“稳定的指称”（确切的定义请见他们的论文）。EDLS 论文的摘要和第 2 页尤其富有洞见。

Cartwright 和 Felleisen 的论文发表得比 Liang、Hudak 和 Jones 引入单子变换器的《Monad Transformers and Modular interpreters》稍早一点。事实上，单子变换器那篇论文在脚注 1 中提到了 Cartwright 和 Felleisen 的直接方法。也许是因为 Cartwright 和 Felleisen 用一种冷僻的 Scheme 方言来演示他们的方法，他们的工作远没有得到它理应得到的关注。

我们在 Haskell 中实现了增强的 EDLS，并加上了定界控制。确切地说，我们实现了 Base 解释器（其仅有的操作是 Loop 和 Error），以及如下的扩展：按值调用 lambda 演算、算术、存储、控制。这些扩展可以以任意次序、任意组合加到 Base 解释器上。

我们的实现比 EDLS 有如下优点：

- 支持定界控制
- 支持局部存储（包括“线程局部”存储和一般的定界动态绑定）
- 扩展不必显式地组合，因而组合次序真的无关紧要。在原来的 EDLS 中，必须显式地写出解释器的组合。在我们的方法中，如果程序包含相应的语法形式，就会自动引入相应的扩展。

我们与 EDLS 的主要区别在于去掉了“中央机构”。没有语义上的“admin”函数。相反，admin 是源语言的一部分，可以用在代码中的任何地方。EDLS 的“中央机构”必须是一个可扩展的函数，需要元语言的设施（如相当不标准的 Scheme 模块）来实现。我们没有中央机构。我们有的是官僚体系：每个具体的效应 handler 尽其所能解释它自己的效应，把其余的扔到“楼上”，交给更高层的官僚去处理。可扩展性就自动产生了。

我们把程序的意义取为值（Value）与（尚未满足的）动作（Action）的并。如果程序的意义是一个（非 bottom 的）值，程序就是终止的。如果程序的意义是一个动作——程序就以错误告终，例如访问不存在的存储单元的动作，或者没有 reset 的 shift，或者用户抛出的错误。

EDLS 在第 3 页的最上方说，效应消息中的句柄“大致是一个常规的 continuation”。由于 EDLS 的 admin 位于程序“之外”（可以说是在无穷远点上），它的 continuation 确实看起来是不定界的。我们把“admin”作为源语言的一部分，于是就认清了效应消息中的句柄的本来面目：一个#emph[定界] continuation。

当前版本为 1.5 版，2006 年 1 月。

=== 参考文献

Robert Cartwright, Matthias Felleisen: Extensible Denotational Language Specifications \
Symposium on Theoretical Aspects of Computer Software, 1994. LNCS 789, pp. 244-272. \
#link("http://citeseerx.ist.psu.edu/viewdoc/summary?doi=10.1.1.25.5941")

#link("https://okmij.org/ftp/Haskell/extensible/ExtensibleDS.hs")[`ExtensibleDS.hs`]（17K） \
完整的 Haskell98 代码（外加模式守卫），含若干例子 \
这段代码不是以惯用的 Haskell 风格写的，完全没有利用类型。从通用域中随处可见的投影，无异于“动态类型”。这段代码有意写得接近 EDLS 论文，强调指称语义，而指称语义的域是无类型的。当然可以做得更好，例如对带标记的值使用用户定义的数据类型，避免丑陋的以字符串为标记的值。

本文集所收的《产生效应》：EDLS 的现代重构
