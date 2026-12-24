#import "../common.typ": *

= 关于模块系统的笔记 <matklad-notes-on-module-system>

#note[原文：#link("https://matklad.github.io/2021/11/27/notes-on-module-system.html")[Notes On Module System]，2021 年 11 月 27 日发布。]

如果有一门类似 Rust 的语言，更好的模块系统应当是什么样子？本文总结我的想法，未经编辑。

今天，Rust 的模块系统是它最激动人心的特性，仅次于借用检查器。它明确地区分 crate（构成有向无环图）与模块（可以相互依赖），也没有单一的全局命名空间（crate 没有固有的名字，名字写在两个 crate 之间的依赖边上，同一个 crate 在两个依赖它的 crate 中可以有不同的名字），正因如此，crates.io 那样去中心化的库生态系统才很稳健。具体说来，Rust 允许同时链接同一个 crate 的好几个版本，而不必担心命名冲突。

不过，我觉得用来表达这个模型的具体语法并不理想。模块系统相当令人困惑（在 2018 年之前的调查中，它是这门语言最令人困惑的方面，仅次于生命周期，远远超过其他。2018 年之后的系统有所改进，但仍然经常有人问起模块系统的问题）。怎样才能做得更好？

#emph[第一]，更精确地对待可见性。关于一个项，最最重要的问题是“它在编译单元之外可见吗？”。根据答案的不同，要么可以作封闭世界假设（所有的使用都已知），要么只能作开放世界假设（使用不可知）。这应当反映在模块系统中。`pub` 表示“在整个编译单元内部可见，但到此为止”。`export` 或（我最喜欢的）`pub*` 表示“对外部世界可见”。在今天的 Rust 中，用 `pub(crate)` 和 `-Dunreachable_pub`，再对编译器的误报有些容忍，也算可以做到这一点。

我不确定 Rust 可见性系统的其余部分是否物有所值。它还可以，但 `pub(in some::path)` 相当复杂，#emph[其实]没有什么帮助：在单个编译单元内部，把可见性弄得更精确，并不会真正使代码更好，因为所有的代码反正都由你控制，都可以重写。编译单元内部并没有什么边界，需要反映在可见性中。照这个思路，会得到一个漂亮而简单的系统：`fn foo()` 只在当前模块中可见（在其子模块中不可见），`pub fn foo()` 在当前 crate 内部的任何地方都可见，而 `pub* fn foo()` 对使用它的其他 crate 可见。不过话说回来，目前这种基于树的可见性也还可以，保留它也行，只要 `pub/pub*` 更明确，而且 `-Dunreachable_pub` 默认是错误。

类似地，`use` 是一个项（也就是说，`a::b` 可以 `use` 在 `a` 中导入的项），这是不必要的花巧。导入只应当把名字引入模块的命名空间，并且应当与有意的重新导出分开。#emph[也许]应当禁止通配符重新导出：这样，模块中存在的所有名字都会明确地写出来，这个性质对工具很有用。不过，由于 Rust 有多个命名空间，只看 `pub use submod::thing`，并不知道它是类型还是值，所以这个性质可能终究没有多大意义。

#emph[第二件]要改变的，是模块树与目录结构的映射。目前的系统造成了不少明显的问题：

- 混淆库与二进制文件。新用户常常在 `src/main.rs` 和 `src/lib.rs` 中都写上 `mod foo;`。

- 混淆 `mod {}` 与文件：常有人（甚至在我见过的一些生产代码中）把 `mod foo { stuff }` 写在 `foo.rs` #emph[内部]。

- 重复包含：同样，`tests/` 中的每个文件常常都以 `mod common;` 开头。Rust 书甚至推荐了一个糟糕的变通办法，把 common 放进 `common/mod.rs`，只为了不让它自己也当成测试。

- 不一致：大项目如果没有极其严格的代码风格要求，最后就会既有较旧的 `foo/mod.rs` 约定，又有较新的 `foo.rs, foo/*` 约定。

