#import "../common.typ": *

= 把 Lambek 文法作为嵌入式 DSL：语义学家的工具 <oleg-lg-algebra>

#note[原文：#link("https://okmij.org/ftp/gengo/LG-algebra.html")[Lambek Grammars as an embedded DSL: a tool for semanticists]，作者最后更新于 2021 年 1 月 1 日。]

- 引言
- 工具使用示例
- Lambek 文法：LA 表述
- 把 LA 推导看作代数
- 嵌入 OCaml

== 引言

做这个项目，是为了把类型逻辑语法中最繁琐、最容易出错的部分自动化。这个领域的典型研究，是（重新）分析一些棘手的例子：用手画出推导，再用 LaTeX 排成插图。这既费时又容易出错，也使人能实际试验的例子在规模和数量上都受到限制。要是能用一种相当直观的记法输入推导，让计算机检查推导对不对，出了错还能给出有用的报告，那该多好？计算机还可以生成插图的 LaTeX 代码，直接放进论文。我们也可以积累推导库，把已经分析过的部分迅速拼装成复杂句子的推导。

我们造出了这样一件工具：一个 Lambek 文法的嵌入式 DSL——它能从较小的片段出发，以组合的方式发展出推导；保存并重用推导及其片段；检查推导是否有效，核对它产出的串；把推导排成插图。造这个 DSL 的过程中，竟在形式文法领域得到一个意想不到的理论结果：上下文无关文法与一种（受到自然限制的）Lambek 文法#emph[强]等价——这比著名的 Pentus 结果更强，而做法完全不同。把 Lambek 文法转换成上下文无关文法（CFG）时，我们的做法避免了词典规则的指数爆炸，也不会产生过多的 CFG 产生式。

这个理论结果在随附的论文里有形式的描述。本页讲的是 DSL 本身及其（在 OCaml 中的）嵌入，论文里只是顺带提了一下。论文和本页中所有的推导插图，都是用这个 DSL 生成的。

再说一遍，我们想要的 DSL 应当让语义学家觉得相当直观；它的表达式应当与所表示的推导颇为相像。这个 DSL 应当模块化、可扩展，词项要容易添加。它应当尽量利用宿主语言的类型：无效的推导应当立即报为类型错误，并给出好的错误信息。要避免运行时错误。

本页介绍的就是这样一个 Lambek 文法的 DSL。做起来并不容易：Lambek 文法的特点是假设推理，这要求我们跟踪各个假设，并维持它们的全序。后者似乎需要高级的类型，特别是类型层面的计算，而许多语言（例如 OCaml）没有这种能力。关键的想法（也正是它带来了那个理论结果）是 Lambek 文法的一种新表述，称为 LA，下文就来讲解。借助这种表述，Lambek 文法的推导可以看作一个代数，从而能用 tagless-final 风格嵌入 OCaml。

=== 版本

当前版本为 2020 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/gengo/index.html#LGCFG")[Lambek Grammars are strongly equivalent to Context Free Grammars, for all practical purposes]（已收入本文集的《自然语言语义学》，即其中“就一切实际用途而言，Lambek 文法与上下文无关文法强等价”一节）

后文“工具使用示例”一节

#link("https://okmij.org/ftp/tagless-final/cookbook.html#NL")[（非结合的）Lambek 演算]（已收入本文集的《tagless-final 风格：应用与例子》） \
非结合 Lambek 演算要好嵌入得多：结合的运算很难在项代数中，具体地说是在类型中建模。似乎需要类型函数。

== Lambek 文法：LA 表述

本节介绍 Lambek 演算和 Lambek 文法的一种不大常见的自然演绎表述的一个非传统变体——称为 LA。可以证明它与传统表述的 Lambek 文法强等价，但它更容易和代数、特别是和上下文无关文法联系起来，也容易嵌入没有高级类型的宿主语言。

