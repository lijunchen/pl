#import "../common.typ": *

#heading(level: 1, numbering: none)[译者说明]

Alex Kladov（网名 matklad）是 IntelliJ Rust 和 rust-analyzer 的最初作者，现在参与 TigerBeetle 数据库的开发。从 2017 年起，matklad 在个人网站 #link("https://matklad.github.io/")[matklad.github.io] 上写博客，话题从 Rust 与 Zig、编译器与 IDE，到性能、并发、测试和日常的工程方法，篇幅大多不长，往往从一段具体的代码或一次亲身经历讲起。

本文集收入截至 2026 年 10 月 29 日的全部二百零七篇文章，按发布的先后排列，并译出网站上的“关于”“链接”两页，以及没有从别处链接到的“编程风格”一页；个人简历和自动汇集他人文章的 blogroll 没有收入。篇首注明原文的标题、网址和发布日期。文中指向本站其他文章的链接都改指译文，外部文章的标题保留英文。代码照录原文，只翻译其中的注释；命令的输出和界面文字也保持原样。标有“译注”的脚注由译者所加。原文中的视频在 PDF 中以链接代替。

下面把全部文章按主题分为十三组，各附一句说明。组内仍按发布的先后排列。

== 性能

- #link(<matklad-min-of-three>)[《三个数的最小值》]：调换两次取最小值的次序，让动态规划的内层循环快 1.5 倍，并用 CPU 级并行与推测执行解释原因；
- #link(<matklad-min-of-three-part-2>)[《三个数的最小值（二）》]：沿对角线填表并设法消除边界检查，让 LLVM 向量化动态规划，用安全的 Rust 从近 300 毫秒降到 50 毫秒；
- #link(<matklad-fast-thread-locals-in-rust>)[《Rust 中快速的线程局部变量》]：惰性初始化检查使 Rust 的线程局部变量比 C 慢一倍；借助 C 代码与跨语言 LTO 追平差距；
- #link(<matklad-a-better-profiler>)[《更好的 Rust 剖析器》]：设想中的 Rust 剖析器：在代码里加一行就能得到报告、火焰图与热点统计；
- #link(<matklad-inline-in-rust>)[《Rust 中的 Inline》]：内联展开为何重要、怎样与单独编译冲突，以及在应用和库中使用 inline 属性的经验法则；
- #link(<matklad-its-not-always-icache>)[《并不总是指令缓存的问题》]：用 perf、cachegrind 与 cargo-asm 追查内联展开为何变慢：元凶是多出来的 cmp 指令和寄存器压力，而不是指令缓存；
- #link(<matklad-can-you-trust-a-compiler-to-optimize-your-code>)[《能信任编译器来优化你的代码吗？》]：编译器以函数为单位、只善于推理局部变量：据此写出必定能优化的代码，并一步步使公共前缀函数得以自动向量化；
- #link(<matklad-what-is-io-uring>)[《什么是 io\_uring？》]：用两三段话说明 io\_uring：成批的、异步的 Linux 系统调用接口，以及何时该用、何时不该用；
- #link(<matklad-performance-profile-visualization-challenge>)[《性能剖析可视化挑战》]：一项挑战：找出能在几分钟内可靠地指出单行性能瓶颈的剖析工具；
- #link(<matklad-profiling-challenge-results>)[《剖析挑战的结果》]：剖析挑战的结果：罪魁祸首是一处笔误，而多数工具仍会把人引向错误的函数；
- #link(<matklad-do-not-optimize-away>)[《不要优化掉》]：作基准测试时不必用“黑箱”函数阻止优化：让输入参数可在运行时覆盖，并打印结果的散列值即可；
- #link(<matklad-benchmark-milliseconds>)[《以毫秒计的基准测试》]：微基准测试的经验法则：调整输入大小，使一次运行约需 300 毫秒，及其四条理由。

== 并发与异步

- #link(<matklad-exceptions-in-structured-concurrency>)[《异常与结构化并发》]：一个线程 panic 后，结构化并发应当立即传播还是等待其他线程结束：原生线程上一个尚无好答案的 API 设计难题；
- #link(<matklad-join-your-threads>)[《请 join 你的线程》]：线程应当默认 join 而不是分离；怎样借 drop 自动 join，又怎样安排声明次序以避免死锁；
- #link(<matklad-spinlocks-considered-harmful>)[《自旋锁有害》]：自旋锁在线程遭到抢占时会引发优先级反转；用 getrandom 的例子实际触发它，并给出替代方案；
- #link(<matklad-mutexes-are-faster-than-spinlocks>)[《互斥锁比自旋锁快》]：基准测试表明，即使临界区很短，现代互斥锁在争用下也远胜自旋锁，无争用时则不相上下；
- #link(<matklad-notes-on-lock-poisoning>)[《关于锁中毒的笔记》]：答复 Rust 的锁中毒调查：panic 应当默认传播；以及 rust-analyzer 中一个与栈展开安全性有关的怪 bug；
- #link(<matklad-goroutines-are-not-significantly-smaller-than-threads>)[《Goroutine 并不比线程小多少》]：实测一万个线程与一万个 goroutine：线程的内存只有后者的三倍左右，常见的说法并不成立；
- #link(<matklad-async-benchmarks-index>)[《异步基准测试索引》]：持续收集比较线程、有栈协程与无栈协程性能的基准测试，并附简短评语；
- #link(<matklad-concurrent-expression-problem>)[《并发的表达式问题》]：并发活动用直线式代码写则难以维护不变式，用显式状态机写则看不清活动本身：一个类似表达式问题的两难；
- #link(<matklad-unix-structured-concurrency>)[《UNIX 结构化并发》]：要使父进程退出时子进程也停止，可让子进程以“stdin 已关闭”为退出条件；
- #link(<matklad-watermelon-operator>)[《西瓜运算符》]：重新审视“多任务”与“任务内”并发之分：关键在 future 的及早与惰性，并提出缺失的 concurrently 运算符；
- #link(<matklad-scalar-select-aniti-pattern>)[《“标量 select”反模式》]：事件循环不应当一次只取一个事件，而应当一次取出所有已就绪的事件，以便作优先级、背压、消除与合并；
- #link(<matklad-on-async-mutexes>)[《谈异步互斥锁》]：单线程并发是否需要显式的互斥锁：async/await 的 CSP 风格与 TigerBeetle 的状态机风格答案不同；
- #link(<matklad-cancelation-terminology>)[《取消的术语》]：区分三件事：同步取消是控制流，异步取消是双方之间的通信协议，优雅关闭是应用层的设计模式。

