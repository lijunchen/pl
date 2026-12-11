#import "../exam.typ": *

#let tt(x) = math.mono(x)
#let arr = tt("array")
#let idx = tt("index")
#let iofi = tt("idx_of_int")
#let wa = tt("with_array")
#let tint = tt("int")
#let sm(..a) = $lr(⟦ #margs(a) ⟧)$
#let vals = math.bold("vals")
#let len = math.bold("len")
#let EE = math.cal("E")
#let GG = math.cal("G")
#let semtk = math.class("relation", sym.models)
#let dfn = math.class("relation", sym.eq.delta)
#let safe = math.italic("Safe")
#let FV = math.cal("FV")

#exam([品牌类型],
  kind: [MPRI 2-4 期末考试],
  date: [2023 年 3 月 8 日，星期三],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰、简洁和精确的程度。除非明确要求，不必给出理由。虽然题目用英文写成，但允许用法文或英文作答——如果法文是你的母语，建议用法文作答。题目按逻辑顺序排列，许多题目并不依赖于前面的题目。])

== 访问时不做越界检查的数组库

我们考虑如下用 OCaml 写的模块接口：
```ocaml
module BrandedArray = sig
  type ('a, 'g) t
  type 'g idx

  val idx_of_int: ('a, 'g) t -> int -> 'g idx option
  val get: ('a, 'g) t -> 'g idx -> 'a
  val set: ('a, 'g) t -> 'g idx -> 'a -> unit

  type ('a, 'ret) callback = { cb: 'g. ('a, 'g) t -> 'ret }
  val with_array: int -> 'a -> ('a, 'ret) callback -> 'ret
end
```
这个接口包含两个类型：_品牌数组_（branded array）的类型 `('a, 'g) t` 和_品牌下标_的类型 `'g idx`。在操作上，品牌数组就是数组，下标就是整数；但这些值的本性被隐藏在抽象类型之后。函数 `get` 和 `set` 可以用来在给定的下标处访问数组。函数 `idx_of_int` 由一个整数创建一个下标，检查给定的整数是否在数组的边界之内，如果检查失败就返回 `None`。

数组和下标的类型都是_带品牌的_：它们以一个类型 `'g` 为参数。这个类型是一个幽灵类型（phantom type）：它在语法上作为语言中的类型使用，但我们从不把它用作某个项的类型。这个类型参数的作用是保证一个下标只用于访问创建它时所用的那个数组，从而保证 `get` 和 `set` 总是得到一个对该数组有效的下标。

数组由函数 `with_array` 创建：它用给定的初始值初始化一个给定大小的新数组，然后用这个数组调用用户提供的回调函数，最后返回用户返回的值。用户提供的函数被包在记录类型 `callback` 中，因为它需要对幽灵类型 `'g` 是多态的：函数 `with_array` 是秩 2 多态的一个例子，而在 OCaml 中，秩 2 多态只能通过多态记录类型来支持。语法 `cb: 'g. ('a, 'g) t -> 'ret` 表示 `cb` 是一个多态字段，在类型变量 `'g` 上被量化。

#question[
  为签名 `BrandedArray` 写一个实现模块。
]

#question[
  如果我们加入一个类似于 OCaml 标准库中 `Array.make` 的函数 `make: int -> 'a -> ('a, 'g) t`，会发生什么？
]

#question[
  写一个函数 `BrandedArray.make`，它创建一个新数组，但用一个（你自己定义的）GADT 返回它，而不使用秩 2 多态。它的签名是什么？
]

现在我们考虑 `BrandedArray` 的一个实现，其中 `get` 和 `set` 不做越界检查。#footnote[例如，这个实现可以使用标准库中不安全的数组访问函数 `Array.unsafe_get` 和 `Array.unsafe_set`。给定无效的下标时，这些访问的行为是未定义的。]由于上面所述的保证，这个实现仍然是安全的。

#question[
  写一个函数，它以一个品牌数组和两个（类型为 `int` 的）整数为参数，交换数组中这两个下标处的值。这个函数应当只使用 `BrandedArray` 模块接口提供的函数，并且尽可能少地做越界检查。把这个函数所做的越界检查次数与用 OCaml 标准库写的类似函数相比较。
]

#question[
  OCaml 标准库的模块 `Array` 包含一个函数 `map: ('a -> 'b) -> 'a array -> 'b array`。我们考虑向 `BrandedArray` 加入一个类似的函数 `map: ('a -> 'b) -> ('a, 'g) t -> ('b, 'g) t`。这会破坏安全性吗？如果会，请论证。否则，给出一个反例。#footnote[译注　原文如此；按文意，似应为“如果不会，请论证；否则，给出一个反例”。]
]

