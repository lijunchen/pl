#import "../common.typ": *

= 谈异步互斥锁 <matklad-on-async-mutexes>

#note[原文：#link("https://matklad.github.io/2025/11/04/on-async-mutexes.html")[On Async Mutexes]，2025 年 11 月 4 日发布。]

一篇短札，讲的是我今天注意到的、自己关于语言设计的信念中的矛盾或混乱。

在单个线程上多路复用的并发编程，一项受到吹捧的好处是，互斥锁变得没有必要。由于在任何时刻都只有一个函数在执行，不可能有数据竞争。

对这个论点的标准反驳是，互斥是逻辑本身的性质，而不是运行时的性质。如果某个代码片段相对于其他一切并发的东西都必须原子地执行，就必须在源代码中这样标注。在应当是原子的代码中间意外地加上 `.await`，仍可能引入逻辑上的竞争。而在编程时，你一直都在添加新的 `.await`！

这个论点在我看来有道理，它在逻辑上的结论也是如此。既然无论如何都想标注代码的原子段，就有理由一路走到 Kotlin 风格的显式 async、隐式 await。

我今天意识到的矛盾是，过去几年中，我一直在做的系统就建立在由单个线程提供的隐式互斥之上，它就是 TigerBeetle！考虑压实（compaction），这段代码负责重写磁盘上的数据，使之更小而不改变其逻辑内容。在压实期间，TigerBeetle 会调度#emph[大量]并发的磁盘读取、磁盘写入和 CPU 侧的归并。下面是一个普通的回调函数：

```zig
fn read_value_block_callback(
    grid_read: *Grid.Read,
    value_block: BlockPtrConst,
) void {
    const read: *ResourcePool.BlockRead =
        @fieldParentPtr("grid_read", grid_read);
    const compaction: *Compaction = read.parent(Compaction);

    const block = read.block;
    compaction.pool.?.reads.release(read);

    assert(block.stage == .read_value_block);
    stdx.copy_disjoint(.exact, u8, block.ptr, value_block);
    block.stage = .read_value_block_done;
    compaction.counters.in +=
        Table.value_block_values_used(block.ptr).len;
    compaction.compaction_dispatch();
}
```

这是磁盘读取完成时运行的代码（#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.63/src/lsm/compaction.zig#L1857-L1870")[源代码]），它修改 `*Compaction`，即所有未完成的 IO 所共享的状态。绝对不能有其他 IO 完成事件并发地修改压实，特别是在 `compaction_dispatch` 这个#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.63/src/lsm/compaction.zig#L1015-L1269")[庞然大物般的函数]内部。

把“使互斥成为显式的”这条规则应用于这段代码，就意味着需要把整个 `Compaction` 包装在互斥锁中，并且每个回调函数都需要以一对加锁/解锁开始。而 TigerBeetle 远不止压实！虽然#emph[某些]回调函数对多半可以相对于彼此并发地执行，但这会随时间改变。例如，一旦我们开始使压实与执行重叠，两者就会同时使用我们的 GridCache（缓冲区管理器）。所以，显式加锁多半会趋向于在整个状态周围只有单个全局锁，在任何回调函数的持续期间都持有它。到了这时，就有理由把获取锁往上推到事件循环，于是我们又回到了隐式加锁的 API！

== 观察

这似乎是#link("https://matklad.github.io/2021/04/26/concurrent-expression-problem.html")[构造并发程序的两种范式]的又一个例子。关于 async/await 的讨论通常以 CSP 编程风格为前提，在这种风格中，定义一组并发的执行线程，各线程大体上相互独立，只共享少量数据。TigerBeetle 是以状态机/actor 的风格编写的，其焦点是大量的共享状态，它对 IO 事件作出反应，以离散的步骤演化（TigerBeetle 中只有一个“actor”）。此外，TigerBeetle 使用手工的回调函数而不是 async/await 语法，所以不太会发生在临界区中间插入 `.await` 的事。任何新的并发都要求引入显式命名的 continuation 函数，而每个 continuation（回调函数）一般都以一批断言开头，以钉住当前的状态，并确保从最初调度 IO 以来，基础没有发生太大的变动。或者，就像 `compaction_dispatch` 那样，回调函数有时完全不对世界的状态作任何假设，而是从头开始作穷尽的情形分析。
