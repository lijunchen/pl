#import "../common.typ": *

= 用 comptime 写 Zig ORM <matklad-comptime-zig-orm>

#note[原文：#link("https://matklad.github.io/2025/03/19/comptime-zig-orm.html")[Comptime Zig ORM]，2025 年 3 月 19 日发布。]

本文可以看作一篇高级 Zig 教程。我会介绍这门语言中比较独特的一些方面，容易的部分则不作解释。如果你还没有读过 #link("https://ziglang.org/documentation/0.14.0/")[Zig 语言参考手册]，不妨从那里开始。此外，我们还会学到实现关系模型的基本技巧。

读完本文，你#emph[会]学到相当大的一块 Zig，但读起来不会很轻松，所以请备好你最喜欢的饮料，舒舒服服地坐下来！

== 关于学习

对我来说，最有效的学习方法之一是做程序的#emph[玩具]版本，效果好得离谱。这比“要学编程，就去编程”稍微具体一些：我认为，花一周时间从零做一个自己的、非常糟糕的应用程序，学到的东西比在可用于生产的代码库上全职工作一年还多。本文就是现成的例子：文中的代码取自 #link("https://github.com/tigerbeetle/tigerbeetle/")[TigerBeetle]，我已经与它打了几年交道，但为本文鼓捣代码的那个晚上，我自己又学到了一堆新东西。

这种做玩具的方法，难就难在找到合适的玩具！我记得，在职业生涯的早期，有大约一年时间，我逢人就问“你最喜欢的模型问题是什么？”，却没有得到真正的答案。直到有一天，#link("https://github.com/zmactep")[\@zmacter] 问我“你试过光线追踪器吗？”，它就成了我学习程序设计语言的模型问题。说真的，如果想学 Zig，就去写一个光线追踪器，#link("https://matklad.github.io/2022/12/31/raytracer-construction-kit.html")[这里]有我的一些笔记。

== 数据库

在本文中，我们来解决另一个模型问题，我认为它特别适合用来展示 Zig 的 comptime 能力。它是 TigerBeetle 的 #link("https://github.com/tigerbeetle/tigerbeetle/blob/0.16.32/src/lsm/forest.zig")[LSM Forest] 代码的简化版本。

具体地说，我们要实现一个内存中的关系数据库，其模式在编译时就已确定。动手实现之前，先来勾勒想要的接口。

首先，定义要存储在数据库中的对象，即账户和转账：

```zig
const Account = struct {
    id: ID = @enumFromInt(0),
    balance: u128,

    pub const ID = enum(u64) { _ };
};

const Transfer = struct {
    id: ID = @enumFromInt(0),
    amount: u128,
    debit_account: Account.ID,
    credit_account: Account.ID,

    pub const ID = enum(u64) { _ };
};
```

在 Zig 中，`struct` 是一个表达式，得到匿名的结构体类型，需要显式地绑定到一个标识符：#display[`const Account = struct { ... }`]

结构体包含字段和声明。字段可以有默认值。#display[`pub const ID = enum(u64) { _ };`] 这种奇特的模式，是在 Zig 中创建整数 newtype 的惯用法。`ID` 是枚举，其底层类型是 `u64`。这个枚举没有任何显式命名的变体，但它是开放的（`_`）：任何 `u64` 数值都视为其成员。这正是我们想要的 id：一个不透明的数，类型独一无二，“是数”这一点并不外露（不能把两个 id 相加）。在转账结构体中，我们引用账户的 id：#display[`debit_account: Account.ID`]

注意，虽然 `Account.ID` 和 `Transfer.ID` 的定义完全相同，但它们是不同的类型。好好体会一下：Zig 的类型系统是名义的，但所有类型都是匿名的！

id 由数据库用自动递增的计数器来分配，零 id 则表示还没有分配 id 的新对象：#display[`id: ID = @enumFromInt(0),`]

`@enumFromInt` 和 `@intFromEnum` 是内建函数，用来在枚举与其底层整数之间转换。也可以写得更整洁：

```zig
const Account = struct {
    id: ID = .unassigned,
    balance: u128,

    pub const ID = enum(u64) {
        unassigned = 0,
        _,
    };
};
```

也就是为零加上一个显式命名的变体。

#aside[
说说内建函数。在 Zig 中，所有编译器内建函数都使用带 `@` 的特殊语法。这有些不寻常：传统上，内建函数是标准库中做了特殊标记的一些魔法函数。Zig 则大胆地为内建函数设了专门的#emph[语法]，换来的是标准库完全没有特权：它只是一个普通的库，碰巧与编译器一起分发，并没有特殊的能力。
]

#divider

#aside[
说说类型推断。Zig 在这方面恰到好处：

- 表达式中很少需要写出类型，
- #emph[确实]需要写出的地方，读代码的人通常也不能一眼看出类型，
- 函数签名总是写明类型，
- 而且推断算法直接而简单。

具体地说，Zig 不作 Hindley-Milner 推断（先收集约束、再求解约束的两个阶段），而是直接由子表达式的类型推断出表达式的类型，只是多了一点小花样：如果已经从别处知道了结果的类型，就把它向下传播。某些语法和内建函数会利用这种已知的结果类型。来看把 id 默认为零的两种写法：

```zig
id: ID = .unassigned,
id: ID = @enumFromInt(0),
```

在这里，结果类型是已知的，即 `ID`。所以，Zig 对 `.unassigned` 求值时，知道结果类型必须是 `ID`，就把这种简写“脱糖”为 `ID.unassigned`（类型不必叫得出名字）。类似地，`@enumFromInt` 要转换成哪个枚举类型，也取自结果类型。如果从上下文中无从得知这个类型，就会产生编译错误，可以用类型归属的内建函数 `@as` 来修正：

```zig
// 编译错误：是*哪个*枚举？
const mystery = @enumFromInt(0);

const mystery = @as(ID, @enumFromInt(0));
```

注意，Zig 不需要类型归属的#emph[语法]，只用一个内建函数。
]

好，我们有了账户和转账，两者的 id 都由数据库分配；账户有余额，转账有金额，并引用两个账户：

```zig
const Account = struct {
    id: ID = @enumFromInt(0),
    balance: u128,

    pub const ID = enum(u64) { _ };
};

const Transfer = struct {
    id: ID = @enumFromInt(0),
    amount: u128,
    debit_account: Account.ID,
    credit_account: Account.ID,

    pub const ID = enum(u64) { _ };
};
```

现在，由模式来定义数据库：

```zig
const DBType = @import("./db.zig").DBType;

const DB = DBType(.{
    .tables = .{
        .account = Account,
        .transfer = Transfer,
    },
    .indexes = .{
        .transfer = .{
            .debit_account, .credit_account,
        },
    },
});
```

这里内容不少。首先，我们用内建函数 `@import`（看，又不需要专门的语法！）导入 `DBType` 函数。`DBType` 是类型构造子：它接受数据库的模式，返回数据库的类型。在这个模式中，我们要求有两个表，即账户和转账，还要求在转账的外键上建立索引。

`DBType` 的实现是本文的重头戏，但现在先来看怎样使用它。我们来写一个函数，把一笔转账加入数据库：

