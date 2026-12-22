#import "../common.typ": *

= Haskell 程序设计：引人入胜的类型 <oleg-haskell-types>

#note[原文：#link("https://okmij.org/ftp/Haskell/types.html")[Haskell Programming: Attractive Types]，作者最后更新于 2019 年 8 月 4 日。原页面开头是作者网站上关于 Haskell 类型的文章的目录，其中已收入本文集的有《基于区域的资源管理》《拓展类型类》《如何限制一个单子而不破坏它》《多变元函数与关键字参数：对上下文的类型做模式匹配》《非直谓性 + 单射性 + 类型分情形分析 = 不一致（Russell 悖论）》《类型类的实现与理解》《类型相等谓词：从 OverlappingInstances 到克服它》《较简单类型语言中的高级多态》《以数为参数的类型》《Lambda 演算与 lambda 演算器》等。下面只译本页自己的各节。]

#quote(block: true)[
Haskell 已经成为高级类型技巧的实验室和游乐场 \
——Simon Peyton Jones：Wearing the hair shirt: a retrospective on Haskell。POPL 2003 特邀报告。
]

== 除了值递归，通往不动点组合子的许多途径

Haskell 的值层面递归是内建的：定义隐含地就是递归的。因此，显式的多态不动点组合子可以简单地定义为

```haskell
         fix :: (a -> a) -> a
         fix f = f (fix f)
```

即使没有值层面的递归，我们仍然可以在 Haskell 中安全地定义多态不动点组合子。事实上有五种不同的方式，都无需借助任何不安全的操作。同构递归数据类型是通往 `fix` 的一条众所周知的途径。不那么为人所知的是用类型类或类型族。惰性 `ST` 的方法最令人费解：对引用单元的读取似乎发生在纯代码中。

说得不客气些，Haskell 作为一种逻辑，不一致的方式不止两种。

=== 版本

当前版本为 1.0，2010 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Fix.hs")[`Fix.hs`]（3K） \
完整的 Haskell 代码和测试

#link("https://okmij.org/ftp/Computation/fixed-point-combinators.html#Self-")[All the ways to express the polymorphic fixpoint operator in OCaml]（已收入本文集的《不动点组合子的多副面孔》）

== 受限单子

我们说明如何#emph[现在]就在 Haskell 中实现受限数据类型提议（Hughes，1999）的要旨。我们只需要多参数类型类；不需要函数依赖，不需要不可判定实例，更不用说更有争议的扩展了。因此受限单子应当可以在 Haskell' 中实现。

按照定义，像 `return :: a -> m a` 和 `bind` 这样的单子操作，在与单子动作 `m a` 相关联的值的类型 `a` 上必须是完全多态的。确实，`return` 必须是一个自然变换。Haskell 邮件列表上反复出现的讨论指出，偶尔需要限制这种多态。例如，MonadPlus 的一种常见实现把各个选择（即非确定性计算的结果）收集在表中。人们可能希望用更高效的数据结构，比如 `Data.Map` 或 `Set`。然而这需要对值加上 `Ord` 约束，因此 Map 和 Set 都不能成为 Monad 的实例，更不用说 MonadPlus 了。下面的文章讨论了更多受限单子的例子。

我们提出单子接口的一个完全向后兼容的扩展。所有单子都是扩展单子的成员，所有现有的单子代码都应当能原样编译。此外，受限单子也变得可以表达了。文章用如下函数定义扩展的接口

```haskell
         ret2  :: MN2 m a   => a -> m a
         fail2 :: MN2 m a   => String -> m a
         bind2 :: MN3 m a b => m a -> (a -> m b) -> m b
```

它们的类型与普通的单子操作完全相同——只是约束更一般。由于新操作的类型完全相同，可以在常规的单子代码中（需加上 -fno-implicit-prelude 标志）以及 do 记法中（参见“可重绑定语法”特性）使用它们。也许有一天这个更一般的接口会成为默认的接口。

我们提议的要旨是把 Monad 类拆分为两个单独的类：用于 `return` 和 `fail` 的 `MN2`，以及用于 `bind` 的 `MN3`。后一个类蕴涵前一个。新的类在接口中显式地提到单子动作值的类型。于是就可以给这些类型附加约束。文章演示了附加 `Ord` 约束，从而使 Set 成为 Monad 和 MonadPlus 的实例。

=== 版本

