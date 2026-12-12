#import "figures/rules.typ": rule-figure, section

= 第 22 章　类型重建 <tapl-22>

迄今所见各种演算的类型检查算法都依赖显式类型标注——尤其要求在 λ 抽象上标明参数类型。本章将给出一个更强大的*类型重建*算法，能够为省略了部分乃至全部标注的项计算*主类型*。ML、Haskell 等语言的核心都采用了类似算法。#footnote[本章研究的系统是简单类型 λ 演算（图 9-1），带有布尔值（图 8-1）、自然数（图 8-2）和无穷多个基类型（图 11-1）。对应的 OCaml 实现是 `recon` 和 `fullrecon`。]

将类型重建与其他语言特性结合起来往往颇为微妙，尤其是记录和子类型都会带来不小的挑战。为简单起见，这里只讨论简单类型中的类型重建；§22.8 给出了关于其他组合的延伸阅读指引。

== 22.1　类型变量与代换 <tapl-22-1>

在前面几章的某些演算里，我们假设类型的集合包含无穷多个*未解释的*基类型（§11.1）。与 `Bool`、`Nat` 等有解释的基类型不同，这些类型没有引入或消去项的运算；直观地说，它们只是某些特定类型的占位符，我们并不关心这些类型究竟是什么。本章将探讨这样的问题：“若把项 $t$ 中的占位符 $X$ 实例化为具体类型 `Bool`，所得项是否可定型？”换言之，我们将把未解释的基类型视作*类型变量*，既可以用其他类型*代换*它们，也可以将它们*实例化*为其他类型。

为便于本章的技术论述，我们将用类型代换类型变量的操作分为两部分：一是*描述*从类型变量到类型的映射 $sigma$，称为*类型代换*；二是将该映射*作用*于某个具体类型 $T$，得到实例 $sigma T$。例如，可以定义 $sigma = [X |-> "Bool"]$，再将其作用于类型 $X -> X$，得到 $sigma(X -> X) = "Bool" -> "Bool"$。

*22.1.1　定义*　形式上，*类型代换*（明确所指为类型时简称*代换*）是从类型变量到类型的有限映射。例如，$[X |-> T, Y |-> U]$ 表示分别将 $X$ 映到 $T$、将 $Y$ 映到 $U$ 的代换。记 $"dom"(sigma)$ 为出现在 $sigma$ 各序对左端的类型变量集合，记 $"range"(sigma)$ 为出现在右端的类型集合。注意，同一变量可以既出现在代换的定义域中，又出现在值域的类型里。与项代换一样，这种情况下各个代换子句应当同时应用；例如 $[X |-> "Bool", Y |-> X -> X]$ 把 $X$ 映到 `Bool`，把 $Y$ 映到 $X -> X$，而不会把 $Y$ 映到 $"Bool" -> "Bool"$。

代换作用于类型的定义很直观：

$ sigma(X) &= cases(T "　若" (X |-> T) in sigma, X "　若" X in.not "dom"(sigma)) \
  sigma("Nat") &= "Nat" \
  sigma("Bool") &= "Bool" \
  sigma(T_1 -> T_2) &= sigma T_1 -> sigma T_2. $

注意，执行类型代换时无需为避免变量捕获采取特别措施，因为当前的类型表达式语言中还没有能*绑定*类型变量的构造（第 23 章将引入这类构造）。类型代换可按如下方式逐点扩展到上下文：

$ sigma (x_1:T_1, dots, x_n:T_n) = (x_1:sigma T_1, dots, x_n:sigma T_n). $

类似地，把代换作用于项 $t$，就是将它作用于 $t$ 的类型标注中出现的所有类型。

若 $sigma$ 和 $gamma$ 是代换，以 $sigma compose gamma$ 记按如下方式复合而成的代换：

$ sigma compose gamma = mat(delim: "[", align: #left,
    X |-> sigma(T), quad "对每个" (X |-> T) in gamma;
    X |-> T, quad "对每个" (X |-> T) in sigma "且" X in.not "dom"(gamma)
  ) $

注意 $(sigma compose gamma)S = sigma(gamma S)$。□

类型代换有一项关键性质：它保持类型断言的有效性——若含有类型变量的项是良类型的，则它的所有代换实例也都是良类型的。

*22.1.2　定理〔类型代换保持定型〕*　若 $sigma$ 是任意类型代换，且 $Gamma tack.r t : T$，则 $sigma Gamma tack.r sigma t : sigma T$。□

*证明*　直接对定型推导作归纳。□

== 22.2　看待类型变量的两种方式 <tapl-22-2>

设项 $t$ 含有类型变量，与之关联的上下文 $Gamma$ 也可能含有类型变量。关于 $t$，我们可以提出两个截然不同的问题：

+ “$t$ 的*所有*代换实例都是良类型的吗？”即是否对每个 $sigma$ 都存在 $T$ 使得 $sigma Gamma tack.r sigma t : T$？
+ “$t$ 是否存在*某个*良类型的代换实例？”即能否找到 $sigma$，使得对某个 $T$ 有 $sigma Gamma tack.r sigma t : T$？

按照第一种观点，在类型检查期间应让类型变量*保持抽象*，从而确保良类型项无论日后以何种具体类型代换其类型变量，都能正确运行。例如，项

```
λf:X→X. λa:X. f (f a);
```

的类型是 `(X→X)→X→X`，每当用具体类型 $T$ 代换 $X$，实例 `λf:T→T. λa:T. f (f a)` 也都是良类型的。以这种方式令类型变量保持抽象，便导向了*参数多态*——在这里，类型变量用来刻画这样一个事实：同一个项可以在许多具体语境中以不同的具体类型使用。本章稍后（§22.7）将回到参数多态，第 23 章还将更深入地探讨。

按照第二种观点，原项 $t$ 本身甚至可能并非良类型；我们想知道的是，能否通过为部分类型变量选取适当的值，将其*实例化*为良类型项。例如，项

```
λf:Y. λa:X. f (f a);
```

按原样无法定型，但若用 `Nat→Nat` 代换 $Y$、用 `Nat` 代换 $X$，便得到 `λf:Nat→Nat. λa:Nat. f (f a)`，其类型为 `(Nat→Nat)→Nat→Nat`。或者，只需用 `X→X` 代换 $Y$，即可得到 `λf:X→X. λa:X. f (f a)`，它虽然仍含有类型变量，却已是良类型的。事实上，它是 `λf:Y. λa:X. f (f a)` 的一个*最一般实例*：在能得到良类型项的前提下，它对类型变量的取值作出了最少的限定。

寻找类型变量的有效实例化，引出了*类型重建*（有时称为*类型推断*）的思想：由编译器帮助补全程序员省略的类型信息。走到极致，我们可以像 ML 那样允许程序员省略*全部*类型标注，直接以纯粹的无类型 λ 演算语法编写程序。语法分析时，给每个无标注的 λ 抽象 $lambda x.t$ 标上一个类型变量，得到 $lambda x:X.t$，其中 $X$ 不同于程序中所有其他抽象上的类型变量；然后执行类型重建，为这些变量找出能使项通过类型检查的最一般取值。（引入 ML 的 let 多态后，情况会稍显复杂；§22.6 和 §22.7 将回到这一点。）

为使类型重建形式化，我们需要一种简练的说法，来描述在项及其上下文中用类型代换类型变量、以得到有效类型断言的各种方式。#footnote[这些基本定义也有其他组织方式。一种是使用 Kirchner 和 Jouannaud（1990）提出的通用机制“存在合一对象（existential unificand）”，取代图 22-1 约束生成规则中分别给出的新鲜性条件。另一种可能的改进由 Rémy（1992a、1992b 长版，以及 1998 第 5 章）采用，将类型断言本身当作合一对象：从三元组 $(Gamma, t, T)$ 出发（三个分量均可含类型变量），寻找使 $sigma Gamma tack.r sigma(t) : sigma(T)$ 成立的代换 $sigma$，也就是使模式类型断言 $Gamma tack.r t : T$ *合一*的代换。]

