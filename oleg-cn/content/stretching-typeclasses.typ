#import "../common.typ": *

= 把类型类用到极致 <oleg-stretching-typeclasses>

#note[原文：#link("https://okmij.org/ftp/Haskell/TypeClass.html")[Stretching Type Classes]（页面标题 Attractive Type Classes），作者最后更新于 2015 年 2 月 4 日。]

#note[相关文章：本文集所收的《类型类的实现与理解》《类型相等谓词：从 OverlappingInstances 到克服它》《类型改进约束、局部函数依赖与类型层面的 typecase》。]

== 以类为参数的类，以及类型层面的对数

类型层面的一进制 Peano 数码上，可以定义三元的加法、乘法和乘方关系，它们可逆而且终止，#emph[任意]两个运算数都决定第三个。阶乘关系同样可逆。这样，Peano 数码上所有常见的算术运算就齐全了，包括以 n 为底的离散对数、n 次方根和阶乘的逆。后面这几种运算以及除法，都由泛型的定义求逆得到，所逆的是乘方、阶乘和乘法，每种只需几行代码。这种求逆方法适用于（类型层面）数码的任何表示，无论二进制还是十进制。

求逆器本身是泛型的：它是一个类型类#emph[函数]，即一个以要“求逆”的类型类为参数的类型类。求逆器是一个简单的#emph[类型上的高阶 for 循环]。Haskell' 邮件列表上曾有人提议，要给类型和类以平等的权利。其实，在加上多参数类型类的 Haskell98 中，从实用的角度看，类已经是一等的了：很容易定义类型类上的（甚至高阶的）类型函数。

这样一来，在类型中实现 RSA 就比较直截了当了。这促使 Graham Klyne 在 Haskell Cafe 上评论道：“我看，这下‘类型安全’有了全新的含义。”

=== 版本

当前版本为 1.1，2006 年 2 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/PeanoArithm.lhs")[`PeanoArithm.lhs`]（已收入本文集的《以类为参数的类，以及类型层面的对数》）（8K） \
文学式 Haskell 源代码，附测试 \
代码最初以 Class-parameterized classes, and the type-level logarithm 为题发表在 Haskell 邮件列表上，2006 年 2 月 2 日星期四 22:42:08 -0800 (PST)

== 只有一个类型类的 Haskell

类型类在 Haskell 中根深蒂固，很难想象没有它们的 Haskell 会是什么样子。然而，即使去掉类型类声明和标准类型类，只给语言留下一个固定的、预定义的、只有一个方法的类型类，表达能力也毫无损失。Haskell98 的类型类编程惯用法仍然全都写得出来，包括构造子类、多参数类型类，甚至一部分函数依赖。加上相等约束，就有了所有的函数依赖、有界存在类型，甚至关联数据类型。由此可以看清，类型类就是方法包；还可以得到一个重载解析的模型，比 Hall 等人的模型更简单。

下面的文章介绍 Haskell 的一个子集（称为 Haskell1），它只有一个预定义的类型类 `C`，这个类只有一个方法 `ac`。可以给 `C` 添加更多的实例，但不能定义更多的类型类或方法。尽管有这一限制，重载的数值函数、`show` 和 `minBound` 仍能实现，单子及其扩展即受限单子也能定义，还能定义单子变换器，例如 `MonadError`，可见 Haskell1 支持一部分函数依赖。

为了表示其余的函数依赖，我们引入 Haskell1'，即加上了预定义约束 TypeCast 的 Haskell1。这个约束用户不能扩展，可以看作内建的。事实上，自 GHC 6.12 起，它已经是内建约束 `t1 ~ t2` 了。我们在 Haskell1' 中实现了 Chakravarty、Keller、Peyton Jones 和 Marlow 的论文“Associated Types with Class”（POPL2005）中用来说明动机的例子。最后引入方法包，它们类似于 Haskell98 的类，并用它们定义有界存在类型。

Haskell1 不是一门新语言，也不需要新的编译器。它只是 Haskell 的一个子集；“去掉”类型类声明靠的是编程纪律，而不是修改语法。

Gerrit van den Geest 好心地指出了 Haskell 类型类的另一种重新设计：Odersky、Wadler 和 Wehr 的 System O。不过 System O 有一个限制：在类型 `a` 上重载的函数，其类型必须形如 `a -> t`，而且 `a` 不在 `t` 中自由出现。因此，System O 无法表达 `fromInteger` 和 `minBound` 这样的函数。Haskell1 没有这样的限制，能表达 Haskell 的任何重载函数。只许 Haskell 有一个特别选定的类型类，根本算不上什么限制。

