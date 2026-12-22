#import "../common.typ": *

= tagless-final 风格 <oleg-tagless-final>

#note[原文：#link("https://okmij.org/ftp/tagless-final/")[Tagless-final style]，作者最后更新于 2024 年 2 月 14 日。]

所谓“tagless-final”风格，是把领域专用语言（DSL）嵌入 Haskell、OCaml、Scala 或 Coq 这样的有类型的函数式宿主语言的一种方法。我们比较熟悉的做法是把 DSL 嵌入为一个（广义）代数数据类型，这里给出的是另一种选择。它以解释器为中心：求值器、编译器、部分求值器、美化打印器、分析器、多趟优化器都是 DSL 表达式的解释器。做 tagless-final 嵌入，照字面说就是为 DSL 写指称语义——用宿主程序设计语言写，而不是写在纸上。

要嵌入的 DSL 如果也有类型，tagless-final 方法就格外吸引人了。这时，我们在宿主语言中不仅能表示 DSL 的项，还能表示 DSL 的类型系统（即类型推导）：能嵌入的只有良类型的 DSL 项。于是，宿主语言的类型检查器就替我们检查——甚至推断——DSL 的类型。哪怕是类型对资源敏感（仿射、线性）的 DSL，也能这样嵌入。这种方法依其构造就保证了一切解释——特别是种种变换与优化——都是保持类型的。

tagless-final 方法的特色是可扩展性：DSL 表达式一经写好，就可以有各种各样的解释——求值、美化打印、分析、变换或编译。我们随时可以给 DSL 添加更多的解释器、更多趟的优化，甚至更多的表达式形式，同时原封不动地重用先前写好的 DSL 程序和解释器。也许有些出人意料，tagless-final 风格还支持对 DSL 做变换，从归约、常量传播和部分求值直到 CPS 变换和循环互换。

我们已经用这种方法实现了许多可扩展的 DSL，所涉领域有语言集成查询、非确定性与概率程序设计、定界 continuation、可计算性理论、流处理、硬件描述语言、专用数值计算内核的生成，以及自然语言语义学。

#strong[论文与教程]

- 有类型的 tagless-final 解释器：第一门课——入门课（附已出版的讲义）
- #link("https://okmij.org/ftp/tagless-final/course/optimizations.html")[模块化的、可组合的、有类型的优化]（已收入本文集的《tagless-final 风格中模块化的、可组合的、有类型的优化》）
- #link("https://okmij.org/ftp/tagless-final/course2/index.html")[从代数与语义两方面看 tagless-final 优化]（已收入本文集）
- 终于无标签了，部分求值了：为较简单的有类型语言写无标签的分阶段解释器〔第一篇论文〕

#link("https://okmij.org/ftp/tagless-final/cookbook.html")[#strong[应用与例子：一本食谱]]（已收入本文集的《tagless-final 风格：应用与例子》）

#strong[数据类型与模式匹配]

- #link("https://okmij.org/ftp/tagless-final/datatypes.html")[代数数据类型与模式匹配]（已收入本文集）
- #link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[超越 Church 编码]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构
- #link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html#tagless-final")[对 tagless-final 项做模式匹配]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）

#strong[相关内容]

- #link("https://okmij.org/ftp/tagless-final/Algebra.html")[代数]（已收入本文集）
- #link("https://okmij.org/ftp/Denotational.html")[指称语义]（已收入本文集的《为语义一辩》）
- #link("https://okmij.org/ftp/tagless-final/course/PE-dB.html")[用 de Bruijn 索引做 tagless-final 部分求值]（已收入本文集的《tagless-final 风格中显然保持类型的有效部分求值》）
- #link("https://okmij.org/ftp/tagless-final/typed-compilation.html")[有类型的类型检查]（已收入本文集的《有类型的类型检查与有类型的编译》）
- 有类型的无标签表示：final 与 initial 的联系
- 抽象范畴文法：自然语言的 tagless-final 风格
- #link("https://okmij.org/ftp/formalizations/index.html#intrinsic")[内在编码]（已收入本文集的《语言的形式化与类型可靠性等元理论证明的机械化》）

#strong[历史]

- #link("https://okmij.org/ftp/meta-programming/HPC.html#diy-opt")[自己动手做领域专用优化编译器]（已收入本文集的《高性能计算中的程序生成》）：tagless-final 方法的开端
- 有类型语言的无标签（分阶段）解释器类型类

