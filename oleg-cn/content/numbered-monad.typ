#import "../common.typ": *

= 给节点编号的单子 <oleg-numbered-monad>

#note[原文：#link("https://okmij.org/ftp/Haskell/numbered-monad.txt")[Re: How to do this functionally?]，2001 年 10 月 9 日发布在新闻组 comp.lang.functional 上，后来增添了注释。索引页条目见 #link("https://okmij.org/ftp/Computation/monads.html#serially-numbering-monad")[A serially-numbering monad]（已收入本文集的《Haskell 等语言中的单子》）。]

Dr Pibb 写道：

#quote(block: true)[按这种方式实现，显而易见的做法是准备一组状态，时时刻刻把它传给每个函数。不过这看起来相当繁琐。我也可以用 ST 这个“惰性状态线程”模块，也许能省去一些麻烦……]

你可以自己造一个单子，它能有效地把（给每个节点贴标签用的）计数器隐藏起来。

下面是一个例子。

```haskell
-- 先搭一点框架
type Numbered a = (Int,a)

newtype NumberedM a = NumberedM (Int -> Numbered a)

instance Monad NumberedM where
    NumberedM m >>= f = NumberedM $ \n -> let (n1,v) = (m n)
                                              NumberedM m' = f v
                                              (n1',v') = (m' n1)
                                           in (n1',v')
    return x = NumberedM $ \n -> (n,x)

-- 另外的单子态射

-- 取得当前编号，并把它加一
incr:: NumberedM Int
incr = NumberedM $ \n -> (n+1,n)

run_numberedM:: NumberedM a -> Int -> Numbered a
run_numberedM (NumberedM m) init_count = m init_count

-- 现在来看应用：树

-- 基本的树数据类型
data Tree a = Nd a (Forest a) deriving Show
type Forest a = [Tree a]

-- 这个函数创建一个新节点，
-- 并给它的值贴上独一无二的编号
make_node val kids = do {
                          n <- incr;
                          return (Nd (n,val) kids)
                          }

-- 最后，我们来建一棵二叉树
make_btree:: Int -> NumberedM (Tree (Numbered Int))

-- 注意，算法里完全没有明确提到计数器：
-- 它看起来就是建二叉树的普通算法。
-- 但有一个重要的区别：左分支一定在右分支 _之前_ 建好，
-- 两个分支的父节点则一定在它们之后建好。
-- 算法是 _串行化的_：这是使用单子的结果。

make_btree 0 = make_node 0 []
make_btree depth = do {
                        left <- make_btree (depth -1);
                        right <- make_btree (depth -1);
                        make_node depth [left, right]
                        }
```

看看得到了什么：

```haskell
Main> run_numberedM (make_btree 1) 100
(103,Nd (102,1)
     [Nd (100,0) [],
      Nd (101,0) []])
```

结果是一个序对：（最终的计数值，树）。每个节点都贴上了独一无二的计数值，它是一个从 100 开始递增的整数。

```haskell
Main> run_numberedM (make_btree 3) 100
(115,Nd (114,3)
        [Nd (106,2)
            [Nd (102,1)
                [Nd (100,0) [],
                 Nd (101,0) []],
             Nd (105,1)
                [Nd (103,0) [],
                 Nd (104,0) []]],
         Nd (113,2)
            [Nd (109,1)
                [Nd (107,0) [],
                 Nd (108,0) []],
             Nd (112,1)
                [Nd (110,0) [],
                 Nd (111,0) []]]])
```

看来真的管用，你说呢？
