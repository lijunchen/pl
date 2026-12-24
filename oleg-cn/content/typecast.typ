#import "../common.typ": *

= 类型改进约束、局部函数依赖与类型层面的 typecase <oleg-typecast>

#note[原文：#link("https://okmij.org/ftp/Haskell/typecast.html")[Type improvement constraint, local functional dependencies, and a type-level typecase]，作者最后更新于 2007 年 1 月 1 日。]

#note[原页面的目录还链接了本文集所收的《多变元函数与关键字参数》，以及 #link("https://okmij.org/ftp/Scheme/xml.html#typed-SXML")[Typed SXML]：局部函数依赖的一个详尽例子。]

如果类型 `tau1` 等于 `tau2`，或者适当实例化其中的某些类型变量之后可以相等，那么类型改进约束 `TypeCast tau1 tau2` 就成立。与类似的约束 `TypeEq tau1 tau2 HTrue` 不同，`TypeCast` 确实会实例化 `tau1` 和 `tau2` 中的类型变量。

类型类 `TypeCast` 是在 HList 中引入的，说明见完整版 HList 论文的第 9 节，特别是附录 D \
#link("https://okmij.org/ftp/Haskell/HList-ext.pdf")[`HList-ext.pdf`]

`TypeCast` 约束与“boxy 类型”有联系，与类型相等强制转换直接相关：\
Martin Sulzmann, Manuel Chakravarty, and Simon Peyton Jones, “System F with Type Equality Coercions” \
#link("http://research.microsoft.com/%7Esimonpj/papers/ext-f")

类型改进约束可以表达局部的函数依赖，即只属于单个实例、而不属于整个类的函数依赖。`TypeCast` 约束对类型层面的类型内省，即类型层面的 #emph[typecase]，特别有用。下面的帖子给出了许多例子。

== 怎样为#emph[非]函数写实例

有时，我们希望为“不是函数”的类型写一个实例。例如，Jerzy Karczmarczuk 想把向量实现为函数式对象，于是引入了

```haskell
         class Vspace a v | v -> a
         instance Vspace a a
         instance (Vspace a v) => Vspace a (c->v)
```

函数依赖是必需的：向量的类型唯一地决定了域中标量的类型。第一个实例本应处理标量，第二个实例处理真正的向量。可惜，GHC 不接受第二个实例，即使带上 -fallow-overlapping-instances 标志也不行：这个实例违反了函数依赖。事实上，第一个实例也会匹配类型 `c->v`：第一个实例可以特化为 `instance Vspace (c->v) (c->v)`，它与第二个实例合在一起，显然违背了函数依赖：`c->v` 并不唯一地决定类型类的第一个参数。

下面的帖子给出了一般的解法，说明怎样修改实例 `Vspace a a`，使它只在类型 `a` #emph[不是]函数类型时才适用。解决办法是一个类 `IsFunction v f`，其第二个参数由第一个参数唯一决定。确切地说，当且#emph[仅当]第一个参数是箭头类型，即对某些 `x`、`y` 形如 `x->y` 时，第二个参数被推断为类型 `HTrue`。在其他任何情况下，`IsFunction` 的第二个参数被推断为类型 `HFalse`。

虽然 `IsFunction` 的实现需要重叠的实例，但使用它并不需要。

=== 版本

当前版本为 1.2，2005 年 3 月 27 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/isFunction.lhs")[`isFunction.lhs`]（已收入本文集的《区分函数与非函数：函数依赖的一个难题》）（5K） \
带讲解和例子的文学式 Haskell 代码 \
代码最初以 Problem with fundeps. 为题发表在 Haskell-Cafe 邮件列表上，2005 年 1 月 3 日星期一 22:33:45 -0800

== 最深的函子：在任意嵌套的汇集上 `fmap`

下面的泛型代码在任意深地嵌套的“汇集”上执行 `fmap`，例如列表中是 `maybe`，`maybe` 中是映射表，映射表中是 IO，等等。凡是可以 `fmap` 的东西，即任何 Functor 以及 Functor 的任何组合，这段代码都适用。

