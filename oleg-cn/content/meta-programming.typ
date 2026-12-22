#import "../common.typ": *

= 分阶段、程序生成与元程序设计 <oleg-meta-programming>

#note[原文：#link("https://okmij.org/ftp/meta-programming/")[Staging, Program Generation, Meta-Programming]（页面标题 Generative Programming），作者最后更新于 2026 年 1 月 1 日。]

- #link("https://okmij.org/ftp/meta-programming/HPC.html")[#strong[高性能计算中的程序生成]]（已收入本文集）
- #link("https://okmij.org/ftp/meta-programming/calculi.html")[#strong[可靠的代码生成：定义、模型、挑战]]（已收入本文集的《可靠的代码生成：定义、模型、挑战》）
- #link("https://okmij.org/ftp/meta-programming/implementations.html")[#strong[分阶段的实现]]（已收入本文集的《分阶段程序设计的语言与系统：设计与实现》）：带静态保证的代码生成语言与系统
- #link("https://okmij.org/ftp/meta-programming/tutorial/")[兼顾抽象与高性能：MetaOCaml 的做法]（已收入本文集）
- 可靠而高效的语言集成查询——维持 ORDER
- 终于有了可安全扩展而又高效的语言集成查询
- #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html")[生成 C 代码]（已收入本文集的《从较高级的语言生成低级代码》）与#link("https://okmij.org/ftp/meta-programming/mutable-var.html")[可变变量的问题]
- #link("https://okmij.org/ftp/Computation/types.html#sessions")[不玩花招的会话类型]（已收入本文集的《类型杂谈》）
- #link("https://okmij.org/ftp/meta-programming/calculi.html#tricks")[连同标注一起生成代码]（已收入本文集的《可靠的代码生成：定义、模型、挑战》）
- #link("https://okmij.org/ftp/meta-programming/genletrec/index.html")[生成相互递归的定义]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》）
- 插入 let，不费劲，不害怕，也不心虚
- 给记忆化函数分阶段时避免代码重复的一种单子式方法
- 为什么写成 CPS 的程序特化得更好
- #link("https://okmij.org/ftp/Computation/lambda-calc.html#predecessors")[更多的前驱：一次表示法的练习]（已收入本文集的《Lambda 演算与 lambda 演算器》）
- 分阶段的下一阶段
- #link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[系统的宏程序设计]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/meta-programming/Quines.html")[引用自身的不动点]（已收入本文集的《自我引用的不动点：Scheme 与 MetaOCaml 中的 quine》）：用 Scheme 和 MetaOCaml 写自复制程序
- #link("https://okmij.org/ftp/meta-future/")[有类型的分阶段 future]（已收入本文集的《把半隐式的成批远程代码执行看作分阶段》）：把半隐式的、成批的远程代码执行看作分阶段
- #link("https://okmij.org/ftp/tagless-final/course/PE-dB.html")[tagless-final 风格中显然保持类型的有效部分求值]（已收入本文集）
- 编者的话：《Higher-Order and Symbolic Computation》的 PEPM 2012 专刊
- 类型（类）导向的符号微分
- 已编译数值函数的符号微分与优化
- #link("https://okmij.org/ftp/tagless-final/tagless-typed.html")[有类型的无标签（分阶段）解释]（已收入本文集的《tagless-final 风格》）。类型检查、分阶段与依赖类型

== 可靠而高效的语言集成查询——维持 ORDER

SQL 原是供业务人员做临时查询用的一门近似英语的语言，后来逐渐成了如今通用的关系数据库访问手段。原设计里缺少抽象和组合性，这个缺憾让人感受得越来越深切。新近加入的子查询和公用表表达式虽能有所弥补，效率通常却不高。SQL 的不足促成了（T-）LINQ 一类语言集成查询系统的出现。它们提供一门用起来像写程序的应用式查询语言，把它编译成高效的 SQL。

然而，乍看之下十分简单的排序和取前若干项的操作 ORDER BY 和 LIMIT，在子查询中得到的支持，或是效率不高，或是前后不一，甚至根本没有。SQL 标准只在把这两个操作用到整个查询上时才规定了它们的行为。语言集成查询系统也不支持这两个操作：直接把它们推广到子表达式，会破坏优化和编译所依据的 UNION ALL 的分配律。