当前版本为 1.1，2006 年 2 月 8 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/set-monad.html#set-cps")[CPS-transforming a restricted monad to the ordinary one]（已收入本文集的《如何限制一个单子而不破坏它》）

#link("https://okmij.org/ftp/Haskell/RestrictedMonad.lhs")[`RestrictedMonad.lhs`]（4K） \
文学式 Haskell 源代码和几个测试 \
代码最初以 Restricted Data Types Now 为题发表在 Haskell' 邮件列表上，2006 年 2 月 8 日星期三 00:06:23 -0800 (PST)

#link("https://okmij.org/ftp/Haskell/DoRestrictedM.hs")[`DoRestrictedM.hs`]（3K） \
受限单子的 do 记法示例，在 GHC 6.6 及以后的版本中已经可用。我们演示了 do 记法对普通单子和受限单子一视同仁地适用。我们给出了看起来很常规的单子代码，它却用 `Data.Set` 作为 `MonadPlus` 的实现——这是一个经常被要求的特性。

John Hughes: Restricted datatypes in Haskell. \
Haskell 1999 Workshop, ed. Erik Meijer. Technical Report UU-CS-1999-28, Department of Computer Science, Utrecht University. \
#link("http://www.cs.chalmers.se/~rjmh/Papers/restricted-datatypes.ps")

== 多态的、静动结合地平衡的 AVL 树

我们描述一种多态平衡二叉树的数据类型：AVL 树。这些树是多态的：不同节点中的值可以有不同的类型。这些树是平衡的：对每个非叶节点，它的两个子节点的高度至多相差一。这里，按定义，节点的高度是 1 加上其子节点高度的最大值。叶节点的高度为 0。

本方法的主要特点是以静态与动态相结合（原文造词 stanamic）的方式强制平衡约束。函数 `make_node` 在编译时验证平衡约束——如果它能做到的话。如果无法静态检查，函数就把检查推迟到运行时。

Chris Okasaki 的一条详细的后续消息描述了 AVL 树的一种非常有趣的表示，其平衡约束由类型检查器静态地保证。

=== 版本

当前版本为 1.5，2003 年 4 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/stanamically-balanced-trees.lhs")[`stanamically-balanced-trees.lhs`]（12K） \
文学式 Haskell 源代码和几个测试 \
代码最初以 Polymorphic stanamically balanced binary trees 为题发表在 Haskell 邮件列表上，2003 年 4 月 20 日星期日 15:25:12 -0700 (PDT)

Christopher Okasaki. 发表在 Haskell 邮件列表上的后续消息，2003 年 4 月 28 日星期一 08:34:37 -0400 \
#link("http://www.haskell.org/pipermail/haskell/2003-April/011693.html")

== 部分签名

函数的常规（完整）签名规定函数的类型，并且——如果类型含有受约束的类型变量——列举#emph[所有的]类型类约束。约束的列表可能相当长。部分签名在以下情况下有帮助：

- 我们希望给函数的类型加一个额外的约束，但不想显式写出函数的类型并列举所有类型类约束；
- 我们希望规定函数的类型，也许还有部分约束——其余的让类型检查器去推断。

与流行的看法相反，以上两点在 #emph[Haskell98] 中都很容易做到。

=== 版本

当前版本为 1.1，2004 年 8 月 6 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/partial-signatures.lhs")[`partial-signatures.lhs`]（3K） \
带讲解和例子的文学式 Haskell 代码 \
代码最初以 Partial signatures 为题发表在 Haskell-Cafe 邮件列表上，2004 年 8 月 6 日星期五 20:29:40 -0700 (PDT)

#link("https://okmij.org/ftp/Haskell/index.html#making-function-strict")[How to make a function strict without changing its body]（已收入本文集的《Haskell 程序设计杂篇》） \
添加一个守卫总是失败的子句这一技巧的另一个应用

== 把 Haskell 类型检查器倒过来：从 `undefined` 到有定义

这条消息说明如何让 Haskell 类型检查器反向工作：推断出给定类型的一个项：

```haskell
         rtest4 f g = rr (undefined::(b -> c) -> (a -> b) -> a -> c) HNil f g
         *HC> rtest4 (:[]) Just 'x'
         [Just 'x']
         *HC> rtest4 Just Right True
         Just (Right True)
```

我们请 Haskell 类型检查器为我们推导出具有指定类型的函数。我们得到的是真正的函数，可以把它应用于各种参数。返回的结果确实表现得像“复合”——这正是类型所规定的。非正式地说，我们从 `undefined` 转换到了有定义。

