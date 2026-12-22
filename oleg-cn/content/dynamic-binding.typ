#import "../common.typ": *

= 动态绑定、绑定求值上下文与（定界）控制效应 <oleg-dynamic-binding>

#note[原文：#link("https://okmij.org/ftp/Computation/dynamic-binding.html")[Dynamic binding, binding evaluation contexts, and (delimited) control effects]，作者最后更新于 2025 年 7 月 1 日。原页面是一组短文的合集，各节注明了各自的版本。]

#note[原页面的目录还链接了以下几篇别处的文章：#link("https://okmij.org/ftp/continuations/stack-env.html")[Implementing lexical binding in terms of dynamic binding]（通过捕获动态环境，用动态绑定实现词法绑定；已收入本文集的《以栈作变量绑定环境：借动态绑定实现词法绑定，严格的与惰性的》）；#link("https://okmij.org/ftp/Computation/var-effect/index.html#paper")[Free Variable as Effect, in Practice]（在函数定义处对应用求值，借助动态绑定实现词法绑定）。“作为效应的 lambda”，即词法绑定与动态绑定的对偶，见本文集所收的《产生效应》。]

沿用 Moreau（HOSC 1998）的说法，我们把这样的变量称为#emph[动态变量]：它与值的关联只存在于某个表达式的动态范围之内，即控制仍停留在该表达式内部的期间。如果同一变量同时存在多个关联，则最新的那个起作用。这样的关联称为#emph[动态绑定]。说到具有动态范围的变量的不定作用域时，用#emph[动态作用域]一词较为方便。动态变量的例子有异常处理器和效应 handler、`stdin`，以及（对移动代码而言的）`hostname`。有了这个抽象的规格说明，动态绑定可以用许多方式实现：给每个函数添加一个环境参数（所谓环境传递风格）、使用全局可变单元（浅绑定）、代数效应，等等。

动态变量也称为“流体变量”（fluid variable）或“参数”（parameter）。关于动态绑定的历史、术语以及详尽的动机，请参阅

#quote(block: true)[
Luc Moreau: A Syntactic Theory of Dynamic Binding \
Higher-Order and Symbolic Computation, 11, 233-279 (1998)
]

== 定界动态绑定

在许多场合，包括 Web 应用、数据库游标和移动代码，动态绑定与#emph[定界]控制都要一起使用。我们考察这一对语言特性，说明它们相互作用的语义既没有良好的定义，又不足以表达这些用途。

我们解决了这个悬而未决的微妙问题。我们形式化了一个有类型的语言 `DB+DC`，它结合了动态绑定演算 `DB` 和定界控制演算 `DC`。我们从理论和实践两方面论证，它的语义应当以#emph[定界动态绑定]为基础：

- 捕获定界 continuation 时，所封闭的是动态环境的#emph[一部分]，而不是全部，也不是一点不取；
- 恢复所捕获的 continuation 时，是对动态环境加以#emph[补充]，而不是替换它或沿用它。

我们给出了从 `DB+DC` 到 `DC` 的一个保持类型、保持归约的翻译，从而证明定界控制可以#emph[宏表达]动态绑定。我们用这个翻译在 Scheme、OCaml 和 Haskell 中实现了 `DB+DC`。

我们给 `DB+DC` 扩充了可变的动态变量，以及一种机制：不仅能取得动态变量最新的绑定，还能取得更早的绑定。这一机制提供了栈检查，以及（更一般地）把执行上下文当作归纳数据结构来做折叠的能力。

这篇论文回应了 Moreau 的呼吁：“一个统一 continuation、副作用和动态绑定的框架”。我们的定界动态绑定是一种新的、有用的抽象形式——对动态环境的一部分作抽象，正如 lambda 让我们对词法环境的一部分作抽象。

这是与单中杰（Chung-chieh Shan）和 Amr Sabry 的合作研究。

=== 版本

当前版本为 1.1，2006 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/DBplusDC/DDBinding.pdf")[`DDBinding.pdf`]（269K） \
Delimited Dynamic Binding. Proceedings of the ICFP 2006, pp. 26-37.

见后文“动态变量加定界控制：定义不良，出人意料”一节。

== 实现

定界动态绑定——即与控制效应相协调的动态绑定——的大多数实现，都是用定界控制或（代数）效应来实现动态绑定操作的。最后我们也展示相反的途径：让效应或定界控制感知原生的动态环境。下面的代码除了实现之外，还包含大量动态绑定与定界控制混用的例子——它们现在都具有 DB+DC 语义下所预期的行为。

