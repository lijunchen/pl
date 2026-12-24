#import "../common.typ": *

= 在类型较简单的语言中实现高级多态 <oleg-extra-polymorphism>

#note[原文：#link("https://okmij.org/ftp/Computation/extra-polymorphism.html")[Advanced Polymorphism in Simpler-Typed Languages]，作者最后更新于 2019 年 4 月 9 日。]

#note[原页面的目录还链接了本文集所收的《Haskell 程序设计：引人入胜的类型》（更多看似无法达到的多态的例子）《类型类的实现与理解》《用同构的简单类型表示存在数据类型》和《有界的高阶 kind 多态》中“绕开高阶 kind 多态”一节。]

参数多态就是让项以类型为参数，从而能用于类型不同的上下文。多态项的类型含有全称量化。为了便于推断和类型检查，主流的函数式程序设计语言对量词都有限制：可以出现在类型中的什么位置，可以对什么作量化。Hindley-Milner 系统，即核心 ML，把多态限制为一秩（前束）的：类型中的所有量词都必须位于最前面，并且只量化单态类型。OCaml 和 Haskell 放宽了秩的限制，允许量词出现在记录等某些类型的内部。Haskell 还允许以任意的类型构造子为参数：例如定义树的数据类型时，不仅可以对叶子值的类型作抽象，还可以对存放子节点的汇集类型作抽象。

即使在 Haskell 中，我们也时常碰到多态的极限，更不用说 ML 了。也许需要以任意的类型函数为参数，而不只是类型构造子；也许不仅要对类型作量化，还要对 kind 作量化。或者只是我们以为需要。这些要求很高的问题，有些即使在 ML 中也能解决。本页收集的就是这样的例子。大部分代码是简单的 OCaml，可见朴素的 Hindley-Milner 系统，表达能力可以出人意料。

== 热身：多变元函数

先看一段平凡的 OCaml 代码，作为热身。它解决的问题，乍一看在 Hindley-Milner 系统中似乎无解：写一个函数，接受数 `n`，后面再跟 `n` 个参数，把这些参数作为 `n` 个元素的列表返回。看起来这个函数的类型应当是 `n -> ('a ->)^n -> 'a list`，这在 OCaml 中当然不可能。

解答只有三行；前两行定义数表示的构件：零和后继。第三行定义所要的函数 `p`。每个定义之后的缩进行是 OCaml 顶层的应答，列出推断出的函数类型。

```ocaml
        let n0 = fun k -> k [];;
          val n0 : ('a list -> 'b) -> 'b = <fun>
        let s n k x = n (fun v -> k (x::v));;
          val s : (('a list -> 'b) -> 'c) -> ('a list -> 'b) -> 'a -> 'c = <fun>
        let p sel = sel (fun x -> x);;
          val p : (('a -> 'a) -> 'b) -> 'b = <fun>
```

函数 `p` 的用法如下。（同样，每条语句下面的缩进行是 OCaml 顶层的应答。）

```ocaml
        p n0;;
          - : 'a list = []

        p (s n0) 1;;
          - : int list = [1]

        p (s (s n0)) 1 2;;
          - : int list = [1; 2]

        p (s (s (s n0))) 'a' 'b' 'c';;
          - : char list = ['a'; 'b'; 'c']
```

=== 版本

当前版本为 2008 年 9 月。

=== 参考文献

这个问题是所谓“函数式反解析”的一个变体： \
Olivier Danvy: Functional Unparsing. J. Functional Programming, 1998, v8, N6, pp. 621-625

多变元的 `zipWith`，以及任意多个参数的布尔函数的重言式检查器，在下面这篇 Functional Pearl 中有描述： \
Daniel Fridlender and Mia Indrika: Do We Need Dependent Types? J. Functional Programming, 2000, v10, N4, pp. 409-415 \
论文的结论一节详尽地讨论了自定义数码的方法。

#link("https://okmij.org/ftp/Haskell/polyvariadic.html#introduction")[Polyvariadic functions and keyword arguments]（已收入本文集） \
那一页的引言一节介绍了多变元函数的其他几种简单编码，包括一个类似 Forth 的简单解释器。

