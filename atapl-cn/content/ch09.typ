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
#let tLM = $scripts(tack)_(cal(L M))$
#let tS = $scripts(tack)_cal(S)$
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

有意思的类型系统一旦用到实践中，涉及的类型往往又大又复杂，因此最好有办法为它们起缩写。最简单的想法是把这些定义纯粹当作元层次的构造（派生形式），这种做法在理论上几乎不会带来麻烦。例如，在带递归类型和变体类型的语言（如 TAPL 第 20 章的 $lambda_mu$）中，可以定义

$ Nat & eq.def mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r \
  "NatList" & eq.def mu X . chevron.l "nil" : "Unit", "cons" : Nat times X chevron.r $

此后，列表的 cons 函数的类型就可以写成 $Nat -> "NatList" -> "NatList"$，而不必写成长得多的

$ & (mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r) -> \
  & (mu X . chevron.l "nil" : "Unit", "cons" : (mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r) times X chevron.r) \
  -> & (mu X . chevron.l "nil" : "Unit", "cons" : (mu Y . chevron.l "zero" : "Unit", "succ" : Y chevron.r) times X chevron.r) $

只要这些定义不构成循环，它们就只是语法糖，方便但并非必需。原则上，所有符号名都可以替换为各自的定义，因此对语言本身进行推理时可以不理会它们：非形式地，我们会写 $Nat -> "NatList" -> "NatList"$ 这样的类型，但“正式”所指的始终是展开之后的类型。

然而，所研究的语言并不总是可以、或者适合把类型定义排除在外。有时，类型定义明确就是语言本身的一部分。例如，ML 允许用户用 `type` 关键字定义类型，C 和 C++ 则允许用 `typedef` 关键字作类似的定义。

另一种情形是，语言的实现可能选择保留定义，而不把它们代换掉，因为展开所有定义可能使类型变得大得多。DAG 表示和 hash consing（Shao、League 和 Monnier，1998）之类的技术可以缓解这一问题，但得到的类型可能远不如原来易读：如果一个类型当初是用缩写写成的，那么显示它时（例如在类型检查中报告错误时，见 TAPL §11.4 的讨论），往往希望保留这些缩写。

如果语言或其实现中包含类型定义，我们仍然希望知道类型安全之类的性质依旧成立，所用的算法（例如类型检查或代码变换的算法）也依旧正确。然而，加入定义机制后，类型系统的性质可能发生变化，而且这种变化并不总是一眼就能看出。例如，设 $X$ 是一个把类型映为类型的算子。在 $F^omega$ 中，类型等价 $X thin T_1 equiv X thin T_2$ 成立当且仅当 $T_1 equiv T_2$。但如果 $X$ 被定义为常值算子 $lambda Y kk * . Int$，那么 $X thin T_1 equiv X thin T_2$ 一下子就对任意的 $T_1$ 和 $T_2$ 都成立了。

定义机制越精巧，就可能越难保证实现正确。例如，有了模块定义（大致采用第 8 章的语法）

```
module n = mod
             type t = Nat
             val  x : t = 3
           end
```

之后，就可以把 `n.t` 用作 `Nat` 的同义词。这里被定义的不是简单的名字 `t`，而是整个投影 `n.t`。此外，模块分量还可以间接引用，因此仅仅把 `n.t` 替换为 `Nat` 并不能消除这个类型定义。例如，接下来的定义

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

中没有任何地方提到投影 `n.t`，但正确的类型检查器仍须得出两个结论：`n′.t` 是 `int` 的同义词（按定义，`n′` 的分量与 `n` 的分量相同），并且 `nn.u` 等于类型 `int × int`（由 `diag` 的定义保证）。#footnote[按上文 `type t = Nat`，此处的 `int` 应为 `Nat`。——译者注]此外，函子结果中 `u` 的定义取决于具体的函子参数，这一定义必须保留下来，才能对 `diag` 后续的使用作类型检查。

因此，把类型定义作为原始概念来研究是有用的。这里着重讨论类型的定义，因为它们对类型等价和类型检查的影响最为显著，进而也最影响安全性等语言性质。不过，研究项层次的定义及其对项等价的影响，所用的方法也非常类似。

我们考察向语言中加入类型定义的三种方法。9.1 节定义语言 $llet$，它把类型变量的原始定义加入定型上下文。如果 $X$ 是 kind 为 $K$ 的未知类型变量，上下文可以记录 $X kk K$；如果已知 $X$ 等于 kind 为 $K$ 的类型 $T$，上下文可以记录 $X kk K = T$。像上面 NatList 那样的定义，用这一机制就能直接写出来。

9.2 节考虑一个基于半透明和的二等模块演算 $lLM$，以此把第 8 章的部分内容形式化。与前面一样，我们可以选择只指定 kind，或者同时指定 kind 和定义，但这里所有的类型定义都出现在模块接口中。为此需要规定一种模块与接口的语言，同时也引入了一种有限形式的依赖类型（因为模块包含项，又可以出现在类型中）。

最后，9.3 节定义 $lS$，它推广了 $llet$，把定义纳入 kind 系统本身。kind $*$ 归类所有普通的类型，而新的、更精确的 *singleton kind* $Sg(T)$ 只归类与 $T$ 等价的普通类型。这样，凡是指定 kind 的地方都可以给出定义。然后，我们证明可以用阶段分离变换把模块翻译掉，从而把 $lLM$ 与 $lS$ 联系起来。

三个系统都作为 $Fw$ 的变体来描述；$Fw$ 是高阶多态 λ 演算加上积类型和外延性（eta）的扩展。这个基础语言的类型和 kind 见图 9-1，项见图 9-2。#footnote[原书图 9-1 的 Q-Ext 以及图 9-2 的 T-Abs、T-App、T-TApp 中有若干符号笔误（如 $:$ 与 $kk$、$->$ 与 $=>$、$T_12$ 误作 $K_12$），这里已径改。——译者注]许多例子还会假定存在常见的基类型（例如 Nat 或 Bool）和项（例如数值常量和加法），尽管它们并不是系统的正式组成部分。

$Fw$ 的表述中最不寻常的一点，是使用了判断 $Gamma tack wf$，它把“$Gamma$ 是良构的上下文”这一概念形式化（见 TAPL 30.3.18）。如果所有绑定变量互不相同，并且上下文中的每个类型相对于它前面的那部分上下文都是良构的，那么这个定型上下文就是良构的。为了便于使用这个系统，所有判断都设计为（直接或间接地）要求其定型上下文良构。

项的求值规则是标准的，此处从略。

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



== 9.1　定型上下文中的定义 <atapl-9-1>

在及早求值的语言中，由于存在副作用，我们不能靠把变量替换为其定义来消除项层次的定义。因此，常见的替代做法是把封闭作用域的项层次定义当作用应用来表示的派生形式，即

$ lett(x, t_1, t_2) eq.def (lambda x : T_1 . t_2) thin t_1 $

其中 $T_1$ 是 $t_1$ 的类型。在带类型算子的语言中，类型层次上也可以采用类似的做法，令

$ lett(X, T_1, T_2) eq.def (lambda X kk K_1 . T_2) thin T_1 $

其中 $K_1$ 是类型 $T_1$ 的 kind。

不过，*项*中使用的类型定义并不像人们可能以为的那样，对应于多态抽象的实例化。尽管

$ lett(X, Nat, (lambda x : X . x + 1)(4)) $

在语义上是合理的，下面的多态实例化

$ (lambda X kk * . (lambda x : X . x + 1)(4))[Nat] $

却不是良类型的，因为它的子项 $lambda X kk * . (lambda x : X . x + 1)(4)$ 就不是良类型的。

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

因此，我们扩展 $Fw$，把类型变量的定义作为原始概念，得到图 9-3 所示的语言 $llet$。上下文的语法放宽了，允许出现带定义的类型变量；新规则 Q-Def 让类型变量与其定义等价。这样一来，良构类型是否等价就取决于定型上下文中的定义。在 $llet$ 中可以证明

$ X kk * = Int tack Int -> X equiv X -> Int kk * $

但不能证明

$ X kk * = Bool tack Int -> X equiv X -> Int kk * $

或

$ X kk * tack Int -> X equiv X -> Int kk * $

这与普通的 $Fw$ 立刻就有了区别：在 $Fw$ 中，要确定类型是否等价，只需查看所涉及的两个类型本身（这里是 $Int -> X$ 和 $X -> Int$，它们在 $Fw$ 中永远不相等）。

规则 CTX-Def 扩展了上下文有效性，要求每个定义在它前面的上下文中有意义。因此，良构上下文中的类型定义永远不会成环，这就保证所有定义原则上都可以代换掉。#footnote[假如语言中加入了递归类型，那么上下文有效性对不成环的要求，并不妨碍 $T$ 本身是递归类型，Nat 和 NatList 的例子就是如此。]

新的 kinding 规则 K-Def 查出带定义的类型变量的 kind，与 $Fw$ 中针对不带定义的类型变量的规则 K-Var 相对应。