=== OCaml

#link("https://okmij.org/ftp/Computation/DBplusDC/caml-dynvar.ml")[`caml-dynvar.ml`]（8K） \
OCaml 5.0 之前的动态变量，借助定界 continuation（delimcc 库）实现

#link("https://okmij.org/ftp/ML/index.html#dynvar")[(Delimited) Dynamically scoped variables in OCaml post 5.0]（已收入本文集的《ML 程序设计》） \
用代数效应实现

=== Scheme

#link("https://okmij.org/ftp/Computation/DBplusDC/new-parameters.scm")[`new-parameters.scm`]（8K） \
用定界控制重新实现参数对象（即动态变量）。代码需要记录以及下面的 cc-ref.scm。

#link("https://okmij.org/ftp/Computation/DBplusDC/cc-ref.scm")[`cc-ref.scm`]（6K） \
#link("https://okmij.org/ftp/Computation/DBplusDC/cc-ref-tests.scm")[`cc-ref-tests.scm`]（5K） \
Dybvig、Sabry、Peyton-Jones 的定界 continuation 接口，用 R5RS 加记录实现

=== Haskell

#link("https://okmij.org/ftp/Computation/DBplusDC/Dynvar.hs")[`Dynvar.hs`]（6K） \
Haskell 中的动态变量，建立在 Dybvig、Sabry、Peyton-Jones 的定界 continuation 单子框架之上

=== 借助动态环境的定界控制

如果某个程序设计语言系统已经有原生的动态绑定，并在其上提供某些操作（捕获与拼接），就可以原样使用它，转而让定界控制感知动态环境，随 continuation 一起捕获并重新实例化动态环境。

到目前为止，只有 Scheme48 在其原生的动态环境上提供了必要的操作（捕获与拼接）。

#link("https://okmij.org/ftp/Computation/DBplusDC/new-shift.scm")[`new-shift.scm`]（10K） \
Scheme48 专用的代码。它实现的 shift/reset，就 Scheme48 原生的动态变量#emph[和] dynamic-wind 而言，其行为现在符合 DB+DC 中的预期。

=== 版本

当前版本为 2006 年 6 月。

== 捕获与恢复动态环境

定界动态绑定的这一扩展让我们能捕获（具体化）当前的动态环境。所捕获的动态环境以后可以反射回去：加到当前环境之上。（我们本可以做完全的替换；不过对主要的应用——为词法绑定建模——来说，加上去就够了，而且可以通用地实现。）

这一扩展可以针对具体的动态绑定实现专门实现：例如，如果动态绑定是通过环境传递翻译实现的，捕获与恢复就很直接。如果动态绑定是用定界控制或代数效应实现的，也可以用效应来捕获环境。捕获与恢复还可以用普通的动态绑定通用地实现。

应用：

- #link("https://okmij.org/ftp/continuations/stack-env.html")[Implementing lexical binding in terms of dynamic binding]（已收入本文集的《以栈作变量绑定环境：借动态绑定实现词法绑定，严格的与惰性的》）
- #link("https://okmij.org/ftp/tagless-final/cookbook.html#simple-staging")[A surprisingly simple implementation of staging]（已收入本文集的《tagless-final 风格：应用与例子》）

=== 参考文献

#link("https://okmij.org/ftp/ML/dynvar_ext.mli")[`dynvar_ext.mli`]（\<1K） \
#link("https://okmij.org/ftp/ML/dynvar_ext.ml")[`dynvar_ext.ml`]（2K） \
通用地捕获与恢复动态环境。

#link("https://okmij.org/ftp/ML/vdynvar_ext.ml")[`vdynvar_ext.ml`]（4K） \
测试代码，同时演示了一个示例应用：用动态绑定实现词法绑定。

== 打印剪枝后的树的大纲

这个实际问题是 LtU 用户“rici”提出的：“有一棵带标签的树

```ocaml
        type 'a tree =
           Leaf of string * 'a | Branch of string * 'a tree list
```

它可能对应一个普通的文件系统……其中叶子是文件，分支是目录。要求生成这棵树的大纲视图，只显示满足某个谓词函数的那些叶子，以及到达这些叶子所必需的分支。……我觉得这个问题很有意思，部分原因是它很实用（我最初的实现是要生成一个 Apache 配置文件的视图，只显示与某个给定模块相关的指令）……”

