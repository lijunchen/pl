#import "../common.typ": *

= 把概念上的序列变成实在而高效的数据结构 <oleg-reflection>

#note[原文：#link("https://okmij.org/ftp/Haskell/Reflection.html")[A Conceptual Sequence as a Tangible and Efficient Data Structure]（页面标题 Reflection without Remorse），作者最后更新于 2018 年 12 月 31 日。]

#note[原页面的目录还链接了本文集所收的《用 Haskell 讲更多的算法与数据结构》中“出奇简单的快速类型对齐队列”一节。]

一连串的列表拼接，或者对许多单子而言一连串的单子绑定，在左结合时算法性能更差。众所周知，continuation 传递风格（CPS）能治好性能对结合方式的这种严重依赖。但如果这一串拼接或绑定做到一半，必须检查或修改中间结果才能继续，CPS 的优势就会减弱甚至消失。这样的检查常常是需要的，例如在非确定性单子中控制搜索。

我们提出另一种方法，它和 CPS 同样通用，却更稳健：无论结合方式如何，一串绑定及其他类似的操作都是高效的，访问中间结果也是高效的。关键在于，把这样一个#emph[概念上的]序列表示为高效的序列#emph[数据结构]。文献中的高效序列数据结构都是同质的，无法原样以类型安全的方式应用于一串单子绑定。我们把它们推广为#emph[类型对齐的序列]，并说明怎样实现（而且确保顺序不变）。iteratee、LogicT 变换器、自由单子和可扩展效应中，都有此前未见记载的严重性能问题，用这一方案都能解决。

与 Atze van der Ploeg 的合作研究。

== 引言

列表是元素的有序序列最为人熟悉的例子，但不是最高效的。在列表的左端添加和删除元素是常数时间的操作，在右端却不是。拼接两个列表也要线性时间。Chris Okasaki 那本著名的书描述了许多更高效的序列数据结构，在这些结构中，上述操作（平均）都是常数时间的。

高效序列的性能优势是实实在在的，例如拼接许多较小的序列来构建一个序列时，序列化就是典型的情形。列表的拼接时间与左参数的长度成正比，即使简单的例子也会触发性能陷阱，下面就会看到。改用差异表可以脱身：底层的 continuation 传递风格（CPS）神奇地把拼接重新结合为最高效的方式，即向右结合。可惜，只有不检查迄今构建的列表时，CPS 才救得了我们。由较小的序列构建序列，又要检查中间结果，这种情形的性能问题，由高效序列一劳永逸地解决了。对高效的具体序列，这些都早已为人熟知；这项工作则把它们用于抽象的序列。

复杂的结构、变换或单子动作，由较小的部分邻接、复合或绑定而成，这种模式无处不在。需要检查中间结果以决定下一步，也很常见。变换或单子动作并不是序列，但构造它们的一系列步骤，是概念上的序列。把这一抽象的步骤序列表示为具体的高效序列，同样有帮助。

我们以 iteratee 为例，先给出简单但缓慢的实现，它是自由单子。这里的单子绑定像列表的拼接一样满足结合律，向右结合时性能好得多。把抽象的绑定序列表示为高效的#emph[类型对齐序列]数据结构，在算法上改进了 iteratee 的性能。Haskell Symposium 论文给出了更多加速的例子，取自定界控制和非确定性的实现。

拼接和单子绑定的性能问题，以及这里的解决方案，在按值调用下和在按需调用下同样成立，也可以用比如 OCaml 或 Scala 来实现。为了具体起见，本页使用 Haskell。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/zseq.pdf")[`zseq.pdf`]（271K） \
Reflection without Remorse: Revealing a hidden sequence to speed up monadic reflection \
发表于 Proceedings of the Haskell Symposium 2014（2014 年 9 月 4–5 日，瑞典哥德堡）的论文。

Atze van der Ploeg 在 Haskell Symposium 2014 上的报告视频，2014 年 9 月 5 日。\
#link("https://www.youtube.com/watch?v=_XoI65Rxmss&list=UUP9g4dLR7xt6KzCYntNqYcw")

#link("https://github.com/atzeus/reflectionwithoutremorse") \
附带的源代码

