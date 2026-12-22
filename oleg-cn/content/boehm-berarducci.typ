#import "../common.typ": *

= 超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构 <oleg-boehm-berarducci>

#note[原文：#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding: Boehm-Berarducci isomorphism of algebraic data types and polymorphic lambda-terms]，作者最后更新于 2020 年 7 月 4 日。]

#note[相关文章：本文集所收的《代数》《Lambda 演算与 lambda 演算器》《LogicT 与公平回溯：带非确定性的单子变换器》。]

== 引言

1985 年，Corrado Böhm 和 Alessandro Berarducci 发表了在多态 lambda 演算（System F）中对严格正的代数数据类型的编码。他们展示了如何把数据类型上的操作——构造，尤其是模式匹配——#emph[系统地]、自动地翻译到只有应用和抽象的语言中。他们证明了这一编码是一一的、满的：它编码了所有严格正的代数数据类型，而且没有多余的垃圾。例如，类型为 `forall a. ((a->a)->a->a)` 的所有闭正规项的集合，恰好就是编码后的自然数的集合。多态类型成了“一套描述数据结构的记号系统”。不仅如此，编码与数据类型上的操作可交换：它是一个同构。用现代的话说，他们展示了如何以一组 System F 项为载体集，构造严格正函子的初始代数。

Böhm–Berarducci 编码常常与 Church 编码相混淆。首先，Church 编码是在#emph[无类型的] lambda 演算中表示数据类型，它并不严密。没有类型，就无法把编码某个数据类型的 lambda 项，同不表示该数据类型任何值的项区分开来。两种方法的主要区别很微妙。一言以蔽之，Church 编码只描述引入，而 Böhm 和 Berarducci 还定义了对编码数据类型的消去，即模式匹配。例如，表 `[1,2]` 在两种编码中都表示为项 `\f x -> f 1 (f 2 x)`。写出函数 `head` 很容易，把它应用于上面的 lambda 项就返回 `1`。定义 `tail` 就难得多了：把它应用于上面的项，应当返回 `\f x -> f 2 x`，即 `[2]` 的编码。读者不妨停下来试着写写这个函数。答案是 Church 数前驱的推广，看起来是特设的：不清楚该如何把它推广到其他数据结构的编码上，又如何使之自动化。Böhm 和 Berarducci 第一个展示了“诀窍”，即在任何代数数据类型的编码上编写模式匹配函数的#emph[系统]方法。

Böhm 和 Berarducci 的论文有许多深刻的洞见。可惜它的表述过于一般，使论文极难读懂。它有一种禅意：除非你已经知道它的结论，否则就读不懂它。我之所以理解了其中模式匹配的表示，是因为我独立地重新发现了这个“诀窍”，并专门在论文里找它。本文试图在一个简单的例子上解释并演示这篇论文的主要思想。

回顾一下，Böhm–Berarducci 编码把代数数据类型及其上的操作翻译到 System F 中，而 System F 只有抽象、应用和基本类型常量。这一编码只适用于现在所谓“严格正的”数据类型：构造子的定义域中没有函数（见他们论文中的注 1.1 (d)）。例如，这一编码不适用于高阶抽象语法。编码把递归的（确切地说是归纳的）数据类型表示为 System F 项，其类型不是递归的，但是高秩的。非正式地说，编码把类型层的原始递归换成了项层的原始递归加上秩至多为 2 的高秩类型。这一编码可以在 OCaml 或 Haskell 中实现，两者都支持高秩类型。我们将会看到，由于反复的重新编码，这一编码有一个固有的严重性能问题。

=== 版本

当前版本为 2012 年 4 月。

=== 参考文献

Corrado Boehm and Alessandro Berarducci: Automatic Synthesis of Typed Lambda-Programs on Term Algebras \
Theoretical Computer Science, 1985, v39, pp. 135--154.

Philip Wadler: Recursive types in polymorphic lambda calculus \
1999 年 5 月 14 日（星期五）15:24:32 -0400 发在 Types 邮件列表上的消息，询问这一编码的来源 \
#link("http://www.seas.upenn.edu/~sweirich/types/archive/1999-2003/msg00138.html")

== 基准：操作代数数据类型

我们先在一个简单的例子上回顾通常怎样使用代数数据类型：声明它，定义构造子，定义其值的消费者和变换器。这个例子作为基准。接下来两节我们用 Böhm–Berarducci 编码把它改写到没有数据类型的语言 System F 中。这个例子借自 tagless-final 讲义，它把一个由整数加法和取负构成的平凡“领域特定语言”的表达式表示为下面的代数数据类型（用 Haskell 写；代码也有 OCaml 版本）：

```haskell
        data Exp = Lit Int
                 | Neg Exp
                 | Add Exp Exp
```

