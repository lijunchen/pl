#import "../common.typ": *

= 怎样测试 <matklad-how-to-test>

#note[原文：#link("https://matklad.github.io/2021/05/31/how-to-test.html")[How to Test]，2021 年 5 月 31 日发布。]

别的标题： \
~~~~ #emph[单元测试是骗局] \
~~~~ #emph[测试功能，而不是代码] \
~~~~ #emph[数据驱动的集成式测试] \

本文描述我目前的测试方法。刚开始以编程为职业时，我知道怎样写出好的代码，但好的测试在很长时间里对我来说仍是个谜。这并不是因为缺少建议，恰恰相反，关于测试的信息和术语多得很。这座《天朝仁学广览》式的宝库包括 TDD、BDD、单元测试、集成式测试、集成测试、端到端测试、功能测试、非功能测试、黑盒测试、玻璃盒测试……

知道这一切并没有帮我做出更好的软件。真正有帮助的，是亲自尝试不同的测试方法，并观察别人怎样写测试。请记住，我的背景主要是为 IDE 编写#link("https://github.com/intellij-rust/intellij-rust")[编译器]#link("https://github.com/rust-analyzer/rust-analyzer/")[前端]。这是一个相当小众的领域，特别适合测试。编译器是纯粹的、自足的函数。我不知道怎样最好地测试围绕进程间通信构建的现代 HTTP 应用程序。

闲话少说，来看看我学到了什么！

#strong[再说几句闲话（2024-05-21）：]写这篇文章时，我缺少一个关键的术语，无法清晰地描述各种测试。如果你喜欢本文，也许会想读一读#link("https://matklad.github.io/2022/07/04/unit-and-integration-tests.html")[#emph[单元测试与集成测试]]。那篇文章提供了更好的词汇，来谈论本文所描述的现象。

== 测试驱动的设计僵化

这是我在职业生涯早期自作自受的东西，也是我经常观察到的东西。你想重构一些代码，比如给函数添加一个新参数。结果发现，有十几个测试调用这个函数，于是，简单的重构现在还得修正所有的测试。

这个问题有一个简单的、机械的修正办法：引入 `check` 函数，把所测试的 API 封装起来。用一个玩具例子来解释更容易。让我们看看怎样测试二分搜索这样简单的东西，只是为了说明这个技术。

我们从直接测试开始：

```rust
/// 给定*有序的* `haystack`，如果它包含
/// `needle`，就返回 `true`。
fn binary_search(haystack: &[T], needle: &T) -> bool {
    ...
}

#[test]
fn binary_search_empty() {
  let res = binary_search(&[], &0);
  assert_eq!(res, false);
}

#[test]
fn binary_search_singleton() {
  let res = binary_search(&[92], &0);
  assert_eq!(res, false);

  let res = binary_search(&[92], &92);
  assert_eq!(res, true);

  let res = binary_search(&[92], &100);
  assert_eq!(res, false);
}

// 还有十几个类似的测试……
```

过了一段时间，我们意识到，`-> bool` 不是二分搜索的最佳签名。最好让它返回插入点（即为保持有序，应当把元素插入到的下标）。也就是说，我们想把签名改为

```rust
fn binary_search(haystack: &[T], needle: &T) -> Result<usize, usize>;
```

现在，我们不得不修改每个测试，因为这些测试与具体的 API 紧密耦合。

我对这个问题的解决办法，是使测试由数据驱动。我不让每个测试直接与 API 交互，而喜欢定义单个 `check` 函数来调用 API。这个函数接受一对参数：输入和预期结果。对于二分搜索的例子，它是这样的：

```rust
#[track_caller]
fn check(
  input_haystack: &[i32],
  input_needle: i32,
  expected_result: bool,
) {
  let actual_result =
    binary_search(input_haystack, &input_needle);
  assert_eq!(expected_result, actual_result);
}

#[test]
fn binary_search_empty() {
  check(&[], 0, false);
}

#[test]
fn binary_search_singleton() {
  check(&[92], 0, false);
  check(&[92], 92, true);
  check(&[92], 100, false);
}
```

现在，当 `binary_search` 函数的 API 改变时，只需要调整一个地方，即 `check` 函数：

