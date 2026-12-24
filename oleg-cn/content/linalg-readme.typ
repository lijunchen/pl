#import "../common.typ": *

= LinAlg：数值数学类库使用说明 <oleg-linalg-readme>

#note[原文：#link("https://okmij.org/ftp/Algorithms/LinAlg/README.txt")[Numerical Math Class Library]，4.4 版，2002 年 11 月 29 日。索引页条目见 #link("https://okmij.org/ftp/NumMath.html#cpp.linalg")[LinAlg: Basic Linear Algebra and Optimization classlib]（已收入本文集的《数值数学与科学计算》）。]

== 平台

我亲自在 FreeBSD 4.6.2-RELEASE 上，用 gcc 2.95.3 和 gcc 3.2.1 编译并测试过 LinAlg 4.4。先前的 4.3 版和 4.1 版还能在下列平台上工作：

```
FreeBSD 3.2-RELEASE i386, egcs-2.91.66
Linux 2.0.33 i586, gcc 2.7.2.1
HP 9000/770, HP-UX 10.10, gcc 2.8.1 (with optimization off)
UltraSparcII, Solaris 2.6, gcc 2.8.1 (with optimization off)
PowerMac 8500/132, BeOS Release 4, Metrowerk's CodeWarrior C++
Pentium, WinNT 4.0, Visual C++ 5.0
SunSparc20/Solaris 2.4, gcc 2.7.2 and SunWorkshopPro
SGI, gcc 2.7.2 and SGI's native compiler
PowerMac 7100/80, 8500/132,
Metrowerk's CodeWarrior C++, v. 11-12
DEC Alpha (Digital UNIX Version 5.60), gcc 2.7.2
```

注意：如果用 g++ 2.8.1 版编译 LinAlg，必须关闭优化，否则编译器会因内部错误而崩溃。其他编译器以及 egcs-2.91.66 和 gcc 2.7.2 似乎没有这个问题。

== 验证文件

验证文件是 vmatrix、vvector、vmatrix1、vmatrix2、vlastreams、vali、vhjmin、vfminbr、vzeroin、vsvd 和 vslesing。

请别忘了编译并运行它们，详情见 Makefile 中的注释。验证代码检查软件包中的所有函数是否都已编译并正确运行，也可以用来说明怎样使用软件包中的类和函数。

发行版为每个验证程序附带一个相应的 `*.dat` 文件，含有该验证代码在某个平台上产生的输出。这些文件可供参考，也可以作为回归测试的基准。

== 亮点与惯用法

=== 数据类与视图类

只有 `Matrix` 类的对象才#emph[拥有]数据，即 `REAL` 的二维网格。所有其他的类都提供网格的不同视图：二维视图，一维视图（所有矩阵元素按列优先的次序线性排列），矩阵的单独一行、一列或对角线的视图，长方形子网格的视图，等等。

视图的设计力求尽可能轻量：视图的大部分功能都可以内联。视图没有任何虚函数，原因就在于此。用 Java 的说法，视图类应当是 final 的：从它们继承没有多大意义。的确，视图的目的，是提供访问矩阵元素的一般方式和许多特殊方式，并且尽可能安全、高效。事实证明视图非常灵活，以致许多原先的 `Matrix` 方法现在可以在 `Matrix` 类之外实现。这些方法无需对 `Matrix` 内部的特权访问，就能完成自己的工作，而且不牺牲性能。这种方法的例子有：两个矩阵的比较，矩阵乘以另一个矩阵的对角线。

=== 矩阵流

矩阵流提供对矩阵或其部分的顺序视图（顺序访问）。许多线性代数算法其实只需要顺序访问矩阵，或顺序访问它的行或列，这比随机访问更简单，也更快。因此 LinAlg 强调流。顺序视图有两种：`ElementWise` 流是临时的视图，只在逐元素的动作期间存在，因此不需要“锁定”矩阵。`LAStream` 之类则是较为长久的视图。应用程序按自己的方便遍历流，给某些位置做上书签，以后也许还会回到那里。`LAStream` 确实在矩阵上加共享锁，以防矩阵值的网格移动或消失。

对集合的流式访问是一种重要的访问方法，甚至可能有硬件支持。例如，Pentium III 新的浮点扩展（Internet Streaming SIMD Extension）允许程序员把数组指定为流，并提供高效处理这种数据的指令（Shreekant (Ticky) Thakkar 和 Tom Huff，“Internet Streaming SIMD Extensions”，Computer，第 32 卷第 12 期，1999 年 12 月，第 26–34 页）。流是 DSP（数字信号处理器）典型的内存访问模型，所以 DSP 几乎从来没有数据缓存（见 Jennifer Eyre 和 Jeff Bier，“DSP Processors Hit the Mainstream”，Computer，第 31 卷第 8 期，1998 年 8 月，第 51–59 页）。“Smarter Memory: Improving Bandwidth for Streamed References”一文（IEEE Computer，1998 年 7 月，第 54–63 页）设计的内存体系结构，总体延迟很低，因为编译器会告诉 CPU，接下来是流操作。`LAStream` 把这种重要的流式访问模型提升到应用程序员的层次。

再说一遍，`LAStreamIn` 等表示用户控制之下的流，用户可以创建它，摆弄一段时间，取出元素，移动当前位置，等等。也就是说，`LAStreamIn` 可以与创建它的 `Matrix` 对象（它就是这个对象的视图）共存。这种安排是危险的，因为有可能在容器的所有视图都关闭之前，就把容器销毁了。为了防止这种情形，视图在矩阵网格上加“共享锁”。任何销毁网格的操作，或可能在内存中移动网格的操作（如 `resize_to()`），都要检查这把锁。其实，它尝试加独占锁。只要还有共享锁未释放，给矩阵对象加独占锁就总会失败。

相反，`ElementWiseConst` 和 `ElementWise` 是临时的，只在所要求的操作期间创建。因此，从语法上就不可能销毁正在通过 `ElementWiseConst` 或 `ElementWise` 对象观看的矩阵。这些对象没有任何公有的构造函数，这就防止用户自己建立视图（却忘了删除它）。所以，创建 `ElementWiseConst` 对象不需要加任何锁，这个类也就相当“轻”。