```haskell
         test1 = f_map (+1) [[[1::Int,2,3]]]
         test4 = f_map not (print "here" >>
                            return (Just (Just [Just [True], Nothing])))
                 >>= print
```

这里 `test4` 执行时得到的结果是 `Just (Just [Just [False],Nothing])`。可见，即使条目（例如布尔值）深埋在 `IO (Maybe (Maybe [Maybe [Bool]]))` 这样的复杂结构中，我们也确实能处理到它。就此而言，最深的函子可以归入类似 SYB 的泛型编程一类。

=== 版本

当前版本为 1.1，2006 年 3 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/deepest-functor.lhs")[`deepest-functor.lhs`]（已收入本文集的《最深的函子：任意嵌套汇集上的 fmap》）（3K） \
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

可以说 `deep'join` 就是“折叠”了的 join。对于 List 单子，深层 join 就是列表的展平。

=== 版本

当前版本为 1.1，2006 年 4 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/deep-monadic-join.hs")[`deep-monadic-join.hs`]（3K） \
深层 join 函数的实现，以及几个测试

== 局部函数依赖

局部函数依赖是只对单个实例、而不是对整个类声明的函数依赖。本文借 Creighton Hogg 提出的问题来说明它的用处。他为向量和标量定义了如下的泛型乘法代码

```haskell
         data Vec a = Vec (Array Int a) Int
         class Product a b c | a b -> c where
             (<*>) :: a -> b -> c
         instance (Num a) => Product a (Vec a) (Vec a) where
             (<*>) num (Vec a s) = Vec (fmap (* num) a) s
         test = 10 <*> (vector 10 [0..9])
```

问题在于测试表达式通不过类型检查。对于测试表达式的右边，推断出的类型是

```haskell
         (Num a, Num b, Product a (Vec b) c) => c
```

可惜，约束 `Product` 无法消解，因为没有实例 `Product a (Vec b) c`。现有的实例没有这么一般，只适用于 `a` 和 `b` 相同的情形。我们可以给 `test` 加上各种类型标注，使它通过类型检查。

或者，我们不必标注每个涉及 `<*>` 的表达式，而是像下面这样“标注”实例。这样，原来没有标注的 `test` 定义就能通过类型检查了。

```haskell
         instance (Num a,Num b,TypeCast a b)=> Product a (Vec b) (Vec b) where
             (<*>) num (Vec a s) = Vec (fmap (* (typeCast num)) a) s
```

总之，给定实例 `C a a` 和约束 `C a b`，结果是失败，因为 `C a a` 不匹配 `C a b`。没有函数依赖时，实例选择可以实例化实例头中的类型变量，但不能实例化约束中的类型变量。改写后的实例 `TypeCast a b => C a b` 描述的其实是同一组类型。不过现在 `C a b` 先与这个实例匹配，#emph[然后] TypeCast 约束才迫使 `a` 和 `b` 相同。这种#emph[局部的]、属于单个实例的函数依赖显著增强了实例选择的能力：从单纯的匹配，提高到带有某种类型改进（向完全的合一靠近）。结果是，用户需要写的类型标注更少了。

=== 版本

当前版本为 1.3，2006 年 10 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/local-func-dependency.lhs")[`local-func-dependency.lhs`]（已收入本文集的《局部函数依赖》）（5K） \
带讲解和一个例子的文学式 Haskell 代码 \
代码最初以 Local Fundeps [was: Fundeps: I feel dumb] 为题发表在 Haskell-Cafe 邮件列表上，2006 年 4 月 13 日星期四 19:56:17 -0700

#link("https://okmij.org/ftp/Haskell/local-dep-problem.txt")[`local-dep-problem.txt`]（已收入本文集的《函数依赖与最一般类型：一例令人困惑的报错》）（3K） \
更详细地解释原问题和重载解析算法：先确定表达式的最一般类型，之后才选择匹配的（而不是合一的！）实例。\
这条消息最初以 Re: Fundeps: I feel dumb 为题发表在 Haskell-Cafe 邮件列表上，2006 年 4 月 13 日星期四 03:27:03 -0000

