#import "../common.typ": *

= 不动点组合子的多副面孔 <oleg-fixed-point-combinators>

#note[原文：#link("https://okmij.org/ftp/Computation/fixed-point-combinators.html")[Many faces of the fixed-point combinator]，作者最后更新于 2024 年 12 月 7 日。]

#note[相关文章：本文集所收的#link("https://okmij.org/ftp/meta-programming/Quines.html")[《自我引用的不动点：Scheme 与 MetaOCaml 中的 quine》]；#link("https://okmij.org/ftp/Computation/overriding-selfapplication.html")[《用 Y 覆盖自应用》]，讲实际程序中的 Y；本文集所收的《不定界 continuation 是余值而不是函数》的最后一节“自应用是 `call/cc` 的不动点”。]

== 在实用的有类型语言中写出不动点组合子的种种方法

不动点组合子虽然可以赋予简单类型或多态类型，却无法写成简单类型 lambda 演算或 System F 中的表达式。事实上，当初把类型引入 lambda 演算，正是为了让不动点组合子无法表达。

（无类型）lambda 演算原本是为了把数学形式化。后来人们发现了一个表达式（后称 `fix`），它对任意项 `f`——包括否定 `neg`——都满足 `fix f = f (fix f)`。在后一种情形下，我们得到 `fix neg = neg (fix neg)`：项 `fix neg` 等于它自身的否定。含有说谎者悖论的演算，似乎不适合作为逻辑基础。

不动点组合子，即一般递归，虽然在逻辑上不一致，用来写程序却方便得不得了。我们只需接受得不到结果的可能性，即程序永远循环下去。因此，许多实用的程序设计语言都把这个组合子——或与之等价的语法糖，如递归绑定——作为原语引入。毕竟，在 System F、Hindley–Milner 以及其他许多类型系统中，不动点组合子都是可定型的：引入它不会破坏类型系统。

在 OCaml 或 Haskell 这样的语言中，内建的递归绑定并不是写出不动点组合子的唯一途径。事实上还有许多别的途径——比人们预想的还要多。

下面的代码演示了在 OCaml 中表达完全多态的不动点组合子的各种方法：从平淡无奇的到高深的。我们的方法明确地以自应用为基础。代码的大部分着重于借助同构递归的数据类型来模拟（等价）递归类型。我们也探讨等价递归类型：显式的等价递归类型，以及可变状态或异常背后的定界 continuation 中所固有的等价递归类型。我们顺带介绍两种不大为人所知的不动点组合子表达方式：借助可变状态（见代码中的 `FixReferenceA`）和借助异常。

用同构递归的数据类型来写 `fix`，在 Haskell 中同样可行。另一方面，在 Haskell 中借助可变状态或异常就不那么好用了——至少当目标是写出纯的 `fix` 而不是单子的 `mfix` 时是这样。然而令人意外的是，如果使用惰性的 `ST` 单子，`ST` 引用单元能让我们写出纯的 `fix`。纯的 `fix` 也可以用类型类和类型族写出来。

=== 参考文献

#link("https://okmij.org/ftp/ML/fixpoints.ml")[`fixpoints.ml`]（7K） \
带注释的完整 OCaml 代码 \
这些代码受到 Julien Signoles 编写的 Omega 实现的启发和影响。Jacques Carette 在 2005 年 11 月 22 日（星期二）发布在 caml-list 上的一条消息中提到过这些代码。

#link("https://okmij.org/ftp/Haskell/Fix.hs")[`Fix.hs`]（3K） \
在 Haskell 中不借助值递归定义不动点组合子

== 用于相互递归的最简单的多变元不动点组合子

多变元（polyvariadic）不动点组合子表达相互递归，求出若干个项的相互最小不动点。我们系统地推导出一个多变元不动点组合子，它是一个真正的 lambda 项，不含任何“省略号”。不动点组合子不只是学术上的奇物：它能透明地引入记忆化，这在动态规划和高效的语法分析中至关重要。我们为 Scheme、OCaml 和 Haskell 开发多变元不动点组合子。主要的推导用 OCaml 进行：严格性让人留意发散，类型让人留意错误。我们的多变元组合子比 Queinnec 和 Goldberg 开发的那些明显简单。

文献中的多变元不动点组合子常常借助“...”即省略号来表述。例如，

```scheme
        (letrec
           ((f1 e1)
            (f2 e2)
            ...
            (fn en)
           )
         e)
```

借助显式的多变元不动点（下面记作 `Y*`），#emph[模式化地]表示为

```scheme
        (let ((fs (Y* (lambda (f1 f2 ... fn) e1) ... (lambda (f1 f2 ... fn) en))))
          (apply (lambda (f1 f2 ... fn) e) fs))
```

