#import "../common.typ": *

= 穿云飞行与云中盘旋 <oleg-venus>

#note[原文：#link("https://okmij.org/ftp/Venus.html")[Flight through/around Clouds]（网页标题 Venus），作者最后更新于 1997 年 9 月 26 日。]

== 在云间徜徉

#link("https://okmij.org/ftp/flight-poster1-thumb.gif")[飞行海报的缩略图]（128 × 128 像素） · #link("https://okmij.org/ftp/flight-poster1.gif")[大图] \
#link("https://okmij.org/ftp/flight-poster2-thumb.gif")[另一张飞行海报的缩略图]（127 × 127 像素） · #link("https://okmij.org/ftp/flight-poster2.gif")[大图]

一个简单的虚拟现实小玩意儿：

- 在一个窗口里飞，这个窗口不但能拖动、缩放，还能#emph[任意改变大小]。
- 可以用鼠标控制（在全屏模式下也管用）。
- 可以飞越#emph[用户拖放进来]的任何高程图，图还可以按自己定的颜色来画。
- 还有个应用程序图标，多谢 Teddy Schatz（`BiadeRunr@aol.com`）。
- 附带完整的源代码，还有#emph[许许多多]注释和说明。
- 展示了一个自定义的（私有的）事件队列，以及它带来的灵活性。
- #strong[不用] QuickDraw3D，所有的渲染和绘图都由代码自己做。

要是我的#underline[PowerMac 8500/132] 没骗我的话，新版 Venus 在 240 × 200 像素的窗口里能以每秒#emph[27 帧]的速度飞行，在 #emph[1024 × 768] 像素的窗口里则是每秒 4 帧（色深 8 位）。

=== 平台

Mac/PowerMac（CodeWarrior 7--12）

=== 版本

当前版本为 3.5，1997 年 5 月 2 日

=== 参考文献

#link("https://okmij.org/ftp/Venus.README.txt")[README 文件]（纯文本文件）

#link("https://okmij.org/ftp/packages/Venus-v35.cpt.hqx")[从本站下载应用程序与源代码归档文件]（`.cpt.hqx`，475K） \
内含 PowerMac 应用程序、CodeWarrior 11 工程和源代码。

#link("https://okmij.org/ftp/flight-poster1.gif")[飞行时的屏幕快照]（`.gif`，15K） \
#link("https://okmij.org/ftp/flight-poster2.gif")[还有一张]（`.gif`，15K） \
这是上面两张缩略图的全屏版本——飞行时从 Mac 屏幕上截下来的静止画面。这些图是#emph[老] Venus（第 1 版）的。我好像总也拿不定主意，新版飞行中哪一帧最好。

=== 需要

#link("https://okmij.org/ftp/Graphics.html#cpp.improc")[灰度图像处理类库]

== Be Venus

#link("https://okmij.org/ftp/packages/BeVenus.tar.gz")[Be Venus] 是把#link("https://okmij.org/ftp/Venus.html#venus-circle")[云中盘旋]移植到 BeBox 上的版本。BeBox 是一台酷极了的计算机。我在 #link("http://www.machack.com/")[MacHack'96] 期间花了几个小时做了这件事。1996 年 12 月在 BeDev Kitchen 上，又为 #emph[BeOS DR8] 重新编译了一遍（结果一行代码也不用改）。

代码充分利用了 BeBox 的多处理器体系结构：应用程序分 3 个线程运行，一个线程管#emph[俯视图]窗口，一个线程管#emph[从驾驶舱看出去的景象]的窗口，还有一个线程管飞机。飞机#emph[飞行]，并给两个窗口线程发消息，让它们更新各自的投影／视图。

归档文件里有#emph[完整的]源代码和应用程序。可执行文件只有 #strong[19K]！

注意：单是有这个移植版这件事，就证明了建模器和渲染器在很大程度上是#emph[与平台无关]的。所以，你可以把#link("https://okmij.org/ftp/packages/BeVenus.tar.gz")[这个归档文件]当作#link("https://okmij.org/ftp/Venus.html#venus-circle")[云中盘旋]应用程序的 #emph[POSIX] 移植版来用。归档文件是通常的 `.tar.gz` 格式。已经提交给 BeWare。

== 云中盘旋

Venus 第 2 版是#emph[绕着飞]的。瞧，就是这个样子：#link("https://okmij.org/ftp/circle-poster1-thumb.gif")[盘旋飞行海报的缩略图]（217 × 133 像素，原页上点击缩略图可看#link("https://okmij.org/ftp/circle-poster1.gif")[大图]）。还有#link("https://okmij.org/ftp/circle-poster2.gif")[一张]，#link("https://okmij.org/ftp/circle-poster3.gif")[再来一张]屏幕快照。在 PowerMac 8500/150 上，这小玩意儿飞起来的速度是#emph[每秒 32--37 帧]。
