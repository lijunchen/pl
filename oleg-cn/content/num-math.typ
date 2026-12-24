#import "../common.typ": *

= 数值数学与科学计算 <oleg-num-math>

#note[原文：#link("https://okmij.org/ftp/NumMath.html")[Numerical Math and Scientific Computing]，作者最后更新于 2026 年 4 月 7 日。]

- 生成最优的 FFT 代码，揭示 FFTW 与分裂基算法的联系
- 快速且可向量化的 atan
- #link("https://okmij.org/ftp/meta-programming/tutorial/daxpy.html")[几经周折优化 AXPY]（已收入本文集）
- #link("https://okmij.org/ftp/Algorithms/matmul.html")[从几个不大常见的角度看矩阵与矩阵相乘]（已收入本文集）
- #link("https://okmij.org/ftp/meta-programming/HPC.html#GE-generation")[生成高效而又高度特化的高斯消去代码]（已收入本文集的《高性能计算中的程序生成》）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#Smolyak")[稀疏网格]：多维插值、逼近与积分（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/ML/powser.html")[认真对待幂级数]（已收入本文集的《严格乐器上的流之乐》）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#Bernoulli")[快速计算伯努利数]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- #link("https://okmij.org/ftp/Haskell/AlgorithmsH1.html#basewidth")[任意底数下大数的高效整数对数]（已收入本文集的《用 Haskell 讲更多的算法与数据结构》）
- 程序设计语言对新兴存储器技术的支持：第 181 届湘南研讨会
- #link("https://okmij.org/ftp/Streams.html#sdr-bench")[高性能信号处理]：用软件实时接收调频广播（已收入本文集的《流与增量处理》）
- LinAlg：基本线性代数与优化类库
- #link("https://okmij.org/ftp/Graphics.html#cpp.improc")[灰度图像处理]（已收入本文集）
- 傅里叶积分与离散／快速傅里叶变换
- 3 的幂
- 一个学会玩二十一点的神经元

== 生成最优的 FFT 代码，揭示 FFTW 与分裂基算法的联系

最近的工作表明，可以用分阶段和抽象解释推导出正确的组合电路族，并以对规模为 $2^n$ 的快速傅里叶变换（FFT）的深入分析说明了这种技术。生成的代码质量虽然颇有希望，用的浮点运算却比著名的 FFTW 小段代码（codelet）和分裂基算法都多。

本文表明，用分阶段和抽象解释，事实上可以生成浮点运算次数分别与分裂基算法和 FFTW 一样的电路。不仅如此，在复数乘法的两种标准实现之间作一选择，得到的结果就分别与这两种算法相符。这样，我们就给出了推导这两种不同算法的构造性方法。

要生成运算次数与 FFTW 丝毫不差的基 2 FFT 内核，比人们想象的难得#emph[多]。把教科书上的 FFT 代码针对某个给定的样本数 $N$ 特化，再用一个部分求值器或聪明的编译器来消去平凡的乘法（乘以 1 和 0）、平凡的加法（加 0），并提取公因子——这样做是远远不够的。首先，特化后的 FFT 代码里会有 `-2.44921270764475452e-16` 这样的因子（这是算出来的 `sin((pi/. 2.0) *. 4.0)` 的 IEEE 双精度值）。这个因子不为零，相应的乘法也就不是平凡的了，尽管它本该是的。

常出现的表达式 `(sin(pi/4)*x + cos(pi/4)*y)` 提出了一个更微妙的问题：理想的 `sin(pi/4)` 和 `cos(pi/4)` 虽然相等，算出来的值却不相等。所以，只看到 FFT 各个因子的数值的部分求值器或编译器，没法把这个表达式变换成 `sin(pi/4)*(x + y)`，省掉一次乘法。这样看来，生成最优 FFT 内核的必要条件是采用精确的三角运算。单位根 `exp(-I j*2pi/N)` 必须当作符号来处理，不能当作数值来处理。这个条件还#emph[不]充分：要赶上 FFTW 的运算次数，还得再看出一点来——利用对称性（见下面的生成器代码中的函数 `add_sub_aa`）。

=== 版本

当前版本为 2004 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/fft.pdf")[`fft.pdf`]（69K） \
Relating FFTW and Split-Radix. 与 Walid Taha 的合作成果。 \
Proc. of ICESS'04, the First International Conference on Embedded Software and System，2004 年 12 月 9--10 日，中国浙江杭州。

