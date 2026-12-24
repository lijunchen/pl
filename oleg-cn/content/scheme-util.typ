#import "../common.typ": *

= Scheme 实用函数 <oleg-scheme-util>

#note[原文：#link("https://okmij.org/ftp/Scheme/util.html")[Scheme Utility Functions]，作者最后更新于 2004 年 11 月 5 日。]

- 一套#emph[标准前奏] \
  本站几乎所有代码都用到的特殊形式和原语。 \
  一个 `assert` 宏，失败时给出有用的报告 \
  `define-opt`：一种简明的 `define` 形式，允许可选参数 \
  `lookup-def`：在各种格式的关联表中查找值，处理查找失败的情形 \
  错误捕获器
- 异常处理 SRFI（SRFI-12）的原生实现
- 又一种#emph[环境]，类似于 Smalltalk 中的共享字典（pool dictionary）或 Forth 中的词表
- `string-split`
- 串搜索函数：`substring?`、`string-prefix?` 等
- 其他串实用工具：`string->integer`、`make-char-quotator`
- 有用的表操作工具：`list-intersperse` 和 `list-tail-diff`
- `AND-LET*`：带局部绑定的 `AND`，一种有守卫的 `LET*` 特殊形式
- 枚举器 `ANY?`
- #link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析]（已收入本文集的《理清输入流》）
- #link("https://okmij.org/ftp/Scheme/binary-io.html#reading-FP")[读取 IEEE 二进制浮点数]（已收入本文集的《二进制输入输出及其应用》）
- #link("https://okmij.org/ftp/Scheme/OS-interf.html")[文件、目录、网络及其他 OS/POSIX 接口]（已收入本文集）

== 一套#emph[标准前奏]

这套标准前奏汇集了本站几乎所有代码都用到的特殊形式和原语。

- `assert`
- `call-with-input-string`、`call-with-output-string`：Scheme 系统没有另行支持时提供
- `cout`、`cerr`、`nl`
- `++`、`--`、`++!`、`--!`、`inc`、`dec`、`inc!`、`dec!`：后继与前驱
- `when`、`whennot`、`begin0`：方便的控制操作符
- `string-null?`：取自 Olin Shivers 的 Underground String Library#footnote[译注　原文作 Olin Shiver's，人名应为 Olin Shivers。]
- `cons*`：取自 SRFI-1
- `let*-values`：取自 SRFI-11
- `lookup-def`
- `cond-expand`：SRFI-0；在不原生支持 SRFI-0 的平台上实现为低层或高层宏
- `define-opt`
- `handle-exceptions`：SRFI-12
- `and-let*`：SRFI-2

标准前奏除了提供方便，还有一个用意：让我其余的代码摆脱各个 Scheme 系统的特异之处。因此，前奏本身的源代码就不得不相当依赖平台。

=== 版本

当前版本为 1.23，2004 年 10 月 22 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/myenv.scm")[myenv.scm]（18K） \
适用于 Gambit-C 3.0 Scheme 系统的前奏。

#link("https://okmij.org/ftp/Scheme/lib/myenv-bigloo.scm")[myenv-bigloo.scm]（16K） \
适用于 Bigloo 2.4b Scheme 系统的前奏。

#link("https://okmij.org/ftp/Scheme/lib/myenv-chez.scm")[myenv-chez.scm]（22K） \
适用于 Petite Chez 6.0a Scheme 系统的前奏。所有特殊形式都实现为 syntax-rule 宏。

#link("https://okmij.org/ftp/Scheme/lib/myenv-scm.scm")[myenv-scm.scm]（20K） \
适用于 SCM 5d6 Scheme 系统的前奏。所有特殊形式都实现为 syntax-rule 宏。

#link("https://okmij.org/ftp/Scheme/lib/myenv-mit.scm")[myenv-mit.scm]（11K） \
适用于 MIT 7.5.2 Scheme 系统的前奏。

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
详尽的验证代码。

== 失败时给出有用报告的 `assert` 宏

