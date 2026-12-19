#import "../common.typ": *

= 自由单子与 freer 单子：把单子收回柜子里 <oleg-free-monad>

#note[原文：#link("https://okmij.org/ftp/Computation/free-monad.html")[Free and Freer Monads: Putting Monads Back into Closet]，作者最后更新于 2015 年 11 月 6 日。]

#note[相关文章：本文集所收的《可扩展效应：单子变换器的替代方案》。]

== 引言

编写 `Monad`（如今还有 `Applicative` 和 `Functor`）实例、确认单子定律成立，是定义一个单子的一大部分工作，在呈指数增长的单子教程中所占的分量更大。我们认为，所有这些实例都是样板代码——#emph[可以避免的]样板代码。也许是因为那些听上去像拉丁语的名字，以及它们令人联想到的最高深的数学，这些琐碎的样板、平凡的定律、普普通通的管道活儿占去了异乎寻常多的注意力。如果能直接思考一个效应做什么，而不是管道怎样工作，岂不令人耳目一新？

自由单子，以及如今的 freer 单子，把我们从样板代码中解放出来，让我们能专注于副作用的本质。它们让我们能为效应编写#emph[定义性解释器]，把这件在程序设计语言研究与实践中屡试不爽的工具带了进来。关于自由单子已有许多出色的解释，分别从幺半群、泛代数和范畴论中汲取洞见。近来流行起来的 freer 单子则带来了一个难题：它处在什么位置？它能让我们更清楚地思考效应吗？它也是自由的吗？如果是，为什么所有那些范畴论的解释都没有预见到它？下面我们来处理这些问题，最后一个除外；对于最后一个问题，我们只能说，据我所知，freer 单子的几次出现，没有一次是经由范畴论而来的。（与范畴论的联系是#emph[事后]才浮现出来的，而且确实被证明富有洞见。）与许多关于自由单子的解释不同，本文走的是通俗路线，依靠具体的例子，而不是抽象代数。（范畴论只在括号中偶尔提及。）

=== 参考文献

#link("https://okmij.org/ftp/Computation/FreeState.hs")[`FreeState.hs`]（6K） \
本文描述的完整代码

#link("https://okmij.org/ftp/Haskell/extensible/")[Freer Monads and Extensible Effects]（已收入本文集）

== 经典的单子

贯穿全文的例子是人们熟悉的 State 单子，它表示访问和更新一份全局可变状态的效应。常见的实现让全局状态贯穿整个程序，并让 `get` 和 `put` 这两个原语取得和替换状态：

```haskell
         newtype State s a = State{unState :: s -> (a,s)}

         get :: State s s
         get = State $ \s -> (s,s)

         put :: s -> State s ()
         put s = State $ \_ -> ((),s)

         runState :: State s a -> s -> (a,s)
         runState = unState
```

操作 `get` 和 `put`（及其隐含的定律）以及解释器 `runState` 是本质的部分；正是它们使 `State` 成为一个可变状态的计算。然而，为了在 Haskell 程序中方便地使用这些操作，我们还需要写出下面这些实例：

```haskell
         instance Functor (State s) where
             fmap f (State m) = State $ \s -> let (v,s') = m s in (f v,s')

         instance Applicative (State s) where
             pure x = State $ \s -> (x,s)
             State f <*> State x =
                 State $ \s -> let (vf,s1) = f s
                                   (vx,s2) = x s1
                               in (vf vx, s2)

         instance Monad (State s) where
             return x = State $ \s -> (x,s)
             State m >>= k = State $ \s -> let (v,s') = m s in unState (k v) s'
```

样板代码很多：`Applicative` 和 `Functor` 虽然可以用 `Monad` 来表达，却仍然必须显式地写出来。事实上，所有这些实例，连 `Monad` 在内，#emph[都是]样板代码。最一般的单子、函子和 applicative 实例可以一劳永逸地定义好，我们再也不必为这些实例及其定律操心。

== 自由单子

自由单子去掉了样板代码。（“自由”一词指的是范畴论中的一种构造：遗忘操作的左伴随。我们用浅白的话说明它的含义。）我们的 `State s` 是函子、applicative，也是单子。我们把后两者忘掉：设想我们删除了含有 `State s` 的 `Applicative` 和 `Monad` 实例的那个文件。结果什么也没有失去：多亏了自由单子的构造，我们仍然可以在程序中方便地使用 `State s`：

