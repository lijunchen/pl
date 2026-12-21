#import "../common.typ": *

= MetaOCaml：用于多阶段程序设计的 OCaml 方言 <oleg-metaocaml>

#note[原文：#link("https://okmij.org/ftp/ML/MetaOCaml.html")[MetaOCaml -- an OCaml dialect for multi-stage programming]，作者最后更新于 2026 年 1 月 1 日。]

#emph[（BER）MetaOCaml] 是 OCaml 的一个保守扩展，用来“编写能生成程序的程序”。MetaOCaml 给 OCaml 加入了#emph[代码值]的类型（代码值表示“程序代码”，也就是将来阶段的计算），以及构造代码值的两个基本构造：引用与拼接。生成的代码可以打印出来，可以存进文件，也可以编译好再链接回正在运行的程序，从而实现运行时的代码优化。通过“外包”（offshoring），还可以把生成的代码中的一个命令式子集转换成 C。良类型的 MetaOCaml 程序所生成的程序，必定也是良类型的，作用域也正确：生成的代码编译时不会有类型错误。现在的 MetaOCaml 是对 Walid Taha、Cristiano Calcagno 和合作者最初的 MetaOCaml 的一次彻底重写。

#quote(block: true)[
不妨在结尾再说一遍分阶段的用意，MetaOCaml 正是它的一个代表。编译器优化和部分求值都是不透明的，在程序员看来犹如黑魔法。念对了咒语，或许能变出令人叹服的结果，可是程序稍改一点，或编译器出了下一版，结果就烟消云散了。分阶段却非常显式，显式得叫人受不了。#emph[分阶段是白魔法。] 它仍是一门技艺，得下功夫才能掌握。不过，出了岔子，你也只能怪自己。或者往好处说，事情不如预期，#emph[你]就能动手把它修好。
]
（摘自 #link("https://okmij.org/ftp/ML/MetaOCaml.html#design-10")[MetaOCaml: Ten Years Later] 的结语）

- #link("https://okmij.org/ftp/ML/MetaOCaml.html#overview")[概要]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#install")[安装与获取]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#using")[分阶段与 MetaOCaml 入门]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#ctors")[数据构造子的限制]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#got-away")[搬动自由变量，却不让它们逃逸]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#run")[运行代码的种种方法]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#native")[原生的（编译成本机代码的）MetaOCaml]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#more-brackets")[更多的括号]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#make-match")[一等模式匹配]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#genlet")[把 let 插入作为原语]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#letrec")[生成相互递归的定义]
- #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html")[外包]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#CSP")[跨阶段持久性]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#plans")[下一步的打算]

论文

- #link("https://okmij.org/ftp/ML/MetaOCaml.html#ber-design")[（BER）MetaOCaml 的设计与实现]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#design-10")[十年后的 MetaOCaml]

- #link("https://okmij.org/ftp/ML/MetaOCaml.html#implementing-staging")[实现分阶段]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#history")[（BER）MetaOCaml 简史]
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#credits")[致谢]

- #link("https://okmij.org/ftp/meta-programming/")[分阶段、程序生成与元程序设计]
- #link("https://okmij.org/ftp/meta-programming/tutorial/")[兼顾抽象与高性能：MetaOCaml 的做法]
- #link("https://okmij.org/ftp/meta-programming/implementations.html#meta-scheme")[MetaScheme，或曰无类型的 MetaOCaml]

== 概要

MetaOCaml 是 OCaml 的一个保守扩展，加入了用来构造有类型的代码值的分阶段标注。下文对这些特性有个简短的介绍。生成的代码可以打印出来，可以存进文件，也可以编译好再链接回正在运行的程序，从而实现运行时的代码优化。不带分阶段标注的 MetaOCaml 代码，或者擦掉了这些标注的 MetaOCaml 代码，就是普通的 OCaml。

MetaOCaml 已经成功地用于实现最优的流融合，生成快速的语法分析器和正则表达式匹配器，特化数值算法和动态规划算法，构建 FFT 内核、图像处理和数据库查询 DSL 的编译器、OCaml 服务器页面，成批生成特化的基础线性代数和高斯消去例程，以及做高性能的模板计算（stencil computation）。

MetaOCaml 与 Camlp4 等宏处理器的区别在于：卫生性（保持词法作用域）；保证生成的代码是良类型的；与 ML 的高阶函数、模块以及其他抽象设施融为一体，从而有利于代码生成器的模块化与重用。良类型的 MetaOCaml 程序只会生成良类型的程序：生成的代码编译时不会有类型错误。再也不必费心去琢磨生成的代码里的编译错误了（这样的代码通常又长又晦涩，变量名也帮不上忙）。报错指的是生成器里的代码，而非生成出来的代码。

MetaOCaml 是#emph[纯生成式的]：生成的代码被当作黑盒，不能查看其内部。可以把代码拼起来，却不能把它拆开。纯生成性大大简化了类型系统，加强了静态保证。看起来，纯生成性似乎排除了代码优化的可能。所幸事实并非如此。文献中有许多用 MetaOCaml 生成最优代码的例子。

如今的（BER）MetaOCaml 与 Taha、Calcagno 和各位贡献者最初的 MetaOCaml 精神相通，却用不同的算法和技术彻底重写过了。旧的 MetaOCaml 代码几乎不用改甚至完全不用改，仍能运行。总的说来，MetaOCaml 力求以最融洽的方式把分阶段集成进 OCaml，尽量缩小两者的差别。这样一来，要让 MetaOCaml 跟上 OCaml 的发展、保证它能长久生存，也就容易了些。

BER MetaOCaml 经过了重组，以尽量少改 OCaml 类型检查器，并把“内核”与“用户层”分开。内核是对 OCaml 的一组补丁和增补，负责产生代码值并检查其类型。处理构造好的代码值——所谓“运行”——则是用户层的事。目前，用户层的 `metalib` 支持打印代码值、检查其类型、编译成字节码和本机代码以及链接。另外，还可以把生成的代码“外包”出去——先转换成一种中间的命令式语言，再转写成 C、OpenCL、LLVM 等。

BER MetaOCaml 与最初的 MetaOCaml 几乎完全向后兼容。就用户而言，BER MetaOCaml 的主要差别如下（详细解释见本页下文）：

- 作用域挤出检查：试图构造含有未绑定或绑错了的变量的代码值（生成器带有效应时就可能发生）会及早被发现，抛出异常，并给出有用的诊断信息；
- 没有环境分类器了：有了作用域挤出检查，就可以让环境分类器退役，而仍旧保留静态保证——如果生成器成功完成，生成的代码就一定是良类型的，作用域也正确。运行代码的操作也不再是特殊形式了：它就是个有着普通类型的普通函数；
- 插入 let 和插入 let rec 的原语：前者用来移动代码，后者让我们能生成子句数目在静态时未知的相互递归的定义；
- 一等模式：生成子句在静态时未知的模式匹配表达式；
- 显式提升：把当前阶段的值提升到代码中。还支持提升表、option 值，尤其是数组；
- 构造子的限制：括号内所用的一切数据构造子和记录标签，都必须来自单独编译的模块中声明的类型；
- 最后说一点没有差别的地方：和很久以前的 MetaOCaml 一样，BER MetaOCaml 既支持编译成字节码，又支持编译成本机代码。

- 再说一点没有差别的地方：BER MetaOCaml 如今也支持旧 MetaOCaml 的外包功能，不过采用的办法不同，通用得多，还允许用户扩展。

一些较小的、看得见的差别有：对表示函数字面量或值的代码设了专门的“子类型”；报错信息更有用；跨阶段持久值打印得更好；全面支持带标签的参数。带多态字段的记录有个由来已久的问题，自己就解决了。BER MetaOCaml 的代码如今有大量注释，还有一套回归测试。MetaOCaml 从来就不支持生成含局部模块、一等模块或对象的代码。不过，在代码生成器中倒可以用模块和对象。

借助属性这一 OCaml 4.02 的特性，BER N102 与 OCaml 的结合已紧密得多了（BER N153 更进一步）。比较一下 BER MetaOCaml 对 OCaml 发行版的改动量颇有启发。早先的一个版本（BER N101）改动了 32 个 OCaml 文件。BER N153 只改动了 5 个（这个数目还可以进一步减到一个；唯一有实质性改动的文件是 `typing/typecore.ml`）。如今已经很有希望，靠着将来版本的 OCaml 或许会提供的几处小挂钩，MetaOCaml 能成为一个普通的库或插件，无须再维护一个分支。

MetaOCaml 发行版中的文件 `NOTES.txt` 更详细地描述了 MetaOCaml 的特性，勾勒了进一步发展的方向。研发计划很广，从分阶段理论到开发把生成的代码翻译到 LLVM、Wasm 等目标的翻译器。人人都能从中找到乐趣，找到可做的事。希望 MetaOCaml 的发布能鼓励大家使用和研究有类型的元程序设计。

=== 版本

当前版本为 N153，2025 年 5 月

=== 参考文献

#link("https://okmij.org/ftp/ML/ber-metaocaml-ChangeLog")[`ber-metaocaml-ChangeLog`]（11K）

#link("https://okmij.org/ftp/ML/MetaOCaml.html#design-10")[MetaOCaml: Ten Years Later]

#link("https://okmij.org/ftp/Streams.html#strymonas")[Stream Fusion, to Completeness] \
最近一项最引人注目的应用

#link("https://okmij.org/ftp/meta-programming/tutorial/")[Reconciling Abstraction with High Performance: A MetaOCaml approach] \
讲 MetaOCaml 的书

#link("https://okmij.org/ftp/ML/ml2013-talk.pdf")[`ml2013-talk.pdf`]（200K） \
MetaOCaml lives on: Lessons from implementing a staged dialect of a functional language \
2013 年 9 月 22 日在美国马萨诸塞州波士顿举行的 ACM SIGPLAN Workshop on ML 上所作报告的带注解幻灯片

== 安装与获取

（BER）MetaOCaml N153 对应于 OCaml 5.3.0。要通过 OPAM 安装 MetaOCaml，请执行

