#import "../common.typ": *

= 可扩展效应与 Data types à la carte <oleg-extensible-a-la-carte>

#note[原文：#link("https://okmij.org/ftp/Haskell/extensible/extensible-a-la-carte.html")[Extensible Effects vs Data types à la Carte]，作者最后更新于 2014 年 7 月 9 日。]

#note[相关文章：本文集所收的《可扩展效应：单子变换器的替代方案》。]

我们在“Data types à la carte”之中重新实现可扩展效应，以展示它与 Swierstra 原来的方法之间的区别。结果表明，一旦涉及效应，Data types à la carte 既不可扩展，也不可组合。来自范畴论的“求值即 catamorphism”这一洞见被证明是误导性的。

== 引言

关于可扩展效应，最常见的问题之一是它与 Swierstra 著名的“Data types à la carte”（下文简称 ALCarte）相比如何。两者的相似之处很显眼：自由单子、开放并、导向类型与效应系统的“模块化”单子。有人怀疑可扩展效应只是重新发明了 ALCarte。本文表明两种方法之间有深刻的区别：ALCarte 缺乏对效应的封装，而且出人意料地缺乏模块性。在 ALCarte 中引入一个新效应，可能导致旧效应的全部重新实现；而且，每种效应组合可能都需要把整个效应栈单独实现一遍。与缺乏组合性相关的是类型推断上的问题，需要繁琐的、本应不必要的标注。最后我们指出，来自范畴论的想法也可能把人引入歧途。

可扩展效应与 ALCarte 之间的相似之处很容易看出——部分原因是其中一些是不可避免的。任何可扩展的（单子）解释器，按定义都必须为它所解释的项提供一个可扩展的类型。难怪 ALCarte 的可扩展并，即 `(:+:)` 数据类型和 `(:<:)` 类型类，与 1995 年引入单子变换器的 Liang 等人的论文中的那个本质上相同。可扩展效应与 ALCarte 之间也有一些明显的区别，比如协程单子和奇特的 `OpenUnion1`。这些明显的区别是表面的：仅仅是优化。只有当我们认真地使用两种方法，即在已经定义的效应之上添加新效应时，深层的区别才会显现。这正是我们在本文中要做的。

为了更贴近地比较，我们在 ALCarte 之中重新实现可扩展效应。我们失去了可扩展效应中 codensity 单子的效率，以及 `OpenUnion1` 的常数时间注入和投影操作。我们接受 ALCarte 的种种不便。表面的区别消除之后，可扩展效应“只是”一个 ALCarte 库，这时一道鸿沟显现出来。我们往里看得越深，它就显得越深：把两种方法分隔开的，是模块性与组合性的有无。这道鸿沟根源于设计上的区别。ALCarte 核心的 catamorphism 和代数这些优雅的思想，似乎起了反作用。

因此，我们的计划如下。首先，我们用论文本身（第 6 节）中的一个有状态计算的例子回顾 ALCarte 的方法。然后我们添加一个新效应，即异常——它引发了代码重写。而且，状态与异常之间两种不同的交互方式，各自需要自己的一套#emph[完整的]效应栈实现。我们强调，我们使用 ALCarte 的方式与 JFP 2008 论文中引入的#emph[完全]一样。最后，我们用效应 handler 取代 ALCarte 的求值代数。它们简化了代码，摆脱了恼人的类型类，并带来了模块性。改变异常与状态之间的交互不再需要任何新代码——只需改变异常 handler 和状态 handler 复合的顺序。

=== 版本

当前版本为 2014 年 7 月。

=== 参考文献

Wouter Swierstra: Data types à la carte \
J. Functional Programming, July 2008, pp. 423-436

#link("https://okmij.org/ftp/Haskell/extensible/index.html")[Extensible Effects: an alternative to Monad Transformers]（已收入本文集的《可扩展效应：单子变换器的替代方案》）

