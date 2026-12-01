= 第 16 章　子类型的元理论 <tapl-16>

上一章给出的带子类型的简单类型 λ 演算的定义不能直接用于实现。#footnote[本章研究带子类型（图 15-1）和记录（图 15-3）的简单类型 λ 演算，对应的 OCaml 实现为 `rcdsub`。§16.3 还涉及布尔值和条件表达式（图 8-1），其实现是 `joinsub`。§16.4 将讨论扩展到 `Bot`，对应实现是 `bot`。]与以前见过的演算不同，这个系统的规则并非语法制导，不能单靠“自下而上阅读”就得出类型检查算法。主要原因是 typing relation 中的 subsumption 规则 T-Sub，以及子类型关系中的传递规则 S-Trans。

T-Sub 的难处在于，结论只用一个元变量 $t$ 表示待定型的项，对它的形状没有任何限制。
$ frac(Gamma tack.r t : S quad S "<:" T, Gamma tack.r t : T) quad ("T-Sub") $
其他每条定型规则都规定了项的某种具体形式，如 T-Abs 只适用于 λ 抽象，T-Var 只适用于变量。唯有 T-Sub 可以应用于任何形式的项。这意味着，给定待计算类型的项 $t$，总有两种可尝试的规则：T-Sub，以及结论与 $t$ 的形状相符的那条规则。

S-Trans 的困难也一样，它的结论与其他所有规则的结论都发生重叠。
$ frac(S "<:" U quad U "<:" T, S "<:" T) quad ("S-Trans") $
因为 $S$、$T$ 都是单独的元变量，任何子类型判断的推导都可能以 S-Trans 收尾。若朴素地“自下而上”实现子类型规则，遇到待检查的两个类型，便无从决定应尝试这条规则，还是尝试结论更具体、也与二者匹配的另一条规则。

S-Trans 还带来一个问题。它的两个前提都提到了结论中没有的元变量 $U$。朴素地从下往上阅读，规则要求先猜测某个类型 $U$，再尝试证明 $S "<:" U$ 和 $U "<:" T$。由于可猜测的 $U$ 有无穷多个，这个策略很难奏效。

S-Refl 的结论也和其他子类型规则的结论重叠。它造成的问题没有 T-Sub 和 S-Trans 那么严重，因为自反性规则没有前提，只要它匹配待证的子类型判断，就可立刻成功。不过，这仍然是规则不合语法制导形式的又一个原因。

为解决这些问题，我们为原来的两种声明式关系（子类型关系和 typing relation）分别给出算法式表述，称为*算法式子类型*和 *algorithmic typing*。新规则都是语法制导的。为验证它们与原来规则之间的对应关系，我们先证明子类型判断 $S "<:" T$ 可由算法式规则推出，当且仅当它可由声明式规则推出。对项则证明 algorithmic typing 与原来的 *declarative typing* 能赋予类型的项完全相同。

§16.1 建立算法式子类型关系，§16.2 给出 algorithmic typing 的规则。§16.3 讨论 `if...then...else` 等多分支构造带来的特殊类型检查问题，它们要求额外的结构，即子类型关系中最小上界（join）的存在性。§16.4 考察最小类型 `Bot`。

== 16.1　算法式子类型 <tapl-16-1>

实现带子类型的语言时，一个关键环节是判定某类型是否为另一类型的子类型的算法。例如，类型检查器遇到应用 $t_1 space t_2$，已知 $t_1$ 有类型 $T arrow U$ 而 $t_2$ 有类型 $S$，就会调用子类型检查器。后者要判定能否由图 15-1 与图 15-3 的规则导出 $S "<:" T$。做法是检查 $(S,T)$ 是否属于另一个关系，记为 $"⊢▶" S "<:" T$（“在算法意义上，$S$ 是 $T$ 的子类型”）。该关系的定义使得仅按类型的结构就能判定成员资格，且它包含的类型对与普通的子类型关系相同。声明式关系与算法式关系间最显著的差别在于后者去掉了 S-Trans 和 S-Refl。

