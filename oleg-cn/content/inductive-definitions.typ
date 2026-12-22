#import "../common.typ": *

= 逻辑框架与逻辑程序设计中的归纳证明 <oleg-inductive-definitions>

#note[原文：#link("https://okmij.org/ftp/formalizations/inductive-definitions.html")[Inductive proofs in logical frameworks and logic programming]，作者最后更新于 2010 年 6 月 7 日。]

我们借一个简单的例子，对比在逻辑框架、逻辑程序和函数式逻辑程序中做归纳证明的风格。我们着重讲逻辑程序设计中的假设推理，即在#emph[局部假设]之下求解目标。在 Prolog 中做假设推理，需要利用 Prolog 的元调用（meta-call）机制，构造一个元循环解释器。

- 引言
- Twelf 中的镜像对合性证明
- 本征变量：是变量还是常量？
- ENKITEI-Prolog：带归纳定义的自然演绎的交互式证明系统

== 引言

逻辑框架（LF）和逻辑程序设计都把逻辑公式看作程序，把证明搜索看作计算。LF 的实现 Twelf 就建立在一个逻辑程序设计系统之上。LF 和逻辑程序设计都能用来做归纳证明，不过两者证明的风格不同。Twelf 中的归纳证明是构造性地表达的，即表达为一个产生证明对象的计算。要验证这个计算是全的——覆盖了所有情形，而且会终止——需要做元理论推理。逻辑程序中的归纳证明则是声明式地表达的，依靠内置的证明搜索，不需要检查终止性。归纳证明的关键在于假设推理，即在局部假设之下求解目标。含有蕴涵的公式不是 Horn 子句目标，因而超出了纯粹基于 Horn 子句的逻辑程序设计系统的范围。Prolog 和 Kanren 确实（各自）有在局部假设下求解目标的手段。我们描述并对比这些机制。

贯穿全文的例子是一个简单的归纳证明：二叉树上的镜像操作是对合（involution），也就是说，它是自己的逆。形式地说（用 Haskell 记法，它和数学记法相当接近），我们定义二叉树的归纳数据类型

```haskell
         data Btree a = Leaf a | Node (Btree a) (Btree a) deriving Show
```

以及求树的镜像的操作，做法是递归地交换左右分支：

```haskell
         mirror :: Btree a -> Btree a
         mirror (Leaf x)     = Leaf x
         mirror (Node t1 t2) = Node (mirror t2) (mirror t1)
```

下面是一棵示例二叉树，以及对它施用镜像操作一次和两次的结果：

```haskell
         -- 一棵示例二叉树
         btree1 = Node
                   (Node (Leaf 0) (Leaf 1))
                   (Leaf 2)

         btree1'  = mirror btree1
         -- Node (Leaf 2) (Node (Leaf 1) (Leaf 0))
         btree1'' = mirror btree1'
         -- 与 btree1 相同
```

我们看到，施用两次 mirror 就得到原来的树。这正是我们想要证明的一般结论：

/ 定理: `mirror . mirror == id` \
  或者说：`mirror` 是自己的逆。

== Twelf 中的镜像对合性证明

Twelf 是 LF 的一个实现，特别适合证明如下形式的“任意—存在”（forall-exists）公式：

```
         forall X. exists Y. prop (X,Y).
```

许多定理都可以这样陈述，例如素数有无穷多个这一定理：

```
         forall X:prime. exists Y:prime. Y > X.
```

这样一个公式的构造性证明是一个计算过程：给定任意的 `X`，它都能在有限时间内产生使 `prop(X,Y)` 成立的 `Y`。就素数的无穷性而言，Euclid 就提出过这样一个过程。

为了表述镜像对合定理，我们先定义二叉树类型，它有两个构造子 `leaf` 和 `node`。

```
         btree: type.
         leaf: nat -> btree.
         node: btree -> btree -> btree.
```

