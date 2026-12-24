#import "../common.typ": *

= 又一个泛型的两难困境 <matklad-another-generic-dilemma>

#note[原文：#link("https://matklad.github.io/2021/02/24/another-generic-dilemma.html")[Another Generic Dilemma]，2021 年 2 月 24 日发布。]

Russ Cox 在 #link("https://research.swtch.com/generic")[“The Generic Dilemma”] 中指出，下面三者只能取其二：

- 单独编译
- 不装箱的值
- 参数多态

（不过，见 #link("https://www.youtube.com/watch?v=ctS8FzqcRug")[1] 和 #link("https://gankra.github.io/blah/swift-abi/")[2]，看看怎样用足够高超的编译器魔法来达到折中。）

既然 #link("https://blog.golang.org/generics-proposal")[Go 就要有泛型了]，我想指出另一个两难困境：

#strong[任何语言最终都会有参数多态]

如果一开始只有动态分派，以后终究会加上泛型。C++ 和 Java 是这样，现在 Go 也是这样。Go 的例子很有意思：即使没有背上面向对象的偶然包袱（继承），单靠接口也不够。

为什么会这样？嗯，因为泛型对简单的事情有用。即使语言对几种参数化的数据结构作了特殊处理，如 Go 对切片、映射和通道所做的那样，也没法在它们之上作抽象。特别是，不用一些别扭的变通办法，就写不出 `list_reverse` 或 `list_sort` 函数。

好，但两难困境在哪里？两难在于，给语言加上参数多态，就打开了复杂性的闸门。至少就我的经验而言，Rust 的 trait、Haskell 的类型类和 Java 的泛型，是这些语言中有些库难用的主要原因。

这并不是说泛型天生就难，`fn reverse<T>(xs: [T]) -> [T]` 就很简单。问题在于，有了泛型，人就能造出复杂的方案，而人类又偏偏喜好复杂，两者凑在一起，结果就不妙了。

我想知道的一件事是，没有有界量化的多态语言是否实用？同样，就我有限的个人经验而言，一旦类型参数带上约束，如 `T: This<S> + That`，认知复杂性就会急剧上升。但没有约束，参数多态也可以有用：

```rust
fn sort<T: Ord>(xs: &mut [T]) { ... }
```

等价于

```rust
struct Ord<T> {
  cmp: fn(&T, &T) -> Ordering
}

fn sort<T>(ord: Ord<T>, xs: &mut [T]) { ... }
```

能不能用这个模式构建出整门语言？
