#import "../common.typ": *

= 用词语刻画数据流的模式 <oleg-arpl>

#note[原文：#link("https://okmij.org/ftp/Computation/ARPL.html")[Patterns of data flow in words]，作者最后更新于 2024 年 3 月 7 日。]

#note[原页面的目录还链接了 #link("https://okmij.org/ftp/image/ArrayL/")[Image Processing and Array Language Playground]（生命游戏、等离子分形），以及本文集所收的《一把抓起“所有苹果”》。]

APL 开发于 1960 年代初期，至今仍在使用，尤其是在金融领域。更能让人感受到的，是它对程序代数（经由 Backus 的 FP）和对 Matlab 的影响。APL 最初是一门（商业）数据处理课程所用的记法，它让我们能从一个高处俯瞰计算，辨认出数据流的模式，并把它们用词语表达出来。

APL 开发之时，语法分析技术以及程序设计语言设计的艺术与科学都才刚刚兴起。直到现在，我们才从经验和信息论中认识到，试图给每一种可能的词法单元组合都赋予意义是个坏主意。极简的语法、无处不在的重载、一致性（一切都是数组）、没有类型，这些看起来可能都是好主意。现实却要复杂得多。

如何把 APL 从它的风格中解放出来？三年来，我一直试图向聪明的二年级本科生讲解 APL 的思想，办法是一步步实现一个嵌入在 OCaml 中的小型数组 DSL。学生们从没听说过 OCaml，更不用说 APL 了。本页旨在让读者尝一尝这门研讨课的滋味，并讲讲它带来了什么：对生命游戏和等离子分形的新理解，由此引出许多诱人的扩展。

== 引言

本页收集了一门关于类 APL 程序设计的研讨课的材料，以及相关的教程和报告。目标#emph[不是]实现 APL。甚至也不是学会用 APL 或其方言编程。目标是理解 APL 的魅力、理想和经久不衰的思想，并在自己喜欢的语言中实现它们。

理解一个思想，几乎没有比在解决一个实际问题（或者至少是一道习题）的过程中自己发现它更好的办法了。因此，课程围绕一系列专门挑选的习题展开，这些习题实现数组处理中的常见任务。结果是一个简单的数组处理 DSL。解出习题只是工作的一半。另一半是回顾解答，试图辨认出共同的模式——一旦找到，就给它们命名，并从此有意识地使用它们。

除了一个有用的数组处理 DSL 和一组命名了的常见模式（组合子），收获还有从更高的视点看待计算的经验：高于循环或递归；看到并明确表达数据流；使用整个数组上的操作，利用它们来提高性能，并设计这样的操作。

主要的思想都非常古老。我们回到过程式、流程图式和模块化程序设计的源头：Iverson、McIlroy、Parnas、Goguen 的思想——但用今天的眼光、用今天的语言来看待它们。

课程有意只使用 OCaml 的一个非常简单的子集：基本上是带有一些数据类型和常量的有类型 lambda 演算。除了 OCaml 标准库之外，不需要任何库或包。代码可以很容易地用 Scala、Haskell、F\#、Rust 重新实现——大概也可以用 Swift，甚至 Java 或 Python。

既不预设 APL 的知识，也不预设 OCaml 的知识。我告诉学生，需要的 OCaml 知识会随讲随解释。他们似乎很快就掌握了 OCaml。

=== 参考文献

\<Programming\>'23 上的教程 \
#link("https://2023.programming-conference.org/home/arpl-2023")

#link("https://okmij.org/ftp/image/ArrayL/tutorial.ml")[`tutorial.ml`]（37K） \
教程所用的完整代码

#link("https://okmij.org/ftp/image/ArrayL/intro2023.ml")[`intro2023.ml`]（32K） \
三年来在实际课程中使用的稍加扩充的代码。代码还包括平铺和搜索之类的操作。

== 一点历史

