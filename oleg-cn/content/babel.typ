#import "../common.typ": *

= 程序设计语言忆旧 <oleg-babel>

#note[原文：#link("https://okmij.org/ftp/Babel/")[Programming Language Reminiscence]，作者最后更新于 2026 年 5 月 5 日。]

原页面的目录列出了以下各节：

- #link("https://okmij.org/ftp/Babel/#editorBK")[给 Electronics BK-0010 写的、只占 1754 字节的类 WordStar 文本编辑器]
- #link("https://okmij.org/ftp/Babel/#tutor")[写文字冒险游戏，呃，写在线课程的语言：20 世纪七八十年代的计算机辅助教学一瞥]
- #link("https://okmij.org/ftp/Babel/#RTRAN")[R 技术]
- #link("https://okmij.org/ftp/Babel/#rtran-a68")[用 Algol-68 做 RTRAN 语法分析和求直积]
- #link("https://okmij.org/ftp/Babel/#setaram")[让绝热量热计自动工作]
- #link("https://okmij.org/ftp/Babel/#neuron")[用一台原装的 IBM PC AT 记录神经元的尖峰脉冲]
- #link("https://okmij.org/ftp/Babel/#nc")[VAX 的 EVE 编辑器的 Dired 模式]
- #link("https://okmij.org/ftp/Babel/#vax-scripting")[VAX/VMS 时代的书目“Web 服务”，或曰 shell 脚本本该这么写]
- #link("https://okmij.org/ftp/Babel/#tripwire")[在 IBM S/360 和 PDP-11 上检查文件的完整性]
- #link("https://okmij.org/ftp/Babel/#postscript")[直接用 PostScript 做海报和幻灯片]
- #link("https://okmij.org/ftp/Babel/#editor-pli")[用 PL/I 写的简单文本编辑器]
- #link("https://okmij.org/ftp/Babel/#modula2")[用 Modula-2 写的简单 PC 文本模式窗口系统]

== 给 Electronics BK-0010 写的、只占 1754 字节的类 WordStar 文本编辑器

Electronics BK-0010 是苏联从 1985 年到 1993 年生产的一种“家用”计算机。这是一台 16 位微型机（仿制的 LSI-11），用 PDP-11 的指令集，时钟频率为 3 MHz，有 32 KB 的 RAM，其中一半专作显存。程序只有 16 KB（也就是 16384 字节）的内存可用来存放代码和数据。主机和键盘做成一体，得外接一台录音机和一台电视机。电视机上能显示 25 行文本，每行 64 个字符。

下面这篇文章介绍的是一个为 Electronics BK-0010 写的文本编辑器，大约写于 1986 年。今天读来，这篇介绍也许幼稚得无可救药。可是我们这个编辑器的功能，跟当时最先进的编辑器 K52 和 WordStar 颇为相似。别忘了，这些功能只用了 1754 #emph[字节]的代码就实现了。扣掉开头固件和数据占用的 512 字节，再扣掉自制的 nanoOS 占用的 966 字节，还剩 13 KB 放文档正文。放一篇论文绰绰有余。

文章原以俄文发表于《Микропроцессорные Средства и Системы》（《微处理器工具与系统》）1989 年第 3 期，第 56 页。下面是尽量贴近原文的翻译。

#quote(block: true)[
  “Electronics BK-0010”个人计算机的通用文本编辑器

  个人计算机的一项重要用途是当打字机用，录入、存储和编辑各种文档。为在“Electronics BK-0010”上做这些工作，喀山国立大学（以 V. I. 乌里扬诺夫－列宁命名）开发了一个通用文本编辑器。它让我们能在全屏幕上录入和编辑文本：改动所显示的那一页上任意一个字符，把一行里的字符右移给新字符腾出位置，删除字符，插入、删除和复制整行。有许多办法能迅速移动文本光标。可以滚动文本，也可以给出行号，显示那一行所在的一页。如果光标在屏幕顶端，按向上键，文本就向下滚动，显示上一行文本（如果有的话）。同样，当光标在屏幕最下面两行时，按向下键，文本就向上滚动。可以把任意一组文本行（包括单独一行和整篇文本）标成一块，复制到别处或删掉。只需按两下键就可以把当前行标成一块的首行或末行。光标可以迅速定位到所标的块的首行或末行。排版时，可以在光标处把一行拆成两行，也可以把两行合成一行。合起来的那一行要是太长，就把它拆开，拆的时候让第一行尽可能填满整个的词（不是字符！）。

  内存里的文本是长短不一（最长 63 个字符）的行组成的序列，行尾的空格不存。不过，用户丝毫觉察不到存得这么紧凑：他可以把光标放在屏幕上任意一点，在任意位置插入任意字符。因此，用户完全觉得自己编辑的文本每行宽度都一样——就像平常印出来的文本。这一特点把我们的编辑器与其他著名的屏幕编辑器（比如 K52）区别开来。我们编辑器的所见即所得模式给使用者带来了很大的方便。

  除编辑功能外，程序还让我们能把文档存到磁带上，读入先前存好的文本，把它接到内存里已有的文本后面。接上来的文本随后可以用块复制操作移到别处。一个通用驱动程序支持在任何有 IRPR（类似 Centronics）接口的打印机上打印。已经在 TPU、UVVPC-30-004、TC 7180、D100（DVK 系统的）上试印过。后两种机型能打印大小写的西里尔字母和拉丁字母。

  编辑器程序用的是与位置无关的代码，只占 3 KB 多一点的主存。BK-0010 余下的 RAM（13 KB）都可以用来存放文本。
]

BK 编辑器有点像 WordStar（我从来没用过 WordStar，当时也不知有它）。不过，屏幕上没有菜单，整个屏幕都用来显示正文。BK 编辑器还让人想起 DEC 随 RT-11 操作系统一起发行的 K52 可视编辑器——我对它很熟，也很不喜欢它。BK 编辑器最显眼的不同之处在于它的所见即所得（WYSIWYG）模式：换行符既然看不见，就不该让人感觉得到。因此光标上下移动时走的是一条直线，不会莫名其妙地跳来跳去。编辑起来，感觉就像在 Emacs 的“图画模式”里。屏幕上每行看似都用空格补齐到固定宽度，其实行尾的空格并不存储。苏联给大一些的计算机开发的几个编辑器都有这种所见即所得模式，可是在西方几乎无人知晓。

第一版程序是用自制的十六进制编辑器（很像今天 Emacs 的 HEXL 模式），以十六进制码的形式敲进 BK 的。下面列出的是第二版，有几处小改进，用 PDP Macro-11 重写了，再经自制的网络传到 BK 上。

代码用表来迅速分派到相应的按键处理例程。编辑器还用到了一个能把按键放回去的缓冲区：不少按键都是作为“宏”实现的。先前写好的 nanoOS 通过“陷阱”提供公用服务。例如，`trap 14` 格式化并显示一条消息，`trap 11` 控制磁带，`trap 3` 控制打印机。`trap 16` 保存寄存器，`trap 17` 恢复寄存器并返回到函数的调用者。

BK 编辑器（有时也叫 TRED）在实际工作中用了好几年，流传甚广。可以说，还让人仿制了好几回。

=== 版本

当前版本为 2.0，约 1987 年

=== 参考文献

#link("https://okmij.org/ftp/Babel/EditorBK/user-guide.txt")[`user-guide.txt`]（17K） \
完整的用户手册，是用户们用这个编辑器自己写的（俄文）

#link("https://okmij.org/ftp/Babel/EditorBK/edwa.mac")[`edwa.mac`]（2K） \
编辑器源代码（PDP-11 汇编）：全局数据定义

#link("https://okmij.org/ftp/Babel/EditorBK/edinit.mac")[`edinit.mac`]（6K） \
全局初始化和主菜单的处理

#link("https://okmij.org/ftp/Babel/EditorBK/edroot.mac")[`edroot.mac`]（5K） \
文本编辑的根模块，含分派到各按键处理例程的主循环

#link("https://okmij.org/ftp/Babel/EditorBK/edsymb.mac")[`edsymb.mac`]（8K） \
处理简单的按键（向上翻一页、上移一行等）

