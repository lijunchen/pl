#import "../common.typ": *

= 把 HANSEI 用作声明式逻辑程序设计语言 <oleg-logic-programming>

#note[原文：#link("https://okmij.org/ftp/kakuritu/logic-programming.html")[HANSEI as a Declarative Logic Programming Language]，作者最后更新于 2014 年 9 月 11 日。]

- 重新思考 Prolog
- 惰性地猜！让程序猜，而且要猜得好
- 为什么用 HANSEI？
- 没有逻辑变量？没有合一？
- append 关系
- 解日程安排问题
- 斑马谜题
- “可逆的”语法分析器组合子
- 最长匹配、承诺选择与嵌套推断
- #link("https://okmij.org/ftp/kakuritu/Hansei.html")[HANSEI：嵌入式概率程序设计]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）

== 重新思考 Prolog

〔摘要〕

经典 Prolog 是一门优雅的语言，它简洁地表达了项代数、非确定性、合一、反例驱动的搜索以及逻辑与控制的分离这些基本概念。程序既能正着运行，又能倒着运行，简直不可思议。然而，实际的 Prolog 程序中充斥着截断、FFI 调用、承诺选择和意想不到的发散，玷污了经典的纯洁。

经典 Prolog 是个迷人的误解。它值得研究，为的是其中的思想和教训。其中一个教训是，猜——也就是非确定性——固然是根本的，却不该是默认的执行方式。该猜，不过得惰性地猜。

Prolog 的长处可以带进一门普通的函数式程序设计语言里。我们拿 OCaml 作代表，把惰性猜测实现成一个库，用它重现 Prolog 的经典例子。进而，我们演示一组语法分析器组合子，用到了承诺选择（最长匹配），却仍能正着、倒着运行。这些组合子用经典 Prolog 写不出来。逻辑变量、合一以及把合一编译到 WAM 的策略，都会作为 Herbrand 域枚举的“一种优化而已”自然而然地浮现出来。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/rethinking.pdf")[`rethinking.pdf`]（361K） \
Proc. 31st meeting of the Japan Society for Software Science and Technology (JSSST). Sep 8-10, 2014. Nagoya, Japan

#link("https://okmij.org/ftp/kakuritu/rethinking-talk.pdf")[`rethinking-talk.pdf`]（261K） \
2014 年 9 月 9 日在第 31 届 JSSST 大会上所作报告的带注释幻灯片

#link("https://okmij.org/ftp/kakuritu/prolog_drawbacks.pro")[`prolog_drawbacks.pro`]（6K） \
报告第一部分里 Prolog 例子的源代码

#link("https://okmij.org/ftp/kakuritu/logic_vars.ml")[`logic_vars.ml`]（13K） \
报告第二部分里 Hansei 例子的完整源代码

#link("https://okmij.org/ftp/kakuritu/NII2012.pdf")[`NII2012.pdf`]（198K） \
Non-deterministic choice in a conventional programming language: Enough for logic programming? \
2012 年 12 月 18 日在日本国立情报学研究所举行的第 55 次东京程序设计研讨会（ToPS）上所作报告的带注释幻灯片。

== 为什么用 HANSEI？

Hansei 是一门嵌入 OCaml 的概率程序设计语言，是一个 OCaml 库。当初设计它，并没有打算拿它来做逻辑程序设计。它既不提供逻辑变量，也不提供合一。何况，为了做逻辑程序设计，又是跟踪概率又是累积概率，未免小题大做。

与 Mikael More 的一次谈话很有启发，引出了一些原先没想到的问题。要是我们当真试着用 Hansei 解典型的逻辑程序设计谜题，结果会怎样？到底能不能解？能不能高效地解？逻辑程序设计还能剩下多少？尤其是，读 Hansei 代码时，我们能否读出对问题本身清楚明白的声明，而不为解法的细枝末节所分心？本页记下了我们为回答这些问题所做的尝试。原来 Hansei 终究还是适合做逻辑程序设计的。

不用逻辑变量的逻辑程序设计，我们在下面另写了一篇短文讨论。这里要说的是，解一个典型的逻辑程序设计问题时，为什么不妨考虑一下 Hansei。

Hansei 坚持声明式程序设计，把构造概率模型和做推断分开。模型描述一个可能世界的性质，并定义基于这些性质的计算和约束。推断找出满足这些性质和约束的可能世界。构造模型和编写推断（搜索）过程是两件事，各有各的抽象。很少需要自己写推断过程，因为 Hansei 现成的往往就够用了。

Prolog 里用到截断、否定和承诺选择的许多地方，都是为了说明某个谓词是（半）确定的，换句话说，它所表示的关系是个函数。在 Hansei 中，默认的恰恰是确定性。确定性的计算以 OCaml 的“全速”运行，不添一点开销。因此，若逻辑程序中有很大一部分是确定性的计算，尤其是数值计算，Hansei 就格外合适。和底下的 OCaml 一样，Hansei 是有类型的。类型在逻辑程序设计中尤其有用，它能避开 Prolog 中一个典型的麻烦：常量或变量拼错了，得到的是错答案，却没有报错信息。没有类型，这样的错误难找得叫人泄气。

概率估计原来也有用。提前终止 Hansei 的搜索，我们就能得到一个估计，知道漏掉解的可能性有多大。给不同的选择赋予不同的权重（也就是用非均匀的概率分布），就给搜索提供了启发式的偏好。

除概率以外，以上为 Hansei 所作的辩护也就是为函数式逻辑程序设计所作的辩护，同样适用于 Curry 之类的语言。函数式逻辑程序设计的好处，别处已有很有说服力的论述，尤其可参阅 Michael Hanus 的综述。Hansei 的好处在于，它并非一门单独的语言，只是一个用户可以扩展的 OCaml 库。为 Hansei 所举的理由也适用于把非确定性嵌入有类型的函数式语言的做法（例如 Haskell 中的 MonadPlus），#emph[条件是]支持惰性共享这一关键特性。

=== 版本

当前版本为 2010 年 11 月。

=== 参考文献

Michael Hanus: Multi-paradigm Declarative Languages \
一篇综述。ICLP 2007, Springer LNCS 4670. \
#link("http://www.informatik.uni-kiel.de/~mh/papers/ICLP07.html")

#link("https://okmij.org/ftp/kakuritu/Hansei.html")[HANSEI: Embedded Probabilistic Programming]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）

#link("https://okmij.org/ftp/Computation/monads.html#lazy-sharing-nondet")[Purely Functional Lazy Non-deterministic Programming]（已收入本文集的《Haskell 等语言中的单子》） \
论文描述了惰性共享的重要性、等式理论和实现。Hansei 中 `letlazy` 的实现基于论文中讲解的技术。

== 惰性地猜！让程序猜，而且要猜得好

〔报告摘要〕

