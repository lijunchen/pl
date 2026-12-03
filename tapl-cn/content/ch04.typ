= 第 4 章　算术表达式的 ML 实现 <tapl-4>

若能借具体实现将形式定义背后的直觉落到实处，运用上一章那样的形式定义往往会容易得多。本章介绍布尔与算术表达式语言实现中的关键部分。（如果不打算动手使用后文的类型检查器实现，可以跳过本章以及后面所有标题中带有“ML 实现”的章节。）#footnote[本章代码见在线代码库 #link("http://www.cis.upenn.edu/~bcpierce/tapl") 中的 `arith` 实现，其中也附有各实现的下载与构建说明。]

本章及全书后续各实现章节中的代码均用 Objective Caml 编写，简称 OCaml（Leroy，2000；Cousineau 和 Mauny，1998），它是 ML 家族（Gordon、Milner 和 Wadsworth，1979）中颇受欢迎的一门语言。我们只用到完整 OCaml 语言的一个小子集，应当很容易将这些示例改写到大多数其他语言。最重要的要求是自动存储管理（垃圾回收），以及支持对结构化数据类型作模式匹配以方便定义递归函数。其他函数式语言，如 Standard ML（Milner、Tofte、Harper 和 MacQueen，1997）、Haskell（Hudak 等，1992；Thompson，1999）以及带有某种模式匹配扩展的 Scheme（Kelsey、Clinger 和 Rees，1998；Dybvig，1996），都是不错的选择。Java（Arnold 和 Gosling，1996）和纯 Scheme 这类有垃圾回收却无模式匹配的语言，用来编写本书涉及的这类程序便稍嫌笨重；两者皆无的语言，如 C（Kernighan 和 Ritchie，1988），就更不适合了。#footnote[当然，各人对编程语言有所偏好，优秀的程序员总能用手头的任何工具完成工作，你可以自由选用自己喜欢的语言。不过须加留意：尤其在为类型检查器所需的这类符号处理手工管理存储时，既繁琐又容易出错。]

== 4.1　语法 <tapl-4-1>

首要任务是定义一种用于表示项的 OCaml 值类型。借助 OCaml 的数据类型定义机制，这项工作非常简单：下面的声明便是 §3.1 文法的直接转写。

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

构造子 `TmTrue` 至 `TmIsZero` 分别为 `term` 类型抽象语法树中的各类节点命名；每条分支中 `of` 后的类型规定该类节点所附带的子树个数。

每个抽象语法树节点都标有一个类型为 `info` 的值，记录该节点源自哪个源文件中的哪个字符位置。这项信息由语法分析器在扫描输入文件时生成，打印函数则利用它向用户指出出错的位置。若只为理解求值、类型检查等基本算法，完全可以略去这项信息；这里保留它，只是为了让打算亲自动手试验实现的读者，看到的代码与书中讨论的形式完全一致。

定义求值关系时，需要检查某个项是否为数值：

```ocaml
let rec isnumericval t = match t with
    TmZero(_) -> true
  | TmSucc(_,t1) -> isnumericval t1
  | _ -> false
```

这就是 OCaml 通过模式匹配进行递归定义的典型例子。函数 `isnumericval` 作用于 `TmZero` 时返回 `true`，作用于带有子树 `t1` 的 `TmSucc` 时递归调用自身以检查 `t1` 是否为数值，作用于其他任何项时返回 `false`。有些模式中的下划线表示“不关心”，会匹配项在该位置的任何内容：前两条分支用它忽略 `info` 标注，最后一条分支用它匹配任意项。关键字 `rec` 告诉编译器这是递归函数定义，即函数体中对 `isnumericval` 的引用指向当前正在定义的函数，而非此前同名的绑定。

注意，原书在排版时对上述定义中的 ML 代码作了少量“美化”，既便于阅读，也与 λ 演算示例保持一致。例如，原书用真正的箭头符号（→）代替两个字符构成的 `->`。本书网站列有全部美化规则。（本译本中的 OCaml 代码采用可直接输入的字符形式。）

检查项是否为值的函数与此类似：

```ocaml
let rec isval t = match t with
    TmTrue(_) -> true
  | TmFalse(_) -> true
  | t when isnumericval t -> true
  | _ -> false
```

第三条分支是“带条件的模式”：它匹配任意项 `t`，但前提是布尔表达式 `isnumericval t` 求值为 `true`。

== 4.2　求值 <tapl-4-2>

