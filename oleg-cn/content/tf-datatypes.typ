#import "../common.typ": *

= 代数数据类型与模式匹配 <oleg-tf-datatypes>

#note[原文：#link("https://okmij.org/ftp/tagless-final/datatypes.html")[Algebraic Data Types and Pattern-Matching]，作者最后更新于 2024 年 2 月 14 日。]

怎样嵌入代数数据类型，又怎样用模式匹配对它们作（递归）处理？我们给出一种系统的方法，并以和类型以及积的递归和（严格的树与惰性的树）为例加以说明。这个方法保留了 tagless-final 风格的所有优点，特别是多重解释：同一个 DSL 项，既可以严格求值，也可以非严格求值，还可以美化打印成 OCaml 代码或 Lua 代码。这样一来，实际上就能写出带模式匹配而且类型安全的 Lua 代码。另一个应用，是考察在按值调用、按名调用和按需调用下，用右 fold 模拟左 fold 的效率。

== 引言

讲 tagless-final 嵌入 DSL 的例子，大多围绕带数和函数的语言，偶尔以特设的方式加上数组和列表。然而，人们也许想嵌入带元组、和类型（比如 `option`，又名 `Maybe`）以及各种树的语言。与其为每种具体的数据类型从头设计，不如套用一般的方法，几乎机械地完成。这样一般而又方便的配方，至今还没有。

以 tagless-final 风格嵌入 ADT 的例子很少见，因为说到 ADT，总会想到模式匹配，这正是 ADT 最大的魅力；而大家都知道，在 tagless-final 风格中作模式匹配很别扭。至少我原来是这么认为的。

本文用一种#emph[系统的]方法，嵌入带 ADT 的语言，并用模式匹配作递归处理（构造、变换、消费）。主要的想法是，用元语言中的模式匹配，来表示对象语言（DSL）中的模式匹配。如果元语言是 OCaml，用 `function`（或 `match`）对对象项作模式匹配，就相当方便。

以 tagless-final 风格表示数据类型，原则上并不困难。其原理可以追溯到 Gödel 的 System T，它嵌入了自然数（Peano 数）数据类型，带有构造子 `0` 和 `S`——而且重要的是，还有解构子：递归子 `R`。下一个里程碑是 Böhm 和 Berarducci 的工作，它表明每个严格正的数据类型都可以在纯的有类型多态 lambda 演算（System F）中忠实地表示，构造和解构都包括在内。

问题在于嵌入是否方便，即在元语言中，是否方便表示对象语言（DSL）数据类型的构造和解构。（对 Böhm–Berarducci 编码来说，另一个大问题是性能。）元语言也许有方便的模式匹配语法糖（比如 `case` 或 `match`），但不能用在嵌入式 DSL 的项上，因为这些项的编码可能是函数，也可能是字符串。一般来说，编码的细节是看不见的，只能使用所提供的构造函数和解构函数。如果用赤裸裸的“函数式”（applicative）风格来解构 DSL 数据类型，代码很快就会变得相当丑陋。事后看来很明显，这一切都取决于怎样设计数据类型的操作，特别是解构子。元语言的模式匹配语法糖终究还是可以用的。有点讽刺的是，关键的想法来自 Böhm 和 Berarducci 的论文（这篇论文是许多洞见的来源）。

=== 参考文献

William W. Tait: Intensional Interpretations of Functionals of Finite Type I. Journal of Symbolic Logic, 1967, v32, N2, pp. 198--212 \
Gödel System T 的现代表述

#link("https://okmij.org/ftp/tagless-final/course/Boehm-Berarducci.html")[Beyond Church encoding]（已收入本文集的《超越 Church 编码：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构》）：代数数据类型与多态 lambda 项的 Böhm–Berarducci 同构

== 基本 DSL

先从基本 DSL 开始，以后再用数据类型扩展它。为了便于讲解，它非常简朴，只有整数和递归函数。带一等函数的 DSL 之前已经介绍过许多次了。这一次，为了换换花样，也为了简单，嵌入的是二等函数。语言由下面的签名定义：

```ocaml
module type basic = sig
  type 'a repr
  val int : int -> int repr
  val (+) : int repr -> int repr -> int repr
  val recfun : (('a repr -> 'b repr) -> 'a repr -> 'b repr) ->
    ('a repr ->'b repr)

  type 'a obs
  val observe : 'a repr -> 'a obs
end
```

读过其他 tagless-final 教程的人，但愿能看懂这个签名。下面是 `basic` 的示例项，两个函数和一个函数应用，可以帮助理解这门语言。

```ocaml
module ExBasic(S:basic) = struct
  open S
  let tf1 = recfun @@ fun self x -> x + int 1
  let tf2 = recfun @@ fun self x -> self (x + int 1)
  let r1 = tf1 (int 3)
end
```