== Rust

- #link(<matklad-stopping-a-rust-worker>)[《停止 Rust 工作线程》]：在 Rust 中取消一件事，最干净的办法就是 drop 它：丢弃 Sender 即可让工作线程停下；
- #link(<matklad-encapsulating-lifetime-of-the-field>)[《封装字段的生命周期》]：结构体字段的生命周期会泄漏到外层类型的接口上；用 trait 对象可以勉强把它藏起来；
- #link(<matklad-typed-key-pattern>)[《有类型的键》]：把类型附着在字符串键上，从弱类型的映射中类型安全地取值；
- #link(<matklad-newtype-index-pattern>)[《newtype 索引模式》]：用 newtype 包装整数索引来管理有环的数据结构，并借此讲解 Rust 的相干性规则；
- #link(<matklad-rust-course-retrospective>)[《Rust 课程回顾》]：一门 Rust 课程的教学总结：模块系统最难教，Send 与 Sync 没讲清楚；
- #link(<matklad-unsafe-as-a-type-system>)[《把 unsafe 看作人工辅助的类型系统》]：逐块检查 unsafe 与逐个表达式检查类型相似，都由局部检查得到全局保证，只不过前者由人来作；
- #link(<matklad-why-rust-is-loved>)[《为什么 Rust 是最受喜爱的程序设计语言？》]：不谈大道理，只列举 Rust 在命名、语法、枚举、crate 与标准库等小细节上的讨喜之处；
- #link(<matklad-fast-simple-rust-interner>)[《快速而简单的 Rust 驻留器》]：把所有驻留字符串追加到永不搬移的大缓冲区中，用不到六十行 Rust 写出几乎不作额外分配的驻留器；
- #link(<matklad-two-beautiful-programs>)[《两个美丽的 Rust 程序》]：用两个小程序向 C++ 老手展示 Rust：一个因悬空引用而编译不过，一个大胆却由编译器保证安全；
- #link(<matklad-who-builds-the-builder>)[《谁来构建构建器？》]：建议给 Foo 加一个 builder 方法，使 FooBuilder 更容易发现，也省去一次导入；
- #link(<matklad-rust-in-2021>)[《2021 年的 Rust》]：对 2021 年路线图征文的回应：资助全职小团队，并把 rustc 的构建简化为普通的 cargo test；
- #link(<matklad-why-not-rust>)[《为什么不用 Rust？》]：认真地反驳 Rust：复杂性、编译时间、成熟度、工具、集成、性能以及 unsafe 的含义；
- #link(<matklad-study-of-std-io-error>)[《std::io::Error 研究》]：剖析标准库的 io::Error：怎样既封装内部表示，又能按类别处理错误、取回底层错误码、包装任意错误；
- #link(<matklad-for-the-love-of-macros>)[《为了对宏的爱》]：逐一考察宏在 Rust 中的用途，寻找不牺牲“对源代码作推理”这一性质的替代方案，如源代码生成器；
- #link(<matklad-large-rust-workspaces>)[《大型 Rust 工作空间》]：一万到一百万行的 Rust 项目宜用扁平布局：虚拟清单加 crates/ 目录，外加若干小建议；
- #link(<matklad-fast-rust-builds>)[《快速的 Rust 构建》]：使大型 Rust 项目构建得快的全套经验：CI 与缓存、精简依赖、crate 图、过程宏与单态化；
- #link(<matklad-rust100k>)[《十万行 Rust》]：六篇关于维护中等规模 Rust 项目的文章的目录；
- #link(<matklad-notes-on-module-system>)[《关于模块系统的笔记》]：为类 Rust 语言设想更好的模块系统：精确的 pub 与 pub\*，由目录结构直接决定模块树，去掉 mod 声明；
- #link(<matklad-self-modifying-code>)[《自修改代码》]：不用宏也能保持枚举与 match 同步：写一个测试，读取自身源文件、生成代码并就地改写；
- #link(<matklad-builder-lite>)[《轻量构建器》]：不另设构建器类型，直接在对象自身上提供 with\_ 方法：构建器模式的轻量、可渐进引入的变体；
- #link(<matklad-caches-in-rust>)[《Rust 中的缓存》]：缓存不应迫使读取方法要求 &mut self；用 OnceCell、FrozenMap 或 Rc 加内部可变性得到合适的签名；
- #link(<matklad-notes-on-gats>)[《关于 GAT 的笔记》]：对泛型关联类型之争的一点个人感想：写应用程序时几乎从未真正需要过它；
- #link(<matklad-hard-mode-rust>)[《困难模式的 Rust》]：不作动态内存分配，所有内存由外部注入：用 no\_std 库实现玩具光线追踪器的个案研究；
- #link(<matklad-if-a-tree-falls-in-a-forest-does-it-overflow-the-stack>)[《如果林中有一棵树倒下，它会使栈溢出吗？》]：递归的 drop 会使深树栈溢出；用旋转代替显式的栈，可以不分配内存而迭代地销毁树；
- #link(<matklad-on-random-numbers>)[《关于随机数》]：把“随机数”拆成几个部分：密码学所用的真随机、伪随机数生成器、分布算法与全局状态，并与 Rust 生态对应；
- #link(<matklad-rusts-ugly-syntax>)[《Rust 丑陋的语法》]：人们抱怨的 Rust 语法，多半其实是语义：保留语法而逐步简化语义，一个丑陋的函数就会变得很漂亮；
- #link(<matklad-rust-is-a-scalable-language>)[《Rust 是可伸缩的语言》]：Rust 在纵向（各层软件都能写）与横向（多人多团队各自独立开发）两方面都可伸缩，crate 与 Cargo 功不可没；
- #link(<matklad-nsfw>)[《非 Send 的 future 何时到来？》]：Send 与 Sync 为何使 async Rust 不得不处处线程安全，以及怎样让工作窃取的执行器接受非 Send 的 future；
- #link(<matklad-std-io>)[《STD 不一定要抽象操作系统 IO》]：什么该进标准库：基数是关键；对操作系统 IO 的跨平台抽象未必非由标准库提供不可；
- #link(<matklad-ousterhouts-dichotomy>)[《谈奥斯特豪特二分法》]：从高层往下做不出通用语言，因为对象模型锁定了性能；Rust 却无意中从底层闯了进来。

