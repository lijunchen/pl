#import "../common.typ": *

= 可扩展效应：理解、实现与使用——一份教程 <oleg-extensible-tutorial>

#note[原文：#link("https://okmij.org/ftp/Haskell/extensible/tutorial.html")[Extensible Effects: understanding them, implementing them, using them. A Tutorial]，作者最后更新于 2017 年 12 月 11 日。原页面目录中的“事务内存”“Gloss 游戏”“概率单子”“通过控制日志实现模块化回滚”几项尚未写成；“迭代器：增量输入处理”一项链接到 #link("https://okmij.org/ftp/Haskell/Iteratee/")[Iteratee] 页面。]

#note[相关文章：本文集所收的《产生效应》《可扩展效应：单子变换器的替代方案》《不用单子的效应：非确定性——回到元语言》《自由单子与 freer 单子：把单子收回柜子里》。]

#emph[效应]是副作用的一种模型：把副作用看作程序与 handler 之间的交互，handler 掌管资源，接收程序的请求并据此行动。有了效应，就能在纯计算中表示副作用。哪些副作用可能发生，哪些不可能，交代得明明白白；处理是局部的，交互与封装都受到控制，推理起来也简便。因此，即使在本来就能产生副作用的不纯语言中，效应也很有用。

Haskell 和 Scala 中有好几种效应的实现。Idris 原生支持效应，OCaml 也即将支持。效应是 PureScript 的标志性特性。最后，Eff 语言就建立在代数效应和局部的效应处理之上。效应天生就可以扩展，因此很容易把各自独立开发的带效应组件，组合在同一个程序中。狭义上，#emph[可扩展效应]（extensible-effects）指的是一种特定的实现方法，常用于 Haskell、Scala，甚至 Coq。

本教程先用简单易懂的玩具实现，讲解可扩展效应背后的思想；然后用真实的、经过优化的实现，由浅入深地通过例子，体验怎样定义和处理各种效应。

本教程曾在函数式程序设计商业用户（CUFP）会议（隶属于 ICFP）上讲授：2016 年 9 月 22 日在日本奈良，2017 年 9 月 7 日在英国牛津。

== 目标

本教程会提醒你一件你已经知道的事：效应来自交互。我们会把这一直觉发展成实用的方法，即一个库，用来高效地编写带效应的程序。我们将定义效应（交互协议），处理它们，并控制它们的作用域和相互作用。

希望学完之后，你不再把效应看作“把一个 State 提升穿过一个 Error”，甚至不再看作单子，而是看作与上下文交互的协议。（当然，我们会遇到单子，就像会遇到加法一样，而加法要有意思得多。）

为了具体，本教程使用 Haskell。教程部分力求使用 Haskell 的一个简单子集，它可以很容易地映射到 Scala 或 OCaml 等其他函数式语言。最后，你应该能用自己喜欢的语言编写自己的效应库。

本教程是互动式的，要在听众的积极参与下逐个解决问题。参与者如果有一台装了 GHC 的笔记本电脑，会很有帮助。除了标准库之外，不需要任何库和包。

== 亲自重新发现可扩展效应

=== 把效应当作交互是什么意思，又怎样这样编程

效应即交互，这个关键的思想我们早就很熟悉。每当程序要读文件、写终端、获取当前时间，总之要产生任何值得注意的效应时，它就去请求操作系统内核。它通过系统调用向内核发送一个请求，描述所需的效应及其参数。收到请求后，内核检查并执行它，同时挂起程序。所请求的动作完成后，程序恢复执行，并收到结果。（未必一定恢复，想想 `exit`；也可能恢复两次，想想 `fork`。）代数效应、可扩展效应等的洞见在于，程序内部的操作也可以理解为请求与响应的往来，双方是表达式和它的上下文中的请求 handler。这到底是什么意思，我们来看一看。

先看一个简单的语言，它有整数字面量、加法，以及从上下文获取一个整数的操作（想想读取一个配置参数）。语言的规约可以用 Haskell 写成

```haskell
         class ReaderLang d where
           int :: Int -> d
           add :: d -> d -> d
           ask :: d
```

它有两种读法。首先，可以把类 `ReaderLang` 看作这门语言的上下文无关文法，把 `d` 读作表达式的非终结符，把 `int`、`add`、`ask` 读作文法的终结符。下面是 `ReaderLang` 的一个示例表达式（附上名字 `rlExp` 以便引用）。

```haskell
         rlExp = add ask (add ask (int 1))
```

