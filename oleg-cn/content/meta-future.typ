#import "../common.typ": *

= 把半隐式的成批远程代码执行看作分阶段 <oleg-meta-future>

#note[原文：#link("https://okmij.org/ftp/meta-future/")[Semi-implicit batched remote code execution as staging]，作者最后更新于 2010 年 12 月 7 日。]

- 引言
- 复习：按名调用、按值调用、按需调用
- 通过例子认识 Chourai：远程应用
- 远程条件执行：相册的例子
- Chourai 的实现
- 与相关工作的简要比较

== 引言

把若干个远程过程操作或远程对象操作合成一批，放进一个请求，可以减少客户端与服务器之间网络往返的次数，降低通信开销，确实能显著提高分布式应用的性能。可这些好处也有代价：为了凑出大批次，得重新组织代码；代码也更难推理，预测其性能都难，更不用说确认其正确性了。总的研究目标是减少这些弊端。

我们介绍一种半隐式的成批机制：与远程服务器通信的位置是显式的，代理却隐藏了起来，省去了编写代理的麻烦。客户端代码的改动极少，主要是加上对 `force` 的调用。类型检查器不会让程序员忘记调用 `force`。远程的批处理服务器简单而通用，不必为特定的客户端做优化。

我们的机制既能把彼此独立的远程调用合成一批，也能把有数据依赖的远程调用合成一批。这一机制是可组合的：程序员可以用组合、应用和命名，构建嵌套的应用以及条件语句（也可能还有迭代语句）。编写远程程序与编写有类型的本地程序完全一样：它在本地做类型检查，甚至可以在本地执行（以便调试）。

关键的洞见有这样几点：把远程执行看作一种分阶段（元程序设计）；把单纯的远程函数调用推广为远程的应用式表达式和条件表达式；为这样的表达式引入一个嵌入式领域专用语言 Chourai。这样，一批相互依赖的远程函数调用就可以看作一个 A 正规形的复杂应用式表达式。另一个关键的洞见是，用按需调用模拟按值调用居然是有道理的。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

分阶段的 future 最早在 IFIP WG 2.11 工作组第九次会议上报告。加拿大安大略省滑铁卢，2010 年 12 月 2 日

== 与相关工作的简要比较

我们的做法与 BRMI 特别接近：

Eli Tilevich, William R. Cook, Yang Jiao: Explicit Batching for Distributed Objects \
Proc. IEEE International Conference on Distributed Computing Systems (ICDCS 2009) \
#link("http://research.cs.vt.edu/vtspaces/brmi/")

BRMI 是一个纯 Java 库，它实现的代理对象与 Java RMI 对象不同：调用代理对象的操作时，它们并不立即联系远程服务器，而是记下要做的操作，返回“future”。客户端调用 BRMI 的 `flush` 操作时，积攒起来的对象操作就一批发给服务器；服务器的回复分发给各个 BRMI future，客户端随后可以查询它们。

我们也用 future 表示可能尚未算出的结果。与 BRMI 不同，请求 future 的值时我们并不抛出异常，而是由这个请求发起与服务器的通信，一并处理所有未完成的 future。因此我们不需要 `flush`。与 BRMI 不同，而与按需调用语言或声明式并行语言相同，我们把 future 严格地当作单赋值的实体。最明显的区别（除了避开 Java 以及一切 OOP 之外）在于，我们把远程执行的表达式所用的语言看作一个有类型的嵌入式领域专用语言（EDSL）。

与 BRMI 有点关系的还有 BEST：

Ali Ibrahim, Yang Jiao, Eli Tilevich, and William R. Cook: Remote Batch Invocation for Compositional Object Services \
Proc. European Conference on Object-Oriented Programming (ECOOP 2009).

BEST 远不如 BRMI 显式；BEST 实质上是一门新的类 Java 语言，有它自己的编译器（编译成普通的 Java）。

用 future 把远程调用合成一批，这个想法相当古老：

P. Bogle and B. Liskov. Reducing cross domain call overhead using batched futures. OOPSLA'94

