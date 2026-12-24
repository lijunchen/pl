#import "../common.typ": *

= P 数、对称差与列表折叠 <oleg-p-numerals>

#note[原文：#link("https://okmij.org/ftp/Haskell/LC_Pnum.lhs")[Symmetric difference in LC, P-numerals, and fold]，2002 年 8 月 29 日发布在新闻组 comp.lang.functional 上，2005 年 12 月 31 日、2010 年 1 月 24 日和 2011 年 3 月 21 日三次增补。索引页条目见 #link("https://okmij.org/ftp/Computation/lambda-calc.html#p-numerals")[Numerals and lists in lambda calculus: P-numerals]（已收入本文集的《Lambda 演算与 lambda 演算器》）。]

本文在纯的无类型 lambda 演算中，推导出一个#emph[高效地]计算两个 Church 数的对称差的项。我们引入另一种数，即所谓 P 数，它更便于做算术；还说明 P 数与列表折叠之间的联系。原来，P 数最早是由 Michel Parigot 在 1988 年发现的。

- 动机
- P 数
  - P 数与列表
  - 用 Haskell 写成的 lambda 演算器中的 P 数
- 组合子 `diffs`：计算对称差
- P 数与列表折叠
- P 数的其他性质（增补，2005 年 12 月 31 日）
- P 数与 Gödel 的递归子 `R`（增补，2005 年 12 月 31 日）
- P 数就是 Parigot 整数（增补，2010 年 1 月 24 日）
- 从 Peano 归纳模式得出 P 数（增补，2010 年 1 月 24 日）
- 从语法上证明 `pred . succ` 是恒等函数（增补，2011 年 3 月 21 日）

本文是文学式的 Haskell 脚本，定义了模块 `LC_Pnum`。模块导出下列函数：

```haskell
module LC_Pnum (
  p0, p1, p2,       -- 样例 P 数
  succp,            -- P 数的后继函数
  c2p, p2c,         -- Church 数与 P 数的相互转换

  diffs             -- 两个 Church 数的对称差函数
) where
```

== 动机

设 `cn` 表示与自然数 n 对应的 Church 数。特别是，`c0 = (\f x. x)`，`c1 = (\f x. f x)`。我们的目标是推导出项 `diffs`，使得 `(diffs ck cl)` 归约为与数 `abs(k-l)` 对应的 Church 数。计算 `diffs` 的算法很容易想象。假想有一种数据结构“链表”，由表示空链的常量 `nil`，以及往现有的链上加一环的操作 `up` 来实现。还需要操作 `empty?`，检查链是否为空；以及操作 `down`，从非空的链上去掉一环，返回缩短了的链。把 Church 数 `ck` 转换成有 k 环的链很容易：从空链开始，把函数 `up` 迭代 k 次。要计算 `(diffs ck cl)`，就把 `cl` 转换成长度为 l 的链，再对它应用 k 次“先减后增”的操作。这个操作从链上去掉一环；但如果遇到空链，它就“改变方向”，开始增加环。显然，结果是长度为 `abs(k-l)` 的链。最后一步，把链转换回对应的数。

== P 数

为了更方便地实现上述算法，我们引入 P 数，它是 lambda 演算中自然数的另一种表示。这个名字的由来，稍后就会看到。回想一下，Church 数是这样定义的：

```
c0 f x --> x
c1 f x --> f (c0 f x) --> f x
c2 f x --> f (c1 f x) --> f (f x)
succ cn f x --> f (cn f x)
```

P 数定义如下：

```
p0 f x --> x {与 c0 相同}
p1 f x --> f p0 (p0 f x) --> f p0 x
p2 f x --> f p1 (p1 f x) --> f p1 (f p0 x)
succp pn f x --> f pn (pn f x)
```

从 Church 数到 P 数的转换很简单：

```
c2p cn = cn succp p0
```

反向的转换也同样简单：

```
p2c pn = pn (\p seed. succ seed) c0
```