我们第一次给出了 ORDER BY 和 LIMIT 的组合语义。这一语义在极限情形下重现了标准所规定的 SQL 行为，却也适用于任意组合起来的查询表达式，而且保持了分配律。我们引入关系演算 SQUR，它包含排序和截取子区间的操作，其正规形对应于高效、可移植、不含子查询的 SQL。把这两个操作当作效应，我们描述了 SQUR 的一个类型与效应系统，并证明了它的可靠性。我们的指称语义导出了一种可证明保持正确性的 normalization by evaluation。于是，SQUR 的实现就成了一个既可靠又高效、还能维持 `ORDER` 的语言集成查询系统。

=== 版本

当前版本为 2017 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/Sqr/sqr.pdf")[`sqr.pdf`]（372K） \
#link("http://doi.acm.org/10.1007/978-3-319-71237-6_18")[doi:10.1007/978-3-319-71237-6_18] \
论文（与 Tatsuya Katsushima 合作）发表于 APLAS 2017 论文集，2017 年 11 月 27–29 日，中国苏州。Lecture Notes in Computer Science, v10695, 2017, pp. 364--383

#link("https://okmij.org/ftp/meta-programming/Sqr/sqr-talk.pdf")[`sqr-talk.pdf`]（334K） \
2017 年 11 月 29 日在中国苏州举行的 APLAS 2017 上所作报告的幻灯片

== 终于有了可安全扩展而又高效的语言集成查询

语言集成查询把数据库查询嵌入宿主语言，使我们写查询时能比司空见惯的拼接 SQL 片段字符串的办法高上一个层次。最后产生的 SQL 保证良构、良类型，从而免去了那些令人难堪的（安全）问题。语言集成查询借助宿主语言的函数抽象和模块抽象，组合和重用查询，构造查询库。不仅如此，T-LINQ 一类的语言集成查询系统还对嵌入的查询施行一系列程序变换，生成高效的 SQL。可惜，那套变换规则在设计之初就没打算让人扩展。

我们演示一种新技巧，把数据库查询集成到有类型的函数式程序设计语言里。借此写出的查询既是#emph[良类型]的，又是#emph[可组合]的，不论在哪一种 SQL 后端上，还是在内存中的 noSQL 存储上，都能#emph[高效地]执行。我们的框架有一个与众不同之处：为了适应形形色色的 SQL 后端，也为了利用领域专用的知识，用户既可以扩展查询语言，也可以扩展生成高效 SQL 所需的变换规则，而且能#emph[安全地]做这些扩展。变换规则依其构造就保证是保持类型的、卫生的。我们可以用分头开发、可重用的部件来构造这些规则，再把它们任意组合成优化流水线。

我们用这一技巧把一门关系查询语言嵌入了 OCaml。它支持 SQL 的一个很大的子集，包括分组和聚合。SQL 那些错综复杂的行为，它的类型全都照顾到了。

本文是与 Kenichi Suzuki 和 Yukiyoshi Kameyama 的合作成果。

=== 版本

当前版本为 2016 年 1 月。

=== 参考文献

前面“可靠而高效的语言集成查询——维持 ORDER”一节是下一个版本，它做到了 T-LINQ 能做的一切，还加上了 ORDER 和 LIMIT。本文依据操作语义，以语法重写做正规化，而新的 SQUR 依据指称语义，做的是 normalization by evaluation。

#link("https://okmij.org/ftp/meta-programming/quel.pdf")[`quel.pdf`]（425K） \
#link("http://doi.acm.org/10.1145/2847538.2847542")[doi:10.1145/2847538.2847542] \
论文发表于 Proceedings of the 2016 ACM SIGPLAN Workshop on Partial Evaluation and Program Manipulation (PEPM), 2016, St. Petersburg, FL, USA, January 18-19, 2016, pp. 37-48

#link("http://logic.cs.tsukuba.ac.jp/~ken/quel/") \
系统的源代码，按 MIT 许可证分发。

== 插入 let，不费劲，不害怕，也不心虚

我们介绍所谓的 let 插入，以及把它实现成 BER MetaOCaml 库的一种安全而又方便得出奇的做法。在 MetaOCaml 中嵌入领域专用语言（DSL），实现者不必再一丝不苟地指明 `let` 绑定该放在何处了。他们可以写个程序，自动在“合适的”而且保证安全的地方插入绑定。DSL 的最终用户无须操心 let 绑定，甚至无须知道有这回事。在 MetaOCaml 中，这还是头一次能安全而模块化地插入 let。