```zig
fn create_transfer(
    db: *DB,
    gpa: std.mem.Allocator,
    debit_account: Account.ID,
    credit_account: Account.ID,
    amount: u128,
) !?Transfer.ID {
    ...
}
```

Zig 没有全局分配器，所以任何需要分配内存的东西都接受一个分配器参数。`std.mem.Allocator` 是动态分派的：它内部有一个指针，指向特定分配器的状态，类型已抹去；还有一个指向虚表的指针：

```zig
const Allocator = struct {
    ptr: *anyopaque,
    vtable: *const VTable,

    pub const VTable = struct {
        alloc: *const fn (
            *anyopaque,
            len: usize,
            alignment: Alignment,
            ret_addr: usize,
        ) ?[*]u8,
        ...
    };
};
```

这就是手工编写的 trait 对象。`gpa` 代表通用分配器，从代码的角度看，它用起来与全局分配器差不多。你还会经常看到 `arena: Allocator`，表示不需要逐个对象地释放内存；或者 `scratch: Allocator`，表示这块内存可以用于函数内部的短期分配，但函数返回之后就不能再用。

往内存中的数据库插入新对象可能会分配内存，所以需要分配器参数；相应地，结果类型也需要表明分配可能失败，感叹号（`!`）就是为此而设的。

这个操作还可能因为另一个原因而失败：转账本身可能无效（例如，余额不足）。为简单起见，我用返回 `null`（而不是 `Transfer.ID`）来表示这种情形，所以有问号（`?`）。

#aside[
在 Zig 中，类型的写法总是前缀形式，没有例外。例如，#display[`[2]?struct { r: u8, g: u8, b: u8 }`] 是由两个可选的颜色三元组构成的数组。
]

来看 `create_transfer` 的实现：

```zig
if (debit_account == credit_account) return null;
const dr = db.account.get(debit_account) orelse
    return null;
const cr = db.account.get(credit_account) orelse
    return null;
if (dr.balance < amount) return null;
if (cr.balance > std.math.maxInt(u128) - amount) return null;

db.account.update(.{
    .id = debit_account,
    .balance = dr.balance - amount,
});
db.account.update(.{
    .id = credit_account,
    .balance = cr.balance + amount,
});
return try db.transfer.create(gpa, .{
    .debit_account = debit_account,
    .credit_account = credit_account,
    .amount = amount,
});
```

Zig 不要求在 if 的主体周围加花括号，所以“守卫”式的 if 很简洁。它自带自动格式化工具，所以几乎不可能因缩进而产生误解。`db.account.get(credit_account)` 按 id 查找账户。账户可能存在，也可能不存在，这个函数的返回类型是 `?Account`。Zig 的 `orelse` 用来拆开可选值。`return` 表达式的类型是 `noreturn`（Rust 的 `!`），所以 `cr` 和 `dr` 的类型就是 `Account`，不带问号。也可以不 `return`，而是在 `orelse` 后面给出某个默认的 `Account`。

只有这一行需要显式写出类型，来帮助类型推断：#display[`if (cr.balance > std.math.maxInt(u128) - amount) return null;`]

我们把类型 `u128` 传给 `maxInt` 函数。这种地方，要是用上精巧聪明的类型推断算法，就可以查看周围的上下文，#emph[推断]出类型，但 Zig 有意要求用户在这样的情形下把它写出来。

检查完余额之后，我们让数据库更新两个余额，并保存新的转账对象。只有 `transfer.create` 调用得到了分配器，所以一眼就能看出，函数中只有这一部分可能分配内存。

== 使用示例

现在，来写一个测试程序：

```zig
pub fn main() !void {
    ...
}
```

我们要分配内存，所以可能会失败，所以返回 `!void`。这就需要分配器：

```zig
var gpa_instance: std.heap.DebugAllocator(.{}) = .{};
const gpa = gpa_instance.allocator();
```

`gpa_instance` 是具体的分配器，类型是 `std.heap.DebugAllocator(.{})`。它的所有字段都以默认值初始化。对 `= .{}` 求值时，Zig 知道结果类型，所以知道是#emph[哪些]字段采用默认值。

`gpa` 是我们的 trait 对象。它内部有一个指向 `gpa_instance` 的指针。`gpa_instance` 的状态会改变，所以需要声明为 `var`。而 `gpa` 只是一对指针，指针本身不会改变，所以可以声明为 `const`，这类似于在 Rust 中这样写

```rust
let mut x = 92;
let r = &mut x; // r 上没有 mut！
```

由于 Zig 不在类型系统中跟踪别名，要弄清什么东西在什么时候可能被修改，一般比在 Rust 中更难。

这个示例还需要一些随机数，做法类似：一个具体的伪随机数生成器，加一个动态分派的 trait 对象 / 虚表：

```zig
var random_instance = std.Random.DefaultPrng.init(92);
const random = random_instance.random();
```

最后，创建数据库的实例：

```zig
var db: DB = .{};
// defer db.deinit(gpa);
```

`DB` 会分配内存，所以绝对需要一个 deinit 函数来释放它。但我没有把它写进本教程，因为那是一些没什么启发性的苦活。

首先，只创建两个账户和一笔转账：

```zig
const alice: Account.ID =
    try db.account.create(gpa, .{ .balance = 100 });

const bob: Account.ID =
    try db.account.create(gpa, .{ .balance = 200 });

const transfer: ?Transfer.ID =
    try create_transfer(&db, gpa, alice, bob, 100);

assert(transfer != null);
```

到目前为止，这就像是一个多绕了几步的散列映射，还没有用到任何关系方面的东西。很快就会用到，但先得有一些假数据。为了更真实一点，我们不把转账均匀地分给各个账户，而是让最热门的 20% 的账户占去 80% 的转账：

```zig
fn pareto_index(random: std.Random, count: usize) usize {
    assert(count > 0);
    const hot = @divFloor(count * 2, 10);
    if (hot == 0) return random.uintLessThan(usize, count);
    if (random.uintLessThan(u32, 10) < 8) {
        return pareto_index(random, hot);
    }
    return hot + random.uintLessThan(usize, count - hot);
}
```

这里没有什么新东西：`@divFloor` 是另一个内建函数（它就是 `/`，只是名字表明了意图）；想从 random 中得到什么类型，需要显式地传进去，而不是留给类型推断（和读代码的人）去猜。

往数据库里填数据的循环，稍微更有意思一些：

```zig
var accounts: std.ArrayListUnmanaged(Account.ID) = .empty;
defer accounts.deinit(gpa);

const account_count = 100;
try accounts.ensureTotalCapacity(gpa, account_count);

accounts.appendAssumeCapacity(alice);
accounts.appendAssumeCapacity(bob);
while (accounts.items.len < account_count) {
    const account = try db.account.create(gpa, .{ .balance = 1000 });
    accounts.appendAssumeCapacity(account);
}

const transfer_count = 100;
for (0..transfer_count) |_| {
    const debit = pareto_index(random, account_count);
    const credit = pareto_index(random, account_count);
    const amount = random.uintLessThan(u128, 10);
    _ = try create_transfer(
        &db,
        gpa,
        accounts.items[debit],
        accounts.items[credit],
        amount,
    );
}
```