也可以把类 `ReaderLang` 看作确定语言表达式含义的蓝图：`int` 说明整数字面量的含义，`add` 说明怎样由两个参数表达式的含义得到加法的指称。类型变量 `d` 是语义域，尚待指定。

要解释 `rlExp`，我们必须选定语义域。有许多选择，例如 `Int->Int` 函数。我们提倡一种强大的域构造，见 Robert（Corky）Cartwright 和 Matthias Felleisen 1994 年的论文“Extensible Denotational Language Specifications”（下文简称 EDLS）。可惜这篇论文鲜为人知，它对这一构造的阐述清晰而深刻。下面是几段令人难忘的引文：

#quote(block: true)[
“这种模式的关键，是区分完整的程序与嵌套的程序片段。完整的程序是主体，它与外部世界（例如文件系统）交互，并影响全局资源（例如存储）。中央权威管理这些资源。程序片段的含义是一个#emph[计算]，它可以是一个#emph[值]，也可以是一个#emph[效应]。如果是#emph[效应]，就把它传播到中央权威。传播过程给效应包添加一个函数，使中央权威能够恢复挂起的计算。我们把效应包的这个成分称为#emph[句柄]，因为它提供了通往包的发源地的途径。

“中央权威通过函数 `admin` 实现。它执行效应所规定的#emph[动作]。动作可以修改资源，可以只检查资源而不改变它们，也可以干脆中止程序。动作执行完毕后，管理者取出效应的#emph[句柄]部分，必要时调用它，由句柄来执行余下的计算。因此，在顶层，句柄大致就是常规的 continuation。

“最容易理解效应的办法，是把它看作交互，一方是子表达式，另一方是管理程序全局资源的中央权威。这类资源有存储、堆、文件系统、存放程序最终结果的地方，以及其他输入／输出通道。给定管理者，就可以把效应看作发给中央权威的一条消息，外加足以恢复挂起的计算的信息。”
]

这篇论文有时读起来，就像给指称语义学家开的操作系统课。论文接着按照引文的思路，建立了严格的指称语义（见 EDLS 第 7 页）。我们用 Haskell 把它重写出来。

再说一遍，“程序片段的含义是一个#emph[计算]，它可以是一个#emph[值]，也可以是一个#emph[效应]……可以把效应看作发给中央权威的一条消息，外加足以恢复挂起的计算的信息。”用 Haskell 来写就是：

```haskell
         data CRead = CRVal Int | Get0 (Int -> CRead)
```

一个（没有效应的）程序片段的含义是一个#emph[值]，由变体 `CRVal` 表示（在我们这个简单的语言中，所有值都是整数）。如果片段向上下文（“权威”）索取隐式的整数，它的含义就是#emph[效应] `Get0`。请求中包含“返回地址”，即收到中央权威的响应之后要作的计算（它是响应值的函数）。因此，整个 `CRead` 数据类型旨在表达我们语言片段的含义。换句话说，`CRead` 应当是 `ReaderLang` 的一个实例：

```haskell
         instance ReaderLang CRead where
           int n = CRVal n
           ask   = Get0 CRVal       -- 或者，eta 展开后：Get0 (\x -> CRVal x)

           add (CRVal x) (CRVal y)  = CRVal (x+y)
           add (Get0 k)   y         = Get0 (\x -> add (k x) y)
           add x         (Get0 k)   = Get0 (\y -> add x (k y))
```

整数字面量 `int n` 的含义就是 `n`。`ask` 是一个请求，恢复之后立即返回所请求的值。二元操作 `add` 组合两个操作数的含义：如果两者的含义都是值，加法的含义就是它们的和。如果第一个参数是请求 `Get0 k`，即可能要与上下文交互之后才产生整数，就必须等到交互结束。我们转发这个请求，把回复传给参数表达式的剩余部分 `k`，再对它作 `add`。实际上，子表达式发出的请求会“冒泡上升”，正如 EDLS 第 8 页所说。

不难算出，示例表达式 `rlExp` 的含义是一个 `Get0` 效应。这没什么用处，我们甚至无法把这个指称打印出来。（为什么？）`rlExp` 没有“有用的”结果，这并不奇怪，因为它不是完整的程序：我们还没有写出“权威”，来接收并满足 `Get0` 请求。EDLS 在第 11 页概述了这个权威，称之为 `admin`。用 Haskell 写出来就是：

```haskell
         runReader0 :: Int -> CRead -> Int
         runReader0 e (CRVal x)  = x
         runReader0 e (Get0 k)   = runReader0 e $ k e
```

权威 `runReader0` 接受一个整数 `e`（“所管理的资源”，即要提供的隐式整数）和要管理的计算。如果计算的含义是（整数）值，就没有请求需要满足。如果计算索取整数，就把 `e` 传给它，再处理剩余部分（它可能发送更多的请求）。

