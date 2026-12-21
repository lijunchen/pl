#import "../common.typ": *

= 语言的形式化与类型可靠性等元理论证明的机械化 <oleg-formalizations>

#note[原文：#link("https://okmij.org/ftp/formalizations/")[Formalizing languages, mechanizing type-soundess and other meta-theoretic proofs]（页面标题 Meta-Theory and Logical Frameworks），作者最后更新于 2010 年 12 月 7 日。]

- #link("https://okmij.org/ftp/formalizations/index.html#intrinsic")[再谈内在编码]
- #link("https://okmij.org/ftp/formalizations/index.html#meta-shift")[带控制效应的多层元理论的机械化]
- #link("https://okmij.org/ftp/formalizations/index.html#type-soundness-small-step")[在 Twelf 中形式化证明类型可靠性的语法方法]
- #link("https://okmij.org/ftp/formalizations/index.html#monadic-SystemF")[单子式的（元）System F]
- #link("https://okmij.org/ftp/Computation/dynamic-binding.html#DB-formalization")[求值上下文中的可变绑定：动态绑定的形式化]

- #link("https://okmij.org/ftp/formalizations/index.html#shift")[定界控制的类型可靠性的机械化证明]
- #link("https://okmij.org/ftp/formalizations/index.html#strengthening")[逻辑框架中的加强]
- #link("https://okmij.org/ftp/formalizations/index.html#proving-termination")[证明一些有趣的函数终止]
- #link("https://okmij.org/ftp/formalizations/inductive-definitions.html")[逻辑框架与逻辑程序设计中的归纳证明]

== 在 Twelf 中形式化证明类型可靠性的语法方法

下面的 Twelf 代码把 System F（加上常量和额外的定型规则）的小步语义形式化了。我们紧跟《A Syntactic Approach to Type Soundness》中的做法，用到了上下文、聚焦和对可约式的归约。类型保持和进展性的证明果然可以分解成可约式的类型保持证明和有类型的预值的进展性证明，外加上下文的定型规则——这部分是保持性和进展性两个证明共用的。的确，类型保持定理（对表达式求值保持它的类型）

```
tps : eval E E' -> of E T -> of E' T -> type.
%mode tps +R +P -Q.
- : tps (eval1 PR PF) PTE (PF' _ PTR')
        <- tpsfocus PF PTE PTR PF'
        <- tpsrdx PR PTR PTR'.
%worlds () (tps D P _).
%total D (tps D P _).
```

和关键的进展性引理（若一个可以聚焦的表达式有类型，它就能归约）

```
fprog : focus E PPV C -> of E T -> eval E E' -> type.
%mode fprog +F +P -D.
- : fprog (PF : focus E PPV _) PT (eval1 R PF)
        <- tpsfocus PF PT PTPV _
        <- typed-preval PPV PTPV R.
%worlds () (fprog _ _ _).
%total {} (fprog _ _ _).
```

用的是同一个引理 `tpsfocus`——它断言，如果表达式是良类型的，那么聚焦的结果也是良类型的。求值上下文用元层面的函数建模。

=== 版本

当前版本为 1.0，2006 年 8 月 30 日

=== 参考文献

#link("https://okmij.org/ftp/formalizations/safety.elf")[`safety.elf`]（17K） \
带注释的 Twelf 代码

Andrew K. Wright and Matthias Felleisen. #emph[A Syntactic Approach to Type Soundness] \
Information and Computation, v115, N1, pp. 38-94, 1994

#link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html#formalization")[Lightweight static capabilities: formalization and proofs]

== 单子式的（元）System F

我们举例说明，怎样把加上单子的 System F 形式化，并机械地证明它的类型可靠性。我们照搬 Moggi 和 Fagorzi 的做法，把单子式语言当作元语言，用两个相互递归的求值器。由于我们选用的单子有其特殊之处，类型可靠性的证明就成了受递归锁保护的临界区的安全性证明（所谓的“yield 性质”）。

