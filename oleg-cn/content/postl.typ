#import "../common.typ": *

= 用于代码生成的应用序项重写系统及其终止性分析 <oleg-postl>

#note[原文：#link("https://okmij.org/ftp/Scheme/PostL-paper.html")[An applicative-order term rewriting system for code generation, and its termination analysis]，作者最后更新于 2003 年 7 月 4 日。]

我们介绍一个用于代码生成的应用序项重写系统，以及它的一项应用：把中值滤波器高效地实现为决策树。我们还介绍一种多项式时间的终止性分析，用来证明生成中值滤波器的那些规则是终止的。这两个系统都用 Scheme 的纯函数式子集实现。完整的源代码可以从本站获取。

这是 2003 年 6 月 22 日在第十八届 IEEE 计算机科学中的逻辑年会（LICS 2003）上所作的简短报告。会议于 2003 年 6 月 22 日至 25 日在加拿大渥太华举行。

+ 动机
+ 代码生成的项重写系统
+ 终止性分析
+ 结论

== 动机

中值滤波是语音和图像处理中消除脉冲噪声的经典方法 \[Huang\]。滤波器把一个信号样本换成滤波窗口内各样本的中值。中值滤波器能有效地去除离群值，同时基本保留图像锐利的边缘这类信号特征。中值滤波器的一大问题是计算代价较高，算法也比较复杂。

求中值的一种方法是决策树。例如，给定三个样本 `x1`、`x2`、`x3`，可以这样求它们的中值：

```scheme
         (if (less? x2 x3)
           (if (less? x2 x1) (if (less? x3 x1) x3 x1) x2)
           (if (less? x3 x1) (if (less? x2 x1) x2 x1) x3))
```

这段代码不需要额外存储，没有循环，特别适合实现为组合电路。然而，即使只有 5 个输入，写这样的决策树也相当困难，要是还追求树的最大深度或平均深度最优，就更难了。

本文介绍一个代码生成系统，它能生成的东西包括任意个输入的求中值决策树。例如，对于五个输入，系统生成的代码求中值时最少比较 5 次，最多比较 7 次。

这个代码生成器是项重写系统的一个实例。下一节介绍这个系统，以及生成求中值决策树的重写规则。第 3 节简要介绍对这些代码生成规则的终止性分析。

== 代码生成的项重写系统

我们的代码生成器是项重写系统 \[Baader\] 的一个实例。不过，由于显式标记了可约式，并按应用序归约它们，重写过程更有条理。

照例，`Sigma` 是函数符号和常量的集合，`V` 是变量的集合。两个集合的成员都是 Scheme 符号；变量名以开头的下划线区分。和 Prolog 一样，单独一个下划线是匿名变量。元数至少为 1 的函数符号集合划分为两个不相交的子集：V 函数符号和 M 函数符号。由 V 函数符号、常量和变量构成的项称为 V 项。简单 M 项是把一个 M 函数符号应用于若干 V 项；含有 M 符号的项是 M 项。在 Scheme 中，V 函数项和 M 函数项分别表示为形如 `(symbol term ...)` 和 `(M symbol term ...)` 的 S 表达式。

只有 M 项受重写规则支配。每条规则的形式为 `( <pattern> => <consequent> )`，其中 `<pattern>` 是一个简单 M 项，几乎总是含有变量。一个变量可以在模式中出现多次。系统的求值器接受一个不含变量的 M 项（即主题项）和一组重写规则。求值器按顺序扫描规则，试图拿项的一个可约式（它必然是简单 M 项）去匹配规则的模式。可约式不匹配任何规则则是错误。可约式匹配某条规则时，模式中的变量绑定到可约式中相应的子项。同一变量的不同出现必须匹配相同的子项 \[Match-Unify\]。主题 M 项有多个可约式时，先归约最左最内的那个。重写后的可约式如果不是 V 项，就再次归约。

显式地标记可约式（标记为 M 项）并按应用序归约，使规则容易编写，也容易分析。特别是，应用序保证了规则的可组合性。归约引擎的完整源代码，连同许多示例规则集和验证代码，见 \[PostL\]。

例如，下面的规则表示 Ackermann 函数：

