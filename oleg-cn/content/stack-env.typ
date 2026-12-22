#import "../common.typ": *

= 以栈作变量绑定环境：借动态绑定实现词法绑定，严格的与惰性的 <oleg-stack-env>

#note[原文：#link("https://okmij.org/ftp/continuations/stack-env.html")[Stack as the variable binding environment: lexical binding via dynamic binding, strict and lazy]，作者最后更新于 2023 年 7 月 19 日。]

#note[相关文章：本文集所收的《动态绑定、绑定求值上下文与（定界）控制效应》《自由变量与自由效应——代数效应与 handler 浅说》。]

我们演示如何用动态绑定来实现词法绑定。这样一来，就可以把词法作用域的高阶函数原样引入一个现有的一阶语言，而不必为了处理变量绑定环境而重写它的编译器或解释器。这种方法对严格求值和惰性求值都适用，对定界动态绑定尤其有启发。它的应用包括可扩展的解释器和编译器，以及分阶段。

== 引言

在高阶程序中处理变量引用，最为人熟悉、任何教科书都会讲的方法是变量绑定环境：变量名与其所绑定的值之间的关联。在解释器（`eval` 函数）中，环境是它的参数之一。编译后的函数把环境作为一个额外的参数来接收。含变量的项通常被理解为从环境到值域的函数。

本文演示处理变量引用的另一种非常规的方法。它源于这样的观察：一个（由 let）绑定的变量，只有在控制仍停留在相应 let 表达式的体内时才能使用。用解释器的话说，只有当解释器还在处理那个 let 形式、它仍在解释器的栈上时，才能访问该变量。因此，要找到与约束变量关联的值，我们可以搜索栈——或者更好的办法是，直接指向栈上存放该值的那个位置。

这是一个非常诱人的想法，似乎是实现高阶语言时人们最先想到的。J. McCarthy 和 A. Turing 最先想到的确实就是它。可惜，这个想法——如今称为动态绑定——是有缺陷的（Turing 很快就意识到了）。要把函数当作一等的，能把它们作为参数传递、作为结果返回，词法绑定是必不可少的。

本文要演示的是——也许出人意料——在严格和惰性两种设定下，词法绑定都可以借助动态绑定来实现。

这种另类方法的主要优点，是使变量成为一个#emph[模块化的]特性：变量和（一等）函数可以加入一阶语言，而无需对后者做任何改动，无需为了传递环境而重写一阶片段（数、字符串等）的解释。我们可以编写可扩展的解释器和编译器。另一个应用是分阶段的一种出奇简单的实现。

动态绑定可以用许多方式实现。其中用定界控制的那种实现特别富于启发。顺带一提，它表明了可多次调用（multi-shot，即非仿射）的定界 continuation 的必要性——这也许是除非确定性之外，这种定界 continuation 第一个不平凡的用途。

另一个洞见是：let 表达式——在 lambda 演算中常被看作不过是语法糖——结果比 lambda 抽象更为基本。

=== 参考文献

#link("https://okmij.org/ftp/continuations/lexdyn.ml")[`lexdyn.ml`]（20K） \
本文所附的完整代码，含许多测试和例子

#link("https://okmij.org/ftp/Computation/dynamic-binding.html")[Dynamic Binding]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）

#link("https://okmij.org/ftp/tagless-final/cookbook.html#simple-staging")[A surprisingly simple implementation of staging]（已收入本文集的《tagless-final 风格：应用与例子》）

== 示例语言

为了说明问题，我们引入一系列（简单类型的）语言，从最基本的开始，逐步加入越来越多的特性。我们将看到，它们的实现同样是可扩展的。

我们通过用 OCaml 编写解释器来实现这些语言——事实上，针对不同的求值策略写了好几个。因此，把这些语言作为 DSL 嵌入 OCaml 会有帮助。我们将使用 tagless-final 嵌入，因为它更富于启发，也更容易扩展。后一点尤其重要：实现的可扩展性正是要点之一。

基础语言是最简单的一阶语言，有整数和整数运算，以及应用（应用的是内置函数，因为目前还没有办法定义函数）。作为 tagless-final DSL，这个语言（它的操作——语法——和类型）由下面的 OCaml 签名描述。

