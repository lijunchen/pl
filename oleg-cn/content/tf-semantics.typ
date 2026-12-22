#import "../common.typ": *

= 求值器、正规化器、归约器：从指称语义到操作语义 <oleg-tf-semantics>

#note[原文：#link("https://okmij.org/ftp/tagless-final/semantics.html")[Evaluators, Normalizers, Reducers: from denotational to operational semantics]，作者最后更新于 2019 年 6 月 10 日。]

== 引言

我们以带 de Bruijn 索引变量、整数和整数运算的按值调用无类型 lambda 演算为例，把它嵌入 OCaml，并演示几个解释器。其中值得注意的是两个正规化器，它们把一个 lambda 演算项变成对应的值项（弱正规形）——如果存在的话。一个正规化器是“指称式的”，基于 normalization by evaluation。另一个是归约器。

归约器通过逐次重写来正规化项——找到一个可约式并归约它——直到要么卡住，要么产生一个值。归约器经过插桩，可以统计归约步数。归约器写得尽可能接近人们熟悉的该演算的大步操作语义或结构操作语义。因此，可以相信它统计的归约步数代表了项归约的复杂度。

tagless-final 风格是围绕着把嵌入式 DSL 的项组合式地映射到某个 `repr` 域中的值——即指称语义——而设计的。以 tagless-final 风格给出操作语义，看起来根本不可能。毕竟，要找到可约式，我们必须对项作模式匹配。执行一次应用，即代入抽象体，需要更多的模式匹配。tagless-final 项并不是用数据类型（AST）表示的；我们怎么对它们作模式匹配呢？本文给出了演示，讲解如何以 tagless-final 风格寻找可约式并作代换。结果表明，操作语义不仅可能，而且相对直接，甚至有好处（例如，当所讨论的变量不出现在项中时，让我们可以把代入短路掉）。

=== 版本

当前版本为 2019 年 6 月，基于 2011 年写的一些片段。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/reducer.ml")[`reducer.ml`]（23K） \
所有解释器的完整代码，以及许多例子和测试

== 演算及其指称语义

我们的演算是带 de Bruijn 索引变量、整数，以及整数加一和按零分支运算的无类型按值调用 lambda 演算。它可以表述为下面的 OCaml 签名：

```ocaml
        module type Lambda = sig
          type repr

          val vz  : repr               (* De Bruijn 索引为 0 的变量 *)
          val vs  : repr -> repr       (* 下一个 De Bruijn 索引（弱化） *)

          val lam : repr -> repr       (* 抽象 *)
          val (/) : repr -> repr -> repr  (* 应用 *)

              (* 常量 *)
          val int : int  -> repr                (* 整数字面量 *)
          val inc : repr -> repr                (* 后继 *)
          val ifz : repr * repr * repr -> repr  (* 按零分支 *)
        end
```

这个演算是代数签名上的 lambda 演算的一个实例，在我们的情形中，签名包含每个自然数对应的零元函数符号（常量）、表示后继的一元常量 `inc`，以及三元常量 `ifz`。顺便说一句，完整的 `Lambda` 签名也是代数的。

签名 `Lambda` 可以读作该语言的上下文无关文法：`repr` 是开始符号，`lam`、`inc` 等是终结符。用常规的 CFG 记法，它看起来像这样：

```
        repr -> "vz"
        repr -> "vs" repr
        repr -> "lam" repr
        ...
```

例如，这个文法可以推导出 `lam vz`——恒等组合子。

OCaml 程序员可能会把 `Lambda` 看作定义了一组用来构造嵌入演算之项的 OCaml 函数。所有这样的项都表示为抽象类型 `repr` 的 OCaml 值。于是 `vz` 是索引为 0 的自由变量的项，而 `lam` 是一个 OCaml 函数，给定抽象体的项，它构造出 lambda 抽象项。因此 `lam vz` 是一个 OCaml 表达式，它求值为表示恒等组合子的、类型为 `repr` 的值。由于我们用 OCaml 表达式来构造 lambda 演算项，我们在运算符的位置（fixity）、括号、应用运算的结合方向与优先级等方面遵循 OCaml 的语法约定。例如，`lam (lam (vs vz))` 表示 K 组合子。我们可以用 `@@`——OCaml 中右结合、低优先级的应用运算符——把这个表达式写成不带括号的 `lam @@ lam @@ vs vz`。第二个 Church 数看起来是 `lam @@ lam @@ vs vz / (vs vz / vz)`（在 OCaml 中，斜杠是中缀运算符，优先级比 `@@` 高）。