我们给出这个问题的一个 Θ(树深) 空间的解法，用的是动态绑定，外加一个访问动态变量前一个绑定的扩展。这个扩展 `dupp` 是我们为 OCaml、Haskell 和 Scheme 编写的动态绑定库的一部分。它让我们能把执行上下文当作归纳数据结构来做折叠。

=== 版本

当前版本为 2006 年 12 月 6 日。

=== 参考文献

#link("https://okmij.org/ftp/ML/pruned-tree-outline.ml")[`pruned-tree-outline.ml`]（5K） \
带注释的 OCaml 代码，末尾附有例子和测试运行的输出。

见前面“定界动态绑定”一节：其中有我们扩展后的动态绑定库的描述及其源代码。`dupp` 扩展在论文 6.2 节中描述，并在“nub”例子中加以演示。

== 求值上下文中的可变绑定：动态绑定的形式化

我们演示可变动态绑定在直接风格语义中的一个机械化形式化，它不用环境传递或状态传递，而是依靠求值上下文来扮演动态环境这一突出的双重角色。

我们的语言是《Delimited Dynamic Binding》论文图 1 和第 2 节中定义的 `DB`，即带可变的动态作用域变量的简单类型 lambda 演算。该语言基于 Moreau 的动态绑定语法理论，我们给它加上了一个可靠的类型系统。我们对类型安全的形式化，使用的正是 Moreau 所发表的归约语义，即他论文中的图 6。我们的类型系统是常规的，只是判断以签名 `Sigma` 为参数，它把每个动态变量与其类型关联起来。这个类型系统并不阻止访问未绑定的动态变量，这与现有的实践相符。

我们的 Twelf 代码紧紧遵循《Syntactic Approach to Type Soundness》的小步方法，包括上下文、聚焦与定位可约式。求值上下文被建模为元层的函数。值得注意的复杂之处在于，上下文与前值相互依赖，因此 `pre-val` 和 `focus` 两个函数是相互递归的。另一处复杂之处是，我们的类型系统特意允许一个类型正确的表达式试图访问未绑定的动态变量，从而导致错误。这反映了大多数使用动态变量的实际系统的行为。我们必须为这种出错行为建模，并在进展性证明中考虑到它。

我们的形式化揭示了#emph[类型上下文]中的词法变量与#emph[求值上下文]中的动态（可变）变量之间深刻的相似性。

与单中杰合作完成。

=== 版本

当前版本为 1.2，2006 年 9 月 20 日。

=== 参考文献

#link("https://okmij.org/ftp/formalizations/db-lang.elf")[`db-lang.elf`]（23K） \
带注释的 Twelf 代码

Mechanising dynamic binding \
2006 年 9 月 20 日（星期三）14:43:52 EDT 发在 POPLmark 邮件列表上的消息

== Haskell 的“隐式参数”不是动态作用域的

Haskell 的隐式参数常被看作类似于动态作用域的变量，比如 Common Lisp 的“special”变量、Scheme 的 `current-input-port`、`stdin`，以及许多语言中的异常处理器。然而必须认识到，隐式参数并没有真正的动态作用域，下面的代码说明了这一点。

```scheme
        (let ((p (make-parameter #f)))
          (let ((x
                  (parameterize ((p 1))
                    (lambda () (+ (p) 1)))))
            (parameterize ((p 2)) (x))))
```

这段 Scheme 代码使用了参数对象（SRFI-39），有些 Scheme 系统原生地实现了它。这段代码求值为 3。与之等价的 Haskell 代码

```haskell
        let x = (let ?p = 1 in (\ () -> ?p + 1)) in let ?p = 2 in x()
```

得到的值是 2。

=== 版本

当前版本为 2005 年春。

== 动态变量加定界控制：定义不良，出人意料

演示动态变量与 shift/reset（通过原生的 continuation 捕获或 CPS 实现）之间定义不良的相互作用。

=== Scheme

#link("https://okmij.org/ftp/Computation/DBplusDC/dynvar-via-exc.scm")[`dynvar-via-exc.scm`]（6K） \
用异常和 call/cc 实现动态变量的 R5RS 代码，演示了定义不良的相互作用。这段代码与下面的 dynvar.sml 直接对应。

#link("https://okmij.org/ftp/Computation/DBplusDC/dynvar-shift-srfi.scm")[`dynvar-shift-srfi.scm`]（8K） \
另一段 R5RS 代码，与上面的类似。它使用 SRFI-39 动态变量的参考实现。代码跟踪 dynamic-wind 动作的调用，另外还测试了动态变量与基于 shift 的“线程”。