Extensible effects and data types a la carte \
#link("http://d.hatena.ne.jp/bigsleep/20140427/1398609185") \
可扩展效应在 ALCarte 之中的一个早期实现。它是本文的灵感来源。

== Data types à la Carte 中的有效应计算

我们来回顾 ALCarte 的主要思想。本节复述 ALCarte 的第 6 节，介绍本文其余部分要用的机制和贯穿示例。有效应的计算由如下形式的自由单子表示

```haskell
         data Term f a = Pure a
                       | Impure (f (Term f a))
```

其中 `f` 是一个函子。而且，这些函子被构建为描述各个效应的函子的余积

```haskell
         data (f :+: g) e = Inl (f e) | Inr (g e)
```

ALCarte 的第 6 节用一个有状态计算来说明，其中状态是存放一个整数的单个存储单元。操作 `Recall` 取出单元的内容，`Incr` 把它增加给定的量：

```haskell
         data Incr t   = Incr Int t        deriving Functor
         data Recall t = Recall (Int -> t) deriving Functor
```

`Incr :: * -> *` 和 `Recall :: * -> *` 都是作用于“计算的其余部分”的函子，计算的其余部分由类型参数 `t` 表示。在 `Recall` 中，计算的其余部分接收一个整数，即存储单元的内容。

为了让有效应的操作更容易使用，论文定义了智能构造子 `incr` 和 `recall`，自动把效应注入余积（并）类型。

```haskell
         class (Functor sub, Functor sup) => sub :<: sup where
           inj :: sub a -> sup a     -- 子类型的见证

         inject :: (g :<: f) => g (Term f a) -> Term f a
         inject = Impure . inj

         incr :: (Incr :<: f) => Int -> Term f ()
         incr i = inject (Incr i (Pure ()))

         recall :: (Recall :<: f) => Term f Int
         recall = inject (Recall Pure)
```

下面的示例项把存储单元加一，并返回它原来的值。

```haskell
         tick :: Term (Recall :+: Incr) Int
         tick = do  y <- recall
                    incr 1
                    return y
```

论文给这个项写了显式签名，并指出了一般的签名（如果省略签名，推断出的就是它）

```haskell
         tick' :: (Incr :<: f, Recall :<: f) => Term f Int
         tick' = ... -- 与 tick 相同的代码
```

它说明 `tick'` 可以在任何支持 `Incr` 和 `Recall` 操作的单子中工作。相比之下，`tick` 只能在 `Term (Recall :+: Incr)` 单子中工作。

在整篇论文中，ALCarte 都依赖于把求值与 catamorphism（即 fold）联系起来的深刻洞见。

```haskell
         foldTerm :: Functor f => (a -> b) -> (f b -> b) -> Term f a -> b
         foldTerm pure imp (Pure x)     = pure x
         foldTerm pure imp (Impure t)   = imp (fmap (foldTerm pure imp) t)
```

`foldTerm` 的第二个参数，类型为 `f b -> b`，是一个代数，论文以类型类的形式定义它。

```haskell
         newtype Mem = Mem Int
         class Functor f => Run f where
           runAlgebra :: f (Mem -> (a,Mem)) -> (Mem -> (a,Mem))
```

选择 `runAlgebra` 的签名，是为了产生如下类型的 `run` 函数

```haskell
         run :: Run f => Term f a -> Mem -> (a,Mem)
         run = foldTerm (,) runAlgebra
```

`Run` 的实例说明如何解释有效应的操作

```haskell
         instance Run Incr where
           runAlgebra (Incr k r) (Mem i) = r (Mem (i + k))

         instance Run Recall where
           runAlgebra (Recall r) (Mem i) = r i (Mem i)

         instance (Run f, Run g) => Run (f :+: g) where
           runAlgebra (Inl r) = runAlgebra r
           runAlgebra (Inr r) = runAlgebra r
```

现在我们可以运行 `tick` 的例子了

```haskell
         runtick = run tick (Mem 4)
         -- (4,Mem 5)
```

