#import "../common.typ": *

= 错误模型的第二次大趋同 <matklad-second-error-model-convergence>

#note[原文：#link("https://matklad.github.io/2025/12/29/second-error-model-convergence.html")[The Second Great Error Model Convergence]，2025 年 12 月 29 日发布。]

我感觉以前有人说过这一点，而且不止一次，但我还是想花一点时间指出，大多数现代语言，在错误管理上都趋同于 Joe Duffy 在 #link("https://joeduffyblog.com/2016/02/07/the-error-model/#recoverable-errors-type-directed-exceptions")[《The Error Model》] 中所描述的方法。与从前关于异常处理的共识相比，这是一次代际转变。

C++、JavaScript、Python、Java、C\# 都有大致等价的 `throw`、`catch`、`finally` 构造，运行时语义和类型规则也大致相似。即使是像 Haskell、OCaml 和 Scala 这样的函数式语言，异常在文法中也占有显著的位置，尽管社区中有一部分人不赞成使用它。

但对 Go、Rust、Swift 和 Zig，也可以说同样的话！它们的错误处理彼此相似，而与前面那一批迥然不同，至于 Kotlin 和 Dart，则是明显的，咳咳，例外。现代的错误处理有以下一些共同点：

#emph[第一]，也是最显眼的，对可能失败的函数，在调用处要作标注。旧的方式是这样的：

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

语法上有一个标记，提醒读者这个操作可能失败，只是标记有的简短，有的啰嗦。对编写者来说，有了这个标记，要把函数从不会失败改为可能失败（或者反过来），就不仅要改动函数定义本身，还要改动整个调用链。反过来，如果函数本来就可能失败，只是多了一种可能的错误，那么对只是把错误再抛出的调用处，一般就#emph[不]必重新考虑。

#emph[第二]，检测到 bug 时，走的是另一套单独的机制。在 Java 中，下标越界或空指针解引用（都是编程错误）与操作性错误使用同样的语言机制。Rust、Go、Swift 和 Zig 则有单独的 panic 路径。在 Go 和 Rust 中，panic 会展开栈，并且可以通过库函数来恢复。在 Swift 和 Zig 中，panic 会中止整个进程。下层的操作性错误，上层可以视为编程错误，所以一般都有机制，把错误的结果值升级为 panic。但更重要的是反过来的一面：只作“普通”计算的函数#emph[也可以]有 bug，#emph[也可以]失败，但人们认为这种失败是#emph[灾难性的]，它在类型系统中看不见，在运行时也基本上不必理会。

#emph[第三]，可能失败的计算，结果是一等的值，就像 Rust 的 `Result<T, E>` 那样。类型系统中一般很少有专门用于错误的机制，而 `try` 表达式也差不多只是那段小小的 Go 咒语的语法糖。Swift 则不同，它确实对错误作特殊处理。例如，泛型的 #link("https://developer.apple.com/documentation/swift/sequence/map(_:)")[`map`] 函数不得不专门考虑错误，并把“提早退出”的决定写死在里面：

```swift
func map<T, E>(
    _ transform: (Self.Element) throws(E) -> T
) throws(E) -> [T] where E : Error
```

Swift 确实为错误提供了#link("https://developer.apple.com/documentation/swift/result")[一等的类型]。

如果想处理异常，而不是传播它，那么处理的范围只是一个会抛出的表达式和一种特定的错误，而不是一整块语句所产生的任何错误：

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

剩下的最大差异，在于错误值是什么样子的。感觉这仍然是一个有待研究的领域。它之所以难，是因为存在根本的矛盾：

- 一方面，在较低的层次，我们希望穷尽地枚举错误，以确保：
  - 内部的错误处理逻辑是完整的，没有漏掉任何情形；
  - 公开的 API 不会冒出额外的、出人意料的错误。
- 另一方面，在较高的层次，我们希望把来自许多子系统的、差别很大的功能串在一起，而不必操心具体的错误，只需要：
  - 把可能失败的函数与不会失败的函数分开；
  - 确保有某个顶层的处理程序，能显示 500 错误之类。

这两个极端，大家都已了解得很清楚。要穷尽，没有什么比得上和类型（Rust 中的 `enum`）。为什么钟摆似乎又摆回了受检异常？我认为，这是关键的原因之一。

在 Java 中，方法可以声明会抛出若干种异常：

```java
void f() throws FooException, BarException;
```

关键在于，这一对异常#emph[不能]抽象成一个整体。调用链要么处处重复这两种情形，要么把类型抹去，只留下超类，从而丢失信息。前者有一个讨厌的副作用：如果加入第三种，整条链都需要更新。Java 风格的受检异常，对“N 到 N + 1”的变化很敏感。现代的面向值的错误管理，只对“0 到 1”的变化敏感。

不过，如果哪天我又回去写 Java，会#emph[非常]想让所有会抛出的方法都统一使用粗粒度的 `throws Exception` 签名。这恰恰就是大家了解得很清楚的#emph[第二个]极端：有一个抹去了类型的通用错误类型，而函数的“可抛出性”只含有一个二进制位的信息。我们只在意函数#emph[是否]会抛出，至于错误本身，可以是任何东西。要处理特定的错误，仍然可以把动态的错误值向下转型，但编译器不作检查。也就是说，向下转型是“安全的”，错误处理机制本身不会 panic，但你永远不能确定，自己所处理的错误是否真的会出现，又有没有什么错误是#emph[应当]处理却没有处理的。

与 Midori 一样，Go 和 Swift 提供一等的通用错误。从 Swift 4 开始，还可以把类型收窄。

关于错误，Rust 其实没有特别强的约定，但它一开始大多使用枚举，后来 `failure` 和 `anyhow` 让通用错误类型受到了瞩目。

但总的来说，感觉介于“中间”的错误处理，两个极端都照顾得不好。在较大的应用程序中，你多少会在意错误的种类，而且通常有那么几个地方，必须穷尽地处理。但要把所需的类型一路传到那几个地方，就会波及代码库的其余部分，最后得到“什么都往里装”的错误类型，其中有许多“死的”变体。

Zig 的选择很有意思：大体上假定封闭世界的编译模型，依靠跨函数的推断来得知谁可能抛出什么。

#divider

这个故事中，我觉得最迷人的是它的代际更替。关于异常，确实曾经有过强烈的共识，然后#link("https://www.artima.com/articles/the-trouble-with-checked-exceptions")[大家又一致认为受检异常是失败的]，而现在，突然之间，我们又回到了“受检异常”，只是改头换面，成了“错误就是值”的理念。从 2000 年代的沉寂，到过去十年工业界的程序设计语言理论复兴，这之间究竟发生了什么？