生成的账户 id 需要存在某处，所以使用 `ArrayList`。Zig #emph[强烈]鼓励你把内存分配合并成批，所以我们一次性为一百个账户预先分配空间，之后追加时就#emph[不用]再传入 `gpa`。为简单起见，我们没有为数据库实现预留 API，所以创建账户或转账时确实需要 `gpa`。

在 Zig 中，不使用返回值是编译错误，所以需要用 `_ =` 来忽略创建转账的结果。

最后，来到教程的关系部分，我们要作一次有点难度的查找。首先，查询从 `alice` 到任何人的所有转账，然后专门查询 `alice` 与 `bob` 之间的转账：

#listing(highlight: "2-5,14-17")[
```zig
var transfers_buffer: [10]Transfer = undefined;
const alice_transfers = db.transfer.filter(
    .{ .debit_account = alice },
    &transfers_buffer,
);
for (alice_transfers) |t| {
    std.debug.print("alice: from={} to={} amount={}\n", .{
        t.debit_account,
        t.credit_account,
        t.amount,
    });
}

const alice_to_bob_transfers = db.transfer.filter(
    .{ .debit_account = alice, .credit_account = bob },
    &transfers_buffer,
);
for (alice_to_bob_transfers) |t| {
    std.debug.print("alice to bob: from={} to={} amount={}\n", .{
        t.debit_account,
        t.credit_account,
        t.amount,
    });
}
```
]

有意思的部分作了高亮。我们可以让数据库筛选转账对象，只留下属性相符的。用蛮力循环遍历所有转账也能做到。但既然认真对待关系模型，你显然希望更快！不知这是否与声明 `DB` 时加入的索引有关？

再说 Zig 特有的一点：我不想为结果分配内存，也不想费心使用迭代器，所以传入一个分配在栈上的输出缓冲区。

== 动手吧

到目前为止，`db.zig` 仍然神秘，我们只有它的接口：

```zig
const std = @import("std");
const assert = std.debug.assert;

const DBType = @import("./db.zig").DBType;

const Account = struct {
    id: ID = @enumFromInt(0),
    balance: u128,

    pub const ID = enum(u64) {
        unassigned,
        _,
    };
};

const Transfer = struct {
    id: ID = @enumFromInt(0),
    amount: u128,
    debit_account: Account.ID,
    credit_account: Account.ID,

    pub const ID = enum(u64) { _ };
};

const DB = DBType(.{
    .tables = .{
        .account = Account,
        .transfer = Transfer,
    },
    .indexes = .{
        .transfer = .{
            .debit_account, .credit_account,
        },
    },
});

fn create_transfer(
    db: *DB,
    gpa: std.mem.Allocator,
    debit_account: Account.ID,
    credit_account: Account.ID,
    amount: u128,
) !?Transfer.ID {
    if (debit_account == credit_account)
        return null;
    const dr = db.account.get(debit_account) orelse
        return null;
    const cr = db.account.get(credit_account) orelse
        return null;
    if (dr.balance < amount) return null;
    if (cr.balance > std.math.maxInt(u128) - amount) return null;

    db.account.update(.{
        .id = debit_account,
        .balance = dr.balance - amount,
     });
    db.account.update(.{
        .id = credit_account,
        .balance = dr.balance + amount,
     });
    return try db.transfer.create(gpa, .{
        .debit_account = debit_account,
        .credit_account = credit_account,
        .amount = amount,
    });
}

pub fn main() !void {
    var gpa_instance: std.heap.DebugAllocator(.{}) = .{};
    const gpa = gpa_instance.allocator();

    var random_instance = std.Random.DefaultPrng.init(92);
    const random = random_instance.random();

    var db: DB = .{};
    // defer db.deinit(gpa);

    const alice: Account.ID =
        try db.account.create(gpa, .{ .balance = 100 });
    const bob: Account.ID =
        try db.account.create(gpa, .{ .balance = 200 });
    const transfer =
         try create_transfer(&db, gpa, alice, bob, 100);
    assert(transfer != null);

    var accounts: std.ArrayListUnmanaged(Account.ID) = .empty;
    defer accounts.deinit(gpa);

    const account_count = 100;
    try accounts.ensureTotalCapacity(gpa, account_count);

    accounts.appendAssumeCapacity(alice);
    accounts.appendAssumeCapacity(bob);
    while (accounts.items.len < account_count) {
        const account =
            try db.account.create(gpa, .{ .balance = 1000 });
        accounts.appendAssumeCapacity(account);
    }

    const transfer_count = 100;
    for (0..transfer_count) |_| {
        const debit = pareto_index(random, account_count);
        const credit = pareto_index(random, account_count);
        const amount = random.uintLessThan(u128, 10);
        _ = try create_transfer(
            &db,
            gpa,
            accounts.items[debit],
            accounts.items[credit],
            amount,
        );
    }

    var transfers_buffer: [10]Transfer = undefined;
    const alice_transfers = db.transfer.filter(
        .{ .debit_account = alice },
        &transfers_buffer
    );
    for (alice_transfers) |t| {
        std.debug.print("alice: from={} to={} amount={}\n", .{
            t.debit_account,
            t.credit_account,
            t.amount,
        });
    }
    std.debug.print("\n\n", .{});

    const alice_to_bob_transfers = db.transfer.filter(
        .{ .debit_account = alice, .credit_account = bob },
        &transfers_buffer,
    );
    for (alice_to_bob_transfers) |t| {
        std.debug.print("alice to bob: from={} to={} amount={}\n", .{
            t.debit_account,
            t.credit_account,
            t.amount,
        });
    }
}

fn pareto_index(random: std.Random, count: usize) usize {
    assert(count > 0);
    const hot = @divFloor(count * 2, 10);
    if (hot == 0) return random.uintLessThan(usize, count);
    if (random.uintLessThan(u32, 10) < 8) return pareto_index(random, hot);
    return hot + random.uintLessThan(usize, count - hot);
}
```

如果想得到本文 90% 的收获，我#emph[强烈]建议你就此打住，把上面的代码复制到自己的 `main.zig` 中，试着自己写出 `db.zig`。我确实认为这是极好的练习，比任何博客文章都更能让你学会。当然，它会花#emph[更多]时间，但平均每分钟学到的东西也更多。

如果你满足于 10%，就继续读！而如果想要 100%，就先自己实现一遍，再回到这里！

== 表

我们会从头开始构建 `db.zig`。一切都会说得通的！到最后。

我们的基本数据结构是一个有序的值列表。在这里，恳请读者暂且不要较真：真正的数据库会使用能高效地查找和修改的数据结构，如 B 树或 LSM 树。而在本教程中，我们用简单的有序数组就好，对 O(N) 的插入和删除睁一只眼闭一只眼。

值按特定的字段排序。例如，我们按 id 来给转账排序。所以，创建转账的“表”时，需要传入键的类型、值的类型，以及提取和比较键的函数：