现在，只要给定某个 `e`，就能确定 `rlExp` 在 `runReader0` 的上下文中（在它的权威之下）是什么含义。操作系统进程的含义取决于上下文（文件系统的内容等），带效应的表达式也是如此。结果写在注释中。

```haskell
         runReader0 2 rlExp
         -- 5
```

==== 版本

当前版本为 2016 年 9 月。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/Tutorial1.hs")[`Tutorial1.hs`]（3K） \
完整的源代码

Robert Cartwright, Matthias Felleisen: Extensible Denotational Language Specifications \
Symposium on Theoretical Aspects of Computer Software, 1994. LNCS 789, pp. 244-272. \
#link("http://citeseerx.ist.psu.edu/viewdoc/summary?doi=10.1.1.25.5941")

=== 推广：任意的效应，任意的解释器

效应已经建模为表达式与请求 handler（解释器）之间的一问一答。现在来推广，从索取整数的 `Get0` 请求，推广到返回类型任意的任意效应。

Cartwright 和 Felleisen 的 EDLS 论文其实已经给出了一般的解法（在第 7 页）。思想仍然相同：“程序片段的含义是一个#emph[计算]，它可以是一个#emph[值]，也可以是一个#emph[效应]……可以把效应看作发给中央权威的一条消息，外加足以恢复挂起的计算的信息。”现在要强调的是，不同的计算可以有不同类型的值；不同的效应携带不同的消息，每种消息有自己的响应类型。上一节的 `CRead` 数据类型也就相应地推广为：

```haskell
         data Comp req a where
           Val :: a   -> Comp req a
           E   :: req x -> (x -> Comp req a) -> Comp req a
```

（这个数据类型声明用的是新式的 GADT 语法，尽管它不是 GADT。它是一个存在类型，用新语法写起来更清楚：见下文。）和前面的 `CRead` 一样，数据类型 `Comp` 把计算的含义表达为一个值 `Val x` 或一个效应 `E req k`。`Comp` 首先以值的类型 `a` 为参数，然后以请求消息的类型 `req` 为参数。一个请求消息类型定义了一组（一般是好几个）请求消息，每个消息有自己的响应类型。例如，一个假想的请求类型 `ReqIO` 可以包含响应类型为 `Char` 的消息 `GetChar`，以及响应类型为 `()` 的消息 `PutChar`；后者有一个载荷：要打印的字符。这样的 `ReqIO` 类型在 Haskell 中写成一个 GADT（GADT 正是为表达 API 接口而设计的）：

```haskell
         data ReqIO x where
           GetChar :: ReqIO Char
           PutChar :: Char -> ReqIO ()
```

因此，像 `ReqIO` 这样的请求消息类型严格来说并不是一个类型：它是一个类型构造子（用 Haskell 的话说，kind 为 `* -> *`）。计算类型 `Comp` 以这个构造子为参数。在效应指称 `E r k :: Comp req a` 中，类型为 `req x` 的请求 `r` 与恢复 `k:: x -> Comp req a` 自然必须在响应类型 `x` 上一致，而 `x` 随 `r` 而变。可以说这是双方私下的约定：计算的类型中不必提到 `x`（因此一个 `Comp ReqIO Int` 表达式既可以发出 `GetChar` 请求，也可以发出 `PutChar` 请求）。所以，`x` 是一个私有的#emph[存在]类型。（EDLS 中的指称构造是无类型的；我们在 Haskell 中给它加上了类型。）

一般的 `Comp` 数据类型描述前面 `ReaderLang` 表达式的含义，与量身定做的 `CRead` 一样好。首先定义 `ReaderLang` 的请求类型，它只有一个消息 `GetI`，用于索取隐式整数：

```haskell
         data GetI x where
           GetI :: GetI Int
```

（按 Haskell 的惯例，消息 `GetI` 和请求类型 `GetI` 的拼写相同，尽管它们是不同的东西。根据上下文——项还是类型——可以分辨哪个是哪个。）现在 `ReaderLang` 表达式的含义可以用 `Comp GetI Int` 来表述：

```haskell
         instance ReaderLang (Comp GetI Int) where
           int n = Val n
           ask   = E GetI Val

           add (Val x) (Val y)  = Val (x+y)
           add (E r k)   y      = E r (\x -> add (k x) y)
           add x       (E r k)  = E r (\y -> add x (k y))
```

这不足为奇，因为 `Comp GetI Int` 与上一节的 `CRead` 数据类型同构。

