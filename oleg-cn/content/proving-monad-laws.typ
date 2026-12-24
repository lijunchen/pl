#import "../common.typ": *

= 证明单子定律 <oleg-proving-monad-laws>

#note[原文：#link("https://okmij.org/ftp/Computation/proving-monad-laws.txt")[Re: proving the monad laws]，2003 年 9 月 2 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Computation/monads.html#proving-monad-laws")[How to prove monad laws]（已收入本文集的《Haskell 等语言中的单子》）。]

Steffen Mazanek 提出了一个问题。给定单子

```haskell
data Error a = Error String | Ok a
data TI a = TI (Subst -> Int -> Error (Subst, Int, a))
instance Monad TI where
 return x   = TI (\s n -> Ok (s,n,x))
 TI f >>= g = TI (\s n -> case f s n of
                           Ok (s',m,x) -> let TI gx = g x in
                                          gx s' m
                           Error s->Error s)
 fail s = TI (\_ _->Error s)
```

证明 bind 的结合律：

```haskell
m@(TI mf) >>= (\a->f a >>= h) =
 = TI (\s n -> case mf s n of
      Ok (s',m,x) -> let TI gx = (\a->f a >>= h) x in
                           gx s' m
      Error s->Error s)  =  ...
 = ((TI mf) >>= f) >>= h
```

#quote(block: true)[我想知道能不能化简 `let TI gx = f x >>=h in ...`。可是，`a` 会不会出现在 `h` 中呢？]

不会。首先，单子的第三定律明确排除了这种出现。事实上，如果 `a` 在 `h` 中自由出现，`((TI mf) >>= f) >>= h` 就没有意义了。

`(>>=)` 记法更适合实际编程，但我认为，要做推导，还是 Filinski 的记法更好。Filinski 定义了一个后缀运算符“上标星号”，下面写作 `st`：

```haskell
st:: (Monad m) => (a -> m b) -> m a -> m b
st f m = m >>= f
```

其实 `st = flip (>>=)`。

用 Filinski 的记法，单子第三定律的形式特别漂亮：

```haskell
st ((st f) . g) = (st f) . (st g)
```

我们再定义

```haskell
arun (TI f) s n = f s n
```

于是，对这里的单子可以写出

```haskell
st f = \m -> TI $ \s n -> case arun m s n of
                             Ok (s',m',x') -> arun (f x') s' m'
                             Error s' -> Error s'
```

设 `_m`、`_s` 和 `_n` 表示类型合适的“新鲜”值（这样后面就能援用全称推广规则，它与 η 归约密切相关）。

第一阶段：

```haskell
arun ((st ((st f) . g)) _m) _s _n
=>
case arun _m _s _n of
  Ok (s',m',x') -> arun ((st f) $ g x') s' m'  -- x' 不在 f、g 中自由出现
  Error s' -> Error s'
=>
case arun _m _s _n of
  Ok (s',m',x') -> case arun (g x') s' m' of
                      Ok (s'',m'',x'') -> arun (f x'') s'' m''
                      Error s'' -> Error s''
  Error s' -> Error s'
```

第二阶段：

```haskell
arun (((st f) . (st g)) _m) _s _n
=>
arun (((st f) $ (st g) _m) _s _n
=>
case arun ((st g) _m) _s _n of
  Ok (s'',m'',x'') -> arun (f x'') s'' m''  -- x'' 不在 f、g 中自由出现
  Error s'' -> Error s''
=>
case (case arun _m _s _n of
      Ok (s',m',x') -> arun (g x') s' m'    -- x' 不在 f、g 中自由出现
      Error s' -> Error s') of
  Ok (s'',m'',x'') -> arun (f x'') s'' m''  -- x'' 不在 f、g 中自由出现
  Error s'' -> Error s''
=> {见下面的说明}
case arun _m _s _n of
  Ok (s',m',x') -> case arun (g x') s' m' of
                       Ok (s'',m'',x'') -> arun (f x'') s'' m''
                       Error s'' -> Error s''
  Error s' -> Error s'
```

现在，两个阶段的结果完全相同。既然 `_m`、`_s` 和 `_n` 是互不相同的新鲜变量，那么根据全称推广规则，以及这里所用归约的 Church–Rosser 性质，就得出结论：

```haskell
st ((st f) . g) = (st f) . (st g)
```

关键的一步是 `case` 的结合律：

```haskell
  case (case x of C1 -> O1; C2 -> O2) of C1' -> O1'; C2' -> O2'
==>
  case x of
     C1 -> case O1 of C1' -> O1'; C2' -> O2'
     C2 -> case O2 of C1' -> O1'; C2' -> O2'
```

条件是 `C1` 和 `C2` 中绑定的变量不在 `C1'`、`O1'`、`C2'`、`O2'` 中出现。
