#import "../common.typ": *

= 面向数据的并行值驻留器 <matklad-data-oriented-parallel-value-interner>

#note[原文：#link("https://matklad.github.io/2023/04/23/data-oriented-parallel-value-interner.html")[Data Oriented Parallel Value Interner]，2023 年 4 月 23 日发布。]

本文给出一种驻留器的设计，纯属理论。它应当很快，但没有基准测试，因为我还没有实现它。所以，由于这样那样的原因，它也许根本不能用，或者慢得要命。尽管如此，我认为其中有几个巧妙的想法，很值得一说。

本文的由来是 Andrew Kelley 的#link("https://www.youtube.com/watch?v=AqDdWEiSwMM")[这次演讲]，其中指出，驻留与并行编译很难兼得。我在做 rust-analyzer 时常常思考这个问题：它为了实现增量计算和并行计算，大量依赖指针、原子引用计数和间接。

而驻留（或者更一般地说，给事物指定独一无二的身份）正是其中的一大部分。

通常，编译器驻留的是字符串，但我们今天要驻留的是树。具体说来，我们要看的是类似 Zig 编译器中 #link("https://github.com/ziglang/zig/blob/b95cdf0aeb4d4d31c0b6a54302ef61baec8f6773/src/value.zig#L20")[`Value`] 类型的东西。用简化的 RAII 风格来写，它是这样的：

```zig
const Value = union(enum) {
    // 一批没有载荷的变体。
    u1_type,
    u8_type,
    i8_type,

    // 一个数。
    u64: u64,

    // 一个声明。
    // 在 Zig 中，声明和类型也是值。
    decl: DeclIndex,

    // 只是字符串的一些字节。
    bytes: []u8,

    // 使它成为树的那种有意思的情形。
    // 结构体的实例就是这样表示的。
    aggregate: []Value,
};

const DeclIndex = u32;
```

这样的值各自单独在堆上分配，一般要通过指针来访问。Zig 的编译器还对这个结构用了几个额外的技巧，例如不为小的枚举变体分配过多的空间：

```zig
const Value = struct {
    payload: *Payload
}

// Payload 是“抽象”类型：
// 在 `tag` 之后有一些数据，
// 其类型和大小由
// 这个 `tag` 决定。
const Payload = struct {
    tag: Tag,

    pub const U64 = struct {
        base: Payload,
        data: u64,
    };

    pub const Decl = struct {
        base: Payload,
        decl: DeclIndex,
    };
}
```

但怎样驻留这些东西，才能做到：

- 值只是 `u32`，而不是完整的指针，
- 值没有重复，
- 而且即使有多个线程同时使用我们的驻留器，整个构造也能高效地工作？

让我们从并发的 `SegmentedList` 开始：

```zig
fn SegmentList(comptime T: type) type {
    return struct {
        echelons: [31]?[*]T,
    };
}
```

分段列表就像 `ArrayList`，但有一项额外的超能力：压入新的元素，不会移动旧的元素，也不会使它们失效。在普通的 `ArrayList` 中，底层存储填满时，会分配一个两倍长的切片，把旧切片中的元素复制过去，再销毁旧切片。在 `SegmentList` 中，旧的切片留在原处，只是分配一个新的。

我们要写的是驻留器，并想用 `u32` 作下标，所以至多需要存储 `1<<32` 个元素。这就意味着，`SegmentList` 至多需要 31 个段：

```
[1 << 0]T
[1 << 1]T
[1 << 2]T
...
[1 << 31]T
```

所以，可以直接“预先分配”一个数组，存放指向各段的 31 个#emph[指针]，于是有

```zig
echelons: [31]?[*]T,
```

如果想让类型更精确，甚至可以使用元组，其元素是可空指针，指向大小为二的幂的数组：

```zig
fn SegmentList(comptime T: type) type {
    return struct {
        echelons: std.meta.Tuple(get_echelons(31, T)),
    };
}

fn get_echelons(
    comptime level: usize,
    comptime T: type,
) []const type {
    if (level == 0) return &.{ ?*[1]T };
    return get_echelons(level - 1, T) ++ .{ ?*[1 << level]T };
}
```

在这样的梯队数组中取下标，仍然是 O(1) 的。各个梯队所对应的下标如下：

```
0                      = 共 1 个
1 2                    = 共 3 个
3 4 5 6                = 共 7 个
7 8 9 10 11 12 13 14   = 共 15 个
```

