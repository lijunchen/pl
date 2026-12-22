#import "../common.typ": *

= 高性能计算中的程序生成 <oleg-hpc>

#note[原文：#link("https://okmij.org/ftp/meta-programming/HPC.html")[Program Generation for High-Performance Computing]，作者最后更新于 2026 年 1 月 1 日。]

- #link("https://okmij.org/ftp/Streams.html#sdr-bench")[从声明式的流水线到可移植的高性能]（已收入本文集的《流与增量处理》）：足以实时接收调频广播
- #link("https://okmij.org/ftp/meta-programming/tutorial/")[兼顾抽象与高性能：MetaOCaml 的做法]（已收入本文集）
- #link("https://okmij.org/ftp/meta-programming/tutorial/daxpy.html")[几经周折优化 AXPY]（已收入本文集）
- #link("https://okmij.org/ftp/NumMath.html#FFT-generation")[生成最优的 FFT 代码，揭示 FFTW 与分裂基算法的联系]（已收入本文集的《数值数学与科学计算》）
- #link("https://okmij.org/ftp/Algorithms/map-monoid-reduce.html#nga.gen")[为嵌套的分组与聚合生成并行的 map-reduce]（已收入本文集的《幺半群与并行之乐》）
- 沟通分阶段程序设计语言的理论与高性能计算的实践
- 分阶段与高性能计算：理论与实践
- 给生成式程序设计的湘南挑战
- 有把握地生成最优代码
- 用函子和单子做多阶段程序设计：消除泛型代码的抽象开销
- 寻找一个程序生成器，实现高性能计算中的通用变换
- 生成最优的模板计算代码
- 自己动手做领域专用的优化编译器

== 寻找一个程序生成器，实现高性能计算中的通用变换

在高性能应用中，编译器优化出来的代码质量远不及优化专家和领域专家手工所能达到的。乍看起来也许有些出人意料，这个性能差距随时间推移一直在扩大。原因是微处理器和存储器体系结构变得极其复杂，加之流行的程序设计语言和程序设计风格的抽象层次也越来越高。本文探讨介乎两者之间的办法：让计算密集的应用适应目标体系结构，既不全自动，也不全靠手工。我们模仿优化实际代码时有用的种种复杂的变换序列，借以说明，要为高性能应用实现考虑到体系结构的优化，生成式程序设计是个切实可行的办法。

这项工作探讨生成式程序设计语言和技术能给高性能计算专家带来什么。我们表明，在一个类型安全、纯生成式的框架中，可以实现针对特定体系结构的复杂优化。把高级的、多阶段求值的语言 MetaOCaml 和低层代码生成技术细心地结合起来，可以达到峰值性能。不过，我们的结果也表明，用生成式方法来做高性能计算，在提高生产率和重用方面，也有技术上要留心的地方和实现上的障碍。我们叙述这些困难，并指出隐藏或克服它们的种种办法，从抽象语法，直到生成代码生成器的异质生成器，后者把高级的、类型安全的多阶段程序设计与生成命令式代码的后端结合起来。

与 Albert Cohen、Sébastien Donadio、María Jesús Garzarán、Christoph Armin Herrmann 和 David A. Padua 的合作成果。

=== 版本

当前版本为 2006 年 9 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/SCP-search.pdf")[`SCP-search.pdf`]（511K） \
Science of Computer Programming, Volume 62, Issue 1, September 2006, pp. 25--46 \
#link("http://doi.org/10.1016/j.scico.2005.10.013")[doi:10.1016/j.scico.2005.10.013]

== 用函子和单子做多阶段程序设计：消除泛型代码的抽象开销

我们用多阶段程序设计、单子和 OCaml 的高级模块系统，演示如何把泛型程序的抽象开销全部消掉，同时根本不用查看生成的代码。我们拿高斯消去这一族有代表性的符号算法和数值算法，把这一点演示得清清楚楚。我们的代码在很大程度上作了参数化——以运算的域、输入矩阵和置换矩阵的表示、是否跟踪行列式和秩、选主元的策略、结果类型等等为参数——却不付出任何运行时代价。由于代码一生成就恰到好处，事后不再改动，MetaOCaml 能保证生成的代码是良类型的。我们还演示了，即使要为临时变量生成名字，各个方面又相互“穿插”，仍然可以让种种抽象参数（方面）彼此正交，又可以组合。我们还说明怎样把某些领域专门知识编码进去，使“显然不对”的组合在生成时或更早就被拒绝，不必等到编译或运行生成的代码时才被拒绝。

与 Jacques Carette 的合作成果。

=== 版本

