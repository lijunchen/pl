#import "figures/rules.typ": added, derivation, elided, grammar, infer, rule-figure, section

= 第 16 章　子类型的元理论 <tapl-16>

上一章为带子类型的简单类型 λ 演算给出的定义无法直接用于实现。#footnote[本章研究的演算是带子类型（图 15-1）和记录（图 15-3）的简单类型 λ 演算，对应的 OCaml 实现为 `rcdsub`。§16.3 还涉及布尔值和条件表达式（图 8-1），该节的 OCaml 实现为 `joinsub`。§16.4 将讨论扩展到 `Bot`，对应的实现为 `bot`。]与此前见过的演算不同，这个系统的规则并非*语法制导*——不能仅靠“自下而上阅读”便得到类型检查算法。症结主要在于定型关系中的 subsumption 规则（T-Sub）和子类型关系中的传递性规则（S-Trans）。

T-Sub 的问题在于，其结论中的项只由单个元变量 $t$ 给出：
$ frac(Gamma tack.r t : S quad S "<:" T, Gamma tack.r t : T) quad ("T-Sub") $
其余每条定型规则都规定了项的某种特定形式——例如 T-Abs 只适用于 λ 抽象，T-Var 只适用于变量，依此类推——而 T-Sub 却可应用于*任何*形式的项。这意味着，给定一个待求类型的项 $t$，总有两条规则可试：T-Sub，以及结论与 $t$ 的形状相符的那条规则。

S-Trans 的问题出于同一原因——它的结论与所有其他规则的结论都有重叠。
$ frac(S "<:" U quad U "<:" T, S "<:" T) quad ("S-Trans") $
由于 $S$ 与 $T$ 都是单独的元变量，任何子类型判断的推导都有可能以 S-Trans 收尾。因此，若朴素地“自下而上”实现子类型规则，遇到待检查是否满足子类型关系的两个类型时，便无从判断应当尝试这条规则，还是尝试另一条结论更具体且也匹配二者的规则。

S-Trans 还有另一个问题：它的两个前提都提到了未在结论中出现的元变量 $U$。若朴素地自下而上阅读这条规则，就得先*猜测*某个类型 $U$，再设法证明 $S "<:" U$ 与 $U "<:" T$。由于可供猜测的 $U$ 有无穷多个，这种策略希望渺茫。

S-Refl 的结论同样与其他子类型规则的结论重叠。这带来的问题不如 T-Sub 和 S-Trans 严重：自反性规则没有前提，只要匹配待证的子类型判断，便可立即成功。尽管如此，它仍是这组规则并非语法制导的又一原因。

解决上述所有问题的办法，是用两个新关系来替代原有的普通（即*声明式*）子类型关系与定型关系，分别称为*算法式子类型*关系和*算法式定型*关系，其推理规则均为语法制导。随后，我们证明原有的子类型关系与定型关系实际上与算法式表述一致，从而说明这一替换的合理性：判断 $S "<:" T$ 可由算法式子类型规则推出，当且仅当它可由声明式规则推出；一个项在算法式定型规则下可定型，当且仅当它在声明式定型规则下可定型。

§16.1 建立算法式子类型关系，§16.2 建立算法式定型关系。§16.3 处理 `if...then...else` 等多分支构造带来的特殊类型检查问题——它们需要额外的结构（即子类型关系中最小上界，也就是 *join* 的存在性）。§16.4 考察最小类型 `Bot`。

== 16.1　算法式子类型 <tapl-16-1>

