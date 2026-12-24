#import "../common.typ": *

= UB 对较新的语言来说可能是错误的术语 <matklad-ub-might-be-the-wrong-term-for-newer-languages>

#note[原文：#link("https://matklad.github.io/2023/04/02/ub-might-be-the-wrong-term-for-newer-languages.html")[UB Might Be a Wrong Term for Newer Languages]，2023 年 4 月 2 日发布。]

这是一篇关于未定义行为的短文，假定读者熟悉这个主题（入门见#link("https://blog.llvm.org/2011/05/what-every-c-programmer-should-know.html")[这篇文章]）。太长不看版：我认为，Zig 和 Rust 这样较新的语言沿用 C 标准的说法，可能是个错误。严格说来，这只是用词的问题，属于“注释的词法语法”之争。

C 标准留下了许多未定义的行为，但它允许具体的实现填补空白，对其中一些给出定义。例如，C23 把 `realloc(ptr, 0)` 变成未定义行为，这样，POSIX 就可以进一步细化它，而不与标准冲突（#link("https://www.open-std.org/jtc1/sc22/wg14/www/docs/n2464.pdf")[来源]）。

实现也可以让 UB 继续未定义。如果用这个实现编译的程序碰到了这条 UB 路径，那么#emph[整个]程序的行为就是未定义的（或者不如说，只受执行环境的约束。#emph[其实]不可能召唤出鼻恶魔，因为用户空间的进程，除了系统调用，没有别的办法逃出自己的内存空间，而并没有召唤鼻恶魔的系统调用）。

标准留下的未定义行为，C 的实现#emph[不必]但#emph[可以]给出定义。为某个实现编写的 C 程序，可以依赖在标准中未定义、但在这个实现中有定义的行为。

#link("https://doc.rust-lang.org/reference/behavior-considered-undefined.html")[Rust] 和 #link("https://ziglang.org/documentation/0.10.1/#Undefined-Behavior")[Zig] 这样的现代语言，沿用了“未定义行为”这个术语，但想表达的意思有微妙的不同。出现 UB 的程序，#emph[一律]看作无效的。即使 Rust 的另一种实现对某些 UB 给出了定义，碰到这些行为的程序也仍然是不正确的。

因此，我认为这里最好换一个术语。具体用什么词，我还不敢说，但有几个合理的选项，如“不会陷入（non-trapping）的编程错误”或“无效行为”。它要表达的是，程序的执行只要包含非法行为，在任何实现下都是无效的。

有意思的是，C++ 在这方面领先一步，它明确地有“格式错误，不要求诊断”（ill-formed, no diagnostic required）这个概念。

更新：后来我得知，Zig 正在#link("https://github.com/ziglang/zig/issues/2402")[更新其术语]。新术语是#dfn[非法行为]（illegal behavior）。这很完美，“非法”的意味恰到好处：成文的规格说明明确宣布它不正确。