当前版本为 2008 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/SCP-metamonads.pdf")[`SCP-metamonads.pdf`]（311K） \
论文发表于 Science of Computer Programming, v76, N5, May 2011, pp. 349--375 \
#link("http://doi.org/10.1016/j.scico.2008.09.008")[doi:10.1016/j.scico.2008.09.008]

#link("http://www.cas.mcmaster.ca/~carette/metamonads/index.html") \
除了论文，这个网页还给出指向生成器代码的链接，以及指向所生成的高斯消去代码的链接。那些代码用各种选主元策略处理实数矩阵和整数矩阵。

#link("https://okmij.org/ftp/meta-programming/calculi.html#circle-shift")[Shifting the Stage: Staging with Delimited Control]（已收入本文集的《可靠的代码生成：定义、模型、挑战》） \
这篇 JFP 论文的第 5.2 节用生成特化的高斯消去代码这同一个例子，说明另一种在记法上更方便的办法：靠定界控制，不用单子。

== 有把握地生成最优代码

我们能不能一趟就生成#emph[最优]代码，不再作诸如公共子表达式消除这样的变换，代码一经生成，连看也不看一眼？下面两篇论文给出了肯定的回答。论文详细讨论了怎样为规模是 2 的幂的 FFT 生成直线式的 C、Fortran 等代码。论文表明，借助抽象解释，我们完全可以赶上著名的 FFTW 系统生成的代码的质量。第二篇论文演示了，我们为规模是 2 的幂的 FFT 生成的代码，浮点运算的次数与 FFTW 的小段代码（codelet）丝毫不差。与 FFTW 的一个重要区别是，我们不做任何内涵的代码分析——生成的代码是个黑盒，不能再对它作任何处理和操纵。不仅如此，生成的代码甚至连相等不相等都不能比。这些限制是为了保持关于生成的代码的一些很强的不变式，例如，生成的代码自动就是强类型的，不必再做类型检查。有了这些不变式，又不用对生成的低层代码作临时凑合的摆弄，我们对结果就大有把握了。

与 FFTW 不同，我们确切地知道，省下的运算是怎么省下的，具体哪些等价关系给代码带来了哪些改进。

论文论证了一个看法：“与其修补简单的生成器生成的结果，不如把心思用在写出更好的生成器上，这样做是有好处的。”

=== 参考文献

A Methodology for Generating Verified Combinatorial Circuits \
与 Kedar N. Swadi 和 Walid Taha 的合作成果。 \
Proc. of EMSOFT'04, the Fourth ACM International Conference on Embedded Software，2004 年 9 月 27--29 日，意大利比萨。ACM Press, pp. 249--258. #link("http://doi.org/10.1145/1017753.1017794")[doi:10.1145/1017753.1017794]

#link("https://okmij.org/ftp/NumMath.html#FFT-generation")[生成最优的 FFT 代码，揭示 FFTW 与分裂基算法的联系]（已收入本文集的《数值数学与科学计算》） \
在运算次数上与 FFTW 打个平手

== 沟通分阶段程序设计语言的理论与高性能计算的实践

这次以讨论为主的研讨会于 2012 年 5 月 19--22 日在日本神奈川县湘南国际村中心举行。会议的目的在于沟通程序设计语言（PL）的理论与高性能计算（HPC）的实践。讨论的题目是代码生成，或者叫#emph[分阶段]，这是元程序设计的一种形式。PL 和 HPC 两个圈子都已认识到代码生成的重要性。PL 理论家普遍认为，要让模块化的软件和表达力强的语言跑得快，首选的办法是分阶段。HPC 实践者则普遍认为，要让高性能软件能重用、易维护，首选的办法是分阶段。理论和实践这样汇合，给了我们一个难得的机会，把 PL 研究者和可能用得上他们的工作成果的人聚到了一起。

PL 和 HPC 研究者眼下都特别感兴趣的一个问题，是怎样用#emph[领域专用语言]（DSL）来刻画一个应用领域里反复出现的代码生成、变换和优化的模式与技巧，并使之自动化。例如，HPC 已经创造出一些表达力强的 DSL，也从中得到了好处，像 OpenMP 指示、SPIRAL 的信号处理语言，以及模板计算和区域分解的专用语言。此外，分阶段给出精确的静态保证，确保生成的代码正确，因而有助于构建高效而又富于表达力的 DSL。

