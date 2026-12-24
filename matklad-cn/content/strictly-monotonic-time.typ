#import "../common.typ": *

= 考虑严格单调的时间 <matklad-strictly-monotonic-time>

#note[原文：#link("https://matklad.github.io/2026/01/23/strictly-monotonic-time.html")[Considering Strictly Monotonic Time]，2026 年 1 月 23 日发布。]

单调时间是一种常用的抽象，许多东西都靠它支撑。单调性往往用下面的代码来强制保证：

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

也就是说，先向操作系统询问当前的单调时间，但不太相信它的结果，而是在进程内再设一道防线，把结果钳制住。正常情况下，操作系统所承诺的单调性是可以相信的，但经验表明，总有各种各样的少见情况，让这个承诺落空：#display[#link("https://github.com/rust-lang/rust/pull/56988")]

今天我意识到，既然已经这样做了，不妨再进一步，强制时间#emph[严格]单调：

```zig
const t = @max(t_raw, clock.guard + 1ns);
assert(t > clock.guard);
```

严格单调的好处是，断言可以收紧，#display[`assert(past <= present)`]可以变成 #display[`assert(past < present)`，]这样#emph[还能]捕获一种 bug，即传入了#emph[完全]相同的时刻。换句话说，`<=` 版本等于明确地允许两种做法：重新查询时间，或者直接使用旧的值。

反过来，有了严格单调的时间，如果看到两个数值相同的时刻，就知道它们必定来自对 `now()` 的同一次调用。时间从根本上就不那么含糊了。

这里的约束是，时间值的分辨率（#emph[不是]时钟的分辨率）需要足够高，反复 `+1` 才不会把你带到未来，不过纳秒精度似乎就够了。