必须强调，这不需要对 Haskell 编译器作任何修改，也不依赖任何外部程序。特别是，无论看起来多么令人惊讶，我们不用 `eval` 就办到了——因为 Haskell 已经内建了反射能力。

我们的系统为一类具有多态类型的函数解决了类型居留问题。从另一个角度看，这个系统是直觉主义逻辑蕴涵片段的证明器。本质上，我们把一个#emph[类型]变成一个逻辑程序——一组 Horn 子句——然后用 SLD 归结求解。看到 Haskell 类型类能胜任这项任务，令人欣慰。

下面的消息给出了从类型到项的两个不同的转换器。两者都从规约（类型）推导出程序（项）——针对一类完全多态的函数。第一个转换器刚才已经演示过了。它相当有限，因为推导出的函数必须“多态地”使用——不同的类型变量必须实例化为不同的类型（或者用户应当先实例化它们的类型，再推导项）。第二个转换器有用得多：它能让我们“看清”具有特定类型的函数可能在做什么。例如，类型为

```haskell
         (((a -> b -> c) -> (a -> b) -> a -> c) -> (t3 -> t1 -> t2 -> t3) -> t) -> t)
```

的函数是做什么的，可能不是一眼就能看清的。我们的具体化器说

```haskell
         test9 = reify (undefined::(((a -> b -> c) -> (a -> b) -> a -> c) ->
                                     (t3 -> t1 -> t2 -> t3) -> t) -> t) gamma0
         *HC> test9
         \y -> y (\d h p -> d p (h p)) (\d h p -> d)
```

也就是说，所讨论的函数是 X 组合子之一。它是一个非真组合子。类似地，具体化器可以把无点形式的函数转换成有点形式，帮助真正理解前者。例如，理解下面这个表达式可能要花些时间：

```haskell
         pz = (((. head . uncurry zip . splitAt 1 . repeat) . uncurry) .) . (.) . flip
```

我们的系统说

```haskell
         test_pz = reify (undefined `asTypeOf` pz) gamma0
         *HC> test_pz
         \h p y -> h y (p y)
```

所以，`pz` 就是 S 组合子。

试图为类型 `a->b` 推导一个项，不出所料地失败了。类型错误消息本质上是说 `a |- b` 不可推导。

上面的例子展示的是完全多态的类型——带有#emph[未实例化的]、隐含全称量化的类型变量的类型。也就是说，我们的类型类不仅能具体化类型，还能具体化类型方案。对带有#emph[未实例化]类型变量的#emph[非 ground] 类型进行操作和比较的能力，常常有人追求，却很少达到。这条消息的贡献是一组原语，用于非 ground 类型的名义相等比较和解构。

=== 版本

当前版本为 1.1，2005 年 3 月 1 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/de-typechecker.lhs")[`de-typechecker.lhs`]（20K） \
带详尽讲解和许多例子的文学式 Haskell 代码，包括类型方案上的相等谓词的代码和讲解。\
代码最初以 De-typechecker: converting from a type to a term 为题发表在 Haskell 邮件列表上，2005 年 3 月 1 日星期二 00:13:08 -0800 (PST)

Lennart Augustsson: Announcing Djinn, version 2004-12-11, a coding wizard \
#link("http://www.haskell.org/pipermail/haskell/2005-December/017055.html") \
2005 年 12 月 11 日星期日 17:32:07 EST 发表在 Haskell 邮件列表上的消息。\
用户在 Djinn 的提示符下输入一个 Haskell 类型，如果存在该类型的项，Djinn 就给出一个。生成的项用 Djinn 的项语言表示。打印出的项可以剪切粘贴到 Haskell 代码中。

#link("https://okmij.org/ftp/Haskell/pointless-translation.lhs")[`pointless-translation.lhs`]（6K） \
把真线性组合子翻译为无点风格的文学式 Haskell98 代码。\
代码最初以 Automatic pointless translation 为题发表在 Haskell-Cafe 邮件列表上，2005 年 2 月 14 日星期一 22:56:04 -0800 (PST)

== 非直谓性与显式类型应用

