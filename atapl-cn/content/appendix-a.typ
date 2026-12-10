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

*1.1.4　解*<atapl-sol-1-1-4>　每条引理的证明都对定型推导作归纳。几乎所有情形都直接由归纳假设得出。基础情形也很直接，但需要做一点点工作。例如，在弱化的基础情形中，我们已知判断 $Gamma_1, x : T, Gamma_2 tack x : T$，须证对任意的 $Gamma_3$ 有 $Gamma_1, x : T, Gamma_2, Gamma_3 tack x : T$。后一个判断直接由变量规则得出，因为该规则模式允许上下文 $Gamma_1, x : T, Gamma_2, Gamma_3$。然而要注意，如果我们在定义变量规则时不够小心，在规则模式的上下文中漏掉了 $Gamma_2$，就无法证明这条弱化引理。因此，变量和常量的规则虽然简单，却在定义类型系统的结构性质方面起着不可或缺的作用。

*1.2.1　解*<atapl-sol-1-2-1>　由于变量只能出现在上下文的最右端，我们将无法证明交换引理。在文献中，你会经常看到变量规则的这种表述方式，因为作者们常常把上下文当作有限部分映射。换言之，只在元素书写次序上不同的上下文被同等对待，从不加以区分。在本章中，我们选择不采取这一观点，以便能直接研究全部结构规则。

*1.2.13　解*<atapl-sol-1-2-13>　不能：这条引理是错误的。幸运的是，我们语言的保持定理只依赖于一条涉及变量的代换引理：

*引理〔线性变量代换〕*　设 $Gamma_3 = Gamma_1 msplit Gamma_2$。若 $Gamma_1, x : T tack t_1 : T_1$ 且 $Gamma_2 tack y : T$，则 $Gamma_3 tack [x |-> y] t_1 : T_1$。□

*1.3.1　解*<atapl-sol-1-3-1>　元素类型为 T 的线性树的类型如下。

```
type T tree = rec a.lin (unit + lin (T * a * a))
```

为方便起见，再为类型为 T 的树定义一些构造子。

```
fun nilT (nil:unit) : T tree =
  roll (lin inl nil)
fun nodeT (arg : lin (T * T tree * T tree)) : TL =
  roll (lin inr arg)
```

在递归进入树结构时，我们必须建立一个尚待处理的子树的列表。这个列表将由树本身的各部分构造而成。在 ML 中，可以用下面的数据类型定义合适的列表。

```
datatype (T1,T2) TL =
    done
  | right of T2 * T1 tree * TL
  | left of T2 * T2 tree * TL
```

假定我们的递归树映射过程以一棵树 `t` 和一个 TL 列表 `l` 为参数。如果 `l` 是第一个构造子 `done`，那么我们只需处理 `t`。如果 `l` 是第二个构造子（比如 `right(elem,tr,l′)`），那么当我们处理完 `t` 时，就处理完了一棵左子树，但仍需处理右子树（`tr`），并把处理过的树元素（`elem`）与结果粘合在一起。我们还需要递归地处理列表的其余部分 `l′`。如果 `l` 是最后一个构造子（比如 `left(elem,tl,l′)`），那么当我们处理完 `t` 时，刚刚处理完一棵右子树，我们需要把树元素（`elem`）、左子树（`tl`）以及刚处理完的右子树组装起来，并递归地处理列表的其余部分。

在我们的线性 λ 演算中，上面给出的 ML 类型定义及其相关的构造子定义如下。当 $n$ 大于 2 时，我们用 `in0`、`in1`、……、`inn−1` 注入到一个 $n$ 元和中。

```
type TL =
  mu a.
    lin (unit + lin (T2 * T1 tree * a)
              + lin (T2 * T2 tree * a))

fun done (nil:unit) : TL = roll (lin in0 nil)
fun right (arg : lin (T2 * T1 tree * TL)) : TL =
  roll (lin in2 arg)
fun left (arg : lin (T2 * T2 tree * TL)) : TL =
  roll (lin in1 arg)
```

算法被分解为一个顶层函数 `treeMap` 和两个辅助函数。第一个辅助函数处理一棵尚未见过的子树；第二个通过查看 TL 栈来决定下一步做什么。

```
type FT = T1 → T2

fun treeMap(f:FT,t:T1 tree) : T2 tree =
  procTree (f,t,done())

and procTree(f:FT,t:T1 tree,tl:TL) : T2 tree =
  case unroll t (
    inl nil ⇒ procTL (f,nilT2(),tl)
  | inr tree ⇒
      split tree as elem,t1,t2 in
      procTree (f,t1,right lin <f elem,t2,tl>)

and procTL(f:FT,t:T2 tree,tl:TL): T2 tree =
  case unroll tl (
    in0 nil ⇒ t
  | in1 arg ⇒
      split arg as elem,t2,tl in
      procTree (f,t2,left lin <elem,t,tl>)
  | in2 arg ⇒
      split arg as elem,t1,tl in
      procTL (f,nodeT2 lin <elem,t1,t2>,tl)
```

*1.3.4　解*<atapl-sol-1-3-4>　如果无限制数组可以包含线性对象，那么这个线性对象可能根本不会被用到，因为程序员可能忘了使用整个数组。由于我们对数组采用交换式的操作语义，即使（包含线性对象的）无限制数组可以使用多次，其中的线性对象本身也至多被使用一次。简而言之，所谓的线性对象实际上将是仿射的。

*1.4.1　解*<atapl-sol-1-4-1>　考虑下面的表达式。如果我们推广语法，允许嵌套的子表达式，却不改变定型规则，那么它将通过类型检查，尽管布尔值和整数被混淆了。

```
let x = ord <true,true> in
let y = ord <ord <3,2>,x> in
split y as z1,z2 in
split z2 as b1,b2 in
if b1 then ...
    (* 把一个 int 当作 bool 来使用 *)
```

能否以某种方式修改定型规则来解决这个可靠性问题？

*1.4.2　解*<atapl-sol-1-4-2>　考虑下面这个良型的表达式。

```
let x1 = ord true in
let f = ord λy:ord bool.ord <x1,y> in
let x2 = ord false in
f x2
```

在执行到函数调用之前的那一刻，栈的布局是：属于 `f` 的闭包的 `x1` 在栈底，`f` 紧接着分配在 `x1` 之上，`x2` 紧接着分配在 `f` 之上。当调用函数 `f` 时，`f` 应当被回收，因为有序对象在使用时总是被回收的。然而，`f` 位于栈的中间而不是栈顶，因此有序抽象机卡住了。主要问题集中在对带有有序参数的有序函数的检查上。

*1.4.3　解*<atapl-sol-1-4-3>　上一题表明，有序函数的困难在于：当函数带有一个有序参数时，函数在被调用时会出现在栈的中间。此时我们不能回收该函数，但我们可以做的一件事是，用一个类型为 junk 的占位符来替换已被使用的函数指针。对类型为 junk 的对象唯一能做的事就是把它从栈上弹出。当函数体中的代码用完了有序的函数参数后，junk 项将出现在栈顶。此时，程序员将显式地把它从栈上弹出，然后继续使用函数闭包中的对象。

带有序参数的专门有序抽象的定型规则如下。我们还给出命令 $"pop" x ; t$ 的定型规则，它把其参数（$x$）从栈顶弹出，然后接着执行下面的 $t$。它们的操作规则留给读者定义。

$ (Gamma, f : ord "junk", x : ord P_1 tack t_2 : T_2) / (Gamma tack ord thin lambda f thin x : (ord P_1) . t_2 : ord thin (ord P_1) -> T_2) quad ("T-Abs") $

$ (Gamma_2 tack x : ord "junk" quad Gamma_1 tack t : T) / (Gamma_1 msplit Gamma_2 tack "pop" x ; t : T) quad ("T-Pop") $

*2.1.1　解*<atapl-sol-2-1-1>　我们可以如下为矩形矩阵引入一个类型族：

$ "Matrix" & kd "Nat" -> "Nat" -> * \
  "idmatrix" & : Pi n : "Nat" . thin "Matrix" n thin n \
  "multmatrix" & : Pi l : "Nat" . thin Pi m : "Nat" . thin Pi n : "Nat" . \
  & quad "Matrix" l thin m -> "Matrix" m thin n -> "Matrix" l thin n $

假设我们有一个表示整数区间的依赖类型：${n..m}$ 表示介于 $n$ 和 $m$ 之间（含两端）的整数的类型，$n$ 或 $m$ 都可以省略。日期的一种可能的定型如下：

$ "Year" & = {2003..} kd * \
  "Month" & = {1..12} kd * \
  "Day" & kd "Month" -> * $

其中

$ "Day"(n) & = {1..31} && quad "若" n in {1, 3, 5, 7, 8, 10, 12} \
  "Day"(n) & = {1..30} && quad "若" n in {4, 6, 9, 11} \
  "Day"(2) & = {1..29} $

于是，一个日期由 $Sigma$ 类型（见 §2.1）的一个元素给出：

$ "Date" kd Sigma y : "Year" . thin Sigma m : "Month" . thin "Day"(m) $

当然，如果让日的类型也依赖于年，就可以获得更高的精确性。

*2.1.2　解*<atapl-sol-2-1-2>　表示谓词 $P$ 的构造性选择公理的一个类型是 $(Pi a : A . Sigma b : B . thin P(a, b)) -> (Sigma f : A -> B . thin Pi x : A . thin P(x, f thin x))$。可以在 Martin-Löf 类型论中证明这个类型是有居留元的（Martin-Löf，1984）。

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

*2.7.1　解*<atapl-sol-2-7-1>　设 $i : "Syntax"(LF) -> "Syntax"(lambda P)$ 是两种语法之间的显然映射，它把 $LF$ 的各种 λ 构造都压缩为 $lambda P$ 的单个 λ 算子，等等。（只是类型变量和项变量的像互不相交。）于是我们希望证明：

+ $Gamma tack_LF t : T <==> i(Gamma) tack_(lambda P) i(t) : i(T)$
+ $Gamma tack_LF T kd K <==> i(Gamma) tack_(lambda P) i(T) : i(K)$
+ $Gamma tack_LF K <==> i(Gamma) tack_(lambda P) i(K) : square$

建立这一等价有两个困难。首先，$LF$ 的表述包含 Q-Eta，但我们所给出的 PTS 定义中并不包含 η 相等。如果从 $LF$ 中去掉 Q-Eta，那么从左到右的方向是直截了当的。从右到左的方向带来了第二个困难：我们必须证明 PTS 的无类型转换关系可以由 $LF$ 中的声明式相等来模拟。这需要证明 PTS 转换的 Church-Rosser 性质。

*2.8.1　解*<atapl-sol-2-8-1>　为了完成这个定义，我们必须同时定义索引种类的解释 $jb(I)_eta subset.eq ZZ$、索引项的解释 $jb(i)_eta in ZZ$，以及环境与上下文之间的满足关系 $eta models Gamma$ 和环境与命题之间的满足关系 $eta models P$。定义如下。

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

*3.2.7　解*<atapl-sol-3-2-7>　所有的 TL 定型规则在任意代换下都是封闭的。因此，TL 可定型的闭项的所有代换都产生可定型的项。特别地，$S(t_1)$ 是 TL 可定型的。

*3.2.18　解*<atapl-sol-3-2-18>

+ $t arrow.t$ 蕴涵 $er(t) arrow.t$ 直接由条件正确性定理的第 2 部分得出。现在假定 $t arrow.b$，即 $t$ 终止。根据可靠性定理，$t$ 不可能以一个卡住的状态终止，因此对某个值 $v$ 有 $t stt^* v$。根据条件正确性的第 1 部分，这蕴涵 $er(t) -->^* er(v)$。根据引理 3.2.9 的第 1 部分，$er(v)$ 也是一个值。由于所有的值都是终态（这很容易证明），这就表明 $er(t) arrow.b$。
+ 从右到左的蕴涵直接由条件正确性的第 1 部分得出。至于相反的方向，假定 $er(t) -->^* er(v)$。根据可靠性，$t$ 的求值不会卡住，并且根据本推论的第 1 部分，存在一个 TL 值 $v'$ 使得 $t stt^* v'$。根据条件正确性的第 1 部分，我们有 $er(t) -->^* er(v')$。由于 $-->$ 是确定性的，而根据假设我们又有 $er(t) -->^* er(v)$，我们可以得出 $er(v') = er(v)$，证毕。

*3.2.19　解*<atapl-sol-3-2-19>　（概要）存在一个更好的补全。$"tt"$ 的两次出现可以被赋予不同的标签。

*3.4.2　解*<atapl-sol-3-4-2>　两次递归调用都必须把 $rho_i, rho_o$ 指定为实际参数，因此所有中间参数和结果最终都会落在同样的两个区域中，即在最外层提供给函数的那两个参数区域。

*3.4.3　解*<atapl-sol-3-4-3>　$n$ 元的区域抽象可以转换为一叠一元的区域抽象，但必须决定语义所要求的中间区域闭包分配在哪里。下面的解答注意使 $n$ 元应用的翻译不产生任何净堆分配：