矩阵流可以按任意步长跨越矩阵。这样就能沿对角线、按列、按行等遍历矩阵。流可以从 `Matrix` 本身来构造，也可以从其他矩阵视图（`MatrixColumn`、`MatrixRow`、`MatrixDiag`）来构造。在后一种情形，流局限于矩阵的特定部分。

许多方法和函数都已改写，以便利用流。显著的例子有：

```cpp
              // 向量的范数通过流来计算：
inline double Vector::norm_1(void) const
      { return of_every(*this).sum_abs(); }
inline double Vector::norm_2_sqr(void) const
      { return of_every(*this).sum_squares(); }
inline double Vector::norm_inf(void) const
      { return of_every(*this).max_abs(); }
```

方法 `ElementWiseConst::sum_abs()`、`sum_squares()` 和 `max_abs()` 也可以用于两个集合。这时，它们处理两个集合之间逐个元素的差。

下面是使用 `LAStream` 的例子：

```cpp
              // Aitken-Lagrange 插值（见 ali.cc）
double ALInterp::interpolate()
{
  LAStreamIn args(arg);       // arg 和 val 是向量
  LAStreamOut vals(val);
  register double valp = vals.peek(); // 迄今找到的最佳近似
  register double diffp = DBL_MAX;    // abs(valp - valp 的前一个值)

                      // 计算 Aitken 格式的第 j 行，
                      // 放入数组 'val'
  for(register int j=2; j<=val.q_upb(); j++)
  {
    register double argj = (args.get(), args.peek());
    register REAL&  valj = (vals.get(), vals.peek());
    args.rewind(); vals.rewind();     // 把向量流倒回开头
    for(register int i=1; i<=j-1; i++)
    {
      double argi = args.get();
      valj = ( vals.get()*(q-argj) - valj*(q-argi) ) / (argi - argj);
    }
    ....
  }
  return valp;
}
```

注意，所有的流都是轻量的：它们不使用堆存储，也不留下垃圾。上面代码片段中的所有操作都是内联的。

步长流的步长，不必是相应集合的元素个数的约数。下面这个不那么平凡的例子说明了这一点，它把 `value` 放到矩阵 `m` 的#emph[反]对角线上：

```cpp
m.clear();
LAStrideStreamOut m_str(m,m.q_nrows()-1);
m_str.get();  // 跳过第一个元素
for(register int i=0; i<m.q_nrows(); i++)
  m_str.get() = value;
```

同样，对矩阵只作顺序访问。片段中的所有操作都是内联的。

如果操作涉及两个 `ElementWiseStride` 流，它们的步长不必相同。注意，`ElementWise` 迭代器总可以转换成 `ElementWiseStride` 流，编译器会默默地完成这种操作。因此，可以把向量赋给矩阵的行、列或对角线，也可以反过来：

```cpp
                      // 检查矩阵的一行与
                      // 给定的向量 vr 之差
assert( of_every(ConstMatrixRow(m,i)).max_abs(of_every(vr)) == 2.0 );

                      // 矩阵的第 i 列乘以向量，
                      // 逐元素相乘
to_every(MatrixColumn(m,i)) *= of_every(vc);
```

流也可以隐式构造。例如，`hjmin.cc` 中的函数

```cpp
bool FPoint::is_step_relatively_small(LAStreamIn hs, const double tau);
```

声明为接受 `LAStreamIn` 作为参数，但却这样调用：

```cpp
if( pbase.is_step_relatively_small(h,tau) ) ...
```

其中 `h` 是向量。向量作为参数传递时，转换成“`LAStreamIn hs`”。注意，同样可以把整个矩阵或矩阵的一列传给 `is_step_relatively_small()`，函数也会接受。同样，这个过程不分配堆存储，所有的函数都是内联的。FFT 软件包大量使用这种技术。

所有的流现在都能执行 `seek(offset, seek_dir)`。特别是，可以用 `ignore(how_many)` 跳过流中的元素。`how_many` 和偏移量可以为正，也可以为零或为负。`seek_dir` 指定偏移量从流的开头、末尾还是当前位置算起。这与普通 iostream 的定位非常相似。尝试定位到流的上端之外，#emph[不会]产生错误，只是给流设置 EOF 条件，以后可以用 `eof()` 方法检查。这样，就可以检查给定的偏移量是否在流之内，而不引起流异常。由此可以轻松地实现 Erik Kruus 建议的函数 `has(offset);` 和 `peek(offset);`。注意，在 EOF 处尝试 `get()` 或 `peek()`，会立即导致错误。更多的细节和许多定位的例子，见 `vlastreams.cc`。

流的清晰和高效，还有一个例子，就是 SVD（奇异值分解）软件包的下列方法。在 LinAlg 3.2 中，它写成：

```cpp
                                // 执行 U * S，其中 S 是旋转矩阵
                                // （它组合 U 的第 i 列和第 j 列，
                                // i>j）
inline void SVD::rotate(Matrix& U, const int i, const int j,
                   const double cos_ph, const double sin_ph)
{
  MatrixColumn Ui(U,i), Uj(U,j);
  for(register int l=1; l<=U.q_row_upb(); l++)
  {
    REAL& Uil = Ui(l); REAL& Ujl = Uj(l);
    const REAL Ujl_was = Ujl;
    Ujl =  cos_ph*Ujl_was + sin_ph*Uil;
    Uil = -sin_ph*Ujl_was + cos_ph*Uil;
  }
}
```

4.3 版的软件包把这段代码改写如下，避免对 `Matrix` 元素的随机访问（以及由此产生的对 `MatrixColumn` 下标的范围检查）。

```cpp
inline void SVD::rotate(Matrix& U, const int i, const int j,
                   const double cos_ph, const double sin_ph)
{
  LAStreamOut Ui(MatrixColumn (U,i));
  LAStreamOut Uj(MatrixColumn (U,j));
  while( !Ui.eof() )
  {
    REAL& Uil = Ui.get(); REAL& Ujl = Uj.get();
    const REAL Ujl_was = Ujl;
    Ujl =  cos_ph*Ujl_was + sin_ph*Uil;
    Uil = -sin_ph*Ujl_was + cos_ph*Uil;
  }
}
```

LinAlg 的实现和验证代码，还有许多例子说明流的灵活、清晰和高效。

=== 流的子范围

LinAlg 4.3 实现了流的子范围：创建新的流，只跨越另一个流的一部分。后者可以是步长为 1 的流，也可以是步长任意的流。新的流不能#emph[超出]旧的流，因此取子范围是安全的操作。子流总是限于父流的边界之内。子流一旦创建，就独立于父流而存在：两者中任何一个都可以离开作用域，而不影响另一个。

