#import "../common.typ": *

= 较简单类型语言中的高级多态 <oleg-extra-polymorphism>

#note[原文：#link("https://okmij.org/ftp/Computation/extra-polymorphism.html")[Advanced Polymorphism in Simpler-Typed Languages]，作者最后更新于 2019 年 4 月 9 日。]

#note[原页面的目录还链接了本文集所收的《Haskell 程序设计：引人入胜的类型》（更多看似无法达到的多态的例子）《类型类的实现与理解》《用同构的简单类型表示存在数据类型》和《有界的高阶 kind 多态》中“绕开高阶 kind 多态”一节。]

参数多态是以类型为参数对项作参数化，使项能用于类型不同的上下文中。多态项的类型含有全称量化。为了便于推断和类型检查，主流的函数式程序设计语言限制量词可以出现在类型中的位置，以及量词所量化的对象。Hindley-Milner 系统，即核心 ML，把多态限制为一秩（前束）的：类型中的所有量词都必须位于最前面，并且只量化单态类型。OCaml 和 Haskell 放宽了秩的限制，允许量词出现在记录等某些类型的内部。Haskell 还允许以任意的类型构造子为参数：我们可以定义一个树数据类型，它不仅对叶子值的类型作抽象，还对存放节点各子节点的汇集类型作抽象。

我们时常碰到 Haskell 中多态的极限，更不用说 ML 了。我们可能需要以任意的类型函数而不只是构造子为参数；可能需要不仅对类型、还对 kind 作量化。或者我们以为需要。这些要求很高的问题中，有些即使在 ML 中也是可解的。本页收集这样的例子。大部分代码是简单的 OCaml，表明朴素的 Hindley-Milner 系统可以有出人意料的表达能力。

== 热身：多变元函数

作为热身，我们给出一段平凡的 OCaml 代码，它解决的问题乍一看似乎在 Hindley-Milner 系统中无解。问题是写一个函数，它接受数 `n`，后面跟着 `n` 个其他参数，把它们作为 `n` 元素的表返回。看起来这个函数应当具有类型 `n -> ('a ->)^n -> 'a list`，这在 OCaml 中当然是不可能的。

解答只有三行；前两行定义我们的数表示的构件：零和后继。第三行定义所要的函数 `p`。每个定义之后的缩进行是 OCaml 顶层的应答，列出推断出的函数类型。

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

我们的问题是所谓“函数式反解析”的一个变体： \
Olivier Danvy: Functional Unparsing. J. Functional Programming, 1998, v8, N6, pp. 621-625

多变元的 `zipWith`，以及任意多个参数的布尔函数的重言式检查器，在下面这篇 Functional Pearl 中有描述： \
Daniel Fridlender and Mia Indrika: Do We Need Dependent Types? J. Functional Programming, 2000, v10, N4, pp. 409-415 \
论文的结论一节详尽地讨论了自定义数码的方法。

#link("https://okmij.org/ftp/Haskell/polyvariadic.html#introduction")[Polyvariadic functions and keyword arguments]（已收入本文集） \
那一页的引言一节描述了多变元函数的其他几种简单编码，包括一个类似 Forth 的简单解释器。

#link("https://okmij.org/ftp/ML/double_generic.ml")[`double_generic.ml`]（6K） \
一个简单的推广：泛型的“函数”（或者说配方），可以实例化到不同的数据类型（和、积、表）和不同的参数个数。实际上，我们把泛型的 `map` 与多变元的 `zipWith` 统一了起来。

== 多态选择

从嵌套元组这样的异质结构中作选择，似乎要求以一般的类型函数（而不只是类型构造子）为参数对项作参数化。我们曾几次碰到这类选择问题；最近一次是在设计共用同一个格式说明的有类型 printf 和 scanf 时。原来，只要利用多态与内联之间的深刻联系，这个问题仅用 Hindley-Milner 多态就能解决。

问题是从两个元组中选出一个分量。如果元组是同质的，这很容易：我们定义一个以选择器为参数的函数 `f1`。要选出一个分量，就把 `f1` 应用于 `fst` 或 `snd`。（每个定义或语句下面的缩进行是 OCaml 顶层的应答。）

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

第一个问题在错误消息中已经指出。在 Hindley-Milner 系统中，函数的参数必须是单态的。因此，不可能把（作为 `f2` 的参数接收到的）`sel` 应用于类型不同的对。`f2` 还有另一个问题。我们试着在限制较少的 System F 中定义这个函数：

```
        let f2 (sel: forall a b. (a,b) -> a) =
          (sel @ int @ char (1,'b'), sel @ bool @ string (true,"four"))
```

