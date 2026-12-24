#import "../common.typ": *

= 多变元函数与关键字参数：对上下文的类型做模式匹配 <oleg-polyvariadic>

#note[原文：#link("https://okmij.org/ftp/Haskell/polyvariadic.html")[Polyvariadic functions and keyword arguments: pattern-matching on the type of the context]，作者最后更新于 2015 年 6 月 9 日。]

#note[相关文章：#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html")[Type-safe functional formatted IO]（已收入本文集的《类型安全的函数式格式化输入输出》）；#link("https://okmij.org/ftp/typed-formatting/FPrintScan.html#print-show")[Generic polyvariadic printf in Haskell98]（已收入本文集的《类型安全的函数式格式化输入输出》）。]

== 引言

乍看之下，在有类型的语言中，不借助依赖类型，似乎无法定义参数个数可变、参数类型各异的函数。实际上，只需要多态就够了。最简单的多态函数，恒等函数，就已经是多变元的了：

```haskell
         id id id id id True
         -- True
         id (\k -> k 1) (\v k -> k (v,True)) (\v k -> k (v,"str")) id
         -- ((1,True),"str")

         let go = flip ($)
             begin = go ()
             push x s = go (x,s)
             add (x,(y,s)) = go (x+y,s)
             mul (x,(y,s)) = go (x*y,s)
         in begin (push 1) (push 2) (push 3) mul (push 4) add add id
         -- (11,())
```

诀窍在于让函数的返回类型是类型变量。类型变量总可以实例化为箭头类型，于是函数又能多接受一个参数。continuation-passing style 的函数在返回类型（即回答类型）上天然就是多态的。Danvy 的 Functional Unparsing 是这一技术最清楚的演示。

本页收集了一些更精巧的应用。关键的思想是：多态项的具体类型由该项所处的上下文决定。对这个具体类型作模式匹配，项就能确定自己用在什么上下文中：具体地说，可以确定它作为参数接收的值的个数和类型，以及期望它返回什么。项利用这一信息来选择适当的操作。例如，给定

```haskell
         class C a where
             f :: String -> a
```

项 `f "Hello, "` 具有多态类型 `forall a. C a => a`。放在上下文

```haskell
         putStrLn $ f "Hello, " True " world" '!'
```

中，类型变量 `a` 实例化为具体类型 `Bool -> String -> Char -> String`。但愿 `C` 恰好有这一类型的实例，定义了所需的操作。这样的实例可以归纳地构建：

```haskell
         instance C x => C (Char -> x) where
             f a x = f (a ++ [x])

         instance C x => C (Bool -> x) where
             f a x = f (a ++ show x)

         instance C x => C (String -> x) where
             f a x = f (a ++ x)
```

这个类 `C` 让项 `f` 能对它的 continuation 作模式匹配，它是本页大部分代码的模板。模式匹配会更加精巧。例如，参数不必按接收的顺序处理：项可以先把参数重新排列成某种典范的顺序，再执行所要求的操作。这就是关键字参数的实现背后的思想。

== 参数个数可变（类型各异）的函数

时常有人断言，Haskell 没有多变元函数。这里就来演示怎样定义参数个数不定的函数，而且各个参数的类型不必相同。

下面引用的代码表明，定义多变元函数只需几行 Haskell 代码，而且只要求最常见的扩展：带函数依赖的多参数类。下面是使用多变元函数 `build` 的一个例子，它接受任意多个参数，并把它们放在一个列表中返回。函数 `build` 是一等的，因此可以作为参数传给其他函数，例如下面的 `use_build`。

```haskell
         use_build::(forall r a. (BuildList a r) => a -> r)
                    -> x -> x -> x -> x -> [[x]]
         use_build bb a b c d =
           let t1 = bb a                -- bb 确实是多变元的
               t2 = bb a b
               t3 = bb a b c
               t4 = bb a b c d
               t5 = bb a b c d a
          in [t1,t2,t3,t4,t5]
         test_ub = use_build build 'a' 'b' 'c' 'd'
           -- 结果：["a","ab","abc","abcd","abcda"]
```

HList 论文《Strongly typed heterogeneous collections》附带的源代码演示了一个类似的多变元函数 `hBuild`，用来构造异质列表和记录。`hBuild` 不仅参数个数可变，而且这些参数的类型可以各不相同。

