#import "../common.typ": *

= 类型杂谈 <oleg-types-misc>

#note[原文：#link("https://okmij.org/ftp/Computation/types.html")[Types]，作者最后更新于 2021 年 1 月 1 日。]

- #link("https://okmij.org/ftp/ML/generalization.html")[OCaml 类型检查器如何工作——兼谈多态与垃圾回收的共通之处]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/typeclass.html")[类型类的实现与理解]（已收入本文集）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[把类型解释为抽象值：Hindley–Milner 类型推断教程]（已收入本文集）
- #link("https://okmij.org/ftp/Computation/extra-polymorphism.html#injectivity")[Leibniz 相等终究可以做成单射的]（已收入本文集的《较简单类型语言中的高级多态》）
- #link("https://okmij.org/ftp/Computation/extra-polymorphism.html")[较简单类型语言中的高级多态]（已收入本文集）
- #link("https://okmij.org/ftp/meta-programming/calculi.html#staged-poly-gen")[let 多态、值限制及其放宽的动机与发展]（已收入本文集的《可靠的代码生成：定义、模型、挑战》）
- 不玩花招的会话类型
- 类型推断与不死的代码
- 作为小步抽象求值的类型检查
- 一等内存的挑战
- #link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html")[轻量级静态保证]（已收入本文集的《安全而高效，现在就能做到》）
- #link("https://okmij.org/ftp/Haskell/types.html")[Haskell 中引人入胜的类型]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）：依赖类型、高秩类型、存在类型等，以及 Haskell 中类型层面的逻辑程序设计
- #link("https://okmij.org/ftp/ML/canonical.html")[Canonical structures]（已收入本文集的《Canonical structures：可编程的类型类与 implicits》）：可编程的重载解析
- #link("https://okmij.org/ftp/Haskell/extensible/")[可扩展效应与可扩展的类型状态]（已收入本文集的《可扩展效应：单子变换器的替代方案》）
- #link("https://okmij.org/ftp/Haskell/types.html#stanamic-AVL")[多态的、静动结合地平衡的 AVL 树]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）
- #link("https://okmij.org/ftp/typed-formatting/index.html#dep-type")[以类型安全的 printf 为例，谈真正的依赖类型与仿造依赖类型]（已收入本文集的《类型安全的函数式格式化 IO》）
- #link("https://okmij.org/ftp/Computation/lambda-calc.html#haskell-type-level")[抽象与多态]（已收入本文集的《Lambda 演算与 lambda 演算器》）：三行 Haskell 写成的类型层面的 lambda 演算器
- 直觉主义逻辑与经典逻辑中的逆向类型检查与定理证明
- #link("https://okmij.org/ftp/Haskell/number-parameterized-types.html")[以数为参数的类型与十进制类型算术]（已收入本文集的《以数为参数的类型》）
- #link("https://okmij.org/ftp/formalizations/index.html#type-soundness-small-step")[类型可靠性的语法方法：Twelf 中的证明]（已收入本文集的《语言的形式化与类型可靠性等元理论证明的机械化》）
- #link("https://okmij.org/ftp/ML/first-class-modules/")[一等模块：Leibniz 相等、GADT 与泛型程序设计]（已收入本文集的《一等模块：隐藏的威力与诱人的前景》）
- #link("https://okmij.org/ftp/Computation/Existentials.html")[用同构的简单类型表示存在数据类型]（已收入本文集）
- 如何具体化新鲜的类型变量？
- #link("https://okmij.org/ftp/cpp-digest/poly-list.html")[不用强制类型转换，在 ANSI C 中实现全称多态的表与多态的 FOLD]（已收入本文集的《C 中真正的多态表》）
- #link("https://okmij.org/ftp/tagless-final/")[有类型的 tagless 解释与有类型的编译]（已收入本文集的《tagless-final 风格》）：类型检查、分阶段与依赖类型

== 作为小步抽象求值的类型检查