下面是一个示例 `Exp` 值

```haskell
        ti1 = Add (Lit 8) (Neg (Add (Lit 1) (Lit 2)))
```

一个示例消费者把 `Exp` 值显示为字符串。它是结构递归的，依靠模式匹配来拆解其 `Exp` 参数。`ti1_view` 之后的注释给出了显示示例项的结果。

```haskell
        view:: Exp -> String
        view (Lit n) = show n
        view (Neg e) = "(-" ++ view e ++ ")"
        view (Add e1 e2) = "(" ++ view e1 ++ " + " ++ view e2 ++ ")"

        ti1_view = view ti1
        -- "(8 + (-(1 + 2)))"
```

一般地，`Exp` 值上的结构递归表达为：

```haskell
        fold_Exp :: (Int -> a) -> (a -> a) -> (a -> a -> a) -> Exp -> a
        fold_Exp onlit onneg onadd (Lit n) = onlit n
        fold_Exp onlit onneg onadd (Neg e) = onneg (fold_Exp onlit onneg onadd e)
        fold_Exp onlit onneg onadd (Add e1 e2) =
          onadd (fold_Exp onlit onneg onadd e1) (fold_Exp onlit onneg onadd e2)
```

为了让 `fold_Exp` 用起来更方便，有理由把它的参数（说明如何处理数据类型的 `Lit`、`Neg` 和 `Add` 节点）归拢到一个记录中：

```haskell
        data ExpOps a = ExpOps{ olit :: Int -> a,
                                oneg :: a -> a,
                                oadd :: a -> a -> a }

        fold_Exp' :: ExpOps a -> Exp -> a
        fold_Exp' ops = fold_Exp (olit ops) (oneg ops) (oadd ops)
```

前面的 `view` 是 fold 的一个特例：`fold_Exp' view_ops`，其中

```haskell
        view_ops :: ExpOps String
        view_ops = ExpOps {
          olit = show,
          oneg = \e     -> "(-" ++ e ++ ")",
          oadd = \e1 e2 -> "(" ++ e1 ++ " + " ++ e2 ++ ")"}
```

请记住这个 `view_ops` 结构：它会一次又一次地出现。

一个示例项变换器把取负往下推，把项转换为“取负正规形”，其中只有字面量被取负，而且只取负一次。这段代码仍然使用模式匹配，但它不是结构递归的（见倒数第二个子句）。

```haskell
        push_neg :: Exp -> Exp
        push_neg e@Lit{} = e
        push_neg e@(Neg (Lit _)) = e
        push_neg (Neg (Neg e)) = push_neg e
          -- 嵌套的模式匹配！递归不是作用在 e1 上，而是作用在 Neg e1 上！
          -- 这是非结构递归的种种迹象
        push_neg (Neg (Add e1 e2)) = Add (push_neg (Neg e1)) (push_neg (Neg e2))
        push_neg (Add e1 e2) = Add (push_neg e1) (push_neg e2)
```

这个函数无法表达为 fold——至少无法以显而易见的方式表达。Böhm 和 Berarducci 的深刻洞见在于：像 `push_neg` 这样的变换器，同样可以表示为 fold。

下面是几个示例变换及其结果（在注释中给出）。#footnote[译注　原文本节和最后一节的两段代码末尾各有一处多余的 `|]]`，是网页生成时的残留，这里删去了。]

```haskell
        ti1_norm = push_neg ti1
        ti1_norm_view = view ti1_norm
        -- "(8 + ((-1) + (-2)))"

        -- 多加一次取负
        ti1n_norm_view = view (push_neg (Neg ti1))
        -- "((-8) + (1 + 2))"
```

=== 版本

当前版本为 2012 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/BB_ADT.hs")[`BB_ADT.hs`]（3K） \
这个例子的完整 Haskell 代码

== 作为 fold 的代数数据类型

我们用 Böhm–Berarducci 编码把数据类型表示为 lambda 项，改写这个代数数据类型的基准例子。编码后的项及其上的操作仍用 Haskell 写——但只用 Haskell 中一个全的、没有数据类型的片段，它直接对应于 System F。（同样的代码也有 OCaml 版本。）

数据类型 `Exp` 的编码分两步定义。首先，我们把 `Exp` 看作一个代数：一个值的集合，连同其上的运算。下面这个#emph[非递归的] Haskell 记录表示该代数的签名——运算的名字及其元数（类型）：

```haskell
        data ExpOps a = ExpOps{ olit :: Int -> a,
                                oneg :: a -> a,
                                oadd :: a -> a -> a }
```

也就是说，`oadd` 是一个二元运算（作用于载体集的元素，即类型 `a` 的居留项），`oneg` 是一元的，而 `olit` 是一族（以整数为索引的）常量。上一节我们已经见过这个记录，当时它只是为了方便而把 `fold_Exp` 的参数归拢起来。