上下文中的定义是*开放作用域*的：可以把它们看作周围环境的一部分，在任何地方都能使用。原始的*封闭作用域*（局部）类型定义，其定型也可以用这一机制来描述：类型检查规则 T-TLet 把定义放进上下文，供检查某个特定的项时使用。例如，只要有自然数和加法，代码 $lett(X, Nat, (lambda x : X . x + 1)(4))$ 就是良类型的；图 9-4 给出了证明，其中省略的叶子证明都是上下文有效性检查，没有什么意思。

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

下面的命题汇集了 $llet$ 的若干有用性质，都可以对推导作归纳来证明。

*9.1.1　命题〔弱化〕*

+ 若 $Gamma_1, Gamma_3 tack T kk K$ 且 $Gamma_1, Gamma_2, Gamma_3 tack wf$，则 $Gamma_1, Gamma_2, Gamma_3 tack T kk K$。
+ 若 $Gamma_1, Gamma_3 tack S equiv T kk K$ 且 $Gamma_1, Gamma_2, Gamma_3 tack wf$，则 $Gamma_1, Gamma_2, Gamma_3 tack S equiv T kk K$。#footnote[原书此处结论中的上下文误作 $Gamma_1, Gamma_2, Gamma_2$。——译者注]□

*9.1.2　命题〔有效性〕*

+ 对任何判断形式 $cal(J)$，若 $Gamma tack cal(J)$，则 $Gamma tack wf$。
+ 若 $Gamma_1, Gamma_2 tack wf$，则 $Gamma_1 tack wf$ 且 $dom(Gamma_1) inter dom(Gamma_2) = emptyset$。
+ 若 $Gamma tack T kk K$，则 $"FV"(T) subset.eq dom(Gamma)$。
+ 若 $Gamma tack S equiv T kk K$，则 $Gamma tack S kk K$ 且 $Gamma tack T kk K$。□

*9.1.3　命题〔代换〕*

+ 对任何判断形式 $cal(J)$，若 $Gamma_1, X kk K, Gamma_2 tack cal(J)$ 且 $Gamma_1 tack T kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) cal(J)$。
+ 对任何判断形式 $cal(J)$，若 $Gamma_1, X kk K = S, Gamma_2 tack cal(J)$ 且 $Gamma_1 tack S equiv T kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) cal(J)$。
+ 若 $Gamma_1, X kk K, Gamma_2 tack S kk L$ 且 $Gamma_1 tack T equiv T' kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) S equiv sb(X, T') S kk L$。□

*9.1.4　习题〔★★，推荐〕*　解释为什么从 T-TLet 中去掉前提 $Gamma tack T_2 kk *$ 后，类型系统就不再可靠。□

*9.1.5　习题〔★★，推荐〕*　假设我们想向简单类型演算 $lambda_->$ 中加入原始的类型定义，应当对该语言作哪些改动？□

=== 判定等价

与 $F^omega$ 一样，$llet$ 的类型检查中最困难的部分是判定类型等价。处理这一问题的方法不止一种。例如，可以定义一种归约（和／或并行归约）概念，既允许 β 归约，也允许把变量替换为其定义，后一种归约步称为 *δ 归约*。#footnote[有些作者（例如 Barendregt，1984）所说的 δ 归约与此略有不同，指的是执行内建的原始运算符，例如在以加法和整数常量为原始概念的语言中，把 3+4 替换为 7。]可以证明这样的归约概念是合流的和正规化的（Severi 和 Poll，1994），由此就得到一种确定类型等价的方法：计算正规形，再检查它们是否相等（不计绑定变量的名字）。

然而，如果使用显式定义本来是为了让表示保持较小，那么靠计算正规形来确定类型等价，代价可能很高。例如，如果有如下定义

$ "Pair" & eq.def lambda Y kk * . (Y times Y) \
  "List" & eq.def lambda Y kk * . (mu X . chevron.l "nil" : "Unit", "cons" : {Nat, X} chevron.r) $

那么我们希望不必把 $"List"("List"("Pair"(Nat)))$ 与 $"List"("List"(Nat times Nat))$ 展开为共同的（但明显更大的）正规形，就能确定二者等价。对于任意的类型，或许没有更好的办法；但实际的代码会反复使用同样的已定义名字，因此简单的短路启发式方法会有所帮助。

要避免显式构造正规形，一种方法是使用第 6 章讨论过的弱头归约，对两个类型边归约边比较。这时并不把类型完全正规化，而只归约“最外层”的应用或定义。如果所得的两个类型形状相同，就可以递归地比较它们相应的子分量。反之，如果两个类型都已弱头正规化，结构却不相同，那么它们就不等价，算法可以就此短路，报告不等价。

图 9-5 按这种方式给出了等价的算法式版本。#footnote[原书图 9-5 结构类型等价规则的前提中把 $kk *$ 误作 $arrow.t *$，这里已径改。——译者注]弱头正规化关系 $Gamma atk T_1 whn T_n$ 是说，存在一个有限的类型序列 $T_1, ..., T_n$（$n >= 1$），其中每个类型都弱头归约到下一个类型，并且 $T_n$ 是弱头正规的。给定 $Gamma$ 和 $S$，至多有一个 $T$ 使得 $Gamma atk S whn T$。

算法式类型等价判断 $Gamma atk S peq T kk K$ 在 $S$ 和 $T$#footnote[原书此处误作 $T_1$ 和 $T_2$。——译者注]的弱头正规形结构等价时成立；对于良构的类型，它就是类型等价的算法式对应物。与第 6 章一样，对于具有箭头 kind 的类型，外延等价的实现方式是：把两边都应用于一个新变量，再检查结果是否等价。最后，结构等价判断 $Gamma atk T_1 seq T_2 arrow.t K$ 只实现弱头正规类型的等价；$T_1$ 和 $T_2$ 必须形状相同，并且相应的子分量必须算法式等价。这时 $K$ 就是 $T_1$ 和 $T_2$ 的共同 kind。给定 $Gamma$、$S$ 和 $T$，至多有一条规则适用。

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

好在这个比较算法的正确性可以用第 6 章的逻辑关系证明来说明，只需稍作修改。我们这里关心的是由 kind 归类的类型之间的等价，这恰好对应于第 6 章所考虑的由类型归类的项之间的等价。特别地，这里的 kind $*$ 对应于第 6 章的基类型 $b$。把逻辑等价关系改写为关于类型和 kind 的关系（并稍加简化，因为这里没有“unit kind”），就得到：

*9.1.6　定义〔逻辑等价〕*　逻辑等价定义如下：

#pad(left: 2em)[
$Gamma tack S iss T kk K$ 当且仅当下列情形之一成立：\
#h(1em) $K = *$ 且 $Gamma atk S peq T kk *$，\
或 $K = K_1 => K_2$，并且对所有 $S'$、$T'$ 以及所有 $Gamma' supset.eq Gamma$，\
#h(6em) 若 $Gamma' tack S' iss T' kk K_1$，\
#h(6em) 则 $Gamma' tack S thin S' iss T thin T' kk K_2$。□
]

类似地，$gamma$ 和 $delta$ 现在表示把类型变量映为类型的代换。回忆一下，代换 $gamma[X |-> T]$ 把 $X$ 映为类型 $T$，在其他变量上与 $gamma$ 一致。

与第 6 章最大的不同在于，必须更加小心地对待代换。如果允许代换把带定义的类型变量替换为一个无关的类型，逻辑关系基本定理的证明就无法通过。（具体地说，Q-Def 情形会失败。）下面的定义内置了这一限制，同时仍然容易证明它是对称的和传递的：

*9.1.7　定义*　$Gamma' tack gamma iss delta kk Gamma$ 当且仅当

- 对每个 $X kk K in Gamma$，有 $Gamma' tack gamma(X) iss delta(X) kk K$。
- 对每个 $X kk K = T in Gamma$，有 $Gamma' tack gamma(X) iss delta(X) kk K$，$Gamma' tack gamma(X) iss delta(T) kk K$，以及 $Gamma' tack gamma(T) iss delta(X) kk K$。□

*9.1.8　习题〔★★★，推荐〕*　说明如何改造第 6 章的方法来证明：若 $Gamma tack S kk K$ 且 $Gamma tack T kk K$，则在 $llet$ 中 $Gamma tack S equiv T kk K$ 是否成立是可判定的。□

这一变体算法的一大优点是可以进一步改进。例如，实现可以在归约之前先检查相应的分量是否 α 等价。这样，比较 $"List"(T_1)$ 与 $"List"(T_2)$ 时，就可以直接检查 $T_1$ 与 $T_2$ 是否等价，而不必展开 List 的定义。

不过，优化时必须小心，因为加入定义会改变类型等价的一些惯常性质。在 $Fw$ 中，等价 $X thin T_1 equiv X thin T_2$ 成立当且仅当 $T_1 equiv T_2$。然而在 $llet$ 风格的语言中可以证明

$ X kk (* => *) = (lambda Y kk * . Nat) tack X thin Nat equiv X thin Bool $

尽管 Nat 和 Bool 并不等价：两个应用都可以证明等于 Nat。因此，比较 $X thin T_1$ 与 $X thin T_2$ 时，先设法证明 $T_1$ 与 $T_2$ 等价，往往可能比展开 $X$ 的定义更快；但如果参数不等价，可能还是得考虑展开。#footnote[定义的存在对合一也有影响（例如在 ML 类型推断的实现中）：使 $X thin T_1$ 与 $X thin T_2$ 相等的最一般代换，未必会使 $T_1$ 与 $T_2$ 合一。]

