#import "../common.typ": *

= Scheme 杂集 <oleg-scheme>

#note[原文：#link("https://okmij.org/ftp/Scheme/")[Scheme Hash]（页面标题 Scheme Programming），作者最后更新于 2013 年 7 月 4 日。]

#strong[#link("https://okmij.org/ftp/Scheme/xml.html")[XML 与 Scheme]]（已收入本文集）

下列 W3C 推荐标准都有了与之相容或符合其规定的 Scheme 实现：XML 信息集、XPath 查询语言和 XSL 变换的一个小子集。XML 文档#emph[以及]对文档的操作都可以在 Scheme 中表达——#emph[既]可以看作数据结构，也可以看作代码。

- 工具：SSAX、SXML、SXPath、SXSLT
  - 解析 XML 文档的函数式框架
  - SXML 规范
  - SXPath——SXML 查询语言，XPath 的实现
  - SXML 的遍历与变换
- 应用、例子与示例代码
  - 撰写网页、XML 文档和（PDF）论文
  - 用 SXML 作一门表达力更强的高阶标记语言
  - 用 SXML 撰写 LaTeX/PDF 数学论文
  - 用更新游标联合处理两个不可变的 SXML 文档
  - 用 SXML 作规范化的数据库
  - 文学式 XML/DTD 编程
  - 用 SSAX 做流式（SAX）解析与 DOM 解析的完整示例
  - 解析与反解析一个用到许多命名空间的 XML 文档：DAML/RDF
  - 宽松地解析或许不合法的 HTML
  - 论 SXML 树中的父指针
  - XML 的拉取式解析与 SSAX
  - 在 SSAX 解析时做有限的 XML 文档类型验证与数据类型转换
  - 实用的（上下文有关的）SXML 变换的完整示例
- #emph[SXML 的论文与报告]
- `CDATA`、`#PCDATA` 与 `ANY`
- 对 SXML #emph[求值]
- SOAP 1.2 与 SXML

#strong[#link("https://okmij.org/ftp/Scheme/web.html")[Web 与 CGI 程序设计]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）]

在 Scheme 中做 HTML、XML、FORM、HTTP 和 CGI 程序设计的工具和实际可用的例子：

- CGI 处理实用工具
- 把网页表单与脚本合为一体，按种种条件检索气象观测站数据库
- MIME 实体的解析
- 进行一次 HTTP 事务
- `get-url` 与 Web 代理
- #link("https://okmij.org/ftp/Scheme/web.html#parsing.query-string")[`CGI:url-unquote`]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）：供 #emph[CGI 脚本]解析 `QUERY_STRING` 和 `POST` 消息的实用工具

#strong[树堆（treap）]

一种基于随机化搜索树的有序字典数据结构。用它来实现优先队列，易如反掌。

#strong[数据库接口]

- 一件地道的 Scheme 式 SQL 工具
- 最原始而又近乎通用的数据库接口：用脚本驱动 SQL 前端，把 Scheme 与数据库接起来

#strong[#link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析]（已收入本文集的《理清输入流》）]

若干实用函数，用来理清由字符、符号和词法单元构成的流。这些过程或者跳过词法单元，或者按包含或定界的语义构造并返回词法单元。该页还讲解了几段实用的示例代码。 \
#link("https://okmij.org/ftp/Scheme/web.html#parsing.query-string")[`CGI:url-unquote`]（已收入本文集的《Scheme 中的 Web 与 CGI 程序设计》）：供 #emph[CGI 脚本]解析 `QUERY_STRING` 的实用工具 \
#link("https://okmij.org/ftp/Scheme/xml.html#XML-parser")[解析 XML 文档的函数式框架]（已收入本文集的《XML 与 Scheme》）

#strong[#link("https://okmij.org/ftp/Scheme/binary-io.html")[二进制解析]（已收入本文集的《二进制输入输出及其应用》）]

- 经过优化的#emph[宽范围]比特读取器
- 处理 TIFF 文件。一个 `tiff-prober`
- 在 R5RS Scheme 中读取 IEEE 二进制浮点数

#strong[KANREN：一个声明式逻辑程序设计系统] \
#link("http://kanren.sourceforge.net")

#emph[KANREN] 是个带一等关系的声明式逻辑程序设计系统，嵌入在 Scheme 的一个纯函数式子集中。这个系统有集合论语义、真正的并、公平调度、一等关系、词法作用域的逻辑变量，以及深度优先和迭代加深两种策略。系统不用截断（cut）就达到了高性能和强表达力。

#link("https://okmij.org/ftp/Scheme/misc.html#sokuza-kanren")[sokuza-kanren]（已收入本文集的《Scheme 小小奇趣》）：一个极简的、类似 Kanren 的系统，让人尝尝逻辑程序设计的滋味。

#link("https://okmij.org/ftp/Prolog/Prolog.html#Soutei")[Soutei，一个基于逻辑的信任管理系统]（已收入本文集的《Prolog 与逻辑程序设计》）。第一版是用 Scheme 实现的，办法是把 Soutei 的断言编译到 Kanren。

#strong[#link("https://okmij.org/ftp/Scheme/macros.html")[低层和高层宏程序设计]]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

