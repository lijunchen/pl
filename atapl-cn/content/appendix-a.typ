#import "figures/rules.typ": derivation, grammar, infer

// 各章记号（只取解答中用到的）。
#let lin = $"lin"$
#let un = $"un"$
#let ord = $"ord"$
#let split = $"split"$
#let msplit = math.class("binary", $compose$)
#let pair(..xs) = $chevron.l #xs.pos().join(",") chevron.r$
#let kd = math.class("relation", $::$)
#let LF = $lambda_"LF"$
#let jb(x) = $lr(bracket.l.stroked #x bracket.r.stroked)$
#let er(t) = $lr(bar.double #t bar.double)$
#let stt = $scripts(-->)^"t"$
#let at = $thin "at" thin$
#let new = $"new"$
#let bul = $bullet$
#let sRAL = $scripts(-->)^"RAL"$
#let sel = $"sel"$
#let addr = $"addr"$
#let ptr = $"ptr"$
#let listinv = $"listinv"$
#let rM = $r_M$
#let Unit = $"Unit"$
#let unit = $"unit"$
#let peq = math.class("relation", $<=>$)
#let ppeq = math.class("relation", $<->$)
#let whn = math.class("relation", $arrow.b.double$)
#let iss = math.class("relation", $"is"$)
#let term = math.class("normal", $arrow.b$)
#let step = math.class("relation", $-->$)
#let lolli = math.class("relation", $multimap$)
#let cx = math.class("relation", $attach(=, br: "ctx")$)
#let et = math.class("relation", sym.amp)
#let iff = math.class("relation", $<==>$)
#let funr = $"fun"$
#let Id = $"Id"$
#let Bool = $"Bool"$
#let sb(x, v) = $[#x |-> #v]$
#let lett(x, t1, t2) = $"let" #x = #t1 "in" #t2$
#let unpk(X, x, v, t) = $"let" {* #X, #x} = #v "in" #t$
#let ex(X, T) = ${exists #X, #T}$
#let cf(S, t) = $chevron.l #S, #t chevron.r$
#let kk = math.class("relation", $::$)
#let wf = $diamond.stroked$
#let llet = $lambda_"let"$
#let mb(..x) = $⦇#x.pos().join(",")⦈$
#let Sg(x) = $"S"(#x)$
#let atk = math.class("relation", $tack#h(-0.15em)class("normal", triangle.filled.small.r)$)
#let isb = math.class("relation", $bold("is")$)
#let whr = math.class("relation", $arrow.r.squiggly$)
#let Nat = $"Nat"$
#let Top = $"Top"$
#let Unit2 = $"Unit"$
#let lS = $lambda_cal(S)$
#let hk(x) = $hat(#x)$
#let pl = $hat(+)$
#let ftv = $"ftv"$
#let ov(x) = $overline(#x)$
#let vc(x) = $arrow(#x)$
#let int = $"int"$
#let ctrue = $"true"$
#let cfalse = $"false"$
#let cdef(x, s, c) = $"def" #x : #s "in" #c$
#let clet(x, s, c) = $"let" #x : #s "in" #c$
#let disj = math.class("relation", $\#$)
#let ent = math.class("relation", $forces$)
#let cle = math.class("relation", $lt.eq.slant$)
#let inst = math.class("relation", $prec.eq$)
#let dom = $"dom"$
#let rf = $"ref"$
#let ra(..p) = $⟦#p.pos().join(",")⟧$

= 附录 A　部分习题解答 <atapl-solutions>

*1.1.4　解*<atapl-sol-1-1-4>　每条引理都对定型推导作归纳来证明。几乎所有情形都直接由归纳假设得出；基础情形也不难，但要稍费一点功夫。例如，在弱化引理的基础情形中，已知判断 $Gamma_1, x : T, Gamma_2 tack x : T$，须证对任意的 $Gamma_3$ 有 $Gamma_1, x : T, Gamma_2, Gamma_3 tack x : T$。后一个判断直接由变量规则得出，因为该规则模板允许上下文 $Gamma_1, x : T, Gamma_2, Gamma_3$。但要注意，如果定义变量规则时不够小心，在规则模板的上下文中漏掉了 $Gamma_2$，就无法证明这条弱化引理。因此，变量和常量的规则虽然简单，对确定类型系统的结构性质却不可或缺。

*1.2.1　解*<atapl-sol-1-2-1>　由于变量只能出现在上下文的最右端，交换引理将无法证明。在文献中，变量规则经常采用这种表述，因为作者们往往把上下文当作有限部分映射；换言之，只在元素书写次序上不同的上下文被同等看待，从不加以区分。本章选择不采取这一观点，以便直接研究全部的结构规则。

*1.2.13　解*<atapl-sol-1-2-13>　不是：这条引理不成立。好在我们这个语言的保持性定理只依赖于一条涉及变量的代换引理：

*引理〔线性变量代换〕*　设 $Gamma_3 = Gamma_1 msplit Gamma_2$。若 $Gamma_1, x : T tack t_1 : T_1$ 且 $Gamma_2 tack y : T$，则 $Gamma_3 tack [x |-> y] t_1 : T_1$。□

*1.3.1　解*<atapl-sol-1-3-1>　元素类型为 T 的线性树的类型如下。

```
type T tree = rec a.lin (unit + lin (T * a * a))
```

再为元素类型为 T 的树定义一些构造子，以便使用。#footnote[原书 `nodeT` 的返回类型误作 `TL`，这里改为 `T tree`。——译者注]

```
fun nilT (nil:unit) : T tree =
  roll (lin inl nil)
fun nodeT (arg : lin (T * T tree * T tree)) : T tree =
  roll (lin inr arg)
```

在递归深入树结构的过程中，必须建立一个列表，记录尚待处理的子树。这个列表将用树本身的各部分搭建而成。在 ML 中，可以用下面的数据类型定义合适的列表。

```
datatype (T1,T2) TL =
    done
  | right of T2 * T1 tree * TL
  | left of T2 * T2 tree * TL
```

假定这个递归的树映射过程以一棵树 `t` 和一个 TL 列表 `l` 为参数。如果 `l` 是第一个构造子 `done`，只需处理 `t` 即可。如果 `l` 是第二个构造子（比如 `right(elem,tr,l′)`），那么处理完 `t` 时，我们处理完的是一棵左子树，还需要处理右子树（`tr`），并把处理过的树元素（`elem`）与所得结果粘合在一起；此外还要递归地处理列表的其余部分 `l′`。如果 `l` 是最后一个构造子（比如 `left(elem,tl,l′)`），那么处理完 `t` 时，我们刚处理完一棵右子树，需要把树元素（`elem`）、左子树（`tl`）和刚处理完的右子树组装起来，再递归地处理列表的其余部分。

在我们的线性 λ 演算中，上面的 ML 类型及其构造子定义如下。当 $n$ 大于 2 时，我们用 `in0`、`in1`、……、`inn−1` 注入到 $n$ 元和中。#footnote[原书 `right` 误用 `in2`，`left` 误用 `in1`，与这里的类型 `TL` 以及下文的 `procTL` 都不相符，这里已对调。——译者注]

```
type TL =
  mu a.
    lin (unit + lin (T2 * T1 tree * a)
              + lin (T2 * T2 tree * a))

fun done (nil:unit) : TL = roll (lin in0 nil)
fun right (arg : lin (T2 * T1 tree * TL)) : TL =
  roll (lin in1 arg)
fun left (arg : lin (T2 * T2 tree * TL)) : TL =
  roll (lin in2 arg)
```

算法分解为一个顶层函数 `treeMap` 和两个辅助函数。第一个辅助函数处理一棵尚未见过的子树；第二个通过查看 TL 栈来决定下一步做什么。#footnote[原书 `procTL` 末行的 `t` 误作 `t2`，两处 `case` 都漏了右括号，这里已径改。——译者注]

```
type FT = T1 → T2

fun treeMap(f:FT,t:T1 tree) : T2 tree =
  procTree (f,t,done())

and procTree(f:FT,t:T1 tree,tl:TL) : T2 tree =
  case unroll t (
    inl nil ⇒ procTL (f,nilT2(),tl)
  | inr tree ⇒
      split tree as elem,t1,t2 in
      procTree (f,t1,right lin <f elem,t2,tl>))

and procTL(f:FT,t:T2 tree,tl:TL): T2 tree =
  case unroll tl (
    in0 nil ⇒ t
  | in1 arg ⇒
      split arg as elem,t2,tl in
      procTree (f,t2,left lin <elem,t,tl>)
  | in2 arg ⇒
      split arg as elem,t1,tl in
      procTL (f,nodeT2 lin <elem,t1,t>,tl))
```

*1.3.4　解*<atapl-sol-1-3-4>　如果无限制数组可以包含线性对象，程序员可能忘了使用整个数组，其中的线性对象也就可能根本不会被用到。另一方面，由于我们对数组采用交换式的操作语义，（包含线性对象的）无限制数组虽然可以使用多次，其中的线性对象本身却至多使用一次。简而言之，所谓的线性对象其实会成为*仿射*对象。

*1.4.1　解*<atapl-sol-1-4-1>　考虑下面的表达式。如果推广语法，允许嵌套的子表达式，却不改变定型规则，那么它虽然混淆了布尔值和整数，仍会通过类型检查。

```
let x = ord <true,true> in
let y = ord <ord <3,2>,x> in
split y as z1,z2 in
split z2 as b1,b2 in
if b1 then ...
    (* 把一个 int 当作 bool 来使用 *)
```

能否以某种方式修改定型规则来解决这个可靠性问题？

*1.4.2　解*<atapl-sol-1-4-2>　考虑下面这个良类型的表达式。

```
let x1 = ord true in
let f = ord λy:ord bool.ord <x1,y> in
let x2 = ord false in
f x2
```

在即将执行函数调用的那一刻，栈的布局如下：栈底是属于 `f` 的闭包的 `x1`，`f` 紧接着分配在 `x1` 之上，`x2` 又紧接着分配在 `f` 之上。调用函数 `f` 时，应当释放 `f`，因为有序对象总是在使用时释放。然而，`f` 位于栈的中间而不是栈顶，因此有序抽象机会卡住。问题主要出在如何检查带有序参数的有序函数。

*1.4.3　解*<atapl-sol-1-4-3>　上一题表明，有序函数的困难在于：如果函数带有一个有序参数，那么调用函数时，函数本身会位于栈的中间。这时不能释放该函数，但可以用一个类型为 junk 的占位符来替换已经用过的函数指针。对于类型为 junk 的对象，唯一能做的就是把它从栈上弹出。函数体中的代码用完有序的函数参数之后，junk 项就会出现在栈顶。这时，程序员显式地把它从栈上弹出，再继续使用函数闭包中的对象。

下面是这种带有序参数的特殊有序抽象的定型规则，以及命令 $"pop" x ; t$ 的定型规则；该命令把参数 $x$ 从栈顶弹出，然后继续执行 $t$。它们的操作规则留给读者定义。

$ (Gamma, f : ord "junk", x : ord P_1 tack t_2 : T_2) / (Gamma tack ord thin lambda f thin x : (ord P_1) . t_2 : ord thin (ord P_1) -> T_2) quad ("T-Abs") $

$ (Gamma_2 tack x : ord "junk" quad Gamma_1 tack t : T) / (Gamma_1 msplit Gamma_2 tack "pop" x ; t : T) quad ("T-Pop") $

*2.1.1　解*<atapl-sol-2-1-1>　可以这样为矩形矩阵引入一个类型族：

$ "Matrix" & kd "Nat" -> "Nat" -> * \
  "idmatrix" & : Pi n : "Nat" . thin "Matrix" n thin n \
  "multmatrix" & : Pi l : "Nat" . thin Pi m : "Nat" . thin Pi n : "Nat" . \
  & quad "Matrix" l thin m -> "Matrix" m thin n -> "Matrix" l thin n $

假设有一种表示整数区间的依赖类型：${n..m}$ 表示介于 $n$ 和 $m$ 之间（含两端）的整数的类型，$n$ 或 $m$ 可以省略。日期的一种可能的定型如下：

$ "Year" & = {2003..} kd * \
  "Month" & = {1..12} kd * \
  "Day" & kd "Month" -> * $

其中

$ "Day"(n) & = {1..31} && quad "若" n in {1, 3, 5, 7, 8, 10, 12} \
  "Day"(n) & = {1..30} && quad "若" n in {4, 6, 9, 11} \
  "Day"(2) & = {1..29} $

于是，一个日期由 $Sigma$ 类型（见 §2.1）的一个元素给出：

$ "Date" kd Sigma y : "Year" . thin Sigma m : "Month" . thin "Day"(m) $

当然，如果让“日”的类型也依赖于年份，还可以更精确。

*2.1.2　解*<atapl-sol-2-1-2>　表示谓词 $P$ 的构造性选择公理的一个类型是 $(Pi a : A . Sigma b : B . thin P(a, b)) -> (Sigma f : A -> B . thin Pi x : A . thin P(x, f thin x))$。在 Martin-Löf 类型论中可以证明这个类型有居留项（Martin-Löf，1984）。

*2.1.3　解*<atapl-sol-2-1-3>　$Sigma a : A . Sigma b : B . "Id"(f thin a, g thin b)$

*2.1.4　解*<atapl-sol-2-1-4>　下面是表示 λ 项上的 β 归约及其闭包的一些项：#footnote[原书代码有几处笔误：`evalLam` 末行的 `ft2` 应为 `ft1’`，`evalApp1`、`evalApp2` 中 `t2`、`t2’` 的类型应为 `Tm A`。——译者注]

```
Eval       :: ΠA:Ty. Tm A → Tm A → ∗
evalAppAbs :  ΠA:Ty. ΠB:Ty.
              Πt1:(Tm A → Tm B).
              Πt2:(Tm A) → Eval (app (lam t1) t2) (t1 t2)
evalLam    :  ΠA:Ty. ΠB:Ty.
              Πft1,ft1’:(Tm A → Tm B).
              (Πx: Tm A. Eval (ft1 x) (ft1’ x))
              → Eval (lam ft1) (lam ft2)
evalApp1   :  ΠA:Ty. ΠB:Ty.
              Πt1,t1’:(Tm (arrow A B)).
              Πt2: Tm B. Eval t1 t1’
              → Eval (app t1 t2) (app t1’ t2)
evalApp2   :  ΠA:Ty. ΠB:Ty.
              Πt1: (Tm (arrow A B)).
              Πt2,t2’: Tm B. Eval t2 t2’
              → Eval (app t1 t2) (app t1 t2’)
```

*2.6.4　解*<atapl-sol-2-6-4>　我们用实现的语法给出解答。

```
eqSucc =
  λx:Prf(nat).λy:Prf(nat).λh:Prf(eq nat x y).
    h(λz:Prf(nat).eq nat (succ x) (succ z)) (eqRefl nat (succ x))
  : Πx:Prf(nat).Πy:Prf(nat).Prf(eq nat x y) →
      Prf(eq nat (succ x) (succ y));

addAssoc = λx:Prf(nat).λy:Prf(nat).λz:Prf(nat).
  eq nat (add x (add y z)) (add (add x y) z);

proofOfAddAssoc = λx:Prf(nat).λy:Prf(nat).λz:Prf(nat).
  natInd (λx1:Prf(nat).addAssoc x1 y z)
         (eqRefl nat (add y z))
         (λx1:Prf(nat).λp:Prf(addAssoc x1 y z).
            eqSucc (add x1 (add y z)) (add (add x1 y) z) p)
         x
  : Πx:Prf(nat).Πy:Prf(nat).Πz:Prf(nat).Prf(addAssoc x y z);
```

*2.7.1　解*<atapl-sol-2-7-1>　设 $i : "Syntax"(LF) -> "Syntax"(lambda P)$ 是两种语法之间的显然映射，它把 $LF$ 的各种 λ 构造都合并为 $lambda P$ 的单个 λ 算子，等等。（只是类型变量的像与项变量的像互不相交。）于是，我们希望证明：

+ $Gamma scripts(tack)_LF t : T <==> i(Gamma) scripts(tack)_(lambda P) i(t) : i(T)$
+ $Gamma scripts(tack)_LF T kd K <==> i(Gamma) scripts(tack)_(lambda P) i(T) : i(K)$
+ $Gamma scripts(tack)_LF K <==> i(Gamma) scripts(tack)_(lambda P) i(K) : square$

建立这一等价有两个困难。首先，$LF$ 的表述包含 Q-Eta，而我们给出的 PTS 定义并不包含 η 相等。如果从 $LF$ 中去掉 Q-Eta，从左到右的方向就很直接。从右到左的方向则带来第二个困难：必须证明，PTS 的无类型转换关系可以用 $LF$ 中的声明式相等来模拟。这就需要证明 PTS 转换的 Church-Rosser 性质。

