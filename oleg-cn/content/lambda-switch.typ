#import "../common.typ": *

= lambda 演算中的 switch：用迭代代替递归 <oleg-lambda-switch>

#note[原文：#link("https://okmij.org/ftp/Haskell/LC_switch.lhs")[Re: Lambda Calculus Question]，2003 年 3 月 25 日发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#switch")[\`switch' in lambda calculus]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

所问的看来是具有下列性质的项 `switch n`：

```
switch 0 -> id
switch n test1 stmt1 test2 stmt2 ... test_n stmt_n default
  -> stmt_i 其中 i 是使 test_i -> true 的第一个
  -> default 其他情形
```

这里 `n` 是 Church 数，`test_i` 是 Church 布尔值，`stmt_i` 和 `default` 是任意的项。

此外，还要求使用迭代，而不使用不受限制的递归。

先考虑一个相关的项 `switch'`，它满足

```
switch' 0 -> id
switch' n default test1 stmt1 test2 stmt2 ... test_n stmt_n  -> stmt_i
```

可以把规格说明的最后一行改写成

```haskell
switch' n = \default test stmt ->
            if test then (switch' (n-1) stmt) else (switch' (n-1) default)
```

或者

```haskell
switch' n = \default test stmt ->
            (switch' (n-1)) (if test then stmt else default)
```

现在可以用确定次数的迭代来代替递归：

```haskell
do_times n f seed = iterate f seed !! n

switch' n = do_times n f id
  where
       f seed = \def test stmt -> seed $ if test then stmt else def
```

不过，这段代码有个小缺陷：它归约为使 `test_i` 为真的#emph[最后]一个 i 所对应的 `stmt_i`。把 `switch'` 变换成所要的 `switch` 时，缺陷就消失了：

```haskell
switch n = do_times n f id id
  where
     f seed = \def test stmt -> seed $ if test then (const (def stmt)) else def
```

注意多出来的那个 `id`，它充当最初的 `def`。如果 `test_i` 失败，这个 `def` 就继续往下传播（到最后，应用于 `default`）。第一个成功的 `test_i` 用函数 `const stmt_i` 替换 `def`，这个函数从此一路传播到末尾。在那里，`const stmt_i` 应用于 `default`，就得到所要的结果 `stmt_i`。

这段类似 Haskell 的代码可以用 lambda 演算来改写，只要记住 `do_times` 其实就是 Church 数。我们采用嵌入 Haskell 的 lambda 演算器（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》）的记法。改写直截了当。应当强调，代码既没有用到 Y 组合子，也没有对数 `n` 作任何算术运算。

```haskell
module LC_switch where

import Lambda_calc
import LC_basic
import Prelude hiding ((^),and,or,not,succ,abs)
import qualified Prelude (and)

combK = x^y^ x

switch cn =  cn # f # combI # combI
  where
       f = seed^ def^ test^ stmt^ seed #
           (lif # test # (combK # (def#stmt)) # def)
```
