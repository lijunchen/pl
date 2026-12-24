#import "../common.typ": *

= 生成一切 <matklad-generate-all-the-things>

#note[原文：#link("https://matklad.github.io/2021/11/07/generate-all-the-things.html")[Generate All the Things]，2021 年 11 月 7 日发布。]

本文要看的，是基于性质的测试中的一种技术：完全覆盖，即穷举测试。具体说来，我们会学习怎样不用递归，就方便地枚举任何种类的组合对象。

假设有一个算法问题要解决。例如，我们想给一个数组排序：

```rust
fn sort(xs: &mut [u32]) {
    ...
}
```

要测试 `sort` 函数是否正确，可以写一批基于例子的测试用例。这种方法有两个缺陷：

- 手工生成例子很费时。
- 可能很难想出有意思的例子：我们能想到的边界情形，多半已经在代码中处理了。我们要找的，是以前没有想到的情形。

更好的方法是随机化测试：随机生成数组，检查排序的结果：

```rust
#[test]
fn naive_randomized_testing() {
  let mut rng = rand::thread_rng();
  for _ in 0..100_000 {
    let n: usize = rng.gen_range(0..1_000);
    let mut xs: Vec<u32> =
      std::iter::repeat_with(|| rng.gen()).take(n).collect();

    sort(&mut xs);

    for i in 1..xs.len() {
      assert!(xs[i - 1] <= xs[i]);
    }
  }
}
```

在这里，我们生成了十万个完全随机的测试用例！

可惜，这样做的效果，其实可能比一小组精心挑选的例子#emph[更差]。问题在于，如果完全随机地选取数组（均匀采样），得到的会是相当普通的数组。特别是，由于元素是任意的 `u32` 数，数组中极不可能有哪怕几个相等的元素。而我每次写快速排序，总有那个讨厌的 bug：当#emph[所有]元素都相等时，它会无限循环下去。

这个问题有几种解决办法。最简单的是缩小采样空间：

```rust
std::iter::repeat_with(|| rng.gen_range(0..10)).take(n).collect();
```

如果生成的不是任意的 `u32`，而是 0 到 10 之间的数，就会得到一些所有元素都相等的短数组。另一个技巧是使用基于性质的测试库，它预先定义了一些策略，用来生成有意思的序列。还有一种方法，是把基于性质的测试与覆盖率引导的模糊测试结合起来：检查某个例子时，收集这个具体输入的覆盖信息；有了一组带有覆盖信息的输入，就可以用有针对性的遗传算法，设法覆盖更多的代码。这里有一个特别有用的见解：不必为此发明新的、能感知结构的模糊测试器。可以拿一个现有的、产生字节序列的模糊测试器，把这些字节当作随机数序列，来生成结构化的输入。也就是说，模糊测试器#emph[就是]随机数生成器。这样，模糊测试器翻转原始字节数组中的位，就相当于对随机数据结构作了局部的、语义上有效的变换。

但本文讲的不是这些技术 :) 它讲的是完全覆盖。#emph[大多数] bug 都出现在小而刁钻的例子中。如果排序例程在某个有一万个元素的数组上出错，那么极有可能存在一个小得多的数组（只有几个元素），能暴露同样的 bug。所以，我们可以干脆生成长度至多为 `n`、元素不超过 `m` 的#emph[每一个]数组，一个不漏地检查：

```rust
#[test]
fn exhaustive_testing() {
  let n = 5;
  let m = 5;
  for xs in every_array(n, m) {
    sort(&mut xs);

    for i in 1..xs.len() {
      assert!(xs[i - 1] <= xs[i]);
    }
  }
}
```

问题是，`every_array` 实现起来很棘手。它是这样一种谜题：你知道怎样解，但到了第无数次去实现它时，会烦得要命：

```rust
fn every_array(n: usize, m: u32) -> Vec<Vec<u32>> {
  if n == 0 {
    return vec![Vec::new()];
  }

  let mut res = Vec::new();
  for xs in every_array(n - 1, m) {
    for x in 0..=m {
      let mut ys = xs.clone();
      ys.push(x);
      res.push(ys)
    }
  }

  res
}
```