#listing(highlight: "8")[
```rust
#[track_caller]
fn check(
  input_haystack: &[i32],
  input_needle: i32,
  expected_result: bool,
) {
  let actual_result =
    binary_search(input_haystack, &input_needle).is_ok();
  assert_eq!(expected_result, actual_result);
}
```
]

说清楚一点，完成重构之后，仍需要调整测试，把下标也检查一下，但这可以单独进行。现有的测试集并不妨碍改动。

#aside[
#strong[要点：]留意那些妨碍重构的测试。使用 `check` 惯用法，使测试经得起变化。
]

请记住，二分搜索的例子是人为简化的。这里的主要危险在于，它是#link("https://en.wikipedia.org/wiki/Boiling_frog")[温水煮青蛙]式的情形。当项目还小、测试还少时，你不会注意到重构比必要的时间稍长了一点。然后，写了几万行代码之后，你意识到，要作一处简单的改动，得修正一百个测试。

== 测试的阻力

几乎没有人喜欢写测试。我多次注意到，自己修正了一个微不足道的 bug 之后，很容易就跳过测试工作。具体说来，如果写测试比修正本身更费力，测试往往就会丢到一边。因此，

#aside[
#strong[要点：]努力使添加新测试变得轻而易举。
]

回到二分搜索的例子，注意 `check` 函数怎样减少了添加新测试所需的打字量。对测试来说，这是可观的节省，不是因为打字很难，而是因为它降低了真正动手去做的心理门槛。

== 测试功能，而不是代码

过度简化的二分搜索例子还可以进一步引申。如果你在应用程序中把有序数组换成散列映射呢？或者，如果调用它的代码根本不再需要搜索，而是想处理所有的元素呢？

好的代码#link("https://programmingisterrible.com/post/139222674273/how-to-write-disposable-code-in-large-systems")[容易删除]。测试代表着对现有代码的投资，使得删除（或更改）它的代价更高。

解决办法是，为功能编写测试，使它们独立于代码。为此，我喜欢用神经网络测试：

/ 神经网络测试: 如果把整个软件换成不透明的神经网络，这个测试集还能重用吗？

这次举一个现实中的例子：假设你正在编写代码补全引擎中按相关性给候选补全项排序的那一部分。（我现在多半就应该做这件事，而不是写这篇文章 :-) ）

在内部，你有一批计算相关性事实的函数，例如：

- 类型是否直接匹配（`.foo` 具有所需的类型）？
- 类型是否间接匹配（`.foo.bar` 具有正确的类型）？
- 这个补全项在当前模块中使用得有多频繁？

然后，还有最终的排名函数，它接受这些事实，得出总的排名。

在这里，经典的单元测试方法是：为每个相关性函数编写一批孤立的测试，再单独编写一批测试，把一系列相关性事实输入排名函数，并检查最终得分。

这种方法显然通不过神经网络测试。

另一种方法是编写测试，检查在给定的位置返回某个特定的有序条目列表。这个测试集可以用作基于机器学习的实现的交叉验证。

在实践中，我们不太可能（但并非不可能）在这里真的使用机器学习。但极有可能，朴素的独立权重模型并不是故事的结局。到某个时候，会出现必须改变接口的特殊情形。

#aside[
#strong[要点：]废话，测试功能，而不是代码！#link("https://www.tedinski.com/2019/03/19/testing-at-the-boundaries.html")[在边界上测试]。

如果你构建的是库，边界就是公开 API。如果你构建的是应用程序，那么你构建的就不是库，边界就是屏幕前的人所看到的东西。
]

注意，这条建议与对单元测试的一种常见理解直接相悖。我相当有把握，从长远来看，它会带来更好的软件。

== 让测试快起来

有一个关于软件工程的演讲，在我看来十分突出，也是我最喜欢的。它就是 Gary Bernhardt 的 #link("https://www.destroyallsoftware.com/talks/boundaries")[Boundaries]。不过，其中有一点我强烈不赞同：

/ 集成测试是超线性的？: 使用集成测试时，任何新功能都伴随着一点新代码和一个新测试。然而，新代码会拖慢其他所有的测试，所以整个测试集会变慢，因为总时间呈超线性增长。