要创建子流，必须用 [lwb,upb] 对指定它的范围，两端都包括在内。`lwb` 也可以给成 `-IRange::INF`，`upb` 也可以给成 `IRange::INF`。对这些特殊值会作聪明的解释。给定一个输出流，既可以创建不可变的输入子流，也可以允许修改原流的一部分。显然，给定一个只读流，只能创建只读的子流，编译器会在#emph[编译]时确保这一点。文件 `sample_ult.cc` 提供了一个很好的例子，用子流把方阵的上三角高效地反射到下三角（得到对称矩阵）。取子范围的更丰富的例子见 `vlastreams.cc` 和 SVD。

下面这段代码取自 `SVD::left_householder()`（文件 `svd.cc`），很好地说明了流的威力和效率。在 LinAlg 3.2 中，它写成：

```cpp
for(j=i+1; j<=N; j++)                // 变换 A 的第 i+1 到 N 列
{
  MatrixColumn Aj(A,j);
  REAL factor = 0;
  for(k=i; k<=M; k++)
    factor += UPi(k) * Aj(k);        // 计算 UPi' * A[,j]
  factor /= beta;
  for(k=i; k<=M; k++)
    Aj(k) -= UPi(k) * factor;
}
```

4.3 版使用（只跨越矩阵的列的一部分的）子流：

```cpp
IRange range = IRange::from(i - A.q_col_lwb());
LAStreamOut UPi_str(MatrixColumn(A,i),range);
...
for(register int j=i+1; j<=N; j++)   // 变换 A 的第 i+1 到 N 列
{
  LAStreamOut Aj_str(MatrixColumn(A,j),range);
  REAL factor = 0;
  while( !UPi_str.eof() )
    factor += UPi_str.get() * Aj_str.get();  // 计算 UPi' * A[,j]
  factor /= beta;
  for(UPi_str.rewind(), Aj_str.rewind(); !UPi_str.eof(); )
    Aj_str.get() -= UPi_str.get() * factor;
  UPi_str.rewind();
}
```

=== 矩阵任意长方形块上的流

LinAlg 4.3 允许 `LAStream` 跨越矩阵的任意长方形块（包括整个矩阵，单个矩阵元素，矩阵的一行、一列或其中一部分）。只需指定矩阵，以及流要包含的行和列的范围。

验证代码 `vlastreams.cc` 给出了很多例子。以下是 `vlastreams` 的输出（`vlastreams.dat`）中加了注释的一段：

```
---> Test LABlockStreams for 2:12x0:20
checking accessing of the whole matrix as a block stream...
checking modifying the whole matrix as a block stream...
                                # m 的第一列
checking LABlockStreams clipped as [-INF,INF] x [-INF,0]
                                # m 的第二列
checking LABlockStreams clipped as [2,INF] x [1,1]
                                # m 的最后一列的一部分
checking LABlockStreams clipped as [3,12] x [20,INF]
                                # m 的第一行
checking LABlockStreams clipped as [-INF,2] x [0,INF]
                                # m 的第二行
checking LABlockStreams clipped as [3,3] x [-INF,20]
                                # m 的最后一行的一部分
checking LABlockStreams clipped as [12,INF] x [-INF,19]
                                # 第一个矩阵元素
checking LABlockStreams clipped as [2,2] x [0,0]
                                # 最后一个矩阵元素
checking LABlockStreams clipped as [12,INF] x [20,INF]
                                # 右上角的一个 2x3 块
checking LABlockStreams clipped as [3,4] x [18,INF]
                                # 左下角的一个 3x2 块
checking LABlockStreams clipped as [9,11] x [2,3]
checking modifying LABlockStreams clipped as [4,4] x [3,3]
```

有了块流，把一个矩阵的块赋给另一个矩阵的块就轻而易举。例子见 `vlastreams.cc`。

=== 矩阵流与 C++ 迭代器

Al Stevens 在“C Programming”专栏（Dr. Dobb's Journal，2000 年 3 月，第 107–110 页）中写道：“［C++］迭代器的麻烦在于，它的有效性是会过期的。如果用迭代器逐个走过容器，只要不修改容器，迭代器的值就是可靠的。但如果，比方说，在迭代期间往容器里插入一个对象，系统就可能分配内存来增大容器。经过这样的过程，容器很少还留在原来的位置，这就意味着现有的所有迭代器都不再有效”，以任何方式使用它们，都可能使程序崩溃。

```cpp
std::vector<int> cntr;
// ……把一些 int 放入 cntr
std::vector<int>::iterator iter;
for(iter = cntr.begin(); iter != cntr.end(); iter++)
{
  // 访问 *iter
  cntr.push_back(123); // 往容器中加入一个对象，
                        // 有可能重新分配
                        // 容器的内存
// 在这一点之后，对 iter 的任何使用，
// 如 *iter 或 iter++，都可能使程序崩溃
}
```

Al Stevens 接着建议，每次使用迭代器时，都用某种“断言”来检查。`LAStream` 几乎一字不差地实现了这个想法。只不过，断言是在创建 `LAStream` 时检查的（而不是在每次使用时）；每个可能重新分配集合的操作，都要确保没有尚未关闭的视图（即“迭代器”）。用 Al Stevens 的话来说，`LAStream` 比 STL 迭代器更聪明，效率却几乎一样高，因为 `LAStream` 上的所有操作都是内联的。

=== 直接访问矩阵元素

在 LinAlg 3.2 和更早的版本中，`Matrix` 含有列索引，用来加速对矩阵元素的直接访问（如 `m(i,j)`）。索引在构造 `Matrix` 时分配在堆上，并作初始化。在 LinAlg 4 以后的版本中，`Matrix` 对象不再分配任何索引。因此，`Matrix` 类不允许直接访问矩阵元素。这是有意的，为的是给矩阵瘦身，使它更容易构造。许多线性代数操作其实只需要顺序访问矩阵元素，所以列索引和其他直接访问的设施往往是多余的。

如果确实需要访问矩阵的任意元素，软件包提供了几种选择。可以使用专门的 `MatrixDA` 视图，它的目的就是对矩阵网格作高效的直接访问。`MatrixDA` 视图分配并建立列索引，用它来高效地计算第 (i,j) 个元素的引用：

