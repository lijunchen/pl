#import "../common.typ": *

= Haskell 中的数据泛型与数据可扩展程序设计 <oleg-generics>

#note[原文：#link("https://okmij.org/ftp/Haskell/generics.html")[Data-Generic and Data-Extensible Programming in Haskell]，作者最后更新于 2014 年 1 月 1 日。]

== SYB 中看似不可能的泛型 map

我们给出泛型 map 在泛型程序设计框架 SYB 中的实现——它长期以来被认为是不可能的。我们只用 GHC base 的 `Data.Data` 模块提供的操作。我们的 `gmap` 是最优的：数据类型中不受映射影响的部分根本不被遍历。代码中没有一个不安全的操作。而且，如果要映射的函数是全的，并且 `Data.Data` 实例实现得正确，`gmap` 就是全的。尽管它写在依赖运行时类型内省、破坏参数性的框架 `SYB` 中，我们的 `gmap` 却是参数的。

泛型 map 是表的 map 以及相关函数的推广：

```haskell
         map   :: (a->b) -> [a] -> [b]
         map2  :: (a->b) -> [[a]] -> [[b]]
         mapl  :: (a->b) -> Either a w -> Either b w
         mapx  :: (a->b) -> Tree (Maybe (a,Int)) -> Tree (Maybe (b,Int))
         ...
```

所有这些各不相同的映射操作都成为同一个函数 `gmap` 的特例。它也是 `Functor` 的 `fmap` 的泛型版本：

```haskell
         class Functor c where fmap :: (a->b) -> c a -> c b
```

通常，每定义 `Functor` 的一个新实例，我们都得为 `fmap` 写代码。泛型 map 则一劳永逸地写好，适用于任何属于 `Data.Data` 的数据类型。`gmap` 的代码就是那个“样板”，它以抽象的方式表达了把一个 `(a->b)` 函数映射到一个数据类型上意味着什么。

长期以来，人们认为在 SYB 中写不出 `gmap`。尽管 SYB 有许多名字里含有“map”的函数，但没有一个是 `List.map` 的推广。乍一看，泛型 fold `gfold`，即表 fold 的推广，让我们很容易定义出与泛型 map 相当接近的东西，即

```haskell
         gmappish :: (Data a, Data (c a)) => (a -> a) -> c a -> c a
         gmappish f x = traverse x
          where
          traverse :: Data a => a -> a
          traverse x = unID $ gfoldl k z x
          z = ID
          k (ID ca) b | Just fb <- castfn f = ID (ca (fb b))
          k (ID ca) b = ID (ca (traverse b))

         newtype ID a = ID{unID :: a}

         castfn :: (Typeable a, Typeable b, Typeable c, Typeable d) =>
                   (a -> b) -> Maybe (c -> d)
         castfn f = cast f
```

操作 `gfold` 遍历一个值的直接子成分。如果一个子成分可以作为参数传给变换函数 `f`（即类型匹配），就对它作变换。否则就递归地遍历它。当 `f` 保持类型时，函数 `gmappish` 看起来确实像 `gmap`。可惜有两个问题：`gmappish` 推广不到会改变被变换值类型的映射。而且，`gmappish` 并不真是一个 map：它不是参数的。

推广的失败很容易从 `gmappish` 所基于的 `gfoldl` 的类型看出来：

```haskell
         gfoldl :: (forall d b. Data d => c (d -> b) -> d -> c b) ->
                   (forall g. g -> c g) -> a -> c a
```

函数 `gfoldl` 对类型为 `a` 的值作 fold，产生结果 `c a`，其中类型构造子 `c` 提供遍历的上下文。关键在于结果是以被 fold 的值的类型为参数的。然而对于泛型 map，我们需要的结果类型不同，它与输入类型有复杂的关系，见前面 `map2`、`mapl`、`mapx` 的签名。泛型 fold `gfoldl` 还不够泛型。

`gmappish` 的非参数性很微妙，所以我们用对 `Tricky` 数据类型作映射的例子来解释：