=== 版本

当前版本为 1.1，2007 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/Haskell1/Haskell1.txt")[`Haskell1.txt`]（已收入本文集的《只有一个类型类的 Haskell》）（10K） \
完整的文章 \
它最初发表在 Haskell 邮件列表上，2007 年 2 月 28 日星期三 23:56:47 -0800 (PST)

#link("https://okmij.org/ftp/Haskell/Haskell1/Class1.hs")[`Class1.hs`]（7K） \
在 Haskell1 中表达 Haskell98 的类型类惯用法

#link("https://okmij.org/ftp/Haskell/Haskell1/Class2.hs")[`Class2.hs`]（10K） \
Haskell1' 及其表达能力 \
除了唯一的预定义类 `C`，我们还假定有 TypeCast。后者用户不能扩展，可以看作预定义的约束。不过，要定义 TypeCast，需要不可判定实例扩展。别的都不需要这个扩展；而且，TypeCast 是封闭的、非递归的，所以肯定是可判定的。

#link("https://okmij.org/ftp/Haskell/types.html#restricted-datatypes")[Restricted Monads]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）

== 局部实例：屡被讨论，至今仍未实现

局部类型类实例经常出现在各种讨论和论坛中。这并非近来才有的风气：早在 2000 年前后，就有几篇学术论文以它为题。局部实例尤其出现在#emph[配置问题]中：设置和传播各种偏好参数，比如美化打印器的页面宽度，或数值代码的容差和舍入模式。它们甚至可以追溯得更远：最早关于类型类和参数重载的论文，即 Kaes 1988 年的论文以及 Wadler 和 Blott 1989 年的论文，都讨论了局部实例。Kaes 的原型语言甚至实现了它们。为什么 Haskell 至今仍没有它们？

毫无疑问，人们很想要局部实例。然而，把它们加入 Haskell 有几种不同的方式，每种都有自己的语义，也都有自己的问题，而且很可能得不偿失。本文用简单的例子说明这些问题。

假设 Haskell 有局部实例，用 `let instance` 形式定义。考虑下面的函数：

```haskell
         f1 :: Int -> String
         f1 x =
           let instance Show Int where show _ = "one"
           in show x
```

它的类型中没有 `Show` 约束：`show` 应用于 `x::Int`，而作用域中有匹配的 `Show` 实例。因此 `f1 1` 应当求值为 "one"。然而在下一个例子中，

```haskell
         f2 :: Show a => a -> String
         f2 x =
           let instance Show Int where show _ = "one"
           in show x
```

变量 `x` 是多态的，`show` 的重载无法消解，因此函数的类型中有 `Show` 约束。`f2 (1::Int)` 应当返回什么？

有人会主张：函数既然会捕获（close over）局部变量，也应当同样捕获局部实例。然而，如果捕获的实例不反映在函数的类型中，就会有一个令人不快的后果：参数性遭到破坏，free theorem 失效。来看 `f2` 的如下变体：

```haskell
         f3 :: Show a => a -> String
         f3 x =
           let instance Show Int
             where show x = if x == 0 then "zero" else "nonzero"
           in show x
```

从类型看，要处理参数，`f3` 只能借助调用者提供的 `show` 实现，即调用处作用域中的 `Show` 实例。因此，在下面这个只有一个 `Show` 实例的程序中，

```haskell
         instance Show Int where show _ = "const"
         f3_Int :: Int -> String
         f3_Int x = f3 x
```

由 free theorem 可知，`f3_Int` 应当是常函数。然而，按我们对 `f3` 的实现，`f3_Int 0` 和 `f3_Int 1` 给出不同的结果。为了保持参数性，捕获的实例必须以某种方式出现在函数的签名中，最好还能保持主类型，这样才保得住类型推断。这会让类型系统变复杂。

相反的方法是不捕获局部实例，让它们像动态绑定的变量那样起作用。这时，`f2 (1::Int)` 应当返回 "1"。这种方法也说得通，却也同样有问题。GHC 看到这个调用把多态的 `f2` 应用于 `Int` 参数，可能决定把 `f2` 特化到这个类型。这种特化消除了间接的类型类方法调用，对性能至关重要，GHC 也确实会这样做。在这里，编译器会生成 `f2` 的一个特化版本：