#quote(block: true)[
  猜是生活的一部分，也是科学的一部分。我们做个假设，推演出后果，与观察到的情形相比较。许多问题的提法都是先假定解存在，再描述它应当具有的性质。规划、调度、诊断、学习问题和数独莫不如此。猜不但有助于描述这些问题，也有助于解决它们。比如，要排出一份日程表，我们先猜一下——往往要接连猜上许多次——再检查它是否满足资源、时限等约束。往往还得重新猜。

  “猜猜这个变量的值”，在代码里怎么写？“重新猜”呢？有先验知识告诉我们，某些猜法更有希望，该怎样把它用进去？报告先来回答这些问题。

  然而，照最朴素的办法猜，连玩具问题都没指望解出来。往往得猜上许多次，才能凑出一个候选解，拿去对照约束检查。能猜中、使候选解过关的，只占极小、甚至无穷小的一部分。怎样才能猜得好？这可很难知道。物理学、生物学、社会学等学科的模型，大多是为由因求果而设的，而不是反过来由果溯因。换个问法倒有帮助：怎样才能少猜错一些？报告将讲解并举例说明一条一般原理，任何像样的逻辑程序设计、非确定性程序设计或概率程序设计系统里都能找到它。

  报告所讲的技术不拘于哪一门语言，甚至用 C 也行。不过，函数式语言，尤其是有类型的函数式语言，有很大的优势，下面就能看到。听众不必预先懂得逻辑程序设计或非确定性程序设计。读得懂入门的 OCaml 或 Haskell 代码会有帮助。听众将学会怎样用自己喜欢的语言猜，以及要猜得中还需要些什么。他们会从同一个角度看待惰性、合一和约束传播。
]

有几门程序设计语言是围绕非确定性建立起来的。有独立成家的，如 Icon、Prolog、Curry，也有深嵌入的，如 Kanren。报告讲的不是它们，讲的是#emph[你用的]那门语言。为了说得具体，我们用的是 OCaml，不过要点并非 OCaml 所独有，也已在别的语言里实现过。我们#emph[不]打算谈怎样用你的语言#emph[实现]一种 Prolog 方言。我们主张在你的语言里直接用非确定性。没有新语言要学，也没有严格的规矩要遵守。照常写代码，照常调用任意库里的任意函数，不必包一层，也不必费心琢磨怎样把第三方函数变成一个关系，或是怎样让它可逆。同样，你也可以把非确定性的回调交给毫不知情的第三方函数。

这种“直接猜”的办法，比得上货真价实的逻辑程序设计吗？毕竟，你的语言可能和 OCaml 一样，没有逻辑变量、合一或约束求解器。报告里——本页也一样——讲了几个逻辑程序设计的经典例子，全都用 OCaml 加上 Hansei 库实现。你可以用你的语言做逻辑程序设计。你需要的不过是 `fork(2)`，也就是某种可以克隆的线程，带有可回溯的（各个世界局部的）状态。

=== 版本

当前版本为 2012 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/StrangeLoop.pdf")[`StrangeLoop.pdf`]（167K） \
2012 年 9 月 25 日在美国密苏里州圣路易斯举行的 #emph[Strange Loop] 大会上所作报告的带注释幻灯片

Tim Menzies, David Owen and Julian Richardson: “The Strangest Thing About Software” \
IEEE Computer, January 2007, pp. 54-60. \
#link("http://menzies.us/pdf/07strange.pdf") \
摘要：“有时随机搜索有危险，应当避免。不过，软件分析一开始还是应当用随机方法，因为代价实在很低。等到随机方法行不通了，再转向较复杂的方法。” \
这篇文章令人信服地说明了猜是解决问题的一种办法。文中详述了两个例子，调度和有限模型检查。在这两个例子里，随机搜索竟比精巧的方法还快。作者认为这并非偶然。

#link("https://okmij.org/ftp/kakuritu/puzzle.ml")[`puzzle.ml`]（6K） \
报告开头那道谜题的代码

后文“‘可逆的’语法分析器组合子”一节 \
报告中的第二个例子

#link("https://okmij.org/ftp/kakuritu/type_inference.ml")[`type_inference.ml`]（10K） \
可逆的类型推断的代码，报告中的最后一个例子

== 没有逻辑变量？没有合一？

在流行的逻辑程序设计语言里，逻辑变量以及随之而来的合一如此引人注目，没有它们，逻辑程序设计似乎就不可想象。不用逻辑变量而用逻辑写程序的故事颇富戏剧性。理论一次次给人以希望，实践又一次次叫人失望。我们要说明，理论上的进展和 Hansei 实现上的改进固然都值得欢迎，可是#emph[就凭现成的] Hansei，已经能表达 Prolog 的惯用写法，而且#emph[保留]了其中的神韵。我们确实能用 Hansei 做地地道道的逻辑程序设计：声明关系，请系统找出它们的模型。

不用逻辑变量也能做逻辑程序设计，这本该是显而易见的。Prolog 的最小模型语义用不着逻辑变量，毕竟 Herbrand 基按定义就是一组#emph[基]原子。不动点构造（迭代直接后承算子）给出了求最小模型的算法，既用不着变量，也用不着合一。现实却给这番希望蒙上了阴影。不动点构造对于由确定子句组成的 Datalog 程序虽说行得通，但若 Herbrand 基是无穷的，而逻辑程序中又有否定和承诺选择，就很难施行了。

函数式逻辑程序设计中近来的两项理论结果，Antoy 与 Hanus（2006）和 Dios Castro 与 Lopez-Fraguas（2006），指出逻辑变量与规则重叠所引起的非确定性有同样的计算能力。主要思想是用逻辑变量取值域上的生成器来表示这个变量；变量多次出现，就让各处共享同一个生成器。这个想法直观上很明白：一个逻辑变量所代表的，确实是从合适的域中非确定性地选出的#emph[某个]项。两篇论文都推导出一种系统的变换，把有逻辑变量的程序变成没有逻辑变量的程序，而保持推导的集合不变。可惜，保持推导（归约）的#emph[集合]不变，是一种相当弱的程序等价概念。比如，它不计结果出现的次数，因而把只产出一个 0 的程序和产出无穷多个 0 的程序看作等价。做逻辑程序设计时，我们通常是要区分这样的程序的，毕竟我们看重的是能在有限时间内给出有限个答案的程序。两篇论文所用的理论框架还有一个缺点，就是没法对有限失败做推理。在这样的框架里，回答“NO”的逻辑程序和永远循环下去的程序是等价的。实际用起来，我们却觉得这两种程序大不相同。两篇论文既是为讲理论而写，关于共享和生成器的公平性也就只说了个大概。

知道了理论上可望做到什么、实际上又欠缺什么，我们决定继续走下去，看看在一门没有逻辑变量的语言里表达 Prolog 的惯用写法，究竟能走多远。在有充分的理论分析之前，看来只有做点实证性的个案研究了。本页记下我们的结果。结论多少有些出人意料：我们走得颇远。就凭现成的 Hansei，看来已经适合做逻辑程序设计了。

我们回到了 Herbrand 的做法：构造 Herbrand 域（所有基项的集合），再在其中探索，找出程序的一个模型（也就是让所声明的关系都成立的项元组）。为了构造这个域，我们把“逻辑变量”建模为各自取值域上的生成器。Hansei 是有类型的，这一点帮了大忙。“逻辑变量”的类型指定了它的取值域，因而也就指定了生成器。大多数逻辑程序的 Herbrand 域是无穷的，所以我们需要非严格求值。再者，逻辑变量可能出现多次，我们必须能使各处的生成器彼此关联。Hansei 虽然嵌入严格的 OCaml，却支持按需求值、共享结果的非确定性计算，即所谓 `letlazy` 计算。最后，搜索空间一般是无穷的，我们得有个系统的办法来探索它，免得在某个无穷的子区域里出不来。这里 Hansei 又提供了好几种搜索策略，包括采样和迭代加深。（下面的例子一律用后一种。）

Robinson 引入逻辑变量和合一，是为了把 Herbrand 的基归结证明“提升”起来，以免生成大量的基项。有了逻辑变量，基项的生成实际上可以拖到最后一刻，而且只须生成用得着的那一点。只算到需要的程度，也是惰性求值的目标。看来惰性求值可以弥补逻辑变量的缺失，使 Herbrand 最初的办法切实可行。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

