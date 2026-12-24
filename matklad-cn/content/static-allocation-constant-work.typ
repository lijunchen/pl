#import "../common.typ": *

= 静态分配，恒定工作量 <matklad-static-allocation-constant-work>

#note[原文：#link("https://matklad.github.io/2026/09/02/static-allocation-constant-work.html")[Static Allocation, Constant Work]，2026 年 9 月 2 日发布。]

有人来信说：

#quote(block: true)[
#link("https://matklad.github.io/2026/07/20/memory-safety-hardest-problem.html")[#emph[内存安全最难的问题]]说出了我遇到过却说不清楚的东西。你举的例子是，一个指针指向联合的某个变体，写入另一个变体之后，指针仍然存活，于是，带类型的存活指针所读取的字节，其实已经属于别的东西了。

去年，我写了一个限价订单撮合引擎，其中有一个释放后使用的 bug 上了线：订单取消之后归还给池，却仍然链接在自己的价位中，所以，下一次分配把那块内存给了新的订单，而过时的链接还是能找到它。我当时把它归结为“我对生命周期粗心大意”。

读了你的文章，我不确定是不是这么回事了。会回收利用的池，看起来就像带标签联合，标签是“现在住在这个槽里的，是哪一代对象”，而类型系统中没有任何东西来跟踪它。这样理解对吗？还是说，池的情形确实更容易，因为分代下标真的解决了问题，而联合却没有对应的办法？
]

是的，对象池是值得思考的有意思的情形，因为它能说清#emph[内存]安全与更一般的正确性是什么关系。

#emph[第一]，假设不使用对象池，直接对订单对象作 `malloc` 和 `free`。这时，释放后使用这个逻辑错误，就变成物理上的类型混淆，很容易导致任意代码执行之类。如果两个#emph[类型]不同的对象占用同一块内存，那么一个对象中由用户控制的整数，可能就是另一个对象中的函数指针：这就是可以利用的 `goto` 原语

如果引入对象池，用一个列表存储类型 `T` 的“死”对象，又会怎样？逻辑上的释放后使用仍然可能发生，但物理上的后果不同了：同一块内存仍然有多个别名，但没有类型混淆。摆弄一个整数，不一定就能改变函数指针，除非还碰上那种困难的情形，即对象中内联地存储着枚举。假设没有碰上，那么行为就是完全有定义的、确定性的，哪怕你对结果不满意。

由此可以想到一种有意思的办法来加固代码，我是从 #link("https://fil-c.org/meet_fil")[Fil] 那里学到的。#emph[如果]分配函数是有类型的（它接受 comptime 参数 `T`，或者运行时的类型见证，而不是抹去了类型、只在运行时才知道的大小和对齐），那么分配器就可以在内部按类型划分出不同的池。它的内存效率会稍低一些，因为类型 `U` 的对象释放的内存，不能重用于类型 `T` 的对象，但开销多半很小（罕见的对象类型无关紧要，常见的对象类型在类型内部就会大量重用）。内存局部性甚至可能更好，#emph[而且]大部分类型混淆都解决了。同样，内联的枚举会破坏它，但有趣的是，如果枚举的变体总是在堆上分配，就又行得通了。Fil-C 不能使用这个办法，因为 C 的分配器接口是无类型的，但别人可以 :P

但这些都是纸上谈兵。怎样才能避免这些 bug？分代下标是流行的疗法，但我从来没有用过，说不出什么新见解。我想分享的是另外两个技巧，来自 #link("https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md")[TigerStyle]。订单撮合引擎是什么，我只有模糊的了解，但我猜这些技巧也许用得上

== 静态分配

第一个是：

#quote(block: true)[
初始化之后不再动态分配内存
]

#display[#link("https://www.youtube.com/watch?v=GRJtYwneG2Q&t=1823s")]

这就是把池的想法推到底。我们在启动时指定，最多愿意处理多少订单，此后永不超过。所以，程序可以这样启动