```haskell
         data Tricky a = Tricky a Int

         tricky_mappish :: Data a => (a->a) -> Tricky a -> Tricky a
         tricky_mappish = gmappish

         trickish1 = tricky_mappish not (Tricky True 1)
         -- Tricky False 1

         trickish2 = tricky_mappish (+1) (Tricky (0::Int) 1)
         -- Tricky 1 2
```

这里 `tricky_mappish` 只是 `gmappish` 用于在 `Tricky a` 上映射的一个实例；例如，`trickish1` 把 `not` 映射到 `Tricky Bool` 上，得到预期的结果。例子 `trickish2` 把后继函数映射到 `Tricky Int` 上——于是它把数据类型中能找到的每个 `Int` 都加一，不管那个 `Int` 是 `Tricky` 的类型参数的实例，还是一个无关的 `Int` 成分。因此 `gmappish` 有一种“副作用”：它变换了数据类型中比预期更多的成分。完全不能像对 `fmap` 那样对它作推理：`gmappish f . fmap g /= fmap (f . g)`。它不是参数的，破坏了融合律。

我们的解决方案有两个关键洞见，分别针对 `gmappish` 的两个问题。第一个问题是 `gfoldl` 无法表达改变结果类型的映射。一个“序列化—变换—反序列化”的技巧绕过了这个问题。可以把 `gmap` 想象成把它的参数写入一个文件，系统地变换这个文件，再把结果读回来，读回的类型可能不同。SYB 对泛型 show 和 read 有很好的支持。当然，我们并不真的写任何文件；我们的“序列化”

```haskell
         type Serialized = (Constr,[Dyn])
         data Dyn = forall a. Data a => Dyn a

         data Kids a = Kids{growUp:: [Dyn]}
         serialize :: Data a => a -> Serialized
         serialize x = (toConstr x, growUp $ gfoldl k (const (Kids [])) x)
           where k (Kids l) a = Kids (l ++ [Dyn a])
```

把一个值“写成”数据构造子描述符，后跟它的参数表，这些参数被惰性地“序列化”（即包装在 `Dyn` 中）。反序列化步骤用 `gunfold` 写成，它从可能经过变换的子成分重新装配出值。函数 `gmapt`（下文描述）对子成分作映射。由于 `gmapt` 需要一个模板（接下来讨论），反序列化并行地处理序列化的值和模板。

```haskell
         data UnfldStateT a = UnfldStateT a [Dyn] [Dyn]

         rebuild :: (Data a, Data b, Data t) =>
                    (a->b) -> Serialized -> Serialized -> t
         rebuild f (tcon, tkids) (con, kids) =
                case gunfold k (\g -> UnfldStateT g tkids kids) con of
                  UnfldStateT a [] [] -> a
           where k (UnfldStateT ca (tkid:tkids) ((Dyn kid):kids)) =
                     UnfldStateT (ca (gmapt f tkid kid)) tkids kids
```

`gmappish` 的组合性问题来自它的来者不拒：当多态的 `gmappish :: (a->a) -> c a -> c a` 被实例化时（比如把 `a` 实例化为具体类型 `Int`，把 `c` 实例化为具体的 `Tricky`），它试图映射任何类型恰好是 `Int` 的成分，不管那个 `Int` 是否来自把 `a` 实例化为 `Int`。解决办法是用一个#emph[模板]来区分两者：模板是实例 `c X`，其中 `X` 是某个私有类型。映射函数并行地遍历值（比如类型为 `Tricky Int`）和模板（类型为 `Tricky X`）。当我们遇到一个 `Int` 成分并想变换它时，就检查模板中对应的成分是否具有类型 `X`。这种“X 标记位置”的想法最早由 Claus Reinke 描述。我们进一步发展了它：我们的模板是转瞬即逝的，即 `undefined`。我们只关心它的类型及其成分的类型。因此，我们的方法避免了任何不安全的操作。我们在进一步遍历真实的值、逐层了解其结构的同时，增量地构建模板。下面是 `gmap` 代码的其余部分。主力是 `gmapt`，它除了要变换的值之外，还接受类型为 `Dyn` 的模板。

