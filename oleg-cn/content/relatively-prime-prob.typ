#import "../common.typ": *

= 随机选取的整数互素的概率 <oleg-relatively-prime-prob>

#note[原文：#link("https://okmij.org/ftp/Computation/relatively-prime-prob.html")[The probability of randomly chosen integers being relatively prime]，作者最后更新于 2004 年 3 月 1 日。原文的公式用 ASCII 写成，这里改用数学排版，$zeta(n)$ 即原文的 `Z[n]`。]

== 引言

随机选取的两个整数 $m$ 和 $n$ 互素的概率是多少？

#link("http://mathworld.wolfram.com/RelativelyPrime.html") 给出的答案是

$ "Prob"{(m, n) = 1} = 1 / zeta(2) = 6 / pi^2 $

这里假定“随机整数”有一个合理的定义。$zeta(x)$ 是 Riemann ζ 函数。

MathWorld 的那个网页给出了这个公式的一个几何证明，基于平面上的格点。这一证明可以推广到三个或更多个随机整数。

本页给出同一结果的另一个证明。这个证明清楚地表明“随机整数的合理定义”究竟是什么意思。它也很容易推广到三个或更多个整数。

== 引例

考虑由 5 个数组成的集合 ${2, 3, 4, 5, 6}$。在总共 25 个数对中，有 9 对——${2, 4, 6} times {2, 4, 6}$——有公因子 2。另有四对——$(3,3)$、$(3,6)$、$(6,3)$ 和 $(6,6)$——有公因子 3。不过数对 $(6,6)$ 我们已经数过了，因为这两个数有公因子 2。有一对 $(5,5)$ 有公因子 5。

互素的数对的个数合计为

$ "Cnt" &= 5^2 - floor(6/2)^2 - floor(6/3)^2 + floor(6/(2 dot 3))^2 - floor(6/5)^2 \
  &= 5^2 - floor(6/2)^2 - floor(6/3)^2 + floor(6/(2 dot 3))^2 - floor(6/5)^2 \
  &quad + floor(6/(2 dot 5))^2 + floor(6/(3 dot 5))^2 - floor(6/(2 dot 3 dot 5))^2 $

第二行是更有规律的写法，所添加的各项实际上都是零。于是

$ "Cnt" - 6^2 (1 - 1/2^2)(1 - 1/3^2) &= 5^2 - 6^2 - floor(6/5)^2 + floor(6/(2 dot 5))^2 \
  &quad + floor(6/(3 dot 5))^2 - floor(6/(2 dot 3 dot 5))^2 $

因此，

$ abs("Cnt" - 6^2 (1 - 1/2^2)(1 - 1/3^2)) <= (6 + 5) + (6/5)^2 + (6/(2 dot 5))^2 + (6/(3 dot 5))^2 + (6/(2 dot 3 dot 5))^2 $

这里用到了

$ abs(x + y - z) <= abs(x) + abs(y) + abs(z), quad floor(x) <= x quad (x > 0) $

再往下推，

$ abs("Cnt" - 6^2 (1 - 1/2^2)(1 - 1/3^2)) <= (6 + 5) + 6^2 ((1 + 1/2^2)(1 + 1/3^2)(1 + 1/5^2) - (1 + 1/2^2)(1 + 1/3^2)) #h(2em) (1) $

== 完整的定理

我们可以加以推广。引入下面的记号：

/ $p_i$: 第 $i$ 个素数，$p_1 = 2$
/ $N(K)$: $p_1 p_2 dots.c p_K$
/ $k_p (K)$: $max{k' | p_(k') < N(K)}$
/ $P(K)$: $product_(i=1)^K (1 - 1/p_i^2)$
/ $F(K)$: $product_(i=1)^K (1 + 1/p_i^2)$
/ $G(K)$: $P(K) F(K) = product_(i=1)^K (1 - 1/p_i^4)$
/ $"Cnt"(K)$: ${2..N} times {2..N}$ 中互素的数对的个数
/ $P_S (K)$: $"Cnt"(K) \/ (N-1)^2$，即互素整数对的样本频率
/ $P_0$: 所求的概率，即随机选取的两个大于 1 的整数互素的概率

式 (1) 可以推广为：

$ abs(P_S (K) - N^2/(N-1)^2 P(K)) < (2N - 1)/(N-1)^2 + N^2/(N-1)^2 (F(k_p (K)) - F(K)) #h(2em) (2) $

或者引入 $G(K)$，写成