函数 `tf2` 不终止：我们还没有条件式。

`basic` 语言最直接的解释器是元循环求值器（称为 `ES`）：把 `'a repr` DSL 项映射为类型为 `'a` 的 OCaml 项，把 DSL 运算（加法）映射为 OCaml 的加法。这个求值器平凡得几乎不值一提：需要的话请看附带的源代码。它把示例项 `r1` 求值为 `4`。

tagless-final 风格的一个特征是多重解释：以（许多）不同的方式解释同一个 DSL。例如，我们还可以定义一个惰性求值器：

```ocaml
module EL = struct
  type 'a repr = unit -> 'a
  let (+) = fun x y -> fun () -> Stdlib.(+) (x ()) (y ())
  ...
  type 'a obs = 'a
  let observe : 'a repr -> 'a obs = fun x -> x ()
end
```

目前它与严格的 `ES` 等价。另一种不同的求值器是（美化）打印器。例如，我们可以把 DSL 项打印为 OCaml 代码：

```ocaml
module PPO = struct
  type 'a repr = string
  let int : int -> int repr = string_of_int

  let (+) = Printf.sprintf "(%s + %s)"
  ...
  type 'a obs = string
  let observe : 'a repr -> 'a obs = Fun.id
end
```

用这个解释器，同一个示例项 `r1` 现在求值为字符串

```ocaml
let rec fn_1 x_2 = (x_2 + 1) in fn_1 (3)
```

OCaml 解释器把它求值为 `4`（与 `ES` 解释器直接给出的结果相同）。

显示 DSL 项的方式有很多。例如，可以把它们美化打印为 Lua 代码，实际上就得到了一个把 DSL 编译到 Lua 的编译器。这要麻烦得多：Lua 是面向语句的语言，像 C 或 Pascal 一样，区分表达式（产生值）和语句（不产生值）。

```ocaml
module PPL = struct
  type 'a repr = (string -> string) -> string
  type 'a obs = string
  ...
end
```

用 `PPL` 解释器，同一个示例项 `r1` 现在被观察为

```lua
local function fn_1 (x_2) return (x_2 + 1)
end
print(fn_1(3))
```

执行时，这段 Lua 代码如预期地打印出 4。

下面几节用数据类型扩展 `basic` 语言，给出构造和处理它们的例子。四个解释器（两个求值器 `ES` 和 `EL`，以及两个美化打印器 `PPO` 和 `PPL`）也相应地扩展。

=== 版本

当前版本为 2024 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/adts.ml")[`adts.ml`]（21K） \
本文附带的完整代码

== 简单的和类型：三值逻辑值

怎样系统地嵌入带数据类型的语言，现在用例子来介绍。第一个例子是简单的和数据类型。为了更有趣些，不妨试试三元的和：三值逻辑值（trilean），或者说符号数据类型。于是定义 `trilean` 语言，它在 `basic` 之上扩展了三值逻辑值的（抽象）类型及其构造子和解构子。

```ocaml
module type trilean = sig
  include basic

  type trilean                         (* 抽象的 *)
  type trilean_shape = Neg | Zero | Pos

  val con : trilean_shape -> trilean repr (* 一般构造子 *)
  val compare : int repr -> trilean repr  (* 特定构造子 *)
  val decon : trilean repr -> (trilean_shape -> 'w repr) -> 'w repr
  val failure : string -> 'w repr
end
```

这个签名还引入了三值逻辑值的#emph[形状]。由于三值逻辑值是简单的和类型，它的形状同样是和类型，给各可选项起了名字。（下一节将看到，一般来说数据类型与其形状类型大不相同。）必须强调，`trilean` 的 DSL 实现是隐藏的：`trilean` 可以是 ADT，也可以用别的东西实现（两种例子后面都有）。不过，`trilean_shape` 是这个对象语言数据类型的#emph[元语言视图]。一般构造子 `con` 把具体的、显式的 `trilean_shape` #emph[反射]为一个不透明的 DSL 项：换句话说，它构造 DSL 数据类型的值，全部三个值。解构子从字面上说就是其逆：它把（抽象的）DSL 项具体化为具体的形状，以便分析。Böhm–Berarducci 的一般方法会为解构子推导出下面的纯 lambda 项：

```ocaml
val decon' : trilean repr ->
   on_neg:(unit -> 'w) -> on_zero:(unit -> 'w) -> on_pos:(unit -> 'w) -> 'w
```

也就是说，`decon'` 接受三个函数（“处理器”），并根据被解构的项属于三值中的哪一种，调用其中之一。我们的 `decon` 是它的 De Morgan 对偶，把积表示为“取否定”的和：

```
(not A) * (not B) * (not C) = not (A + B + C)
```

