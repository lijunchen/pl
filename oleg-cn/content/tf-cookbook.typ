#import "../common.typ": *

= tagless-final 风格：应用与例子 <oleg-tf-cookbook>

#note[原文：#link("https://okmij.org/ftp/tagless-final/cookbook.html")[Tagless-Final Style: Applications and Examples]，作者最后更新于 2024 年 2 月 14 日。]

本页收集用有类型的 final（“tagless-final”）风格实现的例子和示例 DSL。

- 简单得出人意料的分阶段实现
- 从 lambda 到 SKI：换个角度看老翻译
- #link("https://okmij.org/ftp/tagless-final/sharing/index.html")[表达共享]（已收入本文集的《在嵌入式 DSL 中实现显式共享与发现隐式共享》）
- #link("https://okmij.org/ftp/tagless-final/nondet-effect.html")[不用单子的效应：非确定性]（已收入本文集的《不用单子的效应：非确定性——回到元语言》）——嵌入带效应的 DSL
- #link("https://okmij.org/ftp/meta-programming/tutorial/")[兼顾抽象与高性能：MetaOCaml 的做法]（已收入本文集）
- #link("https://okmij.org/ftp/ML/index.html#DSLs")[以 tagless-final 风格嵌入 OCaml 的 DSL 索引]（已收入本文集的《ML 程序设计》）
- #link("https://okmij.org/ftp/tagless-final/Compiler/index.html")[编译器：逐步构造，完全采用 tagless-final 风格]（已收入本文集的《逐步构造可扩展的编译器》）
- #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html#tf")[带数组、循环和可变变量的类 C DSL]（已收入本文集的《从较高级的语言生成低级代码》）及其到 C 的编译
- 用纯粹、普通的 OCaml 实现的#link("https://okmij.org/ftp/meta-programming/genletrec/index.html#impl")[带 let、letrec 和相互 letrec 插入的嵌入式两阶段 DSL]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》）
- #link("https://okmij.org/ftp/tagless-final/datatypes.html")[代数数据类型与模式匹配]（已收入本文集）
- #link("https://okmij.org/ftp/tagless-final/datatypes.html#data-type")[度量严格性]（已收入本文集的《代数数据类型与模式匹配》），或者说 fold 的性能
- 数学排版
- 作为嵌入式 DSL 的#link("https://okmij.org/ftp/typed-formatting/index.html#DSL-FIn")[类型安全的格式化 IO（printf 与 scanf）]（已收入本文集的《类型安全的函数式格式化 IO》）：final 的视角
- 代数效应与 handler 的 DSL
- #link("https://okmij.org/ftp/meta-programming/implementations.html#meta-haskell")[Tagless-Staged：迈向 MetaHaskell 的一步]（已收入本文集的《分阶段程序设计的语言与系统：设计与实现》）
- #link("https://okmij.org/ftp/meta-programming/calculi.html#refined-classif")[用可变单元生成类型安全、作用域安全的代码]（已收入本文集的《细化的环境分类器：用可变单元生成类型安全、作用域安全的代码》）：一个分阶段演算的 tagless-final OCaml 嵌入，该演算的类型系统相当复杂，类似 MLF
- #link("https://okmij.org/ftp/meta-programming/mutable-var.html#formalities")[带引用类型、指针和可变变量的 DSL]（已收入本文集的《可变变量与引用类型：揭开左值的面纱，劝大家别再用它》）：把类 OCaml 的引用类型变量翻译成类 C 的可变变量
- #link("https://okmij.org/ftp/tagless-final/semantics.html")[求值器、正规化器、归约器：从指称语义到操作语义]（已收入本文集）
- 普通的与一遍的 CPS 变换
- 类型导向的部分求值
- 以求值次序为表达式的参数：按名调用、按值调用、按需调用
- 线性与仿射 lambda 演算
- 用 de Bruijn 层级嵌入 lambda 演算
- #link("https://okmij.org/ftp/gengo/LG-algebra.html")[把 Lambek 文法作为嵌入式 DSL：语义学家的工具]（已收入本文集）
- #link("https://okmij.org/ftp/gengo/NASSLLI10/")[Lambda：句法与语义的终极接口]（已收入本文集）
- Lambek 演算
- #link("https://okmij.org/ftp/gengo/transformational-semantics/index.html")[变换语义（TS）：把句法逐步变换为语义]（已收入本文集）
- 借 finally tagless 解释器在 C\# 中实现移动代码

== 代数效应与 handler 的 DSL

论文《Not by equations alone》提出了一个实际可用的效应演算，给出了它的指称语义，并用它来推理和优化一些带非确定性和状态的程序，这些程序有意思，也不平凡。