相互不动点组合子当然可以写成真正的 lambda 项，而不求助于省略号这种元语言操作。我们给出这样一个 lambda 项，它是迄今为止最简单的。

我们先回顾普通的一般递归如何借助普通的不动点组合子来表示。像 `fact` 这样的递归函数

```ocaml
        let rec fact : int -> int = fun n -> if n <= 0 then 1 else n * fact (n-1)
```

首先要改写成所谓的“开放递归风格”，为递归出现引入显式的参数：

```ocaml
        let open_fact : (int -> int) -> int -> int = fun self n ->
         if n <= 0 then 1 else n * self (n-1)
```

这个函数不再是递归的。然后由不动点组合子

```ocaml
        val fix : (('a->'b) -> ('a->'b)) -> ('a->'b)
```

把递归的结打上：

```ocaml
        fix open_fact;;
         (* - : int -> int = <fun> *)
        fix open_fact 5;;
         (* - : int = 120 *)
```

现在我们推广到相互递归，用的是判断自然数奇偶这个熟悉的例子：

```ocaml
        let rec even : int -> bool = fun n -> n = 0  || odd (n-1)
            and odd  : int -> bool = fun n -> n <> 0 && even (n-1)
```

这个定义看上去像是同一个函数的两个子句，我们把这个函数称为 `evod`：

```ocaml
        type idx = int
        let rec evod : idx -> int -> bool = function
         | 0 -> fun n -> n = 0  || evod 1 (n-1)
         | 1 -> fun n -> n <> 0 && evod 0 (n-1)
        let even = evod 0 and odd = evod 1
```

第一个参数（类型为 `idx`，目前是整数）给子句编了号。既然 `evod` 是一个普通的递归函数，与 `fact` 并无二致，我们就把它改写成开放递归风格

```ocaml
        let open_evod : ((idx -> int -> bool) as 't) -> 't = fun self -> function
         | 0 -> fun n -> n = 0 || self 1 (n-1)
         | 1 -> fun n -> n <> 0 && self 0 (n-1)
```

然后应用普通的不动点组合子：

```ocaml
        let evod = fix open_evod
         (* val evod : idx -> int -> bool = <fun> *)
        let even = evod 0 and odd = evod 1
         (* val even : int -> bool = <fun> *)
         (* val odd : int -> bool = <fun> *)
```

由此可见，多变元不动点组合子

```ocaml
        let fix_poly_v1 : ('t ->'t) -> ((idx -> 'a -> 'b) as 't) = fix
```

不过是普通不动点组合子的一个实例。看来大功告成了。然而，`fix_poly_v1` 的接口很笨拙，它要求一个像 `open_evod` 那样带显式编号子句的函数。递归应用时必须带上编号，这既容易出错，又低效。还有一个问题：所有相互递归的子句都被限制为同一类型。最后我们会解除这一限制。

现在我们推导一个接口更好、效率更高的相互不动点组合子。我们希望不动点组合子接受一个开放递归风格的函数列表，返回打好了结的函数列表。理想情况下，示例应当是这个样子：

```ocaml
        let [even;odd] =
          let open_even [even;odd] = fun n -> n = 0  || odd (n-1)
          and open_odd  [even;odd] = fun n -> n <> 0 && even (n-1)
         in fix_poly [open_even;open_odd]
```

因此，多变元不动点组合子应当具有如下类型：

```ocaml
        val fix_poly : (('a -> 'b) list -> ('a -> 'b)) list -> ('a -> 'b) list
```

我们开发的正是这样一个组合子。这看起来不难，因为把 `fix_poly_v1` 改造成上面的签名是直截了当的。关键在于：一个结果类型为 `t`、`idx` 的定义域为 `[0..n-1]` 的全函数 `idx -> t`，同构于 `n` 元的 `t list`。把这两种表示之间的转换显式地写出来，就得到：

```ocaml
        let fix_poly_temp : (('a -> 'b) list -> 'a -> 'b) list -> ('a -> 'b) list
         = fun l ->
           let n = List.length l in
           let clause self idx = (List.nth l idx) (List.map self (iota n)) in
           List.map (fix_poly_v1 clause) (iota n)
```

其中 `iota n` 产生由整数 `0` 到 `n-1` 组成的列表。这个组合子有两个问题：发散和低效。前者很容易通过适当的 η 扩展来修正

```ocaml
        let fix_poly_v2 : (('a -> 'b) list -> 'a -> 'b) list -> ('a -> 'b) list
         = fun l ->
           let n = List.length l in
           let clause self idx x = (List.nth l idx) (List.map self (iota n)) x in
           let tied idx x = fix clause idx x in
           List.map tied (iota n)
```