有人可能会想，只要对上面的 $X$ 这类定义完全忽略参数的变量作特殊处理就行了；但类似的行为也会在更一般的情形中出现。

*9.1.9　习题〔推荐，★★〕*　找出一个定型上下文以及两两不等价的 $T_1$、$T_2$ 和 $T_3$，使得 $X thin T_1 equiv X thin T_2$ 但 $X thin T_2 equiv.not X thin T_3$（因而 $X$ 不能完全忽略其参数）。□

如果同时比较的过程找不到任何捷径，它的工作量就相当于把两个类型完全正规化再作比较。不过，它仍可能比分别正规化更省内存：完整的正规形不会显式地计算并存储下来；一旦发现两个类型的某对子分量相等，它们归约后的形式就可以立即丢弃，腾出内存供后续比较使用。

*9.1.10　习题〔★★★，↛〕*　扩展 fullomega 检查器以包含定义，并使类型等价检查尽可能高效。□

== 9.2　模块接口中的定义 <atapl-9-2>

语言中有模块时，往往允许类型定义出现在接口中。在 ML 式模块系统的理论中，最有趣的部分就涉及跟踪相关类型的信息，因为模块中的类型分量可能带有定义，而这些定义从语法上未必看得出来。

在把 ML 类模块系统的类型论形式化的工作中（见第 8 章的讨论），有一条研究路线得到了称为*半透明和*（Harper 和 Lillibridge，1994）和 *manifest 类型*（Leroy，1994）的演算。这两个系统彼此相似，大体上对应于修订版 Standard ML（Milner、Tofte、Harper 和 MacQueen，1997）的模块系统，以及（加上一些扩展，见 Leroy［1995］）Objective Caml 的模块系统。

=== 语言 $lLM$

图 9-6 以 Lillibridge（1997）的演算为基础，定义了一个带二等模块的极简语言 $lLM$。#footnote[原书图 9-6 的 EM-Pair2 右端误作 $mb(Wv_1\, M_2)$，EM-AppAbs 中的代换误作 $[s |-> Wv_2]$，这里已径改。——译者注]模块不是一等值，不能传递给项层次的函数；类似地，接口也不是类型。$lLM$ 虽然比任何实际可用的模块系统都简单，但仍复杂得足以展示第 8 章讨论过的许多问题。

在 ML 中，模块可以按任意次序包含任意多个命名的值、类型和子模块分量。$lLM$ 则从两种原始模块出发来构建模块：一种只含单个未命名的项，写作 $mb(t)$；另一种只含单个未命名的类型，写作 $mb(T kk K)$。原始模块的内容可以用 $!$ 运算符取出。

每一类模块都有相应的接口。接口 $mb(T)$ 归类所含的值类型为 $T$ 的原始模块，不透明接口 $mb(K)$ 归类所含的类型 kind 为 $K$ 的模块。如果模块所含的恰好是 kind 为 $K$ 的类型 $T$（或一个可证明与之等价的类型），那么它还可以具有透明接口 $mb(K = T)$。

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

更复杂的模块可以用模块层次的配对运算符 $mb(dot.c\, dot.c)$ 来创建，再用投影运算符 $.1$ 和 $.2$ 访问这种序对中的子模块。

给出两个子模块的接口，就给出了模块序对的接口。不过，为了能写出“一个模块，包含一个抽象类型以及该类型的一个项”这样的规约，我们允许这些接口带有依赖。接口 $Sigma m : I_1 . I_2$ 所归类的模块序对，第一个分量满足接口 $I_1$，第二个分量满足接口 $I_2$，而 $I_2$ 可以用名字 $m$ 引用第一个分量的内容。（用第 8 章的术语来说，$m$ 是模块序对第一个分量的内部名，而两个分量的外部名总是 1 和 2。）

例如，再来看这样定义的模块 `n`：

```
module n = mod
             type t = Nat
             val  x : t = 3
           end
```

它本质上就是一个包含单个类型和单个项的模块，因此可以在 $lLM$ 中编码为

$ mb(mb(Nat kk *)\, mb(3)) $

这个模块满足非常精确的接口

$ Sigma m : mb(* = Nat) . thin mb(Nat) $

按照这个接口，模块包含类型 Nat 和一个自然数。它完全等价于

$ Sigma m : mb(* = Nat) . thin mb(!m) $

满足后一接口的模块，包含类型 Nat 以及同一类型的一个值。

`n` 的编码还匹配一个严格更抽象（信息更少）的接口

$ Sigma m : mb(*) . thin mb(!m) $

它只规定该模块包含某个类型以及该类型的一个值。

参数化模块，即函子，就是模块层次的函数。例如，上面定义的 `diag` 函子可以编码为

$ & lambda m : (Sigma m' : mb(*) . mb(!m')). \
  & quad mb(mb(!m.1 times !m.1 kk *)\, mb({!m.2, !m.2})) $

这个函子的参数必须是一个模块序对，两个子模块分别包含一个类型和该类型的一个值；它返回的也是模块序对，两个子模块分别包含一个序对类型和一个序对值。按照约定，第一投影和第二投影结合得最紧，其次是应用，再次是 $!$，最后是 $times$ 这样的二元运算符。因此，这个函子返回的类型是 $(!(m.1)) times (!(m.1))$。

函子的接口也是依赖的，因为函子结果中的类型可能取决于参数中所含的类型。接口 $Pi m : I_1 . I_2$ 所归类的函子，需要一个满足 $I_1$ 的参数，返回一个满足 $I_2$ 的结果，其中 $I_2$ 可以提到参数值 $m$。因此，编码后的 `diag` 函子可以有这样一个最精确接口（写法不唯一）

$ & Pi m : (Sigma m' : mb(*) . mb(!m')). \
  & quad (Sigma m'' : mb(* = !m.1 times !m.1) . mb(!m'')) $

在 $Sigma m : I_1 . I_2$ 和 $Pi m : I_1 . I_2$ 中，变量 $m$ 都在 $I_2$ 中被绑定。如果 $m$ 不出现在 $I_2$ 中，就可以省略依赖变量，把非依赖的序对接口写作 $I_1 times I_2$，把非依赖的函子接口写作 $I_1 -> I_2$。

剩下的模块表达式是密封运算 $M :> I$，也就是第 8 章的 generative 密封运算：它接受模块 $M$，除了接口 $I$ 中明确提到的信息，把关于该模块的一切信息都隐藏起来。它用于信息隐藏，以创建抽象（不透明）类型。

语法中单独分出了一类模块，用第 8 章的术语来说，它们是*确定*的（其类型分量在编译时就可以预测）。只有确定的模块才允许出现在类型中。有些非值（例如 $mb(mb(Nat kk *)\, mb(Bool kk *)).1$）在语法上是确定的，因而可以出现在类型中。之所以这样设计，是因为我们必须允许 $!m.1$ 这样的模块投影出现在类型中，同时又希望类型的语法对“把变量替换为值”封闭（例如把 $m$ 替换为 $mb(mb(Nat kk *)\, mb(Bool kk *))$）。#footnote[另一种选择是重新定义代换，让它顺带归约新引入的“从序对值中投影”（Lillibridge，1997）。]

=== 定型与求值规则

$lLM$ 的静态语义见图 9-6。判断 $Gamma tack I$ 定义接口的良构性，它要求接口中的所有类型都是良构的。更有意思的是子接口关系 $Gamma tack I <: I'$：$lLM$ 虽然没有子类型关系，子接口关系却并不平凡。这里的关键规则是 SI-Forget，它规定具有透明接口的模块可以当作具有相应的不透明接口来使用；也就是说，接口中的类型定义在无关紧要时可以忽略。在其他基本接口上，子接口关系就是等价。为简单起见，SI-Pi 规定函子的接口在其定义域上不变（改成逆变也合理），而在其他方面，依赖接口都是协变的。

*9.2.1　习题〔★〕*　为上面的 `diag` 函子找出另一个语法上不同（但等价）的精确接口，再找出一个 `diag` 也满足、但严格更不精确的接口。□

*9.2.2　习题〔★，推荐〕*　语言 $lLM$ 有子接口关系，但没有子类型。假设我们加入子类型，例如 $Nat <: "Top"$。接口 $mb(Nat)$ 与 $mb("Top")$ 应当有什么关系？$mb(* = Nat)$ 与 $mb(* = "Top")$ 呢？□

接口等价也可以直接定义，但像规则 QI-Eqv 那样，把等价的接口定义为互为子接口，要更简短。

$lLM$ 只增加了一条 kinding 规则 K-MProj：对于语法上确定的模块 $W$，只要它的接口保证它包含一个类型，就可以从中投影出一个类型。这条规则只需检查 $W$ 具有形如 $mb(K)$ 的不透明接口，因为由 subsumption 和 SI-Forget，任何具有透明接口的模块也都具有不透明接口。

类型等价的扩展方式与 $llet$ 相同，只是新规则 Q-MProj 查找的是透明接口中的类型定义，而不是直接写在上下文中的类型定义。