我不认为所测试的代码越多，测试集就越慢。归并排序的代码行数比冒泡排序多，但它快得多。

抽象地说，没错，更多的代码一般意味着更长的执行时间，但我怀疑这不是测试执行时间的决定因素。实际发生的通常是：

- 输入/输出：哪怕只是从磁盘、网络或另一个进程读取一点点数据，也会使测试显著变慢。
- 异常值：测试时间往往由仅有的几个慢测试主导。
- 过大的输入：给任何软件扔进足够多的数据，都会使它变慢。

集成式测试的问题不在于代码量本身，而在于它们#emph[通常]意味着要作大量 IO。但不必如此。

#aside[
#strong[要点：]在软件的架构上，要让尽可能多的部分保持 #link("https://sans-io.readthedocs.io")[sans io]。让调用者去作输入和输出，让被调用者去作计算。被调用者又大又复杂也没关系。即使它是整个编译器，只要不涉及 IO，测试也又快又容易。
]

尽管如此，有些测试还是会慢。值得早早引入慢测试的概念，安排默认跳过它们，只在 CI 上执行。不需要搞得花哨，在测试开头检查一个环境变量就完全可以了：

```rust
#[test]
fn completion_works_with_real_standard_library() {
  if std::env::var("RUN_SLOW_TESTS").is_err() {
    return;
  }
  ...
}
```

绝对#emph[不要]用条件编译来隐藏慢测试：这是一个显而易见的办法，却会让你的日子更难过（来自 Go 生态系统的#link("https://peter.bourgon.org/blog/2021/04/02/dont-use-build-tags-for-integration-tests.html")[类似观察]）。

要对付异常值，就默认打印每个测试的执行时间。看着数字飞快滚过，会给你即时的反馈和改进的动力。

== 数据驱动的测试

所有这些合在一起，就形成了一种特定的架构与测试风格，我称之为数据驱动的测试。软件的主体是一个纯函数，状态是显式传入的。把 IO 从画面中去掉，就必然要以数据来规定软件的接口。值进，值出。

数据的一个性质是可以序列化和反序列化。这意味着，`check` 风格的测试可以轻松接受任意复杂的输入，其写法可以是结构化的格式（JSON）、特定的纯文本格式，或者嵌入式 DSL（数据对象的构建器风格接口）。

类似地，`check` 的“预期”参数也是数据。它是一个大体上直接显示给用户的结果。

rust-analyzer 的“转到定义”测试，是数据驱动的测试的一个令人信服的例子（#link("https://github.com/rust-analyzer/rust-analyzer/blob/92b9e5ef3c03d51713ff5fa32cd58bdf97701b5e/crates/ide/src/goto_definition.rs#L168-L185")[源代码]）：

#pic(image("figures/goto-definition-test.png", alt: ""))

在这里，`check` 函数只有一个参数，即一个字符串，它既指定输入，又指定预期结果。输入是一个有三个文件的 Rust 项目（`//- /file.rs` 语法标出文件之间的边界）。当前光标位置也是输入的一部分，用 `$0` 语法指定。结果是 `//^^^` 注释，它标出“转到定义”调用的目标。`check` 函数在内存中创建一个 Rust 项目，在 `$0` 所示的位置调用“转到定义”，并检查结果是不是 `^^^` 标出的位置。

注意，这绝对不是单元测试。没有打桩，也没有模拟。这个测试调用了整个编译流水线：虚拟文件系统、语法分析器、宏展开器、名称解析。它运行在我们的增量计算引擎之上，涉及 IDE API 中相当大的一部分。然而，它在调试模式下只需要 4 毫秒（在发布模式下是 500 微秒）。还请注意，它绝对不依赖于任何内部 API：如果把我们这个笨笨的编译器换成足够聪明的神经网络，测试中没有任何东西需要调整。

不过有一个问题：我究竟为什么要用 png 图片来展示一小段代码？只是为了显示，包含 Rust 代码的原始字符串字面量（`r#""#`）也有相应的高亮。这之所以可能，是因为 rust-analyzer 中几乎每个测试都重用同一种输入格式（带有 `//-`、`$0` 和另外几个标记元素）。因此，我们可以投入精力，在这种格式之上构建很酷的东西，随后所有的测试都会受益。

