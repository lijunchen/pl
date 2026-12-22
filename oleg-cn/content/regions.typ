#import "../common.typ": *

= 基于区域的资源管理 <oleg-regions>

#note[原文：#link("https://okmij.org/ftp/Haskell/regions.html")[Region-based resource management]，作者最后更新于 2015 年 9 月 7 日。原页面是一组短文的合集，各节注明了各自的版本。]

#note[原页面的目录还链接了#link("https://okmij.org/ftp/ML/generalization.html")[Hindley-Milner type generalization and region-based memory management]，即本文集所收的《OCaml 类型检查器如何工作——兼谈多态与垃圾回收的共通之处》。]

== 引言

#emph[单子式区域]是管理内存区、文件句柄、数据库连接等资源的一种技术。它由 Tofte 和 Talpin 作为一种内存分配技术提出，并在 ML-Kit 和 Cyclone 中得到实现。区域是存放堆分配数据（引用单元）的一块内存。区域可以嵌套，因此在任一时刻可能有不止一个区域处于活动状态。新的引用单元只能在活动的区域中分配，之后也只能在该区域活动期间使用。系统静态地保证，区域关闭之后，其中的单元都不能再被访问。因此，区域关闭时，其中的所有单元都可以立即被垃圾回收。

无论是相对于手工分配资源，还是相对于垃圾回收，区域都是颇具吸引力的另一种选择。与垃圾回收不同，基于区域的资源管理使资源的处置和终结变得可预测：我们可以准确地指出程序中哪些位置会释放已分配的资源、运行终结动作。与其他自动资源管理方案一样，区域静态地向我们保证：资源被处置之后不会再被使用，资源不会被释放两次，而所有资源最终都会被释放。

单子式区域可以管理内存以外的资源，Brandon Moore 是这样解释的：“我假定你明白 `runST` 的类型和 `STRef` 的各项操作是如何保证的：即使你#emph[能够]把一个 `STRef` 夹带在 `runST` 的结果里带出去，也再也无法使用它。我的想法是对数据库做同样的事：用花哨的类型来保证句柄只能在产生它的 `withDB` 或 `withCursor` 之类的函数内部使用，这样，起括号作用的函数就可以在退出时释放资源，而不必担心资源被再次使用。”在后续讨论中，Benjamin Franksen 表示赞同：“我认为这是个极好的主意。终结器的种种局限（根本不能指望它们被调用）一直让我非常头疼，所以我一直（很不情愿地）在用不安全的 bracket 版本。借助类型系统的技巧使之安全，确实是正道。”

Fluet 和 Morrisett 的论文描述了单子式区域及其演算，并给出了到 System F 某个变体的翻译，这一翻译保持类型和意义。两位作者提到，为 Haskell 程序员提供一个 `RGN` 单子是将来的工作。我们在“区域演算的重量级实现”一节中展示的正是这个单子，不过它依赖繁重的类型类技巧。还有一个更简单、同样完备的解决方案，尤其适合 IO 区域，可用来保证文件句柄的有效性，见“轻量级单子式区域”一节。

在一定的限制下，文件和数据库的 IO 区域用 Haskell98 加上常见的秩 2 类型（存在类型）扩展就可以实现。Takusen 确实用了这一技术，正好提供了 Brandon Moore 想要的那些保证。但愿这种有保证的文件 IO 方法能得到更广泛的使用。

=== 参考文献

Matthew Fluet, J. Gregory Morrisett: Monadic regions. ICFP 2004, pp. 103-114

Brandon Moore, Benjamin Franksen: Db and STRef. 2006 年 1 月 15–16 日发在 Haskell-Cafe 邮件列表上的消息。

== 简单的 IO 区域：Haskell98 加存在类型

我们为文件 IO 这一特例展示单子式区域的一个非常简单的实现。这一技术#emph[静态地]保证，文件句柄以及任何涉及该句柄的计算都不会泄漏到句柄的区域之外。因此，每当控制离开相应的 `withFile` 块，就可以安全地关闭句柄、处置其资源。可以同时打开许多句柄；类型系统强制它们的区域正确地嵌套。这一技术没有运行时开销，也不会引起运行时错误。与单子式区域的其他实现不同，它只需要最基本的扩展（秩 2 类型，又名存在类型），不引入新的类型类。Takusen 安全的数据库接口就以这一技术为基础。

实现的简单是有代价的：内层区域虽然能使用在外层区域中分配的资源，却不能自己分配这类外层区域的资源。也就是说，内层区域可以从外层区域中打开的文件句柄读取，但不能自己创建这样的文件句柄。因此，内层区域不允许返回任何文件句柄。我们也不能把文件句柄存放在引用单元中。另一个同样简单的 IO 区域实现克服了这些限制，不过它确实需要类型类。

