#import "../common.typ": *

= 快速的 Rust 构建 <matklad-fast-rust-builds>

#note[原文：#link("https://matklad.github.io/2021/09/04/fast-rust-builds.html")[Fast Rust Builds]，2021 年 9 月 4 日发布。]

众所周知，Rust 代码编译得很慢。但我有一种强烈的直觉：现有的大多数 Rust 代码，编译速度都比本可达到的慢得多。

举个例子，一篇相当新的#link("https://kerkour.com/blog/rust-development-workflow/")[文章]说：

#quote(block: true)[
而使用 Rust 时，运行一次 CI 流水线需要 #strong[15 到 45 分钟]，取决于你的项目和 CI 服务器的性能。
]

我觉得这说不通。rust-analyzer 的 CI 在 GitHub actions 上只需要 #strong[8] 分钟。它是一个相当庞大而复杂的项目，自身有 20 万行代码，此外还有 100 万行依赖。

的确，Rust 编译得慢，在相当程度上是根本性的。它在#link("https://research.swtch.com/generic")[泛型的两难困境]中选择了“慢的编译器”，其总体哲学是把运行时置于编译时间之上（关于这一点，有一系列极好的文章：#link("https://pingcap.com/blog/rust-compilation-model-calamity")[1]、#link("https://pingcap.com/blog/generics-and-compile-time-in-rust")[2]、#link("https://pingcap.com/blog/rust-huge-compilation-units")[3]、#link("https://pingcap.com/blog/reasons-rust-compiles-slowly")[4]）。但 `rustc` 并不是一个慢的编译器：它实现了工业级编译器中最#link("https://blog.jetbrains.com/kotlin/2020/09/the-dark-secrets-of-fast-compilation-for-kotlin/#:~:text=I%20think%20Rust%20qualifies%20as%20a%20counter%20example%20here]")[先进的增量编译]，利用了基于真正的模块（crate）的编译模型，而且经过了#link("https://blog.mozilla.org/nnethercote/2020/09/08/how-to-speed-up-the-rust-compiler-one-last-time/")[细致入微的优化]。编译得快的 Rust 项目是现实存在的，尽管并不常见。诚然，要做到这一点，需要一些用心和领域知识。

那么，让我们仔细看看，为了把 rust-analyzer 的编译时间保持在合理范围内，我们都做了些什么！

== 为什么要关心构建时间

我想说清楚的一点是，优化项目的构建时间，从某种意义上说是杂务。缩短编译时间给用户带来的#emph[直接]好处很小，它纯粹是偶然复杂性。

话虽如此，编译时间基本上是一切的#strong[乘数]。不管你想交付更多功能、使代码更快、适应需求的变化，还是吸引新的贡献者，构建时间都是其中的一个因素。

它还是一个非线性的因素。单纯等待编译器是较小的问题。大问题是丧失心流状态，或者（更糟的）在代码编译时把心思切换到别的事情上。编译器工作一分钟，浪费的人的时间不止一分钟。

我很难量化这种影响，但我的直觉理解是，一旦项目超过一个人写的几千行，构建时间就变得非常重要！

构建时间最可恶的性质是，它会悄悄地逼近。项目还小的时候，构建时间是可以接受的。随着项目逐步增长，构建时间也开始慢慢增加。如果任其增长，以后要重新控制住它可能会相当困难！

如果项目编译得已经太慢，那么：

- 改进构建时间会很费时，因为每一轮“尝试改动、触发构建、测量改进”都要花很长时间（没错，构建时间是一切的乘数，#emph[包括]构建时间本身！）。
- 不会有轻松的胜利：与运行时性能不同，帕累托法则不起作用！如果写了一千行代码，其中也许只有一百行对性能敏感，但每一行都会增加编译时间！
- 小的胜利在累积起来之前会显得微不足道：省下五秒，对五分钟的构建来说，比对一小时的构建意义大得多。
- 对偶地，小的退步不会有人注意。

这里还有文化方面的因素：如果你加入一个项目，它的 CI 要一个小时，那么一小时的 CI 就是正常的，对吧？

幸好，有一个简单的技巧可以解决构建时间的问题……

== 银弹

你需要关心构建时间，留意它，并在它成为问题#emph[之前]就修正它。构建时间是一个相当容易的优化问题：直接的反馈轻而易举（给构建计时就行），有一批剖析工具，你甚至不必构造有代表性的基准测试。任务是优化特定项目的构建时间，而不是编译器的一般性能。大多数偶然复杂性都有这个好性质：它们往往是定义明确的工程问题，有着为人熟知的解决办法。

