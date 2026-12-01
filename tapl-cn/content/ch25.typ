= 第 25 章　系统 F 的 ML 实现 <tapl-25>

现在扩充第 10 章简单类型 λ 演算的实现，加入第 23、24 章的全称类型和存在类型。与简单类型演算一样，这个系统的规则也是语法制导的，因而很容易用 OCaml 实现。带有子类型或 equi-recursive 类型的演算则没有这种便利。最有意思的扩充是怎样表示可能含有绑定变量的类型（量词会引入绑定）。为此我们采用第 6 章介绍的 de Bruijn index。

== 25.1　类型的无名表示 <tapl-25-1>

首先扩充类型的语法，加入类型变量、全称量词和存在量词。

```
type ty =
      TyVar of int * int
   | TyArr of ty * ty
   | TyAll of string * ty
   | TySome of string * ty
```

这里的约定与第 7.1 节表示项时完全相同。类型变量由两个整数构成，第一个给出变量与绑定处的距离，第二个记录预期的上下文总长度，用于检查下标是否与上下文一致。每个量词还标上一个字符串形式的变量名，作为打印函数的提示。

然后扩充上下文，使其除了项变量之外，还能保存类型变量的绑定。只需为 binding 类型新增一个构造子。

```
type binding =
      NameBind
   | VarBind of ty
   | TyVarBind
```

与以前的实现一样，NameBind 只用于语法分析和打印。VarBind 仍携带一个类型。新构造子 TyVarBind 不携带额外数据，因为与项变量不同，此系统不为类型变量附加任何假设。如果系统具有有界量化（第 26 章）或 higher-order kind（第 29 章），就需要为每个 TyVarBind 附上适当的标注。

== 25.2　类型的移位与 type substitution <tapl-25-2>

现在类型含有变量了，也就需要为类型定义移位和 type substitution。

*25.2.1　习题（★）*　仿照定义 6.2.1（原书第 79 页）中的项移位函数，写出类似函数的数学定义，用来移动类型中的变量下标。

第 7.2 节把项的移位和替换写成了两个独立函数，当时提到本书网站上的实现实际上用同一个通用的“映射”函数完成两项任务。在类型上也可用类似的映射函数定义这两个操作。现在就来看这些映射函数。

基本观察是，除了变量，移位与替换对所有构造子的处理完全一样。只要将它们对变量的处理抽象出来，两者就相同了。例如，将习题 25.2.1 的解答机械地转写成 OCaml，就得到下面这个专用于类型的移位函数。

```
let typeShiftAbove d c tyT =
    let rec walk c tyT = match tyT with
          TyVar(x,n) -> if x>=c then TyVar(x+d,n+d) else TyVar(x,n+d)
       | TyArr(tyT1,tyT2) -> TyArr(walk c tyT1,walk c tyT2)
       | TyAll(tyX,tyT2) -> TyAll(tyX,walk (c+1) tyT2)
       | TySome(tyX,tyT2) -> TySome(tyX,walk (c+1) tyT2)
    in walk c tyT
```

实参 d 是自由变量的移位量，c 是 cutoff，小于它的下标不移位（从而避免移动由类型内部的量词绑定的变量），tyT 是待移位的类型。现在把 typeShiftAbove 的 TyVar 分支抽象为一个新参数 onvar，并去掉只在这个分支出现的参数 d，就得到通用的映射函数。

```
let tymap onvar c tyT =
   let rec walk c tyT = match tyT with
      TyArr(tyT1,tyT2) -> TyArr(walk c tyT1,walk c tyT2)
   | TyVar(x,n) -> onvar c x n
   | TyAll(tyX,tyT2) -> TyAll(tyX,walk (c+1) tyT2)
   | TySome(tyX,tyT2) -> TySome(tyX,walk (c+1) tyT2)
   in walk c tyT
```

将 TyVar 分支（对 c、x、n 作抽象）作为参数传入，就能恢复移位函数。

```
let typeShiftAbove d c tyT =
   tymap
      (fun c x n -> if x>=c then TyVar(x+d,n+d) else TyVar(x,n+d))
      c tyT
```

为方便起见，还可定义初始 cutoff 为 0 的专门版本。

```
let typeShift d tyT = typeShiftAbove d 0 tyT
```

通过实例化 tymap 也可实现 type substitution，即在类型 tyT 中用类型 tyS 替换编号为 j 的类型变量。

```
let typeSubst tyS j tyT =
   tymap
      (fun j x n -> if x=j then (typeShift j tyS) else (TyVar(x,n)))
      j tyT
```

在类型检查和求值过程中执行 type substitution 时，要替换的是当前打开的绑定所对应的变量。在绑定体的入口处，它的下标为 0。替换之后还要对结果作移位，以消去这个绑定。辅助函数 typeSubstTop 先把代入的类型移入绑定处，再执行替换，最后将结果移回原上下文。

```
let typeSubstTop tyS tyT =
   typeShift (-1) (typeSubst (typeShift 1 tyS) 0 tyT)
```

== 25.3　项 <tapl-25-3>

项层次要做的工作类似。先给第 10 章的项数据类型加上全称类型和存在类型的引入形式、消去形式。

