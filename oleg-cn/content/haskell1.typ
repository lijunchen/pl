#import "../common.typ": *

= 只有一个类型类的 Haskell <oleg-haskell1>

#note[原文：#link("https://okmij.org/ftp/Haskell/Haskell1/Haskell1.txt")[Haskell with only one typeclass]，2007 年 2 月 28 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/Haskell/TypeClass.html#Haskell1")[Haskell with only one typeclass]（已收入本文集的《把类型类用到极致》）。]

人们认为，定义新的类型类是 Haskell 编程的重要部分，是引入重载函数的正规途径。本文说明，即使不能定义类型类，表达力也分毫无损。即使 Haskell 只有一个预定义的、只含一个方法的类型类，我们照样可以做通常的 Haskell 编程：有标准的和用户定义的重载数值函数，有单子，有单子变换器，等等。只有一个类型类的 Haskell，能表达 Haskell98 类型类编程的所有惯用法，包括构造子类；还能表达多参数类型类和某些函数依赖。如果再允许把 `TypeCast` 作为预定义约束，其余的函数依赖也都能表达。本文不仅阐明了类型类在 Haskell 中的角色是方法包，还提出了一种重载解析的模型，比 Hall 等人的模型更简单。或许 Haskell' 委员会会对它感兴趣。

本文的方法受 HList 的类 `Apply` 启发。稍作调整之后，它看来就是那个万能的类。

为了术语清楚，我们把下面这种语言叫作 Haskell1：它就是 Haskell98，但没有类型类声明，只有一个已经声明好的类型类 `C`（它有两个参数，由函数依赖联系起来）。程序员不得声明任何类型类，但可以给 `C` 增添实例，并使用它们。我们用一系列例子说明，尽管没有类型类声明，Haskell1 仍能表达 Haskell98 的所有类型类代码，还能表达多参数类型类和一些（最有用的？）函数依赖。Haskell98 的方法，在 Haskell1 中定义为普通函数。

为了表示其余的函数依赖，后面将定义 Haskell1'，它是给 Haskell1 加上预定义约束 `TypeCast` 的扩展（这个约束用户不能扩展，可以看作内建的）。最后，我们引入与 Haskell98 的类相当的东西，即方法包，并用它们来定义有界存在类型。显然，Haskell1 只是 Haskell 的子集，而不是新语言；不声明类型类，靠的是自觉，而不是语法。

我们提出的重载解析模型，与 Stuckey 和 Sulzmann 的“A theory of overloading”有些不同。选中一个实例时，对它的依赖参数作类型改进（“typecast”）；没有选中的实例，则不作任何类型改进。诚然，这个模型还没有形式化。不过话说回来，这封邮件也不是 ICFP 论文。

本文所述的完整代码见

#link("https://okmij.org/ftp/Haskell/TypeClass.html#Haskell1")（已收入本文集的《把类型类用到极致》）

首先亮出我们唯一的类型类：

```haskell
class C l t | l -> t where ac :: l -> t
```

约束 `C` 无处不在，所以有些签名看着就很需要语法糖。为清楚起见，我们有意不用语法糖。

先来构造重载的数值函数，相当于 `Num`。下面“零点”式地逐个定义这些函数，稍后再看怎样把它们打包成 Haskell98 所谓的“类”。从加法开始，写作 `(+$)`，以免与 Prelude 中的混淆。

```haskell
data Add a
infixl 6 +$
(+$) :: forall a. C (Add a) (a->a->a) => a -> a -> a
(+$) = ac (__:: Add a)
```

`(+)` 在 Haskell 中是方法，而这里重载的加法是普通函数，只不过是有界多态的。后面会看到，这类函数的约束就相当于 Haskell98 的类约束。上面的签名去掉约束，就与 `Prelude.(+)` 的签名一样。后面还会给出一种办法，免去显式书写约束 `C`。现在为 `Int` 和 `Float` 定义泛型加法的实例：

```haskell
instance C (Add Int)   (Int->Int->Int)       where ac _ x y = x + y
instance C (Add Float) (Float->Float->Float) where ac _ x y = x + y
```

再为对偶数定义实例：

```haskell
data Dual a = Dual a a deriving Show
instance C (Add a) (a->a->a)=>C (Add (Dual a)) (Dual a->Dual a->Dual a) where
   ac _ (Dual x1 y1) (Dual x2 y2) = Dual (x1 +$ x2) (y1 +$ y2)
```

后者是归纳定义的，以基类型上的加法为基础情形。

```haskell
ta2 = let x = Dual (1::Int) 2 in x +$ x  -- 示例测试
```

用同样的办法定义重载的乘法。这一次用部分签名来避免书写约束 `C`：

```haskell
infixl 7 *$
mul_sig :: a -> a -> a; mul_sig = undefined
mul_as  :: a -> Mul a;  mul_as = undefined
x *$ y | False = mul_sig x y
x *$ y = ac (mul_as x) x y
```

函数 `frmInteger` 和 `shw` 与此类似。和 Haskell98 中一样，可以用已有的重载函数来定义新的泛型函数。例如，

```haskell
genf x = x *$ x *$ (frmInteger 2)
tm1 = genf (Dual (1::Float) 2) +$ (frmInteger 3)
```

完整的代码还演示了不仅函数可以重载，普通的值也可以重载，如 `minBound`。

