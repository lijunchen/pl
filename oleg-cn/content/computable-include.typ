#import "../common.typ": *

= 可计算的 `#include` <oleg-computable-include>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/computable-include.txt")[A computable \#include]。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#computable-include")[scheming with the C preprocessor: a computable \#include]（已收入本文集的《C++ 帖子选集》）。]

== 问题

怎样让 C 预处理器根据用户用 `#define` 定义的一个符号，`#include` 不同的 .h 文件？一般说来，写代码的时候，还不知道这个符号所有可能的取值。换句话说，怎样让预处理器在

```c
#include "Foo.h"
```

里面把 `Foo` 换成 `Bar`？注意，预处理器通常并不在 C 字符串里替换用 `#define` 定义的符号（更不用说替换 C 字符串的一部分，更不用说是 `#include` 的字符串了）。

这不是抽象的问题：它是在实现“链接时插件”时出现的。我当时在编写一个通信应用程序，力图使高层的函数（段的拆分和组装等）尽可能与实际的传输机制无关。为此，与传输层的所有接口都通过一对抽象类 `LAPIn`/`LAPOut` 来进行，它们定义了发送和接收一个字节，以及等待分组到来所需的方法。从 `LAPIn`/`LAPOut` 派生的类，则负责根据特定的传输层协议来实现这些抽象方法。

例如，如果应用程序要通过 UNIX 文件（管道、字符设备）通信，接收方模块的源代码就写

```cpp
#include "LAPFile.h"
```

并实例化对象

```cpp
LAPFileIn in_link;
```

（它属于从 `LAPIn` 派生的类 `LAPFileIn`）。如果接收方使用 UDP TCP/IP 链路，接收方的代码就写

```cpp
#include "LAPNet.h"
```

并实例化对象

```cpp
LAPNetIn in_link;
```

不论哪种情形，接收方实际使用的，都只是对象 `in_link` 的 `LAPIn` 方法，而不管该对象究竟属于 `LAPIn` 的哪个派生类。

就我的应用程序而言，文件传输与网络传输唯一的差别在于名字：`LAPFile` 与 `LAPNet`。后来，我又开发了使用 Win95/WinNT COM 端口的链路，把 `LAPFile` 换成 `LAPSWin` 来编译接收方。同样，差别只在名字。不论哪种情形，实现特定传输的目标代码都是在链接时插入的。用文本编辑器就能轻松地完成这些替换。可是，如果我根本不想修改应用程序的源代码呢？如果要让应用程序适应不同的传输，需要做的事情有且仅有一件，就是简单的字符替换，那么为什么不用 C 预处理器，在编译时用编译器指令 `-D`（或 Borland、Metrowerks 的 IDE 中相应的工程选项）来定义传输层的名字呢？

这样，

```bash
gcc -DDEFLAP=DEFFile receiver.cc -lplug-ins -lother-libs -o receiver
```

就会生成使用文件传输的接收方可执行文件。#footnote[译注　原文如此。按下文的代码，这里的 `DEFFile` 和 `DEFNet` 应为 `LAPFile` 和 `LAPNet`。]如果把完全相同的源代码编译成

```bash
gcc -DDEFLAP=DEFNet receiver.cc -lplug-ins -lother-libs -o receiver
```

得到的应用程序就使用 UDP 传输。

C 预处理器虽然是为执行替换而设计的，这个项目中所需的特定替换却很难办。首先，只有类名（`LAPFileIn`、`LAPNetIn` 等）的一部分需要替换，后缀 `In` 必须保留。而最难的部分，是让预处理器在 `#include "string"` 内部作替换，也就是随时#emph[计算]出 .h 文件的名字，再包含该文件，而且全都在编译时进行。

有一种显而易见的朴素解法，马上就会浮现在脑海中：

```cpp
#if defined(LAPFile)
#include "LAPFile.h"
#define LAPClass LAPFileIn
#elif defined(LAPNet)
#include "LAPNet.h"
#define LAPClass LAPNetIn
#endif
```

编译这份源代码时，预先定义 `LAPNet` 或 `LAPFile`：

```bash
gcc -DLAPNet receiver.cc
```

然而，这就假定用户预先知道应用程序可能使用的所有传输协议的名字。但如果不是这样呢？如果后来我想出一种新的传输，希望不修改源代码就把它“插进来”呢？于是，就必须在 `#include` 内部作真正的替换（真正可计算的 `#include`）。

== 解法

（这个片段取自实际能工作的代码，它能编译，能接受插件，工作方式与上面所述#emph[完全]一样。）

```cpp
                        // 默认选择 LAPFile 传输链路
                        // （可以用编译器选项 -D 覆盖）
#ifndef DEFLAP
#define DEFLAP LAPFile
#endif

                        // 一点预处理器的黑魔法，用来构成 #include
                        // 字符串和涉及 DEFLAP 的名字
#define _XqYq(x,y) x ## y
#define _XY(x,y) _XqYq(x,y)
#define QMAKESTR(x) #x
#define MAKESTR(x) QMAKESTR(x)
#define MAKEINC(x) x ## .h
#define DEFLAPINC MAKEINC(DEFLAP)
#define DEFLAPINCSTR MAKESTR(DEFLAPINC)

#include "util.h"
#include "Segment.h"
#include DEFLAPINCSTR
#include <signal.h>

 main(const int argc, const char * argv[])
{
  _XY(DEFLAP,In) in_stream;
  Sessions sessions(argv+1);            // 传入 sh 命令的各个单词

  while(!done)
  {
    try{
      SegmentInStream new_packet(in_stream);
      sessions.remove_dead_sessions(session_ttl);
      sessions.digest(new_packet);
     }
....
  }
}
```

请注意字符串、符号以及符号的值之间的仔细区分。预处理器变量（用 `#define` 定义的词法单元）是符号，它可以有值，其值可以是词法单元、整数或字符串。预处理器能在它们之间作某些转换：从符号到字符串，从词法单元到整数。上面的解法利用了这些转换。

== 另一个例子

根据编译器的版本来包含文件。例如，如果用 2.7 版的 gcc 编译代码，就包含文件“`ver7.h`”；如果用 2.8 版，则包含文件“`ver8.h`”。这一切都是透明的、自动的，用户一点儿也不用修改源代码。（另一种应用：与平台有关的 `#include`。）

```cpp
// 更高级的例子
// 一点预处理器的黑魔法，用来构成 #include 字符串
// 和涉及某些预定义变量的名字
#define _XqYq(x,y) x ## y
#define _XY(x,y) _XqYq(x,y)
#define QMAKESTR(x) #x
#define MAKESTR(x) QMAKESTR(x)
#define MAKEINC(x) ver ## x ## .h
#define DEFLAPINCU(X) MAKEINC(X)
#define DEFLAPINC DEFLAPINCU(__GNUC_MINOR__)
#define DEFLAPINCSTR MAKESTR(DEFLAPINC)

#include DEFLAPINCSTR
```

的确，我用 gcc 2.7.2 编译上面的片段时，#emph[确实]包含了文件 `ver7.h`。

上面所有的片段都用（Sun/Solaris 2.4 上的）gcc 2.7.2 和 PowerMac 上的 CodeWarrior 9 测试过。

== 与 Scheme 的关系

我为什么称之为“Scheming”（玩 Scheme 的花样）呢？因为它与 Scheme 的原语 `symbol->string` 和 `string->symbol` 有关。正因为有了它们，Scheme 才能玩这样的花招：

```scheme
;             写入、读回并检查参考模式

(define VEIO:patterns
  `(1 ,#xffffffff 0 ,#xffff0000 ,#x0000ffff ,#x5a5a5a5a ,#xa5a5a5a5))

(define-macro (VEIO:stream-op name op)
  (define (op-symb suffix)
    (string->symbol (string-append
      (if (null? op) "write-" "read-") suffix)))
   `(define (,name stream)
     (for-each (lambda (x) (,@op stream ',(op-symb "int4") x)) VEIO:patterns)
     (for-each (lambda (x)
        (,@op stream ',(op-symb "int3") (modulo x #x1000000))) VEIO:patterns)
     (for-each (lambda (x)
        (,@op stream ',(op-symb "int2") (quotient x #x10000))
        (,@op stream ',(op-symb "int2") (modulo x #x10000)))
       VEIO:patterns)
     (for-each (lambda (x)
        (,@op stream ',(op-symb "byte") (modulo (quotient x #x10000) #x100))
        (,@op stream ',(op-symb "byte") (modulo (quotient x #x100) #x100))
        (,@op stream ',(op-symb "byte") (modulo x #x100)))
       VEIO:patterns)))
(VEIO:stream-op VEIO:write_patterns ())
(VEIO:stream-op VEIO:read_and_check_patterns (VEIO:read_and_check_value))
```

此后就可以把它用作 `(VEIO:write_patterns stream)`。

所以，C 预处理器离 Scheme 比离 C 近得多……可惜，就 C 而言，宏语言与基础语言其实是不同的。在 Scheme 中，它们是一回事。
