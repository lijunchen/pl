#import "../common.typ": *

= 调用处依赖注入 <matklad-csdi>

#note[原文：#link("https://matklad.github.io/2020/12/28/csdi.html")[Call Site Dependency Injection]，2020 年 12 月 28 日发布。]

本文介绍调用处依赖注入模式。它是一个相当低层的品种，与企业级的依赖注入没有多大关系。这个模式有几分 Rust 特色。

通常，在实现一个需要用户提供某种功能的类型时，首先想到的是在构造函数中提供它：

```rust
struct Engine {
    config: Config,
    ...
}

impl Engine {
    fn new(config: Config) -> Engine { ... }
    fn go(&mut self) { ... }
}
```

在这个例子中，我们实现 `Engine`，由调用者提供 `Config`。

另一种做法是，在每次方法调用时传入依赖：

```rust
struct Engine {
    ...
}

impl Engine {
    fn new() -> Engine { ... }
    fn go(&mut self, config: &Config) { ... }
}
```

在 Rust 中，后者（调用处注入）有时能更好地与生命周期配合。来看例子！

== 惰性字段

在第一个例子中，我们想根据其他字段，惰性地计算某个字段的值。大概是这样：

```rust
struct Widget {
    name: String,
    name_hash: Lazy<u64>,
}

impl Widget {
    fn new(name: String) -> Widget {
        Widget {
            name,
            name_hash: Lazy::new(|| {
                compute_hash(&self.name)
            }),
        }
    }
}
```

这个设计的问题是，它在 Rust 中行不通。`Lazy` 中的闭包需要访问 `self`，这会产生自引用的数据结构！

解决办法是在使用 `Lazy` 的地方提供闭包：

```rust
struct Widget {
    name: String,
    name_hash: OnceCell<u64>,
}

impl Widget {
    fn new(name: String) -> Widget {
        Widget {
            name,
            name_hash: OnceCell::new(),
        }
    }
    fn name_hash(&self) -> u64 {
        *self.name_hash.get_or_init(|| {
            compute_hash(&self.name)
        })
    }
}
```

== 间接散列表

下一个例子是把自定义的散列函数接入散列表。在 Rust 的标准库中，这只能在类型层面做到，即为类型实现 `Hash` trait。更一般的设计，是在运行时用散列函数把散列表参数化。C++ 就是这样做的。但在 Rust 中，这样还不够一般。

考虑一个字符串驻留器，它把字符串存放在向量中，并额外维护一个基于散列的索引：

```rust
struct Interner {
    vec: Vec<String>,
    set: HashSet<usize>,
}

impl Interner {
    fn intern(&mut self, s: &str) -> usize { ... }
    fn lookup(&self, i: usize) -> &str { ... }
}
```

`set` 字段把字符串存放在散列表中，但用指向相邻的 `vec` 的下标来表示它们。

用闭包来构造 `set` 行不通，原因与 `Lazy` 行不通相同：这会产生自引用的结构。在 C++ 中有变通办法：可以把 `vec` 装箱，让 `Interner` 与闭包共享一个稳定的指针。在 Rust 中，这会产生别名，使人无法使用 `&mut Vec`。

奇怪的是，用有序的 vec 代替散列，在 std 的 API 中就行得通：

```rust
struct Interner {
    vec: Vec<String>,
    // 不变式：有序
    set: Vec<usize>,
}

impl Interner {
    fn intern(&mut self, s: &str) -> usize {
        let idx = self.set.binary_search_by(|&idx| {
            self.vec[idx].cmp(s)
        });
        match idx {
            Ok(idx) => self.set[idx],
            Err(idx) => {
                let res = self.vec.len();
                self.vec.push(s.to_string());
                self.set.insert(idx, res);
                res
            }
        }
    }
    fn lookup(&self, i: usize) -> &str { ... }
}
```

这是因为闭包是在调用处而不是在构造处提供的。

hashbrown crate 通过 #link("https://docs.rs/hashbrown/0.9.1/hashbrown/hash_map/struct.HashMap.html#method.raw_entry_mut")[RawEntry] 为散列表提供了这种风格的 API。

== 每个容器的分配器

第三个例子来自 Zig 程序设计语言。与 Rust 不同，Zig 没有钦定的全局分配器。Zig 中的容器有两种风格。“Managed”风格把分配器作为构造函数的参数，并把它存为字段（#link("https://github.com/ziglang/zig/blob/1590ed9d6aea95e5a21e3455e8edba4cdb374f2c/lib/std/array_list.zig#L36-L43")[源代码]）。“Unmanaged”风格则给每个方法加上 `allocator` 参数（#link("https://github.com/ziglang/zig/blob/1590ed9d6aea95e5a21e3455e8edba4cdb374f2c/lib/std/array_list.zig#L436-L440")[源代码]）。

第二种做法更节俭：可以用一个分配器引用来管理许多容器。

== 胖指针

最后一个例子来自 Rust 语言本身。为了实现动态分派，Rust 使用宽两个字的胖指针。第一个字指向对象，第二个字指向虚表。这些指针是在以泛型方式使用具体类型的地方制造出来的。

这与 C++ 不同，C++ 在构造时把虚表指针嵌入对象本身。

#divider

看过所有这些例子之后，我开始对 Scala 风格的隐式参数有了好感。考虑下面这段假想的 Rust 代码，它使用 Zig 风格的向量：

```rust
{
    let mut a = get_allocator();
    let mut xs = Vec::new();
    let mut ys = Vec::new();
    xs.push(&mut a, 1);
    ys.push(&mut a, 2);
}
```

这里的问题是 `Drop`：释放向量需要访问分配器，而不清楚怎样提供它。Zig 使用 defer 语句而不是析构函数，从而避开了这个问题。如果 Rust 有隐式参数，我想下面这样就行得通：

```rust
impl<implicit a: &mut Allocator, T> Drop for Vec<T>
```

#divider

最后，我想分享一个例子，其中调用处依赖注入的思路帮助我发现了更好的应用层架构。

rust-analyzer 的许多行为都是可以配置的。内嵌提示有开关，补全可以调整，还有一些功能会因编辑器而异。最初的实现是把一个全局的 `Config` 结构体与其余的分析状态存放在一起。然后，各个子系统读取这个 `Config` 中的一部分。为了避免通过这个共享的结构体把互不相干的功能耦合在一起，配置的键是动态的：

```rust
type Config = HashMap<String, String>;
```

这套系统能用，但感觉相当别扭。

目前的实现简单得多。不再把单个 `Config` 存为状态的一部分，而是让每个方法接受一个特定的配置参数：

```rust
fn get_completions(
    analysis: &Analysis,
    config: &CompletionConfig,
    file: FileId,
    offset: usize,
)

fn get_inlay_hints(
    analysis: &Analysis,
    config: &HintsConfig,
    file: FileId,
)
```

代码不仅更简单，也更灵活。由于配置不再是状态的一部分，同一个功能可以根据上下文使用不同的配置。例如，显式调用的补全可以与异步的补全不同。

讨论见 #link("https://old.reddit.com/r/rust/comments/kmd41e/blog_post_call_site_dependency_injection/")[/r/rust]。