前 `n` 个梯队容纳 `2**n - 1` 个元素。所以，如果想找到第 `i` 个元素，先计算不超过 `i + 1` 的最大的二的幂，找出它所在的梯队，然后用 `i - (2**n - 1)` 在梯队中取下标（某些地方也许要多一个或少一个 `+1`）。

```zig
// 警告：未经测试，多半有几个 bug。

pub fn get(self: Self, index: u32) *const T {
    const e = self.get_echelon(index);
    const i = index - (1 << e - 1);
    return &self.echelons[e].?[i];
}

fn get_echelon(index: u32) u5 {
    @ctz(std.math.floorPowerOfTwo(index + 1));
}
```

注意，我们预先分配的是一个指针数组，其中的指针指向各段，而不是预先分配段本身。指针可以为空；新的段是惰性分配的，真正写入相应的下标时才分配。这个结构对并行代码非常友好。读取元素没有问题，因为元素从不重新分配。惰性地分配新梯队也很容易，因为指针的位置是固定的。也就是说，可以这样在位置 `i` 插入元素：

+ 计算梯队的下标
+ 对指针作 `@atomicLoad(.Acquire)`
+ 如果指针为空
  - 分配梯队
  - 对指针作 `@cmpxchgStrong(.Acquire, .Release)`
  - 如果交换失败，就释放多余的梯队
+ 插入元素

注意，我们不需要任何锁，甚至不需要复杂的原子操作，代价只是有时会多分配一次，白费功夫。

这个数据结构有一件事不擅长：作边界检查，以及跟踪哪些元素真正初始化了。对驻留器来说，我们可以依赖一条不变式：我们用的下标总是别人给的，因而手里有下标就意味着：

- 容纳这个元素的梯队已经分配
- 元素本身已经初始化
- 相关的先行发生关系已经建立

相反，如果凭空捏造一个下标，就可能碰到各种糟糕的行为，而且没有万无一失的办法来检查。

好，既然有了这个 `SegmentList`，要怎样使用它？

回想一下，简化的值是

```zig
const Value = union(enum) {
    // 一批没有载荷的变体。
    u1_type,
    u8_type,
    i8_type,

    // 一个数。
    u64: u64,

    // 一个声明。
    // 在 Zig 中，声明和类型也是值。
    decl: Decl,

    // 只是字符串的一些字节。
    bytes: []u8,

    // 使它成为树的那种有意思的情形。
    // 结构体的实例就是这样表示的。
    aggregate: []Value,
};

// 声明的下标。
const Decl = u32;
```

当然，我们现在要对它应用“数组的结构体”（struct of arrays），得到大概这样的东西：

```zig
const Value = u32;

const Tag = enum(u8) {
    u1_type, u8_type, i8_type,
    u64, decl, bytes, aggregate,
};

const ValueTable = struct {
    tag: SegmentList(Tag),
    data: SegmentList(u32),

    u64: SegmentList(u64),
    aggregate: SegmentList([]Value),
    bytes: SegmentList([]u8),
};
```

现在，`Value` 就是一个下标，在 `ValueTable` 的 `tag` 和 `data` 两个字段中通用。也就是说，一个下标对应五个字节的载荷，对小的值来说，这就足够了。对 `aggregate` 这样大的标签，`data` 字段存储的是另一个下标，指向相应的载荷 `SegmentList`。

也就是说，每个值都会分配一个 `tag` 元素和一个 `data` 元素，但只有真正的 `u64` 才会在 `u64` 的 `SegmentList` 中占据一个位置。

所以，现在可以写一个 `lookup` 函数，它接受值的下标，把各部分重新拼成一个值：

```zig
const ValueFull = union(enum) {
    u1_type,
    u8_type,
    i8_type,
    u64: u64,
    decl: Decl,
    bytes: []u8,
    aggregate: []Value,
};

fn lookup(self: Self, value: Value) ValueFull {
    const tag = self.tag.get(value);
    switch (tag) {
        .aggregate => return ValueFull{
            .aggregate = self.aggregate.get(self.data(value)),
        },
    }
}
```

注意，这里的 `ValueFull` 是不拥有数据的类型，它是对真正数据的#emph[引用]。还请注意，聚合量现在存储的是下标的切片，而不是指针的切片。

再来看值的创建和驻留。首先，用我们自己拥有的数据创建一个 `ValueFull`（例如，要创建聚合量，可以用栈上分配的数组作为 `[]Value` 切片的底层存储）。然后，请求 `ValueTable` 驻留这份数据：

```zig
fn intern(self: *Self, value_full: ValueFull) Value {
}
```