当前版本为 2004 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/vararg-fn.lhs")[`vararg-fn.lhs`]（已收入本文集的《Haskell 中参数个数可变的函数》）（12K） \
文学式（literate）Haskell 代码。对这一技术的完整描述、对参数个数可变的函数的类型推断的解释，以及许多例子。 \
这些代码和解释以“Re: how to write a list builder? fixpoint?”为题，于 2004 年 6 月 1 日至 8 日在 Haskell 和 Haskell-Cafe 邮件列表上分多条消息发布。

#link("https://okmij.org/ftp/Haskell/types.html#HList")[Strongly typed heterogeneous collections]（已收入本文集的《近似的依赖类型程序设计》）

后文“多变元复合”一节

后文“非正则类型 `(Int->)`#super[`n`] `([]`#super[`n`] `e)->...` 的多变元函数”一节

#link("https://okmij.org/ftp/c++-digest/Lambda-CPP-more.html#Ex4")[Lambda abstractions in C++ vs. Scheme. Currying]（已收入本文集的《C++ 与 Scheme 的 lambda 抽象比较》） \
出乎意料的是，在 Haskell 中实现的参数个数不限、类型各异的函数，与五年前开发的 C++ 中“柯里化”的实现几乎一模一样。

== 真正的关键字参数

我们用 Haskell 实现了关键字参数，其能力远远超过记录（例如，标签可以重用）。关键字参数看上去与普通的位置参数一模一样，但是出现的顺序可以任意。而且，可以给某些关键字指定默认值；相应的参数于是可以省略。省略必需的关键字参数是#emph[类型错误]。这一性质与通过记录来模拟关键字参数的常规做法形成鲜明对比。同样与记录明显不同的是，关键字标签可以在整个代码中不受限制地#emph[重用]；同一个标签可以在不同的函数中与不同类型的参数关联。Haskell 记录的标签是不能重用的。我们的解决方案基本上等价于 DSSSL Scheme 的关键字参数或 OCaml 的标签。

下面是一个例子：给一个不带默认值的关键字参数函数的部分应用起个名字：

```haskell
         tests3 = let f x = kw make_square HNil Color Red x
                  in f Origin (0::Int,10::Int) Size (1::Int)
```

下面的例子演示默认值，它们用于省略了的关键字参数：#footnote[译注　原网页此处的排版源码未能正确转换，这句说明和下面的代码混在了一段正文中；这里按其本意整理。]

```haskell
  tests4 = let defaults = Origin .*. (0::Int,10::Int) .*.
                          RaisedBorder .*. True .*. HNil
           in kw make_square defaults Size (1::Int) Color (RGBColor 0 10 255)
```

实现的要点，是在类型层面上对函数作反射。

我们的解决方案不需要 Haskell 的任何特殊扩展，可以与现有的 Haskell 编译器一起使用；它已在 GHC 6.0.1 和 6.2.1 上测试过。重叠实例扩展不是必需的（尽管它很方便）。

当前版本为 2004 年 8 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/keyword-arguments.lhs")[`keyword-arguments.lhs`]（已收入本文集的《Haskell 中的关键字参数》）（18K） \
文学式 Haskell 代码，含对这一技术的完整描述和例子 \
这些代码和解释以“Keyword arguments”为题，于 2004 年 8 月 13 日（星期五）14:58:34 -0700 发布在 Haskell 邮件列表上。

#link("https://okmij.org/ftp/Haskell/types.html#HList")[Strongly typed heterogeneous collections]（已收入本文集的《近似的依赖类型程序设计》） \
关键字参数的代码依赖于 HList 库，后者实现了强类型的多态开放记录。事实上，关键字参数的代码就是 HList 库所带的例子之一。

前面“参数个数可变（类型各异）的函数”一节

#link("https://okmij.org/ftp/Scheme/macros.html#keyword-args")[Macros with keyword (labeled) arguments]（已收入本文集的《Scheme 中的低层和高层宏程序设计》） \
借助“编译时”反射实现关键字参数的又一个例子。关键字的解析和参数的重新排序在宏展开时完成。

== 非正则类型 `(Int->)`#super[`n`] `([]`#super[`n`] `e)->...` 的多变元函数

这段代码实现一个替换多维列表中某个元素的函数。这个函数经过重载，能处理任意维数的列表，因而具有个数可变的下标参数，用来指定要替换的元素的位置。类型为 `Int` 的下标参数的个数必须与列表的维数相符。换句话说，所需的函数同时具有下面所有的签名。

```haskell
         replace :: e -> e -> e             -- 在 0 维列表中替换
         replace :: Int -> [e] -> e -> [e]
         replace :: Int -> Int -> [[e]] -> e -> [[e]]
         replace :: Int -> Int -> Int -> [[[e]]] -> e -> [[[e]]]
         ...
```

