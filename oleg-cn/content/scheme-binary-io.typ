#import "../common.typ": *

= 二进制 I/O 及其应用 <oleg-scheme-binary-io>

#note[原文：#link("https://okmij.org/ftp/Scheme/binary-io.html")[Binary I/O and applications]，作者最后更新于 2008 年 12 月 5 日。]

Scheme 中的二进制 I/O 依平台而异：R5RS 没有规定 `read-byte` 之类的函数。不过，几乎所有 Scheme 系统要么提供这样的函数，要么能用 `char->integer` 与 `read-char` 的复合来模拟一个。本页的代码都假定有这样一个原生的或模拟的 `read-byte` 函数。

- 二进制解析
- 从顺序输入流中读取可变数目的比特
- 字节序 I/O
- 处理 TIFF 文件
- 在 R5RS Scheme 中读取 IEEE 二进制浮点数
- #link("http://srfi.schemers.org/srfi-56/")[SRFI-56：二进制 I/O，Alex Shinn 著]
- #link("https://okmij.org/ftp/Haskell/Iteratee/index.html#random-bin-IO")[二进制流]（已收入本文集的《增量的多层输入处理与汇集枚举》）

== 二进制解析

二进制解析与反解析，就是在 Scheme 的原始值或复合值与它们的外部#emph[二进制]表示之间相互变换。例子有：读写 JPEG、TIFF、ELF 等文件格式；与 DNS、Kerberos、LDAP、SLP 等因特网服务通信；参与 Sun RPC 和 CORBA/IIOP 分布式系统；以可移植而又高效的方式存取浮点数（及其数组）。

这个简短的立场报告提出了一组低层和中层的过程，有了它们就能做二进制解析。

=== 版本

当前版本为 1.0，2000 年 9 月 15 日。

=== 参考文献

#link("https://okmij.org/ftp/papers/binary-parsing-slides.ps.gz")[binary-parsing-slides.ps.gz]（34K） \
2000 年 9 月 17 日在蒙特利尔举行的 Workshop on Scheme and Functional Programming 2000 上一个微型报告的幻灯片和讲稿。

== 从顺序输入流中读取可变数目的比特

比特读取器是二进制解析框架的第一部分。写这段代码时，我力求让它尽可能通用，也尽可能优化。下面所引文章中的计时研究表明了这#emph[两个]目标各自达到了什么程度。

用比特读取器可以从任意的流中读出一个比特，接着再读一个比特——或者再读两个，或者 3、7、8、23、30、32 个比特，然后是 33 个、65535 个、81920 个……比特。依照 Scheme 的传统，比特读取器对一次能从流中读多少比特，#emph[不]设任何人为的上限。限度自然只有流的长度和系统虚拟内存的大小。源代码附带的验证测试确实一口气读出了一个文件的全部比特——也一个比特一个比特地读过，还有介于两者之间的许多情形。

比特读取器有意不预读：直到真正需要某个字节的（某些）比特的那一刻，才去读这个字节。所以它可以#emph[严格]按顺序处理由不同的比特流／字节流拼接而成的输入，用不着“退回一个字符”“反读字符”之类的技巧。例如，`make-bit-reader` 用来读取 GRIB 格式的气象数据文件；这种文件由几个带头部和标记的比特流组成。这个比特读取器的特点在于对字节缓冲和优化的细致考究。

代码在 Gambit-C 3.0 和 MIT Scheme 5d2 上测试过。代码里有所需逻辑原语的 R5RS 版本，所以应该能在任何 R5RS Scheme 系统上运行。比特读取器虽然如此通用，却仍针对常见的用法作了优化。文章讨论的计时基准测试里，这些经过优化的情形格外显眼。

感谢 Daniel Ortmann，与他的讨论很有启发。

=== 版本

当前版本为 1.1，2000 年 10 月 20 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/binary-parse.scm")[binary-parse.scm]（15K） \
带注释的源代码、验证测试和一个计时基准测试。

#link("http://savannah.nongnu.org/cgi-bin/viewcvs/sunterlib/sunterlib/s48/binary-parse/")[Scheme Untergrund Library 中的比特读取器] \
承蒙 Martin Gasbichler 移植。

