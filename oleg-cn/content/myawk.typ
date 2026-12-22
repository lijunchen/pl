#import "../common.typ": *

= 在 OCaml 中写类似 shell、AWK、Perl 的脚本 <oleg-myawk>

#note[原文：#link("https://okmij.org/ftp/ML/myawk/")[shell/AWK/Perl-like scripting in OCaml]，作者最后更新于 2020 年 9 月 5 日。]

- 引言
- myawk 中的管道，与 shell 管道对照
- `myawk` 脚本示例
  - 典型的类 AWK 处理
  - 数据库 join
  - 分情形分支
  - 有状态的 AWK 脚本
  - shell 管道并没有那么好

== 引言

`myawk` 是一个小小的 OCaml 库，用来写快速、粗糙、凑合能用的脚本。它意在充当 AWK（更不用说 Perl）的轻量、不那么怪癖的替代品——同时也是一次探索和演示，看看什么是比 shell 管道更好的选择。

顾名思义，这是个个人项目，满足的是个人写脚本的需要。不过，说几句动机或许还是应该的。为什么用 OCaml 写脚本？

shell 脚本的缺点人所共知：错误报告得晚；边角情形（代换、转义、`IFS` 的种种情形）多不胜数，往往还牵涉安全问题；浪费系统资源。受批评较少的是管道，它被视为 shell 和 Unix 最大的长处。把简单的一节节接起来，拼成一根长长的软管，这确实是值得称道的长处——可是一旦各节都不简单，还得各按各的怪癖去调校，这个长处也就打了折扣。Unix 命令行工具之间缺乏一致性，这一点早有人指出，而且随着选项越来越多，情况越来越糟。管道这个概念本身也该受到批评。

`myawk` 的动机之一，是想看看表达力强的流处理在日常写脚本时是否真能用得舒心。下面介绍 `myawk` 的管道，并与 shell 管道对照，从而指明后者的局限。本页其余部分展示了五六个 `myawk` 脚本。其中有些是从 shell 或 AWK 改写过来的，以便同经典的脚本写法作比较。

OCaml 是一门有点啰嗦的语言。所以，`myawk` 脚本的字符数往往（但并不总是！）比相应的 Perl 或 shell 脚本多，性能却更好。不过，这些字符并不需要一个个敲进去。`myawk` 脚本本来就是要在文本编辑器里输入的，在那里可以充分利用代码补全、高级编辑、文档以及现代编辑器的其他设施。

顺便说一句，命令行是电传打字机和早期计算机面向行的处理方式留下的产物，是最受局限的文本用户界面之一。Lisp 机、Acme、Emacs 等编辑器的语言模式，以及近来的 Proof General 和 CoqIDE，都表明人们可以在功能完备的编辑器里同计算系统#emph[交互]——执行命令、对表达式求值、调整后再执行——根本不必退到‘命令行’去。

=== 参考文献

#link("https://okmij.org/ftp/ML/myawk/myawk.ml")[`myawk.ml`]（3K） \
`myawk` 的核心

#link("https://okmij.org/ftp/ML/myawk/strings.ml")[`strings.ml`]（5K） \
`myawk` 库的另一个文件：常用的、Stdlib 里没有的字符串操作

#link("https://okmij.org/ftp/ML/myawk/Makefile")[`Makefile`]（\<1K） \
如何构建这个库

#link("https://okmij.org/ftp/Streams.html")[Stream processing]（已收入本文集的《流与增量处理》）

== myawk 中的管道，与 shell 管道对照

说起 shell 管道，人们多半是称赞而非批评。然而它的缺点不少。有些显而易见：管道传送的是无结构、无类型的流，接收方得自己去解析和验证。PowerShell 等就认识到并着手解决了这一点。不过还有更深的问题，却很少有人提起。为了看清这些问题，我们来看看 `myawk` 的管道，作个比较。

最简单的、‘恒等’的管道是

```ocaml
for_each_line @@ print_endline
```

生产者 `for_each_line` 把标准输入解析成行，把每一行（不带行结束符）发给消费者 `print_endline`，后者把这一行打印到标准输出#footnote[译注　原文作“standard input”（标准输入），应为标准输出。]上，并加上换行。这个 `myawk` 管道看起来、用起来都像普通的 shell 管道：‘进程’ `for_each_line` 产生一行行文本，‘进程’ `print_endline` 隔着 `@@` 这条‘管道’读取它们。与 shell 唯一的不同是，管道传送的是有结构的数据：行。