与成批 future 不同，我们既支持把相关的函数调用合成一批，也支持把无关的函数调用以及返回原始类型值的调用合成一批。我们还支持条件表达式和其他控制表达式。

其他相关工作，上面所引的论文已有很好的综述。

== 通过例子认识 Chourai：远程应用

我们通过一系列例子介绍 Chourai。第一个是入门的例子，讲远程应用，包括简单的应用和嵌套的应用。为具体起见，我们取阶乘作为远程应用的函数。后面第二组相册的例子更贴近现实。

远程执行的计算用嵌入 OCaml 的领域专用语言 Chourai 描述。签名 `CHR` 定义了这个语言的语法。下面是 `CHR` 中这个入门例子要用到的部分。Chourai 是有类型的：类型为 `t` 的 Chourai 表达式表示为类型为 `t chr` 的 OCaml 值；类型构造子 `chr` 是抽象的。目前这个语言的子集包括整数、布尔和字符串字面量，以及应用：

```ocaml
module type CHR = sig
 type 'a chr
 
 val unit    : unit chr
 val int     : int    -> int chr
 val bool    : bool   -> bool chr
 val string  : string -> string chr

 val app   : ('a -> 'b) chr -> 'a chr -> 'b chr

 val force : 'a chr -> 'a
end
```

签名里还有操作 `force`，用来取得 Chourai 计算所表示的 OCaml 值。调用 `force` 会强制对 Chourai 表达式求值，除非它已经求过值；那样的话，`force` 立即返回算出的值或异常。

Eddy Westbrook 指出，`'a chr` 似乎是余单子（co-monad）：可以从任何 `'a chr` 表达式中取出值（用#emph[多态]函数 force，也就是 extract）。然而，并没有多态的注入函数 `'a -> 'a chr`——没有 `return`。

Chourai 语言有表示（远程应用的）函数的常量；我们的入门例子需要阶乘：

```ocaml
module type CHRFact = sig
 include CHR
 val fact : (int -> int) chr
end
```

Chourai 签名的不同实现以不同的方式解释 Chourai 表达式。例如，可以实现一个在本地及早地解释表达式的 Chourai，这对调试很有用。这里演示的实现则在远程、即一台可以通过网络套接字访问的服务器上解释 Chourai。这个实现还有点惰性。我们以交互方式编写例子：加载 Chourai 库之后，把表达式提交给 OCaml 解释器的顶层。在下面的会话记录中，OCaml 顶层的回应是缩进的。我们还给出相应的服务器执行跟踪；跟踪的每一行都有缩进，并带前缀 `server:`。

```ocaml
let t1 = app fact (int 7);;
    val t1 : int Rpc_dsl.BatchFact.chr = <abstr>
let t2 = app fact (int 4);;
    val t2 : int Rpc_dsl.BatchFact.chr = <abstr>

let t12 = (force t1 - force t2);;
  server: New connection
  server: Evaluating: App Tag:Factorial 7
  server: Evaluating: App Tag:Factorial 4
  server: Responses computed successfully. Replying...
    Waiting for a response
    val t12 : int = 5016
```

我们先算差 `7! - 4!`。OCaml 变量 `t1` 绑定到 Chourai 表达式 `fact 7` 的代码上。跟踪中看不到阶乘的求值。可以把 `t1` 看作 `7!` 的#emph[future]。我们并不马上需要 `7!` 的值，因此执行接着往下走，不去理会这个 future。输入 `4!` 的 future 之后，我们转而计算差，这时确实需要两个阶乘的值了。我们对这两个 future 做 `force`，取出它们的值。第一次使用 `force` 时，所有未完成的计算都发给了服务器。服务器的跟踪表明两个阶乘计算都到达并执行了。我们看到了结果；“Waiting for a response”这句话只出现一次，说明与服务器只通信了一次。读者也许想知道，两个被强制的表达式 `force t1` 和 `force t2` 哪个先求值。我们会看到，这无关紧要。的确，如果像下面这样修改例子：

