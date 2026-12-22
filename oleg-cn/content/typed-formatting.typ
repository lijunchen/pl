#import "../common.typ": *

= 类型安全的函数式格式化 IO <oleg-typed-formatting>

#note[原文：#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html")[Type-safe functional formatted IO]，作者最后更新于 2014 年 1 月 1 日。原页面的目录还链接了 #link("https://okmij.org/ftp/continuations/implementations.html#genuine-shift")[Delimited continuations with answer-type modification and polymorphism]，其主要例子就是类型安全的 `printf`。]

== 引言

许多语言都有格式化输入输出设施，C 的 `printf` 和 `scanf` 就是典型。除了 Danvy 的函数式反解析及其在 SML/NJ 中的实现之外，格式化输入输出设施要么不是类型安全的，要么不是 applicative 的。即使在 Haskell 中，类型检查器也不能阻止程序员给 `printf` 传入比格式字符串所需更多或更少的参数。OCaml 支持有类型的 `sprintf` 和 `sscanf`，但靠的是给这些函数一种特殊而古怪的类型化，以及对字符串字面量的特设重载。

我们的目标是把类型安全的格式化 IO 做成一个由格式化器、格式分析器和格式描述符构成的普通库。我们的库接口本质上就是 OCaml 格式化 IO 的接口，只是没有那种古怪的类型化。为了具体起见，下面讨论 `sprintf` 和 `sscanf`，其他格式化 IO 函数与之类似。函数 `sprintf` 的参数是一个格式描述符和要格式化的值，结果是格式化后的字符串。除格式描述符外，其余参数的类型和个数都取决于格式描述符。反过来，`sscanf` 接受输入字符串、格式描述符和一个消费函数作为参数。函数 `sscanf` 按照格式描述符分析收到的字符串，把提取出的数据传给消费函数，并返回其结果。同样，消费函数参数的个数和类型取决于格式描述符。函数 `sscanf` 是偏的，因为分析可能失败。我们还要求格式描述符是一等的：能作为参数传递、作为结果返回，还能增量地构建。

函数 `sprintf` 是多变元的：它接受任意个数、任意类型的参数。而且，`sprintf` 的第一个参数决定了后续参数的个数和类型。写这样的函数似乎需要依赖类型。而 Olivier Danvy 出人意料地发现，类型安全的 `sprintf` 可以写成一个普通的 SML 函数。Hinze 和 Asai 演示了更多类型安全的 applicative 格式化器。`sscanf` 的参数个数固定，但作为最后一个参数传入的消费函数却没有固定的类型：其参数的个数和类型由格式描述符决定。看来又需要依赖类型了。在任何主流函数式语言中都能写出类型安全的 `sscanf`，这一点知道的人不多。至于类型安全的 `sprintf` 和 `sscanf` 能否共享同一个格式描述符，看来一直无人知晓。

=== 参考文献

Olivier Danvy: Functional Unparsing \
J. Functional Programming, 1998, v8, N6, pp. 621-625.

Ralf Hinze: Formatting: A Class Act \
J. Functional Programming, 2003, v13, N5, pp. 935-944.

Kenichi Asai: On Typing Delimited Continuations: Three New Solutions to the Printf Problem \
Ochanomizu U. Technical Report OCHA-IS 08-2, September 2008, 17 pp. \
Higher-Order and Symbolic Computation, 2009, v22, N3, pp. 275--291. \
#link("http://pllab.is.ocha.ac.jp/~asai/papers/tr08-2.pdf")

== 作为嵌入式 DSL 的格式化 IO：initial 的观点

我们演示共享同一个格式描述符的类型安全的 `sprintf` 和 `sscanf`。我们的解决方案平凡得出奇，其要旨是一个简单的嵌入式领域专用语言（DSL），用来书写格式描述符。函数 `sprintf` 和 `sscanf` 是这个语言的两个解释器，按照给定的格式构建或分析字符串。格式描述符是这个 DSL 中的项，它的解释方式远不止两种。例如，可以写一个解释器来统计整数描述符的个数，或者把格式描述符转换为 C 的格式字符串。可以写出类似 `sscanf` 的函数，其输入来自文件、缓冲区等。

