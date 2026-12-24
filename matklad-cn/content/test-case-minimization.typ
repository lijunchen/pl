#import "../common.typ": *

= 256 行以内：测试用例最小化 <matklad-test-case-minimization>

#note[原文：#link("https://matklad.github.io/2026/04/20/test-case-minimization.html")[256 Lines or Less: Test Case Minimization]，2026 年 4 月 20 日发布。]

基于性质的测试和模糊测试是一个很深的主题，科学含量很高。其中的高级技术，足够写几篇博士论文，做一个基于性质的测试的守护进程，再加上一个#link("https://antithesis.com/blog/2026/hegel/")[客户端-服务器架构]。而我这里只有一个奇怪的小把戏：一个基于性质的测试库，几百行代码，坐下来一口气就能写完。

这个星期，我一直在思考某种共识算法的一个很酷的变体，周末把它实现了出来。只花了几个小时，我就先写出了基于性质的测试库，再写出一个测试，而这个测试（在找出我编码中的十几个小毛病之后）揭示了我思路中的一个深层的算法缺陷。所以，共识的文章还不能接着写，但至少可以写写这个库。它非常简单，甚至过于简单。套用一个关于#link("https://en.wikipedia.org/wiki/Isaac_Babel")[巴别尔（Babel）]与#link("https://en.wikipedia.org/wiki/August_Bebel")[倍倍尔（Bebel）]的苏联老笑话，它是果戈理（Gogol），而不是黑格尔（Hegel）。但就区区 256 行而言，它是我的工具箱中功率重量比最高的工具之一。

如果你属于以下情形，请读本文：

- 你想锻炼一下写生成式测试的本领。
- 你喜欢自己动手，不想从货架上搬一个庞大的基于性质的测试库。
- 你会使用现成的库，但想更了解有哪些选择，哪些复杂性是本质的，哪些是偶然的。
- 你想看一些自成一体的、真实的 Zig 例子 :P

Zig 在这里很合适，因为它的功率重量比同样出众。

== FRNG

整个实现只有一个文件，#link("https://gist.github.com/matklad/343d13547c8bfe9af310e2ca2fbfe109")[`FRNG.zig`]，因为这里的核心抽象是有限随机数生成器（Finite Random Number Generator）：它是一种伪随机数生成器，所有的数都预先生成，可能会用完。先写上标准的样板代码：

```zig
const std = @import("std");
const assert = std.debug.assert;

entropy: []const u8,

pub const Error = error{OutOfEntropy};

const FRNG = @This();

pub fn init(entropy: []const u8) FRNG {
    return .{ .entropy = entropy };
}
```

在 Zig 中，文件就是结构体：语言显然需要结构体，如果文件也用结构体来表示，语言就会更简单。在上面的代码中，#display[`const FRNG = @This()`]按照惯例给文件结构体起了名字，而 #display[`entropy: []const u8`]声明实例字段（这里只有一个）。`const Error` 和 `fn init` 是“静态的”（容器层面的）声明。

唯一的字段就是一个原始字节的切片，即预先生成的随机数。而唯一可能产生的错误就是 `OutOfEntropy`。

能生成的最简单的东西，是字节切片。这种 API 通常接受一个可变切片，作为输出参数：

```zig
pub fn fill(prng: *PRNG, bytes: []u8) void { ... }
```

但由于 FRNG 的数是预先生成的，只要熵足够，就可以直接返回切片。这就是我们（唯一）的基函数，其他一切都是建立在它之上的便利函数：

```zig
pub fn bytes(frng: *FRNG, size: usize) Error![]const u8 {
    if (frng.entropy.len < size) return error.OutOfEntropy;
    const result = frng.entropy[0..size];
    frng.entropy = frng.entropy[size..];
    return result;
}
```

再下来是数组（大小固定的切片）：

```zig
pub fn array(frng: *FRNG, comptime size: usize) Error![size]u8 {
    return (try frng.bytes(size))[0..size].*;
}
```