- #link("https://okmij.org/ftp/Scheme/macros.html#ck-macros")[应用式的 syntax-rules：更容易组合的宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#match-case-simple")[一个简单的线性模式匹配器]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#Macro-CPS-programming")[系统地编写宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#R5RS-macro-pitfalls")[编写嵌套的 R5RS 宏时的两个陷阱]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-symbol-p")[怎样用 syntax-rules 写 `symbol?`]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-lambda-calc")[写成 R5RS 宏的 lambda 演算器]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-rules-compiler")[一个从 Scheme 到 syntax-rules 的编译器]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-rule-stress-test")[对 syntax-rule 宏展开器的压力测试]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#dirty-macros")[怎样用 syntax-rules 写出看似不卫生、引用不透明的宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#lambda-derived")[把 `lambda` 当作库语法]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#keyword-args")[带关键字参数（带标号的参数）的宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#map-set")[怎样对 `set!` 做 `map`]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#proof-assistant")[用 syntax-rules 做 CPS 变换和 β 正规化：把宏展开器当作证明辅助工具]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#quote")[把 `quote` 写成宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#first-class-macros")[把运行时宏当作模式匹配库]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#setf")[把 `setf`——一个多态的、通用的赋值器——写成一个简单的 Scheme 宏]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-trace")[可移植的 R5RS syntax-rule 跟踪器]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#turing-completeness-hygiene")[syntax-rules 的图灵完备性与卫生性]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/universally-CooL-symbols.html")[可移植的、区分大小写的符号，以及标识符的意义]（已收入本文集）
- #link("https://okmij.org/ftp/Scheme/define-struct.html")[怎样用 syntax-rules 构造“标识符”]（已收入本文集）
- #link("https://okmij.org/ftp/Scheme/macros.html#macro-expand-time-env")[宏展开时的环境和用作标识符的 S 表达式]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）
- #link("https://okmij.org/ftp/Scheme/macros.html#syntax-param")[参数化的语法：运行时没有解释开销的解释器]（已收入本文集的《Scheme 中的低层和高层宏程序设计》）

#link("https://okmij.org/ftp/continuations/against-callcc.html")[反对 `call/cc` 的理由]（已收入本文集）

#link("https://okmij.org/ftp/Computation/dynamic-binding.html#DDBinding")[定界动态绑定]（已收入本文集的《动态绑定、绑定求值上下文与（定界）控制效应》） \
这篇 ICFP 2006 论文（与单中杰和 Amr Sabry 合作）说明，照各种 Scheme 系统里惯常的实现办法，动态绑定与定界控制之间的相互作用，定义不清，在实践中也不合人意。论文解决了这个问题。附带的源代码中就有解决办法：用定界 continuation 来实现动态绑定（也叫流体变量，或参数）。我们还给出了另一种做法，让 `shift`/`reset` 的实现（专用于 Scheme48）顾及动态环境。

#link("https://okmij.org/ftp/continuations/index.html#impromptu-shift")[定界 continuation 操作符 `control`、`shift0`、`control0` 等]（已收入本文集的《Continuation 与定界控制》） \
用 `shift`/`reset` 所作的最简单的实现。

#link("https://okmij.org/ftp/continuations/implementations.html#generic-control")[从 `control0` 经 `control` 到 `shift`]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》） \
Friedman–Felleisen 的四个 `F` 操作符的一个通用的 R5RS 实现。

#link("https://okmij.org/ftp/continuations/implementations.html#delimcc-scheme")[R5RS Scheme 中的多提示符定界控制]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》） \
把多提示符的 shift 特化，就得到了在 R5RS Scheme 中实现普通 shift/reset 的一个新办法。即便底层的 call/cc 复制整个栈，这个办法的内存效率也很高。

#link("https://okmij.org/ftp/continuations/implementations.html#dynamic-wind")[定界 continuation 也能做 dynamic-wind]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》）

#link("https://okmij.org/ftp/Scheme/enumerators-callcc.html")[遍历汇集的一般方法]（已收入本文集） \
最复杂的一种情形：只枚举汇集的一个子集，所做的动作还取决于先前遍历过的节点。我们还讨论 Python、Icon、Scheme 中的生成器，比较游标和惰性表。

#link("https://okmij.org/ftp/Scheme/monad-in-Scheme.html")[Scheme 中的单子式程序设计]（已收入本文集） \
在 Scheme 中做单子式程序设计的一个例子。把某个状态单子的 Haskell 代码和相应的 Scheme 代码并排列出来看。

- #link("https://okmij.org/ftp/Scheme/misc.html#monadic-io")[单子、Scheme 与 IO]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#multiple-value-effect")[把多值看作一种效应。单子式反射与具体化]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Computation/monads.html#fair-bt-stream")[简单的、公平且终止的回溯单子]（已收入本文集的《Haskell 等语言中的单子》）的 #link("http://cvs.sourceforge.net/viewcvs.py/kanren/kanren/mini/book-si.scm")[Scheme 实现]，用作 mini-#link("http://kanren.sf.net")[Kanren] 的另一个求值器。

#link("https://okmij.org/ftp/Scheme/misc.html#meta-lang")[Scheme 作自己的元语言]（已收入本文集的《Scheme 小小奇趣》） \
可以用 Scheme 对它自己的代码作形式推理。例子有：形式证明优先队列的某个实现的复杂度，形式证明 `call/cc` 与 `Y` 之间的一种关系。