`Exp` 的 Böhm–Berarducci 编码实质上就是：

```haskell
        type ExpBB1 = forall a. (ExpOps a -> a)
```

我们虽然摆脱了类型层的递归，代之以秩 2 类型，却仍然依赖记录。结果应当只包含（项和类型的）应用与抽象。为此，我们把记录参数柯里化：

```haskell
        newtype ExpBB
         = ExpBB{unExpBB :: forall a. ((Int -> a) -> (a -> a) -> (a -> a -> a) -> a)}
```

于是 `ExpBB` 就是编码后的 `Exp` 值的类型。`ExpBB` 构造子并不真是数据构造子：它是一个 `newtype` 包装，应当看作 Haskell 中“大 Lambda”（类型抽象）的记法。反过来，`unExpBB` 标出类型应用的位置：见下面的例子。

像前面 `data Exp` 这样的数据类型声明定义了一个新类型、数据构造子（引入）、解构子（消去）以及归纳原理（fold）。对编码后的 `Exp` 而言，刚刚引入的 `ExpBB` 就是编码后的 `Exp` 值的类型。下面是构造子，只需看着类型 `ExpBB` 就能系统地定义出来：

```haskell
        lit :: Int -> ExpBB
        lit x = ExpBB $ \onlit onneg onadd -> onlit x

        neg :: ExpBB -> ExpBB
        neg e = ExpBB $ \onlit onneg onadd -> onneg (unExpBB e onlit onneg onadd)

        add :: ExpBB -> ExpBB -> ExpBB
        add e1 e2 = ExpBB $ \onlit onneg onadd ->
         onadd (unExpBB e1 onlit onneg onadd) (unExpBB e2 onlit onneg onadd)
```

以 `neg` 为例，在常规的 System F 记法中它写作

```
        lam e:ExpBB. Lam A. lam (onlit:Int->A) (onneg:A->A) (onadd:A->A->A). onneg (e [A] onlit onneg onadd)
```

其中 `[A]` 表示对 `A` 的类型应用。在 Haskell 中，我们用 `ExpBB` 表示类型抽象，用 `unExpBB` 表示类型应用。

回头看看上一节 `fold_Exp` 的定义，Böhm–Berarducci 编码的工作原理就清楚了：数据类型的值 `exp :: Exp` 被编码为一个与 `\onlit onneg onadd -> fold_Exp onlit onneg onadd exp :: ExpBB` 等价的 lambda 项。

顺带一提，我们可以把构造子 `lit`、`neg` 和 `add` 归拢到一个 `ExpOps` 记录中：

```haskell
        bb_ops :: ExpOps ExpBB
        bb_ops = ExpOps {olit = lit, oneg = neg, oadd = add}
```

也就是说，`ExpBB` 值的集合连同其上的 `bb_ops` 运算，构成一个 `Exp` 代数。这一事实的全部意义我们以后会看到。

示例项

```haskell
        tbb1 = add (lit 8) (neg (add (lit 1) (lit 2)))
```

除了构造子的大小写不同，看起来与示例 `Exp` 项 `ti1` 一样。它的正规形用常规的 System F 记法写出来是

```
        Lam A. lam (onlit:Int->A) (onneg:A->A) (onadd:A->A->A). onadd (onlit 8) (onneg (onadd (onlit 1) (onlit 2)))
```

确实，这个项只用抽象和应用来表示。

编码后的 `Exp` 值的一个类似 `view` 的消费者是：

```haskell
        viewBB:: ExpBB -> String
        viewBB e = unExpBB e onlit onneg onadd
         where
         onlit n = show n
         onneg e = "(-" ++ e ++ ")"
         onadd e1 e2 = "(" ++ e1 ++ " + " ++ e2 ++ ")"

        tbb1v = viewBB tbb1
        -- "(8 + (-(1 + 2)))"
```

函数 `view :: Exp -> String` 是结构递归的：它是 `fold_Exp` 的一个实例。由于 `Exp` 的 Böhm–Berarducci 编码就是 fold，`viewBB` 只需把它实例化即可。与 `Exp` 上的 `view` 不同，`viewBB` 不是递归的：迭代由输入的 `ExpBB` 值本身驱动。Böhm 和 Berarducci 把 `view` 这样的函数称为迭代的（见他们论文的 2.1 节）。对代数数据类型上的迭代函数 `f`，他们给出了一个#emph[机械的过程]，把 `f` 的定义改写为编码后数据类型上相应函数的定义：见第 5 节的“程序综合”。`viewBB` 的代码就是由 `view` 的代码机械地改写而来的。