```haskell
         f2_Int :: Int -> String
         f2_Int x =
           let instance Show Int where show _ = "one"
           in show x
```

它看起来正像开头的 `f1`，而 `f1` 应用于 `1` 时返回 `"one"`。因此特化改变了函数的行为。没有局部实例时，特化很容易理解：GHC 可以随意给多态函数造一个副本，在某个特定类型上实例化它，凡是在该类型上的调用，都改为调用这个特化版本。用户或工具在优化或重构代码时，自己也可以这样做。如果有局部实例而又不捕获它们，特化就会改变程序的行为。

让事情更复杂的是，对于下面的 `f4`，`f4 (1::Int)` 应当返回什么？

```haskell
         f4 :: Show a => a -> String
         f4 x =
           let instance Show Int where show _ = "two"
           in f2 x
```

引入“参数重载”（用现代术语说就是类型类）的 Stefan Kaes 选择了“闭包语义”。在他的系统中，所有实例都是局部的。局部实例也许数 Duggan 和 J. Ophel（2002）处理得最全面。他们的提议同时支持闭包语义和非闭包语义，用所谓的开放 kind 和封闭 kind 加以区分。这确实让类型系统变复杂了。

“Implicit Configurations”（HW 2004）提倡另一种方法：限制局部实例，使前面看到的那些问题不会出现。这样一来，以上所有的例子都在禁止之列。用户只能定义类似下面这样的东西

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

总之，局部实例问题目前是一个工程问题，要靠#emph[经验性地]权衡各种提议的利弊来解决。顺带一提，“Implicit Configurations”论文指出，用 2004 年的 Haskell 就能模拟所提议的局部实例，这样就能做实验、积累经验了。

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
这篇论文非常详细地讨论了局部实例带来的问题。它提出了一个有趣的解决方案，让程序员规定实例解析的启发式方法。

== 类型类重载的函数：带回溯的二阶类型类编程

函数还可以在类型的类上多态。这种（2 阶多态的）函数的每个实例都使用普通的 1 阶多态方法，来泛型地处理许多类型的值，这些类型都是那个 2 阶实例类型类的成员。也就是说，类型类约束在这里成了可以操纵的一等实体。还可以编写带回溯的类型类实例：如果一个实例不适用，类型检查器将选择“下一个”实例——这里的“下一个”有精确的含义。

这里有一种办法，可以用并、类的差和不受限的集合概括，#emph[简洁地]描述类型的类。这些类型的类可以是封闭的，也可以是开放的（可扩展的）。设置好之后，就可以写出任意多个在这些类型类上重载的函数。这种函数在某个特定类型类上的实例，可以用多态函数泛型地处理该类型类的所有成员。因此它是二阶多态的。

=== 版本

当前版本为 1.1，2006 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/poly2.txt")[`poly2.txt`]（已收入本文集的《按类型类重载的函数：带回溯的二阶类型类编程》）（14K） \
带讲解的完整文章 \
它最初发表在 Haskell 邮件列表上，2006 年 11 月 19 日星期日 16:54:34 -0800 (PST)

#link("https://okmij.org/ftp/Haskell/poly2.hs")[`poly2.hs`]（9K） \
完整的 Haskell 源代码

#link("https://okmij.org/ftp/Haskell/is-of-class.hs")[`is-of-class.hs`]（4K） \
根据类型对数据分类的一个自成一体的小例子 \
这段自成一体的代码定义了函数 `is_of_class`，静态地检查类型为 `x` 的对象是否是类 `c` 的成员。类型的类用枚举、集合并、集合差和不受限的集合概括来定义。\
代码最初以 Re: Trying to avoid duplicate instances 为题发表在 Haskell-Cafe 邮件列表上，2008 年 5 月 13 日星期二 23:04:29 -0700 (PDT)

== 根据上下文选择类型类实例

用类型类，可以根据表达式的类型来重载操作。常有人希望能根据表达式的类型所属的类来重载。例如，我们想定义一个重载操作 `print`，当它应用于可显示的表达式，即类型是类 `Show` 成员的表达式时，等价于 `putStrLn . show`。对于其他类型，操作 `print` 应当做些不同的事（例如，打印没有可用的 show 函数，或者对于 Typeable 表达式，改为写出它们的类型）。

朴素的办法显然行不通