首先需要稍稍重组声明式系统。如#link(<tapl-15-2>)[原书第 184 页]所见，记录的子类型推导一旦混用深度、宽度和排列，就要借助传递性将推导“粘合”在一起。所以，在丢弃 S-Trans 之前，必须先引入一条将三种记录子类型规则合在一起的规则。

#let rc(a, c, i, n) = $lr(\{overline(#a : #c)^(#i in 1 dots #n)\})$
#let recsub(a) = $frac(lr(\{l_1,dots,l_n\}) subset.eq lr(\{k_1,dots,k_m\}) quad k_j = l_i => #a S_j "<:" T_i, #a rc(k_j,S_j,j,m) "<:" rc(l_i,T_i,i,n))$
#let alg = text("⊢▶")
#align(center)[$recsub(#none) quad ("S-Rcd")$]

*16.1.1　引理*　若 $S "<:" T$ 可以从包含 S-RcdDepth、S-RcdWidth 和 S-RcdPerm（不含 S-Rcd）的子类型规则中推出，则它也可用 S-Rcd（不用上述三条规则）推出，反之亦然。

*证明*　直接对推导做归纳。□

引理 16.1.1 允许用 S-Rcd 代替 S-RcdDepth、S-RcdWidth 和 S-RcdPerm。得到的系统汇总于图 16-1。

*图 16-1　带记录的子类型关系（紧凑形式）*　扩展图 15-1 和图 15-3。
$ S "<:" S quad ("S-Refl") $
$ frac(S "<:" U quad U "<:" T, S "<:" T) quad ("S-Trans") $
$ S "<:" "Top" quad ("S-Top") $
$ frac(T_1 "<:" S_1 quad S_2 "<:" T_2, S_1 arrow S_2 "<:" T_1 arrow T_2) quad ("S-Arrow") $
#align(center)[$recsub(#none) quad ("S-Rcd")$]

接下来证明，在图 16-1 的系统中，自反性和传递性规则都是可有可无的。

*16.1.2　引理*

+ 对每个类型 $S$，不用 S-Refl 也能推导 $S "<:" S$。
+ 若 $S "<:" T$ 可推导，则不用 S-Trans 也能推导它。

*证明*　留作习题［推荐，★★★］。□

*16.1.3　习题［★］*　如果加入 `Bool` 类型，这些性质会怎样改变？

由此得到算法式子类型关系的定义。

*16.1.4　定义*　算法式子类型关系是类型之间对图 16-2 的规则封闭的最小关系。

*图 16-2　算法式子类型*　$alg S "<:" T$
$ alg S "<:" "Top" quad ("SA-Top") $
#align(center)[$recsub(alg) quad ("SA-Rcd")$]
$ frac(alg T_1 "<:" S_1 quad alg S_2 "<:" T_2, alg S_1 arrow S_2 "<:" T_1 arrow T_2) quad ("SA-Arrow") $

这些算法式规则满足 *soundness*，因为凡由算法式规则推出的判断，也能由声明式规则推出（算法式规则没有证明新东西）。它们也具有*完备性*，因为凡由声明式规则推出的判断，也能由算法式规则推出（算法式规则足以证明此前能证明的一切）。

*16.1.5　命题［soundness 与完备性］*　$S "<:" T$ 当且仅当 $alg S "<:" T$。

*证明*　两个方向分别对推导做归纳，各用前面两条引理之一。□

这些算法式规则是语法制导的，所以可以直接读成检查算法式子类型关系（因而也就是声明式子类型关系）的算法。用更常见的伪代码记法如下。