#link("https://okmij.org/ftp/ML/fft-neo.ml")[`fft-neo.ml`]（58K） \
自成一体、带注释的 MetaOCaml 代码 \
这段代码推导出基 2 FFT 内核，其中加法和乘法的次数与 FFTW 内核#emph[丝毫不差]。把生成算法稍作改动，就得到分裂基 FFT 内核。

#link("http://www.fftw.org") \
FFTW: Fastest Fourier Transform in the West

#link("https://okmij.org/ftp/meta-programming/HPC.html#framework")[Generating optimal code with confidence]（已收入本文集的《高性能计算中的程序生成》） \
分阶段与抽象解释的一般框架的说明

== 快速且可向量化的 atan

数值计算中随处可见速度与精度之间的权衡。这里举一个例子：计算反正切（atan），精度只需达到目标领域可以接受的程度，速度则要#emph[可移植地]快。我们的代码在 x86-64 体系结构上（atan 的计算会自动向量化）和一种 AArch32 体系结构上（树莓派 Zero）都跑得很好。

软件定义无线电（SDR），具体说，接收调频广播，就是速度远比精度重要的一个例子。要在一台普通的笔记本电脑上，用软件来做调频收音机几乎所有的工作，颇有挑战性：常用来采集无线电信号并把它数字化的 HackRF One 板，每秒钟要送出 200 万到 2000 万个样本。每个样本是一对 32 位浮点数。那么，一个典型的 3 GHz CPU 花在每个样本上的时间就不能超过 1500 个 CPU 周期。作个比较，在高档的 Intel Sandy Bridge E 级 CPU 上，访问 L3 缓存可能要花多达 38 个周期，访问主存要 100 多个周期。可用的周期很紧张。

接收调频广播时最费事的运算之一是解调，具体说就是计算反正切，也就是所谓的 `atan2`。x86 指令集虽有一条专门干这件事的指令 `FPATAN`，用它却不是个好主意。它很慢（可能要花多达 160 个周期），又不能向量化。调用 `libc` 的 `atan2f` 也不是个好主意，因为函数调用、保存和恢复寄存器都有开销。它还妨碍自动向量化。`FPATAN` 和 `atan2f` 计算反正切都达到了 IEEE 浮点算术要求的精度。然而，接收到的无线电信号本来就带噪声，用不着这么高的精度。所以，反正切算得稍微不那么精确也就够用了，我们可以转而追求速度。（调频收音机的代码还能保证输入样本是正常的浮点数——没有 NaN、无穷大、`-0.0`——并在计算反正切时利用这一点。）

出于以上种种原因，代表 SDR 最高水平的 GNU Radio 用了所谓的 `fast_atan2f.cc`。它的要点是把 atan 的计算换成查一张预先算好数值的表，再做线性插值。想法极好，实现却配不上它。代码做了太多比较，因而有太多分支。

本文给出用纯 C 重写的快速 atan 代码，更紧凑，更短，比较也更少。我们确认了用我们的 atan2 做的计算可以自动向量化（用向量寄存器 `%ymm`）。精度几乎没有损失：与 `libc` 的 `atan2f` 相比，最大的绝对误差为 `1.4e-06`，最大的相对误差为 `4e-06`，平均误差为 `5.3e-07`。

接口与 `libc` 的 `atan2f` 一样：

```c
    float fast_atan2f(float y, float x);
```

和 `libc` 的 `atan2f` 一样，它计算 `y/x` 的反正切的主值，用两个参数的符号来确定结果所在的象限。返回值以弧度为单位，在 `[-pi,pi]` 内。代码假定参数都是#emph[正常的]浮点数：没有 NaN，没有无穷大，也没有 `-0.0`。和 GNU Radio 的 `fast_atan2f` 一样，它靠查表和线性插值。

我们用一个有代表性的调频广播处理基准来检查性能：从一个缓冲区取出复数，算出它们的相位，存进另一个缓冲区：

```c
    void bench(float complex const x [], float out [], int const n) {
      for(int i=0; i<n; i++)
        out[i] = fast_atan2f(crealf(x[i]), cimagf(x[i]));
    }
```

以下是在 Intel Core i5-1135G7 SkyLakeX（睿频提升到 4186 MHz）上，对有 200,000,000 个元素的数组测得的运行时间。代码用 clang 13.0.0 编译，选项为 `-Ofast -march=native -ffp-contract=on`。