#let rc(a, c, i, n) = $lr(\{#a : #c^(#i in 1..#n)\})$
#let recsub(a) = if a == none {
  $frac(lr(\{l_i^(i in 1..n)\}) subset.eq lr(\{k_j^(j in 1..m)\}) quad k_j = l_i => S_j "<:" T_i, rc(k_j,S_j,j,m) "<:" rc(l_i,T_i,i,n))$
} else {
  $frac(lr(\{l_i^(i in 1..n)\}) subset.eq lr(\{k_j^(j in 1..m)\}) quad k_j = l_i => #h(0.4em) #a S_j "<:" T_i, #a rc(k_j,S_j,j,m) "<:" rc(l_i,T_i,i,n))$
}
#let alg = text("⊢▶")

实现任何带子类型的语言，关键一环都是检查一个类型是否为另一类型子类型的算法。例如，当类型检查器遇到应用 $t_1 space t_2$，其中 $t_1$ 具有类型 $T arrow U$ 而 $t_2$ 具有类型 $S$ 时，便会调用这一子类型检查器。它的任务是判定 $S "<:" T$ 能否由图 15-1 和图 15-3 的子类型规则导出。具体做法是检查 $(S, T)$ 是否属于另一个关系，记作 $alg S "<:" T$（“$S$ 在算法意义上是 $T$ 的子类型”）：该关系的定义方式使我们只需依循类型的结构即可判定成员资格，且它包含的类型对与普通子类型关系完全相同。声明式关系与算法式关系的关键差别在于，后者去掉了 S-Trans 和 S-Refl 规则。

首先，我们需要对声明式系统稍作重组。如 §15.2 所见，涉及深度、宽度与置换子类型组合的记录子类型推导，必须借助传递性来“粘合”在一起。因此，在去掉 S-Trans 之前，必须先*添加*一条将深度、宽度和置换子类型合为一体的规则：

$ display(recsub(#none)) quad ("S-Rcd") $

*16.1.1　引理*　若 $S "<:" T$ 可由包含 S-RcdDepth、S-RcdWidth 和 S-RcdPerm（而不含 S-Rcd）的子类型规则推出，则它也可由 S-Rcd（而不用 S-RcdDepth、S-RcdWidth 或 S-RcdPerm）推出，反之亦然。□

*证明*　直接对推导作归纳。□

引理 16.1.1 表明，可以删去规则 S-RcdDepth、S-RcdWidth 和 S-RcdPerm，代之以 S-Rcd。图 16-1 汇总了所得的系统。

#rule-figure("16-1", [带记录的子类型关系（紧凑形式）], [$-> {} "<:"$], basis: [扩展图 15-1 和图 15-3])[
$ S "<:" S quad ("S-Refl") $
$ frac(S "<:" U quad U "<:" T, S "<:" T) quad ("S-Trans") $
$ S "<:" "Top" quad ("S-Top") $
$ frac(T_1 "<:" S_1 quad S_2 "<:" T_2, S_1 arrow S_2 "<:" T_1 arrow T_2) quad ("S-Arrow") $
$ #added[$display(recsub(#none))$] quad ("S-Rcd") $
]

接下来证明，在图 16-1 的系统中，自反性与传递性规则都是非必需的。

*16.1.2　引理*

+ 对每个类型 $S$，不用 S-Refl 也可推导出 $S "<:" S$。
+ 若 $S "<:" T$ 可推导，则不用 S-Trans 也可推导出它。□

*证明*　留作习题〔推荐，★★★〕。□

*16.1.3　习题〔★〕*　若加入类型 `Bool`，这些性质会有何变化？□

由此便得到算法式子类型关系的定义。

*16.1.4　定义*　*算法式子类型*关系是类型之间对图 16-2 的规则封闭的最小关系。□

#rule-figure("16-2", [算法式子类型], [$-> {} "<:"$])[
#section[算法式子类型][$alg S "<:" T$]
$ alg S "<:" "Top" quad ("SA-Top") $
$ display(recsub(alg)) quad ("SA-Rcd") $
$ frac(alg T_1 "<:" S_1 quad alg S_2 "<:" T_2, alg S_1 arrow S_2 "<:" T_1 arrow T_2) quad ("SA-Arrow") $
]

我们称这些算法式规则是*可靠的*，因为凡可由算法式规则推出的判断，也能由声明式规则推出（算法式规则并未证明任何新东西）；称它们是*完备的*，因为凡可由声明式规则推出的判断，也能由算法式规则推出（算法式规则足以证明此前能证明的一切）。

*16.1.5　命题〔可靠性与完备性〕*　$S "<:" T$ 当且仅当 $alg S "<:" T$。□

*证明*　两个方向均对推导作归纳，各用到前面两条引理之一。□

现在，由于这些算法式规则是语法制导的，可以直接将它们读作检查算法式子类型关系（从而也是声明式子类型关系）的算法。若采用更常见的伪代码记法，该算法如下所示：

```
subtype(S, T) =
  若 T = Top，返回 true
  否则若 S = S₁→S₂ 且 T = T₁→T₂，
    返回 subtype(T₁, S₁) ∧ subtype(S₂, T₂)
  否则若 S = {kⱼ:Sⱼ}ⱼ₌₁…ₘ 且 T = {lᵢ:Tᵢ}ᵢ₌₁…ₙ，
    返回 {l₁,…,lₙ} ⊆ {k₁,…,kₘ}
      ∧ 对每个 i，存在 j ∈ 1..m 使 kⱼ = lᵢ 且 subtype(Sⱼ, Tᵢ)
  否则返回 false
```

第 17 章给出了这个算法的具体 ML 实现。

最后，还需验证算法式子类型关系对应的检查过程是*全的*（总会终止）——也就是说，对任意一对输入，由算法式规则导出的递归函数 `subtype` 都会在有限时间内返回 `true` 或 `false`。

*16.1.6　命题〔终止性〕*　若 $alg S "<:" T$ 可推导，则 `subtype(S, T)` 返回 `true`；否则 `subtype(S, T)` 返回 `false`。□

此命题结合算法式规则的可靠性与完备性，实质上就断言了 `subtype` 函数是声明式子类型关系的*判定过程*。

*证明*　直接对 $alg S "<:" T$ 的推导作归纳，易证第一项断言。反过来，若 `subtype(S, T)` 返回 `true`，也不难验证 $alg S "<:" T$。因此，为证明第二项断言，只需说明 `subtype(S, T)` 总会返回*某个*结果，即不可能发散。观察可知，输入类型对 $S$ 与 $T$ 的大小之和，总是严格大于算法发起的任一递归调用中两参数的大小之和。由于这一和值恒为正，故不可能出现无穷的递归调用序列。□

读者或许会问：若干脆把算法式子类型定义当作正式定义，根本不提声明式版本，能否省去本节的全部工作？答案是有条件的“可以”。如果愿意，定义演算时固然可以采用算法式定义作为正式定义。然而这实际上省不了多少功夫，因为要证明（依赖于子类型关系的）定型关系性质良好，就必须知道子类型关系是自反且传递的，而这些证明所需的工作与我们刚才所做的大致相同。（另一方面，语言定义确实常常采用定型关系的算法式表述，我们将在第 19 章看到一个例子。）

== 16.2　算法式定型 <tapl-16-2>

处理好子类型关系之后，我们还要以同样的方式处理定型关系。如#link(<tapl-16>)[本章开头]所见，唯一非语法制导的定型规则是 T-Sub，因此它正是需要处理的规则。与上一节的 S-Trans 一样，我们不能直接删去 subsumption 规则，而须先考察它在定型的哪些环节起着关键作用，再充实其余定型规则，以更符合语法制导的方式实现同样的效果。

显然，subsumption 的一个关键作用是弥合函数期待的类型与实参实际类型之间的差异。下面这样的项
```
(λr:{x:Nat}. r.x) {x=0,y=1}
```
若没有 subsumption 就不可定型。

也许出人意料，这竟是 subsumption 在定型中起关键作用的*唯一*场合。在定型证明中用到 subsumption 的其他所有情形下，同一判断都可由另一棵推导树得证——只需将此次 subsumption 沿树向下移向树根，从而将其“推迟”。为理解其中缘由，不妨拿含 subsumption 的定型推导做些试验：逐一考察每条定型规则，思考当以该规则收尾的推导中某个直接子推导以 T-Sub 收尾时，应当如何重排整棵推导。

例如，设给定一棵以 T-Abs 收尾的定型推导，其直接子推导以 T-Sub 收尾：

#derivation(
  infer($Gamma tack lambda x : S_1 . s_2 : S_1 -> T_2$, name: [T-Abs],
    infer($Gamma, x : S_1 tack s_2 : T_2$, name: [T-Sub],
      elided($Gamma, x : S_1 tack s_2 : S_2$), elided($S_2 "<:" T_2$)))
)