== 可靠性证明

这一节的目标是证明上一节引入的、基于品牌类型的方法的可靠性。我们的形式化设定是扩展了品牌持久数组的 System F（见图 1）。这个扩展引入了一个专门的构造来表示（持久的）数组 $[overline(v)]$，它接受一个值的序列 $overline(v)$；两个对数组进行操作的语法构造（$e.(e)$ 和 $e[e <- e]$）；以及两个原始函数（$iofi$ 和 $wa$）。

操作语义具有以下性质：
- 值从不归约；
- 对所有 $E$、$e_1$ 和 $e$，若 $e_1$ 不是值且 $E[e_1] --> e$，则存在 $e_2$，使得 $e_1 --> e_2$ 且 $e = E[e_2]$；
- 语义是确定性的。

这些性质可以直接使用，无须证明；但某个证明要用到它们时，应当明确指出。

建议在回答下面的问题之前先阅读操作语义和定型规则。

#question[
  与第一部分研究的模块签名相比，指出这个理想化的演算引入了哪些根本性的区别。它们在什么方面简化了形式化？
]

#question[
  形式地陈述（不必证明）这个演算的主体归约性质。证明它*不*成立。
]

因此，不可能用_直接的_语法证明来证明类型可靠性。我们转而进行一个基于一元逻辑关系的语义证明，它给出类型的语义解释。

逻辑关系定义在图 1 中。对给定的类型变量解释 $rho$，类型 $tau$ 的解释 $sm(tau)^rho$ 由两个分量组成：
- $sm(tau)^rho\.vals$ 是在类型 $tau$ 上语义良好的值的集合；
- $sm(tau)^rho\.len$ 是一个整数：以类型 $tau$ 为品牌的数组的长度。

#fig(caption: [演算与逻辑关系的定义])[
  #set align(left)
  *语法：*
  $
    tau & ::= alpha | tau -> tau | forall alpha. tau | tint | (tau, tau) space arr | tau space idx \
    e & ::= x | n | e space e | lambda x. e | [overline(v)] | e.(e) | e[e <- e] | iofi | wa \
    v & ::= n | lambda x. e | [overline(v)] | iofi | iofi space v | wa | wa space v | wa space v space v \
    E & ::= square | E space e | v space E | E.(e) | v.(E) | E[e <- e] | v[E <- e] | v[v <- E]
  $
  *操作语义：*
  #rules(
    rule($e_1 --> e_2$, $E[e_1] --> E[e_2]$),
    $(lambda x. e) space v --> e[x slash v]$,
    rule($0 <= i < |overline(v)|$, $iofi space [overline(v)] space i --> i$),
  )
  #rules(
    rule($i < 0 or |overline(v)| <= i$, $iofi space [overline(v)] space i --> iofi space [overline(v)] space i$),
    rule($overline(v) = v_1 dots v_1$, $|overline(v)| = max(n, 0)$, $wa space n space v_1 space v_2 --> v_2 space [overline(v)]$),
  )
  #rules(
    rule($0 <= i < n$, $[u_0 dots u_(n-1)].(i) --> u_i$),
    rule($0 <= i < n$, $[u_0 dots u_i dots u_(n-1)][i <- v] --> [u_0 dots v dots u_(n-1)]$),
  )
  *定型规则：*
  #rules(
    rule(name: "Get", $Gamma tack e_1 : (tau_1, tau_2) space arr$, $Gamma tack e_2 : tau_2 space idx$, $Gamma tack e_1.(e_2) : tau_1$),
    rule(name: "Int", $n in ZZ$, $Gamma tack n : tint$),
    rule(name: "App", $Gamma tack e_1 : tau_1 -> tau_2$, $Gamma tack e_2 : tau_1$, $Gamma tack e_1 space e_2 : tau_2$),
  )
  #rules(
    rule(name: "Set", $Gamma tack e_1 : (tau_1, tau_2) space arr$, $Gamma tack e_2 : tau_2 space idx$, $Gamma tack e_3 : tau_1$, $Gamma tack e_1[e_2 <- e_3] : (tau_1, tau_2) space arr$),
    rule(name: "AllIntro", $Gamma tack e : tau$, $alpha in.not FV(Gamma)$, $Gamma tack e : forall alpha. tau$),
  )
  #rules(
    rule(name: "IdxOfInt", $Gamma tack iofi : forall alpha beta. (alpha, beta) space arr -> tint -> beta space idx$),
    rule(name: "AllElim", $Gamma tack e : forall alpha. tau_1$, $Gamma tack e : tau_1 [alpha slash tau_2]$),
    rule(name: "Var", $x : tau in Gamma$, $Gamma tack x : tau$),
  )
  #rules(
    rule(name: "WithArray", $Gamma tack wa : forall alpha beta. tint -> beta -> (forall gamma. (beta, gamma) space arr -> alpha) -> alpha$),
    rule(name: "Lam", $Gamma, x : tau_1 tack e : tau_2$, $Gamma tack lambda x. e : tau_1 -> tau_2$),
  )
  *逻辑关系：*
  $
    sm(alpha)^rho & dfn rho(alpha) \
    sm(tau)^rho\.len & dfn 0 #h(2em) "若" tau "不是类型变量" \
    sm(tint)^rho\.vals & dfn ZZ \
    sm(tau_1 -> tau_2)^rho\.vals & dfn {v | forall v_1 in sm(tau_1)^rho\.vals. space (v space v_1) in EE^rho (tau_2)} \
    sm(forall alpha. tau)^rho\.vals & dfn {v | forall A. space v in sm(tau)^(rho[alpha <- A])\.vals} \
    sm((tau_1, tau_2) space arr)^rho\.vals & dfn {[v_0 dots v_(n-1)] | n = sm(tau_2)^rho\.len and forall i in [0, n-1]. space v_i in sm(tau_1)^rho\.vals} \
    sm(tau space idx)^rho\.vals & dfn [0, sm(tau)^rho\.len - 1] \
    EE^rho (tau) & dfn {e | safe(e) and forall v. space e attach(-->, tr: *) v ==> v in sm(tau)^rho\.vals} \
    GG^rho (Gamma) & dfn {gamma | forall (x : tau) in Gamma. space gamma(x) in sm(tau)^rho\.vals} \
    Gamma semtk e : tau & dfn forall rho. forall gamma in GG^rho (Gamma). space gamma(e) in EE^rho (tau)
  $
] <fig-f23>

