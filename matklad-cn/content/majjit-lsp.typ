#import "../common.typ": *

= Majjit LSP <matklad-majjit-lsp>

#note[原文：#link("https://matklad.github.io/2024/12/13/majjit-lsp.html")[Majjit LSP]，2024 年 12 月 13 日发布。]

给初生的 #link("https://github.com/martinvonz/jj")[jj] 生态系统的一个异想天开的建议！

我在浏览 #link("https://neugierig.org/software/blog/2024/12/jujutsu.html")[Martin 的文章]，其中关于 VS Code 的一节触发了这一串思绪。总结一下：VSCode 有一些内建的 git 集成，它们不一定能直接应用于 jj。直接的解决办法当然是给 VSCode 加上对 jj 的一等支持。

但我想要更好的。具体地说，我的问题是，我其实不喜欢 VS Code 的 VCS UI。我使用 #link("https://github.com/kahole")[\@kahole] 为 VSCode 所作的出色的 #link("https://magit.vc")[Magit] 实现，即 #link("https://github.com/kahole/edamagit")[edamagit]。Magit 客观上就是实现 VCS 用户界面的正确方式（稍后会详谈）。

所以，我需要等待有人编写 Magit/jj/VSCode 这个三元组合。更糟糕的是，我其实想在某个时候切换到 Zed，而缺少 Magit 是妨碍我这样做的较大原因之一。但 Zed 目前还没有足够丰富的插件 API 来表达它。

同时，虽然是两个单独的代码库，但从用户的角度看，VSCode 中的 Magit 和 Emacs 中的 Magit 基本上是同一样东西。我们#emph[显然]缺少一个#link("https://www.oilshell.org/blog/2022/02/diagrams.html")[细腰]，它可以让我们只实现一次 Magit。

或者不如说，有一个“勉强够用”的细腰，即 shell/终端组合。#emph[可以]实现一个 magit-tui，它可以在（比如说）Vim 和 #link("https://helix-editor.com")[Helix] 之间重用。但这个特定的细腰很烂。它有拜占庭式的复杂性（见鬼，为什么内核需要直接参与），不可修正的设计 bug（terminfo 数据库，以及必须分别设置终端模拟器和 shell 的颜色主题），还缺少功能（例如窗口管理）。我#emph[认为]这里可以有绝对巨大的改进。关于它，我有#link("https://github.com/matklad/abont")[另外一组笔记]，但那是从原子开始重新发明轮子的那种大工程。

幸好，对目前这个在任何编辑器中为 jj 得到一等 UI 的问题，我认为有一条捷径！可以只实现一次“jj 的 magit”，并让它几乎免费地在任何编辑器中工作，不论是 GUI 还是终端。为了不立即剧透答案，让我先描述一下：

== Magit 是什么

核心的想法是#strong[文本文件就是用户界面]。就是这样！这是 Emacs（和 Acme）的范式，而 Magit 是其中最成功的应用。文本就是界面，这意味着两件事：

- 当需要向用户呈现信息时，以文本格式来呈现。
- 当需要来自用户的#emph[输入]时，它也由文本来驱动。最简单的形式是，用户可以“点击”文本中的特定词。

让我们把它应用于 VCS 的各种 UI 任务。基本的任务当然是告知用户有哪些改动。在这里，可以生成文本 diff，即每一行都标有 `+` 或 `-` 的文件。在此之上，有许多渐进的增强：

- 当然，`+` 行显示为绿色，`-` 行显示为红色。
- 连续的改动组合为改动块，每个改动块都可以单独折叠。
- diff 可以跨越多个文件，而文件构成折叠层次的另一层。递归地折叠整个 diff，就得到改动文件的列表，从中可以向下深入单个文件。

这是界面的#emph[呈现]一侧。接着是交互：

点击 diff 中的任何一行，会打开工作副本中的相应文件。这与分屏视图（终端这个细腰所缺少的功能）配合得很好：右边可以是层次化的 diff，左边是代码。在 diff 文件中移动，会自动移动工作副本的视图。

对于弄懂较大的改动来说，这是非常高效的界面。你以这种层次化的 diff 来打开改动。首先，一切都是折叠的，所以只看到改动文件的列表，它提供了关于这次改动的背景。然后，展开最有意思的改动文件，并开始细看 diff。如果到了某个时候，你意识到需要更多上下文来理解特定的改动块，就点击它，并在屏幕的另一半查看改动行周围的整个函数。

VCS 的其余部分自然地在此之上构建。在改动块和文件之上，加上提交，作为层次的另一层。于是，“一切都折叠”现在就是提交的列表。提交列表的视图提示了一种自然的方式来对操作历史建模。如果想交换两个提交的次序，可以在“提交列表”文本文档中交换两行。

如果想拆分单个提交，可以打开包含#emph[两个] diff 的文本文档。一个是这个提交，另一个最初是空的。点击改动块，就把它从一个 diff 移到另一个。

当然，还可以有“仪表板”文本文档，显示最近提交（jj）或暂存区（git）的 diff、最近提交的列表、“分支”的列表，并带有所有 VCS 操作的“超链接”。

== 所有编辑器的 Magit

最后，是促使我写本文的想法：

#strong[可以把上述所有文件都物化到磁盘上]

也就是说，对仪表板，我们不编写把虚拟文本缓冲区物化的定制编辑器扩展，而是直接在磁盘上创建 `.jj/status.jj` 文件，并在编辑器中打开它。编辑器监视文件的改动，所以可以通过更新磁盘上的缓冲区来更新给用户看的内容。

而且我认为，实现 Magit 式体验所需的#emph[大多数]交互，都可以用 LSP 来表达：

- #link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_semanticTokens")[语义词法单元]给 diff 和仪表板提供语法高亮。
- #link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_foldingRange")[折叠范围]给 diff 提供折叠。
- #link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_definition")[转到定义]给 diff 提供“点击改动块以跳转到工作副本”的行为。仪表板也可以用它来物化其他文件。除了最后一个提交之外，仪表板多半#emph[不]应当显示任何提交的 diff。而是说，在提交 `zxf` 上“转到定义”应当物化 `.jj/zxf.diff` 文件，然后跳转到那里。
- 当然，#link("https://microsoft.github.io/language-server-protocol/specifications/lsp/3.17/specification/#textDocument_codeAction")[Code Action] 可以为任意命令提供界面。例如，如果想改写提交信息，可以在仪表板中把光标放在这个提交上，并从 code action 的上下文菜单中选取“reword”。

从 LSP 中得不到的，是 Magit 那套简洁的单字母助记动作。在 Magit 中，状态缓冲区是只读的，所以改写提交信息，简单到只要把光标放在它上面并输入 `r`。我认为#emph[这种]程度的集成需要与编辑器有更紧密的交互，但这应当是比较薄的一层。

== 更大的图景

在这里作一次鸟瞰是有用的。你可以把 VCS 看作存储源代码文件的系统。但那是错觉，现实恰恰相反。VCS 真正做的，是存储由内容散列值链接起来的对象所构成的复杂的图。你用 VCS 来修改这张图。然而，手工修改图很痛苦，所以 VCS 借助于你的工作副本，把它作为编写图的改动的便捷方式！要查看图中的节点，就把它“签出”到工作副本。要插入新的节点，就把工作副本保存为这个节点。看，双向的人机交互是怎样以可变的文件系统为中介的！

换句话说，Git 和 jj 已经在宏观层面（编写新的提交）和微观层面（编写提交信息）使用“文件系统就是用户界面”的范式了。但缺少中间那一层！`git status` 是 CLI 工具，但它本可以就只是磁盘上的一个文件！
