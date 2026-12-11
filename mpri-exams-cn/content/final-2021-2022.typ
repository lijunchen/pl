#import "../exam.typ": *

#let KK = math.sans("K")
#let GG = math.sans("G")

#exam([类型类的 elaboration],
  kind: [MPRI 2-4 期末考试],
  date: [2022/03/09],
  duration: [2 小时 45 分],
  intro: [虽然题目用英文写成，但允许用法文或英文作答——如果法文是你的母语，建议用法文作答。])

这次考试的主题是类型类。

在第 1 节和第 2 节，我们要求你实现 Didier Rémy 这门课的讲义中讨论过的一个算法，即通过实例搜索对类型类字典进行 elaboration。

在第 3 节，我们用一个例子讨论相干性，即：对一个类型类约束的所有 elaboration 方式都产生相同的运行时行为。某个具体的类型类系统可能具有这一性质，也可能不具有。

在第 4 节，我们讨论类型类的一个扩展，即关联类型，它要求 elaborate 后的程序使用一个更高级的类型系统（System F#sub[$omega$]）。

*注*　对于与实现相关的问题，我们用 OCaml 来表述问题。如果你足够熟悉 OCaml，建议用它作答（这会让我们轻松一些），但如果你愿意，也可以使用别的程序设计语言。这种情况下，你有责任保证你对所给的原型／类型／规约的改写是正确的——即你回答的不是另一个问题。如果对应关系不明显，请解释你为什么这样选择。

*注*　对于与实现相关的问题，你的代码由人而不是机器检查。只要我们认为代码在本质上是正确的，你不会因为小的语法细节出错而被扣分。

== 搜索问题的效应

第 2 节中的搜索算法要么失败，要么只返回一个解。作为热身，你将定义一个简单的应用函子（applicative functor），它刻画“寻找一个搜索问题的第一个解”，供你在第 2 节的代码中使用。

*注*　在实际的程序中，我们也许想表达“惰性地枚举一个搜索问题的所有解”，然后只取第一个解。但我们这种不那么一般的设定让考试更容易！

我们定义类型
```
type α search = unit -> α option
```
表示要么返回一个类型为 α 的值、要么失败而不返回值的计算。（$("unit" -> dots)$ 这层 thunk 保证搜索不会立即进行，而只在计算被显式运行时才进行；在惰性语言中它是不必要的。）

提醒：标准库中 `option` 定义如下：
```
type α option =
  | None
  | Some of α
```

#question[
  定义以下函数：
  ```
  val return : α -> α search
  val fail : α search
  val run : α search -> α option
  ```
]

#question[
  为“应用函子”和“单子”结构定义以下运算：
  ```
  val map : (α -> β) -> α search -> β search
  val pair : α search -> β search -> (α * β) search
  val bind : α search -> (α -> β search) -> β search
  ```
]

在你的代码中，你可以使用以下绑定运算符作为语法糖：
```
let ( let+ ) s f = map f s
let ( and+ ) = pair
let ( let* ) = bind
```
提醒：`(let+ x = e1 and+ y = e2 in foo)` 脱糖为
```
( let+ )
  (( and+ ) e1 e2)
  (fun (x, y) -> foo)
```

#question[
  定义 `sum` 和 `traverse`，它们接受多个计算，返回第一个成功的计算的结果。（按从左到右的顺序尝试各个计算更自然，但这不是硬性要求。）
  ```
  val sum : α search -> α search -> α search
  val traverse : α search list -> α list search
  ```
  我们还定义一个中缀运算符
  ```
  let ( ++ ) = sum
  ```
  这样你就可以把 `sum a (sum b c)` 写作 `a ++ b ++ c`。

  如果 `a` 和 `b` 都成功，运行 `sum a b` 的计算代价在最坏情况下应当是 $max("cost"(a), "cost"(b))$，而不是 $"cost"(a) + "cost"(b)$。
]