=== P 数与列表

P 数就代表了前面提到的“链”。的确，`nil` 就是 `p0`，操作 `up` 就是 `succp`，判空实现为

```
emptyp? pn = pn (\p seed . false) true
```

而操作 `down` 就是 `pn (\p seed . p) p0`。采用正规求值次序时，`up pn`、`down pn` 和 `emptyp? pn` 都只需要常数时间。相比之下，求 Church 数的前驱要花线性时间（与数的大小成正比）。P 数与列表之间的一种联系应当是显而易见的：列表上的操作 `cons`、`tail`#footnote[译注　原文作 `head`；从上下文看，与 P 数的 `down` 对应的应是取尾部的操作 `tail`。]和判空，与 P 数上的相应操作一样，只需要常数时间。

=== 用 Haskell 写成的 lambda 演算器中的 P 数

下面将使用用 Haskell 写成的 lambda 演算器（已收入本文集的《把归约当作解析：Haskell 中的正规序 lambda 演算器》），它的说明见

#link("http://www.mail-archive.com/haskell@haskell.org/msg10769.html")

注意，`x ^ t` 表示 `(\x . t)`，`x # y` 表示把 `x` 应用于 `y`。前面说过，本文也是文学式的 Haskell 代码。

首先，装入演算器和常用 lambda 项（如 `true`、`false`、`lif` 和 `cons`）的定义，以及 Church 数的定义（常量 `c0`、`c1`、`c2` 和 `c3`，以及项 `succ`）（已收入本文集的《基本的 lambda 演算算术》）。

```haskell
import Prelude hiding ((^),succ,not,or,and)
import Lambda_calc
import LC_basic
```

需要创建几个名字便于记忆的变量：

```haskell
[pn,cn,ck,cl,seed,n,m] =
   map make_var ["pn","cn","ck","cl","seed","n","m"]
```

现在可以定义 P 数

```haskell
p0 = c0
succp = pn ^ f ^ x ^ f # pn # (pn # f # x)
p1 = succp # p0
p2 = succp # p1
```

和转换函数

```haskell
c2p = cn ^ cn # succp # p0
p2c = pn ^ pn # (pn ^ seed ^ succ # seed) # c0
```

可以测试一下：`print c2` 打印出

```
(\f. (\x. f (f x)))
```

而 `print $ eval $ c2p # c2` 打印出 P 数 `p2`：

```
(\f. (\x. f (\f. f (\f. (\x. x))) (f (\f. (\x. x)) x)))
```

又可以把它转换回 Church 形式：

```
print $ eval $ p2c # (c2p # c2)
(\f. (\x. f (f x)))
```

注意，`print $ eval $ c2p # p2c` 打印出 `(\f. f)`，即恒等函数。

== 组合子 diffs：计算对称差

现在，只要照搬开头概述的算法，就能定义项 `diffs`：

```haskell
diffs = ck ^ cl ^ toc # (ck # up_or_down # (cons # false # (c2p # cl)))
  where
     -- 创建变量
     [arg,ud_flag,prev,dummy] =
          map make_var ["arg","ud_flag","prev","_"]
     -- 对参数作 curry 化
     up_or_down = arg ^ up_or_down' # (car # arg) # (cdr # arg)
     -- 如果 ud_flag 为 true，就在 pn 上增加
     -- 如果 ud_flag 为 false，就缩短 pn，除非它已经是 p0；
     -- 如果已经是 p0，就切换标志
     -- 返回序对（新标志，新 pn）
     up_or_down' = ud_flag ^ pn ^
                     lif # ud_flag
                       -- 标志为 true：增加
                       # (cons # true # (succp # pn))
                       -- 标志为 false：正在往下走
                       # (pn
                             -- pn 大于 p0：缩短
                             # (prev ^ dummy ^ cons # ud_flag # prev)
                             -- pn 是 p0：要往上走了
                             # (cons # true # (succp # p0)))
     -- 把得到的（标志，pn）转换成 Church 数
     toc = arg ^ (p2c # (cdr # arg))
```