== 列表拼接的减速与加速

本节介绍背景。拼接许多较小的列表来构建列表，会有实际的性能问题；差异表能解决一部分，Okasaki 的可拼接队列这类高效序列则能完全解决。这一切都是众所周知的。新东西在后面：从具体序列推广到概念上的序列，比如单子绑定的序列。

例子虽然用的是 Haskell，这里讲的一切都适用于任何其他函数式语言。回想一下，元素类型为 `a` 的 Haskell 列表 `[a]` 是一个内建的数据结构，本可以定义为

```haskell
         data [a] = [] | a : [a]
```

此外，类型 `String` 是 `[Char]` 的别名。下面我们用字符串作为具体的列表。列表的拼接操作是中缀的 `(++)`，定义为

```haskell
         (++) :: [a] -> [a] -> [a]
         []    ++ y = y
         (h:t) ++ y = h : (t ++ y)
```

它遍历左运算数，而只是把右运算数传来传去。这个操作显然满足结合律：对任何列表 `l1`、`l2` 和 `l3`，`(l1 ++ l2) ++ l3` 与 `l1 ++ (l2 ++ l3)` 给出相同的结果。然而，两个运算数处理方式的不对称表现为性能上的差异：如果列表 `l1`、`l2` 和 `l3` 的长度都是 `n`，右结合的版本 `l1 ++ (l2 ++ l3)` 需要 `2n` 次 cons 操作 `(:)`，而左结合的版本需要 `3n` 次。拼接许多小列表时，右结合的方式在算法上比左结合的好：是线性的而不是平方的。鼓励读者作为练习来验证这一点。作为稍微进阶一点的练习，请确认无论采用按值调用还是按需调用的求值策略，这个结论都成立。

问题是清楚的，解决办法也很清楚：只要把拼接操作向右结合就行了。说起来容易做起来难，看一个简单的例子就知道了。

贯穿本节的例子，是打印出（序列化）类似 JSON 的文档，它在内存中表示为如下数据结构

```haskell
         data JSON = A Int | Node String JSON | Arr [JSON]

         sample = Node "Root" (
           Arr [Node "Ch1" (A 1),
                Node "Ch2" (A 2)])
```

整数是原子文档；文档可以组成数组，也可以起名字，就像 `sample` 文档那样。另一个深度嵌套的示例由 `makej n` 产生，它有 `n` 个嵌套的节点，没有数组：

```haskell
         makej :: Int -> JSON
         makej 0 = A 1
         makej d = Node "node-name" (makej (d-1))
```

把这个文档显示为字符串的最直截了当的函数

```haskell
         showj :: JSON -> String
         showj (A x)     = show x
         showj (Node t j) = "{" ++ t ++ " " ++ showj j ++ "}"
         -- 暂不处理 Arr
```

性能却出奇地差：`showj (makej 4096)` 只产生区区 49Kb 的输出，然而在一台现代 Core i3 笔记本电脑上的 GHCi 中运行 `length $ showj (makej 4096)` 却要 `4.8` 秒。随着输出规模的增加，运行时间超线性地增长。列表拼接的性能陷阱真是很容易掉进去。

幸好有一条出路：列表的一种更高效的表示，即差异表。中间结果用差异表表示，在最后才由 `fromDiff` 转换为真正的列表：

```haskell
         type DiffList a = [a] -> [a]

         fromDiff :: DiffList a -> [a]
         fromDiff x = x []

         toDiff :: [a] -> DiffList a
         toDiff l = \t -> l ++ t

         showjCPS :: JSON -> String
         showjCPS j = fromDiff (go j)
          where
            go :: JSON -> DiffList Char
            go (A x)      = toDiff $ show x
            go (Node t j) = (toDiff "{") . (toDiff t)  .
                            (toDiff " ") . go j . (toDiff "}")
            -- 暂不处理数组
```

