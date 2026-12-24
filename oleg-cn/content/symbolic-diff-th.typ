#import "../common.typ": *

= （已编译）函数的符号微分：Jones 最优且有类型 <oleg-symbolic-diff-th>

#note[原文：#link("https://okmij.org/ftp/Haskell/differentiation/Diff.txt")[Jones-optimal, typed, symbolic differentiation of (compiled) functions]，2006 年 12 月 3 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/meta-programming/#diff-th")[Symbolic differentiation and optimization of compiled numeric functions]（已收入本文集的《分阶段、程序生成与元程序设计》）。]

一大类数值函数都可以作符号微分，而没有任何解释开销。要微分的函数，给出编译好的形式（在 `.hi` 文件中）就行，不需要源代码。产生的函数（需要的话也可以编译）是所给函数的精确的、经过代数化简的解析导数。办法是把代码具体化为它的“字典视图”，对有类型的代码表达式作内涵分析，并利用分阶段在 lambda 之下求值。本文改进了 2004 年 11 月发布在本列表上的那封邮件：不再引入自己的表达式数据类型，而是用 Template Haskell（TH）内建的那一个。有了 TH，就避免了解释代码表达式的开销，达到 Jones 最优。算出的导数可以一直编译成机器码，因此能全速运行，就像一开始就是手写的一样。

在此过程中，我们为 TH 代码表达式的一个子集设计了简单的类型系统（可惜，TH 是完全无类型的），以便及早发现无意的错误，并引入了几个组合子，用来对这种有类型的代码表达式作内涵分析。本文还说明，怎样把 `(+)` 这样的标识符具体化为可供匹配的 `TH.Name`，办法是把 TH 应用于它自身。实际上，这样就有了不止一个计算阶段。

从 TH 代码表达式到代码的转换是 TH 内建的常见操作，叫作拼接。拼接进来的代码成为宿主程序的一部分，可以随之一起编译。反方向的变换，即从已编译的代码到 TH 代码表达式，就少见得多了。一旦恢复出（已编译）函数的源代码视图，就可以用 TH 拼接把它变回已编译的代码。也可以化简代码，用插入 `let` 的办法消去公共子表达式，对代码作部分求值，或者像本文这样，对代码求微分，再作一些代数化简。

应当强调，我们接受一个类型为 `Floating a => a -> a` 的函数，返回另一个（求导得到的）同类型的函数。直截了当的办法，是把

```haskell
\x -> body
```

变换为

```haskell
\x -> derive body
```

缺点显而易见：每次应用导函数，都要对 `derive body` 求值。我们的办法不同，不太严格地说，我们计算的是

```haskell
let body' = derive body in \x -> body'
```

这种办法需要在 lambda 之下求值，而这正是分阶段的主要好处。还应指出另一点：符号微分的前提是，函数用 `data Exp = Var | Add Exp Exp ...` 之类的数据类型来表示。所以，符号微分的结果会是

```haskell
\x -> interpret (derive body)
```

其中 `interpret` 是类型为 `Exp -> Float` 的函数。用这种办法，每次调用函数都有解释 `Exp` 的开销。分阶段又一次消除了这种开销：真正操作的就是代码，其形式与编译器看到的相同。

举个简单的例子。给定函数

```haskell
test1f x = let y = x * x in y + 1
```

（它可以在单独编译的文件中），可以把它具体化为 TH 代码表达式并打印出来：

```haskell
test1c = new'diffVar >>= \ (v::Var Float) -> return $ (test1f (var'exp v),v)
test1r = test1c >>= \ (c,v) -> reflectDF v c
test1cp = showQC test1r
```

```haskell
*Diff> test1cp
\dx_0 -> GHC.Num.+ (GHC.Num.* dx_0 dx_0) 1
```

输出由 TH 的美观打印器产生，我猜 GHC 在错误消息中打印表达式用的也是同一个函数。不出所料，原函数中的 `let` 表达式被“内联”了；我们得到的是函数的“字典”视图。可以把得到的代码拼接回程序中，也可以对它作符号微分：