#link("https://okmij.org/ftp/Babel/EditorBK/edgold.mac")[`edgold.mac`]（11K） \
用表驱动的、栈里只放一个符号的自动机处理前缀命令

#link("https://okmij.org/ftp/Babel/EditorBK/edut1.mac")[`edut1.mac`]（9K） \
实用例程：显示一块文本，按行号找出一行，报告状态，操作缓冲区等

#link("https://okmij.org/ftp/Babel/EditorBK/lined.mac")[`lined.mac`]（8K） \
行编辑器

#link("https://okmij.org/ftp/Babel/EditorBK/edwa.map")[`edwa.map`]（2K） \
整个可执行程序的内存映射图

旧计算机博物馆里的 BK 0010 \
#link("http://oldcomputermuseum.com/elektronika_bk0010.html")

== 写文字冒险游戏，呃，写在线课程的语言：20 世纪七八十年代的计算机辅助教学一瞥

在线课程大家都熟悉了。典型的一课，先放一段录像，或给你看几个网页，接下来是“测验”：屏幕上列几道选择题。末了数一数答对了几道，把结果显示出来。可是，计算机辅助教学比互联网早了几十年。那时候人们很快就发现，像刚才说的那种课程，无聊透顶。

一门引人入胜又有实效的课程，得多些交互。讲解中应当穿插提问，答得怎样应当场评判。答错了，就再给学生一次机会，或是给一点提示。如果还是答不对，就该换一套讲法，放慢些，把问题讲清楚。题目既要能变，又要多样，最好带些非确定的成分。不用说，应当让学生自由作答，写任意一个数或任意一个字符串——而不是从一张表里选。总之，引人入胜的课程看上去该很像冒险游戏。

人们也很早就认识到，给一门好课写脚本，跟给一个好游戏写脚本一样，是一门跟程序设计不同的手艺。要写教材的人用 Fortran 或汇编语言来写（那时候计算机程序就是这么写的），未免强人所难。他们需要好工具——写课程脚本的高级语言。（游戏业也认识到了这一点。）早期的这类课程脚本语言中，有一个叫 TUTOR，是伊利诺伊大学在 20 世纪 60 年代末开发的。

苏联有一个在大型机上重新实现的 TUTOR 方言。我在喀山国立大学念书、后来又留校工作时接触到了它。在大型机上用计算机上课，说得客气些，也是不方便的：大型机不容易用得上——而且在苏联，大型机还老是坏。

有了个人计算机，计算机辅助教学就有了更好的，至少是便宜得多的平台。这就是在个人计算机 BK-0010 上写一个 TUTOR 方言解释器的缘由。硬件比大型机差得远。不过，我的实现比起大型机上的那个来，倒也有几处长处。

在原来的 TUTOR 和它的各个方言里，要在屏幕上显示讲课的内容，得先移动光标，再写文字。我的实现支持格式化输出，既能写字又能画图。要显示的文本模板可以留些空位，填入数值表达式或字符串表达式的当前值。文本模板里还可以有屏幕控制码，指定颜色、反显和其他显示效果。另有一条专门画线的指令。

这种脚本语言是一种程序设计语言，能做数值运算和字符串运算，能转换、编辑和匹配字符串。匹配是为了评判学生的回答，因为假定学生是自由作答的。语言提供 26 个整数变量和 8 个字符串变量，也支持分支、循环和子例程。作为 TUTOR 的一个方言，它有专门的指令，能接收答案，按答案与给定模板相配与否来分支，能进入下一课、往回退，或转到另一套教案。一课一课的教材还可以编成组。用内建的全屏幕编辑器就可以编辑课程脚本。

解释器用 PDP-11 汇编语言（MACRO-11）写成。解释器占 3 KB 内存，编辑器占 1.5 KB，简易操作系统占 2 KB。BK-0010 主存中余下的 9.5 KB 可以用来放课程脚本和教材。整门课写好后，可以把编辑器去掉，让课程用它那份内存。

我如今才发觉，这种脚本语言用来写文字冒险游戏足够了（其实是半文字的，因为它还可以画图）。可惜，当时我和我的朋友们谁也没听说过“文字冒险游戏”。

为了示范，我写了两门样板课，还打算把大学里已经用 TUTOR 开发的几门课移植过来。好像只有解释器代码留了下来，见下文。

就在前几天（2018 年 9 月），我照学校的规定，上了一门关于如何处理个人信息的在线课程。课程就是一段录像，后面跟着十来道选择题。想想真叫人难过，早在 1988 年，在一台时钟频率只有 3 MHz、全部内存只有我现在这台计算机的百万分之一的计算机上，我就能写出、也能上一门有趣得多的课了。

=== 版本

当前版本为 1988 年 6 月

=== 参考文献

R.A. Avner, Paul Tenczar: The TUTOR Manual. University of Illinois. CERL Report X-4, January 1969 \
#link("https://files.eric.ed.gov/fulltext/ED050583.pdf")

#link("https://okmij.org/ftp/Babel/Tutor/paper.txt")[`paper.txt`]（10K） \
Interpreter for training courses on the "Electronics BK-0010" personal computer（俄文） \
这篇介绍该系统的论文发表于第十三届苏法联合研讨会“Designing the computer assisted systems for the higher school on the base of personal computers”论文集，喀山，1988 年 10 月 10–14 日，第 122–125 页

上文“给 Electronics BK-0010 写的、只占 1754 字节的类 WordStar 文本编辑器”一节 \
BK-0010 计算机和编辑课程脚本用的编辑器

解释器源代码（PDP-11 宏汇编），原样照录：

- #link("https://okmij.org/ftp/Babel/Tutor/tlglob.mac")[`tlglob.mac`]（4K）　全局数据的声明
- #link("https://okmij.org/ftp/Babel/Tutor/tlroot.mac")[`tlroot.mac`]（5K）　解释器的根模块
- #link("https://okmij.org/ftp/Babel/Tutor/tlex1.mac")[`tlex1.mac`]（10K）　处理 I/O 语句
- #link("https://okmij.org/ftp/Babel/Tutor/tlex2.mac")[`tlex2.mac`]（6K）　分支语句
- #link("https://okmij.org/ftp/Babel/Tutor/tlex3.mac")[`tlex3.mac`]（12K）　LET 语句
- #link("https://okmij.org/ftp/Babel/Tutor/tlex4.mac")[`tlex4.mac`]（8K）　用户回答的（预）处理
- #link("https://okmij.org/ftp/Babel/Tutor/tlut1.mac")[`tlut1.mac`]（19K）　格式化程序、词法分析器等
- #link("https://okmij.org/ftp/Babel/Tutor/tlut2.mac")[`tlut2.mac`]（11K）　算术表达式的求值器
- #link("https://okmij.org/ftp/Babel/Tutor/tlut4.mac")[`tlut4.mac`]（5K）　其他实用例程
- #link("https://okmij.org/ftp/Babel/Tutor/tl.map")[`tl.map`]（2K）　解释器的内存映射图

== R 技术

R 技术是一种设计程序并把程序用图表示出来的方法，是基辅由 V. M. Glushkov 主持的控制论研究所开发的。它是从 20 世纪 50 年代末、60 年代初为苏联弹道导弹、后来又为航天火箭设计机载电子设备软件的工作中演变来的。（有趣的是，大约 20 年后，David Harel 在以色列飞机工业公司当航空电子软件工程顾问时，发明了一种颇为相似的技术，即 Harel 的状态图（Statecharts）。）Glushkov 研究所大量使用、也大力推广 R 技术。据说这方面发表了 600 多篇论文（大多是俄文的），还开过三次全苏会议和一次国际会议。它甚至以 R 图（R-charts）的名义成了标准：ISO/IEC 8631。

20 世纪 80 年代初，我从控制论研究所的研究人员写的几本书和几篇文章里知道了 R 技术。有个印象很鲜明，凡是 Glushkov 研究所出来的东西，横竖都跟 R 技术沾边。我还记得见过画在一大张一大张纸上的图（R 图），画的是整个 Pascal 编译器。