本文采用 initial tagless 的有类型嵌入，把格式化 DSL 嵌入 Haskell。语言的项表示为 GADT。我们还演示了类型层面的 lambda 抽象在 Hindley–Milner 类型系统中就已经可以表达；GADT 及其固有的多态递归帮助我们使用这些抽象。

下面是格式化和反格式化的典型例子：

```haskell
         fmt3 = lit "The value of " ^ char ^ lit " is " ^ int
         tp3 = sprintf fmt3 'x' 3
         -- "The value of x is 3"
         ts3 = sscanf "The value of x is 3" fmt3 (\c i -> (c,i))
         -- Just ('x',3)
```

格式描述符由原始描述符（比如 `lit "string"`、`int`、`char`）用 `(^)` 连接而成。`sprintf $ lit "Hello world"` 的类型是 `String`，而 `sprintf $ fmt3` 的类型是 `Char -> Int -> String`。类似地，`sscanf` 把分析出的值交给消费者，消费者的类型也随格式描述符而变。我们的 `sprintf` 和 `sscanf` 确实使用同一个格式描述符 `fmt3`，而且它是一个一等值。

实现基于 Hinze 的观察（“Formatting: a class act”，JFP 2003）：格式描述符是一个“类型变换器”，即一个函子。例如，格式描述符 `int` 关联着一个把类型 `t` 变换为类型 `Int -> t` 的函子。Hinze 用 Curry 风格表示函子：与 `int` 关联的函子就是 `(Int ->)`。我们使用一种更直接的 Church 风格表示。考虑类型 `F a b`，其中 `F` 是一个二元类型构造子，`a` 是一个类型变量，`b` 是一个可能包含一处或多处 `a` 的类型。这样的 `F a b` 可以看作一个类型抽象，即类型层面的 lambda 函数。要把这个函数应用于参数，就把 `a` 与参数合一，`F` 的第二个参数便成为应用的结果。这个想法来自 Prolog 中 lambda 项的一种编码：把 lambda 项编码为序对 `(X,body)`，其第一个分量是逻辑变量。甚至标准的 lambda 记法也不过是把变量与函数体配对的一种花哨方式。

=== 版本

当前版本为 1.1，2008 年 8 月 31 日。

=== 参考文献

#link("https://okmij.org/ftp/typed-formatting/PrintScan.hs")[`PrintScan.hs`]（4K） \
带许多例子的完整代码

#link("https://okmij.org/ftp/ML/GADT.ml")[`GADT.ml`]（15K） \
OCaml 中的同一段代码（见文件中的例 1）

#link("https://okmij.org/ftp/typed-formatting/PrintScanI.txt")[`PrintScanI.txt`]（6K） \
The initial view on typed sprintf and sscanf \
带更多讲解的消息，发表在 Haskell 邮件列表上，2008 年 8 月 31 日星期日 19:40:41 -0700 (PDT)

#link("https://okmij.org/ftp/tagless-final/tagless-typed.html#in-fin")[Relating Final and Initial typed tagless representations]（已收入本文集的《tagless-final 风格》）

== 作为嵌入式 DSL 的格式化 IO：final 的观点

对于共享同一个格式描述符的类型安全 `sprintf` 和 `sscanf` 问题，我们给出一个对偶的解决方案。前面我们以 #emph[initial] 风格把格式描述符的嵌入式领域专用语言（DSL）定义成了数据类型。这个语言也可以用 #emph[final] 风格定义。对最终用户来说，区别几乎察觉不到：initial 解决方案的所有例子都能原样工作（除了单态限制引起的少许调整）。不过，initial 风格需要 GADT，而 final 解决方案完全在 Haskell98 之内。尽管常听到有人贬低 Haskell98，它却强大到足以表达以类型为下标的项——人们本以为这需要 GADT 或类似依赖类型的扩展。