#link("https://okmij.org/ftp/Scheme/bit-reader.txt")[一篇 USENET 文章]（已收入本文集的《读取二进制数据：IEEE 浮点数与任意位数》）（纯文本文件） \
介绍这段代码，并给出几项性能基准测试的结果。从这些计时也能看出 Scheme 系统本身的性能。文章以“\_wide-range\_ optimized bit reader and its performance”为题，于 2000 年 10 月 22 日星期日 20:20:56 GMT 贴在新闻组 `comp.lang.scheme` 上。

== 字节序 I/O

字节序 I/O 端口让我们按某种字节顺序读写各种大小的整数。

例如，TIFF 库假定有个数据结构 `EPORT`，支持以下操作：

```
endian-port-set-bigendian!   EPORT -> UNSPECIFIED
endian-port-set-littlendian! EPORT -> UNSPECIFIED
endian-port-read-int1        EPORT -> UINTEGER (byte)
endian-port-read-int2        EPORT -> UINTEGER
endian-port-read-int4        EPORT -> UINTEGER
endian-port-setpos           EPORT INTEGER -> UNSPECIFIED
```

假定 `char->integer` 与 `read-char` 的复合得出一个字节，再把整个文件读进一个串或一个 u8vector（SRFI-4），就可以在 R5RS Scheme 系统里实现字节序端口。显然，有时这种办法并不令人满意。所以 tiff-prober 和验证代码 vtiff.scm 依赖 Gambit 专用的代码。各主要 Scheme 系统都能照类似的思路实现字节序端口——可惜各有各的办法。

=== 版本

当前版本为 2.0，2003 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/tiff-prober.scm")[tiff-prober.scm]（5K） \
这段 TIFF 探查代码提供了输入字节序端口的一个实现，专门针对 Gambit 作了调整。

#link("https://okmij.org/ftp/Communications.html#cpp.advio")[高级 I/O 与算术压缩 C++ 类库]（已收入本文集的《通信》） \
我们的目标是在 Scheme 中重现那个 C++ 库的全部功能。

== 处理 TIFF 文件

TIFF 库是个读取和分析 TIFF 图像文件的 Scheme 库。用它可以取得 TIFF 图像的尺寸、图像名称和描述、分辨率及其他元数据，然后还可以载入像素矩阵或颜色映射表。附带的程序 `tiff-prober` 以原始格式和整理过的格式打印出 TIFF 字典。

特性：

- 两种字节序写成的 TIFF 文件，这个库都能处理。
- TIFF 目录在某种程度上被看作 SRFI-44 的不可变字典汇集。只实现了最基本的 SRFI-44 方法，包括左折叠迭代器和 get 方法。
- 一个可扩展的标记字典负责在符号形式和数值形式的标记名之间相互转换，标记的值也一样。
- 库里附带一个标记字典，涵盖 TIFF 6 的全部标准标记及其取值。用户可以添加自己私有标记的定义。
- 库能处理以下类型的 TIFF 目录值：（有符号／无符号的）byte、short、long、rational，以及 ASCII 串。
- 对总大小不超过 4 字节的值，特别注意了妥善处理。
- 数组值（包括图像矩阵）以同质向量（SRFI-4）的形式返回。
- 值是惰性读取的。如果你只关心图像的尺寸，图像矩阵本身就不会载入。

接口：

/ `TAGDICT`: 一个数据结构：标记字典，帮助在标记符号与其数值之间相互转换。

`tagdict-get-by-name TAGDICT TAG-NAME -> INT` \
`tagdict-get-by-num TAGDICT INT -> TAG-NAME or #f` \
`tagdict-tagval-get-by-name TAGDICT TAG-NAME VAL-NAME -> INT` \
`tagdict-tagval-get-by-num TAGDICT TAG-NAME INT -> VAL-NAME or #f` \
`make-tagdict ((TAG-NAME INT (VAL-NAME . INT) ...) ...) -> TAGDICT` \
`tagdict? TAGDICT -> BOOL` \
`tagdict-add-all DEST-DICT SRC-DICT -> DEST-DICT` \
这里的 `TAG-NAME` 和 `VAL-NAME` 是符号。

/ `tiff-standard-tagdict`: 标准 TIFF 标记的字典。