#link("https://okmij.org/ftp/meta-programming/implementations.html#meta-scheme")[MetaScheme，或者说无类型的 MetaOCaml]（已收入本文集的《分阶段程序设计的语言与系统：设计与实现》） \
Scheme 中的元程序设计，阶段数任意，支持跨阶段持久性。也可以说，为什么括号并非准引用。

后文“纯函数式面向对象系统”一节

#strong[#link("https://okmij.org/ftp/Scheme/util.html")[实用函数]（已收入本文集的《Scheme 实用函数》）]

- #link("https://okmij.org/ftp/Scheme/util.html#myenv")[一套#emph[标准前奏]]（已收入本文集的《Scheme 实用函数》）
- #link("https://okmij.org/ftp/Scheme/util.html#assert")[一个 `assert` 宏]（已收入本文集的《Scheme 实用函数》），失败时给出有用的报告
- #link("https://okmij.org/ftp/Scheme/util.html#define-opt")[`define-opt`]（已收入本文集的《Scheme 实用函数》）：一种简明的定义形式，带可选参数和默认值
- #link("https://okmij.org/ftp/Scheme/util.html#lookup-def")[`lookup-def`：在各种格式的关联表中查找值，处理查找失败的情形]（已收入本文集的《Scheme 实用函数》）
- 直截了当的和不那么直截了当的 #link("https://okmij.org/ftp/Scheme/OS-interf.html")[POSIX 接口]（已收入本文集的《文件、目录、网络及其他 OS/POSIX 接口》），包括进程间“通信” `OS:within-critical-section`，以及经由 TCP、单向和#emph[双]向管道读写
- #link("https://okmij.org/ftp/Scheme/OS-interf.html")[扫描 UNIX（POSIX）目录]（已收入本文集的《文件、目录、网络及其他 OS/POSIX 接口》），取得#link("https://okmij.org/ftp/Scheme/OS-interf.html#file-info")[文件状态信息]（已收入本文集的《文件、目录、网络及其他 OS/POSIX 接口》）
- #link("https://okmij.org/ftp/Scheme/util.html#srfi-12")[异常处理 SRFI（SRFI-12）的原生实现]（已收入本文集的《Scheme 实用函数》）
- #link("https://okmij.org/ftp/Scheme/util.html#iterator-any")[迭代器 `ANY?`]（已收入本文集的《Scheme 实用函数》）
- #link("https://okmij.org/ftp/Scheme/util.html#LAND")[`AND-LET*`：带局部绑定的 `AND`]（已收入本文集的《Scheme 实用函数》），一种#emph[有守卫的] `LET*` 特殊形式（#emph[SRFI-2]）
- #link("https://okmij.org/ftp/Scheme/util.html#catch-errors")[错误捕获器]（已收入本文集的《Scheme 实用函数》）
- #link("https://okmij.org/ftp/Scheme/util.html#string-util")[`string-split`、`substring?`、`list-intersperse`]（已收入本文集的《Scheme 实用函数》）等操作字符串与表的实用工具
- #link("https://okmij.org/ftp/Scheme/util.html#env")[又一种#emph[环境]]（已收入本文集的《Scheme 实用函数》），类似于 Smalltalk 中的共享字典（pool dictionary）或 Forth 中的词表
- #link("https://okmij.org/ftp/Scheme/OS-interf.html#enhanced-port-io")[`write-substring` 和 `port-copy`]（已收入本文集的《文件、目录、网络及其他 OS/POSIX 接口》），有极高效的快速路径代码

#strong[#link("https://okmij.org/ftp/Scheme/Request-Language.html")[请求气象产品的委托语言及其解释方案]（已收入本文集）]

一门小小的领域专用语言，由一个 Scheme 解释器解释。

后文“一个实用的 lambda 演算器”一节 \
无类型 lambda 演算的正规序求值器，添上了一些方便的命令和快捷方式，让人用它编起程序来更有效率。

后文“有序树（项）上的非线性匹配与高效的（循环）合一”一节

#link("https://okmij.org/ftp/c++-digest/Lambda-CPP-more.html")[C++ 与 Scheme 的 lambda 抽象比较]（已收入本文集） \
C++ 中的 lambda 表达式、闭包和柯里化的例子。

#link("https://okmij.org/ftp/Perl/Perl.html#Scheme-Perl")[Perl 中的 Scheme，或者说把 Perl 当作 Scheme]（已收入本文集的《Perl 杂篇》）

#strong[#link("https://okmij.org/ftp/Computation/index.html")[（函数式）程序设计与计算]]（已收入本文集的《程序设计与计算》）

这是另外一组网页，讲程序设计、逻辑、lambda 演算和可计算性。有许多例子和示范是用 Scheme 写的。

#link("https://okmij.org/ftp/Computation/lambda-calc.html")[Lambda 演算与 lambda 演算器]（已收入本文集）

#strong[用 Scheme 实现 Metcast]

用 Scheme 实现大型分布式系统的一份个案研究。#emph[Metcast] 是个请求应答和订阅系统，用来分发、发布和广播实时气象信息。世界气象组织数据流的解码器、Metcast 服务器、XML 编码器和解码器、辅助和监控用的 CGI 脚本，全是用 Scheme 写的。 \
在 #link("http://www.cs.rice.edu/~matthias/Scheme2000/")[Workshop on Scheme and Functional Programming 2000]（蒙特利尔，2000 年 9 月 17 日）上发表的#link("https://okmij.org/ftp/papers/Scheme-Metcast-paper.ps.gz")[论文]与所作的#link("https://okmij.org/ftp/papers/Scheme-Metcast-talk.ps.gz")[报告]。

