#import "../common.typ": *

= 用高级有限自动机做简单的 HTML 格式化器 <oleg-lynx-fsm>

#note[原文：#link("https://okmij.org/ftp/cpp-digest/finite_automaton.txt")[Advanced Finite Automaton as a simple HTML formatter \[Crazy Example\]] 与 #link("https://okmij.org/ftp/cpp-digest/lynx_fsm.README.txt")[README]。前者于 1995 年 5 月 9 日发布在新闻组 comp.lang.c、comp.lang.c.moderated 和 comp.infosystems.www.misc 上，后者是软件包的说明，两者内容大体相同，这里合为一篇。索引页条目见 #link("https://okmij.org/ftp/cpp-digest/#lynx_fsm")[Advanced Finite Automaton as a simple HTML formatter]（已收入本文集的《C++ 帖子选集》）。]

有限状态机似乎有某种迷人的魔力：怎样用 C/C++ 描画这头猛兽，这种讨论好像永无止境。最近我偶然发现一种超现实的办法，想来也许有些意思。我的展品是一段自足的 ANSI C 代码，用一个“高级的”、“内联编译的”状态自动机，给 HTML 文档作类似 lynx 的粗略排版。这个自动机的独特之处在于，它可以“调用”新的状态，而不只是转入该状态，因而还有机会“返回”到调用它的状态。

这个 HTML 格式化器能处理特殊符号的表示 `&lt;`、`&gt;` 和 `&amp;`，能处理格式标签 `<p>`、`<hr>`、`<pre>`、`</pre>`、`<ul>`、`<li>` 和 `</ul>`，并在必要的地方填充文本和适当缩进。所有其他的格式标签都忽略（当作不可见的注释）。它与用于字符终端的 LYNX 浏览器所用的格式化器有些接近。不妨把它放出来，对付你的主页试试。

前面说过，最引人注目的特点，是大量使用动作内联、编译成字节码的“高级”有限状态机。我称这台机器为“高级”，是因为它其实是伪装的下推自动机。HTML 是上下文无关语言（括号适当配对的语言），所以，如果不想用无穷多个状态，就必须用某种栈。于是 `lynx.c` 有一个栈，不过是一种特殊的栈，即自动机状态的栈。这样，除了普通的状态转移（跳转）之外，一个状态还可以把另一个状态当作“子例程”来“调用”，并在子例程结束（执行“从子自动机返回”）之后重新得到控制。子例程还可以执行“longjmp”，并相应地调整栈。

自动机的动作由 C 编译器自身“编译成字节码”。例如，下面这段代码

```c
Arc N_filling [] =
{
 {' ',{CALL,output_space,EOA},&N_space},
 {'\t',{CALL,output_space,EOA},&N_space},
 {'\n',{CALL,output_space,EOA},&N_space},
 {'&',{NPUSH,&N_fill_quote,EOA},&N_amp},        /* 在子例程中处理 & */
 {'<',{NPUSH,&N_filling,EOA},&N_tag},           /* 在子例程中处理标签 */
 {ANY,{WRITEC,EOA},&N_filling}
};
```

说的是：自动机处于状态 `N_filling`（也就是正在填充当前段落），看到当前字符是空格时，就应当“`CALL`”（调用）C 函数 `output_space()`，并跳转到状态 `N_space`；如果当前字符是 `<`，自动机就把状态 `N_tag` 当作“子例程”来调用。对于任何其他的当前字符，自动机输出它，并留在状态 `N_filling`。`CALL`、`NPUSH`、`WRITEC` 等都是字节码，定义方式如下：

```c
#define CALL    (void *)7               /* 调用由下一个字节码 */
                                        /* 所指定的函数       */
```

它们由专门的动作解释器来解释。顺便说一句，解释器的代码中有我最得意的单行代码之一：

```c
void ** actionp;
.......
case CALL:
        (*((void (*)())*++actionp))();
```

最后一行#emph[真的]是代码的一部分，而且真的能工作，尽管看上去怪诞至极。我喜欢 C，一个原因就是它对晦涩毫无限制……

代码在 UNIX 上用 gcc 2.6.3，以及在 PC/MSDOS 上用 Turbo C 3.1，都能正确编译（并且随后能运行）。请忽略铺天盖地的“initialization from incompatible pointer type”（用不相容的指针类型初始化）警告：它们的确#emph[非常]多，但全都#emph[无害]（这是狂野的强制转换造成的，比如 `char` 转成 `void *`，或者函数指针转成 `void *` 再转回来〈咧嘴笑〉）。

要试用代码，就取任何一个 HTML 文件（例如你的主页），改名为 `html.in`，再把 lynx 放出来。固定使用文件名 `html.in`（而且它必须与 lynx 可执行文件在同一个目录中），的确很傻，不过这样便于评分。修改代码，让它从命令行取得输入文件的名字，应当不会太难。

顺便说一句，这段代码是 1995 年达拉斯地区高中编程竞赛一道题的答案，竞赛由 ACM 的 UNT（北得克萨斯大学）分会赞助。题目的文本在代码开头的注释里。请原谅题目中教程式的初级解释：毕竟它是写给高中生的。
