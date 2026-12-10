#import "figures/rules.typ": added, derivation, elided, grammar, infer, rule-figure, section

#let el(b) = box(grid(align: center, row-gutter: 4pt, $dots.v$, b))
#let kk = math.class("relation", $::$)
#let wf = $diamond.stroked$
#let Fw = $F^omega_(times eta)$
#let llet = $lambda_"let"$
#let lLM = $lambda^(⦇⦈)$
#let mb(x) = $⦇#x⦈$
#let Wv = $W_v$
#let Sg(x) = $"S"(#x)$
#let p1 = $pi_1$
#let ps(x) = $lr(|#x|)_"s"$
#let pd(x) = $lr(|#x|)_"d"$
#let tr(x) = $lr(|#x|)$
#let tLM = $tack_(cal(L M))$
#let tS = $tack_cal(S)$
#let Xm = $X_m$
#let xm = $x_m$
#let p2 = $pi_2$
#let lS = $lambda_cal(S)$
#let atk = math.class("relation", $tack#h(-0.15em)class("normal", triangle.filled.small.r)$)
#let peq = math.class("relation", $<=>$)
#let seq = math.class("relation", $<->$)
#let whr = math.class("relation", $arrow.r.squiggly$)
#let nwhr = math.class("relation", $cancel(arrow.r.squiggly, angle: #60deg)$)
#let whn = math.class("relation", $arrow.b.double$)
#let iss = math.class("relation", $bold("is")$)
#let Nat = $"Nat"$
#let Int = $"Int"$
#let Bool = $"Bool"$
#let dom = $"dom"$
#let sb(x, v) = $[#x |-> #v]$
#let lett(x, t1, t2) = $"let" #x = #t1 "in" #t2$

= 第 9 章　类型定义 <atapl-9>

#align(right)[_Christopher A. Stone_]

有趣的类型系统的实际应用往往涉及庞大而复杂的类型，因此有办法缩写这些类型是有用的。最简单的想法是把这些定义纯粹当作元层次的构造（派生形式）来处理，这种方法在理论上几乎没有什么复杂之处。例如，在带递归类型和变体类型的语言（例如 TAPL 第 20 章中的 $lambda_mu$）中，我们可以定义

$ Nat & eq.def mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r \
  "NatList" & eq.def mu X . chevron.l "nil" : "Unit", "cons" : Nat times X chevron.r $

此后，列表的 cons 函数就可以描述为具有类型 $Nat -> "NatList" -> "NatList"$，而不是大得多的类型

$ & (mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r) -> \
  & (mu X . chevron.l "nil" : "Unit", "cons" : (mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r) times X chevron.r) \
  -> & (mu X . chevron.l "nil" : "Unit", "cons" : (mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r) times X chevron.r) $

只要这些定义不是循环的，它们就是方便但非本质的语法糖。原则上，符号名都可以被替换为它们的定义，因此在对语言本身进行推理时我们可以忽略它们：我们可以非形式地写出诸如 $Nat -> "NatList" -> "NatList"$ 这样的类型，但“正式地”我们总是指相应的展开后的类型。

然而，从所研究的语言中省略类型定义并不总是可能的或切实可行的。在某些情况下，类型定义明确地是语言本身的一部分。例如，ML 语言允许用户使用 `type` 关键字进行类型定义。C 和 C++ 允许用 `typedef` 关键字作类似的定义。

另一方面，语言的实现可能会保留定义而不是把它们代换掉；展开所有定义可能导致类型大得多。诸如 DAG 表示和散列合并（Shao、League 和 Monnier，1998）这样的技术可以缓解这一问题，但其结果的可读性可能会大大降低：如果一个类型最初是用缩写写出的，那么在显示该类型时（例如，如 TAPL §11.4 中所讨论的，在类型检查期间报告错误时）往往希望保留这些缩写。

如果语言或其实现中包含类型定义，我们仍然希望知道诸如类型安全这样的性质继续成立，并且我们的算法（例如用于类型检查或代码变换的算法）是正确的。然而，加入定义机制可能会以并不立即显然的方式改变类型系统的性质。例如，设 $X$ 是一个把类型映为类型的算子。在 $F^omega$ 中，类型等价 $X thin T_1 equiv X thin T_2$ 成立当且仅当 $T_1 equiv T_2$。但如果 $X$ 被定义为常值算子 $lambda Y kk * . Int$，那么 $X thin T_1 equiv X thin T_2$ 就突然对任意的 $T_1$ 和 $T_2$ 都成立了。

随着定义机制变得更为精巧，保证正确的实现可能会更加困难。例如，在模块定义（大致使用第 8 章的语法）

```
module n = mod
             type t = Nat
             val  x : t = 3
           end
```

之后，我们可以把 `n.t` 用作 `Nat` 的同义词。在这种情况下，我们所拥有的定义不是针对简单名字 `t` 的，而是针对整个投影 `n.t` 的。此外，模块分量可以被间接引用；我们不能仅仅通过把 `n.t` 替换为 `Nat` 来消除这个类型定义。例如，进一步的定义

```
module n’ = n
module diag = λ(p : sig
                      type t
                      val x : t
                    end).
                mod
                  type u = p.t × p.t
                  val  y : u = {p.x, p.x}
                end
module nn = diag(n’)
```

中没有任何地方提到投影 `n.t`，然而正确的类型检查器仍必须得出结论：`n′.t` 是 `int` 的同义词（按定义，`n′` 的分量与 `n` 的分量相同），并且 `nn.u` 等于类型 `int × int`（由 `diag` 的定义保证）。#footnote[按上文 `type t = Nat`，此处的 `int` 应为 `Nat`。——译者注]此外，函子结果中 `u` 的定义依赖于特定的函子参数，为了对 `diag` 的进一步使用进行类型检查，必须保留这一定义。

因此，把类型定义作为原始概念来研究是有用的。这里的重点是类型的定义，因为它们对类型等价和类型检查，进而对诸如安全性这样的语言性质，影响最为显著。不过，研究项层次的定义及其对项等价的影响时，也使用非常类似的方法。

我们考察向语言中加入类型定义的三种方法。9.1 节定义语言 $llet$，它向定型上下文中加入类型变量的原始定义。上下文可以记录 $X kk K$（如果 $X$ 是一个 kind 为 $K$ 的未知类型变量），也可以记录 $X kk K = T$（如果已知 $X$ 等于 kind 为 $K$ 的类型 $T$）。这一机制直接允许类似于上面 NatList 那样的定义。

9.2 节通过考虑一个基于半透明和的二等模块演算 $lLM$，把第 8 章的部分内容形式化。我们同样可以选择只指定 kind，或者同时指定 kind 和定义，但现在所有的类型定义都出现在模块接口中。这需要规定一个模块和接口的语言，并且还引入了一种有限形式的依赖类型（因为包含项的模块可以出现在类型中）。

最后，9.3 节定义 $lS$，它是 $llet$ 的推广，把定义纳入 kind 系统本身。kind $*$ 归类所有普通的类型，而新的、更精确的 *singleton kind* $S(T)$ 只归类那些与 $T$ 等价的普通类型。这使得在任何指定 kind 的地方都可以进行定义。然后，我们通过证明可以用阶段分离变换把模块翻译掉，来把 $lLM$ 与 $lS$ 联系起来。

所有三个系统都被描述为 $Fw$ 的变体，$Fw$ 是用积类型和外延性（eta）扩展的高阶多态 λ 演算。这个基础语言的类型和 kind 在图 9-1 中给出，项在图 9-2 中给出。尽管不是系统形式上的一部分，许多例子仍将假定存在人们熟悉的基本类型（例如 Nat 或 Bool）和项（例如数值常量和加法）。

$Fw$ 的表述中最不寻常的方面是使用了判断 $Gamma tack wf$，它把 $Gamma$ 是良构上下文这一概念形式化了（见 TAPL 30.3.18）。如果所有绑定变量都不相同，并且上下文中的每个类型相对于上下文中前面的部分都是良构的，那么这个定型上下文就是良构的。为了便于使用这个系统，所有判断都被设计为（直接或间接地）要求其定型上下文是良构的。

项的求值规则是标准的，故从略。

#rule-figure("9-1", [$Fw$ 的类型与 kind], [$Fw$], breakable: true)[
#grammar(
  ($T$, [类型：], (($X$, [类型变量]), ($T -> T$, [函数类型]), ($T times T$, [序对类型]), ($forall X kk K . T$, [全称类型]), ($lambda X kk K . T$, [类型算子抽象]), ($T thin T$, [类型算子应用]))),
  ($K$, [kind：], (($*$, [真类型的 kind]), ($K => K$, [类型算子的 kind]))),
)
#section[上下文有效性][$Gamma tack wf$]
$ dot.c tack wf quad ("CTX-Empty") quad quad (Gamma tack T kk * quad x in.not dom(Gamma)) / (Gamma, x : T tack wf) quad ("CTX-Type") quad quad (Gamma tack wf quad X in.not dom(Gamma)) / (Gamma, X kk K tack wf) quad ("CTX-Kind") $
#section[kinding][$Gamma tack T kk K$]
$ (X kk K in Gamma quad Gamma tack wf) / (Gamma tack X kk K) quad ("K-Var") quad quad (Gamma, X kk K_1 tack T_2 kk K_2) / (Gamma tack lambda X kk K_1 . T_2 kk K_1 => K_2) quad ("K-Abs") $
$ (Gamma tack T_1 kk K_11 => K_12 quad Gamma tack T_2 kk K_11) / (Gamma tack T_1 thin T_2 kk K_12) quad ("K-App") quad quad (Gamma tack T_1 kk * quad Gamma tack T_2 kk *) / (Gamma tack T_1 -> T_2 kk *) quad ("K-Arrow") $
$ (Gamma tack T_1 kk * quad Gamma tack T_2 kk *) / (Gamma tack T_1 times T_2 kk *) quad ("K-Times") quad quad (Gamma, X kk K_1 tack T_2 kk *) / (Gamma tack forall X kk K_1 . T_2 kk *) quad ("K-All") $
#section[类型等价][$Gamma tack S equiv T kk K$]
$ (Gamma tack T kk K) / (Gamma tack T equiv T kk K) quad ("Q-Refl") quad quad (Gamma tack T equiv S kk K) / (Gamma tack S equiv T kk K) quad ("Q-Sym") quad quad (Gamma tack S equiv U kk K quad Gamma tack U equiv T kk K) / (Gamma tack S equiv T kk K) quad ("Q-Trans") $
$ (Gamma tack S_1 equiv T_1 kk * quad Gamma tack S_2 equiv T_2 kk *) / (Gamma tack S_1 -> S_2 equiv T_1 -> T_2 kk *) quad ("Q-Arrow") quad quad (Gamma tack S_1 equiv T_1 kk * quad Gamma tack S_2 equiv T_2 kk *) / (Gamma tack S_1 times S_2 equiv T_1 times T_2 kk *) quad ("Q-Times") $
$ (Gamma, X kk K_1 tack S_2 equiv T_2 kk *) / (Gamma tack forall X kk K_1 . S_2 equiv forall X kk K_1 . T_2 kk *) quad ("Q-All") quad quad (Gamma, X kk K_1 tack S_2 equiv T_2 kk K_2) / (Gamma tack lambda X kk K_1 . S_2 equiv lambda X kk K_1 . T_2 kk K_1 => K_2) quad ("Q-Abs") $
$ (Gamma tack S_1 equiv T_1 kk K_11 => K_12 quad Gamma tack S_2 equiv T_2 kk K_11) / (Gamma tack S_1 thin S_2 equiv T_1 thin T_2 kk K_12) quad ("Q-App") $
$ (Gamma, X kk K_11 tack S_12 equiv T_12 kk K_12 quad Gamma tack S_2 equiv T_2 kk K_11) / (Gamma tack (lambda X kk K_11 . S_12) S_2 equiv sb(X, T_2) T_12 kk K_12) quad ("Q-Beta") quad quad (Gamma, X kk K_1 tack S thin X equiv T thin X kk K_2) / (Gamma tack S equiv T kk K_1 => K_2) quad ("Q-Ext") $
]

#rule-figure("9-2", [$Fw$ 的项], [], breakable: true)[
#grammar(
  ($t$, [项：], (($x$, [变量]), ($lambda x : T . t$, [抽象]), ($t thin t$, [应用]), ($lambda X kk K . t$, [类型抽象]), ($t [T]$, [类型应用]), (${t, t}$, [序对]), ($t.1$, [第一投影]), ($t.2$, [第二投影]))),
)
#section[定型][$Gamma tack t : T$]
$ (x : T in Gamma quad Gamma tack wf) / (Gamma tack x : T) quad ("T-Var") quad quad (Gamma, x : T_1 tack t_2 : T_2) / (Gamma tack lambda x : T_1 . t_2 : T_1 -> T_2) quad ("T-Abs") quad quad (Gamma tack t_1 : T_11 -> T_12 quad Gamma tack t_2 : T_11) / (Gamma tack t_1 thin t_2 : T_12) quad ("T-App") $
$ (Gamma, X kk K_1 tack t_2 : T_2) / (Gamma tack lambda X kk K_1 . t_2 : forall X kk K_1 . T_2) quad ("T-TAbs") quad quad (Gamma tack t_1 : forall X kk K_11 . T_12 quad Gamma tack T_2 kk K_11) / (Gamma tack t_1 [T_2] : sb(X, T_2) T_12) quad ("T-TApp") $
$ (Gamma tack t_1 : T_1 quad Gamma tack t_2 : T_2) / (Gamma tack {t_1, t_2} : T_1 times T_2) quad ("T-Pair") quad quad (Gamma tack t_1 : T_11 times T_12) / (Gamma tack t_1.1 : T_11) quad ("T-Proj1") quad quad (Gamma tack t_1 : T_11 times T_12) / (Gamma tack t_1.2 : T_12) quad ("T-Proj2") $
$ (Gamma tack t : S quad Gamma tack S equiv T kk *) / (Gamma tack t : T) quad ("T-Eq") $
]

#footnote[原书图 9-1 的 Q-Ext 以及图 9-2 的 T-Abs、T-App、T-TApp 中有若干符号笔误（如 $:$ 与 $kk$、$->$ 与 $=>$、$T_12$ 误作 $K_12$），这里已径改。——译者注]

