#import "../common.typ": *

= OCaml 类型检查器如何工作——兼谈多态与垃圾回收的共通之处 <oleg-generalization>

#note[原文：#link("https://okmij.org/ftp/ML/generalization.html")[How OCaml type checker works -- or what polymorphism and garbage collection have in common]，当前版本为 2013 年 2 月，作者最后更新于 2022 年 1 月 9 日。]

Hindley–Milner 类型推断远不止算法 W。1988 年，Didier Rémy 为了加快 Caml 的类型推断，发现了一种优雅的类型泛化方法。它不仅速度快，无须扫描类型环境，还能顺畅地推广到其他问题：捕捉即将逃逸的局部声明类型，对全称类型和存在类型做类型检查，乃至 MLF。

可惜，这个算法及其在 OCaml 类型检查器中的实现都鲜为人知，也几乎没有文档。本文意在讲解和推广 Rémy 的算法，并解读 OCaml 类型检查器的一部分。本文也希望为 Rémy 算法的历史留下一份记录。

这个算法的魅力在于它的洞见：把类型泛化看作依赖追踪，与区域、分代垃圾回收等自动内存管理所用的追踪是同一类。在带类型标注、并为共享的类型添加了边的抽象语法树中，泛化可以看作寻找支配节点。Fluet 和 Morrisett 的区域类型系统用类型变量能否泛化来判断区域的包含关系。不可思议的是，Rémy 的算法反过来把区域的包含关系当作判断类型变量能否泛化的依据。

== 引言

本文起初只是我为读懂 OCaml 类型检查代码而做的笔记。这些代码篇幅大、结构复杂，几乎没有文档。在代码中深挖，倒真挖出了一些宝贝。其中之一——一种高效而优雅的类型泛化方法——就是本文的主角。

OCaml 的泛化以追踪类型的所谓#emph[层级]为基础。同样的层级还保证模块中定义的类型不会逃逸到更大的作用域中。因此，层级为局部引入的类型构造子实施了区域纪律。泛化和区域竟能以如此统一的方式处理，这很耐人寻味。层级在 OCaml 类型检查器中还有更多用途，如带多态字段的记录和存在类型。MetaOCaml 曾间接依靠层级来追踪未来阶段绑定的作用域。这些用途都有一个共同的主题：追踪依赖，计算数据依赖图中区域的包含关系或支配节点。人们立刻会想到 Tofte 和 Talpin 的基于区域的内存管理。正如 Fluet 和 Morrisett 所展示的，Tofte–Talpin 的区域类型系统可以编码到 System F 中，靠全称量化静态地防止已分配的数据逃出其区域。对偶地，基于层级的泛化靠检测类型变量的逃逸来确定它的区域，从而确定对它进行全称量化的位置。

OCaml 的泛化是 Didier Rémy 早在 1988 年发现的算法的（部分）实现。其思想是在带类型标注的抽象语法树中显式地表示类型的共享。一个类型变量只能在支配该变量所有出现的节点处被量化。泛化归结为增量地计算图的支配节点。Rémy 的 MLF 就是从这一思想自然生长出来的。

遗憾的是，Rémy 的泛化算法及其背后的思想鲜为人知。各种实现，例如 OCaml 中的实现，除了源代码里几条简短而费解的注释之外，似乎完全没有文档。它们理应广为人知。为此，本文打算：(i) 说明这个算法的动机，讲解它，揭示其直觉，并勾勒其实现；(ii) 帮助解读 OCaml 类型检查器。

本文的第二部分意在为 OCaml 类型检查器的一部分作注解，因此相当技术化。它所针对的是 OCaml 4.00.1 的类型检查代码，位于 OCaml 发行版的 `typing/` 目录。文件 `typecore.ml` 是核心类型检查器：它为抽象语法树的节点标注类型和类型环境。确切地说，它把 `Parsetree`（定义于 `parsing/parsetree.mli`）变换为 `Typedtree`。文件 `ctype.ml` 实现合一以及操纵层级的函数。

感谢 Didier Rémy 的意见、解释、见解，以及他对发现这个算法的经过的回忆。感谢 Jacques Garrigue 提出的有益意见，并解释了层级在 OCaml 类型检查器中的更多用途。也感谢 Matthew Fluet 和 Baris Aktemur 提供的补充文献。

=== 参考文献

Didier Rémy. Extension of ML Type System with a Sorted Equational Theory on Types. Research Report 1766, Institut National de Recherche en Informatique et Automatique, Rocquencourt, 1992. #link("http://gallium.inria.fr/~remy/ftp/eq-theory-on-types.pdf")

Matthew Fluet and J. Gregory Morrisett. Monadic Regions. _J. Functional Programming_, 2006, v16, N4-5, pp. 485-545. \
这篇论文表明，要为内存区域建立可靠的类型系统，参数多态就足够了。

== 泛化

这一节是背景知识，回顾 Hindley–Milner 类型系统中的类型泛化，着重指出其中的微妙之处以及朴素实现的低效之处。正是这些低效之处促使 Rémy 发现了基于层级的泛化算法。

回想一下，类型 `t` 相对于类型环境 `G` 的#emph[泛化] `GEN(G,t)`，就是对 `t` 中那些不在 `G` 中自由出现的自由类型变量进行量化。用希腊字母写出来：`GEN(G,t) = ∀ α1 ... αn. t`，其中 `{α1 ... αn} = FV(t) - FV(G)`。按 Hindley–Milner 的术语，这一量化把类型变成所谓的类型方案。泛化用于 `let` 表达式的类型检查：

```
    G |- e : t    G, (x:GEN(G,t)) |- e2 : t2
    ----------------------------------------
    G |- let x = e in e2 : t2
```

也就是说，在检查 `let` 表达式的体时，为 `let` 所绑定的变量推断出的类型会被泛化。ML 给泛化加了一个条件，即所谓的值限制：从外表看，`let` 所绑定的表达式 `e` 必须没有可见的副作用；技术上说，`e` 必须通过 #emph[nonexpansive] 的语法检验。OCaml 放宽了值限制，见本文后面的讨论。

下面是一个平凡的泛化例子：

```ocaml
    fun x -> let y = fun z -> z in y
    (* 'a -> ('b -> 'b) *)
```

类型检查器为 `fun z -> z` 推断出类型 `β->β`，其中 `β` 是新鲜的、因而独一无二的类型变量。表达式 `fun z -> z` 在语法上是一个值，于是泛化照常进行，`y` 得到类型 `∀β.β->β`。由于类型是多态的，`y` 可以出现在类型不同的上下文中，即可以应用于不同类型的实参，例如：

```ocaml
    fun x ->
      let y = fun z -> z in
      (y 1, y true)
    (* 'a -> int * bool *)
```

泛化 `Gen(G,t)` 只对 `t` 中那些不在 `G` 中出现的自由类型变量进行量化。这个条件很微妙，却至关重要：如果没有它，下面的函数会被推断出不可靠的类型 `α->β`：

```ocaml
    fun x -> let y = x in y
```