注意，切片的长度在运行时才知道，而数组的类型在 comptime 就知道，看 Zig 怎样从前者转到后者。由于 `size` 是 `comptime` 常量，用 `[0..size]` 对 `[]const u8` 取切片，就会返回指向数组的指针，即 #display[`*const [size]u8`。]

可以把 4 字节的数组重新解释为 `u32`。但既然这是 Zig，只要传入类型为 `type` 的 comptime 参数 `Int`，就可以轻松地把函数推广到任何整数类型：

```zig
const builtin = @import("builtin");

pub fn int(frng: *FRNG, Int: type) Error!Int {
    comptime {
        assert(@typeInfo(Int).int.signedness == .unsigned);
        assert(builtin.cpu.arch.endian() == .little);
    }
    return @bitCast(try frng.array(@sizeOf(Int)));
}
```

这个函数会对每个 `Int` 类型作单态化，所以 `@sizeOf(Int)` 是编译时常量，可以传给 `fn array`。

生产代码在这里会妥善地处理字节序，但为简单起见，我们只写一个编译时断言，说明所假设的字节序。注意 Zig 怎样把字节序告诉程序。没有任何旁路，也没有像 `--cfg` 标志那样的额外编译输入。编译器直接把关于目标 CPU 的所有信息都写成 Zig 代码。在编译器缓存目录中的某处，有一个 `builtin.zig` 文件，其中有

```zig
pub const cpu: std.Target.Cpu = .{
    .arch = .aarch64,
    .model = &std.Target.aarch64.cpu.apple_m3,
    // ...
}
```

这个文件可以通过 #display[`@import("builtin")`]来访问，其中的所有常量都可以在编译时检查。

能产生整数，布尔值就更容易了：

```zig
pub fn boolean(frng: *FRNG) Error!bool {
    return (try frng.int(u8)) & 1 == 1;
}
```

严格说来，只需要一位，用不着一个字节，但跟踪单独的位太麻烦了。

由任意的整数，可以生成某个范围内的整数。按照#link("https://matklad.github.io/2025/03/31/random-numbers-included.html")[#emph[随机数含端点]]中所说，使用闭区间，这样，API 就不会失败，调用处通常也更方便：

```zig
pub fn int_inclusive(frng: *FRNG, Int: type, max: Int) Error!Int
```

说一点伪随机数生成器的冷知识：虽然可以用 #display[`frng.int(Int) % (max + 1)`]来实现，但结果会有偏（不均匀）。假设 `Int = u8`，而调用是 #display[`frng.int_inclusive(u8, 64 * 3)`。]

`0..64` 中的数，出现的可能性会是 `64..(64*3)` 中的两倍，因为 256 这个范围的最后四分之一会与第一个四分之一重叠。

要生成#emph[无偏的]数很棘手，可能需要从熵中取出#emph[任意]多的字节。详见 #display[#link("https://www.pcg-random.org/posts/bounded-rands.html")。]我自己没有细究，直接从 Zig 标准库中复制粘贴了代码。使用风险自负！

```zig
pub fn int_inclusive(frng: *FRNG, Int: type, max: Int) Error!Int {
    comptime assert(@typeInfo(Int).int.signedness == .unsigned);
    if (max == std.math.maxInt(Int)) return try frng.int(Int);

    const bits = @typeInfo(Int).int.bits;
    const less_than = max + 1;

    var x = try frng.int(Int);
    var m = std.math.mulWide(Int, x, less_than);
    var l: Int = @truncate(m);
    if (l < less_than) {
        var t = -%less_than;

        if (t >= less_than) {
            t -= less_than;
            if (t >= less_than) t %= less_than;
        }
        while (l < t) {
            x = try frng.int(Int);
            m = std.math.mulWide(Int, x, less_than);
            l = @truncate(m);
        }
    }
    return @intCast(m >> bits);
}
```

现在，整数既可以有上界，又可以有下界：

```zig
pub fn range_inclusive(
    frng: *FRNG, Int: type,
    min: Int, max: Int,
) Error!Int {
    comptime assert(@typeInfo(Int).int.signedness == .unsigned);
    assert(min <= max);
    return min + try frng.int_inclusive(Int, max - min);
}
```

