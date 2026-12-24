#import "../common.typ": *

= 删除 Cargo 集成测试 <matklad-delete-cargo-integration-tests>

#note[原文：#link("https://matklad.github.io/2021/02/27/delete-cargo-integration-tests.html")[Delete Cargo Integration Tests]，2021 年 2 月 27 日发布。]

标题党！我们其实要看看集成测试和单元测试在 Cargo 中是怎样实现的。由这些实现上的差别，自然会得出几条在大型 Cargo 项目中组织测试集的准则。而且，没错，其中一条就是：“只留一个集成测试，其余全部删除”。

请记住，本文明确地只谈 Cargo 的概念，不讨论集成测试与单元测试这两种风格孰优孰劣。我很想谈，但那得改天写一篇很——长的文章！

== 隐现 🐳

使用 Cargo 时，可以把 `#[test]` 函数直接放在代码旁边，写在 `src/` 目录中的文件里。也可以把它们放进 `tests/` 中的专门文件：

#listing(highlight: "3,9")[
```
awesomeness-rs/
  Cargo.toml
  src/          # 单元测试放在这里
    lib.rs
    submodule.rs
    submodule/
      tests.rs

  tests/        # 集成测试放在这里
    is_awesome.rs
```
]

我要强调一下，这里说的单元测试和集成测试，完全是根据 `#[test]` 函数的位置来区分的，与这些函数实际上做什么无关。

要构建单元测试，Cargo 会运行

```
rustc --test src/lib.rs
```

然后，`rustc` 以 `--cfg test` 编译这个库。它还会注入一个生成的 `fn main()`，调用所有标注了 `#[test]` 的函数。结果是一个可执行文件，Cargo 随后运行它，就执行了测试。

集成测试的构建方式不同。首先，Cargo 照常用 `rustc` 编译库，#emph[不带] `--cfg test`：

```
rustc --crate-type=rlib src/lib.rs
```

这会产生一个 `.rlib` 文件，即编译好的库。

然后，对 tests 目录中的#emph[每个]文件，Cargo 都会运行相当于下面的命令：

```
rustc --test --extern awesomeness=path/to/awesomeness.rlib \
    ./tests/is_awesome.rs
```

也就是说，每个集成测试都编译成单独的二进制文件。运行这些二进制文件，就执行了测试函数。

== 推论

注意，`rustc` 需要为每个集成测试把库 crate 重新链接一遍。累积起来，测试的编译时间可能会大幅膨胀。因此，我建议大型项目只有一个集成测试 crate，其中包含几个模块。也就是说，不要这样做：

```
tests/
  foo.rs
  bar.rs
```

而要这样做：

```
tests/
  integration/
    main.rs
    foo.rs
    bar.rs
```

当沿着这个思路对 Cargo 本身作重构时，效果非常可观（#link("https://github.com/rust-lang/cargo/pull/5022#issuecomment-364691154")[数据]）。编译测试集的时间减少到三分之一，磁盘上产物的大小减少到五分之一。

不可能更好了，对吧？错！Rust 的测试默认是并行运行的。`rustc` 生成的 `main` 会启动几个线程，占满所有 CPU 核心。但是，Cargo 本身是顺序地运行各个测试二进制文件的。这是合理的，否则，多个测试二进制文件同时执行，会让 CPU 不堪重负。但这意味着，集成测试一多，就白白损失了性能。关键路径的长度，是每个二进制文件中最慢的那个测试的时间之和。二进制文件越多，路径就越长。在我的一个项目中，把几个集成测试合并成一个，使运行测试集的时间从 20 秒减少到只有 13 秒。

单个模块化的集成测试还有一个很好的副作用：在不同的测试之间共享代码变得轻而易举，把它提取到子模块中就行。不必别扭地在每个集成测试中重复 `mod common;`。

== 经验法则

如果我所做的项目很小，我不会操心测试的组织。如果测试几乎瞬间就能完成，就没有必要让它再快一倍。

反过来，如果项目很大（包含许多 crate 的工作空间），我会非常在意测试的组织。测试变慢是温水煮青蛙式的问题。如果不主动去修正，一切都看似正常，直到某一刻你才意识到，得搭上一个星期来理清这团乱麻。

对于发布到 crates.io 的、有公开 API 的库，我避免使用单元测试。我使用单个集成测试，名叫 #emph[`it`]（#emph[i]ntegration #emph[t]est）：

```
tests/
  it.rs

# 或者，对于较大的 crate

tests/
  it/
    main.rs
    foo.rs
    bar.rs
```

集成测试把库当作外部 crate 来使用。这样，测试就不得不像使用者一样使用公开 API，从而对设计给出更好的反馈。

对于内部的库，我完全避免集成测试，而用 Cargo 的单元测试来做“集成”的部分：

```
src/
  lib.rs
  tests.rs
  tests/
    foo.rs
    bar.rs
```

这样，就完全避免了链接单独的集成测试二进制文件。我还能访问 crate 的非 `pub` API，这往往很有用。

== 各种技巧

#emph[第一]，文档测试极慢。每个文档测试都链接成单独的二进制文件。因此，对大项目来说，应避免在内部的库中使用文档测试，并在 `Cargo.toml` 中加上：

```toml
[lib]
doctest = false
```

#emph[第二]，优先使用

```rust
#[cfg(test)]
mod tests; // 测试写在 `tests.rs` 文件中
```

而不是

```rust
#[cfg(test)]
mod tests {
    // 测试写在这里
}
```

这样，当你只修改测试时，Cargo 会聪明地不重新编译库 crate。它知道 `tests.rs` 的内容只在把 `--test` 传给 rustc 时才影响编译。这是从 #link("https://github.com/petrochenkov")[\@petrochenkov] 那里学来的，谢谢！

#emph[第三]，即使坚持使用单元测试，库也会编译两次：一次带 `--test`，一次不带。因此，#link("https://pernos.co")[pernosco] 的人更进一步。他们在 `Cargo.toml` 中加上

```toml
[lib]
test = false
```

把想作单元测试的所有 API 都设为公开，并为整个工作空间只设一个测试 crate。这个 crate 链接一切，并包含所有的单元测试。

讨论见 #link("https://old.reddit.com/r/rust/comments/lto0qa/blog_post_delete_cargo_integration_tests/")[/r/rust]。

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
