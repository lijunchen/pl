#import "../common.typ": *

= 作为效应的自由变量：实践篇 <oleg-var-effect>

#note[原文：#link("https://okmij.org/ftp/Computation/var-effect/")[Free Variable as Effect, in Practice]，作者最后更新于 2024 年 1 月 1 日。本页基本上是论文和附带代码的索引。]

#note[相关文章：本文集所收的《产生效应》《自由变量与自由效应——代数效应与 handler 浅说》。原页面的目录还链接了 #link("https://okmij.org/ftp/tagless-final/Compiler/")[Compilers: Incrementally and Extensibly]：这里介绍的方法如今正用于一个真实程序设计语言的真实编译器。]

本页给出一篇论文及其完整的附带代码，说明把变量引用当作效应的实际好处。代码还演示了解释器或编译器的增量开发：一个一个地加入新特性，而不修改甚至不触碰较早的代码。

== HOPE'23 论文

变量环境是理解自由变量的由来已久的方式，在程序设计语言理论中以及编写解释器和某些编译器时都在使用。代数效应提供了另一种方式，早在 HOPE 2017 上就已指出。它虽然只是理论上的奇趣，却可能有出人意料的实际好处：一种编写编译器的新方式，带有增量的类型检查、简便的变量使用分析和叶函数分析。这份进展报告给出了这一想法的原型并加以说明。

在环境语义中，表达式的意义是一个以环境为参数的函数，而环境是不透明的，无法检查。我们无法知道环境中哪些变量实际上被用到了，用了多少次。代数效应使指称更可观察：handler 可以监视所提的问题，查出哪些变量被问到了，问了多少次。于是，变量使用分析在正常的编译过程中就顺带得到了，可以说几乎不花代价。

这一前景在真实的程序设计语言的真实编译器上能否兑现，还有待观察。我打算在编译器课程的新一期中试用这种技术来找出答案（课程正在进行中）。

=== 版本

当前版本为 2023 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/var-effect.pdf")[`var-effect.pdf`]（500K） \
在 ACM SIGPLAN HOPE'23 研讨会（美国华盛顿州西雅图，2023 年 9 月）上报告的论文的扩展版。#link("http://doi.org/10.48550/arXiv.2312.16446")[doi:10.48550/arXiv.2312.16446]

#link("https://okmij.org/ftp/Computation/HOPE.pdf")[`HOPE.pdf`]（114K） \
Higher-order Programming is an Effect（HOPE 2017 投稿）

#link("https://okmij.org/ftp/Computation/having-effect.html")[Having an Effect]（已收入本文集） \
详细讲解用效应处理变量引用

== step1：热身——一个只有数和加法的简单语言的解释器

作为热身，我们从一个解释器开始——稍后通过改变解释的论域把它变成 Wasm 编译器。我们也从一个极其简单的语言开始：只有数和加法运算，就像简单的台式计算器一样。变量——let 表达式，然后是函数——在后面的步骤中加入。

每一步都在各自的目录中。

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step1/lang.mli")[`step1/lang.mli`]（\<1K） \
源语言的定义：抽象语法

#link("https://okmij.org/ftp/Computation/var-effect/step1/lexer.mll")[`step1/lexer.mll`]（\<1K） \
#link("https://okmij.org/ftp/Computation/var-effect/step1/parser.mly")[`step1/parser.mly`]（2K） \
源语言的具体语法：整数字面量、加法、带括号的表达式——以（ocaml）lex/（ocaml）yacc 文法的形式给出。语法分析器把具体语法与抽象语法联系起来。`lexer.mll` 在后面的所有步骤中原样使用。

#link("https://okmij.org/ftp/Computation/var-effect/step1/eval1.ml")[`step1/eval1.ml`]（\<1K） \
`lang.mli` 最直截了当的实现：表达式的意义就是它的值。因此它是源语言（的项）的求值器。

#link("https://okmij.org/ftp/Computation/var-effect/step1/eval.ml")[`step1/eval.ml`]（\<1K） \
与 `eval1.ml` 相同，但打印中间结果。这样我们的解释器就真的像熟悉的台式计算器那样工作了。引入中间结果打印的原因，是便于看出求值有多急切或多延迟。延迟与内存使用相关。

#link("https://okmij.org/ftp/Computation/var-effect/step1/main.ml")[`step1/main.ml`]（\<1K） \
把一切——语法分析器、抽象语法求值器和观察者——组装起来的驱动程序。这个驱动程序在所有步骤中都使用。