R 技术以描绘程序的控制流图的图表为基础。结点是程序的状态，有向边（弧）是状态转移。弧的上面和下面都标有文字或图形。上方标的是条件（守卫），下方标的是沿这条弧走时要执行的动作。弧是水平画的。程序处于某一状态时，我们从上往下逐一察看从它出发的弧，找一条条件为真的弧。执行找到的那条弧的动作，弧的终点就成了程序的下一个状态。R 技术与流程图关系密切，不过，流程图上的一个结点，在 R 图上是一条带标注的弧（在 Harel 的状态图上也一样）。我们把 R 技术画出的图叫作 R 图，它描绘的抽象机（自动机）叫作 R 机，或 R-tran（RTRAN）。

上面对 R 机的描述，应当会让人想起状态机。如此相像并非偶然：Glushkov 是著名的自动机理论研究者，他最早给出了把正则表达式变换成非确定有限自动机的算法，还写了《数字自动机的综合》一书（这本书为他赢得了列宁奖，也使他当选为苏联科学院院士）。与有限状态自动机不同，R 机的状态转移条件不只是检查当前输入符号，可以任意复杂。R 机的动作也可以任意复杂。后面我们会看到一个例子：一台名义上只有两个状态的 R 机。它还有可变状态，由它的动作更新。所以，实际的状态数是无界的。在我看来，R 机一直很像图灵机，不过有一套实用的“控制”机构，其动作远不止读、写和移动纸带。

R 技术的图表常常画成图，因而人们把这种技术叫作可视程序设计。可是，没什么东西妨碍我们用（有一定格式的）纯文本来表示这些图表。我记得在哪本书里看见过填写 R 程序的表格。它有点像从前为了穿孔而誊写 Fortran 或 Cobol 程序用的表格。表格有四栏，填状态标号、条件、动作和下一个标号。R 程序要这样填：

```
statelabelA   condition1   action1     statelabelA
              true         action2     statelabelB
statelabelB   condition3   action3     statelabelA
...
```

最吸引我的恰恰是这种有一定格式的纯文本记法：它让人理清关于程序状态的思路，迫使人把从一个给定状态出发的所有转移都考虑到。

举个例子，取自 1987 年或 1988 年我用 Algol-68 写的一个列车调度程序。（候选的）列车运行图表示成一棵树，树的种种遍历和变换都用 R 技术来编程。最简单的是把树打印出来：深度优先地遍历这棵树，打印出各个结点的数据。遍历是迭代做的，只用常数空间，不用栈。列车调度程序跑在 ES-1033（苏联仿制的 IBM S/360 大型机）上，它只有 1 MB 内存。递归得深了可得当心。

为了让今天的读者容易看懂这个打印树的 R 程序，我用 C 把它重写如下。跟原来 Algol-68 的代码一样，树是个链式数据结构，每个结点指向右兄弟、父结点和长子。也可以说，这棵树是单向链表（沿兄弟方向）与双向链表（沿父子方向）的直积。例子里结点所带的数据只是一个整数。（原来的调度程序在树结点里放的数据多些。）

```c
typedef struct _node node;    /* 前置声明 */

struct _node {
  node * up;                  /* 父结点指针 */
  node * down;                /* 长子 */
  node * right;               /* 兄弟 */
  int data;                   /* 所带的数据，本例中只是个 int */
};

const node * const nil = (node *)NULL;
```

下面是写成 R 机的打印树的函数。它边深度优先地遍历树，边打印各个结点所带的数据。这台机器只有两个状态（不算 `finish` 标号），不过另有个可变状态：指向当前结点的指针 `n`。机器的动作更新 `n`，让它指向一个相邻的结点。所以，实际的状态数是无界的。

```c
void dump(const node * const tree) {
  const node * n = tree;        /* 当前结点 */
  enum {finish,down,right_up} state = down;

  /* 执行有两个状态的 R 机 */
  while(state != finish)
    switch(state) {
    case down:
      /*   条件                 动作                          下一状态 */
      if(n->down == nil) {printf("data %d----- leaf\n",n->data);
                                                        state = right_up;}
      else               {printf("data %d\n",n->data); n = n->down;
                                                        state = down;}
      break;

    case right_up:
      if      (n->right != nil) {n = n->right; state=down;}
      else if (n->up == nil)    {n = nil;      state=finish;}
      else                      {n = n->up;    state=right_up;}
      break;

    case finish: break;
    }
}
```

Algol-68 有写匿名函数和序列的记法。因此，机器本身是一个普通的过程，而 R 程序就是就地写出的一个元组序列，叫人想起我在书上见到的那种四栏格式。C 代码也可以写成差不多的样子。

C 代码里还有一个更有意思的 R 程序：迭代地构造一棵满二叉树，不用栈——不算分配给树结点的空间，只用常数内存。整个 C 代码，包括更复杂些的构树程序，头一回就跑通了。我也得说，构树程序（为了能跑这个例子才写的，原来的 Algol-68 代码里没有）确实费了点思量：我需要几个 R 状态？每个状态是做什么用的？有多少可变状态就够了？如今拿 50 年前的技术来写这段 C 代码，又一次印证了 R 技术教给我的道理：眼下多动脑，往后不用调。

=== 版本

当前版本为 1985–1987 年

=== 参考文献

William K. McHenry. R-technology: A soviet visual programming environment \
Journal of Visual Languages & Computing 1(2):199–212. June 1990. DOI: 10.1016/S1045-926X(05)80016-3

Igor V. Velbitskiy. Graphical Programming and Program Correctness Proof \
#link("http://glushkov.org/wp-content/131120CSITeng.pdf")

Ushakov I., Velbitskiy I. (1993) Visual programming in R-technology: Concepts, systems and perspectives \
In: Bass L.J., Gornostaev J., Unger C. (eds) Human-Computer Interaction. EWHCI 1993. Lecture Notes in Computer Science, vol 753. Springer, Berlin, Heidelberg. #link("http://doi.org/10.1007/3-540-57433-6_48")[doi:10.1007/3-540-57433-6\_48]

V.M. Glushkov. The abstract theory of automata. Russian Mathematical Surveys, 1961, v16:5, 1–53.（英文版） \
#link("http://doi.org/10.1070/RM1961v016n05ABEH004112")[doi:10.1070/RM1961v016n05ABEH004112]

#link("https://okmij.org/ftp/Babel/bldg.bld")[`bldg.bld`]（8K） \
用 Algol-68 写的 R 机（几个实现之一）

#link("https://okmij.org/ftp/Babel/dumptree.a68")[`dumptree.a68`]（2K） \
用常数空间遍历树，写成 R 程序

#link("https://okmij.org/ftp/Babel/rtran-traverse.c")[`rtran-traverse.c`]（4K） \
`dumptree.a68` 的 C 版本，略去了与此无关的列车调度细节。C 代码还包括另一个 R 程序：用常数工作空间（不算分配出来的结点）迭代地构造一棵满二叉树。

下文“用 Algol-68 做 RTRAN 语法分析和求直积”一节 \
R 机的另一个 Algol-68 实现

#link("https://okmij.org/ftp/Babel/tpvoc.asm")[`tpvoc.asm`]（12K） \
写成汇编宏（IBM System/360 汇编）的 R 机，以及用它实现的一个语法分析器

#link("https://okmij.org/ftp/cpp-digest/index.html#worder-fsm")[Programming in a Finite Automaton style] \
#link("https://okmij.org/ftp/cpp-digest/index.html#lynx_fsm")[Advanced Finite Automaton as a simple HTML formatter] \
用 R-tran 风格写 C 程序的另外几个例子

== 让绝热量热计自动工作

让 Setaram 出品的一台绝热量热计自动工作，是我做的第二个量热计自动化项目。

量热计是测量化学或物理过程中放出或吸收的热量的仪器。Setaram 量热计是为研究一种物质（所谓溶质）溶解在大量溶剂里的过程而设计的。量热计有两个一模一样的反应室，也就是盛溶剂的容器。浸在溶剂里的有一个温度传感器、一个电阻，还有一个小槽，里面放着封在玻璃珠里的溶质。反应室隔热很好，量热计之所以叫作绝热量热计，道理就在这里。一切安置妥当，等反应室达到热平衡后，操作员就把玻璃珠压碎，放出溶质，溶质便开始溶解。由于隔热，热量留在反应室里，因而反应室的温度发生变化，由传感器测出。把整个反应过程中的温度总变化量乘以标定系数（热容），就得到热量——反应的热效应。标定系数是在正式实验前或实验后做标定得来的：放出已知数量的热（让一定强度的电流短时间流过那个浸在溶剂里的电阻），再像正式实验时一样测温度的变化。