从 initial 风格到 final 风格的变换遵循下面参考文献中的对应关系。事实上，final 实现是通过 Emacs 的“代码挪动”从 initial 实现“推导”出来的。修正了语法错误之后，代码一次就跑通了。

=== 版本

当前版本为 1.1，2008 年 9 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/PrintScanF.hs")[`PrintScanF.hs`]（8K） \
带许多例子的完整 Haskell98 代码 \
这段代码用于有类型 tagless-final 解释器的课程，因此加了许多注释。

#link("https://okmij.org/ftp/typed-formatting/PrintScanF.txt")[`PrintScanF.txt`]（4K） \
The final view on typed sprintf and sscanf \
发表在 Haskell 邮件列表上的消息，2008 年 9 月 2 日星期二 00:57:18 -0700 (PDT)

#link("https://okmij.org/ftp/tagless-final/tagless-typed.html#in-fin")[Relating Final and Initial typed tagless representations]（已收入本文集的《tagless-final 风格》）

== Haskell98 中的泛型多变元 printf

对 `Text.Printf.printf` 的这一推广，起因于 Evan Klitzke 在 Haskell-Cafe 上的一条消息。他写道，自己的代码中经常出现这样的行：

```haskell
           infoM $ printf "%s saw %s with %s" (show x) (show y) (show z)
```

一遍又一遍地写 `show`，很快就让人厌烦。原来，我们可以省掉这些重复的 `show`，而且仍然符合 Haskell98。

我们的多变元泛型 `printf` 就像带有类似 `printf` 格式字符串的多变元 `show`。只要某个类型（无论现有的还是将来的）有 `Show` 实例，我们的 `printf` 就能处理该类型的值。例如：

```haskell
         t1 = unR $ printf "Hi there"
         -- "Hi there"

         t2 = unR $ printf "Hi %s!" "there"
         -- "Hi there!"

         t3 = unR $ printf "The value of %s is %s" "x" 3
         -- "The value of x is 3"

         t4 = unR $ printf "The value of %s is %s" "x" [5]
         -- "The value of x is [5]"
```

难看的 `unR` 只是为了与 Haskell98 兼容：有了灵活实例（flexible instances）就不需要它了。另一方面，Evan Klitzke 的代码用 `infoM` 对格式化的结果作后处理，`infoM` 可以涵盖 `unR`。

我们的泛型 `printf` 还有个更大的问题，原来的 `Text.Printf.printf` 也有，那就是偏性：给 `printf` 传入过多或过少参数之类的错误，要到运行时才能捕获。我们当然可以做得更好。

=== 版本

当前版本为 1.1，2009 年 6 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/typed-formatting/GenPrintF.hs")[`GenPrintF.hs`]（2K） \
带测试的完整源代码。它发表在 Haskell-Cafe 邮件列表上的一条消息中，2009 年 6 月 5 日星期五 00:57:00 -0700 (PDT)

后文“带类似 C 的格式字符串的安全而泛型的 printf/scanf”一节

== 带类似 C 的格式字符串的安全而泛型的 printf/scanf

我们实现一个 `printf`，它接受一个类似 C 的格式字符串以及可变个数的后续参数。与 C 或 Haskell 的 `printf` 不同，我们的 `printf` 是全的：如果后续参数（即要格式化的值）的类型或个数与格式字符串不符，就会在编译时报告类型错误。在人们熟悉的格式描述符 `%s` 和 `%d` 之外，我们增加了 `%a`，用来格式化任何可 show 的值。`%a` 就像 Common Lisp 的格式描述符 `~a`。类似地，我们构建了一个 `scanf`，它接受一个类似 C 的格式字符串，以及一个参数个数可变的消费函数。参数的类型和个数必须与格式字符串相符，否则报告类型错误。

我们的方法是本页别处所述安全 `printf` 和 `scanf` 的一个变体：用 Template Haskell 把格式字符串翻译成格式描述符 DSL 中的短语，再用 final 方法把这个 DSL 嵌入 Haskell。