== 有类型的 tagless-final 解释器：第一门课——入门课（附已出版的讲义）

Carette 等人所谓的“typed tagless final”方法，汇集并打磨了一批技巧，用来在有类型的元语言中表示有类型的高阶语言，并对它做保持类型的解释、编译和部分求值。传统的做法是把对象语言编码为一个（广义）代数数据类型，这里给出的是另一种办法。两种办法都容许对一个表达式做多种解释，给它求值，把它美化打印出来，等等。final 编码能表示所有有类型的对象项，而且只表示这样的项，无须诉诸广义代数数据类型、依赖类型或别的花哨类型。final 编码让我们能添加新的语言形式和解释，而不破坏已有的项和解释器。

这份讲义从容而详尽地介绍了 final 方法，着重讲解它的可扩展性、表达式问题的解法，以及看似不可能的模式匹配。我们进一步发展了这一方法，讲到类型安全的类型转换、运行时类型表示、Dynamics 和类型重建。最后，我们用几个很有说服力的例子说明类型导向的部分求值，以及类型与效应系统和线性 lambda 演算的编码。

=== 版本

当前版本为 2012 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/lecture.pdf")[`lecture.pdf`]（275K） \
Typed Tagless Final Interpreters \
#emph[Generic and Indexed Programming:] International Spring School, SSGIP 2010, Oxford, UK, March 22-26, 2010, Revised Lectures \
Springer-Verlag Berlin Heidelberg, Lecture Notes in Computer Science 7470, 2012, pp. 130-174 #link("http://dx.doi.org/10.1007/978-3-642-32202-0_3")[doi:10.1007/978-3-642-32202-0_3]

#link("https://okmij.org/ftp/tagless-final/course/index.html")[课程材料]（已收入本文集的《有类型的 tagless-final 解释：入门课》）

== 终于无标签了，部分求值了：为较简单的有类型语言写无标签的分阶段解释器

我们第一次在有类型的元语言（Haskell 或 ML）中，为一门有类型的高阶对象语言构造了一个无标签的解释#emph[族]，既无须依赖类型或广义代数数据类型，也无须做消去标签的后处理。这些静态地保持类型的解释包括一个求值器、一个编译器（或曰分阶段的求值器）、一个部分求值器，以及按名调用和按值调用的 CPS 变换器。

我们的主要技巧是用组合子函数而不用数据构造子来编码 de Bruijn 语法或高阶抽象语法。换句话说，我们表示对象项所用的不是初始代数，而是 lambda 演算的余代数结构。我们的表示还模拟了从类型到类型的归纳映射，这是有类型的部分求值和 CPS 变换所必需的。我们编码对象项时，对解释它的一族方式做统一的抽象，同时又静态地保证解释器决不会卡住。这个解释器族因而再一次表明，对高阶 kind 的类型做抽象是有用的。

本文是与 Jacques Carette 和单中杰（Chung-chieh Shan）的合作成果。

论文里虽没用“tagless-final”这个名字，倒是透露了一点它的来历，如今回头看，那些来历也许可以说是历史的偶然。“tagless-final”这个名字好像是自然而然冒出来的，就这样叫开了。

=== 版本

当前版本为 1.3，2009 年。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/JFP.pdf")[`JFP.pdf`]（217K） \
#emph[Finally Tagless, Partially Evaluated: Tagless Staged Interpreters for Simpler Typed Languages] \
Journal of Functional Programming 19(5):509-543, 2009

#link("https://okmij.org/ftp/tagless-final/course/index.html#lecture")[领域专用语言的有类型 tagless-final 嵌入课程讲义]（已收入本文集的《有类型的 tagless-final 解释：入门课》） \
讲得更详细，例子也更多

#link("https://okmij.org/ftp/tagless-final/README.txt")[`README.txt`]（3K） \
JFP 论文所附的带注释代码，完整实现了所有解释器。代码文件和 README.txt 文件在同一个目录里。

== 有类型的无标签表示：final 与 initial 的联系

嵌入式 DSL 的有类型无标签表示，可以分出两种做法；出于历史的缘故，姑且把它们叫作“initial”和“final”。解释这两种表示中的任何一种，都不会因类型标签不匹配或引用了未绑定的变量而出错。这两类错误都由静态保证排除在外，元语言编译器一看便知。