且看：为推断这个函数的类型，我们在 `x:α` 的环境中推断其函数体 `let y = x in y` 的类型，其中 `α` 是新鲜的类型变量。按照上面的 `let` 规则，为 `y` 推断出的类型，也就是结果类型，是 `Gen(x:α,α)`。显然 `α` 出现在环境 `x:α` 中。如果不管这一点仍然对它量化，`y` 就会得到多态类型 `∀α.α`，而它可以被实例化为任何类型。结果就是一个看起来能把实参转换成任意类型的值的函数。

因此，对于每个要量化的类型变量，我们必须确认它不出现在类型环境中。朴素的做法是扫描类型环境，逐个查看每个绑定的类型——事实上，最初的 Caml 正是这样做的。然而类型环境可能变得非常大。ML 函数里通常有长长的一串 `let` 表达式。非递归的 `let` 的类型环境中有此前所有 `let` 的绑定；递归 `let` 的环境中有所有同级 `let` 的绑定。为单个 `let` 做泛化时扫描环境所花的时间与函数的大小成线性关系，于是整个程序的类型检查就是平方级的。（除了病态情形，Hindley–Milner 类型推断的耗时随程序规模几乎线性增长。）据 Didier Rémy 回忆，低效的泛化是 Caml 编译慢的主要原因之一。自举编译器时，对编译模式和表达式的两个相互递归函数做类型检查就要花 20 分钟。

一定有办法避免扫描环境。下一节给出思路。

== 不可靠的泛化即内存管理不善

这一节开始介绍 Rémy 算法背后的思想，并把它们与基于区域的内存管理联系起来。为具体起见，我们使用一个玩具 Hindley–Milner 类型推断器。在这一节中，推断器的泛化函数是#emph[不可靠]的：它对类型中的自由类型变量进行量化，完全不顾环境。我们详细地对三个简单例子做类型检查，并把推断出不可靠类型这件事与手工内存管理的常见问题联系起来：释放了仍在使用的内存。下一节将借鉴防止资源被过早释放的标准方法，修正这个不可靠的泛化。

我们的 Hindley–Milner 类型推断器虽然是玩具，却与真正的 OCaml 类型检查器有许多相同的实现决策（甚至一些相同的函数名）。理解了它，后面谈到 OCaml 内部时会有帮助。

我们的玩具语言是带 `let` 的标准纯 λ 演算。其表达式为：

```ocaml
    type exp =
      | Var of varname                      (* 变量             *)
      | App of exp * exp                    (* 应用: e1 e2      *)
      | Lam of varname * exp                (* 抽象: fun x -> e *)
      | Let of varname * exp * exp          (* let x = e in e2  *)
```

类型由（自由的或已绑定的）类型变量、被量化的类型变量和函数类型组成：

```ocaml
    type qname = string
    type typ =
      | TVar of tv ref               (* 类型(模式)变量   *)
      | QVar of qname                (* 被量化的类型变量 *)
      | TArrow of typ * typ
    and tv = Unbound of string | Link of typ
```

含 `QVar` 的类型是类型方案，不含 `QVar` 的是简单类型。Hindley–Milner 系统中的类型方案，即被量化的类型，都是前束形式的（也就是说，全称量词都在最外层），因此不必显式地表示量词。

按照 Prolog 的传统，类型变量表示为引用单元。未绑定的变量存放空指针或指向自身的指针——在我们这里，为便于打印，存放的是变量名。当自由类型变量与某个类型 `t'` 合一时，引用单元被改写为指向 `t'` 的指针。为了防止循环的（对我们而言即不可靠的）类型，要先做“出现检查”：`occurs tv t'` 遍历 `t'`，如果遇到类型变量 `tv` 就抛出异常：

```ocaml
    let rec unify : typ -> typ -> unit = fun t1 t2 ->
      if t1 == t2 then ()                   (* t1 和 t2 在物理上是同一个 *)
      else match (t1,t2) with
      | (TVar {contents = Link t1},t2)
      | (t1,TVar {contents = Link t2}) ->
          unify t1 t2
      | (TVar ({contents = Unbound _} as tv),t')
      | (t',TVar ({contents = Unbound _} as tv)) ->
          occurs tv t'; tv := Link t'
      | (TArrow (tyl1,tyl2), TArrow (tyr1,tyr2)) ->
          unify tyl1 tyr1;
          unify tyl2 tyr2
      (* 其余情形都是错误 *)
```

类型检查器则完全是标准的。它在类型环境 `env` 中推断表达式 `exp` 的类型：

```ocaml
    type env = (varname * typ) list
    let rec typeof : env -> exp -> typ = fun env -> function
      | Var x     -> inst (List.assoc x env)
      | Lam (x,e) ->
          let ty_x = newvar () in
          let ty_e = typeof ((x,ty_x)::env) e in
          TArrow(ty_x,ty_e)
      | App (e1,e2) ->
          let ty_fun = typeof env e1 in
          let ty_arg = typeof env e2 in
          let ty_res = newvar () in
          unify ty_fun (TArrow (ty_arg,ty_res));
          ty_res
      | Let (x,e,e2) ->
          let ty_e = typeof env e in
          typeof ((x,gen ty_e)::env) e2
```

函数 `newvar` 分配一个名字独一无二的新 `TVar`。函数 `inst` 实例化一个类型方案，即把每个 `QVar` 替换为一个新鲜的 `TVar`；它也是标准的。泛化函数则是不可靠的：它对类型中所有自由变量进行量化，不管环境如何：

```ocaml
    let rec gen : typ -> typ = function      (* 不可靠！ *)
      | TVar {contents = Unbound name} -> QVar name
      | TVar {contents = Link ty}      -> gen ty
      | TArrow (ty1,ty2)               -> TArrow (gen ty1, gen ty2)
      | ty -> ty
```

量化把 `TVar` 替换为相应的 `QVar`。原来的 `TVar` 因而被隐式地释放了：自由变量被绑定时就“消失”了，被替换为指向绑定者的“指针”。

就类型变量而言，`typeof` 分配自由变量，合一它们，并在量化之后释放它们。我们来对几个简单例子做类型检查，观察影响自由类型变量的这三种主要操作的顺序。第一个例子不应出任何问题：

```ocaml
    fun x -> let y = fun z -> z in y
```

类型检查的轨迹如下，只列出与类型变量有关的操作：

```ocaml
    1    ty_x = newvar ()          (* fun x -> ...                 *)
    2      ty_e =                  (* let y = fun z -> z in y      *)
    3         ty_z = newvar ();    (* fun z -> ...                 *)
    3         TArrow(ty_z,ty_z)    (* 为 fun z -> z 推断出的类型   *)
    2      ty_y = gen ty_e         (* ty_z 仍是自由的, 于是        *)
    2      deallocate ty_z         (* 被量化, 并被释放             *)
    1    TArrow(ty_x, inst ty_y)   (* 为 fun x -> ... 推断出的类型 *)
```

第一列数字是 `typeof` 递归调用的深度。由于 `typeof` 在抽象语法树（AST）的每个非叶节点上递归，这个递归深度就是正在检查的节点在 AST 中的深度。推断出的类型是 `'a -> 'b -> 'b`，与预期一致，没有出错。

第二个例子我们前面也见过，不可靠的泛化会为它给出不可靠的类型 `'a->'b`：

```ocaml
    fun x -> let y = x in y
```