```
subtype(S,T) =
  若 T = Top，返回 true
  否则若 S = S₁→S₂ 且 T = T₁→T₂，
    返回 subtype(T₁,S₁) ∧ subtype(S₂,T₂)
  否则若 S = {kⱼ:Sⱼ}ⱼ₌₁…ₘ 且 T = {lᵢ:Tᵢ}ᵢ₌₁…ₙ，
    返回 {l₁,…,lₙ} ⊆ {k₁,…,kₘ}
      ∧ 对每个 i，存在 j ∈ 1..m 使 kⱼ = lᵢ 且 subtype(Sⱼ,Tᵢ)
  否则返回 false
```

第 17 章给出这个算法的具体 ML 实现。

最后，还要证明子类型检查算法总会终止。也就是说，对任意一对类型，由规则得到的递归函数 `subtype` 都会在有限时间内返回 `true` 或 `false`。

*16.1.6　命题［终止性］*　若 $alg S "<:" T$ 可推导，则 `subtype(S,T)` 返回 `true`，否则返回 `false`。

此命题结合算法式规则的 soundness 与完备性，实质上就断言了 `subtype` 函数是声明式子类型关系的一个判定过程。

*证明*　直接对 $alg S "<:" T$ 的推导做归纳，易证第一项断言。反过来，若 `subtype(S,T)` 返回 `true`，很容易验证 $alg S "<:" T$。故为证明第二项断言，只需说明 `subtype(S,T)` 总会返回某个结果，即不可能发散。观察输入 $S$、$T$ 的大小之和，它严格大于算法中每个递归调用的两个参数的大小之和。由于该和总为正，不可能有无穷递归调用序列。□

读者或许会问，若径直把算法式子类型定义当作正式定义，甚至不提声明式版本，能否省去本节全部工作？答案是有条件的“可以”。只要愿意，定义演算时当然可以选择算法式定义作为正式定义。不过实际上这省不了太多工作。要证明依赖于子类型关系的 typing relation 具有预期的性质，就需要知道子类型具有自反性与传递性，而这些证明大致需要做我们这里做过的工作。（另一方面，语言定义确实常常直接采用 algorithmic typing。第 19 章会看到一个例子。）

== 16.2　algorithmic typing <tapl-16-2>

处理好子类型关系之后，还要为 typing relation 给出相应的算法式表述。如#link(<tapl-16>)[原书第 209 页]所见，唯一非语法制导的定型规则是 T-Sub，因而它就是需要处理的规则。同上一节的 S-Trans 一样，我们不能直接删去 subsumption 规则。须先考察它在哪些地方对定型至关重要，再充实其他规则，以更符合语法制导的方式达到相同效果。

显然，subsumption 的一个关键作用是弥合函数期待的类型与实参实际类型之间的差异。例如下面这样的项，没有 subsumption 就无法定型。
```
(λr:{x:Nat}. r.x) {x=0,y=1}
```

也许令人意外的是，这竟然是 subsumption 在定型中不可缺少的唯一场合。对于定型证明中使用 subsumption 的其他每种情形，同一个判断都可由另一个推导得证，只需把这次 subsumption 沿推导树向下“推迟”，移到更靠近结论的位置。为了理解这一点，可以对含 subsumption 的推导做些试验。依次考察每条定型规则，想想当以它结尾的推导有某个直接子推导以 T-Sub 结尾时，可以怎样重排。

例如，设给定以 T-Abs 结尾的推导，其直接子推导以 T-Sub 结尾。

```
① Γ,x:S₁ ⊢ s₂ : S₂        ② S₂ <: T₂
③ Γ,x:S₁ ⊢ s₂ : T₂                       (T-Sub，①②)
④ Γ ⊢ λx:S₁.s₂ : S₁→T₂                   (T-Abs，③)
```

可以将其重排，使 subsumption 位于抽象规则之后，取得相同结论。