规定 `vz`、`lam` 等运算的含义，就是实现 `Lambda` 签名。一个实现，比如下面的 `NativeEval`，具体地说明 `repr` 是什么——以及 `vz`、`lam` 等运算究竟如何构造表示自由变量、抽象等项的 `repr` 值。换句话说，`Lambda` 的实现说明了如何从每个项的直接子项的 `repr` 值计算出它的含义，即 `repr` 值。因此 `Lambda` 的实现规定了演算的一种指称语义。

具体来说，`NativeEval` 把闭 lambda 项映射为 OCaml 整数或 OCaml 函数。演算是无类型的；因此语义域是下面的不交并 `v`。我们还必须考虑开放项，因此引入环境：一个由 `v` 值组成的表，其中的值假定为各个自由变量的含义。表按 de Bruijn 索引排序。于是项的含义 `repr` 是一个从环境到 `v` 的#emph[部分]函数（如果环境没有给出项中所有自由变量的含义，我们就无从赋予这个项任何意义）：

```ocaml
        module NativeEval = struct
          [@@@warning "-8"]                  (* 标注：部分模式匹配是有意的，不要警告 *)
          type v =                           (* 值域 *)
            | I of int
            | A of (v->v)                       (* 一般来说是部分函数 *)
          type repr = v list -> v               (* 也是部分函数 *)

          let vz    = fun (h::_) -> h
          let vs e  = fun (_::t) -> e t
          let lam e = fun env -> A (fun x -> e (x::env))
          let (/) e1 e2 = fun env ->
            match e1 env with A f -> f (e2 env)

          let int x = fun _ -> I x
          let inc e = fun env -> match e env with I x -> I (x+1) (* 部分的 *)
          let ifz (e1,e2,e3) = fun env -> match e1 env with      (* 部分的 *)
          | I 0            -> (e2 / (int 0)) env
          | I n when n > 0 -> (e3 / (int (n-1))) env
        end
```

现在 `ifz(n,v1,v2)` 的确切含义应该清楚了：`n` 应当是整数；`v1` 和 `v2` 是函数。如果 `n` 的含义是 0，`ifz(n,v1,v2)` 就相当于把 `v1` 应用于 0；否则，`ifz(n,v1,v2)` 的含义与把 `v2` 应用于 `n` 的前驱相同。换句话说，`ifz` 是整数上的模式匹配器（解构子）。

`NativeEval` 只是 `Lambda` 的一个实现。另一个称为 `Show` 的实现把每个项映射为一个字符串，即该项的美化打印表示。读者不妨自己写写这个实现（然后与附带代码中的实现比较）。

== 初始代数语义：语法的语义

一个 lambda 项，比如 `lam vz`，在 `NativeEval` 解释下的含义是 `NativeEval.v` 上的恒等函数。然而按照 `Show` 实现，同一个项的含义是字符串 `"Lx1. x1"`。人们可能会问：项 `lam vz` 本身是什么意思？一个油滑的回答是：以 tagless-final 风格嵌入的项，其含义就是它的解释让它具有的含义。从技术上说，嵌入的项可以看作一个函数，它接受对其语法形式的一种解释（即其签名的一个实现），返回由该实现产生的 `repr` 值。用 OCaml 来说：

```ocaml
        type lambda = {e: 'a. (module Lambda with type repr = 'a) -> 'a}
```

`Lambda` 的不同实现一般为 `repr` 选择不同的具体类型——因此类型 `lambda` 代表一个多态函数：在 `'a.` 之前有一个隐含的 `forall`，量化这个类型变量。而且，`lambda` 是一等的多态函数：我们确实想把项作为参数传给别的函数。在 OCaml 中，一等多态值必须嵌在一个记录中（在我们的情形中，是带字段 `e` 的记录）。由于我们选择用模块表示 tagless-final 的签名和实现，`lambda` 的参数是一个模块类型的值：OCaml 有一等模块。我们同样可以使用 OCaml 的记录或对象——在后续的文章中我们会用类似的东西。模块更方便，我们暂且使用模块。

