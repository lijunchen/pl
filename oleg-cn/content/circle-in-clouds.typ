#import "../common.typ": *

= 在云中穿行与盘旋（附 C++ 源代码） <oleg-circle-in-clouds>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/circle-in-clouds.txt")["virtual" circling around in clouds (w/ C++ source)] 与 #link("https://okmij.org/ftp/cpp-digest/flight_thru_clouds.txt")[Simple virtual reality thing - flight thru clouds (w/ C++ source)]，分别于 1995 年 12 月 8 日和 1994 年 7 月 20 日发布在新闻组 rec.games.programmer 和 comp.lang.c++ 等处。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#circle-in-clouds")[Virtual circling around in clouds]（已收入本文集的《C++ 帖子选集》）。]

== 穿云飞行

不久前，Tim Clarke 介绍了他的程序的内部构造，这个程序生成火星般的景观，并在上面飞行。程序 MARS.EXE 实在太酷了！rec.games.programmer 上的那篇文章也很鼓舞人心，于是我着手编写自己的程序。我只依据那篇文章（提醒一句：文中有几处笔误），几乎从头推导并实现了算法。

C++ 源代码和（Mac 的）可执行文件存放在标准的地方：info-mac，

#link("ftp://sumex-aim.stanford.edu/info-mac/games/flight-thru-clouds.hqx") \
#link("ftp://sumex-aim.stanford.edu/info-mac/dev/src/flight-thru-clouds-cpp.hqx")（源代码）

以及 wu-archive（`ftp.wustl.edu:/systems/mac/info-mac`）和其他站点上的 info-mac 镜像。

程序用 C++ 写成（三维绘制与摆弄 Mac GUI 明确分开），所以相当可移植。当然，从 C++ 源代码中弄懂这种技术，也比从汇编代码中容易。我已把程序移植到 X Windows（使用平台无关的 GUI 构建工具 XVT）。

源代码的注释（过于）详尽。源文件 `project_3D.cc` 含有（我所能写出的）对三维绘制技术最完整的描述，注释有 100 多行：背景解释、方程、伪代码和实际的代码（还有定点算术的花招：嘿，这里没有浮点数）。

可执行文件比 Tim 的大，一部分原因是，在 Mac 窗口中绘图需要多加小心（不像 PC 上常见的策略那样，把 VRAM 完全据为己有），还有一部分原因是多余的脂肪太多。比方说，代码中只要有一处引用了 `printf()`，哪怕根本没有用到，它就会把整个 I/O 软件包都拖进来，那可不少！不过，两个主要模块 `FractalMap.cc` 和 `project_3D.cc` 的目标代码不到 7K（与 Tim 的 5K 相当。而且，嘿，这不是汇编，这是 C++！）。

我尽量优化程序，又不过多地牺牲通用性。比方说，图像的尺寸既然是 128，本来可以把截取写成

```cpp
y_map = y & 127
```

而不是（但愿更明白的）

```cpp
y_map = y % map.q_nrows()
```

其实在后一种情形中，如果我确信（我确实确信）`y` 非负，而且本身不大于 `2*map.q_nrows()`，我宁可用

```cpp
if( (y_map = y) >= map.q_nrows() ) y_map -= map.q_nrows();
```

你知道，减法比除法（或取模）快。不过，逻辑与更快。

顺便问一句，你觉得下面这个怪招怎么样？

```cpp
OneViewScanline * curr_scanline = &scanline1,
                * prev_scanline = &scanline2;
                                      // 注意 curr_scanline ^ pointer_diff
                                      // 得到 prev_scanline，
                                      // 反之亦然
int pointer_diff = (long int)curr_scanline ^ (long int)prev_scanline;
     ............
                                      // 交换指针
(long int&)curr_scanline ^= pointer_diff;
(long int&)prev_scanline ^= pointer_diff;
```

强制转换成不同的指针类型很常见，但我没有（经常）见到转换成引用的。这里需要它来得到左值。顺便说一句，GCC 吃得下它，而 Symantec C++（7.0.1 之后）却噎住了……（内部编译器错误）。不过，GCC 也会死在某些嵌套类的声明上（又是内部编译器错误，真讨厌！〈叹气〉）

== 在云中盘旋

不久前，我上传了一个程序（源代码加应用程序），它生成云（我希望像金星的景观），并在上面“飞行”。现在通报 Venus 的新版本，它其实几乎是完全重写的。它叫 flight-around-in-clouds（在云中盘旋飞行），因为它，嗯，真的在云中（或者在你提供的任何高程图上）#emph[盘旋]。现在它有两个窗口：一个从上方俯视云和你的飞机，另一个是从驾驶舱看出去的景象。盘旋时，或者改变高度、焦距等观察参数时，景象随之变化。没错，现在有仪表可以作这些调整了。

网页上有新旧两次飞行的几张屏幕截图，还有指向 CompactPro 档案的链接，档案中含有完整的源代码和 PowerMac 应用程序。代码也可以通过你喜欢的 Info-Mac 镜像，从 `info-mac:/game/circle-in-clouds-ppc.hqx` 取得。

这个程序其实可以接受任何高度图，在上面飞行或平移：主函数只是创建一个 `VenusDialog` 对象

```cpp
VenusDialog venus_dialog(image);
```

把高程图传给它，就完事了。当然，你还应当提供 CLUT（颜色查找表）和默认的调色板（它们说明怎样给图的高程值着色）。顺便说一句，高程图不必是周期性的。

代码#emph[不]使用 QuickDraw3D。也就是说，所有的绘制和图形都由程序自己完成。当然，代码的某些部分是 Mac 专用的（提供一些花招，还有一些更通用、但愿也有用的东西，如处理全彩 Mac 窗口、用户项、对话框、屏幕外 GrafWorld、ValueControl 等的小型类库）。不过，绘制代码与 Mac 的任何特性无关，稍加修改就能用在其他平台上。

readme 文件更详细地说明档案中有什么、程序怎样使用。源代码的注释很多（但愿恰到好处）。
