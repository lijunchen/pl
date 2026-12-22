#import "../common.typ": *

= 几经周折优化 AXPY <oleg-daxpy>

#note[原文：#link("https://okmij.org/ftp/meta-programming/tutorial/daxpy.html")[Optimizing AXPY with Twists and Turns]，作者最后更新于 2024 年 8 月 12 日。]

AXPY 是基本线性代数子程序（BLAS）中的一种向量运算：向量加法 `aX+Y`。它正适合用循环部分展开、标量提升这类经典优化来对付，也适合用巧妙的汇编技巧来对付。（AXPY 还是易并行的，不过这里只关心单线程性能。）OpenBLAS 公认是最快的 BLAS 实现之一，这些优化在 OpenBLAS 里确实都做了——是手工做的。平台那么多，要优化的 AXPY 又有好几种，手工做这些优化十分繁琐，所以自动生成代码的理由是站得住的。

这就是关于高性能计算中元程序设计的那套传统的“电梯演讲”。它并没有错，其中确有道理——只是道理不在人们以为的地方。

- 引言
- 动机
- 带有一些正确性保证的、实际的、模块化的、可组合的代数优化 \
  干巴巴地概述一下做法——它最后居然真的行得通
- AXPY
- 一个谜
- 结果
- 模块化的、可组合的代数优化
- 背景：环上的抽象向量
- LMAD
- 代码生成
- 结论：还能做得更好吗？
- #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html#tf")[以 tagless-final 风格在 OCaml 中嵌入 C 的一个子集]（已收入本文集的《从较高级的语言生成低级代码》）

== 动机

#quote(block: true)[
“这让我觉得，作者似乎以为，只要优化得足够巧妙，编译器就能像变魔术一样，把糟糕的代码变成高效的优质代码。我自己是写编译器的，在我看来这纯属神话，许多学生和不做编译器开发的人都巴不得它是真的。说编译器应该力求提高输入代码的效率，这我赞成。可是，不能指望编译器认出算法来，换上渐近复杂度更好的算法，或是#emph[做别的重大代码变换，这类事本来就该由程序员来做]。〔着重号是我加的。〕”
]

Magnus Myreen。经本人同意引录。

本文就是做这种重大变换的一个例子：做得方便，做得模块化，而且至少保证生成的代码总能编译。

=== 参考文献

High-performance C code -- modularly, algebraically, and with some correctness guarantees \
2023 年 2 月 28 日在 IFIP WG 2.1 会议上的报告

== 带有一些正确性保证的、实际的、模块化的、可组合的代数优化

乍一看，这一节的标题自相矛盾。模块化和抽象固然可取，通常却会带来难以接受的开销，也让人难以为求最佳性能而安排指令流。最高的性能有赖于专门用途的变换，在这方面，通用的优化编译器往往帮不上多少忙。所以，性能最高的代码通常是手写的（例如 OpenBLAS、MKL）。代码生成确实有帮助，用得也越来越多。可是，写代码生成器要比写代码复杂得多。

我们以基本线性代数子程序（BLAS）为例，演示模块化的、在一定程度上正确的代码生成和代码生成器。我们从向量运算的显然正确的代数规约出发，施加一系列变换。这些变换是对向量下标空间的特定枚举，往往由先前的枚举组合而成。一种叫做线性内存地址描述符（LMAD）的抽象很有用处。宿主语言的类型系统保证抽象不被打破。因此，生成的代码从构造上就是良构的、良类型的，编译时没有错误也没有警告——我们要探索各种优化的可能，生成许多候选内核，这一点尤其重要。

这段干巴巴的概述背后，藏着一路上的许多意外，还有一次彻底的失败。

== AXPY

贯穿全文的例子是两个向量相加，其中一个可能乘上一个系数——这是高性能计算（HPC）中常见的运算。它属于基本线性代数子程序（BLAS），在那里叫做 AXPY（Alpha X plus Y）：

```
α X + Y
```

BLAS 本身是从大量数值代码中提炼出来的一组向量／矩阵运算，是激进优化的对象。当初的想法是：与其花时间逐一优化各个数值程序，不如集中精力优化 BLAS。

AXPY 这个名字又短又是大写，透露出它源于 FORTRAN-II 大型机的年代。

