#import "../common.typ": *

= 类型改进约束、局部函数依赖与类型层面的 typecase <oleg-typecast>

#note[原文：#link("https://okmij.org/ftp/Haskell/typecast.html")[Type improvement constraint, local functional dependencies, and a type-level typecase]，作者最后更新于 2007 年 1 月 1 日。]

#note[原页面的目录还链接了本文集所收的《多变元函数与关键字参数》，以及 #link("https://okmij.org/ftp/Scheme/xml.html#typed-SXML")[Typed SXML]：局部函数依赖的一个详尽例子。]

如果类型 `tau1` 等于 `tau2`——或者在适当实例化这些类型中的某些类型变量之后可以相等——那么类型改进约束 `TypeCast tau1 tau2` 成立。与类似的约束 `TypeEq tau1 tau2 HTrue` 不同，`TypeCast` 确实会实例化 `tau1` 和 `tau2` 中的类型变量。

类型类 `TypeCast` 是在 HList 中引入的，在完整版 HList 论文的第 9 节、特别是附录 D 中有描述 \
#link("https://okmij.org/ftp/Haskell/HList-ext.pdf")[`HList-ext.pdf`]

`TypeCast` 约束与“boxy 类型”有联系，与类型相等强制转换直接相关：\
Martin Sulzmann, Manuel Chakravarty, and Simon Peyton Jones, “System F with Type Equality Coercions” \
#link("http://research.microsoft.com/%7Esimonpj/papers/ext-f")

类型改进约束可以表达局部的、按实例而非整个类的函数依赖。`TypeCast` 约束对于类型层面的类型内省——类型层面的 #emph[typecase]——特别有用。下面的消息给出了许多例子。

== 如何为#emph[非]函数写实例

有时人们希望为非函数写一个类实例。例如，Jerzy Karczmarczuk 想把向量实现为函数式对象，于是他引入了

```haskell
         class Vspace a v | v -> a
         instance Vspace a a
         instance (Vspace a v) => Vspace a (c->v)
```

函数依赖是必需的：向量的类型唯一地决定了域中标量的类型。第一个实例本应处理标量，第二个实例处理真正的向量。可惜，GHC 不接受第二个实例，即使带上 -fallow-overlapping-instances 标志也不行：这个实例违反了函数依赖。确实，第一个实例也会匹配类型 `c->v`：第一个实例可以特化为 `instance Vspace (c->v) (c->v)`，它与第二个实例合在一起，显然违背了函数依赖：`c->v` 并不唯一地决定类型类的第一个参数。

下面的消息说明了如何以一般的方式解决这个问题：即如何修改实例 `Vspace a a`，使它只在类型 `a` #emph[不是]函数类型时才适用。解决办法是一个类 `IsFunction v f`，其第二个参数由第一个参数唯一决定。确切地说，当且#emph[仅当]第一个参数是箭头类型，即对某个 `x` 和 `y` 有 `x->y` 时，第二个参数被推断为类型 `HTrue`。在其他任何情况下，`IsFunction` 的第二个参数被推断为类型 `HFalse`。

虽然 `IsFunction` 的实现需要重叠的实例，但使用它并不需要。

=== 版本

当前版本为 1.2，2005 年 3 月 27 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/isFunction.lhs")[`isFunction.lhs`]（5K） \
带讲解和例子的文学式 Haskell 代码 \
代码最初以 Problem with fundeps. 为题发表在 Haskell-Cafe 邮件列表上，2005 年 1 月 3 日星期一 22:33:45 -0800

== 最深的函子：在任意嵌套的汇集上 `fmap`

下面的泛型代码在任意深地嵌套的“汇集”上执行 `fmap`：IO 的映射表的 `maybe` 的表，等等。这段代码对任何可以 `fmap` 的东西都适用：任何 Functor 以及 Functor 的任何组合。

```haskell
         test1 = f_map (+1) [[[1::Int,2,3]]]
         test4 = f_map not (print "here" >>
                            return (Just (Just [Just [True], Nothing])))
                 >>= print
```