#link("https://okmij.org/ftp/Computation/var-effect/step1/Makefile")[`step1/Makefile`]（\<1K） \
如何构建

#link("https://okmij.org/ftp/Computation/var-effect/Makefile.common")[`Makefile.common`]（\<1K） \
公共的 Makefile 代码

== step2：采用环境语义的 let 绑定变量

现在我们给 `step1` 的语言扩充变量和 let 表达式。我们用环境为含自由变量的项赋予意义。

这里的扩展是指以编译后的二进制形式重用——而不是复制粘贴，更不是就地修改较早的代码。例如，假设 `step1/lang.mli`——step1 语言的抽象语法——以符号链接 `langInt.mli` 的形式出现在当前目录中。那么给它扩充变量和 let 表达式，只需加上新的语言形式：

```ocaml
        include module type of LangInt

        type name = string

        val var : name -> repr
        val let_ : name * repr -> repr -> repr  (* 局部 let *)
```

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step2/")[`step2/`] \
这一步的目录

#link("https://okmij.org/ftp/Computation/var-effect/step2/lang.mli")[`step2/lang.mli`]（\<1K） \
给 `step1` 的抽象语法扩充变量和 let 表达式（如上所示）

#link("https://okmij.org/ftp/Computation/var-effect/step2/parser.mly")[`step2/parser.mly`]（2K） \
扩充后的语言的语法分析器

#link("https://okmij.org/ftp/Computation/var-effect/step2/eval.ml")[`step2/eval.ml`]（\<1K） \
扩充后的求值器。假定求值器 `step1/eval1.ml` 以符号链接 `evalInt.ml` 的形式存在。我们把它包含进来并加以扩充。

#link("https://okmij.org/ftp/Computation/var-effect/step2/test1.sh")[`step2/test1.sh`]（\<1K）

#link("https://okmij.org/ftp/Computation/var-effect/step2/Makefile")[`step2/Makefile`]（\<1K）

== step3：采用效应语义的 let 绑定变量

这一步对 `step2` 的语言求值时，用效应（而不是环境）处理变量引用。自由变量的效应语义在后面的所有步骤中都使用。

构建出解释器之后，我们可以观察到，它会尽早对常量表达式求值——而 step2 的解释器要等整个程序都分析完才求值。详见论文。

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step3/")[`step3/`] \
这一步的目录。其中大多数文件与 `step2` 中的相同（从那里符号链接过来）。新文件如下。

#link("https://okmij.org/ftp/Computation/var-effect/step3/varEff.ml")[`step3/varEff.ml`]（3K） \
Reader 及其他效应：freer 单子实现

#link("https://okmij.org/ftp/Computation/var-effect/step3/eval.ml")[`step3/eval.ml`]（\<1K） \
以另一种方式扩展 `step1/eval1.ml`：用效应而不是环境来确定自由变量的意义

#link("https://okmij.org/ftp/Computation/var-effect/step3/Makefile")[`step3/Makefile`]（\<1K）

== step4：加入局部函数

现在我们往语言中加入二等的函数声明和函数调用。声明可以嵌套。函数不是递归的：在没有条件表达式的语言中，递归函数没有意义。

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step4/")[`step4/`] \
这一步的目录

#link("https://okmij.org/ftp/Computation/var-effect/step4/lang.mli")[`step4/lang.mli`]（\<1K） \
给 `step2` 语言的抽象语法扩充函数声明和函数调用（假定 `step2/lang.mli` 以符号链接 `langLet.mli` 的形式存在）

#link("https://okmij.org/ftp/Computation/var-effect/step4/parser.mly")[`step4/parser.mly`]（2K）

#link("https://okmij.org/ftp/Computation/var-effect/step4/eval.ml")[`step4/eval.ml`]（3K） \
扩展 `step3` 的求值器，假定它以符号链接 `evalLet.ml` 的形式存在。虽然我们用效应处理变量引用，但实现的确实是词法作用域：在函数定义处而不是调用处的处理环境中对函数体求值。

#link("https://okmij.org/ftp/Computation/var-effect/step4/test1.sh")[`step4/test1.sh`]（2K） \
测试用例，现在包括函数和词法作用域

#link("https://okmij.org/ftp/Computation/var-effect/step4/Makefile")[`step4/Makefile`]（\<1K）

== step5：另一种做法，加入全局函数