$ (lambda rho_1, ..., rho_n . t) at rho & => (lambda rho' . (lambda rho_1 . dots.c (lambda rho_n . t) at rho' dots.c) at rho') at rho \
  f thin ra(rho_1, ..., rho_n) & => new rho' . f thin ra(rho') thin ra(rho_1) dots.c ra(rho_n) $

*3.4.4　解*<atapl-sol-3-4-4>　当区域抽象被应用时（即每次提到 $f$ 时），必须分配一个闭包来容纳区域参数和函数体的自由变量，因为普通的 BL 参数可能不会立即提供。参数 $rho'$ 选择分配这个闭包的区域。它不是 TT 中 letrec 语法的一部分，因为这一闭包分配隐含在 letrec 构造中；TT 中应用区域抽象的原始语法是

$ t ::= f[rho_1, ..., rho_k] at rho' $

它在 RAL 中可以表示为 $f thin ra(rho_1, ..., rho_k, rho')$。

*3.4.5　解*<atapl-sol-3-4-5>　$rho$ 是为区域抽象分配闭包的区域。这个闭包包含 λ 表达式的自由变量的值。TT 的本意是：当应用区域抽象时查阅这个闭包，以便把这些变量移到 $rho'$ 中的最终闭包里。然而，由于有一条语法要求，即每当 $f$ 在 $t_1$ 或 $t_2$ 中被提到时区域抽象都要被应用，在应用点上这些自由变量实际上仍然处于作用域之中。由于区域抽象的体在静态时也是已知的，实际上并不需要在 $rho$ 中分配任何东西；事实上，TT 的一个实际实现 ML Kit（参见 §3.8）并不分配这个闭包。但在 TT 最初被提出时，人们还没有意识到这一点。

*3.4.6　解*<atapl-sol-3-4-6>　通过对求值关系的推导作简单的归纳，可以证明：若 $t_bul sRAL t'_bul$ 且 $t_bul prec.eq t$，则存在 $t'$ 使得 $t sRAL t'$ 且 $t'_bul prec.eq t'$。

把这条引理应用于原来的 $t_bul$ 的归约的每一步。在 $Y = "bv"$ 的情形下，注意 $"bv" prec.eq t$ 蕴涵 $"bv" = t$。

*3.5.2　解*<atapl-sol-3-5-2>　证明中唯一有意思的问题是，代换是从变量集合代换到另一个语法类（例如从区域变量代换到位置）。然而可以观察到，在定型规则中凡是要求某个东西是类型变量、区域变量或效应变量（而不是比如说一个位置或效应）的地方，它都出现在一个绑定上下文中，因而不受代换的影响。

*3.5.13　解*<atapl-sol-3-5-13>　引用操作将需要一个形式语义，因此我们将不得不像 TAPL 第 13 章那样，用存储和存储类型来扩展求值判断和定型判断。但这会破坏区域变量的词法作用域，而规则（re-Dealloc）的正确运作关键性地依赖于它。因此，区域分配与回收的整个语义处理都需要重做。如何做到这一点，可以参见 Calcagno、Helsen 和 Thiemann（2002）。

*3.6.1　解*<atapl-sol-3-6-1>　不是。它可定型（当且）仅当输入程序满足我们对 fix 算子使用的语法限制，并且在带递归的（无区域的）F 中可定型，且整个程序的类型要么是 bool，要么是一个类型变量。如果输入程序是不良型的，它就永远不能被加上区域标注；只需擦除所有与区域有关的语法，就可以把一个 $emptyset tack t :_phi T$ 的推导转换为带递归的 System F 中一个 $emptyset tack er(t) : er(T)$ 的推导。（当然，$er(T)$ 是以类似于 $er(t)$ 的方式去掉区域标注后的 $T$。）这样的擦除把每条 RTL 类型规则变换为一条熟知的 F 规则，或者变换为由任意判断推出其自身的恒等规则。

*3.6.3　解*<atapl-sol-3-6-3>　在分析那个子表达式期间收集到的约束根本没有蕴涵 $rho_5$ 在 $phi$ 中。只有当 $m$ 应用的两边被组合起来时，$rho_5$ 才进入考虑。（这里的要点在于，new 的构造必然要在分析每个子项的过程中进行；原始的类型树加上约束并不能直接表明，除了在根部之外，在哪里插入 new 是有用的。）

*3.6.4　解*<atapl-sol-3-6-4>　效应多态的作用是，在一个类型的多态变体中，强制实施不同箭头构造的效应部分之间的关系。在一个一阶程序中，每个类型中至多有一个箭头，因此不需要显式的效应多态。

*5.2.1　解*<atapl-sol-5-2-1>　“$x$ 具有值 $v$ 的 singleton 类型”这一断言可以简单地写成 $x = v$。值 $v$ 的 singleton 类型可以写成 ${x | x = v}$，相应地，该断言也可以写成 $x : {x | x = v}$。

*5.2.2　解*<atapl-sol-5-2-2>　${x | x : ptr {{y | y = 0} ; "int"} or x : ptr {{y | y = 1} ; "int" ; "int"}}$。

*5.2.3　解*<atapl-sol-5-2-3>　我们假定使用同一个 $listinv$ 公式构造子来规定内存的内容是良型的。于是函数规约为：

$ "Pre" & = r_1 : ptr {"int" ; "int"} and r_2 : "list" "int" and listinv rM \
  "Post" & = r_R : "list" "int" and listinv rM $

*5.2.4　解*<atapl-sol-5-2-4>　这里的挑战在于表达序列性质。我们可以通过添加一个新的类型构造子，或者干脆使用一个全称量词来做到这一点。

$ "Pre" & = listinv rM and forall i . (0 <= i and i < r_2) => (r_1 + 4 * i) : ptr {"list" "int"} \
  "Post" & = listinv rM $

*5.2.5　解*<atapl-sol-5-2-5>　我们给出数组元素是结构体这一更复杂情形的解答。我们必须添加类型构造子 $"array" S$，其中 $S$ 是一个结构体类型。我们还添加公式 $("sizeof" S thin N)$，表示结构体 $S$ 的大小是 $N$ 字节。

为了处理 $"sizeof"$ 公式构造子，我们添加以下两条规则：

$ () / ("sizeof" W thin 4) quad quad ("sizeof" S thin N) / ("sizeof" (W ; S) thin (N + 4)) $

通过对数组进行索引，我们可以得到指向元素的指针，前提是索引在数组的边界之内。为了进行边界检查，我们必须从内存中取得数组的长度，因此我们必须添加一个要求，即内存的内容是良型的。

$ (A : "array" S quad ("sizeof" S thin N) quad 0 <= I quad I < (sel M thin A) quad listinv M) / ((A + 4 + I * N) : ptr {S}) $

*5.3.1　解*<atapl-sol-5-3-1>　对于第一个程序片段，结束时的符号状态是 $sigma = {r_a = b + 1, r_b = b, r_c = (b + 1) + 2, r_d = b + 1}$。对于第二个程序片段，所得的符号状态是 $sigma = {r_1 = b + 1, r_2 = b, r_c = (b + 1) + 2, r_d = b + 1}$。注意，考虑到寄存器的重命名，二者的符号状态是相同的。#footnote[原书此句未写完（“…once we consider the”），这里按文意补全。——译者注]

*5.3.2　解*<atapl-sol-5-3-2>　在第一个代码片段中加入新指令后，块末尾的符号状态变为 $sigma = {r_a = 3, r_b = b, r_c = (b + 1) + 2, r_d = b + 1}$。寄存器 $r_a$ 的符号状态与第二个代码片段中相应寄存器（$r_1$）的符号状态不同。

*5.3.4　解*<atapl-sol-5-3-4>　关键的观察是，符号求值器携带着关于图 5-2 第 6 行中 load 结果的精确信息。每次使用这个值时，我们都必须证明它具有正确的类型。我们必须保证 VCGen “忘掉”load 结果的精确描述，而只保留它是一个类型为 $ptr {"int"}$ 的值这一事实。为此，我们紧接在 load 之后添加一个不变式标注：

```
   ...
6  LCons:   rt := Mem[rx]        ; Load the first data
7           INV rt : ptr {int} ∧ rx : ptr {maybepair; mp_list} ∧ listinv rM
8           ...
```

遇到这个不变式时，VCGen 为所有寄存器假定新鲜的值，并假定不变式对这些值成立。这实际上意味着事实 $sel m_1 thin x_1 : ptr {"int"}$ 只在第一次遇到该不变式时被证明一次。还要注意，不变式必须保留关于活跃寄存器的所有有用信息。对于寄存器 $r_x$，我们知道它不等于零并且具有类型 $"mp_list"$，因此它是一个指向列表单元的指针。

*5.3.5　解*<atapl-sol-5-3-5>　我们假定对于代理中每个起始于地址 $L$ 的函数，都有一个前置条件 $"Pre"_L$ 和一个后置条件 $"Post"_L$。它们可以由代理的生产者通过标注来规定。例如，在 JVML 中，它们作为类型规定在包含代理的 .class 文件中的一个特殊表里。再假定寄存器集合是 $r_1, ..., r_n$，并且被调用者保存的寄存器是 $r_1, ..., r_"CS"$。与原来的符号求值器不同，我们必须为每条返回指令确定它属于哪个函数，从而确定要使用哪个后置条件。这可以通过在符号求值器中携带一个额外的参数来做到，该参数规定返回指令所使用的后置条件。不过这里我们改为假定：每条返回指令都标注了它所属函数的起始地址。我们还假定每个函数的开头都包含一个与前置条件相对应的不变式。现在我们可以如下扩展符号求值器：

$ "SE"(i, sigma) = cases(
  ...,
  (sigma "Post"_L) & "若" Pi_i = "return"_L,
  (sigma "Pre"_L) and & "若" Pi_i = "call" L,
  quad forall x_("CS"+1) . ... . x_n . (sigma' "Post"_L) => "SE"(i + 1, sigma'),
) $

其中 $sigma' = sigma[r_("CS"+1) = x_("CS"+1), ..., r_n = x_n]$。因此，函数调用先断言前置条件成立，再修改符号状态，让所有非被调用者保存的寄存器取任意值。状态 $sigma'$ 模拟调用之后的状态：在这个状态下假定后置条件成立，然后继续符号求值。

*5.3.6　解*<atapl-sol-5-3-6>　我们如下扩展符号求值器：

$ "SE"(i, sigma) = cases(
  ...,
  "false" & "若" Pi_i = "UNREACHABLE",
) $

注意，我们确实在那一点停止了求值，但我们要求代理的生产者证明这个上下文永远不可达。如果这个程序点跟在对一个永不返回、且后置条件为 false 的函数的调用之后（就像题目陈述中的 myexit 函数那样），代理的生产者实际上就能给出 false 的证明。在一个能被证明总是会被选取的条件分支之后的程序点上，也有可能证明 false。

*5.3.7　解*<atapl-sol-5-3-7>　我们将把程序中的每个标签也看作逻辑中的一个零元构造子，表示它所在位置的程序计数器。我们扩展符号求值器，使之读取间接跳转之后的标注，并要求给出被跳转到的地址等于所声明的目的地之一的证明。除此之外，间接跳转按条件分支来处理。

$ "SE"(i, sigma) = cases(
  ...,
  ((sigma e) = L_1 or (sigma e) = L_2) and & "若" Pi_i = "jump at" e,
  quad ((sigma e) = L_1 => "SE"(L_1, sigma)) and & "且" Pi_(i+1) = "JUMPDEST"(L_1, L_2),
  quad ((sigma e) = L_2 => "SE"(L_2, sigma)),
) $

*5.4.1　解*<atapl-sol-5-4-1>　这里我们只证明 cons 规则的可靠性。我们必须证明如下陈述：$models_M forall E . forall W . (E : "list" W) and (E != 0) => E : ptr {W ; "list" W}$。假定蕴涵式的左边成立，并利用 $models_M$ 的定义（见 §5.4），我们推出 $(M(E) = W and M(E + 4) = "list" W)$。现在我们可以验证蕴涵式的右边：$models_M E : ptr {W ; "list" W}$。

*5.4.6　解*<atapl-sol-5-4-6>　设 $rho_1$ 是一个满足 $models_M rho_1 "Pre"$ 的状态。我们假定 $"Dom"(M) subset.eq "Addr"$ 且 $models_M "VC"$。按照约定，程序中的第一条指令（在程序计数器 1 处）是一个不变式 $"INV" "Pre"$。令 $sigma_1 = {r_1 = x_1, ..., r_n = x_n}$，$tau_1 = {x_1 = rho_1 r_1, ..., x_n = rho_1 r_n}$。这意味着 $rho_1 = tau_1 compose sigma_1$。我们还知道 $"SE"(1, sigma_1) = sigma_1 "Pre"$，因此我们知道 $models_M tau_1 "SE"(1, sigma_1)$。这使我们能够确立归纳假设对第一条指令成立：$"IH"(1, rho_1, sigma_1, tau_1)$。

我们可以对转移步数作归纳来证明：对于从初始状态 $(1, rho_1)$ 可达的任意 $(i, rho)$，存在 $sigma$ 和 $tau$ 使得 $"IH"(i, rho, sigma, tau)$。此外，要么 $i$ 指向一条返回指令，要么我们可以取得进一步的进展。基础情形由上面的论证得出，归纳步骤用定理 5.4.4 证明。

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

这个证明的 LF 表示如下所示。注意参数 $a$ 和假设 $u$ 是如何通过使用高阶表示而获得恰当的作用域的。

```
alli (λa : ι.(imp (hastype a (ptr (seq1 int)))
                  (addr a)))
     (impi (hastype a (ptr (seq1 int)))
           (addr a)
           (λu : pf (hastype a (ptr (seq1 int)))
              (ptraddr a (seq1 int) u)))
```

在上面的表示中，我们使用了图 5-11 中声明的 LF 常量，以及如下的 ptraddr 声明：

$ "ptraddr" : Pi A : iota . Pi S : s . "pf" ("hastype" A thin ("ptr" S)) -> "pf" ("addr" A) $

*6.2.1　解*<atapl-sol-6-2-1>　“当”的方向（$s' = t'$ 蕴涵 $s <=>^* t$）直接由对称性和传递性得出。对于“仅当”的方向，假设 $s <=>^* t$。我们断言 $s$ 和 $t$ 有一个公共的归约结果（即存在 $u$ 使得 $s =>^* u$ 且 $t =>^* u$）：

*证明*　对 $s <=>^* t$ 作归纳。

_基础步骤：_ 假设 $s <=>^* t$ 成立是因为 $s => t$。那么令 $u$ 为 $t$。

_归纳步骤（对称性）：_ 假设 $s <=>^* t$ 成立是因为 $t <=>^* s$。由归纳，$t$ 和 $s$ 有一个公共的归约结果 $u$。

_归纳步骤（传递性）：_ 假设 $s <=>^* t$ 成立是因为 $s <=>^* u'$ 且 $u' <=>^* t$。由归纳，$s$ 和 $u'$ 有一个公共的归约结果 $s''$，$u'$ 和 $t$ 有一个公共的归约结果 $t''$。于是 $u' =>^* s''$ 且 $u' =>^* t''$，因此由合流性，存在 $u$ 使得 $s'' =>^* u$ 且 $t'' =>^* u$。因此 $u$ 是 $s$ 和 $t$ 的一个公共归约结果。□

我们已经证明了 $s$ 和 $t$ 有一个公共的归约结果 $u$。观察到 $s =>^* s'$ 且 $s =>^* u$。由合流性，存在 $r$ 使得 $s' =>^* r$ 且 $u =>^* r$。但 $s'$ 是一个正规形，因此 $r = s'$。故 $u =>^* s'$。类似地，$u =>^* t'$。于是由合流性，$s'$ 和 $t'$ 必定有一个公共的归约结果，但它们又都是正规形，所以它们必定相等。

*6.2.2　解*<atapl-sol-6-2-2>　对推导作归纳。我们展示 Q-Ext 的情形；其他情形是直截了当的。对于 Q-Ext，选取 $x$ 使之不在 $s$ 或 $t$ 中自由出现。由归纳，$s thin x <=>^* t thin x$。很容易用归纳法证明 $lambda x : T_1 . s thin x <=>^* lambda x : T_1 . t thin x$（反复使用 QR-Abs 即可）。由 QR-Eta，$lambda x : T_1 . s thin x => s$ 且 $lambda x : T_1 . t thin x => t$。因此，由对称性和传递性，$s <=>^* t$。

*6.2.3　解*<atapl-sol-6-2-3>　设 $T$ 和 $T'$ 是任意两个不同的类型。令 $t$ 为 $lambda x : T . (lambda y : T' . y) thin x$。由 QR-Abs 和 QR-Beta，$t$ 归约为 $lambda x : T . x$；而由 QR-Eta，$t$ 归约为 $lambda y : T' . y$。这两个项是不同的正规形，因此它们没有公共的归约结果。

*6.3.1　解*<atapl-sol-6-3-1>　$s$ 是 $lambda x : Unit . x$，$t$ 是 $lambda x : Unit . unit$。

*6.6.3　解*<atapl-sol-6-6-3>　逻辑等价 $x : b tack x iss x : b$ 成立，但 $tack x iss x : b$ 不成立。

*6.6.4　解*<atapl-sol-6-6-4>　逻辑等价 $tack lambda x : b . x iss lambda x : b . k : b -> b$ 成立，但 $y : b tack lambda x : b . x iss lambda x : b . k : b -> b$ 不成立。

*证明*　我们首先证明前一个逻辑等价成立。假设 $tack s iss t : b$。我们希望证明 $tack (lambda x : b . x) thin s iss (lambda x : b . k) thin t : b$。只需证明 $tack (lambda x : b . x) thin s peq (lambda x : b . k) thin t : b$ 即可。由于 $tack s iss t : b$，我们有 $tack s peq t : b$。由反演，$s whn s'$，$t whn t'$，并且 $tack s' ppeq t' : b$。由于上下文为空，并且只存在一个常量，很容易验证 $s' = t' = k$。因此 $((lambda x : b . x) thin s) whn k$ 且 $((lambda x : b . k) thin t) whn k$。所要的结论随之得出。

现在我们证明后一个逻辑等价不成立。令 $s = t = y$。那么显然 $y : b tack s iss t : b$。然而，$((lambda x : b . x) thin s) whn y$ 而 $((lambda x : b . k) thin t) whn k$，而 $y$ 和 $k$ 不是路径等价的。因此 $(lambda x : b . x) thin s$ 和 $(lambda x : b . k) thin t$ 不是算法等价的，从而在 $b$ 上也不是逻辑等价的。□

*6.9.2　解*<atapl-sol-6-9-2>　对 $T$ 作归纳。$T = Unit$ 的情形是平凡的，$T = b$ 的情形由算法传递性（引理 6.5.4）得出。

假设 $T = T_1 -> T_2$。那么 $Gamma tack s iss t : T_1 -> T_2$ 且 $Gamma tack t iss u : T_1 -> T_2$。我们希望证明 $Gamma tack s iss u : T_1 -> T_2$。假设 $Gamma' supset.eq Gamma$ 且 $Gamma' tack s' iss u' : T_1$。那么我们希望证明 $Gamma' tack s thin s' iss u thin u' : T_2$。

由逻辑对称性（引理 6.9.1），$Gamma' tack u' iss s' : T_1$，于是由归纳，$Gamma' tack u' iss u' : T_1$。由逻辑等价的定义，我们可以推出 $Gamma' tack s thin s' iss t thin u' : T_2$，以及 $Gamma' tack t thin u' iss u thin u' : T_2$。由归纳，$Gamma' tack s thin s' iss u thin u' : T_2$。

*6.9.10　解*<atapl-sol-6-9-10>

_情形 T-Const：_ $t = k$，$T = b$。

由主引理，$Gamma' tack k iss k : b$。因此 $Gamma' tack gamma(k) iss delta(k) : b$，因为 $k$ 不含自由变量。

_情形 Q-Refl：_ 由归纳假设的第一个子句直接得出。

_情形 Q-Symm：_ 由归纳假设和逻辑对称性直接得出。

_情形 Q-Trans：_ 由逻辑对称性，$Gamma' tack delta iss gamma : Gamma$，因此由逻辑传递性，$Gamma' tack delta iss delta : Gamma$。因此，由归纳（使用 $gamma$ 和 $delta$），$Gamma' tack gamma(s) iss delta(t) : T$；又由归纳（使用 $delta$ 和 $delta$），$Gamma' tack delta(t) iss delta(u) : T$。由逻辑传递性，$Gamma' tack gamma(s) iss delta(u) : T$。

_情形 Q-Abs：_ $s = lambda x : T_1 . s_2$，$t = lambda x : T_1 . t_2$，$T = T_1 -> T_2$。

我们希望证明 $Gamma' tack gamma(lambda x : T_1 . s_2) iss delta(lambda x : T_1 . t_2) : T_1 -> T_2$。假设 $Gamma'' supset.eq Gamma'$ 且 $Gamma'' tack s' iss t' : T_1$。我们希望证明 $Gamma'' tack (lambda x : T_1 . gamma(s_2)) thin s' iss (lambda x : T_1 . delta(t_2)) thin t' : T_2$。由逻辑弱头闭包性，只需证明 $Gamma'' tack [x |-> s'] gamma(s_2) iss [x |-> t'] delta(t_2) : T_2$。

由逻辑单调性，$Gamma'' tack gamma iss delta : Gamma$。于是 $Gamma'' tack gamma[x |-> s'] iss delta[x |-> t'] : (Gamma, x : T_1)$。因此，由归纳，$Gamma'' tack gamma[x |-> s'](s_2) iss delta[x |-> t'](t_2) : T_2$，这等价于所要的结论。

_情形 Q-App：_ $s = s_1 thin s_2$，$t = t_1 thin t_2$，$T = T_2$。#footnote[原书误作 $T = T_(12)$，这里已径改。——译者注]

由归纳，$Gamma' tack gamma(s_1) iss delta(t_1) : T_1 -> T_2$ 且 $Gamma' tack gamma(s_2) iss delta(t_2) : T_1$。由逻辑关系的定义，由于 $Gamma' supset.eq Gamma$，我们可以得出 $Gamma' tack gamma(s_1) thin gamma(s_2) iss delta(t_1) thin delta(t_2) : T_2$。也就是说，$Gamma' tack gamma(s_1 thin s_2) iss delta(t_1 thin t_2) : T_2$。

_情形 Q-Ext：_ $s = s$，$t = t$，$T = T_1 -> T_2$。

我们希望证明 $Gamma' tack gamma(s) iss delta(t) : T_1 -> T_2$。假设 $Gamma'' supset.eq Gamma'$ 且 $Gamma'' tack s' iss t' : T_1$。我们希望证明 $Gamma'' tack gamma(s) thin s' iss delta(t) thin t' : T_2$。

由逻辑单调性，$Gamma'' tack gamma iss delta : Gamma$。于是 $Gamma'' tack gamma[x |-> s'] iss delta[x |-> t'] : (Gamma, x : T_1)$。因此，由归纳，$Gamma'' tack gamma[x |-> s'](s thin x) iss delta[x |-> t'](t thin x) : T_2$。也就是说，$Gamma'' tack gamma(s) thin s' iss delta(t) thin t' : T_2$，这正是所要的。

*6.9.12　解*<atapl-sol-6-9-12>　由可靠性，$Gamma tack s_1 equiv t_1 : T_1 -> T_2$ 且 $Gamma tack s_2 equiv t_2 : T_1$。由 Q-App，$Gamma tack s_1 thin s_2 equiv t_1 thin t_2 : T_2$。由完备性，$Gamma tack s_1 thin s_2 peq t_1 thin t_2 : T_2$。

*6.9.13　解*<atapl-sol-6-9-13>　关键的观察是，算法的左边和右边并不相互作用，只是路径等价中的匹配失败会使算法提前退出。也就是说，除了提前终止之外，在跟踪算法的执行时，可以忽略箭头左边或右边的项。因此，我们可以设计一个独立地考虑每一边的终止性度量。

因此，定义度量 $M(Gamma tack s peq t : T)$ 为 $Gamma tack s peq s : T$ 的推导（如果存在）的大小加上 $Gamma tack t peq t : T$ 的推导（如果存在）的大小。类似地定义度量 $M(Gamma tack p ppeq q : T)$。不难证明，在算法的每次递归调用中，度量都会减小。同样不难证明所有的正规化都会终止，因为所要寻找的正规化推导已经存在于被度量的推导之中。

因此，剩下只需证明这个度量确实是有定义的，即存在 $Gamma tack s peq s : T$ 和 $Gamma tack t peq t : T$ 的推导。这由算法的完备性以及我们的假设 $Gamma tack s : T$ 和 $Gamma tack t : T$ 得出。

这一策略之所以奏效，恰恰是因为算法的两边不相互作用。当两边确实相互作用时，它就失效了，例如在完全 $F_(<:)$ 的算法（TAPL 第 28 章）中，右边的有界全称类型影响上下文，而上下文又反过来影响左边变量的提升。另一方面，在核心 $F_(<:)$ 的算法中，左右两边的界被要求是相同的，因此两边确实是独立行动的（尽管由于逆变，所考虑的那一边会来回切换）。

*6.9.14　解*<atapl-sol-6-9-14>　首先，我们扩展基本算法性质（对称性、传递性、弱头闭包性和单调性）的证明以处理新的算法。这些证明是直截了当的。

其次，我们如下定义逻辑等价：

$Gamma tack s iss t : T$ 当且仅当下列条件之一成立：
- $T = Unit$；
- 或 $T = b$ 且 $Gamma tack s peq t : b$；
- 或 $T = T_1 -> T_2$，并且对所有的 $s'$、$t'$ 以及所有的 $Gamma' supset.eq Gamma$，若 $Gamma' tack s' iss t' : T_1$，则 $Gamma' tack s thin s' iss t thin t' : T_2$；
- 或 $T = T_1 times T_2$，且 $Gamma tack s.1 iss t.1 : T_1$ 且 $Gamma tack s.2 iss t.2 : T_2$。

第三，我们扩展基本逻辑性质（对称性、传递性、弱头闭包性和单调性）的证明以处理逻辑等价的新定义。这些证明也是直截了当的。

第四，我们扩展主引理以涵盖积类型（其他情形不变）：

_情形：_ $T = T_1 times T_2$

+ 假设 $Gamma tack s iss t : T_1 times T_2$。我们希望证明 $Gamma tack s peq t : T_1 times T_2$。逻辑等价的定义给出 $Gamma tack s.1 iss t.1 : T_1$，于是由归纳得出 $Gamma tack s.1 peq t.1 : T_1$。类似地，$Gamma tack s.2 peq t.2 : T_2$。因此，$Gamma tack s peq t : T_1 times T_2$。
+ 假设 $Gamma tack p ppeq q : T_1 times T_2$。我们希望证明 $Gamma tack p iss q : T_1 times T_2$。算法给出 $Gamma tack p.1 ppeq q.1 : T_1$，于是由归纳得出 $Gamma tack p.1 iss q.1 : T_1$。类似地，$Gamma tack p.2 iss q.2 : T_2$。因此 $Gamma tack p iss q : T_1 times T_2$。

最后，我们扩展基本定理的证明以涵盖新的定型和等价情形：

_情形 T-Pair：_ $t = pair(t_1, t_2)$，$T = T_1 times T_2$。

由归纳，$Gamma' tack gamma(t_1) iss delta(t_1) : T_1$，于是由逻辑弱头闭包性，$Gamma' tack gamma(pair(t_1, t_2)).1 iss delta(pair(t_1, t_2)).1 : T_1$。类似地，$Gamma' tack gamma(pair(t_1, t_2)).2 iss delta(pair(t_1, t_2)).2 : T_2$。因此 $Gamma' tack gamma(pair(t_1, t_2)) iss delta(pair(t_1, t_2)) : T_1 times T_2$。

_情形 T-Proj1：_ $t = t_1.1$，$T = T_1$。

我们希望证明 $Gamma' tack gamma(t_1.1) iss delta(t_1.1) : T_1$。由归纳，$Gamma' tack gamma(t_1) iss delta(t_1) : T_1 times T_2$，所要的结论由逻辑等价的定义得出。

_情形 T-Proj2：_ 与 T-Proj1 的情形类似。

_情形 Q-Pair：_ $s = pair(s_1, s_2)$，$t = pair(t_1, t_2)$，$T = T_1 times T_2$。

由归纳，$Gamma' tack gamma(s_1) iss delta(t_1) : T_1$，于是由逻辑弱头闭包性，$Gamma' tack gamma(pair(s_1, s_2)).1 iss delta(pair(t_1, t_2)).1 : T_1$。类似地，$Gamma' tack gamma(pair(s_1, s_2)).2 iss delta(pair(t_1, t_2)).2 : T_2$。因此 $Gamma' tack gamma(pair(s_1, s_2)) iss delta(pair(t_1, t_2)) : T_1 times T_2$。

_情形 Q-Proj1：_ $s = s_1.1$，$t = t_1.1$，$T = T_1$。

我们希望证明 $Gamma' tack gamma(s_1.1) iss delta(t_1.1) : T_1$。由归纳，$Gamma' tack gamma(s_1) iss delta(t_1) : T_1 times T_2$，所要的结论由逻辑等价的定义得出。

_情形 Q-Proj2：_ 与 Q-Proj1 的情形类似。

_情形 Q-Beta-Prod1：_ $s = pair(s_1, s_2).1$，$t = t$，$T = T_1$。

由归纳，$Gamma' tack gamma(s_1) iss delta(t) : T_1$。因此，由逻辑弱头闭包性，$Gamma' tack gamma(pair(s_1, s_2).1) iss delta(t) : T_1$。

_情形 Q-Beta-Prod2：_ $s = pair(s_1, s_2).2$，$t = t$，$T = T_2$。

由归纳，$Gamma' tack gamma(s_2) iss delta(t) : T_2$。因此，由逻辑弱头闭包性，$Gamma' tack gamma(pair(s_1, s_2).2) iss delta(t) : T_2$。

_情形 Q-Ext-Prod：_ $s = s$，$t = t$，$T = T_1 times T_2$。

我们希望证明 $Gamma' tack gamma(s) iss delta(t) : T_1 times T_2$。只需证明 $Gamma' tack gamma(s.1) iss delta(t.1) : T_1$ 以及 $Gamma' tack gamma(s.2) iss delta(t.2) : T_2$，二者都直接由归纳得出。

*6.9.15　解*<atapl-sol-6-9-15>　我们必须在逻辑等价的定义中添加一个全称类型的情形。最显然的定义是对所有的类型参数进行量化，并在相应实例化后的类型上比较类型应用：

$ Gamma tack s iss t : forall X . T quad "当且仅当" quad "对所有闭类型" T', thin Gamma tack s thin [T'] iss t thin [T'] : [X |-> T'] T $

