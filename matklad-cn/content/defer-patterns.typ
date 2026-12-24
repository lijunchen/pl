#import "../common.typ": *

= Zig 的 defer 模式 <matklad-defer-patterns>

#note[原文：#link("https://matklad.github.io/2024/03/21/defer-patterns.html")[Zig defer Patterns]，2024 年 3 月 21 日发布。]

一篇短文，讲 Zig 的 `defer` 语句的一些意料之外的用法。

本文假定你已经知道 RAII、`defer` 和 `errdefer` 的基础知识。虽然讨论它们之间的区别不是本文的重点，但请允许我作一点高层次的评论。我不喜欢用 `defer` 代替 RAII：写了一段时间 Zig 之后，我相当确信，人就是不善于不忘记 defer，尤其是在涉及“可选的”所有权转移时（即，除非返回错误，否则这个函数取得参数的所有权）。但 defer 善于劝阻面向 RAII 的编程。RAII 鼓励把资源（如内存）的生命周期与单个领域对象（如 `String`）的生命周期绑定在一起。但为了追求性能和较小的代码体积，往往想把这两个关注点分开，让许多领域对象共用单个资源池。你可能不想让每个字符串各自管理自己的分配，而想把所有相关字符串的内容存储在单个连续分配的缓冲区中。由于用 defer 来作 RAII 很痛苦，Zig 自然会推动你把资源获取和释放的调用成批处理，使程序中的资源远少于对象。

但正如我所说，本文讲的不是这些。本文讲的是 `defer` 的非面向资源的用法。defer 不只是 RAII，它是小巧而强大的构造！开场白已经太长了，模式来了：

== 断言后置条件

`defer` 提供了穷人的契约式编程，形式如下：

```zig
assert(precondition)
defer assert(postcondition)
```

现实中的#link("https://github.com/tigerbeetle/tigerbeetle/blob/73bbc1a32ba2513e369764680350c099fe302285/src/vsr/grid.zig#L298-L309")[例子]：

```zig
{
  assert(!grid.free_set.opened);
  defer assert(grid.free_set.opened);

  // 打开空闲集合的代码
}
```

== 静态地强制不出现错误

这基本上是 Zig 的巅峰：

```zig
errdefer comptime unreachable
```

`errdefer` 在函数返回错误时（例如，`try` 失败时）运行。`unreachable` 使程序崩溃（在 `ReleaseSafe` 中）。但 `comptime unreachable` 在编译器试图生成相应的运行时代码时，直接使编译失败。三者合起来，就确保了没有返回错误的路径。

下面是标准库中的#link("https://github.com/ziglang/zig/blob/1d82d7987acf7f020bcc6a976f9887a3556ef79c/lib/std/hash_map.zig#L1561-L1584")[例子]，即扩大散列映射的函数：

```zig
// 函数作为整体可能失败……
fn grow(
  self: *Self,
  allocator: Allocator,
  new_capacity: Size,
) Allocator.Error!void {
  @setCold(true);
  var map: Self = .{};
  try map.allocate(allocator, new_capacity);

  // ……但从这里开始，不可能失败
  errdefer comptime unreachable;

  // 重新散列并把 self 复制到 map 的代码
  std.mem.swap(Self, self, &map);
  map.deinit(allocator);
}
```

== 记录错误日志

Zig 的错误处理机制只提供错误代码（一个数）和错误踪迹。这对在应用程序中以编程方式处理错误，以及对运维人员调试故障来说，通常绰绰有余，但对为最终用户提供良好的报告来说，绝对不够。然而，如果你在做向用户报告错误的事，多半就是在编写应用程序，而应用程序可以不必把关于错误的额外信息传播给调用者。往往在错误最初产生的地方，就有足够的上下文，可以当场产生面向用户的报告。

#link("https://github.com/tigerbeetle/tigerbeetle/blob/73bbc1a32ba2513e369764680350c099fe302285/src/tigerbeetle/benchmark_driver.zig#L158-L163")[例子：]

```zig
const port = port: {
  errdefer |err| log.err("failed to read the port number: {}", .{err});

  var buf: [fmt.count("{}\n", .{maxInt(u16)})]u8 = undefined;
  const len = try process.stdout.?.readAll(&buf);
  break :port try fmt.parseInt(u16, buf[0 .. len -| 1], 10);
};
```

== 后自增

最后，`defer` 可以用作某种 `i++`。#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.15.3/src/lsm/scan_buffer.zig#L97-L102")[例如]，可以这样从空闲列表中弹出一项：

```zig
pub fn acquire(self: *ScanBufferPool) Error!*const ScanBuffer {
  if (self.scan_buffer_used == constants.lsm_scans_max) {
    return Error.ScansMaxExceeded;
  }

  defer self.scan_buffer_used += 1;
  return &self.scan_buffers[self.scan_buffer_used];
}
```