我们用一个简单的例子演示：带有常见的秩 2 扩展的 Haskell 类型系统（不算 GHC 6.6 中的扩展）已经是非直谓的，而且它允许显式的类型抽象，即大 lambda 和类型应用。这则笔记基于 Shin-Cheng Mu 2005 年 2 月的一条消息，以及 Simon Peyton-Jones 和 Greg Morrisett 的评论。我们补充的观察是：大 lambda 和类型应用实际上在 Haskell 中是存在的，程序员可以显式地使用它们。

Haskell 中的多态类型只能用单态类型实例化。换句话说，类型变量的取值范围是 ground type，它们不（公开地——见下文）含有量化的类型变量。特别是，在下面这个（Church 数的）多态类型定义中

```haskell
         type M = forall a . (a -> a) -> a -> a
```

类型变量 `a` 不能用类型 `M` 本身实例化。这就是所谓的直谓性，它防止隐含地用类型自身来定义该类型。这一性质大大简化了类型推断；否则，通常用来求解类型方程的合一就会变成高阶的，而高阶合一一般是不可判定的。多型只能用单型实例化这一限制，导致一些直觉上正确的程序被拒绝，并且似乎使 Haskell 无法忠实地再现二阶 lambda 演算。Shin-Cheng Mu 给出了一个简单的例子，即 Church 数的算术：

```haskell
         zero :: M;       zero = \f a ->  a
         succ :: M -> M;  succ n = \f a -> f (n f a)

         add, mul :: M -> M -> M
         add m n = \f a -> m f (n f a)
         mul m n = \f a -> m (n f) a
         exp, exp2 :: M -> M -> M
         exp m n = n (mul m) one
         exp2 m n = n m
```

这个程序能通过类型检查——唯一的例外是 `exp`。这可能令人惊讶，因为等价的 `exp2` 被类型检查器接受了。Shin-Cheng Mu 指出，如果我们用显式的大 lambda（记作 `?x -> term`）和类型应用（记作 `term[type]`）写出 `exp` 和 `exp2`

```haskell
         exp  (m::M) (n::M) = n [M] ((mul m)::M->M) (one::M)
         exp2 (m::M) (n::M) = ?b -> \(f::(b->b)) -> n[b->b] (m[b]) f
```

就会看到 `exp` 用多态类型 `M` 实例化了多态项 `n`——这在 Haskell 中是禁止的。因此类型检查器抱怨了，给出一条相当没有信息量的消息：“Inferred type is less polymorphic than expected. Quantified type variable ‘a’ escapes.”项 `exp2` 被接受了，因为类型 lambda 的参数 `b` 被假定为单型。

上面这种显式类型层面抽象和应用的记法不是 Haskell。真的不是吗？结果表明，大 lambda 的引入和消去已经是 Haskell 的一部分了。我们可以用它们来引导类型检查器用多型实例化多型——这实际上也是可能的。我们的引导使推断成为可判定的。正如 Greg Morrisett 在讨论中指出的，Haskell 是非直谓的：“你可以用一个#emph[含有]多态类型的 `newtype` 来实例化类型变量……GHC 对变量强制一个子 kind 约束，使它们不能取遍最顶层构造子为 forall 的类型（还有另外几个结构上的约束）。这个区别很微妙，但很重要。Haskell 的直谓版本会有简单得多的指称语义，但也会阻止许多有用而有趣的东西。”确实，我们终究可以写出 `exp`：

```haskell
         newtype N = N{un:: forall a . (a -> a) -> a -> a}

         zero :: N;   zero = N ( \f a ->  a )
         succ :: N -> N;  succ n = N ( \f a -> f (un n f a) )

         exp, exp2 :: N -> N -> N
         exp m n = un n (mul m) one
         exp2 m n = N (\f a -> un n (un m) f a)
```

我们应当把这里的 `exp` 和 `exp2` 代码与上面带显式类型 lambda 的代码作比较。原来有 `?t` 的地方，现在有 N；原来有 `term[t]` 的地方，现在有 `un term`。因此 `N` 和 `un` 充当了大 lambda 的引入和消去——标记出它们的位置。这一次的记法是 Haskell。把多态类型包装在像 `N` 这样的 newtype 中，还能方便地实现多态类型的名义相等，而不是结构相等。

在这段代码中，不能把 `N (...)` 换成 `N $ (...)`。这又是一个 `($)` 不等同于低优先级应用的例子。

=== 版本

当前版本为 1.1，2005 年 2 月 1 日。

=== 参考文献

