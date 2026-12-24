#import "../common.typ": *

= 学习软件架构 <matklad-software-architecture>

#note[原文：#link("https://matklad.github.io/2026/05/12/software-architecture.html")[Learning Software Architecture]，2026 年 5 月 12 日发布。]

答复一封电子邮件，它询问身为物理研究者怎样学习软件设计的技能：

在职业生涯的早期，我曾在#link("https://lp.jetbrains.com/biolabs/")[一个生物信息学实验室]工作，所以我想自己理解你所说的“科学代码”现象！我的想法如下：

#emph[第一点]元观察是，“软件设计”最好在实践中学习。虽然我在大学里上过一些正式的“设计”课程，甚至在课程项目中当过“架构师”，但那大多是过家家，是幼儿园小朋友扮演消防员。真正教会我怎样做事的，是职业生涯中的一次偶然，我的第二个真正的项目（#link("https://github.com/intellij-rust/intellij-rust")[IntelliJ Rust]）把我推到了软件领导的位置，并使设计成为我的问题。我在 IJ Rust 中确实犯过几个错误，但都不太可怕，而且我学到了很多。所以，这是好消息：软件工程足够简单，好钻研的头脑可以从第一原理出发（并阅读随机的博客文章）把它弄明白。

#emph[第二点]元观察是坏消息：#link("https://en.wikipedia.org/wiki/Conway%27s_law")[康威定律]很重要。软件的发生重演着生产软件的组织的社会架构。或者，正如 #link("https://neugierig.org/software/blog/2020/05/ninja.html")[neugierig] 雄辩地说的那样：

#quote(block: true)[
如果要用一句话来总结我所学到的东西，那就是：我们谈论编程时，好像它就是编写代码，但最终，代码没有架构重要，而架构又没有社会问题重要。
]

我怀疑，你所感受到的工业软件与科学软件之间的差异，与其说在于构建软件的知识，不如说在于迫使人们生产软件的激励场。像“我的博士学业要求在三个月内发表一篇论文”这样的事，也许就是重要的解释？

在这里，你可以做两件事。#emph[其一]，有时，你有机会为项目设计或推动激励结构。这千载难逢，但影响很大。#emph[这]就是 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.17.4/docs/TIGER_STYLE.md")[TIGER\_STYLE] 背后的秘方：不是那组规则本身，而是使那组规则成为好主意的社会背景。

#emph[其二]，你可以飞速走完悲伤的四个阶段，到达接受。激励结构几乎从来都不是你所希望的那样，但如果不能改变它，可以适应它。对大多数工业软件项目来说，也是如此：从来没有时间把事情做得妥当，你必须在给定的约束下尽力而为。

让我用 #link("https://github.com/rust-lang/rust-analyzer")[rust-analyzer] 来举例。这个项目的物理现实是，它同时非常深（它是编译器！好耶！）又非常宽（与 LLM 相反，经典的 IDE 是#emph[许许多多]专门构建的特殊功能）。社会现实是，“深的编译器”可以吸引少数才华横溢的专注贡献者，而“宽的功能”可能非常适合一支周末战士的大军，这些人在学习 Rust，没有持续参与项目的精力，但可以花上一两个小时来挠自己的痒处。

我坚持 `rust-analyzer` 不要求构建 `rustc`，坚持它可以在稳定版上构建，没有任何 C 依赖，整个测试集只需几秒钟，这些都是为了服务于吸引影响大的贡献者这个目标。我应付构建系统，是为了确保人们可以处理借用检查器，而不必考虑任何其他事情。

为了吸引周末战士，rust-analyzer 的内部拆分为多项独立的功能，每项功能在运行时都由 `catch_unwind` 来守护。我的想法是，#emph[明确地]不太在意那里的质量，合入功能 PR 的门槛是“正常路径可用，并且有测试”。代码崩溃也没有关系，这只会吸引更多的贡献者，只要：

- 质量问题隔离在某项功能之内，不会外溢，
- 在运行时，用户看不到崩溃（至关重要的是，rust-analyzer 的功能使用不可变的快照，不会毒化数据）。

相比之下，在处理支撑各项功能的核心#emph[脊柱]时，我对质量就相对讲究得多。

关于适应激励结构而不是修正它，有一句忠告：未来是不确定的，而且往往以最不方便的方式发生。rust-analyzer 这项#emph[实验]最初的动机，是避免编写平行的编译器（IntelliJ Rust 中的那个），并为 LSP 的更好架构制作#emph[原型]，以便把所学到的东西反馈给 `rustc`。所以，即使在核心部分（特别是在核心部分），代码也是#emph[非常]实验性的。唉。我想，现在我们又多了一个甩不掉的编译器？

我大胆猜测，uutils 项目也发生了类似的事，它一开始是人们学习 Rust 的首选去处，最后成了 Ubuntu 的 coreutils 实现。

#emph[第三]，现在来说一些具体的建议。可惜，我不知道有哪一本书包含了真理，可以推荐。我怀疑，这样的书只能在博尔赫斯的某篇伪托的短篇小说中找到：实践在这里似乎是必不可少的要素。但下面是一些值得关注的东西：

Gary Bernhardt 的演讲 #link("https://www.destroyallsoftware.com/talks/boundaries")[Boundaries] 是我一直以来的最爱。它包含扎实的对象层面的建议，而且对我来说，它触发了元层面的探究。

#link("https://matklad.github.io/2021/05/31/how-to-test.html")[《怎样测试》]是我当年希望能有的东西。我立即就理解了测试的重要性，但花了很长时间才变得足够自负，敢于承认引用最广的测试建议大多是巫术般的狗皮膏药，并把真正有效的东西概念化。

#link("https://zguide.zeromq.org/docs/chapter6/")[∅MQ 指南]，以及更一般地说，#link("http://hintjens.com")[Pieter Hintjens 的著作]，把康威定律的思考方式介绍给了我。rust-analyzer 的那种“功能开发”架构？就是#link("http://hintjens.com/blog:106")[乐观合并]的应用。

Jamii 的 #link("https://www.scattered-thoughts.net/writing/reflections-on-a-decade-of-coding/")[Reflections on a decade of coding] 非常出色，非常“元”。我有意把它放在#link("https://matklad.github.io/links.html")[我的链接]的第一条。

#link("https://www.tedinski.com/archive/")[Ted Kaminski] 的博客是最接近连贯的软件开发理论的东西，它恰如其分地以一本不存在的书的笔记形式来呈现！

至于真正的书，人们经常推荐 #link("https://abseil.io/resources/swe-book")[《Software Engineering at Google》]和 Ousterhout 的《The Philosophy of Software Design》。它们都不错。特别是前者，它帮助我得到了#link("https://matklad.github.io/2022/07/04/unit-and-integration-tests.html")[几个重要的名字]。但它们对我来说不是开创性的。
