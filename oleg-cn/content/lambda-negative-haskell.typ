#import "../common.typ": *

= 整数的四则运算：用 Haskell 演算器推导负数、减法与除法 <oleg-lambda-negative-haskell>

#note[原文：#link("https://okmij.org/ftp/Haskell/LC_neg.lhs")[Subtraction, division, and negative numbers in lambda-calculus]，2.0 版，2003 年 1 月 1 日。本文与《lambda 演算中的负数、减法、除法与对数》第一部分题材相同，但采用 Haskell 演算器，并附有验证测试。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#neg")[Negative numbers, subtraction and division in lambda calculus]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

本文引入 lambda 演算中负#emph[整数]和正#emph[整数]的一种表示。我们定义整数上的全部四则运算，以及两个整数的大小比较；还说明定义 Church 数前驱的两种方法。有意思的是，这些算术运算都不涉及 Y 组合子，就连除法也不需要 Y。

整数及其上的运算，都表示为纯的无类型 lambda 演算中的项。仅有的构造块是标识符、抽象和应用，不用常量，也不用 δ 规则。归约只遵循大家熟悉的 β 代换和 η 规则。

本文是文学式的 Haskell 代码。首先应当声明模块，并导入求值器（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》），以及布尔值、基本组合子、Church 数、加法、乘法和乘幂的定义（已收入本文集的《基本的 lambda 演算算术》）。

```haskell
module LC_neg where

import Lambda_calc
import LC_basic
import Prelude hiding ((^),and,or,not,succ,abs)
import qualified Prelude (and)
```

== 前驱函数

Church 数 `cn` 是迭代子，自然数由应用函数的次数来表示。因此，后继轻而易举：它在 `cn` 的结果上再作一次应用。按照这种思路，前驱的定义就很难了：给定 `cn`，需要#emph[撤销]一次函数应用。

要定义正数的前驱

```
predp cn+1 ==> cn
```

一种特设的办法是把 `predp cn` 表示为 `cn f v`，其中选取 `f` 和 `v`，使 `(f z)` 的作用相当于

```
if z == v then c0 else (succ z)
```

我们知道，`z` 要么是某个数 `cn`，要么是特殊值 `v`。所有 Church 数都有一个性质：`(cn combI)` 就是 `combI`，也就是说，恒等组合子是每个数的不动点。因此，`((cn combI) (succ cn))` 归约为 `(succ cn)`。我们只需选取值 `v`，使 `((v I) (succ v))` 得出 `c0`。

```haskell
predp = eval $
  c ^ c
       # (z ^ (z # combI # (succ # z)))       -- 函数 f(z)
       # (a ^ x ^ c0)                         -- 值 v

LC_neg> eval $ predp # c1 ;--> c0
LC_neg> eval $ predp # c3 ;--> c2

test_predp
  = Prelude.and [ expectd (eval$ predp # c1) c0
                , expectd (eval$ predp # c3) c2
                ]
```

也可以用上述办法的一种更显式的变体来定义前驱。回想一下，`predp cn f x` 就是把 `f` 对 `x` 应用 n-1 次；而 `cn g u` 把 `g` 对 `u` 应用 n 次。如果函数 `g` 能区分第一次应用与其他各次，就的确能把 `f` 对 `x` 应用 n-1 次。为此，选取序对作为值 `u`，它的第一个元素是标志。标志最初设为 `true`；应用 `(g u)` 返回标志设为 `false` 的序对。凭借这个标志，函数 `g` 就能知道自己先前是否已经应用于 `u`。

```haskell
pred1p = m^ f^ x^
  cdr # (m # (u^ lif # (car#u)
               # (cons#false#x)
               # (cons#false#(f#(cdr#u))) )
           # (cons#true#false))
```

在上面 `pred1p` 的定义中，值 `u` 更恰当地说应当设为 `(cons true term-M)`，而不是 `(cons true false)`。把 `pred1p` 应用于任何非零的 Church 数，结果都与 `term-M` 的选取无关。只有把 `pred1p` 应用于 `c0` 时，`term-M` 的含义才显露出来：

```haskell
(pred1p # c0) ;==> f^ x^ term-M
```

因此，`term-M` 必须是 `(-1 f x)`！

== 比较两个 Church 数 a 和 b

要看数 `a` 是否大于数 `b`，就把到零为止的前驱对 `a` 应用 b 次。如果结果不为零，`a` 的确大于 `b`。更快、更省内存的算法，是让数 `a` 构建一个列表，再让数 `b` 逐个单元地拆掉它。如果还有剩余，`a` 就大于 `b`。

数 `a` 构建的列表是

```
(cons true (cons true .... (cons false false)))
```