不过，`myawk` 并不启动任何进程：`for_each_line` 是个普通函数，`print_endline` 是标准库函数。‘管道’操作符 `@@` 也来自标准库：它就是函数应用，优先级比并置低。在这个例子里，解析的优先级无关紧要，操作符可以省掉：`for_each_line print_endline`。实际发生的事情不过是 `for_each_line` 把它的参数 `print_endline` 应用于从标准输入读到的每一行。

下面这条管道更有意思一些，不过本质上也是恒等的：它以空白为字段分隔符，把行拆成字段：

```ocaml
for_each_line @@ map words @@ print
```

这里，`words`（与 Haskell 中的同名函数一样）把一串以空白分隔的单词拆成单词的列表。函数 `print` 打印单词列表，以空格为（默认的）分隔符，末尾加上换行。这个管道也可以解释成 shell 管道：在产生行的进程 `for_each_line` 和最终的消费者 `print` 之间，我们插进一个进程 `map words`，它反复从 `for_each_line` 读取一行行文本并拆开，把得到的字段列表写进通往 `print` 的管道。同样，与 shell 唯一明显的不同是管道是有结构的；其实结构比先前更多了：通往 `print` 的管道，其传送单位是单词的列表。

实际上，`map` 根本不是进程：它只不过是函数复合（参数次序对调了）。这个管道本来也可以简单地（虽然不那么优雅地）写成：

```ocaml
for_each_line (print <|> words)
```

其中 `<|>` 是函数复合。在这条‘管道’中，`for_each_line` 把从 stdin 读到的每一行交给 `print` 与 `words` 的复合。所以，`map` 的作用只不过是把各个处理器排成更赏心悦目的次序，突出数据从左到右的流动。

还可以从另一个角度看 `map`：记住 `@@` 是右结合的，原来的管道其实就是

```ocaml
for_each_line (map words print)
```

可以读作：把字段的消费者 `print`‘调整’成消费行的消费者。这里由 `words` 来做调整，把一行拆成字段。

既然费事把一行拆成了字段，就可以拿它们做点什么，比如取出第一个字段作进一步处理。

```ocaml
for_each_line @@ 
map words @@ 
map_option (function (x::_) -> Some x | _ -> None) @@
print_endline
```

这里，`map_option` 是另一个‘调整器’，让消费者适应生产者：它变换产生的数据，使之适合消费者。只不过这次变换允许失败，失败时产生的数据就被舍弃。在我们的例子里，没有字段的空行就被跳过了。

为什么现在用 `print_endline`，而先前用的是 `print`？请读者试试用 `print`，看看会怎样。的确，这里真有类型，也真有类型检查。

取出第一个字段后，可以解析它，比如解析成整数：

```ocaml
for_each_line @@ 
map words @@ 
map_option (function (x::_) -> Some x | _ -> None) @@
map_option int_of_string_opt @@
Printf.printf "The field is %d.\n"
```

两个相继的 `map_option` 当然可以融合起来——这能省掉一些常数开销。不论融合与否，整个处理过程都和 shell 管道一样是增量的：`for_each_line` 读一行，把它拆成字段，取出第一个字段，转换成整数，再打印出来。任何一步转换失败，这一行就被舍弃。等这一行完全消费掉了，`for_each_line` 才去读下一行。

前面所有的 `myawk` 管道都可以解释成（管道有类型的）shell 管道，只是性能要差些。现在来看不能当作 shell 管道看待、用 shell 也很难写出来的管道。假设我们想修改前面的管道，不仅打印取出并转换成整数的字段，还打印这个字段所在的原来那一行。只要给 `for_each_line` 产生的行#emph[起个名字]留待后用，这就很容易：