Lambek 文法基于“句法分析即演绎”这个老想法，这个想法可以追溯到 Emil Post——这不足为奇，因为 Post 既是现代演绎式逻辑表述之父，又是短语结构文法的祖父。LA 首先是一个演绎系统（或者说演算）：一个从作为公理的基本“东西”出发，应用重写规则（或者说演绎规则）推导出“东西”来的系统。LA 中推导／演绎出来的“东西”是判断。下面说明判断是什么，由什么构成。

/ 类型: 也叫句法类型或范畴，是 LA 的公式。元变量 `A`、`B` 和 `C`（可能带有下标和变音符号）代表任意的类型。类型是用左斜线和右斜线从基本类型归纳地构造出来的：若 `A` 和 `B` 是类型，则 `B/A`（读作“B over A”）和 `A\B`（读作“A under B”）也是类型。不妨把 `B/A` 和 `A\B` 看作分数，分子是 `B`，分母是 `A`。这种直观可以追溯到 Ajdukiewicz；Bar-Hillel 把分数线斜了过来，使分数的“乘法”不对称，因而适合描述词序固定的语言的文法。

  严格地说，LA 不是单个演算，而是一族演算，以基本类型和词典（见下文）为参数。为了（一个片段的）英语文法，我们选 `n`、`np` 和 `s` 作基本类型。为方便起见，我们用 `vp` 作 `np\s` 的简写，`tv` 作 `vp/np` 的简写，`adj` 作 `n/n` 的简写，`det` 作 `np/n` 的简写，`pp` 作 `n\n` 的简写，`rel` 作 `pp/(s/np)` 的简写。

/ 环境: 由类型和一个称为“标记”（mark）的特殊符号组成的非空序列；元变量 `Γ` 或 `Δ` 代表任意的环境。连接写作逗号：`Γ, Δ`。连接是结合的：`(A,B),C` 和 `A,(B,C)` 是同一个环境，因此不需要括号。环境中类型的次序是有意义的：`A,B` 和 `B,A` 不同。我们用 `*` 表示一个或多个连续标记组成的序列；不妨滥用一下记号，把 `*` 也叫作“标记”。

/ 判断: 一个环境和一个类型组成的对，写作 `Γ |- A`。（有人也许会把它叫作相继式；但要注意，LA 基于自然演绎，而不是相继式演算。）从直观上（或者从逻辑上）说，`Γ |- A` 的意思是：根据 `Γ` 中的假设，公式 `A` 成立／有依据。也可以把判断读作一个“未约分的分数”，`A` 是分子，`Γ` 是分母。判断通常有名字，名字写在判断旁边的括号里，见下文。

/ 公理: 一开始就假定成立的那组判断。公理分两部分。第一部分是公理 `A |- A`，称为 (Var)。它其实是一个公理模式，对每个具体的类型 `A` 代表一组判断。第二部分是词典：一组有名字的判断，形如 `* |- A`。下面是一些例子：

  ```
  * |- np  (john)             * |- n   (book)    * |- det (the)
  * |- vp  (vanished)         * |- tv  (read)    * |- rel (that)
  ```

/ 演绎规则: 推导判断的四条规则。LA 是自然演绎的一种形式，所以它的规则就是公式联结词（即左右斜线）的消去规则和引入规则。

  ```
   Δ |- B/A    Γ |- A                Γ,A |- B
  --------------------  (/e)       ----------- (/i)
        Δ,Γ |- B                     Γ |- B/A

   Γ |- A    Δ |- A\B                A,Γ |- B
  --------------------  (\e)       ----------- (\i)
        Γ,Δ |- B                     Γ |- A\B
  ```

  从逻辑上说，如果把斜线看作蕴涵，消去规则就是肯定前件规则。例如，(/e) 是说：若公式 `B/A` 由 `Δ` 得到依据，而且 `A` 由 `Γ` 得到依据，那么 `B` 由 `Δ` 和 `Γ`（按这个次序）得到依据。规则中前件的次序也很重要。

  也可以用算术来读这些规则。消去规则讲的是乘法。例如，(/e) 是说：分子为 `B/A`（它本身也是一个分数）、分母为 `Δ` 的分数，乘以分子为 `A`、分母为 `Γ` 的分数，得到分子为 `B`、分母为 `Δ,Γ` 的分数——就和小学里的分数乘法一样，只是要留心次序。引入规则讲的是除法：分子分母同时除以同一个“数”。

