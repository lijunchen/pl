#import "../common.typ": *

= let (rec) 插入：生成（相互）递归的定义 <oleg-genletrec>

#note[原文：#link("https://okmij.org/ftp/meta-programming/genletrec/")[let (rec) insertion: Generating (mutually) recursive definitions]，作者最后更新于 2023 年 1 月 1 日。]

- 不靠效应、灯光与魔术的 let (rec) 插入
- 用纯粹的普通 OCaml 写的、带 let 插入、letrec 插入和相互 letrec 插入的嵌入式二阶段 DSL，或者说：可执行的指称语义
- #link("https://okmij.org/ftp/ML/MetaOCaml.html#letrec")[MetaOCaml 中的 let rec 插入]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）
- 生成相互递归的定义

== 不靠效应、灯光与魔术的 let (rec) 插入

程序生成中的 #emph[let 插入]，是指产生带有定义（let 语句）的代码。在生成的代码中，定义在使用之前；可是在代码生成的过程中，却是‘使用’在先：我们甚至可能要等碰上一个重复出现的表达式，才知道需要一个定义。所以，定义是‘事后’才生成的，这就是这一过程难以理解、难以实现的原因——带参数的、递归的、相互递归的定义更是如此。

我们早先提出过一个做 #emph[let (rec) 插入]——也就是生成（相互递归的）定义——的接口，展示了它的表达力和应用，却没有展示它的实现；那个实现靠的是效应和编译器的魔法。

现在我们说明如何理解 let 插入，从而用普通的 OCaml 实现它。我们给出了 let (rec) 插入的第一个指称语义，它完全不依赖任何效应。这一形式化指导了当前版本 MetaOCaml 中 let (rec) 插入的实现。

我们不仅说明了 let 插入究竟#emph[意味着]什么，不仅建立了第一个统一处理 let 插入、letrec 插入和相互 letrec 插入的形式模型，不用任何 continuation 效应或状态效应，还简化了先前提出的生成相互递归定义的接口。特别是，记忆化自然而然地就有了，不再需要显式的带记忆化的不动点组合子。这一简化使当前 MetaOCaml 中的实现变得直截了当。

与 Jeremy Yallop 合作。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/genletrec/genletrec.pdf")[`genletrec.pdf`]（365K） \
PEPM 2022 上宣读的短文。2022 年 1 月 18 日（线上）#link("http://doi.org/10.48550/arXiv.2201.00495")[doi:10.48550/arXiv.2201.00495]

#link("https://okmij.org/ftp/meta-programming/genletrec/talk.pdf")[`talk.pdf`]（158K） \
PEPM 2022 报告的幻灯片（有录像）

后文“用纯粹的普通 OCaml 写的、带 let 插入、letrec 插入和相互 letrec 插入的嵌入式二阶段 DSL”一节

后文“生成相互递归的定义”一节 \
相互递归的 let 插入接口的推导与示例（本文对它做了简化）

== 用纯粹的普通 OCaml 写的、带 let 插入、letrec 插入和相互 letrec 插入的嵌入式二阶段 DSL

把 let rec 插入形式化的成果之一，是带 let rec 插入的代码生成的实现——不用协程、定界 continuation、状态，也不用别的运行时或编译器魔法。它是用纯粹的普通 OCaml 写的——纯粹是指不用任何效应，除了标准库以外也不用任何库、扩展等等。要在自己的语言或框架中实现 let (rec) 插入，可以拿它作原型。事实上，MetaOCaml 中的实现就曾以它为原型，颇见成效。

这个实现同时也是带（相互递归的）let 插入的二级分阶段的可执行指称语义。上面那篇论文就用它验证了所有例子的全部语义演算。

实现的形式是一个以 tagless-final 风格嵌入 OCaml 的二阶段 DSL。

基础演算：大体上就是 PCF，也就是 OCaml 最基本的、无副作用的子集。它是宿主语言的基础，也是目标语言（生成的代码所用的语言）

- #link("https://okmij.org/ftp/meta-programming/genletrec/base.mli")[`base.mli`]（2K） \
  表示成 OCaml 签名的基础演算
- #link("https://okmij.org/ftp/meta-programming/genletrec/sugar.ml")[`sugar.ml`]（\<1K） \
  语法糖

代码生成组合子，加进基础语言使之分阶段

- #link("https://okmij.org/ftp/meta-programming/genletrec/codec.mli")[`codec.mli`]（3K）

例子