如果表中已有相等的值，就返回它的下标。否则，表会#emph[复制] `ValueFull` 的数据，归自己所有，并返回新分配的下标。

为了记账，需要一个包含现有各值的散列表，以及一个用来得到新下标的计数器，大概是这样：

```zig
const ValueTable = struct {
    value_set: AutoHashMapUnmanaged(Value, void),
    value_count: u32,
    tag: SegmentList(Tag),
    index: SegmentList(u32),

    u64_count: u32,
    u64: SegmentList(u64),

    aggregate_count: u32,
    aggregate: SegmentList([]Value),

    bytes_count: u32,
    bytes: SegmentList([]u8),

    pub fn intern(self: *Self, value_full: ValueFull) Value {
        ...
    }
};
```

请注意各个 `_count` 字段：`value_count` 守护 `tag` 和 `index`，而各种特定的值另有单独的计数，因为我们不想为#emph[每个]值都分配（例如）一个 `u64`。

我们的散列映射其实是一个存储 `u32` 整数的集合，但查找时用的是 `ValueFull`：要驻留一个新的 `ValueFull` 时，我们还不知道它的下标。幸好，`getOrPutAdapted` API 提供了所需的灵活性。我们可以用它来比较 `Value`（下标）和 `ValueFull`：对 `ValueFull` 求散列，发生碰撞时再逐个分量地比较。

注意，正因为作了驻留，对 `ValueFull` 求散列也可以很高效！`ValueFull` 中的任何子值都保证已经驻留，所以用浅散列就够了：只对子值的下标求散列，不必管它们的数据。

对单个线程来说，这个设计很漂亮，但怎样让它线程安全呢？最直截了当的办法，是在 `intern` 的逻辑外面套一把互斥锁。

这其实没有看起来那么糟，因为只有 `intern` 需要锁，`lookup` 完全不需要任何同步。别忘了，手里有某个值的下标，就证明这个值已经正确发布。尽管如此，我们预期会驻留大量的值，那把互斥锁几乎注定会成为争用点。而且一定的争用是不可避免的：如果两个线程要驻留两个相同的值，我们#emph[希望]它们相撞、通信，最后得到同一个共享的值。

对付争用，有一个相当普适的办法：把数据分片。在这里，可以不用

```zig
mutex: Mutex,
value_set: AutoHashMapUnmanaged(Value, void),
```

而用

```zig
mutex: [16]Mutex,
value_set: [16]AutoHashMapUnmanaged(Value, void),
```

也就是说，我们创建的散列映射不是一个，而是十六个，并用（例如）散列值的低 4 位来决定使用哪一把互斥锁和哪一个散列映射。视散列映射的结构而定，这样的锁甚至可以细到单个的桶。

这并没有解决所有的争用问题：既然多个线程现在可以同时驻留值（只要它们散列到不同的分片），所有的 `count` 变量就必须是原子的。所以，我们实质上是把唯一的全局争用点从互斥锁移到了 `value_count` 字段：每驻留一个值，它就递增一次。

可以故技重施，把所有的 `SegmentList` 也分片。但这意味着得从 `Value` 下标中拨出几位给分片编号，而且各分片不会完全均衡，还要浪费一些空间。

有更好的办法：让每个线程成批地分配下标，把原子递增的代价摊薄。也就是说，线程想分配新值时，就原子地把 `value_count` 增加（比如说）`1024`，之后一千次左右的分配都用这批下标。这样，除了 `ValueTable`，每个线程还有自己单独的 `LocalTable`：

```zig
const LocalTable = struct {
    global: *ValueTable,

    // 不变式：如果任何 `index % 1024 == 0`，
    // 就该去访问 `global`，
    // 用原子的 fetchAndAdd 重新充满我们的额度。
    value_index: u32,
    u64_index: u32,
    aggregate_index: u32,
    bytes_index: u32,
};
```

细心的读者会注意到，这里还有一项额外的好处：这样一来，每个线程分配的是连续的一块值。有理由假设，一起分配的值也会一起使用，所以将来的空间局部性有可能更好。

把一切合在一起，驻留的伪代码是这样的：