这个演算以 tagless-final 风格嵌入纯 OCaml 实现。论文中所有的例子都是用这个实现运行的，导出的等式定律也是用它测试的。读者可以用它对（多种）代数效应做进一步的实验和推理。

=== 参考文献

#link("https://okmij.org/ftp/Computation/eff-calculus.ml")[`eff-calculus.ml`]（27K） \
实现，附许多例子

#link("https://okmij.org/ftp/Denotational.html#exteff")[Not by Equations Alone: Reasoning with Extensible Effects]（已收入本文集的《为语义一辩》）

== 普通的与一遍的 CPS 变换

我们演示普通的按值调用 continuation 传递风格（CPS）变换，以及不产生管理性的可约式的按值调用 CPS 变换。两者都确保产生良类型的项，而且#emph[显然]是全的。

这里的目标不是对 tagless-final 项求值、查看或序列化，而是把它变换成另一个项。结果是一个 tagless-final 项，可以用多种方式解释：求值、查看，或者再变换一次。很自然地，我们要求良类型的项变换的结果也是良类型的。在 tagless-final 方法中，这个要求自动满足：毕竟，能表达的只有良类型的项。我们提出一个更严格的要求：变换必须是全的。特别地，变换处理了源项的所有可能情形，这一点必须在语法上一目了然。覆盖的完整性要清楚到元语言的编译器无须借助额外的工具就能看出来。

对 tagless-final 项唯一能做的事是解释它们，所以 CPS 变换器写成解释器的形式。它解释源项，产生变换后的项，而后者又可以用许多方式解释。特别地，这些项可以再由 CPS 变换器解释一次，得到 2-CPS 项。不出所料，CPS 变换器是可以复合的。

CPS 变换有一处特别的麻烦：结果的类型与源项的类型不同。CPS 变换不仅翻译项，还翻译类型。而且，基本类型与箭头类型的翻译方式不同。要表达 CPS，我们需要的解释器不仅要给项赋予意义，还要给类型赋予意义。特别地，函数类型表示什么，应当由具体的解释器决定。原来，现有的 tagless-final 框架胜任这项任务：借助类型族，我们终究可以定义一个 Symantics 的实例，把源类型解释为 CPS 变换后的类型。

普通的（Fischer 或 Plotkin 的）CPS 变换会引入许多管理性的可约式，使结果难以阅读。Danvy 和 Filinski 提出了一遍的 CPS 变换，它依靠元语言来消除管理性的可约式。一遍的 CPS 变换可以看作 normalization-by-evaluation 的一个例子。

#link("https://okmij.org/ftp/tagless-final/course/CPS.hs")[`CPS.hs`]（10K） \
普通的与一遍的 CPS 变换及其复合

#link("https://okmij.org/ftp/tagless-final/course/TTFdBHO.hs")[`TTFdBHO.hs`]（2K） \
最简单的 tagless-final 变换器：从基于 de Bruijn 索引的 Symantics 变换到基于高阶抽象语法的 Symantics

Olivier Danvy and Andrzej Filinski. Representing Control: A Study of the CPS Transformation. \
Mathematical Structures in Computer Science, 1992.

== 简单得出人意料的分阶段实现

我们给出一个分阶段语言的嵌入，它直截了当得出人意料，可以看作 MetaOCaml 的一个简单版本。实际上，MetaOCaml 的引用（quotation）和拼接可以用最直接的方式翻译成我们的语言。这个语言支持开放的引用（允许生成的代码片段中出现自由变量）和跨阶段持久性。

这个分阶段语言以 tagless-final 风格嵌入 OCaml，形式是签名 `Code` 及其三个实现：`CodeReal`（用普通 OCaml 实现）、`CodeSting`（通过字符串生成代码）和 `CodeCode`（用 MetaOCaml 实现）。`CodeReal` 实现用普通的、不分阶段的 OCaml 表示分阶段演算，体现了一种#emph[去阶段翻译]。与文献中描述的其他去阶段翻译相比，它要简单好几个数量级，不需要任何花哨的类型或类型层面的运算。这个分阶段语言还可以扩展，以支持多态的 `let`。

=== 版本

当前版本为 2017 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/let-insertion.pdf")[`let-insertion.pdf`]（225K） \
Generating Code with Polymorphic let: A Ballad of Value Restriction, Copying and Sharing \
Electronic Proceedings in Theoretical Computer Science (EPTCS) 241, 2017, pp. 1-22 (Post-Proceedings ML/OCaml 2015) #link("http://dx.doi.org/10.4204/EPTCS.241.1")[DOI: 10.4204/EPTCS.241.1] \
论文第 3.1 节以生成代码的组合子的形式描述了一个分阶段演算，以及把 MetaOCaml 的引用和拼接翻译成该演算的方法。这一节还表述了这个翻译的正确性性质。

