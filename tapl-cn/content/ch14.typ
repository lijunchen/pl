#import "figures/rules.typ": grammar, rule-figure, section

= 第 14 章　异常 <tapl-14>

第 13 章展示了如何在纯简单类型 λ 演算的简单操作语义中加入可变引用，并考察了这一扩展对定型规则和类型安全证明的影响。本章探讨对原有计算模型的另一项扩展：抛出和处理异常。#footnote[本章研究的各个系统均以简单类型 λ 演算（图 9-1）为基础，扩充了抛出和处理异常的若干原语（图 14-1、图 14-2）。第一项扩展的 OCaml 实现是 `fullerror`。带携值异常的语言（图 14-3）未提供实现。]

在实际编程中，函数常常需要通知调用者，自己因故无法完成任务——例如某次计算涉及除以零或算术溢出，字典中缺少要查找的键，数组下标越界，文件找不到或无法打开，或是发生了系统内存耗尽、用户终止进程之类的灾难性事件，等等。

正如 §11.10 所见，其中一些异常情况可以让函数返回变体（或选项）来报告。但在异常情况确实*极为罕见*的场合，我们未必愿意迫使每个调用者都去应付它们可能发生的局面；相反，我们或许更希望异常情况能直接将控制转移到程序更高层定义的某个*异常处理器*——甚至（若异常情况实在罕见，或调用者无论如何也无力恢复）干脆中止整个程序。我们先讨论后一种情形，即异常直接中止整个程序（§14.1），再加入捕获异常并从中恢复的机制（§14.2），最后细化这两种机制，使异常抛出点能够向处理器传递由程序员指定的附加数据（§14.3）。

== 14.1　抛出异常 <tapl-14-1>

首先，我们在简单类型 λ 演算中加入最简单的异常报告机制：引入项 `error`，一旦对它求值，就会彻底中止它所在项的求值。所需扩展详见图 14-1。

#rule-figure("14-1", [错误], [$-> "error"$], basis: [扩展 $lambda_arrow$（图 9-1）])[
*新增语法形式*　$t ::= dots bar.v "error"$（运行时错误）

*新增求值规则*　$t arrow.long t'$
$ "error" space t_2 arrow.long "error" quad ("E-AppErr1") $
$ v_1 space "error" arrow.long "error" quad ("E-AppErr2") $

*新增定型规则*　$Gamma tack.r t : T$
$ Gamma tack.r "error" : T quad ("T-Error") $
]

编写 `error` 的规则时，主要的设计抉择在于如何在操作语义中形式化“异常终止”。我们采取一种简便做法：直接让 `error` 本身作为中止程序的结果。规则 E-AppErr1 和 E-AppErr2 正是用来刻画这一行为的。E-AppErr1 表明，在试图将应用的左侧归约到值的过程中，一旦遇到项 `error`，就应立即以 `error` 作为该应用的结果。类似地，E-AppErr2 表明，在将应用的实参归约到值的过程中若遇到 `error`，也应放弃该应用，立即得出 `error`。

注意，我们*没有*把 `error` 列入值的语法，而只列入了项的语法。这保证了 E-AppAbs 与 E-AppErr2 的左侧绝不会重叠——也就是说，求值

```
(λx:Nat.0) error
```

时，究竟是执行函数应用（得出结果 `0`）还是中止，并无歧义：只有后者可能发生。类似地，E-AppErr2 中使用了元变量 $v_1$（而非遍历任意项的 $t_1$），这就迫使求值器必须等应用的左侧归约到值之后才能中止，即使右侧已经是 `error` 也是如此。因此，如下项

```
(fix (λx:Nat.x)) error
```

会发散，而不会中止。这些条件保证了求值关系仍然是确定性的。

定型规则 T-Error 也很有意思。由于我们可能想在任意上下文中抛出异常，规则允许项 `error` 具有任意类型。在

```
(λx:Bool.x) error;
```

中，它具有类型 `Bool`。在

```
(λx:Bool.x) (error true);
```

中，它具有类型 `Bool→Bool`。

