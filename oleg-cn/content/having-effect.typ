#import "../common.typ": *

= 产生效应 <oleg-having-effect>

#note[原文：#link("https://okmij.org/ftp/Computation/having-effect.html")[Having an Effect]，当前版本为 2017 年 9 月，作者最后更新于 2025 年 9 月 5 日。]

#note[相关文章（“把自由变量看作效应”系列）：#link("https://okmij.org/ftp/Computation/variables-effects.html")[Free Variables and Free Effects]——代数效应与 handler 的入门介绍（已收入本文集）；#link("https://okmij.org/ftp/Computation/var-effect/index.html")[Free Variable as Effect, in Practice]——在编写解释器或编译器时把变量引用当作效应的实际好处；#link("https://okmij.org/ftp/tagless-final/Compiler/")[Compilers, Incrementally and Extensibly]——在真实的编译器中把自由变量当作效应。另见 #link("https://okmij.org/ftp/Denotational.html#exteff")[Not by Equations Alone: Reasoning with Extensible Effects]：模 handler 等价。]

== 引言

这项研究是一段旅程，我们循着一条诱人的线索前行：关于单子、单子变换器、自由单子和可扩展效应的那些奠基性论文，讲的都是可扩展的解释器。一路上我们意识到，#emph[表达式问题]、#emph[稳定的指称]和#emph[可扩展的解释器]其实是同一件事的不同名字。我们最终找到了组织这一切的原则：#emph[交互]——客户端与服务器之间、解释器与被解释的代码之间、表达式与其上下文之间的交互。

交互也许最适合用进程演算来表达。在顺序演算中，Cartwright 和 Felleisen 的《Extensible Denotational Language Specifications》最早完整而严格地阐述了效应即交互。
- 本报告给出 Cartwright 和 Felleisen 方法的一个现代重构。借助 tagless-final 的表述，我们的重构更简单，而且可以直接执行。
- 更进一步，我们让效应 handler 本身也成为模块化的、可扩展的——成为程序的一部分，而不是永远驻扎在程序之外。有了这一步，才有下一步：
- Cartwright 和 Felleisen 不得不把变量环境固化在基本的语义框架中，尽管整数，乃至所有一阶子语言，根本用不到它。我们不预设变量环境，也不对高阶特性做任何特殊处理。毕竟，我们在同一个统一的形式体系中，像对待状态一样对待 Lambda。动态绑定、词法绑定或各种调用约定，归根结底只是处理对已绑定变量解引用这一效应的不同方式。

重温这一领域的源头，找回其中的洞见和被遗忘的其他思路，有助于让我们的程序产生预期的效应。

本报告最初于 2016 年 8 月 25 日在印第安纳大学信息与计算学院（SoIC）的计算机科学讨论会上发表。感谢 Martin Berger 与我多次讨论，令我获益良多，特别要感谢他讲解了进程演算的源起。也感谢穆信成（Shin-Cheng Mu）和 Matthias Felleisen 提出的有益意见。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/EDSLNG.hs")[`EDSLNG.hs`]（11K） \
本报告所依据的完整代码，基本上是 Haskell98。

#link("https://okmij.org/ftp/Computation/edlsng.ml")[`edlsng.ml`]（12K） \
OCaml 版本：Cartwright–Felleisen 框架的现代重构。示例效应有状态、动态绑定，以及按值调用和按名调用的词法绑定。

2016 年 12 月 2 日在台湾“中研院”资讯科学研究所研讨会上的报告录像。#link("https://tinyurl.com/yuwmy9m5") \
（一段原 YouTube 视频在 `web.archive.org` 上的存档，`video_id=GhERMBT7u4w`）

== 一、不稳定的指称、脆弱的解释器、难以应用的理论

=== 从“实用”角度看指称语义

（副）效应无处不在，又颇具争议，理应加以研究。它们也确实得到了研究，尤其是 20 世纪 70 年代的维也纳指称语义学派，其目标是给 PL/I 赋予意义。我们也将使用指称语义，但偏重实用，着眼于（定义性）解释器。沿着这条路，最终会走到“可扩展效应”，即一种在实际程序中管理效应的实用方式。

在这一部分中，我们展示一个众所周知的问题：不稳定的指称。要用指称语义来研究和定义实际语言及其效应，它就是绊脚石；最先指出这一点的是 John Reynolds，早在 1974 年。第三部分借助来自进程演算的洞见来克服这个问题。

为具体起见，我们将用 Haskell 来编写定义性解释器，当然用 OCaml、F\# 或 Scala 等也同样可以。不熟悉 Haskell 的读者，看看代码，与标准的数学记法类比一下，但愿也能领会主要思想。毕竟，我们到了异国他乡，尽管有语言和文化的隔阂，也能应付过去，还玩得开心。只要愿意交流，就能走得很远。

=== 定义性解释器

指称语义可以用定义性解释器来做，我们用一个简单得令人难为情的例子来讲解这种方法。这个例子虽然平凡，却已经能说明为什么需要可扩展的解释器。

我们从最简单的算术表达式语言开始：整数字面量、加一函数，以及让我们能应用加一函数的应用运算符。在 Haskell 中，我们把这个语言定义为数据类型 `Expr`：

```haskell
    data Expr = EInt Int | EInc | EApp Expr Expr
```