上面的 `viewBB` 代码是下式的展开形式：

```haskell
        viewBB e = unExpBB e (olit view_ops) (oneg view_ops) (oadd view_ops)
```

不妨停下来想一想 `viewBB tbb1` 到底做了什么。回想一下，`tbb1` 是 `Exp` 项 `ti1` 编码的结果，实质上就是 `\onlit onneg onadd -> fold_Exp onlit onneg onadd ti1`。于是 `viewBB` 把 `view_ops` 的运算作为 `onlit`、`onneg`、`onadd` 参数提供给 `tbb1`，用 `view_ops` 对 `ti1` 做 fold。确实，`viewBB tbb1` 所做的，与 `view ti1` 对原来的 `Exp` 项所做的完全一样。如果不用 `view_ops`，而用 `bb_ops` 呢？也就是说，`unExpBB tbb1 (olit bb_ops) (oneg bb_ops) (oadd bb_ops)` 的结果是什么？稍加思索便知，结果就是 `tbb1` 本身。事实上，对任何项 `e :: ExpBB`，都有

```haskell
        unExpBB e (olit bb_ops) (oneg bb_ops) (oadd bb_ops) ~= e
```

其中 `~=` 表示外延等价。这是 Böhm–Berarducci 论文第 7 节中著名的等式 (\*) 的一个实例。它看起来平凡至极。但我们再多想一想。像示例 `ti1` 这样的 `Exp` 项，是用 `Lit`、`Neg` 和 `Add` 归纳地构造出来的。它的 Böhm–Berarducci 编码 `tbb1` 是对 `ti1` 的 fold，用的是所提供的 fold 参数（代数运算）。可以说，`tbb1` 用用户提供的构造子描述了示例项的归纳构造。然而 `tbb1` 本身又是以 `lit`、`neg` 和 `add` 为构造子归纳地构造出来的。归纳构造本身是归纳地构造出来的。

不过，上面的解释很可能让人不知所云。那就不如去看更多的应用和例子。总有一天会豁然开朗。

=== 版本

当前版本为 2020 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/BB_LAM.hs")[`BB_LAM.hs`]（11K） \
这个例子的完整 Haskell 代码

#link("https://okmij.org/ftp/tagless-final/course/BoehmBerarducci.ml")[`BoehmBerarducci.ml`]（4K） \
一个类似例子的 OCaml 代码

== 拆解 fold

`Exp` 上那些不是 fold、即不是结构递归的操作，该怎么处理？怎样用某种“模式匹配”来拆解 `ExpBB` 值？原来 Böhm 和 Berarducci 也回答了这个问题。可惜，只有独立地重新发现之后，才能看懂那个答案。但愿下面对 `ExpBB` 上模式匹配的解释更容易理解。

为了建立直觉，我们退回到 `Exp` 代数的签名 `ExpOps`，换一种方式来刻画它，写成一个严格正函子（由常量、和与积构造出来的函子）的形式：

```haskell
        data ExpF a = FLit Int
                    | FNeg a
                    | FAdd a a
```

显然，`ExpF` 与 `ExpOps` 一样很好地刻画了 `Exp` 构造子的名字和类型（元数）。接着引入两个名字颇具特色的函数：

```haskell
        roll :: ExpF ExpBB -> ExpBB
        roll (FLit n) = lit n
        roll (FNeg e) = neg e
        roll (FAdd e1 e2) = add e1 e2

        unroll :: ExpBB -> ExpF ExpBB
        unroll e = unExpBB e onlit onneg onadd
         where
          onlit :: Int -> ExpF ExpBB
          onlit n = FLit n
          onneg :: ExpF ExpBB -> ExpF ExpBB
          onneg e = FNeg (roll e)
          onadd :: ExpF ExpBB -> ExpF ExpBB -> ExpF ExpBB
          onadd e1 e2 = FAdd (roll e1) (roll e2)
```

`roll` 和 `unroll` 这两个名字意在让人联想到同构递归类型与其一步展开之间的同构的见证。这两个函数在 Böhm–Berarducci 的论文中出现过，只是藏得比较深。请注意，`roll` 和 `unroll` 正如同构的见证应有的那样，互为逆。例如，`roll . unroll` #emph[外延地]等价于恒等函数。也就是说，对于任何由构造子 `lit`、`neg` 和 `add` 构建的具体值 `x :: ExpBB`，`roll (unroll x)` 就是 `x`——这可以对 `x` 的构造作归纳来证明。在论文中，`roll . unroll` 与恒等函数的外延等价，实质上就陈述在第 7 节的等式 (\*) 中。显然，`roll . unroll` 并不#emph[内涵地]是恒等函数，因为任何 beta 归约和 eta 归约的序列都不能把 `\x -> roll (unroll x)` 变得与 `\x -> x` 相同。然而这两个项不能被任何上下文区分开来：它们是上下文观察等价的。（Böhm 和 Berarducci 为这种等价引入了符号 `~=`，并指出刻画它是一个悬而未决的问题。）