我们的总体目标是设计一个信任内核，静态地保证（递归的、多层的）临界区的安全：程序可以再次进入临界区，但在完全退出临界区以前，绝不能执行任何阻塞操作。为了证明信任内核确实强制了 yield 性质，我们推广了先前用于空表和数组边界检查的语法证明。我们定义一门语言 Strict，给它一个可靠的类型系统，然后证明，在 Lax（Haskell 的一个理想化版本）中，凡是只用到信任内核导出的名字的良类型程序，都是某个良类型的 Strict 程序翻译出来的。

我们的语言 Strict 给 System F 加上了一族单子 $m^n$，每个自然数 $n$（中断级别）对应一个。我们在 System F 的标准表达式之外加上了 `do` 和 `ret`，以及两个特殊操作 `disable` 和 `yield`。后者对应于阻塞操作；`disable e` 在临界区里执行 `e`，把中断多屏蔽一级。

Strict 的动态语义用两个相互递归的归约函数表述。#emph[化简]函数归约项，做的是 System F 的项的标准按名调用归约。#emph[执行]函数作用于#emph[格局] `<n,e>`，其中 `n` 是中断级别，`e` 是一个项（有单子类型）。区分这两种归约关系是单子式元语言的一个特点。

执行 `disable` 和 `yield` 时，分别要改变和检查中断级别。相应地，只有这两个构造需要 System F 和单子的标准定型规则以外的规则。恰恰是这几条定型规则保证了 yield 性质，这并非巧合。我们对类型保持和进展性的机械化证明，实质上验证了 `disable` 和 `yield` 的定型规则与它们的动态语义相符。

我们用 Twelf 给出 Strict 的详尽的形式语义，以及类型保持和进展性的完整的形式证明。有了两种求值关系——化简和执行，分别对应于语言的两个层次——我们就得为两者都证明进展性和保持性。

我们的语义基本上是小步的，不过上下文是隐式的：我们不断聚焦，直到碰上一个可约式。下面几个特点使我们形式化的语义有别于 Twelf 中的许多其他形式化。第一，我们的归约关系的规则互不重叠（因而语义是确定的）。第二，小步语义（虽然比 Twelf 发行包中拿 mini-ML 等例子演示的大步语义复杂些）给出了#emph[有意义的]进展性定理。Twelf 中许多形式化并不区分良类型的发散项和类型不对的项：两者都导致归约不终止。反之，在我们的动态语义里，无意义的项的确会卡住，而不会发散；我们证明了良类型项不会卡住。

与单中杰（Chung-chieh Shan）合作的工作。

=== 版本

当前版本为 1.2，2007 年 11 月

=== 参考文献

#link("https://okmij.org/ftp/Computation/resource-aware-prog/yield.elf")[`yield.elf`]（11K） \
带注释的 Twelf 代码

E. Moggi and S. Fagorzi. A Monadic Multi-stage Metalanguage. FoSSaCS 2003

Hao Chen and Jonathan S. Shapiro. Using Build-Integrated Static Checking to Preserve Correctness Invariants. CCS'04: Proc. 11th ACM conf. on Computer and Communications Security, pp 288-297, 2004. \
论文描述了怎样用有限状态模型检查器 MOPS 来保证操作系统内核 EROS 的安全性质。其中一个是“yield”性质：屏蔽了中断时，内核绝不能调用 `yield()`。EROS 允许把中断屏蔽多级，也就是说，接连屏蔽多次；每屏蔽一次，必须恰好有一次相应的解除。这对应于所谓的递归锁。同一把锁可以获取多次，不过，获取了多少次就必须释放多少次：锁的获取和释放必须正确地嵌套。有递归锁时，安全的控制流无法用有限状态机建模。为了用得上 MOPS，作者们不得不作近似，把递归深度限制在 5 以内。

#link("https://okmij.org/ftp/Computation/lightweight-static-guarantees.html#formalization")[Lightweight static capabilities] \
解释用信任内核静态地保证安全的办法，以及证明它可靠的方法。

== 再谈内在编码