规则 M-Term 和 M-Type 为两类原始模块给出精确的接口；透明接口可以按照 M-Sub 用 subsumption 来弱化。

规则 M-Var 到 M-Apply 与其他带依赖类型的系统中的规则类似。唯一可能出人意料的，是规则 M-Snd 和 M-Apply 要求接口是非依赖的。在许多系统中，如果被应用（或被投影）的对象的类型带有依赖，可以用代换来处理；但这里如果代入一般的模块，就可能得到不良构的类型，因为只有语法上确定的模块才能出现在类型中。

规则 M-Self 的理由如下：假设一个确定的模块 $W$ 满足接口 $mb(K)$。现在考虑接口 $mb(K = !W)$；具有这个接口的模块只包含一个类型，而且就是 $W$ 所包含的那个类型。$W$ 本身显然符合这一描述，因而应当具有后一个接口。M-Self 保证这一点总能得到证明。规则 M-Self1 和 M-Self2 与之类似，使 M-Self 能够用于更大模块中的子模块。例如，把这三条规则都用上，就可以得出

$ m : mb(*) times mb(*) tack m : mb(* = !m.1) times mb(* = !m.2) $

也就是说，若 $m$ 是一个包含两个类型的模块，那么它满足这样一个接口：该接口要求模块是一个序对，包含的就是 $m$ 中的那两个类型。

有了这些 Self 规则，对于确定的模块，更常见的依赖定型规则就是可容许的（Lillibridge，1997）：

$ (Gamma tack W : Sigma m : I_1 . I_2) / (Gamma tack W.2 : sb(m, W.1) I_2) quad ("M-SndW") quad quad (Gamma tack M_1 : Pi m : I_1 . I_2 quad Gamma tack W_2 : I_1) / (Gamma tack M_1 thin W_2 : sb(m, W_2) I_2) quad ("M-ApplyW") $

例如，假设有 $M_1 : Pi m : mb(*) . mb(* = !m times !m)$ 和 $W_2 : mb(*)$。$M_1$ 的接口是依赖的，所以不能直接用 M-Apply 对应用 $M_1 thin W_2$ 作类型检查。不过，利用 SI-Pi、SI-Forget、SI-Opaque 和 M-Sub 可以证明，$M_1$ 满足严格更不精确的接口 $Pi m : mb(* = !W_2) . mb(* = !m times !m)$，因而也满足与后者等价的接口 $Pi m : mb(* = !W_2) . mb(* = !W_2 times !W_2)$，也就是 $M_1 : mb(* = !W_2) -> mb(* = !W_2 times !W_2)$。又由 M-Self 有 $W_2 : mb(* = !W_2)$，所以 M-Apply 的前提得到满足，我们得到 $M_1 thin W_2 : mb(* = !W_2 times !W_2)$，与可容许规则 M-ApplyW 的预言完全一致。

最后，M-Seal 规则是 subsumption 的一种显式形式，凡是指定的接口中没有提到的信息，它都隐藏起来。模块

$ mb(mb(Nat kk *)\, mb(3)) $

具有非常精确的接口 $mb(* = Nat) times mb(Nat)$，因此可以把它第二个投影的内容当作自然数使用。相反，类型检查时，密封后的模块

$ mb(mb(Nat kk *)\, mb(3)) :> Sigma m' : mb(*) . mb(!m') $

只能具有更抽象的接口 $Sigma m' : mb(*) . mb(!m')$。这就强制实施了抽象；我们知道，即使把这一行改为

$ mb(mb(Bool kk *)\, mb("true")) :> Sigma m' : mb(*) . mb(!m') $

任何使用该模块的代码也仍会通过类型检查。

模块的求值关系与任何带序对的 λ 演算的求值关系都非常相似，唯一全新的规则是 EM-Seal。这个密封运算是 generative 的，它对类型检查的影响在于：每执行一次密封，都仿佛创建了一个全新的抽象类型。不过，一旦检查过抽象确实得到遵守，就可以忽略密封；程序开始运行后，密封没有任何可观察的效果。

=== 类型等价与类型检查

半透明和演算存在第 8 章讨论过的回避问题，因而模块未必具有最特定的接口。

*9.2.3　习题〔★★★〕*　找出一个（即使在等价意义下也）没有最精确接口的 $lLM$ 模块。□

这给类型检查带来了困难，不过在实践中，往往可以把程序限制在某个子集之内，以保证存在主接口。例如，Leroy（1996）只考虑*命名形式*的模块，即每个子表达式都有名字的模块。因此，我们不写

$ (lambda m kk mb(*) . m) (mb(mb(Nat kk *)\, mb(Bool kk *)).2) $

而必须为所有中间的模块计算结果命名，例如：

$ & "let" m_1 = lambda m kk mb(*) . m \
  & "in let" m_2 = mb(Nat kk *) \
  & "in let" m_3 = mb(Bool kk *) \
  & "in let" m_4 = mb(m_2\, m_3) \
  & "in let" m_5 = m_4.2 \
  & "in let" m = m_1 thin m_5 \
  & "in" ... $

有了这些限制，每个模块都有最特定的接口。

然而，即使没有最特定的接口，类型等价仍然是可判定的。只要采用与 $llet$ 类似的比较算法即可，不同之处在于，现在可能带有定义的是形如 $!W$ 的模块投影。例如，若 $m : mb(*) times mb(* = Nat)$，就知道 $!m.2$ 等价于 Nat。

$!W$ 何时带有定义？必要但不充分的条件是 $W$ 具有透明接口。例如，只从最基本的假设 $m_1 : mb(*)$ 和 $m_2 : mb(* = !m_1)$ 出发（如果 $m_1$ 是一个包含抽象类型的模块，而 $m_2$ 被定义为 $m_1$，情况就是如此），那么直观上，$!m_2$ 以抽象类型 $!m_1$ 为定义，而 $!m_1$ 本身没有定义。可是利用 M-Self，还可以证明 $m_1 : mb(* = !m_1)$。对于算法而言，说 $!m_1$ 以自身为定义并没有用处。

一般地，M-Self 规则允许向确定模块的接口中添加更多的等式，但绝不会引入任何“新”信息。因此，在设法找出定义时，它无关紧要，由此引出模块的*自然接口*这一概念：自然接口就是不使用规则 M-Self 所能计算出的最精确的接口。如果 $W$ 的自然接口是透明接口 $mb(K = T)$，我们就说类型 $!W$ 以 $T$ 为定义。图 9-7 定义了算法式判断 $Gamma atk W arrow.t I$，用来根据 $Gamma$ 和 $W$ 计算自然接口 $I$；图 9-7 还扩展了弱头归约，使它能够归约从确定模块中投影类型的表达式。#footnote[原书图 9-7 中 $W_1.2$ 的自然接口误作 $sb(m, W_1.1) I_1$；弱头归约第一条规则的前提中，$W$ 误作 $!W$。——译者注]

#rule-figure("9-7", [$lLM$ 的算法式等价], [], breakable: true)[
#section[自然接口][$Gamma atk W arrow.t I$]
$ (m : I in Gamma) / (Gamma atk m arrow.t I) quad quad Gamma atk mb(T kk K) arrow.t mb(K = T) quad quad (Gamma atk W_1 arrow.t Sigma m : I_1 . I_2) / (Gamma atk W_1.1 arrow.t I_1) quad quad (Gamma atk W_1 arrow.t Sigma m : I_1 . I_2) / (Gamma atk W_1.2 arrow.t sb(m, W_1.1) I_2) $
#section[弱头归约][$Gamma atk T whr T'$]
$ (Gamma atk W arrow.t mb(K = T)) / (Gamma atk !W whr T) quad quad Gamma atk !(mb(W_1\, W_2).1) whr !W_1 quad quad Gamma atk !(mb(W_1\, W_2).2) whr !W_2 $
$ Gamma atk (lambda X kk K_11 . T_12) T_2 whr sb(X, T_2) T_12 quad quad (Gamma atk T_1 whr T'_1) / (Gamma atk T_1 thin T_2 whr T'_1 thin T_2) $
]

图中没有列出算法式类型等价和结构类型等价，因为它们与 $llet$ 的定义非常相似；唯一的区别在于，结构类型等价必须加以扩展，使 $!W$（其中 $!W$ 是弱头正规的）与自身等价。

*9.2.4　习题〔★，↛〕*　验证按照图 9-7 所示的弱头归约定义，我们有 $m : (Sigma m' : mb(*) . mb(* = !m')) atk !m.2 whn !m.1$。□

然而，对于 $lLM$ 这样的模块语言，有关性质的证明可能很快就变得困难，因为现在类型等价关系的定义牵涉静态语义的所有其他判断，包括模块的良构性（通过 Q-MProj），因而也包括项的良构性。不过，对于与 $lLM$ 密切相关的系统，可靠性和可判定性已经得到证明（Lillibridge，1997；Dreyer、Crary 和 Harper，2003）。

== 9.3　singleton kind <atapl-9-3>

在 $llet$ 中，定义记录在一种新的上下文条目里：上下文除了列出类型变量的 kind，还可以指定它们的定义。$lLM$ 中的定义与之类似，只是在“kind”与“kind 加定义”之间所作的选择出现在模块接口中。