```haskell
         gmap :: forall a b c .
                 (Data a, Data b, Data (c a), Data (c b), Data (c X)) =>
                 (a -> b) -> c a -> c b
         gmap f = gmapt f (Dyn (undefined::c X))

         data X = X deriving (Data,Typeable)

         gmapt :: (Data a, Data b, Data x, Data y) => (a -> b) -> Dyn -> x -> y
         gmapt f trep = maybe (\x -> traverse (trep,x)) ifmarked $ castfn f
          where
           hasmark :: Dyn -> Bool
           hasmark (Dyn x) = typeOf x == typeOf X

           -- 被 gmap 的值 x 的类型正好可以由 'f' 来变换
           -- 只有当 'x' 带有标记时我们才作变换
           ifmarked f x | hasmark trep = f x
           ifmarked f x = traverse (trep,x)

           -- 优化：t 中没有标记，它下面没有东西要映射
           traverse (Dyn t,x) | typeOf t == typeOf x =
                       maybe (error "traverse1") id $ cast x
           traverse (Dyn t,x) | (tcon,tkids) <- splitTyConApp (typeOf t),
                                (con,kids)   <- splitTyConApp (typeOf x),
                                not (length tkids == length kids && tcon == con) =
              error $ unwords ["template type", show (typeOf t),
                               "inconsistent with value type", show (typeOf x)]
           traverse (Dyn t,x) = rebuild f (serialize t1) xdyn
             where xdyn@(con,kids) = serialize x
                   t1 = fromConstr con `asTypeOf` t  -- 构建转瞬即逝的模板
```

代码中有许多内部自洽性检查，它们永远不应当触发。代码包含一个优化：如果模板（去掉 `Dyn` 之后）与被映射的值具有相同的类型，那里面就没有 `X`，因此没有东西要映射。于是我们立即原样返回该值，不作变换，甚至不遍历。

总之，我们展示了 `Data`/`Typeable` 的一个令人惊讶的应用：一劳永逸地泛型地定义 Functor 的 `fmap`。正如泛型 `fmap` 所应当的那样，我们的 `gmap` 是全的（对于全的映射函数）和参数的。它也是最优的，只遍历值中需要的部分。我们的方法综合了假的序列化—反序列化和虚设的“X 标记位置”模板。Claus Reinke 恰当地总结了这一方法：“如果我把自己选的比喻贯彻到底，我就会知道 X 只在地图上标记位置，而不是在实地上（否则人人都能找到宝藏了……）。你那个浅的、增量构建的、不完全的副本只是地图的另一种表示，而由于地图和 X 都对函数的用户隐藏，大家皆大欢喜。”

我非常感谢 2008 年 6 月至 7 月在 Hs-Generics 邮件列表上与 Claus Reinke 和 Alexey Rodriguez-Yakushev 的许多批评性的、富有启发的讨论。

=== 版本

当前版本为 2008 年 7 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/GMap.hs")[`GMap.hs`]（9K） \
带许多测试的完整代码

Hs-Generics 邮件列表上题为“gMap in SYB1”和“compositional gMap in SYB1”的讨论，2008 年 7 月。\
#link("http://www.haskell.org/pipermail/generics/2008-July/000349.html") \
#link("http://www.haskell.org/pipermail/generics/2008-July/000362.html")

Claus Reinke: Traversable Functor Data,or: X marks the spot \
2008 年 6 月 24 日星期二 14:45:18 EDT 发表在 Hs-Generics 邮件列表上的消息 \
#link("http://www.haskell.org/pipermail/generics/2008-June/000343.html") \
这条消息提出了“X 标记位置”的想法。它在 `gmap` 中得到了进一步发展，专门用来避免任何不安全的操作。

Ralf Lämmel and Simon L. Peyton Jones: Scrap Your Boilerplate: A Practical Design Pattern for Generic Programming TLDI 2003, pp. 26-37 \
#link("http://www.research.microsoft.com/~simonpj/papers/hmap/") \
这是引入 SYB 的论文。

Claus Reinke: Re: compositional gMap in SYB1 \
2008 年 7 月 29 日星期二 15:25:02 EDT 发表在 Hs-Generics 和 Haskell-Libraries 邮件列表上的消息 \
#link("http://www.haskell.org/pipermail/generics/2008-July/000367.html") \
这条消息把 `gmap` 变成了泛型 traverse，即一劳永逸地实现的 `Traversable.traverse`。