尽管 `lambda` 是对嵌入项固有含义问题的油滑的技术性回答，却也可以认真看待。事实上，我们可以定义一种指称语义，在其中我们的 lambda 演算项的含义确实就是 `lambda`。这是 `Lambda` 最平庸的——可以说是“语法的”——实现。我们只给出有代表性的部分；读者不妨作为练习把它补完。

```ocaml
        module LambdaSelf : (Lambda with type repr = lambda) = struct
          type repr = lambda
          let vz = {e = fun (type a) (module L : Lambda with type repr = a) ->
            L.vz}
          let vs e = {e = fun (type a) ((module L : Lambda with type repr = a) as l)->
            L.vs (e.e l)}
          let lam e = {e = fun (type a) ((module L : Lambda with type repr = a) as l)->
            L.lam (e.e l)}
        ...
        end
```

现在可以说 `lam vz` “本身”是什么意思了：它说明如何解释它自己——无论用户提供的是什么解释器。也就是说，`lam vz` 接受一个解释器作为参数，指挥它找出 `vz` 的含义，并用 `lam` 的解释来构建完整的指称。因此，嵌入项的“内在”含义，就是按照其结构来引导对它的解释。这不就是#emph[语法]的意思吗？（上面的实现为什么叫 `LambdaSelf`，在后续文章中就会清楚。）

上面的话可以说得更“数学”一些：我们已经提到 `Lambda` 是一个代数签名。因此它的实现——`NativeEval`、`Show`、`LambdaSelf` 以及下面的许多其他实现——都是 `Lambda` 代数。每个代数都有它自己的 `repr` 值集合（载体集），支持 `vz`、`vs` 等运算。在所有 `Lambda` 代数中，`LambdaSelf` 是特殊的：它是所谓的“字”代数，是一个初始代数。对任何 `Lambda` 代数 `L`，都存在唯一一个“尊重”这些运算的全函数 `Lambda.repr -> L.repr`：唯一的同态。事实上，`Lambda` 签名的任何实现恰好就是那个同态的定义。例如，正如我们马上会看到的，把 `NativeEval` 解释器作为一等模块参数传给一个 `LambdaSelf` 项，就得到了 `NativeEval` 对该项的解释。

`LambdaSelf` 虽然平庸，却富有启发，在实践中也很有用。首先，它让我们能方便地写出项并让它们得到解释。下面是几个示例项：

```ocaml
        open LambdaSelf
        let ci = lam vz
        let ck = lam @@ lam @@ vs vz                  (* K 组合子 *)
        let c2 = lam @@ lam @@ vs vz / (vs vz / vz)   (* 第二个 Church 数 *)

        let et3 = lam @@ inc(inc(vz / int 1))        (* 高阶的，数值的 *)
        let et3a = et3 / (lam @@ inc(inc(inc vz)))

        let delta  : lambda = lam @@ vz / vz
        let lomega : lambda = lam @@ delta / delta
```

它们的类型都是 `lambda`，而且在所有情况下都是推断出来的（尽管我们常常更愿意把类型作为标注显式写出，以确保我们定义的是一个正确的嵌入项）。我们用 OCaml 定义给嵌入项命名；而且，我们可以用这些名字把已经定义的项并入新的项中（见 `et3a` 和 `lomega`）。

稍微复杂一点的是 applicative 不动点组合子，

```ocaml
        let fixa : lambda =
          lam (vz /
               (lam @@ delta / (lam @@ vs (vs vz) / (lam (delta / vs vz / vz))) / vz))
```

我们用它对第二个加数作归纳，定义把两个数相加的递归函数：

```ocaml
        let add : lambda =
          lam @@ fixa / (lam @@ lam @@
                         let y = vz and self = vs vz and x = vs (vs vz) in
                         ifz(y, lam @@ vs x, lam @@ inc(vs self / vz)))
```

我们再次利用 OCaml 的 let 绑定，给 de Bruijn 索引起有意义的名字。

正如前面所说，`lambda` 项求值起来也很直接：

```ocaml
        let eval : lambda -> NativeEval.v = fun {e} -> e (module NativeEval) []
```

求值器接受一个（闭的）`lambda` 项，把 `NativeEval` 实现作为一等模块传给它，再把得到的 `repr` 值应用于空环境。于是我们可以试试