其中 `A`、`B`、`C` 是类型，`not X = X -> F`。

来看看处理三值逻辑值有多方便。三值逻辑值是和类型，有了它就能作条件处理，从而写出有用的递归函数：

```ocaml
module Ex3(S:trilean) = struct
   open S

   let sumtorial = recfun @@ fun self n ->
   decon (compare n) @@ function
   | Zero -> int 0
   | Pos  -> n + self (n + int (-1))
   | Neg  -> failure "neg"

   (* 这实际上是一个 DSL 宏 *)
   let not x = decon x @@ function
   | Pos  -> con Neg
   | Neg  -> con Pos
   | Zero -> con Zero

   let r1 = sumtorial (int 5)
   let r2 = not (compare ((sumtorial (int 1)) + int (-2)))
end
```

诀窍就清楚了：有些项本质上属于 DSL 的数据类型，有了解构子和显式的 OCaml 数据类型 `trilean_shape`，对它们也能使用 OCaml 的模式匹配语法。确切地说，我们是对#emph[具体化]了的 DSL 项使用 OCaml 的模式匹配，而它们是 OCaml 数据类型的值。

要真正运行这个例子，需要 `trilean` 语言的解释器。对于元循环解释器 `ES3`（`basic` 求值器 `ES` 的扩展），`trilean` 的实现也选元循环的：就是 `trilean_shape` 本身。

```ocaml
module ES3 = struct
  include ES
  type trilean_shape = Neg | Zero | Pos
  type trilean = trilean_shape

  let con = Fun.id
  let decon = fun x k -> k x
  let compare : int repr -> trilean repr = fun x ->
    if x > 0 then Pos else if x = 0 then Zero else Neg
  ...
end
```

`Ext` 的示例 `r1` 求值为 15。#footnote[译注　原文如此，应指 `Ex3` 的示例 `r1`。]

惰性解释器换一种方式，用整数来实现三值逻辑值。没有别的理由，只是因为可以这么做。

```ocaml
module EL3 = struct
  include EL
  type trilean_shape = Neg | Zero | Pos
  type trilean = int

  let con : trilean_shape -> trilean repr = function
    | Neg  -> int (-1)
    | Zero -> int 0
    | Pos  -> int 1

  let decon : trilean repr -> (trilean_shape -> 'w repr) -> 'w repr = fun x k -> fun () ->
      match x () with
      | 0 -> k Zero ()
      | n when n > 0 -> k Pos ()
      | _  -> k Neg ()

  let compare : int repr -> trilean repr = Fun.id
  ...
end
```

尽管三值逻辑值的表示不同，DSL 代码（例子 `Ex3`）却无从知道，因为 `trilean` 是抽象的。因此 `EL3` 也可以解释例子 `Ex3`，结果与 `ES3` 相同。

美化打印器也同样用有符号整数来表示三值逻辑值：`PPO3` 用于 OCaml 美化打印器，`PPL3` 用于 Lua 美化打印器。后者要麻烦得多：Lua 中的 `if ... then ... else ... end` 是一个语句，不能产生值。详情请看附带的源代码。下面是 `PPO` 对 `Ex3` 的示例 `r2` 求值的结果：

```ocaml
begin match (let rec fn_9 x_10 =
begin match x_10 with
| 0 -> 0
| n when n > 0 -> (x_10 + (fn_9 ((x_10 + -1))))
| _  -> failwith "neg"
end in fn_9 (1) + -2) with
| 0 -> 0
| n when n > 0 -> -1
| _  -> 1
end
```

以及 `PPL` 的结果：

```lua
local function fn_7 (x_8) local temp_9 = x_8
if temp_9 > 0 then return (x_8 + fn_7((x_8 + -1))) elseif temp_9 == 0 then return 0 else error("neg") end
end
local temp_6 = (fn_7(1) + -2)
if temp_6 > 0 then print(-1) elseif temp_6 == 0 then print(0) else print(1) end
```

=== 版本

当前版本为 2024 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/adts.ml")[`adts.ml`]（21K） \
本文附带的完整代码

== 树

逻辑上，下一步是给我们的 DSL 添加简单的积，即元组。有了元组，就能编写带多个参数的递归函数。不过，元组是非常简单的扩展，比和类型还简单，留给读者作练习。

下面直接跳到 ADT 典型而有趣的情形：积的递归和，即树。嵌入的思路与三值逻辑值相同，乍看之下似乎很直接：

```ocaml
module type tree = sig
  include trilean

  type 'a tree

  type 'a tree_shape =
    | Leaf of 'a repr
    | Node of 'a tree repr * int repr * 'a tree repr

  val con3   : trilean_shape -> trilean repr
  val decon3 : trilean repr -> (trilean_shape -> 'w repr) -> 'w repr

  val con   : 'a tree_shape -> 'a tree repr
  val decon : 'a tree repr -> ('a tree_shape -> 'w repr) -> 'w repr
end
```

