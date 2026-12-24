#import "../common.typ": *

= 编程格言 <matklad-programming-aphorisms>

#note[原文：#link("https://matklad.github.io/2026/02/11/programming-aphorisms.html")[Programming Aphorisms]，2026 年 2 月 11 日发布。]

这是一篇关于编程的“元”文章：审视自己编码时的思维过程，并试图确定什么是编程“知识”。原来，其中相当大的一部分，就是把新问题归约为一套已知技巧的词汇。这是个人的、描述性的文章，不是给你开的处方。

它从 Ziggit 上的一个问题开始。背景是，Zig 正在移除环境式的 IO 能力。目前，可以在任何地方通过 #display[`std.process.getEnvVarOwned`]来访问程序的环境。在下一个 Zig 版本中，就得把 #display[`std.process.Environ.Map`]从 main 一路贯穿到每个需要访问环境的例程。提问的用户有一个 `readHistory` 函数，它过去在环境中查找历史文件的路径，而这位用户想知道，在新的 Zig 中怎样最好地对它建模。摆在桌面上的选项有：

```zig
pub fn readHistory(
    io: std.Io,
    alloc: Allocator,
    file: std.Io.File,
) ReadHistoryError!void;

pub fn readHistory(
    io: std.Io,
    alloc: Allocator,
    maybe_environ_map: ?*std.process.Environ.Map,
) ReadHistoryError!void;

pub fn readHistory(
    io: std.Io,
    alloc: Allocator,
    maybe_absolute_path: ?[]const u8,
    maybe_environ_map: ?*std.process.Environ.Map,
) ReadHistoryError!void;
```

我的起点则会是这样的：

```zig
pub const HistoryOptions = struct {
    file: []const u8,

    pub fn from_environment(
        environment: *const std.process.Environ.Map,
    ) HistoryOptions;
};

pub fn readHistory(
    io: std.Io,
    gpa: Allocator,
    options: HistoryOptions,
) ReadHistoryError!void;
```

从“元”的角度看，我觉得迷人的是，对我来说，这既是即刻的（我不必思考），又明显可以分解为以前积累的多个小知识点。下面是对我在这里所做的事的解构，包括我用来思考自己所做的事的语言“标签”，以及我在哪里学会这样做的：

#emph[第一]，我“提升了抽象层次”，方法是给#emph[它]一个名字和一个类型（`HistoryOptions`）。这是少有的由我自己学会并命名的变换。命名对我的思考和交流过程很重要。“让我们提升抽象层次”是我在代码评审中的常用评论。

#emph[第二]，我避免了“中间层错误”，方法是确保选项的每个方面都可以由用户配置。在 Zig 中很容易做到，因为所有字段都是公开的。我是从 #link("https://joshtriplett.org")[Josh Triplett] 的一条 GitHub 评论中得知#link("https://lwn.net/Articles/336262/")[中间层错误]的。

#emph[第三]，我提供了“捷径”，即 #display[`from_environment`]这个跨越抽象层的便利函数。我是从 #link("https://spookylukey.github.io/django-views-the-right-way/detail-view.html#discussion-layering-violations-shortcuts-vs-mixins")[《Django Views —— The Right Way》]中学到“捷径”这条格言的。与本文密切相关的是，我读那篇文章时，距离上一次接触 Django 已经有十年了。在对象层面，它对我没有用处。在“元”的层面，阅读它巩固了好几个编程技巧，并给它们#emph[命了名]。其回响见 #link("https://rust-analyzer.github.io/blog/2020/09/28/how-to-make-a-light-bulb.html")[《How to Make a 💡?》]。

#emph[第四]，我本能地把 `alloc` 改名为“gpa”（与“arena”相对），这种命名是我在 Zig 编译器中注意到的。

#emph[第五]，我把配置参数命名为“options”，而不是 `config`、`props` 或 `params`，这种命名方案是我在 TigerBeetle 学到的。

#emph[第六]，我确保签名遵循“按位置的依赖注入”方案。作为依赖的参数，即具有独一无二的类型的资源，按位置来注入（并有规范的名字，如 `io` 或 `gpa`）。#emph[直接]改变函数行为的参数（与影响传递的被调用者的参数相对），则在 `Options` 结构体中按名字来传递。

具体地说，我不是在断言自己的代码片段就是正确的做法！我不知道，因为我不了解完整的背景。而是说，如果我#emph[真的]在解决这个问题，上面的片段会是我进一步迭代的初始起点。

请注意，我也没有解释#emph[为什么]要做上面这六件事，只是给出它们的名字，并指出出处。要真正地解释#emph[为什么]，每一件都需要单独写一篇博客文章。

而我认为，这就是我的思维过程的关键性质：我有一袋技巧，而这些技巧都有名字。在我的头脑中，这个标签既指向实际的技巧（要输入的代码），又指向它的理由（在什么情境下，它会是好技巧）。

而且我真的一直都在使用这些技巧！只是顺手回答一条论坛评论，就让我抓起了一把！我的许多知识，其结构就像一本编码格言集。

#divider

元之又元：我怎么会获得了所有这些技巧？我如饥似渴地阅读，随机的提交、issue，热情地跳进兔子洞，并踏上维基之旅。这里的关键技能是，见到格言时能认出它来。对我来说，阅读 Ziggit 是获取技巧的例行活动的一部分。学到技巧之后，我就记住它，其中“记住”是指在恰当的时刻主动回想的行为。这种回想驱动了跨领域的“水平基因转移”，从 Django 偷来捷径，从内核偷来中间层错误。你注意到了吗，把“水平基因转移”应用于软件工程默会知识的领域，这本身就是水平基因转移？进入新的领域时，我会主动寻找缺失的技巧。我接触 Zig 的时间相对较短，但上面所有的技巧都是 Zig 原生的，或者至少是适应了 Zig 的。偶尔，我也会“发明”自己的技巧。例如，“按位置的依赖注入”是我去年才用言语表达出来的。这并不意味着我以前没有那样做过，只是在头脑中，没有把这种活动标记为可以有意去做的单独的事。我那时有了想法，现在还有了格言。