我们还想进一步推广，让语言不止有整数类型，也不止有加法操作。在给 `ReaderLang` 扩展比如减法、布尔值和比较之前，我们先仔细看看 `add` 的含义，再列一次如下：

```haskell
         add (Val x) (Val y)  = Val (x+y)
         add (E r k)   y      = E r (\x -> add (k x) y)
         add x       (E r k)  = E r (\y -> add x (k y))
```

定义中的三种情形，只有第一种真正求和，另外两种都是传播效应的样板代码，迫切需要提取出来。事实上，EDLS（第 7 页）以“handler”之名把它提取了出来。我们给这个函数一个更常规的名字：

```haskell
         bind :: Comp req a -> (a -> Comp req b) -> Comp req b
         bind (Val x) f = f x
         bind (E r k) f = E r (\x -> bind (k x) f)
```

（为了更清楚地看出与 EDLS 的对应，请记住，EDLS 中称为 `inV` 的东西，我们写作 `Val`：把值包含/收缩到 `Comp` 域中。）把效应传播提取出来之后，`add` 就成了这样

```haskell
         add e1 e2 = bind e1 $ \x ->
                     bind e2 $ \y ->
                     Val (x+y)
```

也许有人会问，既然直接用 `bind` 就能实现加法以及带效应表达式上的任何其他操作，何必还要专门定义 `add`？（其实，使用 `ReaderLang` 这样的代数规约仍然大有理由：`add` 的语义还有一些有趣而有用的定义方式，无法用 `bind` 来表达。不过那是另一个话题了。）下面我们将直接使用 `bind`。

趁着推广的劲头，我们让 `GetI` 不只是索取整数，而是索取任意类型的值。新的请求类型 `Get` 以所索取的值的类型 `e` 为参数：

```haskell
         data Get e x where
           Get :: Get e e
```

这样就能更一般地重新定义 `ask`：

```haskell
         ask :: Comp (Get e) e
         ask = E Get Val
```

它仍然是向上下文索取一个隐式值的请求，只是这个值不再限于整数。操作 `bind` 已经以一般形式定义好了，适用于任何请求 `req`。旧的例子 `rlExp` 索取两个整数，计算两者之和再加一，现在可以重写为 `rlExp2`：

```haskell
         rlExp2 :: Comp (Get Int) Int
         rlExp2 =
           bind ask $ \x ->
           bind ask $ \y ->
           Val (x + y + 1)
```

既然引入了 `bind`，索性把话挑明，把 `bind` 改成它在 Haskell 中通常的名字 `>>=`（同时把 `Val` 改名为 `return`）。于是就可以使用方便的 do 记法：

```haskell
         rlExp2 :: Comp (Get Int) Int
         rlExp2 = do
           x <- ask
           y <- ask
           return (x + y + 1)
```

这种改名预设了 `Comp req` 是一个单子：

```haskell
         instance Monad (Comp req) where
           return = Val
           (>>=)  = bind
```

（所需的 `Functor` 和 `Applicative` 实例留作练习。）`Comp req` 确实是一个单子——一个 free(r) 单子。现在我们可以方便地用有效应的表达式编程，使用任何需要的操作，并重用已经写好的表达式：

```haskell
         rlExp3 :: Comp (Get Int) Int
         rlExp3 = do
           x <- rlExp2
           y <- ask
           return (x * y - 1)

         rlExp4 :: Comp (Get Int) Bool
         rlExp4 = do
           x <- rlExp3
           y <- ask
           return (x > y)
```

交互的另一方，即请求 handler，也有推广的余地。上一节的 `Get0` 请求 handler `runReader0` 现在写成

```haskell
         runReader :: e -> Comp (Get e) a -> a
         runReader e (Val x)   = x
         runReader e (E Get k) = runReader e $ k e

         _ = runReader 2 rlExp2 :: Int
         -- 5
```

代码是一样的（除了把 `Get0` 换成 `Get`）。类型签名更一般：所索取的值和计算的返回值都不限于整数。新的 `runReader` 可以处理 `rlExp2`，也可以处理 `rlExp3` 和 `rlExp4`（后者产生一个布尔值）：

```haskell
         _ = runReader 2 rlExp3 :: Int
         -- 9

         _ = runReader 2 rlExp4
         -- True
```

下一步的推广也许有些出人意料，特别是对习惯了单子观点的人来说，因为“运行”单子的方式通常只有一种。从 EDLS（以及可扩展效应等后继者）的立场看，带效应的表达式并不“做”任何事，只是请求去做；真正动手的是请求 handler。而请求一般不止有一种解释。解释器 `runReader e` 对每个 `Get` 请求都给出相同的回复 `e`，这就实现了所谓的“环境”效应，或称“reader”效应。`Get` 请求也可以用别的方式处理，例如：

