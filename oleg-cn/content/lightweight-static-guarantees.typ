#import "../common.typ": *

= 安全而高效，现在就能做到 <oleg-lightweight-static-guarantees>

#note[原文：#link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html")[Safe and Efficient, Now]（页面标题 Lightweight Static Guarantees），作者最后更新于 2021 年 4 月 12 日。]

我们找到了（事实上是十多年前就找到了）一种有纪律的程序设计风格，它利用实用而成熟的语言（如 OCaml、Scala、Haskell 等，在一定程度上还有 Java 和 C++）中#emph[现有的]类型系统，#emph[静态地]保证广泛的安全性质：

- 从不解引用空指针，也从不取空表的头部；
- 总是清洗用户输入；
- 访问大小在静态时未知的（动态分配的）数组时，只使用界内的下标。

这种技术与模块化开发、分离编译、命令式代码、原生可变数组、间接下标和一般递归都兼容。所得的程序不仅更可靠，而且更高效，因为需要的运行时检查更少了。这种技术并不能取代基础性的形式化方法；相反，它是对形式化方法的补充，并为之提供结构。形式化方法仍可用来证明（通常小而简单的）安全内核是正确的。我们的技术则把静态保证从内核扩展到整个程序。

有两件事令人吃惊：(i) 我们列举的这些竟然是可能的；(ii) 它是如此古老（可以追溯到 Morris 1973 年的论文）、如此简单，却又如此少用。

== 引言

对 Heartbleed——OpenSSL 库中的一个缺陷——的记忆开始淡去了。毕竟，可被利用的安全缺陷屡见不鲜。Heartbleed 仍然引人注目：修补它花了那么大的力气，而它本身又是那么微不足道。

和许多同类缺陷一样，它是不声不响地引入的。正如 SSL Heartbeat 特性的开发者所解释的：“我当时在改进 OpenSSL，提交了许多错误修正，添加了新特性。不幸的是，在其中一个新特性中，我漏掉了对一个存放长度的变量的验证。”开发者说，一位审查者“显然也没有注意到漏掉的验证，所以这个错误从开发分支进入了发布版本。”这个错误在（公开场合）两年内都没有被发现。

最终修复这个错误的 OpenSSL 补丁表明它确实微不足道：只有一条语句

```c
        memcpy(bp, pl, payload);
```

它把大小为 `payload` 的有效载荷数据从输入包（从指针 `pl` 开始）复制到输出包缓冲区，从位置 `bp` 开始。`payload` 的值先前已从输入包中读出。如果攻击者发来的包把有效载荷大小设为最大值，却不带任何实际的有效载荷数据，问题就来了。这时，`memcpy` 复制的不是所收到的包（它已经结束了）中的数据，而是 OpenSSL 输入缓冲区中的大量垃圾。那些“垃圾”实际上是遗留的数据，常常含有包括密码在内的敏感信息。

Heartbleed 还有一点令人不安：这个错误本来轻易就能避免——只要像 `memcpy` 这样的低层函数不能直接调用，只能通过包装函数调用，而包装函数会做合理性检查，例如检查 `pl + payload` 是否仍在输入包之内（输入包的边界随手可得）。这种调用限制在任何具有模块/命名空间抽象设施的语言（C++ 及以上）中都能实现——甚至在 C 中也行：准备好省略了受限函数的 `.h` 文件，针对它们做一次测试编译即可。性能也不必牺牲：包装函数可以是内联函数（或 C 宏），而长度合理性检查无论如何都是要做的。

抽象是关键词：对内部数据和函数的抽象迫使最终的程序员使用带安全检查的公共 API。通过防止篡改内部状态，抽象还确保安全检查所验证的任何不变式都保持有效。因此，安全检查不必一遍又一遍地做——如果所需的不变式可以从算法本来就要做的检查推出，甚至根本不必做。于是有了我们的口号：*安全而高效，现在就能做到*。

我们这种程序设计风格背后的基本思想无处不在，可以追溯到计算的黎明：硬件强制的对内存和设备的访问限制。这个硬件保护层把计算系统分为（可信的）内核（它在特权模式下运行，可以执行低层操作）和“用户级”程序，后者只能通过公共的内核 API（系统调用）访问设备，而系统调用会做合理性检查和访问检查。用户程序不能随意写磁盘。它必须做一次 `open` 系统调用，这个调用在授权和其他检查之后返回一个不透明的令牌，即文件描述符。描述符充当一种#emph[能力]，凭它可以执行规定的一组操作。它也代表授权已经成功这一事实，因此后续的操作不必重复授权。James Morris 1973 年的论文“Protection in Programming Languages”最早把操作系统中的思想，如内存保护、认证、能力、作用域控制，应用于软件。这篇论文演示了软件/语言保护层如何帮助我们局部地、模块化地推理程序。自 1973 年以来，程序设计语言的抽象设施变得更加丰富了。现在早该充分利用 Morris 的洞见了。

我们现在就能做到，就在现有的、成熟的程序设计语言中。要确保：

- 只解引用非空指针；
- 只除以非零的分母；
- 只取非空链表的头部或尾部；
- 只用范围内的下标对静态缓冲区作下标运算；以及
- 执行的 SQL 命令中不含来自外部输入的未经清洗的字符串。

这些在 C++ 和 Java 中就已经能做到。下面给出例子。

我们还能做得更多。现代语言中的泛型编程设施（参数多态）或高级模块系统，让我们能保证更多的安全性质，例如对一个只在运行时才知道大小的数组作安全的下标运算——而不必在每次访问时都做边界检查。我们甚至给出了保证不会缓冲区溢出的 KMP 字符串搜索——一个相当复杂、带间接下标的命令式算法。

Morris 的老思想确实管用。我们为什么不用呢？

=== 参考文献

“Costly error -- Heartbleed developer explains OpenSSL mistake that put Web at risk. ‘Trivial’ coding error in open source project wasn't intentional, report says” \
Jon Brodkin. Ars Technica, Apr 11, 2014 2:45 pm UTC \
#link("http://arstechnica.com/information-technology/2014/04/heartbleed-developer-explains-openssl-mistake-that-put-web-at-risk/") \
（在互联网上能找到的对这个问题的“解释”中，有多得出奇的是错误的，错误地归咎于 `OPENSSL_malloc`）

修复 Heartbleed 的 OpenSSL 补丁（从 OpenSSL 1.0.1f 版到 1.0.1g 版） \
#link("https://github.com/openssl/openssl/commit/96db9023b881d7cd9f379b0c154650d6c108e9a3#diff-2")

#link("https://xkcd.com/1354/") How the Heartbleed Bug Works

== 用户输入清洗与 SQL 注入

Heartbleed 只是疏于验证/清洗从用户或网络收到的数据的一个例子。另一个不幸太过常见的例子是输入注入攻击——特别是 SQL 注入，即“Bobby Tables”式的攻击。我曾在一个投入生产使用的 Web 应用服务器中实现了静态的 SQL 注入防范。实现起来很直截了当，也很有启发。

我写过一个 Web 应用服务器，它至少已在生产环境中持续运行了八年。服务器用用户提交的请求中的数据构造并执行 SQL 查询。SQL 注入和输入验证必须认真对待。开发到大约一半时，我决定试试“软件保护层”：让类型检查器提醒我漏掉了的输入验证。

这个想法很容易尝试：下面这个简单的库基本上就是全部了。（所示代码是 OCaml；也可以是 C++、Java、Scala 或许多其他语言。）