#link("https://okmij.org/ftp/ML/double_generic.ml")[`double_generic.ml`]（6K） \
一个简单的推广：泛型的“函数”（或者说配方），可以实例化到不同的数据类型（和、积、列表）和不同的参数个数。实际上，我们把泛型的 `map` 与多变元的 `zipWith` 统一了起来。

== 多态选择

从嵌套元组这样的异质结构中选取分量，似乎要求项以一般的类型函数（而不只是类型构造子）为参数。这类选择问题我们碰到过几次，最近一次是设计有类型的 printf 和 scanf，让两者共用同一个格式说明。好在多态与内联有深刻的联系，利用这一点，只用 Hindley-Milner 多态就能解决问题。

问题是从两个元组中各选出一个分量。如果元组是同质的，这很容易：定义以选择器为参数的函数 `f1`。要选出一个分量，就把 `f1` 应用于 `fst` 或 `snd`。（每个定义或语句下面的缩进行是 OCaml 顶层的应答。）

```ocaml
        let f1 sel = (sel (1,2), sel (3,4));;
          val f1 : (int * int -> 'a) -> 'a * 'a = <fun>

        f1 fst;;
          - : int * int = (1, 3)
        f1 snd;;
          - : int * int = (2, 4)
```

然而，异质的元组会带来严重的麻烦。例如：

```ocaml
        let f2 sel = (sel (1,'b'), sel (true,"four"));;
        Error: This expression has type bool * string
           but an expression was expected of type int * char
```

第一个问题，错误消息中已经指出。在 Hindley-Milner 系统中，函数的参数必须是单态的，而 `sel` 是 `f2` 的参数，因此不能应用于类型不同的对。`f2` 还有另一个问题。不妨试着在限制较少的 System F 中定义它：

```
        let f2 (sel: forall a b. (a,b) -> a) =
          (sel @ int @ char (1,'b'), sel @ bool @ string (true,"four"))
```

其中 `@` 是类型应用。把 `f2` 应用于 `fst` 没有问题：`f2 (Fun ta tb -> fun (x:ta,y:tb) -> x)`，这里假定用记法 `Fun` 表示类型抽象。可惜，`f2` 不能应用于 `snd`，后者的多态类型不同，是 `forall a b. (a,b) -> b`。即使用 System F，也写不出 `f2`。不仅要对类型作抽象，还要对 kind 为 `* -> * -> *` 的任意类型函数作抽象。

其实在 Hindley-Milner 系统中，终究可以表达怎样从异质元组中选取分量。回头看 `f2`，会注意到 `sel` 只有两种可能。因此，可以分别计算 `f2 fst` 和 `f2 snd`，以后再从两个结果中选取一个。用 thunk 就能推迟计算，选中了才执行。

```ocaml
        let f3 =
          (* f2 应用于 fst *)
          let f2_fst () = (fst (1,'b'), fst (true,"four")) in
          (* f2 应用于 snd *)
          let f2_snd () = (snd (1,'b'), snd (true,"four")) in
          fun sel -> sel (f2_fst, f2_snd) ()
            val f3 : ((unit -> int * bool) * (unit -> char * string) -> unit -> 'a) -> 'a = <fun>

        f3 fst;;
          - : int * bool = (1, true)
        f3 snd;;
         - : char * string = ('b', "four")
```

这个诀窍是部分求值中常用技术的高阶版本。它与函数式逻辑程序设计中的 narrowing 有关。它实质上就是和类型的 eta 规则：

```
        fun x -> C[match x with V1 -> e1 | V2 -> e2] ==>  fun x -> match x with V1 -> C[e1] | V2 -> C[e2]
```

其中上下文 `C[]` 不绑定 `x`。

=== 版本

当前版本为 2008 年 7 月 18 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/AlgorithmsH.html#teval")[Interpreting types as abstract values]（已收入本文集的《把类型解释为抽象值：Hindley–Milner 类型推断教程》） \
这份讲义的第二部分阐述了参数多态与“内联”之间的深刻关系。

#link("https://okmij.org/ftp/meta-programming/calculi.html#staged-poly-gen")[Generating Code with Polymorphic let: A Ballad of Value Restriction, Copying and Sharing]（已收入本文集的《可靠的代码生成：定义、模型、挑战》） \
这种联系的又一个例证，见论文第 2.1 节