```haskell
         feedAll :: [e] -> Comp (Get e) a -> Maybe a
         feedAll _ (Val a) = Just a
         feedAll []   _    = Nothing
         feedAll (h : t) (E Get k)   = feedAll t (k h)
```

“所管理的资源”现在是由值组成的列表。每当计算索取一个值，就从列表中给出下一个。很可能程序还没有停止索取，列表就已经用完了。因此 `feedAll` 是部分的，遇到这种情况就返回 `Nothing`。前面的表达式 `rlExp3` 用 `feedAll` 来解释，就有了不同的含义：

```haskell
         _ = feedAll [2,3,4] rlExp3 :: Maybe Int
         -- Just 23
```

在这种解释下，`Get` 效应就像 C 中的 `getchar`；因此可以把 `ask` 看作一个原始的语法分析器。后面我们确实会用 `ask` 写出真正的语法分析器。

为了巩固所学并展示这种方法的一般性，我们再定义一个效应。`Get` 是向上下文索取一个值，现在我们要告诉上下文一个值（例如为了记录它），这个值成为效应消息的载荷。形式上，请求消息及其类型定义为：

```haskell
         data Put o x where
           Put :: o -> Put o ()
```

辅助函数：

```haskell
         tell :: o -> Comp (Put o) ()
         tell x = send (Put x)
```

用来方便使用 `Put`，而有了下面的 `send`，辅助函数写起来也更容易：

```haskell
         send :: req x -> Comp req x
         send req = E req return
```

可见，要引入新效应，只需声明请求类型（还可以定义 `tell` 这样的辅助函数）。马上就可以使用它，例如作简单的日志记录：

```haskell
         wrExp :: Show a => Comp (Put String) a -> Comp (Put String) ()
         wrExp m = do
           tell "about to do m"
           x <- m
           tell (show x)
           tell "end"
```

可以这样解释 `Put`：把告知的值都记下来，等到表达式再没有什么要告知，就把它们作为列表返回：

```haskell
         runWriter :: Comp (Put o) x -> ([o],x)
         runWriter (Val x) = ([],x)
         runWriter (E (Put x) k) =
           let (l,v) = runWriter (k ()) in
           (x:l,v)
```

在这种解释下，日志记录的例子产生的结果如下面的注释所示：

```haskell
         _ = runWriter (wrExp (return 1))
         -- (["about to do m","1","end"],())
```

小测验：你还能写出哪些 `Put` 解释器？

总之，我们把“效应即交互”的直觉付诸实践，得到了一个框架，可以定义、使用和处理任意的效应。我们也看到了它与 free(r) 单子的联系。接下来学习怎样组合效应。

==== 版本

当前版本为 2016 年 9 月。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/Tutorial2.hs")[`Tutorial2.hs`]（6K） \
教程的源代码

#link("https://okmij.org/ftp/Computation/free-monad.html")[Free and Freer monads]（已收入本文集的《自由单子与 freer 单子：把单子收回柜子里》）

=== 可扩展性

可扩展性的理想，是能轻松地把各自独立开发的带效应组件，组合在同一个程序中。这一点也不容易。例如，人们谈到效应时常常谈到单子，可是单子帮不上忙，因为它们不能复合（这一点人们从一开始就很清楚）。我们将看到，可扩展效应怎样使组合成为可能。具体地说，我们要把前面定义的 `Get` 和 `Put` 效应组合起来，先分别处理它们，再一起处理，从而实现可变状态。

前面写过带 `Get` 效应的程序 `rlExp3`，它向上下文索取（在那里动态绑定的）整数，再用它计算。后来又写了 `tell` 函数，它把字符串告诉上下文，例如用来记日志。现在试着在同一个程序中同时使用两者，记录 `rlExp3` 的开始和结束：

```haskell
         rwExp' = do
           tell "begin"
           x <- rlExp3
           tell "end"
           return x
```

行不通，对吧？类型检查器在 `x <- rlExp3` 这一行报错：

```
         Couldn't match type `Get b' with `Put [Char]'
           Expected type: Comp (Put [Char]) b
             Actual type: Comp (Get b) b
```

错误消息很好地解释了问题。类型 `Comp req a` 表示带有一个效应 `req` 的计算，而这里我们有两个，`Get` 和 `Put`。

下面这个变体

```haskell
         rxExp' x = if x then rlExp3 else (do {tell "1"; return (0::Int)})
