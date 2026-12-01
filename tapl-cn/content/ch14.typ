= 第 14 章　异常 <tapl-14>

第 13 章展示了如何在纯简单类型 λ 演算的简单操作语义中加入可变引用，并考察了这一扩展对定型规则与类型安全证明的影响。本章探讨对原有计算模型的另一项扩展，即抛出和处理异常。#footnote[本章的各个系统以简单类型 λ 演算（图 9-1）为基础，增加抛出与处理异常的若干原语（图 14-1、图 14-2）。第一项扩展的 OCaml 实现是 `fullerror`。携带值的异常语言（图 14-3）未提供实现。]

在实际编程中，函数常常需要通知调用者，自己由于某种缘故无法完成任务。譬如，某次计算要除以零或会引起算术溢出，字典里没有要查的键，数组下标越界，找不到或无法打开文件，或是出了更严重的事，比如系统内存耗尽、用户终止了进程，等等。

正如 §11.10 所见，有些异常情况可以让函数返回变体（或选项）来报告。然而，如果这些情况确实十分罕见，我们未必希望迫使函数的每个调用者都去应付其发生的可能性。我们或许更愿意让异常情况将控制直接转移到程序较高层定义的某个异常处理器，或者干脆中止程序（如果异常条件极其罕见，或者反正调用者也无力恢复）。我们先讨论异常中止整个程序的情形（§14.1），再增加捕获异常并从中恢复的机制（§14.2），最后细化这两种机制，使抛出异常之处可以向处理器传递程序员指定的附加数据（§14.3）。

== 14.1　抛出异常 <tapl-14-1>

首先，为简单类型 λ 演算增加一种最简单的异常报告机制。求值一旦遇到 `error`，就中止整个程序。所需扩展详见图 14-1。

*图 14-1　错误*　对 $lambda_(arrow)$（图 9-1）的扩展。

*新增语法形式*　$t ::= dots bar.v "error"$（运行时错误）

*新增求值规则*　$t arrow.long t'$
$ "error" space t_2 arrow.long "error" quad ("E-AppErr1") $
$ v_1 space "error" arrow.long "error" quad ("E-AppErr2") $

*新增定型规则*　$Gamma tack.r t : T$
$ Gamma tack.r "error" : T quad ("T-Error") $

编写 `error` 规则时，主要的设计抉择是如何在操作语义中刻画“异常终止”。我们采取一个简单的办法，让 `error` 本身成为中止程序的结果。规则 E-AppErr1 和 E-AppErr2 即表达这一行为。E-AppErr1 说，把应用的左边归约到值的过程中一旦遇到项 `error`，就立即以 `error` 为整个应用的结果。类似地，E-AppErr2 说，把应用的参数归约到值的过程中若遇到错误，也应放弃该应用，立即得出 `error`。

注意，`error` 只出现在项的语法中，值的语法中没有它。因此 E-AppAbs 与 E-AppErr2 不可能同时适用于同一项。也就是说，求值

```
(λx:Nat.0) error
```

时，是执行应用（结果为 0）还是中止，并无歧义，唯一可能的是中止。类似地，在 E-AppErr2 中用了元变量 $v_1$（而非可遍历任意项的 $t_1$），这就迫使求值器等应用的左侧归约到值之后才能中止，即使右侧已经是 `error` 也是如此。因此下面这样的项会发散。

```
(fix (λx:Nat.x)) error
```

这些条件保证求值关系仍然是确定的。

定型规则 T-Error 也很有意思。因为可能想在任何上下文中抛出异常，我们允许项 `error` 具有任何类型。在

```
(λx:Bool.x) error;
```

中，它具有类型 `Bool`。在

```
(λx:Bool.x) (error true);
```

中，它具有类型 `Bool→Bool`。

`error` 的类型如此灵活，会给类型检查算法的实现带来一些困难，因为“语言中每个可定型项都具有唯一类型”这一性质（定理 9.3.3）已被打破。有多种方法可以解决这个问题。在带子类型的语言中，可以给 `error` 指派最小类型 `Bot`（见 §15.4），该类型能按需提升到任何其他类型。在带参数多态的语言中（见第 23 章），可以给 `error` 多态类型 $forall X . X$，它可以实例化为任何其他类型。这两个技巧都可以用一个类型紧凑地表示 `error` 的无穷多个可能类型。