我们阐述一种观点：把类型检查看作对“抽象值”的求值。动态语义，即求值，处理的是像 0、1 等这样的（动态）值；而静态语义，即类型检查，处理的是像 `int` 这样的近似。如果一个类型系统正确地近似动态行为并预言其结果，它就是可靠的：如果静态语义预言一个项具有类型 `int`，那么对这个项作动态求值，只要求值终止，就会得到一个整数。

常规的类型检查是抽象的大步求值：要找出一个表达式的类型，我们把它的直接子项完全“求值”为它们的类型。我们提出一种不同的类型检查，它是抽象的小步求值：它把表达式拉开（一语双关：参见 Huet 的 zipper）为一个上下文和一个可约式。论文中的类型检查算法用 Twelf 实现；完整代码可以获取。特别是，注释详尽的文件 `lfix-calc.elf` 作为介绍和比较，实现了简单类型 lambda 演算的小步类型检查。

小步类型检查的好处是，由于它“追随”控制流，因而更适合带效应的计算。更有意思的结果源于这样一点：静态求值与动态求值不同，它会深入“lambda 之下”。因此，小步静态求值上下文是一个绑定上下文。

冒号成了新的推导符！由于求值上下文既不满足交换律也不满足结合律，而是受聚焦规则的支配，我们得到了一个可以表达各种子结构逻辑和模态逻辑的框架。

与 Chung-chieh Shan 的合作研究。

=== 版本

当前版本为 1.1，2007 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/index.html#delimcc-type")[A Substructural Type System for Delimited Continuations]（已收入本文集的《Continuation 与定界控制》） \
这篇论文在为动态定界 continuation 设计第一个可靠的类型系统时，引入了小步类型检查。

#link("https://okmij.org/ftp/Computation/small-step-typechecking.tar.gz")[`small-step-typechecking.tar.gz`]（10K） \
带注释的 Twelf 代码，含若干小步类型检查算法和许多示例推导。

指称语境中的抽象解释：\
Patrick Cousot: Types as abstract interpretations. POPL 1997, 316-331.

作为逻辑程序开发辅助手段的抽象解释：\
Manuel Hermenegildo, Germán Puebla, and Francisco Bueno: Using global analysis, partial specifications, and an extensible assertion language for program validation and debugging. \
In: The logic programming paradigm: A 25-year perspective, ed. Krzysztof R. Apt, Victor W. Marek, Mirek Truszczynski, and David S. Warren, 161-192, 1999. Berlin: Springer-Verlag.

#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[Interpreting types as abstract values:]（已收入本文集的《把类型解释为抽象值：Hindley–Milner 类型推断教程》） A tutorial on Hindley-Milner type inference

== 不玩花招的会话类型

普通类型近似的是结果，会话类型近似的是计算之间的通信。会话类型之所以吸引人，是因为它们可以静态地推断/检查，而且会话类型良好的程序“不会出错”：计算不会发送对方没有准备好处理的数据或命令，也不会试图使用已关闭或已委托出去的通道。

会话类型是类型状态的一种形式：它们不仅描述现在要通信什么，还描述接下来要通信什么。在 OCaml 这样的普通程序设计语言中编写会话类型程序，需要非同寻常的机巧来模拟类型层面的计算和线性定型——这意味着实现和错误消息都非常难懂。这让人时时想起 C++ 的模板元编程。

我们提出一个系统，探索一种非常不同的会话定型方法：把类型层面的花招降为普通的编程，同时保持静态保证。错误消息详细且可定制，还可以用普通的调试器来调查会话类型问题。我们的系统是 OCaml 中一个面向服务编程的二元会话类型 DSL，支持多个通信通道、内部选择和外部选择、递归以及通道委托。

关键思想是分阶段：生成器中普通的运行时检查，从被生成程序的角度看，扮演了“类型检查”的角色。对后者来说是花哨类型的东西，对生成器来说只是普通的数据。

与岐阜大学的今井敬吾（Keigo Imai）的合作研究。

=== 版本

