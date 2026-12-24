#import "../common.typ": *

= “标量 select”反模式 <matklad-scalar-select-aniti-pattern>

#note[原文：#link("https://matklad.github.io/2025/05/14/scalar-select-aniti-pattern.html")[Scalar Select Anti-Pattern]，2025 年 5 月 14 日发布。]

我写过不少有状态的服务，都是从以事件循环为核心开始的：

```python
async for event in events_incoming:
    await process(event)
```

每一次，我后来都不得不重构这个循环。例如，见促成本文的直接原因，即这个 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2970")[TigerBeetle PR]。让我把这种重构写下来，使自己下次从一开始就做对！

== 标量 select

假设我在为某种程序设计语言实现 LSP 服务器。会有三个主要的事件来源：

- 用户输入代码或 git 操作所引起的文件修改，
- 来自客户端的请求（“给我补全建议！”），
- 在后台运行的编译作业的输出，带有错误信息之类。

对这种情形，“显然的”事件循环设置是这样的：

```python
events_incoming: Stream[Event] = merge(
    events_file_system,
    events_compiler,
    events_lsp,
)

async for event in events_incoming:
    await process(event)
```

在这里，`merge` 是一个运算符，它接受若干事件流，并把它们合并为一个。这就是用高阶函数写成的

```rust
loop {
    select! {
        ...
    }
}
```

== 关键的观察

关键在于，事件流在进程之外，由外部的 IO 驱动。你其实不知道、也无法控制用户在#emph[什么时候]打字！

而 `process(event)` 需要时间。这意味着，在处理完当前事件时，可能有好几个事件已经“就绪”，已经放在我们进程的地址空间中。我们的“标量 select”会任意选取其中一个，而这可能造成大量开销。

== 影响

处理前一个事件引起了延迟，在这之后，会有多个事件同时可用。如果不忽略这个事实，就可以应用以下几种具体的优化。

/ 优先级: 最显然的一种，我们可以选取处理事件的次序。就 LSP 的例子来说，如果有代码补全请求和文件修改请求，就会想先处理文件修改。经验法则是，写入优先于读取，读取优先于接受（新的客户端）。

/ 有选择的背压: 作为优先级的极端形式，可以决定完全不处理特定种类的请求，从而对特定的输入施加背压，同时允许其他输入继续进行。

/ 消除: 取决于后续的事件，往往可以完全丢弃某个请求。例如，如果有一次文件修改完全替换了其文本，就可以安全地丢弃之前的所有改动。

/ 合并: 最后，即使不可能完全消除请求，同时处理好几个请求往往也更高效。例如，如果有两个增量的文件修改事件（如“在偏移量 `92` 处插入 `'hello'`”），先把它们合并为一个大的改动是合理的。LSP 服务器会在应用修改之后，启动计算诊断信息的作业。但如果有两个修改，我们想在启动单个诊断作业之前，把两者都应用上去。

== 一切都面向数据

一旦看清了问题（困难的部分），解决办法就如预期的那样：#emph[永远要成批处理]，忘掉单数，#link("https://matklad.github.io/2023/11/15/push-ifs-up-and-fors-down.html")[把 `for` 往下推]，成为众多！

换句话说，我们想把一次给出单个事件的标量 select，改成批量的，它给出已经收到的所有事件。在低负载下，得到的会是单元素的批。但随着负载的增加，批的大小会增长，使我们的负载以亚线性的方式增加！

所以，是像这样的东西：

```python
events_incoming: Stream[Event] = merge(
    events_file_system,
    events_compiler,
    events_lsp,
)

events_incoming_batched: Stream[List[Event]] =
    batch_stream(events_incoming)

async for event_batch in events_incoming_batched:
    batch: List[Event] = coalesce(event_batch)
    for event in batch:
        await process(event)
```

秘方是 `batch_stream` 函数，它等待至少一个事件可用，但会拉取所有可用的事件：

```python
async def batch_stream(
    stream: Stream[T]
) -> Stream[List[T]]:

    while True:
        event: T = await stream.next()
        batch: List[T] = [event]
        while event := stream.next_non_blocking():
            batch.append(event)
        yield batch
```

#divider

#display[传递消息#strong[们]时，永远要成批处理！]