*14.1.1　习题［★］*　如果要求程序员每次使用 `error` 都标明希望它具有的类型，岂不更简单？

带异常语言的类型保持性质一如既往。若一个项具有类型 $T$，将它求值一步，结果仍有类型 $T$。进展性却须稍加调整。原来的表述说，良类型程序必须求值到一个值（或者发散）。如今我们引入了一个并非值的正规形 `error`，而它完全可能是对良类型程序求值的结果。我们需要重新表述进展性，以涵盖这一情况。

*14.1.2　定理［进展性］*　设 $t$ 是一个闭的、良类型的正规形。则 $t$ 或者是值，或者 $t = "error"$。

== 14.2　处理异常 <tapl-14-2>

可以将 `error` 的求值规则理解为“栈展开”（unwinding the call stack），即逐层退出尚未完成的函数调用，使错误一直传播到最顶层。支持异常的语言在实现中正是这样做的。每个进行中的函数调用在栈上占一个活动记录。抛出异常时，这些记录依次出栈，直至栈空。

在大多数支持异常的语言中，还可以在调用栈上安装异常处理器。抛出异常时，活动记录依次出栈，直到遇到异常处理器，随后转而对该处理器求值。也就是说，异常起到非局部控制转移的作用，转移目标是最近一次安装的异常处理器，即调用栈上最近的那个处理器。

*图 14-2　错误处理*　对带错误的 $lambda_(arrow)$（图 14-1）的扩展。

*新增语法形式*　$t ::= dots bar.v "try" space t space "with" space t$（捕获错误）

*新增求值规则*　$t arrow.long t'$
$ "try" space v_1 space "with" space t_2 arrow.long v_1 quad ("E-TryV") $
$ "try" space "error" space "with" space t_2 arrow.long t_2 quad ("E-TryError") $
$ frac(t_1 arrow.long t'_1, "try" space t_1 space "with" space t_2 arrow.long "try" space t'_1 space "with" space t_2) quad ("E-Try") $

*新增定型规则*　$Gamma tack.r t : T$
$ frac(Gamma tack.r t_1 : T quad Gamma tack.r t_2 : T, Gamma tack.r "try" space t_1 space "with" space t_2 : T) quad ("T-Try") $

图 14-2 汇总的异常处理器形式与 ML 和 Java 都很相近。表达式 `try t₁ with t₂` 意为“返回 $t_1$ 的求值结果，除非它中止，此时转而求值处理器 $t_2$”。规则 E-TryV 说，一旦 $t_1$ 已归约到值 $v_1$，就可以丢弃 `try`，因为我们已经知道用不着它了。E-TryError 则说，若 $t_1$ 的求值结果是 `error`，就把整个 `try` 表达式替换为 $t_2$，继续求值。E-Try 告诉我们，在 $t_1$ 尚未归约到值或 `error` 时，只须继续对它求值，不去碰 $t_2$。

`try` 的定型规则直接来自它的操作语义。整个 `try` 的结果可能来自主体 $t_1$，也可能来自处理器 $t_2$。只要让这两者具有相同的类型 $T$，就可取 $T$ 为 `try` 的类型。

与上一节相比，类型安全性质及其证明基本不变。

== 14.3　携带值的异常 <tapl-14-3>

§14.1 和 §14.2 引入的机制允许函数通知调用者“发生了意料之外的事”。通常我们还希望送回一些信息，具体说明发生了哪件事，因为处理器要采取的行动，无论是恢复并重试，还是向用户报告可理解的错误信息，都可能依赖于这些信息。

图 14-3 展示如何扩充基本的异常处理构造，使每个异常都能携带一个值。这个值的类型记为 $T_"exn"$。暂时不限定该类型的确切形式，下文将讨论几种选择。

*图 14-3　携带值的异常*　对 $lambda_(arrow)$（图 9-1）的扩展。

*新增语法形式*　$t ::= dots bar.v "raise" space t bar.v "try" space t space "with" space t$（抛出异常，处理异常）