```ocaml
        module type fo = sig
          type 'a exp                           (* 表达式 *)

          val int : int -> int exp              (* 整数字面量 *)
          val ( + ) : int exp -> int exp -> int exp
          val ( - ) : int exp -> int exp -> int exp

          val (//)  : ('a -> 'b) exp -> 'a exp -> 'b exp   (* 应用，左结合 *)
        end
```

类型为 `t` 的 DSL 表达式，由（抽象）类型 `t exp` 的 OCaml 表达式来表示。例如，OCaml 表达式 `int 1` 表示 DSL 的整数字面量 `1`。下面是一个更复杂的 DSL 表达式（的 OCaml 表示）：

```ocaml
        let exfo = int 1 + int 2 - int 3 - int 4
```

应用用（左结合的）运算符 `//` 表示。内置函数很容易添加，不过我们的例子用不着。

第二个语言 `fol` 给 `fo` 扩充了定义：let 表达式和变量：

```ocaml
        module type fol = sig
          include fo
          type 'a var
          val newvar : string -> 'a var
          val var    : 'a var -> 'a exp
          val let_   : 'a var -> 'a exp -> (unit -> 'b exp) -> 'b exp
        end
```

类型 `'a var` 描述变量，它们由 `newvar` 从无限的供应中创建出来。`newvar` 的参数是名字，只用于跟踪，这相当有用，尤其是对后面的按需调用而言。#footnote[译注　原文写作“`var` 的第一个参数”，按上下文实指 `newvar` 的参数。]变量本身#emph[不是]表达式：要用 `var` 来引用它们（这可能是、而且实际上将会是一个有效应的操作）。let 表达式的体是一个 thunk：何时对它求值由 `let_` 控制。

一个示例 `fol` 项可能是这样的：

```ocaml
        let x = newvar "x"
        let y = newvar "y"

        let exfol =
          let_ x (int 10 - int 5) @@ fun () ->
          let_ y (int 1 + var x)  @@ fun () ->
          let_ x (var x + var y)  @@ fun () ->
          var x + var y
```

前两行创建了 `exfol` 中要用的变量。（下文假定例子中出现的所有变量都已类似地创建好了。）

最后，我们加入由 lambda 表达式构建的一等函数，使语言成为高阶的：

```ocaml
        module type ho = sig
          include fol
          val lam : 'a var -> (unit -> 'b exp) -> ('a -> 'b) exp
        end
```

例如，给参数加二的匿名函数表示为 `lam x (fun () -> var x + int 2)`。#footnote[译注　原文写作 `lam x (fun () -> x + int 2)`，漏了 `var`。]

下面是几个用到 `ho` 全部设施（包括从 `fo` 和 `fol` 继承来的）的示例表达式：

```ocaml
        let ex0 =
           (lam x @@ fun () -> let_ y (var x + var x) @@ fun () -> var y + var y)
           // int 10

        let ex1 = (lam x @@ fun () ->
                     let_ y (var x + var x) @@ fun () ->
                       lam z @@ fun () -> var z + (var z + (var y + var y)))
                   // (int 10 - int 5)
                   // (int 20 - int 10)

        let exd =
          let_ h (lam f @@ fun () -> let_ x (int 10) @@ fun () -> var f // var x) @@ fun () ->
          let_ x (int 1) @@ fun () ->
          var h // (lam y (fun () -> var x + var y))
```

最后一个例子 `exd` 特意在不同的上下文中使用同一个变量 `x`，以突出词法绑定与动态绑定的区别。

== 实现：一阶片段

我们将为这些 DSL 编写许多解释器，本节从 `fo` 开始。对 tagless-final DSL 而言，解释器不是一个单独的（`eval`）函数；而是 `fo` 签名的一个实现，给出 DSL 每种表达式形式的实现（解释，或者说指称）。

我们选择最简单的元循环解释器，它把 `fo` DSL 解释为 OCaml 的一个子集。因此，类型 `t exp` 实现为 `t`，DSL 的整数字面量就是 OCaml 的整数，DSL 的加法和减法就是 OCaml 的加法和减法（另外打印跟踪信息），DSL 的应用就是 OCaml 的应用。其他的解释器也是可能的：美化打印器或代码生成器。

