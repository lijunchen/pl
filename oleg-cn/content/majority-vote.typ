#import "../common.typ": *

= Boyer–Moore 多数投票 <oleg-majority-vote>

#note[原文：#link("https://okmij.org/ftp/Algorithms/map-monoid-reduce.html#BM")[Boyer-Moore majority voting]，选自 Parallel Fun with Monoids，作者最后更新于 2026 年 10 月 7 日。]

Boyer–Moore 多数投票是在一个序列中找出多数元素的算法。所谓多数元素，就是出现次数超过一半的元素。算法只需扫一遍序列，用常量的工作空间。有一点得记住：#emph[如果有]多数元素，返回的就是它。序列到底有没有多数元素，算法#emph[一般说来]是答不上来的。没有多数元素时，返回值可以是随便哪个元素，甚至未必是出现次数最多的那个。所以一般还得把序列再扫一遍，数数返回的元素到底出现了几次，核实它确是多数元素。有些场合第二遍可以省，也有些场合压根儿用不着。

Boyer–Moore 算法被称为流算法的典范，天生就是顺序的。因此，下面这件事或许会叫人意外：它可以表成幺半群上的归约，因而并行做起来也一样高效——事实上，要多容易并行就有多容易。用幺半群归约来实现倒真简单。费事的是要说服自己，无论什么情形，这个实现都行得通，算出来的都对。

Boyer–Moore 算法是一台状态机，把输入一个元素一个元素地吃进去处理。所以可以用 fold 实现（假定输入是一个非空表）：

```ocaml
    let bm : 'a list -> 'a = function h::t ->
      let fsm (c,m) x =
          if c = 0 then (1,x)
          else if m = x then (c+1,m)
          else (c-1,m)
      in List.fold_left fsm (1,h) t >> snd
```

状态由计数器 `c` 和多数元素的候选者 `m` 组成。算法结束，整个序列都扫过了，`m` 就是多数元素（如果序列有的话）。结束时，倘若计数器 `c` 超过序列长度的一半，序列必有多数元素，而且就是 `m`。否则，还得再扫一遍序列，核实 `m` 确是多数元素。要是事先知道多数元素存在——或者，不存在时随便给哪个元素我们都满意——核实的这一遍也就用不着了。

算法看起来天生是顺序的，其实可以表成幺半群归约。这个幺半群既简单又高效：

```ocaml
    type 'a bm = int * 'a
    type t = a bm
    let zero = (0,z)
    let op (c1,m1) (c2,m2) =
     if c1 = 0 then (c2,m2) else
     if c2 = 0 then (c1,m1) else
     if m1 = m2 then (c1+c2,m1) else
     if c1 > c2 then (c1-c2, m1) else
     (c2-c1, m2)
    type ix = a
    let gen x = (1,x)
    let opgen m x = op m (gen x)
```

幺半群的元素（载体集的成员）是对，由一个自然数 `c` 和一个序列元素 `m` 组成。`c` 是零时，`m` 取什么都行。上面的代码用 `z` 表示这么一个任取的元素。我们本来可以给幺半群的载体集定义一种讲究些的数据类型，或是用 `'a option`，省得非指定这个元素不可。那样一来下面的推理就要乱些，为了看得清楚，我们还是用上面的定义。

不难看出，`op` 是交换的，`zero` 也的确是 `op` 的单位元。可是 `op` 满足结合律吗？也就是说，`bm_monoid` 真是个幺半群吗？试一下就知道了：

```ocaml
    let m1 = (2,10) and m2 = (3,9) and m3 = (2,8)
    op (op m1 m2) m3  ⇝ (1, 8)
    op m1 (op m2 m3)  ⇝ (1, 10)
```

很遗憾，`bm_monoid` 不是幺半群。

不卖关子了，结果是，`bm_monoid` “按道理”算是个幺半群，用它归约，在所有情形下确实都能给出正确的结果。要证明这一点，可就没那么直截了当了。

为了证明，我们把 `bm_monoid` 扩充一下：

```ocaml
    type 'a ebm = int * 'a * ('a*'a) list
    type t = a ebm
    let zero = (0,z,[])
    let op (c1,m1,l1) (c2,m2,l2) =
     if c1 = 0 then (c2,m2,l1@l2) else
     if c2 = 0 then (c1,m1,l1@l2) else
     if m1 = m2 then (c1+c2,m1,l1@l2) else
     if c1 > c2 then (c1-c2, m1, repeat c2 (m1,m2) @ l1 @ l2) else
     (c2-c1, m2, repeat c1 (m1,m2) @ l1 @ l2)
    type ix = a
    let gen x = (1,x,[])
    let opgen m x = op m (gen x)
```

这里的中缀运算 `@` 是表拼接，`repeat (n:int) (x:'a) : 'a list` 产生一个长为 `n`、元素全等于 `x` 的表。

`bm_monoid_ext` 的载体集是 `'a ebm`，即由自然数 `c`、序列元素 `m` 和一个对的表组成的三元组。每一对的两个分量得互不相同（也就是说，任取一对，它的 `fst` 不等于它的 `snd`）。注意，`op` 保持这样一条不变式：`l` 中每一对的两个分量都互不相同。

这样扩充出来的 `bm_monoid_ext`，它的运算 `op` 还是不满足结合律。`bm_monoid_ext` 不光不是幺半群，效率也不高：`op` 中的表拼接，空间和时间都不是常量。