与 Template Haskell 文档中讲解的安全 `printf` 不同，在我们的实现中，格式描述符是一等的，可以增量地构建。同一个描述符既可以用于打印，也可以用于分析。我们的 `printf` 和 `scanf` 可由用户扩展：库的用户可以编写函数，把格式化输出导向任何合适的数据汇，或者从字符串、文件等任何合适的数据源读取要分析的数据。最后，格式化的结果可以用同一个格式描述符分析回来。

下面是下文所引测试集中的一些测试。求值结果在每个绑定下面的注释中给出。例子 `t31` 表明格式描述符确实是一等的。定义 `t32` 如果取消注释，会引发所示的类型错误，因为格式描述符与对应参数的类型不符。

```haskell
         t4 = let x = [9,16,25]
                  i = 2
              in sprintf $(spec "The element number %d of %a is %a") i x (x !! i)
         -- "The element number 2 of [9,16,25] is 25"

         t4s = sscanf "The element number 2 of [9,16,25] is 25"
                 $(spec "The element number %d of %a is %a")
                 (\i a e -> (i,a::[Int],e::Int))
         -- Just (2,[9,16,25],25)

         -- 我们打印出的东西，可以用同一个描述符分析回来
         t31 = let printed = sprintf desc "x" 3
                   parsed  = sscanf printed desc (\s i -> (s,i))
               in (printed, parsed)
           where desc = $(spec "The value of %s is %d")
         -- ("The value of x is 3",Just ("x",3))

         -- t32 = sprintf $(spec "The value of %s is %d") "x" True
         --     Couldn't match expected type `Bool' against inferred type `Int'
