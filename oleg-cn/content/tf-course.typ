#import "../common.typ": *

= 有类型的 tagless-final 解释：入门课 <oleg-tf-course>

#note[原文：#link("https://okmij.org/ftp/tagless-final/course/")[Typed Tagless-Final Interpretations: Introductory Course]，作者最后更新于 2019 年 9 月 3 日。]

以有类型的 tagless-final 方式嵌入领域专用语言——讲这一主题的第一门课程，是在泛型与索引程序设计春季学校（SSGIP）#link("http://www.comlab.ox.ac.uk/projects/gip/school.html") 上讲授的，时间为 2010 年 3 月 22 日至 26 日，地点在英国牛津 Wadham College。本页收集这门课的讲义，形式是带有大量注释的 Haskell 和 OCaml 代码。

- 讲义
- 引言
- 一阶语言（泛型程序设计）
  - initial 与 final，深与浅：一阶的情形
  - OCaml 中的 final 嵌入
  - 非组合性：不像 fold 的处理
- 高阶语言的解释器 \
  不妨说，高阶语言就是带绑定的数据类型。在第一部分中，只有解释器是有类型的；对象语言是单一类型（unityped）的也无妨。现在，对象语言本身也有了类型，于是出现了一些有趣的问题：如何在有类型的语言中解释有类型的语言，并确保类型保持。课程标题中的‘有类型’和‘无标签’这两个定语，就是由这一部分来解释的。
  - 高阶有类型 DSL 的保持类型的嵌入
  - 反序列化与类型检查
- 后续课程
  - #link("https://okmij.org/ftp/tagless-final/course/optimizations.html")[模块化的、可组合的、有类型的优化]（已收入本文集的《tagless-final 风格中模块化的、可组合的、有类型的优化》）
  - #link("https://okmij.org/ftp/tagless-final/course2/index.html")[从代数与语义两方面看 tagless-final 优化]（已收入本文集）
- #link("https://okmij.org/ftp/tagless-final/cookbook.html")[tagless-final 食谱：应用与例子]（已收入本文集的《tagless-final 风格：应用与例子》）

== 讲义

Carette 等人所谓的‘typed tagless final’方法，汇集并打磨了一批技巧，用来在有类型的元语言中表示有类型的高阶语言，并对它做保持类型的解释、编译和部分求值。传统的做法，即‘initial’编码，是把对象语言编码为一个（广义）代数数据类型，这里给出的是另一种办法。两种办法都容许对一个表达式做多种解释，给它求值，把它美化打印出来，等等。final 编码能表示所有有类型的对象项，而且只表示这样的项，无须诉诸广义代数数据类型、依赖类型或别的花哨类型。final 编码让我们能添加新的语言形式和解释，而不破坏已有的项和解释器。

这份讲义从容而详尽地介绍了 final 方法，着重讲解它的可扩展性、表达式问题的解法，以及看似不可能的模式匹配。我们进一步发展了这一方法，讲到类型安全的类型转换、运行时类型表示、Dynamics 和类型重建。最后，我们用几个很能说明问题的例子讲解类型导向的部分求值，以及类型与效应系统和线性 lambda 演算的编码。

=== 版本

当前版本为 2012 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/lecture.pdf")[`lecture.pdf`]（275K） \
Typed Tagless Final Interpreters \
Generic and Indexed Programming: International Spring School, SSGIP 2010, Oxford, UK, March 22-26, 2010, Revised Lectures \
Springer-Verlag Berlin Heidelberg, Lecture Notes in Computer Science 7470, 2012, pp. 130-174 #link("http://dx.doi.org/10.1007/978-3-642-32202-0_3")[doi:10.1007/978-3-642-32202-0_3]

== 引言

这门课的主题是把领域专用语言（DSL）嵌入 Haskell 或 OCaml 这样的宿主语言。我们常把要嵌入的语言称为‘对象语言’，把宿主语言称为‘元语言’。整门课中，我们会反复遇到下面这几点：

/ 多重解释: DSL 程序写一次，解释许多次，既有标准的解释，也有非标准的解释；
/ 可扩展性: 丰富对象语言的语法，重用而不破坏已有的解释器；
/ #emph[类型]:
  / 有类型的实现语言: 让类型检查器验证解释器的性质，比如不会卡住；
  / 有类型的对象语言: 让元语言的类型检查器强制 DSL 程序满足某些性质，比如良类型；
  / 与逻辑的联系:
/ ‘Final’:
  - 偏爱小写
  - 偏爱消去而非引入
  - 与指称语义相联系

== initial 与 final，深与浅：一阶的情形

第一部分是入门，讲的是普通的数据类型以及对它们的（泛型）操作。表达式问题将在这里登场。一阶的情形便于引入反序列化和看似非组合式的操作。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/Intro1.hs")[`Intro1.hs`]（2K） \
表达式的‘initial’表示：代数数据类型（或者说深嵌入） \
构造子函数：final 表示（或者说浅嵌入）的端倪