于是，把字面量 2 加一两次的示例表达式写作 `tinc`：

```haskell
    tinc = EApp EInc (EApp EInc (EInt 2)) -- inc (inc 2)
```

现在我们引入指称语义，为 `Expr` 赋予意义。回想一下，指称语义是从 `Expr` 到别的某种东西的组合式映射。我们取下面这个多少有些通用的域 `Dom`，用其中的元素作为语言中表达式的意义，即指称。它包含整数、布尔值、函数，以及一个特殊元素，用来代表无意义的表达式的意义。

```haskell
    data Dom = DError | DInt Int | DBool Bool | DFun (Dom -> Dom)
```

于是语义，即从表达式 `Expr` 到其指称 `Dom` 的映射，就可以构造性地定义为 Haskell 函数 `eval`。它是我们这个简单语言的解释器。

```haskell
    eval :: Expr -> Dom
    eval (EInt x) = DInt x
    eval EInc     = DFun $ \x -> case x of
                              DInt n -> DInt (succ n)
                              _      -> DError
    eval (EApp e1 e2) = case eval e1 of
      DFun f -> f (eval e2)
      _      -> DError
```

`EApp EInc (EInt 8)` 表示我们语言中的短语（只是一个字符串）`inc 8`，而 `DInt 9` 是它的意义，一个 Haskell 整数。`eval` 的最后一个子句体现了组合性：`EApp e1 e2` 的意义只依赖于 `eval e1` 和 `eval e2`，也就是说，只依赖于实参 `e1` 和 `e2` 的意义，而不依赖于实参本身，即不依赖于它们的结构。因此，指称语义是由一个按结构归纳的解释器（即一个 fold）定义的。

这个语言急需新的特性，例如布尔值、整数的相等性检查，以及条件表达式。可惜，Haskell 的数据类型是不可扩展的。因此，我们必须重新定义 `Expr` 来容纳这些扩展：

```haskell
    data Expr = EInt Int | EInc | EApp Expr Expr
              | EEq | EIf Expr Expr Expr
```

一个示例条件表达式

```haskell
    if 3 == inc (inc 2) then 10 else inc (inc (inc 2))
```

写作下面的 `tif`。我们想复用先前定义的 `tinc` 来表示 `inc (inc 2)`，却做不到：类型 `Expr` 已经变了。我们必须用新的 `Expr` 重新定义 `tinc`，尽管它看上去和以前一模一样。

```haskell
    tinc1 = EApp EInc (EApp EInc (EInt 2))
    tif   = EIf (EApp (EApp EEq (EInt 3)) tinc1) (EInt 10) (EApp EInc tinc1)
```

解释器 `eval` 为扩展后的语言赋予意义。前三个子句与旧的解释器一模一样。可惜我们无法引用旧解释器，只能重写：Haskell 的函数也是不可扩展的。

```haskell
    eval :: Expr -> Dom
    eval (EInt x)      = DInt x
    eval EInc          = -- ……与以前相同……
    eval (EApp e1 e2)  = -- ……与以前相同……
    eval EEq           = -- 与 EInc 类似
    eval (EIf e et ef) = case eval e of
      DBool True  -> eval et
      DBool False -> eval ef
      _           -> DError
```

于是我们碰上了不稳定性，也就是表达式问题：我们的指称语义是脆弱的，不可扩展。我们无法复用先前写好的示例项和解释器，只能重写它们。也许可以说，这要怪用 Haskell 所作的形式化，怪不到指称语义头上。但它仍然很能说明问题。指称语义通常是用数学来表述的，而数学通常是非形式化的，尽管仍然严格。一旦形式化，许多问题就冒了出来。幸运的是，有办法使我们的解释器变得可扩展。

=== 可扩展的解释器

我们回到最简单的整数和加一的语言，换一种方式来定义它。若用数据类型来定义，之后还得把它解释为 `Dom`；我们改为直接说出语言中每个短语的意义，以及如何由组成部分的意义得出复合短语的意义，以此来定义语言。这样我们一上来就引入了指称语义，省掉了中间的 `eval` 这一步。毕竟，定义语义本身就包括了定义语言的结构（语法）。为了一般性（后面会用得上），我们不把指称的域固定为 `Dom`，而是让它成为变量 `d`。总而言之，一个语言由一组定义来定义，每种语法形式一个定义，给出该形式到域的映射。域保持抽象。因此，我们在 Haskell 中把语言定义为一个类型类（在 OCaml 中则是一个模块类型，等等）：

```haskell
    class EBasic d where
      int :: Int -> d
      inc :: d
      app :: d -> d -> d

    infixl 1 `app`   -- 使中缀的 app 左结合
```

这个类型类说的是：我们的语言有两个原语，即整数字面量和加一，以及一个复合表达式 `app`，带两个子表达式。复合表达式的意义由子表达式的意义 `d` 决定。这个语义确实是组合式的，设计本身就决定了这一点。示例项 `inc (inc 2)` 现在写成：

```haskell
    ttinc = inc `app` (inc `app` int 2)
```

推断出它的类型是 `ttinc :: EBasic d => d`。可以把它读作：`ttinc` 是 `EBasic` 语言中的项。或者：给定一个适当的域，即表达力足以应付我们这个语言的域，`ttinc` 就给出短语 `inc (inc 2)` 在该域中的意义。剩下的事就是说明 `Dom` 是“适当的”，足以为基本语言赋予意义：