```
$ opam update
$ opam switch create 5.3.0+BER
$ eval `opam config env`
```

如果你用 Tuareg，据说下列选项很有用：

```
Tuareg group
(setq tuareg-support-metaocaml t)

Tuareg Faces group
Tuareg Font Lock Multistage Face
```

也可以手动安装 MetaOCaml。与内核和用户层的分离相应，MetaOCaml 以一组 OCaml 补丁加上一个单独的库 `metalib` 的形式发行。安装时，先给 OCaml 发行版打补丁，照常构建 OCaml 系统，再编译 `metalib` 和 MetaOCaml 的顶层环境。打了补丁的 OCaml 编译器与 OCaml 在源代码和二进制两方面完全兼容，能处理带或不带分阶段构造的 OCaml 代码。MetaOCaml 也可以原封不动地使用 OCaml 编译过的模块和库。MetaOCaml 可从这里取得：

#link("https://okmij.org/ftp/ML/ber-metaocaml.tar.gz")[`ber-metaocaml.tar.gz`]（157K） \
给 OCaml 5.3.0 发行版的一组补丁 \
请参阅包里的 `INSTALL` 文档。你还需要 OCaml 5.3.0 的源代码发行版。

== 分阶段与 MetaOCaml 入门

元程序设计的标准例子——也是 A. P. Ershov 1977 年那篇开创了部分求值的论文从头用到尾的例子——就是计算 `x^n` 的幂函数。（另见 #link("https://okmij.org/ftp/meta-programming/tutorial/mult.ml")[`mult.ml`]，那里的例子更切合实际，也更能说明问题。）用 OCaml 写出来：

```ocaml
let square x = x * x
let rec power n x =
  if n = 0 then 1
  else if n mod 2 = 0 then square (power (n/2) x)
  else x * (power (n-1) x)
(* val power : int -> int -> int = <fun> *)
```

（代码下面的注释是 MetaOCaml 顶层环境的回答。）

假定我们的程序得算许多次 `x^7`。我们可以定义

```ocaml
let power7 x = power 7 x
(* val power7 : int -> int = <fun> *)
```

给这个部分应用起个名字，供各处共用。

在 MetaOCaml 中，我们还可以针对 `n` 的某个特定值#emph[特化]幂函数，得到一段日后接收 `x`、计算 `x^n` 的代码。我们把 `power n x` 重写一下，标明各个表达式是“现在”（知道 `n` 时）就算，还是“以后”（给了 `x` 时）再算。

```ocaml
let rec spower n x =
  if n = 0 then .<1>.
  else if n mod 2 = 0 then .<square .~(spower (n/2) x)>.
  else .<.~x * .~(spower (n-1) x)>.
(* val spower : int -> int code -> int code = <fun> *)
```

这两种标注，或者说分阶段构造，就是括号 `.< e >.` 和转义 `.~e`。括号 `.< e >.` 给表达式 `e` 加上“准引用”，标明它留待以后再算。转义 `.~e` 必须用在括号内，意思是现在就算 `e`，产生的结果却留待以后用。这个结果，也就是代码，会被拼接到包围它的括号里。为 `spower` 推断出来的类型变了。结果不再是 `int`，而是 `int code`——计算出一个 `int` 的表达式的代码。`spower` 的类型明明白白地说出了哪个参数现在接收，哪个以后接收：将来阶段的那个参数有代码类型。括号和转义还有另一种写法，用的是扩展节点。例如，上面的 `spower` 也可以写成

```ocaml
let rec spower n x =
  if n = 0 then [%metaocaml.bracket 1]
  else if n mod 2 = 0 then
    [%metaocaml.bracket square [%metaocaml.escape spower (n/2) x]]
  else
    [%metaocaml.bracket
       [%metaocaml.escape x] * [%metaocaml.escape spower (n-1) x]]
(* val spower : int -> int code -> int code = <fun> *)
```

视编辑器及其设置而定，后一种写法说不定反而更容易输入和显示。

要把 `spower` 特化到 7，我们定义

```ocaml
let spower7_code = .<fun x -> .~(spower 7 .<x>.)>.;;
(*
val spower7_code : (int -> int) code = .<
   fun x_1 -> x_1 * (csp_square_3 (x_1 * (csp_square_2 (x_1 * 1))))>.
 *)
```

就得到了一个函数的代码，这个函数将接收 `x`，返回 `x^7`。代码，即便是函数的代码，也能打印出来，MetaOCaml 的顶层环境刚才就这么做了。打印的结果里有所谓的跨阶段持久值，简称 CSP，它们把当前阶段的值（如 `square`）“引用”起来，留待以后用。不妨把 CSP 想成对“外部库”的引用——不过在我们这里，是程序本身充当了它所生成的代码的库。如果 `square` 定义在单独的文件里，比方说 `sq.ml`，那么它在 `spower7_code` 中的出现就会直接打印成 `Sq.square`。

要在自己的代码里现在就用上这样特化出来的 `x^7`，我们得“运行”`spower7_code`，方法是对它应用函数 `Runcode.run : 'a code -> 'a`。这个函数把代码编译好，再链接回我们的程序。

```ocaml
open Runcode;;
let spower7 = run spower7_code
(* val spower7 : int -> int = <fun> *)
```

特化出来的 `spower7` 与上面部分应用得到的 `power7` 类型相同，行为也一模一样。不过，`power7 x` 要在 `n` 上递归，检查 `n` 的奇偶性，等等。特化出来的 `spower7` 则没有递归（从 `spower7_code` 就能看出来）。在生成 `spower7_code` 时，`n` 上的所有运算就都已经做完了；得到的 `spower7` 只用一段直线代码来连乘 `x`。

生成的 `spower7_code` 相当简单（生成的代码往往如此），因此很容易通过#emph[外包]把它转换成 C；外包在别处有详细介绍。不过，我们还得交代一下自己定义的 `square` 函数。假定有个 C 函数 `sqr`，比方说定义为 `static int sqr(int const x) { return x * x; }`，我们想把自己的 `square` 映射到它。

```ocaml
let _ =
  let module M = struct         (* 告诉外包库，把我们的 Sq.square *)
    open Offshoring             (* 映射到 C 的 sqr                *)
    include DefaultConv
    let id_conv path name = match (path,name) with
    | ("Sq","square") -> "sqr"
    | _ -> id_conv path name
  end
  in
  Offshoring.offshore_to_c ~cnv:(module M) ~name:"power7" spower7_code
```

结果如下（本来也可以把它存进文件里）：

```c
int power7(int const x_1){
  return (x_1 * sqr(x_1 * sqr(x_1 * 1)));
}
```

MetaOCaml 支持任意多个后续阶段，让我们不但能写代码生成器，还能写代码生成器的生成器，等等。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/")[Reconciling Abstraction with High Performance: A MetaOCaml approach]

Walid Taha: A Gentle Introduction to Multi-stage Programming

A. P. Ershov: On the partial computation principle \
Information Processing Letters, 1977, v6, N2, pp. 38–41. \
这篇论文开辟了部分求值这一研究领域，以上是它的英文版。论文图 1 中的幂函数例子可以在这份手稿的扫描件上看到： \
#link("http://ershov.iis.nsk.su/files/archive/fold0241/241_75.gif")

Information Processing Letters 上的论文是下文的英文版： \
A. P. Ershov: A Theoretical Principle of System Programming \
Doklady AN SSSR (Soviet Mathematics Doklady), 1977, v18, N2, pp. 312–315. \
由于篇幅所限，Doklady AN SSSR 上的论文删去了幂函数的例子，不过在 1976 年 11 月那一稿的笔记里还能看到： \
#link("http://ershov.iis.nsk.su/files/archive/fold0241/241_17.gif") \
这也许是幂函数特化第一次露面。

这篇论文的其他草稿见 “The Ershov Archive for the history of computing” \
#link("http://ershov.iis.nsk.su/archive/eaindex.asp?gid=1480")

MetaOCaml 自带一套测试，在发行版的 `metalib/test/` 目录里，其中有许多小例子和几个大例子。

#link("https://okmij.org/ftp/meta-programming/tutorial/mult.ml")[`mult.ml`]（11K） \
乘以常数的例子：幂函数例子的一个更切合实际的版本，演示代码模板（括号、转义）、let 插入、外包、带点 JIT 味道的实时特化，乃至多个阶段。

== （BER）MetaOCaml 的设计与实现

MetaOCaml 是 OCaml 的超集，增加了表示程序代码的数据类型，以及构造和执行这种有类型的代码值的操作。它已用于编译领域专用语言，自动完成对高性能计算内核的繁琐而又容易出错的特化。MetaOCaml 静态地保证生成的代码编译得过，又让我们能很快把代码运行起来，使得写生成器不再那么令人生畏，也更有成效。

现在的 BER MetaOCaml 是对 Taha、Calcagno 和合作者最初的 MetaOCaml 的一次彻底重写。除了新的组织方式、新算法、新代码，BER MetaOCaml 还加入了作用域挤出检查，取代了环境分类器。试图构造含有未绑定或绑错了的变量的代码值（用到变更或其他效应时很容易发生），如今会及早被发现，抛出异常，并给出有用的诊断信息。“生成的代码总能编译通过”这一保证成了无条件的，不论生成代码时用了什么效应。

我们介绍 BER MetaOCaml，着重讲述那些使新代码模块化、容易维护的设计决策。我们解释作用域挤出检查的实现。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/ber-design.pdf")[`ber-design.pdf`]（297K） \
在 FLOPS 2014 上报告的论文的完整版。较短的版本发表于 FLOPS 论文集，Springer 的 LNCS 第 8475 卷，第 86–102 页 \
#link("http://doi.org/10.1007/978-3-319-07151-0_6")[doi:10.1007/978-3-319-07151-0_6]

#link("https://okmij.org/ftp/meta-programming/talk-FLOPS.pdf")[`talk-FLOPS.pdf`]（196K） \
2014 年 6 月 4 日在日本金泽举行的 FLOPS 2014 上所作报告的带注解幻灯片。

#link("https://okmij.org/ftp/meta-programming/index.html#let-insert")[Let-insertion without pain or fear or guilt]

