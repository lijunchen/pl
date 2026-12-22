#import "../common.typ": *

= 幺半群与并行之乐 <oleg-map-monoid-reduce>

#note[原文：#link("https://okmij.org/ftp/Algorithms/map-monoid-reduce.html")[Parallel Fun with Monoids]，作者最后更新于 2026 年 10 月 7 日。]

摆弄幺半群，亲自去发现它们以种种面目出现得多么频繁、能表达的东西有多少，是一件乐事。它不仅给重要却实在乏味的数据分析添了几分亮色，还要求我们去发现高效的（运算只用常量时间和空间的）幺半群——这需要巧思。用 Guy Steele 的话说，发明高效的、满足结合律的组合运算符是#emph[一件非常了不起的大事]。有了高效的幺半群，就能做并行实现——不只是并行，而且是易并行：把输入序列任意划分给各个工作者，大家同时运行，没有竞争，没有依赖，连内存体冲突都没有。这正是多核、GPU 或分布式处理的理想情形。

我们要说明幺半群为什么是大事，也是大乐趣——乐趣还超出预期。Horner 法则和 Boyer–Moore 多数投票，通常被看成天生顺序的算法的典型，结果却都是幺半群，因而都能易并行。把幺半群推广为可观察幺半群之后，我们发现了组合幺半群的一种新的、纵向的方式，借此可以在多核或多处理器上，直接对反序列化后的原始（大）数据高效地做反复的分组与聚合。多核 OCaml 和 OpenMP 的例子证实了这一点。

本文各节：

- 引言
- 为什么是幺半群？
- fold 与归约
- 幺半群
  - 同态
  - map-reduce 与集合幺半群
  - 数组上顺序的和并行的 map-reduce
  - 积
  - 可观察幺半群与共轭变换
- 把 fold 表成 map-reduce：平凡的做法
- 把 fold 表成 map-reduce：更有意思的做法
- 推广的 Horner 法则
- 线性递推
- Boyer–Moore 多数投票
- 嵌套的分组与聚合：幺半群的纵向复合
  - 热身
  - 幺半群的纵向复合
  - 为嵌套的分组与聚合生成并行的 map-reduce
- 结论

== 为什么是幺半群？

要你给一个数组求和，你首先想到的是什么？

有些读者想到的也许是

```c
    int sum = 0;
    for(int i=0; i<N; i++) sum += arr[i];
```

另一些读者想到的则是

```ocaml
    fold_left (+) 0 arr
```

（记法虽然不同，有了好的编译器，最后得到的机器码是一样的。）

Guy Steele 在 ICFP 2009 的主题演讲里倡导的理想写法是

```
    Σaᵢ
```

这种记法只说#emph[做什么]，不去事无巨细地规定#emph[怎么做]。何况#emph[怎么做]有很多种。例如

```
    Σ₀ⁿ⁻¹ aᵢ = (((0 + a₀) + a₁) + ... + aₙ₋₁)
```

这就是上面那种从左边累积的做法。也可以从右边累积：OCaml 里的 `fold_right`，别的语言里也有类似的东西。还有一种选择是

$ sum_0^(n-1) a_i = (sum_0^(m-1) a_i) + (sum_m^(n-1) a_i), quad "其中" 0 < m < n $

也就是说，把数组分成两部分（或者更多部分，各部分也不必一样大），分别求和，再汇总起来。部分和可以从左累积、从右累积，也可以再分下去。而且，部分和可以并行地算：不只是并行，而且是#emph[易并行]。要是把各部分和的计算分给不同的核，它们干活时用不着任何同步或加锁，用不着窥探邻居，连#emph[读]内存的冲突都没有，可以充分利用内存带宽。易并行尤其适合 GPU。

Σ 怎么算，取决于具体情况（数组有多大，在内存、磁盘或各节点之间怎样摆放）和有多少核或节点可用。所有这些决定都可以留到以后调优时再做——或者交给运行时系统、编译器去做。

允许这么多种实现（包括易并行的实现）的，并不只有求和。凡是用满足结合律的运算来累积、又有一个类似零的值来初始化累加器的，都是如此——用我们的话说，凡是#emph[幺半群归约]都是如此。

归约由来已久（与左 fold、右 fold 差不多同时），早在 1960 年代初的 APL 里就有了。在 APL 中，数组 `X` 的求和以它特有的简洁写作 `+/X`：应当把它看成在数组相邻元素之间“插进”加法运算。就我所见，至迟从 1970 年起，数组求和就一直是 APL 教程里的常用例子，用来对比当时命令式语言里的累积写法和归约写法。稍稍提前透露一下：我们在 OCaml 里会把求和写成 `reduce (monoid Sum)`——没有 APL 那么简短，但念得出来，也能扩展到“更丰富”的幺半群。Futhark、SaC 这样的现代数组语言确实也让程序员用类似的方式写归约，再把它编译成高效的 GPU、多核等代码，按问题和硬件选择实现策略。2000 年代中期，幸亏有 Google 的 MapReduce，幺半群归约大大流行了一把。（我们很快就会看到，为什么 reduce 常常有 map 相伴。）

实现和编译幺半群归约已经研究得很透，支持也很完善，在现代数组语言和 MapReduce 框架里尤其如此。剩下的是设计或者找出#emph[高效的]幺半群——正如 Guy Steele 所说，这并不简单，需要创造力。真正的乐趣从这里开始。

=== 参考文献

Guy Steele: Organizing Functional Code for Parallel execution or, foldl and foldr considered slightly harmful \
August 2009 (ICFP 2009, Keynote)

Olivier Danvy: “Folding left and right matters: direct style, accumulators, and continuations” \
Journal of Functional Programming, vol 33, e2. Functional Pearl, February 2023 \
Appendix A: A brief history of folding left and right over lists

据 Danvy 说，`fold_left` 和 `fold_right` 最早的实例是 Christopher Strachey 在 1961 年（！）研究的。归约是 APL（Iverson，1962）的一部分，在那里叫 `/`：所以 `+/x` 就是对数组 `x` 求和。System T 中的 Gödel 递归子 R 是 fold 的一个更一般的版本（现在称为 para-fold）。Church 数就是 fold。

幺半群归约有时被称为“大运算符”（类比分别表示求和与求积的大写 Σ 和 Π）。它们的另一个名字是“Eindhoven 量词”。

有人也许以为 Haskell 的 `Foldable` 类里的 `foldMap` 也与此相关：它讲的也是幺半群归约。然而，`foldMap` 被明确规定为右结合的运算符，因而缺了 Guy Steele 所强调的 map-reduce 的主要性质：规范与实现分离。也可以说，这要怪 `Foldable` 类型类本身：按照它，一个集合只有一个 `foldMap`，而实际上同一个集合可以有许多种归约实现。

== fold 与归约

讲幺半群归约之前，先回顾一下 fold——既是为了便于查阅，也因为它们会经常出现，拿来与幺半群对照。序列上的左 fold 尤其重要：它是状态机的一种记法，而状态机是顺序计算或流式计算的一般模式。

fold，即在序列（具体起见，取表）上顺序地累积，定义如下：

```ocaml
    fold_left  : ('z -> 'a -> 'z) -> 'z -> 'a list -> 'z
    fold_right : ('a -> 'z -> 'z) -> 'a list -> 'z -> 'z
```

其实这是两个运算：左 fold 和右 fold。看下面的例子就能明白它们的意思：