温度传感器接在一台走纸式电位差记录仪上，记录仪在一条不断向前走的长纸带（记录纸）上画出温度随时间变化的曲线。系统处于平衡时，画出的是一条水平直线，即所谓基线。反应进行时，线就弯了。曲线下的面积就是温度的总变化量。用手去量这块面积——手工积分——再算出必要的各项校正值，是整个实验中最乏味，也最费时、最容易出错的部分。于是人家找我来帮忙。

写出来的控制程序把做实验时这些烦琐的事情自动化了。只有压碎玻璃珠和标定还得手工做。具体地说，控制程序连续采集温度传感器的读数，并对它们滤波。在基线模式下，它把采得的点拟合成直线，求出噪声水平和基线的参数。在做实验或标定的过程中，控制程序不断对温度曲线积分，判断过程何时结束，算出总效应和各项校正值。控制程序在一台配有彩色电视监视器的 #link("https://okmij.org/ftp/Babel/#editorBK")[Electronics BK-0010] 计算机上运行，监视器随时显示当前状态和基线参数。正在做什么，达到平衡没有，一看便知。监视器还显示一张屏幕表单，表单的各个字段列出能做的操作（比如开始监测一次实验，切换到另一张屏幕表单看累积的结果）和各种参数，有些参数可以改。按一下键就能执行一项操作，屏幕上也有相应的反馈。在 BK-0010 可供使用的 16 KB 内存里，控制程序占了 4 KB。

这套自动化装置做得很省钱，当年非如此不可。额外的硬件能少就少。我只需要一个模数转换器（ADC），再加一位朋友帮我做的一个小小的振荡电路。这个电路每隔 3 秒就给控制程序送一次定时中断。ADC 连着温度传感器和计算机，问它就能得到当前的温度读数，格式是一种很特别的二进制编码的十进制数。

控制程序直接在“裸机”上运行：它#emph[就是] BK-0010 开机时启动的操作系统。跟我写的其他控制程序一样，它由中断驱动，有两个前台任务和一个后台任务。高优先级的前台任务由定时中断激活，一气运行到结束，从而保证采样频率准确，也不丢数据。这个任务采集温度读数，用三点中值滤波器滤波，再按当前的模式处理。在基线模式下，它拿当前这个点，连同前面若干个点，来拟合基线。在反应（效应）模式下，处理由一个有 5 个状态的自动机支配（见下面的参考文献）。较低优先级的前台任务由键盘中断激活，处理操作员的命令。刷新显示由后台任务来做。计算热效应需要的运算多些，也由后台任务来做。这些任务可以中断，在所有紧急的处理都做完以后才运行。

可是，BK-0010 只有一级中断：中断优先级只好靠模拟。为避免丢失数据，高优先级的前台任务作为定时中断处理例程来运行，运行时禁止中断。处理通常很快，所以禁止中断的时间很短。碰上耗时长一些的处理，就提交一个后台作业。键盘中断处理例程只置一个标志，表示有操作员的输入等着处理，随即退出。读入操作员的请求、照请求去做，都在后台进行。从中断返回时，后台调度器便启动了。它先看有没有键盘输入等着处理，如有，就运行处理操作员命令的任务。否则就运行其他已经安排好的后台任务。

控制程序用 PDP-11 宏汇编语言 Macro-11 写成。程序是在一台“Electronics E-85”计算机上开发的，那是一台仿 PDP-11 的、马力大些的机器。编译出来的可执行程序再经自制的局域网传到目标机上。

控制程序的一个值得一提的特点是通过屏幕表单，或者叫“菜单”，有条理地处理操作员的命令。菜单是一个结构，里面有要在屏幕上显示的文字，还说明这个菜单接受哪些字符（按键），以及如何解释它们。下面是个典型的菜单：

```
Menu.1::
        .word   7,10$
        .bktext <1,16.>,<\^\g>
        .bktext <6,16.>,<Mode:   \b\~A\~\guto or   \b\~M\~\ganual>
        .bktext <6,17.>,<Baseline stability>
        .bktext <12.,18.>,<\b\~T\~\ghreshold>
        .bktext <6,19.>,<\b\~N\~\g scanned>
        .bktext <6,20.>,<Start the effect managing>
        .bktext <6,21.>,<for   \b\~L\~\geft or   \b\~R\~\gight cell>
        .bktext <6,23.>,<\b\~O\~\gther>
        .bktext ,<\r>
        .byte   0
        .even
10$:    mentry  'A,<12.,16.>,1,SetAuto
        mentry  'M,<22.,16.>,1,SetManual
        mentry  'T,<10.,18.>,2,<BLs2.thr,<23.+<18.*256.>>>,color=<\r>
        mentry  'N,<4,19.>,2,<Nscanned,<23.+<19.*256.>>>,color=<\r>
        mentry  'L,<10.,21.>,1,StinLeft
        mentry  'R,<20.,21.>,1,StinRight
        mentry  'O,<4,23.>,0,Menu.2
```

这里 `.bktext` 是个宏，第一个参数（括在尖括号里）是屏幕上的位置（列、行），第二个参数是要在那个位置上显示的文字。文字里可以有控制码，比如 `\g` 表示绿色文字，`\~` 表示切换反显模式。得强调一下，BK-0010 的终端是普通的电视监视器，可不是 VT-100 终端，#emph[不能]用转义码来控制。要定位光标或换颜色，得做专门的 BIOS 调用。宏 `mentry` 说明当前这张屏幕表单接受哪个键，按了这个键怎么办。在 `Menu.1` 里，按 ‘A’ 键调用 `SetAuto` 函数，设成自动模式；按 ‘T’ 键让操作员改稳定性的阈值（当前值取自变量 `BLs2.thr`，以红色显示在同一行）；按 ‘O’ 键切换到 `Menu.2`。编译这样的代码，展开这些宏，着实得花些时间：感觉上 Macro-11 汇编器跟 C 编译器一样慢。（那时候编译 C 是很慢的。）

BK-0010 不仅不支持浮点数，连整数乘除法都没有。我只好从头到尾用定点运算（还得自己实现乘法、平方和除法）。那有多受罪，我至今记得。

=== 版本

当前版本为 1990 年 7 月

=== 参考文献

#link("https://okmij.org/ftp/Babel/calorimeter-handler/0README.dr")[`0README.dr`]（7K） \
带说明的完整源代码目录（包括测试）。源代码文件（名字写在左边顶格处）与 `0README.dr` 文件在同一个目录里。下面还列出了几个值得一提的文件。

#link("https://okmij.org/ftp/Babel/calorimeter-handler/heff.mac")[`heff.mac`]（8K） \
有 5 个状态的有限自动机（高优先级前台进程的一部分），监测正在进行的反应（效应），处理数据点，并调度后台作业，把当前状态告知用户

#link("https://okmij.org/ftp/Babel/calorimeter-handler/effect.def")[`effect.def`]（2K） \
处理热效应时用到的数据结构

#link("https://okmij.org/ftp/Babel/calorimeter-handler/bjkbdh.mac")[`bjkbdh.mac`]（7K） \
接收键盘输入的一个字符，按当前的屏幕表单来解释

#link("https://okmij.org/ftp/Babel/calorimeter-handler/bk.def")[`bk.def`]（3K） \
写出一条消息或显示带样式的文本的宏定义

#link("https://okmij.org/ftp/Babel/calorimeter-handler/menu.def")[`menu.def`]（3K） \
菜单结构的定义和 `mentry` 宏的声明

#link("https://okmij.org/ftp/Babel/calorimeter-handler/menu0.mac")[`menu0.mac`]（3K） \
控制程序的根菜单

#link("https://okmij.org/ftp/Babel/calorimeter-handler/menu1.mac")[`menu1.mac`]（2K） \
开始和停止监测热效应