“Iverson 记法”，即 APL 最初的名字，是作为教学辅助工具开发的，用来讲解（商业）数据处理以及经济计划中常用的单纯形算法之类的算法。Iverson 这样陈述他的动机：

#quote(block: true)[
“应用数学关注的是算法或#emph[程序]的设计与分析。

系统地处理复杂的算法，需要一种合适的#emph[程序设计语言]来描述它们，这种程序设计语言应当简洁、精确、在广泛的应用领域中保持一致、便于记忆、节省符号；它应当清楚地表明运算执行顺序上的约束；它还应当允许对过程的描述独立于为数据选择的特定表示。

现有的语言由于种种原因都不合适。”
]

（《A Programming Language》，1962 年）

把记法当作语言的思想，在《Algebra: An Algorithmic Treatment》（1972 年）一书的附录 A“Algebra as a Language”中得到了进一步发展。\
#link("https://www.jsoftware.com/papers/algebra.htm")

APL 是一种古老的语言，有着悠久而丰富的历史。下面只是几个值得注意的里程碑：

- K.E. Iverson, The Description of Finite Sequential Processes. Proceedings of a Conference on Information Theory. Imperial College, London. August 1960 \
  “Iverson 记法”的首次公开露面
- K.E. Iverson. _A Programming Language._ Wiley&Sons, 1962
- A.D.Falkoff, K.E.Iverson, E.H.Sussenguth. _A formal description of System/360._ IBM Systems J., 1964 \
  APL 最早的应用：给出当时正在开发的 IBM System/360 的形式描述。
- Kenneth E. Iverson. _Elementary Functions: An Algorithmic Treatment._ Science Research Assoc., 1966.
- Kenneth E. Iverson. _Algebra: An Algorithmic Treatment._ Addison-Wesley, 1972.
- J. Backus. _Can Programming be Liberated from the von Neumann style? A functional style and its algebra of programs._ 1977 Turing Award Lecture
- K.E. Iverson. _Notation as a tool of thought._ 1979 Turing Award Lecture
- IBM 5100 于 1975 年上市 \
  它比第一台 IBM PC 还早，以 APL 为主要语言

=== 参考文献

D.B. McIntyre. Language as an intellectual tool: From hieroglyphics to APL. IBM Systems J., v30, N4, 1991, pp. 554-581 \
视野要长远得多，从古埃及使用的数字记法讲起

K.E. Iverson. A personal view of APL. IBM Systems J., v30, N4, 1991, pp. 582-593

== 高处的视点

有个标准的例子，几乎每篇 APL 入门介绍都会拿它来给人留下深刻印象：计算一个数值数组的平均值。这是一个非常古老的例子。它早期值得一提的一次露面，是在当时还是硕士生的 Gary Kildall 的一份技术报告中。

在大多数常规语言中，计算平均值都涉及某种循环。例如在 C 中

```c
        float mean(const int n, const float * a) {
          float sum = 0;
          for(int i=0; i<n; i++)
            sum += a[i];
          return sum / n;
        }
```

（Kildall 用的是 Algol 60，那是当时写算法常用的语言。）

然而在 APL 中，计算平均值就是

```
        +/÷⍴
```

这可能显得极其晦涩，需要拆解。最好把这个表达式画成一张图：

```
             ┌──────► +/ ─────┐
             │                ▼
        ────►│                ÷ ───►
             │                ▲
             └──────► ⍴ ──────┘
```

计算的形状对每个人来说都变得更容易看清了。数据（数组）从左边进入，然后#emph[分叉]：数组被传给运算符 `+/`（它对数组元素求和）——也传给运算符 `⍴`，它返回数组的长度。这两个运算的结果再由除法 `÷` 汇合。求和运算 `+/` 也可以形象地看作在每一对相邻的数组元素之间插入 `+`。分叉运算在 APL 中没有任何符号表示：两个一元运算符中间夹一个二元运算符，这样并置在一起，就隐含了分叉。