另一种常见的操作，是从切片中随机选取一个元素。如果想返回指向元素的指针，函数就得有 `const` 和 `mut` 两个版本。更简单、更一般的办法是返回下标：

```zig
pub fn index(frng: *FRNG, slice: anytype) Error!usize {
    assert(slice.len > 0);
    return try frng.range_inclusive(usize, 0, slice.len - 1);
}
```

在调用处，#display[`xs[try frng.index(xs)]`]看起来不算太糟，`const` 多态也自然支持，还可以用于多个平行数组。

== 模拟

到目前为止，我们已经花了大约 40% 的行数预算，得到的却是一个更差的随机数生成器，随时可能因 `OutOfEntropy` 而失败。它有什么用？

我们用它给受测系统输入随机数据，看系统怎样反应，并检查它没有崩溃。如果我们编写的系统一遇到意料之外的事就崩溃，而随机输入又能覆盖所有可能的输入，那么我们就多少有些信心：如果有 bug，测试会发现。

为了模拟共识，我写了一个 `World` 结构体，它持有 `FRNG` 和一组副本：

```zig
const World = struct {
    frng: *FRNG,
    replicas: []Replica,
    // ...
};
```

`World` 有这样的方法：

```zig
fn simulate_request(world: *World) !void {
    const replica = try world.frng.index(world.replicas);
    const payload = try world.frng.int(u64);

    world.send_payload(replica, payload);
}
```

然后，随机选择调用哪个方法：

```zig
fn step(world: *World) !void {
    const action = try world.frng.weighted(.{
        .request = 10,
        .message = 20,
        .crash = 1,
    });
    switch (action) {
        .request => try world.simulate_request(),
        .message => { ... },
        .crash => { ... },
    }
}
```

这里的 `fn weighted` 是另一个 FRNG 辅助函数，它随机选择动作，概率与权重成正比。它要用到的反射机制，比前面看到的多得多：

```zig
pub fn weighted(
    frng: *FRNG,
    weights: anytype,
) Error!std.meta.FieldEnum(@TypeOf(weights)) {
    const fields =
        comptime std.meta.fieldNames(@TypeOf(weights));

    var total: u32 = 0;
    inline for (fields) |field|
        total += @field(weights, field);
    assert(total > 0);

    var pick = try frng.int_inclusive(u64, total - 1);
    inline for (fields) |field| {
        const weight = @field(weights, field);
        if (pick < weight) {
            return @field(
                std.meta.FieldEnum(@TypeOf(weights)),
                field,
            );
        }
        pick -= weight;
    }
    unreachable;
}
```

`weights: anytype` 是编译时的鸭子类型。也就是说，可以用任何类型来调用 `weighted` 函数，而每个具体的类型都会创建函数的一个新的单态化实例。虽然没有写出 `weights` 的类型，但可以用 `@TypeOf(weights)` 来得到它。

`FieldEnum` 是类型层面的函数，它接受一个结构体类型：

```zig
const S = struct {
    foo: bool,
    bar: u32,
    baz: []const u8
};
```

把它变成枚举类型，每个字段对应一个变体，这正是我们想要的返回类型：

```zig
const E = enum { foo, bar, baz };
```

诀窍：如果想快速学习 Zig 的反射能力，可以研究 Zig 标准库中 #link("https://codeberg.org/ziglang/zig/src/tag/0.16.0/lib/std/meta.zig")[`std.meta`] 和 #link("https://codeberg.org/ziglang/zig/src/tag/0.16.0/lib/std/enums.zig")[`std.enums`] 的实现。

内建函数 `@field` 根据 `comptime` 的字段名来访问字段。它与 Python 的 `getattr` / `setattr` 完全一样，只是有额外的限制：必须在编译时求值。

这里再加一点花样：怎样的权重才合理，我总是很难弄清楚，所以喜欢在测试开始时，把权重本身也随机生成：

```zig
pub fn swarm_weights(frng: *FRNG, Weights: type) Error!Weights {
    var result: Weights = undefined;
    inline for (comptime std.meta.fieldNames(Weights)) |field| {
        @field(result, field) = try frng.range_inclusive(u32, 1, 100);
    }
    return result;
}
```