```haskell
    instance EBasic Dom where
      int = DInt
      inc = injI succ
      app (DFun f) e2 = f e2
      app _ _         = DError
```

其中 `injI succ` 表示提升到 `Dom` 上的 Haskell 后继函数，如果要加一的值不是 `DInt`，就返回 `DError`。于是，示例表达式的意义就是 `ttinc :: Dom`，即特化到域类型 `Dom` 上的 `ttinc`。

和以前一样，我们把表达式映射到了它的意义，即 `Dom` 中的元素。以前，这个映射实现为 Haskell 函数 `eval`；现在，它被织入了 `ttinc` 本身，而原语的映射则汇集在 `EBasic` 中。由此我们认识到，数学上的映射不一定要对应于 Haskell 函数。要用程序写出它，还有别的方式。

#emph[数学是抽象的。这是福，因为它适用的情形如此之多；也是祸，因为你得知道怎么应用它。]

用新方法扩展语言要容易得多。要加入相等性和条件形式，只需写下相应的定义，把它们汇集到一个新的类型类中：

```haskell
    class ECond d where
      eq  :: d
      if_ :: d -> d -> d -> d
```

新特性立即就能使用：

```haskell
    ttif = if_ (eq `app` (int 3) `app` ttinc) (int 10) (inc `app` ttinc)
```

现在，我们复用了先前写好的项 `ttinc`，而无须重写它。解释器同样是复用，而不是重写。为 `ttif` 推断出的类型 `(EBasic d, ECond d) => d` 表明，要使它有意义，需要基本原语和条件原语的域映射。`EBasic Dom` 映射先前已经定义，可以原样使用。剩下的就是说明新特性的意义：

```haskell
    instance ECond Dom where
      eq = -- 与 inc 类似
      if_ (DBool True)  et ef = et
      if_ (DBool False) et ef = ef
      if_ _             _  _  = DError
```

总之，这种通过指称语义定义语言的新方式，让我们能轻松地扩展语言：先前写好的定义、解释器和表达式都可以复用，而不必重写。我们由此得到了一个方便的语义分析框架。现在我们把它应用到真正的效应上：状态。

==== 参考文献

#link("https://okmij.org/ftp/tagless-final/")[Tagless-final style]（已收入本文集的《tagless-final 风格》）

=== 定义状态

这一小节给加一和条件的语言加入第一个真正的效应：全局的可变整数状态。它也使我们直面指称语义的真正问题。

起初，加入带两个操作的状态效应进展顺利。我们定义访问当前状态的原语，以及修改状态并返回新值的原语：

```haskell
    class GlobalIntState d where
      get :: d
      put :: d -> d
```

示例项

```haskell
    ttS :: (EBasic d, ECond d, GlobalIntState d) => d
    ttS = if_ (eq `app` (int 3) `app` (put ttinc))
              (put (int 10)) (put (inc `app` get))
```

展示了新操作与旧操作（先前的项 `ttinc` 中的加一）一起使用的情形。给 `ttS` 赋予意义，要比写出它难得多。我们究竟能把 `get` 映射到 `Dom` 的哪个元素上？当前状态是会变化的，没有固定的值。我们需要一个新的语义域，由状态变换器组成；状态变换器把当前状态映射到新状态。

```haskell
    type DomIntState = Int -> (Dom,Int)

    instance GlobalIntState DomIntState where
      get   = \s -> (DInt s,s)
      put e = \s -> case e s of
          (DInt s',_) -> (DInt s',s')
          (_,s)       -> (DError,s)
```

`get` 和 `put` 的意义变得容易表达了：`get` 代表当前状态，并保持状态不变。

可惜，要给 `ttS` 赋予意义，我们还需要 `EBasic DomIntState` 和 `ECond DomIntState` 实例：旧特性在新域中的解释。诚然，这很直接，只需复用先前的定义，再稍加修饰，例如 `app`：

```haskell
    instance EBasic DomIntState where
      int x = \s -> (DInt x,s)
      inc   = \s -> (injI succ,s)
      app e1 e2 = \s0 -> let (f,s1) = e1 s0
                             (x,s2) = e2 s1
                         in (app f x,s2)

    instance ECond DomIntState where
      eq = \s -> (eq,s)
      if_ e  et ef = \s -> case e s of
        (DBool True,s)  -> et s
        (DBool False,s) -> ef s
```

`app` 的这个意义虽然合理，对许多例子也够用，却不够一般。请读者想一想为什么。第二道思考题是：为什么我们不能复用 `if_` 的 `Dom` 解释？

问题不在于为新的域编写 `EBasic`、`ECond` 等实例有多复杂，而在于我们不得不编写它们。如果我们想加入带多个组成部分（可变变量）的全局状态呢？那就得引入另一个域，再一次编写 `EBasic`、`ECond` 实例。语言的特性一多，这在实践中就是个大问题。从道理上说，它也极不能令人满意：像 `EInt 1` 这样的整数字面量或加一 `EInc`，其“真正”的意义并没有改变。无论语言有没有状态，加一的意义都是整数上的后继。整数永远是整数；为了容纳越来越复杂的特性而扩展指称域时，不该逼着我们把整数重新构想一遍。