== 9.1　定型上下文中的定义 <atapl-9-1>

在及早求值的语言中，副作用使我们无法通过把变量替换为其定义来消除项层次的定义。因此，作为一种替代，封闭作用域的项层次定义常常被当作涉及应用的派生形式来处理，即

$ lett(x, t_1, t_2) eq.def (lambda x : T_1 . t_2) thin t_1 $

其中 $T_1$ 是 $t_1$ 的类型。在带类型算子的语言中，可以在类型层次上使用类似的方法，令

$ lett(X, T_1, T_2) eq.def (lambda X kk K_1 . T_2) thin T_1 $

其中 $K_1$ 是类型 $T_1$ 的 kind。

然而，在项中使用的类型定义并不像人们可能期望的那样对应于多态抽象的实例化。尽管

$ lett(X, Nat, (lambda x : X . x + 1)(4)) $

在语义上是合理的，多态实例化

$ (lambda X kk * . (lambda x : X . x + 1)(4))[Nat] $

却是不良型的，因为它的子项 $lambda X kk * . (lambda x : X . x + 1)(4)$ 是不良型的。

#rule-figure("9-3", [向上下文中加入定义], [$llet$], basis: [扩展 $Fw$], breakable: true)[
#section[新的语法形式]
#grammar(
  ($Gamma$, [上下文：], (($...$, []), ($Gamma, X kk K = T$, [开放作用域定义]))),
  ($t$, [项：], (($...$, []), ($lett(X, T, t)$, [封闭作用域定义]))),
)
#section[类型等价][$Gamma tack S equiv T kk K$]
$ (X kk K = T in Gamma quad Gamma tack wf) / (Gamma tack X equiv T kk K) quad ("Q-Def") $
#section[上下文有效性][$Gamma tack wf$]
$ (Gamma tack T kk K quad X in.not dom(Gamma)) / (Gamma, X kk K = T tack wf) quad ("CTX-Def") $
#section[kinding][$Gamma tack T kk K$]
$ (X kk K = T in Gamma quad Gamma tack wf) / (Gamma tack X kk K) quad ("K-Def") $
#section[定型规则][$Gamma tack t : T$]
$ (Gamma tack T_1 kk K_1 quad Gamma tack T_2 kk * quad Gamma, X kk K_1 = T_1 tack t_2 : T_2) / (Gamma tack lett(X, T_1, t_2) : T_2) quad ("T-TLet") $
#section[求值规则][$t --> t'$]
$ lett(X, T, t) --> sb(X, T) t quad ("E-TLet") $
]

因此，我们通过把类型变量的定义作为一个原始概念来扩展 $Fw$，得到图 9-3 所示的语言 $llet$。上下文的语法被放宽以允许已定义的类型变量，新规则 Q-Def 把类型变量与其定义等同起来。因此，良构类型的等价依赖于定型上下文中的定义。在 $llet$ 中，我们可以证明

$ X kk * = Int tack Int -> X equiv X -> Int kk * $

但不能证明

$ X kk * = Bool tack Int -> X equiv X -> Int kk * $

或

$ X kk * tack Int -> X equiv X -> Int kk * $

这与普通的 $Fw$ 有一个直接的区别：在 $Fw$ 中，只需查看所涉及的两个类型就可以确定类型等价（在这里是 $Int -> X$ 和 $X -> Int$，它们在 $Fw$ 中永远不相等）。

上下文有效性由规则 CTX-Def 扩展，它要求定义在前面的上下文中有意义。因此，良构上下文中的类型定义永远不是循环的，这将保证所有定义在原则上都可以被代换掉。#footnote[如果语言中加入了递归类型，上下文有效性的非循环性要求并不妨碍 $T$ 本身是一个递归类型，就像 Nat 和 NatList 的例子那样。]

新的 kinding 规则 K-Def 查找已定义类型变量的 kind，与 $Fw$ 中针对无定义的类型变量的规则 K-Var 平行。

上下文中的定义是*开放作用域*的；它们可以被看作是周围环境的一部分，可以在任何地方使用。我们也可以用这一机制来描述原始的*封闭作用域*（局部）类型定义的定型；类型检查规则 T-TLet 把定义放进上下文，供检查某个特定的项时使用。因此，例如，在存在自然数和加法的情况下，代码 $lett(X, Nat, (lambda x : X . x + 1)(4))$ 会是良型的；图 9-4 给出了一个证明，其中省略的叶子证明是无趣的上下文有效性检查。

#figure(caption: [$lett(X, Nat, (lambda x : X . x + 1)(4))$ 的定型，其中 $Gamma eq.def X kk * = Nat$], supplement: [图], numbering: _ => "9-4", kind: "atapl-fig",
stack(dir: ttb, spacing: 1.2em,
derivation(
  infer($tack (lett(X, Nat, (lambda x : X . thin x + 1)(4))) : Nat$,
    infer($tack Nat kk *$, infer($tack wf$)),
    infer($Gamma tack (lambda x : X . thin x + 1)(4) : Nat$,
      infer($Gamma tack lambda x : X . thin x + 1 : X -> Nat$, $cal(D)$),
      infer($Gamma tack 4 : X$,
        el($Gamma tack 4 : Nat$),
        infer($Gamma tack Nat equiv X$, el($Gamma tack X equiv Nat$)))))),
[其中 $cal(D)$ 为],
derivation(
  infer($Gamma, x : X tack x + 1 : Nat$,
    infer($Gamma, x : X tack x : Nat$,
      el($Gamma, x : X tack x : X$),
      el($Gamma, x : X tack X equiv Nat$)),
    el($Gamma, x : X tack 1 : Nat$)))
))

下面的命题汇集了 $llet$ 的一些有用的性质。它们都可以通过对推导作归纳来证明。

*9.1.1　命题〔弱化〕*

+ 若 $Gamma_1, Gamma_3 tack T kk K$ 且 $Gamma_1, Gamma_2, Gamma_3 tack wf$，则 $Gamma_1, Gamma_2, Gamma_3 tack T kk K$。
+ 若 $Gamma_1, Gamma_3 tack S equiv T kk K$ 且 $Gamma_1, Gamma_2, Gamma_3 tack wf$，则 $Gamma_1, Gamma_2, Gamma_3 tack S equiv T kk K$。#footnote[原书此处结论中的上下文误作 $Gamma_1, Gamma_2, Gamma_2$。——译者注]□

*9.1.2　命题〔有效性〕*

+ 若对任何判断形式 $cal(J)$ 有 $Gamma tack cal(J)$，则 $Gamma tack wf$。
+ 若 $Gamma_1, Gamma_2 tack wf$，则 $Gamma_1 tack wf$ 且 $dom(Gamma_1) inter dom(Gamma_2) = emptyset$。
+ 若 $Gamma tack T kk K$，则 $"FV"(T) subset.eq dom(Gamma)$。
+ 若 $Gamma tack S equiv T kk K$，则 $Gamma tack S kk K$ 且 $Gamma tack T kk K$。□

*9.1.3　命题〔代换〕*

+ 若对任何判断形式 $cal(J)$ 有 $Gamma_1, X kk K, Gamma_2 tack cal(J)$，并且 $Gamma_1 tack T kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) cal(J)$。
+ 若对任何判断形式 $cal(J)$ 有 $Gamma_1, X kk K = S, Gamma_2 tack cal(J)$，并且 $Gamma_1 tack S equiv T kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) cal(J)$。
+ 若 $Gamma_1, X kk K, Gamma_2 tack S kk L$ 且 $Gamma_1 tack T equiv T' kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) S equiv sb(X, T') S kk L$。□

*9.1.4　习题〔★★，推荐〕*　解释为什么如果从 T-TLet 中省略前提 $Gamma tack T_2 kk *$，类型系统就会是不可靠的。□

*9.1.5　习题〔★★，推荐〕*　假设我们希望向简单类型演算 $lambda_->$ 中加入原始的类型定义。对该语言作什么样的改动是合适的？□

=== 判定等价

与在 $F^omega$ 中一样，在 $llet$ 中进行类型检查最困难的部分是判定类型等价。有多种方法可以处理这一问题。例如，我们可以定义一种归约（和/或并行归约）概念，它允许 β 归约，也允许把变量替换为其定义，后一步称为 *δ 归约*。#footnote[有些作者（例如 Barendregt，1984）则用 δ 归约这一名称指称一个略有不同的过程，即执行内建的原始运算符，例如在把加法和整数常量作为原始概念的语言中把 3+4 替换为 7。]可以证明这样的归约概念是合流的和正规化的（Severi 和 Poll，1994），这就提供了一种确定类型等价的方法：计算正规形，并检查它们在绑定变量改名的意义下是否相等。

然而，如果使用显式定义是为了保持表示较小，那么计算正规形可能是确定类型等价的一种代价高昂的方法。例如，如果我们有如下定义

$ "Pair" & eq.def lambda Y kk * . (Y times Y) \
  "List" & eq.def lambda Y kk * . (mu X . chevron.l "nil" : "Unit", "cons" : {Nat, X} chevron.r) $

那么我们希望能够确定 $"List"("List"("Pair"(Nat)))$ 与 $"List"("List"(Nat times Nat))$ 是等价的，而不必把它们展开为共同的（但明显更大的）正规形。尽管对于任意的类型我们可能做不到更好，但在实践中，代码会重复使用相同的已定义名字，因此简单的短路启发式方法可能会有所帮助。

避免显式构造正规形的一种方法，是如第 6 章所讨论的那样，使用弱头归约同时对类型进行归约和比较。不是把类型完全正规化，而是只归约“最外层”的应用或定义。如果所得的类型恰好具有相同的形状，那么就可以递归地比较类型中相应的子分量。反之，如果两个类型都已弱头正规化但不具有相同的结构，那么这两个类型就不等价，算法可以短路并报告不等价。

图 9-5 以这种方式给出了等价的一个算法式版本。弱头正规化关系 $Gamma atk T_1 whn T_n$ 规定存在一个有限的类型序列 $T_1, ..., T_n$（$n >= 1$），使得每个类型都弱头归约到下一个类型，并且 $T_n$ 是弱头正规的。给定 $Gamma$ 和 $S$，至多有一个 $T$ 使得 $Gamma atk S whn T$。

算法式类型等价判断 $Gamma atk S peq T kk K$ 成立，如果 $S$ 和 $T$#footnote[原书此处误作 $T_1$ 和 $T_2$。——译者注]的弱头正规形在结构上是等价的；对于良构的类型，这就是类型等价的算法式对应物。与第 6 章一样，对于具有箭头 kind 的类型，外延等价在这里是通过把两边都应用于一个新变量并检查结果是否等价来实现的。最后，结构等价判断 $Gamma atk T_1 seq T_2 arrow.t K$ 只对弱头正规的类型实现等价；$T_1$ 和 $T_2$ 必须具有相同的形状，并且它们的子分量必须是算法式等价的。于是 $K$ 将是 $T_1$ 和 $T_2$ 的共同 kind。给定 $Gamma$、$S$ 和 $T$，至多有一条规则可以适用。

#rule-figure("9-5", [带定义的算法式等价], [], breakable: true)[
#section[弱头归约][$Gamma atk T whr T'$]
$ Gamma atk (lambda X kk K_11 . T_12) T_2 whr sb(X, T_2) T_12 quad quad (X kk K = T in Gamma) / (Gamma atk X whr T) quad quad (Gamma atk T_1 whr T'_1) / (Gamma atk T_1 thin T_2 whr T'_1 thin T_2) $
#section[弱头正规化][$Gamma atk T whn T'$]
$ (Gamma atk T whr S quad Gamma atk S whn T') / (Gamma atk T whn T') quad quad (Gamma atk T nwhr) / (Gamma atk T whn T) $
#section[算法式类型等价][$Gamma atk S peq T kk K$]
$ (Gamma atk S whn S' quad Gamma atk T whn T' quad Gamma atk S' seq T' arrow.t *) / (Gamma atk S peq T kk *) quad quad (Gamma, X kk K_1 atk S thin X peq T thin X kk K_2 quad X in.not dom(Gamma)) / (Gamma atk S peq T kk K_1 => K_2) $
#section[结构类型等价][$Gamma atk S seq T arrow.t K$]
$ (X kk K in Gamma) / (Gamma atk X seq X arrow.t K) quad quad (Gamma atk S_1 peq T_1 kk * quad Gamma atk S_2 peq T_2 kk *) / (Gamma atk S_1 -> S_2 seq T_1 -> T_2 arrow.t *) $
$ (Gamma atk S_1 peq T_1 kk * quad Gamma atk S_2 peq T_2 kk *) / (Gamma atk S_1 times S_2 seq T_1 times T_2 arrow.t *) quad quad (Gamma, X kk K_1 atk S_2 peq T_2 kk * quad X in.not dom(Gamma)) / (Gamma atk forall X kk K_1 . S_2 seq forall X kk K_1 . T_2 arrow.t *) $
$ (Gamma atk S_1 seq T_1 arrow.t K_1 => K_2 quad Gamma atk S_2 peq T_2 kk K_1) / (Gamma atk S_1 thin S_2 seq T_1 thin T_2 arrow.t K_2) $
]

#footnote[原书图 9-5 结构类型等价规则的前提中把 $kk *$ 误作 $arrow.t *$，这里已径改。——译者注]方便的是，这个比较算法的正确性可以用与第 6 章相同的逻辑关系证明来证明，只需作少许修改。这里我们感兴趣的是由 kind 归类的类型的等价，但这恰好对应于第 6 章中所考虑的由类型归类的项的等价问题。特别地，这里的 kind $*$ 对应于第 6 章中的基本类型 $b$。把逻辑等价关系改写为针对类型和 kind 的关系（并稍加简化，因为我们没有“unit kind”），就得到：

*9.1.6　定义〔逻辑等价〕*　逻辑等价定义如下：

#pad(left: 2em)[
$Gamma tack S iss T kk K$ 当且仅当下列情形之一成立：\
#h(1em) $K = *$ 且 $Gamma atk S peq T kk *$，\
或 $K = K_1 => K_2$，并且对所有 $S'$、$T'$ 以及所有 $Gamma' supset.eq Gamma$，\
#h(6em) 若 $Gamma' tack S' iss T' kk K_1$，\
#h(6em) 则 $Gamma' tack S thin S' iss T thin T' kk K_2$。□
]