遗憾的是，这是一个无效的定义，因为逻辑等价是对类型归纳定义的，而无法保证类型 $[X |-> T'] T$ 比 $forall X . T$ 小。

这个问题与非直谓性（TAPL §23.10）相关。在 $forall X . T$ 中，受量化的类型变量 $X$ 的取值范围包括正在定义的这个类型本身，因此那个显而易见的定义不是良基的。

非直谓性对上面那种简单的定义尝试是致命的。有时可以把语言改为直谓的，从而挽救这个简单定义；但对于非直谓的语言，就需要更精巧的定义。

这个问题的解决办法是 Girard 的候选者方法（Girard、Lafont 和 Taylor，1989）。对 Girard 方法的解释超出了本讨论的范围，但非形式地说，该方法是这样运作的：逻辑等价的定义不是对类型进行量化，而是对类型的可能解释（称为*候选者*）进行量化。重要的是，候选者配备了它们自己的逻辑等价概念，这一概念可以独立地定义（即不引用逻辑等价的一般定义）。因此，逻辑等价的定义可以引用任意的候选者，而仍然是良基的。

*7.4.2　提示*<atapl-sol-7-4-2>　首先，通过考虑 $step$ 的不同情形，证明

$ cf(S_1, t_1) step cf(S_2, t_2) quad ==> quad (forall S) (cf(S @ S_2, t_2) term ==> cf(S @ S_1, t_1) term) $

由此推出 (7.7) 的“当”的部分。对于“仅当”的部分，证明

$ {(S, t) | (exists S_1, S_2, v) thin S = S_1 @ S_2 et cf(S_2, t) step^* cf(Id, v) et cf(S_1, v) term} $

在图 7-2 中归纳定义终止关系的公理和规则下是封闭的。

*7.5.4　解*<atapl-sol-7-5-4>　对于性质 (iii)，假定 $R$ 是相容的，对 $Gamma tack t : T$ 的推导作归纳来论证这个定型判断蕴涵 $Gamma tack t R t : T$ 成立。对于性质 (v)，若 $R = union.big_(i in I) R_i$，其中 $I != emptyset$ 且每个 $R_i$ 都是相容的，首先注意到由 (iii)，$R$ 是自反的，因为它至少包含一个关系 $R_i$。对于图 7-4 中只有单个假设的每个相容性性质，显然 $R$ 具有该性质，因为每个 $R_i$ 都具有它。对于有多个假设的相容性性质，我们可以把它们分解为一串单假设的相容性，并诉诸 $R$ 的传递性（这是我们所假定的）。例如，考虑函数应用的相容性性质。只需证明 $R$ 满足

#math.equation(block: true, numbering: _ => "(A.1)", $ (Gamma tack v_1 R v'_1 : T_1 -> T_2 quad Gamma tack v_2 : T_1) / (Gamma tack v_1 thin v_2 R v'_1 thin v_2 : T_2) $)

以及

#math.equation(block: true, numbering: _ => "(A.2)", $ (Gamma tack v_1 : T_1 -> T_2 quad Gamma tack v_2 R v'_2 : T_1) / (Gamma tack v_1 thin v_2 R v_1 thin v'_2 : T_2) $)

因为这样一来，若 $Gamma tack v_1 R v'_1 : T_1 -> T_2$ 且 $Gamma tack v_2 R v'_2 : T_1$，我们就得到

$ & Gamma tack v_1 thin v_2 R v'_1 thin v_2 : T_2 && quad "由 (A.1)，因为" Gamma tack v_2 : T_1 \
  & Gamma tack v'_1 thin v_2 R v'_1 thin v'_2 : T_2 && quad "由 (A.2)，因为" Gamma tack v'_1 : T_1 -> T_2 $

从而由传递性得 $Gamma tack v_1 thin v_2 R v'_1 thin v'_2 : T_2$。每个单假设性质 (A.1) 和 (A.2) 对 $R$ 都成立，因为它们对每个 $R_i$ 都成立：每个都是函数应用的相容性性质的特例，因为每个 $R_i$ 都是相容的，从而由 (iii) 也是自反的。

*7.5.10　解*<atapl-sol-7-5-10>　考虑帧栈

$ S & eq.def Id compose (x.(funr f(x' : Bool) = "if" x' "then" "true" "else" f thin x') thin x) \
  S_T & eq.def Id compose (x.(funr f(x' : T) = "true") thin x) $

注意 $emptyset tack S : Bool lolli Bool$ 且 $emptyset tack S_T : T lolli Bool$。不难看出，对所有 $emptyset tack b : Bool$，有

#math.equation(block: true, numbering: _ => "(A.3)", $ S[b] term quad "当且仅当" quad cf(Id, b) step^* cf(Id, "true") $)

并且对所有 $emptyset tack t : T$，有

#math.equation(block: true, numbering: _ => "(A.4)", $ t term quad "当且仅当" quad cf(Id, S_T [t]) step^* cf(Id, "true") $)

由 (A.3) 以及 $cx$ 是同余关系这一事实（从而 $emptyset tack b cx b' : Bool$ 蕴涵 $emptyset tack S[b] cx S[b'] : Bool$），可以推出 $cx$ 是 true 充分的；因此它包含于 $attach(=, br: "ctx", tr: "true")$。类似地，(A.4) 以及 $attach(=, br: "ctx", tr: "true")$ 是同余关系这一事实蕴涵它是充分的，因此包含于 $cx$。

