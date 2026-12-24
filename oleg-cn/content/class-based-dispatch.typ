#import "../common.typ": *

= 按类型类作动态分派 <oleg-class-based-dispatch>

#note[原文：#link("https://okmij.org/ftp/Haskell/class-based-dispatch.lhs")[Type-class-based dispatch]，2003 年 3 月 23 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/TypeClass.html#class-based-dispatch")[Dynamic dispatch on a class of a type]（已收入本文集的《把类型类用到极致》）。]

本文举例说明 Haskell 中的动态类型#emph[类]转换。我们希望根据类型所属的类来分派，而不是根据类型本身来分派。换句话说，我们想模拟 `IsInstanceOf`。这个问题最初是 Hal Daume III 于 2003 年 3 月 20 日在 Haskell 邮件列表的帖子“simulating dynamic dispatch”中提出的：

#link("http://www.haskell.org/pipermail/haskell/2003-March/011518.html")

Hal Daume 写道：

#quote(block: true)[
我希望能够根据类的实例来模拟某种动态分派。基本上就是一个函数，它接受一个值，看这个值是哪些类的实例，据此做不同的事。一个简单的例子，也许是 `maybeShow` 函数，它在语义上是这样的：

```haskell
maybeShow x
| typeOf x `instanceOf` Show = show x
| otherwise = "?"
```

我已经尝试了一阵子，想模拟下面这样的东西：

```haskell
class Foo a where { foo :: a -> Bool }
class Bar a where { bar :: a -> Bool }
foo x
| typeOf x `instanceOf` Foo = Just (foo x)
| typeOf x `instanceOf` Bar = Just (bar x)
| otherwise                 = Nothing
```
]

下面的代码说明怎样根据类型类的上下文来实现动态分派。没有使用任何不安全的操作。末尾的测试表明，我们的确能模拟 Hal 所要的例子。

代码依靠存在数据类型，用 `hugs -98` 和 `ghci -fglasgow-exts` 都能运行。

== 根据约束作动态分派：Foo、Bar 还是 Quux

首先定义用来分派的类：

```haskell
class Foo a where { foo :: a -> String }
class Bar a where { bar :: a -> String }
class Quu a where { quu :: a -> String }
```

再给它们添上实例：

```haskell
instance Foo Int where
   foo x = "this is foo calling: " ++ (show x)

instance Bar Char where
   bar x = "this is bar calling: " ++ (show x)
instance Bar Int where
   bar x = "this is bar calling: " ++ (show x)

instance Quu [Bool] where
   quu x = "this is quu calling: " ++ (show x)
```

接着引入论域（universe），它带有隐藏的约束

```haskell
data PACK = forall a . Foo a => MkFoo a | forall a . Bar a => MkBar a
          | forall a . Quu a => MkQuu a
```

以及打包器，即注入函数：

```haskell
class Packable a where
   pack:: a -> PACK
```

下面三个实例，是上面引入的 `Foo`、`Bar` 和 `Quu` 的实例的“逆”。一个类型可以是几个类型类的成员，下面的实例就用来消除歧义。例如，类型 `Int` 既是类 `Foo` 的成员，又是类 `Bar` 的成员。下面第一个实例声明让 `Int` 与类 `Foo` 相匹配，因此看到 `Int` 时，就会按 `Foo` 来分派。

```haskell
instance Packable Int where
   pack = MkFoo

instance Packable Char where
   pack = MkBar

instance Packable [Bool] where
   pack = MkQuu
```

最后是分派器

```haskell
instance Foo PACK where
   foo (MkFoo x) = foo x

instance Bar PACK where
   bar (MkBar x) = bar x

instance Quu PACK where
   quu (MkQuu x) = quu x
```

以及动态类分派的测试：

```haskell
test:: (Packable a) => a -> String
test = dispatch . pack
  where
   dispatch x = case x of
         (MkFoo a) -> foo a
         (MkBar a) -> bar a
         (MkQuu a) -> quu a
```

```haskell
-- *Main> test (1::Int)
-- "this is foo calling: 1"
-- *Main> test 'a'
-- "this is bar calling: 'a'"
-- *Main> test [True,False]
-- "this is quu calling: [True,False]"
```
