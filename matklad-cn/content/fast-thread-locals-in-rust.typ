#import "../common.typ": *

= Rust 中快速的线程局部变量 <matklad-fast-thread-locals-in-rust>

#note[原文：#link("https://matklad.github.io/2020/10/03/fast-thread-locals-in-rust.html")[Fast Thread Locals In Rust]，2020 年 10 月 3 日发布。]

Rust 的线程局部变量本可以更快。它们慢，是因为违反了零成本抽象原则，具体说来，是其中“不用的东西就不必付出代价”这一条。

Rust 的线程局部变量实现（#link("https://github.com/rust-lang/rust/blob/6f56fbdc1c58992a9db630f5cd2ba9882d32e84b/library/std/src/thread/local.rs#L156-L188")[1]，#link("https://github.com/rust-lang/rust/blob/6f56fbdc1c58992a9db630f5cd2ba9882d32e84b/library/std/src/thread/local.rs#L445-L459")[2]）内建了对惰性的支持：线程局部变量在首次访问时初始化。有时，这个开销非同小可，因为线程局部变量是编写高性能代码的常用工具。例如，分配器的快速路径往往要查看线程局部的堆。

有一个不稳定的 `#[thread_local]` 属性，能提供零成本的实现（见#link("https://github.com/rust-lang/rust/issues/29594")[跟踪 issue]）。

让我们比较下面两个程序，看看“线程局部变量是否已初始化？”这项检查的代价有多高：

#listing(cap: [./src/main.rs])[
```rust
thread_local! {
  static COUNTER: Cell<u32> = Cell::new(0);
}

const STEPS: u32 = 1_000_000_000;
fn sum_rust() -> u32 {
  for step in 0..STEPS {
    COUNTER.with(|it| {
      let inc = step.wrapping_mul(step) ^ step;
      it.set(it.get().wrapping_add(inc))
    })
  }
  COUNTER.with(|it| it.get())
}

fn main() {
  let t = Instant::now();
  let r = sum_rust();
  eprintln!("Rust:   {} {}ms", r, t.elapsed().as_millis());
}
```
]

#listing(cap: [./src/main.c])[
```c
#define _POSIX_C_SOURCE 200809L

#include "inttypes.h"
#include "stdint.h"
#include "stdio.h"
#include "threads.h"
#include "time.h"

thread_local uint32_t COUNTER = 0;

const uint32_t STEPS = 1000000000;

uint32_t sum_c() {
  for (uint32_t step = 0; step < STEPS; step++) {
    uint32_t inc = (step * step) ^ step;
    COUNTER += inc;
  }
  return COUNTER;
}

uint64_t now_ms() {
  struct timespec spec;
  clock_gettime(CLOCK_MONOTONIC, &spec);
  return spec.tv_sec * 1000 + spec.tv_nsec / 1000000;
}

int main(void) {
  uint64_t t = now_ms();
  uint32_t r = sum_c();
  printf("C:      %" PRIu32 " %"PRIu64"ms\n", r, now_ms() - t);
  return 0;
}
```
]

在这个测试中，我们声明一个整数的线程局部变量，把它用作求和的累加器。

我们特意选了一个不那么简单的求和项：`(step * step) ^ step`。这是为了防止 LLVM 在编译时算出这个和。如果求和项是多项式（如 `1`、`step` 或 `step * step`），那么和本身就是高一次的多项式，而 LLVM 能看出这一点！我们在 C 中依靠#emph[无符号]整数的回绕溢出，在 Rust 中则使用 `wrapping_mul` 和 `wrapping_add`。为了确保两个程序等价，我们还打印出结果。

有一种优化我们特意没有防范，那就是缓存对线程局部变量的访问。也就是说，编译器可以不作十亿次线程局部的加载和存储，而是生成代码把和算到局部变量中，最后只作一次存储。这是因为，“编译器能不能优化对线程局部变量的访问？”恰恰就是我们想测量的性质。

在 C 中，没有标准的办法取得单调的挂钟时间，所以 C 版本不是跨平台的。

这段代码在我的机器上给出如下结果：

```console
$ cargo build --release -q        && ./target/release/ftl
Rust:   62565888 487ms
$ clang -std=c17 -O3 ./src/main.c && ./a.out
C:      62565888 239ms
```

这个基准测试测不出访问线程局部变量本身的成本，但总的说来，Rust 花的时间大约是 C 的两倍。

能让 Rust 更快吗？我不知道该怎么做，但我知道怎么作弊。可以使用扩展 Rust 的通用技巧：写一些 C 代码，把它与 Rust 链接起来！