这样的推导可以重排，使 subsumption 用在抽象规则*之后*，从而得出相同结论：

#derivation(
  infer($Gamma tack lambda x : S_1 . s_2 : S_1 -> T_2$, name: [T-Sub],
    infer($Gamma tack lambda x : S_1 . s_2 : S_1 -> S_2$, name: [T-Abs], elided($Gamma, x : S_1 tack s_2 : S_2$)),
    infer($S_1 -> S_2 "<:" S_1 -> T_2$, name: [S-Arrow],
      infer($S_1 "<:" S_1$, name: [S-Refl]), elided($S_2 "<:" T_2$)))
)

更有意思的情形是应用规则 T-App。它有两个子推导，任一个都可能以 T-Sub 收尾。先看 subsumption 出现在左子推导末尾的情形：

#derivation(
  infer($Gamma tack s_1 thin s_2 : T_12$, name: [T-App],
    infer($Gamma tack s_1 : T_11 -> T_12$, name: [T-Sub],
      elided($Gamma tack s_1 : S_11 -> S_12$), elided($S_11 -> S_12 "<:" T_11 -> T_12$)),
    elided($Gamma tack s_2 : T_11$))
)

由上一节的结论，可假定 $S_11 arrow S_12 "<:" T_11 arrow T_12$ 的推导既不以 S-Refl 也不以 S-Trans 收尾。鉴于其结论的形式，最后一条规则便只能是 S-Arrow：

