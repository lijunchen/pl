#import "../common.typ": *

= 函数依赖与最一般类型：一例令人困惑的报错 <oleg-local-dep-problem>

#note[原文：#link("https://okmij.org/ftp/Haskell/local-dep-problem.txt")[Re: Fundeps: I feel dumb]，2006 年 4 月 13 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/typecast.html#local-fd")[Local functional dependency]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）。]

Creighton Hogg 贴出了这样一条错误消息：

```
No instance for (MatrixProduct a (Vec b) c)
  arising from use of `<*>' at <interactive>:1:3-5
Probable fix: add an instance declaration for (MatrixProduct a
(Vec b) c)
In the definition of `it': it = 10 <*> (vector 10 ([0 .. 9]))
```

我们来看实例声明：

```haskell
class MatrixProduct a b c | a b -> c where
  (<*>) :: a -> b -> c
instance (Num a) => MatrixProduct a (Vec a) (Vec a) where
```

它规定的是：一个数值类型为 `a` 的向量，乘以一个#emph[同一]类型的值，结果会怎样。再看错误消息中的

```haskell
(MatrixProduct a (Vec b) c)
```

也就是说，编译表达式

```haskell
10 <*> (vector 10 ([0 .. 9]))
```

时，类型检查器寻找的是 `(MatrixProduct a (Vec b) c)`，其中标量和向量的数值类型不同。没有实例能涵盖这种一般情形，所以报错。务必记住，类型检查器先推断出表达式的最一般类型，然后才去求解约束。在上面这个表达式里，有常量 10、10、0 和 9，每个常量的类型都是 `Num a => a`。在 `0 .. 9` 中，0 和 9 必须类型相同，因为 `[n .. m]` 是 `enumFromTo n m` 的缩写，#footnote[译注　原文此处与下面的类型中均写作 `enumFromThen`，应为 `enumFromTo`。]而根据后者的类型

```haskell
enumFromTo :: a -> a -> [a]
```

两个参数必须类型相同。

但是，没有任何东西说明第一个 10 的数值类型必须与 9 的相同。所以最一般的类型指派是：10 的类型为 `Num a => a`，9 的类型为 `Num b => b`。

解决办法：要么选定一个具体的（非多态的）类型，

```haskell
test1 = (10::Int) <*> (vector 10 [0..9::Int])
```

要么告诉类型检查器，这些常量必须类型相同：

```haskell
test2 = let n = 10 in n <*> (vector 10 [0..(9 `asTypeOf` n)])
```