- 遗忘的文件：`src/` 中的某处有某个文件，却因疏忽而根本没有接入模块树，这同样相当常见。

还有一批不那么客观的问题：

- 没有 `mod.rs` 的系统是自相矛盾的。`lib.rs` 和 `main.rs` 的行为#emph[仍然]像 `mod.rs`，因为嵌套的模块与它们直接同级，而不在 `lib` 目录中。
- crate 根的命名（`lib.rs` 和 `main.rs`）是临时拼凑的。
- 目前的系统不太适合工具，工具只能一步一步地发现模块树。不能并行处理 crate 的所有文件，因为不处理这些文件，就不知道有哪些文件。

我认为，更好的系统会规定：一个编译单元等价于一个包含 Rust 源文件的目录，（相对）文件路径对应于模块路径。既没有 `mod foo;`，也没有 `mod foo {}`（没错，有时它们确实有用。不，某样东西#emph[可能]有用，并不意味着它就应当是语言的一部分：要想出一个完全无用的语言特性是很难的（不过我认为，可以比较轻松地把 `mod foo {}` 加回来））。我们使用 `mod.rs`，但把它命名为 `_$name_of_the_module$.rs`，以解决两个问题：按字母次序排在最前面，而且名字独一无二，便于模糊查找。所以，大概是这样：

```
/home/matklad/projects/regex
  Cargo.toml
  src/
    _regex.rs
    parsing/
      _parsing.rs
      ast.rs
    rt/
     _rt.rs
     dfa.rs
     nfa.rs
  bins/
    grep/
      _grep.rs
      cli.rs
  tests/
    _tests.rs   # 默认只有单个集成测试二进制文件！
    lookahead.rs
    fuzz.rs
```

其中的库会给出下面的模块树：

```
crate::{
    parsing::{ast}
    rt::{nfa, dfa}
}
```

要作条件编译，可以这样：

```
mutex/
  _mutex.rs
  linux_mutex.rs
  windows_mutex.rs
```

其中 `_mutex.rs` 是

```rust
#[cfg(linux)]
use linux_mutex as os_mutex;
#[cfg(windows)]
use windows_mutex as os_mutex;

pub struct Mutex {
   inner: os_mutex::Mutex
}
```

而 `linux_mutex.rs` 以 `#![cfg(linux)]` 开头。不过当然，不应当用野蛮地切割 AST 的方式来实现条件编译，而应当把它推迟到类型检查之后。这样，至少在 Linux 上也可以检查代码的 windows 版本，不至于因为 `#[cfg(windows)]` 函数的名字中有愚蠢的拼写错误而失败。可惜，我不知道怎样设计这样的条件编译系统。

要指定非默认的可见性，也可以用同样的重新导出惯用法：`pub* use rt;` 会使 `regex::rt` 成为公开的模块（没错，这一点有些靠不住 :-) ）。

我认为，这样一来，大多数陷阱都不可能出现。例如，不可能把几个不同的 crate 混在一个源代码树中。此外，它对 IDE 也大有帮助，因为每个文件都可以独立处理，而且只看文件的内容和路径，就能清楚地知道其中的项挂在 crate 命名空间的什么地方，这就使得 #link("https://rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html")[map-reduce 风格的 IDE] 成为可能。

说到这里，`use` 绝对应当使用与语言其余部分完全相同的路径解析规则，没有任何“隐含前导 `::`”之类的特殊情形。哦，还有，不应当有嵌套的 use 组：

```rust
use collections::{
    hash::{HashMap, HashSet},
    BTreeMap,
}
```

有些项目使用它们，有些项目不使用它们，足够大的项目则有时使用、有时不使用，前后不一。

后记：正如我在开头所说，本文未经编辑，总的说来，也不是我苦思冥想了很久的东西。请不要把它当作唯一的正道，我猜，我对这些想法的信心大约是 `0.5`。
