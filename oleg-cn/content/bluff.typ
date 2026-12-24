#import "../common.typ": *

= Bluff 组合子的一个解法 <oleg-bluff>

#note[原文：#link("https://okmij.org/ftp/Haskell/bluff.lhs")[The Bluff combinator]，2002 年 10 月。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#bluff")[Bluff combinator]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

本文在纯的无类型 lambda 演算中给出 Bluff（虚张声势）组合子问题的一个解法。问题是 Mayer Goldberg 提出的，大约已有十年历史：

设 `c_i` 表示数 i 的 Church 数。请设计两个项 `beq` 和 `bluff`，使下列归约成立：

```
beq c_i c_j     ==> \x\y.x （即布尔值 true），
                    当且仅当 i == j
                ==> \x\y.y （即布尔值 false），在其他情形下

beq bluff c_i   ==> \x\y.x （即布尔值 true），对所有的 i
beq c_i bluff   ==> \x\y.x （即布尔值 true），对所有的 i
beq bluff bluff ==> \x\y.y （即布尔值 false）
```

下面用 `true` 表示组合子 `\x\y.x`，用 `false` 表示组合子 `\x\y.y`。

看来，问题的要害在于把#emph[任一个] Church 数与某个别的项区分开来。我们求助于下面这个等价式，它对所有的 Church 数都成立：

```
c_i (\x.false) false <==> false 对所有的 i
```

因此，要区分 Church 数与 bluff 组合子，就需要把 `bluff` 设计成满足

```
bluff (\x.false) false ==> true
```

最简单的这种项是

```
bluff ::= \f\x.true
```

这个项看上去的确是在虚张声势：不管把它应用于什么，它都说 `true`。

来看看它怎样工作。我们使用用 Haskell 写成的 lambda 演算器：

#link("https://okmij.org/ftp/Haskell/Lambda_calc.lhs")（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》）

假定已把上面的文件下载到当前目录，文件名为 `Lambda_calc.lhs`。我们还需要基本 lambda 演算项的定义：

#link("https://okmij.org/ftp/Haskell/LC_basic.lhs")（已收入本文集的《基本的 lambda 演算算术》）

此外，还需要定义两个 Church 数的对称差的文件：

#link("https://okmij.org/ftp/Haskell/LC_Pnum.lhs")（已收入本文集的《P 数、对称差与列表折叠》）

比较两个 Church 数是否相等的项，需要用到这个对称差。对称差函数和相等谓词的运行时间，对所涉及的最大的数的大小来说是#emph[线性的]。这种线性性质，是内部使用 P 数的结果。P 数的判零、后继和#emph[前驱]操作都只需要常数时间（假定采用正规求值次序）。

本文是文学式的 Haskell 脚本，把它装入 Hugs 就能执行（同样，前提是当前目录中有文件 `Lambda_calc.lhs`、`LC_basic.lhs` 和 `LC_Pnum.lhs`）。

首先，装入演算器和常用 lambda 项（如 `true`、`false`、`lif` 和 `cons`）的定义，以及 Church 数的定义（常量 `c0`、`c1`、`c2` 和 `c3`，以及项 `succ`）。

```haskell
import Prelude hiding ((^),succ,not,or,and)
import Lambda_calc
import LC_basic
import LC_Pnum(diffs)  -- 导入对称差项
```

注意，`x ^ t` 表示 `(\x . t)`，`x # y` 表示把 `x` 应用于 `y`。前面说过，`true` 代表 `\x\y.x`，`false` 代表 `\x\y.y`。请演算器（其实是 Hugs）显示这些项，就能看到这一点：

```
Main> print true
(\x. (\y. x))
Main> print false
(\x. (\y. y))
Main> print lif  -- lambda 演算中的 if
(\p. (\x. (\y. p x y)))
```

先定义几个名字便于记忆的变量：

```haskell
[ci,cj] =
   map make_var ["ci","cj"]
```