*2.8.1　解*<atapl-sol-2-8-1>　为了完成这个定义，必须同时定义以下各项：索引 sort 的解释 $jb(I)_eta subset.eq ZZ$，索引项的解释 $jb(i)_eta in ZZ$，环境与上下文之间的满足关系 $eta models Gamma$，以及环境与命题之间的满足关系 $eta models P$。定义如下。

$ & eta models emptyset \
  & eta models Gamma, x : I && quad "若" eta models Gamma "且" eta(x) in jb(I)_eta \
  & eta models Gamma, P && quad "若" eta models P \
  & eta models P_1 and P_2 && quad "若" eta models P_1 "且" eta models P_2 \
  & eta models i_1 <= i_2 && quad "若" jb(i_1)_eta <= jb(i_2)_eta $

$ jb(x)_eta & = eta(x) \
  jb(q)_eta & = q \
  jb(q i)_eta & = q times jb(i)_eta \
  jb(i_1 + i_2)_eta & = jb(i_1)_eta + jb(i_2)_eta \
  jb("int")_eta & = ZZ \
  jb({x : I | P})_eta & = { z in ZZ | eta[x |-> z] models P } $

最后，$Gamma models i : I$ 定义为 $forall eta . thin eta models Gamma ==> jb(i)_eta in jb(I)_eta$。

*3.2.7　解*<atapl-sol-3-2-7>　所有的 TL 定型规则对任意代换都是封闭的。因此，对 TL 可定型的封闭项作任何代换，所得的项都是可定型的。特别地，$S(t_1)$ 是 TL 可定型的。

*3.2.18　解*<atapl-sol-3-2-18>

+ $t arrow.t$ 蕴涵 $er(t) arrow.t$，这直接由条件正确性定理的第 2 部分得出。现在假定 $t arrow.b$，即 $t$ 终止。根据可靠性定理，$t$ 不可能终止于卡住的状态，因此对某个值 $v$ 有 $t stt^* v$。根据条件正确性的第 1 部分，这蕴涵 $er(t) -->^* er(v)$。根据引理 3.2.9 的第 1 部分，$er(v)$ 也是一个值。由于所有的值都是终止状态（这很容易证明），所以 $er(t) arrow.b$。
+ 从右到左的蕴涵直接由条件正确性的第 1 部分得出。反过来，假定 $er(t) -->^* er(v)$。根据可靠性，$t$ 的求值不会卡住，并且根据本推论的第 1 部分，存在一个 TL 值 $v'$ 使得 $t stt^* v'$。根据条件正确性的第 1 部分，有 $er(t) -->^* er(v')$。而假设又给出 $er(t) -->^* er(v)$，由于 $-->$ 是确定性的，可以得出 $er(v') = er(v)$，证毕。

*3.2.19　解*<atapl-sol-3-2-19>　（概要）存在更好的补全：可以为 $"tt"$ 的两次出现赋予不同的标签。

*3.4.2　解*<atapl-sol-3-4-2>　两次递归调用都只能指定 $rho_i, rho_o$ 为实际参数，因此所有中间参数和结果最终都会落在同样的两个区域中，也就是最外层提供给函数的那两个参数区域。

*3.4.3　解*<atapl-sol-3-4-3>　$n$ 元区域抽象可以转换为一串嵌套的一元区域抽象，但必须决定：语义所要求的那些中间区域闭包分配在哪里。下面的解答特意做到，翻译 $n$ 元应用时不产生任何净堆分配：

$ (lambda rho_1, ..., rho_n . t) at rho & => (lambda rho' . (lambda rho_1 . dots.c (lambda rho_n . t) at rho' dots.c) at rho') at rho \
  f thin ra(rho_1, ..., rho_n) & => new rho' . f thin ra(rho') thin ra(rho_1) dots.c ra(rho_n) $

*3.4.4　解*<atapl-sol-3-4-4>　应用区域抽象时（即每次提到 $f$ 时），必须分配一个闭包来容纳区域参数和函数体的自由变量，因为普通的 BL 参数未必会立即提供。参数 $rho'$ 用来选择在哪个区域中分配这个闭包。它不出现在 TT 的 letrec 语法中，因为这次闭包分配隐含在 letrec 构造里；在 TT 中，它出现在应用区域抽象的原始语法里：

$ t ::= f[rho_1, ..., rho_k] at rho' $

这在 RAL 中可以表示为 $f thin ra(rho_1, ..., rho_k, rho')$。

*3.4.5　解*<atapl-sol-3-4-5>　区域抽象的闭包就分配在区域 $rho$ 中。这个闭包包含 λ 表达式的自由变量的值。TT 的本意是，应用区域抽象时查阅这个闭包，以便把这些变量移到 $rho'$ 中的最终闭包里。然而，由于语法要求每当 $t_1$ 或 $t_2$ 中提到 $f$ 时都必须应用区域抽象，这些自由变量在应用点上其实仍处于作用域之中。又由于区域抽象的体也是静态已知的，实际上不需要在 $rho$ 中分配任何东西；事实上，TT 的一个实际实现 ML Kit（参见 §3.8）就不分配这个闭包。但在最初提出 TT 时，人们还没有意识到这一点。

*3.4.6　解*<atapl-sol-3-4-6>　对求值关系的推导作简单的归纳，可以证明：若 $t_bul sRAL t'_bul$ 且 $t_bul prec.eq t$，则存在 $t'$ 使得 $t sRAL t'$ 且 $t'_bul prec.eq t'$。

把这条引理应用于原来的 $t_bul$ 的归约的每一步。在 $Y = "bv"$ 的情形下，注意 $"bv" prec.eq t$ 蕴涵 $"bv" = t$。

*3.5.2　解*<atapl-sol-3-5-2>　证明中唯一值得留意的问题是，代换会把某一类变量替换为另一个语法类的成分（例如把区域变量替换为位置）。不过可以看到，在定型规则中，凡是要求某个成分是类型变量、区域变量或效应变量（而不是位置或效应之类）的地方，它都处于绑定位置，因而不受代换的影响。

*3.5.13　解*<atapl-sol-3-5-13>　引用操作需要有形式语义，因此必须像 TAPL 第 13 章那样，为求值判断和定型判断加上存储和存储定型。但这会破坏区域变量的词法作用域，而规则（re-Dealloc）要正确运作，恰恰离不开词法作用域。因此，区域分配与回收的整套语义处理都需要重做。具体做法可以参见 Calcagno、Helsen 和 Thiemann（2002）。

*3.6.1　解*<atapl-sol-3-6-1>　不是。它可定型（当且）仅当输入程序满足我们对 fix 算子使用的语法限制，并且在带递归的（无区域的）F 中可定型，而且整个程序的类型要么是 bool，要么是类型变量。如果输入程序不是良类型的，就永远不可能给它加上区域注解：只需擦除所有与区域有关的语法，就可以把 $emptyset tack t :_phi T$ 的推导转换为带递归的 System F 中 $emptyset tack er(t) : er(T)$ 的推导。（当然，$er(T)$ 就是去掉区域注解后的 $T$，方式与 $er(t)$ 类似。）这样擦除之后，每条 RTL 类型规则要么变成一条熟知的 F 规则，要么变成由任意判断推出其自身的恒等规则。

*3.6.3　解*<atapl-sol-3-6-3>　分析那个子表达式时收集到的约束，根本没有蕴涵 $rho_5$ 在 $phi$ 中。直到把 $m$ 应用的两边组合起来时，$rho_5$ 才出现。（关键在于，new 必须在分析每个子项的过程中构造；只看原始的类型树和约束，除了在根部之外，并不能直接看出在哪里插入 new 才有用。）

*3.6.4　解*<atapl-sol-3-6-4>　效应多态的作用是，在类型的多态变体中，强制不同箭头构造的效应部分之间保持一定的关系。在一阶程序中，每个类型至多有一个箭头，因此不需要显式的效应多态。

*5.2.1　解*<atapl-sol-5-2-1>　“$x$ 具有值 $v$ 的 singleton 类型”这一断言可以直接写成 $x = v$。值 $v$ 的 singleton 类型可以写成 ${x | x = v}$，相应地，该断言也可以写成 $x : {x | x = v}$。

*5.2.2　解*<atapl-sol-5-2-2>　${x | x : ptr {{y | y = 0} ; "int"} or x : ptr {{y | y = 1} ; "int" ; "int"}}$。

*5.2.3　解*<atapl-sol-5-2-3>　假定仍用 $listinv$ 这个公式构造子来规定内存的内容是良类型的。于是，函数规约为：

$ "Pre" & = r_1 : ptr {"int" ; "int"} and r_2 : "list" "int" and listinv rM \
  "Post" & = r_R : "list" "int" and listinv rM $

*5.2.4　解*<atapl-sol-5-2-4>　这里的难点在于表达有关序列的性质。可以添加一个新的类型构造子，也可以干脆使用全称量词。

$ "Pre" & = listinv rM and forall i . (0 <= i and i < r_2) => (r_1 + 4 * i) : ptr {"list" "int"} \
  "Post" & = listinv rM $

*5.2.5　解*<atapl-sol-5-2-5>　这里给出数组元素是结构这一较复杂情形的解答。必须添加类型构造子 $"array" S$，其中 $S$ 是结构类型。再添加公式 $("sizeof" S thin N)$，表示结构 $S$ 的大小是 $N$ 字节。

为了处理公式构造子 $"sizeof"$，添加以下两条规则：

$ () / ("sizeof" W thin 4) quad quad ("sizeof" S thin N) / ("sizeof" (W ; S) thin (N + 4)) $

对数组作索引可以得到指向元素的指针，前提是索引没有越过数组的边界。为了检查边界，必须从内存中取得数组的长度，因此还必须添加一个要求，即内存的内容是良类型的。

$ (A : "array" S quad ("sizeof" S thin N) quad 0 <= I quad I < (sel M thin A) quad listinv M) / ((A + 4 + I * N) : ptr {S}) $

*5.3.1　解*<atapl-sol-5-3-1>　第一个程序片段结束时，符号状态是 $sigma = {r_a = b + 1, r_b = b, r_c = (b + 1) + 2, r_d = b + 1}$。第二个程序片段得到的符号状态是 $sigma = {r_1 = b + 1, r_2 = b, r_c = (b + 1) + 2, r_d = b + 1}$。注意，如果考虑到寄存器的重命名，二者的符号状态是相同的。#footnote[原书此句未写完（“…once we consider the”），这里按文意补全。——译者注]

*5.3.2　解*<atapl-sol-5-3-2>　在第一个代码片段中加入新指令后，块末尾的符号状态变为 $sigma = {r_a = 3, r_b = b, r_c = (b + 1) + 2, r_d = b + 1}$。寄存器 $r_a$ 的符号状态与第二个代码片段中相应寄存器（$r_1$）的符号状态不同。

*5.3.4　解*<atapl-sol-5-3-4>　关键在于，对于图 5-2 第 6 行的 load 结果，符号求值器掌握着精确的信息，因而每次使用这个值，都必须证明它具有正确的类型。我们必须让 VCGen “忘掉”对 load 结果的精确描述，只保留“它是一个类型为 $ptr {"int"}$ 的值”这一事实。为此，紧接在 load 之后添加一个不变式注解：

```
   ...
6  LCons:   rt := Mem[rx]        ; Load the first data
7           INV rt : ptr {int} ∧ rx : ptr {maybepair; mp_list} ∧ listinv rM
8           ...
```

遇到这个不变式时，VCGen 为所有寄存器假定新值，并假定不变式对这些值成立。这实际上意味着，事实 $sel m_1 thin x_1 : ptr {"int"}$ 只需在第一次遇到该不变式时证明一次。还要注意，不变式必须保留有关活跃寄存器的所有有用信息。对于寄存器 $r_x$，我们知道它不等于零，并且具有类型 $"mp_list"$，因此它是指向列表单元的指针。

*5.3.5　解*<atapl-sol-5-3-5>　假定代理中每个起始于地址 $L$ 的函数，都有一个前置条件 $"Pre"_L$ 和一个后置条件 $"Post"_L$。代理生产者可以用注解来给出它们。例如，在 JVML 中，它们以类型的形式写在包含代理的 .class 文件的一个特殊表里。再假定寄存器集合是 $r_1, ..., r_n$，其中被调用者保存寄存器是 $r_1, ..., r_"CS"$。与原来的符号求值器不同，现在必须为每条返回指令确定它属于哪个函数，从而确定使用哪个后置条件。一种做法是让符号求值器多带一个参数，指明返回指令所用的后置条件。这里改用另一种做法：假定每条返回指令都有注解，标明它所属函数的起始地址。我们还假定每个函数的开头都有一个与前置条件相对应的不变式。现在可以这样扩展符号求值器：

$ "SE"(i, sigma) = cases(
  ...,
  (sigma "Post"_L) & "若" Pi_i = "return"_L,
  (sigma "Pre"_L) and & "若" Pi_i = "call" L,
  quad forall x_("CS"+1) . ... . x_n . (sigma' "Post"_L) => "SE"(i + 1, sigma'),
) $

其中 $sigma' = sigma[r_("CS"+1) = x_("CS"+1), ..., r_n = x_n]$。因此，遇到函数调用时，先断言前置条件成立，再修改符号状态，让所有非被调用者保存寄存器取任意值。状态 $sigma'$ 模拟调用之后的状态：在这个状态下假定后置条件成立，然后继续符号求值。

*5.3.6　解*<atapl-sol-5-3-6>　这样扩展符号求值器：

$ "SE"(i, sigma) = cases(
  ...,
  "false" & "若" Pi_i = "UNREACHABLE",
) $

注意，求值确实在那一点停止，但我们要求代理生产者证明这个上下文永远不可达。如果这个程序点位于一次函数调用之后，而被调用的函数永不返回，后置条件为 false（就像题目中的 myexit 函数那样），代理生产者就真能给出 false 的证明。如果程序点位于一个条件分支之后，而且可以证明这个分支总会跳转，那么在该点也能证明 false。

*5.3.7　解*<atapl-sol-5-3-7>　我们把程序中的每个标签也看作逻辑中的一个零元构造子，表示该标签所在位置的程序计数器。我们扩展符号求值器，让它读取间接跳转之后的注解，并要求证明跳转的目标地址等于所声明的目的地之一。除此之外，间接跳转按条件分支来处理。

$ "SE"(i, sigma) = cases(
  ...,
  ((sigma e) = L_1 or (sigma e) = L_2) and & "若" Pi_i = "jump at" e,
  quad ((sigma e) = L_1 => "SE"(L_1, sigma)) and & "且" Pi_(i+1) = "JUMPDEST"(L_1, L_2),
  quad ((sigma e) = L_2 => "SE"(L_2, sigma)),
) $

*5.4.1　解*<atapl-sol-5-4-1>　这里只证明 cons 规则的可靠性。须证明如下陈述：$models_M forall E . forall W . (E : "list" W) and (E != 0) => E : ptr {W ; "list" W}$。假定蕴涵式的左边成立，由 $models_M$ 的定义（见 §5.4）可推出 $(M(E) = W and M(E + 4) = "list" W)$。由此即可验证蕴涵式的右边：$models_M E : ptr {W ; "list" W}$。

*5.4.6　解*<atapl-sol-5-4-6>　设 $rho_1$ 是一个满足 $models_M rho_1 "Pre"$ 的状态。我们假定 $"Dom"(M) subset.eq "Addr"$ 且 $models_M "VC"$。按照约定，程序中的第一条指令（位于程序计数器 1 处）是不变式 $"INV" "Pre"$。令 $sigma_1 = {r_1 = x_1, ..., r_n = x_n}$，$tau_1 = {x_1 = rho_1 r_1, ..., x_n = rho_1 r_n}$，于是 $rho_1 = tau_1 compose sigma_1$。又因 $"SE"(1, sigma_1) = sigma_1 "Pre"$，所以 $models_M tau_1 "SE"(1, sigma_1)$。由此可以确立，归纳假设对第一条指令成立：$"IH"(1, rho_1, sigma_1, tau_1)$。

对转移步数作归纳可以证明：对于从初始状态 $(1, rho_1)$ 可达的任意 $(i, rho)$，存在 $sigma$ 和 $tau$ 使得 $"IH"(i, rho, sigma, tau)$。此外，要么 $i$ 指向一条返回指令，要么程序可以继续向前执行。基础情形由上面的论证得出，归纳步骤用定理 5.4.4 证明。

*5.5.1　解*<atapl-sol-5-5-1>

```
all (λa : ι.
       (imp (hastype a (ptr (seq1 int)))
            (addr a)))
```

*5.5.2　解*<atapl-sol-5-5-2>　谓词 $forall a . a : ptr {"int"} => addr a$ 的证明为：

#derivation(infer($forall a . a : ptr {"int"} => addr a$, name: [$"alli"^a$],
  infer($a : ptr {"int"} => addr a$, name: [$"impi"^u$],
    infer($addr a$, name: [ptraddr], $overline(a : ptr {"int"})^u$))))

