#import "../common.typ": *

= 寻找 bug <matklad-finding-bugs>

#note[原文：#link("https://matklad.github.io/2026/09/19/finding-bugs.html")[Finding Bugs]，2026 年 9 月 19 日发布。]

在发现 bug 方面，生成式（随机化）测试是否比基于例子的单元测试有效得多？#link("https://lobste.rs/s/mkv2pl/unit_tests_mark_territory_more_than#c_5nimhl")[lobste.rs 上有一场关于它的有意思的讨论]。支持单元测试的一个论据，大意是

#quote(block: true)[
我的通用模糊测试器没能找到 Rust `regex` crate 中的#link("https://github.com/rust-lang/regex/issues/1354")[这个棘手的 bug]。
]

在我看来，生成式测试应当能把那只特定的虫子抖出来，所以我自己写了#link("https://github.com/matklad/regex-fuzz")[一个小小的模糊测试器]，它确实在那个版本的 `regex` 中发现了#emph[另一个] bug，然后又发现了我所追寻的那个。我在最新版本中没有找到任何东西。我想把这个过程写下来，因为它是很好的案例研究，说明怎样着手处理这样的问题。

我想格外说清楚，我在这里的论证非常弱，因为我确切地知道自己追寻的是哪个 bug，甚至知道模糊测试器能找到它。我的主要目标是教给你这些技巧，至于它们究竟有多有效，留给你来判断。话虽如此，我认为找到#emph[第二个] bug，多少验证了这种做法。

我还想强调，编写模糊测试器来寻找已知的 bug，远不是无聊的消遣。虽然我相信，相对于其成本，生成式测试非常强大，但某个特定的测试是否足够彻底，始终是个问题。而它从来都不够，你#emph[会]在别处找到更多的 bug（这就是为什么纵深防御和#emph[运行时]的缓解措施至关重要）。而每当有虫子躲过了你的模糊测试器，首要任务就是把这件事当作#emph[模糊测试器]中的 bug，并改动它，使它能找到这个以及相关的 bug。只有在那之后，才允许你加上修正和单元测试！

== 这个 bug

对正则表达式 `".abb|b"` 和输入 `"zabb"`，较旧版本的 `regex` crate 返回 `b` 作为第一个匹配，这是不正确的，因为整个 `zabb` 都匹配：

```rust
use regex;

fn main() {
    let r = regex::Regex::new(".abb|b").unwrap();

    let m = r.find("zabb").unwrap();

    // 使用 regex-automata=0.4.15 时失败：
    assert_eq!(m.as_str(), "zabb")
}
```

怎样找到这个 bug，或者#emph[类似]的东西？

正则表达式引擎是最容易应用生成式测试的东西之一，它们是纯粹的算法。虽然很少有大型系统#emph[只是]一个算法，但在有意思的系统的组件内部，算法无处不在，所以这是实用的知识。

而到目前为止，测试算法的最重要的技巧，是与已知的正确答案作比较，即与参照实现（oracle）作比较。把算法的 `O(N log N)` 版本和 `O(N^2)` 版本都实现出来，并对照答案。

公平地说，原来的评论提到，其模糊测试器没有找到问题，是因为没有可用的参照实现。然而，如果你在设计可靠的系统，确保它有参照实现，就是你的工作的一部分！在 TigerBeetle，我们为 #link("https://jepsen.io/analyses/tigerbeetle-0.16.11")[Jepsen 测试]做的最初几件事之一，就是通过 API #link("https://github.com/tigerbeetle/tigerbeetle/pull/2481")[暴露内部的时间戳]，使 Jepsen 更容易找到 bug（TigerBeetle 是与其内部模拟器 #link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/docs/internals/vopr.md")[VOPR] #link("https://tigerbeetle.com/blog/2026-08-20-protocol-aware-dst/")[协同设计]的，后者自然可以访问时间戳和其他任何东西）。而对正则表达式引擎来说，想出参照实现应当不难，因为它们通常已经在单个门面之后自带多个专门化的实现，而这些实现可以互相作交叉检查。

但 `regex` 的情形还要更简单（这使它成为极好的案例研究）。有一个 `regex_lite` crate，它提供同样的 API。

所以，计划如下：生成正则表达式和输入文本，并检查 `regex` 与 `regex_lite` 给出相同的答案。

== 生成字符串

我会从生成随机字符串的代码开始，因为它更简单，但仍然展示了一些不平凡的想法。首先，需要随机数生成器：

```rust
use fastrand::Rng;
```