这里在 `trilean` 语言中添加了树这个抽象数据类型（还擅自让它以叶子值的类型为参数）。形状数据类型说明了它究竟是什么样的树：节点上是整数、叶子类型为 `'a` 的二叉树。一般构造子 `con` 和解构子 `decon` 在树与形状之间转换。（三值逻辑值的构造子和解构子改名为 `con3` 和 `decon3`。）

仔细观察 `'a tree_shape` 就会发现，它是#emph[非递归的]。树固然是递归的（归纳的）数据类型，它的形状视图却不是。`tree_shape` 只揭示树的“表层”形状（可以说是展开一次），而不是完整的形状。这种单次展开正是 Böhm 和 Berarducci 论文的洞见。

定义了 `tree` DSL 之后，来看看怎样编写处理树的 DSL 程序。

```ocaml
module ExT(S:tree) = struct
  open S
  let leaf x     = Leaf x |> con
  let node l x r = Node (l,x,r) |> con

  let t1 = node (leaf (con3 Zero)) (int 3) (leaf (con3 Pos))
  let t2 = node t1 (int 4) t1

  let complete = recfun @@ fun complete n ->
    decon3 (compare n) @@ function
      | Zero -> con (Leaf (con3 Pos))
      | Pos  -> node (complete (n + int (-1))) n (complete (n + int (-1)))
      | Neg  -> node (complete n) n (complete n)

  let not = ... (* 借用 Ex3 中的 not *)

  let incr = recfun @@ fun incr t ->
    decon t @@ function
      | Leaf n -> leaf (not n)
      | Node (l,n,r) -> node (incr l) (n + (int 1)) (incr r)

  let sum = recfun @@ fun sum t ->
    decon t @@ function
    | Leaf n -> begin decon3 n @@ function
        | Zero | Pos -> int 0 | _ -> int (-1)
        end
    | Node (l,n,r) -> sum l + n + sum r

  let r1 = sum t2
  let r2 = t2 |> incr |> sum
  let r3 = complete (int 2) |> incr |> sum
end
```

用便利“宏” `leaf` 和 `node`，很容易构造 `t1` 和 `t2` 这样的示例树。也可以用程序构造树：`complete n` 构建一棵深度为 `n`、叶子为三值逻辑值的完全二叉树。深度 `n` 可以为负，这时得到一棵无限的树（用惰性解释器，确实可以构造它、处理它）。函数 `incr` 是树的变换器：重建一棵树，节点值加一，叶子值取反。最后，`sum` 是树的消费者，把节点值和叶子值加起来。示例项 `r3` 就是由生产者、变换器和消费者组成的流水线。处理树的 DSL 代码自始至终都依靠模式匹配。多亏了 `tree_shape`，DSL 的模式匹配几乎和 OCaml 的一样方便。

树 DSL 的元循环解释器 `ES3T`（`ES3` 的扩展）

```ocaml
module ES3T = struct
  include ES3
  let con3   = con
  let decon3 = decon

  type 'a tree =
    | L of 'a repr
    | N of 'a tree repr * int repr * 'a tree repr

  type 'a tree_shape =
    | Leaf of 'a repr
    | Node of 'a tree repr * int repr * 'a tree repr

  let con   : 'a tree_shape -> 'a tree repr = function
    | Leaf n -> L n
    | Node (l,n,r) -> N (l,n,r)

  let decon : 'a tree repr -> ('a tree_shape -> 'w repr) -> 'w repr = function
    | L n -> fun k -> k (Leaf n)
    | N (l,n,r) -> fun k -> k (Node (l,n,r))
end
```

清楚地显示了树与其形状之间的区别：前者是递归的（归纳的）数据类型，后者则不是。解构子把树“展开”，但只展开一次；构造子 `con` 再把它“卷”回去。现在我们可以运行 DSL 代码 `ExT` 了；例如，`r3` 求值为 `3`。

惰性求值器同样直接：

```ocaml
module EL3T = struct
  include EL3

  type 'a tree =
    | L of 'a repr
    | N of 'a tree repr * int repr * 'a tree repr

  type 'a tree_shape =
    | Leaf of 'a repr
    | Node of 'a tree repr * int repr * 'a tree repr
  ...
end
```