如今，我们认出 `+/`（确切地说是 `/`）就是 reduce（或者更一般地说，fold）运算。不可思议的是，fold 在 APL 中出现得比 Strachey 描述它（1962 年）还早一点，比它进入函数式程序设计（在 Miranda 中）则早得多。

在本教程开发的数组 DSL 中，平均值函数写作

```ocaml
        let mean : (d1,float) arr -> float =
         fork (/.) (reduce (+.)) (length >> float_of_int)
```

现在我们看到了类型。虽然在 OCaml 中类型签名是可选的，但给顶层函数写出签名是有帮助的：毕竟，它也给出了计算的概览。（它还有助于使错误消息更精确、信息更丰富。）运算 `fork` 清晰可见。从整数到浮点数的转换也是显式的：经验表明，隐式转换虽然看似方便，却是许多微妙错误的温床。

下面这则引自 Keith Smillie 的寓言，描述了 APL 在展示计算整体形状方面的优势。

#quote(block: true)[
“假设我们有一箱苹果，想从中挑出所有的好苹果。我们不想亲自做这件事，就写了一张指令清单让一个帮手去执行。

对应于常规语言的指令可能大致是这样的：从箱子里挑一个苹果。如果它是好的，就把它放到留给好苹果的某个地方；如果不好，就扔掉。再挑第二个苹果；如果是好的，就放到留出的地方，如果不好，就扔掉……照这样依次检查每个苹果，直到挑出所有的好苹果为止。总之，从拿起的第一个苹果开始，到箱子里的最后一个苹果为止，一次检查一个苹果，直到挑出并放好所有的好苹果。

另一方面，对应于数组语言的指令可以简单地说成：‘从箱子里挑出所有的好苹果。’当然，苹果仍然要一个一个地检查，但一个一个苹果的细节可以留给帮手去处理。

因此，常规程序设计语言可以看作‘一次一个苹果’的语言，机器语言则是其非常原始的形式；而数组语言可以看作‘一把抓起所有苹果’的语言。”
]

苹果的比喻源自 Frederick P. Brooks，他在 APL 的早期曾与 Iverson 密切合作。就是那个以《人月神话》闻名的 Frederick P. Brooks。顺带一提，他用 Kenneth Iverson 的名字给自己的长子命名。

=== 参考文献

Gary A. Kildall. APL\\5500: The language and its implementation. U. of Washington, TR 70-09-04, Computer Science Group. September 1970 \
Gary Kildall——CP/M 的创造者，CP/M 一度是微型计算机#emph[独一无二]的操作系统——在学生时代是 APL 的实现者。APL 的历史中充满了不可思议的巧合。

Keith Smillie. My Life with Array Languages. October 2005.

== 数组里有什么

在开始实现数组 DSL 之前，我们得先弄清楚数组究竟是什么。提示一下：数组由它的#emph[形状]和#emph[内容]刻画。

我们来看下面三个数组：

```
        1 2 3 4 5 6          1 2 3              1 2
                             4 5 6              3 4
                                                5 6
```

直觉上很清楚，它们的内容都相同，只是形状不同。我们来把这一直觉精确化。考虑第一个数组

```
        1 2 3 4 5 6
```

称之为 `a`。用详细的数学记法，可以相当啰嗦地把它规定为

```
        a_0 = 1     a_1 = 2   ...    a_5 = 6
```

这是以表格形式规定的一个函数，定义域为 `[0..5]`，值域为 `[1..6]`。至于第二个示例数组（称之为 `b`）

```
        1 2 3
        4 5 6
```

它也可以用数学方式规定为

```
        b_00 = 1     b_01 = 2   b_02 = 3  .... b_12 = 6
```

它看起来也像一个（列成表格的）函数，其定义域由数对构成。更确切地说，它是一个函数 `[0..1] ⨯ [0..2] -> [1..6]`。最后一个示例数组也是一个以一对数为定义域的函数：`[0..2] ⨯ [0..1] -> [1..6]`。我们看到这三个函数的值域相同：[1..6]。这就是内容。定义域不同：这就是形状。

