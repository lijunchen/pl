#import "../common.typ": *

= ML 程序设计 <oleg-ml>

#note[原文：#link("https://okmij.org/ftp/ML/")[ML Programming]，作者最后更新于 2026 年 7 月 3 日。]

- #link("https://okmij.org/ftp/ML/generalization.html")[OCaml 类型检查器如何工作——兼谈多态与垃圾回收的共通之处]（已收入本文集）
- #link("https://okmij.org/ftp/ML/MetaOCaml.html")[MetaOCaml：用于多阶段程序设计的 OCaml 方言]（已收入本文集）
- #link("https://okmij.org/ftp/ML/myawk/index.html")[在 OCaml 中写类似 shell、AWK、Perl 的脚本]（已收入本文集）
- #link("https://okmij.org/ftp/meta-programming/calculi.html#staged-poly-gen")[生成带多态 let 的代码：值限制、复制与共享之歌]（已收入本文集的《可靠的代码生成：定义、模型、挑战》）

- #strong[嵌入 OCaml 的领域专用语言（DSL）]

- #link("https://okmij.org/ftp/Computation/typeclass.html")[ML 中的类型类重载和有界多态]（已收入本文集的《类型类的实现与理解》）
- #link("https://okmij.org/ftp/Computation/extra-polymorphism.html")[较简单类型语言中的高级多态]（已收入本文集）
- #link("https://okmij.org/ftp/ML/higher-kind-poly.html")[有界的高阶 kind 多态]（已收入本文集）
- #link("https://okmij.org/ftp/ML/canonical.html")[Canonical structures]：可编程的重载解析（已收入本文集的《Canonical structures：可编程的类型类与 implicits》）
- #link("https://okmij.org/ftp/ML/higher-kind-poly.html#mod-exp")[Modular Explicits]，更简单，也更一般（已收入本文集的《有界的高阶 kind 多态》）

- #link("https://okmij.org/ftp/Computation/fixed-point-combinators.html#Self-")[在 OCaml 中表达多态不动点运算符的种种方法]（已收入本文集的《不动点组合子的多副面孔》）
- 有类型的异质汇集：轻量级 HList
- #link("https://okmij.org/ftp/Computation/extra-polymorphism.html#irregular")[借助范畴论和假装绕开多态的限制]（已收入本文集的《较简单类型语言中的高级多态》）

- OCaml 里一直就有 do-while 循环
- #link("https://okmij.org/ftp/tagless-final/Compiler/index.html#build")[又一个构建系统]：不光是用 OCaml 写的，它本身就是 OCaml（已收入本文集的《逐步构造可扩展的编译器》）
- #link("https://okmij.org/ftp/ML/module-extensibility.html")[模块的可扩展性与分离编译]（已收入本文集）

- #link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[为字节码和本机码两种 OCaml 直接实现定界 continuation]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
- #link("https://okmij.org/ftp/Denotational.html#eff")[在 OCaml 中直接实现 Eff]（已收入本文集的《为语义一辩》）
- 非确定性选择 amb
- 可恢复异常
- #link("https://okmij.org/ftp/continuations/PPYield/index.html#gen-OCaml")[简单生成器]（已收入本文集的《简单生成器：惰性求值的替代方案》）

- 可持久化的双重定界 continuation
- #link("https://okmij.org/ftp/meta-future/")[有类型的分阶段 future]（已收入本文集的《把半隐式的成批远程代码执行看作分阶段》）：把半隐式的、成批的远程代码执行看作分阶段
- OCaml 中（定界的）动态作用域变量

- 类型导向的记忆化
- #link("https://okmij.org/ftp/ML/canonical.html#trep")[类型表示]（已收入本文集的《Canonical structures：可编程的类型类与 implicits》）
- #link("https://okmij.org/ftp/ML/first-class-modules/index.html")[一等模块、泛型程序设计与 GADT]（已收入本文集的《一等模块：隐藏的威力与诱人的前景》）

- #link("https://okmij.org/ftp/Computation/Computation.html#SML-Turing")[Standard ML 中的图灵机]（已收入本文集的《程序设计与计算》）
- 全局量化的局部异常

- #link("http://eptcs.web.cse.unsw.edu.au/content.cgi?ML2014")[前言：EPTCS 198]，2014 年 ML 家族研讨会和 OCaml 用户与开发者研讨会论文集

== 嵌入 OCaml 的领域专用语言（DSL）

嵌入 OCaml 的 DSL 的索引（大多采用 tagless-final 风格）

/ tagless-final 嵌入入门: #link("https://okmij.org/ftp/tagless-final/course/optimizations.html#primer")[tagless-final 初阶]（已收入本文集的《tagless-final 风格中模块化的、可组合的、有类型的优化》）
/ 门与电路：硬件描述 DSL 及其优化: #link("https://okmij.org/ftp/tagless-final/course2/")[讲义]（已收入本文集的《从代数与语义两方面看 tagless-final 优化》）
/ 代数数据类型: #link("https://okmij.org/ftp/tagless-final/datatypes.html")[代数数据类型与模式匹配]（已收入本文集）
/ 有效应的 DSL 的嵌入、分析和编译:
  - #link("https://okmij.org/ftp/tagless-final/nondet-effect.html")[不用单子的效应：非确定性]（已收入本文集的《不用单子的效应：非确定性——回到元语言》）
  - #link("https://okmij.org/ftp/tagless-final/cookbook.html#algeff")[代数效应与 handler 的 DSL]（已收入本文集的《tagless-final 风格：应用与例子》）
  - #link("https://okmij.org/ftp/meta-programming/mutable-var.html#formalities")[带有引用类型、指针、可变变量的 DSL]（已收入本文集的《可变变量与引用类型：揭开左值的面纱，劝大家别再用它》）：把 OCaml 式的引用类型变量翻译成 C 式的可变变量