函数 `unroll` 实质上暴露了 `ExpBB` 值的“顶层”构造子，它告诉我们如何系统地定义 `ExpBB` 的解构子。

```haskell
        newtype ExpD =
         ExpD{unED :: forall w. (Int -> w) -> (ExpBB -> w) -> (ExpBB -> ExpBB -> w) -> w}
```

可以把 `ExpD` 称为 `Exp` 的配套拆解编码，它与 `unroll` 的关系，正如 `ExpBB` 与 `fold_Exp` 的关系。与 `ExpBB` 一样，`ExpD` 的值可以归纳地构造，构造子如下：

```haskell
        dlit :: Int -> ExpD
        dlit x = ExpD $ \onlit onneg onadd -> onlit x

        dneg :: ExpD -> ExpD
        dneg e = ExpD $ \onlit onneg onadd -> onneg (unED e lit neg add)

        dadd :: ExpD -> ExpD -> ExpD
        dadd e1 e2 = ExpD $ \onlit onneg onadd ->
         onadd (unED e1 lit neg add) (unED e2 lit neg add)
```

这些构造子的代码看起来与 `ExpBB` 的构造子 `lit`、`neg` 和 `add` 的代码相似得容易让人上当——但请仔细看！

既然 `ExpD` 的值可以归纳地构造，`ExpBB` 就能构造它们：`ExpBB` 体现了我们这个数据类型的结构递归，即归纳原理。因此：

```haskell
        decon :: ExpBB -> ExpD
        decon e = unExpBB e dlit dneg dadd
```

这个从 `ExpBB` 到 `ExpD` 的转换就是解构子。作为演示，我们用“模式匹配”即解构来改写 `viewBB`：

```haskell
        viewBBd:: ExpBB -> String
        viewBBd e = unED (decon e) onlit onneg onadd
         where
          onlit n = show n
          onneg e = "(-" ++ viewBBd e ++ ")"
          onadd e1 e2 = "(" ++ viewBBd e1 ++ " + " ++ viewBBd e2 ++ ")"
```

这段代码看上去与原来的 `view` 相差无几。它与 `view` 一样、而与 `viewBB` 不同，是（结构）递归的。

引入解构子真正的回报是：能够改写非结构递归的 `push_neg`，使之作用于编码后的 `ExpBB`：

```haskell
        push_negBB :: ExpBB -> ExpBB
        push_negBB e = unED (decon e) onlit onneg onadd
          where
          onlit _ = e
          onneg e2 = unED (decon e2) onlit2 onneg2 onadd2
            where
            onlit2 n = e
            onneg2 e = push_negBB e
            onadd2 e1 e2 = add (push_negBB (neg e1)) (push_negBB (neg e2))
          onadd e1 e2 = add (push_negBB e1) (push_negBB e2)

        tbb1_norm = push_negBB tbb1
        tbb1_norm_viewBB = viewBBd tbb1_norm
        -- "(8 + ((-1) + (-2)))"
```

函数 `push_negBB` 看上去与原来的 `push_neg` 颇为相像，连嵌套的“模式匹配”都一样。（用 tagless-final 形式写，见下文，它看上去与 `push_neg` 几乎一模一样。）

仔细琢磨 `roll` 和 `unroll`，就会发现其低效之处：对含 `N` 个 `neg` 构造子的值 `neg (neg (neg ... (lit 1)))` 做 `unroll`，要做 `N` 次 `roll`。对一个 `ExpBB` 值做一次解构，所需的时间与该值的总大小（构建该值所用的构造子个数）成正比。反复做解构的函数 `viewBBd`，所需时间是值的大小的平方。

=== 版本

当前版本为 2020 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/BB_LAM.hs")[`BB_LAM.hs`]（11K） \
这个例子的完整 Haskell 代码

#link("https://okmij.org/ftp/tagless-final/course/BoehmBerarducci.ml")[`BoehmBerarducci.ml`]（4K） \
一个类似例子的 OCaml 代码

== 作为初始代数的 Böhm–Berarducci 编码

对编码稍作修改，就能得到一个深刻的代数洞见。这一修改不见于 Böhm 和 Berarducci 的论文，因为它有点超出他们把数据类型翻译为 lambda 项的范围。不过修改后的编码与原来的编码是同构的。这一修改使 `roll` 和 `unroll` 格外优雅，帮助我们把编码看作初始代数，并把编码与 continuation 和流联系起来。