```ocaml
        eval Sample.et3a
          (* NativeEval.I 6 : NativeEval.v *)

        eval LambdaSelf.(add / int 1 / int 4)
          (* NativeEval.I 5 : NativeEval.v *)
```

（求值结果显示在注释中。）类似地，我们定义 `show : lambda -> string`，使 `show c2` 给出 `"Lx1. Lx2. x1 (x1 x2)"`。打印项时，为了可读性我们使用具体的变量名。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Algebra.html")[Algebras]（已收入本文集的《代数》）：泛代数讲义，详细讲解了初始代数

#link("https://okmij.org/ftp/tagless-final/course/index.html#fin-OCaml")[Tagless-final with objects]（已收入本文集的《有类型的 tagless-final 解释：入门课》） \
一个更简单的 tagless-final DSL 嵌入例子，使用对象（即可扩展记录）

== 求值正规化器

我们现在转向正规化器，它们把一个闭 `Lambda` 项变换为对应的弱正规形——如果不存在则发散。弱正规形——也称为值——是具有特定形状的闭项：要么是 `int x`（`x` 为某个整数），要么是 `lam e`（`e` 为某个项）。正规化器与前面的 `eval : lambda -> NativeEval.v` 和 `show : lambda -> string` 的不同之处在于，它们把一个 lambda 项映射为另一个 lambda 项。因此下面要描述的两个正规化器的类型都是 `lambda -> lambda`。恒等函数也有这个类型；然而正规化器返回的总是一个值 lambda 项。

我们的第一个正规化器是“指称式的”，因而很容易用 tagless-final 风格写出来。事实上，它的大部分代码我们已经写过了：`NativeEval`，它把一个 `lambda` 项映射为其 `NativeEval.v` 含义。只要我们能把这个含义变回值 lambda 项就好了……我们试试：

```ocaml
        let rec dyn : NativeEval.v -> lambda = function
         | NativeEval.I x -> LambdaSelf.int x
         | NativeEval.A f -> LambdaSelf.lam (dyn (f ???))
```

由于上面的 `f` 是一个 `v -> v` 函数，我们必须把它应用于某个东西，使得结果容易转换为表示抽象体的 `lambda`。简单的解决办法是给 `NativeEval.v` 数据类型再添一个变体，用于正在重建的项：

```ocaml
        type v =
          | I of int
          | A of (v->v)
          | T of lambda
```

然后

```ocaml
        let rec dyn : v -> lambda = function
          | I x -> LambdaSelf.int x
          | T e -> e
          | A f -> LambdaSelf.lam (dyn (f (T LambdaSelf.vz)))
```

希望函数 `f` 在收到 `T LambdaSelf.vz` 时会产生 `T e`，其中 `e` 是对应于抽象体的项。例如，`lam vz` 的含义自然是（带标签的）OCaml 恒等函数：`A (fun x -> x)`；应用 `dyn` 就如愿得到 `LambdaSelf.lam LambdaSelf.vz : lambda`。现在我们必须调整 `NativeEval`，让它产生我们所希望的指称。

不过有个小问题：我们自然希望 `int 1` 被解释为 `I 1`——但当它出现在 `lam` 之下时则不然，比如 `lam (int 1)`。在后一种情况下，它应当被解释为 `LambdaSelf.int 1`。幸运的是，对这个上下文敏感性问题我们已经有了解决办法。为了处理开放项，`NativeEval` 中的含义 `repr` 是一个从环境到 `v` 的函数。环境是一个 `v` 值的表，用于代入自由变量。通常，这些值要么带 `I` 标签，要么带 `A` 标签。然而上面的 `dyn` 函数还会传入 `T LambdaSelf.vz`，请求把结果作为带 `T` 标签的 `lambda` 项（“读出”）。因此我们可以很容易地判断当前上下文是否在 lambda 之下：环境顶部至少有一个带 `T` 标签的值。（一个小练习：我们能不能说，环境要么是 `I` 和 `A` 值的表，要么全是带 `T` 标签的值？）