一般地，凡是语言通常需要一个 kind 的地方，都可以允许两种写法：只给出 kind，或者给出 kind 再加一个特定的类型。例如，可以给 $Fw$ 加入一种新的多态抽象，写作 $lambda X kk K_1 = T_1 . t_2$，它只允许用参数 $T_1$（或一个与之等价的类型）来实例化。

有了这一机制，就可以用多态实例化来表达类型定义了。派生形式变为

$ lett(X, T_1, t_2) eq.def (lambda X kk K_1 = T_1 . t_2) [T_1] $

其中 $K_1$ 是 $T_1$ 的 kind。对函数参数的这条约束，即传给 $X$ 的值将是 $T_1$，足以让函数体通过类型检查。这个定义虽然把类型 $T_1$ 写了两遍，结果仍可能比 $sb(X, T_1) t_2$ 小得多。

Minamide、Morrisett 和 Harper（1996）把这一思想用于多态闭包转换。他们的目标是把函数的自由项变量和自由类型变量都变成参数；如果采用多态的类型传递解释（Tarditi et al.，1996），即在运行时计算并分析类型，这种做法就很有用。借助受限的多态抽象，他们在把类型从函数体中提取出来时仍能保持良构性。

真正用得上这种构造的情形可能很少。不过，与其设法准确预测哪里需要定义、哪里不需要，更一般的做法是：凡是类型变量出现的地方，都允许给出定义。要表述这一思想，一种自然的方式是扩充 kind 本身，使其包含定义。

singleton kind $"S"(T kk K)$ 归类的恰好是 kind 为 $K$、且可证明与 $T$ 等价的那些类型。例如，kind $"S"("int" times "int" kk *)$ 归类所有可证明与整数序对类型等价的类型；在等价意义下，这样的类型恰好只有一个。于是，不必再在 kind 规约 $Y kk *$ 与“kind 加定义”的规约 $Y kk * = Nat$ 之间选择，而是写 $Y kk *$ 或 $Y kk Sg(Nat kk *)$。

图 9-8 定义了 $lS$，它是 $Fw$ 的另一种变体，包含 singleton kind。#footnote[原书图 9-8 的 Q-App 结论中的 kind 误作 $sb(X, S_1) K_2$。——译者注]由于改动遍及各处，图中完整地给出了关于类型和 kind 的判断，而不只是列出相对于 $Fw$ 增加的部分。

$lS$ 中内建的 singleton kind 形如 $Sg(T)$，其中 $T$ 只能是 kind 为 $*$ 的普通类型。不过，稍后将会证明，更一般的 singleton kind $"S"(T kk K)$ 也是可以表达的。

$lS$ 的类型包括普通类型、类型算子以及类型的序对（加入类型的序对，是为了具有与 $lLM$ 相近的表达能力）。有了 singleton，kind 就可以提到类型，因此自然应当允许归类类型算子或类型序对的 kind 带有依赖。kind $Sigma X kk K_1 . K_2$ 所归类的序对，第一个分量的 kind 为 $K_1$，第二个分量的 kind 为 $K_2$，其中 $K_2$ 可以用类型变量 $X$ 指代第一个分量的值。如果 $K_2$ 不提到 $X$，可以把它缩写为 $K_1 times K_2$。以类型序对 ${Nat, Nat}$ 为例（它是两个类型放在一起，而不是值序对的那一个类型），可以为它指派多种 kind：$* times *$ 只说明它是一个类型序对；非常精确的 $Sg(Nat) times Sg(Nat)$ 说明它是两个分量都等于 Nat 的类型序对；也有介于二者之间的，例如 $Sigma X kk * . Sg(X)$ 说明第一个分量的 kind 为 $*$，第二个分量与第一个相同，而 $Sg(Nat) times *$ 说明第一个类型是 Nat，第二个是某个真类型；如此等等。

类似地，kind $Pi X kk K_1 . K_2$ 所归类的类型算子，接受一个 kind 为 $K_1$ 的参数 $X$，返回一个 kind 为 $K_2$ 的结果，其中 $K_2$ 可以依赖于参数 $X$。如果 $K_2$ 不提到 $X$，这个 kind 可以写作 $K_1 => K_2$。因此，类型上的恒等函数 $lambda X kk * . X$ 可能的 kind 包括熟悉的 $* => *$，也包括非常精确的 $Pi X kk * . Sg(X)$，后者说明：给定任何 kind 为 $*$ 的类型 $X$，该函数返回的结果都等于 $X$。其他可能的 kind 还有无穷多个，例如 $Sg(Nat) => Sg(Nat)$，它说明该函数可以应用于类型 Nat，并且返回的也是类型 Nat。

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

按照 $lS$ 的定义，kind 为 $Sg(T)$ 的每个类型也都是 kind 为 $*$ 的真类型。由此产生一个子 kind 关系：对任何类型 $T$ 都有 $Sg(T) <: *$。singleton kind 之间的子 kind 关系就是等价；子 kind 关系又按通常的方式提升到函数和序对的 kind 上，例如，函数 kind 在参数上是逆变的，在结果上是协变的。

*9.3.1　习题〔★〕*　语言 $lS$ 有子 kind 但没有子类型。如果加入子类型，并有 $Nat <: "Top"$，那么 kind $Sg(Nat)$ 与 $Sg("Top")$ 应当有什么关系？□

类型的良构性规则大多是带函数和序对的依赖类型 λ 演算（在这里应该说是依赖 kind 的 λ 演算）中的常见规则。不过，有五条规则值得单独说明。规则 K-Sub 是利用子 kind 关系的 subsumption 规则：具有较精确 kind 的类型，也可以当作具有较不精确 kind 的类型来使用。规则 K-SIntro 是 singleton kind 的引入规则：它允许为 kind 为 $*$ 的良构类型 $T$ 指派更精确的 singleton kind $Sg(T)$。

规则 K-Self1 和 K-Self2 与半透明和演算中的 M-Self1 和 M-Self2 目的相同，而 K-AbsSelf 对类型算子抽象的 kind 起类似的作用。在大多数类型系统中，这三条规则都是可容许的，但在这里，有了它们才能得到更精确的定型。例如，假设 $Y$ 是一个类型序对，即 $Y kk * times *$。现在考虑 kind $Sg(p1 Y) times Sg(p2 Y)$，它所归类的类型序对，第一个分量等于 $Y$ 的第一个分量，第二个分量等于 $Y$ 的第二个分量。无论语言是否包含类型的 η 等价（$lS$ 包含），$Y$ 本身都应当具有这个 kind。由规则 K-Self1 和 K-SIntro 可以得出 $Y : Sg(p1 Y) times *$，再由 K-Self2 和 K-SIntro 可以进一步证明 $Y : Sg(p1 Y) times Sg(p2 Y)$。

类似地，假设 $Z kk * => *$。kind $Pi X kk * . Sg(Z thin X)$ 归类所有这样的类型算子：给定类型参数 $X$，它们产生的结果与 $Z$ 作用于 $X$ 的结果相同。同样，$Z$ 本身具有这一性质，而证明它要用到规则 K-AbsSelf。

总之，这三条 Self 规则保证：类型的 η 展开具有的每一个 kind，类型本身也都具有。

规则 Q-Refl 到 Q-All 是带依赖的 λ 演算中的标准规则，它们保证定义等价是良构类型上的同余关系。规则 Q-SElim 是 singleton kind 的消去规则，使我们能够利用“某个类型具有 singleton kind”这一信息。规则 Q-Pair-Ext 和 Q-Ext 给出外延性：逐分量等价的序对是等价的，逐点等价的函数是等价的。最后，等价也有一条 subsumption 规则 Q-Sub，与定型的 subsumption 规则相对应。

加入 singleton kind 对等价的影响，比乍看起来要大。细心的读者可能已经注意到，类型等价的定义中没有函数应用的 β 归约规则，也没有归约序对投影的两条标准规则。Aspinall（1994）注意到，带 singleton 的语言有一个令人惊讶的事实：其他的消去规则可能会成为可容许的（即，如果前提可以用上面的规则证明，那么结论也可以）：#footnote[原书 Q-AppAbs 的前提中把 $K_11$ 误作 $K_1$、$T_2$ 的 kind 误作 $K_12$，这里已径改。——译者注]

$ (Gamma tack T_1 kk K_1 quad Gamma tack T_2 kk K_2) / (Gamma tack p1 {T_1, T_2} equiv T_1 kk K_1) quad ("Q-Beta-Fst") quad quad (Gamma tack T_1 kk K_1 quad Gamma tack T_2 kk K_2) / (Gamma tack p2 {T_1, T_2} equiv T_2 kk K_2) quad ("Q-Beta-Snd") $
$ (Gamma, X kk K_11 tack T_12 kk K_12 quad Gamma tack T_2 kk K_11) / (Gamma tack (lambda X kk K_11 . T_12) T_2 equiv sb(X, T_2) T_12 kk sb(X, T_2) K_12) quad ("Q-AppAbs") $

更重要的一点是，比较两个类型时所依据的 kind，可以决定它们是否等价。（前一点倒在其次，因为即使 β 等价不是可容许的，我们也会把它加进来。）类型并不具有唯一的 kind，一对类型可能在一个 kind 下等价，而在另一个 kind 下不等价。

