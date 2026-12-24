#import "../common.typ": *

= 从 enumerator 到游标：把左 fold 里外翻转 <oleg-fold-stream>

#note[原文：#link("https://okmij.org/ftp/Haskell/fold-stream.lhs")[From enumerators to cursors: turning the left fold inside out]，1.5 版，2004 年 1 月 1 日；较早的版本于 2003 年 9 月 23 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/Iteratee/#fold-stream")[From enumerators to cursors: turning the left fold inside out]（已收入本文集的《增量的多层输入处理与汇集枚举》）。]

访问汇集（不论是文件、数据库还是生成函数）有两种基本方法。一种依靠 enumerator（又名 fold），另一种基于惰性列表（又名游标、流）。给定一个流，总能构造出相应的 enumerator。也许不太为人所知的是，给定一个左 fold enumerator，也总能构造出相应的流：可以机械地把 enumerator 里外翻转过来。有人论证过［\*］，enumerator 的方法更胜一筹，从管理数据库连接等稀缺资源的角度看，尤其如此。设计汇集的接口时，选择 enumerator 作为原语，看来是个好主意。如果真的需要流，总能得到它。

［\*］ #link("https://okmij.org/ftp/papers/LL3-collections-enumerators.txt")（已收入本文集的《走向最佳的汇集 API》）

［\*］中介绍的机械翻转过程有一点美中不足：它依赖 shift/reset（或者 call/cc 加可变单元，这是一回事）。在 Haskell 中怎样作这样的翻转呢？可以引入右 fold enumerator，它更便于作这类变换；也可以用 continuation 单子来模拟 shift/reset。本文演示第三种方法，即非递归的左 fold。在我看来，这样的左 fold 是汇集的最佳接口。的确，有了非递归的左 fold，就可以：

- 把它实例化为普通的左 fold；
- 把它实例化为流。

如果把两个 enumerator 变成流，就能#emph[安全地]交错这两个流。

应当指出，左 fold、非递归的左 fold 和流之间的联系很深。普通的、递归的左 fold，是非递归左 fold 的不动点。另一方面，后面会看到，把非递归的左 fold 实例化为流，实际上就把 continuation 捕获在单子动作之中。这又一次说明，call/cc 与 Y 的确是同一枚硬币的两面［\*\*］。

［\*\*］ #link("https://okmij.org/ftp/Computation/Computation.html#fix-callcc")

本文余下的部分演示翻转的过程。这个过程是通用的，它的多态类型就是证明。下面以文件为例来说明这项技术，把文件看作字符的汇集。Haskell 为这种汇集提供了流接口 `hGetChar`。先实现左 fold enumerator，再把 enumerator 变回流：#emph[只]用左 fold enumerator 来实现函数 `myhgetchar`。这种方法是一般的，不需要单子的重型机械。

下面的代码是 Haskell98，不使用任何不安全的操作。

```haskell
import IO
import Data.IORef     -- 用来完全模拟 hGetChar
import Control.Monad (unless)
```

== 左 fold enumerator

所要的左 fold 汇集 enumerator，具有如下类型：

```haskell
type CFoldLeft coll val m seed = coll -> CollEnumerator val m seed
type CollEnumerator val m seed =
       Iteratee val seed
       -> seed      -- 初始的种子
       -> m seed
type Iteratee val seed = seed -> val -> Either seed seed
```

enumerator 的参数有：汇集 `coll`、汇集元素的类型 `val`、单子 `m`，以及种子（enumerator 的累积参数）的类型。类型为 `Iteratee val seed` 的函数就是 iteratee：它接受当前的种子和当前元素的值，返回新的种子。更准确地说，如果它返回 `Right seed'`，迭代就以 `seed'` 为新种子继续下去；如果它返回 `Left seed''`，enumerator 就立即停止迭代，释放所有资源，并返回 `seed''` 作为最终结果。因此，我们的左 fold enumerator 支持提前终止迭代，这个特性相当有用。

本文的例子以文件为汇集。因此，把文件看作字符汇集时，文件上的 enumerator 具有如下类型：

```haskell
hfold_left:: CFoldLeft FileName Char IO seed
type FileName  = String
```

它的实现很快就会给出。但是先要引入 `CFoldLeft` 的非递归版本：

```haskell
type CFoldLeft' val m seed =
       Self (Iteratee val seed) m seed
       -> CollEnumerator val m seed
type Self iter m seed = iter -> seed -> m seed
type CFoldLeft1Maker coll val m seed = coll -> m (CFoldLeft' val m seed)
```

非递归的 enumerator `CFoldLeft'` 由制造过程 `CFoldLeft1Maker` 创建。

对于文件这个例子，制造过程具有如下的特化类型和实现：

