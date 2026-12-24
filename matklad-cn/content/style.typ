#import "../common.typ": *

= 编程风格 <matklad-style>

#note[原文：#link("https://matklad.github.io/style.html")[Programming Style]。]

恭喜，你发现了一个隐藏关卡！

这个页面远未完工，它收集我所使用的各种经验法则。到目前为止，主要目标是为自己收集这些规则，所以我还没有从任何地方链接到这个页面。

== 一般规则

=== 命名

优先使用完整的名字，只有极其常见的情形（用 `ctx` 表示 context）或长度相等的对（`next/prev`）例外。使用一致的名字。按类型给变量命名（`let thing: Thing`），是几乎不需要协调就能达到全局一致的方法。

建立标准名字的词汇表，并重用它：

/ `ctx`: 操作的“上下文”。通常持有某种可变的东西。只读的上下文命名为 `params`。

/ `params`: 一袋具名参数。与 `config` 不同，其中可以有非 pod 类型。

/ `config`: 通常是由用户指定的 POD 参数。

/ `sink`: 内部迭代器的“输出”，通常是 `sink: &mut FnMut(T)` 或 `sink: &mut Vec<T>`。

/ `lhs`、`rhs`: 二元运算符的运算对象。

/ `fuel`: 防止无限递归和无限循环的守卫。

/ `result`: “返回”变量。

/ `line_index`、`line_number`: index 毫无歧义地从 0 开始。按照惯例，number 从 1 开始。

长度相等的对：

- add/sub、mul/div
- lhs/rhs
- s/e
- next/prev
- source/target
- src/dst
- index/count
- insert/remove
- beg/end
- fresh/stale
- prefix/suffix
- receive/consume
- internal/external
- opening/closing

=== 显式的数据表

把共同之处提取为表格形式的数据，以消除代码重复

```
// 好
const cases = ["foo", "bar", "baz"];
for case in cases {
    if x == case {

    }
}

// 坏
if x == "foo" {

} else if x == "bar" {

} else if x == "baz" {

}
```

=== 批量 IO

避免打开文件描述符，而使用批量操作。要把数据写入文件，需要遵循一个生命周期：打开文件描述符，发出写入系统调用，关闭文件描述符。处理生命周期需要复杂的类型系统机制，最好避免。标准库通常会提供像 `std::fs::read_to_string` 这样的东西，它把生命周期管理封装起来。

== Rust

=== 不用 Self 类型

显式地写出类型，尽可能避免使用别名 `Self`：

```rust
// 好
pub struct Diagnostic {
    pub code: DiagnosticCode,
    pub text: String,
}

impl Diagnostic {
    pub fn new(code: DiagnosticCode, text: String) -> Diagnostic {
        Diagnostic { code, text }
    }
}

// 坏
impl Diagnostic {
    pub fn new(code: DiagnosticCode, text: String) -> Self {
        Self { code, text }
    }
}
```

#strong[理由：]减轻认知负担，为读者作优化。解析 `Self` 要费一点心思，而这是可以避免的。

=== 优先用 new，而不用 default

构造实例时，用 `new` 而不用 `default`。

#strong[理由：]new 已经深入人心。

=== 声明之间留空行

在顶层声明之间留空行：

```rust
// 好
impl Foo {
    pub fn foo() {
    }

    pub fn bar() {
    }
}

// 坏
impl Foo {
    pub fn foo() {
    }
    pub fn bar() {
    }
}
```

#strong[理由：]一致性。省略空行会使代码稍微更简洁，但很难始终如一地做到。

=== derive 的次序

derive 使用下面的次序：

```rust
#[derive(Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash, Debug)]
```

#strong[理由：]一致性。Debug 放在最后，因为它是最常添加的一项。