当前版本为 2020 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/sessions/description.pdf")[`description.pdf`]（332K） \
发表于 Lecture Notes in Computer Science, vol 12073, pp. 66-87, 2020 的论文 #link("http://doi.org/10.1007/978-3-030-59025-3_5")[doi:10.1007/978-3-030-59025-3_5]

#link("https://okmij.org/ftp/meta-programming/sessions/flops2020-slides.pdf")[`flops2020-slides.pdf`]（790K） \
今井敬吾在 Functional and Logic Programming（FLOPS）2020 上所作报告的幻灯片。2020 年 9 月 15 日

#link("https://okmij.org/ftp/meta-programming/sessions/0README.dr")[`0README.dr`]（2K） \
当前代码的索引：用于通信进程的嵌入式 DSL；包括通道委托在内的几个例子；带会话类型推断和进程代码生成的 DSL 实现。

#link("https://okmij.org/ftp/meta-programming/sessions/ppl-poster.pdf")[`ppl-poster.pdf`]（90K） \
Programming and Programming Languages 研讨会 PPL 2019 上的海报。2019 年 3 月 6–8 日，志户平温泉（日本岩手县花卷市）。

== 一等内存的挑战

#emph[一等内存]（或者说一等存储）是表示一块可变内存区域的程序值。换句话说，它是一组可变单元——带有分配新单元、读取和更新单元内容的接口。一等内存有助于实现带版本的数组、重放调试和嵌套事务（Morrisett，1993）等等。它在非确定性程序设计和概率程序设计中特别有用。非确定性选择在许多方面类似于 Unix 的 `fork(2)`，把当前的计算进程分裂为几个，每个选择分支一个。每个进程有自己的内存，其内容继承自父进程，但可以变更而不影响其他进程——从而确保相互独立的非确定性选择确实被独立地求值。和在 Unix 中一样，复制进程内存最好惰性地进行，即“写时复制”。为了管理进程内存和写时复制，Unix 内核维护一个专门的数据结构。一等内存就像这样的数据结构，让普通程序员也能做内核那样的内存管理。

一等内存至少有如下接口（下面用 Haskell 描述）：

```haskell
        type Memory       -- 一等内存的抽象类型
        empty :: Memory        -- 分配新的、初始为空的内存
        size  :: Memory -> Int -- 取得当前内存大小（已分配单元的个数）

        type Ref a        -- 对存放类型为 a 的值的内存单元的抽象引用
        new  :: a -> Memory -> (Ref a, Memory)
        get  :: Ref a -> Memory -> a
        set  :: Ref a -> a -> Memory -> Memory
```

这个接口类似于熟悉的 `Data.STRef` 接口，后者有 `newSTRef`、`readSTRef`、`writeSTRef` 操作。不过，我们的 `new`、`get` 和 `set` 显式地使用单元所在（或将在）的 `Memory`。

这个接口附带一个性能要求：`get` 和 `set` 的执行时间（更确切地说，对真实计算机内存的访问次数）不应超过一个小常数。换句话说，`Memory` 的实现至少应当和 `Data.IntMap` trie 一样高效。

挑战在于高效地实现这个接口——同时静态地保证一定程度的正确性。正确的实现应当满足熟悉的定律：

```haskell
        let (r,m') = new x m in get r m'  === x           for all x.
        let m' = set r' x m in get r m'   === get r m     if r /= r', r' exists
        let m' = set r x m  in get r m'   === x           if r exists
        let m' = set r x m in set r y m'  === set r y m
```

也就是说：存进去什么就取出什么；存入一个内存单元会覆盖它先前的值，而不影响其他单元。在类型中确保这些定律，似乎需要过于复杂而不实用的类型系统。不过，我们希望类型至少能保证这些定律的一个近似，其中 `===` 理解为把同一类型的所有值都等同起来。换句话说，我们想确保对现有引用的 `get` 和 `set` 是#emph[全的]并且保持类型。我们想用类型使正确性保证连编译器都看得清楚，这样编译器就能优化掉多余的检查。实现具有这种定型保证的实用一等内存，仍然是一个悬而未决的挑战。