=== 一等函数？

加入一等函数与加入状态一样容易，至少起初是这样。我们只需写下基本操作的签名：访问绑定到（具名）变量的值，以及创建函数。

```haskell
    type VarName = String

    class Lam d where
      var :: VarName -> d
      lam :: VarName -> d -> d
```

麻烦在于给这些操作赋予意义。先前的域都不够用：变量没有与之关联的固定值；所绑定的值只有在函数被应用时才能确定，而函数可以应用许多次，每次的实参都可以不同。我们需要一个新的域，反映出表达式的意义依赖于它的上下文；这里的上下文就是环境，它为已绑定的变量给出指称：

```haskell
    type DomFCF = Env -> Dom
    type Env    = VarName -> Dom
```

`DomFCF` 看起来似乎能用于 `var` 和 `lam`，实际上却不行。请读者想一想为什么。

如果我们想要按名调用的函数呢？协程呢？非确定性呢？我们需要越来越多的域。每换一个新的域，就要重写 `EBasic`、`ECond` 实例，在这个更花哨的域中重新给出整数和加一的意义。这就是问题所在：#emph[表达式没有稳定的指称]。语言一扩展，旧表达式的意义就突然改变了。

== 二、效应与交互

不稳定的指称反映的是表达式与其上下文的交互。从 Landin 和 Strachey 以来，程序设计语言语义的传统方法对交互几乎无话可说。Robin Milner 在一次访谈中说得好：

#quote(block: true)[
“但与此同时（大约 1971 年），我不知怎么对并发产生了兴趣。我记得，我并没有特别把它与验证联系起来，而是在琢磨交互的自动机。我当时觉得自动机理论是有欠缺的，因为它没有说明两个自动机彼此交互是怎么回事。只有 Krohn–Rhodes 表示定理说到了把一个自动机的输出送进另一个自动机。但自动机之间并没有交互。”
]

交互这一主题可以沿着以下线索追溯：
- Petri，1939 年（13 岁时）和 1962 年（博士论文）
- Hewitt，1976 年
- 第五代计算机计划，1982–1992 年
- Robin Milner，20 世纪 80 年代
- 本田耕平（Kohei Honda），20 世纪 80 年代末
- Cartwright 和 Felleisen，1994 年

特别值得一提的是 Hewitt 那篇影响深远的备忘录《Viewing Control Structures as Patterns of Passing Messages》：它展示了递归、迭代以及“繁杂的”控制结构如何都可以用 actor 之间的交互来表示。有人说，进程演算后来的全部发展，就是使 Hewitt 的思想更精确、更形式化。就效应而言，这条路走到头，自然就是 Cartwright 和 Felleisen 的工作，下面我们用现代的语言、以实用的方式来重构它。

同样值得一提的是 Abramsky 和 McCusker 为 Reynolds 的 Idealized Algol 给出的博弈语义。除了 `new` 之外，Idealized Algol 本质上是一门纯函数式语言。Abramsky 和 McCusker 的论文明确地把副作用称为交互：

#quote(block: true)[
“我们希望这样理解 `new x in C`：它把类型为 `var[X]` 的自由标识符 `x` 绑定到一个‘对象’或‘进程’上，后者给出存储单元的行为。于是 `new x in C` 的行为就产生于 `C` 与这个存储单元之间的#emph[交互]……”
]

=== 参考文献

Robin Milner 访谈。#link("http://users.sussex.ac.uk/~mfb21/interviews/milner/")

Carl Hewitt. Viewing Control Structures as Patterns of Passing Messages. MIT A.I. Memo 410, 1976.

Robert Cartwright, Matthias Felleisen. Extensible Denotational Language Specifications. Symposium on Theoretical Aspects of Computer Software, 1994. LNCS 789, pp. 244-272.

Samson Abramsky and Guy McCusker. Linearity, Sharing and State: a fully abstract game semantics for Idealized Algol with active expressions. _Electr. Notes Theor. Comput. Sci._, 1996, v3, pp. 2-14.

== 三、稳定的指称，可扩展的效应

=== 走向稳定的指称

现在我们来定义表达式的意义，这一次明确考虑表达式与上下文的交互。我们沿用 Cartwright 和 Felleisen 的思路：

#quote(block: true)[
“完整的程序可以看作一个代理，它与外部世界（例如文件系统）交互，并影响全局资源（例如存储）。这些资源由一个中央机构管理。程序短语的意义是一个计算，它可以是一个值，也可以是一个效应。如果是效应，这个效应就会传播给中央机构。传播过程会往效应包中加入一个函数，使中央机构能够恢复被挂起的计算。”
]

Cartwright 和 Felleisen 的想法可以立即编写出来：

```haskell
    data Comp = Done DomC | Req ReqT (DomC -> Comp)

    data DomC = DCInt Int | DCBool Bool | DCFun (DomC -> Comp)
```

从现在起，表达式的意义是 `Comp`，它是 `DomC`（类似于旧的 `Dom`）与请求的不交并。请求总是包含“返回”地址 `(DomC -> Comp)`，它把回复映射为接收者的意义。请求还包含“载荷” `ReqT`，说明具体请求的是什么。目前，载荷是 `ReqError`，代表一条错误消息（其他选项后面再揭晓）。