```haskell
         data Free f a where
           Pure   :: a -> Free f a
           Impure :: f (Free f a) -> Free f a

         eta :: Functor f => f a -> Free f a
         eta = Impure . fmap Pure
```

这里类型构造子 `f` 必须是函子：也就是说，如果有一个 `f a` 值，又知道如何把任何类型为 `a` 的值变换为类型为 `b` 的值，就应当能得到 `f b` 值。换句话说，`f` 应当支持 `map` 操作。说得更简短些：`f` 必须是类型类 `Functor` 的成员。正如它的类型所示，`eta` 把任意函子 `f` 变成单子 `Free f`。`Free f` 确实是单子（也是函子和 applicative）：

```haskell
         instance Functor f => Functor (Free f) where
           fmap f (Pure x)   = Pure $ f x
           fmap f (Impure m) = Impure $ fmap (fmap f) m

         instance Functor f => Applicative (Free f) where
           pure = Pure
           Pure f <*> m   = fmap f m
           Impure f <*> m = Impure $ fmap (<*> m) f

         instance Functor f => Monad (Free f) where
           return = Pure
           Pure a   >>= k = k a
           Impure m >>= k = Impure (fmap (>>= k) m)
```

对任意函子 `f`，`Free f` 都具有所有这些性质。一旦引入了上面这些实例，我们就再也不必为状态或任何其他效应编写单子实例了。由于自由单子满足所有的——而且仅仅满足所有的——单子、applicative 和函子定律，我们也不必费心去证明单子定律。

回到贯穿全文的例子：回想一下，我们已经忘了 `State s` 是一个单子。现在我们让它重新成为单子，这一次#emph[不]编写任何单子和 applicative 实例。只需写下：

```haskell
         type FState s = Free (State s)
```

然后着手本质的部分：原语 `getF` 和 `putF`（可以复用前面写的 `get` 和 `put`）

```haskell
         getF :: FState s s
         getF = eta get

         putF :: s -> FState s ()
         putF = eta . put
```

以及解释器

```haskell
         runFState :: FState s a -> s -> (a,s)
         runFState (Pure x) s   = (x,s)
         runFState (Impure m) s = let (m',s') = unState m s in runFState m' s'
```

这样就可以编写有状态的计算了，例如：

```haskell
         testState :: FState Int Int
         testState = do
           putF 10
           x <- getF
           return x

         test_run = runFState testState 0
         -- (10,10)
```

再说一遍：要使用状态效应，我们只需要定义 `State s` 及其 `Functor` 实例，编写 `get`、`put` 和解释器 `runFState`。我们处理的是重要的部分，没有被样板实例和样板定律分散注意力。后面我们会看到，连 `Functor (State s)` 实例都是不必要的。

== 有利可图的作弊

仔细看看 `runFState`，会发现它与原来的 `State s` 单子的 bind 操作 `(>>=)` 有很多相似之处。（请读者写一写 `join :: State s (State s a) -> State s a`，会发现更多的相似之处。）我们终究还是得实现并执行某种类似单子 bind 的东西。这听上去像是作弊。首先，这种直觉是对的：范畴论中的许多形式构造看上去确实像作弊。`Free f` 并不会魔法般地把一个带效应的计算 `f a` 与另一个 `a -> f b` 组合起来：它无从知道该怎么做，因为 `f` 是任意的。它只是把所有这些绑定点积攒起来，留给我们在最后一并处理。也就是说，`Free f` 只是把工作从单子的 bind `(>>=)` 挪到了 `runFState`。

不过，`Free f` 并非无用：它自动应用单位律（即 return 与 bind 的定律），并把各个绑定点按线性次序结合起来，让 `runFState` 处理起来更轻松。简而言之，`Free f` 确实替我们打理了那些琐碎之事——这正是我们想要的。

更重要的是，`Free f` 帮助把全部工作挪到解释器中，从而使定义效应更简单，对效应的推理也更简单。`Free f` 让我们能为效应编写定义性解释器。（定义性解释器在程序设计语言领域一直格外富有成果。）我们很快就会看到例子。不仅如此，自由单子还让我们能组合单子，解决了自单子诞生以来就一直困扰它的问题。

== Freer 单子

回想一下，我们忘掉了 `State s` 的 `Monad` 和 `Applicative` 实例，又通过自由单子把它们（或者说它们的替代品）找了回来。自由单子免费给了我们单子和 applicative 实例。其实，我们甚至可以把 `State s` 是函子这一点也忘掉。没有了 `fmap`，自由单子的构造就行不通了。不过，有一种办法可以通过形式上的作弊得到 `fmap`。如果一个结构 `g a` 不支持 `fmap` 操作，我们仍然可以假装它支持：

