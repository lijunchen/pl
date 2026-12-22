#import "../common.typ": *

= 拓展类型类 <oleg-stretching-typeclasses>

#note[原文：#link("https://okmij.org/ftp/Haskell/TypeClass.html")[Stretching Type Classes]（页面标题 Attractive Type Classes），作者最后更新于 2015 年 2 月 4 日。]

#note[相关文章：本文集所收的《类型类的实现与理解》《类型相等谓词：从 OverlappingInstances 到克服它》《类型改进约束、局部函数依赖与类型层面的 typecase》。]

== 以类为参数的类，以及类型层面的对数

我们给出类型层面一进制 Peano 数码上可逆的、终止的三元加法、乘法和乘方关系，其中#emph[任意]两个运算数决定第三个。我们还给出可逆的阶乘关系。这样就得到了 Peano 数码上所有常见的算术运算，包括以 n 为底的离散对数、n 次方根和阶乘的逆。后面这几种运算以及除法都是泛型地定义的，分别作为乘方、阶乘和乘法的逆。每种只需几行代码。这种求逆方法适用于（类型层面）数码的任何表示，无论二进制还是十进制。

求逆器本身是泛型的：它是一个类型类#emph[函数]，即一个以要“求逆”的类型类为参数的类型类。求逆器是一个简单的#emph[类型上的高阶 for 循环]。Haskell' 上曾有一个提议，要给类型和类以平等的权利。在 Haskell98 加上多参数类型类的语言中，从实用的角度看，类已经是一等的了。我们可以轻松地在类型类上定义（可能是高阶的）类型函数。

于是在类型中实现 RSA 就变得相对直截了当了。这促使 Graham Klyne 在 Haskell Cafe 上评论道：“我看这赋予了‘类型安全’一个全新的含义。”

=== 版本

当前版本为 1.1，2006 年 2 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/PeanoArithm.lhs")[`PeanoArithm.lhs`]（8K） \
文学式 Haskell 源代码，附测试 \
代码最初以 Class-parameterized classes, and the type-level logarithm 为题发表在 Haskell 邮件列表上，2006 年 2 月 2 日星期四 22:42:08 -0800 (PST)

== 只有一个类型类的 Haskell

类型类在 Haskell 中如此根深蒂固，以至于很难想象没有它们的 Haskell。然而，如果我们去掉类型类声明和标准类型类，只给语言留下一个固定的、预定义的、只有一个方法的类型类，表达能力并不会有任何损失。我们仍然可以写出所有 Haskell98 的类型类编程惯用法，包括构造子类，以及多参数类型类，甚至一些函数依赖。加上相等约束，就得到了所有的函数依赖、有界存在类型，甚至关联数据类型。除了澄清类型类作为方法包的角色之外，我们还提出了一个比 Hall 等人的模型更简单的重载解析模型。

下面的文章介绍 Haskell 的一个子集（称为 Haskell1），它只有一个预定义的类型类 `C`，这个类只有一个方法 `ac`。可以给 `C` 添加更多的实例，但不能定义更多的类型类或方法。尽管有这一限制，我们仍实现了重载的数值函数、`show` 和 `minBound`。我们定义了单子及其扩展——受限单子，还定义了单子变换器，例如 `MonadError`，这表明 Haskell1 支持一些函数依赖。

为了表示其余的函数依赖，我们引入 Haskell1'，它是 Haskell1 加上预定义约束 TypeCast 的扩展。这个约束用户不能扩展，可以看作内建的。事实上，自 GHC 6.12 起，它已经是内建约束 `t1 ~ t2` 了。我们在 Haskell1' 中实现了 Chakravarty、Keller、Peyton Jones 和 Marlow 的论文“Associated Types with Class”（POPL2005）中用来说明动机的例子。最后，我们引入 Haskell98 类的类似物——方法包——并用它们定义有界存在类型。

Haskell1 不是一门新语言，也不需要新的编译器。它只是 Haskell 的一个子集；“去掉”类型类声明是编程纪律的问题，而不是语法的问题。

