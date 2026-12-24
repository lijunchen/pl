#import "../common.typ": *

= 部分签名 <oleg-partial-signatures>

#note[原文：#link("https://okmij.org/ftp/Haskell/partial-signatures.lhs")[Partial signatures]，2004 年 8 月 6 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#partial-sigs")[Partial signatures]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

Malcolm Wallace 写道：

#quote(block: true)[
既然不能写部分签名，……
]

真的不能吗？

看来，“部分签名”指的是下面两件事之一：

- 我们希望给函数的类型加一个额外的约束，但不想显式地写出函数的类型，也不想列举全部约束；
- 我们希望指明函数的类型，也许还有部分约束，而让类型检查器去推断其余的约束。

在 Haskell98 中，这两件事都很容易做到。

```haskell
module PartialSig where
import Data.Array             -- 用于下面的例子
```

== 添加约束

先看第一种情形。假设有函数

```haskell
foo x = Just x
```

我们希望加上额外的约束 `(Ord x)`，但不写出函数的完整签名。我们只想加一个约束。

```haskell
addOrd:: (Ord x) => x -> a
addOrd = undefined

foo' x | False = addOrd x
foo' x = Just x
```

即使是不够聪明的编译器，也应当能从运行代码中消除 `foo'` 第一个子句的全部痕迹。所以，诀窍就是定义像 `addOrd` 这样的函数（或者类似恒等函数的函数），给它写上带有所需约束的显式签名，再在 `foo` 的体中某处“提到”这个函数。或者像上面的例子那样，在前面添加一个形如

```haskell
foo arg ... | False = addOrd arg ...
```

的子句。这样，函数 `foo` 的体就完全不必改动。

== 省略约束

再看第二种情形。假设我们写了函数

```haskell
bar a i = a ! i
```

希望给它写上类型签名

```haskell
bar:: Array i e -> i -> e
```

但这行不通，必须指明所有的约束：

```
Could not deduce (Ix i) from the context ()
  arising from use of `!' at /tmp/d.lhs:207
Probable fix:
    Add (Ix i) to the type signature(s) for `bar'
In the definition of `bar': bar a i = a ! i
```

可是，如果我们希望指明类型而不写约束（让编译器去推断约束），又该怎么办？同样的技巧仍然适用：

```haskell
barSig:: Array i e -> i -> e
barSig = undefined

bar' a i | False = barSig a i
bar' a i = a ! i
```

顺便说一句，`barSig` 起的作用，有点像 Java 的接口。`barSig` 是地道的函数，可以导出和导入。要确保另一个函数 `baz` 满足 `barSig` 接口（约束也许不同），只需写

```haskell
baz arg1 ... | False = barSig arg1 ...
```

也可以给 `barSig` 附上一些约束。`bar'` 和 `baz` 的其余约束，类型检查器会推断出来。
