#import "../common.typ": *

= 分阶段程序设计的语言与系统：设计与实现 <oleg-staging-implementations>

#note[原文：#link("https://okmij.org/ftp/meta-programming/implementations.html")[Languages and systems for staged programming: Design and implementation]，作者最后更新于 2023 年 1 月 1 日。]

严格说来，程序特化和程序生成并不需要专门的语言或系统：毕竟光用 `printf` 也能生成代码。然而，用 `printf` 的经验并不愉快：光是让生成的代码在语法上正确就够费劲的了——更不必说在这样的代码编译失败时找出毛病出在哪儿。分阶段的程序设计语言依其设计就保证，生成的代码不仅在语法上良构，而且其中所有的变量都是绑定的——并且绑定到预期的绑定子上。对象语言有类型时，分阶段的系统还静态地保证良类型的生成器只产生良类型的代码。提供这些保证，尤其是作用域正确，并非易事：单靠 Lisp 那样的准引用是不够的。实用的分阶段系统除了代码模板，还提供别的代码生成设施，比如跨阶段持久性和代码移动（例如 let 插入）。

- #link("https://okmij.org/ftp/ML/MetaOCaml.html")[（BER）MetaOCaml：OCaml 的多阶段超集]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）
- Tagless-Staged：用于不纯而卫生的代码生成的组合子
- MetaScheme，或曰无类型的 MetaOCaml：为什么分阶段比单纯的准引用微妙得多

- #link("https://okmij.org/ftp/tagless-final/cookbook.html#simple-staging")[简单得出人意料的分阶段实现]（已收入本文集的《tagless-final 风格：应用与例子》）
- 用纯粹的普通 OCaml 写的#link("https://okmij.org/ftp/meta-programming/genletrec/index.html#impl")[带 let 插入、letrec 插入和相互 letrec 插入的嵌入式二阶段 DSL]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》）
- #link("https://okmij.org/ftp/meta-programming/tutorial/genc.html")[生成 C]（已收入本文集的《从较高级的语言生成低级代码》）：外包与 tagless-final 嵌入

- 有类型的 Template Haskell 仍然不太可靠

== Tagless-Staged：用于不纯而卫生的代码生成的组合子

我们介绍一个组合子库，用来编写生成代码的（Haskell）程序，所生成的代码属于 Haskell、OCaml 或其他目标语言的某个子集。这个库嵌入了一门可扩展的、有类型的高阶领域专用语言。它不仅静态地保证所有生成的代码都是良构的、良类型的，还保证所有生成的变量都如预期那样被绑定。代码生成器若要由领域专家而不是编译器作者来写，这些保证至关重要；毕竟，收益最大的优化都是领域专用的。即便有任意的效应（包括 IO），这些静态保证也照样成立。效应在代码生成器中不可或缺：用来报告失败，生成多个备选版本以便从中挑出最快的，引入辅助变量，交换循环，等等。

我们的框架不是一门语法全新、前途未卜的实验性语言。它是成熟的 Haskell 中的一个普通库，用的不是什么最前沿的特性。它是模块化、可扩展的：可以给目标语言添加更多的特性和常量，也可以把它改成有类型的或无类型的、一阶的或高阶的。对生成的环境的多态使生成器可以组合。库中所用的高阶抽象语法让目标语言中的函数和变量便于人阅读。我们的库可以看作“分阶段的 Haskell”。

有许多代码生成框架具备这些特性中的这一项或那一项。我们的框架则样样俱全。Template Haskell 等系统就做不到：它只保证最终代码是良类型的，而且是动态地而非静态地保证。而且，生成的代码在通过类型检查之后虽然是良类型的，作用域却仍可能不正确。

我们的生成器表达式的静态类型不仅保证良类型的生成器产生良类型、作用域正确的代码，还表达了生成的绑定子的词法作用域，防止把作用域不同的变量混为一谈。我们第一次在一门嵌入式领域专用语言中演示了静态安全、作用域正确的循环交换，以及从任意深度的嵌套循环中提出常量因子。

本文是与 Yukiyoshi Kameyama 和单中杰（Chung-chieh Shan）的合作成果。

=== 版本