```zig
const TransfersTable = TableType(Transfer.ID, Transfer, struct {
    pub fn key_fn(value: Transfer) Transfer.ID {
        return value.id;
    }
    pub fn key_cmp(lhs: Transfer.ID, rhs: Transfer.ID) std.math.Order {
        return std.math.order(@intFromEnum(lhs), @intFromEnum(rhs));
    }
});
```

相应的声明如下：

```zig
fn TableType(
    comptime KeyType: type,
    comptime ValueType: type,
    comptime Functions: type,
) type {
    const key_fn = Functions.key_fn;
    const key_cmp = Functions.key_cmp;

    return struct {
        ...
    };
}
```

这是一个类型构造子函数，它接受一批类型作为参数，返回新的类型。这样的函数只能在编译时调用。与 JVM 之类的不同，Zig 不能在运行时创建新类型。

把函数表包装成 `Functions` 类型来传递，是 Zig 的一种古怪惯用法。更自然的做法是使用下面的签名：

```zig
fn TableType(
    comptime KeyType: type,
    comptime ValueType: type,
    comptime key_fn: fn(value: ValueType): KeyType,
    comptime key_cmp: fn(lhs: KeyType, rhs: KeyType): std.math.Order,
) type
```

但这个版本在调用处用起来更痛苦。`struct` 在 Zig 中是表达式，可以就地声明；`fn` 却不是表达式，不能就地声明函数，除非使用另一种 Zig 惯用法：

```zig
const my_function = struct {
    fn double(x: u32) u32 { return x * 2; }
}.double;
```

表的实现如下：

```zig
struct {
    values: std.ArrayListUnmanaged(Value) = .empty,

    pub const Key = KeyType;
    pub const Value = ValueType;
    const Table = @This();

    pub fn search(
        table: *const Table,
        key: Key,
        start_index: usize,
    ) usize {
        return start_index + std.sort.lowerBound(
            Value,
            table.values.items[start_index..],
            key,
            compare_fn,
        );
    }

    fn compare_fn(key: Key, value: Value) std.math.Order {
        return key_cmp(key, key_fn(value));
    }

    pub fn get(table: *const Table, key: Key) ?Value {
        const index = table.search(key, 0);
        if (index >= table.values.items.len) return null;

        const value = table.values.items[index];
        if (key_cmp(key, key_fn(value)) != .eq) return null;

        return value;
    }

    pub fn reserve(
        table: *Table,
        gpa: std.mem.Allocator,
        extra: usize,
    ) !void {
        try table.values.ensureUnusedCapacity(gpa, extra);
    }

    pub fn insert(table: *Table, value: Value) void {
        assert(table.values.unusedCapacitySlice().len > 0);
        const index = table.search(key_fn(value), 0);
        table.values.insertAssumeCapacity(index, value);
    }

    pub fn remove(table: *Table, value: Value) void {
        const index = table.search(key_fn(value), 0);
        const removed = table.values.orderedRemove(index);
        assert(std.meta.eql(value, removed));
    }
};
```

`search` 函数用二分查找，在值列表中寻找与给定的 `key` 相对应的下标。为了方便调用处（后面会看到），还传入了查找的起始下标。例如，它对分页风格的 API 很有用，可以把下标当作游标。

`get` 函数用 `search` 找到下标，再检查是否精确匹配。

对 `insert` 函数，我们#emph[确实]实现了预留模式：把分配内存与修改数据结构拆成两个函数。修改本身不会失败，前提是已经作过预留。

如前所述，`insert` / `remove` 用的是朴素的线性 memcpy，但我们假装它其实是对数的。

另一处不现实的简化是，我们的 API 是标量的：一次只插入或删除一项。而 Zig 和关系模型都强烈鼓励一次操作一批对象，即#link("https://matklad.github.io/2023/11/15/push-ifs-up-and-fors-down.html")[把 `for` 往下推]：#display[`pub fn insert(table: *Table, values: []const Value) void`]

即使用朴素的数组列表，批量版本的运行时间也是 O(N + K log K)，比标量版本重复 K 次的 O(N K) 快得多。但批量化就留给读者作练习吧。

== 索引

现在来到教程的关系模型部分。如果有

```zig
const TransfersTable = TableType(Transfer.ID, Transfer, struct {
    pub fn key_fn(value: Transfer) Transfer.ID {
        return value.id;
    }
    pub fn key_cmp(lhs: Transfer.ID, rhs: Transfer.ID) std.math.Order {
        return std.math.order(@intFromEnum(lhs), @intFromEnum(rhs));
    }
});
```

就可以高效地按 id 来查找转账。那么，怎样才能按（比如说）借方账户的 id 来筛选转账呢？

办法是加入第二个有序列表，存储由 #display[`(Account.ID, Transfer.ID)`] 组成的对。

这样一来，如果想要 alice 转出的所有转账，就可以在第二个列表中用二分查找来寻找 alice 的账户 ID，取得相应的转账 id，再到第一个列表中查出转账：

```
Transfers:
id=1 debit_account=alice    credit_account=bob
id=2 debit_account=charley  credit_account=bob
id=3 debit_account=alice    credit_account=charley

Index:
debit_account=alice   id=1
debit_account=alice   id=3
debit_account=charley id=2
```

这之所以行得通，是因为我们能让两个列表保持同步。创建转账时，既把它插入 Transfers 表，也把相应的对插入索引表。删除也是类似。

== 实现索引

我们来实现索引表。从这里开始，就要真正用到 `comptime` 了。索引表有两个参数：类型（如 `Transfer`），以及要建立索引的字段名（如 `.debit_account`）：

```zig
const TransferDebitAccountIndex =
    IndexTableType(Transfer, .debit_account);
```

签名如下：

```zig
fn IndexTableType(
    comptime Value: type,
    comptime field: std.meta.FieldEnum(Value),
) type {
    ...
}
```

这是一个类型构造子，接受类型，返回类型。#display[`std.meta.FieldEnum(Value)`] 调用返回一个枚举，其变体就是 `Value` 的各个字段。例如，我们的 `Transfer` 是

```zig
const Transfer = struct {
    id: ID,
    amount: u128,
    debit_account: Account.ID,
    credit_account: Account.ID,
};
```

所以相应的 `FieldEnum` 会是这样的：

```zig
const TransferFieldEnum = enum {
    id,
    amount,
    debit_account,
    credit_account,
};
```

现在是主体：

```zig
fn IndexTableType(
    comptime Value: type,
    comptime field: std.meta.FieldEnum(Value),
) type {
    const FieldType = @FieldType(Value, @tagName(field));

    const Pair = struct {
        field: FieldType,
        id: Value.ID,
    };

    return TableType(Pair, Pair, struct {
        pub fn key_fn(value: Pair) Pair {
            return value;
        }

        pub fn key_cmp(lhs: Pair, rhs: Pair) std.math.Order {
            return order_by(Pair, lhs, rhs, &.{ .field, .id });
        }
    });
}
```

