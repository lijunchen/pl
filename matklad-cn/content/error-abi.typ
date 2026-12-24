#import "../common.typ": *

= 错误的 ABI <matklad-error-abi>

#note[原文：#link("https://matklad.github.io/2025/11/09/error-ABI.html")[Error ABI]，2025 年 11 月 9 日发布。]

本文是#link("https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html")[“强类型的错误码”]一文的续篇。

有人主张用代数数据类型来表示错误，常见的理由是：

#enum(numbering: "A)", tight: true,
[只有发生错误时才填入错误信息，],
[而错误很少发生，处在冷路径上，],
[因此，填入诊断信息基本上不花代价，是零成本抽象。],
)

这个论证不完全正确。简单地用代数数据类型来组合错误，确实会拖累正常路径。由枚举层层组合而成的错误对象往往很大，这会使 `size_of<Result<T, E>>` 膨胀，从而使整个调用栈上的函数都改用“通过内存返回大结构体”的 ABI。关键在于错误会传染：只要某条代码路径上有一个大的错误，不论它多么罕见，都会使各处的代码变差。

正因如此，成熟的错误处理库都把错误藏在细指针后面。在 Rust 中，这种做法由 #link("https://github.com/rust-lang-deprecated/failure/blob/0.1.3/src/small_error.rs#L27-L31")[`failure`] 开创，并由 #link("https://github.com/dtolnay/anyhow/blob/3d65a7849c79b3faf9e731eda553cadcc98985a2/src/error.rs#L367-L374")[`anyhow`] 在整个生态系统中推广开来。但这需要全局分配器，同样不完全是零成本的。

== 选择

究竟该怎样返回结果？默认的选择是，把 `-> Result<T, E>` 当作普通的用户定义数据类型：小就放进寄存器，大就放进栈内存。如上所述，这并不理想，因为大而冷的错误会使小而热的值溢出到内存。

更聪明的做法是规定，`-> Result<T, E>` 的 ABI 与 `T` 完全相同，只是为 `E` 保留一个寄存器（这要求错误不超过寄存器大小）。在有状态标志的体系结构上，甚至可以用（例如）溢出标志来表明出现了错误。

最后还有一种选择：就 ABI 而言，`-> Result<T, E>` 与 `-> T` #emph[完全相同]，对错误不作任何照顾。#emph[返回]错误时，不跳转到返回地址，而是拿返回地址去查一张旁表，找出相应的错误恢复地址，跳转到#emph[那里]。这就是栈展开！

有一个大胆的论断：栈展开才是最优的做法！我不知道有什么好的、可重现的基准测试，但我觉得下面两个来源可信：

- #link("https://joeduffyblog.com/2015/12/19/safe-native-code/#error-model")
- #link("https://youtu.be/LorcxyJ9zr4?si=HESn1LfHek5Qlfi0")

与 async 一样，要把可见的编程模型与内部的实现细节分开！`Result<T, E>` 可以通过栈展开来实现，而异常也可以通过检查返回值来实现。

== 结论

错误的 ABI 多半应当是特殊的，所以编译器需要知道什么是错误。如果你的语言特别擅长支持灵活的用户定义类型和控制流，那么多半只需在后端作特殊处理，其他地方用普通的用户定义类型就好。如果你的语言抽象能力至多算中等，那么让错误在表层语义中也成为一等公民，多半是合理的。