Gerrit van den Geest 好心地指出了 Haskell 类型类的另一种重新设计：Odersky、Wadler 和 Wehr 的 System O。然而 System O 施加了一个限制：每个在类型 `a` 上重载的函数都必须具有 `a -> t` 形式的类型，其中 `a` 不在 `t` 中自由出现。因此，System O 无法表达 `fromInteger` 和 `minBound` 这样的函数。Haskell1 没有这样的限制，能表达 Haskell 的任何重载函数。把 Haskell 限制为只有一个特别选定的类型类，根本算不上限制。

=== 版本

当前版本为 1.1，2007 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Haskell1/Haskell1.txt")[`Haskell1.txt`]（10K） \
完整的文章 \
它最初发表在 Haskell 邮件列表上，2007 年 2 月 28 日星期三 23:56:47 -0800 (PST)

#link("https://okmij.org/ftp/Haskell/Haskell1/Class1.hs")[`Class1.hs`]（7K） \
在 Haskell1 中表达 Haskell98 的类型类惯用法

#link("https://okmij.org/ftp/Haskell/Haskell1/Class2.hs")[`Class2.hs`]（10K） \
Haskell1' 及其表达能力 \
除了唯一的预定义类 `C`，我们还假定有 TypeCast。后者用户不能扩展，可以看作预定义的约束。不过，要定义 TypeCast，我们需要不可判定实例扩展。别的都不需要这个扩展；而且，TypeCast 是封闭的、非递归的，所以肯定是可判定的。

#link("https://okmij.org/ftp/Haskell/types.html#restricted-datatypes")[Restricted Monads]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）

== 局部实例：屡被讨论，至今仍未实现

局部类型类实例经常出现在各种讨论和论坛中。这并非近来才有的风气：早在 2000 年前后，就有几篇学术论文以它为题。局部实例尤其出现在#emph[配置问题]中：设置和传播各种偏好参数，比如美化打印器的页面宽度，或数值代码的容差和舍入模式。它们甚至可以追溯得更远：最早关于类型类和参数重载的论文，即 Kaes 1988 年的论文以及 Wadler 和 Blott 1989 年的论文，都讨论了局部实例。Kaes 的原型语言甚至实现了它们。为什么 Haskell 至今仍没有它们？

毫无疑问，人们很想要局部实例。然而，把它们加入 Haskell 有几种不同的方式——每种都有自己的语义，也都有自己的问题，而这些问题看来可能盖过好处。本文用简单的例子说明这些问题。

我们假设 Haskell 有局部实例，用 `let instance` 形式定义。考虑下面的函数：

```haskell
         f1 :: Int -> String
         f1 x =
           let instance Show Int where show _ = "one"
           in show x
```

它的类型中没有 `Show` 约束：`show` 被应用于 `x::Int`，而作用域中有匹配的 `Show` 实例。因此 `f1 1` 应当求值为 "one"。然而在下一个例子中，

```haskell
         f2 :: Show a => a -> String
         f2 x =
           let instance Show Int where show _ = "one"
           in show x
```

变量 `x` 是多态的，`show` 的重载无法消解，因此函数的类型中有 `Show` 约束。`f2 (1::Int)` 应当返回什么？

有人会主张：函数既然会捕获（close over）局部变量，也应当同样捕获局部实例。然而，如果捕获的实例不反映在函数的类型中，就会有一个令人不快的后果：参数性被破坏，free theorem 失效。为了说明，考虑 `f2` 的如下变体：

```haskell
         f3 :: Show a => a -> String
         f3 x =
           let instance Show Int
             where show x = if x == 0 then "zero" else "nonzero"
           in show x
```

从类型看，`f3` 处理参数只能借助调用者提供的 `show` 实现，即调用处作用域中的 `Show` 实例。因此，在下面这个只有一个 `Show` 实例的程序中，

```haskell
         instance Show Int where show _ = "const"
         f3_Int :: Int -> String
         f3_Int x = f3 x
```

`f3_Int` 应当是一个常函数——这是一个 free theorem 的推论。然而，按我们对 `f3` 的实现，`f3_Int 0` 和 `f3_Int 1` 给出不同的结果。为了保持参数性，被捕获的实例必须以某种方式出现在函数的签名中——最好还能保持主类型，从而保住类型推断。这会让类型系统变复杂。