这里让 `tree` 本身以及它的节点值和叶子值都是非严格的。本来也可以让树在叶子上严格（把 `L of 'a repr` 换成 `L of 'a`），或者在节点值上严格，或者两者都严格。`EL3T` 求值器同样能很好地解释示例代码 `ExT`，结果也相同。它的本领还不止于此：可以构造带有无限分支的树，变换它，并作有意义的处理（求从根到树的最短路径的长度）。附带的代码给出了完整的例子。只要树中至少有一条有限路径，程序就会终止并返回其长度。例子原样使用了 `ExT` 中的构造子 `complete`：`complete (int (-1))` 并不发散，而是真的产生一棵无限的树。因此，严格性不是 DSL 的性质，而是解释器的性质。同一段 DSL 代码可以用不同的方式解释，这正是 tagless-final 方法的特征。

DSL 代码也可以解释成代码的打印形式，可以是 OCaml（用 `PPO3T`）或 Lua（用 `PPL3T`）：见源代码。例如，下面是 `ExT` 的示例项 `r3` 打印成 Lua 的样子：

```lua
local function fn_41 (x_42) local temp_50 = x_42
if temp_50.left then return ((fn_41(temp_50.left) + temp_50.nv) + fn_41(temp_50.right)) else local temp_51 = temp_50.leaf
if temp_51 > 0 then return 0 elseif temp_51 == 0 then return 0 else return -1 end end
end

local function fn_43 (x_44) local temp_48 = x_44
if temp_48.left then return {left=fn_43(temp_48.left); nv=(temp_48.nv + 1); right=fn_43(temp_48.right)} else local temp_49 = temp_48.leaf
if temp_49 > 0 then return {leaf=-1} elseif temp_49 == 0 then return {leaf=0} else return {leaf=1} end end
end

local function fn_45 (x_46) local temp_47 = x_46
if temp_47 > 0 then return {left=fn_45((x_46 + -1)); nv=x_46; right=fn_45((x_46 + -1))} elseif temp_47 == 0 then return {leaf=1} else return {left=fn_45(x_46); nv=x_46; right=fn_45(x_46)} end
end

print(fn_41(fn_43(fn_45(2))))
```

把它与项 `r3` 本身比较一下，可以说，现在能用模式匹配来编写 Lua 代码了，而且类型安全。

=== 版本

当前版本为 2024 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/adts.ml")[`adts.ml`]（21K） \
本文附带的完整代码

== 代数数据类型与严格性的度量

许多 DSL 处理的不仅是整数、浮点数或字符串，还有元组、option、记录、数组、列表之类的复合数据类型。它们同样可以用 tagless-final 风格表示。数组很直接：只需仿照 OCaml 的 Array 模块，引入操作 `make`、`length`、`get` 和 `set`。代数数据类型更有趣：不仅要能构造它们，还要能解构它们，即作模式匹配。带代数数据类型的程序设计语言通常有专门的模式匹配语法。在嵌入式 DSL 中重现这样的语法糖很困难，但如果宿主语言的表达能力足够强，也并非不可能。本文给出了这样的例子，引入一个带列表的 eDSL，并用它写出基于模式匹配的标准列表处理。列表是代数数据类型的原型例子，涵盖了元组（即积）、变体（即和）以及递归。

tagless-final 风格容许多重解释，这里就给出列表的几种解释：严格的、非严格的和惰性的（记忆化的）。此外还定义了“操作计数”解释器，统计 cons/闭包的构造和解构次数。然后考察用右 fold 模拟左 fold 的效率如何，回答左 fold 是否多余的问题。答案是否取决于列表的严格性和求值策略（按名调用、按值调用还是按需调用）？按需调用的分析尤其棘手，所以任何确凿的计数都是受欢迎的。在下一篇文章中，我们扩展计数，不仅报告 cons/闭包分配的总量，还报告峰值/平均分配率：即算法的空间复杂度。我们用扩展后的计数来验证不同策略中的融合，并检验 zip 能否以时间和空间上都高效的方式用 fold 表达。

基础是十年前介绍过的最简单的 EDSL，只带函数和整数算术。它嵌入在 OCaml 中，由下面的签名定义。这个 EDSL 原本是用来说明各种求值策略的：按值调用、按名调用和按需调用。为了有这样的一般性，引入了 DSL 函数的抽象类型 `('a,'b) arrow`（通常宿主语言的箭头类型构造子就够了）。

```ocaml
module type EDSL = sig
  type 'a exp               (* 项的表示 *)
  type ('a,'b) arrow            (* 箭头类型 *)

  val int : int -> int exp
  val (+) : int exp -> int exp -> int exp
  val (-) : int exp -> int exp -> int exp

  val lam : ('a exp -> 'b exp) -> ('a,'b) arrow exp
  val (/) : ('a,'b) arrow exp -> ('a exp -> 'b exp) (* 应用 *)
end
```

作为语法糖，我们为嵌入式语言引入 let 表达式（不要与 OCaml 的 `let` 混淆），以及经常出现的两参数 eDSL 函数（它应该会让人想起 `zip_with`）：