让我们实现一个简单的 C 库，它声明一个线程局部变量，并提供对它的访问：

#listing(cap: [../src/thread\_local.c])[
```c
#include "stdint.h"
#include "threads.h"

thread_local uint32_t COUNTER = 0;

uint32_t* get_thread_local() {
  return &COUNTER;
}
```
]

把它与 Rust 链接：

#listing(cap: [../build.rs])[
```rust
use std::{env, path::Path, process::Command};

fn main() {
  let out_dir = env::var("OUT_DIR").unwrap();

  Command::new("clang")
    .args(&[ "src/thread_local.c", "-O3", "-c", "-o"])
    .arg(&format!("{}/thread_local.o", out_dir))
    .status()
    .unwrap();
  Command::new("ar")
    .args(&["crus", "libthread_local.a", "thread_local.o"])
    .current_dir(&Path::new(&out_dir))
    .status()
    .unwrap();

  println!("cargo:rustc-link-search=native={}", out_dir);
  println!("cargo:rustc-link-lib=static=thread_local");
  println!("cargo:rerun-if-changed=src/thread_local.c");
}
```
]

然后使用它：

#listing(cap: [../src/main.rs])[
```rust
fn with_counter<T>(f: impl FnOnce(&Cell<u32>) -> T) -> T {
  extern "C" { fn get_thread_local() -> *mut u32; }
  let counter =
    unsafe { &*(get_thread_local() as *mut Cell<u32>) };
  f(&counter)
}

fn sum_rust_c() -> u32 {
  for step in 0..STEPS {
    with_counter(|it| {
      let inc = step.wrapping_mul(step) ^ step;
      it.set(it.get().wrapping_add(inc))
    })
  }
  with_counter(|it| it.get())
}
```
]

结果令人失望：

```
C:               62565888 239ms
Rust:            62565888 485ms
Rust/C:          62565888 1198ms
```

这在意料之中：我们把对线程局部变量的访问换成了函数调用。由于跨越了语言边界，编译器无法把它内联展开，性能就毁了。不过，有办法绕过去：Rust 支持跨语言的链接时优化（#strong[L]ink #strong[T]ime #strong[O]ptimization，#link("https://doc.rust-lang.org/rustc/linker-plugin-lto.html")[文档]）。也就是说，Rust 编译器和 C 编译器可以合作，让链接器能够跨语言作内联展开。

这需要手工凑齐一大堆条件：

- C 编译器、Rust 编译器和链接器必须使用同一版本的 LLVM。你可能已经注意到，这就排除了 gcc。我用 `rustc 1.46.0`、`clang 10.0.0` 和 `LLD 10.0.0` 成功了。

- C 编译器的标志中有 `-flto=thin`。

- `RUSTFLAGS`：

  ```console
  $ export RUSTFLAGS=\
    "-Clinker-plugin-lto -Clinker=clang -Clink-arg=-fuse-ld=lld"
  ```

现在，只需重新编译原来的代码，C 和 Rust 的性能就相同了：

```
C:               62565888 240ms
Rust:            62565888 495ms
Rust/C:          62565888 241ms
```

有意思的是，这与完全不用线程局部变量时的性能相同：

```rust
fn sum_local() -> u32 {
  let mut counter = 0u32;
  for step in 0..STEPS {
    let inc = step.wrapping_mul(step) ^ step;
    counter = counter.wrapping_add(inc)
  }
  counter
}
```

所以，要么是编译器或链接器把对线程局部变量的访问提到了循环之外，要么是它的成本被算术运算掩盖了。

基准测试的完整代码在 #link("https://github.com/matklad/ftl")。注意，这番研究只触及了这个主题的皮毛：线程局部变量在不同的操作系统上有不同的实现。即使在同一个操作系统上，也会因编译标志而有差异（例如，动态库与静态库就不同）。看看生成的汇编也会很有启发（代码见 #link("https://godbolt.org/z/zMqdn4")[Compiler Explorer]）。

讨论见 #link("https://www.reddit.com/r/rust/comments/j4iy50/blog_post_fast_thread_locals_in_rust/")[/r/rust]。

#strong[更新（2023-12-18）：]本文写成之后，Rust 增加了一种能力：在 `thread_local` 宏中使用 const 块，就可以不采用惰性初始化语义：

```rust
thread_local! {
  static COUNTER: Cell<u32> = const { Cell::new(0) };
}
```

这就消除了本文测得的开销。注意，这里的 `const {` 是 `thread_local` #emph[宏]的特性。也就是说，`const {` 是由声明宏的机制专门分析的，它#emph[不]属于更一般的（目前不稳定的）“const 块”语法。