```haskell
         instance Show a => Print a where
           print x = putStrLn (show x)
         instance        Print a where
           print x = putStrLn "No show method"
```

因为两个实例有相同的实例头 `Print a`，类型检查器会认为它们重复。下面的 Wiki 页面描述了可行的解决方案，它依赖于带函数依赖的多参数类型类，以及描述类 Show 成员关系的类型层面谓词。诀窍是把一个或成功或失败的约束 `(C a)` 改写为一个谓词约束 `(C' a flag)`，后者总是成功，并且在解除时把 `flag` 与类型层面的布尔值 `HTrue` 或 `HFalse` 合一。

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

下面的帖子举例说明 Haskell 中的动态类型#emph[类]转换。分派的依据不是类型本身，而是类型所属的类。换句话说，要模拟 `IsInstanceOf`。这个问题最初是由 Hal Daume III 提出的，他在 Haskell 邮件列表上写道：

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

下面的代码说明怎样根据类型类的上下文来实现动态分派。代码没有使用任何不安全的操作。最后的测试表明，Hal 想要的例子确实能模拟。

=== 版本

当前版本为 1.1，2003 年 3 月 23 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/class-based-dispatch.lhs")[`class-based-dispatch.lhs`]（已收入本文集的《按类型类作动态分派》）（4K） \
文学式 Haskell 源代码，附一个测试 \
代码最初以 simulating dynamic dispatch 为题发表在 Haskell 邮件列表上，2003 年 3 月 23 日星期日 13:41:48

Hal Daume III: simulating dynamic dispatch. 陈述这个问题的消息，2003 年 3 月 20 日发表在 Haskell 邮件列表上。\
#link("http://www.haskell.org/pipermail/haskell/2003-March/011518.html")

前面“根据上下文选择类型类实例”一节 \
另一种选择：对类型所属的类的#emph[静态]分派

== 函数依赖的模型检查

给定带函数依赖的多参数类型类声明及其一组实例，怎样检查这些实例是否符合函数依赖？如果不符合，最好还能给出一个反例，这比编译器的错误消息更有帮助。本文的检查器是一段简单的 Prolog 代码，正合当下的实际需要：遗憾的是，当 `UndecidableInstances` 扩展打开时，GHC 不再做函数依赖符合性检查。它会接纳不符合的实例，直到后来才在别处出问题，错误消息也更难理解。

人们对函数依赖已经理解得相当透彻，见 M. P. Jones 和 M. Sulzmann 的工作。据 Mark P. Jones 说，它们受关系数据库中的函数依赖启发，也与之颇为相近。在类声明

```haskell
         class C a b | a -> b where cm :: a -> b
```

中，函数依赖 `a->b` 断言如下蕴涵

```
          (*)  C a1 b1, C a2 b2, a1 ~ a1 ===> b1 ~ b2
```

#footnote[译注　按函数依赖的含义，式中的 `a1 ~ a1` 应为 `a1 ~ a2`，原文如此。]其中 `~` 表示类型相等。类型类可以看作类型上的一个谓词：如果 `C` 有一个匹配 `C t1 t2` 的实例，即对 `t1` 和 `t2` 会被选中的实例，那么 `C t1 t2` 对类型 `t1` 和 `t2` 成立。一方面，由蕴涵 (\*) 可以推出类型相等的证明，用来改进其他类型，进而消解别的约束。例如，如果输入下面的实例和定义

```haskell
         instance C Bool Int where ...

         f x = cm (not x)
```

GHC 为 `f` 推断出类型 `Bool -> Int`。没有函数依赖时，推断出的类型是多态的：`C Bool b => Bool -> b`。如果使用 `f` 的上下文不约束 `f` 的结果类型，用户就不得不写一个类型标注，帮助编译器为 `C` 选择实例。由于已有的实例告诉编译器 `C Bool Int` 成立，蕴涵 (\*) 就说 `C Bool b ===> b ~ Int`。因此约束 `C Bool b` 可以从 `f` 的类型中解除，`b` 改进为 `Int`。

函数依赖也是对实例集合的一个限制。如果输入的 `C` 的实例违反了蕴涵 (\*)，编译器就应当拒绝这个程序。有时，错误消息让人很难弄清实例究竟错在哪里。下面这段简单的 Prolog 代码就是来帮忙的，它会打印出违反函数依赖的一个反例。不论有没有重叠实例，它都能工作。这个程序是一个针对 (\*) 这类蕴涵的简单模型检查器。