在相反的方法中，局部实例不被捕获——它们的行为像动态绑定的变量。这时我们会期望 `f2 (1::Int)` 返回 "1"。这种方法也是合理的，也同样有问题。GHC 看到我们的调用把多态的 `f2` 应用于 `Int` 参数，可能决定把 `f2` 特化到这个类型。这种特化消除了间接的类型类方法调用，对性能至关重要，GHC 也确实会这样做。在我们的情形中，编译器会生成 `f2` 的一个特化版本：

```haskell
         f2_Int :: Int -> String
         f2_Int x =
           let instance Show Int where show _ = "one"
           in show x
```

它看起来正像我们开头的 `f1`，而 `f1` 应用于 `1` 时返回 `"one"`。因此特化改变了函数的行为。没有局部实例时，特化很容易理解：GHC 可以随意创建一个多态函数的副本，在某个特定类型上实例化它，并把在该类型上对多态函数的调用替换为对特化版本的调用。用户或工具在优化或重构代码时，自己也可以执行这样的过程。有了不被捕获的局部实例，特化就会改变程序的行为。

让事情更复杂的是，对于下面的 `f4`，`f4 (1::Int)` 应当返回什么？

```haskell
         f4 :: Show a => a -> String
         f4 x =
           let instance Show Int where show _ = "two"
           in f2 x
```

引入“参数重载”（用现代术语说就是类型类）的 Stefan Kaes 选择了“闭包语义”。在他的系统中，所有实例都是局部的。Duggan 和 J. Ophel（2002）对局部实例的处理也许是最全面的。他们的提议同时支持闭包语义和非闭包语义，用所谓的开放 kind 和封闭 kind 加以区分。这确实让类型系统变复杂了。

还有一种方法是“Implicit Configurations”（HW 2004）所提倡的：对局部实例加以限制，使前面看到的那些问题不会出现。这一限制禁止了迄今为止展示的所有例子。用户只能定义类似下面这样的东西

```haskell
         data Any = forall s. Any s  -- 存在类型
         any = Any ()

         fq :: (forall a. Show a => a -> String) -> String
         fq k = case any of
                 Any (some::s) ->
                   let instance Show (s,Int) where ...
                   in k (some,10)
```

也就是说，局部实例必须包含一个像上面的 `s` 那样的“不透明”类型。非正式地说，只允许那些不可能与作用域中任何其他实例重叠的局部实例。这个限制是否太严了？只有经验才能回答。

总之，局部实例问题目前是一个工程问题，要靠#emph[经验性地]权衡各种提议的利弊来解决。顺带一提，“Implicit Configurations”论文指出了一种在 2004 年的 Haskell 中模拟所提议的局部实例的方法——这样就可以做实验、积累经验了。

感谢 Gesh `@gesh.uni.cx` 和 Jun Inoue 富有洞见的讨论。

=== 版本

当前版本为 2014 年 10 月。

=== 参考文献

D. Duggan and J. Ophel: Open and closed scopes for constrained genericity. \
Theoretical Computer Science, 275, 215-258, 2002. \
#link("http://dx.doi.org/10.1016/S0304-3975(01)00129-3")

#link("https://okmij.org/ftp/Haskell/types.html#Prepose")[Implicit configurations -- or, type classes reflect the values of types]（已收入本文集的《近似的依赖类型程序设计》） \
这篇论文描述了针对配置问题所提出的所有方法，包括隐式参数、全局变量、Reader 单子和局部实例。

Philip L. Wadler and Stephen Blott: How to Make Ad-Hoc Polymorphism Less Ad Hoc \
Proc. POPL 1989, pp. 60-76.

#link("https://okmij.org/ftp/Computation/typeclass.html#Kaes")[The pioneering work of Stefan Kaes]（已收入本文集的《类型类的实现与理解》） \
Kaes 论文中引入的参数重载系统是围绕局部实例乃至局部类型类构建的。

