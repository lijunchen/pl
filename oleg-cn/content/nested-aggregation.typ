#import "../common.typ": *

= 嵌套的分组与聚合 <oleg-nested-aggregation>

#note[原文：#link("https://okmij.org/ftp/Algorithms/nested-aggregation.html")[Nested Grouping-Aggregation]，作者最后更新于 2025 年 8 月 6 日。]

#note[原页面的目录还链接了#link("https://okmij.org/ftp/Algorithms/map-monoid-reduce.html#nested-agg")[An embarrassingly parallel solution]，即同一问题的易并行解法。相关文章：本文集所收的《一把抓起“所有苹果”》。]

== 引言

分组与聚合的查询和处理在数据分析中相当常见——在面试题和竞赛题中也是如此。其中一道面试题是《一把抓起“所有苹果”》一文的主题，那篇文章考察了用许多种程序设计语言写成的许多解答。有些人认识到这道题讲的是分组与聚合——因而能给出清楚的、显然正确的解答，对边界情形或迭代范围毫无疑虑。许多程序设计语言及其库都有很好的分组与聚合设施。一旦知道需要它们，对于称职的程序员来说，使用起来相对容易。最难的部分是弄清问题究竟是关于什么的：也就是关键词。

如果所需的词汇——关键词——不是一下子就清楚的，我们可以去寻找它们：一步步地构建解答，识别出模式，加以推广并为之命名。流处理尤其适合这种逐步的方法。它让我们能一段一段地构建流水线，“像接花园水管那样把程序连接起来——需要用另一种方式处理数据时，就再拧上一段”（Doug McIlroy，1964 年）。在上面提到的那篇文章中，我们已经看到过这样的程序发展过程。本文在一个复杂一倍的问题上再演示一次这种技术。

我们发展出的解答不仅在人眼看来是清楚的——对计算机也是如此。数据严格按顺序访问；每个输入字符都立即处理，没有缓冲。因此整条流水线可以在真正常量的内存中运行。我们确实得到了——机械地生成了——进行这种高效处理的 C 代码，而且它第一次就正确地运行了。清晰与性能不一定是对立的。

== 问题

贯穿全文的例子是一个相当典型的数据分析问题，最初出自 Advent of Code 2022。原题的说明相当冗长，写得像文学作品。下面是一个简短的概括（取自 Abeysinghe 和 Rompf）：

#quote(block: true)[
输入是一串数，由竖线分隔成若干块，每块包含多个以逗号分隔的数。任务是计算每块的和，并找出所有块中的最大值。

示例输入如下： \
`100,200,300|400|500,600|700,800,900|1000`
]

原题用换行和空行作分隔符。我们稍后再回到它。

先透露一下，最终的解答是

```ocaml
        of_string ~terminator:'\000'
        >> parse_ints
        >> group_by_aggregate ',' {unit=0;op=(+)}
        >> group_by_aggregate '|' {unit=Int.min_int;op=max}
        >> iter (fun (n,_) -> print_int n)
```

这是一条流水线，由从左到右的函数复合 `>>` 把（流）操作连接起来。流水线是有类型的。类型没有写出来，因为它们都是推断出来的——如果愿意，例如为了文档的目的，仍然可以加上类型标注。

我们的解答是增量式的：数据作为流来读取，一次一个字符，也一次一个字符地处理，没有缓冲。有了好的流实现（C 代码见后文），处理就在真正常量的时间内完成，一路上不产生任何垃圾。

本页其余部分展示这个解答是如何发展出来的。

=== 参考文献

#link("https://adventofcode.com/2022/day/1") \
Advent of Code 2022，第 1 天的题目

S. Abeysinghe and T. Rompf. Rhyme: a data-centric expressive query language for nested data structures. PADL 2024.

#link("https://okmij.org/ftp/Algorithms/adv22.ml")[`adv22.ml`]（12K） \
本文的完整代码

== 流的词汇

如果一个问题能分解成较小的步骤，例如表示成一条流式流水线，就比较容易解决。幸运的是，我们的问题适合流式处理。确实，在输入中添加新的字符，不会影响对输入中较早部分的分析和解释。延长输入虽然可能改变全局最大值，但 `max` 是结合的，可以向左结合，因而能增量地计算。