类似地，$gamma$ 或 $delta$ 现在表示把类型变量映为类型的代换。回忆 $gamma[X |-> T]$ 是除了把 $X$ 映为类型 $T$ 之外与 $gamma$ 一致的代换。

与第 6 章最大的不同在于，我们必须对代换更加小心。如果允许把已定义的类型变量替换为一个无关类型的代换，逻辑关系基本定理的证明就无法通过。（具体地说，Q-Def 情形会失败。）下面的定义内置了这一限制，同时仍然容易证明它是对称的和传递的：

*9.1.7　定义*　$Gamma' tack gamma iss delta kk Gamma$ 当且仅当

- 对每个 $X kk K in Gamma$，有 $Gamma' tack gamma(X) iss delta(X) kk K$。
- 对每个 $X kk K = T in Gamma$，有 $Gamma' tack gamma(X) iss delta(X) kk K$，$Gamma' tack gamma(X) iss delta(T) kk K$，以及 $Gamma' tack gamma(T) iss delta(X) kk K$。□

*9.1.8　习题〔★★★，推荐〕*　说明如何改造第 6 章的方法来证明：若 $Gamma tack S kk K$ 且 $Gamma tack T kk K$，则在 $llet$ 中 $Gamma tack S equiv T kk K$ 是否成立是可判定的。□

这个变体算法的一个主要优点是允许进一步的改进。例如，实现可以在归约之前先检查相应分量是否 α 等价。这样，比较 $"List"(T_1)$ 与 $"List"(T_2)$ 的请求可以直接检查 $T_1$ 与 $T_2$ 是否等价，而不必展开 List 的定义。

然而，在尝试优化时必须小心，因为定义的加入改变了类型等价的通常性质。在 $Fw$ 中，等价 $X thin T_1 equiv X thin T_2$ 成立当且仅当 $T_1 equiv T_2$。然而在 $llet$ 风格的语言中，我们可以证明

$ X kk (* => *) = (lambda Y kk * . Nat) tack X thin Nat equiv X thin Bool $

尽管 Nat 和 Bool 并不等价——两个应用都可以被证明等于 Nat。因此，尽管通过证明 $T_1$ 与 $T_2$ 等价来比较 $X thin T_1$ 与 $X thin T_2$ 往往可能比展开 $X$ 的定义更快，但如果参数不等价，我们可能仍然需要考虑展开。#footnote[定义的存在对合一也有影响（例如在 ML 类型推断的实现中）：使 $X thin T_1$ 与 $X thin T_2$ 相等的最一般代换，未必能使 $T_1$ 与 $T_2$ 合一。]

人们可能会想到对上面 $X$ 这样定义完全忽略其参数的变量作特殊处理，但类似的行为可能在更一般的情况下出现。

*9.1.9　习题〔推荐，★★〕*　找出一个定型上下文以及两两不等价的 $T_1$、$T_2$ 和 $T_3$，使得 $X thin T_1 equiv X thin T_2$ 但 $X thin T_2 equiv.not X thin T_3$（因而 $X$ 不能完全忽略其参数）。□

如果同时比较的过程找不到任何捷径，那么它所做的工作就等价于把两个类型完全正规化然后再比较。然而，它在内存上仍可能比分别进行正规化更高效。完整的正规形不会被显式地计算和存储；一旦发现类型的两个子分量相等，它们的归约形式就可以立即丢弃，为比较的其余部分释放内存。

*9.1.10　习题〔★★★，↛〕*　扩展 fullomega 检查器以包含定义，并使类型等价检查尽可能高效。□

== 9.2　模块接口中的定义 <atapl-9-2>

在存在模块的情况下，类型定义常常被允许出现在接口中。ML 式模块系统理论中最有趣的方面，在于跟踪所涉及的类型的信息，因为模块中的类型分量可能具有在语法上并不显然的定义。

把 ML 类模块系统的类型论形式化（如第 8 章所讨论的）的一条研究路线，导出了被称为*半透明和*（Harper 和 Lillibridge，1994）和 *manifest 类型*（Leroy，1994）的演算。这些相似的系统大体上对应于修订版 Standard ML（Milner、Tofte、Harper 和 MacQueen，1997）的模块系统以及（加上一些扩展——见 Leroy［1995］）Objective Caml 的模块系统。

=== 语言 $lLM$

图 9-6 基于 Lillibridge（1997）的演算，定义了一个带二等模块的极简语言 $lLM$。模块不是可以传递给项层次函数的一等值，类似地，接口也不是类型。尽管 $lLM$ 比任何实践中可用的模块系统都简单，它仍然复杂到足以展示第 8 章中讨论的许多问题。

在 ML 中，模块可以按任意顺序包含命名的值分量、类型分量和子模块分量的任意组合。$lLM$ 则从两种原始模块出发构建模块：包含单个未命名项的模块，写作 $mb(t)$；以及包含单个未命名类型的模块，写作 $mb(T kk K)$。原始模块的内容可以用 $!$ 运算符提取出来。

对于每一类模块，都有相应的接口。接口 $mb(T)$ 归类包含类型为 $T$ 的值的原始模块，而不透明接口 $mb(K)$ 归类包含 kind 为 $K$ 的类型的模块。如果包含类型的模块恰好包含 kind 为 $K$ 的类型 $T$（或一个可证明与之等价的类型），那么它也可以具有透明接口 $mb(K = T)$。

#rule-figure("9-6", [$lLM$ 的语法、定型与语义], [$lLM$], basis: [扩展 $Fw$], breakable: true)[
#section[语法]
#grammar(
  ($Gamma$, [上下文：], (($...$, []), ($m : I$, [模块变量]))),
  ($W$, [确定的模块：], (($m$, [变量]), ($mb(v)$, [项模块]), ($mb(T kk K)$, [类型模块]), ($mb(W\, W)$, [配对]), ($W.1$, [第一投影]), ($W.2$, [第二投影]), ($lambda m : I . M$, [函子]))),
  ($Wv$, [模块值：], (($mb(v)$, [项模块]), ($mb(T kk K)$, [类型模块]), ($mb(Wv\, Wv)$, [配对]), ($lambda m : I . M$, [函子]))),
  ($M$, [模块：], (($W$, [确定的模块]), ($mb(t)$, [项模块]), ($mb(M\, M)$, [配对]), ($M.1$, [第一投影]), ($M.2$, [第二投影]), ($M thin M$, [应用]), ($M :> I$, [generative 密封]))),
  ($I$, [接口：], (($mb(T)$, [项接口]), ($mb(K)$, [不透明接口]), ($mb(K = T)$, [透明接口]), ($Sigma m : I . I$, [序对接口]), ($Pi m : I . I$, [函子接口]))),
  ($t$, [项：], (($...$, []), ($!M$, [模块投影]))),
  ($T$, [类型：], (($...$, []), ($!W$, [模块投影]))),
)
#section[派生形式]
$ I_1 times I_2 eq.def Sigma m : I_1 . I_2 quad (m in.not "FV"(I_2)) quad quad I_1 -> I_2 eq.def Pi m : I_1 . I_2 quad (m in.not "FV"(I_2)) $
#section[上下文有效性][$Gamma tack wf$]
$ (Gamma tack I quad m in.not dom(Gamma)) / (Gamma, m : I tack wf) quad ("CTX-Mod") $
#section[良构接口][$Gamma tack I$]
$ (Gamma tack T kk *) / (Gamma tack mb(T)) quad ("I-Term") quad quad (Gamma tack wf) / (Gamma tack mb(K)) quad ("I-Opaque") quad quad (Gamma tack T kk K) / (Gamma tack mb(K = T)) quad ("I-Transp") $
$ (Gamma, m : I_1 tack I_2) / (Gamma tack Sigma m : I_1 . I_2) quad ("I-Sigma") quad quad (Gamma, m : I_1 tack I_2) / (Gamma tack Pi m : I_1 . I_2) quad ("I-Pi") $
#section[子接口][$Gamma tack I <: I'$]
$ (Gamma tack T equiv T' kk *) / (Gamma tack mb(T) <: mb(T')) quad ("SI-Term") quad quad Gamma tack mb(K) <: mb(K) quad ("SI-Opaque") $
$ (Gamma tack T equiv T' kk K) / (Gamma tack mb(K = T) <: mb(K = T')) quad ("SI-Transp") quad quad (Gamma tack T kk K) / (Gamma tack mb(K = T) <: mb(K)) quad ("SI-Forget") $
$ (Gamma tack Pi m : I_11 . I_12 quad Gamma tack I_21 equiv I_11 quad Gamma, m : I_21 tack I_12 <: I_22) / (Gamma tack Pi m : I_11 . I_12 <: Pi m : I_21 . I_22) quad ("SI-Pi") $
$ (Gamma tack Sigma m : I_21 . I_22 quad Gamma tack I_11 <: I_21 quad Gamma, m : I_11 tack I_12 <: I_22) / (Gamma tack Sigma m : I_11 . I_12 <: Sigma m : I_21 . I_22) quad ("SI-Sigma") $
#section[接口等价][$Gamma tack I equiv I'$]
$ (Gamma tack I <: I' quad Gamma tack I' <: I) / (Gamma tack I equiv I') quad ("QI-Eqv") $
#section[kinding][$Gamma tack T kk K$]
$ (Gamma tack W : mb(K)) / (Gamma tack !W kk K) quad ("K-MProj") $
#section[类型等价][$Gamma tack S equiv T kk K$]
$ (Gamma tack T kk K quad Gamma tack W : mb(K = T)) / (Gamma tack !W equiv T kk K) quad ("Q-MProj") $
#section[良构模块][$Gamma tack M : I$]
$ (Gamma tack t : T) / (Gamma tack mb(t) : mb(T)) quad ("M-Term") quad quad (Gamma tack T kk K) / (Gamma tack mb(T kk K) : mb(K = T)) quad ("M-Type") quad quad (Gamma tack M : I' quad Gamma tack I' <: I) / (Gamma tack M : I) quad ("M-Sub") $
$ (Gamma tack wf quad m : I in Gamma) / (Gamma tack m : I) quad ("M-Var") quad quad (Gamma, m : I_1 tack M_2 : I_2) / (Gamma tack lambda m : I_1 . M_2 : Pi m : I_1 . I_2) quad ("M-Abs") quad quad (Gamma tack M_1 : I_1 quad Gamma tack M_2 : I_2) / (Gamma tack mb(M_1\, M_2) : I_1 times I_2) quad ("M-Pair") $
$ (Gamma tack M : Sigma m : I_1 . I_2) / (Gamma tack M.1 : I_1) quad ("M-Fst") quad quad (Gamma tack M : I_1 times I_2) / (Gamma tack M.2 : I_2) quad ("M-Snd") quad quad (Gamma tack M_1 : I_1 -> I_2 quad Gamma tack M_2 : I_1) / (Gamma tack M_1 thin M_2 : I_2) quad ("M-Apply") $
$ (Gamma tack W : mb(K)) / (Gamma tack W : mb(K = !W)) quad ("M-Self") quad quad (Gamma tack Sigma m : I_1 . I_2 quad Gamma tack W : Sigma m : I'_1 . I_2 quad Gamma tack W.1 : I_1) / (Gamma tack W : Sigma m : I_1 . I_2) quad ("M-Self1") $
$ (Gamma tack W : Sigma m : I_1 . I'_2 quad Gamma tack W.2 : I_2) / (Gamma tack W : I_1 times I_2) quad ("M-Self2") quad quad (Gamma tack M : I) / (Gamma tack (M :> I) : I) quad ("M-Seal") $
#section[定型][$Gamma tack t : T$]
$ (Gamma tack M : mb(T)) / (Gamma tack !M : T) quad ("T-Mod-Proj") $
#section[模块求值][$M --> M'$]
$ (t --> t') / (mb(t) --> mb(t')) quad ("EM-Term") quad quad (M_1 --> M'_1) / (mb(M_1\, M_2) --> mb(M'_1\, M_2)) quad ("EM-Pair1") quad quad (M_2 --> M'_2) / (mb(Wv_1\, M_2) --> mb(Wv_1\, M'_2)) quad ("EM-Pair2") $
$ (M_1 --> M'_1) / (M_1.1 --> M'_1.1) quad ("EM-Proj1") quad quad (M_1 --> M'_1) / (M_1.2 --> M'_1.2) quad ("EM-Proj2") $
$ mb(Wv_1\, Wv_2).1 --> Wv_1 quad ("EM-PairBeta1") quad quad mb(Wv_1\, Wv_2).2 --> Wv_2 quad ("EM-PairBeta2") quad quad M_1 :> I_2 --> M_1 quad ("EM-Seal") $
$ (M_1 --> M'_1) / (M_1 thin M_2 --> M'_1 thin M_2) quad ("EM-App1") quad quad (M_2 --> M'_2) / (Wv thin M_2 --> Wv thin M'_2) quad ("EM-App2") quad quad (lambda m : I_11 . M_12) Wv_2 --> sb(m, Wv_2) M_12 quad ("EM-AppAbs") $
#section[项求值][$t --> t'$]
$ (M --> M') / (!M --> !M') quad ("E-MProj") quad quad !mb(v) --> v quad ("E-MProjV") $
]

#footnote[原书图 9-6 的 EM-Pair2 右端误作 $mb(Wv_1\, M_2)$，EM-AppAbs 中的代换误作 $[s |-> Wv_2]$，这里已径改。——译者注]更复杂的模块可以用模块层次的配对运算符 $mb(dot.c\, dot.c)$ 来创建。然后，投影运算符 $.1$ 和 $.2$ 访问这样的序对中的子模块。

模块序对的接口通过指定两个子模块的接口来给出。然而，为了允许诸如“一个包含一个抽象类型以及该类型的一个项的模块”这样的规约，这些接口被允许是依赖的。接口 $Sigma m : I_1 . I_2$ 归类这样的模块序对：其第一个分量满足接口 $I_1$，第二个分量满足 $I_2$，其中后一个接口可以通过名字 $m$ 引用第一个分量的内容。（用第 8 章的词汇来说，$m$ 是模块序对第一个分量的内部名，而两个分量的外部名总是 1 和 2。）

例如，再次考虑由

