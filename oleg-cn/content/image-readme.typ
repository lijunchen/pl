#import "../common.typ": *

= 灰度图像处理库使用说明 <oleg-image-readme>

#note[原文：#link("https://okmij.org/ftp/image/image.README.txt")[A gray-scale image processing library]，2.4 版，2000 年 12 月 3 日。索引页条目见 #link("https://okmij.org/ftp/Graphics.html#cpp.improc")[Grayscale Image Processing]（已收入本文集的《灰度图像处理》）。]

== 平台

我亲自在下列平台上编译并测试过 grayimage 库和 C++ 高级 iostream 库：Sun Ultra-2/Solaris 2.6、i686/FreeBSD 4.0 和 i686/Linux 2.2.14，都用 gcc 2.95.2。

先前的版本（2.3）还能在下列平台上工作：

```
SunSparc20/Solaris 2.4, gcc 2.7.2, libg++ 2.7.1
SunSparc20/Solaris 2.3, SunPro C++ compiler
HP 9000/{750,770,712}, HP/UX 9.0.5, 9.0.7 and 10.0,
                        gcc 2.7.2, libg++ 2.7.1
PowerMac 7100/80, Metrowerk's CodeWarrior C++, v. 7 - 9
Intel, Windows95, Borland C++ 4.5
（二进制后来在 Windows NT 4.0 beta 下运行）
BeOS Preview Release
```

据我所知，软件包也能在 DEC Alpha 和 Concurrent Maxion 8000/RTU 6.2V25 上工作（都用 gcc 2.7.2 编译器）。

要编译和使用这个库，需要“高级”C++ iostream 类库 `libcppadvio.a`（已收入本文集的《c++advio：高级输入输出、算术压缩与网络的 C++ 类库》）。它的最新版本是 2000 年 11 月 19 日的 2.6 版。

== 验证文件

验证文件是 vimage、vrectangle、vimage_io、vfilter、vmorph_filter 和 vfractal_map。

请别忘了编译并运行它们，详情见 Makefile 中的注释。验证代码检查软件包中的所有函数是否都已编译并正确运行，也可以用来说明怎样使用软件包中的类和函数。

== 亮点与惯用法

=== 基本操作与图像算术

基本的像素操作有：给所有像素赋一个值，减去或加上一个值，等等；把每个像素与一个值比较；两幅图像之间的赋值、相加、相减和比较；计算图像的极值、各种范数和“标量”积。

```cpp
IMAGE im1(256,256,8); IMAGE im2 = zero(im1);
im1 = 1; im2 = im1; to_every(im1) *= 4;
assert( of_every(im1) == 4 );
assert( of_every(im1) > 0 );
im1.invert(); im1.clear();
to_every(im2) <<= 2; im1 = 5; to_every(im1) &= 0xfe;
assert( im1==im2 );
im1.clear(); to_every(im1) -= of_every(im2); im2 = im1;
assert( of_every(im1) * of_every(im1) == norm_2_sqr(im1) );
```

访问图像中正方形或长方形的部分，不必大费周折，也不必搬动许多东西#footnote[译注　原文的注释说的是“左下象限”。但代码给出的是从中心到右下角的长方形，译文据代码改为“右下象限”。]：

```cpp
im1 = 2*pattern; im2 = pattern;
rowcol rightbottom(im1.q_nrows()-1,im1.q_ncols()-1);
rowcol center(im1.q_nrows()/2,im1.q_ncols()/2);
                                // 只修改右下象限
                                // 之内的像素
im1.rectangle(center,rightbottom) -= 2*pattern;
assert( !(of_every(im1) == 2*pattern) &&
        !(of_every(im1) != 2*pattern) );
```

图像的输入输出：读写 PGM、XWD 和 G 组（灰度）TIFF 6.0 格式的文件，自动识别输入图像的文件格式：