和一般程序一样，程序生成器也从组合性大为获益：一个复杂表达式的意义，由它的结构和各组成部分的意义决定。用 MetaOCaml 的括号和转义构造代码片段就具有组合性。举例说，在

```ocaml
let sqr: int code -> int code = fun e -> .<.~e * .~e>.
```

里，`sqr e` 的意义——即它所生成的代码——就是把 `e` 生成的表达式复制两份相乘。即使我们对 `e` 只知道它是纯的（即没有副作用，连发散也不会），也能确信这一点。同样，在

```ocaml
let make_incr_fun : (int code -> int code) -> (int -> int) code
  = fun body -> .<fun x -> x + .~(body .<x>.)>.

let test1 = make_incr_fun (fun x -> sqr .<2+3>.)
 (* .<fun x_24  -> x_24 + ((2 + 3) * (2 + 3))>. *)
```

里，`make_incr_fun body` 应当产生一个 OCaml 函数的代码。注释里给出的结果证实了我们的预料。

组合性让我们能模块化地思考程序，有助于确信程序的结果就是我们心里想的那个。写程序和库，都该力求有组合性。不过，窍门在于给表达式挑选一个“最好”的意义。先前，我们把代码生成器所产生的表达式确切的样子当作它的意义。照这个意义，组合性要求没有副作用。我们的 `test1` 是纯的，所以很容易料到结果：一定是个函数的代码，函数体里 `2+3` 这个表达式出现两次。对结果有这样的把握固然可嘉，结果本身却不怎么样。重复的表达式使代码既大又慢：想象一下把 `2+3` 换成个复杂的东西。再说，`test1` 里的 `2+3` 又不依赖于 `x`，尽可以提到函数体外面去，算一遍就够了，不必每次应用函数时都算。总之，我们希望 `test1` 的结果是这个样子：

```ocaml
let test_desired =
  .<let t = 2+3 in fun x_24  -> x_24 + (t * t)>.
```

也许有人要说，足够聪明的编译器应当能做公共子表达式消除和不变代码外提，把 `test1` 产生的代码变成 `test_desired`。像 `test1` 这样简单的代码，这些优化或许还能指望；换一个比 `2+3` 复杂些的表达式，就会让它们束手无策。首先，两个大表达式有什么相同之处，不大容易看得出来。其次，只有在要移动和共享的表达式是纯的时候，这两项优化才可靠。要是表达式调用了外部函数，编译器多半没法查明那些函数是纯的。最后，假如把 `2+3` 换成 `read_config "foo"`，而 `read_config` 要做 `IO`，编译器就不该把这样的表达式去重或移动。然而，DSL 设计者也许知道，`read_config` 虽然有效应，移动它、消去它却是安全的。它的副作用是读一个文件，这于程序的最终用户无关紧要。因此，DSL 设计者需要有个办法，能显式地做消去重复、不变代码外提一类的优化，不依赖编译器。说到底，分阶段所追求的，就是让 DSL 设计者把专门知识表达出来，用它做#emph[领域专用]的优化——实际上是把一台通用编译器变成一套领域专用的优化工具。

我们来改变代码生成器的意义：`sqr e` 现在表示把 `e` 本身，或者把对 `e` 求值的结果，复制两份相乘。意义就是生成的代码，其中可能有 let 表达式。现在，有效应的生成器也可以有组合性了，它的副作用是插入 let。MetaOCaml 本可以把这类生成器中最简单的几个做成内建操作。然而，给 MetaOCaml 增添内建操作——就像给操作系统增添系统调用——会使系统更难维护，也更难保证正确性。一般来说，能在“用户层”高效实现的就该在那里实现。let 插入可以写成一个普通的库，靠的是定界控制库 `delimcc`。

初试 let 插入，只消几行：

```ocaml
open Delimcc

let genlet : 'w code prompt -> 'a code -> 'a code = fun p cde ->
   shift p (fun k -> .<let t = .~cde in .~(k .<t>.)>.)

let with_prompt : ('w prompt -> 'w) -> 'w = fun thunk ->
  let p = new_prompt () in
  push_prompt p (fun () -> thunk p)
```

函数 `genlet` 取一个代码表达式，用 let 把它绑定起来——就绑定在 `with_prompt` 所标出的地方。两个函数通过所谓的提示符（prompt）通信。下面这个小例子的求值序列演示了这一过程：

