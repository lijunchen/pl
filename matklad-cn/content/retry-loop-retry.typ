#import "../common.typ": *

= 重试“重试循环” <matklad-retry-loop-retry>

#note[原文：#link("https://matklad.github.io/2025/08/23/retry-loop-retry.html")[Retry Loop Retry]，2025 年 8 月 23 日发布。]

前段时间，我哀叹自己不知道怎样编写满足以下条件的重试循环：

- 重试的次数有界，这在语法上是显然的，
- 在最后一次尝试之后，没有多余的睡眠，
- 如果重试失败，就报告原来的错误，
- 循环中没有代码重复。

#link("https://matklad.github.io/2023/12/21/retry-loop.html")

回顾一下，我们有

```zig
fn action() E!T { ... }
fn is_transient_error(err: E) bool { ... }
```

而需要写出

```zig
fn action_with_retries(retry_count: u32) E!T { ... }
```

我收到了许多建议，其中最好的来自 #display[#link("https://www.joachimschipper.nl")，]不过它有些依赖于 Python 的特性：

```python
for tries_left in reverse(range(retry_count)):
    try:
        return action()
    except Exception as e:
        if tries_left == 0 or not is_transient_error(e):
            raise
        sleep()
else:
    assert False
```

几天前，我学会了怎样更好地思考这个问题。你看，第一个要求，即重试的次数在语法上有界，把我引上了错误的道路。如果#emph[从]这个要求开始，就会得到这种形状的代码：

```zig
const result: E!T = for (0..retry_count) {
    // ???
    action()
    // ???
}
```

这里的要点是，不管做什么，都需要得到 `E` 或 `T` 作为结果，所以必须至少调用一次 `action()`。但 `retry_count` #emph[可能]是零。从静态语义来看，任何不是 `do while` 的循环，都可能完全跳过其主体，所以就得有一些运行时断言，向编译器解释我们确实至少运行了一次 `action`。循环中保证至少执行一次的部分是条件。所以，倒过来更有成效：并不是说我们一直循环到用完尝试次数，而是只要底层的操作返回错误，就一直循环，而重试是提前退出循环的附加条件：

```zig
var retries_left = retry_count;
const result = try while(true) {
    const err = if (action()) |ok| break ok else |err| err;
    if (!is_transient_error(err)) break err;

    if (retries_left == 0) break err;
    retries_left -= 1;
    sleep();
};
```

如果重试的条件不是基于尝试次数，而是（比如说）基于时间，这种形状的循环也同样适用。可惜，这就把“循环显然有界”的要求扔出了窗外。但给无限循环加上#emph[上界]，就可以恢复它：

```zig
var retries_left = retry_count;
const result = try for(0..retry_count + 1) {
    const err = if (action()) |ok| break ok else |err| err;
    if (!is_transient_error(err)) break err;

    if (retries_left == 0) break err;
    retries_left -= 1;
    sleep();
} else @panic("runaway loop");
```

我仍然不喜欢它（如果忘记那个 `+1`，就会 panic！），但我目前就到这一步了！
