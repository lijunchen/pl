#import "../common.typ": *

= C 中真正的多态表 <oleg-poly-list>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/poly-list.html")[Truly polymorphic lists in C]，作者最后更新于 2001 年 5 月 4 日。]

+ 引言
+ 测量多态表的长度
+ 多态表的处理
+ C 中的 fold 组合子
+ 结论与心得
+ 参考文献

== 引言

这个项目的起因，是有人提出挑战：用 ANSI C 写出全称多态的表处理函数。这些函数（不是宏！）必须是真正多态的\[CARD85\]，不得依赖编译器扩展，也不得用向下转换、尤其是从 `void *` 出发的向上转换来破坏 C 的类型系统。一个有意思的收获是演示了在 C 中可以做一定程度的函数式风格程序设计，特别是可以使用高阶多态组合子 #emph[fold]。另一个结论是：可以把 `sscanf()` 之类的函数看作强制转换操作符。

== 测量多态表的长度

这项挑战较弱的一种形式，是 Matthias Blume 在 2000 年 9 月 29 日发表于 comp.lang.functional 的文章里提出的：

#quote(block: true)[写一个函数，测量任何表的长度，不论其元素类型如何（甚至事先还不知道会出现哪些类型），而且不用 `void *`。]

相应的代码\[poly-list-v1.c\]回应了这项挑战。用到的强制类型转换只有 `calloc()` 返回值的转换和 0 的转换。它们是安全的，写出来只是为了让编译器高兴些。这段代码用 `gcc -W -Wall poly-list.c` 编译，gcc 连#emph[一条]警告都不报。平常给了 `-Wall` 标志，gcc 是很烦人的。运行编译出的可执行文件，会看到

```
     Testing Polymorphic lists
     Length of NIL is 0
     Length of iota(5) is 5
     Length of iota_str(42) is 42
```

这里 `iota(n)` 创建由整数 0 到 `n-1` 组成的表，函数 `iota_str(n)` 返回的则是一个#emph[字符串]表：数 `0 .. n-1` 的 ASCII 表示。

Joachim Durchholz 在讨论串\[Disc-thread\]中也贴出了对这项挑战的另一种解答。

== 多态表的处理

后来 Matthias 把挑战扩充、加强了：

#quote(block: true)[比方说，写一个 C 函数，不论元素类型如何，都能非破坏性地把任何表反转过来。注意我说的是“函数”，不是“宏”。比如说，我要能把这个东西当作参数传给另一个函数。]

源文件\[poly-list.c\]给出了解答。它表明，解决前一项挑战的办法确实可以推广。多态的求表长代码用不着取出表的元素，只要数一数就行了。多态的表反转则不同，必须能取出、存入数据项，不管它是什么类型、多大尺寸。所以第二项挑战更强。尽管如此，代码表明这项任务办得到，既不用加宽（即向上转换），甚至连 `void *` 都不必提。代码同样用 `gcc -W -Wall` 编译，没有一条警告。内置的回归测试用例运行后打印出预期的结果。

真正的多态表定义如下：

```c
     typedef struct s_LHead {        /* 固定大小的结构 */
       struct s_LHead * next;
       int type_tag;         /* 并非绝对必要，但有了更好 */
       int size;             /* 下面数据的大小 */
       char * data;          /* 数据本身，以_外部_形式
                                存为字符串 */
     } LHead;
```

`data` 在堆上分配，是一个长为 `size` 的字符串。数据本身不必是结构的一部分。

代码中内置的测试用例

```c
     int main(void)
     {
       LHead * int_l = range(1,11);
       LHead * fl_l = range_step(0.1,10.1,0.5);

       printf("Testing Polymorphic lists\n");
       printf("\nThe length of an empty list: %d\n",length(NIL));

       printf("\nA list of integers: "); LInt_print(int_l);
       printf("\nIts length is %d", length(int_l));
       printf("\nIts reverse is: "); LInt_print(reverse(int_l));
       printf("\nIts sum is %d\n",LInt_sum(int_l));

       printf("\nA list of floats: "); LFl_print(fl_l);
       printf("\nIts length is %d", length(fl_l));
       printf("\nIts reverse is: "); LFl_print(reverse(fl_l));
       printf("\nIts sum is %g\n",LFl_sum(fl_l));
       return 0;
     }
```

打印出预期的结果。

打印和求和函数是单态的：整数表有一对这样的函数，即 `LInt_print()` 和 `LInt_sum()`，浮点数表也有相应的一对。而 `length()` 和 `reverse()` 函数是多态的：这两个函数各只有一个版本，能处理#emph[任何]数据类型的表。函数 `LHead * range(const int i_from, const int i_to)` 生成整数 `i_from .. i_to-1` 组成的表，函数 `LHead * range_step(const double from, const double to, const double step)` 则生成一个浮点数表。

代码文件\[poly-list.c\]符合 ANSI C，满足了挑战的要求。其中没有用任何破坏性的强制类型转换——事实上，除了平凡的常量 `(char *)0` 和 `((LHead *)0)`，根本没有强制类型转换。代码有意避开了 `calloc()` 和 `free()` 函数，因为它们返回或接受 `void*` 类型的值，需要向下或向上转换成合适的类型。代码里有一个不太标准的函数 `snprintf()`，可以放心地换成 ANSI 标准函数 `sprintf()`。不过我更喜欢前者，因为 `sprintf()` 早该废掉了。