```cpp
Matrix ethc = m;
MatrixDA eth(ethc);
for(register int i=eth.q_row_lwb(); i<=eth.q_row_upb(); i++)
  for(register int j=eth.q_col_lwb(); j<=eth.q_col_upb(); j++)
     eth(i,j) *= v(j);
```

更多的细节见验证代码 `vmatrix*.cc` 和 `vvector.cc`。如果觉得创建索引是小题大做，可以使用 `MatrixRow`、`MatrixColumn` 或 `MatrixDiag`。例如，下列语句都是等价的：

```cpp
MatrixRow(m,2)(3) = M_PI;
MatrixColumn(m,3)(2) = M_PI;
MatrixDA ma(m); ma(2,3) = M_PI;
(MatrixDA(m))(2,3) = M_PI;
```

与 `Matrix` 本身不同，`Vector` 和所有的矩阵视图（`MatrixRow`、`MatrixColumn`、`MatrixDiag`）都允许直接访问自己的元素。

在大多数情形，`MatrixDA` 的行为就像矩阵一样。偶尔需要拿到真正的矩阵时，总可以使用 `MatrixDA::ref()` 或 `MatrixDA::get_container()` 方法：

```cpp
Matrix mc(-1,10,1,20);
MatrixDA m(mc);
m.get_container().clear();
verify_element_value(m,0);
```

再说一遍，强烈建议尽可能使用流式的矩阵操作。例如，在这个软件包中，求矩阵的逆和计算行列式，都只用顺序的矩阵访问来实现。避免直接访问确实是可能的。

=== const 视图与可写视图

每一种矩阵视图都有两个变体：const 视图和可写视图，例如 `ConstMatrixDA` 和 `MatrixDA`、`ConstMatrixColumn` 和 `MatrixColumn`、`ElementWiseConst` 和 `ElementWise`、`LAStreamIn` 和 `LAStreamOut`。const 视图可以围绕 const 矩阵引用来构造。const 视图提供不改变矩阵的方法：查询矩阵元素，比较它们，计算范数和其他累积量（平方和、最大绝对值等）。可写视图是 const 视图的子类。这就是说，相应的 const 视图所实现的所有查询和比较操作，可写视图都允许。此外，可写视图还允许通过赋值或其他有关的操作（`+=`、`*=` 等）来修改矩阵元素。不用说，构造可写视图需要非 const 的矩阵引用：

```cpp
cout << "   compare (m = pattern^2)/pattern with pattern\n";
m = pattern; to_every(m1) = pattern;
to_every(m).sqr();
assert( of_every(m).max_abs() == pattern*pattern );
to_every(m) /= of_every(m1);
verify_element_value(m,pattern);
```

`to_every()` 产生可写的 `ElementWise` 视图，而 `of_every()` 产生 `ElementWiseConst` 视图。

=== 切勿返回非平凡的对象（矩阵或向量）

危险：例如，运行下列代码

```cpp
Matrix foo(const int n)
{ Matrix foom(n,n); fill_in(foom); return foom; }
Matrix m = foo(5);
```

时，先构造矩阵 `foo:foom`，把它作为返回值复制到栈上，再销毁 `foo:foom`。然后，通过复制构造函数把 `foo()` 的返回值（一个矩阵）复制到 `m`。在此之后，返回值又被销毁。矩阵构造函数调用了 3 次，析构函数调用了 2 次。对于大矩阵，多次构造、复制和销毁对象的代价可能非常高。#emph[某些]优化编译器可以做得稍好一点，但这仍然留下至少两次对 `Matrix` 构造函数的调用。`LazyMatrix`（见下文）可以“就地”构造矩阵 `m`，只调用#emph[一次]构造函数。

=== 惰性矩阵

不要返回对象，而应返回制作它的“配方”。只有在需要完整矩阵的时候，在需要它的地方，才把它展开：

```cpp
Matrix haar = haar_matrix(5);
```

`haar_matrix()` 是#emph[类]，而不是简单的函数。不管看上去多么像返回一个对象（见上面的说明），两者有天壤之别。`haar_matrix()` 构造一个 `LazyMatrix`，只有几个字节大小的对象。专门的构造函数“`Matrix(const LazyMatrix& recipe)`”按照配方，就地制作矩阵 `haar`。一个矩阵元素都不用搬动！

矩阵许诺的另一个例子是

```cpp
REAL array[] = {0,-4,0,  1,0,0,  0,0,9 };
test_svd_expansion(MakeMatrix(3,3,array,sizeof(array)/sizeof(array[0])));
```

这里 `MakeMatrix` 是一个 `LazyMatrix`，它许诺交付一个用指定数组填好的矩阵。函数 `test_svd_expansion(const Matrix&)` 强制这个许诺：编译器产生一个临时矩阵，用 `LazyMatrix` 的配方填好它，再把它传给 `test_svd_expansion()`。函数一返回，就销毁临时矩阵。所有这些都在幕后进行。更多的细节见 `vsvd.cc`（这个片段就取自那里）。

事实证明，惰性矩阵非常通用，也非常方便，因此把（LinAlg 先前版本中有过的）花哨的构造函数也包括进去了。现在可以写：

```cpp
Matrix A = zero(B);
Matrix C = unit(B);
Matrix D = transposed(B);
A = unit(B);
D = inverse(B);
```

在所有这些情形，结果都直接就地计算，不创建也不复制任何临时矩阵。

下面是一个更高级的例子：

```cpp
Matrix haar = haar_matrix(5);
Matrix unitm = unit(haar);
Matrix haar_t = transposed(haar);
Matrix hht = haar * haar_t;           // 注意！而且高效！
Matrix hht1 = haar; hht1 *= haar_t;
Matrix hht2 = zero(haar); hht2.mult(haar,haar_t);
verify_matrix_identity(unitm,hht);
verify_matrix_identity(unitm,hht1);
verify_matrix_identity(unitm,hht2);
```

有了惰性矩阵，就可以用“自然的方式”表示矩阵乘法，而没有通常的代价：

```cpp
C = A * B;
```

同样，这里的星号操作符其实并不作矩阵相乘。它只是构造一个惰性矩阵，即（在知道乘积的去处之后）计算乘积的许诺。然后，对矩阵 `C` 的赋值强制这个许诺。这时要检查许诺的尺寸与目标的尺寸是否相容。结果直接计算到矩阵 `C` 的网格中，从不分配或使用任何临时存储。