我们讲一个#emph[可移植的] `assert` 宏的设计和实现，它的报告能力更强：断言失败时打印的消息里，除了别的信息，还有断言条件中出现的那些值得关注的变量的绑定。程序员还可以指定任意的串或其他表达式，在这时求值并打印。失败后进入 REPL 或调试器，看似能给出最多的信息，然而这种做法太重量级，妨碍自动化的回归测试，而且依赖于平台。本文讨论的 assert 宏既能提供有用的信息，又轻巧，又可移植。

这个好用的 `assert` 宏在 SCM、Scheme48 和 Petite Chez Scheme 中实现为 syntax-rule 宏，在 Gambit-C 和 Bigloo Scheme 系统中实现为低层宏。2001 年 9 月贴出的一篇文章断言 `assert` 没法写成 syntax-rule。最近发现了能可靠地识别标识符的 syntax-rule 宏 `symbol?`，这说明好用的 `assert` 形式终究还是能在 R5RS Scheme 中实现的。

=== 版本

当前版本为 2.0，2003 年 10 月 14 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/assert.txt")[A good assert macro]（已收入本文集的《一个好用的 assert 宏》）（纯文本文件） \
一篇 USENET 文章：讲动机，讨论各种系统中的断言检查，介绍这个更好的 assert 宏，举例说明用法，并评述其实现。 \
文章于 2001 年 9 月 23 日星期日 13:23:29 -0700 贴在新闻组 `comp.lang.scheme` 上。

#link("https://okmij.org/ftp/Scheme/assert-syntax-rule.txt")[A good assert macro, now as a syntax-rule]（已收入本文集的《用 syntax-rules 写成的 assert 宏》）（纯文本文件） \
文章用几个例子演示这个 assert 宏，并给出完整的 R5RS 实现。代码中有几个通用的 syntax-rule，如 `id-memv??`、`symbol??` 和 `k!reverse`，还有一些 syntax-rule，用来算出任意 Scheme 表达式中出现的全部标识符的表（不含重复）。我们通篇依靠轻量级的 CPS syntax-rule 宏。 \
文章于 2003 年 10 月 14 日星期二 11:53:09 -0700 贴在新闻组 `comp.lang.scheme` 上。

#link("https://okmij.org/ftp/Scheme/macros.html#macro-symbol-p")[怎样用 syntax-rules 写 `symbol?`]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

前文“标准前奏”一节 \
assert 宏是标准前奏的一部分。

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
详尽的验证代码。

== 异常处理 SRFI（SRFI-12）的原生实现

我们讲异常处理 SRFI（SRFI-12）在 Gambit 和 Bigloo 上完整的原生实现。SRFI-12 虽然已经正式撤回，却仍是一个经过深思熟虑的 SRFI。它的原生实现有助于提高 Scheme 代码的可移植性。

Bigloo 和 Gambit 上的实现都支持完整的 SRFI-12，包括可继续的异常（信号）、嵌套的异常和异常条件。SRFI-12 给出的例子全部通过。两个实现都是#emph[原生的]：SRFI-12 应用程序能够捕获、描述原生的运行时异常（如 `(/ 1 0)` 和 `(car '())`），并从中恢复。原生还意味着 SRFI-12 可以与平台专有的异常处理形式随意混用。

SRFI-12 的 Bigloo 和 Gambit 实现属于公有领域，可以用于任何合适的用途。

=== 版本

当前版本为 1.3，2001 年 11 月 16 日。

=== 平台

Bigloo 2.4a 和 Gambit-C 3.0

=== 参考文献

#link("http://srfi.schemers.org/srfi-12/") \
SRFI-12: Exception Handling. By William Clinger, R. Kent Dybvig, Matthew Flatt, and Marc Feeley

#link("https://okmij.org/ftp/Scheme/lib/srfi-12.scm")[srfi-12.scm]（10K） \
各个过程的代码，用 cond-expand 区分 Gambit 和 Bigloo

前文“标准前奏”一节 \
特殊形式 `handle-exceptions` 的实现

#link("https://okmij.org/ftp/Scheme/tests/vsrfi-12.scm")[vsrfi-12.scm]（5K） \
验证代码：SRFI-12 中的全部例子，外加更多