/ `TIFF-DIR-ENTRY`: 一个数据结构，描述目录项的标记、类型、项数、偏移量或立即值，以及一个求出该项值的 promise。值可以是整数、有理数、浮点数、串，或者同质向量（u8vector、u16vector 或 u32vector）。

/ `TIFF-DIRECTORY`: TIFF 图像文件目录（Image File Directory），一个数据结构。TIFF 目录是 TIFF 目录项的汇集，各项按标记升序存放。

`read-tiff-file EPORT [PRIVATE-TAGDICT] -> TIFF-DIR` \
`print-tiff-directory TIFF-DIR OPORT -> UNSPECIFIED` \
`tiff-directory? SCHEME-VALUE -> BOOL` \
`tiff-directory-size TIFF-DIR -> INT` \
`tiff-directory-empty? TIFF-DIR -> BOOL` \
`tiff-directory-fold-left TIFF-DIR FN SEED ... -> [SEED ...]` \
`tiff-directory-get TIFF-DIR KEY [ABSENCE-THUNK] -> VALUE` \
`KEY` 可以是符号，也可以是整数。

/ `tiff-directory-get-as-symbol TIFF-DIR KEY [ABSENCE-THUNK] -> VALUE`: 这里 `KEY` 必须是符号。只要可能，`VALUE` 就以符号的形式返回，由标记字典翻译过来。

这个库访问输入的 TIFF 图像文件，只通过为字节序端口定义的那些方法。

=== 版本

当前版本为 2.0，2003 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/tiff.txt")[这个库的发布公告，含例子和细节]（已收入本文集的《读取 TIFF 文件》）（纯文本文件） \
文章以“\[ANN\] Reading TIFF files”为题，于 2003 年 10 月 7 日星期二 18:24:12 -0700 贴在新闻组 `comp.lang.scheme` 上。

#link("https://okmij.org/ftp/Scheme/lib/tiff.scm")[tiff.scm]（30K） \
带注释的源代码，比上面对接口的说明详细得多。依赖于 util.scm、char-encoding.scm、myenv.scm。

#link("https://okmij.org/ftp/Scheme/tests/vtiff.scm")[vtiff.scm]（9K） \
验证代码。其中的函数 `test-reading-pixel-matrix` 演示怎样把图像的像素矩阵载入一个 u8vector。代码能处理单条带和多条带的图像。

#link("https://okmij.org/ftp/Scheme/tests/gnu-head-sm.tif")[gnu-head-sm.tif]（16K） \
供验证代码使用的 TIFF 样例文件。这是 GNU 的牛头像（www.gnu.org），由 xv 从 JPEG 转换成 TIFF。Copyleft 归 GNU。

#link("https://okmij.org/ftp/Scheme/tiff-prober.scm")[tiff-prober.scm]（5K） \
TIFF 探查程序：TIFF 库的一个示例应用。它打印出输入 TIFF 文件的 TIFF 字典内容。

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#random-bin-IO")[基于 iteratee 的 TIFF 库]（已收入本文集的《增量的多层输入处理与汇集枚举》）

== 在 R5RS Scheme 中读取 IEEE 二进制浮点数

只用 R5RS 定义的过程，也能读取 IEEE #emph[二进制]浮点数。不需要任何特殊的语言扩展、外部函数接口或库。唯一的假定是：`char->integer` 的参数是 8 位 ASCII 字符，返回的整数与它有相同的位模式。许多 Scheme 系统都满足这个假定。

代码能读取从 `minfloat` 到 `maxfloat`（含两端）的 4 字节单精度 IEEE 浮点数。代码不处理 `+Inf`、`-Inf` 和各种 `NaN`，不过照代码注释里的解释，添上这些是轻而易举的事。

说到底，在 Scheme 里也能摆弄比特：不过是算术而已……

=== 版本

当前版本为 1.1，2002 年 8 月 9 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/reading-IEEE-floats.txt")[一篇 USENET 文章，含完整代码和测试集]（已收入本文集的《读取二进制数据：IEEE 浮点数与任意位数》）（纯文本文件） \
文章以“Reading IEEE binary floats in R5RS Scheme”为题，于 2000 年 3 月 8 日星期三 03:24:25 GMT 贴在新闻组 `comp.lang.scheme` 上。
