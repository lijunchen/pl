#import "../common.typ": *

= tagless-final 风格中模块化的、可组合的、有类型的优化 <oleg-tf-optimizations>

#note[原文：#link("https://okmij.org/ftp/tagless-final/course/optimizations.html")[Modular, composable, typed optimizations in the tagless-final style]，作者最后更新于 2025 年 1 月 1 日。]

以 tagless-final 风格嵌入的 DSL 终究是可以优化的。这些优化是有类型的，而且显然保持类型。我们介绍一个受 normalization-by-evaluation 启发的优化框架，并说明 tagless-final 优化还是模块化的、方便的、可组合的。我们还把它们与大家熟悉的、把 DSL 深嵌入为数据类型时的优化作对比。

本页介绍的优化本质上是项重写。后续的课程以语义的风格发展优化，靠的是计算而不是重写。

- 引言
- tagless-final 风格的系统优化（Haskell 与 OCaml）：教程
- tagless-final 初阶
- 热身：应用代数定律
- 优化框架
- 在框架内消去零
- 通过重新结合把加法线性化
- 扩展语言
- 结论
- #link("https://okmij.org/ftp/tagless-final/course2/index.html")[从代数与语义两方面看 tagless-final 优化]（已收入本文集） \
  后续课程

== 引言

把（领域专用）语言（DSL）以 tagless-final 方式嵌入宿主语言，围绕的是多重解释器。一个解释器可以只对 DSL 表达式求值，另一个可以把它美化打印出来，或者做某种静态分析。每次介绍这种方法，总会有人问：有些操作不被看作解释器，不能（轻易地）表达为对 DSL 表达式的 fold，这些操作该怎么办？典型的例子就是优化，它以上下文相关的方式重新组织代码。

本文要说明的不仅是对 tagless-final DSL 作上下文相关的变换是可能的——这样的优化还是模块化的、方便的、可组合的。它们还是有类型的、保持类型的，而且这一点不仅我们清楚，编译器也清楚。用新的表达式形式（比如一等函数、条件式、异常等）扩展 DSL 时，我们仍然可以照原样使用先前写好的优化。许多优化，比如算术表达式的化简，只涉及语言的一个子集。tagless-final 方法让我们能简洁地表达它们，把语言中无关的部分抽象掉。优化不仅更清楚了，而且对语言扩展来说是稳健的，适用于任何扩展后的语言。

与“深嵌入”——即在宿主语言中把 DSL 表示为一个数据类型（AST）——相比，我们会清楚地看到 tagless-final DSL 嵌入的优点。可扩展性并不是唯一的优点。优化虽然都是 AST 变换，但每个优化都偏爱自己的 AST 形式。（抽象语法树可以有几种稍有不同的实现，后面我们会看到。）tagless-final 框架让每个优化都能使用自己偏爱的 AST 视图。

本文是 tagless-final 优化框架的一份教程，用的是一个非常简单的例子。这个框架已经成功地用于一个复杂的实际应用：编译和优化语言集成查询。本教程虽然用的是 OCaml，但同样可以用 Haskell 来讲。

=== 版本

当前版本为 2014 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/optimization_intro.ml")[`optimization_intro.ml`]（13K） \
本教程的完整 OCaml 代码

后文“tagless-final 风格的系统优化（Haskell 与 OCaml）：教程”一节 \
tagless-final 风格优化教程的扩展版——换了一个贯穿始终的例子：逻辑电路的 DSL。这份教程用 Haskell 和 OCaml 讲过。

#link("https://okmij.org/ftp/meta-programming/index.html#QUEL")[Finally, Safely-Extensible and Efficient Language-Integrated Query]（已收入本文集的《分阶段、程序生成与元程序设计》） \
这个框架已经用于实际项目，比如组合式的、可扩展的语言集成查询。用户组合出的查询表达式被优化成一种形式，从中可以生成高效的 SQL（不含嵌套子查询）。

#link("https://okmij.org/ftp/tagless-final/course2/index.html")[Tagless-final optimizations, algebraically and semantically]（已收入本文集的《从代数与语义两方面看 tagless-final 优化》） \
后续教程，着重讲优化的语义、它们的正确性，以及用计算代替重写

== tagless-final 初阶

本节简要介绍 tagless-final 方法，讲解如何嵌入 DSL 并编写它的解释器和变换器。示例 DSL 极其简单，以后还要扩展。它只有整数字面量和加法运算。它的抽象语法树可以用下面的数据类型表示：

```ocaml
type expr = Int of int | Add of expr * expr
```

这个数据类型表示 DSL 在 OCaml 中的“深”嵌入。我们走的#emph[不是]这条路。我们引入的是一个签名，描述语言（到目前为止）的两种基本形式：整数字面量和加法运算：