其中 `true` 项的个数等于 a。

```haskell
greaterp = eval $
  a ^ b ^
     -- 检查列表是否还有剩余：
     -- 当前单元是不是 nil
    (car
     # (b
       -- 拆列表，一碰到 nil 就停止
       # (z ^ lif # (car # z) # (cdr # z) # z)
       -- 构建列表
       # (a
         # (z ^ (cons # true # z))
         # (cons # false # false)) -- 初始单元，即 nil
     ))

LC_neg> eval $ greaterp # c1 # c0 --> true
LC_neg> eval $ greaterp # c0 # c0 --> false
LC_neg> eval $ greaterp # c2 # c3 --> false
LC_neg> eval $ greaterp # c3 # c1 --> true

test_greaterp
  = Prelude.and [ expectd (eval$ greaterp # c1 # c0) true
                , expectd (eval$ greaterp # c0 # c0) false
                , expectd (eval$ greaterp # c2 # c3) false
                , expectd (eval$ greaterp # c3 # c1) true
                ]
```

== 负数与 -1

=== 负整数引入

注意，下面的运算都不使用不动点组合子。

整数定义为在自然数（即 Church 数 `c_n`）之上对符号位的抽象。

非负整数 `i_n` 定义为

```haskell
sign_bit ^ c_n
```

负整数 `i_minus_n` 定义为

```haskell
sign_bit ^ f ^ x ^ sign_bit # (c_n # f # x)
```

非负整数不理会符号项，负整数则把符号项应用于数的结果。

```haskell
sign = make_var "sign_bit"
i = make_var "i"
i0  = eval$ sign ^ c0         -- 整数零
i1  = eval$ sign ^ c1         -- 整数 +1
im1 = eval$ sign ^ f ^ x ^ sign # (f # x) -- 整数 -1
```

=== 函数 c_to_i

```haskell
-- c_to_i: N->Z
-- 把自然数转换成整数
c_to_i = eval$ c ^ (sign ^ c)
```

=== 函数 abs

函数 `abs:: Z -> N` 返回整数的绝对值，结果是自然数（Church 数）。`abs` 的定义办法，是把整数应用于恒等组合子。组合子 `combI` 成为符号“位”。这时，整数的体是 `(sign ^ cn)` 的形式还是单单 `cn`，就没有差别了：

```haskell
abs = eval$ i ^ i # combI

-- 验证测试
test_abs
  = Prelude.and [ expectd (eval$ abs # i0)  c0
                , expectd (eval$ abs # i1)  c1
                , expectd (eval$ abs # im1) c1
                ]
```

== 判断整数的正负

=== sign_case

函数 `sign_case:: Z -> on-positive -> on-zero -> on-negative -> term` 应用于一个整数和三个项。根据整数的符号，这个应用归约为三个项之一。

要实现按符号分支，就把整数应用于三个适当选取的项。

```haskell
sign_case = i ^ on_positive ^ on_zero ^ on_negative ^
   i # (d ^ on_negative) # (d ^ on_positive) # on_zero
 where [d,on_positive,on_zero,on_negative] =
        map make_var ["dummy","on_positive","on_zero","on_negative"]
```

=== negativep、c_negate 和 i_negate

现在很容易定义判断是否为负的谓词，以及取反的函数：

```haskell
-- negativep:: Z -> Bool
negativep = eval$ i ^ sign_case # i # false # false # true

-- 验证测试
test_negativep
   = Prelude.and [ expectd (eval$ negativep # i0)  false
                 , expectd (eval$ negativep # i1)  false
                 , expectd (eval$ negativep # im1) true
                 ]

-- c_negate:: N -> Z
-- 把非零的 Church 数变成负整数
c_negate = eval$ c^ sign^ f^ x^ sign # (c # f # x)

-- i_negate:: Z -> Z
-- 对整数取反
-- 正规序固有的惰性语义在这里真帮了大忙
i_negate = eval$ i^ sign_case #i # (c_negate#(abs#i)) # i0 # (c_to_i#(abs#i))
```

== 整数的后继

整数 `a` 的后继：

```haskell
i_succ = eval$ a^
     sign_case # a
     -- 如果数 a 为正
     # (c_to_i#(succ#(abs#a)))
     -- 如果数 a 为零
     # i1
     -- 如果数 a 为负
     # (i_negate # (c_to_i # (predp#(abs#a))))


-- 验证测试
test_isucc
  = Prelude.and [ expectd (eval$ i_succ # i0)  i1
                , expectd (eval$ i_succ # i1)  (sign^f^x^f#(f#x))
                , expectd (eval$ i_succ # i1)  (sign^c2)
                , expectd (eval$ i_succ # im1) i0
                , expectd (eval$ i_succ # (c_negate#c2)) im1
                ]
```

