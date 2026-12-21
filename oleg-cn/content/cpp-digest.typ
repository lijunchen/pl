#import "../common.typ": *

= C++ 帖子选集 <oleg-cpp-digest>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/")[Digest of C++ posts]（页面标题 C++ posts），作者最后更新于 2007 年 1 月 1 日。]

#strong[目录]

+ #link("https://okmij.org/ftp/Computation/Subtyping/")[C++ 中子类化的问题与解决办法、谓词类和不用赋值的程序设计]（另有一组文档，已收入本文集的《子类型、子类化与 OOP 的麻烦》）
+ #link("https://okmij.org/ftp/cpp-digest/#lambda-abstr")[C++ 中真正的 lambda 抽象]
+ #link("https://okmij.org/ftp/cpp-digest/Functional-Cpp.html")[C++ 中的函数式风格：闭包、晚绑定和 lambda 抽象]（另文）
+ #link("https://okmij.org/ftp/cpp-digest/#term-rewriting")[把 C++ 编译器当作类型项重写引擎]
+ #link("https://okmij.org/ftp/cpp-digest/poly-list.html")[ANSI C 中不用强制类型转换的全称多态表]（另文）
+ #link("https://okmij.org/ftp/cpp-digest/#devstyle")[软件开发能不能超越微软的风格？]
+ #link("https://okmij.org/ftp/cpp-digest/#FBCSolution")[脆弱基类问题的一种解法]
+ #link("https://okmij.org/ftp/cpp-digest/#worder-fsm")[以有限自动机的风格写程序]
+ #link("https://okmij.org/ftp/cpp-digest/#iostream")[`<iostream>` 的一个简单实现]
+ #link("https://okmij.org/ftp/cpp-digest/#cpp-not-fit")[为什么 C++ 不太适合 GUI 程序设计]
+ #link("https://okmij.org/ftp/cpp-digest/#keyword-args")[C++ 函数的关键字参数]
+ #link("https://okmij.org/ftp/cpp-digest/#pointer-closure")[把指针看作闭包]
+ #link("https://okmij.org/ftp/cpp-digest/#computable-include")[拿 C 预处理器玩点 Scheme 的花样：#strong[可计算的] `#include`]
+ #link("https://okmij.org/ftp/cpp-digest/#sched")[安排国际象棋锦标赛的赛程：虽难，却办得到]
+ Speaking in Iostreams-ese，C/C++ Users Journal，第 15 卷第 5 期，1997 年 5 月，第 47–55 页
+ #link("https://okmij.org/ftp/cpp-digest/#type_conv_magic")[把 MacOS 的数据结构透明地纳入 C++]
+ #link("https://okmij.org/ftp/cpp-digest/#opaque-variables")[类中的不透明基类与变量：权宜之计、建议和梦想]
+ #link("https://okmij.org/ftp/cpp-digest/#class-method-ptrs")[指向类方法的指针：怎样取得、保存和使用（一个小花招）]
+ #link("https://okmij.org/ftp/cpp-digest/#nested-func")[在局部上下文中迭代的妙法，C++ 中的嵌套函数]
  - C++ 中的局部过程与自然迭代器（一个荒唐的例子）
+ #link("https://okmij.org/ftp/cpp-digest/#circle-in-clouds")[在云中#emph[虚拟地]盘旋（附 C++ 源代码）]
+ #link("https://okmij.org/ftp/cpp-digest/#toy-OS")[C++ #strong[的确]适合写操作系统内核。这里有个例子。]
+ #link("https://okmij.org/ftp/cpp-digest/#lynx_fsm")[用高级有限自动机做一个简单的 HTML 格式化器]

以下是若干软件包的发布消息和介绍，详见各软件包相应的文档。

+ #link("https://okmij.org/ftp/Communications.html#cpp.advio")[`c++advio`——可移植的二进制数据处理与压缩]
+ #link("https://okmij.org/ftp/Graphics.html#cpp.improc")[`grayimage_classlib`]
+ #link("https://okmij.org/ftp/Communications.html#tcp-relay")[用有限自动机异步转发 TCP 分组（一个小例子）]
+ #link("https://okmij.org/ftp/NumMath.html#cpp.linalg")[扩充了的 `LinAlg.shar` 中（惰性的）#strong[SVD] 许诺给你一个矩阵]

