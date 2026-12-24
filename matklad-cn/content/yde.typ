#import "../common.typ": *

= 为什么用 IDE？ <matklad-yde>

#note[原文：#link("https://matklad.github.io/2020/11/11/yde.html")[Why an IDE?]，2020 年 11 月 11 日发布。]

前一段时间，我在 reddit 上写了一条评论，解释 IDE 的好处。大家不时会引用它，所以我决定把它整理成文章。请享用！

我认为自己对 IDE 的看法相当平衡。我曾是 Emacs 的重度用户（#link("https://github.com/matklad/.emacs.d/tree/475de5db99f8729c57fed7e6fde4cd06f5ccb62f")[旧配置]、#link("https://github.com/matklad/config/blob/d555642a5a9e4e8b0ca0c77f188ffd976f06327c/home/.emacs.d/init.el")[现在的配置]）。我在 JetBrains 做了几年 #link("https://github.com/intellij-rust/intellij-rust")[IntelliJ Rust]。我用过一阵 evil 模式和 vim，也试过 tmux 和 kakoune。现在，我主要用 VS Code 开发 #link("https://github.com/rust-analyzer/rust-analyzer/")[rust-analyzer]：一个基于 LSP 的、独立于编辑器的 Rust IDE 后端。

我会着重谈 IntelliJ 家族的 IDE，因为我相信它们是当今最先进的 IDE。

IntelliJ 的主要特色是对代码的语义理解。IntelliJ 的核心是一个编译器，它对你的代码作语法分析、类型检查以及其他方面的理解。#link("https://martinfowler.com/bliki/PostIntelliJ.html")[PostIntelliJ] 是这方面的经典文章。那篇文章还驳斥了“Smalltalk IDE 是我们有过的最好的 IDE”这种说法。

注意，“语义理解”与把“IDE”解释为#strong[集成]开发环境的传统说法基本无关。我个人不觉得“集成”这部分有多么重要。我在命令行中用 Julia 脚本提交和推送，在 magit 中变基，在浏览器中作代码评审。要说有什么的话，集成方面还有很大的改进空间。对我来说，“#emph[I]DE”中的 #strong[I] 代表“intelligent”，即智能。

请记住这种用语上的差别。我觉得这是误解的常见来源。“Unix 和命令行能做 IDE 能做的一切”，就集成的部分而言是对的，就语义的部分而言则是错的。

Vim 或 Emacs 这样的传统编辑器，对程序设计语言的理解非常近似，大多靠正则表达式。在我看来，这感觉很不对劲。#link("https://stackoverflow.com/a/1732454")[众所周知]，不应当用正则表达式来分析 HTML。然而，每当有人在打开语法高亮的情况下执行 `vim index.html`，发生的恰恰就是这件事。我真心认为，现有的语法高亮器几乎都是错的，我们整个行业应当做得更好。我也明白这个要求很高，但我正在尽力改变这种现状 :-)

不过，这些大多是理论上的担忧。问题是，语义理解在实践中有帮助吗？我相当确定它不是必不可少的，尤其是对较小的代码库。我的#link("https://github.com/matklad/rustraytracer")[第一个有分量的 Rust 程序]就是用 Emacs 写的，完全没问题。rust-analyzer 的大部分是在相当简朴的 IDE 支持下写成的。有许多效率高得离谱的人，他们的态度是“有时我输入 vim，有时我输入 vi，它们足够相似”。基于正则表达式的语法高亮和基于正则表达式的模糊符号搜索（#link("https://github.com/universal-ctags/ctags")[ctags]），能让你走得很远。

不过，我确实相信，对语言的深入理解所带来的功能是有帮助的。这里最有趣的例子是扩大/缩小选区。这个功能让你把当前选区扩大到外面一层的语法构造。这是 PostIntelliJ 的 IDE 所能有的最简单的功能，只需要语法分析器。但在写代码时，它实——在太有用了，完全把 vim 的文本对象甩在后面，尤其是与多光标结合使用的时候。从某种意义上说，这是适用于文本的结构化编辑。

#pic(image("figures/yde-98809232-80e3db00-241d-11eb-883a-5aece9a1dbfc.gif", alt: ""))

如果再加入对语言的更多了解，就会得到“辅助”（assists）系统：在特定上下文中可用的微型重构。例如，如果光标在函数参数列表的逗号上，你可以按 #kbd("alt+enter") > “swap arguments”，声明处以及各个调用处的参数次序就都会改变。（想知道怎样实现 assists，见#link("https://rust-analyzer.github.io/blog/2020/09/28/how-to-make-a-light-bulb.html")[这篇文章]。）

这些善解人意的小功能累积起来，就成了非常好的编辑体验：你大多只需表达意图，由 IDE 来处理代码编辑中乏味的语法方面：

