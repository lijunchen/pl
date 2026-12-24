#import "../common.typ": *

= 用 HList 实现多态变体（可扩展的递归和类型） <oleg-open-coproduct>

#note[原文：#link("https://okmij.org/ftp/Haskell/open-coproduct.txt")[Polymorphic variants (extensible, recursive sums) with HList]，2006 年 7 月 2 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/generics.html#PolyVariant")[Polymorphic variants: solving the expression problem]（已收入本文集的《Haskell 中的数据泛型与数据可扩展程序设计》）。]

现有的 HList 记录不用再写任何程序，就已经支持多态变体，即可扩展的、递归的、开放的和数据类型，与 OCaml 的多态变体十分相似。这样，HList 就解决了（至少在面向对象领域）众所周知的“表达式问题”：不改动已有代码，就能给数据类型增添新的变体。我们应当能扩展旧的处理函数，使之能处理扩展后的数据类型，并尽可能复用旧代码。而且，未扩展的数据类型的值，应当不费周折就能交给扩展后的函数处理。

用 HList 记录来实现多态变体，不用类型类，不用类型层面的编程，也不用其他任何类型技巧。实际上，除了注释之外，根本没有类型标注、类型声明，也没有以任何方式提到类型。

下面的例子仿照 Koji Kagawa 的论文 #link("http://guppy.eng.kagawa-u.ac.jp/~kagawa/PVH")[Polymorphic Variants in Haskell] 中贯穿全文的例子。对同一个问题，那篇论文提出的是截然不同的方案。

首先“声明”一个类似列表的数据类型

```haskell
data List a = Nil | Cons a (List a)
```

稍后再给它增添两种选择。

在这个例子中，先声明标签（标签有四种模型，为简单起见，用最简单也最笨拙的那种）

```haskell
l_nil   = firstLabel
l_cons  = nextLabel l_nil
```

并定义两个构造子：

```haskell
nil consumer = consumer .!. l_nil
cons a l consumer = (consumer .!. l_cons) a (l consumer)
```

基本上这就行了。马上就能构造列表

```haskell
tl2 c = cons 10 (cons 1 (cons 2 (cons 3 nil))) c
```

也能定义处理列表的函数，例如求列表的长度

```haskell
lengthL () =  l_nil  .=. 0
          .*. l_cons .=. (\x a -> a + 1)
          .*. emptyRecord

tekiyou consumer lst = lst (consumer ())
test_lL2 = tekiyou lengthL tl2
```

顺便说一句，列表 `tl2` 其实对任何数（`Num`）都是多态的。

现在，我们想让列表更高效，于是给数据类型 `List a` 再加两种选择。现在它“读作”

```haskell
data List a = Nil | Cons a (List a) | Unit a | App (List a) (List a)
```

只需再定义两个标签 `l_unit` 和 `l_app`，以及两个构造子

```haskell
unit a c = (c .!. l_unit) a
app l1 l2 c = (c .!. l_app) (l1 c) (l2 c)
```

就能把新旧构造子混在一起，造出新的列表：

```haskell
tl3 c = cons 1 (unit 2) c
tl4 c = cons 10 (app tl3 tl2) c
```

旧构造子的代码原封不动。我们可以在扩展后的列表上定义处理函数：

```haskell
sumA () =  l_nil  .=. 0
       .*. l_cons .=. (+)
       .*. l_unit .=. id
       .*. l_app  .=. (+)
       .*. emptyRecord
```

既能把它应用于扩展后的列表

```haskell
test_sum2 = tekiyou sumA tl4
```

也能应用于原来那个简单的、未扩展的列表：

```haskell
test_sum1 = tekiyou sumA tl2
```

不过，扩展后的列表 `tl3` 和 `tl4` 不能传给普通的 `lengthL`。类型错误消息会说，缺少字段 `l_unit`。

但我们可以扩展 `lengthL`，尽可能复用原有的功能：

```haskell
lengthA () =  l_unit .=. const 1
          .*. l_app  .=. (+)
          .*. (lengthL ())

test_lL4 = tekiyou lengthA tl3
test_lL5 = tekiyou lengthA tl4
```

文件 #link("https://okmij.org/ftp/Haskell/VariantP.hs")[`VariantP.hs`] 中有更多例子。

细心的读者会注意到，这里利用了一点：德摩根律

```
NOT (A | B) -> (NOT A & NOT B)
```

不仅在经典逻辑中成立，更重要的是，在直觉主义逻辑中也成立。我们对和类型的编码，正是这条定律在 Curry–Howard 对应下的直接映像。