/ 推导: 如果一个判断是公理，或者是对（先前）已推导的判断应用一条演绎规则得到的，就称它为已推导的判断。从公理推导出这个判断所用的规则，可以画成一棵树——推导树，或者简称推导——以推导出的判断为根，以公理为叶子。下面是 `* |- s` 的一棵推导树的例子。（后面还会看到一个更有意思的推导。）

  ```
                                * |- det (the)  * |- n (book)
                                -----------------------------(/e)
                 * |- tv (read)            * |- np
                 --------------------------------------------(/e)
  * |- np (john)                   * |- vp
  -----------------------------------------------------------(\e)
                            * |- s
  ```

/ 边缘（fringe）: 若 `t` 是一个推导（树），它的边缘就是一串单词，这些单词是在推导中出现的公理的名字。边缘的归纳定义如下：

  - 若 `t` 是名为 `w` 的公理，它的边缘是 `w`；
  - 若 `t` 是 Var 公理 `A |- A`，它的边缘是空串；
  - 若 `t` 的最后一条规则是引入规则，前提为 `t1`，则 `t` 的边缘就是 `t1` 的边缘；
  - 若 `t` 的最后一条规则是消去规则，前提为 `t1` 和 `t2`，则 `t` 的边缘是 `t1` 与 `t2` 的边缘连接而成的串。

LA 也可以看作一种文法。回想一下，文法是对一种语言的描述，即对一个有穷串（常称为句子）的集合的描述，这些串由一个固定的有穷“单词”集合（即所谓字母表）构成。句子通常加上双引号显示，单词之间以空白分隔。LA 的字母表就是它的词典判断的名字。一个句子被 LA 识别／生成，当且仅当存在一个以这个句子为边缘的 `* |- As` 的推导。这里 `As` 是指定的所谓“初始类型”，通常就是 `s`。例如，前面展示的那个 LA 推导例子说明，串 `"john read the book"` 是 LA 的句子。

和其他 Lambek 文法一样，LA 是“词汇化的”：各种 LA 文法共用同样四条演绎规则。因此，某种 LA 语言的文法结构，编码在词典判断的类型之中。

=== 参考文献

#link("https://okmij.org/ftp/gengo/index.html#LGCFG")[Lambek Grammars are strongly equivalent to Context Free Grammars, for all practical purposes]（已收入本文集的《自然语言语义学》） \
这篇论文提出了 LA，并证明了它与 LG 强等价，还有其他结果。全部细节请见这篇论文。

== 把 LA 推导看作代数

现在我们说明怎样把 LA 推导树看作一个代数。这有助于把 LA 和上下文无关文法（CFG）联系起来，并把它实现成嵌入式 DSL。

前面已经看过一棵 LA 推导树的例子。下面这棵更有意思，含有假设推理和一条引入规则。它是 `* |- s` 的推导，边缘是 `"the book that john read vanished"`。

// 这棵推导树宽 107 个字符，缩小字号以免折行。
#[#set text(size: 0.76em)
```
                                                            * |- tv (read)  np |- np
                                                            ------------------------(/e)
                                             * |- np (john)        *,np |- vp
                                             ---------------------------------------(\e)
                                                            *,np |- s
                                             ---------------------------------------(/i)
                             * |- rel (that)                * |- s/np
                             -------------------------------------------------------(/e)
               * |- n (book)                         * |- pp
               ---------------------------------------------------------------------(\e)
* |- det (the)                                * |- n
------------------------------------------------------------------------------------(/e)
                                      * |- np                                        * |- vp (vanished)
-------------------------------------------------------------------------------------------------------(\e)
                                                * |- s
```
]