#link("https://okmij.org/ftp/Scheme/PostL-paper.html")[用于代码生成的应用序项重写系统及其终止性分析]（已收入本文集的《用于代码生成的应用序项重写系统及其终止性分析》） \
生成高效的中值滤波器。

后文“读入时应用：值与代码的构造子”一节 \
读入时应用是 Scheme 值的一种可扩展的外部表示，尤其适用于不便写出来的值，比如端口、记录、`pi`、`log2` 和依赖于编译器选项的数据。此外，仿照 SRFI-0 和 Common Lisp 的特性表达式，还可以拿 `#,` 形式来做条件编译。

#strong[#link("https://okmij.org/ftp/Scheme/misc.html")[杂篇]（已收入本文集的《Scheme 小小奇趣》）]

- #link("https://okmij.org/ftp/Scheme/misc.html#lazy-flattener")[用惰性病毒把一张（循环的）表摊平]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#keyword-args")[实现关键字参数和默认参数，函数的资源数据库]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#meta-lang")[用计算机语言表达形式证明：Y Scheme]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/continuations/undelimited.html#fix-callcc")[自应用是 `call/cc` 的不动点]（已收入本文集的《不定界 continuation 是余值而不是函数》）
- #link("https://okmij.org/ftp/Scheme/misc.html#zipper")[Scheme 中的 zipper]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#lazy-stream")[Scheme 中的惰性 Fibonacci #emph[流]：值还是#emph[宏]]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#curry-fold")[柯里化、去柯里化与 `fold` 组合子]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#ML-as-Scheme")[静态定型与动态定型相交融：在 ML 中用 Scheme 编程]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#open-eval")[对开放代码作 `eval` 求值]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#bottom-terms")[CL/Scheme 的四个求值器及其 `bottom` 项]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/c++-digest/index.html#pointer-closure")[充当闭包的 C 指针]（已收入本文集的《C++ 帖子选集》）
- #link("https://okmij.org/ftp/Scheme/misc.html#closure-misconceptions")[关于闭包的两个误解]（已收入本文集的《Scheme 小小奇趣》）
- 自我传播的（#emph[有传染性]的）Lisp 代码
- #link("https://okmij.org/ftp/Scheme/misc.html#if-function")[把 `IF` 当作纯函数]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/misc.html#unitary-type")[作为自指集合的单位类型]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/Scheme/closure-eqv.html")[“可变”闭包的等价性]（已收入本文集的《“可变”闭包的等价性，以及 Scheme 代码中避免捕获的自由变量改名》），以及避免捕获的自由变量改名
- #link("https://okmij.org/ftp/Scheme/misc.html#dotted-pairs")[计算 Scheme 对象树中的点对和其他叶子有多少]（已收入本文集的《Scheme 小小奇趣》）
- #link("https://okmij.org/ftp/c++-digest/computable-include.txt")[用 C 预处理器玩 #emph[Scheme]：#strong[可计算的] `#include`]。文章讲的是 `C`，却透着 `Scheme` 味儿
- #link("http://conway.rutgers.edu/~ccshan/wiki/blog/posts/Quines/")[自我引述的不动点]：用 Scheme 和 MetaOCaml 写的自复制程序（quine）

== 树堆

这是一个有序字典数据结构，以 Seidel 和 Aragon 的随机化搜索树（treap）为基础。与#emph[红黑树]相比，树堆更简单，也更优美，而且可以不用哨兵。

过程 `make-treap KEY-COMPARE-PROC`

创建一个#emph[树堆对象]。这里的 `KEY-COMPARE-PROC` 是用户提供的一个函数：

`KEY-COMPARE-PROC key1 key2`

它接受两个键，按照第一个键小于、大于还是等于第二个键，分别返回负数、正数或零。

树堆对象响应各种查询和更新消息。其中有高效的方法找出最小键和最大键以及与它们关联的值，也有按键的升序或降序遍历树堆的方法。

查找任意键、最小键或最大键，删除最小键或最大键，比较键的次数都不超过树堆的深度，即 `O(log n)`，这里 `n` 是树堆中键的总数。删除和插入任意键的摊还时间是 `O(log n)`。

源代码里对树堆对象的每个操作都有详尽的说明。

Martin Gasbichler 好心地把树堆移植到了 Scheme48，并把它收入了 Scheme Untergrund Library。

=== 版本

当前版本为 1.2，1997 年 9 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/treap.scm")[`treap.scm`]（24K） \
源代码。开头有 240 行注释，说明接口，解释算法和实现上的技术细节。

#link("https://okmij.org/ftp/Scheme/tests/vtreap.scm")[`vtreap.scm`]（7K） \
检验和验证用的代码。它检查树堆的#emph[所有]方法，看看它们是否都能工作，结果是否都合乎情理。

#link("http://savannah.nongnu.org/cgi-bin/viewcvs/sunterlib/sunterlib/scsh/treaps/")[Scheme Untergrund Library 中的树堆]