像前面那样把 `TVar` 操作画出来，问题就暴露了：

```ocaml
    1    ty_x = newvar ()          (* fun x -> ...                 *)
    2      ty_e =                  (* let y = x in y               *)
    3         inst ty_x            (* 为 x 推断出的类型, 即 ty_x   *)
    2      ty_y = gen ty_e         (* ty_x 仍是自由的, 于是        *)
    2      deallocate ty_x         (* 被量化, 并被释放             *)
    1    TArrow(ty_x, inst ty_y)   (* 为 fun x -> ... 推断出的类型 *)
```

类型变量 `ty_x` 是返回类型的一部分，在深度 1 处还要用到，却在深度 2 处被量化并释放了。我们释放了仍在使用的值。

第三个例子同样有问题。不可靠的泛化又给出不可靠的类型 `('a->'b) -> ('c ->'d)`：

```ocaml
    fun x -> let y = fun z -> x z in y
```

图示再次显示出内存管理问题：

```ocaml
    1    ty_x = newvar ()          (* fun x -> ...                 *)
    2      ty_e =                  (* let y = ...                  *)
    3         ty_z = newvar ()     (* fun z -> ...                 *)
    4           ty_res = newvar () (* 检查 x z                     *)
    4           ty_x :=            (* 合一的结果                   *)
    4              TArrow (ty_z,ty_res)
    4           ty_res             (* 为 x z 推断出的类型          *)
    3         TArrow(ty_z,ty_res)  (* 为 fun z -> x z 推断出的类型 *)
    2      ty_y = gen ty_e         (* ty_z、ty_res 仍是自由的      *)
    2      deallocate ty_z         (* 被量化, 并被释放             *)
    2      deallocate ty_res       (* 被量化, 并被释放             *)
    1    TArrow(ty_x, inst ty_y)   (* 为 fun x -> ... 推断出的类型 *)
```

类型变量 `ty_z` 和 `ty_res` 在深度 2 处被量化，因而被释放，可它们是 `TArrow (ty_z,ty_res)` 的一部分，而这个类型已经赋给了 `ty_x`，`ty_x` 又是结果的一部分。

所有不可靠的例子都有“内存管理问题”：释放了仍在使用的内存（`TVar`）。这并非偶然。一个类型变量被量化之后，以后就可以被实例化为任何类型。然而，出现在类型环境中的类型变量不能被替换成任意类型而不影响其余的类型检查。同样，释放一块内存，就是允许运行时系统重新分配它，并用任意数据覆盖它。只要这块内存确实是空闲的、程序后面不再需要，程序的其余部分就不应依赖这块被释放的内存后来发生了什么。事实上，人们可以把“不在使用中的内存”定义为：对这块内存的任意改动都不影响程序的其余部分。释放仍在使用的内存会影响程序的其余部分，往往会让它崩溃。顺带一提，为我们的例子推断出的不可靠类型也常常导致同样的后果。

=== 参考文献

#link("https://okmij.org/ftp/ML/generalization/unsound.ml")[`unsound.ml`]（11K） \
带不可靠泛化的玩具类型推断器的完整代码，附有更多不可靠推断的例子。

== 用层级高效地泛化

这一节继续讲解 Rémy 算法背后的思想。我们已经看到不可靠的泛化与释放仍在使用的内存是一回事，现在就用防止过早释放的标准办法——所有权追踪，或者说区域——来修复不可靠的泛化，而且开销不大。我们将给出两个算法。较简单的 `sound_eager` 在这一节说明其动机并加以讲解；最优的 `sound_lazy` 抓住了 Rémy 算法的主要特点，在下一节介绍。

显然，释放内存之前必须先检查它是否仍在使用。朴素的做法是扫描所有已知正在使用的内存，查找对这块待释放内存的引用——换句话说，做一遍完整的垃圾回收标记，看这块内存有没有被标记。这样说来，检查的代价似乎高得可怕。至少应该等垃圾积累起来再成批回收。可惜，在 Hindley–Milner 类型系统中，我们不能任意推迟量化，因为泛化后的类型可能马上就要用到。

更有希望的是所有权追踪：把分配出去的资源与一个所有者——一个对象或一次函数活动——关联起来。只有所有者可以释放自己的资源。与之类似的策略是区域：区域是由一个具有词法作用域的原语 `letregion` 创建的一块堆内存。`letregion` 离开作用域时，它的整个区域被一并释放。这一思想与泛化非常契合。在 Hindley–Milner 系统中，泛化总是 `let` 的一部分。`let` 表达式 `let x = e in e2` 天然就是推断 `e` 的类型时所分配的所有类型变量的所有者。一旦求出了 `e` 的类型，仍归该 `let` 表达式所有的所有自由类型变量都可以释放，也就是量化。

这些直觉是可靠而高效的泛化算法的基础。第一个算法是 `sound_eager`，本节余下部分对它进行描述。它的代码与上一节的玩具 Hindley–Milner 推断器只在一些细小却重要的细节上不同。我们只讲解这些不同之处，完整代码见下文的链接。主要的不同是：自由类型变量虽然未被绑定，现在却有了所有者，并且指向自己的所有者。所有者总是一个 `let` 表达式，用一个称为#emph[层级]的正整数来标识。它是拥有该变量的 `let` 表达式的 De Bruijn 层级，即嵌套深度。层级 1 对应（隐含的）顶层 `let`。（顺带一提，虽然 `(let x = e1 in eb1, let y = e2 in eb2)` 中的两个 `let` 层级都是 2，却不会引起混淆，因为两者都不在对方的作用域中，它们的区域互不相交。）`let` 的嵌套深度等于对 `let` 表达式做类型检查时的递归深度，借助一个引用单元很容易求出：

```ocaml
    type level = int
    let current_level = ref 1
    let enter_level () = incr current_level
    let leave_level () = decr current_level
```

类型推断器维护 `let` 的类型检查深度：

```ocaml
    let rec typeof : env -> exp -> typ = fun env -> function
      ... (* 其余情形与以前相同 *)
      | Let (x,e,e2) ->
          enter_level ();
          let ty_e = typeof env e in
          leave_level ();
          typeof ((x,gen ty_e)::env) e2
```

对主类型推断函数的唯一改动，就是加上 `enter_level` 和 `leave_level` 来追踪层级。`typeof` 的其余部分与最初的玩具版本一字不差。

自由类型变量现在带有标识其所有者的层级。新分配的类型变量得到 `current_level`，表示它的所有者是正在检查的最内层 `let`。（在基于区域的内存管理中，新内存都分配在最内层的活跃区域中。）

```ocaml
    type typ =
      | TVar of tv ref               (* 类型(模式)变量   *)
      | QVar of qname                (* 被量化的类型变量 *)
      | TArrow of typ * typ
    and tv = Unbound of string * level | Link of typ

    let newvar : unit -> typ =
     fun () -> TVar (ref (Unbound (gensym (),!current_level)))
```