```ocaml
    fold_left (+) 0 [1;2;3;4]  ≡ (((0 + 1) + 2) + 3) + 4

    fold_right (+) [1;2;3;4] 0 ≡ 1 + (2 + (3 + (4 + 0)))
```

这里 fold 用的函数是加法，两个结果相同：两个表达式都是给表求和。一般说来，左 fold 和右 fold 的结果不同：比如拿减法当 fold 函数试试。表元素的类型 `'a` 和累加器的类型 `'z` 不必相同。例如

```ocaml
    fold_left (fun z _ -> z + 1) 0 l
```

计算任意表的长度，

```ocaml
    fold_left (fun z x -> x :: z) [] l
```

把表 `l` 反转，而

```ocaml
    fold_right (fun x z -> if p x then x::z else z) l []
```

过滤表：去掉谓词 `p` 返回 `false` 的那些元素。表上的许多别的运算（其实是所有运算）都能表成 fold。fold 确实是顺序地、带状态地处理序列的一般模式。

fold 还有别的定义方式：有时右 fold 的后两个参数是对调的。如果右 fold 函数的参数也同样对调，左 fold 和右 fold 的签名就一样了。不过它们的行为，即结合的方式，仍然不同。Olivier Danvy（见上文）追溯了表 fold 及其参数次序的历史。

具体起见，我们给出的是表上的 fold，不过数组、流、文件、树、字典以及别的任何集合上也有类似的运算。

本文中，归约一律指幺半群上的归约。幺半群是一个集合（称为“载体集”），配上一个满足结合律的二元运算，该运算有一个中性元（也叫单位元或零元）。具体到 OCaml，就是

```ocaml
    module type monoid = sig
      type t                                (* 载体集 *)
      val zero : t
      val op : t -> t -> t
    end
    type 'a monoid = (module monoid with type t = 'a)
```

运算 `op` 必须满足结合律（而且是全函数：对所有 `t` 值都有定义），并且对幺半群的每个元素 `x`，

```ocaml
    op zero x = op x zero = x
```

都必须成立。Google 的 MapReduce 还要求运算 `op` 满足交换律。我们不加这个要求。不过我们会强调效率：我们要找的幺半群，其运算 `op` 应当只用常量的时间和空间。显而易见的例子是

```ocaml
    module Sum = struct
      type t = int
      let zero = 0
      let op = (+)
    end
```

序列（这里是表）上的归约是这样一个运算

```ocaml
    reduce : 'a monoid -> 'a list -> 'a
```

它的行为可以这样说明：

```ocaml
    reduce monoid []  ≡ monoid.zero
    reduce monoid [x] ≡ x             (* 对任意 x 和幺半群都成立 *)

    reduce (module Sum) [1;2;3;4] ≡ 1 + 2 + 3 + 4
```

可以说，归约是在序列相邻元素之间“插进”幺半群运算。`op` 满足结合律，所以括号是不必要的。因此，左 fold 和右 fold 有两个，归约却只有一个。

在序列上做 fold，就是执行一台以该序列为输入的有限状态机：`fold_left f z l` 在输入 `l` 上运行初始状态为 `z`、转移函数为 `f` 的有限状态机，返回最终状态。这是天生顺序的计算。前面说过，左 fold 不过是累积式 for 循环的另一种记法。（右 fold 类似，只是从右向左访问序列。）

归约却可以用各种方式实现，例如

```ocaml
    let reduce (module M) l = List.fold_left M.op M.zero l
    let reduce (module M) l = List.fold_right M.op l M.zero
```

或者

```ocaml
    let reduce m l = split l |> map reduce' m |> reduce'' m
```

也就是说，把序列分成两个或更多部分（用一个适当定义的 `split : 'a list -> 'a list list`），对每一部分做归约（用归约的某个实现，这里记作 `reduce'`），然后把结果汇总起来，汇总时也许又用另一种归约实现。（这段代码照原样用在普通的 OCaml 表上，大概得不到什么好处；不过有更好的序列，比如分块的表、数组或可以定位的文件句柄；中间的表也可以用融合消除。后面会看到例子。）这种实现（模式）的吸引力在于，各部分的归约都可以并行地做——易并行地做。例如，上面的 `reduce'` 可以在各自的线程中运行（多核 OCaml 的 `Domain`，或 OpenMP 任务），后面会看到。再强调一次：不需要任何加锁或同步。

可见归约提供了相当大的灵活性：顺序地归约还是并行地归约，把序列分成几部分，各部分的归约和最后的汇总用什么实现。这些决定取决于序列（估计的）大小和可用的硬件（核），可以留到以后调优时再做，也可以交给运行时系统。左 fold 或右 fold 则别无选择，只能采用严格顺序的策略。正因为如此，Guy Steele 称 fold 为“有点儿有害”，力劝大家尽量用归约。

所以主要的问题是：能不能把 fold 转换成归约？本文的其余部分就来回答这个问题。

=== 参考文献

Guy Steele: Organizing Functional Code for Parallel execution or, foldl and foldr considered slightly harmful \
August 2009 (ICFP 2009, Keynote)

#link("https://okmij.org/ftp/Algorithms/monoid_reduce.ml")[`monoid_reduce.ml`]（42K） \
本文的完整代码

#link("https://okmij.org/ftp/Streams.html#zip-folds")[How to zip folds]（已收入本文集的《流与增量处理》） \
一套完整的、以 fold 表示表的库，说明所有的表处理运算都能表成 fold

#link("https://okmij.org/ftp/Scheme/xml.html#Papers")[Accumulating tree traversals, a better tree fold]（已收入本文集的《XML 与 Scheme》），及其在 XML 解析中的应用

== 幺半群

回顾一下，幺半群是一个配有两个运算（满足特定性质）的集合——换句话说，是一个#link("https://okmij.org/ftp/tagless-final/Algebra.html")[代数]（已收入本文集的《代数》），签名如下：

```ocaml
    module type monoid = sig
      type t
      val zero : t
      val op : t -> t -> t
    end
```

不同的幺半群——幺半群代数——就是这个签名的不同实现。运算 `op` 必须满足结合律，并以 `zero` 为左、右单位元。此外，我们特别看重运算 `op` 的效率，即只用常量的空间和时间。

显而易见的例子有

```ocaml
    module Sum = struct
      type t = int
      let zero = 0
      let op = (+)
    end
```

和 `Prod`，还有 `Min`（以 `min` 为运算）和 `Max`；`All`（载体为 `bool`，零元是 `true`，`op` 是合取）和 `Some`（载体为 `bool`，零元是 `false`，`op` 是析取）。表（以及一般的序列）是典型的幺半群，空表是 `zero`，拼接（或反向拼接）是运算。不过这个幺半群并不高效：两个非空序列拼接起来，得到的序列更大；而且对表来说，拼接也不是常量时间的。

还得提一提 `EndoF` 幺半群：它的载体是某个类型 `t` 上 `t->t` 函数（一般地说，集合论意义下的映射）的集合；`zero` 是恒等函数，`op` 是复合（相关的 `EndoF'` 的 `op` 则是从左到右的复合）。`EndoF` 在理论上非常重要，由它引出了“幺半群作用”。然而在实践中（如果说的是程序设计语言里的函数），它很浪费；后面会看到一个例子。函数复合虽然通常是常量时间的，却要创建一个新的闭包（以引用方式包含参数函数），因此空间不是常量。

=== 同态