#link("https://okmij.org/ftp/Babel/calorimeter-handler/menu2.mac")[`menu2.mac`]（3K） \
显示和设置系统参数

== 用一台原装的 IBM PC AT 记录神经元的尖峰脉冲

我曾给几个记录神经元活动的实验做过自动化，这个项目是其中之一。用的是一台原封不动的 IBM PC AT（8 MHz），一块扩展板也没加——不过也把它的处理能力用到了极限。能以 2 kHz 的轮询频率同时记录至多 4 个神经元的放电——磁盘上只要还有地方，就能一直录下去。结果压缩后存起来，以后再转换成 Matlab 的 m 文件，读进 Matlab 里去处理。这个程序用起来、扩充起来，倒都比专门的神经生理学仪器容易——还便宜得多。实验室一直没法让那套仪器在这个实验里派上用场。

这个项目是给一位朋友做的。他当时在莫斯科州普希诺的苏联科学院生物物理研究所工作，研究兔脑里神经元的放电模式怎样随特定的外界刺激而变化。晚上在宿舍里跟他聊他的工作，听他说为了让信号采集设备在实验里用起来，费了多少劲，碰了多少壁。有一天我说，你根本不用什么专门的设备。你们实验室有台 IBM PC 就够了，只消做个放大器，把神经元放电的电位提到 +5 V。记录程序我来写。做个放大器对他来说易如反掌，要知道，插到神经元里去的专用电极，还有记录用的全部电子装置，都是他自己做的。他有一双巧手。

要记录信号，通常是在主板上插信号采集卡（扩展板）。这样的板子，既没门路弄到，也买不起。所以，在这个和其他自动化项目里，我用了一种简单的，更要紧的是便宜、现成的信号采集办法：靠许多计算机上通常都有的 RS232（串行通信）端口（接鼠标、调制解调器等用的）。在 IBM PC 上，就是所谓的 COM1 和 COM2 口。

通过 RS232 串行通信口（COM 设备）采集信号，大致的想法如下。窍门在于用 RS232 的辅助控制线，比如 CTS（clear-to-send，允许发送）。它们都是高阻抗、TTL 电平的，也就是 0 和 +5 V（阈值约为 +4.5 V）。用得上的线有：

- CTS，25 针接头的第 5 脚
- RI，25 针接头的第 22 脚
- DCD，25 针接头的第 8 脚

可以用程序查询这些线的状态，也就是把电位（低电平还是高电平）作为一位的值读出来。控制线常常是反相的。也就是说，线上是 0 V（线接地）时读到的是逻辑 1，线上是 +5 V 时读到的是逻辑 0（位值为 0）。在 IBM PC 上用 C 读控制线的状态，写法如下：

```c
#define Poll_port1_no   0x3fe /* 串口 COM1 的调制解调器状态寄存器 */
#define Poll_flag1      0x10  /* CTS 信号，25 针接头的第 5 针 */
#define Poll_port2_no   0x3fe /* 串口 COM1 的调制解调器状态寄存器 */
#define Poll_flag2      0x40  /* RI 信号，25 针接头的第 22 针 */

int bit = inportb(Poll_port1_no) & Poll_flag1;
```

CTS 处于低电平时，上面的变量 `bit` 取得值 1。#footnote[译注　这里说的是所取的那一位。按上面的代码，掩码是 `0x10`，因而该位为 1 时，变量 `bit` 的值是 `0x10`。]如果执行上面这条语句时 CTS 线处于高电平，`bit` 就会被赋值为 0。也可以用 COM2 口，这时把上面代码中的 `0x3fe` 换成 `0x2fe` 就行。RS232 口上还有些线，可以用程序设定其状态（0 或 +5 V），因而可以用来控制外部设备。（线能提供的功率很小，得用继电器。）

我这位朋友研究神经元放电的模式，所以只关心采集神经元的兴奋状态。这是一个二值信号，适当放大后，可以接到 RS232 端口的一条辅助控制线上，让程序照上面所说的办法查询、轮询。程序轮询好几条控制线（起初是三条），也就能记录好几个神经元的状态。用游程编码表示的尖峰脉冲数据（也就是相邻两个尖峰脉冲之间的时间间隔）写到磁盘上，存成所谓的 `.IMP` 文件。

程序的结构跟我写的其他实验自动化程序一样，是中断驱动的。把 PC AT 的一个间隔定时器编程为按轮询频率发出中断。中断处理例程轮询各输入通道，也就是与插入神经元的电极相连的 RS232 线。出了一个尖峰脉冲，就表现为相应的那次轮询读到了 1。中断处理例程对每个通道分别计数，求出两次尖峰脉冲之间的时间间隔，记在内存缓冲区里。中断驱动的采样除了使轮询间隔大致保持不变，还让我们能交替进行采样和写盘：把一个填满了的缓冲区写到磁盘上，是个“后台任务”。

代码名义上是用 C（Turbo C）写的，为了速度，用了不少内联汇编。我会先用 C 写好代码，然后把它注释掉，手工翻译成汇编。中断处理和轮询对时间的要求尤其苛刻，几乎全得用汇编来写。

程序后来的一个版本把轮询间隔从 1000 微秒缩短到 500 微秒，采集 4 个通道上的信号。

=== 版本

当前版本为 1991 年春

=== 参考文献

#link("https://okmij.org/ftp/Babel/Acquisition/impulses.h")[`impulses.h`]（4K） \
主要数据结构——缓冲区组成的环——的声明和说明。定时中断处理例程往当前缓冲区里填数据，后台把填满了的缓冲区写到磁盘上。

#link("https://okmij.org/ftp/Babel/Acquisition/impulses.c")[`impulses.c`]（3K） \
主模块：初始化和主循环

#link("https://okmij.org/ftp/Babel/Acquisition/telling.h")[`telling.h`]（不足 1K） \
#link("https://okmij.org/ftp/Babel/Acquisition/telling.c")[`telling.c`]（4K） \
用户界面：开头的对话和定期显示状态

#link("https://okmij.org/ftp/Babel/Acquisition/filling.h")[`filling.h`]（3K） \
#link("https://okmij.org/ftp/Babel/Acquisition/filling.c")[`filling.c`]（10K） \
处理定时中断，轮询各个通道，把尖峰脉冲间隔填入当前缓冲区。这是整个程序中对时间要求最苛刻的部分，大多是手工翻译的内联汇编。

#link("https://okmij.org/ftp/Babel/Acquisition/writing.h")[`writing.h`]（2K） \
#link("https://okmij.org/ftp/Babel/Acquisition/writing.c")[`writing.c`]（6K） \
把填满了的缓冲区写到磁盘上

#link("https://okmij.org/ftp/Babel/Acquisition/timer.h")[`timer.h`]（4K） \
#link("https://okmij.org/ftp/Babel/Acquisition/timer.c")[`timer.c`]（5K） \
控制 8253/8254 定时器芯片的小库，查询和设置间隔定时器。其中一个定时器用来按采样频率发出中断。

#link("https://okmij.org/ftp/Babel/Acquisition/imp2m.c")[`imp2m.c`]（9K） \
单独的一个程序，把一个 `.IMP` 文件转换成一组 Matlab 的 m 文件（每个通道一个），以便读进 Matlab

== 用 Modula-2 写的简单 PC 文本模式窗口系统

这段 Modula-2 代码属于一个更大的项目，那个项目是给一种非传统的、类似 FPGA 的向量 CPU 体系结构写仿真器。跟大家熟悉的 FPGA 不同，处理单元（结点）连成一棵满二叉树，而非常见的规整的矩形网格。这个体系结构是喀山国立大学的 Makarov 博士在 1987–1988 年设计的。除了仿真器，这个项目还实现了一些高一层的运算，比如整数和浮点数的乘除法。

下面列出的是通用的实用例程和与用户界面有关的代码。至于仿真器本身，我觉得不便再多谈它或它所仿真的 CPU 体系结构。后来有何进展，我也不清楚。

我用的是 Interface Technologies Corporation 开发的 Modula-2 系统。系统带一个很聪明的、懂得语法的编辑器。编辑器确保程序#emph[在任何时候]都合乎语法——这有时反倒碍事。