```

=== 版本

当前版本为 1.2，2009 年 7 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/typed-formatting/TFTest.hs")[`TFTest.hs`]（4K） \
打印、分析、分析打印出的数据，以及扩展库以格式化到标准输出的测试。

#link("https://okmij.org/ftp/typed-formatting/TotalPrintF.hs")[`TotalPrintF.hs`]（4K） \
把格式字符串转换为 DSL 短语的代码

前面“作为嵌入式 DSL 的格式化 IO：final 的观点”一节

== 函数式反解析与解析

［论文摘要］ \
Danvy 的#emph[函数式反解析]问题（JFP 1998）是实现一个类型安全的 `printf` 函数，它按照给定的格式把一串异质的参数转换为一个字符串。对偶的问题是实现一个类型安全的 `scanf` 函数，它把同一个格式#emph[解释]（Friedman & Wand LFP 1984，Friedman & Wand 2008）为一串同样异质的、绑定零个或多个变量的模式，从而从字符串中提取出一串异质的参数。我们从这两个问题的形式规约（Wand JACM 1980，TCS 1982）出发，#emph[推导]出它们的多个解。

一方面，我们的解表明了未经扩展的 Hindley–Milner 类型系统如何能在静态保证类型安全的前提下访问异质序列。另一方面，我们的解演示了如何使用#emph[控制操作符]（Felleisen 等人 LFP 1988，Meyer & Wand 1985）与作为#emph[协程]的格式进行通信（Wand LFP 1980，Haynes 等人 LFP 1984）。

与 Kenichi Asai 和 Chung-chieh Shan 的合作研究。

=== 版本

当前版本为 2009 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/typed-formatting/un-unparsing.pdf")[`un-unparsing.pdf`]（290K） \
发表于 Higher-Order and Symbolic Computation, v24, N4, 2011, 311-340 的论文 \
#link("http://dx.doi.org/10.1007/s10990-012-9087-2")[doi:10.1007/s10990-012-9087-2]

Chung-chieh Shan. 在纪念 Mitchell Wand 的研讨会上所作报告的幻灯片。2009 年 8 月 23 日，波士顿。\
#link("http://www.cs.rutgers.edu/~ccshan/binding/printf-scanf-slides.pdf")

#link("https://okmij.org/ftp/typed-formatting/derive5.ml")[`derive5.ml`]（26K） \
注释详尽的 OCaml 代码，讲解有类型的 `printf` 和 `scanf` 的逐步推导。代码推导出几种依赖多提示符定界 continuation 的 `printf` 新实现。

#link("https://okmij.org/ftp/typed-formatting/Derive5.hs")[`Derive5.hs`]（4K） \
用 shift/reset 以直接风格推导类型安全的 `printf`，所用的带效应的类型化支持回答类型修改和多态。代码严格地推导出 Asai（2009）的 `printf`，还推导出另一种实现：把 `printf` 对待格式化值的整个应用包在 `reset` 里。

#link("https://okmij.org/ftp/typed-formatting/derive6.ml")[`derive6.ml`]（8K） \
推导 `printf` 的一种上下文传递实现

== 真正的依赖类型以及伪造它们

OCaml、Haskell，看样子还有 GCC，都有对依赖类型的模拟，有时模拟得非常接近。类型安全的 `printf` 是个很好的例子，可以说明真正的依赖类型与这些模拟之间的深刻区别。我们将看到如何推导出这些模拟，如何一步步得到更简单的类型，以及必须为此牺牲什么。

从表面上看，给类似 C 的格式化器 `printf` 定类型需要依赖类型。毕竟，`printf fmt` 的类型（其参数的个数和类型）取决于格式字符串 `fmt` 的#emph[值]。然而本页列出了类型安全 `printf` 在 Hindley–Milner 系统、OCaml 和 Haskell 中的许多实现。它们都以这样或那样的方式用到了一等的定界 continuation，要么直接使用，要么以 continuation 传递风格（CPS）编码。这是否意味着定界 continuation 以某种方式“实现”了依赖类型？

此外，OCaml 有专门针对有类型格式化的类型系统，例如它拒绝接受 `printf "the value of x is %d" 1.0`，因为 `1.0` 的类型是 `float`，而不是预期的 `int`。甚至 GCC 在类似情况下也会发出警告。这是否意味着 OCaml 或 GCC 是依赖类型的？

所有这些问题的答案都是否定的。类似 C 的类型安全 `printf` 确实需要依赖类型，而 OCaml 和 Haskell 都没有，更不用说 GCC 了。一个简单的测试就能证明这一点，从而把真正的依赖类型系统与冒牌货区分开来。我们将系统地构造两个典型的冒牌依赖类型 `printf`，追溯从依赖类型到花哨的非依赖类型、再到 Hindley–Milner 系统的演进，并讨论我们把哪些负担从类型检查器转给了用户，在表达能力上又失去了什么。

回想一下，在 C 中，`printf` 是一个多变元函数，它的第一个参数是格式字符串，其中包含普通字符和转换说明。转换说明以 `%` 字符开头，规定如何格式化对应的 `printf` 参数。`printf` 后续参数的个数和#emph[类型]取决于格式字符串中转换说明的个数和#emph[内容]。因此 `printf` 具有依赖函数类型 `Pi x:String. PA x`，也写作 `{x:String} -> PA x`。这里 `x` 是一个值，`String` 是一个类型（即 `String :: *`），而 `PA :: String -> *` 具有依赖 kind，它从格式字符串的内容计算出 `printf` 的类型。有了这样的 `printf`，我们就能给函数

```haskell
         fts x = "The formatting result is " ++ sprintf ("%" ++ x) 1
```

一个类型，即

```haskell
         fts :: {x:String | isPrefix "d" x && not (elem '%' x)} -> String
```

这里用到了所谓的限定类型。为了避开无关的 I/O，我们将不加说明地使用 `printf` 的一个变体：它把格式化结果作为字符串返回，而不是输出；这个变体通常称为 `sprintf`。OCaml 和 Haskell 中没有依赖函数和限定类型。即使 Haskell 允许写出 `fts` 的签名，它也无法检查签名与 `fts` 的代码是否相符。OCaml 能对前面那样简单的 `printf` 表达式作类型检查，却无法对 `fts` 作类型检查：

```ocaml
         # let fts x = "The formatting result is " ^ sprintf ("%" ^^ x) 1;;
                                                              ^^^
         Error: Premature end of format string ``"%"''
