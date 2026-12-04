#import "../exam.typ": *

#exam([Rust 中的单次写入散列表；用单子做语法分析],
  kind: [MPRI FUN 期末考试],
  date: [2026 年 3 月 11 日],
  duration: [2 小时 45 分],
  intro: [答案的评判依据是其正确性，以及清晰和简洁的程度。除非明确要求证明，答案不必附带证明。

  虽然题目用英文写成，但允许用法文或英文作答。如果法文是你的母语，建议用法文作答。

  试题包含两个相互独立的问题，可以按任意顺序作答。])

== Rust 中的单次写入散列表

我们考虑 Rust 类型 `OnceMap<K, V>`，它表示一个把类型为 `K` 的键映射到类型为 `V` 的值的字典，内部表示使用散列表。我们从研究图 1 中给出的 API 函数开始。

#fig(caption: [Rust 中的 `OnceMap` 库（1/2）])[
  #set align(left)
  ```rust
  impl<K: Eq + Hash, V> OnceMap<K, V> {
      pub fn new() -> Self { ... }
      pub fn clear(&mut self) { ... }
      pub fn remove_entry(&mut self, key: &K) -> Option<(K, V)> { ... }
      pub fn get_copy(&self, key: &K) -> Option<V>
          where V: Copy
      { ... }
      pub fn insert_copy<F>(&self, key: K, make_val: F) -> V
          where V: Copy,
                F: FnOnce(&K) -> V
      { ... }
  }
  ```
] <fig-f26-oncemap1>

#question[
  考虑函数 `clear`，它删除数据结构中的所有条目。它的参数的类型是什么？解释这个类型的含义。（回答中不必把生命周期跨度写明。）

  #answer[
    参数的类型是 `&mut OnceMap<K, V>`：对一个 `OnceMap` 的可变借用。它意味着函数 `clear` 接受一个指向数据结构的无别名指针，并且在调用期间允许修改数据结构。
  ]
]

为了读取字典，`OnceMap` 类型的 API 提供了函数 `get_copy`。

#question[
  `get_copy` 的参数的类型是什么？这些类型是什么意思？（回答中不必把生命周期跨度写明。）

  #answer[
    方法 `get_copy` 接受两个参数。第一个参数 `self` 的类型为 `&OnceMap<K, V>`，是对一个类型为 `OnceMap<K, V>` 的对象的共享借用，使函数在调用期间可以读取字典。类似地，第二个参数 `key` 的类型为 `&K`，是对一个类型为 `K` 的键的共享借用，意味着函数 `get_copy` 在调用期间可以读取它。
  ]
]

#question[
  函数 `get_copy` 的原型带有约束 `V: Copy`。它是什么意思？为什么 `get_copy` 需要它？

  #answer[
    约束 `V: Copy` 意味着类型 `V` 必须实现 `Copy` trait，即它不包含任何独占的资源：我们可以复制它的值。这在这里很重要，因为函数 `get_copy` 返回与键 `key` 相关联的值，同时又把它保留在散列表中：它实际上复制了这个值。
  ]
]

函数 `insert_copy` 可以用来向表中插入一个新条目。如果给定的键已有条目，它返回相应值的一个副本。否则，函数 `insert_copy` 调用闭包 `make_val` 计算一个值，插入它，并返回一个副本。

#question[
  参数 `make_val` 的类型是什么？

  解释 `insert_copy` 原型中的约束 `F: FnOnce(&K) -> V`。特别地，与另外两种可能 `Fn` 和 `FnMut` 相比，论证选择 `FnOnce` 的理由。

  #answer[
    参数 `make_val` 的类型是泛型类型变量 `F`，约束 `F: FnOnce(&K) -> V` 把它限制为一个闭包类型：类型 `F` 应当实现 trait `FnOnce(&K) -> V`，即接受一个类型为 `&K` 的参数、返回一个类型为 `V` 的值、并且在调用时被消耗的闭包的 trait。

    这个闭包至多被 `insert_copy` 调用一次，所以闭包的调用消耗闭包是可以接受的。这就说明了与不那么一般的 trait `Fn` 和 `FnMut` 相比，选择 `FnOnce` 的理由。
  ]
]