```haskell
make_hfold_left':: CFoldLeft1Maker FileName Char IO seed
make_hfold_left' filename = do
  h <- openFile filename ReadMode
  let hfold_left' self iteratee seed = do
      mc <- try $ hGetChar h
      case mc of
        Left exc -> hClose h >> return seed
        Right c  -> do
           putStrLn $ " reading from " ++". Got " ++ (show c)
           case iteratee seed c of
             Left  seed -> hClose h >> return seed
             Right seed -> self iteratee seed
  return hfold_left'
```

应当注意，句柄 `h` 是内部资源，绝不会从 `make_hfold_left'` 泄漏出去。语句

```haskell
putStrLn $ " reading from " ++ title ...
```

用于调试。我们想确信没有从流中多读。要正确地交错，就必须读得恰到好处。

给定非递归的 enumerator `CFoldLeft'`，可以把它实例化为所要的左 fold enumerator `CFoldLeft`。这个转换由下面的通用过程来完成：

```haskell
lfold_nonrec_to_rec:: (Monad m) =>
       coll -> (CFoldLeft1Maker coll val m seed)
            -> m (CollEnumerator val m seed)
lfold_nonrec_to_rec coll lfold1_maker = do
   lfold_left' <- lfold1_maker coll
   return $ fix lfold_left'
fix f = f g where g = f g
```

正如它的多态类型所示，它能处理#emph[任何] enumerator `CFoldLeft'`。

在文件这个例子中，可以把过程 `lfold_nonrec_to_rec` 应用于特定的 `CFoldLeft1Maker`，即 `make_hfold_left'`，从而得到所要的文件 enumerator `hfold_left`（它的类型前面已经给出）：

```haskell
hfold_left filename iteratee seed = do
   enumerator <- lfold_nonrec_to_rec filename make_hfold_left'
   enumerator iteratee seed
```

创建一个测试文件

```haskell
tf = "/tmp/a"
make_test_file fname = do
  h <- openFile fname WriteMode
  mapM_ ((hPutStr h) . show) [0..9]
  putStrLn $ "Wrote " ++ fname
  hClose h
```

再测试左 fold enumerator

```haskell
test_read fname n = do
   (count,acc) <- hfold_left fname reader (0,[])
   putStrLn $ "Have read: " ++ (show acc)
  where reader (count,acc) c =
          let count' = count + 1
              acc'   = c:acc
          in (if count' >= n then Left else Right) (count',acc')
```

第一个测试检查提前终止：只读五个字符，就终止迭代，并处置它的资源，包括那个（看不见的）句柄。

```
*Main> test_read tf 5
 reading from handle. Got '0'
 reading from handle. Got '1'
 reading from handle. Got '2'
 reading from handle. Got '3'
 reading from handle. Got '4'
Have read: "43210"
```

先前插入 `make_hfold_left'` 的调试用打印语句清楚地表明，的确只从文件中读了五个字符。

下面测试穷尽的迭代：

```
*Main> test_read tf 20
 reading from handle. Got '0'
 reading from handle. Got '1'
 reading from handle. Got '2'
 reading from handle. Got '3'
 reading from handle. Got '4'
 reading from handle. Got '5'
 reading from handle. Got '6'
 reading from handle. Got '7'
 reading from handle. Got '8'
 reading from handle. Got '9'
Have read: "9876543210"
```

迭代停止了，因为文件只有十个字符。

== 从 enumerator 回到流

假设 `make_hfold_left'` 是访问文件的唯一途径。能从它恢复出普通的 I/O 流接口吗？答案是肯定的。从非递归的 enumerator，可以得到大家熟悉的 open、getchar 和 eof 函数。而且，推导这些函数时，#emph[不依赖] enumerator 的具体性质。例如，我们从不需要访问文件句柄（也不会得到它）。

```haskell
data MyStream m a = MyNil (Maybe a) | MyCons a (m (MyStream m a))

lfold_nonrec_to_stream::
   (Monad m) => CFoldLeft' val m (MyStream m val)
                -> m (MyStream m val)
lfold_nonrec_to_stream lfold' = do
  let k fn (MyNil Nothing)  = return $ MyNil Nothing
      k fn (MyNil (Just c))
        = return $ MyCons c (lfold' k fn (MyNil Nothing))
  lfold' k (\_ c -> Right $ MyNil $ Just c) (MyNil Nothing)
```

`lfold_nonrec_to_stream` 的多态类型，再次表明变换过程是通用的。

对于文件这个例子，就得到：