```cpp
                                // 注意这个“扩展”文件名
IMAGE raw_image = read_image("zcat ../pictures/lenna.tiff.Z |");
IMAGE image = raw_image.square_of(256,rowcol(120,100));
image.write_tiff("/tmp/ior","Original image");
image.display("Image to display");
image.write_pgm("| xv -");      // 显示图像的另一种方法
```

图像的缩小、拉伸和强制转换。强制转换是指，不管两幅图像的尺寸如何，都可以把一幅赋给另一幅，源图像会缩小或拉伸到合适的尺寸。尺寸之比可以是任意的，绝对任意：

```cpp
Test_image = pattern;
IMAGE blown_out = expand_twice(Test_image);
IMAGE blown_shrunk = shrink_twice(blown_out);
assert( blown_shrunk == Test_image );

IMAGE shrunk(Test_image.q_nrows()/3+1,
             Test_image.q_ncols()/2,Test_image.q_depth());
shrunk.coerce(Test_image);
IMAGE vert_stretched(Test_image.q_nrows()+7,
                     Test_image.q_ncols(),Test_image.q_depth());
vert_stretched.coerce(Test_image);
assert( vert_stretched.rectangle(rowcol(0,0),
                                 rowcol(Test_image.q_nrows()-1,
                                        Test_image.q_ncols()-1))
    == Test_image );
```

注意，最后一个操作含有从长方形到图像的隐式转换。

=== 像素迭代器

要“扫过”整幅图像，也就是按一定的次序处理每一个像素，最自然、最高效的方法是利用 `PixelAction` 的高级像素操作。不必写遍历图像所有行和列的循环，只需指定对当前像素执行的动作。迭代由软件包负责，这比 `for()` 循环更高效。迭代逐行走过所有像素，你可以利用这一点。`PixelAction` 告诉你正在访问或修改的像素的位置，而 `PixelWiseAction` 不告诉。后者当然更快。

例如，下面这段代码求出图像所有像素的平方，并验证结果：

```cpp
{
  IMAGE im = zero(Test_image); IMAGE im1 = zero(im);
  im = pattern;
  im.square_of(size,rowcol(0,0)) = -1;
  im1 = im;
  class SqrImage : public PixelWiseAction {
    void operator() (GRAY& pixel) { pixel = sqr((GRAY_SIGNED)pixel); }
    public: SqrImage(void) {}
  };
  to_every(im1).apply(SqrImage());
  assert( sum_over((Rectangle)im1) == norm_2_sqr(im) );
}
```

顺便说一句，为此目的，用查找表更好（见下文）。下一个例子制作细条纹图像，这里当前像素的位置就#emph[很]重要了：

```cpp
class MakeVStripes : public PixelAction
{
  GRAY pattern;
  void operation(GRAY& pixel, const card row, const card col)
  { pixel = col & 1 ? pattern : 0; }
  public: MakeVStripes(const GRAY _p) : pattern(_p) {}
};
Test_image.apply(MakeVStripes(pattern));
```

最后，下面这段取自验证代码的程序，检查像素动作是否确实逐行执行。一个迭代器给每个像素赋值，值就是该像素相对于图像开头的偏移量；另一个迭代器检查所赋的值。

```cpp
{
  cout << "检查 PixelAction 是否逐行执行" << endl;
  class assign_pixels : public PixelAction {
    const card test_im_nrows, test_im_ncols;
    void operation(GRAY& pixel, const card row, const card col)
    {
      pixel = col + row*test_im_ncols;
    }
  public: assign_pixels(const IMAGE& im) :
    test_im_nrows(im.q_nrows()), test_im_ncols(im.q_ncols()) {}
  };
  Test_image.apply(assign_pixels(Test_image));

  class check_pixels : public ConstPixelAction {
    GRAY curr_value;
    void operation(const GRAY pixel, const card, const card)
    { assert(pixel == curr_value++); }
    public: check_pixels(void) : curr_value(0) {}
  };
  Test_image.apply(check_pixels());
}
```