#question[
  + `insert_copy` 的参数 `self` 的类型是什么？为什么这出人意料？
  + 这种特点是我们在课程中研究过的一族库所共有的。它叫什么名字？

  #answer[
    参数 `self` 的类型是对一个 `OnceMap<K, V>` 的*共享*借用。这出人意料，因为函数 `insert_copy` 可能修改数据结构，而这通常只有通过可变（唯一）借用才可能。

    这对应于_内部可变性_（interior mutability）的一般模式，它允许某些数据结构使用共享借用来进行修改。
  ]
]

在 Rust 中，并非每个类型都是 `Copy` 的，因此函数 `insert_copy` 和 `get_copy` 是有局限的。所以，我们现在考虑图 2 中给出的函数。这些另外的版本不返回值的副本，而是返回对存放在数据结构中的值的共享借用。

#fig(caption: [Rust 中的 `OnceMap` 库（2/2）])[
  #set align(left)
  ```rust
  impl<K: Eq + Hash, V> OnceMap<K, V> {
      pub fn get(&self, key: &K) -> Option<&V> { ... }
      pub fn insert<F>(&self, key: K, make_val: F) -> &V
          where F: FnOnce(&K) -> V
      { ... }
  }
  ```
] <fig-f26-oncemap2>

#question[
  `get` 作为参数接受和返回的借用的生命周期在图 2 中被省略了：它们没有显式出现，Rust 编译器必须推断这些生命周期。就这个原型而言，*Rust 编译器实际上推断出的是可靠的最一般的生命周期*。

  照抄 `get` 的原型，但把生命周期写明，使得这个原型是可靠的并且尽可能一般。论证为什么它是可靠的，并且不能再更一般。

  #answer[
    带显式生命周期的原型是：
    ```rust
    pub fn get<'a, 'b>(&'a self, key: &'b K) -> Option<&'a V>
    ```
    返回的借用的生命周期必须与 `self` 参数的相同，因为返回的借用指向数据结构内部。

    如果这两个借用的生命周期相互独立，那么返回的借用就可以比对 `OnceMap` 数据结构的借用活得更长，于是，例如对 `clear` 的一次调用就可能销毁对 `V` 的借用（仍然活着）所指向的值。

    另一方面，对键的借用的生命周期不必长于函数调用，因为它只在函数调用期间使用。因此，我们对键使用生命周期 `'b`，它与 `'a` 无关。
  ]
]

#question[
  在这一题中，我们讨论 `OnceMap` 数据结构的内部表示。*在这一题中*，我们假定 `OnceMap` 表示为一个散列表：键值对存放在一个由键的散列值索引的表中，并用某种机制处理散列冲突。重要的是，键和值内联地存放在表中，没有进一步的间接。此外，如果在表中包含太多映射时发生插入，就会重新分配一个新表，并把映射从旧表复制到新表。
  + 解释为什么如果 `OnceMap` 使用这种内部表示，`get` 和 `insert` 的原型是不可靠的。
  + 提出一种修正，它改变内部表示，但保持这些函数的原型不变。

  #answer[
    由于它们使用共享借用，这些原型允许在保持对数据结构中值的借用的同时插入新值。如果在这样一个借用仍然活跃时发生了表的重新分配，它所指向的值可能被移到一个更大的表中，于是这个借用就变得无效了。

    一种可能的修正是加一层间接，把值存放在各自专门的内存块中。这样，对值的借用将指向这些专门的块，而在表的重新分配过程中它们不会被移动：被移动的只是指向这些块的指针。
  ]
]

#question[
  函数 `insert` 和 `insert_copy` 从不覆盖已经存在的映射。为什么这对可靠性很重要？

  #answer[
    同样，由于它们使用共享借用，这些原型允许在保持对数据结构中值的借用的同时插入新值。因此，如果我们能用 `insert` 或 `insert_copy` 替换一个映射，这样的借用所指向的值就会被覆盖，而这对共享借用是不可靠的，因为共享借用指向的值应当是不可变的。
  ]
]