编译时间唯一的难处是，在它真的成为问题之前，你并不知道它是问题！所以，你能从本文中得到的最有价值的东西就是：如果你在开发 Rust 项目，今天就花些时间优化它的构建，并试着隔一段时间就重复一次这个练习。

好，软件工程的部分讲完了，终于可以讲一些可以照做的编程建议了！

== bors

我喜欢把 CI 时间当作需要留意的主要指标之一。

部分原因是，CI 时间本身就很重要。虽然开发功能时不受 CI 的限制，但在完成一项工作、开始下一项时，CI 时间直接影响切换上下文有多烦人。手上同时有五个 PR 在等待 CI 完成，效率不会高。更长的 CI 还会造成一种压力，使人#emph[不]把工作拆分为独立的小块。如果改正一个拼写错误需要让 PR 标签页开着半个小时，那还不如在下一个功能分支里顺手改掉，对吧？

但更重要的原因是，CI 给了你一个标准化的基准测试。在本地，你作增量编译，构建时间随所作改动的种类而有很大变化。往往只编译项目的一个子集。由于这种固有的变动，本地构建无法就构建时间给出良好的持续反馈。而标准化的 CI 对每个改动都运行，给出一个时间序列，其中的数字可以直接比较。

为了增强 CI 的这种标准化压力，我建议遵循#link("https://graydon2.dreamwidth.org/1597.html")[不是火箭科学法则]，设一个合并机器人，保证主分支的每个状态都通过 CI。#link("https://bors.tech")[bors] 是我使用的一个具体实现，不过还有其他实现。

虽然这远不是使用 bors 之类东西的最大理由，但它对健康的编译时间有两个好处：

- 它确保每个改动都经过 CI，并造成使 CI 总体保持健康的压力。
- 从在 PR 上留下 `r+` 评论，到收到“PR 已合并”通知，这段时间给了你一个始终开启的反馈回路。不需要专门给构建计时，每个 PR 都是一次构建基准测试。

== CI 缓存

想一想就会明白，好的 CI 缓存策略应当怎样工作是相当显然的。缓存很少变化的东西是合理的，但缓存经常变化的东西毫无用处。也就是说，缓存所有的依赖，但不要缓存项目自己的 crate。

可惜，几乎没有人这样做。#link("https://github.com/actions/cache/blob/main/examples.md#rust---cargo")[典型的例子]会直接缓存整个 `./target` 目录。这是错的：`./target` 非常大，而且其中大部分在 CI 上毫无用处。

不过，要修正这一点并不十分简单：可惜，Cargo 没有让人很容易地弄清 `./target` 的哪些部分是持久的依赖，哪些部分是易变的本地 crate。所以，你需要写#link("https://github.com/rust-analyzer/rust-analyzer/blob/94d9fc2a28ea5d97e3a9293b9dac05bdb00304cc/xtask/src/pre_cache.rs#L30-L53")[一些代码]，在存储缓存之前清理 `./target`。对 GitHub actions 来说，还可以使用 #link("https://github.com/Swatinem/rust-cache")[Swatinem/rust-cache]。

== CI 工作流程

缓存通常是伸手可及的大西瓜，不过还有几样东西可以调整。

把 CI #link("https://github.com/rust-analyzer/rust-analyzer/blob/48f84a7b60bcbd7ec5fa6434d92d9e7a8eb9731b/.github/workflows/ci.yaml#L56-L61")[拆分]为单独的 `cargo test --no-run` 和 `cargo test`。知道 CI 中哪一部分是构建、哪一部分是测试，至关重要。

#link("https://github.com/rust-analyzer/rust-analyzer/blob/25368d24308d6a94ffe8b99f0122bcf5a2175322/.github/workflows/ci.yaml#L11")[禁用]增量编译。CI 构建往往更接近从头构建，因为其中的改动通常比本地“编辑-编译”循环中的大得多。对从头构建来说，增量编译会带来额外的依赖跟踪开销。它还会显著增加 IO 的量和 `./target` 的大小，使缓存的效果变差。

#link("https://github.com/rust-analyzer/rust-analyzer/blob/48f84a7b60bcbd7ec5fa6434d92d9e7a8eb9731b/Cargo.toml#L6-L10")[禁用]调试信息：它使 `./target` 大得多，这同样有损于缓存。取决于你偏好的工作流程，也可以考虑无条件地禁用调试信息，这对本地构建也有一些好处。