```haskell
         test0 = withFile "/etc/motd" (const $ return True)
         reader q = do
                    c1 <- qGetChar q
                    c2 <- qGetChar q
                    return [c1,c2]

         test1  = withFile "/etc/motd" reader
         test1r = runIOM test1 >>= print
```

上面是基于区域的文件 IO 的第一个例子。我们用的不是句柄，而是 `Q`——带标记的句柄。#footnote[译注　原文此处及下文几处把 `Q` 和 `IOM` 写成了 `hQ` 和 `mIOM`，似是旧名的残留；这里按代码改正。] 它们由函数 `withFile` 创建，用法与普通句柄类似。特殊的 `IOM` 单子与普通的 IO 只隔着一个 newtype。IOM 单子的幻影类型参数，就像 `ST` 单子的 `s` 参数一样，标记着区域。

```haskell
         *IORegions98Test> :t reader
         reader :: Q mark -> IOM mark [Char]
```

按照推断出的类型，`reader` 接受一个带标记的句柄，产生一个带同样标记的 IO 计算。如果我们试图泄漏句柄，就会得到类型错误：

```haskell
         test2 = runIOM (withFile "/etc/motd" (\q -> return q))
           Inferred type is less polymorphic than expected
             Quantified type variable `mark' escapes
           In the first argument of `runIOM', namely
             `(withFile "/etc/motd" (\ q -> return q))'
```

我们当然可以执行一个 `IOM` 计算并返回其结果：下面的 `test3` 是可以的。把 `IOM` 泄漏到 `withFile` 之外的尝试看似可以成功：类型检查器接受了 `test4'`。然而它无法运行，见 `test4'r`；错误信息透露了实现的秘密：只有单态的类型才能是 `Typeable` 的实例，因而所需的 `instance Typeable mark` 无法建立。源代码中包含许多测试，其中不少是 Brandon Moore 建议的。

```haskell
         test3 = withFile "/etc/motd" (\q ->  (qGetChar q)) -- OK

         test4' () = join $ withFile "/etc/motd" (\q ->  return (qGetChar q))
         test4'r = runIOM (test4' ())
             No instance for (Typeable mark)
               arising from use of `test4''
```

我们可以打开多个文件句柄。它们的区域可以嵌套，父区域的句柄可以在任何后代区域中使用：

```haskell
         -- 这回我们加上类型签名，只为表明可以这样做
         reader2 :: Q mark -> Q mark -> IOM mark String
         reader2 q1 q2 = do
                    c1 <- qGetChar q1
                    c2 <- qGetChar q2
                    return [c1,c2]

         test5  = withFile "/etc/motd" (\q1 ->
                                      withFile "/etc/motd" (\q2 -> reader2 q1 q2))
         test5r = runIOM test5 >>= print
```

导出受限的模块 `IORegions98E` 是我们实现中的可信内核。该模块定义了

```haskell
         newtype IOM marks a = IOM (IO a) -- 数据构造子不导出
         newtype Q mark      = Q Handle   -- 数据构造子不导出
         withFile :: Typeable a => FilePath -> (Q mark -> IOM mark a) -> IOM mark a
         qGetChar :: Q mark -> IOM mark Char
         runIOM   :: (forall mark. IOM mark a) -> IO a
```

我们希望保证句柄 `Q` 永远不会逃出它的区域。句柄要逃逸，就得被纳入 `withFile` 的结果之中，那么结果的类型就必须提到 `Q` 的类型。唯一消去类型 `Q` 的计算是 `qGetChar`，而它又引入了类型 `IOM`。只要确保 `IOM` 和 `Q` 都不会出现在 `withFile` 所产生的值的类型中，目的就达到了。把 `withFile` 结果的类型约束为 `Typeable` 的实例，就能做到这一点：`IOM mark a` 和 `Q mark` 要能用于 `runIOM`，就必须对 `mark` 是完全多态的；由于这种多态性，这些类型不可能是 `Typeable` 的实例。句柄若被存放在引用单元中，也可能逃出区域。不过模块 `IORegions98E` 并不提供任何针对引用单元的 `IOM` 计算。即便提供了，可存放的值的类型也会同样被约束为 `Typeable`。既然保证了离开 `withFile` 之后不会再有涉及带标记句柄的计算，`withFile` 的实现就可以在那时安全地关闭句柄。最终用户通常不应改动模块 `IORegions98E`。不过，也许会需要 `qGetChar` 以外的涉及 `Q` 的计算。由于该模块中的函数可以不受限制地访问不带标记的句柄，向可信内核添加更多定义时需要格外小心。程序员不得泄漏不带标记的句柄，也不得关闭句柄。要强制关闭句柄，应当抛出异常。

=== 版本

当前版本为 1.3，2006 年 1 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/IORegions98E.hs")[`IORegions98E.hs`]（3K） \
（非常简单的）实现，附有大量注释。