作为 `step4` 的替代，我们往 `step3` 的语言中加入二等的全局函数。它们的声明必须出现在程序的最前面，而且不能嵌套。这种类似 C 的语言更容易编译到 Wasm。（带嵌套函数声明的类似 Pascal 的语言也可以编译到 Wasm。不过那会使我们的原型变得复杂，不太适合作为例证。）

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step5/")[`step5/`] \
这一步的目录

#link("https://okmij.org/ftp/Computation/var-effect/step5/lang.mli")[`step5/lang.mli`]（\<1K） \
给 `step2` 语言的抽象语法扩充全局函数声明和函数调用（假定 `step2/lang.mli` 以符号链接 `langLet.mli` 的形式存在）

#link("https://okmij.org/ftp/Computation/var-effect/step5/parser.mly")[`step5/parser.mly`]（2K）

#link("https://okmij.org/ftp/Computation/var-effect/step5/eval.ml")[`step5/eval.ml`]（3K） \
扩展 `step3` 的求值器，假定它以符号链接 `evalLet.ml` 的形式存在。由于函数是全局的、封闭的，它们不是闭包，词法作用域的问题也就无从谈起。

#link("https://okmij.org/ftp/Computation/var-effect/step5/test1.sh")[`step5/test1.sh`]（\<1K）

#link("https://okmij.org/ftp/Computation/var-effect/step5/Makefile")[`step5/Makefile`]（\<1K）

== 作为 DSL 的 Wasm

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/Wasm/wasm.mli")[`Wasm/wasm.mli`]（4K） \
#link("https://okmij.org/ftp/Computation/var-effect/Wasm/wasm.ml")[`Wasm/wasm.ml`]（12K） \
语言的定义及其实现：生成 Wasm 模块（`.wat` 文件）

#link("https://okmij.org/ftp/Computation/var-effect/Wasm/ex_low1.ml")[`Wasm/ex_low1.ml`]（5K） \
生成（乃至执行）Wasm 代码的几个例子

== step7：带 let 绑定变量的简单语言的 Wasm 编译器

我们通过改变解释的论域，把 `step3` 的解释器变成编译器：论域不再像 `step3` 中那样是整数，而是在栈上留下一个整数的 Wasm 指令序列。

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step7/")[`step7/`] \
这一步的目录。源语言——它的抽象语法、具体语法和语法分析器——与 `step3` 中的相同。新文件如下。

#link("https://okmij.org/ftp/Computation/var-effect/step7/eval_wasm.ml")[`step7/eval_wasm.ml`]（\<1K） \
把基本的 `step1` 语言的解释器变成了编译器

#link("https://okmij.org/ftp/Computation/var-effect/step7/eval_var.ml")[`step7/eval_var.ml`]（\<1K） \
把基本的 `eval_wasm.ml` 编译器提升到 let 绑定变量。它就是把 `step3/eval.ml` 中的 `EvalInt` 换成 `Eval_wasm`。正如论文所解释的，这个编译器会内联 let 表达式。

#link("https://okmij.org/ftp/Computation/var-effect/step7/eval.ml")[`step7/eval.ml`]（4K） \
真正的 let 表达式编译器，给 `eval_var.ml` 扩充了变量使用分析和内存（Wasm 局部变量）分配

#link("https://okmij.org/ftp/Computation/var-effect/step7/test1.sh")[`step7/test1.sh`]（\<1K）

#link("https://okmij.org/ftp/Computation/var-effect/step7/Makefile")[`step7/Makefile`]（\<1K）

== step8：加入全局函数

这一步把 `step5` 的解释器变成编译器。增量类型检查的演示见论文。

=== 参考文献

#link("https://okmij.org/ftp/Computation/var-effect/step8/")[`step8/`] \
这一步的目录。除了来自 `step7` 的 `eval_wasm.ml` 和 `eval_var.ml`，几乎所有文件都来自 `step5`。仅有的新文件如下。

#link("https://okmij.org/ftp/Computation/var-effect/step8/eval.ml")[`step8/eval.ml`]（4K） \
给 `eval_var.ml`（朴素的 let 表达式编译器）扩充全局二等函数及其类型检查。

#link("https://okmij.org/ftp/Computation/var-effect/step8/test1.sh")[`step8/test1.sh`]（2K） \
测试用例和例子

#link("https://okmij.org/ftp/Computation/var-effect/step8/testw.ml")[`step8/testw.ml`]（2K） \
运行 Wasm 的测试

#link("https://okmij.org/ftp/Computation/var-effect/step8/Makefile")[`step8/Makefile`]（\<1K）
