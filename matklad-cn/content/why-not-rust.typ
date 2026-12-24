#import "../common.typ": *

= 为什么不用 Rust？ <matklad-why-not-rust>

#note[原文：#link("https://matklad.github.io/2020/09/20/why-not-rust.html")[Why Not Rust?]，2020 年 9 月 20 日发布。]

我最近读了一篇批评 Rust 的文章，它虽然提出了一些很好的观点，我却读得并不愉快：它太容易反驳了。总的说来，我觉得没有哪篇批评 Rust 的文章是我可以推荐的。这很可惜：正视缺点很重要，而驳倒那些敷衍的、不了解情况的批评，可悲地会使人对真正好的论据产生免疫力。

所以，下面是我#emph[反对] Rust 的尝试：

/ 并非所有编程都是系统编程: Rust 是一门系统程序设计语言。它能精确控制数据布局和代码的运行时行为，带来最大的性能和灵活性。与其他系统程序设计语言不同，它还提供内存安全：有 bug 的程序会以良定义的方式终止，而不会释放出（可能危及安全的）未定义行为。

  然而，在许多（大多数）情形下，人们并不需要极致的性能，也不需要控制硬件资源。对于这些情形，Kotlin 或 Go 之类的现代托管语言速度不错，#link("https://qconlondon.com/london-2017/system/files/presentation-slides/highperformancemanagedlanguages.pdf")[达到性能所需的时间]令人羡慕，而且由于用垃圾回收器来管理动态内存，它们是内存安全的。

/ 复杂性: 程序员的时间很宝贵，如果选择 Rust，就要预期花一些时间来入门。Rust 社区投入了大量时间来制作高质量的教学资料，但 Rust 语言#emph[的确]很大。即使 Rust 的实现会给你带来价值，你也可能没有资源投入到培养这门语言的专长中。

  Rust 为更好的控制付出的代价，是选择的诅咒：

  ```rust
  struct Foo     { bar: Bar         }
  struct Foo<'a> { bar: &'a Bar     }
  struct Foo<'a> { bar: &'a mut Bar }
  struct Foo     { bar: Box<Bar>    }
  struct Foo     { bar: Rc<Bar>     }
  struct Foo     { bar: Arc<Bar>    }
  ```

  在 Kotlin 中，你写下 `class Foo(val bar: Bar)`，就接着去解决业务问题了。在 Rust 中，则需要作出选择，其中有些重要到有专门的语法。

  所有这些复杂性都有其理由：我们不知道怎样创造一门更简单的、内存安全的低层语言。但并不是每项任务都需要用低层语言来解决。

  另见 #link("https://www.youtube.com/watch?v=ltCgzYcpFUI")[Why C++ Sails When the Vasa Sank]。

/ 编译时间: 编译时间是一切的乘数。用运行较慢但编译较快的程序设计语言写的程序，运行起来可能#emph[更快]，因为程序员会有更多时间来优化！

  在#link("https://research.swtch.com/generic")[泛型的两难困境]中，Rust 有意选择了慢的编译器。这未必是世界末日（由此带来的运行时性能提升是真实的），但它确实意味着，在较大的项目中，你得竭尽全力才能争取到合理的构建时间。

  `rustc` 实现了很可能是生产级编译器中最先进的#link("https://rustc-dev-guide.rust-lang.org/queries/incremental-compilation.html")[增量编译]算法，但这感觉有点像在与语言的编译模型搏斗。

  与 C++ 不同，Rust 的构建并不是极易并行的；并行的程度受限于依赖图中关键路径的长度。如果你有 40 多个核心用来编译，这一点就会显现出来。

  Rust 也没有与 #link("https://en.cppreference.com/w/cpp/language/pimpl")[pimpl] 惯用法对应的东西，这意味着更改一个 crate 之后，需要重新编译（而不仅仅是重新链接）它的所有反向依赖。