```ocaml
        module DirtyString : sig       (* 接口 *)
          type dirty_string               (* 抽象的 *)
          val dirty       : string -> dirty_string
          val escape      : dirty_string -> string
          val read_int    : dirty_string -> int option
          val read_ncname : dirty_string -> (string * dirty_string) option
        end = struct                   (* 实现 *)
          type dirty_string = string
          let dirty = %identity
          let read_int = int_of_string_opt
          ...
        end
```

方法 `dirty` 玷污给定的字符串，把它变成#emph[抽象]类型 `dirty_string` 的值。字符串一旦被玷污，能对它做的事就不多了：只能应用 `escape`、`read_int` 和 `read_ncname` 方法。后者试图读取一串字母数字的“安全”字符，把它们作为字符串返回，与输入的脏字符串的剩余部分配成对。`ncname` 字符串可以放心地用于构造 SQL 查询，因此作为普通的“干净”字符串返回。

在 `DirtyString` 的实现中，即在“内核”之内，`dirty_string` 就是普通的字符串。同样，`read_int` 方法不过是标准库中相应的函数。模块被内联后，真的没有任何开销。保护却依然存在：对库的用户来说，`dirty_string` 和 `string` 是不同的、不可互换的类型。

写好 `DirtyString` 库之后，我用 `dirty` 玷污了网络读取函数的结果，然后开始重新编译，留意类型错误。代码中每个使用用户输入的地方都被类型检查器标了出来：`dirty_string` 不能当作普通字符串使用。确实，需要某种验证/清洗。修正这些错误很简单，因为某种验证本来就有。我只需把现有的 `read_ncname` 改名为 `DirtyString.read_ncname`，等等。不过，我清楚地记得有一处被类型检查器标了出来，却没有任何验证检查。想了大约十分钟之后，我认定那个地方确实应该有一个验证检查。

这次经验相当令人鼓舞。我总共花了不到一个小时来实现 `DirtyString` 并相应地调整代码，还发现了一个真正的问题。就我所见，也没有运行时开销。

=== 参考文献

#link("https://www.xkcd.com/327/") Exploits of a Mom（又名“Bobby Tables”）

#link("https://okmij.org/ftp/Haskell/dependent-types.html#non-empty-list")[Non-empty lists]（已收入本文集的《近似的依赖类型程序设计》） \
类似的“玷污”技术确保不会出现“取空表的头部/尾部”错误（相当于 `NullPointerException`）

#link("https://okmij.org/ftp/ML/reverse.ml")[`reverse.ml`]（2K） \
带安全表访问的表反转：Non-empty lists 代码的 OCaml 版本

== 抽象类型——语言保护层

我们用一系列简单但已经有用的例子来解释，抽象究竟如何充当保护层，它强制了哪些不变式，对我们有什么好处。

假设我们有几个（假定为常量的）整数数组 `a1...an`，要反复在其中搜索某些元素的出现。不妨先创建这些数组的排序版本 `a1'...an'`，再用高效的二分搜索在其中搜索。然而有几个问题。首先，如何确保 `ai'` 仍然是原来的 `ai` 的排序版本？数组生来是可变的。每当我们把 `ai'` 作为参数传给某个函数时，都无法确定它保持不变（除非仔细检查那个函数的代码，如果代码可以得到的话）。最主要的是，二分搜索函数如何确定它的参数数组确实有序？检查数组是否有序根本不可取，因为那比搜索本身还费时间。

保护——访问限制——提供了有序性保证。考虑下面这个实现为 OCaml 模块的简单库。

```ocaml
        module ArraySearch : sig    (* 接口 *)
           type t                      (* 抽象的 *)
           val sort   : int array -> t
           val search : int -> t -> bool
        end = struct           (* 实现：“内核” *)
           type t = int array
           let sort : int array -> t = fun a ->
             let a' = Array.copy a in
             Array.sort compare a'; a'
                   (* 在有序数组 arr 中二分搜索 *)
           let search x arr = ...
        end
```

在几乎任何有模块系统的语言中都可以写出这样的代码。（稍后我们会给出另一种实现，使用闭包/对象。）这个库只提供两个操作：`sort` 和 `search`。前者接受一个整数数组，返回类型为 `t` 的值。库的用户对类型 `t` 一无所知。特别是，数组的访问和变更操作都不能应用于 `t` 值：如果试图这样做，类型检查器会抱怨 `t` 不是数组。事实上，`t` 不等于类型检查器所知的任何其他类型。因此，我们只能把 `t` 值交给多态函数（它们只是把它传来传去），或者交给库的 `search` 操作。下面是一个使用例子（针对我们最初设定中有两个数组 `a1` 和 `a2` 的情形）：

```ocaml
        let a1' = ArraySearch.sort a1        (* 首先，对数组排序 *)
        let a2' = ArraySearch.sort a2
        ...   (* 一些代码 *)
        let v1 = ArraySearch.search 1 a1' && ArraySearch.search 2 a2'
        ...   (* 更多代码 *)
        let f x = ArraySearch.search x a1' in
        f 1 && f 2
```

如果先 `open ArraySearch`，前缀 `ArraySearch` 就可以省略。

查看库的实现（`ArraySearch` 结构）可知，类型 `t` 实际上是 `int array`——但这只在实现内部才知道。因此，实现可以把 `t` 值当作数组处理，类型检查器不会抱怨。操作 `sort` 复制输入数组并对结果排序；`search` 不修改参数数组。因此我们可以断定，类型为 `t` 的值表示一个有序数组。它由 `sort` 排好序，没有在外部被别名引用，而 `t` 上的操作保持有序性。得出这一结论时，我们#emph[只]看了模块的实现，没有查看任何可能使用它的代码。库的用户无法知道 `t` 是什么，除了 `ArraySearch.search` 之外不能对它应用任何操作。因此有序性——可以与类型 `t` 联系在一起的性质，或者说不变式——确实成立。这就是类型抽象，即由类型检查器加强的访问限制的价值：由#emph[局部]推理确立的不变式在#emph[全局]得到保持。在我们的例子中，有序性不变式意味着 `search` 操作不需要检查它的参数是否是有序数组。它总是有序的。因此，类型抽象让我们能使用更快的算法，并确信它用得正确。

在转向第二个例子之前，我们来看有序数组搜索库的另一种实现，它使用一种不同的语言保护机制。

```ocaml
        let sort : int array -> (int -> bool) = fun a ->
          let a' = Array.copy a in
          let () = Array.sort compare a' in
                   (* 在有序数组 arr 中二分搜索 *)
          let search x arr = ... in
          fun x -> search x a'
```

这里，`sort` 接受一个 `int array`，返回一个在该数组中（高效地）搜索的操作。现在的抽象机制是一等函数：把函数作为结果返回。关键在于，返回的函数实际上是一个#emph[闭包] `fun x -> search x a'`，它含有对内部数组 `a'` 的引用。由于闭包是不透明的，不能被解构，嵌在其中的 `a'` 引用在闭包外不能被使用，也看不到。我们注意到，库的用户得不到对 `a'` 的任何其他引用；因此，`a'` 一旦排好序，就保持不变且有序。我们又一次看到了局部推理（只检查库的实现，而不检查它的使用），以及保护所带来的、局部不变式在全局保持有效的保证。

顺带一提，闭包实现与 Morris 1973 年论文中已经给出的实现类似（在一个不同的例子的背景下——不过 Morris 也提到了数组的有序性和二分搜索）。使用闭包有创建和使用它们的开销。使用 `ArraySearch` 模块则根本没有运行时开销：在内部，类型为 `t` 的值就是一个 `int array`，没有包装，也没有间接。

作为下一个例子（后面还会用到），考虑下面这个有四个操作的模块（库）：