```
module n = mod
             type t = Nat
             val  x : t = 3
           end
```

定义的模块 `n`。它本质上是一个包含单个类型和单个项的模块，因此可以在 $lLM$ 中编码为

$ mb(mb(Nat kk *)\, mb(3)) $

这个模块满足非常精确的接口

$ Sigma m : mb(* = Nat) . thin mb(Nat) $

它把该模块描述为包含类型 Nat 和一个自然数。这个接口完全等价于

$ Sigma m : mb(* = Nat) . thin mb(!m) $

后者是包含类型 Nat 以及同一类型的一个值的模块所满足的接口。

`n` 的编码还匹配严格更抽象（信息更少）的接口

$ Sigma m : mb(*) . thin mb(!m) $

它只规定该模块包含某个类型以及该类型的一个值。

参数化模块，即函子，只是模块层次的函数。因此，例如，上面定义的 `diag` 函子可以编码为

$ & lambda m : (Sigma m' : mb(*) . mb(!m')). \
  & quad mb(mb(!m.1 times !m.1 kk *)\, mb({!m.2, !m.2})) $

这个函子的参数被要求是一个（在子模块中）包含一个类型以及该类型的一个值的模块序对；它返回一个（在子模块中）包含一个序对类型和一个序对值的模块序对。按照约定，第一投影和第二投影结合得最紧，其次是应用、$!$，最后是诸如 $times$ 这样的二元运算符。因此，这个函子所返回的类型是 $(!(m.1)) times (!(m.1))$。

函子的接口也是依赖的，因为函子结果中的类型可能依赖于函子参数值中所包含的类型。接口 $Pi m : I_1 . I_2$ 归类这样的函子：它们需要一个满足 $I_1$ 的参数，并返回一个满足 $I_2$ 的结果，其中 $I_2$ 可以涉及参数值 $m$。因此，描述编码后的 `diag` 函子的一个可能的最精确接口是

$ & Pi m : (Sigma m' : mb(*) . mb(!m')). \
  & quad (Sigma m'' : mb(* = !m.1 times !m.1) . mb(!m'')) $

在 $Sigma m : I_1 . I_2$ 和 $Pi m : I_1 . I_2$ 中，变量 $m$ 都在 $I_2$ 中被绑定。在 $m$ 不出现于 $I_2$ 中的那些情况下，我们可以省略依赖变量，把非依赖的序对接口写作 $I_1 times I_2$，把非依赖的函子接口写作 $I_1 -> I_2$。

剩下的模块表达式是密封运算 $M :> I$。这就是第 8 章中的 generative 密封运算，它接受模块 $M$，隐藏关于该模块的所有信息，只保留接口 $I$ 中明确提到的信息。它用于信息隐藏的目的，以创建抽象（不透明）类型。

语法中分离出了一个模块的语法集合，用第 8 章的术语来说，它们是*确定*的（具有在编译时可预测的类型分量）。只有确定的模块才允许出现在类型中。有些非值（例如 $mb(mb(Nat kk *)\, mb(Bool kk *)).1$）在语法上是确定的，因而可以出现在类型中。这一设计源于如下事实：我们必须允许诸如 $!m.1$ 这样的模块投影出现在类型中，同时又希望类型的语法在把变量替换为值（例如把 $m$ 替换为 $mb(mb(Nat kk *)\, mb(Bool kk *))$）之下是封闭的。#footnote[另一种选择是重新定义代换，使之归约所引入的任何新的“从序对值中投影”（Lillibridge，1997）。]

=== 定型与求值规则

$lLM$ 的静态语义见图 9-6。判断 $Gamma tack I$ 定义了接口的良构性，它要求接口中的所有类型都是良构的。更有趣的是子接口关系 $Gamma tack I <: I'$，尽管 $lLM$ 没有子类型关系，它也是非平凡的。这里关键的规则是 SI-Forget，它规定具有透明接口的模块可以被当作具有相应的不透明接口来使用；接口中的类型定义在无关紧要时可以被忽略。其他基本接口的子类型与等价相一致。为简单起见，SI-Pi 规定函子的接口在其定义域上是不变的（逆变也是一个合理的选择），但除此之外，依赖接口都是协变的。

*9.2.1　习题〔★〕*　为上面的 `diag` 函子找出一个语法上不同（但等价）的精确接口，以及一个 `diag` 也满足的严格更不精确的接口。□

*9.2.2　习题〔★，推荐〕*　语言 $lLM$ 有子接口关系，但没有子类型。假设我们加入子类型，例如 $Nat <: "Top"$。接口 $mb(Nat)$ 与 $mb("Top")$ 应当有什么关系？$mb(* = Nat)$ 与 $mb(* = "Top")$ 呢？□

接口等价可以直接定义，但像规则 QI-Eqv 那样把等价的接口定义为互为子接口的接口要更简短。

$lLM$ 只增加了一条 kinding 规则 K-MProj，它表明：只要 $W$ 的接口保证它包含一个类型，我们就可以从语法上确定的模块 $W$ 中投影出一个类型。在这条规则中，我们只需检查 $W$ 具有形如 $mb(K)$ 的不透明接口，因为由 subsumption 和 SI-Forget，任何具有透明接口的模块也具有不透明接口。

类型等价像在 $llet$ 中那样扩展，但新规则 Q-MProj 查找的是出现在透明接口中的类型定义，而不是直接出现在上下文中的类型定义。

规则 M-Term 和 M-Type 为两类原始模块给出精确的接口；透明接口可以按照 M-Sub 的规定由 subsumption 削弱。

规则 M-Var 到 M-Apply 与其他带依赖类型的系统中的规则类似。唯一可能令人惊讶的，是规则 M-Snd 和 M-Apply 中对非依赖接口的要求。在许多系统中，对其归类者带有依赖的项的应用（或从中投影）可以用代换来处理，但代换一般的模块可能会导致不良构的类型，因为只有语法上确定的模块才可以出现在类型中。

规则 M-Self 由下面的观察来证明其合理性：假设一个确定的模块 $W$ 满足接口 $mb(K)$。现在考虑接口 $mb(K = !W)$；这是一个包含单个类型的模块的接口，该类型具体就是 $W$ 中所包含的类型。显然 $W$ 本身满足这一描述，因而应当具有后一个接口。M-Self 保证这总是可证明的。规则 M-Self1 和 M-Self2 是类似的，它们允许把 M-Self 规则应用于更大模块的子模块。例如，同时使用这三条规则，我们可以得出

$ m : mb(*) times mb(*) tack m : mb(* = !m.1) times mb(* = !m.2) $

即，若 $m$ 是一个包含两个类型的模块，那么它满足一个要求“包含 $m$ 中两个类型的序对”的接口。

在有 Self 规则的情况下，对于确定的模块，更通常的依赖定型规则是可容许的（Lillibridge，1997）：

$ (Gamma tack W : Sigma m : I_1 . I_2) / (Gamma tack W.2 : sb(m, W.1) I_2) quad ("M-SndW") quad quad (Gamma tack M_1 : Pi m : I_1 . I_2 quad Gamma tack W_2 : I_1) / (Gamma tack M_1 thin W_2 : sb(m, W_2) I_2) quad ("M-ApplyW") $

例如，假设我们有 $M_1 : Pi m : mb(*) . mb(* = !m times !m)$ 和 $W_2 : mb(*)$。$M_1$ 的接口是依赖的，所以我们不能直接用 M-Apply 来对应用 $M_1 thin W_2$ 进行类型检查，但我们可以利用 SI-Pi、SI-Forget、SI-Opaque 和 M-Sub 证明 $M_1$ 满足严格更不精确的接口 $Pi m : mb(* = !W_2) . mb(* = !m times !m)$，因而 $M_1$ 满足等价的接口 $Pi m : mb(* = !W_2) . mb(* = !W_2 times !W_2)$，也就是说，我们有 $M_1 : mb(* = !W_2) -> mb(* = !W_2 times !W_2)$。现在由 M-Self 我们有 $W_2 : mb(* = !W_2)$，所以 M-Apply 的前提得到满足，我们得到 $M_1 thin W_2 : mb(* = !W_2 times !W_2)$，这恰好是可容许规则 M-ApplyW 所预言的。

最后，M-Seal 规则是 subsumption 的一种显式形式，它隐藏了所指定的接口中没有提到的一切信息。模块

$ mb(mb(Nat kk *)\, mb(3)) $

具有非常精确的接口 $mb(* = Nat) times mb(Nat)$，允许把它的第二个投影的内容当作自然数使用。相反，密封后的模块

$ mb(mb(Nat kk *)\, mb(3)) :> Sigma m' : mb(*) . mb(!m') $

只能被检查为具有更抽象的接口 $Sigma m' : mb(*) . mb(!m')$。这就强制实施了抽象；我们知道可以把这一行改为

$ mb(mb(Bool kk *)\, mb("true")) :> Sigma m' : mb(*) . mb(!m') $

而任何使用该模块的代码都会继续通过类型检查。

模块的求值关系看起来与任何带序对的 λ 演算的求值关系非常相似。唯一全新的规则是 EM-Seal。这个密封运算是 generative 的，它通过在每次执行密封运算时模仿创建一个新的抽象类型来影响类型检查，但一旦我们检查了抽象得到尊重，就可以忽略密封；当程序开始运行时，它没有任何可观察的效果。

=== 类型等价与类型检查

半透明和演算受到第 8 章中讨论的规避问题的困扰，因而不具有最特定的接口。

*9.2.3　习题〔★★★〕*　找出一个（即使在等价意义下也）没有最精确接口的 $lLM$ 模块。□

这使类型检查变得困难，尽管在实践中，程序常常可以被限制在保证具有主接口的子集之内。例如，Leroy（1996）考虑的是被限制为*命名形式*的模块，其中每个子表达式都有一个名字。因此，我们不写

$ (lambda m kk mb(*) . m) (mb(mb(Nat kk *)\, mb(Bool kk *)).2) $

而必须为所有中间的模块计算指派名字，例如：

$ & "let" m_1 = lambda m kk mb(*) . m \
  & "in let" m_2 = mb(Nat kk *) \
  & "in let" m_3 = mb(Bool kk *) \
  & "in let" m_4 = mb(m_2\, m_3) \
  & "in let" m_5 = m_4.2 \
  & "in let" m = m_1 thin m_5 \
  & "in" ... $

在这些限制下，每个模块都有最特定的接口。

然而，即使没有最特定的接口，类型等价仍然是可判定的。一个与 $llet$ 的比较算法类似的算法可以奏效，不同之处在于现在可能具有定义的是形如 $!W$ 的模块投影。例如，若 $m : mb(*) times mb(* = Nat)$，那么已知 $!m.2$ 等价于 Nat。

$!W$ 何时具有定义？一个必要但不充分的条件是 $W$ 具有透明接口。例如，从最基本的假设 $m_1 : mb(*)$ 和 $m_2 : mb(* = !m_1)$ 出发（如果 $m_1$ 是一个包含抽象类型的模块，而 $m_2$ 被定义为 $m_1$，情况就是如此），那么直观上，$!m_2$ 的定义是抽象类型 $!m_1$，而 $!m_1$ 本身没有定义。然而，利用 M-Self，我们还可以证明 $m_1 : mb(* = !m_1)$。对于算法而言，说 $!m_1$ 以它自身为定义是没有用的。

一般地，M-Self 规则允许向确定模块的接口中添加更多的等式，但永远不会引入任何“新”信息。因此，在试图检测定义时，它是无关的，这就引出了模块的*自然接口*的概念。自然接口是不使用规则 M-Self 所能计算出的最精确的接口。如果类型 $!W$ 的自然接口是透明接口 $mb(K = T)$，我们就说 $!W$ 具有定义 $T$。图 9-7 定义了一个算法式判断 $Gamma atk W arrow.t I$，用于在给定 $Gamma$ 和 $W$ 时计算自然接口 $I$。然后，图 9-7 扩展了弱头归约，使之归约从确定模块中所作的类型投影。

#rule-figure("9-7", [$lLM$ 的算法式等价], [], breakable: true)[
#section[自然接口][$Gamma atk W arrow.t I$]
$ (m : I in Gamma) / (Gamma atk m arrow.t I) quad quad Gamma atk mb(T kk K) arrow.t mb(K = T) quad quad (Gamma atk W_1 arrow.t Sigma m : I_1 . I_2) / (Gamma atk W_1.1 arrow.t I_1) quad quad (Gamma atk W_1 arrow.t Sigma m : I_1 . I_2) / (Gamma atk W_1.2 arrow.t sb(m, W_1.1) I_2) $
#section[弱头归约][$Gamma atk T whr T'$]
$ (Gamma atk W arrow.t mb(K = T)) / (Gamma atk !W whr T) quad quad Gamma atk !(mb(W_1\, W_2).1) whr !W_1 quad quad Gamma atk !(mb(W_1\, W_2).2) whr !W_2 $
$ Gamma atk (lambda X kk K_11 . T_12) T_2 whr sb(X, T_2) T_12 quad quad (Gamma atk T_1 whr T'_1) / (Gamma atk T_1 thin T_2 whr T'_1 thin T_2) $
]

#footnote[原书图 9-7 中 $W_1.2$ 的自然接口误作 $sb(m, W_1.1) I_1$。——译者注]算法式类型等价和结构类型等价没有给出，因为它们与 $llet$ 的定义非常相似；唯一的区别在于，结构类型等价必须扩展为把 $!W$（其中 $!W$ 是弱头正规的）与自身等同起来。

*9.2.4　习题〔★，↛〕*　验证按照图 9-7 所示的弱头归约定义，我们有 $m : (Sigma m' : mb(*) . mb(* = !m')) atk !m.2 whn !m.1$。□

然而，诸如 $lLM$ 这样的模块语言的性质的证明可能很快就变得困难，因为类型等价关系现在是借助静态语义的所有其他判断来定义的，包括模块的良构性（通过 Q-MProj），因而也包括项的良构性。不过，对于与 $lLM$ 密切相关的系统，可靠性和可判定性的结果已经得到证明（Lillibridge，1997；Dreyer、Crary 和 Harper，2003）。

== 9.3　singleton kind <atapl-9-3>

在 $llet$ 中，定义是用一种新的上下文条目来记录的。上下文除了列出类型变量的 kind 之外，还可以指定定义。$lLM$ 中的定义与之类似，但在 kind 与带定义的 kind 之间的选择是在模块接口中进行的。