*22.2.1　定义*　设 $Gamma$ 是上下文，$t$ 是项。$(Gamma, t)$ 的一个*解*是满足 $sigma Gamma tack.r sigma t : T$ 的序对 $(sigma, T)$。□

*22.2.2　例*　令 $Gamma = f:X, a:Y$，$t = f thin a$，则

```
([X ↦ Y→Nat], Nat)                 ([X ↦ Y→Z], Z)
([X ↦ Y→Z, Z ↦ Nat], Z)            ([X ↦ Y→Nat→Nat], Nat→Nat)
([X ↦ Nat→Nat, Y ↦ Nat], Nat)
```

全都是 $(Gamma, t)$ 的解。 □

*22.2.3　习题〔★，↛〕*　在空上下文中，为项 `λx:X. λy:Y. λz:Z. (x z) (y z)` 找出三个不同的解。□

== 22.3　基于约束的定型 <tapl-22-3>

下面给出一个算法：输入项 $t$ 和上下文 $Gamma$，计算出一组约束——即类型表达式之间的等式（可能包含类型变量），$(Gamma, t)$ 的任何解都必须满足它们。这个算法背后的直观想法与普通类型检查算法基本相同，唯一的区别在于它并不当场*检查*约束，而是先将其*记录*下来留待后续处理。例如，遇到应用 $t_1 thin t_2$ 且已知 $Gamma tack.r t_1 : T_1$、$Gamma tack.r t_2 : T_2$ 时，普通算法会检查 $T_1$ 是否形如 $T_2 -> T_(12)$ 并返回 $T_(12)$ 作为应用的类型；而这里则选取一个新鲜类型变量 $X$，记录约束 $T_1 = T_2 -> X$，并返回 $X$ 作为应用的类型。

*22.3.1　定义*　*约束集* $C$ 是一组等式 ${S_i = T_i^(i in 1..n)}$。若代换实例 $sigma S$ 与 $sigma T$ 相同，则称代换 $sigma$ 使等式 $S = T$ *合一*。若 $sigma$ 使 $C$ 中的每个等式合一，则称 $sigma$ *合一*（或*满足*）$C$，也称 $sigma$ 为 $C$ 的*合一子*。□

*22.3.2　定义*　图 22-1 的规则定义了*约束定型关系* $Gamma tack.r t : T bar.v_cal(X) C$。非形式地说，$Gamma tack.r t : T bar.v_cal(X) C$ 可读作“每当约束 $C$ 得到满足时，在假设 $Gamma$ 下，项 $t$ 具有类型 $T$”。在规则 CT-App 中，用 $italic("FV")(T)$ 表示 $T$ 中提及的所有类型变量组成的集合。

下标 $cal(X)$ 用来记录各个子推导引入的类型变量，以确保不同子推导创建的新鲜变量确实互不相同。初读这些规则时，不妨先忽略这些下标及涉及它们的所有前提。重读时请注意，这些标注和前提保证了两件事：其一，每当推导的最后一条规则选取一个类型变量，它必与各子推导中选取过的所有变量不同；其二，每当规则涉及两个或更多子推导，这些子推导选取的变量集合必须互不相交。还要注意，这些条件决不会妨碍我们为给定项构造推导，它们只是阻止我们在同一推导的两处把同一个名字当作“新鲜”变量使用。由于类型变量名有无穷多个，总能找到满足新鲜性要求的取法。（实际生成约束时，可以让所有新引入的名字都避开整个输入 $Gamma, t$ 中出现过的类型变量。）#footnote[译注：严格说来，图 22-1 中多前提规则的新鲜性条件尚不完备。规则 CT-App 仅要求 $cal(X)_1 inter cal(X)_2 = cal(X)_1 inter italic("FV")(T_2) = cal(X)_2 inter italic("FV")(T_1) = emptyset$，遗漏了 $cal(X)_1 inter italic("FV")(C_2) = cal(X)_2 inter italic("FV")(C_1) = emptyset$（或更强地 $cal(X)_1 inter italic("FV")(t_2) = cal(X)_2 inter italic("FV")(t_1) = emptyset$）；规则 CT-If 仅要求 $cal(X)_1, cal(X)_2, cal(X)_3$ 两两不交，遗漏了各 $cal(X)_i$ 与其他子推导的 $italic("FV")(T_j)$、$italic("FV")(C_j)$ 及 $italic("FV")(t_j)$（$i != j$）均不相交。若不补足这些条件（或在定理 22.3.7 中额外假设全局新鲜性 $cal(X) inter italic("FV")(Gamma, t) = emptyset$），某个子推导引入的“新鲜”变量可能与另一子项中原本自由出现的类型变量冲突，从而破坏完备性定理 22.3.7。上一句括注也是译者所加，给出满足这种全局新鲜性的一种取法。]

#rule-figure("22-1", [约束定型规则], [], breakable: true)[
#section[约束定型][$Gamma tack t : T bar.v_cal(X) C$]
$ frac(x : T in Gamma, Gamma tack.r x : T bar.v_emptyset {}) quad ("CT-Var") $
$ frac(Gamma comma x : T_1 tack.r t_2 : T_2 bar.v_cal(X) C, Gamma tack.r lambda x : T_1 . t_2 : T_1 -> T_2 bar.v_cal(X) C) quad ("CT-Abs") $
$ frac(Gamma tack.r t_1 : T_1 bar.v_(cal(X)_1) C_1 quad Gamma tack.r t_2 : T_2 bar.v_(cal(X)_2) C_2 \ cal(X)_1 inter cal(X)_2 = cal(X)_1 inter italic("FV")(T_2) = cal(X)_2 inter italic("FV")(T_1) = emptyset \ X " 未出现在 " cal(X)_1 comma cal(X)_2 comma T_1 comma T_2 comma C_1 comma C_2 comma Gamma comma t_1 comma t_2 " 中" \ C' = C_1 union C_2 union {T_1 = T_2 -> X}, Gamma tack.r t_1 thin t_2 : X bar.v_(cal(X)_1 union cal(X)_2 union {X}) C') quad ("CT-App") $
$ Gamma tack.r 0 : "Nat" bar.v_emptyset {} quad ("CT-Zero") $
$ frac(Gamma tack.r t_1 : T bar.v_cal(X) C quad C' = C union {T = "Nat"}, Gamma tack.r "succ" thin t_1 : "Nat" bar.v_cal(X) C') quad ("CT-Succ") $
$ frac(Gamma tack.r t_1 : T bar.v_cal(X) C quad C' = C union {T = "Nat"}, Gamma tack.r "pred" thin t_1 : "Nat" bar.v_cal(X) C') quad ("CT-Pred") $
$ frac(Gamma tack.r t_1 : T bar.v_cal(X) C quad C' = C union {T = "Nat"}, Gamma tack.r "iszero" thin t_1 : "Bool" bar.v_cal(X) C') quad ("CT-IsZero") $
$ Gamma tack.r "true" : "Bool" bar.v_emptyset {} quad ("CT-True") $
$ Gamma tack.r "false" : "Bool" bar.v_emptyset {} quad ("CT-False") $
$ frac(Gamma tack.r t_1 : T_1 bar.v_(cal(X)_1) C_1 \ Gamma tack.r t_2 : T_2 bar.v_(cal(X)_2) C_2 quad Gamma tack.r t_3 : T_3 bar.v_(cal(X)_3) C_3 \ cal(X)_1 comma cal(X)_2 comma cal(X)_3 " 两两不交" \ C' = C_1 union C_2 union C_3 union {T_1 = "Bool" comma T_2 = T_3}, Gamma tack.r "if" thin t_1 thin "then" thin t_2 thin "else" thin t_3 : T_2 bar.v_(cal(X)_1 union cal(X)_2 union cal(X)_3) C') quad ("CT-If") $
]