可惜，研究分阶段的 PL 学者和 HPC 实践者之间的沟通还大有改进的余地。一方面，HPC 实践者往往不知道 PL 研究能提供些什么。比方说，今天的分阶段技术不但能确保生成的代码顺利编译通过，还能消除矩阵维数不相配这类常见的问题。分阶段程序设计在开发的早期就能发现和预防这些问题，用户因而不必为了查编译错误，而在生成的一大堆晦涩难懂的代码中苦苦搜寻，也不必等着昂贵的试算给出可疑的结果。另一方面，PL 研究者往往也不知道，写代码生成器的 HPC 实践者对这项或那项理论进展或实际好处到底有多看重——换句话说，HPC 的愿望清单按重要性是怎样排的。

这次研讨会想征集和讨论在 HPC 中有保证地生成代码的实际应用，用它们来推动 PL 中关于元程序设计的研究。参加研讨会的有三类人：PL 理论家、HPC 研究者，以及来往于 PL 和 HPC 之间的人（也就是和 HPC 专业人员一道工作，把 PL 理论的见解用到 HPC 实践中去的人）。研讨会让 PL 理论家和分阶段的理论家知道 HPC 实践到底需要什么，这对他们有好处。HPC 实践者也可能有所收获，比如学到新的办法来理解和组织他们已经在写、在用的代码生成器。为了增进彼此的了解，我们在会上特别看重的是能引出问题的报告，而不光是提供答案的报告。

研讨会是与单中杰（Chung-chieh Shan）和 Yukiyoshi Kameyama 一起组织的。湘南系列研讨会由日本国立信息学研究所（NII）资助。

=== 参考文献

#link("https://shonan.nii.ac.jp/seminar/019/") \
#link("https://shonan.nii.ac.jp/seminars/019/") \
研讨会的网页

#link("https://okmij.org/ftp/meta-programming/shonan1-report.pdf")[`shonan1-report.pdf`]（73K） \
最终报告 \
报告中最有意思的部分之一是“Tangible Outcomes”（实实在在的成果）一节。其中最重要的是#emph[湘南挑战]，一组有代表性的 HPC 例子。在这些例子里，分阶段有望帮助我们生成更易维护的代码，让领域专家在更高的抽象层次上作修改。

后文“给生成式程序设计的湘南挑战”一节

== 分阶段与高性能计算：理论与实践

第二次关于高性能计算和分阶段的会议于 2014 年 5 月 27--30 日在日本神奈川县湘南国际村中心举行。它是 2012 年 5 月那次会议（第 19 届湘南研讨会）“沟通分阶段程序设计语言的理论与高性能计算的实践”的后续。在第一次会议上，分阶段程序设计语言的研究者向高性能计算（HPC）专家了解 HPC 中的问题。自那以后，部分得益于会上提出的湘南挑战，分阶段程序设计语言的理论和工具已经发展到有可能在 HPC 实践中派上用场的地步。这次后续会议检验了它们是否已经堪用，又定下了下一步的目标。分阶段程序设计的研究者有机会在此介绍自己的进展，HPC 实践者则来评价这些进展，从而促成双方在实际应用上的合作。

在 HPC 界，人们普遍承认，要解决高性能与可移植性、可维护性之间的矛盾，首选的办法是生成式程序设计，特别是#emph[分阶段]这一形式。就其一般形式而言，分阶段是一种实现高效领域专用语言（DSL）的技术，让 HPC 专家能方便地表达各自领域的专门知识和优化的启发式办法。然而，当前分阶段研究的成果和工具，在 HPC 界用得很少。部分原因是 HPC 实践者不知道分阶段的进展，分阶段的研究者也同样不清楚 HPC 实践者真正需要什么。第一次湘南会议把 HPC 实践者和程序设计语言（PL）研究者聚到一起，就是要打破这道彼此不了解的障碍。会议想征集和讨论在 HPC 中有保证地生成代码的实际应用，用它们来推动 PL 中关于元程序设计的研究。

第一次湘南会议达到了目的。会上拟定了一组基准问题，都是有代表性的 HPC 例子。在这些例子里，分阶段有望帮助我们生成更易维护的代码，让领域专家在更高的抽象层次上作修改。大家给这组问题起了个名字，叫“湘南挑战”。

湘南挑战大大推动了分阶段的研究与开发，带来了基于分阶段的可扩展编译器（Rompf 等，POPL 2013），也带来了 MetaOCaml 的复兴（ML 2013，FLOPS 2014）。对湘南挑战的应答，见综述论文（Aktemur 等，PEPM 2013）、Rompf 等的论文（POPL 2013），以及 APLAS 2012 上的海报。2013 年在 PLDI、ECOOP 和 ICFP/CUFP 这几场一流的 PL 会议上讲授的分阶段教程，都讨论了湘南挑战中的问题（具体说，是隐马尔可夫模型这个基准问题）。