`error` 在类型上的这种灵活性会给类型检查算法的实现带来一些困难，因为它打破了“语言中每个可定型项都具有唯一类型”这一性质（定理 9.3.3）。对此有多种处理办法。在带子类型的语言中，可以给 `error` 指派最小类型 `Bot`（见 §15.4），该类型可按需*提升*为任何其他类型；在带参数多态的语言中（见第 23 章），可以给 `error` 赋予多态类型 $forall X . X$，它可*实例化*为任何其他类型。这两种技巧都能用单一类型紧凑地表示 `error` 的无穷多种可能类型。

*14.1.1　习题〔★〕*　在每次使用 `error` 的上下文中，干脆要求程序员为其标明预期的类型，岂不是更简单？□

带异常语言的类型保持性一如既往：若一个项具有类型 $T$，求值一步后所得结果仍有类型 $T$。但进展性需要稍作调整。其原有表述指出，良类型程序必定求值到一个值（或者发散）；而现在我们引入了一个非值的正规形 `error`，它完全可能成为良类型程序的求值结果。因此我们需要重新表述进展性，以容纳这一情形。

*14.1.2　定理〔进展性〕*　设 $t$ 是一个闭的良类型正规形，则 $t$ 要么是值，要么 $t = "error"$。□

== 14.2　处理异常 <tapl-14-2>

可以将 `error` 的求值规则理解为“栈展开”（unwinding the call stack），即逐层丢弃尚未完成的函数调用，使 `error` 一直传播到最顶层。在支持异常的语言的实际实现中，发生的正是这一过程：调用栈由一组*活动记录*（activation records）构成，每个活动中的函数调用对应一条；抛出异常时，活动记录会依次从调用栈中弹出，直至栈空。

在大多数支持异常的语言中，还可以在调用栈上安装*异常处理器*。抛出异常时，活动记录依次从调用栈中弹出，直到遇到异常处理器，随后转而由该处理器继续求值。换言之，异常起着非局部控制转移的作用，其目标是最近安装的异常处理器（即调用栈上最近的那个）。

#rule-figure("14-2", [错误处理], [$-> "error" "try"$], basis: [扩展带错误的 $lambda_arrow$（图 14-1）])[
*新增语法形式*　$t ::= dots bar.v "try" space t space "with" space t$（捕获错误）

*新增求值规则*　$t arrow.long t'$
$ "try" space v_1 space "with" space t_2 arrow.long v_1 quad ("E-TryV") $
$ "try" space "error" space "with" space t_2 arrow.long t_2 quad ("E-TryError") $
$ frac(t_1 arrow.long t'_1, "try" space t_1 space "with" space t_2 arrow.long "try" space t'_1 space "with" space t_2) quad ("E-Try") $

*新增定型规则*　$Gamma tack.r t : T$
$ frac(Gamma tack.r t_1 : T quad Gamma tack.r t_2 : T, Gamma tack.r "try" space t_1 space "with" space t_2 : T) quad ("T-Try") $
]

图 14-2 汇总了我们对异常处理器的形式化表述，它与 ML 和 Java 都很相似。表达式 `try t₁ with t₂` 的含义是：“返回 $t_1$ 的求值结果，除非它中止——此时转而求值处理器 $t_2$。”求值规则 E-TryV 表明，一旦 $t_1$ 归约到值 $v_1$，就可以丢弃 `try`，因为现在已经知道用不上它了。另一方面，E-TryError 表明，若对 $t_1$ 求值得到 `error`，就用 $t_2$ 取代整个 `try` 表达式并由此继续求值。E-Try 则告诉我们，在 $t_1$ 归约到值或 `error` 之前，只需继续对它求值，不要动 $t_2$。

`try` 的定型规则直接源自其操作语义。整个 `try` 表达式的结果既可能是主体 $t_1$ 的结果，也可能是处理器 $t_2$ 的结果；因此只需规定两者具有同一类型 $T$，而 $T$ 也就是 `try` 的类型。

与上一节相比，类型安全性质及其证明基本不变。

== 14.3　携带值的异常 <tapl-14-3>

§14.1 和 §14.2 引入的机制允许函数通知调用者“发生了意料之外的事”。通常来说，同时传回一些附加信息以说明究竟发生了*哪一种*意外情况会很有用，因为处理器需要采取的行动——无论是恢复并重试，还是向用户展示易于理解的错误信息——都可能依赖于这些信息。