求值关系的实现紧随图 3-1 和图 3-2 的单步求值规则。如前所见，这些规则定义了一个偏函数，作用于尚未成为值且可继续求值的项时给出其下一步；对值应用此函数则没有结果。要把这些求值规则译成 OCaml，必须决定如何处理这种情形。一种直接的做法是，当所给的项没有任何求值规则适用时，让单步求值函数 `eval1` 引发异常。（另一种可能是让单步求值器返回一个 `term option`，指明是否成功，若成功则给出结果项；这同样可行，只是代码略显繁琐。）我们先定义无求值规则适用时引发的异常：

```ocaml
exception NoRuleApplies
```

现在可以写出单步求值器本身：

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

注意，有几处需要从头构造新项，而非重组既有的项。由于这些新项在用户原始源文件中并不存在，其 `info` 标注派不上用场，因此这类项均以常量 `dummyinfo` 作标注。模式中匹配 `info` 标注的变量则统一命名为 `fi`（即“file information”，文件信息）。

`eval1` 的定义中还有一点值得注意：图 3-1 和图 3-2 表述求值关系时，元变量名 $v$、$italic("nv")$ 等本身隐含着限制，而在 OCaml 模式中，我们用显式的 `when` 子句来刻画同样的效果。例如在求值 `TmPred(_,TmSucc(_,nv1))` 的分支中，按 OCaml 的模式语义，`nv1` 可以匹配任意项，这并不合意；加上 `when (isnumericval nv1)` 后，便限定该规则仅在 `nv1` 匹配的项确实为数值时才触发。（如果愿意，也可以将原来的推理规则改写成 ML 模式的风格，把元变量名带来的隐含约束化为规则的显式附加条件，如下式所示，代价是简洁性和可读性稍有降低。）
$ frac(t_1 "是数值","pred" ("succ" t_1) --> t_1) quad ("E-PredSucc") $

最后，函数 `eval` 接受一个项，通过反复调用 `eval1` 来找出其正规形。每当 `eval1` 返回新项 $t'$，就递归调用 `eval` 从 $t'$ 继续求值；等到 `eval1` 最终遇到没有规则适用的情形，它会引发异常 `NoRuleApplies`，从而使 `eval` 跳出循环并返回序列中的最后一个项。#footnote[如此编写 `eval` 是为了简单，不过在递归循环中放置 `try` 处理程序，在 ML 中其实不是很好的风格。*4.2.1　习题〔★★〕*　为什么？怎样写 `eval` 更好？□]

```ocaml
let rec eval t =
  try let t' = eval1 t
      in eval t'
  with NoRuleApplies -> t
```

显然，这个简单求值器着眼于便于与求值的数学定义对照，而非以最快速度找出正规形。若改从习题 3.5.17 引入的“大步”求值规则出发，就能得到效率稍高的算法。#footnote[译注：原书此处误作习题 4.2.2，大步求值规则实见习题 3.5.17。]

*4.2.2　习题〔推荐，★★★，↛〕*　修改 `arith` 实现中 `eval` 函数的定义，使之采用习题 3.5.17 引入的大步形式。□

== 4.3　解释器的其余部分 <tapl-4-3>

当然，即便是一个极其简单的解释器或编译器，除此处明文讨论的部分外，还有诸多组成部分。现实中，待求值的项最初是文件中的字符序列：须先从文件系统读出，经词法分析器处理成词法单元流，再经语法分析器转化为抽象语法树，方能交由前面所见的函数求值。此外，求值结束后还须将结果打印输出。

$ #box(stroke: 0.5pt, inset: (x: 4pt, y: 2.5pt), baseline: 22%)[文件 I/O] space attach(stretch(arrow.r, size: #2.8em), t: "字符") space #box(stroke: 0.5pt, inset: (x: 4pt, y: 2.5pt), baseline: 22%)[词法分析] space attach(stretch(arrow.r, size: #3.5em), t: "词法单元") space #box(stroke: 0.5pt, inset: (x: 4pt, y: 2.5pt), baseline: 22%)[语法分析] space attach(stretch(arrow.r, size: #2.4em), t: "项") space #box(stroke: 0.5pt, inset: (x: 4pt, y: 2.5pt), baseline: 22%)[求值] space attach(stretch(arrow.r, size: #2.4em), t: "值") space #box(stroke: 0.5pt, inset: (x: 4pt, y: 2.5pt), baseline: 22%)[打印] $

有兴趣的读者不妨查看网上完整解释器的 OCaml 代码。
