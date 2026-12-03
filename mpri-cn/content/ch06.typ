#import "../common.typ": *

= 广义代数数据类型

本章只是对广义代数数据类型（也称 GADT）的简要介绍。

== 通过例子认识 GADT

=== 典型的类型相等 GADT

普通代数数据类型（ADT）的构造子在结果类型上是满射的。也就是说，无论类型参数如何实例化，得到的类型都可以是该构造子的结果类型。#footnote[译注　原文此处文字残缺：“Algebraic data types (ADTs) are surjective: all types are inhabited. can potentially be reached”，此处按构造子在结果类型上是满射的意思译出。]以列表为例：
```ocaml
type 'a list =
  | Nil : 'a list
  | Const : 'a * 'a list -> 'a list
```
GADT 则不再如此。下面是一个例子：
```ocaml
type ('a, 'b) eq =
  | Eq : ('a, 'a) eq

  | Any : ('a, 'b) eq
```
构造子 `Eq` 只能构造类型形如 `('a, 'a) eq` 的值。例如，它不能构造类型为 `(int, string) eq` 的值。

是否为 GADT 要_逐个构造子_来判断。即使加入了 `Any` 这样的普通构造子，`eq` 仍然是 GADT。

=== 去函数化

#grid(columns: (1fr, 1fr), column-gutter: 1em,
```ocaml
let add (x, y) = x + y in
let not x = if x then false else true in
let body b =
  let step x =
    add (x, if not b then 1 else 2)
  in step (step 0)
in body true
```,
[为每个函数引入一个构造子#footnote[译注　左侧代码倒数第二行原文作 `in step (step 0))`，多一个右括号，此处删去。]
```ocaml
type (_, _) apply =
  | Fadd  : (int * int, int) apply
  | Fnot  : (bool, bool) apply
  | Fbody : (bool, int) apply
  | Fstep : bool -> (int, int) apply
```])

*定义一个单一的 `apply` 函数*，由它分派所有函数调用。
```ocaml
let rec apply : type a b. (a, b) apply -> a -> b = fun f arg ->
  match f with
  | Fadd   -> let x, y = arg in x + y
  | Fnot   -> let x = arg in if x then false else true
  | Fstep b -> let x = arg in
                 apply Fadd (x, if apply Fnot b then 1 else 2)
  | Fbody  -> let b = arg in
                 apply (Fstep b) (apply (Fstep b) 0)
in apply Fbody true
```

=== 有类型的求值器

下面用 GADT 定义有类型的抽象语法树，并构造一个示例表达式。
```ocaml
type _ expr =
  | Int   : int -> int expr
  | Zerop : int expr -> bool expr
  | If    : (bool expr * 'a expr * 'a expr) -> 'a expr

let e0 : int expr = (If (Zerop (Int 0), Int 1, Int 2))
```
`e0` 的类型是什么？下面的求值器对 `'a expr` 类型的语法树求值，返回 `'a` 类型的值，求值不会失败。
```ocaml
let rec eval : type a . a expr -> a = fun x -> match x with
  | Int x            -> x                (* a = int *)
  | Zerop x          -> eval x > 0       (* a = bool *)
  | If (b, e1, e2)   -> if eval b then eval e1 else eval e2

let b0 = eval e0
```
如果没有 GADT，该怎么做？为简单类型 $lambda$-演算定义一个有类型的抽象语法树和一个_有类型的_求值器。

=== 幻影类型 #h(1fr) _模拟多态记录_

幻影类型是 ADT 的一种特殊情形，其中某个类型参数不出现在数据的值表示中。

幻影类型也能在静态检查时保证不变式。例如，类型为 `(pre, 'a) field` 的字段一定有值。#footnote[译注　下面右侧代码中，原文写作 `let get : (pre, 'a) field) -> 'a = function`，多一个右括号，此处删去；原文 `end` 紧跟在 `| None -> assert false` 之后，此处移到单独一行。]
#grid(columns: (1fr, 1fr), column-gutter: 1em,
```ocaml
module type Field = sig
  type pre
  type abs
  type ('u, 'a) field
  val abs : (abs, 'a) field
  val pre : 'a -> ('u, 'a) field
  val get : (pre, 'a) field -> 'a
end
```,
```ocaml
module F : Field = struct
  type pre = Pre
  type abs = Abs
  type ('u, 'a) field = 'a option
  let abs : (abs, 'a) field = None
  let pre x : ('u, 'a) field = Some x
  let get : (pre, 'a) field -> 'a = function
    | Some x -> x
    | None -> assert false
end
```)
幻影类型保证 `get` 永远不会失败，因此运行时可以去掉 `option` 包装。

