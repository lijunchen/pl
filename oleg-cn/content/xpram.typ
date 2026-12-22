#import "../common.typ": *

= 扩展 PRAM <oleg-xpram>

#note[原文：#link("https://okmij.org/ftp/xPRAM.html")[Extended PRAM]，作者最后更新于 1998 年 1 月 16 日。]

- xPRAM 的布局
- 清除、保存和恢复 xPRAM 的工具
- 访问 xPRAM
  - 用 m68k 汇编
  - 在 68k Mac 上用 C/C++
  - 通用的（PowerMac/m68K）xPRAM 读取程序
- `_ReadXPRam`／`_WriteXPRam` 实际上是怎样工作的
- 这些我是怎么弄清楚的

== 扩展 PRAM 映像

#table(
  columns: 3,
  align: (center, center, left),
  [#strong[偏移量]\ （十六进制）], [#strong[长度]\ （十进制）], [#strong[相关内容]],
  [1], [1], [系统程序 `_InternalWait` 使用],
  [8], [4], [似乎是常规 PRAM 的最后 4 个字节 \ （见 #emph[IM] 第 II 卷 OS Util 一章）],
  [10], [16], [似乎是常规 PRAM 的头 16 个字节 \ （见 #emph[IM] 第 II 卷 OS Util 一章）],
  [78], [4], [启动盘信息（看来是 SCSI id）],
  [7C], [2], [系统提示音。前面已经指出，它其实是 System 文件中相应的 `'snd '` 资源的 id（`short int`）； \ 通过#emph[声音]（Sound）控制面板访问],
  [7E], [1], [系统程序 `_InitProcMenu` 使用],
  [7F], [1], [看来与窗口和对话框在屏幕上出现的方式有关],
  [80], [2], [系统程序 `_GetVideoDefault` 使用 \ 看来是某些默认的视频设置],
  [82], [6], [加亮颜色，看来是 RGB 格式， \ 通过#emph[颜色]（Color）控制面板设置],
  [8A], [1], [位域：内存／缓存控制标志
    / #strong[1]xxx xxxx: 68040 缓存#strong[关闭] \ 通过#emph[缓存]（Cache）控制面板切换
    / #strong[0]xxx xxxx: 68040 缓存#strong[开启]
    / xxxx x#strong[1]x#strong[1]: 32 位寻址#emph[#strong[开启]] \ （通过内存控制面板切换）],
  [AF], [1], [与 `RAM` 盘的大小有关],
  [B8], [4], [一个 32 位的字段，其中
    / 高 13 位: 这台 Mac 的生日：自 1989 年 1 月 2 日以来的 2 天间隔数 \ #text(size: 0.85em)[这个字段不能为零]
    / 低 19 位: 这台 Mac 自生日（第一次开机）以来运行的总时间，以 5 分钟为单位
    这个字段的解释承蒙 John Goodman 提供：是他弄清了这一切，关于这个字段，他还能讲出#emph[多得多的细节]],
  [BD], [33], [看来是默认 AppleTalk 区域的名字（`Str32` 格式） \ 由 `ROM` 中的一些系统程序使用（还会设置！），],
  [DE], [2], [位于地址 `8009d544` 和 `8009d73C`],
  [E0], [4], [与网络有关：AppleTalk 激活／未激活标志，以及所选的网络接入方式（比如 LocalTalk 或 EtherTalk）。 \ 见#emph[选配器]（Chooser）和#emph[网络]（Network）控制面板],
  [E4], [12], [这台 Mac 所在地点的纬度／经度。 \ 通过#emph[地图]（Map）控制面板设置],
)

== 保存和恢复 xPRAM

能保存当前 `xPRAM` 设置、并在以后恢复它们的应用程序／控制面板／扩展：

- TechTool#super[TM] v1.1.3 \
  这个应用程序的本领之一，是清除、保存和恢复常规的 `PRAM`，看来也包括 `xPRAM` 的全部（或一部分），虽然没有指名提到 `xPRAM`。 \
  这个应用程序也可以从 Info-Mac 下载。
- PRAM Auto-Restore，/info-mac/cfg/pram-auto-restore-10-cdev.hqx \
  作者 Matthias Wuttke \
  我依稀记得他提过，源代码（ThinkPascal 写的）可以索取。
- #link("https://okmij.org/ftp/packages/ParamRAM_boss.cpt.hqx")[Saving/restoring PRAM and Extended PRAM] \
  附有源代码

== 读写 xPRAM

=== 用 m68k 汇编

给定字段的偏移量和长度（见前面“扩展 PRAM 映像”一节的表），下面的代码可以读写 `xPRAM` 的任何字段：

```asm
        LEA     buf,a0          ; 从哪里取／往哪里放信息
        MOVE.W  length,d0
        SWAP    d0              ; 长度在 D0 的高位字
        MOVE.W  offset,d0       ; 偏移量在 D0 的低位字
        DC.W    $A051 or $A052  ; _ReadXPRam 或 _WriteXPRam
```

返回时，`D0` 中是 `0`（无错误）或 `-1`（失败，比如 `offset` 不在 256 字节的 `xPRAM` 之内）。 \
上面的代码可以用来读写整个 `xPRAM`：把 `offset` 设为 `0`，`length` 设为 `256`。注意，某些老式 Mac 机型（II 和 IIx）的 ROM 中有个错误，导致无法写入 `xPRAM` 的最后一个字节（`offset=255`）。

=== 在 68k Mac 上用 C/C++

从 `xPRAM` 的开头起，把 `size` 个字节读入（事先分配好的）缓冲区 `where`：

```cpp
        // 这就是
        //      CLR.L     D0            偏移量为 0
        //      MOVE.W    (A7)+,D0      size -> d0 的低位字
        //      SWAP      D0            size -> d0 的高位字
        //      MOVEA.L   (A7)+,A0      where -> A0
        //      _ReadXPRam
pascal void read_extended_PRAM(char * where, const short size) =
{ 0x4280, 0x301F, 0x4840, 0x205F, 0xA051  };
```

我写这段代码的时候，手头只有 Symantec C++ 6.0.1 编译器，它不允许在 C++ 代码里内联 `asm{}`。所以我只好用十六进制写代码……

写 `xPRAM` 和读差不多，只是要用陷阱 `A052` 而不是 `A051`。下面的函数从缓冲区 `where` 把 `size` 个字节写入 `xPRAM`，从 `offset` 处开始：

```cpp
        // 这就是
        //      MOVE.L  (A7)+,D0
        //      MOVEA.L (A7)+,A0   where -> A0
        //      _WriteXPRam
pascal void write_extended_PRAM
        (const char * where, const short offset, const short size) =
{0x201F, 0x205F, 0xA052};
```

== `_ReadXPRam`／`_WriteXPRam` 是怎样工作的

下面是一点内情（在 MacsBug 里跟踪 `A051`／`A052` 陷阱得来的）： \
这两个陷阱通过总线地址 `0x50f00000`（或者类似的地址），用某种串行（逐位的）接口访问时钟芯片。

== 我是怎样弄清 `xPRAM` 布局的

陷阱 `_ReadXPRam`／`_WriteXPRam` 都没有文档，更不用说 `xPRAM` 了。 \
这些东西是我在 MacsBug 里摆弄出来的：重新启动系统，尽早进入调试器，在陷阱 `A051`（`_ReadXPRam`）和 `A052`（`_WriteXPRam`）上设断点，然后让系统继续启动、运行。我把所有控制面板都试了一遍，看设置或重置某些值时会不会落进调试器。到了调试器里，只要瞄一眼 `D0` 的内容就全明白了：`D0` 的低位字是正在读写的 `xPRAM` 位置（字节偏移量），高位字是数据的大小。我就是这样反向推出 `xPRAM` 映像的（嗯，我还反汇编了几个控制面板，比如#emph[声音]、#emph[缓存]和#emph[内存]）。

== 通用的（PowerMac/m68K）xPRAM 读取程序

这段代码的编译版本（一个 PPC 应用程序）也可以下载： \
#h(2em)#link("https://okmij.org/ftp/packages/xPRAMdump-ppc.cpt.hqx")[xPRAMdump-ppc]（`.cpt.hqx`，29K） \
除了应用程序，这个存档还包括下面的源代码。

```cpp
//          打印出 xPRAM 的内容
// 诀窍在于，_ReadXPRam/_WriteXPRam 陷阱只能在 68K 世界里使用。
// 所以，如果这段代码在 PowerPC 模式下运行，
// 我们得先切换世界，再运行 M68K 代码序列……

#include <stdio.h>
#include <MixedMode.h>


        // 这就是
        //  CLR.L     D0                偏移量为 0
        //  MOVE.W    $4(A7),D0     size -> d0 的低位字
        //  SWAP      D0                size -> d0 的高位字
        //  MOVEA.L   6(A7),A0      where -> A0
        //  _ReadXPRam
        //  MOVEA.L (A7)+,A0        标准的 PASCAL 收尾代码
        //  ADDQ.W  #$6,A7
        //  JMP (A0)
        //  RTS
        // 这是一串 M68K 指令；可惜 PowerMac 的编译器
        // 不懂它们。所以我们只好手工汇编 <唉>
        //
        // 顺便说一句，要写入 xPRAM，把下面序列中的 0xA051
        // 换成 0xA052 即可
//pascal void read_extended_PRAM(char * where, const short size) =
static short read_extended_PRAM []=
{ 0x4280, 0x302F, 0x0004, 0x206F, 0x006, 0x4840, 0xA051, 0x205F, 0x5C4F, 0x4ED0  };


#define COMP_NORET_2(name, a1, a2)                                          \
    name##_procinfo = kPascalStackBased             \
        | STACK_ROUTINE_PARAMETER(1, SIZE_CODE(sizeof(a1))) \
        | STACK_ROUTINE_PARAMETER(2, SIZE_CODE(sizeof(a2)))
#define RD_ALLOC(routine) static RoutineDescriptor          \
    routine##_RD = BUILD_ROUTINE_DESCRIPTOR(routine##_procinfo, routine)

enum {
  COMP_NORET_2(read_extended_PRAM,char *,const short)
};

void main(void)
{
  unsigned char whole_xPRAM_buffer[256];
  UniversalProcPtr u_read_extended_PRAM =
    NewRoutineDescriptor((long (*)())read_extended_PRAM,
                 read_extended_PRAM_procinfo,
                 kM68kISA);
  CallUniversalProc(u_read_extended_PRAM,read_extended_PRAM_procinfo,
        whole_xPRAM_buffer,sizeof(whole_xPRAM_buffer));
  DisposeRoutineDescriptor(u_read_extended_PRAM);

  printf("\ncontents of the xPRAM\n");
  for(register int i=0; i<sizeof(whole_xPRAM_buffer); i+=16)
  {
    printf("\n%04x  ",i);
    for(register int j=0; j<16; j++)
     printf("%s%02x", j%4 == 0 ? " " : "", whole_xPRAM_buffer[i+j]);
  }
}
```

我在 PowerMac 7100/80 和 8500/132 上用 CodeWarrior C++ 第 9 版和第 12 版测试过这段代码。