Atze Dijkstra, Gerrit van den Geest, Bastiaan Heeren, S. Doaitse Swierstra: Modelling Scoped Instances with Constraint Handling Rules \
Technical Report, Utrecht University, 2007 \
这篇论文非常详细地讨论了局部实例带来的问题。它提出了一个有趣的解决方案，让程序员规定实例消解的启发式方法。

== 类型类重载的函数：带回溯的二阶类型类编程

我们演示在类型的类上多态的函数。这种（2 阶多态的）函数的每个实例都使用普通的 1 阶多态方法，来泛型地处理许多类型的值，这些类型都是那个 2 阶实例类型类的成员。因此，类型类约束被当作一等实体来操纵。我们还演示了如何编写带回溯的类型类实例：如果一个实例不适用，类型检查器将选择“下一个”实例——这里的“下一个”有精确的含义。

我们给出一种#emph[简洁地]描述类型的类的方法，使用并、类的差和不受限的集合概括。这些类型的类可以是封闭的，也可以是开放的（可扩展的）。设置好之后，我们就可以写出任意多个在这些类型类上重载的函数。我们的函数在某个特定类型类上的实例，可以用多态函数泛型地处理该类型类的所有成员。因此我们的函数是二阶多态的。

=== 版本

当前版本为 1.1，2006 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/poly2.txt")[`poly2.txt`]（14K） \
带讲解的完整文章 \
它最初发表在 Haskell 邮件列表上，2006 年 11 月 19 日星期日 16:54:34 -0800 (PST)

#link("https://okmij.org/ftp/Haskell/poly2.hs")[`poly2.hs`]（9K） \
完整的 Haskell 源代码

#link("https://okmij.org/ftp/Haskell/is-of-class.hs")[`is-of-class.hs`]（4K） \
根据类型对数据分类的一个自成一体的小例子 \
这段自成一体的代码定义了函数 `is_of_class`，静态地检查类型为 `x` 的对象是否是类 `c` 的成员。类型的类通过枚举、集合并、集合差和不受限的集合概括来定义。\
代码最初以 Re: Trying to avoid duplicate instances 为题发表在 Haskell-Cafe 邮件列表上，2008 年 5 月 13 日星期二 23:04:29 -0700 (PDT)

== 根据上下文选择类型类实例

类型类让我们能根据表达式的类型来重载操作。常有人希望能根据表达式的类型所属的类来重载。例如，我们想定义一个重载操作 `print`，当它应用于可显示的表达式，即类型是类 `Show` 成员的表达式时，等价于 `putStrLn . show`。对于其他类型，操作 `print` 应当做些不同的事（例如，打印没有可用的 show 函数，或者对于 Typeable 表达式，改为写出它们的类型）。

朴素的办法显然行不通

```haskell
         instance Show a => Print a where
           print x = putStrLn (show x)
         instance        Print a where
           print x = putStrLn "No show method"
```

因为两个实例有相同的实例头 `Print a`，类型检查器会认为它们重复。下面的 Wiki 页面描述了可行的解决方案，它依赖于带函数依赖的多参数类型类，以及描述类 Show 成员关系的类型层面谓词。诀窍是把一个或成功或失败的约束 `(C a)` 改写为一个谓词约束 `(C' a flag)`，它总是成功，但一旦解除，就把 `flag` 与类型层面的布尔值 `HTrue` 或 `HFalse` 合一。

与 Simon Peyton-Jones 的合作研究。

=== 版本

当前版本为 1.1，2008 年 4 月。

=== 参考文献

讲解这一技术及其几种变体的 Wiki 页面 \
#link("http://haskell.org/haskellwiki/GHC/AdvancedOverlap")

#link("https://okmij.org/ftp/Haskell/typecast.html")[Type improvement constraint, local functional dependencies, and a type-level typecase]（已收入本文集） \
定义类型层面谓词的方法

后文“对类型所属的类的动态分派” \
一个更“动态”的解决方案

前面“类型类重载的函数：带回溯的二阶类型类编程”一节 \
构建类型的类并定义其成员谓词的一个例子

== 对类型所属的类的动态分派