- 基准：libc，3480 ms
- GNU Radio 的 `fast_atan2f`，323 ms
- 我们的 `fast_atan2f`，217 ms

可以看到，速度是 libc 的 15 倍，比 GNU Radio 原来的代码也快了不少。

总之，我们改进了 `fast_atan2f`，可以用在 GNU Radio 和别的 SDR 软件里。它与 GNU Radio 的一样精确，一样可移植，却明显更快。性能也是可移植的：我们的代码在 x86-64（有 SSE 和 AVX2）上和 AArch32（树莓派 Zero）上都跑得很好。

=== 版本

当前版本为 2024 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/fast-atan/fast_atanf.h")[`fast_atanf.h`]（7K） \
快速 atan 代码。把它放进 `.h` 文件里是为了能内联。

#link("https://okmij.org/ftp/Algorithms/fast-atan/Makefile")[`Makefile`]（2K） \
基准和测试代码与 Makefile 在同一个目录里。

2021 Francesco Mazzoli: Speeding up atan2f by 50x (2021-08-16) \
另一种优化 atan2f 的办法，采用多项式逼近和手工向量化。这样可以把速度再提高到 3 倍，代价是失去可移植性。误差也大约是原来的 3 倍。

== LinAlg：基本线性代数与优化类库

这个 C++ 类库实现了实值的 `Matrix`、`Vector`、子矩阵和 `LAStream`，以及它们之上的许多运算，从基本运算一直到 SVD。它的特色有高效的矩阵#emph[视图]（行、列、对角线）、矩阵#emph[流]和 `LazyMatrices`。有了惰性构造，就能自然而然地写出矩阵表达式，既不引入隐藏的临时对象，也不用深复制，更不用做任何引用计数。

LinAlg 着重于矩阵流，它提供对矩阵或其一部分的顺序访问。`LABlockStream` 可以跨越任意一个矩形块，小到一个元素，大到整个矩阵。矩阵流可以 `seek`，也可以取子区间。流或子流总是内联创建的。它们是安全的，不分配堆存储。

LinAlg 表明，线性代数中许多算法的确只需要顺序访问矩阵或其子块。顺序访问比随机访问简单，也更快。这种“串行算法”的突出例子是矩阵求逆和 Householder 双对角化。包里附带的验证代码对每一项功能都作了广泛的测试。

其他功能：

- Hooke–Jeeves 多维优化
- Brent 一元极小化与求根
- Aitken–Lagrange 插值
- #emph[奇异值分解]及其在求解 `Ax=b` 中的应用，这里矩阵 `A` 不必是方阵，`b` 也不必是向量。
- 矩阵与向量的 promise。例如，下面的代码

  ```cpp
      Matrix A = inverse(D); C = A*B;
  ```

  里有些看上去是矩阵赋值的东西，例如把 `A*B` 的结果赋给 `C`。然而，实际上并不做深复制：`A` 与 `B` 的积就在 `C` 的位置上算出来。
- 各式各样的矩阵流，例如：

  ```cpp
      assert(of_every(ConstMatrixRow(m,i)).max_abs(of_every(vect)) == 2.0 );
  ```

README 文件对这些功能及其用法讲得详细得多。文件里有许多带注释的代码片段。

全部代码均属公有领域。

=== 版本

当前版本为 4.4，2002 年 11 月 29 日。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/LinAlg/README.txt")[`README.txt`]（已收入本文集的《LinAlg：数值数学类库使用说明》）（49K）

#link("https://okmij.org/ftp/Algorithms/LinAlg/LinAlg.tar.gz")[`LinAlg.tar.gz`]（115K） \
完整的源代码、验证代码、示例代码和测试运行的输出

#link("https://okmij.org/ftp/Algorithms/LinAlg/LinAlg.h")[`LinAlg.h`]（58K） \
LinAlg 的接口定义

#link("https://okmij.org/ftp/Algorithms/LinAlg/LAStreams.h")[`LAStreams.h`]（28K） \
LAStreams 的接口定义

#link("https://okmij.org/ftp/cpp-digest/Functional-Cpp.html")[Functional Style in C++: Closures, Late Binding, and Lambda Abstractions]（已收入本文集的《C++ 中的函数式风格：闭包、晚绑定和 lambda 抽象》） \
用了 LinAlg 中的许多代码片段