归根结底，我们想把工作交给现有的 `TableType`，因为存储有序列表的逻辑它已经实现了。在这里，列表的项是由字段类型和值的 id 组成的对。有必要解释一下 #display[`const FieldType = @FieldType(Value, @tagName(field));`] 这句咒语。`FieldEnum` 是库层面的抽象，而元编程的内建函数，如 `@FieldType` 或 `@field`，用的是字符串形式的字段名（当然是在编译时）。`@tagName` 把 `.debit_account` 转换为 `"debit_account"`。我们#emph[不是非]用 `FieldEnum` 不可，全都用字符串也行，但 `FieldEnum` 有两个好处：

- 类型错误更早暴露：用不存在的字段来调用 `IndexTableType`，会在调用处报错，而不是在定义处。
- 便于 grep：在 Zig 中，访问字段在语法上总是写成 `.debit_account`，所以元编程时也遵循同样的约定，文本搜索就不会漏掉它。

表的 `Key` 是整个 `Pair`。也就是说，我们不仅按字段的值排序，还按 ID 排序，这样，查找某个字段值所对应的所有 id 时，得到的就是有序的列表。所以，`key_fn` 是恒等函数：

```zig
pub fn key_fn(value: Pair) Pair {
    return value;
}
```

在 `key_cmp` 中，我们想先按 `field` 比较，再按 `id` 比较。手工来写也可以，但在这里也来点元编程更有趣：

```zig
pub fn key_cmp(lhs: Pair, rhs: Pair) std.math.Order {
    return order_by(Pair, lhs, rhs, &.{ .field, .id });
}

fn order_by(
    comptime T: type,
    lhs: T,
    rhs: T,
    comptime fields: []const std.meta.FieldEnum(T),
) std.math.Order {
    ...
}
```

`order_by` 是我们的第一个混合模式函数：有些参数是 `comptime` 的，有些则是运行时的。它比较两个 `T`，方法是依次比较各个相应字段的值，一发现不相等就返回。这里用到了 `inline for`：

```zig
fn order_by(
    comptime T: type,
    lhs: T,
    rhs: T,
    comptime fields: []const std.meta.FieldEnum(T),
) std.math.Order {
    inline for (fields) |field| {
        const order = order_enums(
            @field(lhs, @tagName(field)),
            @field(rhs, @tagName(field)),
        );
        if (order != .eq) return order;
    }
    return .eq;
}
```

由于字段的列表在编译时就已知道，循环会完全展开，实际生成的代码就是一连串直接的比较。`@field` 根据 `comptime` 的字段名从值中取得字段。`order_enums` 是一个小小的辅助函数，既能比较数，也能比较枚举：

```zig
fn order_enums(lhs: anytype, rhs: @TypeOf(lhs)) std.math.Order {
    return switch (@typeInfo(@TypeOf(lhs))) {
        .int => std.math.order(lhs, rhs),
        .@"enum" => std.math.order(
            @intFromEnum(lhs),
            @intFromEnum(rhs),
        ),
        else => comptime unreachable,
    };
}
```

内建函数 `@typeInfo` 可以对类型的结构作反射。特别是，它把类型分为结构体、联合、枚举、整数等等，正是我们需要的。这里有个小麻烦：`enum` 是关键字，所以 `@typeInfo` 的 `enum` 变体写成 `@"enum"`。`@""` 语法可以把任何字符串用作 Zig 标识符，也就能用来转义关键字。

索引基本上就是这样！现在，我们有了主表（对象表），以及若干索引表。下一步是把它们捆绑在一起，保证各表之间的一致性。

== 捆绑

接下来要构建的是 `Bundle`。它接受一个类型，以及一个字段列表，说明要在哪些字段上建立索引；它提供创建和查找值的 API，同时维持索引的一致性：

```zig
pub fn BundleType(
    comptime Value: type,
    comptime indexed_fields: []const std.meta.FieldEnum(Value),
) type
```

有了 `Bundle`，终于可以解释最初的那个数据库是什么了：

```zig
const DB = struct {
    account: BundleType(Account, &.{}),
    transfer: BundleType(Transfer, &.{
        debit_account,
        credit_account,
    }),
}
```

下面则是我们已经用过、现在要来实现的 API：

```zig
var db: DB = ...;
try db.account.create(gpa, .{ .balance = 100 });
db.account.update(.{ .id = debit_account, .balance = dr.balance - amount });
db.account.get(debit_account);

try db.transfer.create(gpa, .{
    .debit_account = debit_account,
    .credit_account = credit_account,
    .amount = amount,
})

db.transfer.filter(
    .{ .debit_account = alice, .credit_account = bob },
    &transfers_buffer,
);
```

开始吧：

```zig
pub fn BundleType(
    comptime Value: type,
    comptime indexed_fields: []const std.meta.FieldEnum(Value),
) type {
    return struct {
        id_counter: u64 = 0,

        objects: TableType(Value.ID, Value, struct {
            pub fn key_fn(value: Value) Value.ID {
                return value.id;
            }
            pub fn key_cmp(
                lhs: Value.ID,
                rhs: Value.ID,
            ) std.math.Order {
                return std.math.order(
                    @intFromEnum(lhs),
                    @intFromEnum(rhs),
                );
            }
        }) = .{},

        indexes: ???,

        const Bundle = @This();

        pub fn get(bundle: *Bundle, id: Value.ID) ?Value {
            return bundle.objects.get(id);
        }

        ...
    }
}
```

基本的结构很清楚：有 `id_counter`，创建值时用它来分配新的 id；有对象表，存储有序的值，直接支撑 `get` 方法；然后是索引，它比较棘手。对转账，我们在 `debit_account` 和 `credit_account` 上建立索引，希望 `indexes` 是这样的：

```zig
indexes: struct {
    debit_account:  IndexTableType(Transfer, .debit_account),
    credit_account: IndexTableType(Transfer, .credit_account),
}
```

所以，需要遍历传入的 `indexed_fields`，创建一个结构体，其中每个索引对应一个字段。这正是我们要做的：

```zig
indexes: blk: {
    var fields: [indexed_fields.len]std.builtin.Type.StructField =
        undefined;
    for (indexed_fields, 0..) |indexed, i| {
        const Type = IndexTableType(Value, indexed);
        fields[i] = .{
            .name = @tagName(indexed),
            .type = Type,
            .default_value_ptr = &(Type{}),
            .is_comptime = false,
            .alignment = @alignOf(Type),
        };
    }
    break :blk @Type(.{ .@"struct" = .{
        .layout = .auto,
        .is_tuple = false,
        .decls = &.{},
        .fields = &fields,
    } });
} = .{},
```

倒着读，就容易理解得多：

- `break :blk` 从标记为 `blk:` 的块中“返回”一个值，这是“一切都是表达式”的 Zig 版本，更有命令式的味道。
- 我们返回的是 `@Type`。`@Type` 是 `@TypeInfo` 的逆，也就是说，不太严谨地讲，#display[`@Type(@TypeInfo(T)) == T`。]即传入类型的描述，得到类型。我们想得到一个带字段的结构体，所以传入 `@"struct"` 和字段的数组。
- `fields` 的每个元素都是 #display[`std.builtin.Type.StructField`，]即字段的描述，也就是它的类型、名字和默认值。
- 类型是 #display[`const Type = IndexTableType(Value, indexed);`]也就是 `Value` 的 `indexed` 字段的索引表。
- 名字就是所索引的字段的名字。
- 而默认值就是 `Type` 的默认值。
- 最后，需要 `indexed_fields.len` 个字段。