== Zig

- #link(<matklad-zig-and-rust>)[《Zig 与 Rust》]：写了七年多 Rust 之后转而全职写 Zig：Rust 重在组件之间可靠的组合，Zig 重在追求完美，并附对 Zig 的愿望清单；
- #link(<matklad-data-oriented-parallel-value-interner>)[《面向数据的并行值驻留器》]：设计一个可供多线程并发使用的值驻留器：分段列表、数组的结构体、分片散列表与批量分配下标；
- #link(<matklad-the-worst-zig-version-manager>)[《最糟糕的 Zig 版本管理器》]：用一个既是 bash 又是 PowerShell 的脚本，把正确版本的 Zig 下载到仓库内，不依赖任何全局状态；
- #link(<matklad-three-different-cuts>)[《三种不同的 cut》]：同一个字符串切分函数 cut，在 Rust、Go 与 Zig 中的签名与用法各顺应其语言的纹理；
- #link(<matklad-types-and-zig>)[《类型与 Zig 程序设计语言》]：Zig 类型系统中不那么显然的几点：类型没有名字却是名义的，没有合一，以及函数签名必须写明；
- #link(<matklad-defer-patterns>)[《Zig 的 defer 模式》]：defer 除释放资源之外的用法：断言后置条件、静态保证不再出错、记录错误日志与后自增；
- #link(<matklad-comptime-zig-orm>)[《用 comptime 写 Zig ORM》]：用不到 300 行 Zig 写一个编译时确定模式的内存关系数据库，讲解 comptime 反射以及表、索引与归并连接；
- #link(<matklad-things-zig-comptime-wont-do>)[《Zig 的 comptime 不做的事》]：Zig comptime 有意不做的事：不泄漏宿主机，没有 eval，没有 DSL，没有运行时类型信息，不能新增 API，没有 IO；
- #link(<matklad-fun-zig-program>)[《有趣的 Zig 程序》]：三行 Zig 函数体现的三件趣事：类型位置可写任意表达式，类型可依赖前面的 comptime 参数，签名必须显式；
- #link(<matklad-partially-matching-zig-enums>)[《对 Zig 枚举作部分匹配》]：用 inline 分支与 comptime unreachable，让编译器检查枚举的部分匹配，不再依赖运行时 panic；
- #link(<matklad-zigs-lovely-syntax>)[《Zig 可爱的语法》]：逐项品评 Zig 的语法：字面量、原始字符串、前缀类型、一切都是表达式、结果位置语义与内建函数；
- #link(<matklad-reserve-first>)[《先预留》]：先预留全部内存，再在不会出错的路径上修改数据结构，由此避免分配失败时的异常安全问题；
- #link(<matklad-retry-loop-retry>)[《重试“重试循环”》]：换个角度写重试循环：在操作出错时循环，把重试次数当作提前退出的附加条件；
- #link(<matklad-error-codes-for-control-flow>)[《用于控制流的错误码》]：把错误的报告与处理分开：Zig 的错误集是强类型的错误码，供分支使用，诊断信息则另走一路；
- #link(<matklad-zig-newtype-index-pattern>)[《Zig 中的 newtype 下标模式》]：为何宁用下标而不用指针，以及怎样用 Zig 的非穷尽枚举给下标加上类型；
- #link(<matklad-diagnostics-factory>)[《诊断信息工厂》]：报告错误时，不设计错误类型，而提供一组构造错误的函数，使产生方与消费方解耦；
- #link(<matklad-zig-error-context>)[《最小可行的 Zig 错误上下文》]：用 errdefer 按块记录 key=value 形式的错误上下文，在诊断接收器与单纯的 try 之间取得折中；
- #link(<matklad-steering-zig-fmt>)[《引导 zig fmt》]：用尾随逗号、首个换行的位置与 ++ 来引导 zig fmt 的排版，而不是让格式化工具去猜；
- #link(<matklad-neat-io-threaded>)[《Zig 的 Io.Threaded 很巧妙》]：Zig 的 Io.Threaded 使用普通线程和阻塞的系统调用，却以“标志加信号”的协议支持可靠的取消。

