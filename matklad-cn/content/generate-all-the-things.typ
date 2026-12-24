#import "../common.typ": *

= 生成一切 <matklad-generate-all-the-things>

#note[原文：#link("https://matklad.github.io/2021/11/07/generate-all-the-things.html")[Generate All the Things]，2021 年 11 月 7 日发布。]

在本文中，我们要看看基于性质的测试中的一种技术：完全覆盖 / 穷举测试。具体说来，我们会学习怎样方便地枚举任何种类的组合对象，而不使用递归。

首先，假设有一个算法问题要解决。例如，我们想给数的数组排序：

```rust
fn sort(xs: &mut [u32]) {
    ...
}
```

要测试 `sort` 函数是否正常工作，可以写一批基于例子的测试用例。这种方法有两个缺陷：

- 手工生成例子很费时。
- 可能很难想出有意思的例子：我们想到过的任何边界情形，多半已经在代码中处理了。我们想找到以前没有想到的情形。

更好的方法是随机化测试：直接生成随机的数组，并检查它已排好序：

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

可惜，结果其实可能比一小组精心挑选的例子#emph[更糟]。问题在于，如果完全随机地选取数组（均匀采样），得到的会是相当普通的数组。特别是，由于元素是任意的 `u32` 数，生成的数组极不可能含有哪怕几个相等的元素。而我每次写快速排序，总有那个讨厌的 bug：当#emph[所有]元素都相等时，它会无限循环下去。

这个问题有几种修正办法。最简单的是缩小采样空间：

```rust
std::iter::repeat_with(|| rng.gen_range(0..10)).take(n).collect();
```

如果生成的不是任意的 `u32`，而是 0 到 10 之间的数，就会得到一些所有元素都相等的短数组。另一个技巧是使用基于性质的测试库，它预先定义了一些生成有意思的序列的策略。还有一种方法是把基于性质的测试与覆盖制导的模糊测试结合起来。在检查某个例子时，收集这个具体输入的覆盖信息。有了一组带有覆盖信息的输入，就可以应用有针对性的遗传算法，设法覆盖更多的代码。这里有一个特别富有成果的见解：不必为此发明新的、能感知结构的模糊测试器。可以拿一个现有的、产生字节序列的模糊测试器，把这些字节当作随机数序列，来生成结构化的输入。本质上，我们是说，模糊测试器#emph[就是]随机数生成器。这样，当模糊测试器翻转原始字节数组中的位时，它就对随机数据结构作了局部的、语义上有效的变换。

但本文讲的不是这些技术 :) 它讲的是完全覆盖的想法。#emph[大多数] bug 都涉及小而棘手的例子。如果排序例程在某个有一万个元素的数组上出错，那么极有可能存在一个小得多的数组（只有几个元素），能暴露同样的 bug。所以，我们可以干脆生成长度至多为 `n`、元素不超过 `m` 的#emph[每一个]数组，并穷尽地检查它们：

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

这里的问题是，实现 `every_array` 很棘手。它是那种你知道怎样解，但第无数次去实现时烦人至极的谜题：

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

而且，对于算法，你常常需要生成排列、组合和子集，它们都有类似的、简单但棘手的递归解法。

昨天，我需要生成至多由 `n` 条线段组成的序列，坐标是不超过 `m` 的整数，这终于促使我意识到，有一种相对简单的方法，可以穷尽地枚举任意组合对象。我不记得在别处见过它，这让我意外，因为这个技术似乎相当优雅。

#divider

让我们再看看怎样生成随机的数组：

```rust
let l: usize = rng.gen_range(0..l);
let mut xs: Vec<u32> =
  std::iter::repeat_with(|| rng.gen(..m)).take(m).collect();
```

这绝对比上面的 `every_array` 函数直截了当得多，虽然做的事情差不多。诀窍就是，拿这段“生成#emph[一个随机的]东西”的代码，让它改为生成#emph[每一个]东西。在上面的代码中，我们根据随机数来作决定。具体说来，一个随机数的输入序列，生成搜索空间中的一个元素。如果枚举所有的随机数序列，就能探索整个空间。