```ocaml
module type SYM = sig
  type 'a repr
  val int: int -> int repr
  val add: int repr -> int repr -> int repr
end
```

这里，（目前还是抽象的）类型 `'a repr` 代表语言表达式的#emph[某种]表示，以表达式的类型为索引。可以把 `SYM` 看作把 DSL 语法规定为一个上下文无关文法：只要把 `int repr` 读作“开始符号”，把 `val int` 和 `val add` 读作标为 `int` 和 `add` 的两个产生式即可。写示例 DSL 表达式并不需要知道 `'a repr` 到底是什么，比如：

```ocaml
module Ex2(I:SYM) = struct
  open I
  let res = add (add (int 1) (int 2))
                (add (int 3) (int 4))
end
```

（和上面一样，名字 `I` 将用来指一般的解释器，即 `SYM` 的一个实例。）

要对这个表达式求值，我们为它写一个解释器：

```ocaml
module Ru = struct
  type 'a repr = 'a
  let int x = x
  let add   = (+)
end
```

DSL 运算直接映射为相应的 OCaml 运算：`Ru` 是 OCaml 一个小小子集的元循环解释器。相应地，DSL 表达式由它求值得到的 OCaml 值表示。因此，`SYM` 也可以看作 DSL 解释器的签名——说得高雅些，是语言指称语义的规格说明：`'a repr` 定义了域，`int` 和 `add` 在这个域中给 DSL 的整数字面量和加法赋予意义。复合表达式的指称由其子表达式的指称组合地确定。要对示例 `Ex2` 求值，我们用解释器 `Ru` 来解释它：`let module M = Ex2(Ru) in M.res`，得到 OCaml 值 10，也就是 `Ex2` 在 `Ru` 中作为 OCaml 整数的指称。

赋予 DSL 表达式意义的方式不止解释器 `Ru` 一种。我们也可以把它们解释为字符串，以便显示出来。于是表达式的指称就是它的打印形式：

```ocaml
module Sh = struct
  type 'a repr = string
  let int = string_of_int
  let add x y = "(" ^ x ^ " + " ^ y ^ ")"
end
```

用 `Sh` 解释同一个 `Ex2`，即 `let module M = Ex2(Sh) in M.res`，现在得到字符串 `"((1 + 2) + (3 + 4))"`。

除了对 DSL 表达式求值，我们可能还想变换它们。一个简单的例子是对表达式取负。取负变换也可以写成解释器（毕竟，对 tagless-final 表达式能做的唯一一件事就是解释）。

```ocaml
module Neg(From:SYM) = struct
  type 'a repr = 'a From.repr
  let int x     = From.int (-x)
  let add e1 e2 = From.add e1 e2
end
```

`Neg` 借助另一个解释器 `From`（我们会简称它为 `F`）来解释 DSL。从表面上看，`Neg` 是解释器变换器。对偶地，它也可以看作#emph[表达式]变换器：

```ocaml
module Ex2Neg(F:SYM) = Ex2(Neg(F))
```

`Ex2Neg` 与原来的 `Ex2` 类型相同：给定一个解释器 `SYM`，它计算出自己的 DSL 表达式在该 `SYM` 的域中的指称。也就是说，`Ex2Neg` 是一个 DSL 表达式——即取负之后的那个——的 tagless-final 表示。它可以用现有的解释器 `Ru` 和 `Sh` 解释，甚至可以用解释器 `Neg` 解释（即再取一次负）：

```ocaml
let module M = Ex2Neg(Ru) in M.res
     -10
let module M = Ex2Neg(Sh) in M.res
     "((-1 + -2) + (-3 + -4))"
let module Ex2NegNeg(F:SYM) = Ex2Neg(Neg(F)) in
  let module M = Ex2NegNeg(Ru) in M.res
      10
```

（求值结果缩进显示在每个表达式下方。）

下面我们会写更多这样的 DSL 变换器——这些解释器不仅对表达式求值或打印它，还会以一般来说上下文相关、看似非组合式的方式重写它。

== 热身：应用代数定律

在介绍优化框架之前，我们先用部分求值的标准技术写一个简单的独立优化。这个优化容易实现，却不容易扩展，也较难与别的优化组合。后面我们会在框架内重新实现它，看看这些缺点是怎样得到弥补的。

示例优化很简单：应用加法的代数定律 `x+0 = 0+x = x`，消去与零的加法。为简单起见，我们假定所有整数字面量都是非负的。去掉这个假定留给读者作练习。

这个优化表达为在#emph[部分已知值]域中的解释；部分已知值跟踪并传播可用的静态信息。在我们的例子中，这个信息就是该值是否静态地已知为零。