这条消息给出了 Haskell 中动态类型#emph[类]转换的一个例子。我们想根据类型所属的类而不是类型本身来分派。换句话说，我们想模拟 `IsInstanceOf`。这个问题最初是由 Hal Daume III 提出的，他在 Haskell 邮件列表上写道：

#quote(block: true)[
我希望能模拟一种基于类实例的动态分派。基本上就是一个函数，它接受一个值，根据这个值是哪些类的实例来做某件事。我已经试了一阵子，想模拟类似下面这样的东西：

```haskell
             class Foo a where { foo :: a -> Bool }
            class Bar a where { bar :: a -> Bool }
            foo x
              | typeOf x `instanceOf` Foo = Just (foo x)
              | typeOf x `instanceOf` Bar = Just (bar x)
              | otherwise                 = Nothing
```
]

下面的代码展示了如何在类型类上下文上实现动态分派。没有使用任何不安全的操作。最后的测试表明，我们确实能模拟 Hal 想要的例子。

=== 版本

当前版本为 1.1，2003 年 3 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/class-based-dispatch.lhs")[`class-based-dispatch.lhs`]（4K） \
文学式 Haskell 源代码，附一个测试 \
代码最初以 simulating dynamic dispatch 为题发表在 Haskell 邮件列表上，2003 年 3 月 23 日星期日 13:41:48

Hal Daume III: simulating dynamic dispatch. 陈述这个问题的消息，2003 年 3 月 20 日发表在 Haskell 邮件列表上。\
#link("http://www.haskell.org/pipermail/haskell/2003-March/011518.html")

前面“根据上下文选择类型类实例”一节 \
另一种选择：对类型所属的类的#emph[静态]分派

== 函数依赖的模型检查

给定带函数依赖的多参数类型类声明及其一组实例，我们说明如何检查这些实例是否符合函数依赖。如果检查失败，我们给出一个反例，这比编译器的错误消息更有帮助。我们的检查器是一段简单的 Prolog 代码，它满足了当下的实际需要：遗憾的是，当 `UndecidableInstances` 扩展打开时，GHC 不再做函数依赖符合性检查。不符合的实例被接纳下来并引起问题，但问题出现在较晚的时间和地点，还伴随着更难理解的错误消息。

函数依赖已经被理解得相当透彻，见 M. P. Jones 和 M. Sulzmann 的工作。据 Mark P. Jones 说，它们受关系数据库中的函数依赖启发，也与之颇为相近。在类声明

```haskell
         class C a b | a -> b where cm :: a -> b
```

中，函数依赖 `a->b` 断言如下蕴涵

```
          (*)  C a1 b1, C a2 b2, a1 ~ a1 ===> b1 ~ b2
```

#footnote[译注　按函数依赖的含义，式中的 `a1 ~ a1` 应为 `a1 ~ a2`，原文如此。]其中 `~` 表示类型相等。我们把类型类看作定义了类型上的一个谓词：如果 `C` 有一个匹配 `C t1 t2` 的实例，即对 `t1` 和 `t2` 会被选中的实例，那么 `C t1 t2` 对类型 `t1` 和 `t2` 成立。一方面，蕴涵 (\*) 让我们推导出类型相等的证明，用来改进其他类型并消解进一步的约束。例如，如果我们输入下面的实例和定义

```haskell
         instance C Bool Int where ...

         f x = cm (not x)
```

GHC 为 `f` 推断出类型 `Bool -> Int`。没有函数依赖时，推断出的类型是多态的：`C Bool b => Bool -> b`。如果使用 `f` 的上下文不约束 `f` 的结果类型，用户就不得不写一个类型标注，帮助编译器为 `C` 选择实例。由于我们的实例告诉编译器 `C Bool Int` 成立，蕴涵 (\*) 就说 `C Bool b ===> b ~ Int`。因此约束 `C Bool b` 可以从 `f` 的类型中解除，`b` 被改进为 `Int`。

函数依赖也是对实例集合的一个限制。如果我们输入的 `C` 的实例违反了蕴涵 (\*)，编译器就应当拒绝这个程序。有时，错误消息让人很难弄清实例究竟错在哪里。下面这段简单的 Prolog 代码就是为了帮忙，它打印出违反函数依赖的一个反例。代码在有和没有重叠实例时都能工作。这个程序是一个针对 (\*) 这类蕴涵的简单模型检查器。