例如，考虑类型上的恒等函数 $lambda X kk * . X$ 和常值函数 $lambda X kk * . Nat$。判断

$ (lambda X kk * . X) equiv (lambda X kk * . Nat) kk (* => *) $

无法证明。然而，由 subsumption，这两个函数也都具有 kind $Sg(Nat) => *$，而在这个 kind 下可以证明

$ tack (lambda X kk * . X) equiv (lambda X kk * . Nat) kk (Sg(Nat) => *) $

如果把它们看作只会应用于参数 Nat 的函数，那么二者的返回结果确实相同，都是 Nat。于是由外延性，这两个函数在 kind $Sg(Nat) => *$ 下等价。

利用这一结果和规则 Q-App，我们还可以证明

$ Y kk (Sg(Nat) => *) => * tack Y(lambda X kk * . X) equiv Y(lambda X kk * . Nat) kk * $

在这个等价判断中，两边对 β 归约和 η 归约而言都已经是正规形；$Y$ 本身也没有可以展开的明显定义。尽管如此，等价仍然是可判定的；下面就给出一个算法。

=== 高阶 kind 上的 singleton

在 $llet$ 中，上下文可以包含类型算子的定义，例如 $Y kk (* => *) = (lambda X kk * . X -> X)$。我们不能直接把这个定义表示为 $Y kk Sg(lambda X kk * . X -> X)$，因为 kind $Sg(T)$ 只对 kind 为 $*$ 的类型 $T$ 是良构的。

然而，利用外延性可以定义更一般的 singleton。例如，可以证明 kind

$ Pi X kk * . Sg(X -> X) $

归类所有在 kind $* => *$ 下与 $lambda X kk * . X -> X$ 等价的类型算子。

更一般地，只要 $T kk K$ 成立，就可以用派生形式定义一个 kind，归类在 kind $K$ 下与 $T$ 等价的类型，写作 $"S"(T kk K)$。同样，起归类作用的 kind 至关重要，因为函数 $lambda X kk * . X$ 应当具有 kind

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

图 9-9 按起归类作用的 kind $K$ 的大小，归纳地定义了带标签的 singleton kind $"S"(T kk K)$。kind 的大小定义如下：

$ "size"(*) & eq.def 1 \
  "size"(Sg(T)) & eq.def 2 \
  "size"(Sigma X kk K_1 . K_2) & eq.def 1 + "size"(K_1) + "size"(K_2) \
  "size"(Pi X kk K_1 . K_2) & eq.def 1 + "size"(K_1) + "size"(K_2) $

用归纳法容易证明，代换不影响 kind 的大小，因此图 9-9 中带标签的 singleton kind 是良定义的。

这些带标签的 singleton 的行为与预期完全一致。为了说明这一点，先给出 $lS$ 的一些基本事实。

*9.3.2　命题〔弱化〕*

+ 对任何 $lS$ 判断形式 $cal(J)$，若 $Gamma_1, Gamma_3 tack cal(J)$ 且 $Gamma_1, Gamma_2, Gamma_3 tack wf$，则 $Gamma_1, Gamma_2, Gamma_3 tack cal(J)$。
+ 若 $Gamma_1, X kk K, Gamma_2 tack cal(J)$ 且 $Gamma_1 tack L <: K$，则 $Gamma_1, X kk L, Gamma_2 tack cal(J)$。□

*9.3.3　命题〔代换〕*

+ 对任何判断形式 $cal(J)$，若 $Gamma_1, X kk K, Gamma_2 tack cal(J)$ 且 $Gamma_1 tack T kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) cal(J)$。
+ 若 $Gamma_1, X kk K, Gamma_2 tack S kk L$ 且 $Gamma_1 tack T equiv T' kk K$，则 $Gamma_1, sb(X, T) Gamma_2 tack sb(X, T) S equiv sb(X, T') S kk sb(X, T) L$。□

*9.3.4　命题〔有效性〕*

+ 若 $Gamma tack T kk K$，则 $"FV"(T) union "FV"(K) subset.eq dom(Gamma)$。
+ 若 $Gamma_1, Gamma_2 tack wf$，则 $Gamma_1 tack wf$ 且 $dom(Gamma_1) inter dom(Gamma_2) = emptyset$。
+ 若 $Gamma tack K$，则 $Gamma tack wf$。
+ 若 $Gamma tack T kk K$，则 $Gamma tack K$。
+ 若 $Gamma tack S equiv T kk K$，则 $Gamma tack S kk K$ 且 $Gamma tack T kk K$。□

现在可以考虑带标签的 singleton 本身的性质了。

*9.3.5　命题*　$sb(X, S)("S"(T kk K)) = "S"(sb(X, S) T kk sb(X, S) K)$。□

*证明*　对 $K$ 的大小作归纳。□

*9.3.6　命题〔带标签的 singleton〕*

+ 若 $Gamma tack T kk K$，则 $Gamma tack T kk "S"(T kk K)$。
+ 若 $Gamma tack S kk "S"(T kk K)$ 且 $Gamma tack T kk K$，则 $Gamma tack S equiv T kk K$。
+ 若 $Gamma tack S equiv T kk K$ 且 $Gamma tack K <: L$，则 $Gamma tack "S"(S kk K) <: "S"(T kk L)$。
+ 若 $Gamma tack T kk K$，则 $Gamma tack "S"(T kk K) <: "S"(T kk "S"(T kk K))$。□

*证明*　我们只给出第一部分的证明，对 $K$ 的大小作归纳。设 $Gamma tack T kk K$。

*情形* $K = *$，所以 $"S"(T kk K) = Sg(T)$。

于是由规则 K-SIntro，$Gamma tack T kk Sg(T)$。#footnote[原书此处误作 $Gamma tack S kk Sg(T)$。——译者注]

*情形* $K = Sg(S)$，所以 $"S"(T kk K) = Sg(T)$。

由命题 9.3.4(4)#footnote[原书此处误作 9.3.4(5)。——译者注]有 $Gamma tack Sg(S)$，所以对规则 WK-Sing 作反演，有 $Gamma tack S kk *$。因此 $Gamma tack Sg(S) <: *$，于是由 K-Sub 有 $Gamma tack T kk *$，再由 K-SIntro 有 $Gamma tack T kk Sg(T)$。

*情形* $K = Pi X kk K_1 . K_2$，所以 $"S"(T kk K) = Pi X kk K_1 . "S"(T thin X kk K_2)$。

由命题 9.3.4(4)#footnote[原书此处误作 9.3.4(5)。——译者注]和反演，有 $Gamma, X kk K_1 tack wf$，所以由命题 9.3.2(1) 和 K-App，$Gamma, X kk K_1 tack T thin X kk K_2$。由归纳假设，$Gamma, X kk K_1 tack T thin X kk "S"(T thin X kk K_2)$。于是由规则 K-AbsSelf，有 $Gamma tack T kk Pi X kk K_1 . "S"(T thin X kk K_2)$，这正是所要证明的。

*情形* $K = Sigma X kk K_1 . K_2$，所以 $"S"(T kk K) = "S"(p1 T kk K_1) times "S"(p2 T kk sb(X, p1 T) K_2)$。

由 K-Fst、K-Snd 和归纳假设，有 $Gamma tack p1 T kk "S"(p1 T kk K_1)$ 和 $Gamma tack p2 T kk "S"(p2 T kk sb(X, p1 T) K_2)$。因此，由规则 K-Self1 和 K-Self2 可得所要的结果。□

*9.3.7　习题〔★★〕*　证明命题 9.3.6 的第 2 部分。为什么需要额外的假设 $Gamma tack T kk K$？□

到了这一步，不难证明各条 Beta 规则是可容许的，因为借助带标签的 singleton 有一个自然的证明。

*9.3.8　习题〔★★，推荐〕*　证明规则 Q-Beta-Fst、Q-Beta-Snd 和 Q-AppAbs 是可容许的。□

Aspinall（1994）采用了一种略有不同的方法来形式化带 singleton 的语言。他的语言 $lambda_(<= {})$ 只包含一种限制很严的外延性，因此无法使用这里对带标签的 singleton 的编码，只好把带标签的 singleton 作为原始的语言构造。#footnote[更确切地说，Aspinall 研究的是带 singleton 类型的语言中的项等价，但这些思想同样适用于带 singleton kind 的类型等价。]这样，命题 9.3.6 中的那些性质就成了描述这些原始 singleton 行为的公理。在这种表述中，要保证存在主 kind，命题 9.3.6(4) 是必需的；否则

$ * :> "S"(Nat kk *) :> "S"(Nat kk "S"(Nat kk *)) :> "S"(Nat kk "S"(Nat kk "S"(Nat kk *))) :> dots.c $

就会是一个无穷序列，给出 Nat 的越来越精确的 kind。

把带标签的 singleton 作为原始构造，有一个有趣的结果：Aspinall 可以把等价判断 $Gamma tack S equiv T kk K$ 定义为判断 $Gamma tack S kk "S"(T kk K)$ 的语法糖，而不需要另外用一组规则来定义等价判断。