验证代码中的下列片段，是更有趣的例子：

```cpp
verify_matrix_identity(m * morig,unit(m));
```

这里两个参数表达式都计算矩阵许诺；传递参数强制这些许诺，使函数可以比较得到的矩阵，验证它们相同。强制得到的矩阵随后就丢弃（因为不需要它们）。请注意，这条语句不留下任何垃圾。

文件 `sample_adv.cc` 试图证明 `LazyMatrix` 确实提高性能。你可以在自己的平台上编译并运行这段代码，亲自看一看。`LazyMatrix` 的效率通常是原来的两到三倍（Metrowerks C++，BeOS）。

=== 惰性矩阵与表达式模板

惰性矩阵与表达式模板有点不同。表达式模板是表达式的#emph[语法分析器]，是一种嵌入式语言。它们在编译时分析

```cpp
C = A*B;
```

这样的表达式，产生最高效的内联代码。但这给编译器带来极大的负担。首先，编译器必须优化掉#emph[很]多各种类型的临时对象，这些对象模拟表达式模板的语法分析器的栈。编译器应当能自动实例化模板；gcc 直到最近还做不到，即使现在，我也不敢要求它这样做。其次，编写表达式模板必须非常小心：每一种表达式（乘法、加法、带括号的表达式、左乘或右乘标量（`double`、`float` 等））都需要自己的模板。必须确保，按照通常的运算优先级，确实先作乘法，后作加法，如 `D = A + B*C;`。说到底，模板并不是编写语法分析器的最佳工具。在（已经有语法分析器的）C++ 中，竟然需要自己编写语法分析器，这件事本身就显得相当牵强：这也许说明，C++ 终究不是解决这类问题的合适语言。

惰性矩阵完全不需要任何模板；

```cpp
C = A*B;
```

中的乘法本身由单独的函数执行，它可以是库函数，甚至不必用 C++ 编写：像典型的 BLAS（基本线性代数子程序）那样，矩阵乘法可以用汇编语言编码，以便最充分地利用特定的体系结构。

惰性矩阵是在尚不知道 `A*B` 这类操作的目标时处理它的技术。按照标准 C++ 的范式，要对表达式求值，再把结果放入临时对象。惰性矩阵提供了一种办法，把执行推迟到知道目标，即乘积真正的、最终的接收者为止。这样就不需要任何临时矩阵了。惰性计算是函数式程序设计的家常便饭；在 Haskell 中，所有的计算都是惰性的。也就是说，Haskell 代码并不急于执行操作，它要等着看结果是否真的必需，如果是，应当放在哪里。有趣的是，在 C++ 中也可以使用类似的技术。

由于惰性矩阵与表达式模板相当独立，可以自由地把两者混合搭配。

=== 访问矩阵的行、列和对角线而不必大费周折（也不必搬动许多东西）

```cpp
Matrix m(n,n); Vector v(n);
to_every(MatrixDiag(m)) += 4; // 把 m 的对角线元素
                              // 都加上 4

v = of_every(ConstMatrixRow(m,1));    // 把矩阵的一行存入向量

MatrixColumn(m,1)(2) = 3; // 等同于 m(2,1)=3，但不
                          // 需要构造 MatrixDA

(MatrixDiag(m))(3) = M_PI; // 把 pi 赋给第 3 个对角线元素
```

注意，构造（比如说）`MatrixDiag` #emph[不]需要复制源矩阵的任何元素，也不使用堆存储。

=== 嵌套函数

例如，可以这样创建 Hilbert 矩阵：

```cpp
void foo(const Matrix& m)
{
  Matrix m1 = zero(m);
  struct MakeHilbert : public ElementAction
  {
    void operation(REAL& element, const int i, const int j)
      { element = 1./(i+j-1); }
  };
  m1.apply(MakeHilbert());
}
```

专门的方法 `Matrix::hilbert_matrix()` 仍然更优，但优势不大。类 `MakeHilbert` 声明在函数#emph[之内]，是该函数的局部类。这就是说，可以（在另一个函数内，或在任何函数之外的全局作用域中）定义另一个 `MakeHilbert` 类，也不会有问题（已收入本文集的《在局部上下文中迭代的妙法：C++ 中的嵌套函数》）。

另一个例子是把简单的函数应用于矩阵的每个元素：

```cpp
void foo(Matrix& m, Matrix& m1)
{
 class ApplyFunction : public ElementWiseAction
 {
   double (*func)(const double x);
   void  operator () (REAL& element) { element = func(element); }
   public: ApplyFunction(double (*_func)(const double x)) : func(_func) {}
 };
 to_every(m).apply(ApplyFunction(sin));
 to_every(m1).apply(ApplyFunction(cos));
}
```

验证代码 `vmatrix.cc` 和 `vvector.cc` 还有几个这类例子（特别是 `vmatrix1.cc:test_special_creation()`）。

=== SVD 分解及其应用

类 `SVD` 对长方形矩阵作奇异值分解 $A = U Sigma V'$。其中矩阵 $U$ 和 $V$ 是正交的；矩阵 $Sigma$ 是对角矩阵，它的对角线元素都是非负的，是原矩阵 $A$ 的奇异值。另一种解释是，奇异值是矩阵 $A' A$ 的特征值的平方根#footnote[译注　原文写作“奇异值是矩阵 A'A 的特征值”，漏了平方根，译文已更正。]。

SVD 的应用：求联立线性方程组 $A x = B$ 的#emph[正则化]解。矩阵 $A$ #emph[不]必是方阵。如果 $A$ 是 $M times N$ 的长方形矩阵，且 $M > N$，方程组 $A x = b$ 显然是超定的。这时，`SVD_inv_mult` 产生的解 $x$ 是范数最小的解，即最小二乘解。注意，$B$ 既可以是向量（$M times 1$ 的矩阵），也可以是“厚”矩阵。如果选取 $B$ 为单位矩阵，$x$ 就是 $A$ 的逆；如果 $A$ 不是方阵，或者是奇异的，$x$ 就是伪逆。使用 SVD 的例子：

```cpp
SVD svd(A);
cout << "condition number of matrix A " << svd.q_cond_number();
Vector x = SVD_inv_mult(svd,b);         // Ax=b 的解
```