```

有完全相同的错误，问题却更容易看清。这里也想产生两种效应：如果 `x` 为真，就向上下文发送 `Get` 请求；否则发送 `Put` 请求。在进程演算中，这种由进程自己决定的 IO 行为称为“内部选择”。如果进程 `p1` 发送消息 `m1`，进程 `p2` 发送 `m2`，那么一个自行决定接下来像 `p1` 还是像 `p2` 那样行动的进程，就可能发送 `m1` 或 `m2`。我们要找的正是这个：如果程序可能产生效应 `r1` 或效应 `r2`，它的效应就是 `r1` 与 `r2` 的“并”，即和。于是我们终究可以把 `rxExp'` 和 `rwExp'` 表示为 `Comp req Int` 计算，其中 `req` 是 `Sum (Get Int) (Put String)`。这里 `Sum` 定义为

```haskell
         data Sum r1 r2 x where
           L :: r1 x -> Sum r1 r2 x
           R :: r2 x -> Sum r1 r2 x
```

它就像 `Either`，只不过应用于 `* -> *` 构造子。（顺便说一句，EDLS 论文也说过，效应消息携带可能动作的一个并。）为了方便，我们引入下面的辅助函数，它们把一个有效应的计算重新标记为具有并效应：

```haskell
         injL :: Comp r1 x -> Comp (Sum r1 r2) x
         injL (Val x)  = Val x
         injL (E r k)  = E (L r) (injL . k)

         injR :: Comp r2 x -> Comp (Sum r1 r2) x
         injR (Val x)  = Val x
         injR (E r k)  = E (R r) (injR . k)
```

现在我们可以在同一个程序中组合 `rlExp3` 和 `tell` 了，类型如下所示。

```haskell
         rxExp :: Bool -> Comp (Sum (Get Int) (Put [Char])) Int
         rxExp x = if x then injL rlExp3 else (injR (do {tell "1"; return (0::Int)}))

         rwExp :: Comp (Sum (Get Int) (Put [Char])) Int
         rwExp = do
           injR $ tell "begin"
           x <- injL $ rlExp3
           injR $ tell "end"
           return x
```

不过，记法太繁重了。在改进它之前，先看看怎样处理这些“并”效应。普通的并 `Either t1 t2`，它的值要么是类型 `t1` 的值，要么是类型 `t2` 的值（带有适当的标记），不会两者都是。`Sum r1 r2` 效应也是如此。记住这一点，我们把前面一节的 `runReader` handler 重写为：

```haskell
         runReaderL :: e -> Comp (Sum (Get e) r2) a -> Comp r2 a
         runReaderL e (Val x)   = return x
         runReaderL e (E (L Get) k) = runReaderL e $ k e
         runReaderL e (E (R r) k)   = E r (\x -> runReaderL e (k x))
```

如果计算有一个效应，而那个效应确实是 `Get` 请求，`runReaderL` 就回复它。其他请求则任其传播（就像在 `bind` 中那样）。现在每个 handler 都会有一行像 `runReaderL` 的最后一行那样的代码，用来传播它不处理的请求。看看 `runReaderL` 的实际效果：

```haskell
         :type runReaderL 2 rwExp
         runReaderL 2 rwExp :: Comp (Put [Char]) Int
```

回想一下，`rwExp` 是一个具有并效应的表达式。经过 `runReaderL` 之后，并中的 `Get` 部分已经处理掉了：它不再出现在 `runReaderL 2 rwExp` 的类型中。`Put` 效应仍然存在，可以由上一节的 `runWriter` 来处理。把它也应用上，就能看到混合效应表达式 `rwExp` 的结果：

```haskell
         _ = (runWriter . runReaderL 2) $ rwExp
         -- (["begin","end"],9)
```

一个接一个地应用 handler，也就是名副其实地复合它们。可见，带不同效应的表达式可以组合在同一个程序中，handler 也可以复合起来，处理这种带混合效应的表达式。

不过有一个问题：每次组合带效应的表达式，都要显式地使用 `injR` 和 `injL`，这不切实际。必须找到不那么繁琐的办法来构建效应的并。有什么建议吗？

来设想一个最方便的接口，而且在 Haskell 中不必施展太多魔法就能实现。

```haskell
         type Union (r :: [* -> *]) a
         class Member (t :: k) (r :: [k])

         inj    :: Member t r => t v -> Union r v
         prj    :: Member t r => Union r v -> Maybe (t v)

         decomp :: Union (t:r) v -> Either (Union r v) (t v)