然而，字段是否存在的信息一旦丢失，就无法通过这个接口在运行时恢复。例如，一个有值的字段可以被当作缺失的字段使用，以后就无法再检查它是否有值。#footnote[译注　原文此句语法残缺：“_e.g._ one cannot check is a field present field can be treated as absent”，此处按其大意译出。]

借助这个接口可以模拟多态记录。#footnote[译注　下面代码开头的 `open F` 为译者所加，原文没有。]
```ocaml
open F
type ('a, 'b) rcd = {a : 'a; b : 'b}
let empty = { a = abs; b = abs}
let add_a x r = { r with a = pre x}     let rem_a r = {r with a = abs}
let add_b x r = { r with b = pre x}     let rem_b r = {r with b = abs}
let get_a r = get r.a                   let get_b r = get r.b

let a = add_a 1 @@ empty
let b = add_b false @@ empty
let ab = add_a 1 @@ add_b true @@ empty

let r = get_a ab + get_a a;;
let r = if true then a else ab;;
```

#slide-hdr[*例* #h(1fr) *泛型编程*]

打印的例子
```ocaml
type _ ty =
  | Tint : int ty
  | Tbool : bool ty
  | Tlist : 'a ty -> ('a list) ty
  | Tpair : 'a ty * 'b ty -> ('a * 'b) ty

let rec to_string : type a. a ty -> a -> string = fun t x -> match t with
  | Tint -> string_of_int x
  | Tbool -> if x then "true" else "false"
  | Tlist t -> "[" ^ String.concat "; " (List.map (to_string t) x) ^ "]"
  | Tpair (a, b) ->
      let u, v = x in "(" ^ to_string a u ^ ", " ^ to_string b v ^ ")"

let s = to_string (Tpair (Tlist Tint, Tbool)) ([1; 2; 3], true)
```

#slide-hdr[*例* #h(1fr) *编码和类型*]
```ocaml
type ('a, 'b) sum = Left of 'a | Right of 'b
```
可以编码为一个积：
```ocaml
type (_, _, _) tag = Ltag : ('a, 'a, 'b) tag | Rtag : ('b, 'a, 'b) tag
type ('a, 'b) prod = Prod : ('c, 'a, 'b) tag * 'c -> ('a, 'b) prod

let sum_of_prod (type a b) (p : (a, b) prod) : (a, b) sum =
  let Prod (t, v) = p in match t with Ltag -> Left v | Rtag -> Right v
```
`Prod` 是唯一的构造子，因而是多余的：无须为它分配存储空间。

两种情形共有的字段可以不检查标签直接访问！
```ocaml
type ('a, 'b) prod = Prod : ('c, 'a, 'b) tag * 'c * bool -> ('a, 'b) prod
let get (type a b) (p : (a, b) prod) : bool =
  let Prod (t, v, s) = p in s
```

#exercise(id: "sumlist", name: "编码和类型")[
  将上面对和类型的编码特化到列表类型 `'a list`。
]

=== GADT 的其他用途

- 可以编码数据结构的不变式，例如自动机的状态。Pottier 和 Régis-Gianas 在对 LR 语法分析器做类型检查时就用了这种方法。
- 可以用类似泛型打印器的方法实现一种动态类型。
- 可以优化数据表示，上面的和类型编码就是一个例子。
- GADT 可以用来编码类型类，所用技术类似于去函数化（Pottier and Gauthier, 2006）。

== 把 GADT 归约为类型相等 GADT <gloss-coercion>

只需一个表示类型相等的 GADT，再加上存在类型，就能编码所有 GADT。
```ocaml
type ('a, 'b) eq = Eq : ('a, 'a) eq
```
例如，可以用这种方式改写前面的泛型打印例子。
```ocaml
type 'a ty =
  | Tint  : ('a, int) eq -> 'a ty                 (* int ty *)
  | Tlist : ('a, 'b list) eq * 'b ty -> 'a ty     (* 'a ty -> 'a list ty *)
  | Tpair : ('a, ('b * 'c)) eq * 'b ty * 'c ty -> 'a ty
```
这里各个构造子的结果都形如 `'a ty`，因此这个声明不是 GADT，只是一个存在类型！#footnote[译注　“这里各个构造子的结果都形如 `'a ty`，因此”为译者所加，原文只作“This declaration is not a GADT, just an existential type!”。]
```ocaml
let rec to_string : type a. a ty -> a -> string = fun t x -> match t with
  | Tint Eq       -> string_of_int x
  | Tlist (Eq, l) -> "[" ^ String.concat "; " (List.map (to_string l) x) ^ "]"
  | Tpair (Eq,a,b) ->
      let u, v = x in "(" ^ to_string a u ^ ", " ^ to_string b v ^ ")"

let s = to_string (Tpair (Eq, Tlist (Eq, Tint Eq), Tint Eq)) ([1; 2; 3], 0)
```