```ocaml
        module NBE = struct
          [@@@warning "-8"]                  (* 部分模式匹配是有意的 *)
          type v =                           (* 值域 *)
            | I of int
            | A of (v->v)
            | T of lambda
          type repr = v list -> v

          let rec dyn : v -> lambda = function
            | I x -> LambdaSelf.int x
            | T e -> e
            | A f -> LambdaSelf.(lam (dyn (f (T vz))))

          let vz   = fun (h::_) -> h            (* 在 lam 之下代入没有问题 *)
          let vs e = fun (_::t) ->
            match e t with
            | T e -> T LambdaSelf.(vs e)
            | e   -> e
          let lam e = function
            | T _::_ as env ->                   (* 正在读出 *)
                T LambdaSelf.(lam (dyn (e (T vz::env))))
            | env -> A (fun x -> e (x::env))
          let (/) e1 e2 = function
            | T _::_ as env -> T LambdaSelf.(dyn (e1 env) / dyn (e2 env))
            | env           -> match e1 env with A f  -> f (e2 env)

          let int x = function
           | T _::_  -> T (LambdaSelf.int x)    (* 正在读出 *)
           | _       -> I x
          let inc e = function
            | T _::_  as env -> T LambdaSelf.(inc (dyn @@ e env))
            | env -> match e env with
              | I x -> I (x+1)
              | T e -> T LambdaSelf.(inc e)
          let ifz = (* 练习 *)
        end
```

大多数指称都有两种情形：一种用于读出（构建项），另一种与 `NativeEval` 中的相同。唯独 `vz` 只有一种解释：在任何上下文中代换都以统一的方式进行。

于是，指称式的正规化器就是：

```ocaml
        let neval   : lambda -> (NBE.v list -> NBE.v) = fun {e} -> e (module NBE)
        let nbe     : lambda -> lambda = fun e -> NBE.dyn @@ neval e []
        let nbeshow : lambda -> string = fun e -> show @@ nbe e
```

（顺便说一句，`neval` 就是那个从 `LambdaSelf` 到 `NBE` 的唯一同态——你看出来了吗？）

例如，`nbeshow lomega` 产生与 `show lomega` 相同的字符串：lambda 抽象总是求值为它自身，即使其中有可约式。不出所料，`nbeshow (add / int 1 / int 4)` 得到 `"5"`，即 `int 5` 的美化打印表示。然而现在我们还可以 `nbeshow (add / int 1)`。当然，我们本可以用 `NativeEval` 来 `eval (add / int 1)`。但结果是一个（带 `A` 标签的）OCaml 函数，它是不透明的。新的 `nbeshow` 让我们能看到得到的 lambda 项：

```
        "Lx1. ifz x1 (Lx2. 1) (Lx2. S ((Lx3. (Lx4. x4 x4) (Lx4. (Lx5. Lx6. ifz x6 (Lx7. 1) (Lx7. S (x5 x7))) (Lx5. (Lx6. x6 x6) x4 x5)) x3) x2))"
```

不过，`nbe (add / int 1)` 的结果与定义性解释器 `NativeEval` 的结果一致。快速检查一下：

```ocaml
        let e = LambdaSelf.(add / int 1) in
        let A f1 = eval e in
        let A f2 = eval (nbe e) in
        List.for_all (fun n -> f1 (NativeEval.I n) = f2 (NativeEval.I n))
          [0;1;2;3;4;100]
```

得到 `true`：`f1` 和 `f2` 一致，至少在给定的示例输入上如此。

从 `NBE` 的代码很容易看出，当限制在不带 `T` 标签的 `v` 值上时，它的行为与 `NativeEval` 完全一样。特别地，对任何闭项 `e`，`neval e []` 如果终止，要么是 `I x`（`x` 为某个整数），要么是 `A f`（`f` 为某个 `v->v` 函数）。再花一点力气还可以看出，如果对某个闭项 `e`，`v` 是 `neval e []` 的结果，那么 `neval (dyn v) []` 在外延上就是 `v`。（额外的力气在于把这个陈述推广到开放项。）也就是说，`dyn` 是 `NBE` 解释的左逆。在 normalization by evaluation 的文献中，像 `dyn` 这样的函数通常称为“reify”（具体化）。把这些观察放在一起，我们得到：对任何闭项 `e`，`nbe e` 是一个值项，并且

```ocaml
        eval e === eval (nbe e)
```

其中 `===` 的意思是：两边要么都发散，要么是同一个整数，要么是作为映射相同的 OCaml 函数（即 `===` 是外延相等）。这意味着 `nbe` 保持含义，而且确实产生一个值：它是正确的正规化器。