上面列出的幺半群是成对出现的，例如 `All` 和 `Some`，这暗示它们之间有联系。最重要的联系叫作同态。从幺半群 `A` 到幺半群 `B` 的同态 `h`，是从 `A` 的载体到 `B` 的载体的映射（用程序设计语言的话说，就是 `A.t -> B.t` 函数），对幺半群 `A` 的任意元素 `x` 和 `y` 满足#footnote[译注　这里和后文同态条件中的 `(b y)` 都应为 `(h y)`。]

```ocaml
    h A.zero = B.zero         h (A.op x y) = B.op (h x) (b y)
```

人们说，`h`“与运算交换”。例如，布尔否定是从 `Some` 到 `All`（反过来也一样）的同态，依据是 de Morgan 律。取指数是从 `Sum` 到 `Prod` 的同态。试着找找有意思的同态，比如从 `Sum` 到 `Some` 的同态。从幺半群 `A` 到 `EndoF` 的同态有个专门的名字：幺半群作用。

还有一种重要的同态。考虑整数表，前面已经看到，它是幺半群。从整数表到 `Sum` 的同态 `h` 应当满足

```ocaml
    h [] = 0     h (x @ y) = h x + h y
```

表求和恰好满足这些条件：#emph[归约是一个同态。]`List.length` 也满足：可见同态条件并不能唯一地确定归约。要把归约精确地刻画成序列上的同态，我们得扩充幺半群的概念。

=== map-reduce 与集合幺半群

有许多迹象表明，幺半群接口太简约了。首先，比较一下表 fold 的类型

```ocaml
    fold_left  : ('z -> 'a -> 'z) -> 'z -> 'a list -> 'z
```

和归约的类型

```ocaml
    reduce : 'a monoid -> 'a list -> 'a
```

把 `'a monoid` 内联展开后，后者成了

```ocaml
    reduce : ('a -> 'a -> 'a) -> 'a -> 'a list -> 'a
```

`fold_left` 的类型更一般。正因为这种一般性，`fold_left` 才能表达诸如任意类型的表的长度#footnote[译注　这行代码 `length` 后面漏了冒号，应为 `let length : 'a list -> int = …`。]：

```ocaml
    let length 'a list -> int = List.fold_left (fun z _ -> z + 1) 0
```

表的长度虽然也能作为归约来算，却不单单是归约：

```ocaml
    let length : 'a list -> int = map (Fun.const 1) >> reduce (module Sum)
```

（其中 `>>` 是从左到右的函数复合。）也就是说，我们需要 `map`，先把元素的类型（和值）转换成要累积的幺半群。这就是 `reduce` 前面常常有 `map` 的缘故：它负责做这种调整。

如果把幺半群签名中的类型 `t` 当作抽象的，我们能拿到手的幺半群元素就只有 `zero`、`op zero zero` 等等——全是零元。我们需要一种办法得到别的元素：我们需要#emph[生成元]。

在抽象代数中，生成元常常作为零元运算（即常量）引入——常量也许有无穷多个。在程序设计语言的语境里，最好把生成元看成由某个集合来索引，或者说，看成从索引集到幺半群元素的映射（函数）：

```ocaml
    module type coll_monoid = sig
      include monoid
      type ix               (* 索引集 *)
      val gen : ix -> t
    end
    type ('a,'e) coll_monoid = (module coll_monoid with type t='a and type ix='e)
```

索引集可以是空的、单元素的（例如 `unit`）、有限的（例如 `bool`）或无穷的。幺半群元素的类型 `t` 可以是抽象的，索引类型 `ix` 则应当是具体的。Fegaras 和 Maier 把这个接口（的一个简化版本）称为集合幺半群。

前面的 `Sum` 等幺半群可以平凡地扩充成集合幺半群：

```ocaml
    module Sum = struct
      type t = int
      let zero = 0
      let op = (+)
      type ix = int
      let gen = Fun.id
    end
```

换句话说，如果幺半群的类型是具体的，我们总可以“在接口之外”找到或构造它的值，用不着幺半群接口。集合幺半群的一个非平凡的例子是

```ocaml
    let list_monoid : type a e. (a list, a) coll_monoid =
        (module struct
          type ix = a
          type t = a list
          let zero = []
          let op = (@)
          let gen x = [x]
        end)
```

这个幺半群的所有元素都能只靠幺半群运算得到：或是 `zero`，或是某个 `i` 的 `gen i`，或是应用 `op` 的结果。换句话说，它是一个#emph[生成的幺半群]。

集合幺半群之间的同态还必须与运算 `gen` 交换。换句话说，从集合幺半群 `A` 到集合幺半群 `B` 的同态是满足下列条件的函数 `h : A.t -> B.t`：

```ocaml
    h A.zero = B.zero     h (A.op x y) = B.op (h x) (b y)
    h (A.gen i) = B.gen i
```

特别地，从 `int list` 集合幺半群到 `Sum` 的同态 `h` 必须满足

```ocaml
    h [] = 0     h (x @ y) = (h x) + (b y)      h [i] = i
```

这恰好就是表求和。现在这些条件唯一地确定了同态。表的长度也是同态，不过是到另一个类似 `Sum` 的幺半群的同态：

```ocaml
    struct include Sum let gen = Fun.const 1 end
```

有了集合幺半群，表的长度就能直接表成归约（同态），不需要 `map`。可以说，有了集合幺半群，#emph[从序列出发的同态就是 map-reduce。]

可见，集合幺半群唯一地确定了从序列出发的同态。换句话说，可以对任何集合幺半群泛型地定义 `map_reduce : ('a,'e) coll_monoid -> 'e list -> 'a`。不过在这样做之前，先考虑生成元的另一种运算：

```ocaml
    val opgen : t -> ix -> t
```

它与 `gen` 等价，二者可以互相转换：

```ocaml
    opgen t x = op t (gen x)
    gen x = opgen zero x
```

不过，`opgen` 往往能实现得更高效。还有一个原因。

如果要把集合幺半群的归约实现为从左累积，它应当是这个样子：

```ocaml
    let map_reduce : type t e. (t,e) coll_monoid -> e list -> t =
      fun (module M) -> List.fold_left M.opgen M.zero
```

换句话说，`opgen` 恰好就是 fold 函数。这与群有一个贴切的类比。群是多了一个一元运算 `inv`（求逆）的幺半群。不过，有时人们不定义 `inv`，而定义二元运算 `opinv x y = op x (inv y)`。对 `Sum` 群来说，`inv` 是取负，`opinv` 就是减法。

=== 数组上顺序的和并行的 map-reduce

前面强调过，幺半群归约允许许多别的实现（结果全都一样）。这里只给出两种，用数组切片作为集合。（OCaml 标准库不提供数组切片，所以只好自己定义。）

```ocaml
    type 'a array_slice = {arr:'a array; from:int; upe:int}
    let whole_slice (arr:'a array) : 'a array_slice =
      {arr; from=0; upe=Array.length arr}
```

顺序的、左结合的实现：

```ocaml
    let map_reduce_arr : type t e. (t,e) coll_monoid -> e array_slice -> t =
      fun (module M) {arr;from;upe} ->
      let acc = ref M.zero in
      for i=from to upe-1 do
        acc := M.opgen !acc arr.(i)
      done;
      !acc
```

以及在 `ncores` 个核上的并行实现：

```ocaml
    let map_reduce_par_n :
     type t e. int -> (t,e) coll_monoid -> e array_slice -> t =
      fun ncores (module M) {arr;from;upe} ->
      let len = upe - from in
      let chunk = len / ncores in
      List.init ncores Fun.id |>
      List.map (fun i ->
        Domain.spawn (fun () ->
            map_reduce_arr (module M)
             {arr; from = i*chunk; upe = min len ((i+1)*chunk)}))
        |>
        map_reduce (module struct include M
            type ix = M.t Domain.t
            let gen = Domain.join
            let opgen x y = op x (Domain.join y) end)
```