本质上，我们要给 `rng` 做手脚，使它不再随机，而是产生所有的有限数列。只要写出这样的数列的一个生成器，我们就获得了枚举任意对象的能力。由于我们感兴趣的是生成所有“小的”对象，在索取“随机”数时总是传入一个上界。可以利用这些界限，只枚举符合它们的数列。

所以，最终的结果会是这样：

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

`Gen` 的实现相对直截了当。在每次迭代中，我们记住所生成的数列，连同用户所要求的界限，大致是这样：

```
值：    3 1 4 4
界限：  5 4 4 4
```

要前进到下一次迭代，就找出比当前数列大、但仍满足所有界限的最小数列。“最小”意味着我们会尝试把最右边的数加一。在上面的例子中，最后两个四已经达到界限，所以不能加一。但#emph[可以]把一加一，得到 `3 2 4 4`。不过，这不是最小的数列，`3 2 0 0` 更小。所以，在把能加一的最右边的数加一之后，把其余的都置零。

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

- 需要 `start` 字段来跟踪第一次迭代，并使 `while !g.done()` 这种语法能用。去掉 `start`，使用 `do { } while !g.done()` 循环，会更自然一些，但 Rust 没有这种循环。
- `v` 存储 `(value, bound)` 序对。
- `p` 跟踪迭代过程中的当前位置。
- `v` 在概念上是一个无穷向量，只有有限个非零元素。所以，当 `p` 越过 `v` 的末尾时，我们就把一个隐含的零压入 `v`，使它具体化。
- 既然零是隐式存储的，在 `done` 中就可以直接截断向量，而不必把加一的元素之后的各元素置零。
- 有些不同寻常的是，界限本身是包括在内的。这样，`bound` 为零时就不会 panic，还可以用 `gen(u32::MAX)` 生成全部的数。

来看看我们的 `gen` 在生成长度至多为 `n` 的随机数组时表现如何。我们会统计覆盖了多少种不同的情形：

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

这个测试通过了。也就是说，在这个情形中，`gen` 方法既是穷尽的（生成了所有的数组），又是高效的（每个数组只生成一次）。

正如本文标题所承诺的，现在让我们来生成#emph[一切]。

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

第二种情形：我们预期会看到 `n` 个数和 `n*2` 个有序的数对。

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

第三种情形：我们预期会看到 `n * (n - 1) / 2` 个无序的数对。这个很有意思：在这里，第二个决定取决于第一个，但我们仍然高效地枚举了所有情形（没有重复）。（顺便问一句：你有没有意识到，从 `n` 个对象中选出两个的方法数，等于前 `n` 个自然数之和？）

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

我们已经生成了所有的数组，那就来试试创建所有的排列。仍然高效：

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

这一个其实会失败：虽然这段代码生成了所有的组合，但有些组合生成了不止一次。具体说来，这里生成的是 k-排列（元素次序有意义的组合）。它虽然不高效，但对穷举测试的目的来说没有问题（因为仍会生成任何一个组合）。尽管如此，也有高效的版本：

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

我想，这就覆盖了所有标准的组合结构。有意思的是，这种方法对非标准的结构也有效。例如，对于引出这一切的问题 #link("https://cses.fi/problemset/task/2168")，我需要生成线段的序列：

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

由于有 `.contains` 检查，会有一些重复，但只要生成了线段的所有序列，这就不成问题。此外，各个例子严格地按复杂程度排序：较早的例子线段更少、坐标更小。这意味着，第一个不能通过性质测试的例子，保证就是最小的反例！真妙！

就是这些！下次需要测试什么东西时，考虑一下能不能干脆穷尽地枚举所有“足够小”的输入。如果可行，你可以写经典的递归枚举器，也可以使用这个命令式的 `Gen`。

#strong[更新（2021-11-28）：]

现在有了 Rust 实现（#link("https://crates.io/crates/exhaustigen")[crates.io 链接]）和 C++ 实现（#link("https://github.com/graydon/exhaustigen")[GitHub 链接]）。#link("https://arxiv.org/abs/1710.10385")[“Capturing the Future by Replaying the Past”] 是一篇相关的论文，它把上述技术作为“通过异常和重放来模拟定界 continuation，从而模拟任意单子”这一技巧的特例。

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