顺便说一句，normalization by evaluation 是一种正规化项的技术，或者说是对项作#emph[部分求值]的技术。部分求值器甚至可以在 lambda 之下进行归约。尽管这在 lambda 项随后被应用时往往能提高效率，但在本文中我们紧贴操作语义，避免任何额外的归约。（也值得想一想，对 `lomega` 这样的项作部分求值时会发生什么。）

== 操作语义：结构式与大步

最后我们来到归约器和操作语义。人们熟悉的 Plotkin 结构操作语义（SOS）由下面这些同样熟悉的归约规则定义，这里按我们的记法作了调整：

```
        -------  (其中 v 是值：要么是 lam e，要么是 int x)
        v --> v

        ------------------------  (beta)
        (lam e) / v --> e{vz:=v}

        -------------------------  (inc)
        inc (int x) --> int (x+1)

        --------------------------------  (if0) (v1,v2 是值)
        ifz(int 0,v1,v2) --> v1 / int 0

        -------------------------------------  (ifn) (n>0)
        ifz(int n,v1,v2) --> v2 / (int (n-1))

        e1 --> e1'
        -------------------- (e1 不是值)
        e1 / e2 --> e1' / e2

        e2 --> e2'
        ------------------ (e2 不是值)
        v / e2 --> v / e2'

        e1 --> e1'
        -------------------------  (e1 不是值)
        inc e1 --> inc e1'

        e --> e'
        ------------------------------  (e 不是值)
        ifz(e,e1,e2) --> ifz(e',e1,e2)

        （另外两条类似的 ifz 相容规则从略）
```

其中 `e{vz:=v}` 表示在 `e` 中用值 `v` 代入自由变量 `vz`，同时调整其他 de Bruijn 索引。这些规则互不重叠；最后六条（包括从略的两条）是相容规则，隐含地定义了求值上下文。下面的归约器 `sos` 应用这些规则，直到要么得到一个值，要么没有规则可用：它卡住了。也就是说，`sos` 计算 `-->` 的传递闭包。

操作语义对待 `inc e` 和 `ifz(e,e1,e2)` 项本质上就像对待应用：无论哪种情况，如果参数不是值，就应用相容规则。如果参数是值，归约就看它是哪种值，然后做有意义的事情（进行代换或加一）。我们下面的归约器确实把带 `inc` 和 `ifz` 的项当作应用来处理。

顺便说一句，操作语义也可以用大步的“自然”风格给出，即项与对应值之间的关系 `==>`：

```
        -------
        v ==> v

        e1 ==> lam e1'   e2 ==> v2   e1'{vz:=v2} ==> v
        -----------------------------------------------
        e1 / e2 ==> v
```

（`inc` 和 `ifz` 的规则留作练习。）

== tagless-final 风格中的模式匹配

无论选择哪种风格的操作语义，我们都必须分析项的形状——它是不是应用，是不是 lambda 项，如果是，它的体是什么，等等——并在项中代入自由变量。有些人可能会惊讶，这个分类任务竟然可以表述为一种指称语义。语义域是一个对，由项本身（这样如果它原来是一个值，我们就可以返回它）及其种类组成；见下面的 `repr`。种类说明项是一个应用（如果是，还给出它的两个应用成分）还是一个值。如果是值，还要说明它是整数值还是函数值，即接受一个参数、然后代入它或做些更花哨的事情的东西。由于 `repr` 指称是自底向上构建的，还必须考虑另一种可能性：项是开放的。开放项的分类取决于它的自由变量是什么意思。开放项是带有待代入自由变量的项。我们还记录开放项的深度，即其自由变量的最大 de Bruijn 索引（也就是所需环境的长度）。