/ 语言集成查询：数据库专用语言:
  - #link("https://okmij.org/ftp/meta-programming/index.html#QUEL")[QUEL]：语言集成查询及其到 SQL 的编译。无论语言本身还是到 SQL 的变换规则，用户都可以安全地扩展（已收入本文集的《分阶段、程序生成与元程序设计》）
  - #link("https://okmij.org/ftp/meta-programming/index.html#SQUR")[SQUR]：带排序操作 `ORDER BY` 和 `LIMIT` 的语言集成查询。现在编译到 SQL 用的是 normalization by evaluation，不再靠改写（已收入本文集的《分阶段、程序生成与元程序设计》）
/ lambda 演算:
  - #link("https://okmij.org/ftp/tagless-final/semantics.html")[求值器、正规化器与归约器：从指称语义到操作语义]（已收入本文集的《求值器、正规化器、归约器：从指称语义到操作语义》）
  - #link("https://okmij.org/ftp/tagless-final/cookbook.html#ski")[从 lambda 到 SKI]（已收入本文集的《tagless-final 风格：应用与例子》）：lambda 演算（有类型的和无类型的）的 DSL，组合子演算的 DSL，以及从前者到后者的翻译
  - #link("https://okmij.org/ftp/tagless-final/cookbook.html#dblevels")[用 de Bruijn #emph[层级]嵌入 lambda 演算]（已收入本文集的《tagless-final 风格：应用与例子》）
  - #link("https://okmij.org/ftp/Computation/lambda-calc.html#lambda-normalizer-ocaml")[用起来很方便的 lambda 演算嵌入及其（正规序）正规化]（已收入本文集的《Lambda 演算与 lambda 演算器》）
/ 两阶段语言：基于组合子的代码生成:
  - #link("https://okmij.org/ftp/tagless-final/cookbook.html#simple-staging")[简单得出人意料的分阶段实现]（已收入本文集的《tagless-final 风格：应用与例子》）
  - #link("https://okmij.org/ftp/meta-programming/calculi.html#refined-classif")[`<NJ>`]：用可变状态生成代码的 DSL，首次做到了既有类型安全性和卫生性，又不必施加特设的限制（已收入本文集的《细化的环境分类器：用可变单元生成类型安全、作用域安全的代码》）
  - #link("https://okmij.org/ftp/meta-programming/genletrec/index.html#impl")[带有 let 插入、letrec 插入和相互递归的 letrec 插入的两阶段嵌入式 DSL]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》），只用普普通通的 OCaml
  - #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html#tf")[带数组、循环和可变变量的类 C 的 DSL]，以及它到 C 的编译（已收入本文集的《从较高级的语言生成低级代码》）
/ 流:
  - #link("https://okmij.org/ftp/Streams.html#strymonas")[流处理流水线的 DSL]，编译成仿佛手工优化过的命令式代码（已收入本文集的《流与增量处理》）
  - #link("https://okmij.org/ftp/ML/powser.html#design")[无穷流的 DSL]（已收入本文集的《严格乐器上的流之乐》），把惰性、延迟和强制求值都抽象出来
  - #link("https://okmij.org/ftp/ML/myawk/index.html")[在 OCaml 中写类似 shell、AWK、Perl 的脚本]（已收入本文集）
/ 会话类型: #link("https://okmij.org/ftp/Computation/types.html#sessions")[不玩花招的会话类型]（已收入本文集的《类型杂谈》）
/ 多提示符定界控制:
  - #link("https://okmij.org/ftp/continuations/implementations.html")[多提示符定界控制的可执行的直接指称语义]，或者说，完全用 OCaml 写成的、作为 DSL 的 delimcc 库（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）
  - #link("https://okmij.org/ftp/continuations/index.html#multi-atm")[轻轻松松修改回答类型]：带回答类型修改的定界控制的 DSL，以及到 delimcc 接口的编译（已收入本文集的《Continuation 与定界控制》）
/ 自然语言语义:
  - #link("https://okmij.org/ftp/gengo/LG-algebra.html")[把 Lambek 文法作为嵌入式 DSL：语义学家的工具]（已收入本文集）
  - #link("https://okmij.org/ftp/gengo/poly-event/index.html")[多项式事件语义]（已收入本文集的《多项式事件语义：一种无变量的事件语义》）
/ 基本线性代数的 DSL 与模块化的优化: #link("https://okmij.org/ftp/meta-programming/tutorial/")[兼顾抽象与高性能：MetaOCaml 的做法]（已收入本文集），第 4、5 章
/ 图像处理：从解释器到编译器: #link("https://okmij.org/ftp/meta-programming/tutorial/")[兼顾抽象与高性能：MetaOCaml 的做法]（已收入本文集），第 6 章
/ 概率程序设计: #link("https://okmij.org/ftp/kakuritu/Hansei.html#derivation")[嵌入式概率程序设计]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）。DSL 2009 的论文在第 2 节中给出随机程序的两种嵌入：tagless-final 的和直接的（或者说，“很浅的”）。后者依赖于定界控制库 delimcc。