因此，数组是一个函数，从一个#emph[有穷的]下标定义域映到元素的集合：给定一个下标，返回数组在该下标处的元素的函数。数组是一种函数，这一点 Fortran 的设计者一定想到过：在那种语言中，`A(1)` 既可以表示数组 `A` 的第一个元素，也可以表示以参数 `1` 调用函数 `A`。（忘了声明数组，结果得到“未定义函数”的链接错误，这大概是每个 Fortran 程序员都犯过的错误。）

一个矩形的下标定义域可以由它的两个对角点，即最小下标和最大下标来规定。如果假定下标从 0 开始，那么只需最大下标就能完全描述矩形定义域。于是我们得到如下的数组表示（用 OCaml）

```ocaml
        type ('i,'a) arr = Arr of 'i * ('i -> 'a)
```

类型 `'a` 是数组元素的类型：即内容（的描述）。类型 `'i` 是下标类型。因此 `arr` 是一个对：规定定义域（即形状）的最大下标，以及下标函数，后者给定下标返回数组元素。

问题：有没有办法规定一个空数组？

例如，上面示例数组 `a` 的数学描述可以（几乎照字面地）转写为 OCaml

```ocaml
        let a : (int,int) arr =
          Arr (5,function
                   | 0 -> 1 | 1 -> 2 | 2 -> 3
                   | 3 -> 4 | 4 -> 5 | 5 -> 6 | _ -> assert false)
```

（定义数组还有更简洁的方式，稍后介绍。）下标类型可以规定得更精确（即使在 OCaml 中也可以，更不用说 Idris 或 Agda 这样的语言了），从而可以避免 `assert`。（在本教程中，我们宁可失之于简单。）

二维的情形类似：示例数组 `b` 是

```ocaml
        let b : (int*int,int) arr =
            Arr ((1,2), function
            | (0,0) -> 1  | (0,1) -> 2 | (0,2) -> 3
            | (1,0) -> 4  | (1,1) -> 5 | (1,2) -> 6 | _ -> assert false)
```

这也与前面详细的数学记法相吻合。现在它是机器可读、可检查的了。

数和其他标量呢？它们能表示为 `arr` 吗？

确实可以：毕竟，标量与只有一个元素、形状为单元素定义域的数组同构。OCaml 有这种定义域的专门类型：`unit`。因此，一个标量，比如数 5，可以表示为

```ocaml
        let five : (unit,int) arr = Arr ((),fun _ -> 5)
```

APL 就是这样对待数的：它们也是数组。在（最初的）APL 中，一切都是数组。不过我们做了不同的选择。标量与单元素数组同构，并不意味着它们与这样的数组完全相同。比如线性代数就严格区分向量（向量空间的元素）和标量（底层域的元素）。在我们的 DSL 中，标量不是向量，类型也不同。

=== 参考文献

Philip S. Abrams. An APL machine. Ph.D Thesis. Stanford Linear Accelerator Center, Stanford University. SLAC-114 UC-32 (MISC). February 1970. \
这篇论文表明（并证明）许多数组运算可以分解为只作用于形状的运算和只作用于内容的运算。

== 课程一瞥：向量

完整的研讨课相当长。为了让读者尝一尝，本节给出关于向量的一小段节选。

向量是一维数组。回想一下，这样的数组的下标类型是 `int`，我们为它定义一个别名

```ocaml
        type d1 = int
```

因此，向量的形状——下标定义域——是一串连续的整数。假定下标从 0 开始，形状可以由最大下标来描述。

像前面那样创建向量——逐一列举下标与值之间的对应——是相当繁琐的。我们最好利用 OCaml 原生的数组及其方便的记法（例如：`[|1;2;3;4;5;6|]`），然后把 OCaml 数组转换为 `arr`：

```ocaml
        let of_array : 'a array -> (d1,'a) arr = fun arr ->
          let n = Array.length arr in
          assert (n>0);
          Arr(n-1, fun i -> arr.(i))
```