```ocaml
let t1' = app fact (int 7);;
    val t1' : int Rpc_dsl.BatchFact.chr = <abstr>
let t2' = app fact (int 4);;
    val t2' : int Rpc_dsl.BatchFact.chr = <abstr>

let t12' = (force t2' - force t1');;
  server: New connection
  server: Evaluating: App Tag:Factorial 7
  server: Evaluating: App Tag:Factorial 4
  server: Responses computed successfully. Replying...
    Waiting for a response
    val t12' : int = -5016
```

我们看到的是#emph[同样的]服务器跟踪。服务器按客户端创建 `7!` 和 `4!` 的次序对它们求值。其中一个表达式是推测性地求值的——也就是说，并没有被强制。程序员不必知道是哪一个。尽管求值方式有点像惰性求值（如果不是马上需要远程调用的结果，客户端可以不等结果就继续执行），Chourai 本质上是严格语言。所有 Chourai 表达式都会#emph[按照]它们在客户端输入的#emph[次序]执行（假定客户端最终会用 `force`）。换句话说，客户端的计算和服务器的计算各自都按按值调用的次序执行；服务器计算相对于客户端计算的次序则可能是不确定的——正是这一点使成批成为可能。

到目前为止，我们合成一批的都是彼此独立的函数调用。现在来求 `(3!)!`，它需要两次远程函数调用，第一次调用的结果是第二次调用的实参。

```ocaml
let t3 = app fact (int 3);;
    val t3 : int Rpc_dsl.BatchFact.chr = <abstr>
let t4 = app fact t3;;
    val t4 : int Rpc_dsl.BatchFact.chr = <abstr>

let t4v = force t4;;
  server: New connection
  server: Evaluating: App Tag:Factorial 3
  server: Evaluating: App Tag:Factorial Var5
  server: Responses computed successfully. Replying...
    Waiting for a response
    val t4v : int = 720

let t5 = force t3;;
    val t5 : int = 6
```

可以把 `t4` 看作嵌套的 Chourai 应用 `fact (fact 3)` 的代码。会话记录再次表明与服务器只通信了一次。对 `t5` 求值没有任何通信就得到了结果，因为 future `t3` 的值已经知道了。

现在来演示异常处理。如果 `fact` 的实参是负数，我们的阶乘服务器就抛出异常。

```ocaml
let t3'  = app fact (int (-1));;
    val t3' : int Rpc_dsl.BatchFact.chr = <abstr>
let t4'  = app fact t3';;
    val t4' : int Rpc_dsl.BatchFact.chr = <abstr>

force t4';;
  server: New connection
  server: Evaluating: App Tag:Factorial -1
  server: Responses computed partly or not at all. Replying...
    Waiting for a response
    Exception:
    Failure "Skipped due to the earlier: Failure(\"fact on a negative number\")".

force t3';;
    Exception: Failure "Failure(\"fact on a negative number\")".
```

服务器收到两个要求值的阶乘应用；第一个抛出了异常。按照目前的策略，服务器终止这一批，把这一批中所有表达式的结果都设为异常。客户端一要求 future 的值，就抛出异常。抛出的异常可能源于更早的计算中的异常，`t4'` 就是这种情形。

我们要强调 Chourai 与 BRMI，或者一般地与 Java RMI，在对待远程计算上的不同。远程对象调用（RMI）通常用桩和代理来解释：“桩实现远程接口，充当远程对象在客户端的代理；对桩的操作转发给远程对象”（Tilevich 等人，ICDCS 2009）。函数式程序设计的看法似乎又一次更加清楚：远程过程调用不过是嵌入式 DSL 中的一个应用。一批相关的调用就是一个嵌套应用的#emph[代码]。甚至可以把类型构造子 `chr` 看作 MetaOCaml 的 `code`。嵌套的 Chourai 应用 `fact (fact 3)` 在 OCaml 中表示为 `app fact (app fact (int 3))`，强制它时会产生下面这一批：

```
[(v1, App Factorial 3)
 (v2, App Factorial v1)]
```

这一批就是那个嵌套应用的#emph[A 正规形]。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-future/fact_client.ml")[`fact_client.ml`]（5K） \
阶乘的例子：客户端代码和许多回归测试

#link("https://okmij.org/ftp/meta-future/fact.ml")[`fact.ml`]（\<1K） \
服务器所执行的阶乘的代码