== 把数据类型具体化为图项

把数据#emph[类型]表示为图#emph[项]的需求时不时会出现。2011 年 8 月，Philip Wadler 想知道一个数据类型是否递归，如果不是，它的最大深度是多少。2013 年 11 月，Anthony Clayden 希望把描述数据库表的数据类型变成表示该表模式的项（放进模式表中）。一旦有了数据类型声明的项表示——带有数据构造子及其参数的描述——所有这些问题都很容易回答。正如提问者所指出的，获得这样的项，即具体化一个数据类型，出人意料地困难。我们给出一个使用 `Data.Data` 的一般解决方案，它是泛型程序设计框架 SYB 的核心。`Data.Data` 以及相关的 `Data.Typeable` 是 GHC base 的一部分。作为我们方法的例证，我们回答了 Wadler 和 Clayden 的问题。

具体化一个数据类型可能看起来很容易。给定该数据类型的一个值，我们用 `gMapQ` 遍历它，找出它的所有成分及其类型。例如，对 `[(Just 'a', True)]` 的遍历可能产生如下的树

```haskell
         TData "[((Maybe Char),Bool)]"
           [TCon "(:)"
             [TData "((Maybe Char),Bool)"
               [TCon "(,)" [TData "Maybe Char" [TCon "Just" [TData "Char" []]],
                            TData "Bool" [TCon "True" []]]],
              TCon "[]" []]]
```

如果我们手头只有 `[(Nothing, True)]::[(Maybe Char,Bool)]` 或 `[]::[(Maybe Char,Bool)]` 这样的值呢？仅仅给定类型 `Maybe Char`，没有具体的值，我们就得确定数据构造子 `Just` 和 `Nothing`、它们参数的类型、那些类型的数据构造子，等等。这个问题看起来仍然容易：`Data.Data` 提供了函数 `dataTypeOf :: Data a => a -> DataType`，它描述数据类型 `a` 而不需要它的任何具体值（换句话说，`dataTypeOf` 不对它的参数求值）。数据类型描述包含数据类型的名字、种类（代数类型、`Integer`、`Float` 等）以及它的构造子的名字。可惜，这个描述只给出数据构造子的名字——没有给出它们参数的个数和类型。换句话说，`dataTypeOf` 给出的是数据类型的浅描述，信息太少，构造不出它的图。

幸运的是，`Data.Data` 还有另一种无需值就能描述数据类型的方式：

```haskell
         gunfold :: (forall b r. Data b => c (b -> r) -> c r) -> (forall r. r -> c r) -> Constr -> c a
```

`gunfold` 本身只做浅遍历，但它可以递归地应用。它的签名有点奇怪。我们来看它的一个实例，即 `a` 为 `Maybe Char` 的时候：

```haskell
         gunfold :: (forall b r. Data b => c (b -> r) -> c r) ->
                    (forall r. r -> c r) -> Constr -> c (Maybe Char)
         gunfold k z c | c == constructor_Nothing = z Nothing
         gunfold k z c | c == constructor_Just    = k (z Just)
```

在最后一行，`k` 接收类型为 `c (b->r)` 的 `z Just`，其中 `r` 是 `Maybe Char`，`b` 是 `Char`；`b` 正是我们需要的：构造子 `Just` 的参数类型。由我们提供的 `k` 不仅能得知构造子的参数类型——`gunfold` 的签名还保证了该类型属于 `Data`，因此可以依次被内省和 `gunfold`。这就是我们解决方案的总体思路。它通过一对相互递归的函数来实现

```haskell
         describe_type' :: Data a => IgnoreTypes -> SeenTypes -> CTTree a
         describe_ctor  :: Data a => IgnoreTypes -> SeenTypes -> Constr -> CCList a

         type SeenTypes   = [TypeRep]
         type IgnoreTypes = [TypeRep]
```

前者找出构造子的名字，后者描述给定构造子的参数。两者一起把数据类型 `a` 具体化为如下结构的项