关于 $sm(tau)^rho$ 的这个定义，有几个特点值得一提：
- 除了类型变量之外，$sm(tau)^rho\.len$ 总是 0。
- 箭头类型的 $sm(tau_1 -> tau_2)^rho\.vals$ 的定义依赖于一个辅助定义 $EE^rho (tau)$，即语义良好的_表达式_：一个语义良好的表达式是安全的（即它在任意多步之内都不会归约到卡住的状态），并且当它归约到一个值时，这个值是语义良好的。
- $sm(forall alpha. tau)^rho\.vals$ 的定义涉及对任意类型解释 $A$ 的全称量化，这意味着集合 $A\.vals$ 和整数 $A\.len$ 是完全任意的。

最后，对给定的类型环境 $Gamma$，我们定义语义良好的代换的集合 $GG^rho (Gamma)$，以及语义定型判断 $Gamma semtk e : tau$（注意 $gamma(e)$ 表示在 $e$ 中把任一未绑定的变量 $x$ 代换为 $gamma(x)$）。

#question[
  逻辑关系是递归定义的：论证为什么它的定义是良构的。
]

#question[
  证明逻辑关系是充分的：若 $e$ 是一个闭表达式，使得 $emptyset semtk e : tau$，则 $e$ 永远不会归约到一个卡住的表达式。
]

#question[
  设 $v$ 是一个值。证明 $v in EE^rho (tau)$ 当且仅当 $v in sm(tau)^rho\.vals$。
]

#question[
  设 $e$ 既没有卡住也不是值，并且对所有满足 $e --> e'$ 的 $e'$，都有 $e' in EE^rho (tau)$。证明 $e in EE^rho (tau)$。
]

#question[
  设 $e in EE^rho (tau_1)$，并且对任意 $v in sm(tau_1)^rho\.vals$，有 $E[v] in EE^rho (tau_2)$。证明 $E[e] in EE^rho (tau_2)$。
]

现在我们关心_逻辑关系的基本定理_，它断言：把语法判断 $Gamma tack e : tau$ 替换为语义对应物 $Gamma semtk e : tau$ 时，类型系统的每条规则仍然成立。

#question[
  证明*限于规则 #rule-name("Lam")* 的基本定理。

  _提示：你可以使用问题 10 和问题 11 中证明的引理。_
]

#question[
  证明*限于规则 #rule-name("Get")* 的基本定理。

  _提示：你可以使用问题 12 中证明的引理。_
]

#question[
  证明*限于规则 #rule-name("WithArray")* 的基本定理。

  _提示：你可以使用问题 10 中证明的引理（三次），然后使用问题 11。_
]

对其他规则，我们承认逻辑关系的基本定理成立。

#question[
  形式地陈述这个类型系统的可靠性性质，并证明它。
]