#derivation(
  infer($Gamma tack s_1 thin s_2 : T_12$, name: [T-App],
    infer($Gamma tack s_1 : T_11 -> T_12$, name: [T-Sub],
      elided($Gamma tack s_1 : S_11 -> S_12$),
      infer($S_11 -> S_12 "<:" T_11 -> T_12$, name: [S-Arrow], elided($T_11 "<:" S_11$), elided($S_12 "<:" T_12$))),
    elided($Gamma tack s_2 : T_11$))
)

改写以消去这次 T-Sub 会产生一个有趣的效果：

#derivation(
  infer($Gamma tack s_1 thin s_2 : T_12$, name: [T-Sub],
    infer($Gamma tack s_1 thin s_2 : S_12$, name: [T-App],
      elided($Gamma tack s_1 : S_11 -> S_12$),
      infer($Gamma tack s_2 : S_11$, name: [T-Sub], elided($Gamma tack s_2 : T_11$), elided($T_11 "<:" S_11$))),
    elided($S_12 "<:" T_12$))
)

原来 S-Arrow 的右子推导（$S_12 "<:" T_12$）被推到了整棵树的底部，在那里由一次新的 T-Sub 提升整个应用节点的类型。另一方面，原来 T-App 的右子推导（$Gamma tack s_2 : T_11$）则被*向上*推入了实参 $s_2$ 的新 T-Sub 推导之中，与 S-Arrow 的左子推导（$T_11 "<:" S_11$）一起先将 $s_2$ 的类型从 $T_11$ 提升到 $S_11$。

现在改设待移动的 T-Sub 出现在 T-App 右子推导的末尾：

#derivation(
  infer($Gamma tack s_1 thin s_2 : T_12$, name: [T-App],
    elided($Gamma tack s_1 : T_11 -> T_12$),
    infer($Gamma tack s_2 : T_11$, name: [T-Sub], elided($Gamma tack s_2 : T_2$), elided($T_2 "<:" T_11$)))
)

对这次 T-Sub，我们唯一能做的便是将其移入左子推导——这在一定程度上逆转了前一项变换：

#derivation(
  infer($Gamma tack s_1 thin s_2 : T_12$, name: [T-App],
    infer($Gamma tack s_1 : T_2 -> T_12$, name: [T-Sub],
      elided($Gamma tack s_1 : T_11 -> T_12$),
      infer($T_11 -> T_12 "<:" T_2 -> T_12$, name: [S-Arrow], elided($T_2 "<:" T_11$), infer($T_12 "<:" T_12$, name: [S-Refl]))),
    elided($Gamma tack s_2 : T_2$))
)

由此可见，用于提升应用结果类型的 subsumption 可以越过 T-App 向下移动，但用于匹配实参类型与函数定义域类型的 subsumption 却无法消去。它可以从一个前提挪到另一个前提——既可以提升实参类型以匹配函数定义域，也可以提升函数类型（通过降低其参数类型）使之期待我们实际打算传入的实参类型——但我们无法彻底摆脱 subsumption。这一观察恰与我们前面的直觉吻合：这种用于弥合类型差异的 subsumption，正是赋予该系统表达能力的关键所在。