```haskell
         data TRepTree = TData TRep [TCon] | BackRef TypeRep

         data TRep = forall a. Data a => TRep a
         data TCon = TCon Constr [TRepTree]      -- 一个数据构造子及其参数
```

`TRep` 给出数据类型的名字、种类及其构造子的名字，而 `TCon` 描述一个数据构造子（由 `Data.Data.Constr` 命名）及其所有参数。由于数据类型可以是递归的，表示中可能含有环，用 `BackRef` 来编码。我们的函数必须记录已经描述过的数据类型（参数 `SeenTypes`），并相应地构建 `BackRef`。最后，我们允许用户阻止对特定数据类型的遍历。例如，可能希望把 `[Char]` 当作原子的字符串数据类型，而不是字符的表。函数 `describe_type` 把这一切组合在一起：

```haskell
         describe_type :: forall a. Data a => IgnoreTypes -> a -> TRepTree
         describe_type ignore _ = tree
          where
          CTTree tree = describe_type' ignore [] :: CTTree a
```

开头那个例子中的数据类型描述如下，结果显示在注释中。与本文开头的描述相比，下面这个更详细：我们现在看到了 `Bool` 和 `Maybe Char` 的所有数据构造子。

```haskell
         t1 = describe_type [] ([] :: [(Maybe Char, Bool)])
         {-
         TData [((Maybe Char),Bool)]
           [TCon [] [],
            TCon (:)
             [TData ((Maybe Char),Bool)
               [TCon (,)
                [TData Maybe Char [TCon Nothing [], TCon Just [TData Char []]],
                 TData Bool [TCon False [],TCon True []]]],
               BackRef [((Maybe Char),Bool)]]]
         -}
```

一旦构造出 `TRepTree`，回答 Wadler 和 Clayden 的问题就很容易了。前者问的是一个数据类型是否有递归的子成分；如果没有，它的最大深度是多少。例如，`Pair Int (Either Int Int)` 的深度是 3。深度计算就是对 `TRepTree` 的标准深度优先遍历，在所有分支上累积深度的最大值。如果遇到 `BackRef`，数据类型就是递归的，深度为无穷。Clayden 的问题，即挑出所有 newtype 描述，也通过这种遍历得到回答。

我们看到，常常显得神秘的 `gunfold` 只凭数据构造子的名字及其数据类型，无需手头有具体的值，就能告诉我们该构造子的参数。而且，`gunfold` 可以递归地应用于参数。结果，我们把数据类型具体化为一个 `TRepTree` 项，即数据类型的图。我们回答了 Wadler 关于类型内省的一般问题：“关于类型的信息能否变成一个图，并作为图来操纵”。

=== 版本

当前版本为 2013 年 12 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TypeReflFull.hs")[`TypeReflFull.hs`]（12K） \
带注释和测试的完整 Haskell 代码

== 多态变体：解决表达式问题

现有的 HList 记录无需进一步编程就支持多态变体，即可扩展的递归开放和数据类型，与 OCaml 的多态变体颇为相似。变体子类型是自动的。因此 HList 解决了（至少在面向对象中）为人熟知的“表达式问题”——能够给数据类型添加新的可选项，并扩展旧的处理函数以处理扩展后的变体，最大限度地重用旧代码而不改动它。而且，未扩展的数据类型的值可以不费周折地由扩展后的函数处理。反之，试图把未扩展的函数应用于扩展后数据类型的值，会导致类型错误。

我们的多态变体字面意义上就是开放的余积：HList 可扩展多态记录的#emph[对偶]。这种对偶性就是#emph[否定]：

```
            NOT (A | B) -> (NOT A & NOT B)
```

这个蕴涵式是 De Morgan 律的一部分，它在经典逻辑中成立，更重要的是在直觉主义逻辑中也成立。我们对和的编码就是这条定律直截了当的 Curry–Howard 映像。

我们用 HList 记录实现多态变体，不用类型类，不用类型层面编程或任何其他类型技巧。事实上，除了注释之外，没有类型标注、类型声明或任何其他对类型的提及。

=== 版本

当前版本为 1.0，2006 年 7 月 2 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/VariantP.hs")[`VariantP.hs`]（5K） \
带许多例子的完整代码。代码基于 HList 库（并包含在其发行版中）。