说到这里，还可以在 `RUSTFLAGS` 环境变量中#link("https://github.com/rust-analyzer/rust-analyzer/blob/3dae94bf2b3e496adb049da589c7efef272a39b8/.github/workflows/ci.yaml#L15")[加上] `-D warnings`，同时对所有 crate 禁止警告。在代码中写 `#![deny(warnings)]` 是个坏主意：需要在每个 crate 中重复，会不必要地使本地开发更困难，还可能使你的用户在升级编译器时出问题。提高 cargo 的网络重试次数上限可能也是合理的。

== 阅读 lockfile

另一条显而易见的建议是，使用更少、更小的依赖。

这一点有微妙之处：库确实解决了实际问题，对于 crates.io 已经解决的问题，自己另起炉灶是愚蠢的。况且，也不能保证你的方案会更小。

但重要的是，要认识到你的应用程序在解决什么问题，不在解决什么问题。如果你构建的是供成千上万的人使用的命令行实用工具，那绝对需要 #link("http://clap.rs")[clap] 及其全部功能。如果你只是快速写一个在 CI 期间运行的脚本，只有团队自己使用，那么从简陋的命令行解析开始，换取更快的构建，多半没有问题。

这里有一个#emph[极其]有用的练习：阅读 `Cargo.lock`（不是 `Cargo.toml`），对每个依赖，想一想它为应用程序面前的那个人解决了什么实际问题。你常常会发现，有些依赖#emph[在你的情境中]根本没有意义。

举一个能说明问题的例子：rust-analyzer 依赖于 `regex`。这没有意义：我们有 Rust 和 Markdown 的精确的语法分析器和词法分析器，不需要在运行时解释正则表达式。`regex` 还是较重的依赖之一：它是一门小语言的完整实现！存在这个依赖的原因是，我们使用的日志库允许这样写：

```
RUST_LOG=rust_analyzer=非常复杂的过滤表达式
```

其中对过滤表达式的分析是用正则表达式完成的。

对某些应用程序来说，这无疑是非常有用的功能，但对 rust-analyzer 来说，我们不需要它。简单的 `env_logger` 风格的过滤就够了。

一旦发现类似的多余依赖，通常只需调整某处的 `features` 字段，或者向上游提交 PR，使非必需的部分可以配置。

有时，这会是一头更大的牦牛要剃毛 :) 例如，rust-analyzer 可选地使用 `jemalloc` crate，而它的构建脚本会引入 #link("https://docs.rs/fs_extra")[`fs_extra`] 和（怎么偏偏是它！）#link("https://docs.rs/paste")[`paste`]。理想的解决办法，当然是有一个生产级的、稳定的、纯 Rust 的内存分配器。

== 优化之前先剖析

既然已经处理了那些理所当然该做的事，现在就该“量好再裁”了。这里要用的工具是 Cargo 的 `timings` 标志（#link("https://doc.rust-lang.org/nightly/cargo/reference/unstable.html#timings")[文档]）。可惜，我缺乏足够的口才来恰当地表达这个功能的质量和精致程度，所以就让我说一声 ❤️，然后继续我干巴巴的文字。

`cargo build -Z timings` 在构建期间记录剖析数据，然后把它渲染成一个非常清晰、信息密集的 HTML 文件。这是 nightly 功能，所以需要 `+nightly` 开关。这在实践中不成问题，因为只需要隔一段时间手工运行一次。

这是来自 rust-analyzer 的例子：

```console
$ cargo +nightly build -p rust-analyzer --bin rust-analyzer \
  -Z timings --release
```

#pic(image("figures/cargo-timings.png", alt: ""))

你不仅能看到每个 crate 编译了多长时间，还能看到各次编译是怎样调度的，每个 crate 在#emph[什么时候]开始编译，以及它的关键依赖。

== 编译模型：crate

最后这一点很重要：crate 构成依赖关系的有向无环图，而在多核 CPU 上，这个图的形状对编译时间影响很大。

下面这个编译得慢，因为所有的 crate 都需要顺序地编译：

```
A -> B -> C -> D -> E
```

下面这个版本快得多，因为它能带来多得多的并行：

```
   +-  B  -+
  /         \
A  ->  C  ->  E
  \         /
   +-  D  -+
```

并行性与增量性之间也有联系。在宽的图中，改动 `B` 不需要重新编译 `C` 和 `D`。