```

类型 `Union` 就像有多个加项的 `Sum`：旧的 `Sum r1 r2 a` 现在写成 `Union '[t1,t2] a`，其中 `'[t1,t2]` 是一个类型层面的列表。类型层面的列表记法使类型序列更容易书写和阅读。谓词 `Member req reqs`（一个类型类约束）断言请求类型 `req` 必须出现在序列 `reqs` 中的#emph[某处]（确切位置无关紧要）。注入和投影函数 `inj` 和 `prj` 用 `Member` 写成，因此把一个表达式可能的效应的集合真正当作一个#emph[集合]。函数 `inj` 表明，可能的效应 `t` 就是实际正在执行的那个。对偶的 `prj` 检查 `t`（按照 `r`，它是可能的效应之一）是否就是实际正在发送的请求。为了 handler 的需要（handler 的结果类型应当表明，处理过的效应类型不再出现在可能的效应之中），还要引入 `decomp`：并的正交分解。可能是 `t` 的请求要么确实是 `t`，要么不是。在后一种情况下，它显然不再是并 `r` 的成员。可惜，与 `inj` 和 `prj` 不同，`decomp` 确实把并的成分当作一个有序的类型序列，而不是无序的集合。要是有带闭包语义的局部实例之类的东西可用，就不必给效应类型强加多余的顺序了。

一般的开放并接口把前面的 `injL` 和 `injL`#footnote[译注　原文如此，应为 `injL` 和 `injR`。]推广为统一的

```haskell
         injC :: Member req r => Comp req x -> Comp (Union r) x
         injC (Val x)  = Val x
         injC (E r k)  = E (inj r) (injC . k)
```

有了它，给定的效应 `req` 应当怎样、按什么顺序出现在更大的并中，就不必我们操心了。于是 `rwExp` 可以简单地重写为

```haskell
         rwExpC = do
           injC $ tell "begin"
           x <- injC $ rlExp3
           injC $ tell "end"
           return (x::Int)
```

推断出的类型

```haskell
         :type rwExpC
         rwExpC :: (OpenUnion52.FindElem (Get Int) r,
                    OpenUnion52.FindElem (Put [Char]) r) =>
              Comp (Union r) Int