然后定义镜像操作。它写成一个二元关系，把一棵树与它的镜像联系起来。不过，模式（mode）声明使 `mirror` 成了一个函数：mirror 关系的第一个参数是输入，第二个参数是输出。

```
         mirror: btree -> btree -> type.
         %mode mirror +B1 -B2.
         mr-l: mirror (leaf N) (leaf N).
         mr-b: mirror (node B1 B2) (node B2' B1')
               <- mirror B1 B1'
               <- mirror B2 B2'.
         %worlds () (mirror _ _).
         %total {B1} (mirror B1 _).
```

标签 `mr-l` 和 `mr-b` 给 `mirror` 函数的两个子句命名。我们还把这两个标签看作类型为 `mirror B1 B2` 的证明对象的两个构造子，这样的证明对象见证了 `B2` 是 `B1` 的镜像。我们断言 `mirror` 是二叉树上的全函数；Twelf 表示同意。

现在陈述主定理：`mirror` 是自己的逆。定理写成一个任意—存在公式：

```
         mirror-inv-thm: mirror B B' -> mirror B' B -> type.
         %mode mirror-inv-thm +P1 -P2.
```

（变量 `B` 和 `B'` 隐式地受全称量化。）完整写出来，公式是

```
         forall B:btree, B':btree, P1:mirror B B'. exists P2:mirror B' B. true.
```

用话来说：对任意二叉树 `B` 和 `B'`，只要 `B'` 是 `B` 的镜像，就存在 `B` 是 `B'` 的镜像的证明。

这个公式的构造性证明写成一个计算过程：它由 `mirror B B'` 的证明算出 `mirror B' B` 的证明。换句话说，要证明以 `mirror-inv-thm` 的类型陈述的对合定理，我们得说明如何构造类型 `mirror-inv-thm` 的居留项（inhabitant）：

```
         -: mirror-inv-thm mr-l mr-l.
         -: mirror-inv-thm (mr-b P1L P1R) (mr-b P2R P2L)
            <- mirror-inv-thm P1L P2L
            <- mirror-inv-thm P1R P2R.
         %worlds () (mirror-inv-thm _ _).
         %total {P1} (mirror-inv-thm P1 _).
```

Twelf 对这两个子句做类型检查，验证这两种情形若能终止，确实由 `mirror B B'` 的证明产生出 `mirror B' B` 的证明。为了完成证明，我们在最后一行断言再没有别的情形，而且计算总会终止。Twelf 接受了这个全性断言，从而验证了证明。整个证明显得这么简单，是因为复杂的部分——用结构归纳法验证终止性——由 Twelf 的元理论引擎完成了。

=== 版本

当前版本为 1.2，2010 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/formalizations/mirror.elf")[`mirror.elf`]（3K） \
带注释的 Twelf 代码

== ENKITEI-Prolog：带归纳定义的自然演绎的交互式证明系统

我们介绍交互式证明系统 Enkitei-Prolog，它给经典自然演绎（NK）加上了定义，包括归纳定义。对于归纳定义，系统能导出归纳原理并加以运用。我们用镜像对合定理的证明来说明 Enkitei。Enkitei 的证明与 Twelf 的证明有几点不同：处理定义的方式不同，它操作的是带显式假设的判断，而且它是交互式的。Enkitei 构建自然演绎的推导，证明全称量化公式时既用内涵的办法，也用外延的办法。Enkitei 能处理任何一阶公式，并不限于任意—存在公式。

Enkitei 是交互式系统：它显示当前的判断，让用户输入各种策略（tactic）来施用演绎步骤。一个策略可以证明当前目标，可以产生一个新目标，也可以把当前目标拆成几个子目标。没有目标剩下时，证明就完成了。

Enkitei 虽然是用 Prolog 写的，却不能直接用 Prolog 来证明判断。毕竟，Enkitei 处理的是任意的一阶逻辑公式，并不局限于 Horn 子句。总的说来，Enkitei 得解决下面这些问题：