*7.6.7　解*<atapl-sol-7-6-7>　由于 $(-)^(s t)$ 是扩张的，我们有 $r subset.eq r^(s t)$；由于 $r$ 只关联值，这蕴涵 $r subset.eq r^(s t v)$。于是由于 $(-)^(s t)$ 是单调的，我们有 $r^(s t) subset.eq r^(s t v s t)$。反过来，由于对任意 $r'$ 都有 $(r')^v subset.eq r'$，我们有 $r^(s t v) subset.eq r^(s t)$；然后由于 $(-)^(s t)$ 是单调且幂等的，$r^(s t v s t) subset.eq r^(s t s t) = r^(s t)$。

*7.6.14　提示*<atapl-sol-7-6-14>　(7.26) 的证明与 (7.21) 的证明完全类似，要用到终止关系的如下性质：

$ (cf(S, v.l) term <==> cf(S', v'.l) term) quad "当且仅当" quad (cf(S compose (x.x.l), v) term <==> cf(S' compose (x.x.l), v') term) $

类似地，(7.27) 的证明由下式得出：

$ (cf(S, v thin T) term <==> cf(S', v' thin T') term) quad "当且仅当" quad (cf(S compose (x.x thin T), v) term <==> cf(S' compose (x.x thin T'), v') term) $

*7.6.18　解*<atapl-sol-7-6-18>　只需证明

#math.equation(block: true, numbering: _ => "(A.5)", $ (forall n = 0, 1, ...) thin (F_n, F'_n) in funr(r_1, r_2) $)

其中 $F_n$ 和 $F'_n$ 是如定理 7.4.4 中那样分别与 $F$ 和 $F'$ 相关联的展开。因为如果 (A.5) 成立，那么利用 $(-)^(s t)$ 是扩张的这一事实，对每个 $n$ 有

$ (F_n, F'_n) in funr(r_1, r_2) subset.eq funr(r_1, r_2)^(s t) $

于是由引理 7.6.8 中的可容许性性质，我们有 $(F, F') in funr(r_1, r_2)^(s t)$。因此，由引理 7.6.13，由于 $(r_2)^(s t) = r_2$，有 $(F, F') in funr(r_1, r_2)^(s t v) = funr(r_1, r_2)$。(A.5) 通过对 $n$ 作归纳来证明：

_基础情形 $n = 0$：_ 由 $F_0$ 的定义，对任何 $S in "Stack"(T_2)$ 和 $v_1 in "Val"(T_1)$，$cf(S, F_0 thin v_1) term$ 都不成立；$F'_0$ 也类似。因此，对所有 $(v_1, v'_1) in (r_1)^v$，对任何 $s in "SRel"(T_2, T'_2)$ 都有 $(F_0 thin v_1, F'_0 thin v'_1) in s^t$，因而特别地对 $s = (r_2)^s$ 也成立。所以对所有 $(v_1, v'_1) in (r_1)^v$，有 $(F_0 thin v_1, F'_0 thin v'_1) in (r_2)^(s t) = r_2$。因此 $(F_0, F'_0) in funr(r_1, r_2)$。

_归纳步骤：_ 假设 $(F_n, F'_n) in funr(r_1, r_2)$。那么对任何 $(v_1, v'_1) in (r_1)^v$，由 (7.29) 我们有

$ (sb(f, F_n) sb(x, v_1) t, sb(f, F'_n) sb(x, v'_1) t') in r_2 $

由 $F_(n+1)$ 的定义和推论 7.5.8，我们有 $emptyset tack F_(n+1) thin v_1 cx sb(f, F_n) sb(x, v_1) t$；类似地，$emptyset tack F'_(n+1) thin v'_1 cx sb(f, F'_n) sb(x, v'_1) t'$。所以由于 $r_2$ 是闭的，我们可以应用引理 7.6.8 中的尊重等价性质，得出 $(F_(n+1) thin v_1, F'_(n+1) thin v'_1) in r_2$。由于这对任何 $(v_1, v'_1) in (r_1)^v$ 都成立，我们有 $(F_(n+1), F'_(n+1)) in funr(r_1, r_2)$。

*7.6.19　解*<atapl-sol-7-6-19>　为了证明 $(v, v') in {l_i = r_i}^(i in 1..n)$，我们必须对每个 $i in 1..n$ 证明 $(v.l_i, v'.l_i) in r_i$。由于每个 $r_i$ 都是闭的，这等价于证明 $(v.l_i, v'.l_i) in (r_i)^(s t)$，即对 $(r_i)^s$ 中的所有 $(S, S')$，$cf(S, v.l_i) term <==> cf(S', v'.l_i) term$ 成立。但由 $v$ 的定义，$cf(S, v.l_i) term <==> cf(S, v_i) term$；$v'$ 也类似。所以只需证明 $cf(S, v_i) term <==> cf(S', v'_i) term$；而这是成立的，因为根据假设 $(v_i, v'_i) in r_i$ 且 $(S, S') in (r_i)^s$。

*7.6.20　解*<atapl-sol-7-6-20>　为了证明 $(lambda X . v, lambda X . v') in lambda r . R(r)$，我们必须对每个 $T_1, T'_1 in "Typ"$ 和 $r in "TRel"(T_1, T'_1)$ 证明 $((lambda X . v) thin T_1, (lambda X . v') thin T'_1) in R(r)$。由于每个 $R(r)$ 都是闭的，这等价于证明 $((lambda X . v) thin T_1, (lambda X . v') thin T'_1) in R(r)^(s t)$，即对所有 $(S, S') in R(r)^s$，$cf(S, (lambda X . v) thin T_1) term <==> cf(S', (lambda X . v') thin T'_1) term$ 成立。但 $cf(S, (lambda X . v) thin T_1) term <==> cf(S, sb(X, T_1) v) term$；$v'$ 也类似。所以只需证明 $cf(S, sb(X, T_1) v) term <==> cf(S', sb(X, T'_1) v') term$；而这是成立的，因为根据假设 $(sb(X, T_1) v, sb(X, T'_1) v') in R(r)$ 且 $(S, S') in R(r)^s$。#footnote[原书此解答中有几处 $T$/$T_1$、$S$/$S'$、$v$/$v'$ 的笔误，这里已径改。——译者注]

*7.6.21　提示*<atapl-sol-7-6-21>　为了证明 $("if" v "then" t_1 "else" t_2, "if" v' "then" t'_1 "else" t'_2) in r = (r)^(s t)$，只需对所有 $(S, S') in (r)^s$ 证明

$ cf(S, "if" v "then" t_1 "else" t_2) term <==> cf(S', "if" v' "then" t'_1 "else" t'_2) term $

或者等价地，

$ cf(S compose (x."if" x "then" t_1 "else" t_2), v) term <==> cf(S' compose (x."if" x "then" t'_1 "else" t'_2), v') term $

为此，证明

$ (S compose (x."if" x "then" t_1 "else" t_2), S' compose (x."if" x "then" t'_1 "else" t'_2)) in (Id_Bool)^s $

*7.6.22　解*<atapl-sol-7-6-22>　对任何 $(S, S') in (r_2)^s$，由关于 $t$、$t'$ 的假设以及 $ex(r_1, R(r_1))$ 的定义（图 7-5）可以推出

$ (S compose (y.unpk(X, x, y, t)), S' compose (y.unpk(X, x, y, t'))) $

属于 $ex(r_1, R(r_1))^s$。因此，若 $(v, v') in ex(r_1, R(r_1))^(s t v) subset.eq (ex(r_1, R(r_1))^s)^t$，则

$ cf(S compose (y.unpk(X, x, y, t)), v) term <==> cf(S' compose (y.unpk(X, x, y, t')), v') term $

从而 $cf(S, unpk(X, x, v, t)) term <==> cf(S', unpk(X, x, v', t')) term$。由于这对所有 $(S, S') in (r_2)^s$ 都成立，我们推出

$ (unpk(X, x, v, t), unpk(X, x, v', t')) in (r_2)^(s t) = r_2 $#footnote[原书此解答末尾两处误作 $S$ 和 $v$、$t$，这里已径改为 $S'$ 和 $v'$、$t'$。——译者注]

