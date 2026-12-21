#import "../common.typ": *

= 一把抓起“所有苹果” <oleg-apples>

#note[原文：#link("https://okmij.org/ftp/Algorithms/grasping-all-apples-at-once.html")[Grasping ‘all-the-apples-at-once’]，作者最后更新于 2024 年 6 月 3 日。]

#note[原页面的目录还链接了#link("https://okmij.org/ftp/Algorithms/nested-aggregation.html")[Nested Grouping-Aggregation]（已收入本文集），在一个复杂一倍的例子上讨论分组与聚合。相关文章：本文集所收的《简单生成器：惰性求值的替代方案》。]

== 引言

这是一次轻松的报告，分析一场即兴的程序设计比赛：用参赛者自选的语言解决一个简单而贴近实际的问题。结果发现，那些#emph[显然正确]、措辞恰到好处的解答，并不是用我预料中的语言写成的。这次报告记下了一些令人不安的观察和几点意外的鼓舞，并对讲授和争论程序设计语言的常见方式作了一些反思。

比赛发生在以计算机为主题的社区 Lobsters 上。Lobsters 有点像 HN，是一个供成员提交和讨论文章的论坛：从期刊论文到博客文章、公告和视频。这个社区可以称为“主流 IT”：既有开发者（从嵌入式系统到 Web），也有系统管理员，还有学生、计算机爱好者和少数学者。

有一天，有人贴出一篇关于一道常见面试题的文章供大家讨论。成员们自发地用各自选择的语言提交自己的解答，还对自己和别人的解答发表评论。

令我惊讶的是，这些解答整齐地分成两类——#emph[与]所用的语言#emph[无关]，无论它是函数式的（如 Haskell、Erlang 或 Clojure），还是命令式的（Go、Ruby、Raku）。直到这时我才意识到，递归与迭代的对偶不只是理论上的。递归和循环一样是低层的：一次挑一个苹果。“纯函数式”的状态处理与命令式的状态处理也是如此。

我们怎样才能一把抓起所有的苹果？就像学习和讲授自然语言那样，我们是否应当少关注语法，多关注会话和讲故事？

这次报告是 2021 年 7 月 1 日在 IFIP WG 2.1 的一次线上会议上做的。

=== 参考文献

Lobsters 上进行这场比赛的讨论串。2021 年 2 月。 \
#link("https://lobste.rs/s/zpqrpc/random_job_interview_challenge_clojure")

== 比赛题目

#quote(block: true)[
大多数应聘者都解不出这道面试题：

输入：`"aaaabbbcca"` \
输出：`[("a",4), ("b", 3), ("c", 2), ("a", 1)]`

写一个函数，把输入转换成输出

我在初筛面试中问这道题，给 25 分钟 \
你会怎么解？
]

Alexey Grigorev（\@Al\_Grigor），2021 年 2 月 3 日（Twitter）

=== 参考文献

题目的表述引自发在 Lobsters 上的网页： \
A Random Job Interview Challenge In Clojure. Feb 4 2021 by Savo Djuric \
#link("https://savo.rocks/posts/a-random-job-interview-challenge-in-clojure/")

== 解答选录

提交到 Lobsters 供讨论的那篇博客文章描述了一个用 Clojure 写的解答。不知怎么，它促使成员们用各自选择的语言解这道题，并贴出结果。于是就形成了一场即兴的比赛。

下面是贴出的解答的选录。它们由不同的人用不同的语言写成——却不知怎么分成了两组，我暂且称之为第 I 组和第 II 组。这两组是什么意思，我留到后面再说——希望你能容我卖个关子。

*Clojure*（第 I 组）

```clojure
        (->> "aaaabbbcca"
             (partition-by identity)
             (map (juxt (comp str first) count))))
```

提交者还给出了另一个解答，“稍微啰嗦一点，但也更易读”：

```clojure
        (for [p (partition-by identity "aaaabbbcca" )]
          [(-> p first str) (count p)])
```

值得一提的是，`comp` 是函数复合，而 `juxt` 的类型大致为 `(a->b * a->c) -> a -> (b * c)`，它是这样一个组合子：接受一个函数元组和一个值，把每个函数应用于该值，以元组的形式返回结果。

