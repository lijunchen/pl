= 第 25 章　System F 的 ML 实现 <tapl-25>

现在扩充第 10 章的 $lambda_arrow$ 实现，加入第 23、24 章的全称类型和存在类型。由于定义该系统的规则是语法制导的（与 $lambda_arrow$ 本身一样，而不像带子类型或等价递归类型的演算），用 OCaml 实现它相当直接。对 $lambda_arrow$ 实现最有意思的扩充，是为可能含有（量词中的）变量绑定的类型设计一种表示。为此，我们沿用第 6 章引入的 *de Bruijn 索引*技术。

== 25.1　类型的无名表示 <tapl-25-1>

首先扩充类型的语法，加入类型变量、全称量词和存在量词。

```ocaml
type ty =
    TyVar of int * int
  | TyArr of ty * ty
  | TyAll of string * ty
  | TySome of string * ty
```

这里的约定与 §7.1 表示项时完全相同。类型变量由两个整数组成：第一个给出变量到其绑定子的距离；第二个记录预期的上下文总长度，用作一致性检查。量词还标注有一个字符串，表示所绑定的变量名，供打印函数作提示。

接下来扩充上下文，使其除项变量外还能保存类型变量的绑定——只需为 `binding` 类型新增一个构造子：

```ocaml
type binding =
    NameBind
  | VarBind of ty
  | TyVarBind
```

与先前的实现一样，`NameBind` 绑定仅由语法分析和打印函数使用。`VarBind` 构造子仍携带一个类型。新构造子 `TyVarBind` 不携带额外数据，因为与项变量不同，本系统不为类型变量附加任何假设。如果系统具有有界量化（第 26 章）或 higher-order kind（第 29 章），就需要为每个 `TyVarBind` 附上适当的标注。

== 25.2　类型的移位与代换 <tapl-25-2>

既然类型中现在含有变量，我们就需要为类型定义移位和代换函数。

*25.2.1　习题〔★〕*　仿照定义 6.2.1 中的项移位函数，写出类似函数的数学定义，用以对类型中的变量作移位。□

§7.2 将项的移位与代换写成了两个独立函数，同时也提到本书配套网站上的实现其实是用一个通用的“映射”函数来完成这两项任务。对类型的移位与代换，同样可以借助类似的映射函数来定义。下面我们就来看看这些映射函数。

基本观察是，除变量外，移位与代换对所有构造子的行为完全一致；只要把它们处理变量的方式抽象出来，两者就合二为一了。例如，将习题 25.2.1 的解答机械地转写为 OCaml，便得到下面这个专用于类型的移位函数：

```ocaml
let typeShiftAbove d c tyT =
  let rec walk c tyT = match tyT with
      TyVar(x,n) -> if x>=c then TyVar(x+d,n+d) else TyVar(x,n+d)
    | TyArr(tyT1,tyT2) -> TyArr(walk c tyT1,walk c tyT2)
    | TyAll(tyX,tyT2) -> TyAll(tyX,walk (c+1) tyT2)
    | TySome(tyX,tyT2) -> TySome(tyX,walk (c+1) tyT2)
  in walk c tyT
```

该函数的参数包括：自由变量的移位量 `d`、截断值 `c`（小于该值的索引*不*作移位，以免误移由类型内部量词绑定的变量），以及待移位的类型 `tyT`。现在把 `typeShiftAbove` 中的 `TyVar` 分支抽象为一个新参数 `onvar`，并去掉仅在 `TyVar` 分支中出现的参数 `d`，就得到通用的映射函数：

```ocaml
let tymap onvar c tyT =
  let rec walk c tyT = match tyT with
      TyArr(tyT1,tyT2) -> TyArr(walk c tyT1,walk c tyT2)
    | TyVar(x,n) -> onvar c x n
    | TyAll(tyX,tyT2) -> TyAll(tyX,walk (c+1) tyT2)
    | TySome(tyX,tyT2) -> TySome(tyX,walk (c+1) tyT2)
  in walk c tyT
```

将 `TyVar` 分支（写成对 `c`、`x`、`n` 的抽象函数）作为参数传入，即可恢复移位函数：

```ocaml
let typeShiftAbove d c tyT =
  tymap
    (fun c x n -> if x>=c then TyVar(x+d,n+d) else TyVar(x,n+d))
    c tyT
```

为方便起见，还可为 `typeShiftAbove` 定义一个专门版本，供初始截断值为 0 时使用：