用 Haskell、ML、Twelf、Agda、Coq 等宿主语言实现一门领域专用语言（演算）时，我们把领域专用语言（DSL）的项表示成宿主语言里的表达式或值。我们感兴趣的往往只是满足某种不变式的 DSL 项，比如，良类型的项。#emph[外在]编码也容许类型不对的 DSL 项。于是，事后还需要另作判断，甄别出哪些 DSL 项满足我们想要的不变式。相比之下，用#emph[内在]编码，违反不变式的项连表示都表示不出来。不变式是编码本身的一部分。内在编码往往需要依赖类型，至少也得有以类型作索引的数据类型（GADT）。tagless-final 风格的内在编码却常常不用依赖类型就够了。

在宿主语言里实现 DSL，不光要给 DSL 的项编码，还得给它们的语义编码。后者常常就是用宿主语言给 DSL 写的定义性解释器。操作语义是从项到项的映射，可以编码成元语言的函数 `eval`。内在编码又一次使我们能够强制不变式：违反不变式的归约规则连定义都定义不出来。值得编码的一条不变式是主体归约：`eval` 保持被求值的表达式的 DSL 类型。进展性——每个良类型的非值都能归约——也可以体现在编码里，只是没有那么直接。因此，内在编码大大简化了类型可靠性之类的元理论证明。

譬如，我们（用 Twelf）这样定义一步归约：

```
eval : {E:exp T} non-value E  -> exp T -> type.
```

这个定义本身就是主体归约的陈述：任一类型为 `T`、不是值的表达式 `E`，都归约到同样有类型 `T` 的表达式。并且，`eval` 是全的：#emph[每个]非值都能进一步归约。这正是进展性的陈述。我们给出全性声明，Twelf 表示同意。

感谢 Robert Harper、Dan Licata、William Lovas 和 Tom Murphy 与我就内在编码所作的有益讨论。感谢单中杰指出了 DSL 的 tagless-final 嵌入与 Twelf 中内在编码的联系。

=== 版本

当前版本为 1.0，2009 年 1 月

=== 参考文献

#link("http://twelf.plparty.org/wiki/Intrinsic_encoding")

#link("https://okmij.org/ftp/formalizations/tagless-l.elf")[`tagless-l.elf`]（8K） \
带整数、算术和不动点的、简单类型的按值调用 lambda 演算的内在编码，采用高阶抽象语法。动态语义是小步的，没有显式的上下文：对象层面没有，元层面也没有（所有 world 声明都是空的）。这份 Twelf 代码定义了求值器，给出了类型可靠性（主体归约和进展性）的机械化证明。我们用这个文件里的证明风格来证明带 shift/reset 和效应定型的演算的类型可靠性。

#link("http://twelf.plparty.org/wiki/Summer_school_2008") \
具体说来，是第 3 讲：Type safety for MinML (intrinsic encoding)

Frank Pfenning: ‘Church and Curry: Combining Intrinsic and Extrinsic Typing’ \
#link("http://www.cs.cmu.edu/~fp/papers/andrews08.pdf") \
对内在定型及其应用的颇有见地的阐述

#link("https://okmij.org/ftp/tagless-final/index.html")[Final-tagless embedding of DSL]

== 定界控制的类型可靠性的机械化证明

我们给出两个很不一样的机械化证明，证明定界控制运算符 shift/reset 的一个类型与效应系统的可靠性。我们的演算是按值调用的简单类型 lambda 演算，带常量和能修改回答类型的定界控制。动态语义是小步的。这就是 Danvy 和 Filinski 最先提出、后来 Asai 和 Kameyama（APLAS07）又给它加上了 let 绑定的多态的那个演算。演算的常量可以包括自然数、算术和不动点。一般表达式的类型既指明了算出来的值的类型，也指明了表达式的#emph[效应]。最简单的情形，效应可以是抛出异常；复杂些的效应有调用协程或回溯等。函数值的类型不光是 `a->b`，而是 `a/t1->b/t2`，好把应用函数时可能发生的效应也描述出来。表达式类型和箭头类型虽说复杂了，所有类型却都推断得出来，无需任何类型标注。这是与 Kenichi Asai、Noriko Hirota、Yukiyoshi Kameyama 和单中杰合作的工作。