第一个例子有一个类型类和两个实例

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

它搜索类型 `X`、`Y` 和 `Y1`，要求 `c(_,X,Y)` 和 `c(_,X,Y1)` 都成立且 `Y` 不同于 `Y1`。如果搜索成功，就打印出找到的类型。（实际上打印的是找到的类型的一个 ground 化，这样更好看。）上面的程序确实找到了一个反例：`c(i2, [t2], [t3]), c(i2, [t2], [t4])`。也就是说，可以为 `C [t2] [t3]` 和 `C [t2] [t4]` 选择实例，其中 `t2`、`t3`、`t4` 是某些互不相同的类型；特别是 `t3` 不同于 `t4`。由于违反了蕴涵 (\*)，这个程序必须拒绝。

这段 Prolog 代码用了语法不等 `\==`，它定义为 `==` 的否定。普通的 Prolog 相等 `Term1 = Term2` 成立，当且仅当存在对 `Term1` 和 `Term2` 中自由变量的一个代换使这两个项完全相同。这种相等由合一来判定。语法相等 `Term1 == Term2` 成立，当且仅当这两个项在#emph[任何]代换下都完全相同。如果 `X` 和 `Y` 是两个自由变量，那么 `X = Y` 成立（使这两个变量共享），但 `X == Y` 失败。相应地，`X \== Y` 成功（而 `X \== X` 失败）。

第二个例子有重叠的实例：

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

同样的 Prolog 查询产生反例：`c(i1, bool, int), c(i2, bool, t1)`。也就是说，`C Bool Int` 可以消解到第一个实例，而 `C Bool t1`（`t1` 不同于 `Int`）也可以消解，消解到第二个实例。这个程序应当拒绝。

函数依赖遭到违反，通常不这么容易看出来。下面是一个真实的例子，由 Wolfgang Jeltsch 于 2003 年 8 月发表在 Haskell 邮件列表上。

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

以上说明了怎样检查类型类的实例是否符合函数依赖。方法是对函数依赖所表示的蕴涵作模型检查。如果检查失败，就会得到一个反例，即一组违反依赖的具体实例。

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

这些条件相当严苛，GHC 提供了一种解除它们的办法，即 `LANGUAGE` 编译指示 `UndecidableInstances`。然而人们对这个编译指示避之不及。这种态度有充分的理由：一旦解除这些条件，就能写出让类型检查器陷入无限循环的实例（不过只是可能而已：有递归深度上限保证终止，上限由标志 `-fcontext-stack` 设定）。第 7.6.3.2 节“Undecidable instances”描述了两个这样的（相当微妙的）情形。

不过，同样确实的是：要确保类型规范化可判定，Paterson 条件和覆盖条件是充分的，但绝非必要。有些类型函数明显是全的，也通不过这些条件。本文给出一个简单的例子，主张更宽容地对待 `UndecidableInstances`。这个扩展未必总是坏事，不该一见到它就皱眉。

例子确实很简单：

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

然而这里不可能有任何发散的归约序列！类型族 `I` 是恒等函数，类型族 `B` 是它的别名。没有递归。类型族是开放的，但这在这里无关紧要：这段代码中的类型族实际上是封闭的，因为不能再为 `I` 和 `B` 定义任何实例（否则就有重叠的风险，而类型族理所当然地不支持重叠）。

GHC 之所以抱怨，是因为它逐个实例地检查终止性。要看出上面这个类型程序的终止性，就得把实例 `I` 和 `B` 放在一起考虑。这时会看到 `I` 并不引用 `B`，所以没有循环。这样针对一组实例作全局的终止性检查，GHC 力所不及。可以说这是正确的决定：毕竟，GHCi 不是一个全功能的定理证明器。

因此，有些明显可判定的类型程序需要 `UndecidableInstances`。不该让这个扩展一概背上污名。

总之，`UndecidableInstances` 不是一个危险的标志。它永远不会让类型检查器接受一个“出错”的程序。用了这个标志，最坏也不过是类型检查器告诉我们：在给定的上下文栈深度上限之内，它判定不了这个程序是否良类型。这时可以让类型检查器再努力一点（加大深度上限），也可以仔细检查程序，找出问题所在。

`UndecidableInstances` 很像原始递归判据：所有原始递归函数肯定会终止；非原始递归函数一般不会。然而，有许多类非原始递归函数是全的，只是要用更复杂的判据才看得出来。