```ocaml
for_each_line @@ fun l -> l |>
map words @@ 
map_option (function (x::_) -> Some x | _ -> None) @@
map_option int_of_string_opt @@
fun x -> Printf.printf "The field is %d and the line is `%s'\n" x l
```

这里，标准库中的 `|>` 是又一个应用操作符，参数次序对调。（事实上，`x |> f` 与 `f @@ x` 相同，也就与 `f x` 相同。）在 `myawk` 中，什么时候需要引用某个中间结果，就可以什么时候引入名字。

最后一个例子是一条真正非线性的管道。它修改前面的例子：第一个字段不能解析成 int 的行不再丢弃，而是记录下来：

```ocaml
for_each_line @@ fun l -> l |>
map words @@ 
map_option (function (x::_) -> Some x | _ -> None) @@
cases [
optthen int_of_string_opt 
 (map (fun x -> x*x) @@ 
  fun x -> Printf.printf "The squared field is %d, the line is `%s'\n" x l);
fun x -> Some
    (Printf.eprintf "The first field `%s' in the line `%s' isn't int\n" x l)
]
```

顾名思义，`cases` 做的是分情形分析，把传入的数据导向第一个能成功变换它的分支。在我们的例子里，如果字段能解析成整数，这个整数就传给消费者去求平方并打印。如果字段不能解析，它就传给第二个分支。

=== 参考文献

#link("https://okmij.org/ftp/ML/myawk/pipes.ml")[`pipes.ml`]（3K） \
#link("https://okmij.org/ftp/ML/myawk/pipes_test.txt")[`pipes_test.txt`]（\<1K） \
这些例子的完整代码及其输入文件

后文“shell 管道并没有那么好”一节

#link("https://okmij.org/ftp/Streams.html")[Stream processing]（已收入本文集的《流与增量处理》）

== 典型的类 AWK 处理

`myawk` 库本来就是为下面这样的类 AWK 处理而写的。它与上面教程中讲解的例子相似。下面是完整的代码：

```ocaml
#!/bin/env -S ocaml

#load "myawk.cma"
open Myawk open Strings
let hash = string_of_int <|> Hashtbl.hash
;;
(* 给后文例子原先所用的文件脱敏。
   文件由空格分隔的字段组成；第一个字段是键。它是敏感信息，
   可它是键，不能换成无意义的垃圾。我们把它混淆得面目全非。
   第三个字段也混淆掉。第二和第四个字段可以原样保留，
   第五个字段如果有，就换成 XXX

   这个脚本是个规规矩矩的过滤器：从 stdin 读，往 stdout 写
 *)

for_each_line @@ map words @@ function (f1::f2::f3::f4::rest) ->
  print [hash f1; f2; hash f3; f4; if rest = [] then "" else "XXX"]
;;
```

== 数据库 join

`myawk` 最早的实际应用之一，是一个对两个文本文件做 join 的脚本——用 SQL 可以写成

```sql
SELECT T2.* from Table1 as T1, Table2 as T2 where T1.f1 = T2.f1
```

其中 `Table1` 和 `Table2` 其实是以空格分隔列值的文本文件。下面是这个脚本的第一版（`Table1` 应当从 stdin 输入）：

```ocaml
for_each_line @@ map words @@ 
map_option (function (x::_) -> Some x | _ -> None) @@
(ignore <|> shell "grep %s table1.txt")
```

这是个典型的粗糙脚本。可惜，它太粗糙了：它居然第一次就通过了类型检查、跑了起来，我一兴奋，没有仔细看输出，漏掉了我要找的东西（结果惹出了不必要的麻烦，还得去道歉）。我本该准确地查询我想要的东西：

```sql
SELECT T1.f1, T1.f4 FROM Table1 as T1, Table2 as T2
WHERE T1.f1 = T2.f1 AND T1.f3 <> "3"
```

这在 `myawk` 中其实很容易写（用 AWK 恐怕就没那么容易了）：

```ocaml
for_each_line ~fname:"table2.txt" @@ map words @@ 
map_option (function (w::_) -> Some w | _ -> None) @@
fun w -> 
  for_each_line ~fname:"table1.txt" @@  map words @@
  map_option (function 
   (x::f2::f3::f4::_) when x = w && f4 <> "3" -> Some [x;f4] | _ -> None) @@ 
  print
```

这就是经典的嵌套循环 join。

=== 参考文献

#link("https://okmij.org/ftp/ML/myawk/join1.ml")[`join1.ml`]（\<1K） \
第一版，太粗糙、太凑合

#link("https://okmij.org/ftp/ML/myawk/join2.ml")[`join2.ml`]（\<1K） \
老老实实的嵌套循环 join：只产生我要找的东西

#link("https://okmij.org/ftp/ML/myawk/table1.txt")[`table1.txt`]（3K） \
#link("https://okmij.org/ftp/ML/myawk/table2.txt")[`table2.txt`]（\<1K） \
供 join?.ml 用的‘数据库’文件

== 分情形分支

`myawk` 中的管道不一定是线性的：数据流可以分成几个分支，由卫式（guard）来引导。动机来自下面这个把一个文件一分为二的脚本：

```sh
cat ./bench_result.txt | grep baseline >| bench_baseline.txt && \
cat ./bench_result.txt | grep staged   >| bench_staged.txt
```

下面是它在 `myawk` 中的写法，输入文件只读一遍。此外，它还把既不含‘baseline’也不含‘staged’的行打印到标准输出上。所以它把输入分成了三路。

```ocaml
let () =
  with_output_file "bench_baseline.txt" @@ fun chbase ->
  with_output_file "bench_staged.txt" @@ fun chstaged ->
  for_each_line ~fname:"bench_result.txt" @@ fun l ->
  l |> cases [
   optthen (strstr "baseline") (fun _ -> print ~ch:chbase [l]);
   optthen (strstr "staged")   (fun _ -> print ~ch:chstaged [l]);
   fun l -> Some (print_endline l)      (* 默认情形 *)
  ]