这次后续会议的用意，是向当初提出挑战的 HPC 实践者报告分阶段的进展，评估开发出来的工具现在已经能在多大程度上满足 HPC 实践的需要，还有什么事要做。

和上次一样，参加研讨会的有三类人：PL 理论家、HPC 研究者，以及来往于 PL 和 HPC 之间的人（也就是和 HPC 专业人员一道工作，把 PL 理论的见解用到 HPC 实践中去的人）。为了增进彼此的了解，我们给讨论留出了大量时间。我们着重安排了教程、集思广益和工作小组讨论，不光是一般会议上那样的报告。

研讨会是与 Yukiyoshi Kameyama 和 Jeremy Siek 一起组织的。湘南系列研讨会由日本国立信息学研究所（NII）资助。

=== 参考文献

#link("http://shonan.nii.ac.jp/seminar/056/") \
研讨会的网页

#link("https://okmij.org/ftp/meta-programming/shonan2-report.pdf")[`shonan2-report.pdf`]（126K） \
最终报告

前面“沟通分阶段程序设计语言的理论与高性能计算的实践”一节 \
第一次湘南会议

== 给生成式程序设计的湘南挑战

生成式程序设计的诱人之处是“用抽象而无愧于心”（Ken Kennedy 造的说法）：写高级代码和写高性能代码之间，那个恼人的取舍可以不必做了。生成式程序设计还有望把高性能计算（HPC）专家用的领域专门知识和启发式办法形式化地刻画出来。这些许诺，我们已经兑现了多少？为了衡量进展，最近那次“沟通分阶段程序设计语言的理论与高性能计算的实践”的湘南会议提议采用一组基准问题，名为“湘南挑战”。

湘南挑战收集的是 HPC 专家和领域专家提出的一些干净利落的问题。它们都有已知的高效实现，写起来和改起来却很费事。挑战就在于，从问题的高层规约生成一个同样高效的实现，做同样的优化，但要自动做。应该很容易就能调整优化和规约，又仍旧能对生成的代码有把握。

我们介绍最初的一组基准问题，给出其中两个问题的三种解法。我们希望湘南挑战能让大家看清眼下分阶段能做到什么地步，推动分阶段的理论和技术，正如 POPLmark 挑战之于元理论的机械化一样。由于每个湘南挑战问题都是某个重要的 HPC 应用的内核，每种解法都能立即派上实际的用场。

本文与 Baris Aktemur、Yukiyoshi Kameyama 和单中杰（Chung-chieh Shan）合著。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/Shonan-challenge.pdf")[`Shonan-challenge.pdf`]（230K） \
论文发表于 Proceedings of the ACM SIGPLAN 2013 Workshop on Partial Evaluation and Program Manipulation, PEPM 2013（意大利罗马，2013 年 1 月 21--22 日），第 147--154 页。#link("http://doi.org/10.1145/2426890.2426917")[doi:10.1145/2426890.2426917]

#link("http://groups.google.com/group/stagedhpc") \
#link("https://github.com/StagedHPC/shonan-challenge") \
湘南挑战的邮件列表（Google 网上论坛）与 GitHub 仓库。列表是开放的，欢迎申请订阅。

#link("https://okmij.org/ftp/meta-programming/tutorial/index.html")[MetaOCaml 教程一书介绍了两道湘南挑战题的解法]（已收入本文集的《兼顾抽象与高性能：MetaOCaml 的做法》）

== 自己动手做领域专用的优化编译器

本文记录了我在 2006 年 10 月 IFIP 程序生成工作组（WG 2.11）会议上作的一次简短报告。报告讲的是一次优化编译 DSL 的小实验，看来还算成功。目标是对用 OCaml 写的一个教科书上的算法作领域专用的优化（如循环展开、状态传递变换、记忆化）。策略用 MetaOCaml 写。所以，代码和策略都是有类型的。类型系统挡住了显然不成话的东西，静态地保证优化结果是良类型的。输出可以是优化过的 OCaml，也可以（用外包的办法）是 C 或 Fortran。关键的想法是把 MetaOCaml 和 camlp4 结合起来。代码生成和编写策略交给 MetaOCaml。camlp4 的语法扩展把一块 OCaml 代码变成一棵有类型的 AST，普通用户接下来就能用策略#emph[很容易地]（重新）解释它。

到 2006 年作报告时，这个课题已经搁下一年了。在这里叙述一下，纯粹是为了留个记录。从那些旧代码中能认出 tagless-final 方法的萌芽。事实上，第一个 tagless-final 解释器写在一封题为“Tagless staged interpreter in 5 definitions”的电子邮件里，是我从 WG 2.11 会议回来以后，2006 年 11 月 3 日发的。说来也怪，当时我没有看出二者的联系。从 WG 2.11 的报告里，还可以看出 Scala-Virtualized 和 Lightweight Modular Staging（LMS）的先声。

