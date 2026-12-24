#import "../common.typ": *

= 关于随机数 <matklad-on-random-numbers>

#note[原文：#link("https://matklad.github.io/2023/01/04/on-random-numbers.html")[On Random Numbers]，2023 年 1 月 4 日发布。]

“随机数”这个主题包含几个主要的部分。这篇短文把它们一一拆开，并说明它们在 Rust 生态系统中各对应什么。

== 真正的随机性 <matklad-on-random-numbers-1>

用于密码学时（例如，为公钥密码生成密钥对），需要真正的随机数，它们来自真正随机的物理信号（硬件随机数生成器、键盘输入等）。这时，API 是这个样子：

```rust
fn fill_buffer_with_random_data(buf: &mut [u8])
```

这从根本上需要与某些物理设备打交道，所以由操作系统来处理。不同的操作系统提供不同的 API，要逐一介绍它们，就超出了本文的范围（以及我自己的知识）。

在 Rust 中，#link("https://lib.rs/getrandom")[`getrandom`] crate 把这项功能包装成了跨平台的形式。

Rust 标准库没有公开这项功能，这是它的一大缺陷。获取密码学安全的随机数据，与获取当前时间或读取标准输入属于同一类操作系统服务。可以说它甚至更重要，因为用到这项功能的地方，大多对安全至关重要。

== 伪随机数生成器

各种与密码学无关的随机化算法，则需要从固定的、确定性的 `seed` 开始，生成一串数，在统计上与随机数没有区别。这时，API 是这个样子：

```rust
fn random_u32(state: &mut f64) -> u32
```

这样的算法有许多种。#link("https://lib.rs/fastrand")[`fastrand`] crate 所实现的，与最先进的水平已经相当接近。

自己写也行，只要 9 行代码，就能实现一个足够好的 PRNG：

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

给 PRNG 设定种子，最好的方式通常是使用固定的常量。如果种子中非得有#emph[一些]随机性不可，可以使用下面的 hack：

```rust
pub fn random_seed() -> u64 {
  std::hash::Hasher::finish(&std::hash::BuildHasher::build_hasher(
    &std::collections::hash_map::RandomState::new(),
  ))
}
```

Rust 的散列映射包含一定的随机化，免得有人利用碰撞，故意制造病态的行为。上面的代码片段取出的，就是那份随机性。

== 非均匀分布的随机数，均匀分布的随机非数。

好的 PRNG 会给出一串 `u32`，其中每个数出现的可能性都相同。可以用 `random_u32() % 10` 把它转换为 0 到 10 的数。对大多数用途来说，这足够好了，但它通不过严格的统计检验。因为 2#super[32] 不能被 10 整除，`0` 出现的次数会比 `9` 多那么一点点。有一个算法可以正确地做到（如果 `random_u32()` 非常大，落入 2#super[32] 除以 10 剩下的那个余数部分，就把它扔掉再试一次）。

有时，你想用 `random_u32()` 来生成其他的随机事物，如球面上的随机点，或者随机排列。这也有相应的算法。

球面：在单位立方体中生成随机点；如果它也在单位球内，就把它投影到表面上，否则扔掉再试一次。

排列：朴素的算法就行，即随机选取一个元素作为第一个，再从其余元素中随机选取一个作为第二个，如此等等。

有一些库收集了这类算法。例如，`fastrand` 包含最常见的几种，如生成指定范围内的数、生成浮点数、打乱切片。

`rand` 则包含一些较冷僻的，如上面提到的球面上的点，还有正态分布。

== 无处不在的全局随机数源

人们习惯于认为，总有一个已经设定好种子的全局随机数生成器。这是反模式：在绝大多数情形下，显式地传递随机数生成器，软件会更好。特别是，要让测试具有确定性，就非这样不可。

不管怎么说，把 PRNG 的状态存储在线程局部变量中，就可以实现这项功能：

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

#link("https://lib.rs/rand")[`rand`] 是一个伞式 crate，以上内容无所不包。`rand` 还提供灵活的、基于 trait 的“插件”接口，可以任意搭配不同的 PRNG 与算法。`rand` 面向用户的接口主要由扩展 trait 构成。

== 随机性的种类

回到本文的开头，区分下面两种用途非常重要：

- 把不可预测的数据用于密码学
- 把统计上均匀的随机数据用于随机算法

虽然这两种用途的名字里都有“随机性”，但它们互不相干，底层的算法和 API 也没有任何共同之处。它们在物理上就不同：一个是系统调用，另一个是从整数到整数的纯函数。
