#import "figures/rules.typ": added, derivation, grammar, infer, rule-figure, section

= 第 31 章　高阶子类型 <tapl-31>

我们要考察的最后一个系统称作 $F^omega_(<:)$（读作“F-omega-sub”），它再次把前文分别研究过的特性结合起来——这次是类型算子与子类型。可以将其视作在带有界量化的二阶多态 λ 演算 System $F_(<:)$ 中加入类型算子所得的扩充。其中最引人注目的新特性，是将子类型关系从 kind `*` 推广到了更高阶 kind 的类型上。#footnote[本章研究纯 $F^omega_(<:)$（图 31-1）。配套实现为 `fomsub`（另有 `fullfomsub` 实现，包含存在类型等多种扩充）。]

学界已提出多个不同版本的 $F^omega_(<:)$，在表达能力与元理论复杂度上各有侧重。本章采用的版本非常接近 Pierce 和 Steffen（1994）的系统，是其中最简单的版本之一。本章不证明该系统的性质；有兴趣的读者可参阅 Pierce 和 Steffen（1994），或处理类似系统的 Compagnoni（1994）以及 Abadi 和 Cardelli（1996）。（将第 28 章的复杂度乘以 §30.3 的复杂度，大致就能看出这些证明要耗费多少篇幅。）

讨论 $F^omega_(<:)$ 的主要原因，在于它是最后一项面向对象程序设计案例研究（第 32 章）的舞台。那些例子并未触及 $F^omega_(<:)$ 定义中深奥之处——所需的不过是能写出在给定类型算子的子类型上取值的有界量词。因此，读者初读时不妨先略览本章，日后遇到疑问再回头细查。

== 31.1　直观认识 <tapl-31-1>

子类型、有界量化与类型算子之间的相互作用，给组合系统的表述带来了若干设计问题。在给出系统定义之前，我们先逐一简述。

第一个问题是，在存在子类型的情况下，是否应当将形如 $λ X "::" K_1 . T_2$ 的类型算子推广为形如 $λ X "<:" T_1 . T_2$ 的*有界类型算子*？本章权衡规整与简洁，以简洁为先，所定义的系统采用有界量化，而类型算子仍保持*无界*。

下一个问题是，如何将子类型关系扩充到类型算子。有多种可行方案，我们在此选取最简单的一种：把 proper type 上的子类型关系*逐点*提升到类型算子上。对于抽象，若将 $λ X . S$ 与 $λ X . T$ 应用于任意实参 $U$ 所得的结果类型总满足子类型关系，就说前者是后者的子类型。例如，$λ X . "Top" → X$ 是 $λ X . X → "Top"$ 的子类型，因为对任意 $U$，都有 $"Top" → U$ 是 $U → "Top"$ 的子类型。等价地说，若在将 $X$ 保持*抽象*、对其子类型和超类型不作任何假设的前提下有 $S "<:" T$，便可认为 $λ X . S "<:" λ X . T$。后一种视角直接导出如下规则：

$ frac(Gamma"," X tack S "<:" T, Gamma tack lambda X.S "<:" lambda X.T) quad ("S-Abs") $

反过来，若 $F$ 和 $G$ 是类型算子且 $F "<:" G$，则有 $F thin U "<:" G thin U$。

$ frac(Gamma tack F "<:" G, Gamma tack F thin U "<:" G thin U) quad ("S-App") $

注意，这条规则仅在 $F$ 和 $G$ 应用于*同一个*实参 $U$ 时才适用——知道 $F$ 逐点是 $G$ 的子类型，并不能告诉我们它们应用于不同实参时的行为。（§31.4 将提及能够处理后一种情形的若干更复杂的 $F^omega_(<:)$ 变体。）

类型等价关系的预期含义还引出另一条规则。若 $S ≡ T$，则 $S$ 与 $T$ 拥有相同的成员；而成员相同的类型自然互为子类型。由此便得到又一条子类型规则，将定义等价纳入作为基础情形：

$ frac(Gamma tack S "::" K quad Gamma tack T "::" K quad S equiv T, Gamma tack S "<:" T) quad ("S-Eq") $