=== 图像流

`IMAGE`“流”是#emph[安全的]像素指针：

```cpp
void write_pixmatrix(const IMAGE& image, EndianOut& file)
{
        // 一次写出整个像素矩阵
 Image_istream im_stream(image);
 while( !im_stream.eof() )
   file.write_byte(im_stream.get());
}
```

上例中的整个迭代都是内联的；与典型的 STL 迭代器相比，它所需的健全性检查也较少。必须强调，图像流（与普通的流一样）是安全的：即使你“忘了”检查 `eof()`，程序也不会陷入无限循环，不会弄乱内存。为同样的目的，也完全可以动用普通的 iostream（开销稍高）。再说一遍，在上面的代码中，每次迭代只作一次检查，对 `im_stream` 的所有操作都是内联的。所以，这段代码与“传统的”代码运行得同样快，只是更安全。

=== 惰性图像

惰性图像是表示制作图像的“配方”的对象。如果需要把图像对象作为函数的返回值传出，应当改为返回惰性图像。只有在需要完整图像的时候，在需要它的地方，才把它展开：

```cpp
IMAGE map = FractalMap(order);
```

`FractalMap` 是#emph[类]，而不是简单的函数。不管看上去多么像返回一个对象，两者有#emph[天壤]之别。`FractalMap()` 构造一个 `LazyImage`，只有几个字节大小的对象。专门的构造函数 `IMAGE(const LazyImage& recipe)` 按照配方，就地制作分形图。一个像素都不用搬动！

由于 `FractalMap` 是类，可以派生它的子类来改变默认的行为。在下例中，派生类用高斯噪声发生器覆盖了默认的均匀噪声发生器，这样产生的云往往更好看：

```cpp
class GaussNoise : public FractalMap
{
public:
  GaussNoise(const card order)
    : FractalMap(order) {}
  inline int get_noise(const card scale) const {
    long sum = 0;
    for(register int i=0; i<12; i++)
      sum += random();                        // 使结果保持在
    return (scale * (sum-(6<<15)))>>17; }     // [-scale/2,scale/2] 之内
};

IMAGE map(type == 0 ? FractalMap(order) : GaussNoise(order) );
```

如果需要以某种特定的方式构造图像（例如从文件或数据库中读入，或者解码、解压缩），然后返回它，这种技术特别有用。

```cpp
cout << "\t放大带有小污点的均匀图像\n";
Test_image = pattern;
Test_image(0,0) = 1;
Test_image(1,1) = 0;
IMAGE blown_out = expand_twice(Test_image);
class BlowImage : public LazyImage
{
  const IMAGE& orig_image;
  void fill_in(IMAGE& im) const
  {
    for(register card i=0; i<im.q_nrows(); i++)
      for(register card j=0; j<im.q_ncols(); j++)
        im(i,j) = orig_image(i/2,j/2);
  }
public:
  BlowImage(const IMAGE& image) :
    LazyImage(2*image.q_nrows(),2*image.q_ncols(),image.q_depth()),
    orig_image(image) {}
};
IMAGE another_blown_out = BlowImage(Test_image);
assert( another_blown_out == blown_out );
```

其实，函数 `zero(const IMAGE&)`、`expand_twice(const IMAGE&)`、`shrink_twice(const IMAGE&)` 以及所有读图像的函数（`read_tiff(const char [], const bool)` 等），返回的都是 `LazyImage`。因此，这些函数避免了一切不必要的像素搬动。

=== 图像滤波：卷积、中值与形态学

软件包支持多种图像滤波技术：卷积、中值和形态学滤波。它们经过#emph[高度]优化，速度#emph[非常]快。所有的滤波都就地进行。据我个人的经验，读入图像所花的时间明显多于对它滤波的时间。卷积滤波和中值滤波可以只用于行，只用于列，也可以同时用于行和列。还支持一般的、不可分离的二维滤波。卷积核的系数可以是整数，也可以是有理数；在后一种情形，分母可以指定为 2 的整数次幂，也可以是任意整数。请注意，对计算机来说，浮点数就是有理数。卷积算法针对所有这些特殊情形都作了优化。

