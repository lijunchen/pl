#import "../common.typ": *

= 错误的 ABI <matklad-error-abi>

#note[原文：#link("https://matklad.github.io/2025/11/09/error-ABI.html")[Error ABI]，2025 年 11 月 9 日发布。]

#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[“强类型的错误码”]一文的后续。

关于用代数数据类型来表示错误，一种常见的论证是：

#enum(numbering: "A)", tight: true,
[错误信息只在发生错误时才填入，],
[而错误很少发生，在冷路径上，],
[因此，填入诊断信息本质上是免费的，是零成本抽象。],
)

这个论证不完全正确。天真地用代数数据类型来组合错误，确实会使正常路径劣化。由枚举递归地组合而成的错误对象往往很大，这使 `size_of<Result<T, E>>` 膨胀，从而使整个调用栈上的函数都采用“通过内存返回大结构体”的 ABI。这里的关键是错误的传染性：只要在某条代码路径上有一个大的错误，不论它多么罕见，都会使各处的代码变差。

这就是为什么成熟的错误处理库把错误隐藏在细指针后面，在 Rust 中，这种做法由 #link("https://github.com/rust-lang-deprecated/failure/blob/0.1.3/src/small_error.rs#L27-L31")[`failure`] 开创，并由 #link("https://github.com/dtolnay/anyhow/blob/3d65a7849c79b3faf9e731eda553cadcc98985a2/src/error.rs#L367-L374")[`anyhow`] 在整个生态系统中推广。但这需要全局分配器，它也不完全是零成本的。

== 选择

究竟该怎样返回结果？默认的选项是把 `-> Result<T, E>` 当作任何其他用户定义的数据类型：小就放入寄存器，大就放入栈内存。如上所述，这不够理想，因为它会由于大的冷错误，而把小的热值溢出到内存。

更聪明的做法是规定，`-> Result<T, E>` 的 ABI 与 `T` 完全相同，只是为 `E` 保留单个寄存器（这要求错误是寄存器大小的）。在有状态标志的体系结构上，甚至可以通过（例如）溢出标志来表明错误的存在。

最后，另一个选项是规定，就 ABI 而言，`-> Result<T, E>` 的行为与 `-> T` #emph[完全相同]，对错误没有任何照顾。在#emph[返回]错误时，不是跳转到返回地址，而是在旁表中查找它，找出相应的错误恢复地址，并跳转到#emph[那里]。这就是栈展开！

大胆的断言是，展开是最优的做法！我不知道有什么好的、可重现的基准测试集，但我觉得下面两个来源可信：

- #link("https://joeduffyblog.com/2015/12/19/safe-native-code/#error-model")
- #link("https://youtu.be/LorcxyJ9zr4?si=HESn1LfHek5Qlfi0")

与 async 一样，要把可见的编程模型与内部的实现细节分开！`Result<T, E>` 可以通过栈展开来实现，而异常也可以通过检查返回值来实现。

== 结论

错误的 ABI 多半需要是特殊的，所以编译器需要了解错误。如果你的语言在支持灵活的用户定义类型和控制流方面出类拔萃，多半只需要在后端作特殊处理，而在其他地方使用普通的用户定义类型。如果你的语言在抽象能力方面至多是中等，那么多半有理由使错误在表层语义中也成为一等的。