差异表是一个表示列表前缀的函数，这个前缀要加到作为参数接收的后缀前面。拼接差异表就是复合相应的函数，这是常数时间的。把 `showj` 改写为在内部使用差异表，只是把常规的列表拼接 `(++)` 换成差异表的拼接 `(.)`。很容易认出，这个改写就是把 `showj` 转换为 continuation 传递风格：这里的 continuation 是正在构造的列表的尾部。现在，`length $ showjCPS (makej 4096)` 运行只需 0.03 秒，提升了 100 多倍！这样的加速确实能感觉到，却也令人费解。毕竟，连接字符串最终靠的还是同样的列表拼接 `(++)`，见 `toDiff`。然而，CPS 总是把这些拼接向右结合，而这是最高效的。读者不妨再做一个好练习：想一想 CPS 怎样实现这种有利的重新结合。

数组还没有处理。它的显示方式应当和 Haskell 显示列表一样，例如 `"[1,2,3,4]"`：元素用逗号分隔，整个输出用方括号括起来。这个格式稍有不规则：每个元素后面都有一个逗号，最后一个#emph[除外]。处理过分隔符的人都知道，这个例外有多烦人。然而有一种优雅的写法，就是照字面理解它的定义：

```haskell
         showLst :: Show a => [a] -> String
         showLst []    = "[]"
         showLst (h:t) =
           let (p:s) = showLst t in
           p : show h ++ (if s == "]" then s else ","++s)
```

这段代码可以这样读：要显示一个非空列表 `(h:t)`，先显示它的尾部，然后把 `show h` 的结果连同逗号插在开方括号的紧后面。不要把逗号放在闭方括号前面。为了楔入 `show h` 和逗号，这个程序检查并修改了中间结果，即显示列表尾部的结果。这样检查和修改中间结果，称为#emph[反射]。

把这个算法加进 JSON 序列化函数：

```haskell
         showjCPS1 :: JSON -> String
         showjCPS1 j = fromDiff (go j)
          where
            -- 这部分和以前一样
            go (A x)      = toDiff $ show x
            go (Node t j) = (toDiff "{") . (toDiff t)  .
                            (toDiff " ") . go j . (toDiff "}")
            -- 新的部分：显示结点数组
            go (Arr [])    = (toDiff "[]")
            go (Arr (h:t)) = let (p:s) = fromDiff (go (Arr t)) in
              (p:) . go h . toDiff (if s == "]" then s else "," ++ s)
```

回想一下，优雅的列表序列化需要检查中间结果。内部使用的差异表是一个函数，无法检查。必须先用 `fromDiff` 把它转换为常规的列表，再用 `toDiff` 转回差异表以继续格式化。`fromDiff` 转换代价高昂，所有推迟的列表拼接都得执行出来。这不是个好兆头。确实不好：数组若只含一个深度嵌套的文档，`showjCPS1 (Arr $ replicate 1 (makej 80000))` 产生 96Kb 的输出，耗时 0.50 秒；数组若由许多浅文档组成，`showjCPS1 (Arr $ replicate 2000 (makej 10))` 只产生四分之一的输出，耗时却长 16 倍！

因此，差异表，即 CPS，只部分地解决了结合方式不佳的拼接的性能问题。换句话说，反射破坏了 CPS 的性能优势。

只要换一种更好的工作数据结构，就可以反射而无悔。差异表拼接高效但解构低效，应当改用另一种数据结构，拼接以及左端的构造/解构都要高效。Okasaki 的书列出了几个候选。Haskell 标准库中的 `Data.Sequence` 模块，恰好提供了具有所需性质的数据结构。使用这些序列（以前缀 `Seq` 导入），序列化函数变为：

```haskell
         showjSeq :: JSON -> String
         showjSeq j = toList (go j)
          where
            char :: Char -> Seq.Seq Char
            char = Seq.singleton
            str  :: [Char] -> Seq.Seq Char
            str = Seq.fromList

            go :: JSON -> Seq.Seq Char
            go (A x)       = str (show x)
            go (Node t j)  = char '{' >< str t >< char ' ' >< go j >< char '}'

            go (Arr [])    = str "[]"
            go (Arr (h:t)) = let (p:<s) = Seq.viewl (go (Arr t)) in
              char p >< go h ><
              (case Seq.viewl s of {']' :< _ -> s; _ -> char ',' >< s})
```