#question[
  用等式推理证明：
  - `fail` 是 `(let+)` 的吸收元：`(let+ x = fail in t)`，它展开为 `(map (fun x -> t) fail)`，等价于 `fail`；
  - `fail` 是 `++`／`sum` 的中性元：`(fail ++ t)` 和 `(t ++ fail)` 都等价于 `t`。

  这里“$t$ 等价于 $u$”是指对两个表达式使用 `run` 返回相同的结果。我们期望一个等式推理的证明，以一系列改写步骤从一个表达式推到另一个表达式。（更确切地说，在我们的例子中，函数和数据类型的 $beta$-$eta$ 等价就足够了。）

  例如，下面是用这种风格证明 `Option.map (fun x -> x + 1) None` 等于 `None` 的一个非常简单的证明：
  ```
    Option.map (fun x -> x + 1) None
  =
    (fun f o -> match o with
      | None -> None
      | Some v -> Some (f v)
    ) (fun x -> x + 1) None
  =
    match None with
    | None -> None
    | Some v -> Some ((fun x -> x + 1) v)
  =
    None
  ```
]

== 为类型类 elaboration 进行搜索

在这一节中，我们将按照 Didier Rémy 的讲义实现类型类的 elaboration，对象是一个 Haskell 小片段，其表层语法如下：
```
class Eq α = ...
class (u : Eq α) => Ord α = ...
instance i : Ord Int = ...

sort : ∀α. (z : Ord α) => List α -> List α
sort = ...
```
在上面的例子中，我们为类 `Ord α` 的子类假设 `(u : Eq α) => ...` 绑定了一个变量，也为函数 `sort` 的类型类约束 `(z : Ord α) => ...` 绑定了一个变量。真实的 Haskell 程序中没有这样的变量，因为用户代码不需要为相应的投影或实例命名。但我们使用它们，以便能写出 elaborate 后的字典项。

例如，如果 `sort` 的实现以某种方式涉及约束 `Eq α`，这个约束可以被 elaborate 为字典项 `u α z`：由上面可以看出，`u : forall α. Ord α -> Eq α` 是来自 `Ord α` 的类定义的投影，而 `z` 是表示 `Ord α` 实例的变量。

Didier Rémy 讲义的相关部分附在本文档的最后。#footnote[译注　即讲义中 Mini Haskell 一节。本译本不再重复，请参阅《程序设计语言的类型系统》中译本第 10 章 §10.2。原卷所引的是讲义的旧版本，其中的图 7.4 对应中译本第 10 章的“字典的算法式定型规则”图。]它包含的细节超出了这次考试的需要，我们并不鼓励你通读。这里我们只概括关键的语法类别以及你将作为搜索过程来实现的判断：

#grid(columns: 2, column-gutter: 3em,
  table(columns: 2, stroke: none, inset: 2pt,
    $GG$, [类型构造子名],
    $KK$, [类名],
    $P ::= KK space alpha$, [类型变量上的类约束],
    $Q ::= KK space tau$, [类型上的类约束]),
  table(columns: 2, stroke: none, inset: 2pt,
    $q ::=$, [字典项],
    $| u$, [投影变量],
    $| z$, [局部假设变量],
    $| q space tau$, [类型应用],
    $| q space q$, [应用]))

讲义第 158 页图 7.4：字典项的算法式定型规则：
#rules(rule(name: "D-OVar-Inst",
  $z : forall arrow(beta). P_1 => dots => P_n => KK space (GG space arrow(beta)) in Gamma$,
  $forall i in 1..n, Gamma tack q_i : [arrow(beta) |-> arrow(tau)] P_i$,
  $Gamma tack z space arrow(tau) space arrow(q) : KK space (GG space arrow(tau))$))
#rules(
  rule(name: "D-Proj", $u : forall alpha. KK' space alpha => KK space alpha in Gamma$, $Gamma tack q : KK' space tau$, $Gamma tack u space tau space q : KK space tau$),
  rule(name: "D-Var", $z : KK space alpha in Gamma$, $Gamma tack z : KK space alpha$),
)

*注*　_本节余下部分安排如下：先是大量关于所涉及语法类别（类型、字典项、环境……）的类型定义，然后是一个大的编程问题。在“类型定义”部分中间穿插了许多小的“热身问题”，用所给的类型定义定义一些非常简单的例子，帮助逐步理解。_

=== 类型

我们为（对象语言中的）类型提出如下（实现中的）类型定义。
```
type constr_name = Constr of string (* G *)
type tyvar = TyVar of string (* α *)

type typ (* τ *) =
  | TyVar of tyvar (* α *)
  | TyConstr of constr_name * typ list (* G τ̄ *)

type shallow_typ = constr_name * tyvar list (* G β̄ *)
```