```haskell
         data Lan g a where
           Lan :: g x -> (x -> a) -> Lan g a

         instance Functor (Lan g) where
           fmap f (Lan gx h) = Lan gx (f . h)

         lan :: g a -> Lan g a
         lan ga = Lan ga id
```

（从技术上说，`Lan` 是左 Kan 扩张的一个实例。）`Lan g a` 保存着 `fmap` 的参数，却并不真的做任何映射。尽管如此，它具有可映射结构的外表，给出了所需的 `Functor` 实例和 `fmap`。因此，`Free (Lan g)` 是一个单子。我们成功地把一个没有任何特殊性质的 `g a` 变成了单子，我们称之为 #emph[freer] 单子。Haskell Symposium 2015 的论文描述了一个最优的、可扩展的版本。对我们这里来说，下面这个去掉了语法糖的 `Free (Lan g)` 就够了：

```haskell
         data FFree g a where
           FPure   :: a -> FFree g a
           FImpure :: g x -> (x -> FFree g a) -> FFree g a
```

与 `Free f` 不同，类型构造子 `g :: * -> *` 不必是函子；它可以是任何东西。然而 `FFree g` 一定是函子、applicative 和单子：`FFree g` 从其构造上就是单子。

```haskell
         instance Functor (FFree g) where
           fmap f (FPure x)     = FPure (f x)
           fmap f (FImpure u q) = FImpure u (fmap f . q)

         instance Applicative (FFree g) where
           pure = FPure
           FPure f     <*> x = fmap f x
           FImpure u q <*> x = FImpure u ((<*> x) . q)

         instance Monad (FFree g) where
           return = FPure
           FPure x      >>= k = k x
           FImpure u k' >>= k = FImpure u (k' >>> k)
```

其中

```haskell
         (>>>) :: Monad m => (a -> m b) -> (b -> m c) -> (a -> m c)
         f >>> g = (>>= g) . f
```

是带副作用的函数的复合（Kleisli 复合）。（单子定律成立这一点，最好从范畴论的角度来看，即从 `FFree g = Free (Lan f)` 这一事实来看。范畴论在这里真正大放异彩：它给出一般的定理，适用于非常多的具体情形。）任何结构 `g a`，不管它是什么，都可以变成单子：

```haskell
         etaF :: g a -> FFree g a
         etaF fa = FImpure fa FPure
```

与自由单子的 `eta` 相比，`etaF` 没有 `Functor` 约束，也不用 `fmap`，这是效率提高的标志。

要让我们的 `State s` 成为单子，再也不必编写任何实例，连 `Functor` 都不必。只需写下：

```haskell
         type FFState s = FFree (State s)
```

定义原语

```haskell
         getFF :: FFState s s
         getFF = etaF get

         putFF :: s -> FFState s ()
         putFF = etaF . put
```

并编写解释器

```haskell
         runFFState :: FFState s a -> s -> (a,s)
         runFFState (FPure x) s     = (x,s)
         runFFState (FImpure m q) s = let (x,s') = unState m s in runFFState (q x) s'
```

要编写带状态效应的程序（例如 `testState`），我们需要做的就是这些。

“形式上的作弊”，即把工作从单子的 bind 挪到解释器 `runFFState`，现在变得更清楚了。一个典型的计算，例如 `testState`，去掉语法糖之后是这个样子：

```haskell
         ((FImpure (put 10) Pure) >>= \_ -> getF) >>= \x -> return x
```

其一般形状为

```haskell
         (((FImpure eff k1) >>= k2) >>= ...) >>= kn
```

其中 `eff` 标明要执行的效应，`k1`、……、`kn` 是后续的计算。`FFree g` 的 bind 操作把上式变成

```haskell
         FImpure eff (k1 >>> k2 >>> ... >>> kn)
```

再交给 `runFFState`，由它处理 `eff`，然后继续执行后续计算。因此，`FFree g` 把所有效应的后续 `k1`、……、`kn` 收集成一种异构列表，`(>>>)` 扮演列表构造子的角色。（这让人想起自由单子与自由幺半群——即序列——之间的联系。）把 `k1 >>> k2 >>> ... >>> kn` 看作列表，不只是好玩而已。Haskell 2015 的论文真正把 `k1 >>> k2 >>> ... >>> kn` 当作一个异构数据结构，即一个高效的队列来处理，从而显著地提高了 freer 单子的性能。

