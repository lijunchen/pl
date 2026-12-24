#import "../common.typ": *

= 自己动手做一个 make <matklad-make-your-own-make>

#note[原文：#link("https://matklad.github.io/2018/01/03/make-your-own-make.html")[Make your own make]，2018 年 1 月 3 日发布。]

== 引言

#link("https://doc.rust-lang.org/cargo/")[Cargo] 有一个我最喜欢的特点：它#strong[不是]通用的构建工具。正因如此，Cargo 才能把构建 Rust 代码这件事做得非常出色，而没有构建配置文件常见的图灵泥潭。我至今还没见过复杂的 Cargo.toml 文件！

然而，软件项目一旦变大，除了构建 Rust 代码#emph[之外]，几乎不可避免地还会需要一些别的任务。例如，可能要把几种语言整合在一起，可能要为项目的非代码方面设置复杂的测试（如检查许可证），也可能要建立一套精细的发布流程。

这类用途需要一个通用的任务自动化方案。本文要介绍一种可行的做法，它在很大程度上依靠 Cargo 的内置功能。

#aside[
#link("https://github.com/matklad/cargo-xtask/")[xtask] 规范是这个想法的现代版本。
]

== 已有的方案

要把一件事自动化，最简单的办法是写 shell 脚本。然而精通 shell 脚本这门玄奥技艺的人不多，而且 shell 脚本天生依赖于平台。

make 也是一样，何况它还有许多相似得恼人的变种。

有两个工具大大改善了易用性和使用体验：#link("https://github.com/casey/just")[just] 和 #link("https://github.com/sagiegurari/cargo-make")[cargo make]。可惜，它们真正执行任务时，大多仍要依靠 shell。

== 重新发明轮子

照例要放上 #link("https://xkcd.com/927/")[XKCD 927]：

#pic(image("figures/make-your-own-make-standards.png", alt: "xkcd 927"))

一个显而易见的想法是用 Rust 来实现任务自动化。起初，我在#link("https://users.rust-lang.org/t/idea-for-a-crate-tool-cargo-task/15300/")[这个帖子]里提议创建一个专门的 Cargo 子命令，来执行用 Rust 程序实现的构建任务。不过后来我意识到，Cargo 的内置工具就足以得到一个用起来相当顺手的方案。具体说来，把工作空间、别名和定义二进制目标的能力结合起来，似乎就行了。

== 方案的组成

如果只想看一个能用的例子，请看#link("https://github.com/matklad/libsyntax2/commit/bb381a7ff7a21cad98d80005a81f2586684f80a0")[这个提交]。

典型的 Rust 项目是这样的：

```
frobnicator/
  Cargo.toml
  src/
    lib.rs
```

假设我们想添加几个任务，例如根据某个 #link("https://github.com/ron-rs/ron")[RON] 格式的规格说明生成代码，或者在源代码中 grep `TODO` 标记。

首先，创建一个专门的 `tools` 包：

```
frobnicator/
  Cargo.toml
  src/
    lib.rs
  tools/
    Cargo.toml
    src/bin/
      gen.rs
      todo.rs
```

`tools/Cargo.toml` 大概是这样：

```toml
# 文件：frobnicator/tools/Cargo.toml

[package]
name = "tools"
version = "0.1.0"
authors = []
# 任务从不发布
publish = false

[dependencies]
# 这些依赖与主 crate 隔离。
serde = "1.0.26"
serde_derive = "1.0.26"
file = "1.1.1"
ron = "0.1.5"
```

然后，在父包中加上 #link("https://doc.rust-lang.org/cargo/reference/manifest.html#the-workspace-section")[`[workspace]`]：

```toml
# 文件：frobnicator/Cargo.toml

[workspace]
members = ["tools"]
```

需要这一节，是因为 `tools` 不是 `frobnicator` 的依赖，不会自动被发现。

接着，在 `tools/src/bin/gen.rs` 和 `tools/src/bin/todo.rs` 中编写完成任务的代码。

最后，添加 `frobnicator/.cargo/config`，内容如下：

```toml
# 文件：frobnicator/.cargo/config

[alias]
gen  = "run --package tools --bin gen"
todo = "run --package tools --bin todo"
```

大功告成！现在，运行 `cargo gen` 或 `cargo todo` 就会执行相应的任务！

讨论见 #link("https://www.reddit.com/r/rust/comments/7v0q3h/blog_post_i_accidentally_a_build_system_almost/")[/r/rust]。