有了所有的表，`create` 和 `update` 就比较直截了当了。`create` 需要把相应的值插入对象表和所有的索引：

```zig
pub fn create(
    bundle: *Bundle,
    gpa: std.mem.Allocator,
    value: Value,
) !Value.ID {
    assert(@intFromEnum(value.id) == 0);

    try bundle.objects.reserve(gpa, 1);
    inline for (indexed_fields) |field| {
        try @field(bundle.indexes, @tagName(field))
                .reserve(gpa, 1);
    }
    errdefer comptime unreachable;

    bundle.id_counter += 1;
    const id: Value.ID = @enumFromInt(bundle.id_counter);

    var value_with_id = value;
    value_with_id.id = id;

    bundle.objects.insert(value_with_id);
    inline for (indexed_fields) |indexed_field| {
        const field = @tagName(indexed_field);
        @field(bundle.indexes, field)
            .insert(.{ .field = @field(value, field), .id = id });
    }

    return id;
}
```

首先断言 id 是 0，因为分配 id 是我们的事！但在此之前，先在所有表中为新的一项预留空间。函数中只有这里会分配内存，也只有这里可能失败。那句神秘的 #display[`errdefer comptime unreachable`] 是 Zig 的绕口令，意思是在函数的这一点之后不可能再发生错误。把预留内存与实际的修改分开，有助于确保即使碰到内存错误，数据结构也保持一致。

假如没有把可能失败的 `reserve` 与不会失败的 `insert` 分开，而是在 `insert` 内部分配内存，就可能出现值只插入了#emph[一部分]索引的情形。

必须承认，内存分配出错时的这类问题，能不能始终处理得当，我深表怀疑。我个人属于“OOM 就中止”那一派。来个小测验：在前面看过的代码中，有一处#emph[没有]正确处理这个问题，你注意到了吗？

开场白说完了，真正的逻辑很简单：

- 分配 id，
- 把值插入对象表，
- 然后，对每个有索引的字段，把 `(id, field)` 对插入相应的索引树。`inline for` 循环保证在编译时完全展开。

照例，用 `@field` 来按名字取得字段（可以对比 JavaScript 的 `obj.foo` 与 `obj[foo]`）。

`update` 还要更简单，因为不需要分配新的内存。只要删除旧的值，插入新的值就行：

```zig
pub fn update(bundle: *Bundle, value_new: Value) void {
    const id = value_new.id;
    assert(@intFromEnum(id) != 0);
    const value_old = bundle.get(value_new.id).?;
    assert(value_old.id == id);

    bundle.objects.remove(value_old);
    bundle.objects.insert(value_new);

    inline for (indexed_fields) |indexed_field| {
        const field = @tagName(indexed_field);
        @field(bundle.indexes, field).remove(.{
            .field = @field(value_old, field),
            .id = id,
         });
        @field(bundle.indexes, field).insert(.{
            .field = @field(value_new, field),
            .id = id,
         });
    }
}
```

虽然简单，但整个关系模型靠的就是这个技巧。请看我们怎样保持索引的一致性：先查出旧的值，再从索引中删除相应的旧对。

如果觉得这太容易了，别担心，接下来是 `filter`，它是整个练习中最难的 :)

== 归并排序连接

让我们重温原来的例子：

```zig
var transfers_buffer: [10]Transfer = undefined;
const alice_to_bob_transfers = db.transfer.filter(
    .{ .debit_account = alice, .credit_account = bob },
    &transfers_buffer,
);
for (alice_to_bob_transfers) |t| {
    std.debug.print("alice to bob: from={} to={} amount={}\n", .{
        t.debit_account,
        t.credit_account,
        t.amount,
    });
}
```

`filter` 接受筛选条件，即对#emph[一部分]有索引的字段的相等条件。然后，它把符合所有条件的对象尽可能多地填入输出缓冲区。怎样才能高效地做到？

回想一下，索引表先按字段的值排序，再按对象的 ID 排序。所以，要找出所有满足 #display[`.debit_account = alice`] 的转账，就在借方账户的索引中用二分查找来寻找以 `alice` 开头的对。类似地，在另一个索引表中作二分查找，可以找出所有满足 #display[`.credit_account = bob`] 的转账。

在两个索引中，我们各得到一个由对组成的切片，第一分量分别是 `alice` 和 `bob`。而且，这些对的#emph[第二]分量是有序的转账 id！所以，要找出同时符合两个条件的 id，只需#emph[归并]两个有序的 id 序列！

现在，把它推广到任意数目的索引：

```zig
pub fn filter(bundle: *Bundle, query: anytype, out: []Value) []Value {
}
```

`query` 参数的类型其实写不出来，所以这里使用 Zig 的 `anytype`。这#emph[不是]动态类型，而是极致的单态化：每种不同类型的 `query`，都会生成一份新的 `filter` 函数。

首先，对 `query` 作反射，弄清需要取交的索引表有多少个：

```zig
const fields = comptime std.meta.fieldNames(@TypeOf(query));
```

然后，设置一批下标（`ijk` 那种下标，不是数据库的索引）：输出缓冲区的下标、对象表的下标，以及每个索引表各一个下标：

```zig
var out_index: usize = 0;
var object_index: usize = 0;
var indexes: [fields.len]usize = @splat(0);
```

然后，在每个索引表中，取得由符合查询的对组成的切片。最好是有 `fields.len` 个局部变量，每个查询字段一个，但 Zig 不允许通过反射来创建局部变量。

但可以只用一个变量，让它是由切片组成的元组。要创建这样的东西，首先需要创建它的类型：

```zig
const TupleOfSlices = comptime blk: {
    var components: [fields.len]type = undefined;
    for (0..fields.len) |i| {
        const IndexTable = @FieldType(
            @TypeOf(bundle.indexes),
            fields[i],
        );
        const Pair = IndexTable.Value;
        components[i] = []Pair;
    }
    break :blk std.meta.Tuple(&components);
};

var slices: TupleOfSlices = undefined;
```

然后，就可以用 `search` 函数来找出实际的切片：

```zig
var slices: TupleOfSlices = undefined;

inline for (fields, 0..) |field, i| {
    const index = @field(bundle.indexes, field).search(.{
        .field = @field(query, field),
        .id = @enumFromInt(0),
    }, 0);
    slices[i] = @field(bundle.indexes, field)
        .values.items[index..];
}
```

现在是归并算法本身。我们用手指指着每个切片，每一步都推进那些指向最小 ID 的手指。如果某个时候，所有手指都指向同一个 id，就取得相应的 `Value`，把它加入输出。

理想的做法是 k 路归并（在 `comptime` 针对特定的 k 作特化！），但为简单起见，我们用线性查找来找出最小的 id。我们不断迭代，直到输出缓冲区的空间用完，或者走到某个切片的尽头：

```zig
outer: while (true) {
    if (out_index == out.len) break :outer;
    inline for (0..fields.len) |i| {
        if (indexes[i] == slices[i].len) {
            break :outer;
        }
        if (slices[i][indexes[i]].field != @field(query, fields[i])) {
            break :outer;
        }
    }

    ...
}
```