和任何推导树一样，它是对已推导的判断应用演绎规则构造出来的，每个已推导的判断各自带着自己的推导树。例如，顶部推导 `*,np |- s` 的那根树枝，是由 `* |- np (john)`（一片叶子）和 `*,np |- vp`（一棵高为二的树），用规则 `(\e)` 构造出来的，规则中的变量 `A`、`B`、`Γ` 和 `Δ` 作了特定的实例化。规则的这个实例（为了便于指称，我们叫它 `ehvp`）可以看作树上的一个运算：它接受任意一棵推导判断 `* |- np` 的树和任意一棵推导判断 `*,np |- vp` 的树，产生一棵推导 `*,np |- s` 的树。于是，树的集合加上这样的运算，就是一个代数。它是一个多类别代数：树按它们所推导的判断分组；已推导的判断因而就是它的推导树的“类别”。本节和前一节构造例子中的树所用的运算，汇集在下表中：

```
john     : <*;np>            evp  : <*;np>   -> <*;vp>    ->  <*;s>
book     : <*;n>             enn  : <*;n>    -> <*;pp>    ->  <*;n>
the      : <*;det>           edp  : <*;det>  -> <*;n>     ->  <*;np>
vanished : <*;vp>            etv  : <*;tv>   -> <*;np>    ->  <*;vp>
read     : <*;tv>            ehtv : <*;tv>   -> <np;np>   ->  <*,np;vp>
that     : <*;rel>           hnp  : <np;np>
                             ehvp : <*;np>   -> <*,np;vp> -> <*,np;s>
                             irnp : <*,np;s> -> <*,s/np>
                             erel : <*;rel>  -> <*;s/np>  -> <*;pp>
```

这张表——或者说“签名”——列出了运算的名字，以及参数和结果的类别。前面说过，我们这个代数的类别是已推导的判断 `Γ |- A`，这里写成更紧凑的形式 `<Γ;A>`。于是，前面的 `ehvp` 就是作用于类别 `<*;np>` 和 `<*,np;vp>` 的二元运算，结果的类别是 `<*,np;s>`。表的第一列是零元运算（常量），也就是原原本本的 LA 词典。

以推导树为载体、带有上述运算的代数，我们称为 ALD1。数字 1 指的是：任何判断的环境中至多含一个假设（即所谓“hyp-rank”）。ALD1 是上述签名的初始代数。虽然它的运算和常量只有十来个，推导树却有无穷多棵。所以，作为文法，ALD1 描述的是一种无穷的语言（尽管不怎么有趣）。ALD1 确实可以看作一种文法：上面的签名甚至看上去就像 CFG（只是产生式写得有点怪，是倒过来的）；常量是终结符，类别是非终结符。与 CFG 之间更确切、更形式的联系，论文里有阐明。

把 LA 看作代数，立刻就能用 tagless-final 风格把它实现成嵌入式 DSL。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/Algebra.html")[Introduction to Algebras]（已收入本文集的《代数》）

== 嵌入 OCaml

把 LA 推导看作代数，就得到了一种嵌入它的方法，也就是把它实现成嵌入式 DSL 的方法。

最简单的嵌入，是把 ALD1 这样的代数的运算实现成宿主语言（OCaml）的函数。这样，边缘为 `"the book that john read vanished"` 的 `* |- s` 推导树，就可以紧凑地表示成一个 OCaml 表达式

```ocaml
evp (edp the (enn book (erel that (irnp (ehvp john (ehtv read hnp)))))) vanished
```

这个表达式通过类型检查，就说明推导有效。对表达式求值，视具体的实现而定，打印出边缘或 LaTeX 代码，等等。这种嵌入虽然满足了许多要求，用起来却不方便：运算很多，难以记住。要把判断 `* |- tv` 和 `* |- np` 的树组合起来，该用哪个运算？

