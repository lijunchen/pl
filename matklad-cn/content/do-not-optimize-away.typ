#import "../common.typ": *

= 不要优化掉 <matklad-do-not-optimize-away>

#note[原文：#link("https://matklad.github.io/2025/12/09/do-not-optimize-away.html")[Do Not Optimize Away]，2025 年 12 月 9 日发布。]

编译器是狡猾的野兽。如果像这样给代码计时：

```zig
var total: u32 = 0;
for (0..N) |i| total += i;
print("total={}", .{total});
```

就会发现，LLVM 与名叫高斯的小孩一样聪明，它把求和替换为等价的公式 $(N (N + 1)) / 2$。

而且，如果编写更复杂的东西，如 #display[`total += i + 2*i*i - i*i*i`，]就会看到，LLVM 也为它算出了闭式表达式（这是高斯技巧的推广，我在十一年级时曾自豪地想出它）。请自己来看：#display[#link("https://godbolt.org/z/T9EcTb8zq")]

通常，这种事是可取的：代码运行得更快！除非你在试图对代码作基准测试，最后却对一个精心构造的空操作作了基准测试。

基准测试有两个陷阱。#emph[第一]，在

```zig
const start = now();
_ = computation();
const elapsed = now() - start;
```

中，合理的编译器可以注意到没有使用 `computation` 的结果，从而把整个计算优化掉。

#emph[第二]，在

```zig
const parameter_a = 1_000_000;
const parameter_b = 1_000;

const start = now();
_ = computation(parameter_a, parameter_b);
const elapsed = now() - start;
```

中，即使没有把整个计算省去，编译器也可以利用参数的值在编译时已知这一事实，对其中一部分作常量折叠。

== 又到了屠龙之时

通常，语言会提供某种显式的“请不要把它优化掉”的函数，如 Rust 的 `hint::black_box` 或 Zig 的 `mem.doNotOptimizeAway`，但在我看来，它们总像是龙油之类的狗皮膏药：

- 其含义很棘手。整个编译流水线都建立在这一点上：抹去关于代码原来形式的一切，只保持语义。但 `black_box` 在语义的光谱中是透明的！用编译器通常的“保持语义的变换”这套词汇，无法解释它。
- 有#emph[更简单]、#emph[更直接的]方法来达到想要的结果。直接打开箱子，看看猫在不在里面！

用例子来解释更容易。假设我在对二分查找作基准测试：

```zig
fn insertion_point(xs: []const u32, x: u32) usize { ... }
```

我会使用下面的基准测试脚手架：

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

在输入一侧，`parameter` 函数接受符号名和默认值。它在环境变量中查找值，找不到就回退到默认值。因为#emph[可以]在运行时指定这个值，编译器就不能假设特定的常量来作优化。而且，你还得到了方便的方法，可以用不同的参数集重新运行基准测试，而不必重新编译。

在输出一侧，我们对结果计算（极弱的）“散列值”。对二分查找来说，就是所有下标之和。然后，把这个散列值与计时信息一起打印出来。因为使用了计算的结果，编译器就不能把它们优化掉！

与 `parameter` 函数类似，我们还免费得到一项额外的功能。你知道还有谁#emph[喜欢]通过删除“不必要的”功能来使代码更快吗？是我！不过我没有编译器那么聪明，最后通常会删掉#emph[确实]是得到正确答案所必需的代码。有了散列值，如果我把优化工作搞砸到了得出错误答案的地步，就会#emph[立即]从意料之外的散列值中看出来。

在下一次作基准测试时，请考虑避免使用黑箱。应当坚持使用天然的反优化编译器疗法：

- 使输入参数可以在运行时覆盖（带有编译时的默认值），
- 打印结果（或其散列值）。