```ocaml
        module Interv : sig    (* 接口 *)
           type t                  (* 抽象的 *)
           val lwb : t
           val upb : t
           val mid : t -> t -> t
           val to_int : t -> int
        end = struct           (* 实现：“内核” *)
           type t = int
           let lwb = 0
           let upb = 5
           let mid x y = (x + y) / 2   (* 在我们的范围内不会溢出 *)
           let to_int x = x
        end
```

这个库以 OCaml 模块的形式给出。类似的代码也可以很容易地用任何面向对象语言写成一个带受保护字段的类。

检查实现可以断定，我们可以给抽象类型 `Interv.t` 赋予这样的不变式：它表示一个从 0 到 5（含两端）的整数。确实，`lwb` 返回 0，遵守不变式。同样，`upb` 返回 5，在范围之内。操作 `mid` 既是 `t` 值的消费者，又是 `t` 值的生产者。作为消费者，它可以假定 `t` 的不变式：它是一个从 0 到 5 的数。在这个假定下，`mid` 的结果也是同一范围内的数。因此不变式得以确立。其结果是，`to_int` 操作的结果肯定是一个从 0 到 5（含两端）的整数。这样的保证正是下面要描述的安全数组下标运算的基础。

总之，语言保护层有助于确保由#emph[局部]推理确立的不变式在#emph[全局]得到保持。具体地说，类型抽象让我们能给抽象类型的值赋予一个不变式（一个命题）：例如，值表示某个范围内的数，或者一个有序数组。用抽象数据类型静态地表示和强制运行时值的复杂性质，这个想法是 Robin Milner 早在 1970 年代初设计爱丁堡 LCF 定理证明器时的主要洞见。

到目前为止所做的局部推理都是非正式的。它可以形式化到任何所需的程度。事实上，保护层通过使形式推理局部化、模块化而有助于形式推理。形式地分析比如 `Interv` 接口的实现，比分析使用该接口的整个程序要容易得多。

应当指出，抽象类型的保证来自抽象数据类型缺乏反射、扩展和内省。顺带一提，OCaml 在这方面要弱一些，因为多态相等可能破坏某些不变式。所以，一门语言的反射、扩展和内省设施可以看作缺点，而不是优点。

=== 参考文献

James H. Morris Jr.: Protection in Programming Languages \
Comm. of the ACM, 1973, V16, N1, pp. 15-21 \
摘要：描述了可以用来保护一个子程序免受另一个子程序故障影响的语言机制。考虑了产生函数的函数和各种类型标记方案。试图区分访问限制与认证。

后文“抽象类型保护的形式化”

后文“轻量级静态能力”

== 消除数组边界检查

现在我们详细描述语言保护层如何帮助确保所有数组下标操作都在数组边界之内。我们不仅确信在程序的任何一次运行中都不会发生越界访问（又称缓冲区溢出），还消除了动态的数组边界检查，从而提高了程序性能。我们来看看口号——安全而高效，现在就能做到——在现实的、有趣的程序中如何发挥作用。本节描述在有序数组中的二分搜索——著名的 Xi 和 Pfenning 的 PLDI 1998 论文中的例子。更复杂的例子出现在本页后面。本节使用 OCaml，虽然我们的二分搜索代码最初（在 2004 年）是用 Haskell 给出的。用 Scala 甚至 Java 重新实现它都很容易；更简单的版本已经用 C++ 写过（见末尾的参考文献）。

我们来考虑前面例子中 `Interv` 接口的一个扩展版本：

```ocaml
        module type Index = sig
          type index  = private int       (* i:index 蕴涵 lwb <= i <= upb *)
          type indexL = private int       (* i:indexL 蕴涵 lwb <= i *)
          type indexH = private int       (* i:indexH 蕴涵 i <= upb *)
          val lwb   : indexL
          val upb   : indexH
          val bsucc : index -> indexL
          val bpred : index -> indexH
          val bmid  : index -> index -> index
          val bcmp  : indexL -> indexH -> (index * index) option
        end
```

`Index` 接口展示了 OCaml 的另一种抽象设施：所谓的私有类型。类型为 `private int` 的值总可以强制转换为 `int`，然后当作普通整数使用。事实上，在运行时，`private int` 就是 `int`——而且优化器能看到这一点并相应地优化。另一方面，`int` #emph[不能]强制转换为 `private int`；在需要 `private int` 的地方使用 `int` 值是类型错误。创建 `private int` 值的唯一途径是使用接口的操作。

`Index` 有三个抽象类型，互不相同：例如，`bsucc lwb` 是类型错误。代码注释给出了我们想赋予这些类型的值的命题。也就是说，如果 `i` 是类型为 `index` 的值，它就是闭区间 `[lwb,upb]` 内的整数（因此类型为 `index` 的值也见证了 `lwb <= upb` 这一事实）。相比之下，`indexL` 值只有下界 `lwb`，`indexH` 值只有上界。操作 `bsucc` 意在给下标加一。它的结果可能超过 `upb`，但肯定仍在下界之上；因此结果类型是 `indexL` 而不是 `index`。操作 `pred`#footnote[译注　即接口中的 `bpred`。] 是前驱（它肯定保持上界）；`bmid` 对两个下标取平均，结果留在范围内——这反映在它的类型中。最后，`bcmp` 把一个以 `lwb` 为下界的整数 `i:indexL` 与一个以 `upb` 为上界的整数 `j:indexH` 作比较。如果 `i<=j`，那么 `i` 和 `j` 实际上都在 `[lwb,upb]` 之内；这时它们应当作为类型 `index` 的值返回。因此比较的结果不只是 `true` 或 `false`：成功的比较增进了我们对这些值的了解，相应地也让我们有权使用更精确的类型。

下面是直截了当的实现，以 `upb` 为参数，它可以是任意整数。下界假定为零。很容易看出这个实现遵守我们刚才描述的接口的不变式。

```ocaml
        module IndexF(S:sig val upb:int end) : Index = struct
          type index  = int
          type indexL = int
          type indexH = int
          let lwb : indexL = 0
          let upb : indexH = S.upb
          let bsucc : index -> indexL = Stdlib.succ
          let bpred : index -> indexH = Stdlib.pred
          let bmid  : index -> index -> index = fun x y -> x + (y - x)/2
          let[@inline] bcmp  : indexL -> indexH -> (index * index) option = fun i j ->
            if i <= j then Some (i,j) else None
        end
```

在实现内部，`index`、`indexL` 和 `indexH` 类型不再是私有的，所以我们可以创建它们的值。赋予签名 `Index` 加上了私有限定以及相应的访问限制。奇特的 `[@inline]` 是一个内联标注，类似于 C/C++ 中的 `inline` 关键字。

类型 `index` 的值是 `[lwb,upb]` 内的整数，这一不变式保证了对下标范围同为 `[lwb,upb]` 的数组的安全访问。由于安全得到了保证，运行时的边界检查就可以省去：

```ocaml
        module BArray(S: sig type el val arr : el array end) = struct
          include IndexF(struct let upb = Array.length S.arr - 1 end)
          let[@inline] bget : index -> S.el =
            fun i -> Array.unsafe_get S.arr (i :> int)
        end
```

如果 `a1` 是一个整数数组，那么 `BArray(struct type el = int let arr = a1 end)` 就是一个实现了 `Index` 接口的模块，外加一个操作：在数组 `a1` 中作下标运算的 `bget`。（操作 `(i :> int)` 是把 `index` 强制转换为 `int`，这总是可行的，在操作上是恒等的。）`IndexF` 的实例化使 `lwb` 为零，`upb` 为 `a1` 的长度减一——如果 `a1` 非空，这正是 `a1` 的下标范围，从而证明了使用 `unsafe_get` 是正当的。（如果 `a1` 是空数组，`unsafe_get` 仍然是正当的，因为 `index` 类型没有值。）

