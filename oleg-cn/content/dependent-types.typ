#import "../common.typ": *

= 近似的依赖类型程序设计 <oleg-dependent-types>

#note[原文：#link("https://okmij.org/ftp/Haskell/dependent-types.html")[Approximate Dependent-Type Programming]，作者最后更新于 2019 年 8 月 4 日。]

#note[原页面的目录还链接了本文集所收的《以数为参数的类型》《把类型类用到极致》中的“以类为参数的类，以及类型层面的对数”、《基于区域的资源管理》中的“在类型中跟踪动态值：安全加锁”、《Lambda 演算与 lambda 演算器》中的类型层面 lambda 演算器，以及 #link("https://okmij.org/ftp/typed-formatting/index.html")[Type-safe functional formatted IO]（类型安全的 printf/scanf）。目录中“标准近似”一项尚未写成。]

Haskell 不是依赖类型语言，至少不是按依赖类型来设计的。尽管如此，连 Haskell98 也容许某种形式的依赖类型，足以静态地防止恼人的“空列表的头部”错误。在引入带函数依赖的多参数类型类之后，人们很快（Hallgren，2001）就意识到可以用类型来计算。HList（2004）把整个列表库提升到了类型层面，打开了类型计算的闸门，一直到 SkewLists（Martinez 等人，PEPM 2013）和 RSA。后来有了类型族，用类型编程看上去就更像函数式程序设计了。2004 年，人们又有了另一个关键的认识：借助多态递归，可以在一族类型中动态地选择，使所选的类型实际上依赖于运行时的值。singleton 编程和 GADT 使这一模式臻于完善。“显然，主流的函数式语言（特别是 Haskell）以种种方式容许依赖类型的近似，许多程序员已经在实际使用它们了。”（Altenkirch 等人，2005）

本页综览依赖类型程序设计的各种近似。从中可以看到，Haskell 离依赖类型有多近，却又总是够不着。不必担心：事实证明，较粗糙的近似在实践中与那些笨重的方法同样有用，甚至更有用。

== 什么是依赖类型

像 `[a]` 这样的普通类型可以依赖于其他类型，在这里是列表元素的类型，但不依赖于这些元素的值或个数。依赖类型则确实依赖于这样的动态值。例如，有个函数把给定的值重复 `n` 次，组成列表。在假想的依赖类型 Haskell 中，它可以有如下签名

```haskell
        replicate :: (n::Nat) -> a -> List n a
```

`List n a` 是元素类型为 `a`、长度恰为 `n` 的列表的类型，其中 `n` 是非负整数 `Nat`。更确切地说，`List n a` 是一族类型（元素类型为 `a` 的各种长度的列表）；自然数 `n` 从这一族中选出一个成员：“在族内作下标”。这样的下标是依赖类型的常见表现形式之一。下标 `n` 是 `replicate` 的参数：它的值要到运行时真正执行 `replicate` 的某次应用时才会知道。

拼接以长度为下标的列表 `List n a` 的函数自然有如下签名：

```haskell
        append :: List n a -> List m a -> List (n+m) a
```

其中 `n+m` 是两个自然数 `n` 和 `m` 的普通加法。因此，不仅值可以出现在类型中，任意的表达式（项）也可以。把列表的长度放进类型，自有回报：`head` 和 `tail` 可以有如下签名：

```haskell
        head :: List (succ n) a -> a
        tail :: List (succ n) a -> List n a
```

这样一来，把它们应用于空列表就是类型不良的。取空列表的头部或尾部，是函数式程序设计中的 NullPointerException，同样臭名昭著；现在#emph[静态地]防止了这种错误。再也不必费力找出 `Prelude.head: empty list` 异常的位置，也不必琢磨在生产代码中怎样处理它：上面的 `head` 和 `tail` 不会抛出任何异常。

Curry–Howard 对应把类型看作命题，把程序看作证明。在简单类型系统中，类型（命题）由 `Int` 这样的类型常量（原子命题）通过函数箭头（蕴涵）、配对（合取）等组合而成。因此简单类型系统对应于命题逻辑。一阶谓词逻辑区分项（表示“事物”：某个论域的元素）和命题，后者陈述项的性质和项之间的关系。像 `Prime(n)` 这样的命题自然含有项，在这个例子中是 `n`。可见，依赖类型就是一阶谓词逻辑的 Curry–Howard 解释。所以，任何用一阶逻辑写成的程序规约都可以表达为依赖类型，交给编译器检查。“依赖类型的程序就其本性而言就是携带证明的代码。”（Altenkirch 等人）