接下来看构造子类和单子。人们常常想给单子加上限制，在这里很容易办到。

```haskell
data RET  (m :: * -> *) a
data BIND (m :: * -> *) a b

ret :: forall m a. C (RET m a) (a->m a) => a -> m a
ret = ac (__::RET m a)

bind :: forall m a b. C (BIND m a b) (m a->(a -> m b)->m b) =>
        (m a->(a -> m b)->m b)
bind = ac (__::BIND m a b)
```

下面是具体的单子 `Either e`：

```haskell
instance C (RET (Either e) a) (a -> Either e a) where ac _ = Right
instance C (BIND (Either e) a b)
           (Either e a -> (a->Either e b) -> Either e b) where
   ac _ (Right x) f  = f x
   ac _ (Left x) f   = Left x
```

目的是演示 `MonadError`。它在 Haskell 的单子变换器库中定义如下：

```haskell
-- class Error a where
--   strMsg :: String -> a
-- class Monad m => MonadError e m | m -> e where
--   throwError :: e -> m a
--   catchError :: m a -> (e -> m a) -> m a
```

在 Haskell1 中，上面的代码变成

```haskell
data ERROR a
strMsg :: forall a. C (ERROR a) (String->a) => String -> a
strMsg = ac (__::ERROR a)
instance C (ERROR String) (String->String) where ac _ = id


data ThrowError (m :: * -> *) a
throwError :: forall e m a b t1 t2.
    (C (ThrowError m a) (e -> m a), C (RET m a) t1, C (BIND m a b) t2) =>
    e -> m a
throwError = ac (__::ThrowError m a)
```

其中的约束 `C (RET m a) t1` 和 `C (BIND m a b) t2` 本来并不需要，但我们还是写上了，也就是要求 `m` 是单子的实例。这些额外的约束，在 Haskell1 中相当于 Haskell 的“类约束”。

`catchError` 的定义与此类似。

单子 `Either e` 是 `MonadError` 的实例：

```haskell
instance C (ThrowError (Either e) a) (e -> Either e a) where ac _ = Left
instance C (CatchError (Either e) a)
           (Either e a -> (e -> Either e a) -> Either e a) where
    ac _ (Left x) f = f x; ac _ x _ = x
```

于是可以写一个测试：

```haskell
te1 x = runEither $ catchError ac (\e -> ret e)
 where
 ac = (if x then throwError "er" else ret (2::Int)) `bind`
      (\x -> ret (x *$ x)) `bind` (ret.shw)
 runEither :: Either a b -> Either a b; runEither = id
te1r = (te1 True, te1 False)
```

`MonadError` 的例子表明，我们已经有了某些函数依赖。为了得到全部函数依赖，我们给 Haskell1 加上“预定义”约束 `TypeCast`。例如，下面这个 Haskell 方法有两个参数，第一个参数的类型决定了结果和第二个参数的类型：

```haskell
-- class FC3 a b c | a -> b c where fc3 :: a -> b -> c
-- instance FC3 Bool Char Int
```

在 Haskell1' 中写作

```haskell
data FC3 a b c
fc3 :: forall a b c. C (FC3 a b c) (a->b->c) => a->b->c
fc3 = ac (__::FC3 a b c)
instance TypeCast (FC3 Bool b c) (FC3 Bool Char Int)
   => C (FC3 Bool b c) (Bool->Char->Int) where ac _ x y = 1
tfc3  = fc3 True 'a'
tfc31 = fc3 True undefined
```

最后两个示例定义原样就能通过。假如没有函数依赖，就得加类型标注。所附的完整代码中有展开的例子。

最后，我们引入与 Haskell98 的“类”相当的东西，即方法包。它有一个极有说服力的应用，就是有界存在类型。我们来定义方法包 `Num`，以及真正按 `NUM` 重载的数值函数：

```haskell
data NUM a = NUM{nm_add,nm_mul  :: a->a->a,
                 nm_fromInteger :: Integer->a, nm_show :: a->String}

data CLS a
instance (C (Add a) (a->a->a), C (Mul a) (a->a->a),
          C (FromInteger a) (Integer->a),
          C (SHOW a) (a->String))
    => C (CLS (NUM a)) (NUM a) where ac _ = NUM (+$) (*$) frmInteger shw
```

现在重新来看重载的加法、乘法、`show` 和 `fromInteger`，改用刚引入的“类” `NUM` 来定义它们。请注意，下面的声明整齐划一，简直就等着加语法糖了。例如，可以引入写法 `NUM a => ...`，表示 `C (CLS (NUM a)) (NUM a) => ...`。

```haskell
infixl 6 +$$; infixl 7 *$$

(+$$) :: forall a. C (CLS (NUM a)) (NUM a) => a -> a -> a
(+$$) x y = nm_add (ac (__:: CLS (NUM a))) x y
```

其他运算也类似。

现在可以定义有界存在类型了，其中受量化的类型变量 `a` 限于 `NUM` 的成员。有了这个限制，打开存在信封之后，就能使用重载的数值函数。

```haskell
data PACK = forall a. C (CLS (NUM a)) (NUM a) => PACK a
t1d = let x = PACK (Dual (1.0::Float) 2) in
      case x of PACK y -> nshw (y *$$ y +$$ y +$$ (nfromI 2))
```