```ocaml
let typeShift d tyT = typeShiftAbove d 0 tyT
```

通过实例化 `tymap`，也能实现类型代换操作——即在类型 `tyT` 中以类型 `tyS` 代换编号为 `j` 的类型变量：#footnote[译注：原书此处以 `j` 作为 `tymap` 的初始截断值，并在 `onvar` 中以同名参数 `j` 接收当前截断值。每穿过 $d$ 层绑定子，该参数变为 $j + d$，于是 `typeShift j tyS` 实际将 `tyS` 移位 $j + d$ 而非 $d$，即计算出的是 $[j |-> scripts(class("normal", ↑))^j ("tyS")] "tyT"$ 而非 $[j |-> "tyS"] "tyT"$，因而在 $j != 0$ 时结果有误（不仅索引偏大，上下文长度字段也会出错）。本章代码能正常运行，仅因为 `typeSubstTop` 始终以 $j = 0$ 调用它（且 §25.3 的 `tytermSubst` 在 $j = 0$ 时恰好借用了这一额外移位）。对一般 $j$ 正确的写法应以 `0` 为初始截断值，将 `onvar` 改为 `(fun c x n -> if x=j+c then (typeShift c tyS) else (TyVar(x,n)))`（同时须相应修改 `tytermSubst`）。]

```ocaml
let typeSubst tyS j tyT =
  tymap
    (fun j x n -> if x=j then (typeShift j tyS) else (TyVar(x,n)))
    j tyT
```

在类型检查和求值过程中执行类型代换时，我们总是代换第 0 号（最外层）变量，并对结果作移位以消去该变量。辅助函数 `typeSubstTop` 负责完成这一操作：

```ocaml
let typeSubstTop tyS tyT =
  typeShift (-1) (typeSubst (typeShift 1 tyS) 0 tyT)
```

== 25.3　项 <tapl-25-3>

在项的层次上，要做的工作与之类似。先给第 10 章的 `term` 数据类型添上全称类型与存在类型的引入形式和消去形式。

```ocaml
type term =
    TmVar of info * int * int
  | TmAbs of info * string * ty * term
  | TmApp of info * term * term
  | TmTAbs of info * string * term
  | TmTApp of info * term * ty
  | TmPack of info * ty * term * ty
  | TmUnpack of info * string * string * term * term
```

项的移位与代换的定义和第 10 章相似，不过这里我们仿照上一节对类型的做法，用一个通用的映射函数来定义它们。该映射函数如下：

```ocaml
let tmmap onvar ontype c t =
  let rec walk c t = match t with
      TmVar(fi,x,n) -> onvar fi c x n
    | TmAbs(fi,x,tyT1,t2) -> TmAbs(fi,x,ontype c tyT1,walk (c+1) t2)
    | TmApp(fi,t1,t2) -> TmApp(fi,walk c t1,walk c t2)
    | TmTAbs(fi,tyX,t2) -> TmTAbs(fi,tyX,walk (c+1) t2)
    | TmTApp(fi,t1,tyT2) -> TmTApp(fi,walk c t1,ontype c tyT2)
    | TmPack(fi,tyT1,t2,tyT3) ->
        TmPack(fi,ontype c tyT1,walk c t2,ontype c tyT3)
    | TmUnpack(fi,tyX,x,t1,t2) ->
        TmUnpack(fi,tyX,x,walk c t1,walk (c+2) t2)
  in walk c t
```

注意 `tmmap` 接受*四个*参数，比 `tymap` 多一个。原因在于项中可能含有两类变量：项变量，以及嵌在项的类型标注中的类型变量。因此，以移位为例，可能需要真正动手处理的“叶子”有两类：项变量和类型。遇到带类型标注的项构造子（如 `TmAbs`）时，`ontype` 参数告诉项映射函数应如何处理标注。若语言规模更大，还会有若干个这样的分支。

给 `tmmap` 传入适当的参数，就能定义项的移位：

```ocaml
let termShiftAbove d c t =
  tmmap
    (fun fi c x n -> if x>=c then TmVar(fi,x+d,n+d)
                             else TmVar(fi,x,n+d))
    (typeShiftAbove d)
    c t

let termShift d t = termShiftAbove d 0 t
```

处理项变量时，与 `typeShiftAbove` 一样，先检查截断值再构造新变量；遇到类型，则调用上一节定义的类型移位函数。

