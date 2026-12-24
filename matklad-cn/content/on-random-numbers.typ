#import "../common.typ": *

= 关于随机数 <matklad-on-random-numbers>

#note[原文：#link("https://matklad.github.io/2023/01/04/on-random-numbers.html")[On Random Numbers]，2023 年 1 月 4 日发布。]

这篇短文把“随机数”这个主题分解为几个主要成分，并把它们与 Rust 生态系统对应起来。

== 真正的随机性 <matklad-on-random-numbers-1>

为了密码学的目的（例如，为公钥密码学生成密钥对），你需要真正的随机数，它们来源于真正随机的物理信号（硬件随机数生成器、键盘输入等）。这里的 API 的形状是：

```rust
fn fill_buffer_with_random_data(buf: &mut [u8])
```

由于这从根本上需要与某些物理设备打交道，这项任务由操作系统处理。不同的操作系统提供不同的 API，对它们的介绍超出了本文的范围（以及我自己的知识）。

在 Rust 中，#link("https://lib.rs/getrandom")[`getrandom`] crate 为这项功能提供了跨平台的包装。

Rust 标准库没有公开这项功能，这是它的一大缺陷。获取密码学安全的随机数据，与获取当前时间或读取标准输入属于同一类操作系统服务。可以说它甚至更重要，因为这项功能的大多数应用都对安全至关重要。

== 伪随机数生成器

对于各种非密码学的随机化算法，你需要从固定的、确定性的 `seed` 开始，生成统计上与随机不可区分的数流。这里的 API 的形状是：

```rust
fn random_u32(state: &mut f64) -> u32
```

有许多不同的算法可以做到这一点。#link("https://lib.rs/fastrand")[`fastrand`] crate 实现了足够接近最先进水平的算法。

或者，也可以用 9 行代码实现一个足够好的 PRNG：

```rust
pub fn random_numbers(seed: u32) -> impl Iterator<Item = u32> {
  let mut random = seed;
  std::iter::repeat_with(move || {
    random ^= random << 13;
    random ^= random >> 17;
    random ^= random << 5;
    random
  })
}
```

这段代码取自 Rust 的标准库（#link("https://github.com/rust-lang/rust/blob/1.55.0/library/core/src/slice/sort.rs#L559-L573")[来源]）。

给 PRNG 设定种子的最好方式，通常是使用固定的常量。如果绝对需要种子中有#emph[一些]随机性，可以使用下面的 hack：

```rust
pub fn random_seed() -> u64 {
  std::hash::Hasher::finish(&std::hash::BuildHasher::build_hasher(
    &std::collections::hash_map::RandomState::new(),
  ))
}
```

在 Rust 中，散列映射包含一定的随机化，以避免由于碰撞而导致的、可以遭人利用的病态行为。上面的代码片段就提取了那份随机性。

== 非均匀分布的随机数，均匀分布的随机非数。

好的 PRNG 会给出 `u32` 数的序列，其中每个数出现的可能性都相同。可以用 `random_u32() % 10` 把它转换为 0 到 10 的数。对大多数目的来说，这足够好了，但它通不过严格的统计检验。因为 2#super[32] 不能被 10 整除，0 会比 `9` 略微更频繁一点点。有一个算法可以正确地做到这一点（如果 `random_u32()` 非常大，落入 2#super[32] 除以 10 之后真正的余数部分，就把它扔掉再试一次）。

有时，你想用 `random_u32()` 来生成其他种类的随机事物，如 3D 球面上的随机点，或者随机排列。这也有相应的算法。

球面：在单位立方体中生成随机点；如果它也在单位球内，就把它投影到表面上，否则扔掉再试一次。

排列：随机选取一个元素作为第一个，再从其余元素中随机选取一个作为第二个，如此等等，这种朴素的算法就行。

有一些库提供了这类算法的合集。例如，`fastrand` 包含最常见的算法，如生成指定范围内的数、生成浮点数或打乱切片。

`rand` 则包含较冷僻的情形，如上面提到的球面上的点，或者正态分布。

== 环境中的全局随机数源

人们习惯于预期存在一个已经为你设定好种子的全局随机数生成器。这是反模式：在绝大多数情形下，显式地传递随机数生成器会得到更好的软件。特别是，这是确定性测试的必要条件。

无论如何，把 PRNG 的状态存储在线程局部变量中，就可以实现这项功能：

```rust
use std::cell::Cell;

pub fn thread_local_random_u32() -> u32 {
  thread_local! {
      static STATE: Cell<u64> = Cell::new(random_seed())
  }
  STATE.with(|cell| {
    let mut state = cell.get();
    let result = random_u32(&mut state);
    cell.set(state);
    result
  })
}
```

== rand

#link("https://lib.rs/rand")[`rand`] 是一个伞式 crate，包含以上所有内容。`rand` 还提供灵活的、基于 trait 的“插件”接口，使你能够混合搭配 PRNG 与算法的不同组合。`rand` 的用户接口主要由扩展 trait 构成。

== 随机性的种类

回到本文的开头，非常重要的是区分下面两种用例：

- 把不可预测的数据用于密码学
- 把统计上均匀的随机数据用于随机算法

虽然这两种用例的名字里都有“随机性”，但它们并不相交，底层的算法和 API 也没有任何共同之处。它们在物理上就不同：一个是系统调用，另一个是把整数映射到整数的纯函数。