要是计算机能告诉我们就好了。毕竟，运算的名字由它所作用的树的类别唯一确定。于是下一步就是设法在 OCaml 中表示类别（即判断），并实现按类别查找运算名字的功能。在 OCaml 这样有多态和 Hindley–Milner 类型推断的宿主语言里，还可以做得更好：用运算模式（多态函数）代替具体的运算，让类型推断按需把它们实例化。几乎可以一路退回到那四条通用的演绎规则——但还差一点。环境的连接需要类型层面的程序设计，而 OCaml 没有这个能力（况且类型层面的程序设计本来就很脆弱）。因此，我们的 DSL 要求用户针对具体的环境，手工把演绎规则实例化。

有一种重要的特殊情形，碰巧也最常见：消去规则不是应用于两个 `(Var)` 公理。也就是说，如果消去规则的一个前件判断是 `(Var)`，另一个就必须是推导中至少含一条词典公理的判断。顺便一提，这种情形包含了所有 hyp-rank 为 1 的文法。在这种特殊情形下，每条消去规则只需要三个实例：第一个前件是 `(Var)` 公理的情形，第二个前件是 `(Var)` 公理的情形，以及其他一切前件的一般情形。下面就用例子来讲解这些规则。

=== 参考文献

#link("https://okmij.org/ftp/gengo/LambekA/nltypes.ml")[`nltypes.ml`]（6K） \
#link("https://okmij.org/ftp/gengo/LambekA/lambek_LA.ml")[`lambek_LA.ml`]（7K） \
#link("https://okmij.org/ftp/gengo/LambekA/lambek_show.ml")[`lambek_show.ml`]（2K） \
#link("https://okmij.org/ftp/gengo/LambekA/lambek_tree_ASCII.ml")[`lambek_tree_ASCII.ml`]（7K） \
#link("https://okmij.org/ftp/gengo/LambekA/Makefile")[`Makefile`]（\<1K） \
完整的 OCaml 代码。库的构建方法见 Makefile

== 工具使用示例

作为 Lambek 文法嵌入式 DSL 的简短教程，我们展示几个有代表性的例子，构造语法推导，从最基本的一直到右节点提升和非成分并列。

这个 DSL 可以借助 OCaml 解释器交互地使用。启动 OCaml 顶层、（用 `init.ml` 文件）加载库之后，我们输入第一个推导：

```ocaml
module Ex0(S:LA) = struct
  open Common(S)
  let np1 = the / (tall / boy)
end
```

推导其实就是 `the / (tall / boy)`：`the`、`tall` 和 `boy` 是词典公理，斜线代表 `(/e)` 规则（通用的版本）。OCaml 的 let 表达式给这个推导起名为 `np1`，以便后面引用。其余的东西是样板代码，但愿不太烦人。OCaml 顶层的回应是：

```ocaml
module Ex0 :
  functor (S : Lambek_LA.LA) ->
    sig val np1 : (unit * unit, np) S.repr end
```

它显示出 `np1` 推导出的（推断得到的）判断：`* |- np`（标记在 OCaml 中表示成 `unit*unit`）。一般地，`('e,'a) S.repr` 是表示判断 `'e |- 'a` 的推导的 OCaml 类型。

刚输入并检查过的推导，可以在其他推导中重用：

```ocaml
module Ex1(S:LA) = struct
  open Common(S)
  include Ex0(S)
  let sen1 = john @% (saw / np1)
end
```

这里 `@%` 是代表 `(\e)` 规则的中缀运算。先前的 `np1` 成了更大的推导 `sen1` 的一部分。OCaml 的回应是：

```ocaml
module Ex1 :
  functor (S : Lambek_LA.LA) ->
    sig
      val np1 : (unit * unit, np) S.repr
      val sen1 : (unit * unit, s) S.repr
    end
```

可见 `sen1` 是 `* |- s` 的推导。如果我们犯了错：

