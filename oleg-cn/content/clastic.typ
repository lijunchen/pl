#import "../common.typ": *

= 生成纹理的函数式方法 <oleg-clastic>

#note[原文：#link("https://okmij.org/ftp/Computation/Impressions/Clastic.html")[Functional Approach to Texture Generation]，作者最后更新于 2026 年 8 月 6 日。]

- 引言
- 主动的与被动的光栅图形算法
- 纹理描述的例子
- 随机性
- 变形器

== 引言

这是 Jerzy Karczmarczuk 2002 年 1 月在俄勒冈州波特兰举行的 PADL02 上所作报告的摘要。报告介绍了 #emph[Clastic]，一个生成#emph[过程式]纹理的系统。

处理矩阵和像素图，常见的做法是读写第 `(i,j)` 个元素或像素。不过还有一种对偶的做法：不去操作像素，而是操作那些操作像素的函数。结果出人意料地简洁明了，更不用说与坐标无关、与存储方式无关了。

这个纯函数式的纹理生成器库，已经用于函数式程序设计和计算机图形学的教学。Clastic 的网站和教程展示了许多错综精致的纹理，都是以声明式的、组合子的方式描述的——往往比传统的、命令式的、摆弄像素的做法短一个数量级。此外，组合子序列还可以依据融合律自动作去森林化。

这种不用坐标描述带纹理物体的方式，让人想起几何代数中与坐标无关的形式系统，以及相对论中的广义协变原理（或者说广义坐标不变性原理）。

Clastic 用的是 Windows 版的 Clean 程序设计语言。下面的例子改用 Haskell 转述。

=== 版本

当前版本为 1.0，2002 年 1 月。

=== 参考文献

这份摘要连同一段评论，曾以“Re: Not quite enough abstraction”为题，于 2002 年 1 月 28 日（星期一）21:10:10 -0800 (PST) 发到 SRFI-25 邮件列表上。SRFI-25 的那个讨论串里还有 Brad Lucier 的一则消息，呼吁在向量和矩阵的程序设计中多作些抽象。

#link("http://users.info.unicaen.fr/~karczma/Work/Clastic_distr/clastic.html") \
Clastic 网站（这是原先的地址，请到 Archive.org 上查看）。网站上有指向教程的链接，教程里有许多漂亮的图片。

== 主动的与被动的光栅图形算法

光栅图形算法可以分为“主动的”和“被动的”两类。主动算法拿到一幅像素图，主动地修改它：遍历像素图或它的一部分——遍历的方式往往很复杂——检查并设置像素值。Bresenham 画线算法和轮廓填充算法就属于这一类。被动算法则本身不画任何东西，而是表达为一个函数 `f(x,y)`。渲染引擎把一个点的坐标传给这个函数，期望它返回该点的颜色值。相继两次调用 `f(x,y)` 时的 x、y 值，一般是无法预料的。函数 `f(x,y)` 访问不到像素图，也无法检查像素值。纹理映射算法属于被动的一类。这类算法——着色器（shader）——用在动画和光线追踪的流水线中。

Clastic 是一个探索被动光栅图形的工具。它能生成规则的（几何的）或随机的纹理，纹理描述为二维点与其颜色之间的关系。在 Clastic 中，纹理就是一个函数 `R²→R³`：从点到 RGB 颜色向量的函数。这种关系的描述是纯声明式的。

== 纹理描述的例子

在 Clastic 中，纹理函数可以用低层的方式来规定，例如

```haskell
circle (x,y) = if x*x + y*y <= 1.0 then tx (x,y) else rgb_white (x,y)
```

这样就造出一个以纹理 `tx(x,y)` 填充的圆，衬在白色的前景上。#footnote[译注　原文作 foreground（前景），按文意应是 background（背景）。]不过，如果我们定义一个纹理组合子

```haskell
fmask h f g = \x -> if (h x == 0.0) then g x else f x
```

和一个重载的函数

```haskell
step x | x < zero = zero
       | x > zero = one
       | otherwise = half
```

就可以把 `circle` 写成

```haskell
circle = fmask (\p -> step (1.0 - norm2 p)) tx rgb_white
```

甚至

```haskell
circle = fmask (step . (sone .- norm2)) tx rgb_white
```

其中

```haskell
sone p = 1.0
norm2 (x,y) = x*x+y*y
```

而 `.-` 是提升到 `(Float,Float)->Float` 函数上的减法。

最后这个 `circle` 定义的妙处在于，点的坐标根本没有出现。着色器 `circle` 纯粹是由基本纹理组合而成的。Clastic 大力提倡这种不用坐标的程序设计风格。在 Clastic 中，我们变换的是事物，而不是坐标。坐标应当藏在 `translate`、`rotate`、`scale` 这样的高阶操作符里；藏在 `rgb_white` 这样的基本纹理里；藏在 `sone` 这样的“软物体” `Point->Float` 里；藏在 `fmask` 和 `over` 这样的混合组合子里。

正如论文和 Clastic 教程所展示的，把少数几个基本构件组合起来，就能得到出人意料地复杂的纹理，比如令人赞叹的几何图案、镶嵌图案和墙纸图案（包括 Escher 的爬行动物），以及编织图案。

== 随机性

Clastic 使用纯函数式的、无状态的随机数生成器（Ward 提倡的那种）。这些生成器是纯粹的 `Integer->Float` 函数，具有这样的性质：即便自变量相邻，函数值之间也看不出相关性。有了这些“随机噪声”生成器，Clastic 能够生成抖动（dithering）、分形图案（比如云彩）、湍流，以及更复杂的类似大理石的纹理和凹凸贴图（bump map）。

== 变形器

最后，Clastic 还能把变换施加于别的变换：这就是变形器（deformer）。例子有扭曲、透镜，以及用随机位移来生成不规则的木纹。求一个变换的逆，一般相当复杂，但 Clastic 还是能对付。正如论文所强调的，扭曲和变形可以抽象地使用，可以泛型地使用，也可以复合。这样一来，代码可能比命令式的做法短一个数量级，也容易一个数量级。
