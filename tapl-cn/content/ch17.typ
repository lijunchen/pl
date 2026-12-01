= 第 17 章　子类型的 ML 实现 <tapl-17>

本章扩展第 10 章开发的简单类型 λ 演算的 OCaml 实现，加入支持子类型所需的机制，特别是检查子类型关系的函数。

== 17.1　语法 <tapl-17-1>

类型与项的数据类型定义遵循图 15-1 和图 15-3 的抽象语法。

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

与纯简单类型 λ 演算相比，这里给类型的表示增加了构造子 `TyTop` 和 `TyRecord`，给项的表示增加了 `TmRecord` 和 `TmProj`。记录表示为字段名与项组成的有序对列表，记录类型则表示为字段名与类型组成的有序对列表。

== 17.2　子类型 <tapl-17-2>

§16.1（#link(<tapl-16-1>)[原书第 212 页]）给出了子类型检查算法的伪代码，直接写成 OCaml 如下。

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

相对于伪代码，这里有一处小改动，在开头加入了自反性检查。（`(=)` 就是普通的相等运算，这里写在前缀位置，是便于在其他一些子类型检查器中换用别的比较函数。`||` 是短路布尔或，第一支若返回 `true` 就绝不会求值第二支。）严格来说，这项检查并非必需，但对真正的编译器却是重要的优化。实际程序中很少需要借助子类型关系来匹配两个不同的类型。多数时候，子类型检查器收到的两个类型本就相等。若又能保证结构同构的类型共享同一个内存对象（例如构造类型时采用 hash consing，见 Goto，1974；Appel 和 Gonçalves，1993），那么这项检查只需一条指令。

检查记录的子类型关系要用到两个列表操作。`List.for_all` 将谓词（第一个实参）应用于列表的每个成员，当且仅当所有应用都返回 `true` 时，它才返回 `true`。`List.assoc li fS` 在字段列表 `fS` 中查找标签 `li`，返回相关联的字段类型 `tySi`。若 `li` 不在 `fS` 的标签中，它会抛出 `Not_found`，我们捕获该异常并返回 `false`。

== 17.3　定型 <tapl-17-3>

类型检查函数是对早先实现中的 `typeof` 函数的直接扩展。主要改动在应用分支，我们在其中检查实参类型是否为函数期待类型的子类型。另为记录构造和投影各增加一个分支。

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

记录的分支引入了一些此前尚未见过的 OCaml 特性。在 `TmRecord` 分支中，要从名字与项的列表 `fields` 算出字段名与类型的列表 `fieldtys`，便使用 `List.map` 将函数

```ocaml
fun (li,ti) -> (li, typeof ctx ti)
```

依次应用到每对名字与项上。在 `TmProj` 分支中，又使用 `List.assoc` 查找所选字段的类型。若它抛出 `Not_found`，我们就报出自己的错误消息（`^` 表示字符串拼接）。

*17.3.1　习题［★★★］*　§16.3 展示了向带子类型的语言增加布尔值和条件式时，如何借助辅助函数计算给定类型对的最小上界。命题 16.3.2 的证明（见#link(<tapl-sol-16-3-2>)[原书第 522 页]）给出了所需算法的数学描述。

`joinexercise` 类型检查器是带子类型、记录和条件式的简单类型 λ 演算的一个不完整实现。它提供了基本的解析和打印函数，但 `typeof` 函数缺少 `TmIf` 分支，也缺少该分支依赖的 `join` 函数。请给这个实现添加布尔值和条件式，以及 join 和 meet 运算。

*17.3.2　习题［★★］*　按照 §16.4 的描述，给 `rcdsub` 实现加入最小类型 `Bot`。

*17.3.3　习题［★★★，↛］*　若应用规则中的子类型检查失败，类型检查器打印的错误消息对用户可能没有多大帮助。在错误消息中加入预期参数类型和实际参数类型可以有所改善，但即便如此也可能难以理解。例如，若预期类型是
```
{x:{},y:{},z:{},a:{},b:{},c:{},d:{},e:{},f:{},g:{}}
```
而实际类型是
```
{y:{},z:{},f:{},a:{},x:{},i:{},b:{},e:{},g:{},c:{},h:{}}
```
就很难一眼看出第二个类型少了字段 `d`。可以改写 `subtype` 函数，让它在检查成功时返回单位值 `()`，失败时抛出异常。这能极大地改善错误报告。异常可以从两个类型最先失配的字段或子类型表达式处抛出，错误消息便能直接指出问题所在。整个检查器的行为与原来一致，因为原先一旦子类型检查返回 `false`，类型检查器也会立即调用 `error` 抛出异常。

请重新实现 `typeof` 和 `subtype`，使所有错误消息都尽可能提供充分的信息。

*17.3.4　习题［★★★，↛］*　§15.6 通过把定型和子类型推导翻译成纯简单类型 λ 演算的项，为带记录和子类型的语言定义了 coercion 语义。请实现这些变换。修改上文的 `subtype` 函数，让它构造并返回一个 coercion 函数（表示为项）。再类似地修改 `typeof`，让它同时返回类型和翻译后的项。随后对翻译后的项求值，照常打印结果。