#link("https://okmij.org/ftp/Haskell/open-coproduct.txt")[`open-coproduct.txt`]（4K） \
Polymorphic variants (extensible, recursive sums) with HList \
2006 年 7 月 2 日星期日 18:35:12 -0700 (PDT) 发表在 Haskell 邮件列表上的消息

#link("http://guppy.eng.kagawa-u.ac.jp/~kagawa/PVH") \
Koji Kagawa: Polymorphic Variants in Haskell \
发表于 Haskell Workshop 2006 \
这篇论文提出了解决表达式问题的一种相当不同的方案，把开放“数据类型”的构造子编码为类方法。我们的例子仿照了这篇论文的贯穿示例。

== SYB3 主题的一个变奏

我们描述基于类型类的泛型程序设计框架 SYB3 的一个变体，它既避免了高秩类型，也避免了相互递归的实例。由于避免了后者，我们的代码与 SYB3 不同，甚至在 Hugs 中也能运行。这段代码是在塔林的 ICFP05 上写的：我对相互递归实例的必要性表示怀疑，Simon Peyton-Jones 便向我提出了这个挑战。感谢 Chung-chieh Shan 的许多有益的讨论。

下面的代码文件严格遵循 Laemmel 和 Peyton-Jones 在 ICFP2005 报告中贯穿示例的布局。注释说明了代码的哪一部分是“库”，哪一部分是（与数据结构无关的）“泛型函数”，哪一部分覆盖了泛型函数的一般处理。代码有两个例子；其中之一是原始 SYB3 论文中的 gsize。

我们对 SYB3 的变体利用了这样一个事实：受类型类约束的多态和高秩多态可以部分地相互替换。更确切地说，我们为函数和字典使用类型代码。类型代码随后必须由一个类似于 HList 的 `Apply` 的类型类来解释（参见 `HMap`）。这一额外的解释步骤是本变体在概念上与 SYB3 的主要差别，它在很大程度上去掉了 SYB3 中函数组合子这一重要思想。

=== 版本

当前版本为 2005 年 10 月 5 日。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/SYB3V/dat1.hs")[`dat1.hs`]（4K） \
这个文件描述一个中间步骤，以便更容易理解下面的最终代码。目前这段代码仍然使用递归实例，但原因不同，而且只用于表这样的递归数据类型。我们已经不需要高秩函数了。

#link("https://okmij.org/ftp/Haskell/SYB3V/dat2.hs")[`dat2.hs`]（4K） \
借助一点 CPS，我们现在即使对递归数据类型也消除了递归的实例依赖。这是我们的最终解决方案。

Re: Scrap your boilerplate and Variants \
从 2006 年 10 月 24 日星期二 23:28:24 EDT 发表在 Haskell-Generics 邮件列表上的一条消息开始的讨论

我们的灵感来源，SYB3：Ralf Laemmel 和 Simon Peyton-Jones 的 Scrap your boilerplate with class: extensible generic functions。In: Proceedings of ICFP 2005.

== 顺着样板代码一路粉碎

#emph[Smash] 是一种基于#emph[类型层面] typecase 的泛型程序设计方法，最好把它理解为“Scrap your boilerplate I”（SYB1）的静态对偶。Smash 方法善于表达这样的遍历：结果的类型是从变换器的类型以及原始项的类型/结构#emph[计算]出来的。一个例子是在一个任意的项（例如由 Maybe、元组、表构成）中把所有 Float 替换为 Double；结果类型是计算出来的，无需指定。

SYB1 在遍历项并对特定类型的子项调用用户函数时，依赖于运行时的 typecase。后者需要运行时类型表示，这由类型类 Typeable 提供。该类型类实现了方法 cast，用于从“泛型类型”到特定类型的安全转换。我们注意到，#emph[类型层面的] typecase 在 Haskell 中一直存在：它就是 HList 的类型相等谓词 `TypeEq`。

我们的泛型函数与 SYB1 的一样，是普通函数。然而，由于对每个子项的变换是在编译时选定的，我们不需要任何转换、运行时类型表示或 Typeable。我们也不需要高秩类型。另一个与 SYB1 不同之处是遍历策略的集合是可扩展的：在为 gmap、gshow、gfold 和 geq 预定义的策略之外，程序员随时可以添加新的一类遍历。