正如赋值可能改变一块已分配内存的所有者，合一也可能改变自由类型变量的层级。例如，如果 `ty_x`（层级 1）和 `ty_y`（层级 2）都是自由的，而 `ty_x` 与类型 `TArrow(ty_y,ty_y)` 合一，那么这个箭头类型及其组成部分就被导出到区域 1 中，于是 `ty_y` 的层级被改为 1。可以把上面的合一看作把 `ty_x` 的所有出现都替换为 `TArrow(ty_y,ty_y)`。由于 `ty_x` 的层级较小，可能出现在内层的、层级为 2 的 `let` 之外，所以在检查完这个内层 `let` 的被绑定表达式之后，不应释放 `ty_y`。更新了 `ty_y` 的层级之后，它就不会被释放了。总而言之，自由类型变量 `ty_x` 与类型 `t` 合一时，必须把 `t` 中每个自由类型变量 `ty_y` 的层级更新为 `ty_y` 与 `ty_x` 二者层级中较小的那个。自由类型变量与 `t` 合一时还必须做出现检查，而出现检查同样要遍历类型。两次遍历可以合并。新的 `occurs` 既做出现检查，又更新层级：

```ocaml
    let rec occurs : tv ref -> typ -> unit = fun tvr -> function
      | TVar tvr' when tvr == tvr' -> failwith "occurs check"
      | TVar ({contents = Unbound (name,l')} as tv) ->
          let min_level =
            (match !tvr with Unbound (_,l) -> min l l' | _ -> l') in
          tv := Unbound (name,min_level)
      | TVar {contents = Link ty} -> occurs tvr ty
      | TArrow (t1,t2)            -> occurs tvr t1; occurs tvr t2
      | _ -> ()
```

与原来的 `occurs` 代码相比，唯一的不同是模式匹配的第二个子句。合一代码完全不用修改。最后，我们修正泛化函数，使它变得可靠：

```ocaml
    let rec gen : typ -> typ = function
      | TVar {contents = Unbound (name,l)}
          when l > !current_level -> QVar name
      | TVar {contents = Link ty} -> gen ty
      | TArrow (ty1,ty2) -> TArrow (gen ty1, gen ty2)
      | ty -> ty
```

改动微乎其微：只是加了条件 `when l > !current_level`。回想新的 `typeof` 代码：

```ocaml
    let rec typeof : env -> exp -> typ = fun env -> function
      ... (* 其余情形与以前相同 *)
      | Let (x,e,e2) ->
          enter_level ();
          let ty_e = typeof env e in
          leave_level ();
          typeof ((x,gen ty_e)::env) e2
```

它在为检查 `e` 而建立的区域退出之后才调用 `gen`。仍归该区域所有的自由类型变量，其层级会大于当前层级。由于这个区域已经死亡，任何这样的类型变量都可以释放，也就是量化。

`sound_eager` 相对于不可靠的玩具算法的全部改动就是这些，它们修正了类型推断。下面是那个老的问题例子：

```ocaml
    fun x -> let y = x in y
```

把 `TVar` 操作画出来，现在没有问题了：

```ocaml
    1  1   ty_x/1 = newvar ()          (* fun x -> ...                 *)
    2  2     ty_e =                    (* let y = x in y               *)
    3  2        inst ty_x/1            (* 为 x 推断出的类型, 即 ty_x   *)
    2  1     ty_y = gen ty_e           (* ty_x/1 仍是自由的, 但它的    *)
                                       (* 层级等于当前层级, 不能量化,  *)
                                       (* 也不能释放                   *)
    1  1   TArrow(ty_x/1, inst ty_y)   (* 为 fun x -> ... 推断出的类型 *)
```

第一列数字是 `typeof` 的递归深度，即正在检查的 AST 节点的深度。第二列数字是 `current_level`，即 `let` 的嵌套深度。我们把自由类型变量的层级写在斜杠之后，如 `ty_x/1`。`gen` 在深度 2（层级 1）处不再对这个变量量化，因为 `ty_x/1` 属于当前仍然活跃的区域 1。因此推断出的类型是 `'a->'a`，与预期一致。

再看一个稍微复杂些的例子：

```ocaml
    fun x -> let y = fun z -> x in y
```

`x` 的类型对应的类型变量 `ty_x` 在层级 1 分配，而 `ty_z` 在层级 2 分配。内层 `let` 即区域 2 结束之后，`ty_z/2` 会被量化并释放，`ty_x/1` 则不会。因此推断出的类型是 `'a->'b->'a`。请读者自己画一画其他例子，确认推断出的类型都是可靠的。

层级追踪看上去也许像引用计数。不过，我们并不计算一个自由类型变量有多少个使用者，而只追踪其中一个使用者，即作用域最大的那个。层级追踪确实很像分代垃圾回收：内存在年轻代中分配，在小回收（只回收最年轻的一代）时被一并释放，除非它被“重新认领了父对象”，或者被栈引用。不必在老年代中扫描指向新生代的引用，因为预期不存在这样的引用——除非把一个年轻的值（或指向它的指针）赋给了某个老数据结构的字段。分代垃圾回收器（如 OCaml 的 GC）会记录从年轻代到老年代的赋值。小回收时，被老数据引用的年轻数据会晋升到老年代。类型泛化确实与小回收非常相似。

=== 参考文献

#link("https://okmij.org/ftp/ML/generalization/sound_eager.ml")[`sound_eager.ml`]（13K） \
采用 `sound_eager` 泛化的玩具类型推断器的完整代码，附有更多例子，现在推断出的类型都是可靠的。

== 更高效的基于层级的泛化

这一节继续讲解 Rémy 算法背后的思想，并介绍 `sound_lazy`：上一节 `sound_eager` 的优化版本。`sound_lazy` 算法在合一、泛化和实例化时避免对类型进行重复而不必要的遍历，也不复制那些不含要泛化或实例化的变量的部分，从而改善了共享。这个算法推迟出现检查和层级更新，使得与自由类型变量的合一只需常数时间。层级是增量地、按需更新的。总而言之，`sound_lazy` 体现了 Rémy 算法的主要思想，其中一些思想在 OCaml 类型检查器中得到了实现。

为了进行优化，我们修改类型的语法。回想在 `sound_eager` 中，类型由自由的或已绑定的类型变量 `TVar`、（隐式地全称）量化的类型变量 `QVar` 和函数类型 `TArrow` 组成。第一个看似没有道理的改动，是取消 `QVar` 这一单独的情形，而把一个非常大的正整数——应当把它看作不可达的序数 ω——专门用作 `generic_level`。层级为 `generic_level` 的自由类型变量 `TVar` 被视为被量化的类型变量。更实质性的改动是，现在所有类型都有层级，而不仅仅是自由类型变量。复合类型（在我们这里是 `TArrow`）的层级是其组成部分层级的上界，但不一定是确切的上界。换句话说，如果一个类型属于某个活跃区域，那么它的所有组成部分也都应当是活跃的。由此立即可知，如果一个（复合）类型的层级是 `generic_level`，它就可能含有被量化的类型变量。反过来说，如果一个类型的层级不是 `generic_level`，它就不含任何被量化的变量。因此，实例化这样的类型时应当原样返回，而不遍历它。同样，如果一个类型的层级大于当前层级，它就可能含有要泛化的自由类型变量。反之，对于层级等于或小于当前层级的类型，泛化函数根本不必遍历。这是层级帮助消除对类型的多余遍历和重建、从而改善共享的第一个例子。