注意，`SVD_inv_mult` 是一个 `LazyMatrix`。也就是说，实际的计算不是发生在构造对象 `SVD_inv_mult` 时，而是发生在需要它时（在赋值中）（已收入本文集的《许诺给你一个矩阵的（惰性）SVD》）。

=== 函子作为函数指针

软件包中的 `fminbr()`、`zeroin()` 和 `hjmin()` 是“高阶”函数：它们接受一个函数，任何函数，并尝试找出它的某个特性，即根或极小值。在 LinAlg 3.2 和更早的版本中，所考察的函数用指向 C/C++ 函数的指针来指定。例如，

```cpp
static int counter;
static double f1(const double x)                // 取自 Forsythe 的书的测试
{
  counter++;
  return (sqr(x)-2)*x - 5;
}
main()
{
  counter = 0;
  const double a = 0, const double b = 1.0;
  const double found_location_of_min = fminbr(a,b,f1);
  printf("\n用了 %d 次迭代\n",counter);
}
```

注意，所考察的函数 `f1(x)` 有副作用：它修改 `counter`，计算函数总共调用了多少次。由于（`fminbr()`）调用 `f1(x)` 时只给一个参数，`counter` 必须声明为外部变量。这样，它就暴露给软件包中的其他函数，它们可能无意中改变它的值。此外，函数 `main()` 必须知道 `f1()` 使用这个参数 `counter`，`main()` 必须正确地初始化它（因为函数 `f1()` 显然不能自己来做）。

软件包新的 4.0 版提供了更一般的方式，来指定要操作的函数。文件 `math_num.h` 声明了一个泛型函数类，即函子，它接受单个浮点参数，返回单个浮点（`double`）数作为结果：

```cpp
struct UnivariateFunctor {
  virtual double operator() (const double x) = 0;
};
```

用户应当特化这个抽象基类，从它继承，并把“`double operator()`”指定为所考察的函数。用户还可以往派生类中加入自己的数据成员和方法，充当所优化的函数的“环境”。然后，用户应当实例化这个类（从而初始化环境），把实例传给 `fminbr()`。`fminbr()` 返回之后，环境仍然存在，所以用户可以使用其中积累的结果。例如，

```cpp
                // 声明一个特定的函子类
class F1 : public UnivariateFunctor
{
protected:
  int counter;                  // 计算函数的调用次数
  const char * const title;
public:
  F1(const char _title []) : counter(0), title(_title) {}
  double operator() (const double x) { counter++; return (sqr(x)-2)*x - 5; }
  int get_counter(void) const   { return counter; }
};

main()
{
  const double a = 0, const double b = 1.0;
  F1 f1("from the Forsythe book");      // 实例化函子
  const double found_location_of_min = fminbr(a,b,f1);
  printf("\n用了 %d 次迭代\n",f1.get_counter());
}
```

请注意，这与前面的例子多么相似。调用 `fminbr()` 的方式根本没有变！这是预料之中的：从操作的角度看，函数类几乎等同于函数指针。从某种意义上说，函数类是函数指针的语法包装，函数指针则藏在 `UnivariateFunctor` 类的虚函数表中。然而，两者也有一些差别。首先，`main()` 不必再关心 `f1()` 可能使用哪些全局数据，以及应当怎样初始化它们。这是函子的构造函数的职责。其次，由于函数指针本身以及函数的私有环境（例如 `counter`）都隐藏起来，就不可能把它们弄乱，忘记初始化，或者使用不当。

验证代码 `vfminbr.cc` 和 `vzeroin.cc` 进一步完善了这个想法。

== 宏伟计划

- 计算随机的正交矩阵。
- 保存和载入矩阵。
- 稀疏矩阵。
- 卡尔曼滤波器。
- `assert`/`assure`：根据平台，而不是根据编译器（MWERKS）来选择 `exit()` 或 `abort()`。
- 求矩阵的极值（以及 `abs(matrix)` 的极值）。
- 对方阵计算 $X' A X$；计算 $x' A x$（二次型）。
- 不对称指数。
- 增加 `ArithmeticProgression` 类（“虚拟的”常向量）。
- 重新编译并美化 FFT 和 SVD 部分，尽可能利用流。例如，FFT 应当接受并变换 `StrideStream`，而不是向量。这样就可以把 FFT 应用于整个矩阵，或单独的一行、一列。
- 使 FFT 本身成为流类（复数流）。这样就不再需要 `FFT::real()`、`FFT::abs()`、`FFT::abs_half()` 等方法。
- 在 FFT 中增加计算二维正弦和余弦变换的函数。
- 编写 FFT 常见问答（我通过电子邮件回答过的问题，如二维 FFT、DFT 与傅里叶积分等）。详细说明怎样作逆变换。
- 为 `SymmetricMatrix` 编写专门的类。
- 当 gcc 开始支持成员函数模板时，编写迭代器类，用来在一个向量、两个向量、矩阵切片等上迭代。
- 验证矩阵（伪）逆的代码，即测试 Moore-Penrose 条件 $X A X = X$、$A X A = A$；$A X$ 和 $X A$ 对称（即 $A X = (A X)'$，等等），其中 $X$ 是 $A$ 的（伪）逆。
- SVD 的另一个应用：对给定的设计矩阵 $X$ 计算协方差矩阵，即对长方形矩阵 $X$ 求 $X' X$ 的逆。
- SVD 的优化：通过 SVD 求解 $A x = b$ 时，不需要累积矩阵 $U$，可以把变换直接应用于 $b$。也就是说，让 SVD 以矩阵 $U$ 和 $V$ 为输入（必须适当地初始化），由 SVD 在其中累积变换。$U$ 和 $V$ 根本不必初始化为单位矩阵（也可以省略）。
- 增加 `ispline()`：建立样条并求它的积分。
- 增加 `slehol`：求解具有对称矩阵的线性方程组。
- 惰性矩阵操作符 `A+B`、`multtranspose(A,B)` 等。
- 重载操作符“`,`”，用来就地填写向量，如 `Vector v = VectorInline, 0, 1.0, 3;`，它创建一个有三个元素的向量，并给它们赋初值。
- 引入二阶矩阵流，即逐列遍历矩阵的流，它可以创建列流来访问当前列。对行也是如此。
- 注意 DDJ 1997 年 11 月号的文章“Scientific Computing: C++ vs Fortran”（我的 DDJ 笔记中有介绍）。
- 给每个类增加 `dump()` 和 `validate()` 方法！
- 注意 Marco Tenuti 的建议（特别是计算矩阵的秩）。
- 也许得编写（受保护的）方法 `bool Matrix::q_within(const REAL * const p) const`，在 `LAStreamIn` 等需要确保指针在矩阵网格之内的地方使用它。也许它应当是 `Matrix::ConstReference` 的方法。
- 考虑增加类似于 DSP 中的 MAC（乘加）“指令”。
- 增加矩阵三角形上的流（不过，用普通的流或块流，加上适当的定位，就很容易模拟）。
- 从 `LAStreamIn` 或 `LAStreamOut` 构造 `ElementWiseConst`；使所有的 `ElementWise` 迭代器（构造函数 `to_every()`、`of_every()`）都接受 `IRange` 参数。
- 把所有的 `double` 换成 `REAL_EXT`。
- 考虑形如 `of_every(of_every1,of_every2);` 的组合子。特别是，`ElementWiseAction& apply(ElementWiseAction1& functor, ConstElementWise&);`，其中函子接受一个参数，返回一个值。再推广这个 `apply`，使它接受两个 `ConstStream` 和一个接受两个参数的函子。这类似于 Scheme 的 `map`。这样就应当能写 `to_every(V).apply(adder(x),of_every(V1));` 来计算 `V += V1*x;`。
- 怎样计算 `M = N*H*3.5;`，而不修改矩阵 `N` 和 `H`？（Boris Holscher 的问题。）
- 返回矩阵第一个元素的成员函数，以便轻松地把 $1 times 1$ 的矩阵转换成标量（Boris Holscher 的建议）。
- 注意流与受限指针（C99 的特性）之间的相似。受限指针是断言别名约束的手段：如果数组没有通过受限指针修改，编译器就可以假定它根本没有修改。
- 提高 `svd.cc` 的精度，即尽可能把 `REAL`，特别是 `float`，换成 `double`。