```cpp
Test_image = vert_line;
to_every(filter(Test_image).
         conv(conv_kernel(1,2,1),FilterIt::Columns))>>=2;
verify_identity(Test_image,vert_line);
verify_identity(filter(Test_image).
                conv_col(conv_kernel(1,2,3,CommonDenom(6))),vert_line);
verify_identity(filter(Test_image).
                conv(conv_kernel(0,2,0,over_2_up(1))),vert_line);
                            // 真正的二维滤波……
Matrix3x3 kernel_matrix = {0,3,0, 0,4,0, 0,1,0};
verify_identity(filter(Test_image).
                conv(conv_kernel(kernel_matrix,over_2_up(3))),vert_line);

expected = 0;
expected.rectangle(rowcol(0,vert_line.q_ncols()/2-1),
                    rowcol(vert_line.q_nrows()-1,
                           vert_line.q_ncols()/2+1)) = -seed;
verify_identity(filter(Test_image=vert_line).
                conv(conv_kernel(1,1,1),FilterIt::Rows),expected);
.....
Matrix3x3 kernel_matrix1 = {1,2,3, 2,4,6, 3,6,9};
verify_identity(filter(Test_image=hor_line).
                conv(conv_kernel(kernel_matrix1,CommonDenom(36))),
                expected);
```

下面这段取自验证代码的程序（有意编造的），通过滤波使图像发生相移：

```cpp
expected = small_sq(0,0);
expected.square_of(2,rowcol(sq_row-1,sq_col-1)) =
  small_sq.square_of(2,rowcol(sq_row,sq_col));
verify_identity(filter(Test_image=small_sq).
                conv(conv_kernel(0,0,2,over_2_up(1))),expected);
```

软件包支持窗口大小为 3 和 5 的中值滤波。可以只按行，只按列，或者#emph[既]按行又按列来滤波。最后一种等价于用菱形窗口作二维中值滤波。

```cpp
verify_identity(filter(Test_image).median(FilterIt::RowsAndColumns,3),
                expected);
verify_identity(filter(Test_image).median(FilterIt::RowsAndColumns,5),
                expected);
```

`FilterIt` 类（它的方法执行上面所有的滤波、卷积和替换）基本上是语法糖；不能在栈上或堆上显式地构造这个类的对象。使用这个类的唯一方法，是写成

```cpp
filter(image).median(RowsAndColumns);
```

等模式。再说，也只有这样使用它才有意义。因此，函数 `filter()` 构造一个#emph[临时的] `FilterIt` 对象，可以对它应用 `FilterIt` 的各种方法，来作滤波、查表替换等。每个这样的方法，例如

```cpp
filter(image).translate(lookup,LookupT::CoerceFringes);
```

都返回操作（在上例中是替换）之后的图像的引用。所以可以把操作串接起来，如

```cpp
assert( of_every(filter(Test_image=diverse_image).
  translate(map,LookupT::LeaveFringes)) != seed );
```

=== 查表替换

查表替换非常强大，也非常快。的确，一幅典型的 512×512、8 位深的灰度图像，有四分之一兆个像素，却只有 256 个可能的像素值。因此，如果想按

```
new_pixel(i,j) = f(old_pixel(i,j))
```

制作新图像，最快的办法是创建一张查找表，把它填好，即 `lookup(i) = f(i)`，`i=0..255`，然后执行

```cpp
filter(image).translate(lookup,LookupT::CoerceFringes);
```

把“图像”中所有的“旧像素”替换成“新像素”的值。第二个参数 `LookupT::CoerceFringes` 或 `LookupT::LeaveFringes`，决定怎样处理（可能有的）落在查找表范围之外的像素。注意，查找表可以有任意多项，哪怕只有一项。