#link("https://okmij.org/ftp/meta-programming/shift/loop_motion_gen.ml")[`loop_motion_gen.ml`]（7K） \
用方便的 let 插入来做循环不变代码外提（FLOPS 2014 报告的主要例子）

== 十年后的 MetaOCaml

MetaOCaml 是 OCaml 的超集，让我们能方便地生成代码，又有静态保证：生成的代码依其构造就是良构的、良类型的，作用域也是正确的。不仅生成的代码总能编译通过，哪个代码片段里的变量逃出了作用域，在生成代码的过程中就会被发现。MetaOCaml 已用于编译领域专用语言、泛型程序设计、自动完成高性能计算中的繁琐特化、生成高效的计算内核，以及嵌入式程序设计。它用在教学中，还给别的几个元程序设计系统提供了灵感。

MetaOCaml 中最为人熟知的，一是表示生成代码的值的类型，二是基于模板产生这种值的机制，亦即括号与转义。MetaOCaml 还提供了跨阶段持久性、普通定义和相互递归定义的生成、一等模式匹配，以及异质元程序设计。

MetaOCaml 现有的实现首次发表于 FLOPS 2014，此后一直在演进。我们介绍今天的设计和实现，着重讲述几项格外值得一提的增补。其中之一，是从有类型的代码模板到代码组合子的一种新的高效翻译。作用域挤出检测意外地带来了 let 插入，还彻底解决了跨阶段持久性这个困扰了我们二十年的老问题。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/design-10.pdf")[`design-10.pdf`]（2527K） \
论文发表于 Science of Computer Programming, Volume 250, 2026, pp. 103397（2025 年 11 月 15 日在线发表）#link("http://doi.org/10.1016/j.scico.2025.103397")[doi:10.1016/j.scico.2025.103397] \
（FLOPS 2024 论文的大幅扩充版。）

#link("https://okmij.org/ftp/meta-programming/tutorial/mult.ml")[`mult.ml`]（11K） \
贯穿论文始终的例子，设计它是为了展示 MetaOCaml 的种种设施，不光是括号和转义。

== 实现分阶段

实现一门分阶段的语言，有个颇具吸引力的做法：给一门现成的语言加上分阶段，好利用已有的代码生成器、语法分析器、库和用户群。本节介绍给有类型的函数式语言加上分阶段的三种办法，最后一种就是 MetaOCaml 实际采用的办法。

给函数式语言加上分阶段，最直截了当的办法是：在抽象语法树（AST）里加上分阶段的形式，调整语法分析器；在有类型的 AST 里加上分阶段的形式，相应地改动类型检查器；在中间语言里加上分阶段的形式，让代码生成器也考虑到它们。什么都得改——还不如从头把这门语言重新实现一遍呢。不过，有个简单得多的办法。

最简单的做法是在预处理时消去括号，把它们变成用代码组合子构建的表达式。例如，要把 MetaOCaml 表达式

```ocaml
fun x -> .<fun y -> .~x * y + 1>.
```

翻译成下面这段普通的 OCaml 代码

```ocaml
fun x -> lam "y" (fun y -> (add (mul x y) (int 1)))
```

对它求值，就会生成代码。

#emph[代码组合子]，或者说原始的代码生成器，是有类型的，签名如下：

```ocaml
type 'a cod
val int: int -> int cod
val add: int cod -> int cod -> int cod
val mul: int cod -> int cod -> int cod
val lam: string -> ('a cod -> 'b cod) -> ('a->'b) cod
val app: ('a->'b) cod -> ('a cod -> 'b cod)
```

这个翻译可以交给 camlp4，也可以交给一个#emph[独立的]预处理器。底下的系统（OCaml）不必作任何改动，直接拿来就能用。最妙的是，这种翻译办法与定型相容：如果预处理的结果，也就是普通的 OCaml，按通常的 OCaml 规则能通过类型检查，那么源 MetaOCaml 代码按 MetaOCaml 的规则就是良类型的。这个简单的办法效果出奇地好：Scala 的 Lightweight Modular Staging（LMS）所依据的就是类似的想法。Scheme 的准引用实现也很相像，只不过它#emph[并不]对 lambda 形式或 let 形式作任何特殊处理。

也有麻烦的地方，比如处理条件式、循环之类的特殊形式。我们得引入 thunk。模式匹配形式和类型标注带来一个棘手的问题，倒也可以想点权宜之计绕过去，比如把它们翻译成解构子和专用的类型标注函数（像 Haskell 的 `asTypeOf`）。Scala-Virtualized 那篇论文详细讨论了这类翻译。可惜，像 `.<let f = fun x -> x in ...>.` 这样的多态 `let` 却是（曾经是！）一道过不去的坎。括号里的 let 绑定翻译后变成了 lambda 绑定，而后者不能是多态的。OCaml 虽然支持一等多态，却需要类型标注——这就意味着不能在类型检查之前，靠宏展开或预处理来作翻译。一般说来，多态对这个简单办法就是个问题：代码值被翻译成表达式，于是受值限制的约束，多态的代码值（例如 `let f = .<fun x -> x>.`）就会被翻译成单态的表达式。

还剩一种办法，就是等类型检查完了，再通过翻译消去分阶段。例如，对 `fun x -> .<fun y -> .~x * y + 1>.`，先按为照顾括号和转义而修改过的 OCaml 规则检查类型，然后把它翻译成

```ocaml
fun x -> build_fun_simple "y" (fun y ->
           mkApp (mkIdent "+")
              [mkApp (mkIdent "*") [x; y];
               mkConst 1])
```

将来阶段的代码，连同其中的多态构造，都得到了恰当的类型检查。括号和转义确实会经翻译消掉，只不过是在类型检查的过程中。将来阶段类型为 `t` 的绑定变量，变成了当前阶段的绑定变量 `y`，类型却是 `t code`。

这就是 MetaOCaml 采用的办法。既然分阶段标注在类型检查之后就消去了，OCaml 的后端，即优化器和代码生成器，就可以原样使用。不过我们得改动 OCaml 的类型检查器，让它跟踪阶段（括号嵌套）的层级，并在括号里检查类型。为做到前一点，我们给当前层级设一个全局引用单元，遇到括号或转义时分别把它“加一”或“减一”。将来阶段的代码和当前阶段的代码，类型检查几乎一模一样，只有一个例外。由将来阶段的绑定形式绑定的标识符，应当标上它们所属的阶段。BER N102 在 `value_description` 上附一个属性，指明这个值所在的阶段层级，以此作标注。

代码生成表达式的结果是一个类型为 `'a cod` 的值。代码值可以表示一小段低层代码；不过，这些小段代码很难组合。例如，视上下文而定，`.<1>.` 最后可能成为一条机器指令的一部分，也可能成为数据段的一部分，两者的表示不同。既然生成的代码保证是良类型的，也就无须再检查它的类型。因此，代码组合子本可以产生类型检查之后的中间语言的片段。这种语言（带类型标注的 AST，在 OCaml 中就是 `Typedtree`）也难以组合：维护类型标注及其类型环境是个苦差事。MetaOCaml 代码可以生成任意多个 `let` 表达式。如果代码组合子产生带类型标注的 AST，它们就得用新绑定的标识符及其类型来扩充类型环境。如果生成的 `let` 表达式是多态的，代码生成器还得把类型变量换成新鲜的。用无类型的 AST 来实现代码值最简单。AST 可以美化打印成表层语法，再像别的源代码一样编译。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/cookbook.html#simple-staging")[A surprisingly simple implementation of staging] \
上面勾勒的简单办法还真管用，而且可以用来实现一门实用的两阶段语言。就连生成多态 let 绑定的问题也解决了——不过那是很近的事。

#link("https://okmij.org/ftp/meta-programming/calculi.html#metaocaml-transl")[New translation from nested quasiquotes to code-generation combinators: efficient, typed, easier to retrofit] \
从 BER N114 起就实现了。

== 数据构造子的限制

代数数据类型是 OCaml 的突出特性之一，可惜分阶段演算一直没有考虑它们。因此，要给含有用户定义的代数数据类型的构造子的代码做分阶段，理论就帮不上忙了。例如下面这段代码：

```ocaml
type foo = Foo | Bar of int
.<let x = Foo in match x with Bar z -> z>.
```

生成的代码是 `let x = Foo in match x with Bar z -> z`，我们可以把它存进文件里。编译这个文件却会失败，因为 `Foo` 和 `Bar` 没有声明。问题在于怎样把数据类型声明放到生成的代码里去：从语法上说，生成的代码是个#emph[表达式]，因而不能含有声明。

旧的 MetaOCaml 解决这个问题的办法，是改动表示生成的代码的 AST，加一个字段放声明（实际放的是整个类型环境）。这一改动牵一发而动全身，整个类型检查器处处都得跟着改。MetaOCaml 和 OCaml 渐行渐远，主要原因之一就在这里，这也促成了 MetaOCaml 的消亡。

从 N100 起，BER MetaOCaml 避开了这样的 AST 改动，转而对构造子加了一条限制：#emph[括号内所用的一切数据构造子和记录标签，都必须来自单独编译的模块中声明的类型。] 这条限制来自如下观察：编译像 `Some 1` 这样带有（标准）数据类型的构造子的代码，OCaml 一点儿问题也没有。下列表达式都满足这条限制：

```ocaml
.<true>.
.<raise Not_found>.
.<Some [1]>.
.<{Complex.re = 1.0; im = 2.0}>.
let open Complex in .<{re = 1.0; im = 2.0}>.
.<let open Complex in {re = 1.0; im = 2.0}>.
```

这是因为数据类型 `bool`、`option`、`list`、`Complex.t` 或者在 `Stdlib` 中，或者定义在（单独编译的）标准库中。像 `Complex.t` 这样的外部类型声明，在 `complex.cmi` 里就能找到，而编译生成的代码时是可以查到这个文件的。另一方面，下列例子违反了这条限制，会被 BER MetaOCaml 拒绝：

```ocaml
type foo = Bar
.<Bar>.

module Foo = struct exception E end
.<raise Foo.E>.
```