当前版本为 2015 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/beyond.pdf")[`beyond.pdf`]（412K） \
Combinators for Impure yet Hygienic Code Generation \
Science of Computer Programming, Volume 112, Part 2, 15 November 2015, pp. 120–144. #link("http://dx.doi.org/10.1016/j.scico.2015.08.007")[doi:10.1016/j.scico.2015.08.007]

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/beyond-talk.pdf")[`beyond-talk.pdf`]（193K） \
2014 年 1 月 20 日在美国加利福尼亚州圣迭戈举行的 PEPM 14 上所作报告的带注解幻灯片

#link("https://okmij.org/ftp/meta-programming/calculi.html#refined-classif")[Region Memory Management for Free Variables:] Type- and Scope-Safe Code Generation with Mutable Cells（已收入本文集的《细化的环境分类器：用可变单元生成类型安全、作用域安全的代码》） \
组合子库一部分的形式化，即演算 `<NJ>`

#link("https://okmij.org/ftp/tagless-final/TaglessStaged/TSCore.hs")[`TSCore.hs`]（29K） \
代码生成库的核心 \
#link("https://okmij.org/ftp/tagless-final/TaglessStaged/TSCPST.hs")[`TSCPST.hs`]（17K） \
控制效应越出最近的绑定子的代码生成。远距离的 let 插入。`CPSA` applicative 层级的实现。

例子与示例代码

- #link("https://okmij.org/ftp/tagless-final/TaglessStaged/TSPower.hs")[`TSPower.hs`]（4K） \
  热身例子：出错的幂函数（Faulty Power）
- #link("https://okmij.org/ftp/tagless-final/TaglessStaged/TSEx.hs")[`TSEx.hs`]（17K） \
  许多较小的代码生成例子，包括分阶段的 eta
- #link("https://okmij.org/ftp/tagless-final/TaglessStaged/Anaphora.hs")[`Anaphora.hs`]（12K） \
  借引用单元移动代码的代码生成：守卫插入（Guard Insertion）基准例子
- #link("https://okmij.org/ftp/tagless-final/TaglessStaged/TSLoop.hs")[`TSLoop.hs`]（16K） \
  生成带循环和数组的命令式代码：循环分块（Loop Tiling）基准例子

== 有类型的 Template Haskell 仍然不太可靠

引入有类型的 Template Haskell，是为了保证生成的代码依其构造就是良类型的。尤其是，把生成的代码拼接进正在编译的程序，应当永远不会引起类型错误。可惜，为了让有类型的 Template Haskell 能力更强、表达力更丰富，代码生成时允许有副作用。结果，就可能产生含有未绑定变量的代码，下面就会演示这一点。因此，有类型的 Template Haskell 归根结底是不可靠的。

最初的 Template Haskell（Haskell Workshop，2002）基本上是无类型的，不保证生成的代码像样，连良类型都不保证。编写代码生成器就像在“动态类型”语言中编程：生成完毕的程序无法定型，这很容易看出来（因为它编译不了），可该怪生成器的哪一部分，却很难指出。这与 Haskell 的类型规范格格不入，让人很不舒服。另一方面，Template Haskell 的表达力很强：它不仅能生成表达式，还能生成定义、类型声明、类型类和实例等等——Haskell 代码中可能出现的各种东西。为如此广泛的代码生成设计类型系统，过去是、现在仍是一个巨大的挑战。

有类型的 Template Haskell 就是在这样的背景下引入的。它只生成表达式的代码（不生成声明等）。另一方面，我们终于可以编写有类型的生成器了。有类型的 Template Haskell 与 lambda-circle 演算或 MetaOCaml 很相似，只是限于两层。下面是一个有类型的生成器的例子。

```haskell
        t1 :: Q (TExp Int)
        t1 = do
          c1 <- [|| (1::Int) + 2 ||]
          c2 <- [|| 3 + $$(return c1) ||]
          return c2
```

和在 MetaOCaml 中一样，代码值的类型 `TExp` 以要生成的表达式的类型为索引。`[|| ... ||]` 是有类型的反引用，对应于 MetaOCaml 的括号 `.< ... >.`。#footnote[译注　原文此处写的是 antiquotation（反引用），从上下文看，指的应是 quotation（引用）：`[|| ... ||]` 是引用，下文的 `$$( ... )` 才是反引用（unquotation）。]括号把要生成的代码括起来，也就是给它加上引用，这段代码必须是良类型的表达式。反引用，或者说有类型的拼接，是 `$$( ... )`。拼接会被求值，求值结果必须是（可能是开的）代码，随后被拼接进外围的有类型引用中。拼接若出现在引用之外，就称为顶层拼接。这时，拼接必须产生一个闭的表达式，插入到正在编译的代码中。示例生成器 `t1` 产生下面的代码：