```ocaml
module SuppressZeroPE(F:SYM) = struct
  type 'a repr = {dynamic: 'a F.repr; known_zero : bool}

  let int x = {dynamic = F.int x; known_zero = (x = 0)}
  let add e1 e2 = match (e1,e2) with   (* add 不是递归的！ *)
  | ({known_zero=true},x) -> x
  | (x,{known_zero=true}) -> x
  | ({dynamic=x},{dynamic=y}) -> {dynamic=F.add x y; known_zero=false}
end
```

和部分已知值的惯常做法一样，`'a repr` 有两个分量。`dynamic` 部分是（变换后的）表达式，留待源解释器 `F` 去解释。这个解释器此时是抽象的，所以对 `'a F.repr` 一无所知。`'a repr` 的第二个分量说明这个部分已知值是否其实是完全已知的，即为零。我们在解释 DSL 整数字面量时得知这一点，字面量是照字面已知的。加法的解释传播这一知识，并以直截了当的方式应用代数定律。

我们花点时间让自己相信它是正确的。解释器的归纳结构使结构归纳证明变得直截了当。首先需要一个引理：如果 `e` 是类型为 `'a repr` 的值，并且 `e.known_zero` 为真，那么 `e` 表示零。证明是平凡的。可靠性可以表述为这样一个定理：如果 `E` 是一个表达式的 tagless-final 编码，`I` 是一个加法的幺半群定律在其中成立的解释器，那么 `E(I).res` 与 `E(SuppressZeroPE(I)).res.dynamic` 的值相同。我们还可以证明一个更强的性质：如果 `e` 是类型为 `'a repr` 的值，那么 `e` 表示零当且仅当 `e.known_zero` 为真。对于基本情形 `int x`，定理显然成立。在归纳情形 `add e1 e2` 中，我们对 `e1` 和 `e2` 应用归纳假设，再加上字面量非负的假定。这个更强的性质蕴涵了优化的完备性：如果 `e` 是类型为 `'a repr` 的值，那么 `e.dynamic` 表示的表达式中没有与零的加法。鼓励读者写出详细的证明，或许可以借助自己喜欢的证明辅助工具。

下面的例子演示这个优化：

```ocaml
module Ex3(I:SYM) = struct
  open I
  let res = add (add (int 3) (add (int 5) (int 0)))
                (add (int 1) (int 0))
end
```

先优化它，再让解释器 `Sh` 打印结果，得到

```ocaml
let module Ex3NoZerosPE(F:SYM) = Ex3(SuppressZeroPE(F)) in
  let module M = Ex3NoZerosPE(Sh) in M.res

     - : int SuppressZeroPE(Sh).repr =
         {SuppressZeroPE(Sh).dynamic = "((3 + 5) + 1)"; known_zero = false}
```

优化起作用了：为零的加数消失了。OCaml 的输出也暴露了问题：打印出来的是部分已知值。这些值是在优化过程中使用的；到最后我们只想要最终结果。应当有办法观察优化结果，让用户不必看到优化器的内部。第二个问题是可扩展性：如果用一等函数之类的东西扩展 DSL，我们也得扩展 `SuppressZeroPE`，在 `'a SuppressZeroPE(Sh).repr` 域中解释新的表达式形式（函数抽象和应用）。这些新的解释都是简单的同态。它们与消去零加法无关，是烦人的样板代码。更严重的是，它们破坏了模块性：每次扩展语言，都得修改所有的优化，即使是不受扩展影响的那些。我们的优化框架克服了这些问题。

== 优化框架

现在介绍这个优化框架，用来为嵌入式 DSL 编写模块化的、可组合的优化趟。用与某个优化无关的形式扩展 DSL 时，这个优化的代码无须修改，甚至无须重新编译。我们不必一再编写样板式的同态解释。优化趟一旦开发出来，就可以组装成链。本节构建这个框架，接下来的两节用两个示例优化来展示它。

上一节我们看到，tagless-final DSL 变换写成解释器变换。变换后的解释器给 DSL 表达式选用合适的表示，最后从中提取，或者说‘观察’出优化结果。所以，把观察函数加进解释器签名是合理的：

```ocaml
module type SYMOBS = sig
  include SYM
  type 'a obs
  val observe: 'a repr -> 'a obs
end
```

在我们的解释器 `Ru` 和 `Sh` 中，表示类型本身已经适合观察，所以 `observe` 就是恒等函数。下面的函子添加这样一个平凡的观察：

```ocaml
module AddObs(I:SYM) =  struct
  include I
  type 'a obs = 'a repr
  let observe x = x
end
```

我们再回忆一下前面“热身：应用代数定律”一节中的优化器 `SuppressZeroPE`：`SuppressZeroPE(F)` 把 DSL 表达式解释为如下数据类型的值