- 把定义纳入 NK；
- 把全局环境——Prolog 的事实与子句数据库——与判断的局部假设结合起来；
- 选择“合适的”本征变量；
- 识别归纳定义并引入归纳假设。

源代码里（很长的）注释解释了所有这些问题是如何解决的。我们大量依靠 Prolog 的元调用设施。不妨把 Enkitei 看作一个大大扩展了的、可单步执行的 Prolog 元循环解释器。代码中有许多测试和例子，包括 Pierce 的 Software Foundations 课程中的归纳证明。

第一个例子证明零是加法的右单位元。我们载入（consult）下面的 Prolog 程序，定义自然数和加法关系。

```prolog
         nat(z).
         nat(s(N)) :- nat(N).

         plus(z,N,N).
         plus(s(N),M,s(R)) :- plus(N,M,R).
```

下面是证明过程的记录。用户的输入在提示符 `Command >` 之后。

```
         ?- main( forall(N, nat(N) -> plus(N,z,N)) ).

         eigenvars: []
         ================
         forall(_G2202, (nat(_G2202)->plus(_G2202, z, _G2202)))

         Command >intros.  % 尽可能地施用引入规则。

         nat(_G2238)
         eigenvars: [_G2238]
         ================
         plus(_G2238, z, _G2238)

         Command >induction.

         eigenvars: [z]
         ================
         plus(z, z, z)

         plus(_G2489, z, _G2489)
         nat(_G2489)
         eigenvars: [s(_G2489)]
         ================
         plus(s(_G2489), z, s(_G2489))

         Command >simpl. % 请 Prolog 证明判断 1 中的目标。证明成功。

         plus(_G2489, z, _G2489)
         nat(_G2489)
         eigenvars: [s(_G2489)]
         ================
         plus(s(_G2489), z, s(_G2489))

         Command >constructor.  % 在目标中展开 plus 的定义。

         plus(_G2489, z, _G2489)
         nat(_G2489)
         eigenvars: [s(_G2489)]
         ================
         plus(_G2489, z, _G2489)

         Command >assumption. % 在假设中寻找这个目标，从而证明它。
         QED
```

为了证明镜像定理，我们输入下面的 Prolog 程序，定义二叉树、镜像关系和定理。

```prolog
         btree(leaf(_)).
         btree(node(X,Y)) :- btree(X), btree(Y).

         mirror(leaf(X),leaf(X)).
         mirror(node(X,Y),node(Y1,X1)) :- mirror(X,X1), mirror(Y,Y1).

         % 定理：mirror 是对合
         thm(BT) :- mirror(BT,BT1), mirror(BT1,BT).
```

下面是证明过程的节略记录。

```
         ?- main( forall(B, btree(B) -> thm(B)) ).

         Command >intros.

         btree(_G2236)
         eigenvars: [_G2236]
         ================
         thm(_G2236)

         Command >induction.

         eigenvars: [leaf(_G2557)]
         ================
         thm(leaf(_G2557))

         thm(_G2523)
         thm(_G2528)
         btree(_G2523)
         btree(_G2528)
         eigenvars: [node(_G2523, _G2528)]
         ================
         thm(node(_G2523, _G2528))

         Command >simpl.  % 请 Prolog 求解第一个目标，从而证明这个判断。
         Command >destruct. move(3). destruct. % 在假设中展开 thm。

         mirror(_G2806, _G2807)
         mirror(_G2807, _G2806)
         mirror(_G2818, _G2819)
         mirror(_G2819, _G2818)
         btree(_G2818)
         btree(_G2806)
         eigenvars: [_G2807, _G2819, node(_G2818, _G2806)]
         ================
         thm(node(_G2818, _G2806))

         Command >constructor. intros. constructor. intros. % 展开 thm。

         mirror(_G2806, _G2807)
         mirror(_G2807, _G2806)
         mirror(_G2818, _G2819)
         mirror(_G2819, _G2818)
         btree(_G2818)
         btree(_G2806)
         eigenvars: [_G2807, _G2819, node(_G2818, _G2806)]
         ================
         mirror(_G2818, _G3106)

         mirror(_G2806, _G2807)
         mirror(_G2807, _G2806)
         mirror(_G2818, _G2819)
         mirror(_G2819, _G2818)
         btree(_G2818)
         btree(_G2806)
         eigenvars: [_G2807, _G2819, node(_G2818, _G2806)]
         ================
         mirror(_G2806, _G3105)

         mirror(_G2806, _G2807)
         mirror(_G2807, _G2806)
         mirror(_G2818, _G2819)
         mirror(_G2819, _G2818)
         btree(_G2818)
         btree(_G2806)
         eigenvars: [_G2807, _G2819, node(_G2818, _G2806)]
         ================
         mirror(node(_G3105, _G3106), node(_G2818, _G2806))

         Command >assumption.  assumption. % 证明前两个判断。

         mirror(e99, e96)
         mirror(e96, e99)
         mirror(e98, e97)
         mirror(e97, e98)
         btree(e98)
         btree(e99)
         eigenvars: [e96, e97, node(e98, e99)]
         ================
         mirror(node(e96, e97), node(e98, e99))

         Command >constructor. intros. assumption. assumption. % 证明其余部分。
         QED
```