#link("https://okmij.org/ftp/tagless-final/course/Intro2.hs")[`Intro2.hs`]（3K） \
Symantics：以解释器为项的参数

#link("https://okmij.org/ftp/tagless-final/course/Intro3.hs")[`Intro3.hs`]（2K） \
initial 与 final，深与浅，一等

#link("https://okmij.org/ftp/tagless-final/course/ExtI.hs")[`ExtI.hs`]（\<1K） \
代数数据类型确实不可扩展

#link("https://okmij.org/ftp/tagless-final/course/ExtF.hs")[`ExtF.hs`]（2K） \
在 final 视角下添加新的表达式形式：解决表达式问题

#link("https://okmij.org/ftp/tagless-final/course/Serialize.hs")[`Serialize.hs`]（7K） \
序列化与反序列化

#link("https://okmij.org/ftp/tagless-final/course/SerializeExt.hs")[`SerializeExt.hs`]（4K） \
对扩展后的语言做反序列化

== OCaml 中的 final 嵌入

我们演示在 OCaml 中编码可扩展的一阶语言的几种方式。原来，用对象来模拟类型类字典的组合很方便。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/final_obj.ml")[`final_obj.ml`]（2K） \
用对象表示可扩展数据类型的传统做法。可惜，这些数据类型上的操作集合是不可扩展的。

#link("https://okmij.org/ftp/tagless-final/course/final_mod.ml")[`final_mod.ml`]（3K） \
用模块做 tagless-final 嵌入

#link("https://okmij.org/ftp/tagless-final/course/final_dic.ml")[`final_dic.ml`]（3K） \
用对象模拟类型类字典的 tagless-final 嵌入。语言及其解释的集合都是可扩展的。

== 非组合性：不像 fold 的处理

解释器很适合对项做组合式的、fold 式的操作。项的 tagless-final 表示使编写解释器相当方便。有人可能会问，对项做的那些看上去不像 fold 的操作怎么办？对以 tagless-final 风格表示的项，到底能不能做模式匹配？能不能比较这样的项是否相等？第一个问题我们在这里回答，相等性测试留到实现高阶语言的类型检查器的那一部分再讲。我们贯穿始终的例子是项变换，把表达式转换成更简单、更优化或规范的形式。结果是一个完好无损的表达式，可以送给任何现有的或将来的解释器。我们的示例项变换看上去像是把布尔公式转换成合取范式的简化版本。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/PushNegI.hs")[`PushNegI.hs`]（3K） \
把否定往下推：‘initial’实现

#link("https://okmij.org/ftp/tagless-final/course/PushNegF.hs")[`PushNegF.hs`]（3K） \
把否定往下推：‘final’实现

#link("https://okmij.org/ftp/tagless-final/course/PushNegFExt.hs")[`PushNegFExt.hs`]（4K） \
对扩展后的 tagless-final 项把否定往下推

#link("https://okmij.org/ftp/tagless-final/course/FlatI.hs")[`FlatI.hs`]（2K） \
#link("https://okmij.org/ftp/tagless-final/course/FlatF.hs")[`FlatF.hs`]（4K） \
把加法展平：initial 实现与 final 实现

#link("https://okmij.org/ftp/tagless-final/course/PushNegFI.hs")[`PushNegFI.hs`]（4K） \
final–initial 同构，以及用它来实现对 tagless-final 项的任意模式匹配操作。

#link("https://okmij.org/ftp/tagless-final/Algebra.html#ADT")[‘Initial’ and ‘Final’ as isomorphic initial algebras]（已收入本文集的《代数》）

#link("http://www.comlab.ox.ac.uk/ralf.hinze/SSGIP10/Slides.pdf") \
Ralf Hinze 在他的春季学校课程的第 7 部分中，从范畴论的角度严格、一般而优雅地导出了这个‘initial–final’同构。在一阶的情形下，‘initial’与‘final’是同一个初始代数的左视图和右视图，而‘final’视图就是普通的 Böhm–Berarducci 编码。

#link("https://okmij.org/ftp/tagless-final/course/optimizations.html")[Modular, composable, typed optimizations]（已收入本文集的《tagless-final 风格中模块化的、可组合的、有类型的优化》） \
#link("https://okmij.org/ftp/tagless-final/course2/index.html")[Tagless-final optimizations, algebraically and semantically]（已收入本文集的《从代数与语义两方面看 tagless-final 优化》） \
支持对 tagless-final 项做任意变换的一般而系统的方法。

== 高阶有类型 DSL 的保持类型的嵌入