== 修订历史

*4.4 版（2002 年感恩节）*

- 作了一些改动，使代码能用 GCC 2.95.x 和 GCC 3.2 编译。改动大多涉及头文件的选择、`std::` 名字空间、`cout` 和其他 ostream。隐式构造 `LAStream` 的一些代码也不得不改动。可惜，最新版本的 GCC 在这方面不允许那么大的灵活性和表达力。
- 增加了更多的样例代码，说明 LinAlg 的特定使用模式：用 STL 向量填写 `Matrix`，求解 $A x = B$ 的“菜谱”，求奇异的非方阵的伪逆的菜谱。
- 在本说明中增加了比较 `LAStream` 与 C++ 迭代器的一节。

*4.3 版（1998 年圣诞节）*

- 改进了可移植性：LinAlg 现在能用 gcc 2.8.1、Visual C++ 和 Metrowerks C++ 编译。听说 SGI 的本地编译器也接受 LinAlg 4.3。
- 软件包现在完整了：SVD 和 FFT 终于从 3.2 版移植过来。
- 真正的 lambda 抽象：见 `vzeroin.cc` 和 `vfminbr.cc`（已收入本文集的《C++ 与 Scheme 中的 lambda 抽象之比较》）。
- `MinMax` 类（在 `LinAlg.h` 中）增加了累积最小值和最大值的方法；用法的例子见 `svd.cc`。
- 在 `LinAlg.h` 中引入 `IRange` 和 `IRangeStride` 类。
- 增加了对惰性矩阵与表达式模板两种风格的差别的解释。见上文。
- 引入矩阵任意长方形块上的流。
- 所有的流现在都能以类似于普通 iostream 的方式执行 `seek(offset, seek_dir)`。特别是，可以用 `ignore(how_many)` 跳过流中的元素。更多的细节见上面的解释。
- 可以取流的#emph[子范围]：创建新的流，跨越另一个流的一部分。新的流不能#emph[超出]旧的流。指定范围的边界时，允许使用 -INF 和 INF，并作聪明的解释。可以把输入流创建为输出流的子范围。更多的细节见上文。
- 改变了 `ElementAction` 和 `ConstElementAction`：它们现在是纯接口，当前元素的下标作为参数传给接口的 `operation`。
- 注意，`SVD::rotate` 其实是通用的函数。
- `builtin.h` 现在在 Linux 上提供自己的 `div()` 实现。Linux 的 `libc.a` 中 `div()` 的实现与 gcc 的优化不相容（感谢 Erik Kruus 指出这一点）。
- 往 `myenv.cc` 中增加了 `pow(double,long)` 和 `pow(long,long)`。它们原先在 libg++ 中，但 libstdc++ 去掉了它们：它们不是标准的，却往往很方便。
- 把 `LAStreams.h` 从 `LinAlg.h` 中分离出来，使后者更小，更便于管理。
- 对 FFT 软件包作了微不足道的改动：在几处利用了 `LAStream`，并确保一切都能工作，通过验证。

*4.1 版（1998 年 1 月）*