#link("https://okmij.org/ftp/Scheme/srfi-12.txt")[Resurrect exception handling SRFI (SRFI-12)]（已收入本文集的《让异常处理提案 SRFI-12 复活》）（纯文本文件） \
2001 年 11 月 18 日星期日 13:00:16 -0800 贴在新闻组 `comp.lang.scheme` 上的文章。文章给出了几个 SRFI-12 的用例，还展示了 SRFI-12 与这些 Scheme 系统结合到了什么程度。

== `define-opt`：一种简明的 `define` 形式，允许可选参数

形式 `define-opt` 定义一个可以带可选参数的函数。对每个可选参数，程序员可以指定一个默认值初始化式，它是个任意的表达式，在相应的可选参数省略时求值。`define-opt` 的设计目标是与 `define` 完全向后兼容：把所有的 `define` 形式都改名为 `define-opt`，一段代码的意义和合法性都不应改变。另一方面，`define-opt` 还力求尽可能与 DSSSL 扩展的 define 兼容，同时避开非标准的词法单元 `#!optional`。在支持 DSSSL 的系统上（如 Gambit、Bigloo、Kawa），我们的 `define-opt` 展开成 DSSSL 扩展的 define，这些系统对它有高效的实现。

例子：

```scheme
(define-opt (foo arg1 arg2 (optional arg3 (arg4 init4))) body)
```

下面是 DSSSL 规范中的相关部分，摘自 Gambit 的在线文档：

```
define-formals = formal-argument-list | r4rs-define-formals
formal-argument-list = reqs opts rest keys
reqs = required-formal-argument*
required-formal-argument = variable
opts = #!optional optional-formal-argument* | empty
optional-formal-argument = variable | ( variable initializer )
rest = #!rest rest-formal-argument | empty
rest-formal-argument = variable
keys = #!key keyword-formal-argument* | empty
keyword-formal-argument = variable | ( variable initializer )
initializer = expression
r4rs-lambda-formals = ( variable* ) | ( variable+ . variable ) | variable
r4rs-define-formals = variable* | variable* . variable
```

+ `required-formal-arguments` 中的变量从第一个实参开始，依次绑定到各个实参。实参比 `required-formal-arguments` 少，是一种错误。
+ 接着，`optional-formal-arguments` 中的变量绑定到剩下的实参。剩下的实参比 `optional-formal-arguments` 少时，若指定了初始化式，变量就绑定到初始化式求值的结果，否则绑定到 `#f`。初始化式求值时，此前的所有形参都已绑定。
+ 同一个变量在 `formal-argument-list` 中出现不止一次，是一种错误。
+ 变量是通过绑定还是通过赋值得到值，未作规定。

我们的 `define-opt` 目前还不支持 `rest` 和 `keys` 参数。另外，`#optional optional-formal-argument ...` 我们写成 `(optional optional-formal-argument ...)`。

我们的 `define-opt` 与 PLT Scheme 的 `opt-lambda` 相似。不过，`define-opt` 的语法本身就保证了可选参数确实位于参数表的最末尾。

=== 版本

当前版本为 1.1，2003 年 10 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/myenv-chez.scm")[myenv-chez.scm]（22K） \
`define-opt` 用 syntax-rules 写的可移植实现，应该能在任何 R5RS Scheme 系统上运行。

#link("https://okmij.org/ftp/Scheme/lib/myenv.scm")[myenv.scm]（18K） \
`define-opt` 的低层宏实现，展开成 DSSSL 扩展的 define。Gambit-C 支持 DSSSL 扩展。

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
详尽的验证代码，`define-opt` 的测试是该文件中的测试用例之一。

== `lookup-def`：在各种格式的关联表中查找值，处理查找失败的情形

形式 `lookup-def` 在关联表 `((key value) ...)` 或 `((key . value) ...)` 中查找与某个符号键相关联的值。如果关联的形式为

/ 若为 `(key . value)`，其中 `value` 不是对: 就返回 `value`
/ `(key value)`: 就返回 `value`
/ `(key value1 value2 value3 ...)`: 就返回 `(value1 value2 value3 ...)`

对这两种关联表，这个过程都设法做出正确的事。

`lookup-def` 是一种特殊形式，而不是普通的过程。它的前两个参数恰好求值一次。默认值参数如果给了，只在找不到所要的键时才求值。我从来没觉得有必要把 `lookup-def` 当作参数传给别的函数。真要这样做，也不难：显式地把 `lookup-def` 包进一个 lambda 形式即可。