== 高阶的多态选择

有的问题看似不可能解决（至少在 System F 中如此），换一种眼光来看，却十分初等，用 Hindley-Milner 系统就能表达。本文就是一例。这个问题是上面异质选择问题的高阶版本。回想一下，我们想写函数 `g`，它以像元组选择器

```haskell
        fst :: forall a b. (a,b) -> a
        snd :: forall a b. (a,b) -> b
```

这样的选择器为参数，并把它应用于几个#emph[异质的]元组。例如：

```haskell
        g sel = (sel (1,'b'), sel (true,"four"))
```

（我们换成了 Haskell，因为这个问题的高阶版本是在 Haskell-Cafe 上提出的。）

在 System F 中给这样的函数定型就已经很难，更不用说在 Hindley-Milner 系统中了。但我们还想更进一步：写一个函数，以 `g` 这样的函数为参数。原问题是 Vladimir Reshetnikov 于 2009 年 6 月 6 日在 Haskell-Cafe 邮件列表上提出的，这里稍作加工：函数 `fs` 的定义如下，要让它连同几个用例都能通过类型检查。

```haskell
        fs g = (g snd, (), g fst)

        t1 = fs id
        t2 = fs (:[])
        t3 = fs (\sel -> sel (True,False))

        t4 = fs (\sel -> sel (True,"False"))
        t5 = fs (\sel -> head $ sel ([True],"False"))

        t6 = fs (\sel -> (sel (1,'b'), sel (true,"four")))
```

例子 `t1` 到 `t3` 在 Haskell98 中能通过类型检查；其他的都报类型错误。推断出的 `fs` 的类型是 `(((a, a) -> a) -> t) -> (t, (), t)`，由此可见，它是从分量类型相同的元组中选取。而在例子 `t4` 中，选择器所应用的元组显然是异质的。前面看到，以元组选择器为参数的函数，类型必须以 kind 为 `* -> * -> *` 的类型函数为参数。这样的多态，System F 就已经无法表示，现在居然还要把这样的函数作为参数传给 `fs`。

先用蛮力来解，模拟所需的高秩多态。然后换一个角度，问题就变得平凡了。复杂的解法多了一层解释：

```haskell
        {-# LANGUAGE MultiParamTypeClasses, FlexibleInstances #-}
        {-# LANGUAGE FunctionalDependencies, UndecidableInstances #-}

        data Fst = Fst
        data Snd = Snd
        fs g = (apply g Snd, (), apply g Fst)
```

即把 `fst` 和 `snd` 这样的函数换成它们的“编码”`fstE` 和 `sndE`，由可扩展的解释器 `Apply` 来解释。解释器的基本情形是：

```haskell
        class Apply f x y | f x -> y where apply :: f -> x -> y

        instance Apply (x->y) x y    where  apply = ($)

        instance Apply Fst (x,y) x   where apply _ = fst
        instance Apply Snd (x,y) y   where apply _ = snd
```

为了写出简单的测试 `t1` 到 `t3`，凡是要传给 `fs` 的函数，都给它加上编码。用编码来表示函数，就绕开了过于复杂的多态：

```haskell
        newtype Sel a w = Sel (((a,a) -> a) -> w)

        t1 = fs (Sel id)
        t2 = fs (Sel (:[]))
        t3 = fs (Sel (\sel -> sel (True,False)))
        -- (False,(),True)

        instance Apply (Sel a w) Fst w where  apply (Sel f) _ = f fst
        instance Apply (Sel a w) Snd w where  apply (Sel f) _ = f snd
```

对 `t4` 来说，这种编码太简单了。因此要引入更复杂的编码，并扩展解释器：

```haskell
        newtype PSel obj = PSel obj
        instance Apply Fst obj w => Apply (PSel obj) Fst w where
            apply (PSel obj) _ = apply Fst obj
        instance Apply Snd obj w => Apply (PSel obj) Snd w where
            apply (PSel obj) _ = apply Snd obj

        t13 = fs (PSel (True,False))
        t4 = fs (PSel (True,"False"))
        -- ("False",(),True)
```