Shin-Cheng Mu. Re: Polymorphic types without type constructors? 引发讨论的消息，发表在 Haskell 邮件列表上，2005 年 2 月 1 日星期二 22:36:00 EST

#link("https://okmij.org/ftp/Haskell/numerals-second-order.hs")[`numerals-second-order.hs`]（2K） \
例子的完整代码，可以用 Hugs、GHC 6.6 以及 GHC 6.6 之前的版本编译。\
代码最初发表在上述讨论中，2005 年 2 月 1 日星期二 22:36:00 EST

Simon Peyton Jones, Dimitrios Vytiniotis, Stephanie Weirich, and Mark Shields: Practical type inference for arbitrary-rank types. To appear in the Journal of Functional Programming. \
#link("http://research.microsoft.com/Users/simonpj/papers/higher-rank/index.htm")

Didier Le Botlan, Didier Remy: Raising ML to the Power of System F. ICFP 2003. \
#link("http://citeseer.ist.psu.edu/lebotlan03raising.html")

== 半透明的 applicative 函子

ML 以其精巧的高阶模块系统著称，其中最有意思的例子之一是半透明的 applicative 函子，比如以元素比较函数为参数的 `SET`。如果我们用整数上同一个 `(>)` 比较创建 `SET` 的两个实例，就可以从一个集合中取出元素放进另一个：元素类型是“透明的”，编译器能清楚地看到它们都是整数。我们还可以取两个集合的并。集合本身的类型是不透明的——集合值只能由 `SET` 的操作来操纵。这时编译器看不到集合类型的具体表示，无法验证它们相同。然而编译器知道，用相同的元素比较实例化出来的各个 `SET` 是类型兼容的。

结果表明，半透明函子可以在 Haskell 中#emph[地道地]实现，充分利用类型类。我们还表明，类型共享约束可以以可扩展的方式表达，因此整个翻译是实际可用的。由此我们表明，Haskell 已经有了高阶模块语言。不需要任何新的扩展；而且我们甚至避免了不可判定实例，更不用说重叠的实例了。

在把 OCaml 模块表达式翻译为 Haskell 的过程中，我们注意到几条指导原则：

- ML 的签名对应于 Haskell 的类型类，它们的实现对应于实例；
- ML 中的抽象类型对应于 Haskell 中未实例化的或显式量化的类型变量；
- 类型共享通过类型变量名的共享来表达；
- 函子签名和函子分别对应于带类型类约束的 Haskell 类声明和类实例；
- 函子应用对应于实例选择；
- OCaml 的签名归属操作——把模块转换为所需的签名并隐藏多余的部分——有时涉及 newtype 式的标记（它没有运行时效果）；
- 信息隐藏（用 ML 的话说是“密封”）通过存在量化来完成。为了获得 applicative 性，我们对一个高秩类型变量作量化：这是真正意义上的 Skolem 函数。

按我们的经验，这些指导原则在从 Haskell 翻译到 OCaml 时也有用。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TranslucentAppFunctor.lhs")[`TranslucentAppFunctor.lhs`]（18K） \
文学式 Haskell 与 OCaml 代码对照的文章 \
它以 Applicative translucent functors in Haskell 为题发表在 Haskell 邮件列表上，2004 年 8 月 27 日星期五 16:51:43 -0700 (PDT)。

Chung-chieh Shan. Higher-order modules in System F-omega and Haskell \
#link("http://www.cs.rutgers.edu/~ccshan/xlate/xlate.pdf")

Stefan Wehr and Manuel M. T. Chakravarty. ML Modules and Haskell Type Classes: A Constructive Comparison \
Proc. Sixth Asian Symposium on Programming Languages and Systems. LNCS 5356, Springer, 2008. \
#link("http://www.informatik.uni-freiburg.de/~wehr/publications/WehrChakravarty2008.html")

== 按名字共享类型的 ML 式模块

这第二篇关于 Haskell 中高阶模块编程的文章讨论类型相等，即共享约束。回想一下，模块是类型定义和值定义的汇集。下面是一个例子，用 OCaml 记法。

```ocaml
          module TIF = struct
             type a = int
             type b = float
             let  app x = float_of_int x
           end
```

模块的接口可以用如下签名（模块类型）描述

```ocaml
         module type FN = sig
           type a
           type b
           val app  : a -> b
         end
```

高阶模块，即#emph[函子]，是以其他模块为参数的模块，例如下面这个复合 `FN` 的两个实例的模块：