/ 成熟度: Rust 才五岁，肯定是一门年轻的语言。尽管它的前途看起来光明，但我更愿意把钱押在“C 十年后还会在”上，而不是“Rust 十年后还会在”上（见#link("https://en.wikipedia.org/wiki/Lindy_effect")[林迪效应]）。如果你编写的软件要使用几十年，就应当认真考虑选择新技术所带来的风险。（但请记住，在 90 年代，为银行软件选择 Java 而不是 Cobol，事后证明是正确的选择。）

  Rust 只有一个完整的实现，即 #link("https://github.com/rust-lang/rust/")[`rustc`] 编译器。最先进的另一种实现 #link("https://github.com/thepowersgang/mrustc")[`mrustc`] 有意省略了许多静态安全检查。`rustc` 目前只支持一个可用于生产的后端，即 LLVM。因此，它对 CPU 体系结构的支持范围比 C 窄，C 有 GCC 的实现，还有许多厂商专用的专有编译器。

  最后，Rust 没有官方的规格说明。#link("https://doc.rust-lang.org/reference/")[参考手册]仍在编写之中，尚未记载所有细微的实现细节。

/ 替代方案: 在系统编程领域，除了 Rust 还有其他语言，特别是 C、C++ 和 Ada。

  现代 C++ 提供了提高安全性的#link("https://www.viva64.com/en/pvs-studio/")[工具]和#link("https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines")[指南]。甚至还有一个类似 Rust 的#link("https://github.com/isocpp/CppCoreGuidelines/blob/master/docs/Lifetime.pdf")[生命周期]机制的提案！与 Rust 不同，使用这些工具并不能#emph[保证]没有内存安全问题。现代 C++ #emph[更]安全，而 Rust #emph[是]安全的。不过，如果你已经维护着大量 C++ 代码，不妨看看遵循最佳实践并使用 #link("https://clang.llvm.org/docs/UndefinedBehaviorSanitizer.html")[sanitizer]，是否有助于解决安全问题。这很难，但显然比用另一门语言重写容易！

  如果你使用 C，可以用形式化方法来#link("https://sel4.systems/Info/FAQ/proof.pml")[证明]没有未定义行为，或者干脆#link("https://sqlite.org/testing.html")[穷尽地测试]一切。

  如果不使用动态内存（从不调用 `free`），Ada 就是内存安全的。

  Rust 是成本与安全曲线上一个有意思的点，但远不是唯一的点！

  #strong[更新（2025-10-25）：]一个来自工作中的例子：TigerBeetle #link("https://tigerbeetle.com/blog/2025-10-25-synadia-and-tigerbeetle-pledge-512k-to-the-zig-software-foundation/")[使用 Zig]，因为在单线程、静态分配的代码库中，安全性的权衡是不同的！

/ 工具: Rust 的工具有好有坏。基本的工具，即编译器和构建系统（#link("https://doc.rust-lang.org/cargo/index.html")[cargo]），常常被誉为同类最佳。

  但是，例如，一些与运行时有关的工具（最突出的是堆剖析）干脆就不存在：如果没有运行时，就很难反映程序的运行时情况！此外，IDE 支持虽然不错，但远远达不到 Java 那种程度的可靠。今天，在 Rust 中还不可能对数百万行的程序作自动化的复杂重构。

/ 集成: 不管 Rust 承诺了什么，现实就是，今天的系统编程世界说的是 C 语言，居住着 C 和 C++。Rust 有意不去模仿这些语言：它不使用 C++ 风格的类，也不使用 C ABI。

  这意味着，两个世界之间的集成需要显式的桥梁。它们并不是无缝的：它们是 `unsafe` 的，不总是完全零成本的，而且需要在两种语言之间保持同步。虽然#link("http://adventures.michaelfbryan.com/posts/how-to-riir/")[逐块集成]的总体承诺是成立的，#link("https://github.com/dtolnay/cxx")[工具]也在迎头赶上，但一路上会有偶然的复杂性。

  有一个具体的陷阱是，Cargo 那种固执己见的世界观（对纯 Rust 项目来说#emph[的确]是福音）可能使它更难与更大的构建系统集成。

