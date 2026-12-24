#import "../common.typ": *

= 封装字段的生命周期 <matklad-encapsulating-lifetime-of-the-field>

#note[原文：#link("https://matklad.github.io/2018/05/04/encapsulating-lifetime-of-the-field.html")[Encapsulating Lifetime of the Field]，2018 年 5 月 4 日发布。]

本文讲的是一个恼人的 Rust 模式和一个恼人的变通办法，并没有好的解决方案 :)

== 问题陈述

假设有一个结构体，里面有一些引用。现在，你想在另一个更大的结构体中存放对它的引用，大概是这样：

```rust
struct Foo<'a> {
    buff: &'a String
}

struct Context<'f> {
    foo: &'f Foo
}
```

这样写的代码无法编译：

```
error[E0106]: missing lifetime specifier
 --> src/main.rs:8:14
  |
8 |     foo: &'f Foo
  |              ^^^ expected lifetime parameter
```

要修正它，得给 `Foo` 加上另一个生命周期：

```rust
struct Foo<'a> {
    buff: &'a String
}

struct Context<'f, 'a: 'f> {
    foo: &'f Foo<'a>
}
```

本文的主题就是由此而来的问题。`Foo` 本应是实现细节，但它的生命周期 `'a` 却泄漏到了 `Context` 的接口上，于是 `Context` 的大多数使用者都得写出这个生命周期，连同约束 `'a: 'f`。注意，这种影响是传递的：一般说来，Rust 结构体必须写出它所含类型的生命周期，还有那些类型所含类型的生命周期，还有再往里的……不过我们还是专注于这个两层的例子吧！

问题是，能不能想办法对 `Context` 的使用者隐藏这个 `'a`？有意思的是，大约半年前，我在#link("https://users.rust-lang.org/t/dealing-with-references-to-references/14065")[这个 urlo 帖子]中第一次提炼出这个问题；今天，在 #link("https://github.com/rust-lang/cargo/pull/5476")[\#5476] 中与 #link("https://github.com/dwijnand")[\@dwijnand] 一起重构 Cargo 的一些内部代码时，我偶然碰到了一个办法，只要眯起眼睛使劲看，它勉强可以算是解决方案。

== 更完整的例子

我们来写一个稍长一些的例子，检查生命周期这样安排在实践中是否真的行得通。

```rust
struct Foo<'a> {
    buff: &'a String
}

impl<'a> Foo<'a> {
    fn len(&self) -> usize {
        self.buff.len()
    }
}

struct Context<'f, 'a: 'f> {
    foo: &'f Foo<'a>
}

// 注意这里不得不重复难看的约束 `'a: 'f`！
impl<'f, 'a: 'f> Context<'f, 'a> {
    fn new(foo: &'f Foo<'a>) -> Self {
        Context { foo }
    }

    fn len(&self) -> usize {
        self.foo.len()
    }
}

// 检查确实能由 `Foo` 创建 `Context`，
// 并调用它的方法。
fn test<'f, 'a>(foo: &'f Foo<'a>) {
    let ctx = Context::new(foo);
    ctx.len();
}
```

#link("https://play.rust-lang.org/?gist=874046bf74f60644a59f75023518fa0c&version=stable&mode=debug")[playground]

== 第一种修正

首先自然会想到，试着对 `&` 和 `Foo` 使用同一个生命周期 `'f`：语法上说得通，何不一试？

```rust
struct Foo<'a> {
    buff: &'a String
}

impl<'a> Foo<'a> {
    fn len(&self) -> usize {
        self.buff.len()
    }
}

struct Context<'f> {
    foo: &'f Foo<'f>
}

impl<'f> Context<'f> {
    fn new<'a>(foo: &'f Foo<'a>) -> Self {
        Context { foo }
    }

    fn len(&self) -> usize {
        self.foo.len()
    }
}

fn test<'f, 'a>(foo: &'f Foo<'a>) {
    let ctx = Context::new(foo);
    ctx.len();
}
```

#link("https://play.rust-lang.org/?gist=5be80cbb6d896399953ece71babf4f70&version=stable&mode=debug")[playground]