我们以带常量的简单类型 lambda 演算为示例 DSL，演示把它嵌入 Haskell 的各种方式。我们的目标是保持类型的嵌入，以及高效而保持类型的求值。tagless-final 嵌入不仅达到了这个目标，还让类型保持显而易见。tagless-final 求值器是良类型的 Haskell 程序，不对变体类型做模式匹配。求值器不可能卡住。求值器保持类型这一点不仅我们看得出，Haskell 编译器也看得出，所以求值器可以编译得很高效。tagless-final 嵌入还是可扩展的，让我们能扩充 DSL 的语法，同时保留并重用旧的解释器。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/IntroHOT.hs")[`IntroHOT.hs`]（3K） \
演示把有类型的 DSL 嵌入有类型的元语言时遇到的问题 \
要么用 Universal 类型（从而带来虚假的偏性、类型标签和低效），要么用花哨的类型系统，二者似乎必居其一。问题的根源在于代数数据类型太宽泛：它们不仅能表达良类型的 DSL 项，也能表达类型错误的项。

#link("https://okmij.org/ftp/tagless-final/course/Term.agda")[`Term.agda`]（2K） \
#link("http://www.iis.sinica.edu.tw/~scm/2008/typed-lambda-calculus-interprete/") \
Shin-Cheng Mu: Typed Lambda-Calculus Interpreter in Agda. September 24, 2008 \
Shin-Cheng Mu 依靠依赖类型和类型函数的全部威力，解决了简单类型 lambda 演算的保持类型的无标签解释问题。

#link("https://okmij.org/ftp/tagless-final/course/IntroHOIF.hs")[`IntroHOIF.hs`]（6K） \
tagless-initial 与 tagless-final 求值器

#link("https://okmij.org/ftp/tagless-final/course/TTFdB.hs")[`TTFdB.hs`]（7K） \
有类型、无标签、final，用 de Bruijn 索引：在 Haskell98 中表达简单类型 lambda 演算的类型系统。终究不需要依赖类型。类型类 Symantics 中各方法的类型读起来就像极小逻辑蕴涵片段的公理和推理规则。

#link("https://okmij.org/ftp/tagless-final/course/TTF.hs")[`TTF.hs`]（7K） \
有类型、无标签、final，用高阶抽象语法（HOAS）。我们演示如何给 DSL 扩充更多的常量、类型和表达式形式。

#link("https://okmij.org/ftp/tagless-final/course/TTIF.hs")[`TTIF.hs`]（8K） \
高阶情形下的 initial–final 同构

#link("https://okmij.org/ftp/tagless-final/course/TTFdBHO.hs")[`TTFdBHO.hs`]（2K） \
从基于 de Bruijn 索引的 Symantics 转换到基于高阶抽象语法的 Symantics \
这是变换器的第一个例子，它从一个 Symantics 翻译到另一个 Symantics。变换器本身就是一个解释器，其基本操作借助另一个 Symantics 来实现。在 tagless final 方法中，变换器显然是有类型的、保持类型的。

== 反序列化与类型检查

我们把 DSL 表达式表示为良类型的 Haskell 项，所以可以把 DSL 项写在 Haskell 代码里，或者在 GHCi 提示符下输入。然而，我们还想解释从文件中读出或从通信管道接收的 DSL 表达式。这时就不能再靠 GHC 把 DSL 表达式从文本格式转换成有类型的嵌入了。我们得自己对 DSL 表达式做类型检查。我们的目标是在反序列化时对表达式做一次类型检查，然后对结果求值许多次。类型检查器需要表示类型、推理类型相等，所以我们开发了类型表示和类型安全的类型转换。我们把类型的语言也看作一个有类型的 DSL，以 tagless-final 风格嵌入 Haskell。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/TypeCheck.hs")[`TypeCheck.hs`]（12K） \
反序列化：（动态）类型检查 \
与类型检查器的早先版本不同，我们使用 de Bruijn 索引，代码清楚得多。代码与 Baars 和 Swierstra 的“Typing Dynamic Typing”（ICFP02）颇为相似。然而，我们的类型检查结果是一个嵌入式 DSL 表达式，可以用许多方式解释许多次，而不只是被求值。可能的解释的集合是开放的。此外，我们写代码时有意让类型检查器的更多性质暴露出来，交给 Haskell 类型检查器验证，例如闭的源项被反序列化为闭的目标项。

#link("https://okmij.org/ftp/tagless-final/course/Typ.hs")[`Typ.hs`]（8K） \
类型表示、相等性与类型安全的广义类型转换 \
我们以 tagless-final 风格给出 `Data.Typeable` 的一个光明正大的版本。我们的实现不用 GHC 的内部操作，不用可疑的扩展，连一丝不安全操作的影子都没有。

#link("http://www.comlab.ox.ac.uk/projects/gip/school/tc.hs") \
Stephanie Weirich 写过一个非常相似的类型检查器，但用的是 GADT。拿它与这里的 tagless-final 风格作比较，很有启发。

#link("https://okmij.org/ftp/tagless-final/typed-compilation.html")[Typed Type Checking]（已收入本文集的《有类型的类型检查与有类型的编译》）