```ocaml
let (let-) : 'a exp -> ('a exp -> 'b exp) -> 'b exp = fun e body ->
  lam body / e

let lam2 : ('a exp -> 'b exp -> 'c exp) -> ('a,('b,'c)arrow)arrow exp =
  fun f -> lam @@ fun x -> lam @@ fun y -> f x y
```

这两个定义是泛型的，适用于 `EDSL` 的任何实现。也许有人会问，`let-` 是否只是反向应用：`fun e body -> body e`。并不完全是：正如我们后面会看到的，这取决于解释器/求值策略。

现在扩展 EDSL，添加嵌入式语言的列表类型 `'a list` 以及人们熟悉的列表构造子 `nil` 和 `cons`：

```ocaml
type +'a list                          (* EDSL 的表类型 *)

val nil  : 'a list exp
val cons : 'a exp -> 'a list exp -> 'a list exp
```

也就是说，eDSL 的列表要么由 `nil` 构造，要么由 `cons` 构造；后者要求第二个参数是一个已经构造好的列表。然而这只是列表的标准归纳定义的一部分。第二部分说，列表#emph[只能]用 `nil` 和 `cons` 构造。操作 `decon`（我们期望并假定它是全的）以构造性的方式说出了这一点：对任何列表 `l`，它都确切地告诉我们构建它时用的是哪个构造子，`nil` 还是 `cons`；如果是 `cons`，还给出该构造子所用的参数。

```ocaml
val decon : 'a list exp -> 'w exp -> ('a exp -> 'a list exp -> 'w exp) -> 'w exp
```

它应当满足等式

```ocaml
decon onnil oncons nil === onnil           decon onnil oncons (cons x l) === oncons x l
```

这个解构子称为“惰性的”。甚至可以把它定义为下面这样，来强调惰性：

```ocaml
val decon : 'a list exp -> (unit -> 'w exp) -> ('a exp -> 'a list exp -> 'w exp) -> 'w exp
```

但这并不必要。另一种写解构子的方式是依靠宿主语言的 option 和元组（如果有的话）：

```ocaml
val decon : 'a list exp -> ('a exp * 'a list exp) option
```

这一种称为严格的，理由讲到签名的实现时就会清楚。它的定义等式是

```ocaml
decon nil === None                         decon (cons x l) === Some (x,l)
```

最后，还需要归纳原理：如果能处理 `nil`，并且在假定能处理 `l` 的前提下能处理 `cons x l`，那么就能处理任何列表。一句话，需要 `fold`。这里不把它作为 eDSL 原语引入，而是提供编写它的工具，因为下面要考察不同的 fold。于是，把递归作为原语引入，有了它和 `decon`，就能编写各种 fold 以及所有其他的列表处理操作。

```ocaml
val fix : (('a,'b)arrow exp -> ('a,'b)arrow exp) -> ('a,'b)arrow exp
```

EDSL 就这样定义好了，我们可以试着编写列表处理函数。第一个是 `map`；提醒一下，在 OCaml 中它可以定义为

```ocaml
let map : ('a -> 'b) -> 'a list -> 'b list = fun f lst ->
  let rec loop l = match l with
  | []   -> []
  | h::t -> f h :: loop t
  in loop lst
```

在我们的 EDSL 中，它写成下面这样（使用惰性的 `decon`）：

```ocaml
let map : ('a,'b)arrow exp -> 'a list exp -> 'b list exp = fun fexp lst ->
  let- f = fexp in
  let loop = fix @@ fun loop -> lam @@ fun l ->
    decon l
      nil
      (fun h t -> cons (f / h) (loop / t))
  in loop / lst
```

使用严格的 `decon`，与 OCaml 的 `map` 代码就更相似了：

```ocaml
let map : ('a,'b)arrow exp -> 'a list exp -> 'b list exp = fun fexp lst ->
  let- f = fexp in
  let loop = fix @@ fun loop -> lam @@ fun l ->
    match decon l with
    | None       -> nil
    | Some (h,t) -> cons (f / h) (loop / t)
  in loop / lst
```

我们甚至可以使用模式匹配。读者也许已经注意到，我们 EDSL 的 `map` 实际上是一个带两个参数的 OCaml 函数：也就是说，对 EDSL 而言它是一个宏。`map` 的这种宏形式用起来更方便（需要的话，可以用 `lam2` 把它转换为 EDSL 函数）。不过必须意识到，它的第一个参数 `fexp` 是 EDSL 表达式，在循环中会多次使用。因此最好用 `let-` 共享它（如果 EDSL 的解释器支持共享的话：正如我们将看到的，有些解释器不支持）。

另外几个例子：`append`、左 fold 和右 fold，以及 `zip_with`（在 OCaml 中称为 `map2`）：