出乎意料，它竟然可以！稍后我会给出这种做法失效的情形，不过先来弄懂它#emph[为什么]可行。奥妙在 `new` 方法中，它可以更明确地写成

```rust
fn new<'a: 'f>(foo: &'f Foo<'a>) -> Self {
    let foo1: &'f Foo<'f> = foo;
    Context { foo: foo1 }
}
```

这里，我们把 `&'f Foo<'a>` 赋给了一个类型不同的变量，其类型是 `&'f Foo<'f>`。为什么允许这样做？在 `Foo` 中，生命周期 `'a` 只用于共享引用，这意味着 `Foo` 对 `'a` 是#link("https://doc.rust-lang.org/nomicon/subtyping.html")[协变]的。而这又意味着，如果 `'a: 'f`，编译器就可以把 `Foo<'a>` 当作 `Foo<'f>` 来用。换句话说，rustc 可以缩短这个生命周期。

有意思的是，原来的 `new` 函数并没有写 `'a: 'f`，尽管在 `impl` 块上我们不得不显式地加上这个约束。对函数来说，编译器会从参数推断出这样的约束。

希望在这番关于型变的讨论中，我弄反极性的次数是偶数 :-)

== 换成不变

我们来捣点乱，加入一些唯一引用：

```rust
struct Foo<'a> {
    buff: &'a mut String
}

impl<'a> Foo<'a> {
    fn push(&mut self, c: char) {
        self.buff.push(c)
    }
}

struct Context<'f, 'a: 'f> {
    foo: &'f mut  Foo<'a>
}

impl<'f, 'a: 'f> Context<'f, 'a> {
    fn new(foo: &'f mut Foo<'a>) -> Self {
        Context { foo }
    }

    fn push(&mut self, c: char) {
        self.foo.push(c)
    }
}

fn test<'f, 'a>(foo: &'f mut Foo<'a>) {
    let mut ctx = Context::new(foo);
    ctx.push('9');
}
```

#link("https://play.rust-lang.org/?gist=e9353288e05a31ce504bc073fd05ead0&version=stable&mode=debug")[playground]

现在 `Foo` 是不变的，所以前面的方案行不通了：

```rust
struct Context<'f> {
    foo: &'f mut  Foo<'f>
}

impl<'f> Context<'f> {
    fn new<'a: 'f>(foo: &'f mut Foo<'a>) -> Self {
        let foo1: &'f mut Foo<'f> = foo;
        Context { foo: foo1 }
    }

    fn push(&mut self, c: char) {
        self.foo.push(c)
    }
}
```

```
error[E0308]: mismatched types
  --> src/main.rs:17:37
   |
17 |         let foo1: &'f mut Foo<'f> = foo;
   |                                     ^^^ lifetime mismatch
   |
   = note: expected type `&'f mut Foo<'f>`
              found type `&'f mut Foo<'a>`
```

#link("https://play.rust-lang.org/?gist=f2b6ceab4e82d9f02d605befabe59524&version=stable&mode=debug")[playground]

== 亮出存在量化

让我们再看看 `Context` 类型：

```rust
struct Context<'f, 'a: 'f> {
    foo: &'f mut  Foo<'a>
}
```

我们想表达的是：在 `Context` 内部，有#emph[某个]生命周期 `'a`，`Context` 的使用者不必关心它，因为它反正活得比 `'f` 长。我#emph[想]，对应的语法会是这样的：

```rust
struct Context<'f> {
    foo: &'f mut for<'a: f> Foo<'a>
}
```

可惜，`for` 只支持 trait 和函数指针，而且在那里它的极性相反，是“对所有”而不是“存在”，所以用在结构体上会得到

```
error[E0404]: expected trait, found struct `Foo`
  --> src/main.rs:12:30
   |
12 |     foo: &'f mut for<'a: 'f> Foo<'a>
   |                              ^^^^^^^ not a trait
```

== 一个 hack

不过，我在读 Cargo 源代码时意识到，这里#emph[可以]用 trait！