Portoraro, Frederic: Automated Reasoning \
The Stanford Encyclopedia of Philosophy (Winter 2010 Edition), Edward N. Zalta (ed.) \
#link("http://plato.stanford.edu/archives/win2010/entries/reasoning-automated/") \
第 2.1 节“Resolution”描述了 Robinson 关于合一的想法。这个想法使 Herbrand 的做法切实可行。我们避开了合一，改用惰性求值代替逻辑变量来提高 Herbrand 最初的做法的效率。

John Alan Robinson: “Computational Logic: Memories of the Past and Challenges for the Future” \
Proceedings of the First International Conference on Computational Logic, LNAI 1861, pp. 1-24, 2000. \
John Alan Robinson 回忆 Herbrand、合一以及归结的发现。

Sergio Antoy and Michael Hanus: Overlapping rules and logic variables in Functional Logic Programs \
ICLP 2006.

J. de Dios Castro and F.J. Lopez-Fraguas: Elimination of Extra Variables in Functional Logic Programs \
Proc. V Jornadas sobre Programacion y Lenguajes (PROLE'06), pp. 121-135, 2006.

== append 关系

我们拿 `append` #emph[关系]这个经典例子来介绍怎样在 Hansei 中做逻辑程序设计。append 把三个表 `l1`、`l2`、`l3` 联系起来，`l3` 是把 `l1` 与 `l2` 拼接起来所得的表。自始至终，我们所取的表都是布尔值的表。我们把 Prolog 代码与 Hansei 代码对照起来，两边都交互式地、一步步地写下去。Prolog 和 OCaml 顶层的回答都缩进几格。

在 Prolog 中，append 关系是这样说的：

```prolog
append([],L,L).
append([H|T],L,[H|R]) :- append(T,L,R).
```

这就声明，空表是任何表的前缀，表是自身的后缀，在一个表的前缀的头上添一个元素，也就在这个表的头上添了这个元素。`append` 当然能把两个表拼接起来：

```prolog
?- append([t,t,t],[f,f],X).
     X = [t, t, t, f, f].
```

给头两个参数之一传一个自由的逻辑变量，我们就能拼接还没有完全确定下来的表：

```prolog
?- append([t,t,t],X,R).
     R = [t, t, t|X].
```

只看到一个结果，它代表以 `[t,t,t]` 为前缀的一切表。能把一个无穷集合表示得这样紧凑，实在是一大好处。可惜，这种表示不总是有，往往还是海市蜃楼。譬如，把自由变量传给 `append` 的第一个参数，Prolog 的回答就不一样了：

```prolog
?- append(X,[f,f],R).
     R = [f, f] ;
     R = [_G328, f, f] ;
     R = [_G328, _G334, f, f] ;
     R = [_G328, _G334, _G340, f, f] .
```

这下有无穷多个答案，要一直枚举下去。也许不那么容易看出，我们的 Prolog 代码并没有忠实地表达原来的问题：我们要联系起来的是#emph[布尔值]的表。最后两个答案描述的表，元素就不只是布尔值了。我们得加上这个限制，先定义类型谓词：

```prolog
bool(t).
bool(f).
boollist([]).
boollist([H|T]) :- bool(H), boollist(T).
```

再改写查询：

```prolog
?- append([t,t,t],X,R), boollist(X), boollist(R).
     R = [t, t, t] ;
     R = [t, t, t, t] ;
     R = [t, t, t, t, t] ;
     R = [t, t, t, t, t, t] ;
     R = [t, t, t, t, t, t, t, t, t] .

?- append(X,[f,f],R), boollist(X), boollist(R).
     R = [f, f] ;
     R = [t, f, f] ;
     R = [f, f, f] .
```

其实 `boollist(X)` 和 `boollist(R)` 二者有其一就够了。只要 `X` 是布尔值的表，`R` 就也是。可惜 Prolog 没有类型推断，既推断不出这个事实，也没法利用它。为稳妥起见，我们把两个谓词都加上了。那种紧凑地表示以 `[t, t, t]` 为前缀的表的办法不见了。更严重的是，Prolog 默认的深度优先搜索策略只给出了一半的答案。头三个 `t` 之后跟着 `f` 的表，我们永远也见不到。

我们换用 Hansei。在有类型的语言里，头一件事是写出类型——也就是问题的规格说明。我们先定义骨架带非确定性的布尔值表的类型 `blist`，再添上几个方便的构造子：

```ocaml
type bl = Nil | Cons of bool * blist
and blist = unit -> bl;;

let nil  : blist = fun () -> Nil;;
let cons : bool -> blist -> blist = fun h t () -> Cons (h,t);;
```

为了看结果，还得把这样的表转换为普通的、完全确定的表。

```ocaml
let rec list_of_blist bl = match bl () with
  | Nil        -> []
  | Cons (h,t) -> h:: list_of_blist t;;

    val list_of_blist : blist -> bool list = <fun>
```

现在我们来定义 `append`。看起来定义的是个函数，写法再平常不过，也同样是声明式的。

```ocaml
let rec append l1 l2 = match l1 () with
  | Nil        -> l2
  | Cons (h,t) -> cons h (fun () -> append t l2 ());;

    val append : blist -> blist -> blist = <fun>
```

试着把两个样例表拼起来：

```ocaml
let t3 = cons true (cons true (cons true nil));;
let f2 = cons false (cons false nil);;
append t3 f2;;
    - : blist = <fun>
```

结果却看不出什么名堂。记得我们用 Hansei 库构造的是个概率模型，构造好以后还得#emph[运行]它。运行模型就能确定与这个概率模型相容的可能世界的集合：模型的模型。模型在这些世界里的输出所成的集合就是答案集。要运行模型，得到答案以及它们的权重，Hansei 提供了好几种办法。我们用迭代加深：

```ocaml
val reify_part : int option -> (unit -> 'a) -> (Ptypes.prob * 'a) list
```

第一个参数是搜索深度的上界（`None` 表示无穷大）。

```ocaml
reify_part None (fun () -> list_of_blist (append t3 f2));;
    - : (Ptypes.prob * bool list) list = [(1., [true; true; true; false; false])]
```

运行第一个 append 模型，得到的结果和权重都与预期相符。照前面 Prolog 代码的次序，接下来要把一个表和一个未定的表拼起来。

未定的表用生成器来表示。因此，我们需要布尔值域和布尔值表的域上的生成器。生成器必须用 `letlazy`，把值的生成推迟到需要这个值的时候。值一经确定，就不再变了。

```ocaml
let a_boolean () = letlazy (fun () -> flip 0.5);;
    val a_boolean : unit -> unit -> bool = <fun>
let rec a_blist () = letlazy (fun () -> dist [(0.5, Nil); (0.5, Cons(flip 0.5, a_blist ()))]);;
    val a_blist : unit -> blist = <fun>
```

我们随手检查一下，看看都生成了些什么值：

```ocaml
reify_part (Some 5) (fun() -> list_of_blist (a_blist ()));;
    - : (Ptypes.prob * bool list) list =
      [(0.5,     []);
       (0.125,   [false]);
       (0.03125, [false; false]);
       (0.03125, [false; true]);
       (0.125,   [true]);
       (0.03125, [true; false]);
       (0.03125, [true; true])]
```

长度不同的表，概率也不同，换句话说，遇到它们的可能性不同。我们可以用累积起来的概率质量度量已经探索过的搜索空间，达到某个阈值就终止搜索。这让人想起 Rabin–Miller 素性检验一类的概率算法。

现在可以重现前面的 Prolog 代码了。我们把一个“自由”变量作为参数传给 `append`，得到一系列具有给定前缀或后缀的表。这回我们不会像在 Prolog 里那样困在搜索空间的一隅。以 `[true; true; true]` 为前缀的表，我们全都能生成。

```ocaml
reify_part (Some 5) (fun() ->
 let x = a_blist () in
 list_of_blist (append t3 x));;
    - : (Ptypes.prob * bool list) list =
     [(0.5,     [true; true; true]);
      (0.125,   [true; true; true; false]);
      (0.03125, [true; true; true; false; false]);
      (0.03125, [true; true; true; false; true]);
      (0.125,   [true; true; true; true]);
      (0.03125, [true; true; true; true; false]);
      (0.03125, [true; true; true; true; true])]

reify_part (Some 5) (fun() ->
 let x = a_blist () in
 list_of_blist (append x f2));;
    - : (Ptypes.prob * bool list) list =
     [(0.5,     [false; false]);
      (0.125,   [false; false; false]);
      (0.03125, [false; false; false; false]);
      (0.03125, [false; true; false; false]);
      (0.125,   [true; false; false]);
      (0.03125, [true; false; false; false]);
      (0.03125, [true; true; false; false])]
```

Prolog 的 `append` 之所以那么优雅，就在于它定义了三个表之间的一个关系。可以任意给出两个表，问另一个表取什么值能使关系成立。譬如，我们检查给定的表有没有给定的前缀，有就把它去掉：

```prolog
?- append([t,t],X,[t,t,t,f,f]).
    X = [t, f, f].
```

Hansei 也办得到，实际上就是把 `append` “倒过来运行”。我们先引入一个要拆开的样例表，再引入一个比较两个表的函数。它是个普通函数，并非内建的。

```ocaml
let t3f2 = append t3 f2;;

let rec bl_compare l1 l2 = match (l1 (), l2 ()) with
 | (Nil,Nil)  -> true
 | (Cons (h1,t1), Cons (h2,t2)) -> h1 = h2 && bl_compare t1 t2
 | _          -> false;;
    val bl_compare : blist -> blist -> bool = <fun>
```

去掉前缀的例子如下。用话来说，我们断言，存在一个布尔值的表 `x`，把它接在 `[true; true]` 后面就得到表 `t3f2`。我们请 Hansei 找出使这个断言成立的所有可能世界，报告 `x` 在这些世界里的值。

```ocaml
reify_part None (fun() ->
 let x = a_blist () in
 let r = append (cons true (cons true nil)) x in
 if not (bl_compare r t3f2) then fail ();
 list_of_blist x);;

    - : (Ptypes.prob * bool list) list = [(0.0078125, [true; false; false])]
```

搜索上界是 `None`，所以返回的这唯一一个结果是穷举整个搜索空间得来的。搜索空间确实是无穷的，但仍能高效地探索它，因为大多数可能世界都与断言不相容，可以整批排除，根本用不着生成它们。譬如，拿一个未定的表和空表比较，`bl_compare` 只须做一次选择就能返回结果。要知道一个表是不是空的，看一看有没有第一个 `Cons` 单元就行了。不必知道表里还可能有多少个元素。一般说来，若两个表不相等，查看它们有限长的前缀就能断定这一点。再者，只要 `bl_compare` 的一个参数长度固定（我们的例子就是这样，`t3f2` 是有 5 个元素的表），做有限次选择，比较就结束了。`bl_compare` 能处理只确定了一部分的表，这就把它和合一联系了起来：把 `[X|Y]` 和空表合一，不必实例化 `X` 或 `Y` 就会失败，实际上是一下子拿无穷多个具体的表做了比较。

同样，我们可以用 `append` 检查一个表有没有给定的后缀，有就把它去掉。还可以把给定的表用所有可能的方式拆开，返回它的前缀与后缀。若表有限，得到的答案也只有有限多个。在 Prolog 里是这样：

```prolog
?- append(X,Y,[t,t,t,f,f]).
    X = [],  Y = [t, t, t, f, f] ;
    X = [t], Y = [t, t, f, f] ;
    X = [t, t], Y = [t, f, f] ;
    X = [t, t, t], Y = [f, f] ;
    X = [t, t, t, f], Y = [f] ;
    X = [t, t, t, f, f], Y = [] ;
    false.
```

在 Hansei 里也差不多：

```ocaml
reify_part None (fun() ->
 let x = a_blist () in
 let y = a_blist () in
 let r = append x y in
 if not (bl_compare r t3f2) then fail ();
 (list_of_blist x, list_of_blist y));;

    - : (Ptypes.prob * (bool list * bool list)) list =
     [(0.000244140625, ([], [true; true; true; false; false]));
      (0.000244140625, ([true], [true; true; false; false]));
      (0.000244140625, ([true; true], [true; false; false]));
      (0.000244140625, ([true; true; true], [false; false]));
      (0.000244140625, ([true; true; true; false], [false]));
      (0.000244140625, ([true; true; true; false; false], []))]
```

Hansei 代码仍照前面示范过的写法，构造一个概率模型，返回由两个“随机”的表 `x` 和 `y` 组成的对，以所断言的证据——它们拼起来是 `t3f2`——为条件。上面的代码里，OCaml 变量 `x` 用了两次。它虽绑定到一个生成器，两处用到它时指的却是同一个生成出来的值。这要归功于 `a_blist` 定义里的 `letlazy`。

最后一个例子是 `last`，它把一个表和它的最后一个元素联系起来。请把 Prolog 代码

```prolog
last(E,L) :- append(_,[E],L).

?- last(E,[t,t,f]).
E = f ;
```

和 Hansei 代码对照着看：

```ocaml
let last bl =
 let x = a_blist () in
 let e = a_boolean () in
 if not (bl_compare (append x (cons (e ()) nil)) bl) then fail ();
 e;;
    val last : blist -> unit -> bool = <fun>

reify_part None (fun() -> last t3f2 ());;
    - : (Ptypes.prob * bool) list = [(0.0009765625, false)]
```

仍有些问题悬而未决。下面的代码不对搜索空间加任何限制就能给出结果：

```ocaml
reify_part None (fun () ->
 let x = a_blist () in
 let y = a_blist () in
 if not (bl_compare x t3f2) then fail ();
 if not (bl_compare x y) then fail ();
 list_of_blist y);;
    - : (Ptypes.prob * bool list) list = [(2.384185791015625e-07, [true; true; true; false; false])]
```

把代码稍微改动一下，先做 `(bl_compare x y)`，虽说结果一样，却得限制搜索深度才行。搜索空间再也没法高效地枚举了。能不能自动调整各个比较语句的次序，改进搜索呢？另一个开放问题是“出现检查”（occurs check）。Hansei 没有出现检查，因此又得限制搜索空间。这两个问题都不致命。按深度或按剩余的概率质量（实际上也就是有解却漏掉解的概率）限制搜索，总是办得到的，甚至是很自然的做法。不过，在没有变量的情形下，出现检查以及两个未绑定变量的合一，有没有明确的对应物呢？这个问题仍值得探究。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/logic_vars.ml")[`logic_vars.ml`]（13K） \
这个例子的完整源代码。

== 解日程安排问题

逻辑程序设计最显而易见的应用之一是安排日程。只须把约束说出来，请系统找出一个满足约束的可行日程，想想就颇为诱人。下一个用 Hansei 做逻辑程序设计的例子，是 Mikael More 提出的一道简单的日程安排题。我们的确只消列出约束（作为“证据”），请 Hansei 找出与这些证据相容的可能世界。题目如下：

#quote(block: true)[
  从星期一到星期三，每天的日程有如下安排：

  - 有一天我要买东西。
  - 有一天我要散步。
  - 有一天我要理发。
  - 有一天我要去超市。
  - 去超市的那天要买东西。
  - 散步的那天要理发。
  - 散步的前一天要去超市。
  - 星期二要散步。

  就这四件事而言，每天的日程有哪些可能的排法？
]