回顾一下，Rust 标准库包含两个与多线程相关的 trait：当允许把一个类型 `T` 的值的所有权转移给另一个线程时，`T` 实现 `Send`；当允许在多个线程中同时拥有指向类型 `T` 的值的别名指针（例如共享借用）时，`T` 实现 `Sync`。

#question[
  给出合理的必要条件，使得为 `OnceMap<K, V>` 实现 `Send` 是可靠的。论证之。

  #answer[
    转移一个类型为 `OnceMap<K, V>` 的值的所有权，意味着转移它所包含的键和值的所有权。（对于已被转移到另一个线程的类型为 `OnceMap<K, V>` 的值，函数 `remove_entry` 实际上允许取出键值对的所有权。）因此，只有当 `K` 和 `V` 是 `Send` 时，`OnceMap<K, V>` 才能是 `Send`。
  ]
]

#question[
  + 在这一小问中，我们假定 `OnceMap` 的实现没有任何应对多线程所引起问题的措施。为什么为 `OnceMap<i32, i32>` 实现 `Sync` 是不可靠的？
  + 现在我们假定 `OnceMap` 的实现包含了针对这类问题所能合理期望的所有预防措施。给出合理的必要条件，使得为 `OnceMap<K, V>` 实现 `Sync` 是可靠的。论证之。

  #answer[
    + 如果 `OnceMap<i32, i32>` 是 `Sync`，那么就可以在不同的线程中，用对同一个 `OnceMap<i32, i32>` 实例的共享借用，以相同的键同时调用 `insert`。这会导致数据竞争，因为这些调用会在两个不同的线程中并发地修改同一块内存（与这个键相关联的单元），而不使用原子访问。
    + 在一个线程中调用 `insert`，再在另一个线程中调用 `get`，可以用来在线程之间共享指向一个值的指针。类似地，在一个线程中调用 `insert`，再在另一个线程中调用 `remove`，可以用来在线程之间转移键和值的所有权。

      因此，要使 `OnceMap<K, V>` 可靠地实现 `Sync`，需要 `K` 和 `V` 实现 `Send`，并且 `V` 实现 `Sync`。

      也许更微妙的是，`K` 也必须实现 `Sync`：事实上，当在一个跨线程共享的 `OnceMap<K, V>` 实例中存放键值映射时，我们允许其他线程并发地比较键，这意味着多个线程可能同时操作指向 `K` 的共享指针。

      所以，总结起来，只有当 `K` 和 `V` 都是 `Send` 和 `Sync` 时，`OnceMap<K, V>` 才能是 `Sync`。
  ]
]

#question[
  + 回顾对一个类型为 `Vec<T>` 的对象可以进行的三种主要的迭代。
  + 这三种迭代器实现中，有一种在 `OnceMap` 中没有直接的对应物。是哪一种，为什么？

  #answer[
    在一个 `Vec<T>` 上，可以进行三种主要的迭代：
    - 完全所有权的迭代，它消耗向量，并产生其元素的完全所有权；
    - 对可变借用的迭代，它需要对向量的可变借用，但产生指向向量内部的可变借用，允许在迭代时修改向量的元素；
    - 对共享借用的迭代，它需要对向量的共享借用，并且只产生指向向量内部的共享借用，只提供只读访问。

    在 `OnceMap` 中，对共享借用的迭代是不可能的，因为在迭代进行期间插入元素可能使这个迭代器失效。注意，这之所以可能，是因为 `insert` 和 `insert_copy` 只需要对 `OnceMap` 的共享借用。
  ]
]

== 用单子做语法分析

这个问题的目标是在 OCaml 中定义一个单子式的语法分析器组合子库，并用它写一些简单的语法分析器。你可以跳过这个问题中的某些问题，但请阅读它们的陈述，因为它们定义了在后面的问题中可能有用的 OCaml 函数。这种情况下，即使你没有回答定义这些函数的问题，也可以在后面的问题中使用它们。

=== 底层库

我们先定义库的私有的底层部分，它应当满足图 3 中给出的签名。