一般地，凡是语言通常需要一个 kind 的地方，我们都可以允许给出这个 kind，或者给出这个 kind 以及一个特定的类型。例如，我们可以用一种新的多态抽象来扩展 $Fw$，写作 $lambda X kk K_1 = T_1 . t_2$，它只允许用参数 $T_1$（或一个等价的类型）来实例化。

有了这一机制，我们现在就可以用多态实例化来表达类型定义了。派生形式变为

$ lett(X, T_1, t_2) eq.def (lambda X kk K_1 = T_1 . t_2) [T_1] $

其中 $K_1$ 是 $T_1$ 的 kind。对函数参数的约束——即传给 $X$ 的值将是 $T_1$——足以对函数体进行类型检查。这个定义重复了类型 $T_1$，但其结果仍然可能比 $sb(X, T_1) t_2$ 小得多。

Minamide、Morrisett 和 Harper（1996）把这一思想用于多态闭包转换。其目标是把函数的自由项变量和自由类型变量都变成参数；这在多态的类型传递解释（Tarditi et al.，1996）的背景下是有用的，在那里类型在运行时被计算和分析。通过使用受限的多态抽象，他们能够在把类型从函数体中提取出来时保持良构性。

这种构造真正有用的情形可能很少，但与其试图准确预测哪里需要定义、哪里不需要，更一般的做法是在类型变量出现的所有地方都允许定义。这一思想的一种自然表述是扩充 kind 本身以包含定义。

singleton kind $"S"(T kk K)$ 恰好归类那些 kind 为 $K$、可证明与 $T$ 等价的类型。例如，kind $"S"("int" times "int" kk *)$ 归类所有可证明与整数序对类型等价的类型；在等价意义下，这样的类型恰好只有一个。于是，我们不是在 kind 规约 $Y kk *$ 与 kind 加定义的规约 $Y kk * = Nat$ 之间进行选择，而是指定 $Y kk *$ 或 $Y kk Sg(Nat kk *)$。

图 9-8 定义了 $lS$，它是 $Fw$ 的另一个包含 singleton kind 的变体。由于改动遍及各处，类型判断和 kind 判断都完整地给出，而不只是列出对 $Fw$ 的补充。

$lS$ 中内建的 singleton kind 具有 $Sg(T)$ 的形式，其中 $T$ 被限制为 kind 为 $*$ 的普通类型。然而，我们稍后将证明，形如 $"S"(T kk K)$ 的更一般的 singleton kind 仍然是可以表达的。

$lS$ 的类型包括普通类型、类型算子以及（为了允许与 $lLM$ 相似的表达能力）类型的序对。singleton 的加入使得 kind 可以引用类型，因此允许归类类型算子或类型序对的 kind 是依赖的就很自然了。kind $Sigma X kk K_1 . K_2$ 归类这样的序对：其第一个分量的 kind 为 $K_1$，第二个分量的 kind 为 $K_2$，其中 $K_2$ 可以用类型变量 $X$ 来引用第一个分量的值。在 $K_2$ 不提到 $X$ 的情况下，我们可以把它缩写为 $K_1 times K_2$。因此，例如，我们可以为类型序对（两个类型的集合，而不是值序对的单一类型）${Nat, Nat}$ 指派 kind $* times *$，只说明它是一个类型序对；或者为它指派非常精确的 kind $Sg(Nat) times Sg(Nat)$，即我们有一个两个分量都等于 Nat 的类型序对；或者指派一个介于两者之间的 kind，例如 $Sigma X kk * . Sg(X)$，即我们有一个类型序对，其第一个分量的 kind 为 $*$，第二个分量与第一个分量相同；或者 $Sg(Nat) times *$，即第一个类型是 Nat，第二个是某个真类型；如此等等。

类似地，kind $Pi X kk K_1 . K_2$ 归类这样的类型算子：它们接受一个 kind 为 $K_1$ 的参数 $X$，返回一个 kind 为 $K_2$ 的结果，其中 $K_2$ 可以依赖于参数 $X$。如果 $K_2$ 不提到 $X$，那么这个 kind 可以写作 $K_1 => K_2$。因此，类型上的恒等函数 $lambda X kk * . X$ 可能的 kind 将包括熟悉的 $* => *$，以及非常精确的 kind $Pi X kk * . Sg(X)$，后者说明：给定任何 kind 为 $*$ 的类型 $X$，该函数返回一个等于 $X$ 的结果。还有无穷多种其他的可能性，包括 $Sg(Nat) => Sg(Nat)$，它说明该函数可以应用于类型 Nat，并将返回同一个类型 Nat。

#rule-figure("9-8", [singleton kind], [$lS$], basis: [扩展 $Fw$], breakable: true)[
#section[语法]
#grammar(
  ($K$, [kind：], (($*$, [真类型的 kind]), ($Sg(T)$, [singleton kind]), ($Pi X kk K . K$, [类型算子的 kind]), ($Sigma X kk K . K$, [类型序对的 kind]))),
  ($T$, [类型：], (($X$, [类型变量]), ($T -> T$, [函数类型]), ($T times T$, [项序对的类型]), ($forall X kk K . T$, [全称类型]), ($lambda X kk K . T$, [类型算子抽象]), ($T thin T$, [类型算子应用]), (${T, T}$, [类型序对]), ($p1 T$, [第一投影]), ($p2 T$, [第二投影]))),
)
#section[派生形式]
$ K_1 times K_2 eq.def Sigma X kk K_1 . K_2 quad (X in.not "FV"(K_2)) quad quad K_1 => K_2 eq.def Pi X kk K_1 . K_2 quad (X in.not "FV"(K_2)) $
#section[kind 有效性][$Gamma tack K$]
$ (Gamma tack wf) / (Gamma tack *) quad ("WK-*") quad quad (Gamma tack T kk *) / (Gamma tack Sg(T)) quad ("WK-Sing") quad quad (Gamma, X kk K_1 tack K_2) / (Gamma tack Pi X kk K_1 . K_2) quad ("WK-Pi") quad quad (Gamma, X kk K_1 tack K_2) / (Gamma tack Sigma X kk K_1 . K_2) quad ("WK-Sigma") $
#section[子 kind][$Gamma tack K <: L$]
$ (Gamma tack wf) / (Gamma tack * <: *) quad ("SK-*") quad quad (Gamma tack S equiv T kk *) / (Gamma tack Sg(S) <: Sg(T)) quad ("SK-Sing") quad quad (Gamma tack T kk *) / (Gamma tack Sg(T) <: *) quad ("SK-Forget") $
$ (Gamma tack L_1 <: K_1 quad Gamma, X kk L_1 tack K_2 <: L_2 quad Gamma tack Pi X kk K_1 . K_2) / (Gamma tack Pi X kk K_1 . K_2 <: Pi X kk L_1 . L_2) quad ("SK-Pi") $
$ (Gamma tack K_1 <: L_1 quad Gamma, X kk K_1 tack K_2 <: L_2 quad Gamma tack Sigma X kk L_1 . L_2) / (Gamma tack Sigma X kk K_1 . K_2 <: Sigma X kk L_1 . L_2) quad ("SK-Sigma") $
#section[kind 等价][$Gamma tack K equiv L$]
$ (Gamma tack K <: L quad Gamma tack L <: K) / (Gamma tack K equiv L) quad ("QK-Eqv") $
#section[kinding 规则][$Gamma tack T kk K$]
$ (X kk K in Gamma quad Gamma tack wf) / (Gamma tack X kk K) quad ("K-Var") quad quad (Gamma tack T kk *) / (Gamma tack T kk Sg(T)) quad ("K-SIntro") quad quad (Gamma, X kk K_1 tack T_2 kk K_2) / (Gamma tack lambda X kk K_1 . T_2 kk Pi X kk K_1 . K_2) quad ("K-Abs") $
$ (Gamma tack T_1 kk Pi X kk K_1 . K_2 quad Gamma tack T_2 kk K_1) / (Gamma tack T_1 thin T_2 kk sb(X, T_2) K_2) quad ("K-App") quad quad (Gamma tack T_1 kk * quad Gamma tack T_2 kk *) / (Gamma tack T_1 -> T_2 kk *) quad ("K-Arrow") quad quad (Gamma tack T_1 kk * quad Gamma tack T_2 kk *) / (Gamma tack T_1 times T_2 kk *) quad ("K-Times") $
$ (Gamma, X kk K_1 tack T_2 kk *) / (Gamma tack forall X kk K_1 . T_2 kk *) quad ("K-All") quad quad (Gamma tack Sigma X kk K_1 . K_2 quad Gamma tack T_1 kk K_1 quad Gamma tack T_2 kk sb(X, T_1) K_2) / (Gamma tack {T_1, T_2} kk Sigma X kk K_1 . K_2) quad ("K-Pair") $
$ (Gamma tack T kk Sigma X kk K_1 . K_2) / (Gamma tack p1 T kk K_1) quad ("K-Fst") quad quad (Gamma tack T kk Sigma X kk K_1 . K_2) / (Gamma tack p2 T kk sb(X, p1 T) K_2) quad ("K-Snd") $
$ (Gamma tack T kk Pi X kk K_1 . L quad Gamma, X kk K_1 tack T(X) kk K_2 quad X in.not "FV"(T)) / (Gamma tack T kk Pi X kk K_1 . K_2) quad ("K-AbsSelf") $
$ (Gamma tack T kk Sigma X kk K'_1 . K_2 quad Gamma tack p1 T kk K_1) / (Gamma tack T kk Sigma X kk K_1 . K_2) quad ("K-Self1") quad quad (Gamma tack T kk Sigma X kk K_1 . K'_2 quad Gamma tack p2 T kk K_2) / (Gamma tack T kk K_1 times K_2) quad ("K-Self2") $
$ (Gamma tack T kk K_1 quad Gamma tack K_1 <: K_2) / (Gamma tack T kk K_2) quad ("K-Sub") $
#section[等价规则][$Gamma tack S equiv T kk K$]
$ (Gamma tack T kk K) / (Gamma tack T equiv T kk K) quad ("Q-Refl") quad quad (Gamma tack T equiv S kk K) / (Gamma tack S equiv T kk K) quad ("Q-Sym") quad quad (Gamma tack S equiv U kk K quad Gamma tack U equiv T kk K) / (Gamma tack S equiv T kk K) quad ("Q-Trans") $
$ (Gamma tack S_1 equiv T_1 kk Pi X kk K_1 . K_2 quad Gamma tack S_2 equiv T_2 kk K_1) / (Gamma tack S_1 thin S_2 equiv T_1 thin T_2 kk sb(X, S_2) K_2) quad ("Q-App") $
$ (Gamma tack S equiv T kk Sigma X kk K_1 . K_2) / (Gamma tack p1 S equiv p1 T kk K_1) quad ("Q-Fst") quad quad (Gamma tack S equiv T kk Sigma X kk K_1 . K_2) / (Gamma tack p2 S equiv p2 T kk sb(X, p1 S) K_2) quad ("Q-Snd") $
$ (Gamma tack Sigma X kk K_1 . K_2 quad Gamma tack S_1 equiv T_1 kk K_1 quad Gamma tack S_2 equiv T_2 kk sb(X, S_1) K_2) / (Gamma tack {S_1, S_2} equiv {T_1, T_2} kk Sigma X kk K_1 . K_2) quad ("Q-Pair") $
$ (Gamma tack K_1 equiv K_2 quad Gamma, X kk K_1 tack S_2 equiv T_2 kk K_2) / (Gamma tack lambda X kk K_1 . S_2 equiv lambda X kk K_2 . T_2 kk Pi X kk K_1 . K_2) quad ("Q-Abs") $
$ (Gamma tack K_1 equiv K_2 quad Gamma, X kk K_1 tack T_1 equiv T_2 kk *) / (Gamma tack forall X kk K_1 . T_1 equiv forall X kk K_2 . T_2 kk *) quad ("Q-All") quad quad (Gamma tack S kk Sg(T)) / (Gamma tack S equiv T kk Sg(S)) quad ("Q-SElim") $
$ (Gamma tack Sigma X kk K_1 . K_2 quad Gamma tack p1 S equiv p1 T kk K_1 quad Gamma tack p2 S equiv p2 T kk sb(X, p1 S) K_2) / (Gamma tack S equiv T kk Sigma X kk K_1 . K_2) quad ("Q-Pair-Ext") $
$ (Gamma tack S kk Pi X kk K_1 . L_1 quad Gamma tack T kk Pi X kk K_1 . L_2 quad Gamma, X kk K_1 tack S thin X equiv T thin X kk K_2) / (Gamma tack S equiv T kk Pi X kk K_1 . K_2) quad ("Q-Ext") $
$ (Gamma tack S equiv T kk L quad Gamma tack L <: K) / (Gamma tack S equiv T kk K) quad ("Q-Sub") $
]

#footnote[原书图 9-8 的 Q-App 结论中的 kind 误作 $sb(X, S_1) K_2$。——译者注]按照 $lS$ 的定义，kind 为 $Sg(T)$ 的每个类型也都是 kind 为 $*$ 的真类型。这就导出了一个子 kind 关系：对任何类型 $T$ 都有 $Sg(T) <: *$。singleton kind 之间的子 kind 关系与等价一致，而子 kind 关系以通常的方式提升到函数和序对的 kind 上；例如，函数 kind 在其参数上是逆变的，在其结果上是协变的。

*9.3.1　习题〔★〕*　语言 $lS$ 有子 kind 但没有子类型。如果加入子类型，并有 $Nat <: "Top"$，那么 kind $Sg(Nat)$ 与 $Sg("Top")$ 应当有什么关系？□

类型的良构性规则大多是带函数和序对的依赖类型（或者在这里是依赖 kind 的）λ 演算中人们熟悉的规则。然而，有五条规则值得特别考虑。规则 K-Sub 是一条利用了子 kind 规则的 subsumption 规则；具有更精确 kind 的类型也可以被当作具有不那么精确的 kind 的类型来使用。规则 K-SIntro 是 singleton kind 的引入规则。这条规则允许为 kind 为 $*$ 的良构类型 $T$ 指派更精确的 singleton kind $Sg(T)$。

