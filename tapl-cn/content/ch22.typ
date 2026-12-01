= 第 22 章　type reconstruction <tapl-22>

到目前为止，各种演算的类型检查算法都依赖显式类型标注。特别是，它们要求在 λ 抽象上标明参数的类型。本章给出一个更强的 type reconstruction 算法。即使省略部分乃至全部标注，只要有一种补全方式能让项通过类型检查，算法就能求出它的一个 principal type。ML、Haskell 等语言的核心就有类似算法。#footnote[本章研究的系统是简单类型 λ 演算（图 9-1），带有布尔值（图 8-1）、自然数（图 8-2）和无穷多个基类型（图 11-1）。对应的 OCaml 实现是 `recon` 和 `fullrecon`。]

把 type reconstruction 与其他语言特性结合起来常常需要格外小心，尤其是记录和子类型都会带来很大困难。为简单起见，这里只讨论简单类型系统中的 type reconstruction。§22.8 提供了关于其他组合的参考文献。

== 22.1　类型变量与代换 <tapl-22-1>

在前面几章的某些演算里，我们假设类型的集合包含无穷多个未解释的基类型（§11.1）。这些类型没有相应的引入和消去运算，`Bool`、`Nat` 等有解释的基类型则有。直观地说，它们只是某些特定类型的占位符，我们并不关心那些类型究竟是什么。本章要问这样的问题：“若把项 $t$ 中的占位符 $X$ 实例化为具体类型 Bool，所得项可定型吗？”也就是说，我们会把未解释的基类型看作*类型变量*，可以用其他类型替换它们，也可以把它们实例化。

为了便于本章的技术论述，我们把用类型替换类型变量的操作分为两部分。一部分描述从类型变量到类型的映射 $sigma$，称为 *type substitution*。另一部分将这个映射作用于具体的类型 $T$，得到实例 $sigma T$。例如，可以定义 $sigma=[X |-> "Bool"]$，再把它作用于 $X -> X$，得到 $sigma(X -> X)="Bool" -> "Bool"$。

*22.1.1　定义*　形式上，type substitution（上下文清楚时简称代换）是从类型变量到类型的有限映射。例如，$[X |-> T,Y |-> U]$ 表示分别将 $X,Y$ 映到 $T,U$ 的代换。记 $"dom"(sigma)$ 为出现在各对左端的类型变量的集合，记 $"range"(sigma)$ 为出现在右端的类型的集合。同一变量可以既在定义域出现，又在值域中的类型里出现。和项代换一样，这种情况下各个代换子句应当同时应用。例如 $[X |-> "Bool",Y |-> X -> X]$ 把 $X$ 映到 Bool，把 $Y$ 映到 $X -> X$，而不会把 $Y$ 映到 $"Bool" -> "Bool"$。

在类型上应用代换的定义很直观：

$ sigma(X) &= cases(T "　若" (X |-> T) in sigma,X "　若" X in.not "dom"(sigma)) \
  sigma("Nat") &= "Nat" \
  sigma("Bool") &= "Bool" \
  sigma(T_1 -> T_2) &= sigma T_1 -> sigma T_2. $

执行 type substitution 时无需为避免变量捕获采取特别措施，因为这里的类型表达式语言还没有能绑定类型变量的构造（第 23 章会引入这样的构造）。同一个 type substitution 也可以逐点作用于上下文。

$ sigma (x_1:T_1,…,x_n:T_n)=(x_1:sigma T_1,…,x_n:sigma T_n). $

类似地，把代换作用在项 $t$ 上，就是把它作用在 $t$ 的各个类型标注上。

若 $sigma$ 和 $gamma$ 是代换，以 $sigma compose gamma$ 记它们如下构成的复合代换：

- 对每个 $(X |-> T) in gamma$，收入 $X |-> sigma(T)$。
- 对每个 $(X |-> T) in sigma$ 且 $X in.not "dom"(gamma)$，收入 $X |-> T$。

注意 $(sigma compose gamma)S=sigma(gamma S)$。□

type substitution 保持类型断言的有效性。若一个含有类型变量的项可定型，对它作任意 type substitution，所得实例也都可定型。

*22.1.2　定理（type substitution 保持类型指派）*　若 $sigma$ 是任意 type substitution，且 $Gamma tack.r t:T$，则 $sigma Gamma tack.r sigma t:sigma T$。□

*证明*　直接对类型推导作归纳。□

== 22.2　看待类型变量的两种方式 <tapl-22-2>

设项 $t$ 含有类型变量，它的上下文 $Gamma$ 也可能含有类型变量。关于 $t$ 可以提出两个很不相同的问题。

+ “$t$ 的所有代换实例都可定型吗？”即是否对每个 $sigma$ 都存在 $T$ 使 $sigma Gamma tack.r sigma t:T$？
+ “$t$ 有没有某个可定型的代换实例？”即能否找到 $sigma$，使对某个 $T$ 有 $sigma Gamma tack.r sigma t:T$？

按照第一种观点，在类型检查时应让类型变量保持抽象。这样可以确保无论之后用什么具体类型代替变量，良类型项的行为都正确。例如，项

```
λf:X→X. λa:X. f (f a);
```

的类型是 `(X→X)→X→X`。每当用一个具体类型 T 替换 X，实例 `λf:T→T. λa:T. f (f a)` 也都可定型。让类型变量保持抽象的想法导向了*参数多态*。在这里，类型变量用来表达这样一个事实：同一项可在许多具体上下文中以不同的具体类型使用。本章稍后（§22.7）会再次讨论参数多态，第 23 章还将深入研究。

按照第二种观点，原项 $t$ 本身甚至可能无法定型。我们想知道能不能为它的一些类型变量选取合适的值，使它实例化为良类型项。例如，

```
λf:Y. λa:X. f (f a);
```

按原样无法定型，但若用 `Nat→Nat` 替换 Y，用 Nat 替换 X，就得到 `λf:Nat→Nat. λa:Nat. f (f a)`，其类型为 `(Nat→Nat)→Nat→Nat`。或者，只用 `X→X` 替换 Y，得到的 `λf:X→X. λa:X. f (f a)` 虽然仍含有类型变量，却已可以定型。事实上，它是原项的一个*最一般实例*：在能得到良类型项的前提下，它对类型变量的取值作了最少的限定。

寻找类型变量的有效实例化，就引出了 *type reconstruction*（有时称为*类型推断*）的思想，即由编译器帮助补全程序员省略的类型信息。走到极致，我们可以像 ML 那样允许程序员省略全部类型标注，以纯粹的无类型 λ 演算语法写程序。语法分析时，给每个无标注的抽象 $lambda x.t$ 标上类型变量，得到 $lambda x:X.t$，其中 $X$ 与程序里所有其他抽象的类型变量都不同。然后执行 type reconstruction，为这些变量找出能使项通过类型检查的最一般取值。（加入 ML 的 let 多态后，事情会复杂一些，见 §22.6、§22.7。）