下例把所有值为 2 的像素改为 3：

```cpp
LookupT map(LookupT::MapTo(2,3));
assert( of_every(filter(Test_image=diverse_image).
  translate(map,LookupT::LeaveFringes)) != 2 );
```

（`assert` 语句确保变换后的图像中没有留下值为 2 的像素）。

稍作修改，

```cpp
verify_pixel_value(filter(Test_image=diverse_image).
                translate(map,LookupT::CoerceFringes),3);
```

就使所有的像素都具有同一个值，3。查找表是不是很强大？

创建查找表的方法有许多种：分配一张空白的表再填好；针对特定的图像深度创建恒等查找表，再修改几项；或者把已有的查找表复合起来。

=== 非确定性滤波

非确定性滤波是一种特殊的滤波。表面上看，它是用 3×3 窗口所作的普通平滑（模糊、平均）。奥妙在于，有些像素可能安然无恙地逃过平均。像素幸免的机会取决于它在邻域中有多突出，并由一个专门的参数，即温度来控制。温度为零，意味着总是执行平均；把温度设为最大像素值的 10 倍，即使是最突出的像素，在 90% 的情形也会幸免。

```cpp
                    // 温度为 0，意味着总是
                    // 执行平均
verify_identity(filter(Test_image=vert_line).nondet_average(0),expected);
                    // 如果温度 > 0，一些像素被平均，
                    // 但也有一些幸免
assert( !( of_every(filter(Test_image=vert_line).nondet_average(50))
         == expected ));
                            // vert_line 的有些像素不应改变
assert( !( of_every(Test_image) != -seed ) );
assert( !( of_every(Test_image) != -seed/3 ) );// 但有些像素应当改变
```

分形云，即 `FractalMap`，经过非确定性滤波之后特别好看。非确定性平均打破了分形图像所特有的折痕。云看上去就相当逼真了……

=== 读写 TIFF 文件

读 TIFF 文件时，可以查出私有标签或非必需标签的值。同样，也可以往即将创建的 TIFF 文件中加入任何可选标签或私有标签。下面的例子取自一个项目，它复制 TIFF 文件，自动压缩或展开像素矩阵，并保留可能出现的所有私有标签。

```cpp
class MIFInfo: public MaybeCompressedStrips, public TIFFUserAction
{
  char * tag_description;       // 相应标签的值
  int photometry;
  bool was_compressed;
  static const short pixmatrix_tags[]; // 像素矩阵特有的标签
public:
  MIFInfo(EndianIn& _tiff_file);
  void operator() (TIFFBeingMadeDirectory& directory) const;

  bool q_was_compressed(void) const     { return was_compressed; }
  bool q_pixmap_tag(const short tag) const;
  EndianIn& q_tiff_file(void) const     { return tiff_file; }
};
```

可以这样查出任何标签的值：

```cpp
                // 记下 TIFF 文件目录中的
                // 一些特定信息（只为方便）
MIFInfo::MIFInfo(EndianIn& _tiff_file)
  : MaybeCompressedStrips(_tiff_file)
{
  photometry = look_up(TIFFTAG_PHOTOMETRIC,PHOTOMETRIC_MINISBLACK);
  assert( photometry == PHOTOMETRIC_MINISBLACK ||
          photometry == PHOTOMETRIC_MINISWHITE );

  if( (tag_description = read_str(TIFFTAG_IMAGEDESCRIPTION)) == 0 )
    tag_description = strdup("no description");
  was_compressed =
        look_up(TIFFTAG_COMPRESSION,COMPRESSION_NONE) !=
        COMPRESSION_NONE;
}
```

而往正在构造的 TIFF 文件中加入新标签的方法如下。全部“诀窍”就在于把 `TIFFUserAction` 对象传给函数 `IMAGE::write_tiff()`：

