#import "../common.typ": *

= 一等模块：隐藏的威力与诱人的前景 <oleg-first-class-modules>

#note[原文：#link("https://okmij.org/ftp/ML/first-class-modules/")[First-class modules: hidden power and tantalizing promises]，作者最后更新于 2010 年 10 月 7 日。]

- 引言
- OCaml 中简化的 GADT
- GADT
- 迈向开放的 GADT：有类型对象语言的可扩展求值器
- 写给 OCaml 大众的泛型

这是与 Jeremy Yallop 合作的成果。

== 引言

OCaml 3.12 引入的一等模块让类型构造子成为一等的，允许对类型构造子作抽象、让类型构造子多态。于是可以操作高阶 kind 的类型，也可以对它们量化。我们证明，其结果是在原原本本的 OCaml 3.12 中，无需任何进一步的扩展，就能表达完整而高效的广义代数数据类型（GADT）。仿照 Haskell 中流行的“Generics for the masses”那种与值无关的泛型程序设计，也第一次在 OCaml 中成为可能。我们还讨论一些扩展，例如更好地实现模块上的多态相等，这能带来内涵类型分析（又称 type-case），使 SYB 这样的泛型程序设计框架成为可能。

=== 参考文献

#link("https://okmij.org/ftp/ML/first-class-modules/first-class-modules.pdf")[`first-class-modules.pdf`]（69K） \
#link("https://okmij.org/ftp/ML/first-class-modules/first-class-modules-talk.pdf")[`first-class-modules-talk.pdf`]（126K） \
#link("https://okmij.org/ftp/ML/first-class-modules/first-class-modules-talk-notes.pdf")[`first-class-modules-talk-notes.pdf`]（160K） \
在 2010 ACM SIGPLAN Workshop on ML 上所作报告的扩展摘要和（带注解的）幻灯片。马里兰州巴尔的摩，2010 年 9 月 26 日。报告举例说明了怎样用 GADT 实现 `n` 态数据结构。

Alain Frisch and Jacques Garrigue: First-class modules and composable signatures in Objective Caml 3.12 \
#link("http://www.math.nagoya-u.ac.jp/~garrigue/papers/ml2010.pdf") \
#link("http://www.math.nagoya-u.ac.jp/~garrigue/papers/ml2010-show.pdf") \
一等模块的实现者所作报告的扩展摘要和幻灯片。报告发表于 2010 ACM SIGPLAN Workshop on ML，马里兰州巴尔的摩，2010 年 9 月 26 日。

== OCaml 中简化的 GADT

这里在 OCaml 中实现了一种简化的 GADT，纯粹，不用魔法。它足以满足 GADT 的常见应用，比如内嵌不变式的数据结构、有类型的 printf/scanf、无标签解释器。这个实现就是一个简单的模块，不要求对 OCaml 系统做任何改动。它基于常用的类型相等项见证技术，简单到应该在任何 ML 系统上都能用（不过，与嵌套数据类型一样，在不支持多态递归的 SML 系统上，GADT 用处不大）。

例子包括：

- 在数据结构上强制不变式：静态地确保在 HTML 文档的树表示中，链接节点永远不是另一个链接节点的祖先；
- 共用同一个格式描述符的有类型 printf/scanf，格式描述符是一等的，可以逐步构建；
- 带常量和高阶抽象语法的简单类型 lambda 演算。这实质上是 Hongwei Xi 等人 POPL 2003 论文中的例子。

可见，常见的 GADT 此时此地就能在 OCaml 中用上。当初催生 GADT 的那些已发表的例子，确实都能写出来，记法上也不必太委屈。Haskell 的 GADT 代码，多少可以机械地翻译过来。不需要对 OCaml 的类型系统或类型检查器做任何改动。当然，显式的存在量化、对秩 2 类型更好的支持等等改动会非常受欢迎，但要开始使用、享受 GADT，这些都不是必需的。用 OCaml 3.12 引入的一等模块，可以实现真正的 Leibniz 相等和更好的 GADT。

=== 版本

当前版本为 1.1，2009 年 7 月 10 日。

=== 参考文献

#link("https://okmij.org/ftp/ML/GADT.txt")[`GADT.txt`]（已收入本文集的《OCaml 中的 GADT》）（7K） \
2009 年 7 月 10 日（星期五）20:05:10 -0700（PDT）发到 `caml-list` 上的介绍文章

#link("https://okmij.org/ftp/ML/GADT.ml")[`GADT.ml`]（15K） \
这个库和三个例子的完整 OCaml 代码，带注释

