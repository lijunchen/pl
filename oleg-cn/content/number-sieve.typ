#import "../common.typ": *

= 更好的 Eratosthenes 筛法与幸运数 <oleg-number-sieve>

#note[原文：#link("https://okmij.org/ftp/Haskell/number-sieve.lhs")[Even better Eratosthenes sieve and lucky numbers]，2007 年 2 月 12 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Algorithms.html#Eratosthenes-sieve")[Eratosthenes and other number sieves]（已收入本文集的《算法与数据结构》）。]

我们进一步简化先前发布的货真价实的筛法，并把它推广到求幸运数。

我们观察到，只需存放#emph[代表]整数的记号，而从不需要存放整数本身。由此得到的算法，与先前发布的所有算法都不同：

+ 对合数不作任何运算；
+ 既不用乘法，也不用除法和取余；
+ 既不用一般的加法，也不用比较。

算法只依靠后继、前驱和与零比较。前驱很容易去掉。因此，这个算法可以用于 Church 数和 Peano 数，也可以用于椭圆环的元素，在那里，与零比较和求后继只需要常数时间，而其他算术运算要复杂一些。

```haskell
-- repl_every_n n l 把列表 (_:l) 中每隔 n 个的
-- 元素（即每第 n+1 个）替换为 False
repl_every_n :: Int -> [Bool] -> [Bool]
repl_every_n n l = repl_every_n' n l
 where repl_every_n' 0 (_:t) = False: repl_every_n n t
       repl_every_n' i (h:t) = h:     repl_every_n' (pred i) t

primes = 2:(loop 3 (repeat True))
 where loop n (False:t) = loop (succ (succ n)) t
       loop n (_:t)  = n:(loop (succ (succ n)) (repl_every_n (pred n) t))

main = putStrLn $ "Last 10 primes less than 10000: " ++
       show (take 10 $ reverse  $ takeWhile (< 10000) primes)
```

```
Last 10 primes less than 10000:
 [9973,9967,9949,9941,9931,9929,9923,9907,9901,9887]
```

这个算法很容易推广到幸运数：

#link("http://mathworld.wolfram.com/LuckyNumber.html") \
#link("http://www.research.att.com/~njas/sequences/A000959")

```haskell
-- 考虑从 k=1 开始的奇数序列，第 k 个数
-- 是 2k-1。
-- 如果从序列的最开头（k=1）开始筛除，
-- 起始相位就是 2k-2，筛除的步长也是 2k-2。
-- 如果从第 k+1 个数开始，相位就变成 (2k-2-k) = (k-2)。
-- 因此，沿序列往上走时，起始相位逐次加 1。
-- 不过，已经筛除的数不算在内，因此跳过
-- 已筛除的数时，相位要加 2
lucky = 1:(loop 3 0 (repeat True))
 where loop n i (False:t) = loop (succ (succ n)) (succ (succ i)) t
       loop n i (_:t)  = n:(loop (succ (succ n)) (succ i)
                            (repl_every_np i (pred n) t))

-- repl_every_np i n 从相位 i 开始，每隔 n 个数
-- 筛除一个（标记为 False）。
-- 已经筛除的数不算在内。
repl_every_np :: Int -> Int -> [Bool] -> [Bool]
repl_every_np i n (False:t) = False: repl_every_np i n t
repl_every_np 0 n (_:t) = False: repl_every_np n n t
repl_every_np i n (_:t) = True:  repl_every_np (pred i) n t
```

```haskell
*Main> take 10 lucky
[1,3,7,9,13,15,21,25,31,33]
*Main> takeWhile (<100) lucky
[1,3,7,9,13,15,21,25,31,33,37,43,49,51,63,67,69,73,75,79,87,93,99]
```