我们已经实现了可信的“安全内核”，它提供 `Index` API 外加 `bget` 方法。现在可以写二分搜索本身了。它接受比较操作 `cmp`、一个 `key` 和一个数组，如果 `key` 不出现在数组中就返回 `None`，否则返回 `Some (i,key)`，其中 `i` 是 `key` 出现处的下标。假定数组按照 `cmp` 是有序的。这个 `bsearch` 接口取自 Xi 和 Pfenning 的 PLDI 1998 论文。

```ocaml
        let bsearch (type a) : (a*a -> int) -> a -> a array -> (int * a) option =
          fun cmp key arr ->
            let module M = BArray(struct type el = a let arr = arr end) in
            let open M in
            let rec look (lo:indexL) (hi:indexH) = (* 类型标注是为了清晰 *)
             match bcmp lo hi with
             | None -> None
             | Some (lo',hi') ->  (* lo' 和 hi' 现在的类型是 index *)
                 let m = bmid lo' hi' in
                 let x = bget m in
                 let cmp_r  = cmp (key,x) in
                 if cmp_r < 0 then look lo (bpred m)
                 else if cmp_r = 0 then Some ((m :> int), x)
                 else look (bsucc m) hi
           in
           look lwb upb
```

这个实现是教科书式的，也与 Xi 和 Pfenning 的代码非常接近：只不过他们的是 Dependent ML，我们的是普通的 OCaml。关键部分是 `bcmp lo hi`，它把 `lo`（以零为下界）与 `hi`（以 `upb`，即数组中最大的下标值为上界）作比较。如果 `lo` 不超过 `hi`，那么区间 `[lo,hi]` 非空，并且包含在安全的下标范围 `[0,upb]` 之内。

`bsearch` 代码不是可信安全内核的一部分：可以说，它是“用户级”的。它是用（实例化了的）`BArray` 模块的接口写成的，并受益于该模块的不变式：保证在输入数组内安全地下标。如果用 `ocamlopt -O3` 编译 `bsearch` 代码并查看生成的汇编，我们会看到所有的数组访问和下标计算都被内联了，没有边界检查，也没有对错误函数的调用。真是安全而高效。

`bsearch` 代码有许多变体；下面的参考文献给出了几种。值得注意其中一个变化点，它与 `BArray` 模块的一个我们没有强调的特性有关。

`BArray` 保证在一个直到运行时才知道长度的数组中安全地下标。越想越觉得难以置信。类型是在程序运行之前静态检查的，怎么可能用类型来确保在直到运行时才知道的边界之内下标呢？下面的例子可以说明。在如下设置之后：

```ocaml
        let a1 = [|1;3|] and a2 = [|1;3|]
        module M1 = BArray(struct type el=int let arr=a1 end)
        module M2 = BArray(struct type el=int let arr=a2 end)
```

求值

```ocaml
        (M1.lwb :>int);;
        - : M1.indexL = 0
        M1.bget M1.lwb;;
                ^^^^^^
        Error: This expression has type M1.indexL
               but an expression was expected of type M1.index
```

给出一个类型错误。人们可能感到困惑：为什么不能用下标 0 访问数组？因为这并不总是安全的：数组可能为空。因此，在 `Index` 接口中，`M1.lwb` 的类型是 `indexL`，而不是 `bget` 所期望的 `index`。要得到值为零的 `index`，唯一的途径是把 `lwb` 与 `upb` 作比较，这相当于非空检查。类型迫使我们做这个检查：

```ocaml
        match (M1.bcmp M1.lwb M1.upb, M2.bcmp M2.lwb M2.upb) with
        (Some (l1,u1), Some (l2,u2)) -> (M1.bget l1, M2.bget l2);;
        - : int * int = (1, 1)
```

然而，求值

```ocaml
        match (M1.bcmp M1.lwb M1.upb, M2.bcmp M2.lwb M2.upb) with
        (Some (l1,u1), Some (l2,u2)) -> ((l1:>int),(l2:>int));;
        - : int * int = (0, 0)

        match (M1.bcmp M1.lwb M1.upb, M2.bcmp M2.lwb M2.upb) with
        (Some (l1,u1), Some (l2,u2)) -> M1.bget l2;;
                                                ^^
        Error: This expression has type M2.index
               but an expression was expected of type M1.index
```

又是类型错误——尽管我们已经检查了两个数组都非空，而 `l1` 确实可以在 `M1` 的数组中下标。虽然 `l1` 和 `l2` 的类型都是 `index`，都表示整数 0，但只有 `l1` 可以在 `M1` 的数组中下标。这是因为 `l1` 和 `l2` 的类型实际上是不同的：分别是 `M1.index` 和 `M2.index`。用不同的数组对 `BArray` 的每次实例化，都会创建 `index` 类型的一个新的、新鲜的“版本”——只能用于在 `BArray` 的那个实例中下标。可以说，`BArray` 的实例给它的抽象类型打上了一个独特的“烙印”，只能与同一烙印的操作一起使用。（操作的代码不必复制，因为优化器知道任何烙印的 `index` 都只是一个整数。）从技术上说，类型检查器认为 `M1.index` 和 `M2.index` 不同，是因为它们有不同的“路径”，即出处，而这很容易静态地检查。OCaml 的这一设施类似于 Scala 中的路径依赖类型。

打烙印虽然不是一种“简单类型”的设施，却并不稀奇：在任何具有存在类型（或者说“抽象包”类型）或全称类型的语言中都可以做到。OCaml 既有存在类型也有全称类型，这又给出了另外两种编写安全 `bsearch` 的方式。下面引用的代码给出了一种这样的替代做法，使用全称类型，有 OCaml 和 Haskell 两个版本。

=== 版本

当前版本为——最初的版本（Haskell）：2004 年 8 月；改进并加以讲解的 OCaml 版本：2019 年 8 月。

=== 参考文献

Hongwei Xi and Frank Pfenning: Eliminating Array Bound Checking Through Dependent Types. PLDI'98 \
这篇著名的论文引入了一个实用的依赖类型系统，作为 SML 的一种方言。我们用几种语言忠实地重新实现了该论文中的 `bsearch` 例子。

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/eliminating-array-bound-checks.ml")[`eliminating-array-bound-checks.ml`]（15K） \
本节讲解的 OCaml 代码，外加基于全称类型的较早的打烙印实现

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/eliminating-array-bound-check-literally.hs")[`eliminating-array-bound-check-literally.hs`]（8K） \
`bsearch` 的 Haskell 版本。代码用 Haskell98 写成，唯一的扩展是高秩类型。

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/eliminating-array-bound-check.lhs")[`eliminating-array-bound-check.lhs`]（9K） \
带讲解和例子的文学式 Haskell 代码 \
代码的第一个版本最初以 Eliminating Array Bound Checking through Non-dependent types 为题发表在 Haskell 邮件列表上，2004 年 8 月 5 日星期四 19:31:36 -0700。当前版本修正了 Conor T. McBride 在讨论中指出的问题。

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/bsearch-static.cc")[`bsearch-static.cc`]（2K） \
#link("https://okmij.org/ftp/Computation/lightweight-guarantees/bsearch-template.cc")[`bsearch-template.cc`]（2K） \
#link("https://okmij.org/ftp/Computation/lightweight-guarantees/bsearch-static.s")[`bsearch-static.s`]（3K） \
#link("https://okmij.org/ftp/Computation/lightweight-guarantees/bsearch-template.s")[`bsearch-template.s`]（2K） \
在边界静态已知的数组中二分搜索：C++ 代码（分别用和不用模板）以及生成的汇编代码（gcc -O2）。汇编代码表明，为确保数组访问安全所用的抽象没有运行时开销。