这里 `test4` 执行时得到的结果是 `Just (Just [Just [False],Nothing])`。我们确实能影响深埋在 `IO (Maybe (Maybe [Maybe [Bool]]))` 这样的复杂结构中的条目（例如布尔值）。这一特性使最深的函子属于类似 SYB 的泛型编程一类。

=== 版本

当前版本为 1.1，2006 年 3 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/deepest-functor.lhs")[`deepest-functor.lhs`]（3K） \
带讲解和例子的文学式 Haskell 代码 \
代码最初以 Deepest functor [was: fmap for lists of lists of lists of ...] 为题发表在 Haskell-Cafe 邮件列表上，2006 年 3 月 14 日星期二 22:27:53 -0800

== 深层的单子 join

`Control.Monad` 中定义的常规 `join` 函数的签名是

```haskell
         join :: Monad m => m (m a) -> m a
```

Paolo Martini（在 2006 年 4 月 26 日的消息中）提出了深层 join 函数的问题：

```haskell
         deep'join :: Monad m => m (m (m (... a ...))) -> m a
```

最后一个 `m` 一般无法去掉，因为某些单子，例如 `IO`，不提供任何类型为 `m a -> a` 的函数。

可以说 `deep'join` 是一个“折叠起来的”join。对于 List 单子，深层 join 就是表的展平。

=== 版本

当前版本为 1.1，2006 年 4 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/deep-monadic-join.hs")[`deep-monadic-join.hs`]（3K） \
深层 join 函数的实现，以及几个测试

== 局部函数依赖

局部函数依赖是按实例而不是为整个类声明的函数依赖。本文用 Creighton Hogg 提出的一个示例问题说明这一特性的用处。他为向量和标量定义了如下的泛型乘法代码

```haskell
         data Vec a = Vec (Array Int a) Int
         class Product a b c | a b -> c where
             (<*>) :: a -> b -> c
         instance (Num a) => Product a (Vec a) (Vec a) where
             (<*>) num (Vec a s) = Vec (fmap (* num) a) s
         test = 10 <*> (vector 10 [0..9])
```

问题在于测试表达式通不过类型检查。为测试表达式右边推断出的类型是

```haskell
         (Num a, Num b, Product a (Vec b) c) => c
```

可惜，约束 `Product` 无法消解，因为没有实例 `Product a (Vec b) c`。现有的实例不那么一般，只针对 `a` 和 `b` 相同的情形。我们可以给 `test` 加上各种类型标注，使它通过类型检查。

或者，我们不必标注每个涉及 `<*>` 的表达式，而是像下面这样“标注”实例。这样，原来没有标注的 `test` 定义就能通过类型检查了。

```haskell
         instance (Num a,Num b,TypeCast a b)=> Product a (Vec b) (Vec b) where
             (<*>) num (Vec a s) = Vec (fmap (* (typeCast num)) a) s
```

因此，给定实例 `C a a` 和约束 `C a b`，我们会看到失败：`C a a` 不匹配 `C a b`。没有函数依赖时，实例选择可以实例化实例头中的类型变量，但不能实例化约束中的类型变量。改写后的实例 `TypeCast a b => C a b` 实际上描述了同一组类型。然而现在 `C a b` 匹配这个实例——#emph[然后] TypeCast 约束迫使 `a` 和 `b` 相同。这些#emph[局部的]、按实例的函数依赖显著增强了实例选择的能力：从单纯的匹配提升到某种类型改进（朝着完全的合一）。最终结果是用户需要写的类型标注更少了。

=== 版本

当前版本为 1.3，2006 年 10 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/local-func-dependency.lhs")[`local-func-dependency.lhs`]（5K） \
带讲解和一个例子的文学式 Haskell 代码 \
代码最初以 Local Fundeps [was: Fundeps: I feel dumb] 为题发表在 Haskell-Cafe 邮件列表上，2006 年 4 月 13 日星期四 19:56:17 -0700