前面已经提到，`Exp` 代数的签名——其构造子的名字和类型——既可以由数据类型 `ExpOps a` 刻画，也可以同样好地由 `ExpF a` 刻画（`Exp` 数据类型本身也行，不过 `Exp` 是递归的）。这种联系还要更深：`ExpOps a` 与 `ExpF a -> a` 是等价的。下面是见证。

```haskell
        sigma_dict :: (ExpF a -> a) -> ExpOps a
        sigma_dict sigma = ExpOps{ olit = \n -> sigma (FLit n),
                                   oneg = \e -> sigma (FNeg e),
                                   oadd = \e1 e2 -> sigma (FAdd e1 e2) }

        dict_sigma :: ExpOps a -> (ExpF a -> a)
        dict_sigma ops (FLit n) = olit ops n
        dict_sigma ops (FNeg e) = oneg ops e
        dict_sigma ops (FAdd e1 e2) = oadd ops e1 e2
```

这种等价不会让任何人吃惊：它是和（在我们这里是 `ExpF`）与积（`ExpOps`）之间对偶性的一个特例，也是 de Morgan 律的一种体现。因此，载体为 `U` 的 `Exp` 代数的运算，既可以刻画为一个 `ExpOps U` 值，也可以写成函数 `ExpF U -> U` 的形式。前面提到过 Böhm–Berarducci 编码的非柯里化形式：

```haskell
        type ExpBB1 = forall a. (ExpOps a -> a)
```

把 `ExpOps a` 换成 `ExpF a -> a`，就得到编码的如下等价形式

```haskell
        newtype ExpC = ExpC{unExpC :: forall a. (ExpF a -> a) -> a}
```

它与 continuation 的联系是显而易见的。我们来显式地写出构造子：

```haskell
        sigma_expC :: ExpF ExpC -> ExpC
        sigma_expC (FLit n) = ExpC $ \f -> f (FLit n)
        sigma_expC (FNeg e) = ExpC $ \f -> f (FNeg (unExpC e f))
        sigma_expC (FAdd e1 e2) = ExpC $ \f -> f (FAdd (unExpC e1 f) (unExpC e2 f))
```

编码 `ExpC` 与 `ExpBB` 完全等价，可以相互转换。Böhm–Berarducci 的论文没有提到它，因为它的定义中含有数据类型 `ExpF a`；而 Böhm 和 Berarducci 的计划是只用 lambda 项来编码数据类型。`ExpC` 的一个好处，是给函数 `roll` 和 `unroll` 以一种格外优雅、富于启示的形式：

```haskell
        rollC :: ExpF ExpC -> ExpC
        rollC = sigma_expC

        unrollC :: ExpC -> ExpF ExpC
        unrollC e = unExpC e (fmap sigma_expC)
```

`unrollC` 的定义很值得细细体会。

载体为 `ExpC`、运算为 `sigma_ExpC` 的代数，是函子 `ExpF` 的初始代数。对于任意一个载体为 `U`、运算为 `sigma :: ExpF U -> U` 的 `ExpF` 代数，都存在唯一的同态 `(hc sigma) :: ExpC -> U`，使得 `hc sigma . sigma_ExpC = sigma . fmap (hc sigma)`。简单的分情形分析确实给出了 `hc` 的唯一表达式：

```haskell
        hc :: (ExpF a -> a) -> ExpC -> a
        hc sigma e = unExpC e sigma
```

这个唯一的同态不仅优雅，而且实用。回想一下以 `String` 为载体集的 `view_ops` 代数。我们可以把它改写成等价的函子形式：

```haskell
        sigma_view :: ExpF String -> String
        sigma_view = dict_sigma view_ops
```

并立即得到显示 `ExpC` 值的函数：

```haskell
        viewC :: ExpC -> String
        viewC = hc sigma_view
```

我们已经证明，修改后的、因而也是原来的 Böhm–Berarducci 编码是初始代数。这一修改给剥去一层“构造子”的操作赋予了富于洞见的形式，也为把编码与余代数联系起来铺平了道路。

=== 版本

当前版本为 2012 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/BB_LAM.hs")[`BB_LAM.hs`]（11K） \
这个例子的完整 Haskell 代码

#link("https://okmij.org/ftp/tagless-final/Algebra.html")[Introduction to Algebras for Computer Scientists]（已收入本文集的《代数》）

见后文“怎样取函数式流的尾部”一节：Böhm–Berarducci 编码在余归纳数据类型上的应用。

== Tagless-final 表示与 Böhm–Berarducci 表示，以及对 tagless-final 项的模式匹配

`Exp` 数据类型这个例子是 tagless-final 编码讲义中的入门例子。讲义在介绍了数据类型 `Exp` 及其上的操作（与前面“基准：操作代数数据类型”一节类似）之后，引入了它的 tagless-final 表示，即下面的类型类

