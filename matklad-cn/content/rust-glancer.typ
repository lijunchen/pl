#import "../common.typ": *

= Rust Glancer <matklad-rust-glancer>

#note[原文：#link("https://matklad.github.io/2026/08/21/rust-glancer.html")[Rust Glancer]，2026 年 8 月 21 日发布。]

#link("https://rust-glancer.github.io/blog/hello-world/")[Rust Glancer] 是一个能用的 Rust LSP 服务器，内存用量只有百分之一，酷得令人难以置信。去看看吧！本文最初是 lobste.rs 上的一条评论，但我想，还是发布在更显眼的地方好些。不过，不要期待精雕细琢的文字！

一些想法：

#quote(block: true)[
rust-analyzer 使用 rowan 来表示语法树
]

没错，rowan 是垃圾 :P 我当时真正考虑的是

- 增量语法分析，
- 增量的重构，像修改 DOM 那样，

而 Rowan 很适合这些。但那只占 1% 的情形。其余 99%，是你的 6666 个依赖中的所有代码，你永远不会去看它们，但至少需要浅浅地分析一下。即使是以重构为主要目标的增量工具，主要的 AST 结构也应当只是一组数组。也许以后我会专门写一篇文章，先看 #link("https://youtu.be/G93oYL1ry70") 作为预告。

#quote(block: true)[
Rust 工作空间确实有大量必须索引的信息：成千上万的函数、结构体、trait，它们之间的关系，函数体及其中的语句，等等。每一样都需要分析并记住，而如果想有“查找对这个结构体的所有引用”之类的功能，其实没法偷工减料。
]

如果我没有理解错，Rust Glancer 想要处理每个函数体。我想，#emph[那]一部分也许可以做成惰性的（但不是增量的！），开销也不大？所有的项都索引，但函数体只处理当前打开的文件？这也许能兼得两边的一些好处。

与 Rust Rover 比比内存用量，应当很有意思。除去 IDE 的 GUI 本身，我猜 RR 会更紧凑。

#quote(block: true)[
不过，有些功能不太可能支持，例如构建脚本，以及通过实际调用来支持过程宏
]

我也许是在事后找理由，也许记错了，但如果没记错，恰恰是在加入过程宏前后，这东西开始让人觉得过分庞大。展开过程宏很慢，因为要运行真正的代码，IDE 平常那些取巧的办法都用不上。而且过程宏会生成大量代码。我有一次测量过，rust-analyzer 的二进制文件，大约有 30% 是对 JSON 作语法分析的代码。如果没有人看到这些代码，它就不会伤害任何人，对吧？

一种可能的做法是借用 Sorbet 的技巧：根本不运行元编程，而是提供插件接口，让插件“说明”它本来会产生什么#emph[效果]。不运行 serde，只是加一个垫片，注入主体为空的 `imp Serialize for T {}`。

#quote(block: true)[
不知道为什么，我在 rust-analyzer 中看到，agent 编辑代码时，内嵌提示可能会错位
]

rust-analyzer 的核心数据模型#emph[非常]讲究，要求看到的代码快照始终是一致的，并尽力确保语言客户端与服务器眼中的世界是同一个，而且严格可串行化。可惜的是，#link("https://github.com/Microsoft/language-server-protocol/issues/584")[LSP 不允许把这件事做得#emph[正确]，只能靠启发式碰对]，不像更早的 Dart Analyzer 协议，后者的数据同步是可靠的。

不过，我们的文件监视做得很粗糙！首先，它有两个后端：可以让编辑器替我们监视，也可以在服务器端监视。试着改一下#link("https://rust-analyzer.github.io/book/configuration.html#files.watcher")[这个选项]，看看有没有帮助？不过，没错，我记得我们自己那个监视器的 API 从根本上就有竞争，而要让它正确，得针对各个平台做许多脏活，我没有做。

#divider

但我最想写的，也是我为什么从舒适的 lobste.rs 文本框搬到奢华的 Emacs 缓冲区，是现在的 rust-analyzer 有点像那张只画了一半的马的梗图，只不过只有马头那一半。

IntelliJ 有一个大想法：它的 PSI API（本质上是解析好类型的 AST）其实是接口，有多个提供者。平常使用时，至少有三个后端在起作用：

- 在编辑器中打开、用户正在修改的文件，PSI 背后是具体语法树。
- 项目的其余文件，PSI 背后是所谓的 Stub Tree，它是磁盘上的紧凑表示，只存储文件中“外部可见”的部分（因此没有函数体）。如果用户跳转到新的文件，它的 PSI 就会从 stub 切换到语法树，用户毫无察觉。
- 依赖的 PSI，背后往往是 javac 编译出来的 .class 文件。如果跳转到那里，IDE 就直接替你反编译！超级酷！

我认为，这类东西就应当#emph[这样]工作。那 6666 个依赖你还没有看过，rust-analyzer #emph[不应当]对它们使用 salsa。它应当直接使用 rustc 的 .rmeta 文件，只有当用户开始摆弄自己的 #display[`~/.cargo/registry/src`]文件夹时，才悄悄地切换到 salsa。

要做到这一点，先得定义一套抽象的 API，用来访问 Rust 代码。这一直都在计划之中，我们也确实动过手：

#link("https://hackmd.io/ytd82QNiT_Ku2XFr1EAtiQ")

#quote(block: true)[
对 rmeta 透明：某些 crate 的源代码可能不可用，API 应当支持以预编译的 rmeta 文件作为输入。
]

但我想，那项工作从来没有完成。

在我看来，这仍然是长得最低、最容易摘到的那个西瓜：把世界拆成两部分，一部分是冰山的一角，它是增量的，到处是 Arc 和指针；另一部分大多是只读的，放在磁盘上，紧凑、黑暗、潮湿，是滋生供应链攻击的温床。

这样一种 glance analyzer 架构，在我看来会很棒！
