#import "../common.typ": *

= 不要优化掉 <matklad-do-not-optimize-away>

#note[原文：#link("https://matklad.github.io/2025/12/09/do-not-optimize-away.html")[Do Not Optimize Away]，2025 年 12 月 9 日发布。]

编译器是狡猾的野兽。如果像下面这样给代码计时：

```zig
var total: u32 = 0;
for (0..N) |i| total += i;
print("total={}", .{total});
```

就会发现，LLVM 和一个名叫高斯的小孩一样聪明，把求和换成了等价的公式 $(N (N + 1)) / 2$。

而且，如果写得更复杂一些，如 #display[`total += i + 2*i*i - i*i*i`，]你会看到，LLVM 照样能算出闭式表达式（这是高斯技巧的推广，我在十一年级时曾自豪地自己想了出来）。请自己来看：#display[#link("https://godbolt.org/z/T9EcTb8zq")]

通常，这是好事：代码运行得更快！除非你正想对代码作基准测试，最后测的却是一个精心构造的空操作。

作基准测试有两个陷阱。#emph[第一]，在

```zig
const start = now();
_ = computation();
const elapsed = now() - start;
```

中，稍微像样的编译器就能注意到，`computation` 的结果没有用到，从而把整个计算优化掉。

#emph[第二]，在

```zig
const parameter_a = 1_000_000;
const parameter_b = 1_000;

const start = now();
_ = computation(parameter_a, parameter_b);
const elapsed = now() - start;
```

中，即使整个计算没有省去，编译器也可以利用参数的值在编译时已知这一点，对其中一部分作常量折叠。

== 又到了屠龙之时

通常，语言会提供某种函数，明确表示“请不要把它优化掉”，如 Rust 的 `hint::black_box` 或 Zig 的 `mem.doNotOptimizeAway`，但在我看来，它们总像是龙油之类的狗皮膏药：

- 它们的含义很难说清。整个编译流水线的根本就在于：抹去代码原来形式的一切痕迹，只保留语义。但 `black_box` 在语义的光谱中是透明的！用编译器通常的“保持语义的变换”这套词汇，根本没法解释它。
- 要达到想要的结果，有#emph[更简单]、#emph[更直接]的方法。直接打开箱子，看看猫在不在里面！

用例子来解释更容易。假设我要对二分查找作基准测试：

```zig
fn insertion_point(xs: []const u32, x: u32) usize { ... }
```

我会用下面这样的测试骨架：

#listing(highlight: "3,5,15,19")[
```zig
fn benchmark(arena: Allocator) !void {
    const element_count =
        try parameter("element_count", 1_000_000);
    const search_count =
        try parameter("search_count", 10_000);

    const elements: []const u32 =
        make_elements(arena, element_count);
    const searches: []const u32 =
        make_searches(arena, search_count);

    const start = now();
    var hash: u32 = 0;
    for (searches) |key| {
        hash +%= insertion_point(elements, key);
    }
    const elapsed = now().duration_since(start);

    print("hash={}\n", .{hash});
    print("elapsed={}\n", .{elapsed});
}

fn parameter(comptime name: []const u8, default: u64) !u64 {
    const value = if (process.hasEnvVarConstant(name))
        try process.parseEnvVarInt(name, u64, 10)
    else
        default;
    print(name ++ "={}\n", .{value});
    return value;
}
```
]

在输入一侧，`parameter` 函数接受一个符号名和一个默认值。它先到环境变量中查找，找不到就用默认值。因为这个值#emph[可以]在运行时指定，编译器就不能认定它是某个特定的常量，据此作优化。而且，你还额外得到了便利：换一组参数重新运行基准测试，不必重新编译。

在输出一侧，我们对结果计算一个（极弱的）“散列值”。对二分查找来说，就是所有下标之和。然后，把这个散列值与计时信息一起打印出来。既然计算的结果有用，编译器就不能把它们优化掉！

与 `parameter` 函数一样，这里也白得一项额外的功能。你知道还有谁也#emph[喜欢]靠删除“不必要的”功能来让代码更快吗？是我！不过我没有编译器那么聪明，最后删掉的代码，往往#emph[确实]是得到正确答案所必需的。有了散列值，如果我优化过了头，得出错误的答案，散列值就会变得不对，我#emph[立即]就能看出来。

下次作基准测试时，不妨避开黑箱，改用天然的疗法来对付优化编译器：

- 让输入参数可以在运行时覆盖（并带有编译时的默认值），
- 打印结果（或其散列值）。