```ocaml
type 'a repr = {dynamic: 'a F.repr; known_zero : bool}
```

它包含 `'a F.repr`，即表达式在某个解释器 `F`（它对优化后的表达式求值）中的解释。此外，`'a repr` 还含有优化过程中用到的额外数据。消去零的优化对 DSL 表达式求值，因而自底向上地构造 `'a repr`。`dynamic` 部分是优化后的 `F` 解释，最后被提取出来。下面这个签名刻画了两种表达式表示的模式，其中一种带有供优化使用的额外数据：

```ocaml
module type Trans = sig
  type 'a from
  type 'a term
  val fwd : 'a from -> 'a term  (* 反射 *)
  val bwd : 'a term -> 'a from  (* 具体化 *)
end
```

类型 `'a from` 是 DSL（子）表达式在解释器 `From` 中的表示；可以把它看作到目前为止的优化结果。解释器 `From` 是抽象的，所以对 `'a from` 值一无所知，也无法检视它们。类型 `'a term` 表示同一个 DSL（子）表达式，它也是到目前为止的优化结果。与 `'a from` 不同，`'a term` 的值是已知的，至少在某种程度上已知，可以检视。这些值含有优化的工作数据，即优化的状态。优化过程自底向上地构造 `'a term` 值，检视已经优化好的子表达式的那些值。接下来的两节给出例子。这两种表示通过操作 `fwd` 和 `bwd` 联系起来。后者特别用在最后，从工作数据 `'a term` 中提取优化结果。操作 `fwd` 构造工作数据。这两个操作一般并不构成双射：通常 `fwd` 不是满射，`bwd` 不是单射。也就是说，复合 `bwd . fwd` 应当是恒等函数，`fwd . bwd` 一般却不是。可以把 `bwd` 看作一个‘抽象’函数：它扔掉优化过程内部使用的数据，即优化状态。于是 `fwd` 是一个 concretization 函数，它把优化状态初始化为某个默认的空值。复合 `fwd . bwd` 不是恒等函数，因为扔掉的优化状态一般比默认状态丰富。

这两个类型及其关系让人想起 normalization-by-evaluation（NBE）。在 NBE 中，`'a from` 叫作不透明的对象表示；`'a term` 则是元语言表示，即（非标准）求值的域。函数 `fwd` 就是反射，`bwd` 就是具体化。

为了完成这个框架，我们定义一个默认的、通用的优化器：给定 `Trans` 的一个具体实例（我们把名字 `X` 留给这样的实例），优化器自底向上地构造 `'a term`，从中可以提取，或者说观察出 `'a from` 值。

```ocaml
module SYMT(X:Trans)(F:SYMOBS with type 'a repr = 'a X.from) = struct
  open X
  type 'a repr = 'a term
  type 'a obs  = 'a F.obs

  let int x   = fwd (F.int x)
  let add x y = fwd (F.add (bwd x) (bwd y))

  let observe x = F.observe (bwd x)
end
```

读者可能已经注意到，这个优化器是个傻乎乎的恒等变换器：`fwd` 初始化的优化状态没有派任何用场，后来又被 `bwd` 扔掉了。因此，经 `SYMT` 优化的 `Ex2` 与原来的 `Ex2` 相同：确切地说，对任何 `X` 和解释器 `I`，`module M = Ex2(SYMT(X)(I)) in M.observe M.res` 总会给出与 `module M = Ex2(I) in M.res` 相同的结果。具体的优化器是作为 `SYMT` 的‘增量’构建的，它覆盖某些 DSL 形式的解释，并真正使用优化状态。其他与优化无关的形式的解释仍然是同态。下面就是例子。

=== 参考文献

Peter Dybjer and Andrzej Filinski: Normalization and Partial Evaluation \
G. Barthe et al. (Eds.): Applied Semantics, LNCS 2395, pp. 137-192, 2002.

== 在框架内消去零

为了展示优化框架，我们重新实现前面“热身：应用代数定律”一节中消去与零的加法的那个优化。

在框架内定义一个优化趟，意味着规定两样东西。第一样是优化状态，即支配优化的数据。它们通过编写 `Trans` 的一个实例来定义。第二样是说明如何使用这个优化状态、真正实施优化。这一部分规定为一个‘部分解释器’：只针对受优化影响的那些 DSL 形式的解释器。我们把第二部分称为 `IDelta`。把这两部分放进一个函子里比较方便，因为它们都以解释器 `From` 为参数，后者解释优化后的表达式。就消去零加法而言，优化趟如下：