不依赖外延性，而把带标签的 singleton 作为原始构造，缺点是最精确的归类者可能会很大。例如，在 Aspinall 风格的系统中，$lambda X kk * . lambda Y kk * . X$ 的最精确 kind 会是

$ "S"((lambda X kk * . lambda Y kk * . X) kk Pi X kk * . "S"((lambda Y kk * . X) kk (Pi Y kk * . "S"(X kk *)))) $

而不是 $lS$ 中的

$ Pi X kk * . Pi Y kk * . Sg(X) $

不过优势也并不全在一边：$"S"(Z kk * => * => *)$ 看来就比 $lS$ 中的 kind $Pi Y_1 kk * . Pi Y_2 kk * . Sg(Z thin Y_1 thin Y_2)$ 简单。

=== 算法式类型等价

图 9-10 给出了良 kind 的 $lS$ 类型之间等价的算法式版本，其总体框架与 $llet$ 和 $lLM$ 的非常相似。

首先，有一个计算“自然 kind”的判断，它类似于图 9-7 中计算模块自然接口的判断。自然 kind 是不使用 singleton 引入规则所能得到的最精确的 kind；如果一个类型的自然 kind 是 singleton $Sg(T)$，它就以 $T$ 为定义。

算法式等价关系对起归类作用的 kind 归纳定义：比较类型算子时，把两边都应用于一个新变量（以确定它们是否逐点等价）；比较类型序对时，逐分量地比较；对于 kind 为 $*$ 的类型，先作头正规化，再按与前面非常相似的方式作结构比较。最后，具有 singleton kind 的类型很容易比较，因为算法有一个前提条件：两个类型确实具有比较时所依据的那个 kind。任何两个 kind 为 $Sg(T)$ 的类型都等价于 $T$，因而彼此等价。

如果看作以 $Gamma$、$S$ 和 $T$ 为输入的算法，结构等价判断既比较 $S$ 和 $T$，又确定 $S$ 的自然 kind。这个 kind 只有一个用途：在比较两个不可归约的应用时，确定应当依据哪个 kind 来比较它们的参数。

最后，还需要一个 kind 等价算法，因为 kind 可以包含类型，所以两个 kind 可以等价而不相同。#footnote[原书图 9-10 中第二投影的自然 kind 规则的结论误作 $p2 T_2$，kind 等价的 $Pi$、$Sigma$ 规则的第一个前提误作 $K_1 peq K_2$，这里已径改。——译者注]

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

对于良构的类型，这个等价算法是正确的，也是终止的：

*9.3.10　事实*　设 $Gamma tack S kk K$ 且 $Gamma tack T kk K$。那么 $Gamma atk S peq T kk K$ 当且仅当 $Gamma tack S equiv T kk K$。此外，判断 $Gamma atk S peq T kk K$ 总是可判定的（即，无论 $S$ 和 $T$ 是否等价，证明搜索都会终止）。□

这个等价算法的正确性并不显然。第 6 章提出的方法不能直接套用，因为我们没有先验的理由相信算法式等价是对称的和传递的。问题出在规则的“不对称性”上。结构等价判断 $Gamma atk S seq T arrow.t K$ 在推进过程中顺便计算 $S$ 的自然 kind $K$，但它本来同样可以计算 $T$ 的自然 kind。虽然事后可以证明这两个自然 kind 是等价的，这并不保证算法不受影响：归类者中的 kind 最终会进入上下文，可能影响后续弱头正规化的进程，而这先验地可能导致不同的答案，或者影响终止性。

如果不能直接证明算法是对称的或传递的，那么照 $llet$ 的方式定义的逻辑等价关系，也就不能直接证明是对称的或传递的。然而，Stone 和 Harper（2000；2005）证明，可以用 Kripke 逻辑关系的变体来证明一些密切相关的算法的正确性，并由此推出上述算法的正确性。

=== 阶段分离

$lLM$ 向语言中加入了二等模块，语言中实体的种类也随之增加：除了原有的项、类型和 kind，又有了模块和接口。有趣的是，模块和接口有时可以拆解开来，只用项、类型和 kind 表达。有些 Standard ML 编译器（Petersen、Cheng、Harper 和 Stone，2000；Shao，1997，1998）甚至就用这种技术来实现模块。

如果模块系统满足第 8 章讨论过的阶段区分，即模块中的类型只能依赖于其他类型，就可以作这种翻译。$lLM$ 看起来违反了这一要求，因为类型 $!W$ 可能涉及项值。类似地，函子应用 $M_1 thin M_2$ 可以产生包含类型的模块，而从语法上看，结果依赖于整个 $M_2$，其中又可以包含项。

然而，正如 Harper、Mitchell 和 Moggi（1990）所指出的，类型对模块中的项的这种依赖只是假象。类型中对模块的引用，其实只涉及该模块的类型分量，其余一切都无关紧要。类似地，在函子应用 $M_1 thin M_2$ 中，返回的类型只依赖于 $M_1$ 中定义的类型和 $M_2$ 中定义的类型；这些模块中的项不可能影响结果中的类型。

因此，每个模块都可以拆成类型部分和项部分，这里分别称为模块的*静态*部分和*动态*部分；前者可以表示为一个类型（kind 可能是高阶的），后者可以表示为一个项（可能是多态的）。

包含许多类型和许多值的模块，会拆成一组类型（不要与项元组的类型混淆）和一组值。相应地，函子应用也可以拆成两部分：一个是类型的应用，即函子的类型部分应用于参数的类型部分；另一个是多态项的应用，即函子的项部分先后应用于参数的类型部分和项部分。例如，函子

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

就产生类型而言，它的行为可以用类型算子 $lambda X kk * . X times X$ 来刻画，因为 `diag` 从参数中取得一个类型，在结果中返回相应的序对类型。类似地，就产生项而言，`diag` 的行为可以刻画为多态抽象 $lambda X kk * . lambda x : X . {x, x}$，表示它从参数中取得一个类型以及该类型的一个项，返回一个序对值。

接口也可以相应地拆成两部分：一个是归类模块静态部分的 kind，另一个是归类模块动态部分的类型。例如，规约

$ "diag" : (Pi m : (Sigma m' : mb(*) . mb(!m')) . (Sigma m'' : mb(* = !m.1 times !m.1) . mb(!m''))) $

可以拆成两个规约，分别针对 `diag` 的静态部分和动态部分：

$ "diag"_s kk Pi X kk * . Sg(X times X) $

和

$ "diag"_d : forall X kk * . X -> "diag"_s (X) $

经过阶段分离，$lLM$ 接口中的等式就变成了 singleton kind。

图 9-11 给出了从 $lLM$ 到 $lS$ 的形式化翻译。#footnote[原书图 9-11 中 $pd(mb(t))$ 误作 $v$，函子的两条翻译中 $Xm$ 的绑定误用 $:$，项应用与类型应用的两条翻译写反，这里已径改。——译者注]为简单起见，这个翻译始终让每个模块和每个接口都既有静态部分又有动态部分。而 $lLM$ 有只含项或只含类型的原始模块，所以对于只含一个类型的模块，翻译用某个类型 $T_0$ 的任意一个项 $t_0$ 来表示动态部分（$t_0$ 的一个显然的选择是 Unit 类型的值）；对于只含一个项的模块，则用 kind 为 $K_0$ 的任意一个类型 $S_0$ 来表示静态部分。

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

此外，我们假定每个模块变量 $m$ 都有对应的类型变量 $Xm$ 和项变量 $xm$。无论 $m$ 在原来的代码中绑定到什么，$Xm$ 和 $xm$ 都分别绑定到其静态部分和动态部分。

图 9-11 首先定义 $ps(M)$，它是一个类型表达式，包含模块 $M$ 中的所有类型。大多数情形都很直接。模块变量 $m$ 的静态部分就是相应的类型变量 $Xm$；包含类型 $T$ 的模块，静态部分就是 $T$ 本身，或者更确切地说，是 $T$ 的翻译，其中已不再出现模块（见下文）。对模块序对作第一或第二投影，所得的静态部分就是该序对静态部分的第一或第二投影。应用的静态部分，就是把两个静态部分作应用。

密封模块的静态部分定义为底层模块的静态部分；$lLM$ 的各种构造中，只有 generative 密封在 $lS$ 中没有直接的对应物。$lS$ 语言没有抽象机制，也没有简单的办法向其类型等式理论中加入 generative 构造。不过，由于密封没有动态效果，可以取一个良构的 $lLM$ 项，擦除其中所有的密封，得到一个良类型且行为等价的项。基于阶段分离的 $lLM$ 实现，通常先在 $lLM$ 中作类型检查，以保证抽象得到遵守，然后在阶段分离的同时擦除密封。

模块 $M$ 的动态部分 $pd(M)$ 的定义与此类似。函子的动态部分既以参数的静态部分为参数，也以参数的动态部分为参数，因为函子返回的值既可以依赖于参数中的类型，也可以依赖于参数中的值。于是，模块应用变成先作相应的多态实例化，再作一次应用。

模块接口 $I$ 的静态部分 $ps(I)$ 是一个 kind，它描述任何满足 $I$ 的模块中的类型。透明接口中的等式用 singleton kind 来描述。