Patricia Johann and Neil Ghani: Foundations for Structured Programming with GADT. POPL 2008.

#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html#DSL-In")[Formatted IO as an embedded DSL: the initial view]（已收入本文集的《类型安全的函数式格式化输入输出》） \
这篇文章演示了共用同一个格式描述符的有类型 printf 和 scanf，它们实现为用 GADT 定义的 DSL 的解释器。我们把那段 Haskell 代码用 OCaml 重新实现了一遍。

后文“GADT”一节

== GADT

一等模块（一等函子）允许对类型构造子作抽象、让类型构造子多态。有了类型构造子多态，就能编码真正的 Leibniz 相等。Leibniz 相等，加上存在类型和多态递归（两者也都能用一等模块编码），就能实现 GADT。现在不需要扩展，也可以在 OCaml 中使用“真正的”GADT。

用 GADT 可以表达某种形式的有界多态：类型方案只有某些实例有居留项。有居留项的实例表示类型之间的一个关系，在这一点上 GADT 与类型类作用相同。

可惜，这种 GADT 的单射性相当受限：只对函子成立，而且只有把 GADT 降格为简化的 GADT 之后才成立。

=== 版本

当前版本为 2010 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/ML/first-class-modules/polyrec.ml")[`polyrec.ml`]（5K） \
OCaml 3.12 中多态递归的六种编码，其中包括两种以前无法实现的、用一等模块的编码

#link("https://okmij.org/ftp/ML/first-class-modules/existentials.ml")[`existentials.ml`]（7K） \
用一等模块编码存在类型，包括对高阶 kind 的类型量化的存在类型

#link("https://okmij.org/ftp/ML/first-class-modules/leibniz.ml")[`leibniz.ml`]（5K） \
真正的 Leibniz 相等

#link("https://okmij.org/ftp/ML/first-class-modules/gadts.ml")[`gadts.ml`]（10K） \
借助 Leibniz 相等在 OCaml 中实现 GADT。\
代码中有 GADT 的常见例子：有类型的 printf/scanf，以及一个有类型对象语言的求值器。

#link("https://okmij.org/ftp/ML/first-class-modules/first-class-modules-talk.pdf")[`first-class-modules-talk.pdf`]（126K） \
#link("https://okmij.org/ftp/ML/first-class-modules/first-class-modules-talk-notes.pdf")[`first-class-modules-talk-notes.pdf`]（160K） \
ML 2010 上的这个报告展开了一个较大的例子：用 GADT 实现 `n` 态数据结构。

== 写给 OCaml 大众的泛型

ML 中的泛型程序设计通常依靠类型的值表示。迄今为止，大多数泛型程序设计库中的类型表示，是针对那个特定类型特化的一组泛型函数。一等模块第一次让与值无关的泛型程序设计成为可能。类型 `s` 表示为类型为 `s repr` 的值：

```ocaml
module type Interpretation : sig
  type 'a tc
  val unit : unit tc
  val int  : int tc
  val ( * )  : 'a tc -> 'b tc -> ('a * 'b) tc
  (* ... *)
end

module type Repr = sig
  type a
  module Interpret (I : Interpretation) : sig val result : a I.tc end
end

type 'a repr = (module Repr with type a = 'a)

val show : 'a. 'a repr -> 'a -> string
```

类型表示 `Repr` 不含任何关于 `show` 这类特定泛型函数的信息。`Repr` 从用户那里接收解释，再从中选出与所表示的类型相关的那一部分。像 `show` 这样的泛型函数接受类型表示 `s repr`，并提供 `Interpretation` 实参，描述怎样显示原始类型和复合类型。#footnote[译注　上面代码第一行 `module type Interpretation : sig` 中的 `:` 应为 `=`。]

下面是使用泛型的一个简单例子：

```
~/first-class-modules> ocamlc -c generics.ml 
~/first-class-modules> ocaml generics.cmo
        Objective Caml version 3.12.0

# open Generics;;
# print_endline (show (option int * string) (Some 3, "four"));;
(Some 3,"four")
- : unit = ()
```

=== 版本

当前版本为 2010 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/ML/first-class-modules/generics.ml")[`generics.ml`]（18K） \
为大多数 OCaml 类型完整实现的 `Repr`，以及几个泛型函数的示例，如泛型 show 和泛型相等。

== 迈向开放的 GADT：有类型对象语言的可扩展求值器

=== 参考文献

#link("https://okmij.org/ftp/ML/first-class-modules/open_gadts.ml")[`open_gadts.ml`]（7K） \
通过组合片段构建有类型的解释器