其中一个机械化的可靠性证明是在 Coq 中用局部无名的方法做的。演算包括 let 绑定的多态，不过为简单起见，省去了不动点和常量。这套形式化只涉及元理论：证明了主体归约和进展性，既不推断类型，也不给表达式求值。

我们还在 Twelf 中用演算的内在编码把类型可靠性的证明机械化了。我们不仅给出进展性和主体归约的证明，还给出类型推断器和求值器：可以运行一些示例项，看看它们的类型。代码里有标准的 shift/reset 测试套件。推断和检查对象语言的类型的，正是 Twelf 自己。我们并没有规定类型检查关系，因为在对象语言中定不了型的项根本构造不出来。更值得一提的是，我们的演算的一步求值器同时也是类型可靠性的证明项。换言之，类型可靠性的#emph[证明]本身就能拿来给示例表达式求值。证明当真派上了实际用场。

=== 版本

当前版本为 1.0，2009 年 1 月

=== 参考文献

#link("https://okmij.org/ftp/formalizations/shift-Coq/README.dr")[`README.dr`]（2K） \
在 Coq 中采用局部无名表示的形式化，御茶水女子大学 Noriko Hirota 和 Kenichi Asai 所作，2007 年 12 月至 2008 年 1 月。

#link("https://okmij.org/ftp/formalizations/tagless-dl.elf")[`tagless-dl.elf`]（14K） \
Twelf 形式化

#link("https://okmij.org/ftp/formalizations/shift-Isabelle/README.dr")[`README.dr`]（2K） \
御茶水女子大学 Kenichi Asai 于 2005 年所作的 Isabelle/HOL 形式化。 \
他形式化了带类型与效应系统、不带 let 多态的 Danvy/Filinski 演算，证明了主体归约。

== 带控制效应的多层元理论的机械化

对于第一个带控制效应的可靠的多层演算，我们已将其类型可靠性的证明机械化。这个演算（Kameyama 等人 PEPM09 工作的一个扩展）让我们可以用直接风格写出对开放代码做记忆化的生成器。我们的机械化克服了两道难关：第一，给一个定型判断中涉及非平凡的类型函数的对象演算做内在编码；第二，表示开放代码，尤其是表示含有变量绑定子的求值上下文。单凭这两道难关，再加上非得用小步操作语义不可，就值得拿有效应的多层演算作为机械化元理论的基准题。

与 Yukiyoshi Kameyama 和单中杰合作的工作。

=== 版本

当前版本为 2010 年 9 月

=== 参考文献

#link("https://okmij.org/ftp/formalizations/wmm.pdf")[`wmm.pdf`]（105K） \
提交给与 ICFP'10 同地举行的第五届 ACM SIGPLAN 元理论机械化研讨会的摘要。

#link("https://okmij.org/ftp/formalizations/wmm-talk-notes.pdf")[`wmm-talk-notes.pdf`]（146K） \
在第五届 ACM SIGPLAN 元理论机械化研讨会上所作报告的带注释的幻灯片。2010 年 9 月 25 日，马里兰州巴尔的摩。

#link("https://okmij.org/ftp/meta-programming/shift/circle-shift-1.elf")[`circle-shift-1.elf`]（50K） \
热身：带定界控制效应的两阶段 lambda 演算 \
这份 Twelf 代码定义了演算，规定了它的静态语义和动态语义，并证明了类型可靠性。代码中有许多例子，包括用记忆化和 let 插入的分阶段 Gibonacci 例子。

#link("https://okmij.org/ftp/meta-programming/shift/circle-shift-n.elf")[`circle-shift-n.elf`]（48K） \
带定界控制的多阶段演算 \
这就是报告和摘要中所讲的主要的形式化工作，适用于任意多个阶段。

== 逻辑框架中的加强

