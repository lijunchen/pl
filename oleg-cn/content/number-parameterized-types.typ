#import "../common.typ": *

= 以数为参数的类型 <oleg-number-parameterized-types>

#note[原文：#link("https://okmij.org/ftp/Haskell/number-parameterized-types.html")[Number-parameterized types]，作者最后更新于 2015 年 8 月 9 日。]

#note[相关文章：本文集所收的《类型算术》。原页面的目录还链接了 #link("https://okmij.org/ftp/Haskell/TypeClass.html#peano-arithm")[Complete arithmetic on unary type-level numerals]（已收入本文集的《拓展类型类》）：一进制类型层面数码上的完整算术，包括对数、n 次方根和阶乘的逆。]

== 类型中的十进制数

［论文摘要］\
本文讲述如何在实际编程中使用以数为参数的类型：例如，以数组大小为参数的数组类型，或以模数为参数的模群类型 `Zn`。比如，试图把两个模数不同的整数相加，应当导致编译时错误，并给出清晰的错误消息。以数为参数的类型让程序员能通过类型捕捉更多的不变式，消除一些运行时检查。

我们回顾了数值参数的几种编码，但集中讨论用幻影类型表示的#emph[十进制]数字序列。有了十进制编码，用以数为参数的类型编程就方便了，错误消息也更易理解。我们实现了以十进制数为参数的类型上的算术，这让我们能静态地对数组拼接这样的操作作类型检查。

我们把自己的方法与 Matthias Blume 在 SML 中的幻影类型编程、Hongwei Xi 的实用依赖类型系统、Pascal 和 C 中静态大小的数组与泛型数组、面向数组的语言中的形状推断，以及 C++ 模板元编程作了比较。

总之，我们演示了一个类似依赖类型的实用系统，它只是一个 Haskell 库。以数为参数的类型的基础部分是用 Haskell98 写的。

=== 版本

当前版本为 2005 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/number-parameterized-types.pdf")[`number-parameterized-types.pdf`]（124K） \
Number-parameterized types \
_The Monad.Reader._ IssueFive. Oct 2nd, 2005 \
#link("http://www.haskell.org/haskellwiki/The_Monad.Reader/Issue5/Number_Param_Types")

#link("https://okmij.org/ftp/Haskell/number-param-vector-code.tar.gz")[`number-param-vector-code.tar.gz`]（10K） \
论文附带的源代码

== 二进制类型算术：从加法到最大公约数

我们介绍一个类型层面的 Haskell 库，它在自然数 #emph[kind] 上实现任意精度的二进制算术。这个库支持加法/减法、前驱/后继、乘法/除法、exp2、所有的比较、最大公约数和最大值。库的核心是多模式的三元#emph[关系] `Add` 和 `Mul`，其中#emph[任意]两个参数决定第三个。这样的关系特别适合规定计算上的静态算术约束。类型层面的数码没有运行时表示；相应地，所有算术运算都在编译时完成，对运行时没有影响。

下面是二进制类型数码的良构条件——#emph[kind 谓词]——以及其上几个运算的定义：

```haskell
         class Nat0 a where toInt :: a -> Int
         class Nat0 a => Nat a                   -- （正）自然数
         class (Nat0 x, Nat y) => Succ x y | x -> y, y -> x
         -- 自然数 _kind_ 上的最大公约数
         class (Nat0 x, Nat0 y, Nat0 z) => GCD x y z | x y -> z
```

数码采用熟悉的大端位记法。`B0` 和 `B1` 的序列是数的位串，而 `U` 的个数是二进制对数。

```haskell
         type N2 = U B1 B0;               nat2 = undefined::N2
         type N4 = U (U B1 B0) B0;        nat4 = undefined::N4
         add :: Add x y z => x -> y -> z; add = undefined
         sub :: Add x y z => z -> x -> y; sub = undefined
         mul :: Mul x y z => x -> y -> z; mul = undefined
         div :: Mul x y z => z -> x -> y; div = undefined

         *BinaryNumber> :type mul (add nat2 nat4) (succ nat2)
         mul (add nat2 nat4) (succ nat2) :: U (U (U (U B1 B0) B0) B1) B0
         *BinaryNumber> :type div (add nat2 nat4) (succ nat2)
         div (add nat2 nat4) (succ nat2) :: U B1 B0
         *BinaryNumber> :type gcd (add nat2 nat4) (succ nat2)
         gcd (add nat2 nat4) (succ nat2) :: U B1 B1
```