#question[
  定义一个类型为 `shallow_typ` 的变量 `int`，表示类型 `Int`：
  ```
  let int : shallow_typ = ...
  ```
  _我们要求你为这个表达式命名，因为你可能想在后面问题的回答中复用它。_
]

=== 类名和类表达式

```
type class_name = Class of string (* K *)

(* P ::= K α
   K (G β̄)     (Didier 没有给它命名)
   Q ::= K τ *)
type α class_expr = class_name * α
```

#question[
  定义一个类型为 `tyvar class_expr` 的变量 `ord_alpha`，表示 `Ord α`。

  定义一个类型为 `shallow_typ class_expr` 的变量 `eq_int`，表示 `Eq Int`。
]

=== 项变量和字典项

我们定义项变量的类型 `tevar`（注意：项变量既表示从一个类到其子类的投影函数 $u$，也表示用来指称具体实例并构造更大的实例项的实例变量 $h$），以及一个类型 `term`，按照课程的“算法式定型规则”（第 158 页图 7.4）表示字典项 $q$：
```
(* x, u, z *)
type tevar = TeVar of string

(* Γ ⊢ q : Q *)
type term =
  | Inst of tevar * typ list * term list (* z τ̄ q̄ *)
  | Proj of tevar * typ * term (* u τ q *)
  | Var of tevar (* z *)
```

#question[
  在声明环境
  ```
  class Eq α = ...
  class (u : Eq α) => Ord α = ...
  instance i : Ord Int = ...
  ```
  中，把 `Eq Int` 的字典项 $(u space sans("Int") space i)$ 表示为一个类型为 `term` 的值。
]

=== 类实例

我们定义实例声明的类型 `class_instance`：
```
(* instance h : ∀β̄. P̄ => K (G β̄) *)
type class_instance = {
  params: tyvar list; (* β̄ *)
  dependencies: tyvar class_expr list; (* P̄ *)
  class_name: class_name; (* K *)
  constr_name: constr_name; (* G *)
}
```

#question[
  定义类型为 `class_instance` 的 `inst_ord_int`，表示声明 `instance z : Ord Int`。
]

=== elaboration 环境

最后，我们定义一个类型 `env`，表示对字典项进行 elaboration 时所在的类型环境：对应于从一个类到其子类的投影的自由项变量，对应于实例声明的自由项变量，来自用户程序的自由类型变量，以及来自用户代码中实例假设的自由类型变量。
```
type env = {
  projections: (tevar * class_name * class_name) list; (* u : ∀α. K α => K' α *)
  instances: (tevar * class_instance) list;
  tyvars: tyvar list;
  vars: (tevar * tyvar class_expr) list;
}
```

#question[
  按照我们的贯穿例子，给出 `sort` 函数体的 elaboration 环境的表示：
  ```
  class Eq α = ...
  class (u : Eq α) => Ord α = ...
  instance i : Ord Int = ...

  sort : ∀α. (z : Ord α) => List α -> List α
  sort = ...
  ```
  _（这个环境包含类 `Eq` 和 `Ord`、一个实例 `i : Ord Int`、一个类型变量 `α` 以及一个局部字典变量 `z : Ord α`。）_
]

=== 主要问题

#question[
  实现
  ```
  val elaborate : env -> typ class_expr -> term search
  ```
  _你当然可以自由定义辅助函数等等。（如果这让你更轻松，辅助函数的定义放在使用之后也没关系。人类读者能够重新排列你的文学化程序。）_

  _作为预期的参考，我们的解答不到 100 行代码，包括几个（精心选择的）辅助函数。_
]

== 字典的实现与相干性

在第 2 节中，我们的搜索过程返回的 elaborate 后的项里，类投影和类实例都表示为自由变量（$u$、$z$……）。讲义解释了如何为这些自由变量给出具体的定义，使得 elaboration 产生的项能_计算出_字典值。

例如，类定义
```
class Eq α { equal: α -> α -> Bool }
class (u : Eq α) => Ord α { less : α -> α -> Bool }
```
被 elaborate 为以下记录类型
```
type α eq = { equal : α -> α -> bool }
type α ord = { eq : α eq; less : α -> α -> bool }
```
而我们可以把投影 `u` 定义为一个简单的函数
```
let u ord_inst = ord_inst.eq
```
如讲义所示，在完全一般的情形下给出类型、实例和投影的这种实现有点繁琐。我们要求你在简单的例子中再做一遍，以便讨论与相干性有关的问题。