=== 版本

当前版本为 1.1，2010 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/formalizations/enkitei.prl")[`enkitei.prl`]（27K） \
完整的 Prolog 代码，注释详尽，附有解释、测试和例子。已在 SWI-Prolog 5.8.3 版下测试过。

Benjamin C. Pierce et al. Software Foundations. Course Notes, 2009. \
#link("http://www.seas.upenn.edu/~cis500/current/sf/html/")[\< http://www.seas.upenn.edu/~cis500/current/sf/html/ \>]

The Coq Team: Coq Reference Manual, v8.1 \
#link("http://coq.inria.fr/V8.1/refman/Reference-Manual002")[\< http://coq.inria.fr/V8.1/refman/Reference-Manual002 \>] \
特别是： \
第 4 章：Calculus of Inductive Constructions \
第 8 章：Tactics

Frederic Portoraro: Automated Reasoning \
The Stanford Encyclopedia of Philosophy (Winter 2008 Edition), Edward N. Zalta (ed.). \
#link("http://plato.stanford.edu/archives/win2008/entries/reasoning-automated/")[\< http://plato.stanford.edu/archives/win2008/entries/reasoning-automated/ \>]

== 本征变量：是变量还是常量？

在相继式演算和自然演绎演算中，要证明全称量化公式 `forall X. g`，我们引入一个新鲜常量 `c`（此前在证明中没有用过），然后设法证明把 `X` 换成 `c` 后的公式 `g`。这样一个新鲜#emph[常量]叫作“本征变量”（eigen-variable）。

讲演绎演算的大多数文献（比如《斯坦福哲学百科全书》中的“Automated reasoning”词条）对本征变量都没有多说什么，让读者去琢磨：为什么给常量起了个本征#emph[变量]的名字？

Miller 和 Tiu 在 LICS 2003 上的论文是难得的文献，它讲到把本征变量当作变量来用，也就是用来标记代换的位置。Miller 和 Tiu 指出，虽然 Gentzen 在构造证明时从不对本征变量做代换（所以本征变量确实是常量），但他在元理论中变换证明时（比如为了消去切）确实对本征变量做了代换。Miller 和 Tiu 讨论了确实把本征变量当作变量的扩展相继式演算，并提出了一种相继式演算，协调了本征变量作为常量和作为变量这两种处理。