这里 `e` 是列表元素的类型；函数返回更新后的列表。例如，`replace (2::Int) (1::Int) strs 'X'` 接受字符串列表，把第三个字符串的第二个字符替换为 `'X'`。

解法的要点，是对函数的 continuation 的类型作分情形分析。或者说：对 continuation 的类型作自底向上的确定性#emph[语法分析]。

这个问题是 Yitzchak Gale 于 2006 年 10 月在 Haskell-Cafe 邮件列表上以“类型类谜题”提出的。其实，Yitzchak Gale 要求的函数签名略有不同，最后两个参数的顺序不一样，例如 `replace :: Int -> Int -> e -> [[e]] -> [[e]]` 等等。如果把这组签名看作一个语言，就会注意到问题所在：它的类 LALR 文法有一个移进–归约冲突。事实上，列表元素的类型本身可能就是 `Int`。因此，扫描了两个 `Int` 参数、又向前看到另一个 `Int` 时，无法分辨面对的是在二维 `Int` 列表中替换，还是在更高维的非 `Int` 列表中替换。文法中的这个问题会逼得人使用重叠实例和其他类型类技巧。既然原帖作者选择 `replace` 最后两个参数的顺序看来相当随意，就有理由选择一种能得到 LALR(1) 语言的顺序，解决方案也就简单了，不需要重叠实例。

这个谜题表明，把计算机科学另一个领域（语法分析与文法）的工具，用到看似无关的类型类程序设计中来，大有好处。类型与语法分析#emph[确实]有着深刻的联系：参见类型逻辑语法。

`replace` 的实现，以及对语法分析问题和解决方案的解释，都是单中杰（Chung-chieh Shan）写的。

当前版本为 2006 年 11 月 12 日。

=== 参考文献

#link("http://www.haskell.org/pipermail/haskell-cafe/2006-November/019475.html") \
单中杰的一条消息，详细解释了原谜题的问题所在。消息描述了两种解决方案。它以“Re: A type class puzzle”为题，于 2006 年 11 月 12 日（星期日）18:38:05 EST 发布在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Haskell/puzzle.hs")[`puzzle.hs`]（3K） \
第一种解决方案（直接风格）及测试

#link("https://okmij.org/ftp/Haskell/puzzle-cps.hs")[`puzzle-cps.hs`]（3K） \
另一种解决方案（continuation-passing style）及测试

== 双重通用的 zipWith：适用于任意多个任意种类的汇集

标准库函数 `zipWith` 用组合函数 `a->b->c` 逐元素地组合（zip）列表 `[a]` 和 `[b]`，产生列表 `[c]`。要同样地组合三个列表，库中另有一个函数 `zipWith3`。四个列表用 `zipWith4`……七个列表用 `zipWith7`。编写七个本质上做同一件事的独立函数很乏味（这大概就是作者们止步于七的原因），更不用说不优雅了。顺便说一句，`map` 可以称为 `zipWith1`，它也是这一族的成员（`repeat` 也可以算作 `zipWith0`）。也许还想逐元素地组合其他汇集，如 `Data.Sequence` 或数组，甚至把一个列表与一个数组 zip 起来，得到一个新数组或新列表。难道要为每一种汇集、每一种汇集的组合都写上一大堆 `zipWith` 函数吗？

还有一种办法：用#emph[单个]函数，逐元素地组合任意多个任意种类的汇集（列表、序列等）。这就是双重通用的 `zipWith`：在参数个数上通用，在汇集的种类上也通用。不同的汇集可以有不同类型的元素；在某些实现中，不同的汇集可以属于不同的种类，有的是数组，有的是列表，有的是非装箱数组或序列。要 zip 的汇集的个数，也不必另外指定。在深入之前，先看几个例子。首先，把两个或三个列表相加：

```haskell
         test1 :: [Int]
         test1 = zipN succ [1,2,3]

         test2 :: [Int]
         test2 = zipN (+) [1,2,3] [10,11,12]

         test21 :: [Int]
         test21 = zipN (((+) .) . (+)) [1,2,3] [10,11,12] [100,200,300]
```

不同的汇集可以有不同的元素类型，下一个例子就是这样：依据布尔掩码，从两个数组中选取元素。在这个例子中，`mask` 是一个边界为 1 到 10 的布尔数组；`arr1` 和 `arr2` 是 `Float` 数组，边界分别为 `(-1,7)` 和 `(2,20)`。结果 `Float` 数组的边界是 `(2,7)`：