#link("https://okmij.org/ftp/meta-programming/polylet.ml")[`polylet.ml`]（17K） \
把分阶段语言嵌入 OCaml 的 OCaml 代码，以及几个例子

#link("https://okmij.org/ftp/meta-programming/calculi.html#metafx")[Closing the Stage: From Staged Code to Typed Closures]（已收入本文集的《可靠的代码生成：定义、模型、挑战》） \
先前那个复杂得多的去阶段翻译

#link("https://okmij.org/ftp/meta-programming/implementations.html#meta-haskell")[Tagless-Staged: a step toward MetaHaskell]（已收入本文集的《分阶段程序设计的语言与系统：设计与实现》） \
#link("https://okmij.org/ftp/meta-programming/calculi.html#refined-classif")[Type- and Scope-Safe Code Generation with Mutable Cells]（已收入本文集的《细化的环境分类器：用可变单元生成类型安全、作用域安全的代码》） \
一个分阶段演算在 Haskell 和 OCaml 中的 tagless-final 嵌入，该演算的类型系统相当复杂，类似 MLF。即使有效应，这个类型系统也能确保生成的代码是作用域安全的。

== 数学排版

Jacques Carette 提出了一个问题：设计一个用于数学排版的嵌入式 DSL，支持下标、上标、表格、分数以及其他标准功能。这个语言必须支持一个#emph[可扩展的]字形集合，比如希腊字母和特殊字符。以后应当能添加更多的字形，就像在 LaTeX 中‘使用’`stmaryrd` 等宏包那样。添加新字形不应以任何方式影响已有的文档。另一个要求是渲染器（格式化器）的集合也要可扩展，比如纯文本、LaTeX、HTML+MathML 等。以后应当能添加新的格式化器，而无须重写甚至重新编译已有的文档。格式化器不必支持所有的排版功能或字形。然而，试图用不合适的格式化器渲染文档时，应当报类型错误。

如附带的代码所示，tagless-final 方法看来能轻松满足所有这些要求。

=== 版本

当前版本为 2016 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/MathLayout.hs")[`MathLayout.hs`]（5K） \
勾勒排版语言嵌入的 Haskell 代码，带 LaTeX 和 HTML 后端

== 从 lambda 到 SKI：换个角度看老翻译

我们介绍一种把 lambda 演算表达式编译成 SKI 组合子的技术。众所周知的括号抽象基于（语法上的）项重写；我们的算法则不同，它依靠一个特别选定的、关于一般开放 lambda 项的#emph[组合式]语义模型。闭 lambda 项的意义就是对应的 SKI 组合式。无论是简单类型的项还是单一类型（unityped）的项，意义的推导都与类型推导一一对应。也可以把这个算法看作一个代数，或者 lambda 项的一个非标准求值器（也就是指称语义）。

这个算法实现为一个 tagless-final 编译器，编译以 DSL 形式嵌入 OCaml 的（单一）类型 lambda 演算。它保持类型，这一点连 OCaml 都看得清清楚楚。算法及其实现的正确性也就一目了然了。

我们的算法很容易优化。特别地，它的输出规模和运行时间都可以做到与输入的 de Bruijn 索引项的规模（即所有构造子的个数）成线性关系。

=== 版本

当前版本为 2018 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/ski.pdf")[`ski.pdf`]（354K） \
2018 年 5 月 9 日在 FLOPS 2018（日本名古屋）上报告的论文，发表于 Springer 的 LNCS 10818，pp. 33-50，2018 \
#link("http://doi.org/10.1007/978-3-319-90686-7_3")[doi:10.1007/978-3-319-90686-7_3]

#link("https://okmij.org/ftp/tagless-final/skconv.ml")[`skconv.ml`]（34K） \
论文附带的完整代码 \
代码给出了基本的 SKI 翻译和论文中描述的所有优化，还有几个解释器。

== 线性与仿射 lambda 演算

有人也许以为，只有类型系统是 Haskell 类型系统的子集的 DSL 才能嵌入 Haskell。为了打消这种印象，我们演示如何忠实地嵌入有类型的#emph[线性] lambda 演算：每个约束变量都必须在抽象体中恰好引用一次。和以前一样，能表示的只有良类型、良构的项。如果试图表示的项中某个约束变量被引用多次——或者像 K 组合子那样一次也没被引用——作为元语言的 Haskell 会把它当作类型错误而静态地拒绝。