然后，找出最小的 ID：

```zig
var id_min = slices[0][indexes[0]].id;
inline for (1..slices.len) |i| {
    const id_next = slices[i][indexes[i]].id
    if (@intFromEnum(id_next) < @intFromEnum(id_min)) {
        id_min = id_next;
    }
}
```

然后，推进所有具有最小 ID 的切片，并计数：

```zig
var advanced_count: u32 = 0;
inline for (0..slices.len) |i| {
    if (slices[i][indexes[i]].id == id_min) {
        indexes[i] += 1;
        advanced_count += 1;
    }
}
```

如果推进了#emph[所有]切片（即特定位置上的所有 id 都相同），就在对象表中查找相应的转账，并把它加入输出：

```zig
if (advanced_count == slices.len) {
    object_index = bundle.objects.search(id_min, object_index);
    assert(object_index < bundle.objects.values.items.len);
    const value = bundle.objects.values.items[object_index];

    inline for (fields) |field| {
        assert(@field(value, field) == @field(query, field));
    }

    out[out_index] = value;
    out_index += 1;
    object_index += 1;
}
```

这就是把非零的下标传给 `search` 的地方！

合在一起：

```zig
pub fn filter(bundle: *Bundle, query: anytype, out: []Value) []Value {
    const fields = comptime std.meta.fieldNames(@TypeOf(query));

    var indexes: [fields.len]usize = @splat(0);
    var out_index: usize = 0;
    var object_index: usize = 0;

    const TupleOfSlices = comptime blk: {
        var components: [fields.len]type = undefined;
        for (0..fields.len) |i| {
            const IndexTable = @FieldType(
                @TypeOf(bundle.indexes),
                fields[i],
            );
            const Pair = IndexTable.Value;
            components[i] = []Pair;
        }
        break :blk std.meta.Tuple(&components);
    };

    var slices: TupleOfSlices = undefined;

    inline for (fields, 0..) |field, i| {
        const index = @field(bundle.indexes, field).search(.{
            .field = @field(query, field),
            .id = @enumFromInt(0),
        }, 0);
        slices[i] = @field(bundle.indexes, field)
            .values.items[index..];
    }

    outer: while (true) {
        if (out_index == out.len) break :outer;
        inline for (0..fields.len) |i| {
            if (indexes[i] == slices[i].len) {
                break :outer;
            }
            if (slices[i][indexes[i]].field != @field(query, fields[i])) {
                break :outer;
            }
        }

        var id_min = slices[0][indexes[0]].id;
        inline for (1..slices.len) |i| {
            const id_next = slices[i][indexes[i]].id;
            if (@intFromEnum(id_next) < @intFromEnum(id_min)) {
                id_min = id_next;
            }
        }

        var advanced_count: u32 = 0;
        inline for (0..slices.len) |i| {
            if (slices[i][indexes[i]].id == id_min) {
                indexes[i] += 1;
                advanced_count += 1;
            }
        }

        if (advanced_count == slices.len) {
            object_index = bundle.objects.search(id_min, object_index);
            assert(object_index < bundle.objects.values.items.len);
            const value = bundle.objects.values.items[object_index];

            inline for (fields) |field| {
                assert(@field(value, field) == @field(query, field));
            }

            out[out_index] = value;
            out_index += 1;
            object_index += 1;
        }
    }

    return out[0..out_index];
}
```

恭喜！我们完成了 `BundleType`，这意味着最糟糕的部分已经过去，几乎就要结束了！

== 数据库工厂

剩下的代码只需要把

```zig
const DB = DBType(.{
    .tables = .{
        .account = Account,
        .transfer = Transfer,
    },
    .indexes = .{
        .transfer = .{
            .debit_account, .credit_account,
        },
    },
});
```

变成一批带索引的 `Bundle`，到了这时，这应当不在话下：

```zig
pub fn DBType(comptime schema: anytype) type {
    const bundle_names =
        std.meta.fieldNames(@TypeOf(schema.tables));
    var bundles: [bundle_names.len]std.builtin.Type.StructField =
        undefined;
    for (bundle_names, 0..) |name, i| {
        const Value = @field(schema.tables, name);
        const indexes =
            if (@hasField(@TypeOf(schema.indexes), name))
                @field(schema.indexes, name)
            else
                .{};
        const Bundle = BundleType(Value, &indexes);
        bundles[i] = .{
            .name = name,
            .type = Bundle,
            .default_value_ptr = &Bundle{},
            .is_comptime = false,
            .alignment = @alignOf(Bundle),
        };
    }

    return @Type(.{ .@"struct" = .{
        .layout = .auto,
        .is_tuple = false,
        .decls = &.{},
        .fields = &bundles,
    } });
}
```

下面是完整的 `db.zig`，不到 300 行：

