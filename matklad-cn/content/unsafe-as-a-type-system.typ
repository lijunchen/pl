#import "../common.typ": *

= 把 unsafe 看作人工辅助的类型系统 <matklad-unsafe-as-a-type-system>

#note[原文：#link("https://matklad.github.io/2019/07/25/unsafe-as-a-type-system.html")[Unsafe as a Human-Assisted Type System]，2019 年 7 月 25 日发布。]

这是一篇短文，介绍看待 Rust 的 `unsafe` 的又一种方式。

今天，有人在 rustc 中发现了一个有意思的 #link("https://github.com/rust-lang/rust/issues/62894")[bug]，它让我意识到，`unsafe` 对保持代码的可维护性究竟有多大用处。故事始于几个月前，当时我正随意浏览 #link("http://github.com/rust-lang/rust/")[rust-lang/rust] 最近的 pull request。那会儿我多半在等代码编译完 :\] 总之，一个 #link("https://github.com/rust-lang/rust/pull/58061")[pull request] 引起了我的注意，看 diff 时，我发现有一处用了 `unsafe`，大致是这样：

```rust
fn map_in_place<T, F>(t: &mut T, f: F)
where
    F: FnOnce(T) -> T,
{
    unsafe { std::ptr::write(t, f(std::ptr::read(t))); }
}
```

这个函数把一个 `T -> T` 函数应用于 `&mut T` 值，类似于 #link("https://crates.io/crates/take_mut")[`take_mut`] crate。

在 Rust 中，有一种安全的做法，就是暂时用一个没用的值替换原来的值（#link("http://giphygifs.s3.amazonaws.com/media/MS0fQBmGGMaRy/giphy.gif")[Jones 的技巧]）：

```rust
fn map_in_place_safe<T, F>(t: &mut T, f: F)
where
    F: FnOnce(T) -> T,
    T: Default,
{
    let stolen_t = std::mem::replace(t, T::default());
    t = f(stolen_t)
}
```

在 `map_in_place` 中，没有 `T: Default` 约束，所以这个技巧不适用。这个函数转而用（`unsafe` 的）`ptr::read` 从唯一引用中取出一个拥有所有权的值，再用 `ptr::write` 把新值存回去，而不调用析构函数。

然而，这段代码有一种特别的 `unsafe` 坏味道：它在 `unsafe` 块内调用了用户提供的代码（`f`）。这通常是不可取的，因为它使不变式更难推理：任意的代码可以做出任意出人意料的事。

#aside[
在这个例子中，“用户代码”清晰可见：它就是用户提供的闭包。问题并不总是这么明显：例如，任意代码可能藏在一个看似无害的 `<` 运算符后面，而这个运算符作用于泛型的 `T: Ord`。
]

果然，这个函数是不可靠的：如果 `f` 发生 panic 并展开栈，`t` 的值就会 drop 两次！这里的解决办法（我是从 `take_mut` crate 得知的）是：如果闭包 panic，就直接中止进程。严厉，但有效！

要不要提出这个问题，我非常犹豫：显然，在编译器内部，我们知道自己在做什么，而且出错的情形看来极为边缘。尽管如此，我还是留了评论，中止的办法也实现了。

你猜怎么着？今天来了一份 bug 报告（#link("https://github.com/rust-lang/rust/issues/62894")[\#62894]），表明闭包在某些情形下确实会 panic，于是 `rustc` 中止了。说清楚一点，这里的中止#emph[是件好事]！如果 rustc 没有中止，那就是释放后使用。

请注意这有多棒：一个随意浏览的代码评审者，只看了一个单行的函数，就防止了一个内存安全问题。之所以能够如此，有两个原因：

+ 代码标记了 `unsafe`，因而显眼。
+ 安全性的推理是纯局部的：要对这个 `unsafe` 块作推理，不需要理解整个 PR（或周围的代码）。

最后一点尤其有意思，因为正是它使得类型系统#super[\[1\]]在大规模软件开发中普遍有效：

+ 类型检查是局部的过程（视语言而定，可以逐个表达式、逐个函数或逐个模块地进行）。每一步都近乎平凡：验证子表达式具有正确的类型，并得出结果的类型。
+ 合在一起，这些局部的静态检查保证了一个极不平凡的全局性质：在运行时，所有值的实际类型都与推断出的变量静态类型相符。

Rust 的 `unsafe` 与此类似：如果我们验证了每一处 `unsafe` 的使用（局部性质！）都是正确的，就保证了整个程序不含未定义行为。

不过，魔鬼藏在细节之中，现实要稍微微妙一些。

#emph[第一]，`unsafe` 要由人来检查，所以是人工辅助的类型系统。而人的问题在于，人总是会犯错。

#emph[第二]，检查 `unsafe` 可能牵涉相当大的一块代码。例如，如果你实现 `Vec`，那么在定义它的模块中，任何地方都可以（安全地）写它的 `length` 字段。这意味着 `Vec` 的 `Deref` impl 是否正确，取决于整个模块。通常的说法是，`unsafe` 代码的边界是模块，但我很希望看到更精确的刻画。例如，在 `map_in_place` 的例子中，很明显只需检查一个函数。另一方面，如果 `Vec` 的字段是 `pub(super)` 的，那么父模块也得仔细审查。

#emph[第三]，要让所有的 `unsafe` 块在技术上都正确，易如反掌：把每个函数都标成 `unsafe` 就行了。但这样做毫无用处！同样，如果整个生态系统随随便便地使用 `unsafe`，它的价值就会降低，因为会有许多不正确的 `unsafe` 块，每多评审一个块也会更难。

#emph[第四]，很可能也是最令人不安的一点：两个 `unsafe` 块各自正确，#link("http://smallcultfollowing.com/babysteps/blog/2016/10/02/observational-equivalence-and-unsafe-code/")[并不保证]它们合在一起也正确！不过不必惊慌：在实践中，`unsafe` 的现实用法确实是可以组合的。

讨论见 #link("https://www.reddit.com/r/rust/comments/chvl50/blog_post_unsafe_as_a_humanassisted_type_system/")[r/rust]。

#strong[更新（2020-08-17）：] 哎呀，#link("https://lobste.rs/s/9e7o8e/comparative_unsafety#c_btqrdt")[我又干了一次]。

\[1\] `unsafe` 其实是一种效应系统，不过这里的区别并不重要。