这个实现有点天真。应当先检查长度是否够大：不够大就只做顺序的 `map_reduce_arr`，否则并行求值总免不了的开销会喧宾夺主。还应当让 `chunk` 是页大小的倍数。另外，也该让 Domain 0 干点活。真正的例子见后文“嵌套的分组与聚合：幺半群的纵向复合”一节的末尾。

=== 积

到目前为止，我们都是从头构造幺半群。还有另一种办法：组合（或者说复合）现有的幺半群。最显而易见、最直截了当的复合是配对，即（集合）幺半群的积：

```ocaml
    module Product(M1:coll_monoid)(M2:coll_monoid with type ix = M1.ix) :
        (coll_monoid with type t = M1.t * M2.t and type ix = M1.ix)
```

它不折不扣就是一对幺半群，逐分量地运算。两个幺半群的索引集应当相同，才能同时生成两个幺半群的元素。一个例子是求序列的平均值：

```ocaml
    module Av =
      Product(Sum)(struct include Sum let opgen x _ = x+1 end)
```

在 `Av` 上做 map-reduce，扫一遍就能同时得到序列的和与长度。（怎样修改 `Av`，才能避免求和时溢出？毕竟，任何非空序列的平均值都有良好的定义，不管序列多长、元素多大。）

=== 可观察幺半群与共轭变换

如果（集合）幺半群接口中的类型 `t` 确实是抽象的，那么幺半群归约的结果是抽象类型 `t` 的值，在幺半群之外没法用。我们还需要一个运算：观察幺半群，得到某个具体类型 `obs` 的值。

```ocaml
    module type obs_monoid = sig
      include coll_monoid
      type obs
      val obs : t -> obs
    end
```

另一个动机来自求序列的平均值：用上面的 `Av` 幺半群做归约，得到的是一对数：和与长度。要得到想要的平均值，还得“观察”这一对数：做最后的除法。运算 `obs` 看上去是 `gen` 的补，这也令人欣慰。

任何集合幺半群都可以按原样观察：

```ocaml
    module AsIs(M:coll_monoid) :
           (obs_monoid with type ix = M.ix and type obs = M.t) = struct
      include M
      type obs = M.t
      let obs = Fun.id
    end
```

一个非平凡的可观察幺半群是

```ocaml
    module Average = struct
      include Av
      type obs = float
      let obs (s,l) = float_of_int s /. float_of_int l
    end
```

在可观察幺半群上做 map-reduce，形式如下：

```ocaml
    let map_reduce_conj (type i) (type o)
        (module M:obs_monoid with type ix = i and type obs = o) (l:i list) : o =
      map_reduce (module M) l |> M.obs
```

先做 map-reduce，再观察结果。整个过程——用 `gen` 把序列元素注入幺半群，归约，再观察结果——称为#emph[共轭变换]。这是一般的幺半群归约。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/monoids.ml")[`monoids.ml`]（6K） \
各种幺半群及幺半群复合的 OCaml 代码

Leonidas Fegaras, David Maier: Towards an Effective Calculus for Object Query Languages. SIGMOD 1995, pp. 47-58.

#link("https://okmij.org/ftp/tagless-final/Algebra.html")[Algebra]（已收入本文集的《代数》） \
面向计算机科学家、特别是 tagless-final 程序员的代数这一数学概念的入门

== 把 fold 表成 map-reduce：平凡的做法

回到 Guy Steele 的劝告：宁用 `reduce`，不用 fold。人们也许会问，是不是总能做到这一点。本节会看到，fold 确实#emph[总能]用归约来表达——只是表达的方式既没用，也没意思。#footnote[译注　最后一行的 `map_reduce (endof_monoid f)` 后面漏写了表参数 `[1;2;3;4]`。]确实，

```ocaml
    fold_right f [1;2;3;4] z
    = f 1 (f 2 (f 3 (f 4 z)))
    = (f 1 · f 2 · f 3 · f 4) z
    = map_reduce (endof_monoid f) |> (fun g -> g z)
```

这对任意类型合适的 `f`、`z` 和序列都成立。左 fold 也能写出非常相似的式子（留给读者作练习）。关键的想法是函数复合满足结合律。这里

```ocaml
    let endof_monoid : type a e. (e -> a -> a) -> (a->a,e) coll_monoid =
     fun f ->
        (module struct
          type t = a -> a
          let zero = Fun.id
          let op g h = fun x -> g (h x)     (* 也可以考虑 >> *)
          type ix = e
          let gen = f
          let opgen m i = fun x -> m (f i x)
        end)
```

到 `endof_monoid` 的同态叫作幺半群作用，所以 fold 也就叫作“迭代作用”——这是数学里颇为人知的构造。

可惜，这个平凡的答案没什么实际用处。从例子可以看到，map-reduce 造出了一个闭包 `(f 1 · f 2 · f 3 · f 4)`，最后才应用到 `z` 上。复合出来的闭包 `(f 1 · f 2 · f 3 · f 4)` 与原来的表结构相同，因而大小也相同（实际上要大好几倍：不仅得存表元素本身，还得存函数指针 `f`，外加种种开销）。实际上，我们构造了一个大小无界的中间数据结构。闭包的复合虽然可以并行，有用的工作却要等到这个大闭包复合最终应用到初始累加器 `z` 上时才做——到那时，fold 函数 `f` 还是一步一步、顺序地应用，和原来的 `fold_right f l z` 一模一样。这种平凡的把 fold 化成归约的做法，只是浪费时间和空间。

所以问题不只是把 fold 表成归约，而是要#emph[高效地]做到这一点，没有过分的、无界的开销。只有这样，并行地做 fold 才划得来。

=== 参考文献

Jeremy Gibbons: Origami Programming for Fun and Profit \
#link("https://www.cs.ox.ac.uk/publications/publication16637-abstract.html") \
把 fold 讲成 `endof_monoid`

== 把 fold 表成 map-reduce：更有意思的做法

把顺序算法（fold）表成幺半群归约，从而打开易并行的大门，只有能#emph[高效地]做到才有意义：既没有大小无界的中间数据，也不花过多的时间。换句话说，如果 fold 处理每个序列元素只用常量时间、工作空间也是常量，那么归约也应当如此。

一般的做法，即上面介绍的共轭变换，是一条原则，或者说一个模式。它并不告诉我们怎样真正找到高效的幺半群，甚至不告诉我们这样的幺半群是否存在。事实上，找它往往并不简单，需要巧思。为了让读者体会这一点，这里给出几道练习。再强调一次：所有情形下，我们要的都是高效的幺半群。

/ 反复做减法: 考虑前面顺带提到的用减法做 fold。减法不满足结合律，所以 `fold_left (-)` 本身并不是归约的实例——`fold_right (-)` 也不是（两者给出的结果显然不同）。然而两者都能表成高效幺半群上的 map-reduce。试着把它们找出来。提示：两种情形中有一种要容易得多。

/ ArgMax: 找出序列中最大的元素是一次归约，用的是 `Max` 幺半群。假如我们不仅要找出最大的元素，还要同时找出它在序列中的位置——如果出现了好几次，就要最左边的位置——又该如何？要最右边的位置呢？换句话说，用一次高效的幺半群归约，扫一遍就算出 `max` 和 `argmax`。

