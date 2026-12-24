#import "../common.typ": *

= 256 行以内：测试用例最小化 <matklad-test-case-minimization>

#note[原文：#link("https://matklad.github.io/2026/04/20/test-case-minimization.html")[256 Lines or Less: Test Case Minimization]，2026 年 4 月 20 日发布。]

基于性质的测试和模糊测试是深奥的、科学含量很高的主题。其中的高级技术，足够写几篇博士论文，做一个基于性质的测试的守护进程，以及#link("https://antithesis.com/blog/2026/hegel/")[客户端-服务器架构]。但我有一个怪异的、小把戏式的基于性质的测试库，可以在一次坐下来的时间内用几百行代码实现。

这个星期，我一直在思考某种共识算法的一个很酷的变体。我在周末实现了它。只花了几个小时，就先写出了基于性质的测试库本身，然后写出一个测试，它揭示了我思维中的一个深刻的算法缺陷（在我的编码中的十几个平凡缺陷之后）。所以，我还不能更多地写共识，但至少可以写这个库。它非常简单，甚至过于简单。套用一个关于#link("https://en.wikipedia.org/wiki/Isaac_Babel")[巴别尔（Babel）]与#link("https://en.wikipedia.org/wiki/August_Bebel")[倍倍尔（Bebel）]的苏联老笑话，它是果戈理（Gogol），而不是黑格尔（Hegel）。但就区区 256 行而言，它是我的工具箱中功率重量比最高的工具之一。

如果符合以下情形，就请读本文：

- 你想锻炼自己的生成式测试肌肉。
- 你是喜欢自己动手的那种人，不想从货架上拿一个庞大的基于性质的测试库。
- 你会使用现成的库，但想对可用的选项、对本质复杂性和偶然复杂性，有更有见识的看法。
- 你想看一些自成一体的、真实的 Zig 例子 :P

Zig 在这里很合适，因为它的功率重量比也同样出众。

== FRNG

整个实现是单个文件，#link("https://gist.github.com/matklad/343d13547c8bfe9af310e2ca2fbfe109")[`FRNG.zig`]，因为这里的核心抽象是有限随机数生成器（Finite Random Number Generator）：一种所有的数都预先生成、并且可能用完的伪随机数生成器。从标准的样板代码开始：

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

在 Zig 中，文件就是结构体：显然需要结构体，而如果把结构体重用于文件，语言就会更简单。在上面的代码中，#display[`const FRNG = @This()`]给文件结构体赋予惯用的名字，而 #display[`entropy: []const u8`]声明实例字段（这里只有一个）。`const Error` 和 `fn init` 是“静态的”（容器层面的）声明。

我们唯一的字段就是由原始字节构成的切片，即预先生成的随机数。而可能引发的唯一错误条件就是 `OutOfEntropy`。

可以生成的最简单的东西是字节的切片。通常，它的 API 接受可变切片作为输出参数：

```zig
pub fn fill(prng: *PRNG, bytes: []u8) void { ... }
```

但由于 FRNG 是预先生成的，只要有足够的熵，就可以直接返回切片。这会是我们（唯一）的基函数，其他一切都是在它之上的便利辅助函数：

```zig
pub fn bytes(frng: *FRNG, size: usize) Error![]const u8 {
    if (frng.entropy.len < size) return error.OutOfEntropy;
    const result = frng.entropy[0..size];
    frng.entropy = frng.entropy[size..];
    return result;
}
```

其次简单的东西是数组（大小固定的切片）：

```zig
pub fn array(frng: *FRNG, comptime size: usize) Error![size]u8 {
    return (try frng.bytes(size))[0..size].*;
}
```

注意 Zig 怎样从运行时已知的切片长度，转到 comptime 已知的数组类型。由于 `size` 是 `comptime` 常量，用 `[0..size]` 对 `[]const u8` 取切片，会返回指向数组的指针，即 #display[`*const [size]u8`。]

可以把 4 字节的数组重新解释为 `u32`。但由于这是 Zig，只要传入类型为 `type` 的 comptime 参数 `Int`，就可以平凡地把函数推广到任何整数类型：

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