为使 type reconstruction 形式化，我们需要一种简练的说法，描述在项及其上下文中用类型替换变量以得到有效类型断言的种种可能。#footnote[这些基本定义也有别的组织方式。一种是使用 Kirchner 和 Jouannaud（1990）提出的通用机制“存在合一对象”，取代图 22-1 约束生成规则中分别给出的新鲜性条件。另一种可能的改进由 Rémy（1992a、1992b 长版、1998 第 5 章）采用，把类型断言本身当作合一对象。从三元组 $(Gamma,t,T)$ 出发，三个分量都可含类型变量，寻找使 $sigma Gamma tack.r sigma(t):sigma(T)$ 成立的代换 $sigma$，也就是使模式断言 $Gamma tack.r t:T$ 合一的代换。]

*22.2.1　定义*　设 $Gamma$ 是上下文，$t$ 是项。$(Gamma,t)$ 的一个解是满足 $sigma Gamma tack.r sigma t:T$ 的对 $(sigma,T)$。□

*22.2.2　例*　令 $Gamma=f:X,a:Y$，$t=f thin a$。下面各对都是 $(Gamma,t)$ 的解。#footnote[原书最后一对的结果类型印作 Nat→Nat。应用 f a 的结果类型应为 Nat。]□

```
([X ↦ Y→Nat], Nat)                 ([X ↦ Y→Z], Z)
([X ↦ Y→Z, Z ↦ Nat], Z)            ([X ↦ Y→Nat→Nat], Nat→Nat)
([X ↦ Nat→Nat, Y ↦ Nat], Nat)
```

*22.2.3　习题［★ ↛］*　在空上下文中，为项 `λx:X. λy:Y. λz:Z. (x z) (y z)` 找出三个不同的解。□

== 22.3　constraint-based typing <tapl-22-3>

现在给出一个算法，输入项 $t$ 和上下文 $Gamma$，计算出一组约束。约束是类型表达式之间的等式（可能包含类型变量），$(Gamma,t)$ 的任何解都必须满足它们。其思想与普通类型检查算法基本相同，唯一的区别在于它只记录约束，留到以后处理。例如，遇到应用 $t_1 thin t_2$，已知 $Gamma tack.r t_1:T_1$、$Gamma tack.r t_2:T_2$，普通算法会检查函数的类型是否形如 $T_2 -> T_(12)$ 并返回 $T_(12)$。这里则选择一个新鲜类型变量 $X$，记录约束 $T_1=T_2 -> X$，并返回 $X$ 作为应用的类型。

*22.3.1　定义*　*约束集* $C$ 是一组等式 ${S_i=T_i bar.v i in 1..n}$。若代换实例 $sigma S$、$sigma T$ 相同，则称代换 $sigma$ 使方程 $S=T$ *合一*。若它使 $C$ 中每个方程合一，则称 $sigma$ 使 $C$ 合一（或满足 $C$），也称 $sigma$ 为 $C$ 的*合一子*。□

*22.3.2　定义*　图 22-1 的规则定义 *constraint typing* 关系 $Gamma tack.r t:T bar.v_cal(X) C$。非形式地说，该判断可以读作“每当约束 $C$ 得到满足时，在假设 $Gamma$ 下，项 $t$ 的类型就是 $T$”。在 CT-App 中，用 $"FV"(T)$ 表示 $T$ 中提及的所有类型变量组成的集合。

下标 $cal(X)$ 记录各子推导引入的类型变量，确保不同子推导创建的新鲜变量确实互不相同。初读时，不妨先忽略这些下标和涉及它们的所有前提。重读时请注意，这些标注和前提保证两点。其一，每当某个推导的末条规则选择一个类型变量，它必与子推导中选取过的变量都不同。其二，当一条规则具有多个子推导时，各子推导选取的变量集合必须互不相交。还要注意，这些条件决不会妨碍我们为给定项建立某个推导，它们只禁止构造在两处把同一个名字用作“新鲜”变量的推导。由于类型变量名有无穷多个，总能满足新鲜性要求。实际生成约束时，可以让所有新引入的名字都避开整个输入 $Gamma,t$ 中出现过的类型变量。

#figure(placement: auto, kind: "constraint-typing", numbering: none)[
#block(width: 100%, inset: 6pt, stroke: .4pt)[
$ frac(x : T in Gamma, Gamma tack.r x:T bar.v_emptyset {}) quad "(CT-Var)" $
$ frac((Gamma,x:T_1) tack.r t_2:T_2 bar.v_cal(X) C, Gamma tack.r lambda x:T_1.t_2:T_1 -> T_2 bar.v_cal(X) C) quad "(CT-Abs)" $

$ frac(
    Gamma tack.r t_1:T_1 bar.v_(cal(X)_1) C_1 quad Gamma tack.r t_2:T_2 bar.v_(cal(X)_2) C_2 \
    cal(X)_1 inter cal(X)_2=cal(X)_1 inter "FV"(T_2)=cal(X)_2 inter "FV"(T_1)=emptyset \
    X " 未出现在 " cal(X)_1 "," cal(X)_2 "," T_1 "," T_2 "," C_1 "," C_2 "," Gamma "," t_1 "," t_2 " 中" \
    C'=C_1 union C_2 union {T_1=T_2 -> X},
    Gamma tack.r t_1 thin t_2:X bar.v_(cal(X)_1 union cal(X)_2 union {X}) C'
  ) quad "(CT-App)" $
$ Gamma tack.r 0:"Nat" bar.v_emptyset {} quad "(CT-Zero)" $
$ frac(Gamma tack.r t_1:T bar.v_cal(X) C quad C'=C union {T="Nat"},Gamma tack.r "succ" t_1:"Nat" bar.v_cal(X) C') quad "(CT-Succ)" $
$ frac(Gamma tack.r t_1:T bar.v_cal(X) C quad C'=C union {T="Nat"},Gamma tack.r "pred" t_1:"Nat" bar.v_cal(X) C') quad "(CT-Pred)" $
$ frac(Gamma tack.r t_1:T bar.v_cal(X) C quad C'=C union {T="Nat"},Gamma tack.r "iszero" t_1:"Bool" bar.v_cal(X) C') quad "(CT-IsZero)" $
$ Gamma tack.r "true":"Bool" bar.v_emptyset {} quad "(CT-True)" $
$ Gamma tack.r "false":"Bool" bar.v_emptyset {} quad "(CT-False)" $