在抱怨 Rust 的编译时间时，得到的第一条建议就是：“把代码拆分成 crate”。事情#emph[没有那么]容易：如果最后得到的是像第一个那样的图，就没有多大收获。重要的是，要把应用程序的架构设计得像第二幅图：一个通用词汇 crate，若干独立的功能，以及一个把一切联系在一起的叶 crate。crate 最重要的性质是它（传递地）#emph[不]依赖于哪些 crate。

另一个重要的考虑是最终产物（最典型的是二进制文件）的数目。Rust 是静态链接的，所以，如果两个不同的二进制文件使用同一个库，那么每个二进制文件都包含一份单独链接的库副本。如果有 `n` 个二进制文件和 `m` 个库，而每个二进制文件都使用每个库，那么链接期间要做的工作量就是 `m * n`。因此，最好把产物的数目减到最少。一种常见的技术是 #link("https://www.busybox.net/FAQ.html#design")[BusyBox] 风格的瑞士军刀式可执行文件。想法是，把同一个可执行文件硬链接为名字不同的几个文件。程序随后可以查看第零个命令行参数，得知自己是以什么名字调用的，并实际上把它用作子命令名。这里有一个 cargo 特有的陷阱：`./examples` 或 `./tests` 文件夹中的每个文件，默认都会创建一个新的可执行文件。

== 编译模型：宏与流水线

但 Cargo 比这还要聪明！它作流水线式编译：把一个 crate 的编译拆分为元数据阶段和代码生成阶段，元数据阶段一结束，就开始编译依赖于它的 crate。

这与过程宏（以及构建脚本）有着有意思的相互作用。`rustc` 需要运行过程宏，才能算出 crate 的元数据。这意味着过程宏不能作流水线处理，使用过程宏的 crate 要一直阻塞，直到过程宏完全编译成二进制代码。

此外，过程宏需要对 Rust 代码作语法分析，而这是比较复杂的任务。这方面事实上的标准 crate `syn` 要花相当长的时间来编译（不是因为它臃肿，只是因为对 Rust 作语法分析很难）。

这通常意味着，项目在编译期间的 CPU 利用率图上，往往会有一个 `syn` / `serde` 形状的空洞。比较重要的是，只在物有所值的地方使用过程宏，并设法在 `cargo -Z timings` 的图中把各个 crate 挤到 `syn` 之前。

后者可能不好办，因为对过程宏的依赖会悄悄地溜进来。问题在于，它们往往藏在特性标志之后，而这些特性标志可能由下游 crate 启用。考虑这个例子：

你有一个方便的实用类型，例如 `small_string` crate 中的 SSO 字符串。要实现序列化，其实不需要 derive（直接委托给 `String` 就行），所以你加上了对 `serde` 的（可选）依赖：

```toml
[package]
name = "small-string"

[dependencies]
serde = { version = "1" }
```

SSO 字符串是相当有用的抽象，所以整个代码库都在使用它。然后，在某个需要（例如）提供 JSON API 的叶 crate 中，你加上了对带有 `serde` 特性的 `small_string` 的依赖，以及对带有 derive 的 `serde` 本身的依赖：

```toml
[package]
name = "json-api"

[dependencies]
small-string = { version = "1", features = [ "serde" ] }
serde = { version = "1", features = [ "derive" ] }
```

这里的问题是，`json-api` 启用了 `serde` 的 `derive` 特性，这意味着 `small-string` 及其所有的反向依赖，现在都得等待 `syn` 编译！类似地，如果一个 crate 只依赖于 `syn` 的一部分特性，而 crate 图中的其他东西启用了所有特性，那么原来的 crate 也会附带地得到它们！

这未必是世界末日，但它表明，有了特性之后，依赖图可能变得棘手。幸好，`cargo -Z timings` 使人很容易注意到有奇怪的事情发生，即使不一定总能看出#emph[究竟]出了什么问题。

过程宏还有一种直接得多的方式来拖慢编译：如果宏生成了大量代码，编译这些结果就要花一些时间。也就是说，有些宏让你只写一点点源代码，感觉无伤大雅，却会展开成大量的逻辑。最好的例子是序列化：我注意到，把值与 JSON 相互转换，在编译中所占的比重大得惊人。从整个 crate 图的角度来思考会有帮助：你希望把序列化保持在系统的边界，放在叶 crate 中。如果把序列化放在靠近底层的地方，那么所有中间的 crate 都得为它付出构建时间的代价。