对每个 `Int` 类型，这个函数都会作单态化，所以 `@sizeOf(Int)` 成为编译时常量，可以传给 `fn array`。

生产代码在这里会正确地处理字节序，但为简单起见，我们把关于字节序的假设编码为编译时断言。注意 Zig 怎样把关于字节序的信息传达给程序。没有任何旁路通道或额外的编译输入，如 `--cfg` 标志。编译器把关于目标 CPU 的所有信息都物化为 Zig 代码。在编译器缓存目录中的某处，有一个 `builtin.zig` 文件，其中包含

```zig
pub const cpu: std.Target.Cpu = .{
    .arch = .aarch64,
    .model = &std.Target.aarch64.cpu.apple_m3,
    // ...
}
```

可以通过 #display[`@import("builtin")`]来访问这个文件，并在编译时检查其中的所有常量。

可以产生整数，而布尔值甚至更容易：

```zig
pub fn boolean(frng: *FRNG) Error!bool {
    return (try frng.int(u8)) & 1 == 1;
}
```

严格说来，只需要一位，而不是一个字节，但跟踪单独的位太麻烦了。

从任意的整数，可以生成某个范围内的整数。按照#link("https://matklad.github.io/2025/03/31/random-numbers-included.html")[#emph[随机数含端点]]中所说，使用闭区间，它使 API 不会失败，并且通常在调用处更方便：

```zig
pub fn int_inclusive(frng: *FRNG, Int: type, max: Int) Error!Int
```

说一点关于伪随机数生成器的冷知识，虽然可以用 #display[`frng.int(Int) % (max + 1)`]来实现，但结果会有偏（不均匀）。考虑 `Int = u8` 的情形，以及这样的调用：#display[`frng.int_inclusive(u8, 64 * 3)`。]

`0..64` 中的数的可能性会是 `64..(64*3)` 中的数的两倍，因为 256 这个范围的最后四分之一会与第一个四分之一重叠。

生成#emph[无偏的]数很棘手，可能需要从熵中取出#emph[任意]数目的字节。详见 #display[#link("https://www.pcg-random.org/posts/bounded-rands.html")。]我没有细究，而是从 Zig 标准库中复制粘贴了代码。使用风险自负！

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

现在可以生成既有上界又有下界的整数：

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

另一种常见的操作是从切片中随机选取元素。如果想返回指向元素的指针，就需要函数的 `const` 版本和 `mut` 版本。更简单、更一般的解决办法是返回下标：

```zig
pub fn index(frng: *FRNG, slice: anytype) Error!usize {
    assert(slice.len > 0);
    return try frng.range_inclusive(usize, 0, slice.len - 1);
}
```

在调用处，#display[`xs[try frng.index(xs)]`]看起来不算太糟，它恰当地对 `const` 是多态的，还可以用于多个平行数组。

== 模拟

到目前为止，我们花了大约 40% 的行数预算，实现了一个更差的、随时可能以 `OutOfEntropy` 失败的随机数生成器。它有什么用？

我们用它来向受测系统输入随机数据，看它怎样反应，并检查它没有崩溃。如果把系统编写成一有意料之外的事发生就崩溃，而随机输入又覆盖了所有可能输入的空间，我们就有了一定程度的信心：测试会检测到 bug。

对我的共识模拟，我有 `World` 结构体，它持有 `FRNG` 和一组副本：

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

然后，我随机地选择调用哪个方法：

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

在这里，`fn weighted` 是另一个 FRNG 辅助函数，它随机地选择动作，概率与其权重成正比。这个辅助函数需要比目前所见多得多的反射机制：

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

`weights: anytype` 是编译时的鸭子类型。它意味着，可以用任何类型来调用 `weighted` 函数，而每个具体的类型都会创建函数的一个新的单态化实例。虽然没有显式地给出 `weights` 的类型的名字，但可以用 `@TypeOf(weights)` 来得到它。

`FieldEnum` 是类型层面的函数，它接受结构体类型：

```zig
const S = struct {
    foo: bool,
    bar: u32,
    baz: []const u8
};
```

并把它变成枚举类型，每个字段对应一个变体，这正是我们想要的返回类型：