WG 2.11 报告里贯穿始终的例子是两个序列的卷积。下面是教科书上的算法，用一种看上去像 OCaml 的东西写的。

```ocaml
    let dot1 = funM ENVID n a1 a2 ->
      let sum = ref 0.0 in
      for i = 0 to (n-1) do
        sum := !sum +. a1.(i) *. a2.(n-i-1)
      done;
      !sum
```

把那个怪模怪样的 `funM ENVID` 换成一个 `fun`，就得到了真正的 OCaml 代码，可以照样求值。不过，照现在的写法，`dot1` 生成的是代码，形式是 MetaOCaml 的引用（括号）：

```ocaml
    val dot1 : ('a, int -> float array -> float array -> float) code =
      .<fun n_3 -> fun a1_4 -> fun a2_5 ->
         let sum_6 = (ref 0.0) in
         for i_7 = 0 to (n_3 - 1) do
          let i_8 = i_7 in
          (sum_6 := ((! sum_6) +. (a1_4.(i_8) *. a2_5.((n_3 - i_8) - 1))))
         done;
         (! sum_6)>.
```

生成的代码重现了我们一开始写的东西，不过括号多了，标识符也不那么好认了。

`dot1` 里那个惹人好奇的 `ENVID`，其实平淡无奇：

```ocaml
    module ENVID = struct
     type 'v m   = 'v
     let retS x = x  let retL x = x  let ret x  = x
     let bind m f = f m   let run x = x
     let app f x = .<.~f .~x>.
     let ( + ) x y = .<Pervasives.( + ) .~x .~y>.
     let ( +.) x y = .<Pervasives.( +.) .~x .~y>.
     ...
     let fif c t e = .<if .~c then .~t else .~e>.
     let fseq e1 e2 = .<begin .~e1; .~e2 end>.
     let ffor f e1 e2 body =
       if f then .<for i = .~e1 to .~e2 do .~(body .<i>.) done>.
            else .<for i = .~e1 downto .~e2 do .~(body .<i>.) done>.
     let ref e = .<ref .~e>.
     let fass e1 e2 = .<(.~e1) := (.~e2)>.
     let ( ! ) e = .<! (.~e) >.
     let aref e1 e2 = .<(.~e1).(.~e2)>.
     let ym fc = .<let rec ym f x = f (ym f) x in ym .~fc>.
    end
```

它定义了生成代码的组合子，例如构造函数应用的 `app`，或者生成 for 循环的 `ffor`。`ENVID` 是优化的出发点，优化就是把 `ENVID` 中的一些生成器换成做优化的生成器。

现在来演示部分展开循环这个优化。先引入完全展开循环的组合子：

```ocaml
    let rec full_unroll lb ub body =
      if lb = ub then body lb
      else if lb < ub then .<begin .~(body lb);
                              .~(full_unroll (lb+1) ub body) end>.
      else .< () >.
```

例如，

```ocaml
    .<let r = ref 0 in
      .~(full_unroll 1 3 (fun i ->
          .<r := !r + i>.))>.
```

生成的代码如下：

```ocaml
    .<let r_1 = ref 0 in
      r_1 := ((! r_1) + 1); r_1 := ((! r_1) + 2); r_1 := ((! r_1) + 3)>.
```

按给定的倍数部分展开循环，可以用完全展开写出来：

```ocaml
    let partial_unroll factor e1 e2 body =
       .<let lb = .~e1 and ub = .~e2 in
         let ntimes = (ub-lb+1)/factor in
         begin
           for ii = 0 to ntimes-1 do
             .~(full_unroll 0 (factor-1)
                  (fun i -> body .< ii*factor+lb +  i >.))
           done;
           for i = ntimes*factor+lb to ub do .~(body .<i>.) done
         end>.
```

为了应用这个策略，我们定义 `ENVPU`。它和 `ENVID` 一样，只是它的 `ffor` 生成的是部分展开的循环。

```ocaml
    module ENVPU(N : sig val unroll_factor : int end) = struct
     include ENVID
     let ffor true e1 e2 body =
        partial_unroll N.unroll_factor e1 e2 body
    end
    module ENVPU2 = ENVPU(struct let unroll_factor = 2 end)
```

在 `dot1` 里用刚定义的 `ENVPU2` 代替 `ENVID`：

```ocaml
    let dotu = funM ENVPU2 n a1 a2 ->
      let sum = ref 0.0 in
      for i = 0 to (n-1) do
        sum := !sum +. a1.(i) *. a2.(n-i-1)
      done;
      !sum
```

