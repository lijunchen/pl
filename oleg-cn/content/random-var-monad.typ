#import "../common.typ": *

= 随机变量单子：“概率数”的 Monte Carlo 算术 <oleg-random-var-monad>

#note[原文：#link("https://okmij.org/ftp/Haskell/random-var-monad.txt")[Re: Non-local arithmetic]，2001 年 10 月 31 日发布在新闻组 comp.lang.functional 上。索引页条目见 #link("https://okmij.org/ftp/Computation/monads.html#random-var-monad")[Monte Carlo Monad: arithmetic of \`probabilistic numbers']（已收入本文集的《Haskell 等语言中的单子》）。]

Jerzy Karczmarczuk 写道：

#quote(block: true)[
#quote(block: true)[那样可能有点慢，但足以说明原理。表示这些东西，大概还有更高效的办法，惰性也许能派上用场。]

最后一点我不敢肯定。]

其实，这是#emph[能]做到的。它又慢又笨重，但完全可行，而且单子和惰性求值都很派得上用场。本文就给出一个例子。

关键在于，我们不必对分布作“符号”操作。我们用函数来表示随机变量，对它求一次值，就产生一个数；多次求值，就产生许多数，也就是给定分布的一个样本。这样的函数可以组合成表达式。到最后，我们对整个表达式多次求值，得到最终的样本，由此算出数学期望的估计和方差的估计（需要的话，还可以估计更高阶的矩）。这基本上就是 Monte Carlo 方法。诚然，Willem Kahan#footnote[译注　即 William Kahan。]不喜欢它，但那是指用它来分析数值不稳定性。在物理学中，这种方法理由十足：我们的大多数（全部？）实验结果，都是系综平均。

作为例子，我们计算

```
sqrt( (Lw - 1/Cw)^2 + R^2)
```

的均值和方差。这是一个电路的阻抗，其中电感是正态变量（均值 100，方差 1），频率在 10 到 20 kHz 之间均匀分布，电阻在 10 到 50 千欧之间均匀分布，电容则服从正态分布的平方根。我承认，最后这一条只是为了让例子更有意思。

先搭框架：

```haskell
import Monad

-- 在 [0..32767] 内均匀分布的整数
type RandomState = Int
random_state_max::RandomState
random_state_max = 32767

type RandomGen = RandomState -> RandomState

newtype RandomVar a = RandomVar ( RandomGen -> RandomState -> (a,RandomState) )

instance Monad RandomVar where
    return x = RandomVar $ \gen state -> (x,state)  -- 确定的变量
    (RandomVar x) >>= f = RandomVar $
                            \gen state -> let (v,state') = x gen state
                                              RandomVar x' = f v
                                          in x' gen state'

-- 其他态射和单子构造子

-- 在 [0,1] 内均匀分布的随机数
uniform_stan:: RandomVar Float
uniform_stan = RandomVar $
        \gen state ->
          let state' = gen state
          in ((fromInt state') / (fromInt random_state_max), state')

-- 在 [a, b] 上均匀分布的随机数
uniform a b = do { x <- uniform_stan; return $ a+x*(b-a) }


add:: (Num a) => (RandomVar a) -> (RandomVar a) -> (RandomVar a)
add = liftM2 (+)

sub:: (Num a) => (RandomVar a) -> (RandomVar a) -> (RandomVar a)
sub = liftM2 (-)

mul:: (Num a) => (RandomVar a) -> (RandomVar a) -> (RandomVar a)
mul = liftM2 (*)

divM:: (Num a,Fractional a) => (RandomVar a) -> (RandomVar a) -> (RandomVar a)
divM = liftM2 (/)

sqrM:: (Num a) => (RandomVar a) -> (RandomVar a)
sqrM = liftM $ \x -> x*x

sqrtM:: (Num a, Floating a) => (RandomVar a) -> (RandomVar a)
sqrtM = liftM sqrt

-- 标准正态分布 N(0,1)
-- 这是众所周知的二项近似
normal_stan = sub (foldM (\acc _ -> add (return acc) uniform_stan) 0 [1..12])
                  (return 6)

-- N(z,var)
normal z var = do { x <- normal_stan; return $ x*var + z }


-- 平方根分布
sqrt_dist dist = do { x <- dist; y <- dist; return $ max x y }


-- 把 RandomVar 单子运行 n 次，
-- 估计数学期望和方差

run_random:: Int -> (RandomVar Float) -> (Float,Float)
run_random n (RandomVar mx) =
 let state = 5                  -- 初始状态
     gen::RandomGen             -- 蹩脚的随机数生成器
     gen state = ((state * 1103515245) + 12345) `mod` (random_state_max+1)
     samples = take n $ iterate (\(_,state) -> mx gen state) $ mx gen state
     (m0,m1) = foldl (\(acc_0,acc_1) (v,_) -> (acc_0+v,acc_1+v*v))
                     (0,0) samples
 in (m0/(fromInt n),sqrt( (m1 - m0*m0/(fromInt n))/(fromInt (n-1)) ))
```

来看看结果：

```haskell
Main> run_random 5000 uniform_stan
(0.49526,0.286909)
```

嗯，与预期的结果相当接近。

```haskell
Main> run_random 5000 normal_stan
(-0.00557715,0.997899)
```

同样，`normal_stan` 看上去的确是均值为 0、方差为 1 的正态分布变量。

现在可以做许多奇妙的事情了，比如

```haskell
Main> run_random 1000 $ add (normal 10 1) (normal 20 2)
(29.9166,2.17711)
```

再回到阻抗：

```haskell
-- 计算电路的阻抗
-- z = sqrt( (Lw - 1/Cw)^2 + R^2)

impedance inductance capacitance freq resistance =
 sqrtM $
  (sqrM
    (freq `mul` inductance) `sub` ((return 1) `divM` (capacitance `mul` freq)))
  `add`
  (sqrM resistance)


-- 电感
ct_l = normal 100 1

-- 频率 10kHz - 20kHz
ct_freq = uniform 10000.0 20000.0

-- 电容
ct_cap = sqrt_dist $ normal 1000 10

-- 电阻
ct_res = uniform 10000.0 50000.0

z = impedance ct_l ct_cap ct_freq ct_res

Main> run_random 1000 z
(1.51302e+06,286369.0)
```

这就得到了平均值和方差。#footnote[译注　`run_random` 返回的第二个分量其实是方差的平方根，即标准差的估计。]可以增大 n 重复抽样，观察收敛的情况，和普通的 Monte Carlo 方法完全一样。