```

另一个极端是 GCC：它不加任何警告地接受 C 版本的 `fts`，也同样高高兴兴地接受会导致段错误的 `fts` 调用。没有哪个主流语言能给 `fts` 一个可靠的类型，从而静态地保证对该函数的应用不会崩溃。

例子 `fts` 证实了类似 C 的类型安全 `printf` 需要依赖类型。不过，有一些近似同样类型安全，却没有这种要求。下面我们设计两种有代表性的近似。在依赖类型的 `sprintf` 下，`sprintf "Hello"` 的类型是 `String`，而 `sprintf "The value of %c is %d"` 有不同的类型 `Char -> Int -> String`。然而在两种情况下，格式描述符的类型都是同一个 `String`。因此，类型检查器必须分析那个字符串的内容（即它的值），并据此推理。事实上，上面 OCaml 关于 `fts` 的错误消息就暴露出类型检查器确实在分析格式字符串。可惜，OCaml 的类型系统无法表达分析 `"%"` 的结果。

如果我们自己来分析格式字符串，把字面文本分离出来，把转换说明明确写出，会怎么样？我们不再给 `printf` 传 `"The value of %c is %d"`，而是传下面这种分析后的形式作为格式描述符：

```haskell
         fmtG = LIT "The value of " :^ CHAR :^ LIT " is " :^ INT
```

这样，每个成分 `LIT str`、`CHAR`、`INT` 等都可以标注各自不同的类型，连接符 `(:^)` 则把这些标注组合起来：

```haskell
         data Desc a where
            LIT  :: String -> Desc ()
            INT  :: Desc Int
            CHAR :: Desc Char
            (:^) :: Desc a -> Desc b -> Desc (a,b)
```

由于每个数据构造子构建的 `Desc a` 类型都不同，就需要 GADT。推断出的类型 `fmtG :: Desc ((((), Char), ()), Int)` 是 `fmtG` 的简明概括，描述了其中包含的转换说明及其顺序。这个类型抽象掉了 `LIT` 描述符的内容，后者不影响 `printf` 的类型。`fmtG` 的类型所含的信息不多不少，正好够计算 `printf` 的类型。类型检查器不必再分析格式字符串，完全可以依据类型标注工作：

```haskell
         printf :: Desc a -> PS a
         type PS a = PFormat a String

         type family PFormat a w :: *
         type instance PFormat () w    = w
         type instance PFormat Int w   = Int -> w
         type instance PFormat Char w  = Char -> w
         type instance PFormat (a,b) w = PFormat a (PFormat b w)
```

这里 `PS :: * -> *` 和辅助的 `PFormat :: * -> * -> *` 是#emph[非依赖的]、纯粹的类型函数。它们的参数是类型（kind 为 `*`），而不是像 `String` 这样的项。

有些人会把带类型函数的语言称为“依赖类型的”。毕竟，类型 `Desc a` 反映了格式描述符的特定值。例如，类型 `Desc Int` 对应于值 `INT`，没有别的值具有这个类型。由于格式描述符的值如此直接而无歧义地影响类型，看起来 `printf` 的类型#emph[有几分]依赖于格式描述符的值。然而这种依赖不足以对 `fts` 作类型检查。我们的模拟交给 `printf` 的是已经分析好的格式字符串。分析格式字符串的负担从类型检查器转给了程序员：得到的是更简单的非依赖类型化，失去的是像 `fts` 那样构建任意转换说明的灵活性。

`printf` 的签名指引着、甚至逼出了它的实现。正如 `PS` 使用了一个辅助类型函数 `PFormat`，`printf` 依靠辅助函数 `interp` 来解释格式描述符。`PFormat` 的结构驱动着 `interp` 的实现：

```haskell
         printf desc = interp desc id

         interp :: Desc a -> (String -> w) -> PFormat a w
         interp (LIT str)  = \k -> k str
         interp INT        = \k -> k . show
         interp CHAR       = \k -> k . \c -> [c]
         interp (x :^ y)   = \k -> interp x (\sx -> interp y (\sy -> k (sx ++ sy)))
