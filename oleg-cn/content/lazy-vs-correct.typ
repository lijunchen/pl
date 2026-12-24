#import "../common.typ": *

= 惰性的 IO 与正确的 IO <oleg-lazy-vs-correct>

#note[原文：#link("https://okmij.org/ftp/Haskell/Iteratee/Lazy-vs-correct.txt")[Lazy vs correct IO]，2008 年 9 月 18 日发布在 Haskell-Cafe 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/Iteratee/#iteratee")[Iteratee IO: safe, practical, declarative input processing]（已收入本文集的《增量的多层输入处理与汇集枚举》）。]

Lennart Augustsson 写道：

```haskell
main = do
   name:_ <- getArgs
   file <- readFile name
   print $ length $ lines file
```

既然大家反对顶层可变变量，我就没料到会看到这样的惰性 IO 代码。毕竟，还有什么比一个带有可观察副作用的“纯”函数更违背 Haskell 的精神呢？用惰性 IO，确实得在正确性和性能之间二选一。不到一个月前，本列表上刚刚有人拿出了惰性 IO 导致死锁的证据，现在又出现这样的代码，尤其令人奇怪。更不必说惰性 IO 的资源用量难以预料，还要靠终结器来关闭文件（忘了 GHC 根本不保证终结器一定会运行）。

有没有别的办法？

```haskell
-- 数文件的行数
import IterateeM

count_nl = liftI $ IE_cont (step 0)
 where
 step acc (Chunk str)  = liftI $ IE_cont (step $! acc + count str)
 step acc stream       = liftI $ IE_done acc stream
 count [] = 0
 count ('\n':str) = succ $! count str
 count (_:str) = count str

main = do
   name:_ <- getArgs
   IE_done counter _ <- unIM $ enum_file name >. enum_eof ==<< count_nl
   print counter
```

函数 `count_nl` 本可以放进库里，不过我是个极简主义者。它写成声明式而不是命令式的风格，做什么一眼就能看出来。上面的代码和 `IterateeM` 库都是 Haskell98，没有用到任何不安全的 Haskell 函数。

```
time wc -l /usr/share/dict/words
  235882 /usr/share/dict/words

real    0m0.024s
user    0m0.022s
sys     0m0.000s

time ~/Docs/papers/DEFUN08/Wc /usr/share/dict/words
235882

real    0m0.141s
user    0m0.126s
sys     0m0.008s
```

与惰性 IO 作个比较：使用 `readFile` 的代码给出

```
time ~/Docs/papers/DEFUN08/Wc /usr/share/dict/words
235882

real    0m0.297s
user    0m0.262s
sys     0m0.023s
```

所以，选择正确性并不意味着损失性能，甚至还可能赚一点。

enumerator 能不能组合？上面已经见过一个例子：

```haskell
(enum_file name >. enum_eof)
```

如果把单子的 bind 看作交换了操作数的函数应用，那么运算 `(>.)`

```haskell
e1 >. e2 = (==<<) e2 . e1
```

就是交换了次序的函数复合。

下面是一个更有意思的例子：命令行上给出一批文件名，数出所有文件的单词总数。文件可能很多，成千上万。

```haskell
-- 数流中元素的个数。同样，本可以放进库里
stream_count :: Monad m => IterateeGM el m Int
stream_count = liftI $ IE_cont (step 0)
 where
 step acc (Chunk [])  = liftI $ IE_cont (step acc)
 step acc (Chunk [_]) = liftI $ IE_cont (step $! succ acc)
 step acc (Chunk ls)  = liftI $ IE_cont (step $! acc + length ls)
 step acc stream      = liftI $ IE_done acc stream


main = do
   names <- getArgs
   let enumerators = foldr (\name -> (enum_file name >.)) enum_eof names
   IE_done (IE_done counter _) _ <- unIM $ enumerators ==<<
                                             enum_words stream_count
   print counter
```

我们注意到，enumerator 的组合对应于数据源的“拼接”。从声明式的角度看，上述代码的含义是：

- 把给定的所有文件拼接起来；
- 把得到的字符流转换成单词流；
- 数一数单词流。

从操作的角度看，这段代码一次最多打开一个文件。更重要的是，它一次#emph[绝不]读取超过 4096 个字符。读入文件的一块，切分成单词，数一数，然后才读下一块。一个文件处理完就关闭，再处理下一个。打开踪迹输出，就能看到每次只打开一个文件。整个处理完全是增量的。

```
/usr/local/share/doc/ghc6> find . -name \*.html -print | time xargs ~/Docs/papers/DEFUN08/Wc
3043421
       16.99 real        15.83 user         0.71 sys
```

顺便说一句，程序数了 1169 个文件里的单词。

把上面的 `main` 函数与相应的惰性 IO 代码比较一下，很有意思：

```haskell
main'' = do
   names <- getArgs
   files <- mapM readFile names
   print $ length $ words (concat files)
```

行数相差无几，运行起来却大不相同。运行惰性 IO 的代码，得到的是：

```
/usr/local/share/doc/ghc6> find . -name \*.html -print | time xargs ~/Docs/papers/DEFUN08/Wc
Wc: ./libraries/Win32/Graphics-Win32-GDI-Path.html:
   openFile: resource exhausted (Too many open files)
```