“有一天我要买东西”这句话，我们理解为“三天当中我只在一天买东西”。否则解就太多了：譬如，我可以每天把这些事全做一遍。

我们交互式地编写例子，装入 Hansei 库以后，把表达式送给 OCaml 解释器的顶层。下面的记录中，OCaml 顶层的回答缩进几格。

问题的要点是从所有可能的活动组成的集合中选出一个子集，作为某一天要做的事。换句话说，我们要从幂集采样。Hansei 本可以提供这样的采样函数。不过自己从头定义一个既容易，又能说明问题：

```ocaml
open ProbM;;
let powerset lst = List.fold_left (fun acc e -> if flip 0.5 then e::acc else acc) [] lst;;
    val powerset : 'a list -> 'a list = <fun>
```

用话来说，要从集合 `lst` 中选出一个子集，就对 `lst` 中的每个元素随机地、彼此独立地决定取还是不取。我们用 OCaml 的表来表示集合。为了随手检查一下采样过程，我们把 `powerset [1;2;3]` 的所有样本的概率表算出来：

```ocaml
exact_reify (fun () -> powerset [1;2;3]);;
    - : int list Ptypes.pV =
        [(0.125, Ptypes.V [3; 2; 1]);
         (0.125, Ptypes.V [3; 2]);
         (0.125, Ptypes.V [3; 1]);
         (0.125, Ptypes.V [3]);
         (0.125, Ptypes.V [2; 1]);
         (0.125, Ptypes.V [2]);
         (0.125, Ptypes.V [1]);
         (0.125, Ptypes.V [])]
```