*Ruby*（第 I 组）

有三个 Ruby 解答——全都只有一行，而且颇为相似。第一个大概最容易懂。

```ruby
        "aaaabbbcca".split("").chunk_while {|a,b| a==b}.map {|a| [a.first, a.size]}


        "aaaabbbcca".chars.slice_when {|c,n| c != n }.map {|s| [s[0], s.size] }


        'aaaabbbcca'.chars.chunk(&:itself).map{|x,y| [x, y.size]}
```

*APL*（第 I 组）

两个 APL 解答：

```
        (((1∘+ +\) ⊢ ≠ ¯1∘⌽) (((⊃,≢) ⊢) ⌸) ⊢) 'aaaabbbcca'

        f←(⊃,≢)¨⊢⊆⍨1+(+\0,2≠/⊢)
        ⊢x←f'aaaabbbcca'
```

*Go*（第 II 组）

“我知道这是一篇讲 Clojure 的帖子，不过出于好奇，我用 Go（我最近一直在用的语言）写了一下，只是想看看能不能很快解出来。花了大约 10 分钟，其中有 3 到 4 分钟是在跟 rune 较劲。不算特别优雅，但能用。”

```go
        type result struct {
                letter string
                count  int
                }

        func main() {
           const input = "aaaabbbcca"
           var ret []result

           currentLetter := string(input[0])
           countCurrentLetter := 1

           for _, elem := range input[1:] {
                   elemAsString := string(elem)
                   if currentLetter == elemAsString {
                           countCurrentLetter++
                   } else {
                           ret = append(ret, result{currentLetter, countCurrentLetter})
                           currentLetter = elemAsString
                           countCurrentLetter = 1
                   }
           }
           ret = append(ret, result{currentLetter, countCurrentLetter})
           fmt.Printf("%+v", ret)
        }
```

这一类解答的显著特点是显式的迭代：`for` 循环。

*Racket*（第 II 组）