#fig(caption: [Rust 中的 GhostCell 库])[
  #set align(left)
  ```rust
  pub struct GhostToken<'id> { ... }
  pub struct GhostCell<'id, T> { ... }

  impl<'id> GhostToken<'id> {
      pub fn new<F, R>(f: F) -> R
          where F: for<'new_id> FnOnce(GhostToken<'new_id>) -> R { ... }
  }

  impl<'id, T> GhostCell<'id, T> {
      pub fn new(value: T) -> Self { ... }
      pub fn into_inner(self) -> T { ... }
      pub fn get_mut(&mut self) -> &mut T { ... }

      pub fn borrow<'a>(&'a self, token: &'a GhostToken<'id>) -> &'a T { ... }
      pub fn borrow_mut<'a>(&'a self, token: &'a mut GhostToken<'id>) -> &'a mut T { ... }
  }
  ```
] <fig-f23-ghost>

== Rust 中的品牌类型：`GhostCell`

在这一节中，我们研究品牌类型的另一种用法，即用 Rust 程序设计语言写成的 `GhostCell` 库。

库的接口见图 2。它是 `RefCell` 和 `Cell` 库的一种替代：它允许创建和修改可能带有别名指针的数据结构，同时保持安全性。与 `Cell` 一样，类型为 `T` 的值存放在一个专门的类型 `GhostCell<'id, T>` 中，它不包含其他信息（大小相同）。与 `RefCell` 一样，这个 API 允许从类型为 `&GhostCell<'id, T>` 的值得到类型为 `&T` 和 `&mut T` 的值；但 `GhostCell` 不是用内部计数器和动态检查来保证安全，而是使用_幽灵令牌_（ghost token）。它们是类型为 `GhostToken<'id>` 的值，不携带任何运行时信息（大小为 0），但承载着某些资源的所有权。

幽灵单元和幽灵令牌都由一个幽灵生命周期 `'id` _标记品牌_。这个生命周期是一个_幽灵生命周期_：它并不对应于某个借用的生命周期，实际上是一个_名字_，唯一地标识一个令牌。

函数体确实包含 `unsafe` 块，但没有运行时检查：在操作上，与 `GhostCell` 类型相关的每个函数都直接返回它的第一个参数（在改变其类型之后）。

#question[
  这个库如何允许使用共享借用来修改内存？提供这种特性的库通常被冠以什么名称？
]

函数 `GhostToken::new` 可以用来创建一个新的幽灵令牌。它的原型使用了语法 `where F: for<'new_id> FnOnce(GhostToken<'new_id>) -> R`，这意味着对每个生命周期 `'id`#footnote[译注　原文如此，应为 `'new_id`。]，`F` 都应当实现 `FnOnce(GhostToken<'new_id>) -> R`。

#question[
  解释 `GhostToken::new` 的原型：类型变量 `F` 和 `R` 的作用是什么？解释选择 trait `FnOnce` 的理由。为什么量词 `for<'new_id>` 是必需的？为什么函数 `GhostToken::new` 不直接返回一个幽灵令牌？
]

#question[
  在任一给定时刻，指向某个给定位置的活跃借用的集合受 Rust 类型系统的哪条一般不变式约束？给出一个非形式的论证，说明为什么 `GhostCell::borrow` 和 `GhostCell::borrow_mut` 返回的借用保持这个不变式。
]

#question[
  假定 Rust 编译器进行合理的优化，幽灵单元的性能开销是多少？我们如何称呼这样的抽象？
]

#question[
  假定 `GhostToken<'id>` 声明了 `Send` 和 `Sync` 的实例。在某些情况下为 `GhostCell<'id, T>` 声明 `Send` 和 `Sync` 实例是安全的吗？如果是，对 `T` 有什么条件？不需要论证。
]

#let ga = $gamma$
#let redsx = $attach(-->, tr: *)$

#heading(level: 2, numbering: none)[解答]

#sol(1)[
  ```ocaml
  module BrandedArray: BrandedArray = struct
    type ('a, 'g) t = 'a array
    type 'g idx = int

    let idx_of_int a i =
      if 0 <= i && i < Array.length a then Some(i) else None

    let get a i = a.(i)
    let set a i x = a.(i) <- x

    type ('a, 'ret) callback = { cb: 'g. ('a, 'g) t -> 'ret }
    let with_array len x cb =
      cb.cb (Array.make len x)
  end
  ```
]

#sol(2)[
  为了确保品牌机制按预期工作，我们需要保证不同的数组具有不可合一的幽灵类型变量 `'g`。因此，从客户端看，一切都应当表现得好像每次创建数组时都创建了一个新鲜的类型来实例化类型变量 `'g`。

  如果加入这样一个函数，模块就不再具有所述的保证，因为我们可能有两个长度不同但品牌 `'g` 相同的数组。于是，可以用较长的数组创建一个数组下标，再把它用在较短的数组上：越界检查就失效了。
]

