#import "../common.typ": *

= J. Strother Moore：NQTHM 与 ACL2 定理证明器的历史与教训 <oleg-acl2>

#note[原文：#link("https://okmij.org/ftp/Computation/Impressions/ACL2.html")[J. Strother Moore: History and Lessons of NQTHM and ACL2 Theorem Provers]，作者最后更新于 2026 年 8 月 6 日。]

== 引言

这是我对 J. Strother Moore 在 PADL 2002（2002 年 1 月 20 日，俄勒冈州波特兰）上所作的特邀报告“Machine reasoning about machines: ACL2 theorem prover”的总结。报告与会议论文集（LNCS 2257）中的论文颇为不同，那篇论文题为“Single-Threaded Objects in ACL2”，讲的是 ACL2 版本的 Haskell 单子。而报告讲的是 ACL2 证明器及其前身“Boyer–Moore 定理证明器（NQTHM）”的历史、能力和教训。

最初的 NQTHM 项目始于 1971 年，当时 Moore 从 MIT 毕业后在爱丁堡大学读博士，并在那里结识了 Boyer。他们受到 Woody Bledsoe 的影响，也受到这样一个洞见的影响：用归结来证明定理，实际上就是用谓词演算#emph[编程]。

这一洞见在 ACL2——即“A Computational Logic for Applicative Common Lisp”——中得到了充分的实现，ACL2 是用 Common Lisp 的一个纯应用式（即纯函数式）子集写成的。定理的规约语言与实现语言成了同一种语言！因此证明器可以证明它自身的一部分。此外，由于 ACL2 的规约就是 Common Lisp 代码，它可以编译执行。人们不仅可以证明规约的性质，还可以直接运行它，从而把它当作一个可证明的实现。在证明 AMD Athlon 浮点单元的正确性时，这一点非常有用。

J. Strother Moore 说，他编写和维护命令式的证明器 NQTHM 达 18 年以上，编写和维护纯函数式的 ACL2 证明器也有 11 年，这些经验表明应用式风格更好。他说他再也不会回到命令式风格了。

=== 版本

当前版本为 2002 年 1 月。

=== 参考文献

#link("http://www.cs.utexas.edu/users/moore/") \
J. Strother Moore 的主页。特别要看他的“My” Best Ideas 页面。

除了定理证明器，他还和 Boyer 一起发现了以他们的名字命名的字符串匹配算法和多数表决算法，并发明了公式（以及一般文本）编辑的高效方法，后来被 MS Word 采用。J. Strother Moore 在博士论文中还用 Lisp 开发了一种类似 Prolog 的语言，与 Prolog 本身大致同时。

== NQTHM

NQTHM 把 Lisp 代码当作逻辑来表达定理。证明器本身也是用 Lisp（一种自制的方言）写的。逻辑是一阶的，没有量词。不过这个证明器擅长归纳证明。Boyer–Moore 证明器的第一个成果，是证明了存在一个有三个元素的表。接着他们证明了表的拼接满足结合律，以及素因数分解的唯一性。证明器变得越来越聪明，掌握了自然数、整数和有理数的知识（连同它们的相等与不等性质）、二元决策图（BDD），以及基于同余的重写。

每个证明了的引理都会自动加入已知真事实的数据库——并可以立即用于证明其他定理。我们还可以证明重写规则和推理策略——并把它们加入数据库供以后使用。证明器每成功证明一次，就变得更聪明一些。

在 80 年代，Boyer、Moore 和他们的学生证明了停机问题的不可判定性，以及 Gödel 第一不完备性定理。后者的证明需要 2000 个引理。他们接着证明了一个示例微处理器的设计、一个微处理器的汇编器的正确性，甚至一个简单操作系统的正确性。

=== 参考文献

#link("http://www.cs.utexas.edu/users/moore/best-ideas/nqthm/innovations.html") \
NQTHM 的关键思想

#link("http://www.cs.utexas.edu/users/moore/best-ideas/nqthm/index.html") \
已证明成果的完整列表

== ACL2

1989 年，Boyer 和 Moore 打开一个空的 Emacs 缓冲区，开始彻底重写 NQTHM。结果就是 ACL2 证明器。NQTHM 中的定理表达为 Lisp 表达式；证明器本身用一种自制的 Lisp 方言写成，大体上是命令式风格。Boyer 和 Moore 首先是想换用 Common Lisp（CL），这样就不必维护自己的编译器；但更主要的是，他们想用 CL 的一个纯应用式子集重写证明器。最大的吸引力在于规约语言和实现语言成了同一种语言；于是可以用证明器来证明它自身（的一部分）。结果表明，纯函数式风格带来了更好、更易维护的代码。

ACL2 证明器有 7.2 万行代码。文档占 1.7 MB；此外，代码中的注释占 1.2 MB。每当作者扩展或修正一个函数，他们都会在注释中描述动机和所做的改动。因此 ACL2 的注释反映了定理证明器三十年的演化。

正如 ACL2 网页所说：“我觉得这个系统用它自己的逻辑编写，真是太酷了。有多少定理证明器能这么说？你能说出几个 5 MB 的应用式程序？”

ACL2 相当频繁地用于实际项目（AMD Athlon FPU、一个 Motorola DSP 处理器、一个 JVM 芯片以及一个 strcpy()/strcat()/… UNIX 字符串库的正确性证明），部分原因是它很快。ACL2 有很多加速证明的技巧，例如“惰性”β 归约。后者设法把几个待做的 β 归约捆在一起，在一次遍历（可能极其巨大的）项的过程中一并执行。例如，Motorola CAP DSP 处理器的一个正确性证明生成了一个长达 25 MB 的中间公式。ACL2 连更大的公式也能对付。