```ocaml
module SuppressZeroPass(F:SYM) = struct
  module X = struct
    type 'a from = 'a F.repr
          (* 每个优化都有自己适用的 term 类型。
           *)
    type ann = Zero | Unk
    type 'a term = ann * 'a from
    let fwd x = (Unk,x)                   (* 通用的反射 *)
    let bwd (_,x) = x
  end
  open X
  module IDelta = struct
   let int n = ((if n = 0 then Zero else Unk), F.int n)
   let add : int term -> int term -> int term = fun x y ->
   match (x,y) with
   | ((Zero,_),x) -> x
   | (x,(Zero,_)) -> x
   | ((Unk,x), (Unk,y)) -> (Unk, F.add x y)
   end
end
```

类型 `'a term` 是带注解的 `'a from`：与一个注解配成对。注解或者是 `Zero`（即我们静态地知道这个 DSL 表达式其实就是零），或者是 `Unk`，相当于没有注解，意思是我们对这个 DSL 表达式静态地一无所知。所以，注解说明的是实施零加法消去所需知道的最少信息。操作 `fwd` 把参数标记为未知，`bwd` 忘掉所有静态知识，产生不透明的 `'a from` 值。这是典型的模式。应当清楚，`'a term` 虽然是个数据类型，却完全不是 DSL 的深嵌入（比如前面“tagless-final 初阶”一节中的数据类型 `expr`）。首先，`'a term` 不是递归的。其次，它只把最低限度的信息显式表示出来——在我们的例子中，就是表达式是否照字面为零。

部分解释器说明了照字面为零这一性质是如何确定和使用的。`add` 的解释中的 `match` 语句清楚而直接地表达了优化规则。我们的语言如此简单，`IDelta` 其实就是完整的解释器。后面我们会用更多的表达式形式扩展 DSL；然而 `IDelta` 将保持不变。

把这个优化趟与默认优化器 `SYMT` 组合起来，再用 `IDelta` 中的解释覆盖默认的解释，就构建出完整的优化器。结果是完整的、做优化的解释器：

```ocaml
module SuppressZero(F:SYMOBS) = struct
  module OptM  = SuppressZeroPass(F)
  include SYMT(OptM.X)(F)
  include OptM.IDelta       (* 覆盖 SYMT 中的 int 和 add *)
end
```

上一节的 `Ex3` 演示了这个优化。结果缩进显示在表达式下方。

```ocaml
module SuppressZeroSh = SuppressZero(AddObs(Sh))
let module M = Ex3(SuppressZeroSh) in SuppressZeroSh.observe M.res
     "((3 + 5) + 1)"
```

下一节展示一个更有意思的优化，以及它与这里的消去零优化趟的复合。

== 通过重新结合把加法线性化

更有意思的是把加法线性化，即把它们重新结合成向右结合的形式：`(add 1 (add 2 (add 3 ...)))`。在这种形式中，任何加法的第一个参数本身都不是加法。这样的表达式可以编译成对单个累加器的一串简单加法指令（想想 Z80）。后面我们会把这个优化与上一节的消去零组合起来。

实现遵循既定的模式：定义 `Trans` 的一个实例，其中数据类型 `'a term` 表示优化状态，再定义构造并传播这个状态的部分解释器 `IDelta`。

```ocaml
module LinearizeAddPass(F:SYM) = struct
  module X = struct
    type 'a from = 'a F.repr
          (* 这不是递归类型！ *)
    type ann = Add of (int from -> int from) * int from | Unk
    type 'a term = ann * 'a from
    let fwd x = (Unk,x)                   (* 通用的反射 *)
    let bwd (_,x) = x
  end
  open X
  module IDelta = struct
   (* 关于正确性的证明：
      定理：若 e : int term，则 e 表示一个线性化的加法
      表达式。证明：归纳法。
    *)
   (* 基本情形。 *)
   let int n = (Add ((fun x -> x),F.int n), F.int n)
   (* 归纳情形。由归纳假设，add 的参数
      都已线性化。
    *)
   let add : int term -> int term -> int term = fun x y ->
   match (fst x, fst y) with
   | (Add(fx,nx), Add(fy,ny)) -> 
      let adder = fun nil -> fx (F.add nx (fy nil)) in
      (Add (adder,ny), adder ny)
   | (Unk, Add(fy,ny)) -> 
       let adder = fun nil -> F.add (snd x) (fy nil) in
       (Add (adder,ny), adder ny)
   | (Add(fx,nx), Unk) -> 
       let adder = fun nil -> fx (F.add nx nil) in
      (Add (adder,(snd y)), adder (snd y))
   | _ -> (Unk, F.add (bwd x) (bwd y))
 end
end
```