应当把依赖类型（它依赖于动态值）与 `Maybe a` 这样的多态类型区分开来。前面例子中的类型 `List n a` 以值（列表的长度）和类型（元素的类型）为下标：它在 `n` 上是依赖的，在 `a` 上是多态的（或者用术语说是参数的）。在 Agda 中，`List` 的类型会是 `Nat -> Set -> Set`，这清楚地显示了依赖与参数多态之间的区别。`List` 的第一个参数是自然数，即论域 `Nat` 的元素。`List` 的第二个参数是一个 `Set`——它本身是一个命题。因此，参数多态通过 Curry–Howard 对应于二阶逻辑（的一个片段）。`List n a` 中两个参数性质不同，这带来了许多后果：由于列表的长度 `n` 是自然数，可以对它应用任何自然数上的运算，比如加法、加一、乘法等，前面 `append` 的例子就是这样。而对类型能做的事情就少得多了。列表的拼接以及许多类似的操作保持列表元素的类型，却改变列表的长度。

下面这个简单的例子说明依赖类型系统的主要问题，后文还会反复用到它：

```haskell
        pcomm :: Bool -> List n a -> List m a -> List (n+m) a
        pcomm b l1 l2 = if b then append l1 l2 else append l2 l1
```

类型检查器必须验证条件分支中的 `append l1 l2` 和 `append l2 l1` 具有相同的类型。回想 `append` 的签名，类型检查器必须确定 `n+m` 等于 `m+n`。而判定两个类型是否相同涉及判定两个表达式是否相等，这一般是不可判定的（想想函数或递归表达式）。还有一个更大的问题：在我们的例子中，`n` 和 `m` 只是变量，它们的值只有在运行时才知道。因此，在编译时运行的类型检查器必须在#emph[不]知道 `n` 和 `m` 的具体值的情况下，确定 `n+m` 等于 `m+n`。#emph[我们]知道自然数加法满足交换律，但类型检查器不知道。它通常也没有聪明到能从加法的定义推出交换律。因此，必须设法把交换律的#emph[证明]提供给类型检查器。用依赖类型编程，就要证明大量的定理。

=== 参考文献

Thorsten Altenkirch, Conor McBride, and James McKinna: Why Dependent Types Matter. April 2005 \
#link("http://www.cs.nott.ac.uk/~txa/publ/ydtm.pdf")

== 非空列表

在 Haskell 中取空列表的 `head` 或 `tail` 这样的错误，相当于 C/C++ 中解引用零指针或 Java 中的 `NullPointerException`。之所以会有这些错误，是因为函数的定义域比它的类型所示的要小。例如，从 `head` 的类型看，这个函数适用于任何列表；实际上，只有应用于非空列表才有意义。只要给函数 `head` 和 `tail` 更精确的类型，比如 `FullList a`，就能消除这类错误。Cyclone 和 Cw 这样的语言正是这样做的。

要强调的是，空列表头部错误#emph[现在]就可以消除，不需要对 Haskell 类型系统作任何修改，也不需要开发任何新工具。Haskell98 就已经能做到。同样的技术也适用于 OCaml，甚至 Java 和 C++。#emph[唯一]需要改进的，是人的思维方式和程序设计风格。

普通的列表可能为空，把满表看作与之不同的类型，确实会影响程序设计风格，但不必破坏现有的代码。新风格很容易逐步引入。它不仅安全，而且一切都写明了，列表处理算法也就更清楚易懂：哪些空列表检查是算法本身所要求的，哪些只是多余的安全检查，一目了然。下面看一些例子。

假设有如下接口

```haskell
        type FullList a -- 抽象的；实现见下文

        fromFL :: FullList a -> [a]

        indeedFL :: [a] -> w -> (FullList a -> w) -> w  -- 类似于 `maybe'

        headS :: FullList a -> a
        tailS :: FullList a -> [a]

        -- 往一般的表上添加东西，得到的肯定是非空表
        infixr 5 !:
        class Listable l where
            (!:) :: a -> l a -> FullList a