我们最一般的泛型函数是 `gapp`，它把一个泛型函数应用于一个项。泛型函数完全是字面意义上地由两部分构成。第一部分是项遍历策略，由一个标签标识。一种策略可以是用提供的归约函数来“归约”一个项（参见树上的 fold）。另一种策略重建一个项。泛型函数的第二个成分是 `spec`，即“例外”或特设变换的 HList。`spec` 的每个元素都是一个普通函数，说明如何变换特定类型的项。例外覆盖泛型遍历：如果输入项的类型与 `spec` 中某个函数的参数类型匹配，我们就应用那个函数。如果没有特定的函数适用，就执行遍历策略中隐含的泛型动作。

为每个输入子项选择合适变换器的算法，相当于重载解析算法。因此 Smash 在类型检查器本身之中实现了类型类实例选择算法。下面的消息描述了如何用 Smash 实现类型类，并且还能灵活地对“实例”重新排序、检查和删除。

=== 版本

当前版本为 1.2，2007 年 6 月 5 日。

=== 参考文献

#link("http://code.haskell.org/generics/comparison/SmashA/Syb4A.hs") \
带完整注释的代码，包括核心以及 gmap、gfold、gshow、geq 的几种典型遍历策略。所有这些策略都有例子。该目录中的其他文件是 Alexey Rodriguez Yakushev、Alex Gerdes 和 Johan Jeuring 的泛型程序设计比较框架中的示例应用和例子。代码在 GHC 6.4.1 和 6.6 上测试过。

#link("https://okmij.org/ftp/Haskell/smash-first.txt")[`smash-first.txt`]（8K） \
Smash your boiler-plate without class and Typeable \
描述最初的 Smash 方法的消息，发表在 Haskell 邮件列表上，2006 年 8 月 10 日 21:16:34 -0000

#link("https://okmij.org/ftp/Haskell/smash-along.txt")[`smash-along.txt`]（12K） \
Smash along your boilerplate; how to traverse a non-existent term \
改进和推广后的方法，描述于 2007 年 6 月 5 日星期二 00:09:02 -0700 (PDT) 发表在 Haskell 邮件列表上的消息中

#link("http://www.haskell.org/haskellwiki/Applications_and_libraries/Generic_programming/Smash") \
Haskell Wiki 上的“Smash”

== 对不存在的项作泛型遍历

Smash 泛型程序设计方法让程序员能添加新的一类遍历。我们展示一个这样的扩展，即惰性 gmap，以及它在对不存在的项作映射上的应用。这让我们能实现 gminimum 和 gmaximum——它们遍历 `undefined`，产生所需类型的完全有定义的最小（相应地，最大）项：

```haskell
             gminimum () :: (Maybe Int,Either Bool (Maybe Char))
            -- ==> (Nothing,Left False)
            gmaximum () :: (Maybe Int,Either Bool (Maybe Char))
            -- ==> (Just 2147483647,Right (Just '\1114111'))
```

遍历 `undefined::(Maybe Int,Either Bool (Maybe Char))` 的结果是 `(Nothing,Left False)`。我们利用了这样一个事实：`undefined` 代表任何结构的项，并且可以解构、可以遍历。Haskell 的非严格性让我们能有意义地遍历不存在的项。

遍历不存在的和，比如 `undefined::Either Int Char`，需要特别注意。和给了我们选择。我们应当报告可用的可选项，让用户去选择和的一个成分。`gminimum` 的实现总是选择第一个可用的可选项；`gmaximum` 选择最后一个。

函数 `gminimum` 与反类型检查器相近，因为两者都把“未定义”转换为“有定义”。反类型检查器只产生多态函数，而 `gminimum` 产生数据，包括单态函数。

=== 版本

当前版本为 1.1，2007 年 6 月 5 日。

=== 参考文献

#link("http://code.haskell.org/generics/comparison/SmashA/Syb4ABuild.hs") \
惰性 gmap 策略的实现和许多例子。