（如前所见，在我们的 DSL 中数组永远不为空。）这段代码可以不用 lambda 表达式（APL 没有 lambda 表达式）来写：在 OCaml 中，`arr.(i)` 是 `Array.get arr i` 的语法糖，后者可以作 eta 归约。

```ocaml
        let of_array (arr:'a array) : (d1,'a) arr =
          let n = Array.length arr in
          assert (n>0);
          Arr(n-1, Array.get arr)
```

为了看到向量，我们还定义了操作 `pr_arr1 : (d1,int) arr -> unit`，稍后再解释。现在只管用它来打印向量。例如，

```ocaml
        let a1 = of_array [|3;1;4;1;5;9;2|]
        let _ = pr_arr1 a1
```

打印出：

```
        |3 1 4 1 5 9 2|
```

我们来试试把数组 `a1` 反转。你会怎么写？提示：如果 `b1` 是反转后的数组，它与 `a1` 的关系可以用数学方式写成

```
        a1_0 = 3 = b1_6
        a1_1 = 1 = b1_5
        ...
        a1_6 = 2 = b1_0
```

或者，推而广之，`a1_i = b1_{6-i}`。这就是答案。OCaml 代码恰好就是这个表达式，只是语法不同：

```ocaml
        let rev : (d1,'a) arr -> (d1,'a) arr =
          function Arr (upb,a) ->
          Arr(upb,fun i -> a (upb-i))
```

检验一下，

```ocaml
        let _ = pr_arr1 (rev a1)
```

打印出

```
        |2 9 5 1 4 1 3|
```

正如所料。打印表达式也可以写成

```ocaml
        let _ = pr_arr1 @@ rev a1
```

其中 `@@` 是低优先级的应用运算符。它让我们写应用时不用括号。不过，我们会经常使用应用运算符的翻转版本，即 `|>`（读作“管道传给”）。例如：

```ocaml
        let _ = rev a1 |> pr_arr1
```

甚至

```ocaml
        let _ = a1 |> rev |> pr_arr1
```

可以读作“`a1` 管道传给 `rev` 再管道传给打印器”。管道运算符使数据从左向右流动——就像电路图那样。管道很容易通过接上另一段来扩展：

```ocaml
        let _ = a1 |> rev |> rev |> pr_arr1
```

你能猜出输出吗？

`rev` 函数改变了下标与元素之间的映射，但没有影响元素本身。现在我们来试着改变数组的内容：写一个把每个元素加倍的函数（一般地说，把每个元素乘以一个给定的数，返回一个新向量）。同样，建议先试着用数学记法解决问题：`b_i = 2*a_i`。这就是答案。用 OCaml 语法写出来就是：

```ocaml
        let mul1 : int -> (d1,int) arr -> (d1,int) arr
            = fun n -> function Arr (upb,a) ->
              Arr(upb, fun i -> n * (a i))
```

这里（以及上面 `rev` 中）的下标函数有一个值得注意并明确表达的模式：把参数传给一个函数（在我们的例子中是 `a`），再把结果传给另一个函数；换句话说，就是函数复合。为了遵守从左到右流动的原则，我们定义从左到右的复合：

```ocaml
        let (>>) f g = fun x -> f x |> g
```

与管道运算符不同，复合在 OCaml 中（还）没有预先定义（在 F\# 中有）。复合与应用之间有显而易见的关系：

```
        x |> f |> g  ≡  x |> (f >> g)
```

稍后我们会更多地讨论这样的代数恒等式。有了函数复合，`mul1` 可以写成

```ocaml
        let mul1 : int -> (d1,int) arr -> (d1,int) arr
            = fun n -> function Arr (upb,a) ->
              Arr(upb, a >> ( * ) n)
```

（在 OCaml 中，用括号括起一个二元运算，就把它变成了普通函数。也就是说，`2 * 3` 也可以写成 `( * ) 2 3`。）检验一下，