这个证明的 LF 表示如下。注意，由于采用了高阶表示，参数 $a$ 和假设 $u$ 都具有恰当的作用域。

```
alli (λa : ι.(imp (hastype a (ptr (seq1 int)))
                  (addr a)))
     (impi (hastype a (ptr (seq1 int)))
           (addr a)
           (λu : pf (hastype a (ptr (seq1 int)))
              (ptraddr a (seq1 int) u)))
```

上面的表示使用了图 5-11 中声明的 LF 常量，以及如下的 ptraddr 声明：

$ "ptraddr" : Pi A : iota . Pi S : s . "pf" ("hastype" A thin ("ptr" S)) -> "pf" ("addr" A) $

*6.2.1　解*<atapl-sol-6-2-1>　“当”的方向（$s' = t'$ 蕴涵 $s <=>^* t$）直接由对称性和传递性得出。对于“仅当”的方向，假设 $s <=>^* t$。我们断言 $s$ 和 $t$ 有一个公共的归约结果（即存在 $u$ 使得 $s =>^* u$ 且 $t =>^* u$）：

*证明*　对 $s <=>^* t$ 作归纳。

_基础步骤：_ 假设 $s <=>^* t$ 成立是因为 $s => t$。那么令 $u$ 为 $t$。

_归纳步骤（对称性）：_ 假设 $s <=>^* t$ 成立是因为 $t <=>^* s$。由归纳，$t$ 和 $s$ 有一个公共的归约结果 $u$。

_归纳步骤（传递性）：_ 假设 $s <=>^* t$ 成立是因为 $s <=>^* u'$ 且 $u' <=>^* t$。由归纳，$s$ 和 $u'$ 有一个公共的归约结果 $s''$，$u'$ 和 $t$ 有一个公共的归约结果 $t''$。于是 $u' =>^* s''$ 且 $u' =>^* t''$，因此由合流性，存在 $u$ 使得 $s'' =>^* u$ 且 $t'' =>^* u$。因此 $u$ 是 $s$ 和 $t$ 的一个公共归约结果。□

我们已经证明了 $s$ 和 $t$ 有一个公共的归约结果 $u$。注意到 $s =>^* s'$ 且 $s =>^* u$。由合流性，存在 $r$ 使得 $s' =>^* r$ 且 $u =>^* r$。但 $s'$ 是一个正规形，因此 $r = s'$。故 $u =>^* s'$。类似地，$u =>^* t'$。于是由合流性，$s'$ 和 $t'$ 必定有一个公共的归约结果，但它们又都是正规形，所以它们必定相等。

*6.2.2　解*<atapl-sol-6-2-2>　对推导作归纳。这里给出 Q-Ext 的情形，其他情形都很直接。对于 Q-Ext，选取 $x$ 使之不在 $s$ 或 $t$ 中自由出现。由归纳，$s thin x <=>^* t thin x$。容易用归纳法证明 $lambda x : T_1 . s thin x <=>^* lambda x : T_1 . t thin x$（反复使用 QR-Abs 即可）。由 QR-Eta，$lambda x : T_1 . s thin x => s$ 且 $lambda x : T_1 . t thin x => t$。因此，由对称性和传递性，$s <=>^* t$。

*6.2.3　解*<atapl-sol-6-2-3>　设 $T$ 和 $T'$ 是任意两个不同的类型。令 $t$ 为 $lambda x : T . (lambda y : T' . y) thin x$。由 QR-Abs 和 QR-Beta，$t$ 归约为 $lambda x : T . x$；而由 QR-Eta，$t$ 归约为 $lambda y : T' . y$。这两个项是不同的正规形，因此它们没有公共的归约结果。

*6.3.1　解*<atapl-sol-6-3-1>　$s$ 是 $lambda x : Unit . x$，$t$ 是 $lambda x : Unit . unit$。

*6.6.3　解*<atapl-sol-6-6-3>　逻辑等价 $x : b tack x iss x : b$ 成立，但 $tack x iss x : b$ 不成立。

*6.6.4　解*<atapl-sol-6-6-4>　逻辑等价 $tack lambda x : b . x iss lambda x : b . k : b -> b$ 成立，但 $y : b tack lambda x : b . x iss lambda x : b . k : b -> b$ 不成立。

*证明*　首先证明前一个逻辑等价成立。假设 $tack s iss t : b$，要证明 $tack (lambda x : b . x) thin s iss (lambda x : b . k) thin t : b$。只需证明 $tack (lambda x : b . x) thin s peq (lambda x : b . k) thin t : b$ 即可。由 $tack s iss t : b$ 可得 $tack s peq t : b$。由反演，$s whn s'$，$t whn t'$，并且 $tack s' ppeq t' : b$。由于上下文为空，并且只存在一个常量，容易验证 $s' = t' = k$。因此 $((lambda x : b . x) thin s) whn k$ 且 $((lambda x : b . k) thin t) whn k$。所要的结论随之得出。

再证明后一个逻辑等价不成立。令 $s = t = y$。那么显然 $y : b tack s iss t : b$。然而，$((lambda x : b . x) thin s) whn y$ 而 $((lambda x : b . k) thin t) whn k$，并且 $y$ 和 $k$ 不是路径等价的。因此 $(lambda x : b . x) thin s$ 和 $(lambda x : b . k) thin t$ 不是算法式等价的，从而在 $b$ 上也不是逻辑等价的。□

*6.9.2　解*<atapl-sol-6-9-2>　对 $T$ 作归纳。$T = Unit$ 的情形是平凡的，$T = b$ 的情形由算法式传递性（引理 6.5.4）得出。

假设 $T = T_1 -> T_2$。那么 $Gamma tack s iss t : T_1 -> T_2$ 且 $Gamma tack t iss u : T_1 -> T_2$，要证明 $Gamma tack s iss u : T_1 -> T_2$。假设 $Gamma' supset.eq Gamma$ 且 $Gamma' tack s' iss u' : T_1$，则要证明 $Gamma' tack s thin s' iss u thin u' : T_2$。

由逻辑对称性（引理 6.9.1），$Gamma' tack u' iss s' : T_1$，于是由归纳，$Gamma' tack u' iss u' : T_1$。由逻辑等价的定义，可以推出 $Gamma' tack s thin s' iss t thin u' : T_2$，以及 $Gamma' tack t thin u' iss u thin u' : T_2$。由归纳，$Gamma' tack s thin s' iss u thin u' : T_2$。

*6.9.10　解*<atapl-sol-6-9-10>

_情形 T-Const：_ $t = k$，$T = b$。

由主引理，$Gamma' tack k iss k : b$。因此 $Gamma' tack gamma(k) iss delta(k) : b$，因为 $k$ 不含自由变量。

_情形 Q-Refl：_ 由归纳假设的第一个子句直接得出。

_情形 Q-Symm：_ 由归纳假设和逻辑对称性直接得出。

_情形 Q-Trans：_ 由逻辑对称性，$Gamma' tack delta iss gamma : Gamma$，因此由逻辑传递性，$Gamma' tack delta iss delta : Gamma$。因此，由归纳（使用 $gamma$ 和 $delta$），$Gamma' tack gamma(s) iss delta(t) : T$；又由归纳（使用 $delta$ 和 $delta$），$Gamma' tack delta(t) iss delta(u) : T$。由逻辑传递性，$Gamma' tack gamma(s) iss delta(u) : T$。

_情形 Q-Abs：_ $s = lambda x : T_1 . s_2$，$t = lambda x : T_1 . t_2$，$T = T_1 -> T_2$。

我们要证明 $Gamma' tack gamma(lambda x : T_1 . s_2) iss delta(lambda x : T_1 . t_2) : T_1 -> T_2$。假设 $Gamma'' supset.eq Gamma'$ 且 $Gamma'' tack s' iss t' : T_1$，则要证明 $Gamma'' tack (lambda x : T_1 . gamma(s_2)) thin s' iss (lambda x : T_1 . delta(t_2)) thin t' : T_2$。由逻辑弱头封闭性，只需证明 $Gamma'' tack [x |-> s'] gamma(s_2) iss [x |-> t'] delta(t_2) : T_2$。

由逻辑单调性，$Gamma'' tack gamma iss delta : Gamma$。于是 $Gamma'' tack gamma[x |-> s'] iss delta[x |-> t'] : (Gamma, x : T_1)$。因此，由归纳，$Gamma'' tack gamma[x |-> s'](s_2) iss delta[x |-> t'](t_2) : T_2$，这等价于所要的结论。

_情形 Q-App：_ $s = s_1 thin s_2$，$t = t_1 thin t_2$，$T = T_2$。#footnote[原书误作 $T = T_(12)$，这里已径改。——译者注]

由归纳，$Gamma' tack gamma(s_1) iss delta(t_1) : T_1 -> T_2$ 且 $Gamma' tack gamma(s_2) iss delta(t_2) : T_1$。由于 $Gamma' supset.eq Gamma$，根据逻辑关系的定义可以得出 $Gamma' tack gamma(s_1) thin gamma(s_2) iss delta(t_1) thin delta(t_2) : T_2$。也就是说，$Gamma' tack gamma(s_1 thin s_2) iss delta(t_1 thin t_2) : T_2$。

_情形 Q-Ext：_ $s = s$，$t = t$，$T = T_1 -> T_2$。

我们要证明 $Gamma' tack gamma(s) iss delta(t) : T_1 -> T_2$。假设 $Gamma'' supset.eq Gamma'$ 且 $Gamma'' tack s' iss t' : T_1$，则要证明 $Gamma'' tack gamma(s) thin s' iss delta(t) thin t' : T_2$。

由逻辑单调性，$Gamma'' tack gamma iss delta : Gamma$。于是 $Gamma'' tack gamma[x |-> s'] iss delta[x |-> t'] : (Gamma, x : T_1)$。因此，由归纳，$Gamma'' tack gamma[x |-> s'](s thin x) iss delta[x |-> t'](t thin x) : T_2$。也就是说，$Gamma'' tack gamma(s) thin s' iss delta(t) thin t' : T_2$，这正是所要的。

*6.9.12　解*<atapl-sol-6-9-12>　由可靠性，$Gamma tack s_1 equiv t_1 : T_1 -> T_2$ 且 $Gamma tack s_2 equiv t_2 : T_1$。由 Q-App，$Gamma tack s_1 thin s_2 equiv t_1 thin t_2 : T_2$。由完备性，$Gamma tack s_1 thin s_2 peq t_1 thin t_2 : T_2$。

*6.9.13　解*<atapl-sol-6-9-13>　关键在于，算法的左边和右边并不相互作用，唯一的例外是：路径等价中一旦匹配失败，算法就会提前退出。也就是说，除了提前终止之外，跟踪算法的执行时，可以只看箭头的一边，而忽略另一边的项。因此，可以设计一个分别独立地考虑每一边的终止度量。

为此，定义度量 $M(Gamma tack s peq t : T)$ 为 $Gamma tack s peq s : T$ 的推导（如果存在）的大小加上 $Gamma tack t peq t : T$ 的推导（如果存在）的大小。类似地定义度量 $M(Gamma tack p ppeq q : T)$。不难证明，算法每次递归调用时，度量都会减小。同样不难证明，所有的正规化都会终止，因为要寻找的正规化推导已经包含在度量所计的那些推导之中。

剩下的只需证明这个度量确实有定义，即存在 $Gamma tack s peq s : T$ 和 $Gamma tack t peq t : T$ 的推导。根据算法的完备性，这可以由假设 $Gamma tack s : T$ 和 $Gamma tack t : T$ 得出。

这一策略之所以奏效，恰恰是因为算法的两边不相互作用。如果两边相互作用，它就会失效。例如，在 full $F_(<:)$ 的算法（TAPL 第 28 章）中，右边的有界全称类型会影响上下文，而上下文又会影响左边变量的提升。另一方面，在 kernel $F_(<:)$ 的算法中，左右两边的界必须相同，因此两边确实各自独立（尽管由于逆变，所考虑的那一边会来回切换）。

*6.9.14　解*<atapl-sol-6-9-14>　第一，扩展基本的算法式性质（对称性、传递性、弱头封闭性和单调性）的证明，以处理新的算法。这些证明都很直接。

第二，如下定义逻辑等价：

$Gamma tack s iss t : T$ 当且仅当下列条件之一成立：
- $T = Unit$；
- 或 $T = b$ 且 $Gamma tack s peq t : b$；
- 或 $T = T_1 -> T_2$，并且对所有的 $s'$、$t'$ 以及所有的 $Gamma' supset.eq Gamma$，若 $Gamma' tack s' iss t' : T_1$，则 $Gamma' tack s thin s' iss t thin t' : T_2$；
- 或 $T = T_1 times T_2$，且 $Gamma tack s.1 iss t.1 : T_1$ 且 $Gamma tack s.2 iss t.2 : T_2$。

第三，扩展基本的逻辑性质（对称性、传递性、弱头封闭性和单调性）的证明，以处理逻辑等价的新定义。这些证明也都很直接。

第四，扩展主引理，使之涵盖积类型（其他情形不变）：

_情形：_ $T = T_1 times T_2$

+ 假设 $Gamma tack s iss t : T_1 times T_2$。我们要证明 $Gamma tack s peq t : T_1 times T_2$。逻辑等价的定义给出 $Gamma tack s.1 iss t.1 : T_1$，于是由归纳得出 $Gamma tack s.1 peq t.1 : T_1$。类似地，$Gamma tack s.2 peq t.2 : T_2$。因此，$Gamma tack s peq t : T_1 times T_2$。
+ 假设 $Gamma tack p ppeq q : T_1 times T_2$。我们要证明 $Gamma tack p iss q : T_1 times T_2$。算法给出 $Gamma tack p.1 ppeq q.1 : T_1$，于是由归纳得出 $Gamma tack p.1 iss q.1 : T_1$。类似地，$Gamma tack p.2 iss q.2 : T_2$。因此 $Gamma tack p iss q : T_1 times T_2$。

最后，扩展基本定理的证明，使之涵盖新的定型情形和等价情形：

_情形 T-Pair：_ $t = pair(t_1, t_2)$，$T = T_1 times T_2$。

由归纳，$Gamma' tack gamma(t_1) iss delta(t_1) : T_1$，于是由逻辑弱头封闭性，$Gamma' tack gamma(pair(t_1, t_2)).1 iss delta(pair(t_1, t_2)).1 : T_1$。类似地，$Gamma' tack gamma(pair(t_1, t_2)).2 iss delta(pair(t_1, t_2)).2 : T_2$。因此 $Gamma' tack gamma(pair(t_1, t_2)) iss delta(pair(t_1, t_2)) : T_1 times T_2$。

_情形 T-Proj1：_ $t = t_1.1$，$T = T_1$。

我们要证明 $Gamma' tack gamma(t_1.1) iss delta(t_1.1) : T_1$。由归纳，$Gamma' tack gamma(t_1) iss delta(t_1) : T_1 times T_2$，所要的结论由逻辑等价的定义得出。

_情形 T-Proj2：_ 与 T-Proj1 的情形类似。

_情形 Q-Pair：_ $s = pair(s_1, s_2)$，$t = pair(t_1, t_2)$，$T = T_1 times T_2$。

由归纳，$Gamma' tack gamma(s_1) iss delta(t_1) : T_1$，于是由逻辑弱头封闭性，$Gamma' tack gamma(pair(s_1, s_2)).1 iss delta(pair(t_1, t_2)).1 : T_1$。类似地，$Gamma' tack gamma(pair(s_1, s_2)).2 iss delta(pair(t_1, t_2)).2 : T_2$。因此 $Gamma' tack gamma(pair(s_1, s_2)) iss delta(pair(t_1, t_2)) : T_1 times T_2$。

_情形 Q-Proj1：_ $s = s_1.1$，$t = t_1.1$，$T = T_1$。

我们要证明 $Gamma' tack gamma(s_1.1) iss delta(t_1.1) : T_1$。由归纳，$Gamma' tack gamma(s_1) iss delta(t_1) : T_1 times T_2$，所要的结论由逻辑等价的定义得出。

_情形 Q-Proj2：_ 与 Q-Proj1 的情形类似。