生成的代码中，for 循环按两倍展开：

```ocaml
    .<fun n_3 -> fun a1_4 -> fun a2_5 ->
       let sum_6 = (ref 0.0) in
       let lb_7 = 0
       and ub_8 = (n_3 - 1) in
       let ntimes_9 = (((ub_8 - lb_7) + 1) / 2) in
       for ii_12 = 0 to (ntimes_9 - 1) do
        let i_14 = (((ii_12 * 2) + lb_7) + 0) in
        (sum_6 := ((! sum_6) +. (a1_4.(i_14) *. a2_5.((n_3 - i_14) - 1))));
        let i_13 = (((ii_12 * 2) + lb_7) + 1) in
        (sum_6 := ((! sum_6) +. (a1_4.(i_13) *. a2_5.((n_3 - i_13) - 1))))
       done;
       for i_10 = ((ntimes_9 * 2) + lb_7) to ub_8 do
        let i_11 = i_10 in
        (sum_6 := ((! sum_6) +. (a1_4.(i_11) *. a2_5.((n_3 - i_11) - 1))))
       done;
       (! sum_6)>.
```

这段代码乱糟糟的，优化过的代码往往如此。要是用手写，那可真够麻烦的。

使我们能把 `dot1` 的 for 循环解释成优化过的、部分展开的循环的，是语法扩展 `funM`。它作了一个源到源的变换，把一块 OCaml 代码变成它的有类型的 AST，用今天的话说，就是 tagless-final 风格的 AST。例如，

```ocaml
    funM ENVID n a  ->
      let sum = ref 0 in
      for i = 0 to n do
        sum := !sum + a.(i)
      done;
      !sum
```

变成

```ocaml
    .<fun n a -> .~(ENV.run (
      ENV.bind (ENV.ref (ENV.retL 0)) (fun sum' ->
      .<let sum = .~sum' in .~(
      ENV.fseq
       (ENV.ffor true (ENV.retL 0) (ENV.retS .<n>.) (fun i' ->
         .<let i = .~i' in
           ENV.fass (ENV.retS .<sum>.)
                    (ENV.(+) (ENV.(!) (ENV.retS .<sum>.))
                             (ENV.aref (ENV.retS .<a>.) (ENV.retS .<i>.)))))
           (ENV.(!) (ENV.retS .<sum>.))))))
    >.
```

这就是送给 OCaml 编译器的代码。至于怎样解释 for 循环或 let 语句，就由 `ENV` 决定了。所以 `funM` 的用意是让用户给 OCaml 代码定义自己的解释——这些解释可以作代码分析，也可以把领域专用的优化结合进来。

可以改进的地方多得很。最明显的是把 `funM` 变成一个函子——更好的是变成一等函子。也就是说，给定有类型的 AST 的签名

```ocaml
    module type SYM = sig
     type 'a repr
     val int  : int  -> int repr
     val unit : unit -> unit repr
     val app  : ('a->'b) repr -> 'a repr -> 'b repr
     val lam  : ('a repr -> 'b repr) -> ('a->'b) repr
     val (+)  : int repr -> int repr -> int repr
     val (!)  : 'a ref repr -> 'a repr
     val ref  : 'a repr -> 'a ref repr
     val let_ : 'a repr -> ('a repr -> 'b repr) -> 'b repr
     val fseq : unit repr -> 'a repr -> 'a repr     (* 顺序执行 *)
     val ffor : bool -> int repr -> int repr ->
                (int repr -> unit repr) -> unit repr
     val aref : 'a array repr -> int repr -> 'a repr
     val fass : 'a ref repr -> 'a repr -> unit repr (* 赋值 *)
     val run  : 'a repr -> 'a code
    end
```

我们把下面这段源代码

```ocaml
    funM ENVID n a  ->
      let sum = ref 0 in
      for i = 0 to n do
        sum := !sum + a.(i)
      done;
      !sum
```

改写如下：

```ocaml
    fun (module S:SYM) -> let open S in run (
      lam (fun n -> lam (fun a ->
        let_ (ref (int 0)) (fun sum ->
          fseq
            (ffor true (int 0) n (fun i ->
              fass sum ((! sum) + aref a i)))
            (! sum)))))
```

这回的结果就真是 tagless-final 风格了，看上去也颇像“Scala-virtualized”。另一个明显的改进，是把语法扩展 `pa_lift` 改写成一个 `ppx` 源到源变换器。