*7.6.23　解*<atapl-sol-7-6-23>　对任何 $(S, S') in (r_2)^s$，由关于 $t$、$t'$ 的假设可以推出 $(S compose (x.t_2), S' compose (x.t'_2)) in (r_1)^(v s)$。由于 $((r_1)^(v s))^t = r_1$，若 $(t_1, t'_1) in r_1$，则我们得到 $cf(S compose (x.t_2), t_1) term <==> cf(S' compose (x.t'_2), t'_1) term$，从而

$ cf(S, lett(x, t_1, t_2)) term <==> cf(S', lett(x, t'_1, t'_2)) term $

由于这对所有 $(S, S') in (r_2)^s$ 都成立，我们推出

$ (lett(x, t_1, t_2), lett(x, t'_1, t'_2)) in (r_2)^(s t) = r_2 $

*7.7.10　解*<atapl-sol-7-7-10>　由于 $N$ 没有闭值，$ex(X, N)$ 也没有。另一方面，

$ "val" v = lambda Y . funr f(x : forall X . N -> Y) = (f thin x) : Y $

是类型 $forall Y . (forall X . N -> Y) -> Y$ 的一个闭值。如果具有所述性质的 $i$ 和 $j$ 存在，我们就可以用它们由 $v$ 构造出一个类型为 $ex(X, N)$ 的闭值，而这是不可能的。（因为 $i(j thin v)$ 和 $v$ 是 ciu 等价的（定理 7.5.7）；所以由于 $v term$，我们也有 $i(j thin v) term$。因此由习题 7.4.2，对某个 $v'$ 有 $cf(Id, j thin v) step^* cf(Id, v')$，而由习题 7.4.3，$v'$ 是一个类型为 $ex(X, N)$ 的闭值。）

*8.2.1　解*<atapl-sol-8-2-1>　在撰写本书时，名义式模块系统能被推进到什么程度这一问题仍是完全开放的。Odersky、Cremet、Röckl 和 Zenger（2003）最近朝这个方向迈出了一步。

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

定义 `M` 为表达式 `if flip() then m1 else m2`，其中函数 `flip:unit→bool` 在每次调用时交替返回 true 和 false。现在考虑项 `t = M.f(M.c)`。它是良型的，因为 `M.f : M.X→M.X` 且 `M.c : M.X`。但 `t` 的求值会出错：要么把 `succ` 应用于一个类型为 `Bool` 的值，要么把 `not` 应用于一个类型为 `Int` 的值。

*8.5.4　解*<atapl-sol-8-5-4>　在按名调用的框架中，变量不能再被看作确定的，因为它们代表未求值的模块表达式。因此，我们无法通过把一个不确定的模块表达式绑定到一个变量上来使之“确定化”，结果是没有办法使用它的类型分量。

*8.5.5　解*<atapl-sol-8-5-5>　考虑以下声明：

```
signature I = sig { type X
                    val x : X }
module m = mod { type X = Int
                 val x = 5 }
module n = mod { type X = Bool
                 val x = true }
```

那么项 `(λx : (m:>I).X ...)((m:>I).x)` 是良型的，但项 `(λx : (n:>I).X ...)((m:>I).x)` 不是。

*8.5.6　解*<atapl-sol-8-5-6>　例如，我们可能在两个不同的散列表中对同一个值求散列，得到两个散列码；它们类型相同，因而可以比较，比较的结果却（出人意料地）是不相等。反过来，我们也可能运气不好，把两个不同的值散列到同一个散列码上。

*8.5.7　解*<atapl-sol-8-5-7>　考虑签名

```
signature INTDICT =
  sig {
    type T
    val insert : T × Int → T
    val lookup : T × Int → Bool
  }
```

如果 `M` 和 `N` 都把 `INTDICT` 实现为一个整数列表，但 `M` 要求列表是有序的，而 `N` 不要求，那么把 `N.lookup` 与 `M.lookup` 互换使用可能会导致一个已插入的键找不到。

*8.5.9　解*<atapl-sol-8-5-9>　签名

```
signature J = sig {
  type X : *→*
  type Y : * }
```

是 `I` 的一个避开 `m` 的超签名。对每个类型 `A`，签名

```
signature KA = sig {
  type X : *→*
  type Y = X(A) }
```

也是 `I` 的一个避开 `m` 的超签名。但签名 `J` 是每个签名 `KA` 的真超签名，所以它不可能是主签名；然而只要 `A` 和 `B` 是不等价的类型，签名 `KA` 和 `KB` 就是不可比较的。

关于 System $F_(<=)$ 中的一个例子，参见 Ghelli 和 Pierce（1992）。

*8.7.1　解*<atapl-sol-8-7-1>　因为那样一来，就没有办法得到完全抽象的类型 `(dict1:>Dict).X` 的实例，因而也就永远无法往字典里放入任何东西。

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

*8.8.1　解*<atapl-sol-8-8-1>　函子签名是描述模块层函数的签名；而签名族本身是一个从模块到签名的函数。函子签名的体是一个以函子参数为索引的签名族。或者，用 Sannella、Sokolowski 和 Tarlecki（1992）所创造的口号来说：参数化的（程序规约）≠（参数化的程序）规约。

从某种意义上说，在一阶模块系统的情形下，并不真正需要函子签名本身，因为不存在可变的函子。我们可以只说一族模块具有一族签名，每个模块实例确定一个相应的签名实例。但出于高阶或分离编译的目的，我们需要一种记法来表示“F 是一个实现签名 I 的函子”。

*8.8.2　解*<atapl-sol-8-8-2>　可以，但我们需要确保 `dictFun` 函子把其参数作为一个子模块包含在其结果中：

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

*8.8.4　解*<atapl-sol-8-8-4>　`compose8` 函子将需要 9 个类型参数；`compose16` 将需要 17 个。注意，在这一系列例子中，每个函子中做有用工作的部分与其前一个的大小相同，而“讨厌的参数化”的数量却指数式地增长。

*8.8.5　解*<atapl-sol-8-8-5>　设 `HashFun` 是一个 generative 的散列表函子。如果通过 subsumption，`HashFun` 可以看作 applicative 的，那么两个实例将确定同一个抽象类型，从而允许混淆不同的散列表。

*8.10.1　解*<atapl-sol-8-10-1>　我们意义上的模块对应于一个“.c”文件，它包含过程和函数定义、类型定义以及全局变量的声明。通过把过程、函数和变量声明为 `static`，可以使它们成为私有的；否则它们被认为是导出的。我们意义上的签名对应于一个“.h”文件，它包含过程和函数的头部、类型定义以及全局变量的声明。模块的编译后版本对应于“.o”文件，它们被链接（例如在 Unix 中使用 `ld` 命令）成完整的可执行程序。

*8.10.2　解*<atapl-sol-8-10-2>　对 Java 的模块化特性与本章所描述的特性进行严格比较实际上相当困难。不过，这里有一些观察。

Java 中的类是一种中等规模的程序结构化手段，并且常常是一个抽象单元，它在其字段之间维护着有意义的不变式，并且只允许通过它自己的方法访问这些字段。在这些方面，类就像模块。然而，Java 的类没有类型分量。反过来，类的实例化（即对一个类使用 `new` 来得到一个对象）是我们不对模块做的事情。此外，Java 中的类不是编译单元——一般来说，不可能把一个类与它所引用的其他类分开来编译（例如，因为允许相互递归的引用）。

Java 中的对象也有点像模块，它提供了一组命名的分量；然而，与类一样，对象不包含类型分量#footnote[……除了在带虚类型的实验性扩展中（Thorup，1997；Torgersen，1998；Igarashi 和 Pierce，1999，等等）。]——只包含方法（函数）和字段（存放指向对象的指针的引用单元）。

Java 的接口和抽象类（其所有方法都是虚的）都有点像本章意义上的签名，因为它们描述了一个对象的分量而不提供实现。

接口和抽象类可以用来在 Java 中实现分离编译，但其风格与这里所讨论的分离编译有所不同。人们定义一个接口 `I`，然后定义一个实现 `I` 的类，并单独定义另一个期望得到一个实现 `I` 的对象的类。这两个类可以彼此分开编译。

Java 的包在结构化和分解大型软件系统的命名空间方面也很有用，但它们并不具有我们意义上的模块的许多特征：包不是分离编译的单元，也没有“包的签名”这一概念。这表明，通过为包配备签名，可以把它们变成更像真正模块的东西。Bauer、Appel 和 Felten（1999）探索了这一扩展。

*9.1.4　解*<atapl-sol-9-1-4>　T-TLet 中的前提 $Gamma tack T_2 kk *$ 保证局部变量 $X$ 只出现在它被定义的作用域之内，而不出现在 $T_2$ 中。省略这个旁条件将不仅允许 $tack (lett(X, Nat, lambda y : X . y + 1)) : Nat -> Nat$，而且允许 $tack (lett(X, Nat, lambda y : X . y + 1)) : X -> Nat$。于是，诸如

$ (lett(X, Nat, lambda y : X . y + 1)) thin (lett(X, Nat times Nat, {5, 4})) $

这样的代码能通过类型检查，因为函数可以定型为 $X -> Nat$，参数可以定型为 $X$。然而在运行时，这段代码会试图给一个序对加一，因此理应遭到拒绝。

*9.1.5　解*<atapl-sol-9-1-5>　如果在简单类型 λ 演算中加入原始定义，我们大概会希望允许类型变量出现在类型中（这需要扩展类型的语法），并允许类型定义出现在上下文中。不过，与 $llet$ 不同，每个类型变量都会有一个定义（并且具有 kind $*$，因为这个语言没有类型算子）。这些定义将导出一个纯粹基于定义展开的、上下文敏感的类型等价关系；因此，加入 $F^omega$ 的规则 T-Eq 是合适的。

鉴于没有类型算子，进一步的扩展可能是允许具有固定元数的参数化类型定义，即允许上下文中出现诸如 $X(Y_1, Y_2) = Y_1 -> Y_2$ 这样的定义，然后允许 $X$ 的完全应用（如 $X(Nat, Bool -> Bool)$）出现在类型中。这就带来了提供错误数目参数的不良构类型（例如单独的 $X$ 或 $X(Nat)$）的可能性，因此可能需要一个类型良构性判断。

*9.1.8　解*<atapl-sol-9-1-8>　这个逻辑关系出于同样的原因，满足与第 6 章中的逻辑关系相同的性质（是一个单调的部分等价关系，并且在弱头展开下封闭）。

*A.1　引理*

+ 若 $Gamma tack S isb T kk K$ 且 $Gamma' supset.eq Gamma$，则 $Gamma' tack S isb T kk K$。
+ 若 $Gamma tack S isb T kk K$，则 $Gamma tack T isb S kk K$。
+ 若 $Gamma tack S isb T kk K$ 且 $Gamma tack T isb U kk K$，则 $Gamma tack S isb U kk K$。
+ 若 $Gamma tack S isb T kk K$，且 $Gamma atk S' whr^* S$，$Gamma atk T' whr^* T$，则 $Gamma tack S' isb T' kk K$。□

主引理的一个相应版本也成立。所有路径都是弱头正规的这一点不再成立，所以我们在第 2 部分中把它作为一个显式的要求：

*A.2　引理〔主引理〕*

+ 若 $Gamma tack S isb T kk K$，则 $Gamma atk S <=> T kk K$。
+ 若 $Gamma atk S <-> T kk K$，其中 $S$ 和 $T$ 是路径（一个被应用零次或多次的变量），且 $Gamma atk S arrow.b.double S$，$Gamma atk T arrow.b.double T$，则 $Gamma tack S isb T kk K$。□

*证明*　对 $K$ 作同时归纳。□

由于代换的逻辑等价的定义已经改变，我们需要重新检查它是一个等价关系。

*A.3　引理*

+ 若 $Gamma' tack gamma isb delta kk Gamma$，则 $Gamma' tack delta isb gamma kk Gamma$。
+ 若 $Gamma' tack gamma isb gamma' kk Gamma$ 且 $Gamma' tack gamma' isb gamma'' kk Gamma$，则 $Gamma' tack gamma isb gamma'' kk Gamma$。□

*证明*

+ 由引理 A.1(2) 得出。
+ 假定 $X kk K in Gamma$。那么由引理 A.1(3)，与以前一样有 $Gamma' tack gamma(X) isb gamma''(X) kk K$。

  或者，假定 $X kk K = T in Gamma$。那么在其他推论之外，我们知道 $Gamma' tack gamma(X) isb gamma'(X) kk K$，$Gamma' tack gamma(T) isb gamma'(X) kk K$，$Gamma' tack gamma'(X) isb gamma''(X) kk K$，以及 $Gamma' tack gamma'(X) isb gamma''(T) kk K$。于是由引理 A.1(2,3)，$Gamma' tack gamma(X) isb gamma''(X) kk K$，$Gamma' tack gamma(T) isb gamma''(X) kk K$ 且 $Gamma' tack gamma(X) isb gamma''(T) kk K$，正如所要求的。□

最后，我们有基本定理：

*A.4　定理〔基本定理〕*

+ 若 $Gamma tack T kk K$ 且 $Gamma' tack gamma isb delta kk Gamma$，则 $Gamma' tack gamma(T) isb delta(T) kk K$。
+ 若 $Gamma tack S equiv T kk K$ 且 $Gamma' tack gamma isb delta kk Gamma$，则 $Gamma' tack gamma(S) isb delta(T) kk K$。□

*证明*　我们对推导作归纳。大多数情形与第 6 章中相应的证明完全相同（只是从项的 λ 演算转换到了类型的 λ 演算）。新规则 Q-Def 和 K-Def 的情形直接由我们对 $gamma$ 和 $delta$ 的假设得出。K-All 和 Q-All 的情形彼此类似；我们只概述前者。

_情形 Q-All：_#footnote[原书此处标作 Q-All，但所述为 K-All 的情形。——译者注] $Gamma tack forall X kk K_1 . T_2 kk *$，因为 $Gamma, X kk K_1 tack T_2 kk *$。

利用主引理，我们有 $Gamma', X kk K_1 tack gamma[X |-> X] isb delta[X |-> X] kk Gamma, X kk K_1$。由归纳假设，我们有 $Gamma', X kk K_1 tack (gamma[X |-> X]) T_2 isb (delta[X |-> X]) T_2 kk *$。由主引理，$Gamma', X kk K_1 atk (gamma[X |-> X]) T_2 <=> (delta[X |-> X]) T_2 kk *$。于是 $Gamma' atk gamma(forall X kk K_1 . T_2) <-> delta(forall X kk K_1 . T_2) kk *$。全称量化的类型是弱头正规的，所以最后再用一次主引理，$Gamma' tack gamma(forall X kk K_1 . T_2) isb delta(forall X kk K_1 . T_2) kk *$。□

由于代换的逻辑等价的定义变得更加复杂，恒等代换与其自身逻辑相关这一事实不再是主引理的一个直接推论。

*A.5　引理*　设 $gamma$ 是恒等代换。若 $Gamma tack wf$，则 $Gamma tack gamma isb gamma kk Gamma$。□

*证明*　对 $Gamma tack wf$ 的证明作归纳。

_情形 CTX-Type：_ $Gamma = Gamma', x : T$，且 $Gamma' tack wf$。

由归纳假设。

_情形 CTX-Kind：_ $Gamma = Gamma', X kk K$，且 $Gamma' tack wf$。

由归纳假设，我们有 $Gamma' tack gamma isb gamma kk Gamma'$。由单调性，$Gamma tack gamma isb gamma kk Gamma'$。最后，由主引理我们有 $Gamma tack X isb X kk K$，所以 $Gamma tack gamma isb gamma kk Gamma$。

_情形 CTX-Def：_ $Gamma = Gamma', X kk K = T$，且 $Gamma' tack T kk K$。

由归纳假设和单调性，我们同样有 $Gamma tack gamma isb gamma kk Gamma'$。由基本定理，$Gamma tack T isb T kk K$。于是由弱头展开，$Gamma tack X isb T kk K$，$Gamma tack T isb X kk K$，且 $Gamma tack X isb X kk K$。因此，$Gamma tack gamma isb gamma kk Gamma$。□

*A.6　推论〔完备性〕*　若 $Gamma tack S kk K$，$Gamma tack T kk K$，且 $Gamma tack S equiv T kk K$，则 $Gamma atk S <=> T kk K$。□

*证明*　用恒等代换应用基本定理。□

*A.7　推论〔终止性〕*　若 $Gamma tack S kk K$ 且 $Gamma tack T kk K$，则 $Gamma atk S <=> T kk K$ 是可判定的（即确定性的证明搜索必定总是以成功或失败而终止）。□

*证明*　由完备性，我们知道 $Gamma atk S <=> S kk K$ 且 $Gamma atk T <=> T kk K$。我们可以通过对前者的算法作归纳来证明 $S$ 和 $T$ 的比较必定终止。□

*9.1.9　解*<atapl-sol-9-1-9>　举一个例子，等价

$ X kk (* => * => *) = (lambda Y kk (* => *) . Y thin Nat) tack X (lambda Z kk * . Z) equiv X (lambda Z kk * . Nat) $

是可证的，因为两边都可证地等价于 $Nat$。#footnote[原书所给 $X$ 的 kind 与其定义不符，似应为 $(* => *) => *$。——译者注]然而，在 $X$ 的定义相同的情况下，我们有 $X (lambda Z kk * . Nat) equiv.not X (lambda Z kk * . Bool)$。

Pfenning 和 Schürmann（1998）给出了一个语法判据，用以检测一组单射的类型算子，它们只有在给定等价的参数时才产生等价的结果，因此可以由实现加以特殊处理。

*9.2.1　解*<atapl-sol-9-2-1>　一个等价的最精确接口是

$ Pi m : (Sigma m' : mb(*) . mb(!m')) . thin (Sigma m'' : mb(* = !m.1 times !m.1) . mb(!m.1 times !m.1)) $

它是无穷多个接口的子接口，其中包括

$ Pi m : (Sigma m' : mb(*) . mb(!m')) . thin (Sigma m'' : mb(*) . mb(!m'')) $

以及

$ Pi m : (Sigma m' : mb(* = Nat) . mb(Nat)) . thin (Sigma m'' : mb(* = Nat times Nat) . mb(Nat times Nat)) $

*9.2.2　解*<atapl-sol-9-2-2>　若 $Nat <: Top$，那么与记录的深度子类型相类比，我们可以允许 $mb(Nat) <: mb(Top)$。与此相反，接口 $mb(* = Nat)$ 和 $mb(* = Top)$ 必须是互不相关的，因为一个包含类型 $Nat$ 的模块并不是一个包含类型 $Top$ 的模块，反之亦然。为了看清会出什么问题，假定 $mb(* = Nat) <: mb(* = Top)$，并设 $M$ 是模块 $mb(Nat)$。那么 $M : mb(* = Nat)$，由 subsumption 又可得出 $M : mb(* = Top)$。此时，我们就可以证明 $!M equiv Nat$ 且 $!M equiv Top$，从而 $Nat equiv Top$。

*9.2.3　解*<atapl-sol-9-2-3>　由

$ & (lambda m : Sigma m : mb(*) . mb(!m)) . thin mb(mb(lambda X kk * . (!m.1) kk * => *), !m.2) \
  & quad (mb(mb(Nat kk *), mb(3 kk Nat)) :> Sigma m : mb(*) . mb(!m)) $

或者使用语法糖，由

$ & "let" m = mb(mb(Nat kk *), mb(3 kk Nat)) :> Sigma m : mb(*) . mb(!m) \
  & "in" \
  & quad mb(mb(lambda X kk * . (!m.1) kk * => *), !m.2) $

定义的模块满足接口 $Sigma m' : mb(* => *) . mb((!m')(Nat))$，更一般地，对任何类型 $T$ 满足接口 $Sigma m' : mb(* => *) . mb((!m')(T))$，但它不满足任何一个同时是所有这些接口的子接口的接口。

*9.3.1　解*<atapl-sol-9-3-1>　若 $Nat <: Top$，那么我们应当预期 $Sg(Nat)$ 和 $Sg(Top)$ 是在子 kind 层次中互不相关的 kind。所有 kind 为 $Sg(Nat)$ 的类型都可证地等价于 $Nat$，因此不应当可证地等价于 $Top$。另见习题 9.2.2。#footnote[原书此处作“Exercise A”，当系交叉引用有误，这里按文意改为习题 9.2.2。——译者注]

*9.3.7　解*<atapl-sol-9-3-7>　我们再次对 $K$ 的大小作归纳。假定 $Gamma tack S kk Sg(T kk K)$ 且 $Gamma tack T kk K$。