=== 参考文献

#link("http://www.cs.utexas.edu/users/moore/best-ideas/acl2/index.html") \
ACL2 概要与创新

#link("http://www.cs.utexas.edu/users/moore/acl2") \
ACL2 主页

主页列出了两本书和几届 ACL2 研讨会。网站上有完整的、带超链接的 ACL2 文档。ACL2 可以从上述网站免费下载。

== ACL2 与类型

ACL2 的规约语言和代码本身都是无类型的。不过，ACL2 能推断出正确性约束：例如，如果一个定理或函数的陈述中含有 (CAR L)，那么 L 必定是一个 CONS。ACL2 教程给出了一个很好的例子。当用户输入：

```lisp
        ACL2 !>(defun rev (x)
                 (if (endp x)
                     nil
                   (append (rev (cdr x))
                           (list (car x)))))
```

系统回应道

#quote(block: true)[接纳 `REV` 是平凡的，使用关系 `E0-ORD-<`（已知它在 `E0-ORDINALP` 所识别的论域上是良基的）和度量 `(ACL2-COUNT X)`。我们观察到 `REV` 的类型由定理 `(OR (CONSP (REV X)) (EQUAL (REV X) NIL))` 描述。我们用到了原始类型推理和 `:type-prescription` 规则 `BINARY-APPEND`。]

注意系统是如何算出 `rev` 的类型的。类型被表述为一个定理，它可以由 ACL2 证明，然后在每次应用函数 `rev` 时用作附加条件。这正是 Curry–Howard 同构在起作用！因此，静态类型系统并不是必需的。

不过，J. Moore 仍保持开放的心态。有人问他，如果现在从一个空的 Emacs 缓冲区重新开始，他会怎么做；他回答说，他会非常认真地考察 Haskell。他的一位（以前的）学生正为此摆弄 Haskell；Moore 说，到目前为止，那位学生发给他的所有 Haskell 代码，他都能在 ACL2 中贴切而优雅地模拟出来。J. Moore 有点担心 Haskell 在性能方面会表现如何。不过他没有提到任何研究。

== ACL2 的成就

ACL2 的一个引人注目的成果，是证明了 AMD Athlon 处理器的浮点单元（FPU）严格按照 IEEE 规范执行基本的浮点运算（加、减、乘、除和平方根）。确切地说，他们证明了处理“扩展精度”浮点数的那个单元是正确的。普通的浮点数由一个单独的硬件单元转换为扩展格式，该单元也处理非规格化数、NaN 和无穷大。那正是 Pentium FDIV 丑闻的时候。AMD 的管理层一想到即将推出的 Athlon 可能有某个罕见却极其丢脸的错误，就惊恐不已。

浮点单元是用寄存器传输语言（RTL）规定的——这是一种常见的硬件描述语言，描述各种逻辑/算术部件的寄存器以及数据传输。为了证明 FPU 的正确性，Moore 和他的小组不得不开发一个从 RTL 到 ACL2（证明器的输入语言）的翻译器。Moore 必须让 AMD 管理层相信这个翻译是可靠的。可惜，RTL 没有精确的规定；它的语义由一个 RTL 模拟器定义。

ACL2 的规约本身就是 ACL2 代码，也就是应用式的 Common Lisp 代码。这一点结果非常方便：ACL2 规约可以执行。因此，FPU 的 ACL2 #emph[规约]可以看作 FPU 的一个模拟器：它接受表示输入浮点数的位模式，打印出输出的位模式。要让管理层相信 ACL2 的 FPU 规约是原始 RTL 规约的可靠表示，就需要表明这两个 FPU 模拟器是等价的。管理层给了 Moore 8000 万个测试向量，那是为验证 RTL 规约而设计的。编译后的 ACL2 规约代码对这些向量产生的结果与 RTL 模拟器相同。这让 AMD 管理层相信 ACL2 规约准确地反映了他们 FPU 的 RTL 代码。此后，Moore 和他的学生着手证明 ACL2 的 FPU 规约与 IEEE 算术规则一致。他们找到了四个真正的错误——RTL 模拟器证实了它们确实是错误。这四个错误在此前试过的全部 8000 万个测试向量下都幸存了下来！

Moore 和他的学生后来为一个 IBM 4758 加密处理器证明了正确性定理。这些定理促成了该加密处理器获得 IFIPS 140-1 评级，这是任何硬件和软件所能获得的最高安全评级。

=== 参考文献

#link("http://www.cs.utexas.edu/users/moore/best-ideas/acl2/index.html") \
ACL2 证明的更多（在工业上重要的）成果

== Boyer 与 Moore

Moore 与 Boyer 的合作持续了二十年。两人在全国各地辗转，最后都到了得克萨斯大学（奥斯汀）。然后突然之间，Boyer 对哲学产生了兴趣。他现在是得克萨斯大学（奥斯汀）哲学系的教授，教柏拉图和苏格拉底，也给计算机专业的学生教集合论入门。J. Moore 提到，他的系至今还会收到写给“Boyer-Moore 教授”的信。

== Boyer–Moore 字符串匹配

报告人免不了被问到 Boyer–Moore 字符串匹配算法。他说，它的发现是一个“啊哈”时刻——在加利福尼亚的某一天。
