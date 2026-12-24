#import "../common.typ": *

= 异常与结构化并发 <matklad-exceptions-in-structured-concurrency>

#note[原文：#link("https://matklad.github.io/2018/07/24/exceptions-in-structured-concurrency.html")[Exceptions vs Structured Concurrency]，2018 年 7 月 24 日发布。]

本文一部分是针对 #link("https://github.com/vorner/")[\@vorner] 那篇很棒的 #link("https://vorner.github.io/2018/07/22/dont_panic.html")[don’t panic] 轻度发作的 #link("https://xkcd.com/386/")[xkcd:\//386]（是的，我这里现在是凌晨两点），一部分是在结构化并发的框架下讨论错误处理；结构化并发最近由 #link("https://github.com/njsmith/")[\@njsmith] 推广开来。

== panic

\@vorner 在那篇文章中论证说，栈展开（unwinding）有时可能弊大于利：它可能破坏某些 unsafe 的不变式，可能越过 FFI 边界，也可能使应用程序进入不可能的状态。我完全同意，这些确实都是 panic 的重大危险。

然而，我认为对大多数情形来说，干脆禁用栈展开、使用 `panic = "abort"`，并不是解决问题的正确办法。许多程序是以一系列请求和响应（往往是隐含的）的方式工作的，我主张，对这种模式来说，能够从容地处理请求中的 bug 是可取的。

我花了不少时间开发一个 #link("https://github.com/intellij-rust/intellij-rust")[IDE]，而 IDE 也是基于请求和响应的，尽管乍看之下未必明显：

- 用户输入一个字符，IDE 更新其内部数据结构；
- 用户请求补全，IDE 对数据作一些计算并给出结果。

IDE 很庞大，特性极多，所以不可避免地，某个不太重要的 lint 检查会在某个特定的项目中，在某处特定的宏调用上，因下标越界而失败。为此杀掉整个 IDE 进程，肯定是糟糕的用户体验。而仅仅弹出一个非模态的提示“出了点问题，要提交 bug 报告吗？”，通常只是小小的烦扰：错误更多地出现在为数众多的“附加”特性中，较小的核心往往更正确。

我确实认为，这种“显示错误信息，然后继续往前走”的模式适用于相当多的应用程序。当然，即便如此，代码中的 bug 理论上仍可能有可怕的后果，但在实践中，下面几点会减轻其影响：

- 大多数请求是只读的，不会破坏数据。

- 写请求的底层实现通常具有相对来说没什么 bug 的事务语义，所以，写请求中导致事务中止的 bug 也不会破坏数据。

- 大多数应用程序都有某种备份或撤销功能，即使某个 bug 导致提交了无效的数据，用户往往也能恢复到良好的状态（当然，这只适用于相对不太重要的数据）。

不过，\@vorner 指出了栈展开的一个非常有意思的具体问题，我觉得我们真的应该设法更好地解决它：如果有一堆线程在运行，其中一个着了火，会怎么样？结果往往是没什么特别的事发生：可能又有几个线程因中毒的互斥锁和关闭的通道而死掉，但其他线程可能继续运行，于是应用程序会以半死不活的状态无限期地存在下去。

== 结构化并发

说到这里，有些读者可能正在心里大喊“Erlang！”：

#pic(image("figures/PPerlang.png", alt: "杀掉我的一个进程，我只会变得更强"))

#strong[来源：#link("http://leftoversalad.com/c/015_programmingpeople/")]

你说得对！Erlang，尤其是 OTP 的各种 behavior，很擅长大规模地管理错误。不过，如果想要的只是一个操作系统线程，那么完整的 actor 系统也许就是杀鸡用牛刀了。

如果你还没读过那篇讲#link("https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/")[结构化并发]的文章，请备好零食，泡上足够的咖啡或茶，一定要去读。这个模式的要旨是避免“发射后不管”的并发：

```rust
use std::thread;

fn unstructured() {
    thread::spawn(|| {
        do_stuff()
    });
    // 线程“泄漏”到了 `unstructured` 函数之外
}
```

