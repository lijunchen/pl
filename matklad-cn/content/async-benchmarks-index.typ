#import "../common.typ": *

= 异步基准测试索引 <matklad-async-benchmarks-index>

#note[原文：#link("https://matklad.github.io/2021/03/22/async-benchmarks-index.html")[Async Benchmarks Index]，2021 年 3 月 22 日发布。]

我不明白，在典型的基于 HTTP 的 Web 应用中采用“异步”编程，性能究竟会怎样。假设我们有一个使用关系数据库的 CRUD 应用，典型的请求会对数据库作 N 次查询，并在网络上传输 M 个字节。与“线程”方案相比，“异步”方案会快多少或慢多少（会差几个数量级吗）？

在这篇#emph[持续更新的]文章中，我收集一些基准测试，希望有助于弄清这个问题以及相关的问题。注意，我肯定不是做这件事的合适人选，所以，如果有更好的资料，我会很乐意直接用它。欢迎#link("https://github.com/matklad/matklad.github.io/edit/master/_posts/2021-03-22-async-benchmarks-index.adoc")[提交 pull request]，附上基准测试！每个基准测试都会加进来，但有些可能会归入落选部分。

我想了解几种执行模型之间的差别，不论用什么程序设计语言：

/ 线程: 老牌的 POSIX 线程，即现代 Linux 所实现的那种。

/ 有栈协程: M:N 线程模型，它提供与线程相同的编程模型，但实现方式是让多个用户空间的协程共用一个操作系统级线程。最突出的例子是 Go。

/ 无栈协程: 在这种模型中，每个并发计算都用一个固定大小的状态机来表示，它对事件作出反应。这种模型常用 `async / await` 语法，以标准的控制流构造来描述和组合状态机。

/ 协作式调度的线程: 这个模型大体上还是设想：在操作系统线程之外，再加一个原语，用来在同一进程的两个线程之间直接切换。Linux 上没有实现它（早期为此所作的一些工作，见#link("https://www.youtube.com/watch?v=KXuZi9aeGTw")[这份演示文稿]）。Windows 上以“纤程”（fiber）之名实现了它。

我还对 Rust 的无栈协程的具体实现感兴趣。

== 基准测试

/ #link("https\://github.com/jimblandy/context-switch"): 这是一项微基准测试，比较线程与 Rust 所实现的无栈协程的基本操作的成本。结论：

  - 创建线程慢一个数量级。
  - 线程使用的内存多一个数量级。
  - 与 IO 有关的上下文切换所花的时间相同。
  - #emph[如果]把线程钉定在一个核心上，线程之间的上下文切换（向通道发送）所花的时间相同。这让我感到意外。我本以为，不论是有栈协程还是无栈协程，向通道发送都会高效得多。
  - 如果不钉定，线程之间的上下文切换会慢一个数量级。
  - 线程很快就会碰到内存以外的资源限制（很难启动超过 5 万个线程）。

/ #link("https\://github.com/jkarneges/rust-async-bench"): 一项微基准测试，把 Rust 的无栈协程实现与手工编写的状态机相比较。结果表明，Rust 的 async/await 并不是零成本的，纯开销大约是 4 倍。不过绝对数字仍然很低，哪怕只加上一次系统调用，差别就缩小到只有 10%。

/ #link("https\://matklad.github.io/2021/03/12/goroutines-are-not-significantly-smaller-than-threads.html"): 这是一项微基准测试，只比较线程与 Go 所实现的有栈协程的内存开销。线程要大“几倍”，但不是大“几个数量级”。

/ #link("https\://calpaterson.com/async-python-is-not-faster.html"): 一项宏基准测试，比较许多不同的 Python Web 框架。结论是 `async` 在延迟和吞吐量上都更差。注意两件重要的事。#emph[第一]，服务器运行在反向代理（nginx）之后，这极大地改变了服务器所看到的 IO 模式。#emph[第二]，Python 不是最快的语言，所以吞吐量大致与技术栈中 C 代码的数量相关。

  还有#link("https://blog.miguelgrinberg.com/post/ignore-all-web-performance-benchmarks-including-this-one")[一篇反驳文章]。

== 落选的基准测试

/ #link("https\://matej.laitl.cz/bench-actix-rocket/"): 这是一项宏基准测试，比较同步与异步的 Rust Web 服务器的性能。这正是我想看到的那种基准测试，而且分析得格外好。可惜，分析中有很大一部分是在与尚未发布的软件版本较劲，绕开各种 bug，所以我信不过其结果的代表性。

/ #link("https\://www.techempower.com/benchmarks/"): 这是一项伪装成宏基准测试的微基准测试。代码为一项非常具体的任务作了过度的优化，我认为其结果很难推广到现实世界的应用程序。同时，它缺乏分析，任务本身又是“宏观”规模的，读者很难借此建立思维模型，来解释所观察到的性能。

/ #link("https\://inside.java/2020/08/07/loom-performance"): 这其实恰恰与基准测试相反。这篇文章从理论上很好地概述了异步为什么可能提高性能。可惜，一说到实践，它就掉链子了：

  #quote(block: true)[
  数百万个用户态线程，而不是操作系统所能支持的区区数千个。
  ]

  操作系统线程的限制因素究竟是什么？