我们来考虑一个直截了当的非解决方案。回想一下，`Memory` 应当存放任意类型的值。第一反应是把内存单元表示为 `Dynamic`，即“动态类型的”值。于是有实现

```haskell
        type Memory = IntMap Int Dynamic
        type Ref a  = Int
```

即从位置（`Int`）到#emph[某种]类型的值的有穷映射。可惜，从这个 `Dynamic` 引用单元读取的操作 `fromDynamic :: Dynamic -> Maybe a` 是部分的。`Dynamic` 存放一个值及其类型的表示；`fromDynamic` 检查所请求的结果类型 `a`（的表示）是否与所存值的类型（表示）匹配。试图从 `Dynamic` 中取出与所存类型不同的值会返回 `Nothing`。在正确实现的 `Memory` 中，对现有引用的 `get` 是全的并且保持类型。因此，`fromDynamic` 的类型匹配检查应当总是成功，因而是多余的。`Dynamic` 表示不能令人满意，因为它强加了一个永远不应失败的运行时检查。再说一遍，挑战在于静态地确保正确性，避免运行时断言。

除了性能，`Dynamic` 在理论上也不能令人满意。`Dynamic` 存放一个值及其类型的表示。另一方面，内存地址——内存单元的位置——唯一地标识一个单元，也唯一地描述了所存值的类型。也就是说，在给定的 `Memory` 中，位置本身就是一个类型表示：位置相等蕴涵类型相等。因此，`Dynamic` 中使用的类型表示是多余的。

避免多余检查的务实办法是使用 `unsafeCoerce`。它虽然有助于性能，却迫使我们依赖纸笔的正确性证明。我们最好在证明中不犯任何错误，否则就有段错误的风险。

我们来回顾一下纸笔正确性论证的大纲，看看为什么它这么难用类型来表达。首先，引用单元的类型 `Ref a` 包括所存值的类型。`new`、`get` 和 `set` 的类型签名表明，一旦创建了存放某个类型 `a` 的值的引用 `r`，`get r` 和 `set r` 就只能读写该类型 `a` 的值。要完成证明，我们必须检查 `new x m` 创建的引用 `r` 是“新鲜的”——它命名的单元不同于父内存 `m` 中的任何单元——并且 `get r m'` 和 `set r y m'` 确实访问的就是那个单元 `r`。因此，`get` 和 `set` 的正确性系于第三个函数 `new`：`new` 必须确实创建新鲜的引用。在类型中表达并利用这一新鲜性质，才是真正的挑战。

=== 参考文献

J. Gregory Morrisett: Refining First-Class Stores \
ACM SIGPLAN Workshop on State in Programming Languages, 1993

#link("https://okmij.org/ftp/Computation/Memory.hs")[`Memory.hs`]（4K） \
概率程序设计语言 Hakaru10 中使用的一等内存模块 \
在这个实现中，引用 Ref 充当所存值的缓存。

#link("https://okmij.org/ftp/kakuritu/Hansei.html#ML2010")[Probabilistic programming using first-class stores and first-class continuations]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）

== 类型推断与不死的代码

类型推断一般是非组合的：它依赖于上下文。类 Hindley–Milner 的类型推断，特别是在它“收集约束再求解”的表述中，明确地设计成让上下文影响/决定像裸变量这样的表达式的类型。尽管如此，类型推断的非组合性有时确实让我们措手不及。例如，“显然已死”的良类型代码影响了一个表达式的可定型性——甚至影响了它的结果。本文来自与 Andreas Abel 的一场讨论，讨论始于 2012 年 7 月的 Haskell-Cafe 邮件列表。他提到希望把讨论中提出的例子保存下来。本文就是为了满足这个愿望——收集、扩充、润色这些例子，并指出它们之间的联系。

“死代码”一般是指对表达式的结果没有任何信息流——既没有数据流也没有控制流——的子表达式。在本文中，我们特指无关的定义：良类型、无副作用、对所关心的表达式没有任何信息流的定义；所定义的标识符不出现、甚至不可能出现在所讨论的表达式中。