#link("https://okmij.org/ftp/cpp-digest/more_promises.txt")[`more_promises.txt`]（已收入本文集的《许诺给你一个矩阵的（惰性）SVD》）（9K） \
扩充的 LinAlg.shar 中，许诺给出一个矩阵的（惰性）SVD \
一篇老文章，今天仍有意义。1996 年 2 月 27 日（星期二）11:31:08 CST 发表于新闻组 comp.c++.moderated、comp.sys.mac.programmer.tools、comp.sys.mac.scitech、sci.math.num-analysis。

LinAlg 也提交给了 Netlib。

== 程序设计语言对新兴存储器技术的支持

在存储设备、内存和处理部件之间，怎样才能最妥善地安放和搬动数据，一直是推动各种软件提高性能、降低能耗的主要因素。要达到最优（哪怕只是接近最优），得有一个准确的模型。硬件以及操作系统／运行时的硬件抽象层呈现给我们的，是一个平坦、均匀的地址空间的抽象（冯·诺伊曼模型）。要维持这个抽象越来越难，作为模型它也越来越不准确。

编译器编写者和程序员该改用什么新的抽象呢？新的存储器件层出不穷，大到超级计算机、小到物联网设备，种种系统里的处理单元又截然不同，怎样才能不让用户淹没在多样而复杂的存储器体系结构之中？反过来，我们又怎样才能让程序员和编译器编写者对存储器体系结构有所了解，对数据的安放与搬动有一定的控制？

这些问题是 2024 年 5 月 7--10 日在日本神奈川县湘南国际村中心举行的研讨会的主题。

=== 参考文献

#link("https://okmij.org/ftp/Computation/shonan-memory.pdf")[`shonan-memory.pdf`]（5996K） \
最终报告，包括各个报告的摘要和参考书目

#link("https://shonan.nii.ac.jp/seminars/181/") \
研讨会的网页

== 傅里叶积分与离散／快速傅里叶变换

这个 C++ 类库对实数或复数序列作基 2 离散傅里叶变换，并对以等间距函数值表给出的函数求 `sin`、`cos` 和复傅里叶积分。输入可以是 `real` 或 `complex`，可以补零，也可以不补零。可以要求给出完整的复变换，也可以只要它的 `real`、`im` 或 `abs` 部分。

=== 版本

当前版本为 1.2，1998 年 12 月 25 日。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/LinAlg/fft12.tar.gz")[`fft12.tar.gz`]（36K） \
带注释的 C++ 源代码、验证代码和测试运行的输出。验证代码演示了许多可能的用法。需要 LinAlg。

== 一个学会玩二十一点的神经元

一段极简单的 C 代码，靠自己跟自己玩二十一点，#emph[学会]怎么玩。代码实现了一个货真价实的、带反向传播的神经网络。网络只由一个神经元组成，只有区区一个字节的智能。神经元有“权重”和“阈值”。在当前输入上算出的激活函数值超过当前阈值时，神经元就“放电”。用打牌的话来说，神经元根据当前的点数和手里的 A 的张数，决定是再要一张牌还是停牌。随着牌局的进行，用反向传播来调整阈值（神经元的记忆）——如果在这么简陋的场合你还能认得出反向传播的话。

=== 版本

当前版本为 1.1，1997 年 12 月 18 日。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/black-jack.c")[`black-jack.c`]（10K） \
ANSI C 源代码，虽说是用 C++ 风格写的。代码和示例输出都有详尽的注释。

== 3 的幂

一段简单、自成一体的 C 代码，能很快地算出并打印 $3^N$。非负整数指数 `N` 可以大到 `2000`。

这段代码是北得克萨斯大学 ACM 分会举办的 1995 年程序设计竞赛中一道题目的预期解答。题目全文见代码开头的注释。

要紧的是把结果算出来#emph[再]转换成 ASCII 的总速度。这代码也的确快：在 HP 9000/770/J210 上，算完 $3^2000$ 用不了 0.09 秒，而 `bc` 要花 0.3 秒的用户时间。这段代码计算并打印 $3^N$，#emph[一次乘除法也不用]。

=== 版本

当前版本为 1.1，1995 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/pow3.c")[`pow3.c`]（6K） \
带注释的 C 源代码