#link("https://okmij.org/ftp/Computation/resource-aware-prog/IORegions98Test.hs")[`IORegions98Test.hs`]（3K） \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/IORegions98Test1.hs")[`IORegions98Test1.hs`]（2K） \
大量测试代码，包括 Brandon Moore 的全部测试。

== 轻量级单子式区域

［论文摘要］ \
我们给出若干 Haskell 库，静态地保证文件句柄之类资源的安全使用。我们静态地防止访问已经关闭的句柄，或者忘记关闭句柄。这些库可以轻而易举地扩展到数据库连接、图形上下文等其他资源。

由于文件句柄之类的资源是稀缺的，我们不仅要保证它们的安全使用，还要在不再需要它们之后#emph[尽快]释放。我们以 Fluet 和 Morrisett 的#emph[嵌套]区域演算为基础，在 Haskell 中给出该演算的一个新颖实现，有所改进和扩充，以文件句柄为资源。

我们的库支持区域多态和#emph[隐式的]区域子类型，以及高阶函数、可变状态、递归和运行时异常。程序可以分配任意多的资源，并以任意顺序处置它们，不一定是后进先出。区域标注是表达式#emph[推断出的]类型的一部分。我们在 Haskell 中把单子式区域编码为单子变换器，这种新编码不需要见证项。即使资源的生存期差别显著，而且哪个资源活得最久只能在运行时确定，它也能保证及时释放。

作为对照，我们还实现了一个手工管理资源的 Haskell 库，其中释放是显式的，安全性由某种形式的线性类型来保证。我们借助幻影类型和参数化单子在 Haskell 中实现线性类型，静态地跟踪资源的类型状态。

与单中杰（Chung-chieh Shan）合作完成。

=== 版本

当前版本为 1.2，2008 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/region-io.pdf")[`region-io.pdf`]（179K） \
论文发表于 2008 年 Haskell Symposium 论文集，第 1–12 页。

#link("https://okmij.org/ftp/Haskell/extensible/index.html#introduction")[Monadic Regions through extensible effects]（已收入本文集的《可扩展效应：单子变换器的替代方案》） \
Haskell Symposium 2015 论文的第 7 节给出了一个与 Fluet 和 Morrisett 的描述更为贴近的实现。

［旧的实现］ \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandles1.hs")[`SafeHandles1.hs`]（6K） \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandles1Test.hs")[`SafeHandles1Test.hs`]（3K） \
单一区域中的安全文件 IO：论文第 2 节（热身）的库和测试代码。除了及时性之外，我们满足所有要求：所有打开的句柄都要等到整个单一区域结束才关闭；活得最久的那个安全句柄会阻碍所有其他句柄的关闭。这段代码实质上实现了 `ST s` 单子，只不过把引用换成了安全句柄。我们引入了朴素的区域，它们不能共享句柄。后面会加以改进。

#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandlesFM.hs")[`SafeHandlesFM.hs`]（7K） \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandlesFMTest.hs")[`SafeHandlesFMTest.hs`]（8K） \
使用显式见证项的嵌套区域：论文第 3 节的库和测试代码。这是 Fluet 和 Morrisett（ICFP04）的 F#super[RGN] 的实现，针对应用领域做了调整：处理的是 IO 和句柄，而不是内存分配和指针。该实现依赖区域包含关系（子类型）的项层见证。

#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandles.hs")[`SafeHandles.hs`]（12K） \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/SafeHandlesTest.hs")[`SafeHandlesTest.hs`]（10K） \
作为单子变换器的嵌套区域：论文第 4、5 节的库和测试代码。这是最终的解决方案：轻量级单子式区域，区域纪律仅在类型层强制执行。

#link("https://okmij.org/ftp/Computation/resource-aware-prog/multi-handle-io0.hs")[`multi-handle-io0.hs`]（12K） \
#link("https://okmij.org/ftp/Computation/resource-aware-prog/multi-handle-io.hs")[`multi-handle-io.hs`]（13K） \
另一种做法：在参数化单子中跟踪类型状态，论文第 6 节。`multi-handle-io.hs` 中更一般的解决方案支持参数化单子中的递归计算。出人意料的是，这需要区域。

== 区域演算的重量级实现

我们给出单子式区域的一个基于类型类的重量级实现。Fluet 和 Morrisett 提到，为 Haskell 程序员提供一个 `RGN` 单子是将来的工作。下面的代码做的正是这件事。

这段代码给出了#emph[完全的]类型比较谓词的第一个例子，它甚至能处理非 ground 的类型和被量化的类型变量。

=== 版本

当前版本为 1.1，2004 年 11 月 9 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/MonadicRegions.hs")[`MonadicRegions.hs`]（6K） \
`RGN` 单子的完整实现及测试

Philippa Cowderoy: #emph[Monad.Reader] IssueFour 2005-06-27. ImpureThoughts 专栏，“Policing the State”一节