```
① Γ,x:S₁ ⊢ s₂ : S₂        ② S₂ <: T₂
③ Γ ⊢ λx:S₁.s₂ : S₁→S₂                   (T-Abs，①)
④ S₁ <: S₁                               (S-Refl)
⑤ S₁→S₂ <: S₁→T₂                         (S-Arrow，④②)
⑥ Γ ⊢ λx:S₁.s₂ : S₁→T₂                   (T-Sub，③⑤)
```

更有意思的是应用规则 T-App。它有两个子推导，其中任何一个都可能以 T-Sub 结尾。先看左侧子推导以 subsumption 收尾的情形。

```
① Γ ⊢ s₁ : S₁₁→S₁₂        ② S₁₁→S₁₂ <: T₁₁→T₁₂    (S-Arrow)
③ Γ ⊢ s₁ : T₁₁→T₁₂                               (T-Sub，①②)
④ Γ ⊢ s₂ : T₁₁
⑤ Γ ⊢ s₁ s₂ : T₁₂                                (T-App，③④)
```

由上节结论，可假定 $S_11 arrow S_12 "<:" T_11 arrow T_12$ 的推导既不以 S-Refl 也不以 S-Trans 收尾。由结论的形式，最后一条规则就只能是 S-Arrow。展开上述推导的步骤 ② 即为

```
T₁₁ <: S₁₁       S₁₂ <: T₁₂
──────────────────────────── S-Arrow
    S₁₁→S₁₂ <: T₁₁→T₁₂
```

重写以消去这次 T-Sub，有一个有趣的效果。

```
① Γ ⊢ s₁ : S₁₁→S₁₂        ② Γ ⊢ s₂ : T₁₁
③ T₁₁ <: S₁₁
④ Γ ⊢ s₂ : S₁₁                                   (T-Sub，②③)
⑤ Γ ⊢ s₁ s₂ : S₁₂                                (T-App，①④)
⑥ S₁₂ <: T₁₂
⑦ Γ ⊢ s₁ s₂ : T₁₂                                (T-Sub，⑤⑥)
```

原来 S-Arrow 的右前提 $S_12 "<:" T_12$ 移到了整棵树的底部，由 T-Sub 提升应用结果的类型。原来 T-App 的右子推导则向上移了一层，与 $T_11 "<:" S_11$ 配合，由 T-Sub 先把实参 $s_2$ 的类型从 $T_11$ 提升到 $S_11$。

现在改设要移动的 T-Sub 出现在 T-App 的右子推导的末尾。

```
① Γ ⊢ s₁ : T₁₁→T₁₂        ② Γ ⊢ s₂ : T₂
③ T₂ <: T₁₁
④ Γ ⊢ s₂ : T₁₁                                   (T-Sub，②③)
⑤ Γ ⊢ s₁ s₂ : T₁₂                                (T-App，①④)
```

我们唯一能对这次 T-Sub 做的，是把它移到左子推导，这部分地逆转了前一项变换。

```
① Γ ⊢ s₁ : T₁₁→T₁₂        ② T₂ <: T₁₁
③ T₁₂ <: T₁₂                                     (S-Refl)
④ T₁₁→T₁₂ <: T₂→T₁₂                              (S-Arrow，②③)
⑤ Γ ⊢ s₁ : T₂→T₁₂                                (T-Sub，①④)
⑥ Γ ⊢ s₂ : T₂
⑦ Γ ⊢ s₁ s₂ : T₁₂                                (T-App，⑤⑥)
```

可见，用于提升应用结果类型的 subsumption 可以越过 T-App 下移，但用于匹配实参类型与函数定义域类型的 subsumption 则无法消去。它可以从一个前提挪到另一个前提：既可以提升实参的类型来匹配函数的定义域，也可以提升函数类型（降低其参数类型），使之期待原本打算提供的实参类型。但我们无法完全摆脱 subsumption。这恰好对应前面的直觉，即弥合这种差异是 subsumption 给系统带来的关键能力。

还需考虑推导的最后一条规则是 subsumption，而直接子推导也以 subsumption 结尾的情形。这时可将相邻两次 subsumption 合并为一次，即任何如下形式的推导