== 远程条件执行：相册的例子

第二组相册的例子取自 Java RMI 的文献。其中一个例子是遍历远程链表，这是 Java RMI 的一个微基准测试。相册的例子与 Tilevich 等人在 ICDCS 2009 论文中贯穿全文的例子——远程文件服务器——非常接近。

相册的例子展示了 Chourai 的布尔操作和条件操作，它们在 OCaml 中用 `CHR` 签名中前面略去的下列成员编码：

```ocaml
module type CHR = sig
 type 'a chr
 ...         (* 见上文 *)

 val app2  : ('a -> 'b -> 'c) chr -> 'a chr -> 'b chr -> 'c chr

 val lt    : (int -> int -> bool) chr

 val guard : bool chr -> (unit -> 'a chr) -> bool chr
end
```

操作 `app2` 编码二元应用；`lt` 表示一个二元函数，检验第一个整数实参是否小于第二个。特殊形式 `guard` 是 Chourai 中的控制结构：它接受一个测试和一个（一般有副作用的）Chourai 表达式，只有测试求值为 `true` 时才对这个表达式求值。`guard` 形式返回测试的结果。OCaml 和 Chourai 都是按值调用的，所以 `guard` 的第二个实参必须用 thunk 编码成未求值的表达式。

相册的例子遍历远程的相册集，查询相册的标题和评分，删除评分低的相册。这个例子给 Chourai 添加了若干个表示相册操作的函数常量。最值得注意的改动是一个描述单个相册的自定义数据类型 `album_descr`。相册由服务器管理，所以对客户端而言 `album_descr` 是#emph[抽象]数据类型，表示一个远程相册的引用或者说句柄。于是相册的接口如下：

```ocaml
val get_album    : (string -> album_descr) chr
val next_album   : (album_descr -> album_descr) chr
val get_title    : (album_descr -> string) chr
val get_rating   : (album_descr -> int) chr
val delete_album : (album_descr -> string) chr
```

函数 `get_album` 给出由字符串实参标识的相册集中第一个相册的句柄。函数 `next_album` 相当于表的 `tail`，给出下一个相册的句柄；相册集到头了就引发异常。函数 `get_title` 和 `get_rating` 返回远程相册的属性，`delete_album` 请服务器删除 `album_descr` 所表示的相册。

第一个测试查询大相册集中第一个相册的标题和评分。和前面一样，我们在 OCaml 顶层提示符下输入表达式，观察顶层的回应（在下面的会话记录中缩进显示）。我们还给出服务器的跟踪。第一个测试的跟踪表明客户端与服务器之间只往返了一次：三个远程应用合成一批，放进了一个请求：

```ocaml
let t11 = app get_album (string "large");;
    val t11 : Album.album_descr Album.chr
let t1v = let title = app get_title t11 and rating = app get_rating t11
          in (force title, force rating);;
  server: New connection
  server: Evaluating: App Tag:get_album "large"
  server: Evaluating: App Tag:get_title Var8
  server: Evaluating: App Tag:get_rating Var8
  server: Responses computed successfully. Replying...
    Waiting for a response
    val t1v : string * int = ("Title 100", 1)
```

下一个测试取相册集中第 `n` 个相册的标题和评分。服务器只支持相册集的类似表的接口，所以我们得执行 `next_album` 操作 `n-1` 次。为了便于遍历远程的表，我们编写一个跳过 `n` 个相册的操作。

```ocaml
let rec skip_albums n album =
 if n <= 0 then album
 else skip_albums (pred n) (app next_album album);;
    val skip_albums : int -> Album.album_descr Album.chr -> Album.album_descr Album.chr
```

我们要强调，`skip_album`#footnote[译注　原文正文写作 `skip_album`，代码中定义的函数名是 `skip_albums`。后文同。] 是#emph[客户端]函数，用远程函数 `next_album` 实现。我们毫不费事地得到了第 4 个相册的标题和评分：

