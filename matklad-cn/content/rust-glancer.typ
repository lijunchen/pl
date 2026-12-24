#import "../common.typ": *

= Rust Glancer <matklad-rust-glancer>

#note[原文：#link("https://matklad.github.io/2026/08/21/rust-glancer.html")[Rust Glancer]，2026 年 8 月 21 日发布。]

#link("https://rust-glancer.github.io/blog/hello-world/")[Rust Glancer] 是一个可用的 Rust LSP 服务器，使用的内存少两个数量级，酷得令人难以置信。去看看吧！本文最初是 lobste.rs 上的一条评论，但我想，把它发布在更显眼一些的地方更好。不过，不要期待精雕细琢的文字！

一些想法：

#quote(block: true)[
rust-analyzer 使用 rowan 来表示语法树
]

没错，rowan 是垃圾 :P 我当时真正考虑的是

- 增量语法分析，
- 增量的、DOM 修改风格的重构，

而 Rowan 对此相当好。但那是 1% 的用例。99% 的用例是 6666 个依赖中的所有代码，你永远不会去看它们，但至少需要对它们作浅层的分析。即使是以重构为主要目标的增量工具，主要的 AST 结构也应当只是一组数组。也许以后会有一篇真正谈论这个的文章，先看 #link("https://youtu.be/G93oYL1ry70") 作为预告。

#quote(block: true)[
Rust 工作空间确实有大量必须索引的信息：成千上万的函数、结构体、trait，它们之间的关系，函数体及其中的语句，等等。其中每一个都需要分析并记住，而如果想有“查找对这个结构体的所有引用”之类的功能，其实没法作弊。
]

如果我理解得正确，Rust Glancer 想要处理每个函数体。我认为，也许可以用很少的开销使#emph[那]一部分成为惰性的（但不是增量的！）？索引所有的项，但对函数来说，只处理当前打开的文件？这也许能结合两个世界中较好的一些部分。

与 Rust Rover 比较内存使用量会很有意思。除去 IDE 的 GUI 本身，我预计 RR 会更紧凑。

#quote(block: true)[
不过，有些功能不太可能得到支持，例如构建脚本，以及通过调用过程宏来支持过程宏
]

我也许是在事后合理化/记错了，但如果没记错的话，恰恰是在加入过程宏前后，这东西开始感觉不合理地庞大。展开过程宏很慢，因为要运行真正的代码，不能使用普通的 IDE 作弊手段。而且过程宏会生成大量代码。我有一次测量过，rust-analyzer 二进制文件的大小，大约有 30% 归于对 JSON 作语法分析的代码。如果没有人看到代码，它就不会伤害任何人，对吧？

这里一种可能的做法是使用 Sorbet 的技巧：根本不运行元编程，而是用插件接口来“解释”它本来会产生的#emph[效果]。不运行 serde，而只是加一个垫片，注入主体为空的 `imp Serialize for T {}`#display[。]

#quote(block: true)[
我不确定为什么，但在 rust-analyzer 中，我观察到当 agent 编辑代码时，内嵌提示可能会错位
]

rust-analyzer 的核心数据模型在始终观察一致的代码快照方面#emph[非常]讲究，并尽力确保语言客户端与服务器对世界有共享的、严格可串行化的视图。可惜的是，与更早的 Dart Analyzer 协议不同，#link("https://github.com/Microsoft/language-server-protocol/issues/584")[LSP 不允许这样做成#emph[正确的]，只能做到启发式地对]，而前者的数据同步是可靠的。

然而，我们的文件监视的实现很可疑！首先，它有两个后端：可以要求编辑器替我们作监视，也可以使用服务器端的监视。试着改变#link("https://rust-analyzer.github.io/book/configuration.html#files.watcher")[这个选项]，看看是否有帮助？不过，没错，我记得我们的原生监视器的 API 从根本上就有竞争，而我没有做那些凌乱的、平台特有的工作来使它正确。

#divider

但我想写的主要内容，也是我为什么从舒适的 lobste.rs 文本框转移到奢华的 Emacs 缓冲区，是现在的 rust-analyzer 有点像那张只画了一半的马的梗图，只不过只有马头那一半。

IntelliJ 的一个大想法是，它的 PSI API（本质上是带有已解析类型的 AST）其实是接口，有多个提供者。而在典型的使用中，至少有三个后端在起作用：

- 对编辑器中打开的、用户正在积极修改的文件，PSI 由具体语法树来支持。
- 对项目的其余文件，PSI 由所谓的 Stub Tree 来支持，它是磁盘上的紧凑表示，只存储文件的“外部可见”部分（因此没有函数体）。如果用户导航到新的文件，它的 PSI 就透明地从 stub 切换到语法树。
- 对依赖，PSI 往往由 javac 产生的编译后的 .class 文件来支持。如果导航到那里，IDE 就直接替你反编译！超级酷！

#emph[这]就是我认为这类东西应当有的工作方式。对所有那些你还没有看过的 6666 个依赖，rust-analyzer #emph[不应当]使用 salsa。它应当直接使用 rustc 的 .rmeta 文件，只有当用户开始摆弄自己的 #display[`~/.cargo/registry/src`]文件夹时，才透明地切换到 salsa。

它的先决条件是，定义用来访问 Rust 代码的抽象 API。这一直都在计划之中，我们也确实在某个时候开始做了：

#link("https://hackmd.io/ytd82QNiT_Ku2XFr1EAtiQ")

#quote(block: true)[
对 rmeta 透明：某些 crate 的源代码可能不可用，API 应当支持以预编译的 rmeta 文件作为输入。
]

但我想，那项工作从来没有完成。

在我看来，这仍然是这里垂得最低的西瓜：把世界拆分为两部分，一部分是冰山的一角，它是增量的，到处是 Arc 和指针；另一部分大多是只读的，在磁盘上，紧凑、黑暗、潮湿，是供应链攻击的温床。

在我看来，这种 glance analyzer 架构会很棒！
