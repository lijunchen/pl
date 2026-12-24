#import "../common.typ": *

= 快速而简单的 Rust 驻留器 <matklad-fast-simple-rust-interner>

#note[原文：#link("https://matklad.github.io/2020/03/22/fast-simple-rust-interner.html")[Fast and Simple Rust Interner]，2020 年 3 月 22 日发布。]

本文介绍一种在 Rust 中编写驻留器（interner）的简单技术，我还没有见过别处有记载。

字符串驻留是一种经典优化，适用于需要处理大量相同字符串的场合。典型的例子是编译器：程序中的大多数标识符都会重复出现好几次。

驻留的原理，是保证每个不同的字符串在内存中只有一份标准副本。它有以下好处：

- 为存放字符串而分配的内存更少。
- 如果所有字符串都已标准化，就可以用指针相等来比较，只需 `O(1)`（而不是 `O(n)`）。
- 驻留的字符串本身可以用一个下标（通常是 `u32`）而不是 `(ptr, len)` 序对来表示，这样，含有字符串的数据结构就更紧凑。

Rust 中最简单的驻留器可以是这样的：

```rust
use std::collections::HashMap;

#[derive(Default)]
pub struct Interner {
    map: HashMap<String, u32>,
    vec: Vec<String>,
}

impl Interner {
    pub fn intern(&mut self, name: &str) -> u32 {
        if let Some(&idx) = self.map.get(name) {
            return idx;
        }
        let idx = self.map.len() as u32;
        self.map.insert(name.to_owned(), idx);
        self.vec.push(name.to_owned());

        debug_assert!(self.lookup(idx) == name);
        debug_assert!(self.intern(name) == idx);

        idx
    }

    pub fn lookup(&self, idx: u32) -> &str {
        self.vec[idx as usize].as_str()
    }
}
```

为了去除重复，我们把字符串存放在 `HashMap` 中。为了由下标映射回字符串，我们又把字符串存放在 `Vec` 中。

昨天我不太喜欢这个方案，原因有二：

- 分配太多：每个驻留的字符串都有#emph[两次]单独的分配。
- 用 `HashMap` 感觉像作弊，肯定应该有更好的、更经典的数据结构！

于是我花了半个晚上，拼凑出一个不作分配的、基于#link("https://en.wikipedia.org/wiki/Trie")[字典树]（trie）的驻留器。结果是：字典树确实把分配次数从 `O(n)` 渐近地降到了 `O(log(n))`。可惜，它比上面的代码片段更慢、更大，也复杂得多。尽量减少分配#emph[的确]重要，但分配器相当快，不应当为此牺牲其他一切。另外，Rust 的 `HashMap`（由 #link("https://github.com/Amanieu/")[\@Amanieu] 根据 #link("https://abseil.io/blog/20180927-swisstables")[Swiss Table] 实现）#strong[很快]。

#details(title: [给好奇的读者：我所用的字典树设计])[
字典树是逐字节建立的（每个节点至多有 256 个子节点）。每个内部节点都标有一个字节。叶节点标有子串，这样只有公共前缀才需要每个字节一个节点。

为了避免为每个驻留的字符串单独分配，我们把它们存放在#emph[一个]长长的 `String` 中。驻留的字符串用 `Span`（一对下标）表示，指明它在大缓冲区中的位置。

字典树本身是树形结构，可以用标准的技巧，把节点紧密排列在数组中并使用下标，从而避免为每个节点单独分配。不过，每个节点的子节点数可能不同，所以节点本身的大小是可变的。我们仍然可以在数组中分配它们，办法是自己写一个迷你分配器（使用分离空闲链表）！

节点的子节点表示为有序的链接数组。查找用二分搜索，插入用简单的线性移位。每个节点至多 256 个子节点，应该#emph[不至于]太糟。此外，我们预先分配 256 个节点，第一步转移使用数组下标。

链接是分层组织的。第 `n` 层存放许多长度为 #code[2#super[n]] 的 `[Link]` 块（都在同一个连续数组中）。每一块表示一个节点的链接（可能还有一些富余的容量）。节点知道自己的链接个数（由此得出所在的层）和层中的第一个链接，因此能找到自己的块。如果有空间，节点的新链接就加入当前的块。如果块已满，就先把它复制到一个两倍大的块中，再把旧块加入空闲块列表以便重用。

下面是这个数据结构的完整定义：

```rust
pub struct Interner {
    trie: Vec<Node>,
    links: Vec<Layer>,
    strs: Vec<Span>,
    buf: String,
}

struct Span { start: u32, end: u32 }

struct Node {
    str: Option<u32>,
    n_links: u8,
    first_link: u32,
//  layer: u32 = first_link.next_power_of_two(),
}

struct Link { byte: u8, node: u32, }

struct Layer {
    links: Vec<Link>,
    free: Vec<u32>,
}
```

只看字段，不必去看其余 150 行相当棘手的实现，就能明白这东西是怎样工作的，是不是酷得不可思议？
]

不过，实现字典树让我意识到，可以对朴素的驻留器作一个简单的优化，来消除多余的分配。在字典树中，我把所有驻留的字符串拼接成一个巨大的 `String`，并用 `(u32, u32)` 下标对作为字符串切片的内部表示。

如果把这个想法移植到朴素的驻留器上，就得到：

```rust
struct Span { start: u32, end: u32 }

struct Interner {
    map: HashMap<Span, u32>,
    vec: Vec<Span>,
    buf: String,
}

impl Interner {
    pub fn intern(&mut self, name: &str) -> u32 { ... }

    pub fn lookup(&self, idx: u32) -> &str {
        let Span { start, end } = self.vec[idx as usize]
        &self.buf[start as usize..end as usize]
    }
}
```