== 软件开发能不能超越#emph[微软]的风格？

在 MacHack'96（The 11th Annual Conference for Leading Edge Developers）上发表的一篇论文和所作的一场报告。

=== 摘要

用 C++ 和 C 写出安全、快速而又#emph[漂亮]的代码。本文从一个不同寻常的角度，同时着眼于安全#strong[和]性能，讨论对汇集的顺序访问（相对于随机访问）、指针与引用、函数类、纳入、临时对象和临时类。

本文介绍了几种高效而强有力（却鲜为人知）的模式，能使代码安全又整洁：精确瞄准目标的指针、嵌套函数、惰性对象、偷走对象的主体、自然迭代器。几个有好有坏的代码片段，显出了精心编写代码的好处。

=== 关键词

风格、C++、迭代器、惰性对象、模式

=== 参考文献

#link("https://okmij.org/ftp/cpp-digest/MacHack96/MH96Paper.pdf")[论文]（`.pdf`，100K）

#link("https://okmij.org/ftp/cpp-digest/MacHack96/")[报告本身] \
补充了论文，又不重复它。

== 脆弱基类问题的一种解法

给类层次结构中的一个基类添上新的数据成员，覆盖虚方法，甚至添上新的虚函数，我们照样可以不必重新构建整个层次结构。类派生树上相当长的一枝都可以免去重新编译。

这种技术要求我们在构造层次结构时遵守一定的规矩。好处是它保证了，要让对基类的修改生效，只须重新编译最顶层的那个类。层次结构的其余部分（也许已经编译成一组各自独立的库）可以照旧使用。

不妨自己试试，构建、再“升级”#link("https://okmij.org/ftp/packages/FBCSolution.tar.gz")[`FBCSolution.tar.gz`] 中用作例子的“库”和目标程序，#emph[不]重新编译它们。详情见 #link("https://okmij.org/ftp/cpp-digest/FBCSolution.txt")[README 文件]。

1997 年 6 月 27 日

== C++ 中#emph[真正的] lambda 抽象

下面这段代码不言自明。它可不是玩具：这段代码取自实际在用的程序，是线性代数与优化类库 LinAlg 的一部分。这段代码用来验证我实现的 Brent 求根算法确实管用：

```cpp
   main(void)
   {
     printf("\n\n\t\tTesting Brent's root finder\n\n");
     MakeTestFunction("cos(x)-x",
         Lambda((const double x),double,return cos(x)-x)) fcos;
     fcos.run(-1.0,3.0,0.739085133);

     MakeTestFunction("x^3 - 2*x - 5, from the Forsythe book",
         Lambda((const double x),double,
         return (sqr(x)-2)*x - 5))().run(2.0,3.0,2.0945514815);
   }
```

这段代码符合 C++ 标准，用 gcc 2.8.1 和 Visual C++ 5.0 都能编译通过，也都能成功运行。

代码的最后三行组成一个表达式。这个表达式创建了几个“匿名”对象，用过之后就把它们销毁。`MakeTestFunction()` 的第一个参数是测试用例的标题，第二个参数则是测试体本身，写成一个匿名函数：一个货真价实的 lambda 抽象。整个 `MakeTestFunction` 子句的意思很明显，就是定义一个测试用例的#emph[数据类型]，随后将其实例化并运行。

`Lambda()` 宏确实造出了一个没有名字的“体”（函数对象），名字可以稍后再添上——“绑定到”它上面。

把上面的 C++ 代码和等价的 Scheme 代码比较一下：

```scheme
(define fcos (make-test "cos(x)-x" (lambda (x) (- (cos x) x))))
```

或者和 e-lisp 代码比较一下：

```lisp
   (defun fcos (lwb upb expected-result) "testing cos(x)-x"
    (do-test lwb upb expected-result (lambda (x) (- (cos x) x))))
```

