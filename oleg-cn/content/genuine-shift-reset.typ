#import "../common.typ": *

= Haskell98 中真正的 shift/reset <oleg-genuine-shift-reset>

#note[原文：#link("https://okmij.org/ftp/continuations/genuine-shift-reset.txt")[Genuine shift/reset in Haskell98]，2007 年 12 月 12 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/continuations/implementations.html#genuine-shift")[Delimited continuations with effect typing, full soundness, answer-type modification and polymorphism]（已收入本文集的《定界控制在 OCaml、Haskell 和 Scheme 中的实现》）。]

本文宣布 Asai 和 Kameyama 的多态定界 continuation 的 Haskell98 实现。它有效应类型，有完全的可靠性（良类型的项不会引发任何运行时异常），支持回答类型修改和多态。借助参数化单子，这个实现就是把演算的规则直接翻译过来。看来，参数化单子已经证明，它们有资格享有语法糖。

幸运的是，定界控制操作符 `shift` 和 `reset` 正在流行起来。可惜，所有广为使用的实现都有缺陷：例如，类型系统不能阻止人们试图在 `reset` 的动态作用域之外执行 `shift`，结果导致运行时错误。此外，这些实现不允许修改回答类型，于是 `shift`/`reset` 的许多优雅应用就实现不了，如完全有类型的 `sprintf`。特别是语言学中常用的 `shift id`（或单子形式的 `shift return`），在任何广为使用的定界 continuation 实现中都无法定型。与第一个问题相关的是，已实现的定界 continuation 演算都不是强正规化的。这一点人们早就知道。最近还证明了，多提示符定界 continuation 的演算，即 DDBinding 论文中的 DC 演算（由 Haskell 库 DelimCC 实现），能够表达不动点组合子，能够模拟一般递归类型，所以其实是图灵完备的。

#link("https://okmij.org/ftp/continuations/index.html#delimcc-rectype")（已收入本文集的《Continuation 与定界控制》）

早在 1989 年，Danvy 和 Filinski 就认识到，要保证强类型可靠性（又名控制得体，即没有裸露的 `shift`），需要类型与效应系统。他们提出了一个带有回答类型修改的（单态定型的）类型系统。可惜，它没有在任何广为使用的语言中实现（甚至没有正式发表，唯一的文献是 DIKU 的技术报告）。

在最近的 APLAS 2007 论文中，Asai 和 Kameyama 提出了一个带有回答类型修改的、多态定型的定界 continuation 演算，并证明了它有许多极为可取的性质：强类型可靠性、主类型、类型推断算法的存在性、CPS 变换保持类型和相等、合流性，以及不含 `fix` 的子演算的强正规化。

#link("http://logic.cs.tsukuba.ac.jp/~kam/paper/aplas07.pdf") \
#link("http://pllab.is.ocha.ac.jp/~asai/papers/aplas07slide.pdf")

他们的演算有一个特别优雅的应用，就是有类型的 `sprintf`：

```
sprintf format_expression arg1 arg2 ....
```

类型系统保证，`format_expression` 中格式说明符的个数和类型，与 `arg1` 等参数的个数和类型一致。只要有既支持回答类型修改又支持多态的控制操作符，`sprintf` 就能写成普通函数（而且非常简单，整个解法只有四行）。这个问题的详细说明见

#link("http://pllab.is.ocha.ac.jp/~asai/papers/tr07-1.ps.gz")

可惜，Asai 和 Kameyama 的演算只在他们私下修改过的 mini-ML 中实现过。前面的链接指向一个完整而短小的实现，包括 `sprintf` 的例子。实现用的是 Haskell98；与流行的看法相反，它仍然是一门很有能力的语言。这样，真正的控制操作符就第一次能够实际使用了。

我们依靠的是参数化单子，见

Robert Atkey, Parameterised Notions of Computation, MSFP 2006 \
#link("http://homepages.inf.ed.ac.uk/ratkey/param-notions.pdf")

另见

#link("http://www.haskell.org/pipermail/haskell/2006-December/018917.html")

确切地说，设带效应的表达式 `e` 的类型由下面的判断刻画：

```
Gamma; a |- e:tau; b
```

我们就用参数化单子 `C a b tau` 来表示它。演算中带效应的函数类型 `sigma/a -> tau/b`，则表示为箭头类型 `sigma -> C a b tau`。

有两个幸运的巧合帮了我们大忙。其一，Asai 和 Kameyama 的规则 `app`（见他们论文的图 3），恰好可以用参数化单子中两次 bind 的复合来表达。其二，Haskell 现有的类型推断与 Asai 和 Kameyama 的 `let` 规则吻合得令人难以置信：只有纯表达式的类型才可以泛化。的确，不纯的表达式类型为 `C a b tau`，只有配合 bind 使用才有意义，这就迫使它们按单态处理。函数、数等纯表达式不借助 bind 就能应用；幸运的是，Haskell 会自动泛化它们定义中的类型。实现的其余部分，就是把图 3 中的类型照抄过来，再推导出相应的证明项。

`sprintf` 的测试是下面这个样子（比 ML 版稍逊优雅）：

```haskell
stest1 = run $ sprintf (ret "Hello world")
-- "Hello world"

stest2 = run $
          sprintf (ret "Hello " ^ fmt str ^ ret "!") $$ "world"
-- "Hello world!"

stest3 = run $
          sprintf (ret "The value of " ^ fmt str ^ ret " is " ^ fmt int)
            $$ "x" $$ 3
-- "The value of x is 3"
```

显然，`sprintf (format_expression)` 的类型取决于格式表达式中格式说明符（`fmt`）的个数和类型。而函数 `sprintf` 是一个简单的普通函数：

```haskell
sprintf p = reset p
```