其中 `@` 是类型应用。把 `f2` 应用于 `fst` 没有问题：`f2 (Fun ta tb -> fun (x:ta,y:tb) -> x)`，这里假定用记法 `Fun` 表示类型抽象。可惜，我们无法把 `f2` 应用于 `snd`，它的多态类型不同，是 `forall a b. (a,b) -> b`。即使 System F 的表达能力也不足以写出 `f2`。我们需要的抽象不仅针对类型，还针对 kind 为 `* -> * -> *` 的任意类型函数。

原来，从异质元组中作选择，在 Hindley-Milner 系统中终究是可表达的。回头看 `f2`，我们注意到 `sel` 只有两种选择。因此，我们可以分别计算应用 `f2 fst` 和 `f2 snd`，以后再在两个结果之间作选择。我们用 thunk 把计算推迟到被选中的时候。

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

本文举例说明，换一种方式看问题，可以把它从不可能（至少在 System F 中）变为初等的、在 Hindley-Milner 系统中可表达的。这个问题是上面所述从异质结构中作选择的高阶版本。回想一下，我们想写一个函数 `g`，它以像元组选择器

```haskell
        fst :: forall a b. (a,b) -> a
        snd :: forall a b. (a,b) -> b
```

这样的选择器为参数，并把它应用于几个#emph[异质的]元组。例如：

```haskell
        g sel = (sel (1,'b'), sel (true,"four"))
```

（我们换成了 Haskell，因为这个问题的高阶版本是在 Haskell-Cafe 上提出的。）

在 System F 中给这样的函数定型就已经是个挑战，更不用说在 Hindley-Milner 系统中了。但我们想要的更多：一个以 `g` 这样的函数为参数的函数。原问题是 Vladimir Reshetnikov 于 2009 年 6 月 6 日在 Haskell-Cafe 邮件列表上提出的。这里我们描述一个加工过的版本：让下面的函数 `fs` 的定义，连同它的几个用例，都能通过类型检查。

```haskell
        fs g = (g snd, (), g fst)

        t1 = fs id
        t2 = fs (:[])
        t3 = fs (\sel -> sel (True,False))

        t4 = fs (\sel -> sel (True,"False"))
        t5 = fs (\sel -> head $ sel ([True],"False"))

        t6 = fs (\sel -> (sel (1,'b'), sel (true,"four")))
```

例子 `t1` 到 `t3` 在 Haskell98 中能通过类型检查；其他的则被标记为类型错误。确实，推断出的 `fs` 的类型是 `(((a, a) -> a) -> t) -> (t, (), t)`，暴露出它是从分量类型相同的元组中作选择。在例子 `t4` 中，选择器被应用于一个明显异质的元组。我们前面看到，以元组选择器为参数的函数，其类型必须以 kind 为 `* -> * -> *` 的类型函数为参数。这样的多态在 System F 中就已经无法表示了。现在我们还想把这样的函数作为参数传给 `fs`。

我们先给出一个蛮力的解法，模拟所需的高秩多态。然后我们换一个角度，问题就变得平凡了。复杂的解法引入了额外的一层解释：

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

为了写出简单的测试 `t1` 到 `t3`，我们为可以作为 `fs` 参数传递的函数加上编码。用编码来表示函数，让我们绕开了过于复杂的多态：

```haskell
        newtype Sel a w = Sel (((a,a) -> a) -> w)

        t1 = fs (Sel id)
        t2 = fs (Sel (:[]))
        t3 = fs (Sel (\sel -> sel (True,False)))
        -- (False,(),True)

        instance Apply (Sel a w) Fst w where  apply (Sel f) _ = f fst
        instance Apply (Sel a w) Snd w where  apply (Sel f) _ = f snd
```

对 `t4` 来说，这种编码太简单了。因此我们引入一种更复杂的编码，并扩展我们的解释器：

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

可惜，要表达 `t5` 和 `t6`，我们还得把编码弄得更复杂。

不过，我们先停一停。选择器的个数是有限的，而且很少；例如，元组的选择器只有两个：`fst` 和 `snd`。这就让我们想到把函数 `g` 表示为一张“表”，以选择器参数为“索引”。这种表示的改变，颇像应用了和类型的 eta 规则。函数 `fs` 将接收这张表：结果的对 `(g fst, g snd)`。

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

#link("https://okmij.org/ftp/Haskell/TypeClass.html#poly2")[Type-class overloaded functions:] second-order typeclass programming with backtracking（已收入本文集的《拓展类型类》） \
使用解释器 `Apply` 的一个更大的例子