回顾了 ALCarte 处理效应的方法及其贯穿示例之后，我们现在通过添加一个新效应来考察 ALCarte 的可扩展性。

=== 版本

当前版本为 2014 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/ALaCarte.hs")[`ALaCarte.hs`]（7K） \
ALCarte 论文中的代码

== 添加新效应的问题

本节给我们刚刚回顾的 ALCarte 有状态计算例子添加一个新效应，即异常。这个动手练习揭示了一个严重的问题：缺乏模块性。“fold 即求值”的洞见无论多么深刻，在这里却被证明是误导性的。

开头很简单。新效应，即类型为 `e` 的异常，需要相应的函子以及智能构造子 `raise`：

```haskell
         newtype Exc e t   = Exc e   deriving Functor

         raise :: (Exc e :<: f) => e -> Term f a
         raise e = inject (Exc e)
```

要编写在已定义的效应（状态）之外还使用异常的程序，需要的就只有这些：

```haskell
         ticke :: (Exc [Char] :<: f, Incr :<: f, Recall :<: f) =>
                  Int -> Term f Int
         ticke n = do  y <- recall
                       incr 5
                       z <- recall
                       if z > n then raise "too big" else return y
```

所示的签名是 GHC 推断出来的。任务已经完成了？

问题在试图运行 `ticke` 时悄然出现。我们不能使用上一节的 `run`

```haskell
         run :: Run f => Term f a -> Mem -> (a,Mem)
```

因为正如它的类型所暴露的，它不知道如何处理异常。带异常的有效应计算的结果不能只是 `(a,Mem)`：如果抛出了异常，程序就产生不出任何类型为 `a` 的值。而且，异常在程序结果的类型中有两种体现方式。第一种是 `Either e (a,Mem)`，对应于丢弃状态的异常；第二种结果类型 `(Either e a, Mem)` 用于持久的状态；它让我们即使在程序异常结束时也能看到状态。旧的求值代数，就像旧的 `run` 一样，

```haskell
         class Functor f => Run f where
           runAlgebra :: f (Mem -> (a,Mem)) -> (Mem -> (a,Mem))
```

没有考虑异常。回想一下，`run` 本应是一个使用由类型类 `Run` 表示的求值代数的 `foldTerm`。一旦 `run` 的类型改变，就需要一个新的代数来作 fold。我们必须定义它。我们从丢弃状态的异常开始。第一次尝试

```haskell
         class Functor f => RunEx1 f where
           runEx1Algebra :: f (Mem -> Either e (a,Mem)) -> (Mem -> Either e (a,Mem))
```

失败了：`runEx1Algebra` 不能在异常类型 `e` 上完全多态。异常类型取决于 `Term f a` 实际上能抛出什么。因此代数必须以异常类型为参数，以表达 `f` 与 `e` 之间的关系。

```haskell
         class Functor f => RunEx1 e f where
           runEx1Algebra :: f (Mem -> Either e (a,Mem)) -> (Mem -> Either e (a,Mem))
```

按照 ALCarte 论文的做法，我们为 `Exc e` 函子写实例。

```haskell
         instance RunEx1 e (Exc e) where
           runEx1Algebra (Exc e) _ = Left e
```

不幸的是，我们还必须为其他函子写实例！可扩展的求值器（ALCarte 的动机）与效应之间的一道鸿沟暴露出来了。给论文第 1–5 节的计算器例子添加乘法这样的操作，会保持求值器的类型：它仍然计算一个整数。因此，把函子 `Mul` 添加到现有的求值代数中就够了。添加一个新效应可能会改变求值器的类型，需要一个新的代数，它必须容纳新的函子以及所有旧的函子。因此，ALCarte 论文提出的方法让我们别无选择，只能写下面这些样板实例：

