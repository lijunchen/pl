#import "../common.typ": *

= 附录 D　阅读材料

本书讲的是 Standard ML of New Jersey 编译器的优化器和代码生成器。以下文献介绍这个系统的其他方面。

#b[Appel 和 MacQueen \[13\]];《一个 Standard ML 编译器》。本文介绍了这项工作在开发早期的进展。

#b[Appel 和 MacQueen \[14\]];《Standard ML of New Jersey》。本文总结了当时已完成的工作。

#b[Baudinet 和 MacQueen \[19\]];《ML 的树模式匹配》。文中介绍了一种从模式匹配生成高质量决策树的高效算法。

#b[MacQueen \[61\]];《Standard ML 模块的实现》。介绍一种高效算法，应用函子时可避免大量复制静态语义信息。

#b[MacQueen \[62\]];《面向函数式程序设计的高阶类型系统》。阐述 Standard ML 模块语言的设计依据。

#b[Appel、Duba 和 MacQueen \[9\]];《在优化与垃圾回收并存时进行性能剖析》。介绍一种简单的、大体沿用常规的程序执行剖析方法，利用调用计数和定时器中断。

#b[Appel 和 Jim \[11\]];《continuation-passing 与 closure-passing style》。这篇短文概述了本书介绍的部分表示方法和算法。

#b[Appel \[6\]];《简单的分代垃圾回收与快速分配》。介绍两代垃圾回收器（1988 至 1991 年的版本），以及靠缺页陷阱检测堆溢出的方法（现已不用）。

#b[Appel \[7\]];《一个运行时系统》。较详细地介绍 Standard ML of New Jersey 的运行时系统（1990 年的版本），但不包括两代垃圾回收器。

#b[Duba、Harper 和 MacQueen \[37\]];《ML 中一等 continuation 的类型》。形式化描述了 #it[call-with-current-continuation]; 的多态类型检查。

#b[Tolmach 和 Appel \[88\]];《无需逆向工程的 Standard ML 调试》。介绍一种新颖而高效的 SML/NJ 重放调试器，它利用一等 continuation，不依赖于代码生成器和运行时系统。

#b[Tarditi、Acharya 和 Lee \[86\]];《无需汇编：将 Standard ML 编译为 C》。SML/NJ 编译器在溢出阶段之后本来要翻译成抽象机指令，这里改为翻译成 C 代码；所得的 C 代码无法阅读，可移植性却相当好。

#b[Reppy \[72\]];《Standard ML 中的异步信号》。文中讨论了如何设计、实现和使用一套处理异步信号（如用户中断）的机制。

#b[Reppy \[73\]];《基于事件的并发程序设计：Concurrent ML 手册》。Concurrent ML（CML）是用 Standard ML 编写并发程序的系统。CML 程序由一组#it[线程];（或称轻量级进程）组成，线程之间在通道上以同步消息传递的方式通信。

#b[Reppy 和 Gansner \[74\]];《eXene 库手册》。该库为 X 窗口系统提供 Concurrent ML 接口，与常见的 X 接口相比，可让程序写得清晰得多。

#b[Cooper 和 Morrisett \[31\]];《为 Standard ML 添加线程》。为 Standard ML of New Jersey 增加多控制线程，提供共享变量、互斥锁、条件变量和信号。