2006 年那次会上，报告作完后，有两三个人对我说他们喜欢这个报告。其中一个人又说，他也许有兴趣在这方面合作。“可惜，”他说，“我的学生刚毕业，现在手头上没有别的人来做这件事。”故事到这里就完了。

=== 版本

当前版本为 2006 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/lift/pa_lift.ml")[`pa_lift.ml`]（6K） \
把 OCaml 代码解释成 tagless-final DSL 的老 camlp4 语法扩展

#link("https://okmij.org/ftp/meta-programming/lift/convolution.ml")[`convolution.ml`]（3K） \
文中所述卷积优化例子的代码

#link("https://okmij.org/ftp/meta-programming/lift/gib.ml")[`gib.ml`]（9K） \
优化 Gibonacci 例子的代码：状态传递变换和 continuation 传递变换的策略

#link("https://okmij.org/ftp/meta-programming/lift/tagless_final.ml")[`tagless_final.ml`]（5K） \
用 tagless-final 的说法，重新构造了 2006 年 WG 2.11 的报告

== 生成最优的模板计算代码

为数组计算生成内存带宽利用最优的代码，是湘南挑战的一个基准问题。这样的数组计算在偏微分方程（PDE）求解器和信号处理内核里很常见。提出这个挑战的是天体物理学家 Takayuki Muranushi，他的工作离不开在大得惊人的网格上解偏微分方程。本文应答这个挑战。我们为模板计算（stencil computation）开发了一门嵌入（Meta）OCaml 的领域专用语言（DSL）。生成的代码达到了手工优化的代码在带宽利用上的最优程度——用 `B/F` 比来衡量。手写的代码曾经在边界情形上出过问题，生成的代码却能正确处理。另一个困扰手写代码的问题是数组越界，生成的代码有保证不会越界。

这个模板计算的 EDSL，是把以前那些看上去纯属学术、毫无“用处”的工作——生成最优的 Gibonacci 代码、用定界控制做 `let` 插入——直截了当地应用了一下。关键在于把模板看作实际数组或虚拟数组的一个滑动窗口缓存。实现的过程表明，作用域挤出到底还是一个实际问题，研究怎样静态地防止它是有道理的。

高性能计算（HPC）的主要挑战是克服内存瓶颈，减少 CPU（本地节点）等数据的时间。CPU 和存储器子系统之间的速度差异常用所谓的 `B/F` 比来刻画：一次计算中从主存读出或向主存写入的字节数与执行的浮点运算次数之比。优化 HPC 代码的难处，是要降低 `B/F` 比，#emph[又要]减少所需的本地存储量。

信号处理或有限元算法常常可以表述成对移位后的数组逐元素做的计算。下面是挑战中贯穿始终的例子。

```
    w = a * S[1] a
    b = a - w + S[-1] w
```

这里 `a` 是全局输入数组，`b` 是全局输出数组，`w` 是工作数组。运算 `S[n]` 把作为参数的向量移动 `n` 个位置（`n` 为正时向左移）。向量上的所有算术运算（加、乘、减）都是逐元素做的。全局数组由整台超级计算机共享，或分布在整台超级计算机上；读写它们需要访问片外存储器或在节点之间通信。

暂且不管边界上的元素，朴素的实现用 OCaml 可以写成

```ocaml
    for i=0 to (n-2) do
      w.(i) <- a.(i) *. a.(i+1)
    done;
    for i=1 to (n-1) do
      b.(i) <- a.(i) -. w.(i) +. w.(i-1)
    done
```

假定 `w` 是一个本地数组，第一个循环从全局数组 `a` 读 `2*(n-1)` 个元素，做 `(n-1)` 次浮点乘法#footnote[译注　原文作“加法”，从上面的代码看应为乘法。]。第二个循环从 `a` 读 `n-1` 个元素，往 `b` 写 `n-1` 个元素，做 `2*(n-1)` 次浮点运算。浮点值占 8 字节时，`B/F` 比为 `32/3`。目前的超级计算机能维持的 `B/F` 大约是 1 到 2。因此，朴素实现在速度上会比峰值性能差一个数量级，因为全局存储器跟不上 CPU。慢下来的程度很可能还要更大，因为 `n` 很大时，本地存储器（缓存）里放不下数组 `w`。

数组计算结束后，输出数组 `b` 就成了下一个“时间步”的输入数组，计算继续。一次做两个时间步可以降低 `B/F` 比：

```
    w1 = a * S[1] a
    wm = a - w1 + S[-1] w1
    w2 = wm * S[1] wm
    b  = wm - w2 + S[-1] w2
```

朴素实现的 `B/F` 是 `32/6`——每访问一次全局存储器，做的浮点运算是原来的两倍。不过，这个实现所需的本地存储量也是原来的三倍。

