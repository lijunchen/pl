#import "../common.typ": *

= 再为 for 循环说几句好话 <oleg-for-loop>

#note[原文：#link("https://okmij.org/ftp/Algorithms/for-loop.html")[More appreciation for a for-loop]，作者最后更新于 2025 年 2 月 13 日。]

#note[相关文章：本文集所收的《不定界 continuation 是余值而不是函数》，其中“由迭代得到递归”一节讲的是反方向的变换。]

自然数上非尾递归的原始递归方程组，可以机械地变换为高效的命令式 for 循环。这种方法由 J. N. Oliveira 阐明，本文加以讲解和推荐。这种方法很简单，不需要 continuation 传递变换和去函数化；也很一般，对所涉及的运算不作任何特定性质的假设，连结合律都不要求。

这是“抽象废话”一次出人意料地具体而有用的应用。

== 引言

规格说明写得直观，一看就知道是对的，再把它变换为快速的代码：这是软件开发的圣杯。例如，递归方程组常常是信号处理、数字逻辑、电路等的自然描述。然而对计算来说，命令式的循环要好得多。

怎样把相互原始递归的方程组变换为一阶尾递归计算（即换了个名字的 for 循环）？Danvy 极力倡导一种方法：先作 continuation 传递风格（CPS）变换，再作去函数化。不过，中间可能需要一步有创意的重排。Gibbons 指出，这一步重排往往依赖于结合律，而结合律一般并不成立。何况先在 CPS 变换中引入大量函数和闭包，然后再设法消除它们，也不大令人满意。

Oliveira 的方法则直接而一般，把自然数上相互原始递归的方程组变成 for 循环，不对运算作任何假设，连结合律都不要求。然而，他的解释夹在大量的范畴论分析之中，讲的是 for 循环组合子，既难以理解，也容易让人不屑一顾。“相互的 catamorphism”“指数伴随”之类的说法，往往让务实的程序员望而却步。

本页用更简单的说法、简单而有趣的例子来介绍 Oliveira 的方法。这样，它用起来就很容易，甚至有几分直观，不需要抽象代数的背景。（不过，有了这样的背景，就能体会到，这种方法比这里介绍的要一般得多。）

=== 参考文献

José N. Oliveira. A Note on the Under-Appreciated For-Loop \
Technical Report TR-HASLab:01:2020, HASLab/U.Minho and INESC TEC, 2020 \
#link("http://www.di.uminho.pt/~jno/ps/haslabtr202010.pdf")

== 缘起与经过

本文起因于两件接连发生的事。一是参加 \<Programming\>'23 会议，听 Jeremy Gibbons 关于 CPS、去函数化、累积和结合律的报告。他提到，把熟悉的阶乘“标准地”转换为累加器传递风格（它是尾递归的，可以用 for 循环来完成），从根本上依赖于乘法的结合律。因此，如果把乘法换成减法，这种转换就行不通了（Gibbons 把由此得到的函数称为“减阶乘”，subtractorial）。

第二件事是在 Gibbons 报告的前一天读了 Oliveira 那篇关于未受重视的 for 循环的札记。札记的主体是对 for 循环组合子的范畴论分析，说明它是自身的左对偶，或者一般地说，通过反变的指数伴随，Peano 递归与尾递归是伴随的。不过，引起我注意的是第 2 节，讲怎样从递归方程演算出 for 循环。其中有一句话很醒目：“在某种意义上，相互递归律 (7) 提示了我们，计算机程序中需要多少个全局变量，它们又是怎样从数学定义本身中‘诞生’的。”递归律和全局可变变量出现在同一句话里，这可不常见。

听了 Gibbons 的报告和减阶乘的挑战，我想起了 Oliveira 的札记。Oliveira 的方法能用在减阶乘上吗？缺乏结合律会不会成为绊脚石？报告结束后，我匆匆写下了演算过程。方法确实适用，而且用起来相当容易；不需要结合律。得到的代码似乎能用。可我并不相信它：它看起来太神奇了。

第二天早上，我试着换一种一目了然、显然可信的方式，推导出高效的减阶乘代码。关键词是推导：规格说明在直观上是恰当的，从它出发，每一步都显然正确，最后得到 for 循环代码。结果很容易就做到了。事实上，任何类阶乘的函数，即把二元运算应用于一列整数的函数，都可以转换为累加器传递风格，#emph[无需]对运算作任何假设。这种方法很简单，不需要 CPS 变换或去函数化，我一向觉得这两步分散注意力。

