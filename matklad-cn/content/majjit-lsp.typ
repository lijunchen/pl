#import "../common.typ": *

= Majjit LSP <matklad-majjit-lsp>

#note[原文：#link("https://matklad.github.io/2024/12/13/majjit-lsp.html")[Majjit LSP]，2024 年 12 月 13 日发布。]

给初生的 #link("https://github.com/martinvonz/jj")[jj] 生态系统提一个异想天开的建议！

我在浏览 #link("https://neugierig.org/software/blog/2024/12/jujutsu.html")[Martin 的文章]时，其中关于 VS Code 的一节触发了我这一串思绪。简单地说，VSCode 内置了一些与 git 的集成，它们不一定能直接用于 jj。直接的解决办法，当然是给 VSCode 加上对 jj 的一等支持。

但我想要更好的。具体地说，我其实不喜欢 VS Code 的 VCS UI。我用的是 #link("https://github.com/kahole")[\@kahole] 为 VSCode 所作的出色的 #link("https://magit.vc")[Magit] 实现，即 #link("https://github.com/kahole/edamagit")[edamagit]。要实现 VCS 的用户界面，Magit 客观上就是正确的方式（稍后会详谈）。

所以，我得等待有人编写 Magit/jj/VSCode 这个三元组合。更糟糕的是，我其实想在某个时候换到 Zed，而没有 Magit 正是较大的障碍之一。可是 Zed 目前的插件 API 还不够丰富，没法表达它。

另一方面，VSCode 中的 Magit 和 Emacs 中的 Magit 虽然是两个单独的代码库，但在用户看来，基本上是同一样东西。我们#emph[显然]缺少一个#link("https://www.oilshell.org/blog/2022/02/diagrams.html")[细腰]，有了它，Magit 就只需要实现一次。

或者不如说，有一个“勉强够用”的细腰，即 shell/终端组合。#emph[可以]实现一个 magit-tui，供（比如说）Vim 和 #link("https://helix-editor.com")[Helix] 共用。但这个细腰很烂。它有拜占庭式的复杂性（见鬼，为什么内核需要直接参与），有没法修正的设计 bug（terminfo 数据库，以及必须分别设置终端模拟器和 shell 的颜色主题），还缺少功能（例如窗口管理）。我#emph[认为]，这里可以有极其巨大的改进。关于它，我有#link("https://github.com/matklad/abont")[另外一组笔记]，但那是从原子开始重新发明轮子的大工程。

幸好，眼前的问题只是在任何编辑器中为 jj 提供一等的 UI，我认为有一条捷径！可以只实现一次“jj 的 magit”，然后几乎不费力气，就能在任何编辑器中使用，不论是 GUI 还是终端。为了不马上剧透答案，让我先讲讲：

== Magit 是什么

核心的想法是#strong[文本文件就是用户界面]。就是这样！这是 Emacs（和 Acme）的范式，而 Magit 是其中最成功的应用。文本就是界面，这意味着两件事：

- 当需要向用户呈现信息时，以文本格式来呈现。
- 当需要用户#emph[输入]时，也由文本来驱动。最简单的形式是，用户可以“点击”文本中的某个词。

让我们把它应用于 VCS 的各种 UI 任务。最基本的，当然是告诉用户有哪些改动。为此可以生成文本 diff，即每一行都标有 `+` 或 `-` 的文件。在此之上，可以逐步加上许多增强：

- 当然，`+` 行显示为绿色，`-` 行显示为红色。
- 连续的改动合为一个改动块，每个改动块都可以单独折叠。
- diff 可以涉及多个文件，文件就构成折叠层次的又一层。递归地折叠整个 diff，就得到改动文件的列表，从中可以逐层深入到单个文件。

这是界面的#emph[呈现]一侧。再来看交互：

点击 diff 中的任何一行，都会打开工作副本中的相应文件。这与分屏（终端这个细腰所缺少的功能）配合得很好：右边是层次化的 diff，左边是代码。在 diff 文件中移动光标，工作副本的视图也会随之移动。

要弄懂较大的改动，这是非常高效的界面。你用这种层次化的 diff 来打开改动。一开始，一切都是折叠的，只看到改动文件的列表，由此可以了解这次改动的背景。然后，展开最有意思的那个文件，开始细看 diff。如果看到某个改动块，觉得需要更多上下文才能理解，就点击它，在屏幕的另一半查看改动行所在的整个函数。

VCS 的其余部分，可以自然地在此之上构建。在改动块和文件之上，再加一层提交。于是，“一切都折叠”现在就是提交的列表。有了提交列表的视图，怎样操作历史也就很自然了。如果想交换两个提交的次序，就在“提交列表”这个文本文档中交换两行。

如果想拆分单个提交，可以打开一个文本文档，其中有#emph[两个] diff，一个是这个提交，另一个最初是空的。点击改动块，就把它从一个 diff 移到另一个。

当然，还可以有一个“仪表板”文本文档，显示最近一次提交（jj）或暂存区（git）的 diff、最近提交的列表、“分支”的列表，并带有通往所有 VCS 操作的“超链接”。

== 适用于所有编辑器的 Magit

最后，就是促使我写本文的想法：

#strong[可以把上述所有文件都物化到磁盘上]

也就是说，对仪表板，我们不去编写定制的编辑器扩展，来产生虚拟的文本缓冲区，而是直接在磁盘上创建 `.jj/status.jj` 文件，并在编辑器中打开它。编辑器会监视文件的改动，所以只要更新磁盘上的文件，用户看到的内容也就更新了。

而且我认为，要实现 Magit 式的体验，所需的#emph[大多数]交互都可以用 LSP 来表达：

- #link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_semanticTokens")[语义词法单元]为 diff 和仪表板提供语法高亮。
- #link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_foldingRange")[折叠范围]为 diff 提供折叠。
- #link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_definition")[转到定义]为 diff 提供“点击改动块就跳转到工作副本”的行为。仪表板也可以用它来生成其他文件。除了最后一个提交，仪表板多半#emph[不]应当显示任何提交的 diff。对提交 `zxf` 使用“转到定义”，才生成 `.jj/zxf.diff` 文件，然后跳转到那里。
- 当然，#link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_codeAction")[Code Action] 可以为任意命令提供界面。例如，如果想改写提交信息，可以在仪表板中把光标放在这个提交上，从 code action 的上下文菜单中选取“reword”。

LSP 给不了的，是 Magit 那套简洁的单字母助记命令。在 Magit 中，状态缓冲区是只读的，所以要改写提交信息，只要把光标放在提交上，按一下 `r`。我认为，要做到#emph[这种]程度的集成，需要与编辑器更紧密地交互，但这应当只是比较薄的一层。

== 更大的图景

不妨在这里作一次鸟瞰。你可以把 VCS 看作存储源代码文件的系统，但那是错觉，现实恰恰相反。VCS 真正做的，是存储一张复杂的图，由通过内容散列值相互链接的对象构成。你用 VCS 来修改这张图。可是，手工修改图很痛苦，所以 VCS 借用你的工作副本，让你能方便地改动图！要查看图中的节点，就把它“签出”到工作副本。要插入新的节点，就把工作副本保存为这个节点。看，人机之间的双向交互，就是这样以可变的文件系统为中介的！

换句话说，Git 和 jj 在宏观层面（编写新的提交）和微观层面（编写提交信息），已经在使用“文件系统就是用户界面”的范式了。只是缺少中间那一层！`git status` 是一个 CLI 工具，但它本可以就只是磁盘上的一个文件！