#link("https://okmij.org/ftp/Scheme/treap-post.txt")[一篇宣布发布树堆的 USENET 文章]（已收入本文集的《优先队列与树堆：效率和复杂度证明》）（纯文本文件）

#link("https://okmij.org/ftp/Scheme/priority-queue.txt")[一篇力荐用树堆来高效地实现优先队列的 USENET 文章]（已收入本文集的《优先队列与树堆：效率和复杂度证明》）（纯文本文件）

R. Seidel and C. R. Aragon, #emph[Randomized Search Trees], Algorithmica, 16(4/5):464–497, 1996.

Stefan Nilsson, #emph[Treaps in Java], Dr. Dobb's Journal, July 1997, p. 40–44.

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）

=== 其他档案中的资料

“Treaps in Scheme”，1997 年 9 月 22 日星期一 17:07:47 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。

“#emph[Always] efficient priority queues”，1998 年 10 月 8 日星期四 19:22:50 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。

== 有序树（项）上的非线性匹配与高效的（循环）合一

两棵树中，有一棵（做匹配时）或两棵（做合一时）可以含有变量。变量名以下划线开头。名字只有一个下划线的变量是匿名的通配变量，跟 Prolog 里的那个一样。

匹配或合一的结果是一组从模式变量到项的绑定。我们把这一组绑定叫作“环境”（env）。在项重写的文献里，这样一组绑定通常称为“代换”。过程 `match-tree` 和 `unify-trees` 以初始环境为参数，返回所得的环境——使两棵树完全相同的代换。有了初始环境这个参数，用户就可以把已有的代换传进来，逐步匹配或合一一组项。不过，初始环境常常就是 `'()`。要是匹配或合一失败，这两个过程就返回 `#f`。

过程 `match-tree TREE1 TREE2 ENV -> ENV`

对两棵有序树做非线性匹配。`TREE1` 可以含有变量，甚至可以多次出现同一个变量。这个变量每次出现时都得匹配同一个项。变量匹配到的项记入环境。变量 `_` 是个例外，它匹配到的项从不记入环境。函数返回所得的环境，匹配失败则返回 `#f`。

过程 `unify-trees TREE1 TREE2 ENV -> ENV`

合一两棵有序树。两棵树都可以含有变量（同一个变量可以出现多次）。合一算法能找出循环代换。调用 `unify-trees` 之后，往往还得调用下面的 `normalize-subst`。把合一分成两步是为了效率。假如我们只想知道两个项能否合一，便用不着再应用 `normalize-subst`。

过程 `normalize-subst ENVI ACCEPT-CYCLIC? -> (ENVO | #f)`

`ENVI` 是 `unify-trees` 返回的一组绑定。粗略地说，`ENVO` 是 `ENVI` 的传递闭包。假如 `ENVI` 无环，那么 `ENVO` 就是把 `ENVI` 与自身反复复合所得的不动点。假如标志 `ACCEPT-CYCLIC?` 为 `#f` 而 `ENVI` 有环，我们就返回 `#f`。假如 `ACCEPT-CYCLIC?` 为 `#t`，我们总是返回环境，其中可能含有递归绑定和相互递归的绑定。把标志 `ACCEPT-CYCLIC?` 置为 `#f`，实际上就启用了#emph[出现检查]。为了效率，许多 Prolog 系统索性省去了出现检查，参见 #link("http://citeseer.nj.nec.com/laboratory01sicstus.html")[SICStus Prolog Manual]#footnote[译注　原文误作 SICTus。] 第 50 页。手册上说，合一时不做出现检查，虽错却实用。可是在我们的算法里，循环合一和无环合一的时间复杂度和空间复杂度完全一样。做出现检查（给 `ACCEPT-CYCLIC?` 传 `#f`）#emph[丝毫]不增加开销。

源代码里有详尽的解释和大量的测试。测试用例特意选了一些病态的项。教科书上常见的合一算法（Robinson 于 1965 年提出的递归下降加代换复合）碰到这些项，所需的时间和空间都会呈指数增长。我们的算法所需的空间仍是线性的。由于我们把绑定存在关联表里，用 `assq` 查找绑定，一般说来不能指望有线性的时间复杂度（虽说在许多情形下，包括一些病态情形，我们确实做到了）。把绑定存在散列表里可以降低时间复杂度。

我们的算法似乎与 Gerard Huet 的线性合一算法有几分相像。后者的出发点很不一样：把方程改写成典范形式。从某种意义上说，我们的 `unify-trees` 生成方程，`normalize-subst` 则用 `O(n)` 次迭代把这些方程强正规化。

=== 版本

当前版本为 3.0，2003 年 7 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/tree-unif.scm")[`tree-unif.scm`]（30K） \
上述三个过程和辅助函数的完整源代码，附有注释。代码里还有一大套匹配与合一的测试。

#link("https://okmij.org/ftp/Scheme/PostL-paper.html")[用于代码生成的应用序项重写系统及其终止性分析]（已收入本文集的《用于代码生成的应用序项重写系统及其终止性分析》）：生成高效的中值滤波器 \
项匹配和合一算法的一个应用。

#link("https://okmij.org/ftp/Scheme/tree-unif.txt")[`tree-unif.txt`]（已收入本文集的《高效的（循环）项合一》） \
“\[ANN\] Efficient (cyclic) unification”，2003 年 7 月 7 日星期一 13:14:28 -0700 贴在新闻组 `comp.lang.scheme` 上的文章。