自下而上阅读，约束定型规则确定了一个直接的过程：给定 $Gamma$ 和 $t$，算出 $T$ 和 $C$（以及 $cal(X)$），使 $Gamma tack.r t : T bar.v_cal(X) C$。不过，与简单类型 λ 演算的普通定型算法不同，这个算法永不失败——也就是说，对每一对 $Gamma$ 和 $t$（只要 $t$ 的自由变量都在 $Gamma$ 中有绑定）#footnote[译注：括注为译者所加：若 $t$ 含有 $Gamma$ 中没有绑定的自由变量，CT-Var 就无法应用。]，总存在这样的 $T$ 和 $C$，而且 $T$ 和 $C$ 由 $Gamma$ 与 $t$ 唯一确定。（严格地说，只有在“模去新鲜名字的选取”的意义下，这个算法才是确定的；习题 22.3.9 将回到这一点。）为简化下文记号，我们有时会略去 $cal(X)$，简记作 $Gamma tack.r t : T bar.v C$。□

*22.3.3　习题〔★，↛〕*　构造一个约束定型推导，使其结论形如

$ tack.r lambda x:X. lambda y:Y. lambda z:Z. (x thin z)(y thin z) : S bar.v_cal(X) C, $

其中 $S$、$cal(X)$ 和 $C$ 为适当的类型、变量集与约束集。□

约束定型关系的思路在于：给定项 $t$ 和上下文 $Gamma$，要检查 $t$ 在 $Gamma$ 下是否可定型，可以先收集 $t$ 具有类型所必须满足的约束 $C$，同时得到一个与 $C$ 共享变量的结果类型 $S$，用这些变量刻画 $t$ 的各种可能类型。接着，要为 $t$ 求解，只需寻找满足 $C$（即把 $C$ 中所有等式都变成恒等式）的代换 $sigma$；对每个这样的 $sigma$，类型 $sigma S$ 都是 $t$ 的一个可能类型。若找不到满足 $C$ 的代换，便可知无法将 $t$ 实例化为可定型的项。

例如，对项 $t = lambda x:X -> Y. x thin 0$，算法生成的约束集是 ${X -> Y = "Nat" -> Z}$，相应的结果类型是 $(X -> Y) -> Z$。代换 $sigma = [X |-> "Nat", Z |-> "Bool", Y |-> "Bool"]$ 将等式 $X -> Y = "Nat" -> Z$ 变为恒等式，因此可知 $sigma((X -> Y) -> Z)$，即 $("Nat" -> "Bool") -> "Bool"$，是 $t$ 的一个可能类型。

下面的定义将这一想法形式化。

*22.3.4　定义*　设 $Gamma tack.r t : S bar.v C$。$(Gamma, t, S, C)$ 的一个*解*是使得 $sigma$ 满足 $C$ 且 $sigma S = T$ 的序对 $(sigma, T)$。□

下一节将从算法角度探讨如何求出合一给定约束集 $C$ 的代换。不过在此之前，我们应先检验约束定型算法在适当意义上确实与原来的声明式定型关系相对应。

给定上下文 $Gamma$ 和项 $t$，我们有两种不同方式来刻画如何实例化 $Gamma$ 和 $t$ 中的类型变量以得到有效的定型：

+ ［声明式］取定义 22.2.1 意义下 $(Gamma, t)$ 的全体解；
+ ［算法式］借助约束定型关系，先求出满足 $Gamma tack.r t : S bar.v C$ 的 $S$ 和 $C$，再取 $(Gamma, t, S, C)$ 的解集。

我们分两步证明这两种刻画等价。首先证明 $(Gamma, t, S, C)$ 的每个解也都是 $(Gamma, t)$ 的解（定理 22.3.5）；接着证明，为约束生成过程中引入的类型变量赋予适当的值，即可把 $(Gamma, t)$ 的每个解*扩充*为 $(Gamma, t, S, C)$ 的解（定理 22.3.7）。

*22.3.5　定理〔约束定型的可靠性〕*　设 $Gamma tack.r t : S bar.v C$。若 $(sigma, T)$ 是 $(Gamma, t, S, C)$ 的解，则它也是 $(Gamma, t)$ 的解。□

在论证的这个方向上，新鲜变量集 $cal(X)$ 居于次要地位，可以略去。

*证明*　对给定的 $Gamma tack.r t : S bar.v C$ 的约束定型推导作归纳，按最后使用的规则分情形讨论。

- *CT-Var*　$t = x$，$x:S in Gamma$，$C = {}$。已知 $(sigma, T)$ 是 $(Gamma, t, S, C)$ 的解；由于 $C$ 为空，这仅意味着 $sigma S = T$。由 T-Var 立即得 $sigma Gamma tack.r x : T$，即所要证。
- *CT-Abs*　$t = lambda x:T_1. t_2$，$S = T_1 -> S_2$，$Gamma, x:T_1 tack.r t_2 : S_2 bar.v C$。已知 $(sigma, T)$ 是 $(Gamma, t, S, C)$ 的解，即 $sigma$ 合一 $C$ 且 $T = sigma S = sigma T_1 -> sigma S_2$。于是 $(sigma, sigma S_2)$ 是 $((Gamma, x:T_1), t_2, S_2, C)$ 的解。由归纳假设，$(sigma, sigma S_2)$ 是 $((Gamma, x:T_1), t_2)$ 的解，即 $sigma Gamma, x:sigma T_1 tack.r sigma t_2 : sigma S_2$。由 T-Abs 得 $sigma Gamma tack.r lambda x:sigma T_1. sigma t_2 : sigma T_1 -> sigma S_2 = sigma(T_1 -> S_2) = T$，即所要证。
- *CT-App*　$t = t_1 thin t_2$，$S = X$，$Gamma tack.r t_1 : S_1 bar.v C_1$，$Gamma tack.r t_2 : S_2 bar.v C_2$，$C = C_1 union C_2 union {S_1 = S_2 -> X}$。依定义，$sigma$ 合一 $C_1$ 和 $C_2$，且 $sigma S_1 = sigma(S_2 -> X)$。故 $(sigma, sigma S_1)$ 和 $(sigma, sigma S_2)$ 分别是 $(Gamma, t_1, S_1, C_1)$ 和 $(Gamma, t_2, S_2, C_2)$ 的解。由归纳假设，$sigma Gamma tack.r sigma t_1 : sigma S_1$ 且 $sigma Gamma tack.r sigma t_2 : sigma S_2$。因为 $sigma S_1 = sigma S_2 -> sigma X$，所以 $sigma Gamma tack.r sigma t_1 : sigma S_2 -> sigma X$；再由 T-App 即得 $sigma Gamma tack.r sigma(t_1 thin t_2) : sigma X = T$。
- *其余情形*　类似。□

证明约束定型相对于普通定型关系的*完备性*要更为微妙一些，因为必须仔细处理新鲜变量名。

*22.3.6　定义*　记 $sigma without cal(X)$ 为在 $cal(X)$ 中所有变量上均无定义、而在其余变量上与 $sigma$ 相同的代换。□