$ frac(
    Gamma tack.r t_1:T_1 bar.v_(cal(X)_1) C_1 \
    Gamma tack.r t_2:T_2 bar.v_(cal(X)_2) C_2 quad Gamma tack.r t_3:T_3 bar.v_(cal(X)_3) C_3 \
    cal(X)_1 "," cal(X)_2 "," cal(X)_3 " 两两不交" \
    C'=C_1 union C_2 union C_3 union {T_1="Bool" "," T_2=T_3},
    Gamma tack.r "if" t_1 "then" t_2 "else" t_3:T_2 bar.v_(cal(X)_1 union cal(X)_2 union cal(X)_3) C'
  ) quad "(CT-If)" $
]
#align(center)[*图 22-1　constraint typing 规则*]
]

从下往上读，constraint typing 规则给出一个直接的过程：输入 $Gamma,t$，计算 $T,C$（以及 $cal(X)$），使 $Gamma tack.r t:T bar.v_cal(X) C$。与简单类型 λ 演算的普通定型算法不同，这个算法不会失败。意思是对每个 $Gamma,t$（自由变量有绑定），总存在这样的 $T,C$，而且 $Gamma,t$ 唯一确定它们。严格地说，只有在不区分新鲜名字的选择时，算法才是确定的。习题 22.3.9 将再次讨论这一点。为使以下记号简便，有时会略去 $cal(X)$，只写 $Gamma tack.r t:T bar.v C$。□

*22.3.3　习题［★ ↛］*　构造一个 constraint typing 推导，其结论对某些 $S,cal(X),C$ 为
$ tack.r lambda x:X.lambda y:Y.lambda z:Z.(x thin z)(y thin z):S bar.v_cal(X) C. $ □

这个关系的想法是：给定 $t,Gamma$，要检查 $t$ 在 $Gamma$ 下能否定型，可以先收集使它具有类型所必须满足的约束 $C$，连同一个结果类型 $S$。$S$ 与 $C$ 共享变量，以这些变量描述 $t$ 的可能类型。接着，要为 $t$ 找解，只需找满足 $C$ 的代换 $sigma$（即让 $C$ 中所有方程都成为恒等式）。对于每个这样的 $sigma$，$sigma S$ 都是 $t$ 的一个可能类型。若没有满足 $C$ 的代换，就知道无法把 $t$ 实例化成可定型的项。

例如，对 $t=lambda x:X -> Y.x thin 0$，算法生成约束集 `{X→Y = Nat→Z}` 和结果类型 `(X→Y)→Z`。代换 $sigma=[X |-> "Nat", Z |-> "Bool", Y |-> "Bool"]$ 使约束成为恒等式，所以 $sigma((X -> Y) -> Z)$，即 $("Nat" -> "Bool") -> "Bool"$，是 $t$ 的一个可能类型。下面的定义形式化了这个想法。

*22.3.4　定义*　设 $Gamma tack.r t:S bar.v C$。$(Gamma,t,S,C)$ 的一个解是一个对 $(sigma,T)$，使 $sigma$ 满足 $C$ 且 $sigma S=T$。□

下一节将从算法角度研究怎样求出使给定约束集 $C$ 合一的代换。首先应检验，constraint typing 算法在适当意义上确实与原来的 declarative typing 对应。

给定上下文 $Gamma$ 和项 $t$，有两种方法刻画如何把 $Gamma,t$ 中的类型变量实例化成一个有效的类型判断：

+ ［声明式］取定义 22.2.1 意义下 $(Gamma,t)$ 的全部解。
+ ［算法化］通过 constraint typing 关系，先找到满足 $Gamma tack.r t:S bar.v C$ 的 $S,C$，然后取 $(Gamma,t,S,C)$ 的解集。

我们分两步证明两种刻画等价。首先证明 $(Gamma,t,S,C)$ 的每个解都是 $(Gamma,t)$ 的解（定理 22.3.5）。其次证明，只需给生成约束时引入的那些类型变量赋值，$(Gamma,t)$ 的每个解都可扩充成 $(Gamma,t,S,C)$ 的解（定理 22.3.7）。

*22.3.5　定理（constraint typing 的 soundness）*　设 $Gamma tack.r t:S bar.v C$。若 $(sigma,T)$ 是 $(Gamma,t,S,C)$ 的解，则它也是 $(Gamma,t)$ 的解。□

在论证的这个方向，新鲜变量集 $cal(X)$ 并不重要，可以略去。

*证明*　对给定的 $Gamma tack.r t:S bar.v C$ 的 constraint typing 推导作归纳，按最后使用的规则分类。

- CT-Var。$t=x$，$x:S in Gamma$，$C={}$。已知 $(sigma,T)$ 是 $(Gamma,t,S,C)$ 的解，由于 $C$ 为空，这只是说 $sigma S=T$。用 T-Var 立即得 $sigma Gamma tack.r x:T$，即所要证。
- CT-Abs。$t=lambda x:T_1.t_2$，$S=T_1 -> S_2$，$Gamma,x:T_1 tack.r t_2:S_2 bar.v C$。由已知，$sigma$ 合一 $C$，且 $T=sigma S=sigma T_1 -> sigma S_2$。于是 $(sigma,sigma S_2)$ 是主体在扩充上下文中的约束问题的解。由归纳假设，$(sigma,sigma S_2)$ 是 $((Gamma,x:T_1),t_2)$ 的解，即 $sigma Gamma,x:sigma T_1 tack.r sigma t_2:sigma S_2$。用 T-Abs 得 $sigma Gamma tack.r lambda x:sigma T_1.sigma t_2:sigma T_1 -> sigma S_2=sigma(T_1 -> S_2)=T$。
- CT-App。$t=t_1 thin t_2$，$S=X$，$Gamma tack.r t_1:S_1 bar.v C_1$，$Gamma tack.r t_2:S_2 bar.v C_2$，且 $C=C_1 union C_2 union {S_1=S_2 -> X}$。依定义，$sigma$ 合一 $C_1,C_2$，且 $sigma S_1=sigma(S_2 -> X)$。因此 $(sigma,sigma S_1)$ 是 $(Gamma,t_1,S_1,C_1)$ 的解，$(sigma,sigma S_2)$ 是 $(Gamma,t_2,S_2,C_2)$ 的解。由归纳假设，$sigma Gamma tack.r sigma t_1:sigma S_1$ 且 $sigma Gamma tack.r sigma t_2:sigma S_2$。因为 $sigma S_1=sigma S_2 -> sigma X$，所以 $sigma Gamma tack.r sigma t_1:sigma S_2 -> sigma X$，再用 T-App 得 $sigma Gamma tack.r sigma(t_1 thin t_2):sigma X=T$。
- 其余情形类似。□

证明 constraint typing 相对于通常的 typing relation 的完备性要困难一些，因为此处必须仔细处理新鲜名。

*22.3.6　定义*　以 $sigma without cal(X)$ 表示在 $cal(X)$ 中的每个变量上都无定义、在其他地方与 $sigma$ 相同的代换。□