于是得到一个具有所需接口的多变元不动点组合子。`List.nth` 和 `iota` 让人强烈地联想到 Queinnec 在《LISP In Small Pieces》一书中描述的 `NfixN2`。然而 `List.nth`（在 Scheme 中是 `list-ref`）不仅低效（对列表做下标访问需要遍历列表，因而不是常量时间），而且在审美上也令人不快。理想情况下，子句列表应当作为抽象的集合来处理，只用 fold 或 map 之类的操作，而不用随机访问的 `List.nth`。这样就很容易推广到元组等其他集合。

现在我们去掉 `List.nth`，提高 `fix_poly_v2` 的效率。出发点是更简单的 `fix_poly_temp`：发散的问题以后总可以用 η 扩展来修正。设 `fl` 是 `fix_poly_temp l`，其中 `l` 是某个长度为 `n` 的适当列表，并设 `clause` 是 `fun self idx -> (List.nth l idx)(List.map self (iota n))`。我们来推算：

```ocaml
        fl
        === fix_poly_temp l
        === map (fix clause) (iota n)
            {不动点}
        === map (clause (fix clause)) (iota n)
            {内联 clause 的第一次出现，做 β 归约}
        === map (fun idx -> List.nth l idx (map (fix clause) (iota n))) (iota n)
            {回想 (map (fix clause) (iota n)) 就是 fix_poly_temp l，即 fl}
        === map (fun idx -> List.nth l idx fl) (iota n)
            {β 扩展}
        === map (fun idx -> (fun li -> li fl) (List.nth l idx)) (iota n)
            {回想 map (f . g) l === map f (map g l)，以及
                     map (fun idx -> List.nth l idx) (iota (List.length l)) === l }
        === map (fun li -> li fl) l
```

结果表明，`fix_poly_temp l` 是 `fun self -> map (fun li -> li self) l` 的一个普通不动点。这个表达式在 Haskell 中可以直接使用。在 OCaml 中，我们必须引入几处 η 扩展，以防过早地陷入循环。

```ocaml
        let fix_poly : (('a -> 'b) list -> 'a -> 'b) list -> ('a -> 'b) list
         = fun l -> fix (fun self l -> List.map (fun li x -> li (self l) x) l) l
```

这个组合子具有所需的接口和效率。我们达到了目标。

组合子 `fix_poly` 可以直截了当地翻译成 Scheme。内联普通不动点组合子的定义并化简之后，我们得到多变元不动点组合子的如下表达式。它比 Queinnec 和 Goldberg 的多变元组合子明显简单。

```scheme
        (define (Y* . l)
          ((lambda (u) (u u))
           (lambda (p)
             (map (lambda (li) (lambda x (apply (apply li (p p)) x))) l))))
```

与 OCaml 版本相比，这里要求相互不动点的那些函数不必有相同个数的参数（相同的元数）。附带的代码中有一个例子。

组合子 `fix_poly` 翻译成 Haskell 毫不费力。由于 Haskell 是非严格的，不需要 η 扩展。结果只有一行：

```haskell
        fix_poly:: [[a]->a] -> [a]
        fix_poly fl = fix (\self -> map ($ self) fl)
         where fix f = f (fix f)

        test1 = (map iseven [0..5], map isodd [0..5])
          where
          [iseven, isodd] = fix_poly [fe,fo]
          fe [e,o] n = n == 0 || o (n-1)
          fo [e,o] n = n /= 0 && e (n-1)
```

`fix_poly` 的类型指出了剩下的问题：所有相互依赖的子句都被限制为同一类型。这是一个严重的局限。`fix_poly` 的类型有一种奇特的结构，它指出了一条出路，即借助二阶的 `Functor`：

```haskell
        class Functor2 c where
            fmap2 :: (forall a. c1 a -> c2 a) -> c c1 -> c c2
```

其中 `c` 是以类型构造子 `c1` 为索引的集合。列表是这样的集合，元组也是：

```haskell
        newtype Id a = Id{unId :: a}
        newtype P3 a1 a2 a3 c = P3 (c a1, c a1, c a3)
        instance Functor2 (P3 a1 a2 a3) where
            fmap2 f (P3 (x,y,z)) = (P3 (f x, f y, f z))
```

于是，一般的多变元不动点组合子具有如下形式：

```haskell
        fix_gen_poly:: Functor2 c => c ((->) (c Id)) -> c Id
        fix_gen_poly fl = fix (\self -> fmap2 (\x -> Id (x self)) fl)
         where fix f = f (fix f)
```