```racket
        (for/fold ([p #f]
                   [cnt 0]
                   [counts null]
                   #:result (cdr (reverse (cons `(,p ,cnt) counts))))
                  ([c (in-string "aaaabbbcca")])
          (if (equal? p c)
              (values c (add1 cnt) counts)
              (values c 1 (cons `(,p ,cnt) counts))))
```

这个解答是纯函数式的——却与上面的 Go 解答十分相像。

*Raku*（第 I 组）

```
        "aaaabbbcca".subst( /(.) $0*/ , {"({$0},{$/.chars})" }, :g )
```

Raku 就是从前名叫 Perl 6 的那位。Perl 一向以它的（不）正则表达式著称，这里展示了它的威力。

*Erlang*（第 II 组）

```erlang
        L = "aaaabbbcca",
        lists:reverse(lists:foldl(
            fun
                (Elt, [ {[Elt], N} | R ]) -> [ {[Elt], N + 1} | R];
                (Elt, Acc) -> [{[Elt], 1} | Acc]
            end,
            [],
            L
        )).
```

它与 Racket 解答颇为相似。我们看到了 Erlang 特有的非线性模式匹配：变量 `Elt` 在第一个模式中出现了两次。

*Python*（第 I 组）

```python
        [(k, len(list(g))) for k, g in itertools.groupby("aaaabbbcca")]
```

*Rust*（第 II 组）

```rust
        fn run_length_encode(ins: &str) -> Vec<(char, usize)> {
            let mut out = vec![];
            let mut i = ins.chars();
            if let Some(mut c) = i.next() {
                let mut count = 1;
                for new_c in i {
                    if new_c == c {
                        count += 1;
                    } else {
                        out.push((c, count));
                        count = 1;
                        c = new_c;
                    }
                }
                out.push((c, count));
            }
            out}
```

它与 Go 的解答颇为相像——但更干净，对边界情形的处理也更好。作者确实把握住了问题的本质：游程编码。

*Julia*（第 II 组）

```julia
        function rle(itr)
           acc = Tuple{eltype(itr), Int}[]
           x = iterate(itr)
           isnothing(x) && return acc # 可迭代对象为空
           last, state = x
           n = 1
           for v in Iterators.rest(itr, state)
                   if last == v
                           n += 1
                   else
                           push!(acc, (last, n))
                           last = v
                           n = 1
                   end
           end
           push!(acc, (last, n))
           return acc
        end
```

它与上面的 Rust 解答如出一辙。

*Haskell*（第 II 组）

```haskell
        main = interact soln

        soln = show . reverse . go []

        go counts [] = counts
        go counts (x:xs) = go (inc x counts) xs

        inc c ((x,ct):xs) | c == x = (x,ct+1):xs
        inc c xs = (c, 1):xs
```

这个解答虽然依靠显式递归而不是 `fold`，却与 Erlang 解答颇为相似。（后来另一个人提到了另一种解法，用的是 `group`。）

== 评论

Lobsters 上这场比赛的一个特别之处，是参赛者对自己和别人的解答所发的评论。下面是几条值得注意的评论，它们恰好替我说出了这次报告的观点。

一位评论者问道：

#quote(block: true)[“读 Clojure 的解答，得跟着作者的思路走，看他是怎么想到那一步的。读等价的 Go 解答，几乎没有什么认知负担。 \
Clojure 程序员是怎样写出这样的代码的：它不仅在作者眼里简洁优雅，别人也能很快读懂，而不必做费时的脑力体操？”]

另一位回答说：

#quote(block: true)[
“我想这只是习惯问题。我觉得上面两个 Go 解答都很费解，因为你得跟着算法走，在脑子里构想出它在功能上做了什么。而大多数 Clojure 解答，代码直接告诉你发生了什么。

例如，加上注释的最上面那个解答：

```clojure
        ; 线程宏（取输入，然后分步对它做处理）
        (->> "aaaabbbcca"
             ; 拆分成由连续相同字符构成的表
             (partition-by identity)
             ; 用一个函数映射每一项（字符的表）
             (map
               ; 返回各函数输出构成的表
               (juxt
                 ; 第一个字符，作为字符串
                 (comp str first)
                 ; 字符的个数
                 count)))
```

信息密度高得多。如果你擅长读这种代码，一眼就能看懂。 \
我相信 APL 解答也是如此。我读不懂它们，但会读的人能清楚地看出算法。”
]

又一位评论者表示赞同：

#quote(block: true)[“我也是；它们［Go 解答］看上去就是极其冗长、极其低层；好像你在一口一口地给编译器喂基本的东西，而不是自然地描述算法。 \
如果你没有描述算法的词汇，低层的版本当然更容易读，就像刚开始学英语的人会觉得‘简单英语’维基百科比常常使用专门术语的普通维基百科更容易读一样。但如果你每天都和算法打交道，那你理应花工夫去学这些术语！”]

== 苹果的比喻

我已经几次提到苹果了。下面这段引文说明了这是怎么回事。

#quote(block: true)[
“假设我们有一箱苹果，想从中挑出所有的好苹果。我们不想亲自动手，于是写一份指示，交给一位助手去执行。

对应于常规语言的指示，大概可以这样表述：从箱子里拿一个苹果。如果它是好的，就把它放在某个专门存放好苹果的地方；如果不好，就扔掉。再拿第二个苹果；如果是好的，就放到那个专门的地方，如果不好，就扔掉……照此继续，依次检查每个苹果，直到所有好苹果都挑出来为止。总之，从拿起的第一个苹果开始，到箱子里的最后一个苹果为止，一次检查一个苹果，直到挑出所有好苹果并放在一边。

另一方面，对应于数组语言的指示，可以简单地说成‘从箱子里挑出所有的好苹果’。当然，苹果仍然得一个一个地检查，但逐个苹果的细节可以留给助手去操心。

于是，常规的程序设计语言可以看作‘一次一个苹果’的语言，机器语言是其非常原始的形式；而数组语言则可以看作‘一把抓起所有苹果’的语言。”
]

Keith Smillie：《My Life with Array Languages》，2005 年 10 月。这个比喻据说出自 Frederick P. Brooks：就是以《人月神话》闻名的那位 Fred Brooks。

== 观察

在一场不受控制的比赛中，对单个问题的几个解答，不能让我们得出任何统计上的结论。不过，数据已经足以让我们做些观察和思考。第一个观察是，解这道题用到的语言五花八门，而且都成功了；据提交者自己说，花的时间大约是 5 到 10 分钟。提交的解答看来也都合乎各自语言的习惯，反映了“社区标准”，即这些语言在业界被（自学和）使用的方式。