两个 Church 数的对称差定义在模块 `LC_Pnum` 中。可以用差组合子推导出两个 Church 数的相等谓词：

```haskell
ceq = ci ^ cj ^ zerop # (diffs # ci # cj)
```

测试一下相等谓词：

```
Main> eval $ ceq # c0 # c0
(\x. (\y. x))  -- 即 true
Main> eval $ ceq # c0 # c1
(\x. (\y. y))  -- 即 false
Main> eval $ ceq # c1 # c0
(\x. (\y. y))  -- 仍是 false
Main> eval $ ceq # c2 # c2
(\x. (\y. x))  -- 即 true
```

现在可以定义 bluff 组合子：

```haskell
bluff = f ^ x ^ true
```

以及 `beq` 组合子：

```haskell
beq = a ^ b ^
       lif # (bluffp # a)
          -- a 是 bluff 组合子
        # (not # (bluffp # b)) -- b 是 bluff 则为 false，否则为 true
         -- a 没有虚张声势：它真是 Church 数
        # (lif # (bluffp # b)
           # true                -- b 是 bluff，而 a 不是
           # (ceq # a # b)       -- a 和 b 都是 Church 数
       )
 where
   bluffp = c ^ (c # (x ^ false) # false)
```

为了让读者确信，上面的确是纯 lambda 演算中的项，我们把它打印出来：

```
        Main> putStr $ show_term beq 100

(\a. (\b. (\p. (\x. (\y. p x y))) ((\c. c (\x. (\x. (\y. y)))
(\x. (\y. y))) a) ((\p. p (\x. (\y. y)) (\x. (\y. x))) ((\c. c
(\x. (\x. (\y. y))) (\x. (\y. y))) b)) ((\p. (\x. (\y. p x y)))
((\c. c (\x. (\x. (\y. y))) (\x. (\y. y))) b) (\x.  (\y. x))
((\ci. (\cj. (\c. c ((\p. (\q. p q (\x. (\y. y)))) (\x. (\y. y))) (\x.
(\y. x))) ((\ck. (\cl. (\arg. (\pn. pn (\pn. (\seed. (\c. (\f. (\x. f
(c f x)))) seed)) (\f. (\x. x))) ((\p. p (\x. (\y. y))) arg)) (ck
(\arg. (\ud_flag. (\pn.  (\p. (\x. (\y. p x y))) ud_flag
((\x. (\y. (\p. p x y))) (\x. (\y. x)) ((\pn. (\f. (\x. f pn (pn f
x)))) pn)) (pn (\prev. (\_. (\x. (\y. (\p. p x y))) ud_flag prev))
((\x. (\y. (\p. p x y))) (\x. (\y. x)) ((\pn. (\f. (\x. f pn (pn f
x)))) (\f. (\x. x))))))) ((\p. p (\x. (\y. x))) arg) ((\p. p
(\x. (\y. y))) arg)) ((\x. (\y. (\p. p x y))) (\x. (\y. y)) ((\cn. cn
(\pn. (\f. (\x. f pn (pn f x)))) (\f. (\x. x))) cl))))) ci cj))) a
b))))
```

`show_term` 的参数 100，是所打印的项的最大深度。

现在可以测试，组合子 `beq` 和 `bluff` 确实解决了问题：

```
Main> eval $ beq # c0 # c0
(\x. (\y. x)) -- 即 true
Main> eval $ beq # c0 # c1
(\x. (\y. y)) -- 即 false
Main> eval $ beq # c1 # c1
(\x. (\y. x)) -- 即 true
Main> eval $ beq # c1 # bluff
(\x. (\y. x)) -- 即 true
Main> eval $ beq # c0 # bluff
(\x. (\y. x)) -- 即 true
Main> eval $ beq # bluff # c1
(\x. (\y. x)) -- 即 true
Main> eval $ beq # bluff # bluff
(\x. (\y. y)) -- 即 false
```