```haskell
    data ReqT = ReqError ...

    err :: Comp
    err = Req ReqError (\_ -> err)
```

函数 `err` 发送这样的请求，它表示一个出错的计算。与第一部分中的 `Dom` 不同，`DomC` 不再有 `DError` 元素。错误现在被当作一种效应：一个终止计算的请求。

用 `Comp` 给出基本语言的意义相当直接。我们再写一个 `EBasic` 实例；不过，这是我们最后一次需要这样做了。

```haskell
    instance EBasic Comp where
      -- 旧的
      int = Done . DCInt
      inc = Done . DCFun $ \x -> case x of
        DCInt x -> int (succ x)
        _       -> err
      app (Done (DCFun f)) (Done e2) = f e2
      app (Done _)         (Done e2) = err
      -- 新的
      app (Req r k) e2 = Req r (\x -> app (k x) e2)
      app e1 (Req r k) = Req r (\x -> app e1 (k x))
```

大部分代码与 `EBasic Dom` 实例相似，这并不奇怪。值得注意的是，无论语言中可能有什么效应（请求），整数字面量都被映射到 `DomC` 中的整数：整数永远是整数。同样，`inc` 的意义总是整数上的后继。`EBasic Comp` 的新内容是最后两个 `app` 子句中的效应传播：如果应用的某个实参是一个请求，那么整个应用的意义就是同一个请求，只是修改了返回地址，使得回复送达之后，再重新尝试这次应用。效应确实是从子表达式向上传播的。

示例项 `ttinc` 作为 `Comp` 的意义如下。（先前写下的项在域上是多态的，因此它的定义可以原样使用。为便于查阅，下面重复一遍。）

```haskell
    ttinc :: EBasic d => d
    ttinc = inc `app` (inc `app` int 2)

    *EDSLNG> ttinc :: Comp
    Done (DInt 4)
```

用 `Comp` 表示条件表达式的意义同样直接：

```haskell
    instance ECond Comp where
      eq = ... 与 inc 类似

      if_ (Done (DCBool True))  et ef = et
      if_ (Done (DCBool False)) et ef = ef
      if_ (Done _)              _  _  = err
      -- 新的
      if_ (Req r k) et ef = Req r (\x -> if_ (k x) et ef)
```

同样，除了描述效应传播的最后一行，其余大部分与旧的 `ECond Dom` 实例相似。这开始显得乏味了：这一行与我们刚才为 `app` 写的效应传播行没什么两样。我们把这个共同的模式提取出来，写出一个更清晰的 `ECond Comp` 实例：

```haskell
    instance ECond Comp where
      eq = ...
      if_ e et ef = bind e $ \x -> case x of
        DCBool True  -> et
        DCBool False -> ef
        _            -> err

    bind :: Comp -> (DomC -> Comp) -> Comp
    bind (Done x) k    = k x
    bind (Req r k1) k2 = Req r (\x -> bind (k1 x) k2)
```

这里 `bind e k` 表达的共同模式，就是消费 `e` 的值。如果该表达式不是一个值，而是发出了一个请求，就把请求传播出去，同时更新返回地址。看着眼熟吗？没错，从交互的观点出发，单子会自然而然地冒出来。事实上，Mike Spivey 也是从错误传播入手，走的路与我们刚才所展示的颇为相似，他几乎与 Moggi 同时想到了把范畴论中的单子应用于程序设计语言。

==== 参考文献

Eugenio Moggi. Computational lambda-calculus and monads. LICS 1989.

Mike Spivey. A functional theory of exceptions. _Science of Computer Programming_, v14, 1990.

=== 毫不费力的状态

到目前为止，唯一的效应是错误传播。新方法灵不灵，要看加入一个真正的效应时会怎样：全局的可变整数状态。我们需要再写一个 `EBasic` 实例吗？旧的示例项 `ttinc :: Comp` 及其旧的指称，能与新的带效应的操作一起使用吗？我们来看看。

获取和更新当前状态的操作 `get` 和 `put` 已经在第一部分中定义过了。为便于查阅，我们在下面连同示例项 `ttS` 一起重复这些定义。

```haskell
    class GlobalIntState d where
      get :: d
      put :: d -> d

    ttS :: (EBasic d, ECond d, GlobalIntState d) => d
    ttS = if_ (eq `app` (int 3) `app` (put ttinc))
              (put (int 10)) (put (inc `app` get))
```

为了给 `get`、`put`，进而给 `ttS` 赋予意义，第一部分不得不引入专门的指称域 `DomIntState`，以及 `EBasic` 和其他类型类的相应实例。在新方法中，先前定义的 `Comp` 就够用了。我们只需再揭晓 `ReqT` 的一些选项：访问和更新状态的请求。

```haskell
    data ReqT = ReqError | ReqState StateReq ...
    data StateReq = Get | Put Int

    instance GlobalIntState Comp where
      get   = Req (ReqState Get) Done
      put e = bind e $ \x -> case x of
        DCInt x -> Req (ReqState (Put x)) Done
        _       -> err
```

因此，`get` 和 `put` 的意义本质上就是 `ReqState` 请求：例如，`get` 发出请求，并立即返回回复。由于 `Comp` 没有变，而 `EBasic Comp` 和 `ECond Comp` 实例先前已经写好，我们立即就能看到 `ttS` 的意义：