我们在前面讲过的、用 de Bruijn 索引嵌入普通简单类型 lambda 演算的基础上构建。类型为 `a` 的对象项表示为类型为 `repr h a` 的值，其中二元类型构造子 `repr` 是类 `Symantics` 的成员。这里 `h` 代表类型环境，它给项的自由变量（‘假设’）指派类型。线性 lambda 演算把约束变量看作代表资源；引用一个变量就消耗掉这份资源。我们用类型环境来跟踪资源的状态：可用或已消耗。于是类型环境成了#emph[类型状态]。我们沿用#link("https://okmij.org/ftp/Computation/monads.html#param-monad")[Variable (type)state ‘monad’]（已收入本文集的《Haskell 等语言中的单子》）中描述的方法。

我们用类型为 `repr hi ho a` 的 Haskell 值表示线性 lambda 项，其中 `hi` 代表对项求值之前的变量状态，`ho` 代表对项求值之后的状态。更确切地说，`hi` 和 `ho` 是变量状态的类型。我们可以静态地确定这些类型，从而确定变量的状态：和往常一样，类型检查器做的是抽象解释。在我们的 tagless-final 编码中，`lam` 的类型如下：

```haskell
lam :: repr (F a,hi) (U,ho) b  -> repr hi ho (a->b)
```

只要抽象体 `e` 的类型为 `repr (F a,hi) (U,ho) b`，表达式 `(lam e)` 的类型就是 `repr hi ho (a->b)`。也就是说，在添加了一个类型为 `a` 的项的环境中，抽象体必须产生类型为 `b` 的值。抽象体必须消耗位于环境顶部的项，把环境第一个单元的类型从 `F a` 改为 `U`（已使用的变量的类型）。

只需稍作修改，线性 lambda 演算的嵌入就变成了仿射 lambda 演算的嵌入，后者允许忽略约束变量。K 组合子于是可以表达了。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/LinearLC.hs")[`LinearLC.hs`]（11K） \
带注释的代码，定义了有类型的线性 lambda 演算及其两个解释器，一个对线性 lambda 项求值，一个显示它们。后面我们又加入了一般的抽象，对约束变量的使用不加任何限制。

Jeff Polakow: Embedding a full linear Lambda calculus in Haskell \
Proceedings of the ACM SIGPLAN Haskell Symposium, 2015, pp. 177-188. \
Polakow 的 tagless-final 线性 lambda 演算解释器依靠高阶抽象语法，而不像 `LinearLC.hs` 那样用 de Bruijn 索引。他实现了带加性连接词和单位元的完整线性 lambda 演算。

== 用 de Bruijn 层级嵌入 lambda 演算

我们给出用 de Bruijn #emph[层级]表示的简单类型纯 lambda 演算的 tagless-final 嵌入。de Bruijn 索引演算可以嵌入；de Bruijn 层级演算则不同，人们原以为没有类型层面的函数就无法嵌入它，而这就把 OCaml 和许多别的语言排除在外了。

在 lambda 演算的标准（最初的）表述中，变量用符号名（字符串）表示；绑定位置‘lambda’上标着它所绑定的变量名。de Bruijn 的洞见是用整数——‘无名哑元’——代替名字，用嵌套 lambda 序列中的位置来标识对应的绑定出现。de Bruijn 索引‘由内向外’数位置（于是索引 0 指向最内层的 lambda），而 de Bruijn 层级沿相反的方向数（于是最外层的 lambda 处在层级 0）。例如，S 组合子在有名记法中写作 `\f\g\x. (f x) g x`#footnote[译注　原文如此。S 组合子应为 `\f\g\x. f x (g x)`，与后面给出的两种 de Bruijn 记法一致。]，在 de Bruijn 索引记法中写作 `lam lam lam 2 0 (1 0)`，在 de Bruijn 层级记法中写作 `lam lam lam 0 2 (1 2)`。有了索引或层级，就不必再给绑定位置加标签了，最主要的是不再需要 α 转换。比较项时无须重命名任何东西。

在索引记法中，`lam 0` 表示恒等函数——不论这个项单独出现，还是作为更大的项的一部分出现，比如 `lam lam ((lam 0) (1 0))`（即 `\f\x. (\z.z) (f x)`）。相反，de Bruijn 层级项天生不是模块化的：恒等函数单独出现时表示为 `lam 0`，而在 `\f\x. (\z.z) (f x)` 中，同一个恒等子项记作 `lam 2`。另一方面，项 `\x\f. (\y\g. g y z) (f x)`#footnote[译注　从两种记法看，这里的 `z` 应为 `x`，即 `\x\f. (\y\g. g y x) (f x)`。] 在索引记法中写成 `lam lam (lam lam (0 1 3)) (0 1)`。由最外层 lambda 绑定的变量 `x` 视其在项中出现的位置，或记作 `1`，或记作 `3`。同一个项用层级记法写成 `lam lam (lam lam (3 2 0)) (1 0)`，可以看出同一个变量的所有出现都用同一个整数表示。所以 de Bruijn 层级项要好读得多。