== 期望测试

前面的例子有复杂的数据输入，但数据输出相对简单，只是文件中的一个位置。输出往往也很杂乱，结构复杂（#link("https://buttondown.email/hillelwayne/archive/cross-branch-testing/")[rho 问题]的症状）。更糟的是，有时输出正是经常变化的部分。这常常使人不得不更新大量测试。回到二分搜索的例子，从 `-> bool` 改为 `-> Result<usize, usize>`，就是这种效应的一个例子。

有一种技术，可以使同时更改所有标准输出变得容易，这就是带有期望值的测试。把预期结果作为一小块数据，内联地写在测试中。测试集有一种特殊的运行模式，用来更新这些数据。这时，预期与实际不匹配不会使测试失败，而会使标准值就地更新。也就是说，测试框架会编辑测试自身的代码。

下面是 rust-analyzer 中使用这种工作流程的例子，用来测试代码补全：

#video("https://user-images.githubusercontent.com/1711539/120119633-73b3f100-c1a1-11eb-91be-4c61a23e7060.mp4")

通常，类型的 `Debug` 表示就很适合期望测试，不过也可以做些更有趣的事。Jane Street 的这篇文章就是很好的例子：#link("https://blog.janestreet.com/using-ascii-waveforms-to-test-hardware-designs/")[Using ASCII waveforms to test hardware designs]。

在 Rust 中，有好几个库可以用来做这件事：#link("https://github.com/mitsuhiko/insta")[insta]、#link("https://github.com/aaronabramov/k9")[k9]、#link("https://github.com/rust-analyzer/expect-test")[expect-test]。

== 流式断言

有一类测试库极为流行，那就是流式断言的集合：

```rust
// 内建的断言：
assert!(x > y);

// 流式断言：
assert_that(x).is_greater_than(y);
```

这种风格的好处是错误信息更好。测试框架不只是说“false is not true”，还能打印出 `x` 和 `y` 的值。

我不觉得这有用。使用 `check` 风格的测试时，代码中真正写出的断言非常少。通常，我从不带消息的普通断言开始。对某个函数，第一次调试真正的测试失败时，我会花些时间写出详细的断言消息。在我看来，在这条包含普通断言与手写的、了解上下文的失败解释的曲线上，流式断言不是一个有吸引力的点。一个显著的例外是 pytest 的做法：这个测试框架覆盖了标准的 `assert`，不拘礼节就能给出丰富的 diff。

#aside[
#strong[要点：]以可扩展的方式投资于测试基础设施。编写单个 `check` 函数，配上精心打造的错误信息；为输入定义通用的 fixture 格式；对输出使用期望测试。
]

== 窥视内部

我所描述的这种集成式测试风格，有一个明显的局限：怎样检查#emph[不]属于输出的性质。例如，如果涉及某种缓存，你可能想检查缓存确实命中了，而不只是摆在那里。但按照定义，缓存不是外部客户端能观察到的东西。

解决这个问题的办法是，增加额外的可观察点，使这些额外的数据成为系统输出的一部分。Cargo 的测试集就是一个好例子。它是以集成式的、数据驱动的方式搭建的。每个测试都以一个简洁的 DSL 开头，用来在磁盘上建立文件树。然后，调用完整的 cargo 命令。最后，测试查看命令的输出以及文件系统的最终状态，并断言相关的事实。

针对缓存的测试，还会额外启用详细的内部日志。在这种模式下，Cargo 会打印关于缓存命中与未命中的信息。这些消息随后用在#link("https://github.com/rust-lang/cargo/blob/57b75970e022e8519fe82cc38a7aed4862f67089/tests/testsuite/rustc_info_cache.rs#L68-L70")[断言中]。

一个相近的想法是#link("https://ferrous-systems.com/blog/coverage-marks/")[覆盖标记]（coverage mark）。有时，你想检查某件事#strong[没有]发生。这样的测试往往很脆弱：那件事常常确实没有发生，却是出于错误的原因。可以加上一条旁路，用来说明特定行为背后的理由，并对此也作断言。

