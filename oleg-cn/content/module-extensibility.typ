#import "../common.typ": *

= 模块的可扩展性与分离编译 <oleg-module-extensibility>

#note[原文：#link("https://okmij.org/ftp/ML/module-extensibility.html")[Module Extensibility and Separate Compilation]，作者最后更新于 2025 年 4 月 4 日。]

模块有两个好处：一是能安全地重新链接到同一接口的另一个实现，二是能以非破坏的、无需复制粘贴的方式扩展库。可是一旦接口、实现和客户代码都分离编译，这两个好处就成了问题。我们以一个从实际应用中抽象出来的例子，讲解这些问题和已找到的变通办法，并由此提出两条调整 OCaml 分离编译的简单建议。

- 引言
- 贯穿全文的例子
- 一个签名，多个实现
- 往签名和实现里添加内容
- 结论

== 引言

ML 模块系统作为一种抽象工具，对大规模开发特别有用。分离编译从一开始就是 OCaml 的一大特色，它显著增强了可伸缩性（scalability），也增添了开发的乐趣。然而，模块系统与分离编译的相互作用并不都那么顺畅。例如，签名或结构可以单独成为一个编译单元（分别是 `.mli` 或 `.ml` 文件），函子却不行。本文介绍妨碍可扩展性和增量开发的两个分离编译问题：重新链接到库的另一个实现，以及给库扩展新的操作。我们认为，为了使用另一个或扩展了的库实现而去编辑现有的代码是不可接受的；做扩展时，我们希望原有的源代码保持原样，只引用它而不复制它。理想情况下，现有的代码应该一点也不必重新编译。

具体地说，假设有接口 `LA.mli` 和它的两个实现 `EvalA.ml`、`PpA.ml`，#emph[没有] `LA.ml`。我们想把 `LA` 当作普通的库，编写用户代码 `ExA.ml`：

```ocaml
open LA
... 使用 LA 操作的代码 ...
```

把这段代码编译成 `ExA.cmo`，再把#emph[这个编译好的 `ExA.cmo`] 链接到 `LA` 的实现 `EvalA.cmo` 或者 `PpA.cmo`。这在许多语言（比如 C）中轻而易举，在 OCaml 中却几乎办不到。（平心而论，在 C 中之所以这么简单，是因为 C 没有模块系统。）再看下一个问题：假设 `EvalA.ml` 有公开接口 `EvalA.mli`，把实现细节抽象掉了。如果实现新的操作需要用到被 `EvalA.mli` 接口抽象掉的细节，那么要往接口和实现里都添加一个新操作——又不碰、不复制原来的文件——同样几乎办不到。

模块系统与分离编译之间这种成问题的相互作用，是在“编译器：增量地、可扩展地”这门课中凸显出来的。虽然最终找到了变通办法（见下文），这些办法仍让人觉得不满意，哪怕纯粹是审美上的不满意。我们提出两条建议，或许能成为令人满意的解决办法。

我要赶紧说明，问题不在模块系统本身，而在它与分离编译的相互作用。简单地说，一个模块（结构）可以归属几个签名（抽象程度各不相同）；同样，一个签名也可以归属给几个结构（即这个签名的不同实现）。可惜分离编译强制 .ml（模块）文件和 .mli（签名）文件一一对应，这就妨碍了可扩展性。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Compiler/")[Compilers: Incrementally and Extensibly]（已收入本文集的《逐步构造可扩展的编译器》） \
那门编译器课程

== 贯穿全文的例子

本节表明，可扩展、增量开发与改进的理想是可以实现的。签名与结构（模块）之间的多对多关系自然而然地出现了。从这个贯穿全文的例子可以一窥编译器课程：我们将要看到的可扩展性，正是那门课所追求的可扩展性。不过，本节的全部开发都放在一个文件里。

这个例子讲的是 DSL 嵌入：它是 tagless-final 风格的典型例子。这里的 DSL 只有整数和减法，刚好够说明问题。形式上，它的语法由下面的签名定义：

```ocaml
module type LA = sig
  type repr
  val int : int -> repr
  val sub : repr -> repr -> repr
  val observe : repr -> unit
end
```

也就是说，DSL 表达式表示为抽象类型 `repr` 的 OCaml 值，由操作 `int` 和 `sub` 产生。（完整的）表达式还可以观察，也就是打印出来。（观察的类型本可以更有意思；就我们的讲解而言，打印就够了。）

