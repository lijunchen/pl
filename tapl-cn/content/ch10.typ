= 第 10 章　简单类型的 ML 实现 <tapl-10>

将 $lambda_arrow$ 具体实现为 ML 程序，思路与第 7 章实现无类型 λ 演算一脉相承。主要新增一个函数 `typeof`，用于计算给定项在给定上下文中的类型。不过在介绍它之前，先要准备一些操作上下文的底层机制。#footnote[本章介绍的实现对应带布尔值（图 8-1）的简单类型 λ 演算（图 9-1）。代码见网上代码库中的 `simplebool` 实现。]

== 10.1　上下文 <tapl-10-1>

回顾第 7 章（原书第 85 页），上下文就是一个由“变量名–绑定”序对构成的列表：
```ocaml
type context = (string * binding) list
```
在第 7 章，上下文只用于在语法分析和打印时相互转换项的有名与无名形式。为此只需知道变量名，因此将 `binding` 定义为仅含单一构造子、不携带任何信息的平凡数据类型：
```ocaml
type binding = NameBind
```
实现类型检查器时，还需用上下文携带关于变量的类型假设。为此给 `binding` 类型添加一个新构造子 `VarBind`：
```ocaml
type binding =
    NameBind
  | VarBind of ty
```
每个 `VarBind` 构造子都携带对应变量的类型假设。添加 `VarBind` 后仍保留原有的 `NameBind`，以方便不关心类型假设的打印和语法分析函数。（另一种实现策略是定义两个完全不同的上下文类型，一个用于语法分析和打印，另一个用于类型检查。）

`typeof` 用 `addbinding` 给上下文 `ctx` 扩充新变量绑定 `(x,bind)`。由于上下文表示为列表，`addbinding` 基本上就是 cons 操作：
```ocaml
let addbinding ctx x bind = (x,bind)::ctx
```
反过来，用函数 `getTypeFromContext` 从上下文 `ctx` 中提取与特定变量 `i` 关联的类型假设（若 `i` 越界，则利用文件信息 `fi` 打印错误消息）：
```ocaml
let getTypeFromContext fi ctx i =
  match getbinding fi ctx i with
      VarBind(tyT) -> tyT
    | _ -> error fi
             ("getTypeFromContext: Wrong kind of binding for variable "
              ^ (index2name fi ctx i))
```
这次模式匹配也起到一定的内部一致性检查作用：正常情况下，调用 `getTypeFromContext` 时所传上下文的第 `i` 个绑定应当确实是 `VarBind`。但在后续章节中，我们还会引入其他形式的绑定（尤其是类型变量的绑定），届时可能会误将种类不符的变量传给 `getTypeFromContext`。这种情形下，它调用底层的 `error` 函数打印错误消息，并传入一个 `info` 以便报告出错的文件位置：
```ocaml
val error : info -> string -> 'a
```
`error` 的结果类型是类型变量 `'a`，可实例化为任意 ML 类型（这是合理的，因为它本来就绝不会返回——打印完错误消息便终止整个程序）。在此处需要假定 `error` 的结果是 `ty`，因为 `match` 的另一分支返回的就是这个类型。

注意，查找类型假设是按索引进行的，因为项在内部用无名形式表示，变量表示为数字索引。`getbinding` 函数只需在给定上下文中查出第 `i` 个绑定：
```ocaml
val getbinding : info -> context -> int -> binding
```
其定义见本书网站上的 `simplebool` 实现。

== 10.2　项与类型 <tapl-10-2>

类型的语法可以直接由图 8-1 和图 9-1 的抽象语法转写为 ML 数据类型：
```ocaml
type ty =
    TyBool
  | TyArr of ty * ty
```
项的表示与无类型 λ 演算所用的（原书第 84 页）相同，只在 `TmAbs` 分支加上类型标注，并添入布尔构造子：
```ocaml
type term =
    TmTrue of info
  | TmFalse of info
  | TmIf of info * term * term * term
  | TmVar of info * int * int
  | TmAbs of info * string * ty * term
  | TmApp of info * term * term
```

== 10.3　类型检查 <tapl-10-3>

类型检查函数 `typeof` 可视作 $lambda_arrow$ 定型规则（图 8-1 和图 9-1）的直接翻译，或者更准确地说，是反演引理（9.3.1）的直接转写。后一种看法更为准确，因为正是反演引理针对每种语法形式，精确地指明了该形式的项要成为良类型项必须满足哪些条件。定型规则告诉我们，特定形式的项在特定条件下是良类型的；但单看某一条定型规则，绝不能断定某个项不是良类型的，因为总有可能存在另一条规则能给它定型。（眼下这似乎只是无关实质的措辞之别，因为反演引理如此直接地源于定型规则；然而在后文那些证明反演引理比在 $lambda_arrow$ 中更费周章的系统里，这一区别就变得至关重要。）
```ocaml
let rec typeof ctx t =
  match t with
      TmTrue(fi) ->
        TyBool
    | TmFalse(fi) ->
        TyBool
    | TmIf(fi,t1,t2,t3) ->
        if (=) (typeof ctx t1) TyBool then
          let tyT2 = typeof ctx t2 in
          if (=) tyT2 (typeof ctx t3) then tyT2
          else error fi "arms of conditional have different types"
        else error fi "guard of conditional not a boolean"
    | TmVar(fi,i,_) -> getTypeFromContext fi ctx i
    | TmAbs(fi,x,tyT1,t2) ->
        let ctx' = addbinding ctx x (VarBind(tyT1)) in
        let tyT2 = typeof ctx' t2 in
        TyArr(tyT1, tyT2)
    | TmApp(fi,t1,t2) ->
        let tyT1 = typeof ctx t1 in
        let tyT2 = typeof ctx t2 in
        (match tyT1 with
             TyArr(tyT11,tyT12) ->
               if (=) tyT2 tyT11 then tyT12
               else error fi "parameter type mismatch"
           | _ -> error fi "arrow type expected")
```
关于 OCaml 语言，这里有两处细节值得一提。首先，相等运算符 `=` 写在括号中，是因为我们把它放在了前缀位置而非惯常的中缀位置；这便于与后面各版 `typeof` 对照，届时比较类型的操作会比简单的相等更为精细。其次，对于复合值，OCaml 的相等运算符计算的是结构相等而非指针相等。也就是说，取相同的位置标注 `fi` 时，表达式#footnote[译注：原书在这个简例中省去了 `TmApp` 的位置参数，此处依照本章的数据类型定义补上。]
```ocaml
let t = TmApp(fi,t1,t2) in
let t' = TmApp(fi,t1,t2) in
(=) t t'
```
一定求值为 `true`，尽管绑定给 `t` 和 `t'` 的两个 `TmApp` 实例是在不同时间分配的，存放在内存的不同地址。
