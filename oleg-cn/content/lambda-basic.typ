#import "../common.typ": *

= 基本的 lambda 演算算术 <oleg-lambda-basic>

#note[原文：#link("https://okmij.org/ftp/Haskell/LC_basic.lhs")[Basic Lambda Arithmetics]，1.1 版，2002 年 4 月 28 日。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#basic")[Basic lambda calculus terms]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

== 预备

本文采用嵌入 Haskell 的 lambda 演算器（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》）的记法：`x ^ t` 表示抽象，`x # y` 表示应用。#footnote[译注　这句说明是译者所加，原文是只有简短注释的文学式 Haskell 代码。]

```haskell
module LC_basic where

import Lambda_calc
import Prelude hiding ((^),and,or,not,succ)
```

== 基本组合子

```haskell
combY = f ^ (x ^ f # (x # x)) # (x ^ f # (x # x))
combI = x ^ x
```

== 布尔值

```haskell
true  = x ^ y ^ x
false = x ^ y ^ y

and = p ^ q ^ p # q # false
or  = p ^ q ^ p # true # q
not = p ^ p # false # true
xor = p ^ q ^ p # (q # false # true) # q
equ = p ^ q ^ not # (xor # p # q)
-- 另一种推导： equ = p ^ q ^ p # q # (q # false # true)
```

例子：

```haskell
LC_basic> equ
LC_basic> eval $ equ # true # false
LC_basic> eval $ equ # false # false

LC_basic> eval $ and # false # q -- 总是 false，不管 q 是什么
LC_basic> eval $ and # true # q  -- 得到 q，对任一个 q 都如此！
```

换句话说，`(and # p # q)` 归约得到 `true`，当且仅当 `p` 和 `q` 都为 `true`；否则，归约最终得到 `false`，正应如此。很容易验证，其他布尔函数的定义也符合它们通常的含义。

顺便应当指出，

```haskell
LC_basic> eval $ true  # a # b  --==> a
LC_basic> eval $ false # a # b --==> b
```

也就是说，函数 `true` 和 `false` 的行为就像 `if` 选择子。下面是真正的 `if` 选择子，它接受一个谓词，并据此选择分支。

== 真正的 if 选择子

```haskell
lif = p ^ x ^ y ^ p # x # y

LC_basic> eval $ lif # true # a # b -- ==> a
LC_basic> eval $ lif # false # a # b -- ==> b ：对所有的 b 都如此！
```

== 有序对

```haskell
cons = x ^ y ^ p ^ p # x # y
car  = p ^ p # true
cdr  = p ^ p # false
```

上面的定义满足序对的公理：

```haskell
LC_basic> eval $ car # (cons # a # b) -- ==> a
LC_basic> eval $ cdr # (cons # a # b) -- ==> b
```

== 基本算术

=== 零及其后继

```haskell
c0 = f ^ x ^ x                -- Church 数 0
succ = c ^ f ^ x ^ f # (c # f # x)            -- 后继
```

注意，`c0` 就是 `false`，正如在 C 中一样。

```haskell
c1 = eval $ succ # c0   -- 预先求出其他的数
c2 = eval $ succ # c1
c3 = eval $ succ # c2
c4 = eval $ succ # c3
```

=== 加法和乘法

```haskell
add = a ^ b ^ f ^ x ^ a # f # (b # f # x)     -- 两数相加
mul = a ^ b ^ f ^ a # (b # f)                 -- 乘法
```

```haskell
LC_basic> eval $ add # c1 # c2
LC_basic> eval $ mul # c1 # a
LC_basic> eval $ mul # c1 -- 恒等函数
LC_basic> eval $ mul # c0  -- 常函数 0：一个代数结果！
LC_basic> eval $ mul # c3 # c4
```

=== 判零

数 `cn` 表示为一个函数（算子），它把任何函数恰好 n 次应用于参数。给定函数 `(and false)`，把它零次应用于参数 `true`，返回 `true`；而把它一次或多次应用于参数 `true`，则得到 `false`。这个想法确实管用：

```haskell
zerop = c ^ c # (and # false) # true

LC_basic> eval $ zerop # c0 -- (\x. (\y. x))
LC_basic> eval $ zerop # c1 -- (\x. (\y. y))
LC_basic> eval $ zerop # (mul # c0 # a) -- ==> true，不管 a 是什么：一个代数结果
LC_basic> eval $ zerop # (succ # a) -- ==> false
```

=== 乘幂

求 a 的 b 次幂，就是把 1 恰好 b 次乘以 a。换句话说，就是把算子 `mul a` 对 `c1` 应用 b 次。

```haskell
expt = a ^ b ^ b # (mul # a) # c1

LC_basic> eval $ expt # a # c0 --> (\f. (\x. f x))，总是 1
LC_basic> eval $ expt # a # c1 --> 总是 a，对任何 a
```

== 随手的笔记

```
;; c1 true x -> true x
;;      (X equal?* (c1 true x) (true x))
;; true \y.x -> \v\y.x
;;      (true (y ^ x))
;; cn (\y.x) u -> x  whereas c0 (\y.x) u -> u
;;      (c3 (y ^ x) u) ==> x   (c0 (y ^ x) u) ==> u
;; 特别是，
;; cn (\y.succ) u -> succ
;;      (c3 (y ^ succ) u) ==> succ
```