定义好 DSL，就可以写它的表达式了，如下所示。这些表达式以 `LA` 签名的实现——DSL 解释器——为参数。

```ocaml
module ExA(L:LA) = struct
  open L
  let term = sub (sub (int 4) (int 0)) 
                 (sub (int 0) (int (-1)))
end
```

可以设想 `LA` 的许多实现。大概最先想到的是元循环求值器，它把 DSL 的操作映射为 OCaml 的操作。

```ocaml
module EvalA = struct
  type repr = int
  let int x = x
  let sub   = (-)
  let observe = Printf.printf "The result: %d\n"
end
```

用 `EvalA` 解释示例表达式 `ExA`：

```ocaml
let module M = ExA(EvalA) in EvalA.observe M.term
```

打印出预期的结果 `3`。

不用多久就能想到 `LA` 的其他实现，比如美化打印它的表达式：

```ocaml
module PpA = struct
  open Seq
  type repr = string t
  let int x = string_of_int x |> return
  let paren e = ...
  let sub x y = append x (cons " - " y) |> paren
  let observe x = ...
end
```

用 `PpA` 解释同一个 `ExA`：

```ocaml
let module M = ExA(PpA) in PpA.observe M.term
```

打印出的结果是 `((4 - 0) - (0 - -1))`。

这样，我们看到了实现同一个签名 `LA` 的两个模块（结构）——`EvalA` 和 `PpA`。在编译器课程中，类型检查器、代码生成器等等，都是定义源语言的那个签名的解释器。

我们给 DSL 再扩展一个操作：乘法。先扩展语言的定义：

```ocaml
module type LB = sig
  include LA
  val mul: repr -> repr -> repr
end
```

模块系统让我们照字面写出自己的意思：拿来一组现有的定义，往里添加。旧版本保持原样：既不修改，也不复制。现在可以写带乘法的 DSL 表达式了（并且原样复用以前的表达式）：

```ocaml
module ExB(L:LB) = struct
  open L
  module EA = ExA(L)
  let term = mul EA.term (int 2)
end
```

扩展求值器与扩展语言定义一样简单，只要添上对新操作的解释：

```ocaml
module EvalB = struct
  include EvalA
  let mul = ( * )
end
```

`EvalB` 是 `EvalA` 的扩展，所以它能解释旧例子 `ExA`，结果相同：

```ocaml
let module M = ExA(EvalB) in EvalB.observe M.term
```

换句话说，我们把现有的用户代码 `ExA`——#emph[原样]，不做任何修改——与 `LA` 库的一个增强／改进了的实现“链接”了起来。不用说，`EvalB` 也能解释扩展了的例子 `ExB`：

```ocaml
let module M = ExB(EvalB) in EvalB.observe M.term
```

打印出的结果是 `6`。我们刚刚看到，同一个模块 `EvalB` 归属了两个不同的签名：`LA`（因此可以把 `ExA` 应用于它，`ExA` 要求实参是签名为 `LA` 的模块）和 `LB`。

扩展 `PpA` 得到 `PpB` 也同样直截了当：

```ocaml
module PpB = struct
  include PpA
  open Seq
  let mul x y = append x (cons " * " y) |> paren
end
```

扩展后的 `PpB` 既能美化打印旧的 `ExA`（结果相同），现在也能美化打印 `ExB`。

这样，我们具体地看到了可扩展性意味着什么，以及模块与签名之间的多对多对应在其中起什么作用。不过，所有代码都在一个文件里——是一起编译的，而不是分离编译的。

=== 参考文献

#link("https://okmij.org/ftp/ML/module-ext/warmup.ml")[`warmup.ml`]（3K） \
这个例子的完整代码：全在一个文件里。

== 一个签名，多个实现

DSL 变大以后，把定义和实现都放在一个文件里就显得笨重了。分成几个文件有助于集中精力、协作和版本控制，理想情况下还能加快（重新）构建。本节讨论上述例子第一部分的分离编译：签名 `LA` 的两个实现 `EvalA` 和 `PpA`，以及它们与用户代码 `ExA` 的链接。用户代码也分离编译，它不知道有哪些实现，应该不加改动、甚至不必重新编译就能与其中任何一个链接。可惜实际上链接不了——除非改动代码库，修改或添加源文件。重新链接免不了要重新编译。本节讲述原因、变通办法，以及 OCaml 可以怎样修改，使这些变通办法不再必要。