```haskell
        class ExpSYM repr where
            lit :: Int -> repr
            neg :: repr -> repr
            add :: repr -> repr -> repr
```

可以把它看作定义了一个以 `lit`、`neg` 和 `add` 为操作的平凡 DSL。于是示例项构造为

```haskell
        tf1 :: ExpSYM repr => repr    -- 推断出的类型
        tf1 = add (lit 8) (neg (add (lit 1) (lit 2)))
```

tagless-final 项上的操作就是 DSL 的解释器——也就是 `ExpSYM` 的实例。下面是熟悉的 `view` 解释器，用来显示项：

```haskell
        instance ExpSYM String where
            lit n = show n
            neg e = "(-" ++ e ++ ")"
            add e1 e2 = "(" ++ e1 ++ " + " ++ e2 ++ ")"

        view :: String -> String
        view = id

        tf1_view = view tf1
        -- "(8 + (-(1 + 2)))"
```

讲完 Böhm–Berarducci 编码之后，很难不产生似曾相识之感。例如，类型类 `ExpSYM` 看上去与记录 `ExpOps` 颇为相像。事实上，在类型类的字典传递实现中（其起源即便不更早，也可追溯到最初的 ML（POPL 1978）），`ExpSYM` 类声明#emph[恰恰]就是 `ExpOps` 记录声明。因此，示例项 `tf1` 写成字典传递的形式就是：

```haskell
        tf1' :: forall repr. ExpOps repr -> repr
        tf1' = \ExpOps{olit=lit,oneg=neg,oadd=add} ->
          add (lit 8) (neg (add (lit 1) (lit 2)))
```

这实质上就是 `tbb1`，即 Böhm–Berarducci 编码后的项（确切地说，用的是编码的 `ExpBB1` 变体）。于是实例 `ExpSYM String` 就是那个已经见过许多次的特定记录 `view_ops :: ExpOps String`，而 `tf1_view` 就是 `tf1' view_ops`。

由此可见，对于普通的代数数据类型，tagless-final 表示是 Böhm–Berarducci 编码的一种形式——它借助 Haskell 的类型类、OCaml 的模块或 Scala 的 implicits 之类的语言设施，把 Böhm–Berarducci 编码中无处不在的对构造子的抽象（如 `\onlit onneg onadd ...`）归拢并隐藏起来。这种归拢和隐藏不仅使编码后的项更易于书写和阅读，还有助于使编码可扩展（因为 Haskell 的类型类字典，就像 ML 的模块和 Scala 的 trait 一样，是可扩展的）。Tagless-final 编码还适用于非正的数据类型和高阶抽象语法。

从一开始，对 tagless-final 风格的讲解就引出了如何对其项做模式匹配的问题。教程和讲义展示了各种特设的技术。Böhm–Berarducci 的方法则引入了对 tagless-final 项做模式匹配和解构的一般方法，下面就来演示。

前面已经提到，`Exp` 数据类型的 tagless-final 表示是类型为 `forall repr. ExpSYM repr => repr` 的 Haskell 项。由于 Haskell（GHC）不（太）支持非直谓多态，引入下面的包装会有帮助

```haskell
        newtype ExpBB1 = ExpBB1{unExpBB1 :: forall repr. ExpSYM repr => repr }
```

我们前面遇到过 `ExpBB1`，它是 Böhm–Berarducci 编码修改后的形式，并且已经看到它是一个初始代数，其运算为：

```haskell
        instance ExpSYM ExpBB1 where
          lit n          = ExpBB1 $ lit n
          neg (ExpBB1 e) = ExpBB1 $ neg e
          add (ExpBB1 e1) (ExpBB1 e2) = ExpBB1 $ add e1 e2
```

Haskell（以及其他语言）所提供的类 Hindley–Milner 的多态，通常已足以卓有成效地运用 tagless-final 方法。因此，很少需要引入 `ExpBB1` 这样的代数。不过，Böhm–Berarducci 的方法离不开一等多态。

Böhm–Berarducci 原来的方法只用抽象和应用来表达一切。不过，如前面“拆解 fold”一节所述，用代数签名的函子表示更为方便：

```haskell
        data ExpF a = FLit Int
                    | FNeg a
                    | FAdd a a
```

并定义函数 `roll`：

```haskell
        roll :: ExpF ExpBB1 -> ExpBB1
        roll (FLit n) = lit n
        roll (FNeg e) = neg e
        roll (FAdd e1 e2) = add e1 e2
```

以及 `unroll`：

```haskell
        instance ExpSYM (ExpF ExpBB1) where
          lit n = FLit n
          neg e = FNeg (roll e)
          add e1 e2 = FAdd (roll e1) (roll e2)
```