_情形：_ $K = *$，于是 $Sg(T kk K) = Sg(T)$。

那么由规则 Q-SElim 有 $Gamma tack S equiv T kk Sg(T)$，由 SK-Forget 有 $Gamma tack Sg(T) <: *$，所以由规则 Q-Sub 有 $Gamma tack S equiv T kk *$。

_情形：_ $K = Sg(U)$，于是 $Sg(T kk K) = Sg(T)$。

由规则 Q-SElim，我们有 $Gamma tack S equiv T kk Sg(S)$。由命题 9.3.4(5)、K-Sing 的反演以及 SK-Forget，我们有 $Gamma tack Sg(S) <: *$，所以由 Q-Sub 有 $Gamma tack S equiv T kk *$。由于 $Gamma tack T kk Sg(U)$，由类似的论证我们有 $Gamma tack T equiv U kk *$，从而 $Gamma tack S equiv U kk *$ 且 $Gamma tack Sg(S) <: Sg(U)$。因此，由 Q-Sub 我们有 $Gamma tack S equiv T kk Sg(U)$，正如所要求的。

_情形：_ $K = Pi X kk K_1 . K_2$，于是 $Sg(T kk K) = Pi X kk K_1 . Sg(T thin X kk K_2)$。

由命题 9.3.4(5) 和反演，我们有 $Gamma, X kk K_1 tack wf$，所以由命题 9.3.2(1) 和 K-App，$Gamma, X kk K_1 tack S thin X kk Sg(T thin X kk K_2)$。由同样的推理，我们有 $Gamma, X kk K_1 tack T thin X kk K_2$。由归纳假设，$Gamma, X kk K_1 tack S thin X equiv T thin X kk K_2$。因此，由规则 Q-Ext 我们有 $Gamma tack S equiv T kk Pi X kk K_1 . K_2$。

_情形：_ $K = Sigma X kk K_1 . K_2$，于是 $Sg(T kk K) = Sg(pi_1 T kk K_1) times Sg(pi_2 T kk sb(X, pi_1 T) K_2)$。

由 K-Fst 和 K-Snd，我们有 $Gamma tack pi_1 S kk Sg(pi_1 T kk K_1)$ 和 $Gamma tack pi_2 S kk Sg(pi_2 T kk sb(X, pi_1 T) K_2)$。再次由 K-Fst 和 K-Snd，我们有 $Gamma tack pi_1 T kk K_1$ 和 $Gamma tack pi_2 T kk sb(X, pi_1 T) K_2$，所以由归纳假设，我们有 $Gamma tack pi_1 S equiv pi_1 T kk K_1$ 和 $Gamma tack pi_2 S equiv pi_2 T kk sb(X, pi_1 T) K_2$。#footnote[原书此处误作 $pi_1 S equiv pi_2 T$，这里已径改。——译者注]因此，由规则 Q-Pair-Ext，我们有 $Gamma tack S equiv T kk Sigma X kk K_1 . K_2$，正如所要的。

按照图 9-9 中的定义，即使 $T$ 不满足 kind $K$，$Sg(T kk K)$ 也可能是一个良构的 kind；例如，取 $T = Nat$，$K = Sg(Nat -> Nat)$。那么我们有 $Gamma tack Nat kk Sg(Nat kk Sg(Nat -> Nat))$，但没有 $Gamma tack Nat equiv Nat kk Sg(Nat -> Nat)$。

*9.3.8　解*<atapl-sol-9-3-8>　利用事实 9.3.6 的性质，我们可以证明 Q-Beta-Fst 的可容许性。

#derivation(infer($Gamma tack pi_1 {T_1, T_2} equiv T_1 kk K_1$,
  infer($Gamma tack pi_1 {T_1, T_2} kk Sg(T_1 kk K_1)$,
    infer($Gamma tack {T_1, T_2} kk Sg(T_1 kk K_1) times K_2$,
      infer($Gamma tack T_1 kk Sg(T_1 kk K_1)$, $Gamma tack T_1 kk K_1$),
      $Gamma tack T_2 kk Sg(T_1 kk K_2)$))))

Q-Beta-Snd 的证明完全类似，而类似的思想也适用于 Q-AppAbs：

#derivation(infer($Gamma tack (lambda X kk K_(11) . T_(12)) thin T_2 equiv sb(X, T_2) T_(12) kk sb(X, T_2) K_(12)$,
  infer($Gamma tack (lambda X kk K_(11) . T_(12)) thin T_2 kk Sg(sb(X, T_2) T_(12) kk sb(X, T_2) K_(12))$,
    infer($Gamma tack (lambda X kk K_(11) . T_(12)) kk (Pi X kk K_(11) . Sg(T_(12) kk K_(12)))$,
      infer($Gamma, X kk K_(11) tack T_(12) kk Sg(T_(12) kk K_(12))$, $Gamma, X kk K_(11) tack T_(12) kk K_(12)$)),
    $Gamma tack T_2 kk K_(12)$)))

*9.3.9　解*<atapl-sol-9-3-9>　令 $Gamma_1 eq.def Y kk (Sg(Nat) => *) => *$。那么

$ Y kk (Sg(Nat) => *) => * atk Y (lambda X kk * . X) <=> Y (lambda X kk * . Nat) kk * $

因为
- $Gamma_1 atk Y (lambda X kk * . X) arrow.b.double Y (lambda X kk * . X)$
- $Gamma_1 atk Y (lambda X kk * . Nat) arrow.b.double Y (lambda X kk * . Nat)$
- $Gamma_1 atk Y (lambda X kk * . X) <-> Y (lambda X kk * . X) arrow.t *$，因为#footnote[右边似应为 $Y (lambda X kk * . Nat)$。——译者注]
  - $Gamma_1 atk Y <-> Y arrow.t (Sg(Nat) => *) => *$，并且
  - $Gamma_1 atk lambda X kk * . X <=> lambda X kk * . Nat kk Sg(Nat) => *$，因为
    - $Gamma_1, Z kk Sg(Nat) atk (lambda X kk * . X) thin Z <=> (lambda X kk * . Nat) thin Z kk *$，因为
      - $Gamma_1, Z kk Sg(Nat) atk (lambda X kk * . X) thin Z arrow.b.double Nat$
      - $Gamma_1, Z kk Sg(Nat) atk (lambda X kk * . Nat) thin Z arrow.b.double Nat$
      - $Gamma_1, Z kk Sg(Nat) atk Nat <-> Nat arrow.t *$。

对 $Y kk (* => *) => * atk Y (lambda X kk * . X) <=> Y (lambda X kk * . Nat) kk *$ 的类似证明会失败，因为它要求证明 $Y kk (* => *) => *, Z kk * atk (lambda X kk * . X) thin Z <=> (lambda X kk * . Nat) thin Z kk *$，从而要求证明 $Y kk (* => *) => *, Z kk * atk Z <-> Nat arrow.t *$。

*9.3.11　解*<atapl-sol-9-3-11>　编译期部分是

$ lambda X_m kk * times K_0 . thin {(pi_1 X_m) times (pi_1 X_m), S_0} $

而运行期部分是

$ lambda X_m kk * times K_0 . thin lambda x_m : T_0 times (pi_1 X_m) . thin {t_0, {x_m.2, x_m.2}} $

它们与直观的阶段分离进行相同的计算，但接受一些无用的参数（例如类型序对 $X_m$ 的第二个分量以及序对 $x_m$ 的第一个分量），并返回一些无用的结果（$S_0$ 和 $t_0$）。

*9.3.14　解*<atapl-sol-9-3-14>

+ 含有局部模块的项可以翻译为

  $ lr(|"let" m = M "in" t|) := "let" X_m = lr(|M|)_"c" "in" "let" x_m = lr(|M|)_"r" "in" lr(|t|) $

  两种 let 形式都可以在 $lS$ 中表示为派生形式，或者也可以扩展语言，使它们成为原始的。
+ 加入条件模块表达式会破坏阶段区分，因为条件模块中的类型，例如

  $ "if" ... "then" mb(Nat kk *) "else" mb(Unit2 kk *) $

  依赖于测试的运行时值。

*10.1.22　解*<atapl-sol-10-1-22>　在 Damas 和 Milner 的类型系统中，我们有：

#derivation(infer($emptyset tack lambda z_1 . lett(z_2, z_1, z_2) : X -> X$, name: [dm-Abs],
  infer($z_1 : X tack lett(z_2, z_1, z_2) : X$, name: [dm-Let],
    infer($z_1 : X tack z_1 : X$, name: [dm-Var]),
    infer($z_1 : X; z_2 : X tack z_2 : X$, name: [dm-Var]))))

注意，由于 $X$ 在环境 $z_1 : X$ 中自由出现，不可能以非平凡的方式把 dm-Gen 应用于判断 $z_1 : X tack z_1 : X$。因此，$z_2$ 不可能得到类型方案 $forall X . X$，而整个表达式也不可能得到类型 $X -> Y$，其中 $X$ 和 $Y$ 不同。

*10.1.23　解*<atapl-sol-10-1-23>　不难证明恒等函数具有类型 $int -> int$：

#derivation(infer($Gamma_0 tack lambda z . z : int -> int$, name: [dm-Abs],
  infer($Gamma_0; z : int tack z : int$, name: [dm-Var])))

事实上，这个定型推导中没有任何东西依赖于选择 $int$ 作为 $z$ 的类型。因此，我们完全可以改用一个类型变量 $X$。此外，在构成箭头类型 $X -> X$ 之后，我们可以使用 dm-Gen 对 $X$ 进行全称量化，因为 $X$ 不再出现在环境中。

#derivation(infer($Gamma_0 tack lambda z . z : forall X . X -> X$, name: [dm-Gen],
  infer($Gamma_0 tack lambda z . z : X -> X$, name: [dm-Abs],
    infer($Gamma_0; z : X tack z : X$, name: [dm-Var])),
  $X in.not ftv(Gamma_0)$))

值得注意的是，虽然这个定型推导使用了一个任意的类型变量 $X$，最终的定型判断却没有自由的类型变量。因此它与 $X$ 的选择无关。在下文中，我们把上面的定型推导称为 $Delta_0$。

接下来，我们证明在初始环境 $Gamma_0$ 下，后继函数具有类型 $int -> int$。我们用 $Gamma_1$ 表示 $Gamma_0; z : int$，并隐式地使用 dm-Var。

#derivation(infer($Gamma_0 tack lambda z . z pl hk(1) : int -> int$, name: [dm-Abs],
  infer($Gamma_1 tack z pl hk(1) : int$, name: [dm-App],
    infer($Gamma_1 tack pl z : int -> int$, name: [dm-App],
      $Gamma_1 tack pl : int -> int -> int$, $Gamma_1 tack z : int$),
    $Gamma_1 tack hk(1) : int$)))

在下文中，我们把上面的定型推导称为 $Delta_1$。现在我们可以为第三个定型判断构建一个推导。我们用 $Gamma_2$ 表示 $Gamma_0; f : int -> int$。

#derivation(infer($Gamma_0 tack lett(f, lambda z . z pl hk(1), f thin hk(2)) : int$, name: [dm-Let],
  $Delta_1$,
  infer($Gamma_2 tack f thin hk(2) : int$, name: [dm-App],
    $Gamma_2 tack f : int -> int$, $Gamma_2 tack hk(2) : int$)))

为了推出第四个定型判断，我们重用 $Delta_0$，它证明了恒等函数具有多态类型 $forall X . X -> X$。我们用 $Gamma_3$ 表示 $Gamma_0; f : forall X . X -> X$。由 dm-Var 和 dm-Inst，我们既有 $Gamma_3 tack f : (int -> int) -> (int -> int)$，又有 $Gamma_3 tack f : int -> int$。因此，我们可以构建如下推导：

#derivation(infer($Gamma_0 tack lett(f, lambda z . z, f thin f thin hk(2)) : int$, name: [dm-Let],
  $Delta_0$,
  infer($Gamma_3 tack f thin f thin hk(2) : int$, name: [dm-App],
    infer($Gamma_3 tack f thin f : int -> int$, name: [dm-App],
      $Gamma_3 tack f : (int -> int) -> (int -> int)$, $Gamma_3 tack f : int -> int$),
    $Gamma_3 tack hk(2) : int$)))

第一个和第三个判断在简单类型 λ 演算中是有效的，因为它们既不使用 dm-Gen 也不使用 dm-Inst，并且只用 dm-Let 把单态绑定 $f : int -> int$ 引入环境。第二个判断当然不是：由于它涉及一个非平凡的类型方案，它在简单类型 λ 演算中甚至不是一个良构的判断。第四个判断是良构的，但在简单类型 λ 演算中不可推导。这是因为在表达式 $f thin f thin hk(2)$ 中，$f$ 以两个不相容的类型被使用，即 $(int -> int) -> (int -> int)$ 和 $int -> int$。这两个类型都是 $forall X . X -> X$ 的实例，而这正是环境 $Gamma_3$ 中赋予 $f$ 的类型方案。

通过检查规则可知，$Gamma_0 tack hk(1) : T$ 的推导必定以 dm-Var 的一个实例开始，其形式为 $Gamma_0 tack hk(1) : int$。它后面可以跟任意多个序列（dm-Gen；dm-Inst）的实例，把 $int$ 变成形如 $forall ov(X) . int$ 的类型方案，然后再变回 $int$。因此，$T$ 必定是 $int$。由于 $int$ 不是箭头类型，可以推出应用 $hk(1) thin hk(2)$ 在 $Gamma_0$ 下不可能是良型的。事实上，由于这个表达式是卡住的，它在一个可靠的类型系统中不可能是良型的。

表达式 $lambda f . (f thin f)$ 在简单类型 λ 演算中是不良型的，因为没有任何类型 $T$ 能与一个形如 $T -> T'$ 的类型相同：事实上，$T$ 将是它自身的一个子项。在 DM 中，这个表达式同样是不良型的，但这一事实的证明稍微复杂一些。必须指出，由于 $f$ 是 λ 绑定的，它在环境中必须被赋予一个类型 $T$（而不是一个类型方案）。此外，必须注意到 dm-Gen 不适用于（除了以平凡的方式）判断 $Gamma_0; f : T tack f : T$，因为类型 $T$ 中的所有类型变量都在环境 $Gamma_0; f : T$ 中自由出现。一旦说明了这几点，证明就与在简单类型 λ 演算中的相同。

重要的是要注意，上述论证关键性地依赖于这样一个事实：$f$ 是 λ 绑定的，必须被赋予一个类型而不是一个类型方案。事实上，我们在这道习题前面已经证明，当 $f$ 是 let 绑定的并被赋予类型方案 $forall X . X -> X$ 时，自应用 $f thin f$ 是良型的。出于同样的原因，$lambda f . (f thin f)$ 在 System F 的一个隐式定型的变体中是良型的。它还依赖于类型是有限的这一事实：事实上，$lambda f . (f thin f)$ 在简单类型 λ 演算的一个带递归类型的扩展中是良型的，在那里等式 $T = T -> T'$ 有解。

稍后，我们将为 ML-类型系统开发一个类型推断算法，并证明它是正确的和完备的。那时，为了证明一个项是不良型的，只需模拟算法的一次运行，并检查它报告失败即可。

