#import "../common.typ": *

= 更好的 Rust 剖析器 <matklad-a-better-profiler>

#note[原文：#link("https://matklad.github.io/2021/02/10/a-better-profiler.html")[A Better Rust Profiler]，2021 年 2 月 10 日发布。]

我想要一个更好的 Rust 剖析器。rust-analyzer 的基准测试是这样的：

```rust
#[test]
fn benchmark_syntax_highlighting_parser() {
  if skip_slow_tests() {
    return;
  }

  let fixture = bench_fixture::glorious_old_parser();
  let (analysis, file_id) = fixture::file(&fixture);

  let hash = {
    let _pt = bench("syntax highlighting parser");
    analysis
      .highlight(file_id)
      .unwrap()
      .iter()
      .filter(|it| {
        it.highlight.tag == HlTag::Symbol(SymbolKind::Function)
      })
      .count()
  };
  assert_eq!(hash, 1629);
}
```

我希望这样来剖析它：

#listing(highlight: "12")[
```rust
#[test]
fn benchmark_syntax_highlighting_parser() {
  if skip_slow_tests() {
    return;
  }

  let fixture = bench_fixture::glorious_old_parser();
  let (analysis, file_id) = fixture::file(&fixture);

  let hash = {
    let _b = bench("syntax highlighting parser");
    let _p = better_profiler::profile();
    analysis
      .highlight(file_id)
      .unwrap()
      .iter()
      .filter(|it| {
        it.highlight.tag == HlTag::Symbol(SymbolKind::Function)
      })
      .count()
  };
  assert_eq!(hash, 1629);
}
```
]

首先，剖析器向 stderr 打印：

```
warning: run with `--release`
warning: add `debug=true` to Cargo.toml
warning: set `RUSTFLAGS="-Cforce-frame-pointers=yes"`
```

如果一切设置正确，输出则是

```
Output is saved to:
   ~/projects/rust-analyzer/profile-results/
```

`profile-results` 文件夹中有以下内容：

- `report.txt`，其中有
  - user、cpu、sys 时间
  - cpu 指令数
  - 缓存与分支的统计，仿照 `pref-stat`
  - 累计时间最长的十个函数
  - 自身时间最长的十个函数
  - 十大热点
- `flamegraph.svg`
- `data.smth`，可以输入到某个现有的剖析器界面中（kcachegrind、firefox profiler 等）。
- `report.html`，带有基本的交互界面。

要调整设置，可以使用下面的 API：

```rust
let _p = better_profiler::profile()
  .output("./other-dir/")
  .samples_per_second(999)
  .flamegraph(false);
```

自然，下面的写法也能用，并会产生汇总的剖析结果：

```rust
for _ in 0..100 {
  {
    let _p = profile();
    interesting_computation();
  }
  not_interesting_computation();
}
```

我不知道这该怎样实现。我想，哪怕只是一个基于 perf、只支持 Linux 的实现，我也会很满意。Jim Blandy（《Programming Rust》的合著者）的 #link("https://github.com/jimblandy/perf-event")[perf-event] crate 很不错。

我是不是漏掉了什么？这个工具是不是已经有了？还是说，由于某种原因根本做不出来？

讨论见 #link("https://old.reddit.com/r/rust/comments/lgqs35/blog_post_i_want_a_better_rust_profiler/")[/r/rust]。
