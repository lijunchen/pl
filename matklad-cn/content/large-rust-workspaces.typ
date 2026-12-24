#import "../common.typ": *

= 大型 Rust 工作空间 <matklad-large-rust-workspaces>

#note[原文：#link("https://matklad.github.io/2021/08/22/large-rust-workspaces.html")[Large Rust Workspaces]，2021 年 8 月 22 日发布。]

在本文中，我会分享组织大型 Rust 项目的经验。这绝不是权威之谈，只是我通过反复试验发现的一些技巧。

Rust 的构建系统 Cargo 遵循约定优于配置的原则。它为小项目提供了一套很好的默认设置，对 crates.io 上的公开库尤其合身。这些默认设置并不完美，但足够好。由此带来的整个生态系统的一致性也值得欢迎。

不过，对于组织成 Cargo 工作空间的、包含多个 crate 的大型项目，Cargo 就没有那么固执己见了。工作空间很灵活，Cargo 对它没有偏好的布局。结果，人们尝试各种做法，成效不一。

开门见山地说，我认为，对于代码量在一万行到一百万行之间的项目，扁平布局最合理。rust-analyzer（20 万行）就是好例子。它的#link("https://github.com/rust-analyzer/rust-analyzer")[仓库]是这样布局的：

```
rust-analyzer/
  Cargo.toml
  Cargo.lock
  crates/
    rust-analyzer/
    hir/
    hir_def/
    hir_ty/
    ...
```

在仓库的根目录中，Cargo.toml 定义了一个虚拟清单：

#listing(cap: [Cargo.toml])[
```toml
[workspace]
members = ["crates/*"]
```
]

其他一切（包括 rust-analyzer 这个“主”crate）都嵌套在 `crates/` 之下一层。每个目录的名字与 crate 的名字相同：

#listing(cap: [crates/hir\_def/Cargo.toml])[
```
[package]
name = "hir_def"
version = "0.0.0"
edition = "2018"
```
]

在写作本文时，`crates/` 中有 32 个不同的子文件夹。

== 扁平优于嵌套

有意思的是，这条建议与人们把一切都按层次组织的自然倾向相反：

```
rust-analyzer/
  Cargo.toml
  src/
  hir/
    Cargo.toml
    src/
    def/
    ty/
```

在这种情形下，树不如扁平结构，原因有几条。

#emph[第一]，Cargo 层面的 crate 命名空间是扁平的。不能在 Cargo.toml 中写 `hir::def`，所以 crate 的名字通常带有前缀。树形布局创造了另一套层次结构，增加了不一致的可能。

#emph[第二]，即使是相对较大的列表，也比即使很小的树更容易一眼看懂。`ls ./crates` 立刻给出项目的鸟瞰图，而且这个视图足够小：

```
16:22:57|~/projects/rust-analyzer|master✓
λ ls ./crates
base_db
cfg
flycheck
hir
hir_def
hir_expand
hir_ty
ide
ide_assists
ide_completion
ide_db
ide_diagnostics
ide_ssr
limit
mbe
parser
paths
proc_macro_api
proc_macro_srv
proc_macro_test
profile
project_model
rust-analyzer
sourcegen
stdx
syntax
test_utils
text_edit
toolchain
tt
vfs
```

对基于树的布局来说，做同样的事更难。只看一层，不知道哪些文件夹包含嵌套的 crate。看#emph[所有]层，会列出太多文件夹。只看包含 Cargo.toml 的文件夹，结果是对的，但没有单单一个 `ls` 那么简单。

的确，嵌套结构的扩展性比扁平结构好。但常数很重要：在达到一百万行代码之前，项目中 crate 的数目多半放得进一屏。

#emph[最后]，层次布局的最后一个问题是，不存在完美的层次结构。采用扁平结构时，添加或拆分 crate 轻而易举。采用树形结构时，需要弄清楚把新的 crate 放在哪里；如果没有现成的完美去处，就不得不：

- 在靠近顶层的地方加一个愚蠢的、基本上空空如也的文件夹；
- 加一个无所不包的 utils 文件夹；
- 把代码放在一个明知不理想的目录中。

对长期的、多人参与的项目来说，这是一个重大问题：树形结构往往会随时间推移而恶化，而扁平结构不需要维护。

== 其他小技巧

把工作空间的根设为虚拟清单。把主 crate 放在根目录可能很诱人，但这会用 `src/` 污染根目录，使每个 Cargo 命令都需要传入 `--workspace`，还给原本一致的结构增加了例外。

不要受诱惑去掉文件夹名字的共同前缀。如果每个 crate 的名字与它所在的文件夹完全相同，导航和重命名就会更容易。反向依赖的 Cargo.toml 既会提到文件夹，又会提到 crate 名，两者完全相同会很有用。

对于大型项目，仓库的膨胀有很大一部分往往来自临时性的自动化：散布各处的 Makefile 和各种 prepare.sh 脚本。为了避免膨胀，也避免临时性工作流程的泛滥，应当用 Rust 编写所有的自动化，放在专门的 crate 中。#link("https://github.com/matklad/cargo-xtask")[`cargo xtask`] 是对此有用的一种模式。

对于不打算发布的内部 crate，使用 `version = "0.0.0"`。如果确实想发布其中一部分 crate，并提供符合 semver 的 API，就要非常审慎地对待它们。把所有这样的 crate 提取到单独的顶层文件夹 `libs/` 中，多半是合理的。这样更容易检查 `libs/` 中的东西没有使用 `crates/` 中的东西。

有些 crate 只由单个文件组成。对于它们，把 `src` 目录拍平，让 `lib.rs` 与 `Cargo.toml` 处于同一目录，是很诱人的。我建议不要这样做：即使 crate 现在只有一个文件，以后也可能扩展。

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