第二个观察令人意外：提交的解答分成两类：

- 逐个字符扫描输入字符串，构建结果：第 II 组
- 把问题看作 groupBy 之后再做映射：第 I 组

下面是每组解答所用的语言：

- 第 I 组：Clojure、Ruby、Raku、Python、Haskell、APL
- 第 II 组：Go、Racket、Erlang、Rust、Julia、Haskell

无论按哪种方式给程序设计语言分类——函数式对命令式，老语言对新语言，“业余者”创造的对“专业人士”创造的——两组中都有其代表。

把纯函数式的 Racket 解答与命令式的 Go（或者更好的 Rust、Julia）解答作比较，会发现它们惊人地相似。递归确实与迭代对偶，而 fold 只不过是改头换面的 for 循环。无论递归还是 fold，都不能帮助我们一把抓起“所有苹果”。

看看 Racket 和 Rust（或 Go、Julia）的解答，还能得出另一个关于状态的结论。Racket 解答虽然是“纯函数式”的，却与 Rust 和 Go 解答一样是有状态的。状态的量是一样的。Racket 解答用 `values` 子句一次性地更新状态；更新与其目标按位置而不是按名字对应，这相当容易出错。（顺便观察到，Rust 和 Julia 对边界情形的处理比 Racket 或 Go 解答更清楚，也显然正确。）

由此可见，“纯函数式”并不能根除状态；它只是改变了处理状态的方式——可能更清楚、更方便，也可能更不清楚、更不方便。真正毫无疑问地改进了状态处理的，是把状态分割并封装到“更高层的”、可组合的操作（如“groupBy”）之中：见 Clojure、Ruby、Python 的解答。groupBy 本身可以用可变状态实现，也可以不用——这无关紧要，状态已经被抽象掉了，groupBy 的使用者不必关心它。

== 令人愉快的意外

第一个令人愉快的意外，是第 I 组即一把抓起所有苹果的解答为数可观——以及如今在用的语言中，具备足以表达这些解答的设施的竟有这么多。

引发这场比赛的 Savo Djuric 的那篇博客文章也描述了一个解答，值得引用一下。

#quote(block: true)[
由于我最近开始学 Clojure，并且经常做 4clojure 的练习，这个问题看起来很有意思，于是我决定马上试着解一解。我启动 REPL，几分钟内就想出了：

```clojure
        (interleave
         (map str (map first (partition-by identity "aaaabbbcca")))
         (map count (partition-by identity "aaaabbbcca")))
        => ("a" 4 "b" 3 "c" 2 "a" 1)
```

耶！能行！但它并不完全是题目要求的。可以说也不怎么“干净”。这个解答中最让我不舒服的是代码有重复，于是我决定用 let 来解决：……

```clojure
        (defn chop-chop [coll]
          (let [x (partition-by identity coll)]
            (map list (map (comp str first) x)
                        (map count x))))
```

我得说，几分钟内解出一道题（尽管它并不算难），感觉棒极了，毕竟我学 Clojure 的旅程才刚刚开始。
]

这篇博客文章展示了在我看来理想的解题方式：把握问题的本质——`groupBy`，在 Clojure 中是 `partition-by`——做出解答的原型，认识到它的不完美之处并想要做得更好，然后一步步改进。我认为这位作者作为程序员前途无量。

从他的博客我了解到，作者从没上过大学，偶然入了程序设计这一行（不过是受了他那位有天分的哥哥的影响），一直完全靠自学研习程序设计语言（如今是 Clojure）。也许秘诀就在这里。

另一个令人愉快的意外，是看到了在我眼中堪称理想的解答：

```python
        [(k, len(list(g))) for k, g in itertools.groupby("aaaabbbcca")]
```

这个 Python 解答所用的，实质上就是常规的数学记法，人人都能读懂（不像 APL）。更重要的是，它在语言上很经济——这又与 APL 不同。它只用了两个直接相关的设施：`groupBy` 和推导式。在这里，记法显然就是思维的工具。

== 结论：程序设计语言与自然语言，软件与文学