```zig
const E = enum { foo, bar, baz };
```

诀窍：如果想快速学习 Zig 的反射能力，可以研究 Zig 标准库中 #link("https://codeberg.org/ziglang/zig/src/tag/0.16.0/lib/std/meta.zig")[`std.meta`] 和 #link("https://codeberg.org/ziglang/zig/src/tag/0.16.0/lib/std/enums.zig")[`std.enums`] 的实现。

内建函数 `@field` 根据 `comptime` 的字段名来访问字段。它与 Python 的 `getattr` / `setattr` 完全一样，只是有额外的限制：必须在编译时求值。

这里再加一个转折，我总是觉得很难弄清怎样的权重才合理，所以喜欢在测试开始时随机地生成权重本身：

```zig
pub fn swarm_weights(frng: *FRNG, Weights: type) Error!Weights {
    var result: Weights = undefined;
    inline for (comptime std.meta.fieldNames(Weights)) |field| {
        @field(result, field) = try frng.range_inclusive(u32, 1, 100);
    }
    return result;
}
```

（如果在这里感到困惑，请看 #link("https://tigerbeetle.com/blog/2025-04-23-swarm-testing-data-structures/")[《Swarm Testing Data Structures》]）

== 单步与运行

现在，我们有了足够的机制来描述测试的整体形状：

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

测试需要 `FRNG`（它最终决定了结果），以及用于 `World` 的通用分配器。首先，创建带有随机动作权重的模拟 `World`。如果 `FRNG` 的熵非常少，甚至在这个阶段就可能把熵用完。我们假设代码在证明有罪之前是无辜的：如果没有足够的熵来找到 bug，这个特定的测试就返回成功。不用担心，我们会在其他地方确保有足够的熵。

我们用 `catch |err| switch(err)` 来剥离 `OutOfEntropy` 错误。我发现，每当在 Zig 中处理错误时，经常只想消去错误集中的单个错误。真希望能在 `catch` 中使用圆括号：

```zig
// 这其实不是 ZIG :(

var world = try World.init(gpa, &frng)
    catch (error.OutOfEntropy) return;
```

总之，在创建了 `World` 之后，只要还有熵剩下，就对它单步执行。如果任何一步检测到内部的不一致，整个 `World` 就会以断言失败而崩溃。如果到达了 `while(true)` 循环的末尾，就知道至少那个特定的熵切片没有揭示出任何可疑的东西。

注意其中#emph[没有]什么。我们没有事先生成完整的动作列表。而是边走边作随机决定，并且可以自由地利用 `World` 的当前状态来构造可能选择的菜单（例如，在发送消息时，可以只考虑目前没有崩溃的副本）。

== 对答案作二分查找

在这里，终于可以看出，为什么要费心编写定制的#emph[有限]伪随机数生成器，而不使用现成的。FRNG 中的熵量确定了测试的复杂度。起始的随机字节越少，就越快退出单步循环。这使我们基本上免费地得到了使测试用例最小化的能力。

假设你知道，某个特定的熵切片使测试失败（集群在第一百万步进入脑裂）。比如说，这个切片是 16KiB。显然的下一步是看看是否只要 8KiB 就足以使它崩溃。而如果 8KiB 不够，那么也许 12KiB？

可以对足以使测试失败的最小熵量作#strong[二分查找]。这对#emph[任何]测试都有效，不一定是分布式系统。如果能编写代码来随机地生成#emph[你的]输入，就可以度量每个特定输入的复杂度，方法是测量在构造它时取出了多少随机字节。

现在是令人捧腹的部分：当然，要使熵最小化，似乎应当从某个特定的失败切片开始，并对它应用遗传算法式的变异。但在实践中，简单得多的做法似乎就有效：直接生成新的、更短的熵切片。如果随机地找到了#emph[某个]失败，而存在更小的失败例子，就应当能够随机地碰上它：小的例子少得多，所以当 `size` 减小时，找到失败的例子就更容易了！

== 搜索器

对失败的熵作二分查找的问题在于，触发断言会使程序崩溃。Zig 中没有栈展开。因此，我们会把搜索代码移到另一个进程中。所以，单个测试会是带有 `main` 函数的二进制文件，它从 `stdin` 接受熵。