```haskell
        3 GHC.Num.+ ((1 :: GHC.Types.Int) GHC.Num.+ 2)
```

或者，隐去模块限定，就是 `3 + (1 + 2)`。

有问题的例子很短：

```haskell
        t2 :: Q (TExp Int)
        t2 = do
          r <- runIO $ newIORef undefined
          c1 <- [|| \x -> (1::Int) +
                          $$(do
                             xv <- [||x||]
                             runIO $ writeIORef r xv
                             return xv) ||]
          runIO $ readIORef r
```

它生成的是 `x_0`：单单一个未绑定的变量。它显然无法定型。这样的代码既不能编译，也不能在顶层拼接进去。罪魁祸首是 `runIO`，它在有类型的拼接内部运行 IO 计算。为了处理错误，也为了许多别的原因，非常需要它。破坏类型可靠性的也是它。

我们又一次看到了安全性与表达力之间的张力。没有效应，就生成不了我们想要的所有代码，也处理不好错误。有了副作用，要维持类型安全就成了难题。所幸这个难题最近已经解决了，只不过不是在 GHC 和有类型的 Template Haskell 里。

这个问题是在 2016 年 8 月于英国剑桥举行的第一届元程序设计暑期学校上，Simon Peyton Jones 讲课时提到 `runIO`，才引起注意的。

=== 版本

当前版本为 2016 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/THProblem.hs")[`THProblem.hs`]（\<1K） \
演示这个问题的完整 Haskell 代码

前文“Tagless-Staged：用于不纯而卫生的代码生成的组合子”一节 \
带任意副作用的、类型可靠的代码生成

#link("https://okmij.org/ftp/ML/MetaOCaml.html#got-away")[MetaOCaml]（已收入本文集的《MetaOCaml：用于多阶段程序设计的 OCaml 方言》）以另一种容易实现的方式化解了表达力与安全性之间的张力

== MetaScheme，或曰无类型的 MetaOCaml

我们在 R5RS Scheme 中实现了 MetaOCaml 的四种特殊形式——括号、转义、跨阶段持久性（又称“提升”）和运行。于是，一个 Scheme 系统就成了无类型的 MetaOCaml，可以在其中编写和运行阶段数任意的代码。我们指出，分阶段标注与 Scheme 的准引用尽管表面相似，实则大不相同。我们对跨阶段持久（CSP）值的实现与 MetaOCaml 中的实现密切对应，因而有助于解释后者。

下面是一段 MetaOCaml 代码示例及其 Scheme 翻译

```
        # let eta = fun f -> .<fun x -> .~(f .<x>.)>.
          in .<fun x -> .~(eta (fun y -> .<x + .~y>.))>.
        - : (int -> int -> int) code = .<fun x_1 -> fun x_2 -> (x_1 + x_2)>.

       (let ((eta (lambda (f) (bracket (lambda (x) (escape (f (bracket x))))))))
          (bracket (lambda (x) (escape (eta (lambda (y) (bracket (+ x (escape y)))))))))
```

把 MetaOCaml 代码翻译成 Scheme 似乎不值一提：代码值就像 S 表达式，MetaOCaml 的括号就像 quasiquote，转义就像 unquote，而“运行”就是 eval。要是真把上面 Scheme 代码里的 bracket 换成 quasiquote、escape 换成 unquote，再求值，得到的是 S 表达式 `(lambda (x) (lambda (x) (+ x x)))`。这是个#emph[错误]的结果，与 MetaOCaml 产生的代码表达式 `.<fun x_1 -> fun x_2 -> (x_1 + x_2)>.` 大不相同。后者是把两个整数相加的柯里化函数的代码。天真的 Scheme 翻译产生的 S 表达式，表示的却是一个不理第一个参数、把第二个参数加倍的柯里化函数。这说明人们常说的括号与 quasiquote 的“相似”是有缺陷的。MetaOCaml 的括号尊重 α 等价；Scheme 的准引用则不然，它是构造任意 S 表达式（不一定表示什么代码）的通用形式，对绑定结构浑然不觉。