把一个类型与自由类型变量合一时，如果该类型变量的层级较小，就应当把类型的层级更新为它。对于复合类型，这样的更新意味着递归地更新类型所有组成部分的层级。为了推迟代价高昂的遍历，我们给复合类型两个层级：`level_old` 是类型各组成部分层级的上界；`level_new` 小于或等于 `level_old`，是类型在更新之后应有的层级。如果 `level_new < level_old`，类型就有待完成的层级更新。因此，`sound_lazy` 中类型的语法为：

```ocaml
    type level = int
    let generic_level = 100000000           (* 与 OCaml 的 typing/btype.ml 相同 *)
    let marked_level  = -1                  (* 用于标记节点, 以检查环           *)

    type typ =
      | TVar of tv ref
      | TArrow of typ * typ * levels
    and tv = Unbound of string * level | Link of typ
    and levels = {mutable level_old : level; mutable level_new : level}
```

我们还没有解释 `marked_level`。每次与自由类型变量合一都做出现检查，代价很高，会提高合一和类型检查的算法复杂度。现在我们把这一检查推迟到整个表达式检查完毕之后。在此期间，合一可能在类型中造成环。遍历类型时必须检查环，否则可能不终止。在遍历复合类型时，暂时把它的 `level_new` 设为 `marked_level`，表示正在遍历该类型。遍历中遇到 `marked_level` 就意味着发现了环，这会引发出现检查错误。顺带一提，OCaml 中的类型一般是可以有环的：对对象和多态变体做类型检查时，以及设置了编译选项 `-rectypes` 时，都会出现（等价）递归类型。OCaml 类型检查器也用类似的标记层级技巧来发现环、避免不终止。

`sound_lazy` 的合一与 `sound_eager` 有几处重要的不同：

```ocaml
    let rec unify : typ -> typ -> unit = fun t1 t2 ->
      if t1 == t2 then ()                   (* t1 和 t2 在物理上是同一个 *)
      else match (repr t1,repr t2) with
      | (TVar ({contents = Unbound (_,l1)} as tv1) as t1,      (* 合一两个自由变量   *)
        (TVar ({contents = Unbound (_,l2)} as tv2) as t2)) ->
         if tv1 == tv2 then ()             (* 同一个变量 *)
         else
           if l1 > l2 then tv1 := Link t2 else tv2 := Link t1  (* 绑定层级较高的变量 *)
      | (TVar ({contents = Unbound (_,l)} as tv),t')
      | (t',TVar ({contents = Unbound (_,l)} as tv)) ->
          update_level l t';
          tv := Link t'
      | (TArrow (tyl1,tyl2,ll), TArrow (tyr1,tyr2,lr)) ->
          if ll.level_new = marked_level || lr.level_new = marked_level then
            failwith "cycle: occurs check";
          let min_level = min ll.level_new lr.level_new in
          ll.level_new <- marked_level; lr.level_new <- marked_level;
          unify_lev min_level tyl1 tyr1;
          unify_lev min_level tyl2 tyr2;
          ll.level_new <- min_level; lr.level_new <- min_level
      (* 其余情形都是合一错误 *)

    and unify_lev l ty1 ty2 =
      let ty1 = repr ty1 in
      update_level l ty1;
      unify ty1 ty2
```

其中辅助函数 `repr` 与 OCaml 的 `Btype.repr` 一样，沿着已绑定变量的链接追下去，返回一个自由变量或一个构造出来的类型。与 OCaml 不同，我们做路径压缩。合一函数不再做出现检查，因此它必须设法发现意外造成的环。与自由变量合一现在只需常数时间：做一次浅层的 `update_level`，然后绑定该变量。

函数 `update_level` 是优化算法的关键部分之一。它往往只是承诺把一个类型的层级更新为给定的层级。它的运行时间是常数，并保持如下不变式：类型的层级只会降低。类型变量的层级立即更新。对于复合类型，如果期望的新层级较小，就把 `level_new` 设为它。此外，如果此前 `level_new` 与 `level_old` 相等，就把该类型放入队列 `to_be_level_adjusted`，以后再更新其组成部分的层级。这个工作队列类似于分代垃圾回收器（如 OCaml 的回收器）所维护的、从年轻代向老年代赋值的列表。

```ocaml
    let to_be_level_adjusted = ref []

    let update_level : level -> typ -> unit = fun l -> function
      | TVar ({contents = Unbound (n,l')} as tvr) ->
          assert (not (l' = generic_level));
          if l < l' then
            tvr := Unbound (n,l)
      | TArrow (_,_,ls) as ty ->
          assert (not (ls.level_new = generic_level));
          if ls.level_new = marked_level then failwith "occurs check";
          if l < ls.level_new then begin
            if ls.level_new = ls.level_old then
              to_be_level_adjusted := ty :: !to_be_level_adjusted;
            ls.level_new <- l
          end
      | _ -> assert false
```

待完成的层级更新必须在泛化之前执行：毕竟，一次待完成的更新可能降低某个类型变量的层级，把它晋升到更大的区域中，从而使它免于被量化。不过，并非所有待完成的更新都必须强制执行，只有 `level_old > current_level` 的那些类型才需要。否则，类型中不含此刻可以泛化的变量，层级更新可以继续推迟。上述强制执行的算法由 `force_delayed_adjustments` 实现，见源代码。顺带一提，如果一个复合类型（`TArrow`）的层级更新确实要执行，就必须遍历该类型。两个 `TArrow` 类型的合一也必须遍历它们。因此，原则上合一可以顺便更新层级。不过，这一优化目前没有实现。

泛化函数寻找属于已死区域（即层级大于当前层级）的自由 `TVar`，把它们的层级设为 `generic_level`，从而对这些变量进行量化。这个函数只遍历类型中可能含有要泛化的类型变量的部分。如果一个类型的（新）层级是 `current_level` 或更小，它的所有组成部分都属于活跃区域，因此这个类型中没有可泛化的东西。泛化之后，复合类型如果含有被量化的类型变量，就得到 `generic_level`。这样，以后实例化函数只需查看层级为 `generic_level` 的那些类型。

```ocaml
    let gen : typ -> unit = fun ty ->
      force_delayed_adjustments ();
      let rec loop ty =
        match repr ty with
        | TVar ({contents = Unbound (name,l)} as tvr)
               when l > !current_level ->
          tvr := Unbound (name,generic_level)
        | TArrow (ty1,ty2,ls) when ls.level_new > !current_level ->
          let ty1 = repr ty1 and ty2 = repr ty2 in
          loop ty1; loop ty2;
          let l = max (get_level ty1) (get_level ty2) in
          ls.level_old <- l; ls.level_new <- l   (* 设定确切的层级上界 *)
        | _ -> ()
      in loop ty
```

类型检查器 `typeof` 保持不变，在检查 `let` 表达式时进入一个新的区域。详见源代码。

