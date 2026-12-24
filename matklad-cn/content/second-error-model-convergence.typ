#import "../common.typ": *

= 错误模型的第二次大趋同 <matklad-second-error-model-convergence>

#note[原文：#link("https://matklad.github.io/2025/12/29/second-error-model-convergence.html")[The Second Great Error Model Convergence]，2025 年 12 月 29 日发布。]

我感觉以前有人说过这一点，而且不止一次，但我还是想花一点时间指出，大多数现代语言都趋同于 Joe Duffy 的 #link("https://joeduffyblog.com/2016/02/07/the-error-model/#recoverable-errors-type-directed-exceptions")[《The Error Model》] 所描述的错误管理方法，这是相对于先前关于异常处理的共识的一次代际转变。

C++、JavaScript、Python、Java、C\# 都有大致等价的 `throw`、`catch`、`finally` 构造，其运行时语义和类型规则也大致相似。即使是像 Haskell、OCaml 和 Scala 这样的函数式语言，也在文法中显著地设有异常，尽管社区的一部分人不赞成使用它。

但对 Go、Rust、Swift 和 Zig，也可以说同样的话！它们的错误处理彼此相似，而与前面那一批迥然不同，Kotlin 和 Dart 则是值得注意的，咳咳，例外。下面是现代错误处理的一些共同点：

#emph[第一]，也是最值得注意的，在调用处对可能失败的函数作标注。旧的方式是这样的：

```java
Widget widget = make_widget();
```

新的方式则是

```rust
let widget = make_widget()?;
```

```zig
const widget = try make_widget();
```

```swift
let widget = try makeWidget()
```

```go
widget, err := makeWidget()
if err != nil {
    return err
}
```

有语法标记提醒读者，特定的操作可能失败，虽然标记的啰嗦程度各不相同。对编写者来说，这个标记确保了，把函数的契约从不会失败改为可能失败（或者反过来），不仅需要改动函数定义本身，还需要改动整个调用链。另一方面，给可能失败的函数的可能错误集合加入新的错误条件，一般#emph[不]要求重新考虑只是把错误再抛出的调用处。

#emph[第二]，在检测到 bug 时，会调用单独的、不同的机制。在 Java 中，下标越界或空指针解引用（编程错误的例子）与操作性错误使用同样的语言机制。Rust、Go、Swift 和 Zig 使用单独的 panic 路径。在 Go 和 Rust 中，panic 会展开栈，并且可以通过库函数来恢复。在 Swift 和 Zig 中，panic 会中止整个进程。上层可以把下层的操作性错误归类为编程错误，所以一般有机制来把错误的结果值升级为 panic。但反过来更重要：只作“普通”计算的函数#emph[可以]有 bug，#emph[可以]失败，但人们认为这种失败是#emph[灾难性的]，它在类型系统中不可见，而在运行时足够透明。

#emph[第三]，可能失败的计算的结果是一等的值，就像 Rust 的 `Result<T, E>` 那样。一般很少有专门用于错误的类型系统机制，而 `try` 表达式只比那段小小的 Go 咒语的语法糖多一点点。Swift 则不是这样，它确实对错误作特殊处理。例如，泛型的 #link("https://developer.apple.com/documentation/swift/sequence/map(_:)")[`map`] 函数不得不显式地考虑错误，并把提早退出的决定硬编码进去：

```swift
func map<T, E>(
    _ transform: (Self.Element) throws(E) -> T
) throws(E) -> [T] where E : Error
```

Swift 确实为错误提供了#link("https://developer.apple.com/documentation/swift/result")[一等的类型]。

如果想处理异常而不是传播它，处理就局限于单个会抛出的表达式，用来处理单个特定的错误，而不是来自一整块语句的任何错误：

```rust
let widget = match make_widget() {
    Ok(it) => it,
    Err(WidgetError::NotFound) => default_widget(),
};
```

```zig
let widget = make_widget() catch |err| switch (err) {
    error.NotFound => default_widget(),
};
```

Swift 同样坚持更传统的 try catch，但有意思的是，Kotlin 确实有 `try` 表达式。

#divider

剩下的最大差异，在于错误值是什么样子的。这仍然感觉像是研究领域。这是一个难题，因为存在根本的张力：

- 一方面，在较低的层次，希望穷尽地枚举错误，以确保：
  - 内部的错误处理逻辑是完整的，没有漏掉任何情形，
  - 公开的 API 不会泄漏任何额外的、出人意料的错误条件。
- 另一方面，在较高的层次，希望把来自许多单独子系统的、差别很大的功能串在一起，而不必担心特定的错误，除了：
  - 把可能失败的函数与不会失败的函数分开，
  - 确保有某个顶层的处理程序来显示 500 错误或等价物。

这两个极端都已了解得很清楚。就穷尽性而言，没有什么比得上和类型（Rust 中的 `enum`）。我认为，这是解释为什么钟摆似乎又摆回受检异常的关键之一。

在 Java 中，方法可以抛出好几种异常之一：

```java
void f() throws FooException, BarException;
```

关键在于，#emph[不能]对这个对作抽象。调用链要么不得不重复这两种情形，要么把它们类型抹去为超类，从而丢失信息。前者有一个讨厌的副作用：如果加入第三个变体，就需要更新整条链。Java 风格的受检异常对“N 到 N + 1”的转变敏感。现代的面向值的错误管理只对“0 到 1”的转变敏感。

不过，如果哪天我又回去写 Java，会#emph[非常]想对所有会抛出的方法统一使用粗粒度的 `throws Exception` 签名。这恰恰就是了解得很清楚的#emph[第二个]极端：有类型抹去的通用错误类型，而函数的“可抛出性”只含有一个位的信息。我们只在意函数#emph[是否]会抛出，而错误本身可以是任何东西。仍然可以对动态的错误值作向下转型，来处理特定的条件，但编译器不检查这种向下转型。也就是说，向下转型是“安全的”，错误处理机制本身不会有什么东西 panic，但你永远不能确定，自己所处理的错误是否真的会出现，以及有些错误是否#emph[应当]处理却没有处理。

与 Midori 一样，Go 和 Swift 提供一等的通用错误。从 Swift 4 开始，还可以把类型收窄。

Rust 其实没有关于错误的特别强的约定，但它一开始大多使用枚举，然后 `failure` 和 `anyhow` 把聚光灯照到了通用错误类型上。

但总的来说，感觉两个极端都没有很好地满足“中点”式的错误处理。在较大的应用程序中，你多少会在意错误的种类，而且通常有少数几个地方，穷尽地作处理相当重要，但把必要的类型贯穿到那少数几个地方，会感染代码库的其余部分，并最终导致“什么都装的袋子”式的错误类型，其中有许多“死的”变体。

Zig 作了有意思的选择：假定大体上是封闭世界的编译模型，并依靠跨函数的推断来得知谁可能抛出什么。

#divider

这个故事中，我觉得最迷人的是代际的方面。关于异常，确实曾经有强烈的共识，然后有了#link("https://www.artima.com/articles/the-trouble-with-checked-exceptions")[受检异常是失败的这一共识]，而现在，突然之间，我们又回到了“受检异常”，只是有所变化，其形式是“错误就是值”的理念。从 2000 年代的沉寂，到过去十年工业界的程序设计语言理论复兴，这之间发生了什么？