我们强调，上面所有的乘法、最大公约数等计算都是作为类型检查的一部分完成的：报告的数码是表达式的#emph[类型]。表达式的值是 `undefined`：尽管用的是熟悉的项层面记法，像 `(add nat2 nat4)` 这样的表达式是要在编译时求值的，没有可执行的内容。同样，尽管用的是熟悉的函数式项层面记法，类型计算却是可逆的。例如，我们可以问：`x` 的类型必须是什么，才能使它乘以三得到六：

```haskell
         x = undefined where _ = mul x (succ nat2) `asTypeOf` (add nat2 nat4)
         *BinaryNumber> :type x
         x :: U B1 B0
```

我们用这个算术类型库静态地强制原始内存指针的有效性、范围、大小和对齐约束，并在访问设备寄存器时静态地强制协议和与时间有关的约束。我们的论文“Lightweight static resources”描述了这个算术类型库、类型层面的记录、用常规 Haskell 项进行的类型层面编程，以及两个示例应用。

与 Chung-chieh Shan 的合作研究。

=== 版本

当前版本为 2007 年 2 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/BinaryNumber.hs")[`BinaryNumber.hs`]（10K） \
带注释的 Haskell 源代码，附测试

== 轻量级静态资源：用于安全的嵌入式和系统编程

这项与 Chung-chieh Shan 的合作研究用以数为参数的类型来静态地保证设备驱动程序这类低层代码的安全。我们可以确保通过指针访问一个内存区域时遵守该区域的性质，如大小、数组边界、对齐、字节序和写权限——即使允许指针算术和类型转换。我们还可以强制协议和时序要求，例如某个设备寄存器必须在设备驱动程序的任何执行路径上按某种顺序读取，或读取一定的次数。

=== 版本

当前版本为 2007 年 2 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/tfp.pdf")[`tfp.pdf`]（129K） \
Proc. Trends in Functional Programming. New York, Apr 2-4, 2007.

== 有类型的内存区域

我们引入围绕原始指针构建的内存区域，在下标运算和类型转换中跟踪并裁定内存区域的大小、对齐、写权限及其他性质。

内存区域的类型以两个数为参数：大小和对齐。于是我们可以构成这类区域的异质元组以及（多维）数组；数组的类型以其元素个数为下标。类型检查器用二进制类型算术计算经下标运算所得区域的对齐。论文还引入了有界自然数，其类型以其上界为参数。对于任何元素个数不少于该上界的数组，这样的有界自然数都可以充当安全的下标。我们的方法支持一般递归。

=== 参考文献

前面“二进制类型算术：从加法到最大公约数”一节

#link("https://okmij.org/ftp/Computation/resource-aware-prog/Areas.hs")[`Areas.hs`]（20K） \
强类型的内存区域。库的实现

#link("https://okmij.org/ftp/Computation/resource-aware-prog/AreaTests.hs")[`AreaTests.hs`]（4K） \
强类型内存区域的示例，以及类型记录的例子

#link("https://okmij.org/ftp/Computation/resource-aware-prog/VideoRAM.hs")[`VideoRAM.hs`]（5K） \
强类型内存区域的一个详尽例子：安全而高效地访问显存，带有类型转换、指针算术和迭代

== 以#emph[时间]为参数的单子

以数为参数的类型的另一个应用，是强制时序和与协议有关的限制。我们用描述计算进度的“时间度量”作为单子类型的参数。时间度量可以是某个特定设备寄存器被读取的次数。于是我们可以强制要求：在代码的任何控制路径上，寄存器都被读取相同的次数。或者，类型检查器可以报告寄存器读取的最大次数——有点像代码的最坏时间复杂度。

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/RealTime.hs")[`RealTime.hs`]（8K） \
静态地跟踪时钟节拍：在编写设备驱动程序及其生成器时强制时序和协议限制