然而，索引记法的项要好嵌入得多。演算的定型规则（`z` 和 `lam` 的规则）给了我们提示：

```
t, G |- z : t     t, G |- e : t'
                  ------------------
                  G |- lam e : t->t'
```

类型环境 `G` 是一个有序序列（一个表）；`lam` 把参数类型压到表的顶部，`z`（索引为 0 的变量）从那里取出它。这种对称性带来了简单的实现，`G` 用嵌套的元组表示。下面就是 tagless-final 嵌入，写成 OCaml 的模块签名：

```ocaml
module type LamIx = sig
  type ('g,'a) repr
  val z:   ('a*'g,'a) repr
  val s:   ('g,'a) repr -> (_*'g,'a) repr  
  val lam: ('a*'g,'b) repr -> ('g,'a->'b) repr
  val (/): ('g,'a->'b) repr -> ('g,'a) repr -> ('g,'b) repr (* 应用 *)
end
```

示例项 `lam (lam (s z / s (s z) / z))` 推断出的类型是 `('a * 'b, ('a -> 'c -> 'd) -> 'c -> 'd) L.repr`，表明它是一个类型为 `('a -> 'c -> 'd) -> 'c -> 'd` 的开放项，有一个类型为 `'a` 的自由变量。我们的目标是对基于层级的演算作类似的、富含类型信息的嵌入：OCaml 值推断出的类型不仅要告诉我们项的类型，还要告诉我们它的自由变量及其类型。

然而，基于层级的演算的嵌入看来几乎不可能。还是来看有代表性的定型规则：

```
t, G |- z : t     G, t |- e : t'
                  ------------------
                  G |- lam e : t->t'
```

`z` 从定型环境 `G` 的一端取出类型，`lam` 却把它所绑定的变量的类型压到另一端。我们的嵌入得能指示类型检查器往一个任意长的#emph[队列]中压入和弹出元素。类型层面的函数似乎在所难免。

我们再多想想 de Bruijn 层级天生的非模块性。设 `v0` 表示层级为 `0` 的变量，`v1` 表示层级为 `1` 的变量。开放项 `v0 v1` 有两个自由变量——这应当在它的嵌入的类型中体现出来。如果用这个项构造更大的项 `lam (v0 v1)`，`lam` 绑定的是两个变量中的哪一个？其实说不准。如果 `lam (v0 v1)` 单独出现，`lam` 绑定 `v0`，`v1` 仍是自由的。如果这个项是 `lam (lam (v0 v1))` 的一部分，内层的 `lam` 绑定 `v1`。作为 `lam (lam (lam (v0 v1)))` 的一部分，最内层的 `lam` 既不绑定 `v0` 也不绑定 `v1`。因此，自底向上地由片段构造项时，我们可能需要设法说明一个 `lam` 在完整的项中处于哪个层级——或者给 `lam` 指定层级。这就是解决办法。它依靠异质表库 `Hlist_simple`，这个库恰好提供了我们所需要的东西：一个 lens，可以根据‘索引’从异质表中取出元素，也可以替换该元素（换成另一种类型的值）。

下面是 de Bruijn 层级演算的嵌入，仍写成 OCaml 签名：

```ocaml
module type LamLev = sig
  type ('g,'a) repr
  val v:   ('g,'a,_,_) lens -> ('g,'a) repr
  val lam: ('g1,_,'a,'g) lens -> ('g,'b) repr -> ('g1,'a->'b) repr
  val (/): ('g,'a->'b) repr -> ('g,'a) repr -> ('g,'b) repr (* 应用 *)
end
```

（我们本可以沿用索引嵌入中的 `z` 和 `s`；选择这种写法，是为了让引用出现和绑定出现的写法一致。）`Hlist_simple` 库中的类型 `('g,'a,'b,'g1) lens` 是指向异质序列 `'g` 的 lens 的类型，用来取出类型为 `'a` 的元素。如果后来把该元素换成类型为 `'b` 的值，整个序列的类型就变成 `'g1`。为了构造 `lens` 类型的值，库提供了构造子 `LHere` 和 `LNext`。

现在，前面的示例写成 `lam n1 (lam n2 (v n1 / v n0 / v n2))`，其中我们定义 `n0` 为 `LHere`，`n1` 为 `LNext n0`，`n2` 为 `LNext n1`。推断出的类型是 `('a * ('b * ('c * 'd)), ('a -> 'e -> 'f) -> 'e -> 'f) L.repr`。它告诉我们，这个项的类型为 `('a -> 'e -> 'f) -> 'e -> 'f`，在层级 0 上有一个类型为 `'a` 的自由变量。这个类型还告诉我们，项还用到了环境中另外两个槽位（用于约束变量）。约束变量的信息泄露出来，正暴露了 de Bruijn 层级的非模块性。也可以把这个信息看作一种提示，说明运行时要在环境中预留多少空间。

