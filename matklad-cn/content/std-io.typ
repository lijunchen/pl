#import "../common.typ": *

= STD 不一定要抽象操作系统 IO <matklad-std-io>

#note[原文：#link("https://matklad.github.io/2024/08/12/std-io.html")[STD Doesn't Have to Abstract OS IO]，2024 年 8 月 12 日发布。]

一篇短文，讲什么应当放进语言的标准库，什么留给第三方库来实现！

归根结底，这里起决定作用的通常是数量。如果某样东西必须只有一个，它就放进 std。如果必须允许有许多个，那就最好由第三方库来处理。这也是物理上的约束：标准库只有#emph[一个]，人人都用同一个；而第三方库有许多不同的，还可以同时使用。

所以，直到不久以前，关于什么应当放进 stdlib，我的经验法则大致是这样的：

+ 如果它是词汇类型，会出现在不同库的 API 中，就应当放进 stdlib。
+ 如果操作系统提供某种 IO 设施，它是对这种设施的跨平台抽象，而且大多数操作系统之间有合理的公共子集，就应当放进 stdlib。
+ 如果它有一种显而易见的实现方式，就可以放进 stdlib。

所以，例如 #link("https://doc.rust-lang.org/stable/std/vec/struct.Vec.html")[`Vec`] 应当放进标准库，因为所有#emph[其他]库都会在接口处使用 vector。

而 #link("https://docs.rs/lazy_static/1.5.0/lazy_static/macro.lazy_static.html")[`lazy_static`] 则不应当：虽然经常需要它，但它#emph[不是]接口处的词汇类型。

但把 #link("https://docs.rs/once_cell/1.19.0/once_cell/sync/struct.OnceCell.html")[`OnceCell`] 放进 `std` 是可以接受的：它虽然也不是词汇类型，但与 `lazy_static` 不同，它的 API 显然已经接近最优，没有多少别的好做法。

但对第二条，即关于文件 IO 或 TCP 套接字之类的设施，我改变了看法。我以前#emph[一直]觉得，标准库非有这些东西不可。现在我认为不一定！

以随机性为例。不是伪随机数生成器那种，用来让游戏更有趣的，而是密码学安全的那种，用来生成 SSH 密钥对的。这种随机性最终来自硬件，所以必须与操作系统打交道，必须作 IO。这不折不扣就是第 2 条。而 Rust 在这里是个有意思的案例：它没有在 std 中提供这种抽象，尽管 std 自己其实也需要它！但事实证明，在实践中这基本上不是问题：第三方 crate `getrandom` 接下了这份工作，它为各个平台特有的 API 编写了所有的绑定，用大量条件编译把差别掩盖起来，提供了漂亮的跨平台 API。

所以，凡是可以包装的 IO API，std 都必须包装，#emph[并没有]这样的要求。#emph[如果]语言允许普通代码（而不只是享有编译器特权的代码）对原始的操作系统 API 作一等的绑定（Rust 当然允许），这就#emph[可以]由库的生态系统来处理。

所以，就连文件和套接字这样的东西，也留给社区去试验，也许并不算太离谱？从某种意义上说，async 那边反正已经这样了。

#divider

澄清一下，我仍然认为 Rust #emph[应当]提供绑定，来获取操作系统的密码学随机性，并且非常高兴看到这方面最近有了动静。但我这样想的理由变了。它涉及操作系统特有的 API，这件事本身，我不再觉得有多重要。不过，它差不多只有#link("https://fuchsia.dev/reference/syscalls/cprng_draw")[一种正确的做法]，这仍然是事实。