#fig(caption: [模块 `Parser` 的签名])[
  #set align(left)
  ```ocaml
  module Parser : sig
    type 'a t
    val run : 'a t -> string -> 'a option
    val return : 'a -> 'a t
    val bind : 'a t -> ('a -> 'b t) -> 'b t
    val fail : 'a t
    val satisfy : (char -> bool) -> char t
    val (||) : 'a t -> 'a t -> 'a t
    val fix : ('a t -> 'a t) -> 'a t
  end
  ```
] <fig-f26-parser>

它包含一个类型 `'a t`，即读取输入字符串时返回类型为 `'a` 的值的语法分析器的类型，以及一个函数 `run`，它接受一个语法分析器和一个输入字符串，以 option 类型返回分析出的值。在这道考题中，我们不关心 `Parser.run` 的使用或实现，它需要无趣而相当繁琐的字符串操作代码。这个库还包含一些我们将在下面的问题中定义的组合子。

为此，我们对语法分析器的内部表示使用如下定义：
```ocaml
type 'a t = char list -> ('a * char list) Seq.t
```
类型 `'a Seq.t` 是元素类型为 `'a` 的惰性序列的 OCaml 类型：这些序列的元素是按需计算的，并且序列可以是无穷的。图 4 给出了 `Seq` 模块相关部分的速查表；为了回答这些问题，你只需使用这张速查表中给出的这个模块的函数，不过如果你愿意，也可以使用 `Seq` 模块的其他函数。

#fig(caption: [OCaml 序列模块 `Seq` 的速查表])[
  #set align(left)
  ```ocaml
  module Seq : sig
    type 'a t = unit -> 'a node
    and 'a node = Nil | Cons of 'a * 'a t

    val empty : 'a t

    (** [return x] 返回只含 [x] 的单元素序列 *)
    val return : 'a -> 'a t

    val cons : 'a -> 'a t -> 'a t
    val append : 'a t -> 'a t -> 'a t

    (** [flat_map f s] 把 [f] 应用于 [s] 的每个元素，并把结果连接起来 *)
    val flat_map : ('a -> 'b t) -> 'a t -> 'b t
    ...
  end
  ```
] <fig-f26-seq>

语法分析器的类型 `'a t` 是一个函数，它以一个字符列表（表示输入字符串）为输入，返回一个由可能的分析结果组成的惰性序列：这个序列的每个元素是一个类型为 `'a` 的值（分析出的值）和一个字符列表（分析之后剩余的输入字符串）构成的一对。特别地，如果返回的序列为空，就意味着分析失败了。

#question[
  定义 `Parser` 模块的函数 `return`，它接受一个类型为 `'a` 的值，返回一个总是以这个值成功、并且不消耗任何输入的语法分析器。

  #answer[
    ```ocaml
    let return x =
      fun input -> Seq.return (x, input)
    ```
  ]
]

#question[
  定义 `Parser` 模块的函数 `fail`，它是一个总是失败的语法分析器。

  #answer[
    ```ocaml
    let fail : 'a t =
      fun _ -> Seq.empty
    ```
  ]
]

#question[
  定义 `Parser` 模块的函数 `bind`，它接受一个语法分析器 `p` 和一个函数 `f`，返回一个具有如下行为的语法分析器：它在输入字符串上运行语法分析器 `p`，把结果传给 `f`，并用得到的语法分析器在剩余的字符串上完成分析。注意，如果 `p` 的第一个可能结果没有导致成功的分析，语法分析应当回溯并尝试 `p` 的所有可能结果。

  #answer[
    ```ocaml
    let bind p f =
      fun input -> Seq.flat_map (fun (x, input') -> f x input') (p input)
    ```
  ]
]

#question[
  陈述单子律。

  通过猜想 `Seq` 模块的函数上的简单等式，证明上面定义的函数 `return` 和 `bind` 满足这些定律。

  #answer[
    三条单子律是：
    - 左单位律：对所有 `x` 和 `f`，我们有 `bind (return x) f = f x`。
    - 右单位律：对所有 `p`，我们有 `bind p return = p`。
    - 结合律：对所有 `p`、`f` 和 `g`，我们有：
      ```ocaml
      bind (bind p f) g = bind p (fun x -> bind (f x) g)
      ```
    我们首先注意到，`Seq.t` 与函数 `Seq.return` 和 `fun x f -> Seq.flat_map f x` 一起，本身就是一个满足单子律的单子。一旦对 `Seq.t` 猜想了这些定律，`Parser` 的定律就直接得出。
  ]
]