== 编译器与语法分析

- #link(<matklad-modern-parser-generator>)[《现代的语法分析器生成器》]：从使用体验、API 和分析技术三方面，描绘一个面向 IDE 的理想的语法分析器生成器；
- #link(<matklad-simple-but-powerful-pratt-parsing>)[《简单而强大的 Pratt 语法分析》]：以“结合力”的观点，从四十行的最小核心出发，逐步写出支持前缀、后缀、括号、下标与三元运算符的 Pratt 语法分析器；
- #link(<matklad-from-pratt-to-dijkstra>)[《从 Pratt 到 Dijkstra》]：把 Pratt 语法分析器一步步机械地重构成调度场算法，说明两者只差在用递归还是用显式的栈；
- #link(<matklad-almost-rules>)[《差一点就是规则》]：命名空间、模式与表达式、词法与语法分析：Rust 中几条随时间推移而遭到侵蚀的内部边界；
- #link(<matklad-next-rust-compiler>)[《下一个 Rust 编译器》]：对下一代 Rust 编译器的设想：合并编译与链接、crate 内并行、稳定的语义 API、封闭而确定的编译、惰性并能从错误中恢复；
- #link(<matklad-ub-might-be-the-wrong-term-for-newer-languages>)[《UB 对较新的语言来说可能是错误的术语》]：C 标准中的“未定义行为”允许实现来定义，Rust、Zig 中的则永远是错误；后者宜改用别的名称；
- #link(<matklad-reasonable-bootstrap>)[《合理的自举》]：自举编译器的更好办法：种子由当前版本的源代码和编译成 WebAssembly 的编译器组成，不必沿版本链逐个编译；
- #link(<matklad-implicits-for-mvs>)[《面向值的编程需要隐式参数吗？》]：可变值语义用下标代替引用，使基于类型的泛型失灵；也许应改为显式传递字典加隐式值参数推断；
- #link(<matklad-resilient-ll-parsing-tutorial>)[《有韧性的 LL 语法分析教程》]：从零写一个适合 IDE 的手写递归下降 + Pratt 语法分析器：同构的语法树、事件流，以及用 first / follow 集在出错时跳过或跳出；
- #link(<matklad-on-modularity-of-lexical-analysis>)[《词法分析的模块化》]：以逐行即可作词法分析的 Zig 为例，看并行、增量与容错三种性质怎样都归结为模块化；
- #link(<matklad-typescript-is-surprisingly-ok-for-compilers>)[《TypeScript 用来写编译器出人意料地还不错》]：用 Deno 上的 TypeScript 写一个小小的类型检查器：带标签的联合、泛型遍历与类型安全的脱糖都相当顺手；
- #link(<matklad-regular-recursive-restricted>)[《正则、递归、受限》]：为中缀表达式寻找既声明式又无歧义的文法形式：在树文法之上附加描述禁止子树的正则限制；
- #link(<matklad-error-abi>)[《错误的 ABI》]：用代数数据类型表示错误并非零成本：错误结果的 ABI 应当特殊处理，甚至可以用栈展开实现；
- #link(<matklad-static-allocation-compilers>)[《编译器的静态分配》]：设想把 TigerBeetle 的“静态分配”用于编译器：O(N) 的输出另行存放，处理过程只用 O(1) 内存；
- #link(<matklad-parsing-advances>)[《断言语法分析在推进》]：手写语法分析器时，用断言表明每次循环或递归都推进了词法单元，从而立即发现无限循环；
- #link(<matklad-against-query-based-compilers>)[《反对基于查询的编译器》]：基于查询的增量编译受源语言依赖结构的限制；能用更直接的办法切分任务时，就应当推迟使用查询。

== IDE 与语言服务器

- #link(<matklad-yde>)[《为什么用 IDE？》]：IDE 的本质是对代码的语义理解而不是“集成”；它在实践中带来什么，又为何只在部分语言中占主导；
- #link(<matklad-why-lsp>)[《为什么要有 LSP？》]：反驳“M × N 变 M + N”的通行解释：LSP 的真正功绩是打破了语言与编辑器双边市场的坏均衡；
- #link(<matklad-how-a-zig-ide-could-work>)[《Zig 的 IDE 可以怎样工作》]：comptime 使 Zig 的 IDE 支持很难；比较全量编译、按需编译与对不透明值作抽象解释几条路；
- #link(<matklad-an-engine-for-an-editor>)[《编辑器的引擎》]：编辑器也需要“引擎”：Emacs 以带属性的文本和缓冲区作细腰，既有表达力又保持了可组合性；
- #link(<matklad-zig-language-server-and-cancellation>)[《Zig 语言服务器与取消》]：语言服务器在用户继续输入时怎样处理进行中的计算；并为 Zig 设想 ready / working / pending 三份状态的宽松一致性；
- #link(<matklad-lsp-could-have-been-better>)[《LSP 本可以更好》]：从架构上评点 LSP：以呈现为中心是天才之举，而分帧、坐标、因果关系与状态同步本可以做得更好；
- #link(<matklad-missing-ide-feature>)[《一项缺失的 IDE 功能》]：呼吁各编辑器支持“默认折叠函数体”：易于实现，却能让人一眼看到最重要的函数签名；
- #link(<matklad-majjit-lsp>)[《Majjit LSP》]：设想把 jj 的 Magit 式界面做成磁盘上的文本文件加语言服务器，一次实现就能用于所有编辑器；
- #link(<matklad-readonly-characters>)[《只读字符非常重要》]：Emacs 文本缓冲区的只读字符，是支持 Magit 式交互应用的关键能力，却少有编辑器具备；
- #link(<matklad-jj-lsp-followup>)[《再谈 JJ LSP》]：LSP 3.18 将支持虚拟文档，使“以语言服务器实现 Magit”的设想不再那么取巧；
- #link(<matklad-rust-glancer>)[《Rust Glancer》]：由低内存的 Rust Glancer 谈起：IDE 应当对绝大多数只读的依赖使用紧凑的磁盘表示，只对正在编辑的代码作增量分析。