另一个例子：HList 的单子 `sequence` 的实现，即把 `HList (m a_i)` 转换为 `m (HList a_i)`。在单子值 `m a_i` 的参数表中，各个类型 `a_i` 可以不同，但单子 `m` 对所有元素都必须相同。局部函数依赖保证了这一约束，也就不必再给结果加类型标注。结果类型是从参数类型#emph[计算]出来的。\
#link("http://code.haskell.org/HList/")[\< HSequence.hs \>]

再一个例子：把类似 Forth 的语言嵌入 Haskell。这时我们希望数值字面量充当栈变换器；因此我们需要类型为 `a->(Integer,a)` 的函数成为 Num 类的成员。\
#link("http://thread.gmane.org/gmane.comp.lang.haskell.cafe/16129/focus=16129")

== 消解重载的歧义

Nicolas Frisby 提出了一个问题：怎样控制实例选择的顺序，或者说类型改进规则的应用顺序。这个问题与单子变换器有些关系。他举的例子是下面这个类型类，它有三个实例：

```haskell
         class C f g where nest :: f a -> g a
         instance C IdL IdR
         instance C f g => C (TransL f) g
         instance C f g => C f (TransR g)
```

第一个实例是基本情形。第二个实例说明，只要有了 `nest :: f a -> g a`，怎样得到 `nest :: TransL f a -> g a`。第三个实例类似。现在的问题是，把 `nest` 应用于类型为 `TransL IdL a` 的值，并要求结果的类型是 `TransR IdR a`。可以先用第三个实例，再用第二个；也可以反过来。这种歧义在这里虽然无害，代码却因此通不过类型检查。本文说明怎样用 `TypeCast` 精确地规定实例选择的顺序，消除一切歧义。

=== 版本

当前版本为 1.1，2006 年 7 月 11 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/instance-ambiguity-resolution.lhs")[`instance-ambiguity-resolution.lhs`]（已收入本文集的《消除实例声明中无害的歧义》）（4K） \
带讲解和例子的文学式 Haskell 代码 \
代码最初以 Re: technique to allow innocuous ambiguity in instance declarations? 为题发表在 Haskell-Cafe 邮件列表上，2006 年 7 月 11 日星期二 22:35:31 -0700

== 解决 `show . read` 问题

Niklas Broberg 提出一个问题：怎样用不同类型的数据，构造 XML 文档的不同实现。我们希望写出 `p (p "foo")`，并指定所要的 XML 文档类型，例如

```haskell
         (p (p "foo")) :: XMLTree
         (p (p "foo")) :: IO ()  -- 用于写出 XML 文档
```

函数 `p` 显然必须以类型 `p :: a -> xml` 重载。然而，`p (p "foo")` 表现出 `show . read` 问题。内层 `p` 调用的结果类型应当是什么？函数依赖有助于消除歧义；可惜，这里没有任何依赖可以声明。`String` 应当能用于不同类型的 XML 文档，所以不能说 `p` 的参数决定结果。而且，同一类型的 XML 文档也可以由不同类型的子节点创建。

本文给出一个解法，既不涉及代理，也不需要类型标注。我们用“语法提示”告诉类型检查器想要哪个中间类型，并声明局部函数依赖。

=== 版本

当前版本为 1.1，2006 年 8 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/solve-read-show.lhs")[`solve-read-show.lhs`]（已收入本文集的《局部函数依赖：解决 show . read 问题和 XML 生成问题》）（3K） \
文学式 Haskell 代码 \
它最初以 Local functional dependencies: solving show . read and XML generation problems 为题发表在 Haskell-Cafe 邮件列表上，2006 年 8 月 14 日星期一 16:00:35 -0000

Niklas Broberg 的后续消息：\
#link("http://www.haskell.org/pipermail/haskell-cafe/2006-August/017392.html") \
他确认了问题的陈述，并在上文讲解的基础上描述了他的解决方案。