（如果看到这里觉得困惑，请看 #link("https://tigerbeetle.com/blog/2025-04-23-swarm-testing-data-structures/")[《Swarm Testing Data Structures》]）

== 单步与运行

现在，机制都齐了，可以写出测试的整体形状：

```zig
fn run_test(gpa: Allocator, frng: *FRNG) !void {
    var world = World.init(gpa, &frng) catch |err|
        switch (err) {
            error.OutOfEntropy => return,
            else => return err,
        };
    defer world.deinit(gpa);

    while (true) {
        world.step() catch |err| switch (err) {
            error.OutOfEntropy => break,
        };
    }
}

const World = struct {
    frng: *FRNG,
    weights: ActionWeights,

    // ...

    const ActionWeights = struct {
        request: u32,
        message: u32,
        crash: u32,
        // ...
    };

    pub fn init(gpa: Allocator, frng: *FRNG) !void {
        const weights = try frng.swarm_weights(ActionWeights);
        // ...
    }

    fn step(world: *World) error{OutOfEntropy}!void {
        const action = try world.frng.weighted(world.weights);
        switch (action) {
            .request => { ... },
            // ...
        }
    }
};
```

测试需要一个 `FRNG`（最终决定结果的就是它），还需要一个通用分配器，供 `World` 使用。首先创建模拟的 `World`，动作的权重是随机的。如果 `FRNG` 的熵非常少，在这个阶段就可能已经用完。我们对代码作无罪推定：如果熵不够，找不到 bug，这个测试就算成功。不用担心，我们会在别处确保熵是够的。

我们用 `catch |err| switch(err)` 来剥离 `OutOfEntropy` 错误。我发现，在 Zig 中处理错误时，经常只想从错误集中去掉一个错误。真希望 `catch` 后面能用圆括号：

```zig
// 这其实不是 ZIG :(

var world = try World.init(gpa, &frng)
    catch (error.OutOfEntropy) return;
```

总之，创建了 `World` 之后，只要熵还有剩余，就一步步执行下去。如果有哪一步检测到内部不一致，整个 `World` 就会因断言失败而崩溃。如果 `while(true)` 循环顺利结束，就知道至少这个熵切片没有发现任何可疑的东西。

注意其中#emph[没有]什么。我们没有事先生成完整的动作列表，而是边走边随机决定，所以可以随意利用 `World` 的当前状态，来列出可能的选择（例如，发送消息时，可以只考虑目前没有崩溃的副本）。

== 对答案作二分查找

到这里，终于可以看出，为什么要费心自己写一个#emph[有限]伪随机数生成器，而不用现成的。FRNG 中熵的多少，决定了测试的复杂度。一开始的随机字节越少，单步循环就越快结束。这样，测试用例的最小化基本上就是白送的。

假设你知道，某个熵切片会使测试失败（集群在第一百万步进入脑裂）。比如说，这个切片是 16KiB。下一步自然是看看，是不是只要 8KiB 就足以使它崩溃。如果 8KiB 不够，那么也许 12KiB？

要找出足以使测试失败的最小熵量，可以用#strong[二分查找]。这对#emph[任何]测试都有效，不一定是分布式系统。只要能写出代码，随机生成#emph[你的]输入，就可以度量每个输入的复杂度：看构造它时取用了多少随机字节。

现在到了最好笑的部分：要使熵最小化，似乎当然应当从某个会失败的切片开始，对它作遗传算法式的变异。但在实践中，简单得多的做法似乎就够了：重新生成一个更短的熵切片。既然能随机地碰上#emph[某个]失败，那么如果存在更小的失败例子，也应当能随机地碰上它：小的例子少得多，所以 `size` 越小，反而越容易找到会失败的！

== 搜索器

要对会失败的熵作二分查找，有一个问题：断言一触发，程序就崩溃了，而 Zig 没有栈展开。因此，我们把搜索代码移到另一个进程中。这样，每个测试就是一个二进制文件，带有 `main` 函数，从 `stdin` 读取熵。