== 类型导向的记忆化

把函数记忆化，就是把已经算出来的、函数的实参与结果之间的对应关系记下来，留待重用。这些对应关系记在一张记忆表里。记忆表可以用泛型的方法构造，它的类型由函数的实参类型自动确定。论文 “Fun with type functions”（第 3.1、3.2 节）描述了在 Haskell 中用类型函数作这样一种泛型构造的办法，还提到了其他构造。用基本相同的办法就能得到泛型的有限映射，见论文第 3.3 节。

我们在 OCaml 中实现了论文中类型导向的记忆化。不得不作的调整还真不少。首先，OCaml 没有类型族，连类型类都没有。我们用的是 Zhe Yang 首创的以类型为索引的值的做法。其次，Haskell 靠的是惰性，我们则显式地用引用单元记录算出来的结果。最后，递归类型还需要借助引用单元多绕一层。这个窍门颇像把普通的不动点组合子变成应用序的不动点组合子所用的 η 展开：不动点的计算得推迟到取不动点所得的函数收到实参之时。尽管如此，算出来的不动点仍应由记忆化后的函数的所有应用共享。

举个简单的例子：把作用于布尔值表的函数记忆化。布尔值表有一个递归类型（积的递归和），可以写成

```
BList = 1 + Bool * BList
```

或者把不动点显式地写出来，

```
blist = mu self.(unit + bool * self)
```

在 OCaml 中，我们这样写：

```ocaml
module BLST =
    FIX(struct type 'self t = (unit,bool*'self) either
               let mdt self =
                 md_sum md_unit (md_prod md_bool self)
        end)

let nil      = BLST.Fix (Left ())
let cons h t = BLST.Fix (Right (h,t))
```

`BLST` 的类型的表达式 `(unit,bool*'self) either` 与数学记法相符。要紧的是，表达式 `md_sum md_unit (md_prod md_bool self)`——从单位类型和布尔类型的记忆化器出发，用记忆化器组合子算出布尔值表上的函数的记忆化器——也与布尔值表的递归类型的数学记法相符。我们的记忆表的确是类型导向的。

=== 版本

当前版本为 2009 年 1 月。

=== 参考文献

Fun with type functions \
与 Simon Peyton Jones 和单中杰（Chung-chieh Shan）合作的工作 \
#link("http://research.microsoft.com/en-us/um/people/simonpj/papers/assoc-types/fun-with-type-funs/typefun.pdf")

#link("https://okmij.org/ftp/ML/memo_type_directed.ml")[`memo_type_directed.ml`]（6K） \
完整的 OCaml 代码与测试

== 有类型的异质汇集：轻量级 HList

异质汇集是一种能够存放不同类型数据的数据类型，同时提供查找、更新、迭代等操作。异质汇集有各种各样，在表示、不变式和访问操作上各不相同。

原来的 HList 提供了一系列异质汇集，从表到开放记录和变体，用类型或类型层面的标签作索引。它也需要繁重的类型层面的计算，牵涉到类型层面的类型相等函数——随之而来的是脆弱的类型推断、叫人看不懂的错误消息和漫长的编译时间。我们给出一个轻量级的异质表库。它只提供表，却也完全用不着类型层面那一套笨重的装置，因而纯用 OCaml 就能实现。

一个嵌套元组就已经是个异质表了。不过，怎样在上面迭代或作 map，却不那么清楚。其实，单问异质表上的 map 该有什么类型，就已经是个难题。更棘手的是，用一个类型不同的值更新异质表深处的一个元素。我们把这个操作实现出来了（表达式下面的注释给出它的结果）：

```ocaml
module HL = HList(struct type 'a t = 'a end)
let l3 = HL.(cons "abc" @@ cons true @@ cons 1 @@ nil)
(*
  val l3 : (string * (bool * (int * unit))) HLLens.hlist =
    HL.S ("abc", HL.S (true, HL.S (1, HL.Z)))
*)

let n0 = LHere
let n1 = LNext n0
let n2 = LNext n1
HLLens.proj n1 l3
(* - : bool = true *)

let l31 = HLLens.rplc n1 l3 false
(*
  val l31 : (string * (bool * (int * unit))) HLLens.hlist =
    HLLens.S ("abc", HLLens.S (false, HLLens.S (1, HLLens.Z)))
*)

let l32 =
  HLLens.update n1 l3 (function true -> 'a' | false -> 'b')
(*
  val l32 : (string * (char * (int * unit))) HLLens.hlist =
    HLLens.S ("abc", HLLens.S ('a', HLLens.S (1, HLLens.Z)))
*)

HLLens.proj n1 l32
(* - : char = 'a' *)
```

另一个例子是元素为普通表的异质表，譬如：

```ocaml
module HLL = HList(struct type 'a t = 'a list end)
let test_list =
  HLL.(cons [1;2;3] @@ cons ["A";"B"] @@
       cons [0.3;0.2;0.1] @@ nil)
```