规则 K-Self1 和 K-Self2 与半透明和演算中的 M-Self1 和 M-Self2 目的相同，而 K-AbsSelf 对类型算子抽象的 kind 起着类似的作用。在大多数类型系统中，这三条规则都是可容许的，但在这里它们允许更精确的定型。例如，假设 $Y$ 是一个类型序对，即 $Y kk * times *$。现在考虑 kind $Sg(p1 Y) times Sg(p2 Y)$，即第一个分量等于 $Y$ 的第一个分量、第二个分量等于 $Y$ 的第二个分量的类型序对的 kind。无论语言是否包含类型的 η 等价（$lS$ 包含），$Y$ 本身都应当满足后一个 kind。规则 K-Self1 和 K-SIntro 允许我们得出 $Y : Sg(p1 Y) times *$，然后 K-Self2 和 K-SIntro 允许我们进一步证明 $Y : Sg(p1 Y) times Sg(p2 Y)$。

类似地，假设 $Z kk * => *$。kind $Pi X kk * . Sg(Z thin X)$ 归类所有这样的类型算子：当给定类型参数 $X$ 时，它们产生与 $Z$ 在给定 $X$ 时相同的结果。同样，$Z$ 本身具有这一性质，而规则 K-AbsSelf 被用来证明这一点。

总之，这三条 Self 规则保证了类型具有它们的 η 展开所具有的每一个 kind。

规则 Q-Refl 到 Q-All 对于带依赖的 λ 演算而言是标准的；它们保证定义等价是良构类型上的同余关系。规则 Q-SElim 是 singleton kind 的消去规则，它让我们可以利用一个类型具有 singleton kind 这一事实。规则 Q-Pair-Ext 和 Q-Ext 给出外延性：逐分量等价的序对是等价的，逐点等价的函数是等价的。最后，我们有一条等价的 subsumption 规则 Q-Sub，它对应于定型的 subsumption 规则。

singleton kind 的加入对等价的影响比乍看起来的要多。细心的读者可能已经注意到，类型等价的定义省略了函数应用的 β 归约规则以及从序对中归约投影的两条标准规则。Aspinall（1994）注意到，关于带 singleton 的语言，一个令人惊讶的事实是，其他的消去规则可能会成为可容许的（即，如果前提可以用上面的规则证明，那么结论也可以）：

$ (Gamma tack T_1 kk K_1 quad Gamma tack T_2 kk K_2) / (Gamma tack p1 {T_1, T_2} equiv T_1 kk K_1) quad ("Q-Beta-Fst") quad quad (Gamma tack T_1 kk K_1 quad Gamma tack T_2 kk K_2) / (Gamma tack p2 {T_1, T_2} equiv T_2 kk K_2) quad ("Q-Beta-Snd") $
$ (Gamma, X kk K_11 tack T_12 kk K_12 quad Gamma tack T_2 kk K_11) / (Gamma tack (lambda X kk K_11 . T_12) T_2 equiv sb(X, T_2) T_12 kk sb(X, T_2) K_12) quad ("Q-AppAbs") $

#footnote[原书 Q-AppAbs 的前提中把 $K_11$ 误作 $K_1$、$T_2$ 的 kind 误作 $K_12$，这里已径改。——译者注]更重要的是（因为如果 β 等价不是可容许的，我们本来也会把它加进来），比较两个类型时所依据的 kind，可以决定它们是否等价。类型并不具有唯一的 kind，一对类型可能在一个 kind 下等价而在另一个 kind 下不等价。

例如，考虑类型上的恒等函数 $lambda X kk * . X$ 和常值函数 $lambda X kk * . Nat$。判断

$ (lambda X kk * . X) equiv (lambda X kk * . Nat) kk (* => *) $

是无法证明的。然而，由 subsumption，这两个函数也都具有 kind $Sg(Nat) => *$，而在这个 kind 下我们可以证明

$ tack (lambda X kk * . X) equiv (lambda X kk * . Nat) kk (Sg(Nat) => *) $

把它们看作只会被应用于参数 Nat 的函数，这两个函数确实返回同样的结果 Nat。于是由外延性，这两个函数在 kind $Sg(Nat) => *$ 下是等价的。

利用这一结果和规则 Q-App，我们还可以证明

$ Y kk (Sg(Nat) => *) => * tack Y(lambda X kk * . X) equiv Y(lambda X kk * . Nat) kk * $

在这个等价判断中，两边关于 β 和 η 归约都是正规的。$Y$ 本身也没有可以展开掉的明显定义。尽管如此，等价仍然是可判定的；下面将给出一个算法。

=== 高阶 kind 上的 singleton

在 $llet$ 中，上下文可以包含类型算子的定义，例如 $Y kk (* => *) = (lambda X kk * . X -> X)$。我们不能直接把这个定义表示为 $Y kk Sg(lambda X kk * . X -> X)$，因为 kind $Sg(T)$ 只对 kind 为 $*$ 的类型 $T$ 是良构的。

然而，利用外延性，更一般的 singleton 是可以定义的。例如，可以证明 kind

$ Pi X kk * . Sg(X -> X) $

归类所有在 kind $* => *$ 下与 $lambda X kk * . X -> X$ 等价的类型算子。

更一般地，只要 $T kk K$ 成立，我们就可以把在 kind $K$ 下与 $T$ 等价的类型的 kind 定义为一个派生形式，写作 $"S"(T kk K)$。同样，作为归类者的 kind 是至关重要的，因为函数 $lambda X kk * . X$ 应当具有 kind

$ "S"((lambda X kk * . Nat) kk Sg(Nat) => *) $

但不应当具有 kind

$ "S"((lambda X kk * . Nat) kk * => *) $

#figure(caption: [带标签的 singleton kind], supplement: [图], numbering: _ => "9-9", kind: "atapl-fig",
block(width: 100%, stroke: (top: 1pt, bottom: 0.5pt), inset: (y: 6pt),
$ "S"(T kk *) & eq.def Sg(T) \
  "S"(T kk Sg(T')) & eq.def Sg(T) \
  "S"(T kk Pi X kk K_1 . K_2) & eq.def Pi X kk K_1 . "S"(T thin X kk K_2) quad quad "其中" X in.not "FV"(T) \
  "S"(T kk Sigma X kk K_1 . K_2) & eq.def "S"(p1 T kk K_1) times "S"(p2 T kk sb(X, p1 T) K_2) $
))

图 9-9 对作为归类者的 kind $K$ 的大小归纳地定义了带标签的 singleton kind $"S"(T kk K)$。kind 的大小定义如下：

$ "size"(*) & eq.def 1 \
  "size"(Sg(T)) & eq.def 2 \
  "size"(Sigma X kk K_1 . K_2) & eq.def 1 + "size"(K_1) + "size"(K_2) \
  "size"(Pi X kk K_1 . K_2) & eq.def 1 + "size"(K_1) + "size"(K_2) $

一个简单的归纳证明表明，代换对 kind 的大小没有影响，因此图 9-9 中带标签的 singleton kind 是良定义的。

这些带标签的 singleton 的行为恰如人们所期望的那样。为了证明这一点，我们从 $lS$ 的一些基本事实出发。

*9.3.2　命题〔弱化〕*

+ 若对任何 $lS$ 判断形式 $cal(J)$ 有 $Gamma_1, Gamma_3 tack cal(J)$，且 $Gamma_1, Gamma_2, Gamma_3 tack wf$，则 $Gamma_1, Gamma_2, Gamma_3 tack cal(J)$。
+ 若 $Gamma_1, X kk K, Gamma_2 tack cal(J)$ 且 $Gamma_1 tack L <: K$，则 $Gamma_1, X kk L, Gamma_2 tack cal(J)$。□

*9.3.3　命题〔代换〕*

+ 若对任何判断形式 $cal(J)$ 有 $Gamma_1, X kk K, Gamma_2 tack cal(J)$，且 $Gamma_1 tack T kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) cal(J)$。
+ 若 $Gamma_1, X kk K, Gamma_2 tack S kk L$ 且 $Gamma_1 tack T equiv T' kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) S equiv sb(X, T') S kk sb(X, T) L$。□

*9.3.4　命题〔有效性〕*

+ 若 $Gamma tack T kk K$，则 $"FV"(T) union "FV"(K) subset.eq dom(Gamma)$。
+ 若 $Gamma_1, Gamma_2 tack wf$，则 $Gamma_1 tack wf$ 且 $dom(Gamma_1) inter dom(Gamma_2) = emptyset$。
+ 若 $Gamma tack K$，则 $Gamma tack wf$。
+ 若 $Gamma tack T kk K$，则 $Gamma tack K$。
+ 若 $Gamma tack S equiv T kk K$，则 $Gamma tack S kk K$ 且 $Gamma tack T kk K$。□

现在我们可以考虑带标签的 singleton 本身的性质了。

*9.3.5　命题*　$sb(X, S)("S"(T kk K)) = "S"(sb(X, S) T kk sb(X, S) K)$。□

*证明*　对 $K$ 的大小作归纳。□

*9.3.6　命题〔带标签的 singleton〕*

+ 若 $Gamma tack T kk K$，则 $Gamma tack T kk "S"(T kk K)$。
+ 若 $Gamma tack S kk "S"(T kk K)$ 且 $Gamma tack T kk K$，则 $Gamma tack S equiv T kk K$。
+ 若 $Gamma tack S equiv T kk K$ 且 $Gamma tack K <: L$，则 $Gamma tack "S"(S kk K) <: "S"(T kk L)$。
+ 若 $Gamma tack T kk K$，则 $Gamma tack "S"(T kk K) <: "S"(T kk "S"(T kk K))$。□

*证明*　我们只给出第一部分的证明，它对 $K$ 的大小作归纳得出。设 $Gamma tack T kk K$。

*情形* $K = *$，所以 $"S"(T kk K) = Sg(T)$。

于是由规则 K-SIntro，$Gamma tack T kk Sg(T)$。#footnote[原书此处误作 $Gamma tack S kk Sg(T)$。——译者注]

*情形* $K = Sg(S)$，所以 $"S"(T kk K) = Sg(T)$。

由命题 9.3.4(4)#footnote[原书此处误作 9.3.4(5)。——译者注]我们有 $Gamma tack Sg(S)$，所以对规则 WK-Sing 作反演，我们有 $Gamma tack S kk *$。因此 $Gamma tack Sg(S) <: *$，于是由 K-Sub 我们有 $Gamma tack T kk *$，因而由 K-SIntro 有 $Gamma tack T kk Sg(T)$。

*情形* $K = Pi X kk K_1 . K_2$，所以 $"S"(T kk K) = Pi X kk K_1 . "S"(T thin X kk K_2)$。

由命题 9.3.4 和反演，我们有 $Gamma, X kk K_1 tack wf$，所以由命题 9.3.2(1) 和 K-App，$Gamma, X kk K_1 tack T thin X kk K_2$。由归纳假设，$Gamma, X kk K_1 tack T thin X kk "S"(T thin X kk K_2)$。于是由规则 K-AbsSelf，我们有 $Gamma tack T kk Pi X kk K_1 . "S"(T thin X kk K_2)$，这正是所要的。

*情形* $K = Sigma X kk K_1 . K_2$，所以 $"S"(T kk K) = "S"(p1 T kk K_1) times "S"(p2 T kk sb(X, p1 T) K_2)$。

由 K-Fst、K-Snd 和归纳假设，我们有 $Gamma tack p1 T kk "S"(p1 T kk K_1)$ 和 $Gamma tack p2 T kk "S"(p2 T kk sb(X, p1 T) K_2)$。因此，由规则 K-Self1 和 K-Self2，所要的结果成立。□

*9.3.7　习题〔★★〕*　证明命题 9.3.6 的第 2 部分。为什么我们需要额外的假设 $Gamma tack T kk K$？□

到了这一步，不难证明 Beta 规则是可容许的，因为存在一个涉及带标签的 singleton 的自然证明。

*9.3.8　习题〔★★，推荐〕*　证明规则 Q-Beta-Fst、Q-Beta-Snd 和 Q-AppAbs 是可容许的。□

Aspinall（1994）采用了一种略有不同的方法来形式化带 singleton 的语言。他的语言 $lambda_(<= {})$ 只包含一种非常受限的外延性形式。因此，这里所用的带标签的 singleton 的编码是不可用的，于是带标签的 singleton 被作为原始的语言构造。#footnote[更确切地说，Aspinall 研究的是带 singleton 类型的语言中的项等价，但这些思想同样适用于带 singleton kind 的类型等价。]命题 9.3.6 的那些性质于是成为描述这些原始 singleton 行为的公理。在这种表述中，为了具有主 kind，命题 9.3.6(4) 是必要的；否则

$ * :> "S"(Nat kk *) :> "S"(Nat kk "S"(Nat kk *)) :> "S"(Nat kk "S"(Nat kk "S"(Nat kk *))) :> dots.c $

就会是 Nat 的一个越来越精确的 kind 的无穷序列。

把带标签的 singleton 作为原始构造的一个有趣的后果是，Aspinall 能够把等价判断 $Gamma tack S equiv T kk K$ 定义为判断 $Gamma tack S kk "S"(T kk K)$ 的语法糖；并不存在一组单独的定义等价判断的规则。

把带标签的 singleton 作为原始构造、而不是依赖外延性的一个缺点是，最精确的归类者可能会很大。例如，在 Aspinall 风格的系统中，$lambda X kk * . lambda Y kk * . X$ 的最精确 kind 会是

$ "S"((lambda X kk * . lambda Y kk * . X) kk Pi X kk * . "S"((lambda Y kk * . X) kk (Pi Y kk * . "S"(X kk *)))) $

而不是像在 $lS$ 中那样是

$ Pi X kk * . Pi Y kk * . Sg(X) $

不过优点也并非全在一边；$"S"(Z kk * => * => *)$ 似乎比 $lS$ 中的 kind $Pi Y_1 kk * . Pi Y_2 kk * . Sg(Z thin Y_1 thin Y_2)$ 简单。

=== 算法式类型等价

图 9-10 给出了良 kind 的 $lS$ 类型的等价的一个算法式版本。其总体框架与 $llet$ 和 $lLM$ 的非常相似。