```haskell
         a3 = zipN (+) arr1 arr2 :: Array Int Float
         ar = zipN (\x y z -> if x then y else z) mask arr1 a3 :: Array Int Float
```

最后一个例子同样依据布尔掩码从两个汇集中选取元素。它用的是最一般的 `zipN` 实现，表明要 zip 的汇集不必属于同一种类：布尔掩码是一个 `Integer`，供选取的一个汇集是 `ByteString`，另一个是普通的 String，即 `[Char]`。结果以 `ByteString` 的形式返回：

```haskell
         bstr :: B.ByteString
         test51 = zipN B.pack (0x5::Integer) bstr "xyz"
             (With $ \x y z -> if x then y else (fromIntegral . ord $ z))
```

下面是 `zipWith` 的三种实现，按照正题、反题、合题这一经典的三段式。三种实现都可用，区别在于支持哪些种类的汇集，以及是否要求所有要 zip 的汇集属于同一种类。它们在效率上也大不相同：最后那个合题的实现效率最高，它不创建任何中间汇集，在并行地逐步走过各参数汇集的同时填写结果。

先从最显而易见、效率也最低的实现开始。回想一下，目标是推广下面这一族函数

```haskell
         map ::      (a -> b) ->           [a] -> [b]
         zipWith ::  (a -> b -> c) ->      [a] -> [b] -> [c]
         zipWith3 :: (a -> b -> c -> d) -> [a] -> [b] -> [c] -> [d]
         ...
```

用单个函数取而代之

```haskell
         zipN :: (a1 -> a2 -> a3 -> ... -> w) -> c a1 -> c a2 -> ... -> c w
```

这里，所有要 zip 的汇集都必须属于同一种类 `c`，而且 `c` 必须能两两 zip。也就是说，应当能 zip 一对汇集：

```haskell
         class Zip2 c where
           zipW2 :: (a->b->r) -> c a -> c b -> c r
```

显然，列表能两两 zip，数组也能，等等。

第一种实现的想法来自 zip 与 Applicative 函子应用之间的相似性：假定汇集类型实现了 Applicative 接口，或者至少实现了 `(<*>)` 操作，那么 `zipN f a1 a2 ... an` 本质上就是 `f <$> a1 <*> a2 ... <*> an`。任何实现了 Zip2 接口的东西都是这样一个没有 pure 的（unpointed）Applicative：`(<*>) = zipW2 ($)`。于是问题归结为编写一个函数，它接受任意多个参数，并“在它们之间插入 `(<*>)`”。

前面“引言”一节已经讲过解决办法：对返回类型、即 continuation 的类型作模式匹配的类型类。下面就是它，按这里的情形作了调整：

```haskell
         class ZipN ca r where
           zip_n :: ca -> r

         -- 返回类型是 (c r)：产生结果
         instance (a ~ r) => ZipN (c a) (c r) where
           zip_n = id

         -- 返回类型是 (c a' -> r)：又给了我们一个
         -- 汇集。用 <*> 把它与累加器组合起来
         instance (Zip2 c, a ~ a', ZipN (c b) r) =>
                  ZipN (c (a -> b)) (c a' -> r) where
           zip_n cf ca = zip_n (zipW2 ($) cf ca)

         -- 于是，所需的 zipN 就是
         zipN f c1 = zip_n (fmap f c1)
```

这就是全部的实现。刚定义的 `zipN` 可以这样使用：

```haskell
         mask    :: Array Int Bool
         a1, a2  :: Array Int Float
         a3   = zipN (+) a1 a2 :: Array Int Float  -- 逐元素相加
         ar   = zipN (\x y z -> if x then y else z) mask a1 a3 :: Array Int Float -- 依据掩码选取
```

在这个非常简单的 `zipN` 实现中，所有要 zip 的汇集都必须属于同一种类（例如都是列表），并且实现 `Zip2` 和 `Functor`。签名是必不可少的，用来告诉 `zipN` 没有更多的参数了。这是一个缺点。如果汇集本身是函数，这个实现就失效了：`ZipN` 的实例会发生重叠。更严重的问题是要分配大量的工作内存。例如，zip 三个汇集 `zipN (f::t1->t2->t3->r) (a1::c t1) (a2::c t2) (a3::c t3)` 的过程如下：

```haskell
         let w1 = fmap f a1 :: c (t2->t3->r)
             w2 = w1 <*> a2 :: c (t3 -> r)
             w3 = w2 <*> a3 :: c r
         in w3
```