#sol(3)[
  ```ocaml
  type 'a wrapped = W: ('a, 'g) t -> 'a wrapped
  let make len x = W (Array.make len x)
  (* val make: int -> 'a -> 'a wrapped *)
  ```
]

#sol(4)[
  ```ocaml
  let swap i j a =
    let i = Option.get (BrandedArray.idx_of_int a i) in
    let j = Option.get (BrandedArray.idx_of_int a j) in
    let x = BrandedArray.get a i in
    let y = BrandedArray.get a j in
    BrandedArray.set a j x;
    BrandedArray.set a i y
  ```
  这个函数只做 2 次越界检查，而用 OCaml 标准库写的函数会做 4 次越界检查，每次访问数组时各一次。
]

#sol(5)[
  加入这个函数仍然是安全的，因为即使有了这个扩展，所有以同一类型 `'g` 为品牌的数组都具有相同的长度。因此，用某个数组检查过的下标可以用于另一个具有相同品牌 `'g` 的数组，因为它的大小相同。品牌现在标识的是数组的长度，而不是数组本身。
]

#sol(6)[
  - 理想化的演算处理持久数组，而签名使用可变数组（简化之处：没有全局堆，`set` 函数的返回类型不是 `unit`）。
  - 给定无效参数时，`idx_of_int` 函数发散，而不是返回一个 `option` 类型（简化之处：没有 option 类型）。
]

#sol(7)[
  主体归约会断言所有良类型的表达式在归约后仍然是良类型的。

  它不成立的原因有好几个：例如，没有定型规则给形如 $[overline(v)]$ 的值以类型。由于这些值是由某些良类型表达式的求值产生的，主体归约不可能成立。

  类似地，没有定型规则给整数以类型 $tau space idx$。
]

#sol(8)[
  相互递归的定义是 $sm(tau)^rho$ 和 $EE^rho (tau)$ 的定义。它们按类型 $tau$ 进行结构递归定义：$EE^rho (tau)$ 直接依赖于 $sm(tau)^rho$，而 $sm(tau)^rho$ 只对结构上更小的类型依赖于 $EE^rho (tau)$。
]

#sol(9)[
  设 $gamma$ 是从程序变量到值的任意代换，$rho$ 是从类型变量到类型的任意代换。显然 $gamma in GG^rho (emptyset)$，并且由于 $e$ 是闭的，$gamma(e) = e$。所以，由 $emptyset semtk e : tau$ 的定义，我们有 $e in EE^rho (tau)$。这蕴涵 $safe(e)$。
]

#sol(10)[
  值不会归约，并且总是安全的。所以 $sm(tau)^rho\.vals subset.eq EE^rho (tau)$。此外，$v redsx v$，所以 $v in EE^rho (tau) => v in sm(tau)^rho\.vals$。
]

#sol(11)[
  表达式 $e$ 是安全的，因为它没有卡住，并且它所有的直接归约结果都是安全的。#footnote[由于确定性，只有一个归约结果。但即使存在非确定性，这里的论证仍然成立。]此外，若 $e redsx v$，则存在 $e'$ 使得 $e --> e'$ 且 $e' redsx v$。我们有 $e' in EE^rho (tau)$，所以 $v in sm(tau)^rho\.vals$。因此我们确实有 $e in EE^rho (tau)$。
]

#sol(12)[
  我们先证明 $E[e]$ 的安全性，设想 $E[e]$ 在若干步之后归约到一个卡住的状态。由于题目中陈述的技术性质，$E[e]$ 的归约开始时只归约 $e$：其他归约步骤只可能在 $e$ 被归约为一个值 $v$ 之后、对 $E[v]$ 求值时发生。所以，卡住的状态要么出现在对 $e$ 求值的过程中，要么出现在对 $E[v]$ 求值的过程中。第一种情况不可能，因为 $e in EE^rho (tau_1)$，所以 $e$ 是安全的。在第二种情况下，由于 $e in EE^rho (tau_1)$，我们有 $v in sm(tau_1)^rho\.vals$。所以 $E[v] in EE^rho (tau_2)$，这蕴涵它是安全的。

  现在设 $E[e] redsx v'$，我们证明 $v' in sm(tau_2)^rho\.vals$：归约 $E[e] redsx v'$ 同样可以分解为两个阶段：存在 $v$，使得 $E[e] redsx E[v]$ 且 $E[v] redsx v'$。由于 $e in EE^rho (tau_1)$，我们有 $v in sm(tau_1)^rho\.vals$，因而 $E[v] in EE^rho (tau_2)$，这蕴涵 $v' in sm(tau_2)^rho\.vals$。
]

