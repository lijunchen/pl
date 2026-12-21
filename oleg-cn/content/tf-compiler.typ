#import "../common.typ": *

= 逐步构造可扩展的编译器 <oleg-tf-compiler>

#note[原文：#link("https://okmij.org/ftp/tagless-final/Compiler/")[Compilers: Incrementally and Extensibly]，作者最后更新于 2026 年 11 月 2 日。]

原页面的目录列出了以下各项：

- #link("https://okmij.org/ftp/tagless-final/Compiler/#intro")[引言]
- #link("https://okmij.org/ftp/tagless-final/Compiler/#sample")[示例程序]
- #link("https://okmij.org/ftp/tagless-final/Compiler/#content")[课程内容]
- #link("https://okmij.org/ftp/tagless-final/Compiler/#build")[构建工具]
- #link("https://okmij.org/ftp/tagless-final/Compiler/#util")[实用工具]
- #link("https://okmij.org/ftp/Computation/var-effect/")[作为效应的自由变量：实践篇] \
  大大简化、缩短了的版本，演示怎样用 tagless-final 风格，以增量的方式，一项特性一项特性地、一步一步地开发解释器和编译器。文章还讲解了怎样用可扩展效应来解释或编译带有变量的代码。这门课用的就是这个办法。

== 引言

#emph[编译器]是一门实践课，目标是动手造一个真的编译器，把一门高级语言一直编译到实实在在的 x86-64 机器码。编译器能在学生的笔记本电脑上运行，生成的可执行文件也能在上面运行。源语言叫作 Tiger'，是一门 Pascal 那样的过程式语言，或者说，是容许函数任意嵌套的 C。编译器本身用 OCaml 开发。

这门课的另一个目标，是让大家尝尝现代软件开发的滋味。具体说来，就是测试驱动开发、版本控制，以及把功夫花在阅读、弄懂和扩充代码上，而不是从头写起。

这门课的特点是迭代式、增量式的开发：从最简单不过的源语言开始，给它写出完整的编译器，然后一小步一小步地扩充源语言和编译器，尽量重用先前的工作。每迭代一次，我们都为源语言的一个（越来越大的）子集造出一个从头到尾#emph[完整]的编译器，产生能运行、能测试的可执行文件。

另一个特点是大量使用 tagless-final 风格，把它所提供的可扩展性用足。这里说的可扩展性，指的是#emph[重用]上一步已经通过类型检查、已经编译好的成果，而不是复制粘贴。编译器因而组织为一层层叠起来的领域专用语言，最底层是语法分析，最上层是汇编。这些语言的扩充靠在这里那里添进新的操作（只有偶尔才用到重定向）。

还有一个特点，是把注意力放在名字，或者说“变量”上，考察怎样把属性关联到名字上。我们的办法很容易做到随意添加属性，分析变量的使用情况。它也许会让一些人想起代数效应。

编译器课程的标准内容我们全讲到了，从语法分析、类型检查到各种分析、优化、调用约定和汇编代码生成，讲法却颇不传统。

2022 至 2025 年的秋冬，这门课作为本科高年级选修课开设，共 15 讲。

=== 版本

当前版本为 2026 年 10 月

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Compiler/course-notes.pdf")[`course-notes.pdf`]（2752K） \
课程讲义（头几章），包括文法与语法分析以及类型的部分

#link("https://okmij.org/ftp/tagless-final/Compiler/tfintro/0README.dr")[`tfintro/0README.dr`] \
“tagless-final 风格入门”一节的代码

#link("https://okmij.org/ftp/Computation/var-effect/")[Free Variable as Effect, in Practice]（已收入本文集的《作为效应的自由变量：实践篇》） \
大大简化了的课程，希望多少还能让人尝到一点增量式地、一步一步地开发编译器的滋味。文章还讲解了编译中怎样用可扩展效应，正是这门课目前所用的技术。

#link("https://okmij.org/ftp/tagless-final/Compiler/scratch/emulator.ml")[`emulator.ml`]（6K） \
一个初等的 x86-64 模拟器，供引言中讲解汇编语言之用。学这门课#emph[不]要求事先懂得汇编语言。

== 示例程序

为了让大家对源语言有个感性的认识，我们给出两个完整的程序。一个是冒泡排序：

```
function bubble_sort(xs: intarray) = begin
    function swap(i: int, j: int) = begin
      val temp = xs[i] in xs[i] := xs[j]; xs[j] := temp
    end
    in
    while
      var swapped := false in
      for i in 1 .. xs'last do
        if xs[i - 1] > xs[i] then
          swap(i - 1, i); swapped := true
        fi
      done;
      swapped
      do () done
end

function print_data(xs: intarray) =
    for i in xs'range do print_int(xs[i]); print_line() done

function read_data(xs: intarray) =
    for i in xs'range do xs[i] := read_int() done

array data[read_int()]
in
   read_data(data); print_data(data); print_line();
   bubble_sort(data);
   print_data(data)
```

另一个求出并打印 N 皇后问题的所有解：