```haskell
    *EDSLNG> ttS :: Comp
    ReqState (Put 4)
```

项 `ttS` 的意义是把状态更新为 4 的请求；其余的意义（GHCi 没有打印出来）取决于对这个请求的回复。既然还没有任何请求 handler，也就只能做到这一步了。`ReqError` 本来就不指望得到回复：未被处理的请求总是表示一个错误。`ReqState` 则不同，应当给它回复，并按请求访问和更新全局状态。

```haskell
    handleState :: Int -> Comp -> Comp
    handleState _ (Done x)    = Done x
    handleState s (Req (ReqState r) k) = case r of
      Get   -> handleState s $ k (DCInt s)
      Put s -> handleState s $ k (DCInt s)
    -- 其余所有情形
    handleState s (Req r k) = Req r (handleState s . k)
```

#emph[handler] `handleState` 就是 Cartwright 和 Felleisen 所说的那个机构，它掌管资源（在我们这里是状态），并回复请求。如果要处理的计算是 `Get` 请求，handler 就用当前状态回复，然后继续处理得到回复的计算，因为它可能还有其他请求。`handleState` 的最后一行处理 `ReqState` 以外的请求：把它们向上传播，或者说“送交上级机构”。这一行正是我们的方法与 Cartwright 和 Felleisen 的区别所在：在我们这里，没有驻扎在程序之外的中央机构。我们的 handler 是局部化的：它们是程序的一部分，形成了一套科层体制。#emph[自己处理不了的，就上报给上级。]

示例表达式 `ttS` 配上初始状态为 0 的状态 handler，即 `handleState 0 ttS`，其意义是 `DInt 5`。我们已经指出，handler 是递归的：表达式在收到回复之后，还可能发出更多的请求，这些请求同样要处理。因此严格地说，handler 所确立的数学映射是一个不动点；对于不终止的处理计算，我们必须隐式地引入 `Done bottom`。先前没有见到 bottom，是因为还没有发散的计算。顺带一提，一个不断发出 `Get` 请求的表达式并不是发散的：它的意义是一个#emph[有产出]的请求流。

可见，Cartwright 和 Felleisen 的想法确实可行！我们加入了一个真正的效应，而不必重写先前的任何域和解释器。要引入其他种类的可变状态，乃至任何其他效应，也同样毫不费力。整数字面量的意义总是整数，可以原样用在任意带效应的表达式中。Cartwright 和 Felleisen 的想法，效果甚至比他们自己所描述的还要好：我们让 handler 本身也模块化了，每个 handler 只负责自己的请求。

=== 一等函数：第一次尝试

在第一部分中，我们曾试图用一等函数扩展语言，结果发现需要的修改既深又多，只好放弃。我们在稳定指称的框架中再试一次。下面要做的事，在“效应即交互”的框架中此前还没有人做过。

第一部分用以下操作引入一等函数，并用示例项 `th0` 加以演示：

```haskell
    type VarName = String

    class Lam d where
      var :: VarName -> d
      lam :: VarName -> d -> d

    th0 = lam "x" (inc `app` var "x") -- 加一(经过 eta 扩张)
```

现在我们用 `Comp` 给出 `var` 和 `lam` 的意义。访问所绑定值的操作 `var`，感觉很像先前访问当前状态的 `get` 操作。由于绑定不会被修改，最好把它看作环境而不是状态。与先前的全局状态不同，所绑定的环境局限于一次应用。在这里，我们的框架（与 Cartwright 和 Felleisen 的不同）允许 handler 出现在表达式之中，这一点帮了大忙。提示已经足够，可以写下语义了：把 `var` 解释为 `ReqHO` 请求的发送者（类似于 `Get`，但以变量名为参数）；把 `lam` 解释为这样一个函数：它接收一个实参，函数体中若对绑定变量发出 `ReqHO` 请求，就由它通过 `handleVarD` 来处理。

```haskell
    data ReqT = ReqError | ReqState StateReq | ReqHO HOReq
    data HOReq = ReqVar VarName

    instance Lam Comp where
      var v      = Req (ReqHO (ReqVar v)) Done
      lam v body = Done . DCFun $ \x -> handleVarD [(v,x)] body

    type Env = [(VarName,DomC)]

    handleVarD :: Env -> Comp -> Comp
    handleVarD _ (Done x) = Done x
    handleVarD env (Req (ReqHO (ReqVar v)) k) | Just x <- lookup v env =
      handleVarD env $ k x
    -- 其余所有情形
    handleVarD env (Req r k) = Req r (handleVarD env . k)
```

这看起来确实可行，例如 #raw("th0 `app` ttinc :: Comp") 具有预期的意义：整数 5。然而，

```haskell
    *EDSLNG> (lam "z" (lam "x" (var "z" `app` var "x"))) `app` inc `app` int 1 :: Comp
    ReqHO (ReqVar "z")
```

（这是计算 `inc 1` 的一种花哨写法）的意义却出人意料：它是一个请求，索取绑定到变量 `z` 的值，也就是说出了未绑定变量错误。读者能猜出哪里出了问题吗？

=== 一等函数：采用词法作用域