_情形 Q-Beta-Prod1：_ $s = pair(s_1, s_2).1$，$t = t$，$T = T_1$。

由归纳，$Gamma' tack gamma(s_1) iss delta(t) : T_1$。因此，由逻辑弱头封闭性，$Gamma' tack gamma(pair(s_1, s_2).1) iss delta(t) : T_1$。

_情形 Q-Beta-Prod2：_ $s = pair(s_1, s_2).2$，$t = t$，$T = T_2$。

由归纳，$Gamma' tack gamma(s_2) iss delta(t) : T_2$。因此，由逻辑弱头封闭性，$Gamma' tack gamma(pair(s_1, s_2).2) iss delta(t) : T_2$。

_情形 Q-Ext-Prod：_ $s = s$，$t = t$，$T = T_1 times T_2$。

我们要证明 $Gamma' tack gamma(s) iss delta(t) : T_1 times T_2$。只需证明 $Gamma' tack gamma(s.1) iss delta(t.1) : T_1$ 以及 $Gamma' tack gamma(s.2) iss delta(t.2) : T_2$，二者都直接由归纳得出。

*6.9.15　解*<atapl-sol-6-9-15>　必须在逻辑等价的定义中添加全称类型的情形。最显然的定义是对所有的类型参数作量化，并在相应的实例化后的类型上比较类型应用：

$ Gamma tack s iss t : forall X . T quad "当且仅当" quad "对所有闭类型" T', thin Gamma tack s thin [T'] iss t thin [T'] : [X |-> T'] T $

遗憾的是，这个定义无效，因为逻辑等价是对类型归纳定义的，而类型 $[X |-> T'] T$ 未必比 $forall X . T$ 小。

这个问题与非直谓性（TAPL §23.10）有关。在 $forall X . T$ 中，受量化的类型变量 $X$ 的取值范围包括正在定义的这个类型本身，因此上面那个显然的定义不是良基的。

对于上面这种简单的定义，非直谓性是致命的。有时可以把语言改为直谓的，从而保住这个简单定义；但对于非直谓的语言，就需要更精巧的定义。

解决这个问题的是 Girard 的候选者方法（Girard、Lafont 和 Taylor，1989）。对 Girard 方法的说明超出了这里的讨论范围，但非形式地说，它的做法如下：逻辑等价的定义不对类型作量化，而是对类型的可能解释作量化，这些解释称为*候选者*。重要的是，每个候选者都自带一种逻辑等价概念，它可以独立地定义（即不引用逻辑等价的一般定义）。因此，逻辑等价的定义可以引用任意的候选者，而仍然是良基的。

*7.4.2　提示*<atapl-sol-7-4-2>　首先，通过考虑 $step$ 的不同情形，证明

$ cf(S_1, t_1) step cf(S_2, t_2) quad ==> quad (forall S) (cf(S @ S_2, t_2) term ==> cf(S @ S_1, t_1) term) $

由此推出 (7.7) 的“当”的部分。对于“仅当”的部分，证明集合

$ {(S, t) | (exists S_1, S_2, v) thin S = S_1 @ S_2 et cf(S_2, t) step^* cf(Id, v) et cf(S_1, v) term} $

在归纳地定义终止关系的公理和规则（图 7-2）下是封闭的。

*7.5.4　解*<atapl-sol-7-5-4>　对于性质 (iii)，假定 $R$ 是相容的，对 $Gamma tack t : T$ 的推导作归纳，证明这个定型判断蕴涵 $Gamma tack t R t : T$ 成立。对于性质 (v)，设 $R = union.big_(i in I) R_i$，其中 $I != emptyset$ 且每个 $R_i$ 都是相容的。首先注意，$R$ 至少包含一个关系 $R_i$，所以由 (iii)，$R$ 是自反的。图 7-4 中只有单个假设的相容性性质，$R$ 显然都具有，因为每个 $R_i$ 都具有。对于有多个假设的相容性性质，可以把它们分解为一串单假设的相容性，再利用 $R$ 的传递性（这是我们所假定的）。例如，考虑函数应用的相容性性质。只需证明 $R$ 满足

#math.equation(block: true, numbering: _ => "(A.1)", $ (Gamma tack v_1 R v'_1 : T_1 -> T_2 quad Gamma tack v_2 : T_1) / (Gamma tack v_1 thin v_2 R v'_1 thin v_2 : T_2) $)

以及

#math.equation(block: true, numbering: _ => "(A.2)", $ (Gamma tack v_1 : T_1 -> T_2 quad Gamma tack v_2 R v'_2 : T_1) / (Gamma tack v_1 thin v_2 R v_1 thin v'_2 : T_2) $)

因为这样一来，若 $Gamma tack v_1 R v'_1 : T_1 -> T_2$ 且 $Gamma tack v_2 R v'_2 : T_1$，就得到

$ & Gamma tack v_1 thin v_2 R v'_1 thin v_2 : T_2 && quad "由 (A.1)，因为" Gamma tack v_2 : T_1 \
  & Gamma tack v'_1 thin v_2 R v'_1 thin v'_2 : T_2 && quad "由 (A.2)，因为" Gamma tack v'_1 : T_1 -> T_2 $

从而由传递性得 $Gamma tack v_1 thin v_2 R v'_1 thin v'_2 : T_2$。单假设性质 (A.1) 和 (A.2) 对 $R$ 都成立，因为它们对每个 $R_i$ 都成立：每个 $R_i$ 都是相容的，从而由 (iii) 也是自反的，所以这两条性质都是函数应用的相容性性质的特例。

*7.5.10　解*<atapl-sol-7-5-10>　考虑帧栈

$ S & eq.def Id compose (x.(funr f(x' : Bool) = "if" x' "then" "true" "else" f thin x') thin x) \
  S_T & eq.def Id compose (x.(funr f(x' : T) = "true") thin x) $

注意 $emptyset tack S : Bool lolli Bool$ 且 $emptyset tack S_T : T lolli Bool$。不难看出，对所有 $emptyset tack b : Bool$，有

#math.equation(block: true, numbering: _ => "(A.3)", $ S[b] term quad "当且仅当" quad cf(Id, b) step^* cf(Id, "true") $)

并且对所有 $emptyset tack t : T$，有

#math.equation(block: true, numbering: _ => "(A.4)", $ t term quad "当且仅当" quad cf(Id, S_T [t]) step^* cf(Id, "true") $)

由于 $cx$ 是同余关系（从而 $emptyset tack b cx b' : Bool$ 蕴涵 $emptyset tack S[b] cx S[b'] : Bool$），再由 (A.3) 可以推出 $cx$ 是 true 充分的；因此它包含于 $attach(=, br: "ctx", tr: "true")$。类似地，由 (A.4) 以及 $attach(=, br: "ctx", tr: "true")$ 是同余关系，可以推出后者是充分的，因此包含于 $cx$。

*7.6.7　解*<atapl-sol-7-6-7>　由于 $(-)^(s t)$ 是膨胀的，有 $r subset.eq r^(s t)$；又因为 $r$ 只关联值，所以 $r subset.eq r^(s t v)$。于是由 $(-)^(s t)$ 的单调性，有 $r^(s t) subset.eq r^(s t v s t)$。反过来，由于对任意 $r'$ 都有 $(r')^v subset.eq r'$，所以 $r^(s t v) subset.eq r^(s t)$；再由 $(-)^(s t)$ 是单调且幂等的，得 $r^(s t v s t) subset.eq r^(s t s t) = r^(s t)$。

*7.6.14　提示*<atapl-sol-7-6-14>　(7.26) 的证明与 (7.21) 的证明完全类似，其中用到终止关系的如下性质：

$ (cf(S, v.l) term <==> cf(S', v'.l) term) quad "当且仅当" quad (cf(S compose (x.x.l), v) term <==> cf(S' compose (x.x.l), v') term) $

类似地，(7.27) 的证明可由下式得出：

$ (cf(S, v thin T) term <==> cf(S', v' thin T') term) quad "当且仅当" quad (cf(S compose (x.x thin T), v) term <==> cf(S' compose (x.x thin T'), v') term) $

*7.6.18　解*<atapl-sol-7-6-18>　只需证明

#math.equation(block: true, numbering: _ => "(A.5)", $ (forall n = 0, 1, ...) thin (F_n, F'_n) in funr(r_1, r_2) $)

其中 $F_n$ 和 $F'_n$ 分别是 $F$ 和 $F'$ 按定理 7.4.4 的方式得到的展开。如果 (A.5) 成立，那么由于 $(-)^(s t)$ 是膨胀的，对每个 $n$ 有

$ (F_n, F'_n) in funr(r_1, r_2) subset.eq funr(r_1, r_2)^(s t) $

于是由引理 7.6.8 中的可容许性，有 $(F, F') in funr(r_1, r_2)^(s t)$。由于 $(r_2)^(s t) = r_2$，再由引理 7.6.13 得 $(F, F') in funr(r_1, r_2)^(s t v) = funr(r_1, r_2)$。下面对 $n$ 作归纳来证明 (A.5)：

_基础情形 $n = 0$：_ 由 $F_0$ 的定义，对任何 $S in "Stack"(T_2)$ 和 $v_1 in "Val"(T_1)$，$cf(S, F_0 thin v_1) term$ 都不成立；$F'_0$ 也类似。因此，对所有 $(v_1, v'_1) in (r_1)^v$ 和任何 $s in "SRel"(T_2, T'_2)$，都有 $(F_0 thin v_1, F'_0 thin v'_1) in s^t$；特别地，这对 $s = (r_2)^s$ 也成立。所以对所有 $(v_1, v'_1) in (r_1)^v$，有 $(F_0 thin v_1, F'_0 thin v'_1) in (r_2)^(s t) = r_2$。因此 $(F_0, F'_0) in funr(r_1, r_2)$。

_归纳步骤：_ 假设 $(F_n, F'_n) in funr(r_1, r_2)$。那么对任何 $(v_1, v'_1) in (r_1)^v$，由 (7.29) 有

$ (sb(f, F_n) sb(x, v_1) t, sb(f, F'_n) sb(x, v'_1) t') in r_2 $

由 $F_(n+1)$ 的定义和推论 7.5.8，有 $emptyset tack F_(n+1) thin v_1 cx sb(f, F_n) sb(x, v_1) t$；类似地，$emptyset tack F'_(n+1) thin v'_1 cx sb(f, F'_n) sb(x, v'_1) t'$。由于 $r_2$ 是闭的，可以应用引理 7.6.8 中的“尊重等价”性质，得出 $(F_(n+1) thin v_1, F'_(n+1) thin v'_1) in r_2$。由于这对任何 $(v_1, v'_1) in (r_1)^v$ 都成立，所以 $(F_(n+1), F'_(n+1)) in funr(r_1, r_2)$。

*7.6.19　解*<atapl-sol-7-6-19>　要证明 $(v, v') in {l_i = r_i}^(i in 1..n)$，必须对每个 $i in 1..n$ 证明 $(v.l_i, v'.l_i) in r_i$。由于每个 $r_i$ 都是闭的，这等价于证明 $(v.l_i, v'.l_i) in (r_i)^(s t)$，即对 $(r_i)^s$ 中的所有 $(S, S')$，$cf(S, v.l_i) term <==> cf(S', v'.l_i) term$ 成立。由 $v$ 的定义，$cf(S, v.l_i) term <==> cf(S, v_i) term$；$v'$ 也类似。所以只需证明 $cf(S, v_i) term <==> cf(S', v'_i) term$；而根据假设，$(v_i, v'_i) in r_i$ 且 $(S, S') in (r_i)^s$，所以它成立。

*7.6.20　解*<atapl-sol-7-6-20>　要证明 $(lambda X . v, lambda X . v') in lambda r . cal(R)(r)$，必须对每个 $T_1, T'_1 in "Typ"$ 和 $r in "TRel"(T_1, T'_1)$ 证明 $((lambda X . v) thin T_1, (lambda X . v') thin T'_1) in cal(R)(r)$。由于每个 $cal(R)(r)$ 都是闭的，这等价于证明 $((lambda X . v) thin T_1, (lambda X . v') thin T'_1) in cal(R)(r)^(s t)$，即对所有 $(S, S') in cal(R)(r)^s$，$cf(S, (lambda X . v) thin T_1) term <==> cf(S', (lambda X . v') thin T'_1) term$ 成立。但 $cf(S, (lambda X . v) thin T_1) term <==> cf(S, sb(X, T_1) v) term$；$v'$ 也类似。所以只需证明 $cf(S, sb(X, T_1) v) term <==> cf(S', sb(X, T'_1) v') term$；而根据假设，$(sb(X, T_1) v, sb(X, T'_1) v') in cal(R)(r)$ 且 $(S, S') in cal(R)(r)^s$，所以它成立。#footnote[原书此解答中有几处 $T$/$T_1$、$S$/$S'$、$v$/$v'$ 的笔误，这里已径改。——译者注]

*7.6.21　提示*<atapl-sol-7-6-21>　要证明 $("if" v "then" t_1 "else" t_2, "if" v' "then" t'_1 "else" t'_2) in r = (r)^(s t)$，只需对所有 $(S, S') in (r)^s$ 证明

$ cf(S, "if" v "then" t_1 "else" t_2) term <==> cf(S', "if" v' "then" t'_1 "else" t'_2) term $

或者等价地，

$ cf(S compose (x."if" x "then" t_1 "else" t_2), v) term <==> cf(S' compose (x."if" x "then" t'_1 "else" t'_2), v') term $

为此，证明

$ (S compose (x."if" x "then" t_1 "else" t_2), S' compose (x."if" x "then" t'_1 "else" t'_2)) in (Id_Bool)^s $

*7.6.22　解*<atapl-sol-7-6-22>　对任何 $(S, S') in (r_2)^s$，由关于 $t$、$t'$ 的假设以及 $ex(r_1, cal(R)(r_1))$ 的定义（图 7-5）可以推出

$ (S compose (y.unpk(X, x, y, t)), S' compose (y.unpk(X, x, y, t'))) $

属于 $ex(r_1, cal(R)(r_1))^s$。因此，若 $(v, v') in ex(r_1, cal(R)(r_1))^(s t v) subset.eq (ex(r_1, cal(R)(r_1))^s)^t$，则

$ cf(S compose (y.unpk(X, x, y, t)), v) term <==> cf(S' compose (y.unpk(X, x, y, t')), v') term $

从而 $cf(S, unpk(X, x, v, t)) term <==> cf(S', unpk(X, x, v', t')) term$。由于这对所有 $(S, S') in (r_2)^s$ 都成立，可以推出

$ (unpk(X, x, v, t), unpk(X, x, v', t')) in (r_2)^(s t) = r_2 $#footnote[原书此解答末尾两处误作 $S$ 和 $v$、$t$，这里已径改为 $S'$ 和 $v'$、$t'$。——译者注]

