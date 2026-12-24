#import "../common.typ": *

= UB 对较新的语言来说可能是错误的术语 <matklad-ub-might-be-the-wrong-term-for-newer-languages>

#note[原文：#link("https://matklad.github.io/2023/04/02/ub-might-be-the-wrong-term-for-newer-languages.html")[UB Might Be a Wrong Term for Newer Languages]，2023 年 4 月 2 日发布。]

这是一篇关于未定义行为的短文，假定读者熟悉这个主题（入门见#link("https://blog.llvm.org/2011/05/what-every-c-programmer-should-know.html")[这篇文章]）。太长不看版：我认为，把 C 标准的措辞沿用到 Zig 和 Rust 这样较新的语言中，可能是个错误。这严格地说只是用词的问题，属于“关于注释的词法语法”之争。

C 标准留下了许多未定义的行为。但是，它允许任何特定的实现填补空白，对一些在标准中未定义的行为给出定义。例如，C23 把 `realloc(ptr, 0)` 变成未定义行为，使 POSIX 可以进一步细化它，而不与标准冲突（#link("https://www.open-std.org/jtc1/sc22/wg14/www/docs/n2464.pdf")[来源]）。

实现让 UB 保持未定义，也是有效的。如果用这个实现编译的程序碰到了这条 UB 路径，那么程序#emph[作为整体]的行为就是未定义的（或者不如说，以执行环境为限。#emph[其实]不可能召唤出鼻恶魔，因为用户空间的进程除了作系统调用之外，不能逃出自己的内存空间，而并没有召唤鼻恶魔的系统调用）。

C 的实现#emph[不必]但#emph[可以]对标准留下的未定义行为给出定义。为特定实现编写的 C 程序，可以依赖在标准中未定义、但在这个实现中有定义的行为。

#link("https://doc.rust-lang.org/reference/behavior-considered-undefined.html")[Rust] 和 #link("https://ziglang.org/documentation/0.10.1/#Undefined-Behavior")[Zig] 这样的现代语言重用了“未定义行为”这个术语。但是，所意图的语义有微妙的不同。表现出 UB 的程序#emph[总是]看作无效的。即使 Rust 的另一种实现对 Rust 的某些 UB 给出了定义，碰到这些行为的程序也仍然是不正确的。

因此，我认为这里最好使用不同的术语。我还没有准备好提议具体的措辞，但有几个合理的选项，如“不会陷入（non-trapping）的编程错误”或“无效行为”。所意图的语义是，任何包含非法行为的程序执行，在任何实现下都是无效的。

有意思的是，C++ 在这方面领先一步，因为它有明确的“格式错误，不要求诊断”（ill-formed, no diagnostic required）这个概念。

更新：后来我得知，Zig 正在#link("https://github.com/ziglang/zig/issues/2402")[更新其术语]。新术语是#dfn[非法行为]（illegal behavior）。这很完美，“非法”恰好有正确的意味：由书面的规格说明明确宣布为不正确。