模块接口的动态部分更有意思。模块中的值，有时只能借助该模块中的类型来描述。例如，考虑接口为 $Sigma m : mb(*) . mb(!m)$ 的模块（包含一个抽象类型以及该类型的一个值）。阶段分离之后，对它的动态部分只能这样描述：其中有一个值，而该值的类型包含在同一模块的静态部分中。因此，接口的动态部分 $pd(I)(T_s)$ 既要借助接口 $I$ 来定义，也要借助某个满足 $I$ 的模块的静态部分 $T_s$。凡是需要接口的动态部分的地方，都能得到这样的静态部分。例如，参数接口为 $I$ 的函子模块，其动态部分定义为一个多态函数，它依次需要两样东西：$Xm$，即函子参数的静态部分；以及静态部分为 $Xm$ 的模块的一个有效动态部分，即类型为 $pd(I)(Xm)$ 的一个值。

回忆一下，模块应用的静态部分就是把两个静态部分作应用。因此，在计算接口 $Pi m : I_1 . I_2$ 的动态部分时，我们知道函子返回的模块满足接口 $I_2$，并且其静态部分就是该函子的静态部分应用于函子参数的静态部分。于是，动态部分所返回的值，类型为 $pd(I_2)(T_s thin Xm)$，其中 $T_s$ 是整个函子的静态部分。

类似地，如果一个模块序对的接口为 $Sigma m : I_1 . I_2$，静态部分为 $T_s$，那么两个分量的静态部分分别是 $p1 T_s$ 和 $p2 T_s$。此外，由于 $I_2$ 可能包含 $m$ 的自由出现，其动态部分可能提到 $Xm$。$Xm$ 代表模块第一个分量的静态部分（即其中的类型），所以可以把它替换为 $p1 T_s$。对于 $xm$ 则不需要类似的代换，因为 $I_2$ 的动态部分仍然是一个类型，不可能包含项变量。

类型的翻译 $tr(T)$ 非常简单。阶段分离之所以可行，是因为类型中对模块的引用只涉及模块中的类型。因此，可以把所有形如 $!W$ 的模块投影都替换为 $W$ 的静态部分 $ps(W)$。类似地，翻译项时，要遍历该项，翻译其中所有的类型，并把每一个从模块中投影出值的 $!M$ 替换为 $M$ 的动态部分。

翻译上下文时，翻译其中的类型，保留 kind 不动（因为 $lLM$ 的 kind 不含类型、项或变量），并把关于模块变量 $m$ 的每个假设替换为关于两个相应变量 $Xm$ 和 $xm$ 的假设。

*9.3.11　习题〔★★，推荐〕*　计算 `diag` 函子的 $lLM$ 定义的静态部分和动态部分。它们与上面给出的直观翻译有何不同？□

可以证明，这一变换把良构的 $lLM$ 代码变为良构的 $lS$ 代码。为了区分 $lLM$ 和 $lS$ 这两个语言中的证明，我们分别写 $tLM$ 和 $tS$。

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

由归纳假设，$tr(Gamma), Xm kk ps(I_1), xm : pd(I_1)(Xm) tS ps(I_2)$。考察 $lS$ 可知，项变量对 kind 的良构性没有影响，所以有 $tr(Gamma), Xm kk ps(I_1) tS ps(I_2)$，因而 $tr(Gamma) tS Sigma Xm kk ps(I_1) . ps(I_2)$。也就是说，$tr(Gamma) tS ps(Sigma m : I_1 . I_2)$。

同样由归纳假设，$tr(Gamma), Xm kk ps(I_1), xm : pd(I_1)(Xm), Y_2 kk ps(I_2) tS pd(I_2)(Y_2) kk *$，其中 $Y_2$ 是新的。由于项变量对类型的良构性没有影响，再由命题 9.3.2(1)，有 $tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)), Xm kk ps(I_1), Y_2 kk ps(I_2) tS pd(I_2)(Y_2) kk *$。由命题 9.3.3(1)，$tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)), Y_2 kk sb(Xm, p1 Y) ps(I_2) tS sb(Xm, p1 Y) pd(I_2)(Y_2) kk *$。由引理 9.3.12 和命题 9.3.3(1)，$tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)) tS sb(Xm, p1 Y) pd(I_2)(p2 Y) kk *$。也就是说，$tr(Gamma), Y kk (Sigma Xm kk ps(I_1) . ps(I_2)) tS pd(Sigma m : I_1 . I_2)(Y) kk *$。

*情形* M-Self2：$Gamma tLM W : I_1 times I_2$，因为 $Gamma tLM W : Sigma m : I_1 . I'_2$ 且 $Gamma tLM W.2 : I_2$。

由归纳假设，$tr(Gamma) tS ps(W) kk Sigma Xm kk ps(I_1) . ps(I'_2)$ 且 $tr(Gamma) tS p2 ps(W) kk ps(I_2)$。于是由规则 K-Self2，$tr(Gamma) tS ps(W) kk ps(I_1) times ps(I_2)$。也就是说，$tr(Gamma) tS ps(W) kk ps(I_1 times I_2)$。类似地，由归纳假设，有 $tr(Gamma) tS pd(W) : pd(I_1)(p1 ps(W)) times ...$ 以及 $tr(Gamma) tS p2 pd(W) : pd(I_2)(p2 ps(W))$。由于 $lS$ 没有子类型，并且可以证明项在等价意义下具有唯一的类型，由此可得 $tr(Gamma) tS pd(W) : pd(I_1)(p1 ps(W)) times pd(I_2)(p2 ps(W))$。也就是说，$tr(Gamma) tS pd(W) : pd(I_1 times I_2)(ps(W))$。□

阶段分离变换可以有许多变体。此外，也可以不依赖 singleton kind，而在阶段分离的过程中消除类型定义。Standard ML 的 FLINT 编译器（Shao，1998）采用的就是这种方法。

如果修改源语言 $lLM$，让 $Pi$ 接口在其定义域上是逆变的，那么为了让翻译结果通过类型检查，要么需要在 $lS$ 中加入一种有限形式的子类型（在已有的子 kind 之外），要么需要插入显式的类型强制转换（Breazu-Tannen、Coquand、Gunter 和 Scedrov，1991）。Standard ML 的 TILT 编译器（Petersen、Cheng、Harper 和 Stone，2000）采用的是后一种方法。

*9.3.14　习题〔★★，推荐〕*

+ 假设我们向 $lLM$ 中加入形如 $"let" m = M "in" t$ 的项，从而可以在项中局部地定义模块。能否扩展阶段分离算法来处理这样的项？
+ 假设我们在模块层次上向 $lLM$ 中加入条件表达式 $"if" t "then" M "else" M'$。能否扩展阶段分离算法来处理这样的模块？□

*9.3.15　习题〔★★★★，↛〕*　形式化地规定一种方法，由 $lLM$ 输入得到优化程度更高的相应 $lS$ 代码。例如，在 $lLM$ 中编码的 `diag` 函子，或许可以像最初设想的那样拆成 $lambda X kk * . X times X$ 和 $lambda X kk * . lambda x : X . {x, x}$。仿照定理 9.3.13，验证你的优化保持代码的良构性。□

== 9.4　注记 <atapl-9-4>

大多数基于 λ 演算的系统，其实现都允许原始定义。例如，AUTOMATH 系统（de Bruijn，1980；van Daalen，1980）就离不开定义，Coq（Barras et al.，1997）等现代系统也是如此。与系统 $llet$ 关系最直接的是 Severi 和 Poll（1994）的工作，他们研究了一个在所有层次上都支持原始定义的纯类型系统。他们指出，即使语言不包含以某类对象（例如 kind）为参数的算子，人们也可能希望允许对这类对象作原始定义。他们的可判定性证明并不基于逻辑关系，而是定义了一条实现 β-δ 归约的重写规则，并证明它是合流的和强正规化的。

关于模块系统理论的许多参考文献，见第 8 章；$lLM$ 的表述与 Lillibridge（1997）以及 Dreyer、Crary 和 Harper（2003）的表述最为相似。

Aspinall（1994）提出，如果把类型看作程序规约，那么用 singleton 类型就可以写出非常具体的规约。例如，不仅可以要求某个函数把自然数映为自然数，还可以要求它计算阶乘：只需规定这个函数属于某个 singleton 类型，即由所有与阶乘的某个参考实现等价的项构成的类型。他给出了一个带标签的 singleton 类型系统，具有 β 等价以及对 λ 抽象的一种有限形式的外延性。Stone 和 Harper（2000）证明了一个本质上等价于 $lS$ 的系统的可判定性，后来又简化了证明（Stone 和 Harper，2005）。对于同时具有 singleton 和外延性的系统，Coquand、Pollack 和 Takeyama（2003）采用另一种方法来判定等价：他们的算法先作 η 展开并展开定义，然后按 β 等价作比较。

Courant（2002）研究了一个有带标签的 singleton 类型、但完全没有外延性原则的系统。这时等价依赖于定型上下文，但不依赖于比较时所依据的归类者，因而可以用更传统的方法处理等价：定义一个与 Severi 和 Poll 所用关系类似的重写关系，证明它是合流的和强正规化的。