#link("https://okmij.org/ftp/Haskell/TypeClass.html#Haskell1")[Haskell with only one typeclass]（已收入本文集的《拓展类型类》） \
`Apply`（在那段代码中称为 `C`）的另一个大规模的例子

== Leibniz 相等可以做成单射的

Leibniz 相等（下面会回顾）可以用来证明：如果两个类型 `a` 和 `b` 相等，那么 `c a` 和 `c b` 也相等，其中 `c` 是任意的类型构造子。证明是构造性的，给出一个代换函数，把类型 `c a` 的任何项转换为相应的类型 `c b` 的项。反方向称为单射性：由 `c a` 与 `c b` 相等得出 `a` 与 `b` 相等。例如，单射性告诉我们，如果两个表类型 `[a]` 和 `[b]` 相等，那么它们的元素类型也相等。用 Leibniz 相等、不借助任何编译器魔法得到单射性的构造性证明，一直被认为是不可能的。现在我们来演示如何做到这一点。关键在于认识到：对类型构造子的多态可以扩展为对任意类型函数的多态。Leibniz 单射性也是一个例子，说明类型函数似乎比类型类的函数依赖更有表达力。

“Typing Dynamic Typing”（Baars 和 Swierstra，ICFP 2002）给出了 Haskell 中 Leibniz 相等见证的第一个实现和应用：

```haskell
        newtype EQU a b = EQU{subst:: forall c. c a -> c b}
```

项 `eq :: EQU a b` 见证类型 `a` 与 `b` 相等：在任何上下文 `c` 中，类型 `a` 都可以代换为类型 `b`。上下文由类型构造子 `c` 表示。这个见证给出了可代换性的构造性证明：给定类型 `c a` 的一个项，我们总能得到类型 `c b` 的一个项。由于我们对上下文 `c` 一无所知，这样的代换只有在两个类型确实相等时才可能发生。因此，唯一的非 bottom 见证是

```haskell
        refl :: EQU a a
        refl =  EQU id
```

它证明相等是自反的。Leibniz 相等变得相当流行，因为它让我们能在很大程度上表示 GADT。Leibniz 相等的威力来自选择上下文 `c` 的自由。下面的例子展示了这种威力，它简洁地证明了相等是传递的。下面是这个证明的一行见证：

```haskell
        tran :: EQU a u -> EQU u b -> EQU a b
        tran au ub = subst ub au
```

我们把类型 `EQU a u` 看作 `(EQU a) u`，即“类型构造子”`(EQU a)` 对类型 `u` 的应用。然后应用见证 `EQU u b`，在上下文 `(EQU a)` 中把类型 `u` 替换为类型 `b`，就得到了想要的 `EQU a b`。

按照 typing dynamic typing 的思路在 Haskell 中实现类型检查器和类型推断器，需要证明两个箭头类型相等当且仅当它们的分量相等。一个方向是

```haskell
        eq_arr :: EQU a1 a2 -> EQU b1 b2 -> EQU (a1->b1) (a2->b2)
```

它见证：如果两个箭头类型的参数类型和结果类型分别相等，那么这两个箭头类型本身相等。幸运的是，对于这个常用的方向，证明很容易，只要定义合适的类型层组合子 `F1` 和 `F2`，把要论证相等的类型放进正确的上下文中：

```haskell
        newtype F1 t b a = F1{unF1:: EQU t (a->b)}
        newtype F2 t a b = F2{unF2:: EQU t (a->b)}

        eq_arr a1a2 b1b2 =
            unF2 . subst b1b2 . F2 . unF1 . subst a1a2 . F1 $ refl
```

在类型 `EQU (a1->b1) (a2->b2)` 中，类型“构造子”`(F1 (a1->b1) b2)` 表示类型 `a2` 的上下文，类型构造子 `(F2 (a1->b1) a2)` 是类型 `b2` 的上下文。Leibniz 相等只在类型的上下文表示为类型构造子时才适用；因此，我们有时必须定义辅助的 newtype，把上下文写成所需的形式。

在反方向上，我们必须证明：如果两个箭头类型相等，它们的分量（例如参数类型）也相等。这个证明将见证箭头类型构造子的单射性。人们曾认为单射性根本无法用 Leibniz 相等证明。例如，Chen、Zhu 和 Xi 的论文“Implementing Cut Elimination: A Case Study of Simulating Dependent Types in Haskell”（PADL'04）需要反方向，即消去方向，却发现无法用 Leibniz 相等见证得到它。我们来演示类型族能帮上忙。