=== 版本

当前版本约为 1987 年

=== 参考文献

#link("https://okmij.org/ftp/Babel/modula2.tar.gz")[`modula2.tar.gz`]（12K） \
带注释的源代码包 \
模块 `Kbd` 和 `TIO` 通过 BIOS 和 DOS 中断实现底层的终端 I/O。`TIO` 还支持字符转义和类似 printf 的格式化输出。模块 `Window` 让人能往屏幕上的矩形区域里写文字，支持自动折行、滚动、颜色和光标定位。这个模块用 BIOS 中断，也直接访问显存。在这几个模块之上，`MWDr` 实现了行编辑器和菜单处理程序。实用模块中有 `Lexem`（把字符串分解成词法单元）和 `Set`（有限映射）。

== 用 PL/I 写的简单文本编辑器

写这段 PL/I 代码，是为了在一台（仿制的）IBM 大型机上给源代码文件做简单的文本编辑。那台机器上除了操作员的控制台，什么交互式编辑设备也没有。要改动磁盘上的源代码文件，唯一的办法就是把改动穿孔打在卡片上，再提交一个批处理作业，用系统实用程序 `IEBUPDTE` 把改动应用到文件上。即使用户进得了机房，也还得把要改的东西打在卡片上，跑那个批处理作业。很不方便。写这个极简单的小工具，就是为了让这样的用户能在操作员控制台上改正源代码文件里的一些小错。我自己用过它好多回——直到我们计算中心有了显示终端为止。

=== 版本

当前版本为 1982 年春

=== 参考文献

#link("https://okmij.org/ftp/Babel/upd.pli")[`upd.pli`]（5K） \
自成一体的带注释的 PL/I 源代码。

== 用 Algol-68 做 RTRAN 语法分析和求直积

这段老 Algol-68 代码是一个数据库系统的一部分。系统存放统计力学的计算结果，算出的数据以后可以取出来再做处理。这段自成一体的代码把检索请求翻译成底层层次数据库的请求语言，展开表示数据集序列的简写。

这段代码演示了用一种类似图灵机的机器做语法分析——也就是所谓的 Glushkov 的 R 技术。我几年前匆匆翻过一遍 Glushkov 的书，领会了多少，就实现了多少。

=== 版本

当前版本约为 1985 年

=== 参考文献

#link("https://okmij.org/ftp/Babel/tpbbldrq-ann.a68")[`tpbbldrq-ann.a68`]（12K） \
自成一体的带注释的 Algol-68 源代码 \
文件开头有一大段用纯文本写的代码说明。那不是代码的一部分，编译前要删掉。

上文“R 技术”一节 \
对 R 技术更详细的说明，还有几个实现和应用

== 在 IBM S/360 和 PDP-11 上检查文件的完整性

检查文件完整性的工具，典型的是 tripwire。1992 年，普渡大学的 Gene Kim 和 Eugene Spafford 写了它，用来检测系统文件的改动，把这些改动当作有恶意活动的迹象。在初始化模式下，tripwire 计算系统文件的散列值（也就是校验和），记在一个专用的文件里。在检查模式下，这个工具重新计算文件的散列值，与早先记下的值相比较。两者不符，表明文件让人动过手脚，比如染上了病毒。

早在 1988 年，我就给一台仿 IBM System/360 的机器（EC-1033）写过一个一模一样的工具，叫作 CHECKDS。不过，目的并非查病毒。我的磁盘组（29 MB）上有个文件坏了，让我吃了一惊。我希望能早点发现这类损坏，好把文件改正过来，或者用备份恢复它。我会时不时地跑一下 CHECKDS，把磁盘上重要文件的校验和跟先前算出的值核对一下。

CHECKDS 这个程序，作为 System/360 的程序，颇为异乎寻常：它打开的文件的名字是#emph[动态]给定的。要检查的文件（用 System/360 的行话叫“数据集”）的名字是从另一个文件里读出来的。通常，程序需要的所有文件都得在程序执行前预定下来，因此都得在 JCL 的 DD 卡片上说明。在面向批处理的 System/360 上，程序要打开哪些文件，文件名必须事先静态地知道。要打开名字是算出来的文件，是件极少见的事，需要专门的知识和管理特权（所谓的“零号存储键”，用来修改操作系统的表）。

CHECKDS 还有个特别的地方：它把所谓的库文件（官方术语叫“分区数据集”）当作普通的（也就是顺序的）数据集来处理，只不过其中可以有长度为零的记录。这样的记录把库里的各个成员隔开。通常，读到长度为零的记录就会置上数据结束标志。为了在读分区数据集时略过长度为零的记录，CHECKDS 安装了一个回调（正式名称是“IO appendix”），在 I/O 通道操作完成时执行。回调检查是不是零长度记录，若是，就把出错标志复位。安装 I/O 回调也需要零号存储键。

约莫一年以后，我在一台仿 PDP-11 的微型机上工作，又得检查磁盘文件有没有损坏。苏联造的计算机出了名地不可靠。偏偏那台计算机的磁盘控制器又坏了。一位朋友，极出色的电子工程师，查出故障在计算校验和的电路里，想办法把它停用了。计算机又能用了，可是磁盘上的数据坏了也察觉不到了。我只好拿软件来弥补硬件的缺陷。

=== 版本

当前版本约为 1988 年

=== 参考文献

#link("https://okmij.org/ftp/Babel/checkds.asm")[`checkds.asm`]（15K） \
带注释的 IBM System/360 汇编代码

#link("https://okmij.org/ftp/Babel/verify.c")[`verify.c`]（9K） \
带注释的 C 代码，DEC RT-11/XM 操作系统

== 直接用 PostScript 做海报和幻灯片

大家通常知道 PostScript 是一种页面描述语言，是 TeX 一类排版程序与打印机之间的中介。可是 PostScript 是个通用语言，能拿它来编程。手写的 PostScript 程序中，也许比较有名的一个例子是 NeWS。那是 Sun Microsystems 当年开发的、在技术上胜过 X Window 系统的另一套系统。

1991 年年中，我在一个实验室访问，头一回见到 NeWS 就是在那儿老板办公室里的一台 SGI IRIX 工作站上。我懂一点 Forth，见到它有这么了不起的应用，很是高兴。后来我照 Adobe 的手册（“红皮书”）学了 PostScript，不时玩玩 NeWS。老板想做张海报介绍我们的工作时，我宣布咱们就用 PostScript 做。我写了几个 PostScript 函数（“词”），用来设置页面、排列表、方便地换字体等等。老板也跟着玩起来，甚至还亲自动手改了些地方。当然，我们预览结果用的就是 NeWS 自己的 PostScript 解释器（`psh`）。半年以后，换了个实验室，又碰上要在会议上展出海报的事。我又一次选了直接用 PostScript 来做。题目是用小波压缩图像，海报里有公式，有图，做这些 PostScript 倒特别方便。可是没有工作站随手可用，预览颇为麻烦。我就拿那张海报做例子，介绍一下怎么写 PostScript。

得弄清楚，作为排版语言，PostScript 的层次很低：它自己不会断行、摆放单词、把行撑齐、对齐等等。它可不是 TeX——虽说完全可以用它写出个 TeX 一类的东西来。好在海报和幻灯片本来也不该有大段大段的文字。它们该列提纲、列公式、画图——做这些，PostScript 是够用的，尤其是有几个“词”帮着定位、排列表、排上下标和数学符号等等的时候。

为让人对手写 PostScript 做海报有个感性认识，下面是那张图像压缩海报第 5 页源代码的开头：

```postscript
(5) newpage
24 points TR (TRIMMING) showcenter
newline .20 inch lineshift

18 points TR

{ 22 points TB (      I. Uniform ) show } locally
newline

indent
(\267 Sets  c) show (k) sups (lm) subs (   ) show s= (0) show
(  if  ||) show (c) show (k) sups (lm) subs (    ) show (lm) Phi (||) show
( < T, a threshold) show
newline -0.10 inch lineshift

(\267 Keeps only ) show { HB (significant features of the image) show } locally
newline -0.10 inch lineshift
 indent
 { TBI
  ((contrast)) show s_product ((grain-level) > threshold) show
 } locally
 end-indent
newline -0.10 inch lineshift

{ HB (  uniformly ) show } locally (over the entire picture) show
newline .15 inch lineshift
end-indent
```