```ocaml
let t31 = skip_albums 4 (app get_album (string "large"));;
    val t31 : Album.album_descr Album.chr

let t3v = let title = app get_title t31 and rating = app get_rating t31
          in (force title, force rating);;
  server: New connection
  server: Evaluating: App Tag:get_album "large"
  server: Evaluating: App Tag:next_album Var11
  server: Evaluating: App Tag:next_album Var12
  server: Evaluating: App Tag:next_album Var13
  server: Evaluating: App Tag:next_album Var14
  server: Evaluating: App Tag:get_title Var15
  server: Evaluating: App Tag:get_rating Var15
  server: Responses computed successfully. Replying...
    Waiting for a response
    val t3v : string * int = ("Title 104", 1)
```

只往返了一次：遍历表和查询最后那个元素的所有远程调用都合成一批，放进了一个请求。这个服务器跟踪也许会让人想起部分求值中标准的“power”例子：把幂函数针对静态已知的指数特化。的确，与 `power` 一样，`skip_album` 构建的 Chourai 表达式中，遍历循环完全展开了，因为迭代次数在本地、在客户端是已知的。不过相册的句柄是“动态的”（用部分求值的术语来说）。

最后一个测试是在相册集的前 `n` 个相册中删除评分低的。评分阈值和迭代次数在客户端已知（也就是静态的），评分却只有服务器知道（也就是“动态的”）。评分与阈值比较的结果无法事先知道，所以看起来整个操作没法在一批里执行：服务器遍历表时，得把评分送回客户端，由客户端比较，再告诉服务器是否要删除这个相册。然而，我们可以让服务器来做比较：Chourai 提供条件语句 `guard` 正是为此。用部分求值的行话说，测试是动态的，所以条件表达式也必须是动态的，也就是属于未来阶段的。

```ocaml
let t41 = (app get_album (string "large"));;
    val t41 : Album.album_descr Album.chr

let delete_low_rating n =
 let rec loop album i =
   let t = guard (app2 lt (app get_rating album) (int 5)) 
                 (fun () -> app delete_album album) in
   if i >= n then force t else
   loop (app next_album album) (succ i)
 in loop (app get_album (string "large")) 0;;
    val delete_low_rating : int -> bool = <fun>

delete_low_rating 4;;
  server: New connection
  server: Evaluating: App Tag:get_album "large"
  server: Evaluating: App Tag:get_album "large"
  server: Evaluating: App Tag:get_rating Var19
  server: Evaluating: App2 Tag:< Var20 5
  server: Evaluating: Guard Var21 in Let 22 = App Tag:delete_album Var19
  server: Evaluating: App Tag:delete_album Var19
  server: Evaluating: App Tag:next_album Var19
  server: Evaluating: App Tag:get_rating Var24
  server: Evaluating: App2 Tag:< Var25 5
  server: Evaluating: Guard Var26 in Let 27 = App Tag:delete_album Var24
  server: Evaluating: App Tag:next_album Var24
  server: Evaluating: App Tag:get_rating Var29
  server: Evaluating: App2 Tag:< Var30 5
  server: Evaluating: Guard Var31 in Let 32 = App Tag:delete_album Var29
  server: Evaluating: App Tag:delete_album Var29
  server: Evaluating: App Tag:next_album Var29
  server: Evaluating: App Tag:get_rating Var34
  server: Evaluating: App2 Tag:< Var35 5
  server: Evaluating: Guard Var36 in Let 37 = App Tag:delete_album Var34
  server: Evaluating: App Tag:next_album Var34
  server: Evaluating: App Tag:get_rating Var39
  server: Evaluating: App2 Tag:< Var40 5
  server: Evaluating: Guard Var41 in Let 42 = App Tag:delete_album Var39
  server: Evaluating: App Tag:delete_album Var39
  server: Responses computed successfully. Replying...
    Waiting for a response
    - : bool = true
```

我们用最直截了当的方式编写 `delete_low_rating`。它又是一个构建#emph[服务器]计算的#emph[客户端]函数。换句话说，它是 Chourai 宏，是 Chourai 生成器。出现 `app` 和 `app2` 的地方标出了 Chourai 表达式；其余的形式是 OCaml。OCaml 类型检查器确保整个操作是良类型的，还会提防阶段混淆。只看类型，就能判断哪个表达式属于哪个阶段（是 Chourai 表达式还是客户端表达式）。在我们的测试中，所有偶数号的相册评分都低。服务器跟踪表明，确实每隔一个相册就删除一个。整个操作在一批中执行。