=== 所需的软件

#link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）

== 数据库接口

=== 一件地道的 Scheme 式 SQL 工具

用脚本驱动 SQL 用户前端，给 Scheme 与数据库提供一个接口。一个主要的过程是：

`DB1:fold-left PROC INITIAL-SEED QUERY-OBJECT`

通过默认的数据库连接向数据库提交 `QUERY-OBJECT`。（在这个实现中，`QUERY-OBJECT` 是一张表，由组成一条 SQL 语句的各个片段按逆序排成，不带末尾的分号。）

`PROC` 是一个过程，参数为 `SEED COL COL ...`。过程 `PROC` 接受 `1+n` 个参数，其中 `n` 是查询所得的表的列数。过程 `PROC` 必须返回两个值：`CONTINUE? NEW-SEED`。

执行查询，依次对返回的每一行应用 `PROC`。第一次调用 `PROC` 时，第一个参数是 `INITIAL-SEED`。以后每次调用 `PROC`，第一个参数都是上次调用 `PROC` 所得的 `NEW-SEED`。`PROC` 返回的 `CONTINUE?` 是提前终止的标志。要是返回的这个标志为 `#f`，便跳过余下的所有 `PROC` 应用，`DB1:fold-left` 随即结束。函数 `DB1:fold-left` 返回最后一次调用 `PROC` 所得的 `NEW-SEED`。假如查询一行也没得到，`DB1:fold-left` 就返回 `INITIAL-SEED`。

可见，撇开提前终止这一点，`DB1:fold-left` 就是序列上的左 fold。

接口定义了 SQL 的一个基于 S 表达式的“变种”，用来构造 `QUERY-OBJECT`。它支持整个 SQL92。

上面的过程还有几个小变种，针对常见的特殊情形做过优化：`DB1:for-singleton`、`DB1:assoc-val`、`DB:imperative-stmt`。代码可以支持数据库连接池。各个接口在源代码中都有完整的说明。

==== 版本

当前版本为 2.7，2003 年 5 月 10 日。

==== 参考文献

#link("https://okmij.org/ftp/Scheme/lib/db-util1.scm")[`db-util1.scm`]（23K） \
enumerator 以及 S 表达式版 SQL 的“解释器”的实现。后者把 S 表达式翻译成 SQL 代码串，这一部分与数据库无关。

#link("https://okmij.org/ftp/Scheme/db-util.scm")[`db-util.scm`]（12K） \
低层接口的源代码。开头的注释说明接口，并解释实现上的技术细节。

#link("https://okmij.org/ftp/Scheme/tests/vdb-util.scm")[`vdb-util.scm`]（7K） \
高层包装函数的检验用例，测试从基于 S 表达式的领域专用语言生成 SQL。这些测试无需连接数据库。

#link("https://okmij.org/ftp/Scheme/tests/vdbaccess.scm")[`vdbaccess.scm`]（4K） \
低层的检验和验证代码。它检查#emph[所有]的 `DB:` 方法，看看它们是否都能工作，结果是否都合乎情理。

与平台无关的高阶分布式 SQL 数据库接口：最原始而又近乎通用的数据库接口 \
首次发布这件工具时的公告，并说明怎样跨网络用脚本驱动 SQL。

#link("https://okmij.org/ftp/Haskell/Iteratee/index.html#enumerator-stream")[走向最好的汇集遍历接口]（已收入本文集的《增量的多层输入处理与汇集枚举》） \
`DB1:fold-left` 接口在理论上和实践上的根据。

==== 所需的软件

- #link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）
- #link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）
- #link("https://okmij.org/ftp/Communications.html#sh-agents")[脚本工具 `exec_with_piped`]（已收入本文集的《通信》）

=== 最原始而又近乎通用的数据库接口

用脚本驱动 SQL 用户前端，给 Scheme 与数据库提供一个接口。最寒酸的穷人方案以 Illustra 关系数据库管理系统为例来演示。阔气一点的接口则在 Scheme 内部用脚本驱动 SQL 解释器，走的是货真价实的客户机—服务器路子，我们用 Informix 7.2 On-Line 来展示。

==== 版本

当前版本为 1.2，1997 年 10 月 31 日。

==== 参考文献

#link("https://okmij.org/ftp/Scheme/prim-db-intf.scm")[`prim-db-intf.scm`]（3K）

#link("https://okmij.org/ftp/Scheme/prim-db-intf.txt")[一篇解释这个办法的 USENET 文章]（已收入本文集的《Scheme 的数据库接口》）（纯文本文件）

#link("https://okmij.org/ftp/Scheme/db-interface.txt")[另一篇 USENET 文章，解释怎样让脚本跨网络工作]（已收入本文集的《Scheme 的数据库接口》）（纯文本文件）

==== 所需的软件

- #link("https://okmij.org/ftp/Scheme/util.html#myenv")[我自己的标准前奏]（已收入本文集的《Scheme 实用函数》）
- #link("https://okmij.org/ftp/Scheme/parsing.html")[输入解析原语]（已收入本文集的《理清输入流》）
- #link("https://okmij.org/ftp/Communications.html#sh-agents")[脚本工具 `exec_with_piped`]（已收入本文集的《通信》）

==== 其他档案中的资料