同样，有人也许以为数据类型 `'a term` 是 DSL 的深嵌入。不可能：它不是递归的。而且，加法的表示与前面“tagless-final 初阶”一节中的 AST 数据类型 `expr` 不同：`Add (f,n) : int term` 不是树中的节点，而是一个非空的差异表。这里的 `'a term` 也与上一节的 `'a term` 不同。典型的深嵌入优化都遍历#emph[同一个] AST 数据类型；tagless-final 优化则不同，哪种表示对它最方便，就用哪种。不同的优化很可能使用不同的表达式表示。

向右结合的加法同构于加数的非空表。我们把它编码为非空的差异表，并自底向上地构造。同样鼓励读者证明上面的代码确实做到了这一点。证明是一个简单的归纳：毕竟，结构归纳在 `IDelta` 的代码中显而易见，至少从 `add` 不是递归的这一事实就能看出来。

还是以 `Ex3` 为例，我们把它线性化，再把结果美化打印出来：

```ocaml
module LinearizeAdd(F:SYMOBS) = struct
  module OptM  = LinearizeAddPass(F)
  include SYMT(OptM.X)(F)
  include OptM.IDelta
end

module SLin = LinearizeAdd(AddObs(Sh))
let module M = Ex3(SLin) in SLin.observe M.res
     "(3 + (5 + (0 + (1 + 0))))"
```

结果确实是向右结合的，但带着为零的加数。我们有一个处理这个问题的优化趟，把它接上：

```ocaml
module SLinZero = SuppressZero(SLin)
let module M = Ex3(SLinZero) in SLinZero.observe M.res
     "(3 + (5 + 1))"
```

把优化 `LinearizeAdd` 与先前定义的 `SuppressZero` 复合起来，就像对变换器做普通的函数复合一样简单。

== 扩展语言

扩展 DSL 之时，就是优化框架的模块性接受检验的时刻。本节做的正是这件事。我们那个只有整数字面量加法的平凡 DSL 增加了两种新形式，用来创建和应用一等函数，于是成了高阶的。尽管加法运算现在得和变量打交道，旧的解释器在扩展中仍可完全重用。特别地，先前开发的两个优化趟可以照原样应用。

在 tagless-final 方法中，DSL 由其解释器的签名定义，比如前面“tagless-final 初阶”一节中的签名 `SYM`。带高阶函数和加法表达式的新 DSL 有如下签名：

```ocaml
module type SYMHO = sig
  include SYMOBS
  val lam: ('a repr -> 'b repr) -> ('a->'b) repr
  val app: ('a->'b) repr -> ('a repr -> 'b repr)
end
```

它重用已经定义的简单算术表达式 DSL 及其观察，并添加了两种新的表达式形式。下面是扩展后的语言的一个示例表达式，带有 lambda 抽象和应用：

```ocaml
module Ex5(I:SYMHO) = struct
  open I
  let res = observe @@ lam @@ fun x -> 
    add (add x (add (int 5) (int 0)))
        (add
           (add (add (int 1) (int 0)) (int 7))
           (add 
              (app (lam (fun y->y)) (int 4)) 
              (int 2)))
end
```

推断出的签名

```ocaml
module Ex5 : functor (I : SYMHO) -> sig val res : (int -> int) I.obs end
```

说明我们的 DSL 已经不止有 `int` 表达式了：`Ex5` 表示一个 `int->int` 函数。

要对它求值，我们需要一个类似 `Ru` 的解释器。我们不从头写，而是扩展解释器 `Ru`：

```ocaml
module RuHO = struct
  include AddObs(Ru)
  let lam f   = f
  let app f x = f x
end
```

作为真正的扩展，它能处理原来那个简单 DSL 中所有先前的例子；它也能解释扩展后的语言：

```ocaml
let module M = Ex2(RuHO) in M.res
     10
let module M = Ex5(RuHO) in M.res 6
     25
```

`RuHO` 和任何其他 tagless-final 解释器一样是有类型的，它把类型为 `'a repr` 的 DSL 表达式求值成同一类型的 OCaml 值。我们以前没有谈类型，因为 DSL 只有 `int` 表达式。现在它长大了：`Ex5` 表示一个 `int->int` 表达式，被求值成相应的 OCaml 函数；然后把这个函数应用于 `6`。求值结果没有标签和其他包装，这正是这种方法得名的理由。

解释器 `ShHO` 美化打印表达式：

```ocaml
let module M = Ex5(ShHO) in M.res
     "Lx. (x + (5 + 0)) + (((1 + 0) + 7) + ((Ly. y) 4 + 2))"
```

（我们把解释器改写成按优先级美化打印，以省掉无用的括号。）

我们来看看如何优化扩展后的表达式。首先，我们需要一个新的默认解释器（同样是通过扩展 `SYMT` 并重用它的全部代码得到的）：

