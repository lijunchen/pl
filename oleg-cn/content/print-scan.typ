#import "../common.typ": *

= 共用同一格式说明的有类型 sprintf 与 sscanf <oleg-print-scan>

#note[原文：#link("https://okmij.org/ftp/typed-formatting/PrintScanI.txt")[The initial view on typed sprintf and sscanf] 与 #link("https://okmij.org/ftp/typed-formatting/PrintScanF.txt")[The final view on typed sprintf and sscanf]。两篇先后于 2008 年 8 月 31 日和 9 月 2 日发布在 Haskell 邮件列表上。索引页条目见 #link("https://okmij.org/ftp/typed-formatting/FPrintScan.html#DSL-In")[Formatted IO as an embedded DSL: the initial view]（已收入本文集的《类型安全的函数式格式化输入输出》）。]

== initial 的观点

有类型的 `sprintf` 和有类型的 `sscanf`，可以共用同一个格式说明。我们的解法简单得出奇：定义一个简单的、描述格式模式的嵌入式领域专用语言，`sprintf` 和 `sscanf` 就是这门语言的两个解释器，按给定的模式构造或解析字符串。这个解法只依靠 GADT。我们说明，在 Hindley–Milner 类型系统中就已经能够表达类型层面的 lambda 抽象；GADT 以及随之而来的多态递归，则帮助我们使用这些抽象。

有类型的 `sprintf` 接受格式说明和若干参数，返回格式化后的字符串。参数的类型和个数取决于格式说明。反过来，有类型的 `sscanf` 按照格式说明解析字符串，把解析出的数据传给一个消费者函数。同样，消费者的参数个数和类型也取决于格式说明。有类型的 `sprintf` 已有许多人研究过：Danvy 给出了第一个解法，Hinze 和 Asai 又提出了别的解法。有类型的 `scanf` 问题受到的关注则少得多，也许根本没有人关注。让有类型的 `sprintf` 和 `sscanf` 共用同一个格式说明，这样的实现看来以前还没有过。

下面是有类型的 `sprintf` 和 `sscanf` 的几个例子：

```haskell
tp1 = sprintf $ lit "Hello world"
-- "Hello world"
ts1 = sscanf "Hello world" (lit "Hello world")  ()
-- Just ()

tp2 = sprintf (lit "Hello " ^ lit "world" ^ char) '!'
-- "Hello world!"
ts2 = sscanf "Hello world!" (lit "Hello " ^ lit "world" ^ char) id
-- Just '!'

fmt3 = lit "The value of " ^ char ^ lit " is " ^ int
tp3 = sprintf fmt3 'x' 3
-- "The value of x is 3"
ts3 = sscanf "The value of x is 3" fmt3 (\c i -> (c,i))
-- Just ('x',3)
```

格式说明是用 `(^)` 把原语说明（如 `lit "string"`、`int`、`char`）连接起来构成的。可以看到，

```haskell
sprintf $ lit "Hello world"
```

的类型是 `String`，而

```haskell
sprintf $ lit "The value of " ^ char ^ lit " is " ^ int
```

的类型是 `Char -> Int -> String`。同样，接受 `sscanf` 解析结果的消费者，其类型也随格式说明而变化。`tp3` 和 `ts3` 的例子表明，`sprintf` 和 `sscanf` 的确可以使用完全相同的格式说明，它是一等的值。

许多语言（如 C 和 Haskell）都有 `printf` 和 `scanf`，但大多不是类型安全的：程序员传给 `printf` 的参数，比格式字符串要求的多了或少了，类型检查器都不会阻止。OCaml 支持有类型的 `sprintf` 和 `sscanf`，但依靠的是给这些函数一种特别古怪的定型，结果格式说明不是一等的。我们的 `sscanf` 与 OCaml 的接口完全相同，只是没有那种古怪的定型。

有类型的 `sprintf` 和 `sscanf` 的完整代码以及更多例子，见 #link("https://okmij.org/ftp/typed-formatting/PrintScan.hs")[`PrintScan.hs`]。它可以原样用在 Haskell 程序中，要做成 Haskell 库或 Hackage 包也轻而易举。

我们的实现基于 Hinze 的一个观察（Ralf Hinze. Functional Pearl: Formatting: a class act. JFP, 13(5):935-944, September 2003）：格式说明是“类型变换器”，也就是函子。例如，与格式说明 `int` 相关联的函子，把类型 `t` 变换为类型 `Int -> t`。Hinze 以 Curry 风格表示函子，这样与 `int` 相关联的函子就是 `(Int ->)`。不过，也可以采用更直接的 Church 风格的表示。考虑类型 `F a b`，其中 `F` 是二元类型构造子，`a` 是类型变量，`b` 是一个类型，其中可以含有一个或多个 `a`。这个类型实质上就是一个类型抽象，即类型层面的 lambda 函数。要把这个函数应用于参数，就把 `a` 与参数合一，`F` 的第二个参数就是应用的结果。这正是在 Prolog 中模拟 lambda 演算的标准办法。

根据这个观察，我们这样定义格式说明的语言：

```haskell
data F a b where
    FLit :: String -> F a a
    FInt :: F a (Int -> a)
    FChr :: F a (Char -> a)
    (:^) :: F b c -> F a b -> F a c

(^)  = (:^)
lit  = FLit
int  = FInt
```

`(:^)` 的类型表达了两个类型层面的 lambda 以相反次序作函数复合；不妨把 `F` 读作“大 lambda”。

格式说明可以用两种方式来解释，一种用于打印，一种用于解析。两个解释器的类型对称得赏心悦目：