我们介绍了优化后的类型泛化算法 `sound_lazy`。它不仅避免了每次泛化时扫描整个类型环境，也避免了每次与自由类型变量合一时做出现检查。结果，合一只需常数时间。这个算法消除了不必要的类型遍历和复制，节省了时间和内存。除了为自由类型变量设置类型层级之外，这些优化还基于两个思想。第一个思想是给复合类型也赋予层级，这样不必检查一个类型的内部，就能对它可能包含什么心中有数。第二个原则是推迟代价高昂的操作（类型遍历），期望将来能与别的事情一起顺便完成。换句话说，如果把一个问题推迟得足够久，它也许就自己消失了：拖延有时是有用的。

=== 参考文献

#link("https://okmij.org/ftp/ML/generalization/sound_lazy.ml")[`sound_lazy.ml`]（20K） \
优化后的玩具类型推断器的完整代码，同样附有许多例子。

== OCaml 中基于层级的泛化

这一节涉及 OCaml 的内部，描述类型层级在 OCaml 类型检查器中的实现，以及如何用它们高效地泛化。下一节说明层级如何帮助防止局部类型逃逸，以及如何对存在类型做类型检查。

前面几节以玩具算法 `sound_eager` 和 `sound_lazy` 的形式介绍了 OCaml 类型泛化背后的思想。这两个算法的代码有意写得与 OCaml 类型检查器相似，常常使用相同的函数名。OCaml 类型检查器实现的是 `sound_eager` 算法，并带有 `sound_lazy` 中的一些优化。OCaml 要复杂得多：玩具代码中的合一只有寥寥几行，而 OCaml 的合一代码在 `ctype.ml` 中有 1634 行。尽管如此，理解了这两个玩具算法，应该有助于解读 OCaml 类型检查器。

与 `sound_eager` 算法一样，OCaml 类型检查器在每次与自由变量合一时都做出现检查和层级更新；从 `Ctype.unify_var` 的代码中可以清楚地看出这一点。另一方面，与 `sound_lazy` 一样，OCaml 类型检查器给所有类型都赋予层级，而不仅仅是类型变量，见 `types.mli` 中的 `type_expr`。原因之一是要检测逃逸的局部类型构造子（下一节描述）。同样与 `sound_lazy` 一样，`generic_level` 用来区分被量化的类型变量以及可能含有被量化变量的类型（所谓“泛型类型”）。因此，类型方案的实例化函数 `Ctype.instance` 和 `Ctype.copy` 不会遍历和复制类型中非泛型的部分，而是原样返回它们，从而改善了共享。层级为 `generic_level` 的类型变量打印为 `'a` 的样子，其他层级的打印为 `'_a`。与我们的玩具算法一样，一个可变的全局变量 `Ctype.current_level` 追踪当前层级，新创建的类型或类型变量都被赋予这个层级（见 `Ctype.newty` 和 `Ctype.newvar`）。`current_level` 由 `enter_def()` 增加，由 `end_def()` 减少。除了 `current_level`，还有对类定义做类型检查时使用的 `nongen_level`，以及用于类型声明中类型变量的 `global_level`。

对 `let x = e in body` 做类型检查的代码大大简化之后如下：

```ocaml
    let e_typed =
      enter_def ();
      let r = type_check env e_source in
      end_def ();
      r
    in
    generalize e_typed.exp_type;
    let new_env = bind env x e_typed.exp_type in
    type_check new_env body_source
```

这里，`e_source` 是表达式 `e` 的抽象语法树，即 `Parsetree.expression`；`e_typed` 是 `Typedtree.expression`，即每个节点都在字段 `exp_type` 中标注了推断出的类型的抽象语法树。

因此，OCaml 类型检查器中常见的类型泛化的整体模式是：

```ocaml
    let ty =
        enter_def ();
        let r = ... let tv = newvar() in ... (... tv ...)
        end_def ();
        r in
    generalize ty
```

如果 `tv` 没有与 `enter_def()` 之前就已存在于环境中的东西合一，这个变量就会被泛化。这段代码与我们的玩具代码很相像。

有意思的是，层级还有另一个用途：为局部类型声明实施区域纪律。

== 类型区域

OCaml 类型检查器还依靠类型层级来检查类型不会在声明之前就被使用，以及局部引入的类型不会逃逸到更大的作用域中。合一与赋值类似，这两种过失都可能经由它发生。我们已经看到类型层级与基于区域的内存管理之间的联系。因此，层级能帮助约束合一、防止资源管理不善，也就不足为奇了——只不过这一次管理的不是类型变量，而是类型常量。

与 SML 不同，OCaml 通过 `let module` 形式支持局部模块，即在局部作用域中定义的模块。局部模块可以声明一个类型，甚至可以让这个类型逃逸出去，例如：

```ocaml
    let y =
      let module M = struct
            type t = Foo
            let x = Foo
          end
      in M.x
         ^^^
    Error: This expression has type M.t but an expression was expected of type 'a
           The type constructor M.t would escape its scope
```

这样的逃逸必须作为错误报告出来。否则，`y` 会得到类型 `M.t`，而在 `y` 所在之处，`M.t` 乃至 `M` 都不在作用域中。这个问题类似于从 C 函数中返回一个自动局部变量的地址：

```c
    char * esc_res(void)
    {
      char str [] = "local string";
      return str;
    }
```

局部声明的类型不仅可能通过结果类型逃逸，还可能通过与已有的类型变量合一而逃逸：

```ocaml
    fun y ->
      let module M = struct
            type t = Foo
            let r = y Foo
          end
      in ()
                      ^^^
    Error: This expression has type t but an expression was expected of type 'a
           The type constructor t would escape its scope
```

C 程序员对这类错误同样不会陌生：

```c
    char * y = (char*)0;
    void esc_ext(void)
    {
      char str [] = "local string";
      y = str;
    }
```

即使是顶层模块也有类型逃逸的问题。下面的例子取自 OCaml 类型检查器中的一条注释：

```ocaml
    let x = ref []
    module M = struct
       type t
       let _ = (x : t list ref)
    end
```

变量 `x` 具有非泛型的类型 `'_a list ref`。模块 `M` 定义了局部类型 `t`。类型标注使得在 `t` 之前定义的 `x` 具有类型 `x : t list ref`。看起来 `t` 在定义之前就被使用了。正如 Jacques Garrigue 所指出的，即使没有模块，也可能发生这种类型逃逸：

```ocaml
    let r = ref []
    type t = Foo
    let () = r := [Foo]
                   ^^^
    Error: This expression has type t but an expression was expected of type 'weak1
           The type constructor t would escape its scope
```

OCaml 不能对这样的逃逸视而不见。无论如何，类型构造子都不能在其声明的作用域之外使用。类型层级为类型构造子实施了这种类似区域的纪律。

为了类型泛化，OCaml 类型检查器已经支持区域：它提供了进入新区域的操作 `begin_def` 和退出（销毁）区域的操作 `end_def`，把类型与其所属区域关联起来，并在合一过程中追踪所有权的变化。剩下要做的，就是让类型声明进入一个新区域，并把所声明的类型构造子与这个区域关联起来。任何出现这个类型构造子的类型，都必须属于该类型声明区域之内的某个区域：类型构造子的声明必须支配它的所有使用。