#sol(13)[
  这里我们给出所有规则的完整证明。当然，题目只要求其中三条。
  - 规则 #rule-name("Int")：我们需要证明 $ZZ subset.eq EE^rho (tint)$。由于整数是值，这相当于（问题 10）证明 $ZZ subset.eq sm(tint)^rho\.vals$，按定义这是成立的。
  - 规则 #rule-name("Var")：展开定义之后，这相当于证明：若 $gamma(x) in sm(tau)^rho\.vals$，则 $gamma(x) in EE^rho (tau)$，这由问题 10 成立。
  - 规则 #rule-name("App")：令 $e'_1 dfn gamma(e_1)$，$e'_2 dfn gamma(e_2)$。我们有 $e'_1 in EE^rho (tau_1 -> tau_2)$ 和 $e'_2 in EE^rho (tau_1)$，需要证明 $e'_1 space e'_2 in EE^rho (tau_2)$。

    我们以 $E = square space e'_2$ 使用问题 12。剩下要证明：对任意 $v_1 in sm(tau_1 -> tau_2)^rho\.vals$，我们有 $v_1 space e'_2 in EE^rho (tau_2)$。

    我们以 $E = v_1 space square$ 第二次使用问题 12。剩下要证明：对任意 $v_2 in sm(tau_1)^rho\.vals$，我们有 $v_1 space v_2 in EE^rho (tau_2)$。

    由 $sm(tau_1 -> tau_2)^rho\.vals$ 的定义，这是平凡的。
  - 规则 #rule-name("Lam")：我们希望证明 $gamma(lambda x. e) in EE^rho (tau_1 -> tau_2)$。我们使用问题 10：只需证明 $gamma(lambda x. e) in sm(tau_1 -> tau_2)^rho\.vals$。即需要证明，对任意 $v in sm(tau_1)^rho\.vals$，我们有 $gamma(lambda x. e) space v in EE^rho (tau_2)$。

    设 $e'$ 使得 $gamma(lambda x. e) = lambda x. e'$。我们使用问题 11：需要证明 $e'[x slash v] in EE^rho (tau_2)$。

    但我们注意到 $e'[x slash v] = gamma[x <- v](e)$。利用前提 $Gamma, x : tau_1 semtk e : tau_2$，这相当于证明 $gamma[x <- v] in GG^rho (Gamma, x : tau_1)$。

    最后这个性质由 $gamma in GG^rho (Gamma)$ 和 $v in sm(tau_1)^rho\.vals$ 立即得出。
  - 规则 #rule-name("AllElim")：由逻辑关系定义的单调性，这相当于证明 $sm(forall alpha. tau_1)^rho\.vals subset.eq sm(tau_1 [alpha slash tau_2])^rho\.vals$。通过对类型结构的平凡归纳，我们可以证明 $sm(tau_1 [alpha slash tau_2])^rho = sm(tau_1)^(rho[alpha <- sm(tau_2)^rho])$。按定义，我们有 $sm(forall alpha. tau_1)^rho\.vals subset.eq sm(tau_1)^(rho[alpha <- sm(tau_2)^rho])$，由此可得结论。
  - 规则 #rule-name("AllIntro")：设 $rho$ 和 $gamma in GG^rho (Gamma)$。$gamma(e)$ 的安全性直接由前提 $Gamma semtk e : tau$ 应用于同样的 $rho$ 和 $gamma$ 得出。

    设 $v$ 使得 $gamma(e) redsx v$。我们希望证明 $v in sm(forall alpha. tau)^rho\.vals$。即对任意类型解释 $A$，需要证明 $v in sm(tau)^(rho[alpha <- A])\.vals$。

    由于 $alpha in.not FV(Gamma)$，我们有 $GG^(rho[alpha <- A]) (Gamma) = GG^rho (Gamma)$。所以我们可以在 $rho[alpha <- A]$ 和 $gamma$ 上使用前提 $Gamma semtk e : tau$，从而确实推出 $v in sm(tau)^(rho[alpha <- A])\.vals$。
  - 规则 #rule-name("Get")：令 $e'_1 dfn gamma(e_1)$，$e'_2 dfn gamma(e_2)$。我们有 $e'_1 in EE^rho ((tau_1, tau_2) space arr)$ 和 $e'_2 in EE^rho (tau_2 space idx)$，需要证明 $e'_1.(e'_2) in EE^rho (tau_1)$。

    与 #rule-name("App") 的证明一样，我们两次使用问题 12：我们有两个值 $v_1 in sm((tau_1, tau_2) space arr)^rho\.vals$ 和 $v_2 in sm(tau_2 space idx)^rho\.vals$，希望证明 $v_1.(v_2) in EE^rho (tau_1)$。值 $v_2$ 是一个整数 $j$，满足 $0 <= j < sm(tau_2)^rho\.len$，而 $v_1$ 形如 $[w_0 dots w_(sm(tau_2)^rho\.len - 1)]$，其中 $w_j in sm(tau_1)^rho\.vals$。

    归约 $v_1.(v_2) --> w_j$ 成立，并且是唯一可能的归约。由此可得 $v_1.(v_2) in EE^rho (tau_1)$，因为 $w_j in sm(tau_1)^rho\.vals$。
  - 规则 #rule-name("Set")：与规则 #rule-name("Get") 一样进行。三次应用问题 12，剩下要证明：若 $v_1 in sm((tau_1, tau_2) space arr)^rho\.vals$，$v_2 in sm(tau_2 space idx)^rho\.vals$ 且 $v_3 in sm(tau_1)^rho\.vals$，则 $v_1[v_2 <- v_3] in EE^rho ((tau_1, tau_2) space arr)$。值 $v_2$ 是一个整数 $j$，满足 $0 <= j < sm(tau_2)^rho\.len$，而 $v_1$ 形如 $[w_0 dots w_(sm(tau_2)^rho\.len - 1)]$。

    归约 $v_1[v_2 <- v_3] --> [w_0 dots v_3 dots w_(sm(tau_2)^rho\.len - 1)]$ 成立，并且是唯一可能的归约。但 $[w_0 dots v_3 dots w_(sm(tau_2)^rho\.len - 1)] in sm((tau_1, tau_2) space arr)^rho\.vals$，因为 $v_3 in sm(tau_1)^rho\.vals$。由此可得 $v_1[v_2 <- v_3] in EE^rho ((tau_1, tau_2) space arr)$。
  - 规则 #rule-name("IdxOfInt")：展开定义并两次应用问题 10 之后，这相当于证明：若
    - $A$ 和 $B$ 是两个类型解释，
    - $rho' = rho[alpha <- A, beta <- B]$，
    - $[overline(v)] in sm((alpha, beta) space arr)^(rho')\.vals$，使得 $|overline(v)| = B\.len$，并且
    - $n in ZZ$，
    则 $iofi space v_1 space v_2 in EE^(rho') (beta space idx)$。

    我们分两种情况证明这一事实：
    - 要么 $n < 0 or |overline(v)| <= n$，此时 $iofi space v_1 space v_2$ 发散，因而确实是 $EE^(rho') (beta space idx)$ 的元素；
    - 要么 $0 <= n < |overline(v)|$，此时 $iofi space v_1 space v_2 --> n$ 成立，并且是唯一可能的归约，其中 $n in sm(beta space idx)^(rho')\.vals$（因为 $0 <= n < sm(beta)^(rho')\.len = rho'(beta) = B\.len$）。
    所以在两种情况下，我们都有 $iofi space v_1 space v_2 in EE^(rho') (beta space idx)$。
  - 规则 #rule-name("WithArray")：展开定义并三次应用问题 10 之后，剩下要证明：若
    - $A$ 和 $B$ 是两个类型解释，
    - $rho' = rho[alpha <- A, beta <- B]$，
    - $n in ZZ$，
    - $v_1 in B\.vals$，
    - $v_2 in sm(forall gamma. (beta, gamma) space arr -> alpha)^(rho')\.vals$，并且
    - $overline(v)$ 是由 $v_1$ 重复 $max(n, 0)$ 次组成的值序列，
    则 $wa space n space v_1 space v_2 in EE^(rho') (alpha)$。

    我们使用问题 11：归约 $wa space n space v_1 space v_2 --> v_2 space [overline(v)]$ 成立，并且是唯一可能的归约。所以剩下要证明 $v_2 space [overline(v)] in EE^(rho') (alpha)$。

    设 $C$ 是满足 $C\.vals = emptyset$ 且 $C\.len = max(n, 0)$ 的类型解释，令 $rho'' = rho[gamma <- C]$。我们有：
    - $v_2 in sm((beta, gamma) space arr -> alpha)^(rho'')\.vals$，并且
    - $[overline(v)] in sm((beta, gamma) space arr)^(rho'')\.vals$，因为 $v_1 in B\.vals = sm(beta)^(rho'')\.vals$ 且 $|overline(v)| = max(n, 0) = C\.len = sm(gamma)^(rho'')\.len$。
    所以，按定义，$v_2 space [overline(v)] in EE^(rho'') (alpha) = A = EE^(rho') (alpha)$。
]

#sol(16)[
  类型系统的可靠性断言：任何闭的良类型表达式都不会归约到卡住的状态。

  我们来证明它：设 $Gamma tack e : tau$。利用基本定理做一个平凡的归纳，我们可以证明 $Gamma semtk e : tau$。由充分性，我们得出 $e$ 确实不可能归约到卡住的状态。
]

#sol(17)[
  函数 `borrow_mut` 用对幽灵单元的共享借用返回对幽灵单元内容的唯一借用，而后者可以用来修改内存。所以这个库允许使用一个可能有别名的指针来修改内存。

  因此，这个库提供了_内部可变性_（interior mutability）。
]

#sol(18)[
  函数 `GhostToken::new` 不是把令牌作为返回值返回，而是接受一个闭包，并以令牌为参数调用它。因此，它的写法与上面的 `with_array` 风格相同。

  当闭包终止时，它返回一个类型为 `R` 的值：即使用令牌的那个计算的结果。这个结果本身会被 `GhostToken::new` 返回。

  在 Rust 中照例没有“闭包的类型”：闭包具有实现某个闭包 trait 的类型，`F` 就是这样一个类型。

  这个闭包对任意生命周期 `'new_id` 实现 trait `FnOnce(GhostToken<'new_id>) -> R`：选择 `FnOnce` 意味着闭包将被调用_至多一次_，因此可以消耗它捕获的变量。

  对 `'new_id` 的量化是必需的，这样我们就能保证每次调用闭包时都使用一个新鲜的生命周期，从而令牌可以静态地由其品牌区分。这类似于上面 `with_array` 的类型中对 `'g` 的量化。

  之所以需要这个复杂的原型，是为了保证每个令牌都带有一个不同的“品牌”生命周期：如果直接返回令牌，品牌生命周期就会由调用者量化，这不能保证唯一性。
]

#sol(19)[
  这个一般的不变式简述为“可变性与别名互斥”（mutation XOR aliasing），它断言：对同一个内存位置，永远不会同时存在两个活跃的借用而其中至少一个是可变的。

  品牌生命周期 `'id` 唯一地标识幽灵令牌，而一个给定的幽灵单元只能与一个品牌生命周期相关联。因此，如果用 `GhostCell::borrow_mut` 创建了一个唯一借用 `&mut T`，那么我们必定消耗了具有相同生命周期的相应令牌的一个唯一借用。所以，只要这个唯一借用 `&mut T` 是活跃的，令牌就被唯一地借用，对令牌不可能有另一个活跃的唯一借用或共享借用。因此我们不能调用 `GhostCell::borrow_mut` 或 `GhostCell::borrow` 来创建冲突的借用。

  类似地，只要用 `GhostCell::borrow` 创建的共享借用 `&T` 是活跃的，就不可能有令牌的唯一借用，我们也就不能调用 `GhostCell::borrow_mut`。

  在某种意义上，当 `GhostCell` 被共享时，底层值的所有权由令牌携带：对值的任何访问都需要对令牌进行同一种类的访问。
]

#sol(20)[
  我们可以合理地假定所有的函数调用都会被内联，因为函数体只执行平凡的操作。这包括 `GhostToken::new` 函数，它只调用一个函数体已知的闭包。此外，幽灵令牌在内存中不占空间。所以使用这个库没有性能开销：这是一种_零成本抽象_（zero-cost abstraction）。
]

#sol(21)[
  （这里我们给出题目不要求的论证。）

  把一个 `GhostCell` 发送给另一个线程，等同于转移其内容的全部所有权。所以，当且仅当 `T: Send` 时，假定 `GhostCell<'id, T>: Send` 是安全的（否则可能不安全）。

  另一方面，由于所假定的实例，令牌总可以在线程之间转移和共享。所以，如果我们可以在两个不同的线程中拥有对一个 `GhostCell` 的共享借用，那么：
  - 我们可以在两个线程中都拥有对令牌的共享借用（因为令牌是 `Sync` 的），并在两个线程中使用 `borrow` 得到对同一内部值的共享借用 `&T`。因此，我们可以共享 `T`。
  - 我们可以在每个线程中相继调用 `borrow_mut`，在调用之间转移令牌（这是允许的，因为令牌是 `Send` 的）。从这些调用得到的唯一借用可以用来在两个不同的线程中写入和读取这个单元。这意味着我们可以用 `GhostCell` 转移类型为 `T` 的值的所有权。

  因此，为了保持安全性，一旦 `GhostCell<'id, T>: Sync`，我们就需要 `T` 是 `Sync` 和 `Send` 的。所以，当且仅当 `T: Send + Sync` 时，假定 `GhostCell<'id, T>: Sync` 是安全的（否则可能不安全）。
]