== 整数加法

整数 `a` 与 `b` 相加：

```haskell
i_add = eval$ a^ b^
  sign_case # a
    -- a > 0
    # (sign_case # b
        -- b > 0
        # (c_to_i # (add # (abs#a) # (abs#b)))
        -- b = 0
        # a
        -- b < 0：把 b 加一，共 a 次
        # ((abs#a) # i_succ # b)
      )
    -- a = 0
    # b
    -- a < 0
    # (sign_case # b
        -- b > 0：把 a 加一，共 b 次
        # ((abs#b) # i_succ # a)
        -- b = 0
        # a
        -- b < 0
        # (c_negate # (add # (abs#a) # (abs#b)))
      )


-- 验证测试
test_iadd
  = Prelude.and [ expectd (eval$ i_add # i0 # i0)   i0
                , expectd (eval$ i_add # i0 # i1)   i1
                , expectd (eval$ i_add # i1 # i0)   i1
                , expectd (eval$ i_add # i1 # im1)  i0
                , expectd (eval$ i_add # (c_negate#c2) # im1)
                                             (sign^f^x^sign#(f#(f#(f#x))))
                , expectd (eval$ i_add # (c_negate#c2) # i1) im1
                , expectd (eval$ i_add # (c_to_i#c2) # im1) i1
                , expectd (eval$ i_add # (c_to_i#c2) # i1) (sign^c3)
                ]
```

== 整数减法

$a - b = a + (- b)$ #footnote[译注　原文误作“a + b = a + (- b)”。]

```haskell
i_sub = eval$ a^ b^ (i_add # a # (i_negate # b))

-- 验证测试
test_isub
  = Prelude.and [ expectd (eval$ i_sub # i1 # i1)     i0
                , expectd (eval$ i_sub # i0 # i0)     i0
                , expectd (eval$ i_sub # im1 # im1)   i0
                , expectd (eval$ i_sub # (c_to_i#c2) # i1) i1
                , expectd (eval$ i_sub # i1 # (c_to_i#c2)) im1
                , expectd (eval$ i_sub # im1 # i0)  im1
                , expectd (eval$ i_sub # i0 # im1)  i1
                , expectd (eval$ i_sub # i1 # i0)   i1
                , expectd (eval$ i_sub # i0 # i1)   im1
                , expectd (eval$ i_sub # (c_to_i#c2) # (c_to_i#c3)) im1
                , expectd (eval$ i_sub # (c_to_i#c3) # (c_to_i#c2)) i1
                , expectd (eval$ i_sub # (c_negate#c2) # i1)
                                             (sign^f^x^sign#(f#(f#(f#x))))
                , expectd (eval$ i_sub # i1 # (c_negate#c2)) (sign^c3)
                , expectd (eval$ i_sub # im1 # (c_negate#c2)) i1
                , expectd (eval$ i_sub # (c_negate#c2) # im1) im1
                ]
```

== 整数乘法

先把两个乘数的绝对值相乘，再调整符号。

```haskell
i_mul = eval$ a^ b^
  (  -- 调整符号的组合子
   x^ sign_case # a
     -- a > 0
     # (sign_case # b # (c_to_i#x) # i0 # (c_negate#x))
     -- a = 0
     # i0
     -- a < 0
     # (sign_case # b # (c_negate#x) # i0 # (c_to_i#x))
  )
  # (mul # (abs#a) # (abs#b))


-- 验证测试
test_imul
  = Prelude.and [ expectd (eval$ i_mul # i0 # i1)   i0
                , expectd (eval$ i_mul # i0 # im1)  i0
                , expectd (eval$ i_mul # i0 # i0)   i0
                , expectd (eval$ i_mul # im1# i0)   i0
                , expectd (eval$ i_mul # i1 # im1)  im1
                -- 2*3 => 6
                , expectd (eval$ i_mul # (c_to_i#c2) # (c_to_i#c3))
                                     (eval$ (c_to_i#(add#c2#(add#c2#c2))))
                , expectd (eval$ i_mul # (c_negate#c2) # i1)
                                     (eval$ (c_negate#c2))
                , expectd (eval$ i_mul # i1 # (c_negate#c2))
                                     (eval$ (c_negate#c2))
                , expectd (eval$ i_mul # (c_negate#c2) # im1)
                                     (eval$ (c_to_i#c2))
                ]
```

== 整数除法

除法稍微复杂一些。和乘法一样，先分析操作数的符号，确定结果的符号，然后把两个正数相除。后一算法是经典的：从被除数中不断减去除数，直到结果小于除数，并数出作了多少次减法。最后的计数就是商。用 Haskell 来写，就是