果然，所有子集都在，概率相等。

我们再定义一个简单却有用的函数，它断言命题 `x` 在当前世界里成立：

```ocaml
let mustbe x = if not x then fail ();;
    val mustbe : bool -> unit = <fun>
```

现在可以给问题编码了。我们先定义一个数据类型，列举可能的活动：

```ocaml
type action = Shop | Walk | Barber | Supermarket;;
```

为了定义模型，我们采用最直截了当的“生成再检验”的办法，指定对活动采样的过程，列出约束。

```ocaml
let schedule_model () =
 let ndays = 3 in
```

我们来确定第 `d` 天要做的事的集合。这个集合是从所有可能的活动中随机选出来的。不过，再问一次第 `d` 天选了哪些活动，应该得到同样的答案。这样，`actions d` 就起了逻辑变量的作用：它的值起初未定，一经确定就不再变。我们用 Hansei 的 `memo` 设施来定义这样的记忆化随机函数。

```ocaml
let actions = memo (fun d -> powerset  [Shop; Walk; Barber; Supermarket]) in
```

命题 `action_on a d` 说的是第 `d` 天我做 `a` 这件事。命题 `only_on a d` 断言我#emph[只]在第 `d` 天做 `a` 这件事（别的日子都不做）：

```ocaml
let action_on a d = List.mem a (actions d) in
let only_on a d   = [d] = List.filter (action_on a) [0;1;2] in
```

现在来列出约束。譬如，下面头两行断言，有一天我买东西，别的日子一概不买。

```ocaml
let d = uniform ndays in
let _ = mustbe (only_on Shop d) in
let d = uniform ndays in
let _ = mustbe (only_on Walk d) in
let d = uniform ndays in
let _ = mustbe (only_on Barber d) in
let d = uniform ndays in
let _ = mustbe (only_on  Supermarket d) in

(* 去超市的那天要买东西。
   也就是说，有一天我既做 Shop 又做 Supermarket 这两件事
*)
let d = uniform ndays in
let _ = mustbe (action_on Supermarket d && action_on Shop d) in

let d = uniform ndays in
let _ = mustbe (action_on Walk d && action_on Barber d) in

(* 散步的前一天要去超市。 *)
let d = uniform ndays in
let _ = mustbe (action_on Walk d && d > 0 && action_on Supermarket (d-1)) in

(* 星期二要散步。 *)
let _ = mustbe (action_on Walk 1) in
```

最后，返回日程，即一个数组，列出每天的活动。这就是模型的输出。

```ocaml
Array.init ndays actions;;
   val schedule_model : unit -> action list array = <fun>
```

模型定义好了。现在来“解”它，看看有没有满足全部约束的日程。Hansei 几乎立刻就给出了回答。

```ocaml
exact_reify schedule_model;;
    - : action list array Ptypes.pV =
    [(1.11632658893461385e-07,  Ptypes.V [|[Supermarket; Shop]; [Barber; Walk]; []| ])]
```

满足约束的日程只有一个：星期一去超市、买东西，星期二散步、理发。Hansei 还算出了解的“概率”，由此可估计搜索空间的大小。模型里的每一套选择对应一个可能世界。许多可能世界与所列的约束和事实不相容，因而被排除了。所报告的 `1.11632658893461385e-07` 就是余下的可能世界的权重，这些世界满足全部约束。由于我们做的选择全都是均匀的，这个权重意味着，在 `1/1.11632658893461385e-07` = 8957952 个世界中才有这么一个世界。世界可以整批排除，所以 Hansei 用不着把它们全都生成出来。只要一个世界里有一个事实与证据相抵触，其余的事实就不必知道了，也就是说，不必再为它们做选择了。

=== 版本

当前版本为 2010 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/daily_schedule.ml")[`daily_schedule.ml`]（4K） \
这个例子的完整源代码。

== 斑马谜题

解逻辑谜题是逻辑程序设计最好的（照批评者的说法是唯一的）应用。“斑马”是一道典型的、古老而著名的逻辑谜题，有人说出自 Einstein 之手，也有人说出自 Lewis Carroll 之手。斑马谜题也是一个日程安排问题，要找出一个满足给定约束的安排，其中尤其有个“各不相同”的约束。在普通的逻辑程序设计中，`all_different` 说起来麻烦，求值起来又费事。约束逻辑程序设计系统（或子系统，如 SICStus）通常依赖外部的约束求解器，在那里，“各不相同”是内建的。就算没有“各不相同”这一条，这道谜题也很难解。照朴素的办法生成再检验，实在太慢，得动点脑筋才行。

用 Hansei 表述这个问题，写法直截了当，也是声明式的：就用朴素的生成再检验。这正是我们的用意，看看既不在问题的提法上动脑筋，又不精心调校，Hansei 应付得怎样。Hansei 应付得相当好。谜题中确定性的部分，用一门有数据结构和模式匹配的函数式语言（Hansei 的宿主语言 OCaml）表达起来比用 Prolog 自然，这帮了忙。我们只在用得着非确定性的时候才用它。还有一点也帮了大忙：“各不相同”这一约束，或者说，从所有排列中采样，原来可以在 Hansei 里高效地、惰性地实现。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("http://en.wikipedia.org/wiki/Zebra_Puzzle")

#link("https://okmij.org/ftp/kakuritu/zebra.ml")[`zebra.ml`]（6K） \
完整的带注释源代码，凡是要紧的代码行都加了说明。 \
Hansei 已经确定这道谜题只有一个解，权重为 `5e-12`。搜索空间果然不小。

#link("https://okmij.org/ftp/kakuritu/Hansei.html#all-different")[Lazy permutations and all-different constraint]（已收入本文集的《嵌入式概率领域专用语言 HANSEI：离散分布、重要性采样、嵌套推断》）