/ 性能: “使用 LLVM”并不是解决所有性能问题的万能办法。虽然我不知道有什么大规模比较 C++ 与 Rust 性能的基准测试，但不难列出一些情形，其中 Rust 相对于 C++ 损失了一些性能。

  最大的一项，很可能是 Rust 的移动语义基于值（在机器代码层面是 `memcpy`）。相反，C++ 的语义使用可以从中窃取数据的特殊引用（在机器代码层面是指针）。理论上，编译器应当能看穿一连串的复制；实践中却往往做不到：#link("https://github.com/rust-lang/rust/issues/57077")[\#57077]。一个相关的问题是没有 placement new：Rust 有时需要把字节复制到栈上或从栈上复制出来，而 C++ 可以就地构造。

  有点好笑的是，Rust 的默认 ABI（为了尽可能高效，它是不稳定的）有时比 C 的还差：#link("https://github.com/rust-lang/rust/issues/26494#issuecomment-619506345")[\#26494]。

  最后，虽然理论上 Rust 代码由于有丰富得多的别名信息，应当更高效，但启用与别名有关的优化，会触发 LLVM 的 bug 和错误编译：#link("https://github.com/rust-lang/rust/issues/54878")[\#54878]。

  不过，重申一遍，这些都是精心挑选的例子，有时形势会倒向另一边。例如，`std::unique_ptr` #link("https://www.youtube.com/watch?v=rHIkrotSwcc&feature=youtu.be&t=1261")[有一个性能问题]，而 Rust 的 `Box` 没有。

  一个可能更大的问题是，Rust 的泛型在定义时检查，表达能力不如 C++。所以，某些追求高性能的 C++ #link("http://eigen.tuxfamily.org/index.php?title=Expression_templates")[模板技巧]无法在 Rust 中用优美的语法表达。

/ Unsafe 的含义: 对 Rust 来说，也许有一个想法比所有权和借用更核心，那就是 `unsafe` 边界。也就是说，把所有危险的操作都划到 `unsafe` 块和函数之后，并坚持为它们提供安全的高层接口，就可能创造出一个系统，它既是

  + 可靠的（非 `unsafe` 代码不会引起未定义行为），
  + 又是模块化的（可以单独检查不同的 `unsafe` 块）。

  很明显，这个承诺在实践中兑现了：#link("https://github.com/rust-fuzz/trophy-case")[对 Rust 代码作模糊测试]，挖出来的是 panic，而不是缓冲区溢出。

  但理论上的前景就没有这么美好了。

  #emph[第一]，Rust 的内存模型没有定义，所以不可能形式化地检查给定的 unsafe 块是否有效。有一份非正式的定义，说明“rustc 所依赖的或可能依赖的东西”，还有一个正在开发的#link("https://github.com/rust-lang/miri")[运行时验证器]，但实际的模型还在变动之中。所以，可能某处有一段 `unsafe` 代码，今天在实践中能正常工作，明天却可能宣布为无效，到了明年又因新的编译器优化而出错。

  #emph[第二]，还有人观察到，`unsafe` 块其实并不是模块化的。足够强大的 `unsafe` 块实际上可以扩展语言。两个这样的扩展单独使用时可能没有问题，同时使用时却会导致未定义行为：#link("https://smallcultfollowing.com/babysteps/blog/2016/10/02/observational-equivalence-and-unsafe-code/")[Observational equivalence and unsafe code]。

  最后，还有#link("https://github.com/rust-lang/rust/issues?q=is%3Aopen+label%3AI-unsound+sort%3Aupdated-desc")[编译器中的 bug]，明明白白。

#divider

下面是我有意没有列入清单的一些事：

- 经济方面（“更难雇到 Rust 程序员”）：我觉得“成熟度”一节已经抓住了它的本质中不能归结为先有鸡还是先有蛋的那部分。
- 依赖（“标准库太小 / 什么东西都有太多依赖”）：考虑到 Cargo 和语言的相关部分有多好，我个人不认为这是问题。
- 动态链接（“Rust 应当有稳定的 ABI”）：我不认为这是有力的论据。单态化与动态链接在根本上相当不相容，而且如果真的需要，还有 C ABI。我确实认为这方面的状况可以改进，#link("https://internals.rust-lang.org/t/a-stable-modular-abi-for-rust/12347/10?u=matklad")[但我不认为改进需要是 Rust 专有的]。

讨论见 #link("https://www.reddit.com/r/rust/comments/iwij5i/blog_post_why_not_rust/")[/r/rust]。