必须把类型声明 `foo` 或模块声明 `Foo` 移到接口文件里，单独编译。编译好的接口在运行时也得能找到：放在和可执行文件同一个目录下，或是放在 OCaml 的库搜索路径上的某个地方，就当它是标准库里的类型一样。

不过，还真有办法在 `Parsetree.expression` 树里放进类型声明。例如，

```ocaml
type foo = Foo | Bar of int
.<let x = Foo in match x with Bar z -> z>.
```

可以生成下面的代码

```ocaml
let module M =
  struct
    type foo = Foo | Bar of int
  end
in let open M in
let x = Foo in match x with Bar z -> z
```

它编译起来毫无问题。OCaml 的局部模块确实容许声明出现在表达式里。生成的代码成了一个把数据类型环境封在里面的闭包。因此，将来某个版本会取消构造子的限制。话虽如此，从初步经验看，这条限制似乎也不怎么碍事，满足起来并不难。

== 搬动自由变量，却不让它们逃逸

MetaOCaml 让我们能操纵开代码。怎样保证这种代码里的一切自由变量最终都会被绑定，而且都由原本就该绑定它们的绑定子来绑定？本节就来谈谈其中的麻烦和取舍。从 N101 起，BER MetaOCaml 一改前几个版本的选择，舍弃了类型层面的检查，换来了更强、能给出更多信息的动态作用域挤出检查。

在 MetaOCaml 中，程序代码是一等的：可以作为参数传给函数，可以作为函数的结果返回，可以存进可变单元，可以随异常抛出，等等。代码里可以有自由变量，不过，要让 MetaOCaml 程序通过类型检查，这些变量就必须出现在定型环境里。这样看来，自由变量似乎终归会被绑定，生成的代码也就会是闭的。运行它，怎么也不至于因为有个变量没绑定而失败吧。可惜，一个良类型的 BER MetaOCaml 程序执行起来，仍然可能#emph[试图]运行开代码，或者构造出作用域有误的代码——有个自由变量从它的绑定子那里“逃走”了，因而会一直无人绑定，或者更糟，偶然被绑上了。在 BER MetaOCaml 中，这样的企图很早就会被发现，生成器的执行随即中止，并给出说明问题的报错信息。以往版本的 MetaOCaml 用类型系统，具体说是所谓的环境分类器，来防止某些罕见的运行开代码的企图。可惜，其他企图却能蒙混过关，于是就生成了作用域有误的代码。如今再也不会了。

操纵开代码，有两重危险始终如影随形。头一重，单是语言里有运行这个操作，就有把它用到还没构造完的代码上的风险。下面是个典型的例子：

```ocaml
.<fun x y -> .~(let z = run .<x+1>. in .<z>.)>.
```

在 BER N101 之前，MetaOCaml 借助所谓的环境分类器（Taha 和 Nielsen，POPL 2003），在#emph[类型检查时]就拒绝了这样的代码。那时候，一个整型代码值的类型是 `('c,int) code`，其中 `'c` 是分类器。如果代码值是闭的，分类器就可以泛化。上面的例子会因如下类型错误而被拒绝：

```
.<fun x y -> .~(let z = .! .<x+1>. in .<z>.)>.;;
                           ^^^^^^^
.! error: 'a not generalizable in ('a, int) code
```

（在 BER N101 之前，运行代码的操作写作 `.!`。）

在 BER 中，上面的例子通过了类型检查。可是执行所得到的生成器时，却会因以下运行时异常而中止：

```
.<fun x y -> .~(let z = run .<x+1>. in .<z>.)>.;;
Exception:
Failure
 "The code built at Characters 29-32:
  .<fun x y -> .~(let z = run .<x+1>. in .<z>.)>.;;
                               ^^^
 is not closed: identifier x_1 bound at Characters 6-7:
  .<fun x y -> .~(let z = run .<x+1>. in .<z>.)>.;;
        ^
is free".
```

这条报错信息颇能说明问题，如今它告诉我们自由变量的名字，还在生成器的源代码里指出了本该绑定这个变量的绑定子。

把开代码搬来搬去，还可能以另一种方式弄错作用域：把开代码存进可变单元，随异常抛出，或是捕获在定界 continuation 里。可惜，环境分类器查不出这类错误，坏事也确实发生过。下面是个例子，用的是 2006 年的#emph[旧] MetaOCaml（版本 3.09.1 alpha 030）。（用更简单的例子也能说明问题，不过下面这个更切合实际，也更隐蔽。）

```ocaml
let c =
 let r = ref .<fun z->z>. in
 let f = .<fun x -> .~(r := .<fun y -> x>.; .<0>.)>. in
 .<fun x -> .~f (.~(!r) 1)>. ;;
(*
val c : ('a, '_b -> int) code =
  .<fun x_4 -> ((fun x_2 -> 0) ((fun y_3 -> x_2) 1))>.
*)
```

得仔细看，才能看出所得代码里的 `x_2` 其实没有绑定（代码作为解释器的输出，写在注释里）。发生了所谓的作用域挤出。直到试着去运行那段代码，才看得出什么地方出了点问题。

```ocaml
.! c;;
(*
Characters 77-78:
  Unbound value x_2

Exception: Trx.TypeCheckingError.
*)
```

反正总归会报错（虽说没给出多少诊断信息），也许有人就不太把这个问题当回事了。可惜有时候作用域挤出根本不会报错——只是结果算错了。稍稍变一下，就把问题给掩盖起来了：

```ocaml
let c1 =
 let r = ref .<fun z->z>. in
 let _ = .<fun x -> .~(r := .<fun y -> x>.; .<0>.)>. in
 !r;;
(*
val c1 : ('a, '_b -> '_b) code = .<fun y_3 -> x_2>.
*)
```

接下来我们用 `c1` 构造代码 `c2`：

```ocaml
let c2 = .<fun y -> fun x -> .~c1>.;;
(*
val c2 : ('a, 'b -> 'c -> '_d -> '_d) code =
  .<fun y_1 -> fun x_2 -> fun y_3 -> x_2>.
*)
```

里面没有未绑定的变量，运行起来也毫无问题。

```ocaml
(.! c2) 1 2 3;;
(* - : int = 2 *)
```

用户十有八九没想让 `c2` 里的 `fun x ->` 绑定 `c1` 的 `x`。这公然违反了词法作用域。可是既没有报错，也没有别的明显迹象表明出了问题。

这样的事在 BER MetaOCaml 里一概不会发生。虽然类型系统依然容许含有逃逸变量的代码值，可是不论想拿这种代码干什么——拼接、打印，还是运行——都会立刻抛出异常。例如，在 BER MetaOCaml 的顶层输入上面的表达式 `c`，得到：

```
Exception:
Failure
 "Scope extrusion detected at Characters 127-137:
       .<fun x -> .~f (.~(!r) 1)>. ;;
                      ^^^^^^^^^^
 for code built at Characters 80-90:
       let f = .<fun x -> .~(r := .<fun y -> x>.; .<0>.)>. in
                                    ^^^^^^^^^^
 for the identifier x_2 bound at Characters 65-66:
       let f = .<fun x -> .~(r := .<fun y -> x>.; .<0>.)>. in
                     ^".
```

表达式 `c` 虽然通过了类型检查，求值却因异常而中止，因而什么代码也没构造出来。在 BER N100 之前，对 `c` 求值会顺利地得到一段含有未绑定变量的代码。如今不仅能查出作用域挤出，报错信息还会告诉我们，哪个变量逃走了，生成器的哪一部分本该把它绑定，它又是从哪里溜掉的。在第二个例子里，`c1` 虽然能成功求值（不过打印结果时就会报告作用域挤出），可是一拼接 `c1`，进一步的代码生成就立刻中止了。异常同样会告诉我们逃逸变量的名字 `x`，以及在生成器的源代码里本该绑定这个变量的地方。结果没有生成任何作用域有误的代码。

让我们回头看看这里的取舍。在 N101 之前，MetaOCaml 靠环境分类器在类型检查时防范的错误只有一类：试图运行还没构造完的代码。环境分类器既挡不住作用域挤出，也不能防止生成作用域有误的代码。就经验而言，分类器能防住的那类错误很少见（部分是因为 `run` 的定型太复杂，除了在顶层之外，很难用得起来，而到了顶层，代码总是已经构造完了）。事实证明，`code` 类型多出来的那个类型参数很讨厌：凡是可能容纳代码的数据结构，类型里都得带上环境分类器。生成器抽象，定义起来、用起来都很麻烦。环境分类器常会误报，因为值限制妨碍了分类器的泛化。

从 BER N101 开始，作用域挤出检查是动态的——在运行生成器时起作用，而不在编译生成器时。用一个动态错误替换一个类型错误，令人遗憾。好的一面是，生成器在产出坏代码之前就停了下来，抛出的异常带着相当详细而有用的报错信息，指出逃走的是哪个变量。既然以异常来报错，我们就可以取得抛出异常时的栈回溯，查清究竟是生成器的哪一部分让那个变量漏了出去。在 BER N100 之前，即便在最好的情况下，也得等到编译生成的代码、被突如其来的编译错误吓了一跳，才发现作用域挤出的问题。要弄清该怪生成器的哪一部分，可能相当不容易。作用域挤出检查无须扩展类型系统，实现和维护起来也就更容易。

所以，BER MetaOCaml N101 去掉了环境分类器，因为它们能提供的良好保护（报类型错误）只对付得了罕见的错误，麻烦却是时时刻刻的。作用域挤出检查虽是动态的，却既全面，又能提供丰富的信息，哪怕有效应在场也能保证良构性。再说一遍，从 N100 开始，BER MetaOCaml 无条件地保证，如果代码成功生成，能够显示、存进文件等，那么代码就是良类型的，作用域也是正确的。编译它不会有类型错误。

== 运行代码的种种方法

BER MetaOCaml 在组织上分为“内核”和“用户层”。前者对分阶段标注作类型检查和编译。怎样处理生成的代码，则由用户层的库来定。例如，BER MetaOCaml 发行版里的 `metalib` 可以打印代码值，可以把它编译成字节码和本机代码。修改和扩充用户层的 MetaOCaml 代码，无须重新编译 MetaOCaml。再者，OCaml 的改动对用户层代码的影响也小些。