“The most primitive and nearly universal database interface”，1997 年 10 月 31 日星期五 18:56:18 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。

“Platform-independent higher-order distributed SQL database interface”，1998 年 11 月 15 日星期日 22:05:14 GMT 贴在新闻组 `comp.lang.scheme`、`comp.lang.lisp`、`comp.databases` 上的文章。

== 纯函数式面向对象系统

这段代码实现了一个没有类、以委托为基础的面向对象系统，类似于 Self 或 JavaScript 中的系统。这是个完备的面向对象系统，有封装、对象同一性、继承和多态。它又是个纯函数式系统，下面的代码里#emph[连一次]赋值或别的变更也没有。

要判定两个对象是否同一，就把谓词 `eq?` 应用到它们响应 `identity` 消息所得的结果上。`set-x` 方法返回一个状态更新了的对象，但其同一性与原对象相同。在某种意义上，状态变了的对象是原对象的“孩子”。难怪这个面向对象系统里“变更”和继承的实现如此相像。

=== 版本

当前版本为 1.2，2000 年 2 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/pure-oo-system.scm")[`pure-oo-system.scm`]（6K） \
源代码，附有注释和用作说明的测试。

#link("https://okmij.org/ftp/Scheme/oop-in-fp.txt")[一篇 USENET 文章]（已收入本文集的《函数式语言中的面向对象，以及指针即闭包》）（纯文本文件） \
讨论在非纯和纯的函数式语言里，怎样把对象实现为函数（闭包）。

=== 其他档案中的资料

“Re: FP, OO and relations. Does anyone trump the others?”，1999 年 12 月 29 日星期三 05:13:58 GMT 贴在新闻组 `comp.lang.smalltalk`、`comp.lang.functional`、`comp.lang.scheme` 上的文章。

== 一个实用的 lambda 演算器

这个演算器实现了带#emph[快捷方式]的无类型 lambda 演算的正规序求值器。快捷方式是一些特别指定的常量，各代表一个项。要对含有某个快捷方式的项求值，得先声明这个快捷方式的符号与哪个项相关联。声明一个快捷方式并不会对相应的项求值。因此，这个项里可以含有别的快捷方式，甚至可以含有尚未定义的快捷方式。有了快捷方式，用 lambda 演算编起程序来就方便多了。

这个 lambda 演算器除了接受待归约的项之外，还接受一组#emph[命令]，用起来就更方便了。用命令可以定义新的快捷方式，打开跟踪以查看每一步归约，在模 α 转换的意义下比较两个项，打印出所有已经定义的快捷方式和求值标志，等等。待求值的项和命令可以在读入—求值—打印循环（REPL）的“提示符”下输入，也可以用一条特别的命令从文件里“包含”进来。

=== 例子

先定义几个快捷方式：

```scheme
(X Define %c0 (L f (L x x)))                     ; Church 数 0
(X Define %succ (L c (L f (L x (f (c f x))))))   ; 后继
(X Define* %c1 (%succ %c0))
(X Define* %c2 (%succ %c1))
(X Define %add (L c (L d (L f (L x (c f (d f x))))))) ; 两个数相加
(X Define %mul (L c (L d (L f (c (d f))))))           ; 乘法
```

`(%add %c1 %c2)`

REPL 归约这个项，打印出答案 `(L f (L x (f (f (f x)))))`。

```scheme
(X equal? (%succ %c0) %c1)
(X equal?* (%succ %c0) %c1)
```

REPL 执行上面这两条#emph[命令]，打印出的答案分别是 `#f` 和 `#t`。第二条命令先归约两个项，再作比较。

这一切看起来未免太像 Scheme 了。不过，请试试下面两个项：`(%mul %c1 e)` 和 `(%mul %c0 e)`。求值器把第一项归约为 `e`，把第二项归约为 `(L f (L x x))`，也就是 `%c0`。得强调一下，在这两个项里，`e` 都是自由变量。所以我们大可以把求值的结果当作一个证明：左乘 1 使项 `e` 原封不动，左乘零则得零——对#emph[所有]的项都成立！这是一个#emph[代数]结果，清楚地说明了 lambda 演算在逻辑和定理证明系统中的用处。反过来，不妨让 `e` 做个未绑定的变量，在 Scheme 里对 `(* 1 e)` 求值试试！

演算器源代码开头的注释解释了以下几者的区别：像 Scheme 这样的按值调用求值器，应用序 lambda 演算器，像 Scheme 的宏展开器这样的正规序求值器，以及这里的正规序 lambda 演算器。

=== 平台

这个软件包在 Gambit-C 3.0、SCM 5d2 和 Bigloo 2.2b 上测试过。

=== 版本

当前版本为 1.1，2001 年 3 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/lambda-calc.scm")[`lambda-calc.scm`]（28K） \
注释详尽的源代码。

#link("https://okmij.org/ftp/Scheme/lambda-arithm-basic.scm")[`lambda-arithm-basic.scm`]（3K） \
最常用的一些快捷方式的定义，如 `%true`、`%false`、`%Y`、`%c0`、`%c1` 和另外几个 Church 数，以及加法、乘法、乘方和判零的抽象。文件里还有一些测试，借以说明演算器的本领。

#link("https://okmij.org/ftp/Computation/lambda-calc.html")[Lambda 演算与 lambda 演算器]（已收入本文集） \
介绍其他演算器，并举例说明怎样用这些演算器解决 lambda 演算中的问题。

