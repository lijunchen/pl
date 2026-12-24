#import "../common.typ": *

= 对 Zig 枚举作部分匹配 <matklad-partially-matching-zig-enums>

#note[原文：#link("https://matklad.github.io/2025/08/08/partially-matching-zig-enums.html")[Partially Matching Zig Enums]，2025 年 8 月 8 日发布。]

这篇短文介绍 Zig 的一个巧妙的小惯用法。考虑一个普普通通的（和类型、变体、带标签联合、enum、alt）：

```rust
enum U {
    A(i32),
    B(i32),
    C,
}
```

通常，会这样处理它：

```rust
match u {
    U::A(_) => handle_a(),
    U::B(_) => handle_b(),
    U::C => handle_c(),
}
```

但偶尔，有一段处理代码是好几个变体共用的。最直截了当的办法是重复：

```rust
match u {
    U::A(_) => {
        handle_ab();
        handle_a();
    }
    U::B(_) => {
        handle_ab();
        handle_b();
    }
    U::C => handle_c(),
}
```

但如果共用的部分不容易提取为函数，这就别扭了。“正规的”做法是重构枚举：

```rust
enum U {
    AB(AB),
    C
}

enum AB {
    A(i32),
    B(i32),
}
```

如果 `U` 用在一百个地方，其中 95 处用扁平结构更好看，一处的 ab 需要共用代码，剩下四处的 ac 需要共用代码，这就#emph[非常]别扭了。

要解决 AB 问题，通用的办法是依靠运行时 panic：

```rust
match u {
    U::A(_) | U::B(_) => {
        handle_ab();
        match u {
            U::A(_) => handle_a(),
            U::B(_) => handle_b(),
            _ => unreachable!(),
        }
    }
    U::C => handle_c(),
}
```

而……这其实没问题，真的！我多次写过这样的代码，后来的重构虽然可能出错，但它从来没有因此在运行时失败过。不过，每次写下那个 `unreachable`，我的心都会死去一点点。`c` 在那里确实不可达，总该有某种办法告诉编译器吧？嗯，我一小时前才意识到，在 Zig 中，真的有！

这是别扭的、会在运行时 panic 的、理论上脆弱的版本：

```zig
switch (u) {
    .a, .b => |_, ab| {
        handle_ab();
        switch (ab) {
            .a => handle_a(),
            .b => handle_b(),
            else => unreachable,
        }
    },
    .c => handle_c(),
}
```

而这是刀枪不入的、由编译器检查的版本：

#listing(highlight: "9,14")[
```zig
const U = union(enum) {
    a: i32,
    b: i32,
    c,
};

fn handle(u: U) void {
    switch (u) {
        inline .a, .b => |_, ab| {
            handle_ab();
            switch (ab) {
                .a => handle_a(),
                .b => handle_b(),
                else => comptime unreachable,
            }
        },
        .c => handle_c(),
    }
}

fn handle_ab() void {}
fn handle_a() void {}
fn handle_b() void {}
fn handle_c() void {}

pub fn main() void { handle(.c); }
```
]

这里有两个技巧。`inline .a, .b` 迫使编译器把程序生成两次，其中 `ab` 绑定到 #emph[comptime] 的值。第二个技巧是 `comptime unreachable`，它告诉编译器，如果走到 else 分支就报错。但由于 `ab` 在 comptime 已知，编译器知道 `else` 其实不可达，也就不会遇到那个错误。

如果代码有 bug，编译就会失败，这正是我们想要的：

```zig
    switch (u) {
        inline .a, .b, .c => |_, ab| {
            handle_ab();
            switch (ab) {
                .a => handle_a(),
                .b => handle_b(),
                else => comptime unreachable,
            }
        },
    }
```

```console
$ ./zig/zig build-exe partial-match.zig
partial-match.zig:14:34: error: reached unreachable code
                else => comptime unreachable,
                                 ^~~~~~~~~~~
```