我们从最简单的、众所周知的例子开始：一个无关的定义使一个表达式无法定型。在任何带类 Hindley–Milner 推断的语言中，人们肯定都见过这样的例子。为了具体起见，我们使用下面这个 OCaml 的简单子集：

```ocaml
        let exp =
            let id = fun u -> u in
            let f = id id in
            let z = fun () -> f true in
            f 1
```

这段代码通不过类型检查，类型错误报告在 `f 1` 处。然而，如果去掉 `z` 的定义——它显然不出现在 `f 1` 中——后一个表达式就成为良类型的了。

练习：还有什么（从动态语义的角度看）有效的变换能使 `exp` 成为良类型的？

在 Haskell98 及以上版本中，类似的问题通常与臭名昭著的 MonomorphismRestriction（单态限制）联系在一起：

```haskell
        f = print
        exp = f 1
        z = f True
```

上面的代码通不过类型检查，编译器指责的是 `f 1` 中的 `1`。`z` 的定义显然与 `exp` 无关（在实际的程序中，它可能出现在程序往下很多行的地方）。然而如果去掉这个定义，程序就能通过类型检查并运行。虽然 MonomorphismRestriction 常常是罪魁祸首，但并不总是怪它。例如：

```haskell
        exp = do
          f <- return id
          r <- return (f 1)
          z <- return (f True)
          print r
```

虽然 `z` 是在 `r` 之后绑定的，它还是设法让类型检查器抱怨 `r` 的定义，具体说是字面量 `1`。这一次，问题与 MonomorphismRestriction 无关，也与有没有显式类型签名无关。

在所有这些例子中，`f` 的类型无法从它的定义完全确定；我们需要知道使用它的上下文。死代码——`z` 的定义——虽然对 `exp` 的结果毫无贡献，却在一个（从活代码的角度看）“误导性的”上下文中使用了 `f`，从而导致类型错误。值得思考一下，为什么类型错误报告在“活”的表达式中而不是在死代码中（即使死代码出现在活代码之后）。

不那么为人所知的大概是，死代码可以有相反的效果：去掉它会使程序无法定型。就计算及其结果而言，这样的代码什么也没做。然而，从类型检查器的角度看，它做了有用的事。例如，下面的程序可以成功编译。

```ocaml
        let id = fun u -> u
        let f  = id id
        let exp x = f x

        let z () = f True
```

如果去掉 `z` 的定义，它就编译不了了：编译器会指责 `f` 的定义，说它的类型“包含无法泛化的类型变量”。下面是 Haskell98 中的一个类似例子：

```haskell
        main = do
          x <- return []
          print (x == x)
          let z = (x == "")
          return ()
```

按原样写，它能通过类型检查并运行。如果删掉看似无关（而且绑定在后）的 `z` 的定义，类型检查器就会抱怨“Ambiguous type variable ‘t0’ arising from a use of ‘==’ in x==x”。有时死者可以通过约束生者来帮助生者。

最令人惊讶的是，死代码可以影响程序的结果——即使它根本没有被执行。下面是一个 Haskell98 的例子：

```haskell
        instance Num Char
        main = do
          x <- return []
          print x
          let y = abs (head x)
          let z = (x == "")
          return ()
```

按原样写，程序打印 `""`。如果去掉无关的 `z` 定义，打印的结果就变成 `[]`。顺带一提，这个程序还有另一个无关的定义，即 `y` 的定义。如果去掉它会发生什么？

下面是一个更简单的 Haskell98 例子，它提炼了 Andreas Abel 的学生在某段与图形有关的代码中做 RGB 转换时遇到的问题。这不只是一个学术问题。

```haskell
        main = do
          x <- return (2^65)
          print (x == 0)
          let z = x > length []
          return ()
```

程序打印 `True`；如果去掉 `z` 的定义，结果就变成 `False`。