首先，有一个计算“自然 kind”的判断，它类比于图 9-7 中模块的自然接口。自然 kind 是不使用 singleton 引入规则所能得到的最精确的 kind；如果一个类型的自然 kind 是 singleton $Sg(T)$，那么它就具有定义 $T$。

算法式等价关系是对作为归类者的 kind 归纳定义的：类型算子的比较方法是把两边都应用于一个新变量（以确定它们是否逐点等价），而类型序对则逐分量地比较。kind 为 $*$ 的类型被头正规化，然后与之前非常类似地进行结构比较。最后，具有 singleton kind 的类型很容易比较，因为有一个前提条件：两个类型确实具有比较时所依据的那个 kind；任何两个 kind 为 $Sg(T)$ 的类型都等价于 $T$，因而彼此等价。

把它看作以 $Gamma$、$S$ 和 $T$ 为输入的算法，结构等价判断既比较 $S$ 和 $T$，又确定 $S$ 的自然 kind。这个 kind 只用于确定比较两个不可归约的应用的参数时所依据的 kind。

最后，还有一个 kind 等价算法；它是必需的，因为 kind 可以包含类型，因而可以等价而不相同。#footnote[原书图 9-10 中第二投影的自然 kind 规则的结论误作 $p2 T_2$，kind 等价的 $Pi$、$Sigma$ 规则的第一个前提误作 $K_1 peq K_2$，这里已径改。——译者注]

#rule-figure("9-10", [$lS$ 的算法式等价], [], breakable: true)[
#section[自然 kind][$Gamma atk T arrow.t K$]
$ (X kk K in Gamma) / (Gamma atk X arrow.t K) quad quad (Gamma atk T_1 arrow.t Pi X kk K_1 . K_2) / (Gamma atk T_1 thin T_2 arrow.t sb(X, T_2) K_2) quad quad (Gamma atk T_1 arrow.t Sigma X kk K_1 . K_2) / (Gamma atk p1 T_1 arrow.t K_1) quad quad (Gamma atk T_1 arrow.t Sigma X kk K_1 . K_2) / (Gamma atk p2 T_1 arrow.t sb(X, p1 T_1) K_2) $
#section[弱头归约][$Gamma atk T whr T'$]
$ (Gamma atk T arrow.t Sg(T')) / (Gamma atk T whr T') quad quad Gamma atk (lambda X kk K_11 . T_12) T_2 whr sb(X, T_2) T_12 quad quad Gamma atk p1 {T_1, T_2} whr T_1 quad quad Gamma atk p2 {T_1, T_2} whr T_2 $
$ (Gamma atk T_1 whr T'_1) / (Gamma atk T_1 thin T_2 whr T'_1 thin T_2) quad quad (Gamma atk T_1 whr T'_1) / (Gamma atk p1 T_1 whr p1 T'_1) quad quad (Gamma atk T_1 whr T'_1) / (Gamma atk p2 T_1 whr p2 T'_1) $
#section[头正规化][$Gamma atk S whn T$]
$ (Gamma atk S whr S' quad Gamma atk S' whn T) / (Gamma atk S whn T) quad quad (Gamma atk S nwhr) / (Gamma atk S whn S) $
#section[类型等价][$Gamma atk S peq T kk K$]
$ (Gamma atk S whn S' quad Gamma atk T whn T' quad Gamma atk S' seq T' arrow.t *) / (Gamma atk S peq T kk *) quad quad Gamma atk S peq T kk Sg(T') $
$ (X in.not dom(Gamma) quad Gamma, X kk K_1 atk S thin X peq T thin X kk K_2) / (Gamma atk S peq T kk Pi X kk K_1 . K_2) quad quad (Gamma atk p1 S peq p1 T kk K_1 quad Gamma atk p2 S peq p2 T kk sb(X, p1 S) K_2) / (Gamma atk S peq T kk Sigma X kk K_1 . K_2) $
#section[结构类型等价][$Gamma atk S seq T arrow.t K$]
$ (X kk K in Gamma) / (Gamma atk X seq X arrow.t K) quad quad (Gamma atk S_1 peq T_1 kk * quad Gamma atk S_2 peq T_2 kk *) / (Gamma atk S_1 -> S_2 seq T_1 -> T_2 arrow.t *) quad quad (Gamma atk S_1 peq T_1 kk * quad Gamma atk S_2 peq T_2 kk *) / (Gamma atk S_1 times S_2 seq T_1 times T_2 arrow.t *) $
$ (Gamma atk K_1 peq L_1 quad X in.not dom(Gamma) quad Gamma, X kk K_1 atk S_2 peq T_2 kk *) / (Gamma atk forall X kk K_1 . S_2 seq forall X kk L_1 . T_2 arrow.t *) quad quad (Gamma atk S_1 seq T_1 arrow.t Pi X kk K_1 . K_2 quad Gamma atk S_2 peq T_2 kk K_1) / (Gamma atk S_1 thin S_2 seq T_1 thin T_2 arrow.t sb(X, S_2) K_2) $
$ (Gamma atk S_1 seq T_1 arrow.t Sigma X kk K_1 . K_2) / (Gamma atk p1 S_1 seq p1 T_1 arrow.t K_1) quad quad (Gamma atk S_1 seq T_1 arrow.t Sigma X kk K_1 . K_2) / (Gamma atk p2 S_1 seq p2 T_1 arrow.t sb(X, p1 S_1) K_2) $
#section[kind 等价][$Gamma atk K peq L$]
$ Gamma atk * peq * quad quad (Gamma atk S peq T kk *) / (Gamma atk Sg(S) peq Sg(T)) quad quad (Gamma atk K_1 peq L_1 quad X in.not dom(Gamma) quad Gamma, X kk K_1 atk K_2 peq L_2) / (Gamma atk Pi X kk K_1 . K_2 peq Pi X kk L_1 . L_2) $
$ (Gamma atk K_1 peq L_1 quad X in.not dom(Gamma) quad Gamma, X kk K_1 atk K_2 peq L_2) / (Gamma atk Sigma X kk K_1 . K_2 peq Sigma X kk L_1 . L_2) $
]


*9.3.9　习题〔★★，推荐〕*　证明

$ Y kk (Sg(Nat) => *) => * atk Y(lambda X kk * . X) peq Y(lambda X kk * . Nat) kk * $

是可证明的，而

$ Y kk (* => *) => * atk Y(lambda X kk * . X) peq Y(lambda X kk * . Nat) kk * $

不是。□

对于良构的类型，这个等价算法是正确的，并且是终止的：

*9.3.10　事实*　设 $Gamma tack S kk K$ 且 $Gamma tack T kk K$。那么 $Gamma atk S peq T kk K$ 当且仅当 $Gamma tack S equiv T kk K$。此外，判断 $Gamma atk S peq T kk K$ 总是可判定的（即，无论 $S$ 和 $T$ 是否等价，证明搜索都会终止）。□

这个等价算法的正确性并非平凡。第 6 章所建议的方法不能直接适用，因为没有先验的理由相信算法式等价是对称的和传递的。问题在于规则的“不对称性”。结构等价判断 $Gamma atk S seq T arrow.t K$ 在进行过程中计算的是 $S$ 的自然 kind $K$，但它本来也完全可以计算 $T$ 的自然 kind。尽管这两个自然 kind 最终被证明是可证等价的，但这并不保证算法不受影响——归类者中的 kind 最终会进入上下文，这可能影响后续的弱头正规化如何进行，从而先验地可能导致不同的答案或影响终止性。

如果不能直接证明算法是对称的或传递的，那么像 $llet$ 那样定义的逻辑等价关系也就不能直接被证明是对称的或传递的。然而，Stone 和 Harper（2000；2005）证明了 Kripke 逻辑关系的变体可以用来证明一些密切相关的算法的正确性，由此可以推出上述算法的正确性。

=== 阶段分离

$lLM$ 向语言中加入了二等模块，从而增加了语言中实体的种类：除了原有的项、类型和 kind 之外，还有模块和接口。有趣的是，模块和接口有时可以分解为对项、类型和 kind 的使用。有些 Standard ML 编译器（Petersen、Cheng、Harper 和 Stone，2000；Shao，1997，1998）甚至就是用这种技术来实现模块的。

如果模块系统具有第 8 章中所讨论的阶段区分，即模块中的类型只能依赖于其他类型，那么这种翻译就是可能的。$lLM$ 看起来违反了这一要求，因为类型 $!W$ 可能涉及项值。类似地，函子应用 $M_1 thin M_2$ 可以产生包含类型的模块，而其结果在语法上看起来依赖于整个 $M_2$，而 $M_2$ 可以包含项。

然而，正如 Harper、Mitchell 和 Moggi（1990）所观察到的，类型对模块中项的依赖是虚幻的。类型中对模块的引用实际上只涉及该模块的类型分量；其余一切都是无关的。类似地，在函子应用 $M_1 thin M_2$ 中，所返回的类型只依赖于 $M_1$ 中定义的类型和 $M_2$ 中定义的类型；这些模块中的项不可能影响所得的类型。

因此，可以把每个模块分成类型部分和项部分，这里分别称为模块的*静态*部分和*动态*部分；前者可以表示为一个类型（可能具有高阶 kind），后者可以表示为一个项（可能是多态的）。

一个包含许多类型和许多值的模块会被分成一组类型（不要与项元组的类型相混淆）和一组值。与此平行，函子应用可以被分成一个类型的应用（函子的类型部分应用于参数的类型部分）和一个多态项的应用（函子的项部分既应用于参数的类型部分，也应用于参数的项部分）。例如，函子

```
module diag = λ(p : sig
                      type t
                      val x : t
                    end).
                mod
                  type u = p.t × p.t
                  val  y : u = {p.x, p.x}
                end
```

我们在 $lLM$ 中把它编码为

$ & lambda m : (Sigma m' : mb(*) . mb(!m')). \
  & quad mb(mb(!m.1 times !m.1)\, mb({!m.2, !m.2})) $

它在产生类型方面的行为可以用类型算子 $lambda X kk * . X times X$ 来建模，因为 `diag` 接受参数中的一个类型，并在结果中返回相应的序对类型。类似地，`diag` 在产生项方面的行为可以建模为多态抽象 $lambda X kk * . lambda x : X . {x, x}$，它表示 `diag` 在参数中接受一个类型以及该类型的一个项，并返回一个序对值。

接口也可以相应地分成一个归类模块静态部分的 kind，以及一个归类模块动态部分的类型。例如，规约

$ "diag" : (Pi m : (Sigma m' : mb(*) . mb(!m')) . (Sigma m'' : mb(* = !m.1 times !m.1) . mb(!m''))) $

可以分成关于 `diag` 的静态部分和动态部分的两个规约：

$ "diag"_s kk Pi X kk * . Sg(X times X) $

和

$ "diag"_d : forall X kk * . X -> "diag"_s (X) $

$lLM$ 接口中的等式在阶段分离之后变成了 singleton kind。

图 9-11 规定了从 $lLM$ 到 $lS$ 的一个形式化翻译。为简单起见，这个翻译保持如下不变式：每个模块和每个接口都有静态部分和动态部分。由于 $lLM$ 包含只含项或只含类型的原始模块，翻译使用某个类型 $T_0$ 的任意一个项 $t_0$ 来表示只包含一个类型的模块的动态部分（$t_0$ 的一个显然的选择是 Unit 类型的值），并使用 kind 为 $K_0$ 的任意一个类型 $S_0$ 来表示只包含一个项的模块的静态部分。

#figure(caption: [阶段分离翻译], supplement: [图], numbering: _ => "9-11", kind: "atapl-fig",
block(width: 100%, stroke: (top: 1pt, bottom: 0.5pt), inset: (y: 6pt), align(left)[
*模块*
$ ps(m) & := Xm quad quad & pd(m) & := xm \
  ps(mb(t)) & := S_0 quad quad & pd(mb(t)) & := tr(t) \
  ps(mb(T kk K)) & := tr(T) quad quad & pd(mb(T kk K)) & := t_0 \
  ps(mb(M_1\, M_2)) & := {ps(M_1), ps(M_2)} quad quad & pd(mb(M_1\, M_2)) & := {pd(M_1), pd(M_2)} \
  ps(M.1) & := p1 (ps(M)) quad quad & pd(M.1) & := p1 (pd(M)) \
  ps(M.2) & := p2 (ps(M)) quad quad & pd(M.2) & := p2 (pd(M)) \
  ps(lambda m : I . M) & := lambda Xm kk ps(I) . ps(M) quad quad & pd(lambda m : I . M) & := lambda Xm kk ps(I) . lambda xm : pd(I)(Xm) . pd(M) \
  ps(M_1 thin M_2) & := ps(M_1) thin ps(M_2) quad quad & pd(M_1 thin M_2) & := (pd(M_1) [ps(M_2)]) thin pd(M_2) \
  ps(M :> I) & := ps(M) quad quad & pd(M :> I) & := pd(M) $
*接口*
$ ps(mb(T)) & := K_0 \
  ps(mb(K)) & := K \
  ps(mb(K = T)) & := "S"(tr(T) kk K) \
  ps(Pi m : I_1 . I_2) & := Pi Xm kk ps(I_1) . ps(I_2) \
  ps(Sigma m : I_1 . I_2) & := Sigma Xm kk ps(I_1) . ps(I_2) \
  pd(mb(T))(T_s) & := tr(T) \
  pd(mb(K))(T_s) & := T_0 \
  pd(mb(K = T))(T_s) & := T_0 \
  pd(Pi m : I_1 . I_2)(T_s) & := forall Xm kk ps(I_1) . pd(I_1)(Xm) -> pd(I_2)(T_s thin Xm) quad [Xm in.not "FV"(T_s)] \
  pd(Sigma m : I_1 . I_2)(T_s) & := pd(I_1)(p1 T_s) times (sb(Xm, p1 T_s) pd(I_2)(p2 T_s)) $
*类型与上下文*
$ tr(X) & := X quad quad & tr(dot.c) & := dot.c \
  tr(T_1 -> T_2) & := tr(T_1) -> tr(T_2) quad quad & tr(Gamma\, X kk K) & := tr(Gamma), X kk K \
  tr(T_1 times T_2) & := tr(T_1) times tr(T_2) quad quad & tr(Gamma\, x : T) & := tr(Gamma), x : tr(T) \
  tr(forall X kk K_1 . T_2) & := forall X kk K_1 . tr(T_2) quad quad & tr(Gamma\, m : I) & := tr(Gamma), Xm kk ps(I), xm : pd(I)(Xm) \
  tr(lambda X kk K_1 . T_2) & := lambda X kk K_1 . tr(T_2) \
  tr(T_1 thin T_2) & := tr(T_1) thin tr(T_2) \
  tr(!W) & := ps(W) $
*项*
$ tr(x) & := x quad quad & tr({t_1, t_2}) & := {tr(t_1), tr(t_2)} \
  tr(lambda x : T . t) & := lambda x : tr(T) . tr(t) quad quad & tr(t.1) & := tr(t).1 \
  tr(t_1 thin t_2) & := tr(t_1) thin tr(t_2) quad quad & tr(t.2) & := tr(t).2 \
  tr(lambda X kk K . t) & := lambda X kk K . tr(t) quad quad & tr(!M) & := pd(M) \
  tr(t_1 [T_2]) & := tr(t_1) [tr(T_2)] $
]))