== 在类型中跟踪动态值

资源的获取和释放取决于某个动态条件时，如何静态地跟踪它们？以锁为示例资源，我们希望静态地保证锁的安全性：不会获取已被持有的锁，不会释放空闲的锁，计算结束时所有锁都必须是空闲的。最简单的情形——一把无条件获取和释放的锁——用一个跟踪所谓类型状态的参数化（广义）“单子”就很容易解决。扩展到多把锁也很直接。可如果锁的获取取决于从标准输入读到的值呢？既然静态地无法知道哪把锁会被持有，又如何静态地保证被释放的是被持有的锁，而且只有它？广义单子在这里同样有用，再结合轻量级静态能力的“打烙印”（branding）技术即可。

锁的获取和释放取决于某个静态未知的值时，如何静态地跟踪这些锁？这个问题是小林直树（Naoki Kobayashi）提出的。这里的代码就是为回答它而写的。为清楚起见，代码使用两把锁和一个玩具版的 HList。入门的加锁程序如下：

```haskell
         tlock2 = do
           l <- lget
           lock lock1
           x <- return (read l)
           lput (show (x+1))
```

我们从标准输入读一行，锁上 `lock1`，解析这一行并打印些东西。#emph[推断出的]类型 `LIO q (Insert (Lock N1) q) ()` 告诉我们，`tlock2` 结束时锁 `N1` 仍被持有。确切地说，`tlock2` 结束时锁的状态与初始状态 `q` 相比，多了 `Lock N1`。这里 `LIO p q a` 是一个参数化单子，带有初始类型状态 `p` 和最终类型状态 `q`，以及计算的结果类型 `a`。GHC 的 `RebindableSyntax` 扩展让我们能使用方便的 `do` 记法。试图运行这个计算 `runLIO tlock2` 会得到类型错误：类型检查器抱怨 `Lock N1` 没有被释放。

第二个例子展示有条件的锁操作。根据用户输入，获取两把锁中的一把；之后释放两把锁中的一把。我们静态地保证被获取的锁会被释放——尽管静态地无法知道那会是哪一把锁。

```haskell
         rtcl3 = runLIO $ do
           l <- lget
           brand_bool ((read l) > (0::Int)) (\b bnot -> do
             clock b lock1
             clock bnot lock2
             lput l
             cunlock b lock1
             cunlock bnot lock2)
```

我们读入一个数，检查它是否为正。为正则获取 `lock1`，否则获取 `lock2`。释放锁的条件正好相反，`bnot` 对 `b`。函数 `brand_bool` 产生一组独一无二的、互补的两把“钥匙”。用其中一把钥匙锁上的锁，必须用另一把钥匙打开。我们也可以用两把钥匙都锁上，这样锁就被无条件地持有。运行这段代码就会看到，根据输入值的不同，要么锁 `N1` 被获取并释放，要么锁 `N2` 被获取并释放。无论哪种情况，锁的安全性都成立。如果我们忘了某条 `cunlock` 语句，把释放建立在错误的条件上，或者试图无条件地释放某把锁，类型检查器就会抱怨无法证明锁的安全性。在这段代码的某些执行中，安全性也确实会被破坏。

这个例子说明了如何在一门成熟、支持良好的语言中，依靠现有的类型系统和类型推断，强制执行复杂的资源使用约束。所有类型都是推断出来的。代码使用了一种特定形式的基于约束的定型（类型族）以及一种特定的求解方式：当类型函数应用的参数实例化到足以选定某个定义分支时，该应用就被归约。

这让人想起一句格言：依赖类型检查器无法检验动态输入的值。然而类型检查器可以保证程序员不会忘记做这样的检验。

=== 版本

当前版本为（初版）2008 年 4 月；（类型族版）2011 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/Locks.hs")[`Locks.hs`]（17K） \
带注释的完整代码，含玩具版 HList 和许多测试。第一个热身例子演示一次获取多把锁，并以任意顺序释放它们，只要锁的安全性成立即可。

Fun with type functions \
In “Reflections on the work of C. A. R. Hoare.” ed. A. W. Roscoe, Cliff B. Jones, and Ken Wood. Springer, 2010. pp. 303-333. \
与 Simon Peyton Jones 和单中杰合作。 \
#link("http://research.microsoft.com/en-us/um/people/simonpj/papers/assoc-types/#fun") \
论文讲解了锁安全性问题的一个简单版本。

#link("https://okmij.org/ftp/Computation/monads.html#param-monad")[Variable (type)state ‘monad’]（已收入本文集的《Haskell 等语言中的单子》）

#link("https://okmij.org/ftp/Haskell/number-parameterized-types.html#ls-resources")[Lightweight static resources]（已收入本文集的《以数为参数的类型》），用于安全的嵌入式与系统程序设计
