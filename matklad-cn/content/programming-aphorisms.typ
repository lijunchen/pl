#import "../common.typ": *

= 编程格言 <matklad-programming-aphorisms>

#note[原文：#link("https://matklad.github.io/2026/02/11/programming-aphorisms.html")[Programming Aphorisms]，2026 年 2 月 11 日发布。]

这是一篇关于编程的“元”文章：我要审视自己编码时的思维过程，试着弄清什么是编程“知识”。原来，其中相当大的一部分，就是把新问题归结为一套已知的技巧。本文只是描述我个人的情况，不是给你开的处方。

事情从 Ziggit 上的一个问题说起。背景是，Zig 正在取消随处可用的 IO 能力。目前，在任何地方都可以通过 #display[`std.process.getEnvVarOwned`]来访问程序的环境。到了下一个 Zig 版本，就得把 #display[`std.process.Environ.Map`]从 main 一路传到每个需要访问环境的例程。提问的用户有一个 `readHistory` 函数，过去是在环境中查找历史文件的路径，现在想知道，在新的 Zig 中怎样设计最好。现有的几个选项是：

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

从“元”的角度看，让我着迷的是，这个答案对我来说既是脱口而出的（我不必思考），又明显可以分解为以前积累的许多小知识点。下面来拆解一下我做了什么，思考时用了哪些语言“标签”，以及我是在哪里学到的：

#emph[第一]，我“提升了抽象层次”，也就是给#emph[它]一个名字和一个类型（`HistoryOptions`）。这个变换是我自己悟出来并命名的，这样的情形不多。命名对我的思考和交流很重要。“让我们提升抽象层次”是我在代码评审中常用的评论。

#emph[第二]，我避免了“中间层错误”，也就是确保选项的每个方面都可以由用户配置。在 Zig 中这很容易，因为所有字段都是公开的。我是从 #link("https://joshtriplett.org")[Josh Triplett] 的一条 GitHub 评论中得知#link("https://lwn.net/Articles/336262/")[中间层错误]的。

#emph[第三]，我提供了一条“捷径”，即 #display[`from_environment`]这个跨越抽象层的便利函数。“捷径”这条格言，我是从 #link("https://spookylukey.github.io/django-views-the-right-way/detail-view.html#discussion-layering-violations-shortcuts-vs-mixins")[《Django Views —— The Right Way》]中学到的。有一点与本文密切相关：我读那篇文章时，已经有十年没有碰过 Django 了。就其具体内容来说，它对我没有用处。但在“元”的层面，它巩固了我的好几个编程技巧，并给它们#emph[命了名]。它的回响见 #link("https://rust-analyzer.github.io/blog/2020/09/28/how-to-make-a-light-bulb.html")[《How to Make a 💡?》]。

#emph[第四]，我本能地把 `alloc` 改名为“gpa”（与“arena”相对），这种命名是我在 Zig 编译器中看到的。

#emph[第五]，我把配置参数命名为“options”，而不是 `config`、`props` 或 `params`，这是我在 TigerBeetle 学到的。

#emph[第六]，我确保签名遵循“按位置的依赖注入”方案。有些参数是依赖，也就是类型独一无二的资源，它们按位置注入（并有固定的名字，如 `io` 或 `gpa`）。另一些参数#emph[直接]改变函数的行为（而不是影响它间接调用的函数），它们放在 `Options` 结构体中，按名字传递。

要说明的是，我并不是断言自己的代码片段就是正确的做法！我不知道，因为我不了解完整的背景。我只是说，如果要我#emph[真的]去解决这个问题，我会以上面的片段为起点，再逐步改进。

请注意，我也没有解释#emph[为什么]要做这六件事，只是给出名字，并指出出处。真要解释#emph[为什么]，每一件都得单独写一篇博客文章。

而我认为，我的思维过程，关键就在这里：我有一袋技巧，每个技巧都有名字。在我的头脑中，名字既指向技巧本身（要输入的代码），又指向用它的理由（在什么情形下，它是个好技巧）。

而且这些技巧我真的时时刻刻都在用！只是顺手回答一条论坛上的问题，就用上了一大把！我的许多知识，都像一本编程格言集。

#divider

元之又元：这么多技巧，我是怎么学来的？我如饥似渴地阅读，不管是什么提交、什么 issue，看到兔子洞就兴冲冲地往里跳，在维基上一页一页地逛下去。这里的关键本领是，见到格言时能认出来。对我来说，读 Ziggit 就是日常搜集技巧的一部分。学到技巧之后，我就记住它，而“记住”是指，在恰当的时刻能主动想起来。靠着这种联想，技巧就可以在不同的领域之间“水平基因转移”，比如从 Django 偷来捷径，从内核偷来中间层错误。你注意到了吗，把“水平基因转移”用到软件工程的默会知识上，这本身就是水平基因转移？进入新的领域时，我会主动寻找自己还缺哪些技巧。我接触 Zig 的时间不算长，但上面这些技巧，不是 Zig 原生的，也至少适应了 Zig。偶尔，我也会“发明”自己的技巧。例如，“按位置的依赖注入”是我去年才说出来的。这并不意味着我以前没有这样做过，只是在头脑中，没有把它单独标记出来，当作可以有意去做的事。那时我已经有了想法，现在又有了格言。