可惜，要表达 `t5` 和 `t6`，编码还得更复杂。

不过，先停一停。选择器的个数是有限的，而且很少；例如，元组的选择器只有两个：`fst` 和 `snd`。于是可以想到，把函数 `g` 表示为一张“表”，以选择器参数为“索引”。这样改变表示，颇像应用了和类型的 eta 规则。函数 `fs` 接收的就是这张表，即由两个结果组成的对 `(g fst, g snd)`。

```haskell
        g' = (g_fst, g_snd)
         where
         g_fst = (fst (1,'b'), fst (True,"four"))
         g_snd = (snd (1,'b'), snd (True,"four"))

        fs g' = (snd g', (), fst g')

        t1 = fs (id,id)
        t2 = fs ((:[]),(:[]))
        t3 = fs (True,False)

        t4 = fs (True,"False")
        -- ("False",(),True)
        t5 = fs (head [True], head "False")
        -- ('F',(),True)

        t6 = fs g'
        -- (('b',"four"),(),(1,True))
```

多亏了 Haskell 的非严格求值，结果在需要之前实际上并不会计算。这段代码在 Haskell98 或任何 Hindley-Milner 系统中都能通过类型检查。改变表示，使问题变得平凡了。

=== 版本

当前版本为 1.2，2009 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TypeClass.html#poly2")[Type-class overloaded functions:] second-order typeclass programming with backtracking（已收入本文集的《把类型类用到极致》） \
使用解释器 `Apply` 的一个更大的例子

#link("https://okmij.org/ftp/Haskell/TypeClass.html#Haskell1")[Haskell with only one typeclass]（已收入本文集的《把类型类用到极致》） \
`Apply`（在那段代码中称为 `C`）的另一个大规模的例子

== Leibniz 相等可以做成单射的

Leibniz 相等（下面会回顾）可以用来证明：如果两个类型 `a` 和 `b` 相等，那么 `c a` 和 `c b` 也相等，其中 `c` 是任意的类型构造子。证明是构造性的，给出一个代换函数，把类型 `c a` 的任何项转换为相应的类型 `c b` 的项。反方向称为单射性：由 `c a` 与 `c b` 相等得出 `a` 与 `b` 相等。例如，由单射性可知，如果两个列表类型 `[a]` 和 `[b]` 相等，那么它们的元素类型也相等。只用 Leibniz 相等，不借助任何编译器魔法，能不能构造性地证明单射性？人们一直认为不可能，现在就来看看怎样做到。关键在于认识到：对类型构造子的多态，可以扩展为对任意类型函数的多态。Leibniz 单射性也是一个例子，说明类型函数的表达力似乎超过类型类的函数依赖。

“Typing Dynamic Typing”（Baars 和 Swierstra，ICFP 2002）给出了 Haskell 中 Leibniz 相等见证的第一个实现和应用：

```haskell
        newtype EQU a b = EQU{subst:: forall c. c a -> c b}
```

项 `eq :: EQU a b` 见证类型 `a` 与 `b` 相等：在任何上下文 `c` 中，类型 `a` 都可以代换为类型 `b`。上下文由类型构造子 `c` 表示。这个见证就是可代换性的构造性证明：有了类型 `c a` 的项，总能得到类型 `c b` 的项。由于对上下文 `c` 一无所知，只有两个类型确实相等，才可能这样代换。因此，唯一的非 bottom 见证是

```haskell
        refl :: EQU a a
        refl =  EQU id
```

它证明相等是自反的。Leibniz 相等相当流行，因为用它在很大程度上就能表示 GADT。它的威力在于可以自由选择上下文 `c`。例如，相等是传递的，证明十分简洁，见证只有一行：

```haskell
        tran :: EQU a u -> EQU u b -> EQU a b
        tran au ub = subst ub au
```

我们把类型 `EQU a u` 看作 `(EQU a) u`，即“类型构造子”`(EQU a)` 对类型 `u` 的应用。然后应用见证 `EQU u b`，在上下文 `(EQU a)` 中把类型 `u` 替换为类型 `b`，就得到了想要的 `EQU a b`。