Zig 新的、多汁的 main，使得编写它比在以前的任何 Zig 版本中都容易 :D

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

main 得到 `Init` 作为参数，它提供对命令行参数、默认分配器和默认 `Io` 实现之类的东西的访问。如今，Zig 避开全局的、环境式的 IO 能力，要求在需要作系统调用时贯穿传递 Io 实例。在这里，需要 Io 来读取 stdin。

现在，来实现调用这个 main 的测试框架。它就是 `FRNG.Driver`：

```zig
pub const Driver = struct {
    io: std.Io,
    sut: []const u8,
    buffer: []u8,

    const log = std.log;
};
```

它会生成外部进程，所以需要 `Io`。还需要一个可执行文件的路径，其中带有测试的 main 函数，即受测系统（System Under Test）。并且需要一个缓冲区来存放熵。这个驱动器会向用户传达成功和失败，所以我们还为文本输出准备了 `log`。

怎样得到要输入 `sut` 的熵？由于只对熵的大小感兴趣，我们不会存储实际的熵字节，而是由 `u64` 的种子来生成它。换句话说，只需要熵的大小和种子这两个数，就可以重现测试的单次运行：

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

我们用默认的确定性伪随机数生成器，把短的种子扩展为所需大小的熵切片。然后生成 `sut` 进程，通过 stdin 输入得到的熵。关闭子进程的 stdin，表示熵到此结束。然后，根据子进程的退出码返回 `.pass` 或 `.fail`。所以，显式的错误和崩溃都会识别为失败。

接下来，实现检查特定的大小是否足以找到失败的逻辑。当然，不可能在有限的时间内对此作出肯定的回答，所以我们满足于由用户指定的重试次数：

```zig
fn run_multiple(driver: Driver, options: struct {
    size: u32,
    attempts: u32,
}) !union(enum) { pass, fail: u64 } {
    // ...
}
```

用户传入要作的尝试次数 `attempts`，如果全部成功，就返回 `.pass`，如果找到了失败，就返回特定的失败种子：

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

要生成真正的种子，需要“真正的”密码学的非确定性随机性，它由 `io.random` 来提供。

最后，对大小作搜索：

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

在这里，我们要找出使 `sut` 崩溃的最小的熵大小。如果成功，就返回种子和大小。大小的上界是预先分配的熵缓冲区中的可用空间。

搜索循环本质上是二分查找，但有一个转折：不是直接对 `size` 作二分，而是把每次迭代之间用来改变大小的 `step` 加倍。

也就是说，从小的大小和步长开始，每次迭代都把步长加倍，并加到大小上，直到遇到失败（或用完存放熵的缓冲区）。

一旦找到失败，就往另一个方向继续搜索：把步长减半，并从 `size` 中减去它，如果仍然失败，就保留较小的 `size`。

在每一步，都记录当前的大小和结果，并在最后报告最小的失败大小。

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

最后，把 Driver 的功能包装到 main 中，它以两种模式工作：要么由种子和大小来重现给定的失败，要么搜索最小的失败：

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

在终端中运行搜索例程的样子，见#link("https://asciinema.org/a/954634")[这段终端录像]。

然后，可以把最后得到的种子和大小用于 `.replay`，得到可重现的最小失败，供调试使用！

当然，如果没有可视化地展示一个可以用这种方法找到的#emph[具体的] bug，这……看起来不太令人兴奋，但问题在于，适合以这种方式来测试的有意思的系统的例子，通常需要 256 行以上才能实现。所以我把它留给你的想象，但你明白了大意：如果能使系统在“随机”输入之下失败，也就可以系统地在所有输入的空间中搜索最小的反例，而#emph[不]必给搜索器添加关于系统的知识。#link("https://matklad.github.io/2024/07/05/properly-testing-concurrent-data-structures.html")[这篇文章]也提供了一个具体的（但有些啰嗦的）例子。

完整的代码在这里：

#link("https://gist.github.com/matklad/343d13547c8bfe9af310e2ca2fbfe109")