许多逻辑系统容许弱化原理：增加假设以后，原来推导出来的结论仍然成立。加强正好反过来：证明在假设减少以后，原先确立的结论仍然成立。加强当然不是普遍有效的，得就事论事地证明。证明元理论性质时，譬如证明高阶项上的非满射自同态是全的，似乎常常需要加强。

Twelf Wiki 上的文章举了个需要加强的例子。文中给出了一种解法，需要先定义什么叫作两个项相等。本文演示更简单的加强的例子，以及两种简单得出人意料的解法。照字面说，一种解法迎头解决问题，另一种解法绕个弯子避开问题。例子的灵感来自分阶段演算。最后我们介绍实际的形式化工作：对一种表达力颇强的、有转义、`run` 和跨阶段持久性的分阶段演算，这项工作也许首次给出了基本归约的类型保持的形式证明。类型保持的证明用到了我们两种解法，需要两个加强引理。我们自始至终都用 Twelf 和项的高阶抽象语法（HOAS），一次也没有诉诸“变量”的具体语法。

=== 版本

当前版本为 1.0，2008 年 3 月 1 日

=== 参考文献

#link("http://conway.rutgers.edu/~ccshan/wiki/blog/posts/Strength/") \
全文

#link("http://twelf.plparty.org/wiki/Strengthening") \
The Twelf Project：加强的教程 \
贯穿教程的例子是证明，在带位置的语言里，求值保持项相对于存储的良构性（没有悬空引用或环）。

#link("https://okmij.org/ftp/formalizations/strengthen.elf")[`strengthen.elf`]（7K） \
Twelf 代码，演示加强问题的一个简单例子，以及两种简单得出人意料的解法。

#link("https://okmij.org/ftp/formalizations/translation-problem.elf")[`translation-problem.elf`]（7K） \
一个更切合实际的加强的例子：把一个高阶抽象语法表达式翻译成另一个时，证明翻译的全性或其他元理论性质。

#link("https://okmij.org/ftp/meta-programming/calculi.html#lambda-am1")[Two-level staged calculus with environment classifiers, `run` and cross-stage persistence] \
两层按值调用演算的 Twelf 形式化，以 Taha 和 Nielsen 的 “Environment Classifiers”（POPL03）中的 lambda-a 为基础。 \
我们机械地证明，任何不是值的项都可以分解成一个可能开放的预值和一个可能引入绑定的上下文。我们证明了基本归约保持类型。

== 证明一些有趣的函数终止

对于按结构归纳的函数和关系，Twelf、Agda 和 Coq 的终止性检查器比较容易证明它们终止。靠着字典序，Twelf 的终止性检查器甚至能对付 Ackermann 一类的函数。可惜，许多函数的终止性要难看出来得多；常常到头来我们证明的远不止终止性，还有关于函数行为的详尽性质。

一个好例子是 McCarthy 的 91 函数：

```
f91(n,k) = if k <= n then n else f91(f91(n+1,k),k)
```

在 Twelf 中实现它十分直接。这个函数并非一望便知是按结构递归的，因而要证明它终止，所需的推理就要高深些，超出了终止性检查器的本领。我们演示怎样做这样的推理，说服 Twelf 认定函数终止——#emph[不必]改动函数的定义。

最后，我们证明了关于这个函数的一个更强的结果：对任意自然数 `i` 和 `n`，`f91(n,i+n) = i+n`。我们在 Twelf 中陈述了这一性质，并给出了构造性的证明。证明靠的是按字典序的结构递归，以及从假可推出一切（ex falso quodlibet）。

=== 版本

当前版本为 1.0，2008 年 9 月

=== 参考文献

Shin-Cheng Mu: Well-Founded Recursion and Accessibility. April 20, 2008. \
#link("http://www.iis.sinica.edu.tw/~scm/2008/well-founded-recursion-and-accessibility/") \
这篇详尽的文章解释了在 Agda 中怎样写 f91 函数才能通过终止性检查。关键在于证明良基性。这篇文章是上述 Twelf 证明的灵感来源。

#link("https://okmij.org/ftp/formalizations/proving-f91.elf")[`proving-f91.elf`]（6K） \
带注释的完整的 Twelf 形式化。
