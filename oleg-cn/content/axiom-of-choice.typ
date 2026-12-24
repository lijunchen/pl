#import "../common.typ": *

= 选择公理：集合的黑箱 API <oleg-axiom-of-choice>

#note[原文：#link("https://okmij.org/ftp/Computation/axiom-of-choice.txt")[The Axiom of Choice]，写于 2004 年 12 月 23 日，附录为后来所加。索引页条目见 #link("https://okmij.org/ftp/Computation/#Axiom-of-Choice")[Axiom of Choice as a black-box cursor-like Set API]（已收入本文集的《程序设计与计算》）。]

昨天读《Alfred Tarski: Life and Logic》（Anita Burdman Feferman、Solomon Feferman 著），其中有一篇插曲写得极好。我想我终于弄懂了选择公理：它是集合的黑箱 API。

假设有一个集合 S，而且我们确知它是集合，而不是大类。典型的集合 API 包含一个成员资格谓词。有人说，成员资格谓词就是集合的全部表示（只要该谓词的定义域也是集合）。但这种表示有欠缺：它只能检验定义域中的某个元素在不在集合里。除非碰巧“猜”中，否则连集合的一个元素也找不出来。一般说来，甚至说不出集合是不是空的（如果成员资格谓词是 `const False`，定义域又是无穷的，就永远无法确知集合真的是空的）。

摆脱这个困境的一条路是白箱。我们应当能看到集合 S 是怎样构造出来的，也就是对空集或全体自然数的集合施用了哪些原语操作（并、积、和、选取、幂集）。这样就能找出集合的一个元素，或者判定集合是不是空的。

另一条路是黑箱。集合是怎样构造的，我们看不到，但手里有一个方法，能返回集合的一个元素。所以，选择公理就是给集合的 API 添上一个函数：`Set e -> Maybe e`。有了选择公理，就能从外延上来处理集合。从这个意义上说，选择公理十分自然（我从来没觉得它有什么问题）。

用 Datalog 的说法：集合 Foo 由一元谓词 `foo(X)` 表示。没有选择公理，就得假定这个谓词是不安全的，也就是说，调用它时 `X` 必须已经完全实例化。所以 `foo/1` 只能用在这样的上下文里：

```prolog
domain(X), foo(X)
```

其中 `domain/1` 枚举定义域，例如

```prolog
domain(zero). domain(succ(N)) :- domain(N).
```

有了选择公理，就可以假定谓词 `foo/1` 是安全的，于是 `foo(X)` 能以任何模式使用，不管 `X` 是否已绑定。

细想起来，`msplit`［\*］这个玩意儿也可以看作选择公理的体现。

［\*］Backtracking, Interleaving, and Terminating Monad Transformers (Functional Pearl)，与单中杰、Daniel P. Friedman 和 Amr Sabry 合著。ICFP'05。

== 附录

最近，Neelakantan Krishnaswami 于 2005 年 11 月 28 日在新闻组 comp.lang.functional 上发表了帖子“Re: FP-style map over set”，引入了函数 `choose`，把它当作集合 API 不可缺少的一部分。有了这个函数，就能用等式、用代数的方法对集合推理。以下是帖子的长篇摘录：

#quote(block: true)[
所以，列表与有穷集合的区别在于：列表是自由代数，集合则不是。类型为 `t` 的元素的列表可以用下面的签名来构造：

```
nil : set
add : t * set -> set
```

用 `nil` 和 `add` 建起来的列表之间，除了自反性，没有任何等式。有穷集合也由这两个函数符号生成，但它还满足两条等式：

```
forall x, y, rest. add x (add y rest) == (add y (add x rest))
```

以及

```
forall x, rest. add x (add x rest) == add x rest
```

第一条等式说，改变插入的次序不会改变值；第二条说，同一个元素添加多次也不会改变值。（正因为有第二条等式，集合才要求元素能判断相等。）

假定有一个函数

```
choose : set -> (t * set) option
```

满足等式

```
choose nil == None
```

以及

```
forall x, rest. there exist x', rest'.
  (add x rest) == (add x' rest') and
  (x' not in rest') and
  choose (add x rest) == Some(x', rest')
```

那么就可以用显而易见的方式定义一个完全合格的 `map` 函数：

```sml
fun map f list =
  case choose list of
    None => nil
  | Some(x', rest') => add x' (map f rest')
```

现在，对有穷集合中不同元素的个数做一个简单的归纳，就能证明 `map` 是正确的。用代数方法规定集合还有别的途径，但这一种就很好用：可以定义 `map`、`union` 等等，也比较容易证明它们具有所要的性质。

……

这里我们非常小心地#emph[没有]说

```
choose (add x rest) == Some(x, rest)
```

而是用存在量词来表达：`choose` 返回集合中的某个元素，但不一定是“最近插入的”那个。细想一下就会明白，既然插入的次序无关紧要，我们也就#emph[不可能]承诺这样的行为。]