类型推断本身对上下文敏感，这不应令人惊讶。类型推断在本质上是猜测每个子表达式的类型，以使整个表达式可定型。使算法成为确定性的，是“惰性猜测”：用一个新鲜的类型变量来表示猜测。随着推断的进行，看到的上下文越来越多，但愿总会有某样东西告诉我们，该用哪个具体类型来代换这个类型变量。

我们所有例子背后的问题，在于所引入的类型变量的作用域。一个“自然的”作用域是当前定义的作用域：let 绑定。如果在对定义的类型检查结束时还有一些类型变量未确定，就对它们作泛化。如果泛化不可能/不适用呢？一种设计选择是以类型不良为由拒绝这个定义。正如 Andreas Abel 所指出的，Agda 实际上就是这么做的。MetaOCaml 也是如此，不过针对的是生成代码中的变量；一旦发现某个变量离开了它预定的绑定者的作用域，代码生成过程就会终止。

我猜，语言设计者认为把类型变量限制在程序定义的作用域内太过严苛了。他们允许类型变量漂浮到更大的上下文中，希望最终能为它们找到具体类型。因此，所定义的标识符的类型不仅由它的定义决定，还由它的使用决定。这就是某些人，特别是 Andreas Abel，认为不可接受的非组合性。不过，Haskell 和 OCaml 确实对类型变量施加了一个严格的界限：编译单元。如果在整个单元类型检查完毕时，还有一些变量未被绑定也未被泛化，就必须做点什么。OCaml 编译器拒绝这个单元。Haskell 尝试应用类型默认规则；如果这些规则也无济于事，就宣布程序有歧义。

大多数时候，非组合性是“良性的”——标识符的使用上下文如果相互冲突，可能使程序无法定型，但不会改变其结果。然而，当类型默认、反射、重叠实例等登场时，我们就会遇到真正的意外了。

=== 参考文献

关于 MonomorphismRestriction 的 Haskell Wiki 页面收集了这个 Haskell 特性引起的更多意外 \
#link("https://wiki.haskell.org/Monomorphism_restriction")

#link("https://okmij.org/ftp/meta-programming/calculi.html#refined-classif")[Refined Environment Classifiers: Type- and Scope-Safe Code Generation with Mutable Cells]（已收入本文集的《细化的环境分类器：用可变单元生成类型安全、作用域安全的代码》） \
类型变量全局的、不受限制的作用域，与生成代码中的变量名有许多共同之处。所引论文中开发的演算 `<NJ>` 用一个特殊的“名字堆”来跟踪这种未来阶段的名字。

== 直觉主义逻辑与经典逻辑中的逆向类型检查与定理证明

一个具有一等关系和完备判定过程的逻辑程序设计系统（例如 Kanren），可以为一个带多态 let、和与积的语言定义纯 Hindley–Milner 类型检查#emph[关系]。类型检查关系把一个项与它的类型联系起来：给定一个项，我们得到它的类型。它也可以反过来工作：给定一个类型，我们可以得到具有这个类型的项。或者，我们可以给出一个带空白的项和一个带空白的类型，让这个关系把空白填上。

下面的代码实现了这一方法。我们用 Scheme 记法表示源语言（我们同样可以支持类似 ML 或 Haskell 的记法）。类型项的记法是中缀的，箭头右结合。作为例子，文件 type-inference.scm 的末尾展示了如何从 `call/cc`、`shift` 和 `reset` 在 continuation 单子中的类型推导出这些操作本身。给定类型：

```scheme
        (define (cont a r) `((,a -> . ,r) -> . ,r))
        (((a -> . ,(cont 'b 'r)) -> . ,(cont 'b 'b)) -> . ,(cont 'a 'b))
```

不到 2 毫秒，我们就得到了 shift 的项：

```scheme
        (lambda (_.0) (lambda (_.1)
                       ((_.0 (lambda (_.2) (lambda (_.3) (_.3 (_.1 _.2)))))
                         (lambda (_.4) _.4))))