== “可逆的”语法分析器组合子

语法分析是逻辑程序设计的一项老应用，也是当初发明 Prolog 的动机。用 Prolog 写的文法，把字符串和它们的分析结果联系起来。它既能生成又能识别。给定一个字符串，可以求出它的各种分析；倒过来，也可以找出文法生成的所有字符串，或是具有某一特定分析结果的字符串。这些在 Hansei 里全都办得到。再者，Hansei 还让我们用普通的函数应用和复合，把基本分析器组合成文法，充分享受现代函数式语言的高阶函数、类型等好处。

Hansei 的语法分析器组合子库看起来很像著名的 Parsec，它的灵感正是来自 Parsec。诚然，Parsec 所需要的那种非确定性，在许多语言里都很容易模拟，Parsec 流传这么广，道理就在这里。然而 Hansei 还带来了一点新东西：Parsec 分析器不但能正着运行，分析给定的流，实际上还能倒着运行，生成流。

和往常一样，Hansei 的分析器消化的是字符流。字符不必一股脑儿全在内存里，可以按需读取。所以 `stream` 是个 thunk。分析器接受一个流，返回分析结果（语义动作的结果）和流的剩余部分：

```ocaml
type stream_v = Eof | Cons of char * stream
and stream = unit -> stream_v

type 'a parser = stream -> 'a * stream
```

有两个基本分析器。一个是 `pure`，

```ocaml
let pure : 'a -> 'a parser = fun x st -> (x,st)
```

它分析空串，返回传给它的参数作为分析结果。另一个是 `p_sat`：

```ocaml
let p_sat : (char -> bool) -> char parser = fun pred st ->
  match st () with
  | Cons (c,st) when pred c -> (c,st)
  | _                       -> fail ()
```

它检查流的当前元素是否满足给定的谓词，不满足就用 Hansei 的 `fail` 报告失败。其余分析器都用上面这两个写成，譬如分析单个字符的分析器：

```ocaml
let p_char : char -> char parser = fun c -> p_sat (fun x -> x = c)
```

组合子把分析器及其语义动作组合起来，表达文法的规则：

```ocaml
val (<*>)   : ('a -> 'b) parser -> 'a parser -> 'b parser
val (<$>)   : ('a -> 'b) -> 'a parser -> 'b parser
val ( *> )  : 'a parser -> 'b parser -> 'b parser
val ( <* )  : 'a parser -> 'b parser -> 'a parser

val p_fix   : ('a parser -> 'a parser) -> 'a parser
val many    : 'a parser -> 'a list parser
```

譬如，`(<*>)` 把两个分析器按先后次序组合起来。`(<$>)`、`( *> )`、`( <* )` 是语义动作有所不同的变种，看看类型就知道它们做什么。文法里可供选择的几条规则用选择组合子来表达：

```ocaml
let (<|>) : 'a parser -> 'a parser -> 'a parser = fun p1 p2 st ->
  uniformly [|p1;p2| ] st
let alt : 'a parser array -> 'a parser = fun pa st ->
  uniformly pa st
```

它们靠的是 Hansei 的非确定性选择操作符，从给定的一组分析器中选出一个来。

第一个例子是识别回文。既然我们构造的是识别器，语义动作就什么也不做，返回 unit。文法读起来很像 BNF：在只有两个字符的字母表上，回文或者是空串，或者是单个字符，或者是在一个回文的两头各添上同一个字符：

```ocaml
let pali = p_fix (fun pali ->
  alt [| empty;
         (fun _ -> ()) <$> p_char 'a';
         (fun _ -> ()) <$> p_char 'b';
         p_char 'a' *> pali <* p_char 'a';
         p_char 'b' *> pali <* p_char 'b' | ]
    )
```

要按文法分析一个字符串——也就是“正着运行分析器”——我们把字符串转换成流，应用分析器，检查流是否消耗殆尽：

```ocaml
let run_fwd : 'a parser -> string -> 'a Ptypes.pV = fun p s ->
  exact_reify (fun () ->
    let (v,s) = p (stream_of_string s) in
    if s () <> Eof then fail (); v)
```

要分析一个文件而非内存里的字符串，也同样可以。求值 `run_fwd pali "abaaba"` 就知道 `"abaaba"` 是回文。

更有意思的是，这同一个分析器实际上可以倒着运行，告诉我们它能分析哪些字符串，一个不漏。

```ocaml
let run_bwd : int option -> 'a parser -> (unit -> stream) -> ('a * string) Ptypes.pV
    = fun n p stm -> Inference.explore n (reify0 (fun () ->
        let st = stm () in
        let (v,st') = p st in
        if st' () <> Eof then fail ();
        (v,string_of_stream st)))
```

这样的字符串可能有无穷多个，所以我们得限制搜索，用 `run_bwd` 的第一个参数指定推断深度的上限（`None` 表示不加限制）。譬如，要看看几个回文，可以求值：

```ocaml
run_bwd (Some 10) pali (fun () -> stream_over [|'a';'b'| ])
```

要让分析器实际上倒着运行，只须给它一个随机的流去分析。函数 `stream_over` 生成给定字母表上的#emph[所有]流，有无穷多个。分析器把这组流过滤一遍，留下来的就是它报告的能分析的流。

下一个例子找出所有由 5 个字母组成的回文。我们添上谓词 `stream_len st 5`，若流中元素的数目不是 5，它就失败：

```ocaml
run_bwd None pali (fun () ->
  let st = stream_over [|'a';'b'| ] in
  stream_len st 5; st)
```

代码确实生成了由 5 个字母组成的全部八个回文（概率相等），却叫人颇为困惑。搜索没有加任何限制，`stream_over` 又产生无穷多个流，可搜索竟然终止了。既然 `stream_len` 排除长度不是 5 的一切流，按说我们应该陷入窘境，不停地生成越来越长的流，再把它们一一排除。然而并没有。

来看看 `stream_len` 的代码，回想一下流的类型：

```ocaml
type stream_v = Eof | Cons of char * stream
and  stream   = unit -> stream_v

let rec stream_len st n = match (st (),n) with
  | (Eof,0)                    -> ()
  | (Cons (_,t),n) when n > 0  -> stream_len t (n-1)
  | _                          -> fail ()
```

流里的字符确实不必同时全在内存里。可以按需读取，等到表示流的 thunk 被强制求值时再读。`stream_len` 的代码里，这个需求写作 `st ()`。流一经求值，就取来一个新字符，外加一个表示流的尾部的 thunk。显然，`stream_len st 5` 至多对 6 个 thunk 求值。若第 6 个 thunk 给出一个 `Cons`，函数就失败，再也不往下看。流的剩余部分始终用不着，因而始终不会为它做选择。

`run_bwd` 还有一个谜。看前面列出的代码，标识符 `st` 用了三次，仿佛每次指的都是同一串字符。然而 `st` 是个 thunk，按需选出一串字符。在一处（例如 `stream_len` 里面）用 `st ()` 对 thunk 求值，并不能保证在另一处求值 `st ()` 就会做出一模一样的选择。共享一个做选择的过程，不等于共享所做的选择。为此，流生成器 `stream_over` 使了个小花招：

```ocaml
val letlazy : (unit -> 'a) -> (unit -> 'a)

let stream_over : char array -> stream = fun ca ->
  let rec loop () =
    if flip 0.5 then Cons (uniformly ca, letlazy loop)
                else Eof
  in letlazy loop
```