== 测试

- #link(<matklad-a-trick-for-test-maintenance>)[《维护测试的一个技巧》]：用覆盖标记把测试与它所检验的代码行对应起来，防止反面测试因无关的原因通过；
- #link(<matklad-delete-cargo-integration-tests>)[《删除 Cargo 集成测试》]：每个集成测试文件都单独链接成一个二进制文件，因此大项目应当只留一个集成测试 crate；
- #link(<matklad-how-to-test>)[《怎样测试》]：作者的测试方法总纲：测试功能而不是代码，用 check 函数和数据驱动，隔离 IO，保持测试快速；
- #link(<matklad-generate-all-the-things>)[《生成一切》]：把随机数生成器换成能枚举所有有限序列的 Gen，不用递归就能穷举数组、排列、子集等任意组合对象；
- #link(<matklad-unit-and-integration-tests>)[《单元测试与集成测试》]：“单元还是集成”是糊涂的二分法；改用纯度（IO 多少）与广度（涉及多少代码）两个维度来看测试，并着力优化纯度；
- #link(<matklad-properly-testing-concurrent-data-structures>)[《正确地测试并发数据结构》]：自己造一个小小的 loom：用可暂停的受控线程，把并发交错交给基于性质的测试来驱动、重现、最小化乃至穷举；
- #link(<matklad-underusing-snapshot-testing>)[《快照测试用得还不够》]：即使需求不会改变，快照测试也能缩短反馈回路，相当于可重复的 REPL；
- #link(<matklad-test-case-minimization>)[《256 行以内：测试用例最小化》]：用 256 行 Zig 写一个基于性质的测试库：以有限的随机数生成器控制输入规模，从而免费得到用例最小化；
- #link(<matklad-catch-flakes-on-main>)[《在主分支上捕捉时好时坏的测试》]：使用合并队列时，仍在主分支上重复运行全部测试：那里的每次失败按定义都是时好时坏的测试；
- #link(<matklad-finding-bugs>)[《寻找 bug》]：以 Rust regex crate 的一个真实 bug 为例，一步步写出与参照实现作对照的小型模糊测试器。

== 分布式系统

- #link(<matklad-notes-on-paxos>)[《Paxos 笔记》]：从非确定性状态机和共识的定义出发，经多数投票、法定集合投票、分轮投票，一步步推导出 Paxos；
- #link(<matklad-from-paxos-to-bft>)[《从 Paxos 到 BFT》]：从 Paxos 出发逐步打补丁，得到能容忍恶意节点的拜占庭容错共识算法，并给出完整的规格说明；
- #link(<matklad-consensus-board-game>)[《共识棋盘游戏》]：用一系列棋盘插图说明共识算法的数学核心：同时进行无数轮投票，并要求任意两列的多数意见一致。

== 语言与理论

- #link(<matklad-another-generic-dilemma>)[《又一个泛型的两难困境》]：任何语言迟早都会有参数多态，而参数多态又会打开复杂性的闸门；没有约束量化的多态语言是否实用？；
- #link(<matklad-why-sat-is-hard>)[《为什么 SAT 很难》]：SAT 为什么是 NP 完全的：它的公式足以编码图灵机的 N 步，因而能替代任何暴力搜索的循环体；
- #link(<matklad-primitive-recursive-functions>)[《写给在职程序员的原始递归函数》]：从有限状态机、图灵机讲到原始递归函数：非图灵完全并不保证很快终止，配置语言真正需要的是别的性质；
- #link(<matklad-memory-safety-is>)[《内存安全是……》]：内存安全是实现的性质，而不是语言或机器的性质；由此批评几种流行定义，并借反向模拟给出一个定义；
- #link(<matklad-memory-safety-hardest-problem>)[《内存安全最难的问题》]：内存安全的核心反例与堆和析构函数无关：指向带标签联合内部的指针，在变体改变之后造成类型混淆。

== 软件工程