*7.6.23　解*<atapl-sol-7-6-23>　对任何 $(S, S') in (r_2)^s$，由关于 $t$、$t'$ 的假设可以推出 $(S compose (x.t_2), S' compose (x.t'_2)) in (r_1)^(v s)$。由于 $((r_1)^(v s))^t = r_1$，若 $(t_1, t'_1) in r_1$，则有 $cf(S compose (x.t_2), t_1) term <==> cf(S' compose (x.t'_2), t'_1) term$，从而

$ cf(S, lett(x, t_1, t_2)) term <==> cf(S', lett(x, t'_1, t'_2)) term $

由于这对所有 $(S, S') in (r_2)^s$ 都成立，可以推出

$ (lett(x, t_1, t_2), lett(x, t'_1, t'_2)) in (r_2)^(s t) = r_2 $

*7.7.10　解*<atapl-sol-7-7-10>　由于 $N$ 没有闭值，$ex(X, N)$ 也没有。另一方面，

$ "val" v = lambda Y . funr f(x : forall X . N -> Y) = (f thin x) : Y $

是类型 $forall Y . (forall X . N -> Y) -> Y$ 的一个闭值。如果存在具有所述性质的 $i$ 和 $j$，就可以用它们由 $v$ 构造出一个类型为 $ex(X, N)$ 的闭值，而这是不可能的。（因为 $i(j thin v)$ 和 $v$ 是 ciu 等价的（定理 7.5.7）；所以由 $v term$ 也有 $i(j thin v) term$。因此由习题 7.4.2，对某个 $v'$ 有 $cf(Id, j thin v) step^* cf(Id, v')$，而由习题 7.4.3，$v'$ 是类型为 $ex(X, N)$ 的闭值。）

*8.2.1　解*<atapl-sol-8-2-1>　在撰写本书时，名义模块系统究竟能走多远，还完全是一个悬而未决的问题。Odersky、Cremet、Röckl 和 Zenger（2003）最近朝这个方向迈出了一步。

*8.5.3　解*<atapl-sol-8-5-3>　定义 `m1` 为模块

```
module m1 = mod {
  type X = Int
  val c = 0
  val f = succ
}
```

并定义 `m2` 为模块

```
module m2 = mod {
  type X = Bool
  val c = true
  val f = not
}.
```

定义 `M` 为表达式 `if flip() then m1 else m2`，其中函数 `flip:unit→bool` 每次调用时交替返回 true 和 false。现在考虑项 `t = M.f(M.c)`。它是良类型的，因为 `M.f : M.X→M.X` 且 `M.c : M.X`。但 `t` 的求值会出错：要么把 `succ` 应用于类型为 `Bool` 的值，要么把 `not` 应用于类型为 `Int` 的值。

*8.5.4　解*<atapl-sol-8-5-4>　在按名调用的设定下，变量不能再看作确定的，因为它们代表未求值的模块表达式。因此，我们无法把不确定的模块表达式绑定到变量上来使之“确定化”，结果就没有办法使用它的类型分量。

*8.5.5　解*<atapl-sol-8-5-5>　考虑以下声明：

```
signature I = sig { type X
                    val x : X }
module m = mod { type X = Int
                 val x = 5 }
module n = mod { type X = Bool
                 val x = true }
```

那么项 `(λx : (m:>I).X ...)((m:>I).x)` 是良类型的，但项 `(λx : (n:>I).X ...)((m:>I).x)` 不是。

*8.5.6　解*<atapl-sol-8-5-6>　例如，我们可能在两个不同的散列表中对同一个值求散列，得到两个散列码；由于二者类型相同，可以拿来比较，却会（出人意料地）发现它们不同。反过来，我们也可能运气不好，把两个不同的值散列到同一个散列码上。

*8.5.7　解*<atapl-sol-8-5-7>　考虑签名

```
signature INTDICT =
  sig {
    type T
    val insert : T × Int → T
    val lookup : T × Int → Bool
  }
```

如果 `M` 和 `N` 都用整数列表来实现 `INTDICT`，但 `M` 要求列表有序，而 `N` 不要求，那么把 `N.lookup` 与 `M.lookup` 互换使用，就可能找不到已插入的键。

*8.5.9　解*<atapl-sol-8-5-9>　签名

```
signature J = sig {
  type X : *→*
  type Y : * }
```

是 `I` 的一个回避 `m` 的超签名。对每个类型 `A`，签名

```
signature KA = sig {
  type X : *→*
  type Y = X(A) }
```

也是 `I` 的一个回避 `m` 的超签名。但签名 `J` 是每个签名 `KA` 的真超签名，所以 `J` 不可能是主签名；而只要 `A` 和 `B` 是不等价的类型，签名 `KA` 和 `KB` 又不可比较。

System $F_(<=)$ 中的一个例子，参见 Ghelli 和 Pierce（1992）。

*8.7.1　解*<atapl-sol-8-7-1>　因为那样一来，就没有办法得到 `(dict1:>Dict).X` 这个完全抽象的类型的实例，因而永远无法往字典里放入任何东西。

*8.7.2　解*<atapl-sol-8-7-2>

#align(center, table(columns: 3, stroke: none, align: (right, center, left), inset: (x: 4pt, y: 3pt),
  [`sig { CD1, ..., CDn } where m = M`], [=], [`sig { CD1 where m=M, ..., CDn where m=M }`],
  [`type X where m = M`], [=], [`type X`],
  [`type X = T where m = M`], [=], [`type X = T`],
  [`val x : T where m = M`], [=], [`val x : T`],
  [`module m : I where m = M`], [=], [`module m : (I is M)`],
  [`module n : I where m = M`], [=], [`module n : I`　（若 `m` ≠ `n`）],
  [`sig { CD1, ..., CDn } is M`], [=], [`sig { CD1 is M, ..., CDn is M }`],
  [`type X is M`], [=], [`type X = M.X`],
  [`type X = T is M`], [=], [`type X = T`],
  [`val x : T is M`], [=], [`val x : T`],
  [`module m : I is M`], [=], [`module m : (I is M.m)`],
))

*8.8.1　解*<atapl-sol-8-8-1>　函子签名是描述模块层函数的签名；而签名族本身是从模块到签名的函数。函子签名的体是以函子参数为索引的签名族。或者，用 Sannella、Sokolowski 和 Tarlecki（1992）提出的口号来说：参数化的（程序规约）≠（参数化的程序）规约。

从某种意义上说，在一阶模块系统中，并不真正需要函子签名本身，因为不存在作为变量的函子。我们只需说，一族模块具有一族签名，每个模块实例确定一个相应的签名实例。但如果要支持高阶模块或分离编译，就需要一种记法来表示“F 是一个实现签名 I 的函子”。

*8.8.2　解*<atapl-sol-8-8-2>　可以，但要确保 `dictFun` 函子在结果中把参数作为一个子模块包含进来：

```
module dictFun =
  λk:ordered.
    mod {
      module key = k
      ... (as before) ...
    }

signature DictFun =
  Πk:Ordered.
    sig {
      module key = k
      type Dict : *→*
      val new : ∀V. Dict V
      val add : ∀V. Dict V → key.X → V → Dict V
      val member : ∀V. Dict V → key.X → Bool
      val lookup : ∀V. Dict V → key.X → V
    }
```

或者更简洁地，`DictFun = Πm:K. (D where k = m)`。

*8.8.4　解*<atapl-sol-8-8-4>　`compose8` 函子需要 9 个类型参数，`compose16` 需要 17 个。注意，在这一系列例子中，每个函子真正做有用工作的部分，与前一个函子一样大，而“烦人的参数化”的数量却指数式地增长。

*8.8.5　解*<atapl-sol-8-8-5>　设 `HashFun` 是一个 generative 的散列表函子。如果由 subsumption 可以把 `HashFun` 看作 applicative 的，那么它的两个实例就会确定同一个抽象类型，不同的散列表也就可能混淆。

*8.10.1　解*<atapl-sol-8-10-1>　我们所说的模块对应于“.c”文件，它包含过程和函数定义、类型定义以及全局变量的声明。把过程、函数和变量声明为 `static`，就可以使它们成为私有的；否则就认为它们是导出的。我们所说的签名对应于“.h”文件，它包含过程和函数的头部、类型定义以及全局变量的声明。模块编译后的版本对应于“.o”文件，它们链接起来（例如在 Unix 中使用 `ld` 命令），就成为完整的可执行程序。

*8.10.2　解*<atapl-sol-8-10-2>　要把 Java 的模块化特性与本章描述的特性作严格比较，其实相当困难。不过，这里可以谈几点看法。

Java 中的类是一种中等规模的程序组织手段，往往也是一个抽象单元：它维护各字段之间有意义的不变式，并且只允许通过它自己的方法访问这些字段。在这些方面，类就像模块。然而，Java 的类没有类型分量。反过来，我们也不会对模块作类的实例化这样的操作（即对一个类使用 `new` 来得到一个对象）。此外，Java 中的类不是编译单元：一般来说，不可能把一个类与它所引用的其他类分开编译（例如，因为允许相互递归的引用）。

Java 中的对象也有点像模块，它提供一组命名的分量；然而，与类一样，对象不包含类型分量#footnote[……除了在带虚类型的实验性扩展中（Thorup，1997；Torgersen，1998；Igarashi 和 Pierce，1999，等等）。]，只包含方法（函数）和字段（存放对象指针的引用单元）。

Java 的接口和抽象类（其所有方法都是虚的）都有点像本章所说的签名，因为它们描述对象的分量，而不提供实现。

在 Java 中，接口和抽象类可以用来实现分离编译，不过风格与这里讨论的分离编译有所不同。做法是先定义一个接口 `I`，再定义一个实现 `I` 的类，并另外定义一个类，它期望得到某个实现 `I` 的对象。这两个类可以彼此分开编译。

Java 的包也有助于组织和划分大型软件系统的命名空间，但它们并不具备我们所说的模块的许多特征：包不是分离编译的单元，也没有“包的签名”这一概念。由此看来，给包配上签名，就可以把包变成更像真正的模块的东西。Bauer、Appel 和 Felten（1999）探索了这种扩展。

*9.1.4　解*<atapl-sol-9-1-4>　T-TLet 中的前提 $Gamma tack T_2 kk *$ 保证局部变量 $X$ 只出现在定义它的作用域之内，而不出现在 $T_2$ 中。如果省略这个附加条件，那么不仅 $tack (lett(X, Nat, lambda y : X . y + 1)) : Nat -> Nat$ 可以成立，$tack (lett(X, Nat, lambda y : X . y + 1)) : X -> Nat$ 也可以成立。于是，像

$ (lett(X, Nat, lambda y : X . y + 1)) thin (lett(X, Nat times Nat, {5, 4})) $

这样的代码会通过类型检查，因为函数可以定型为 $X -> Nat$，参数可以定型为 $X$。然而，这段代码在运行时会试图给一个序对加一，因此理应拒绝。

*9.1.5　解*<atapl-sol-9-1-5>　如果在简单类型 λ 演算中加入原始定义，我们大概会希望允许类型变量出现在类型中（这需要扩展类型的语法），并允许类型定义出现在上下文中。不过，与 $llet$ 不同，这里每个类型变量都会有定义（并且 kind 都是 $*$，因为这个语言没有类型算子）。这些定义会产生一种上下文敏感的类型等价关系，它完全基于展开定义；因此，加入 $F^omega$ 的规则 T-Eq 是合适的。

由于没有类型算子，或许还可以进一步扩展，允许带参数、元数固定的类型定义，即允许上下文中出现 $X(Y_1, Y_2) = Y_1 -> Y_2$ 这样的定义，再允许类型中出现 $X$ 的完全应用，如 $X(Nat, Bool -> Bool)$。这样就可能出现参数个数不对的不良构类型（例如单独的 $X$ 或 $X(Nat)$），因此可能需要一个类型良构性判断。

*9.1.8　解*<atapl-sol-9-1-8>　这个逻辑关系与第 6 章中的逻辑关系具有相同的性质（都是单调的部分等价关系，并且对弱头展开封闭），理由也相同。

*A.1　引理*

+ 若 $Gamma tack S isb T kk K$ 且 $Gamma' supset.eq Gamma$，则 $Gamma' tack S isb T kk K$。
+ 若 $Gamma tack S isb T kk K$，则 $Gamma tack T isb S kk K$。
+ 若 $Gamma tack S isb T kk K$ 且 $Gamma tack T isb U kk K$，则 $Gamma tack S isb U kk K$。
+ 若 $Gamma tack S isb T kk K$，且 $Gamma atk S' whr^* S$，$Gamma atk T' whr^* T$，则 $Gamma tack S' isb T' kk K$。□

主引理的相应版本也成立。但现在并非所有路径都是弱头正规的，所以我们在第 2 部分中把这一点明确列为要求：

*A.2　引理〔主引理〕*

+ 若 $Gamma tack S isb T kk K$，则 $Gamma atk S <=> T kk K$。
+ 若 $Gamma atk S <-> T kk K$，其中 $S$ 和 $T$ 是路径（一个被应用零次或多次的变量），且 $Gamma atk S arrow.b.double S$，$Gamma atk T arrow.b.double T$，则 $Gamma tack S isb T kk K$。□

*证明*　对 $K$ 作联立归纳。□

由于代换的逻辑等价的定义已经改变，需要重新验证它是等价关系。

*A.3　引理*

+ 若 $Gamma' tack gamma isb delta kk Gamma$，则 $Gamma' tack delta isb gamma kk Gamma$。
+ 若 $Gamma' tack gamma isb gamma' kk Gamma$ 且 $Gamma' tack gamma' isb gamma'' kk Gamma$，则 $Gamma' tack gamma isb gamma'' kk Gamma$。□

*证明*

+ 由引理 A.1(2) 得出。
+ 假定 $X kk K in Gamma$。那么与以前一样，由引理 A.1(3) 有 $Gamma' tack gamma(X) isb gamma''(X) kk K$。

  另一种情形是 $X kk K = T in Gamma$。这时可以推出若干结论，其中包括 $Gamma' tack gamma(X) isb gamma'(X) kk K$，$Gamma' tack gamma(T) isb gamma'(X) kk K$，$Gamma' tack gamma'(X) isb gamma''(X) kk K$，以及 $Gamma' tack gamma'(X) isb gamma''(T) kk K$。于是由引理 A.1(2,3)，$Gamma' tack gamma(X) isb gamma''(X) kk K$，$Gamma' tack gamma(T) isb gamma''(X) kk K$ 且 $Gamma' tack gamma(X) isb gamma''(T) kk K$，正是所要证明的。□

最后是基本定理：

*A.4　定理〔基本定理〕*

+ 若 $Gamma tack T kk K$ 且 $Gamma' tack gamma isb delta kk Gamma$，则 $Gamma' tack gamma(T) isb delta(T) kk K$。
+ 若 $Gamma tack S equiv T kk K$ 且 $Gamma' tack gamma isb delta kk Gamma$，则 $Gamma' tack gamma(S) isb delta(T) kk K$。□

*证明*　对推导作归纳。大多数情形与第 6 章中相应的证明完全相同（只是从项的 λ 演算换成了类型的 λ 演算）。新规则 Q-Def 和 K-Def 的情形直接由关于 $gamma$ 和 $delta$ 的假设得出。K-All 和 Q-All 的情形彼此类似，这里只概述前者。

_情形 Q-All：_#footnote[原书此处标作 Q-All，但所述为 K-All 的情形。——译者注] $Gamma tack forall X kk K_1 . T_2 kk *$，因为 $Gamma, X kk K_1 tack T_2 kk *$。

利用主引理，有 $Gamma', X kk K_1 tack gamma[X |-> X] isb delta[X |-> X] kk Gamma, X kk K_1$。由归纳假设，有 $Gamma', X kk K_1 tack (gamma[X |-> X]) T_2 isb (delta[X |-> X]) T_2 kk *$。由主引理，$Gamma', X kk K_1 atk (gamma[X |-> X]) T_2 <=> (delta[X |-> X]) T_2 kk *$。于是 $Gamma' atk gamma(forall X kk K_1 . T_2) <-> delta(forall X kk K_1 . T_2) kk *$。全称量化的类型是弱头正规的，所以最后再用一次主引理，$Gamma' tack gamma(forall X kk K_1 . T_2) isb delta(forall X kk K_1 . T_2) kk *$。□

由于代换的逻辑等价的定义变得更复杂，“恒等代换与其自身逻辑相关”这一事实不再是主引理的直接推论。

*A.5　引理*　设 $gamma$ 是恒等代换。若 $Gamma tack wf$，则 $Gamma tack gamma isb gamma kk Gamma$。□

*证明*　对 $Gamma tack wf$ 的证明作归纳。

_情形 CTX-Type：_ $Gamma = Gamma', x : T$，且 $Gamma' tack wf$。

由归纳假设。

_情形 CTX-Kind：_ $Gamma = Gamma', X kk K$，且 $Gamma' tack wf$。

由归纳假设，有 $Gamma' tack gamma isb gamma kk Gamma'$。由单调性，$Gamma tack gamma isb gamma kk Gamma'$。最后，由主引理有 $Gamma tack X isb X kk K$，所以 $Gamma tack gamma isb gamma kk Gamma$。

_情形 CTX-Def：_ $Gamma = Gamma', X kk K = T$，且 $Gamma' tack T kk K$。

由归纳假设和单调性，同样有 $Gamma tack gamma isb gamma kk Gamma'$。由基本定理，$Gamma tack T isb T kk K$。于是由弱头展开，$Gamma tack X isb T kk K$，$Gamma tack T isb X kk K$，且 $Gamma tack X isb X kk K$。因此，$Gamma tack gamma isb gamma kk Gamma$。□

*A.6　推论〔完备性〕*　若 $Gamma tack S kk K$，$Gamma tack T kk K$，且 $Gamma tack S equiv T kk K$，则 $Gamma atk S <=> T kk K$。□

*证明*　对恒等代换应用基本定理。□

*A.7　推论〔终止性〕*　若 $Gamma tack S kk K$ 且 $Gamma tack T kk K$，则 $Gamma atk S <=> T kk K$ 是可判定的（即确定性的证明搜索必定终止，结果或成功或失败）。□

*证明*　由完备性可知 $Gamma atk S <=> S kk K$ 且 $Gamma atk T <=> T kk K$。对前者的算法作归纳可以证明，$S$ 和 $T$ 的比较必定终止。□