另一种需要考虑的情形是：推导的最后一条规则是 subsumption，且其直接子推导也以 subsumption 收尾。此时可将相邻的两次 subsumption 合并为一次——也就是说，任意如下形式的推导

#derivation(
  infer($Gamma tack s : T$, name: [T-Sub],
    infer($Gamma tack s : U$, name: [T-Sub],
      elided($Gamma tack s : S$), elided($S "<:" U$)),
    elided($U "<:" T$))
)

都可改写为：

#derivation(
  infer($Gamma tack s : T$, name: [T-Sub],
    elided($Gamma tack s : S$),
    infer($S "<:" T$, name: [S-Trans],
      elided($S "<:" U$), elided($U "<:" T$)))
)

*16.2.1　习题〔★，↛〕*　为完成这一试验，请说明当 T-Sub 用在 T-Rcd 或 T-Proj 之前时，如何对推导作类似重排。□

反复施行这些变换，便能将任意定型推导重写为一种特殊形式，其中 T-Sub 仅出现在两处：应用规则右子推导的末尾，以及整棵推导的最末尾。更进一步，即便干脆*删去*最末尾的那一次也无大碍——我们依然得到一棵为同一项赋予类型的推导，唯一的区别是所赋的类型可能更小（也就是更好！）。这样一来，就只剩下应用这一处仍会出现 subsumption。为此，可以用一条稍强的规则替换原来的应用规则，

$ frac(Gamma tack.r t_1 : T_11 arrow T_12 quad Gamma tack.r t_2 : T_2 quad T_2 "<:" T_11, Gamma tack.r t_1 space t_2 : T_12) $

把一次 subsumption 纳入前提之中。凡形如“subsumption 之后紧接应用”的子推导，均可替换为这条规则的一次使用，从而彻底消去 T-Sub。而且，这条加强后的应用规则是语法制导的：结论中项的形状使其不会与其他规则重叠。

这一变换得到了一组语法制导的定型规则，可由它们赋予类型的项与原来的定型规则完全相同。下面的定义汇总了这些规则。与算法式子类型规则一样，我们用带特殊转门符号的 $Gamma alg t : T$ 表示算法式定型，以区别于声明式定型。

#rule-figure("16-3", [算法式定型], [$-> {} "<:"$])[
#section[算法式定型][$Gamma alg t : T$]
$ frac(x : T in Gamma, Gamma alg x : T) quad ("TA-Var") $
$ frac(Gamma"," x : T_1 alg t_2 : T_2, Gamma alg lambda x : T_1 . t_2 : T_1 arrow T_2) quad ("TA-Abs") $
$ frac(Gamma alg t_1 : T_1 quad T_1 = T_11 arrow T_12 quad Gamma alg t_2 : T_2 quad alg T_2 "<:" T_11, Gamma alg t_1 space t_2 : T_12) quad ("TA-App") $
$ frac("对每个" i quad Gamma alg t_i : T_i, Gamma alg lr(\{l_1 = t_1 dots l_n = t_n\}) : lr(\{l_1 : T_1 dots l_n : T_n\})) quad ("TA-Rcd") $
$ frac(Gamma alg t_1 : R_1 quad R_1 = lr(\{l_1 : T_1 dots l_n : T_n\}), Gamma alg t_1.l_i : T_i) quad ("TA-Proj") $
]

*16.2.2　定义*　*算法式定型*关系是对图 16-3 的规则封闭的最小关系。应用规则中的前提 $T_1 = T_11 arrow T_12$ 只是显式提醒类型检查时的操作顺序：先为 $t_1$ 算出类型 $T_1$，再检查 $T_1$ 是否具有形式 $T_11 arrow T_12$，依此类推。如果删去这一前提，而将第一个前提写作 $Gamma alg t_1 : T_11 arrow T_12$，规则的效力完全相同。TA-Proj 同理。此外，应用规则中的子类型前提也使用了特殊转门符号；既然已知子类型的算法式表述与声明式表述等价，这一选择纯属偏好问题。□

*16.2.3　习题〔★，↛〕*　说明由算法式规则赋予项的类型可能在求值过程中*减小*：请找出两个项 $s$ 与 $t$，它们在算法式定型下的类型分别为 $S$ 与 $T$，满足 $s arrow.long^* t$ 且 $T "<:" S$，但 $S "<:" T$ 不成立。□

