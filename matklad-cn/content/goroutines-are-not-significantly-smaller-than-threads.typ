#import "../common.typ": *

= Goroutine 并不比线程小多少 <matklad-goroutines-are-not-significantly-smaller-than-threads>

#note[原文：#link("https://matklad.github.io/2021/03/12/goroutines-are-not-significantly-smaller-than-threads.html")[Goroutines Are Not Significantly Smaller Than Threads]，2021 年 3 月 12 日发布。]

对操作系统级线程最常提到的缺点，是它们占用大量内存。在 Linux 上，这不是真的。

让我们比较 10\_000 个 Linux 线程与 10\_000 个 goroutine 的内存占用。我们启动 1 万个工作者，它们睡眠大约 10 秒，每 10 毫秒醒来一次。每个工作者都错开至多 200 毫秒的伪随机延迟，以避免惊群问题。

#listing(cap: [main.rs])[
```rust
use std::{thread, time::Duration};

fn main() {
    let mut threads = Vec::new();
    for i in 0u32..10_000 {
        let t = thread::spawn(move || {
            let bad_hash = i.wrapping_mul(2654435761) % 200_000;
            thread::sleep(Duration::from_micros(bad_hash as u64));
            for _ in 0..1000 {
                thread::sleep(Duration::from_millis(10));
            }
        });
        threads.push(t);
    }

    for t in threads {
        t.join().unwrap()
    }
}
```
]

#listing(cap: [main.go])[
```go
package main

import (
    "sync"
    "time"
)

func main() {
    var wg sync.WaitGroup
    for i := uint32(0); i < 10_000; i++ {
        i := i
        wg.Add(1)
        go func() {
            defer wg.Done()
            bad_hash := (i * 2654435761) % 200_000
            time.Sleep(time.Duration(bad_hash) * time.Microsecond)
            for j := 0; j < 1000; j++ {
                time.Sleep(10 * time.Millisecond)
            }
        }()
    }
    wg.Wait()
}
```
]

我们用 `time` 实用工具测量内存用量：

#listing(cap: [t])[
```sh
#!/bin/sh
command time --format 'real %es\nuser %Us\nsys  %Ss\nrss  %Mk' "$@"
```
]

结果：

```
λ rustc main.rs -C opt-level=3 && ./t ./main
real 10.35s
user 4.96s
sys  16.06s
rss  94472k

λ go build main.go && ./t ./main
real 10.92s
user 13.30s
sys  0.55s
rss  34924k
```

线程只有 goroutine 的 #strong[3] 倍大。绝对数字也很能说明问题：1 万个线程只需要 100 兆字节的开销。如果应用程序要并发地做 1 万件事，100 兆字节可能是微不足道的。

#boxed(title: [更正])[
正如评论中指出的，只用 RSS 来比较 goroutine 与线程的内存用量是错误的。线程的簿记由内核用自己的数据结构来管理，所以并不是所有的开销都计入 RSS。相反，goroutine 由用户空间管理，RSS 确实把它计入在内。

特别是，1 万个使用默认栈大小的线程，大约需要 40 兆字节的页表来映射虚拟内存。
]

#divider

注意，用这个基准测试来比较线程与 goroutine 的性能是错误的。这个工作负载对测量绝对的内存开销有代表性，但对时间开销没有代表性。

话虽如此，可以解释为什么线程需要 21 秒的 CPU 时间，而 goroutine 只需要 14 秒。Go 运行时为每个 CPU 核心启动一个线程，并尽力把每个 goroutine 固定在特定的线程（进而固定在特定的 CPU）上。线程默认会在 CPU 之间迁移，这带来同步开销。以轮转方式把线程钉定到各个核心上，就消除了这种开销：

```console
$ cargo build --release && ./t ./target/release/main --pin-to-core
    Finished release [optimized] target(s) in 0.00s
real 10.36s
user 3.01s
sys  9.08s
rss  94856k
```

现在，总的 CPU 时间大致相同，但分布不同。在这个工作负载上，goroutine 调度器在用户空间花费的周期数，与线程调度器在内核中花费的大致相同。

基准测试的代码在这里：#link("https://github.com/matklad/10k_linux_threads")[matklad/10k\_linux\_threads]。
