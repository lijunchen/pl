#import "../common.typ": *

= 内存安全最难的问题 <matklad-memory-safety-hardest-problem>

#note[原文：#link("https://matklad.github.io/2026/07/20/memory-safety-hardest-problem.html")[Memory Safety's Hardest Problem]，2026 年 7 月 20 日发布。]

把一条 #link("https://lobste.rs/s/vzkmtj/forget_borrow_checkers_c3_solved_memory#c_uuhbpy")[lobsters 评论]升格为文章，以便引用。

关于内存安全，最核心的反例，也就是最难解决的情形，与析构函数或堆毫无关系：

```zig
const std = @import("std");

const E = union(enum) {
    a: u128,
    b: []const u8,
};

pub fn main() void {
    const bad_addr: u128 = @intFromPtr(&main);

    var e: E = .{ .b = "hello" };
    const oh_no_pointer: *const []const u8 = switch (e) {
        .a => unreachable,
        .b => |*p| p,
    };
    e = .{ .a = (16 << 64) + bad_addr };
    const oh_no: []const u8 = oh_no_pointer.*;
    std.debug.print("{s}\n", .{oh_no});
}
```

```
$ zig run main.zig
��C�� �
```

这类例子也能攻破 Ada：

#link("https://www.enyo.de/fw/notes/ada-type-safety.html")

我们有一个带标签联合，它可以存放 `A` 或 `B`。先把联合初始化为 `A`，取得指向其内部的指针，再用 `B` 覆盖原来的值，然后使用这个指针。指针的类型仍是 `A`，但它所指向的字节现在属于 `B`：这就是类型混淆。

#divider

话虽如此，我们之所以在意内存不安全，主要是因为它使软件有漏洞可以利用，而上面的例子在实践中影响有多大，并不清楚。幸运的是，在实践中，最容易遭到利用的内存错误，远远超过其他的，就是臭名昭著的缓冲区溢出，而它恰好也很容易解决，只要让编译器插入边界检查。在内存安全方面，整个行业最大的失误，是没有听 Walter Bright 的话：

#link("https://digitalmars.com/articles/C-biggest-mistake.html")

我敢打赌，如果在 C11 前后就有了 `char a[..]` 语法，相当多的问题就不会发生！

另见#link("https://matklad.github.io/2025/12/30/memory-safety-is.html")[#emph[内存安全是……]]