还有更花哨的技巧，它们可以给你#link("https://matklad.github.io/2026/04/20/test-case-minimization.html")[测试用例最小化]、#link("https://matklad.github.io/2021/11/07/generate-all-the-things.html")[穷举搜索]或#link("https://llvm.org/docs/LibFuzzer.html")[覆盖率引导的探索]，但这里的洞见是，即使是不起眼的伪随机数生成器，只要善加利用，也极其有效。

在开始使用随机化测试时，直觉是生成大的东西，不，是巨大的东西！正则表达式肯定会在 5 GiB 的输入上噎住吧？这通常是错误的判断。bug #emph[通常]涉及小而棘手的例子，它们把少数几项特性之间的相互作用变成武器。比起每个字符都各不相同的纯随机字符串，所有字符都相同的字符串更有可能触发 bug。

所以，我生成字符串的默认做法是这样的。#emph[首先]，固定可能的字符的字母表。得到它的一个好方法是，对所有单元测试作 `sort | unique`。然后，对每个特定的字符串，选取该字母表的一个#emph[子集]。我想要使用所有字符的字符串，但也想要只有 `a` 和 `b` 的长字符串！然后，使用字母表的给定子集来生成字符串，其中字符串的长度也是随机选取的。

为了使模糊测试高效，我想让每次迭代都尽可能快，所以确保在各次迭代之间重用内存，即小范围内的#link("https://github.com/tigerbeetle/tigerbeetle/blob/47aeb2212a255273dda508288412e537d11e4b7c/docs/ARCHITECTURE.md#static-memory-allocation")[静态分配]：

```rust
use fastrand::Rng;

fn main() {
    let mut rng = Rng::new();

    // 对所有测试重用同一块内存。
    let mut text_alphabet: Vec<u8> = vec![];
    let mut text: Vec<u8> = vec![];

    for _ in 0..1_000_000 {
        // 如果只有 6 个不同字母的反例
        // 并不存在，那么存在
        // 7 个不同字母的反例的可能性不大。
        alphabet_swarm(&mut rng, b"abcdef", &mut text_alphabet);
        let text =
            gen_string(&mut rng, &text_alphabet, &mut text);
    }
}

fn alphabet_swarm<'a>(
    rng: &mut Rng,
    all: &[u8],
    pick: &'a mut Vec<u8>,
) {
    pick.clear();
    pick.extend(all);
    rng.shuffle(pick);
    let count = rng.usize(1..=pick.len());
    pick.truncate(count);
}

fn gen_string<'a>(
    rng: &mut Rng,
    alphabet: &[u8],
    result: &'a mut Vec<u8>,
) -> &'a str {
    result.clear();
    // 同样，这是短字符串。
    // 更长的失败例子不太可能。
    let count = rng.usize(0..8);
    for _ in 0..count {
        result.push(alphabet[rng.usize(0..alphabet.len())]);
    }
    str::from_utf8(result).unwrap()
}
```

对先生成字母表、再生成字符串这个两步过程，有一种很好的思考方式。要生成字符串，需要字符的分布。#emph[可以]在一百万次迭代的每一次中都使用同样的分布。但要增添趣味，一种容易的方法是使分布#emph[本身]也是随机的。我把这种“使分布本身随机化”的想法归入 #link("https://tigerbeetle.com/blog/2025-04-23-swarm-testing-data-structures/")[swarm testing]。

== 生成正则表达式的分布

在生成正则表达式时，应用同样的技巧：

- 选取活跃的正则表达式特性的子集，
- 随机地选取大小，
- 重用内存。

从第一条开始：

```rust
#[derive(Default, Debug)]
struct ReOptions {
    alt: u16, // |
    rep: u16, // *
    any: u16, // .
    lit: u16, // 'a'
    sum: u16,
    alphabet: Vec<u8>,
}
```

正则表达式有选择 `r1|r2`、重复 `r*`、通配符 `.` 和字面量 `a`。我没有二元地启用或禁用特定的特性，而是给每项特性赋予 0 到 100 之间的权重，这更一般一些。`sum` 是所有权重的总和。要随机地选择特性，需要在 `0..sum` 中生成一个数，并找出它落在哪一段。

在任何更严肃的东西中，我会为概率和分布引入显式的类型，但在小范围内，只用两位数就完全够用了。

下面是我生成 `ReOptions` 的方法，它确保字面量的权重总是非零，并且还为它们选择字母表：