```

根据 Curry–Howard 对应，为一个类型确定一个项就等于证明一条定理——就我们的语言而言，是在直觉主义逻辑中。我们用类型来表述命题，例如：

```scheme
        (define (neg x) `(,x -> . F))
        (,(neg '(a * b)) -> . ,(neg (neg `(,(neg 'a) + ,(neg 'b)))))
```

这是 de Morgan 律的一个方向。在直觉主义逻辑中，de Morgan 律要复杂一些：

```
        NOT (A & B) == NOTNOT (NOT A | NOT B)
```

系统给出了相应的项，即证明：

```scheme
        (lambda (_.0)
           (lambda (_.1)
             (_.1 (inl (lambda (_.2)
                         (_.1 (inr (lambda (_.3) (_.0 (cons _.2 _.3))))))))))
```

借助双重否定（又称 CPS）翻译，这个逆类型检查器也可以证明经典逻辑中的定理。我们表述命题：

```scheme
        (neg (neg `(,(neg 'a) + ,(neg (neg 'a)))))
```

在 403 毫秒内得到它的证明：

```scheme
        (lambda (_.0) (_.0 (inr (lambda (_.1) (_.0 (inl _.1))))))
```

这个命题是排中律在双重否定翻译下的陈述。

程序设计语言确实可以帮助研究逻辑。

=== 版本

当前版本为 1.2，2006 年 1 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/type-inference.scm")[`type-inference.scm`]（19K） \
纯 Hindley–Milner 类型推断#emph[关系]的 Kanren 代码，这个关系把带不动点、多态 `let`、和与积的 lambda 演算中的项与它的类型联系起来。代码含有许多注释，解释了记法、类型检查关系的增量式组合，以及如何利用 Kanren 关系的一等地位对多态 `let` 作类型检查。

#link("https://okmij.org/ftp/Scheme/logic.scm")[`logic.scm`]（9K） \
Kanren 代码，说明如何把逆类型检查器应用于证明直觉主义逻辑和经典逻辑中的定理。

#link("https://okmij.org/ftp/Haskell/types.html#de-typechecker")[Reversing Haskell typechecker]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）

利用约束、背景知识、启发式方法或训练集，从程序的不完全规约（比如类型）推导出程序，是归纳程序设计的主题 \
#link("http://www.inductive-programming.org")

== 如何具体化新鲜的类型变量？

为了对秩 2 多态的一次使用作类型检查，类型检查器按照全称引入的证明规则，生成（`gensym`）一个新鲜的类型变量并监视它的作用域。正是由于这种实现方式，秩 2 多态被用来（有人会说被滥用来）表达静态能力，静态地保证各种各样的安全性质，包括：

- 可变状态线程的隔离，
- 数组下标的边界，
- 文件句柄等资源的有序访问和及时释放，
- 在操纵开放代码的同时只对封闭代码求值，
- 生成代码中变量的词法作用域，以及
- 自动微分中扰动变量的区分。

在每一种应用中，类型检查器生成的新鲜类型似乎都反映了程序在运行时生成的新鲜值。例如，在把代码生成为一阶数据结构时，我们不仅在类型层面需要 gensym 来确保词法作用域，在值层面也需要它来造出唯一的具体变量名。这种反映不过是多余的编码——依赖类型能否揭示这一点并把它消除？换句话说，生成新鲜值的代码能否在类型检查时重用，以更直接地保证它们的安全性质？特别是，生成的类型只是隐式地新鲜，没有配备任何操作；而生成的值是显式地新鲜，配备了比较之类的操作。我们能否用生成的变量名来自动完成弱化？

与 Chung-chieh Shan 的合作研究。

=== 参考文献

Chung-chieh Shan：在关于依赖类型程序设计的湘南研讨会 007 上的报告。日本湘南国际村中心，2011 年 9 月 15 日。

#link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html")[Lightweight Static Guarantees]（已收入本文集） \
#link("https://okmij.org/ftp/Haskell/regions.html#light-weight")[Lightweight monadic regions]（已收入本文集的《基于区域的资源管理》） \
新鲜类型变量的几个应用，不算 ST 单子