把一个项代入另一个项的函数也相仿：#footnote[译注：此处与上节 `typeSubst` 存在同样的缺陷：以 `j` 作为 `tmmap` 的初始截断值，会在深度 $d$ 处将 `s` 移位 $j + d$ 而非 $d$，使 `termSubst j s t` 实际计算 $[j |-> scripts(class("normal", ↑))^j (s)] t$，在 $j != 0$ 时与定义 6.2.4 及 §7.2 的 `termSubst` 不符。这里能够正常工作，仅因为 `termSubstTop` 始终以 $j = 0$ 调用它。对一般 $j$ 正确的写法应以 `0` 为初始截断值，并将 `onvar` 改为 `(fun fi c x n -> if x=j+c then termShift c s else TmVar(fi,x,n))`（与 §7.2 对应）。]

```ocaml
let termSubst j s t =
  tmmap
    (fun fi j x n -> if x=j then termShift j s else TmVar(fi,x,n))
    (fun j tyT -> tyT)
    j t
```

注意，`termSubst` 不会改变类型标注（类型中不可能含有项变量，因此项代换绝不会影响类型）。

我们还需要一个把*类型*代入*项*的函数——例如，类型应用的求值规则就会用到它：

$ (lambda X. t_(12)) thin [T_2] --> [X |-> T_2] t_(12) quad ("E-TappTabs") $

该函数同样可以借助项映射函数来定义：#footnote[译注：此处继承了 `typeSubst` 在 $j != 0$ 时的过度移位缺陷，同样仅在通过 `tytermSubstTop` 以 $j = 0$ 调用时才正确——此时 `tmmap` 从 `0` 开始计数，穿过 $d$ 个绑定后传入 `typeSubst tyS d tyT`，恰好借用 `typeSubst` 多移 $d$ 位的行为补上了 `tyS` 穿越项内绑定所需的移位；一旦 $j != 0$，结果即会多移 $j$ 位。若采用上文修正后的通用 `typeSubst`，`tytermSubst` 应以 `0` 为初始截断值，并将 `ontype` 改为 `(fun c tyT -> typeSubst (typeShift c tyS) (j+c) tyT)`。另外，`tytermSubst` 并不递归调用自身，原代码中的 `rec` 关键字是多余的。]

```ocaml
let rec tytermSubst tyS j t =
  tmmap (fun fi c x n -> TmVar(fi,x,n))
        (fun j tyT -> typeSubst tyS j tyT) j t
```

这一次，传给 `tmmap` 处理项变量的函数是恒等函数（仅仅重新构造出原来的项变量）；遇到类型标注时，则对其执行一次类型层次的代换。

最后，与类型的情形一样，我们定义几个辅助函数，把基本的项代换与类型代换函数封装起来，供 `eval` 和 `typeof` 使用：

```ocaml
let termSubstTop s t =
  termShift (-1) (termSubst 0 (termShift 1 s) t)
let tytermSubstTop tyS t =
  termShift (-1) (tytermSubst (typeShift 1 tyS) 0 t)
```

== 25.4　求值 <tapl-25-4>

对 `eval` 函数的扩充，直接转写图 23-1 和图 24-1 引入的求值规则即可；繁重的工作已由上一节定义的项代换与类型代换函数承担。

```ocaml
let rec eval1 ctx t = match t with
    ...
  | TmTApp(fi,TmTAbs(_,x,t11),tyT2) ->
      tytermSubstTop tyT2 t11
  | TmTApp(fi,t1,tyT2) ->
      let t1' = eval1 ctx t1 in
      TmTApp(fi, t1', tyT2)
  | TmUnpack(fi,_,_,TmPack(_,tyT11,v12,_),t2) when isval ctx v12 ->
      tytermSubstTop tyT11 (termSubstTop (termShift 1 v12) t2)
  | TmUnpack(fi,tyX,x,t1,t2) ->
      let t1' = eval1 ctx t1 in
      TmUnpack(fi,tyX,x,t1',t2)
  | TmPack(fi,tyT1,t2,tyT3) ->
      let t2' = eval1 ctx t2 in
      TmPack(fi,tyT1,t2',tyT3)
    ...
```

*25.4.1　习题〔★〕*　第一个 `TmUnpack` 分支为什么需要 `termShift`？□

== 25.5　定型 <tapl-25-5>