BER MetaOCaml 提供了如下“内核”接口。

```ocaml
type 'a code                            (* 抽象类型：代码可能是开的 *)
type 'a closed_code = private Parsetree.expression

val close_code : 'a code -> 'a closed_code
val open_code  : 'a closed_code -> 'a code
```

后一个函数是全的，前一个要作作用域挤出检查。既然闭代码实质上就是 OCaml 的 AST，用户把生成的代码闭合起来以后，就可以用种种方法查看它、“运行”它。运行代码的一种办法是打印它。用户层的 `Codelib` 库提供了如下接口：

```ocaml
val print_code         : Format.formatter -> 'a code -> unit
val print_closed_code  : Format.formatter -> 'a closed_code -> unit

val format_code : Format.formatter -> 'a closed_code -> unit

val print_code_as_ast : 'a closed_code -> unit
```

头两个函数美化打印代码；`print_code` 是 `close_code` 和 `print_closed_code` 的复合。MetaOCaml 的顶层环境把这两个函数安装为代码值的打印器。函数 `format_code` 类似于 `print_closed_code`，不过会省掉最外层的括号。把生成的代码存进文件留待以后编译时，这就派上了用场。最后一个函数把闭代码值打印成语法分析树，供调试用。

要执行代码，用户层的 MetaOCaml 目前提供了 `val run_bytecode : 'a closed_code -> 'a` 和 `val run_native : 'a closed_code -> 'a`，运行闭代码的办法是把它编译成字节码（后一个函数则编译成本机代码），然后执行。函数 `Runcode.run : 'a code -> 'a` 是 `close_code` 和 `run_bytecode` 或 `run_native` 的复合。

要添更多像 `run` 这样的函数也容易：它们是些普通函数，跟别的库函数一样，可以链接进来，也可以在顶层装入。再也用不着重新编译 MetaOCaml 了。旧的 MetaOCaml 有所谓的“外包”，把生成的代码翻译成 C 和 Fortran。例如，就曾用它来生成 FFT 内核。生成的 C 代码好到可以原封不动地拿去插进 FFTW 的基准测试和检验框架里。大修时暂且搁下了外包，留待清理和重写。如今正把它作为一个单独的库来开发。外包以及许多诸如此类的变换都是类型导向的，为了方便它们，MetaOCaml 提供了 `typecheck_code : 'a closed_code -> Typedtree.expression` 来检查生成的代码的类型。从 N107 版开始，外包又回来了，形式更为一般：把（生成的）OCaml 代码的一个子集翻译成一种简单的命令式中间语言，随后就可以把它转写成 C、OpenCL、LLVM 等。

== 原生的（编译成本机代码的）MetaOCaml

从 N104 版开始，如果生成器本身是（用 `metaocamlopt`）编译成本机代码的，BER MetaOCaml 就能把生成的代码也编译成本机代码。这样编译好的代码再链接回正在运行的程序——因而可以做运行时代码特化。

得强调，运行时代码特化只是 MetaOCaml 的一种用法。另一种用法实际上更为突出，已有三个颇具规模的项目用到了它：性能与手写代码相当的流库；为 FFT 内核生成最优代码；为高斯消去生成最优代码。高斯消去是一大族算法，它的参数有运算的域（`int`、`float`、多项式），选主元的办法，是否需要计算行列式、秩、置换矩阵，矩阵的布局，还有其他五六个方面。高斯消去常常要用在内层循环里，性能就至关重要了。因此，所有这些参数都得静态地定下来。我和 Jacques Carette 一起，针对特定的参数选择生成了许多高斯消去过程。生成的代码存在文件里，交给 `ocamlopt` 编译成库。代码生成器虽是字节码 OCaml，生成的代码却可以存起来，由有优化功能的本机代码版 OCaml 编译。我们也用字节码方式运行，不过只用来测试。FFT 项目也差不多：生成器是字节码的，测试用字节码方式运行，生成的代码是 C，用 Intel C 编译器编译。

再强调一遍，字节码形式的生成器产生的代码，可以交给任何合适的编译器来编译。生成器和它所生成的代码各自采用什么方式（字节码还是本机代码），两者互不相干。

=== 参考文献

#link("https://okmij.org/ftp/Streams.html#strymonas")[Stream Fusion, to Completeness]

#link("https://okmij.org/ftp/NumMath.html#FFT-generation")[Generating optimal FFT code and relating FFTW and Split-Radix]

#link("https://okmij.org/ftp/meta-programming/HPC.html#GE-generation")[Multi-stage programming with functors and monads: eliminating abstraction overhead from generic code]

== 更多的括号

MetaOCaml 的括号 `.<e>.` 和转义 `.~e` 在内部表示为扩展节点，分别是 `metaocaml.bracket` 和 `metaocaml.escape`。也就是说，`.<e>.` 不过是 `[%metaocaml.bracket e]` 的语法糖。

还有两个与括号有关的属性，专门用来附在括号表达式上。可以把属性连同它所附着的括号表达式一起看成一种特殊的括号。目前我们没有为这些“特殊”括号提供语法糖（为的是尽量少扰动原有的 OCaml 语法）。下面两个修饰括号的属性，在一对括号上至多只能附一个。

头一个修饰括号的属性是 `metaocaml.functionliteral`。它是个断言，说括号里的表达式确实是个函数字面量，比如 `.<function p1 -> e1  ... pn -> en>.` 或 `.<fun p -> e>.`。这样的函数字面量充当一等模式。类型检查器检查括号里的表达式是否真是函数字面量，如果是，就给它一个更精细的类型 `pat_code`。例如：

```ocaml
 let t1 = .<fun x -> x>. [@metaocaml.functionliteral]
  (* val t1 : ('a -> 'a) Trx.pat_code = <abstr> *)

 let t2 = .<function [] -> true | (_::_) -> false>. [@metaocaml.functionliteral]
 (* val t : ('a list -> bool) Trx.pat_code = <abstr> *)

 let t3 = .<let x = function () -> () in x>. [@metaocaml.functionliteral]

   let t3 = .<let x = function () -> () in x>. [@metaocaml.functionliteral];;
              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
Error: The expression does not appear to be a functional literal as requested
```

注释里给出的是推断出来的类型。给一个看上去不像函数字面量的代码表达式附上这个属性，就会报类型错误，正如最后一个例子里对 `t3` 所报的错。详情见一等模式匹配一节。

另一个修饰括号的属性是 `metaocaml.value`。它也是个断言，说括号里的表达式确实表示一个值：常量、标识符引用、常量元组，等等。果真如此，类型检查器就给这个括号表达式一个更精细的类型 `val_code`。否则就报错。详情和例子见下文讲 let 插入的一节。

== 一等模式匹配

MetaOCaml N104 及以后的版本能生成 `match ... with ...` 表达式，其中子句的数目可以在静态时未知。这是朝着在运行时构建任意模式迈出的第一步。这样的一等模式匹配，以前在任何版本的 MetaOCaml 或 MetaML 里都没有见过。虽说#emph[低层的] Template Haskell（撇开方便的准引用不用）和 Scheme 也让我们能动态地构建模式匹配表达式，可是构建的东西究竟有没有意义，它们不给任何保证。MetaOCaml 则给了保证。下面用 `make_match` 构建的 `match` 语句保证是良构的，类型也正确。Rhiger 的模式组合子也给出了类型安全的保证。可是它们的类型极其复杂。用错了组合子，报错信息简直让人不知所云。相比之下，MetaOCaml 的一等模式匹配简单得出奇。

MetaOCaml 里的一等模式匹配之所以简单到了极点，是因为 OCaml 本来就有表示模式匹配子句的方便语法。可不是吗，像 `.<function [1] -> 0>.` 这样再熟悉不过的函数字面量，就是一条模式匹配子句。我们只须确保函数类型的代码值确实是个字面量（`metaocaml.functionliteral` 标注保证了这一点），再把这样的字面量收集起来，凑成一条 `match` 语句。举个例子：

```ocaml
(* 定义在 codelib.mli 中 *)
val make_match : 'a code -> ('a -> 'w) pat_code list -> 'w code

let p =
  [.<function [1] -> 0>.   [@metaocaml.functionliteral];
   .<fun [x]      -> x+1>. [@metaocaml.functionliteral]
  ]

let c = make_match .<[2]>.  @@
  [.<fun []       -> 0>.   [@metaocaml.functionliteral] ] @
  p @
  [.<fun (x::y)   -> x+1>. [@metaocaml.functionliteral] ]
```

它生成如下 `match` 表达式：

```ocaml
val c : int code = .<
  match [2] with
  | [] -> 0
  | 1::[] -> 0
  | x_14::[] -> x_14 + 1
  | x_12::y_13 -> x_12 + 1>.
```

更多例子见 `metalib` 库的 `test` 目录里的 `pattern.ml` 文件。剩下要做的，是生成静态时未知的模式，比如匹配静态时未知的常量。其实，从某种意义上说，借助 `when` 守卫，这已经可以做到了（见前面提到的示例代码）。

=== 参考文献

Morten Rhiger: Type-Safe Pattern Combinators \
J. Functional Programming, v19, March 2009, pp. 145–156

== 把 let 插入作为原语

let 插入的重要性怎么强调都不过分。定界控制库 delimcc 当初正是为了实现 let 插入才开发的。把分阶段和定界控制之类的效应结合起来，主要动机一直就是 let 插入。更多讨论请参阅有关论文。

既然 let 插入这么重要，用得又这么多，原生地提供它，把它作为 MetaOCaml 的一个原语，看来再合适不过了。我们不必再依赖定界控制库或效应库之类的外部设施了。为了检测作用域挤出，MetaOCaml 已经在跟踪表达式的自由变量了。加上 let 插入并没有那么复杂（不过，由于有嵌套，也没有那么简单）。