现在需要形式地验证算法式定型规则与原有的声明式规则之间的对应关系。（前面列举的定型推导变换尚不够严谨，不足以构成证明；固然可以将其整理成正式证明，但会显得过于冗长繁琐，不如像往常一样直接对推导作归纳来得简洁。）与子类型关系一样，我们下面证明算法式定型关系相对于原有的声明式规则既可靠又完备。

可靠性的形式与之前相同：凡可由算法式规则推出的定型判断，同样可由声明式规则推出。

*16.2.4　定理〔可靠性〕*　若 $Gamma alg t : T$，则 $Gamma tack.r t : T$。□

*证明*　直接对算法式定型推导作归纳。□

完备性的表述却略有不同。普通的定型关系可以为同一个项赋予许多类型，而算法式定型关系至多只赋予一个（这一点不难验证）。因此，定理 16.2.4 的直接逆命题显然不成立。相反，我们能够证明：若项 $t$ 在普通定型规则下具有类型 $T$，则在算法式规则下它具有一个*更好的*类型 $S$（即满足 $S "<:" T$）。换言之，算法式规则为每个可定型项赋予的，正是其所有可能类型中最小的那一个，即其*最小*类型。这一完备性定理常称为最小定型定理，因为结合定理 16.2.4，它实质上证明了声明式系统中的每个可定型项都拥有最小类型。

*16.2.5　定理〔完备性，或最小定型〕*　若 $Gamma tack.r t : T$，则存在某个 $S "<:" T$ 使得 $Gamma alg t : S$。□

*证明*　留作习题〔推荐，★★〕。□

*16.2.6　习题〔★★〕*　若去掉箭头子类型规则 S-Arrow，而保持其余声明式子类型规则与定型规则不变，该系统是否仍具有最小定型性质？若具有，请证明；若不具有，请举出一个可定型却没有最小类型的项。□

== 16.3　join 与 meet <tapl-16-3>

在带子类型的语言中，对条件式或 `case` 表达式等具有多个结果分支的表达式做类型检查，还需要一些额外的机制。例如，回顾条件式的声明式定型规则：
#let cond = $"if" space t_1 space "then" space t_2 space "else" space t_3$
$ frac(Gamma tack.r t_1 : "Bool" quad Gamma tack.r t_2 : T quad Gamma tack.r t_3 : T, Gamma tack.r cond : T) quad ("T-If") $

这条规则要求两个分支的类型相同，并将该类型赋予整个条件式。然而，一旦引入 subsumption，使两个分支获得相同类型的方式就可能有*许多*种。例如，
```
if true then {x=true,y=false} else {x=false,z=true};
```
具有类型 `{x:Bool}`，因为 `then` 分支具有最小类型 `{x:Bool,y:Bool}`，可通过 T-Sub 提升为 `{x:Bool}`；类似地，`else` 分支具有最小类型 `{x:Bool,z:Bool}`，同样可提升为 `{x:Bool}`。同一个项还具有类型 `{x:Top}` 和 `{}`——事实上，*任何*同时是 `{x:Bool,y:Bool}` 和 `{x:Bool,z:Bool}` 超类型的类型都可以。因此，整个条件式的最小类型就是同时作为 `{x:Bool,y:Bool}` 和 `{x:Bool,z:Bool}` 超类型的最小类型，即 `{x:Bool}`。一般而言，要计算任意条件表达式的最小类型，须先算出其 `then` 与 `else` 分支的最小类型，再求它们的最小公共超类型。这个类型常称为两分支类型的 *join*，因为它正对应于偏序中两个元素的通常意义上的 join。

*16.3.1　定义*　若 $S "<:" J$、$T "<:" J$，且对一切类型 $U$，只要 $S "<:" U$ 且 $T "<:" U$ 就有 $J "<:" U$，则称类型 $J$ 为类型对 $S$ 与 $T$ 的一个 *join*，记作 $S or T = J$。类似地，若 $M "<:" S$、$M "<:" T$，且对一切类型 $L$，只要 $L "<:" S$ 且 $L "<:" T$ 就有 $L "<:" M$，则称类型 $M$ 为 $S$ 与 $T$ 的一个 *meet*，记作 $S and T = M$。□