```ocaml
        let _ = a1 |> mul1 2 |> pr_arr1
```

打印出

```
        |6 2 8 2 10 18 4|
```

我们“一下子”把几个数都加倍了——甚至没有写一个循环。

接下来，我们试试给数组的每个元素加上一个数。应当不用花太多时间就能想出

```ocaml
        let add1 : int -> (d1,int) arr -> (d1,int) arr
            = fun n -> function Arr (upb,xf) ->
              Arr(upb, xf >> ( + ) n)
```

显然，`mul1` 和 `add1` 在呼唤一个推广：把用户提供的任意操作（而不只是加上一个数或乘以一个数）应用于数组的每个元素，返回结果的数组。这个一般的操作称为 `map`（我们写作 `map1`，以表明它适用于一维数组：向量）。

```ocaml
        let map1 : ('a -> 'b) -> (d1,'a) arr -> (d1,'b) arr
            = fun f -> function Arr (upb,a) ->
              Arr(upb, a >> f)
```

`map` 操作在 APL 中如此重要，以至于用最简洁的方式来表示：什么也不写。在 APL 中，任何作用于数的一元运算都可以原样应用于数的向量；映射是隐含的。

有了 `map`，前面的元素加倍可以写成 `map1 (( * ) 2)`，元素加一可以写成 `map1 ((+) 1)`。要把每个元素先加倍再加一，我们把两个操作串起来

```ocaml
        let _ = a1 |> map1 (( * ) 2) |> map1 ((+) 1) |> pr_arr1
```

结果是

```
        |7 3 9 3 11 19 5|
```

利用复合—应用恒等式 `x |> f |> g ≡ x |> (f >> g)`，这个表达式可以改写为

```ocaml
        let _ = a1 |> (map1 (( * ) 2) >> map1 ((+) 1)) |> pr_arr1
```

还可以进一步改写为

```ocaml
        let _ = a1 |> map1 ( ( * ) 2 >> (+) 1) |> pr_arr1
```

它似乎更高效（至少更简洁），因为只有一个 `map1`。最后这一步化简依赖于

```
        map1 f >> map1 g  ≡  map1 (f >> g)
```

即所谓的“map 融合律”。这是一个代数恒等式，就像在小学学到的那些，比如

```
        neg a + neg b  ≡  neg (a + b)
```

我们如何检查 map 融合律是正确的呢？把 `map1` 的定义内联，就得到

```
        (a >> f) >> g  ≡  a >> (f >> g)
```

这是显然的，因为函数复合满足结合律。

这是应用代数恒等式（即复合—应用律和 map 融合律）把表达式变成“更好的”（更简单、更高效的）形式的一个例子——就像小学代数练习中化简表达式或解方程那样，按照某些规则挪动符号。由此我们遇到了#emph[程序代数]。和小学代数一样，只要遵守规则，即使是不动脑筋地、机械地遵守，结果也保证是正确的，即保持意义。

课程以同样的精神继续讲下去：`zip_with`、`reduce`、（广义的）点积、统计（平均值、标准差、协方差）、矩阵、广义矩阵乘积、距离、范数、所有点对之间的最短距离问题。

=== 参考文献

#link("https://okmij.org/ftp/image/ArrayL/tutorial.ml")[`tutorial.ml`]（37K） \
课程/教程所用的完整代码

== Applicative：函数应用的模式

像 `abs : int -> int` 这样的一元运算，直接应用于 `int` 参数：例如 `abs (5-7)`。它不能应用于函数。不过，只要给函数 `t -> int` 一个类型为 `t` 的合适参数，它确实会产生一个 `int` 值。于是可以把 `abs` 应用于那个值。在某种意义上，`abs` 也确实可以应用于函数，方式如下：

```ocaml
        fun x -> f x |> abs  = f >> abs
```