`diffs` 是真正的 lambda 项。可以让演算器把它打印出来（真的就是#emph[打印]它）：

```
(\ck. (\cl. (\arg. (\pn. pn (\pn. (\seed. (\c. (\f. (\x. f (c f x))))
seed)) (\f. (\x. x))) ((\p. p (\x. (\y. y))) arg)) (ck
(\arg. (\ud_flag. (\pn. (\p. (\x. (\y. p x y))) ud_flag
((\x. (\y. (\p. p x y))) (\x. (\y. x)) ((\pn. (\f. (\x. f pn (pn f
x)))) pn)) (pn (\prev. (\_. (\x. (\y. (\p. p x y))) ud_flag prev))
((\x. (\y. (\p. p x y))) (\x. (\y. x)) ((\pn. (\f. (\x. f pn (pn f
x)))) (\f. (\x. x))))))) ((\p. p (\x. (\y. x))) arg) ((\p. p
(\x. (\y. y))) arg)) ((\x. (\y. (\p. p x y))) (\x. (\y. y))
((\cn. cn (\pn. (\f. (\x. f pn (pn f x)))) (\f. (\x. x))) cl)))))
```

我以为，这个项的“Haskell”写法更好懂。

下面是几个测试：

```
Main> eval $ diffs # c1 # c0
(\f. f)  -- 即 c1
Main> eval $ diffs # c0 # c1
(\f. f)  -- 同上
Main> eval $ diffs # c3 # c1
(\f. (\x. f (f x))) -- 即 c2
Main> eval $ diffs # c1 # c3
(\f. (\x. f (f x))) -- 同上
Main> eval $ diffs # c3 # c3
(\f. (\x. x)) -- 即 c0
```

如果采用正规求值次序或类似的惰性求值次序，计算 `up_or_down` 的一次应用只需要常数时间。因此，`diffs` 总的复杂度是 Θ(k+l)，对于数的一进制表示，这是所能指望的最好结果。如果计算 `diffs` 时内部使用 Church 数，复杂度就会是平方的。

== P 数与列表折叠

现在把 P 数与列表折叠联系起来。在 Haskell 中，数的一进制表示可以选择下列格式：

```haskell
0  -- []
1  -- [ [] ]
2  -- [ [[]], [] ]
3  -- [ [[[]],[]], [[]], [] ]
```

这种表示有一个非凡的性质：对所有的 i>j，`repr(j)` 都是 `repr(i)` 的真后缀。这当然就是整数的 Peano 表示。整数 n 由长度为 n 的列表来表示，我们称之为 `peano(n)`。对这样的列表作右折叠，具有如下性质：

```
foldr f z peano(0) --> z
foldr f z peano(n) --> f peano(n-1) (foldr f z peano(n-1))
```

把这些等式与前面 P 数的定义相比较，就能看出

```
pn = \f z -> foldr f z peano(n)
```

这就解释了 P 数这个名字的由来。还应当指出，P 数的确与列表有关：我们用列表上的折叠组合子来表示列表！这种实现很有 lambda 演算的精神，即用函数来表示数据结构。

处理 `[[[[]],[]],[[]],[]]` 这样的数据结构，有诸多不便。因此，改用另一种格式：

```haskell
0 -- []
1 -- [ [] ]
2 -- [ [], [] ]
3 -- [ [], [], [] ]
```

这种格式同样具有这个性质：对 i>j，`repr(j)` 是 `repr(i)` 的真后缀。可以定义如下的折叠运算符：

```haskell
mfoldr f z [] = z
mfoldr f z (_:p) = f p (mfoldr f z p)
```

这个 `mfoldr` 等价于原来那种 Peano 表示上的 `foldr`。可以把 P 数写作

```
pn = \f z -> mfoldr f z (take n $ repeat [])
```

把普通的 Church 数写作

```
cn = \f z -> mfoldr (\_ seed -> f seed) z (take n $ repeat [])
```