在具体的带子类型语言中，是否每对类型都有 join，取决于其子类型关系的定义方式。若对任意 $S$ 和 $T$，都存在某个 $J$ 是 $S$ 与 $T$ 的 join，则称该子类型关系*具有 join*。类似地，若对任意 $S$ 和 $T$，都存在某个 $M$ 是 $S$ 与 $T$ 的 meet，则称该子类型关系*具有 meet*。

本节考察的子类型关系#footnote[即图 15-1 和图 15-3 所定义的关系，再扩充类型 `Bool`。`Bool` 的子类型行为很简单：声明式子类型关系无需为它增添规则，因而除自身之外，它唯一的超类型就是 `Top`。（译注：原书作“它唯一的超类型就是 `Top`”；按 S-Refl，`Bool` 也是自身的超类型，故译文补“除自身之外”。）]具有 join，但不具有 meet。例如，类型 `{}` 和 `Top→Top` 根本没有公共子类型，自然更没有最大的公共子类型。不过，一条略弱的性质确实成立。若存在某个类型 $L$ 使得 $L "<:" S$ 且 $L "<:" T$，则称类型对 $S$ 与 $T$ *有下界*。若对每一对有下界的 $S$ 与 $T$，都存在某个 $M$ 是它们的 meet，则称该子类型关系*具有 bounded meet*。

join 与 meet 不必唯一。例如，`{x:Top,y:Top}` 和 `{y:Top,x:Top}` 都是类型对 `{x:Top,y:Top,z:Top}` 与 `{x:Top,y:Top,w:Top}` 的 join。不过，同一对类型的任意两个不同 join（或 meet）必定互为子类型。

*16.3.2　命题〔join 和 bounded meet 的存在性〕*

+ 对每对类型 $S$、$T$，存在某个类型 $J$ 使得 $S or T = J$。
+ 对每对有公共子类型的类型 $S$、$T$，存在某个类型 $M$ 使得 $S and T = M$。□

*证明*　留作习题〔推荐，★★★〕。□

借助 join 运算，我们现在便能给出带子类型时 `if` 构造的算法式定型规则。
$ frac(Gamma alg t_1 : T_1 quad T_1 = "Bool" quad Gamma alg t_2 : T_2 quad Gamma alg t_3 : T_3 quad T_2 or T_3 = T, Gamma alg cond : T) quad ("TA-If") $

*16.3.3　习题〔★★〕*　`if true then false else {}` 的最小类型是什么？这是我们想要的吗？□

*16.3.4　习题〔★★★〕*　将计算 join 与 meet 的算法扩展到 §15.5 所述带引用的命令式语言，是否容易？如果采用 §15.5 中的另一种处理方式——用协变的 `Source` 与逆变的 `Sink` 来细化不变的 `Ref`——情况又会如何？□

== 16.4　算法式定型与底类型 <tapl-16-4>

若向子类型关系中加入最小类型 `Bot`（§15.4），子类型与定型算法都需要稍作扩展。我们向算法式子类型关系添加一条显而易见的规则，
$ alg "Bot" "<:" T quad ("SA-Bot") $
再向算法式定型关系添加两条略显棘手的规则：
$ frac(Gamma alg t_1 : T_1 quad T_1 = "Bot" quad Gamma alg t_2 : T_2, Gamma alg t_1 space t_2 : "Bot") quad ("TA-AppBot") $
$ frac(Gamma alg t_1 : R_1 quad R_1 = "Bot", Gamma alg t_1.l_i : "Bot") quad ("TA-ProjBot") $

子类型规则一目了然。两条定型规则背后的直觉则是：在声明式系统中，可以将类型为 `Bot` 的表达式应用于任意类型的实参（借助 subsumption 把 `Bot` 提升为任意所需的函数类型），并假定结果具有任意其他类型；投影规则亦然。

*16.4.1　习题〔★〕*　假设语言中还包含条件式，算法式定型是否还需要为 `if` 另添一条规则？□

在这个语言中，为支持 `Bot` 所需增添的规则还不算太过复杂。不过，正如 §28.8 将会看到的，一旦 `Bot` 与有界量化相结合，就会引出棘手得多的问题。