```console
$ order-engine --orders-max=1_000_000
```

而它的 `main` 函数开头会有这样一行：

```zig
const orders: []Order = try gpa.alloc(Order, cli_args.orders_max);
```

如果在运行时，请求超过了 `orders_max`，多出来的就拒绝。有人也许会反对：“万一我还有空闲内存，可以再容纳一个订单呢？至少试一试不好吗？”

我会反问：“那么，万一没有呢？”系统如果#emph[没有]严格的限制，满负荷运行时就会灾难性地失败。只要再多分配一个 `Order`，内核的 OOM killer 就可能终止整个订单撮合引擎，把另外一百万个订单也丢掉，或者更妙，把监督进程杀掉，让你连重启都做不到。

静态分配让你安心。如果内存不够，系统可能根本启动不了，但只要启动了，就可以放心，它会从容地应付过载，在你去准备更强大的机器时，继续提供服务。

== 恒定工作量

订单的切片拿来之后，怎么用呢？一种做法是执行 #display[`@memset(orders, undefined)`，]再把切片交给池，用位集来跟踪空闲的对象：

```zig
const OrderPool = struct {
    orders: []Order,
    free: DynamicBitSet,

    fn acquire(pool: *OrderPool) ?*Order { ... }
    fn release(pool: *OrderPool, order: *Order) { ... }
};
```

或者用空闲列表：

```zig
const OrderPool = struct {
    orders: []union {
        order: Order,
        next_free: ?u32,
    },
    first_free: ?u32,
};
```

但还有另一种做法。不去想订单数目的上限，而是引入一种什么都不做的中性订单，让系统中#emph[总是]有固定数目的订单：

```zig
const Order = {
    id: u128,
    price: u32,
    count: u32,

    tag: enum { bid, ask, reserved },

    pub const reserved: Order = .{
        .id = 0,
        .price = 0,
        .count = 0,
        .tag = .reserved,
    };
};
```

于是，初始化就变成 #display[`@memset(orders, .reserved)`。]

这样做，一个好处是思路更清楚：不再考虑创建和销毁订单，订单只是按照“订单数目守恒定律”在系统中流转。如果总是既要注意订单去了哪里，又要注意它来自哪里，就更不容易丢失订单的踪迹。你要为每一#emph[对]状态明确地写出转移函数，这样就更容易穷尽地枚举所有情形。而且，你会处处断言，状态就是预期的那个，等于又检查了一遍（然后用确定性模拟测试来检验这些断言）。

另一个好处是，代码更简单，也更可预测。不再需要另外跟踪“存活”的订单，总是遍历全部订单，遇到保留的就什么也不做。这感觉很浪费：订单少的时候，代码不是应当运行得更快吗？但请这样想：事先指定了订单的上限，就等于承诺能处理这么多。#emph[如果]活跃订单真的达到了上限，系统的性能可以接受吗？如果不可以，那就是 bug！到达上限时，灰色故障（系统慢到无法使用）也是一种失败。

负载最大时，不使用下标，性能反而更好。这样的代码

```zig
for (orders) |order| {
    process(order)
}
```

比下面这样的更容易由编译器作向量化，也更容易由 CPU 缓存预取：

```zig
for (orders_active) |order_index| {
    const order = orders[order_index];
    process(order);
}
```

与静态分配类似，#emph[恒定工作量]原则让你对性能放心。不论负载如何，P100 延迟都保持平稳。如果性能不足，系统上线时就会发现，不必等到黑色星期五值班的时候。

在 TigerBeetle，我们在小处也应用这种模式。写查找循环时，通常会提早返回：

```zig
const item = for (items) |item| {
    if (predicate(item)) break item;
} else null;
```

而我们有时不这样写，让循环走完全程，并额外断言相符的项是#emph[唯一的]：

#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.17.9/src/vsr/grid.zig#L715-L725")

#divider

与往常一样，这是值得收入武器库的#emph[一种]技巧，但不是包治编程百病的良方。