按照 typing dynamic typing 的思路在 Haskell 中实现类型检查器和类型推断器，需要证明两个箭头类型相等当且仅当它们的分量相等。一个方向是

```haskell
        eq_arr :: EQU a1 a2 -> EQU b1 b2 -> EQU (a1->b1) (a2->b2)
```

它见证：如果两个箭头类型的参数类型和结果类型分别相等，那么这两个箭头类型本身相等。好在这个方向最常用，证明也很容易，只要定义合适的类型层组合子 `F1` 和 `F2`，把要论证相等的类型放进正确的上下文中：

```haskell
        newtype F1 t b a = F1{unF1:: EQU t (a->b)}
        newtype F2 t a b = F2{unF2:: EQU t (a->b)}

        eq_arr a1a2 b1b2 =
            unF2 . subst b1b2 . F2 . unF1 . subst a1a2 . F1 $ refl
```

在类型 `EQU (a1->b1) (a2->b2)` 中，类型“构造子”`(F1 (a1->b1) b2)` 表示类型 `a2` 的上下文，类型构造子 `(F2 (a1->b1) a2)` 是类型 `b2` 的上下文。Leibniz 相等只在类型的上下文表示为类型构造子时才适用；因此，有时必须定义辅助的 newtype，把上下文写成所需的形式。

反方向则必须证明：如果两个箭头类型相等，它们的分量（例如参数类型）也相等。这就证明了箭头类型构造子的单射性。人们曾认为，用 Leibniz 相等根本无法证明单射性。例如，Chen、Zhu 和 Xi 的论文“Implementing Cut Elimination: A Case Study of Simulating Dependent Types in Haskell”（PADL'04）需要反方向，即消去方向，却发现无法用 Leibniz 相等的见证得到它。其实类型族能帮上忙。

有了类型族，就能定义“减法上下文”，它去掉 `(->b)`；把类型 `(a->b)` 放进去，看到的就是类型 `a`。这里又要用辅助的 newtype，使减法上下文表现为类型构造子。

```haskell
        type family Fst a :: *
        type instance Fst (x->y) = x
        type instance Fst (x,y)  = x
        -- 等等

        newtype FstA a b = FstA{unFstA :: EQU (Fst a) (Fst b)}

        eq_arr1 :: EQU (a1->b1) (a2->b2) -> EQU a1 a2
        eq_arr1 eq = unFstA . subst eq $ ra
         where
          ra :: FstA (a1->b1) (a1->b1)
          ra = FstA refl
```

Jeremy Yallop 提出了一个简单的推广，对任意的类型构造子 `f` 和 `f1`，都能写出通用的单射性见证：

```haskell
        eq_f  :: EQU (f a)     (f1 b)     -> EQU a b
        eq_f2 :: EQU (f a1 b1) (f1 a2 b2) -> EQU a1 a2
```

这些见证证明，Leibniz 相等确实比单纯的双射更强。

=== 版本

当前版本为 2011 年 3 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/LeibnizInjective.hs")[`LeibnizInjective.hs`]（4K） \
本文的完整代码，附有单射性的一个简单测试。代码实现了 Jeremy Yallop 的建议。代码的第一个版本于 2010 年 5 月 2 日（星期日）18:28:02 -0700 (PDT) 发在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Haskell/impredicativity-bites.html")[Proving False with impredicativity, injectivity, and type case analysis]（已收入本文集）

== 借助范畴论和假装绕开多态的限制

OCaml 对多态函数（类的方法）有一个微妙而鲜为人知的限制，本文讲的就是怎样绕开它。这种方法不愧出自范畴论，非常一般，在许多语言中都适用，可以写出不受限的多态函数，比如在并非真正多态的汇集上的 map（例子见下文）。这里其实没有用到任何范畴论，也不画任何图，只是假装，而这正是要点所在。我学范畴论，得来不易的体会是：它的许多形式构造，讲的都是假装做了某件事，实际上什么也没做。本文就让这种假装派上用场，真正解决一个实际问题。

事情始于 2015 年 10 月 19 日，Spiros Eliopoulos 在 caml 邮件列表上提了一个问题，他把 js_of_ocaml 工作中碰到的困难提炼成简单的例子：想定义多态的容器类，带有类似 `map` 的方法，大致如下：