```ocaml
let append : 'a list exp -> 'a list exp -> 'a list exp = fun l1 l2 ->
  let loop = fix @@ fun loop -> lam @@ fun l1 ->
    match decon l1 with
    | None       -> l2
    | Some (h,t) -> cons h (loop / t)
  in loop / l1

let fold_right : ('a,('z,'z)arrow)arrow exp -> 'z exp -> 'a list exp -> 'z exp = fun fexp z lst ->
    let- f = fexp in
    let loop = fix @@ fun self -> lam @@ fun lst ->
      match decon lst with
      | None -> z
      | Some (h,t) -> f / h / (self / t)
    in
    loop / lst

let fold_left : ('z,('a,'z)arrow)arrow exp -> 'z exp -> 'a list exp -> 'z exp = fun fexp z lst ->
    let- f = fexp in
    let loop = fix @@ fun self -> lam2 @@ fun z lst ->
      match decon lst with
      | None -> z
      | Some (h,t) -> self / (f / z / h) / t
    in
    loop / z / lst

let zip_with : ('a,('b,'c)arrow)arrow exp -> 'a list exp -> 'b list exp -> 'c list exp
    = fun fexp l1 l2 ->
      let- f = fexp in
      let loop = fix @@ fun loop -> lam2 @@ fun l1 l2 ->
        match decon l1 with
        | None -> nil
        | Some (h1,t1) -> match decon l2 with
          | None -> nil
          | Some (h2,t2) -> cons (f / h1 / h2) (loop / t1 / t2)
      in loop / l1 / l2
```

总而言之，EDSL 代码与我们用 OCaml 写的样子相当接近。附带的代码给出了更多定义和使用列表处理函数的例子。

要运行这些例子，我们需要 EDSL 的一个实现。首先想到的是元循环的实现：EDSL 函数就是 OCaml 函数，EDSL 的列表就是普通的 OCaml 列表。它确实很直接，留给读者作练习。

我们关心的主要是按名调用、按值调用和按需调用这一族解释器，分别称为 `CBName`、`CBValue` 和 `CBLazy`（见先前的文章 #link("https://okmij.org/ftp/tagless-final/cookbook.html#call-by-any")[Parameterizing expressions by the evaluation order]（已收入本文集的《tagless-final 风格：应用与例子》））。它们都对 EDSL 的表达式和函数使用相同的表示：

```ocaml
type 'a exp       = unit -> 'a
type ('a,'b)arrow = (unit -> 'a) -> (unit ->'b)
```

事实上，不同策略之间唯一的区别就在于 `lam` 的实现。对列表的扩展同样几乎是一致的。下面是非严格的列表：

```ocaml
module ListName(S:EDSL with type 'a exp = unit -> 'a
                       and type ('a,'b)arrow = (unit -> 'a) -> (unit ->'b))
 = struct
  include S
  type 'a list = Nil | Cons of 'a exp * 'a list exp

  let nil  : 'a list exp = fun () -> Nil
  let cons : 'a exp -> 'a list exp -> 'a list exp = fun x l ->
    fun () -> Cons (x,l)

  let decon : 'a list exp -> ('a exp * 'a list exp) option = fun lst ->
    match lst () with
    | Nil        -> None
    | Cons (h,t) -> Some (h,t)

  let fix : (('a,'b)arrow exp -> ('a,'b)arrow exp) -> ('a,'b)arrow exp =
    fun f -> fun () ->
      let rec fp () = f fp () in fp ()
end
```

确实，这里 `cons` 不对它的参数求值。为什么把 `decon` 称为“严格的”，现在也应该清楚了。

严格的列表只在对 `cons` 的解释上有所不同：现在它确实对参数求值。

```ocaml
module ListValue(S:EDSL with type 'a exp = unit -> 'a
                       and type ('a,'b)arrow = (unit -> 'a) -> (unit ->'b))
 = struct
  include ListName(S)

  let cons : 'a exp -> 'a list exp -> 'a list exp = fun x l ->
    fun () -> let xv = x () and lv = l () in
              Cons ((fun () -> xv),(fun () -> lv))
end
```

在惰性的列表中，`cons` 的参数按需求值并被共享：

```ocaml
module ListLazy(S:EDSL with type 'a exp = unit -> 'a
                       and type ('a,'b)arrow = (unit -> 'a) -> (unit ->'b))
 = struct
  include ListName(S)

  let share : 'a exp -> 'a exp = fun e ->
    let r = ref e in
    fun () -> let v = !r () in r := (fun () -> v); v

  let cons : 'a exp -> 'a list exp -> 'a list exp = fun x l ->
    fun () -> Cons (share x, share l)
end
```