```

上面所有函数都是#emph[全的]：特别是 `headS` 和 `tailS`。操作 `fromFL` 忘掉列表是 `FullList`，得到普通的列表。应用 `headS []` 显然通不过类型检查。不那么明显的是，应用 `headS some_expression` 也通不过类型检查，除非能静态地保证 `some_expression` 产生的是 `FullList`。要得到这种保证，究竟是难是易？来看几个例子。第一个是累积式的列表反转函数，显式地使用 `head` 和 `tail`：

```haskell
        regular_reverse :: [a] -> [a]
        regular_reverse l = loop l []
         where
           loop [] accum = accum
           loop l  accum = loop (Prelude.tail l) (Prelude.head l : accum)
```

用安全的 head 和 tail 函数改写：

```haskell
        safe_reverse :: [a] -> [a]
        safe_reverse l = loop l []
         where
           loop l accum = indeedFL l accum $
                             (\l -> loop (tailS l) (headS l : accum))

        test1 = safe_reverse [1,2,3]
```

改写很直截了当：用 `indeedFL` 对参数列表作分情形分析，看它是否为空。按照算法，这个分析本来就非作不可。在非空的情形中，静态地知道 `l` 非空，因此 `headS` 和 `tailS` 的应用是良类型的。连类型检查器都能看出这一点。下面是另一个例子，想必不言自明。

```haskell
        safe_append :: [a] -> FullList a -> FullList a
        safe_append [] l    = l
        safe_append (h:t) l = h !: safe_append t l

        l1 :: FullList Int
        l1 = 1 !: 2 !: []

        -- 我们可以毫无问题地对两个 FullList 应用 safe_append
        test5 = tailS $ safe_append (fromFL l1) l1
        -- [2,1,2]
```

这种程序设计风格，以及向后兼容的问题（“是否必须重写所有代码？”），后面还要讨论。先来看实现。回想一下，目标是定义 `FullList` 类型，即保证非空的列表的类型。方法有两种，都很有启发性，一种特殊，一种一般。先看第一种：非空列表肯定至少有一个元素，那就把这个元素显式地单独存放：

```haskell
        data FullList a = FullList a [a]  -- 显式地带着表头

        fromFL :: FullList a -> [a]
        fromFL (FullList x l) = x : l

        headS :: FullList a -> a
        headS (FullList x _) = x

        tailS :: FullList a -> [a]
        tailS (FullList _ x) = x
```

接口中的其他函数同样直截了当，详见源代码。这个实现有一个无可争议的优点，就是显然正确：按照构造，`FullList` 表示的就是非空列表，没有任何前置条件，也没有任何保留。能找到这样一种数据结构，所需的性质内建于其中，由构造本身来保证，实在令人心满意足。说到这里，不禁让人想起 Chris Okasaki 的工作。

表示 `FullList` 还有另一种方法，它很容易推广到其他结构。

```haskell
        module NList (FullList, fromFL, headS, tailS, ...) where

        newtype FullList a = FullList [a]  -- 数据构造子不导出！
        fromFL (FullList x) = x

        -- 下面是_全_函数
        -- 它们保证是安全的，所以如果 GHC 提供了 unsafeHead# 和
        -- unsafeTail#，我们本可以使用它们。

        headS :: FullList a -> a
        headS (FullList (x:_)) = x

        tailS :: FullList a -> [a]
        tailS (FullList (_:x)) = x
```

这里引入抽象数据类型 `FullList`，说它是抽象的，是因为它的构造子（也叫 `FullList`）没有导出。要构造和操纵该类型的值，只能使用该模块导出的操作。所有导出的操作都确保 `FullList` 表示非空列表。

可以把抽象类型 `FullList` 看作代表“所表示的列表非空”这一命题（不变式）。现在有东西要证明了：必须手工或半自动地验证，模块 `NList` #emph[内部]所有返回类型为 `FullList` 的操作都遵守这个不变式，确保非空命题为真。一旦验证了这些导出的构造函数，所有消费 `FullList` 的操作，无论在 `NList` 之内还是之外，都可以放心地认定列表非空。因此，实现 `headS` 时有理由使用不安全的取头操作。在第一种实现中，`FullList` 表示非空列表是显然的，在这里则需要证明。幸而需要证明的，只是 `NList` 模块内部用到数据构造子 `FullList` 的那些操作。其他所有函数都只能调用 `NList` 的操作来产生 `FullList`，非空不变式自然成立，不需要证明。第二种实现的优点是很容易推广到 `ByteString`、`Text` 以及其他序列和汇集。数据构造子 `FullList` 只是一个 newtype 包装，没有运行时开销。因此，第二种实现#emph[不]牺牲效率，就保证了 head 和 tail 操作的安全。

在 Haskell-Cafe 上关于非空列表的旧讨论（2006 年）中，Jan-Willem Maessen 写道：“此外，我们有这么一大套很好用的、作用于普通列表的函数。可惜，把它们全部改写成也能作用于 NonEmptyList 或 MySpecialInvariantList 并不是一件小事。”向后兼容确实是一个严重的问题：新的程序设计风格再好，一想到要重写现有的代码，也会让人望而却步。假设有函数 `foo:: [a] -> [a]`（即使有它的代码，也不愿改动），而想写的东西类似这样

```haskell
        \l -> [head l, head (foo l)]