```cpp
                // 除了像素图特有的标签以外，把所有标签
                // 从输入 TIFF 文件克隆到输出文件
void MIFInfo::operator() (TIFFBeingMadeDirectory& directory) const
{
  class tag_adder : public TIFFDirIter  // 克隆器
  {
     const MIFInfo& mif_info;
     TIFFBeingMadeDirectory& directory;
     void operator() (const TIFFFileItem& item) const
     {
       if( mif_info.q_pixmap_tag(item.tag) )
         return;                // 不克隆像素图特有的标签
       directory += CloneTIFFDE::New(item,mif_info.q_tiff_file());
      }
  public:
      tag_adder(const MIFInfo& _mif_info,
                TIFFBeingMadeDirectory& _directory)
           : mif_info(_mif_info), directory(_directory) {}
  };
  for_each(tag_adder(*this,directory));
}

class InputMIFImage : public LazyImage, public MIFInfo
{
  void fill_in(IMAGE& im) const;
public:
  InputMIFImage(EndianIn& file);
};

void main(const int argc, const char * argv[])
{
  .....
  EndianIn in_file(argv[1+noptions]);
  InputMIFImage mif_file(in_file);
  IMAGE image = mif_file;
  if( mif_file.q_was_compressed() )
  {                             // 输入图像是压缩过的
   image.write_tiff(output_file_name,"",mif_file);
   message("输入文件已解压缩到文件 '%s'\n",
           output_file_name);
  }
  ....
}
```

在 MacHack'96 上报告的论文，较为详细地讨论了惰性对象、迭代器、图像流等，可从 #link("https://okmij.org/ftp/MacHack96/")[MacHack96 页面]下载。

== 宏伟计划