其中 `indent` 加大左边距，`end-indent` 减小左边距。`locally` 这个词执行一串词，事后把字体设置恢复原样。

海报第 6 页讲离散梯度，开头先定义梯度算子：

```postscript
/Dx                  % x 方向的梯度算子
{
  currentfont        % 把当前字体压栈
  getfontsize 1.1 mul points
  TBI (D) show       % 用花体写 D
  setfont            % 恢复先前的字体
  0.05 inch neg 0 rmoveto
  (x) subs
  ( ) show
} def
```

随后在计算梯度的公式中用到它：

```postscript
{ 22 points TB (Computation) show } locally
newline
(   ) show Dx (f(x,y)) show s=
    (M) (k=0) sum_sign ( ) show ( ) (l,m) sum_sign ( c) show (k) sups (lm) subs
    (     ) show Dx (lm) Phi
```

第 6 页上还有图，照 PostScript 的通常画法，用 `moveto`、`rlineto` 和 `stroke` 来画（TeX 自带的绘图设施也差不多，层次一样低，编起程来却要难些）。

30 年后再看这段代码，能想起不少可以改进的地方。当初该用上列表，多定义几个像 `indent`/`end-indent` 那样的“环境”，从 LaTeX（那时我几乎不懂）借点主意来。我试着用 Ghostscript 打开整张海报，一点也不必改，显示得跟 30 年前一样好。

=== 版本

当前版本为 1992 年 3 月

=== 参考文献

James Gosling, David S. H. Rosenthal, Michelle J. Arden \
The NeWS Book: An Introduction to the Network/Extensible Window System \
(Sun Technical Reference Library), Springer, 1989, ISBN 0-387-96915-2

#link("https://okmij.org/ftp/Babel/PostScript/procs.ps")[`procs.ps`]（7K） \
#link("https://okmij.org/ftp/Babel/PostScript/local_procs.ps")[`local_procs.ps`]（2K） \
排版用的词（“宏”）

#link("https://okmij.org/ftp/Babel/PostScript/page.5")[`page.5`]（2K） \
#link("https://okmij.org/ftp/Babel/PostScript/page.6")[`page.6`]（4K） \
海报第 5、6 页的源代码。其他各页的源代码也在同一目录下：`page.1` 到 `page.8`。（学校里找不到一台方便使用的大幅面打印机，所以海报是由一张张单页拼成的——当时这很常见。）

#link("https://okmij.org/ftp/Babel/PostScript/complete-poster.pdf")[`complete-poster.pdf`]（13K） \
完整的海报

== VAX 的 EVE 编辑器的 Dired 模式

可视文件管理器这种东西，人们迟早会（重新）发明出来。要选个文件来编辑或删掉，照着显示出来的文件表，在文件上“点一下”，毕竟比敲入文件名容易得多，也，嗯，直观得多。计算机终端一能全屏幕显示、用光标四处走动，可视文件管理器就纷纷涌现。最有代表性的，虽然远不是最早的，是 IBM PC 上的 Norton Commander（nc）。

我让 nc 养刁了胃口，1990 年在 VAX/VMS 上工作时，也想要个类似的东西。其实我们的 VAX 上已经有一个了，是从 DECUS 的一盘磁带上装来的。DECUS 是 DEC 用户协会，搜集用户自己开发的软件，连同源代码一起免费分发。（自由开放的软件可比 FSF 和 FOSS 早得多。）不过那个文件管理器我不满意。

VAX/VMS 上现成就有个优化得很好的文本用户界面，能在几个互不重叠的窗口里全屏幕显示文本，定位光标，响应按键。那就是文本编辑器，具体说来，是 EVE。EVE 是用 VMS 文本处理实用程序（TPU）写的可扩展编辑器。TPU 是一种简单的、类似 Pascal 的程序设计语言，缓冲区、窗口、选中的一段文本等等，都有内建的数据类型。今天人们也许会说，这不就跟 Emacs 一样吗——这么说不大公平，说“Emacs 很像 TPU”似乎更贴切。毕竟，Emacs 里就有对 TPU 的模拟。

在 EVE 里开发一个文件管理器，至少在我看来，是件很自然的事。1990 年我花了几天工夫就这么做了，此后一直用它，直到不得不离开 VAX 环境为止。代码没多少可说的：多亏 TPU 功能强、表达力强，写起来相当直截了当。看了代码，不免有些怀旧——也不免要为 TPU、为 VMS 的命运叹口气。

顺便说一句，Emacs 的 dired-mode 好像是 1985–1986 年出现的，可随后又搁了 6 年。我当时不知道有它，很可能那时候 Emacs 里面还没有它。总之，当时的 Emacs（乃至整个 Unix）比起 VAX 上有的那些东西来，几乎谈不上什么竞争力。

=== 版本

当前版本为 1990 年 6 月

=== 参考文献

#link("https://okmij.org/ftp/Babel/ncinit.tpu")[`ncinit.tpu`]（8K） \
准备工作（分配缓冲区、窗口等）和建立文件表的代码

#link("https://okmij.org/ftp/Babel/ncbody.tpu")[`ncbody.tpu`]（6K） \
按键处理例程，也就是文件管理器的各项操作

== VAX/VMS 时代的书目“Web 服务”，或曰 shell 脚本本该这么写

DBLP.org 这样的书目数据库对做学问很有用。1990 年秋到 1991 年春，我给当时供职的研究所也做了个类似的东西。它算不上今天意义上的 Web 服务：我们今天所知道的互联网当时还不存在，在苏联尤其如此。我的服务也只能在所里用。不过，它是按客户机／服务器系统构建的，还是分布式的：跑在一个 VAX 集群上。数据库用的是 VAX/VMS 自己的数据库，可以用 SQL 访问。服务的用户界面很像网页，是给 VT100 终端用的文本用户界面。计算资源有限，大部分处理得做成批处理作业——用今天的话说，就是后端。用户界面充当客户机，也就是前端。有个突出的特点，我记得特别清楚：整个用户界面，与操作系统的全部交互，都是用 VAX 的“脚本”兼 shell 语言写的。想想看，VAX 要是再普及些，也就用不着 Perl 了。

1990–1991 年我在莫斯科州普希诺的苏联科学院生物物理研究所工作。所图书馆跟一家中央技术图书馆商定，由后者送来磁带，带上录有新近发表的文章和专利的书目数据。目的是让所里的研究人员能按题目、作者、摘要来检索这些数据。所里请我来实现这项服务。

搁在今天，这会是项 Web 服务，跟 DBLP.org 差不多。可那是 1990–1991 年。况且是在苏联，那里几乎没有计算机网络（也可以说是有意压制的：所有传播信息的手段，包括复印机和电话网，都受到严格管制和限制）。尽管如此，回过头来看，我那个系统倒有好些 Web 服务的特征。

- 可以从网上访问（尽管“网上”二字的意思极其狭窄）：所里有个异构 VAX 集群，由 6 台能力不一的 VAX 计算机组成，所里各处都有终端可以访问这些计算机。
- 我的服务采用客户机／服务器体系结构，实在是出于不得已：许多处理步骤既费时又费空间，得做成批处理作业，免得给集群上其他交互式用户添麻烦。毕竟这是个分时系统嘛。因此，我的服务分成前端的客户机和后端的“服务器”（一个批处理作业），两者一般跑在集群的不同结点上，通过整个集群共用的文件系统上的文件来通信。
- 这项服务预定由图书馆管理：图书管理员既要帮用户做查询，也要做维护工作，包括定期从收到的磁带上装入新的书目数据。因此，这项服务有相当一部分是一个还算得上“友好”的用户界面：用菜单，不用命令行。这个菜单驱动的界面负责处理批作业、报告处理结果，也就是负责客户机与服务器的交互。