```rust
struct Foo<'a> {
    buff: &'a mut String
}

impl<'a> Foo<'a> {
    fn push(&mut self, c: char) {
        self.buff.push(c)
    }
}

trait Push {
    fn push(&mut self, c: char);
}

impl<'a> Push for Foo<'a> {
    fn push(&mut self, c: char) {
        self.push(c)
    }
}

struct Context<'f> {
    foo: &'f mut (Push + 'f)
}

impl<'f> Context<'f> {
    fn new<'a>(foo: &'f mut Foo<'a>) -> Self {
        let foo: &'f mut Push = foo;
        Context { foo }
    }

    fn push(&mut self, c: char) {
        self.foo.push(c)
    }
}

fn test<'f, 'a>(foo: &'f mut Foo<'a>) {
    let mut ctx = Context::new(foo);
    ctx.push('9');
}
```

#link("https://play.rust-lang.org/?gist=7d94842bad6cc92652e3d175e6cf435f&version=stable&mode=debug")[playground]

我们加了一个 `Push` trait，它的接口与 `Foo` 结构体相同，但#strong[不]以生命周期为参数。之所以可以这样，是因为 `Foo` 的接口其实并不依赖于生命周期 `'a`。于是我们就能神奇地写出 `foo: &'f mut (Push + 'f)`。正是这个 `+ 'f` 把 `'a` 隐藏成了“某个未知的、活得比 `'f` 长的生命周期”。

== 改进这个 hack

前面的方案有许多问题：难看、复杂，还引入了动态分派。我不知道怎样解决这些问题，所以还是来谈谈我知道怎么对付的吧 :-)

`Push` trait 重复了 `Foo` 结构体的接口。这#emph[还不算]太糟，因为 `Foo` 只有一个方法。但如果 `Bar` 有十几个方法呢？能不能写一个更一般的 trait，让我们直接访问 `Foo`？看起来是可以的，至少在一定程度上：

```rust
struct Foo<'a> {
    buff: &'a mut String
}

impl<'a> Foo<'a> {
    fn push(&mut self, c: char) {
        self.buff.push(c)
    }
}

trait WithFoo {
    fn with_foo<'f>(&'f mut self, f: &mut FnMut(&'f mut Foo));
}

impl<'a> WithFoo for Foo<'a> {
    fn with_foo<'f>(&'f mut self, f: &mut FnMut(&'f mut Foo)) {
        f(self)
    }
}

struct Context<'f> {
    foo: &'f mut (WithFoo + 'f)
}

impl<'f> Context<'f> {
    fn new<'a>(foo: &'f mut Foo<'a>) -> Self {
        let foo: &'f mut WithFoo = foo;
        Context { foo }
    }

    fn push(&mut self, c: char) {
        self.foo.with_foo(&mut |foo| foo.push(c))
    }
}

fn test<'f, 'a>(foo: &'f mut Foo<'a>) {
    let mut ctx = Context::new(foo);
    ctx.push('9');
}
```

#link("https://play.rust-lang.org/?gist=419d72db0b34c6cdc69a507a1fab2689&version=stable&mode=debug")[playground]

这是怎么回事？一般说来，我们想表达的是“存在某个生命周期 `'a`，除了 `'a: 'f` 之外，我们对它一无所知”。Rust 只对函数支持类似的构造：`for<'a> fn foo(&'a i32)` 表示这个函数对所有生命周期 `'a` 都适用。诀窍就在于把前者转换成后者！回调 `f` 脱糖后的类型是 `&mut for<'x> FnMut(&'f mut Foo<'x>)`。也就是说，它是一个能接受任意生命周期的 `Foo` 的函数。有了这个回调，就可以把带有特定生命周期的 `Foo` 交给它。

== 结论

本文的代码例子里尽是 `Foo` 和 `Bar`，但核心问题是真实存在的，并且极大地影响着 Rust 代码的设计。给结构体加上一个生命周期，就等于给它“下了毒”：凡是含有它作为成员的结构体，也都得声明这个生命周期。我很想知道这个问题的正经解法：这里介绍的 trait 对象的变通办法，与其说是实用的做法，不如说更接近代码高尔夫。

讨论见 #link("https://www.reddit.com/r/rust/comments/8h2kt5/blog_post_encapsulating_lifetime_of_the_field/")[/r/rust]。