```haskell
         instance RunEx1 e Incr where
           runEx1Algebra (Incr k r) (Mem i) = r (Mem (i + k))

         instance RunEx1 e Recall where
           runEx1Algebra (Recall r) (Mem i) = r i (Mem i)

         instance (RunEx1 e f, RunEx1 e g) => RunEx1 e (f :+: g) where
           runEx1Algebra (Inl r) = runEx1Algebra r
           runEx1Algebra (Inr r) = runEx1Algebra r
```

终于，我们可以运行带异常的计算了

```haskell
         runEx1 :: RunEx1 e f => Term f a -> Mem -> (Either e (a,Mem))
         runEx1 = foldTerm (\a mem -> Right (a,mem)) runEx1Algebra
```

试图运行我们的例子 `runEx1 (ticke 1)`，又暴露出另一个问题——类型推断失败。类型检查器无从知道函子 `Incr`、`Recall` 和 `Exc e` 应当以什么顺序出现在余积中。需要显式签名和完整的类型标注：

```haskell
         runEx1_ticke1 :: Either String (Int, Mem)
         runEx1_ticke1 =
           runEx1 ((ticke 1) :: Term (Exc String :+: (Incr :+: Recall)) Int) (Mem 0)
```

程序员会厌恶在真实的程序中写这么长的类型标注。

终于，我们实现了给状态计算添加异常的目标。真的实现了吗？对于保持程序状态的异常，run 函数应当具有类型

```haskell
         runEx2 :: RunEx2 e f => Term f a -> Mem -> (Either e a,Mem)
```

它与 `runEx1` 的类型不同。这又需要一个新的代数，并为所有函子各写一整套实例。如果有两种异常，一种丢弃状态，另一种保持状态，`run` 的签名和代数的类型又会再次改变。我们得再一次重写 `Run` 类。显然，ALCarte 论文中描述的处理效应的方法不是模块化的，不可组合，也不能扩展到更大的规模。

=== 版本

当前版本为 2014 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/ALaCarteExc.hs")[`ALaCarteExc.hs`]（3K） \
给 ALCarte 的示例有状态计算添加异常的代码

== 效应为何打破了它

ALCarte 以可扩展的解释器为动机，描述了如何从单独的组件组装出待解释的项以及解释器本身。我们已经看到，一旦涉及效应，ALCarte 的解释器就不再可扩展了。

失败的原因正是 ALCarte 核心的那个深刻思想：求值即对待解释项的 fold：

```haskell
         run :: Run f => Term f a -> Mem -> (a,Mem)
         run = foldTerm (,) runAlgebra
```

这一洞见导致了一个单体的解释器 `run`，不过它可以通过由类型类 `Run` 描述的 f-代数 `f b -> b` 来扩展。理论上，添加一个新效应，即给余积 `f` 添加一个新因子，只需给 `Run` 添加一个新实例就能容纳。这个想法对计算器这样的简单解释器很管用——但对效应不行。

在 ALCarte 的有状态计算例子中，函子 `f` 是 `(Recall :+: Incr)`，代数 `f b -> b` 的载体 `b` 是 `(Mem -> (a,Mem))`。添加异常后，`(Exc e :+: f) b -> b` 就不再是一个代数了。我们还得把载体改为 `(Mem -> Either e (a,Mem))`。ALCarte 没有预料到这样的改变。

== à la Carte 的可扩展效应

对效应作模块化的处理是可能的，而且实际上很容易，只要我们抛开 fold 和代数（无论它们多么吸引人），转而使用另一套受 Cartwright 和 Felleisen 模块化、可组合的效应方法启发的思想。本节在 ALCarte 之中重新实现可扩展效应。我们原样使用自由单子 `Term f` 和开放并，即数据类型 `(:+:)` 和类型类 `(:<:)`。我们抛弃 `foldTerm` 和运行代数，代之以模块化的运行器，每个运行器负责处理一种特定的效应。由于自由单子的开销，所得的实现并不特别快——但它能工作，而且是模块化的。我们通过给有状态计算添加异常来演示可扩展性。我们能够原样运行前面定义的 `tick'` 和 `ticke`——而不必定义、一再重新定义任何代数。效应与状态的不同交互，只需以不同的顺序对效应 handler 作函数复合就能表达，无需编写任何代码。

