#import "../common.typ": *

= 维护测试的一个技巧 <matklad-a-trick-for-test-maintenance>

#note[原文：#link("https://matklad.github.io/2018/06/18/a-trick-for-test-maintenance.html")[A Trick For Test Maintenance]，2018 年 6 月 18 日发布。]

本文讲的是一种有意思的测试技术，按说它应该广为人知，我却没见任何地方提起过。我连一个像样的名字都叫不出来，它算是我在别人的代码里半是偶遇、半是琢磨出来的。如果你知道它叫什么，请留言告诉我！

#aside[
#link("https://github.com/matklad/cov-mark")[cov-mark] crate 实现了这个想法，目前仍在维护，并已用于生产。
]

== 很久以前……

我在读 Dart analysis server 的源代码时，偶然看到了#link("https://github.com/dart-lang/sdk/blob/f6d2c2378a00160ca1b79f8f7bd45df97b1275e4/pkg/analysis_server/lib/src/services/correction/assist_internal.dart#L1063")[这一行]。刹那间我犹如五雷轰顶。好吧，并不真是那样，不过你懂我的意思。

这一行做了什么？我其实不知道，但有个猜测。我的解释在后面（好让你也有机会自己发现这个技巧！），大意是，这一行对提高测试的可维护性大有帮助。

== 两件乏味的事

程序员喜欢热火朝天地开发新特性，不那么喜欢的有两件事：维护现有代码，以及编写测试。而正如一个古老的俄罗斯笑话所说，维护测试最糟糕。下面是与本文有关的几个痛点：

#strong[反面测试。] 你想检查某件事#emph[不会]发生。这种测试不好写，因为它可能是由于某个无关紧要的原因碰巧通过，而不是因为你想要的那个原因。经验法则是，把测试所覆盖的那个条件注释掉，验证测试确实会失败。这条经验法则的问题在于，它只在某个时间点上有效。随着代码的演变，测试说不定哪天就开始因为无关紧要的原因而通过了。

#strong[重复的测试。] 测试集通常只增不减，无限膨胀。这几乎不可避免地导致：不同的测试检验的其实是同一个特性，或者一个测试是另一个的超集。

#strong[分叉的测试集。] 与上一点有些相似，有时会出现这样的局面：同一个组件在代码库的不同地方有两套单独的测试集。我很想说，这是因为两个开发者各自独立地写测试；但实践表明，我和一个月后的我就足以造成这种混乱了 :)

#strong[测试的可发现性。] 这是新贡献者通常会遇到的问题。找到该在哪段代码修 bug，往往比找到相应的测试要容易。

背后的问题是，下面两个问题不容易回答：

- 给定一行代码，针对这一行的测试在哪里？

- 给定一个测试，被测的代码在哪里？

== 解决办法

这个问题有一个漂亮的解决办法（我#emph[猜想] Dart 中的 `_coverageMarker()` 那一行就是这样做的）：为每个测试单独跟踪代码覆盖率。也就是说，在运行某个测试时，验证它覆盖了#emph[特定的]代码行。

我为此写了一个小小的 Rust 库，叫作 #link("https://crates.io/crates/uncover")[`uncover`]。它提供两个宏：`covered_by` 和 `covers`。

第一个宏用在被测代码中，#link("https://github.com/matklad/tom/blob/081b09e90b4ff64246969783fe9fb9261ba188f1/src/factory.rs#L72-L75")[像这样]：

```rust
if !self.keys.is_empty() {
    covered_by!("table_with_two_names");
    panic!("table header is already specified, can't reset to {:?}", key)
}
```

第二个宏用在#link("https://github.com/matklad/tom/blob/081b09e90b4ff64246969783fe9fb9261ba188f1/tests/suite/factory.rs#L55-L64")[相应的测试]中：

```rust
#[test]
fn table_with_two_names() {
    covers!("table_with_two_names");
    let f = Factory::new();
    check_panics(|| {
        f.table()
            .with_name("foo")
            .with_name("bar")
            .build();
    })
}
```

如果在使用 `covers` 的块里，相应的 `covered_by` 那一行始终没有执行到，就会在块的末尾报错。

在底层，它实现为一个全局的 `HashMap<String, u64>`，统计每一行执行了多少次。`covered_by!` 使相应的计数#link("https://github.com/matklad/uncover/blob/1d0770d997e29731b287e9e11e4ffbbea5f456da/src/lib.rs#L146")[加一]，`covers!` 则返回一个守卫对象，它在 `Drop` 中#link("https://github.com/matklad/uncover/blob/1d0770d997e29731b287e9e11e4ffbbea5f456da/src/lib.rs#L174-L176")[检查]计数是否增加了。这些检查可以在编译时禁用。没错，这个库实际上#link("https://github.com/matklad/uncover/blob/1d0770d997e29731b287e9e11e4ffbbea5f456da/src/lib.rs#L110-L137")[导出了一个定义宏的宏] :)

我还没有机会在大型项目中应用这种技术（对小项目来说它用处不大），但看上去很有前途。

现在，在代码与测试之间导航很容易：用 ripgrep 搜索字符串字面量就行（或者为你的 IDE 写一个插件）。你可以找到针对某个特定 if 分支的测试！这对新贡献者应该特别方便。

如果普遍使用这种技术，还能对整体的测试覆盖率有个大致的了解。

重构时，你会知道哪些测试可能受影响。而且，由于覆盖情况是由测试自己检查的，如果某个测试不再触及它本应检验的代码，你就会发现。

再说一次，如果你知道它叫什么，务必在评论中指点我！讨论见 #link("https://www.reddit.com/r/rust/comments/8s1eu1/blog_post_a_trick_for_test_maintenance/")[/r/rust]。