`typeof` 函数的新增分支同样直接来自类型抽象、类型应用以及存在包打包与打开的定型规则。下面给出 `typeof` 的完整定义，以便将新的 `TmTAbs`、`TmTApp` 分支与原有的普通抽象和应用分支加以对照。#footnote[译注：代码中比较类型的两处 `(=)` 应理解为忽略绑定变量名的类型相等。若直接使用 OCaml 的结构相等，它也会比较 `TyAll` 和 `TySome` 中供打印使用的名字，从而把仅在这些名字上有差别的两个类型判为不同。]

```ocaml
let rec typeof ctx t =
  match t with
      TmVar(fi,i,_) -> getTypeFromContext fi ctx i
    | TmAbs(fi,x,tyT1,t2) ->
        let ctx' = addbinding ctx x (VarBind(tyT1)) in
        let tyT2 = typeof ctx' t2 in
        TyArr(tyT1, typeShift (-1) tyT2)
    | TmApp(fi,t1,t2) ->
        let tyT1 = typeof ctx t1 in
        let tyT2 = typeof ctx t2 in
        (match tyT1 with
             TyArr(tyT11,tyT12) ->
               if (=) tyT2 tyT11 then tyT12
               else error fi "parameter type mismatch"
           | _ -> error fi "arrow type expected")
    | TmTAbs(fi,tyX,t2) ->
        let ctx = addbinding ctx tyX TyVarBind in
        let tyT2 = typeof ctx t2 in
        TyAll(tyX,tyT2)
    | TmTApp(fi,t1,tyT2) ->
        let tyT1 = typeof ctx t1 in
        (match tyT1 with
             TyAll(_,tyT12) -> typeSubstTop tyT2 tyT12
           | _ -> error fi "universal type expected")
    | TmPack(fi,tyT1,t2,tyT) ->
        (match tyT with
             TySome(tyY,tyT2) ->
               let tyU = typeof ctx t2 in
               let tyU' = typeSubstTop tyT1 tyT2 in
               if (=) tyU tyU' then tyT
               else error fi "doesn't match declared type"
           | _ -> error fi "existential type expected")
    | TmUnpack(fi,tyX,x,t1,t2) ->
        let tyT1 = typeof ctx t1 in
        (match tyT1 with
             TySome(tyY,tyT11) ->
               let ctx' = addbinding ctx tyX TyVarBind in
               let ctx'' = addbinding ctx' x (VarBind tyT11) in
               let tyT2 = typeof ctx'' t2 in
               typeShift (-2) tyT2
           | _ -> error fi "existential type expected")
```

最有意思的新分支是 `TmUnpack`，其处理步骤如下：

+ 检查子表达式 $t_1$，确保它具有存在类型 ${exists X, T_(11)}$。
+ 在上下文 $Gamma$ 中加入类型变量绑定 $X$ 和项变量绑定 $x : T_(11)$，检查 $t_2$ 具有某个类型 $T_2$。
+ 将 $T_2$ 中自由变量的索引*向下*移两位，使其相对于原来的 $Gamma$ 仍有意义。
+ 把所得类型作为整个 `let...in...` 表达式的类型返回。

显然，若 $X$ 在 $T_2$ 中自由出现，第 3 步的移位就会试图移除一个仍在使用的绑定，从而产生无意义的结果；此时类型检查必须失败。为此，我们重新定义 `typeShiftAbove`，使其在移动自由变量索引时检查新索引是否仍大于等于截断值 `c`，一旦违规便直接报错，而不返回无意义的类型。#footnote[译注：原书检查 `x+d<0`。进入内层量词后，截断值 `c` 会增加；若新索引满足 $0 <= x + d < c$，变量虽未取得负索引，却会被内层量词捕获。例如，若下面解包表达式的主体改为 `λY.x`，就会把 `∀Y.X` 错认作 `∀Y.Y`。这里只要检查 `x+d<c`，便能同时识别这两种情形。原书正文也只说移位会“产生含负索引自由变量的无意义类型”，译文的叙述随代码相应改写。]

```ocaml
let typeShiftAbove d c tyT =
  tymap
    (fun c x n ->
       if x < c then TyVar(x,n+d)
       else if x+d < c then err "Scoping error!"
       else TyVar(x+d,n+d))
    c tyT
```

如此一来，只要为存在消去表达式 `let {X,x}=t₁ in t₂` 的主体 $t_2$ 算出的类型含有被绑定的类型变量 $X$，这项检查就会报告作用域错误。

```
let {X,x}=({*Nat,0} as {∃X,X}) in x;
▶ Error: Scoping error!
```