要用流来解决我们的问题，就需要一套流的 API（以及该 API 的实现）。至少，我们应当能构造一个流并观察它。因此最初的 API 看起来是这样的：

```ocaml
        module type simple_seq = sig
          type 'a seq
          val of_string : ?terminator:char -> string -> char seq
          val iter : ('a -> unit) -> 'a seq -> unit
          val to_list : 'a seq -> 'a list
        end
```

这里 `'a seq` 是流实现的类型，我们不想暴露它。因此这个类型是抽象的。在贯穿全文的例子中，输入以字符串的形式给出，我们必须把它转换为（或者说看作）一个流。把显式的终止符作为流本身的一个元素，往往很方便（参见 C 中的 FILE IO）——这样就不必另找一种带外的机制来检测终止。因此，流的构造函数 `of_string` 接受一个可选参数，即在流的最末尾添加的字符。

自然的流观察函数是 `to_list`（把流转换为 OCaml 的表，便于显示）和 `iter`（打印出流的元素）。

下面是我们的第一条流水线，它构建一个流，并以表的形式观察它：

```ocaml
        let terminator = '\000'
        let r = of_string ~terminator >> to_list
```

要运行它，我们需要 `simple_seq` 的一个实现。标准库中的 OCaml 序列就很合适（见所附源代码）。于是运行这条最初的流水线，结果是

```ocaml
        - : char list =
        ['1'; '0'; '0'; ','; '2'; '0'; '0'; ','; '3'; '0'; '0'; '|'; '4'; '0'; '0';
         '|'; '5'; '0'; '0'; ','; '6'; '0'; '0'; '|'; '7'; '0'; '0'; ','; '8'; '0';
         '0'; ','; '9'; '0'; '0'; '|'; '1'; '0'; '0'; '0'; '\000']
```

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/adv22.ml")[`adv22.ml`]（12K） \
本文的完整代码

== 语法分析

显而易见的下一步，是把数字序列解析为整数。我们需要一个语法分析器。语法分析器通常是有穷状态或无穷状态（如下推）的机器。因此，我们给 `simple_seq` API 添加一个构建机器的操作。

最一般的机器之一是 Mealy 机：一种状态机，它读入一个输入，也许输出点什么，并且无论如何都改变状态。它可以用下面的 API 来描述，其中转移函数和输出函数合而为一。`map_accum_filter` 这个名字是历史原因：以这个名字出现的 Mealy 机已经在先前的一篇文章中出现过。

```ocaml
        module type simple_seq = sig
          include simple_seq
          val map_accum_filter :
              'state -> ('state ->'a -> 'b option * 'state) -> 'a seq -> 'b seq
        end
```

至于实现，OCaml 标准库提供了序列上的 `filter_map`，很容易把它变成有状态的（累积的）：见所附代码。

数字序列的分析器是 Mealy 机的一个实例。它的状态是所解析的数的累积量，严格说来是无界的。实践中，常用的整数数据类型是有界的。

```ocaml
        let parse_ints : char seq -> (int * char) seq =
          map_accum_filter 0 @@ begin fun s ->
          function
          | '0' .. '9' as c -> (None,10*s + (Char.code c - Char.code '0'))
          | c          -> (Some (s,c),0)
          end
```

于是，这个分析器把字符序列——由非数字字符结束的一段段数字——转换为数与其分隔字符配对构成的流。简言之，我们把数字序列压缩成了相应的整数。

上一节的流水线现在可以扩展为：

```ocaml
        of_string ~terminator >> parse_ints >> to_list
```

它产生

```ocaml
        - : (int * char) list =
        [(100, ','); (200, ','); (300, '|'); (400, '|'); (500, ','); (600, '|');
         (700, ','); (800, ','); (900, '|'); (1000, '\000')]
```

我们可以着手分组与聚合了。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/adv22.ml")[`adv22.ml`]（12K） \
本文的完整代码

== 幺半群聚合

看着这个由解析好的数字序列构成的流，下一步就呼之欲出了：把以逗号分隔的整数加起来。求和也是一个 Mealy 机：