也就是说，把 `abs`“应用”于函数 `f`，就是复合 `f` 和 `abs`。运算 `abs` 也不能直接应用于数组。不过，可以合理地把 `abs` 对数组的应用定义为把这个运算一致地应用于数组的每个元素。换句话说，在这种扩展的意义上，把 `abs` 应用于数组 `a` 就是 `map abs a`。因此，普通的应用、复合和 map 都是应用一元运算的模式——参数可以是一个直接给出的值，可以是一个在接收到另一个值时产生的值，也可以是一个并入某个汇集中的值。顺带一提，`map` 的定义更显示出它与函数复合的密切联系：

```ocaml
        let map1 : ('a -> 'b) -> (d1,'a) arr -> (d1,'b) arr
            = fun f -> function Arr (upb,a) ->
              Arr(upb, a >> f)
```

这三种应用模式同样可以推广到二元运算。像 `(+) : int -> int -> int` 这样的运算直接应用于两个 `int` 参数：例如 `2 + 3`，也可以用前缀记法写成 `(+) 2 3`。两个（大小相同的）数组可以逐元素相加。于是可以说 `(+)` 应用于 `int` 数组 `a` 和 `b`，即 `zip_with (+) a b`。同样，我们可以把两个函数 `f: t -> int` 和 `g: t -> int`“逐元素”相加，即

```ocaml
        fun x -> f x + g x
```

这种应用模式——取一个值，把它传给两个函数 `f` 和 `g`，再用一个二元运算把结果汇合起来——正是我们前面见过的 `fork`。它可以定义为组合子

```ocaml
        let fork h f g x = fun x -> h (f x) (g x)
```

#footnote[译注　原文如此。按上文 `fork (/.) (reduce (+.)) (length >> float_of_int)` 的用法，应为 `let fork h f g = fun x -> h (f x) (g x)`，多出的参数 `x` 当删去。]因此，`fork` 就是函数上的 `zip_with`——或者说 `zip_with` 就是数组上的 `fork`。这不只是措辞上的花样：毕竟，`zip_with` 的定义是

```ocaml
        let zip_with : ('a -> 'b -> 'c) -> (d1,'a) arr -> (d1,'b) arr -> (d1,'c) arr
           = fun f (Arr (upbx,xf)) (Arr (upby,yf)) ->
              assert (upbx = upby);
              Arr(upbx, fork f xf yf)
```

因此，二元应用、`fork` 和 `zip_with` 都是应用二元运算的模式。

由于 `map`、复合、`fork` 和 `zip_with` 都是应用的模式，它们和普通的应用一样，在 APL 中都不用任何符号表示，只靠并置。

McBride 和 Paterson（J. Functional Programming，2008）阐明了 #emph[applicative] 这一构造，即带有操作 `map` 和 `app`（满足显而易见的等式律）的多态“汇集”：

```ocaml
        module type applicative = sig
           type 'a t
           val pure : 'a -> 'a t
           val map  : ('a -> 'b) -> 'a t -> 'b t
           val app  : ('a -> 'b) t -> 'a t -> 'b t
```

不那么为人所知的是另一种等价的表述，把 `app` 换成

```ocaml
        val map2 : ('a -> 'b -> 'c) -> 'a t -> 'b t -> 'c t
```

（常称为 `zip_with` 或 `lift2`）。确实，`app` 可以用 `map2` 表达：

```ocaml
        let app  : ('a -> 'b) t -> 'a t -> 'b t = map2 (@@)
```

而 `map2` 也可以用 `app` 和 `map` 表达。另一种表述更容易推广到一阶的 applicative（例如 `'a` 和 `'b` 是基类型的情形），而一阶的 applicative 要普遍得多：例如 APL 和 Matlab。因此，applicative 就是可以对其应用一元和二元运算的汇集。

由此可见，函数和数组都是 applicative。Iverson 记法之所以如此好用，原因正在于此。早在 1960 年，applicative 模式就被凭直觉领悟并付诸使用了。

== 结论

程序设计，就是辨认数据流的模式，并找到或创造恰当表达它们的词语。