#footnote[原书图 9-11 中 $pd(mb(t))$ 误作 $v$，函子的两条翻译中 $Xm$ 的绑定误用 $:$，项应用与类型应用的两条翻译写反，这里已径改。——译者注]此外，我们假定对于每个模块变量 $m$，都存在一个类型变量 $Xm$ 和一个项变量 $xm$。它们将分别被绑定到原来代码中 $m$ 所绑定之物的静态部分和动态部分。

图 9-11 首先定义 $ps(M)$，它是一个包含模块 $M$ 中所有类型的类型表达式。在大多数情况下这是直截了当的。模块变量 $m$ 的静态部分是相应的类型变量 $Xm$；包含类型 $T$ 的模块的静态部分是 $T$ 本身，或者更确切地说，是 $T$ 的翻译，后者消除了模块的出现（见下文）。从模块序对中作第一或第二投影的静态部分，是该序对静态部分的第一或第二投影。应用的静态部分是其各静态部分的应用。

密封模块的静态部分被定义为底层模块的静态部分；generative 密封是 $lLM$ 中唯一一个在 $lS$ 中没有直接对应物的构造。$lS$ 语言没有抽象机制，也没有简单的办法向其类型等式理论中加入 generative 构造。然而，由于密封没有动态效果，可以取一个良构的 $lLM$ 项并擦除其中所有的密封，得到一个良型且行为等价的项。基于阶段分离的 $lLM$ 实现通常先在 $lLM$ 中进行类型检查以保证抽象得到尊重，然后在进行阶段分离时擦除密封。

模块 $M$ 的动态部分 $pd(M)$ 的定义是类似的。函子的动态部分既以参数的静态部分为参数，也以参数的动态部分为参数，因为函子所返回的值既可以依赖于参数中的类型，也可以依赖于参数中的值。于是，模块应用变为相应的多态实例化，后跟一次应用。

模块接口 $I$ 的静态部分 $ps(I)$ 是一个 kind，它描述任何满足 $I$ 的模块中的类型。singleton kind 被用来描述在透明接口中出现的等式。

模块接口的动态部分更有趣。模块中的值可能只能借助模块中的类型来描述。例如，在阶段分离之后，接口为 $Sigma m : mb(*) . mb(!m)$ 的模块（包含一个抽象类型以及该类型的一个值的模块）的动态部分，只能被描述为包含这样一个值：其类型包含在同一模块的静态部分中。因此，接口的动态部分 $pd(I)(T_s)$ 是借助接口 $I$ 以及一个满足 $I$ 的模块的静态部分 $T_s$ 二者来定义的。凡是需要接口的动态部分的地方，这样的静态部分总是可得的。例如，参数接口为 $I$ 的函子模块的动态部分的定义，是一个多态函数，它依次需要 $Xm$（函子参数的静态部分）以及具有该静态部分的模块的一个有效动态部分，即类型为 $pd(I)(Xm)$ 的一个值。

回忆模块应用的静态部分是各静态部分的应用。因此，在计算接口 $Pi m : I_1 . I_2$ 的动态部分时，我们知道所返回的模块满足接口 $I_2$，并且所返回模块的静态部分是这个函子的静态部分应用于函子参数的静态部分。于是，动态部分所返回的值的类型是 $pd(I_2)(T_s thin Xm)$，其中 $T_s$ 是整个函子的静态部分。

类似地，如果我们有一个接口为 $Sigma m : I_1 . I_2$、静态部分为 $T_s$ 的模块序对，那么各分量的静态部分分别是 $p1 T_s$ 和 $p2 T_s$。此外，由于 $I_2$ 可能包含 $m$ 的自由出现，其动态部分可能引用 $Xm$。$Xm$ 代表模块第一个分量的静态部分（即其中的类型），所以我们可以把它替换为 $p1 T_s$，即模块第一个分量的静态部分。对于 $xm$ 不需要类似的代换；$I_2$ 的动态部分仍然是一个类型，不能包含项变量。

类型的翻译 $tr(T)$ 非常简单。阶段分离之所以可能，是因为类型中对模块的引用只涉及这些模块中的类型。因此，我们可以把所有形如 $!W$ 的模块投影替换为 $W$ 的静态部分 $ps(W)$。类似地，项的翻译遍历并翻译所有类型，并把每一个从模块中投影出值的 $!M$ 替换为 $M$ 的动态部分。

上下文的翻译翻译类型，保持 kind 不变（因为 $lLM$ 的 kind 不包含类型、项或变量），并把关于模块变量 $m$ 的每个假设替换为关于两个相应变量 $Xm$ 和 $xm$ 的假设。

*9.3.11　习题〔★★，推荐〕*　计算 `diag` 函子的 $lLM$ 定义的静态部分和动态部分。它们与上面给出的直观翻译有何不同？□

我们可以证明这一变换把良构的 $lLM$ 代码变为良构的 $lS$ 代码。我们分别写 $tLM$ 和 $tS$ 来区分两个语言 $lLM$ 和 $lS$ 中的证明。

*9.3.12　引理*　若 $Y in.not "FV"(I)$，则 $pd(I)(T_s) = sb(Y, T_s) pd(I)(Y)$。□

*9.3.13　定理〔阶段分离〕*

+ 若 $Gamma tLM wf$，则 $tr(Gamma) tS wf$。
+ 若 $Gamma tLM T kk K$，则 $tr(Gamma) tS tr(T) kk K$。
+ 若 $Gamma tLM S equiv T kk K$，则 $tr(Gamma) tS tr(S) equiv tr(T) kk K$。
+ 若 $Gamma tLM t : T$，则 $tr(Gamma) tS tr(t) : tr(T)$。
+ 若 $Gamma tLM I$，则 $tr(Gamma) tS ps(I)$；并且若进一步有 $Y in.not dom(Gamma)$，且对每个 $m$ 都有 $Y != Xm$，则 $tr(Gamma), Y kk ps(I) tS pd(I)(Y) kk *$。
+ 若 $Gamma tLM I_1 <: I_2$，则 $tr(Gamma) tS ps(I_1) <: ps(I_2)$；并且若进一步有 $Y in.not dom(Gamma)$，且对每个 $m$ 都有 $Y != Xm$，则 $tr(Gamma), Y kk ps(I_1) tS pd(I_1)(Y) equiv pd(I_2)(Y) kk *$。
+ 若 $Gamma tLM I_1 equiv I_2$，则 $tr(Gamma) tS ps(I_1) equiv ps(I_2)$；#footnote[原书此处误作 $ps(I_1) <: ps(I_2)$。——译者注]并且若进一步有 $Y in.not dom(Gamma)$，且对每个 $m$ 都有 $Y != Xm$，则 $tr(Gamma), Y kk ps(I_1) tS pd(I_1)(Y) equiv pd(I_2)(Y) kk *$。
+ 若 $Gamma tLM M : I$，则 $tr(Gamma) tS ps(M) kk ps(I)$ 且 $tr(Gamma) tS pd(M) : pd(I)(ps(M))$。□

*证明*　对推导作归纳，并对所用的最后一条规则分情形讨论。这里概述两个有代表性的情形。

*情形* I-Sigma：$Gamma tLM Sigma m : I_1 . I_2$，因为 $Gamma, m : I_1 tLM I_2$。

由归纳假设，$tr(Gamma), Xm kk ps(I_1), xm : pd(I_1)(Xm) tS ps(I_2)$。考察 $lS$ 可知，项变量对 kind 的良构性没有影响，所以我们有 $tr(Gamma), Xm kk ps(I_1) tS ps(I_2)$，因而 $tr(Gamma) tS Sigma Xm kk ps(I_1) . ps(I_2)$。也就是说，$tr(Gamma) tS ps(Sigma m : I_1 . I_2)$。

同样由归纳假设，$tr(Gamma), Xm kk ps(I_1), xm : pd(I_1)(Xm), Y_2 kk ps(I_2) tS pd(I_2)(Y_2) kk *$，其中 $Y_2$ 是新的。由命题 9.3.2(1) 以及项变量对类型的良构性没有影响这一观察，我们有 $tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)), Xm kk ps(I_1), Y_2 kk ps(I_2) tS pd(I_2)(Y_2) kk *$。由命题 9.3.3(1)，$tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)), Y_2 kk sb(Xm, p1 Y) ps(I_2) tS sb(Xm, p1 Y) pd(I_2)(Y_2) kk *$。由引理 9.3.12 和命题 9.3.3(1)，$tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)) tS sb(Xm, p1 Y) pd(I_2)(p2 Y) kk *$。也就是说，$tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)) tS pd(Sigma m : I_1 . I_2)(Y) kk *$。

*情形* M-Self2：$Gamma tLM W : I_1 times I_2$，因为 $Gamma tLM W : Sigma m : I_1 . I'_2$ 且 $Gamma tLM W.2 : I_2$。

由归纳假设，$tr(Gamma) tS ps(W) kk Sigma Xm kk ps(I_1) . ps(I'_2)$ 且 $tr(Gamma) tS p2 ps(W) kk ps(I_2)$。于是由规则 K-Self2，$tr(Gamma) tS ps(W) kk ps(I_1) times ps(I_2)$。也就是说，$tr(Gamma) tS ps(W) kk ps(I_1 times I_2)$。类似地，由归纳假设，我们有 $tr(Gamma) tS pd(W) : pd(I_1)(p1 ps(W)) times ...$ 以及 $tr(Gamma) tS p2 pd(W) : pd(I_2)(p2 ps(W))$。由于 $lS$ 没有子类型，并且可以证明项在等价意义下具有唯一的类型，由此可得 $tr(Gamma) tS pd(W) : pd(I_1)(p1 ps(W)) times pd(I_2)(p2 ps(W))$。也就是说，$tr(Gamma) tS pd(W) : pd(I_1 times I_2)(ps(W))$。□

阶段分离变换有许多可能的变体。此外，也可以不依赖 singleton kind，而在阶段分离期间消除类型定义。Standard ML 的 FLINT 编译器（Shao，1998）就采用了这种方法。

如果把源语言 $lLM$ 修改为让 $Pi$ 接口在其定义域上是逆变的，那么为了对结果进行类型检查，我们要么需要在 $lS$ 中加入一种有限形式的子类型（在已有的子 kind 之外），要么需要插入显式的类型强制（Breazu-Tannen、Coquand、Gunter 和 Scedrov，1991）。Standard ML 的 TILT 编译器（Petersen、Cheng、Harper 和 Stone，2000）采用的是后一种方法。

*9.3.14　习题〔★★，推荐〕*

+ 假设我们向 $lLM$ 中加入形如 $"let" m = M "in" t$ 的项，允许在项中局部地定义模块。阶段分离算法能否扩展到处理这样的项？
+ 假设我们在模块层次上向 $lLM$ 中加入条件表达式 $"if" t "then" M "else" M'$。阶段分离算法能否扩展到处理这些模块？□

*9.3.15　习题〔★★★★，↛〕*　形式化地规定一种方法，用于获得与 $lLM$ 输入相对应的、优化程度更高的 $lS$ 代码。例如，在 $lLM$ 中编码的 `diag` 函子可以像最初所建议的那样分成 $lambda X kk * . X times X$ 和 $lambda X kk * . lambda x : X . {x, x}$。仿照定理 9.3.13，验证你的优化保持代码的良构性。□

== 9.4　注记 <atapl-9-4>

大多数基于 λ 演算的系统的实现都允许原始定义。例如，AUTOMATH 系统（de Bruijn，1980；van Daalen，1980）就极大地依赖于定义，诸如 Coq（Barras et al.，1997）这样的现代系统也是如此。与系统 $llet$ 最直接相关的是 Severi 和 Poll（1994）的工作，他们研究了一个在所有层次上都支持原始定义的纯类型系统。他们观察到，即使语言不包含以某种东西（例如 kind）为参数的算子，人们也可能希望允许对这种东西进行原始定义。他们的可判定性证明不是基于逻辑关系的，而是定义了一条实现 β-δ 归约的重写规则，并证明它是合流的和强正规化的。

关于模块系统理论的许多参考文献，见第 8 章；$lLM$ 的表述与 Lillibridge（1997）以及 Dreyer、Crary 和 Harper（2003）的表述最为相似。

Aspinall（1994）提出，如果把类型看作程序规约，那么 singleton 类型就允许非常具体的规约（例如，不仅要求一个特定的函数把自然数映为自然数，还要求它计算阶乘；这个函数可以被规约为某个 singleton 类型的成员，即与阶乘的一个参考实现等价的所有项的类型）。他给出了一个带标签的 singleton 类型系统，具有 β 等价以及对 λ 抽象的一种有限形式的外延性。Stone 和 Harper（2000）证明了一个本质上等价于 $lS$ 的系统的可判定性，后来又简化了他们的证明（Stone 和 Harper，2005）。Coquand、Pollack 和 Takeyama（2003）采用了一种不同的方法来判定存在 singleton 和外延性时的等价；他们的算法基于 η 展开和展开定义，然后比较 β 等价。

Courant（2002）研究了一个带标签的 singleton 类型但完全没有外延性原则的系统；这时等价依赖于定型上下文，但不依赖于进行比较时所依据的归类者，因而可以使用一种更传统的等价处理方法，即证明一个与 Severi 和 Poll 所用的类似的重写关系的合流性和强正规化性。
