#import "../common.typ": *

= 自动翻译成无点风格 <oleg-pointless-translation>

#note[原文：#link("https://okmij.org/ftp/Haskell/pointless-translation.lhs")[Automatic pointless translation]，2005 年 2 月 14 日发布在 Haskell-Cafe 邮件列表上。标题一语双关：pointless 既指“无点的”，又指“毫无意义的”。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#de-typechecker")[Reversing Haskell typechecker: converting from undefined to defined]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

本文是文学式的 Haskell98 代码，把真线性组合子翻译成无点风格。也就是说，我们要转换形如 `\x1 ... xn -> term` 的（闭）项（其实并不严格要求是闭项），其中每个变量 `xi` 在 `term` 中至多出现一次。这项技术很容易推广到非线性的项。另一种可能的推广，是从函数的#emph[签名]自动推导出无点代码。对于完全多态的、只涉及应用和元组的函数，其实并不需要函数体。

```haskell
module PF where
```

我们的项具有下面的简单结构

```haskell
data Term = Var String
          | CId -- 恒等
          | CC  -- 复合
          | CK  -- const
          | CF  -- flip
          | A Term Term
          deriving (Eq, Show)
```

再加上一点项重写的例行公事

```haskell
occurs v v' | v == v' = True
occurs v (A t1 t2) = occurs v t1 || occurs v t2
occurs _ _ = False

ground (Var _) = False
ground (A t1 t2) = ground t1 && ground t2
ground _ = True
```

== 正规化

我们引入项的正规化。正规化的项具有如下结构

```haskell
data NT = Ground | A NT Var | A NT Ground
```

也就是说，项的树对变量来说是线性的。正规化之后，我们的（闭）源项

```haskell
\x1 ... xn -> term
```

就变成

```haskell
\x1 ... xn -> term' y1 ... ym
```

其中每个 `yi` 要么是变量，要么是 ground 项，而 `term'` 是 ground 项。而且，如果从 `y1 ... ym` 中去掉 ground 项，它就成了 `x1 ... xn` 的某个子集的排列。

正规化很容易用树的旋转来完成

```haskell
norm t | ground t = t
norm (A t1 v@(Var _)) = A (norm t1) v
norm (A t1 t2) | ground t2 = A (norm t1) t2
norm (A t1 (A t2 t3)) = norm (A (A (A CC t1) t2) t3)
norm v@(Var _) = A CId v
norm c = c
```

可以看到，守卫用得很多。

几个测试

```haskell
test1 = norm (A (Var "f") (A (A (Var "g") (Var "a")) (Var "b")))

-- \f g h x y -> f (g x) (h y)
test2 = norm (A (A (Var "f") (A (Var "g") (Var "x")))
                (A (Var "h") (Var "y")))

test32 = norm (A CF (A (A (A (A CId CC) CC) (Var "f")) (Var "g")))
test34 = norm (A (A CC (A CC CF)) (A (A CId CC) CC))
test35 = norm (A (A CC (A (Var "g") CF)) (A (A CId CC) CC))
```

== 消去变量

下一步是消去变量。所用的手段是 η 归约和引入 `const`，并用 `flip` 把变量移到合适的位置。函数 `elim` 接受所要消去的自由变量的列表（次序相反）和项，返回无点的项。

```haskell
elim [] t = t
      -- η 归约，假定是线性的
elim (h:r) (A t v) | h == v   = elim r t
      -- 若有 \a b -> t a b，则变为
      --    \a b x -> const (t a b) x
elim (h:r) t | not (occurs h t) = elim r (norm (A CK t))
elim v@(h:r) t = elim v (norm (doflip h t))
  where
  doflip v (A (A t v1) v2) | v == v1 = (A (A (A CF t) v2) v1)
  doflip v (A t v2) = A (doflip v t) v2
  doflip v t = error $ (show v) ++ "\n" ++ (show t)
```

这就完了。只剩下好看地打印出项：

```haskell
print_nice (Var v) = show v
print_nice (A (A CC x) y) = "(" ++ (print_nice x) ++ " . "
                              ++ (print_nice y) ++ ")"
print_nice (A CC x) = "(" ++ (print_nice x) ++ " .)"
print_nice (A x y) = "(" ++ print_nice x ++ ") (" ++
                          print_nice y ++ ")"
print_nice CC = "(.)"
print_nice CK = "const"
print_nice CId = "id"
print_nice CF = "flip"

report' vars term = elim (reverse $ (map Var) vars) (norm term)
report vars = print_nice . report' vars
```

== 测试

最前面的两个测试很平凡。先是 `\f x y -> f x y`

```haskell
test11 = report ["f","x","y"] (A (A (Var "f") (Var "x")) (Var "y"))
```

```
*PF> test11
"id"
```

然后是 `\f x y -> f y x`

```haskell
test12 = report ["f","x","y"] (A (A (Var "f") (Var "y")) (Var "x"))
```

```
*PF> test12
"(flip . id)"
```

下一个也很简单：`\f x y -> f x`

```haskell
test13 = report ["f","x","y"] (A (Var "f") (Var "x"))
```

```
*PF> test13
"((const .) . id)"
```

现在试试 `\f g a b -> f (g a b)`

```haskell
test14 = report ["f","g","a","b"]
              (A (Var "f") (A (A (Var "g") (Var "a")) (Var "b")))
```

```
*PF> test14
"((.) . (.))"
```

以及 `\f g h x y -> f (g x) (h y)`

```haskell
test15 = report ["f","g","h","x","y"]
        (A (A (Var "f") (A (Var "g") (Var "x"))) (A (Var "h") (Var "y")))
```

```
*PF> test15
"((flip .) . ((.) . ((.) .)))"
```

有人报告的推导结果是

```haskell
((flip . ((.) .)) .) . (.)
```

这两个项等价。可以看看它们的类型，两者完全相同；也可以把这两个项应用于合适的参数，例如

```haskell
((flip .) . ((.) . ((.) .))) (,) ((,) 1) ((,) 2) 3 4
```

这个讨论分支，是从 `\f g a b -> f (g a b)` 开始的，即二到一的复合，又名“三重 `(.)`”。能不能推广？当然能：

`\f g a b c -> f (g a b c)`

```haskell
test16 = report ["f","g","a","b","c"]
              (A (Var "f")
                 (A (A (A (Var "g") (Var "a")) (Var "b")) (Var "c")))
```

```
*PF> test16
"(((.) . (.)) . (.))"
```

`\f g a b c d -> f (g a b c d)`

```haskell
test17 = report ["f","g","a","b","c","d"]
              (A (Var "f")
                 (A (A (A (A (Var "g") (Var "a")) (Var "b")) (Var "c"))
                    (Var "d")))
```

```
*PF> test17
"((((.) . (.)) . (.)) . (.))"

*PF> ((((.) . (.)) . (.)) . (.)) ((,) 1) (,,,) 10 11 12 13
(1,(10,11,12,13))
```

`\f g h a b c d -> f (g a b) (h c d)`

```haskell
test18 = report ["f","g","h","a","b","c","d"]
              (A (A (Var "f")
                    (A (A (Var "g") (Var "a")) (Var "b")))
                 (A (A (Var "h") (Var "c")) (Var "d")))
```

```
*PF> test18
"((flip .) . (((flip .) .) . (((.) . (.)) . (((.) . (.)) .))))"
```

它真的开始像 Unlambda 了……