从 DSL 的角度看远程过程调用，帮助我们看清了 RPC 背后的移动代码。我们能执行的不只是一个简单的远程调用；一个简单的解释器就给了我们一门“移动”代码、分布式计算的语言。这门语言是轻量级的；它有类型，并且是双重按值调用的，有助于程序员推理正确性和资源使用。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-future/album_client.ml")[`album_client.ml`]（6K） \
相册的例子：相册接口和客户端代码，外加许多测试。

#link("https://okmij.org/ftp/meta-future/album.ml")[`album.ml`]（4K） \
相册例子的客户端函数和服务器函数。这段代码演示了怎样给 Chourai 添加一个可序列化的自定义数据类型。

== Chourai 的实现

半隐式的成批远程代码执行，在客户端实现为嵌入式 DSL（Chourai），在服务器端实现为解释器。下面是它的实现，形式是一个 OCaml 库。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-future/rpc_dsl.mli")[`rpc_dsl.mli`]（2K） \
远程计算的有类型领域专用语言 Chourai 的语法：签名 CHR

#link("https://okmij.org/ftp/meta-future/rpc_dsl.ml")[`rpc_dsl.ml`]（6K） \
签名 CHR 的实现：把 EDSL 表达式编译成 A 正规形的序列，远程地、也许是推测性地执行

#link("https://okmij.org/ftp/meta-future/rpc_t.mli")[`rpc_t.mli`]（\<1K） \
在客户端和服务器之间传送的 Chourai 表达式和值的表示

#link("https://okmij.org/ftp/meta-future/future.mli")[`future.mli`]（\<1K） \
#link("https://okmij.org/ftp/meta-future/future.ml")[`future.ml`]（2K） \
future：可能尚未知道的值的表示

#link("https://okmij.org/ftp/meta-future/server.ml")[`server.ml`]（5K） \
Chourai 服务器 \
服务器的主要部分是两个函数的实现：函数 `eval` 对一个原始应用求值；函数 `execute` 对一个（A 正规形的）表达式序列求值，并把结果绑定到变量上。

#link("https://okmij.org/ftp/meta-future/wire.mli")[`wire.mli`]（3K） \
#link("https://okmij.org/ftp/meta-future/wire.ml")[`wire.ml`]（5K） \
线路格式；基本数据类型的序列化器和反序列化器；基于类型表示的通用的、有类型的序列化和反序列化

#link("https://okmij.org/ftp/meta-future/server_comm.mli")[`server_comm.mli`]（\<1K） \
#link("https://okmij.org/ftp/meta-future/server_comm.ml")[`server_comm.ml`]（2K） \
服务器的通信例程

#link("https://okmij.org/ftp/meta-future/config.ml")[`config.ml`]（\<1K） \
配置数据，如客户端与服务器连接的参数

#link("https://okmij.org/ftp/meta-future/Makefile")[`Makefile`]（2K） \
怎样编译这个库，怎样运行测试和例子

== 复习：按名调用、按值调用、按需调用

同一门简单的有类型高阶语言，我们以 tagless-final 风格给出它在 OCaml 中的三种有类型嵌入，借以说明按名调用、按值调用和按需调用这三种求值次序。这三个实现是三个 OCaml 结构，实现的是同一个签名。这样，我们也就复习了本项目的两个关键做法——tagless-final 嵌入和按需调用的实现。

=== 版本

当前版本为 2010 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/cookbook.html#call-by-any")[Parametrizing expressions by the evaluation order]（已收入本文集的《tagless-final 风格：应用与例子》） \
详细讲解底层的“tagless final”方法

#link("https://okmij.org/ftp/meta-future/call_by_any.ml")[`call_by_any.ml`]（6K） \
带注释和讲解的 OCaml 代码

#link("https://okmij.org/ftp/tagless-final/course/CBAny.hs")[`CBAny.hs`]（7K） \
Haskell 示范代码