- 根据容器、视图和流的原则，彻底重新设计了整个层次结构。更多的细节见上文。
- `Matrix` 类本身不再提供对矩阵元素的直接访问。请使用 `MatrixDA`、`MatrixRow`、`MatrixColumn` 或 `MatrixDiag` 视图。
- `MatrixRow`、`MatrixCol`、`MatrixDiag` 和 `LazyMatrix` 都从 `DimSpec` 继承，即都能回答关于自己尺寸的查询（行和列的上下界）。
- 增加了惰性矩阵操作符 `* (const Matrix&B, const Matrix&C)`，所以现在可以写 `Matrix D = A * B;`。
- `operator *= (Matrix& m, const ConstMatrixDiag& diag)` 不再是 `Matrix` 类的成员：它不需要对矩阵对象（或 `ConstMatrixDiag` 类）的任何特权访问。乘法本身用流来实现（也是使用流的好例子）。它几乎与特权的实现同样高效：所有的循环都是内联的，在遍历矩阵、使元素相乘时，不调用任何额外的过程或函数。
- 同样，计算向量的范数也不再需要对向量元素的任何直接访问。整个计算只是 `ElementWiseConst` 迭代器的平凡应用。
- 不需要对 `MatrixColumn` 等另设操作：只要 `MatrixColumn` 能默默地转换成 `ElementWise` 流，整套逐元素的操作就立即适用。
- 花哨的 `Matrix` 构造函数没有了，它们已纳入惰性矩阵（见上面的讨论）。
- 摆弄了矩阵求逆的算法，避免对矩阵元素的直接访问（即避免使用列索引）。因此，方法 `invert()` 可以应用于 `Matrix` 本身，而不是 `MatrixDA`。
- 编写了从 `MatrixRow`/`Col`/`Diag` 构造 `Vector` 的构造函数（迭代器？）。
- 重写了 `ali.cc` 和 `hjmin.cc`，以便利用 `LAStream`：大多数时候，它们只对向量元素作顺序访问。
- 一律使用新式的类型转换（`const_cast`、`static_cast`）。
- 到处使用混入继承（`DimSpec`、`AREALStream` 等）。
- 测试（验证代码）大体上没有改变，只在几处插入了 `to_every()`/`of_every()`。这说明 LinAlg 的接口有多少保持不变。
- `ElementPrimAction` 换成了 `ElementWiseAction`/`ElementWiseConstAction`，分别用于可写的和 const 的 `ElementWise` 流。
- 大大修饰了 `zeroin.cc` 和 `fminbr.cc` 中的代码和注释：代码现在更符合真正的 C++ 精神。所考察的函数现在是函子（“子句”），而不只是函数指针；一律使用 `DBL_EPSILON`，代替我自己的 `EPSILON`（已弃用）。相应地调整了 `math_num.h` 中的声明。
- 几乎完全重写了验证代码 `vzeroin.cc` 和 `vfminbr.cc`，以便利用并展示函子（函数“子句”）作为 `zeroin()` 和 `fminbr()` 的参数。而且，测试用例本身声明为匿名的、类似“lambda”的函数，甚至外表也像 Scheme 和 Dylan。
- 验证代码还增加了取自 Matlab:Demos:zerodemo.m 的新测试用例。
- （在 FFT 软件包中）用 `M_PI` 代替 `PI`；为新的 gcc 修饰了 FFT 软件包。
- 重写了 `determinant.cc`，只对 `Matrix` 元素作#emph[顺序]访问。算法现在更快，也更清晰。
- 美化了 Makefile：去掉了 c++l。
- 改正了 Householder 和 Hooke-Jeeves 的拼写。
- 改正了 `svd.cc` 的 QR 部分中，方法 `SVD::rip_through()` 的一个隐蔽错误：只有量（量 `f`）的绝对值与 `eps` 比较才有意义；十分感谢 W. Meier。`vsvd.cc` 现在包括 W. Meier 用来揭示错误的测试用例。
- 在整个软件包中用 `abs()` 代替 `fabs()`（这其实没有改变功能，但使代码更为通用）。

*3.2 版（1995 年圣诞节）*

- 修饰并测试了 `hjmin()`，即 Hooke-Jeeves 优化。
- 用嵌套函数等美化了 `ali.cc`（漂亮的风格）。
- 增加了 SVD（奇异值分解），以及一些使用它的代码（求解 $A x = b$，其中 $A$ 不必是方阵，$b$ 不必是向量）。
- 小的修饰；在适当的地方使用 `bool` 数据类型；下标等的数据类型用 `int` 代替 `short`：所有的现代 CPU 处理 `int` 都比处理 `short` 更高效（内存也不再是那么大的问题）。
- 赋值时强制许诺（`LazyMatrix`）；测试花哨的构造函数 `Matrix(Matrix::Inverted,m)`；增加了从行、列、对角线取元素的操作；增加了 `Matrix C.mult(A,B);`（乘积 `A*B`）；矩阵切片上的 `*=` 操作；从 `LazyMatrix` 产生向量。
- 确保用 `new` 分配的内存用 `delete` 释放，用 `malloc`/`calloc` 分配的内存用 `free()` 释放。这对 CodeWarrior 很重要，在那里 `new` 与 `malloc()` 完全是两码事。

*3.1 版（1995 年 2 月）*

- 删除了空的析构函数（最好让编译器去推断它们：这会产生更优的代码，特别是在有虚函数的类中）。
- 细微的调整和修饰，使 gcc 2.6.3 满意。
- 在缺少的地方 `#include` 了 `<float.h>` 和 `<minmax.h>`。

*3.0 版（beta），只改动了线性代数软件包*

- 去掉了返回对象时所用的 g++ 扩展（在 `a_columns` 等中）；去掉了 `inline MatrixColumn Matrix::a_column(const int coln) const` 之类：用非 g++ 编译器时问题更少，可移植性更好。
- `Matrix(operation::Transpose)` 之类的构造函数（以及“与另一个矩阵相似”的构造函数）：零矩阵和单位矩阵的构造函数；`invert()` 矩阵求逆；真正的复制构造函数。
- 通过执行 `ElementAction` 来填写矩阵（带有环境）。
- 清理了 Makefile（剪掉枯枝，第一次创建 libla 时不再抱怨），并加入许多关于怎样构建的注释。
- 用 `M_PI` 代替 `PI`；用 `#ifndef` 围住 GNU 的 `#pragma`；用 `typedef` 而不是 `#define` 引入 `REAL`：更可移植，也更灵活。
- 往主软件包中加入 `verify_element_value()` 和 `verify_matrix_identity()`（原先是局部函数），它们有助于编写验证代码。
- 增加了就地的和普通的矩阵乘法，即计算 `A*B` 和 `A'*B`；所有的矩阵乘法代码现在都经过测试；实现了 `A*x = y`（就地进行，会调整大小）。
- `Matrix::allocate()` 改为虚函数；改进了向量的分配（现在更优）。
- 增加了产生正交 Haar 矩阵的标准函数（用于测试和验证）。
- 调整向量的大小时，现在保留原来的信息（扩大时增补零，但仍保留原有的元素）。
- 从专门的类产生矩阵的通用机制：惰性矩阵。

*2.0 版（1994 年 3 月），只有 LinAlg 软件包有显著改动*

- 线性代数库更可移植，现在能在 gcc 2.5.8 下编译，没有一条警告。
- 增加了矩阵与标量的比较（“对每个”、“对所有”之类的比较）。
- 实现了更多的矩阵切片操作符（对矩阵的列、行、对角线的操作，它们与向量之间的赋值）。
- 其他模块没有改动（至少没有显著改动），但能与更新后的 libla 库一起正常工作。

*1.1 版（1992 年 3 月）。* 最初的版本。