把这个解法再推广一步，就到了 Tcl。一组有序数据项（可能是多态的）最通用的表示就是一个字符串：字符串依次列出每一项的打印形式，以空白隔开；数据项表示中本身含有的空白用反斜杠或花括号转义；由任意字节组成的数据项用 base64 编码。这样的表示效率不高，但 Tcl 直到第 8 版之前用的正是它。这种对任何数据结构都通用的文本表示，显然便于做泛型的、多态的处理。相应的 C 代码只操作 `char` 和 `char *`，因而是静态类型安全的。这又一次印证了 Robert Harper 的论断：动态类型是静态类型的一种“特例”。

这份多态表的代码引来了几条有意思的评论。

“你的表存的是整数、双精度数等等的字符串表示，而不是整数或双精度数本身。” \
所谓“双精度数本身”是什么意思，全看各人怎么看。对一台没有浮点部件的 x386 处理器来说，双精度数就不是原生的。上面的反对意见对任何采用装箱整数和浮点数的程序设计语言系统都适用。诚然，给整数拆箱通常比 `atoi()` 便宜，不过挑战从来没有提过任何性能要求。

关于 `assert( elem != NIL && elem->type_tag == LFl_type );` \
“你的表不是静态类型安全的” \
我们得想一想，在这份多态表代码里类型意味着什么。句法正确的 Scheme 代码都可以称为静态类型安全的，因为编译器直接看得见的唯一类型就是那个通用类型（当然，有些 Scheme 编译器可能分辨得更细）。任何具有潜在类型的语言都可以这么说。就连静态类型系统十分丰富的 Java 也不是静态类型安全的，不得不引入运行时类型检查。还是那句话，挑战的定义既没有给表规定特定的类型，也没有划定编译时和运行时有效性检查之间的确切界线。

== C 中的 fold 组合子

这份多态表代码以类型安全的方式定义了 FOLD 组合子。FOLD 是一个高阶多态的 C“函数”。当然，要做到高阶而又多态，它就只能是宏：

```c
     #define XY(X,Y) X##Y
     #define MakeNameXY(FX,LINE) XY(FX,LINE)
     #define MakeName(FX) MakeNameXY(FX,__LINE__)

     #define FOLD(List, Functor, Seed_var) \
       { LHead * MakeName(L_H_e_a_d) = List; \
         for(;MakeName(L_H_e_a_d) != NIL; MakeName(L_H_e_a_d)=MakeName(L_H_e_a_d)->next) \
           Seed_var = Functor(MakeName(L_H_e_a_d),Seed_var); }
```

FOLD 组合子接受一个表 List、一个函数对象 Functor 和一个种子变量 Seed_var。Functor 的签名应为 `a Node * b -> b`，所以 FOLD 的类型是 `a List * (a Node * b -> b) * b Ref -> ()`。它的确是多态的。如果 List 为空，Seed_var 不变；否则它被置为

```
     Functor(List.e1,Functor(List.e2, ... Functor(list.en,Seed_var)))
```

例如，浮点数表所有元素之和这样计算：

```c
     static double LFl_add(LHead * elem, const double old_total)
     {
       assert( elem != NIL && elem->type_tag == LFl_type );
       return old_total + atof(elem->data);
     }

     /* 对表的所有元素求和 */
     static double LFl_sum(LHead * list)
     {
       double total = 0;
       FOLD(list,LFl_add,total);
       return total;
     }
```

再迟钝的编译器也会把 LFl_add 的应用内联，这样循环就高效到了极点。整数表元素的求和与此类似。同样，没有用任何强制类型转换。

== 结论与心得

我从没想过把 `sscanf()` 看作强制转换操作符。仔细想来，串行化（pickling）就是一种多态的类型转换操作，从某个具体类型转换到通用的字符串类型。

以前我也从没想到在 C 中使用 FOLD 组合子。看来这番练习终究有点意义：函数式程序设计甚至有助于写 C 代码。

整个讨论串中让我困惑的是，大家其实基本上意见一致，却能为此争论这么久。类型就是一个集合，或者说一个成员资格函数。实际上，它是两个函数的复合：一个在编译时求值，另一个在运行时计算。各种语言的不同之处，在于把类型成员资格函数分解成这两部分的方式。C 的特别之处在于，它的类型系统不但弱，而且极容易被破坏。更有甚者，这种破坏是极为普遍的做法，在 C 程序员身上根深蒂固（我说的是我自己）。我回应这些挑战，是想说明：可以这样分解多态表的类型函数，使编译时的那一部分与 C 的类型系统#emph[完全]一致。当然，由于 C 的类型系统如此之弱，“举证责任”就落到了运行时。这番练习也显示出，在 C 中不用显式或隐式的强制类型转换写程序有多难。

== 参考文献

本页汇编了 2000 年 9 月 29 日、10 月 1 日和 10 月 2 日发表在 comp.lang.functional 上的三篇文章。

\[poly-list-v1.c\] 代码的第一版 \
#link("https://okmij.org/ftp/cpp-digest/poly-list-v1.c")[poly-list-v1.c]（1K）

\[poly-list.c\] 代码的最终版 \
#link("https://okmij.org/ftp/cpp-digest/poly-list.c")[poly-list.c]（7K）

\[Disc-thread\] comp.lang.functional 上的讨论串 #emph[Re: FP's and OO and generic programming] \
#link("http://groups.google.com/groups?hl=en&lr=&safe=off&ic=1&th=4b87b55f932059d4&seekm=8ravsq%24c2t%241%40nnrp1.deja.com#p")[http://groups.google.com/groups?hl=en&lr=&safe=off&ic=1&th=4b87b55f932059d4&seekm=8ravsq%24c2t%241%40nnrp1.deja.com\#p]

\[CARD85\] Luca Cardelli, P. Wegner, On Understanding Types, Data Abstraction, and Polymorphism. ACM Comp. Surveys, 17(4):471-522, Dec. 1985
