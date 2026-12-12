#import "figures/rules.typ": added, derivation, elided, grammar, infer, rule-figure, section

#import "figures/drawing.typ": fit
#import "figures/reductions.typ"

#let pareq = math.class("relation", box(context if target() == "html" [⇚⇛] else [⇚#h(-0.62em)⇛]))

= 第 30 章　高阶多态 <tapl-30>

第 29 章说明了如何在简单类型 λ 演算 $lambda_(->)$ 中加入类型算子，自然的下一步便是将它们与本书讨论过的其他类型特性结合起来。本章将类型算子与 System F 的多态结合，得到著名的 System $F_omega$（Girard，1972）。第 31 章再为其加入子类型，得到 System $F^omega_(<:)$，这正是第 32 章最后一个关于纯函数式对象的案例研究所用的背景框架。#footnote[本章示例采用带有记录、布尔值和存在类型（图 30-2）的 $F_omega$ 项（图 30-1）。配套的 OCaml 实现为 `fullomega`。§30.5 提到的依赖类型没有配套实现。]

$F_omega$ 的定义只是直接组合了 $lambda_omega$ 与 System F 的特性。不过，证明它的基本性质（尤其是保持性与进展性）比此前大多数系统都要费力一些，因为如今类型检查需要在类型层次上进行求值。这些证明正是本章的主要任务。

== 30.1　定义 <tapl-30-1>

System $F_omega$ 将第 23 章的 System F 与第 29 章的 $lambda_omega$ 结合，在绑定类型变量的位置（即类型抽象和量词中）加上 kinding 标注 $X "::" K$。图 30-1 给出了仅含全称量词（不含存在量词）的系统的形式定义。尽管与前面各系统的差异很小，我们仍将规则完整列出，以便在 §30.3 的证明中随时查阅。

我们约定将 $∀ X "::" ast . T$ 简写为 $∀ X . T$，将 $\{ ∃ X "::" ast , T \}$ 简写为 $\{ ∃ X , T \}$，如此一来，System F 的项便可直接读作 $F_omega$ 的项。类似地，将第 24 章存在类型定义中的绑定由 $X$ 推广为 $X "::" K$，即得其高阶变体；图 30-2 汇总了这一扩展。#footnote[译注：原书图中 T-Pack 漏查见证类型的 kind，这里补出 $Γ ⊢ U "::" K_1$。否则，若 $X$ 未在 $T_2$ 中出现，即使 $U$ 的 kind 不符，前两项检查也会通过。]