我们的第一个例子有一个类型类和两个实例

```haskell
         class C a b | a -> b
         instance C Bool Int
         instance C [a] [b]
```

每个实例编码为一个 Prolog 子句：

```prolog
         c(i1,bool,int).
         c(i2,[_A],[_B]).
```

在 Haskell 中，小写的类型标识符是变量，大写的是类型常量。在 Prolog 中则恰好相反。`c` 的第一个参数标识实例。带下划线的变量是单例变量（如果省略下划线，解释器会给出警告）。

下面是模型检查代码本身

```prolog
         ?- G = (c(_,X,Y), c(_,X,Y1)),
            G, Y \== Y1,
            print('counterexample: '), instantiate(G), print(G), nl.
```

我们搜索类型 `X`、`Y` 和 `Y1`，使得 `c(_,X,Y)` 和 `c(_,X,Y1)` 都成立且 `Y` 不同于 `Y1`。如果搜索成功，我们就打印出找到的类型。（实际上，我们打印的是找到的类型的一个 ground 化，这让打印结果更好看。）上面的程序确实找到了一个反例：`c(i2, [t2], [t3]), c(i2, [t2], [t4])`。也就是说，可以为 `C [t2] [t3]` 和 `C [t2] [t4]` 选择实例，其中 `t2`、`t3`、`t4` 是某些互不相同的类型；特别是 `t3` 不同于 `t4`。由于违反了蕴涵 (\*)，程序必须被拒绝。

这段 Prolog 代码用了语法不等 `\==`，它定义为 `==` 的否定。普通的 Prolog 相等 `Term1 = Term2` 成立，当且仅当存在对 `Term1` 和 `Term2` 中自由变量的一个代换使这两个项完全相同。这种相等由合一来判定。语法相等 `Term1 == Term2` 成立，当且仅当这两个项在#emph[任何]代换下都完全相同。如果 `X` 和 `Y` 是两个自由变量，那么 `X = Y` 成立（使这两个变量共享），但 `X == Y` 失败。相应地，`X \== Y` 成功（而 `X \== X` 失败）。

我们的第二个例子有重叠的实例：

```haskell
         class C a b | a -> b
         instance C Bool Int
         instance C a b
```

编码为

```prolog
         c(i1,bool,int).
         c(i2,_A,_B).
```

同样的 Prolog 查询产生反例：`c(i1, bool, int), c(i2, bool, t1)`。也就是说，`C Bool Int` 可以消解到第一个实例，而 `C Bool t1`（`t1` 不同于 `Int`）也可以消解，消解到第二个实例。程序应当被拒绝。

对函数依赖的违反通常更难看出来。下面是一个真实的例子，由 Wolfgang Jeltsch 于 2003 年 8 月发表在 Haskell 邮件列表上。

```haskell
         class C a b c | a b -> c where ...
         instance C a b c => C a (x,y,b) c where ...
         instance C a (a,c,b) c where ...
```

它的 Prolog 编码、模型检查查询和找到的反例如下

```prolog
         c(c2,   A,tup(A,C,_B), C).
         c(c1(I),A,tup(_X,_Y,B),C) :- c(I,A,B,C).

         ?- G = (c(_,X,Y,Z), c(_,X,Y,Z1)),
            G, Z \== Z1,
            print('counterexample: '), instantiate(G), print(G), nl.

         %% counterexample: c(c2,     t11, tup(t11, t12, tup(t11, t13, t14)), t12),
         %%                 c(c1(c2), t11, tup(t11, t12, tup(t11, t13, t14)), t13)
```

我们描述了如何检查一个带函数依赖的类型类的实例是否符合该依赖。方法是对函数依赖所表示的蕴涵作模型检查。如果检查失败，它会给出一个反例，即一组违反依赖的具体实例。

=== 版本