而且，测试算法时，常常需要生成排列、组合和子集，它们都有类似的递归解法，简单但棘手。

昨天，我需要生成至多由 `n` 条线段组成的序列，坐标是不超过 `m` 的整数。这终于促使我意识到，要穷尽地枚举任意组合对象，有一种相对简单的方法。我不记得在别处见过它，这有点意外，因为这个技术似乎相当优雅。

#divider

再来看看怎样生成随机的数组：

```rust
let l: usize = rng.gen_range(0..l);
let mut xs: Vec<u32> =
  std::iter::repeat_with(|| rng.gen(..m)).take(m).collect();
```

这绝对比上面的 `every_array` 函数直截了当得多，虽然做的事情差不多。诀窍就是，拿这段“生成#emph[一个随机的]东西”的代码，让它改为生成#emph[每一个]东西。上面的代码根据随机数来作决定。具体说来，输入一个随机数序列，就生成搜索空间中的一个元素。如果枚举所有的随机数序列，就能探索整个空间。

也就是说，我们要给 `rng` 做手脚，使它不再随机，而是依次产生所有的有限数列。只要写出一个这样的生成器，就能枚举任意对象。由于我们要生成的是所有“小的”对象，索取“随机”数时总是传入一个上界。可以利用这些界限，只枚举符合它们的数列。

最终的结果会是这样：

```rust
#[test]
fn for_every_array() {
  let n = 5;
  let m = 4;

  let mut g = Gen::new();
  while !g.done() {
    let l = g.gen(n) as usize;
    let xs: Vec<_> =
      std::iter::repeat_with(|| g.gen(m)).take(l).collect::<_>();
    // `xs` 枚举所有的数组
  }
}
```

`Gen` 的实现比较直截了当。在每次迭代中，我们记住所生成的数列，连同用户要求的界限，大致是这样：

```
值：    3 1 4 4
界限：  5 4 4 4
```

要前进到下一次迭代，就找出比当前数列大、但仍满足所有界限的最小数列。“最小”意味着要尽量把靠右的数加一。在上面的例子中，最后两个四已经达到界限，不能再加。但#emph[可以]把一加一，得到 `3 2 4 4`。不过，这还不是最小的数列，`3 2 0 0` 更小。所以，把最右边能加一的数加一之后，要把后面的都置零。

完整的实现如下：

```rust
struct Gen {
  started: bool,
  v: Vec<(u32, u32)>,
  p: usize,
}

impl Gen {
  fn new() -> Gen {
    Gen { started: false, v: Vec::new(), p: 0 }
  }
  fn done(&mut self) -> bool {
    if !self.started {
      self.started = true;
      return false;
    }

    for i in (0..self.v.len()).rev() {
      if self.v[i].0 < self.v[i].1 {
        self.v[i].0 += 1;
        self.v.truncate(i + 1);
        self.p = 0;
        return false;
      }
    }

    true
  }
  fn gen(&mut self, bound: u32) -> u32 {
    if self.p == self.v.len() {
      self.v.push((0, 0));
    }
    self.p += 1;
    self.v[self.p - 1].1 = bound;
    self.v[self.p - 1].0
  }
}
```

几点说明：

- 需要 `start` 字段来标记第一次迭代，好让 `while !g.done()` 这种语法能用。去掉 `start`，改用 `do { } while !g.done()` 循环，会更自然一些，但 Rust 没有这种循环。
- `v` 存储 `(value, bound)` 序对。
- `p` 跟踪迭代过程中的当前位置。
- `v` 在概念上是一个无穷向量，只有有限个非零元素。所以，当 `p` 越过 `v` 的末尾时，我们就把一个隐含的零压入 `v`，使它具体化。
- 既然零是隐式存储的，在 `done` 中就可以直接截断向量，而不必把加一的元素之后的各元素置零。
- 有些不同寻常的是，界限本身也包括在内。这样，`bound` 为零时就不会 panic，还可以用 `gen(u32::MAX)` 生成全部的数。