```ocaml
with_prompt (fun p -> sqr (genlet p .<2+3>.))
--> (* 求值 genlet *)
with_prompt (fun p -> sqr (
   shift p (fun k -> .<let t = .~(.<2+3>.) in .~(k .<t>.)>.)))
--> (* 求值 shift，捕获直到提示符为止的 continuation，
       把它绑定到 k *)
with_prompt (fun p ->
 let k = fun hole -> push_prompt p (fun () -> sqr hole) in
   .<let t = .~(.<2+3>.) in .~(k .<t>.)>.)
-->
with_prompt (fun p ->
 let k = fun hole -> push_prompt p (fun () -> sqr hole) in
   .<let t = 2+3 in .~(k .<t>.)>.)
--> (* 应用捕获到的 continuation k *)
with_prompt (fun p ->
   .<let t = 2+3 in .~(push_prompt p (fun () -> sqr .<t>.))>.)
-->* (* 求值 (sqr .<t>.) *)
with_prompt (fun p -> .<let t = 2+3 in .~(.<t * t>.)>.)
-->*
.<let t = 2+3 in t * t>.
```

果然，`genlet` 取了 `.<2+3>.`，就在 `with_prompt` 所在的地方用 let 把它绑定了起来。对 `2+3` 的 let 绑定实际上消除了表达式的重复，省得我们或者编译器再费事去找公共子表达式。做绑定的地方离 `genlet` 多远都可以：

```ocaml
with_prompt (fun p ->
  make_incr_fun (fun x -> sqr (genlet p .<2+3>.)))
 (* .<let t_17 = 2 + 3 in fun x_16  -> x_16 + (t_17 * t_17)>. *)
```

这样就做到了不变代码外提，把 `2+3` 从函数体里挪了出来。代码移动固然是我们所希望的，却也可能很危险：

```ocaml
with_prompt (fun p ->
  make_incr_fun (fun x -> sqr (genlet p .<.~x+3>.)))
 (* 在 N100 以前：
    .<let t_17 = x_16 + 3 in fun x_16 -> x_16 + (t_17 * t_17)>.
  *)
 (* BER N101：抛出异常，指出 .<.~x+3>. 里的变量 x
    逸出了它的作用域 *)
```

这竟想把含有 `x` 的表达式移到 `x` 的绑定之外去！在 BER N100 之前，这样做居然能成功，生成注释里给出的代码，出现所谓的作用域挤出。在目前的 BER MetaOCaml 里，这个例子仍和先前一样能通过类型检查。可是，求值却再也成功不了了。运行生成器会抛出异常，给出一条说得很明白的消息。

我们刚看到了带控制效应的代码生成，看到 let 插入既极有用又极危险，看到它在如今的 MetaOCaml 里终于安全了。说它安全，意思是：如果生成器顺利地把代码生成出来了，结果就是良类型的，作用域也是正确的。

上面直截了当地实现 let 插入的尝试虽然管用，如今也安全，却不方便。得显式标出插入 let 的地方。标了好几个地方，我们或者用户就得做选择。我们想让这些选择自动做出。我们希望 `test1` 产生的就是所期望的、带 let 绑定的代码 `test_desired`。`sqr` 和 `make_incr_fun` 这两个操作由 DSL 设计者编写，可以重新定义。可是 `test1` 应当原封不动。它是最终用户写的；插入 let 这件事，最终用户不该操心，也不该知道，更不用说把提示符传来传去了。

还记得吗，试图在不对的地方插入 `let` 会引发异常。有了这个动态异常，我们就可以把 `genlet` 写成在各处试着插入——顺着调用链往上走，越走越远——直到碰上异常为止。插入 let 最好的地方，是不引发异常而又离 `genlet` 最远的地方。于是我们得到了下面这个简化了的 let 插入接口：

```ocaml
val genlet    : 'a code -> 'a code
val let_locus : (unit -> 'w code) -> 'w code
```

接口里不再提到任何提示符。函数 `let_locus` 标出可以插入 `let` 的地方；`genlet` 从标出的地方中选一个最好的，就在那里用 let 绑定它的参数表达式。这样插入 let 是安全的，安全性也很容易证明：这个接口的实现只是把上面朴素的实现精细化了一番，是个普通的库，没有任何编译器的魔法，因而 MetaOCaml 的静态保证依然成立。特别是，试图生成作用域不正确的代码，就会抛出异常。反过来说（取逆否命题），没抛出异常，生成的代码就没有作用域挤出。举个例子，为了插入 let，我们重新定义 `sqr` 和 `make_incr_fun` 两个原语。先前的版本我们#emph[全盘]重用，不必重新实现：`sqr` 应该用 let 绑定自己的参数，`make_incr_fun` 则说函数绑定子的前后都是插入 let 的好地方。