```

说明表达式 `rwExpC` 可能具有 `Get Int` 效应和 `Put String` 效应。组合带效应的表达式已经成了机械的事，加上 `injC` 就行。索性把 `injC` 直接加到原始的效应表达式 `ask` 和 `tell` 上，让它们不费周折就能组合。实际使用的可扩展效应库正是这样做的。

前面已经暗示过，handler 用 `decomp` 来检查，计算所索取的东西自己能不能处理：

```haskell
         runReaderC :: e -> Comp (Union (Get e ': r)) a -> Comp (Union r) a
         runReaderC e (Val x)   = return x
         runReaderC e (E u k)   = case decomp u of
           Right Get -> runReaderC e $ k e
           Left  u   -> E u (\x -> runReaderC e (k x))
```

就 `runReaderC` 而言，如果请求确实是 `Get`，就回答它；否则就向上传播。`runReaderC` 的结果仍是有效应的表达式，但肯定不再包含 `Get` 效应：它已经处理掉了。把 `runReaderC` 应用于前面的例子 `rwExpC`，确实显示 `Get` 已经处理，`Put` 仍有待处理：

```haskell
         wExpC = runReaderC (2::Int) rwExpC
         -- wExpC :: OpenUnion52.FindElem (Put [Char]) r => Comp (Union r) Int
```

`Put` 的 handler 与之类似，依赖于 `decomp`，并有一个子句用来传播所有其他效应（如果有的话）：

```haskell
         runWriterC :: Comp (Union (Put o ': r)) a -> Comp (Union r) ([o],a)
         runWriterC (Val x)   = return ([],x)
         runWriterC (E u k)   = case decomp u of
           Right (Put x) -> do
             (l,v) <- runWriterC (k ())
             return (x:l,v)
           Left  u       -> E u (\x -> runWriterC (k x))
```

用它就能处理 `wExpC` 剩下的效应：

```haskell
         expC = runWriterC wExpC :: Comp _ ([String],Int)
         -- expC :: Comp (Union r) ([String], Int)
```

小测验：为什么需要这个签名？现在拿 `expC` 怎么办？

最后还要取出 `expC` 的结果。它推断出的类型对可能效应的并 `r` 没有进一步的约束，可见类型变量 `r` 可以实例化为任何类型层面的列表，包括空列表 `'[]`。这时，`Comp (Union '[]) a` 就只可能是 `Val`，带着计算的结果：

```haskell
         run :: Comp (Union '[]) a -> a
         run (Val x) = x
         -- 再没有别的选择：效应是不可能的
```

因此，最后应用 `run` 就得到了结果：

```haskell
         _ = run expC
         -- (["begin","end"],9)
```

刚才是先处理 `Get` 效应，再处理 `Put` 效应，分别进行。它们也可以在同一个 handler 中一起处理：

```haskell
         runState :: e -> Comp (Union (Get e ': Put e ': r)) a -> Comp (Union r) a
         runState e (Val x)   = return x
         runState e (E u k)   = case decomp u of
           Right Get -> runState e $ k e
           Left  u   -> case decomp u of
             Right (Put e) -> runState e $ k ()
             Left u        -> E u (\x -> runState e (k x))
```

这个 handler 的类型很能说明问题：它同时提到了 `Get e` 和 `Put e`。`Put e` 更新一个值，下一个 `Get` 得到的就是它。换句话说，这就实现了可变状态。下面是例子：

```haskell
         ts21 = do
           injC $ tell (10::Int)
           x <- injC ask
           injC $ tell (20::Int)
           y <- injC ask
           return ((x+y)::Int)
```

这样运行它

```haskell
         _ = (run . runState (0::Int)) ts21
         -- 30
```

结果符合可变状态的直觉：`ask` 现在取出状态的当前值，`tell` 更新它。

我们学会了怎样在同一个程序中使用带不同效应的表达式。所得的代码具有并效应，它列出程序运行期间可能产生哪些效应（没有列出的，肯定不会发生）。handler 可能收到自己不认识的请求，应当把它们向上传播。处理过的效应不会再发生，类型上如此，实际上也如此。一个 handler 可以处理一种效应，也可以一次处理好几种。把各个 handler 复合起来，最终就能处理程序可能具有的所有效应；最后的 `run` 则确保它们都已处理完毕。

==== 版本

当前版本为 2016 年 9 月。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/Tutorial2.hs")[`Tutorial2.hs`]（6K） \
教程的源代码

#link("https://okmij.org/ftp/Computation/free-monad.html")[Free and Freer monads]（已收入本文集的《自由单子与 freer 单子：把单子收回柜子里》）

#link("https://okmij.org/ftp/Haskell/extensible/OpenUnion52.hs")[`OpenUnion52.hs`]（5K） \
开放并的实现之一。还有其他实现，接口相同但实现不同：是否使用 OverlappingInstances，是否为了性能而使用不安全的捷径，等等。

#link("https://okmij.org/ftp/Haskell/extensible/index.html#open-union")[Detailed explanation of open unions]（已收入本文集的《可扩展效应：单子变换器的替代方案》）

== 使用可扩展效应：值得注意的应用

=== 带承诺选择的非确定性

“more effects”论文的第 5 节描述了一个不那么像玩具的演示：用“工业级”可扩展效应库实现带承诺选择的非确定性（又称 LogicT）。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/more.pdf")[`more.pdf`]（291K） \
#link("http://dx.doi.org/10.1145/2804302.2804319")[doi:10.1145/2804302.2804319] \
Freer Monads, More Extensible Effects \
发表于 Proceedings of the 2015 ACM SIGPLAN symposium on Haskell, pp. 94-105. Vancouver, BC, Canada. September 3-4, 2015.

#link("https://okmij.org/ftp/Haskell/extensible/Tutorial3.hs")[`Tutorial3.hs`]（10K） \
非确定性的另一个例子

=== IO 错误与当前状态

怎样在有其他效应时捕获动态异常和异步异常，这就是 MonadCatchIO 问题。解法见“more effects”论文的第 6 节。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/more.pdf")[`more.pdf`]（291K） \
#link("http://dx.doi.org/10.1145/2804302.2804319")[doi:10.1145/2804302.2804319] \
Freer Monads, More Extensible Effects \
发表于 Proceedings of the 2015 ACM SIGPLAN symposium on Haskell, pp. 94-105. Vancouver, BC, Canada. September 3-4, 2015.

#link("https://okmij.org/ftp/Haskell/extensible/EffDynCatch.hs")[`EffDynCatch.hs`]（5K） \
配套代码

=== 单子区域

通过可扩展效应实现的单子区域。测试代码与原来的单子区域实现（见本文集所收的《基于区域的资源管理》）的测试代码基本相同。这是“more effects”论文第 7 节的内容。

==== 版本

当前版本为 2015 年 5 月。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/EffRegion.hs")[`EffRegion.hs`]（11K） \
#link("https://okmij.org/ftp/Haskell/extensible/EffRegionTest.hs")[`EffRegionTest.hs`]（10K） \
配套代码