```
① Γ ⊢ s : S         ② S <: U
③ Γ ⊢ s : U                          (T-Sub，①②)
④ U <: T
⑤ Γ ⊢ s : T                          (T-Sub，③④)
```

都可改写为

```
① Γ ⊢ s : S         ② S <: U         ③ U <: T
④ S <: T                             (S-Trans，②③)
⑤ Γ ⊢ s : T                          (T-Sub，①④)
```

*16.2.1　习题［★，↛］*　为完成这个试验，请说明当 T-Sub 用在 T-Rcd 或 T-Proj 之前时，怎样对推导做类似的重排。

反复施行这些变换，可以把任意定型推导重写成一种特殊形式，T-Sub 仅出现于应用的右子推导末尾，以及整棵推导的末尾。并且，直接删去推导最末的那一次也无大碍。仍然会有一棵给同一项赋予类型的推导，区别只在于得到的类型可能更小（也就是更好！）。于是只剩下应用这一处还可能出现 subsumption。对此，可以用一条稍强的规则替换应用规则，

$ frac(Gamma tack.r t_1 : T_11 arrow T_12 quad Gamma tack.r t_2 : T_2 quad T_2 "<:" T_11, Gamma tack.r t_1 space t_2 : T_12) $

将一次 subsumption 纳入前提。凡“subsumption 之后紧接应用”的子推导均可换成对这条规则的一次使用，从而彻底消除 T-Sub。而且，加强后的应用规则是语法制导的，结论中项的形状使其不会与其他规则重叠。

这种变换得到了一组语法制导的定型规则，可由它们指派类型的项恰好与原来相同。下面的定义汇总这些规则。与算法式子类型规则一样，我们用带特殊转门符号的 $Gamma alg t : T$ 表示 algorithmic typing，以便与 declarative typing 区分。

*图 16-3　algorithmic typing*　$Gamma alg t : T$
$ frac(x : T in Gamma, Gamma alg x : T) quad ("TA-Var") $
$ frac(Gamma "," x : T_1 alg t_2 : T_2, Gamma alg lambda x : T_1 . t_2 : T_1 arrow T_2) quad ("TA-Abs") $
$ frac(Gamma alg t_1 : T_1 quad T_1 = T_11 arrow T_12 quad Gamma alg t_2 : T_2 quad alg T_2 "<:" T_11, Gamma alg t_1 space t_2 : T_12) quad ("TA-App") $
$ frac("对每个" i quad Gamma alg t_i : T_i, Gamma alg lr(\{l_1 = t_1 dots l_n = t_n\}) : lr(\{l_1 : T_1 dots l_n : T_n\})) quad ("TA-Rcd") $
$ frac(Gamma alg t_1 : R_1 quad R_1 = lr(\{l_1 : T_1 dots l_n : T_n\}), Gamma alg t_1.l_i : T_i) quad ("TA-Proj") $

*16.2.2　定义*　algorithmic typing 是对图 16-3 的规则封闭的最小关系。应用规则中的前提 $T_1 = T_11 arrow T_12$ 只是显式提醒读者，类型检查的操作有先后顺序：先为 $t_1$ 算出类型 $T_1$，再检查 $T_1$ 是否具有形式 $T_11 arrow T_12$，依此类推。如果去掉这个前提，把第一个前提写成 $Gamma alg t_1 : T_11 arrow T_12$，规则的效力完全相同。TA-Proj 也类似。此外，应用规则中的子类型前提也用了特殊转门符号。既然已经知道两种子类型表述等价，这一选择只是偏好问题。

*16.2.3　习题［★，↛］*　说明由算法式规则指派给项的类型可能在求值过程中减小。请找出两个项 $s$、$t$，使 algorithmic typing 分别赋给它们类型 $S$、$T$，并且 $s arrow.long^* t$ 且 $T "<:" S$，但 $S "<:" T$ 不成立。