总之，我们把标签带回到绑定出现上，使项的构造变得更可预测了一些。最主要的是，我们在一个带 GADT 的宿主语言中嵌入了 de Bruijn 层级演算，而没有诉诸全套的类型层面程序设计或依赖类型。

感谢 Simon Charlow 提出这个富有洞察力的问题。

=== 版本

当前版本为 2020 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/db_levels.ml")[`db_levels.ml`]（7K） \
完整的 OCaml 代码（不含 `Hlist_simple`）和例子，包括两个解释器：求值器和美化打印器。为便于比较，代码中还有用 de Bruijn 索引的 lambda 演算的 tagless-final 嵌入。

#link("https://okmij.org/ftp/ML/ML.html#hlist")[Typed heterogeneous collections: Lightweight HList]（已收入本文集的《ML 程序设计》） \
所依赖的 `Hlist_simple` 库

== 类型导向的部分求值

Olivier Danvy 关于类型导向的部分求值的最初论文（POPL96）使用的是无类型的目标语言，表示为代数数据类型。类型保持并不明显，必须加以证明。在我们的表述中，具体化的结果是一个#emph[有类型的]表达式，采用 tagless-final 形式。具体化保持类型这一点现在在语法上一目了然，并由 Haskell 类型检查器验证。在 tagless-final 的表述中，具体化与反射显得格外对称、优雅，富于启发。

#link("https://okmij.org/ftp/tagless-final/course/TDPE.hs")[`TDPE.hs`]（6K） \
类型导向的部分求值的 tagless-final 表述

#link("https://okmij.org/ftp/tagless-final/course/ToTDPE.hs")[`ToTDPE.hs`]（\<1K） \
被导入的模块，含有待具体化的示例函数。把这个模块编译一下，例子会更好看。

#link("http://www.brics.dk/~danvy/tdpe-ln.pdf") \
Olivier Danvy: Lecture notes on type-directed partial evaluation. 这份讲义基于他的 POPL96 论文。

== 以求值次序为表达式的参数：按名调用、按值调用、按需调用

我们演示带整数和常量的简单类型 lambda 演算的 tagless-final 嵌入，以及用三种不同求值策略——按名调用、按值调用和按需调用——对它作的统一解释。三个解释器几乎共享全部代码，只在对象语言抽象（`lam` 形式）的解释上有所不同。抽象的语义确实正是这三种求值次序的分别所在。例子还实现了对解释器动作的跟踪，以便清楚地看出哪些表达式被求值、按什么顺序、求值了多少次。这些解释器确定无疑、显而易见地保持类型：宿主语言——OCaml 和 Haskell——保证了这一点。于是我们得到了一个可以选择求值次序的高阶嵌入式领域专用语言。

在 Haskell 中，我们把 DSL 定义为类型类 `Symantics`。类型类声明规定语法，其实例定义语言的语义。我们的 DSL 是有类型的。我们用 Haskell 的类型常量 `Int` 同时表示 DSL 的整数类型（虽然也可以换个名字）。DSL 的函数类型在 Haskell 中用类型同义词 `Arr repr a b` 表示：

```haskell
class Symantics repr where
     int :: Int -> repr Int                          -- 整数字面量
     add :: repr Int -> repr Int -> repr Int         -- 加法 
     sub :: repr Int -> repr Int -> repr Int         --  和减法

     app :: repr (Arr repr a b) -> repr a -> repr b  -- 应用

type Arr repr a b = repr a -> repr b
```

DSL 函数的这种表示有点不同寻常，它使我们能统一地实现各种求值策略。类 `Semantics`#footnote[译注　原文如此，应为 `Symantics`。] 规定了演算中在所有求值策略下解释方式都相同的部分。只有 DSL 抽象的解释方式不同；所以我们让它成为一个单独的 DSL‘特性’，由它自己的类型类定义：

```haskell
class SymLam repr where
     lam :: (repr a -> repr b) -> repr (Arr repr a b)
```

引入方便的‘宏’`let_`（也可以叫‘bind’）之后，我们把一个示例对象语言项写成下面这样：

```haskell
let_ :: (Symantics repr, SymLam repr) => 
        repr a -> (repr a -> repr b) -> repr b
let_ x y = (lam y) `app` x

-- 下面这个 lambda 演算项的表示
-- (\z x -> let y = x + x in y + y) (100 - 10) (5 + 5) 
t2 :: (Symantics repr, SymLam repr) => repr Int
t2 = (lam $ \z -> lam $ \x -> let_ (x `add` x) $ \y -> y `add` y)
      `app` (int 100 `sub` int 10)
      `app` (int 5 `add` int 5)
```