```

=== 参考文献

#link("https://okmij.org/ftp/ML/myawk/partition.ml")[`partition.ml`]（\<1K） \
完整的脚本

== 有状态的 AWK 脚本

这个例子的原型是 OCaml 发行版中的一个 AWK 脚本 `stdlib/remove_module_aliases.awk`，其内容如下

```awk
BEGIN { in_aliases=0 }
NR == 1 { printf ("# 1 \"%s\"\n", FILENAME) }
/^\(\*MODULE_ALIASES\*\)\r?$/ { in_aliases=1 }
!in_aliases { print }
```

这种有状态的处理在 `myawk` 中是这样实现的：

```ocaml
let filename = Sys.argv.(1)
let in_aliases = ref false
let () = Printf.printf "# 1 \"%s\"\n" filename
let () = 
  for_each_line ~fname:filename @@ fun l ->
    if is_prefix "(*MODULE_ALIASES*)" l <> None then in_aliases := true;
    if not !in_aliases then print_endline l
```

用不着那个怪癖的 `BEGIN {}`，也用不着记录计数器 `NR`。

=== 参考文献

#link("https://okmij.org/ftp/ML/myawk/remove_module_aliases.ml")[`remove_module_aliases.ml`]（\<1K） \
完整的脚本

== shell 管道并没有那么好

下面的例子不怎么能显出 `myawk` 的长处，却能显出 shell 管道有什么可指摘的。几乎换用任何别的语言都能做得更好。

原来的 shell 脚本是一个 GIT 提交钩子的样例，即任何 GIT 仓库里都有的 `.git/hooks/commit-msg.sample`。它的注释说明：

#quote(block: true)[
由“git commit”调用，带一个参数，即存放提交信息的文件名。如果钩子想阻止这次提交，应当给出适当的信息，然后以非零状态退出。钩子可以编辑提交信息文件。

这个例子捕捉重复的 Signed-off-by 行。
]

下面就是这个 shell 脚本本身

```sh
test "" = "$(grep '^Signed-off-by: ' "$1" |
         sort | uniq -c | sed -e '/^[ 	]*1[ 	]/d')" || {
        echo >&2 Duplicate Signed-off-by lines.
        exit 1
}
```

看着原来这个 shell 脚本，真叫人绝望。这个脚本在算法上就很难看：如果重复的 Signed-off 行出现在开头附近，我们应该能马上报告并停止。没有必要读完提交信息的其余部分，过滤它、排序它、精确统计所有重复的行，再过滤一遍。这个脚本还启动许多进程、分配通信缓冲区，平白浪费系统资源。最要紧的是，它连本职都没做好：它既不好写，也不好读。用管道组合小的流处理器，一般说来是好事——可是每个流处理器都用自己那套怪癖的语言来写，就不是好事了。（例如：对 `uniq` 也许还大致知道是干什么的，可 `uniq -c` 又是干什么的？要看懂那句 `sed`，又得再读一份手册页。）顺便说一句，我对这个脚本有些疑问：我想，`$1` 两边的引号是要嵌在里面的；可那为什么不转义呢？大概是 bash 几千个边角情形中的某一个吧。

相比之下，下面这个 OCaml 脚本恰好做了需要做的事，没有多余的工作——而且不用读一堆手册页就能看懂。

```ocaml
module H = Hashtbl

let commit_msg = Sys.argv.(1)
let ht = H.create 5
let () =
  for_each_line ~fname:commit_msg @@ fun l ->
  if is_prefix "Signed-off-by: " l <> None then begin
    if H.find_opt ht l <> None then begin
      prerr_endline "Duplicate Signed-off-by lines.";
      exit 1
    end else
      H.add ht l ()
  end
```

=== 参考文献

#link("https://okmij.org/ftp/ML/myawk/commit_msg.ml")[`commit_msg.ml`]（\<1K） \
完整的脚本