后文“轻量级保证与静态分析” \
在一个更简单的例子上对打烙印技术的另一种解释

== 轻量级静态能力

我们描述一种模块化的程序设计风格，它利用现代类型系统在实际系统中验证安全条件。这种风格有三个要素：(i) 一个紧凑的、针对问题领域的信任内核；(ii) 唯一的名字，即#emph[能力]，它们授予权利并证明性质，从而把信任从内核扩展到应用的其余部分；(iii) 动态值的静态（类型）代理。我们用依赖类型文献中的例子来说明我们的方法，但我们的程序是用今天的 Haskell 和 OCaml 写的，因此我们的技术与命令式代码、原生可变数组和一般递归都兼容。这种程序设计风格的三个要素分别需要 (1) 一个表达力强的核心语言，(2) 高秩多态，以及 (3) 幻影类型。

本文演示一种轻量级的#emph[静态能力]概念，它把日益富有表达力的类型系统与日益易于使用的程序验证结合起来。和许多程序员一样，我们想要保证安全条件：数组下标保持在边界之内；模运算作用于模数相同的数；文件或数据库句柄只在打开时使用；如此等等。安全条件保护数组、模数和文件之类的对象。我们的总体看法是：静态能力授权访问一个受保护的对象，同时证明某个安全条件成立。我们的贡献不是提出一种新的语言或系统，而是充实“类型就是能力，今天就是”这个口号：我们用具体而直截了当的 Haskell 和 OCaml 代码说明，一门具有足够表达力的类型系统的程序设计语言，就是一门静态能力语言。

这是与 Chung-chieh Shan 的合作研究。

=== 参考文献

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/lightweight-static-capabilities.pdf")[`lightweight-static-capabilities.pdf`]（334K） \
发表于 Electr. Notes Theor. Comput. Sci, 174(7), pp. 79-104, 2007 的论文

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/lightweight-guarantees-u07-poster.pdf")[`lightweight-guarantees-u07-poster.pdf`]（81K） \
在 2007 年 USENIX 年度技术会议海报环节展示的海报“Lightweight Static Guarantees”。2007 年 6 月 20 日，加州圣克拉拉

#link("https://okmij.org/ftp/Haskell/number-parameterized-types.html#ls-resources")[Lightweight static resources,] for safe embedded and systems programming（已收入本文集的《以数为参数的类型》） \
这篇后续论文描述了进一步的应用，用于安全的嵌入式和系统编程，确保访问原始内存区域时的正确对齐等性质。论文还引入了 kind 层面的静态能力，以强制类型层面编程的不变式。

== 抽象类型保护的形式化

我们怎样才能证明保护层确实强制了不变式，并把局部确立的性质扩展到整个程序呢？

“轻量级静态能力”论文（与 Chung-chieh Shan 的合作研究）引入了一个带依赖类型风味的所谓“严格”类型系统。安全不变式之所以得到强制和传播，是因为它们是类型的一部分。论文接着把严格系统放宽为带类型抽象（高秩类型）的 Hindley–Milner 系统，并演示了安全不变式如何仍然得到保持。

#link("https://okmij.org/ftp/formalizations/safety.elf")[`safety.elf`]（17K） \
Twelf 代码：针对以 System F 为基础、加上表和非空表的语言，证明其“严格”类型系统的可靠性。进展性定理保证良类型的程序不会试图取空表的头部或尾部。

#link("https://okmij.org/ftp/formalizations/safety-array.elf")[`safety-array.elf`]（32K） \
Twelf 代码：所针对的语言由 System F 加上“数组”构成，数组的类型反映其大小；代码验证了该语言“严格”类型系统可靠性的手工证明。进展性定理陈述了安全性质：在良类型的程序中，数组访问总在边界之内。

== 在多个数组中消除数组边界检查

这条消息给出了另一个非平凡的例子，说明如何在当今的函数式语言中编写带有非平凡静态保证的代码。这个例子涉及原生 Haskell 数组、下标计算和一般递归。所有的数组下标操作都静态地保证是安全的——因此我们可以安全地使用高效的 `unsafeAt` 原语。此外，主循环中的静态保证没有给我们带来任何运行时开销。这个例子只使用 Haskell98 加高秩类型。没有引入新的类型类。安全性基于：Haskell 类型系统、量化的类型变量，以及一个紧凑的通用可信内核。感谢 Daniel Yokomizo 提出这个挑战。

我们的例子是在多个#emph[大小各异的]数组上折叠。这就像在一个数组上折叠——推广到任意多个数组，它们的下标范围不必相同（也不必重叠）。在一个真正的依赖类型系统中对这个例子定型，大概会相当有挑战性。

我们的目标是实现一个函数

```haskell
        marray_fold :: (Ix i, Integral i) =>
                 (seed -> [e] -> seed) -> seed -> [Array i e] -> seed
```

它的第三个参数是数组的表；这些数组的元素类型和下标类型都相同；实际的大小（即下界和上界）可以不同。表中的某些数组甚至可以为空（下界高于上界）。函数 `marray_fold` 像左折叠一样，把它的左参数应用于从相应数组中取出的值。由于数组可以有不同的大小和边界，`marray_fold` 在参数数组下标范围的交集上运算。

例如：

```haskell
        dot a1 a2 = marray_fold (\seed l -> product l + seed) 0 [a1,a2]
```

计算两个数组的点积。

=== 版本

当前版本为 2006 年 2 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/eliminating-mult-array-bound-check.lhs")[`eliminating-mult-array-bound-check.lhs`]（13K） \
文学式 Haskell98 加高阶类型 \
代码以 Eliminating Multiple-Array Bound Checking through Non-dependent types 为题发表在 Haskell 邮件列表上，2006 年 2 月 10 日星期五 22:05:04 -0800 (PST)

== 带安全数组访问的 Knuth–Morris–Pratt 字符串搜索

Xi 和 Pfenning 的 PLDI'98 论文中最大的例子是 Knuth–Morris–Pratt（KMP）字符串搜索。它是一个命令式算法，有复杂的控制流、可变数组，以及在模式串中的间接下标。它还故意使用一个越界的下标值（-1）作为间接下标中的特殊标志。目标是静态地保证所有数组和字符串访问操作的安全，从而消除运行时的数组边界检查，同时不给算法的主循环引入其他开销。

我们用 Haskell 和 OCaml 重新实现了 Xi 的 KMP 代码，保持了同样的安全保证和效率。

=== 版本

当前版本为 2006 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/KMP-DML.ml")[`KMP-DML.ml`]（4K） \
Dependent ML 写的 KMP 代码，由 Hongwei Xi 编写，发表于 Xi 和 Pfenning 的 PLDI'98 论文

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/KMP-deptype.hs")[`KMP-deptype.hs`]（14K） \
完整的 Haskell 代码：Haskell98 加高秩类型

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/KMP.ml")[`KMP.ml`]（11K） \
相应的 OCaml 代码

== 验证的问题

轻量级方法依赖于一个可信内核。怎样确保可信的库值得我们信任？对任何其他依赖类型系统也存在同样的问题：我们怎样确保我们的预言机是正确的，定型规则是正确的，最主要的是，这些规则在#emph[编译器]中的实现是正确的？

