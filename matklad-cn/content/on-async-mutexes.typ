#import "../common.typ": *

= 谈异步互斥锁 <matklad-on-async-mutexes>

#note[原文：#link("https://matklad.github.io/2025/11/04/on-async-mutexes.html")[On Async Mutexes]，2025 年 11 月 4 日发布。]

一篇短札，讲的是我今天注意到的一处矛盾或混乱，它就在我自己关于语言设计的信念之中。

有一种并发编程，把所有任务都放在单个线程上轮流执行。人们常说，它的一大好处是不再需要互斥锁：任何时刻都只有一个函数在执行，所以不可能有数据竞争。

对此，标准的反驳是，互斥是逻辑本身的性质，而不是运行时的性质。如果某段代码相对于其他一切并发的东西必须原子地执行，就必须在源代码中这样标注。如果在应当是原子的代码中间不小心加上 `.await`，仍可能引入逻辑上的竞争。而编程时，你一直都在添加新的 `.await`！

我觉得这个论点有道理，由此推出的结论也有道理。既然无论如何都要标注哪些代码是原子的，那就不妨一路走到 Kotlin 风格的显式 async、隐式 await。

我今天意识到的矛盾是，过去几年中，我一直在做的系统，恰恰依靠单个线程所带来的隐式互斥，它就是 TigerBeetle！以压实（compaction）为例，这段代码负责重写磁盘上的数据，让它更小而不改变逻辑内容。压实期间，TigerBeetle 会调度#emph[大量]并发的磁盘读取、磁盘写入和 CPU 侧的归并。下面是一个普通的回调函数：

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

磁盘读取完成时，就运行这段代码（#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.63/src/lsm/compaction.zig#L1857-L1870")[源代码]），它会修改 `*Compaction`，即所有未完成的 IO 所共享的状态。绝对不能有其他 IO 的完成回调并发地修改它，特别是在 `compaction_dispatch` 这个#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.63/src/lsm/compaction.zig#L1015-L1269")[庞然大物般的函数]内部。

如果把“互斥要显式”这条规则用在这段代码上，就得把整个 `Compaction` 放进互斥锁，每个回调函数都得以加锁/解锁开始。而 TigerBeetle 远不止压实！虽然#emph[某些]回调函数多半可以彼此并发地执行，但具体是哪些，会随时间改变。例如，一旦我们让压实与执行重叠进行，两者就会同时使用我们的 GridCache（缓冲区管理器）。所以，显式加锁最后多半会变成，整个状态只有一把全局锁，任何回调函数运行时都一直持有它。到了这一步，不如把加锁往上提到事件循环，于是我们又回到了隐式加锁的 API！

== 观察

这似乎是#link("https://matklad.github.io/2021/04/26/concurrent-expression-problem.html")[构造并发程序的两种范式]的又一个例子。关于 async/await 的讨论，通常以 CSP 编程风格为前提：定义一组并发的执行线程，各线程大体上相互独立，只共享少量数据。TigerBeetle 则是以状态机/actor 的风格编写的，中心是大量的共享状态，它对 IO 事件作出反应，一步一步地演化（TigerBeetle 中只有一个“actor”）。此外，TigerBeetle 使用手工的回调函数，而不是 async/await 语法，所以不大会发生在临界区中间插入 `.await` 的事。要引入任何新的并发，都得写一个显式命名的 continuation 函数，而每个 continuation（回调函数）一般都以一批断言开头，来确定当前的状态，并确保从最初调度 IO 以来，情况没有发生太大的变化。有时，回调函数也可能像 `compaction_dispatch` 那样，对世界的状态完全不作任何假设，而是从头开始，穷尽地分情形讨论。