我们用一个伪关键字参数 `warn:` 作修饰符。它并不真是关键字参数（不过，如果 Scheme 系统恰好与 DSSSL 兼容，它也可以是）。

规范：

/ `(lookup-def key alist)`: 在 `alist` 中查找 `key`，返回与之关联的值。找不到键就报错。
/ `(lookup-def key alist default-exp)`: 在 `alist` 中查找 `key`，返回与之关联的值。找不到键，就求值 `default-exp` 并返回其结果。
/ `(lookup-def key alist warn: default-exp)`: 同上。此外，找不到键时还（用 `cerr`）写出一条警告。

=== 版本

当前版本为 1.1，2004 年 10 月 22 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/myenv-chez.scm")[myenv-chez.scm]（22K） \
`lookup-def` 用 syntax-rules 写的可移植实现，应该能在任何 R5RS Scheme 系统上运行。

#link("https://okmij.org/ftp/Scheme/lib/myenv.scm")[myenv.scm]（18K） \
`lookup-def` 的低层宏实现。

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
详尽的验证代码，`lookup-def` 的测试是该文件中的测试用例之一。

== 错误捕获器

这个形式确保本该失败的测试用例确实失败了。本站的验证代码大量使用这个捕获器，用来检查被测函数能否正确发现对它的错误调用。#emph[预料之中的]错误既不会中止执行，也不会进入调试模式，因此回归测试代码可以不间断地运行下去。下面那篇文章还讨论了一个颇有难度的话题：怎样验证#emph[特殊形式]发现错误的行为。

=== 版本

当前版本为 1.4，2001 年 2 月 27 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/catch-error.scm")[catch-error.scm]（2K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/validate-errors.txt")[Testing Scheme functions and special forms: catching expected errors]（已收入本文集的《测试函数和特殊形式：捕获预期的错误》）（纯文本文件） \
1999 年 1 月 10 日星期日 23:29:44 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。文章介绍了一些工具，用来验证 Scheme 函数和特殊形式中报告错误的代码。

== 又一种#emph[环境]

这里的环境是由键到值的关联组成的有序表，键是 Scheme 符号（标识符）。环境一般既不遵循 Scheme 表达式的静态作用域，也不遵循 Scheme 过程活动的动态作用域。任何时候都可以往环境里添加新的关联；如果同一个键已有关联，新关联就遮蔽旧的。环境可以具体化为一等值：或者把它导出成关联表，或者捕获它的全部或一部分（见 `env.capture!`）。因此，环境本身也可以与某个键相关联。当前环境随时都可以用先前导出或捕获的环境来扩展。过程值和其他一等值一样，也可以放进环境；执行这些过程，又可能往环境里压入更多的关联。所以这种环境与 Postscript 中的字典或 Forth 中的词表十分相似。

下面概述环境的接口，源代码开头的注释里有完整的说明，验证代码里有许多用例。

`env.find KEY [syntax]` \
`env.demand KEY [syntax]` \
`env.print` \
`env.bind KEY VALUE [syntax]` \
`env.bind* ASSOC-LIST`

/ `env.mark`: 这个过程往环境里放一个标记，并返回这个标记。
/ `env.flush! MARK`: 这个过程把环境一直清除到给定的标记处。
/ `env.capture! MARK NAME`: 这个过程把环境一直捕获到 `MARK` 处，创建一个名为 `NAME`（一个串）的捕获环境（也就是差环境）。被捕获的部分从环境中移除。捕获的环境可以通过 `env.extend`、`env.with` 和 `env.with-exclusive` 放回环境。
/ `env.extend CAPTURED-ENV`: 这个过程用先前捕获的 `CAPTURED-ENV` 扩展环境。换句话说，我们用一个差环境扩展基础环境。
/ `env.with CAPTURED-ENV THUNK`: 这个过程在用 `CAPTURED-ENV` 扩展过的环境中执行 `THUNK`。thunk 结束后，恢复原来的环境。返回 `THUNK` 的结果。
/ `env.with-exclusive CAPTURED-ENV THUNK`: 同上，但 `CAPTURED-ENV` 临时#emph[取代]当前环境，而不是扩展它。同样，`THUNK` 结束后恢复原来的环境。
/ `env.->alist`: 这个过程把环境导出成关联表，跳过特殊的槽（例如装着环境名字的那些）。表中绑定的顺序与原环境中的相同。