图 14-3 展示了如何扩充基本的异常处理构造，使每个异常都能携带一个值。该值的类型记作 $T_"exn"$。目前暂不限定这一类型的具体形态，下文将讨论几种可选方案。

#rule-figure("14-3", [携带值的异常], [$->$ exceptions], basis: [扩展 $lambda_arrow$（图 9-1）])[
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
]

原子项 `error` 由项构造子 `raise t` 取代，其中 $t$ 是要传给异常处理器的附加信息。`try` 的语法维持原样，而 `try t₁ with t₂` 中的处理器 $t_2$ 现在被解释为一个以附加信息为参数的*函数*。求值规则 E-TryRaise 实现这一行为：它从主体 $t_1$ 抛出的 `raise` 中取出附加信息，传给处理器 $t_2$。E-AppRaise1 和 E-AppRaise2 让异常穿过应用向外传播，与图 14-1 中的 E-AppErr1 和 E-AppErr2 类似。不过，这两条规则只允许传播附加信息已经是值的异常；若在求值 `raise` 时其附加信息本身还需进一步求值，这两条规则便不适用，迫使我们先用 E-Raise 对附加信息求值。如果在求值某个异常欲携带的附加信息*期间*又抛出了异常，E-RaiseRaise 就将内层异常向外传播。E-TryV 告诉我们，与 §14.2 一样，一旦主体归约到值，就可以丢弃 `try`。E-Try 则要求求值器继续处理 `try` 的主体，直到它成为值或 `raise`。

定型规则反映了这些行为上的变化。在规则 T-Exn#footnote[译注：原书正文此处写作 T-Raise，图 14-3 中记作 T-Exn。]中，我们要求附加信息具有类型 $T_"exn"$；于是整个 `raise` 便可被赋予上下文所需的任意类型 $T$。在 T-Try 中，我们检查处理器 $t_2$ 是一个函数，在给定类型为 $T_"exn"$ 的附加信息后，能得出与 $t_1$ 相同类型的结果。

最后来看异常类型 $T_"exn"$ 的几种可选方案。

+ 可以简单地取 $T_"exn"$ 为 `Nat`。这对应于 Unix 操作系统函数等采用的 `errno` 约定：每个系统调用返回一个数值形式的“错误码”，用 0 表示成功，其他值则报告各种异常情况。
+ 可以取 $T_"exn"$ 为 `String`，这样就免去了查表对照错误号的麻烦，异常抛出点也可以按需要构造更具描述性的消息。这种额外灵活性的代价在于，错误处理器现在可能需要*解析*这些字符串，才能弄清究竟发生了什么。
+ 如果将 $T_"exn"$ 定义为*变体类型*，就能在保留传递更丰富异常信息的能力的同时，免去字符串解析：
  $ T_"exn" = chevron.l & "divideByZero:" && quad "Unit", \
                        & "overflow:" && quad "Unit", \
                        & "fileNotFound:" && quad "String", \
                        & "fileNotReadable:" && quad "String", \
                        & dots thin chevron.r $
  这一方案使处理器可以通过简单的 `case` 表达式区分异常种类，而且不同异常还可携带不同类型的附加信息：`divideByZero` 之类的异常无需附带多余数据，`fileNotFound` 则可携带一个字符串指明出错时正要打开哪个文件，等等。
  
  该方案的问题在于相当缺乏灵活性：它要求我们*预先*确定所有程序可能抛出的完整异常集合（即变体类型 $T_"exn"$ 的标签集合），没有为程序员声明特定于应用的异常留下余地。