```ocaml
        class ['a] container (x:'a) =
          object
            val v = x
            method map : 'b. ('a -> 'b) -> 'b container =
             fun f -> new container (f v)
          end
```

为了能访问容器对象的字段和（私有）方法，`map` 应当是一个方法。它应当返回容器的一个新实例，其元素类型可能不同，取决于变换函数 `f` 的类型。可惜，OCaml 拒绝这个定义，给出一条相当晦涩的消息：“The universal type variable 'b cannot be generalized: it escapes its scope.”这样的容器类能实现吗？

下面这个类与之类似，只是 map 方法的多态性弱一些（也没那么有用）：

```ocaml
        class ['a] containerM (x:'a) =
          object
            val v = x
            method mapM : ('a -> 'a) -> 'a containerM =
             fun f -> new containerM (f v)
          end
```

它却能被接受。要理解原因，值得把 `['a] containerM` 的对象类型完整写出，展开所有的缩写：

```ocaml
        type 'a contM = <map : ('a->'a) -> <map : ('a->'a) -> <... > > >
```

这是一个等价递归类型，OCaml 中的对象类型都是如此，表示为无穷树。关键在于，它是一棵#emph[正则]树：其不同子树的集合是有穷的（确切地说，不同的子树是：`'a`、`'a->'a`、`map: ('a->'a) -> 'a contM` 和 `'a contM`）。相比之下，原来的 `['a] container` 的对象类型有无穷多个不同的子树：类型变量 `'b` 的每种实例化各有一个。为了能作类型检查，OCaml 中的对象类型（以及多态变体类型）必须是正则的。Jeremy Yallop 回复 Spiros Eliopoulos 的消息中更详细地解释了正则性要求。

因此，严格地说，想要的那种带多态 map 方法的多态容器类是无法定义的。这时范畴论就派上用场了，至少我是这样想到并找到解法的。

来看一个密切相关的问题：汇集并非真正多态，比如 OCaml 中的 Bigarray，怎样在它上面定义多态的 map 函数？（为简单起见，只看一维数组。）

```ocaml
        open Stdlib.Bigarray
        type ('a,'elt) arr = ('a, 'elt, c_layout) Array1.t
```

虽然看起来类型变量 `'a` 可以实例化为任何类型，但实际上 big array 只能存放整数和浮点数。因此，像 map 那样完全多态的函数 `amap: ('a -> 'b) -> ('a,'elt) arr -> ('b,'elt) arr` 是不可能有的。幸运的是，（沿恒等函子的）左 Kan 扩张告诉我们怎样克服这一限制：并不真正执行映射，只把参数收集起来，就宣布操作已经完成。

下面是这一想法的实现：

```ocaml
        type 'b karr = KanArr : ('a,'elt) arr * ('a -> 'b) -> 'b karr
```

数据类型 `'b karr` 收集映射操作的参数：数组 `arr` 和变换函数 `f`。参数 `'a` 和 `'elt` 是存在量化的。任何（一维的）big array `('a,'elt) arr` 都可以转换为 `'a karr`，如下所示：

```ocaml
        let ar1 : (int,int_elt) arr = Array1.of_array Int c_layout [|1;2;3;4;5|]
             val ar1 : (int, int_elt) arr = <abstr>
        let kar1 = KanArr (ar1,fun x->x);;
             val kar1 : int karr = KanArr (<abstr>, <fun>)
```

（定义下面的缩进行是 OCaml 顶层的应答。）数据类型 `'a karr` 允许不受任何限制的完全多态的 map：

```ocaml
        let kmap : ('a -> 'b) -> 'a karr -> 'b karr = fun f (KanArr (ar,g)) ->
          KanArr (ar, fun x -> f (g x))
```

用法如下

```ocaml
        let kar2 = kmap string_of_int kar1;;
             val kar2 : string karr = KanArr (<abstr>, <fun>)
```

这只是假装：虽然 `kmap string_of_int` 创建了 `string karr`，它当然没有创建 `(string,int) arr`；后者根本不可能。不过这也许无关紧要：如果最终想要的只是比如对 `arr` 作归约，那么在 `karr` 上同样可以作左折叠：

