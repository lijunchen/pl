#import "../common.typ": *

= 通过求值把循环体正规化 <oleg-lift-reduce>

#note[原文：#link("https://okmij.org/ftp/lift-reduce/lift-reduce.html")[Normalizing loop bodies by evaluation]，作者最后更新于 2009 年 9 月 7 日。]

- 引言
- 提升推断：通过求值把循环正规化
- 把约束推断与约束求解分开

== 引言

我们介绍定界 continuation 的一个应用：优化类似 MapReduce 的计算。我们不把映射函数作用于定义域中的具体元素再归约结果，而是把它作用于一个抽象的元素，并把这个函数具体化为一种 switch 数据结构。这个数据结构描述映射的各种情形，每种情形都以循环变量上的一组约束为前提。我们考虑的循环有遍历个体的，也有遍历个体集合的；约束有相等约束，也有集合成员约束。把循环体表示成数据结构，我们就能分析和优化循环。例如，如果映射的情形不多——也就是说，映射函数对定义域中的大多数元素一视同仁，把它们映射为同一个值——那么用可交换的函数做归约就可以在亚线性时间内完成。比如归约函数是加法时，我们就把许多相同的值的求和换成一次乘法。

概率推断常常归结为这种形式有利、映射情形很少的 MapReduce 计算。的确，我们写的模型表达的是关于定义域中元素的一般知识，再加上我们碰巧掌握的关于个别元素的具体信息。

问题在于怎样自动发现映射函数的这种有利形式。我们希望把这个函数写成通用程序设计语言中的一个表达式——一个可以照常求值的表达式。我们的目标是对这同一个表达式做抽象解释，找出其中的特殊情形和默认情形。对简单的循环来说，这个问题微不足道。如果 MapReduce 计算是嵌套的，映射函数里又有不同循环的变量之间的（相等）比较，问题就难了。如果想遍历定义域的所有子集，问题就真正有意思了：这时即使定义域很小，直截了当的枚举也难以办到。

可以把 switch 数据结构看作带多分量和的 lambda 演算中项的正规形的一种表示。这样，我们对嵌套循环体的具体化就是 normalization by evaluation 的一个实例，也是多提示符定界 continuation 的一个不平凡的应用。

这是与单中杰（Chung-chieh Shan）合作的成果。

== 提升推断：通过求值把循环正规化

［论文摘要］ \
概率推断中的许多循环，几乎把定义域中的每个个体都映射为同一个结果。符号化地运行这样的循环，所需的时间是定义域大小的亚线性函数。借助用一等定界 continuation 实现的 normalization by evaluation，我们把推断过程#emph[提升]，得到这一加速，又没有解释开销。为了表达嵌套的循环，我们用多个控制定界符做元循环解释。为了表达遍历幂集定义域的循环，我们把遍历子集的嵌套循环转换成不嵌套的循环。

这是与单中杰（Chung-chieh Shan）合作的成果。

=== 版本

当前版本为 2009 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/lift-reduce/lifted.pdf")[`lifted.pdf`]（141K） \
收入与 LICS 2009（Logic in Computer Science 会议）合办的 Normalization-by-Evaluation 研讨会的非正式论文集

Chung-chieh Shan. Slides of the talk at NBE09. August 15, 2009, Los Angeles. \
#link("http://www.cs.rutgers.edu/~ccshan/rational/lifted-talk.pdf")

#link("https://okmij.org/ftp/lift-reduce/lifted_once.ml")[`lifted_once.ml`]（6K） \
提升在固定的个体定义域上取值的单层循环：论文第 2.2 节

#link("https://okmij.org/ftp/lift-reduce/lifted_nested.ml")[`lifted_nested.ml`]（6K） \
推广到嵌套循环，揭示 `reify` 的元循环性：论文第 3 节

#link("https://okmij.org/ftp/lift-reduce/delimcc_simple.ml")[`delimcc_simple.ml`]（2K） \
#link("https://okmij.org/ftp/lift-reduce/delimcc_simple.mli")[`delimcc_simple.mli`]（\<1K） \
用多个提示符和不安全的联合模拟多态的 shift/reset。这种模拟只用在上面讲解用的代码里，目的是不让提示符碍事。

#link("https://okmij.org/ftp/lift-reduce/lifted_nested_mp.ml")[`lifted_nested_mp.ml`]（6K） \
以循环定义域的类型为参数，优化深度嵌套循环的具体化：论文第 4 节

#link("https://okmij.org/ftp/lift-reduce/lifted_tuples.ml")[`lifted_tuples.ml`]（18K） \
遍历定义域的所有子集 \
先把嵌套循环转换成遍历个体的扁平循环，再讲解怎样把遍历所有子集的循环变换成遍历个体的循环。代码对应于论文第 5 节。论文限于篇幅，对这一变换只作了简要描述，代码中详尽的注释则给出了解释。

#link("https://okmij.org/ftp/lift-reduce/check.hs")[`check.hs`]（2K） \
验证第 5 节中测试例子的结果。

#link("https://okmij.org/ftp/kakuritu/pMap.ml")[`pMap.ml`]（6K） \
#link("https://okmij.org/ftp/kakuritu/pMap.mli")[`pMap.mli`]（5K） \
依赖项：PMap——多态映射，作者 Xavier Leroy、Nicolas Cannasse 和 Markus Mottl。原代码中添加了函数 `insert_with`

依赖项：#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[Delimited continuations in OCaml]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）

#link("https://okmij.org/ftp/lift-reduce/Makefile")[`Makefile`]（3K） \
怎样编译这个库，怎样运行测试和例子

== 把约束推断与约束求解分开

我们介绍通过求值把嵌套循环体正规化的另一种过程。与论文中的做法一样，它优化类似 MapReduce 的计算，得到的结果也相同。这种做法同样符号化地对循环体求值，把映射函数转换成 switch 数据结构。不过数据结构不一样了：现在是决策树而不是表，并且以原始形式表示循环变量上的约束。具体化过程很像 HANSEI 的 `reify0`，只是把表示循环体的 OCaml 函数转换成决策树数据结构，并不试图求解约束。约束由循环迭代器求解，它们用求解的结果来高效地计算循环。由于约束的生成和求解干净地分开了，这种做法很容易扩展。我们展示了一种扩展：添加集合成员约束和基数约束，以便高效地计算遍历定义域幂集的循环。

=== 版本

当前版本为 2009 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/lift-reduce/lifted.ml")[`lifted.ml`]（14K） \
这种做法的代码，带注释和许多测试

#link("https://okmij.org/ftp/lift-reduce/lifted_full.ml")[`lifted_full.ml`]（19K） \
扩展到遍历定义域所有子集的循环；添加成员约束和基数约束

#link("https://okmij.org/ftp/kakuritu/Hansei.html#derivation")[HANSEI: Embedded probabilistic programming]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》） \
这篇论文讲解了怎样把概率程序具体化为惰性搜索树。