*9.1.9　解*<atapl-sol-9-1-9>　举一个例子，等价

$ X kk (* => * => *) = (lambda Y kk (* => *) . Y thin Nat) tack X (lambda Z kk * . Z) equiv X (lambda Z kk * . Nat) $

是可证明的，因为可以证明两边都等价于 $Nat$。#footnote[原书所给 $X$ 的 kind 与其定义不符，似应为 $(* => *) => *$。——译者注]然而，对同样定义的 $X$，有 $X (lambda Z kk * . Nat) equiv.not X (lambda Z kk * . Bool)$。

Pfenning 和 Schürmann（1998）给出了一个语法判据，可以找出一类单射的类型算子：它们只有在给定等价的参数时才产生等价的结果，因此实现可以对它们作特殊处理。

*9.2.1　解*<atapl-sol-9-2-1>　一个等价的最精确接口是

$ Pi m : (Sigma m' : mb(*) . mb(!m')) . thin (Sigma m'' : mb(* = !m.1 times !m.1) . mb(!m.1 times !m.1)) $

它是无穷多个接口的子接口，例如

$ Pi m : (Sigma m' : mb(*) . mb(!m')) . thin (Sigma m'' : mb(*) . mb(!m'')) $

和

$ Pi m : (Sigma m' : mb(* = Nat) . mb(Nat)) . thin (Sigma m'' : mb(* = Nat times Nat) . mb(Nat times Nat)) $

*9.2.2　解*<atapl-sol-9-2-2>　若 $Nat <: Top$，那么可以仿照记录的深度子类型，允许 $mb(Nat) <: mb(Top)$。与此相反，接口 $mb(* = Nat)$ 和 $mb(* = Top)$ 必须互不相关，因为包含类型 $Nat$ 的模块不是包含类型 $Top$ 的模块，反之亦然。为了看清会出什么问题，假定 $mb(* = Nat) <: mb(* = Top)$，并设 $M$ 是模块 $mb(Nat)$。那么 $M : mb(* = Nat)$，由 subsumption 又可得出 $M : mb(* = Top)$。这样就可以证明 $!M equiv Nat$ 且 $!M equiv Top$，从而 $Nat equiv Top$。

*9.2.3　解*<atapl-sol-9-2-3>　由

$ & (lambda m : Sigma m : mb(*) . mb(!m)) . thin mb(mb(lambda X kk * . (!m.1) kk * => *), !m.2) \
  & quad (mb(mb(Nat kk *), mb(3 kk Nat)) :> Sigma m : mb(*) . mb(!m)) $

或者使用语法糖，由

$ & "let" m = mb(mb(Nat kk *), mb(3 kk Nat)) :> Sigma m : mb(*) . mb(!m) \
  & "in" \
  & quad mb(mb(lambda X kk * . (!m.1) kk * => *), !m.2) $

定义的模块满足接口 $Sigma m' : mb(* => *) . mb((!m')(Nat))$；更一般地，对任何类型 $T$，它都满足接口 $Sigma m' : mb(* => *) . mb((!m')(T))$。但是，如果一个接口同时是所有这些接口的子接口，这个模块就不满足它。

*9.3.1　解*<atapl-sol-9-3-1>　若 $Nat <: Top$，那么在子 kind 层次中，$Sg(Nat)$ 和 $Sg(Top)$ 应当互不相关。所有 kind 为 $Sg(Nat)$ 的类型都可以证明等价于 $Nat$，因此不应当还能证明它们等价于 $Top$。另见习题 9.2.2。#footnote[原书此处作“Exercise A”，当系交叉引用有误，这里按文意改为习题 9.2.2。——译者注]

*9.3.7　解*<atapl-sol-9-3-7>　仍对 $K$ 的大小作归纳。假定 $Gamma tack S kk Sg(T kk K)$ 且 $Gamma tack T kk K$。

_情形：_ $K = *$，于是 $Sg(T kk K) = Sg(T)$。

由规则 Q-SElim 有 $Gamma tack S equiv T kk Sg(T)$，由 SK-Forget 有 $Gamma tack Sg(T) <: *$，所以由规则 Q-Sub 有 $Gamma tack S equiv T kk *$。

_情形：_ $K = Sg(U)$，于是 $Sg(T kk K) = Sg(T)$。

由规则 Q-SElim 有 $Gamma tack S equiv T kk Sg(S)$。由命题 9.3.4(5)、对 WK-Sing#footnote[原书此处误作 K-Sing。——译者注]的反演以及 SK-Forget，有 $Gamma tack Sg(S) <: *$，所以由 Q-Sub 有 $Gamma tack S equiv T kk *$。由于 $Gamma tack T kk Sg(U)$，由类似的论证有 $Gamma tack T equiv U kk *$，从而 $Gamma tack S equiv U kk *$ 且 $Gamma tack Sg(S) <: Sg(U)$。因此，由 Q-Sub 有 $Gamma tack S equiv T kk Sg(U)$，正是所要证明的。

_情形：_ $K = Pi X kk K_1 . K_2$，于是 $Sg(T kk K) = Pi X kk K_1 . Sg(T thin X kk K_2)$。

由命题 9.3.4(4)#footnote[原书此处误作 9.3.4(5)。——译者注]和反演，有 $Gamma, X kk K_1 tack wf$，所以由命题 9.3.2(1) 和 K-App，$Gamma, X kk K_1 tack S thin X kk Sg(T thin X kk K_2)$。同理，$Gamma, X kk K_1 tack T thin X kk K_2$。由归纳假设，$Gamma, X kk K_1 tack S thin X equiv T thin X kk K_2$。因此，由规则 Q-Ext 有 $Gamma tack S equiv T kk Pi X kk K_1 . K_2$。

_情形：_ $K = Sigma X kk K_1 . K_2$，于是 $Sg(T kk K) = Sg(pi_1 T kk K_1) times Sg(pi_2 T kk sb(X, pi_1 T) K_2)$。

由 K-Fst 和 K-Snd，有 $Gamma tack pi_1 S kk Sg(pi_1 T kk K_1)$ 和 $Gamma tack pi_2 S kk Sg(pi_2 T kk sb(X, pi_1 T) K_2)$。再由 K-Fst 和 K-Snd，有 $Gamma tack pi_1 T kk K_1$ 和 $Gamma tack pi_2 T kk sb(X, pi_1 T) K_2$，所以由归纳假设，有 $Gamma tack pi_1 S equiv pi_1 T kk K_1$ 和 $Gamma tack pi_2 S equiv pi_2 T kk sb(X, pi_1 T) K_2$。#footnote[原书此处误作 $pi_1 S equiv pi_2 T$，这里已径改。——译者注]因此，由规则 Q-Pair-Ext 有 $Gamma tack S equiv T kk Sigma X kk K_1 . K_2$，正是所要证明的。

按照图 9-9 中的定义，即使 $T$ 不具有 kind $K$，$Sg(T kk K)$ 也可能是良构的 kind；例如，取 $T = Nat$，$K = Sg(Nat -> Nat)$。这时 $Gamma tack Nat kk Sg(Nat kk Sg(Nat -> Nat))$ 成立，但 $Gamma tack Nat equiv Nat kk Sg(Nat -> Nat)$ 不成立。

*9.3.8　解*<atapl-sol-9-3-8>　利用命题 9.3.6 的性质，可以证明 Q-Beta-Fst 的可容许性。#footnote[原书把命题 9.3.6 误称为“Fact”，又把推导中 $T_2$ 的 kind 误作 $Sg(T_1 kk K_2)$，这里已径改。——译者注]

#derivation(infer($Gamma tack pi_1 {T_1, T_2} equiv T_1 kk K_1$,
  infer($Gamma tack pi_1 {T_1, T_2} kk Sg(T_1 kk K_1)$,
    infer($Gamma tack {T_1, T_2} kk Sg(T_1 kk K_1) times K_2$,
      infer($Gamma tack T_1 kk Sg(T_1 kk K_1)$, $Gamma tack T_1 kk K_1$),
      $Gamma tack T_2 kk K_2$))))

Q-Beta-Snd 的证明完全类似，而类似的思路也适用于 Q-AppAbs：#footnote[原书推导中 $T_2$ 的 kind 误作 $K_(12)$，这里已径改为 $K_(11)$。——译者注]

#derivation(infer($Gamma tack (lambda X kk K_(11) . T_(12)) thin T_2 equiv sb(X, T_2) T_(12) kk sb(X, T_2) K_(12)$,
  infer($Gamma tack (lambda X kk K_(11) . T_(12)) thin T_2 kk Sg(sb(X, T_2) T_(12) kk sb(X, T_2) K_(12))$,
    infer($Gamma tack (lambda X kk K_(11) . T_(12)) kk (Pi X kk K_(11) . Sg(T_(12) kk K_(12)))$,
      infer($Gamma, X kk K_(11) tack T_(12) kk Sg(T_(12) kk K_(12))$, $Gamma, X kk K_(11) tack T_(12) kk K_(12)$)),
    $Gamma tack T_2 kk K_(11)$)))

*9.3.9　解*<atapl-sol-9-3-9>　令 $Gamma_1 eq.def Y kk (Sg(Nat) => *) => *$。那么

$ Y kk (Sg(Nat) => *) => * atk Y (lambda X kk * . X) <=> Y (lambda X kk * . Nat) kk * $

因为
- $Gamma_1 atk Y (lambda X kk * . X) arrow.b.double Y (lambda X kk * . X)$
- $Gamma_1 atk Y (lambda X kk * . Nat) arrow.b.double Y (lambda X kk * . Nat)$
- $Gamma_1 atk Y (lambda X kk * . X) <-> Y (lambda X kk * . Nat) arrow.t *$，#footnote[原书此式右边误作 $Y (lambda X kk * . X)$。——译者注]因为
  - $Gamma_1 atk Y <-> Y arrow.t (Sg(Nat) => *) => *$，并且
  - $Gamma_1 atk lambda X kk * . X <=> lambda X kk * . Nat kk Sg(Nat) => *$，因为
    - $Gamma_1, Z kk Sg(Nat) atk (lambda X kk * . X) thin Z <=> (lambda X kk * . Nat) thin Z kk *$，因为
      - $Gamma_1, Z kk Sg(Nat) atk (lambda X kk * . X) thin Z arrow.b.double Nat$
      - $Gamma_1, Z kk Sg(Nat) atk (lambda X kk * . Nat) thin Z arrow.b.double Nat$
      - $Gamma_1, Z kk Sg(Nat) atk Nat <-> Nat arrow.t *$。

对 $Y kk (* => *) => * atk Y (lambda X kk * . X) <=> Y (lambda X kk * . Nat) kk *$ 的类似证明会失败，因为它要求证明 $Y kk (* => *) => *, Z kk * atk (lambda X kk * . X) thin Z <=> (lambda X kk * . Nat) thin Z kk *$，从而要求证明 $Y kk (* => *) => *, Z kk * atk Z <-> Nat arrow.t *$。

*9.3.11　解*<atapl-sol-9-3-11>　编译时部分是

$ lambda X_m kk * times K_0 . thin {(pi_1 X_m) times (pi_1 X_m), S_0} $

运行时部分是

$ lambda X_m kk * times K_0 . thin lambda x_m : T_0 times (pi_1 X_m) . thin {t_0, {x_m.2, x_m.2}} $

它们所作的计算与直观的阶段分离结果相同，但多接受了一些无用的参数（例如类型序对 $X_m$ 的第二个分量以及序对 $x_m$ 的第一个分量），也多返回了一些无用的结果（$S_0$ 和 $t_0$）。

*9.3.14　解*<atapl-sol-9-3-14>

+ 含有局部模块的项可以这样翻译：#footnote[式中的下标 c 和 r 分别表示编译时部分和运行时部分，即第 9 章中的静态部分（下标 s）和动态部分（下标 d）。——译者注]

  $ lr(|"let" m = M "in" t|) := "let" X_m = lr(|M|)_"c" "in" "let" x_m = lr(|M|)_"r" "in" lr(|t|) $

  两种 let 形式都可以在 $lS$ 中表示为派生形式；也可以扩展语言，把它们作为原始形式。
+ 加入条件模块表达式会破坏阶段区分，因为条件模块中的类型，例如

  $ "if" ... "then" mb(Nat kk *) "else" mb(Unit2 kk *) $

  取决于测试的运行时值。

*10.1.22　解*<atapl-sol-10-1-22>　在 Damas 和 Milner 的类型系统中，有如下推导：

#derivation(infer($emptyset tack lambda z_1 . lett(z_2, z_1, z_2) : X -> X$, name: [dm-Abs],
  infer($z_1 : X tack lett(z_2, z_1, z_2) : X$, name: [dm-Let],
    infer($z_1 : X tack z_1 : X$, name: [dm-Var]),
    infer($z_1 : X; z_2 : X tack z_2 : X$, name: [dm-Var]))))

注意，由于 $X$ 在环境 $z_1 : X$ 中自由出现，对判断 $z_1 : X tack z_1 : X$ 不可能以非平凡的方式应用 dm-Gen。因此，$z_2$ 不可能得到类型方案 $forall X . X$，整个表达式也不可能得到 $X$ 与 $Y$ 不同的类型 $X -> Y$。

*10.1.23　解*<atapl-sol-10-1-23>　不难证明恒等函数具有类型 $int -> int$：

#derivation(infer($Gamma_0 tack lambda z . z : int -> int$, name: [dm-Abs],
  infer($Gamma_0; z : int tack z : int$, name: [dm-Var])))

事实上，这个定型推导中没有任何地方依赖于把 $z$ 的类型选为 $int$，所以完全可以改用类型变量 $X$。而且，构成箭头类型 $X -> X$ 之后，由于 $X$ 不再出现在环境中，可以用 dm-Gen 对 $X$ 作全称量化。

#derivation(infer($Gamma_0 tack lambda z . z : forall X . X -> X$, name: [dm-Gen],
  infer($Gamma_0 tack lambda z . z : X -> X$, name: [dm-Abs],
    infer($Gamma_0; z : X tack z : X$, name: [dm-Var])),
  $X in.not ftv(Gamma_0)$))

值得注意的是，虽然这个定型推导使用了任意选取的类型变量 $X$，最终的定型判断却没有自由的类型变量，因此与 $X$ 的选择无关。下文把上面的定型推导称为 $Delta_0$。

接下来证明，在初始环境 $Gamma_0$ 下，后继函数具有类型 $int -> int$。我们用 $Gamma_1$ 表示 $Gamma_0; z : int$，并且不明确写出对 dm-Var 的使用。

#derivation(infer($Gamma_0 tack lambda z . z pl hk(1) : int -> int$, name: [dm-Abs],
  infer($Gamma_1 tack z pl hk(1) : int$, name: [dm-App],
    infer($Gamma_1 tack pl z : int -> int$, name: [dm-App],
      $Gamma_1 tack pl : int -> int -> int$, $Gamma_1 tack z : int$),
    $Gamma_1 tack hk(1) : int$)))

下文把上面的定型推导称为 $Delta_1$。现在可以为第三个定型判断构建推导。我们用 $Gamma_2$ 表示 $Gamma_0; f : int -> int$。

#derivation(infer($Gamma_0 tack lett(f, lambda z . z pl hk(1), f thin hk(2)) : int$, name: [dm-Let],
  $Delta_1$,
  infer($Gamma_2 tack f thin hk(2) : int$, name: [dm-App],
    $Gamma_2 tack f : int -> int$, $Gamma_2 tack hk(2) : int$)))

为了推出第四个定型判断，我们重用 $Delta_0$，它证明恒等函数具有多态类型 $forall X . X -> X$。我们用 $Gamma_3$ 表示 $Gamma_0; f : forall X . X -> X$。由 dm-Var 和 dm-Inst，既有 $Gamma_3 tack f : (int -> int) -> (int -> int)$，又有 $Gamma_3 tack f : int -> int$。因此，可以构建如下推导：

#derivation(infer($Gamma_0 tack lett(f, lambda z . z, f thin f thin hk(2)) : int$, name: [dm-Let],
  $Delta_0$,
  infer($Gamma_3 tack f thin f thin hk(2) : int$, name: [dm-App],
    infer($Gamma_3 tack f thin f : int -> int$, name: [dm-App],
      $Gamma_3 tack f : (int -> int) -> (int -> int)$, $Gamma_3 tack f : int -> int$),
    $Gamma_3 tack hk(2) : int$)))

