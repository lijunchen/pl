#import "../common.typ": *

= 学习软件架构 <matklad-software-architecture>

#note[原文：#link("https://matklad.github.io/2026/05/12/software-architecture.html")[Learning Software Architecture]，2026 年 5 月 12 日发布。]

有人来信问，作为搞物理研究的，怎样学习软件设计。我的答复如下：

在职业生涯的早期，我曾在#link("https://lp.jetbrains.com/biolabs/")[一个生物信息学实验室]工作，所以我想自己明白你说的“科学代码”是怎么回事！我的想法是：

#emph[第一点]是元层面的：“软件设计”最好在实践中学习。我在大学里虽然上过一些正式的“设计”课程，甚至在课程项目中当过“架构师”，但那大多是过家家，是幼儿园小朋友扮演消防员。真正教会我怎样做事的，是职业生涯中的一次偶然：我的第二个真正的项目（#link("https://github.com/intellij-rust/intellij-rust")[IntelliJ Rust]）把我推上了领导的位置，设计就成了我的问题。我在 IJ Rust 中确实犯过几个错误，但都不太可怕，而且我学到了很多。所以，好消息是：软件工程足够简单，只要有好钻研的头脑，就可以从第一原理出发（再随便读些博客文章）把它弄明白。

#emph[第二点]也是元层面的，却是坏消息：#link("https://en.wikipedia.org/wiki/Conway%27s_law")[康威定律]很重要。软件的发生，重演着生产它的那个组织的社会架构。#link("https://neugierig.org/software/blog/2020/05/ninja.html")[neugierig] 说得很漂亮：

#quote(block: true)[
如果要用一句话来总结我所学到的东西，那就是：我们谈起编程，总好像它就是写代码，但到头来，代码没有架构重要，而架构又没有社会问题重要。
]

工业软件与科学软件的差异，你已经感受到了。我猜，原因与其说是有没有构建软件的知识，不如说是人们在怎样的激励之下生产软件。比如“我读博士，三个月内必须发表一篇论文”，也许这就说明了很多问题？

对此，你可以做两件事。#emph[其一]，有时，你有机会为一个项目设计激励结构，或者推它一把。这样的机会千载难逢，但影响很大。#emph[这]就是 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.17.4/docs/TIGER_STYLE.md")[TIGER\_STYLE] 背后的秘方：不是那组规则本身，而是使那组规则成为好主意的社会环境。

#emph[其二]，你可以飞速走完悲伤的四个阶段，直达接受。激励结构几乎从来都不会如你所愿，但如果不能改变它，可以适应它。大多数工业软件项目也是如此：从来没有时间把事情做得妥妥当当，你只能在给定的约束下尽力而为。

以 #link("https://github.com/rust-lang/rust-analyzer")[rust-analyzer] 为例。这个项目的物理现实是，它既非常深（它是编译器！好耶！），又非常宽（与 LLM 相反，经典的 IDE 是由#emph[许许多多]专门构建的功能组成的）。社会现实则是，“深的编译器”可以吸引少数才华横溢、全心投入的贡献者，而“宽的功能”也许很适合一支周末战士的大军：他们在学习 Rust，没有精力长期参与项目，但可以花上一两个小时，挠一挠自己的痒处。

我坚持开发 `rust-analyzer` 不必构建 `rustc`，坚持它可以用稳定版来构建，没有任何 C 依赖，整个测试集只需几秒钟，这些都是为了吸引能作出重大贡献的人。我去跟构建系统搏斗，是为了让人们能专心改进借用检查器，不必操心任何别的事情。

为了吸引周末战士，rust-analyzer 的内部拆分为多项独立的功能，每项功能在运行时都由 `catch_unwind` 来守护。我的想法是，对那里的质量，我#emph[有意]不太在意，一个增加功能的 PR，只要“正常情况可用，并且有测试”，就可以合入。代码崩溃也没有关系，反而会吸引更多的贡献者，只要：

- 质量问题局限在某项功能之内，不会波及别处；
- 在运行时，用户察觉不到崩溃（关键在于，rust-analyzer 的功能使用的是不可变的快照，不会污染数据）。

相比之下，对支撑各项功能的核心#emph[脊柱]，我对质量就讲究得多。

不去修正激励结构，而是适应它，这样做有一点要当心：未来是不确定的，而且往往以最不方便的方式到来。rust-analyzer 这项#emph[实验]，最初的动机是不必再另写一个编译器（像 IntelliJ Rust 中的那个），并为更好的 LSP 架构制作#emph[原型]，再把学到的东西反馈给 `rustc`。所以，即使在核心部分（特别是在核心部分），代码也是#emph[非常]实验性的。唉。看来，现在我们又多了一个甩不掉的编译器？

我大胆猜测，uutils 项目也发生了类似的事：它一开始是人们学习 Rust 时首选的去处，最后却成了 Ubuntu 的 coreutils 实现。

#emph[第三]，来说一些具体的建议。可惜，我不知道有哪一本书可以推荐，说真理尽在其中。这样的书，恐怕只能在博尔赫斯的某篇伪托的短篇小说中找到：在这里，实践似乎是必不可少的。但下面这些值得关注：

Gary Bernhardt 的演讲 #link("https://www.destroyallsoftware.com/talks/boundaries")[Boundaries] 是我一直以来的最爱。它有扎实而具体的建议，而且正是它，引我去探究元层面的问题。

#link("https://matklad.github.io/2021/05/31/how-to-test.html")[《怎样测试》]，要是我当年就有这样一篇文章该多好。测试的重要性，我立即就明白了，但花了很长时间，我才变得足够狂妄，敢于承认流传最广的测试建议大多是装神弄鬼的狗皮膏药，并想清楚真正有效的是什么。

#link("https://zguide.zeromq.org/docs/chapter6/")[∅MQ 指南]，以及#link("http://hintjens.com")[Pieter Hintjens 的其他著作]，让我学会了按康威定律的思路来想问题。rust-analyzer 的那种“功能开发”架构，就是#link("http://hintjens.com/blog:106")[乐观合并]的应用。

Jamii 的 #link("https://www.scattered-thoughts.net/writing/reflections-on-a-decade-of-coding/")[Reflections on a decade of coding] 非常出色，非常“元”。我有意把它放在#link("https://matklad.github.io/links.html")[我的链接]的第一条。

#link("https://www.tedinski.com/archive/")[Ted Kaminski] 的博客，是最接近于系统的软件开发理论的东西，它的形式也很恰当：为一本不存在的书所作的一组笔记！

至于真正的书，人们经常推荐 #link("https://abseil.io/resources/swe-book")[《Software Engineering at Google》]和 Ousterhout 的《The Philosophy of Software Design》。它们都不错。特别是前者，让我知道了#link("https://matklad.github.io/2022/07/04/unit-and-integration-tests.html")[几个重要的名字]。但对我来说，它们都算不上石破天惊。