现在要验证 algorithmic typing 的规则与原来的 declarative typing 规则之间的对应关系。（上面列举的推导变换尚不够形式化，不能直接当作证明。它们可以整理成正式证明，但会不必要地冗长繁重。像往常一样直接对推导做归纳更简单。）与子类型一样，我们将证明 algorithmic typing 相对于 declarative typing 满足 soundness 与完备性。

这里，soundness 同样要求每个由算法式规则推出的定型判断都能由声明式规则推出。

*16.2.4　定理［soundness］*　若 $Gamma alg t : T$，则 $Gamma tack.r t : T$。

*证明*　对 algorithmic typing 的推导直接做归纳。□

完备性的样子却有些不同。declarative typing 可给一个项赋予许多类型，而 algorithmic typing 至多赋予一个（这很容易验证）。所以，直接将定理 16.2.4 反过来肯定不成立。我们能证明的是：若 declarative typing 给项 $t$ 赋予类型 $T$，则在算法式规则下它有一个更精确的类型 $S$，即 $S "<:" T$。换句话说，算法式规则给每个可定型项指派的是它所有可能类型中最小的那一个。完备性定理常称为 minimal typing 定理，因为结合定理 16.2.4，它实际上证明了声明式系统中的每个可定型项都具有最小类型。

*16.2.5　定理［完备性，或 minimal typing］*　若 $Gamma tack.r t : T$，则存在 $S "<:" T$ 使得 $Gamma alg t : S$。

*证明*　留作习题［推荐，★★］。□

*16.2.6　习题［★★］*　假如去掉箭头子类型规则 S-Arrow，但保留其余所有声明式子类型规则和 declarative typing 的规则，系统还具有 minimal typing 性质吗？若有，请证明。若无，请举出一个可定型却没有最小类型的项。

== 16.3　join 与 meet <tapl-16-3>

在带子类型的语言中，要对条件式、`case` 等有多个结果分支的表达式做类型检查，还需要一些额外的工具。例如，回顾 declarative typing 中条件式的规则。
#let cond = $"if" space t_1 space "then" space t_2 space "else" space t_3$
$ frac(Gamma tack.r t_1 : "Bool" quad Gamma tack.r t_2 : T quad Gamma tack.r t_3 : T, Gamma tack.r cond : T) quad ("T-If") $

这条规则要求两个分支的类型相同，并将该类型赋予整个条件式。然而，一旦有了 subsumption，给两个分支指派相同类型的方法可能有许多种。例如，
```
if true then {x=true,y=false} else {x=false,z=true};
```
具有类型 `{x:Bool}`。其 `then` 分支具有最小类型 `{x:Bool,y:Bool}`，通过 T-Sub 可以提升为 `{x:Bool}`。类似地，`else` 分支有最小类型 `{x:Bool,z:Bool}`，也可以提升为 `{x:Bool}`。同一个项还具有类型 `{x:Top}` 和 `{}`，实际上，凡 `{x:Bool,y:Bool}` 和 `{x:Bool,z:Bool}` 的公共超类型都可以。整个条件式的最小类型因而是这两个记录类型的最小公共超类型，即 `{x:Bool}`。一般来说，要计算任意条件表达式的最小类型，就先计算其 `then` 和 `else` 分支的最小类型，再计算它们的最小公共超类型。这个最小公共超类型称为两个分支类型的 *join*，对应于偏序中两个元素的 join。

*16.3.1　定义*　若 $S "<:" J$、$T "<:" J$，且对一切类型 $U$，只要 $S "<:" U$ 与 $T "<:" U$ 就有 $J "<:" U$，则称 $J$ 为 $S$、$T$ 的一个 *join*，记作 $S or T = J$。类似地，若 $M "<:" S$、$M "<:" T$，且对一切类型 $L$，只要 $L "<:" S$ 与 $L "<:" T$ 就有 $L "<:" M$，就称 $M$ 为 $S$、$T$ 的一个 *meet*，记作 $S and T = M$。