附带的代码中有一个使用它的例子。

把 `fix_poly` 推广到类型各异的子句，还有另一种办法：回到我们最初为了把相互递归转换为普通递归而给子句编号的地方。这时可以注意到，`idx` 不必是整数。它可以是任何合适的变体类型，特别是 GADT。下面的参考文献详细阐述了这种办法。

总之：我们开发出了迄今为止最简单的相互不动点多变元组合子：`\l -> fix (\self -> map ($ self) l)`。

当前版本为 2002 年（Scheme 版本）、2003 年（Haskell 版本）、2013 年 8 月（简单的 OCaml 版本）。

=== 参考文献

#link("https://okmij.org/ftp/Computation/polyvar-Y.scm")[`polyvar-Y.scm`]（6K） \
在 Scheme 中使用 Y\* 的若干例子

#link("https://okmij.org/ftp/Computation/PolyY.hs")[`PolyY.hs`]（2K） \
Haskell 中 `fix_poly` 的若干例子

Polyvariadic Y: a mutually least fixpoint combinator for several terms \
2003 年 10 月 27 日发布在 Haskell Cafe 邮件列表上的消息。

#link("https://okmij.org/ftp/meta-programming/genletrec/index.html#mutrec")[Generating Mutually Recursive Definitions]（已收入本文集的《let (rec) 插入：生成（相互）递归的定义》） \
这篇文章完整地阐述并解释了基于 GADT 的一般多变元不动点组合子。

Mayer Goldberg: A Variadic Extension of Curry's Fixed-Point Combinator \
Higher-Order and Symbolic Computation, v18, N3-4, pp 371-388, 2005

== 从多变元组合子到多变元模式

上一节介绍了几个多变元不动点组合子，包括迄今为止最简单的那个。它们都是真正的 lambda 项，对任意多个、个数静态未知的函数（称为子句）计算最小相互不动点。与此不同，文献中常见的不是多变元不动点组合子项，而是#emph[项模式]（用 C++ 的说法就是模板）：作为#emph[元项]（项的生成器），它们使用省略号 `...`，并以子句的个数为索引，而这个个数在实例化模式时必须已知。

我们要表明：如果子句（要求不动点的函数）的个数已知，我们的多变元组合子就可以机械地特化——得到的结果与实例化项模式的结果类似，但处在有类型、严格的环境中。因此，多变元不动点组合子更为一般，对子句个数静态已知和未知的情形都适用。和前面一样，我们用 OCaml 来开发：严格性让人留意发散，类型让人留意错误。

回想一下，前面描述的迄今为止最简单的多变元不动点组合子（在 OCaml 中）是：

```ocaml
        let fix_poly : (('a -> 'b) list -> 'a -> 'b) list -> ('a -> 'b) list
          = fun l -> fix (fun self l -> List.map (fun li x -> li (self l) x) l) l
```

（外层的 η 扩展是为了避开单态限制。）这是一个真正的 OCaml 项，它接受一个由 `('a -> 'b) list -> ('a -> 'b)` 函数（子句）组成的列表，返回它们的相互不动点组成的列表。与 OCaml 这样的严格语言相称，这个不动点组合子是应用序的：不动点必须是 `'a->'b` 函数值。子句（要求不动点的函数）的个数是任意的，静态未知。这里 `fix` 是普通的应用序不动点组合子：

```ocaml
        let rec fix : (('a -> 'b) -> ('a -> 'b)) -> ('a -> 'b) = fun f x ->
          f (fun x -> fix f x) x
```

另一方面，文献中常见的是

```
        tieₙ = λa.fix(λw. a (w λe₁...eₙ. e₁) ... (w λe₁...eₙ. eₙ))
```

用法如下：

```
        tieₙ (λe₁...eₙw. w B₁ ... Bₙ) (λe₁...eₙ. A)
```

它求出子句 `B₁ ... Bₙ` 的最小相互不动点，每个子句都可以用 `e₁ ... eₙ` 来相互引用。然后，这些不动点作为参数传给 `λe₁ ... eₙ. A`。这个定义取自 Ramsdell 的论文（把希腊字母标识符换成了拉丁字母：与 Ramsdell 不同，我们在有类型的环境中工作，希腊字母留给类型变量，拉丁字母用于项变量）。我们必须强调，`tieₙ` 既不是有类型的，也不是严格的。我们还要强调，`B₁ ... Bₙ` 是开放的。

`tieₙ` 的定义是模式化的，元项记法省略号 `...` 暴露了这一点。因此，`tieₙ` 定义的不是单个项，而是#emph[一族项]：每个特定的 `n` 对应一个项。与此不同，`fix_poly` 是通用的：它定义的是能处理任意个数子句的#emph[单个]项。