Haskell 表达式 `t2` 表示 lambda 演算项 `(\z x -> let y = x + x in y + y) (100 - 10) (5 + 5)`；变量 `z` 不出现在抽象体中，而 `x` 出现了两次。

现在可以为我们的 DSL 写解释器了。我们把类型为 `a` 的 DSL 表达式解释为类型为 `m a` 的 Haskell 值，其中 `m` 是某个 `MonadIO`。需要 `IO` 是为了打印解释器动作的跟踪记录。这个表示是三种求值策略共用的。为了区分它们（以便后面解释 `lam`），我们添加一个幻影类型参数，即标签 `l`。它将取 `Name`、`Value` 和 `Lazy` 这几个值；以后还可以加入更多的策略。

```haskell
newtype S l m a = S { unS :: m a }
                deriving (Monad, Applicative, Functor, MonadIO)
```

下面是所有解释器共有的代码，与求值策略无关。让解释器以 `MonadIO` 为参数，是为了打印出求值的跟踪记录，这样就能从执行加法和减法的次数上看出各种求值策略的差别。

```haskell
instance MonadIO m => Symantics (S l m) where
  int = return
  add x y = do a <- x
               b <- y
               liftIO $ putStrLn "Adding"
               return (a + b)
  sub x y = do a <- x
               b <- y
               liftIO $ putStrLn "Subtracting"
               return (a - b)
  app x y = x >>= ($ y)
```

按名调用由下面对 DSL 抽象的解释定义：

```haskell
data Name                               -- 标签

instance Monad m => SymLam (S Name m) where
  lam f = return f
```

抽象被应用时，会收到一个未求值的参数表达式——类型为 `repr a`，即 `S Name m a`——并原样使用（代换）它。

我们用按名调用对示例项求值：

```haskell
runName :: S Name m a -> m a
runName x = unS x

t2SN = runName t2 >>= print
```

得到结果 40，并从跟踪记录中看到减法没有执行：计算 `t2` 的结果不需要 #raw("int 100 `sub` int 10") 的值。另一方面，子表达式 #raw("int 5 `add` int 5") 被求值了四次。

按值调用与按名调用的区别只在于对抽象的解释：

```haskell
data Value
instance Monad m => SymLam (S Value m) where
   -- lam f = return (\x -> (f . return) =<< x)
   -- 或者，用无点记法写成下面这样：
   lam f = return (f . return =<<)
```

和按名调用的求值器一样，lambda 抽象收到一个未求值的参数表达式——它先对其求值，再把结果传给抽象体 `f`。这简直就是按值调用的定义。同一个示例项 `t2` 可以用另一种方式解释：

```haskell
runValue :: S Value m a -> m a
runValue x = unS x
t2SV = runValue t2 >>= print
```

最后得到的结果同样是 40。虽然 `t2` 中减法 #raw("int 100 `sub` int 10") 的结果用不着，跟踪记录却显示它被执行了。另一方面，参数子表达式 #raw("int 5 `add` int 5") 只被求值了一次。在按值调用中，参数恰好求值一次。

按需调用的求值器与其他求值器的区别同样只有一行，即对抽象的解释：

```haskell
data Lazy
instance MonadIO m => SymLam (S Lazy m) where
   -- lam f = return (\x -> f =<< share x)
   -- 或者，用无点记法
   lam f = return ((f =<<) . share)
```

对抽象体求值时，总是先惰性地共享参数表达式。（`share` 的实现直截了当，详见代码。）这同样是按需调用的定义。我们用新的求值器运行同一个项 `t2`，得到同样的结果 40，并从执行跟踪中看到减法没有求值（因为用不着），而需要的参数表达式 #raw("int 5 `add` int 5") 求值了一次。在按需调用中，应用的参数#emph[至多]求值一次。

=== 版本

当前版本为 1.2，2010 年 3 月 17 日。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/CBAny.hs")[`CBAny.hs`]（7K） \
完整代码，附例子和测试

#link("https://okmij.org/ftp/tagless-final/call_by_any.ml")[`call_by_any.ml`]（7K） \
代码的 OCaml 版本，使用模块和函子

#link("https://okmij.org/ftp/tagless-final/CB.hs")[`CB.hs`]（7K） \
代码的旧版本 \
最初以“CBN, CBV, Lazy in the same final tagless framework”为题发表在 Haskell-Cafe 邮件列表上，时间是 2009 年 10 月 8 日星期四 00:54:14 -0700 (PDT)。

