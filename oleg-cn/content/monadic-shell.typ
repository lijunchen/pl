#import "../common.typ": *

= UNIX shell 中的单子式输入输出 <oleg-monadic-shell>

#note[原文：#link("https://okmij.org/ftp/Computation/monadic-shell.html")[Monadic i/o and UNIX shell programming]，作者最后更新于 2001 年 7 月 1 日。]

#note[相关文章：本文集所收的《1965 年就已实现的 IO 单子》。]

这篇短文受到 Philip Wadler 的论文《How to Declare an Imperative》［Wadler97］的启发。我们将说明，Haskell 中的单子式输入输出与 UNIX 中基于管道和重定向的过滤器组合之间，有着惊人的相似。UNIX 管道（在语义上看作写入临时文件）与单子颇为相似。不仅如此，在 UNIX 程序设计的层面上，所有输入输出都可以看作是单子式的。

== Unix shell 中的 IO 单子

考虑下面这条 UNIX 命令行：

```
         echo 'aaa bbb' | cat > /dev/tty
```

从 shell 的角度看，过滤器 `echo` 和 `cat` 是其参数（输入文件和命令行参数）的纯的、引用透明的函数。运算符 `|`（管道）“强制”其左边的命令——一个产出输出的承诺——产生一个流，作为管道右边命令的#emph[参数]。因此，shell 管道相当于单子的 `>>=` 运算符。

此外，还可以写出 Haskell 单子式输入输出的各种形式与 UNIX shell 操作之间的如下对应：

#align(center, table(
  columns: 2, align: left, stroke: none, inset: (x: 1em, y: 0.4em),
  table.hline(),
  [Haskell], [Shell],
  table.hline(stroke: 0.5pt),
  [约束变量], [某个已存在文件的名字],
  [命令], [sh 命令、可执行文件、过滤器],
  [`a >> b`], [`(a; b)`],
  [`a >>= b`], [`a | b`],
  [`done`], [`cat /dev/null`],
  [`return x`], [`cat x`],
  [`puts`], [`echo`],
  table.hline(),
))

与 Haskell 中一样，`cat /dev/null` 和 `(a; b)` 构成一个幺半群；`return x` 和 `>>=` 也是如此。事实上，`cat /dev/null` 是“命令连接符”`(a; b)` 的左单位元和右单位元，而命令连接是结合的。同理，

#align(center, table(
  columns: 4, align: left, stroke: none, inset: (x: 0.8em, y: 0.4em),
  table.hline(),
  table.cell(colspan: 2)[Haskell［Wadler97］], table.cell(colspan: 2)[Shell],
  table.hline(stroke: 0.5pt),
  [`return v >>= \x -> m`], [即 `m[x:=v]`], [`cat v | cmd`], [即 `cmd < v`],
  [`m >>= \x -> return x`], [即 `m`], [`cmd | cat`], [即 `cmd`],
  [`m >>= \x -> (n >>= \y -> o)`], [即 `(m >>= \x->n) >>= \y->o`], [`cmd1 | (cmd2 | cmd3)`], [即 `( cmd1 | cmd2 ) | cmd3`],
  table.hline(),
))

我们可以让 /bin/sh 真的去运行最后一个等式的两边：`cmd1 | (cmd2 | cmd3)` 和 `( cmd1 | cmd2 ) | cmd3`。shell 会正确地解释括号。两个表达式产生同样的输出！

顺带一提，UNIX 过滤器应当顺序地消费其输入，并产生单一的输出流。因此，从 shell 和过滤器的角度看，输入流和输出流都是“线性的”、只被引用一次的对象。涉及线性流的输入输出是单子式的，也就不足为奇了。

据说管道的发明者 Doug McIlroy 曾指出，管道和惰性表的行为都与协程完全一样。

=== 单子式命令的并行执行与顺序执行

有人可能会怀疑管道与单子的类比是否确切，因为`m >>= \x-> n` 先执行 `m` 再执行 `n`，而 `m | n` 则是并行地运行 `m` 和 `n`。