```haskell
intp :: F a b -> (String -> a) -> b
intp (FLit str) k = k str
intp FChr       k = \x -> k [x]
intp (a :^ b)   k = intp a (\sa -> intp b (\sb -> k (sa ++ sb)))


ints :: F a b -> String -> b -> Maybe (a,String)
ints (FLit str) inp x = maybe Nothing (\inp' -> Just (x,inp')) $
                          prefix str inp
ints FChr (c:inp) f = Just (f c,inp)
ints FChr "" f      = Nothing
ints (a :^ b) inp f = maybe Nothing (\(vb,inp') -> ints b inp' vb) $
                        ints a inp f
```

用于打印的解释，实现的是 Asai 的无累加器方案，它是 Danvy 的函数式反解析的替代方案：

#link("http://pllab.is.ocha.ac.jp/~asai/papers/tr07-1.ps.gz")

对 `(a :^ b)` 的打印解释，就是 CPS 形式的字符串拼接。

这样，`sprintf` 和 `sscanf` 就只是简单的包装：

```haskell
sprintf :: F String b -> b
sprintf fmt = intp fmt id

sscanf :: String -> F a b -> b -> Maybe a
sscanf inp fmt f = maybe Nothing (Just . fst) $ ints fmt inp f
```

用同一个格式说明做有类型的 `printf` 和 `scanf`，这个问题是单中杰在与 Kenichi Asai 和 Yukiyoshi Kameyama 讨论时提出来的。感谢他们给我的启发。

== final 的观点

有类型的 `sprintf` 与 `sscanf` 共用格式说明的问题，还有一个对偶的解法，不提就太失职了。上一封邮件以 initial 风格，即用数据类型，定义了描述格式说明的嵌入式领域专用语言。这门语言也可以用 final 风格来定义。对最终用户来说，两者的差别几乎觉察不到：上一封邮件中的所有测试原样就能运行（只需因单态限制稍作调整）。但是，initial 风格需要 GADT，final 的解法却完全在 Haskell98 之内。常听人说，用 Haskell98 几乎写不出什么有意思的东西。实现以类型为索引的项，一般认为需要 GADT 或类似的近乎依赖类型的扩展；我认为，能用 Haskell98 做到这一点，应当算是有意思的了。

再说一遍，问题的表述和面向最终用户的接口，都与上一封邮件中的完全相同。下面是几个例子：

```haskell
tp1 = sprintf $ lit "Hello world"
-- "Hello world"
ts1 = sscanf "Hello world" (lit "Hello world")  ()
-- Just ()

tp2 = sprintf (lit "Hello " ^ lit "world" ^ char) '!'
-- "Hello world!"
ts2 = sscanf "Hello world!" (lit "Hello " ^ lit "world" ^ char) id
-- Just '!'

fmt3 () = lit "The value of " ^ char ^ lit " is " ^ int
tp3 = sprintf (fmt3 ()) 'x' 3
-- "The value of x is 3"
ts3 = sscanf "The value of x is 3" (fmt3 ()) (\c i -> (c,i))
-- Just ('x',3)
```

唯一的区别，是给项 `fmt3` 加了一个无用的单位参数，好让它保持多态，避开单态限制。除此之外，这些例子看起来一样，运行起来也一样。完整的代码见 #link("https://okmij.org/ftp/typed-formatting/PrintScanF.hs")[`PrintScanF.hs`]。它是 Haskell98 代码，应当能在任何 Haskell98 系统上运行（在 GHC 6.8.2 和 2006 年 9 月版 Hugs 上测试过）。

initial 的版本借助 GADT 来定义格式语言，final 的版本则使用一个简单的单参数类型类：

```haskell
class FormattingSpec repr where
    lit  :: String -> repr a a
    int  :: repr a (Int -> a)
    char :: repr a (Char -> a)
    (^)  :: repr b c -> repr a b -> repr a c
infixl 5 ^
```

打印器和扫描器是这门语言的两个解释器：

```haskell
newtype FPr a b = FPr ((String -> a) -> b)
instance FormattingSpec FPr where
    lit str = FPr $ \k -> k str
    char    = FPr $ \k -> \x -> k [x]
    (FPr a) ^ (FPr b)  = FPr $ \k -> a (\sa -> b (\sb -> k (sa ++ sb)))

newtype FSc a b = FSc (String -> b -> Maybe (a,String))
instance FormattingSpec FSc where
    lit str = FSc $ \inp x ->
                    maybe Nothing (\inp' -> Just (x,inp')) $ prefix str inp
    char    = FSc $ \inp f -> case inp of
                               (c:inp)  -> Just (f c,inp)
                               ""       -> Nothing
    (FSc a) ^ (FSc b) = FSc $ \inp f ->
        maybe Nothing (\(vb,inp') -> b inp' vb) $ a inp f

sprintf :: FPr String b -> b
sprintf (FPr fmt) = fmt id
sscanf :: String -> FSc a b -> b -> Maybe a
sscanf inp (FSc fmt) f = maybe Nothing (Just . fst) $ fmt inp f
```

从 initial 风格到 final 风格的变换，遵循下面这篇文章所述的对应关系：

#link("https://okmij.org/ftp/tagless-final/tagless-typed.html#in-fin")（已收入本文集的《tagless-final 风格》）

其实，`PrintScanF.hs` 是我在 Emacs 里靠“代码移动”从 `PrintScan.hs` “推导”出来的。改掉语法错误之后，代码第一次运行就成功了。

很容易再定义一个解释器，把格式说明转换成类似 C 的格式字符串。