- #link(<matklad-perils-of-constructors>)[《构造函数的危险》]：构造函数会暴露未初始化的对象、签名又受限；Rust 用记录字面量加工厂函数，避开了这些陷阱；
- #link(<matklad-concrete-abstraction>)[《代码的坏味道：具体的抽象》]：如果一个抽象的每次使用都是具体的，它多半不必存在；以 rust-analyzer 的类型转换代码为例；
- #link(<matklad-csdi>)[《调用处依赖注入》]：不在构造时而在每次调用时传入依赖：惰性字段、间接散列表、Zig 分配器、胖指针与配置参数的共同模式；
- #link(<matklad-two-kinds-of-code-review>)[《两种代码评审》]：代码评审有两个目标：好的代码与好的程序员；开源项目不妨快速合并、事后重构，以培养贡献者为重；
- #link(<matklad-architecture-md>)[《ARCHITECTURE.md》]：建议一万到二十万行的开源项目附上简短的 ARCHITECTURE 文档：鸟瞰、代码地图、不变式与边界；
- #link(<matklad-design-pattern-dumping-ground>)[《设计模式：杂物间》]：分类体系中应当明确留一个“未分类”的位置，这样其余部分的组织反而更清晰；
- #link(<matklad-shell-injection>)[《; echo "Shell 注入"》]：shell 注入的来龙去脉：为什么 exec("字符串") 式的 API 危险，库、平台与语言的设计者该怎样避免；
- #link(<matklad-binary-privacy>)[《二元私有性》]：经验法则：一个类型的字段要么全部公开（数据），要么全部私有（抽象数据类型）；
- #link(<matklad-why-linux-troubleshooting-advice-sucks>)[《为什么 Linux 的排错建议很糟糕》]：排错文档的通病：只给修正办法，不教怎样确诊；先讲怎样诊断，再讲怎样修正；
- #link(<matklad-raytracer-construction-kit>)[《光线追踪器组装套件》]：学习新语言的绝佳练习：只给线索、不给代码，带你从在终端上打印一个圆走到带 BVH 的光线追踪器；
- #link(<matklad-three-state-stability>)[《三态稳定性》]：API 不只有稳定与不稳定两态：中间还有“可用于生产，但仍会有少量不兼容改动”的第三态；
- #link(<matklad-github-merge-queue>)[《GitHub 合并队列》]：对 GitHub 合并队列的几条不满：复杂、只能在网页上配置、检查什么不清楚、要付出双倍延迟、不能委托；
- #link(<matklad-fantastic-learning-resources>)[《极好的学习资源》]：学习编程、操作系统、算法、编译器与软件架构的精选资源，外加关于自学、语言与算法的若干建议；
- #link(<matklad-role-of-algorithms>)[《算法的作用》]：学算法并非因为工作中天天用到，而是为了练就写无 bug 小程序、思考不变式的本领；附各算法与实际系统的联系；
- #link(<matklad-comparative-analysis>)[《比较分析》]：减少比较运算符带来的脑力负担：偏好 \< 和 \<=，按数轴的直觉书写，并以肯定的形式陈述不变式；
- #link(<matklad-what-is-an-invariant>)[《什么是不变式？》]：以二分查找为例说明小规模编程中的不变式，并列举 Cargo、rust-analyzer 与 TigerBeetle 中系统层面的不变式；
- #link(<matklad-obligations>)[《除非另有明确说明，有用户的开源软件负有道德义务》]：有意邀请用户的开源维护者对用户负有很小但大于零的道德义务：可以什么都不做，但不能说谎或敌对；
- #link(<matklad-unified-vs-split-diff>)[《合并式 diff 与分栏式 diff》]：对大型改动，合并式与分栏式 diff 都不理想；更好的是左边看当前代码，右边看相应部分的 diff；
- #link(<matklad-push-ifs-up-and-fors-down>)[《if 往上推，for 往下推》]：两条相关的经验法则：把条件判断推给调用者，把循环推进以批量为基本情形的函数；
- #link(<matklad-retry-loop>)[《重试循环》]：怎样把 if 和 for 编排成一个没有多余睡眠、能报告真正错误、上界显然的重试循环；
- #link(<matklad-ci-dream>)[《CI 之梦》]：设想把 CI 做成分布式计算机上的一个普通程序和库，而不是一项 SaaS 产品；
- #link(<matklad-o-1-build-file>)[《O(1) 的构建文件》]：构建与 CI 配置的大小应当基本上与项目规模无关：尽量减少入口点和构建产物；
- #link(<matklad-git-things>)[《git 杂谈》]：一些较少谈及的 git 要点：合并提交与“不是火箭科学”法则、拆分提交、假的 git mv，以及何时才需要好的提交信息；
- #link(<matklad-of-rats-and-ratchets>)[《老鼠与棘轮》]：以堵鼠洞作比：先用“不是火箭科学”法则装好棘轮，再让代码库具有的性质一格一格地单调增加；
- #link(<matklad-write-less>)[《少写一点》]：技术写作也应惜字：信息量相同时，更短的文字更易理解；
- #link(<matklad-kafka-vs-nabokov>)[《卡夫卡与纳博科夫》]：答读者问：怎样从高层规格走到实现？先做端到端的骨架，自顶向下写代码，并谨慎设计真正的系统边界；
- #link(<matklad-basic-things>)[《基本的事情》]：项目小时无关紧要、变大后却倍增生产力、且事后很难补上的事项清单：文档、流程、CI、构建、测试与发布；
- #link(<matklad-the-fundamental-law-of-dependencies>)[《软件依赖的基本定律》]：软件的规范源代码应包含其所有依赖的内容校验和；要做到这一点，就得先真正弄清并隔离依赖；
- #link(<matklad-fix-one-level-deeper>)[《试着往深一层去修》]：遇到一个显然会修的 bug 时，先环顾四周，看它是否指向更大的问题，从而堵住一整类 bug；
- #link(<matklad-semver-is-not-about-you>)[《SemVer 不是为了你》]：SemVer 的真正用途是管理传递依赖：由库的维护者说明自己库的两个版本何时可以合一；
- #link(<matklad-minimal-version-selection-revisited>)[《再论最小版本选择》]：最小版本选择的一个容易忽略的好处：依赖图中的每个版本都有原作者之外的人明确选用过；
- #link(<matklad-what-is-dependency>)[《什么是依赖？》]：依赖的四个主要成分：校验和、位置、名字与版本；
- #link(<matklad-use-long-options-in-scripts>)[《在脚本中使用长选项》]：交互时用短选项，脚本中用自我说明的长选项；
- #link(<matklad-random-numbers-included>)[《随机数含端点》]：大多数 API 适合半开区间，而随机数 API 最适合闭区间；
- #link(<matklad-open-source-cant-coordinate>)[《开源不会协调》]：从 Linux 桌面与 LSP 看开源为何不善于协调，以及 Linux 内核为何是例外：POSIX 预先解决了协调问题；
- #link(<matklad-inverse-triangle-inequality>)[《反向三角不等式》]：在软件工程中，从 A 到 C 几乎总是先到中点 B 更容易：更小的提交、更小的重构、更小的发布；
- #link(<matklad-look-for-bugs>)[《留心 bug》]：只靠缓慢而仔细地阅读代码就能发现 bug，以及怎样边读边建立思维模型；
- #link(<matklad-size-matters>)[《大小诸事》]：函数、类与文件该多大：应优化体积与接口之比，同时尊重屏幕等物理限制；
- #link(<matklad-mechanical-habits>)[《机械的习惯》]：一组由机器强制执行的工程习惯：每周发布、合并队列、tidy 脚本、DevHub 与不会腐烂的微基准测试；
- #link(<matklad-second-error-model-convergence>)[《错误模型的第二次大趋同》]：现代语言的错误处理再次趋同：调用处有标记、bug 走单独的 panic 路径、错误是一等的值；分歧只剩错误值的形态；
- #link(<matklad-strictly-monotonic-time>)[《考虑严格单调的时间》]：既然已经用守卫强制时间单调，不妨更进一步，使它严格单调，从而收紧断言；
- #link(<matklad-ci-in-a-box>)[《盒子里的 CI》]：设想 CI 的接口：主控机运行用户脚本，把命令转发到各种操作系统的执行机；难点只在异构的机器群；
- #link(<matklad-programming-aphorisms>)[《编程格言》]：从回答一个论坛问题时用到的六个技巧出发，说明编程知识在很大程度上是一本有名字的格言集；
- #link(<matklad-software-architecture>)[《学习软件架构》]：答一位物理研究者的来信：怎样学习软件设计，为何激励结构比规则更重要，以及值得一读的资料；
- #link(<matklad-printing-lists>)[《打印列表》]：打印以逗号分隔的列表：除第一个元素之外，先打印逗号，再打印元素；
- #link(<matklad-better-batteries>)[《更好的电池》]：标准库该大还是该小是错误的问题；真正该问的是怎样的社会架构能产生高质量的标准库；
- #link(<matklad-static-allocation-constant-work>)[《静态分配，恒定工作量》]：对象池怎样把释放后使用从类型混淆变成确定的逻辑错误；再以静态分配与恒定工作量两条原则避免 bug；
- #link(<matklad-pub-calls-pub>)[《避免公开函数调用其他公开函数》]：公开函数需要共享实现时，应当提取私有的辅助函数，而不是让一个公开函数调用另一个。