在所谓 initial 做法里，有类型的项用 GADT 表示。不会发生类型标签不匹配的错误，是 GADT 的核心性质。至于保证不会引用未绑定的变量，可以用高阶抽象语法（Xi 等人，POPL 2003），也可以用 de Bruijn 索引和依赖类型（Pasalic 等人，ICFP 2002）。本页介绍了 final 的无标签做法。显而易见，这里不会发生类型标签不匹配的错误，因为压根儿就没有类型标签，因而解释时也就不可能有类型错误。要排除第二类错误，同样可以用高阶抽象语法（我们这里用的）或 de Bruijn 索引。

我们来说明，final 和 initial 这两种有类型的无标签表示之间存在双射。我们用的是 Tagless Final 论文（APLAS 2007）里的高阶语言，它是 Xi 等人（POPL 2003）所引入语言的超集。在后一篇论文里，给那门语言做无标签解释，正是引入 GADT 的动机。略去一些细节，我们这个 DSL 在 Haskell 中的 final 表示和 initial 表示定义如下：

```haskell
class Symantics repr where
    int :: Int -> repr Int
    lam :: (repr a -> repr b) -> repr (a->b)
    app :: repr (a->b) -> repr a -> repr b
    fix :: (repr a -> repr a) -> repr a
    add :: repr Int -> repr Int -> repr Int

data IR h t where
    Var  :: h t -> IR h t
    INT  :: Int  -> IR h Int
    Lam  :: (IR h t1 -> IR h t2) -> IR h (t1->t2)
    App  :: IR h (t1->t2) -> IR h t1  -> IR h t2
    Fix  :: (IR h t -> IR h t) -> IR h t
    Add  :: IR h Int -> IR h Int -> IR h Int
```

initial 表示的数据构造子 `Var` 对应于 Xi 等人的 `HOASLift`。initial 表示以假想的环境 `h` 的类型为参数：也就是说，`h t` 是容纳一个 `t` 类型的值的环境“单元”的类型。

两种表示之间的联系建立如下：

```haskell
instance Symantics (IR h) where
    int  = INT
    lam  = Lam
    app  = App
    fix  = Fix
    add  = Add

itf :: Symantics repr => IR repr t -> repr t
itf (Var v)     = v
itf (INT n)     = int n
itf (Lam b)     = lam(\x -> itf (b (Var x)))
itf (App e1 e2) = app (itf e1) (itf e2)
itf (Fix b)     = fix(\x -> itf (b (Var x)))
itf (Add e1 e2) = add (itf e1) (itf e2)
```

从 final 到 initial 的映射和反方向的映射都是全的；把一个映射与另一个复合，解释保持不变。下面所列的代码给出了保持解释的几个具体例子。从 final 到 initial 的映射是全的，这一点尤其容易看出来，因为这个映射看上去甚至就是恒等映射。

=== 版本

当前版本为 1.1，2008 年 1 月 1 日。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Algebra.html")[代数]（已收入本文集的《代数》） \
对于能用代数签名描述的一阶 DSL，final 表示和 initial 表示都是初始代数，因而同构。

#link("https://okmij.org/ftp/tagless-final/InFin.hs")[`InFin.hs`]（8K） \
Haskell 代码，给出了两种表示的完整定义、几个解释器的例子、完整的双射及其复合。代码里还有几个具体的例子。

#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html#DSL-In")[作为嵌入式 DSL 的格式化 IO：initial 的观点]（已收入本文集的《类型安全的函数式格式化 IO》） \
#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html#DSL-FIn")[作为嵌入式 DSL 的格式化 IO：final 的观点]（已收入本文集的《类型安全的函数式格式化 IO》） \
一个对格式化模式的 DSL 做 initial 嵌入和 final 嵌入的例子

== 抽象范畴文法：自然语言的 tagless-final 风格

有类型的无标签解释把自然语言的形式和意义联系起来。一个抽象语法表达式，可以把它解释为一句话或一段文字，也可以把它解释为一个语义上的指称。类型（语言学里叫范畴）保证了形式、表达式和指称的良构性。从这个意义上说，有类型的无标签解释原来同抽象范畴文法（ACG）关系密切。

=== 参考文献

抽象范畴文法网页 \
#link("http://www.loria.fr/equipes/calligramme/acg")

Chung-chieh Shan: Translations. Blog post, August 17, 2007 \
#link("http://conway.rutgers.edu/~ccshan/wiki/blog/posts/Translations/")