```zig
fn intern(table: *LocalTable, value_full: ValueFull) Value {
    const hash = shallow_hash(value_full);

    // 找到分片并给它加锁。
    const shard = hash & 0xF;
    let mutex = &table.global.mutex[shard];
    let value_set = &table.global.value_set[shard]

    mutex.lock();
    defer mutex.unlock();

    // 要么发现这个值已经驻留……
    const gop = value_set.get_or_put(hash, value_full, ...);
    if (gop.found_existing) return got.key_ptr.*;

    // ……要么着手为它分配新的下标

    if (table.tag_index & 0xFF == 0) {
        // 下标用完了，重新充满我们的额度！
        table.tag_index = @atomicRmw(
            u32, &table.global.value_count,
            .Add, 0xFF,
            .Relaxed,
        );
    }

    // 把下标赋给新的值，
    // 并把它放入散列映射。
    const value = table.tag_index;
    table.tag_index += 1;
    gop.key_ptr.* = value;

    // 现在初始化值。
    // 注意，此时我们仍然持有分片的互斥锁。

    switch (value_full) {
        .aggregate => |fields| {
            // 初始化标签，这是所有值共有的。
            table.global.tag.set(value, .aggregate);

            // 用同样的原子加技巧
            // 分配标签特有的数据。
            if (table.aggregate_index & 0xFF == 0) {
                table.aggregate_index = @atomicRmw(
                    u32, &table.global.aggregate_count,
                    .Add, 0xFF,
                    .Relaxed,
                );
            }
            const index = table.aggregate_index;
            table.aggregate_index += 1;

            // 使我们能由值的下标
            // 找到标签特有的数据。
            table.global.index.set(value, index);

            // `value_full` 是借用的，所以必须
            // 创建一份归我们所有的副本。
            const fields_owned = allocator.dup(fields)
                catch unreachable;

            table.global.aggregate.set(index, fields_owned);
        }
    }

    return value;
}

// 给 SegmentList 的下标赋值的代码。
// 分片的互斥锁保证对下标的独占访问。
// 不过，对梯队的访问可能会有竞争。
fn set(list: SegmentList(T), index: u32, value: T) {
    const e = list.get_echelon(index);
    const i = index - ((1 << e) - 1);

    var echelon = @atomicLoad(?[*]T, &list.echelons[e], .Acquire);
    if (echelon == null) {
        // 与其他线程竞争，来分配梯队。
        const echelon_new = allocator.alloc(T, 1 << e)
            catch unreachable;

        const modified = @cmpxchgStrong(
            ?[*]T, &list.echelons[e],
            null, echelon_new,
            .Release, .Acquire,
        );

        if (modified) |echelon_modified| {
            // 另一个线程赢了，释放我们无用的分配。
            echelon = echelon_modified
            allocator.free(echelon_new);
        } else {
            echelon = echelon_new;
        }
    }

    echelon.?[i] = value;
}
```

有一点很重要：为值指定下标之后，我们#emph[没有]立即释放互斥锁，而是一直锁着它，直到把值完整地复制到 `ValueTable` 中。如果提前释放锁，另一个线程要驻留同一个值时，虽然会得到正确的下标，却有可能访问到只初始化了一部分的数据。可以给每个值加上专用的锁（或者不如说，#link("https://github.com/ziglang/zig/blob/b95cdf0aeb4d4d31c0b6a54302ef61baec8f6773/lib/std/once.zig")[`Once`]），稍作优化：先用分片锁来指定下标，然后释放分片锁，再用值专用的锁来作真正的（可能很慢的）初始化。

今天要讲的就是这些！再说一遍，我没有实现它，所以完全不知道它实际上有多快或多慢。但最终的结果看起来相当漂亮，而且用到了许多有意思的想法：

- 有了 `SegmentList`，即使插入新元素，下标也保持稳定。

- `SegmentList` 至多有 31 个梯队，所以可以把指向它们的指针放进数组，这样读取梯队就不需要同步。

- 这样一来，用一次 CAS 就能轻松地初始化新的梯队。

- 只有创建新元素时才需要同步。只要信得过下标，就可以用它们来承载先行发生关系。

- 用“数组的结构体”来存储枚举时，可以让每种变体的数组只有所需的长度，从而节省空间。

- 对树作驻留有一项好处：散列函数变成了浅操作。

- 最优的驻留器会以一种巧妙的方式使用散列映射：用来查找的键，并不是真正存储在散列映射中的东西。关于这一点，我有两篇相关的文章，#link("https://matklad.github.io/2020/03/22/fast-simple-rust-interner.html")[#emph[快速而简单的 Rust 驻留器]]和#link("https://matklad.github.io/2020/12/28/csdi.html")[#emph[调用处依赖注入]]。

- 对共享散列映射之类的东西，分片是减少争用的有效办法。

- 对计数器来说，除了分片，还可以把递增操作合并成批。

讨论见 #link("https://old.reddit.com/r/Zig/")[/r/Zig]。