我曾听到有人向 J. Strother Moore 和 J. Harrison 提出类似的问题。J. Strother Moore 说，ACL2 的大部分是通过自举，由 ACL2 自己证明过的引理和策略构建起来的。不过，ACL2 的核心只能靠信任。ACL2 已经使用了相当长的时间，因此人们对它的可靠性有信心。NSA 和 NIST 认为这个论证有说服力，在给某些产品授予橙皮书 A1 和 IFIPS 140-1 评级——最高的安全评级——时，接受了 ACL2 的证明作为高度保证的证据。

一般来说，验证是一个相当复杂的问题，远远超出了单纯检查形式命题的推导：见下面的参考文献。即使在数学中，什么才算数学证明、其中涉及多少信任（包括个人信任），也根本没有定论。

=== 参考文献

Randy Pollack: How to believe a machine-checked proof

Toby Murray, P.C. van Oorschot. BP: Formal Proofs, the Fine Print and Side Effects \
获 IEEE SecDev 2018“最佳论文”奖 \
“我们考虑关于软件系统的证明给最终用户带来什么价值（例如就净保证收益而言），又要付出什么副作用方面的代价（比如为便于证明而对软件作的修改，以及要让这些证明在运行中保持有效、因相关假设而对软件施加的部署限制）。”简而言之，这是一篇关于如何相信一个形式（安全）证明、它实际上提供了什么价值的论文。

Arthur Jaffe, Frank Quinn: “Theoretical mathematics”: Toward a cultural synthesis of mathematics and theoretical physics \
Bull.Am.Math.Soc. 29 (1993) 1-13 #link("http://arxiv.org/abs/math.HO/9307227")

William P. Thurston: On Proof And Progress In Mathematics \
Bull.Am.Math.Soc. 30 (1994) 167-177 #link("http://arxiv.org/abs/math.HO/9404236")

Michael Atiyah, Armand Borel, G. J. Chaitin, Daniel Friedan, James Glimm, Jeremy J. Gray, Morris W. Hirsch, Saunder MacLane, Benoit B. Mandelbrot, David Ruelle, Albert Schwarz, Karen Uhlenbeck, René Thom, Edward Witten, Christopher Zeeman: Responses to “Theoretical Mathematics: Toward a cultural synthesis of mathematics and theoretical physics”, by A. Jaffe and F. Quinn \
Bull.Am.Math.Soc. 30 (1994) 178-207. #link("http://arxiv.org/abs/math.HO/9404229")

Arthur Jaffe, Frank Quinn: Response To Comments On “Theoretical Mathematics” \
Bull.Am.Math.Soc. 30 (1994) 208-211. #link("http://arxiv.org/abs/math/9404231")

== 轻量级保证与静态分析

2004 年 8 月，安全而高效的二分搜索代码首次发表在 Haskell 邮件列表上时，引发了一场热烈的讨论。特别是，Bjoern Lisper 问到它与命令式语言中早已为人所知的经典范围分析的关系。

首先，在“理解已经写好的程序”与“只写有意义的程序”这一分野中，范围分析和其他静态验证一样，属于前一类——而类型、模型驱动开发、精化以及轻量级保证属于后一类。

更主要的是，轻量级保证，即语言保护层，让我们能在程序本身中实现经典的范围分析——并确信其结果。相比之下，编译器中的分析不容易看到或控制，其结果也常常难以察觉和解释。

我们举一个例子：找出数组中第一个满足给定谓词的元素，返回它的下标。

```ocaml
        let findarr : type a. (a -> bool) -> a array -> int option = fun p arr ->
          let n = Array.length arr in
          let rec loop i =
            if i < n then
              if p (arr.(i)) then Some i
              else loop (succ i)
            else None
          in loop 0
```

经典的范围分析会看到 `i` 从 `arr` 的下界即零开始，此后递增。分析看到测试 `i<n`，便推断出在该测试的 then 分支中 `i` 不超过数组的上界。因此，下标操作 `arr.(i)` 是安全的，运行时的范围检查可以省去。

在轻量级保证的框架中，代码如下（完整代码见下面的参考文献）：

```ocaml
        let findarr' : type a. (a -> bool) -> a array -> int option = fun p arr ->
          let module M = LenF(struct type el=a let arr=arr end) in
          let open M in
          let rec loop i =
            match cmp i length with
            | Some i' -> if p (get M.arr i') then Some (i' :> int)
              else loop (Nat.succ i)
            | _       -> None
          in loop Nat.zero
```

程序员给了数组、数组长度和 `i` 更精确的类型：`M.arr` 的类型是 `a array M.len`，`length` 的类型是 `int M.len`，而 `i:nat`。这里 `M.len` 是一个“标注”（在运行时被擦除），表示对象的长度为 `len`。我们应当强调，`i` 与数组长度的比较不再只返回一个布尔值。`cmp` 的类型是

```ocaml
        nat -> int M.len -> (nat M.len) option
```

如果比较 `cmp i length` 成功，结果就是带 `M.len` 标注的 `i`，它在数组 `M.arr` 的边界之内。可以说，成功的比较“改进了 `i` 的类型”，使它更精确。这样，范围检查器中隐含的逻辑蕴涵，在这里明确地交给了类型检查器。

Bjoern Lisper 接着写道：“像范围分析这样的程序分析当然不是精确的：它有时必须作出安全的近似，有时会说一个数组下标可能越界，而实际上并不会。在你的框架中，这似乎对应于你必须验证关于下标表达式的命题这一事实。”

确实如此，正如范围分析必须验证分析的规则一样。区别在于，常规的范围分析器是编译器的一部分，通常（对普通程序员）是不可见的。而这里，分析器是库的一部分。

在我们的框架中也可能需要近似。假设在原来的 `findarr` 代码中，这一行

```ocaml
        if p (arr.(i)) then Some i ...
```

被换成了

```ocaml
        let j = very_complex_function i in
        if p (arr.(j)) then Some j ...
```

虽然分析可能知道 `i` 在数组边界之内，但要确定 `j` 是否也在其中可能非常困难。经典的分析可能会放弃，插入一个运行时检查（而且往往不给出任何提示）。在我们的框架中，我们必须

```ocaml
        let j = very_complex_function (i':>int) in
        match range_check j with
        | Some j' -> if p (arr.(j')) then Some (j':>int) ...
        | None -> on_out_of_range
```

也就是说，我们有意忘掉 `i'` 更精确的类型，做复杂的下标变换，然后通过一次运行时见证来恢复精确的类型。现在我们必须处理 `very_complex_function (i':>int)` 的结果超出范围的情况。如果我们以某种方式知道 `very_complex_function` 会把结果保持在范围之内，但没有时间去验证或证明它，可以把 `on_out_of_range` 换成 `assert false`。无论如何，放弃精确分析这件事一目了然，不得不插入的动态检查也是如此。

顺带一提，如果我们能证明 `very_complex_function` 使下标保持在范围之内，就可以给这个函数一个更精确的类型：`nat M.len -> nat M.len`，并在经过适当的严格验证之后，把它放进可信内核。

=== 参考文献

#link("https://okmij.org/ftp/Computation/lightweight-guarantees/range-check-expl.ml")[`range-check-expl.ml`]（3K） \
这个例子的完整 OCaml 代码

Haskell 邮件列表上的讨论 Re: [Haskell] Eliminating Array Bound Checking through Non-dependent types，2004 年 8 月 4–8 日

== 轻量级保证与依赖类型

我们已经看到，类型抽象让我们能给抽象类型的值赋予一个不变式（一个命题）——例如，该类型的所有值都表示某个范围内的整数。这与依赖类型有明显的相似之处。