当前版本为 2003 年版；2011 年有小的改动。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/fd-check.prl")[`fd-check.prl`]（5K） \
所有例子的完整 Prolog 代码 \
代码中有更多的例子，有的有重叠，有的没有，涉及几个类型类参数之间或几个类型类之间的依赖。

Peter J. Stuckey and Martin Sulzmann: The theory of overloading. \
TOPLAS, 2005, v27, N6, 1216-1269

Mark P. Jones, Iavor S. Diatchki: Language and Program Design for Functional Dependencies. \
Haskell Symposium 2008 \
#link("http://web.cecs.pdx.edu/~mpj/pubs/fundeps-design.html")

Iavor S. Diatchki: TypeFamilies vs. FunctionalDependencies & type-level recursion \
2011 年 6 月 15 日星期三 10:10:14 -0700 发表在 Haskell' 列表上的消息。\
这条消息解释了 GHC 的一个缺陷：当 `UndecidableInstances` 打开时，它不能对照函数依赖验证实例。Iavor 提出了一个修正。

== 为 UndecidableInstances 辩护

类实例和类型族实例声明都要服从一组严格的条件：类实例的 Paterson 条件和覆盖条件（GHC 用户指南 6.10.4 版第 7.6.3 节“Instance declarations”），以及类型族的类似条件（第 7.7.2.2.3 节“Decidability of type synonym instances”）。这些条件确保消解类约束或规范化类型函数应用的过程总会终止。

这些条件相当严苛，GHC 提供了一种解除它们的办法，即 `LANGUAGE` 编译指示 `UndecidableInstances`。然而这个编译指示让人避之不及。这种态度有充分的理由：如果解除这些条件，我们就能写出让类型检查器陷入无限循环的实例（尽管只是潜在地：终止由递归深度上限保证，上限由标志 `-fcontext-stack` 设定）。第 7.6.3.2 节“Undecidable instances”描述了两个这样的（相当微妙的）情形。

不过，同样确实的是：要确保类型规范化可判定，Paterson 条件和覆盖条件是充分的，但绝非必要。有些明显是全的类型函数也被这些条件拒绝了。本文给出一个简单的例子，主张更宽容地对待 `UndecidableInstances`。这个扩展并不总是坏的，不应该一见就皱眉。

我们的例子确实很简单：

```haskell
         {-# LANGUAGE TypeFamilies #-}

         type family I x :: *
         type instance I x = x

         type family B x :: *
         type instance B x = I x
```

GHC 6.8.3 和 GHC 6.10.4 不接受这段代码。编译器抱怨道：

```
         Application is no smaller than the instance head
           in the type family application: I x
         (Use -fallow-undecidable-instances to permit this)
         In the type synonym instance declaration for `B'
```

然而这里不可能有任何发散的归约序列！类型族 `I` 是恒等函数，类型族 `B` 是它的别名。没有递归。类型族是开放的这一事实在这里无关紧要：我们代码中的类型族实际上是封闭的，因为不能再为 `I` 和 `B` 定义任何实例（否则就有重叠的风险，而类型族理所当然地不支持重叠）。

GHC 之所以抱怨，是因为它逐个实例地检查终止性。要看出上面这个类型程序的终止性，我们应当把实例 `I` 和 `B` 放在一起考虑。这时我们会看到 `I` 并不引用 `B`，所以没有循环。这种针对一组实例的全局终止性检查超出了 GHC 的能力。可以说这是正确的决定：毕竟，GHCi 不是一个全功能的定理证明器。

因此，有些明显可判定的类型程序需要 `UndecidableInstances`。不应该一概给这个扩展贴上污名。

总之，`UndecidableInstances` 不是一个危险的标志。它永远不会让类型检查器接受一个“出错”的程序。使用这个标志唯一的坏后果是，类型检查器可能告诉我们，在给定的上下文栈深度上限下，它无法判定我们的程序是否良类型。我们可以要求类型检查器再努力一点（用更大的深度上限），或者仔细检查我们的程序，找出问题所在。

`UndecidableInstances` 很像原始递归判据：所有原始递归函数肯定会终止；非原始递归函数一般不会。然而，有许多类非原始递归函数是全的。要看出它们的全性，就必须使用更复杂的判据。