前面引过的一条评论一语中的：要描述一个算法，就需要词汇。程序设计的很大一部分，是建立——学习或构造——用来谈论常见（子）问题的词汇，例如游程编码、groupBy、映射、累积、过滤，等等。学习、发现并命名“正确的”抽象，是数学的核心活动——正如《Notation as a Tool of Thought》所阐明的那样。

自然语言也是思维的工具。积累词汇，理解何时以及如何使用某个词，是学习一门语言最难的部分。自然语言与形式语言有许多共同之处，这一思想渊源已久——Montague 在 1970 年代曾有力地阐述过它，这是众所周知的。前面引用过的 Keith Smillie 那篇关于数组语言的论文更进一步主张，程序设计教学应当借鉴外语教学的最佳思想。

无论是程序设计语言还是自然语言，基础都可以相对较快地掌握。流利则需要几十年。似乎没有什么比不断地练习更好的办法：说和听，写和改写。这让我想起 Ernest Hemingway 与 George Plimpton（“采访者”，该杂志的创办人和编辑）那次著名访谈的结尾（Paris Review 第 18 期，1958 年春）：

#quote(block: true)[
采访者 \
你在重读到前一天停笔的地方时，会做改写吗？还是等到全部完成之后再改？

海明威 \
我每天都会把到停笔处为止的部分改写一遍。全部完成之后，自然还要从头过一遍。别人打字的时候，你又有一次改正和改写的机会，你看到的是打得干干净净的稿子。最后一次机会是在校样上。有这么多次机会，你会心存感激。

采访者 \
你改写得多吗？

海明威 \
看情况。《永别了，武器》的结尾，也就是最后一页，我改写了三十九遍才满意。

采访者 \
那里有什么技术上的难题吗？是什么难住了你？

海明威 \
把字词用对。
]

== 尾声：我的“苹果流”解法

我会怎样解这道题？我第一次看到它时，脑子里冒出的第一个念头就是：`groupBy`，这是把序列中连续元素分组的操作的通用名称。然后我们需要把各组表示成（组元素，计数）对的形式。

为具体起见（还有一些很快就会清楚的其他原因），我用 OCaml。假设我们有操作

```ocaml
        group : 'a list -> 'a list list
```

它把表中（按某种标准）相等的连续元素归入各自的表中，返回由这些组构成的表。（组不能为空。）那么解答的第一次近似如下，与上面第一个 Clojure 解答相当接近：

```ocaml
        let rll (group : char list -> char list list) : char list -> (char * int) list =
          group >> List.(map (fun g -> (hd g, length g)))
```

类型标注是可选的，但我更喜欢写上。（使用 OCaml 的一个原因就是类型：不花哨，但足以把数据变换形象地展示出来，又不会有太多细节。）由于 `group` 是假设的，它作为参数出现。这里，`(>>)` 是从左到右的函数复合（与 `F#` 中一样）。把输入看作一个序列，比如表，会比较方便。但在 OCaml 中字符串不是表——不过借助标准库中的几个函数，很容易把它变成表：

```ocaml
        let rll (group : char list -> char list list) : string -> (char * int) list =
          String.to_seq >> List.of_seq >> group >> List.(map (fun g -> (hd g, length g)))
```

借助 APL 中极为常见的 `fork` 组合子（不过是从左到右的版本）：

```ocaml
        let fork : ('a -> 'b) -> ('a -> 'c) -> ('b -> 'c -> 'd) -> 'a -> 'd = fun f g h -> fun x -> h (f x) (g x)
```

解答还可以写得更干净：

```ocaml
        let rll (group : char list -> char list list) : string -> (char * int) list =
          String.to_seq >> List.of_seq >> group >> List.(map (fork hd length pair))
```

要运行这段代码，只差 `group` 本身的实现。可惜 OCaml 标准库目前不提供分组操作。我当然可以自己写一个。不过，还是让我把这个方法更详细地重述一遍。

我们从头开始，以较小的步子发展出解答，强调对数据流越来越紧的“把握”。重点在于理解数据流，而不是编写循环或递归函数，跟终止条件和边界情形较劲。我们也不会对状态念念不忘：需要时它自然会出现。分组也会自然地出现，而且更简单。当我们得到解答时，看一眼就知道它一定是对的。它确实是对的。它的效率也还不错。以后甚至可以把它机械地改写成 C 以提高效率——不是人们通常手写的那种 C，而是正确、没有问题的 C。