这样就行了。现在我们可以对 tagless-final 项做模式匹配，就好像它们是普通的代数数据类型一样。下面是 `view` 操作（可与前面“基准：操作代数数据类型”一节中的 `view` 比较）：

```haskell
        viewBBd:: ExpF ExpBB1 -> String
        viewBBd (FLit n) = show n
        viewBBd (FNeg e) = "(-" ++ viewBBd (unExpBB1 e) ++ ")"
        viewBBd (FAdd e1 e2) =
          "(" ++ viewBBd (unExpBB1 e1) ++ " + " ++ viewBBd (unExpBB1 e2) ++ ")"

        tf1vd = viewBBd tf1
        -- "(8 + (-(1 + 2)))"
```

下面是非结构递归的 `push_neg` 的对应物

```haskell
        push_negBB :: ExpF ExpBB1 -> ExpBB1
        push_negBB e@(FLit n) = roll e
        push_negBB e@(FNeg e') = case (unExpBB1 e') of
          FLit _ -> roll e
          FNeg (ExpBB1 e) -> push_negBB e
          FAdd (ExpBB1 e1) (ExpBB1 e2) ->
            add (push_negBB (neg e1)) (push_negBB (neg e2))
        push_negBB (FAdd (ExpBB1 e1) (ExpBB1 e2)) =
          add (push_negBB e1) (push_negBB e2)

        tf1_norm = viewBBd $ unExpBB1 $ push_negBB tf1
        -- "(8 + ((-1) + (-2)))"
```

它看上去与 `Exp` 数据类型上原来的 `push_neg` 非常相像，连按子句定义的形式都一样。

不过应当记住，Böhm–Berarducci 的解构有固有的低效。因此在实践中，人们通常更愿意用 tagless-final 讲义中讲解的那些特设的方法，以及 normalization-by-evaluation。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/index.html")[Typed Tagless-Final Interpretations: Introductory Course]（已收入本文集的《有类型的 tagless-final 解释：入门课》）

#link("https://okmij.org/ftp/tagless-final/Algebra.html")[Introduction to Algebras for Computer Scientists]（已收入本文集的《代数》），把 tagless-final 表示作为代数来介绍

#link("https://okmij.org/ftp/tagless-final/course/BB.hs")[`BB.hs`]（3K） \
在一个更简单的例子上解释 tagless-final 表示与 Böhm–Berarducci 表示之间的关系

== 怎样取函数式流的尾部

我们展示 Böhm–Berarducci 编码在一种余代数数据类型——流——上的应用。Böhm–Berarducci 的构造子不借助一般递归，就无法构建无穷流。然而，Böhm–Berarducci 的解构子可以原样用于解构和变换流，即使是无穷流。给定如下的函数式流或其单子版本：

```haskell
        newtype FStream a = SFK (forall ans. SK a ans -> FK ans -> ans)
        type FK ans   = () -> ans          -- 失败 continuation
        type SK a ans = a -> FK ans -> ans -- 成功 continuation

        newtype MFStream m a = MSFK (forall ans. MSK m a ans -> MFK m ans -> m ans)
        type MFK m ans   = m ans                   -- 失败 continuation
        type MSK m a ans = a -> MFK m ans -> m ans -- 成功 continuation
```

问题是取得该流的#emph[前几个]元素。一般地说，问题在于把一个非空的函数式流拆分为首元素和其余部分，其余部分还可以再拆分，如此等等。其余部分必须是一个流，类型为 `MFStream m a`。

这个问题比看上去难得多。有人可能以为，只要把函数式流转换成普通的 `nil`/`lazyCons` 流就行了，例如：

```haskell
        mfstream_to_stream:: (Monad m) => MFStream m a -> m (Stream a)
        mfstream_to_stream mfstream = unMSFK mfstream sk fk
          where fk = return Nil
                sk a fk' = fk' >>= (\rest -> return (Cons a (\ () -> rest)))
```

然而，如果单子 `m` 是严格的（即 bind 运算符 `>>=` 会强制其第一个参数——例如 `IO` 单子就是如此），那么在查看前几个元素之前，我们就必须把函数式流完全转换成普通的流。如果源函数式流是无穷的，`mfstream_to_stream` 就会发散。

下面的代码解释了这个问题，并给出一般的解决方案，它是 `LogicT` 单子变换器的基础。

=== 版本

当前版本为 1.2，2005 年 7 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/car-fstream.lhs")[`car-fstream.lhs`]（6K） \
文学式 Haskell 代码，附有例子和解释。

#link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds: A library of fold transformers (streams)]（已收入本文集的《流与增量处理》）

#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[Fair and expressive backtracking monad transformer]（已收入本文集的《LogicT 与公平回溯：带非确定性的单子变换器》）