*22.3.7　定理〔约束定型的完备性〕*　设 $Gamma tack.r t : S bar.v_cal(X) C$。若 $(sigma, T)$ 是 $(Gamma, t)$ 的解，且 $"dom"(sigma) inter cal(X) = emptyset$，则存在 $(Gamma, t, S, C)$ 的解 $(sigma', T)$，使得 $sigma' without cal(X) = sigma$。□

*证明*　对给定的约束定型推导作归纳。

- *CT-Var*　$t = x$，$x:S in Gamma$。由 $(sigma, T)$ 是 $(Gamma, x)$ 的解及定型关系的反演引理（9.3.1），得 $T = sigma S$。于是 $(sigma, T)$ 也是 $(Gamma, x, S, {})$ 的解。
- *CT-Abs*　$t = lambda x:T_1. t_2$，$Gamma, x:T_1 tack.r t_2 : S_2 bar.v_cal(X) C$，$S = T_1 -> S_2$。由 $(sigma, T)$ 是 $(Gamma, lambda x:T_1. t_2)$ 的解及反演引理，存在某个 $T_2$，使得 $sigma Gamma, x:sigma T_1 tack.r sigma t_2 : T_2$ 且 $T = sigma T_1 -> T_2$。由归纳假设，存在 $((Gamma, x:T_1), t_2, S_2, C)$ 的解 $(sigma', T_2)$，满足 $sigma' without cal(X) = sigma$。由于 $cal(X)$ 不包含 $T_1$ 中的任何类型变量，故 $sigma' T_1 = sigma T_1$，从而 $sigma' S = sigma'(T_1 -> S_2) = sigma T_1 -> sigma' S_2 = sigma T_1 -> T_2 = T$。因此 $(sigma', T)$ 是 $(Gamma, lambda x:T_1. t_2, T_1 -> S_2, C)$ 的解。
- *CT-App*　$t = t_1 thin t_2$，$Gamma tack.r t_i : S_i bar.v_(cal(X)_i) C_i$（$i = 1, 2$），其中 $cal(X)_1 inter cal(X)_2 = emptyset$，$cal(X)_1 inter italic("FV")(S_2) = emptyset$，$cal(X)_2 inter italic("FV")(S_1) = emptyset$，$X$ 未在 $cal(X)_1, cal(X)_2, S_1, S_2, C_1, C_2, Gamma, t_1, t_2$ 中出现，$S = X$，$cal(X) = cal(X)_1 union cal(X)_2 union {X}$，且 $C = C_1 union C_2 union {S_1 = S_2 -> X}$。

  由 $(sigma, T)$ 是 $(Gamma, t_1 thin t_2)$ 的解及反演引理可知，对某个 $T_1$ 有 $sigma Gamma tack.r sigma t_1 : T_1 -> T$ 且 $sigma Gamma tack.r sigma t_2 : T_1$。由归纳假设，存在 $(Gamma, t_1, S_1, C_1)$ 的解 $(sigma_1, T_1 -> T)$ 以及 $(Gamma, t_2, S_2, C_2)$ 的解 $(sigma_2, T_1)$，满足 $sigma_1 without cal(X)_1 = sigma = sigma_2 without cal(X)_2$。我们须构造代换 $sigma'$，使之满足：（1）$sigma' without cal(X) = sigma$；（2）$sigma' X = T$；（3）$sigma'$ 合一 $C_1$ 和 $C_2$；（4）$sigma'$ 合一 ${S_1 = S_2 -> X}$，即 $sigma' S_1 = sigma' S_2 -> sigma' X$。如下定义 $sigma'$：

  $ sigma' = mat(delim: "[", align: #left,
      Y |-> U, quad "若" Y in.not cal(X) "且" (Y |-> U) in sigma;
      Y_1 |-> U_1, quad "若" Y_1 in cal(X)_1 "且" (Y_1 |-> U_1) in sigma_1;
      Y_2 |-> U_2, quad "若" Y_2 in cal(X)_2 "且" (Y_2 |-> U_2) in sigma_2;
      X |-> T,
    ) $

  条件（1）与（2）显然成立。（3）成立是因为 $cal(X)_1$ 与 $cal(X)_2$ 互不重叠。#footnote[译注：此处仅有 $cal(X)_1 inter cal(X)_2 = emptyset$ 尚不足以保证 $sigma'$ 合一 $C_1$ 与 $C_2$，还需要 $cal(X)_1 inter italic("FV")(C_2) = cal(X)_2 inter italic("FV")(C_1) = emptyset$（见定义 22.3.2 译注），以确保 $sigma'$ 在 $C_1$ 上与 $sigma_1$ 一致、在 $C_2$ 上与 $sigma_2$ 一致。]为验证（4），先注意新鲜性附加条件保证了 $italic("FV")(S_1) inter (cal(X)_2 union {X}) = emptyset$，因而 $sigma' S_1 = sigma_1 S_1$；同理，$sigma' S_2 = sigma_2 S_2$。由此计算得 $sigma' S_1 = sigma_1 S_1 = T_1 -> T = sigma_2 S_2 -> T = sigma' S_2 -> sigma' X = sigma'(S_2 -> X)$。
- *其余情形*　类似。□

*22.3.8　推论*　设 $Gamma tack.r t : S bar.v_cal(X) C$，且 $cal(X) inter italic("FV")(Gamma, t) = emptyset$（即推导引入的变量均未出现在输入上下文与项中）。那么 $(Gamma, t)$ 有解当且仅当 $(Gamma, t, S, C)$ 有解。□

*证明*　设 $(sigma, T)$ 是 $(Gamma, t)$ 的解。由于 $cal(X)$ 中的变量均未在 $Gamma$ 和 $t$ 中出现，从 $sigma$ 中删去这些变量的映射（即取 $sigma without cal(X)$）仍得到 $(Gamma, t)$ 的解；对其应用定理 22.3.7，即得 $(Gamma, t, S, C)$ 的一个解。反方向由定理 22.3.5 直接可得。#footnote[译注：原书推论没有 $cal(X) inter italic("FV")(Gamma, t) = emptyset$ 这一假设，证明也只有一句“由定理 22.3.5 和 22.3.7 可得”。假设按作者勘误补入；证明中从 $sigma$ 删去 $cal(X)$ 上的映射、再应用定理 22.3.7 的论证为译者补出。]□

*22.3.9　习题〔推荐，★★★〕*　在生产级编译器中，CT-App 里非确定性地选取新鲜类型变量名的操作，通常会替换为调用一个*函数*：每次调用它都生成一个新的类型变量，与它所生成的所有其他名字不同，也与待检查项或上下文中显式提及的所有类型变量不同。这类全局“`gensym`”操作通过修改隐藏全局变量的副作用工作，难以做形式推理。不过，我们可以把一串未用过的变量名依次“贯穿”于约束生成规则之中，以相当准确且在数学上更易处理的方式模拟其行为。

以 $F$ 表示一串互异的类型变量名。把约束生成关系 $Gamma tack.r t : T bar.v_cal(X) C$ 改记为 $Gamma scripts(tack.r)_F t : T bar.v_(F') C$，其中 $Gamma, F, t$ 为算法输入，$T, F', C$ 为输出。每当需要新鲜类型变量时，算法取走 $F$ 的首元素，并将剩余序列作为 $F'$ 返回。请写出该算法的各条规则，并证明它们在适当意义上等价于原来的约束生成规则。□

*22.3.10　习题〔推荐，★★〕*　用 ML 实现习题 22.3.9 的算法。用以下数据类型表示类型：

```ocaml
type ty =
    TyBool
  | TyArr of ty * ty
  | TyId of string
  | TyNat
```

用 `type constr = (ty * ty) list` 表示约束集。此外，还需要一种方式来表示新鲜变量名的无穷序列。实现方法很多，下面借助递归数据类型给出一种相当直接的做法：

```ocaml
type nextuvar = NextUVar of string * uvargenerator
and uvargenerator = unit -> nextuvar

let uvargen =
  let rec f n () = NextUVar("?X_" ^ string_of_int n, f (n+1))
  in f 0
```

也就是说，`uvargen` 是一个函数：以 `()` 为参数调用它时，返回形如 `NextUVar(x,f)` 的值，其中 `x` 是新鲜类型变量名，`f` 是另一个同形式的函数。□

*22.3.11　习题〔★★〕*　说明如何扩充约束生成算法，以处理一般递归函数定义（§11.11）。□

== 22.4　合一 <tapl-22-4>

为求解约束集，我们采用 Hindley（1969）和 Milner（1978）的思路：借助*合一*（Robinson，1971）来检验解集是否非空，若非空则找出其中的“最佳”元素——所谓最佳，是指所有解都能由它直接生成。

*22.4.1　定义*　若存在代换 $gamma$ 使得 $sigma' = gamma compose sigma$，则称代换 $sigma$ 比 $sigma'$ *较不具体*（或*更一般*），记作 $sigma ⊑ sigma'$。（这里按代换的作用判断相等：若两个代换作用于任一类型都得到同一结果，即视为相等。）□

*22.4.2　定义*　约束集 $C$ 的*主合一子*（有时也称*最一般合一子*）是满足 $C$ 的代换 $sigma$，使得每个满足 $C$ 的代换 $sigma'$ 都有 $sigma ⊑ sigma'$。□

*22.4.3　习题〔★〕*　写出下列约束集的主合一子（若存在）：

```
{X=Nat, Y=X→X}              {Nat→Nat=X→Y}
{X→Y=Y→Z, Z=U→W}            {Nat=Nat→Y}
{Y=Nat→Y}                   {}（空约束集）
```
□

*22.4.4　定义*　类型的*合一算法*定义于图 22-2。#footnote[注意，这个算法的任何部分都不依赖我们合一的是类型表达式而非其他表达式；同一算法可用来求解任意一类（一阶）表达式之间的相等性约束。]其中的“令 $C = {S = T} union C'$”应读作“从集合 $C$ 中选取一个约束 $S = T$，并以 $C'$ 表示 $C$ 中剩下的约束”。将代换作用于约束集，即把该代换分别作用于其中每个等式的两端。□

#rule-figure("22-2", [合一算法], [])[
```
unify(C) =
  若 C = ∅，返回空代换 []
  否则令 C = {S=T} ∪ C′
    若 S=T，返回 unify(C′)
    否则若 S=X 且 X ∉ FV(T)，返回 unify([X↦T]C′) ∘ [X↦T]
    否则若 T=X 且 X ∉ FV(S)，返回 unify([X↦S]C′) ∘ [X↦S]
    否则若 S=S₁→S₂ 且 T=T₁→T₂，返回 unify(C′ ∪ {S₁=T₁, S₂=T₂})
    否则失败
```
]

附加条件 $X in.not italic("FV")(T)$ 与 $X in.not italic("FV")(S)$ 称为*出现检查*。它们的作用是防止算法生成包含循环代换（如 $X |-> X -> X$）的解——对于有限类型表达式而言，这样的解毫无意义。（若将语言扩展为容许*无限*类型表达式——即第 20、21 章意义下的递归类型——则可省略出现检查。）

*22.4.5　定理*　算法 `unify` 总会终止：当输入不可合一的约束集时报告失败，否则返回一个主合一子。更形式地说：

+ 对任意 $C$，$"unify"(C)$ 都停机，要么失败，要么返回一个代换；
+ 若 $"unify"(C) = sigma$，则 $sigma$ 是 $C$ 的合一子；
+ 若 $delta$ 是 $C$ 的合一子，则 $"unify"(C) = sigma$ 且 $sigma ⊑ delta$。□

*证明*　对（1），定义约束集 $C$ 的*度*为数对 $(m, n)$，其中 $m$ 是 $C$ 中互异类型变量的数目，$n$ 是 $C$ 中各类型的总大小。容易检验，`unify` 的每个分支要么立即终止（首支成功，末支失败），要么以一个按字典序衡量度严格变小的约束集递归调用 `unify`。

对（2），直接对计算 $"unify"(C)$ 时的递归调用次数作归纳。除涉及变量的两支外，其余情形均平凡；变量情形依赖于如下观察：对任意约束集 $D$，若 $sigma$ 合一 $[X |-> T]D$，则 $sigma compose [X |-> T]$ 合一 ${X = T} union D$。

对（3），同样对计算 $"unify"(C)$ 时的递归调用次数作归纳。若 $C$ 为空，则 $"unify"(C)$ 立即返回平凡代换 $[ ]$；由于 $delta = delta compose [ ]$，有 $[ ] ⊑ delta$，满足要求。若 $C$ 非空，则 $"unify"(C)$ 从 $C$ 中选取某个约束 $S = T$，并按 $S$ 和 $T$ 的形状分情形讨论：

- *$S = T$*　因为 $delta$ 合一 $C$，它也合一 $C'$。由归纳假设，$"unify"(C') = sigma$ 且 $sigma ⊑ delta$，故 $"unify"(C) = sigma$，满足要求。#footnote[译注：原书此处误作“由归纳假设，$"unify"(C) = sigma$”。归纳假设针对的是 $C'$，故按上下文改正。]
- *$S = X$ 且 $X in.not italic("FV")(T)$*　由于 $delta$ 合一 $S$ 和 $T$，有 $delta(X) = delta(T)$，故对任意类型 $U$ 都有 $delta(U) = delta([X |-> T]U)$。特别地，因 $delta$ 合一 $C'$，它也必合一 $[X |-> T]C'$。由归纳假设，$"unify"([X |-> T]C') = sigma'$，且对某个 $gamma$ 有 $delta = gamma compose sigma'$。因 $"unify"(C) = sigma' compose [X |-> T]$，只须证明 $delta = gamma compose (sigma' compose [X |-> T])$。任取类型变量 $Y$：若 $Y != X$，显然 $(gamma compose (sigma' compose [X |-> T]))Y = (gamma compose sigma')Y = delta Y$；若 $Y = X$，则 $(gamma compose (sigma' compose [X |-> T]))X = (gamma compose sigma')T = delta T = delta X$，如上所示。综上，对所有变量 $Y$ 均有 $delta Y = (gamma compose (sigma' compose [X |-> T]))Y$，即 $delta = gamma compose (sigma' compose [X |-> T])$。
- *$T = X$ 且 $X in.not italic("FV")(S)$*　同理。
- *$S = S_1 -> S_2$ 且 $T = T_1 -> T_2$*　结论很直接：只需注意 $delta$ 合一 ${S_1 -> S_2 = T_1 -> T_2} union C'$ 当且仅当它合一 $C' union {S_1 = T_1, S_2 = T_2}$。

若上述各分支均不适用，则 $"unify"(C)$ 失败。但这只可能源于两种情形：要么 $S$ 与 $T$ 的最外层类型构造子不同（例如 $S$ 为 `Nat` 而 $T$ 是箭头类型，或相反），要么 $S = X$ 且 $X$ 出现在不同于 $X$ 的 $T$ 中（或相反）。#footnote[译注：原书只说“$S$ 为 `Nat` 而 $T$ 为箭头类型（或相反）”和“$S = X$ 且 $X in T$（或相反）”。加入其他基类型后失败的情形不止前者，故译文改为泛指最外层构造子不同；“不同于 $X$”则是因为 $S = T$ 的情形已由第一支处理。]第一种情形显然与 $C$ 可合一矛盾。对第二种情形，由假设有 $delta S = delta T$，但若 $X$ 出现在 $T$ 内部，则 $delta T$ 必然严格大于 $delta S$，同样矛盾。因此，`unify` 若失败则 $C$ 不可合一，这与 $delta$ 是 $C$ 的合一子相矛盾，故此情形不可能发生。□

*22.4.6　习题〔推荐，★★★〕*　实现合一算法。□

== 22.5　主类型 <tapl-22-5>

我们前面指出，只要存在某种实例化项中类型变量的方式使该项可定型，就存在一种*最一般*（即*主*）的实例化方式。下面将这一观察形式化。

*22.5.1　定义*　设 $(sigma, T)$ 是 $(Gamma, t, S, C)$ 的解。若对 $(Gamma, t, S, C)$ 的任何解 $(sigma', T')$ 均有 $sigma ⊑ sigma'$，则称 $(sigma, T)$ 为*主解*。当 $(sigma, T)$ 是主解时，称 $T$ 为 $t$ 在 $Gamma$ 下的一个*主类型*。#footnote[主类型和主定型不应混淆，见 #link(<tapl-22-8>)[§22.8]。] □

*22.5.2　习题〔★，↛〕*　在空上下文中，求 `λx:X. λy:Y. λz:Z. (x z) (y z)` 的一个主类型。□

*22.5.3　定理〔主类型〕*　若 $(Gamma, t, S, C)$ 有解，则必有主解。图 22-2 的合一算法可用来判定 $(Gamma, t, S, C)$ 是否有解，并在有解时算出一个主解。□

*证明*　由 $(Gamma, t, S, C)$ 的解的定义以及合一的性质即得。□

*22.5.4　推论*　$(Gamma, t)$ 是否有解是可判定的。□

*证明*　由推论 22.3.8 与定理 22.5.3 即得。□

*22.5.5　习题〔推荐，★★★，↛〕*　以 `reconbase` 检查器为起点，结合习题 22.3.10 的约束生成算法与习题 22.4.6 的合一算法，实现一个计算主类型的类型检查器。典型的交互如下：

```
λx:X. x;
▶ <fun> : X → X
λz:ZZ. λy:YY. z (y true);
▶ <fun> : (?X₀→?X₁) → (Bool→?X₀) → ?X₁
λw:W. if true then false else w false;
▶ <fun> : (Bool→Bool) → Bool
```

名字形如 `?X₀` 的类型变量由检查器自动生成。□

*22.5.6　习题〔★★★〕*　将上述定义（22.3.2 等）扩展到记录时会遇到哪些困难？如何应对？□

主类型的思想还可用来构建一个比本章算法更具增量性的类型重建算法：不必先一次性生成全部约束再去求解，而是交替执行约束生成与求解，使类型重建算法每一步都返回一个主类型。由于类型始终是主类型，算法永远不需要重新分析子项：每一步都只对类型变量作出实现可定型性所需的最小限定。这种算法的一大优势在于，能更精确地定位用户程序中的错误。

*22.5.7　习题〔★★★，↛〕*　修改习题 22.5.5 的解答，使其增量地执行合一并返回主类型。□

== 22.6　隐式类型标注 <tapl-22-6>

支持类型重建的语言通常允许程序员完全省略 λ 抽象上的类型标注。实现这一点的一种方法（如 §22.2 所提到的）是让语法分析器用新鲜生成的类型变量补全省略的标注。更好的做法是在项的语法中加入无标注的抽象，并为约束定型关系增设相应规则：#footnote[译注：原书规则 CT-AbsInf 的前提仅要求 $X in.not cal(X)$，遗漏了 $X$ 相对于上下文与项的新鲜性条件 $X in.not italic("FV")(Gamma, t_1)$（即应要求 $X in.not cal(X) union italic("FV")(Gamma, t_1)$）。否则，例如在 $Gamma = y:X$ 下，规则允许为 $lambda x . y$ 选取已有变量 $X$，导出 $y:X tack.r lambda x . y : X -> X bar.v_({X}) {}$，不当地强迫 $x$ 与 $y$ 具有相同类型 $X$。]

$ frac(X in.not cal(X) quad Gamma comma x : X tack.r t_1 : T bar.v_cal(X) C, Gamma tack.r lambda x . t_1 : X -> T bar.v_(cal(X) union {X}) C) quad ("CT-AbsInf") $

与将无标注抽象视作语法糖相比，这种刻画要直接一些，表达力也稍强，差别虽小却有用处：若将某个无标注抽象复制*多份*，规则 CT-AbsInf 允许我们为每个副本选用*不同*的类型变量作为参数类型；反之，若将裸抽象视作标有某个看不见的类型变量，复制出的多个表达式便会共享*同一*参数类型。这一区别对下一节讨论 let 多态很重要。

== 22.7　let 多态 <tapl-22-7>

*多态*泛指允许同一段程序在不同语境下以不同类型使用的一类语言机制（§23.2 将更详细地讨论多种多态）。上述类型重建算法可以推广为一种简单的多态，称为 *let 多态*（也称 *ML 风格多态*或 *Damas–Milner 多态*）。这一特性最初出现在 ML 的原始方言中（Milner，1978），后来被若干成功的语言设计吸收，成为常用数据结构（列表、数组、树、散列表、流、用户界面控件等）强大*泛型库*的基础。

下面这个例子说明了引入 let 多态的动机。假设定义并使用一个简单函数 `double`，将它的第一个实参连续两次应用于第二个实参：

```
let double = λf:Nat→Nat. λa:Nat. f(f(a)) in
double (λx:Nat. succ (succ x)) 2;
```

因为想把 `double` 应用于 `Nat→Nat` 型的函数，我们选取类型标注使 `double` 具有类型 `(Nat→Nat)→(Nat→Nat)`。也可以另行定义 `double`，使其对布尔函数做同样的事：

```
let double = λf:Bool→Bool. λa:Bool. f(f(a)) in
double (λx:Bool. x) false;
```

然而，我们*无法*把同一个 `double` 函数既用于布尔值又用于自然数：若同一程序中两种用途都需要，就必须定义两个除类型标注外完全相同的版本：

```
let doubleNat  = λf:Nat→Nat. λa:Nat. f(f(a)) in
let doubleBool = λf:Bool→Bool. λa:Bool. f(f(a)) in
let a = doubleNat (λx:Nat. succ (succ x)) 1 in
let b = doubleBool (λx:Bool. x) false in ...
```

即便在 `double` 的抽象上用*类型变量*作标注，写成 `let double = λf:X→X. λa:X. f(f(a)) in ...` 也无济于事。例如，若写下

```
let double = λf:X→X. λa:X. f(f(a)) in
let a = double (λx:Nat. succ (succ x)) 1 in
let b = double (λx:Bool. x) false in ...
```

在 `a` 的定义中使用 `double` 会生成约束 `X→X = Nat→Nat`，在 `b` 的定义中使用 `double` 则会生成约束 `X→X = Bool→Bool`。这两条约束对 $X$ 提出了无法同时满足的要求，使整个程序无法定型。

问题出在哪儿？在这个例子里，变量 $X$ 兼任了两个截然不同的角色。首先，在计算 `a` 时，它刻画了如下约束：`double` 的第一个实参必须是函数，其定义域与值域类型都须与另一个实参的类型（`Nat`）相同。其次，在计算 `b` 时，它也刻画了 `double` 的两个实参之间类似的关联。遗憾的是，由于两处共用了同一个变量 $X$，我们还额外引入了一条多余的约束：两次调用 `double` 的第二个实参也必须具有相同类型。

我们希望打破这最后一层关联——即让每次使用 `double` 都各自关联一个*不同*的变量 $X$。好在这一点很容易办到。第一步是修改 `let` 的普通定型规则：原先的规则先为右侧 $t_1$ 计算类型，再用它作为绑定变量 $x$ 的类型来计算主体 $t_2$ 的类型，

$ frac(Gamma tack.r t_1 : T_1 quad Gamma comma x : T_1 tack.r t_2 : T_2, Gamma tack.r "let" thin x = t_1 thin "in" thin t_2 : T_2) quad ("T-Let") $

而新规则改为用 $t_1$ *代换*主体中的 $x$，再对展开后的表达式进行类型检查：

$ frac(Gamma tack.r [x |-> t_1]t_2 : T_2, Gamma tack.r "let" thin x = t_1 thin "in" thin t_2 : T_2) quad ("T-LetPoly") $

用类似的方式，可以写出 `let` 的约束定型规则：

$ frac(Gamma tack.r [x |-> t_1]t_2 : T_2 bar.v_cal(X) C, Gamma tack.r "let" thin x = t_1 thin "in" thin t_2 : T_2 bar.v_cal(X) C) quad ("CT-LetPoly") $

实质上，修改后的 `let` 定型规则相当于在计算类型之前先执行一步求值：

$ "let" thin x = v_1 thin "in" thin t_2 --> [x |-> v_1]t_2 quad ("E-LetV") $

第二步是用 §22.6 的*隐式标注* λ 抽象重写 `double` 的定义：

```
let double = λf. λa. f(f(a)) in
let a = double (λx:Nat. succ (succ x)) 1 in
let b = double (λx:Bool. x) false in ...
```

将 `let` 的约束定型规则（CT-LetPoly）与隐式标注的 λ 抽象规则（CT-AbsInf）结合起来，便恰好得到我们想要的效果：CT-LetPoly 将 `double` 的定义复制两份，CT-AbsInf 为各个抽象指派不同的类型变量，余下的工作交由普通的约束求解完成。

不过，在实际使用这套方案之前，还有几处缺陷需要弥补。最明显的一点是，若 `let` 主体恰好没有用到所绑定的变量，右侧定义就根本不会被类型检查。例如，`let x = <毫无意义的垃圾> in 5` 这样的程序竟然也能通过检查。为此可在定型规则中增设一条前提，

$ frac(Gamma tack.r [x |-> t_1]t_2 : T_2 quad Gamma tack.r t_1 : T_1, Gamma tack.r "let" thin x = t_1 thin "in" thin t_2 : T_2) quad ("T-LetPoly") $

并在 CT-LetPoly 中添上相应前提，以保证 $t_1$ 是良类型的。

与之相关的另一个问题是，若 `let` 主体中*多次*出现所绑定的变量，则无论右侧定义是否含有隐式标注的 λ 抽象，每次出现都会导致整个右侧被重新检查一遍。由于右侧自身又可能含有 `let` 绑定，这条定型规则可能使类型检查器的工作量随原项的大小呈指数增长！

为避免重复检查，支持 let 多态的语言在实际实现中采用了一种更巧妙（但形式上等价）的定型规则改写形式。大致说来，在上下文 $Gamma$ 中检查项 `let x=t₁ in t₂` 分以下几步：

+ 用约束定型规则为右侧 $t_1$ 算出类型 $S_1$ 及相关的约束集 $C_1$。
+ 用合一找出约束集 $C_1$ 的一个最一般解 $sigma$，将其作用于 $S_1$（也作用于 $Gamma$），得到 $t_1$ 的*主类型* $T_1$。
+ *泛化* $T_1$ 中剩余的所有变量。若这些变量为 $X_1, dots, X_n$，则记 $t_1$ 的主*类型方案*为 $forall X_1 dots X_n. T_1$。这里需要注意，*切勿*泛化在 $sigma Gamma$ 中也出现的变量，因为它们对应于 $t_1$ 与其类型环境（即定型上下文）之间的真实约束。例如，在 `λf:X→X. λx:X. let g=f in g(x);` 中，不应泛化 `g` 的类型 `X→X` 中的 $X$，否则便会允许下面这样错误的程序通过类型检查：
  ```
  (λf:X→X. λx:X. let g=f in g(0))
    (λx:Bool. if x then true else false)
    true;
  ```
+ 扩充代换后的上下文 $sigma Gamma$，#footnote[译注：原书第 3、4 步只说 $Gamma$ 和“上下文”。此时上下文已经过第 2 步所得代换 $sigma$ 的作用，故译文在这两步都写作 $sigma Gamma$。]为绑定变量 $x$ 记下类型方案 $forall X_1 dots X_n. T_1$，再开始检查主体 $t_2$。一般而言，此时上下文为每个自由变量关联的都是类型方案，而不仅仅是类型。
+ 每次在 $t_2$ 中遇到 $x$ 的出现，便查出它的类型方案 $forall X_1 dots X_n. T_1$，生成新鲜类型变量 $Y_1, dots, Y_n$，并用它们*实例化*该类型方案，将所得 $[X_1 |-> Y_1, dots, X_n |-> Y_n]T_1$ 用作这次出现的 $x$ 的类型。#footnote[引入泛化与实例化之后，显式以类型变量标注的 λ 抽象与由约束生成算法创建变量的无标注抽象之间的区别就无关紧要了。无论哪种情形，`let` 右侧都会得到一个含类型变量的类型，该变量在加入上下文前被泛化，每次实例化时再换为新鲜变量。]

与在类型检查前一律将 `let` 表达式替换展开的朴素方法相比，这个算法高效得多。事实上，几十年的实践经验表明，它的耗时在实际程序中看上去与输入程序的大小“基本成线性关系”。因此，当 Kfoury、Tiuryn 和 Urzyczyn（1990）以及独立工作的 Mairson（1990）证明其最坏复杂度仍然是指数级时，人们颇感意外！他们的例子把层层嵌套的 `let` 放在其他 `let` 的右侧（而不是主体中；在主体中嵌套 `let` 是很常见的），由此得到的表达式，其类型的大小随表达式自身的大小呈指数增长。下面是 Mairson（1990）给出的一个例子，采用 OCaml 语法。#footnote[译注：按作者勘误，这个程序在 OCaml 中的实际耗时还取决于出现检查和类型打印的实现。这里只用它说明展开后的类型可以有多大。]

```ocaml
let f0 = fun x -> (x,x) in
let f1 = fun y -> f0(f0 y) in
let f2 = fun y -> f1(f1 y) in
let f3 = fun y -> f2(f2 y) in
let f4 = fun y -> f3(f3 y) in
let f5 = fun y -> f4(f4 y) in
f5 (fun z -> z)
```

不妨在 OCaml 顶层交互环境中依次输入 `f0`、`f1` 等定义，看看缘由何在。进一步讨论见 Kfoury、Tiuryn 和 Urzyczyn（1994）。

最后值得一提的一点是，在设计支持 let 多态的完整程序设计语言时，需要稍加小心，处理好多态与可变存储单元等带副作用特性之间的相互作用。一个简单的例子就能说明危险所在：

```
let r = ref (λx. x) in
(r := (λx:Nat. succ x);
 (!r)true);
```

按上述算法，我们算出 `let` 右侧的主类型是 `Ref(X→X)`；由于 $X$ 未在别处出现，这个类型可泛化为 `∀X.Ref(X→X)`，并在将 `r` 加入上下文时把该类型方案指派给它。检查第二行的赋值时，将其类型实例化为 `Ref(Nat→Nat)`；检查第三行解引用后的应用时，又实例化为 `Ref(Bool→Bool)`。但这是不可靠的，因为该项求值最终会把 `succ` 应用于 `true`。

这里的问题在于定型规则与求值规则脱了节。本节引入的定型规则要求，见到 `let` 表达式就*立即*用右侧代换主体中的绑定变量；而求值规则却要求等到右侧归约成值*之后*才允许代换。定型规则看到了 `ref` 构造子的两次使用，并在不同假设下分别加以分析，但运行时实际只分配了一个引用。

修正这一错位有两种办法：调整求值规则，或调整定型规则。若采用前者，`let` 的求值规则将变为：#footnote[严格说来，因为讨论的是带引用的语言，应该像第 13 章那样给规则标上存储：$"let" thin x = t_1 thin "in" thin t_2 bar.v mu --> [x |-> t_1]t_2 bar.v mu$（E-Let）。]

$ "let" thin x = t_1 thin "in" thin t_2 --> [x |-> t_1]t_2 quad ("E-Let") $

按这种策略，对上面那个危险例子求值的第一步会用 `r` 的定义替换 `r`，得到

```
(ref (λx. x)) := (λx:Nat. succ x);
(!(ref (λx. x))) true;
```

这完全安全！第一行创建一个起初存放恒等函数的引用单元，并将 `λx:Nat. succ x` 写入其中；第二行创建*另一个*存放恒等函数的引用，读出其内容，再将其应用于 `true`。然而，这一演算也表明，修改求值规则以迁就定型规则会带来颇为奇特的语义，不再符合通常对按值调用求值顺序的直觉。（采用非按值调用求值策略的命令式语言并非闻所未闻［Augustsson，1984］，但因难以理解和控制运行时副作用的执行次序，它们从未流行起来。）

更好的做法是修改定型规则以匹配求值规则。好在这并不困难：只需加上所谓*值限制*——只有当 `let` 绑定的右侧是语法值时，才能以多态方式处理该绑定（即泛化其自由类型变量）。于是在上述危险例子中，加入上下文时指派给 `r` 的类型将是单态的 `Ref(X→X)`，而非 `∀X.Ref(X→X)`。第二行的赋值约束迫使 $X$ 取 `Nat`，导致第三行的类型检查因 `Nat` 无法与 `Bool` 合一而失败。

值限制解决了类型安全问题，但也在表达力上付出了一定代价：我们再也不能在 `let` 表达式的右侧既执行实质性的计算、又为其指派多态类型方案。令人意外的是，这项限制在实践中几乎没有造成影响。Wright（1995）分析了大量用 1990 年版 Standard ML（Milner、Tofte 和 Harper，1990）编写的代码，这一 ML 方言借助*弱类型变量*提供了更灵活的 `let` 定型规则；他发现，除极少数例外，`let` 的右侧本来就都是语法值，从而解决了这个问题。这一观察基本平息了争论，如今采用 ML 风格 let 多态的主流语言都采纳了值限制。

*22.7.1　习题〔★★★，↛〕*　实现本节概述的算法。□

== 22.8　注记 <tapl-22-8>

λ 演算的主类型概念至少可以追溯至 Curry 在 20 世纪 50 年代的工作（Curry 和 Feys，1958）。Hindley（1969）基于 Curry 的思想给出了计算主类型的算法；Morris（1968）和 Milner（1978）也独立发现了类似算法。在命题逻辑领域，这些思想出现得更早，或许可以追溯到 20 世纪 20 年代的 Tarski，至少肯定可以追溯到 50 年代的 Meredith 堂兄弟（Lemmon、Meredith、Meredith、Prior 和 Thomas，1957）；David Meredith 于 1957 年首次在计算机上实现了它们。关于主类型的更多历史评述见 Hindley（1997）。

合一（Robinson，1971）是计算机科学诸多领域的基础工具。详尽的导论可见于 Baader 和 Nipkow（1998）、Baader 和 Siekmann（1994）以及 Lassez 和 Plotkin（1991）等著作。

ML 风格的 let 多态由 Milner（1978）首次描述。人们提出了多种类型重建算法，其中尤以 Damas 和 Milner（1982；另见 Lee 和 Yi，1998）的经典*算法 W* 最为著名。算法 W 与本章表述的主要差别在于，前者专用于“纯类型重建”——为完全*无类型*的 λ 项指派主类型；而本章将类型检查与类型重建融为一体，允许项中出现显式类型标注，其中既可含有类型变量，也可不含变量。这使得我们的技术表述略为复杂（尤其在完备性定理 22.3.7 的证明中，必须仔细区分程序员写下的类型变量与约束生成规则引入的变量），但与全书其他章节的风格更为契合。

Cardelli（1987）的经典论文阐述了许多实现问题。关于类型重建算法的其他讲解可见 Appel（1998）、Aho 等（1986）及 Reade（1989）。对核心系统的一种尤为优雅的表述称为 *mini-ML*（Clement、Despeyroux、Despeyroux 和 Kahn，1986），常被用作理论讨论的基础。Tiuryn（1990）综述了多种类型重建问题。

不要把*主类型*与相近的*主定型*概念混淆。二者的区别在于：计算主类型时，上下文 $Gamma$ 和项 $t$ 都是算法输入，主类型 $T$ 是输出；而计算主定型的算法只以 $t$ 为输入，同时输出 $Gamma$ 和 $T$——也就是说，它还求出为 $t$ 定型时对其自由变量类型所需的最弱假设。主定型有助于支持分离编译和“最智能的重编译”、执行增量类型推断以及精确定位类型错误。遗憾的是，许多语言——特别是 ML——具有主类型，却没有主定型。见 Jim（1996）。

ML 风格多态兼具强大的能力与简洁的形式，恰好落在语言设计空间的“甜点区”；但将它与其他复杂的类型特性结合起来，却往往颇为微妙。这一领域最大的成功是 Wand（1987）提出的记录类型重建的优雅处理方案，后来又由 Wand（1988、1989b）、Rémy（1989、1990、1992a、1992b、1998）及许多学者进一步发展。其思路是引入一种称为*行变量*的新变量：它的取值范围不是单个类型，而是由字段标签及其关联类型组成的整“行”。求解含行变量的约束集需要借助一种简单形式的*等式合一*，见习题 22.5.6。Garrigue（1994）等人发展了处理变体类型的相关方法。这些技术又进一步扩展到一般的*类型类*（Kaes，1988；Wadler 和 Blott，1989）、*约束类型*（Odersky、Sulzmann 和 Wehr，1999）与*限定类型*（Jones，1994b、1994a），构成了 Haskell 类型类系统的基础（Hall 等，1996；Hudak 等，1992；Thompson，1999）；Mercury（Somogyi、Henderson 和 Conway，1996）和 Clean（Plasmeijer，1998）中也出现了类似的思想。

Wells（1994）证明，第 23 章讨论的更强形式的*非直谓多态*，其类型重建问题是不可判定的；事实上，该系统的若干种*部分类型重建*同样不可判定。§23.6 和 §23.8 将更详细地介绍这些结果，以及将 ML 风格类型重建与*秩 2 多态*等更强多态形式相结合的方法。

至于 ML 风格类型重建与子类型的结合，已有一些可喜的初步成果（Aiken 和 Wimmers，1993；Eifrig、Smith 和 Trifonov，1995；Jagannathan 和 Wright，1995；Trifonov 和 Smith，1996；Odersky、Sulzmann 和 Wehr，1999；Flanagan 和 Felleisen，1997；Pottier，1997），但实用的检查器尚未得到广泛应用。

已有研究表明，将 ML 风格类型重建扩展到递归类型（第 20 章）并*没有*重大困难（Huet，1975、1976）。与本章所述算法相比，唯一显著的差别出现在合一的定义中：我们省略了*出现检查*（它原本用于确保合一算法返回无环代换）。这样做之后，为保证终止，还须修改合一算法所用的数据表示以维持共享，例如对（可能带环的）指针结构执行原地破坏性修改。这类表示在高性能实现中十分常见。

另一方面，类型重建与递归定义的*项*结合时，会引出一个棘手问题，称为*多态递归*。ML 为递归函数定义提供了一条简单（且毫无问题）的定型规则：递归函数在自身定义的主体中只能单态地使用（即所有递归调用都必须具有相同类型的参数和结果），而在程序的其余部分则可以多态地使用（以不同类型的参数和结果调用）。Mycroft（1984）和 Meertens（1983）为递归定义提出了多态定型规则，允许递归函数在自身主体内以不同类型实例化进行递归调用。这个扩展常称为 *Milner–Mycroft 演算*；Henglein（1993）及独立工作的 Kfoury、Tiuryn 和 Urzyczyn（1993a）证明其类型重建问题不可判定。两份证明都依赖于（不受限制的）半合一问题的不可判定性，后者由 Kfoury、Tiuryn 和 Urzyczyn（1993b）证明。