然后，我们对 `test_list` 中的各个表求笛卡尔积，得到

```
- : (int * (string * (float * unit))) list =
[(1, ("A", (0.3, ())));
 (1, ("A", (0.2, ())));
 (1, ("A", (0.1, ())));...]
```

有趣得多的一个例子是用 de Bruijn #emph[层级]的简单类型 lambda 演算的 tagless-final 嵌入。

=== 版本

当前版本为 2018 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/ML/hlist_simple.ml")[`hlist_simple.ml`]（6K） \
完整的 OCaml 代码和几个例子

#link("https://okmij.org/ftp/tagless-final/cookbook.html#dblevels")[Embedding of lambda calculus with De Bruijn levels]（已收入本文集的《tagless-final 风格：应用与例子》）

最初的 #link("https://okmij.org/ftp/Haskell/dependent-types.html#HList")[Strongly typed heterogeneous collections]，用 Haskell 写成（已收入本文集的《近似的依赖类型程序设计》）

== OCaml 里一直就有 do-while 循环

OCaml 有 `for` 和 `while` 循环，C 和 Java 这一类语言还多了个 `do...while`；Pascal 一家有与它很近似的 `repeat...until` 循环。有些场合（下文就有例子），用 do-while 再自然不过，性能上还占了便宜。好一阵子我一直盼着能有 do-while——原原本本的 do-while，不要什么有损性能的模拟，也不要额外的布尔变量。直到有一天我忽然明白过来，原来 OCaml 里一直就有 do-while。想必许多人早就知道了——可也未必人人都知道。这篇帖子想提醒大家，顺便留下来备查：在 OCaml 里怎样表示 do-while，#emph[还要有预期的性能]。

先说说动机。我是在开发新版 strymonas——那个把性能推到极致的流库——的时候，才真有了对高性能 do-while 的需要。strymonas 除了生成 OCaml 代码，还生成 C 代码，而 C 原本就有 do-while。我想要一个接口，既支持 do-while，又能为这两门语言都生成最好的代码。本文的办法已经用在了 strymonas 里，果然得到了想要的性能——与手写的流处理代码不相上下，有时还略胜一筹。

do-while 最常见的用场是：执行一小段（命令式的、做 IO 的）代码，结果发现还得再执行一遍。典型的例子是从菜单里选一项。用 C 写是这个样子：

```c
int c;
do {
  puts("\nPlease enter");
  puts("1. choice A");
  puts("2. choice B");
  puts("q. exit");
  switch (c = getchar()) {
  case '1': puts("\n*** doing A"); break;
  case '2': puts("\n*** doing B"); break;
  }
} while (!(c=='q' || c == EOF));
```

得先把菜单显示出来——要是输入了无效的选项，就得再显示一遍；请用户再选一项时，也是如此。

在 strymonas 里，用到 do-while 的一个典型情形是把复杂的（嵌套的、过滤过的等等）流 zip 在一起。到了某一步，我们执行其中一条流的生成器，它该产生一项，交给后面的代码去处理。要是生成器由于某种缘故（比如，因为过滤）没有产生一项，又没有置上终止的触发标志，那么，在转到另一条流之前还得再执行它一遍。

大家知道，少了 do-while 循环并不限制表达力。毕竟，按结构化程序设计定理，任何控制流都可以改写成只用顺序组合、分支和 while 迭代的控制流——只要容许引入任意多的辅助状态（常常是布尔值）。还拿菜单选择的例子来说，上面的 C 代码可以用 OCaml 这样写：

```ocaml
let again = ref true in
while !again do
  print_endline "\nPlease enter";
  print_endline "1. choice A";
  print_endline "2. choice B";
  print_endline "q. exit";
  match input_char stdin with
  | exception End_of_file -> again := false
  | '1'   -> print_endline "\n*** doing A"
  | '2'   -> print_endline "\n*** doing B"
  | 'q'   -> again := false
  |  _    -> ()
done
```

（把 C 和 OCaml 代码并排放在一起，容易叫人弄糊涂，因为运算符 `!` 在 C 里是否定，在 OCaml 里却是解引用。）我们得额外引入一个布尔标志，还得检查它，连头一次迭代之前明明知道它的值时也得检查。编译出来的汇编代码大致是这样：

```
      movq  $1,again
loop: test  again, again
      jz    exit
      mov   $msg1, %edi
      call  print_endline
      ...
      jmp   loop
exit:
```

相比之下，原来用 do-while 写的 C 代码编译成了：

```
loop: mov   $msg1, %edi
      call  puts
      ...
      call  getc
      ...
      cmp   $-1, %eax
      jne   loop
```

这样更高效：循环开头用不着条件分支。多一个分支似乎无足轻重——可是在内层循环里实打实地重复上几亿次，就不是这么回事了。我在 strymonas 的基准测试中证实，少了 do-while 的确有碍性能。

然而，原来 OCaml 确实有 do-while。菜单选择完全可以写得让控制流和原先的 C 代码一模一样，同时还免了辅助的布尔变量。其实，我们可以一点可变状态也不引入：