Zig 新的“多汁的 main”，让这件事比以前任何版本的 Zig 都容易 :D

```zig
pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var stdin_reader = std.Io.File.stdin().reader(io, &.{});
    const entropy = try stdin_reader.interface
        .allocRemaining(gpa, .unlimited);
    defer gpa.free(entropy);

    var frng = FRNG.init(entropy);

    var world = World.init(gpa, &frng, .{}) catch |err|
        switch (err) {
            error.OutOfEntropy => return,
            else => return err,
        };
    defer world.deinit(gpa);

    world.run();
}
```

main 得到参数 `Init`，由它可以取得命令行参数、默认分配器、默认 `Io` 实现之类的东西。如今，Zig 不再有随处可用的全局 IO 能力，凡是要作系统调用的地方，都必须一路传入 Io 实例。在这里，读取 stdin 需要 Io。

现在，来实现调用这个 main 的测试框架，即 `FRNG.Driver`：

```zig
pub const Driver = struct {
    io: std.Io,
    sut: []const u8,
    buffer: []u8,

    const log = std.log;
};
```

它要启动外部进程，所以需要 `Io`。还需要一个可执行文件的路径，其中有测试的 main 函数，也就是受测系统（System Under Test）。再需要一个缓冲区来存放熵。这个驱动器会向用户报告成功和失败，所以还准备了 `log`，用于文本输出。

输入 `sut` 的熵从哪里来？由于我们只关心熵的大小，所以不存储实际的字节，而是由 `u64` 的种子来生成。换句话说，要重现一次测试，只需要两个数，即熵的大小和种子：

```zig
fn run_once(driver: Driver, options: struct {
    size: u32,
    seed: u64,
    quiet: bool,
}) !enum { pass, fail } {
    assert(options.size <= driver.buffer.len);
    const entropy = driver.buffer[0..options.size];

    var rng = std.Random.DefaultPrng.init(options.seed);
    rng.random().bytes(entropy);

    var child = try std.process.spawn(driver.io, .{
        .argv = &.{driver.sut},
        .stdin = .pipe,
        .stderr = if (options.quiet) .ignore else .inherit,
    });

    try child.stdin.?.writeStreamingAll(driver.io, entropy);
    child.stdin.?.close(driver.io);
    child.stdin = null;

    const term = try child.wait(driver.io);
    return if (success(term)) .pass else .fail;
}

fn success(term: std.process.Child.Term) bool {
    return term == .exited and term.exited == 0;
}
```

我们用默认的确定性伪随机数生成器，把短短的种子扩展为所需大小的熵切片。然后启动 `sut` 进程，把熵送入它的 stdin。关闭子进程的 stdin，就表示熵到此结束。最后根据子进程的退出码，返回 `.pass` 或 `.fail`。所以，显式的错误和崩溃都会算作失败。

接下来要检查，某个大小的熵是否足以找到失败。当然，这在有限的时间内不可能有十足的把握，所以我们只重试若干次，次数由用户指定：

```zig
fn run_multiple(driver: Driver, options: struct {
    size: u32,
    attempts: u32,
}) !union(enum) { pass, fail: u64 } {
    // ...
}
```

用户传入要尝试的次数 `attempts`，如果全部成功，就返回 `.pass`，如果找到了失败，就返回那个种子：

```zig
assert(options.size <= driver.buffer.len);

for (0..options.attempts) |_| {
    var seed: u64 = undefined;
    driver.io.random(@ptrCast(&seed));

    const outcome = try driver.run_once(.{
        .seed = seed,
        .size = options.size,
        .quiet = true,
    });
    switch (outcome) {
        .fail => return .{ .fail = seed },
        .pass => {},
    }
}
return .pass;
```

种子本身，则需要“真正的”非确定性的随机数，达到密码学要求，它由 `io.random` 来提供。

最后，搜索合适的大小：

```zig
fn search(driver: Driver, options: struct {
    attempts: u32 = 100,
}) !union(enum) {
    pass,
    fail: struct { size: u32, seed: u64 },
} {
    // ...
}
```