=== 参考文献

#link("https://okmij.org/ftp/packages/vzeroin.cc")[原来的源代码]（`.cc`，2K） \
揭示了 `Lambda` 究竟是什么。

#link("https://okmij.org/ftp/NumMath.html#cpp.linalg")[Basic Linear Algebra and Optimization classlib] \
上面那段代码就出自这个类库。要编译并运行这个例子，需要这个软件包（其实只要其中几个文件）。

#link("https://okmij.org/ftp/cpp-digest/Functional-Cpp.html")[Functional Style in C++: Closures, Late Binding, and Lambda Abstractions] \
ICFP'98 上的海报展示，还演示了用 C++ 做函数式程序设计的另外几个要素。

#link("https://okmij.org/ftp/cpp-digest/Lambda-CPP-more.html")[Lambda abstractions in C++ vs. Scheme] \
又举了四个例子，说明 C++ 中的 lambda 表达式、闭包和柯里化。

== 把指针看作闭包

C 的指针和响应 `ref` 与 `set` 消息的 Scheme 闭包之间有着深刻的联系。因此，我们可以在 Scheme 中精确地模拟 `&` 的语义。也可以说，C 有一种受限的闭包。

下面提到的文章把两段 C 代码几乎逐字地改写成 Scheme，借此说明这种联系。C 的例子借助指针，让被调用的函数能够共享和变更调用者的局部变量。

例如，下面这段 C 代码

```c
     void modify(int ** p, int * py)
     {
       **p = *py * *py;
       *p = py;
     }
```

换成 Scheme 就是

```scheme
     (define (modify p py)
       ((*= (* p)) (* (* py) (* py)))
       ((*= p) py)
     )
```

很容易就能推广这一手法，使它也容许指针算术。

=== 参考文献

一篇 USENET 文章 #link("https://okmij.org/ftp/Scheme/pointer-as-closure.txt")[C pointer \<-\> Scheme closure: how to emulate & in Scheme]（纯文本文件） \
发表于 comp.lang.scheme 新闻组，2002 年 2 月 26 日（星期二）15:01:31 -0800。

Usenet 上的讨论 Why can't mutation be expressed mathematically?? \
2001 年 10 月 1 日至 10 月 5 日的一个子话题。

== `<iostream>` 的一个简单实现

在 BeOS PR1 下，用 Metrowerk 的 C++ 开发环境，要用 C++ 的 `iostream` 设施颇为困难：就连简简单单的 `{ cout << "Hello, world" << endl; }` 都会构建出一个#emph[超过 64K] 的可执行文件。

这个 #link("https://okmij.org/ftp/packages/iostream.h")[`"iostream.h"`] 补救了这个问题：#emph[单这一个文件]就实现了 `iostream` 常用功能中的大部分。也就是说，你的代码里尽可以有这样的几行：

```cpp
     int d; double f;
     cout << "Enter two numbers" << endl; cin >> d >> f;
     cout << "The numbers are " << d << " and " << f << endl;
```

只要包含这个 `iostream.h`，你的代码就能编译、能运行，一点儿也用不着改。

1996 年 12 月 13 日在一次 Be Dev Kitchen 上写成（花了 5 分钟）。

Speaking in Iostreams-ese 一文对这段代码有详细得多的介绍，所谈的背景也#emph[广泛得多]。文章刊于 C/C++ Users Journal，第 15 卷第 5 期，1997 年 5 月，第 47–55 页。

== C++ 函数的关键字参数

下面提到的文章谈的是在包括 C++ 在内的几种语言中实现函数的关键字参数。可以在运行时，也可以在编译时构造和查找一个 C++ 函数的参数“字典”。第一种解法相当直接，文章只略为提及。随后文章给出一个完整的例子，说明怎样完全在编译时完成这个“参数环境”的构造和变量的查找（见文章中段）。

=== 参考文献

#link("https://okmij.org/ftp/Scheme/keyword-arguments.txt")[一篇说明这一手法的 USENET 文章]（纯文本文件） \
试图相当一般地讨论关键字参数和默认参数，举了 Scheme、C++、Perl 和少许 Haskell 的例子。