考虑这样的情形：管道 `m | n` 中的命令 `m` 只产生 100 字节的输出就结束了。再假定 `m` 被调度为先运行。由于 `m` 的输出完全装得进管道缓冲区（大多数操作系统中为 4k），`m` 可以在 `n` 开始运行之前就结束。于是整个管道就等价于

```
         m > temp_file; n < temp_file
```

假定 `m` 和 `n` 都是“规矩的”过滤器。也就是说，`m` 严格顺序地产生输出，从不回读或回扫自己已经写过的东西；`n` 严格顺序地读取输入，而且只读一次。对 `m` 和 `n` 而言，它们的输入和输出是#emph[线性的]数据类型——这一假定对 Haskell 的 IO 命令同样成立。因此我们可以断言：如果 `m` 的输出是有界的，管道 `m | n` 在语义上就等同于

```
         m > temp_file; n < temp_file
```

顺带一提，在单任务操作系统 MS-DOS 下，管道正是这样实现的。无论如何，操作系统都为顺序流的消费者和生产者屏蔽了输入输出的细节。不管物理的数据交换通道是什么——本地文件、远程文件、管道、TCP 管道等等——进程使用的都是同样的操作系统原语。

因此，UNIX 管道可以看作一种优化。管道与经由临时文件交换数据具有相同的顺序语义，只是省去了操作系统创建文件和进行物理输入输出的麻烦。此外，与任何惰性装置一样，管道能够处理无界的通信。这是它与 Haskell 的 `m >>= \x-> n` 唯一不同之处。不过，如果 `m` 产生的结果是惰性表或流，而 `n` 又不急于对其参数完全求值，那么就连 `|` 与 `>>=` 之间的这一区别也会变得模糊。

由此可见，把管道看作写入临时文件，它们就与单子颇为相似。

== 所有输入输出都是单子式的

编写输入输出处理代码的程序员，并不真的指望代码在他敲入时就运行。处理#emph[将]发生在代码被编译并提交给操作系统执行的时候，或者在最后一个括号闭合、代码被（重新）提交给求值器或解释器的时候。处理 GUI 按钮按下的代码，极不可能是在按钮按下的那一刻才临时写出来的。相反，程序员早早就写好了处理程序，#emph[预想着]按钮真被按下时程序要做什么。请注意上面这些话里的将来时。所有数据处理都是事先编好程序、事后才执行的，执行时交给某个执行者——无论它是 CPU、操作系统、求值器，还是一个 `do` 关键字。

在经典的 PASCAL 中，主程序的代码以下面这行开头：

```
         PROGRAM foo(input,output);
```

也就是说，“世界”，即输入文件和输出文件，是作为参数显式地交给程序的。只要这段代码所做的数据处理是确定性的，而且程序不去打开别的文件（经典 PASCAL 不允许这样做），那么一个 PASCAL 程序作为一个#emph[整体]，就真的是其参数（输入文件）的一个#emph[纯]函数。例如，一个把输入复制到输出的程序，给定同样的输入，总会产生同样的输出。因此，PASCAL 程序——再说一遍，作为整体——是引用透明的，尽管它可能借助非纯的读写操作来完成工作……

== 致谢

Philip Wadler 关于单子的论文，特别是［Wadler97］，以及他的补充意见，一直给我以极大的启发、洞见和乐趣。

== 参考文献

［Wadler97］How to Declare an Imperative. ACM Comp. Surveys, Vol. 29, No. 3, September 1997

［Monadic-io-Scheme］Monadic scheme of i/o \
#link("https://okmij.org/ftp/Scheme/misc.html#monadic-io")（已收入本文集的《Scheme 小小奇趣》）

［exec-with-piped］Writing agents in sh: conversing through a pipe \
#link("https://okmij.org/ftp/Communications.html#sh-agents")（已收入本文集的《通信》）