== 外部化的测试

数据驱动的测试发展到极致，测试用例的定义就从测试函数中移出，放进外部文件。也就是说，不这样做：

```rust
#[test]
fn test_foo() {
  check("foo", "oof")
}

#[test]
fn test_bar() {
  check("bar", "rab")
}
```

而是有#emph[单个]测试，像这样：

```rust
#[test]
fn test_all() {
  for file in read_dir("./test_data/in") {
    let input = read_to_string(
      &format!("./test_data/in/{}", file),
    );
    let output = read_to_string(
      &format!("./test_data/out/{}", file),
    );
    check(input, output)
  }
}
```

我对这种做法又爱又恨。它至少有两个吸引人的性质。#emph[第一]，它强制采用数据驱动的方法，没法作弊。#emph[第二]，它使测试集更容易重用。用另一门程序设计语言写的另一种实现，可以使用同样的测试。

但它也有一个缺点：没有实实在在的 `#[test]` 属性，与工具的集成就会受损。例如，测试运行结束时，不会自动得到“Y 个测试中通过了 X 个”。没法方便地只调试单个测试，IDE 中也没有那个有用的“运行”图标或快捷键。

在使用外部化的测试用例时，我喜欢留下一个平凡的冒烟测试：

```rust
#[test]
fn smoke() {
  check("", "");
}
```

如果需要调试一个失败的外部测试，我就先把输入粘贴到这个冒烟测试中，这样就重新得到了 IDE 工具的支持。

== 超越基于例子的测试

从文件中读取，并不是为 `check` 函数提供数据输入的最有趣的方式。

下面是另外几种流行的方式：

/ 基于性质的测试: 随机生成输入，并验证输出是合理的。对于二分搜索，检查 `needle` 确实位于插入点两侧的两个元素之间。

/ 完全覆盖: 更好的是，不去生成一些随机输入，而是干脆检查对#emph[所有]输入答案都正确。二分搜索就应当这样测试：生成长度至多为 `7`、元素在 `0..=6` 范围内的每一个有序列表。然后，对每个列表和每个数，检查二分搜索给出的结果与朴素的线性搜索相同。

/ 覆盖制导的模糊测试: 干脆给 check 函数扔进随机字节。随机字节多半没有多大意义，但最好验证一下程序会返回错误，而不是召唤出鼻恶魔。不要完全随机地堆砌字节，而要观察走了哪些分支，并设法造出能覆盖更多分支的字节序列。注意，这个测试对被测系统是多态的。

/ 结构化模糊测试 / 覆盖制导的性质测试: 用随机字节作种子，生成“语法上有效的”输入，然后看着你的软件在最丑恶的边界情形暴露出来时崩溃焚毁。如果你使用 Rust，看看 #link("https://github.com/bytecodealliance/wasm-tools/tree/f632261627a0ea758762e431d8be32740111e33c/crates/wasm-smith")[wasm-smith] 和 #link("https://lib.rs/crates/arbitrary")[arbitrary] crate。

#aside[
#strong[要点：]一旦以数据来表述测试，就不再需要写代码来添加测试了。如果不需要代码，就可以轻松地生成测试用例。
]

== 外部世界

如果不可能隔离 IO，应用程序从根本上就是围绕与外部系统的交互来构建的，那该怎么办？对此，我的建议是干脆接受测试会很慢，并且可能需要额外的努力来避免不稳定。

Cargo 是这方面的完美案例。它存在的理由，就是调度一大群外部进程。来看看这个基本的测试：

```rust
#[test]
fn cargo_compile_simple() {
  let p = project()
    .file("Cargo.toml", &basic_bin_manifest("foo"))
    .file("src/foo.rs", &main_file(r#""i am foo""#, &[]))
    .build();

  p.cargo("build").run();

  assert!(p.bin("foo").is_file());
  p.process(&p.bin("foo")).with_stdout("i am foo\n").run();
}
```

`project()` 部分是一个构建器，它描述系统的状态。#emph[首先]，`.build()` 把指定的文件写入磁盘上的临时目录。#emph[然后]，`p.cargo("build").run()` 执行真正的 `cargo build` 命令。#emph[最后]，对文件系统的最终状态作一批断言。