回想 Cartwright 和 Felleisen 的“Extensible Denotational Language Specifications”中的主要思想：

- “效应最容易理解为子表达式与管理程序全局资源的中央权威之间的交互。”
- “效应可以看作发给中央权威的一条消息，外加足以恢复被挂起的计算的信息。”

自由单子

```haskell
         data Term f a = Pure a
                       | Impure (f (Term f a))
```

可以看作发给权威（即 `Term f a` 数据类型的解释器）的消息。`Impure` 是消息的信封，装着一个包含“返回地址”的请求。按照 Cartwright 和 Felleisen 论文的精神，我们从没有效应开始，用不可能的消息 `Void` 表示：

```haskell
         data Void t deriving Functor -- 没有构造子

         ef_run :: Term Void a -> a
         ef_run (Pure x) = x
         -- Impure 这一可选项不可能出现
```

ALCarte 已经为有状态计算定义了函子。我们在下面重复一遍，以便参考

```haskell
         data Incr t   = Incr Int t        deriving Functor
         data Recall t = Recall (Int -> t) deriving Functor
```

类型为 `Incr (Term (Incr :+: r) a)` 的项 `Incr n k` 是一条真正的消息，它请求存储权威把存储单元增加 `n`，然后继续解释项 `k`。`Recall` 消息请求权威把存储单元的内容传给返回地址，并解释其结果。我们刚刚用自然语言说的话，用代码写出来就是一个 handler

```haskell
         ef_runState :: Functor r =>
                        Mem -> Term (Incr :+: (Recall :+: r)) a -> Term r (a,Mem)
```

这个 handler 是一个#emph[部分]解释器，它只处理 `Incr` 和 `Recall` 请求，其余的留给其他解释器。返回类型中不再提到 `Incr` 和 `Recall`，表明这些请求已经处理完毕。简言之，`ef_runState` #emph[封装]了状态效应。实现直截了当：

```haskell
         ef_runState s (Pure x) = return (x,s)
         ef_runState (Mem s) (Impure (Inl (Incr k r))) =
           ef_runState (Mem (s+k)) r
         ef_runState (Mem s) (Impure (Inr (Inl (Recall r)))) =
           ef_runState (Mem s) (r s)
           -- 默认情形：留给其他解释器
         ef_runState s (Impure (Inr (Inr t))) = Impure (fmap (ef_runState s) t)
```

唯一值得注意的部分是最后一个子句，它处理 `ef_runState` 不负责的请求。为了理解这个子句，我们来琢磨下面这些项及其类型：

```haskell
             Impure (Inr (Inr t)) ::  Term (Incr :+: (Recall :+: r)) a
                     Inr (Inr t)  ::  (Incr :+: (Recall :+: r)) (Term (Incr :+: (Recall :+: r)) a)
                              t   ::  r (Term (Incr :+: (Recall :+: r)) a)
         fmap (ef_runState s) t   ::  r (Term r a)
```

我们看到，`t` 是对 `Incr` 和 `Recall` 之外某种效应的请求。（虽然 ALCarte 中没有任何东西防止余积函子中出现重复，但可以很容易地修改类型类 `(:<:)`，加入唯一性检查。）我们把装着这种请求的项留给其他解释器处理。等它们处理并回复了这个请求，结果是一个仍可能发出状态请求的 `Term (Incr :+: (Recall :+: r)) a`。然而，`fmap (ef_runState s) t` 这个请求的恢复与状态无关，因为所有这样的状态请求都会被处理。这种对 `t` 的提取就是从开放并的正交投影，这是可扩展效应的一个关键特性。

这两个效应 handler 已经让我们能运行 ALCarte 引言中的 `tick'` 例子了——完全原样。

```haskell
         ef_runtick = ef_run $ ef_runState (Mem 4) tick'
         -- (4,Mem 5)
```

