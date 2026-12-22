#import "../common.typ": *

= 灰度图像处理 <oleg-grayscale>

#note[原文：#link("https://okmij.org/ftp/Graphics.html#cpp.improc")[Grayscale Image Processing]，摘自 Image Processing and Graphics 一页，作者最后更新于 2006 年 1 月 1 日。]

一个 C++ 类库，用它可以对灰度图像做许多无聊的事，也可以做许多令人兴奋的事：

- 基本的像素运算：给所有像素赋同一个值、减去或加上同一个值等等；把每个像素与一个值作比较；两幅图像之间的赋值、相加、相减、比较；计算图像的极值、各种范数和“标量”积。
- 对图像中正方形或长方形的一块做运算，不必费多少周折，也不必把一大堆东西搬来搬去。
- 读写 `PGM`、`XWD` 和 G 组（灰度）`TIFF` 6.0 格式的文件，自动识别输入的图像文件格式。读 TIFF 文件时，可以查出私有标签或非必需标签的值；同样，也可以往正在创建的 TIFF 文件里加任意的可选标签或私有标签。我们还可以遍历和克隆 TIFF 的 IFD 条目。
- 缩小、拉伸和#emph[强制转换]图像。最后一种运算是把一幅图像赋给另一幅图像，不管它们的尺寸如何。源图像会缩小或拉伸到合适的尺寸。尺寸之比可以是任意的。
- 用来“扫遍”图像的#emph[迭代器]，适用于按一定规律处理每个像素的运算。我们只需指定对当前像素做什么，不用写一个遍历图像所有行和列的循环。迭代的事由这个包来管，比 `for()` 循环#emph[更高效]。
- #emph[图像流]：`Image_istream` 和 `Image_iostream` 对象是安全的像素指针。用它们可以在图像上做任意的迭代。图像流和裸指针一样高效，却是安全的。
- #emph[惰性图像]：这种对象表示制作图像的“配方”。函数不把图像对象作为返回值传出去，而是返回一幅惰性图像。完整的图像只在需要的时候、需要的地方才展开来。
- 图像滤波。这个包支持几种图像滤波技术：卷积滤波、中值滤波和形态学滤波。滤波器都经过优化，运算都在原地做。看来读一幅图像所花的时间比对它滤波还要长不少。卷积滤波器和中值滤波器可以只用于行，只用于列，也可以既用于行又用于列。也支持一般的、不可分离的二维滤波。
- 非确定性的 $3 times 3$ 平均，#emph[有可能]放过一些像素。一个像素能幸免的概率取决于它在邻域里有多突出。
- 查表替换既强大又快。几个例子见 README 文件。
- 用等离子分形生成分形云的生成器，实现为一个 `LazyImage`。

附带的验证代码测试了包中的每一项功能。README 文件对这些功能和它们的用法讲得详细得多。

== 平台

i686/FreeBSD 4.0，gcc 2.95.2 \
各种商业 UNIX（Sun Ultra-2/Solaris 2.6、HP-UX B.10.10），gcc 2.95.2 \
i686/Linux 2.2.14，gcc 2.95.2 \
Mac 和 PowerMac，Win95/WinNT

== 许可

公有领域

== 版本

当前版本为 2.4，2000 年 12 月。

== 参考文献

#link("https://okmij.org/ftp/image/image.README.txt")[README 文件]（纯文本文件）

#link("https://okmij.org/ftp/image/grayimage-2.4.tar.gz")[`grayimage.tar.gz`]（258K） \
完整的源代码以及验证／示例代码

#link("https://okmij.org/ftp/Scheme/binary-io.html#tiff")[在 Scheme 中处理 TIFF 文件]（已收入本文集的《二进制 I/O 及其应用》）

需要 #link("https://okmij.org/ftp/Communications.html#cpp.advio")[高级 I/O 与算术压缩类库]（已收入本文集的《通信》）。