- 用于查找表各项的类似 `PixelAction` 的类。
- `PixelAction` 的方法 `operation(GRAY& pixel)` 应当返回 `bool`（如果返回假，就终止遍历）。也许应当另有一个类，如 `PixelControlledAction`（还能指定从哪里开始遍历，在哪里、什么时候结束），或者长方形的遍历类；还要给长方形加上 `q_nrows()`/`q_ncols()`。
- 长方形的 DCT、Hadamard 等变换？
- 使 `PixelAction` 的方法 `operation()` 成为非虚方法，并把 `IMAGE::apply()` 做成以类似 `PixelAction` 的类为参数的模板（等 gcc 开始支持成员函数模板时）。
- `IMAGE`、`LookUp` 等的模板成员函数 `for_each(Action)`、`for_each(Action,Another_image)` 等，以及 `find_first()`。
- 增加跨度（推广 `rowcol`）：一维跨度、二维跨度，也许甚至有区域（非长方形的跨度）。增加以跨度为参数的 `IMAGE` 构造函数。用跨度作广义的下标，来取图像的切片。
- 增加 `LazyMask`，以便像 Matlab 那样写 `B(A==5) = 4;`（即对所有的 i 和 j，`if(A(i,j) ==5) B(i,j) = 4;`）。
- 简单的彩色图像，以及各种三刺激值表示之间的变换。
- 支持长方形加到图像上，图像加到长方形上，以及长方形与图像的比较。
- 增加 5 点核的卷积。
- 增加类似 STL 的“迭代器”（其实是访问器），用来访问图像的每个像素（还有限于一行、一列的访问器，以及长方形上的迭代器）。长方形其实必须是迭代器：`for_each<Rect_iterator>(Rect()) += ^=` 等操作，它们接受一个流，对它应用给定的操作。于是整个设计应当如下：一个数据类，只持有一块内存；该类上的一个迭代器，提供对这块内存的线性（顺序）访问；一个接口类，提供对某些行或列的访问；还有一个接口类，提供真正的随机访问（只有这个类才应当有列索引，以便更快地访问）。
- 增加取出分数位置上的像素（并作插值）的例程，可用于变形和缩放。见 Apple《develop》第 10 期“Drawing in GWorlds... Subpixel sampling”（第 70 页）。可以用在通用的图像映射例程中（比如把图像旋转任意角度等）。
- 在 `IMAGE::coerce()` 中只用整数算术（按 Bresenham 的精神）。
- 增加类 `IMAGETile`，处理图像文件的一部分，而#emph[不]把它全部装入内存。说明怎样逐块执行卷积等操作。
- LaplPyr：`pyramid_io` 中模板的模板（本身又是模板的模板）。把“带状”金字塔看作彼此交错的 4 棵四叉树的集合；对这些“子”树作“父子”遍历。
- LaplPyr：以另一种方式处理零树：不把 LaplPyr 的节点标记为“已预测”、“孤立零”等，而是尝试深度优先地给顶点编码，所用的模型使一个零会提高所有其他顶点也为零（或小于某个阈值）的机会。
- LaplPyr：除了 0 之外，也预测 -1 和 1；反量化时，有时把 0 反量化为 1 或 -1（也许取决于上面的预测？还是邻居？）。
- 增加位移映射。#quote[位移映射利用一幅图像（位移图）中像素的亮度值，来移动另一幅图像（目标）中的像素。位移图中 100% 的白色像素，使相应的目标像素向一个方向移动用户指定的距离（正偏移）；100% 的黑色像素使目标像素移动同样的距离，但方向相反（负偏移）。50% 的灰色像素不产生偏移，其他灰度的像素产生的偏移小于用户指定的距离。正的偏移值通常表示向左和向上移动，负值通常表示向右和向下移动。注意，位移图也可以是彩色（即多通道）图像。这时一个通道控制垂直位移，另一个通道控制水平位移。]#footnote[译注　最后一句的原文，两处都写作“垂直位移”，当有一处为“水平位移”之误。]见“Distorted Reality - the Magic of Displacement Mapping”，Macworld，1998 年 4 月，第 114 页。文章举了几个例子，用这种用途颇广的技术制造许多特殊效果。
- 注意 `http://www.inforamp.net/~poynton/ColorFAQ.html`。
- 注意 Wm. Douglas Withers 的“Augural Image Zooming”，DDJ，2000 年 8 月，第 48–58 页。聪明的缩放：怎样放大图像，而仍然保持清晰。算法极为巧妙：基本上是基于邻域的线性预测器，预测的参数是自适应的。结果令人惊叹。这种算法是商业软件包“PICTools ePIC”的一部分，代码见 DDJ 网站。
- 注意 OpenCV 库。这个库内容非常丰富，但接口糟透了。我认为 `to_every(im1) += of_every(im2);` 远胜于 `iplAdd(im1,im2,im1);`。

== 修订历史

*2.4 版，2000 年 12 月*

- 花哨的 `Image` 构造函数没有了，它们已纳入惰性图像（见上面的讨论）。
- 改变了 `PixelAction` 和 `ConstPixelAction`：它们现在是纯接口，当前元素的下标作为参数传给接口的 `operation`。
- `PixelPrimAction` 换成了 `PixelWiseAction`/`PixelWiseConstAction`，分别用于可写的和 const 的 `PixelWise` 流。
- 图像与标量之间的操作，以及图像之间的逐像素操作，都通过专门的 `PixelWise` 流来实现。const 类型更好，功能也更好。
- 求图像的范数以及两幅图像之差的范数的函数，不再是 `IMAGE` 类的成员函数。求范数的函数不再需要对图像的特权访问，用适当的 `ConstPixelWise` 操作就能轻而易举地实现。
- 真正的 `IMAGE()` 复制构造函数。要分配与另一幅图像一样大小的空白图像，请用 `IMAGE a = zero(b);`。
- 图像的读入通过 `LazyImage` 来完成。因此，相应的函数不再是 `IMAGE` 类的方法，增加读新图像格式的函数，也就不再需要改动 `IMAGE` 的接口。
- 测试（验证代码）大体上没有改变，只在几处插入了 `to_every()`/`of_every()`。这说明图像接口有多少保持不变。
- 更好的 Makefile。
- 修饰了代码，使 gcc 2.95.2 编译器满意。