由于 `tieₙ` 是模式而不是项，在使用之前必须先把它实例化为特定的子句个数，比如 3：

```
        tie₃ = λa.fix(λw. a (w λe₁e₂e₃. e₁) (w λe₁e₂e₃. e₂) (w λe₁e₂e₃. e₃))
```

这才是一个真正的、不含省略号的项。

也许有人会说，`fix_poly` 虽然在智识上令人满意，`tieₙ` 却更实用。程序员尽可以定义任意多个相互递归的定义，但一旦程序写完、交给编译器，相互递归定义的个数就固定了，也知道了。编译器于是可以用这个个数实例化 `tieₙ`，得到一个特化的不动点组合子，它比通用的 `fix_poly` 更高效。确实，把 `tie₃` 与 `fix_poly` 比较一下就会发现，前者没有列表，没有 `map`——只有 lambda 抽象和应用。现在我们来表明，编译器同样可以改为特化 `fix_poly`——而且还有一个额外的好处：结果可以用于有类型的严格语言。

我们先把 `fix_poly` 特化到由三个子句组成的列表：

```ocaml
        let fix3 : (('a -> 'b) list -> 'a -> 'b) list -> ('a -> 'b) list = fun l ->
              fix (fun self ([i1;i2;i3] as l) ->
                List.map (fun li x -> li (self l) x) [i1;i2;i3]) l
```

既然列表的结构已知（虽然元素未知），映射就可以立即进行：

```ocaml
        let fix3 : (('a -> 'b) list -> 'a -> 'b) list -> ('a -> 'b) list = fun l ->
              fix (fun self ([i1;i2;i3] as l) ->
               [(fun x -> i1 (self l) x);
                (fun x -> i2 (self l) x);
                (fun x -> i3 (self l) x)]) l
```

三元素的列表可以转换为元组：三元组。

```ocaml
        let fix3 = fun l ->
              fix (fun self ((i1,i2,i3) as l) ->
               ((fun x -> i1 (self l) x),
                (fun x -> i2 (self l) x),
                (fun x -> i3 (self l) x))) l
```

推断出的类型相当冗长，不过结构清晰：

```ocaml
        val fix3 :
          (('a -> 'b) * ('c -> 'd) * ('e -> 'f) -> 'a -> 'b) *
          (('a -> 'b) * ('c -> 'd) * ('e -> 'f) -> 'c -> 'd) *
          (('a -> 'b) * ('c -> 'd) * ('e -> 'f) -> 'e -> 'f) ->
          ('a -> 'b) * ('c -> 'd) * ('e -> 'f) = <fun>
```

转换为三元组让我们获得了一般性：各个子句不再需要具有相同的类型。下面是一个用法示例：

```ocaml
        let (three0,three1,three2) = fix3 (
            (fun (three0,three1,three2) x -> x = 0 || three2 (x-1)),
            (fun (three0,three1,three2) x -> x = 1 || (x > 0 && three0 (x-1))),
            (fun (three0,three1,three2) x -> x = 2 || (x > 0 && three1 (x-1)))) in
          three1 7
```

我们已经可以止步了：`fix3` 没有列表，也没有映射。不过它还有元组，它们让 `fix3` 用起来多了些不必要的麻烦。有些元组很容易通过柯里化去掉：

```ocaml
        let fix3 = fun l ->
          fix (fun self i1 i2 i3 ->
               ((fun x -> i1 (self i1 i2 i3) x),
                (fun x -> i2 (self i1 i2 i3) x),
                (fun x -> i3 (self i1 i2 i3) x))) l
```

出现了三次的 `(self i1 i2 i3)` 让人很想用 let 绑定把它共享起来。然而，如果这样做，使用 `fix3` 时就会发散。请读者想一想这是为什么。主要的问题是，还剩下一些元组，每次递归调用都要构造和解构它们。

Boehm–Berarducci 编码让我们能用纯 lambda 项来表示元组。不过它需要一等多态：System F。

```
        triple = Λαβγ.λ(x:α)(y:β)(z:γ).Λω.λ(w:α→β→γ→ω).w x y z
```

OCaml 确实支持一等多态，但自然需要类型标注（以及一个用来附着这些标注的记录）。

```ocaml
        type ('a,'b,'c) tup3 = {s: 'w. ('a -> 'b -> 'c -> 'w) -> 'w} [@@unpack]
```

顺便说一句，记录的构造 `{s = e}` 对应于 `Λα.e`，投影 `e.s` 对应于类型应用。把元组替换为它们的编码是直截了当的：