```ocaml
let sqr e = sqr (genlet e)
let make_incr_fun body =
  let_locus @@ fun () ->
    make_incr_fun @@ fun x ->
      let_locus @@ fun () ->
        body x
```

用了新的 `sqr` 和 `make_incr_fun`，原封不动的 `test1` 就产生了所期望的代码（见下面的注释）：

```ocaml
let test1 = make_incr_fun (fun x -> sqr .<2+3>.)
 (* .<let t_17 = 2 + 3 in fun x_16 -> x_16 + (t_17 * t_17)>. *)

let test2 = make_incr_fun (fun x -> sqr .<.~x + 3>.)
 (* .<fun x_18 ->
        x_18 + (let t_19 = x_18 + 3 in t_19 * t_19)>. *)
```

稍作改动的 `test2` 也插入了 let，这回是在另一个同样安全的地方。

我们第一次演示了能自行调整、安全#emph[又]方便、还有静态保证的 let 插入。本来是要让坏生成器栽跟头的作用域挤出检查，居然帮着实现了好的生成器——而且比别的办法所能做到的更方便。

=== 版本

当前版本为 2014 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/shift/genlet_example.ml")[`genlet_example.ml`]（2K） \
一个简单的例子，说明 let 插入、它带来的方便与危险（FLOPS 2014 报告里的例子） \
这个例子用的是 let 插入的“传统”实现，用起来不方便。

#link("https://okmij.org/ftp/meta-programming/shift/gengenlet.ml")[`gengenlet.ml`]（6K） \
安全而方便的 let 插入

#link("https://okmij.org/ftp/meta-programming/talk-FLOPS.pdf")[`talk-FLOPS.pdf`]（196K） \
2014 年 6 月 4 日在日本金泽举行的 FLOPS 2014 上所作报告的带注解幻灯片

#link("https://okmij.org/ftp/meta-programming/shift/loop_motion_gen.ml")[`loop_motion_gen.ml`]（7K） \
用方便的 let 插入来做循环不变代码外提（FLOPS 2014 报告里的主要例子）

#link("https://okmij.org/ftp/ML/MetaOCaml.html#genlet")[把 let 插入做成原语]，从 MetaOCaml N104 开始（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）

#link("https://okmij.org/ftp/meta-programming/genletrec/index.html")[生成相互递归的定义]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》）：既不用 continuation 效应，也不用状态效应，就能做 let 插入和 letrec 插入

== 为什么写成 CPS 的程序特化得更好

把程序写成 continuation 传递风格（CPS），有助于部分求值器在特化时多做些运算，从而得到更好的特化程序，这已经成了常识。至于为什么，知道的人就没有这么多了。下面这个例子也许有些帮助。它提炼自两篇论文，一篇是 Bondorf 的，一篇是 Lawall 和 Danvy 的。

例子就是下面这个简单的 Haskell 表达式：

```haskell
\i -> (if i then 2 else 3) + 4
```

要对它做部分求值，先把所有子表达式标为静态的 `S`（编译时已知）或动态的 `D`（到运行时才知道）。也就是说，我们做“绑定时间分析”（BTA），加上绑定时间的标注。为清楚起见，我们把分析的每一步都写出来。首先，我们看不到这个函数被应用在哪里，因而静态地不知道 `i`：

```
\i_D -> (if i_D then 2 else 3) + 4
```

条件是动态的，if 测试也就是动态的：

```
\i_D -> (if i_D then 2 else 3)_D + 4
```

有一个操作数是动态的，加法表达式也就是动态的：

```
\i_D -> ((if i_D then 2 else 3)_D + 4)_D
```

所有不是字面量的子表达式都是动态的，于是没有机会做部分求值。

把原来的表达式改写成 CPS：

```haskell
\i k -> let k' = \v -> k (v+4) in
        if i then k' 2 else k' 3
```

再做一遍绑定时间分析。和前面一样，函数的参数 `i` 和 `k` 一定是动态的：