```

这个解释器显然是组合式的：一个描述符的解释只取决于该描述符的各个成分，与整体上下文无关。组合性启发我们给 `interp` 在原始描述符上的应用#emph[起名字]：

```haskell
         lit :: String -> (String -> w) -> w   -- 参见 PFormat () w  = w
         lit str = \k -> k str                 -- 也就是 interp (LIT str)

         int :: (String -> w) -> (Int -> w)    -- 参见 PFormat Int w = Int -> w
         int = \k -> k . show                  -- 也就是 interp INT

         char :: (String -> w) -> (Char -> w)  -- 参见 PFormat Char w = Int -> w
         char = \k -> k . \c -> [c]            -- 也就是 interp CHAR
```

并引入组合这些已解释描述符的操作符 `(^)`。这个操作符必须满足等式

```haskell
         interp (desc1 :^ desc2) === (interp desc1) ^ (interp desc2)
```

这立即给出了它的实现

```haskell
         (^)  :: ((String -> t1) -> t) -> ((String -> t2) -> t1) -> (String -> t2) -> t
         (^) x y = \k -> x (\sx -> y (\sy -> k (sx ++ sy)))
```

我们不再把格式描述符写成 `fmtG` 这样的 GADT，而是直接用已解释的原始描述符 `lit`、`int` 和 `char` 写出已解释的描述符 `interp fmtG`：

```haskell
         -- 已解释的描述符：interp fmtG
         fmtI = lit "The value of " ^ char ^ lit " is " ^ int
         -- fmtI :: (String -> w) -> Char -> Int -> w
```

主函数 `printf` 现在接收已经解释好的描述符作为参数，于是它变成

```haskell
         printf' idesc = idesc id
```

其应用示例为

```haskell
         tIr = printf' fmtI 'x' 3
         -- "The value of x is 3"
```

这样我们就推导出了 Danvy 最初的类型安全 `printf` 实现之一。让程序员编写已解释的格式描述符（这里算不上负担：`fmtI` 比 `fmtG` 敲的键还少），我们得到了更为简单的类型化。我们不再需要 GADT `Desc a`；而且，类型函数 `PFormat` 被并入了 `lit`、`int` 等的类型中，不必显式定义。因此，类型安全的 `printf'` 和 `fmtI` 在 Hindley–Milner 系统中就可以定类型。由于解释器 `interp` 被固定了下来，我们也就失去了改换它的能力，即无法再以别的方式解释格式描述符，如分析输入、格式化输出到网络管道等。顺便说一句，如果用类型类对解释器作抽象，我们就重新获得了改变解释器的能力——得到 tagless-final 的类型安全 `printf`。

解释器 `interp` 是以 continuation `k` 传递的风格写成的——这是 `PFormat` 的结构强加给我们的。那个类型函数的最后一个子句

```haskell
         type instance PFormat (a,b) w = PFormat a (PFormat b w)
```

说明格式描述符是依次解释的：先由描述符 `a` 接收并格式化它的参数，然后是描述符 `b`。换句话说，标注 `(a,b)` 在上下文 `w` 中的含义，就是 `a` 在上下文 `(PFormat b w)` 中的含义。人们马上就会想到 CPS。顺便说一句，推断出的 `(^)` 的类型看起来与 Danvy 和 Filinski 为 `shift` 设计的类型与效应系统中字符串拼接的类型一模一样。

总之，我们给出了一个只有在依赖类型系统中才能定类型的 `printf` 的简单例子。这个例子 `fts` 是依赖类型的试金石，能把真正的依赖类型系统与模拟区分开来。我们描述了推导这些模拟的方法——逐步把分析和解释格式字符串的负担从类型检查器转移给程序员——从而从依赖函数走向非依赖的类型函数，最终完全不需要类型函数。对 `printf` 来说幸运的是，表达能力的损失微乎其微，负担也很轻，而且可以说本来就值得承担。

=== 版本

当前版本为 2012 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/typed-formatting/Undp.hs")[`Undp.hs`]（3K） \
本文的完整代码