从 N104 版开始，BER MetaOCaml 原生支持 let 插入，无须任何外部库（也用不着定界控制）。首先，它引入了类型 `'a val_code`，这是 `'a code` 的一个子类型，表示在语法上是值的程序片段（例如标识符引用、常量、lambda 表达式）。这样的片段，想拼接多少次就可以拼接多少次，不用担心重复效应，也不用担心求值顺序。接受 `'a val_code` 类型参数的代码生成函数，擦掉分阶段标注以后，行为就和按值调用的函数一样。总能把 `val_code` 转换，或者说强制转换成 `code`。

产生 `'a val_code` 类型的值的一种办法，是用带有 `metaocaml.value` 属性的括号，例如

```ocaml
 fun x -> .<(1,function y -> y + .~x)>. [@metaocaml.value]
(* 推断出的类型：int code -> (int * (int -> int)) val_code *)
```

如果加了标注的括号里的表达式在语法上其实不是一个值，就会报类型错误。

产生 `'a val_code` 的另一种办法，是用

```ocaml
genletv : 'a code -> 'a val_code
```

这个函数先检查它的参数是否已经是个值，而且构造它无须分配多少内存（即重复构造的代价很低）。如果是，就原样返回，只是类型换成了 `'a val_code`。否则，`genlet` 就生成一条 let 语句，把参数绑定给将来阶段的一个新鲜变量，返回引用那个变量的代码。变量引用显然是值。换句话说，`genlet exp` 在生成的代码里的某个地方插入 `let freshname = exp in ...`，返回 `.<freshname>.`。这条 `let` 就插在 `exp` 所含的“最晚”一个自由变量的绑定子的正下方。例如，

```ocaml
.<fun x y -> x + y + .~(genlet .<x+1>.)>.
```

生成

```ocaml
- : (int -> int -> int) code = .<
 fun x_1  -> let t_3 = x_1 + 1  in fun y_2  -> (x_1 + y_2) + t_3>.
```

（这里，`genlet` 是 `genletv` 和一个强制转换的复合；后者把 `genletv` 的 `'a val_code` 结果转换成 `'a code`，好把它拼接进去。）

let 绑定的变量起什么名字，由 `genlet` 自己定；不过我们仍可以通过可选参数 `~name` 给个提示：

```ocaml
.<fun x y -> x + y + .~(genlet ~name:"v" .<x+1>.)>.
```

它生成 `.<fun x_1 -> let v_3 = x_1 + 1 in fun y_2 -> (x_1 + y_2) + v_3>.`#footnote[译注　原文漏了开头的 `.<`。]。

N111 版让用户能控制把 `let` 语句插在什么地方。要用 let 绑定并移走的表达式带有效应时，往往非有这种控制不可。比方说，考虑

```ocaml
let sum_up =
  let body arr =
    let arr = genlet arr in
    let sum = genlet ~name:"sum" .<ref 0>. in
    .<for i=0 to Array.length .~arr - 1 do
       .~sum := ! .~sum + (.~arr).(i)
      done;
    ! .~sum>.
  in .<fun x -> .~(body .<Array.map succ x>.)>.
```

结果是

```ocaml
val sum_up : (int array -> int) code = .<
  let sum_6 = Stdlib.ref 0 in
  fun x_4 ->
    let t_5 = Stdlib.Array.map Stdlib.succ x_4 in
    for i_7 = 0 to (Stdlib.Array.length t_5) - 1 do
      sum_6 := ! sum_6 + Stdlib.Array.get t_5 i_7
    done;
    ! sum_6>.
```

这里，累加器 `sum_6` 绑定在函数外面。因此，`sum_up` 的历次调用都往同一个地方累加，这恐怕不是程序员的本意。只须稍改一下：

```ocaml
let sum_up =
  let body arr =
    with_locus @@ fun locus ->
    let arr = genlet arr in
    let sum = genlet ~name:"sum" ~locus .<ref 0>. in
    .<for i=0 to Array.length .~arr - 1 do
       .~sum := ! .~sum + (.~arr).(i)
      done;
    ! .~sum>.
  in .<fun x -> .~(body .<Array.map succ x>.)>.
```

累加器就留在函数里面了：

```ocaml
val sum_up : (int array -> int) code = .<
  fun x_8 ->
    let t_10 = Stdlib.Array.map Stdlib.succ x_8 in
    let sum_11 = Stdlib.ref 0 in
    for i_12 = 0 to (Stdlib.Array.length t_10) - 1 do
      sum_11 := ! sum_11 + Stdlib.Array.get t_10 i_12
    done;
    ! sum_11>.
```

`with_locus` 形式给 `genlet ~locus` 所作的绑定划定了作用域的上界；为了避免作用域挤出，也可能不等挪到上界就插入绑定。

最后，BER N111 还提供了“立即”插入 let 的设施：

```ocaml
let t = letl ~name:"v" .<1+2>. (fun v -> .<4 + .~v>.)
```

它生成 `.<let v_3 = 1 + 2 in 4 + v_3>.`。实质上就是紧接在 `with_locus` 后面的一个 `genlet`。跟普通的 `genlet` 一样，如果要绑定的表达式很简单（是个值，构造它又不涉及大笔内存分配），就不生成 `let`。

更多例子见 `metalib` 库的 `test` 目录里的 `genlet.ml`。文件 `fib.ml` 给出一个大些的例子，讲记忆化和 let 插入。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/calculi.html#circle-shift")[Shifting the Stage: Staging with Delimited Control]

== 生成相互递归的定义

BER N111 带来了 #emph[let rec] 插入：一种生成成组的相互递归绑定的设施，每组有多少个绑定可以在静态时未知。光靠括号和转义生成不了这样的绑定组：能加括号、能拼接的只有表达式，单个绑定 `var = exp` 却不是表达式。因此，BER N111 引入了两个原语：

```ocaml
type locus_rec

val with_locus_rec : (locus_rec -> 'w code) -> 'w code

val mkgenlet : ?name:string ->          (* 给绑定取名的提示 *)
  locus_rec ->                          (* with_locus_rec 创建的插入位置 *)
  ('key->'key->bool) ->                 (* 比较记忆化用的键 *)
  (* 结果是 genletrec，接受一个键和一个函数，
     由这个函数产生要用 let 绑定的表达式 *)
  (('key -> ('a->'b) code) -> 'key -> ('a->'b) code)
```

这里的 `with_locus_rec` 跟前面介绍的 `with_locus` 相似，标出最终要生成的 `let rec` 的作用域。函数 `mkgenlet` 产生“带记忆化的 genletrec”；要说清它干什么，拿个例子来讲最好。

这个例子是 Neil Jones 用来考验部分求值器的基准问题：特化 Ackermann 函数。

```ocaml
let rec ack m n =
  if m = 0 then n+1 else
  if n = 0 then ack (m-1) 1 else
  ack (m-1) (ack m (n-1))
```

难题是要产生针对 `m` 的某个特定值特化的代码。仿照前面 `power` 的例子加上分阶段标注，得到的大致是这样：

```ocaml
let sack m =
  let rec loop m =
    if m = 0 then .<fun n -> n + 1>. else
    .<fun n -> if n = 0 then .~(loop (m-1)) 1
    else .~(loop (m-1)) (.~(loop m) (n-1))>.
  in loop m
```

可惜，把这个生成器应用于任意正的 `m`，都会陷入无穷循环。很容易看出，`m` 非零时，`loop m` 的结果依赖于 `loop m`。我们得构建一个递归定义；其实是好几个定义，`m` 从 0 取到用户给定的值，每个值都要一个。这做起来倒很容易：用 `mkgenlet` 得到“绑定生成器”`g`，然后不分青红皂白，在每一次调用 `loop` 的前面都插一个 `g`：

```ocaml
let sack m =
  with_locus_rec @@ fun l ->
  let g = mkgenlet l (=) in
  let rec loop m =
    if m = 0 then .<fun n -> n + 1>. else
    .<fun n -> if n = 0 then .~(g loop (m-1)) 1
    else .~(g loop (m-1)) (.~(g loop m) (n-1))>.
  in g loop m
```

于是，`sack 2` 就产生了我们想要的

```ocaml
val sac2 : (int -> int) code = .<
  let rec h_6 n_7 = n_7 + 1
  and h_4 n_5 = if n_5 = 0 then h_6 1 else h_6 (h_4 (n_5 - 1))
  and h_2 n_3 = if n_3 = 0 then h_4 1 else h_4 (h_2 (n_3 - 1)) in h_2>.
```

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/genletrec/index.html")[PEPM 2019 和 2022 的论文]有详细的讨论，最后得出了 MetaOCaml 实现的接口。

BER MetaOCaml 发行版中的 `test/genletrec.ml` 展示了更多例子，包括从图式描述生成有限自动机。

== 跨阶段持久性

括号里的表达式（即要生成的代码的模板）可以是开的：可以含有自由变量，这些变量称为跨阶段持久（Cross-Stage Persistent，CSP）变量。借用 Tim Sheard 的 “Accomplishments and Research Challenges in Meta-programming”（SAIG 2001）里的例子，略加改动：

```ocaml
let f x = x + 1
let z = .<f 4 + 5>.
let f x = not x in Runcode.run z
```

绑定给 `z` 的代码值含有自由变量 `f`。它指的是定义 `z` 时在作用域内的那个 `int->int` 函数，而不是运行 `z` 时在作用域内的 `f:bool->bool`。也就是说，CSP 变量和其他变量一样，遵循词法作用域。CSP 无处不在：例如，上面那个代码值 `z` 里还有一个自由变量（CSP），就是在 Stdlib 中绑定的 `+`。可见，标准库里的一切操作都是 CSP。

还可以换个角度看跨阶段持久性：同一个表达式、值或标识符，能在好几个阶段使用，既能现在用，也能以后用。例如，`Stdlib.succ` 现在就能给整数加一：`succ 1`。将来阶段的表达式 `.<succ 1>.`——它会在以后编译并运行这段代码时给 1 加一——引用的是同一个 `succ`。这样的引用就是 CSP。本节介绍最初的 MetaOCaml 和 BER MetaOCaml 里的 CSP、它们的问题，以及现行的实现。有些演算中有跨阶段持久的表达式，总可以用 CSP 标识符来模拟它们，例如 `.<.~(let x = e in .<x>.)>.` 中的 `x`。所以，以下我们只谈跨阶段持久的标识符。