函数 `letlazy` 从类型上看像恒等函数，它接受一个 thunk，返回一个 thunk。对 `letlazy thunk` 返回的 thunk 反复求值，每次做出的都是同一个选择。这种非确定性的惰性需要一等内存，也就是说，每个可能世界都得有自己的一份内存。Hansei 实现的正是这个。在函数式逻辑程序设计里，这叫“调用时选择”（call-time choice）。在量子力学里，这叫“波函数坍缩”。观察系统以前，譬如，在看一眼掷出的硬币以前，结果确实可以有好几种。一旦看了一眼硬币，以后再怎么看，看到的都是同一个值。

源代码里还给了另一个可逆语法分析的例子：分析一个算术表达式并计算它的值。这文法看起来和几乎每本编译器构造的书上给出的一样：

```ocaml
let digit = (fun c -> Char.code c - Char.code '0') <$> p_sat (fun x -> x >= '0' && x <= '9')

let num = (List.fold_left (fun acc d -> d + acc * 10) 0) <$> many1 digit

let rec expression st =
  ( ((fun t1 op t2 -> op t1 t2) <$> term <*> plus_minus <*> expression)
    <|> term
  ) st
and term st =
  ( ((fun t1 op t2 -> op t1 t2) <$> factor <*> prod_div <*> term)
    <|> factor
  ) st
and factor st =
  ( (p_char '(' *> expression <* p_char ')')
    <|> num
  ) st
```

代码既演示了怎样分析一个字符串，也演示了怎样得到所有合法的算术表达式，或是所有求值为 5 的表达式。

语法分析器组合子库表明，可逆分析器在 Hansei 里和在 Prolog 里一样做得出来。Prolog 是一门单独的语言，Hansei 却只是个 OCaml 库。这个组合子库把惰性原则的好处显露无遗：把选择推迟到最后一刻，巴望那一刻永远不会到来。我们已经看到，这条原则怎样把无穷搜索变成了有限搜索。#emph[慢着点，反倒快了无穷多倍。]

=== 版本

当前版本为 2012 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/parsec.ml")[`parsec.ml`]（16K） \
用 Hansei 写成的组合子库，以及按两个样例文法（回文和整数表达式）做解析和反解析的代码

前面“惰性地猜！让程序猜，而且要猜得好”一节 \
这个语法分析器组合子库是报告的主要例子，报告里有详细的讨论。

后文“最长匹配、承诺选择与嵌套推断”一节

== 最长匹配、承诺选择与嵌套推断

Kleene 星号是正则表达式固有的操作符，在 EBNF 和其他文法形式系统中也很常用。同样常见的还有加在 Kleene 星号上的所谓“最长匹配”（maximal munch）限制，强求在所有可能的匹配中取最长的那一个。我们先回想一下最长匹配为什么这样流行，再来说明它给既要正着运行又要倒着运行的分析器出了多大的难题。正着运行是按文法分析给定的流，倒着运行则是生成文法的语言，即它所识别的一切流。最长匹配截去了那些匹配较短的选择，减少了非确定性，因而使正着运行快了起来。坏处在于，倒着运行分析器时，截去了选择就意味着漏掉了解，生成的语言就（很）不完全。Hansei 消除了这个坏处。用 Hansei 语法分析器组合子库构造的分析器支持最长匹配，#emph[又]能实际倒着运行，一个不漏地生成整个语言。出人意料的是，所需要的特性，特别是嵌套推断，Hansei 原来就已经有了。

什么是最长匹配？它怎么会寻常到连提都很少有人提的地步？程序设计语言的规格说明里，老一套的写法是把标识符的语法定义为一个字母后跟一串字母和数字。写成扩展 BNF，就是

```text
identifier ::= letter letter_or_digit*
```

其中 `*`，也就是 Kleene 星号，表示 `letter_or_digit` 重复零次或多次。因此，在程序片段 `var1 + var2` 里，`var1` 和 `var2` 是标识符。为什么不是 `v`、`va` 和 `var` 呢？按上面的文法，标识符的每个非空前缀也都是标识符。为了既避免这样的结论，又不必把文法弄复杂，我们默认采用最长匹配规则：`letter_or_digit*` 表示由字母和数字组成的#emph[最长的序列]。没有最长匹配，我们就得写成

```text
identifier ::= letter letter_or_digit* [look-ahead: not letter_or_digit]
```

这样写不但别扭，得有向前看的记法，而且效率低得多。若 `*` 仅仅表示出现零次或多次，那么输入为 `"var1 "` 时，`letter_or_digit*` 将匹配空串、`"a"`、`"ar"` 和 `"ar1"`。只有最后一个匹配才能把标识符分析成功，认出 `var1`。最长匹配把无关的选择截掉了。它实在太好用了，描述文法时很少有人把它明说出来。

可是最长匹配几乎毁掉了语法分析的可逆性，也就是让分析器正着运行（当分析器或识别器用）、倒着运行（当语言生成器用）的本领。我们用 Prolog 来说明这个问题。Prolog 里的识别器是两个流（字符表）`S` 和 `Srem` 之间的关系，其中 `Srem` 是 `S` 的后缀。照函数式语言的说法，识别器认出 `S` 中的一个前缀，把流的剩余部分作为 `Srem` 返回。下面是识别字符 `'a'` 的识别器：

```prolog
charA([a|Srem],Srem).
```

Kleene 星号组合子（通常叫作 `many`）接受一个识别器作为参数，把它重复零次或多次。不用最长匹配时，写出来是这样：

```prolog
many0(P,S,S).
many0(P,S,Rest) :- call(P,S,Srem), many0(P,Srem,Rest).
```

这样，`many0(charA,S,R)` 就会识别或生成 `S` 的一个前缀，由零个或多个 `'a'` 字符组成。有了第一条子句，`many0(P,S,R)` 总能识别空串。下面是在样例输入流 `[a,a,b]` 中识别 `a*`：

```prolog
?- many0(charA,[a,a,b],R).
R = [a, a, b] ;
R = [a, b] ;
R = [b]
```

再来生成 `a*` 的语言：

```prolog
?- many0(charA,S,[]).
S = [] ;
S = [a] ;
S = [a, a] ;
S = [a, a, a] ;
S = [a, a, a, a] ; ...
```

要实现最长匹配，`many` 就应该一直调用传进来的分析器，直到它不再成功为止。我们得有个办法知道分析器是成是败。为了按目标的成败分支，Prolog 提供了软截断（soft-cut）。回想一下，若 `P` 至少成功一次，软截断 `P *-> Q; R` 就等价于合取 `P, Q`。这时软截断便#emph[认定]这个选择，彻底丢弃 `R`。只有 `P` 一上来就失败了，才会对 `R` 求值。有了软截断，我们可以写出采用最长匹配的 `many`：

```prolog
many(P,S,Rest) :- call(P,S,Srem) *-> many(P,Srem,Rest) ; S = Rest.
```

这回#emph[只有]在分析器 `P` 失败时才会识别空串（即 `S = Rest`）。在样例输入中识别 `a*`，

```prolog
?- many(charA,[a,a,b],R).
R = [b].
```

效率就高多了。只有一个选择，取最长的一串 `a`。然而，试图生成语言 `a*`，

```prolog
?- many(charA,S,[]).
 <loops>
```

却会陷入死循环。让作参数的识别器 `charA` 去生成，它总会成功。因此，`many` 里的递归永远也不会终止。倒着运行时，识别器撇开其余所有选择，力图生成最长的一串 `a`——也就是无穷串。空串明明属于语言 `a*`，我们却连空串也生成不出来。

一见到 `many` 的定义里出现软截断，我们本来就该警觉了。毕竟，软截断里含有否定，检测出失败而后继续下去，靠的就是否定。事实上，否定可以用软截断来表达：`not(P) :- P *-> fail; true.`