精确的规约——或者说参考实现——就是下面这段简短直白的 C 代码：

```c
void AXPY(const int N, const FLOAT da, 
          const FLOAT x[], const int inc_x, FLOAT y[], const int inc_y){
for(int i=0; i<N; i++)
  y[i*inc_y] += da * x[i*inc_x];
}
```

其中有访问各个向量的步长（stride），也叫增量 `inc`。因此，AXPY 可以用来把矩阵的列或行相加，或者把一个向量加到矩阵的对角线上，等等。这个参考实现取自 OpenBLAS，OpenBLAS 又是从 NetLib 拿来的；NetLib 是（曾经是）一切数值计算的参照。

提炼出 BLAS，为的就是把力气花在优化它上面。优化得最好的 BLAS 实现是 Intel 的 MKL 和 OpenBLAS（还有厂商的 CUDA 库）。两者都是手工优化的。顾名思义，OpenBLAS 是开源的，所以我们能看它的代码（见下文）。BLAS 中的 AXPY 有四个变种：SAXPY（32 位浮点向量）、DAXPY（64 位浮点）、CAXPY（64 位复数）和 ZAXPY（128 位复数）。下面集中讨论 DAXPY。

OpenBLAS 中 `x86_64` 平台的 DAXPY 代码有 123 行（不算内核）——比上面那段 5 行的朴素（参考）C 代码长得多。它分成截然不同的两部分：一部分处理 `inc_x` 和 `inc_y` 都为 1 的情形，另一部分处理一般情形。步长为 1 时，OpenBLAS 的 DAXPY 循环调用 8 元素的内核，这些内核是

```c
#if defined(NEHALEM)
#include "daxpy_microk_nehalem-2.c"
#elif defined(BULLDOZER)
#include "daxpy_microk_bulldozer-2.c"
#elif defined(STEAMROLLER) || defined(EXCAVATOR)
#include "daxpy_microk_steamroller-2.c"
#elif defined(PILEDRIVER)
#include "daxpy_microk_piledriver-2.c"
#elif defined(HASWELL) || defined(ZEN)
#include "daxpy_microk_haswell-2.c"
#elif defined (SKYLAKEX) || defined (COOPERLAKE) || defined (SAPPHIRERAPIDS)
#include "daxpy_microk_skylakex-2.c"
#elif defined(SANDYBRIDGE)
#include "daxpy_microk_sandy-2.c"
#endif
```

也就是说，对每种具体的 `x86_64`（微）架构，OpenBLAS 都收入了一个手写的内核——要么用 intrinsic 写，要么用内联汇编写。

OpenBLAS DAXPY 的一般情形如下。（只列出主循环。）

```c
BLASLONG n1 = n & -4;

while(i < n1)
{
	FLOAT m1      = da * x[ix] ;
	FLOAT m2      = da * x[ix+inc_x] ;
	FLOAT m3      = da * x[ix+2*inc_x] ;
	FLOAT m4      = da * x[ix+3*inc_x] ;

	y[iy]         += m1 ;
	y[iy+inc_y]   += m2 ;
	y[iy+2*inc_y] += m3 ;
	y[iy+3*inc_y] += m4 ;

	ix  += inc_x*4 ;
	iy  += inc_y*4 ;
	i+=4 ;
}
```

这段代码体现了 HPC 中常见的循环部分展开和标量提升的模式，目的是掩盖内存延迟。从主存读数据要花很多时间，现代 CPU 可以在此期间做别的事（例如译码、执行后续指令）。我们利用这一点，安排四次内存读取（读完后各做一次乘法），让它们实际上并行进行。为什么是四次，而不是五次或八次？最优的展开因子取决于 CPU 微架构、总线和内存的带宽与延迟、缓存组织、内存控制器、访问预测器，等等。参数如此之多（大多不公开），最优展开因子根本无从计算。能做的是试验各种展开因子，看哪个产生的代码更快。这种经验性的搜索，或者说调优，在 HPC 中十分常见。前提是能产生带有各种展开因子的候选代码。用手写这样的代码，一遍又一遍地重写（还得提防打错字），听上去有趣吗？