类型族让我们能定义“减法上下文”，这样就可以把类型 `a` 看作放进了一个去掉 `(->b)` 的上下文中的类型 `(a->b)`。我们再次用一个辅助的 newtype，使减法上下文表现为类型构造子。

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

Jeremy Yallop 提出了一个简单的推广，让我们能对任意的类型构造子 `f` 和 `f1` 写出通用的单射性见证：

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

我们描述 OCaml 中对多态函数（类的方法）的一个微妙而鲜为人知的限制，以及绕开它的一般方法。这种方法不愧出自范畴论，非常一般，在许多语言中都适用，可以写出不受限的多态函数，比如在并非真正多态的汇集上的 map（例子见下文）。我们实际上并不使用任何范畴论，也不画任何图。我们只是假装——这正是要点所在。我从范畴论中得来不易的一个体会是：它的许多形式构造，讲的都是假装做了某件事，而实际上什么也没做。我们把这种假装派上实际用场——真正解决一个实际问题。

事情始于 Spiros Eliopoulos 于 2015 年 10 月 19 日在 caml 邮件列表上提出的问题，他描述了一个简单的例子，是从他在 js_of_ocaml 上的工作中碰到的问题提炼出来的。他想定义一个多态的容器类，带有一个类似 `map` 的方法——大致如下：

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

这是一个等价递归类型，OCaml 中的对象类型都是如此，表示为无穷树。关键在于，它是一棵#emph[正则]树：其不同子树的集合是有穷的（确切地说，不同的子树是：`'a`、`'a->'a`、`map: ('a->'a) -> 'a contM` 和 `'a contM`）。相比之下，原来的 `['a] container` 的对象类型有无穷多个不同的子树：类型变量 `'b` 的每种实例化各有一个。为了进行类型检查，OCaml 中的对象类型（以及多态变体类型）必须是正则的。Jeremy Yallop 回复 Spiros Eliopoulos 的消息中更详细地解释了正则性要求。

因此，严格地说，想要的那种带多态 map 方法的多态容器类是无法定义的。这时范畴论就派上用场了——至少，我是这样想到它并找到解法的。

我们来考虑一个密切相关的问题：在一个并非真正多态的汇集上定义多态的 map 函数，比如 OCaml 中的 Bigarray（为简单起见，我们只展示一维数组）：

```ocaml
        open Stdlib.Bigarray
        type ('a,'elt) arr = ('a, 'elt, c_layout) Array1.t
```

虽然看起来类型变量 `'a` 可以实例化为任何类型，但实际上 big array 只能存放整数和浮点数。因此，不受限的多态的类 map 函数 `amap: ('a -> 'b) -> ('a,'elt) arr -> ('b,'elt) arr` 是不可能的。幸运的是，（沿恒等函子的）左 Kan 扩张告诉我们如何克服这一限制：不去真正执行映射，只把它的参数收集起来，然后宣布操作已经完成。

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

这只是假装：虽然 `kmap string_of_int` 创建了 `string karr`，它当然没有创建 `(string,int) arr`；后者根本不可能。不过这也许无关紧要：如果我们最终想要的只是比如对 `arr` 作归约，那么在 `karr` 上同样可以做左折叠：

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

这个教训也适用于原来的容器问题。map 方法不必真正创建新的容器实例。它可以假装：也就是说，只收集创建实例所需的全部数据。下面是整个解法：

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

我们加上了访问函数 `get`，以便举例。数据类型 `cont_proxy` 用来存放容器构造函数的参数（在我们的情形中是单个值）。方法 `map'` 实际上什么也不构造；它只返回构造所需的数据。作为方法，`map'` 可以访问容器对象的字段和（私有）方法。当构建容器实例所需的全部数据都到手时，构造实例就是平凡的事了，可以由一个外部函数来完成：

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

Bas van Dijk 在 2008 年 9 月 30 日发在 Haskell-Cafe 上的一封信中，提出了一个以类型类而不是类型为参数对函数作参数化的问题。标准 Prelude 中的函数

```haskell
        read        :: Read a => String  -> a
        fromInteger :: Num a  => Integer -> a
```

是以类型为参数对项作参数化的例子，该类型被约束为类型类 Read 或 Num 的成员。有了二秩多态，我们就能写出以 `read` 和 `fromInteger` 这样的多态函数为参数的项，例如：

```haskell
        foo :: (Num c, Num d) => (forall b. Num b => a -> b) -> a -> (c, d)
        foo f x = (f x, f x)
        bar :: (Read c, Read d) => (forall b. Read b => a -> b) -> a -> (c, d)
        bar f x = (f x, f x)

        testFoo = foo fromInteger 1  :: (Int, Float) -- (1,1.0)
        testBar = bar read       "1" :: (Int, Float) -- (1,1.0)
```