*2.3 版，1996 年 7 月*

- 增加了 `Image_istream`/`Image_iostream`，几个模块（`read_pgm.cc`）已改为利用这些图像流。
- 凡是涉及图像下标（必须都是非负的）之处，一律使用 `card` 数据类型。
- 大幅改写了 TIFF 文件的读写：代码更优雅；用户现在可以读写私有标签；增加了对 TIFF 6.0 的一些额外数据类型（SBYTE、FLOAT 等）的支持；增加了对 TIFF IFD 项的迭代和克隆（用于复制 TIFF 文件并稍作修改）。
- 新的、更快的生成云的算法，产生的云也更平滑，清晰度可以控制。
- `FilterIt`：把它做成真正的包装类，不能显式地构造（然后悬在那里）。这使设计更安全，而没有任何运行时代价。
- 增加了非确定性的 3×3 平均，可以放过一些像素。像素幸免的概率取决于它有多突出，以及“温度”。
- 增加了用 3×3 核的一般二维卷积滤波。

*2.0 版，1995 年 7 月*

- Makefile 对用户友好得多。
- 引入 `card`（用 typedef 定义为 `unsigned int`），用于行和列的尺寸、下标以及其他总是非负的量。
- 增加了 `PixelAction` 和 `PixelPrimAction`，这些类对每个像素执行特定的（可能非常复杂的）操作，或者不管像素的位置（`PixelPrimAction`），或者考虑它的位置（`PixelAction`）。图像逐行遍历。
- 引入 `LazyImage`（应当返回它，而不是 `IMAGE`）。
- 在适当的地方使用 `bool`。
- 去掉了 GNU 扩展，代码非常可移植。
- 种种优化。
- `IMAGE::operator()`：现在在 const 上下文中返回 `GRAY`（像素本身），否则返回像素的引用。
- `read_xwd`/`read_pgm` 使用带 `PixelAction` 的“新风格”。
- 重写了中值滤波；现在可以只按行，只按列，或者既按行又按列来作。它经过高度优化，应当非常快。
- 增加了卷积：按行、按列，以及可分离的二维卷积。非常高效：核的系数可以是整数、公分母为 2 的幂的有理数，以及一般的有理数。三种情形分别处理（但方式统一），而且非常高效（几乎达到极限）。滤波“就地”进行。
- 增加了把图像拉伸或缩小到合适尺寸的赋值（`IMAGE::coerce()`），拉伸和缩小的比例可以是任意的！（原图像和被赋值的图像，尺寸可以是任何值，比例不一定是整数。）
- 增加了查表变换。

*1.15 版，1995 年 2 月 8 日。* 表面的改动，使 gcc 2.6.3 满意，并适应新版的 `endian_io.h`。

*1.14 版，1994 年 3 月 24 日（先前发表在 comp.sources.misc 上）*

- 增加了对读写 PGM 和 TIFF 图像文件格式的支持（在原有的 XWD 格式之外）。默认写成 XWD 格式。
- 增加了图像直方图均衡化。
- 把 `Square_area` 类推广为 `Rectangle` 类，后者处理图像的任意长方形区域。
- 增加了比较谓词，检查一个整数与图像所有像素之间的关系。
- 增加了 `Abs()`，用来消除负的像素，还可以对图像的每个像素应用用户提供的任意函数。
- 增加了 `rowcol` 上的 `+`、`-`、`*`、`>>` 和 `<<` 操作（返回 `rowcol`）。
- 增加了 `rowcol` 类对象的赋值、比较和算术（偏移）。
- 增加了求像素的极值，以及为显示而对图像作归一化。

*1.1 版，1992 年 4 月 3 日。* 最初的版本。