+ 将 $T_"exn"$ 取为*可扩展变体类型*，就能细化同一思路，为用户定义的异常留出空间。ML 采用这一思路，提供单一的可扩展变体类型 `exn`。#footnote[还可以更进一步，将可扩展变体类型作为语言的一项通用特性提供，但 ML 的设计者选择只将 `exn` 当作特例处理。]在当前语境下，ML 的声明 `exception l of T` 可以理解为“确保 $l$ 与变体类型 $T_"exn"$ 已有的任何标签都不相同，#footnote[因为 `exception` 形式是绑定子，必要时总可以通过 α 转换确保 $l$ 与 $T_"exn"$ 已用的标签相异。]并从现在开始令 $T_"exn"$ 为 $chevron.l l_1 : T_1, dots, l_n : T_n, l : T chevron.r$”，其中 $l_1 : T_1$ 到 $l_n : T_n$ 是本次声明之前已有的变体。
  
  ML 抛出异常的语法是 `raise l(t)`，其中 $l$ 是当前作用域中定义的异常标签。它可理解为加标签算子与简单 `raise` 的组合：
  $ "raise" l(t) quad eq.def quad "raise" thin (chevron.l l = t chevron.r "as" T_"exn") $
  类似地，ML 的 `try` 构造可以用简单的 `try` 加上一个 `case` 来脱糖：
  $ "try" t "with" l(x) -> h quad eq.def quad & "try" t "with" \
    & quad lambda e : T_"exn" . thin "case" e "of" \
    & wide wide chevron.l l = x chevron.r => h \
    & wide quad bar.v thin \_ => "raise" e $
  `case` 检查抛出的异常是否带有标签 $l$：若是，就把异常携带的值绑定给变量 $x$ 并求值处理器 $h$；否则便落入兜底分支，*重新抛出*该异常。异常会继续传播（途中可能被捕获并重新抛出），直到遇到愿意处理它的处理器，或是到达最顶层并中止整个程序。
+ Java 用类而非可扩展变体来支持用户定义的异常。该语言提供内置类 `Throwable`；`Throwable` 或其任意子类的实例均可用于 `throw`（对应这里的 `raise`）或 `try...catch`（对应这里的 `try...with`）语句。要声明新的异常，只需定义 `Throwable` 的新子类。
  
  实际上，这一异常处理机制与 ML 的机制紧密对应。粗略地说，Java 中的异常对象在运行时表示为一个标明其所属类的标签（直接对应 ML 的可扩展变体标签），外加一份由实例变量构成的记录（对应此标签标记的附加信息）。
  
  Java 的异常在两个方面比 ML 更进一步。首先，子类序在异常标签上自然诱导出一个偏序：针对异常 $l$ 的处理器实际上会捕获所有携带 $l$ 类或其任意子类对象的异常。其次，Java 区分*异常*（内置类 `Exception` 的子类，而 `Exception` 本身是 `Throwable` 的子类）与*错误*（`Error` 的子类，`Error` 同样是 `Throwable` 的子类）：应用程序可能会捕获异常并尝试从中恢复，而错误表示通常应当直接终止执行的严重状况。两者的关键区别在于类型检查规则，它要求方法在 `throws` 子句中显式声明可能传播给调用者的受检异常，而无需声明错误（`Error` 及其子类以及 `RuntimeException` 及其子类均无需声明）。#footnote[译注：据作者勘误，原书简述为必须声明 `Exception` 子类而非 `Error` 子类；严格来说，Java 中无需声明的除 `Error` 及其子类外，还包括属于非受检异常的 `RuntimeException` 及其子类。]

*14.3.1　习题〔★★★〕*　上面第 4 种方案对可扩展变体类型的说明较为非形式化。请展示如何将其精确化。□

*14.3.2　习题〔★★★★〕*　上文提到，Java 对受检异常的控制比 ML 中的异常（以及本章定义的异常）更为严格：方法可能传播给调用者的每一种受检异常都必须在方法的类型中声明。请扩展习题 14.3.1 的解答，使函数的类型不仅标明参数类型和结果类型，也标明它可能抛出的异常集合，并证明你的系统是类型安全的。□

*14.3.3　习题〔★★★〕*　许多其他控制构造也可以用与本章类似的技术来形式化。熟悉 Scheme 的 `call/cc`（call with current continuation）算子的读者（参见 Clinger、Friedman 和 Wand，1985；Kelsey、Clinger 和 Rees，1998；Dybvig，1996；Friedman、Wand 和 Haynes，2001），不妨试着基于表示 $T$-continuation（即期望接收 $T$ 型参数的 continuation）的类型 `Cont T`，为其写出定型规则。□