```scheme
         (((M Ack (zero) _n)           => (succ _n))
          ((M Ack (succ _m) (zero))    => (M Ack _m (succ (zero))))
          ((M Ack (succ _m) (succ _n)) => (M Ack _m (M Ack (succ _m) _n)))
          ((M mult (zero) _x)    => (zero))
          ((M mult _x (zero))    => (zero))
          ((M mult (succ _x) _y) => (M add _y (M mult _x _y)))
          ((M add (zero) _x)     => _x)
          ((M add _x (zero))     => _x)
          ((M add (succ _x) _y)  => (succ (M add _x _y))))
```

后六条规则编码整数的加法和乘法。要计算 `Ack(2,2)`，就对下面的 Scheme 表达式求值：

```scheme
         (reduce '(M Ack (succ (succ (zero))) (succ (succ (zero)))) rule-Ackerman)
```

它用上面的规则集 `rule-Ackerman` 归约给定的主题项。类似地，对

```scheme
         (reduce '(M median (seq x1 (seq x2 (seq x3 (seq-empty))))) rule-median)
```

求值，得到的项表示第 1 节中求三个输入 `x1`、`x2`、`x3` 的中值的决策树。这个项随后可以用目标语言的具体语法写出来。生成中值滤波器的完整规则集共 53 条规则，附有详细解释，见 \[Median-Filter-Gen\]。3 到 6 个输入的示例中值滤波器收在 \[Median-Filter-Test\] 中，附有验证测试和复杂度估计。特别是，5 个输入的中值滤波器求中值最少比较 5 次，最多比较 7 次：在输入均匀分布的条件下，平均比较 5.97 次，与 Knuth 给出的最优平均比较次数（5.87）相差不到 2%。不过 Knuth 没有给出代码。

我们的算法是：把序列分成两半，对两半分别做归并排序，再用结果找出第 `floor((n-1)/2)` 小的元素。上面说的“排序”，指的是在运行时对序列排序的抽象语法树。下面的摘录给出归并排序部分。

```scheme
         ( (M merge-pass (seq _s1 (seq _s2 _r)) _target _n _c) =>
           (M merge-two _s1 _s2 (seq-empty) _r _target _n _c) )

         ( (M merge-two (seq _x _s1) (seq _y _s2) _t _ur _ut _n _c)
           =>
           (if (less? _x _y)
            (M merge-two _s1 (seq _y _s2) (seq _x _t) _ur _ut _n _c)
            (M merge-two (seq _x _s1) _s2 (seq _y _t) _ur _ut _n _c)) )

         ( (M merge-two (seq-empty) (seq _y _s2) _t _ur _ut _n _c)
           =>
           (M merge-two (seq-empty) _s2 (seq _y _t) _ur _ut _n _c) )

         ( (M merge-two (seq-empty) (seq-empty) (seq _th _tt)
              _ur _ut (succ (succ _n)) _c) =>
           (M merge-pass _ur (seq (M reverse (seq _th _tt)) _ut)
              (succ _n) _c) )
```

这段代码递归得很厉害：merge-pass 调用 merge-two，merge-two 又用到 merge-pass，另有一组递归规则判定排序已经完成。前一半做完之后，我们会再来到这里，对后一半排序。

== 终止性分析

我们为这些重写规则实现了一种终止性分析，同样用 Scheme 的纯函数式子集写成。给定一组重写规则，分析会试图证明#emph[任何]主题 M 项都会在#emph[有限]步内归约为一个 V 项或一个错误。这个证明是对程序多重路径集合做近似的大小变化终止性分析的一个实例，与 \[Jones\]、\[Lee\] 中描述的分析有几分相似。

证明这些规则所基于的归并排序会终止，相当困难，因为排序算法一边拆解一些表，一边又构造另一些表。而且，这个算法的相互递归错综复杂。

分析的做法是对规则反复应用下列策略：

- 终结规则：`<conseq>` 不可归约
- 带有简单的、规模递减的递归的规则
- 对规则集做符号求值：与非递归的规则复合
- 带字典序的簇
- 簇与簇之间的桥