$lambda^a$（Taha 和 Nielsen，2003）和 $lambda_i$（Calcagno、Moggi 和 Taha，2004）等分阶段演算对 CSP 不加任何限制。MetaOCaml 也一样，容许我们写出

```ocaml
let polylift x = .<x>.;;
  val polylift : 'a -> 'a code = <fun>
```

有一类分阶段演算，形式化的是实际的分阶段语言中一个很小的纯的子集。在这样的演算里，这种多态的 CSP 是有良好定义的。一走出那个子集，问题就来了。比方说，可变单元或输入通道的 CSP，假如有什么意义的话，究竟是什么意思呢？

```ocaml
let r = ref 0 in
let x = run .<let () = r := 1 in !r>. in
(x, !r)

let c = open_in "/etc/motd" in .<c>.
  in_channel code = .<(* cross-stage persistent value (id: c) *)>.
```

上面的 `r` 在两个阶段之间是共享的，还是复制过去的？等到日后运行代码 `.<c>.` 时，现在打开的文件还可能指的是什么呢？要知道，生成的代码可以存进文件，编译成库，链接到程序里，而运行那些程序的计算机，可能跟运行生成器的根本不是同一台。生成由特化的计算内核组成的库，正是 MetaOCaml 的一个重要应用。另一方面，在运行时代码特化的情形下，可变单元，甚至打开的通道的跨阶段持久性，都是说得通的。

看来很有必要把全局标识符的 CSP 和局部标识符的 CSP 分开。顺便说一句，Template Haskell 就有这样的区别。引用全局标识符 `succ` 的表达式 `.<succ>.`，看上去跟 `.<1>.` 没什么两样。毕竟，`1` 和 `succ` 都是#emph[常量]，类型不同罢了。定义一套演算或一种逻辑时，开头往往就是这么一句：设有一个常量集 $Sigma$，其中的常量各有适当的类型和元数（例如数码、`succ` 等）。在代码

```ocaml
let x = 1 in
let y = .<1>. in ...
```

中，头一行的 `1` 指的是当前阶段演算的 $Sigma$ 里的常量（不妨叫它“标准库常量”），第二行的 `1` 则是下一阶段的 $Sigma$ 的元素。代码

```ocaml
let x = succ in
let y = .<succ>. in ...
```

也应当这样解释。至关重要的是，两个阶段的 $Sigma$ 得是同一个。换句话说，运行生成器的计算机和运行所生成代码的计算机，得有相同的标准库。这里的标准库要广义地理解，连用户的库和 `.cmi`、`.cmo` 文件都算在内。因而，全局标识符的 CSP 应当理解成对标准库的引用。换个说法，这样的 CSP 是各个阶段都有的#emph[共同知识]。

局部标识符的 CSP 则应解释成提升（序列化），只有在特定的类型上才有效。因而，`let x = 1 in .<x+2>.` 应当解释成 `let x = 1 in .<.~(lift_int x) +2>.`。这里的 `lift_int` 是把整数值序列化的内部函数。序列化总是要复制值的。要是这个值没法序列化，或很难序列化，怎么办？还有，像用户定义的数据类型，怎么给它们添上提升一类的函数？这几个问题很难，如今终于有了答案。

首先，代码值里的“全局”变量（在当前编译单元之外绑定的变量）解释成对那些“库”标识符的#emph[引用]。它们的类型不受任何限制。以下说的是“局部”CSP，也就是代码值里在当前编译单元中绑定的标识符：

- 如果局部标识符的类型已知，又容易序列化，MetaOCaml 在编译时就把对相应提升函数的调用编进去。也就是说，如果 `.< ... x ... >.` 中的 `x` 有某个特定的类型 `t`（整数、浮点数、字符串、布尔、字符，以及另外几种），这次 CSP 出现就解释成好像写的是 `.< ... .~(lift_t x) ... >.` 一样。
- 对其余一切类型（包括多态类型），MetaOCaml 都把这次 CSP 出现解释成好像写的是 `.< ... .~(dyn_quote x) ... >.` 一样。其中，`dyn_quote` 是 MetaOCaml 的一个内部函数，试着把一个值转换成这个值的代码。这个函数在不知道类型的情况下，查看#emph[运行时]的值。
  - 如果值容易序列化（即看上去像个整数、浮点数或字符串），就把它转换成相应的字面量。例如，一个看上去像整数 0 的值会被转换成代码值 `.<Obj.magic 0>.`。别忘了，`0`、`None`、`[]`、`false` 等在运行时统统表示成整数 0；所以才需要这么一点魔法。
  - 如果值看上去不容易序列化，`dyn_quote` 就生成一个实质上是“闭包”的东西：把这个值与代码 `.<csp_x>.` 配成一对，其中 `csp_x` 是个新鲜标识符，假定运行代码时会把它绑定到这个值上。字节码的 `run` 确实会作这样的绑定。因此，它支持一切类型的 CSP。本机代码的 `run` 目前不支持这样的“代码闭包”（不过将来要是有需求，也许会支持）。打印代码值时，#emph[不会]显示 `csp_x` 这些标识符本该绑定到的值（因为没法序列化，因而也没法打印）。

换句话说，容易序列化的就按值解释（复制），其余一律按引用解释。

从 N107 起，MetaOCaml 还提供了一组提升模块，签名为

```ocaml
module type lift = sig
  type t
  val lift: t -> t code
end
```

帮助提升 option、表#footnote[译注　原文此处作 lift，按上下文当为 list。]、数组类型的值。要序列化某些特定的 CSP 时，我们鼓励用户在自己的代码里用上这样的提升器。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/")[Reconciling Abstraction with High Performance: A MetaOCaml approach] \
书中第 3.2.1 节“A Digression on CSP”讲了显式提升，从 N107 起就实现了（包括提升表、option 值，尤其是数组）。

== 下一步的打算

MetaOCaml 有一个内容广泛的研究开发计划。研究方面，要发展一种把对象、模块和 GADT 都考虑在内的分阶段演算。模块和对象都是绑定形式，要给它们做分阶段就很复杂。我们得作适当的改名，还得检查生成的标识符在所得代码里有没有落得无人绑定。把分阶段和模块（最近也成了一等的）结合起来也很有意思。既然分阶段和模块都是对代码作抽象，能不能干脆把分阶段用作模块系统？还有一项工作，是证明对 CSP 的限制能避开泛化带来的不可靠性问题。

用户层的开发工作最为广泛：还需要更多“运行”代码值的办法，把它们翻译成 C、Fortran、LLVM、Verilog。这样，MetaOCaml 就可以用来生成由特化的 C 等代码组成的库了。用户层的 MetaOCaml 开发入门的代价最低（无须了解 OCaml 的内部构造），也给开发者留下了广阔的天地。人人都能出力，人人都受欢迎。

== （BER）MetaOCaml 简史

BER MetaOCaml 脱胎于最初的 MetaOCaml，从它的实现所留下的经验教训中得益良多。BER MetaOCaml 的根基是那些已经证明行得通的办法。看看 MetaOCaml 的历史，就明白为什么要做 BER MetaOCaml 了。

最初的 MetaOCaml 的 CVS 仓库里有个有趣的文件，记着几条简短的笔记，是 Xavier Leroy 和 Walid Taha 于 2000 年 9 月 29 日在巴黎会面时记下的。有一条格外醒目：“我们（Xavier！）把 ‘run bracket 1’ 编译出来，跑起来了！！”不妨把这一刻看成 MetaOCaml 的诞生。

MetaOCaml 起初是 OCaml 的一个分支，走的是 MetaML 的路子。Walid Taha 作设计、定架构，Cristiano Calcagno 作开发，到了 2003 年，MetaOCaml 就有了今天的模样。那年年底出现了环境分类器。2004 年加入了本机代码编译和外包（把生成的代码翻译成 C 和 Fortran）。

MetaOCaml 开发期间，OCaml 主线也在发布新版本，有时有大量的修正和改进。MetaOCaml 团队跟踪 OCaml 的新版本，把改动合并进 MetaOCaml。（MetaOCaml 的版本号就以 OCaml 的发行版本号为基础。）合并并不轻松。举例说，OCaml 编译器里每添一个处理 `Parsetree`（AST）或 `Typedtree` 的函数，就得改动它，让它也能处理 MetaOCaml 对这些数据结构的扩展。随着两门语言渐行渐远，合并的过程也越来越痛苦。例如，在 MetaOCaml 3.07 中初次露面的本机代码编译，依赖于 SCaml。那是 pulsesoft.com 的 malc 为了支持动态链接给 OCaml 打的一大套补丁。OCaml 3.08 带来了许多与 SCaml 不兼容的改动。于是，到了 MetaOCaml 3.08，本机代码编译方式就不能用了。2005 年夏天，重新设计了 SCaml 补丁，不改动 OCaml 的任何代码就实现了动态链接中用得着的部分，这才恢复了这种编译方式。重获新生的本机代码编译一直活到了最后。

2006 年，MetaOCaml 成了 Concoqtion 的基础。OCaml 与 MetaOCaml 的分歧越来越大，合并改动也越来越困难。项目经费告罄，眼看着又得合并 OCaml 3.10 和 3.11 里的许许多多改动，令人望而却步，MetaOCaml 的开发就此停了下来。最后发布的版本是 3.09.1 alpha 030。

最初的开发团队虽已无力继续支持 MetaOCaml，这门语言的用户，尤其是 Jacques Carette，却不忍看着它半途而废。在 Jacques Carette 的敦促下，2010 年 2 月着手合并 OCaml 3.11 的改动。没有经费，资源又有限，非得紧跟 OCaml 主线、想尽一切办法避免分道扬镳不可。凡是跟分阶段没有直接关系的东西，一概删掉，包括标记消去和 Concoqtion。这样，OCaml 发行版里受 MetaOCaml 影响的文件少了 23 个。Walid Taha 建议把这条新的、只留下最低限度功能的 MetaOCaml 分支取名为 BER MetaOCaml。它的第一个版本 N002 于 2010 年 3 月 1 日发布。