```

使用安全函数的第一次尝试

```haskell
        \l -> indeedFL l onempty (\l -> [headS l, headS (foo l)])
```

通不过类型检查：`foo` 应用于 `[a]` 而不是 `FullList a`；而且，`foo` 的结果不是 `headS` 所要求的 `FullList a`。第一个问题容易解决：`FullList a` 总可以用 `fromFL` 转换为一般的列表。我们坚持显式地写出 `fromFL`，这样类型系统就能保持简单，没有子类型和隐式强制转换。可以把它看作 `fromIntegral` 的类似物：只要代码中有不止一种整数（例如 `Int` 和 `Integer`，或者 `Int` 和 `CInt`），`fromIntegral` 也必须显式地写出来。

如果不确定 `foo` 是否把非空列表映射为非空列表，就真的应当处理空列表的情形：

```haskell
        \l -> indeedFL l onempty $
        \l -> [headS l, indeedFL (foo $ fromFL l) onempty' headS]
```

如果预感 `foo` 确实把非空列表映射为非空列表，但忙得没空去验证，可以写

```haskell
        \l -> indeedFL l onempty $
               \l -> [headS l, indeedFL (foo $ fromFL l) (error msg) headS]
          where msg = "I'm quite sure foo maps non-empty lists to " ++
                      "non-empty lists. I'll be darned if it doesn't."
```

这样代码就能跑起来了。也许将来某一天（在代码审查时？）别人会要求论证这个预感，形式化到什么程度，也由别人说了算，可以是非正式的论证，也可以是形式证明。如果论证失败，最好想想 `foo` 的结果为空时该怎么办。如果论证成功，就会获准在模块 `NList` 中添加如下定义：

```haskell
        nfoo (FullList x) = FullList $ foo x
```

此后就可以写

```haskell
        \l -> indeedFL l onempty (\l -> [headS l, headS (nfoo l)])
```

而不需要额外的空列表检查。

总之，这种程序设计风格不牺牲效率，就能确保安全。关键的思想是：关于数据的某些（可能相当复杂的）命题，只要为数极少的几个基本构造函数能保证，抽象数据类型就能处处保证。这个思想由来已久，Milner 和 Morris 在 1970 年代中期就提倡过。如果说这里有什么令人惊讶，那就是这种方法竟如此平凡。不禁要问：为什么大家不用这种风格编程呢？

=== 版本

当前版本为 2015 年 8 月；最初版本：2006 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/NList0.hs")[`NList0.hs`]（2K） \
#link("https://okmij.org/ftp/Haskell/NList.hs")[`NList.hs`]（2K） \
#link("https://okmij.org/ftp/Haskell/NListTest.hs")[`NListTest.hs`]（2K） \
库的两个完整实现以及测试

James H. Morris Jr.: Protection in Programming Languages \
Comm. of the ACM, 1973, V16, N1, pp. 15-21 \
#link("http://www.erights.org/history/morris73.pdf")

#link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html")[Lightweight static guarantees]（已收入本文集的《安全而高效，现在就能做到》）对这一技术更长的讲解、论证、形式化以及更复杂的例子

FullList 库最初于 2006 年 11 月在 Haskell-Cafe 上提出和讨论，后来在 Haskell Wiki 上作了总结 \
#link("https://www.haskell.org/haskellwiki/Non-empty_list") \
本文是扩充和细化了的版本。

== singleton 类型

用 Haskell 或 ML 的类型系统，可以表达 `P(t)` 形式的命题，其中 `t` 是一个类型或取遍类型的类型变量。看来无法表达这样的命题 `P(n)`，其中 `n` 取遍的是某个集合的各个成员（例如各个整数），而不是各种集合（例如整数的类型）。不过，有办法绕过这个限制，就是使用只有一个值居留的类型。例如：

```haskell
        data Zero   = Zero
        data Succ a = Succ a
```

这里，类型 `Zero` 只有一个（非底）值，类型 `Succ (Succ Zero)` 只有一个（非底）值，等等。因此这两个声明诱导出一族类型，它们与非负整数之间有直截了当的双射。这样就能在类型中表达关于整数的命题了：见下面的参考文献。

singleton 类型是由 Hayashi（1991）引入的，Xi 最早把它们用于依赖类型编程。

=== 参考文献

Matthias Blume: No-Longer-Foreign: Teaching an ML compiler to speak C “natively” \
In BABEL'01: First workshop on multi-language infrastructure and interoperability, September 2001, Firenze, Italy.

Hongwei Xi: Dependent Types in Practical Programming \
Ph.D thesis, Carnegie Mellon University, September 1998 \
#link("http://www.cs.bu.edu/~hwxi/")

#link("https://okmij.org/ftp/Haskell/number-parameterized-types.html")[Number-parameterized types]（已收入本文集的《以数为参数的类型》）with binary and decimal arithmetic

后文“隐式配置——或者说，类型类反映类型的值”一节 \
这篇论文用一族 singleton 类型来确保一个表达式中的模 `n` 运算都使用同一个模数值。模数本身不被显式地传来传去，它的值只在运行时才知道。

== 隐式配置——或者说，类型类反映类型的值

配置问题，是指怎样在整个程序中传播运行时的偏好设置，同时让多组并发的配置安全共存，静态地保证彼此隔离。这个问题在所有软件系统中都很常见，在 Haskell 中尤为突出，目前最流行的解决方案依赖于不安全的操作和编译指示。

我们只用类型类系统这类稳定且广泛实现的语言特性，在 Haskell 中解决了配置问题。项表达式引用运行时的配置参数，就像引用全局作用域中的编译时常量一样。这种方法不仅记法直观，静态地保证隔离，还能在运行时透明地分派到特化的代码，从而提高程序的性能。任何类型的配置数据都可以传播：数、字符串、`IO` 动作、多态函数、闭包和抽象数据类型。隐式传播配置的方法，以前在别的语言中也有，但都不能同样静态地保证隔离。

这个方案所依靠的技术，是借助多态递归和高秩多态，通过类型来传播值。这一技术本质上模拟了局部类型类实例声明，同时保持相干性。配置参数作为类型推断的一部分在整个代码中隐式地传播，而不是由程序员显式地传播。这一技术可以代替隐式参数，它可移植、相干而且直观。由此看来，也值得给 Haskell 加入局部实例，只要附加一个限制来保住主类型。

与单中杰的合作研究。

=== 版本

当前版本为 2004 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/tr-15-04.pdf")[`tr-15-04.pdf`]（252K） \
哈佛大学工程与应用科学部技术报告 TR-15-04 \
这是论文的扩展版，带有额外的附录。\
原论文发表于 Proceedings of the ACM SIGPLAN 2004 workshop on Haskell. Snowbird, Utah, USA -- September 22, 2004 -- ACM Press, pp. 33 - 44 \
#link("http://dx.doi.org/10.1145/1017472.1017481")[doi:10.1145/1017472.1017481] \
勘误：第 9 页上几处 `term4'` 应读作 `test4'`。

#link("https://okmij.org/ftp/Haskell/Prepose.hs")[`Prepose.hs`]（10K） \
论文的完整代码，已针对当前的 GHC 更新

== 强类型的异质汇集

异质汇集是一种能够存放不同类型数据的数据类型，同时提供查找、更新、迭代等操作。异质汇集有多种，在表示、不变式和访问操作上各不相同。HList 是处理强类型异质汇集的 Haskell 库，其中包括开放的可扩展记录，记录的标签是一等的、可重用的，而且只在编译时存在。HList 还包括记录的对偶：可扩展的多态变体，即开放并。HList 让用户能表述可静态检查的约束：例如，汇集中任何两个元素的类型都不能相同（这样元素就可以无歧义地按类型索引）。

我们和其他人已经把 HList 用于 Haskell 中类型安全的数据库访问。基于 HList 的记录构成了 OOHaskell 的基础。HList 正被用于 AspectAG（属性文法的有类型 EDSL）以及 HaskellDB。HList 库依赖于 Haskell 2010 的常见扩展。我们的探索引出了关于 Haskell 类型系统的有趣问题，特别是怎样避免重叠的实例，怎样具体化类型相等和类型合一。

与 Ralf Laemmel 和 Keean Schupke 的合作研究，最近还有 Adam Vogt。

2012 年 10 月的版本标志着一次重大重写的开始，以利用 GHC 7.4+ 提供的更花哨的类型。HList 现在依赖于原生的类型层面布尔值、自然数和列表，以及 kind 多态。许多操作实现为类型函数。另一个值得注意的新增内容是异质列表的 unfold，用来实现投影和拆分。更多的计算移到了类型层面，没有运行时开销。

=== 版本

当前版本为 2012 年 10 月。

=== 参考文献

Hackage 上的 HList \
#link("http://hackage.haskell.org/package/HList")

#link("https://okmij.org/ftp/Haskell/HList-ext.pdf")[`HList-ext.pdf`]（166K） \
CWI Technical report SEN-E0420, ISSN 1386-369X, CWI, Amsterdam, August 2004 \
这是原发表于 Proceedings of the ACM SIGPLAN 2004 workshop on Haskell（Snowbird, Utah, USA -- September 22, 2004 -- ACM Press, pp. 96 - 107）的论文的扩展版（带附录）\
#link("http://doi.acm.org/10.1145/1017472.1017488")[doi:10.1145/1017472.1017488]

== 可计算类型的应用

我们以前介绍过一种计算类型的函数式语言，并用 Haskell 类型类实现了它。实现平凡得很，因为所有的工作都由类型检查器完成。现在来演示可计算类型的应用：给项赋予签名，以及驱动重载函数的选择。一个例子计算出一个复杂的 XML 类型，并把 `read` 函数实例化为只读取那种形状的树。

我们实现了 Cardelli 的例子，即类型函数 `Prop`，其中 `Prop(n)` 是 n 元命题的类型。例如，`Prop(3)` 是类型 `Bool -> Bool -> Bool -> Bool`。类型函数 `Prop` 和 `Fib` 复合之后，得到 kind 为 `NAT ->Type` 的类型函数 `StrangeProp`：`StrangeProp(n)` 是元数为 `fib(n)` 的命题的类型。不仅 `(a->)`，连 `(->a)` 也用作一元类型函数。前者就是 `(->) a`；后者人们以前认为无法在 Haskell 中表达，现在只需写成 `(flip (->) a)`。

可见定义类型层面的抽象有两种方式：一是类型层面演算中的“lambda 项”，即形如 `(F t)` 的类型；二是多态类型，即 Haskell 原生的类型抽象。类型抽象/实例化与函数抽象/应用相互对应，因此这两种方式有着深刻的联系。

=== 版本

当前版本为 1.1，2006 年 9 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TypeFN.lhs")[`TypeFN.lhs`]（已收入本文集的《可计算的类型（二）：翻转箭头》）（8K） \
类型函数及其应用的文学式 Haskell 代码 \
它以 On computable types. II. Flipping the arrow 为题发表在 Haskell 邮件列表上，2006 年 9 月 14 日星期四 19:37:19 -0700 (PDT)

#link("https://okmij.org/ftp/Haskell/TypeLC.lhs")[`TypeLC.lhs`]（已收入本文集的《可计算的类型（一）：有类型的 lambda 与类型闭包》）（9K） \
类型上的 lambda 演算器：编写类型层面函数并对其求值 \
一种类型层面的函数式语言，其记法类似于带分情形、不动点递归等的 lambda 演算。除去一些语法上的点缀，类型函数的语言很像纯 Haskell。

Luca Cardelli: Phase Distinctions in Type Theory. Unpublished manuscript, 1988 \
#link("http://lucacardelli.name/Papers/PhaseDistinctions.pdf")

Simon Peyton Jones and Erik Meijer: Henk: A Typed Intermediate Language