#question[
  在以下环境中，为约束 `Eq (Int * String)` 给出两个不同的、都是正确 elaboration 的字典项：
  ```
  class Eq α = { ... }
  instance eq_int : Eq int
  instance eq_string : Eq string
  instance eq_prod : Eq α, Eq β => Eq (α * β)

  class (eq_of_ord : Eq α) => Ord α = { ... }
  instance ord_int : Ord int
  instance ord_string : Ord string
  instance ord_prod : Ord α, Ord β => Ord (α * β)
  ```
]

#question[
  假定已给出整数、字符串和序对的相等与比较组合子的如下定义：
  ```
  equal_int : int -> int -> bool
  equal_string : string -> string -> bool
  equal_prod : (α -> α -> bool) -> (β -> β -> bool) -> α * β -> α * b -> bool

  less_int : int -> int -> bool
  less_string : string -> string -> bool
  less_prod : (α -> α -> bool) -> (β -> β -> bool) -> α * β -> α * b -> bool
  ```
  _（我们用缩写“eq”和“ord”指称类，用全称“equal”和“less”指称它们的运算。）_

  给出实现我们环境中以下实例的项定义：
  ```
  instance eq_int : Eq int
  instance eq_prod : Eq α, Eq β => Eq (α * β)

  instance ord_int : Ord int
  instance ord_prod : Ord α, Ord β => Ord (α * β)
  ```
  _例如，对于 `ord_prod`，你需要实现_
  ```
  val ord_prod : α ord -> β ord -> (α * β) ord
  ```
]

#question[
  用等式推理证明：当问题 11 的两个字典项中的自由变量绑定到你在问题 12 中给出的定义时，它们具有等价的含义。
]

== 关联类型

在这一节中，我们探讨我们的类型类语言（MiniHaskell）的一个扩展，即“关联类型”，它为类型类的每个实例关联一个类型。

我们的工作例子如下：
```
class Set α = {
  type repr;
  empty : repr;
  add : α -> repr -> repr;
  mem : α -> repr -> bool;
}
```
类 `Set α` 表示类型为 α 的值的集合的一种实现。这个类的不同实例可以为集合选择不同的具体表示（例如：布尔值的集合可以紧凑地表示为位集，整数的集合也有高效的编码……），做法是定义一个类型 `repr`，即集合的“表示”，它与这个实例“相关联”。类的方法 `empty`、`add` 和 `mem` 依赖于这个类型 `repr`。
```
instance set_bool : Set bool = {
  type repr = bitset;
  empty = ...;
  add = ...;
  mem = ...;
}
```
（我们假定给定了位集的类型 `bitset`。）

以实例 `z : Set foo` 为参数的值可以提及与实例 `z` 相关联的类型 `z.repr`：
```
val mem_both : (set : Set α) => α -> α -> set.repr -> bool
let mem_both v1 v2 s = (mem v1 s && mem v2 s)
```
我们提议把上面类声明 `Set α` 的类型 elaborate 为字典，所用的记录类型如下：
```
type (α, 'repr) set = {
  empty : 'repr;
  add : α -> 'repr -> 'repr;
  mem : α -> 'repr -> bool;
}
```
在这一节余下的部分，你的任务是弄清 elaboration 的_其余_部分，并把它推广到_参数化的_关联类型的情形。

#question[
  给出上面 `instance set_bool` 的 elaboration 的类型：
  ```
  val set_bool : ...
  ```
]

#question[
  给出下面函数的 elaboration 的类型：
  ```
  val set_of_list : (set : Set α) => α list -> set.repr
  ```
]