```ocaml
        module FO = struct
          type 'a exp = 'a

          let int : int -> int exp = Fun.id
          let ( + ) : int exp -> int exp -> int exp = fun x y ->
            Printf.printf "Adding %d and %d\n" x y; x + y
          let ( - ) : int exp -> int exp -> int exp = fun x y ->
            Printf.printf "Subtracting %d and %d\n" x y; x - y

          let (//) : ('a -> 'b) exp -> 'a exp -> 'b exp = (@@)
        end
```

这样定义的 `FO` 可以立即用来对示例项 `exfo` 求值，得到 `-4`，并打印出加减运算的跟踪信息。

== 动态绑定

前面说过，一想到变量，人们最先想到的就是动态绑定。它可以用下面的操作来描述：

```ocaml
        module type dynbind = sig
          type 'a dynvar
          val dnew : ?init:'a -> unit -> 'a dynvar
          val dlet : 'a dynvar -> 'a -> (unit -> 'w) -> 'w
          val dref : 'a dynvar -> 'a
        end
```

操作 `dnew` 创建一个新的 dynvar，即动态绑定的变量，可以带默认值。操作 `dlet` 接受一个 dynvar、一个值和一个 thunk，把给定的值绑定到给定的 dynvar 上，以此扩充动态环境，并在扩充后的环境中对 thunk 求值。最后，`dref` 取得动态上最近的外围 dlet 与该 dynvar 关联的值（如果指定了默认值而变量未被绑定，则取默认值）。

这个签名有好几种实现。最简单的使用引用单元：即所谓的“浅绑定”。

```ocaml
        module DBShallow = struct
          type 'a dynvar = 'a option ref

          let dnew : ?init:'a -> unit -> 'a dynvar = fun ?init () -> ref init

          let dlet : 'a dynvar -> 'a -> (unit -> 'w) -> 'w = fun dv e body ->
            let vold = !dv in
            dv := Some e;
            match body () with
            | r -> dv := vold; r
            | exception e -> dv := vold; raise e

          let dref : 'a dynvar -> 'a = function
            | {contents = Some x} -> x
            | _ -> failwith "unbound dynamic variable"
        end
```

也可以借助定界控制来实现动态绑定——即所谓的定界动态绑定（`DDB`）。在这种实现中，对 dynvar 解引用，名副其实地就是回到求值栈上存放所绑定值的那个位置去取值（作为 `dlet` 栈帧的一部分）。最后，动态绑定就是所谓的“reader 效应”，可以用任何代数效应设施来实现（例如 OCaml 5 的“一次性”代数效应）。

=== 参考文献

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#DDBinding")[Delimited Dynamic Binding]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》）

== 纯的 let 绑定就是动态绑定

我们转向语言 `fol`，它给 `fo` 扩充了变量和 let 表达式。变量只有在绑定它的 let 表达式的作用域之内才能访问。在 `fol` 中，let 表达式的作用域——即控制停留在其体内的期间——不能被中断、捕获或恢复。因此，词法作用域与动态作用域是一致的，我们可以用动态绑定来实现 let 表达式和变量。动态绑定的好处是，它可以模块化地加入一个现有的语言，而无需对后者做任何改动——下面就来演示。

`fol` 的解释器是 `FO` 的真扩展：原样包含 `FO`，并加上对新设施——变量和绑定——的解释：

```ocaml
        module FOL(D:dynbind) = struct
          include FO

          type 'a var = string * 'a D.dynvar    (* 名字用于跟踪 *)

          let newvar : string -> 'a var = fun name -> (name, D.dnew ())

          let var : 'a var -> 'a exp = fun (name,dv) ->
              Printf.printf "Needing %s...\n" name; D.dref dv

          let let_ : 'a var -> 'a exp -> (unit -> 'b exp) -> 'b exp =
            fun (name,dv) e body ->
              Printf.printf "Binding %s...\n" name; D.dlet dv e body
        end
```

实质上，DSL 的变量实现为 dynvar，`var` 就是 `dref`，`let_` 就是 `dlet`。特别地，访问变量是一个（reader）效应。

