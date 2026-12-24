#import "../common.typ": *

= 读取 TIFF 文件 <oleg-tiff>

#note[原文：#link("https://okmij.org/ftp/Scheme/tiff.txt")[\[ANN\] Reading TIFF files]，2003 年 10 月 7 日发布在新闻组 comp.lang.scheme 上。索引页条目见 #link("https://okmij.org/ftp/Scheme/binary-io.html#tiff")[Handling a TIFF file]（已收入本文集的《二进制 I/O 及其应用》）。]

现在宣布一个用来读取和分析 TIFF 图像文件的 Scheme 库。可以用这个库取得 TIFF 图像的尺寸、名称和说明、分辨率以及其他元数据，然后可以载入像素矩阵或颜色表。附带的程序 tiff-prober 以原始的和修饰过的两种格式打印 TIFF 字典。

- #link("https://okmij.org/ftp/Scheme/lib/tiff.scm")，依赖于 `util.scm`、`char-encoding.scm`、`myenv.scm`
- #link("https://okmij.org/ftp/Scheme/tests/vtiff.scm")，另见同一目录中的 `gnu-head-sm.tif`
- #link("https://okmij.org/ftp/Scheme/tiff-prober.scm")

特性：

- 库能处理以两种字节序写成的 TIFF 文件。
- TIFF 目录在某种程度上当作 SRFI-44 的不可变字典汇集来处理。只实现了 SRFI-44 最基本的方法，包括左折叠迭代器和 `get` 方法。
- 可扩展的标签字典在符号标签名与数字标签名之间互译，标签的值也是如此。
- 库附带的标签字典含有 TIFF 6 的所有标准标签及其值。用户可以加入自己的私有标签的定义。
- 库能处理下列类型的 TIFF 目录值：（有符号和无符号的）字节、短整数、长整数、有理数；ASCII 字符串。
- 特别注意了正确处理总长度不超过 4 字节的值。
- 数组值（包括图像矩阵）作为同质向量（SRFI-4）返回。
- 值是惰性读取的。如果只关心图像的尺寸，就不会载入图像矩阵本身。

下面是对 GNU 头像的图像（由 xv 从 JPEG 转换成 TIFF）运行 tiff-prober 的结果。但愿使用和分发该图像不会有版权问题。

```
Analyzing TIFF file tests/gnu-head-sm.tif...
There are 15 entries in the TIFF directory
they are
TIFFTAG:IMAGEWIDTH, count 1, type short, value-offset 129 (0x81)
TIFFTAG:IMAGELENGTH, count 1, type short, value-offset 122 (0x7A)
TIFFTAG:BITSPERSAMPLE, count 1, type short, value-offset 8 (0x8)
TIFFTAG:COMPRESSION, count 1, type short, value-offset 1 (0x1)
TIFFTAG:PHOTOMETRIC, count 1, type short, value-offset 1 (0x1)
TIFFTAG:IMAGEDESCRIPTION, count 29, type ascii str, value-offset 15932 (0x3E3C)
TIFFTAG:STRIPOFFSETS, count 1, type long, value-offset 8 (0x8)
TIFFTAG:ORIENTATION, count 1, type short, value-offset 1 (0x1)
TIFFTAG:SAMPLESPERPIXEL, count 1, type short, value-offset 1 (0x1)
TIFFTAG:ROWSPERSTRIP, count 1, type short, value-offset 122 (0x7A)
TIFFTAG:STRIPBYTECOUNTS, count 1, type long, value-offset 15738 (0x3D7A)
TIFFTAG:XRESOLUTION, count 1, type rational, value-offset 15962 (0x3E5A)
TIFFTAG:YRESOLUTION, count 1, type rational, value-offset 15970 (0x3E62)
TIFFTAG:PLANARCONFIG, count 1, type short, value-offset 1 (0x1)
TIFFTAG:RESOLUTIONUNIT, count 1, type short, value-offset 2 (0x2)

image width:    129
image height:   122
image depth:    8
document name:  *NOT SPECIFIED*
image description:
  JPEG:gnu-head-sm.jpg 129x122
time stamp:     *NOT SPECIFIED*
compression:    NONE
```

其中 TIFF 目录的转储由下面这行代码产生：

```scheme
(print-tiff-directory tiff-dict (current-output-port))
```

要确定图像的宽度，就写

```scheme
(tiff-directory-get tiff-dict 'TIFFTAG:IMAGEWIDTH not-spec)
```

要确定压缩方式（以符号表示），就求值

```scheme
(tiff-directory-get-as-symbol tiff-dict 'TIFFTAG:COMPRESSION not-spec)
```

如果图像目录含有私有标签，就会像下面这样打印：

```
private tag 33009, count 1, type signed long, value-offset 16500000 (0xFBC520)
private tag 33010, count 1, type signed long, value-offset 4294467296
                                                                 (0xFFF85EE0)
```

用户可以提供自己的私有标签的字典，从而享受符号标签名到数字标签名的自动翻译。

验证代码 `vtiff.scm` 包含函数 `test-reading-pixel-matrix`，演示怎样把图像的像素矩阵载入 `u8vector`。代码能处理单个或多个条带（strip）。

可移植性：库本身，即 `tiff.scm`，依赖于 R5RS 的下列扩展：同质向量（SRFI-4）；`ascii->char` 函数（在许多系统上就是 `integer->char`）；简单的 `define-macro`（很容易改写成 `syntax-rules`）；`let*-values`（SRFI-11）；记录（SRFI-9）。其实代码使用 Gambit 原生的 `define-structure`，它很容易改写成 SRFI-9 记录。Scheme 系统应当能表示 32 位整数的全部范围，并应支持有理数。

最成问题的扩展是带字节序的端口（endian port）。TIFF 库假定存在具有下列操作的数据结构：

```
endian-port-set-bigendian!::   EPORT -> UNSPECIFIED
endian-port-set-littlendian!:: EPORT -> UNSPECIFIED
endian-port-read-int1:: EPORT -> UINTEGER (byte)
endian-port-read-int2:: EPORT -> UINTEGER
endian-port-read-int4:: EPORT -> UINTEGER
endian-port-setpos:: EPORT INTEGER -> UNSPECIFIED
```

库只用这些方法来访问输入端口。如果假定 `char->integer` 与 `read-char` 的复合产生一个字节，并把整个文件读入字符串或 `u8vector`（SRFI-4），就可以在 R5RS Scheme 系统中实现这种端口。显然，这种解法有时并不令人满意。因此，tiff-prober 和验证代码 `vtiff.scm` 依赖于 Gambit 专用的代码。所有主要的 Scheme 系统都能以类似的方式实现带字节序的端口，可惜各有各的办法。