#link("https://okmij.org/ftp/Communications.html#cpp.advio")[Advanced i/o and Arithmetic Compression classlib] \
除了输入输出和压缩代码之外，这个包还提供#emph[词汇表]，即带有动态“继承”路径的（多态或单态）字典。这些词汇表给出了运行时变量查找的一种实现。这个包的本领还不止于此：借助作用域和一般性各不相同的默认值，它能分层查找参数。

#link("https://okmij.org/ftp/Scheme/misc.html#keyword-args")[Database as-a (OO)P language] \
把变量查找看成在函数环境上做数据库查询的一个实例。

=== 其他存档

comp.lang.dylan、comp.lang.clos、comp.lang.scheme、comp.functional 新闻组 \
Implementing keyword and default arguments, function's resource database，发表于 1998 年 10 月 27 日（星期二）20:55:50 GMT。

== 为什么 C++ 不太适合 GUI 程序设计

我无意挑起一场圣战。这篇论文列出了 C++ 的几个恼人的麻烦，它们似乎是用 C++ 写 GUI 程序所固有的。我是在用一个 C++ 类库包装 XVT 的平台无关图形工具箱时遇到这些问题的。看起来，在许多基于事件和回调的系统里，这些陷阱和绕过它们的权宜之计都相当常见。

=== 参考文献

#link("https://okmij.org/ftp/cpp-digest/CPP-GUI-mismatch.html")[论文和报告] \
MacHack'95，The Tenth Annual Technical Conference for Leading Edge Developers，密歇根州 Southfield，1995 年 6 月 22–24 日。

MacHack'95 会刊：Proc. MacHack'95，Expotech Inc.，Grosse Pointe Park，MI，1995，第 68–70 页。

== 把 C++ 编译器当作表达力强的类型推断引擎

本文将说明，任何标准的 C++ 编译器都能处理代数数据类型、进行项概括和做类型算术。C++ #emph[编译器]充当了一个项重写引擎——一个以类型标识符为对象的无类型 lambda 演算解释器。发现有地方试图除以零并中止编译的，正是编译器——这时还没有构建出可执行文件，更不用说运行了。我们大量依赖模板的部分特化。这是 C++ 的一个标准特性，提供项概括以及多态类型的消解。本文中的代码用 egcs-2.91.66 和 g++ 2.95.2 编译器在 FreeBSD 和 Linux 上编译通过。

这个项重写引擎有点像表达式模板。不过，两者有重要的差别。表达式模板处理的是表示 C++ 表达式的项，例如 `a=b+2*c`，其中 `a`、`b` 和 `c` 是矩阵。表达式模板会把它重写为另一个表达式（或一串表达式），显式地遍历矩阵 `a`、`b` 和 `c` 的所有元素。因此，表达式模板操纵的变量，其类型——在上例中是 `Matrix`——已经知道了。本文的项重写引擎处理的是#emph[类型]和类型标识符。引擎重写的是类型构造子，而不是程序变量。引擎给出的结果是推断出的表达式的类型。

当然，项重写并非 C++ 独有。有人或许会说，Prolog、ML 或 Erlang 等别的语言更适合做这件事。不过，别忘了，做项重写的是 C++ #emph[编译器]，重写的是类型表达式。Prolog 和 Scheme 是具有潜在类型的（动态类型）语言，不适用于我们眼下讨论的静态类型推断。ML 和 Haskell 会做很精巧的类型推断，但它们的类型系统是可判定的。本文所演示的这种终极的静态类型化，需要表达力更强的类型系统。除了 C++，Cayenne 等有依赖类型的语言也能做到。不过，在当今的主要程序设计语言中，似乎只有 C++ 能够实现这种终极的静态类型系统，在#emph[编译时]对#emph[类型]进行十分一般的项重写。

=== 版本

当前版本为 2.5，2000 年 8 月 26 日。

=== 参考文献

#link("https://okmij.org/ftp/cpp-digest/lambda-interp.cc")[一份自足的源代码]（`.cc`，10K） \
其中有类型重写系统的推理规则，并演示了它们怎样工作。