在稳定指称的框架中给一等函数赋予意义的第一次尝试，碰到了可以预见的问题：我们不知不觉地为绑定变量实现了动态作用域，而不是词法作用域。动态绑定竟如此“自然”，真有点邪门：实现 lambda 演算时，人们最先想到的就是它。难怪 John McCarthy 和 Alan Turing 都犯过这个错误。要认识到词法绑定并把它实现出来，得多费不少功夫。毕竟，闭包这个术语是 Landin 在 1964 年才引入的，距 lambda 演算的发表已有二十多年。

我们再来看看刚才写下的动态绑定代码中的要点：

```haskell
    lam v body = Done . DCFun $ \x -> handleVarD [(v,x)] body

    handleVarD env (Req (ReqHO (ReqVar v)) k) | Just x <- lookup v env =
      handleVarD env $ k x
    handleVarD env (Req r k) = Req r (handleVarD env . k)
```

创建一等函数很直接：只需把函数体包裹在一个 handler 中；若有请求索取 λ 绑定变量 `v` 的值，就由它回应。如果 `body` 中除了 `v` 还有别的变量，这些请求就会传播出我们的 `handleVarD [(v,x)]`，应当由（动态）作用域中的其他 handler 来处理。因此，创建一等函数不需要任何上下文信息，也不需要与上下文交互。我们可以称这样的操作为#emph[纯的]。而把一等函数应用于一个值，则可能引发（对 `v` 以外的变量的）`ReqVar` 请求。因此函数应用会受上下文影响：它是#emph[带效应的]。

采用词法作用域时，情况恰好相反。回想一下，具有词法作用域的函数在其创建之处捕获变量环境（绑定上下文）：用 Landin 的话说，它在上下文上#emph[闭合]。因此，构建闭包确实依赖于上下文，按我们的定义是带效应的。应用闭包时，所有变量解引用请求都由这个捕获的环境来满足：

```haskell
    data ReqT = ReqError | ReqState StateReq | ReqHO HOReq

    data HOReq = ReqVar VarName | ReqClosure VarName Comp
    type Env = [(VarName,DomC)]

    instance Lam Comp where
      var v      = Req (ReqHO (ReqVar v)) Done
      lam v body = Req (ReqHO (ReqClosure v body)) Done

    handleVar :: Env -> Comp -> Comp
    handleVar _ (Done x) = Done x
    handleVar env (Req (ReqHO r) k) = case r of
      ReqVar v | Just x <- lookup v env -> handleVar env $ k x
      ReqVar _  -> err          -- 未绑定的变量
      ReqClosure v body ->
        handleVar env $ k (DCFun $ \x -> handleVar ((v,x):env) body)
    -- 其余所有情形
    handleVar env (Req r k) = Req r (handleVar env . k)
```

现在，函数体被包裹在 `handleVar ((v,x):env)` 之中，它不仅处理对 `v`（创建该闭包的 λ 所绑定的变量）的 `ReqVar` 请求，还处理对 `body` 中所有其他变量的请求。因此，应用闭包时，不会有变量请求传播到闭包之外，也就不需要上下文来处理什么。于是闭包的应用不受上下文影响：闭包是纯的。

另一方面，要创建闭包，就必须询问上下文，弄清其中绑定的所有变量。因此，捕获环境是一个#emph[效应]。`lam` 形式发出 `ReqClosure v` 请求，启动这一捕获。请求会到达某个 `handleVar` 解释器；回想一下，它掌握着其作用域中所绑定变量的全部信息。该解释器把自己的变量环境向下传给函数体的 handler，闭包就这样创建出来。顶层的 `handleVar []` 传递的是空环境，因为顶层不应绑定任何变量。现在，

```haskell
    handleVar [] $ (lam "z" (lam "x" (var "z" `app` var "x")))
                     `app` inc `app` int 1 :: Comp
```

具有预期的意义：整数 2。

我们刚刚看到，即使加入具有词法作用域的一等函数，先前定义的那些特性，其指称也保持不变。无论出现在函数体内还是函数体外，加一 `inc` 的意义仍然是后继，整数字面量的意义仍然是整数。我们的指称让人想起把 lambda 演算嵌入 π 演算的做法。我们的语义或许出人意料的一点是，`lam` 被当作效应。其实不必太惊讶：毕竟，创建闭包确实必须与上下文交互，也确实必须为环境分配空间。FX 和 ATS 语言同样把创建闭包当作效应，这并非偶然。

==== 参考文献

#link("https://okmij.org/ftp/continuations/stack-env.html")[Stack as the variable binding environment]（已收入本文集）：借助动态绑定实现词法绑定，包括严格的和惰性的 \
对动态绑定和词法绑定的概述与比较。

=== 可扩展效应

细心的读者一定已经注意到，我们一直不声不响地把请求的数据类型 `ReqT` 当作可扩展的。Haskell 的数据类型是不可扩展的；本文附带的源代码只好事先定义好请求类型。这在实践中是行不通的。

幸运的是，引入一个可扩展的请求类型并不太费事：嵌套余积（`Either` 类型）即可。Haskell 和其他语言中的可扩展效应库正是这样做的。最终得到的是一个真正可扩展、而且有类型的框架，它能让我们的程序产生预期的效应。

==== 参考文献

#link("https://okmij.org/ftp/Haskell/extensible/index.html#introduction")[Extensible Effects: an alternative to Monad Transformers]（已收入本文集的《可扩展效应：单子变换器的替代方案》） \
特别参见论文《Freer Monads, More Extensible Effects》的第 2.5 节。

