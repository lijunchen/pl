#import "../common.typ": *

= Zig 中的 newtype 下标模式 <matklad-zig-newtype-index-pattern>

#note[原文：#link("https://matklad.github.io/2025/12/23/zig-newtype-index-pattern.html")[Newtype Index Pattern In Zig]，2025 年 12 月 23 日发布。]

在注重效率的代码中，惯用的做法是使用下标而不是指针。下标有好几个优点：

#emph[第一]，它节省内存。通常 32 位的下标就足够了，在 64 位体系结构上，每个指针节省四个字节。我没有见过有人测量它，但我的直觉是，它的影响比起初看起来的大得多。在现代体系结构上，节省内存也就节省了时间（和能量），因为计算的瓶颈往往是内存与 CPU 之间的数据通道，而不是计算本身。密集的数据结构更高效地使用 CPU 缓存，消除内存访问的高昂延迟。节省带宽甚至更好：较小的项大小显然改善带宽的利用，但缓存中有更多的项，首先就省去了使用带宽的需要。最好的情况是，工作集能放进 CPU 缓存！

请注意，节省的内存是均匀分布的。使用下标使每个数据结构都稍微紧凑一些，这会全面地改善性能，与热点的分布无关。在剖析器中很难注意到这种节省的潜力，要试验出来就更难。由于这两个原因，对速度重要的代码，我会默认使用下标，即使代码还没有写出来，不能作剖析！

下标还以更微妙的方式节省内存。使用下标意味着把多个项存储在数组中，而这种密集的存储在各项的相对位置中含有额外的信息。如果需要存储由项构成的列表，往往可以不把下标的列表具体地写出来，而存储“指向”共享存储的一个范围。偶尔，甚至可以使用 UTF-8 的技巧，只用单个位来标记列表的结尾。

下标的#emph[第二个]好处是，对循环的和递归的数据结构建模更自然。创建环从根本上要求某处有可变性（Haskell 中的“打结”依赖于惰性 thunk 的可变性）。这意味着需要使某些指针可以为空，而即使背后没有借用检查器盯着，这通常也很别扭。即使没有环，只有递归，指针也有问题，这是由于两种效应的结合：

- 指针鼓励使用递归函数，而
- 递归的数据结构导致任意长（但有限）的指针链。

这种结合在小规模下没问题，但在生产环境中，每次都会由于栈溢出而失败，需要别扭的变通办法。例如，`rustc` 把来自嵌套宏展开的错误轨迹序列化为深度嵌套的 JSON 对象树，这就要求在对输出作语法分析时使用 #link("https://docs.rs/stacker/latest/stacker/")[stacker] 这种 hack（你只有在宏行家用户手中崩溃#emph[之后]，才会得知这一点）。

#emph[最后]，下标非常有助于序列化，它使得在空间上（发送网络消息）和时间上（保存到磁盘，以后再读取）传送数据结构都变得平凡。下标天然是可重定位的，它在内存中的什么位置并不重要。但这只是序列化好处的一半。另一半是，由于一切都在少数几个数组中，可以作成批的序列化。不需要逐项写出，可以直接用 `memcpy` 来复制数组（但要小心，不要通过填充泄漏数据，并且一定要对结果作校验和）。

“天真的” `u32` 下标的大问题，当然是把正确的下标用于错误的数组，或者反过来。这里的标准解决办法是，在原始下标周围引入 newtype 包装。#link("https://codeberg.org/andrewrk")[\@andrewrk] 最近在 Zig 中推广了一种很好的、“语言设计的幸福意外”式的模式。核心的想法是，用非穷尽的 `enum` 来定义下标：

```zig
const ItemIndex = enum(u32) {
    _
};
```

#divider

在 Zig 中，`enum` 表示强类型的整数常量集合，而不是 Rust 风格的代数数据类型（那是用 `union(enum)` 来做的）。默认由编译器选择底层的整数类型，但可以用 `enum(u32)` 语法来手工覆盖它：

```zig
const Color = enum(u16) { red, green, blue };
```

最后，Zig 允许用 `_` 使枚举成为非穷尽的。在非穷尽枚举中，任何数值都有效，其中一些有符号化的标签：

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

#link("https://ziglang.org/documentation/0.15.2/#intFromEnum")[`@intFromEnum`] 和 #link("https://ziglang.org/documentation/0.15.2/#enumFromInt")[`@enumFromInt`] 这两个内建函数，在原始整数与枚举值之间切换抽象层次。所以，

```zig
const ItemIndex = enum(u32) {
    _
};
```

就是“`u32`，但是不同的类型”的一种写法。注意，这里没有#emph[强]封装边界，任何人都可以使用 `@enumFromInt`。Zig 就是不提供由语言强制执行的封装机制。

把一切放在一起，我会这样在 Zig 中对带父指针的 n 叉树建模：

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

- 与往常使用下标时一样，首先定义集合名词，即 `Tree` 而不是 `Node`。
- 以我的经验，下标类型通常不需要 `Index` 后缀，所以 `Node` 就是 `enum(u32)`，而不是底层的数据。
- 嵌套类型很好！`Node.Data` 感觉正合适。
- 为了可读性，次序是字段，然后是嵌套类型，然后是函数。
- 在 `Node` 中，有几个符号常量。`.root` 表示存储在最前面的根节点，`.invalid` 则用于想要采用进攻性编程，让坏的下标爆炸的时候。在这里，我们用 `.invalid` 表示“空”的父节点。替代方案是使用 `?Node`，但那会浪费空间，或者让根节点以自己为父节点。
- 如果在意性能，用 `comptime assert` 来断言结构体的大小是好主意，这不是为了防止改动，而是作为注释，向读者解释这个结构体有多大。
- 我不知道在表示范围时更喜欢 `index/count` 还是 `start/end`，但我使用前者，只是因为两个名字的长度对得齐。
- `tree.method(node)` 和 `node.method(tree)` 都是合理的 API 形状。我不知道自己更喜欢哪一个。我默认使用前者，因为即使有好几个节点参数，它也适用。

附：显然，我以前还写过本文的 Rust 版本？#display[#link("https://matklad.github.io/2018/06/04/newtype-index-pattern.html")]