/ 括号匹配: 判断一个由左右圆括号组成的字符串中，所有括号是否都匹配。试着找出一个幺半群，用 map-reduce 来做这种匹配。下一个问题：假定字符串里还可能有括号以外的字符。你能不能修改这个幺半群，使归约不仅告诉我们括号是否匹配，而且在不匹配时，还告诉我们最左边的无左括号可配的右括号的位置，以及最右边的无右括号可配的左括号的位置？要最右边的无左括号可配的右括号和最左边的无右括号可配的左括号呢？

== 推广的 Horner 法则

Horner 法则（或称 Horner 格式）是一种广泛使用的顺序算法，用来高效地求多项式的值。类似的累积模式在语法分析中也经常出现。这个算法表面上看天生是顺序的，结果却能表成幺半群归约。我们的归约比已知的其他并行化 Horner 法则的办法更一般，也更灵活。

作为示例，我们来看把数字序列（最高位在前）转换成相应的数——一个简单的语法分析运算。这是累积式的顺序运算，可以写成 fold：

```ocaml
    let digits_to_num =
      List.fold_left (fun z x -> 10*z + (Char.code x - Char.code '0')) 0
```

例如，`digits_to_num ['1'; '7'; '5']` 得到 `175`。很容易把它分解成一个 `map` 和

```ocaml
    List.fold_left (fun z x -> 10*z + x) 0
```

的复合，后者实质上就是 Horner 法则：在 $b = 10$ 处求多项式 $sum d_i b^i$ 的值。然而 fold 函数 `fun z x -> 10*z + x` 并不满足结合律。

不过，还是有办法构造出一个幺半群：

```ocaml
    module Horner : (obs_monoid with type ix = int and type obs = int) =
    struct
      type t = int * int
      let zero = (0,1)
      let op (x,b1) (y,b2) = (x*b2+y, b1*b2)
      type ix = int
      let gen x = (x,10)
      type obs = int
      let obs = fst
      end
```

而 `digits_to_num` 就是一次归约：

```ocaml
    let digits_to_num =
      map_reduce_conj (module struct
          include Horner
          type ix = char
          let opgen m x = opgen m (Char.code x - Char.code '0') end)
```

可见，Horner 法则能表成 map-reduce，因而能易并行地求值。

`Horner` 确实是幺半群，这需要验证，特别是要验证 `Horner.op` 满足结合律。这是一项相当简单、只是有些乏味的计算。好在下一节会看到，这项验证并无必要：换个角度看，结合律就一目了然了。

与 Guy Steele 在 ICFP09 主题演讲中讲的缓存幺半群值的树不同，我们不依赖任何特殊的数据结构：普通的数组就行，把它划分给可用的各个核。

Horner 方法在多项式求值中无处不在，所以已经有一些并行化它的办法。最常见的是把多项式系数按奇偶拆分。奇偶拆分也许很适合 SIMD 处理，对多核却不好：它会造成读竞争（内存体冲突），还浪费缓存空间。我们的幺半群归约则能把不同的内存体分给不同的核，让它们独占地、无冲突地访问。

另一方面，Estrin 方案可以看成我们这种幺半群构造的一个非常特殊的实例：按二项分组。我们的幺半群归约允许任意分组，愿意的话可以分层分组，各组也不必一样大。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/monoid_reduce.ml")[`monoid_reduce.ml`]（42K） \
本文的完整代码

== 线性递推

Horner 法则是所谓（一阶）线性递推

```
    xᵢ = (aᵢ * xᵢ₋₁) + bᵢ, i>0
    x₀ = b₀, i=0
```

的一个特例，递推作用在两个输入序列 `aᵢ` 和 `bᵢ` 上。（Horner 法则中，`aᵢ` 是常数序列。）线性递推（以及相关的线性差分方程）无处不在，例如求解微分方程的 Euler 方法、信号处理中的无限冲激响应滤波器、时间序列等等。这个递推显然是顺序计算：事实上，它就是在 `aᵢ` 和 `bᵢ` 两个序列 zip 起来的序列上做左 fold。求解递推，是指不必先算出前面的 `xᵢ, i<n` 就能得到 `xₙ`（也就是得出“闭合形式”）。不过，我们要找的是把 `xₙ` 作为幺半群归约来计算的办法——甚至是并行地计算。

出乎意料，这很容易做到。把线性递推改写成矩阵乘法：

```
    ⎡ xᵢ ⎤  =  ⎡ aᵢ bᵢ ⎤  ⎡ xᵢ₋₁ ⎤
    ⎣ 1  ⎦     ⎣ 0 1  ⎦  ⎣  1  ⎦
```

（这应当让人想起齐次坐标。）这就行了：`xₙ` 于是就是

```
    ⎡ xₙ ⎤ = Π ⎡ aᵢ bᵢ ⎤   ⎡ b₀⎤
    ⎣ 1  ⎦      ⎣ 0 1  ⎦   ⎣ 1 ⎦
```

所以计算 `xₙ` 就归结（一语双关）为矩阵的乘积——换句话说，是在这样一个幺半群上的归约：它的元素是最后一行为 `0 1` 的 2×2 矩阵，以矩阵乘法为幺半群运算，单位元是单位矩阵。矩阵乘法满足结合律是众所周知的，没有别的要证明了。（这应当让人想起 Fibonacci 数的快速计算。）因此，计算 `xₙ` 与我们最初那个给序列求和的例子相仿，只是由矩阵乘法扮演加法的角色。

最后一行为 `0 1` 的矩阵相乘，得到的仍是同样形式的矩阵，所以实际计算时不必费事去算最后一行。`aᵢ` 为常数时，就得到上一节的 Horner 幺半群。

推广到高阶递推也很直接。例如二阶线性递推

```
    xᵢ = (aᵢ * xᵢ₋₁) + (bᵢ * xᵢ₋₂) + cᵢ
```

可以改写成矩阵形式

```
    ⎡ xᵢ ⎤  =  ⎡ aᵢ bᵢ cᵢ⎤  ⎡ xᵢ₋₁ ⎤
    ⎢ xᵢ₋₁⎥  =  ⎢ 1 0 0 ⎥  ⎢ xᵢ₋₂ ⎥
    ⎣ 1  ⎦     ⎣ 0 0 1 ⎦  ⎣ 1   ⎦
```

=== （近）半环

还可以进一步推广到数的乘法和加法以外的运算，记作 `⊗` 和 `⊕`。很容易验证，要让矩阵乘法（以 `⊗` 作元素乘法、`⊕` 作加法）有良好定义并满足结合律，运算 `⊗` 和 `⊕` 都应满足结合律，`⊕` 应满足交换律，并且 `⊗` 对 `⊕` 左右都满足分配律：

```
    x ⊗ (y ⊕ z)  =  (x ⊗ y) ⊕ (x ⊗ z)
    (y ⊕ z) ⊗ x  =  (y ⊗ x) ⊕ (z ⊗ x)
```

我们的矩阵里还用到了 `0` 和 `1`，所以一般的 `⊕` 和 `⊗` 也必须有中性元（仍分别记作 `0` 和 `1`）。此外，还必须满足下面的吸收律

```
    x ⊗ 0 = 0 ⊗ x = 0
```

换句话说，`⊗` 和 `⊕` 应当构成一个#emph[半环]。因此，半环上的任何线性递推都能用幺半群归约来求解。

事实上，对一阶线性递推，条件还可以弱一些，因为它的矩阵形式特殊：最后一行为 `0 1` 的 2×2 矩阵。`⊕` 不需要满足交换律，`⊗` 也只需满足左分配律。