将子类型关系从 kind `*` 提升到 kind `*⇒*` 之后，这一过程还可以继续推广到更复杂的 kind。例如，若 $P$ 和 $Q$ 是 kind 为 `*⇒*⇒*` 的类型算子，则只要对每个 $U$ 都有应用 $P thin U$ 在 kind `*⇒*` 中是 $Q thin U$ 的子类型，就称 $P "<:" Q$。

这一定义还有一个实用的副产品：所有 higher-order kind 上的子类型关系都拥有最大元素。令 $"Top"[ast] = "Top"$，并定义 $"Top"[K_1 ⇒ K_2] ≜ λ X "::" K_1 . "Top"[K_2]$，经简单归纳便可证明，只要 $S$ 具有 kind $K$，就有 $Γ ⊢ S "<:" "Top"[K]$。下一节的规则将利用这一性质。

从普通有界量词迈向*高阶有界量词*相当直接。$F^omega_(<:)$ 从 $F_(<:)$ 继承了形如 $∀ X "<:" T_1 . T_2$ 的有界量词；要将其推广至高阶（即对类型算子进行量化），语法完全不必改动，只需注意这里的 $T_1$ 可以是包括类型算子在内的任意类型表达式。从 $F_omega$ 继承而来的无界高阶量词，则可视作以上界为最大元素的有界量词的缩写——也就是说，把 $∀ X "::" K_1 . T_2$ 视作 $∀ X "<:" "Top"[K_1] . T_2$ 的简写。

最后，$F^omega_(<:)$ 也从 $F_(<:)$ 继承了一个取舍：规则 S-All 究竟采用较易处理的 kernel 变体，还是表达力更强的 full 变体。本书此处选用 kernel 变体；full 变体在语义上同样成立，但其元理论性质（即便是类比 full $F_(<:)$ 预期应当成立的那些性质）在本书写作时尚未得以确立。

== 31.2　定义 <tapl-31-2>

定义 $F^omega_(<:)$ 的规则列于图 31-1。#footnote[译注：依作者勘误，图中 S-App 补入了两条 kinding 前提，以确保左右两侧均为良构的类型且具有相同的 kind。此外，原书图 31-1 在另几条规则中也省略了维持判断良构性（well-kindedness）不变量所需的前提：K-All 与 T-TAbs 未检查上界的 kinding（分别省略了 $Gamma tack T_1 "::" K_1$ 与 $Gamma tack T "::" K$），S-Arrow 与 S-All 则省略了要求箭头两端类型及全称类型体 $S_2, T_2$ 具有 kind `*`（即 proper type）的前提。]该定义有一处技术细节：系统虽然为类型变量提供了两种绑定形式（类型算子中为 $X "::" K$，量词中为 $X "<:" T$），但上下文中只允许出现后一种。在规则 K-Abs 与 S-Abs 中，把 $X "::" K$ 绑定子从断定符右侧移到左侧时，须将其改写为 $X "<:" "Top"[K]$。

另一处微妙之处在于，$F^omega_(<:)$ 省去了 $F_(<:)$ 中的 S-Refl 与 $F_omega$ 中的 T-Eq：旧 S-Refl 的每个实例都可由 S-Eq 与 Q-Refl 直接得出，而 T-Eq 则可由 T-Sub 与 S-Eq 推导出。

*31.2.1　习题〔★〕*　定义 `Id = λX.X`，取 $Γ = B "<:" "Top" , A "<:" B , F "<:" "Id"$，问以下哪些子类型判断可推导？#footnote[译注：原书倒数第二、三行量词绑定的变量仍写作 `F`，为避免与上下文 $Γ$ 中的 `F` 重名，此处按 α 等价改写为 `G`。]

```
Γ ⊢ A <: Id B
Γ ⊢ Id A <: B
Γ ⊢ λX.X <: λX.Top
Γ ⊢ λX. ∀Y<:X. Y <: λX. ∀Y<:Top. Y
Γ ⊢ λX. ∀Y<:X. Y <: λX. ∀Y<:X. X
Γ ⊢ F B <: B
Γ ⊢ B <: F B
Γ ⊢ F B <: F B
Γ ⊢ ∀G<:(λY.Top→Y). G A <: ∀G<:(λY.Top→Y). Top→B
Γ ⊢ ∀G<:(λY.Top→Y). G A <: ∀G<:(λY.Top→Y). G B
Γ ⊢ Top[*⇒*] <: Top[*⇒*⇒*]
```
□