```zig
const std = @import("std");
const assert = std.debug.assert;

pub fn DBType(comptime schema: anytype) type {
    const bundle_names =
        std.meta.fieldNames(@TypeOf(schema.tables));
    var bundles: [bundle_names.len]std.builtin.Type.StructField =
        undefined;
    for (bundle_names, 0..) |name, i| {
        const Value = @field(schema.tables, name);
        const indexes =
            if (@hasField(@TypeOf(schema.indexes), name))
                @field(schema.indexes, name)
            else
                .{};
        const Bundle = BundleType(Value, &indexes);
        bundles[i] = .{
            .name = name,
            .type = Bundle,
            .default_value_ptr = &Bundle{},
            .is_comptime = false,
            .alignment = @alignOf(Bundle),
        };
    }

    return @Type(.{ .@"struct" = .{
        .layout = .auto,
        .is_tuple = false,
        .decls = &.{},
        .fields = &bundles,
    } });
}

pub fn BundleType(
    comptime Value: type,
    comptime indexed_fields: []const std.meta.FieldEnum(Value),
) type {
    return struct {
        id_counter: u64 = 0,

        objects: TableType(Value.ID, Value, struct {
            pub fn key_fn(value: Value) Value.ID {
                return value.id;
            }
            pub fn key_cmp(lhs: Value.ID, rhs: Value.ID) std.math.Order {
                return std.math.order(@intFromEnum(lhs), @intFromEnum(rhs));
            }
        }) = .{},

        indexes: blk: {
            var fields: [indexed_fields.len]std.builtin.Type.StructField = undefined;
            for (indexed_fields, 0..) |indexed, i| {
                const Type = IndexTableType(Value, indexed);
                fields[i] = .{
                    .name = @tagName(indexed),
                    .type = Type,
                    .default_value_ptr = &(Type{}),
                    .is_comptime = false,
                    .alignment = @alignOf(Type),
                };
            }
            break :blk @Type(.{ .@"struct" = .{
                .layout = .auto,
                .is_tuple = false,
                .decls = &.{},
                .fields = &fields,
            } });
        } = .{},

        const Bundle = @This();

        pub fn get(bundle: *Bundle, id: Value.ID) ?Value {
            return bundle.objects.get(id);
        }

        pub fn create(
            bundle: *Bundle,
            gpa: std.mem.Allocator,
            value: Value,
        ) !Value.ID {
            assert(@intFromEnum(value.id) == 0);

            try bundle.objects.reserve(gpa, 1);
            inline for (indexed_fields) |field| {
                try @field(bundle.indexes, @tagName(field))
                    .reserve(gpa, 1);
            }
            errdefer comptime unreachable;

            bundle.id_counter += 1;
            const id: Value.ID = @enumFromInt(bundle.id_counter);

            var value_with_id = value;
            value_with_id.id = id;

            bundle.objects.insert(value_with_id);
            inline for (indexed_fields) |indexed_field| {
                const field = @tagName(indexed_field);
                @field(bundle.indexes, field)
                    .insert(.{ .field = @field(value, field), .id = id });
            }

            return id;
        }

        pub fn update(bundle: *Bundle, value_new: Value) void {
            const id = value_new.id;
            assert(@intFromEnum(id) != 0);
            const value_old = bundle.get(value_new.id).?;
            assert(value_old.id == id);

            bundle.objects.remove(value_old);
            bundle.objects.insert(value_new);

            inline for (indexed_fields) |indexed_field| {
                const field = @tagName(indexed_field);
                @field(bundle.indexes, field)
                    .remove(.{ .field = @field(value_old, field), .id = id });
                @field(bundle.indexes, field)
                    .insert(.{ .field = @field(value_new, field), .id = id });
            }
        }

        pub fn filter(bundle: *Bundle, query: anytype, out: []Value) []Value {
            const fields = comptime std.meta.fieldNames(@TypeOf(query));

            var indexes: [fields.len]usize = @splat(0);
            var out_index: usize = 0;
            var object_index: usize = 0;

            const TupleOfSlices = comptime blk: {
                var components: [fields.len]type = undefined;
                for (0..fields.len) |i| {
                    const IndexTable = @FieldType(
                        @TypeOf(bundle.indexes),
                        fields[i],
                    );
                    const Pair = IndexTable.Value;
                    components[i] = []Pair;
                }
                break :blk std.meta.Tuple(&components);
            };

            var slices: TupleOfSlices = undefined;

            inline for (fields, 0..) |field, i| {
                const index = @field(bundle.indexes, field).search(.{
                    .field = @field(query, field),
                    .id = @enumFromInt(0),
                }, 0);
                slices[i] = @field(bundle.indexes, field)
                    .values.items[index..];
            }

            outer: while (true) {
                if (out_index == out.len) break :outer;
                inline for (0..fields.len) |i| {
                    if (indexes[i] == slices[i].len) break :outer;
                    if (slices[i][indexes[i]].field != @field(query, fields[i])) break :outer;
                }

                var id_min = slices[0][indexes[0]].id;
                inline for (1..slices.len) |i| {
                    if (@intFromEnum(slices[i][indexes[i]].id) < @intFromEnum(id_min)) {
                        id_min = slices[i][indexes[i]].id;
                    }
                }

                var advanced_count: u32 = 0;
                inline for (0..slices.len) |i| {
                    if (slices[i][indexes[i]].id == id_min) {
                        indexes[i] += 1;
                        advanced_count += 1;
                    }
                }

                if (advanced_count == slices.len) {
                    object_index = bundle.objects.search(id_min, object_index);
                    assert(object_index < bundle.objects.values.items.len);
                    const value = bundle.objects.values.items[object_index];

                    inline for (fields) |field| {
                        assert(@field(value, field) == @field(query, field));
                    }

                    out[out_index] = value;
                    out_index += 1;
                    object_index += 1;
                }
            }

            return out[0..out_index];
        }
    };
}

fn IndexTableType(comptime Value: type, comptime field: std.meta.FieldEnum(Value)) type {
    const FieldType = @FieldType(Value, @tagName(field));

    const Pair = struct {
        field: FieldType,
        id: Value.ID,
    };

    return TableType(Pair, Pair, struct {
        pub fn key_fn(value: Pair) Pair {
            return value;
        }

        pub fn key_cmp(lhs: Pair, rhs: Pair) std.math.Order {
            return order_by(Pair, lhs, rhs, &.{ .field, .id });
        }
    });
}

fn order_by(
    comptime T: type,
    lhs: T,
    rhs: T,
    comptime fields: []const std.meta.FieldEnum(T),
) std.math.Order {
    inline for (fields) |field| {
        const order = order_enums(
            @field(lhs, @tagName(field)),
            @field(rhs, @tagName(field)),
        );
        if (order != .eq) return order;
    }
    return .eq;
}

fn order_enums(lhs: anytype, rhs: @TypeOf(lhs)) std.math.Order {
    return switch (@typeInfo(@TypeOf(lhs))) {
        .int => std.math.order(lhs, rhs),
        .@"enum" => std.math.order(
            @intFromEnum(lhs),
            @intFromEnum(rhs),
        ),
        else => comptime unreachable,
    };
}

fn TableType(
    comptime KeyType: type,
    comptime ValueType: type,
    comptime Functions: type,
) type {
    const key_fn = Functions.key_fn;
    const key_cmp = Functions.key_cmp;

    return struct {
        values: std.ArrayListUnmanaged(Value) = .empty,

        pub const Key = KeyType;
        pub const Value = ValueType;
        const Table = @This();

        pub fn get(table: *const Table, key: Key) ?Value {
            const index = table.search(key, 0);
            if (index >= table.values.items.len) return null;

            const value = table.values.items[index];
            if (key_cmp(key, key_fn(value)) != .eq) return null;

            return value;
        }

        pub fn reserve(table: *Table, gpa: std.mem.Allocator, extra: usize) !void {
            try table.values.ensureUnusedCapacity(gpa, extra);
        }

        pub fn insert(table: *Table, value: Value) void {
            assert(table.values.unusedCapacitySlice().len > 0);
            const index = table.search(key_fn(value), 0);
            table.values.insertAssumeCapacity(index, value);
        }

        pub fn remove(table: *Table, value: Value) void {
            const index = table.search(key_fn(value), 0);
            const removed = table.values.orderedRemove(index);
            assert(std.meta.eql(value, removed));
        }

        pub fn search(table: *const Table, key: Key, start_index: usize) usize {
            return start_index + std.sort.lowerBound(
                Value,
                table.values.items[start_index..],
                key,
                compare_fn,
            );
        }

        fn compare_fn(key: Key, value: Value) std.math.Order {
            return key_cmp(key, key_fn(value));
        }
    };
}
```

== 后记

注意，这个练习虽然有用，但有意只关注 Zig 的一个方面，即 comptime 反射。如果可能，应当避免使用这个特性：但愿我已经让你相信，它可能会写出有些烧脑的代码。Zig #emph[整体]是大得多的话题，我强烈推荐以下资源，按这个次序阅读：

- #link("https://ziglang.org/documentation/0.14.0/")[Zig 参考手册]
- #link("https://www.scattered-thoughts.net/writing/assorted-thoughts-on-zig-and-rust/")[Assorted thoughts on zig (and rust)]
- #link("https://matklad.github.io/2023/03/26/zig-and-rust.html")[Zig 与 Rust]
