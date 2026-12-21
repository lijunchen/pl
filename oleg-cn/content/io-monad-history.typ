#import "../common.typ": *

= 1965 年就已实现的 IO 单子 <oleg-io-monad-history>

#note[原文：#link("https://okmij.org/ftp/Computation/IO-monad-history.html")[IO monad realized in 1965]，作者最后更新于 2021 年 4 月 5 日。]

#note[相关文章：本文集所收的《UNIX shell 中的单子式输入输出》。]

== 引言

单子被证明是在 lambda 演算中表示计算效应（如 IO、可变状态和异常）并对之进行推理的方便工具。特别是，单子让我们能把与求值顺序无关的#emph[化简]同按顺序进行的#emph[执行]清楚地分开［Moggi-Fagorzi-2003］。

“自己动手”的单子教程呈指数式爆炸，不禁让人想到：单子是否也像与之相关的 continuation［Reynolds-1993］一样，注定要被一次又一次地重新发现？人们自然会好奇，第一篇“单子教程”是什么。

一篇讨论范畴论单子与函数式程序设计的旧论文（1994 年）中有一段相关的历史旁注。原来，早在 1965 年，至少已经有一个人完全把握了单子的本质。这个人还发现，可以把控制流变成数据流，从而把命令式的、依赖控制流的计算嵌入到一个演算中。这个人就是 Peter Landin。他 1965 年的论文［Landin-1965］不仅预见了 IO 单子，还预见了 State 单子和 Writer 单子、`call/cc`、延迟求值及其与流的联系。

=== 参考文献

The IO monad is 45 years old \
本文的早期版本，2010 年 12 月 29 日（星期三）01:13:13 -0800 (PST) 发在 Haskell-Cafe 邮件列表上。

== 第一篇单子教程与“可编程的分号”

下面是那段历史旁注，引自［Hill-Clarke-1994］（第 3 节）：

#quote(block: true)[
单子通常被等同于单线程性，因而被当作把命令式特性纳入纯函数式语言的一种技术。范畴论中的单子与单线程性关系不大；保证单线程性的，是复合所强加的顺序。在 Wadler 化的单子中，这是把 Kleisli 星和颠倒的复合捆绑成 bind 运算符的结果。这种联系并不新鲜。Peter Landin 在他的 Algol 60 工作中就用函数复合来建模分号。分号可以看作一个变换状态的运算符，它让机器的状态贯穿整个程序。Peyton-Jones 和 Wadler 的工作绕了一整圈，又回到了 Landin 早先的工作：他们使用 Moggi 的顺序化单子，使真正的副作用能够纳入 print 之类的单子操作之中。这与 Landin 对其共享机的实现相似：在那里，由于函数复合所强加的顺序，`assignandhold` 函数可以对共享机的存储产生副作用。Landin 规定“命令被当作产生空表的函数”［在 Landin 的论文中，`()` 是空表的语法表示］。`assignandhold` 这个命令略有不同，它使 Algol 的复合语句得以处理。该函数以一个存储位置和一个值为参数，对共享机的存储执行赋值，并把所赋的值作为函数的结果返回。由于 Landin 假定的是应用序归约，于是用 `K` 组合子来返回 `()`，而命令则作为 `K` 组合子那个不被使用的参数的副作用得到求值。语句的构成方式，是把这样的命令包在一个以 `()` 为参数的 lambda 表达式中。两条相继的 Algol 60 赋值在 lambda 演算中编码为：

```
        Algol 60        Lambda Calculus
        x:=  2;         ( (\() -> K () (assignandhold x 2)) .
        x:= -3;           (\() -> K () (assignandhold x (-3))) ) ()
```

由于使用了以 `()` 为参数的 lambda，`()` 可以看作经由函数复合贯穿整个程序的“世界的状态”。
]

== 用今天的眼光看 Landin 的 IO 单子

传递 `()` 的这一技巧，在 Landin 论文的第 100 页有完整的描述，清晰得令人惊叹：

#quote(block: true)[语句。每条语句都表示为一个 0 表变换器，即一个以空表为结果的零元函数。它通过副作用实现对当前求值状态的变换。……复合语句被看作函数之积（我们非正式地用中缀的点来表示）。]

不妨对照一个晚近得多的解释［Peyton-Jones-2000］：

#quote(block: true)[IO a 类型的值是一个“动作”，它在执行时可能做一些输入输出，然后交出一个 `a` 类型的值。这是一个令人钦佩的抽象表述，如果此刻它对你几乎毫无意义，我也不会奇怪。那么，下面换一种更具体的方式来看这些“动作”：`type IO a = World -> (a, World)`。这个类型定义是说，IO a 类型的值是一个函数，把它应用于 `World` 类型的参数，就交出一个新的 `World` 以及一个 `a` 类型的结果。这个想法相当以程序为中心：程序以整个世界的状态为输入，交出一个经修改的世界作为结果，修改来自运行程序所产生的效应。［第 5 页］]