是否每对类型都有 join，取决于具体语言的子类型关系如何定义。若对每个 $S$、$T$，总有某个 $J$ 是它们的 join，就称这个子类型关系具有 join。若对每个 $S$、$T$，总有某个 $M$ 是它们的 meet，就称这个子类型关系具有 meet。

在本节考虑的子类型关系#footnote[即图 15-1 和图 15-3 的关系，加上类型 `Bool`。`Bool` 的子类型行为很简单：声明式关系不用为它增加规则，因而除它自己以外，其唯一超类型就是 `Top`。]中，每对类型都有 join，而有些类型对没有 meet。例如，类型 `{}` 和 `Top→Top` 根本没有公共子类型，自然也没有最大的一个。不过，略弱的性质确实成立。若存在某个类型 $L$ 使得 $L "<:" S$ 且 $L "<:" T$，就称类型对 $S$、$T$ *有下界*。若对每对有下界的 $S$、$T$，总有某个 $M$ 是它们的 meet，就称这个子类型关系具有 *bounded meet*。

同一个 join 或 meet 可以有不同的类型表达式。例如，`{x:Top,y:Top}` 和 `{y:Top,x:Top}` 都是 `{x:Top,y:Top,z:Top}` 与 `{x:Top,y:Top,w:Top}` 的 join。不过，同一对类型的两个 join（或两个 meet）必然互为对方的子类型。

*16.3.2　命题［join 和 bounded meet 的存在性］*

+ 对每对类型 $S$、$T$，存在某个类型 $J$ 使 $S or T = J$。
+ 对每对有公共子类型的类型 $S$、$T$，存在某个类型 $M$ 使 $S and T = M$。

*证明*　留作习题［推荐，★★★］。□

现在，借助 join 运算就可以给出有子类型时 `if` 构造的算法式规则。
$ frac(Gamma alg t_1 : T_1 quad T_1 = "Bool" quad Gamma alg t_2 : T_2 quad Gamma alg t_3 : T_3 quad T_2 or T_3 = T, Gamma alg cond : T) quad ("TA-If") $

*16.3.3　习题［★★］*　`if true then false else {}` 的最小类型是什么？这是我们想要的吗？

*16.3.4　习题［★★★］*　将计算 join 与 meet 的算法扩展到 §15.5 所述的带引用的命令式语言，是否容易？若采用 §15.5 中用协变的 `Source` 和逆变的 `Sink` 细化不变的 `Ref` 的处理方式，又如何？

== 16.4　algorithmic typing 与底类型 <tapl-16-4>

若向子类型关系中加入最小类型 `Bot`（§15.4），子类型和定型算法都要稍作扩展。向算法式子类型关系加入一条显而易见的规则，
$ alg "Bot" "<:" T quad ("SA-Bot") $
再给 algorithmic typing 加入两条稍微棘手的规则。
$ frac(Gamma alg t_1 : T_1 quad T_1 = "Bot" quad Gamma alg t_2 : T_2, Gamma alg t_1 space t_2 : "Bot") quad ("TA-AppBot") $
$ frac(Gamma alg t_1 : R_1 quad R_1 = "Bot", Gamma alg t_1.l_i : "Bot") quad ("TA-ProjBot") $

子类型规则的含义很清楚。定型规则背后的直觉是，在声明式系统中，可以将 `Bot` 型的东西应用于任意类型的实参（通过 subsumption 将 `Bot` 提升到想要的任意函数类型），并假定其结果具有任一其他类型。投影同理。

*16.4.1　习题［★］*　假设语言中还有条件式，algorithmic typing 是否还需要一条处理 `if` 的规则？

为使此语言支持 `Bot` 而添加的规则还不算太复杂。不过，§28.8 将会看到，`Bot` 与有界量化结合时会带来更严重的复杂性。