- 每个构造子的结果都可以取任意类型参数。#footnote[译注　这两条在原文 PDF 中被右页边距截断，视觉上截于“We enlarge the domain of e”和“But require a proof evidence / holds to restrict the possibl”（PDF 文本层中分别为 `eac` 和 `possible`），原意即“扩大每个构造子的定义域（结果范围）”“但要求提供（相等）成立的证明，以限制可能的值”。此处按上下文意译。]
- 构造子要求额外传入一个类型相等的证明，从而_限制实际可构造的值_。

#slide-hdr[*把 GADT 归约为类型相等（以及存在类型）*]

所有 GADT 都可以借助这一个表示类型相等的 GADT 来编码。
```ocaml
type ('a, 'b) eq = Eq : ('a, 'a) eq
```
例如，泛型编程可以重新定义如下：
```ocaml
type 'a ty =
  | Tint  : ('a, int) eq -> 'a ty
  | Tlist : ('a, 'b list) eq * 'b ty -> 'a ty
  | Tpair : ('a, ('b * 'c)) eq * 'b ty * 'c ty -> 'a ty
```
这个声明不是 GADT，只是一个存在类型！其中 `Tint Eq` 分支也可以分两步写成 `Tint p` 分支。
```ocaml
let rec to_string : type a. a ty -> a -> string = fun t x -> match t with
  | Tint Eq -> string_of_int x
  | Tint p -> let Eq = p in string_of_int x
  | Tlist (Eq, l) -> ...
  | Tpair (Eq, a, b) -> ...
```
- 模式 `Tint Eq` 相当于先匹配 `Tint p`（普通的 ADT 匹配），再对 `p` 进行一次 GADT 匹配。
- `let Eq = p in ..` 在当前分支中引入类型等式 $a = italic("int")$。

#slide-hdr[*GADT 的形式化*]

我们可以用类型相等扩展 System #sf[F] 来编码 GADT。

类型相等在 System #sf[F] 中_无法_编码（但在 $sans(F)^omega$ 中可以）：它们带来了额外的东西，即类型上下文中的_局部等式_。

我们把 $(tau_1, tau_2) space italic("eq")$ 写作 $tau_1 tilde tau_2$。

考虑以下两个表达式的类型检查。
$
  E[sans("let") x : tau_1 tilde tau_2 = M_3 sans("in") M] #h(4em) E[lambda x : tau_1 tilde tau_2. M]
$
- 检查 $M$ 时可以假设 $tau_1 tilde tau_2$，即类型 $tau_1$ 和 $tau_2$ 等价，因此可以在 $M$ 内部进行类型转换。
- 检查 $E$ 和 $M_3$ 时没有这一假设。#footnote[译注　原文此处作 $M_0$，上式中作 $M_3$。]
- 从等式得到的信息仅在其静态作用域内有效，不能用于外围上下文或程序后续的执行过程。

#slide-hdr[*Fc（简化版）* #h(1fr) *_为 System #sf[F] 添加 equality coercions_*]

