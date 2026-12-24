#import "../common.typ": *

= 重试“重试循环” <matklad-retry-loop-retry>

#note[原文：#link("https://matklad.github.io/2025/08/23/retry-loop-retry.html")[Retry Loop Retry]，2025 年 8 月 23 日发布。]

前段时间，我哀叹自己不知道怎样编写一个重试循环，满足以下条件：

- 从语法上就能明显看出，重试的次数有界，
- 最后一次尝试之后，不会再多睡一次，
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

我收到了许多建议，其中最好的来自 #display[#link("https://www.joachimschipper.nl")，]不过它多少依赖于 Python 的特性：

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

几天前，我学会了怎样更好地思考这个问题。你看，第一个要求，即从语法上看重试的次数有界，把我引上了错误的道路。如果#emph[从]这个要求出发，就会写出这样的代码：

```zig
const result: E!T = for (0..retry_count) {
    // ???
    action()
    // ???
}
```

关键在于，不管怎么做，最后都要得到 `E` 或 `T`，所以必须至少调用一次 `action()`。但 `retry_count` #emph[可能]是零。从静态语义来看，除了 `do while`，任何循环的主体都可能完全跳过，所以就得加上一些运行时断言，向编译器解释，我们确实至少运行了一次 `action`。循环中，保证至少执行一次的是条件。所以，倒过来想更有成效：不是“一直循环，直到次数用完”，而是“只要底层的操作返回错误，就一直循环”，重试的次数则是提前退出循环的附加条件：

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

即使重试的条件不是次数，而是，比如说，时间，这种循环也同样适用。可惜，“循环显然有界”的要求就此落空了。但给无限循环加上一个#emph[上界]，就可以把它找回来：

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

我仍然不喜欢它（如果忘了那个 `+1`，就会 panic！），但我目前就走到这一步！