前面说过，类型区域用一个正整数，即类型层级，来标识：它是区域的嵌套深度。每个类型都有字段 `level`，保存其所属区域的层级。类型构造子也需要类似的层级标注。原来，OCaml 的另一个机制恰好就是为此服务的。在 OCaml 程序中，类型构造子、数据构造子和项变量都可以被重新定义：一个类型可以被重新声明，一个变量可以被多次重新绑定。OCaml 依靠#emph[标识符]（见 `ident.ml`）来区分同一名字在不同声明或绑定下的出现。标识符包含名字和时间戳，时间戳是一个正数。全局可变变量 `Ident.currentstamp` 保存“当前时间”，每当声明或绑定创建一个新标识符时就把它向前推进。因此，标识符的时间戳就是它的绑定时间。用绑定时间把标识符与类型区域联系起来，是很自然的做法。如果把当前时间设为当前层级，新标识符的绑定时间就不会小于当前层级：它们被视为归当前类型区域所有。于是，不逃逸就意味着：一个类型的层级不小于该类型中每个类型构造子的绑定时间。

合一，尤其是与自由类型变量的合一，类似于赋值，可能改变一个类型的所有权，因此必须相应地更新类型层级。它也可以同时检查不逃逸性质是否依然成立：见 `Ctype.update_level`。

现在我们能读懂 OCaml 对局部模块，即表达式 `let module name = modl in body`，做类型检查的代码了。下面摘自 `typecore.ml`：

```ocaml
    | Pexp_letmodule(name, smodl, sbody) ->
        let ty = newvar() in
        (* remember the original level *)
        begin_def ();
        Ident.set_current_time ty.level;
        let context = Typetexp.narrow () in
        let modl = !type_module env smodl in
        let (id, new_env) = Env.enter_module name.txt modl.mod_type env in
        Ctype.init_def(Ident.current_time());
        Typetexp.widen context;
        let body = type_expect new_env sbody ty_expected in
        (* go back to original level   *)
        end_def ();
        (* Check that the local types declared in modl don't escape
           through the return type of body
        *)
        begin try
          Ctype.unify_var new_env ty body.exp_type
        with Unify _ ->
          raise(Error(loc, Scoping_let_module(name.txt, body.exp_type)))
        end;
        re {
          exp_desc = Texp_letmodule(id, name, modl, body);
          exp_loc = loc; exp_extra = [];
          exp_type = ty;
          exp_env = env }
```

类型变量 `ty` 用来接收为表达式推断出的类型。它在当前区域中创建。之后用 `begin_def()` 进入一个新的类型区域，并把标识符时间戳的时钟设为与新的 `current_level` 相对应。（时间戳时钟在创建新标识符之前才向前推进，所以传给 `Ident.set_current_time` 的实参是 `ty.level`，而不是增加后的 `current_level`。）因此，局部模块中声明的任何类型构造子，其绑定时间都是 `current_level` 或更大。`Ctype.init_def(Ident.current_time())` 把类型层级设为局部模块中最后一个标识符的绑定时间。于是，此后在检查 `body` 时新创建的所有类型，其层级都大于或等于局部模块中任何类型构造子的绑定时间。合一会监督每一次层级更新都保持这一不变式。最后，在最末尾与 `ty` 的合一（回想一下，`ty` 的区域在 `let module` 的区域之外）确保局部类型构造子都不会通过返回类型逃逸。

顺带一提，上面代码中的 `Typetexp.narrow ()` 和 `Typetexp.widen context` 为局部模块中的类型变量建立了一个新的上下文。这就是为什么

```ocaml
    fun (x:'a) -> let module M = struct let g (x:'a) = x end in M.g
```

推断出的类型是 `'a -> 'b -> 'b`，而不是 `'a -> 'a -> 'a`。上面代码中 `'a` 的两次出现是不同的类型变量。局部模块不与外围共享任何类型变量。

存在类型与局部模块中声明的类型非常相似：事实上，存在类型可以用一等局部模块来实现。因此，检查对存在类型做模式匹配（或者说打开存在包）时所创建的类型不会逃出该模式匹配子句，用的也是同样的技术：见 `Typecore.type_cases`。

== 层级的发现

Didier Rémy 是在攻读博士学位、研究记录和变体的类型推断时，发现基于层级的类型泛化算法的。（顺带一提，他把“层级”称为秩（rank），可惜如今 OCaml 类型检查器里用的术语是“层级”。）他在最初的 Caml（Categorical Abstract Machine Language，范畴抽象机语言）中实现了记录推断的原型。那个 Caml 是用 Caml 自身写成的，运行在 Le Lisp 之上，那时还没有 Caml Light，更不用说 OCaml 了。他得频繁地重新编译 Caml，而这要花很长时间。照他的说法，Caml 的类型推断是瓶颈：“编译器代码的核心是两个相互递归的函数，分别编译表达式和模式，合起来几百行代码，可光是对它们做类型检查就要 20 分钟左右！单单这一个文件在自举周期中所占的比例就高得不正常。那时在 LaTeX 中重新编译字体也要花好久，所以我想我们都习惯了把这类繁重的任务安排在喝咖啡之前——或者反过来。”Caml 的类型推断慢有几个原因。首先，实例化一个类型方案会创建整个类型的新副本——就连其中不含被量化变量、本可以共享的部分也要复制。每次与自由类型变量合一都做出现检查（就像我们的 eager 玩具算法那样），以及每次泛化都扫描整个类型环境，也提高了推断的时间复杂度。

Didier Rémy 决心加快这个过程。他说：

#quote(block: true)[
“所以，当我为记录和变体的类型检查编写原型时（这些类型是结构性的，往往比通常的 ML 类型大得多），我非常小心，在复杂度方面紧贴理论：
- 我在图上实现了 $O(n log n)$ 的合一——做路径压缩，并推迟出现检查；
- 我在泛化和实例化时始终保持类型中已引入的共享，不去破坏它；
- 最后，我引入了基于秩的类型泛化。”
]

这个高效的类型推断算法记载于 Rémy 的博士论文（法文）以及 1992 年的技术报告中。前面讲解的 `sound_lazy` 算法是 Rémy 算法的一个非常简单的模型，体现了它的主要特点。Xavier Leroy 在 Caml Light 中实现了类型层级以及基于层级的泛化。不过，出于种种原因，他实现的是类似 `sound_eager` 的版本，每次绑定自由类型变量时都做出现检查。

Didier Rémy 更喜欢从图的角度来看待秩，也就是层级。如果在抽象语法树中给每个节点加上类型标注，再加上表示共享类型的边，以及从被量化变量指向其量词的边，就得到一个图。自由类型变量的层级可以看作 De Bruijn 层级——一个指针，指向将要对该类型变量进行量化的 AST 节点。在 Hindley–Milner 系统中，这个 AST 节点必定是一个 `let` 节点。合一两个自由变量会在它们之间加上一条共享边，这就需要调整层级，以保持如下不变式：量词节点支配其所绑定变量的所有使用。（回想一下，对于图中的一个节点集合 `V`，支配节点是这样一个节点 `d`：从根到 `V` 中每个节点的所有路径都经过 `d`。）加上共享边可能造出一条不再经过原来支配节点的路径，可以说是让变量逃逸了，使它转而被一个作用域更大的 `let` 节点所支配。