*22.3.7　定理（constraint typing 的完备性）*　设 $Gamma tack.r t:S bar.v_cal(X) C$。若 $(sigma,T)$ 是 $(Gamma,t)$ 的解，且 $"dom"(sigma) inter cal(X)=emptyset$，则存在 $(Gamma,t,S,C)$ 的解 $(sigma',T)$，使 $sigma' without cal(X)=sigma$。□

*证明*　对给定的 constraint typing 推导作归纳。

- CT-Var。$t=x$，$x:S in Gamma$。已知 $(sigma,T)$ 是 $(Gamma,x)$ 的解，由 typing relation 的反演引理（9.3.1）得 $T=sigma S$。因此它也是 $(Gamma,x,S,{})$ 的解。
- CT-Abs。$t=lambda x:T_1.t_2$，$Gamma,x:T_1 tack.r t_2:S_2 bar.v_cal(X) C$，$S=T_1 -> S_2$。由 $(sigma,T)$ 是 $(Gamma,lambda x:T_1.t_2)$ 的解以及反演引理可得，对某个 $T_2$，有 $sigma Gamma,x:sigma T_1 tack.r sigma t_2:T_2$ 且 $T=sigma T_1 -> T_2$。由归纳假设，存在 $((Gamma,x:T_1),t_2,S_2,C)$ 的解 $(sigma',T_2)$，其 $sigma' without cal(X)$ 与 $sigma$ 一致。现在，$cal(X)$ 不能包含 $T_1$ 中任何类型变量。故 $sigma'T_1=sigma T_1$，并且 $sigma'S=sigma'(T_1 -> S_2)=sigma T_1 -> sigma'S_2=sigma T_1 -> T_2=T$。因此 $(sigma',T)$ 是 $(Gamma,lambda x:T_1.t_2,T_1 -> S_2,C)$ 的解。
- CT-App。$t=t_1 thin t_2$，$Gamma tack.r t_i:S_i bar.v_(cal(X)_i) C_i$（$i=1,2$）。两新鲜变量集不交，$cal(X)_1$ 与 $"FV"(S_2)$ 不交，$cal(X)_2$ 与 $"FV"(S_1)$ 不交。$X$ 不在 $cal(X)_1,cal(X)_2,S_1,S_2,C_1,C_2,Gamma,t_1,t_2$ 中出现。$S=X$，$cal(X)=cal(X)_1 union cal(X)_2 union {X}$，$C=C_1 union C_2 union {S_1=S_2 -> X}$。
  
  由 $(sigma,T)$ 是 $(Gamma,t_1 thin t_2)$ 的解及反演引理可知，$sigma Gamma tack.r sigma t_1:T_1 -> T$ 且 $sigma Gamma tack.r sigma t_2:T_1$。由归纳假设，$(Gamma,t_1,S_1,C_1)$ 有解 $(sigma_1,T_1 -> T)$，$(Gamma,t_2,S_2,C_2)$ 有解 $(sigma_2,T_1)$，且 $sigma_1 without cal(X)_1=sigma=sigma_2 without cal(X)_2$。须给出代换 $sigma'$，使（1）$sigma' without cal(X)$ 与 $sigma$ 一致，（2）$sigma'X=T$，（3）$sigma'$ 合一 $C_1,C_2$，（4）$sigma'$ 合一等式 $S_1=S_2 -> X$，即 $sigma'S_1=sigma'S_2 -> sigma'X$。如下定义 $sigma'$：
  - 对 $cal(X)$ 之外的 $Y$，若 $(Y |-> U) in sigma$，则收入 $Y |-> U$。
  - 对 $Y_1 in cal(X)_1$，若 $(Y_1 |-> U_1) in sigma_1$，则收入 $Y_1 |-> U_1$。
  - 对 $Y_2 in cal(X)_2$，若 $(Y_2 |-> U_2) in sigma_2$，则收入 $Y_2 |-> U_2$。
  - 收入 $X |-> T$。
  
  （1）（2）显然成立。（3）成立是因为 $cal(X)_1$ 与 $cal(X)_2$ 不重叠。为检验（4），先注意新鲜性条件保证 $"FV"(S_1) inter (cal(X)_2 union {X})=emptyset$，所以 $sigma'S_1=sigma_1 S_1$。同理，$sigma'S_2=sigma_2 S_2$。于是 $sigma'S_1=sigma_1 S_1=T_1 -> T=sigma_2 S_2 -> T=sigma'S_2 -> sigma'X=sigma'(S_2 -> X)$。
- 其余情形类似。□

*22.3.8　推论*　设 $Gamma tack.r t:S bar.v_cal(X) C$，且 $cal(X) inter "FV"(Gamma,t)=emptyset$，即推导引入的变量都没有出现在输入的上下文和项中。$(Gamma,t)$ 有解当且仅当 $(Gamma,t,S,C)$ 有解。□

*证明*　设 $(sigma,T)$ 是 $(Gamma,t)$ 的解。由于 $cal(X)$ 中的变量均不出现在 $Gamma,t$ 中，从 $sigma$ 中删去这些变量的映射仍得到 $(Gamma,t)$ 的解。对这个解应用定理 22.3.7 即得 $(Gamma,t,S,C)$ 的一个解。反方向由定理 22.3.5 即得。□

*22.3.9　习题［推荐，★★★］*　在生产用编译器中，CT-App 里非确定地选择新鲜类型变量名的操作，通常会换成调用一个新变量生成函数。它每次返回一个与此前生成的所有名字不同、也与待检查项及上下文中显式提到的所有类型变量不同的新名字。这样的全局 gensym 操作靠修改隐藏的全局变量工作，难以做形式推理。不过，可以把一串未用过的变量名依次“穿”过约束生成规则，相当准确地模拟其行为，数学上也更易处理。

以 $F$ 表示一串互异的类型变量名。把约束生成关系 $Gamma tack.r t:T bar.v_cal(X) C$ 改记为 $Gamma tack.r_F t:T bar.v_(F') C$。$Gamma,F,t$ 是输入，$T,F',C$ 是输出。每当需要新鲜类型变量，就取走 $F$ 的第一个元素，将剩余序列作为 $F'$ 返回。请写出算法的各条规则，并证明它们在适当意义上等价于原来的约束生成规则。□

*22.3.10　习题［推荐，★★］*　用 ML 实现习题 22.3.9 的算法。用以下数据类型表示类型，

```ocaml
type ty =
    TyBool
  | TyArr of ty * ty
  | TyId of string
  | TyNat
```

用 `type constr = (ty * ty) list` 表示约束集。还需要一种表示新鲜变量名的无穷序列的方式。办法很多，下面是用递归数据类型的一种相当直接的做法。

```ocaml
type nextuvar = NextUVar of string * uvargenerator
and uvargenerator = unit -> nextuvar

let uvargen =
  let rec f n () = NextUVar("?X_" ^ string_of_int n, f (n+1))
  in f 0
```

调用 `uvargen ()` 得到形如 `NextUVar(x,f)` 的值，其中 `x` 是一个新鲜的类型变量名，`f` 是同样形式的函数，可继续生成下一个名字。□

*22.3.11　习题［★★］*　说明如何扩充约束生成算法，以处理一般递归函数定义（§11.11）。□

== 22.4　合一 <tapl-22-4>

为了算出约束集的解，我们采用 Hindley（1969）和 Milner（1978）的想法：用合一（Robinson，1971）检验解集是否非空，若非空则找出一个“最佳”元素，所谓最佳，就是所有解都能从它直接生成。

*22.4.1　定义*　若存在代换 $gamma$ 使 $sigma'=gamma compose sigma$，则称代换 $sigma$ 比 $sigma'$ *更一般*（也称*较不具体*），记作 $sigma ⊑ sigma'$。这里按代换的作用判断相等：若两个代换作用于任一类型都得到同一结果，就视为相等。□

*22.4.2　定义*　约束集 $C$ 的 *principal unifier*（也称 *most general unifier*）是满足 $C$ 的一个代换 $sigma$，使每个满足 $C$ 的代换 $sigma'$ 都有 $sigma ⊑ sigma'$。□

*22.4.3　习题［★］*　写出下列约束集的 principal unifier（若存在）。

```
{X=Nat, Y=X→X}              {Nat→Nat=X→Y}
{X→Y=Y→Z, Z=U→W}            {Nat=Nat→Y}
{Y=Nat→Y}                   {}（空约束集）
```
□

*22.4.4　定义*　类型的合一算法见图 22-2。#footnote[这个算法的任何部分都不依赖表达式恰好是类型。它同样能求解任意一种（一阶）表达式之间的相等性约束。]第二行的“令 $C={S=T} union C'$”读作“从集合 $C$ 选取一个约束 $S=T$，以 $C'$ 表示剩下的约束”。把代换作用在约束集上，就是把它分别作用在每个等式的两端。□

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
#align(center)[*图 22-2　合一算法*]

检验 $X in.not "FV"(T)$ 与 $X in.not "FV"(S)$ 的附加条件称为*出现检查*。它们防止算法生成像 $X |-> X -> X$ 那样的循环代换解。对于有限的类型表达式，这样的解没有意义。（如果扩充语言，容许无限类型表达式，即第 20、21 章意义下的递归类型，那么就可以略去出现检查。）

*22.4.5　定理*　算法 unify 总会终止。输入不可合一的约束集时，它报告失败，否则返回一个 principal unifier。更形式地说：

+ 对任意 $C$，$"unify"(C)$ 都停机，要么失败，要么返回一个代换。
+ 若 $"unify"(C)=sigma$，则 $sigma$ 是 $C$ 的合一子。
+ 若 $delta$ 是 $C$ 的合一子，则 $"unify"(C)=sigma$ 且 $sigma ⊑ delta$。□

*证明*　对（1），把约束集 $C$ 的*度*定义为数对 $(m,n)$，其中 $m$ 是 $C$ 中互异类型变量的数目，$n$ 是其中各类型的总大小。容易检验，unify 的每一分支要么立即终止（第一种情形成功，最后一种失败），要么对某个按字典序衡量度严格变小的约束集递归调用 unify。

对（2），直接按计算 $"unify"(C)$ 时递归调用的次数归纳。除了涉及变量的两个情形外，其余都平凡。对变量情形，注意任意约束集 $D$ 都有以下性质：若 $sigma$ 使 $[X |-> T]D$ 合一，则 $sigma compose [X |-> T]$ 使 ${X=T} union D$ 合一。

对（3），同样按递归调用的次数归纳。若 $C$ 为空，算法立即返回平凡代换 $[ ]$，而 $delta=delta compose [ ]$，故 $[ ] ⊑ delta$。否则从 $C$ 中取出一个约束 $S=T$，按等式两端的形状分类。

- $S=T$。因为 $delta$ 使 $C$ 合一，它也使 $C'$ 合一。由归纳假设，算法返回 $sigma$ 且 $sigma ⊑ delta$。
- $S=X$ 且 $X in.not "FV"(T)$。由于 $delta$ 使 $S,T$ 合一，有 $delta(X)=delta(T)$。所以对任意 $U$，$delta(U)=delta([X |-> T]U)$。特别地，由于 $delta$ 合一 $C'$，它也必合一 $[X |-> T]C'$。归纳假设给出 $"unify"([X |-> T]C')=sigma'$，且对某个 $gamma$ 有 $delta=gamma compose sigma'$。因 $"unify"(C)=sigma' compose [X |-> T]$，只须证明 $delta=gamma compose (sigma' compose [X |-> T])$。任取类型变量 $Y$。若 $Y != X$，则右侧作用于 $Y$ 显然是 $(gamma compose sigma')Y=delta Y$。若 $Y=X$，右侧作用于 $X$ 即 $(gamma compose sigma')T=delta X$，如上所示。对所有变量两者都相同，这就证得代换相等。
- $T=X$ 且 $X in.not "FV"(S)$。类似。
- $S=S_1 -> S_2$ 且 $T=T_1 -> T_2$。很直接，只要注意 $delta$ 合一 $ {S_1 -> S_2=T_1 -> T_2} union C' $ 当且仅当它合一 $C' union {S_1=T_1,S_2=T_2}$。

若以上分支均不适用，算法失败。原因只有两类：外层类型构造子不同（例如 $S$ 为 Nat 而 $T$ 是箭头，或相反），或 $S=X$ 且 $X$ 出现在不同于 $X$ 的 $T$ 中（或相反）。第一类显然与 $C$ 可合一矛盾。对第二类，假设给出 $delta S=delta T$，但若 $X$ 出现在 $T$ 内部，则 $delta T$ 总严格大于 $delta S$。于是，unify 若失败则 $C$ 不可合一，与已有合一子 $delta$ 矛盾，此情形不可能发生。□

*22.4.6　习题［推荐，★★★］*　实现合一算法。□

== 22.5　principal type <tapl-22-5>

我们前面指出，只要能把项中的类型变量实例化，使之可定型，就有一种最一般的实例化方式。现在形式化这一观察。

*22.5.1　定义*　设 $(sigma,T)$ 是 $(Gamma,t,S,C)$ 的一个解。若对任何其他解 $(sigma',T')$ 都有 $sigma ⊑ sigma'$，就称 $(sigma,T)$ 为 *principal solution*。此时称 $T$ 为 $t$ 在 $Gamma$ 下的一个 *principal type*。#footnote[principal type 和 principal typing 是不同的概念，见#link(<tapl-22-8>)[原书第 337 页]。] □

*22.5.2　习题［★ ↛］*　在空上下文中求 `λx:X. λy:Y. λz:Z. (x z) (y z)` 的一个 principal type。□

*22.5.3　定理（principal type）*　若 $(Gamma,t,S,C)$ 有解，就有 principal solution。图 22-2 的合一算法能判定它是否有解，并在有解时算出一个 principal solution。□

*证明*　由 $(Gamma,t,S,C)$ 的解的定义和合一的性质即得。□

*22.5.4　推论*　$(Gamma,t)$ 是否有解是可判定的。□

*证明*　由推论 22.3.8 与定理 22.5.3。□

*22.5.5　习题［推荐，★★★ ↛］*　以 `reconbase` 检查器为起点，将习题 22.3.10 和 22.4.6 的约束生成算法与合一算法结合起来，实现一个计算 principal type 的类型检查器。典型的交互如下：

```
λx:X. x;
▶ <fun> : X → X
λz:ZZ. λy:YY. z (y true);
▶ <fun> : (?X0→?X1) → (Bool→?X0) → ?X1
λw:W. if true then false else w false;
▶ <fun> : (Bool→Bool) → Bool
```

名字形如 `?X0` 的类型变量由检查器自动生成。□

*22.5.6　习题［★★★］*　将上述定义（22.3.2 等）扩展到记录时会遇到哪些困难？如何应对？□

principal type 的思想还可用来建立一个比本章算法更具增量性的 type reconstruction 算法。可以交替执行约束生成与求解，这样，算法每一步都会返回一个 principal type。因为类型总是 principal type，算法不会需要重新分析子项：每一步对类型变量的限定都恰好足以保证 typability。这样做的主要好处之一是能更精确地指出用户程序中的错误。

*22.5.7　习题［★★★ ↛］*　修改习题 22.5.5 的解答，使它增量地执行合一并返回 principal type。□

== 22.6　隐式类型标注 <tapl-22-6>

支持 type reconstruction 的语言通常允许把 λ 抽象上的类型标注全部省略。一种做法（§22.2 曾提到）是让语法分析器用新生成的类型变量补全省略的标注。更好的办法是在项的语法中加入无标注抽象，并为 constraint typing 关系增加相应的规则。

$ frac(X in.not cal(X) quad (Gamma,x:X) tack.r t_1:T bar.v_cal(X) C,
Gamma tack.r lambda x.t_1:X -> T bar.v_(cal(X) union {X}) C) quad "(CT-AbsInf)" $

与把无标注抽象当作语法糖相比，这样描述更直接。它还在一个微小而有用的地方增强了表达力：若复制一个无标注抽象，CT-AbsInf 允许为每个副本选择不同的变量作为参数类型。反之，若把无标注抽象视作已经标上一个看不见的类型变量，复制的多个表达式就会共享同一参数类型。这一区别在下一节讨论 let 多态时很重要。

== 22.7　let 多态 <tapl-22-7>

*多态*泛指允许同一段程序在不同上下文中以不同类型使用的一类语言机制（§23.2 将详细讨论几种多态）。上述 type reconstruction 算法可推广为一种简单的多态，称为 *let 多态*（也称 ML 风格多态或 Damas–Milner 多态）。这种特性最初出现在 ML 的原始方言中（Milner，1978），后来被若干成功的语言设计吸收，成为常用结构的强大泛型库的基础。这些结构包括列表、数组、树、散列表、流和用户界面控件等。

下面这个例子说明为什么需要 let 多态。定义一个简单函数 double，将它的第一个参数连续两次应用于第二个参数：

```
let double = λf:Nat→Nat. λa:Nat. f(f(a)) in
double (λx:Nat. succ (succ x)) 2;
```

因为想把 double 应用于 `Nat→Nat` 型的函数，所以选择类型标注使 double 的类型为 `(Nat→Nat)→(Nat→Nat)`。也可以给出另一种定义，让它对布尔函数做同样的事：

```
let double = λf:Bool→Bool. λa:Bool. f(f(a)) in
double (λx:Bool. x) false;
```

却不能把同一个 double 既用于布尔值又用于数。如果同一程序中两种用途都需要，就得定义两个只在类型标注上不同的版本：

```
let doubleNat  = λf:Nat→Nat. λa:Nat. f(f(a)) in
let doubleBool = λf:Bool→Bool. λa:Bool. f(f(a)) in
let a = doubleNat (λx:Nat. succ (succ x)) 1 in
let b = doubleBool (λx:Bool. x) false in ...
```

即便在 double 中用类型变量标注抽象，写成 `let double = λf:X→X. λa:X. f(f(a)) in ...` 也无济于事。例如，

```
let double = λf:X→X. λa:X. f(f(a)) in
let a = double (λx:Nat. succ (succ x)) 1 in
let b = double (λx:Bool. x) false in ...
```

在 `a` 的定义中调用 `double` 会生成约束 `X→X = Nat→Nat`，在 `b` 的定义中则生成 `X→X = Bool→Bool`。这两个等式对 $X$ 提出了无法同时满足的要求，整个程序也就无法定型。

问题出在同一个 $X$ 兼任了两个角色。计算 `a` 时，`double` 的第一个实参必须是函数，它的参数类型和结果类型都必须是第二个实参的类型 `Nat`。计算 `b` 时，它的两个实参之间也要满足类似的关系。但共用一个 $X$ 却额外要求两次调用的第二个实参也必须同型。

要解除这项多余的约束，就得让 `double` 的每次调用都各用一个独立的类型变量。这很容易办到。第一步是修改 let 的普通类型规则。原先的规则为右侧 $t_1$ 计算类型，再用它作为绑定变量 $x$ 的类型来计算主体 $t_2$ 的类型：

$ frac(Gamma tack.r t_1:T_1 quad (Gamma,x:T_1) tack.r t_2:T_2,Gamma tack.r "let" x=t_1 "in" t_2:T_2) quad "(T-Let)". $

新规则把 $t_1$ 代入主体中 $x$ 的位置，然后检查展开后的表达式：

$ frac(Gamma tack.r [x |-> t_1]t_2:T_2,Gamma tack.r "let" x=t_1 "in" t_2:T_2) quad "(T-LetPoly)". $

用同样的方式可以写出 let 的 constraint typing 规则：

$ frac(Gamma tack.r [x |-> t_1]t_2:T_2 bar.v_cal(X) C,Gamma tack.r "let" x=t_1 "in" t_2:T_2 bar.v_cal(X) C) quad "(CT-LetPoly)". $

实际上，修改后的 let 类型规则相当于在计算类型之前先执行一步求值：
$ "let" x=v_1 "in" t_2 --> [x |-> v_1]t_2 quad "(E-LetV)". $

第二步是用 §22.6 的隐式标注抽象重写 double：

```
let double = λf. λa. f(f(a)) in
let a = double (λx:Nat. succ (succ x)) 1 in
let b = double (λx:Bool. x) false in ...
```

把 CT-LetPoly 与 CT-AbsInf 结合起来，就得到了想要的结果。CT-LetPoly 将 double 的定义复制两份，CT-AbsInf 为各个抽象指派不同的类型变量，余下的事由通常的约束求解完成。

不过，在实际使用这套规则之前，还得解决几个问题。若 let 主体恰好没有用到所绑定的变量，类型检查就会完全略过它的定义。例如，`let x = <无法定型的项> in 5` 这样的程序也能通过类型检查。可在规则中加一个前提，并在 CT-LetPoly 中作相应修改，保证 $t_1$ 可定型：

$ frac(Gamma tack.r [x |-> t_1]t_2:T_2 quad Gamma tack.r t_1:T_1,Gamma tack.r "let" x=t_1 "in" t_2:T_2) quad "(T-LetPoly)". $

相关的另一个问题是，若 $x$ 在主体中出现多次，则无论右侧定义中是否含有隐式标注的抽象，每次出现都会让整个右侧重做一次类型检查。右侧自身又可能含有 let 绑定，这条规则的工作量就可能随原项的大小呈指数增长！

为避免重复检查，具有 let 多态的语言在实际实现中采用了一种更巧妙（但形式上等价）的规则表述。大致说来，在上下文 $Gamma$ 中检查项 `let x=t₁ in t₂` 分以下几步。

+ 用 constraint typing 规则为右侧 $t_1$ 算出类型 $S_1$ 及相关的约束集 $C_1$。
+ 用合一找出约束集 $C_1$ 的一个 most general unifier $sigma$，把它作用于 $S_1$（也作用于 $Gamma$），得到 $t_1$ 的 principal type $T_1$。
+ *泛化* $T_1$ 中剩余的变量。若这些变量是 $X_1,…,X_n$，则记 $t_1$ 的 *principal type scheme* 为 $forall X_1 … X_n.T_1$。这里要小心，不能泛化在 $sigma Gamma$ 中自由出现的变量，这些变量仍把 $t_1$ 的类型与周围环境联系在一起。例如在 `λf:X→X. λx:X. let g=f in g(x)` 中，不应泛化 `g` 的类型 `X→X` 中的 $X$，否则便会允许下面这样错误的程序：
  ```
  (λf:X→X. λx:X. let g=f in g(0))
    (λx:Bool. if x then true else false)
    true;
  ```
+ 在代换后的上下文 $sigma Gamma$ 中，为绑定变量 $x$ 记下类型方案 $forall X_1 … X_n.T_1$，再开始检查主体 $t_2$。此时上下文一般给每个自由变量关联的是类型方案。
+ 每次在 $t_2$ 中遇到 $x$，查出它的类型方案 $forall X_1 … X_n.T_1$。生成新鲜类型变量 $Y_1,…,Y_n$，用它们将方案实例化，所得 $[X_1 |-> Y_1,…,X_n |-> Y_n]T_1$ 就用作这次出现的 $x$ 的类型。#footnote[引入泛化和实例化后，用类型变量作显式标注和由约束生成算法为无标注抽象创建变量的区别就不重要了。无论哪种情况，let 右侧都会得到一个含变量的类型，该变量在加入上下文前被泛化，每次实例化时换成新鲜变量。]

与在检查前一律代换掉 let 表达式的朴素方法相比，这个算法高效得多。几十年的经验表明，对实际程序，它的耗时看上去与输入程序的大小“基本成线性关系”。所以，当 Kfoury、Tiuryn 和 Urzyczyn（1990）以及独立工作的 Mairson（1990）证明它的最坏复杂度仍然是指数级时，人们相当吃惊！他们的例子使用层层嵌套的 let，使展开后的类型大小随表达式的大小呈指数增长。下面是 Mairson（1990）的一个例子，采用 OCaml 语法。#footnote[译注：按作者勘误，这个程序在 OCaml 中的实际耗时还取决于出现检查和类型打印的实现。这里只用它说明展开后的类型可以有多大。]

```ocaml
let f0 = fun x -> (x,x) in
let f1 = fun y -> f0(f0 y) in
let f2 = fun y -> f1(f1 y) in
let f3 = fun y -> f2(f2 y) in
let f4 = fun y -> f3(f3 y) in
let f5 = fun y -> f4(f4 y) in
f5 (fun z -> z)
```

不妨在 OCaml 顶层交互环境中依次定义 `f0`、`f1` 等函数，观察它们的类型如何增长。进一步讨论见 Kfoury、Tiuryn 和 Urzyczyn（1994）。

最后还有一点，设计具有 let 多态的完整程序设计语言时，必须留意多态与可变存储单元等带副作用特性间的相互作用。一个简单例子就能说明危险何在：

```
let r = ref (λx. x) in
(r := (λx:Nat. succ x);
 (!r)true);
```

按上面的算法，let 右侧的 principal type 是 `Ref(X→X)`。因为 X 没有在别处出现，这个类型可泛化为 `∀X.Ref(X→X)`，把 r 加入上下文时便给它这个类型方案。检查赋值时，将它实例化为 `Ref(Nat→Nat)`；检查解引用后的应用时，又实例化为 `Ref(Bool→Bool)`。这破坏了类型系统的 soundness，因为求值最后会把 succ 应用于 true。

这里的问题是类型规则与求值规则脱了节。本节的类型规则说，见到 let 表达式就立即把右侧代入主体。求值规则却要等右侧归约到值才允许代换。类型规则看见 ref 构造子的两次使用，在不同的假设下分别分析它们，运行时却只实际分配了一个引用。

有两种办法修正这个错位，修改求值或修改类型规则。前者会把 let 的求值规则改为以下形式。#footnote[严格说来，因为讨论的是有引用的语言，应该像第 13 章那样给规则标上存储：$("let" x=t_1 "in" t_2) bar.v mu --> [x |-> t_1]t_2 bar.v mu$（E-Let）。]

$ "let" x=t_1 "in" t_2 --> [x |-> t_1]t_2 quad "(E-Let)". $

按这种策略，上面那个危险例子的第一步会用 r 的定义代换它，得到

```
(ref (λx. x)) := (λx:Nat. succ x);
(!(ref (λx. x))) true;
```

这完全安全！第一行创建一个起初含恒等函数的引用单元，并将 `λx:Nat. succ x` 写入其中。第二行创建另一个含恒等函数的引用，读出内容，并将其应用于 true。不过，这也表明，调整求值规则来迁就类型规则会产生颇为奇特的语义，不再符合通常对按值调用次序的直觉。（采用非按值调用求值策略的命令式语言并非闻所未闻［Augustsson，1984］，但因为很难理解和控制运行时副作用的先后次序，它们一直不流行。）

较好的办法是保留求值规则，给类型规则加上*值限制*：只有当 let 绑定的右侧是一个语法值时，才能多态地使用该绑定，即才能泛化其自由类型变量。于是在危险例子中，加入上下文的 r 的类型是单态的 `Ref(X→X)`。赋值产生的约束要求 $X$ 等于 `Nat`，而检查接下来的应用时必须让 `Nat` 与 `Bool` 合一，因而检查失败。

值限制解决了类型安全问题，表达力上付出了一定代价。我们再也不能在 let 右侧既做实质性的计算、又让该表达式获得多态类型方案。令人意外的是，这项限制在实践中几乎没有影响。Wright（1995）考察了大量用 1990 年版 Standard ML（Milner、Tofte 和 Harper，1990）编写的代码。该方言借助弱类型变量，允许更灵活的 let 类型规则。Wright 却发现，样本中除极少数例外，let 绑定的右侧本来就是语法值。这一观察大致平息了争论。到本书写作时，采用 ML 风格 let 多态的主要语言都已接受值限制。

*22.7.1　习题［★★★ ↛］*　实现本节概述的算法。□

== 22.8　文献说明 <tapl-22-8>

λ 演算的 principal type 概念至少可以追溯至 Curry 在 20 世纪 50 年代的工作（Curry 和 Feys，1958）。Hindley（1969）根据 Curry 的想法给出了计算 principal type 的算法。Morris（1968）和 Milner（1978）也独立发现了类似算法。在命题逻辑中，这些想法出现得更早，或许可以追溯到 20 年代的 Tarski，至少肯定可以追溯到 50 年代的 Meredith 堂兄弟（Lemmon、Meredith、Meredith、Prior 和 Thomas，1957）。David Meredith 于 1957 年首次在计算机上实现了它们。更多历史评述见 Hindley（1997）。

合一（Robinson，1971）是计算机科学许多领域的基本工具。详尽的导论如 Baader 和 Nipkow（1998）、Baader 和 Siekmann（1994）、Lassez 和 Plotkin（1991）。

Milner（1978）首次描述了 ML 风格的 let 多态。人们提出了多种 type reconstruction 算法，以 Damas 和 Milner（1982）的经典算法 W 尤为著名（另见 Lee 和 Yi，1998）。算法 W 与本章表述的主要差别在于，前者专门针对“纯 type reconstruction”，也就是给完全无类型的 λ 项指派 principal type；我们则混合类型检查和 type reconstruction，允许项中出现显式类型标注，其中可以含有变量，也可以没有。这使技术表述略为复杂，尤其在完备性定理 22.3.7 的证明中，必须仔细区分程序员的类型变量和约束生成规则引入的变量，但也使本章与其他章节的风格更为契合。

Cardelli（1987）的经典论文阐述了许多实现问题。对 type reconstruction 算法的其他讲解见 Appel（1998）、Aho 等（1986）及 Reade（1989）。一个称为 mini-ML 的核心系统有特别优雅的表述（Clement、Despeyroux、Despeyroux 和 Kahn，1986），常被用作理论讨论的基础。Tiuryn（1990）综述了多种 type reconstruction 问题。

不要把 *principal type* 和相近的 *principal typing* 混淆。计算 principal type 时，上下文 $Gamma$ 和项 $t$ 都是输入，principal type $T$ 是输出。计算 principal typing 的算法只将 $t$ 作为输入，同时输出 $Gamma$ 和 $T$。换言之，算法还会求出为 $t$ 定型时对其自由变量所需的最弱类型假设。principal typing 可用于支持分离编译和“最智能的重编译”，执行增量类型推断，以及精确定位类型错误。可惜有不少语言，特别是 ML，具有 principal type 却没有 principal typing。见 Jim（1996）。

ML 风格多态兼具强大的能力与简单的形式，在语言设计的诸多选择中恰到好处。将它与其他复杂的类型特性混合，却往往十分微妙。这方面最大的成功也许是对记录的 type reconstruction 的简洁处理，由 Wand（1987）提出，又由 Wand（1988、1989b）、Rémy（1989、1990、1992a、1992b、1998）及许多人进一步发展。其想法是引入一种叫作*行变量*的新变量，取值范围为由字段标签及相关类型组成的整“行”。利用简单形式的等式合一求解含行变量的约束集，见习题 22.5.6。Garrigue（1994）等人发展了处理变体类型的相关方法。这些技术又扩展到一般的类型类（Kaes，1988；Wadler 和 Blott，1989）、约束类型（Odersky、Sulzmann 和 Wehr，1999）与限定类型（Jones，1994b、1994a）。这些工作构成了 Haskell 类型类系统的基础（Hall 等，1996；Hudak 等，1992；Thompson，1999），Mercury（Somogyi、Henderson 和 Conway，1996）和 Clean（Plasmeijer，1998）也有类似的思想。

Wells（1994）证明，第 23 章中更强的 impredicative polymorphism 的 type reconstruction 不可判定。实际上，这个系统的若干种 partial type reconstruction 也不可判定。§23.6 和 §23.8 将进一步讨论这些结果，以及把 ML 风格 type reconstruction 和 rank-2 polymorphism 等更强的多态形式结合起来的方法。

对于 ML 风格 type reconstruction 与子类型的结合，已有一些可喜的初步结果（Aiken 和 Wimmers，1993；Eifrig、Smith 和 Trifonov，1995；Jagannathan 和 Wright，1995；Trifonov 和 Smith，1996；Odersky、Sulzmann 和 Wehr，1999；Flanagan 和 Felleisen，1997；Pottier，1997），但实用的检查器尚未广泛应用。

已有工作表明，将 ML 风格 type reconstruction 扩展到递归类型（第 20 章）并没有重大困难（Huet，1975、1976）。相对于本章的算法，唯一显著的差别在合一的定义中，需要省略出现检查（它原本确保合一算法返回无环代换）。这样一来，为保证终止，还需修改合一算法所用的数据表示，使其保留共享，例如使用能够原地修改的指针结构（其中可能有环）。高性能实现中常用这类表示。

另一方面，type reconstruction 与递归定义的项结合时，会遇到一个棘手问题，称为*多态递归*。ML 中递归函数定义有一条简单且没有问题的类型规则：在自身定义的主体中，递归函数只能单态使用（即所有递归调用都必须具有相同的参数类型和结果类型），但在程序的其余部分可以多态使用（以不同的参数和结果类型调用）。Mycroft（1984）和 Meertens（1983）为递归定义提出了多态类型规则，允许一个递归函数在自身主体中以不同类型实例化来递归调用。这个扩展常称为 Milner–Mycroft 演算。Henglein（1993）及独立工作的 Kfoury、Tiuryn 和 Urzyczyn（1993a）证明其 type reconstruction 问题不可判定。两份证明都依赖于（不受限制的）半合一问题的不可判定性，后者由 Kfoury、Tiuryn 和 Urzyczyn（1993b）证明。