#rule-figure("31-1", [高阶有界量化（$F^omega_(<:)$）], [$-> forall arrow.r.double "<:" "Top"$], basis: [基于 $F_omega$（图 30-1）与 kernel $F_(<:)$（图 26-1）], breakable: true)[
#section[语法]
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T.t$, [抽象]), ($t thin t$, [应用]), ($lambda X #added[$"<:" T$] .t$, [有界类型抽象]), ($t thin [T]$, [类型应用]),)),
  ($v$, [值：], (($lambda x : T.t$, [抽象值]), ($lambda X #added[$"<:" T$] .t$, [有界类型抽象值]),)),
  ($T$, [类型：], (($"Top"$, [最大类型]), ($X$, [类型变量]), ($T -> T$, [函数类型]), ($forall X #added[$"<:" T$] .T$, [有界全称类型]), ($lambda X "::" K.T$, [算子抽象]), ($T thin T$, [算子应用]),)),
  ($Gamma$, [上下文：], (($emptyset$, [空上下文]), ($Gamma, x : T$, [项变量绑定]), ($Gamma, X #added[$"<:" T$]$, [类型变量绑定]),)),
  ($K$, [kind：], (($*$, [proper type 的 kind]), ($K => K$, [类型算子的 kind]),)),
)
#section[求值][$t --> t'$]
$ frac(t_1 --> t'_1, t_1 thin t_2 --> t'_1 thin t_2) quad ("E-App1") $
$ frac(t_2 --> t'_2, v_1 thin t_2 --> v_1 thin t'_2) quad ("E-App2") $
$ ( lambda x : T_(11).t_(12)) thin v_2 --> [x |-> v_2]t_(12) quad ("E-AppAbs") $
$ frac(t_1 --> t'_1, t_1 thin [T_2] --> t'_1 thin [T_2]) quad ("E-TApp") $
$ (lambda X #added[$"<:" T_(11)$] .t_(12)) thin [T_2] --> [X |-> T_2]t_(12) quad ("E-TappTabs") $
#section[kinding][$Gamma tack T "::" K$]
$ #added[$display(Gamma tack "Top" "::" *)$] quad ("K-Top") $
$ frac(#added[$X "<:" T$] in Gamma quad #added[$Gamma tack T "::" K$], Gamma tack X "::" K) quad ("K-TVar") $
$ frac(Gamma"," X #added[$"<:" "Top"[K_1]$] tack T_2 "::" K_2, Gamma tack lambda X "::" K_1.T_2 "::" K_1 => K_2) quad ("K-Abs") $
$ frac(Gamma tack T_1 "::" K_(11) => K_(12) quad Gamma tack T_2 "::" K_(11), Gamma tack T_1 thin T_2 "::" K_(12)) quad ("K-App") $
$ frac(Gamma tack T_1 "::" * quad Gamma tack T_2 "::" *, Gamma tack T_1 -> T_2 "::" *) quad ("K-Arrow") $
$ frac(Gamma"," X #added[$"<:" T_1$] tack T_2 "::" *, Gamma tack forall X #added[$"<:" T_1$] .T_2 "::" *) quad ("K-All") $
#section[类型等价][$S equiv T$]
$ T equiv T quad ("Q-Refl") $
$ frac(T equiv S, S equiv T) quad ("Q-Symm") $
$ frac(S equiv U quad U equiv T, S equiv T) quad ("Q-Trans") $
$ frac(S_1 equiv T_1 quad S_2 equiv T_2, S_1 -> S_2 equiv T_1 -> T_2) quad ("Q-Arrow") $
$ frac(#added[$S_1 equiv T_1$] quad S_2 equiv T_2, forall X #added[$"<:" S_1$] .S_2 equiv forall X #added[$"<:" T_1$] .T_2) quad ("Q-All") $
$ frac(S_2 equiv T_2, lambda X "::" K_1.S_2 equiv lambda X "::" K_1.T_2) quad ("Q-Abs") $
$ frac(S_1 equiv T_1 quad S_2 equiv T_2, S_1 thin S_2 equiv T_1 thin T_2) quad ("Q-App") $
$ ( lambda X "::" K_(11).T_(12)) thin T_2 equiv [X |-> T_2]T_(12) quad ("Q-AppAbs") $
#section[子类型][$Gamma tack S "<:" T$]
$ frac(Gamma tack S "<:" U quad Gamma tack U "<:" T quad #added[$Gamma tack U "::" K$], Gamma tack S "<:" T) quad ("S-Trans") $
$ frac(#added[$Gamma tack S "::" *$], Gamma tack S "<:" "Top") quad ("S-Top") $
$ frac(Gamma tack T_1 "<:" S_1 quad Gamma tack S_2 "<:" T_2, Gamma tack S_1 -> S_2 "<:" T_1 -> T_2) quad ("S-Arrow") $
$ frac(X "<:" T in Gamma, Gamma tack X "<:" T) quad ("S-TVar") $
$ frac(#added[$Gamma tack U_1 "::" K_1$] quad Gamma"," X "<:" U_1 tack S_2 "<:" T_2, Gamma tack forall X "<:" U_1.S_2 "<:" forall X "<:" U_1.T_2) quad ("S-All") $
$ #added[$display(frac(Gamma"," X "<:" "Top"[K_1] tack S_2 "<:" T_2, Gamma tack lambda X "::" K_1.S_2 "<:" lambda X "::" K_1.T_2))$] quad ("S-Abs") $
$ #added[$display(frac(Gamma tack S_1 "<:" T_1 quad Gamma tack S_1 thin U "::" K quad Gamma tack T_1 thin U "::" K, Gamma tack S_1 thin U "<:" T_1 thin U))$] quad ("S-App") $
$ #added[$display(frac(Gamma tack S "::" K quad Gamma tack T "::" K quad S equiv T, Gamma tack S "<:" T))$] quad ("S-Eq") $
#section[定型][$Gamma tack t : T$]
$ frac(x : T in Gamma, Gamma tack x : T) quad ("T-Var") $
$ frac(Gamma tack T_1 "::" * quad Gamma"," x : T_1 tack t_2 : T_2, Gamma tack lambda x : T_1.t_2 : T_1 -> T_2) quad ("T-Abs") $
$ frac(Gamma tack t_1 : T_(11) -> T_(12) quad Gamma tack t_2 : T_(11), Gamma tack t_1 thin t_2 : T_(12)) quad ("T-App") $
$ frac(Gamma"," X #added[$"<:" T$] tack t_2 : T_2, Gamma tack lambda X #added[$"<:" T$] .t_2 : forall X #added[$"<:" T$] .T_2) quad ("T-TAbs") $
$ frac(Gamma tack t_1 : forall X #added[$"<:" T_(11)$] .T_(12) quad #added[$Gamma tack T_2 "<:" T_(11)$], Gamma tack t_1 thin [T_2] : [X |-> T_2]T_(12)) quad ("T-TApp") $
$ frac(Gamma tack t : S quad Gamma tack S "<:" T quad #added[$Gamma tack T "::" *$], Gamma tack t : T) quad ("T-Sub") $
]

== 31.3　性质 <tapl-31-3>

针对该系统（的一个相近变体），关于 $F^omega_(<:)$ 基本性质（包括归约保持类型、进展性与最小定型）的证明可参阅本章开头所引文献。这些证明固然要处理子类型、有界量化和类型算子各自引发的所有问题，但除此之外，当我们尝试给出另一套语法制导的子类型规则表述时，还会遭遇一项显著的新困难：在子类型推导中，不仅类型变量规则与传递性的结合可能必不可少（如 §28.3 所见），类型等价（规则 S-Eq）与传递性的结合同样可能必不可少。

例如，在上下文 $Γ = X "<:" "Top" , F "<:" λ Y . Y$ 中，$Γ ⊢ F thin X "<:" X$ 可如下证明（省略 kinding）：

#derivation(
  infer($Gamma tack F thin X "<:" X$, name: [S-Trans],
    infer($Gamma tack F thin X "<:" (lambda Y . Y) thin X$, name: [S-App],
      infer($Gamma tack F "<:" lambda Y . Y$, name: [S-TVar])),
    infer($Gamma tack (lambda Y . Y) thin X "<:" X$, name: [S-Eq]))
)

此外，简单地将所有类型表达式归约到正规形，也无法绕开这种相互作用，因为表达式 $F thin X$#footnote[译注：原书此处误印为 `F A`，结合上下文 `Γ = X<:Top, F<:λY.Y` 订正为 $F thin X$。]本身并非可约式——只有在子类型检查期间对变量 $F$ 执行 *promotion*、将其代换为上界 $λ Y . Y$ 时，它才变成可约式 $(λ Y . Y) thin X$。解决之道是在子类型检查伊始先对类型表达式做一次正规化，随后在 promotion 操作期间按需重新正规化。

== 31.4　注记 <tapl-31-4>

$F^omega_(<:)$ 背后的许多思想源自 Cardelli，特别是他的论文《结构子类型与幂类型的概念》（1988a）；将子类型关系扩展到类型算子的做法则由 Cardelli（1990）和 Mitchell（1990a）发展起来。Cardelli 和 Longo（1991）利用部分等价关系给出了一个早期语义模型。Compagnoni 和 Pierce（1996）为加入交类型的 $F^omega_(<:)$ 扩充给出了模型。Bruce 和 Mitchell（1992）给出了一个更强的包含递归类型的模型；相关模型亦可见 Abadi 和 Cardelli（1996）。

本章所给 $F^omega_(<:)$ 变体的基本元理论性质由 Pierce 和 Steffen（1994）证明；Compagnoni（1994）也独立完成了证明，并且采用了更为巧妙的技巧，简化了其中一项主要论证。Abadi 和 Cardelli（1996）同样运用了 Compagnoni 的技术，处理了一个以他们的对象演算而非 λ 演算为核心项语言的 $F^omega_(<:)$ 变体。

倘若细化 kind 系统以追踪类型算子的*极性*，便可推广类型算子之间的逐点子类型定义，允许不同算子应用于不同实参所得的类型之间建立子类型关系（$F thin S "<:" G thin T$）。若每当 $S "<:" T$ 时都有 $F thin S "<:" F thin T$，称算子 $F$ *协变*；若每当 $S "<:" T$ 时都有 $F thin T "<:" F thin S$，则称 $F$ *逆变*。若引入如下两条子类型规则来刻画这两种性质：

$ frac(Gamma tack S "<:" T quad F "协变", Gamma tack F thin S "<:" F thin T) $

$ frac(Gamma tack S "<:" T quad F "逆变", Gamma tack F thin T "<:" F thin S) $

那么只要 $F "<:" G$、$S "<:" T$ 且 $G$ 协变，由传递性即可推得 $F thin S "<:" G thin T$。为使这套机制运转起来，还需要为类型变量标上极性，并限制高阶量词使其仅在具有特定极性的算子上取值。Cardelli（1990）、Steffen（1998）以及 Duggan 和 Compagnoni（1999）均研究过带极性的 $F^omega_(<:)$ 版本。

本章所用 $F^omega_(<:)$ 表述的另一种可能推广，是将无界类型算子 $λ X "::" K_1 . T_2$ 推广为*有界类型算子* $λ X "<:" T_1 . T_2$。这一步颇具吸引力，因为它正契合我们在 System F 中引入子类型构造 $F_(<:)$ 时将量词推广为有界量词的思路。但另一方面，它也会显著增加系统的复杂度，因为 kind 系统必须随之推广以纳入形如 $∀ X "<:" T_1 . K_2$ 的 kind；而这又会在 kinding 规则与子类型规则之间引入相互依赖，需要下一番大工夫才能理清。详见 Compagnoni 和 Goguen（1997a，1997b）。

Chen 和 Longo（1996）以及 Zwanenburg（1999）研究了带依赖类型的 $F^omega_(<:)$ 扩充。