```ocaml
        module Classifier = struct
          [@@@warning "-8"]                  (* 部分模式匹配是有意的 *)
          type repr = {term: lambda;         (* 项本身 *)
                       kind: kind}           (* 及其种类 *)
          and kind =
            | App of repr * repr             (* 有待归约 *)
                  (* 种类为 Int 和 Applicable 的表达式是值 *)
            | Int of int
            | Applicable of (repr -> repr)      (* 可以应用于一个参数，
                                                   参数必须是值
                                                 *)
                   (* 上面三种种类是闭的。剩下的种类
                      用于开放表达式。第一个参数是深度：
                      闭合该表达式所需的 lambda 个数
                   *)
            | Open of int * (repr list -> repr)

          let vz  = {term = LambdaSelf.vz;
                     kind = Open (1,fun (h::_) -> h)}

          let rec vs e = match e.kind with
          | Open (n,e') ->
              {term = LambdaSelf.vs e.term;
               kind = Open (n+1,fun (_::t) -> vs (e' t))}
              (* 代入之后，vs 最终可能被应用于一个闭的值。
                 这种情况下它什么都不做。
               *)
          | _   -> e

          let rec lam e =
            {term = LambdaSelf.lam e.term;
             kind = match e.kind with
             | Open (1,t) -> Applicable (fun x -> t [x])
             | Open (n,t) when n > 1 ->
                 Open (n-1,fun env -> lam (t (vz::env)))
             | _ -> Applicable (fun _ -> e)     (* 常函数 *)
           }

          let rec (/) e1 e2 = (* 练习 *)

          let int x = {term = LambdaSelf.int x;
                       kind = Int x}

          (* 引入 delta 可约式 *)
          let delta_inc =
            {term = LambdaSelf.(lam @@ inc vz);
             kind = Applicable (function {kind = Int n} -> int (n+1))}
          let rec inc e =
            {term = LambdaSelf.(inc e.term);
             kind = match e.kind with
             | Open(n,t) -> Open(n,fun env -> inc (t env))
             | _         -> App (delta_inc,e)
           }

          let ifz = (* 练习 *)
        end
```

可以注意到，在自底向上构建 `repr` 的同时，我们也构建了对项的自由变量作代换的函数。这个代换函数有点聪明：对于已知是闭的、因而没有什么可代入的子项，它避免重建它们，甚至不去查看它们。

值得指出 `kind` 与人们熟悉的 lambda 演算抽象语法树有何不同。首先，我们不单独区分 `inc` 和 `ifz`：两者都当作应用处理。然而，我们确实区分开放项。

== 结构操作语义归约器

一旦分类完成，归约就只是遵循规则而已。下面是 SOS 语义的归约器。它应用 SOS 规则，直到要么得到一个值，要么没有规则可用（即卡住了）。如前所述，`inc e` 和 `ifz(e,e1,e2)` 项被当作应用来处理。

```ocaml
        let sos : lambda -> lambda = fun {e} ->
          let open Classifier in
          let rec step : repr -> repr =         (* SOS 的 --> 归约 *)
            fun e -> match e.kind with
            | Applicable _ | Int _ -> e               (* 值 *)
            | Open _ -> assert false                  (* 不可能发生 *)
            | App (e1,e2) -> match (e1.kind,e2.kind) with
              | (Applicable f,Int _) | (Applicable f,Applicable _) ->
                  f e2                                (* 可约式 *)
              | (App _,_) -> step e1 / e2             (* 相容规则 *)
              | (_,App _) -> e1 / step e2
              | _         -> failwith "stuck"
          in
          let rec loop : repr -> repr =         (* step 的传递闭包 *)
            fun e -> match e.kind with
            | Applicable _ | Int _ -> e               (* 值 *)
            | _ -> loop (step e)                      (* 继续单步 *)
          in (loop (e (module Classifier))).term

        let sosshow : lambda -> string = fun e -> show @@ sos e
```

`sos` 归约器的用法与前面的 `nbe` 正规化器完全一样。它们确实产生相同的结果（附带的代码中有这个测试，以及许多其他测试）。

朴素实现的 SOS 归约器效率不高：对项的形状作了太多次模式匹配。（你看出来了吗？）一个简单的修改就能把它变成高效的、自然的大步归约器——我们把它留作练习。附带的代码还让大步归约器统计归约的次数。

== 结论

就这样，我们为带常量的按值调用 lambda 演算演示了两个正规化器（以及别的解释器）。一个遵循指称的方法，另一个遵循操作的方法，按照归约规则逐次重写项，把它归约为一个值。原来，tagless-final 风格终究也能给出操作语义。奇妙的是，即使是操作的方法也依赖于指称语义。

这些正规化器是用宿主语言 OCaml 写的。接下来，我们把正规化器下放到嵌入式语言本身之中，展示我们的演算如何充当元语言来嵌入它自身，并对自嵌入的表达式求值。