让我们考虑一个关于关联映射（而不是集合）的类型类，其键的类型为 α。
```
class Map α = {
  type β repr;
  empty : β repr;
  add : α -> β repr -> β repr;
  find : α -> β repr -> β option;
}
```
我们在一个假想的、带有 F#sub[$omega$] 类型抽象的 OCaml/ML 扩展中提出如下的 elaboration：
```
type (α, 'repr) map = {
  empty : β. β 'repr;
  add : β. α -> β -> β 'repr -> β 'repr;
  find : β. α -> β -> β 'repr -> α option
}
```
#footnote[译注　以上两段代码均照原文。类声明中的 `add` 似乎漏了要加入的值，应为 `α -> β -> β repr -> β repr`（与记录类型中的 `add` 一致）；记录类型中的 `find` 则多了一个参数 `β`，结果类型也应为 `β option`，即应为 `β. α -> β 'repr -> β option`（与类声明中的 `find` 一致）。]更确切地说：
- `β 'repr` 是假想的 OCaml 语法，表示把高阶种类 $* -> *$ 的类型参数 `'repr` 应用于类型参数 `β`。（是的，如果 OCaml 把它的类型层函数应用写成函数在前，或者如果其他人都遵循把参数写在前面这一正确的函数应用约定，就不会那么令人困惑了。）
- `(β . β -> β)` 是（真实的）OCaml 中多态记录字段的语法，可以读作 `(forall β. (β -> β))`。

#question[
  在这个带 F#sub[$omega$] 类型的假想 OCaml 扩展（或你选择的语言）中，给出以下两者的 elaboration 的类型：
  ```
  instance int_map : Int Map = {
    type β repr = β patricia_trie
    ...
  }

  val map_of_list : (map : Map α) => (α * β) list -> β map.repr
  ```
]

#text(size: 0.9em)[译注　原卷此后附有 Didier Rémy 讲义中与本次考试相关部分的原文引录（讲义 §7.2 Mini Haskell 等，共 11 页）。中译本第 10 章 §10.2 已有其译文，此处从略。]

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  ```
  let return v = fun () -> Some v
  let fail = fun () -> None
  let run s = s ()
  ```
]

#sol(2)[
  ```
  let map f s = fun () ->
    match s () with
    | None -> None
    | Some v -> Some (f v)

  let pair s1 s2 = fun () -> match s1 (), s2 () with
    | Some v1, Some v2 -> Some (v1, v2)
    | None, _ | _, None -> None

  let bind s f = fun () ->
    match s () with
    | None -> None
    | Some v -> run (f v)
  ```
  *注*　许多同学的答案使用了“过于严格”的定义，形如：
  ```
  let map f s =
    match run s with
    | None -> fail
    | Some v -> return (f v)

  let pair s1 s2 = match run s1, run s2 with
    | Some v1, Some v2 -> return (v1, v2)
    | None, _ | _, None -> fail

  let bind s f =
    match run s with
    | None -> fail
    | Some v -> f v
  ```
  这些答案并非全错，但仍然不正确：它们迫使搜索“立即”进行计算。例如，`map f s` 的结果应当是一个搜索过程，它一旦运行，就运行 `s` 并把 `f` 应用于结果；而上面严格的定义立即运行了 `s`。

  特别地，有了这些定义，在严格的语言中
  ```
  sum (map f1 s1) (map f2 s2)
  ```
  的计算代价至少是 $"cost"(s_1) + "cost"(s_2)$，无论 `sum` 如何定义。这破坏了“如果 `s1` 和 `s2` 都成功，至多只运行其中一个”的预期，使许多搜索程序的算法复杂度变差。
]

#sol(3)[
  ```
  let sum s1 s2 = fun () ->
    match run s1 with
    | Some v1 -> Some v1
    | None -> run s2

  let rec traverse = function
    | [] -> return []
    | x :: xs ->
      let+ v = x
      and+ vs = traverse xs
      in v :: vs
  ```
]

#sol(4)[
  ```
    run (let+ x = fail in t)
  = match run fail with
    | None -> None
    | Some x -> (fun x -> t) x
  = match None with
    | None -> None
    | Some x -> t
  = None
  = run fail

    run (fail ++ t)
  = match run fail with
    | Some v -> Some v
    | None -> run t
  = match None with
    | Some v -> Some v
    | None -> run t
  = run t

    run (t ++ fail)
  = match run t with
    | Some v -> Some v
    | None -> run fail
  = match run t with
    | Some v -> Some v
    | None -> None
  = run t
  ```
]

#sol(5)[
  ```
  let int = (Constr "int", [])
  ```
]

#sol(6)[
  ```
  let ord_alpha = (Class "Ord", TyVar "alpha")
  let eq_int = (Class "Eq", int)
  ```
]