相反，每个线程都应当局限在某个词法作用域之内，绝不逃逸：

```rust
extern crate crossbeam;

fn structured() {
    crossbeam::scope(|scope| {
        scope.spawn(|| {
            do_stuff()
        })
    });
    // 到这里，线程已经结束，并且已经 join。
}
```

这样组织的好处是，所有线程形成一棵树，你因而有更强的控制力，因为你确切地知道哪些部分是顺序的，哪些部分是并发的。并发的范围是显式的。

== panic 与结构化并发

如果把结构化并发与栈展开结合起来，就会遇到一个非常非常有意思的 API 设计问题。下面的程序应该有怎样的行为？

```rust
fn everything_is_terrible() {
    crossbeam::scope(|scope| {
        scope.spawn(|| do_work());
        scope.spawn(|| panic!("this hurts"));
    });
}
```

对 `crossbeam` 来说，由于内存安全这个乏味的要求，其实没有多少选择。不过，我们暂且假装这是一门有垃圾回收的语言。

于是，在同一个作用域中有两个并发的线程，一个正在运行，另一个很不幸，已经死了。

最显而易见的选择，是等待正在运行的线程结束（我们不想让它逃出作用域），然后在作用域出口处重新抛出 panic。这种做法的问题在于，从 panic 产生的那一刻到它得以传播，间隔的时间可能是无界的。

这不是理论上的担忧：前些时候，我的一位朋友调试一个 Python 机器学习程序，经历颇为奇妙。这个程序要处理大量数据，所以为了加快速度，它把数据分区，并为每个分区启动一个线程（实际的处理在原生代码中，因此避开了 GIL）：

```python
with ThreadPoolExecutor() as executor:
    futures = []
    for task_type, hosts in reversed(tasks):
        for task_id, _host in enumerate(hosts):
            futures.append(
                executor.submit(func, task_type, task_id))

    # 重新抛出异常。
    for future in as_completed(futures):
        future.result()
```

观察到的行为是：一个线程死了，却没有在任何地方打印出异常或栈踪迹。这是因为 `executor` 在传播异常之前，要等待其他所有线程。严格说来，异常并没有丢失，但实际上得等上好几个小时才能看到它！

Trio 库对这种策略作了#link("https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/#automated-error-propagation-works")[有意思的改进]：作用域中的一个任务失败时，其他所有任务立即被取消，然后再等待它们。我想这对 Trio 应该很合适，因为它对取消有一等的支持；#emph[任何]异步操作都是取消点。所以所有子任务都会及时取消，不过，如果有某些病态的情形会使异常的传播延迟，我也不会感到意外。

可惜，这种办法不适用于原生线程，因为根本没有合适的取消点。我也不知道有什么可行的办法 :(

我有一个模糊的想法，灵感来自 Unix 对孤儿进程的处理：如果作用域中有一个线程死了，作用域就立即拆除，所有仍在运行的线程都附着到抛出的值上。任何人想处理这个失败，都#emph[必须]先等待所有附着的线程结束。这样，最初的 panic 和所有进行中的线程就可以一直传播到最顶层的 `init` 作用域，然后由它或者等待所有子线程、尝试干净地退出，或者执行 `process::abort`。

然而，这种向父级附着的做法，违反了“线程绝不离开其原来的作用域”这一性质。crossbeam 的内存安全依赖于这一性质，所以，对共享栈上数据的线程来说，这种做法根本不适用。

现在已经凌晨四点了，我真的该收尾了 :) 那么，来一道挑战：设计一个基于操作系统原生线程的、支持有作用域并发的 Rust 库，要求它

- 绝不丢失任何线程或 panic；
- 立即传播 panic；
- 允许（可选？）在线程之间共享栈上的数据。

讨论见 #link("https://www.reddit.com/r/rust/comments/91d0u2/blog_post_exceptions_versus_structured_concurrency/")[r/rust]。