神经网络测试：由于是通过 IPC 与 `cargo` 进程交互，它完全独立于 Cargo 的内部 API。

让人对 IO 的成本有个数量级上的感觉：Cargo 的测试集大约需要七分钟（`-j 1`），而 rust-analyzer 不到半分钟就能完成。

介于两者之间的情形很有意思，这时作 IO 的部分恰好大到、重要到令人恼火的程度。rust-analyzer 就是这样：虽然几乎所有的代码都是纯的，但有一部分要与特定的编辑器交互。使它特别难缠的是，在 Cargo 的情形下，是 Cargo 去调用外部进程；而在 rust-analyzer 的情形下，IO 由我们无法控制的东西，即编辑器，来调度。这常常导致由特别古怪的环境引起的、难以想象的 bug。

我在这方面没有好的答案，不过下面是我用的一些技巧：

+ 接受在集成中#emph[总会]出问题的事实。即使#emph[你]总能写出完美的代码，从不制造 bug，你的上游集成点有时也会有 bug。
+ 降低集成 bug 的代价：
  - 使用发布列车；
  - 使补丁发布的过程不算例外，而且容易；
  - 准备一份发布前的手工质检清单。
+ 把难以测试的部分拆成单独的项目。这样，就可以为集成部分编写慢的、并非 100% 可靠的测试，同时使核心测试集保持快速可靠。

#aside[
#strong[要点：]如果无法避免 IO，就拥抱它。即使数据驱动的测试集很慢，它也能让你对功能的正常工作抱有很大信心，而又不妨碍重构。
]

== 并发世界

考虑下面的 API：

```rust
fn do_stuff_in_background(p: Param) {
  std::thread::spawn(move || {
    // 做一些事
  })
}
```

这个 API 从根本上就是不可测试的。你能看出为什么吗？它启动一个并发计算，但不允许等待这个计算完成。所以，任何调用 `do_stuff_in_background` 的测试，都没法检查那些事是否做完了。更糟的是，就连不调用这个函数的测试也可能开始失败：它们现在可能受到其他测试的干扰。并发计算可能比最初启动它的测试活得更久。

我所见的几乎每个并发应用程序都受这个问题困扰。一个常见的症状是在测试中加入超时和睡眠，以提高事情做完的概率。这样的超时是测试集变慢的另一个常见原因。

使这个问题真正阴险的是，没有变通办法。因果联系一旦断裂，就不可能由上面的层重新锻造出来。

解决办法很简单：不要这样做。

#aside[
#strong[要点：]拿上一杯（大杯）咖啡，去读 #link("https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/")[Go statement considered harmful]。我会等你读完，再继续本文。
]

== 分层

我在复杂项目中见到的另一个常见问题是，漂亮的分层架构在测试中却“颠倒”了。

假设你有某种很棒的东西，如 `L1 <- L2 <- L3 <- L4`。要测试 `L1`，阻力最小的路往往是编写调用 `L4` 的测试。你甚至可能以为，这就是我所提倡的安排。不完全是。

`L1 <- L2 <- L3 <- L4 <- 测试` 的问题在于，开发 `L1` 会变慢，在编译型语言中尤其如此。如果对 `L1` 作了改动，那么在运行测试之前，需要重新编译整条反向依赖链。我“最喜欢”的例子是 `rustc`：我在开发词法分析器（`T1`）时，花了大量时间等待编译器的其余部分重新构建，只为检查我的小小改动。

这里正确的安排，是为每一层编写集成式测试：

```
L1 <- 测试
L1 <- L2 <- 测试
L1 <- L2 <- L3 <- 测试
L1 <- L2 <- L3 <- L4 <- 测试
```

注意，测试 `L4` 会涉及测试 `L1`、`L2` 和 `L3`。这不成问题。由于有分层，只有 `L4` 需要#emph[重新编译]。其他各层对#emph[运行]时间没有实质性的影响。别忘了，扼杀性能的是 IO（以及基于睡眠的同步），而不仅仅是代码量。

== 测试一切

