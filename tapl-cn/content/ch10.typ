= 第 10 章　简单类型的 ML 实现 <tapl-10>

将 $lambda_arrow$ 实现为 ML 程序，思路与第 7 章实现无类型 λ 演算时相同。主要增加一个函数 `typeof`，计算给定项在给定上下文中的类型。不过在讨论它之前，先需要一些操作上下文的底层工具。#footnote[本章的实现对应带布尔值（图 8-1）的简单类型 λ 演算（图 9-1）。代码见网上代码库中的 `simplebool` 实现。]

== 10.1　上下文 <tapl-10-1>

回顾第 7 章（原书第 85 页），上下文是一个列表，每一项都由变量名和相应的绑定组成。
```ocaml
type context = (string * binding) list
```
在第 7 章，上下文只用于在语法分析和打印时相互转换项的有名、无名形式。为此只需知道变量的名字，`binding` 类型定义为只有一个构造子、不携带任何信息的平凡数据类型。
```ocaml
type binding = NameBind
```
实现类型检查器时，还需用上下文携带关于变量的类型假设。为此给 `binding` 类型添加一个新构造子 `VarBind`。
```ocaml
type binding =
    NameBind
  | VarBind of ty
```
每个 `VarBind` 构造子都携带对应变量的类型假设。添加 `VarBind` 后仍保留原有的 `NameBind`，以方便不关心类型假设的打印和语法分析函数。（另一种实现策略是定义两个完全不同的上下文类型，一个用于语法分析和打印，另一个用于类型检查。）

`typeof` 用 `addbinding` 给上下文 `ctx` 扩充新变量绑定 `(x,bind)`。由于上下文表示为列表，`addbinding` 基本上就是 cons 操作。
```ocaml
let addbinding ctx x bind = (x,bind)::ctx
```
反过来，用函数 `getTypeFromContext` 从 `ctx` 提取变量 `i` 的类型假设（若 `i` 越界，利用文件信息 `fi` 打印错误消息）。
```ocaml
let getTypeFromContext fi ctx i =
  match getbinding fi ctx i with
      VarBind(tyT) -> tyT
    | _ -> error fi
             ("getTypeFromContext: Wrong kind of binding for variable "
              ^ (index2name fi ctx i))
```
这次模式匹配也检查了实现的内部一致性。正常情况下，传给 `getTypeFromContext` 的上下文，其第 `i` 个绑定一定是 `VarBind`。后面还会引入其他形式的绑定，特别是类型变量的绑定。届时若把这类变量传给它，就会查到种类不符的绑定。这种情形下，使用底层的 `error` 函数打印消息，并把 `info` 传给它，以便报告错误发生的文件位置。
```ocaml
val error : info -> string -> 'a
```
`error` 的结果类型是类型变量 `'a`，可实例化为任意 ML 类型。这是合理的，因为它打印完错误消息便终止整个程序，调用处不会得到返回值。在此处需要把 `error` 的结果看作 `ty`，因为 `match` 的另一分支返回的是这种类型。

注意，查找类型假设是按索引进行的，因为项在内部用无名形式表示，变量表示为数字索引。`getbinding` 函数只需在给定上下文查出第 `i` 个绑定。
```ocaml
val getbinding : info -> context -> int -> binding
```
其定义见书籍网站上的 `simplebool` 实现。

== 10.2　项与类型 <tapl-10-2>

从图 8-1 和图 9-1 的抽象语法可以直接把类型的语法转写为 ML 数据类型。
```ocaml
type ty =
    TyBool
  | TyArr of ty * ty
```
项的表示与无类型 λ 演算所用的（原书第 84 页）相同，只在 `TmAbs` 分支加上类型标注，并列入布尔构造。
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

类型检查函数 `typeof` 可以直接从 $lambda_arrow$ 的类型规则（图 8-1 和图 9-1）写出。更确切地说，它实现的是反演引理（9.3.1）。引理对每种语法形式都指出了该形式的项要成为良类型项必须满足的条件。类型规则告诉我们，特定形式的项在特定条件下是良类型项。但单看某一条类型规则，决不能断定某个项不是良类型项，因为总可能有另一条规则可以给它赋型。（眼下这似乎只是措辞上的差别，因为反演引理直接从类型规则得出。而对以后的系统，证明反演引理要比在 $lambda_arrow$ 中做更多工作，这个差别就变得很重要。）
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
关于 OCaml，这里有两处细节值得一提。首先，相等运算符 `=` 写在括号中，是因为把它放在了前缀位置，而非惯常的中缀位置。这便于与后面各版 `typeof` 对照，届时比较类型的操作会比简单的相等更精细。其次，比较复合值时，OCaml 的相等运算符逐层比较它们的结构和内容。例如，取相同的位置标注 `fi`，表达式#footnote[译注：原书在这个简例中省去了 `TmApp` 的位置参数，此处依照本章的数据类型定义补上。]
```ocaml
let t = TmApp(fi,t1,t2) in
let t' = TmApp(fi,t1,t2) in
(=) t t'
```
一定得到 `true`，尽管绑定给 `t` 和 `t'` 的两个 `TmApp` 实例在不同时间分配，存放在内存的不同地址。
