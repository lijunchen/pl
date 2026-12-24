#import "../common.typ": *

= 局部函数依赖：解决 show . read 问题和 XML 生成问题 <oleg-solve-read-show>

#note[原文：#link("https://okmij.org/ftp/Haskell/solve-read-show.lhs")[Local functional dependencies: solving show . read and XML generation problems]，2006 年 8 月 14 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/typecast.html#solving-read-show")[Solving the show . read problem]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）。]

据我理解，问题是这样的：要用不同类型的数据，构造 XML 文档的不同实现。希望能写出

```haskell
p (p "foo")
```

并指明所要的 XML 文档的类型，例如

```haskell
(p (p "foo")) :: XMLTree
```

或者

```haskell
(p (p "foo")) :: IO ()  -- 用来输出 XML 文档
```

等等。

显然，函数 `p` 必须重载，类型是 `p :: a -> xml`。然而，`p (p "foo")` 表现出“`show . read`”问题：内层的 `p`，结果应当是什么类型？函数依赖有助于消除歧义，可惜这里不能声明任何依赖。字符串应当能用于不同类型的 XML 文档，因此不能声明 `p` 的参数决定结果；而同一类型的 XML 文档，又能用不同类型的子元素来创建。我们的确遇到了 `show . read` 问题。

幸好有一个解法，既不涉及代理，也不需要类型标注，而是用“语法提示”告诉类型检查器，要的是哪种中间类型。更准确地说，是声明局部的函数依赖。于是可以写

```haskell
p c = build "p" [embed c]

test1 :: XML
test1 = p [[p [[p "foo"]]]]
```

我们的语法拐杖就是列表记法 `[[x]]`。本来用一对方括号就行，不过我们想避免重叠实例（下面这段自足的代码就是这样做的）。

```haskell
{-# OPTIONS_GHC -fglasgow-exts #-}
{-# OPTIONS_GHC -fallow-undecidable-instances #-}
module GenXML where

data XML = Element String [XML] | CDATA String deriving Show

class Build child xml | xml -> child where
    build :: String -> [child] -> xml

instance Build XML XML where
    build = Element

-- 这个类型类没有函数依赖

class Embed a child where
    embed :: a -> child

instance Embed String XML where
    embed = CDATA

-- 这个实例表现出函数依赖 child -> a
instance TypeCast a XML => Embed [[a]] XML where
    embed [[x]] = typeCast x


p c = build "p" [embed c]

test1 :: XML
test1 = p [[p [[p "foo"]]]]
```

```haskell
-- 我们的银弹

class TypeCast   a b   | a -> b, b->a   where typeCast   :: a -> b
class TypeCast'  t a b | t a -> b, t b -> a where typeCast'  :: t->a->b
class TypeCast'' t a b | t a -> b, t b -> a where typeCast'' :: t->a->b
instance TypeCast'  () a b => TypeCast a b where typeCast x = typeCast' () x
instance TypeCast'' t a b => TypeCast' t a b where typeCast' = typeCast''
instance TypeCast'' () a a where typeCast'' _ x  = x
```