回头看我们的 `State s` 例子，可以看到，我们不仅可以忘掉 `return` 和 `bind`，还可以忘掉 `fmap` 操作，仍能以 `FFree (State s)` 的形式找回状态单子。`FFree g` 也是自由的（在范畴论／泛代数的意义上），它能通过形式上的作弊找回被遗忘的性质，如 `fmap` 或 `bind`。与 `Free f` 相比，freer 单子能忘掉更多，因而样板代码更少。其结果是效率更高。换一种说法，我们从一开始就不必编写任何基本的单子和函子操作与实例了。freer 单子免费给了我们这些东西。

== 效应的定义性解释器

`FFree g` 对任何 `g` 都是单子。本节就来好好利用 freer 单子的这一性质。我们对状态效应的实现原本分散在操作 `put`、`get` 和解释器 `runFFState` 中。现在我们把整个实现集中到一处，即解释器中：

```haskell
         data StateEff s x where
           Get :: StateEff s s
           Put :: s -> StateEff s ()

         type EffState s = FFree (StateEff s)
```

`StateEff s x` 为状态效应的操作命名，并规定它们的类型：可以称之为效应签名。它不是函子，也没有什么特殊性质。尽管如此，`FFree (StateEff s)` 是一个单子。原语 `getEff` 和 `putEff`：

```haskell
         getEff:: EffState s s
         getEff = etaF Get

         putEff:: s -> EffState s ()
         putEff = etaF . Put
```

不再访问或更新全局状态；事实上，它们什么也不做。它们只是请求它们#emph[想要]做的事：以某种方式 `Get` 当前状态，或者更新它。满足这些请求是解释器的工作：

```haskell
         runEffState :: EffState s a -> s -> (a,s)
         runEffState (FPure x) s     = (x,s)
         runEffState (FImpure m q) s =
           let (x,s') = unEffState m s in runEffState (q x) s'

         unEffState :: StateEff s a -> (s -> (a,s))
         unEffState Get s     = (s,s)
         unEffState (Put s) _ = ((),s)
```

由于效应的全部实现都在解释器中，它就成了定义性解释器。它赋予状态以及访问和更新状态的操作以意义。实现集中在一处，就很容易看清并推理发生了什么。修改实现也很容易：用另一个解释器运行同一个带效应的程序——例如，借助一个全局引用单元来实现状态的解释器，或者把状态实现为与一个专用进程交换消息的解释器。这里没有演示的是定义效应之间的交互有多容易，Haskell Symposium 2013 和 2015 的论文及附带的代码对此有描述。

=== 参考文献

Heinrich Apfelmus: The Operational Monad Tutorial \
#link("http://themonadreader.files.wordpress.com/2010/01/issue15.pdf") \
我们刚才描述的定义性效应解释器，就是 Heinrich Apfelmus 的 Operational 单子。我们的解释补充了经由自由单子的推导，从而得到单子定律的简单证明。与 Operational 的主要区别在于可扩展性，因而能够组合单子，这在 Haskell 2015 的论文中有介绍。

== 性能

自由单子和 freer 单子的所有这些好处，是否要以性能为代价？对于到目前为止描述的最简单的自由单子和 freer 单子来说：是的，性能会受损。

应当记住，性能并不总是重要的：我们每天成功打交道的软件，有很大一部分是用 Python、Perl 或 Ruby 写的，而它们可算不上速度之王。

提高自由单子的性能，是 Haskell 2015 论文的主旨；另见（Jaskelioff 和 Rivas，ICFP 2015）中密切相关、但不可扩展的方法。优化后的 freer 单子对带多种效应的程序有良好的性能，在速度和内存节省上都超过了单子变换器。即使只有一种效应，特别是 State（GHC 对它优化得很好），自由单子也能与原生的状态单子不相上下，见（Wu 和 Schrijvers，MPC 2015）。

== 结论

自由单子和 freer 单子改变了我们看待单子的方式。单子实例和三条定律如今显得是乏味的管道活儿，就像水槽一样，不值得为之写一份教程。从这个角度看，关于 `Applicative` 是否应是 `Monad` 的超类的争论似乎离题了：我们根本就不该编写任何 `Monad` 实例。摆脱了单子实例和平凡定律的干扰，我们就能专注于效应。仔细想想，freer 单子把我们从单子中解放了出来。