依赖类型直接（用逻辑的语言）表达关于该类型的值的命题，而抽象类型只是#emph[指向]这个命题。这种区别类似于金币与纸币的区别。金币的价值在于它所含的黄金。根据黄金的重量和纯度，比较和兑换不同铸造的金币相对容易。纸币只是指向价值，需要可信的机构（国家、银行）才能运作。比较不同发行者的纸币并非易事。然而，我们从历史中知道，基于纸币的经济是可行的。

在 2004 年 8 月首次介绍轻量级保证方法之后的讨论中，Conor McBride 对这种方法及其与真正依赖类型的关系作了出色的总结：“抽象的 `brand` 只是有界区间的一个类型层面代理，操作库提供了在下标上遵守区间的操作。在 Haskell 中这是一个非常巧妙的解决方案，但它多绕了一个弯；有了依赖类型就不必如此，可以直接谈论区间。库的编写者会开发并验证同样方便的、用于处理区间和下标的操作；证明会是可以在类型论中独立重新检查的项。”

=== 参考文献

与 Conor McBride 的广泛讨论，他给出了许多关于依赖类型程序设计的洞见和解释。Haskell 邮件列表，2004 年 8 月 6–9 日。讨论主题：Re: Eliminating Array Bound Checking through Non-dependent types

== 权利放大

前面多次提到的能力，是授权访问某种资源或服务的令牌——就像火车票，它给人登上火车的权利。能力起源于安全操作系统；其历史见下面引用的 ode-capabilities 一文。继续车票的类比，要登上飞机，我们还需要护照。护照也是一种授权令牌，例如给予我们入境并居留在该国的权利。它本身并不给予登机的权利——机票本身也不给。我们需要这两个令牌，而且它们必须匹配（名字相同）。匹配的护照和机票组合所授予的权利，多于这两个令牌各自权利之和。这就是权利放大。

我们在前面“消除数组边界检查”的例子中已经遇到过权利放大：要访问一个数组值，我们必须同时持有打了烙印的数组和打了同一“烙印”的下标，烙印代表数组边界。

本节描述权利放大的另一个经典例子：ode-capabilities 中的“简单货币”。“函数 makeMint 制造铸币厂。每个铸币厂定义一种单独的货币，不能与其他货币直接兑换——当然，兑换商可以把一种换成另一种，提供间接的可兑换性。铸币厂可以制造装有其货币新单位的钱包，从而使该货币膨胀。钱包可以报告其余额，并制造［‘长出’］一个同一货币的新的空钱包。给定两个同一货币的钱包，可以把钱从一个存入另一个。”因此，钱包本身只支持报告余额和长出新钱包。只有在持有两个同一货币的钱包时，另一个操作才成为可能：存款。那篇文章说：“这是一个绝妙的小例子，说明了能力能以多么直接、多么简单的方式表达这样的安排：相互猜疑的各方可以在其中安全地合作。”这个例子还演示了用局部推理来验证全局安全性质：谁也不能重复花费或偷钱。

ode-capabilities 一文用“面向能力的”语言 E 实现简单货币，使用 E 作为原语提供的所谓“封印器-解封器对”。我们用普通的 OCaml 重新实现这个例子，不用任何特殊原语。我们还提供了兑换商，原来的例子中只是一笔带过。OCaml 实现保持了关于货币的同样的安全保证，并且能通过静态的局部推理来确认这些保证。

开始之前，我们先为货币余额定义一个专门的类型 `Balance.t`，它在构造上就确保是非负的。

```ocaml
        module Balance : sig
          type t = private int                  (* 在运行时与 int 完全相同 *)
          val zero   : t
          val (+)    : t -> t -> t              (* 没有运行时检查或开销 *)
          val of_int : int -> t option          (* 运行时的正性检查 *)
          val (-)    : t -> t -> t option
         end = struct
          type t = int
          let zero   = 0
          let (+)    = Stdlib.(+)               (* 没有运行时检查或开销 *)
          let of_int : int -> t option =
            fun x -> if x >= 0 then Some x else None
          let (-)    : t -> t -> t option =
            fun x y -> if x >= y then Some (x-y) else None
        end
```

这个模块与前面“消除数组边界检查”中的 `Index` 几乎相同，更多的解释见那一节。

简单货币的接口由下面的签名描述。

```ocaml
        module type simple_money = sig
          type 'currency mint

          (* 铸币厂的异质相等 *)
          val mint_eq : 'c1 mint -> 'c2 mint -> ('c1,'c2) eq option

          type mint_holder = Mint : 'currency mint -> mint_holder (* 存在类型 *)

          val make_mint : string -> mint_holder
          val name : _ mint -> string

          type 'currency purse
          val make_purse : 'currency mint -> Balance.t -> 'currency purse
          val string_of_purse : _ purse -> string (* 用于说明/调试 *)
          val balance : _ purse -> Balance.t
          val sprout  : 'currency purse -> 'currency purse
          val deposit : Balance.t ->
            from:'currency purse ->
            into:'currency purse -> unit   (* 也可能抛出异常 *)

              (* 检查两个钱包的货币是否相同 *)
          val purse_eq : 'c1 purse -> 'c2 purse -> ('c1,'c2) eq option
        end
```

我们看到了已经介绍过的制造和查询铸币厂与钱包以及执行存款的操作。操作 `name` 和 `string_of_purse` 是为了展示而加的。铸币厂和钱包的异质相等比较，等讲到兑换商时再解释。

签名本身已经带来了一些静态保证。首先，类型 `mint` 和 `purse` 是抽象的。因此，创建铸币厂和钱包的唯一途径是使用接口的操作。这些类型以 `currency` 的类型为参数，所以铸币厂只能使它自己的货币膨胀（即为其制造钱包）：见 `make_purse` 的类型。铸币厂只能通过调用 `make_mint` 然后“打开”返回的存在类型来创建——这会给出一个 `currency mint` 值，其中新鲜的类型 `currency` 不同于任何其他类型。因此，类型中 `'currency` 参数相同的两个钱包必定是“兄弟”：最终必定来自同一个铸币厂。存款只能在兄弟钱包之间进行：见 `deposit` 的类型。这样，我们通过所谓的“兄弟通信”实现了权利放大。这种通信完全由类型强制：没有运行时开销。

我们已经可以写出 ode-capabilities 中的主要例子了，即 Alice 付给 Bob 10 枚硬币：“首先，扮演 Alice，我们从主钱包长出一个新钱包，然后转 10 枚硬币进去。然后，我们向 Bob 发送一个……请求，附上装有 10 枚硬币的钱包作为付款”：

```ocaml
        let play_alice alice_purse bob =
          let paymentForBob = sprout alice_purse in
          deposit tencoins ~from:alice_purse ~into:paymentForBob;
          bob paymentForBob;
          Printf.printf "Alice: paid bob; the balance %s\n" (string_of_purse alice_purse)

            val play_alice : 'a purse -> ('a purse -> 'b) -> unit = <fun>
```

“扮演 Bob，把付款存入 Bob 的钱包”：

```ocaml
        let play_bob bob_purse payment_recd =
          deposit tencoins ~into:bob_purse ~from:payment_recd;
          Printf.printf "Bob: got paid; %s\n" (string_of_purse bob_purse)

            val play_bob : 'a purse -> 'a purse -> unit = <fun>
```

这个例子的要点是向 Bob 保证：如果 `deposit` 成功了，那么 10 枚硬币确实从 Alice 的付款转入了他的钱包——即使 Bob 看不到 Alice 究竟是怎样制作 `payment_rcd` 钱包的。如果它是“假的”呢？有什么能阻止 Alice 重复花费？Bob 通过检查签名 `simple_money` 及其实现（接下来给出）获得这些保证。Bob 不需要看 Alice 的代码。