然后我把这样推导出的 for 循环代码，与前一天晚上用 Oliveira 的方法演算出的结果作了比较。令我吃惊的是，两者#emph[完全相同]。

=== 参考文献

Jeremy Gibbons. Continuation-Passing Style, Defunctionalization, Accumulations, and Associativity \
`<Programming>`'23, Tokyo, Japan, March 15, 2023. Vol 6.

José N. Oliveira. A Note on the Under-Appreciated For-Loop \
Technical Report TR-HASLab:01:2020, HASLab/U.Minho and INESC TEC, 2020 \
#link("http://www.di.uminho.pt/~jno/ps/haslabtr202010.pdf")

J.N. Oliveira. Program Design by Calculation, 2019 \
Draft of textbook in preparation, current version: October 2019 Informatics Department, University of Minho \
#link("http://www.di.uminho.pt/~jno/ps/pdbc.pdf")

#link("https://okmij.org/ftp/continuations/undelimited.html#iter-recur")[recursion from iteration]（已收入本文集的《不定界 continuation 是余值而不是函数》） \
反方向的变换

== 把任何类阶乘函数写成 for 循环

先用一目了然、显然可信的方式，推导出减阶乘的 for 循环代码。事实上我们将说明，任何类阶乘的函数，即把二元运算应用于一列整数的函数，都可以转换为累加器传递风格，#emph[无需]对运算作任何假设。特别地，不要求结合律。

这种方法很简单，不需要 CPS 变换或去函数化。不过它是专门针对类阶乘函数的。更一般的方法见后面几节。

减阶乘与阶乘相似，只是把乘法换成减法（并且基本情形是 0 而不是 1）：

```ocaml
        let rec subt n = if n = 0 then 0 else n - subt (n-1)
        subt 5;;
            - : int = 3
        subt 9;;
            - : int = 5
```

为确保我们的解法不依赖于减法的某个特定性质（虽然减法的性质也没有多少），我们推广到任意的运算 `op` 和任意的初值 `z`：

```ocaml
        let rec gfac (op:int->'a->'a) (z:'a) n : 'a =
            if n = 0 then z else op n (gfac op z (n-1))
```

于是 `gfac ( * ) 1` 就是熟悉的阶乘，`gfac (-) 0` 就是减阶乘。一般地，`op` 的第二个参数（及其结果）不必是整数。可喜的是，这样推广之后就看得出，`gfac` 是右折叠。这里采用 OCaml 的表述

```ocaml
        val List.fold_right : ('a -> 'b -> 'b) -> 'a list -> 'b -> 'b
```

它具有性质

```ocaml
        List.fold_right op [] z     ≡ z
        List.fold_right op (h::t) z ≡ op h (List.fold_right op t z)
```

事实上，这两条性质#emph[唯一地]定义了右折叠：这就是所谓的泛性质。我们的 `gfac` 有类似的性质：

```ocaml
        gfac op z 0     ≡ z
        gfac op z (n+1) ≡ op (n+1) (gfac op z n)
```

既然相似，`gfac` 应当可以表示为右折叠；事实上，由泛性质就能证明：

```ocaml
        let gfac op z n = List.fold_right op (List.init n (fun i -> n - i)) z
```

括号中的 `List.init` 表达式返回列表 `[n;n-1;...1]`：

```ocaml
        List.init 5 (fun i -> 5 - i);;
            - : int list = [5; 4; 3; 2; 1]
```

这看上去像是朝错误的方向迈了一步：右折叠不是尾递归的，因而并不显然对应于一个循环。而且，我们引入了列表 `[n;n-1;...1]` 作为中间数据结构，构造它要花时间和内存。

然而，离解答只差一步了。（有穷列表上的）右折叠总可以转换为反转后的列表上的左折叠。左折叠在 OCaml 中表述为

```ocaml
        List.fold_left : ('a -> 'b -> 'a) -> 'a -> 'b list -> 'a
```

由下面的递归方程定义#footnote[译注　第二个方程原文写作 `List.fold_left op t (op z h)`，参数顺序有误，这里按 `fold_left` 的签名改正。]