将来我们打算引入虚槽：槽的值在第一次访问时或每次访问时（重新）计算（参见 Dylan）。另外，`env.with` 和 `env.with-exclusive` 应该用 `dynamic-wind`。

=== 版本

当前版本为 2.4，2001 年 2 月 27 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/env.scm")[env.scm]（9K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
详尽的确认／验证代码。

#link("https://okmij.org/ftp/Communications.html#cpp.advio")[Vocabulary 包]（已收入本文集的《通信》） \
一个更有雄心的项目：带动态继承路径的（多态／同质）字典，一个嵌入式的面向对象系统。

== 各种串搜索函数

这些函数现在已是 SRFI-13 的一部分。某个 Scheme 系统若没有原生地或方便地提供 SRFI-13，可以用我们提供的优化实现。

`substring? PATTERN STRING -> BOOL`

这个函数在 `STRING` 中搜索，看它是否含有子串 `PATTERN`。过程返回第一次出现的位置下标；`STRING` 不含 `PATTERN` 时返回 `#f`。

```scheme
(substring? "rat" "pirate")       =>  2
(substring? "rat" "outrage")      => #f
(substring? "" any-string)        =>  0
```

这不是什么高级的搜索函数：最坏情况下的时间复杂度是 #raw("(n-m+1)*m ")，在 #raw(" (substring? \"aaac\" \"aa....aac\")") 时达到。另一方面，它的实现也没笨到要依赖 `substring` 的地步：只有模式的头两个字符匹配上了，才进入内层的比较循环。

注意，`(substring? pat str)` 在功能上等同于 \
#raw("(call-with-input-string str (lambda (port) ")#link("https://okmij.org/ftp/Scheme/parsing.html#find-str")[#raw("(find-string-from-port?")]（已收入本文集的《理清输入流》）#raw("  pat port)))")

更专门的子串搜索

```scheme
string-prefix? PATTERN STRING    -> BOOL
string-prefix-ci? PATTERN STRING -> BOOL
```

这两个过程检验 `PATTERN` 是不是 `STRING` 的前缀。

```scheme
string-suffix? PATTERN STRING    -> BOOL
string-suffix-ci? PATTERN STRING -> BOOL
```

这两个过程检验 `PATTERN` 是不是 `STRING` 的后缀。

```scheme
string-index STRING CHAR  -> INTEGER or #f
string-rindex STRING CHAR -> INTEGER or #f
```

这两个过程返回字符 `CHAR` 在 `STRING` 中第一次或最后一次出现的位置下标；`STRING` 不含 `CHAR` 时返回 `#f`。

更高级的串搜索，可以把输入解析函数用在串端口上来做。

=== 版本

当前版本为 2003 年 4 月版。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/srfi-13-local.scm")[srfi-13-local.scm]（9K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vinput-parse.scm")[vinput-parse.scm]（18K） \
详尽的验证代码。

#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析函数]（已收入本文集的《理清输入流》）

== `string-split`

```scheme
string-split STRING              -> STRINGS
string-split STRING '()          -> STRINGS
string-split STRING '() MAXSPLIT -> STRINGS
```

这些过程返回 `STRING` 中以空白分隔的单词组成的表。单词首尾的空白都去掉。`STRING` 为空或只含空白时，返回空表。

```scheme
string-split STRING CHARSET          -> STRINGS
string-split STRING CHARSET MAXSPLIT -> STRINGS
```

这些过程返回 `STRING` 中以 `CHARSET` 里的字符分隔的单词组成的表。`CHARSET` 是一个字符表，其中的字符都当作分隔符。单词首尾的分隔符#emph[不]去掉。就是说，`STRING` 开头有几个分隔符，结果表开头就有几个空串元素。

如果指定了 `MAXSPLIT` 且为正，结果表最多含 `MAXSPLIT` 个元素，最后一个元素是分割 `(MAXSPLIT - 1)` 次之后剩下的串。如果指定了 `MAXSPLIT` 且不为正，返回空表。“在时间要求苛刻的应用里，你最好别分出比真正需要更多的字段。”