*10.3.2　解*<atapl-sol-10-3-2>　我们的假设是 $C, Gamma tack t : forall ov(X)[D] . T$ (1) 和 $C ent sb(vc(X), vc(T)) D$ (2)。不失一般性，我们还可以假定 $ov(X) disj ftv(C, Gamma, vc(T))$ (3)。由 hmx-Inst 和 (1)，我们有 $C and D, Gamma tack t : T$，由引理 10.3.1 得到 $C and D and vc(X) = vc(T), Gamma tack t : T$ (4)。现在，我们断言 $vc(X) = vc(T) ent T <= sb(vc(X), vc(T)) T$ (5) 成立；其证明见下一段。把 hmx-Sub 应用于 (4) 和 (5)，我们得到 $C and D and vc(X) = vc(T), Gamma tack t : sb(vc(X), vc(T)) T$ (6)。由 C-Eq 和 (2)，我们有 $C and vc(X) = vc(T) ent D$，所以 (6) 可以写成 $C and vc(X) = vc(T), Gamma tack t : sb(vc(X), vc(T)) T$ (7)。最后，(3) 蕴涵 $ov(X) disj ftv(Gamma, sb(vc(X), vc(T)) T)$ (8)。把规则 hmx-Exists 应用于 (7) 和 (8)，我们得到 $exists ov(X) . (C and vc(X) = vc(T)), Gamma tack t : sb(vc(X), vc(T)) T$ (9)。由 C-NameEq 和 (3)，$exists ov(X) . (C and vc(X) = vc(T))$ 等价于 $C$，因此 (9) 就是目标 $C, Gamma tack t : sb(vc(X), vc(T)) T$。

现在还需确立 (5)。一种可能的证明方法是展开 $ent$ 的定义并对 $T$ 作结构归纳。这里给出另一种公理化的方法。设 $Z$ 对 $T$、$vc(X)$ 和 $vc(T)$ 是新鲜的。由子类型的自反性和 C-ExTrans，我们有 $ctrue equiv T <= T equiv exists Z . (T <= Z and Z <= T)$，由 $equiv$ 的同余性和 C-ExAnd，它蕴涵 $vc(X) = vc(T) equiv exists Z . (T <= Z and vc(X) = vc(T) and Z <= T)$ (10)。此外，由 C-Eq，我们有 $(vc(X) = vc(T) and Z <= T) equiv (vc(X) = vc(T) and Z <= sb(vc(X), vc(T)) T) ent (Z <= sb(vc(X), vc(T)) T)$ (11)。结合 (10) 和 (11) 得到 $vc(X) = vc(T) ent exists Z . (T <= Z and Z <= sb(vc(X), vc(T)) T)$，由 C-ExTrans，它可以读作 $vc(X) = vc(T) ent T <= sb(vc(X), vc(T)) T$。

*10.3.3　解*<atapl-sol-10-3-3>　$ctrue, emptyset tack lambda z . z : int -> int$ 的最简单的推导是语法制导的。它与习题 10.1.23 中给出的 Damas-Milner 推导非常相似。

#derivation(infer($ctrue, emptyset tack lambda z . z : int -> int$, name: [hmx-Abs],
  infer($ctrue, z : int tack z : int$, name: [hmx-Var])))

与习题 10.1.23 中一样，我们可以改用一个类型变量 $X$ 来代替类型 $int$，然后使用 hmx-Gen 对 $X$ 进行全称量化。

#derivation(infer($ctrue, emptyset tack lambda z . z : forall X[ctrue] . X -> X$, name: [hmx-Gen],
  infer($ctrue, emptyset tack lambda z . z : X -> X$, name: [hmx-Abs],
    infer($ctrue, z : X tack z : X$, name: [hmx-Var])),
  $X disj ftv(ctrue, emptyset)$))

hmx-Gen 的这一实例的有效性依赖于等价 $ctrue and ctrue equiv ctrue$，以及判断按其约束假设的等价而被视为相同这一事实。

如果我们现在希望用 $int$ 实例化 $X$，可以如下使用 hmx-Inst'：

#derivation(infer($ctrue, emptyset tack lambda z . z : int -> int$, name: [hmx-Inst'],
  $ctrue, emptyset tack lambda z . z : forall X[ctrue] . X -> X$,
  $ctrue ent sb(X, int) ctrue$))

严格地说，这不是一个 HM(X) 推导，因为 hmx-Inst' 不属于图 10-7 的规则。然而，由于引理 10.3.1 的证明和习题 10.3.2 的解答都是构造性的，可以展示出它背后的 HM(X) 推导。我们得到：

#derivation(infer($exists Y . (Y = int), emptyset tack lambda z . z : int -> int$, name: [hmx-Exists],
  infer($Y = int, emptyset tack lambda z . z : int -> int$, name: [hmx-Sub],
    infer($Y = int, emptyset tack lambda z . z : Y -> Y$, name: [hmx-Inst],
      infer($Y = int, emptyset tack lambda z . z : forall X . X -> X$, name: [hmx-Gen],
        infer($Y = int, emptyset tack lambda z . z : X -> X$, name: [hmx-Abs],
          infer($Y = int, z : X tack z : X$, name: [hmx-Var])))),
    $Y = int ent Y -> Y <= int -> int$)))

由于 $exists Y . (Y = int)$ 等价于 $ctrue$，结论确实是所要的判断。

*10.4.1　解*<atapl-sol-10-4-1>　设 $X in.not ftv(Gamma)$ (1)。假定存在一个可满足的约束 $C$ 和一个类型 $T$，使得 $C, Gamma tack t : T$ (2) 成立。由于 (1)，我们发现，在对 $C$ 和 $T$ 作适当的重命名之后，可以进一步假定 $X in.not ftv(C, T)$ (3)。然后，把引理 10.3.1 应用于 (2)，我们得到 $C and T = X, Gamma tack t : T$，由 hmx-Sub 得到 $C and T = X, Gamma tack t : X$ (4)。此外，由 (3) 和 C-NameEq，我们有 $exists X . (C and T = X) equiv C$。由于 $C$ 是可满足的，这蕴涵 $C and T = X$ 也是可满足的。因此，我们找到了一个可满足的约束 $C'$，使得 $C', Gamma tack t : X$ 成立。

现在，假定 $Gamma$ 是封闭的，$X$ 是任意的。那么 (1) 成立，所以上一段证明了：如果 $t$ 在 $Gamma$ 中是良型的，那么存在一个可满足的约束 $C'$ 使得 $C', Gamma tack t : X$ 成立。由完备性性质，我们于是必定有 $C' ent jb(Gamma tack t : X)$。由于 $C'$ 是可满足的，这蕴涵 $jb(Gamma tack t : X)$ 也是可满足的。反过来，如果 $jb(Gamma tack t : X)$ 是可满足的，那么由可靠性性质，$t$ 在 $Gamma$ 中是良型的。

*10.7.1　解*<atapl-sol-10-7-1>　我们有

$ & "let" Gamma_0 "in" jb(c thin t_1 ... t_n : T') \
  equiv & "let" Gamma_0 "in" exists Z_1 ... Z_n . (and.big_(i=1)^n jb(t_i : Z_i) and c inst Z_1 -> ... -> Z_n -> T') && quad (1) \
  equiv & "let" Gamma_0 "in" exists Z_1 ... Z_n ov(X) . (and.big_(i=1)^n jb(t_i : Z_i) \
  & quad and T_1 -> ... -> T_n -> T <= Z_1 -> ... -> Z_n -> T') && quad (2) \
  equiv & "let" Gamma_0 "in" exists ov(X) . (and.big_(i=1)^n jb(t_i : T_i) and T <= T') && quad (3) $

其中 (1) 由约束生成的定义得出；(2) 由 C-InId 得出；(3) 由 C-Arrow、C-ExAnd 以及引理 10.4.6 得出。

*10.7.2　解*<atapl-sol-10-7-2>　我们必须首先确保 R-Add 尊重 $subset.eq.sq$（定义 10.5.4）。由于这条规则是纯的，只需确立 $"let" Gamma_0 "in" jb(hk(n_1) pl hk(n_2) : T)$ 蕴涵 $"let" Gamma_0 "in" jb(hat(n_1 + n_2) : T)$。事实上，我们有

$ & "let" Gamma_0 "in" jb(hk(n_1) pl hk(n_2) : T) \
  equiv & "let" Gamma_0 "in" (jb(hk(n_1) : int) and jb(hk(n_2) : int) and int <= T) && quad (1) \
  equiv & "let" Gamma_0 "in" (int <= int and int <= int and int <= T) && quad (2) \
  equiv & int <= T && quad (3) \
  equiv & "let" Gamma_0 "in" jb(hat(n_1 + n_2) : T) && quad (4) $

其中 (1) 和 (2) 由习题 10.7.1 得出；(3) 由 C-In\* 和子类型的自反性得出；(4) 再次由习题 10.7.1 得出。

其次，我们必须检查：如果格局 $c thin v_1 ... v_k \/ mu$（其中 $k >= 0$）是良型的，那么它要么是可归约的，要么 $c thin v_1 ... v_k$ 是一个值。

我们首先检查：每个具有类型 $int$ 的良型的值都具有 $hk(n)$ 的形式。事实上，假设 $"let" Gamma_0; rf M "in" jb(v : int)$ 是可满足的。那么 $v$ 不可能是一个程序变量，因为良型的值必定是封闭的。$v$ 不可能是一个内存位置 $m$，否则 $rf M(m) <= int$ 将是可满足的——但类型构造子 $rf$ 和 $int$ 是不相容的。$v$ 不可能是 $pl$ 或 $pl thin v'$，否则 $int -> int -> int <= int$ 或 $int -> int <= int$ 将是可满足的——但类型构造子 $->$ 和 $int$ 是不相容的。类似地，$v$ 不可能是一个 λ 抽象。因此，$v$ 必定具有 $hk(n)$ 的形式，因为这是剩下的唯一情形。

接下来，我们注意到，按照约束生成规则，如果格局 $c thin v_1 ... v_k \/ mu$ 是良型的，那么一个形如 $"let" Gamma_0; rf M "in" (c inst X_1 -> ... -> X_k -> T and jb(v_1 : X_1) and ... and jb(v_k : X_k))$ 的约束是可满足的。我们现在对 $c$ 分情形推理。

- 情形 $c$ 是 $hk(n)$。那么 $Gamma_0(c)$ 是 $int$。由于类型构造子 $int$ 和 $->$ 彼此不相容，这蕴涵 $k = 0$。由于 $hk(n)$ 是一个构造子，该表达式是一个值。
- 情形 $c$ 是 $pl$。我们可以假定 $k >= 2$，否则该表达式是一个值。那么 $Gamma_0(c)$ 是 $int -> int -> int$，所以由 C-Arrow，上面的约束蕴涵 $"let" Gamma_0; rf M "in" (X_1 <= int and X_2 <= int and jb(v_1 : X_1) and jb(v_2 : X_2))$，由引理 10.4.5，它又蕴涵 $"let" Gamma_0; rf M "in" (jb(v_1 : int) and jb(v_2 : int))$。因此，$v_1$ 和 $v_2$ 是良型的，类型为 $int$。由上面的说明，它们必定是整数字面量 $hk(n_1)$ 和 $hk(n_2)$。因此，该格局可以由 R-Add 归约。

*10.7.5　解*<atapl-sol-10-7-5>　我们必须首先确保 R-Ref、R-Deref 和 R-Assign 尊重 $subset.eq.sq$（定义 10.5.4）。

- 情形 R-Ref。归约是 $rf v \/ emptyset --> m \/ (m |-> v)$，其中 $m in.not "fpi"(v)$ (1)。设 $T$ 是一个任意的类型。根据定义 10.5.4，目标是证明存在一个类型变量集合 $ov(Y)$ 和一个存储类型 $M'$，使得 $ov(Y) disj ftv(T)$、$ftv(M') subset.eq ov(Y)$、$dom(M') = {m}$，并且 $"let" Gamma_0 "in" jb(rf v : T)$ 蕴涵 $exists ov(Y) . "let" Gamma_0; rf M' "in" jb(m \/ (m |-> v) : T \/ M')$。现在，我们有

  $ & "let" Gamma_0 "in" jb(rf v : T) \
    equiv & exists Y . "let" Gamma_0 "in" (rf Y <= T and jb(v : Y)) && quad (2) \
    equiv & exists Y . "let" Gamma_0; rf M' "in" (m inst T and jb(v : M'(m))) && quad (3) \
    equiv & exists Y . "let" Gamma_0; rf M' "in" jb(m \/ (m |-> v) : T \/ M') && quad (4) $

  其中 (2) 由习题 10.7.1 和 C-InEx 得出；(3) 假定 $M'$ 被定义为 $m |-> Y$，并由 (1)、C-InId 和 C-In\* 得出；(4) 由约束生成的定义得出。

- 情形 R-Deref。归约是 $!m \/ (m |-> v) --> v \/ (m |-> v)$。设 $T$ 是一个任意的类型，$M$ 是一个定义域为 ${m}$ 的存储类型。我们有

  $ & "let" Gamma_0; rf M "in" jb(!m \/ (m |-> v) : T \/ M) \
    equiv & "let" Gamma_0; rf M "in" exists Y . (rf M(m) <= rf Y and Y <= T and jb(v : M(m))) && quad (1) \
    equiv & "let" Gamma_0; rf M "in" exists Y . (M(m) = Y and Y <= T and jb(v : M(m))) && quad (2) \
    equiv & "let" Gamma_0; rf M "in" (M(m) <= T and jb(v : M(m))) && quad (3) \
    ent & "let" Gamma_0; rf M "in" (jb(v : T) and jb(v : M(m))) && quad (4) \
    equiv & "let" Gamma_0; rf M "in" jb(v \/ (m |-> v) : T \/ M) && quad (5) $

  其中 (1) 由习题 10.7.1 和 C-InId 得出；(2) 由 C-ExTrans 以及 $rf$ 是一个不变的类型构造子这一事实得出；(3) 由 C-NameEq 得出；(4) 由引理 10.4.5 和 C-Dup 得出；(5) 同样由约束生成的定义得出。

- 情形 R-Assign。归约是 $m := v \/ (m |-> v_0) --> v \/ (m |-> v)$。设 $T$ 是一个任意的类型，$M$ 是一个定义域为 ${m}$ 的存储类型。我们有

  $ & "let" Gamma_0; rf M "in" jb(m := v \/ (m |-> v_0) : T \/ M) \
    ent & "let" Gamma_0; rf M "in" jb(m := v : T) && quad (1) \
    equiv & "let" Gamma_0; rf M "in" exists Z . (rf M(m) <= rf Z and jb(v : Z) and Z <= T) && quad (2) \
    equiv & "let" Gamma_0; rf M "in" exists Z . (M(m) = Z and Z <= T and jb(v : Z)) && quad (3) \
    equiv & "let" Gamma_0; rf M "in" (M(m) <= T and jb(v : M(m))) && quad (4) \
    ent & "let" Gamma_0; rf M "in" jb(v \/ (m |-> v) : T \/ M) && quad (5) $

  其中 (1) 由约束生成的定义得出；(2) 由习题 10.7.1 和 C-InId 得出；(3) 由 $rf$ 是一个不变的类型构造子这一事实得出；(4) 由 C-NameEq 得出；(5) 的得出方式与上一情形相同。

其次，我们必须检查：如果格局 $c thin v_1 ... v_k \/ mu$（其中 $k >= 0$）是良型的，那么它要么是可归约的，要么 $c thin v_1 ... v_k$ 是一个值。我们只给出这一证明的概要；类似证明的细节见习题 10.7.2 的解答。

我们首先检查：每个良型的值，只要其类型形如 $rf T$，就是一个内存位置。这一断言依赖于类型构造子 $rf$ 是孤立的这一事实。