第一个和第三个判断在简单类型 λ 演算中是有效的，因为它们既不使用 dm-Gen 也不使用 dm-Inst，并且只用 dm-Let 把单态绑定 $f : int -> int$ 引入环境。第二个判断当然不是：它涉及非平凡的类型方案，在简单类型 λ 演算中甚至不是良构的判断。第四个判断是良构的，但在简单类型 λ 演算中不可推导，因为在表达式 $f thin f thin hk(2)$ 中，$f$ 以两个不相容的类型 $(int -> int) -> (int -> int)$ 和 $int -> int$ 使用。这两个类型都是 $forall X . X -> X$ 的实例，而这正是环境 $Gamma_3$ 中赋予 $f$ 的类型方案。

检查各条规则可知，$Gamma_0 tack hk(1) : T$ 的推导必定以 dm-Var 的一个实例开始，其形式为 $Gamma_0 tack hk(1) : int$。后面可以跟任意多次“先 dm-Gen，后 dm-Inst”，把 $int$ 变成形如 $forall ov(X) . int$ 的类型方案，再变回 $int$。因此，$T$ 必定是 $int$。由于 $int$ 不是箭头类型，应用 $hk(1) thin hk(2)$ 在 $Gamma_0$ 下不可能是良类型的。事实上，由于这个表达式是卡住的，它在任何可靠的类型系统中都不可能是良类型的。

表达式 $lambda f . (f thin f)$ 在简单类型 λ 演算中不是良类型的，因为没有任何类型 $T$ 能与形如 $T -> T'$ 的类型相同，否则 $T$ 就会是它自身的子项。在 DM 中，这个表达式同样不是良类型的，但证明稍微复杂一些。首先必须指出，由于 $f$ 是 λ 绑定的，在环境中只能赋予它一个类型 $T$（而不是类型方案）。其次还必须注意，dm-Gen 不适用于判断 $Gamma_0; f : T tack f : T$（除非以平凡的方式应用），因为类型 $T$ 中的所有类型变量都在环境 $Gamma_0; f : T$ 中自由出现。说明了这两点之后，证明就与简单类型 λ 演算中的相同。

必须注意，上述论证离不开这样一个事实：$f$ 是 λ 绑定的，只能赋予它一个类型，而不是类型方案。事实上，在本题前面的解答中已经证明，如果 $f$ 是 let 绑定的，并且被赋予类型方案 $forall X . X -> X$，那么自应用 $f thin f$ 是良类型的。出于同样的原因，$lambda f . (f thin f)$ 在 System F 的隐式定型变体中是良类型的。上述论证还依赖于类型是有限的这一事实：如果给简单类型 λ 演算加上递归类型，等式 $T = T -> T'$ 就有解，$lambda f . (f thin f)$ 也就是良类型的。

稍后，我们将为 ML-类型系统建立一个类型推断算法，并证明它是正确的和完备的。那时，要证明一个项不是良类型的，只需模拟算法的一次运行，检查它报告失败即可。

*10.3.2　解*<atapl-sol-10-3-2>　我们的假设是 $C, Gamma tack t : forall ov(X)[D] . T$ (1) 和 $C ent sb(vc(X), vc(T)) D$ (2)。不失一般性，还可以假定 $ov(X) disj ftv(C, Gamma, vc(T))$ (3)。由 hmx-Inst 和 (1)，有 $C and D, Gamma tack t : T$，由引理 10.3.1 得到 $C and D and vc(X) = vc(T), Gamma tack t : T$ (4)。我们断言 $vc(X) = vc(T) ent T <= sb(vc(X), vc(T)) T$ (5) 成立；其证明见下一段。把 hmx-Sub 应用于 (4) 和 (5)，得到 $C and D and vc(X) = vc(T), Gamma tack t : sb(vc(X), vc(T)) T$ (6)。由 C-Eq 和 (2)，有 $C and vc(X) = vc(T) ent D$，所以 (6) 可以写成 $C and vc(X) = vc(T), Gamma tack t : sb(vc(X), vc(T)) T$ (7)。最后，(3) 蕴涵 $ov(X) disj ftv(Gamma, sb(vc(X), vc(T)) T)$ (8)。把规则 hmx-Exists 应用于 (7) 和 (8)，得到 $exists ov(X) . (C and vc(X) = vc(T)), Gamma tack t : sb(vc(X), vc(T)) T$ (9)。由 C-NameEq 和 (3)，$exists ov(X) . (C and vc(X) = vc(T))$ 等价于 $C$，因此 (9) 就是目标 $C, Gamma tack t : sb(vc(X), vc(T)) T$。

现在还需确立 (5)。一种可能的证明方法是展开 $ent$ 的定义并对 $T$ 作结构归纳。这里给出另一种公理化的方法。设 $Z$ 对 $T$、$vc(X)$ 和 $vc(T)$ 是新鲜的。由子类型的自反性和 C-ExTrans，有 $ctrue equiv T <= T equiv exists Z . (T <= Z and Z <= T)$，由 $equiv$ 的同余性和 C-ExAnd，它蕴涵 $vc(X) = vc(T) equiv exists Z . (T <= Z and vc(X) = vc(T) and Z <= T)$ (10)。此外，由 C-Eq，有 $(vc(X) = vc(T) and Z <= T) equiv (vc(X) = vc(T) and Z <= sb(vc(X), vc(T)) T) ent (Z <= sb(vc(X), vc(T)) T)$ (11)。结合 (10) 和 (11) 得到 $vc(X) = vc(T) ent exists Z . (T <= Z and Z <= sb(vc(X), vc(T)) T)$，由 C-ExTrans，这就是 $vc(X) = vc(T) ent T <= sb(vc(X), vc(T)) T$。

*10.3.3　解*<atapl-sol-10-3-3>　$ctrue, emptyset tack lambda z . z : int -> int$ 的最简单的推导是语法制导的，与习题 10.1.23 中给出的 Damas-Milner 推导非常相似。

#derivation(infer($ctrue, emptyset tack lambda z . z : int -> int$, name: [hmx-Abs],
  infer($ctrue, z : int tack z : int$, name: [hmx-Var])))

与习题 10.1.23 一样，可以用类型变量 $X$ 代替类型 $int$，再用 hmx-Gen 对 $X$ 作全称量化。

#derivation(infer($ctrue, emptyset tack lambda z . z : forall X[ctrue] . X -> X$, name: [hmx-Gen],
  infer($ctrue, emptyset tack lambda z . z : X -> X$, name: [hmx-Abs],
    infer($ctrue, z : X tack z : X$, name: [hmx-Var])),
  $X disj ftv(ctrue, emptyset)$))

hmx-Gen 的这一实例之所以有效，是由于等价 $ctrue and ctrue equiv ctrue$，以及约束假设等价的判断视为同一判断。

现在如果想用 $int$ 实例化 $X$，可以这样使用 hmx-Inst'：

#derivation(infer($ctrue, emptyset tack lambda z . z : int -> int$, name: [hmx-Inst'],
  $ctrue, emptyset tack lambda z . z : forall X[ctrue] . X -> X$,
  $ctrue ent sb(X, int) ctrue$))

严格地说，这不是 HM(X) 推导，因为 hmx-Inst' 不属于图 10-7 的规则。不过，由于引理 10.3.1 的证明和习题 10.3.2 的解答都是构造性的，可以写出隐藏在它背后的 HM(X) 推导，结果如下：

#derivation(infer($exists Y . (Y = int), emptyset tack lambda z . z : int -> int$, name: [hmx-Exists],
  infer($Y = int, emptyset tack lambda z . z : int -> int$, name: [hmx-Sub],
    infer($Y = int, emptyset tack lambda z . z : Y -> Y$, name: [hmx-Inst],
      infer($Y = int, emptyset tack lambda z . z : forall X . X -> X$, name: [hmx-Gen],
        infer($Y = int, emptyset tack lambda z . z : X -> X$, name: [hmx-Abs],
          infer($Y = int, z : X tack z : X$, name: [hmx-Var])))),
    $Y = int ent Y -> Y <= int -> int$)))

由于 $exists Y . (Y = int)$ 等价于 $ctrue$，结论确实就是所要的判断。

*10.4.1　解*<atapl-sol-10-4-1>　设 $X in.not ftv(Gamma)$ (1)。假定存在一个可满足的约束 $C$ 和一个类型 $T$，使得 $C, Gamma tack t : T$ (2) 成立。由于 (1)，必要时对 $C$ 和 $T$ 作重命名，可以进一步假定 $X in.not ftv(C, T)$ (3)。然后，把引理 10.3.1 应用于 (2)，得到 $C and T = X, Gamma tack t : T$，再由 hmx-Sub 得到 $C and T = X, Gamma tack t : X$ (4)。此外，由 (3) 和 C-NameEq，有 $exists X . (C and T = X) equiv C$。由于 $C$ 是可满足的，$C and T = X$ 也是可满足的。这样就找到了一个可满足的约束 $C'$，使得 $C', Gamma tack t : X$ 成立。

现在，假定 $Gamma$ 是封闭的，$X$ 是任意的。那么 (1) 成立，所以上一段证明了：如果 $t$ 在 $Gamma$ 中是良类型的，那么存在一个可满足的约束 $C'$ 使得 $C', Gamma tack t : X$ 成立。于是由完备性，必有 $C' ent jb(Gamma tack t : X)$。由于 $C'$ 是可满足的，$jb(Gamma tack t : X)$ 也是可满足的。反过来，如果 $jb(Gamma tack t : X)$ 是可满足的，那么由可靠性，$t$ 在 $Gamma$ 中是良类型的。

*10.7.1　解*<atapl-sol-10-7-1>　我们有

$ & "let" Gamma_0 "in" jb(c thin t_1 ... t_n : T') \
  equiv & "let" Gamma_0 "in" exists Z_1 ... Z_n . (and.big_(i=1)^n jb(t_i : Z_i) and c inst Z_1 -> ... -> Z_n -> T') && quad (1) \
  equiv & "let" Gamma_0 "in" exists Z_1 ... Z_n ov(X) . (and.big_(i=1)^n jb(t_i : Z_i) \
  & quad and T_1 -> ... -> T_n -> T <= Z_1 -> ... -> Z_n -> T') && quad (2) \
  equiv & "let" Gamma_0 "in" exists ov(X) . (and.big_(i=1)^n jb(t_i : T_i) and T <= T') && quad (3) $

其中 (1) 由约束生成的定义得出；(2) 由 C-InId 得出；(3) 由 C-Arrow、C-ExAnd 以及引理 10.4.6 得出。

*10.7.2　解*<atapl-sol-10-7-2>　首先必须确保 R-Add 遵守 $subset.eq.sq$（定义 10.5.4）。由于这条规则是纯的，只需证明 $"let" Gamma_0 "in" jb(hk(n_1) pl hk(n_2) : T)$ 蕴涵 $"let" Gamma_0 "in" jb(hat(n_1 + n_2) : T)$。事实上，有

$ & "let" Gamma_0 "in" jb(hk(n_1) pl hk(n_2) : T) \
  equiv & "let" Gamma_0 "in" (jb(hk(n_1) : int) and jb(hk(n_2) : int) and int <= T) && quad (1) \
  equiv & "let" Gamma_0 "in" (int <= int and int <= int and int <= T) && quad (2) \
  equiv & int <= T && quad (3) \
  equiv & "let" Gamma_0 "in" jb(hat(n_1 + n_2) : T) && quad (4) $

其中 (1) 和 (2) 由习题 10.7.1 得出；(3) 由 C-In\* 和子类型的自反性得出；(4) 再次由习题 10.7.1 得出。

其次必须验证：如果格局 $c thin v_1 ... v_k \/ mu$（其中 $k >= 0$）是良类型的，那么它要么是可归约的，要么 $c thin v_1 ... v_k$ 是一个值。

先来验证：类型为 $int$ 的每个良类型的值都形如 $hk(n)$。假设 $"let" Gamma_0; rf M "in" jb(v : int)$ 是可满足的。那么 $v$ 不可能是程序变量，因为良类型的值必定是封闭的。$v$ 不可能是内存位置 $m$，否则 $rf M(m) <= int$ 就是可满足的，但类型构造子 $rf$ 和 $int$ 是不相容的。$v$ 不可能是 $pl$ 或 $pl thin v'$，否则 $int -> int -> int <= int$ 或 $int -> int <= int$ 就是可满足的，但类型构造子 $->$ 和 $int$ 是不相容的。类似地，$v$ 不可能是 λ 抽象。因此，$v$ 必定形如 $hk(n)$，因为只剩下这一种情形。

接下来注意，按照约束生成规则，如果格局 $c thin v_1 ... v_k \/ mu$ 是良类型的，那么某个形如 $"let" Gamma_0; rf M "in" (c inst X_1 -> ... -> X_k -> T and jb(v_1 : X_1) and ... and jb(v_k : X_k))$ 的约束是可满足的。现在对 $c$ 分情形讨论。

- 情形 $c$ 是 $hk(n)$。这时 $Gamma_0(c)$ 是 $int$。由于类型构造子 $int$ 和 $->$ 不相容，所以 $k = 0$。由于 $hk(n)$ 是构造子，该表达式是一个值。
- 情形 $c$ 是 $pl$。可以假定 $k >= 2$，否则该表达式是一个值。这时 $Gamma_0(c)$ 是 $int -> int -> int$，所以由 C-Arrow，上面的约束蕴涵 $"let" Gamma_0; rf M "in" (X_1 <= int and X_2 <= int and jb(v_1 : X_1) and jb(v_2 : X_2))$，由引理 10.4.5，它又蕴涵 $"let" Gamma_0; rf M "in" (jb(v_1 : int) and jb(v_2 : int))$。因此，$v_1$ 和 $v_2$ 都是类型为 $int$ 的良类型的值。由上面的说明，它们必定是整数字面量 $hk(n_1)$ 和 $hk(n_2)$。因此，该格局可以由 R-Add 归约。

*10.7.5　解*<atapl-sol-10-7-5>　首先必须确保 R-Ref、R-Deref 和 R-Assign 遵守 $subset.eq.sq$（定义 10.5.4）。

- 情形 R-Ref。归约是 $rf v \/ emptyset --> m \/ (m |-> v)$，其中 $m in.not "fpi"(v)$ (1)。设 $T$ 是任意的类型。根据定义 10.5.4，目标是证明存在类型变量集合 $ov(Y)$ 和存储类型 $M'$，使得 $ov(Y) disj ftv(T)$、$ftv(M') subset.eq ov(Y)$、$dom(M') = {m}$，并且 $"let" Gamma_0 "in" jb(rf v : T)$ 蕴涵 $exists ov(Y) . "let" Gamma_0; rf M' "in" jb(m \/ (m |-> v) : T \/ M')$。现在有

  $ & "let" Gamma_0 "in" jb(rf v : T) \
    equiv & exists Y . "let" Gamma_0 "in" (rf Y <= T and jb(v : Y)) && quad (2) \
    equiv & exists Y . "let" Gamma_0; rf M' "in" (m inst T and jb(v : M'(m))) && quad (3) \
    equiv & exists Y . "let" Gamma_0; rf M' "in" jb(m \/ (m |-> v) : T \/ M') && quad (4) $

  其中 (2) 由习题 10.7.1 和 C-InEx 得出；(3) 假定 $M'$ 定义为 $m |-> Y$，并由 (1)、C-InId 和 C-In\* 得出；(4) 由约束生成的定义得出。

- 情形 R-Deref。归约是 $!m \/ (m |-> v) --> v \/ (m |-> v)$。设 $T$ 是任意的类型，$M$ 是定义域为 ${m}$ 的存储类型。有

  $ & "let" Gamma_0; rf M "in" jb(!m \/ (m |-> v) : T \/ M) \
    equiv & "let" Gamma_0; rf M "in" exists Y . (rf M(m) <= rf Y and Y <= T and jb(v : M(m))) && quad (1) \
    equiv & "let" Gamma_0; rf M "in" exists Y . (M(m) = Y and Y <= T and jb(v : M(m))) && quad (2) \
    equiv & "let" Gamma_0; rf M "in" (M(m) <= T and jb(v : M(m))) && quad (3) \
    ent & "let" Gamma_0; rf M "in" (jb(v : T) and jb(v : M(m))) && quad (4) \
    equiv & "let" Gamma_0; rf M "in" jb(v \/ (m |-> v) : T \/ M) && quad (5) $

  其中 (1) 由习题 10.7.1 和 C-InId 得出；(2) 由 C-ExTrans 以及 $rf$ 是不变的类型构造子这一事实得出；(3) 由 C-NameEq 得出；(4) 由引理 10.4.5 和 C-Dup 得出；(5) 同样由约束生成的定义得出。