话虽如此，这里有一条有意思的旁注：过程宏并不是#emph[天生]就编译得慢。使它们变慢的是，大多数过程宏需要对 Rust 作语法分析，或者生成大量代码。有时，宏可以接受一种不用 `syn` 就能分析的简化语法，并据此产生少量的 Rust 代码。产生有效的 Rust，远没有对它作语法分析那么复杂！

== 编译模型：单态化

既然讲完了 crate 层面的宏问题，现在就该凑近一些，看看代码层面的问题。这里主要要看的是泛型。理解它们怎样编译至关重要；对 Rust 来说，是通过单态化来实现的。考虑一个普普通通的泛型函数：

```rust
fn frobnicate<T: SomeTrait>(x: &T) {
   ...
}
```

Rust 编译这个函数时，其实并不产生机器代码，而是在库中存放函数体的一种抽象表示。真正的编译发生在用特定的类型参数#emph[实例化]这个函数的时候。C++ 的术语在这里给出了正确的直觉：`frobnicate` 是一个“模板”，用具体类型代换参数 `T` 时，它才产生真正的函数。

换句话说，在下面的情形中

```rust
fn frobnicate_both(x: String, y: Widget) {
  frobnicate(&x);
  frobnicate(&y);
}
```

在机器代码层面，会有两份单独的 `frobnicate`，它们处理参数的细节不同，其他方面则完全一样。

听起来很糟，对吧？似乎可以写一个巨大的泛型函数，再写一点点代码，用一批类型来实例化它，从而给编译器造成大量负担。

嗯，我有个坏消息要告诉你：现实要糟糕得多得多。你甚至不需要不同的类型就能造成重复。假设有四个 crate，构成一个菱形：

```
   +- B -+
  /       \
A           D
  \       /
   +- C -+
```

`frobnicate` 定义在 `A` 中，由 `B` 和 `C` 使用：

```rust
// A
pub fn frobnicate<T: SomeTrait>(x: &T) { ... }

// B
pub fn do_b(s: String) { a::frobnicate(&s) }

// C
pub fn do_c(s: String) { a::frobnicate(&s) }

// D
fn main() {
  let hello = "hello".to_owned();
  b::do_b(&hello);
  c::do_c(&hello);
}
```

在这里，我们自始至终只用 `String` 来实例化 `frobincate`，但它会编译两次，因为单态化是#emph[按 crate] 进行的。`B` 和 `C` 是单独编译的，各自都包含 `do_*` 函数的机器代码，所以它们都需要 `frobnicate<String>`。如果禁用优化，rustc 可以与依赖共享模板的实例化，但这对兄弟依赖不起作用。启用优化时，rustc 甚至不与直接依赖共享单态化。

换句话说，Rust 的泛型可能导致编译时间在许多 crate 之间出现意外的平方级增长！

如果你想知道还会不会更糟，答案是会。我#emph[认为]，单态化的实际单位是代码生成单元，所以即使在一个 crate 之内也可能有重复。

== 留意实例化

除了重复，泛型还带来另一个问题：它们把编译时间的责任转嫁给使用者。泛型函数的编译时间成本，大部分由使用这项功能的 crate 承担，而定义它的 crate 只对代码作类型检查，不作任何代码生成。再加上有时完全看不出什么东西在哪里、因为什么而实例化（#link("https://github.com/rust-analyzer/rust-analyzer/issues/10065")[例子]），这使人难以直接看到泛型 API 的开销。

幸好，不需要这样，有工具可用！#link("https://github.com/dtolnay/cargo-llvm-lines")[`cargo llvm-lines`] 会告诉你，在某个特定的 crate 中发生了哪些单态化。

这是来自#link("https://github.com/rust-analyzer/rust-analyzer/issues/10065")[最近一次调查]的例子：

```console
$ cargo llvm-lines --lib --release -p ide_ssr | head -n 12
 Lines          Copies        Function name
  -----          ------        -------------
  533069 (100%)  28309 (100%)  (TOTAL)
   20349 (3.8%)    357 (1.3%)  RawVec<T,A>::current_memory
   18324 (3.4%)    332 (1.2%)  <Weak<T> as Drop>::drop
   14024 (2.6%)    332 (1.2%)  Weak<T>::inner
   11718 (2.2%)    378 (1.3%)  core::ptr::metadata::from_raw_parts_mut
   10710 (2.0%)    357 (1.3%)  <RawVec<T,A> as Drop>::drop
    7984 (1.5%)    332 (1.2%)  <Arc<T> as Drop>::drop
    7968 (1.5%)    332 (1.2%)  Layout::for_value_raw
    6790 (1.3%)     97 (0.3%)  hashbrown::raw::RawTable<T,A>::drop_elements
    6596 (1.2%)     97 (0.3%)  <hashbrown::raw::RawIterRange<T> as Iterator>::next
```