== P 数的其他性质

设 `p_n` 是与非负整数 n 对应的 P 数，`S`、`K`、`I` 是 SKI 演算中的组合子。我们观察到：

```
p_n p_m = I  对任何 n, m >= 0
```

例如，

```
*LC_Pnum> eval $ p1 # p2
(\x. x)
```

```
p_n I = p_0   n 为奇数时
      = K p_0 n 为大于 0 的偶数时
      = I     n = 0 时
```

```
p_n K = K p_{n-1}, n > 0

p_n S I I = I   n 为大于 0 的偶数时
          = p_0 n 为奇数时
```

```
add p = p (K succp)，或者
add p = p (add I)


mul p_n p_m = p_n (K (add p_m)) p_0


mul I I = add I
```

奇偶的二分值得注意。

== P 数与 Gödel 的递归子 R

Peter G. Hancock 在 2004 年 11 月的一封私人邮件中指出：

#quote(block: true)[
P 数与 Gödel 的 T 中的递归子 `R` 关系密切。`R` 的一种形式是：

```
R b a 0 = a
R b a (Succ n) = b n (R b a n)
```

也就是说，`R b a n = p_n b a`。
]

== Parigot 整数

Paul Brauner 指出，P 数早在 1988 年就由 Michel Parigot 引入了，动机不同，而且是在有类型的设定下：

Michel Parigot: Programming with proofs: A second order type theory. LNCS 300, pp. 145-159, 1988.

== 从 Peano 归纳模式得出 P 数

Paul Brauner 还指出了得到 P 数的又一条途径，即从类型论中 Peano 归纳模式的编码出发：

```
N n = forall P. P 0 -> (forall m. N m -> P m -> P (S m)) -> P n
```

为了只显示类型 `N` 的结构，我们把上式弄得粗略一些，得到一个归纳等式：

```
N = forall P. P -> (N -> P -> P) -> P
```

它与 Gödel 递归子的联系就逐渐明显了。Paul Brauner 提到他最近的一项工作，用模超自然演绎（supernatural deduction modulo）从上面这样的归纳等式推导出递归子：

Lisa Allali and Paul Brauner: Inductive Types as Equations. \
#link("http://www.loria.fr/~brauner/pdf/papers/inductives.pdf")

== 从语法上证明 pred . succ 是恒等函数

P 数有一个非凡的性质：我们能够证明，#emph[对所有的]整数，前驱都是后继的左逆。证明就在 lambda 演算之内完成，不必求助于元理论和归纳原理。换句话说，与 Church 数截然不同，对于 P 数，复合 `pred . succ` 正规化为恒等函数。

P 数上的后继，即 `succp`，前面已经定义过。前驱简单地定义为

```haskell
combK = x ^ y ^ x        -- K 组合子
predp = n ^ n # combK # combI
```

（`combI` 的位置上可以用任何东西。更恰当的做法是用 -1。）

抽查一下：

```
*LC_Pnum> eval p1             -- P 数 1
(\f. f (\f. (\x. x)))
*LC_Pnum> eval (succp # p1)
(\f. (\x. f (\f. f (\f. (\x. x))) (f (\f. (\x. x)) x)))
```

检查 `(succp # p1)` 与 `p2` βη 等价：

```
*LC_Pnum> eval (succp # p1) == eval p2
True
```

把 `(succp # p1)` 减一：

```
*LC_Pnum> eval (predp # (succp # p1))
(\f. f (\f. (\x. x)))
```

检查 `(predp # (succp # p1))` 与 `p1` βη 等价：

```
*LC_Pnum> eval (predp # (succp # p1)) == eval p1
True
```

现在定义 `predp` 与 `succp` 的复合

```haskell
predsucc = n ^ predp # (succp # n)
```

并把它正规化

```
*LC_Pnum> eval predsucc
(\n. n)
```

所以，`(predp . succp)` 的确正规化为恒等函数。