首先，从题目的表述很快就能明白，我们面对的是一个#emph[顺序的]问题：把一个字符序列#emph[局部地]变换为另一个（对的）序列。确实，在示例输入 `"aaaabbbcca"` 后面追加更多字符，不会影响示例输出的前缀 `("a",4), ("b", 3), ("c", 2)`。一旦理解了这种顺序性，其余的几乎就是自动的了。

为了思考并发展出解答，我们需要词汇，我们边走边建立它。首先需要一个表示序列的词。我们称之为 `'a seq`：元素类型为 `'a` 的序列的类型。暂且不管它实际上如何实现，把它当作抽象类型。由于输入以字符串的形式给出，我们显然需要操作

```ocaml
        of_string : string -> char seq
```

把字符串变换（或者说呈现）为字符的序列。假定它已经给出。同样，眼下重要的是类型，它代表数据流。

接下来我们要处理相邻字符的分组，这在本质上是有状态的：一个字符属于哪个组，取决于上下文，即它前面的字符或后面的字符。我们选择后者，假设有操作

```ocaml
        look_ahead : 'a seq -> ('a * 'a option) seq
```

它把序列的当前元素与下一个元素配对。下一个元素可能不存在（如果序列即将结束），因此用了允许值缺失的 `'a option` 类型。

于是分组本身就是插入组的分隔，由偷看下一个元素来决定：

```ocaml
        type 'a annot = Plain of 'a | Break of 'a
        let group : ('a * 'a option) seq -> 'a annot seq =
          map @@ function
                | (x,Some next) when x = next -> Plain x
                | (x,_)                       -> Break x
```

也就是说，我们把向前看过的序列变换为一个标注了组边界的元素序列：`Plain x` 表示当前组继续，`Break x` 表示 `x` 是其所在组的最后一个元素。下一个元素（如果有的话）开始一个新的组。（`'a annot` 类型也可以换一种方式实现，比如写成对 `'a * bool`。）我们还假设存在映射操作

```ocaml
        map : ('a -> 'b) -> 'a seq -> 'b seq
```

最后，我们要计数，这又需要状态（当前组中元素的个数），并在组边界处发出元组：

```ocaml
        let count : 'a annot seq -> ('a * int) seq =
          map_accum_filter 0 @@ fun cnt -> function
            | Plain x -> (None, cnt+1)
            | Break x -> (Some (x,cnt+1), 0)
```

组的分隔迫使输出（描述刚刚结束的那个组），并重置计数器。我们假设存在累积的映射—过滤操作，这在流处理中是相当常见的操作：

```ocaml
        map_accum_filter : 'state -> ('state -> 'a -> 'b option * 'state) -> 'a seq -> 'b seq
```

映射 `('state ->'a -> 'b option * 'state)` 接受当前状态和当前元素，返回一个元组，其中是可能经过变换的元素以及新状态。如果可能经过变换的元素是 `None`，输出流中就什么也不发出；不过状态照样推进。从它的类型看，`map_accum_filter` 像是“纯的”，采用函数式的状态传递。先记住这一点。

就这样了。问题的解答，即字符序列的游程编码，就是我们迄今为止发展出来的东西的复合：

```ocaml
        let rll = of_string >> look_ahead >> group >> count
```

它以简洁而显然正确的方式表达了问题。我们只需在这条链上再加一个观察操作，把得到的 `(char * int) seq` 变换为表，或者把它打印出来。

我们这个解答的一个优点是易于修改。例如，如果源字符串是 UTF-8 编码的，我们只需在流水线中再加一个操作：UTF-8 解码与字素聚类：

```ocaml
        utf_decode : char seq -> uchar seq
```

这留给读者作为练习。

要真正运行 `rll` 程序，我们必须兑现承诺：为 `'a seq` 选定一种具体表示，并实现我们为它假设的那些操作。用 OCaml 的话说，我们必须实现下面的签名：