*新增求值规则*　$t arrow.long t'$
$ ("raise" space v_11) space t_2 arrow.long "raise" space v_11 quad ("E-AppRaise1") $
$ v_1 space ("raise" space v_21) arrow.long "raise" space v_21 quad ("E-AppRaise2") $
$ frac(t_1 arrow.long t'_1, "raise" space t_1 arrow.long "raise" space t'_1) quad ("E-Raise") $
$ "raise" space ("raise" space v_11) arrow.long "raise" space v_11 quad ("E-RaiseRaise") $
$ "try" space v_1 space "with" space t_2 arrow.long v_1 quad ("E-TryV") $
$ "try" space "raise" space v_11 space "with" space t_2 arrow.long t_2 space v_11 quad ("E-TryRaise") $
$ frac(t_1 arrow.long t'_1, "try" space t_1 space "with" space t_2 arrow.long "try" space t'_1 space "with" space t_2) quad ("E-Try") $

*新增定型规则*　$Gamma tack.r t : T$
$ frac(Gamma tack.r t_1 : T_"exn", Gamma tack.r "raise" space t_1 : T) quad ("T-Exn") $
$ frac(Gamma tack.r t_1 : T quad Gamma tack.r t_2 : T_"exn" arrow T, Gamma tack.r "try" space t_1 space "with" space t_2 : T) quad ("T-Try") $

原子项 `error` 被项构造子 `raise t` 取代，其中 $t$ 是要传给异常处理器的附加信息。`try` 的语法维持原样，而 `try t₁ with t₂` 中的处理器 $t_2$ 现在被解释为以附加信息为参数的函数。E-TryRaise 正是实现这一行为的求值规则。它从主体 $t_1$ 的 `raise` 中取出附加信息，传给处理器 $t_2$。E-AppRaise1 和 E-AppRaise2 让异常穿过应用向外传播，与图 14-1 的 E-AppErr1 和 E-AppErr2 类似。不过，只有附加信息已经是值的异常才允许通过这两条规则传播。若求值 `raise` 时其附加信息本身还需进一步求值，这两条规则便不适用，迫使我们先用 E-Raise 求值附加信息。若对异常所携带的项求值时又抛出一个异常，E-RaiseRaise 就让内层异常继续向外传播。E-TryV 告诉我们，与 §14.2 一样，一旦主体归约到值，就可以丢弃 `try`。E-Try 要求求值器继续处理 `try` 的主体，直到它成为值或 `raise`。

定型规则反映了这些行为变化。在 `raise` 的规则（图 14-3 中记作 T-Exn，原书正文记作 T-Raise）中，我们要求附加信息的类型为 $T_"exn"$。这样，整个 `raise` 就可以取上下文所需的任一类型 $T$。在 T-Try 中，我们检查处理器 $t_2$ 是一个函数，并且给定类型为 $T_"exn"$ 的附加信息后，其结果与 $t_1$ 具有相同类型。

最后来看异常类型 $T_"exn"$ 的几种选择。

+ 可以简单地取 $T_"exn"$ 为 `Nat`。这相当于 Unix 操作系统函数等采用的 `errno` 约定，每个系统调用返回一个数值“错误码”，用 0 表示成功，其他值报告各种异常情况。
+ 可以取 $T_"exn"$ 为 `String`，这样就不用在表中查找错误号，并且抛出异常处可以按需要构造描述性更强的消息。这种灵活性的代价是异常处理器现在可能需要解析字符串来弄清究竟发生了什么。
+ 如果将 $T_"exn"$ 定义为变体类型，就既能传递信息更丰富的异常，也能省去字符串解析。
  ```
  Texn = <divideByZero:   Unit,
          overflow:       Unit,
          fileNotFound:   String,
          fileNotReadable:String,
          ... >
  ```
  在这个方案中，处理器可以通过简单的 `case` 表达式区分异常种类。不同异常还可携带不同类型的附加信息。`divideByZero` 之类的异常无需携带额外数据，`fileNotFound` 可以携带一个字符串指出出错时正要打开哪个文件，等等。
  
  问题在于这个方案不够灵活。它要求我们预先确定任何程序能够抛出的所有异常（即变体类型 $T_"exn"$ 的所有标签），没有为程序员声明特定于应用的异常留下余地。