前端连同它的菜单驱动的用户界面，是用 DCL 写的。顾名思义，它是种命令语言：一个交互式 shell，有命令历史、命令行编辑等等。它也是种脚本语言：一种普普通通的简单命令式语言，有字符串、整数和布尔数据类型，有数组，还有一整套配套的函数。例如，在 DCL 里，搜索或提取子串是一次函数调用——可不像 Unix，直到今天还得为此启动一个进程。整个操作系统的 API——也就是“C” API——其他所有的 VMS 语言也都能用。DCL 就是这些“其他语言”中的一种。因此，典型的 C 文件处理，乃至跟网络、进程、内存、记账、调度器等等打交道，也都能用 DCL 来做，做法颇为相像，出错处理却更好。比如，要得到一个文件的大小（文件名在变量 `bj_log` 里），只消调用函数

```
F$FILE_ATTRIBUTES(bj_log,"EOF")
```

结果可以赋给变量，也可以传给另一个函数。下面是个更有意思的例子，取自我那个项目的一个脚本。它用批处理调度器的内核 API 来检查一个已经提交的批处理作业是否还在运行。

```
$ entry_num = F$GETQUI("DISPLAY_ENTRY","ENTRY_NUMBER",bj_name,"BATCH")
$ if entry_num .eqs. "" then goto JOB_TERMINATED
$ reply = F$GETQUI("DISPLAY_ENTRY","JOB_EXECUTING",entry_num)
$ if (reply .nes. "") .and. reply then goto JOB_EXECUTING
```

全部前端代码如下。

- #link("https://okmij.org/ftp/Babel/bib-database/menu.com")[`menu.com`]（2K）　根菜单
- 装入和管理数据库
  - #link("https://okmij.org/ftp/Babel/bib-database/manipulate_db.com")[`manipulate_db.com`]（3K）　装入、重新装入、清理数据库
  - #link("https://okmij.org/ftp/Babel/bib-database/load_db.com")[`load_db.com`]（5K）　从磁带上装入数据
- 查询数据库
  - #link("https://okmij.org/ftp/Babel/bib-database/request_db.com")[`request_db.com`]（3K）　翻译和执行请求
  - #link("https://okmij.org/ftp/Babel/bib-database/req.dat")[`req.dat`]（不足 1K）　请求示例
- 辅助程序
  - #link("https://okmij.org/ftp/Babel/bib-database/bj_submit.com")[`bj_submit.com`]（2K）　提交批处理作业
  - #link("https://okmij.org/ftp/Babel/bib-database/bj_status.com")[`bj_status.com`]（4K）　检查批处理作业的状态
  - #link("https://okmij.org/ftp/Babel/bib-database/lognames.com")[`lognames.com`]（不足 1K）　为本次会话指定各种逻辑名
  - #link("https://okmij.org/ftp/Babel/bib-database/update_log_name.com")[`update_log_name.com`]（不足 1K）　更新会话参数（所谓的“逻辑名”）
  - #link("https://okmij.org/ftp/Babel/bib-database/init_display.com")[`init_display.com`]（2K）　显示和修改初始设置

一句话，DCL 很不像 Unix shell，倒很像 Perl——可比 Perl 早了 10 年。它用作命令行语言也还是很方便的。让人不禁想问，要是 VAX/VMS 再多撑些年，会是个什么光景？

这项书目服务是所计算中心主任 Vladimir V. Samoilov 发起并支持的，我受惠于他甚多。

=== 顺便说几句 Perl

Perl 的本意是把 C-shell、AWK 和 SED 合在一起，做出一个更快、表达力更强的东西来，给美国国家安全局（NSA）的一个保密项目处理日志、生成报告。关于它的来历还有个说法，是为了把一个分布式配置管理系统的各个部分粘合起来。文本处理，系统管理——这该是 Unix 的拿手好戏才对。偏偏不是。正如 Larry Wall 在 1999 年接受采访时说的：

#quote(block: true)[“用 awk 和 shell，我的问题到头来总能解决，不过幸好，程序员的三大美德我都多得有余：懒惰、没耐心和狂妄。我懒得用 awk 来做，因为要让 awk 照我的意思翻那些跟头，可不是件容易的事。我也没耐心等 awk 跑完，因为它实在太慢。末了，我还狂妄到以为自己能做得更好。”]

在另一次采访中，他说：

#quote(block: true)[
  “不过，Perl 其实比你想象的要离经叛道得多。它生来就是要颠覆 Unix 哲学的。说得更确切些，它要颠覆的是 Unix 哲学里的这么一条：每件工具都只该做一件事，并且把这件事做好。”

  “这种哲学的问题在于，Unix 下能用的许多工具，其实事情做得并不怎么样。它们有种种毫无道理的限制。它们慢。它们不能移植。它们各自对数据格式有各自的看法，因而很难通过 shell 把它们凑到一起用。只要你做的事在它们的预料之中，它们倒也能用，可要是想做件稍有不同的事，就得从头写自己的工具了。”
]

奇怪的是，说起 Perl 受过哪些影响，从来没人提到 DCL，尽管 Larry Wall 肯定用过 DEC 的计算机。

=== 版本

当前版本为 1991 年 3 月

=== 参考文献

数据库模式的详细说明。这是书目数据库的典型模式（想想 DBLP 或 BibTeX）。

#link("https://okmij.org/ftp/Babel/bib-database/inc_def_schema.sql")[`inc_def_schema.sql`]（不足 1K） \
#link("https://okmij.org/ftp/Babel/bib-database/inc_def_domains.sql")[`inc_def_domains.sql`]（2K） \
#link("https://okmij.org/ftp/Babel/bib-database/inc_def_tables.sql")[`inc_def_tables.sql`]（3K） \
#link("https://okmij.org/ftp/Babel/bib-database/store_doc_types.sql")[`store_doc_types.sql`]（3K） \
#link("https://okmij.org/ftp/Babel/bib-database/inc_def.com")[`inc_def.com`]（2K） \
域和关系（表）的定义，以及用来（重新）创建数据库的文本用户界面

装入数据库，包括以下步骤：

- #link("https://okmij.org/ftp/Babel/bib-database/getvb_rec.c")[`getvb_rec.c`]（7K） \
  从磁带上读入变长记录数据（IBM 格式），把它们存入一个中间文件，每行用 LF 结尾
- #link("https://okmij.org/ftp/Babel/bib-database/tf_main.c")[`tf_main.c`]（4K） \
  #link("https://okmij.org/ftp/Babel/bib-database/tf_parse.c")[`tf_parse.c`]（7K） \
  #link("https://okmij.org/ftp/Babel/bib-database/tf_process_field.sc")[`tf_process_field.sc`]（13K） \
  分析中间文件，用 SQL 的动态接口把数据装入数据库（做成一个批处理作业）

查询数据库本身（也做成一个批处理作业）：

- #link("https://okmij.org/ftp/Babel/bib-database/req_pre.scn")[`req_pre.scn`]（9K） \
  用 SCAN 服务（把语法分析器和词法分析器合在一起的 DSL）把用户请求翻译成 SQL 语句。翻译好的请求写到一个中间文件里。
- #link("https://okmij.org/ftp/Babel/bib-database/req_main.c")[`req_main.c`]（6K） \
  #link("https://okmij.org/ftp/Babel/bib-database/req_retreive.sc")[`req_retreive.sc`]（6K） \
  通过动态 SQL 接口执行翻译好的用户请求，报告结果

Larry Wall, the Guru of Perl. Linux Journal Interview by Marjorie Richardson. May 1, 1999. \
#link("https://www.linuxjournal.com/article/3394")

Nikolai Bezroukov. Introduction to Perl 5.10 for Unix System Administrators (Perl 5.10 without excessive complexity) \
Chapter 1: History of Perl and Perl Programming Environment Overview \
#link("https://softpanorama.org/Scripting/Perlbook/Ch01/perl_history.shtml")

#link("https://okmij.org/ftp/ML/myawk/index.html#intro")[Critique of shell scripting] \
#link("https://okmij.org/ftp/ML/myawk/index.html#shell")[shell pipes aren't that great] \
“Unix 哲学”所提倡的组合性，或者说模块性，是很好的。可是，模块的接口要是无结构的字符流，那就不怎么样了。