`FOL` 解释器以动态绑定的实现为参数。测试见所附代码，其中分别使用了动态绑定的 `DBShallow` 实现和 `DDB` 实现。

我们必须再次强调，这里没有任何显式的环境，一阶片段 `FO` 也是原样使用的，没有任何修改。一阶片段对变量一无所知。

== 高阶函数：变量捕获

人们可能想用类似的方式添加高阶函数，作为 `let` 的简单推广：

```ocaml
        module HODB(D:dynbind) = struct
          include FOL(D)
          let lam : 'a var -> (unit -> 'b exp) -> ('a -> 'b) exp = fun v body ->
            fun e -> let_ v e body
        end
```

最初的 Lisp 就是这么做的。它确实非常直观、优雅——事实上，太直观了。试着解释我们的例子，问题就暴露出来了：`ex0` 能运行并给出预期的结果，而解释 `ex1`（下面再列一次）

```ocaml
        let ex1 = (lam x @@ fun () ->
                     let_ y (var x + var x) @@ fun () ->
                       lam z @@ fun () -> var z + (var z + (var y + var y)))
                   // (int 10 - int 5)
                   // (int 20 - int 10)
```

却以“unbound dynamic variable”告终；从跟踪信息看，出错是在访问 `y` 的时候。仔细看就会发现，`lam z` 虽然定义在 `let_ y` 的作用域之内，却是在那个 let 表达式的动态作用域之外被应用的。例子 `exd` 展示了一个更隐蔽的错误：

```ocaml
        let exd =
          let_ h (lam f @@ fun () -> let_ x (int 10) @@ fun () -> var f // var x) @@ fun () ->
          let_ x (int 1) @@ fun () ->
          var h // (lam y (fun () -> var x + var y))
```

用 `HODB` 解释它，顺利结束；结果是 `20`，这大概不是人们所预期的。有了一等函数，词法绑定就不再与动态绑定一致了。

解决办法也是老办法，是 Landin 早在 1960 年代提出的：闭包，它携带着函数定义处的变量环境。以后应用该函数时，函数体在其定义处的环境中求值，而不是在应用处的环境中求值。如果使用一种扩展的、允许捕获和恢复动态环境的动态绑定设施，我们就可以照字面实现这个标准的、教科书上的解决办法：

```ocaml
        module type db_capture = sig
          include dynbind

          type env
          val current_env : unit -> env
          val with_env    : env -> (unit -> 'w) -> 'w
        end
```

操作 `current_env` 捕获当前环境，并把它作为一个不透明的值（抽象类型 `env` 的值）返回。操作 `with_env` 接受一个 `env` 和一个 `thunk`，在把 `env` 附加到当前环境之后所得的环境中对 thunk 求值。

给定 `db_capture` 的一个实现，词法的一等函数就可以#emph[照字面]按教科书所说的那样实现：

```ocaml
        module HO(D:db_capture) = struct
          include FOL(D)

          let lam : 'a var -> (unit -> 'b exp) -> ('a -> 'b) exp = fun v body ->
            let env = D.current_env () in   (* lam 定义处的环境 *)
            fun e ->
              D.with_env env @@ fun () -> let_ v e body
        end
```

lambda 表达式的体在其定义处的环境中求值。

== 捕获动态环境

由此我们看到，词法作用域可以用一种扩展的动态绑定 `db_capture` 来刻画——即扩充了捕获和恢复动态环境的操作。现在我们来证明，这些操作可以用普通的动态绑定（外加构建序列的设施，或者至少是类似函数复合的东西）来实现。

证明是构造性的：下面的函子在给定 `dynbind` 的一个实现时，给出 `db_capture` 的一个实现：

```ocaml
        module DBCapture(D:dynbind) = struct
          include D
          type env = {k: 'w. (unit -> 'w) -> 'w}

          let with_env : env -> (unit -> 'w) -> 'w = fun {k} body -> k body

          let env_acc = dnew ~init:{k=fun b -> b ()} ()

          let current_env : unit -> env = fun () -> dref env_acc

          let dlet : 'a dynvar -> 'a -> (unit -> 'w) -> 'w = fun dv e body ->
            let env = current_env () in
            D.dlet env_acc {k = fun b -> env.k (fun () -> D.dlet dv e b)} @@ fun () ->
              D.dlet dv e body
        end
```