```ocaml
        let fix3 = fun l ->
              fix (fun self i1 i2 i3 ->
                {s= fun w -> w
                (fun x -> i1 (self i1 i2 i3) x)
                (fun x -> i2 (self i1 i2 i3) x)
                (fun x -> i3 (self i1 i2 i3) x)}) l
```

作为数据结构的元组虽然没有了，子句接收的却仍是由相互不动点组成的（现在经过编码的）元组。幸好，把它柯里化掉已变得很容易：

```ocaml
        let fix3 = fun l ->
              fix (fun self i1 i2 i3 ->
                {s= fun w -> w
                (fun x -> (self i1 i2 i3).s (fun e1 e2 e3 -> i1 e1 e2 e3 x))
                (fun x -> (self i1 i2 i3).s (fun e1 e2 e3 -> i2 e1 e2 e3 x))
                (fun x -> (self i1 i2 i3).s (fun e1 e2 e3 -> i3 e1 e2 e3 x))}) l
```

推断出的类型证实了这一点：

```ocaml
        val fix3 :
          (('a -> 'b) -> ('c -> 'd) -> ('e -> 'f) -> 'a -> 'b) ->
          (('a -> 'b) -> ('c -> 'd) -> ('e -> 'f) -> 'c -> 'd) ->
          (('a -> 'b) -> ('c -> 'd) -> ('e -> 'f) -> 'e -> 'f) ->
          ('a -> 'b, 'c -> 'd, 'e -> 'f) tup3 = <fun>
```

我们得到了一个三变元不动点组合子，它是一个纯 lambda 项，用起来也比较容易。不过它的表达式很难看。重复之处当然可以压缩。确实可以：

```ocaml
        let fix3 = fun l ->
              fix (fun self i1 i2 i3 ->
                let sel i x = (self i1 i2 i3).s (fun e1 e2 e3 -> i e1 e2 e3 x) in
                {s= fun w -> w (sel i1) (sel i2) (sel i3)}) l
```

推断出的类型不变。用法如下：

```ocaml
        (fix3
           (fun three0 three1 three2 x -> x = 0 || three2 (x-1))
           (fun three0 three1 three2 x -> x = 1 || (x > 0 && three0 (x-1)))
           (fun three0 three1 three2 x -> x = 2 || (x > 0 && three1 (x-1)))).s @@
          fun three0 three1 three2 -> three1 7
```

把组合子 `fix3` 变成模式易如反掌：

```
        fixₙ = fun l ->
           fix (fun self i₁ ... ->
                let sel i x = (self i₁ ...).s (fun i₁ ... -> i i₁ ... x) in
                {s= fun w -> w (sel i₁) ...}) l
```

可以看出它与 `tieₙ` 的相似之处。除了严格性和类型之外，不同之处在于 `fix_n` 接受的是封闭的（即经过 lambda 提升的）子句。模式 `tieₙ` 也可以改成接受封闭的子句，代价是引入许多应用。

感谢 John Tromp 向我指出 Ramsdell 的论文。

附录。本文推导出的特化的 `fix3` 与 `tie₃` 其实并不兼容：前者针对封闭的子句，后者针对开放的子句。封闭的、经过 lambda 提升的子句虽然对编译器更好（因为编译器多半反正也要做 lambda 提升），但至少不那么优雅。最后那个例子就是很好的说明：

```ocaml
        (fix3
           (fun three0 three1 three2 x -> x = 0 || three2 (x-1))
           (fun three0 three1 three2 x -> x = 1 || (x > 0 && three0 (x-1)))
           (fun three0 three1 three2 x -> x = 2 || (x > 0 && three1 (x-1)))).s @@
          fun three0 three1 three2 -> three1 7
```

三个子句有一个共同的前缀：`fun three0 three1 three2`。把它提取出来岂不更好？

我们回到第一个元组化的例子，重抄如下：

```ocaml
        let fix3 = fun l ->
              fix (fun self ((i1,i2,i3) as l) ->
               ((fun x -> i1 (self l) x),
                (fun x -> i2 (self l) x),
                (fun x -> i3 (self l) x))) l
```

这里 `l` 是由如下形式的函数组成的三元组

```ocaml
        ((fun l x -> e1),(fun l x -> e2),(fun l x -> e3))
```

这三个函数有一个共同的参数，它也是一个三元组。可以把它提取出来，写成

```ocaml
        fun tup -> (fun x -> e1), (fun x -> e2), (fun x -> e3)
```

提取后的 `l` 很容易转换回原来的形式，然后代入 `fix3`：