```rust
impl ReOptions {
    fn swarm(&mut self, rng: &mut Rng, alphabet_full: &[u8]) {
        // 我们*仍然*希望一次只启用少数几项特性。
        self.alt = if rng.bool() { 0 } else { rng.u16(0..100) };
        self.rep = if rng.bool() { 0 } else { rng.u16(0..100) };
        self.any = if rng.bool() { 0 } else { rng.u16(0..100) };
        self.lit = rng.u16(1..100);
        self.sum = self.alt + self.rep + self.any + self.lit;
        assert!(self.sum > 0);
        alphabet_swarm(rng, alphabet_full, &mut self.alphabet);
    }
}
```

== 生成正则表达式

现在可以生成正则表达式了。递归地来做很方便。为了避免分配，把输出缓冲区一路传递下去。为了控制正则表达式的长度，还贯穿传递 `size` 参数，而“分支”的递归调用则把 `size` 分给各个子节点：

```rust
fn gen_re(
    rng: &mut Rng,
    options: &ReOptions,
    result: &mut Vec<u8>,
) {
    result.clear();
    let size = rng.u8(0..8);
    gen_re_rec(rng, options, result, size);

}

fn gen_re_rec(
    rng: &mut Rng,
    options: &ReOptions,
    result: &mut Vec<u8>,
    size: u8,
) {
    if size == 0 {
        return; // 基本情形，空的正则表达式。
    }

    // 按照权重选取一项特性。
    let mut p = rng.u16(0..options.sum);
    if p < options.alt {
        // 选择把大小分配给
        // 两个子节点。
        let size_left = rng.u8(0..=size - 1);
        let size_right = size - size_left - 1;
        assert!(size == size_left + 1 + size_right);

        result.push(b'(');
        gen_re_rec(rng, options, result, size_left);
        result.extend(b")|(");
        gen_re_rec(rng, options, result, size_right);
        result.push(b')');
        return;
    }
    p -= options.alt;

    if p < options.rep {
        result.push(b'(');
        gen_re_rec(rng, options, result, size - 1);
        result.extend(b")*");
        return;
    }
    p -= options.rep;

    if p < options.any {
        gen_re_rec(rng, options, result, size - 1);
        result.push(b'.');
        return;
    }
    p -= options.any;

    if p < options.lit {
        gen_re_rec(rng, options, result, size - 1);
        let index = rng.usize(0..options.alphabet.len());
        let lit = options.alphabet[index];
        result.push(lit);
        return;
    }
    unreachable!();
}
```

== 搜索循环

鉴于编译正则表达式有些慢，对同一对正则表达式尝试多个字符串似乎是好主意，由此得到以下代码：

```rust
fn main() {
    let mut rng = Rng::new();

    let mut options = ReOptions::default();
    let mut text_alphabet: Vec<u8> = vec![];
    let mut text: Vec<u8> = vec![];
    let mut re: Vec<u8> = vec![];

    let mut test_count: u32 = 0;
    for _ in 0..1_000_000 {
        options.swarm(&mut rng, b"abcdef");
        alphabet_swarm(&mut rng, b"abcdefx", &mut text_alphabet);

        gen_re(&mut rng, &options, &mut re);

        let re = str::from_utf8(&re).unwrap();
        let r1 = regex::Regex::new(re).unwrap();
        let r2 = regex_lite::Regex::new(re).unwrap();

        for _ in 0..1000 {
            test_count += 1;
            let text =
                gen_string(&mut rng, &text_alphabet, &mut text);

            let m1 = r1.find(text)
                .map_or("not found", |it| it.as_str());
            let m2 = r2.find(text)
                .map_or("not found", |it| it.as_str());

            if m1 != m2 {
                eprintln!("err re={re} text={text} m1={m1} m2={m2}");
                return;
            }

            if test_count % 500_000 == 0 {
                eprintln!("ok  re={re} text={text}");
            }
        }
    }
}
```

它产生了与 issue 中类似的例子，它们有共同的后缀：

```
err re=(e)|(fee) text=xxfee
```

但也产生了有些不同的例子，没有共同的后缀：

```
err re=(f..)*.d text=xfcbdd
```

全部合在一起：

