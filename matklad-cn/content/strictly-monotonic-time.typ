#import "../common.typ": *

= 考虑严格单调的时间 <matklad-strictly-monotonic-time>

#note[原文：#link("https://matklad.github.io/2026/01/23/strictly-monotonic-time.html")[Considering Strictly Monotonic Time]，2026 年 1 月 23 日发布。]

单调时间是经常使用的、起承重作用的抽象。往往用下面的代码来强制单调性：

```zig
fn now(clock: *Clock) Instant {
    const t_raw = os_time_monotonic();

    const t = @max(t_raw, clock.guard);
    assert(t >= clock.guard);
    assert(t >= t_raw);

    clock.guard = t;
    return t;
}
```

也就是说，向操作系统询问当前的单调时间，但不要太信任结果，而要用进程内的守卫来钳制它。在正常的场景中，可以信任操作系统关于单调性的承诺，但经验表明，有一条由各种场景构成的长尾，其中这个承诺没有得到遵守：#display[#link("https://github.com/rust-lang/rust/pull/56988")]

今天我意识到，如果已经这样做了，不妨强制时间#emph[严格]单调：

```zig
const t = @max(t_raw, clock.guard + 1ns);
assert(t > clock.guard);
```

严格单调性的好处是可以收紧断言，#display[`assert(past <= present)`]可以变成 #display[`assert(past < present)`，]而这#emph[额外地]捕获了传入#emph[完全]相同的时刻的 bug。换句话说，`<=` 版本明确地允许重新查询时间，或者直接使用旧的值。

反过来，有了严格单调的时间，就知道，如果看到两个数值相同的时刻，它们归根结底必定来自对 `now()` 的完全相同的一次调用。时间从根本上变得不那么含糊。

这里的约束是，时间值的分辨率（#emph[不是]时钟的分辨率）需要足够高，以确保反复的 `+1` 不会把你移到未来，但对此来说，纳秒精度似乎就够了。