```ocaml
        module type simple_seq = sig
          type 'a seq
          val of_string : string -> char seq
          val map : ('a -> 'b) -> 'a seq -> 'b seq
          val look_ahead : 'a seq -> ('a * 'a option) seq
          val map_accum_filter : 'state -> ('state ->'a -> 'b option * 'state) -> 'a seq -> 'b seq
          val iter : ('a -> unit) -> 'a seq -> unit
          val to_list : 'a seq -> 'a list
        end
```

原来 OCaml 标准库几乎提供了我们所需的一切：`Seq.t` 数据类型以及其上的映射、字符串与表的转换等操作。缺的是 `map_accum_filter` 和 `look_ahead`。不过，标准库提供了序列上的 `filter_map`。我们只需加上状态，用可变状态来实现：

```ocaml
        let map_accum_filter : 'state -> ('state -> 'a -> 'b option * 'state) -> 'a seq -> 'b seq =
          fun init f seq ->
            let stat = ref init in
            seq |> Seq.filter_map (fun a -> let (bo,st) = f !stat a in stat := st; bo)
```

`map_accum_filter` 整体上确实具有显式传递状态的“函数式”接口；不过它的实现是命令式的。清晰的规格说明与快速的实现之间并没有内在的冲突。剩下的 `look_ahead` 结果很容易借助 `map_accum_filter` 来表达（实现留给读者——或者请看所附代码）。

回顾我们的解答，可以注意到所有状态最终都被封装了起来。向前看所需的状态封装在 `look_ahead` 中。分组本身结果是无状态的。计数需要另一份状态。每个操作保有自己所需的状态，既不知道也不干涉其他操作的状态。

我们还注意到，这里没有循环，也没有递归函数。我们也不必处理终止条件。这是所有第 I 组解答的特点，早在 APL 中就已清楚地阐明：只说明如何改变一个集合的内容或形状，不要浪费时间去想怎样取得元素、把它们放到哪里。

我们的 `'a seq` 也可以实现为迭代器或生成器，通过 `for` 循环来组合——而且性能良好。就连 OCaml 的 `Seq.t` 也是按设计就能融合的（虽然不完全：仍然有中间数据结构，不过大小是常量）。如果使用比如 strymonas，就能做到完美的融合，它还能生成 C 代码。生成的代码如下。

```c
        void rll(const int64_t * aa_1,const int64_t al_2)
        {
           int64_t v_3 = 0;
           int64_t v_4 = 0;
           bool v_5 = 0;
           int64_t v_6 = 0;
           while (v_6 <= al_2)
           {
              int64_t t_7;
              t_7 = v_6;
              v_6++;
              if (t_7 < al_2)
              {
                 int64_t t_9;
                 t_9 = aa_1[t_7];
                 if (v_5)
                 {
                    int64_t t_10;
                    t_10 = v_4;
                    v_4 = t_9;
                    if (!(t_10 == t_9))
                    {
                       int64_t t_11;
                       t_11 = v_3;
                       v_3 = 0;
                       printf("%ld\n",(long)t_10);
                       printf("%ld\n",(long)(t_11 + 1));
                    }
                    else {
                            v_3++;
                    }
                 }
                 else {
                         v_4 = t_9;
                         v_5 = 1;
                 }
              }
              else {
                      if (v_5)
                      {
                         int64_t t_8;
                         t_8 = v_3;
                         v_3 = 0;
                         printf("%ld\n",(long)v_4);
                         printf("%ld\n",(long)(t_8 + 1));
                      }
              }
           }}
```

还有一件事：这一切第一次就成功运行了。

=== 参考文献

#link("https://okmij.org/ftp/Algorithms/apples.ml")[`apples.ml`]（4K） \
完整的源代码

#link("https://okmij.org/ftp/Algorithms/apples.c")[`apples.c`]（2K） \
strymonas 解法：生成的 C 代码。生成器见 strymonas 发行版中的 `examples/run-length-encoding` 目录。

#link("https://okmij.org/ftp/continuations/PPYield/index.html#pp")[Incremental, Linear Pretty-printing]（已收入本文集的《简单生成器：惰性求值的替代方案》） \
逐步发展流水线的方法可以走得相当远。上面这篇文献发展出一个相当不平凡的算法，具有难以达到的最优性能。