BER MetaOCaml 确立了内核与用户层的分离。跟操作系统内核一样，改动 MetaOCaml 的内核就得“重启”（重新编译 MetaOCaml），还可能弄得系统没法用。用户层的改动只影响特定的程序，开发起来也容易些。MetaOCaml 内核负责产生代码值并检查其类型。用户层负责处理或者说“运行”代码值：美化打印，执行，编译成字节码、本机代码、C，等等。程序员可以写出处理代码值的新办法——比如把它们编译到 LLVM 或 JavaScript——而不用改动 OCaml 或 BER MetaOCaml。在 BER N002 发行版中，内核包括给 OCaml 发行版打的 59KB 补丁和 54KB 长的 `typing/trx.ml`；用户层包括一个美化打印器（59KB 源代码），以及对以字节码方式执行生成的代码和定制顶层环境的支持（两项合计 3KB）。此外还有 20KB 的测试代码。

给 OCaml 打的 59KB 补丁，看上去挺大。其中有一部分是非打不可的。BER MetaOCaml 给 AST 数据类型 `Parsetree` 加了表示分阶段构造的变体 `Pexp_bracket`、`Pexp_escape`、`Pexp_run`、`Pexp_cspval`，所以 OCaml 里凡是处理 AST 的地方都得改。编译器里跟 AST 打交道的地方可真不少。在一门多阶段语言里，每个表达式都对应一个阶段层级，或是当前阶段，或是一个比一个更往后的某个将来阶段。最初的 MetaOCaml 用 `value_description` 记录里额外加的一个字段 `val_level` 存放层级；这个记录为每个标识符保存类型和其他信息。从标识符到 `value_description` 的映射就是定型环境，整个类型检查器到处都在用它。所以，添一个新字段就得改动许许多多的地方。OCaml 每出个新版本，类型检查器都改动不小。要把这些改动统统集成到 MetaOCaml 里，还得照顾到新字段 `val_level`，是件苦差事。其实是可以免掉的：不妨换个办法把标识符与层级联系起来，在环境里加一个新映射，告诉我们每个#emph[将来阶段]的标识符的层级。凡是不在这个映射的定义域里的标识符，一概当作当前阶段的。这样，`value_description` 记录就能原封不动。BER MetaOCaml N100（见下文）走的就是这条路。最初的 MetaOCaml 还进一步改动了 AST，存放生成的代码所用的数据构造子的信息（实际上，对应于生成的代码的 AST，把类型检查器的整个当前阶段的环境都装进去了）。给 OCaml 打的许多补丁就是这么来的。BER N100 对构造子加了本页别处讲过的限制，省掉了对 AST 的额外改动，也就用不着再给 OCaml 打那些补丁了。可见，要是以拉近 MetaOCaml 与 OCaml 的距离为目标，确实可以把对 OCaml 的改动量减到最小，BER N100 已经说明了这一点。

OCaml 3.12 版给这门语言带来的新特性之多出人意料，比如一等模块。OCaml 4.0 又加入了 GADT 和动态链接。要把那么多改动集成进 BER MetaOCaml N002，想想就叫人泄气。2013 年 1 月开发、1 月 31 日发布的 BER MetaOCaml N100 是从头重新实现的 MetaOCaml。BER N100 没有把 OCaml 4.0 合并到 MetaOCaml 分支里，而是另起炉灶。拿来 OCaml 发行版，给它的 AST 加上分阶段构造，然后不断添加代码，直到这些构造都得到了充分的处理——直到整个 OCaml 代码里再也找不出一个没穷尽所有情形的模式匹配。穷尽性检查帮了大忙。我们格外小心，尽量少改 OCaml 的数据结构。细看 BER N100 发行版的组成：内核包括给 OCaml 文件打的 49KB 补丁（改动了 28 个 OCaml 文件，其中 6 个的改动微不足道），以及 77KB 长、彻底重写、有大量注释的 `typing/trx.ml`。用户层包括 58KB 的美化打印器（Jacques Carette 作了大幅修改），以及几个支持顶层环境和 `run` 的小文件，后者总共 3KB。测试有 54KB，其中首次有了一套回归测试。BER N100 对 OCaml 动的手脚小多了：不妨比较一下给 OCaml 类型检查器主体 `typing/typecore.ml` 打的补丁有多大，为检查分阶段构造的类型所作的改动大都在这里。上一个版本 BER N004 的补丁把增、删的行连同上下文算在一起有 564 行；如今只有 328 行。

2013 年 11 月发布的 BER MetaOCaml N101 对 MetaOCaml 作了进一步的清理。作用域挤出检查用下来效果很好，让我们得以去掉环境分类器，从而大大简化了分阶段构造的类型检查。运行代码的操作不再需要专门的类型检查规则了。在 BER N101 中，它成了一个普通函数，搬出了 MetaOCaml 内核。内部方面，BER N101 改进了作用域挤出检查，优化了分阶段构造的翻译，尤其是绑定形式的翻译。代码的美化打印已成为 OCaml 的一部分，所以也就无须单独维护了。

2015 年 1 月 1 日发布的 N102 版又是一次大规模重写，用户却几乎看不出什么变化。BER N102 的代码大量使用了属性这一 OCaml 4.02 的新特性。分阶段标注——括号、转义和 CSP——如今真的就是标注了：`Parsetree` 和 `Typedtree` 上的属性。有一个 `Typedtree` 特有的属性标出 non-expansive 节点（检查节点是否 non-expansive 是在翻译括号之前，检查的结果却在翻译之后才用得着）。`value_description` 上的一个属性指明值所在的阶段层级。类型检查过后，不必再单独遍历一趟 `Typedtree` 来翻译括号和转义了。这就是说，代码里要是没有分阶段标注，MetaOCaml 就没有什么实质性的开销。BER N102 开始改造跨阶段持久性；相当多的 CSP 已经能打印了，更要紧的是，能序列化了。无法序列化的 CSP 曾是实现原生 MetaOCaml 唯一的障碍。OCaml 发行版里要由 MetaOCaml 打补丁的文件，从 32 个减到了区区 7 个。补丁也缩小到 34KB。如今已经很有希望，MetaOCaml 能成为一个普通的库或插件，无须再维护一个分支。

N104 版（2017 年 1 月 1 日）恢复了原生 MetaOCaml，并实现了两个在 MetaOCaml 或 MetaML 里从未见过的新特性：一等模式匹配和作为原语的 let 插入。

N107 版（2018 年 10 月 5 日）换了个办法恢复了外包，又加入了显式提升。代码类型不再是特殊的、预定义的了（这意味着 MetaOCaml 只改动 4 个 OCaml 文件：词法分析器、语法分析器、美化打印器和 `typecore.ml`）。

N111 版（2020 年 10 月 5 日）加入了 let rec 插入：一种生成规模在静态时未知的相互递归定义的设施。如今能控制 let 插入的作用域了，let 绑定的表达式带有效应时，这往往是必需的。作用域正确的保证依然成立。外包也打磨得更好了。

N114 版（2023 年 5 月 11 日）重新实现了外包，加入的东西中有规范化（去掉 `@@` 和 `|>`，理顺嵌套的 let 绑定，能轻易把 let 绑定往外提的地方就往外提）。可变变量和指针类型都得到了支持，不加限制。如今对外包的支持是完整的，一直到打印出 C99 的 C 代码。中间语言 offshoringIR 在 MetaOCaml 之外也能用（用来生成 C 或 WASM 等）。CSP 重新实现了：无法序列化的 CSP 转换成顶层的 let 绑定。现在我们用的是 `Parsetree` 扩展节点 `metaocaml.bracket` 和 `metaocaml.escape`。词法分析器如今能自行适应了：在看到第一个 `.<`（左括号）之前，它对 `.>` 的词法分析与 OCaml 分毫不差。

N153 版（2025 年 5 月 6 日）让 MetaOCaml 跟上了 OCaml 5.3.0。OCaml 5.x 对 AST（`Parsetree`）和 `Typedtree` 作了大改动，尤其是涉及函数的地方。让 MetaOCaml 适应这些改动，颇费了点工夫。非常感谢 OCaml 团队合并了为分阶段标注而修改 OCaml 文法的补丁。这让 MetaOCaml 的维护容易多了。

开发一门新语言，尤其是维护它，工程浩大。把一门新语言做成一门维护得很好的语言的方言，虽不容易，却有多方面的回报。

=== 参考文献

#link("https://okmij.org/ftp/ML/metaocaml-files.pdf")[The MetaOCaml files: Status report and research proposal] \
发表于 2010 ACM SIGPLAN Workshop on ML 非正式论文集的扩充摘要

#link("https://okmij.org/ftp/ML/ml2013-talk.pdf")[`ml2013-talk.pdf`]（200K） \
MetaOCaml lives on: Lessons from implementing a staged dialect of a functional language \
2013 年 9 月 22 日在美国马萨诸塞州波士顿举行的 ACM SIGPLAN Workshop on ML 上所作报告的带注解幻灯片

#link("https://okmij.org/ftp/ML/MetaOCaml.html#ber-design")[The Design and Implementation of (BER) MetaOCaml]

== 致谢

BER MetaOCaml 是对最初的 MetaOCaml 的一次彻底重写。

最初的 MetaOCaml 的经费主要来自 Walid Taha 主持的美国国家科学基金会（NSF）项目 “ITR/SY(CISE): Putting Multi-Stage Annotations to Work”。分阶段最初的开发和实现大部分是 Cristiano Calcagno 做的。Edward Pizzi 实现了代码的美化打印，后来 Jacques Carette 作了修改。INRIA 的 Xavier Leroy 在编译器的具体细节上帮了忙。

非常感谢 Jacques Carette、Walid Taha、Jeremy Yallop、Yukiyoshi Kameyama 和他在筑波大学的实验室的成员们、单中杰（Chung-chieh Shan）、Cedric Cellier、Jun Inoue 同我作了许多有益的讨论，给了我许多鼓励。也感谢 Tran Minh Quang、Mustafa Elsheik 和 Nicolas Ojeda Bar 报告问题和参与测试。