#grid(columns: (1fr, 1.2fr), column-gutter: 1em,
[
  类型
  $ tau ::= dots | tau_1 tilde tau_2 $
  表达式
  $ M ::= dots | gamma triangle.stroked.l M | gamma $
  coercion 是一等项，可以作用于其他项。
],
[
  每个 coercion 都给出两个类型等价的证据：
  #grid(columns: 3, column-gutter: 0.8em, row-gutter: 0.5em, align: (right, left, left),
    $gamma ::=$, $x$, [证据变量#footnote[译注　原文此处写作 $alpha$（“变量”）；按下文，证据由 $lambda x : tau_1 tilde tau_2. M$ 中的项变量 $x$ 绑定，故改为 $x$。]],
    $|$, $chevron.l tau chevron.r$, [自反性],
    $|$, $sans("sym") gamma$, [对称性],
    $|$, $gamma_1; gamma_2$, [传递性],
    $|$, $gamma_1 -> gamma_2$, [函数类型的 coercion],
    $|$, $sans("left") gamma$, [左投影],
    $|$, $sans("right") gamma$, [右投影],
    $|$, $forall alpha. gamma$, [类型泛化],
    $|$, $gamma @ tau$, [类型实例化])
])
类型规则：
#rules(
  rule(name: "Coerce", $Gamma tack M : tau_1$, $Gamma tack gamma : tau_1 tilde tau_2$,
    $Gamma tack gamma triangle.stroked.l M : tau_2$),
  rule(name: "Coercion", $Gamma forces gamma : tau_1 tilde tau_2$,
    $Gamma tack gamma : tau_1 tilde tau_2$),
  text(fill: luma(130), rule(name: "Coabs", $Gamma, x : tau_1 tilde tau_2 tack M : tau$,
    $Gamma tack lambda x : tau_1 tilde tau_2. M : tau_1 tilde tau_2 -> tau$)),
)