```ocaml
while
  print_endline "\nPlease enter";
  print_endline "1. choice A";
  print_endline "2. choice B";
  print_endline "q. exit";
  match input_char stdin with
  | exception End_of_file -> false
  | '1'   -> print_endline "\n*** doing A"; true
  | '2'   -> print_endline "\n*** doing B"; true
  | 'q'   -> false
  |  _    -> true
do () done
```

这就是窍门。写成示意的形式，C 的 do-while

```c
do stm while(test)
```

在 OCaml 中可以分毫不差地表示成

```ocaml
while stm; test do () done
```

它编译出来的正是想要的汇编代码，一个多余的分支也没有。

=== 参考文献

#link("https://okmij.org/ftp/Streams.html#strymonasv2")[strymonas]：最高性能的流处理（已收入本文集的《流与增量处理》）

== 可持久化的双重定界 continuation

delimcc 是字节码 OCaml 的一等定界 continuation 库，新版现在支持把捕获的 continuation 序列化并存起来。存起来的 continuation 可以在原进程里调用，也可以在运行同一个可执行文件的另一个进程里调用。有了持久化，就可以给进程设检查点、迁移进程——特别是，可以在#emph[任何一个不加改动的] Web 服务器（例如 Apache）上做 CGI 编程。序列化的 continuation 定了两重界——既在“控制”上，也在“数据”上；后一重定界才使它们小巧紧凑，才使这件事成为可能。delimcc 纯粹是个库：它对 OCaml 系统#emph[不作任何]改动，对不捕获定界 continuation 的代码也没有影响。

也许有人觉得，要使捕获的 continuation 持久化，举手之劳罢了：毕竟，OCaml 已经支持编组包括闭包在内的值了。真动手编组捕获的定界 continuation，很快就会发现，照直编组会失败，报错说试图序列化抽象数据类型。兴许还能查出来，惹麻烦的抽象数据类型是 `_chan`。捕获的定界 continuation（一段栈，外加些管理数据）引用了 delimcc 和其他 OCaml 库在堆上建立的数据结构。这些数据结构中有些是闭包，含有模块的环境，可能还引用了像 `prerr` 这样的 OCaml 标准函数。这个函数是个闭包，封在里面的通道 `stderr` 没法序列化。这就点出了第一个问题：要是把从捕获的 continuation 可达的所有数据统统序列化，结果很可能把堆和全局环境的很大一部分都编组进去。这样做不光效率低，而且要命，因为我们很可能碰到通道和其他无法序列化的数据结构。

不过，还有个更严重的问题。要是把从捕获的定界 continuation 可达的数据统统序列化，也就把 delimcc 库自己用的两块全局状态序列化了。等把存起来的 continuation 反序列化时，就会为这些全局数据新建一份副本，恢复出来的 continuation 里面引用的是这份副本。这样一来，整个程序里就会有两份 delimcc 的全局数据，一份供主程序用，一份供反序列化出来的 continuation 用。在许多场合，这种隔离或许正合心意，可是在我们这里却恰恰错了：捕获的 continuation 与宿主的 continuation 看见的不是同一个系统，没法协同工作。想想有些操作系统提供的进程检查点功能，也许会有所启发（还可以看看 Emacs 和 TeX 常用的 `undump`）。给进程设检查点时，我们只想保存进程的 continuation（不是创建该进程的调度器的 continuation，更不是操作系统的其余 continuation）。我们也想保存与进程有关的数据，比如进程控制块，以及对所分配的内存和其他资源的描述。通常，各个进程的控制块是串在一起的；保存一个进程的控制块时，我们断然不想把从它可达的一切都保存起来。在检查点上保存进程状态时，通常不会保存文件系统的状态——甚至不会保存进程用到的所有文件的状态。一来，这不切实际。更要紧的是，有时这样做是错的。譬如，一个进程也许会往日志文件里写东西，比如往 syslog 里写。我们特意不想把 syslog 的内容和进程映像一块儿存下来。我们想让恢复出来的进程往系统日志后面追加，可不想让它顶替掉原来的日志！

当然，改动了输入文件以后，再恢复挂起的进程，也可能是错的。哪些该按值保存，哪些只该按引用保存，颇难回答。不过，有一点很清楚，两种机制都需要。delimcc 库的序列化代码的确提供了这两种机制。灵感来自这样一个事实：OCaml 自己的编组函数处理闭包时，按引用序列化 OCaml 代码。delimcc 库把这个做法推广到了数据。这个库支持把数据（目前必须是老一代堆中的闭包）登记在一个全局数组里。序列化 continuation 时，库遍历它，把所有对已登记的闭包的引用换成全局数组里的下标；接着我们调用 OCaml 自己的序列化例程，把结果编组。之后，再撤销这番用下标替换闭包的改动。这样临时改动值并非没有先例：为了检测共享，OCaml 自己的编组例程也会改动输入的值。全局数组的这种用法，和 MetaOCaml 实现跨阶段持久性的办法很相像。

=== 版本

当前版本为 1.7，2008 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[Delimited continuations in OCaml]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》） \
delimcc 库的说明 \
可持久化的双重定界 continuation 曾在 Continuation Fest 2008（4 月 13 日，日本东京）上演示过，2008 年 4 月 27 日（星期日）17:53:36 -0700（PDT）发到 caml-list 的一封邮件中也作了介绍。