```haskell
mydiv dividend divisor = if dividend < divisor
        then 0
        else 1 + (mydiv (dividend - divisor) divisor)
```

类型的算术（已收入本文集的《类型算术》）所依据的就是这个算法。不过，算法依赖递归，而我们想避免递归。很容易看出，给定正的除数和被除数，所需的减法次数至多等于被除数。如果有一个标志，告诉我们减法已经作够了，就可以恰好作“被除数”次迭代。稍微形式化一点：

```haskell
mydiv dividend divisor =
      let div_iter (current, flag, accumulator) =
                   if flag || (current < divisor)
                   then (current, True, accumulator) -- 减够了
                   else (current-divisor, False, 1+accumulator) -- 继续
      in
      case  ntimes dividend div_iter (dividend,False,0) of
            (_,_,accum) -> accum
      where ntimes n =          -- Church 数 n
              case n of 0 -> (\f seed -> seed)
                        n -> (\f seed -> ntimes (n-1) f (f seed))
```

```haskell
i_div = eval$ a^ b^
  (  -- 调整符号的组合子
   x^ sign_case # a
     -- a > 0
     # (sign_case # b # (c_to_i#x) # true # (c_negate#x))
     -- a = 0
     # i0
     -- a < 0
     # (sign_case # b # (c_negate#x) # true # (c_to_i#x))
  ) #
  -- 现在用 y 除 x，x 和 y 是两个正整数
 ((x^ y^
    cdr # (cdr #
     (x                           -- 由被除数来驱动迭代
      # combI # (div_iter#y) # (cons3 # x # false # c0))))
  # (c_to_i # (abs#a)) # (c_to_i # (abs#b)))
   where
     -- 构造三元组
     cons3 = a^b^c^ (cons# a # (cons# b # c))
     -- (uncurry3 f) = \(a,b,c) -> f a b c
     uncurry3 = f^x^ (f # (car#x) # (car#(cdr#x)) # (cdr#(cdr#x)))
     div_iter = y^u^
      uncurry3 #
         (current^ flag^ accum^
            (lif # flag # u  -- 完成
              #((diff^                 -- 即 current - y
                 sign_case # diff
                  -- diff > 0
                  # (cons3# diff # false # (succ#accum))
                  -- diff = 0
                  # (cons3# diff # true  # (succ#accum))
                  -- diff < 0
                  # (cons3# diff # true  # accum))
              # (i_sub#current#y))))
        # u
     [u,current,flag,accum,diff]
           = map make_var ["u","current","flag","accum","diff"]
```

说老实话，它就是一个 lambda 项。要亲眼看看，就在 Hugs 或 GHCi 的提示符下输入 `show_term i_div 2000`。

注意，除以零没有定义，因此 `(i_div#x#i0)` 可以返回任何结果。我们选择返回 `true`。

```haskell
-- 验证测试
test_idiv
  = Prelude.and [ expectd (eval$ i_div # i1 # i1)   i1
                , expectd (eval$ i_div # i0 # (c_to_i#c2))  i0
                , expectd (eval$ i_div # (c_to_i#c2) # i1) (sign^c2)
                , expectd (eval$ i_div # (c_to_i#c2) # im1)
                                      (eval$ (c_negate#c2))
                -- 5 / 2 => 2
--                 , expectd (eval$ i_div # (c_to_i#(succ#(add#c2#c2)))
--                                         # (c_to_i#c2))  (sign^c2)
                -- 5 / 2 => 2
--                 , expectd (eval$ i_div # (c_to_i#(add#c2#c2))
--                                         # (c_to_i#c2))  (sign^c2)
                -- -3 /  2 => -1
--                 , expectd (eval$ i_div # (c_negate#c3) # (c_to_i#c2)) im1
                -- -3 / -2 => -1
--                 , expectd (eval$ i_div # (c_negate#c3) # (c_negate#c2)) i1
                -- 2 /3 => 0
                , expectd (eval$ i_div # (c_negate#c2) # (c_negate#c3)) i0
                ]
```

有些除法测试注释掉了，因为它们实在太费时间和内存。#footnote[译注　注释中的几处预期结果有误：第二个“5 / 2”的代码算的其实是 4 / 2；“-3 / -2 => -1”应为 1，代码中预期的正是 `i1`。]

== 运行所有的验证测试

```haskell
all_tests = Prelude.and
              [ test_predp, test_greaterp, test_abs
               ,test_negativep, test_isucc, test_iadd, test_isub
               ,test_imul, test_idiv
              ]
```