添加异常同样容易，使用前面为类型为 `e` 的异常定义的函子 `Exc e`。我们只需为它写一个 handler。

```haskell
         ef_runExc :: Functor r => Term (Exc e :+: r) a -> Term r (Either e a)
         ef_runExc (Pure x)               = return (Right x)
         ef_runExc (Impure (Inl (Exc e))) = return (Left e)
         -- 默认情形
         ef_runExc (Impure (Inr t))       = Impure $ fmap ef_runExc t
```

同样，最后一个子句兜住所有其他效应，把它们留给其他 handler。为了避免写任何签名，我们把 `ef_runExc` 特化到字符串异常

```haskell
         ef_runExcS :: Functor r => Term (Exc String :+: r) a -> Term r (Either String a)
         ef_runExcS = ef_runExc
```

我们已经准备好运行带有异常和效应的示例项 `ticke` 了。为便于参考，再列一次：

```haskell
         ticke :: (Exc [Char] :<: f, Incr :<: f, Recall :<: f) =>
                  Int -> Term f Int
         ticke n = do  y <- recall
                       incr 5
                       z <- recall
                       if z > n then raise "too big" else return y
```

在逐个处理效应的过程中观察结果类型的变化，很有意思：

```haskell
         :type (ticke 1)
             (Exc [Char] :<: f, Incr :<: f, Recall :<: f) => Term f Int
             -- 这个程序可能更新状态并抛出异常。

         :type ef_runState (Mem 0) (ticke 1)
             Exc [Char] :<: r => Term r (Int, Mem)
             -- 状态效应已处理。这个程序只可能抛出异常。

         :type ef_runExcS $ ef_runState (Mem 0) (ticke 1)
             Functor r => Term r (Either String (Int, Mem))
             -- 所有效应都已处理（r 是多态的）。这个程序可以运行了。

         :type ef_run $ ef_runExcS $ ef_runState (Mem 0) (ticke 1)
             Either String (Int, Mem)
             -- 这是纯计算。可以对它求值。

         ef_run $ ef_runExcS $ ef_runState (Mem 0) (ticke 1)
             Left "too big"
```

如果我们希望在异常时保留状态，只需改变 handler 复合中 handler 的顺序。结果类型也随之改变。

```haskell
         ef_runtickSE1 = ef_run $ ef_runState (Mem 0) $ ef_runExcS (ticke 1)
         -- ef_runtickSE1 :: (Either String Int, Mem)
         -- (Left "too big",Mem 5)
```

=== 版本

当前版本为 2014 年 7 月。

=== 参考文献

前面“Data types à la Carte 中的有效应计算”一节：ALCarte 的基础，用作可扩展效应的基础

#link("https://okmij.org/ftp/Haskell/extensible/ALaCarteEff.hs")[`ALaCarteEff.hs`]（3K） \
在 ALCarte 框架之中实现的可扩展效应，带有给有状态计算添加异常的例子

== 结论

我们展示了可扩展效应与 Data types à la Carte（ALCarte）之间深刻的相似和区别。两种方法都把整个有效应计算组织为一个可扩展的、开放的并，其中各个效应由函子表示。在可扩展效应中，效应的解释也是模块化的，表达为各个效应 handler 的函数复合。handler 在复合中的特定顺序，编码了它们的效应之间的特定交互。

相比之下，ALCarte 的方法应用于效应时就不再可扩展了。范畴论（CT）中把求值与 fold 联系起来的洞见，导致了单体的解释器，而事实证明这种解释器不够灵活。来自范畴论的想法并不会#emph[自动地]导向好的设计。

设计是一个曲折的过程；一个好的解决方案，无论事后看来多么平凡，可能都很难找到。和任何其他想法一样，来自 CT 的洞见可能有益，也可能起反作用。找到一个富有成果的想法并应用它是困难的。保持灵活会有帮助：不要狭隘地只盯着 CT 的一小部分或数学的一小部分。