来看看用我们的 `gen` 生成长度至多为 `n` 的随机数组，效果如何。我们来数一数覆盖了多少种不同的情形：

```rust
#[test]
fn gen_arrays() {
  let n = 5;
  let m = 4;
  let expected_total =
    (0..=n).map(|l| (m + 1).pow(l)).sum::<u32>();

  let mut total = 0;
  let mut all = HashSet::new();

  let mut g = Gen::new();
  while !g.done() {
    let l = g.gen(n) as usize;
    let xs: Vec<_> =
      std::iter::repeat_with(|| g.gen(m)).take(l).collect::<_>();

    all.insert(xs);
    total += 1
  }

  assert_eq!(all.len(), total);
  assert_eq!(expected_total, total as u32)
}
```

这个测试通过了。也就是说，在这个情形中，`gen` 方法既穷尽（生成了所有的数组），又高效（每个数组只生成一次）。

按照标题的承诺，现在来生成#emph[一切]。

第一种情形：应当只有一个“无”（这就是需要 `start` 的原因）：

```rust
#[test]
fn gen_nothing() {
  let expected_total = 1;

  let mut total = 0;
  let mut g = Gen::new();
  while !g.done() {
    total += 1;
  }
  assert_eq!(expected_total, total)
}
```

第二种情形：应当看到 `n` 个数和 `n*2` 个有序的数对。

```rust
#[test]
fn gen_number() {
  let n = 5;
  let expected_total = n + 1;

  let mut total = 0;
  let mut all = HashSet::new();
  let mut g = Gen::new();
  while !g.done() {
    let a = g.gen(n);

    all.insert(a);
    total += 1;
  }

  assert_eq!(expected_total, total);
  assert_eq!(expected_total, all.len() as u32);
}

#[test]
fn gen_number_pair() {
  let n = 5;
  let expected_total = (n + 1) * (n + 1);

  let mut total = 0;
  let mut all = HashSet::new();
  let mut g = Gen::new();
  while !g.done() {
    let a = g.gen(n);
    let b = g.gen(n);

    all.insert((a, b));
    total += 1;
  }

  assert_eq!(expected_total, total);
  assert_eq!(expected_total, all.len() as u32);
}
```

第三种情形：应当看到 `n * (n - 1) / 2` 个无序的数对。这个很有意思：在这里，第二个决定取决于第一个，但我们仍然高效地枚举了所有情形（没有重复）。（顺便问一句：你有没有意识到，从 `n` 个对象中选出两个的方法数，等于前 `n` 个自然数之和？）

```rust
#[test]
fn gen_number_combination() {
  let n = 5;
  let expected_total = n * (n + 1) / 2;

  let mut total = 0;
  let mut all = HashSet::new();
  let mut g = Gen::new();
  while !g.done() {
    let a = g.gen(n - 1);
    let b = a + 1 + g.gen(n - a - 1);
    all.insert((a, b));
    total += 1;
  }

  assert_eq!(expected_total, total);
  assert_eq!(expected_total, all.len() as u32);
}
```

我们已经生成了所有的数组，那就再试试所有的排列。仍然高效：

```rust
#[test]
fn gen_permutations() {
  let n = 5;
  let expected_total = (1..=n).product::<u32>();

  let mut total = 0;
  let mut all = HashSet::new();
  let mut g = Gen::new();
  while !g.done() {
    let mut candidates: Vec<i32> = (1..=n).collect();
    let mut permutation = Vec::new();
    for _ in 0..n {
      let idx = g.gen(candidates.len() as u32 - 1);
      permutation.push(candidates.remove(idx as usize));
    }

    all.insert(permutation);
    total += 1;
  }

  assert_eq!(expected_total, total);
  assert_eq!(expected_total, all.len() as u32);
}
```

子集：

```rust
#[test]
fn gen_subset() {
    let n = 5;
    let expected_total = 1 << n;

    let mut total = 0;
    let mut all = HashSet::new();
    let mut g = Gen::new();
    while !g.done() {
        let s: Vec<_> = (0..n).map(|_| g.gen(1) == 1).collect();

        all.insert(s);
        total += 1;
    }

    assert_eq!(expected_total, total);
    assert_eq!(expected_total, all.len() as u32);
}
```