- 情形 R-Assign。归约是 $m := v \/ (m |-> v_0) --> v \/ (m |-> v)$。设 $T$ 是任意的类型，$M$ 是定义域为 ${m}$ 的存储类型。有

  $ & "let" Gamma_0; rf M "in" jb(m := v \/ (m |-> v_0) : T \/ M) \
    ent & "let" Gamma_0; rf M "in" jb(m := v : T) && quad (1) \
    equiv & "let" Gamma_0; rf M "in" exists Z . (rf M(m) <= rf Z and jb(v : Z) and Z <= T) && quad (2) \
    equiv & "let" Gamma_0; rf M "in" exists Z . (M(m) = Z and Z <= T and jb(v : Z)) && quad (3) \
    equiv & "let" Gamma_0; rf M "in" (M(m) <= T and jb(v : M(m))) && quad (4) \
    ent & "let" Gamma_0; rf M "in" jb(v \/ (m |-> v) : T \/ M) && quad (5) $

  其中 (1) 由约束生成的定义得出；(2) 由习题 10.7.1 和 C-InId 得出；(3) 由 $rf$ 是不变的类型构造子这一事实得出；(4) 由 C-NameEq 得出；(5) 的得出方式与上一情形相同。

其次必须验证：如果格局 $c thin v_1 ... v_k \/ mu$（其中 $k >= 0$）是良类型的，那么它要么是可归约的，要么 $c thin v_1 ... v_k$ 是一个值。这里只给出证明概要；类似证明的细节见习题 10.7.2 的解答。

先来验证：每个良类型的值，只要其类型形如 $rf T$，就是一个内存位置。这一断言依赖于类型构造子 $rf$ 是孤立的。

接下来注意，按照约束生成规则，如果格局 $c thin v_1 ... v_k \/ mu$ 是良类型的，那么某个形如 $"let" Gamma_0; rf M "in" (c inst X_1 -> ... -> X_k -> T and jb(v_1 : X_1) and ... and jb(v_k : X_k))$ 的约束是可满足的。现在对 $c$ 分情形讨论。

- 情形 $c$ 是 $rf$。如果 $k = 0$，那么该表达式是一个值；否则，它可以由 R-Ref 归约。
- 情形 $c$ 是 $!$。可以假定 $k >= 1$，否则该表达式是一个值。由 $Gamma_0(!)$ 的定义，上面的约束蕴涵 $"let" Gamma_0; rf M "in" exists Y . (rf Y -> Y <= X_1 -> ... -> X_k -> T and jb(v_1 : X_1))$，由 C-Arrow、引理 10.4.5 和 C-InEx，它又蕴涵 $exists Y . "let" Gamma_0; rf M "in" jb(v_1 : rf Y)$。因此，$v_1$ 是良类型的，其类型形如 $rf Y$。由上面的说明，$v_1$ 必定是一个内存位置 $m$。此外，由于每个良类型的格局都是封闭的，$m$ 必定属于 $dom(mu)$。因此，格局 $! thin v_1 ... v_k \/ mu$ 可以由 R-Deref 归约。#footnote[原书此处误作 $rf v_1 ... v_k \/ mu$，这里已径改。——译者注]
- 情形 $c$ 是 $:=$。可以假定 $k >= 2$，否则该表达式是一个值。与上面一样，可以验证 $v_1$ 必定是一个内存位置，并且属于 $dom(mu)$。因此，该格局可以由 R-Assign 归约。

*10.8.2　解*<atapl-sol-10-8-2>　可以为记录访问运算 $dot.c"."chevron.l ell_b chevron.r$ 指派类型方案 $forall X_b . {ell_b : X_b} -> X_b$。然而，这个类型方案并不令人满意，因为它只允许在 $ell_a$ 和 $ell_c$ 都未定义的记录中访问 $ell_b$。类型方案 $forall X_a X_b . {ell_a : X_a; ell_b : X_b} -> X_b$ 对 $dot.c"."chevron.l ell_b chevron.r$ 也是有效的，但只允许在 $ell_a$ 有定义而 $ell_c$ 未定义的记录中访问 $ell_b$。总之，要令人满意地描述 $dot.c"."chevron.l ell_b chevron.r$，需要一整族类型方案，而其中没有一个是主类型方案（即比其他的都更一般）。记录扩展 $chevron.l dot.c "with" ell_b = dot.c chevron.r$ 也有类似的问题。

一种可能的解决方案是为记录类型配上子类型关系，使得（比如说）${ell_a : T_a; ell_b : T_b}$ 和 ${ell_a : T_a; ell_b : T_b; ell_c : T_c}$ 都是 ${ell_b : T_b}$ 的子类型。这样，$forall X_b . {ell_b : X_b} -> X_b$ 就成为记录访问运算 $dot.c"."chevron.l ell_b chevron.r$ 的一个令人满意的类型方案。事实上，只要一个记录可以具有形如 ${ell_b : T_b}$ 的类型，该运算就适用于它；而由于有了子类型，凡是 $ell_b$ 有定义的记录都满足这一点，不管其他哪些字段有定义。

然而，这只解决了一半问题，因为记录扩展仍然有麻烦。类型方案 $forall X_b . {ell_b : X_b} -> {ell_b : X_b}$ 是有效的，并且使记录扩展适用于任何 $ell_b$ 有定义的记录，这很好。麻烦在于它的返回类型：它表明，在新记录中只能放心地假定 $ell_b$ 有定义。换言之，除 $ell_b$ 之外，所有字段的静态信息都丢失了。引入行的关键动机之一，就是要解决这种严重的精度损失。

*10.8.5　解*<atapl-sol-10-8-5>　请读者自行验证：$X$ 的 kind 必须是 $star.op".""Type"$，$Y$ 的 kind 必须是 $star.op".""Row"({ell})$。把所有上标都显式写出，这个类型是

$ X scripts(->)^"Type" Pi thin (ell^(star.op, emptyset) : int^"Type" ; (Y scripts(->)^("Row"({ell})) partial^(star.op, {ell}) X)) $#footnote[原书把 $ell$ 和 $partial$ 的上标写作 $"Row"(emptyset)$ 与 $"Row"({ell})$；按定义 10.8.3，上标中应只写标签集合，这里已径改。——译者注]

在这个例子中，由于类型构造子 $Pi$ 出现在顶层箭头的右边，可以猜出该类型的 kind 必定是 $star.op".""Type"$。但有时无法猜出一个类型的 kind，因为它可能具有多个 kind；例如，考虑 $partial int$。

*10.8.27　解*<atapl-sol-10-8-27>　为了使证明具有一般性，我们在有子类型的设定下进行证明，即不假定子类型解释为相等。对于子类型的解释，我们作如下假设：类型构造子 $(ell : dot.c ; dot.c)$、$partial$ 和 $Pi$ 必须是协变的；类型构造子 $->$ 和 $Pi$ 必须是孤立的。

先说明一个预备事实：若 $V$ 的定义域是 ${ell_1, ..., ell_n}$，其中 $ell_1 < ... < ell_n$，那么约束 $"let" Gamma_0 "in" jb({V; v} : T)$ 等价于

$ "let" Gamma_0 "in" exists Z_1 ... Z_n Z . (and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) and Pi thin (ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= T) $

请读者利用约束生成规则、$Gamma_0$ 的定义、规则 C-InId 以及上述协变性假设，自行验证这一事实。注意，由 C-Row-LL，对标签 $ell_1, ..., ell_n$ 作置换时，上面的约束不变，因此去掉假设 $ell_1 < ... < ell_n$ 之后，上述事实仍然成立。

现在证明规则 R-Update、R-Access-1 和 R-Access-2 满足主体归约（定义 10.5.4）。由于不涉及存储，目标是证明 $"let" Gamma_0 "in" jb(t : T)$ 蕴涵 $"let" Gamma_0 "in" jb(t' : T)$，其中 $t$ 是可约式，$t'$ 是归约结果。

- 情形 R-Update。我们有：

  $ & "let" Gamma_0 "in" jb({{V; v} "with" ell = v'} : T) \
    equiv & "let" Gamma_0 "in" exists X X' Y . (jb({V; v} : Pi thin (ell : X ; Y)) and jb(v' : X') and Pi thin (ell : X' ; Y) <= T) && quad (1) \
    equiv & "let" Gamma_0 "in" exists X X' Y Z_1 ... Z_n Z . (and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= Pi thin (ell : X ; Y) \
    & quad and jb(v' : X') and Pi thin (ell : X' ; Y) <= T) && quad (2) $

  其中 (1) 由习题 10.7.1 得出，(2) 由预备事实和 C-ExAnd 得出，这里 ${ell_1, ..., ell_n}$ 是 $V$ 的定义域。现在区分两个子情形：

  _子情形 $ell in dom(V)$。_ 不失一般性，可以假定 $ell$ 就是 $ell_1$。那么，由协变性假设，(2) 第二行中的子约束蕴涵 $(ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= Y$，它又蕴涵 $Pi thin (ell_1 : X'; ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= Pi thin (ell : X' ; Y)$。由子类型的传递性，(2) 第二、三行中的子约束蕴涵 $Pi thin (ell_1 : X'; ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= T$。由此以及 C-Ex\*，(2) 蕴涵

  $ & "let" Gamma_0 "in" exists X' Z_2 ... Z_n Z . (jb(v' : X') and and.big_(i=2)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell_1 : X'; ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= T) && quad (3) $

  根据预备事实，它恰好就是 $"let" Gamma_0 "in" jb({V[ell |-> v']; v} : T)$。

  _子情形 $ell in.not dom(V)$。_ 由 C-Row-DL 和 C-Row-LL，项 $(ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$ 可以替换为 $(ell : Z; ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$。因此，仿照上一子情形推理可知，(2) 蕴涵

  $ & "let" Gamma_0 "in" exists X' Z_1 ... Z_n Z . (jb(v' : X') and and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell : X'; ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= T) && quad (4) $

  根据预备事实，它恰好就是 $"let" Gamma_0 "in" jb({V[ell |-> v']; v} : T)$。#footnote[原书 (4) 中误作 $(ell_1 : X'; ...)$，这里已径改为 $(ell : X'; ...)$。——译者注]

- 情形 R-Access-1、R-Access-2。我们有：

  $ & "let" Gamma_0 "in" jb({V; v}.{ell} : T) \
    equiv & "let" Gamma_0 "in" exists X Y . (jb({V; v} : Pi thin (ell : X ; Y)) and X <= T) && quad (1) \
    equiv & "let" Gamma_0 "in" exists X Y Z_1 ... Z_n Z . (and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= Pi thin (ell : X ; Y) \
    & quad and X <= T) && quad (2) $

  其中 (1) 由习题 10.7.1 得出，(2) 由预备事实和 C-ExAnd 得出，这里 ${ell_1, ..., ell_n}$ 是 $V$ 的定义域。现在区分两个子情形：

  _子情形 $ell in dom(V)$，即 (R-Access-1)。_ 不失一般性，可以假定 $ell$ 就是 $ell_1$。那么，由协变性假设，(2) 第二行中的子约束蕴涵 $Z_1 <= X$。由子类型的传递性、引理 10.4.5 以及 C-Ex\*，(2) 蕴涵 $"let" Gamma_0 "in" jb(V(ell) : T)$。

  _子情形 $ell in.not dom(V)$，即 (R-Access-2)。_ 由 C-Row-DL 和 C-Row-LL，项 $(ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$ 可以替换为 $(ell : Z; ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$。因此，仿照上一子情形推理可知，(2) 蕴涵 $"let" Gamma_0 "in" jb(v : T)$。

在着手证明进展性之前，先简要验证：每个类型为 $Pi thin T$ 的良类型的值 $v$ 必定是记录值，即必定形如 ${V; w}$。假定 $"let" Gamma_0; rf M "in" jb(v : Pi thin T)$ 是可满足的。那么，$v$ 不可能是程序变量，因为良类型的值必定是封闭的。此外，$v$ 不可能是内存位置 $m$，因为 $rf M(m) <= Pi thin T$ 是不可满足的：类型构造子 $rf$ 和 $Pi$ 不相容（回忆一下，$Pi$ 是孤立的）。类似地，$v$ 不可能是部分应用的常量或 λ 抽象，因为 $T' -> T'' <= Pi thin T$ 是不可满足的。因此，$v$ 必定是完全应用的构造子。由于语言中仅有的构造子是记录构造子 ${}_L$，$v$ 必定是记录值。（如果语言中有其他构造子，只要它们的返回类型与 $Pi$ 不相容，也可以同样排除。）

现在必须证明：如果格局 $c thin v_1 ... v_k \/ mu$ 是良类型的，那么它要么是可归约的，要么 $c thin v_1 ... v_k$ 是一个值。由良类型的假设，某个形如 $"let" Gamma_0; rf M "in" jb(c thin v_1 ... v_k : T)$ 的约束是可满足的。

- 情形 $c$ 是 ${}_L$。如果 $k$ 小于或等于 $n + 1$（其中 $n$ 是 $L$ 的基数），那么 $c thin v_1 ... v_k$ 是一个值。否则，展开上面的约束可知，它不可能是可满足的，因为 $Pi$ 和 $->$ 不相容；这就导致矛盾。
- 情形 $c$ 是 ${dot.c "with" ell = dot.c}$。与下一情形类似。
- 情形 $c$ 是 $dot.c"."{ell}$。如果 $k = 0$，那么 $c thin v_1 ... v_k$ 是一个值。假定 $k >= 1$。那么约束 $"let" Gamma_0; rf M "in" jb(c thin v_1 : T)$ 是可满足的。由习题 10.7.1，这蕴涵 $"let" Gamma_0; rf M "in" jb(v_1 : Pi thin (ell : X ; Y))$ 是可满足的。因此，$v_1$ 必定是一个记录值，并且该格局可以由 R-Access-1 或 R-Access-2 归约。

*10.8.33　解*<atapl-sol-10-8-33>　要使扩展成为严格的，只需这样限制它在初始环境 $Gamma_0$ 中的绑定：

$ chevron.l dot.c "with" ell = dot.c chevron.r : forall X Y . Pi thin (ell : "abs" ; Y) -> X -> Pi thin (ell : "pre" X ; Y) $

这个新绑定不如原来的一般，它要求输入记录中没有字段 $ell$。操作语义不需要修改，因为严格扩展在有定义时与自由扩展一致。

（自由）限制的操作语义的定义留给读者。它在初始环境中的绑定应当是：

$ dot.c without chevron.l ell chevron.r : forall X Y . Pi thin (ell : X ; Y) -> Pi thin (ell : "abs" ; Y) $

原则上不必猜测这个绑定：借助用完全记录对有限记录的编码（10.8.32），就能把它找出来。严格限制则要求输入记录中存在该字段，可以为它指派以下类型方案：

$ dot.c without chevron.l ell chevron.r : forall X Y . Pi thin (ell : "pre" X ; Y) -> Pi thin (ell : "abs" ; Y) $

*10.8.34　解*<atapl-sol-10-8-34>　所谓“在期望一个字段较少的记录的上下文中提供一个字段较多的记录”，是一种非形式的说法，可以理解为“向定义域类型为 $Pi thin (ell : "abs" ; T')$ 的函数提供一个类型为 $Pi thin (ell : "pre" T ; T')$ 的参数”；或者更一般地，理解为“编写这样一个程序，它要成为良类型的，就要求某个形如 $Pi thin (ell : "pre" T ; T') <= Pi thin (ell : "abs" ; T')$ 的约束可满足”。在使 $"pre" cle "abs"$ 成立的非结构子类型序中，这样的约束等价于 $ctrue$。相反，如果子类型解释为相等，这样的约束就等价于 $cfalse$。换言之，正是定律 $"pre" T <= "abs" equiv ctrue$ 产生了宽度子类型。

值得拿没有行的类型系统作一比较，看看那里如何定义宽度子类型。在这样的类型系统中，记录类型形如 ${ell_1 : T_1; ...; ell_n : T_n}$。我们暂且不管类型 $T_1, ..., T_n$，因为它们描述的是字段的内容，而不是字段存在与否，因此与这里的问题无关。这样，记录类型就是一个集合 ${ell_1, ..., ell_n}$；让子类型与集合包含关系（的逆）一致，就得到宽度子类型。另一方面，在利用行的类型系统中，记录类型是从行标签到 $"pre"$ 或 $"abs"$ 的全映射。（由于忽略了 $T_1, ..., T_n$，我们暂且设想 $"pre"$ 是零元类型构造子。）于是上面的记录类型写作 ${ell_1 : "pre"; ...; ell_n : "pre"; partial "abs"}$。换言之，现在用特征函数来编码集合。令 $"pre" cle "abs"$，并把这一序逐点提升到行上（这对应于我们关于行是协变的约定），就得到宽度子类型。