```ocaml
        let kfold : ('b -> 'a -> 'b) -> 'b -> 'a karr -> 'b = fun f z (KanArr (ar,g)) ->
          let sum = ref z in
          for i=0 to Array1.dim ar -1 do
           sum := f !sum (g ar.{i})
          done;
          !sum

        kfold (^) "" kar2;;
        - : string = "12345"
```

这个办法也适用于原来的容器问题。map 方法不必真正创建新的容器实例，只要假装，也就是收集创建实例所需的全部数据。整个解法如下：

```ocaml
        type 'a cont_proxy = P of 'a

        class ['a] container (x:'a) =
          object
            val v = x
            method map' : 'b. ('a -> 'b) -> 'b cont_proxy =
             fun f -> P (f v)
            method get : 'a = v
          end
```

访问函数 `get` 是为了举例而加的。数据类型 `cont_proxy` 用来存放容器构造函数的参数（这里是单个值）。方法 `map'` 实际上什么也不构造；它只返回构造所需的数据。作为方法，`map'` 可以访问容器对象的字段和（私有）方法。构造容器实例所需的数据全部到手之后，构造本身就轻而易举了，可以由一个外部函数来完成：

```ocaml
        let map : ('a -> 'b) -> ('a container -> 'b container) = fun f c ->
          match c#map' f with P x -> new container x
```

下面是测试（每个测试下面的缩进行是 OCaml 顶层的应答）。

```ocaml
        let c = new container 3;;
            val c : int container = <obj>
        let _ = c#get;;
            - : int = 3
        let c' = map string_of_int c;;
            val c' : string container = <obj>
        let _ = c'#get;;
            - : string = "3"
```

正如 Jacques Garrigue 在邮件列表上所说：“这种外部化的解法从 OCaml 诞生之初就为人所知，不过知道它有这么一个可爱的名字也挺好。”

=== 版本

当前版本为 2015 年 10 月。

=== 参考文献

caml-list 上的讨论串 "map"-ing parameterized class types，2015 年 10 月。

== 对类型类的参数多态

2008 年 9 月 30 日，Bas van Dijk 在 Haskell-Cafe 上提出一个问题：函数能不能以类型类而不是类型为参数？标准 Prelude 中的函数

```haskell
        read        :: Read a => String  -> a
        fromInteger :: Num a  => Integer -> a
```

都是以类型为参数的项，约束要求这个类型属于类型类 Read 或 Num。有了二秩多态，还能写出以 `read` 和 `fromInteger` 这样的多态函数为参数的项，例如：

```haskell
        foo :: (Num c, Num d) => (forall b. Num b => a -> b) -> a -> (c, d)
        foo f x = (f x, f x)
        bar :: (Read c, Read d) => (forall b. Read b => a -> b) -> a -> (c, d)
        bar f x = (f x, f x)

        testFoo = foo fromInteger 1  :: (Int, Float) -- (1,1.0)
        testBar = bar read       "1" :: (Int, Float) -- (1,1.0)
```

由于高秩类型一般无法推断，必须为 `foo` 和 `bar` 提供签名。给顶层函数写签名总体上是个好习惯。然而，即使 `foo` 和 `bar` 是局部的，定义在 `where` 子句中，也仍然必须写出完整的签名，这就烦人了。

函数 `foo` 和 `bar` 就是以多态项为参数的项。Bas van Dijk 注意到两者看上去很相像，自然很想抽象掉它们之间的差异，推广为单个的 `baz`，用法如下：

```haskell
        testBaz1 = baz fromInteger 1  :: (Int, Float)
        testBaz2 = baz read       "1" :: (Int, Float)
```

`foo` 和 `bar` 唯一的区别在于类型类约束：`foo` 是 `Num`，`bar` 是 `Read`。因此，想要的 `baz` 必须以类型类为参数。本文的解法不借助最近才加入的 Constraint kind，可见在 Haskell 中一直都可以使用一等的约束。

其实，只要加一层间接，对类型类作量化就很容易。引入一个类型类，把类型关联到（或者说解释为）类型类，它就充当从类型到类型类约束的查找表。这样就可以用普通的类型来#emph[表示]类型类，普通的多态以类型为参数，实际上也就是以类型类为参数了。