+ 将 $T_"exn"$ 取为可扩展的变体类型，就能细化同一思路，容纳用户定义的异常。ML 采用这个想法，提供一个名为 `exn` 的可扩展变体类型。#footnote[还可以进一步将可扩展变体类型作为语言的一项通用特性提供，但 ML 的设计者选择将 `exn` 当作特例处理。]在这里，ML 的声明 `exception l of T` 可以理解为“确保 $l$ 与变体类型 $T_"exn"$ 已有的任何标签都不相同，#footnote[因为 `exception` 形式是绑定子，必要时总可以通过 alpha-conversion 确保 $l$ 与 $T_"exn"$ 已用的标签相异。]并从现在开始令 $T_"exn"$ 为 $chevron.l l_1 : T_1, dots, l_n : T_n, l : T chevron.r$”，其中 $l_1 : T_1$ 到 $l_n : T_n$ 是本次声明之前已有的变体。
  
  ML 用 `raise l(t)` 抛出异常，$l$ 是当前作用域中定义的异常标签。它可理解为加标签算子与简单 `raise` 的组合。
  ```
  raise l(t) ≜ raise (<l=t> as Texn)
  ```
  类似地，ML 的 `try` 构造可以用简单的 `try` 加上一个 `case` 来脱糖。
  ```
  try t with l(x) → h
    ≜ try t with
        λe:Texn. case e of
                   <l=x> ⇒ h
                 | _ ⇒ raise e
  ```
  `case` 检查抛出的异常是否带有标签 $l$。若是，就把异常携带的值绑定给变量 $x$ 并求值处理器 $h$。否则落入兜底分支，重新抛出异常。异常会继续传播（途中可能被捕获并重新抛出），直到遇到愿意处理它的处理器，或是到达最顶层，中止整个程序。
+ Java 使用类来支持用户定义的异常。它提供内置类 `Throwable`。`throw`（对应这里的 `raise`）可以抛出这个类或其子类的实例，`try...catch`（对应这里的 `try...with`）则可以捕获它们。要声明新的异常，只需定义 `Throwable` 的新子类。
  
  实际上，这个异常处理机制与 ML 的机制紧密对应。粗略地说，Java 中的异常对象在运行时表示为一个标明它所属类的标签（直接对应 ML 的可扩展变体标签），外加一份由实例变量构成的记录（对应此标签标记的附加信息）。
  
  Java 的异常在两个方面比 ML 更进一步。首先，子类序在异常标签上自然诱导出一个偏序。处理异常 $l$ 的处理器实际上会捕获携带 $l$ 类或其任何子类的对象的所有异常。其次，Java 区分异常（内置类 `Exception` 的子类，而 `Exception` 又是 `Throwable` 的子类）与错误（`Error` 的子类，而 `Error` 也是 `Throwable` 的子类）。应用程序可能想捕获异常并尝试恢复，错误则表示通常应当终止执行的严重情况。方法的 `throws` 子句必须涵盖可能传播给调用者的受检异常。`Error` 及其子类无需声明，`RuntimeException` 及其子类也是如此。

*14.3.1　习题［★★★］*　第四种方案只对可扩展变体类型作了非形式化的说明。请给出精确的表述。

*14.3.2　习题［★★★★］*　上文提过，Java 对受检异常的静态约束比 ML 的异常机制（以及本章定义的异常机制）更严格。方法的类型声明必须涵盖每一种可能传播给调用者的受检异常。扩展习题 14.3.1 的解答，使函数的类型除了标明参数和结果类型以外，也标明它可能抛出的异常集合。证明你的系统是类型安全的。

*14.3.3　习题［★★★］*　许多其他控制构造也可以用与本章类似的技术来形式化。熟悉 Scheme 的 `call/cc`（call with current continuation）算子的读者，可以试着引入类型 `Cont T`，用它表示接收 $T$ 型参数的 continuation，并据此写出定型规则。参见 Clinger、Friedman 和 Wand（1985），Kelsey、Clinger 和 Rees（1998），Dybvig（1996）及 Friedman、Wand 和 Haynes（2001）。