#link("https://okmij.org/ftp/Computation/DBplusDC/dynvar-scheme48-problem.scm")[`dynvar-scheme48-problem.scm`]（4K） \
使用同一个 Scheme 实现 Scheme48 所提供的动态变量（又名 fluid）和定界 continuation。这是 Scheme48 专用的代码。

#link("https://okmij.org/ftp/Computation/DBplusDC/dynvar-shift-petite.scm")[`dynvar-shift-petite.scm`]（3K） \
与 dynvar-shift-srfi.scm 中的例子相同，只是改用（Petite）Chez Scheme 对参数对象的原生实现。这是 Chez 专用的代码。

#link("https://okmij.org/ftp/Computation/DBplusDC/trampoline-petite.scm")[`trampoline-petite.scm`]（5K） \
shift 和 reset 的两个等价实现（用与不用蹦床）在有动态变量时，行为有可观察到的差别。这段代码使用（Petite）Chez Scheme 对参数对象的原生实现。

#link("https://okmij.org/ftp/Computation/DBplusDC/shift-reset.scm")[`shift-reset.scm`]（2K） \
shift/reset 的 Danvy/Filinski 实现，送给 Scheme48 作者们的圣诞礼物。上面大部分 Scheme 代码都用到它。

=== SML

#link("https://okmij.org/ftp/Computation/DBplusDC/dynvar.sml")[`dynvar.sml`]（4K） \
用异常和 call/cc 实现动态变量。演示它与 shift/reset 之间定义不良的相互作用。

#link("https://okmij.org/ftp/Computation/DBplusDC/control.sml")[`control.sml`]（\<1K）

#link("https://okmij.org/ftp/Computation/DBplusDC/escape.sml")[`escape.sml`]（\<1K） \
shift 和 reset：见 Filinski 的博士论文

#link("https://okmij.org/ftp/Computation/DBplusDC/sources.cm")[`sources.cm`]（\<1K） \
运行代码所用的 Compilation Manager 工程。在 SML/NJ 提示符下输入：`CM.make "sources.cm";`

=== Haskell

#link("https://okmij.org/ftp/Computation/DBplusDC/reader.hs")[`reader.hs`]（9K） \
在 Haskell 中，动态绑定由环境单子 `Reader` 支持。我们演示单子变换器 `ReaderT` 与（定界）continuation 单子变换器之间的各种相互作用。我们观察到，某些常见的代码模式根本无法用单子变换器机制来表达，因为没有哪种 `ReaderT` 层与 `CC` 层的（静态）组合能办到。

=== 更贴近实际、更微妙的例子

这些贴近实际的例子表明，定界 continuation 和动态作用域变量的常见实现所具有的不良行为，是多么容易碰到。按常见方式实现的这两个特性，其相互作用没有良好的定义。

#link("https://okmij.org/ftp/Computation/DBplusDC/chez-extended-ex.scm")[`chez-extended-ex.scm`]（4K） \
（Petite）Chez 专用的代码，用 Chez 原生的参数对象控制对象的打印。对于某些明明处在参数化的动态作用域之内的打印表达式，参数化却可能失效。

#link("https://okmij.org/ftp/Computation/DBplusDC/exceptions-shift.scm")[`exceptions-shift.scm`]（7K） \
Scheme48 专用的代码，使用 Scheme48 提供的定界 continuation 和异常处理形式（后者又依赖动态变量）。不良行为表现为未能捕获输入输出异常并执行清理动作。

=== 版本

当前版本为 2006 年 7 月。

== 带动态绑定的简单类型 lambda 演算不是强正规化的

简单类型 lambda 演算具有强正规化性质：任何项的归约序列都会终止。然而，如果像上面的语言 `DB` 那样加入（有类型的）动态变量，强正规化性质就不再成立。确实，下面这个项（用 OCaml 动态绑定库写成）本质上就是 `fun () -> Omega`：它推断出的类型是 `unit -> 'a`，因此对 `loop ()` 求值会永远循环下去。

```ocaml
        let loop () =
          let p = dnew () in
          let delta () = dref p () in
          dlet p delta delta
```

Moreau 曾在另一种设定下证明，动态绑定给语言带来了新的表达力；这个项大概是该结果最简单的证明。

=== 版本

当前版本为 2006 年 9 月 29 日。

=== 参考文献

见前面“定界动态绑定”一节：引入 `DB` 演算（带动态绑定的简单类型 lambda 演算）的论文。