于是产生了两个（由闭包组成的）中间汇集 `w2` 和 `w3`，最后都成了垃圾。（因此，这个实现无法用于不能存放闭包的非装箱汇集。）

作为反题，现在否定其中一些设计决定，并改进类型推断，免去累赘的类型标注。组合函数改作 `zipN` 的最后一个参数，并把它包在专用的 `newtype With` 中。`zipN` 的类型现在具有如下的一般形状

```haskell
         zipN :: c a1 -> c a2 -> .... c an -> (With (a1 -> a2 -> ... an -> r)) -> c r
```

有了 `With`，即使汇集本身是函数，也不会把组合函数与参数汇集混淆。不需要类型标注，就能可靠地分辨参数列表的结尾。由于组合函数现在出现在最后，先前那种让它逐个部分应用于（zip 过）各参数汇集的诀窍就不再适用了。这里用另一个诀窍：构建序对，同时构建相应的柯里化函数。也就是说，`zipN (a1::c t1) (a2::c t2) (a3::c t3) (With (f::t1->t2->t3->r))` 现在这样进行：

```haskell
         let w1   = a1 :: c t1
             cnv1 = id
                  :: forall u. (t1->u) -> (t1->u)
             w2   = zipW2 (,) w1 a2 :: c (t1,t2)
             cnv2 = \g -> \ (a1,a2) -> cnv1 g a1 a2
                  :: forall u. ((t1 -> t2 -> u) -> ((t1,t2) -> u)
             w3   = zipW2 (,) w2 a3 :: c ((t1,t2),t3)
             cnv3 = \g -> \ (a12,a3) -> cnv2 g a12 a3
                  :: forall u. ((t1 -> t2 -> t3 -> u) -> (((t1,t2),t3) -> u)
         in  fmap (cnv3 f) w3
```

配套的源代码给出了对任意多个参数实现这种逐步柯里化／构造序对的类型类。（请读者把编写这些类型类当作练习试一试。）前面的例子现在是这个样子：

```haskell
         a3  = zipN arr1 arr2 (With (+))
         ar  = zipN mask arr1 a3 (With (\x y z -> if x then y else z))
```

恼人的类型签名没有了：所有的类型都能推断出来。参数汇集仍然必须属于同一种类、并且能 zip，但它们现在可以是函数了。构建的是由元组而不是由闭包组成的汇集，这稍好一些：元组占用的空间更少。尽管如此，仍在构建中间汇集 `w2` 和 `w3`，浪费时间和空间。一定有更好的办法。

作为合题，回到出发点，即标准库函数 `zipWith`。得益于惰性列表，它并行地遍历它的两个参数列表：从每个列表中取一个元素，把它们组合成结果元素，然后才在参数列表中继续向后看。因此，得益于惰性，zip 多个惰性列表时不会构建中间列表。要同样高效地处理其他汇集，就必须把它们#emph[惰性地]转换为惰性列表。换句话说，正确的 zip 不应处理汇集本身，而应处理它们作为惰性元素流的#emph[视图]。按照这一洞见，汇集的流式视图的接口定义如下：

```haskell
         class Streamable c where
           type StreamEl c :: *
           toStream :: c -> [StreamEl c]
```

所有 `Foldable` 汇集都是 `Streamable`；其他汇集，如位串和 `ByteString`，也是 `Streamable`。视图去掉了所有要 zip 的汇集都必须属于同一种类的限制。只要是 `Streamable`，它们可以是任何东西。zip 的结果现在是一个流，必须转换为合适的汇集。这个转换器作为第一个参数传给新的 `zipN`，除此之外，它的接口与第二种实现相同。一直在用的例子 `zipN (tr :: [r] -> c r) (a1::c1 t1) (a2::c2 t2) (a3:: c3 t3) (With (f::t1->t2->t3->r))` 现在这样进行：

```haskell
         let w1   = toStream a1 :: [t1]
             cnv1 = id
                  :: forall u. (t1->u) -> (t1->u)
             w2   = zip w1 (toStream a2) :: [(t1,t2)]
             cnv2 = \g -> \ (a1,a2) -> cnv1 g a1 a2
                  :: forall u. ((t1 -> t2 -> u) -> ((t1,t2) -> u)
             w3   = zip w2 (toStream a3) :: [((t1,t2),t3)]
             cnv3 = \g -> \ (a12,a3) -> cnv2 g a12 a3
                  :: forall u. ((t1 -> t2 -> t3 -> u) -> (((t1,t2),t3) -> u)
         in  tr $ map (cnv3 f) w3
```

比起第二种 `zipN` 实现，改动很小。