```
type term =
      TmVar of info * int * int
   | TmAbs of info * string * ty * term
   | TmApp of info * term * term
   | TmTAbs of info * string * term
   | TmTApp of info * term * ty
   | TmPack of info * ty * term * ty
   | TmUnpack of info * string * string * term * term
```

项的移位与替换的定义和第 10 章相似，不过这次把它们写成上一节那样，共用一个通用的映射函数。映射函数如下。

```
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

注意 tmmap 有四个参数，比 tymap 多一个。原因在于项中可能含有两类变量：项变量，以及嵌在项的类型标注中的类型变量。因此，以移位为例，真正需要处理的“叶子”有两类，即项变量和类型。遇到带类型标注的项构造子，如 TmAbs 时，ontype 参数告诉映射函数如何处理标注。若语言规模更大，还会有若干这样的分支。

给 tmmap 传入适当的参数，就能定义项的移位。

```
let termShiftAbove d c t =
   tmmap
      (fun fi c x n -> if x>=c then TmVar(fi,x+d,n+d)
                                 else TmVar(fi,x,n+d))
      (typeShiftAbove d)
      c t
let termShift d t = termShiftAbove d 0 t
```

处理项变量时，和 typeShiftAbove 一样，先将下标与 cutoff 比较，再构造移位后的变量。遇到类型标注则直接调用上一节的类型移位函数。

把一个项代入另一个项的函数也相似。

```
let termSubst j s t =
   tmmap
      (fun fi j x n -> if x=j then termShift j s else TmVar(fi,x,n))
      (fun j tyT -> tyT)
      j t
```

注意，termSubst 不改变类型标注。类型里不可能含有项变量，因此项替换永远不会影响类型。

我们还需要一个把类型代入项的函数，例如类型应用的求值规则 `(λX.t₁₂)[T₂] ⟶ [X ↦ T₂]t₁₂`（E-TappTabs）就会用到它。此函数也可借助项上的映射函数来定义。

```
let rec tytermSubst tyS j t =
   tmmap (fun fi c x n -> TmVar(fi,x,n))
             (fun j tyT -> typeSubst tyS j tyT) j t
```

这次传给 tmmap 以处理项变量的函数是恒等函数，只将原来的项变量重新构造出来。遇到类型标注时，则对标注作一次 type substitution。

最后，与类型的情形一样，定义几个便利函数，把基本替换操作封装起来，供 eval 和 typeof 使用。

```
let termSubstTop s t =
   termShift (-1) (termSubst 0 (termShift 1 s) t)
let tytermSubstTop tyS t =
   termShift (-1) (tytermSubst (typeShift 1 tyS) 0 t)
```

== 25.4　求值 <tapl-25-4>

eval 的扩充直接转写图 23-1 和图 24-1 引入的求值规则即可。繁重的工作已经由上一节定义的替换函数承担。

```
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

*25.4.1　习题（★）*　第一个 TmUnpack 分支为什么需要 termShift？

== 25.5　定型 <tapl-25-5>

typeof 的新增分支也直接来自类型抽象、类型应用以及存在包打包和打开的定型规则。以下给出 typeof 的完整定义，以便将新分支 TmTAbs、TmTApp 与原有的普通抽象和应用分支相比较。#footnote[译注：代码中比较类型的两处 `(=)` 应理解为忽略绑定变量名的类型相等。若直接用 OCaml 的结构相等，它也会比较 `TyAll` 和 `TySome` 中供打印使用的名字，从而把仅在这些名字上有差别的两个类型判为不同。]

```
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

最值得留意的是 TmUnpack 分支，处理步骤如下。

+ 检查子表达式 t₁，确保它具有存在类型 `{∃X,T₁₁}`。
+ 在上下文 Γ 中加入类型变量绑定 X 和项变量绑定 x:T₁₁，检查 t₂ 具有某个类型 T₂。
+ 将 T₂ 中自由变量的下标向下移动两位，使其相对于原来的 Γ 仍有意义。
+ 把所得类型作为整个 let 表达式的类型返回。

若 X 在 T₂ 中自由出现，第 3 步就试图移除一个仍在使用的绑定。此时应报告作用域错误。做法是修改 typeShiftAbove，在移动自由变量下标时，检查新下标是否仍大于等于 cutoff c。#footnote[译注：原书检查 `x+d<0`。进入内层量词后，cutoff c 会增加。若新下标满足 `0 ≤ x+d < c`，变量虽未取得负下标，却会被内层量词捕获。例如，若下面解包表达式的主体改为 `λY.x`，就会将 `∀Y.X` 错认作 `∀Y.Y`。这里只要检查 `x+d<c`，便能同时识别这两种情形。]

```
let typeShiftAbove d c tyT =
   tymap
      (fun c x n ->
         if x < c then TyVar(x,n+d)
         else if x+d < c then err "Scoping error!"
         else TyVar(x+d,n+d))
      c tyT
```

这样，只要为存在消去表达式 `let {X,x}=t₁ in t₂` 的主体 t₂ 算出的类型含有被绑定的类型变量 X，就会报作用域错误。

```
let {X,x}=({*Nat,0} as {∃X,X}) in x;
▶ 错误：超出作用域！
```