```rust
use fastrand::Rng;

fn main() {
    let mut rng = Rng::new();

    let mut options = ReOptions::default();
    let mut text_alphabet: Vec<u8> = vec![];
    let mut text: Vec<u8> = vec![];
    let mut re: Vec<u8> = vec![];

    let mut test_count: u32 = 0;
    for _ in 0..1_000_000 {
        options.swarm(&mut rng, b"abcdef");
        alphabet_swarm(&mut rng, b"abcdefx", &mut text_alphabet);

        gen_re(&mut rng, &options, &mut re);

        let re = str::from_utf8(&re).unwrap();
        let r1 = regex::Regex::new(re).unwrap();
        let r2 = regex_lite::Regex::new(re).unwrap();

        for _ in 0..1000 {
            test_count += 1;
            let text =
                gen_string(&mut rng, &text_alphabet, &mut text);

            let m1 = r1.find(text)
                .map_or("not found", |it| it.as_str());
            let m2 = r2.find(text)
                .map_or("not found", |it| it.as_str());

            if m1 != m2 {
                eprintln!("err re={re} text={text} m1={m1} m2={m2}");
                return;
            }

            if test_count % 500_000 == 0 {
                eprintln!("ok  re={re} text={text}");
            }
        }
    }
}

fn alphabet_swarm<'a>(
    rng: &mut Rng,
    all: &[u8],
    pick: &'a mut Vec<u8>,
) {
    pick.clear();
    pick.extend(all);
    rng.shuffle(pick);
    let count = rng.usize(1..=pick.len());
    pick.truncate(count);
}

fn gen_string<'a>(
    rng: &mut Rng,
    alphabet: &[u8],
    result: &'a mut Vec<u8>,
) -> &'a str {
    result.clear();
    let count = rng.usize(0..8);
    for _ in 0..count {
        result.push(alphabet[rng.usize(0..alphabet.len())]);
    }
    str::from_utf8(result).unwrap()
}

#[derive(Default, Debug)]
struct ReOptions {
    alt: u16, // |
    rep: u16, // *
    any: u16, // .
    lit: u16, // 'a'
    sum: u16,
    alphabet: Vec<u8>,
}

impl ReOptions {
    fn swarm(&mut self, rng: &mut Rng, alphabet_full: &[u8]) {
        self.alt = if rng.bool() { 0 } else { rng.u16(0..100) };
        self.rep = if rng.bool() { 0 } else { rng.u16(0..100) };
        self.any = if rng.bool() { 0 } else { rng.u16(0..100) };
        self.lit = rng.u16(1..100);
        self.sum = self.alt + self.rep + self.any + self.lit;
        assert!(self.sum > 0);
        alphabet_swarm(rng, alphabet_full, &mut self.alphabet);

    }
}

fn gen_re(
    rng: &mut Rng,
    options: &ReOptions,
    result: &mut Vec<u8>,
) {
    result.clear();
    let size = rng.u8(0..8);
    gen_re_rec(rng, options, result, size);

}

fn gen_re_rec(
    rng: &mut Rng,
    options: &ReOptions,
    result: &mut Vec<u8>,
    size: u8,
) {
    if size == 0 {
        return; // 基本情形，空的正则表达式。
    }

    // 按照权重选取一项特性。
    let mut p = rng.u16(0..options.sum);
    if p < options.alt {
        // 选择把大小分配给
        // 两个子节点。
        let size_left = rng.u8(0..=size - 1);
        let size_right = size - size_left - 1;
        assert!(size == size_left + 1 + size_right);

        result.push(b'(');
        gen_re_rec(rng, options, result, size_left);
        result.extend(b")|(");
        gen_re_rec(rng, options, result, size_right);
        result.push(b')');
        return;
    }
    p -= options.alt;

    if p < options.rep {
        result.push(b'(');
        gen_re_rec(rng, options, result, size - 1);
        result.extend(b")*");
        return;
    }
    p -= options.rep;

    if p < options.any {
        gen_re_rec(rng, options, result, size - 1);
        result.push(b'.');
        return;
    }
    p -= options.any;

    if p < options.lit {
        gen_re_rec(rng, options, result, size - 1);
        let index = rng.usize(0..options.alphabet.len());
        let lit = options.alphabet[index];
        result.push(lit);
        return;
    }
    unreachable!();
}
```

#display[#link("https://github.com/matklad/regex-fuzz")]

要点：

- 对照参照实现作模糊测试很有效，这是构建参照实现的强烈动机！
- 追求小而棘手的例子，而不是大而均匀的例子。
- 真正的模糊测试器很酷，但如果你懂得一些东西，连 xoroshiro 都可以是危险的。
- 黑盒测试很酷，但协同设计系统及其测试框架是一个杠杆点（构建参照实现！）。
- 这些东西不是火箭科学，不需要 Haskell 博士学位就能应用这些想法。