#link("https://okmij.org/ftp/continuations/index.html#shift-cgi")[Persistent delimited continuations for CGI programming with nested transactions]（已收入本文集的《Continuation 与定界控制》） \
可持久化的定界 continuation 的突出应用，是一个让人写 CGI 脚本就像用 `read` 和 `printf` 写交互式控制台应用程序一样的库。上面这个库实现了一个最小的 CGI 程序设计框架，带表单验证，还支持嵌套事务。捕获的 continuation 相当小巧：一个实质上是空的 continuation 捕获并序列化后占 491 字节。未经优化的博客应用程序中，序列化的 continuation 的典型大小是 10K（视帖子大小而定）；用 bzip 可以压缩到原来的三分之一。

== OCaml 中（定界的）动态作用域变量

动态绑定增加了表达力。正如 Luc Moreau 所强调的，只要用得有节制，它就相当有用：可以给代码深处的一个函数加参数，而不必改动所有调用者的接口；可以传递当前工作目录、打印深度之类的环境信息。在移动代码或基于 continuation 的 Web 服务器中，动态绑定是避不开的。在 OCaml 里，某种受限形式的动态绑定早已有了：异常处理器（如今还有效应 handler）具有动态作用域。我在这篇帖子里宣布，一般的动态绑定现在也有了。这是与单中杰和 Amr Sabry 合作的工作。

动态绑定用 `Stdlib.Effect` 实现成一个普通的库。不需要改动 OCaml 系统，也不需要变换代码；不用动态变量的代码不付出任何额外开销。我们的动态变量是可变的；不过，变更只在它发生的那条 `dlet` 语句的作用域以内才看得见。除了动态变量最新的绑定，我们还可以访问先前被遮蔽的任意一个绑定。还可以捕获当前的动态环境，再把它恢复起来。

正因为动态绑定是用效应实现的，两个特性才配合得如此和谐。我们可以在基于效应的协作式线程中使用动态变量，支持动态环境的#emph[部分继承]，既可以有共享的（可变）动态变量，也可以有线程私有的。

=== 版本

当前版本为 2.1，2025 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/ML/dynvar.txt")[`dynvar.txt`]（5K） \
（早先的）发布公告，附有几个例子 \
最初于 2006 年 4 月 10 日（星期一）18:25:29 -0700 发表在 caml-list 上。那时的实现用的是 delimcc 库。现在靠的是内建的效应。

#link("https://okmij.org/ftp/ML/dynvar.mli")[`dynvar.mli`]（2K） \
#link("https://okmij.org/ftp/ML/dynvar.ml")[`dynvar.ml`]（3K） \
库的接口和实现

#link("https://okmij.org/ftp/ML/vdynvar.ml")[`vdynvar.ml`]（6K） \
测试代码 \
文件末尾的例子演示了父线程和两个协作运行的线程之间怎样部分地继承动态环境。

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#DDBinding")[Delimited Dynamic Binding]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》） \
为这个实现给出理论依据的 ICFP 2006 论文

Luc Moreau: A Syntactic Theory of Dynamic Binding \
Higher-Order and Symbolic Computation, 11, 233-279 (1998)

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#tree-outline")[Printing the outline of a pruned tree]，用到了可以访问被遮蔽的动态绑定这一扩展（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）

#link("https://okmij.org/ftp/ML/dynvar_ext.mli")[`dynvar_ext.mli`]（\<1K） \
#link("https://okmij.org/ftp/ML/dynvar_ext.ml")[`dynvar_ext.ml`]（2K） \
#link("https://okmij.org/ftp/ML/vdynvar_ext.ml")[`vdynvar_ext.ml`]（4K） \
捕获并恢复动态环境。测试代码演示了一个应用实例：借助动态绑定实现词法绑定。

== 可恢复异常

可恢复异常是普通异常的严格推广：抛出异常的形式可以返回一个值，计算因而能继续下去。是中止出了异常的计算，还是给它某个值让它恢复，由异常处理器决定。可恢复异常是 Common Lisp 推广开来的，在那里用得很广。下面引用的 Rainer Joswig 的帖子列举了几个可恢复异常的实际用例。

我们给出可恢复异常在 OCaml 中的一种保守而初等的实现。它是一个自成一体、百分之百用纯 OCaml 写成的库；不改动 OCaml 系统；支持现有的异常定义风格；与普通异常相容；无论编译成字节码还是本机码都能用；只用 ML 最基本的设施，因而很容易翻译到 SML。

我们不给抛出和处理可恢复异常的形式另加任何限制。和普通异常一样，可恢复异常可以封装任意类型的值；同一个异常处理器可以处理许多种类型的异常——也可以用许多种类型的值答复，让计算恢复。受保护的代码中可以有许多处抛出异常；不同的抛出形式恢复时可以得到不同类型的值。再者，可恢复异常的声明与普通异常的声明一模一样，用的就是 `exception` 关键字。要是可恢复异常的处理器从来都不恢复计算，可恢复异常无论行为还是用起来的感觉，都和普通异常丝毫不差。

=== 版本

当前版本为 1.2，2006 年 6 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/ML/resumable.txt")[`resumable.txt`]（7K） \
可恢复异常的动机、设计和一个例子 \
这篇公告最初于 2006 年 6 月 14 日（星期三）15:54:03 -0700 发表在 caml-list 上。文件里还收了后续的讨论，谈到语法糖和在多线程系统中实现可恢复异常的办法。

