#import "../common.typ": *

= “标量 select”反模式 <matklad-scalar-select-aniti-pattern>

#note[原文：#link("https://matklad.github.io/2025/05/14/scalar-select-aniti-pattern.html")[Scalar Select Anti-Pattern]，2025 年 5 月 14 日发布。]

我写过不少有状态的服务，一开始都是以事件循环为核心：

```python
async for event in events_incoming:
    await process(event)
```

每一次，我后来都不得不重构这个循环。例如，直接促成本文的，就是这个 #link("https://github.com/tigerbeetle/tigerbeetle/pull/2970")[TigerBeetle PR]。让我把这种重构写下来，好让自己下次从一开始就做对！

== 标量 select

假设我在为某种程序设计语言实现 LSP 服务器。事件主要有三个来源：

- 文件修改，来自用户输入代码或 git 操作，
- 来自客户端的请求（“给我补全建议！”），
- 在后台运行的编译作业的输出，包括错误信息之类。

“显而易见”的事件循环是这样的：

```python
events_incoming: Stream[Event] = merge(
    events_file_system,
    events_compiler,
    events_lsp,
)

async for event in events_incoming:
    await process(event)
```

这里的 `merge` 是一个运算符，它接受若干事件流，把它们合并为一个。这就是用高阶函数写成的

```rust
loop {
    select! {
        ...
    }
}
```

== 关键的观察

关键在于，事件流在进程之外，由外部的 IO 驱动。用户#emph[什么时候]打字，你其实不知道，也无法控制！

而 `process(event)` 需要时间。所以，处理完当前事件时，可能已经有好几个事件“就绪”了，就放在我们进程的地址空间中。我们的“标量 select”会随便挑一个，而这可能造成大量开销。

== 这意味着什么

处理前一个事件要花时间，等处理完，往往有多个事件同时可用。只要不忽略这个事实，就可以作以下几种具体的优化。

/ 优先级: 最容易想到的一种，就是选择处理事件的次序。就 LSP 的例子来说，如果既有代码补全请求，又有文件修改请求，就应当先处理文件修改。经验法则是，写优先于读，读优先于接受（新的客户端）。

/ 有选择的背压: 把优先级推到极端，可以决定完全不处理某一类请求，从而只对这种输入施加背压，其他输入则照常进行。

/ 消除: 看了后面的事件，往往就会发现，某个请求可以完全丢弃。例如，如果有一次文件修改替换了整个文本，之前的所有改动就都可以放心地丢掉。

/ 合并: 最后，即使请求不能完全消除，把好几个请求放在一起处理，往往也更高效。例如，如果有两个增量的文件修改事件（如“在偏移量 `92` 处插入 `'hello'`”），不妨先把它们合并为一个大的改动。LSP 服务器应用修改之后，会启动一个作业来计算诊断信息。如果有两个修改，就应当把两者都应用上去，再启动一个诊断作业。

== 一切都面向数据

一旦看清了问题（这是困难的部分），解决办法也就不出所料：#emph[永远要成批处理]，忘掉单数，#link("https://matklad.github.io/2023/11/15/push-ifs-up-and-fors-down.html")[把 `for` 往下推]，成为众多！

换句话说，标量 select 一次给出一个事件，我们要把它改成批量的，一次给出已经收到的所有事件。负载低时，每批只有一个事件。但负载越大，批也越大，所以我们的负载只会以亚线性的方式增加！

就像这样：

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

秘方是 `batch_stream` 函数，它等到至少有一个事件可用，然后把所有可用的事件都取出来：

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