```
\i_D k_D -> let k' = \v -> k_D (v+4) in
            if i_D then k' 2 else k' 3
```

变量 `k'` 是静态的，因为它的值，即那个 `\v-> ...` 抽象，是静态已知的。常量当然是静态的：

```
\i_D k_D -> let k'_S = \v -> k_D (v+4) in
            if i_D then k'_S 2_S else k'_S 3_S
```

现在有两处都把静态已知的函数应用到了静态已知的参数上。我们可以静态地，即在特化时或说“编译”时，做这两次应用，得到

```haskell
\i k -> if i then k 6 else k 7
```

这当然是一项改进：没有一个加法留到运行时做了。

Bondorf（1992）给出了另一种办法，无须把源程序写成 CPS。我们应当反过来把特化器（部分求值器）写成 CPS，再巧妙地摆弄 continuation，以改进绑定时间。部分求值器难写些了，源程序却可以保留原来直接的风格，仍旧得益于特化的改进。Lawall 和 Danvy（1994）表明，借助定界控制，甚至连部分求值器也可以照旧用直接风格来写。这样，要写出一个能做本文所示的那些改进的特化器，就只难了一点点。

=== 版本

当前版本为 2012 年 1 月。

=== 参考文献

Anders Bondorf: Improving Binding Times Without Explicit CPS-Conversion \
Conf. Lisp and Function Programming, 1992 \
开创绑定时间改进这一课题的论文。

Julia L. Lawall and Olivier Danvy: Continuation-Based Partial Evaluation \
Conf. Lisp and Function Programming, 1994

== 分阶段的下一阶段

分阶段是一种程序生成范式，有一套清楚、研究得很透彻的语义，能静态地保证生成的代码总是良类型的，作用域总是正确的。人们常用分阶段，根据数据的已知性质或已知部分来特化程序，提高效率，不过迄今为止，还只限于生成项。我们正在研究怎样把分阶段连同它那强有力的安全保证一起推广到生成项以外的东西上去，重点是 ML 风格的模块。这篇短文介绍这项工作，目的是先弄清楚有什么前景和挑战，然后提一个问题，向同行们请教，凭大家的经验评一评：要把分阶段用到项的范围以外，我们所做的扩展究竟有多必要？

我们演示了如何用这些扩展来特化函子应用，以消除它在 OCaml 中（目前很大）的开销。我们解释这些扩展带来的难题，指出一条有希望的解决途径。可是，出乎意料的是，把模块（可能含有抽象类型）表示为多态记录，竟可以完全免去模块的生成。有了一等模块，模块的特化就归结为普通的项的特化，用常规的分阶段就能办到。这个窍门能推广到什么程度，还不清楚。于是我们有个问题要请教同行：有没有哪个例子，能令人信服地说明非得生成模块不可？我们把这些见解和问题提出来，作为下一阶段分阶段研究中一项长期计划的起点。

本文是与 Jun Inoue 和 Yukiyoshi Kameyama 的合作成果。

=== 版本

当前版本为 2016 年 1 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/StagingNG.pdf")[`StagingNG.pdf`]（169K） \
#emph[Staging Beyond Terms: Prospects and Challenges] \
#link("http://doi.acm.org/10.1145/2847538.2847548")[doi:10.1145/2847538.2847548] \
论文发表于 Proceedings of the 2016 ACM SIGPLAN Workshop on Partial Evaluation and Program Manipulation (PEPM), 2016, St. Petersburg, FL, USA, January 18-19, 2016, pp. 103-108

== 给记忆化函数分阶段时避免代码重复的一种单子式方法

要写一个程序生成器，使它不重复生成的代码，有时颇费周折。另一方面，代码重复很容易使生成所花的时间和所生成程序的运行时间都按指数增长。我们找出了这个问题的一个实例，给记忆化函数分阶段时就可能碰上它。不解决这个问题，动态规划算法的分阶段就不可能做得好。直观地说，直接分阶段把记忆化的效果抵消了。为了一劳永逸地解决这个问题，适用于任何用到记忆化的函数，我们提出一个分阶段的单子式组合子库。实验结果证实了这个库如期工作。初步结果还表明，即使不做记忆化，这个库也有用。

论文为带 let 插入的代码生成引入了 continuation 加状态的单子，还简要描述了如何用抽象解释生成高效代码而不必对代码做内涵分析。这些都是充分发挥类型作用的多阶段（MetaOCaml）程序设计的基本技巧。

