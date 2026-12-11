#import "../common.typ": *
#import "figures/ch05.typ" as figs

#let kw(body) = strong(body)
#let cm(body) = text(fill: luma(35%), style: "italic")[▷ #body]

= 第 5 章　SSA 重建 <ssa-ch5>

#authors[S. Hack]

有些优化会为同一个 SSA 值插入额外的定值，从而破坏 SSA 形式的单赋值性质。常见的例子是#it[活跃范围拆分#ix("207/2")]，它会插入复制操作，或在寄存器分配期间插入溢出与重新加载代码。另一些优化，例如循环展开或跳转线程化（jump threading），可能会复制代码，既增加了变量的定值，#it[又]修改了程序的控制流。我们先看两个例子，再介绍正确修复 SSA 的算法。

第一个例子如 #fig-ref("5.1") 所示。在 (a) 中，溢出遍决定把变量 $x_0$ 的活跃范围在右侧基本块内的一部分溢出，于是插入一条存储指令和一条加载指令，得到 (b) 中的代码，图中用对内存位置 $X$ 的赋值来表示。加载指令现在成了 $x_0$ 的第二个定值，违反了 SSA 形式，必须像 (c) 那样重建 SSA。这个例子表明，维持 SSA 还涉及放置新的 $phi.alt$ 函数。

#ssa-fig("5.1", [溢出的副作用：增加了第二个定值。], figs.fig-5-1)

许多优化都会这样修改程序。维持 SSA 既要插入额外的 $phi.alt$ 函数，又要把变量的使用正确地改接到新的定值上，所以往往是这些优化中较为复杂、也较易出错的部分之一。

这类变换的另一个例子是第 20 章讨论的#it[路径复制]。GCC、LLVM 等几个流行的编译器都实现了路径复制#ix("250/0")的某种变体，例如#it[跳转线程化#ix("192/0")]。

== 5.1　一般考虑

本章讨论两个算法。第一个改编自基于支配边界的经典算法。第二个从变量的使用出发搜索定值，并按需在适当位置放置 $phi.alt$ 函数。与第一个算法不同，第二个算法一般不一定构造出最小 SSA 形式；但是，CFG 被修改时，它无需更新内部数据结构。

我们考虑如下情景：程序表示为控制流图（CFG），且处于具有支配性质的 SSA 形式。为简单起见，假定程序中的每条指令只写一个变量。像上面的例子那样，某个优化或变换为一个已有的 SSA 变量插入了额外的定值，破坏了 SSA。原变量连同这些额外的定值，可以看成一个非 SSA 变量，它有多个定值和多个使用。下面用 $v$ 表示这样一个非 SSA 变量。

为 $v$ 重建 SSA 时，我们先为 $v$ 的每个定值创建新变量，以建立单赋值性质。剩下的工作是为 $v$ 的每个使用找到合适的定值，并与之关联。在算法中，$v."defs"$ 表示所有定值 $v$ 的指令的集合。变量的一个使用是一个二元组，由一个程序点（一条指令）和一个整数组成，后者表示该变量是这条指令的第几个操作数。

本章介绍的两个算法共用同一个驱动例程，见#alg-ref("5.1")。首先，扫描 $v$ 的所有定值，为每个基本块 $b$ 建立列表 $b."defs"$，收入该块中为 $v."defs"$ 里某个变量定值的所有指令。这个列表最好按块内指令的调度顺序从后往前排列，使最后的定值排在列表之首。

然后，遍历变量 $v$ 的所有使用，把它们与恰当的定值关联起来。如果有预先算好的使用-定值链，就可以直接利用；否则就扫描 $v$ 原来的 SSA 定值的支配子树中的所有指令。对于每个使用，必须区分它是否位于 $phi.alt$ 函数中。如果是，那么该使用发生在某个前驱块的末尾，具体是哪个前驱，由变量在 $phi.alt$ 实参列表中的位置决定。这时，我们从该前驱块的末尾开始查找到达定值。如果不是，就从后往前扫描该使用所在块的指令，直到遇到第一个位于该使用之前的定值（第 14 行）。如果没有这样的定值，就必须另找一个从外部到达这个块的定值。

查找到达定值用到两个函数：FindDefFromTop 从块的开头查起，FindDefFromBottom 从块的末尾查起。FindDefFromBottom 实际上只是返回块中的最后一个定值；如果块中没有定值，就调用 FindDefFromTop。

本章的两种 SSA 修复方法，区别在于函数 FindDefFromTop 的实现，下面两节分别介绍。