为了完整起见，下面是运行这个例子的方式：为 Alice 和 Bob 铸造主钱包，让他们进行交易：

```ocaml
        let _ =
          let Mint carol_mint = make_mint "Carol" in
          let aliceMainPurse = make_purse carol_mint (bal 1000) in
          let bobMainPurse   = make_purse carol_mint Balance.zero in

          Printf.printf "Alice's purse: %s\n" (string_of_purse aliceMainPurse);
          Printf.printf "Bob's purse: %s\n" (string_of_purse bobMainPurse);

          let alice = play_alice aliceMainPurse in
          let bob = play_bob bobMainPurse in
          alice bob
```

下面是 `simple_money` 的一个实现（有删节；所有细节见完整代码）：

```ocaml
        module Money : simple_money = struct
          module type mint = sig
            type curr
            val name : string
            (* ……略 *)
          end
          type 'currency mint = (module mint with type curr = 'currency)

          type mint_holder = Mint : 'currency mint -> mint_holder (* 存在类型 *)

          let make_mint : string -> mint_holder = fun name ->
            let module NewMint = struct
              type curr                         (* 新鲜的类型 *)
              let name = name
              (* ……略 *)
            end
            in Mint (module NewMint)

          type 'currency purse = {mint: 'currency mint; bal: Balance.t ref}

          let make_purse : 'currency mint -> Balance.t -> 'currency purse =
            fun mint b -> let bal = ref b in {bal;mint}

          let balance : _ purse -> Balance.t = fun {bal} -> !bal
          let sprout  : 'currency purse -> 'currency purse = fun {mint} -> make_purse mint Balance.zero

              (* 也可能抛出异常 *)
          let deposit : Balance.t -> from:'currency purse -> into:'currency purse -> unit =
            fun b ~from ~into ->
              let rem = Balance.(!(from.bal) - b) |> Option.get in
              from.bal := rem;
              into.bal := Balance.(!(into.bal) + b)
        end
```

它具有与原例中的 E 代码相同的安全性质：

+ 只有持有某种货币的铸币厂的人，才能破坏该货币的守恒（即创建该货币的新的非空钱包）。
+ 铸币厂只能使它自己的货币膨胀。
+ 谁也不能影响不归自己所有的钱包的余额。
+ 持有两个同一货币的钱包，就可以在它们之间转钱。
+ 余额总是非负整数。
+ 一次报告成功的存款，可信程度与人们对所存入的钱包的信任程度相同。

在查看签名 `simple_money` 时，我们已经验证了第 2 条和第 4 条。第 5 条由 `Balance` 模块保证。要看出性质 1 成立，我们检查所有触及钱包的 `bal` 字段的操作。除了 `make_purse`，所有这样的操作都保持货币守恒。此外，字段 `bal` 也没有与任何全局引用形成别名。事实上，根本没有全局参数。没有别名也保证了性质 3：如果没有对某个钱包的引用，就不可能影响该钱包的 `bal`。对于第 6 条，我们检查 `deposit` 的实现。

我们回到主要的问题：向 Bob 保证 Alice 付款的钱包不是假的，即使他无从知道 Alice 是怎样制作它的。Bob 怎样才能确信，如果 `deposit` 成功了，10 枚硬币就转入了他的钱包，而 Alice 不能再花这些钱？在原来的 E 代码中，答案依赖于检查封印器/解封器对的实现，并根据这种对的性质进行推理。在我们的情形中，推理很简单：钱包的 `bal` 字段没有暴露（`purse` 是 `simple_money` 签名中的抽象类型）。它也没有别名，这一点看一看返回钱包的两个函数就清楚了。因此，钱包不能伪造，它们的实现的不变式（每当一个钱包的余额减少，另一个钱包就入账）在全局成立。

有人可能会说，用类型来强制兄弟通信太死板了。我们再看一下推断出的类型 `play_bob : 'a purse -> 'a purse -> unit`。试图给 Bob 一个无法确定与 Bob 主钱包货币相同的钱包，会引发类型错误。这往往是所希望的结果。然而，也可能出现这样的情况：付款钱包是从另一台主机收到的，或者从文件中读取的，它的货币无法静态地知道。而且，Bob 可能愿意接受几种货币的付款。

我们的 `simple_money` 接口和 OCaml 确实允许这种“动态”的货币处理。这种处理用到某种形式的密封，也确实要做一次运行时检查——如果货币的类型不是静态已知的、可能变化，这个检查就必不可少。作为说明，我们实现一个兑换商，ode-capabilities 中顺带提到过它。

首先我们引入

```ocaml
        type sealed_purse = Sealed : 'currency Money.purse -> sealed_purse
```

它把货币类型藏在一个存在类型中。于是可以给兑换商这样的类型

```ocaml
        type money_changer = sealed_purse -> sealed_purse -> unit
```

因此兑换商接受两个任意货币的钱包，试图按某个汇率把前者的钱全部转入后者。看一下 `simple_money` 接口，人们可能会认为这样的操作是不可能的。然而，如果有适当货币的储备——一家银行——货币兑换是可以做到的。所附的代码在 `Money` 模块之外实现了它，因此保持了 `Money` 的所有安全不变式。关键操作是钱包的异质相等

```ocaml
        type ('a,'b) eq = Refl : ('a,'a) eq     (* 相等类型 *)
        val purse_eq : 'c1 purse -> 'c2 purse -> ('c1,'c2) eq option
```

它比较两个货币可能不同的钱包（实际上是比较它们的铸币厂），看看货币是否实际上相同。如果相同，这个操作就返回相等的证据。因此，如果我们有两个密封的钱包 `sealed1` 和 `sealed2`，就可以写

```ocaml
        match (sealed1,sealed2) with
        (Sealed s1,Sealed s2) -> match purse_eq s1 s2 with
          | Some Refl -> deposit (bal 10) s1 s2
          | None      -> (* s1 与 s2 的货币不同 *)
```

在 match 语句的 `Some Refl` 分支中，钱包 `s1` 和 `s2` 可以被当作具有相同的 `currency` 类型。因此可以在它们之间存钱。

简单货币的例子最早于 2006 年用轻量级静态能力实现（没有兑换商），作为对 Mark S. Miller 提出的一个挑战的回答。感谢他提出挑战并给予富有洞见的解释。

=== 参考文献

#link("http://www.erights.org/elib/capability/ode/ode-capabilities.html") \
用 E 语言在简单货币例子上讲解权利放大

#link("https://okmij.org/ftp/Computation/mint.ml")[`mint.ml`]（17K） \
用普通的 OCaml 重新实现这个例子和兑换商，带有许多注释、讲解和测试

== 结论

我们演示了一种在不牺牲效率的前提下确保安全的程序设计风格。关键思想是语言保护层（具体说是类型抽象），它让我们能限制对数据上某些操作的访问。保持所需不变式的操作可以“公开”访问；其他可能破坏不变式的操作只能在一个（通常很小的）“可信内核”中调用，在那里不变式通过仔细的代码审查或某种形式化的方式得到保证。总而言之，由#emph[局部]推理确立的不变式在#emph[全局]得到保持。全局有效的不变式（如有序性、范围限制等）进而保证程序的安全执行，让我们能省去运行时安全检查。

#emph[安全而高效]现在就可以付诸实践。事实上，主要的思想早在 1970 年代中期就由 Milner 和 Morris 提出，并且当时就已证明是可行的。我本人一直在成功地使用它，无论是在生产中还是在回答挑战时。欢迎更多的挑战和建议。