#link("https://okmij.org/ftp/gengo/NASSLLI10/")[Lambda: the ultimate syntax-semantics interface]（已收入本文集的《Lambda：句法与语义的终极接口》）

== 有类型语言的无标签（分阶段）解释器类型类

我们演示一个有类型语言的#emph[无标签]（定义性）解释器，它用有类型的元语言实现，这门元语言就是带多参数类型类和函数依赖的 Haskell。解释器不用通用类型，不用类型标签，不用模式匹配。事实上，它甚至在#emph[语法上]就是全的。解释器支持异质的绑定环境，容许结果类型（函数式地）依赖于源项的结构。这个解释器其实是一个类型类：

```haskell
class Eval gamma exp result | gamma exp -> result where
  eval :: exp -> gamma -> result
```

我们的代码深受 Pasalic、Taha 和 Sheard 论分阶段的无标签解释器的那篇 ICFP 2002 论文的启发。要说有类型的解释中的标签问题，那篇论文讲得最清楚。虽说论文为了编写有类型的无标签解释器而开发了一门依赖类型语言 Meta-D，论文自己却给了我们一些暗示，说明依赖类型其实并非必需。关键的一句话是说用 singleton #emph[类型]而不是用项来给类型作索引。前者在现成的 Haskell 里就很容易实现。另一个提示见于引言：`eval` 函数看来有个麻烦，给字面常量表达式 `B 1` 求值时，它应该产生一个 `Int`；给项 `L "x" (Var "x")` 求值时，它又该产生一个函数。确实，没有哪个普通的函数能返回不同类型的值。可是重载的函数就能，例如 Haskell 的 `read`。

我们借助 Template Haskell 把无标签代码分阶段，以消除解释的开销。由于 Template Haskell 中的表达式没有类型，我们加了一层 newtype 包装来保存它们的类型。为了忠实于 Pasalic 等人的论文，我们的分阶段解释器只跟这些有类型的代码表达式打交道。Template Haskell 能把代码值打印出来，于是我们可以看到分阶段的结果：“编译过”的代码。具体来说，下面是那篇论文通篇使用的例子，以及用我们的分阶段解释器对它求值的结果：

```haskell
stest4 = show_tcode $ seval (L (TArr TInt TInt) (V Z)) HNil
   *Staged> stest4
   \x_0 -> x_0
```

果然没有标签。再做一个试验：

```haskell
stest3 = show_tcode $ seval (A (L TInt (V Z)) (B 2)) HNil
   *Staged> stest3
   (\x_0 -> x_0) 2#
```

把上面的 `TInt` 换成 `TArr TInt TInt`，就会在运行 `stest3` #emph[之前]得到一个类型错误：定类型的事确实是在元层面做的。

这份代码是在一门没有（显式）依赖类型的语言里定义无标签解释器的第一次尝试。后来我同 Jacques Carette 和单中杰合作，把这项工作继续做了下去。我们表明，只要换一下搭建对象语言的项所用的积木，把数据构造子换成构造子函数，编写有类型的解释器就会简单得多。

=== 版本

当前版本为 1.1，2006 年 8 月 17 日。

=== 参考文献

Emir Pasalic, Walid Taha, Tim Sheard: Tagless Staged Interpreters for Typed Languages. ICFP 2002

#link("https://okmij.org/ftp/tagless-final/Interp.hs")[`Interp.hs`]（3K） \
为上面那篇论文里的有类型语言（即用 de Bruijn 索引的简单类型 lambda 演算）写的无标签的有类型解释器。解释器有意仿照论文里的写法，连类型层面的函数 TypEval 也照搬了过来。代码几乎逐字实现了论文图 3 的 Meta-D 解释器和图 1 的定型规则——完全没有用依赖类型。

#link("https://okmij.org/ftp/tagless-final/Staged.hs")[`Staged.hs`]（3K） \
分阶段的无标签的有类型解释器

#link("https://okmij.org/ftp/Haskell/types.html#Prepose")[隐式配置——或者说，类型类反映类型的值]（已收入本文集的《近似的依赖类型程序设计》） \
（Haskell Workshop 2004。与单中杰的合作成果。） \
论文说明了在 2003 年的 Haskell，即用带函数依赖的多参数类型类扩充的 Haskell98 里，引入以 singleton 类型为索引的类型族是多么容易。