=== 把接口和实现分到各个文件里

我们先把例子的代码分到几个文件里——并看到结果远不能令人满意。

DSL 的定义放进文件 `LA.mli`：

```ocaml
type repr
val int: int -> repr
val sub: repr -> repr -> repr
val observe: repr -> unit
```

每个实现也各有自己的文件。求值器在文件 `EvalA.ml` 中，内容是

```ocaml
type repr = int
let int x = x
let sub   = (-)
let observe = Printf.printf "The result: %d\n"
```

美化打印器在 `PpA.ml` 中。文件 `LA.mli` 编译时，就好像它的内容外面包了一层 `module type LA = sig ... end`。同样，`EvalA.ml` 编译时假定外面包着 `module EvalA = struct ... end`。这一假定是 OCaml 提供的方便的语法糖。

可惜这种语法糖不适用于函子，比如 `ExA`——我们这个 DSL 的用户。函子当然可以放进一个文件，比如 `ExAFunc.ml`：

```ocaml
module ExA(L: module type of LA) = struct
  open L
  let term = sub (sub (int 4) (int 0)) 
                 (sub (int 0) (int (-1)))
end
```

正如刚才解释的，它编译时就好像外面包了一层 `module ExAFunc = struct ... end`。也就是说，这个函子不是作为顶层（姑且这么说）编译的，而是作为另一个模块的一部分编译的。这一区别在链接时就显现出来了。

要构建完整的程序，得显式地把函子 `ExA` 应用于 `LA` 的一个合适的实现，比如 `EvalA`。我们需要一个链接文件（姑且这么叫）：`ExAEval.ml`，内容如下。

```ocaml
let module M = ExAFunc.ExA(EvalA) in EvalA.observe M.term
```

还需要一个类似的文件 `ExAPp.ml` 来应用美化打印器。假定所有 .mli 和 .ml 文件都已编译，下面的命令行就能针对 `LA` 的 `EvalA` 实现构建整个程序。

```
ocamlc EvalA.cmo ExAFunc.cmo ExAEval.cmo
```

要使用 `PpA` 实现，就这样构建：

```
ocamlc PpA.cmo ExAFunc.cmo ExAPp.cmo
```

/ 优点: 链接是用 OCaml 本身完成的，形式是函子应用。

/ 优点: 这种做法允许在一个程序中多次应用 `ExA`。例如，把 `ExAEval.ml` 和 `ExAPp.ml` 拼接成 `ExABoth.ml`，用它构建出的程序既显示 `ExA` 的表达式的求值结果，也显示它的美化打印结果。

/ 缺点: 构建程序需要 `ExAEval` 这样的链接文件来做函子应用。要让 `ExA` 使用 `PpA` 实现，就得引入一个新的链接文件 `ExAPp.ml`，内容是 `ExAEval.ml` 的副本，把其中的 `EvalA` 换成 `PpA`——要么就就地修改 `ExAEval.ml`。两种选择——带替换的剪切粘贴，尤其是破坏性的修改——都不吸引人。

/ 缺点: `ExAFunc.ml` 编译成函子，因此对 `LA` 操作的调用是间接的。编译好的 `ExAFunc.cmo` 无法从链接时优化中获益。

=== 避开函子

要是能把用户代码 `ExA` 编译成顶层模块而不是函子，该有多好。比如写成文件 `ExA.ml`：

```ocaml
open LA

let term = sub (sub (int 4) (int 0)) 
               (sub (int 0) (int (-1)))

let () = observe term
```

定义都在顶层，不仅看着舒服：`LA` 的操作现在也编译成直接调用了。

`ExA.ml` 确实能编译，尽管 `LA.ml` 并不存在：编译库的用户代码，只需要库的接口 `LA.cmi`。遗憾的是，直接把 `ExA.cmo` 与 `EvalA.cmo` 这样的 `LA` 实现链接起来会失败：