#ssa-alg("5.1", [SSA 重建驱动例程], algo(numbered: true,
  (0, [*输入：*$v$，一个破坏了 SSA 性质的变量], "-"),
  (0, [#kw[foreach] $d in v."defs"$ #kw[do]]),
  (1, [创建新变量 $v'$]),
  (1, [在 $d$ 中把 $v$ 的定值改写为 $v'$]),
  (1, [$b <- d."block"$]),
  (1, [把 $d$ 插入 $b."defs"$]),
  (0, [#kw[foreach] $v$ 的使用 $("inst", "index")$ #kw[do]]),
  (1, [#kw[if] $"inst"$ 是 $phi.alt$ 函数 #kw[then]]),
  (2, [$b <- "inst"."block"."pred"("index")$]),
  (2, [$d <- "FindDefFromBottom"(v, b)$]),
  (1, [#kw[else]]),
  (2, [$d <- bot$]),
  (2, [$b <- "inst"."block"$]),
  (2, [#kw[foreach] $l in b."defs"$，从下往上 #kw[do]]),
  (3, [#kw[if] 在 $b$ 中 $l$ 位于 $"inst"$ 之前 #kw[then]]),
  (4, [$d <- l$]),
  (4, [#kw[break]]),
  (2, [#kw[if] $d = bot$ #kw[then] #h(1fr) #cm[未找到局部定值，到前驱中查找]]),
  (3, [$d <- "FindDefFromTop"(v, b)$]),
  (1, [$v' <-$ 由 $d$ 定值的 $v$ 的版本]),
  (1, [在 $"inst"$ 中把 $v$ 的使用改写为 $v'$]),
))

#ssa-proc([过程 FindDefFromBottom$(v, b)$], algo(numbered: true,
  (0, [#kw[if] $b."defs" != emptyset$ #kw[then]]),
  (1, [#kw[return] $b."defs"$ 中最后的指令]),
  (0, [#kw[else]]),
  (1, [#kw[return] $"FindDefFromTop"(v, b)$]),
))

== 5.2　基于支配边界的重建

这个算法的原理与第 3 章所述 Cytron 等人的经典 SSA 构造算法相同。我们首先计算 $v$ 的迭代支配边界（$"DF"^+$）。它是必须放置 $phi.alt$ 函数的块集合的一个可靠近似：其中可能多出一些块，放在那里的 $phi.alt$ 函数是死的。然后，为每个使用 $u$ 查找相应的到达定值。搜索从 $u$ 所在的块 $b$ 开始。如果 $b$ 在 $v$ 的 $"DF"^+$ 中，就需要在它的入口处放置一个 $phi.alt$ 函数。这个 $phi.alt$ 函数成为 $v$ 的一个新定值，必须插入 $v."defs"$ 和 $b."defs"$ 中。至于新建的 $phi.alt$ 函数的各个操作数，则在 $b$ 的各前驱上递归调用 FindDefFromBottom，查出它们的到达定值。由于在查找各实参之前，$phi.alt$ 函数已经插入#ix("162/1") $b."defs"$，因此不会发生无穷递归（否则就可能发生，例如在有循环回边时）。

如果该块不在 $"DF"^+$ 中，搜索就转到该块的直接支配节点继续。这是因为在 SSA 中，变量的每个使用都必须受其定值支配。#footnote[$phi.alt$ 函数操作数的定值必须支配相应的前驱块。] 因此，该块所有前驱的到达定值都相同，从而也就是该块直接支配节点的到达定值。

#ssa-proc([过程 FindDefFromTop$(v, b)$], algo(numbered: true,
  (0, [#cm[基于支配边界的 SSA 重建]], "-"),
  (0, [#kw[if] $b in "DF"^+(v."defs")$ #kw[then]]),
  (1, [$v' <-$ 新变量]),
  (1, [$d <-$ $b$ 中新的 $phi.alt$ 函数：$v' <- phi.alt(dots)$]),
  (1, [把 $d$ 追加到 $b."defs"$]),
  (1, [#kw[foreach] $p in b."preds"$ #kw[do]]),
  (2, [$o <- "FindDefFromBottom"(v, p)$]),
  (2, [$v' <-$ 由 $o$ 定值的 $v$ 的版本]),
  (2, [把 $d$ 的相应操作数置为 $v'$]),
  (0, [#kw[else]]),
  (1, [$d <- "FindDefFromBottom"(v, b."idom")$ #h(1fr) #cm[在直接支配节点中查找]]),
  (0, [#kw[return] $d$]),
))

== 5.3　基于搜索的重建

第二个算法改编自一个从抽象语法树构造 SSA 的算法，但它在控制流图上同样很好用。与上一节的算法相比，它的主要优点是既不需要支配信息，也不需要支配边界，因此很适合用于会改变控制流图的变换。缺点是重建过程中可能需要访问更多的块。基本思想是：从每个使用出发，搜索相应的定值，边搜索边插入 $phi.alt$ 函数，同时缓存在各基本块开头处活跃的 SSA 变量。与上一节一样，下面只考虑单个变量 $v$ 的重建。如果有多个变量需要重建，可以对每个变量分别施行该算法。

==== 无环 CFG 上的搜索

算法在 CFG 中进行后向深度优先搜索，收集 $v$ 在每个块处的到达定值，并把在块开头活跃的 SSA 变量记录在该块的“beg”字段#footnote[译注：这个字段在下面的过程 FindDefFromTop 中写作 top。]中。如果 CFG 是无环图（DAG），由于我们沿边的反方向进行后序遍历，处理一个块之前就已经访问过它的所有前驱。于是，到达块 $b$ 的所有定值都是已知的：如果定值多于一个，就需要在 $b$ 中放置一个 $phi.alt$ 函数，否则不需要。

==== 一般 CFG 上的搜索

如果 CFG 中有循环，那么对某些块来说，必须先决定是否放置 $phi.alt$ 函数，而此时还无法算出它们的全部到达定值。在循环中，为块 $b$ 递归地计算到达定值，最终会回到 $b$ 本身。为了避免无穷递归，遍历中进入一个块时，我们先创建一个不带实参的 $phi.alt$ 函数“pending\_$phi.alt$”。这就为 $v$ 创建了一个新定值 $v_phi.alt$，它就是在该块开头活跃的变量。

遍历完 CFG 的其余部分、回到 $b$ 时，我们查看每个前驱的到达定值，决定是否必须在 $b$ 中放置 $phi.alt$ 函数。这些到达定值可以是 $v_phi.alt$ 本身（CFG 中存在不含 $v$ 的定值的循环），也可以是 $v$ 的其他定值。如果这样的其他定值只有一个，比如 $w$，那么 pending\_$phi.alt$ 就不必要，可以删去，转而向下传播 $w$ 而不是 $v_phi.alt$。请注意，这时需要把所有引用 pending\_$phi.alt$ 的使用“改写”为 $w$。否则，就保留 pending\_$phi.alt$，并用这些到达定值填上它缺失的操作数。在这个版本的 FindDefFromTop 中，这项检查由函数 Phi-Necessary 完成。

#ssa-proc([过程 FindDefFromTop$(b)$], algo(numbered: true,
  (0, [#cm[基于搜索的 SSA 重建]], "-"),
  (0, [*输入：*$b$，一个基本块], "-"),
  (0, [#kw[if] $b."top" != bot$ #kw[then]]),
  (1, [#kw[return] $b."top"$]),
  (0, [$"pending_"phi.alt <-$ $b$ 中新的 $phi.alt$ 函数]),
  (0, [$v_phi.alt <-$ $"pending_"phi.alt$ 的结果]),
  (0, [$b."top" <- v_phi.alt$]),
  (0, [$"reaching_defs" <- []$]),
  (0, [#kw[foreach] $p in b."preds"$ #kw[do]]),
  (1, [$"reaching_defs" <- "reaching_defs" union "FindDefFromBottom"(v, p)$]),
  (0, [$v_"def" <- "Phi-Necessary"(v_phi.alt, "reaching_defs")$]),
  (0, [#kw[if] $v_"def" = v_phi.alt$ #kw[then]]),
  (1, [把 $"pending_"phi.alt$ 的实参置为 $"reaching_defs"$]),
  (0, [#kw[else]]),
  (1, [把 $"pending_"phi.alt$ 的所有使用重新连到 $v_"def"$]),
  (1, [删除 $"pending_"phi.alt$]),
  (1, [$b."top" <- v_"def"$]),
  (0, [#kw[return] $v_"def"$]),
))

#ssa-proc([过程 Phi-Necessary$(v_phi.alt, "reaching_defs")$], algo(numbered: true,
  (0, [#cm[检查集合 reaching\_defs 中的定值是否使 pending\_$phi.alt$ 成为必要。当该集合是 ${v_phi.alt, "other"}$ 的子集时即是如此#footnote[译注：原文如此；按算法的逻辑，应是“不是 ${v_phi.alt, "other"}$ 的子集”时 pending\_$phi.alt$ 才必要。]]], "-"),
  (0, [*输入：*$v_phi.alt$，由 $"pending_"phi.alt$ 定值的变量], "-"),
  (0, [*输入：*$"reaching_defs"$，变量列表], "-"),
  (0, [*输出：*如果 $"pending_"phi.alt$ 是必要的，返回 $v_phi.alt$；否则返回应改用的变量], "-"),
  (0, [$"other" <- bot$]),
  (0, [#kw[foreach] $v' in "reaching_defs"$ #kw[do]]),
  (1, [#kw[if] $v' = v_phi.alt$ #kw[then] #kw[continue]]),
  (1, [#kw[if] $"other" = bot$ #kw[then]]),
  (2, [$"other" <- v'$]),
  (1, [#kw[else if] $v' != "other"$ #kw[then]]),
  (2, [#kw[return] $v_phi.alt$]),
  (0, [#cm[如果 reaching\_defs 只含 pending\_$phi.alt$，这一断言就会被违反，而这是不可能发生的]], "-"),
  (0, [#kw[assert] $("other" != bot)$]),
  (0, [#kw[return] $"other"$]),
))

==== 删除更多不必要的 $phi.alt$ 函数

在含有循环的程序中，FindDefFromTop 调用 Phi-Necessary 所做的局部优化，未必能删除所有不必要的 $phi.alt$ 函数。循环中就可能出现这种情况：其他 $phi.alt$ 函数被优化掉之后，某些 $phi.alt$ 函数也随之变得不必要。请看 #fig-ref("5.2") 中的例子。我们从块 $E$ 出发查找 $x$ 的定值。如果 FindDefFromTop 考察各个块的顺序不利，例如 $E, D, C, B, A, D, C$，那么有些不必要的 $phi.alt$ 函数就无法由 Phi-Necessary 删除，如 #fig-ref("5.2", sub: "b") 所示。块 $C$ 中的 $phi.alt$ 函数可以用 Phi-Necessary 的局部准则消除，但块 $B$ 中的 $phi.alt$ 函数却留了下来，因为 FindDefFromTop 所做的深度优先搜索不会第二次访问块 $B$。为了删除余下的 $phi.alt$ 函数，可以对所有已放置的 $phi.alt$ 函数反复施行该局部准则，直到达到不动点。对于可约的控制流，这样放置的 $phi.alt$ 函数数目最少。#fig-ref("5.3") 中经典的 $(*)$ 图说明，不可约时这一点并不成立。这与 3.3.1 节讨论的规则类似。#ix("162/2")

#ssa-fig("5.2", [删除不必要的 $phi.alt$ 函数。], figs.fig-5-2)

#ssa-fig("5.3", [不可约的 $(*)$ 图。], figs.fig-5-3)

== 5.4　延伸阅读

本章介绍的算法与破坏 SSA 的是何种变换无关，可以当作黑盒使用：对每个 SSA 被破坏的变量，调用一个恢复 SSA 的例程即可。两个算法都要遍历一个 SSA 变量的所有使用，为它们找到合适的定值，所以都依赖于已算好的定值-使用链；不过，它们在前提条件和运行时行为上有所不同：

第一个算法（Choi 等人 #cite-ref(70)）与 Cytron 等人的经典 SSA 构造算法 #cite-ref(94) 一样，基于迭代支配边界。如果优化同时会改变控制流，就需要重新计算迭代支配边界，所以它不太适合这类优化。另一方面，借助迭代支配边界，算法只需沿支配树向上扫描，就能快速找到到达定值。此外，还可以设想用增量算法来构造支配树 #cite-ref(246, 274) 和支配边界 #cite-ref(275)，以适应控制流的变化。不过目前还没有人这样做过，也没有实践经验的报告。

第二个算法基于 Braun 等人的算法 #cite-ref(50)，后者扩展了 Click 在其学位论文 #cite-ref(79) 中描述的、从抽象语法树构造 SSA 的算法。它不依赖于迭代支配边界或支配树之类的额外分析信息，没有什么需要重新计算，因此很适合会改变 CFG 的变换。另一方面，它通过在 CFG 中进行深度优先搜索来查找到达定值，可能会慢一些。

两种方法构造的都是#it[剪枝] SSA，即不会添加死 $phi.alt$ 函数。第一种方法产生最小 SSA，理由与 Cytron 等人 #cite-ref(94) 给出的完全相同。第二种方法只对可约 CFG#ix("288/2") 保证产生最小 SSA。这一点源于对函数 Phi-Necessary 的反复施行：该函数实现了 Aycock 和 Horspool #cite-ref(18) 提出的两条化简规则，而他们证明了在可约图上反复施行这两条规则可以得到最小#ix("222/1") SSA。这两条局部规则可以推广为一条非局部规则，它必须找出这样的强连通 $phi.alt$ 分量：其中的 $phi.alt$ 函数全都引用同一个外部变量。这样的非局部检查在不可约的情况下也能消除不必要的 $phi.alt$ 函数 #cite-ref(50)。#ix("282/1")