== 四、高阶程序设计是一种效应

高阶程序设计与各种效应如何相互作用，是一个核心问题。我们主张，消除二者的区别，就能解决这个问题：#emph[高阶设施本身就是一种效应]，与状态效应并无太大不同。

我们将说明，一等抽象可以与其他任何效应一视同仁，从而完成 Cartwright 和 Felleisen 在《Extensible Denotational Language Specifications》中提出的纲领：
- 变量代换与对 C 式变量的解引用无法区分；
- “lambda”，即创建闭包，也是一种效应；
- （词法）闭包充当 #emph[handler]，处理其函数体执行时产生的所有变量解引用效应。

我们的方法统一地处理动态绑定、词法绑定以及各种调用约定。

与 call-by-push-value 以及 ATS、FX 等语言一样，我们把 λ 抽象看作带效应的表达式。#emph[与]这些演算和语言#emph[不同]的是，我们把变量也看作带效应的表达式。绑定变量本质上是在一等存储中分配的单次赋值引用单元。在机器码中，它们通常也正是这样编译的。在分布式和异构的系统中，变量解引用是一种不平凡的效应；我们的方法有望忠实地描述这样的系统。

设计带效应的语言时，通常是扩展 lambda 演算，其定型判断是我们熟悉的形式：

```
    Gamma |- M : T e a
```

即表达式 `M` 具有类型 `T e a`。这里，`a` 是 `M` 成功求值时产生的值的类型，`e` 描述 `M` 在求值过程中可能执行的效应。（`T` 是二元类型构造子：可以把它想象成一个以效应为索引的单子。）`Gamma` 是我们熟悉的类型环境，给出 `M` 中自由变量的类型。我们不揣冒昧地提议把定型判断简化为

```
    |- M : T e a
```

也就是说，去掉类型环境——同时也不再以 lambda 演算为出发点。那么，比如 `x + 1`（其中 `x` 是自由变量）的类型该如何判断呢？`x` 的类型从何而来？我们来考虑 `ask + 1`。要给这样带效应的表达式定型，我们需要假定 `ask` 是一个带效应的操作，产生整数。于是我们写

```
    |- (ask+1) : T {ask:int} int
```

把效应标注 `{ask:int}` 当作表达式中效应操作 `ask` 的#emph[绑定]：当作效应的类型环境。对变量解引用也是一种效应！因此我们完全可以写

```
    |- (x+1)   : T {x:int} int
    |- (ask+x) : T {x:int, ask:int} int
    |- lambda x. (ask+x)             : T {ask:int} (int->int)
    |- handle (ask+x) with ask => 10 : T {x:int} int
```

既然效应标注可以充当绑定环境，描述尚待处理的效应，它也就完全可以描述尚待绑定的变量的类型。`Gamma` 确实变得多余了。

整个程序 `P` 应当是封闭的：

```
    |- P : T {} a
```

它不应有未绑定的变量——也不应有未处理的效应。

总而言之，像可扩展效应这样支持多种效应的框架，处理抽象和代换的效应应当不成问题——这给了我们希望（HOPE）。#footnote[译注　原文以 HOPE 双关：既是“希望”，也是本报告所在的 ICFP 研讨会 HOPE（Higher-Order Programming with Effects）。]

==== 参考文献

#link("https://okmij.org/ftp/Computation/HOPE-talk.pdf")[`HOPE-talk.pdf`]（164K） \
2017 年 9 月 3 日在英国牛津与 ICFP 2017 同期举行的 HOPE 研讨会上所作报告的幻灯片。

#link("https://okmij.org/ftp/Computation/edlsng.ml")[`edlsng.ml`]（12K） \
OCaml 版本：Cartwright–Felleisen 框架的现代重构。示例效应有状态、动态绑定，以及按值调用和按名调用的词法绑定。

#link("https://okmij.org/ftp/Haskell/extensible/EDSLNG.hs")[`EDSLNG.hs`]（11K） \
代码的 Haskell 版本，基本上是 Haskell98。

== 五、结论

那么，效应究竟是什么？它是与上下文的交互。如果一个表达式向上下文发送消息，它就是带效应的。具有词法作用域的 lambda 必须向上下文询问绑定环境，因此是带效应的。闭包的函数体在求值时会发出请求，索取其自由变量的值。然而就整个闭包而言，所有这些变量请求都已得到满足，（只要没有状态、IO 等）不再需要与上下文进一步交互。因此，闭包是无效应的，是纯的。

由此可见，某样东西是不是副作用，取决于看问题的角度。如果只盯着计算的一小部分，那么与上下文的所有交互——无论是访问外部存储，还是访问已绑定的变量——都是副作用。就连 lambda 也可以看作一种效应：创建闭包的效应。

该不该把 Lambda 或状态看作效应，取决于手头的任务：我们是在对表达式求值，还是在编译它；我们只关心表达式的结果，还是也关心计算它所花的时间。由此看来，效应是一种方便，也是一种抽象：它让我们专注于整个系统的一部分，而把其余部分抽象为“上下文”，通过固定的协议与之交互。协议不同，能做的等式推理也就有多有少。

正因如此，一谈到效应，就务必说得明确，想得清醒。