这里的问题是，我们其实没法为 `Span` 写出能用的 `Eq` 和 `Hash` 实现。理论上是可能的：要比较两个 `Span`，先借助 `buf` 把它们解析成 `&str`，再比较字符串。但 Rust 的 API 无法表达这个想法。而且，即使 `HashMap` 允许在#emph[构造]时提供一个取键的闭包，也无济于事！

```rust
impl HashMap<K, V, KeyFn, Key>
where
    KeyFn: Fn(&K) -> Key,
    Key: Hash + Eq,
{
    fn new_with_key_fn(key_fn: F) -> Self { ... }
}
```

这样的 API 会触犯借用检查器，因为 `key_fn` 必须从同一个 `struct` 中借用。可行的做法是在每次操作 `HashMap` 时，都在调用处提供 `key_fn`，但这会大大损害使用体验和易用性。正是这个问题，使得 Rust 中惰性值的设计#link("https://github.com/matklad/rfcs/blob/std-lazy/text/0000-standard-lazy-types.md#why-not-lazy-as-a-primitive")[有些不同寻常]。

#aside[
如果你需要这种“在调用处提供闭包”的容器，可以使用有序的 `Vec`，#link("https://doc.rust-lang.org/std/primitive.slice.html#method.binary_search_by_key")[`binary_search_by_key`] 正是这种模式。

另一种选择是 `hashbrown` crate，它有#link("https://docs.rs/hashbrown/0.7.1/hashbrown/hash_map/struct.RawVacantEntryMut.html#method.insert_with_hasher")[原始条目 API]。
]

不过，用一点 `unsafe`，就能做到类似的效果。诀窍是在把字符串加入 `buf` 时，确保它们永远不会搬移，即使后面又加入了更多字符串。这样，就可以直接在 `HashMap` 中存放 `&str`。为了使地址稳定，我们使用 #link("https://crates.io/crates/typed_arena")[`typed_arena`] crate 的另一个技巧。如果 `buf` 满了（加入新字符串会使旧指针失效），就分配一个两倍大的新缓冲区，而#emph[不]复制旧缓冲区的内容。

完整的实现如下：

#listing(highlight: "42-48")[
```rust
use std::{mem, collections::HashMap};

pub struct Interner {
    map: HashMap<&'static str, u32>,
    vec: Vec<&'static str>,
    buf: String,
    full: Vec<String>,
}

impl Interner {
    pub fn with_capacity(cap: usize) -> Interner {
        let cap = cap.next_power_of_two();
        Interner {
            map: HashMap::default(),
            vec: Vec::new(),
            buf: String::with_capacity(cap),
            full: Vec::new(),
        }
    }

    pub fn intern(&mut self, name: &str) -> u32 {
        if let Some(&id) = self.map.get(name) {
            return id;
        }
        let name = unsafe { self.alloc(name) };
        let id = self.map.len() as u32;
        self.map.insert(name, id);
        self.vec.push(name);

        debug_assert!(self.lookup(id) == name);
        debug_assert!(self.intern(name) == id);

        id
    }

    pub fn lookup(&self, id: u32) -> &str {
        self.vec[id as usize]
    }

    unsafe fn alloc(&mut self, name: &str) -> &'static str {
        let cap = self.buf.capacity();
        if cap < self.buf.len() + name.len() {
            let new_cap = (cap.max(name.len()) + 1)
                .next_power_of_two();
            let new_buf = String::with_capacity(new_cap);
            let old_buf = mem::replace(&mut self.buf, new_buf);
            self.full.push(old_buf);
        }

        let interned = {
            let start = self.buf.len();
            self.buf.push_str(name);
            &self.buf[start..]
        };

        &*(interned as *const str)
    }
}
```
]

增加容量的确切规则稍微复杂一些：

```rust
let new_cap = (cap.max(name.len()) + 1).next_power_of_two();
```

仅仅加倍是不够的，还得确保新字符串确实放得下。

本来可以用单个 `bufs: Vec<String>` 代替 `buf` 和 `full`。把最后一个缓冲区拆分为单独字段的好处是，静态地保证了至少有一个缓冲区。这样，访问活动缓冲区时就免去了边界检查和 `.unwrap`。

我们还用 `&'static str` 来伪造内部引用。#link("https://github.com/rust-lang/miri")[Miri]（正在开发中的 Rust UB 检查器）对此不太满意。我还没有深究，这可能又是 #link("https://github.com/rust-lang/rust/pull/61114")[rust-lang/rust\#61114] 的一个实例。为稳妥起见，可以改用 `*const str`，再加上少许样板代码来委托 `PartialEq` 和 `Hash`。某种（假想的）`'unsafe` 生命周期在这里也可能有用！我们使用伪造的 `'static` 之所以可靠，关键在于 `alloc` 函数是私有的；公开的 `lookup` 函数（通过生命周期省略）把生命周期缩短为 `&self` 的生命周期。

如果用于真正的实现，我会作两处改动：

- 使用 `rustc_hash::FxHashMap`。它是标准的 Rust `HashMap`，但换用了更快的（但不能抵御 DOS 攻击的）散列函数 `FxHash`。`Fx` 代表 #strong[F]irefo#strong[x]，它是 FNV 散列的一种变体，最初用在这个浏览器中。

- 为字符串下标加上 newtype 包装：

  ```rust
  #[derive(Debug, Clone, Copy, Eq, PartialEq, Hash)]
  struct StrId(u32);
  ```

关于 Rust 中快速而简单的字符串驻留，我要说的就是这些！讨论见 #link("https://www.reddit.com/r/rust/comments/fn1jxf/blog_post_fast_and_simple_rust_interner/")[/r/rust]。