还可以进一步推广到这样两个满足结合律的运算 `⊕` 和 `⊗`：后者对前者满足左分配律，两者都不必满足交换律。（这似乎叫作近半环。）确实，总可以给载体集添上两个新元素，称为 `0` 和 `1`，再扩充 `⊕` 和 `⊗`，使得

```
    0 ⊕ x = x ⊕ 0 = x
    1 ⊗ x = x ⊗ 1 = x
    0 ⊗ x = x ⊗ 0 = 0
```

`1⊕x` 和 `x⊕1` 也得有定义。不过在我们的矩阵计算中从来用不到这个结果，所以可以随意定义。

=== 半直积

最后，我们换个角度来看一阶递推

```
    xᵢ = (aᵢ * xᵢ₋₁) + bᵢ, i>0
```

这个角度会揭示出更多的联系。这个递推是

```
    xᵢ = (hᵢ xᵢ₋₁) ⊕ bᵢ, i>0
```

的一个特殊形式，其中 `⊕` 是满足结合律的运算，`hᵢ` 是某些函数。原来的递推就是 `⊕` 为加法、`hᵢ` 为乘以 `aᵢ` 的情形。

值得把这个一般的递推写成一个更有启发性、也更一般的形式：

```
    xᵢ = (cᵢ ⊘ xᵢ₋₁) ⊕ bᵢ, i>0
```

它既涵盖原来的递推（`⊘` 为乘法，`cᵢ` 为 `aᵢ`），也涵盖它的函数推广（`cᵢ` 为 `hᵢ`，`⊘` 为函数应用）。要强调的是，与原来的递推不同，`cᵢ` 和 `bᵢ` 不必是同一类型。如果 `bᵢ`（因而 `xᵢ`）的类型是 `S`，`cᵢ` 可以是另一种类型，记作 `P`。因此运算 `⊘` 的一般类型是 `P -> S -> S`。

对类型为 `P -> S -> S` 的运算，谈论结合律是没有意义的。不过，（为了最终找到幺半群归约）如果 `⊘` 有某种性质，能把原来递推中乘法的结合律推广过来，会有帮助。显而易见的性质是：存在一个满足结合律的运算 `⊗ : P -> P -> P` 和 `P` 的一个元素 `1`，使得

```
    1 ⊘ x  = x
    (c ⊗ d) ⊘ x = c ⊘ (d ⊘ x)
```

也就是说，如果把 `c ⊘ _` 看成 `S -> S` 函数，那么应当有某个 `c` 给出恒等函数，而且应当有办法复合这些函数。对原来的递推关系，这样的 `⊗` 是存在的（就是乘法）；对它的函数推广也存在（就是函数复合）。

集合 `P` 连同满足结合律、以 `1` 为中性元的运算 `⊗`，是一个幺半群。满足上面两个条件的运算 `⊘` 就称为#emph[幺半群作用]，即幺半群 `P` 在 `S` 上的作用。

原来递推关系中的乘法不仅满足结合律、以 `1` 为中性元，还吸收零并对加法满足分配律。在我们的推广中，假定 `S` 是幺半群（运算为 `⊕`，中性元为 `0`），这两个条件（吸收律和分配律）就成了下面的形式：

```
    c ⊘ 0   = 0
    c ⊘ (x ⊕ y)  = (c ⊘ x) ⊕ (c ⊘ y)
```

如果把 `c ⊘ _` 看成 `S -> S` 的映射（函数），这两个条件说的是：这个映射保持 `0`，并与 `⊕` 交换。换句话说，`c ⊘ _` 是从 `S` 到它自身的同态（即自同态）。

有了这些条件——`P` 在 `S` 上的幺半群作用是 `S` 上的自同态——就能把一般的递推关系写成已经熟悉的形式（`⊘` 作“乘法”，`⊕` 作加法）：

```
    ⎡ xᵢ ⎤  =  ⎡ cᵢ bᵢ ⎤  ⎡ xᵢ₋₁ ⎤
    ⎣ 1  ⎦     ⎣ 0 1  ⎦  ⎣  1  ⎦
```

它有矩阵乘积形式的解，可以用幺半群归约来算。当然，这些矩阵相当不寻常：第一列和第二列的类型不同。尽管如此，有了上面的条件，“矩阵”乘法有良好的定义，也满足结合律（这很容易验证）。这样的矩阵幺半群（配上这样定义的不寻常的矩阵乘积）称为 `P` 和 `S` 的（外）#emph[半直积]。

感谢 James McKinna 让我注意到幺半群的积。

留给读者一道练习：考虑线性递推

```
    xᵢ = (xᵢ₋₁ ⊗ aᵢ) ⊕ bᵢ, i>0
    x₀ = b₀, i=0
```

其中 `⊗` 和 `⊕` 是满足结合律但#emph[不]满足交换律的运算。它不完全是本节处理过的那种形式。还能把 `xₙ` 作为幺半群归约来计算吗？`⊗` 和 `⊕` 要满足什么条件？

线性递推的历史很长，可以追溯到 1960 年代中期。Blelloch 1993 年的论文第 1.4.1 节总结了用幺半群归约（实际上是幺半群前缀扫描）求解线性递推的方法（奇怪的是，那一节没用“幺半群”这个词）。第 1.4.2 节提到了矩阵，但与第 1.4.1 节一样，没想到矩阵乘积这个解法。第 1.4.2 节还把对运算的要求说错了：高阶递推需要的是半环。第 1.4.1 节讨论的半结合运算就是幺半群作用——同样没被认出来。

=== 参考文献

Guy E. Blelloch: Prefix Sums and Their Applications \
Synthesis of Parallel Algorithms, John H. Reif ed., Morgan Kaufmann, 1993 \
#link("https://www.cs.cmu.edu/~blelloch/papers/Ble93.pdf")

== Boyer–Moore 多数投票

这一节讲怎样把 Boyer–Moore 多数投票算法表成幺半群归约、从而易并行地执行，并证明这样做的正确性，全文见#link("https://okmij.org/ftp/Algorithms/map-monoid-reduce.html#BM")[Boyer-Moore majority voting]（已收入本文集的《Boyer–Moore 多数投票》）。

== 嵌套的分组与聚合：幺半群的纵向复合

幺半群归约另一个有教益的例子是嵌套的分组与聚合——数据分析中的典型问题。分组与聚合本身可以表成幺半群推导式，即 map-reduce，这一点 Fegaras 和 Maier 在他们开创性的幺半群推导式论文中已经有深刻的阐述。不过在我们这里，一次分组与聚合的结果还要再分组、再聚合——一次又一次。#link("https://okmij.org/ftp/Algorithms/nested-aggregation.html")[先前的一篇文章]（已收入本文集的《嵌套的分组与聚合》）讲了这个问题的一个最优的顺序解法。说来有趣，那里面也出现了幺半群，只是没有明确说出它们是怎样复合的。这里我们要说明，把特定的幺半群“摞起来”仍然得到幺半群——因而可以易并行地处理。

和先前那篇文章一样，贯穿全节的例子是 Advent of Code 2022 的一道题，概括如下：

#quote(block: true)[
输入是一串数，由竖线分隔成若干块，每块包含多个以逗号分隔的数。任务是计算每块的和，并找出所有块中的最大值。

示例输入如下： \
`100,200,300|400|500,600|700,800,900|1000`
]

先前那篇文章给出了一个高效的顺序解法——只扫一遍，不做缓冲。现在我们给出一个易并行的解法。要特别指出的是，输入可以任意切分，例如