- #link("https://okmij.org/ftp/meta-programming/genletrec/ex0.ml")[`ex0.ml`]（2K） \
  入门的例子，取自 genletrec 论文的第 1、2 节
- #link("https://okmij.org/ftp/meta-programming/genletrec/ex1.ml")[`ex1.ml`]（5K） \
  非递归 genlet 的例子
- #link("https://okmij.org/ftp/meta-programming/genletrec/exm.ml")[`exm.ml`]（3K） \
  带记忆化的非递归 genlet
- #link("https://okmij.org/ftp/meta-programming/genletrec/exA.ml")[`exA.ml`]（3K） \
  带记忆化的递归 genlet：Ackermann 函数
- #link("https://okmij.org/ftp/meta-programming/genletrec/exM.ml")[`exM.ml`]（3K） \
  相互递归的定义

Base 的实现（即指称语义）

- #link("https://okmij.org/ftp/meta-programming/genletrec/base_r.mli")[`base_r.mli`]（\<1K） \
  #link("https://okmij.org/ftp/meta-programming/genletrec/base_r.ml")[`base_r.ml`]（2K） \
  R 语义：有类型的 Church 风格 lambda 演算的标准 Scott–Strachey 语义
- #link("https://okmij.org/ftp/meta-programming/genletrec/base_p.mli")[`base_p.mli`]（\<1K） \
  #link("https://okmij.org/ftp/meta-programming/genletrec/base_p.ml")[`base_p.ml`]（4K） \
  S 语义：语义域是（代码的）字符串的集合

代码生成的实现（语义）

- #link("https://okmij.org/ftp/meta-programming/genletrec/codec_r.ml")[`codec_r.ml`]（16K） \
  宿主演算（基础演算加代码生成组合子）的 R 语义，以生成的代码的语义（R 或 S）为参数

工具

- #link("https://okmij.org/ftp/meta-programming/genletrec/util.ml")[`util.ml`]（2K） \
  工具与通用函数
- #link("https://okmij.org/ftp/meta-programming/genletrec/exec_loc.ml")[`exec_loc.ml`]（2K） \
  执行树中的位置
- #link("https://okmij.org/ftp/meta-programming/genletrec/Makefile")[`Makefile`]（2K）

== 生成相互递归的定义

许多函数式程序——状态机、自顶向下和自底向上的语法分析器、求值器、GUI 初始化图等等——用一组相互递归的绑定来表达最为方便。所以，人们自然期望程序生成器（比如用 MetaOCaml 写的生成器）能构造带相互递归的程序。

遗憾的是，目前 MetaOCaml 只能构造大小在生成程序中写死的递归组。一般情形需要引用以外的东西，而且似乎会削弱对结果代码的静态保证。我们描述了其中的难点，提出了一个新的语言构造，用来可靠地生成任意大小的绑定组，并用一组例子加以说明，涉及相互递归、`n` 元递归、异质递归、值递归和多态递归。

与 Jeremy Yallop 合作。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/genletrec/pepm2019.pdf")[`pepm2019.pdf`]（628K） \
短文，发表于 2019 年 ACM SIGPLAN 部分求值与程序操纵研讨会（PEPM）论文集，2019 年 1 月 14–15 日#footnote[译注　原文作“January 14-15, 2009”，应为 2019 年。]，葡萄牙卡斯凯什 \
#link("http://doi.org/10.1145/3294032.3294078")[doi:10.1145/3294032.3294078]

#link("https://okmij.org/ftp/meta-programming/genletrec/simple.ml")[`simple.ml`]（10K） \
论文大部分内容的代码，包括生成递归（而非相互递归）的定义。事实证明，MetaOCaml 已经支持生成递归的定义。

#link("https://okmij.org/ftp/meta-programming/genletrec/dummy_genletrec.ml")[`dummy_genletrec.ml`]（6K） \
论文所提议的 `genletrec` 原语的原型。它只是个原型；完整的实现需要修订 MetaOCaml（此后已经完成）。

#link("https://okmij.org/ftp/meta-programming/genletrec/token.mli")[`token.mli`]（\<1K） \
一个例子中的记号接口；这个例子根据有限状态机的描述，生成一个有限状态识别器，形式为一组相互递归的函数。例子是用 `genletrec` 原型实现的。

前面“不靠效应、灯光与魔术的 let (rec) 插入”一节 \
改进的、大为简化的接口，已在 MetaOCaml（BER N111）中实现