#question[
  定义 `Parser` 模块的函数 `satisfy`，它接受一个关于字符的谓词，返回一个语法分析器：如果单个字符满足这个谓词，就消耗它；否则失败。

  #answer[
    ```ocaml
    let satisfy pred = function
      | h :: q when pred h -> Seq.return (h, q)
      | _ -> Seq.empty
    ```
  ]
]

函数 `(||)` 是一个组合子，它接受两个语法分析器，返回一个语法分析器：它先尝试第一个给定的语法分析器来分析输入，如果结果不令人满意，就回溯并尝试第二个给定的语法分析器。语法 `(||)` 表示它的定义_重载_了运算符 `||`，这样我们就可以写 `p1 || p2` 而不是 `(||) p1 p2`。

#question[
  定义函数 `(||)`。注意，得到的可能分析结果的序列应当包含两个语法分析器产生的分析结果。此外，只要第一个语法分析器产生的分析结果还没有用尽，`(||)` 就不应当执行（即传给它一个输入字符列表作为参数）第二个语法分析器。

  #answer[
    ```ocaml
    let (||) p1 p2 =
      fun input -> Seq.append (p1 input) (fun () -> p2 input ())
    ```
    惰性地执行语法分析器 `p2`，使得可以在 `||` 运算符的右边立即、不消耗任何输入地（通过下面的 `fix` 运算符）递归调用一个语法分析器：如果没有惰性求值，这会导致语法分析器立即发散。
  ]
]

#question[
  （较难。）定义 `Parser` 模块的函数 `fix`，它接受一个函数 `f`，返回一个表现为 `f` 的不动点的语法分析器，即一个与 `f p` 等价的语法分析器 `p`。重要的是，`f` 的语法分析器参数只应当被惰性地调用，这样，在给定一个输入、但在要求分析结果之前，只要 `f` 终止，对 `fix` 的调用就终止。

  #answer[
    ```ocaml
    let rec fix f = fun input -> f (fun input () -> fix f input ()) input
    ```
  ]
]

=== 派生的组合子

在这一节中，我们提议用第 2.1 节中定义的组合子来定义一些更复杂的组合子。*以下问题的答案应当用图 3 中给出的组合子来给出，并把类型 `'a Parser.t` 看作抽象的。*

#question[
  定义一个语法分析器 `char: char -> char Parser.t`，它接受一个字符 `c: char`，返回一个语法分析器：如果单个字符等于 `c`，就消耗它；否则失败。

  #answer[
    ```ocaml
    let char c = Parser.satisfy ((=) c)
    ```
  ]
]

#question[
  定义一个组合子：
  ```ocaml
  val map: ('a -> 'b) -> 'a Parser.t -> 'b Parser.t
  ```
  它接受一个函数 `f` 和一个语法分析器 `p`，返回一个用 `p` 进行分析、并把 `f` 应用于结果的语法分析器。

  #answer[
    ```ocaml
    let map f p = Parser.bind p (fun x -> Parser.return (f x))
    ```
  ]
]

我们定义如下组合子：
```ocaml
let (<*>) (p1: ('b -> 'a) Parser.t) (p2: 'b Parser.t) : 'a Parser.t =
  Parser.bind p1 (fun f -> map f p2)
```
它接受两个语法分析器 `p1` 和 `p2`，先用 `p1`、再用 `p2` 分析输入，并把 `p1` 返回的函数应用于 `p2` 的结果。与 `(||)` 一样，语法 `(<*>)` 意味着我们可以写 `p1 <*> p2` 而不是 `(<*>) p1 p2`。