除了 DAXPY，还有 SAXPY、CAXPY 和 ZAXPY——每一个一般都需要单独调优，对所支持的每种微架构，肯定都需要各自的内核。Intel 或 AMD 每两三年就推出一种新的微架构，每推出一种，就得有人给所有的 AXPY 写新的内核。

=== 参考文献

OpenBLAS \
#link("https://www.openblas.net/")

#link("https://okmij.org/ftp/meta-programming/tutorial/daxpy_openblas.c")[`daxpy_openblas.c`]（4K） \
OpenBLAS（0.3.25.dev 版）中的 DAXPY 代码

#link("https://okmij.org/ftp/meta-programming/tutorial/daxpy_microk_haswell-2.c")[`daxpy_microk_haswell-2.c`]（4K） \
OpenBLAS 为 Haswell 微架构手写的 DAXPY 内核，用的是向量融合乘加（fmadd）指令

== 一个谜

元程序设计可以帮我们生成带有各种循环展开和其他优化的代码。这是元程序设计在 HPC 中的传统说法。

如今这个时代，它跟实际情况对得上吗？

下面来对一对实际情况：把最朴素的 5 行 DAXPY 实现（就是上面列出的参考实现）同最精巧的实现 OpenBLAS 作比较。基准测试（完整代码见下文）用的向量 X 和 Y 各有 200,000,000 个元素，也就是要分配 3.2 GiB 内存。各次运行的向量大小都一样，变的是步长 `inc_x` 和 `inc_y`。

平台是 Intel Core i5-1135G7 \@ 2.40GHz：x86_64 SKYLAKEX 微架构，提供 SSE4、AVX2、AVX512VL、FMA3 指令集。主存 8GB，双通道，每通道每周期 8 字节，总内存带宽为 `38.4 10^9` 字节／秒。每个核心有 128 KiB 的 8 路组相联 L1 数据缓存和 5 MiB 的 4 路组相联 L2 缓存。另有所有核心共享的 8 MiB 16 路组相联 L3 缓存。缓存行大小为 64 字节（正好放得下八个 64 位浮点数）。

编译器是 GCC 11.2.0。OpenBLAS 编译成单线程执行（`USE_THREAD=0`），编译选项如下（由 OpenBLAS 的配置脚本选定）

```
-O2 -m64 -fPIC -DVERSION="0.3.25.dev" -msse3 -mssse3 -msse4.1 -mavx -mavx2 
 -march=skylake-avx512 -mavx2 
```

参考实现和其他代码用这些选项编译：

```
-O3 -m64 -march=native -fno-trapping-math -fomit-frame-pointer
```

基准测试只在目标平台上运行，所以我可以放心地指定 `-march=native`，即针对目标平台优化。OpenBLAS 则多少要顾及可移植性，用不起这个选项（这对它有点不公平）。

运行基准测试时，务必时刻留意 CPU 频率可能动态变化：低可到标称频率的一半（因为电源管理），高可到标称频率的两倍（多亏了 Intel 的‘睿频加速’）。所以，基准测试绑定在一个 CPU 上（4 号 CPU），并关闭了睿频加速。基准测试的输出证实，进程始终待在同一个 CPU 上，频率一直保持在 2390.5 ± 0.5 MHz。报告的执行时间是连续 5 次运行的中位数。由于绑定了 CPU、关闭了睿频加速，连续几次运行的耗时几乎完全相同。

#link("https://okmij.org/ftp/meta-programming/tutorial/ref_openblas.png")[`ref_openblas.png`]（14K） \
基准测试结果（图）

结果相当出人意料：

- 最朴素的 DAXPY 实现和最精巧的实现之间几乎没有差别。尤其是在步长为 1（`inc=1`）的情形，GCC 优化出的代码与手写的 OpenBLAS 内核表现几乎一样。
- `inc` 增大时，操作（读、写、加、乘）的数目#emph[逐步减少]（别忘了，数组大小保持不变），运行时间却大致持平。
- 在 `inc=16` 处有个异常——`inc=32` 处也有一个，不那么明显。

=== 参考文献

The Mysteries of AXPY \
2024 年 3 月 26 日在 IFIP WG 2.11 会议上的报告（美国宾夕法尼亚州费城，德雷塞尔大学）。