我们可以用解释器 `ListName(CBName)`、`ListValue(CBValue)` 和 `ListLazy(CBLazy)`（甚至 `ListLazy(CBValue)`）运行列表的例子，确认它们都产生相同的结果。

但效率很可能不同。怎么检查呢？定义一个计数解释器（实际上是一个变换器），修改 `cons`、`decon` 和 `lam` 的定义，统计构造（cons-truction）、解构（decon-struction）以及（选定的）闭包的构建和应用的次数。详情请看附带的源代码（函子 `ListCnt`）。

为了体会计数器怎样工作，来看下面的程序。

```ocaml
let- dummy = int 0 in
let- l = cons (int 0) (cons (int 1) nil) in
let- unused = append l l in
let- l2 = append l l in
fold_right (lam2 (+)) (int 0) l2
```

使用严格列表的按值调用解释器报告：构造了 6 个 cons，解构了 8 个，创建了 9 个闭包，应用了 12 次。确实，`l` 贡献了 2 次 cons 构造，`unused` 中的 `append` 贡献了 2 次构造和 2 次解构，`l2` 中的 append 贡献同样多。最后，`fold_right` 遍历整个列表，因而解构了 4 次。总数与计数解释器的报告相符。至于闭包，每个 `let-` 贡献一次闭包构造和一次应用。`lam2` 贡献一次（外层）闭包构造，把它应用于两个参数又贡献 1 次闭包构造和 2 次应用。同样，总数与测量结果一致。

换成惰性解释器和惰性列表，同一个程序构造 4 个 cons，解构 6 个；闭包的统计相同。惰性解释器不对 `unused` 求值，所以 `append l l` 的贡献（2 次 cons 和 2 次解构）没有发生。按名调用解释器配上非严格列表，则构造和解构 cons 各 6 个，创建和应用闭包各 12 次。它同样没有对 `unused` 求值；然而，由于没有共享，`l` 和 `lam2 (+)` 反复构造了多次。

现在用计数框架来看几年前考虑过的问题：既然左 fold 可以很容易地用右 fold 表达，它还值得保留吗：

```ocaml
let fold_left_via_right : ('z,('a,'z)arrow)arrow exp -> 'z exp -> 'a list exp -> 'z exp
  = fun fexp z lst ->
    let- f = fexp in
    fold_right (lam2 @@ fun e a -> lam @@ fun z -> a / (f / z / e))
      (lam Fun.id) lst / z
```

所有其他的列表操作都可以用右 fold 表达。例如 `map`：

```ocaml
let map : ('a,'b)arrow exp -> 'a list exp -> 'b list exp = fun fexp lst ->
  let- f = fexp in
  fold_right (lam2 @@ fun e l -> cons (f / e) l) nil lst
```

我们做一个实验：定义下面三个基准测试，分别应用于大小为 4 和 16 的两个列表。

```ocaml
let tmr l  = fold_right (lam2 (Fun.flip (-))) (int 0) l
let tml l  = fold_left (lam2 (-)) (int 0) l
let tmlr l = fold_left_via_right (lam2 (-)) (int 0) l
```

构造和解构 cons 单元的次数是可以预测的：恰好等于输入列表的大小，与列表的严格性或解释器无关。左 fold 和右 fold 处理（基准测试 `tml` 和 `tmr`）恰好具有相同的复杂度：cons 和闭包的使用相同，同样对所有解释器都如此。下表报告不同解释器的（闭包创建，闭包应用）次数：

```
~               left- or right-          left-via-right
Value, size 4     ( 5,  8)                ( 22,  28)
Value, size 16    (17, 32)                ( 70, 100)

Lazy, size 4      ( 5,  8)                ( 22,  28)
Lazy, size 16     (17, 32)                ( 70, 100)

Name, size 4      ( 8,  8)                ( 28,  28)
Name, size 16     (32, 32)                (100, 100)
```

因为没有“死”代码，按值调用（严格列表）与按需调用（惰性列表）复杂度相同。按名调用果然更差：没有共享，构造的闭包就更多。用右 fold 来表达左 fold，不管用哪种求值策略，都大约差 3 倍。最好还是把左 fold 保留为原语。

=== 版本

当前版本为 2022 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/call_by_any.ml")[`call_by_any.ml`]（7K） \
基本的 EDSL，出现在 #link("https://okmij.org/ftp/tagless-final/cookbook.html#call-by-any")[Parameterizing expressions by the evaluation order]（已收入本文集的《tagless-final 风格：应用与例子》）中

#link("https://okmij.org/ftp/tagless-final/lists.ml")[`lists.ml`]（19K） \
本文附带的完整代码，带更多例子

#link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#foldl")[Left fold vs. right fold: theory vs. practice]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》） \
一篇分析左 fold 和右 fold 的旧文