双重通用的 `zipN`，能高效地组合任意多个任意类型的汇集。关键的思想有：对结果类型（continuation 的类型）作模式匹配；适当定义 `zipN` 的接口，让这种模式匹配没有歧义；操作汇集的流式视图，而不是汇集本身。

#emph[练习]　怎样验证高效的 `zipN` 真的并行地遍历其参数，而不构建大的中间汇集？怎样避免依赖 Haskell 字符串的惰性？这样就能处理文件、可变数组之类带效应的汇集，也能确定求值的次序。`Foldable` 有什么缺点？怎样 zip 数组和 `Data.Map` 这样的有限映射，即元素带下标（键）的汇集？

当前版本：2012 年 12 月，2015 年 4 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/ZipN0.hs")[`ZipN0.hs`]（3K） \
#link("https://okmij.org/ftp/Haskell/ZipN1.hs")[`ZipN1.hs`]（3K） \
#link("https://okmij.org/ftp/Haskell/ZipN3.hs")[`ZipN3.hs`]（4K） \
本文描述的三种实现的完整代码

Daniel Fridlender and Mia Indrika: Do We Need Dependent Types? (Functional Pearl) \
J. Functional Programming, 2000, v10, N4, pp. 409-415 \
这篇论文描述了多变元的 zipN，但只针对列表。参数的个数必须显式给出，形式类似 Church 数。

这里考虑的是 `N>0` 的 `zipN`。对于 Haskell 中的列表，甚至可以为 `N` 为零的情形定义 `zipN`，即 `repeat`。例子见上面 Fridlender 和 Indrika 的论文。这里不这样选择，因为要处理的是任意的汇集（包括数组），而对它们来说，必然是惰性的 `repeat` 没有意义。

== 终于有了真正能用的后缀语言嵌入

把 Forth、Postscript 或 Joy 这样的后缀语言嵌入函数式语言，是一个既有深刻洞见又令人深感挫败的故事。本文给它一个期盼已久的圆满结局。

2002 年，Chris Okasaki 提出一个 Haskell 谜题：编写类似 HP 计算器的 RPN（逆波兰记法）表达式。乍看之下，似乎不可能：

```haskell
         begin push 5 push 6 add end
         begin push 5 push 6 push 7 add add end
```

（这两个表达式应分别求值为 11 和 18。）函数 `begin` 必须接受任意多个参数，这似乎与静态类型不相容。一旦意识到最简单的恒等函数 `id` 就已经是多变元的，解决办法就是现成的，正如前面“引言”一节所说。为便于参考，重复如下：

```haskell
         begin ::                     (()       -> a) -> a
         push  :: st -> Int        -> ((Int,st) -> a) -> a
         add   :: (Int, (Int, st)) -> ((Int,st) -> a) -> a
         end   :: (a,st) -> a

         begin k = k ()
         push st x k = k ((x::Int),st)
         add (n1,(n2,st)) k = k (n1+n2,st)
         end (top,st) = top
```

这些类型不仅泄露了实现，还透露了其中的洞见：`(t -> a) -> a` 是 continuation 的明显标志。Danvy 的 Functional Unparsing 对这一模式解释得很好。Okasaki 2002 年的论文把这个简单的解决办法发展成了一个真正的后缀语言，有条件语句、副作用，还有用户定义的递归过程。

可是，等你发现这个富有洞见的方法毫无用处，该有多沮丧！相对简单的表达式

```haskell
         begin push 1 push 2 push 3 push 4 push 5 push 6 push 7 push 8 push 9 push 10
         add add add add add add add add add end
```

编译要花 5.6 秒（不开优化）。再加一个 `push 11` 和一个 `add`，GHC 的编译时间就暴涨到 19.2 秒，增加到 3 倍多。确实是指数式的爆炸。Okasaki 在论文的结尾提到，对用这门后缀语言写的、无处不在的 Fibonacci 程序作类型检查，GHC 等了很久之后崩溃了。

现在来写这个故事缺失已久的最后一章：真正能用的后缀语言嵌入。本页和本网站上的许多其他页面一样，是用 HSXML 编写的；HSXML 依赖于一种能扩展到数百个参数的多变元函数实现。

在给出解决方案之前，应当先找出性能差的根源。来看看，在出问题的例子的最简单版本中，`begin` 应有的类型是什么：

