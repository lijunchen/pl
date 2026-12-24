#import "../common.typ": *

= MonadIO 中通用的 catch <oleg-caught-monad-io>

#note[原文：#link("https://okmij.org/ftp/Haskell/CaughtMonadIO.lhs")[generic catch in a MonadIO]，2006 年 2 月 7 日发布在 Haskell 邮件列表上；2010 年 10 月 15 日针对新的异常机制作了更新，并加入 Michael Snoyman 的测试。索引页条目见 #link("https://okmij.org/ftp/Haskell/index.html#catch-MonadIO")[Catching exceptions in a general MonadIO]（已收入本文集的《Haskell 程序设计杂篇》）。]

在 `IO` 本身之外的 `MonadIO` 中使用 `catch`、`bracket`、`catchDyn` 等函数，这个特性相当频繁地有人要求：

#link("http://www.haskell.org/pipermail/glasgow-haskell-users/2003-September/005660.html") \
#link("http://haskell.org/pipermail/libraries/2003-February/000774.html")

之所以没有实现，是因为这些函数无法对一般的 `MonadIO` 定义。不过，对 `MonadIO` 的一个庞大而有意思的子集，很容易定义它们。下面的代码就演示了这一点。它不使用扩展（除了单子变换器库本身所需的那些），不给编译器打补丁，也不提议任何扩展。通用的 `catch` 在一个数据库的库（Takusen）中很有用，那里有许多操作在单子 `(ReaderT Session IO)` 中进行，即带有环境的 IO，环境中含有数据库会话的数据。许多其他的外部库也有这样的模式：把各种句柄传来传去，而它们最好隐藏在单子中。尽管如此，我们应当仍能处理这些计算中出现的 IO 错误和用户异常。

```haskell
{-# LANGUAGE DeriveDataTypeable #-}

module CaughtMonadIO where

import Data.Typeable
import Control.Exception
import Control.Monad.Trans
import Control.Monad.Error
import Control.Monad.List
import Control.Monad.Reader
import Control.Monad.State
import Control.Monad.Writer
import Control.Monad.RWS
```

== 测试

```haskell
data MyException = MyException String deriving (Show, Typeable)
instance Exception MyException

testfn True = throw (MyException "thrown")
testfn False = return True

testc m = gcatch (m >>= return . show) (\ (MyException s) -> return s)

test1 = do tf True >>= print; tf False >>= print
 where
  tf x = runReaderT (runWriterT (testc (do
                                        tell "begin"
                                        r <- ask
                                        testfn r))) x
```

```haskell
*CaughtMonadIO> test1
("thrown","")
("True","begin")
```

```haskell
test2 = do tf True >>= print; tf False >>= print;
 where
  tf x = runReaderT (runErrorT (do
                                r <- ask
                                testfn r `gcatch`
                                 (\ (MyException s) -> throwError s))) x
```

```haskell
*CaughtMonadIO> test2
Left "thrown"
Right True
```

=== Michael Snoyman 使用 finally 的测试

见 2010 年 10 月 14 日 Haskell-Cafe 上的帖子：

#link("http://www.haskell.org/pipermail/haskell-cafe/2010-October/084890.html")

首先定义推广的 `finally`，它确保无论主计算是否成功，后续计算总会执行。

```haskell
gfinally :: CaughtMonadIO m => m a -> m b -> m a
a `gfinally` sequel = do
    r <- a `gcatch` \e -> sequel >> throw (e :: SomeException)
    sequel
    return r
```

现在测试后续计算是否的确总会执行。

```haskell
test3c go = runErrorT $ go `gfinally` (liftIO $ putStrLn "sequel called")

test31 = test3c (return "return"         :: ErrorT String IO String)
```

```haskell
*CaughtMonadIO> test31
sequel called
Right "return"
```

```haskell
test32 = test3c (error "error"           :: ErrorT String IO String)
```

```haskell
*CaughtMonadIO> test32
sequel called
*** Exception: error
```

```haskell
test33 = test3c (throwError "throwError" :: ErrorT String IO String)
```

```haskell
*CaughtMonadIO> test33
sequel called
Left "\"throwError\""
```

```haskell
test331 = fmap (== Left (show "throwError")) $
          test3c (throwError "throwError" :: ErrorT String IO String)
```

```haskell
*CaughtMonadIO> test331
sequel called
True
```

== 实现

实现相当平凡。

```haskell
class MonadIO m => CaughtMonadIO m where
    gcatch :: Exception e => m a -> (e -> m a) -> m a

instance CaughtMonadIO IO where
    gcatch = Control.Exception.catch
```

需要有办法把错误（`Error` 类的成员）注入异常。我们取最小公分母

```haskell
data ErrorException = ErrorException String deriving (Show, Typeable)
instance Exception ErrorException

instance (CaughtMonadIO m, Show e, Error e)
         => CaughtMonadIO (ErrorT e m) where
    gcatch m f = mapErrorT inner m
     where inner m = gcatch (m >>= error_catch)
                            (\e -> reflect (runErrorT $ f e))
           -- 处理外层 ErrorT 报告错误的情形：
           -- 把外层的错误转换成底层 m 中的错误
           error_catch = either (throw  . ErrorException . show)
                                (return . Right)
           -- 如果错误来自外层单子，就把它反射回去
           reflect m = gcatch m (\ (ErrorException e) ->
                                      return . Left $ strMsg e)
```

下面几乎逐字照录 `Control.Monad.Error` 中的一节，即其他单子变换器的 `MonadError` 实例

```haskell
instance CaughtMonadIO m => CaughtMonadIO (ReaderT r m) where
    gcatch m f = ReaderT $
                 \r -> gcatch (runReaderT m r) (\e -> runReaderT (f e) r)
```

下面的实例假定，`m` 中出现异常时，就丢弃从 `m` 开始执行以来所累积的状态。如果不希望这样，就不要使用 `StateT`，而应当分配 `IORef`，把这个#emph[不可变的]值放在 `ReaderT` 中携带。这样，累积的状态就会保留下来。在任何 `MonadIO` 中，总可以使用 `IORef`。

```haskell
instance (Monoid w, CaughtMonadIO m) => CaughtMonadIO (WriterT w m) where
        m `gcatch` h = WriterT $ runWriterT m
                `gcatch` \e -> runWriterT (h e)

instance CaughtMonadIO m => CaughtMonadIO (StateT s m) where
        m `gcatch` h = StateT $ \s -> runStateT m s
                `gcatch` \e -> runStateT (h e) s

instance (Monoid w, CaughtMonadIO m) => CaughtMonadIO (RWST r w s m) where
        m `gcatch` h = RWST $ \r s -> runRWST m r s
                `gcatch` \e -> runRWST (h e) r s
```