本文是与 Walid Taha、Kedar N. Swadi 和 Emir Pasalic 的合作成果。

=== 版本

当前版本为 2006 年 1 月。

=== 参考文献

Proceedings of the 2006 ACM SIGPLAN Workshop on Partial Evaluation and Semantics-based Program Manipulation (PEPM), 2006, Charleston, South Carolina, USA, January 9-10, 2006, pp. 160-169. #link("http://doi.org/10.1145/1111542.1111570")[doi:10.1145/1111542.1111570]

#link("https://okmij.org/ftp/meta-programming/calculi.html#circle-shift")[Shifting the Stage: Staging with Delimited Control]（已收入本文集的《可靠的代码生成：定义、模型、挑战》） \
另一种写起来更方便的办法，靠的是定界控制而非单子

== 类型（类）导向的符号微分

我们演示怎样从一个普通的 Haskell 数值函数（例如类型为 `D a => a -> a` 的项，其中 `D` 是类似 `Floating` 的类）出发，产生它的#emph[符号]导函数。原函数可以装在一个单独编译好的模块里交给我们，拿不到源代码也行。求出的导函数是个普通的 Haskell 数值函数，可以应用到数值参数上——也可以再求导。这个类似 Floating 的类 `D` 目前支持算术和一点三角运算。我们还支持求偏导数。

```haskell
test1f x = x * x + fromInteger 1
test1 = test1f (2.0::Float)      -- 5.0

test1f' x = diff_fn test1f x
test1' = test1f' (3.0::Float)    -- 6.0

test1f'' x = diff_fn test1f' x
test1'' = test1f'' (10.0::Float) -- 2.0
```

原函数 `test1f` 可以做数值求值（见 `test1`），也可以做符号微分，得到 `test1f'`。结果又是一个普通的数值函数（即 `2x`），可以应用到数值参数上，见 `test1'`。或者，还可以给 `test1f'` 再求一次导。

特别要强调的是，原函数可没有表示成一个代数数据类型——它是个和 `sin` 或 `tan` 一样的数值函数。尽管如此，我们仍能对它做#emph[符号]微分（有别于数值微分和自动微分）。关键的洞见是，Haskell98 支持某种形式的反射——说得确切些，支持类型导向的部分求值，因而也就支持项的重建。

我们的方法还展示了怎样用类型类来规定微分规则（使规则可扩展），以及怎样用类型类模拟 GADT。2006 年我们又改进了这个办法，开发了一个代数化简器，并且避开了一切解释开销。

=== 版本

当前版本为 1.1，2004 年 11 月 24 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/differentiation/differentiation.lhs")[`differentiation.lhs`]（11K） \
完整的文学式 Haskell 代码，附有更多例子，包括求偏导数的例子。最初以 #emph[Typeful symbolic differentiation of compiled functions] 为题，于 2004 年 11 月 24 日（星期三）04:05:12 EST 发表在 Haskell 邮件列表上。

后文“已编译数值函数的符号微分与优化”一节

== 已编译数值函数的符号微分与优化

我们演示如何对很大一类数值函数做符号微分，不引入任何解释开销。要微分的函数可以用编译好的形式（装在 `.hi` 文件里）交给我们，无须源代码。我们产生一个函数（有必要的话，也编译好），它恰好是给定函数的#emph[经过代数化简的解析导数]，分毫不差。

我们的做法是把代码具体化成它的“字典视图”，对有类型的代码表达式做内涵分析，再借分阶段在 lambda 之下求值。比起先前 2004 年的做法，我们的改进在于对符号微分的结果做代数化简，并借助 Template Haskell（TH）消除解释开销。算出来的导函数可以一直编译到机器码，因而能全速运行，就像一开始就是手写的一样。

在这个过程中，我们为 TH 代码表达式的一个子集开发了一个简单的类型系统（很遗憾，TH 完全没有类型），好及早发现无意中犯的错误。我们引入几个组合子，对这种有类型的代码表达式做内涵分析。我们还说明怎样把 `(+)` 这样的标识符具体化为 `TH.Name`——办法是把 TH 应用到它自身。实际上，我们就有了不止一个计算阶段。

