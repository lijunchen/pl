= 第 4 章　算术表达式的 ML 实现 <tapl-4>

上一章的形式定义有了具体实现作参照，往往更容易理解和运用。本章介绍布尔与算术表达式语言的一种实现，重点说明其中几个关键部分。（如果不打算动手使用后文的类型检查器实现，可以跳过本章以及后面所有标题中带有“ML 实现”的章节。）#footnote[本章代码见网页代码库中的 `arith` 实现，下载和构建说明也在其中。#link("http://www.cis.upenn.edu/~bcpierce/tapl")。]

本章和后续各个实现章节都使用 Objective Caml，简称 OCaml（Leroy，2000；Cousineau 与 Mauny，1998）。它是 ML 家族（Gordon、Milner 与 Wadsworth，1979）中颇为流行的一种语言。我们只用到 OCaml 的一个小子集，应当很容易将示例翻译到大多数其他语言。最重要的要求是自动存储管理（垃圾回收），以及能方便地通过对结构化数据类型作模式匹配来定义递归函数。其他函数式语言，如 Standard ML（Milner、Tofte、Harper 与 MacQueen，1997）、Haskell（Hudak 等，1992；Thompson，1999）和带有某种模式匹配扩展的 Scheme（Kelsey、Clinger 与 Rees，1998；Dybvig，1996），都是不错的选择。Java（Arnold 与 Gosling，1996）和纯 Scheme 这类有垃圾回收却无模式匹配的语言，用来写我们将要写的这些程序，就稍嫌笨重。两者皆无的语言，如 C（Kernighan 与 Ritchie，1988），就更不适合了。#footnote[当然，每个人对语言各有所好，优秀的程序员能利用手边的任何工具完成工作，你可以自由使用喜欢的语言。不过，尤其应当留意，为类型检查器所需的符号处理手工管理存储空间，既繁琐又容易出错。]

== 4.1　语法 <tapl-4-1>

先定义一个 OCaml 类型，用它的值表示项。OCaml 的数据类型定义机制使这项工作非常简单，下面的声明就是第 3.1 节（原书第 24 页）文法的直接转写。

```ocaml
type term =
    TmTrue of info
  | TmFalse of info
  | TmIf of info * term * term * term
  | TmZero of info
  | TmSucc of info * term
  | TmPred of info * term
  | TmIsZero of info * term
```

`TmTrue` 到 `TmIsZero` 等构造子为类型 `term` 的抽象语法树中的各种节点命名。每种情形中 `of` 后的类型规定该种节点带有多少棵子树。

每个抽象语法树节点都标有一个类型为 `info` 的值，记录这个节点来自哪个源文件中的哪个字符位置。语法分析器扫描输入文件时产生这项信息，报告错误的函数则利用它指出出错的位置。若只为理解求值、类型检查等基本算法，完全可以略去这项信息。这里保留它，只是为了让打算亲自动手试验的读者看到的代码与书中讨论的形式完全相同。

定义求值关系时，需要检查某个项是否为数值。

```ocaml
let rec isnumericval t = match t with
    TmZero(_) -> true
  | TmSucc(_,t1) -> isnumericval t1
  | _ -> false
```

这就是 OCaml 通过模式匹配进行递归定义的典型例子。函数 `isnumericval` 作用于 `TmZero` 时返回 `true`，作用于具有子树 `t1` 的 `TmSucc` 时递归检查 `t1` 是否为数值，作用于任何其他项时返回 `false`。有些模式中的下划线表示“不关心”，会匹配该位置的任何东西。前两条用它忽略 `info` 标注，最后一条用它匹配任意项。关键字 `rec` 告诉编译器这是递归函数定义，即函数体中出现的 `isnumericval` 引用正在定义的这个函数，而不引用此前同名的绑定。

原书在排版时对上述定义中的 ML 代码作了少量美化，以便阅读，也与 λ 演算示例保持一致。例如原书用真正的箭头符号（→）代替由两个字符构成的 `->`。书籍网站列有全部美化规则。此处的 OCaml 代码采用可输入的字符形式。

检查项是否为值的函数与此类似。

```ocaml
let rec isval t = match t with
    TmTrue(_) -> true
  | TmFalse(_) -> true
  | t when isnumericval t -> true
  | _ -> false
```

第三条是“带条件的模式”。它匹配任意项 `t`，但前提是布尔表达式 `isnumericval t` 的值为 `true`。

== 4.2　求值 <tapl-4-2>