#link("https://okmij.org/ftp/tagless-final/CB98.hs")[`CB98.hs`]（7K） \
用 Haskell98 写的同一份代码，证明 tagless final 方法确实只需要较少的花哨类型系统特性。`CB.hs` 中用到的类型族之类的花哨特性增添了便利和光彩，但没有它们也行。这份代码可以（而且已经）轻松地改写成 OCaml，而 OCaml 没有类型类、类型族以及别的前沿特性。

#link("https://okmij.org/ftp/Scheme/macros.html#syntax-param")[Parameterized syntax]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）：没有运行时解释开销的解释器 \
用按值调用、按引用调用和按名调用这几种求值策略对同一个 Scheme 源语言表达式求值。

== Lambek 演算

Lambek 演算是 Lambek 于 1958 年提出的对资源敏感的演算，比线性逻辑早了近三十年。和线性逻辑一样，Lambek 演算没有弱化规则。事实上，在非结合的 Lambek 演算 NL 中，相继式的前件是一棵树，而且#emph[根本没有]结构规则。所以 Lambek 演算是最纯粹、最简单、也最早的子结构逻辑。加上结合律和交换律规则（即把前件看作序列而不是树，并允许交换），Lambek 演算就成了乘性线性逻辑（MILL）#footnote[译注　MILL 通常指乘性直觉主义线性逻辑（Multiplicative Intuitionistic Linear Logic）。]的一个片段。

Lambek 演算与通常的或线性的 lambda 演算最显著的区别在于它的蕴涵和抽象是#emph[有方向的]。有两种函数类型，通常写作 `B / A` 和 `A \ B`，称为左斜线类型和右斜线类型，而不叫箭头类型。类型为 `B / A` 的函数在右边接受类型为 `A` 的参数；`A \ B` 在左边接受 `A` 参数。所以消去蕴涵的规则有两条，相应地，引入蕴涵的规则也有两条，后者带来了假设推理的能力。虽然 NL 演算本身没有结构规则，但各种 NL 理论都会添加所谓的结构公设：以特定的有限方式重新排列前件结构的办法。所有这些特点使 Lambek 演算与 Haskell 的类型系统相去更远。然而它仍然可以用 tagless-final 方法嵌入 Haskell。所有有效的推导，而且只有有效的推导，都由某个特定 `repr` 类型的 Haskell 值表示。一个 tagless-final 解释器打印推导的“产出”（yield），即推导中用到的常量。在语言学应用中，产出拼出的就是一个句子，而推导表示的正是这个句子的分析。其他解释器把推导变换为代表句子意义的逻辑公式。

所谓对称的 Lambek–Grishin 演算，除了有方向的蕴涵之外，还有有方向的余蕴涵，以及在前件结构与后件结构之间移动的有趣的对称结构规则。它同样可以用 tagless-final 风格表示。语义解释以 continuation 传递风格构造意义公式。

=== 参考文献

Michael Moortgat: Typelogical Grammar \
The Stanford Encyclopedia of Philosophy (Spring 2014 Edition), Edward N. Zalta (ed.) \
#link("http://plato.stanford.edu/entries/typelogical-grammar/")

#link("https://okmij.org/ftp/gengo/LG-algebra.html")[Lambek Grammars as an embedded DSL: a tool for semanticists]（已收入本文集的《把 Lambek 文法作为嵌入式 DSL：语义学家的工具》） \
基于结合的 Lambek 演算的 Lambek 文法嵌入

#link("https://okmij.org/ftp/gengo/HOCCG.hs")[`HOCCG.hs`]（28K） \
#link("https://okmij.org/ftp/gengo/index.html#coord")[代码说明]（已收入本文集的《自然语言语义学》） \
带非标准语义解释的非结合 Lambek 演算 NL。应用于量化、非典型并列和空缺。

#link("https://okmij.org/ftp/gengo/LG.hs")[`LG.hs`]（10K） \
Lambek–Grishin 对称演算的 tagless-final 嵌入及其 1-CPS 翻译 \
我们的出发点是 lambda-LG 的常规 CBV CPS 翻译，见 Michael Moortgat 的论文“Symmetric Categorial Grammar”（J. Philos. Logic, 2009）第 697 页。原来的翻译（论文的式 (20)）会产生许多管理性的 β 可约式。这里的翻译借助轻量级的分阶段，在翻译过程中就把这些可约式消掉了。

== 借 finally tagless 解释器在 C\# 中实现移动代码

Sandro Magi 表明，同一个 DSL 项的不同解释不仅可以涉及不同的运行时系统，还可以发生在不同的主机上。

=== 版本

当前版本为 2009 年 6 月 23 日。

=== 参考文献

#link("http://higherlogics.blogspot.com/2009/06/mobile-code-in-c-via-finally-tagless.html") \
Sandro Magi 的文章