#link("https://okmij.org/ftp/meta-programming/tutorial/axpy.tar.gz")[`axpy.tar.gz`]（7K） \
基准测试的完整代码。你可以在自己的计算机上运行，看看结果。要运行 OpenBLAS 的基准测试，请先安装 OpenBLAS，并调整 `openblas_Makefile`。

#link("https://www.kernel.org/doc/Documentation/cpu-freq/boost.txt") \
对睿频加速的解释，以及在 Linux 上关闭它的办法。

== 结果

看来，OpenBLAS 中手工做的那些优化，包括手写的内核，现代 C 编译器都能做。那么我们还该不该用 BLAS 呢，至少在 AXPY 上？关于用元程序设计优化 AXPY 的种种议论，是不是都失去意义了？

请看下面这幅图，它在先前的参考实现和 OpenBLAS 代码之外，又加了一个基准测试 `specb2`。

#link("https://okmij.org/ftp/meta-programming/tutorial/ref_openblas_specb2.png")[`ref_openblas_specb2.png`]（15K） \
又一个基准测试结果（图）

尤其值得注意的是步长为 1 的情形，此时 `specb2` 比手工优化的 OpenBLAS 内核还略快一点。回想一下，平台的内存带宽是 `38.4 10^9` 字节／秒。DAXPY 每次迭代读 2\*8 字节，写 8 字节。数组 X 和 Y 各有 2 10^8 个元素。所以 `specb2` 达到的带宽是 `24*2 10^8 / 0.157 = 30.6 10^9` 字节／秒，即内存带宽的 80%。

这些结果并非偶然。再看一幅图：

#link("https://okmij.org/ftp/meta-programming/tutorial/ref_openblas_specb23_amd.png")[`ref_openblas_specb23_amd.png`]（19K）

这次的目标平台是 AMD EPYC 7742 64 核处理器（Zen-2）#emph[服务器]。它的标称 CPU 频率略低（2.2 GHz），其他方面却都大得多：4 MiB 的 L1 数据缓存，64 MiB 的 L2 缓存和 512 MiB 的 L3 缓存，缓存行 128 字节。异常变得明显得多。不过，我们的 `specb2`（以及略有改进的 `specb3`）代码设法避开了它们。

原来，优化的 C 编译器也好，OpenBLAS 手写的内核和优化也好，都还有改进的余地。看一眼下面链接的 `specb2` AXPY 代码就知道，它不是手写的。本页余下的部分说明它是怎么得来的。

生成 C 代码时，我们用的是以 tagless-final 风格在 OCaml 中嵌入的 C，详见另文。它给出的 C 代码确保是良构的、良类型的。（换个后端，还能得到 FORTRAN 或 Wasm 代码。）不过，直接用 C，哪怕是作为嵌入式 DSL，层次也太低了。

先提前透露一点：关键在于 AXPY 的一个抽象、一般而又更短的规约：

```ocaml
fun a x y -> vec_map (mul a) x |> iter_assign y
```

这是一个清晰的、显然正确的#emph[规约]，细节不多不少。只要给定 `iter_assign`、`vec_map` 和 `mul` 的具体实现，它也是一个#emph[实现]。这几个组合子选得不同，得到的程序就不同：可以针对 32 位或 64 位的浮点数或复数，可以有不同的循环展开。代码 `specb2` 就是选了一种特定的 `iter_assign` 得到的——也就是选了一种执行数组读写的特定顺序。下面来说明。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/axpy_specb2.c")[`axpy_specb2.c`]（9K） \
`specb2` 的代码

#link("https://okmij.org/ftp/meta-programming/tutorial/genc.html#tf")[Tagless-final embedding of (a subset of) C in OCaml]（已收入本文集的《从较高级的语言生成低级代码》） \
代码生成框架

== 背景：环上的抽象向量

代数中的环可以直截了当地表示成一个签名

```ocaml
module type RING = sig
  type t				(* 抽象的 *)
  val zero : t
  val one  : t
  val add  : t -> t -> t
  val sub  : t -> t -> t
  val mul  : t -> t -> t
end
```

它又可以变成类型

```ocaml
type α ring = (module RING with type t = α)
```

所以，前面提到的组合子 `mul` 是一个 `RING` 运算。

向量可以一般地定义成所谓的‘拉取式向量’：从类型为 ι 的一段下标到（类型为 α 的）值的映射：