本文用一个简单的例子来说明本征变量的常量—变量二重性。我们用的是带等词的经典自然演绎（NK），而不是直觉主义相继式演算。不过关键在于，我们的演算和 Miller 与 Tiu 的演算一样，支持定义。本征变量作为变量的一面，正是在运用定义时显现出来的。诚然，我们可以始终“经典地”对待本征变量，在构造证明时一直把它们当作常量。事实上，我们就从这样一个经典的推导开始。然后我们给出这样构造出来的证明的简化版，去掉对等词公理和单射性公理的使用。我们用一条推理规则取代这些公理，这条规则可以把本征变量当作变量，在把定义运用于假设时对它们做代换。借助合一，新的推理规则用起来格外容易。简化后的演算是 Enkitei 的 Prolog 实现的基础，Enkitei 是一个带等词和定义的自然演绎证明系统。

我们关心的是经典自然演绎的证明，也就是为判断

```
         hs |- g
```

找出推导，其中 `g` 是一个公式，`hs` 是一个可能为空的公式（假设）集合。公式 `g` 是任意的一阶公式；`&` 表示合取，`|` 表示析取。

我们输入下面的定义：

```prolog
         nat(0).
         nat(X) :- pos(X).
         pos(s(X)) :- nat(X).
```

其中 `0` 和 `s` 是函数符号（元数分别为零和一），`nat` 和 `pos` 是元数为一的谓词字母。`X` 是模式变量。（这些定义其实是归纳定义；不过这里我们不关心归纳。）

我们可以把这些定义看作公理

```
         forall U. nat(U) <-> U = 0 | pos(U)
         forall U. pos(U) <-> exists V. U = s(V) & nat(V)
```

我们还假定下面这些关于项的等词公理（单射性）

```
         forall X Y. s(X) = s(Y) -> X = Y
         forall X. not (s(X) = 0)
```

以及等词的标准引入规则和消去规则：

等词引入：对任何项 `t1`，

```
         [] |- t1 = t1
```

等词消去：对任何项 `t1`、`t2` 和公式 `g`，由判断

```
         [] |- t1 = t2
         [] |- g
```

可以推出 `[] |- g{t1/t2}`，其中 `g{t1/t2}` 是把 `g` 中 `t1` 的每次出现都换成 `t2` 而得到的公式。

贯穿下文的例子是用前面给出的 `nat` 和 `pos` 的定义证明定理 `forall X. nat(s(X)) -> pos(s(X))`。我们先演示一个“经典的”推导，只用标准的（因而也是乏味的）步骤，并且确实把定义当作（论域）公理。这样可以表明我们没有耍什么花招；更主要的是，我们会由此想到怎样抄近路，省掉最繁琐的步骤。

我们的目标是推导出判断

```
         [] |- forall X. nat(s(X)) -> pos(s(X))
```

借助 NK 的全称引入规则，我们把目标转换成

```
         [] |- nat(s(c)) -> pos(s(c))
```

其中 `c` 是一个新鲜常量，即元数为 0 的函数符号——本征变量。施用 NK 的蕴涵引入规则之后，目标判断变成

```
         nat(s(c)) |- pos(s(c))
```

`pos` 的公理（把 `U` 实例化为 `s(c)` 之后）让我们得出

```
         exists V. s(c) = s(V) & nat(V) |- pos(s(c))
```

只要能证明

```
         nat(s(c)) |- exists V. s(c) = s(V) & nat(V).
```

就可以用切规则证明我们的目标判断。我们就来证明后一个判断。把 `V` 实例化为 `c`，目标就转换成

```
         nat(s(c)) |- s(c) = s(c) & nat(c)
```

公式 `s(c)=s(c)` 由自反性成立，我们只需证明

```
         nat(s(c)) |- nat(c)
```

我们可以试着像刚才使用 `pos` 公理那样使用 `nat` 公理，改写判断的结论。不难看出这无济于事。我们得改写判断的假设。

`nat` 公理在把 `U` 实例化为 `s(c)` 之后，让我们得出

```
         nat(s(c)) |- s(c) = 0 | pos(s(c))
```

只要能证明

```
         (s(c) = 0 | pos(s(c))) |- nat(c)
```

就可以再次运用切规则，推出想要的判断。于是我们需要证明两个判断：

```
         s(c) = 0  |- nat(c)
         pos(s(c)) |- nat(c)
```