== 读入时应用：值与代码的构造子

读入时应用是 Scheme 值的一种可扩展的外部表示。它类似于 Smalltalk 的对象序列化和 Common Lisp 的读入宏 `#.` 与 `#S()`。这里提议的 `#,` 形式可以在读入时构造任意的值，#emph[包括]表示待编译或解释的代码的 S 表达式。有些值，比如端口和记录，不便写出来，便可以用 `#,` 形式表示。有些标准的 Scheme 值，其典范记法过于烦琐（如 `pi`、`log2`），或依赖于编译器选项，或因其他缘故而不合用，也可以用读入时应用来表示。此外，仿照 SRFI-0 和 Common Lisp 的特性表达式（读入宏 `#+` 和 `#-`），还可以拿 `#,` 形式来做条件编译。

=== 例子

标准 Scheme 数据类型和其他#emph[值]的另一种打印表示：

```scheme
(define-reader-ctor '+ +)
(with-input-from-string "#,(+ 1 2)" read) ==> 3
```

结构（记录）的可读入表示：

```scheme
(define-reader-ctor 'my-vector
  (lambda x (apply vector (cons 'my-vector-tag x))))
(with-input-from-string
  "#,(my-vector #,(my-vector #,(+ 9 -4)))" read) ==>
    '#(my-vector-tag #(my-vector-tag 5))
```

用 `#,` 记法表示同质向量（按 SRFI-4 的规定）：

```scheme
(define-reader-ctor 'f32 f32vector)
(with-input-from-string "#,(f32 1.0 2.0 3.0)" read) ==>
    一个含三个元素的同质 f32 向量
```

“复杂”数据类型（如#emph[端口]）的外部表示#footnote[译注　原文下面的例子末尾少了一个右括号，这里补上了。]：

```scheme
(define-reader-ctor 'file open-input-file)
(with-input-from-string "#,(file \"/tmp/a\")"
  (lambda () (read-char (read))))
```

这就会返回文件 `/tmp/a` 的第一个字符。

把 SRFI-0 的 `cond-expand` 构造写成读入时应用：

```
printing cond-expanded code from SRFI-0, example 1...
  #,(cond-expand
      ((and srfi-1 srfi-10) (write 1))
       ((or srfi-1 srfi-10) (write 2))
       (else))

  when features (srfi-1) are defined: (begin (write 2))
  when features (srfi-10) are defined: (begin (write 2))
  when features (srfi-1 srfi-10) are defined: (begin (write 1))
  when features (srfi-2) are defined: (begin)
```

模拟 Common Lisp 的 `#+` 和 `#-`，具体说来，模拟 ANSI Common Lisp 标准 X3.226 第 24.1.2.1.1 节中特性表达式的例子。

```
interpreting a string:
  (cons #,(cond-expand (lispm "Spice") (spice "foo")
    ((not (or lispm spice)) 7)) 'x)

  when features (spice perq) are defined: ("foo" . x)
  when features (lispm) are defined: ("Spice" . x)
  when features (srfi-10) are defined: (7 . x)
```

读入时应用的提案已作为 SRFI 提交，题为“`#,` external form: applying a value/code constructor at read time”。

=== 版本

当前版本为 1.1，1999 年 7 月 4 日。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/read-apply.scm")[`read-apply.scm`]（10K） \
参考实现的源代码，附有注释。

#link("https://okmij.org/ftp/Scheme/vread-apply.scm")[`vread-apply.scm`]（4K） \
检验代码，开头的注释说明怎样运行。这段代码还检查 `#,` 形式中的语法和语义错误能否被正确地检测出来并报告。

#link("https://okmij.org/ftp/Scheme/read-time-apply.txt")[一篇 USENET 文章]（已收入本文集的《读时应用，以及用它实现的 cond-expand》）（纯文本文件） \
讨论读入构造子、读入时应用以及它们的实现。

#link("https://okmij.org/ftp/Scheme/cond-expand.scm")[`cond-expand.scm`]（3K） \
把 SRFI-0 的 `cond-expand` 构造实现为读入时应用。

#link("https://okmij.org/ftp/Scheme/vcond-expand.scm")[`vcond-expand.scm`]（3K） \
检验代码，特意用了 ANSI Common Lisp 标准 X3.226 第 24.1.2.1.1 节中特性表达式的例子。

#link("https://okmij.org/ftp/Scheme/cond-expand.txt")[一篇 USENET 文章]（已收入本文集的《读时应用，以及用它实现的 cond-expand》）（纯文本文件） \
讲 `#+`/`#-`、SRFI-0、SRFI-7 以及 Scheme 的条件编译与读入时应用的关系。

=== 其他档案中的资料

“Announce: Read-time #emph[apply] and its usual and unusual applications”，1999 年 7 月 5 日星期一 17:28:37 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。

“SRFI-0 and `#+`/`#-` "clones" as read-time applications”，1999 年 7 月 16 日星期五 20:15:50 GMT 贴在新闻组 `comp.lang.scheme` 上的文章。

#link("http://srfi.schemers.org/srfi-0/srfi-0.html")[SRFI-0]，“Feature-based conditional expansion construct”

24.1.2.1 Feature Expressions, ANSI Common Lisp standard, X3.226