```haskell
test1d = test1c >>= \ (c,v) -> reflectDF v $ diffC v c
test1dp = showQC test1d
```

```haskell
*Diff> test1dp
\dx_0 -> GHC.Num.+ (GHC.Num.+ (GHC.Num.* 1 dx_0) (GHC.Num.* dx_0 1)) 0
```

这不太好看，所以我们作一点代数化简：

```haskell
test1ds = test1c >>= \ (c,v) -> reflectDF v $ simpleC v $ diffC v c
test1dsp = showQC test1ds
```

```haskell
*Diff> test1dsp
\dx_0 -> GHC.Num.+ dx_0 dx_0
```

这就好多了。可以把这段代码拼接到 Haskell 程序中，把结果当作普通的 Haskell 函数来应用：

```haskell
test1ds' = $(reflectQC test1ds) 2.0
```

完整的代码见原文所在的目录。其中的文件 `differentiation.lhs` 是 2004 年 11 月发布在 Haskell 邮件列表上的旧邮件，其余文件都是新的。很抱歉文件太多：TH 要求把代码分散到多个模块中。

文件 `TypedCode.hs` 引入类型 `Code a`，即有类型的 TH 代码表达式，其（虚）类型参数就是表达式的类型。该文件还定义了用来构造和分析这种有类型表达式的组合子。

主文件是 `Diff.hs`。它给出从代码到 TH 代码的具体化、微分规则和代数化简规则，全都通过对有类型的代码作内涵分析来实现。微分函数如下：

```haskell
diff_fn :: Floating b => (forall a. Floating a => a -> a) -> QCode (b -> b)
diff_fn f =
    do
    v <- new'diffVar
    let body = f (var'exp v)   -- 具体化的函数体
    reflectDF v . simpleC v . diffC v $ body -- 微分并化简
```

它与上面不太严格的概述非常吻合。

下面是一个复杂一些的例子：

```haskell
test2f x = foldl (\z c -> x*z + c) 0 [1,2,3]
test2n = test2f (4::Float)  -- 27.0
test2s = show_fn test2f
```

如果只是反射这个函数（以便打印它的代码 `test2s`），得到的是

```haskell
*Diff> test2s
\dx_0 -> GHC.Num.+ (GHC.Num.* dx_0 (GHC.Num.+
   (GHC.Num.* dx_0 (GHC.Num.+ (GHC.Num.* dx_0 0) 1)) 2)) 3
```

对它求微分，得到

```haskell
test2ds = showQC (diff_fn test2f)
```

```haskell
*Diff> test2ds
\dx_0 -> GHC.Num.+ (GHC.Num.+ dx_0 2) dx_0
```

还不错。同样，结果可以拼接进来，当作普通的 Haskell 函数使用。它显然没有解释开销。

```haskell
test2dn = $(reflectQC (diff_fn test2f)) (4::Float)
-- 10.0
```

文件 `Diff.hs` 中有更复杂的例子，如对下面的函数求微分：

```haskell
test5f x = sin (5*x + pi/2) + cos(1 / x)
```

该文件还演示了偏导数。

最后，举一条微分规则为例：

```haskell
diffC :: (Floating a, Floating b) => Var b -> Code a -> Code a
-- 对 x/y 求微分
diffC v c | Just (x,y) <- on'2opC op'div c =
                          ((diffC v x) * y - x * (diffC v y)) / (y*y)
...
```

对代码的内涵分析应当一目了然。下面是一条化简规则的例子：

```haskell
simpleCL :: Floating a => Var b -> Code a -> Maybe (Code a)
simpleCL v c | Just (x,y) <- on'2opC op'add c =
                             simple'recur op'add sadd v x y
  where
  sadd x y | Just 0 <- on'litRationalC x = Just y
  sadd x y | Just 0 <- on'litRationalC y = Just x
                       -- 常量折叠
  sadd x y | (Just x, Just y) <- (on'litRationalC x, on'litRationalC y)
                              = Just (fromRational $ x + y)
  sadd x y = Nothing
```

函数 `simpleCL` 反复应用于代码表达式，直到它报告没有作任何化简为止。