#link("https://okmij.org/ftp/Computation/type-arithmetics.html")[Type Arithmetics: Computation based on the theory of types]（已收入本文集的《类型算术》） \
文章本身。

#link("https://okmij.org/ftp/cpp-digest/Functional-Cpp.html")[Functional Style in C++: Closures, Late Binding, and Lambda Abstractions]

== 拿 C 预处理器玩点 Scheme 的花样：#strong[可计算的] `#include`

这是一篇投给 Dr. Dobb's Journal 的文章的扩展摘要。

#strong[问题]

怎样让 C 预处理器根据用户用 `#define` 定义的一个符号，`#include` 不同的 `.h` 文件？一般说来，写代码的时候，还不知道这个符号所有可能的取值。

换句话说，怎样让预处理器在

```c
       #include "Foo.h"
```

里面把 `Foo` 换成 `Bar`？要知道，预处理器通常并不在 C 字符串里替换用 `#define` 定义的符号，更不用说替换 C 字符串的一部分，更不用说是 `#include` 的字符串了。

#strong[解法]

见#link("https://okmij.org/ftp/cpp-digest/computable-include.txt")[扩展摘要]。

== 安排国际象棋锦标赛的赛程：虽难，却办得到

……正如 Scheduling Algorithms and NP-Complete Problems 一文所示，Dr. Dobb's Journal，第 262 期，1997 年 2 月，第 107–109 页。

#link("https://okmij.org/ftp/packages/tournament-sched.c")[`tournament-sched.c`] 是文章里提到的完整代码。这段代码——运行在一台不起眼的 PDP-11 兼容机上——当真给好几次锦标赛实时安排过赛程。

承蒙 Phil Troy 指出，这个排赛程的问题实际上是一般图上的最小权完美匹配问题，已经有了高效的精确解法。这些解法都是 Edmonds 的最大权匹配算法（又叫带花树算法）的变种和改进。William Cook 和 André Rohe 发表在 INFORMS Journal on Computing 上的 Computing Minimum-Weight Perfect Matchings 一文，以及许多组合优化的书里，都有很好的介绍。

== 用高级有限自动机做一个简单的 HTML 格式化器

这是一段简单、自足的 C 代码，给 HTML 文档做类似 lynx 的粗略排版。这段代码引人注目的地方在于广泛使用了有限状态机。它的动作#emph[编译成了字节码]，而且还可以选择#emph[调用]一个新状态，而不只是转入该状态，因而还有机会 `return` 到调用它的状态。代码里有注释，开头的注释甚至嫌多了点。

=== 版本

当前版本为 1.1，1995 年 5 月。

=== 参考文献

#link("https://okmij.org/ftp/cpp-digest/lynx_fsm.README.txt")[README 文件]（纯文本文件）

#link("https://okmij.org/ftp/packages/lynx_fsm.shar.gz")[完整源代码]（`.shar.gz`，7K）

#link("https://okmij.org/ftp/cpp-digest/finite_automaton.txt")[Advanced Finite Automaton as a simple HTML formatter \[Crazy Example\]] \
发表于 comp.lang.c、comp.lang.c.moderated、comp.infosystems.www.misc 新闻组，1995 年 5 月 9 日（星期二）09:25:21 CDT。

== 以有限自动机的风格写程序

这里举例说明，像有限状态机这样抽象的东西，当真可以用来做平常的程序设计工作。

这段 C 代码是个简单的过滤器，把输入流里的单词逐个打印出来，略去 C 风格的注释。听起来简单极了，等你真的动手写写看。别忘了，它得能处理空行、行首和行尾的空格，还得对付这样的圈套：

```
    e*/**// /* aaa
      /*   ****a/ //// *
    /   */  */
```

假如你已经按传统的风格写出了代码，不妨和下面用有限状态机写的比较一下。

=== 版本

当前版本为 1.2，2002 年 10 月 25 日。

=== 参考文献

#link("https://okmij.org/ftp/packages/sample_fsm.c")[本站的完整源代码]（`.c`，3K）