#link("https://okmij.org/ftp/Haskell/local-dep-problem.txt")[`local-dep-problem.txt`]（3K） \
对原问题和重载消解算法的更详细的解释：先确定表达式的最一般类型，之后才选择匹配的（而不是合一的！）实例。\
这条消息最初以 Re: Fundeps: I feel dumb 为题发表在 Haskell-Cafe 邮件列表上，2006 年 4 月 13 日星期四 03:27:03 -0000

另一个例子：HList 的单子 `sequence` 的实现，即把 `HList (m a_i)` 转换为 `m (HList a_i)`。在单子值 `m a_i` 的参数表中，各个类型 `a_i` 可以不同，但单子 `m` 对所有元素都必须相同。局部函数依赖强制了这个约束，并免去了给结果加类型标注的需要。结果类型是从参数类型#emph[计算]出来的。\
#link("http://code.haskell.org/HList/")[\< HSequence.hs \>]

再一个例子：把类似 Forth 的语言嵌入 Haskell。这时我们希望数值字面量充当栈变换器；因此我们需要类型为 `a->(Integer,a)` 的函数成为 Num 类的成员。\
#link("http://thread.gmane.org/gmane.comp.lang.haskell.cafe/16129/focus=16129")

== 消解重载的歧义

Nicolas Frisby 提出了一个关于控制实例选择顺序，或者说类型改进规则的应用顺序的问题。这个问题与单子变换器有些关系。他描述了如下一个带三个实例的类型类的例子：

```haskell
         class C f g where nest :: f a -> g a
         instance C IdL IdR
         instance C f g => C (TransL f) g
         instance C f g => C f (TransR g)
```

第一个实例是基本情形。第二个实例告诉我们如何仅从 `nest :: f a -> g a` 得到 `nest :: TransL f a -> g a`。第三个实例类似。现在的问题是把 `nest` 应用于类型为 `TransL IdL a` 的值，并期望结果是 `TransR IdR a`。我们可以先用第三个实例，再用第二个。或者反过来。由于这个歧义——尽管在这里无害——代码通不过类型检查。本文说明 `TypeCast` 如何帮助我们精确地规定实例选择的顺序，从而消除任何歧义。

=== 版本

当前版本为 1.1，2006 年 7 月 11 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/instance-ambiguity-resolution.lhs")[`instance-ambiguity-resolution.lhs`]（4K） \
带讲解和例子的文学式 Haskell 代码 \
代码最初以 Re: technique to allow innocuous ambiguity in instance declarations? 为题发表在 Haskell-Cafe 邮件列表上，2006 年 7 月 11 日星期二 22:35:31 -0700

== 解决 `show . read` 问题

Niklas Broberg 描述了从不同类型的数据构造 XML 文档的不同实现的问题。我们希望写 `p (p "foo")`，并指定所要的 XML 文档类型，例如

```haskell
         (p (p "foo")) :: XMLTree
         (p (p "foo")) :: IO ()  -- 用于写出 XML 文档
```

函数 `p` 显然必须以类型 `p :: a -> xml` 重载。然而，`p (p "foo")` 表现出 `show . read` 问题。内层 `p` 调用的结果类型应当是什么？函数依赖有助于消解歧义；可惜，这里我们无法断言任何依赖。我们应当能够把 `String` 用于不同类型的 XML 文档，所以不能说 `p` 的参数决定结果。而且，同一类型的 XML 文档也可以由不同类型的子节点创建。

本文给出了一个不涉及代理或类型标注的解决方案。我们用一个“语法提示”告诉类型检查器我们想要哪个中间类型，并断言局部函数依赖。

=== 版本

当前版本为 1.1，2006 年 8 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/solve-read-show.lhs")[`solve-read-show.lhs`]（3K） \
文学式 Haskell 代码 \
它最初以 Local functional dependencies: solving show . read and XML generation problems 为题发表在 Haskell-Cafe 邮件列表上，2006 年 8 月 14 日星期一 16:00:35 -0000

Niklas Broberg 的后续消息：\
#link("http://www.haskell.org/pipermail/haskell-cafe/2006-August/017392.html") \
他确认了问题的陈述，并在上文讲解的基础上描述了他的解决方案。