```ocaml
        let t31 (x,y,z) = x  and  t32 (x,y,z) = y  and  t33 (x,y,z) = z
        let fix3o = fun l ->
              fix (fun self l ->
               let i1 = fun tup -> t31 (l tup) in
               let i2 = fun tup -> t32 (l tup) in
               let i3 = fun tup -> t33 (l tup) in
               ((fun x -> i1 (self l) x),
                (fun x -> i2 (self l) x),
                (fun x -> i3 (self l) x))) l
```

推断出的类型显示出提取出来的三元组：

```ocaml
        val fix3o :
          (('a -> 'b) * ('c -> 'd) * ('e -> 'f) ->
           ('a -> 'b) * ('c -> 'd) * ('e -> 'f)) ->
          ('a -> 'b) * ('c -> 'd) * ('e -> 'f) = <fun>
```

剩下的就是内联 let 定义、转换为 Boehm–Berarducci 编码、柯里化以及抽出相似之处，正如上面讲过的：见附带的代码。结果是：

```ocaml
        let fix3o = fun l ->
        fix (fun self l ->
               let sel p x = (self l).s (fun e1 e2 e3 -> (l e1 e2 e3).s p x) in
              {s= fun w ->
                w (sel (fun e1 e2 e3 -> e1))
                  (sel (fun e1 e2 e3 -> e2))
                  (sel (fun e1 e2 e3 -> e3))}) l
```

用法如下：

```ocaml
        (fix3o (fun three0 three1 three2 ->
              {s=fun w -> w
                  (fun x -> x = 0 || three2 (x-1))
                  (fun x -> x = 1 || (x > 0 && three0 (x-1)))
                  (fun x -> x = 2 || (x > 0 && three1 (x-1)))})).s @@
          fun three0 three1 three2 -> three1 7
```

当前版本为 2024 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Computation/poly_fix_spec.ml")[`poly_fix_spec.ml`]（9K） \
完整的 OCaml 代码

John D. Ramsdell. The Alonzo Functional Programming Language. SIGPLAN Notices, 1989, Vol 24, N9, pp.152-157. #link("http://doi.org/10.1145/68127.68139")[doi:10.1145/68127.68139] \
这个语言本身并无多少过人之处：它是 Scheme 的一个非严格版本，据作者自己承认，要做出高效的实现还需要研究。

== 不动点组合子有无穷多个，且递归可枚举

我们给出一个更简单的证明：在无类型 lambda 演算中，不动点组合子有无穷多个，而且它们都是能行可数的，即递归可枚举的。我们把这个证明实现为一个 Haskell 程序，它把所有的不动点组合子一个一个地产生出来。这个证明是 Mayer Goldberg（2005）的证明的简化版本。它的基础是一个众所周知的证明：所有停机程序的集合是递归可枚举的（或者说“可列举的”）。证明还依赖于这样一个事实：两个 lambda 项的 βη 相等可以在有限时间内得到确认。

按照通常的做法（参考文献见 Goldberg 2005），如果对任意项 `e`，下面的等式都成立，我们就称封闭的 lambda 项 `F` 为不动点组合子：

```haskell
        F e =*= e (F e)
```

其中 `(=*=)` 是 βη 相等：包含 β 归约和 η 归约的最小同余关系。众所周知的 `Y` 组合子是不动点组合子的一个例子。还有无穷多个。例如，如果 `F` 是不动点组合子，`G = \f g e x -> e (f (g e))`，`(.)` 是函数复合，那么 `F . F (G F)` 也是不动点组合子，且不等于 `F`。

不动点组合子的集合虽然是无穷的，却是#emph[能行]可数的，即递归可枚举的。存在一个能行过程，即一个程序，能把所有的不动点组合子一个一个地、不重复地产生出来。

为了证明这一点，我们从一个众所周知的论证中汲取灵感：所有停机程序（或者说，所有可正规化的 lambda 项）的集合是递归可枚举的。这一事实#emph[并不]意味着终止性或可正规化性是可判定的，因为其补集——不终止的项的集合——不是递归可枚举的。可正规化的项的递归可枚举性可以用一个简单的非确定性程序来说明：

```haskell
        list_normalizable :: MonadPlus m => m Exp
        list_normalizable = do
         term <- a_term
         check_normalization term
         return term

        check_normalization :: MonadPlus m => Exp -> m ()
        check_normalization term =
          check_NF term `mplus` (reduce_one_step term >>= check_normalization)
         where
          check_NF term = if is_normal_form term then return () else mzero
```