```
    100,20  0,300|40    0|500,600   |700,800  ,900|1000
```

随随便便就把数和分隔符切断了。我们可以 `mmap` 输入文件，把一段页面分给一个工作者（一个 CPU 核），不必操心数据是否、怎样与页边界对齐。各个工作者于是都能并行地运行，内存用量是常量，没有依赖，没有竞争——加速比是线性的。这样的处理也非常适合 GPU。

这个问题一个更贴近实际的变体是：比如说，在一个 UTF-8 编码的文本文件中找出出现最频繁的 10 个词。

=== 热身

为了建立直觉，先考虑这个问题的一个简单版本。输入是一个由分隔符隔开的、类型为 α 的项的序列。例如，α 为 `char` 的情形，确切地说是数字：

```ocaml
    let adv22_input =
    ['1'; '0'; '0'; ','; '2'; '0'; '0'; ','; '3'; '0'; '0'; '|'; '4'; '0'; '0';...]
```

为简单起见，这里的输入取为表；在完整版本中，输入是字节数组或文件。任务是把分隔符（逗号和竖线）之间的项分成组。

形式地说，任务是把 $(α+δ)^*$ 转换成 $(α^(* arrow.t))^*$，其中 $α^(* arrow.t)$ 是不含分隔符的极大子序列。这里 δ 是分隔符的类型（集合）。我们用“+”表示（两个类型或序列的）并，用乘法表示拼接；上标的星号是 Kleene 星号。请看：

$ (α+δ)^* = (α^* δ^*)^* = α^* + α^* δ (α^* δ)^* α^* = α^* + α^* δ (α^(* arrow.t) δ)^* α^* $

这里用的是差不多标准的代数（只有乘法，即序列拼接，不满足交换律）。用文字来说：一个序列 $(α+δ)^*$ 或者

- 没有分隔符：$α^*$
- 有一个分隔符：$α^* δ α^*$
- 有不止一个分隔符：$α^* δ (α^(* arrow.t) δ)^+ α^*$

在最后一种情形中，分隔符之间的 $α^*$ 子序列按定义是极大的。这种表示在拼接（“乘法”）下封闭#footnote[译注　原文第二行的第二个因子漏了右括号，这里已补上。]：

$ (α+δ)^* &= (α+δ)^* (α+δ)^* \
  &= (α^* + α^* δ (α^(* arrow.t) δ)^* α^*) (α^* + α^* δ (α^(* arrow.t) δ)^* α^*) \
  &= α^* + α^* δ (α^(* arrow.t) δ)^* α^* + α^* δ (α^(* arrow.t) δ)^* α^* α^* δ (α^(* arrow.t) δ)^* α^* = α^* + α^* δ (α^(* arrow.t) δ)^* α^* $

原来的 $(α+δ)^*$ 是一个幺半群：运算是拼接，零元是空序列。我们刚刚说明，表示 $α^* + α^* δ (α^(* arrow.t) δ)^* α^*$ 也是一个幺半群；幺半群运算可以直接从上面的等式读出来。

具体到 OCaml，$α^* + α^* δ (α^(* arrow.t) δ)^* α^*$ 就是和数据类型：

```ocaml
    type delim = char
    type 'a chunk = A of 'a list
               | C of 'a list * delim * (('a list) * delim) list * 'a list
```

幺半群于是就是

```ocaml
    let wap_monoid =
    {zero = A [];
     op = fun x y -> match (x,y) with
     | (A lx,A ly) -> A (lx @ ly)
     | (A lx,C (l,d,c,r)) -> C (lx @ l, d,c,r)
     | (C (l,d,c,r),A ly) -> C (l,d,c, r @ ly)
     | (C (lx,dx,cx,rx),C (ly,dy,cy,ry)) ->
                  C (lx,dx, (cx @ [(rx@ly),dy] @ cy), ry)}
```

这是序列拼接的一个复杂版本，考虑到了夹在分隔符之间的 $α^*$ 子序列必须是极大的。

这个幺半群表示一个 $(α+δ)^*$ 子序列：空子序列表示为 `A []`，单元素子序列表示为 `A [c]` 或 `C ([],d,[],[])`（取决于元素是数字 `c` 还是分隔符 `d`）。表示整个输入的幺半群元素由 map-reduce 求出：

```ocaml
    adv22_input |>
    map_reduce (function '0'..'9' as c -> A [c] | d -> C ([],d,[],[]))
      wap_monoid
```

结果是

```ocaml
    C (['1'; '0'; '0'], ',',
       [(['2'; '0'; '0'], ','); (['3'; '0'; '0'], '|'); ...],
       ['1'; '0'; '0'; '0'])
```

然后就可以取出那些不含分隔符的极大子序列：

```ocaml
    let of_chunk : 'a chunk -> ('a list) list = function
        | A x -> [x]
        | C (l,d,c,r) -> [l] @ (List.map fst c) @ [r]
```

可见，热身任务用 map-reduce 解决了，最后再用 `of_chunk` 取出结果。

热身的例子把由数字和分隔符组成的输入表转换成 `((char list)) list`，其中 `list` 出现了两次。现在我们把这两处换成任意的幺半群。

=== 幺半群的纵向复合