```
ocamlc EvalA.cmo ExA.cmo

Error: Module `LA' is unavailable (required by `ExA')
```

用 `ocamlobjinfo` 查看 `ExA.cmo`，可以看到

```
Unit name: ExA
Interfaces imported:
	79b0e9d3b6f7fed07eb3cc2abb961b91	Stdlib
	d9378d8b5a64375e0a4765907a7028ed	LA
	bf853957655a3a1eb3caac1964887180	ExA
	8f8f634558798ee408df3c50a5539b15	CamlinternalFormatBasics
Required globals:
	LA
```

`ExA.ml` 导入了 `LA` 并使用其操作；不出所料，`ExA.cmo` 中含有对这个接口的引用：接口的名字和散列值。（散列值是编译 `LA.mli` 时算出的，与接口名一起存放在 `LA.cmi` 中。）`LA` 的实现同样会说明它所提供的接口的名字和散列值。名字和散列值匹配，就足以确保一致性，即链接进来的实现确实提供了所需的接口。然而，`ExA.cmo` 不仅引用了导入的接口（即需要其实现的接口），还引用了 `LA` 接口的一个特定实现，它也叫 `LA`。因此，`ExA.cmo` #emph[只能]与 `LA.cmo` 链接——而不能与任何其他可能实现了 `LA` 接口的模块链接。

坚持与某个特定名字的模块链接，而不是与所需接口的任何提供者链接，这种僵硬很奇怪。它源于一个古老的设计决定：分离编译的模块与它所提供的接口必须一一对应。

下面我们说明怎样绕开这一设计决定，让不同的模块都能充当同一签名的实现：实际上也就是让用户代码能与不同的库实现链接。

==== 与任意的实现链接

OCaml 作出的设计决定是：接口（比如 `LA`）的分离编译的实现，必须放在专门名为 `LA.cmo` 的 `.cmo` 文件中。因此，要与 `LA` 接口的 `EvalA` 实现链接，我们别无选择，只能生成名为 `LA.cmo` 的文件。变通办法于是就是：

```
ocamlc -c -o LA.cmo EvalA.ml  # 编译 LA 的一个实现
ocamlc LA.cmo ExA.ml          # 链接
```

这两条命令确实生成了 `ExA` 使用 `EvalA` 实现的可执行文件。要改用 `PpA` 实现，就得这样构建可执行文件：

```
ocamlc -c -o LA.cmo PpA.ml    # 编译 LA 的一个实现
ocamlc LA.cmo ExA.ml          # 链接
```

读者大概已经注意到，链接那一步用的是 `ExA.ml`，而不是预料中的 `ExA.cmo`。也就是说，每与 `LA` 的一个新实现链接一次，就得重新编译一次用户代码。重新链接免不了要重新编译。用户代码之所以得重新编译，是因为它所依赖的接口 `LA.cmi` 在编译实现时改变了：

```
ocamlc -c -o LA.cmo EvalA.ml
```

既然已有 `LA.cmi`，人们会以为编译器这时会检查 `EvalA` 是否满足它，也就是能否把 `LA` 签名归属给 `EvalA`。然而编译器（OCaml 4.14）的做法相当奇怪：它不加警告地#emph[删除]现有的 `LA.cmi`，再根据 `EvalA` 的模块类型生成一个新的。编译器不是把签名归属给实现，而是改动签名去迁就实现。这是当前 OCaml 系统的一个奇怪行为，我们建议消除它。

/ 缺点: 只要不需要在一个程序中同时使用一个签名的两个不同实现，这种做法就适用。

/ 优点: 与新的实现重新链接不会改变代码库：既不修改现有的源代码文件，也不创建新的源代码文件。

/ 缺点: 虽然源代码不用修改，与另一个库实现链接时却得重新编译。

我们这里的变通办法只是部分的：重新链接仍然需要重新编译。

==== 有效地把接口归属给实现

有了 `LA.mli` 这样的接口以及它的（所谓的）实现 `EvalA.ml` 和 `PpA.ml`，人们会以为下面的命令会尝试把接口归属给一个实现：

```
ocamlc -c LA.mli              # 生成 LA.cmi
ocamlc -c -o LA.cmo EvalA.ml
```

如果编译成功，得到的 `LA.cmo` 就可以链接到 `LA` 接口的任何用户。我们刚才看到，这行不通。

尽管如此，还是有可能把分离编译的接口归属给分离编译的、任意命名的实现——也就是绕开分离编译的实现与其接口之间的一一对应。事实上，有两种不同的办法（虽然都不完全令人满意）。

第一种办法用符号链接。假定 `LA.cmi` 已经存在，用户代码 `ExA.cmo` 是针对它编译的。

```
ln -s EvalA.ml LA.ml   # 创建文件 LA.ml，内容与 EvalA.ml 相同
ocamlc -c LA.ml        # 检查 LA.ml 满足 LA.cmi，并生成 LA.cmo
ocamlc LA.cmo ExA.cmo  # 链接
```

第二种办法依靠为每个实现准备显式的接口文件（下一节会详细讲解）。同样，假定 `LA.cmi` 已经存在，用户代码 `ExA.cmo` 是针对它编译的。再假定有文件 `LA-incl.mli`，只有一行：

```ocaml
include module type of LA
```

构建过程如下：

```
ln -s LA-incl.mli EvalA.mli  # 生成 EvalA.mli，实际上等于 LA.mli
ocamlc -c EvalA.mli          # 生成 EvalA.cmi
ocamlc -c -o LA.cmo EvalA.ml
ocamlc LA.cmo ExA.cmo        # 链接
```

倒数第二条编译命令把签名 `EvalA`（实际上就是 `LA`）归属给模块 `EvalA`，并以 `LA.cmo` 的名字编译它。

/ 缺点: 只要不需要在一个程序中同时使用一个签名的两个不同实现，这种做法就适用。

/ 优点: 与另一个实现重新链接时，不必重新编译用户代码。

/ 缺点: 虽然不碰源代码，却因为建立符号链接而动了代码库。项目的构建也变得更复杂。

这一变通办法引出了一条可以付诸行动的建议。

==== 立即可行的建议

像下面这样，把 `A.ml` 以另一个名字 `B.cmo` 编译时，

```
ocamlc -c -o B.cmo A.ml
```

检查是否有 `B.mli`（如果有，检查它是否已编译成 `B.cmi`），并用这个接口归属给 `B.cmo`。换句话说：把 `A.ml` 以另一个名字 `B.cmo` 编译时，表现得就像源文件 `A.ml` 名叫 `B.ml` 一样。

==== 更大的建议

编译好的模块（`.cmo`）中的外部引用，应当引用所需的接口，而不是所需的全局量（模块名）。换句话说，既然编译好的模块与其接口之间的一一对应可以绕开，那么死守它就毫无意义。分离编译不应当限制把签名归属给实现。

=== 参考文献

#link("https://okmij.org/ftp/ML/module-ext/0README.dr")[`0README.dr`]（\<1K） \
完整的源代码（与这个索引文件在同一目录中）

== 往签名和实现里添加内容

本节处理前面“贯穿全文的例子”一节第二部分的分离编译：扩展语言（从 `LA` 到 `LB`）及其实现（从 `EvalA` 到 `EvalB`，`Pp` 也类似）。这里的问题同样是分离编译的实现与其签名一一对应——这同样可以绕开。编译器课程大量使用了这种变通办法——多到围绕它专门写了一个构建系统。这个变通办法相当简单；类似的东西可以纳入 OCaml。

作为准备，我们先修正前面例子中一个即使算不上问题、也算是瑕疵的地方。模块 `EvalA` 和 `PpA` 本意是 `LA` 的实现。然而这个意图并没有明白告诉编译器，因此在分离编译 `EvalA.ml` 和 `PpA.ml` 时无法检查。如果某个实现与接口并不真正匹配，错误要到与用户代码链接时才报告。为了更早地——在编译实现时——报告这类错误，也为了让我们自己明白模块 `EvalA` 要满足的是哪个接口，本该创建 `EvalA.mli`。既然 `EvalA.ml` 要成为 `LA` 签名的实现，`EvalA.mli` 就应该是 `LA.mli` 的副本，或者更好，是对它的引用。也就是说，`EvalA.mli` 只含一行：

```ocaml
include module type of LA
```

如果 `EvalA.ml` 漏掉了，比如说，`int` 操作，它就不再能通过编译：`EvalA.mli`（也就是 `LA.mli`）要求有 `int` 操作。

乍一看，扩展接口和实现似乎很直截了当，与非分离编译时一样。我们引入 `LB.mli`，内容是

```ocaml
include module type of LA
val mul: repr -> repr -> repr
```

（还可以有文件 `EvalB.mli`，内容是它的副本），以及在 `EvalA` 的基础上添加 `mul` 的文件 `EvalB.ml`：

```ocaml
include EvalA
let mul : repr -> repr -> repr  = ( * )
```

可惜 `EvalB.ml` 编译不过：

```
3 | let mul : repr -> repr -> repr  = ( * )
                                      ^^^^^