```haskell
         t11 = (begin `asTypeOf` _b)
               (push `asTypeOf` _p1) 1 (push `asTypeOf` _p2) 2
               (add `asTypeOf` _add) (end `asTypeOf` _end)

          Found hole ‘_b’
               with type: (()
                           -> Int
                           -> ((Int, ())
                               -> Int
                               -> ((Int, (Int, ())) -> ((Int, ()) -> Int) -> Int)
                               -> ((Int, ()) -> Int)
                               -> Int)
                           -> Int
                           -> ((Int, (Int, ())) -> ((Int, ()) -> Int) -> Int)
                           -> ((Int, ()) -> Int)
                           -> Int)
                          -> Int
                   .... {- 另一半从略 -}
```

这里 `_b` 是一个类型洞（type hole），这是 GHC 最近新增的、非常有用的特性。类型的大小说明了一切。与之相关的一个问题是庞大而无益的类型错误信息。可惜，根本的原因就在于 continuation-passing style 本身。回想一下 `begin :: (() -> a) -> a` 的类型。在表达式 `begin push 1 push 2 add end` 中，类型变量 `a` 实例化为 `begin push` 之后所有东西的（庞大的）类型，也就是说，它将是 `Int -> type-of-push -> Int ... -> Int`。记住，在 `begin` 的类型中，这个类型变量 `a` 出现了#emph[两次]。因此，以 continuation-passing style 嵌入有类型后缀语言的常见方法，有着固有的性能缺陷。

前面“引言”一节讲过另一种方法：借助类型类，对上下文的类型作模式匹配。Okasaki 谜题的新解法如下：

```haskell
         -- 从“栈”开始，然后继续
         class Forth stack r where
           build :: stack -> r

         data End = End
         instance (a ~ stack) => Forth stack (End -> a) where
           build stack _ = stack

         data Add = Add
         -- 从 (Int, (Int, stack)) 开始，看到 Add，以 (Int,stack) 继续
         instance Forth (Int,stack) r => Forth (Int,(Int,stack)) (Add -> r) where
           build (n1,(n2,stack)) _ = build (n1+n2,stack)

         data Push = Push
         instance (a ~ Int, Forth (Int,stack) r) => Forth stack (Push -> a -> r) where
           build stack _ n = build (n,stack)

         begin = build ()
         end = End
         add = Add
         push = Push
```

一旦掌握了对上下文作模式匹配这一基本思想，新的解决方案同样相当紧凑、简单。出问题的那个例子，压入 11 个整数再把它们加起来，现在只需 0.23 秒，而先前要 19.2 秒。这是两个数量级的改进！看看现在为上面 `t11` 的各个子项推断出了什么类型，很有教益：

```haskell
         Found hole ‘_b’
           with type: Push -> Int -> Push -> Int -> Add -> End -> t
         Found hole ‘_p1’ with type: Push
```

总之，众所周知的后缀语言嵌入方法，也是众所周知地非常慢，因为它导致指数级大的类型，处理它们需要（随表达式的大小）指数级长的时间。这个问题是依赖 continuation-passing style 所固有的。这是一种新方法，对上下文的类型作模式匹配。这种方法可线性扩展，并已在实践中使用，例如用来排版本页。原先大约 20 个原语的后缀表达式就会让编译器崩溃，现在长 10 到 20 倍的表达式也能轻松处理。

当前版本为 2014 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/SimpleForth.hs")[`SimpleForth.hs`]（5K） \
配套的代码，含若干例子。这些代码和解释以“Simple but slow, and complex but fast Forth emulation [Was: Bang, a drum DSL for Haskell]”为题，于 2014 年 6 月 12 日发布在 Haskell-Cafe 邮件列表上。

Chris Okasaki: Techniques for embedding postfix languages in Haskell \
Haskell Workshop, 2002

== 以类型为索引的参数

Andrew U. Frank 在 2009 年 9 月 10 日发布在 Haskell-Cafe 上的一条消息中，提出了在以类型为索引的汇集（TIP）上作通用变换的问题。TIP 是一个异质数组，其元素的类型各不相同。因此，仅凭类型就能找到一个元素。现在要对 TIP 应用一个变换函数，其参数类型和结果类型都在这个 TIP 中。这个函数应当根据参数的类型找到它们，并用结果更新 TIP。函数可以有#emph[任意]多个参数，包括零个；参数的顺序应当无关紧要。这个问题是关键字参数问题的一个变体，其中的“关键字”就是参数的类型。下面是一个简单的演示。