```ocaml
type (ι,α) vec = Vec of ι lmads *     (* 下标空间的描述 *)
                          (ι -> α)
```

其中 `ι lmads` 是 `ι lmad`（线性内存地址描述，即下标空间的描述）的列表，下一节介绍。向量元素的类型 `t` 通常是环中值的类型——对环上的向量而言。它也可以是函数类型 `τ -> ω`，表示对类型为 `τ` 的值的‘更新’或‘消费’。类型 `ω` 表示一次更新（动作），它必须是幺半群：更新可以组合。所以，一般的输出向量定义为

```ocaml
type (ι,α,ω) ovec = (ι,α->ω) vec
```

有了一般的向量，就能在它们上面定义一般的运算，例如 `vec_map : (α -> β) -> (ι,α) vec -> (ι,β) vec`，以及 `zip_with f v1 v2`——对向量 `v1` 和 `v2` 逐元素施加二元运算 `f`：

```ocaml
let zip_with : (α -> β -> γ) -> (ι,α) vec -> (ι,β) vec -> (ι,γ) vec = 
  fun tf (Vec (n1,f1)) (Vec (n2,f2)) -> 
    assert( n1 == n2 );
    Vec (n1, fun i -> tf (f1 i) (f2 i))
```

两个向量操作数的 LMAD 必须物理相等。（如果不相等，就得先协调它们：把两个向量转换到共同的下标空间。）

另一方面，把输入向量赋给输出向量的运算 `iter_assign` 却不是一般的，而是特定于 ι 和 ω 的。可以把它看作在幺半群 ω 上的归约。

```ocaml
type (ι,α,ω) iter_assign = (ι, α, ω) ovec -> (ι, α) vec -> ω
```

它又以这样或那样的方式用 `iter` 来表达；`iter` 体现了枚举下标空间的一种特定方式（因而也就是执行向量更新——元素赋值——的一种特定方式）。

```ocaml
type (ι,ω) iter = ι lmad -> (ι -> ω) -> ω
```

`iter_assign` 或 `iter` 的具体实例（对特定的 ι、ω）后文再讲。

用 `iter` 表达 `iter_assign` 的一种常见写法是

```ocaml
let iter_assign : (ι,ω) iter -> (ω list -> ω) -> (ι,α,ω) iter_assign = 
  fun iter seq ->
  fun vout v -> zip_with (@@) vout v |> function Vec (lmads,body) ->
    List.map (fun l -> iter l body) lmads |> seq
```

其中第二个参数是在幺半群 ω 上的归约。

于是，一般向量上的 AXPY 可以写成

```ocaml
let daxpy (type a) ((module R):a ring) (iter_assign : (ι,a,ω) iter_assign) =
  fun a x y -> vec_map (R.mul a) x |> iter_assign y
```

这正是上一节所说的。这是一般的、教科书式的代码，写一次就一劳永逸。之后，我们再以各种方式实例化它，如下文所示。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/axpy.ml")[`axpy.ml`]（43K） \
本文附带的代码。抽象向量在开头定义。

== LMAD

线性地址空间描述符（Linear Address Space Descriptor，又称线性内存访问描述符，Linear Memory Access Descriptor：LMAD）是在 UIUC 的 David Padua 研究组中、在 FORTRAN 的背景下提出的。这里用的 LMAD 略有几处小差别，以便更适合 C。

一般说来，LMAD 是一组原始 LMAD，每个原始 LMAD 用如下记法写出：

$ A^(s_1 s_2 ...)_(u_1 u_2 ...) + b $

这里 `b` 是基#emph[偏移]，$s_d$ 是沿维度 $d$ 的步长（stride 或 step），$u_d$ 是沿维度 $d$ 的（不含的）上界。

非正式地说，上面这样的原始 LMAD 表示一组嵌套的 for 循环：

```c
for(i=0; i < u₁; i += s₁)
  for(j=0; j < u₂; j += s₂)
    ...
    point in index space b+i+j+...
```

一组原始 LMAD 就表示一串嵌套的 for 循环。

在 OCaml 中，LMAD 实现为如下数据类型：

```ocaml
type ι lmad = {offset: ι;
                extent: ι ext list}
 and ι ext = {
                upb: ι;                (* 即大于最大下标 *)
                step: ι                (* 也叫步长或比例 *)
              }
 and ι lmads = ι lmad list
```