求值关系的实现紧随图 3-1 和图 3-2 的单步求值规则。如前所见，这些规则定义一个偏函数，作用于尚未成为值、且可继续求值的项时给出其下一步。对值应用此函数则没有结果。要把规则译成 OCaml，必须决定怎样处理这种情形。最直接的做法是，当所给的项没有任何规则适用时，让单步求值函数 `eval1` 引发异常。（另一种可能是让单步求值器返回一个 `term option`，指出是否成功，若成功则带回结果项。这同样可行，只是代码略繁琐。）首先定义无规则适用时引发的异常。

```ocaml
exception NoRuleApplies
```

现在可以写出单步求值器本身。

```ocaml
let rec eval1 t = match t with
    TmIf(_,TmTrue(_),t2,t3) ->
      t2
  | TmIf(_,TmFalse(_),t2,t3) ->
      t3
  | TmIf(fi,t1,t2,t3) ->
      let t1' = eval1 t1 in
      TmIf(fi, t1', t2, t3)
  | TmSucc(fi,t1) ->
      let t1' = eval1 t1 in
      TmSucc(fi, t1')
  | TmPred(_,TmZero(_)) ->
      TmZero(dummyinfo)
  | TmPred(_,TmSucc(_,nv1)) when (isnumericval nv1) ->
      nv1
  | TmPred(fi,t1) ->
      let t1' = eval1 t1 in
      TmPred(fi, t1')
  | TmIsZero(_,TmZero(_)) ->
      TmTrue(dummyinfo)
  | TmIsZero(_,TmSucc(_,nv1)) when (isnumericval nv1) ->
      TmFalse(dummyinfo)
  | TmIsZero(fi,t1) ->
      let t1' = eval1 t1 in
      TmIsZero(fi, t1')
  | _ ->
      raise NoRuleApplies
```

注意，有几处求值步骤需要构造全新的项。这些新项在用户原始源文件中没有对应位置，所以 `info` 标注派不上用场。这些项以常量 `dummyinfo` 作标注。模式中匹配 `info` 标注的变量则统一命名为 `fi`（file information，文件信息）。

`eval1` 的定义中还有一点值得注意。图 3-1 和图 3-2 表述求值关系时，元变量名 $v$、$italic("nv")$ 等本身就带有限制。在 OCaml 模式中，用显式的 `when` 子句表达同样的限制。例如对 `TmPred(_,TmSucc(_,nv1))` 求值的分支，按 OCaml 的模式语义，`nv1` 可以匹配任意项，这不符合要求。加上 `when (isnumericval nv1)` 后，只有 `nv1` 匹配的项确实为数值时才能应用规则。（如果愿意，也可以把原来的推理规则写成 ML 模式的风格，将元变量名所带的隐含约束化为规则的显式附加条件，如下式所示，代价是简洁性和可读性稍有降低。）
$ frac(t_1 "是数值","pred" ("succ" t_1) --> t_1) quad ("E-PredSucc") $

最后，函数 `eval` 接受一个项，反复调用 `eval1`，从而找到它的正规形。每当 `eval1` 返回新的项 $t'$，就递归调用 `eval`，从 $t'$ 继续求值。等到 `eval1` 最终遇到没有规则适用的情形，它会引发异常 `NoRuleApplies`，于是 `eval` 跳出循环，返回序列中的最后一个项。#footnote[如此编写 `eval` 是为了简单，不过在递归循环中放置 `try` 处理程序，在 ML 中其实不是很好的风格。*4.2.1　习题〔★★〕*　为什么？怎样写 `eval` 更好？□]

```ocaml
let rec eval t =
  try let t' = eval1 t
      in eval t'
  with NoRuleApplies -> t
```

显然，这个简单求值器追求的是便于与求值的数学定义对照，在寻找正规形的速度上还有提升余地。若改从习题 4.2.2 中所说的“大步”求值规则出发，就能得到效率稍高的算法。

*4.2.2　习题〔推荐，★★★，↛〕*　修改 `arith` 实现中 `eval` 函数的定义，使之采用习题 3.5.17 引入的大步形式。□

== 4.3　解释器的其余部分 <tapl-4-3>

当然，解释器或编译器即使非常简单，也有许多部分未在这里逐一讨论。实际上，待求值的项最初只是文件中的字符序列。先得从文件系统读出这些字符，经词法分析器处理成词法单元流，再经语法分析器处理成抽象语法树，才轮到前面所见的函数对它们求值。求值结束后，还需打印结果。

#align(center)[$"文件 I/O" arrow.r.long^"字符" "词法分析" arrow.r.long^"词法单元" "语法分析" arrow.r.long^"项" "求值" arrow.r.long^"值" "打印"$]

鼓励有兴趣的读者查看网上完整解释器的 OCaml 代码。