这里 `a_term :: MonadPlus m => m Exp` 非确定地生成一个 lambda 项（表示为数据类型 `Exp` 的值）。这样的过程总是写得出来，因为所有 lambda 项的集合是递归可枚举的。全函数 `is_normal_form :: Exp -> Bool` 测试一个项是否是正规形，函数 `reduce_one_step :: MonadPlus m => Exp -> m Exp` 非确定地挑选一个可约式并对它做缩约，返回归约后的项。这两个操作都能在有限时间内完成。程序 `list_normalizable` 的决策树是无穷的。可正规化的项位于树的叶子上，与根的距离有限：按照定义，一个项是可正规化的，当且仅当它能在有限步之内归约为正规形。完备的搜索过程（如广度优先搜索）会遍历这棵树，以某种顺序列出所有的叶子。

我们证明不动点组合子递归可枚举的第二个关键思想是：两个 lambda 项的相等可以在有限时间内得到确认。例如，可以利用 Church–Rosser 定理：给定两个项 `M` 和 `N`，非确定地对 `M` 施行 0 步或更多步归约，对 `N` 施行 0 步或更多步归约。如果 `M` 和 `N` 是 βη 相等的，那么结果（不一定是正规形）在模 α 重命名的意义下将是相同的。这一过程#emph[并不]意味着 βη 相等是可判定的，因为一般来说，项的不相等无法在有限时间内确立。把这些事实合在一起，就得到了证明：非确定地生成一个封闭项 `F`，然后检查 `F e` 是否与 `e (F e)` βη 相等，其中 `e` 是一个新鲜变量。

所附的代码就是完整的证明——一个把所有不动点组合子一个一个地产生出来的程序。下面是其中的关键部分：

```haskell
        list_fix :: MonadPlusOnce m => m Exp
        list_fix = do
         term <- a_term
         let fixe = A term e
         once $ check_equal fixe (A e fixe)
         return term
```

和前面一样，`a_term` 非确定地挑选一个 lambda 项，用 de Bruijn 记法表示。函数 `check_equal :: MonadPlus m => Exp -> Exp -> m ()` 检查两个项是否 βη 相等（检查的是同余关系，而不是利用 Church–Rosser 定理）。两个项可能以不止一种方式相等；任何一种方式都够了。一旦相等得到确认，搜索组合子 `once` 就剪掉其余多余的搜索。

=== 参考文献

Mayer Goldberg: On the Recursive Enumerability of Fixed-Point Combinators \
BRICS Report RS-05-1, University of Aarhus \
#link("http://www.brics.dk/RS/05/1/BRICS-RS-05-1.pdf")

#link("https://okmij.org/ftp/Haskell/EnumFix.hs")[`EnumFix.hs`]（12K） \
枚举所有的不动点组合子

== 自应用与递归：U 组合子

我们熟悉的应用序不动点组合子适用于按值调用的语言，写出来却相当冗长：

```scheme
        (define (Y f)
         ((lambda (u) (u u))
          (lambda (p) (lambda (x) ((f (p p)) x)))))
```

与此不同，通常称为 `delta` 的自应用组合子表达显式不动点要简洁得多：

```scheme
        (define delta (lambda (u) (u u)))

        (define (fact-nr self)   ; 不是递归的！
          (lambda (n) (if (zero? n) 1 (* n ((self self) (- n 1))))))

        ((delta fact-nr) 5) ; ==> 120
```

现在我们来描述 `Y` 组合子与我们称为 `U` 的自应用组合子之间简单的相互关系：

```scheme
        (define U (lambda (f) (lambda (x) (f (x x)))))
```

显然，`delta` 是 `U` 的一个特例，即把 `U` 应用于恒等函数。组合子 `U` 能表达任何项的不动点。确实，记住这个组合子的归约规则

```
        U f x ==> f (x x)
```

就立即看出，对任意项 `e`：

```
        (U e) (U e) ==>  e ((U e) (U e))
```

而且，`(U e) (U e)` 是 `S U U e` 的归约结果，其中 `S` 是基本组合子之一。由此可知，`S U U` 是一个不动点组合子。事实上，它与 `Y` 是 βη 相等的。

组合子 `U` 可以用基本组合子 `S`、`K` 和 `I` 来表达：

```
        U = Q (S I I)
```

其中 `Q` 是参数次序颠倒的复合，它也可以用 `SKI` 来表达。

确实，记住组合子演算的重写规则

```
        S f g x  ==> f x (g x)
        K c x    ==> c
        I x      ==> x
        Q f g x  ==> g (f x)
```

就可以看出

```
        U f x = Q (S I I) f x ==> f (S I I x) ==> f (I x (I x)) ==> f (x x)
```

Jon Fairbairn 在一封私人信件中指出，上面的解释本质上就是 Turing 不动点组合子背后的洞见。

当前版本为 1999 年 10 月，见 comp.lang.scheme、comp.lang.functional。