Simon Peyton-Jones 接着解释［第 14 页］说，这种函数式的、传递世界的 IO 单子实现，确实就是 GHC 中该单子的实现。于是 IO 单子的操作 `(>>)` 就是函数复合——与 Landin 的表示中一模一样。

两者之间有些差别：`World` 在 GHC 中是抽象的，在 Landin 的论文中则表示为空表 `()`。GHC 让 `World` 一路贯穿下去，而 Landin 的编码则是丢弃 `()` 记号再重新生成它。GHC 采用非严格的求值策略，而 Landin 依赖按值调用：`K` 组合子虽然丢弃其第二个参数的值，但对该参数求值时的副作用照样会发生。

不过，这些差别都是表面上的。Landin 本可以把具体的“世界”表示和 K 组合子的技巧藏起来：定义 `assignandhold' x v = \() -> K () (assignandhold x v)`，把它当作原语使用。复合语句的顺序由函数复合（作为数据流）来保证，因而不依赖于求值策略。

严格说来，我们应当把 `World` 当作抽象数据类型，以免编译器对两个 `World -> World` 函数的复合做优化而重排计算。我们还需要一个额外的约束：`World` 必须线性地使用，这样编译器就不会想去复制产生 `World` 的计算。Landin 的演算由他的共享机导出，保证了这些约束。在 GHC 中，`World` 受到特殊对待，优化器中有一些专门的规则防止复制可约式。

顺带一提，按名调用和按值调用是十年后才在［Plotkin-1975］中、在 Landin 的 ISWIM 的语境下引入的。两种求值策略都有值的概念，都把 lambda 抽象当作值。函数体只有在函数应用于参数时才会求值。Landin 早在 1965 年就明白了这一点：“我们的 Algol 60 模型反复利用 lambda，尤其是 `lambda ()`（以避免一个无关的约束变量），来推迟乃至避免求值。要求一个长度为零的参数表的函数称为零元函数”［第 90 页］。如今我们称之为 thunk。

== Landin 的其他发现

Peter Landin 1965 年的论文还有许多别的发现。读者首先会注意到 `where` 记法。Peter Landin 甚至预见到了 `let` 与 `where` 之争，他说：“在 `let` 和 `where` 之间作选择，唯一的考虑是：把辅助定义写在它所限定的表达式之前还是之后，哪一种相对方便。”

另一段话

#quote(block: true)[不过，输入输出设备可以建模为具名的表，并配以一些特殊的、颇受限制的函数。……写操作建模为一个过程，它作用于一个表，并在表尾附加一段由其他变量导出的新内容。（或者，也可以设计一种纯函数式的做法，把变换后的表包含在结果之中。）]

也预见了 State 单子和 Writer 单子。

在关于流的一节中，Landin 写道：

#quote(block: true)[这种对应［head/tail/cons 的定律］服务于两个相关的目的。它使我们能对表进行操作（如生成表、对表做映射、连接表），而不必使用中间结果表的“外延的”、逐项的表示；它也使我们能把指定表中各项的表达式的求值推迟到真正需要的时候。我们这里关心的是后者。……［以及脚注 6］看来，在流变换器中，我们得到了 Conway 所谓“协程”的一个函数式对应物。]

== 参考文献

- P. J. Landin. (1965) A correspondence between ALGOL 60 and Church's lambda notation \
  Communications of the ACM, 8(2):89-101, February 1965 \
  （第 2 部分载于 CACM Vol 8(2) 1965，第 158–165 页）
- Eugenio Moggi and Sonia Fagorzi. (2003) A Monadic Multi-stage Metalanguage \
  Proc. FoSSaCS 2003: Foundations of Software Science and Computational Structures, LNCS 2620, pp. 358--374
- Jonathan M. D. Hill and Keith Clarke. (1994) An Introduction to Category Theory, Category Theory Monads, and Their Relationship to Functional Programming
- John C. Reynolds. (1993) The Discoveries of Continuations \
  Lisp and Symbolic Computation, v6, N3-4, pp. 233--247
- Simon L. Peyton Jones. (2000) Tackling the Awkward Squad: monadic input/output, concurrency, exceptions, and foreign-language calls in Haskell \
  Marktoberdorf 2000 暑期学校的教程
- Gordon D. Plotkin. (1975) Call-by-Name, Call-by-Value and the lambda-Calculus. Theoretical Computer Science, v1, N3, pp. 125--159