第一个由矛盾得到（根据公理 `not(s(c)=0))`）。对于后一个，我们把公理 `pos` 运用于假设（就像刚才运用 `nat` 那样），得到要证明的判断：

```
         exists V. s(c) = s(V) & nat(V) |- nat(c)
```

或者在存在消去之后：

```
         s(c) = s(d) & nat(d) |- nat(c)
```

其中 `d` 是另一个本征变量。运用单射性得到

```
         c = d & nat(d) |- nat(c)
```

这可以用等词消去规则推导出来。证毕。

真够乱的，不是吗？我们来设法推广并简化这些推导步骤。假设有如下定义

```prolog
         p(0).
         p(X) :- q(X).
```

其中 `p` 和 `q` 是某两个谓词。这个定义可以写成公理的形式

```
         forall U. p(U) <-> U = 0 | q(U)
```

假设我们要证明判断 `hs |- p(c)`（其中 `c` 是常量；它也可以是任意的项）。按照上面那些乏味的步骤，我们把判断转换成

```
         hs |- (c = 0 | q(c)).
```

然后选择以 `hs |- q(c)` 继续证明搜索。其实，只要把 `p(c)` 与 `p` 的定义在原来的子句形式下的头部合一，就能直接得到后一个判断。这并不奇怪：这个“直接”的步骤不过是归结（resolution）。我们要强调，在这一步中，`c` 被当作常量，不受代换的影响。

再看另一个判断：`hs, p(c) |- g`，其中 `g` 是某个公式。按乏味的步骤使用 `p` 的公理形式的定义，就得到两个要证明的新判断

```
         c=0  |- g
         q(c) |- g
```

第一个判断在施用等词消去规则之后变成 `[] |- g{c/0}`。同样，只要把 `p(c)` 与 `p` 原来定义的两个子句分别合一，就能一步得到这两个判断。如果不止一个子句能合一，我们就得到不止一个要证明的判断。如果一个子句也不能合一，我们就由矛盾得到了证明。关键在于，在这一步中，`c` 被当作#emph[变量]，它现在受代换的影响了。

总结一下：把定义运用于判断的结论时，在合一中把本征变量当作常量；把定义运用于判断的假设时，把本征变量当作变量，让它参与合一和代换。

有了运用定义的这两条新规则，我们就可以抛开等词公理。换句话说，等词成了#emph[可定义的]：

```prolog
         eq(X,X).
```

例如，我们可以证明这样定义的等词是传递的。目标

```
         [] |- forall X Y Z. (eq(X,Y) & eq(Y,Z)) -> eq(X,Z)
```

经过一系列引入之后变成

```
         eq(c,d), eq(d,e) |- eq(c,e)
```

其中 `c`、`d` 和 `e` 是本征变量。我们把 `eq` 的定义运用于假设，把本征变量 `c` 和 `d` 等同起来，得到

```
         eq(c,e) |- eq(c,e)
```

这就是公理。Enkitei 的 Prolog 代码中还有许多运用定义的例子。

经典地说，本征变量是常量，在构造证明时不得对其做代换。然而，等词消去规则确实容许替换任意的项，这些项不一定是变量。这一事实让我们可以设计等词公理的一种替代：依靠合一，在处理判断的假设时把本征变量当作普通变量。这条替代的推理规则在运用定义时尤其有用。

=== 参考文献

Frederic Portoraro: Automated Reasoning \
The Stanford Encyclopedia of Philosophy (Winter 2008 Edition), Edward N. Zalta (ed.). \
#link("http://plato.stanford.edu/archives/win2008/entries/reasoning-automated/")[\< http://plato.stanford.edu/archives/win2008/entries/reasoning-automated/ \>]

Dale Miller and Alwen Tiu: A proof theory for generic judgments. An extended abstract. \
Proceedings of LICS 2003, Phokion Kolaitis, ed. Ottawa, July 2003, pp. 118-127.