```ocaml
module Ex1(S:LA) = struct
  open Common(S)
  include Ex0(S)
  let sen1 = john / (saw / np1)
end
```

OCaml 就报出类型错误：

```
Line 4, characters 13-17:
4 |   let sen1 = john / (saw / np1)
                 ^^^^
Error: This expression has type (S.mark, np) S.repr
       but an expression was expected of type (S.mark, ('a, 'b) f) S.repr
       Type np is not compatible with type ('a, 'b) f
```

这里 `mark` 显示为 `S.mark`（它是 `unit*unit` 的别名）；`('a, 'b) f` 表示前斜线类型 `'a` over `'b`。（后斜线类型写作 `('a,'b) b`。）错误信息是说，在上面的表达式中，`john` 本应具有前斜线类型，而不是 `np`。

检查推导的有效性（以及推断类型），只是这个 DSL 的功能之一。我们还可以显示推导的边缘（OCaml 的回应是缩进的那一行）：

```ocaml
let module M = Ex1(Fringe) in M.sen1
  - : string = "john saw the tall boy"
```

以及推导树本身

```
let module M = Ex1(ShowDerivASCII) in ShowDerivASCII.print @@ M.sen1
                                            * |- adj (tall)  * |- n (boy)
                                            -----------------------------(/e)
                             * |- det (the)            * |- n
                             --------------------------------------------(/e)
               * |- tv (saw)                   * |- np
               ----------------------------------------------------------(/e)
* |- np (john)                          * |- vp
-------------------------------------------------------------------------(\e)
                                 * |- s
```

本页的第一个推导例子就是这样打印出来的。第二个贯穿全文的例子“the book that john read vanished”，用下面的推导表示

```ocaml
module PaperEx(S:LA) = struct
  open Common(S)
  let john_read_ = ir (john @% (efr read np))
  let ex = (the / (book @% (that / john_read_))) @% vanished
end
```

为清楚起见，它是分部分构造的。首先是从句 `"john read _"`，用假设推理推导出来：`efr` 是 `(/e)` 规则的一个实例，其右参数判断是类型 `np` 的假设（即 `(Var)` 公理）。运算 `ir` 是引入规则，解除最右边的假设。子推导 `john_read_` 随后用在一个更大但更简单的推导中。我们可以计算并确认这个推导的边缘，也可以把它显示成一棵树（就是本页前面展示的那棵）。

更有意思的是右节点提升：`"john loves and bill hates mary"`。它也是分部分构造的：输入一个子推导，让它通过检查，确认它产出的串，然后重用：

```ocaml
module ExRNR(S:LA) = struct
  open Common(S)

  let john_loves = ir (john @% efr loves np)
  let bill_hates = ir (bill @% efr hates np)
  let and_bh = and_ (s // np) / bill_hates
  let jl_and_bh = john_loves @% and_bh
  let sen = jl_and_bh / mary
end
```

并列连词 `and_` 是多态的，所以它接受所并列的小句的类型作参数，这里是 `s/np`（在 OCaml 中表示为 `s // np`）。

更复杂的非成分并列例子 `"john gave the present to mary on Thursday and to bill on Friday"`，分析起来也类似：

```ocaml
module ExNCoord(S:LA) = struct
  open Common(S)

  let maryTh = il ((efl (vp // pp) (toP / mary)) @% onThursday)
  let billFr = il ((efl (vp // pp) (toP / bill)) @% onFriday)
  let mtbf  = maryTh @% (and_ (some @%% vp) / billFr)
  let sen = john @% ((giveTo / (the / present)) @% mtbf)
end
```

借助这个 DSL 的通用接口，还可以证明定理，比如提升规则的可容许性，见完整的代码。

=== 参考文献

#link("https://okmij.org/ftp/gengo/LambekA/examples.ml")[`examples.ml`]（4K） \
示例的完整代码

#link("https://okmij.org/ftp/gengo/LambekA/init.ml")[`init.ml`]（\<1K） \
在 OCaml 解释器中加载库的初始化文件