LMAD 的意义——作为对下标空间的枚举，或者说下标的列表——由下面的 OCaml 代码给出。

```ocaml
let iota : int lmad -> int list = function {offset;extent} ->
   let rec extents = function
   | [] -> []
   | [{upb;step}] -> 
      let rec loop i = if i >= upb then [] else i :: loop (i+step) in
      loop 0
   | ext::exts ->              (* 笛卡儿积 *)
      let ext_space = extents [ext] in
      extents exts |> List.concat_map (fun i -> List.map ((+) i) ext_space)
   in
   extents extent |> List.map ((+) offset)
```

借助这一指称，可以提炼出 LMAD 的定律，后文生成快速的 AXPY 代码时要用到。（我还没有查过 LMAD 的文献里是否提到过这些定律。）更有建设性的是，意义函数 `iota` 可以用来抽查这些定律：对定律的一个具体实例，算出左边和右边的指称，看两者是否一致。附带的 OCaml 代码正是这样验证这些定律的。

/ 原始 LMAD 的次序无关紧要（只差遍历次序）: 也就是说，一串原始 LMAD 不论次序如何，表示的都是同一个下标空间。次序不同，代表的遍历不同，遍历的却是同一个下标空间。

/ 水平拆分: $A^s_u + b quad = quad (A^s_(k s) + b) ; (A^s_(u - k s) + b + k s)$ \
  其中 $0 < k s <= u$，$k$ 是自然数。（$k s = u$ 的情形是平凡的。）

/ 循环交换: $A^(... s_1 ... s_2 ...)_(... u_1 ... u_2 ...) + b quad ≍ quad A^(... s_2 ... s_1 ...)_(... u_2 ... u_1 ...) + b$ \
  其中 `≍` 表示在不计遍历次序的意义下等价。两个 LMAD 代表不同的遍历，遍历的却是同一个下标空间。这条定律来自加法的交换律（换句话说，来自循环之间没有依赖）。

/ 垂直拆分: $A^s_u + b quad = quad A^(s k)_(k u) + b$ \
  其中 $u$ 能被 $k$ 整除，$k$ 能被 $s$ 整除。这条定律代表的是所谓循环分条（strip-mining）优化：把一个循环切成若干连续的块（块的大小 $k\/s$ 静态已知）。这实际上把一个循环变成两个嵌套的循环：外层遍历各块，内层遍历块内的元素。从代数上看，它把一个 $(u\/s)$ 维的列向量变成一个 $u\/k$ 行、$k\/s$ 列的矩阵。

=== 参考文献

Y. Paek. Automatic Parallelization for Distributed Memory Machines Based on Access Region Analysis. PhD thesis, University of Illinois at Urbana-Champaign, April 1997.

J. Hoeflinger. Interprocedural Parallelization Using Memory Classification Analysis. PhD thesis, University of Illinois at Urbana-Champaign, July 1998.

Jiajing Zhu, Jay P. Hoeflinger, David A. Padua. Compiling for a Hybrid Programming Model Using the LMAD Representation. Languages and Compilers for Parallel Computing, 2001 (LNCS 2624) \
这篇论文本身不是讲 LMAD 的，而是讲如何为集群编译。LMAD 只是一件工具——用得非常巧妙。论文对它的介绍相当简略。

#link("https://okmij.org/ftp/meta-programming/tutorial/axpy.ml")[`axpy.ml`]（43K） \
本文附带的代码。请搜索 `LMAD`。

== 代码生成

为了生成 C，我们以 tagless-final 风格把它嵌入 OCaml，详见另文。嵌入的语言由签名 `C_cde` 表示，简写为 `C`。C 语言的整数表达式在 OCaml 中表示为类型 `int C.exp` 的值，`bool` 等其他表达式也类似。`C` 的语句由类型 `τ C.stm` 的值表示，其中 τ 常常是 `unit`（对应于 C 中的 `void`）；`unit C.stm` 是幺半群，其归约为 `seq : unit C.stm list -> unit C.stm`——意思是若干 C 语句可以组合成一条复合语句。

`RING` 有好几种实现，例如浮点数（在相当好的近似意义下）：