```ocaml
        List.fold_left op z []     ≡ z
        List.fold_left op z (h::t) ≡ List.fold_left op (op z h) t
```

它显然是尾递归的。右折叠与左折叠之间的联系，从下图（以一个三元素的列表为例）可以看得很清楚：

```ocaml
        List.fold_right ⊕ [a;b;c] z  ≡ (a ⊕ (b ⊕ (c ⊕ z))) ≡ ((z ⊖ c) ⊖ b) ⊖ a
        List.fold_left ⊖ z [a;b;c]   ≡ (((z ⊖ a) ⊖ b) ⊖ c)
```

其中 `⊕` 是任意的二元运算，用中缀写法，`⊖` 是参数颠倒后的同一运算。我们强调，对 `⊕` 的性质#emph[没有]作任何假设。

于是我们得到

```ocaml
        let gfac op z n = List.fold_left (Fun.flip op) z (List.init n (fun i -> i+1))
```

其中 `List.init n (fun i -> i+1)` 是列表 `[1;...n]`。就是这样。左折叠，特别是在列表 `[1;...n]` 上的左折叠，就是改头换面的带累加器的 for 循环：循环下标就是列表元素。因此

```ocaml
        let gfac op z n = for_loop 1 n op z
```

其中函数式风格的 for 循环是

```ocaml
        let for_loop (from:int) (to_:int) (op:int->'a->'a) (z:'a) : 'a =
            let rec loop acc i = if i > to_ then acc else loop (op i acc) (i+1)
            in loop z from
```

命令式风格的 for 循环更为人熟悉：

```ocaml
        let for_loop (from:int) (to_:int) (op:int->'a->'a) (z:'a) : 'a =
          let acc = ref z in
          for i = from to to_ do acc := op i !acc done; !acc
```

具体回到减阶乘，它可以这样计算：

```ocaml
        let subt n =
          let acc = ref 0 in
          for i = 1 to n do acc := i - !acc done; !acc

        subt 5;;
            - : int = 3
        subt 9;;
            - : int = 5
```

=== 参考文献

Graham Hutton. A tutorial on the universality and expressiveness of fold \
Journal of Functional Programming, 9(4):355-372, Cambridge University Press, July 1999.

== 演算 for 循环

现在我们转向 Oliveira 的方法，他的札记在第 2 节中谈到了它。本页的这一节讲解这种方法；下一节把它应用于减阶乘；再下一节考虑一个更复杂的例子。

Oliveira 的方法表达为一个相当晦涩的方程，称为相互递归律：

```
                                  ⎧ f ⋅ in  = h ⋅ F <f,g>
          <f,g> = ⦇ <h,k> ⦈   ⇔   ⎨
                                  ⎩ g ⋅ in  = k ⋅ F <f,g>
```

下面用更熟悉的记法说明它在自然数上的含义。（相互递归律更为一般：它适用于任何归纳数据类型。）假设函数 `f : int -> a` 和 `g : int -> b`（`a` 和 `b` 是某些类型）由下面的递归方程组定义：

```ocaml
        f 0     = zf
        f (n+1) = s (f n) (g n)
        g 0     = zg
        g (n+1) = t (f n) (g n)
```

其中 `zf : a` 和 `zg : b` 是某些值，`s : a -> b -> a` 和 `t : a -> b -> b` 是某些函数。那么 `f n` 和 `g n` 可以用 for 循环来计算：

```ocaml
        (f n, g n) = for_loop 0 (n-1) (fun _ (x,y) -> (s x y, t x y)) (zf,zg)
```

这里再提醒一下，

```ocaml
        let for_loop (from:int) (to_:int) (op:int->'a->'a) (z:'a) : 'a =
          let acc = ref z in
          for i = from to to_ do acc := op i !acc done; !acc
```

换句话说，`f n` 和 `g n` 由这样一个 for 循环算出：状态从 `zf` 和 `zg` 开始，由 s 和 t 这一对函数来更新。

接下来两节把这种方法应用到具体的例子上。本节余下的部分可以跳过，它解释相互递归律的记法，并说明怎样从中得出上面的递归方程。

先说记法。两个函数 `f:a->c` 和 `g:b->d`（`a`、`b`、`c`、`d` 是某些类型）的积记作 `f*g : a*b -> c*d`。它是如下定义的函数

```ocaml
        (f*g) (x,y) = (f x, g y)
```