组合：

```rust
#[test]
fn gen_combinations() {
    let n = 5;
    let m = 3;
    let fact = |n: u32| -> u32 { (1..=n).product() };
    let expected_total = fact(n) / (fact(m) * fact(n - m));

    let mut total = 0;
    let mut all = HashSet::new();
    let mut g = Gen::new();
    while !g.done() {
        let mut candidates: Vec<u32> = (1..=n).collect();
        let mut combination = BTreeSet::new();
        for _ in 0..m {
            let idx = g.gen(candidates.len() as u32 - 1);
            combination.insert(candidates.remove(idx as usize));
        }

        all.insert(combination);
        total += 1;
    }

    assert_eq!(expected_total, total);
    assert_eq!(expected_total, all.len() as u32);
}
```

这一个其实会失败：虽然这段代码生成了所有的组合，但有些组合生成了不止一次。具体说来，这里生成的是 k-排列（元素次序有意义的组合）。这样虽然不高效，但用来作穷举测试没有问题（因为每个组合仍会生成）。不过，也有高效的版本：

```rust
let mut combination = BTreeSet::new();
for c in 1..=n {
  if combination.len() as u32 == m {
    break;
  }
  if combination.len() as u32 + (n - c + 1) == m {
    combination.extend(c..=n);
    break;
  }
  if g.gen(1) == 1 {
    combination.insert(c);
  }
}
```

我想，所有标准的组合结构都在这里了。有意思的是，这种方法对非标准的结构也有效。例如，对于引出这一切的问题 #link("https://cses.fi/problemset/task/2168")，我需要生成线段的序列：

```rust
#[test]
fn gen_segments() {
  let n = 5;
  let m = 6;

  let mut total = 0;
  let mut all = HashSet::new();
  let mut g = Gen::new();
  while !g.done() {
    let l = g.gen(n);

    let mut xs = Vec::new();
    for _ in 0..l {
      if m > 0 {
        let l = g.gen(m - 1);
        let r = l + 1 + g.gen(m - l - 1);
        if !xs.contains(&(l, r)) {
          xs.push((l, r))
        }
      }
    }

    all.insert(xs);
    total += 1;
  }
  assert_eq!(all.len(), 2_593_942);
  assert_eq!(total, 4_288_306);
}
```

由于有 `.contains` 检查，会有一些重复，但只要线段的所有序列都生成了，这就不成问题。此外，各个例子严格地按复杂程度排序：越早的例子，线段越少，坐标越小。这意味着，第一个不能通过性质测试的例子，保证就是最小的反例！真妙！

就是这些！下次需要测试什么东西时，想一想能不能干脆把所有“足够小”的输入都枚举一遍。如果可行，你可以写经典的递归枚举器，也可以使用这个命令式的 `Gen`。

#strong[更新（2021-11-28）：]

现在有了 Rust 实现（#link("https://crates.io/crates/exhaustigen")[crates.io 链接]）和 C++ 实现（#link("https://github.com/graydon/exhaustigen")[GitHub 链接]）。#link("https://arxiv.org/abs/1710.10385")[“Capturing the Future by Replaying the Past”] 是一篇相关的论文，其中的技巧是通过异常和重放来模拟定界 continuation，从而模拟任意单子，上述技术是它的特例。

平衡括号序列：

```rust
#[test]
fn gen_parenthesis() {
  let n = 5;
  let expected_total = 1 + 1 + 2 + 5 + 14 + 42;

  let mut total = 0;
  let mut all = HashSet::new();
  let mut g = Gen::new();
  while !g.done() {
    let l = g.gen(n);
    let mut s = String::new();
    let mut bra = 0;
    let mut ket = 0;
    while ket < l {
      if bra < l && (bra == ket || g.gen(1) == 1) {
        s.push('(');
        bra += 1;
      } else {
        s.push(')');
        ket += 1;
      }
    }

    all.insert(s);
    total += 1;
  }

  assert_eq!(expected_total, total);
  assert_eq!(expected_total, all.len() as u32);
}
```