#sol(7)[
  ```
  Proj (TeVar "u", int, Instance (TeVar "i", [], []))
  ```
  *注*　有几位同学的答案漏掉了 `Instance` 构造子，而直接使用
  ```
  Proj (TeVar "u", int, TeVar "i")
  ```
  这是不正确的，因为裸的 `TeVar "i"` 对应于算法式定型规则中的判断 #rule-name("D-Var")，它保留给形如 $KK space alpha$ 的类型上的局部类假设。#footnote[译注　按题目给出的类型定义，构造子应写作 `Inst`，而裸的变量应写作 `Var (TeVar "i")`。原文如此。]
]

#sol(8)[
  ```
  let inst_ord_int = {
    params = [];
    depndencies = [];
    class_name = Class "Ord";
    constr_name = Constr "Int";
  }
  ```
]

#sol(9)[
  ```
  {
    projections = [(TeVar "u", Class "Ord", Class "Eq")];
    instances = [(TeVar "i", inst_ord_int)];
    tyvars = [TyVar "alpha"];
    vars = [(TeVar "z", ord_alpha)];
  }
  ```
]

#sol(10)[
  ```
  let guard : bool -> unit search = function
    | true -> return ()
    | false -> fail

  let rec find_map (f : (α -> β search)) (li : α list) : β search =
    fun () -> List.find_map (fun v -> run (f v)) li

  let apply_subst subst (k, alpha) =
    let tau =
      try List.assoc alpha subst
      with Not_found -> TyVar alpha
    in (k, tau)

  (* Γ ⊢ q : Q *)
  let rec elaborate (env : env) (goal : typ class_expr) : term search =
    begin
      (* Γ ⊢ z τ̄ q̄ : K (G τ̄) *)
      match goal with
      | (k, TyVar _) -> fail
      | (k, TyConstr (g, taus)) ->
        env.instances |> find_map @@ fun (z, inst) ->
        let* () = guard (inst.class_name = k && inst.constr_name = g) in
        (* z : ∀β̄. P̄ ⇒ K (G β̄) *)
        let subst = (* [τ̄/β̄] *)
          List.map2 (fun beta tau -> (beta, tau)) inst.params taus in
        let+ qs = (* Γ ⊢ q : [τ̄/β̄] P̄ *)
          inst.dependencies
          |> List.map (fun p -> elaborate env (apply_subst subst p))
          |> traverse in
        Inst (z, taus, qs)
    end
    ++
    begin
      (* Γ ⊢ u τ q : K τ *)
      let (k, tau) = goal in
      env.projections |> find_map @@ fun (u, k_from, k_to) ->
      let* () = guard (k_to = k) in
      let+ q = elaborate env (k_from, tau) in
      Proj (u, tau, q)
    end
    ++
    begin
      (* Γ ⊢ z : K α *)
      match goal with
      | (k, TyConstr _) -> fail
      | (k, TyVar alpha) ->
        env.vars |> find_map @@ fun (z, (k', alpha')) ->
        let+ () = guard (k = k' && alpha = alpha') in
        Var z
    end
  ```
]

#sol(11)[
  + `eq_prod eq_int eq_string`
  + `eq_of_ord (ord_prod ord_int ord_string)`
]

#sol(12)[
  ```
  let eq_int = { equal = equal_int }
  let eq_prod ea eb = {
    equal = equal_prod ea.equal eb.equal;
  }

  let ord_int = { eq = eq_int; less = less_int }
  let ord_prod oa ob = {
    equal = eq_prod oa.eq ob.eq;
    less = less_prod oa.less ob.less;
  }
  ```
]

#sol(13)[
  ```
    eq_of_ord (ord_prod ord_int ord_string)
  = (fun inst -> inst.eq) {
      eq = eq_prod ord_int.eq ord_string.eq;
      less = less_prod ord_int.less ord_string.less;
    }
  = eq_prod ord_int.eq ord_string.eq
  = eq_prod eq_int eq_string
  ```
]

#sol(14)[
  ```
  val set_bool : (bool, bitset) set
  ```
]

#sol(15)[
  ```
  val set_of_list : (α, 'repr) set -> α list -> 'repr
  ```
]

#sol(16)[
  ```
  val int_map : (int, patricia_trie) map
  val map_of_list : (α, 'repr) map -> (α * β) list -> β repr
  ```
]