#slide-hdr[*Fc（简化版），coercion 的类型规则*]
#let hl(x) = box(fill: rgb("#c8f5c8"), inset: 3pt, x)
#rules(
  rule(name: "Eq-Hyp", $y : tau_1 tilde tau_2 in Gamma$, $Gamma forces y : tau_1 tilde tau_2$),
  rule(name: "Eq-Ref", $Gamma tack tau$, $Gamma forces chevron.l tau chevron.r : tau tilde tau$),
  rule(name: "Eq-Sym", $Gamma forces gamma : tau_1 tilde tau_2$,
    $Gamma forces sans("sym") gamma : tau_2 tilde tau_1$),
  rule(name: "Eq-Trans", $Gamma forces gamma_1 : tau_1 tilde tau$,
    $Gamma forces gamma_2 : tau tilde tau_2$, $Gamma forces gamma_1; gamma_2 : tau_1 tilde tau_2$),
)
#rules(
  rule(name: "Eq-Arrow", $Gamma forces gamma_1 : tau'_1 tilde tau_1$,
    $Gamma forces gamma_2 : tau_2 tilde tau'_2$,
    $Gamma forces gamma_1 -> gamma_2 : tau_1 -> tau_2 tilde tau'_1 -> tau'_2$),
  hl(rule(name: "Eq-Left", $Gamma forces gamma : tau_1 -> tau_2 tilde tau'_1 -> tau'_2$,
    $Gamma forces sans("left") gamma : tau'_1 tilde tau_1$)),
  hl(rule(name: "Eq-Right", $Gamma forces gamma : tau_1 -> tau_2 tilde tau'_1 -> tau'_2$,
    $Gamma forces sans("right") gamma : tau_2 tilde tau'_2$)),
)
#rules(
  rule(name: "Eq-All", $Gamma, alpha forces gamma : tau_1 tilde tau_2$,
    $Gamma forces forall alpha. gamma : forall alpha. tau_1 tilde forall alpha. tau_2$),
  rule(name: "Eq-Inst", $Gamma forces gamma : forall alpha. tau_1 tilde forall alpha. tau_2$,
    $Gamma tack tau$,
    $Gamma forces gamma @ tau : [alpha |-> tau] tau_1 tilde [alpha |-> tau] tau_2$),
)
#hl[只有当类型构造子是_单射_时，才能从它构造的两个类型相等反推出相应的参数相等。]

#slide-hdr[*语义*]
- coercion 只携带类型信息，应当在运行时擦除。
- coercion 不应妨碍可约式的归约。
- 在 Fc 中，总可以用以下归约规则把 coercion 推入项的内部。#footnote[译注　原文第三条右端作 $gamma_1; gamma_2$。按 #rule-name("Eq-Trans") 的复合次序，应先施加内层的 $gamma_2$，再施加外层的 $gamma_1$。]
  $
    (gamma triangle.stroked.l V_1) space V_2 & --> sans("right") gamma triangle.stroked.l (V_1 space (sans("left") gamma triangle.stroked.l V_2)) \
    (gamma triangle.stroked.l V) space tau & --> (gamma @ tau) triangle.stroked.l (V space tau) \
    gamma_1 triangle.stroked.l (gamma_2 triangle.stroked.l V) & --> (gamma_2; gamma_1) triangle.stroked.l V
  $
- 若在尚未获得相等证据时就进入抽象体归约，就可能试图对 $lambda x : sans("int") tilde sans("bool"). M$ 的抽象体 $M$ 求值。例如，$M = italic("not") space (x triangle.stroked.l 0)$ 用证据 $x$ 把整数零转换为布尔类型，再对它取反。这个项在上述上下文中是良类型的。#footnote[译注　原文在抽象中省略了证据变量，并在 coercion 的位置写了目标类型 $sans("bool")$。此处按前面的规则写出证据。]
- 在按值调用中，抽象 $lambda x : tau_1 tilde tau_2. M$ 会暂停 $M$ 的求值。把该抽象应用于证据 $gamma$ 后，才继续对代换后的函数体 $[x |-> gamma] M$ 求值。#footnote[译注　原文将恢复求值的应用写为 $M triangle.stroked.l gamma$。这里按 #rule-name("Coabs") 的结论改为将该抽象应用于证据 $gamma$。]
  其他求值策略也必须遵守这一限制。
- _编译时_仍可进行完全归约，遇到卡住的程序时，把相应的分支视为死分支即可。

#slide-hdr[*类型可靠性* #h(1fr) *_语法证明_*]

在带显式 coercion 的系统中，证明主体归约和进展性便可得到类型可靠性。

下面两条擦除规则体现了一个重要而不直观的区别。
$
  gamma triangle.stroked.l M & quad "擦除为" quad M \
  gamma & quad "擦除为" quad diamond
$
这就是所谓的“coercion 携带 0 比特信息”。运行时无须传递证据的内容，但 coercion 对归约时机的限制仍然有效。

表达式与类型规则。
#rules(
  text(fill: luma(130), rule(name: "Coerce", $Gamma tack M : tau_1$,
    $Gamma tack diamond : tau_1 tilde tau_2$, $Gamma tack M : tau_2$)),
  rule(name: "Coercion", $Gamma forces tau_1 tilde tau_2$,
    $Gamma tack diamond : tau_1 tilde tau_2$),
  rule(name: "Coabs", $Gamma, x : tau_1 tilde tau_2 tack M : tau$,
    $Gamma tack lambda x : tau_1 tilde tau_2. M : tau_1 tilde tau_2 -> tau$),
)

#slide-hdr[*类型可靠性* #h(1fr) *_语法证明_*]

Sulzmann et al. 提出在 System #sf[F] 中加入类型相等约束，并给出了形式化定义。

Scherer 和 Rémy 说明了即便某些假定的类型等式可能没有证据，仍可恢复强归约和合流性。

#slide-hdr[*类型可靠性* #h(1fr) *_语义证明_*]

equality coercions 构成了描述类型转换的一个小型逻辑系统。

类型转换可以用更多的操作来丰富。

Crétin 和 Rémy 引入了一种非常一般的 coercion 形式。

类型可靠性证明变得过于繁琐，难以用语法方法完成。

于是改用语义证明，把类型解释为项的集合（这一技术类似于一元逻辑关系）。

#slide-hdr[*类型检查 / 推断*]

有了显式 coercion，类型完全由表达式决定。

然而，用户更希望 #rule-name("Coerce") 的应用是隐式的。

于是类型变得有歧义：当离开一个等式的作用域时，应当使用等价形式中的哪一种？

这必须由上下文（包括返回类型）来决定，并需要额外的类型标注：
```ocaml
let rec eval : type a . a expr -> a = fun x -> match x with
  | Int x          -> x  (* x : int，但 a = int，应按 x : a 返回吗？ *)
  | Zerop x        -> eval x > 0
  | If (b, e1, e2) -> if eval b then eval e1 else eval e2
```
在 ML 中，类型标注必须指明以下两点。
- 上下文的类型。
- 哪些数据类型需要按 GADT 的规则来检查。

在 Coq 中，必须为模式匹配标注返回类型。

#slide-hdr[*类 ML 语言中带 GADT 的类型推断*]

Simonet 和 Pottier 为类 ML 语言给出了带一般类型约束的 GADT 类型推断的一种表述。

Pottier 和 Régis-Gianas 提出了一种分层方法，以便更好地把约束从 GADT 上下文的外部传播到内部。

Vytiniotis et al. 提出了 Haskell 所用的 outside-in 方法，它规定类型信息只能从外部流入 GADT 上下文。

Garrigue 和 Rémy 提出了 OCaml 所用的 ambivalent types 概念，借此缩小必须视为有歧义的类型出现位置的范围，并要求在这些位置显式标注类型。