接下来，我们注意到，按照约束生成规则，如果格局 $c thin v_1 ... v_k \/ mu$ 是良型的，那么一个形如 $"let" Gamma_0; rf M "in" (c inst X_1 -> ... -> X_k -> T and jb(v_1 : X_1) and ... and jb(v_k : X_k))$ 的约束是可满足的。我们现在对 $c$ 分情形推理。

- 情形 $c$ 是 $rf$。如果 $k = 0$，那么该表达式是一个值；否则，它可以由 R-Ref 归约。
- 情形 $c$ 是 $!$。我们可以假定 $k >= 1$；否则该表达式是一个值。由 $Gamma_0(!)$ 的定义，上面的约束蕴涵 $"let" Gamma_0; rf M "in" exists Y . (rf Y -> Y <= X_1 -> ... -> X_k -> T and jb(v_1 : X_1))$，由 C-Arrow、引理 10.4.5 和 C-InEx，它又蕴涵 $exists Y . "let" Gamma_0; rf M "in" jb(v_1 : rf Y)$。因此，$v_1$ 是良型的，其类型形如 $rf Y$。由上面的说明，$v_1$ 必定是一个内存位置 $m$。此外，由于每个良型的格局都是封闭的，$m$ 必定是 $dom(mu)$ 的一个成员。因此，格局 $! thin v_1 ... v_k \/ mu$ 可以由 R-Deref 归约。#footnote[原书此处误作 $rf v_1 ... v_k \/ mu$，这里已径改。——译者注]
- 情形 $c$ 是 $:=$。我们可以假定 $k >= 2$，否则该表达式是一个值。与上面一样，我们检查出 $v_1$ 必定是一个内存位置，并且是 $dom(mu)$ 的一个成员。因此，该格局可以由 R-Assign 归约。

*10.8.2　解*<atapl-sol-10-8-2>　记录访问运算 $dot.c"."chevron.l ell_b chevron.r$ 可以被赋予类型方案 $forall X_b . {ell_b : X_b} -> X_b$。然而，这个类型方案并不令人满意，因为它只允许在 $ell_a$ 和 $ell_c$ 都未定义的记录中访问 $ell_b$。类型方案 $forall X_a X_b . {ell_a : X_a; ell_b : X_b} -> X_b$ 也是 $dot.c"."chevron.l ell_b chevron.r$ 的一个有效类型方案，但只允许在 $ell_a$ 有定义而 $ell_c$ 未定义的记录中访问 $ell_b$。总之，对 $dot.c"."chevron.l ell_b chevron.r$ 的令人满意的描述需要一整族类型方案，其中没有一个是主类型方案（比其他的更一般）。记录扩展 $chevron.l dot.c "with" ell_b = dot.c chevron.r$ 也出现了类似的问题。

一种可能的解决方案是为记录类型配备一个子类型关系，使得（比如说）${ell_a : T_a; ell_b : T_b}$ 和 ${ell_a : T_a; ell_b : T_b; ell_c : T_c}$ 都是 ${ell_b : T_b}$ 的子类型。那么，$forall X_b . {ell_b : X_b} -> X_b$ 就成为记录访问运算 $dot.c"."chevron.l ell_b chevron.r$ 的一个令人满意的类型方案。事实上，该运算现在适用于任何允许一个形如 ${ell_b : T_b}$ 的类型的记录，即得益于子类型，适用于任何 $ell_b$ 有定义的记录，而不管其他哪些字段有定义。

然而，这只是解决了一半，因为记录扩展仍然有问题。类型方案 $forall X_b . {ell_b : X_b} -> {ell_b : X_b}$ 是有效的，并且使记录扩展适用于任何 $ell_b$ 有定义的记录，这很好。问题在于它的返回类型：它表明在新记录中只能安全地假定 $ell_b$ 有定义。换言之，它导致了关于 $ell_b$ 之外所有字段的静态信息的丢失。解决这一精确性的严重丢失，是引入行的关键动机之一。

*10.8.5　解*<atapl-sol-10-8-5>　我们让读者验证 $X$ 必须具有 kind $star.op".""Type"$，而 $Y$ 必须具有 kind $star.op".""Row"({ell})$。所有上标都显式写出的类型是

$ X scripts(->)^"Type" Pi thin (ell^(star.op, emptyset) : int^"Type" ; (Y scripts(->)^("Row"({ell})) partial^(star.op, {ell}) X)) $#footnote[原书把 $ell$ 和 $partial$ 的上标写作 $"Row"(emptyset)$ 与 $"Row"({ell})$；按定义 10.8.3，上标中应只写标签集合，这里已径改。——译者注]

在这个例子中，由于类型构造子 $Pi$ 出现在顶层箭头的右边，可以猜出该类型必定具有 kind $star.op".""Type"$。也有不可能猜出一个类型的 kind 的情形，因为它可能具有多个 kind；例如，考虑 $partial int$。

*10.8.27　解*<atapl-sol-10-8-27>　为了一般起见，我们在有子类型的情况下进行证明，即我们不假定子类型被解释为相等。我们对子类型的解释作一些假设：类型构造子 $(ell : dot.c ; dot.c)$、$partial$ 和 $Pi$ 必须是协变的；类型构造子 $->$ 和 $Pi$ 必须是孤立的。

我们从一个预备事实开始：若 $V$ 的定义域是 ${ell_1, ..., ell_n}$，其中 $ell_1 < ... < ell_n$，那么约束 $"let" Gamma_0 "in" jb({V; v} : T)$ 等价于

$ "let" Gamma_0 "in" exists Z_1 ... Z_n Z . (and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) and Pi thin (ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= T) $

我们让读者利用约束生成规则、$Gamma_0$ 的定义、规则 C-InId 以及上述协变性假设来验证这一事实。我们注意到，由 C-Row-LL，上面的约束在标签 $ell_1, ..., ell_n$ 的置换下是不变的，因此去掉假设 $ell_1 < ... < ell_n$ 之后，上述事实仍然成立。

我们现在证明规则 R-Update、R-Access-1 和 R-Access-2 享有主体归约性（定义 10.5.4）。由于不涉及存储，目标是确立 $"let" Gamma_0 "in" jb(t : T)$ 蕴涵 $"let" Gamma_0 "in" jb(t' : T)$，其中 $t$ 是可约式，$t'$ 是归约结果。

- 情形 R-Update。我们有：

  $ & "let" Gamma_0 "in" jb({{V; v} "with" ell = v'} : T) \
    equiv & "let" Gamma_0 "in" exists X X' Y . (jb({V; v} : Pi thin (ell : X ; Y)) and jb(v' : X') and Pi thin (ell : X' ; Y) <= T) && quad (1) \
    equiv & "let" Gamma_0 "in" exists X X' Y Z_1 ... Z_n Z . (and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= Pi thin (ell : X ; Y) \
    & quad and jb(v' : X') and Pi thin (ell : X' ; Y) <= T) && quad (2) $

  其中 (1) 由习题 10.7.1 得出，(2) 由预备事实和 C-ExAnd 得出，这里 ${ell_1, ..., ell_n}$ 是 $V$ 的定义域。我们现在区分两个子情形：

  _子情形 $ell in dom(V)$。_ 不失一般性，我们可以假定 $ell$ 就是 $ell_1$。那么，由我们的协变性假设，(2) 第二行中的子约束蕴涵 $(ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= Y$，它又蕴涵 $Pi thin (ell_1 : X'; ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= Pi thin (ell : X' ; Y)$。由子类型的传递性，(2) 第二、三行中的子约束蕴涵 $Pi thin (ell_1 : X'; ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= T$。由这一说明和 C-Ex\*，(2) 蕴涵

  $ & "let" Gamma_0 "in" exists X' Z_2 ... Z_n Z . (jb(v' : X') and and.big_(i=2)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell_1 : X'; ell_2 : Z_2; ...; ell_n : Z_n; partial Z) <= T) && quad (3) $

  根据我们的预备事实，它恰好就是 $"let" Gamma_0 "in" jb({V[ell |-> v']; v} : T)$。

  _子情形 $ell in.not dom(V)$。_ 由 C-Row-DL 和 C-Row-LL，项 $(ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$ 可以替换为 $(ell : Z; ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$。因此，按照上一子情形中那样推理，我们发现 (2) 蕴涵

  $ & "let" Gamma_0 "in" exists X' Z_1 ... Z_n Z . (jb(v' : X') and and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell : X'; ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= T) && quad (4) $

  根据我们的预备事实，它恰好就是 $"let" Gamma_0 "in" jb({V[ell |-> v']; v} : T)$。#footnote[原书 (4) 中误作 $(ell_1 : X'; ...)$，这里已径改为 $(ell : X'; ...)$。——译者注]

- 情形 R-Access-1、R-Access-2。我们有：

  $ & "let" Gamma_0 "in" jb({V; v}.{ell} : T) \
    equiv & "let" Gamma_0 "in" exists X Y . (jb({V; v} : Pi thin (ell : X ; Y)) and X <= T) && quad (1) \
    equiv & "let" Gamma_0 "in" exists X Y Z_1 ... Z_n Z . (and.big_(i=1)^n jb(V(ell_i) : Z_i) and jb(v : Z) \
    & quad and Pi thin (ell_1 : Z_1; ...; ell_n : Z_n; partial Z) <= Pi thin (ell : X ; Y) \
    & quad and X <= T) && quad (2) $

  其中 (1) 由习题 10.7.1 得出，(2) 由预备事实和 C-ExAnd 得出，这里 ${ell_1, ..., ell_n}$ 是 $V$ 的定义域。我们现在区分两个子情形：

  _子情形 $ell in dom(V)$，即 (R-Access-1)。_ 不失一般性，我们可以假定 $ell$ 就是 $ell_1$。那么，由我们的协变性假设，(2) 第二行中的子约束蕴涵 $Z_1 <= X$。由子类型的传递性、引理 10.4.5 以及 C-Ex\*，我们发现 (2) 蕴涵 $"let" Gamma_0 "in" jb(V(ell) : T)$。

  _子情形 $ell in.not dom(V)$，即 (R-Access-2)。_ 由 C-Row-DL 和 C-Row-LL，项 $(ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$ 可以替换为 $(ell : Z; ell_1 : Z_1; ...; ell_n : Z_n; partial Z)$。因此，按照上一子情形中那样推理，我们发现 (2) 蕴涵 $"let" Gamma_0 "in" jb(v : T)$。

在着手证明进展性性质之前，让我们简要地检查一下：每个具有类型 $Pi thin T$ 的良型的值 $v$ 都必定是一个记录值，即必定具有 ${V; w}$ 的形式。事实上，假定 $"let" Gamma_0; rf M "in" jb(v : Pi thin T)$ 是可满足的。那么，$v$ 不可能是一个程序变量，因为良型的值必定是封闭的。此外，$v$ 不可能是一个内存位置 $m$，因为 $rf M(m) <= Pi thin T$ 是不可满足的：事实上，类型构造子 $rf$ 和 $Pi$ 是不相容的（回忆一下 $Pi$ 是孤立的）。类似地，$v$ 不可能是一个部分应用的常量或一个 λ 抽象，因为 $T' -> T'' <= Pi thin T$ 是不可满足的。因此，$v$ 必定是一个完全应用的构造子。由于语言中仅有的构造子是记录构造子 ${}_L$，$v$ 必定是一个记录值。（如果语言中有其他构造子，只要它们的返回类型与 $Pi$ 不相容，也可以把它们排除。）

我们现在必须证明：如果格局 $c thin v_1 ... v_k \/ mu$ 是良型的，那么它要么是可归约的，要么 $c thin v_1 ... v_k$ 是一个值。由良型性假设，一个形如 $"let" Gamma_0; rf M "in" jb(c thin v_1 ... v_k : T)$ 的约束是可满足的。

- 情形 $c$ 是 ${}_L$。如果 $k$ 小于或等于 $n + 1$（其中 $n$ 是 $L$ 的基数），那么 $c thin v_1 ... v_k$ 是一个值。否则，展开上面的约束，我们发现它不可能是可满足的，因为 $Pi$ 和 $->$ 是不相容的；这导致矛盾。
- 情形 $c$ 是 ${dot.c "with" ell = dot.c}$。与下一情形类似。
- 情形 $c$ 是 $dot.c"."{ell}$。如果 $k = 0$，那么 $c thin v_1 ... v_k$ 是一个值。假定 $k >= 1$。那么约束 $"let" Gamma_0; rf M "in" jb(c thin v_1 : T)$ 是可满足的。由习题 10.7.1，这蕴涵 $"let" Gamma_0; rf M "in" jb(v_1 : Pi thin (ell : X ; Y))$ 是可满足的。因此，$v_1$ 必定是一个记录值，并且该格局可以由 R-Access-1 或 R-Access-2 归约。

*10.8.33　解*<atapl-sol-10-8-33>　为了使扩展成为严格的，只需如下限制它在初始环境 $Gamma_0$ 中的绑定：

$ chevron.l dot.c "with" ell = dot.c chevron.r : forall X Y . Pi thin (ell : "abs" ; Y) -> X -> Pi thin (ell : "pre" X ; Y) $

这个新的绑定不如原来的那个一般，它要求字段 $ell$ 在输入记录中缺席。操作语义不需要修改，因为严格扩展在有定义时与自由扩展一致。

（自由）限制的操作语义的定义留给读者。它在初始环境中的绑定应当是：

$ dot.c without chevron.l ell chevron.r : forall X Y . Pi thin (ell : X ; Y) -> Pi thin (ell : "abs" ; Y) $

原则上不必猜测这个绑定：借助用完全记录对有限记录的编码（10.8.32），就能把它找出来。严格限制要求字段在输入记录中存在，可以为它指派以下类型方案：

$ dot.c without chevron.l ell chevron.r : forall X Y . Pi thin (ell : "pre" X ; Y) -> Pi thin (ell : "abs" ; Y) $

*10.8.34　解*<atapl-sol-10-8-34>　非形式的说法“在期望一个字段较少的记录的上下文中提供一个字段较多的记录”，可以理解为“向一个定义域类型为 $Pi thin (ell : "abs" ; T')$ 的函数提供一个类型为 $Pi thin (ell : "pre" T ; T')$ 的参数”，或者更一般地，理解为“编写这样一个程序，其良型性要求某个形如 $Pi thin (ell : "pre" T ; T') <= Pi thin (ell : "abs" ; T')$ 的约束是可满足的”。现在，在 $"pre" cle "abs"$ 成立的非结构子类型序中，这样的约束等价于 $ctrue$。相反，如果子类型被解释为相等，那么这样的约束等价于 $cfalse$。换言之，正是定律 $"pre" T <= "abs" equiv ctrue$ 产生了宽度子类型。

值得把它与没有行的类型系统中定义宽度子类型的方式作一比较。在这样的类型系统中，记录类型的形式为 ${ell_1 : T_1; ...; ell_n : T_n}$。让我们忽略类型 $T_1, ..., T_n$，因为它们描述的是字段的内容，而不是字段的存在与否，因此与手头的问题无关。那么，一个记录类型就是一个集合 ${ell_1, ..., ell_n}$，而宽度子类型是通过让子类型与集合包含关系（的逆）一致而得到的。另一方面，在一个利用行的类型系统中，记录类型是一个从行标签到 $"pre"$ 或 $"abs"$ 的全映射。（由于我们忽略了 $T_1, ..., T_n$，让我们暂且设想 $"pre"$ 是一个零元类型构造子。）于是上面的记录类型写作 ${ell_1 : "pre"; ...; ell_n : "pre"; partial "abs"}$。换言之，一个集合现在被编码为它的特征函数。宽度子类型是通过令 $"pre" cle "abs"$，并把这一序逐点提升到行上（这对应于我们关于行是协变的约定）而得到的。