```ocaml
module SYMTHO(X:Trans)(F:SYMHO with type 'a repr = 'a X.from) = struct
  open X
  include SYMT(X)(F)
  let app x y = fwd (F.app (bwd x) (bwd y))
  let lam f   = fwd (F.lam (fun x -> bwd (f (fwd x))))
end
```

没有第二步了。旧的优化趟 `SuppressZeroPass` 和 `LinearizeAddPass` 可以照原样使用：

```ocaml
module SuppressZeroHO(F:SYMHO) = struct
  module OptM  = SuppressZeroPass(F)
  include SYMTHO(OptM.X)(F)
  include OptM.IDelta
end

module SuppressZeroHOSh = SuppressZeroHO(ShHO)

let module M = Ex5(SuppressZeroHOSh) in M.res
     "Lx. (x + 5) + ((1 + 7) + ((Ly. y) 4 + 2))"
```

添加下一趟、把加法线性化，和以前一样只是简单的复合：

```ocaml
module LinearizeAddHO(F:SYMHO) = struct
  module OptM  = LinearizeAddPass(F)
  include SYMTHO(OptM.X)(F)
  include OptM.IDelta
end

module SLinZeroHO = LinearizeAddHO(SuppressZeroHOSh)

let module M = Ex5(SLinZeroHO) in M.res
      "Lx. x + (5 + (1 + (7 + ((Ly. y) 4 + 2))))"
```

加法都向右结合了，而且看不到一个零。顺便说一句，`Ex5(SLinZeroHO)` 的类型是 `sig val res : (int -> int) SLinZeroHO.obs end`。结果和原来的 `Ex5` 的表示一样，以同一个类型 `int->int` 为索引。优化保持了类型。所有的 tagless-final 优化依其构造都有这个性质。

== 结论

我们看到了如何优化 tagless-final 表达式，如何复合优化，以及 tagless-final 优化与深嵌入相比如何。总结一下，tagless-final 优化是模块化的、可扩展的：给语言添加新的表达式形式时，先前所有不受新形式影响的优化趟都照原样适用。这些优化是有类型的，依其构造就保持类型。它们便于用结构归纳证明正确性。它们与 normalization-by-evaluation 有深刻的联系。它们是流水线式的：一个子表达式一经优化，就立即传给下一个解释器／优化器，不必等第一个优化全部完成。总而言之，组合式的解释——即 fold——并不妨碍一般来说上下文相关、看似非组合式的优化。

== tagless-final 风格的系统优化（Haskell 与 OCaml）：教程

本教程介绍、讲解并操练以 tagless-final 风格嵌入 Haskell 或 OCaml 的领域专用语言的优化。贯穿始终的例子特意选得简单而为人熟知：逻辑电路的 DSL。语言起初是一阶的，后来扩展成高阶的，以展示模块性和可扩展性。这份教程讲过好几次，用过 Haskell，也用过 OCaml。

预期的听众是函数式程序设计的使用者、研究者和学生。假定听众具备有类型函数式程序设计的经验，而对 Haskell 或 OCaml 只需有基本的了解。所以本教程应当适用于各种现代函数式程序设计语言。本教程不是一场讲座，而是设计成互动的形式：通过一系列逐步复杂的例子讲解这一技术，并与听众讨论实现要点和问题。

正如数学报告免不了要看证明，程序设计教程也免不了要盯着代码看。与其非正式的风格相称，本教程的讲法是展示、描述、讲解和讨论代码。下面是 Haskell 和 OCaml 的代码文件，带有许多注释、问题、评论和小测验。

- #link("https://okmij.org/ftp/tagless-final/course/BasicGates.hs")[`BasicGates.hs`]（5K） \
  #link("https://okmij.org/ftp/tagless-final/course/basic_gates.ml")[`basic_gates.ml`]（9K） \
  一个为由导线连接的与门、或门、非门建模的 DSL，及其在 Haskell 或 OCaml 中的嵌入。我们展示示例电路和几个示例解释器。
- #link("https://okmij.org/ftp/tagless-final/course/NAND.hs")[`NAND.hs`]（2K） \
  #link("https://okmij.org/ftp/tagless-final/course/basic_gates.ml")[`basic_gates.ml`]（9K） \
  用与非门实现逻辑电路
- #link("https://okmij.org/ftp/tagless-final/course/BConstProp.hs")[`BConstProp.hs`]（3K） \
  #link("https://okmij.org/ftp/tagless-final/course/bconst_prop.ml")[`bconst_prop.ml`]（3K） \
  如何变换嵌入式 DSL 表达式？第一个优化：通过布尔常量传播化简门的组合。
- #link("https://okmij.org/ftp/tagless-final/course/BB.hs")[`BB.hs`]（3K） \
  tagless-final 与 Böhm–Berarducci 编码的简短概述