从图的角度看待秩，被证明是富有成果的。基于秩的泛化很容易推广到对带多态字段的记录做类型检查。这种图的观点最终引出了 MLF。Didier Rémy 指出：“MLF 中的主要操作——提升绑定者——类似于计算两个节点之间的最小秩。”下面列出的 Rémy 关于 MLF 的两次报告描述了这个系统，并用若干动画演示了类型检查过程中秩的调整。他还指出，秩与《The Essence of ML Type Inference》所讲解的基于约束的 ML 类型推断表述是相容的。

=== 参考文献

A History of Caml. #link("http://caml.inria.fr/about/history.en.html") \
其中“The first implementation”一节描述了最初的 Caml。

François Pottier and Didier Rémy. The Essence of ML Type Inference. In _Advanced Topics in Types and Programming Languages_ (Benjamin C. Pierce, editor), Chapter 10, pages 389-489. MIT Press, 2005.

Didier Rémy. Extension of ML Type System with a Sorted Equational Theory on Types. Research Report 1766, Institut National de Recherche en Informatique et Automatique, Rocquencourt, 1992. #link("http://gallium.inria.fr/~remy/ftp/eq-theory-on-types.pdf")

Didier Rémy. A new look on MLF. #link("http://cristal.inria.fr/~remy/mlf/portland.pdf")

Didier Rémy. MLF for Everyone (Users, Implementers, and Designers). #link("http://cristal.inria.fr/~remy/mlf/mlf-for-everyone.pdf")

David McAllester. A logical algorithm for ML type inference. Proc. RTA'03, pp. 436-451. \
David McAllester 很久以后重新发现了这种高效的泛化。他还证明了，对于大多数实际程序，ML 类型推断的耗时与程序规模几乎成线性关系。

George Kuan and David MacQueen. Efficient ML Type Inference Using Ranked Type Variables. ML Workshop 2007. #link("http://people.cs.uchicago.edu/~gkuan/pubs/ml07-km.pdf") \
这篇论文比较了两种基于层级的 Hindley–Milner 推断算法：一种使用 `let` 层级，即本文讲解的做法；另一种依靠 λ 层级。论文为两种算法都构造了抽象机，并描述了它们的若干有趣的形式性质。SML/NJ 采用的是 λ 层级的做法。

Peter Sestoft. Programming Language Concepts. Springer Undergraduate Texts in Computer Science, July 2012. #link("http://www.itu.dk/people/sestoft/plc/") \
其第 6 章（见上述网页上的讲义幻灯片和例子）描述了 Rémy 算法的一个较简单的版本，本质上就是 `sound_eager`。

== 创建新鲜的类型变量

OCaml 类型检查器提供了两个创建新鲜类型变量的函数。这一节说明二者的区别。这两个函数定义在 `ctype.ml` 中，签名如下：

```ocaml
    newvar    : ?name:string -> unit -> type_exp
    newgenvar : ?name:string -> unit -> type_exp
```

两者都接收可选参数 `?name`，用来给变量命名；否则名字会自动选取。

函数 `newvar` 在 `current_level` 创建变量，而 `newgenvar` 在 `generic_level` 创建变量。在下面的代码中

```ocaml
    let ty1 = newvar () in
    unify env ty1 some_type

    let ty2 = newgenvar () in
    unify env ty2 some_type
```

`ty1` 和 `ty2` 的表现相同：类型变量都会被绑定到 `some_type`。由于 `current_level` 对应最内层的活跃区域，`some_type` 的层级等于或小于当前层级，所以在两种情形下都保持不变。

区别体现在下面两段代码中（第二段在 `typecore.ml` 中很常见）：

```ocaml
    let ty1 = newvar () in
    let list_type = newgenty (Tconstr(p_list, [ty1])) in
    let texp = instance env list_type in
    unify env texp some_type

    let ty2 = newgenvar () in
    let list_type = newgenty (Tconstr(p_list, [ty2])) in
    let texp = instance env list_type in
    unify env texp some_type
```

函数 `instance` 只在类型是泛型的时候才复制它——确切地说，是创建一个 `Tsubst` 节点。也就是说，在

```ocaml
    let ty = newvar () in instance env ty
```

中，`instance` 起恒等函数的作用。而在

```ocaml
    let ty = newgenvar () in instance env ty
```

中，`instance` 会复制这个变量。因此，在上面第一段代码中，末尾的 `unify` 可能通过实例化 `ty1` 而影响 `list_type`。在第二段代码中，`list_type` 不可能受影响，因为 `unify` 作用的是 `ty2` 的副本。

== 泛化的真实复杂度

OCaml 中的 `let` 泛化远比我们前面勾勒的复杂。这一节帮助读者体会泛化的真实复杂度。

OCaml 的 `let` 表达式的一般形式是

```ocaml
    let [rec] pattern = exp and pattern = exp ... in body
```

`let` 的类型检查器 `type_let` 在 `typecore.ml` 中有 160 行代码（不算模式的类型检查），它接收“模式–表达式”对的列表和递归标志。下面是它代码的结尾部分：

```ocaml
    begin_def ();
    ...
    let exp_list =
     List.map2
       (fun (spat, sexp) (pat, slot) -> .... (* 对表达式做类型检查 *)
         type_expect exp_env sexp pat.pat_type)
       spat_sexp_list pat_slot_list in
    ...
    end_def();
    List.iter2
      (fun pat exp ->
         if not (is_nonexpansive exp) then
           iter_pattern (fun pat -> generalize_expansive env pat.pat_type) pat)
      pat_list exp_list;
    List.iter
      (fun pat -> iter_pattern (fun pat -> generalize pat.pat_type) pat)
      pat_list;
    (List.combine pat_list exp_list, new_env, unpacks)
```

我们看到了熟悉的模式：

```ocaml
    begin_def(); ... newvar () ... end_def(); generalize
```

但这里还用 `generalize_expansive` 对类型多做了一次遍历。只有当表达式是 expansive 的，即可能有可见的效应——例如它是一个应用——时，才会调用这个函数。函数 `Ctype.generalize_expansive` 遍历它的参数 `type_expression`；每当遇到一个构造类型 `Tconstr(p,args)`（例如列表类型等），准备遍历其中某个 `arg` 时，`generalize_expansive` 会查看类型 `p` 的声明，看该参数的变型。如果 `arg` 是协变的，`generalize_expansive` 就遍历 `arg`，把其中层级高于 `current_level` 的组成部分的层级设为 `generic_level`。如果 `arg` 不是协变的（例如 `ref` 和 `array` 类型构造子的参数），就把 `arg` 中层级高于当前层级的组成部分的层级设为 `current_level`。随后的 `generalize` 会保留这些层级不变。所谓放宽的值限制就是这样实现的，正是它为下面的 `x` 推断出了多态类型：

```ocaml
    # let x = (fun y -> print_string "ok"; y) [];;
    ok
    val x : 'a list = []
```

这里，`x` 被绑定到一个应用，它在语法上不是值，而且是 expansive 的。对它求值显然有可见的效应。然而，`x` 的类型还是被泛化了，因为 `list` 类型对其参数是协变的。SML 则不会这样做。

=== 参考文献

Jacques Garrigue. Relaxing the Value Restriction. FLOPS 2004, pp. 196-213.