这段代码和最初的版本很像，只是用了不同的“拼接运算符”：`(><)` 代替了 `(++)`。序列可以用 `viewl` 解构，得到最左边的元素 `p` 和其余部分 `s`——它仍然是序列而不是列表，因此在前面加上逗号之后不必再转换回序列。结果不言自明：`showjSeq (Arr $ replicate 1 (makej 80000))` 耗时 1 秒（比 `showjCPS1` 慢），但 `showjSeq (Arr $ replicate 2000 (makej 10))` 只需 `0.18` 秒，比以前快 60 倍。又一次，算法上的一个小改动带来了显著的加速。

结论是，由小部件构建结构，又要检查中间结果，这样的性能问题，高效序列能完全解决。只要一个操作满足结合律，并且只递归地检查其中一个参数，这个解决方案就适用。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/ReflList.hs")[`ReflList.hs`]（4K） \
本节的完整 Haskell 代码

== 单子连接的减速与加速

构建列表时学到的东西，现在用来构建单子。单子绑定的性能和列表拼接一样，可能随左参数而变，而不随右参数而变。因此，左结合的绑定会带来性能损失，与列表拼接类似。单子动作虽然不是序列，但构建它的步骤确实构成序列，即概念上的序列。把这个序列具体地表示为高效的数据结构，性能问题就解决了，即使要检查中间结果也是如此。

用于单子绑定的高效数据结构不是 Okasaki 的序列之一。后者都是同质的。然而，串在一起绑定的单子一般具有不同的结果类型。不过 Okasaki 的结构很容易推广到异质的、类型对齐的序列；详见 Haskell Symposium 论文。下面使用 Hackage 上 `type-aligned` 包中的 `FastTCQueue`。

贯穿示例是增量式语法分析，即 iteratee。为了便于讲解，它没有写成完全一般的形式。对效应签名作抽象，就得到自由单子，进而得到可扩展效应。这里获得的加速，适用于所有这些一般的构造。iteratee `It` 由它的效应定义，在这里是：

```haskell
         data It i a = Pure a
                     | Get (i -> It i a)
```

也就是说，计算 `It i a` 可能是纯的，不带任何效应地产生类型为 `a` 的值。或者它可能请求输入一个类型为 `i` 的值，在收到之后，也许再请求更多的 `i` 值，最终产生类型为 `a` 的值。下面是一个简单的 iteratee，它输入一个值并立即返回它：

```haskell
         get :: It i i
         get = Get return
```

它类似于 C 中的 `getchar`，只是输入的类型不限于字符。和 `getchar` 一样，iteratee `get` 是最简单的语法分析器。要构建更大的分析器，必须规定怎样复合 iteratee：

```haskell
         instance Monad (It i) where
           return = Pure

           Pure x >>= k = k x
           Get f  >>= k = Get (f >>> k)
```

其中操作 `(>>>)`，术语上称为 Kleisli 复合，就是两个带效应函数的复合：

```haskell
         (>>>) :: Monad m => (a -> m b) -> (b -> m c) -> (a -> m c)
         f >>> g = (>>= g) . f
```

下面是几个用单子绑定由 `get` 构建的更大的分析器。第二个 `addN` 从输入流中输入 `n` 个数并求和。

```haskell
         addGet :: Int -> It Int Int
         addGet x = get >>= \i -> return (i+x)
         -- 简洁地写：addGet x = (+ x) <*> get

         addN :: Int -> It Int Int
         addN n = foldl (>>>) return (replicate n addGet) 0
```

最后，下面的 `feedAll` 在输入流 `[a]` 上运行分析器。如果 iteratee 请求输入，`feedAll` 就从流中取出一个给它，除非流已耗尽。在关于 iteratee 的论文中，这个函数称为 enumerator。

```haskell
         feedAll :: It a b -> [a] -> Maybe b
         feedAll (Pure a) _  = Just a
         feedAll _        [] = Nothing
         feedAll (Get f)  (h : t) = feedAll (f h) t
```