== #link("https://okmij.org/ftp/cpp-digest/type_conv_magic.txt")[把 MacOS 的数据结构透明地纳入 C++]

关键词：Pascal 字符串、Rectangle、C++、类库 \
日期：1994 年 5 月 31 日（星期二）09:30:42 CDT \
新闻组：comp.sys.mac.programmer

在 C++ 中，把一个 `(char *)` 神奇地转换成 Pascal 字符串。还附带几个小花招，说明怎样把 QuickDraw 的一些数据结构封装成类，让原生的 QuickDraw 函数把这些打扮过的对象当成自家的（神奇之处就在这里）。

== #link("https://okmij.org/ftp/cpp-digest/opaque.txt")[类中的不透明基类与变量：权宜之计、建议和梦想]

摘要：模拟不透明的私有变量和基类 \
关键词：不透明的类变量、不透明的基类、权宜之计与模拟 \
日期：1994 年 6 月 14 日（星期二）11:00:22 CDT \
新闻组：comp.lang.c++

== #link("https://okmij.org/ftp/cpp-digest/class_method_ptrs.txt")[指向类方法的指针：怎样取得、保存和使用（一个小花招）]

摘要：不按规定、却更合乎传统地用方法指针 \
关键词：类方法指针、函数指针、调用分派 \
日期：1994 年 8 月 9 日（星期二）10:43:35 CDT \
新闻组：comp.lang.c++

== #link("https://okmij.org/ftp/cpp-digest/nested_func.txt")[在局部上下文中迭代的妙法，C++ 中的嵌套函数]

摘要：在动作函数的局部上下文中使用它的 `foreach()` 迭代器 \
关键词：嵌套函数、局部环境、局部类、迭代器 \
日期：1994 年 12 月 6 日（星期二）08:49:28 CST \
新闻组：comp.lang.c++

简而言之，这篇帖子谈的是写出十分一般的 `foreach()` 式迭代器的一种办法。迭代器在被迭代函数自己的（局部）环境里调用它，#emph[用不着]强制转换成 `(void *)` 再转回来，#emph[不会]引起名字冲突，也#emph[用不着]暴露私有部分。

=== #link("https://okmij.org/ftp/cpp-digest/more_nested_func.txt")[C++ 中的局部过程与自然迭代器（一个荒唐的例子）]

摘要：从 `grayimage_classlib` 里摘出的一段代码，展示了“嵌套的”C++ 函数（而且#emph[为数甚多]） \
关键词：嵌套函数、迭代器、闭包、C++、屏幕外图像 \
日期：1995 年 9 月 7 日（星期四）10:27:59 CDT \
新闻组：comp.sys.mac.programmer.tools、comp.sys.mac.programmer.misc

一段完整的代码，里面 C++ 函数稀奇古怪地嵌套了#emph[好几层]。这段 C++ 代码颇有点 LISP 的味道。

== #link("https://okmij.org/ftp/cpp-digest/circle-in-clouds.txt")[在云中#emph[虚拟地]盘旋（附 C++ 源代码）]

摘要：发布消息，一个简单的虚拟现实应用程序和它的 C++ 源代码已经上传 \
关键词：体素三维绘制、可视化、动画、高程图、平移 \
日期：1995 年 12 月 8 日（星期五）09:44:19 CST \
新闻组：rec.games.programmer、comp.lang.c++、comp.sys.mac.programmer.games

介绍上一个飞行版本的旧文（1994 年 7 月 20 日）#link("https://okmij.org/ftp/cpp-digest/flight_thru_clouds.txt")[Simple virtual reality thing - flight thru clouds (w/ C++ source)] 今天仍值得一看。

== #link("https://okmij.org/ftp/cpp-digest/toy_OS.txt")[C++ #strong[的确]适合写操作系统内核。这里有个例子。]

摘要：发布消息，完全用 C++ 写成的 `toy_OS` \
关键词：操作系统内核、系统程序设计、线程、多进程 \
日期：1994 年 9 月 13 日（星期二）09:43:22 CDT \
新闻组：comp.lang.c++
