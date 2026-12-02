= 第 17 章　子类型的 ML 实现 <tapl-17>

本章扩展第 10 章开发的简单类型 λ 演算 OCaml 实现，增添支持子类型所需的额外机制——特别是用于检查子类型关系的函数。

== 17.1　语法 <tapl-17-1>

类型与项的数据类型定义遵循图 15-1 和图 15-3 中的抽象语法：

```ocaml
type ty =
    TyRecord of (string * ty) list
  | TyTop
  | TyArr of ty * ty

type term =
    TmRecord of info * (string * term) list
  | TmProj of info * term * string
  | TmVar of info * int * int
  | TmAbs of info * string * ty * term
  | TmApp of info * term * term
```

与纯简单类型 λ 演算相比，新增的构造子包括类型 `TyTop`、类型构造子 `TyRecord`，以及项构造子 `TmRecord` 和 `TmProj`。我们以最简单的方式表示记录及其类型：用“字段名–项”序对列表表示记录，用“字段名–类型”序对列表表示记录类型。

== 17.2　子类型 <tapl-17-2>

算法式子类型关系的伪代码表述（#link(<tapl-16-1>)[§16.1]）可直接转写为如下 OCaml 代码：

```ocaml
let rec subtype tyS tyT =
  (=) tyS tyT ||
  match (tyS,tyT) with
    (TyRecord(fS), TyRecord(fT)) ->
      List.for_all
        (fun (li,tyTi) ->
           try let tySi = List.assoc li fS in
               subtype tySi tyTi
           with Not_found -> false)
        fT
  | (_,TyTop) ->
      true
  | (TyArr(tyS1,tyS2),TyArr(tyT1,tyT2)) ->
      (subtype tyT1 tyS1) && (subtype tyS2 tyT2)
  | (_,_) ->
      false
```

相对于伪代码表述，这里做了一处小改动，在开头加入了自反性检查。（`(=)` 是普通的相等运算符，这里写在前缀位置，是因为在其他一些子类型实现中，它会被替换为对另一个比较函数的调用。`||` 是短路布尔或运算符：第一支若返回 `true`，第二支便绝不会求值。）严格来说，这项检查并非必需，但对真正的编译器却是重要的优化。在绝大多数实际程序中，子类型其实很少用到——也就是说，调用子类型检查器时，大多数情况下参与比较的两个类型原本就相等。而且，如果类型的表示方式能保证结构同构的类型在物理上完全相同（例如在构造类型时采用 *hash consing*，见 Goto，1974；Appel 和 Gonçalves，1993），那么这项检查只需一条指令。

记录的子类型规则自然少不了对列表做一番处理。`List.for_all` 将谓词（其第一个实参）应用于列表的每个元素，当且仅当所有应用均返回 `true` 时才返回 `true`。`List.assoc li fS` 在字段列表 `fS` 中查找标签 `li`，并返回与之关联的字段类型 `tySi`；若 `li` 不在 `fS` 的标签之中，便会抛出 `Not_found` 异常，我们捕获该异常并转为返回 `false`。

== 17.3　定型 <tapl-17-3>

类型检查函数是对先前实现中 `typeof` 函数的直接扩展。主要改动在于应用分支：我们在这里检查实参类型是否为函数所期待类型的子类型。此外，还为记录构造和记录投影新增了两个分支。

```ocaml
let rec typeof ctx t =
  match t with
    TmRecord(fi, fields) ->
      let fieldtys =
        List.map (fun (li,ti) -> (li, typeof ctx ti)) fields in
      TyRecord(fieldtys)
  | TmProj(fi, t1, l) ->
      (match (typeof ctx t1) with
         TyRecord(fieldtys) ->
           (try List.assoc l fieldtys
            with Not_found -> error fi ("label "^l^" not found"))
       | _ -> error fi "Expected record type")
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
           if subtype tyT2 tyT11 then tyT12
           else error fi "parameter type mismatch"
       | _ -> error fi "arrow type expected")
```

有关记录的两个分支引入了几项此前未曾见过的 OCaml 特性。在 `TmRecord` 分支中，为了从“字段名–项”列表 `fields` 算出“字段名–类型”列表 `fieldtys`，我们用 `List.map` 将函数

```ocaml
fun (li,ti) -> (li, typeof ctx ti)
```

依次应用到每一个“名字–项”序对上。在 `TmProj` 分支中，我们再次使用 `List.assoc` 查找所选字段的类型；若它抛出 `Not_found`，便报出自己的错误消息（`^` 表示字符串拼接）。

*17.3.1　习题〔★★★〕*　§16.3 展示了向带子类型的语言加入布尔值与条件式时，如何需要额外的辅助函数来计算给定类型对的最小上界。命题 16.3.2 的证明（见#link(<tapl-sol-16-3-2>)[习题 16.3.2 的解答]）给出了所需算法的数学描述。

`joinexercise` 类型检查器是带子类型、记录和条件式的简单类型 λ 演算的不完整实现：它提供了基本的语法分析和打印函数，但 `typeof` 函数缺少 `TmIf` 分支，也缺少该分支所依赖的 `join` 函数。请为该实现补全布尔值和条件式（以及 join 和 meet 运算）。□

*17.3.2　习题〔★★〕*　按照 §16.4 的描述，给 `rcdsub` 实现加入最小类型 `Bot`。□

*17.3.3　习题〔★★★，↛〕*　若应用规则中的子类型检查失败，类型检查器打印的错误消息对用户可能没有多大帮助。在错误消息中加入预期的形参类型和实际的实参类型可以有所改善，但即便如此也可能难以理解。例如，若预期类型是
```
{x:{},y:{},z:{},a:{},b:{},c:{},d:{},e:{},f:{},g:{}}
```
而实际类型是
```
{y:{},z:{},f:{},a:{},x:{},i:{},b:{},e:{},g:{},c:{},h:{}}
```
就很难一眼看出第二个类型少了字段 `d`。要大幅改善错误报告，可以改写 `subtype` 函数，使其不再返回 `true` 或 `false`，而是在检查通过时返回一个平凡值（即单元值 `()`），否则抛出异常。由于异常是在两个类型中真正失配的位置抛出的，错误消息便能更精确地指出问题所在。注意，这一改动并不影响检查器的“端到端”行为：原本一旦子类型检查器返回 `false`，类型检查器在该处也总是会（通过调用 `error`）抛出异常。

请重新实现 `typeof` 和 `subtype` 函数，使*所有*错误消息都尽可能提供充分的信息。□

*17.3.4　习题〔★★★，↛〕*　§15.6 通过将定型和子类型推导翻译成纯简单类型 λ 演算的项，为带记录和子类型的语言定义了*强制转换语义*。请实现这些变换：修改上文的 `subtype` 函数，使其构造并返回一个强制转换函数（表示为一个 `term`）；再类似地修改 `typeof` 函数，使其同时返回类型和翻译后的项。随后应对翻译后的项（而非原始输入项）求值，并照常打印结果。□