```haskell
myopen:: FileName -> IO (MyStream IO Char)

myopen filename = make_hfold_left' filename >>= lfold_nonrec_to_stream

mygetchar:: MyStream IO Char -> IO (Char,MyStream IO Char)
mygetchar (MyCons c k) = k >>= (return . ((,) c))

myiseof::   MyStream IO a -> Bool
myiseof (MyNil Nothing) = True
myiseof _ = False
```

现在可以测试交错地读取两个流：

```haskell
test_interleave fname = do
  stream1 <- myopen fname
  stream2 <- myopen fname

  putStrLn "\nReading 2 chars from one stream"
  (c1,stream1) <- mygetchar stream1
  (c2,stream1) <- mygetchar stream1
  putStrLn $ "Read: " ++ (show [c1,c2])

  putStrLn "\nReading 3 chars from the second stream"
  (c1,stream2) <- mygetchar stream2
  (c2,stream2) <- mygetchar stream2
  (c3,stream2) <- mygetchar stream2
  putStrLn $ "Read: " ++ (show [c1,c2,c3])

  putStrLn "\nReading again 2 chars from the first stream"
  (c1,stream1) <- mygetchar stream1
  (c2,stream1) <- mygetchar stream1
  putStrLn $ "Read: " ++ (show [c1,c2])
```

```
*Main> test_interleave tf
 reading from stream1. Got '0'
 reading from stream2. Got '0'

Reading 2 chars from one stream
 reading from stream1. Got '1'
 reading from stream1. Got '2'
Read: "01"

Reading 3 chars from the second stream
 reading from stream2. Got '1'
 reading from stream2. Got '2'
 reading from stream2. Got '3'
Read: "012"

Reading again 2 chars from the first stream
 reading from stream1. Got '3'
 reading from stream1. Got '4'
Read: "23"
```

注意，这里恰好预读一个字符。如果想检测 EOF，预读就不可避免：要知道文件再也没有字符了，就必须试图读过 EOF。

下面的代码测试能否用 `mygetchar` 读完整个流，直到最末尾。

```haskell
test_read_all fname = do
  stream <- myopen fname
  let readall stream = if myiseof stream then return ()
                          else do
                                 (c,stream') <- mygetchar stream
                                 putStrLn $ show c
                                 readall stream'
  readall stream
```

== 线性

单中杰指出 `MyStream` 是线性的。函数 `mygetchar` 消费它的参数 `MyStream`，返回更新过的 `MyStream`。而且，一个 `MyStream` 值传给 `mygetchar` 之后，就不应再使用它，否则会发生怪事，例如在到达 EOF 之后还试图从流中读取，从而触发运行时错误。

如果类型系统像 Clean 那样提供线性类型（或者至少是唯一性类型），就可以用它来强制线性限制。在 Haskell 中，可以用 `IORef` 来保证 `MyStream` 的线性。办法是把 `MyStream` 的当前值存放在 `IORef` 中，并定义新的过程 `myhgetchar`：它从 `IORef` 中取出 `MyStream` 的值，对它调用 `mygetchar`，再用新的 `MyStream` 值更新 `IORef`。后一操作确保 `MyStream` 的旧值已经消费掉，再也无法访问。的确，可变变量隐含地以单线程的方式贯穿整个计算。我们还定义过程 `myhiseof` 和 `myhopen`，后者用 `MyStream` 的初始值创建 `IORef`。为防止用户直接访问 `MyStream`（那会破坏线性条件），只导出 `myhopen`、`myhgetchar` 和 `myhiseof`，隐藏 `MyStream`：

```haskell
type MyHandle = IORef (MyStream IO Char)

myhopen:: FileName -> IO MyHandle

myhopen filename = myopen filename >>= newIORef

myhgetchar:: MyHandle -> IO Char
myhgetchar h =
  do
    stream <- readIORef h
    (c,stream') <- mygetchar stream
    writeIORef h stream'
    return c

myhiseof::  MyHandle -> IO Bool
myhiseof h = readIORef h >>= return . myiseof
```

```haskell
test_read_all' fname = do
  h <- myhopen fname
  let readall h = myhiseof h >>=
                  (\ e -> unless e (do
                                     c <- myhgetchar h
                                     putStrLn $ show c
                                     readall h))
  readall h
```

这样得到的接口与 `hGetChar` 相同！单中杰指出：“特别能说明问题的是，用单子来强制 IO 流的状态线性，最终得到的程序设计接口，竟与当初用单子来执行 IO 的接口一模一样！”

全部测试：

```haskell
main = sequence_
         [make_test_file tf,
          putStrLn "Reading a few", test_read tf 5,
          putStrLn "Reading too many", test_read tf 20,
          putStrLn "Test-interleave", test_interleave tf,
          putStrLn "Read-all", test_read_all tf,
          putStrLn "Read-all, with our handle", test_read_all' tf]
```