Error: This expression has type int -> int -> int
       but an expression was expected of type repr -> repr -> repr
       Type int is not compatible with type repr = EvalA.repr 
```

归属给被包含的 `EvalA` 的签名 `EvalA`（它等于 `LA`）使类型 `repr` 成了抽象的。可是要在类型 `repr` 上实现 `mul`，我们得知道 `repr` 的具体类型，确信它是 `int`。

要使用 `EvalA`，理应给它归属一个隐藏实现的签名。但要扩展 `EvalA`，又需要一个暴露全部细节的签名。（白盒测试也需要完全透明的签名。）我们确实需要给同一个模块归属不同的签名。OCaml 的模块系统有这种能力，分离编译却没有。每个 `.ml` 文件只能有一个 `.mli` 文件（由用户指定，或者由编译器隐式生成），其中是要归属给相应 `.ml` 模块的签名。签名一经归属，就去不掉，也不能再归属一个更透明的签名。

变通办法和前面一样直截了当：既然 `EvalA.ml` 只能接受一个归属的签名 `EvalA.mli`，要归属另一个签名，就只好给文件 `EvalA.ml` 另起一个名字，比如 `EvalA_impl.ml`。许多文件系统都允许起别名。扩展后的实现 `EvalB.ml` 于是应当包含 `EvalA_impl`。总起来是：

```
ln -s EvalA.ml EvalA_impl.ml   # 给 EvalA.ml 起别名 EvalA_impl.ml
ocamlc -c EvalA_impl.ml        # 生成 EvalA_impl.cmo
ocamlc -c EvalB.ml             # 编译对 EvalA_impl.cmo 的扩展
```

倒数第二条命令编译 `EvalA_impl.ml`，归属的是（默认的）签名，完全暴露了实现细节。于是最后一条命令编译 `EvalB.ml` 就成功了，因为 `repr` 的具体类型作为 `int` 暴露了出来。

这个变通办法很笨拙，依赖于得建立又得清理的符号链接。前面那条具体的建议如果实现了，就不需要它了。回想一下，那条建议是：像下面这样，把 `A.ml` 以另一个名字 `B.cmo` 编译时，

```
ocamlc -c -o B.cmo A.ml
```

表现得就像源文件 `A.ml` 名叫 `B.ml` 一样。

=== 参考文献

#link("https://okmij.org/ftp/ML/module-ext/0README.dr")[`0README.dr`]（\<1K） \
完整的源代码（与这个索引文件在同一目录中）

#link("https://okmij.org/ftp/tagless-final/Compiler/index.html#build")[编译器课程的构建系统]（已收入本文集的《逐步构造可扩展的编译器》），旨在支持增量的、逐步的开发。

== 结论

在设计分离编译时，OCaml 决定把分离编译的模块与其接口之间的对应限制为一一对应。我们已经表明，这一限制束缚手脚：它使得与另一个或改进了的实现链接、以及实现的扩展与演化都很笨拙（事实上，在找到变通办法之前，似乎根本办不到）。我们还看到了以不同名字编译模块时的古怪行为。虽然这些变通办法短期内够用，但愿这一限制最终能够取消（古怪的行为也能修正）。

我们强调库的非破坏性扩展与演化：要与另一个库链接，或者扩展现有的库，旧代码都不应修改，不应复制／剪切粘贴——甚至不应重新编译。旧的代码库始终可以作为后备。

让旧版本保持原样、不加改动，无论源代码形式还是编译后的形式，这也许会让人想起版本控制。我们的做法不仅对源代码，也对编译产物做了“版本控制”。最主要的是，在我们的开发方式中，不是透过某个仓库特有的界面去看仓库里的 diff，而是#emph[diff 本身就是源代码]。我们把扩展写成某种 diff：引用旧代码，再添上新的定义。因此我们的“diff”是有意为之、语义上有意义的——而且可以当作 OCaml 源代码来看，一切便利都在：语法高亮、跳转到定义、类型提示框、Merlin 等等。编译器课程已经表明，这样的增量开发是可以扩展到大规模的。