实现这个想法，用到以下扩展：

```haskell
        {-# LANGUAGE MultiParamTypeClasses, FunctionalDependencies #-}
        {-# LANGUAGE FlexibleInstances, TypeSynonymInstances #-}
```

虽然需要函数依赖，但不需要重叠的实例或不可判定的实例。也用不着像“SYB with class”所需要的相互递归实例那样稀奇的扩展。

从类型到类型类的“查找表”，定义为如下的类型类：

```haskell
        class Apply l a b | l b -> a where
            apply :: l -> a -> b
```

这个类型类是普通函数应用的推广。甚至可以为它写出下面的实例（虽然这里用不着）。

```haskell
        instance Apply (a->b) a b where
            apply = ($)
```

现在往查找表中加入两项。下面的类型 `LRead` 和 `LFromInt` 将充当查找的键。

```haskell
        data LRead = LRead
        instance Read b => Apply LRead String b where
            apply _ = read

        data LFromInt = LFromInt
        instance Num b => Apply LFromInt Integer b where
            apply _ = fromInteger
```

类型 `LRead` 确实与类型类约束 `Read` 相关联，而 `LFromInt` 与 `Num` 相关联。大功告成，函数 `baz` 就是

```haskell
        baz f x = (apply f x, apply f x)
```

用法如下：

```haskell
        testBaz1 = baz LFromInt  1  :: (Int, Float)
        testBaz2 = baz LRead    "1" :: (Int, Float)
```

顺带一提，要不是多态的数值字面量 `1`，`Apply` 本可以只有两个参数，也不带函数依赖。

这样，只用一秩类型，就达到了看似高秩的多态；而一秩类型都可以推断，所以不必为 `baz` 写签名。不过，看看类型检查器推断出了什么，还是很有意思的：

```haskell
        *Main> :t baz
        baz :: (Apply l a b, Apply l a b1) => l -> a -> (b, b1)
```

`baz` 的类型确实表明它是 `foo` 和 `bar` 两者的推广。这个项对类型 `l` 是多态的，而 `l` 正是类型类约束查找表的键的类型。所以，`baz` 实际上对类型类是多态的，正如所愿。

在 Haskell 中，类型类充当类型谓词，因此能对任意的类型谓词作量化，就有了不受限的集合概括，应当能写出类似 Russell 悖论的东西。确实可以。下面的代码自然需要 UndecidableInstances 扩展。

```haskell
        data Delta = Delta
        instance Apply l l b => Apply Delta l b where
            apply _ x = apply x x
```

`apply` 的定义#emph[不是]递归的：实例 `Apply Delta l b` 的方法 `apply`，是用一般说来不同的、实例 `Apply l l b` 的 `apply` 方法定义的。然而，我们以后可以把 `l` 实例化为 `Delta`。毕竟，上面实例中的量化是非直谓的，量化的范围是一个包含正在定义的这个实例本身的类。我们引入

```haskell
        omega () = apply Delta Delta
```

它推断出的类型

```haskell
        *Main> :t omega
        omega :: () -> b
```

使这个项的行为毫无疑问：`omega ()` 许诺产生任何类型的值。当然，`omega ()` 的求值不会终止。由于 `apply` 可以说是一种函数应用，上面的项 `apply x x` 看上去确实很像 `\x -> x x` 中的自应用，而后者是不动点组合子的“内核”。自应用，从而不动点组合子，在简单类型 lambda 演算中是不可表达的。我们的演算当然不是简单类型的。

=== 版本

当前版本为 2008 年 10 月 1 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TypeClass.html#poly2")[Type-class overloaded functions:] second-order typeclass programming with backtracking（已收入本文集的《把类型类用到极致》） \
`Apply` 的一个更大的例子

#link("https://okmij.org/ftp/Haskell/types.html#peano-arithm")[Class-parameterized classes, and the type-level logarithm]（已收入本文集的《把类型类用到极致》） \
以类型类为参数对类型类作参数化的一个例证

#link("https://okmij.org/ftp/Computation/fixed-point-combinators.html")[Many faces of the fixed-point combinator]（已收入本文集）