单子绑定中的最后一个子句 `Get f >>= k = Get (f >>> k)`，带有一个典型的征兆：递归地检查左参数，而只是把右参数传来传去。让人怀疑这里会有与列表拼接类似的性能问题。问题确实存在：`feedAll (addN n) [1..]` 的运行时间随 `n` 平方增长。对 `n=4000`，它要 9.30 秒。在一台现代笔记本电脑上对 4000 个整数求和，即使算上 GHCi 解释的全部开销，也一定有更快的办法。

就像对列表拼接那样，可以尝试 CPS。可惜，`feedAll` 还有另一个典型的征兆：它要检查中间结果，即 iteratee，看它是已经结束还是需要更多数据。因此 `feedAll` 是围绕反射构建的#footnote[译注　原文此处误作 `findAll`。]，这对 CPS 来说是个坏消息。

现在我们来写一个高效的 iteratee，称为 `ItZ`。再看一下单子绑定就会发现，构建 iteratee，就是用 `(>>>)` 复合“带效应函数” `a -> It i b`，不妨为它定义一个缩写：

```haskell
         newtype Arr i a b = Arr{unArr :: a -> ItZ i b}
```

概念上的复合步骤序列可以具体地表示为一个类型对齐的序列：

```haskell
         type Arrs i a b = FastTCQueue (Arr i) a b
```

`Arrs i a b` 也可以当作带效应函数 `a -> ItZ i b`：下面的操作 `appZ` 恰好完成这一转换。`Arrs i a b` 由一串 `Arr i` 函数复合而成。与函数复合不同，它的复合可以“拆开”：

```haskell
         appZ :: Arrs i a b -> a -> ItZ i b
         appZ q x = case tviewl q of
             TEmptyL -> return x
             Arr h :| t  -> case h x of
               ZPure x -> appZ t x
               ZGet f  -> ZGet (f >< t)
```

于是高效的 iteratee 变成：

```haskell
         data ItZ i a = ZPure a
                      | ZGet (Arrs i i a)
```

continuation 就是取得输入值 `i` 之后要做的事，现在表示为由小复合组成的具体序列，不再像以前那样，表示为不透明的 `i -> It i a` 函数。单子绑定把一个新的 continuation 追加到这个序列上：

```haskell
         instance Monad (ItZ i) where
           return = ZPure

           ZPure x >>= k = k x
           ZGet f  >>= k = ZGet (f |> Arr k)     -- 新的
```

简单的分析器现在是

```haskell
         getZ :: ItZ i i
         getZ = ZGet tempty
```

其中 `tempty` 是空序列。其他分析器，比如 `addGetZ` 和 `addNZ`，和以前完全一样；详见下面的代码。enumerator 几乎和以前一样，只是用 `appZ` 把“数据结构 continuation” `Arrs i a b` 应用于参数 `a`：

```haskell
         feedAllZ :: ItZ a b -> [a] -> Maybe b
         feedAllZ (ZPure a) _  = Just a
         feedAllZ _         [] = Nothing
         feedAllZ (ZGet f)  (h : t) = feedAllZ (appZ f h) t
```

现在，`feedAllZ (addNZ n) [1..]` 的运行时间与 `n` 成线性；对 `n=4000`，它只需 0.13 秒，比原来的版本快 70 倍。改进后的版本在 GHCi 解释期间分配的内存也少 147 倍。改进的关键在于 `appZ`：在把 continuation 序列 `Arrs i a b` 应用于参数时，它避免用 `(>>>)` 把序列中的所有 continuation 都复合出来。相反，它剥下第一个 continuation 并把它应用于参数。如果得到的 iteratee 在等待输入，就把原 continuation 序列的尾部原样追加到那个 iteratee 的 continuation 上。因此重要的是，复合是增量地进行的，而剥离和追加都只需常数时间。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/ReflIter.hs")[`ReflIter.hs`]（4K） \
本节的完整 Haskell 代码

== 结论

要提高自由单子、定界控制、iteratee 和协程的性能，有一种一般的方法。与 CPS 不同，无论有没有反射它都有效。我们处理的是概念上的、抽象的步骤序列，它不是列表，不是同质的，甚至不是数据结构；我们的方法就是把它表示为具体而高效的序列数据结构。只要一个运算符满足结合律，并且只递归地遍历其中一个参数，这个方法就适用。