#link("https://okmij.org/ftp/Haskell/smash-along.txt")[`smash-along.txt`]（12K） \
Smash along your boilerplate; how to traverse a non-existent term \
讲解见 2007 年 6 月 5 日星期二 00:09:02 -0700 (PDT) 发表在 Haskell 邮件列表上的消息的后半部分

== 泛型反序列化

要通过网络发送数据或把它存入文件，我们通常需要把对象转换（“转储”）为字节、字符串或其他与平台无关的单位的流。我们还应当能从这种转储形式重构对象——反序列化。序列化的对象一般应当同时表示原对象的结构和内容。不过，常常可以假定结构（用数据库的说法是“模式”）是固定的，于是（反）序列化只需处理内容。

序列化可以用泛型 fold 泛型地写出来。下面的 Smash 代码说，序列化一个对象的结果是它所有原始字段的表。

```haskell
           serialize xs = gapp (TL_red concat) primitive_fields_show xs
            primitive_fields_show =
                (\ (s::Int)    -> [show s]) :+:
                (\ (s::Float)  -> [show s]) :+:
                (\ (s::String) -> [s])      :+:
                HNil                       -- 以后还可以添加更多
```

例如，对于下面这个表示公司的数据类型和一个示例项（来自 SYB 论文中著名的例子）

```haskell
         data Company  = C [Dept];          data Dept     = D Name Manager [Unit]
         data Unit     = PU Employee | DU Dept
         data Employee = E Person Salary;   data Person   = P Name Address
         data Salary   = S Float;           type Manager  = Employee
         type Name     = String;            type Address  = String

         genCom = C [D "Research" (E (P "Laemmel" "Amsterdam") (S 8000.0))
                      [PU (E (P "Joost" "Amsterdam") (S 1000.0)),
                       PU (E (P "Marlow" "Cambridge") (S 2000.0))],
                     D "Strategy" (E (P "Blair" "London") (S 100000.0)) []]
```

`serialize genCom` 产生表

```haskell
         ["Research","Laemmel","Amsterdam","8000.0","Joost","Amsterdam",
          "1000.0","Marlow","Cambridge","2000.0","Strategy","Blair",
          "London","100000.0"]
```

Hugh Perkins 提出了编写泛型反序列化器的问题，它应当适用于泛型程序设计库的论域中任何结构的项。他的具体应用是表示 XML 文档的复杂项。反序列化器确实可以泛型地写出来：初步近似地说，它是对项的泛型单子 map。它接受一个项（即原型），以及作为单子状态的、已序列化的原始字段表。反序列化器遍历原型，把每个原始字段替换为单子状态中对应的值。例如，假定有如下的序列化字段表：

```haskell
            retro = ["Metaphysics", "Kant","Koeningsberg","800.0",
                      "Hume","Edinburgh","100.0",
                      "Marlowe","Cambridge","200.0",
                      "Ruling","Thatcher","London","50000.0"]
```

并以 `genCom` 为原型，`deserialize genCom retro` 把公司“升级”，得到项

```haskell
         C [D "Metaphysics" (E (P "Kant" "Koeningsberg") (S 800.0))
            [PU (E (P "Hume" "Edinburgh") (S 100.0)),
             PU (E (P "Marlowe" "Cambridge") (S 200.0))],
            D "Ruling" (E (P "Thatcher" "London") (S 50000.0)) []]
```

在讨论中，Jeremy Gibbons 指出 McBride 和 Paterson 的 idiomatic traverse 涵盖了单子 gmap。详细讨论见他与 Oliveira 合写的论文。

=== 版本

当前版本为 1.2，2007 年 7 月 3 日。

=== 参考文献

#link("http://code.haskell.org/generics/comparison/SmashA/Deserialize.hs") \
序列化一个项、并用单子泛型 map 对其反序列化的完整代码。

Hugh Perkins 等人。Hs-Generics 邮件列表上的讨论，2007 年 6 月 26 日至 7 月 3 日。

Jeremy Gibbons and Bruno C. d. S. Oliveira. The essence of the Iterator pattern. \
#link("http://web.comlab.ox.ac.uk/jeremy.gibbons/publications/#iterator")
