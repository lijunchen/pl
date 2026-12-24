#import "../common.typ": *

= 先预留 <matklad-reserve-first>

#note[原文：#link("https://matklad.github.io/2025/08/16/reserve-first.html")[Reserve First]，2025 年 8 月 16 日发布。]

这篇短文介绍一种编码模式，写给那些大量使用堆、又亲手管理内存的人。

让我们从两个 bug 开始。第一个来自 Andrew Kelley 在 HYTRADBOI 2025 上的演讲 #link("https://www.hytradboi.com/2025/05c72e39-c07e-41bc-ac40-85e8308f2917-programming-without-pointers")[《Programming Without Pointers》]：

```zig
pub fn internString(
    state: *State,
    gpa: Allocator,
    bytes: []const u8,
) !String {
    const gop = try state.string_table.getOrPutContextAdapted(
        gpa,
        @as([]const u8, bytes),
        @as(String.TableIndexAdapter, .{
            .bytes = state.string_bytes.items,
         }),
        @as(String.TableContext, .{
            .bytes = state.string_bytes.items,
         }),
    );
    if (gop.found_existing) return gop.key_ptr.*;

    try state.string_bytes.ensureUnusedCapacity(gpa, bytes.len + 1);
    const new_off: String =
        @enumFromInt(state.string_bytes.items.len);

    state.string_bytes.appendSliceAssumeCapacity(bytes);
    state.string_bytes.appendAssumeCapacity(0);

    gop.key_ptr.* = new_off;

    return new_off;
}
```

第二个来自 #link("https://github.com/ghostty-org/ghostty/tree/0930b2daff95c3550282b567c90d4c370fcd329b")[Ghostty] 终端模拟器：

```zig
// 把纹理增大到新的大小，
// 并保留之前写入的所有数据。
pub fn grow(
    self: *Atlas,
    alloc: Allocator,
    size_new: u32,
) Allocator.Error!void {
    assert(size_new >= self.size);
    if (size_new == self.size) return;

    // 保留旧的值，以便复制旧的数据
    const data_old = self.data;
    const size_old = self.size;

    // 分配新的数据
    self.data =
        try alloc.alloc(u8, size_new * size_new * self.format.depth());
    defer alloc.free(data_old);
    errdefer {
        alloc.free(self.data);
        self.data = data_old;
    }

    // 为右侧新增的空间加入新的矩形。立即就做，
    // 因为它是唯一可能失败的操作，
    // 而我们想使出错时的清理更容易。
    try self.nodes.append(alloc, .{
        .x = size_old - 1,
        .y = 1,
        .width = size_new - size_old,
    });

    // 如果分配和加入矩形都成功了，就可以
    // 持久化新的大小，并把旧的数据复制过来。
    self.size = size_new;
    @memset(self.data, 0);
    self.set(.{
        .x = 0, // 不费心跳过边框，以避免使用步幅
        .y = 1, // 跳过第一行边框
        .width = size_old,
        .height = size_old - 2, // 跳过最后一行边框
    }, data_old[size_old * self.format.depth() ..]);

    // 既有修改，又改变了大小
    _ = self.modified.fetchAdd(1, .monotonic);
    _ = self.resized.fetchAdd(1, .monotonic);
}
```

你能看出这两个 bug 吗？为了不剧透，请允许我用但丁·加百利·罗塞蒂的一幅画来浪费一下你的带宽：

#pic(image("figures/reserve-first-Dante-Gabriel-Rossetti-The-Day-Dream-Google-Art-Project.jpg", alt: "《白日梦》"))

在两个函数中，出 bug 的时机都是第二个 `try` 表达式抛出错误时。

在 `internString` 中，我们把一项插入散列表，却没有初始化。以后访问这一项时，崩溃已经算是最好的结果了。

Ghostty 的例子更有意思。它其实正是想避免这个问题，所以在 `errdefer` 块中小心地撤销改动。但它没有做对！出错时，数据虽然恢复成了 `data_old`，`defer` 却仍会释放 `data_old`，所以最后得到的同样是未初始化的内存：