我们要找出能使 `sut` 崩溃的最小的熵。如果找到，就返回种子和大小。大小的上界，就是预先分配的熵缓冲区的长度。

搜索循环本质上是二分查找，但有一点变化：不是直接对 `size` 作二分，而是每次迭代都把用来改变大小的 `step` 加倍。

也就是说，大小和步长起初都很小，每次迭代都把步长加倍，再加到大小上，直到遇到失败（或者存放熵的缓冲区用完）。

一旦找到失败，就往另一个方向继续搜索：步长减半，从 `size` 中减去，如果仍然失败，就保留这个较小的 `size`。

每一步都记录当前的大小和结果，最后报告会失败的最小的大小。

```zig
var found_size: ?u32 = null;
var found_seed: ?u64 = null;

var pass: bool = true;
var size: u32 = 16;
var step: u32 = 16;
for (0..1024) |_| {
    if (step == 0) break;
    const size_next = if (pass) size + step else size -| step;
    if (size > driver.buffer.len) break;

    const outcome = try driver.run_multiple(.{
        .size = size_next,
        .attempts = options.attempts,
    });
    switch (outcome) {
        .pass => log.info("pass: size={}", .{size_next}),
        .fail => |seed| {
            found_size = size_next;
            found_seed = seed;
            log.err("fail: size={} seed={}", .{ size_next, seed });
        },
    }
    const pass_next = (outcome == .pass);

    if (pass and pass_next) {
        step *= 2;
    } else if (!pass and !pass_next) {
        // 保持步长不变。
    } else {
        step /= 2;
    }

    if (pass or !pass_next) {
        size = size_next;
        pass = pass_next;
    }
} else @panic("safety counter");

if (found_size == null) return .pass;
return .{ .fail = .{
    .size = found_size.?,
    .seed = found_seed.?,
} };
```

最后，把 Driver 的功能包装到 main 中，它有两种模式：要么由种子和大小重现某个失败，要么搜索最小的失败：

```zig
pub fn main(
    gpa: std.mem.Allocator,
    io: std.Io,
    sut: []const u8,
    operation: union(enum) {
        replay: struct { size: u32, seed: u64 },
        search: struct {
            attempts: u32 = 100,
            size_max: u32 = 4 * 1024 * 1024,
        },
    },
) !void {
    const size_max = switch (operation) {
        .replay => |options| options.size,
        .search => |options| options.size_max,
    };

    const buffer = try gpa.alloc(u8, size_max);
    defer gpa.free(buffer);

    var driver: Driver = .{
        .io = io,
        .buffer = buffer,
        .sut = sut,
    };

    switch (operation) {
        .replay => |options| {
            const outcome = try driver.run_once(.{
                .size = options.size,
                .seed = options.seed,
                .quiet = false,
            });
            log.info("{t}", .{outcome});
        },
        .search => |options| {
            const outcome = try driver.search(.{
                .attempts = options.attempts,
             });
            switch (outcome) {
                .pass => log.info("ok", .{}),
                .fail => |fail| {
                    log.err("minimized size={} seed={}", .{
                        fail.size, fail.seed,
                     });
                },
            }
        },
    }
}
```

在终端中运行起来是什么样子，见#link("https://asciinema.org/a/954634")[这段终端录像]。

最后得到的种子和大小，可以用于 `.replay`，这样，调试时就有了一个可重现的最小失败！

当然，如果没有展示用这种方法找到的某个#emph[具体的] bug，这……看起来不太令人兴奋。但问题在于，适合这样测试的有意思的系统，自己通常就不止 256 行。所以我把它留给你去想象，但大意你明白了：如果能用“随机”输入使系统失败，也就可以系统地搜索所有输入，找出最小的反例，而搜索器#emph[不]需要知道关于系统的任何知识。#link("https://matklad.github.io/2024/07/05/properly-testing-concurrent-data-structures.html")[这篇文章]也有一个具体的（但有些啰嗦的）例子。

完整的代码在这里：

#link("https://gist.github.com/matklad/343d13547c8bfe9af310e2ca2fbfe109")