每个策略都试图可靠地从规则集中去掉一条规则，同时保持或减弱规则集的终止性质。策略也可以往规则集里添加新规则，即证明的子目标。如果设法去掉了所有规则，原规则集就是终止的。这个证明器是强正规化的：一直应用各个策略，直到无法再应用为止。如果还剩下一些规则，就得手工分析，或者用新的策略来分析。剩下的规则比原来少得多。因此，这个分析器起着证明辅助工具的作用，擅长包揽那些脏活累活。分析器目前效率不高：时间复杂度粗略高估为规则数的四次方，不过我实际只见过平方级的增长。

简单的策略处理那些结论只匹配自身模式的规则（简单递归）。如果匹配的结果使某个子项缩小，那么只要所有嵌入的 M 项也都是收缩的，整条规则就是终止的。

最难的是处理相互递归的规则。给定一个规则集，我们选出一条既不直接递归也不间接递归的规则，然后用这条规则对其他所有规则做符号展开。选出的规则于是变得多余，可以丢掉。只要这个策略适用，相互递归的环就会变成简单递归，或者聚成簇。簇是对同一个 M 项的相互递归规则的极大集合；我们在结论的子项构成的子集上为簇寻找一个字典序。如果找到了这样一个基于大小的序，那么只要所有嵌入的 M 项（如果有的话）也都是收缩的，就证明了这个簇是终止的。

终止性分析器的完整源代码以及各个策略的详细说明，在 \[PostL\] 的后半部分。应用这些策略需要对（非线性的）项做合一，合一的源代码见 \[Match-Unify\]。

== 结论

我们介绍了一个代码生成的项重写系统，以及它的多项式时间的终止性分析，并把这两个系统应用于中值滤波。生成的判定过程没有迭代，不需要中间存储，对 $n$ 个输入最多需要 $Theta(n log n)$ 次比较。有更好的算法 \[Knuth\]，不过它们的优势要到 `n>32` 时才显现出来，那时决策树已经不实用了。

目前我们的中值滤波器不是增量式的，因此没有利用空间相关性。另一方面，如果中值滤波器只是一个更复杂的滤波操作中的一级，增量的做法不适用，生成的代码就可以派上用场。我们的系统并不专属于某一种求中值的算法，甚至根本不专属于求中值。不过，我们计划在今后的研究中探讨增量式的中值滤波器。

我们现在的滤波器虽然已相当接近最优，偶尔还是会多做几次并非绝对必要的比较。我们打算解决这个问题。最后，我们希望让大小变化终止性分析更精确，以便处理更微妙的下降。

== 参考文献

\[Baader\] Baader, F., Nipkow, T.: Term Rewriting and All That. Cambridge University Press, 1998.

\[Huang\] Huang, T.S.: Two-Dimensional Signal Processing II: Transforms and Median Filters. Berlin: Springer-Verlag, 1981.

\[Jones\] Jones, N., Glenstrup, A.: Program Generation, Termination, and Binding-time Analysis. In: D. Batory, C. Consel, and W. Taha (Eds.): GPCE 2002, LNCS 2487, pp. 1-31, 2002.

\[Knuth\] Knuth, D.E.: The Art of Computer Programming. Vol 3. Sorting and Searching. Addison-Wesley, 1973.

\[Lee\] Lee, Chin Soon: Program Termination Analysis in Polynomial Time. In: D. Batory, C. Consel, and W. Taha (Eds.): GPCE 2002, LNCS 2487, pp. 218-235, 2002.

\[Pitas\] Pitas, I., Venetsanopoulos, A.N.: Nonlinear Digital Filters: Principles and Applications, Kluwer Academic Publishers, 1990.

\[Match-Unify\] #link("https://okmij.org/ftp/Scheme/lib/tree-unif.scm")[tree-unif.scm]（30K） \
非线性匹配与快速（循环）合一

\[Median-Filter-Gen\] #link("https://okmij.org/ftp/Scheme/median-filt.scm")[median-filt.scm]（25K） \
生成中值滤波器的重写规则

\[Median-Filter-Test\] #link("https://okmij.org/ftp/Scheme/median-filt-test.scm")[median-filt-test.scm]（13K） \
示例中值滤波器、验证测试和复杂度估计

\[PostL\] #link("https://okmij.org/ftp/Scheme/PostL.scm")[PostL.scm]（68K） \
应用序项重写系统及其终止性分析