- #link("https://okmij.org/ftp/tagless-final/course/BasicOptNeg.hs")[`BasicOptNeg.hs`]（4K） \
  #link("https://okmij.org/ftp/tagless-final/course/bneg_adhoc.ml")[`bneg_adhoc.ml`]（4K） \
  把否定一直推到字面量：正规化门的组合的第一步。这个变换看上去完全不像 fold 式的解释。这里我们以有创意的方式实现这个变换。后面我们会以系统的、“笨”的、机械的方式重做一遍，不再需要多少创意。用机械的工作取代创意，是数学和计算机科学的主要目标之一。
- #link("https://okmij.org/ftp/tagless-final/course/RR.hs")[`RR.hs`]（\<1K） \
  #link("https://okmij.org/ftp/tagless-final/course/rr.ml")[`rr.ml`]（2K） \
  捕捉编写优化器时的公共模式：反射–具体化对
- #link("https://okmij.org/ftp/tagless-final/course/B2Neg.hs")[`B2Neg.hs`]（3K） \
  #link("https://okmij.org/ftp/tagless-final/course/bneg_double.ml")[`bneg_double.ml`]（3K） \
  第二个优化：消去双重否定。我们写的这个变换乍看完全不像 fold
- #link("https://okmij.org/ftp/tagless-final/course/BNegDown.hs")[`BNegDown.hs`]（3K） \
  #link("https://okmij.org/ftp/tagless-final/course/bneg_down.ml")[`bneg_down.ml`]（3K） \
  更不像 fold 的变换器：应用德摩根律，把否定推向输入
- #link("https://okmij.org/ftp/tagless-final/course/BNeg.hs")[`BNeg.hs`]（\<1K） \
  #link("https://okmij.org/ftp/tagless-final/course/bneg.ml")[`bneg.ml`]（\<1K） \
  复合前面三个变换，并重复它们静态未知的次数
- #link("https://okmij.org/ftp/tagless-final/course/HGates.hs")[`HGates.hs`]（3K） \
  #link("https://okmij.org/ftp/tagless-final/course/hgates.ml")[`hgates.ml`]（6K） \
  让语言成为高阶的：添加抽象和应用。不仅为导线和门建模，还为复合电路建模
- #link("https://okmij.org/ftp/tagless-final/course/HConstProp.hs")[`HConstProp.hs`]（2K） \
  #link("https://okmij.org/ftp/tagless-final/course/hgates.ml")[`hgates.ml`]（6K） \
  高阶的“常量传播”：扩展部分求值器，使之应用静态已知的函数。演示如何把新优化与先前开发的优化一起使用——后者照原样适用于新的高阶电路
- #link("https://okmij.org/ftp/tagless-final/course/cnf.ml")[`cnf.ml`]（2K） \
  转换为合取范式

本教程有许多小测验。一个好的练习是实现应用静态已知函数的优化，但只在函数的参数在函数体中至多出现一次时才应用。值得进一步思考的问题有：为多输入多输出的电路建模；实现并组合加法器（行波进位加法器以及更高级的加法器）；编写 `AND x x -> x` 这类优化；完整的布尔电路化简；转换为析取范式；处理共享。

=== 参考文献

这份教程的 Haskell 版本最初是在 #link("http://www-kb.is.s.u-tokyo.ac.jp/ppl2015/")[第 17 届程序设计及程序设计语言研讨会（PPL 2015，日本松山，2015 年 3 月 5 日）]上讲的。

#link("https://okmij.org/ftp/tagless-final/course/slides-PPL.pdf")[`slides-PPL.pdf`]（82K） \
那次 Haskell 教程的几张入门幻灯片（日文）

#link("http://cufp.org/2015/t4-oleg-kiselyov-dsl-in-typed.html")[T4: Embedding and optimizing domain-specific languages in the typed final style] \
内容更多（3.5 小时）的教程，2015 年 9 月 3 日在加拿大不列颠哥伦比亚省温哥华的 CUFP 2015 上讲授

#link("http://www.meetup.com/Functional-Thursday/events/225176689/")[Functional Thursday \#30]，2015 年 10 月 1 日，台湾台北 \
在台北 Functional Thursday 聚会上讲课的录像

#link("http://www.cl.cam.ac.uk/events/metaprog2016/")[International Summer School on Metaprogramming] \
剑桥 Robinson College，2016 年 8 月 8 日至 12 日 \
以 Haskell 为元语言的三讲课程

#link("https://okmij.org/ftp/tagless-final/course2/index.html")[Tagless-final optimizations, algebraically and semantically]（已收入本文集的《从代数与语义两方面看 tagless-final 优化》） \
后续教程，着重讲优化的语义、它们的正确性，以及用计算代替重写