```ocaml
        of_string ~terminator >> parse_ints >>
            map_accum_filter 0 (fun s -> function
              | (n,',') -> (None, n + s)
              | (n,c)   -> (Some (n+s,c),0)
           ) >> to_list
```

它的输出是

```ocaml
        - : (int * char) list =
       [(600, '|'); (400, '|'); (1100, '|'); (2400, '|'); (1000, '\000')]
```

我们刚写的累积代码并不特别依赖于求和：稍加调整，它同样可以用来聚合（或者说归约）任何由给定分隔符隔开的项的序列。换句话说，这段代码可以在任何幺半群上做归约：

```ocaml
        type 'a monoid = {unit: 'a; op: 'a -> 'a -> 'a}
```

也就是：一个带有（结合的）二元运算的集合，该运算有一个中性元（单位元）。我们应当把这个一般的模式提取出来并为之命名：

```ocaml
        let group_by_aggregate : 'c -> 'a monoid -> ('a*'c) seq -> ('a*'c) seq =
          fun sep m ->
          map_accum_filter m.unit (fun s (x,c) ->
            let s' = m.op s x in
            if c = sep then (None,s') else (Some (s',c), m.unit))
```

流水线现在写作：

```ocaml
        of_string ~terminator >> parse_ints
          >> group_by_aggregate ',' {unit=0;op=(+)}
          >> to_list
```

产生的结果与之前相同

```ocaml
        - : (int * char) list =
       [(600, '|'); (400, '|'); (1100, '|'); (2400, '|'); (1000, '\000')]
```

我们确实把以逗号分隔的整数加起来了。下一个任务是找出所得各数中的最大值。这也是一次幺半群归约，只是换了一个幺半群：

```ocaml
        of_string ~terminator >> parse_ints
          >> group_by_aggregate ',' {unit=0;op=(+)}
          >> group_by_aggregate '|' {unit=Int.min_int;op=max}
          >> to_list
```

它产生最终的答案：

```ocaml
        - : (int * char) list = [(2400, '\000')]
```

Advent of Code 2022 的原题用的是另一种输入格式，与 gnuplot 的格式类似：每行一个数，各组之间以空行分隔。这种格式很容易适应，只需对数的分析器稍作修改：详见所附代码。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/adv22.ml")[`adv22.ml`]（12K） \
本文的完整代码

== 结论

和以前一样，一旦认清了问题究竟是关于什么的——在幺半群上的归约——清楚#emph[而且]高效的解答就唾手可得。顺带一提，数的解析也可以表示为一次幺半群归约。你看出来了吗？

本文依靠标准的 OCaml 序列来实现流 API。如果改用 strymonas，配上合适的后端，就能机械地得到我们这条流水线的 C 代码：

```c
        void main(){
          int x_1 = -2147483648;
          int x_2 = 0;
          int x_3 = 0;
          bool x_4 = true;
          while (x_4)
          {
            int const t_5 = getc_term(0);
            if (t_5 == 0)
              x_4 = false;
            int const t_6 = x_3;
            if ((t_5 >= 48) && (t_5 <= 57))
              x_3 = (10 * t_6) + (t_5 - 48);
            else {
              x_3 = 0;
              int const t_7 = x_2;
              int const t_8 = t_7 + t_6;
              if (t_5 == 44)
                x_2 = t_8;
              else {
                x_2 = 0;
                int const t_9 = x_1;
                int const t_10 = (t_9 < t_8 ? t_8 : t_9);
                if (t_5 == 124)
                  x_1 = t_10;
                else {
                  x_1 = -2147483648;
                  printf("%d\n",t_10);
                }
              }
            }
          }
        }
```

每个输入字符都立即处理，没有任何缓冲；处理循环确实在常量内存中运行。

=== 参考文献

#link("https://okmij.org/ftp/Streams.html#strymonasv2")[strymonas: Highest-performance Stream Processing]（已收入本文集的《流与增量处理》）

#link("https://okmij.org/ftp/Algorithms/adv22.c")[`adv22.c`]（\<1K） \
生成的完整 C 代码