== 工具与工作流程

- #link(<matklad-nixos-notes>)[《NixOS 笔记》]：在新笔记本电脑上安装 NixOS 的几条备忘：UEFI、显卡驱动、rustup 与 IDEA；
- #link(<matklad-lldb-dynamic-type>)[《LLDB 中的动态类型》]：调试器怎样在运行时得知对象的真实类型：LLDB 内置了对 C++ ABI 的了解；
- #link(<matklad-make-your-own-make>)[《自己动手做一个 make》]：只用 Cargo 自带的工作空间、别名和多个二进制目标，用 Rust 编写项目的自动化任务，即后来的 xtask；
- #link(<matklad-effective-pull-requests>)[《高效地提交 pull request》]：给他人项目提交 PR 的 git 工作流：不用 master 分支提 PR、用它跟踪上游，并把步骤自动化；
- #link(<matklad-consider-using-asciidoctor-for-your-next-presentation>)[《下次做演示文稿，不妨试试 Asciidoctor》]：用 AsciiDoc 作标记语言、用 HTML 与 CSS 排版，来制作满是代码的授课幻灯片；
- #link(<matklad-linux-desktop-tips>)[《Linux 桌面小技巧》]：作者多年积累的 Linux 桌面用法：按键直达应用、主键区方向键、fish、NixOS，以及关闭时最小化 Firefox；
- #link(<matklad-a-better-shell>)[《更好的 shell》]：设想一种新的 shell：兼具 Magit 式文本界面、自动分屏和插件生态的可扩展应用容器；
- #link(<matklad-rpath-or-why-lld-doesnt-work-on-nixos>)[《RPATH，或者为什么 lld 在 NixOS 上不能用》]：顺着动态链接、rpath 与 NixOS 的包装脚本，查明用 lld 链接的程序为何在运行时找不到共享库；
- #link(<matklad-actions-permissions>)[《GitHub Actions 的权限》]：改掉 GitHub Actions 中一项要求手工批准贡献者工作流程的默认设置；
- #link(<matklad-elements-of-a-great-markup-language>)[《出色的标记语言的要素》]：出色的轻量标记语言应当有抽象的文档树模型、有品味的具体语法和可组合的处理流程；
- #link(<matklad-a-love-letter-to-deno>)[《\<3 Deno》]：一封写给 Deno 的情书：它小心翼翼地避免隐式依赖，因而适合写脚本和胶水代码；
- #link(<matklad-window-live-constant-time-grep>)[《window：实时的、常数时间的 grep》]：用 500 行 Rust 写的日志查看工具：显式限制输入与输出的大小，从而保证常数时间的实时响应；
- #link(<matklad-git-worktrees>)[《我怎样使用 git worktree》]：不把 worktree 当作分支的替代，而是按并发的活动（main、work、review、fuzz、scratch）来分配；
- #link(<matklad-two-tips>)[《两条工作流程的诀窍》]：两条编辑器工作流程的诀窍：在分屏中转到定义，以及用逗号作快捷键序列的前缀；
- #link(<matklad-macos-for-kde-users>)[《写给 KDE 用户的 MacOS》]：从 Linux 换到 MacOS 的经验：为何要换，以及怎样管理软件、窗口、键盘与快捷键；
- #link(<matklad-debugger-is-repl-is-debugger>)[《调试器是 REPL 是调试器》]：“运行到光标处”加“快速求值表达式”，使调试器变成以程序文本为界面的 REPL；
- #link(<matklad-vibe-coding-terminal-editor>)[《用氛围编程写终端编辑器》]：用 LLM 氛围编程写一个编辑器内终端的具体经验：plan.md、可变的规格说明，以及以测试闭合反馈回路；
- #link(<matklad-vibecoding-2>)[《氛围编程之二》]：用 Claude 写一个在多台云主机上同时运行命令的脚本：人提供结构，LLM 填充细节；
- #link(<matklad-make-ts>)[《make.ts》]：把交互式的临时命令先写进固定名字的脚本文件再运行，而不依赖 shell 历史；
- #link(<matklad-wrapping-code-comments>)[《代码注释的换行》]：代码按 100 列换行，注释内容则应相对于注释起始处按约 70 列换行；
- #link(<matklad-always-be-blaming>)[《永远要追溯》]：读懂代码要追溯其历史与作者当时的想法；怎样在 GitHub 与本地毫不费力地“就地追溯”；
- #link(<matklad-symlinking-nixos-dotfiles>)[《今日所学：NixOS 的 dotfiles 符号链接》]：在 NixOS 中借助 systemd-tmpfiles 以声明方式创建 dotfiles 的符号链接；
- #link(<matklad-git-ref>)[《谈 Git 的 ref》]：Git 除了按内容寻址的数据库，还有一个可变的键值存储：由此解释 origin master 与 origin/master 的区别。