我们生成的代码每次循环迭代只读一个、写一个浮点值，同时做 6 次浮点运算，`B/F = 16/6`——一个本地数组也不用。预期这段代码跑起来能接近超级计算机的峰值速度。

所附的代码分三步开发模板计算的 EDSL。先从朴素的实现开始，它会生成许多重复的数组访问。然后把数组访问的结果缓存在局部变量中。最后引入模板，把它当作一个滑动窗口缓存。举例来说，下面是双时间步计算的朴素生成器：

```ocaml
    let t21 max_bounded a b =
      forlooph 2 min_bounded max_bounded (
        let a = gref0 a in
        let w1 = a *@ ashift 1 a in
        let wm = a -@ w1 +@ ashift (-1) w1 in
        let w2 = wm *@ ashift 1 wm in
        b <-@ wm -@ w2 +@ ashift (-1) w2)
```

这里的 `*@`、`+@` 等等是数组上的逐元素运算，`ashift n` 就是数组移位 `S[n]`，`forlooph 2` 是把开头两次和末尾两次迭代展开的循环组合子。如果外缘（halo）的宽度小于 2，生成器就会报错，因为它无法确认数组下标都在界内——它这样判断是对的。这段 EDSL 代码看上去很像数学记法。

要生成最优代码，只消添上 `stencil_memo` 组合子：

```ocaml
    let t25 max_bounded a b =
      let p = new_prompt () and q = new_prompt () in
      push_prompt q (fun () ->
      forlooph 2 min_bounded max_bounded (with_body_prompt p (
        let a  = stencil_memo q p (gref0 a) in
        let w1 = stencil_memo q p (a *@ ashift 1 a) in
        let wm = stencil_memo q p (a -@ w1 +@ ashift (-1) w1) in
        let w2 = stencil_memo q p (wm *@ ashift 1 wm) in
        b <-@ wm -@ w2 +@ ashift (-1) w2)))
```

组合子需要知道循环的作用域（循环局部变量的作用域）和外层作用域（用来跨迭代保存数据的变量的作用域）。所谓的提示符 `q` 和 `p` 就标明了这些作用域。生成的代码列在 `stencil.ml` 的注释里，它每次迭代读、写全局数组各一次，做六次浮点运算，`B/F` 为 `16/6`。

手工优化的代码，循环体基本一样，`B/F` 也一样。可是，最初几版手写的代码把输出数组的第 `0`、`1` 和 `n-1` 个元素撂在那里，没有初始化。不仅如此，读输入数组时还读过了头。要把边界情形处理对，真不容易。生成的代码在主循环前后各有一大段很长、很乏味的代码，用来正确计算边界上的元素。要手工写这种琐碎的代码，简直能把人闷死。代码生成真能帮上忙。

出人意料的是，模板计算这道挑战题成了研究分阶段的一个极好的动机。它要求带有效应的代码生成，尤其是跨越绑定子的效应。把这道题做出来，才看出作用域挤出在实践中的确会发生。编译生成的代码时很容易看出发生了作用域挤出，然而要在生成器里找到祸首，结果却很难。

=== 版本

当前版本为 2012 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/meta-programming/shift/stencil-challenge.cpp")[`stencil-challenge.cpp`]（6K） \
Takayuki Muranushi: PDE challenge \
2012 年 5 月 21 日提交到 Shonan-challenge GitHub 仓库的文件 `problems/tiling/main1.cpp` 的一个本地副本 \
文件叙述了这道挑战题，给出了朴素的代码和手工优化的代码。

#link("https://okmij.org/ftp/meta-programming/shift/stencil_hand.ml")[`stencil_hand.ml`]（4K） \
参考代码：规约和手写的优化代码 \
代码正确地处理了边界情形，还有单元测试。

#link("https://okmij.org/ftp/meta-programming/shift/stencil.ml")[`stencil.ml`]（28K） \
挑战题解答的 MetaOCaml 代码 \
文件逐步开发了模板计算的 EDSL，有大量生成的示例代码和数值测试。 \
代码需要 MetaOCaml 和 #link("https://okmij.org/ftp/continuations/implementations.html#caml-shift")[delimcc 库]（已收入本文集的《OCaml、Haskell 和 Scheme 中定界控制的实现》）。

#link("https://okmij.org/ftp/meta-programming/shift/bounded.mli")[`bounded.mli`]（3K） \
#link("https://okmij.org/ftp/meta-programming/shift/bounded.ml")[`bounded.ml`]（5K） \
用部分已知的动态值安全地给数组取下标 \
一个静态跟踪未知动态值的上下界的库。