这些 `string-split` 过程是仿照 Python 或 Perl 中的 `split` 函数写的。

```scheme
(string-split " abc d e f  ")       ==> ("abc" "d" "e" "f")
(string-split " abc d e f  " '() 1) ==> ("abc d e f  ")
(string-split " abc d e f  " '() 0) ==> ()
(string-split ":" '(#\:))           ==> ("" "")
(string-split ":abc:d:e::f:" '(#\:))
      ==> ("" "abc" "d" "e" "" "f" "")
(string-split "root:x:0:0:Lord" '(#\:) 2)
      ==> ("root" "x:0:0:Lord")
(string-split "/usr/local/bin:/usr/bin:/usr/ucb/bin" '(#\:))
      ==> ("/usr/local/bin" "/usr/bin" "/usr/ucb/bin")
(string-split "/usr/local/bin" '(#\/))
      ==> ("" "usr" "local" "bin")
```

=== 版本

当前版本为 2.0，1999 年 9 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/util.scm")[util.scm]（12K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vinput-parse.scm")[vinput-parse.scm]（18K） \
详尽的验证代码。

== 其他串实用工具

/ `string->integer STRING START END -> INTEGER or #f`: 这个过程检查 `STRING` 从 `START`（含）到 `END`（不含）的子串是不是一个非负整数的十进制表示。如果是，就返回这个整数；否则——子串含有非十进制字符，或者从 `START` 到 `END` 的范围不在 `STRING` 之内——结果为 `#f`。

  这个过程是标准过程 `string->number` 的特化。后者要通用得多：比如，它会试着读 `"1/2"`、`"1S2"`、`"1.34"` 这样的串，甚至 `"1/0"`（这个会引起除零错误）。注意，在 `string->number` 看来，`"1S2"` 是#emph[非精确整数] 100 的合法表示。什么才算数字，我们常常想卡得更严一些：只不过想读一个整数标号而已。

/ `make-char-quotator QUOT-RULES -> PROC`: 给定 `QUOT-RULES`——一个由 `(char . string)` 对组成的关联表——返回一个引用过程。这个引用过程接受一个串，得出一个串或由串组成的表。它检查参数串中有没有需要编码（引用）的字符。参数串若是“干净的”，就原样返回；否则，引用过程得出由串片段组成的表：输入串在特殊字符出现的地方断开，特殊字符换成相应的编码串。

  例如，下面这个表达式得出一个给 HTML 特殊字符加引用的过程：

  ```scheme
  (make-char-quotator
    '((#\< . "&lt;") (#\> . "&gt;") (#\& . "&amp;") (#\" . "&quot;")))
  ```

/ 串的大小写转换函数: 下面这些函数现在已是 SRFI-13 的一部分。某个 Scheme 系统若没有原生地或方便地提供 SRFI-13，可以用我们提供的优化实现。

  ```scheme
  string-downcase  STRING -> STRING
  string-downcase! STRING -> UNSPECIFIED
  string-upcase    STRING -> STRING
  string-upcase!   STRING -> UNSPECIFIED
  ```

/ SRFI-13 中的串拼接函数: 某个 Scheme 系统若没有原生地或方便地提供 SRFI-13，可以用我们提供的优化实现。为了效率，其中一些函数去掉了可选参数，作了特化。

  ```scheme
  string-xcopy! TARGET TSTART S SFROM STO      -> UNSPECIFIED
  string-concatenate-reverse STRINGS FINAL END -> STRING
  string-concatenate/shared STRINGS            -> STRING
  string-concatenate-reverse/shared STRINGS    -> STRING
  ```

=== 版本

当前版本为 2003 年 4 月版。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/util.scm")[util.scm]（12K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/lib/srfi-13-local.scm")[srfi-13-local.scm]（9K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vinput-parse.scm")[vinput-parse.scm]（18K） \
详尽的验证代码。

== 有用的表操作工具

```scheme
list-intersperse SRC-L VAL -> LST
```

这个过程在表 `SRC-L` 的各元素之间插入 `VAL`，返回一个新分配的表。

```scheme
list-intersperse! SRC-L VAL -> UNSPECIFIED
```