Hansei 的语法分析器组合子库也提供 `many`。和 Prolog 里的那个不同，它不再逼着我们在高效的语法分析与生成之间取舍。Hansei 的 `many` 遵守最长匹配，#emph[又]能生成整个语言，一个不漏。在 Hansei 里可以两全其美。讲解实现之前，先看几个有代表性的例子。

#table(
  columns: (auto, 1fr, auto, auto),
  align: (left, left, center, center),
  [], [*分析器*], [*流*], [*结果*],
  [1], [`many (p_char 'a')`], [`aaaa`], [唯一],
  [2], [`many (p_char 'a') <*> p_char 'b'`], [`b`], [唯一],
  [3], [`many (p_char 'a') <* p_char 'a'`], [`aaa`], [分析失败],
  [4], [`many (p_char 'a') <*> many (p_char 'a')`#footnote[译注　原文此处多了一个右括号，已删去。]], [`aaa`], [唯一],
  [5], [`many ((p_char 'a') <|> (p_char 'b'))`], [`ababb`], [唯一],
  [6], [`many ((many1 (p_char 'a')) <|> (many1 (p_char 'b')))`], [`aaabab`], [唯一],
  [7], [`many ((p_char 'a' <* p_char 'a') <|> p_char 'a') <* p_char 'a'`], [`aaa`], [分析失败],
  [8], [`many (p_char 'a')`], [随机流], [`""` `"a"` `"aa"` …],
)

例 5 至例 7 中，作参数的分析器都带有选择，例 7 的选择甚至有重叠。组合子 `many`（确切地说，是定义为 `many1 p = p <* many p` 的 `many1`）还可以嵌套。例 3 中，`a*a` 认不出 `"aaa"`，因为 `a*` 把整个流一口吞了下去，没给分析最后那个 `a` 的分析器留下任何东西。这正是最长匹配应有的行为。例 7 分析失败也是同一个道理。顺带说一句，这个例子表明，采用最长匹配时，

```text
NOT (many (p1 <|> p2) >= many p1 <|> many p2)
```

这里 `>=` 应理解为语言的包含关系。`many` 不用最长匹配时，这个不等式倒是成立的（想想对于非负的 `a`、`b` 和 `n`，有 `(a+b)^n >= a^n + b^n`#footnote[译注　这里的 `n` 应取正整数，`n = 0` 时不等式不成立。]）。最后一个例子生成了 `a*` 的整个语言，包括空串。也就是说，`many p` 有如下性质：

```text
many p (s1 | s2) = many p s1 | many p s2
```

其中 `|` 表示非确定性选择。

要在 Hansei 中实现最长匹配，我们需要类似软截断的东西，要能检测出失败而后继续下去。Hansei 恰有合用的工具，`reify0` 和 `reflect`：

```ocaml
type 'a vc = V of 'a                          (* 叶子 *)
           | C of (unit -> 'a pV)             (* 尚未展开的分支 *)
and  'a pV = (prob * 'a vc) list

val reify0 : (unit -> 'a) -> 'a pV
val reflect : 'a pV -> 'a
```

原语 `reify0` 把一个概率计算转换成一棵惰性的选择树 `'a pV`，树的节点里装的是已经找到的解 `V of 'a` 或尚未探索的分支。原语 `reflect` 是 `reify0` 的逆，它把一棵选择树变成一个会做出那些选择的概率程序。`reify0` 是 Hansei 的基本原语。概率推断的实现，就是先把程序（生成模型）具体化为一棵选择树，再用种种办法去探索这棵树。譬如，遍历整棵树就对应于精确推断。

软截断也可以用对选择树的一次遍历来实现，即下面的 `first_success`。它探索各个分支，寻找第一片 `V` 叶子，返回探索所得的树。若始终找不到一片 `V` 叶子，所得的树就可能是空的。这样，软截断就不过是

```ocaml
val first_success : 'a pV -> 'a pV

let soft_cut : (unit -> 'a) -> ('a -> 'w) -> (unit -> 'w) -> 'w =
  fun p q r ->
    match first_success (reify0 p) with
    | [] -> r ()
    | t  -> q (reflect t)
```

像在 Prolog 里那样，我们用软截断来写 `many`：

```ocaml
let many : 'a parser -> 'a list parser = fun p ->
  let rec self st =
    soft_cut (fun () -> p st)           (* 检查分析器是否成功 *)
             (fun (v,st) ->             (* 继续用 p 分析 *)
               let (vs,st) = self st in
               (v::vs,st))
             (fun () -> ([],st))        (* 分析器彻底失败 *)
  in self
```

第二个问题是怎样在“倒着”运行分析器时不漏掉解。和 Prolog 不同，Hansei 的分析器是函数，不是关系。它们接受一个流，试着识别它的前缀，成功了就返回流的剩余部分。它们没法倒着运行。不过，我们可以生成所有的流，把它们送给分析器，返回那些从头到尾都能分析的流。这样就达到了同样的目的——生成所有能分析的流。由于可能的流一般有无穷多个，我们得惰性地、按需生成它们。为了保证完全性——不漏掉任何解——分析器应当有如下性质：

```text
many p (s1 | s2) = many p s1 | many p s2
```

出人意料的是，`many p` 已经满足这条性质了。诀窍在于流的惰性，以及 Hansei 对嵌套推断的支持。原语 `reify0` 可以出现在概率程序里。换句话说，概率模型本身可以对一个内层模型做推断。要把这件事做对，我们当初得保证

```ocaml
let x = letlazy (s1 | s2) in reify0(fun () -> model x)
===
let x = letlazy s1 in reify0(fun () -> model x) |
let x = letlazy s2 in reify0(fun () -> model x)
```

其中 `model` 里用到了 `x` 的值。也就是说，`reify0` 应当只把内层程序所做的选择具体化，外层的选择则让它们照常生效。流生成器必须是惰性的，因而具有 `letlazy (s1 | s2)` 的形式。把嵌套推断的性质同 `many` 的代码对照一下就会发现，不用我们做任何事，`many p (s1 | s2)` 的那条关键性质就已经满足了。我们的 `many` 恰好有我们想要的语义。

总之，标准的逻辑程序设计动不动就逼我们作取舍，一头是效率和表达力，另一头是完全性。否定和承诺选择使逻辑程序容易写，在某些模式下还运行得更快。可惜另一些模式（通俗地说，就是“倒着”运行）却变得不好用，甚至根本不能用了。Kleene 星号是这种取舍的绝好例子。最长匹配简化了文法，使语法分析很高效，却使我们无法用这套文法生成相应的语言。函数式逻辑程序设计系统可以免去这番取舍。实现得当的封装搜索（在 Hansei 里就是嵌套推断）让我们能区分分析器的选择和流的选择，只截去前者。也许有些出人意料，单凭非确定性的流必须是惰性的这一要求，这个区别就自然而然地出来了。这样，带最长匹配的 Kleene 星号让我们既能做语法分析，又能生成整个语言。在 Hansei 里，我们可以两全其美。

=== 版本

当前版本为 2012 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/kakuritu/parsec.ml")[`parsec.ml`]（16K） \
组合子库的 Hansei 代码。代码中有几个 `many` 的单元测试。此外，算术表达式文法也靠 `many` 来分析整数字面量。

前面“‘可逆的’语法分析器组合子”一节

#link("https://okmij.org/ftp/Computation/monads.html#LogicT")[LogicT - backtracking monad transformer with fair operations and pruning]（已收入本文集的《Haskell 等语言中的单子》） \
对承诺选择有详尽的讨论。