```
// N 皇后问题
function nqueens(n:int) = begin
    array row[n]
    array col[n]
    array diag1[(2 * n) - 1]
    array diag2[(2 * n) - 1]

    function print_board() = begin
      for i in row'range do
      for j in col'range do
        print(if col[i] = j then " 0" else " ." fi)
      done; print_line()
      done; print_line()
    end

    function try(c: int) =
      if c = n then print_board() else
      for r in row'range do
        val rc1 = r + c
        val rc2 = r - c + n - 1
        in
        if row[r] = 0 & diag1[rc1] = 0 & diag2[rc2] = 0 then
          row[r] := 1;
          diag1[rc1] := 1;
          diag2[rc2] := 1;
          col[c] := r;
          try(c + 1);    // 递归
          row[r] := 0;   // 把数组复原，再试别的解
          diag1[rc1] := 0;
          diag2[rc2] := 0
       fi
     done
     fi

  in try(0)
 end

in
nqueens(8)
```

想必大家已经注意到了嵌套函数、`val` 和 `var` 的区别、数组的处理方式和循环的语法。

== 课程内容

讲过预备知识和 tagless-final 风格入门之后，我们就着手开发编译器，从最简单的语言一步步往前走：

+ 最简单的源语言：只有整数字面量
+ 一元表达式、布尔值、类型
+ LL(1) 语法分析、词法分析
+ 简单的二元表达式
+ 迁移到 `ocamllex`/`ocamlyacc`
+ 局部变量、作用域
+ 自由变量的意义：环境还是效应
+ 变量使用情况的分析与内存分配
+ 完整的表达式语言
+ 哑表达式与顺序执行
+ 可变变量、赋值、函数调用
+ 字符串与字符串操作
+ 整数数组
+ 比较与条件式
+ 循环
+ 函数声明、局部函数与过程
+ 类型检查，讲得更形式化一些，也更实用一些
+ 嵌套函数
+ 相互递归的函数
+ 最后的练习
+ 课程项目
+ 对语言设计的反思

== 构建工具

这门课用一套专门的构建系统，从某种意义上说，是把 `make` 精简、专门化、调校过的一个版本。它是为了支持增量式、分步的开发而设计的，只保留了用得着的东西。它简单、快速，在 macOS、Linux 和 WSL 之间可以移植。

这个构建工具其实是个名叫 `build.ml` 的 OCaml 脚本。跟 `make` 一样，脚本接收一张要构建的目标的表，按给定顺序逐一构建，出错就停。脚本是个普通的 OCaml 文件，也就可以当作普通的 OCaml 文件来编辑，例子见下。特别值得注意的是 `compiler_manifest`，它列出了构建编译器所需要的全部源文件，以及如何构建它们。

2022 年这门课用的是 `make`。用过就明白了，为什么自己写个构建工具会更顺手、更方便。首先，我们的编译器是靠扩充早先的代码造起来的，源代码分散在许多步里（每一步都有自己的目录）。第 23 步的代码可能用到 `step22/`、`step21/`、`step20/` 里的源文件。`make` 的 VPATH 设施支持的恰好就是这种用法，让 `make` 自己去找所需的文件。可是 `make` 究竟找到了什么，代码到底在哪里，却不清楚。要是能把所有的代码文件一一列出来，那就好多了。

前几步的一些文件，编译之前得先改名。比方说，`step21/lang.mli` 要改名为 `lang_21.mli`，因为 `step22/lang.mli` 要用这个名字把它包含进来。以前我只好用符号链接，弄得目录里乱糟糟的，维护起来也更麻烦。

文件这么分散，自动维护依赖关系就难了。Ocamldep 在这里帮不上忙。另一方面，为了构建最后的可执行文件，我们得#emph[按正确的顺序]把所有需要的 `.cmo` 文件显式地列举出来。这个顺序无论如何都得手工维护。不难看出，这恰好就是编译各个源文件的顺序。反正 `.cmo` 文件总得列出来，也就用不着什么工具去查找依赖关系了。（还得把 `.cmi` 文件也添进构建清单。）这样一来，我们假定构建是顺序（单线程）进行的，牺牲了并行性。照我们的经验，编译很快（即使从头全部重建也一样），没有必要并行。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Compiler/step31-build.ml")[`step31-build.ml`]（2K） \
一个完整的构建脚本示例

#link("https://okmij.org/ftp/tagless-final/Compiler/course-notes.pdf")[`course-notes.pdf`]（2752K） \
课程讲义第 4.1.1 节讲解了构建工具的用法。

#link("https://okmij.org/ftp/tagless-final/Compiler/util/build.ml")[`build.ml`]（9K） \
各条规则（包括时间戳检查等）和主函数的实现

== 实用工具

`util` 目录里放着常用的代码，特别是构建工具和测试框架。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Compiler/util/common.ml")[`common.ml`]（小于 1K） \
#link("https://okmij.org/ftp/tagless-final/Compiler/util/util.ml")[`util.ml`]（2K）

#link("https://okmij.org/ftp/tagless-final/Compiler/util/sq.mli")[`sq.mli`]（小于 1K） \
#link("https://okmij.org/ftp/tagless-final/Compiler/util/sq.ml")[`sq.ml`]（2K） \
简单的序列，拼接只用常量时间

#link("https://okmij.org/ftp/tagless-final/Compiler/util/build.ml")[`build.ml`]（9K） \
#link("https://okmij.org/ftp/tagless-final/Compiler/#build")[构建工具]

#link("https://okmij.org/ftp/tagless-final/Compiler/util/expect.ml")[`expect.ml`]（5K） \
测试框架：核对语法分析的结果、生成的代码以及编译所得代码的运行结果

#link("https://okmij.org/ftp/tagless-final/Compiler/util/Makefile")[`Makefile`]（小于 1K） \
#link("https://okmij.org/ftp/tagless-final/Compiler/Makefile.common")[`Makefile.common`]（小于 1K）