我们在这个集合上引入关系 ≈，定义如下：`x ≈ y` 当且仅当 `flatten x` 等于 `flatten y`，其中

```ocaml
    let flatten : 'a ebm -> 'a multiset = fun (c,m,l) ->
      repeat c m @ List.map fst l @ List.map snd l
```

也就是说，`flatten x` 把 `x` 里提到的所有元素收在一个#emph[多重集]里。因此，`x ≈ y` 当且仅当 `x` 的元素组成的多重集等于 `y` 的元素组成的多重集。很容易看出，关系 `≈` 是自反、对称、传递的。#footnote[译注　原文把后两条写成了“交换、结合”。] 也就是说，它是个等价关系。它还有下面这些对我们有用的性质。

#strong[命题]　模 `≈`，`bm_monoid_ext` 是一个幺半群。也就是说，

```
    op (0,z,[]) (c,m,l) ≈ op (c,m,l) (0,z,[]) ≈ (c,m,l)
    op (c1,m1,l1) (op (c2,m2,l2) (c3,m3,l3)) ≈ op (op (c1,m1,l1) (c2,m2,l2)) (c3,m3,l3)
```

结合律从下面这个事实就能推出：`op` 保留了出现在 `(c,m,l)` 里的元素，连各自出现的重数也一并保留了（而多重集的合并满足结合律）。#footnote[译注　原文作“多重集的相等满足结合律”，这里按文意译作“合并”。]

再者，就找多数元素这个任务而言，`≈` 是#emph[充分的]。

#strong[命题（充分性）]　如果 `(c1,m1,l1) ≈ (c2,m2,l2)`，而且多重集 `flatten (c1,m1,l1)` 有多数元素，那么 `c1>0`、`c2>0`，并且 `m1=m2`。非形式地说，`≈` 保持所找到的多数元素（如果存在的话）。这条命题由序列的置换不改变多数元素这一事实和下面的表示引理推出。

#strong[引理（表示）]　如果序列（多重集）`flatten (c,m,l)` 有多数元素，那么 `c>0`，而且 `m` 就是多数元素。

关键的想法是，`(c,m,l)` 表示多重集 `flatten (c,m,l)` 的一个#emph[划分]。具体说来，是把多重集分成一对对互不相同的元素和剩下的部分（有剩余的话，就是某个特定元素 `m` 的一份或多份拷贝）。这样的划分一般不唯一。试看序列 `[1; 2; 3; 3; 3]` 和它的两个划分 `(1,3,[(1,3);(2,3)])` 与 `(3,3,[(1,2)])`。#footnote[译注　原文此处把 `flatten (c,m,l)` 简写作 `flatten m`，又把第一个划分的前两项写成了 `3,1`。按上面的定义，配对后只剩一个 3，故应为 `1,3`。] 不过，这样的划分总有引理中所说的性质。

证明时注意，若 `l` 这个由分量互异的对组成的表有 `n` 项，就共有 `2*n` 个值。这些值不见得全都不同。不过，不会有哪个值出现超过 `n` 次，否则按鸽巢原理，`l` 里总得有一对的两个分量相等。因此，在 `(c,m,l)` 里出现的、异于 `m` 的任何值（当 `c>0` 时）都不可能是多数元素。要是有多数元素，就非得是 `m` 不可，而且 `c>0`。

我们的证明受了 Boyer 和 Moore 原来的证明的启发。不过他们用的是归纳法（对顺序算法很合适）。我们用的是等式推理（还有鸽巢原理），没用归纳法。

说句题外话，乍看之下，计算机科学用的证明方法似乎只有归纳法——许多广为采用的教科书除归纳法外别的什么都不讲。依我看，归纳法用得太多了。数学里还有许多别的证明方法。

最后一步是注意到，`bm_monoid_ext` 中我们真正关心的那部分——元素 `m` 和计数 `c`——算起来根本用不着表 `l`。可以说这个表是个“幽灵”表，证明正确性才需要它，计算多数元素却用不着。因此我们可以把它省掉，回到 `bm_monoid`。

归根结底，多数投票可以在幺半群 `bm_monoid` 上用 map-reduce 来做。它和原来的 Boyer–Moore 算法一样高效：序列只扫一遍，所用工作空间是一个很小的常量。不过，输入可以任意分给手头的各个工作者，让他们并行地找，彼此既不干扰，也不依赖。多数投票要多容易并行就有多容易。

== 参考文献

#link("https://en.wikipedia.org/wiki/Boyer%E2%80%93Moore_majority_vote_algorithm")

#link("https://okmij.org/ftp/Algorithms/monoid_reduce.ml")[`monoid_reduce.ml`]（42K） \
全文的完整代码

Lambert Meertens: Reducing hopeful majority. The Squiggolist, 1(1):5, 1989 \
#link("https://www.kestrel.edu/people/meertens/publications/papers/Reducing_hopeful_majority.pdf") \
这篇论文也注意到了结合律不成立，借助非确定性非形式地论证了要保证一致并不需要结合律。我们用分量互异的对组成的“幽灵”表，说明了怎样不用非确定性，就能在形式上把结合律找回来。能定义出等价关系 `≈`，关键就在这个“幽灵”表。