我们的技巧可以看作 TH 的拼接操作的逆操作：给定宿主程序中的一个（已编译的）数值表达式，我们得到它在源代码里的样子，用 TH 来表示。这个表示又可以拼接回宿主程序里，拿去编译——也许先做做化简、部分求值或符号微分。举个例子，给定一个普通的 `Floating a => a->a` 类型的数值函数的定义 `test1f x = let y = x * x in y + 1`（它可以在另一个单独编译的文件中），我们把它具体化成 TH 代码表达式，打印出来，做符号微分，再对结果做代数化简：

```
*Diff> test1cp
\dx_0 -> GHC.Num.+ (GHC.Num.* dx_0 dx_0) 1
*Diff> test1dp
\dx_0 ->
  GHC.Num.+ (GHC.Num.+ (GHC.Num.* 1 dx_0) (GHC.Num.* dx_0 1)) 0
*Diff> test1dsp
\dx_0 -> GHC.Num.+ dx_0 dx_0
```

输出是 TH 的美化打印器产生的。可以把结果用 `$(reflectQC test1ds) 2.0` 这样的写法拼接进 Haskell 程序里，像普通的、手写的 `\x -> x+x` 函数一样使用。

=== 版本

当前版本为 1.1，2006 年 12 月 3 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/differentiation/Diff.txt")[`Diff.txt`]（8K） \
这封信解释了最优性，还给出了更多的例子。最初以 #emph[Jones-optimal, typed, symbolic differentiation of (compiled) functions] 为题，于 2006 年 12 月 3 日（星期日）17:56:27 -0800（PST）发表在 Haskell 邮件列表上。

#link("https://okmij.org/ftp/Haskell/differentiation/Diff.hs")[`Diff.hs`]（9K） \
主要的实现文件。把代码具体化为 TH 表示、微分规则、代数化简规则，都定义在这里，全都通过对有类型代码做内涵分析来实现。文件里还有许多例子，包括求偏导数的例子。

#link("https://okmij.org/ftp/Haskell/differentiation/DiffTest.hs")[`DiffTest.hs`]（\<1K） \
运行 `Diff.hs` 中的拼接测试。按 TH 的要求，这段代码得放在另一个模块里。

#link("https://okmij.org/ftp/Haskell/differentiation/TypedCode.hs")[`TypedCode.hs`]（5K） \
这个文件引入了有类型的 TH 代码表达式的类型 `Code a`。那个（幻影）类型参数就是表达式的类型。文件定义了构造和分析这种有类型的表达式的组合子。

#link("https://okmij.org/ftp/Haskell/differentiation/TypedCodeAux.hs")[`TypedCodeAux.hs`]（2K） \
把 TH 应用到它自身，得到 Haskell 顶层（Prelude 层）的标识符所对应的 Name。

== 编者的话：《Higher-Order and Symbolic Computation》的 PEPM 2012 专刊

本专刊的五篇文章都是最初在 ACM SIGPLAN 2012 部分求值与程序操纵研讨会（Workshop on Partial Evaluation and Program Manipulation）上发表的论文扩充而成的期刊版。PEPM'12 于 2012 年 1 月在美国宾夕法尼亚州费城举行。在 PEPM 2012 上报告的 19 篇论文中，程序委员会挑选了六篇，邀请作者为专刊提交一份扩充、改进过的稿子。每份投稿都由三名审稿人按照严格的期刊标准评审。有五篇获推荐发表。

PEPM 这一系列的专题讨论会和研讨会，讨论的是广义的程序变换的理论与实践，范围从部分求值之类的程序操纵，到为程序操纵服务的程序分析，再到把程序当作数据对象（元程序设计）。PEPM 关注的是分析和操纵程序的技巧、支撑它们的理论、工具和应用。PEPM 特别强调，程序操纵的每一种技巧或工具，都应当把期望它具有的性质说清楚，虽不一定要说得很形式化，还应当论证怎样才能达到这些性质。本专刊所收的论文体现了 PEPM 研究范围之广、理论与实践的相互作用，以及对严谨和清晰的重视。

=== 版本

当前版本为 2013 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/PEPM2012-Special-issue-editorial.pdf")[`PEPM2012-Special-issue-editorial.pdf`]（43K） \
编者的话全文，介绍上述五篇论文 \
Higher-Order and Symbolic Computation. August-September 2013. PEPM 2012 论文选专刊。与 Julia Lawall 和 Simon Thompson 合编 \
#link("http://dx.doi.org/10.1007/s10990-013-9092-0")[doi:10.1007/s10990-013-9092-0]