其中 `(x,y)` 是序对的记法（与 OCaml 中一样）。我们也可以把函数配成元组：如果 `h1: a->c` 而 `h2: a->d`（参数类型必须相同），它们的配组 `<h1,h2> : a -> c*d` 是如下定义的函数

```ocaml
        <h1,h2> x = (h1 x, h2 x)
```

我们用 `a+b` 表示类型 `a` 和 `b` 的不交并（在 OCaml 中的记法是数据类型 `(a,b) either`，构造子为 `Left` 和 `Right`）。同样的记法推广到函数（如上面的 `f` 和 `g`）：`f+g : a+b -> c+d` 是函数

```ocaml
        (f+g) (Left x)  = Left (f x)
        (f+g) (Right y) = Right (g y)
```

如果 `h1' : a -> c` 而 `h2' : b -> c`（结果类型必须相同），它们的余配组 `[h1',h2'] : a+b -> c` 定义为

```ocaml
        [h1',h2'] (Left x)  = h1' x
        [h1',h2'] (Right y) = h2' y
```

因此，余配组对应于分情形分析。

如果我们关心的是自然数上的 for 循环，那么相互递归律中其余的记法是

```ocaml
        in  = [const 0, succ]
        F X = 1 + X
```

用某个函数 `f` 代换 `X`，就更容易理解 `F X` 做什么。于是，纯形式地，`F f` 是 `1 + f`，其中 `1` 是常函数。换句话说，`F f` 是函数

```ocaml
        (1+f) (Left x)  = c
        (1+f) (Right y) = f y
```

其中 `c` 是与 `1` 关联的常量。

现在可以对付相互递归律了。从下式开始

```
        f ⋅ in  = h ⋅ F <f,g>
```

设 `f : int -> a`。左边的意思是：

```
        (f ⋅ in) = f ⋅ [const 0 n, succ n] = [f ⋅ const 0, f ⋅ succ]
                 = [const (f 0), f ⋅ succ]
```

因为不难看出，函数复合可以分配到配组之中。右边则是

```
        h ⋅ F <f,g> = h ⋅ (1 + <f,g>)
```

`(1 + <f,g>)` 产生的是一个和，因此 `h` 必须是一个接受和的函数，也就是做分情形分析的函数。任何这样的函数都可以表示为某两个函数 `s'` 和 `s` 的余配组 `h = [s',s]`。接着处理右边：

```
        [s',s] ⋅ F <f,g> = [s',s] ⋅ (1 + <f,g>) = [s'⋅1, s⋅<f,g>]
                         = [const (s' c), s⋅<f,g>]
```

左右两边必须相等，由此得出：

```
        f 0      = s' c
        f ⋅ succ = s⋅<f,g>
```

把结果 `s' c` 称为 `zf`。对第二行，把两边都应用到 `n` 上。结果是：

```
        f 0     = zf
        f (n+1) = s (f n, g n)
```

这正是前面见过的 `f` 的递归方程。方程 `g ⋅ in = k ⋅ F <f,g>` 可以类似地理解。

一旦弄清了 `h = [s',s]`（以及类似地，`k = [t',t]`）是什么，相互递归律中

```
        <f,g> = ⦇ <h,k> ⦈
```

这一部分就是说，`f` 和 `g` 可以用一个以序对为状态的 fold 来计算：状态即当前步 `n` 处 `f n` 和 `g n` 的值。初始状态由 `s'` 和 `t'` 决定，由 `s` 和 `t` 来更新。自然数上的 fold 就是 for 循环（正如 Oliveira 的札记在开头所解释的）。

== 演算减阶乘

本节应用刚刚学到的技术，演算出减阶乘的 for 循环。实际上，我们把相互递归律应用于一般的 `gfac`，回忆一下，它的定义是

```ocaml
        let rec gfac (op:int->'a->'a) (z:'a) n : 'a =
            if n = 0 then z else op n (gfac op z (n-1))
```

把 `gfac op z n` 记作 `f n`，上面的 OCaml 代码可以改写为如下方程：

```ocaml
        f 0 = z
        f n = op n (f (n-1))
```

可以调整成与相互递归律相符的形式：

```ocaml
        f 0     = z
        f (n+1) = op (n+1) (f n)
```

右边应当只包含应用于 `n` 的函数，可这里有 `n+1`。因此必须引入另一个函数 `g n = n+1`，它也可以用类似的递归方程来定义：