#rule-figure("30-1", [高阶多态 λ 演算（$F_omega$）], [$->$ #added[$forall$] #added[$arrow.r.double$]], basis: [扩展 $lambda_omega$（图 29-1）与 System F（图 23-1）], breakable: true)[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T.t$, [抽象]), ($t thin t$, [应用]), ($lambda X#added[$"::" K$]. t$, [类型抽象]), ($t thin [T]$, [类型应用]),)),
  ($v$, [值：], (($lambda x : T.t$, [抽象值]), ($lambda X#added[$"::" K$]. t$, [类型抽象值]),)),
  ($T$, [类型：], (($X$, [类型变量]), ($T -> T$, [函数类型]), ($forall X#added[$"::" K$]. T$, [全称类型]), ($lambda X "::" K.T$, [算子抽象]), ($T thin T$, [算子应用]),)),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]), ($Gamma, X "::" K$, [类型变量绑定]),)),
  ($K$, [kind：], (($*$, [proper type 的 kind]), ($K => K$, [类型算子的 kind]),)),
)
#section[求值][$t --> t'$]
$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad ("E-App1") $
$ frac(t_2 --> t'_2, v_1 thin t_2 --> v_1 thin t'_2) quad ("E-App2") $
$ ( lambda x : T_(11).t_(12)) thin v_2 --> [x |-> v_2]t_(12) quad ("E-AppAbs") $
$ frac(t_1 --> t'_1, t_1 thin [T_2] --> t'_1 thin [T_2]) quad ("E-TApp") $
$ (lambda X#added[$"::" K_(11)$]. t_(12)) thin [T_2] --> [X |-> T_2]t_(12) quad ("E-TappTabs") $
#section[kinding][$Gamma tack T "::" K$]
$ frac(X "::" K in Gamma, Gamma tack X "::" K) quad ("K-TVar") $
$ frac(Gamma"," X "::" K_1 tack T_2 "::" K_2, Gamma tack lambda X "::" K_1.T_2 "::" K_1 => K_2) quad ("K-Abs") $
$ frac(Gamma tack T_1 "::" K_(11) => K_(12) quad Gamma tack T_2 "::" K_(11), Gamma tack T_1 thin T_2 "::" K_(12)) quad ("K-App") $
$ frac(Gamma tack T_1 "::" * quad Gamma tack T_2 "::" *, Gamma tack T_1 -> T_2 "::" *) quad ("K-Arrow") $
$ #added[$display(frac(Gamma"," X "::" K_1 tack T_2 "::" *, Gamma tack forall X "::" K_1.T_2 "::" *))$] quad ("K-All") $
#section[类型等价][$S equiv T$]
$ T equiv T quad ("Q-Refl") $
$ frac(T equiv S, S equiv T) quad ("Q-Symm") $
$ frac(S equiv U quad U equiv T, S equiv T) quad ("Q-Trans") $
$ frac(S_1 equiv T_1 quad S_2 equiv T_2, S_1 -> S_2 equiv T_1 -> T_2) quad ("Q-Arrow") $
$ #added[$display(frac(S_2 equiv T_2, forall X "::" K_1.S_2 equiv forall X "::" K_1.T_2))$] quad ("Q-All") $
$ frac(S_2 equiv T_2, lambda X "::" K_1.S_2 equiv lambda X "::" K_1.T_2) quad ("Q-Abs") $
$ frac(S_1 equiv T_1 quad S_2 equiv T_2, S_1 thin S_2 equiv T_1 thin T_2) quad ("Q-App") $
$ ( lambda X "::" K_(11).T_(12)) thin T_2 equiv [X |-> T_2]T_(12) quad ("Q-AppAbs") $
#section[定型][$Gamma tack t : T$]
$ frac(x : T in Gamma, Gamma tack x : T) quad ("T-Var") $
$ frac(Gamma tack T_1 "::" * quad Gamma"," x : T_1 tack t_2 : T_2, Gamma tack lambda x : T_1.t_2 : T_1 -> T_2) quad ("T-Abs") $
$ frac(Gamma tack t_1 : T_(11) -> T_(12) quad Gamma tack t_2 : T_(11), Gamma tack t_1 thin t_2 : T_(12)) quad ("T-App") $
$ frac(Gamma"," X#added[$"::" K_1$] tack t_2 : T_2, Gamma tack lambda X#added[$"::" K_1$]. t_2 : forall X#added[$"::" K_1$]. T_2) quad ("T-TAbs") $
$ frac(Gamma tack t_1 : forall X#added[$"::" K_(11)$]. T_(12) quad #added[$Gamma tack T_2 "::" K_(11)$], Gamma tack t_1 thin [T_2] : [X |-> T_2]T_(12)) quad ("T-TApp") $
$ frac(Gamma tack t : S quad S equiv T quad Gamma tack T "::" *, Gamma tack t : T) quad ("T-Eq") $
]

#rule-figure("30-2", [高阶存在类型], [$-> forall exists arrow.r.double$], basis: [扩展 $F_omega$（图 30-1）与图 24-1])[
#section[新增语法形式]
#grammar(
  ($T$, [类型：], (($dots.h$, []), (${exists X#added[$"::" K$], T}$, [存在类型]))),
)
#section[新增求值规则][$t --> t'$]
$ "let" {X, x} = ({* T_11, v_12} "as" T_1) "in" t_2 --> [X |-> T_11][x |-> v_12] t_2 quad ("E-UnpackPack") $
$ frac(t_12 --> t'_12, {* T_11, t_12} "as" T_1 --> {* T_11, t'_12} "as" T_1) quad ("E-Pack") $
#section[新增 kinding 规则][$Gamma tack T "::" K$]
$ #added[$display(frac(Gamma"," X "::" K_1 tack T_2 "::" *, Gamma tack {exists X "::" K_1, T_2} "::" *))$] quad ("K-Some") $
#section[新增类型等价规则][$S equiv T$]
$ #added[$display(frac(S_2 equiv T_2, {exists X "::" K_1, S_2} equiv {exists X "::" K_1, T_2}))$] quad ("Q-Some") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac(Gamma tack t_2 : [X |-> U] T_2 quad #added[$Gamma tack {exists X "::" K_1, T_2} "::" *$] quad #added[$Gamma tack U "::" K_1$], Gamma tack {* U, t_2} "as" {exists X#added[$"::" K_1$], T_2} : {exists X#added[$"::" K_1$], T_2}) quad ("T-Pack") $
$ frac(Gamma tack t_1 : {exists X#added[$"::" K_(11)$], T_(12)} quad Gamma"," X#added[$"::" K_(11)$]"," x : T_(12) tack t_2 : T_2 quad X in.not italic("FV")(T_2), Gamma tack "let" {X, x} = t_1 "in" t_2 : T_2) quad ("T-Unpack") $
]

== 30.2　例子 <tapl-30-2>

第 32 章将给出一个篇幅较大的编程例子，展示如何使用以类型算子为参数的抽象。这里先看一个小得多的例子。

回顾 §24.2 用存在类型编码抽象数据类型的做法。现在假设我们要实现序对的 ADT，就像先前实现计数器等类型的 ADT 一样。这一 ADT 应当提供构造与拆解序对的操作，而且我们希望这些操作是多态的，以便对任意类型 $S$ 与 $T$ 的元素构建和使用序对。也就是说，我们提供的抽象类型不应是一个 proper type，而应是一个抽象的类型构造子（即算子）。它的抽象含义与先前的 ADT 相同：对任意 $S$ 和 $T$，`pair` 操作接受一个 $S$ 元素和一个 $T$ 元素，返回 `Pair S T` 的元素；`fst` 和 `snd` 接受 `Pair S T`，分别返回 $S$ 或 $T$ 的元素；而这一抽象的使用者所知道的也就仅止于此。

从这些要求可以直接读出我们希望序对 ADT 向外界提供的签名：

```
PairSig = {∃Pair::*⇒*⇒*,
                   {pair: ∀X. ∀Y. X→Y→(Pair X Y),
                     fst: ∀X. ∀Y. (Pair X Y)→X,
                     snd: ∀X. ∀Y. (Pair X Y)→Y}};
```

也就是说，一种序对实现应当提供一个类型算子 `Pair`，以及具有上述类型的多态函数 `pair`、`fst` 和 `snd`。下面是构造这种类型的包的一种做法：

```
    pairADT =
         {*λX. λY. ∀R. (X→Y→R) → R,
           {pair = λX. λY. λx:X. λy:Y.
                             λR. λp:X→Y→R. p x y,
             fst = λX. λY. λp: ∀R. (X→Y→R) → R.
                             p [X] (λx:X. λy:Y. x),
             snd = λX. λY. λp: ∀R. (X→Y→R) → R.
                             p [Y] (λx:X. λy:Y. y)}} as PairSig;
▶ pairADT : PairSig
```

隐藏的表示类型正是我们先前用来表示序对的算子 `λX. λY. ∀R. (X→Y→R) → R`（§23.4）。包体的分量 `pair`、`fst` 和 `snd` 是相应的多态函数。定义好 `pairADT` 后，便可照常将其解包：

```
    let {Pair,pair}=pairADT
    in pair.fst [Nat] [Bool] (pair.pair [Nat] [Bool] 5 true);
▶ 5 : Nat
```

== 30.3　性质 <tapl-30-3>

现在我们来建立 $F_omega$ 的基本性质，尤其是通常的保持性与进展性定理。这些证明的基本思路与前文相似，但眼下的系统更大、也更复杂一些，必须谨慎推进；特别是，分析类型等价关系的结构需要花些工夫。为精简篇幅，我们只处理 $F_omega$ 的全称部分，即图 30-1 定义的系统。将这些论证推广到存在类型并不困难。

=== 基本性质

先列出后文所需的一些简单性质。

*30.3.1　引理〔强化〕*　若 $Γ , x : S , Δ ⊢ T "::" K$，则 $Γ , Δ ⊢ T "::" K$。□

*证明*　kinding 关系不涉及项变量绑定。□

为了换种写法，这次我们把 $F_omega$ 的置换与弱化性质合在一起证明，而不再像前文那样逐一证明。

*30.3.2　引理〔置换与弱化〕*　设上下文 $Γ$ 与 $Δ$ 满足：对某一上下文 $Σ$，$Δ$ 是 $Γ , Σ$ 的一个良构置换（良构性见定义 30.3.18）——换言之，$Δ$ 是对 $Γ$ 扩充后所得上下文的一个保持作用域的置换。#footnote[译注：“保持作用域的”为译者所加，指引理 26.4.1 意义下的置换；括注“良构性见定义 30.3.18”出自作者勘误。]

+ 若 $Γ ⊢ T "::" K$，则 $Δ ⊢ T "::" K$。
+ 若 $Γ ⊢ t : T$，则 $Δ ⊢ t : T$。□

*证明*　直接对推导作归纳。□

*30.3.3　引理〔项代换〕*　若 $Γ , x : S , Δ ⊢ t : T$ 且 $Γ ⊢ s : S$，则 $Γ , Δ ⊢ [ x ↦ s ] t : T$。□

*证明*　对推导作归纳。（习题〔★〕：哪里用到了引理 30.3.1？哪里用到了引理 30.3.2？）□

*30.3.4　引理〔类型代换〕*

+ 若 $Γ , Y "::" J , Δ ⊢ T "::" K$ 且 $Γ ⊢ S "::" J$，则 $Γ , [ Y ↦ S ] Δ ⊢ [ Y ↦ S ] T "::" K$。
+ 若 $T ≡ U$，则 $[ Y ↦ S ] T ≡ [ Y ↦ S ] U$。
+ 若 $Γ , Y "::" J , Δ ⊢ t : T$ 且 $Γ ⊢ S "::" J$，则 $Γ , [ Y ↦ S ] Δ ⊢ [ Y ↦ S ] t : [ Y ↦ S ] T$。□

*证明*　直接对推导作归纳，在 K-TVar 与 T-Var 情形下使用弱化（引理 30.3.2）。对于 Q-AppAbs 情形，还需注意到 $[ X ↦ [ Y ↦ S ] T_2 ] ( [ Y ↦ S ] T_(12) )$ 与 $[ Y ↦ S ] ( [ X ↦ T_2 ] T_(12) )$ 相同。□

=== 类型等价与归约

为建立 $F_omega$ 的定型性质，使用类型等价关系的一种有向变体——称为*并行归约*（见图 30-3）——会颇为便利。它与类型等价的区别在于去掉了对称性与传递性规则，并且在 QR-AppAbs 规则中允许同时归约可约式的子表达式。去掉对称性赋予了归约关系更强的“计算”意味：$( λ X "::" K_(11) . T_(12) ) T_2$ 归约到 $[ X ↦ T_2 ] T_(12)$，反之则不然；这种有向性使关系更易于分析，例如下文引理 30.3.12 的证明。至于去掉传递性，以及允许在归约 λ 可约式的同时归约其各部分，则出于技术考量：作出这两项改动是为了让关系具备下文引理 30.3.8 所述的单步菱形性质。

#rule-figure("30-3", [类型上的并行归约], [])[
#section[并行归约][$S arrow.r.triple T$]
$ T arrow.r.triple T quad ("QR-Refl") $
$ frac(S_1 arrow.r.triple T_1 quad S_2 arrow.r.triple T_2, S_1 -> S_2 arrow.r.triple T_1 -> T_2) quad ("QR-Arrow") $
$ frac(S_2 arrow.r.triple T_2, forall X "::" K_1.S_2 arrow.r.triple forall X "::" K_1.T_2) quad ("QR-All") $
$ frac(S_2 arrow.r.triple T_2, lambda X "::" K_1.S_2 arrow.r.triple lambda X "::" K_1.T_2) quad ("QR-Abs") $
$ frac(S_1 arrow.r.triple T_1 quad S_2 arrow.r.triple T_2, S_1 thin S_2 arrow.r.triple T_1 thin T_2) quad ("QR-App") $
$ frac(S_(12) arrow.r.triple T_(12) quad S_2 arrow.r.triple T_2, ( lambda X "::" K_(11).S_(12)) thin S_2 arrow.r.triple [X |-> T_2]T_(12)) quad ("QR-AppAbs") $
]

并行归约关系的一个关键性质是，其传递、对称闭包（记作 $scripts(pareq)^*$）与类型等价一致。

*30.3.5　引理*　$S ≡ T$ 当且仅当 $S scripts(pareq)^* T$。□

*证明*　（$⇐$）方向显然。对于（$⇒$）方向，唯一的困难在于类型等价推导可在任意位置使用 Q-Symm 和 Q-Trans，而 $scripts(pareq)^*$ 的定义只容许在最外层使用对称性与传递性。解决办法是注意到：任意 $S ≡ T$ 的推导均可变换为一串不含传递性的推导 $S = S_0 ≡ S_1 ≡ S_2 ≡ dots.c ≡ S_n = T$，仅在最外层用传递性将它们拼接起来，且在每个子推导 $S_i ≡ S_(i+1)$ 中，Q-Symm 只在最后一步使用（或根本不用）。□

此外，如下面几个引理所示，并行归约容易证明是*合流*的（合流性常称为 *Church–Rosser 性质*）。

*30.3.6　引理*　若 $S ⇛ S'$，则对任意类型 $T$，$[ Y ↦ S ] T ⇛ [ Y ↦ S' ] T$。□

*证明*　对 $T$ 的结构作归纳。□

*30.3.7　引理*　若 $S ⇛ S'$ 且 $T ⇛ T'$，则 $[ Y ↦ S ] T ⇛ [ Y ↦ S' ] T'$。□

*证明*　对第二个给定推导作归纳。QR-Refl 情形由引理 30.3.6 得证。QR-Abs、QR-App、QR-Arrow 与 QR-All 情形直接应用归纳假设即可。在 QR-AppAbs 情形中，$T = ( λ X "::" K_(11) . T_(12) ) T_2$，$T' = [ X ↦ T'_2 ] T'_(12)$，其中 $T_(12) ⇛ T'_(12)$ 且 $T_2 ⇛ T'_2$。由归纳假设，$[ Y ↦ S ] T_(12) ⇛ [ Y ↦ S' ] T'_(12)$ 且 $[ Y ↦ S ] T_2 ⇛ [ Y ↦ S' ] T'_2$。应用 QR-AppAbs，得

$ ( λ X "::" K_(11) . [ Y ↦ S ] T_(12) ) thin [ Y ↦ S ] T_2 ⇛ [ X ↦ [ Y ↦ S' ] T'_2 ] ( [ Y ↦ S' ] T'_(12) ) $

即 $[ Y ↦ S ] ( ( λ X "::" K_(11) . T_(12) ) T_2 ) ⇛ [ Y ↦ S' ] ( [ X ↦ T'_2 ] T'_(12) )$。□

*30.3.8　引理〔归约的单步菱形性质〕*　若 $S ⇛ T$ 且 $S ⇛ U$，则存在类型 $V$，使得 $T ⇛ V$ 且 $U ⇛ V$。□

*证明*　留作习题〔推荐，★★★〕。□

*30.3.9　引理〔合流性〕*　若 $S scripts(⇛)^* T$ 且 $S scripts(⇛)^* U$，则存在类型 $V$，使得 $T scripts(⇛)^* V$ 且 $U scripts(⇛)^* V$。□

*证明*　若将从 $S$ 到 $T$ 以及从 $S$ 到 $U$ 的各步归约画出来如下，

#fit(40%, reductions.confluence())

那么就可以反复应用引理 30.3.8 填满图的内部，

#fit(40%, reductions.confluence(filled: true))

从而得到一个大菱形。它的两条下边正是所求的归约。□

*30.3.10　命题*　若 $S scripts(pareq)^* T$，则存在 $U$，使得 $S scripts(⇛)^* U$ 且 $T scripts(⇛)^* U$。□

*证明*　留作习题〔★★〕。□

由此便得到联系等价与归约的关键观察：若两个类型等价，则它们拥有公共的归约结果。这为我们提供了证明下文反演性质所需的结构。

*30.3.11　推论*　若 $S ≡ T$，则存在 $U$，使得 $S scripts(⇛)^* U$ 且 $T scripts(⇛)^* U$。□

=== 保持性

现在我们离“归约保持类型”的主定理证明只差一步。照例，还需要一条反演引理，用以根据定型推导结论的形状，推知其子推导的形状信息。该引理本身又依赖于关于并行归约的一项简单观察。

*30.3.12　引理〔归约保持形状〕*

+ 若 $S_1 → S_2 scripts(⇛)^* T$，则 $T = T_1 → T_2$，且 $S_1 scripts(⇛)^* T_1$、$S_2 scripts(⇛)^* T_2$。
+ 若 $∀ X "::" K_1 . S_2 scripts(⇛)^* T$，则 $T = ∀ X "::" K_1 . T_2$，且 $S_2 scripts(⇛)^* T_2$。□

*证明*　直接作归纳即可。□

*30.3.13　引理〔反演〕*

+ 若 $Γ ⊢ λ x : S_1 . s_2 : T_1 → T_2$，则 $T_1 ≡ S_1$，$Γ , x : S_1 ⊢ s_2 : T_2$，且 $Γ ⊢ S_1 "::" ast$。
+ 若 $Γ ⊢ λ X "::" J_1 . s_2 : ∀ X "::" K_1 . T_2$，则 $J_1 = K_1$ 且 $Γ , X "::" J_1 ⊢ s_2 : T_2$。□

*证明*　第 1 条中，若推导以 T-Abs 结束，结论直接来自其前提。若以 T-Eq 结束，它的 kinding 前提给出 $Γ ⊢ T_1 → T_2 "::" ast$。此时我们归纳证明一条稍强的命题：若 $Γ ⊢ λ x : S_1 . s_2 : S$、$S ≡ T_1 → T_2$ 且 $Γ ⊢ T_1 → T_2 "::" ast$，则 $T_1 ≡ S_1$、$Γ , x : S_1 ⊢ s_2 : T_2$ 且 $Γ ⊢ S_1 "::" ast$。#footnote[译注：原书的加强命题没有 $Γ ⊢ T_1 → T_2 "::" ast$ 这一前提，证明也较简略。图 30-1 的类型等价关系本身也适用于不良构的类型表达式，单凭等价不足以使用 T-Eq，故译文在归纳命题中保留目标箭头类型的 kinding 前提，并补出由它经弱化得到 $Γ , x : S_1 ⊢ T_2 "::" ast$ 的步骤；引用推论 30.3.11 则是按作者勘误补入的。]

对给定的定型推导作归纳。T-Eq 情形由等价的传递性及归纳假设即得。在 T-Abs 情形中，$S$ 形如 $S_1 → S_2$，且 $Γ , x : S_1 ⊢ s_2 : S_2$、$Γ ⊢ S_1 "::" ast$。由推论 30.3.11 给出的公共归约结果与引理 30.3.12 第 1 条，得 $T_1 ≡ S_1$ 与 $T_2 ≡ S_2$。由目标箭头类型的 kinding 推导和弱化得 $Γ , x : S_1 ⊢ T_2 "::" ast$，再用 T-Eq 即得 $Γ , x : S_1 ⊢ s_2 : T_2$。第 2 条的证明类似。□

*30.3.14　定理〔保持性〕*　若 $Γ ⊢ t : T$ 且 $t ⟶ t'$，则 $Γ ⊢ t' : T$。□

*证明*　直接对定型推导作归纳，论证与带子类型的简单类型 λ 演算的保持性证明（15.3.5）相似。

- *T-Var*　$t = x$。不会发生（变量没有求值规则）。
- *T-Abs*　$t = λ x : T_1 . t_2$。不会发生（$t$ 已是值）。
- *T-App*　$t = t_1 thin t_2$，$Γ ⊢ t_1 : T_(11) → T_(12)$，$Γ ⊢ t_2 : T_(11)$，$T = T_(12)$。由图 30-1 可知，能导出 $t ⟶ t'$ 的规则有 E-App1、E-App2 和 E-AppAbs 三条。前两种子情形直接由归纳假设得证；第三种子情形更有意思：
  - *E-AppAbs*　$t_1 = λ x : S_(11) . t_(12)$，$t_2 = v_2$，$t' = [ x ↦ v_2 ] t_(12)$。由引理 30.3.13 第 1 条，$T_(11) ≡ S_(11)$ 且 $Γ , x : S_(11) ⊢ t_(12) : T_(12)$，故由 T-Eq 得 $Γ ⊢ t_2 : S_(11)$。再由项代换引理（30.3.3），得 $Γ ⊢ t' : T_(12)$。
- *T-TAbs*　$t = λ X "::" K_1 . t_2$。不会发生（$t$ 已是值）。
- *T-TApp*　$t = t_1 [ T_2 ]$，$Γ ⊢ t_1 : ∀ X "::" K_(11) . T_(12)$，$Γ ⊢ T_2 "::" K_(11)$，$T = [ X ↦ T_2 ] T_(12)$。与 T-App 情形类似，改用类型代换引理（30.3.4）代替项代换引理（30.3.3）。
- *T-Eq*　$Γ ⊢ t : S$，$S ≡ T$，$Γ ⊢ T "::" ast$。由归纳假设得 $Γ ⊢ t' : S$，再由 T-Eq 得 $Γ ⊢ t' : T$。□

=== 进展性

接下来证明进展性定理。同样，证明所需的大部分工具已经备齐，只差一条标准的典范形式引理，用以刻画闭值的形状。

*30.3.15　引理〔典范形式〕*

+ 若 $t$ 是闭值，且 $⊢ t : T_1 → T_2$，则 $t$ 是项抽象。
+ 若 $t$ 是闭值，且 $⊢ t : ∀ X "::" K_1 . T_2$，则 $t$ 是类型抽象。□

*证明*　两条的论证相似，仅证第 1 条。值只有两种形式，若 $t$ 是值又不是项抽象，便只能是类型抽象。反设它是类型抽象，则给定的 $⊢ t : T_1 → T_2$ 推导必以一次 T-TAbs 接上非空的若干次 T-Eq 结束。也就是说，推导形如下面这样（略去 kinding 前提）：

#derivation(
  infer($tack t : T_1 -> T_2$, name: [T-Eq],
    infer($tack t : U_n$, name: [T-Eq],
      stack(dir: ttb, spacing: 4pt,
        align(center,
          infer($tack t : U_1$, name: [T-Eq],
            infer($tack t : forall X "::" K_(11) . S_(12)$, name: [T-TAbs], $dots.v$),
            $forall X "::" K_(11) . S_(12) equiv U_1$)),
        align(center, elided($tack t : U_(n-1)$))),
      $U_(n-1) equiv U_n$),
    $U_n equiv T_1 -> T_2$)
)

由于类型等价具有传递性，可将所有这些等价合为一步，得出 $∀ X "::" K_(11) . S_(12) ≡ T_1 → T_2$。由推论 30.3.11，必存在类型 $U$，使得 $∀ X "::" K_(11) . S_(12) scripts(⇛)^* U$ 且 $T_1 → T_2 scripts(⇛)^* U$。但引理 30.3.12 要求 $U$ 的最外层构造子既是量词又是箭头，矛盾。□

*30.3.16　定理〔进展性〕*　设 $t$ 是良类型闭项（即对某个 $T$ 有 $⊢ t : T$），则要么 $t$ 是值，要么存在 $t'$ 使得 $t ⟶ t'$。□

*证明*　对定型推导作归纳。由于 $t$ 是闭项，T-Var 情形不可能发生。项抽象与类型抽象都是值，故 T-Abs、T-TAbs 情形立即成立。T-Eq 情形直接由归纳假设得证。剩余的应用与类型应用情形较有意思，这里仅给出类型应用情形，另一情形类似。

- *T-TApp*　$t = t_1 [ T_2 ]$，$⊢ t_1 : ∀ X "::" K_(11) . T_(12)$，$⊢ T_2 "::" K_(11)$。由归纳假设，$t_1$ 要么是值，要么可求值一步。若 $t_1$ 可走一步，则对 $t$ 应用规则 E-TApp；若 $t_1$ 是值，则典范形式引理（30.3.15）表明 $t_1$ 为类型抽象，故对 $t$ 可应用规则 E-TappTabs。□

*30.3.17　习题〔推荐，★★〕*　假设在类型等价关系中加入这条奇特的规则：$T → T ≡ ∀ X "::" ast . T$。系统的哪些基本性质会失效（如有）？另一方面，若改为加入规则 $S → T ≡ T → S$，又有哪些性质会失效（如有）？□

=== kinding

图 30-1 定义 $F_omega$ 时颇费了一番心思，以确保按规则为项推得的类型都具有合法的 kind。具体而言，T-Abs 在将 λ 抽象的类型标注加入上下文之前先检查其良构性，T-Eq 则检查赋予 $t$ 的类型 $T$ 具有 kind `*`。下面的命题精确阐明了这些检查在何种意义上保证良构性。

*30.3.18　定义*　称上下文 $Γ$ *良构*，如果（1）$Γ$ 为空，或（2）$Γ = Γ_1 , x : T$，其中 $Γ_1$ 良构且 $Γ_1 ⊢ T "::" ast$，或（3）$Γ = Γ_1 , X "::" K$ 且 $Γ_1$ 良构。□

*30.3.19　命题*　若 $Γ ⊢ t : T$ 且 $Γ$ 良构，则 $Γ ⊢ T "::" ast$。□

*证明*　例行归纳，在 T-TApp 情形使用引理 30.3.4 第 1 条。□

=== 可判定性

限于篇幅，本书无法收录 $F_omega$ 可判定性的完整证明——即给出类型检查算法并证明其可靠性、完备性与终止性——但所需的思想几乎都已在第 28 章 System $F_(<:)$ 的最小定型算法中见过。

首先注意到，kinding 关系是可判定的，因为其规则都是语法制导的。这并不意外，因为前面已经看到，kinding 本质上是简单类型 λ 演算“向上移一层”的翻版。这就保证了定型规则中的各项 kind 合法性检查都可以有效实现。

接着，从定型关系中去掉唯一非语法制导的规则 T-Eq，正如先前从 $F_(<:)$ 中去掉 T-Sub 一样；再逐一考察其余规则，看看需要推广哪些前提，才能弥补如今缺席的 T-Eq 规则所承担的必要作用。结果表明，关键之处有二：

+ 在 T-App 与 T-TApp 的第一个前提中，可能需要借助 T-Eq 改写左子表达式 $t_1$ 的类型，将箭头或量词移到最外层。（例如，若上下文赋予变量 $x$ 的类型为 `(λX.X→X) Nat`，则应用 `x 5` 之所以具有类型 `Nat`，正是因为我们可以把 $x$ 的类型改写为 `Nat→Nat`。）

  为此，我们引入 §28.1 中 type exposure 关系的对应物。这里不再像 §28.1 那样沿上界对 $t_1$ 的最小类型做 promotion，而是对它作归约，直至出现所需的箭头或量词——例如反复应用图 30-3 中的规则，直到再无非平凡归约可作。#footnote[实际上，大多数 $F_omega$ 类型检查器采用一种不那么激进的归约形式，称为*弱头归约*：只归约最左、最外的可约式，一旦类型的最前端出现某个具体构造子——即任何非应用形式——便停下来。]

  要确保这一过程终止，需要证明我们的归约规则具有正规化性质。对于不具有合法 kind 的类型表达式，归约当然不会正规化，因为 $F_omega$ 的类型语法具备足够的原语来编码 `omega`（§5.2）等发散项。幸而由命题 30.3.19 可知，只要从良构上下文出发，并沿途作适当的 kind 检查，确保加入上下文的每个标注都具有合法 kind，就只需处理具有合法 kind 的类型表达式；而对这类表达式可以证明（例如改用第 12 章的技术），归约总会终止于唯一的正规形。
+ 在 T-App 的第二个前提中，可能需要利用等价关系，将为 $t_2$ 算出的类型 $T_2$ 与 $t_1$ 箭头类型的左部 $T_(11)$ 匹配起来。因此，该规则的算法式变体需要包含对 $T_2$ 与 $T_(11)$ 的等价性检查。这种检查的一种实现方式是：先分别将 $T_2$ 与 $T_(11)$ 归约到各自的正规形，再检验结果是否相同（忽略绑定变量名的差异）。

*30.3.20　习题〔★★★★〕*　以 `purefsub` 检查器为起点，根据上述想法实现 $F_omega$ 的类型检查器。□

== 30.4　$F_omega$ 的片段 <tapl-30-4>

直观上，简单类型 λ 演算 $lambda_(->)$ 与 System F 都包含在 $F_omega$ 之中。要使这一直觉精确化，可以定义一系列层级 System $F_1$、$F_2$、$F_3$ 等，其极限即为 $F_omega$。

*30.4.1　定义*　在 System $F_1$ 中，唯一的 kind 是 `*`，且不允许对类型作量化（$∀$）或抽象（$λ$）。其余系统借助*第 $i$ 级的 kind* 层级来定义，各级的 kind 集合如下：

$ cal(K)_1 &= emptyset \
  cal(K)_(i+1) &= \{ast\} union \{J ⇒ K bar.v J in cal(K)_i "且" K in cal(K)_(i+1)\} \
  cal(K)_omega &= union.big_(1≤i) cal(K)_i $

在 System $F_2$ 中，仍只有 kind `*`，类型层次仍无 λ 抽象，但允许对 proper type（kind 为 `*`）作量化。在 $F_3$ 中，允许对类型算子作量化（即可写出形如 $∀ X "::" K . T$ 的类型表达式，其中 $K in cal(K)_3$），同时引入对 proper type 的抽象（即考虑形如 $λ X "::" ast . T$ 的类型表达式，使其具有 `*⇒*` 等 kind）。一般而言，$F_(i+1)$ 允许对 kind 属于 $cal(K)_(i+1)$ 的类型作量化，对 kind 属于 $cal(K)_i$ 的类型作抽象。□

$F_1$ 就是我们的简单类型 λ 演算 $lambda_(->)$。它的定义表面上比图 9-1 复杂，因为包含 kinding 与类型等价关系，但两者都是平凡的：每个语法良构的类型都具有合法 kind（即 `*`），与类型 $T$ 等价的只有 $T$ 本身。$F_2$ 就是 System F，它在这一层级中的位置正说明了它为何常被称作*二阶 λ 演算*。$F_3$ 则是 kinding 与类型等价关系首次不再退化的系统。

有趣的是，本书中的所有程序都可以放在 $F_3$ 中。（严格说来，第 32 章的类型算子 `Object` 属于 $F_4$，因为它的参数是 kind 为 `*⇒*` 的类型算子，因此 `Object` 自身的 kind 是 `(*⇒*)⇒*`；不过，我们可以像第 29 章之前处理 `Pair` 那样，把 `Object` 视为元语言中的缩写机制，而非演算中完备的表达式，因为在使用 `Object` 的例子中，我们无须对具有这种 kind 的类型作量化。）另一方面，将程序设计语言限制在 $F_3$ 而非使用完整的 $F_omega$，无论在实现难度还是元理论复杂度上都不会简化多少，因为类型算子抽象与类型等价这两项核心机制在这一级都已经具备。

*30.4.2　习题〔★★★★，↛〕*　有没有什么有用的程序能在 $F_4$ 中写出，却无法在 $F_3$ 中写出？□

== 30.5　再进一步：依赖类型 <tapl-30-5>

本书的大部分篇幅都在形式化各式各样的抽象机制。在简单类型 λ 演算中，我们形式化了将项中的子项抽象出来的操作，得到的函数之后可以通过应用于不同的项来实例化。在 System F 中，我们考察了将项中出现的类型抽象出来的操作，得到的多态项可以通过应用于各种类型来实例化。到了 $lambda_omega$，我们在“高一层”重演了简单类型 λ 演算的机制，将类型中的子表达式抽象出来，得到之后可应用于不同类型来实例化的类型算子。

理解所有这些抽象形式的一种便利方式，是将它们看成由其他表达式索引的表达式族。普通 λ 抽象 $λ x : T_1 . t_2$ 是由项 $s$ 索引的项族 $[ x ↦ s ] t_2$。类似地，类型抽象 $λ X "::" K_1 . t_2$ 是由类型索引的项族，类型算子则是由类型索引的类型族。

```
λx:T₁.t₂     由项索引的项族
λX::K₁.t₂    由类型索引的项族
λX::K₁.T₂    由类型索引的类型族
```

从表中一目了然，还有一种可能性我们尚未考察：由项索引的类型族。这种抽象形式同样得到了广泛研究，称为*依赖类型*。

依赖类型能以远超前文各类类型特性的精确程度来描述程序行为。举个简单的例子，设内置类型 `FloatList` 具有通常的操作：

```
nil   : FloatList
cons  : Float → FloatList → FloatList
hd    : FloatList → Float
tl    : FloatList → FloatList
isnil : FloatList → Bool
```

在支持依赖类型的语言中，可以将简单的类型 `FloatList` 细化为类型族 `FloatList n`——即包含 $n$ 个元素的列表的类型。

为了利用这一细化，需要把基本列表操作的类型也写得更精确。首先，给常量 `nil` 赋予类型 `FloatList 0`。要为其余操作给出更准确的类型，则需改进函数类型的记法，以表达实参与结果类型之间的依赖。例如，`cons` 的类型大致应为“接受一个 `Float` 和一个长度为 $n$ 的列表，返回一个长度为 $n + 1$ 的列表的函数”。如果将 $n$ 作为首个参数来显式绑定，这一描述就变为“接受一个数 `n`、一个 `Float` 和一个长度为 `n` 的列表，返回一个长度为 `succ n` 的列表的函数”。也就是说，我们需要在类型中刻画第一个实参的值（`n`）与第三个实参的类型（`FloatList n`）及结果类型（`FloatList (succ n)`）之间的依赖。做法是为第一个实参绑定一个名字，把 `Nat→…` 改写成 `Πn:Nat. …`。`cons` 及其他列表操作的类型于是变为

```
nil  : FloatList 0
cons : Πn:Nat. Float → FloatList n → FloatList (succ n)
hd   : Πn:Nat. FloatList (succ n) → Float
tl   : Πn:Nat. FloatList (succ n) → FloatList n
```

`nil`、`cons` 和 `tl` 的类型准确指明了结果中有多少个元素，而 `hd` 和 `tl` 则要求实参是非空列表。还要注意，现在已经不再需要 `isnil`，因为只需测试 `n` 是否为 `0`，就能判断 `FloatList n` 的一个元素是不是 `nil`。

形如 $Π x : T_1 . T_2$ 的*依赖函数类型*是箭头类型 $T_1 → T_2$ 更精确的形式：它绑定变量 $x$ 来表示函数的实参，以便在结果类型 $T_2$ 中提及它。在 $T_2$ 不提及 $x$ 的退化情形下，就将 $Π x : T_1 . T_2$ 写作 $T_1 → T_2$。

当然，还可以定义具有依赖函数类型的新项。例如下面的函数，把第二个实参（`f`）的三份副本添加到第三个实参（`l`）的前端：

```
consthree = λn:Nat. λf:Float. λl:FloatList n.
              cons (succ(succ n)) f
                (cons (succ n) f
                  (cons n f l));
```

它的类型是 `Πn:Nat. Float → FloatList n → FloatList (succ(succ(succ n)))`。注意三次调用 `cons` 时的第一个实参各不相同，反映了各自列表实参的长度差异。

计算机科学与逻辑领域中关于依赖类型的文献十分丰富，不错的入门读物包括 Smith、Nordström 和 Petersson（1990）、Thompson（1991）、Luo（1994）以及 Hofmann（1997）。

*30.5.1　习题〔★★〕*　将列表元素的类型固定为 `Float` 可以让例子保持简明，不过我们可以利用普通类型算子，将其推广到任意类型 $T$ 的列表。请说明具体做法。□

沿着同一思路，我们可以构造具有同样精细类型的高层列表操作函数。例如，可以写出一个排序函数，其类型 `sort : Πn:Nat. FloatList n → FloatList n` 告诉我们，返回的列表与输入等长。事实上，只要进一步细化相关的类型族，甚至能写出一个 `sort` 函数，让它的类型表明所返回的列表总是有序的。这样一来，检查这个 `sort` 函数是否确实具有该类型，就等同于证明它满足了规格！

此类例子勾勒出一幅诱人的图景：程序经由构造即保证正确，程序的类型涵盖了我们想了解的全部行为，类型检查器给出“通过”，就能让我们完全确信程序按预期运行。与这一愿景相关的，是从“规格可满足”的证明中“提取计算内容”来编程的思想。关键观察在于，形如“对每个 $x$ 存在 $y$ 满足 $P$”的定理的构造性证明，可以看作一个将 $x$ 映到 $y$ 的函数，附带若干证明该函数具有性质 $P$ 的证据（这些证据在计算上并非必需，只有类型检查器才关心）。Nuprl（Constable 等，1986）、LEGO（Luo 和 Pollack，1992；Pollack，1994）和 Coq（Paulin-Mohring，1989）等项目的研究者都探索过这些想法。

遗憾的是，依赖类型的强大威力是一把双刃剑。模糊类型检查与证明任意定理之间的界限，并不会神奇地让定理证明变得简单——恰恰相反，它反而会让类型检查在计算上变得难以处理！使用机械化证明助手的数学家，并不是输入定理、按下按钮，然后坐等一声“是”或“否”；他们必须投入可观的精力编写证明脚本和策略，引导工具构造与检验证明。倘若将“由构造保证正确”的理念推向极致，程序员也得付出差不多的精力，在程序中加注提示与说明来引导类型检查器。对于某些关键的编程任务，这种投入或许物有所值，但对日常编程而言，代价几乎肯定过高。

尽管如此，人们仍多次尝试将依赖类型引入实用程序设计语言的设计中，包括 Russell（Donahue 和 Demers，1985；Hook，1984）、Cayenne（Augustsson，1998）、Dependent ML（Xi 和 Pfenning，1998，1999）、依赖类型汇编语言（Xi 和 Harper，2001），以及 Jay 和 Sekanina（1997）的形状类型。这些语言的共同趋势，是以各种方式限制依赖类型的表达能力，从而得到更易处理、类型检查更易于自动化的系统。例如，在 Xi 等人的语言中，依赖类型仅用于静态消除数组访问的运行时边界检查；这类语言在类型检查期间产生的“定理证明”问题不过是线性约束系统，对此已有成熟的自动求解过程。

依赖类型在程序设计语言中影响由来已久的一个领域，是*模块系统*的设计——这类系统包含用于跟踪模块间依赖中的共享关系的机制。里程碑工作包括 Pebble（Burstall 和 Lampson，1984）、MacQueen（1986）、Mitchell 和 Harper（1988）、Harper 等（1990）以及 Harper 和 Stone（2000）。近期研究采用了 *singleton kind* 这项技术手段，在 kind 层次而非类型层次上跟踪模块依赖（例如 Stone 和 Harper，2000；Crary，2000；另见 Hayashi，1991；Aspinall，1994）。

依赖类型与子类型的结合最早由 Cardelli（1988b）考察，随后由 Aspinall（1994）、Pfenning（1993b）、Aspinall 和 Compagnoni（2001）、Chen 和 Longo（1996）以及 Zwanenburg（1999）进一步发展和推广。

依赖类型在计算机科学中的另一个重要应用，是构建证明助手与自动定理证明器。特别地，具有依赖类型的简单类型系统常称为*逻辑框架*。其中最著名的是带依赖类型的纯简单类型演算 *LF*（Harper、Honsell 和 Plotkin，1992）。LF 及其相关系统——尤其是*构造演算*（Coquand 和 Huet，1988；Luo，1994）——奠定了一长串定理证明环境的基础，包括 AutoMath（de Bruijn，1980）、NuPRL（Constable 等，1986）、LEGO（Luo 和 Pollack，1992；Pollack，1994）、Coq（Barras 等，1997）、ALF（Magnusson 和 Nordström，1994）和 ELF（Pfenning，1994）。Pfenning（1996）对这一领域作了更深入的综述。

本节前面讨论的四种抽象形式可以整齐地概括在下图中，即著名的 *Barendregt 立方体*#footnote[Barendregt（1991）称之为 *λ 立方体*。]：

#fit(29%, reductions.cube)

立方体中的所有系统都包含普通的项抽象。上表面表示具有多态的系统（由类型索引的项族），后表面表示具有类型算子的系统，右表面表示具有依赖类型的系统。右后上角是包含全部四种抽象形式的构造演算 CC。前面提到的另一个角是 LF，即带依赖类型的简单类型 λ 演算。

Barendregt 立方体中的所有系统以及许多其他系统，都可以表述为*纯类型系统*这一通用框架的实例（Terlouw，1989；Berardi，1988；Barendregt，1991，1992；Jutting、McKinna 和 Pollack，1994；McKinna 和 Pollack，1993；Pollack，1994）。