== 网页与排版

- #link(<matklad-accessibility-px-or-rem>)[《无障碍：px 还是 rem？》]：CSS 该用 px 还是 rem？真实用户靠缩放而不是改默认字号，所以用像素就好；
- #link(<matklad-dta-oriented-blogging>)[《面向数据的写博客》]：介绍本博客的搭建：为何自己写生成脚本、如何选语言与标记格式、输出为何是树，以及最低限度的 CSS；
- #link(<matklad-deno-sssr>)[《Deno 简单服务器端渲染》]：不用模板引擎，也不引入第三方库，用不到 100 行代码在 Deno 中把 JSX 渲染为 HTML 字符串；
- #link(<matklad-horizontal-scroll>)[《反对横向滚动》]：移动设备上横向滚动的三个来源及其解决办法：代码块、不可断开的长词与 flexbox 的 min-width；
- #link(<matklad-rssssr>)[《RSS 服务器端阅读器》]：不用现成的 RSS 阅读器，而在构建自己的博客时顺带生成一页订阅列表；
- #link(<matklad-font-size-adjust>)[《font-size-adjust 很有用》]：font-size-adjust 的主要用处不是字体回退，而是钉住字号的含义，使不同字体的大小可比；
- #link(<matklad-justifying-text-wrap-pretty>)[《为 text-wrap: pretty 作两端对齐》]：Safari 实现了 text-wrap: pretty，但与两端对齐合用时词间空白过大：原因与请求；
- #link(<matklad-css-unavoidable-bad-parts>)[《CSS：无法避开的坏部分》]：给非专业者的 CSS 避坑指南：语义标签、重置、盒模型、边距折叠、flexbox、字号与行高。

== 杂谈

- #link(<matklad-rust-analyzer-blog>)[《rust-analyzer 博客》]：rust-analyzer 网站与博客开张的通告；
- #link(<matklad-things-i-have-learned-about-life>)[《我对生活的一些领悟》]：一篇与编程无关的个人随笔：多边恋、直接的沟通、孤独症特质、机制与人的关系，以及作伦理决定的两种方式；
- #link(<matklad-your-language-sucks>)[《你的语言很烂，但这无关紧要》]：一个关于语言流行度的个人猜想：决定流行与否的是运行时的特性或独占地位，语言本身的好坏在其次；
- #link(<matklad-near>)[《matklad 加入 NEAR》]：加入 NEAR 的通告：六成时间做智能合约的 WASM 运行时，四成时间做 rust-analyzer；
- #link(<matklad-ironbeetle>)[《IronBeetle》]：作者每周四在 Twitch 上直播 TigerBeetle 相关内容的预告；
- #link(<matklad-tariffs>)[《关税》]：一篇离题的经济学随想：最优关税或许不是零，关税或许会促进自动化，而且在政治上难以取消；
- #link(<matklad-links>)[《链接》]：建议每个博客都加一个链接页面，收录自己反复引用的资源；
- #link(<matklad-ads-are-a-positional-good>)[《广告是地位商品》]：广告是地位商品：花多少钱取决于对手花多少，因此大部分广告是竞争性的价值毁灭；
- #link(<matklad-tigerbeetle-blog>)[《TigerBeetle 博客》]：作者在 TigerBeetle 博客上的文章，以及《Paxos 笔记》的视频版。