```ocaml
        f 0     = z
        f (n+1) = op (g n) (f n)
        g 0     = 1
        g (n+1) = 1 + g n
```

这些方程与相互递归律相符；函数 `s` 是 `fun x y -> op y x`，`t` 是后继。我们立即得到

```ocaml
        let gfac op z n =
         let (fn, gn) = for_loop 0 (n-1) (fun _ (x,y) -> (op y x, y+1)) (z,1)
         in fn
```

或者展开来写

```ocaml
        let gfac op z n =
          let fn = ref z in
          let gn = ref 1 in
          for i = 0 to (n-1) do
            fn := op !gn !fn;
            gn := !gn + 1
        done; !fn
```

可以注意到，`gn` 的当前值是 `i+1`，其中 `i` 是循环下标。于是代码可以简化为

```ocaml
        let gfac op z n =
          let fn = ref z in
          for i = 1 to n do
            fn := op i !fn
        done; !fn
```

这正是我们在“把任何类阶乘函数写成 for 循环”一节中推导出来的。

== 再举一例

再用一个更有意思的例子来试试相互递归律：用 Taylor 级数展开计算余弦的估计值。Oliveira 的札记提到了这个例子，但没有给出推导。

```
        cos x = SUM_{i=0} (-1)^i / (2i)! x^(2i)
```

设 `x` 固定；令 `f n` 为 `cos x` 的一个近似：从 `i=0` 到 `i=n` 的部分和。立即有

```
        f 0     = 1
        f (n+1) = (f n) + (-1)^(n+1) / (2n+2)! x^(2n+2)
```

第二行中的第二项看上去是 `n` 的一个复杂函数；称之为 `g`。我们看到

```
        g 0     = (-1)^(1) / 2! x^2 = -x^2/2
        g (n+1) = (-1)^(n+2) / (2n+4)! x^(2n+4)
                = - (-1)^(n+1)/((2n+2)! (2n+3) (2n+4)) x^(2n+2) x^2
                = (g n) (- x^2/((2n+3)(2n+4)))
                = (g n) (- x^2/(h n))
```

这里引入了 `h n = (2n+3)(2n+4)`。这是个相当简单的函数，并不需要归纳地计算。不过为了举例，我们还是这样做：

```
        h 0     = 12
        h (n+1) = (2n+3+2)(2n+4+2) = (h n) + 8n + 18
```

最后，引入 `k n = 8n + 18` 并算出

```
        k 0     = 18
        k (n+1) = k n + 8
```

把所有方程收集起来，应用相互递归律，得到：

```ocaml
        let cosn x n =
         let x2 = -. x *. x  in
         let (fn, gn, hn, kn) =
           for_loop 0 (n-1)
                (fun _ (f,g,h,k) -> (f+.g, g*.x2/. float_of_int h, h+k, k+8))
                (1., x2 /. 2., 12, 18)
         in fn
```

或者命令式地写成

```ocaml
        let cosn x n =
          let x2 = -. x *. x in
          let fn = ref 1. and gn = ref (x2 /. 2.) and hn = ref 12 and kn = ref 18 in
          for i = 0 to n-1 do
            fn := !fn +. !gn;
            gn := !gn *. x2 /. float_of_int !hn;
            hn := !hn + !kn;
            kn := !kn + 8
        done; !fn

        cosn (Float.pi /. 3.) 5;;
        - : float = 0.499999996390943224
```

每次迭代的工作量是常量：一次浮点加法、一次乘法、一次除法，以及几次整数加法。没看过推导的人，会觉得代码中 `12`、`18` 这样的常量很奇怪，像是凭空冒出来的。

由于循环下标没有用到，我们可以把循环改成 while 循环，一直迭代到与前一个 `cos x` 估计值之差足够小为止：

```ocaml
        let cosn eps x =
          let x2 = -. x *. x in
          let fn = ref 1. and gn = ref (x2 /. 2.) and hn = ref 12 and kn = ref 18 in
          while Float.abs !gn > eps do
            fn := !fn +. !gn;
            gn := !gn *. x2 /. float_of_int !hn;
            hn := !hn + !kn;
            kn := !kn + 8
        done; !fn

        cosn 1e-10 (Float.pi /. 3.);;
        - : float = 0.500000000021777691
```
