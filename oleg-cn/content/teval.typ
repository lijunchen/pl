#import "../common.typ": *

= 把类型解释为抽象值：Hindley–Milner 类型推断教程 <oleg-teval>

#note[原文：#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[Interpreting types as abstract values: a tutorial on Hindley-Milner type inference]，选自 Algorithms and Data Structures, using Haskell，作者最后更新于 2013 年 11 月 5 日。]

我们阐述这样一种看法：类型检查就是拿“抽象值”来求值。动态语义，也就是求值，打交道的是 0、1 等（动态的）值。静态语义，也就是类型检查，打交道的则是 `int` 之类的近似。一个类型系统，如果能正确地近似动态行为，预言其结果，就是可靠的。比如，静态语义预言一个项有类型 `int`，那么动态地对这个项求值，只要终止，得出的就是个整数。

我们选用两种对象语言，即简单类型 lambda 演算和带 let 多态的 lambda 演算。两者都以整数和整数运算为常量。元语言用 Haskell。我们用它为对象语言写求值器、类型检查器、类型重建器和类型推断器。

我们探究参数多态和“内联”之间的深刻联系。这样看来，多态类型检查就是一项优化，使我们可以在一个多态项的定义处检查它的类型，省得在各个用到它的地方去检查。

这是与单中杰（Chung-chieh Shan）的合作成果。

== 版本

当前版本为 1.1，2008 年 7 月

== 参考文献

#link("https://okmij.org/ftp/Computation/FLOLAC/lecture.pdf")[`lecture.pdf`]（199K） \
讲义。下面所有的代码在讲义里都有解说。这是 2008 年 7 月 9 日至 10 日在台北的 Formosan Summer School on Logic, Language, and Computation（FLOLAC08）上讲授的一门课。

#link("https://okmij.org/ftp/Computation/FLOLAC/EvalN.hs")[`EvalN.hs`]（4K） \
带整数和判零运算的无类型 lambda 演算（变量有名字）的求值器

#link("https://okmij.org/ftp/Computation/FLOLAC/TEvalNC.hs")[`TEvalNC.hs`]（4K） \
带整数和判零运算的 Church 风格的简单类型 lambda 演算的类型重建。 \
源项中的绑定变量上有类型标注。类型重建实现为一个采用非标准语义的求值器。

#link("https://okmij.org/ftp/Computation/FLOLAC/TEvalNR.hs")[`TEvalNR.hs`]（4K） \
`TEvalNC.hs` 的一个版本，不光报告推断出来的整个项的类型，也报告推断出来的每个子项的类型。

#link("https://okmij.org/ftp/Computation/FLOLAC/TInfT.hs")[`TInfT.hs`]（7K） \
带整数和判零运算的 Curry 风格的简单类型 lambda 演算的类型重建。 \
源项中全然没有类型标注。

#link("https://okmij.org/ftp/Computation/FLOLAC/TInfTM.hs")[`TInfTM.hs`]（10K） \
`TInfT.hs` 的一个版本，用简单的代数变换（β 扩展）把单线传递的状态藏起来。

#link("https://okmij.org/ftp/Computation/FLOLAC/TInfLetI.hs")[`TInfLetI.hs`]（10K） \
带 `Let` 的 Curry 风格的演算：借助“内联”作多态类型检查。

#link("https://okmij.org/ftp/Computation/FLOLAC/TInfLetP.hs")[`TInfLetP.hs`]（14K） \
借助类型方案实现 let 多态。 \
这里讲 Hindley–Milner 类型推断，讲法不大寻常，把它看作用内联来做多态类型检查的一项优化。

#link("https://okmij.org/ftp/Computation/FLOLAC/TInfTEnv.hs")[`TInfTEnv.hs`]（10K） \
带整数和判零运算的 Curry 风格的简单类型 lambda 演算：既重建类型，又重建类型环境。 \
这个办法使我们能给#emph[开项]做类型检查。类型检查失败，意味着在#emph[任何]类型环境中都没法给这个项定型。

常听人这样抱怨类型：有些项明明可以求值，却通不过类型检查。这段代码表明，有些项我们连求值都做不到，倒能给它们做类型检查。一个开项，我们根本没法对它求值，却可以检查它的类型，既推断出它的类型，也推断出它对使用它的环境有什么#emph[要求]。

#link("https://okmij.org/ftp/Computation/FLOLAC/EvalTaglessI.hs")[`EvalTaglessI.hs`]（9K） \
用高阶抽象语法表示的、带整数和条件式的有类型 lambda 演算，采用 initial tagless 表示。 \
Haskell 自己就能保证对象项是良类型的。代码用到了 GADT。

#link("https://okmij.org/ftp/Computation/FLOLAC/EvalTaglessF.hs")[`EvalTaglessF.hs`]（8K） \
用高阶抽象语法表示的、带整数和条件式的有类型 lambda 演算，采用 final tagless 表示。 \
Haskell 自己就能保证对象项是良类型的。没有用 GADT。除了图个方便关掉了单态限制，写的全是 Haskell98。