$ abs(P_S (K) - N^2/(N-1)^2 P(K)) < (2N - 1)/(N-1)^2 + N^2/(N-1)^2 ((G(k_p (K)))/(P(k_p (K))) - G(K)/P(K)) #h(2em) (3) $

下面的引理 1 表明，当 $K -> infinity$ 时，$P(K) -> 1\/zeta(2)$，$G(K) -> 1\/zeta(4)$。因此，当 $K -> infinity$ 时，$G(k_p (K)) \/ P(k_p (K))$ 与 $G(K) \/ P(K)$ 有相同的极限，即 $zeta(2) \/ zeta(4)$。这里考虑到了按定义 $k_p (K) >= K$。在极限 $K -> infinity$（这意味着 $N -> infinity$）下考虑式 (3)，就得到

$ abs(P_0 - 1/zeta(2)) = 0 $

前提是 $P_S (K)$ 收敛。样本频率收敛于概率，这正是“随机选取整数的合理定义”所作的假定。式 (3) 中提到的其他函数都是收敛的。我们用到了这样的事实：只要所涉及的极限都存在，减法、加法和乘法就可以提到极限之外；此外还有

$ (2N - 1)/(N-1)^2 -> 0, quad N^2/(N-1)^2 -> 1, quad N -> infinity $

于是得到所要的结果：随机选取的两个整数互素的概率是 $P_0 = 1\/zeta(2)$。不难看出，三个随机整数互素的概率是 $1\/zeta(3)$，依此类推。

众所周知，$zeta(2)$，即所有正整数的平方的倒数之和，等于 $pi^2\/6$。这个结果很容易由等式 $pi\/4 = arctan(1)$ 以及 $arctan(x)$ 的 Taylor 级数展开推导出来。#footnote[译注　原文把 Taylor 误拼为 Tailor。] 因此，两个随机整数不互素——即构成一个可约分数——的概率是 $1 - P_0 = 1 - 6\/pi^2$。

== 引理 1：$P(K, n)$ 的极限

我们证明，当 $K -> infinity$ 时，$P(K, n) = product_(i=1)^K (1 - 1\/p_i^n)$ 的极限是 $1\/zeta(n)$，其中 $zeta(n)$ 是 Riemann ζ 函数

$ zeta(n) = sum_(i=1)^infinity 1/i^n = product_(i=1)^infinity 1/(1 - 1\/p_i^n) $

这不过是 Euler 那个著名结果的逆。我是从头推导出来的，因而对它有了更深的体会。

考虑前 $K$ 个素数 $p_1, ..., p_K$，其中 $p_1 = 2$。项 $1\/(1 - (1\/2)^n)$ 是一个几何级数的和：

$ 1 + (1/2)^n + (1/2)^(2n) + dots.c $

乘积 $1\/(1 - (1\/2)^n) dot 1\/(1 - (1\/3)^n)$ 是两个几何级数之和的乘积，

$ 1 + (1/2)^n + (1/2)^n (1/3)^n + (1/2)^(2n) (1/3)^n + dots.c $

它可以写成

$ 1 + sum {1/j^n | j "是素因子只有 2 或 3 的整数"} $

因此，

$ 1/P(K, n) = product_(i=1)^K 1/(1 - (1\/p_i)^n) = 1 + sum {1/j^n | j "是素因子都在" p_1, ..., p_K "之中的整数"} $

后一个和是绝对收敛的。考虑绝对收敛的和 $sum {1\/j^n | j "为任意整数"}$（$n > 1$），按定义它就是 $zeta(n)$。我们注意到，$1\/P(K, n)$ 是 $K$ 的单调递增函数，并以 $zeta(n)$ 为上界。因此 $1\/P(K, n)$（绝对）收敛。用上面的记号，如果只考虑两个和中直到 $j = N(K)$ 为止的项，其差不超过 $1\/P(k_p (K), n) - 1\/P(K, n)$，而当 $K -> infinity$ 时它收敛于 0。

== 结语

#link("https://okmij.org/ftp/Scheme/misc.html#Eratosthenes-sieve")[An efficient Eratosthenes Sieve implementation]（已收入本文集的《算法与数据结构》）一文描述了用 Scheme 写的一个高效的 Eratosthenes 筛法，并利用 Scheme 的精确有理数运算演示了引理 1。

ζ 函数零点的位置与素数定理以及 Riemann 猜想有关： \
#link("http://mathworld.wolfram.com/RiemannHypothesis.html") \
#link("http://www.ams.org/new-in-math/cover/prime-chaos.html")

本页根据 2001 年 11 月 9 日、11 日和 13 日发在 comp.lang.scheme 上的几篇题为“Random mutually primes”的文章整理而成。
