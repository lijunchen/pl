#import "../common.typ": *

= 大型 Rust 工作空间 <matklad-large-rust-workspaces>

#note[原文：#link("https://matklad.github.io/2021/08/22/large-rust-workspaces.html")[Large Rust Workspaces]，2021 年 8 月 22 日发布。]

本文分享我组织大型 Rust 项目的经验。这绝不是权威之谈，只是我通过反复试验发现的一些技巧。

Rust 的构建系统 Cargo 遵循“约定优于配置”的原则。它为小项目提供了一套很好的默认设置，对 crates.io 上的公开库尤其合适。这些默认设置并不完美，但足够好。整个生态系统因此保持一致，这也值得欢迎。

不过，对于组织成 Cargo 工作空间的、包含多个 crate 的大型项目，Cargo 就没有那么多主张了。工作空间很灵活，Cargo 并不偏好哪一种布局。结果，人们各有各的做法，成效不一。

开门见山地说，我认为，对于一万行到一百万行代码的项目，扁平布局最合理。rust-analyzer（20 万行）就是好例子。它的#link("https://github.com/rust-analyzer/rust-analyzer")[仓库]是这样布局的：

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

其他一切（包括 rust-analyzer 这个“主”crate）都放在 `crates/` 之下，只嵌套一层。每个目录的名字与 crate 的名字相同：

#listing(cap: [crates/hir\_def/Cargo.toml])[
```
[package]
name = "hir_def"
version = "0.0.0"
edition = "2018"
```
]

写作本文时，`crates/` 中有 32 个子文件夹。

== 扁平优于嵌套

有意思的是，人们的自然倾向是把一切都按层次来组织，这条建议恰恰相反：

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

#emph[第一]，Cargo 层面的 crate 命名空间是扁平的。不能在 Cargo.toml 中写 `hir::def`，所以 crate 的名字通常带有前缀。树形布局又造出另一套层次结构，两者可能会不一致。

#emph[第二]，扁平的列表即使比较长，也比很小的树更容易一眼看懂。`ls ./crates` 立刻给出项目的鸟瞰图，而且内容不多：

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

如果是树形布局，做同样的事就难一些。只看一层，不知道哪些文件夹包含嵌套的 crate。看#emph[所有]层，又会列出太多文件夹。只看包含 Cargo.toml 的文件夹，结果是对的，但没有单单一个 `ls` 那么简单。

的确，规模大了，嵌套结构比扁平结构更合适。但常数很重要：在达到一百万行代码之前，项目中的 crate 多半一屏就能列完。

#emph[最后]，层次布局还有一个问题：完美的层次结构并不存在。采用扁平结构，添加或拆分 crate 轻而易举。采用树形结构，就得琢磨新的 crate 该放在哪里；如果没有正合适的地方，就不得不：

- 在靠近顶层的地方加一个愚蠢的、基本上空空如也的文件夹；
- 加一个无所不包的 utils 文件夹；
- 把代码放在一个明知不理想的目录中。

对长期的、多人参与的项目来说，这是一个重大问题：随着时间推移，树形结构往往会越来越乱，而扁平结构不需要维护。

== 其他小技巧

把工作空间的根设为虚拟清单。你也许很想把主 crate 放在根目录，但这样一来，根目录就多了一个碍眼的 `src/`，每个 Cargo 命令都得传入 `--workspace`，原本一致的结构也有了例外。

不要忍不住去掉文件夹名字的共同前缀。如果每个 crate 的名字与它所在的文件夹完全相同，导航和重命名就会更容易。反向依赖的 Cargo.toml 既会提到文件夹，又会提到 crate 名，两者完全相同会很方便。

大型项目的仓库之所以膨胀，很大一部分原因往往是随手写的自动化脚本：到处都是 Makefile 和各种 prepare.sh。为了避免膨胀，也避免各种临时的工作流程泛滥，所有的自动化都应当用 Rust 编写，放在专门的 crate 中。#link("https://github.com/matklad/cargo-xtask")[`cargo xtask`] 就是一种有用的模式。

不打算发布的内部 crate，版本用 `version = "0.0.0"`。如果确实想发布其中一部分 crate，并提供符合 semver 的 API，就要非常慎重。最好把所有这样的 crate 提取到单独的顶层文件夹 `libs/` 中，这样更容易检查 `libs/` 中的东西没有用到 `crates/` 中的东西。

有些 crate 只有一个文件。这时，你也许很想去掉 `src` 这一层目录，让 `lib.rs` 与 `Cargo.toml` 处于同一目录。我建议不要这样做：即使 crate 现在只有一个文件，以后也可能扩展。

#aside[
本文是#link("https://matklad.github.io/2021/09/05/Rust100k.html")[《十万行 Rust》]系列的一部分。
]
