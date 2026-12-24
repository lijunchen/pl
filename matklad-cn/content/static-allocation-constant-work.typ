#import "../common.typ": *

= 静态分配，恒定工作量 <matklad-static-allocation-constant-work>

#note[原文：#link("https://matklad.github.io/2026/09/02/static-allocation-constant-work.html")[Static Allocation, Constant Work]，2026 年 9 月 2 日发布。]

答复这封电子邮件：

#quote(block: true)[
#link("https://matklad.github.io/2026/07/20/memory-safety-hardest-problem.html")[#emph[内存安全最难的问题]]说出了我遇到过却无法言明的东西。你举的例子是，指向联合的一个变体的指针，在写入另一个变体之后仍然存活，于是存活的有类型指针最后会读取现在已属于其他东西的字节。

去年，我写了一个限价订单撮合引擎，并交付了一个释放后使用的 bug：把已取消的订单归还给池时，它仍链接在自己的价位中，所以下一次分配把那块内存给了新的订单，而过时的链接继续能够解析。我当时把它归入“我对生命周期粗心大意”。

读了你的文章之后，我不确定是否真是如此。回收利用的池看起来像带标签联合，其标签是“目前是哪一代对象住在这个槽中”，而类型系统中没有任何东西跟踪它。这种解读公平吗？还是说，池的情形确实更容易，因为分代下标真的解决了它，而联合的情形没有等价物？
]

是的，对象池是值得思考的有意思的情形，因为它澄清了#emph[内存]安全与更一般的正确性之间的关系。

#emph[第一]，考虑不使用对象池，而对订单对象作 `malloc` 和 `free` 的情形。在这种情形，释放后使用的逻辑错误变成物理上的类型混淆，很容易导致任意代码执行之类。如果两个#emph[类型]不同的对象共用同一个内存位置，那么一个对象中由用户控制的整数，可能就是另一个对象中的函数指针：这就是可以利用的 `goto` 原语

现在，如果引入对象池，它存储由类型 `T` 的“死”对象构成的列表，会发生什么？逻辑上的释放后使用仍有可能，但其物理效果现在不同了：仍然有内存的别名，但没有类型混淆。你不一定能通过摆弄整数来改变函数指针，除非还遇到了困难的情形，即所讨论的对象存储着内联的枚举。假设没有发生这种情形，得到的就是有完美定义的确定性行为，即使你对结果不满意。

这提示了一种有意思的加固代码的解决办法，我是从 #link("https://fil-c.org/meet_fil")[Fil] 那里学到的。#emph[如果]分配函数是有类型的（它接受 `T` 作为 comptime 参数或运行时的类型见证，而不是运行时的、类型抹去的大小和对齐），就可以编写在内部使用按类型隔离的池的分配器。它的内存效率会稍低一些，因为分配器不能把类型 `U` 的对象释放的内存重用于类型 `T` 的对象，但内存开销多半很小（罕见的对象类型无关紧要，常见的对象类型会有大量的类型内重用），在内存局部性方面甚至可能有所收获，#emph[并且]解决了大部分类型混淆。同样，内联的枚举会破坏它，但有趣的是，如果总是在堆上分配枚举的变体，它就又行得通了。Fil-C 不能使用它，因为 C 的分配器的接口是无类型的，但其他人可以 :P

但这是学究式的。怎样避免这些 bug？分代下标是流行的疗法，但我从来没有用过，所以对这种模式没有什么超出常识的洞见。我想分享另外两个来自 #link("https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md")[TigerStyle] 的技巧。对订单撮合引擎是什么，我只有模糊的了解，但我猜这些技巧也许会有所帮助

== 静态分配

第一个是：

#quote(block: true)[
初始化之后不作动态内存分配
]

#display[#link("https://www.youtube.com/watch?v=GRJtYwneG2Q&t=1823s")]

这就是池的想法，推到了逻辑上的结论。我们在启动时指定愿意处理的订单的最大数目，并且从不超过它。所以，可以这样启动程序

```console
$ order-engine --orders-max=1_000_000
```

而它的 `main` 函数的最初几行之一会是：

```zig
const orders: []Order = try gpa.alloc(Order, cli_args.orders_max);
```

如果在运行时，进来的请求超过 `orders_max`，就拒绝多余的请求。有人也许会反对：“但如果我其实有一些空闲内存，可以再容纳一个订单呢？至少试着处理它，不是好主意吗？”

我的反驳会是：“那么，如果没有呢？”#emph[没有]严格限制的系统，在满负荷运行时会灾难性地失败。只要再试图分配一个 `Order`，就可能导致内核的 OOM killer 终止整个订单撮合引擎，丢失另外一百万个订单，或者更妙的是，杀掉监督进程，使你甚至不能重启。

静态分配使你安心。如果没有足够的内存，系统可能启动失败，但如果它确实启动了，就可以放心，它会优雅地处理过载，在你部署更强大的机器时继续提供服务。

== 恒定工作量

你会怎样处理订单的切片？一种做法是执行 #display[`@memset(orders, undefined)`]并把切片交给池，它用位集来跟踪空闲的对象：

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

但还有另一种做法。与其考虑订单数目的限制，不如引入空操作的中性订单，把系统设计为#emph[总是]有固定数目的订单：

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

这里的一个好处是认知上的，不再以创建和销毁订单来思考。订单只是按照订单数目守恒定律在系统中流转。如果必须始终不仅注意订单去了哪里，还注意它来自哪里，就更难丢失订单的踪迹。你显式地为每一#emph[对]状态编写状态转移函数，这使得更容易穷尽地枚举所有情形。而且你会在每一点都断言，状态就是预期的状态，从而作双重检查（然后用确定性模拟测试来检验这些断言）。

另一个好处是代码的简化和可预测性。不再需要跟踪单独的“存活”订单的汇集，而总是遍历完整的集合，对保留的订单作空操作。这感觉很浪费：订单少时，不应当让代码运行得更快吗？但请考虑这一点：通过事先指定订单的限制，你承诺了能够服务这个数量。#emph[如果]活跃订单达到最大数量，系统的性能是否可以接受？如果不可以，那就是 bug！灰色故障（系统变得慢到不可用）是达到限制时出问题的另一种方式。

避免使用下标，可以改善最大负载情形的性能。这个

```zig
for (orders) |order| {
    process(order)
}
```

比下面这个更容易由编译器作向量化，也更容易由 CPU 缓存预取：

```zig
for (orders_active) |order_index| {
    const order = orders[order_index];
    process(order);
}
```

与静态分配类似，#emph[恒定工作量]原则使你在性能方面安心。不论负载如何，P100 延迟都保持平稳。性能不足会在系统上线时发现，而不是在黑色星期五值班时。

在 TigerBeetle，我们在小范围内应用这种模式。与其编写带有提早返回的查找循环：

```zig
const item = for (items) |item| {
    if (predicate(item)) break item;
} else null;
```

有时会让循环走完其全程，并额外断言相符的项是#emph[唯一的]：

#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.17.9/src/vsr/grid.zig#L715-L725")

#divider

与往常一样，这是值得收入武器库的#emph[一种]技巧，但不是编程中所有问题的通用解决办法。
