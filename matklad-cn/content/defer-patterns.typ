#import "../common.typ": *

= Zig 的 defer 模式 <matklad-defer-patterns>

#note[原文：#link("https://matklad.github.io/2024/03/21/defer-patterns.html")[Zig defer Patterns]，2024 年 3 月 21 日发布。]

一篇短文，讲 Zig 的 `defer` 语句的一些意料之外的用法。

本文假定你已经知道 RAII、`defer` 和 `errdefer` 的基础知识。讨论它们之间的区别不是本文的重点，但请允许我笼统地说一句。我不喜欢用 `defer` 代替 RAII：写了一段时间 Zig 之后，我相当确信，人就是会忘记写 defer，尤其是涉及“可选的”所有权转移时（即，这个函数会取得参数的所有权，除非它返回错误）。但 defer 有个好处：它让人不愿意作面向 RAII 的编程。RAII 鼓励把资源（如内存）的生命周期与单个领域对象（如 `String`）的生命周期绑定在一起。但为了追求性能和较小的代码体积，往往想把这两个关注点分开，让许多领域对象共用一个资源池。例如，不让每个字符串各自管理自己的内存，而把所有相关字符串的内容存储在一块连续的缓冲区中。由于用 defer 来作 RAII 很痛苦，Zig 自然会促使你成批地获取和释放资源，使程序中的资源远少于对象。

但正如我所说，本文讲的不是这些，而是 `defer` 在管理资源之外的用法。defer 不只能用来作 RAII，它是一个小巧而强大的构造！开场白已经太长了，这就来看各种模式：

== 断言后置条件

有了 `defer`，就有了简易版的契约式编程，形式如下：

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

== 静态地保证不出现错误

这基本上是 Zig 的巅峰之作：

```zig
errdefer comptime unreachable
```

函数返回错误时（例如，`try` 失败时），会运行 `errdefer`。`unreachable` 会使程序崩溃（在 `ReleaseSafe` 中）。而 `comptime unreachable` 更直接：只要编译器试图生成相应的运行时代码，编译就会失败。三者合起来，就保证了没有任何返回错误的路径。

标准库中有一个#link("https://github.com/ziglang/zig/blob/1d82d7987acf7f020bcc6a976f9887a3556ef79c/lib/std/hash_map.zig#L1561-L1584")[例子]，即扩大散列映射的函数：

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

Zig 的错误处理机制只提供错误码（一个数）和错误踪迹。对应用程序用代码来处理错误、对运维人员调试故障来说，这通常绰绰有余；但要向最终用户提供像样的报告，就绝对不够了。不过，既然你需要向用户报告错误，那么你写的多半是应用程序，而应用程序可以不必把错误的额外信息传给调用者。往往在错误最初产生的地方，就有足够的上下文，可以当场生成面向用户的报告。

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

最后，`defer` 可以充当某种 `i++`。#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.15.3/src/lsm/scan_buffer.zig#L97-L102")[例如]，可以这样从空闲列表中取出一项：

```zig
pub fn acquire(self: *ScanBufferPool) Error!*const ScanBuffer {
  if (self.scan_buffer_used == constants.lsm_scans_max) {
    return Error.ScansMaxExceeded;
  }

  defer self.scan_buffer_used += 1;
  return &self.scan_buffers[self.scan_buffer_used];
}
```