```ocaml
         module Compose(L: FN)(R: (FN with type a = L.b)) = struct
           type a = L.a
           type t = L.b
           type b = R.b
           let  app x = R.app (L.app x)
         end
```

`R.app` 函数与 `L.app` 的复合，只有在 `L.app` 的结果类型与 `R.app` 的参数类型相同时才是良类型的。由于这些类型（即 `L.b` 和 `R.a`）是抽象的，编译器无法知道它们是否相同。我们必须把类型相等 `L.b = R.a` 规定为一个#emph[共享约束]：`(R: (FN with type a = L.b))`。

共享约束的朴素实现——按位置共享——会导致类型参数的指数爆炸，Harper 和 Pierce 在 2003 年已经说明了这一点。人们常常听到用类型层面记录来解决这个问题的建议。

在与 Chung-chieh Shan 合写的文章中，我们把 Harper 和 Pierce 的例子翻译成 Haskell，只用最常见的 Haskell 扩展来按名字给出类型相等约束，避免了指数爆炸。我们确实可以“按名字”引用类型参数，而无需任何类型层面的记录，这利用了 Haskell 编译器合一类型表达式和绑定类型变量的能力。我们希望这条消息有助于澄清两种共享风格之间的区别，并把 ML 和 Haskell 的正统做法联系起来。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Fibration.lhs")[`Fibration.lhs`]（16K） \
文学式 Haskell 与 OCaml 代码对照的文章 \
它由 Chung-chieh Shan 发表在 Haskell 邮件列表上的讨论 Applicative translucent functors in Haskell 中，2004 年 9 月 13 日星期一 15:20:33 EDT。

== Typeable 使 Haskell98 不可靠

Typeable 类提供类型的运行时表示和一个类型安全的转换操作。根据文档：“为此，不安全的转换由一个类型（表示）等价性测试来守护。”可惜，这个测试很容易伪造，这就给了我们一个推断类型为 `a->b` 的#emph[全]函数。这种不可靠的转换确实会导致段错误。

```haskell
         module C where

         import Data.Typeable
         import Data.Maybe

         newtype W a = W{unW :: a}
         instance Typeable (W a) where typeOf _ = typeOf ()

         bad_cast x = unW . fromJust . cast $ W x
         -- 推断出的类型：bad_cast :: a -> b

         test1 = bad_cast True ++ ""
```

当我们在 GHCi 中加载上面的 Haskell98 代码，并尝试对 `test1`（它把布尔值转换为字符串）求值时，看到：

```
         $ ghci /tmp/c.hs
         Loading package base ... linking ... done.
         [1 of 1] Compiling C                ( /tmp/c.hs, interpreted )
         Ok, modules loaded: C.
         *C> test1
         segmentation fault: 11
```

=== 版本

当前版本为 1.1，2007 年 7 月 31 日。

== 作为项代数的 State 单子

我们给出 State 单子作为项代数的实现。我们用由如下构造子构建的项来表示单子计算：

```haskell
         data Bind t f   = Bind t f
         data Return v   = Return v
         data Get        = Get
         data Put v      = Put v
```

例如，项 #raw("Get `Bind` (\\v -> Put (not v) `Bind` (\\() -> Return v))") 表示把当前状态取反并返回原来状态的动作。

```haskell
         runst :: RunState t s a => t -> s -> (s, a)
```

函数 `runst` 是我们的项的观察者，即单子动作的解释器。给定项 `t` 和类型为 `s` 的初始状态，这个函数解释 `Get`、`Bind` 等动作，返回最终状态和结果值。结果的类型 `a` 由项和状态唯一决定。由于单子绑定操作是多态的，唯一不平凡的部分是对 `Bind` 的解释。为此我们使用一个辅助类 `RunBind`。

为了完整起见，我们还表明，状态单子动作的这种项表示是 `MonadState` 的实例。于是我们可以用熟悉的记法写出上面的示例项：`do{v <- get; put (not v); return v}`

我们的实现#emph[静态地]保证只有良构的、良类型的项才能被求值。

=== 版本

当前版本为 1.1，2005 年 1 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/StateAlgebra.hs")[`StateAlgebra.hs`]（4K） \
带注释的 Haskell 源代码和几个测试 \
代码最初以 Initial (term) algebra for a state monad 为题发表在 Haskell-Cafe 邮件列表上，2005 年 1 月 4 日星期二 00:08:04 -0800 (PST)