#pic(image("figures/yde-98812121-37e25580-2422-11eb-8541-2c5a32926845.gif", alt: ""))

对较大的项目来说，复杂的重构能节省大量时间。不假思索地自动完成整个项目范围的重命名和签名更改，降低了保持代码整洁的成本。

另一种带来彻底改变的体验是导航。在 IntelliJ 中，你一般不会去“打开文件”。你直接以函数、类型和模块为单位来思考，并用文件结构、转到符号、转到定义/实现/类型等功能导航过去：

#link("https://www.jetbrains.com/help/idea/navigating-through-the-source-code.html")

用 Emacs 时，我非常欣赏它的缓冲区管理功能，因为它使打开想要的文件变得轻而易举。后来换用 IntelliJ 时，我完全不再从“一组打开的文件”这个角度来思考。我禁用了编辑器标签页，也较少使用编辑器分屏了：既然能直接找到东西，就不需要书签。

在我看来，传统编辑器有一个方面，IDE 通常开箱时赶不上，那就是基本的光标移动。用方向键来移动很慢，还会打断心流，因为手需要离开主键区。就连 Emacs 那可怕的 #kbd("C-p")、#kbd("C-n") 也是很大的改进，而 vim 的 #kbd("hjkl") 更进一步。一种修正办法是把每个工具都配置成使用你喜欢的快捷键，但这是打地鼠游戏。我的做法是把 #kbd("CapsLock") 重新映射为一个额外的修饰键，使得 #kbd("ijkl") #emph[就是]方向键。（也有键盘在#link("https://ultimatehackingkeyboard.com")[硬件]上#link("https://ergodox-ez.com")[支持]这一点。）这在所有应用程序中都以同样的方式起作用。用来跳转到任何可见字符的 easy motion / ace jump 功能也很方便，通常可以#link("https://plugins.jetbrains.com/plugin/9803-acejump-lite")[通过]#link("https://marketplace.visualstudio.com/items?itemName=lucax88x.codeacejumper")[插件]获得。

LSP 协议的最新进展有望带来两全其美：有语义感知能力的后端与轻量的编辑器前端是不同的进程，可以任意搭配。这在理论上很好，但在实践中还不如 IntelliJ，主要是因为 IntelliJ 打磨得精致得多。

举个简单的例子，在 IntelliJ 中，对于“按模糊名称转到符号”功能，我可以用下面这些条件来过滤搜索范围：

- 这是我的代码，还是依赖中的代码？
- 这是测试代码，还是生产代码？
- 符号是类型之类的东西，还是方法之类的东西？
- 定义符号的模块的路径。

VS Code 和 LSP 现在根本没有这样的过滤能力，只能用 hack 硬加上去。其他编辑器对 LSP 的支持更是有好有坏。

LSP 确实取得了重大突破：它使人们开始关心 IDE 后端的实现。经验表明，要改造现有的编译器来为 IDE 提供支持，往往是不可能的，或者等同于重写。编译器怎样与编辑器对话，是较小的问题。困难的是一开始就构建出能做 IDE 工作的编译器。一些技术细节见#link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[这篇文章]。从一开始就考虑到这个用例，以后会省下许多力气。

我认为这是一件大事。我猜想，IDE 之所以没有完全主宰工具领域，原因就在于缺少好的 IDE 后端。

如果看看近来相当流行的语言，其中有很大一部分是动态类型的：PHP、JavaScript、Python、Ruby。对动态类型语言来说，IDE 的帮助非常有限：虽然近似和启发式方法能让你走得很远，但仍然需要由人来核实 IDE 的猜测。

还有 C++，但它的模板实际上是动态类型的，有着完全相同的问题（而且基础语言还非常复杂）。奇怪的是，C 看起来是一门相当有可能实现近乎完美的 IDE 的语言。我不知道为什么在 CLion 之前没有出现。

剩下的是 C\# 和 Java。的确，这两门语言是 IDE 的天下。有一种说法是，没有 IDE 就写不了 Java。我认为这把因果方向弄反了：Java 是少数几门不用费多大力气就能实现出色 IDE 的语言之一。Go 就是佐证。根据#link("https://go.dev/blog/survey2019-results#developer-tools")[调查结果]，文本编辑器的流行度正稳步下降，让位于 IDE。

我认为，这是因为 Go 确实有好的 IDE。这之所以可能，是因为这门语言有足够多的静态类型，使 IDE 能带来显著的改进。此外，这门语言非常简单，所以做出像样的 IDE 所需的工作量，比其他语言少得多。如果你面对的是 JavaScript 之类的东西……嗯，你得先构建另一门真正能实现 IDE 的语言（#link("https://www.typescriptlang.org")[TypeScript]），然后才能构建 IDE 本身（#link("https://github.com/microsoft/vscode")[VS Code]）。
