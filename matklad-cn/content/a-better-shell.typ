#import "../common.typ": *

= 更好的 shell <matklad-a-better-shell>

#note[原文：#link("https://matklad.github.io/2019/11/16/a-better-shell.html")[A Better Shell]，2019 年 11 月 16 日发布。]

我想要一个更好的 shell。

有一些令人振奋的项目在改进 shell 的数据处理能力，如 #link("https://github.com/nushell/nushell")[nushell]。不过，我个人很少用到 shell 的这种能力：我输入的命令有 90% 比 `some cmd | rg pattern` 还简单。

我主要把 shell 当作#emph[使用]系统的手段，而我觉得欠缺的正是这方面的交互能力。所以，我想要的东西，精神上更接近 #link("https://github.com/withoutboats/notty")[notty]。

== 我需要什么

我输入最多的命令是 `cd`、`exa`、`rm`、`git ...`、`cargo ...`。我还会输入 `mg`，它启动带 Magit 的图形界面版 Emacs：

#pic(image("figures/magit.png", alt: ""))

这些工具让我很高效。纯键盘输入很快，而且“可组合”（可以按 #kbd("up") 查看先前的命令，可以复制粘贴路径，等等）。由彩色字符格构成的界面非常清楚，也很好预测，一眼就能扫完。

#aside[
花点时间欣赏一下 Magit 的界面：它既比命令行标志#emph[更快]（不必输入空格和连字符），又#strong[易于发现]得多。正是 Magit 让我知道了 `--force-with-lease`。
]

然而，用户体验上有一些严重的欠缺：

- #kbd("ctrl+c") 的作用和其他所有应用程序里的都不一样。

- 我启动的是图形界面版的 Emacs：终端版改变了一些按键绑定，让我弄不清楚。例如，Emacs 里有分屏，终端里也有分屏，我总是搞混该用哪个快捷键。

- 程序输出的颜色靠转义码来表示，这种东西既难看，又不够灵活。当我的 Rust 程序 panic，并打印说在 `my_crate::foo::bar` 函数中失败时，我希望这是一个指向该函数源代码的超链接。我希望在终端里能用 `cat` 查看图像和 PDF（当然还有 html）。

- 作了一批改动之后，我的工作流程是：

  + 输入 `cargo test` 启动测试
  + 按 #kbd("ctrl+shift+Enter") 把终端分屏
  + 在分出来的一屏中输入 `git status` 或 `mg`，在测试的同时开始准备提交

最后一步简直疯了！

你看，`cargo test` 由我的 shell（fish）运行；分屏由终端模拟器（kitty）处理，它启动一个全新的 fish 实例，并设法保留工作目录。

作为用户，我不在乎终端、终端模拟器与 shell 之间的这种划分。我想做的是启动一个程序，然后直接输入命令。为什么 `cargo test` 要阻塞我的输入？为什么我不能依次输入 `cargo test`、#kbd("Enter")、`exa -l`、#kbd("Enter")，然后由这个程序自动创建分屏？

```console
$ cargo test
...
大量输出正在滚动
...

# -- 分屏（`cargo test` 结束后自动合并） -- #

$ ls
foo.txt
bar.rs

$ git ...
```

此外，`magit` 虽然很棒，但我希望#strong[所有]实用工具都能有这样的界面可选。比如，给 #link("https://xkcd.com/1168/")[`tar`] 也来一个？还有，当我输入 `cargo test --package` 时，我真的很希望它能补全当前目录下有哪些包。

== 新的 shell

我真正想要的，是一个#strong[可扩展的应用容器]，类似于 Emacs 或 Eclipse，但专注于 shell 的用途。它可以是这样的：

- 一个图形界面应用程序（用原始的 OpenGL 绘制，不使用操作系统的原生控件）。
- 一个用于文本界面的 UI 框架，以 magit 为样板。#kbd("ctrl+c")、#kbd("ctrl+v") 等按键应当像人们期望的那样工作。
- 平铺式的窗格管理，同样像 Emacs 中那样（而且 golden-ratio 应当是默认的）。
- 某种“进程小件”（process-let）的概念，它可以占据一个窗格。
- 一个#strong[始终]可用的提示符，它能聪明地启动新的进程小件（不阻塞，必要时自动分屏）。
- 一套让进程小件与文本界面交互的 API。
- 一个用于进程内小件的插件系统（显然，插件应当用 WASM 实现）。
- 一个插件市场（版本、依赖、lockfile、向后兼容性）。
- 一个用于进程外小件的插件系统（基于 stdio 的 JSON？）。
- 一层向后兼容的包装，把普通的 Unix 实用工具当作进程小件。

== Emacs？

我想描述的不就是 Emacs 吗？嗯，算是吧。Emacs 肯定属于同一类“应用容器”，但在我看来，它有一些严重的问题：

- Emacs Lisp 远不是编写扩展的最佳语言。
- 插件生态其实并不可靠。
- 它没有定义进程外插件的 API（例如给输出加超链接之类）。
- 对异步的支持介于没有和别扭之间。
- 它的重心是文本编辑。
- 它的默认设置不太好（这方面很值得向 fish shell 学习）。
- #kbd("ctrl+c")、#kbd("ctrl+v") 默认不起作用，#kbd("M-x") 实际上没法重新映射。

== 收尾：几点零散的想法

这篇文章里有史上最棒的插件示意图：

#link("https://www.tedinski.com/2018/01/30/the-one-ring-problem-abstraction-and-power.html")

这个演讲也表达了类似的感受：

#link("https://www.destroyallsoftware.com/talks/a-whole-new-world")

如果你在做这样的东西，请算我一个！

== 补记（2020-03-27）

今天又有一则“终端真是一团糟”的故事。我想给终端添加一个“关掉另一个分屏”的快捷键，绑定到 #kbd("ctrl+k, 1")。实现起来很容易，因为 kitty 有很好的插件 API。接着我意识到，需要把 `kill_line` 从 #kbd("ctrl+k") 重新映射到 #kbd("ctrl+shift+k")，免得与 #kbd("ctrl+k, 1") 组合键冲突。我过了好一会儿才明白，在 kitty 中搜索 `kill_line` 是白费力气：编辑是由 shell 处理的。好吧，看来只要在 fish 里用 `bind \cK kill_line` 重新映射就行了；然而不行，由于终端某种隐晦的限制，#kbd("ctrl") 快捷键不能与 #kbd("Shift") 一起用。那就再回到 kitty，添加一个 #kbd("ctrl+shift+k") 快捷键，让它向 fish 发送 `^k`！#link("https://github.com/matklad/config/commit/fa1bbcb1813242a571f3aba44f7d986db45ef7cc")[一个小时就这样浪费了]。