刚才介绍的代数背景，让我们能很容易地推广热身的例子，解决任意的嵌套分组与聚合问题。从宽泛的角度看，热身的例子是把一个序列 $(α+δ)^*$（α 项中间夹着分隔符 δ）转换成一个序列 $(α^(* arrow.t) + δ')^*$，即由不含分隔符的极大子序列 $α^(* arrow.t)$ 组成、中间同样夹着分隔符的序列，不过这些分隔符 δ' 一般要少一些。（分组的分隔符保留下来，只用于分隔组内各项的分隔符则在聚合之后消失。）

现在我们从序列推广到任意的幺半群。首先，假设有一个可观察幺半群 `M1`，它把序列 $α^(* arrow.t)$ 归约为某个值 ρ（例如把数字序列归约为整数）。第一步推广是从 $(α+δ)^*$ 到 $(ρ+δ')^*$ 的归约。再假设有一个幺半群 `M2`，它归约 $(ρ+δ')^*$。这个幺半群不仅应当接受 ρ 项，还应当接受分隔符。于是值得引入接受分隔符的幺半群：

```ocaml
    module type obs_del_monoid = sig
      include obs_monoid
      type del                           (* 分隔符的类型 *)
      val del : del -> t
    end
```

有了这样的 `M1` 和 `M2`，就能构造一个 `obs_del_monoid`，一遍就把 $(α+δ)^*$ 归约完：

```ocaml
    module ChunkMonoid(S:sig
       module M1: obs_monoid
       module M2: obs_del_monoid with type ix = M1.obs
       val del_ign : M2.del -> bool
      end) :
        (obs_del_monoid with
         type del = S.M2.del and type ix = S.M1.ix and type obs = S.M2.obs) = struct
      open S
      type t = A of M1.t | C of M1.t * M2.t * M1.t    (* 块 *)
      let zero = A M1.zero
      let m1_to_m2 : M1.t -> M2.t = fun x -> M2.gen (M1.obs x)
      let op x y = match (x,y) with
      | (A lx,A ly) -> A (M1.op lx ly)
      | (A lx,C (l,c,r)) -> C (M1.op lx l, c, r)
      | (C (l,c,r),A ly) -> C (l,c, M1.op r ly)
      | (C (lx,cx,rx),C (ly,cy,ry)) ->
          C (lx, M2.op cx (M2.op (m1_to_m2 (M1.op rx ly)) cy), ry)
      type ix = M1.ix
      let gen x = A (M1.gen x)
      type del = M2.del
      let del c =
        if del_ign c then A M1.zero
        else C (M1.zero, M2.del c, M1.zero)
      type obs = M2.obs
      let obs = function
        | A x -> m1_to_m2 x |> M2.obs
        | C (l,c,r) -> M2.(op (m1_to_m2 l) (op c (m1_to_m2 r)) |> obs)
    end
```

这里 `del_ign` 是判断哪些分隔符要忽略的谓词。这就是幺半群的纵向复合。只要幺半群 `M1` 和 `M2` 是高效的——运算只用常量的时间和空间——`ChunkMonoid` 也就是高效的。

`ChunkMonoid` 产生的是 `obs_del_monoid`，可以一次又一次地再复合。Advent of Code 2022 的完整问题就是在下面这个幺半群上的归约：

```ocaml
    struct
     include
      ChunkMonoid (struct
          module M1 = struct include Horner
                      type ix = char
                      let gen x = (Char.code x - Char.code '0') |> gen end
          let del_ign = Fun.const false
          module M2 = ChunkMonoid (struct
              module M1 = AsIs(Sum)
              let del_ign = ((=) ',')
              module M2 = struct
               include AsIs(Max)
               type del = char
               let del c = assert (c='|'); zero
               end
             end)
        end)
     let gen = function '0'..'9' as c -> gen c | c -> del c
    end
```

至此，我们说明了嵌套的分组与聚合是一次高效幺半群上的归约。它不仅能扫一遍就做完，用常量空间和（输入规模的）线性时间，还能易并行地做，加速比是线性的。

这里讲的问题让人想起 Steele 在 ICFP 演讲中讲过的那个问题。他也用了“块”和分段的想法。不过我们这里的问题是分块处理的三重嵌套——复杂了三倍——而且推导出了一般的幺半群纵向复合。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/nested-aggregation.html")[Nested Grouping-Aggregation]（已收入本文集的《嵌套的分组与聚合》） \
提出这个问题并给出顺序解法。不可思议的是，它也用了幺半群和幺半群复合，只是没有明确意识到。

#link("https://okmij.org/ftp/Algorithms/talk_FP_Madrid.ml")[`talk_FP_Madrid.ml`]（16K） \
完整的 OCaml 代码，含各种幺半群和幺半群复合（包括嵌套聚合的复合）

#link("https://okmij.org/ftp/Algorithms/par_nested_agg.ml")[`par_nested_agg.ml`]（10K） \
用 OCaml domain 做并行嵌套聚合的完整多核 OCaml 代码。基准测试用的是一个 4.6GB 的文件（与 Advent of Code 示例文件结构相同）。每个核分到文件的一片来做归约，再由主线程收集结果。并行代码不需要任何加锁，保证没有竞争。

== 为嵌套的分组与聚合生成并行的 map-reduce

本节把幺半群和幺半群归约（具体说是前面“幺半群的纵向复合”一节）改写成另一种形式，即命令式的形式，适合为共享内存的多处理生成高性能、低层次的一阶命令式代码。（前面的函数式接口更适合消息传递，例如 MPI。）

为了说明，我们用 MetaOCaml 生成 OCaml 代码。不过生成的 OCaml 代码有意写得很低层次：没有代数数据类型，没有模式匹配，当然也没有一等函数。这样的代码随后可以外包给 C。

前面一再强调，幺半群归约有好几种做法。一种是顺序的：左 fold，也就是累积式的 for 循环。它只需要可观察幺半群接口的一个子集：

```ocaml
    module type state_machine = sig
      type t
      val zero : t
      type ix
      val opgen : t -> ix -> t
      type obs
      val obs : t -> obs
    end
```

这是状态机的接口：状态为 `t`；初始状态为 `zero`；输入字母表为 `ix`；状态转移 `opgen` 由当前状态和当前输入算出新状态；观察为 `obs`。这个接口可以改写成命令式的形式：

```ocaml
    module type upd_state_machine = sig
      type u
      type unt
      val newupd : (u -> unt) -> unt
      type ix
      val updgen  : u -> ix -> unt
      type obs
      val obs : u -> (obs -> unt) -> unt
    end
```

类型 `u` 是可更新状态的类型（例如引用单元）；`newupd` 分配并初始化状态，`updgen` 根据当前输入更新状态，`obs` 观察状态。类型 `unt` 可以说是“动作”的类型；它也是一个幺半群，让我们能复合动作。例如，`unt` 可以是 `unit`（命令式语句的类型），也可以是 `unit code`（命令式语句的代码）。

幺半群不只是状态机：可以说，幺半群归约还能一片一片地做。因此，幺半群不仅提供 `opgen : t -> ix -> t`，根据当前输入 `ix` 更新状态 `t`，还提供 `op : t -> t -> t`，用来拼接或者说合并（部分累积的）状态。所以命令式版本的可观察幺半群还提供两类运算：从可更新状态 `u` 中取出当前状态，以及用导入的状态 `t` 更新 `u`：

```ocaml
    module type upd_monoid = sig
      type u
      type unt
      val newupd : (u -> unt) -> unt
      type ix
      val updgen  : u -> ix -> unt
      type obs
      val obs : u -> (obs -> unt) -> unt

      type t                                (* 可导出的状态 *)
      val from_upd : u -> t                 (* 导出 u        *)
      val upd   : u -> t -> unt             (* 更新 u        *)
      val set   : u -> t -> unt
      val reset : u  -> unt

      type us                               (* u 的复数 *)
      type usix
      val newupds : usix -> (us -> unt) -> unt
      val us_set : us -> usix -> t -> unt
      val us_get : us -> usix -> t
    end
```

一片一片的处理可以各自独立地做，可能的话就并行地做。因此接口提供了 `us`，为每个工作者（核）创建一份独立的可更新状态。类型 `us` 及其运算由此支持并行 for 循环（我们在多核 OCaml 中用 domain 来模拟它）。

实现了若干个分阶段的 `upd_monoid`（包括幺半群的纵向复合）的源代码见下。生成的 OCaml 代码也见下：它确实是一阶的、低层次的、命令式的——实质上就是用 OCaml 记法写的 C。

总的来说，代码生成加上更新语义，在单核上稳定地带来 4 倍的加速，并能扩展到多核。

=== 版本

当前版本为 2025 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/spar_nested_agg.ml")[`spar_nested_agg.ml`]（25K） \
`par_nested_agg.ml` 的分阶段版本，也引入了面向更新的幺半群。

#link("https://okmij.org/ftp/Algorithms/pa_na_red.ml")[`pa_na_red.ml`]（23K） \
为并行嵌套聚合生成的代码。它接受文件描述符和要用的核数。

#link("https://okmij.org/ftp/Algorithms/par_na_main.ml")[`par_na_main.ml`]（2K） \
运行生成代码的主函数，也给出了基准测试的结果。

== 结论

Guy Steele 在 ICFP'09 主题演讲中劝我们尽量用 reduce（或 `map_reduce`），而不用 fold。与 fold 不同，reduce 不把我们绑定在某一种求值策略上。它可以顺序地做，可以易并行地做，也可以按树的方式做。就像数学里的 Σ 记号，它规定要把什么加起来，却不规定怎么加、按什么次序加。

Guy Steele 的结论同样适用于本文，尤其是他最后的想法：

- 满足结合律的组合运算符是一件非常了不起的大事
- 发明（并证明）新的组合运算符是一件非常、非常了不起的大事