#link("https://okmij.org/ftp/ML/resumable.ml")[`resumable.ml`]（6K） \
完整的实现、接口文档、解说和一个说明性的例子

Rainer Joswig 的帖子，举了几个例子说明可恢复异常有什么用。2006 年 6 月 15 日发表于 “Lambda the Ultimate”。

== 非确定性选择 amb

`amb` 操作符最早由 John McCarthy 引入，Dorai Sitaram 在 Scheme 的背景下讲得很好。它接收零个或多个表达式（thunk），非确定性地返回其中一个的值。这就是说，`amb` 的表达式中至少得有一个能给出值，也就是不失败。要是 `amb` 没有表达式可求值，或者所有表达式都失败了，`amb` 自己也就失败了。也许有人觉得，`amb` 实现起来很容易，只消拿来一个 thunk 的表，在 `try` 块里按某种次序对这些 thunk 求值。碰到一个求完了值也没抛异常的 thunk，就返回它的值。然而，这个简单的实现是错的。光是 `amb` 选中的表达式本身求值成功，还不够。只要有可能，就得选这么一个表达式，使得用它的值能让#emph[整个]程序不出错地执行完毕。`amb` 操作符得“预见”在其余的计算里，选中的表达式的值会派什么用场。因而，`amb` 被称为#emph[天使式]非确定性选择操作符。

Andrej Bauer 在讨论中举了下面这个例子：

```ocaml
if (amb [(fun _ -> false); (fun _ -> true)]) then
   7
else failwith "failure"
```

他解释说，这个程序应当返回 7：“条件式里的 `amb` 应该‘知道’（有个天使告诉它），正确的选择是表里的第二个元素，因为选它就得到 7，选第一个却要失败。”

所以，我们得有本领查看（或推测执行）其余的计算。Dorai Sitaram 讲得很清楚，在 Scheme 里可以用 `call/cc` 实现 `amb`。OCaml 有更合适的定界控制操作符，用它们两行代码就能实现 `amb`。我们还需要一个“顶层函数”，告诉我们整个计算成功与否。不妨把它想成守在天国门口的圣彼得。眼下，凡是不抛异常的计算，我们就算它成功。一般说来，连某个分支里的不终止也有巧妙的办法对付（想想“协作式”线程，隔一阵就得让出一次控制权）。Andrej Bauer 的测试现在完整地写出来是这样：

```ocaml
let test1 () =
  let v =
    if (amb [(fun _ -> false); (fun _ -> true)]) then
      7
    else failwith "Sinner!"
  in Printf.printf "the result: %d\n" v;;
let test1r = toplevel test1;; (* "the result: 7" *)
```

对 `amb` 的表达式或其余的计算作推测求值，也许会产生变更或 IO 之类的效应。我们可以用实现事务的某种标准技术来对付它们：禁止效应，记下更新，记下起初的状态好回滚，或者用 zipper 做函数式的“变更”。

再来个难些的测试，这回要求 `amb` 有预知三步以后的神通：

```ocaml
let numbers = List.map (fun n -> (fun () -> n)) [1;2;3;4;5];;
let pyth () =
  let (v1,v2,v3) =
    let i = amb numbers in
    let j = amb numbers in
    let k = amb numbers in
    if i*i + j*j = k*k then (i,j,k) else failwith "too bad"
  in Printf.printf "the result: (%d,%d,%d)\n" v1 v2 v3;;

let pythr = toplevel pyth;; (* the result: (3,4,5) *)
```

用单子的话说，`amb` 相当于 `MonadPlus` 里的 `msum`。尽管我们只对整个 `MonadPlus` 计算的第一个结果感兴趣，沿途却得跟踪许多可能世界。也就是说，我们需要的是 `List` 单子这样的东西，`Maybe` 单子可不行（后者甚至不该算作 `MonadPlus`）。

=== 版本

当前版本为 1.1，2007 年 2 月 10 日。

=== 参考文献

Jonathan Bryant 在 caml-list 上发起的讨论 #emph[Amb]，2007 年 2 月 9 日至 10 日。

Dorai Sitaram: Teach Yourself Scheme in Fixnum Days. 1998-2004. Chapter 14. Nondeterminism. \
#link("http://www.ccs.neu.edu/home/dorai/t-y-scheme/t-y-scheme-Z-H-16.html#node_chap_14")

#link("https://okmij.org/ftp/ML/amb.ml")[`amb.ml`]（3K） \
带注释的 OCaml 实现 \
于 2007 年 2 月 10 日（星期六）03:15:56 -0800（PST）发在上面的讨论串里。

#link("https://okmij.org/ftp/continuations/zipper.html")[Zipper File system and transactional storage]（已收入本文集的《通用 zipper：遍历的上下文》）

== 全局量化的局部异常

SML 有局部异常声明。还不止此，它允许我们定义这样一个多态函数：函数体中声明了一个局部异常，这个异常的类型与整个函数的类型相关联。例如：

```sml
fun 'a embed () = let exception E of 'a
                      fun project (e: t): 'a option =  ...
```

