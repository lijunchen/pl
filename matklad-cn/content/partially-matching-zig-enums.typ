#import "../common.typ": *

= 对 Zig 枚举作部分匹配 <matklad-partially-matching-zig-enums>

#note[原文：#link("https://matklad.github.io/2025/08/08/partially-matching-zig-enums.html")[Partially Matching Zig Enums]，2025 年 8 月 8 日发布。]

一篇短文，介绍 Zig 的一个巧妙的小惯用法。考虑普普通通的（和类型、变体、带标签联合、enum、alt）：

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

但偶尔，会有想对好几个变体运行的共同处理代码。最直截了当的方法是重复：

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

但如果共同的部分不容易提取为函数，这就会变得别扭。“正规的”做法是重构枚举：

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

如果 `U` 有一百处使用，其中 95 处用扁平结构更好看，一处需要 ab 情形的共同代码，剩下的四处需要 ac 的共同代码，这就会变得#emph[非常]别扭。

解决 AB 问题的通用配方依赖于运行时 panic：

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

而……这其实没问题，真的！我多次写过这种形状的代码，它从来没有由于后来误用的重构而在运行时失败。不过，每次写下那个 `unreachable`，我内心都会死去一点点。肯定应当有某种方法向编译器解释，`c` 在那里确实不可达吧？嗯，正如我一小时前意识到的，在 Zig 中，可以！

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

这里有两个技巧。`inline .a, .b` 迫使编译器把程序生成两次，其中 `ab` 绑定到 #emph[comptime] 的值。第二个技巧是 `comptime unreachable`，它指示编译器，如果到达 else 分支就失败。但由于 `ab` 在 comptime 已知，编译器知道 `else` 其实不可达，不会遇到那个错误。

加入 bug 会使编译失败，正如所希望的：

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