诀窍在于动态变量 `env_acc`，它累积当前的动态环境。`dlet` 表达式把它即将建立的绑定记录在 `env_acc` 中。

函子 `DBCapture` 给定 `dynbind` 的任何实现，都能通用地构建出 `db_capture` 的实现。不过，对于 `dynbind` 的某个特定实现，`db_capture` 可能有更高效的实现。例如，所附代码给出了一个基于 `DDB` 的高效 `db_capture` 实现，它使用多提示符的定界控制（在 OCaml 中由 `delimcc` 库支持）。顺带一提，捕获环境需要可多次调用的定界控制，而 OCaml 5 的代数效应#emph[不]支持这种控制。原来，需要可多次调用的定界控制的，不只是非确定性的实现。

=== 参考文献

#link("https://okmij.org/ftp/continuations/lexdyn.ml")[`lexdyn.ml`]（20K） \
本文所附的完整代码

== 按名调用与按需调用

在按名调用的求值策略中，变量绑定的是表达式而不是值；求值发生在需要值的时候，即要返回整体结果或执行算术运算的时候。让我们的 DSL 采用按名调用要麻烦一些，因为 DSL 的求值策略与宿主语言的不同，我们再也不能搭宿主语言的便车了：直截了当的元循环解释不再可行。尽管如此，我们仍可以像前面描述的那样，模块化地引入变量和变量绑定。一个复杂之处是，我们在 `fol` 的解释器中就需要捕获环境：在按名调用下，即使没有一等函数，词法作用域和动态作用域也不相同。

按需调用，即惰性求值，是带结果记忆的按名调用。惰性表达式要等到需要其结果时才求值。那时对表达式求值，并把结果记忆下来。因此，惰性的#emph[参数]表达式至多求值一次。动态绑定常常包括一个操作 `dset`，用来改变作用域内某个动态变量的绑定（特别地，`DDB` 支持这样的操作；给 `DBShallow` 加上它也很容易）。在 `var` 操作的实现中使用 `dset`，就足以把按名调用变成按需调用。

=== 参考文献

#link("https://okmij.org/ftp/continuations/lexdyn.ml")[`lexdyn.ml`]（20K） \
本文所附的完整代码

== 借助定界 continuation 的按需调用

下面这两段旧代码，如今主要只有历史意义，它们在带 shift 和 reset 的按值调用 lambda 演算中实现了惰性求值。第一段代码是 2005 年用 Scheme 写的。一个改进的版本用 OCaml 写成，使用 delimcc，是 2017 年 7 月在与 Petros Barbagiannis 的讨论中实现的。那个版本最终促成了本文。

当时的目标是把按需调用与定界控制联系起来。我最终认识到，这与定界控制无关，而是关乎动态绑定（动态绑定可以用定界控制实现，也可以用别的方式实现）。

=== 参考文献

#link("https://okmij.org/ftp/continuations/cbn_delimcc1.ml")[`cbn_delimcc1.ml`]（8K） \
OCaml 实现，2017 年 7 月 7 日。它把嵌入的 DSL 用较为常规的代数数据类型来表示（深嵌入）。解释器（`eval`）就是对该数据类型的 fold。

#link("https://okmij.org/ftp/Scheme/lazy-eval.scm")[`lazy-eval.scm`]（6K） \
完整的实现以及几个说明性的例子，包括递归定义的 Fibonacci 流。这段代码最初写于 2005 年 2 月 21 日。2008 年 12 月 28 日的版本增加了对惰性表达式的方便的自动识别，以及更多例子。

Ronald Garcia, Andrew Lumsdaine and Amr Sabry: Lazy Evaluation and Delimited Control. Logical Methods in Computer Science, July 11, 2010, Volume 6, Issue 3

== 结论

由此我们看到：

- 变量和变量绑定，乃至词法绑定的高阶函数，都可以模块化地加入一个一阶语言，而不必为了传递变量环境而重写它的解释。
- 解释器的栈可以充当变量绑定环境。
- let 形式比 lambda 更为基本：lambda 形式可以说是一种“截短的”、带有所捕获环境的 let 形式。