它显示出，对每个泛型函数，生成了多少份副本，以及它们的总大小。大小的测量非常粗略，用的是编码这个函数所需的 llvm ir 行数。一个有用的事实：llvm 没有泛型函数，把函数模板和一组实例化变成一组真正的函数，是 `rustc` 的工作。

== 控制实例化

既然理解了单态化的陷阱，一条经验法则就显而易见了：不要把泛型代码放在 crate 之间的边界上。设计大型系统时，应把它的架构设计成一组部件，其中每个部件做某件具体的事，并有非泛型的接口。

如果为了更好的类型安全和使用体验，确实需要泛型接口，就要确保接口层很薄，并且立即委托给非泛型的实现。值得牢记的经典例子，是 `str::fs` 模块中各种对路径操作的函数：

```rust
pub fn read<P: AsRef<Path>>(path: P) -> io::Result<Vec<u8>> {
  fn inner(path: &Path) -> io::Result<Vec<u8>> {
    let mut file = File::open(path)?;
    let mut bytes = Vec::new();
    file.read_to_end(&mut bytes)?;
    Ok(bytes)
  }
  inner(path.as_ref())
}
```

外层函数是参数化的：用起来很顺手，但要为每个下游 crate 重新编译。不过这不成问题，因为它非常小，而且立即委托给一个在 std 中编译的非泛型函数。

如果你在编写接受路径作参数的函数，要么使用 `&Path`，要么使用 `impl AsRef<Path>` 并委托给非泛型的实现。如果你在乎 API 的使用体验，以至于要使用 impl trait，就应当使用 `inner` 技巧：编译时间与调用函数的语法一样，都是使用体验的重要部分。

第二种常见情形是闭包：默认情况下，应优先使用 `&dyn Fn()` 而不是 `impl Fn()`。与路径类似，基于 `impl` 的漂亮 API 可以是对基于 `dyn` 的实现的薄薄一层包装，由后者来做大部分工作。

沿着这个思路的另一个想法是“热路径用泛型、内联；冷路径用具体类型、不内联”。#link("https://lib.rs/crates/once_cell")[once\_cell] crate 中有这样一个奇特的模式（经过简化，#link("https://github.com/matklad/once_cell/blob/f92720a4cac370c117e9d565aebbae2b8de51852/src/imp_std.rs#L86")[真实的源代码]在这里）：

```rust
struct OnceCell<T> {
  state: AtomicUsize,
  inner: Option<T>,
}

impl<T> OnceCell<T> {
  #[cold]
  fn initialize<F: FnOnce() -> T>(&self, f: F) {
    let mut f = Some(f);
    synchronize_access(self.state, &mut || {
      let f = f.take().unwrap();
      match self.inner {
        None => self.inner = Some(f()),
        Some(_value) => (),
      }
    });
  }
}

fn synchronize_access(state: &AtomicUsize, init: &mut dyn FnMut()) {
  // 一百行棘手的、基于原子操作的同步代码。
}
```

在这里，`initialize` 函数有双重的泛型：首先，`OnceCell` 以所存储的值的类型为参数；其次，`initialize` 接受一个泛型的闭包参数。`initialize` 的职责，是确保（即使有许多线程并发地调用它）至多运行一个 `f`。这项互斥任务其实并不依赖于具体的 `T` 和 `F`，所以实现为非泛型的 `synchronize_access`，以改善编译时间。这里有一点瑕疵：理想情况下，我们想要 `init: dyn FnOnce()` 参数，但这在今天的 Rust 中无法表达。`let mut f = Some(f) / let f = f.take().unwrap()` 是应对这种情形的标准变通办法。

== 结论

我想就是这些了！重申一下主要的想法：

对开发项目的人来说，构建时间是影响总体生产力的重要因素。优化它是一项直截了当的工程任务，工具都是现成的。可能困难的是不让它慢慢地退步。我希望本文能为此提供足够的动力和启发！作为粗略的基准，一个为合理的构建时间作过一定优化的 20 万行 Rust 项目，在 GitHub actions 上的 CI 大约应当花 10 分钟。

讨论见 #link("https://old.reddit.com/r/rust/comments/pid70f/blog_post_fast_rust_builds")[/r/rust]。

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