我们的实现仍然用 S 表达式表示代码值（这样就能打印它们，用 `eval` 求值），并把转义当作 unquote。为了维持卫生，我们得确保对 `(bracket (lambda (x) x))` 这样的括号形式的每一次#emph[运行时]求值，都得到 `'(lambda (x_new) x_new)`，其中被绑定的变量 `x_new` 是唯一的。源代码中有两个例子说明，对明显被绑定的标识符做静态改名是不够的。我们实现了单中杰（Chung-chieh Shan）的一个非常巧妙的建议：把 `.<(fun x -> x + 1) 3>.` 这样的分阶段表达式表示成生成 S 表达式的表达式 #raw("`(,(let ((x (gensym))) `(lambda (,x) (+ ,x 1))) 3)")，它求值得到 S 表达式 `((lambda (x_1) (+ x_1 1)) 3)`。因此，`bracket` 是一个复杂的宏，它把自己的体变换成生成 S 表达式的表达式，同时记录括号和转义的层数。宏 `bracket` 实现为一台 continuation 经过去函数化的 CEK 机。在我们的实现中，eta 例子的 Scheme 翻译得到 S 表达式 `(lambda (g6) (lambda (g8) (+ g6 g8)))`。和在 MetaOCaml 中一样，结果表示柯里化的加法。

CSP 带来了另一个实现问题。在 MetaScheme 中，MetaOCaml 表达式 `.<fun x -> x + 1>.` 可以写成 `(bracket (lambda (x) (+ x 1)))`，它得到 S 表达式 `(lambda (g1) (+ g1 1))`。把这段代码交给 eval 时，标识符 `+` 要在 eval 的环境中查找，而这个环境一般不同于原来的括号形式求值时的环境。这看起来似乎没多大差别，因为 `+` 在两个环境中多半都绑定到同一个做数字加法的过程。可要是拿下面这段 MetaOCaml 代码及其设想中的 MetaScheme 翻译来看，情况就不同了：

```
        let test = let id u = u in
                      .<fun x -> id x>.

        (define test (let ((id (lambda (u) u)))
                       (bracket (lambda (x) (id x)))))
```

后一个定义把 `test` 绑定到 S 表达式 `(lambda (x) (id x))`，其中含有自由标识符 `id`，而它在 eval 的环境中多半没有绑定。因此，我们的代码值应当是“闭包”，能够包含创建代码值时环境中（可能是局部）绑定的值。顺便说一句，代码闭包要对生成器的环境闭合，这个问题在 syntax-case 宏中也会出现。R6RS 的编者们选择禁止 syntax-case 变换器的输出中出现局部绑定的标识符。

MetaOCaml 和其他一些分阶段系统确实允许在生成的代码中包含来自生成器阶段的值。这样的值称为 CSP；对于上面的 test，MetaOCaml 解释器的输出中就看得到它们：

```ocaml
        val test : ('a -> 'a) code =
        .<fun x_1 -> (((* cross-stage persistent value (as id: id) *)) x_1)>.
```

在 MetaScheme 中，CSP 得显式地写出来：`(% e)`，这常常称为“提升”。

```scheme
        (define test
          (let ((id (lambda (u) u)))
            (bracket (lambda (x) ((% id) x)))))
```

有人可能以为 Scheme 里已经有这样的提升了：`(define (lift x) (list 'quote x))`。在 `x` 是数、字符串等简单情形下这样确实可行，但它既不通用，也不可移植：试图用这种办法提升一个闭包或一个输出端口，可能会出错。按照 R5RS，quote 的参数是 Scheme 数据的#emph[外部]表示。比如，闭包就不保证有外部表示。为了可移植，我们借助全局数组中的一个引用来实现 CSP：下标（一个数）和数组名（一个标识符）都有外部表示，因而用 quote 就能轻而易举地提升。MetaOCaml 曾经用的正是这种机制。

源代码中还有许多把 MetaOCaml 代码翻译成 MetaScheme 的例子——包括多阶段的例子和 CSP 的例子。

本文是与单中杰（Chung-chieh Shan）的合作成果。

=== 版本

当前版本为 1.4，2008 年 8 月 20 日。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/meta-scheme.scm")[`meta-scheme.scm`]（15K） \
完整的实现，带有大量注释。它应当能在任何 R5RS Scheme 系统上运行。代码已在 Scheme 48 1.3、SCM 5e1 和 Petite Chez Scheme 6.0a 上测试过。