```haskell
         newtype MyVal = MyVal Int deriving Show

         -- 一个示例 TIP
         tip1 = MyVal 20 .*. (1::Int) .*. True .*. emptyTIP
         -- TIP (HCons (MyVal 20) (HCons 1 (HCons True HNil)))

         -- 把 tip1 的 Int 分量更新为 2。Int 分量必须
         -- 存在，否则就是类型错误
         tip2 = ttip (2::Int) tip1
         -- TIP (HCons (MyVal 20) (HCons 2 (HCons True HNil)))

         -- 对 tip1 的布尔分量取反
         tip3 = ttip not tip1
         -- TIP (HCons (MyVal 20) (HCons 1 (HCons False HNil)))

         -- 用另外两个分量的值更新 Int 分量
         tip4 = ttip (\(MyVal x) y -> x+y) tip1
         -- TIP (HCons (MyVal 20) (HCons 21 (HCons True HNil)))

         -- 用另外三个分量的值更新 MyVal 分量
         tip5 = ttip (\b (MyVal x) y -> MyVal $ if b then x+y else 0) tip1
         -- TIP (HCons (MyVal 21) (HCons 1 (HCons True HNil)))"

         -- 同上，但参数顺序经过置换。
         -- 参数的顺序无关紧要：值是根据其
         -- 类型查找的
         tip5' = ttip (\b y (MyVal x)-> MyVal $ if b then x+y else 0) tip1
         -- TIP (HCons (MyVal 21) (HCons 1 (HCons True HNil)))
```

当前版本为 2009 年 9 月 15 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TIPTransform.hs")[`TIPTransform.hs`]（3K） \
带注释的 Haskell 代码，含完整的实现 \
它以“Re: retrieving arguments for functions from a heterogenous list”为题，于 2009 年 9 月 15 日（星期二）23:58:39 -0700 (PDT) 发布在 Haskell-Cafe 邮件列表上。

#link("https://okmij.org/ftp/Haskell/types.html#HList")[Strongly typed heterogeneous collections]（已收入本文集的《近似的依赖类型程序设计》） \
HList 论文第 7 节描述了以类型为索引的积（TIP）。TIPTransform 的代码作为一个例子收入了 HList 发行版。

== Haskell 中的范畴积

试图在 Haskell 中实现下面这些范畴论公式：

```haskell
         max3 = max2 . (max2 * id)
         max4 = max2 . (max2 * max2)
         max5 = max2 . ((max2 * id) . (max2 * max2))
         max7 = max3 . ((max2 * max3) * max2)
```

其中 `*` 是范畴积，`.` 是范畴复合。有了积和复合的代码，就能在 Haskell 中原样写出上面的公式。

一个也许有用的副产品是：能对任意复杂的序对，如 `((1,2),(3,(4,5)))`，自动地作深层去柯里化。

当前版本为 1.8 版，2003 年 4 月 30 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/categorical-maxn.lhs")[`categorical-maxn.lhs`]（已收入本文集的《深度去柯里化的积：范畴论者会喜欢的写法》）（7K） \
文学式 Haskell 代码，含完整的描述和实现 \
它以“Deeply uncurried products, as categorists might like them”为题，于 2003 年 4 月 30 日发布在 Haskell 邮件列表上。

#link("https://okmij.org/ftp/Haskell/categorical-max3.txt")[`categorical-max3.txt`]（已收入本文集的《积与 max3：Haskell 中范畴意义上的积》）（4K） \
一种较早的方法 \
它最初以“Re: On products and max3”为题，于 2001 年 4 月 12 日（星期四）02:14:27 +0000 发布在新闻组 comp.lang.functional 上。

== 多变元复合

组合子 `mcomp` 用于函数的#emph[最远]复合：

```haskell
              f:: a1->a2-> .... ->cp
              g:: cp->d
              f `mcomp` g:: a1->a2-> .... ->d
```

为了消除上面定义中的歧义，假定 `cp` 不是函数类型。

这个问题最初是 Immanuel Litzroth 在 comp.lang.functional 上提出的，他写道：

#quote(block: true)[
  这个问题是在我处理与偏序 `PO:: A -> B -> Maybe Ordering` 有关的东西时很自然地冒出来的，当时我想要 `groupBy (isJust . PO)`。
]

当前版本为 2002 年 10 月 31 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/polyvar-comp.lhs")[`polyvar-comp.lhs`]（已收入本文集的《mcomp：多变元复合》）（3K） \
文学式 Haskell 源代码及几个测试 \
这段代码最初以“Re: composition”为题，于 2002 年 10 月 30 日（星期三）19:09:32 -0800 发布在新闻组 comp.lang.functional 上。

前面“Haskell 中的范畴积”一节 \
组合子 mcomp 的另一个应用