简而言之，`#[test]` 就是一段接入构建系统、可以自动执行的代码。好好利用这一点，把尽可能多的东西移到测试中，从而简化自动化。

下面是 `rust-analyzer` 中的一些东西，它们都只是测试：

- 代码格式化（最常见的一项：不需要在 CI 中另写一堆 YAML，可以在测试中调用格式化工具）。
- 检查历史中不含合并提交，并教给新贡献者 git 生存技能。
- 从整个代码库中特定格式的文档注释收集出用户手册。
- 检查代码库确实有相当完善的文档。
- 确保各依赖的许可证相互兼容。
- 确保高层操作对输入的大小是线性的。对 1、2、4、8、16 KB 的合成文件作语法高亮，运行线性回归，检查结果看起来像直线而不是抛物线。

== 使用 Bors

本文已经提到过几个有助于测试的心理技巧：降低添加新测试的固定成本，以及绘制或打印测试时间。同类技巧中最好的，是软件工程的#link("https://graydon2.dreamwidth.org/1597.html")[“不是火箭科学”]法则。

想法是设一个机器人，它在推进主分支的状态之前，检查#strong[合并提交]能否通过所有测试。

除了使主分支常青之外，这样的机器人还带来压力，使测试集保持快速而稳定。这又是温水煮青蛙，需要时刻留意。只要有一个不稳定的测试，就很容易注意不到第二个何时加了进来。

#aside[
#strong[要点：]使用 #link("https://bors.tech")，它是“不是火箭科学”法则的一个实实在在的实现。
]

== 回顾

这是一篇长文。让我们回顾一下其中的一些要点：

+ 关于测试的信息很多，但并不总是有帮助。至少，对我没有帮助。
+ 测试集的核心特征是，它使更改被测软件变得多容易。
+ 为此，一个好策略是着重测试应用程序的功能，而不是测试用来实现这些功能的代码。
+ 好的测试集能通过神经网络测试：即使把整个应用程序换成一个只管给出正确答案的机器学习模型，它仍然有用。
+ 推论：好的测试对小处的设计没有帮助。好的测试不会告诉你函数的最佳签名是什么。
+ 测试时间值得优化。测试对 IO 和 IPC 敏感。测试对被测代码的数量相对不敏感。
+ 有一些有用的技术没有得到充分利用：期望测试、覆盖标记、外部化的测试。
+ 有一些不那么有用的技术在讨论中占了过多篇幅：流式断言、模拟、BDD。
+ 要运用上述许多技术，关键是以数据来思考，而不是以接口或对象来思考。
+ 推论：好的测试对大处的设计有帮助。它们有助于使应用程序所围绕的数据模型变得明晰。

== 链接

+ #link("https://www.destroyallsoftware.com/talks/boundaries")
+ #link("https://www.tedinski.com/2019/03/19/testing-at-the-boundaries.html")
+ #link("https://programmingisterrible.com/post/139222674273/how-to-write-disposable-code-in-large-systems")
+ #link("https://sans-io.readthedocs.io")
+ #link("https://peter.bourgon.org/blog/2021/04/02/dont-use-build-tags-for-integration-tests.html")
+ #link("https://buttondown.email/hillelwayne/archive/cross-branch-testing/")
+ #link("https://blog.janestreet.com/testing-with-expectations/")
+ #link("https://blog.janestreet.com/using-ascii-waveforms-to-test-hardware-designs/")
+ #link("https://ferrous-systems.com/blog/coverage-marks/")
+ #link("https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/")
+ #link("https://graydon2.dreamwidth.org/1597.html")
+ #link("https://bors.tech")
+ #link("https://fsharpforfunandprofit.com/posts/property-based-testing/")
+ #link("https://fsharpforfunandprofit.com/posts/property-based-testing-1/")
+ #link("https://fsharpforfunandprofit.com/posts/property-based-testing-2/")
+ #link("https://www.sqlite.org/testing.html")

有点好笑的是，写完本文之后，我得知 Tim Bray 有一篇极好的文章，论证的是相反的观点：

#link("https://www.tbray.org/ongoing/When/202x/2021/05/15/Testing-in-2021")

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