```ocaml
module RingFloat = struct
  type t = float
  let zero = 0.
  let one  = 1.
  let add = Stdlib.( +. )
  let sub = Stdlib.( -. )
  let mul = Stdlib.( *. )
end
```

环元素的类型是 OCaml 的 `float`，`add` 是 OCaml 的浮点加法，等等。浮点数的代码也是一个 `RING`：

```ocaml
module RingFloatCode = struct
  open C  
  type t = float exp
  let zero = float 0.
  let one  = float 1.
  let add = ( +. )
  let sub = ( -. )
  let mul = ( *. )
end
```

`RingFloatCode` 的元素的类型是 `float C.exp`：目标语言中 `float` 类型的表达式（对应于 C 中的 `double`）。环乘法生成乘法的代码。

为单精度（32 位）浮点数，以及以各种方式表示的复数编写 `RING` 的实现，都很容易。

要实例化代码生成器 `daxpy`，还需要 `iter`，即下标空间的枚举器。前面的 `iota` 直接给出了一个迭代器：

```ocaml
let iter_sta : (int, unit C.stm) iter = fun lmad body ->
  iota lmad |> List.map body |> seq
```

它对应于循环完全展开。如果循环边界不是静态已知的（即类型是 `int C.exp` 而不是 `int`），我们就生成 for 循环。（这里 `>>` 是从左到右的函数复合。）

```ocaml
let iter_dyn : (int C.exp,unit C.stm) iter = fun {offset;extent} body ->
  let rec extents body = function
    | [] -> seq []
    | [{upb;step}] -> C.(for_ (int 0) ?step:(Some step) (upb-int 1) body)
    | ext::exts ->
        extents (fun i -> extents (C.(+) i >> body) exts) [ext]
  in extents (C.(+) offset >> body) extent
```

完整的代码还为混合情形定义了迭代器，此时循环边界#emph[可能]是静态已知的。如果确实静态已知，而且迭代次数很少，循环就展开。

有了 `Ring` 和 `iter`，就能实例化生成器 `daxpy`（这里把上文的代码再列一遍）

```ocaml
let daxpy (type a) ((module R):a ring) (iter_assign : (ι,a,ω) iter_assign) =
  fun a x y -> vec_map (R.mul a) x |> iter_assign y
```

并产生 AXPY 代码。例如，`daxpy (module RingFloatCode) (iter_assign iter_dyn seq)` 的结果是

```c
void daxpy(int const n_8,double const a_9,double * const x_10,
          int const inc_x_11,double * const y_12,int const inc_y_13){
  for (int i_14 = 0; i_14 < n_8; i_14 += 1)
    array1_incr(y_12,i_14 * inc_y_13,a_9 * (x_10[i_14 * inc_x_11]));
}
```

其中

```c
#define array1_incr(a,i,v) a[i] += v
```

这就是 AXPY 的参考实现。

对描述输入数组的 LMAD 施用代数定律，会得到更复杂（但从构造上就正确！）的 C 代码。`specb2` 的代码就是施用了一次水平拆分、两次垂直拆分和交换定律的结果，参数（分条的大小）取了特定的值。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/tutorial/axpy.ml")[`axpy.ml`]（43K） \
AXPY 代码生成器

#link("https://okmij.org/ftp/meta-programming/tutorial/c_cde.ml")[`c_cde.ml`]（8K） \
嵌入的目标语言（签名 `cde` 的实现）

#link("https://okmij.org/ftp/meta-programming/tutorial/genc.html#tf")[Tagless-final embedding of (a subset of) C in OCaml]（已收入本文集的《从较高级的语言生成低级代码》）

== 结论：还能做得更好吗？

循环展开（如 OpenBLAS 所做的）已今非昔比。在现代架构上，它未必带来更好的性能。现代的优化编译器产生的代码，至少在 AXPY 这样的简单情形，能达到手工优化的平台专用内核的性能。看来根本没有理由再用 BLAS 了（至少就向量运算而言）。

然而，借助恰当的抽象和代码生成，还是能得到比优化 C 编译器或 BLAS 库更快的 AXPY。这里讲的 `specb2` 代码只是一个例子。我不敢说它是最好的：也许还能做得更好。代码生成有许多可调的参数，参数空间还有待探索。要做的工作还很多。