#question[
  考虑如下定义：
  ```ocaml
  let parens p = map (fun _ x _ -> x) (char '(') <*> p <*> char ')'
  ```
  它等价于下面这个把运算符的优先级和结合性写明的版本：
  ```ocaml
  let parens p = ((map (fun _ x _ -> x) (char '(')) <*> p) <*> char ')'
  ```
  + 语法分析器 `parens p` 做什么？它的类型是什么？通过给出它的定义中所用的各个语法分析器的类型来论证。
  + 考虑如下定义：
    ```ocaml
    let parse_d = fix (fun parse_d ->
      map (fun b -> max (1+b)) (parens parse_d) <*> parse_d
      || return 0)
    ```
    语法分析器 `parse_d` 识别什么语言？它返回什么？

  #answer[
    语法分析器 `parens p` 分析一个由括号包围、包含一个由语法分析器 `p` 分析的子句子的句子。它返回子句子的分析值。`parens` 的类型是 `'a Parser.t -> 'a Parser.t`。

    `map (fun _ x _ -> x)` 的类型是 `'a Parser.t -> ('b -> 'c -> 'b) Parser.t`，所以 `map (fun _ x _ -> x) (char '(')` 的类型是 `('b -> 'c -> 'b) Parser.t`。因此，`map (fun _ x _ -> x) (char '(') <*> p` 的类型是 `('b -> 'c) Parser.t`，而 `map (fun _ x _ -> x) (char '(') <*> p <*> char ')'` 的类型是 `'a Parser.t`。

    语法分析器 `parse_d` 识别括号匹配的词的语言（即 Dyck 词），并返回括号的最大深度。
  ]
]

#question[
  + 定义一个组合子：
    ```ocaml
    val repeat: 'a Parser.t -> int -> 'a list Parser.t
    ```
    它接受一个语法分析器 `p` 和一个自然数 `n`，返回一个语法分析器，它分析由 `n` 个被 `p` 识别的句子组成的序列，并返回分析值的列表。
  + 类似地，定义一个组合子：
    ```ocaml
    val list: 'a Parser.t -> 'a list Parser.t
    ```
    它识别由长度不定的、被 `p` 识别的句子组成的序列，并返回分析值的列表。

    在几种可能的分析结果中，优先考虑列表长度最长的那些。

    注：即使不加论证，也请注意 `list` 返回的语法分析器的终止性。

  #answer[
    ```ocaml
    let rec repeat p = function
    | 0 -> return []
    | n -> map List.cons p <*> repeat p (n-1)

    let list (p: 'a Parser.t) : 'a list Parser.t = fix (fun list ->
      map List.cons p <*> list || return [])
    ```
    语法分析器 `list` 在进行递归调用之前先分析一个列表元素，这保证了只要 `p` 不识别空词，它就终止（如果 `p` 识别空词，这个问题本来就规定得不恰当）。如果 `list` 语法分析器被定义为左递归的（即用 `list <*> map List.cons p`），它会在消耗任何输入之前就发散。
  ]
]

=== 用组合子写语法分析器

#question[
  写一个语法分析器，它识别用十进制记数法写的整数，并返回相应的整数。输入字符串可以包含前导零，而空字符串不是合法的整数记法。你可以使用（不必定义）函数 `is_dgt: char -> bool`，它检查一个字符是否是数字，以及函数 `int_of_dgt: char -> int`，它接受一个字符，如果它是数字，就返回相应的整数。

  #answer[
    ```ocaml
    let nonempty_list p = map List.cons p <*> list p

    let parse_int =
      map (List.fold_left (fun acc d -> 10 * acc + int_of_dgt d) 0)
        (nonempty_list (satisfy is_dgt))
    ```
  ]
]

#question[
  写一个语法分析器，它识别形如 $a^n b^n c^n$ 的词的语言（即由一串 `a`、接着一串 `b`、再接着一串 `c` 组成、并且三串长度相同的词），并返回这个长度。

  #answer[
    ```ocaml
    let abc =
      bind (list (char 'a')) (fun l ->
        let n = List.length l in
        map (fun _ _ -> n) (repeat (char 'b') n) <*>
        repeat (char 'c') n)
    ```
  ]
]