由于高秩类型一般无法推断，我们必须为 `foo` 和 `bar` 提供签名。给顶层函数写签名总体上是个好习惯。然而，如果 `foo` 和 `bar` 是局部的、定义在 `where` 子句中，我们仍然必须写出它们完整的签名——这就烦人了。

函数 `foo` 和 `bar` 演示了以多态项为参数对项作参数化。Bas van Dijk 注意到 `foo` 和 `bar` 看上去很相像。人们很想把它们之间的差异抽象掉，把 `foo` 和 `bar` 推广为单个的 `baz`，用法如下：

```haskell
        testBaz1 = baz fromInteger 1  :: (Int, Float)
        testBaz2 = baz read       "1" :: (Int, Float)
```

`foo` 和 `bar` 唯一的区别在于类型类约束：`foo` 是 `Num`，`bar` 是 `Read`。因此，想要的 `baz` 必须以类型类为参数。本文的解法不借助最近才加入的 Constraint kind，从而表明一等的约束在 Haskell 中一直都是可用的。

原来，只要加一层间接，对类型类作量化就很容易。我们引入一个类型类，把类型关联到（或者说解释为）类型类。这个类型类充当从类型到类型类约束的查找表。现在我们可以用普通的类型来#emph[表示]类型类。普通的多态——对类型的参数化——实际上就成了对类型类的参数化。

我们这样实现这个想法，用到以下扩展：

```haskell
        {-# LANGUAGE MultiParamTypeClasses, FunctionalDependencies #-}
        {-# LANGUAGE FlexibleInstances, TypeSynonymInstances #-}
```

虽然需要函数依赖，但不需要重叠的实例或不可判定的实例。我们也用不着像“SYB with class”所需要的相互递归实例那样稀奇的扩展。

我们把从类型到类型类的“查找表”定义为如下的类型类：

```haskell
        class Apply l a b | l b -> a where
            apply :: l -> a -> b
```

这个类型类是普通函数应用的推广。我们甚至可以为它给出下面的实例（虽然这里用不着）。

```haskell
        instance Apply (a->b) a b where
            apply = ($)
```

现在我们往从类型到类型类的查找表中加入两项。下面的类型 `LRead` 和 `LFromInt` 将充当查找的键。

```haskell
        data LRead = LRead
        instance Read b => Apply LRead String b where
            apply _ = read

        data LFromInt = LFromInt
        instance Num b => Apply LFromInt Integer b where
            apply _ = fromInteger
```

类型 `LRead` 确实与类型类约束 `Read` 相关联，而 `LFromInt` 与 `Num` 相关联。我们完成了。函数 `baz` 就是

```haskell
        baz f x = (apply f x, apply f x)
```

用法如下：

```haskell
        testBaz1 = baz LFromInt  1  :: (Int, Float)
        testBaz2 = baz LRead    "1" :: (Int, Float)
```

顺带一提，要不是多态的数值字面量 `1`，我们本可以只用两个参数、不带函数依赖地定义 `Apply`。

这样，我们只用一秩类型——它们都是可推断的——就达到了看似高秩的多态。我们不必为 `baz` 写签名。不过，看看类型检查器推断出了什么还是很有意思的：

```haskell
        *Main> :t baz
        baz :: (Apply l a b, Apply l a b1) => l -> a -> (b, b1)
```

`baz` 的类型确实表明它是 `foo` 和 `bar` 两者的推广。这个项对类型 `l` 是多态的，`l` 是我们的类型类约束查找表的键的类型。实际上，`baz` 对类型类是多态的——正如所愿。

由于在 Haskell 中类型类充当类型谓词，对任意类型谓词的量化就给了我们不受限的集合概括。我们应当能写出类似 Russell 悖论的东西。确实可以。下面的代码自然需要 UndecidableInstances 扩展。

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

#link("https://okmij.org/ftp/Haskell/TypeClass.html#poly2")[Type-class overloaded functions:] second-order typeclass programming with backtracking（已收入本文集的《拓展类型类》） \
`Apply` 的一个更大的例子

#link("https://okmij.org/ftp/Haskell/types.html#peano-arithm")[Class-parameterized classes, and the type-level logarithm]（已收入本文集的《拓展类型类》） \
以类型类为参数对类型类作参数化的一个例证

#link("https://okmij.org/ftp/Computation/fixed-point-combinators.html")[Many faces of the fixed-point combinator]（已收入本文集）