乍看之下，SML 的这个特性在 OCaml（3.12 以前的版本）里似乎办不到。虽说 OCaml 里可以借助局部结构（`struct`）声明局部异常，可是在 OCaml 3.12 以前，我们没法用在结构外面量化的类型变量：一个结构把它的所有类型变量的作用域都限制在自己里面。我们表明，全局量化的局部异常在任何一个版本的 OCaml 中都是#emph[可以用宏表达的]，并演示两种翻译。第一种靠的是多提示符定界 continuation；看看它的实现，就得到了第二种翻译。后一种翻译只用一个不带参数的异常和一个引用单元，就表示了一个多态异常。

下面参考文献所列的 caml-list 讨论为局部多态异常给出了一个很好的动机：写一个高效的库函数 `fold_file`，其接口如下：

```ocaml
module type FoldFile = sig
 val fold_file : in_channel ->         (* 文件     *)
                 (in_channel -> 'a) -> (* 读取函数 *)
                 ('a -> 'b -> 'b)   -> (* 组合函数 *)
                 'b ->                 (* 初值     *)
                 'b
end
```

这个通用的、在文件上作 fold 的操作，譬如可以用来统计文件的行数：

```ocaml
module TestFold(F:FoldFile) = struct
 let line_count filename = (* string->int *)
   let f = open_in filename in
   let counter _ count = count + 1 in
   F.fold_file f input_line counter 0
 let test = line_count "/etc/motd"
end
```

ocaml-list 上有人勾勒出了下面这个试探性的实现：

```ocaml
module Attempt0 = struct
  exception Done of 'a
  let fold_file file read_func elem_func seed =
   let rec loop prev_val =
     let input = try read_func file
                 with End_of_file -> raise (Done prev_val) in
     let combined_val = elem_func input prev_val in
     loop combined_val
   in
   try loop seed with Done x -> x
end
```

`loop` 是货真价实的尾递归（注意：`try` 块的体#emph[不在]尾位置上），而且用不着任何管理性的数据结构。可惜类型检查器不接受那个异常声明，按那样写，`Done` 该携带一个具有一切类型的值。OCaml 中没有这种值，即便有也派不上用场。横竖我们也不是这个意思：我们是希望 `Done` 携带的值，和多态函数 `fold_file` 的结果类型相同。我们该在 `fold_file` #emph[里面]声明这个异常。出人意料的是，这还真办得到：`Delimcc.prompt` 恰恰就是这样一种“局部异常”。只消对上面的代码局部稍作调整，就能编译了。这是我们的第一种翻译。

```ocaml
open Delimcc
let abort p v = take_subcont p (fun sk () -> v);;

module AttemptA : FoldFile = struct
  let fold_file file read_func elem_func seed =
   let result = new_prompt () in (* 这就是局部异常声明 *)
   let rec loop prev_val =
     let input = try read_func file
                 with End_of_file -> abort result prev_val in
     let combined_val = elem_func input prev_val in
     loop combined_val
   in
   push_prompt result (fun () -> loop seed)
end

let module TestA = TestFold(AttemptA) in TestA.test;;
(* - : int = 24 *)
```

异常与定界 continuation 之间的类比相当深刻：在 SML 中，人们常用局部异常来实现多提示符定界 continuation。现在我们看到，反过来也行。再者，OCaml 中的定界 continuation 是借助异常实现的。`abort` 实质上就是 `raise`。要是把定界 continuation 库中最要紧的一点“内联”进来，就得到了我们的第二种翻译。结果不需要任何库，字节码编译器和本机码编译器都能用。#footnote[译注　原文下面代码的 `failwith "impossible!}` 末尾有笔误，按上下文改为 `failwith "impossible!")`。]

```ocaml
module AttemptR : FoldFile = struct
  exception Done
  let fold_file file read_func elem_func seed =
   let result = ref None in (* 这就是局部异常声明 *)
   let rec loop prev_val =
     let input = try read_func file
                 with End_of_file ->
                   result := Some prev_val; raise Done in
     let combined_val = elem_func input prev_val in
     loop combined_val
   in
   try loop seed with Done -> (match !result with Some x -> x
                                 | _ -> failwith "impossible!")
end;;
let module TestR = TestFold(AttemptR) in TestR.test;;
(* - : int = 24 *)
```

代码仍然是货真价实的尾递归，也作了去森林化。和 `fold_file` 的其他命令式实现相比，我们的实现几乎是纯的：整个 fold 过程中，只写一次引用单元 `result`，紧跟着只读一次——就在最后的最后。迭代的主体全是函数式的。给多提示符定界 continuation 定型的诀窍就在于一个可变单元。甚至可以说，一个类型系统只要支持引用单元，就该支持多提示符定界 continuation——反过来也一样。

=== 版本

当前版本为 1.2，2007 年 10 月 4 日。

=== 参考文献

Yin-so Chen, Olivier Roussel, kirillkh, et al. #emph[best and fastest way to read lines from a file?] \
Caml-list 上的讨论，2007 年 10 月 1 日至 2 日。

Caml-list 上的讨论 #emph[Locally-polymorphic exceptions]，2007 年 10 月 3 日至 4 日。 \
特别值得一提的是 Christophe Raffalli 贴出来的 PML 实现。

The MLton team. #emph[UniversalType] \
前面那个 SML 局部异常例子的出处 \
#link("http://mlton.org/UniversalType")