```zig
self.data =
    try alloc.alloc(u8, size_new * size_new * self.format.depth());
defer alloc.free(data_old); // 哎呀。
errdefer {
    alloc.free(self.data);
    self.data = data_old;
}
```

两者都是“异常安全”问题：一个操作要修改某个对象，中途却发生了错误，这时有三种可能的结果：

/ 强异常安全: 对象的状态保持不变，就好像这个操作从未尝试过。

/ 基本异常安全: 对象的状态变了，但仍然有效。

/ 没有异常安全: 对象变得无效，再使用就不安全了。

就这两个例子而言，唯一可能出错的地方是内存分配。要修正它，有一种模式：

- 首先，为操作#emph[预留]足够的内存，但不对数据结构作任何改动，
- 然后，再修改数据结构，这段代码路径上不会出错。

#link("https://matklad.github.io/2024/03/21/defer-patterns.html")[提醒一下]，#display[`errdefer comptime unreachable;`]是 Zig 的惯用法，表示“从这里往后不会再出错”。

把这种模式用到两个例子上，就得到：

```zig
pub fn internString(
    state: *State,
    gpa: Allocator,
    bytes: []const u8,
) !String {
    try state.string_table.ensureUnusedCapacityContext(
        gpa,
        1,
        @as(String.TableContext, .{
        .bytes = state.string_bytes.items,
        }),
    );
    try state.string_bytes.ensureUnusedCapacity(gpa, bytes.len + 1);
    errdefer comptime unreachable; // 预留阶段结束。

    const gop = state.string_table.getOrPutAssumeCapacityAdapted(
        @as([]const u8, bytes),
        @as(String.TableIndexAdapter, .{
            .bytes = state.string_bytes.items,
        }),
    );
    if (gop.found_existing) return gop.key_ptr.*;

    //...
}
```

```zig
pub fn grow(
    self: *Atlas,
    alloc: Allocator,
    size_new: u32,
) Allocator.Error!void {
    assert(size_new >= self.size);
    if (size_new == self.size) return;

    try self.nodes.ensureUnusedCapacity(alloc, 1);
    const data_new =
        try alloc.alloc(u8, size_new * size_new * self.format.depth());
    errdefer comptime unreachable; // 预留阶段结束。

    // 保留旧的值，以便复制旧的数据
    const data_old = self.data;
    const size_old = self.size;

    self.data = data_new;
    defer alloc.free(data_old);

    self.nodes.appendAssumeCapacity(.{
        .x = size_old - 1,
        .y = 1,
        .width = size_new - size_old,
    });

    // ...
```

预留内存就像变魔术，所有可能的失败都关在 `ensureUnusedCapacity` 里，而它并不改变数据结构！你看出这有多强大了吗？这种模式，是我在演讲后的茶歇时从 Andrew Kelley 那里学来的！

== 辛辣的观点

这里该放多少辣，才最接近真相，我没有量过。我干脆能倒多少倒多少，好让大脑的齿轮转起来：

Zig 应当删掉 `append`，再把 `appendAssumeCapacity` 改名为 `append`。这样，插入一项就得写两行。不要一个一个地插入，要事先成批地预留内存。

Zig 应用程序应当考虑在 OOM 时直接中止。正确地处理 OOM 错误，这个设计目标值得称赞，Zig 也确实让它成为可能，但我只见过一个应用程序，即 #link("https://github.com/radarroark/xit")[xit]，通过了“matklad 花 30 分钟用 grep 查找 `errdefer`”的测试。如果是库，最好把分配留给调用者，或者使用生成式测试，配上真会返回错误的分配器。

或者，像 TigerBeetle 那样，把这种模式贯彻到底：在 main 中预留#emph[所有]资源，此后再也不分配内存：

#display[#link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.54/docs/internals/ARCHITECTURE.md#static-memory-allocation")[ARCHITECTURE.md\#static-memory-allocation]]