这个过程就地在表 `SRC-L` 的各元素之间插入 `VAL`。

```scheme
list-tail-diff L1 L2 -> LST
```

这个过程返回一个新分配的表 `LST`，满足：

- 若 `L2` 是 `L1` 的尾部，则 `(equal? L1 (append LST L2))`
- 否则 `(equal? L1 LST)`

=== 版本

当前版本为 1.7，1999 年 1 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/util.scm")[util.scm]（12K） \
带注释的源代码。

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
详尽的验证代码。

== `AND-LET*`：带局部绑定的 `AND`

`AND-LET*` 是带局部绑定的 `AND`，或者说一种有守卫的 `LET*` 特殊形式。形式 `and-let*` 接受一串绑定 `(var init)` 或测试表达式 `(test-expr)`，依次对 `init` 和 `test-expr` 表达式求值。`init` 表达式的结果绑定到相应的变量，可以在后面的 `init` 和 `test-expr` 中使用。第一个返回失败标志 `#f` 的 `init` 或 `test-expr` 会触发“守卫”：`and-let*` 于是跳过其余的绑定和测试表达式，立即返回 `#f`。

可以把 `AND-LET*` 看作 `LET*` 与 `AND` 的结合，或者 `COND` 的传送操作符 `=>` 的推广。`AND-LET*` 与 Haskell 中 `Maybe` 单子上下文里的 `do` 形式十分相似。`AND-LET*` 是一种轻量、高效、词法作用域的异常机制。

`AND-LET*` 就是 #emph[SRFI-2]，即第 2 号最终定稿的 Scheme 实现请求（Final Scheme Request for Implementation \#2）。`AND-LET*` 原先叫 `LAND*`，后来依 Jim Blandy 的建议改了名。

例子：

```scheme
(and-let* ((my-list (compute-list)) ((not (null? my-list))))
       (do-something my-list))

(define (look-up key alist)
  (and-let* ((x (assq key alist))) (cdr x)))

(or
  (and-let* ((c (read-char)) ((not (eof-object? c))))
    (string-set! some-str i c) (inc! i))
  (begin (do-process-eof)))

      ; 摘自一个项合一器
(and-let* (((pair? tree2)) ; 递归地匹配 tree1（一个对）和 tree2
            (env-new (match-tree (car tree1) (car tree2) env)))
  (match-tree (cdr tree1) (cdr tree2) env-new))
```

=== 版本

当前版本为 2.0，2002 年 6 月 28 日。

=== 参考文献

#link("http://srfi.schemers.org/srfi-2/") \
第 2 号最终定稿的 #emph[Scheme 实现请求]

前文“标准前奏”一节 \
`AND-LET*` 是前奏的一部分。

#link("https://okmij.org/ftp/Scheme/tests/vland.scm")[vland.scm]（10K） \
注释详尽的验证代码。这段代码示范了怎样验证特殊形式——一件颇有难度的事。

#link("https://okmij.org/ftp/Scheme/land.txt")[LAND\*: an AND with local bindings]（已收入本文集的《LAND\*：带局部绑定的 AND》）（纯文本文件） \
1998 年 2 月 22 日星期日 21:53:52 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。 \
文章讲了 `AND-LET*` 的动机、示例应用、语法和指称语义，还讨论了用守卫编程，把这个形式与 `=>` 作了比较，并提到为特殊形式写测试用例的难处。

== 枚举器 `ANY?`

这个通用的枚举器在汇集中搜索第一个满足给定谓词的元素。这里的汇集指表、向量、串，甚至输入端口。

```scheme
any? PRED COLLECTION -> VALUE or #f
```

枚举器依次把 `PRED` 作用于 `COLLECTION` 的每个元素。遇到第一个让 `PRED` 返回非 `#f` 值的元素，迭代就停止，返回谓词的结果。如果 `COLLECTION` 中没有元素满足谓词，过程返回 `#f`。

=== 版本

当前版本为 1.1，1996 年 2 月 28 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/util.scm")[util.scm]（12K） \
带注释的源代码——杂项实用工具软件包的一部分

#link("https://okmij.org/ftp/Scheme/tests/vmyenv.scm")[vmyenv.scm]（16K） \
`any?` 及其他实用函数的验证测试。
