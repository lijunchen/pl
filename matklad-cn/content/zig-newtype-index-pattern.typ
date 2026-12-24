#import "../common.typ": *

= Zig 中的 newtype 下标模式 <matklad-zig-newtype-index-pattern>

#note[原文：#link("https://matklad.github.io/2025/12/23/zig-newtype-index-pattern.html")[Newtype Index Pattern In Zig]，2025 年 12 月 23 日发布。]

在注重效率的代码中，惯用的做法是使用下标，而不是指针。下标有好几个优点：

#emph[第一]，它节省内存。通常 32 位的下标就足够了，在 64 位体系结构上，每个指针可以节省四个字节。我没有见过有人测量，但我的直觉是，它的影响比乍看之下大得多。在现代体系结构上，节省内存也就节省了时间（和能量），因为计算的瓶颈，往往是内存与 CPU 之间的数据通道，而不是计算本身。密集的数据结构能更有效地利用 CPU 缓存，免去内存访问的高昂延迟。带宽的节省就更可观了：每一项更小，带宽的利用率显然更高，而缓存中能放下更多的项，更是从一开始就不必动用带宽。最好的情况是，整个工作集都能放进 CPU 缓存！

请注意，节省的内存是均匀分布的。使用下标，每个数据结构都会稍微紧凑一些，性能就会全面改善，不管热点在哪里。这种节省的潜力，在剖析器中很难看出来，要试验就更难了。由于这两个原因，只要速度重要，我就默认使用下标，哪怕代码还没有写出来，无从剖析！

下标节省内存，还有更微妙的一面。使用下标，就要把多个项存储在数组中，而在这种密集的存储中，各项的相对位置就含有额外的信息。如果要存储一组项，往往不必真的写出一列下标，只要存储一个范围，“指向”共享的存储就行。偶尔，甚至可以使用 UTF-8 的技巧，只用一个位来标记列表的结尾。

下标的#emph[第二个]好处是，对有环的和递归的数据结构，建模更自然。要创建环，从根本上说，某处必须可变（Haskell 中的“打结”，就依赖于惰性 thunk 的可变性）。这意味着，有些指针必须可以为空，而这通常很别扭，哪怕背后没有借用检查器盯着。即使没有环，只有递归，指针也有问题，这是两种效应的结合：

- 指针鼓励使用递归函数，而
- 递归的数据结构会形成任意长（但有限）的指针链。

规模小的时候，这样没问题，但到了生产环境，每次都会栈溢出，只好采用别扭的变通办法。例如，嵌套的宏展开所产生的错误轨迹，`rustc` 会序列化为深度嵌套的 JSON 对象树，于是对输出作语法分析时，就得使用 #link("https://docs.rs/stacker/latest/stacker/")[stacker] 这种 hack（而你要等到程序在宏的行家手中崩溃#emph[之后]，才会知道这一点）。

#emph[最后]，下标非常有助于序列化。不论是跨越空间（发送网络消息），还是跨越时间（保存到磁盘，以后再读取），数据结构的传送都变得平凡。下标天然是可重定位的，不管在内存中的什么位置都行。但这只是一半的好处。另一半是，由于一切都在少数几个数组中，可以成批地序列化。不需要逐项写出，直接用 `memcpy` 复制数组就行（但要小心，不要让数据从填充中泄漏，也一定要对结果计算校验和）。

“天真的” `u32` 下标，最大的问题当然是，可能把正确的下标用于错误的数组，或者反过来。标准的解决办法是，在原始下标外面包一层 newtype。#link("https://codeberg.org/andrewrk")[\@andrewrk] 最近在 Zig 中推广了一种很好的模式，它是“语言设计中的意外之喜”。核心的想法是，用非穷尽的 `enum` 来定义下标：

```zig
const ItemIndex = enum(u32) {
    _
};
```

#divider

在 Zig 中，`enum` 表示一组强类型的整数常量，而不是 Rust 风格的代数数据类型（那是用 `union(enum)` 来做的）。底层的整数类型默认由编译器选择，但可以用 `enum(u32)` 语法来指定：

```zig
const Color = enum(u16) { red, green, blue };
```

最后，Zig 允许用 `_` 使枚举成为非穷尽的。在非穷尽枚举中，任何数值都有效，其中一些有符号名：

```zig
const FontWeight = enum(u16) {
    normal = 400,
    bold = 700,
    _,

    pub fn value(weight: FontWeight) u16 {
        return @intFromEnum(weight);
    }
}

test FontWeight {
    assert(FontWeight.value(.normal) == 400);

    const bold: FontWeight = @enumFromInt(700);
    assert(bold == .bold);
}
```

#link("https://ziglang.org/documentation/0.15.2/#intFromEnum")[`@intFromEnum`] 和 #link("https://ziglang.org/documentation/0.15.2/#enumFromInt")[`@enumFromInt`] 这两个内建函数，用来在原始整数与枚举值这两个抽象层次之间切换。所以，

```zig
const ItemIndex = enum(u32) {
    _
};
```

就表示“`u32`，但是另一个类型”。注意，这里没有#emph[强]封装边界，任何人都可以使用 `@enumFromInt`。Zig 就是不提供由语言强制执行的封装机制。

合在一起，带父指针的 n 叉树，在 Zig 中我会这样建模：

```zig
pub const Tree = struct {
   nodes: []const Node.Data,

   pub const Node = enum(u32) {
       root = 0,
       invalid = std.math.maxInt(u32),
       _,

       pub const Data = struct {
           parent: Node, // .invalid 表示没有父节点。
           children: struct {
               index: u32,
               count: u32,
           },

           comptime {
               assert(@sizeOf(Data) == 12);
           }
       };
   };

   fn get(
       tree: *const Tree,
       node: Node,
   ) Node.Data {
       return tree.nodes[@intFromEnum(node)];
   }

   pub fn parent(
       tree: *const Tree,
       node: Node,
   ) ?Node {
       const result = tree.get(node).parent;
       return if (result == .invalid) null else result;
   }

   pub fn children(
       tree: *const Tree,
       node: Node,
   ) []const Node.Data {
       const range = tree.get(node).children;
       return tree.nodes[range.index..][0..range.count];
   }
};
```

值得注意的几点：

- 与平常使用下标时一样，首先定义集合名词，即 `Tree`，而不是 `Node`。
- 以我的经验，下标类型通常不需要 `Index` 后缀，所以 `Node` 就是 `enum(u32)`，而不是底层的数据。
- 嵌套类型很好！`Node.Data` 感觉正合适。
- 为了便于阅读，次序是先字段，再嵌套类型，再函数。
- `Node` 有几个符号常量。`.root` 表示存储在最前面的根节点。`.invalid` 用于进攻性编程，让坏的下标一用就爆炸。在这里，我们用 `.invalid` 表示“空”的父节点。也可以使用 `?Node`，但那会浪费空间，或者让根节点以自己为父节点。
- 如果在意性能，不妨用 `comptime assert` 来断言结构体的大小，这不是为了防止改动，而是作为注释，告诉读者这个结构体有多大。
- 表示范围时，我不知道自己更喜欢 `index/count` 还是 `start/end`，但我使用前者，只是因为两个名字一样长，对得齐。
- `tree.method(node)` 和 `node.method(tree)`，这两种形状的 API 都合理。我不知道自己更喜欢哪一个，默认使用前者，因为即使有好几个节点参数，它也适用。

附：看来，我以前还写过本文的 Rust 版本？#display[#link("https://matklad.github.io/2018/06/04/newtype-index-pattern.html")]
