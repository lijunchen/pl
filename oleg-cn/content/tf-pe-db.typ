#import "../common.typ": *

= tagless-final 风格中显然保持类型的有效部分求值 <oleg-tf-pe-db>

#note[原文：#link("https://okmij.org/ftp/tagless-final/course/PE-dB.html")[Manifestly type-preserving, effective partial evaluation in the tagless-final style]，作者最后更新于 2014 年 11 月 9 日。]

我们讲解如何以 tagless-final 风格为一个有类型的高阶嵌入式语言编写在线部分求值器。de Bruijn 索引的表示使“在 lambda 之下特化”成为可能；它也让部分求值器写起来棘手得令人抓狂，不过颇有启发。这个部分求值器按其构造就是保持类型的，因此构造过程中遇到的许多问题都表现为类型错误，也就更容易发现。

== 引言

语言的 tagless-final 嵌入很适合在线部分求值（PE）——即把一个嵌入式语言表达式转换为等价但更高效的表达式。效率的提高本质上来自函数内联、常量传播和常量折叠。tagless-final 的 PE 显然是保持类型的：经过部分求值的表达式是良类型的，并且与原表达式具有相同的类型——而这一正确性性质#emph[凭借构造]就成立。因此，编写 tagless-final 的 PE 时，我们不必担心可能出现未绑定的变量，或产生类型不良的结果。从这些安全性的顾虑中解脱出来，我们就可以专注于结果的效率。

我们的嵌入式语言（DSL）是有类型的高阶语言，可以定义函数（lambda 抽象）并应用它们。要在元语言（这里是 Haskell）中表示它们，可以使用高阶抽象语法（HOAS），也可以使用 de Bruijn 索引。例如，把两个整数相加的 DSL 函数，用 HOAS 编码为 #raw("lam (\\x -> lam (\\y -> x `add` y))")，用 de Bruijn 索引则编码为 #raw("lam (lam (s z `add` z))")。

引入 tagless-final 方法的 JFP 2009 论文已经给出了一个针对 HOAS 嵌入的在线部分求值器。本站别处还描述了另一个依靠类型导向 PE 的 HOAS 部分求值器。由于用 de Bruijn 索引的 tagless-final 编码总可以转换为高阶抽象语法，基于 de Bruijn 索引的 PE 似乎是一个已经解决了的问题。

然而，为带 de Bruijn 索引的 tagless-final 项专门开发部分求值器，有一个很有说服力的理由：把问题归结为 HOAS 的情形并不完全行得通。上述 HOAS 部分求值器确实会在函数体内做常量传播和折叠，但这些改进要推迟到函数被应用时才进行——因此，如果函数被应用多次，它们就要一遍又一遍地重做。例如，HOAS 部分求值器会把 #raw("lam (\\x -> lam (\\y -> x + y)) `app` (int 1)") 变换为更高效的 `lam (\y -> int 1 + y)`，归约掉外层的函数应用。可惜，HOAS 部分求值器不会立即改进 #raw("lam (\\y -> lam (\\x -> x + y) `app` (int 1))")，因为可约式藏在外层函数体内。PE 确实注意到了这个可约式，并安排归约它：`lam (\y -> (\x -> x + y) (int 1))`——方法是把嵌入式语言的可约式转换为 Haskell 的可约式（注意 `app` 和内层 `lam` 不见了）。归约会被推迟到外层函数被应用时。如果把 PE 的结果传给代码生成器或美化打印器（这是常有的情况），函数就会被应用，改进也就随之进行。美化打印出的代码看起来很高效，比如 `\y -> 1 + y`。然而，如果把 PE 的结果当作 Haskell 的 `Int->Int` 函数来求值，就看不到任何改进，甚至可能变慢，因为每次应用函数时都要把 PE 的特化重跑一遍。相比之下，de Bruijn 部分求值器会在 PE 时毫不拖延地进行静态计算（即无需知道函数参数就能进行的计算）——无论这些计算是否藏在函数体内。无论由哪个解释器运行特化结果，改进都实实在在。HOAS 项写起来有趣，de Bruijn 项却更便于自动处理；因此在实践中，各种高阶中间语言往往采用 de Bruijn 表示。例如，tagless-final 类型检查器的输出就是 de Bruijn 形式。最后，de Bruijn 部分求值器虽然#emph[难写得多]，却更有启发。本文就是要把这些启发展示出来。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/index.html#HO")[Tagless-final approach]（已收入本文集的《有类型的 tagless-final 解释：入门课》）：高阶有类型 DSL 的保持类型的嵌入

#link("https://okmij.org/ftp/tagless-final/course/TTFdB_pe.hs")[`TTFdB_pe.hs`]（13K） \
完整的 Haskell 代码，带有非常多的例子和测试用例

#link("https://okmij.org/ftp/tagless-final/index.html#tagless-final")[Finally Tagless, Partially Evaluated: Tagless Staged Interpreters for Simpler Typed Languages]（已收入本文集的《tagless-final 风格》）

#link("https://okmij.org/ftp/tagless-final/course/TTFdBHO.hs")[`TTFdBHO.hs`]（2K） \
从基于 de Bruijn 的 Symantics 转换为基于高阶抽象语法的 Symantics

== 对象语言：嵌入式 DSL

对象语言（即待部分求值的程序所用的语言）是一个简单的有类型高阶语言：带整数字面量和加法的简单类型 lambda 演算。tagless-final 嵌入允许以后再给语言添加更多操作，部分求值器同样可以扩展。语言的语法，即其表达式的构造子，由下面的类型类定义：

```haskell
         class Symantics repr where
             int :: Int -> repr h Int                -- 整数字面量
             add :: repr h Int -> repr h Int -> repr h Int

             z   :: repr (a,h) a            -- 变量：z 以及 s ... (s z)
             s   :: repr h a -> repr (any,h) a
             lam :: repr (a,h) b  -> repr h (a->b)
             app :: repr h (a->b) -> repr h a -> repr h b
```

类型为 `a` 的嵌入式语言（DSL）表达式表示为类型为 `repr h a` 的 Haskell 值，其中 `h` 描述表达式中自由变量的类型。函数用 de Bruijn 索引嵌入：`z` 代表索引为 0 的变量，`s z` 代表索引为 1 的变量，`s (s z)` 代表索引 2，依此类推。我们将在下一节看到例子。语义由该类型类对具体 `repr` 的实例定义。因此类型变量 `repr` 代表语言的一个解释器。类 Symantics 的签名可以读作这个 DSL 的类型规则。

== tagless-final 风格在线 PE 的原理

tagless-final 部分求值器是一个变换器：它接受一个源 tagless-final 项，比如下面这个表示函数 `\y (\x -> y + x) 0` 的项

```haskell
         t1S :: Symantics reprS => reprS h (Int->Int)
         t1S = lam (lam (add z (s z)) `app` int 0) -- \y (\x -> y + x) 0
```

并产生（一般而言）经过改进的目标项。在我们的例子中：

```haskell
         t1T :: Symantics reprT => reprT h (Int->Int)
         t1T = lam z -- \y -> y
```

确切地说，部分求值器用另一个解释器 `reprT` 的原语来解释原来的 tagless-final 项 `t1S`。为了说清楚，我们先从一个傻乎乎的、什么也不改进的恒等 PE 讲起。

```haskell
         newtype IdT reprT h a = IdT (reprT h a)

         instance Symantics reprT => Symantics (IdT reprT) where
           int x               = IdT (int x)
           add (IdT x) (IdT y) = IdT (add x y)
           z                   = IdT z
           s (IdT x)           = IdT (s x)
           lam (IdT f)         = IdT (lam f)
           app (IdT x) (IdT y) = IdT (app x y)
```

如果忽略无处不在的 `IdT`，所有定义看起来都是恒等映射：把 `(IdT reprT)` 解释器的原语直接映射为目标解释器 `reprT` 的原语，别无他事。如果我们把 `t1S` 中的 `reprS` 实例化为 `IdT reprT`，那么去掉 `IdT` 包装后的结果与 `t1S` 相同。

改进来自发现“静态”计算（即在部分求值期间就能完成的计算）并把它们做掉。关键思想是发现所有静态可得的信息，并随身携带。例如，当 `IdT reprT` 解释器处理 `int 1` 时，它只是构建整数字面量项 `int 1::reprT Int`。然而解释器此时已经得知源表达式表示字面值 1；应当把这个信息带着，以备后用。当 `IdT reprT` 解释器处理 `add (int 1) (int 2)` 时，它又为目标解释器创建了求和表达式 `add (int 1) (int 2) :: reprT Int`。假如子表达式 `int 1` 和 `int 2` 带着已知的字面值，我们当场就能做加法，创建 `int 3::reprT Int`。目标解释器就不必再做加法，直接得到加法的结果。

从 `z` 中似乎得不到任何静态知识：只有当我们正在构建的函数应用于参数时，才知道这个变量的值。但其实是有的：`z` 将被代换为参数。如果这个函数的应用对 PE 可见，PE 就会执行它，那时知道该把参数代入何处就会很有用。

现在可以编写部分求值器了。它把源表达式解释为“部分已知的值” `P reprT h a`，本质上就是标注了已知静态信息的 `reprT h a`。由于 `reprT h a` 值是完全不透明的（毕竟 `reprT` 只是一个类型变量，而不是任何具体类型），我们称它为“动态的”。另一方面，如果 PE 确切或大致知道 `reprT h a` 实际表示什么，我们就称这种知识为静态的。静态知识总可以忘掉：下面的函数 `dynamic` 把 `P reprT h a` 转换为单纯的 `reprT h a`。数据类型 `P reprT h a` 是一个和（并）类型，各个变体对应于不同程度的静态知识：

```haskell
         data P repr h a where
           Unk    :: repr h a ->
                        P repr h a
           Static :: a -> (forall h. repr h a) ->
                        P repr h a
           StaFun :: (forall hout. EnvT repr (a,h) hout -> P repr hout r) ->
                        P repr h (a->r)
           Open   :: (forall hout. EnvT repr h hout -> P repr hout a) ->
                        P repr h a
```

第一个变体 `Unk` 表示我们对嵌入的表达式一无所知。在另一个极端，`Static` 表示我们完全知道表达式的值，可以在部分求值时用它计算。这种完全的静态知识本质上是无条件的，即不依赖于自由变量环境 `h`：静态已知的表达式是闭的。`StaFun` 描述一个可以静态应用的函数。参数可以是动态的，但用它代换函数体中自由变量这一步可以静态地进行。与 `Static` 不同，函数体可以是开放的，因而依赖于 `h`。（负责代换的数据类型 `EnvT` 后面描述。）最后一个变体描述开放表达式——它像函数一样，允许静态地对其自由变量作代换。代换返回一个重建的新项 `P repr hout a`；如果它仍然有自由变量，还可以再作代换。

== 用 de Bruijn 索引作部分求值的三个挑战

用 de Bruijn 索引的项 `P repr h a` 之所以难以部分求值，在于其类型包含环境 `h`，即项中可能出现的自由变量的类型。部分求值的两个关键操作——对自由变量的代换和弱化——恰恰会改变环境 `h`。（嵌入表达式的类型 `a` 当然保持不变。）而且，这些操作必须以复杂的方式调整 de Bruijn 索引。三个简单的例子就能把这些挑战说清楚。第一个例子是

```haskell
         t2S :: P repr h (Int->Int)
         t2S = lam $ (lam (s z `add` z `add` int 1)) `app` z    -- 表示：\x -> (\y -> x + y + 1) x
```

类型为 `P repr (Int,h) (Int -> Int)` 的内层函数 #raw("lam (s z `add` z `add` int 1)") 被应用于 `z :: P repr (Int,h) Int`。从环境 `(Int,h)` 可以看出，函数和参数都是开放表达式。这个应用是静态可见的，所以 PE 执行它：在 #raw("(s z `add` z `add` int 1) :: P (Int,(Int,h)) Int") 中把顶层的自由变量代换为 `z`。这看起来像恒等代换，把 `z` 换成 `z`，其实不然。被换掉的 `z` 是内层函数的自由变量，类型为 `P (Int,(Int,h)) Int`；换上的 `z` 则是外层函数的自由变量，类型为 `P (Int,h) Int`。代换发生在不同的类型上。相应地，代换的结果 #raw("(z `add` z `add` int 1) :: P (Int,h) Int") 具有不同的（环境）类型。代换过程中类型的变化是第一个挑战。比较代换前后的表达式，会看到与被代换变量无关的 `s z` 变成了单纯的 `z`。代换时对所有索引的调整是另一个挑战。

在第二个例子中，

```haskell
         t3S :: P repr h ((Int->Int)->Int)
         t3S = (lam (lam (z `app` (s z `add` int 1)))) `app` (int 2) -- (\x y -> y (x + 1)) 2
```

部分求值器会应用外层函数，从而在 #raw("(lam (z `app` (s z `add` int 1))) :: P (Int,h) (((Int->Int)->Int))") 中用 `int 2` 代换自由变量。也就是说，PE 必须在 #raw("(z `app` (s z `add` int 1)) :: P ((Int->Int),(Int,h)) Int") 中代入 `int 2`。这个表达式有两个自由变量，被代换的那个类型为 `Int`，不在环境的顶部。结果 #raw("(z `app` (int 2 `add` int 1)) :: P ((Int->Int),h) Int") 中有两个整数字面量的加法，可以静态地执行：代换带来了进一步化简的机会。最终结果是 #raw("lam (z `app` int 3)")，表示 `\y -> y 3`。这里的挑战是：要代换的变量可能是 `s (s ... (s z))`，而不只是 `z`。

最后一个挑战是代换函数，比如：

```haskell
         t4S :: P repr h (Int->Int->Int)
         t4S = lam $ (lam (lam (s z `app` z))) `app` (lam $ z `add` s z) -- \x -> (\u v -> u v) (\y z -> z + y)
```

执行外层应用、代入 #raw("(lam $ z `add` s z)")，起初得到 #raw("lam ( (s (lam $ z `add` s z)) `app` z) :: P repr (Int,h) (Int->Int)")。下一步是弱化代入的函数，“把 `s` 推进去”：#raw("lam ( (lam $ z `add` s (s z)) `app` z)")。这种对索引的复杂更新（`z` 保持不变，但 `s z` 变成了 `s (s z)`）就是最后一个挑战。代入的函数现在可以静态应用了；最终结果是：#raw("lam (z `add` (s z))")。

要应对这些挑战，需要一种变换项的类型环境的通用方法。数据类型 `EnvT` 表示这种变换，下面的函数 `app_open` 执行它。

```haskell
         data EnvT repr hin hout where
           Dyn  :: EnvT repr hin hin
           Arg  :: P repr hout a -> EnvT repr (a,hout) hout
           Weak :: EnvT repr h (a,h)
           Next :: EnvT repr hin hout -> EnvT repr (a,hin) (a,hout)
```

`EnvT repr hin hout` 描述类型环境从 `hin` 到 `hout` 的变换。`Dyn` 是恒等变换；它还要求忘掉所有静态已知的数据，把 `P repr h a` 转换为 `Unk (x::repr h a)` 的形式。`Arg p` 要求用 `p` 代换自由变量 `z`，从而把它的类型 `a` 从环境中去掉。另一方面，`Weak` 要求弱化环境，在顶部添加某个类型 `a`。由于可能需要对 `z` 以外的自由变量作弱化和代换，`Next` 把 `Weak` 和 `Arg` 作用的环境层次加一。函数 `app_open` 执行环境更新，返回变换后重建的项。

```haskell
         app_open :: Symantics repr =>
                     P repr hin r -> EnvT repr hin hout -> P repr hout r
         app_open e Dyn            = Unk (dynamic e)
         app_open (Static es ed) _ = Static es ed
         app_open (Open fs) h      = fs h
         app_open (StaFun fs) h    = lam (fs (Next h))
         app_open (Unk e) h        = Unk (app_unk e h) where ...
```

静态值不依赖于环境，因此变换不起作用。在 `lam` 之下的变换把更新层次加一。真正的变换由下面 `z` 和 `s` 的解释器完成。最后一个辅助函数 `dynamic` 忘掉静态信息，返回纯动态的项：

```haskell
         dynamic:: Symantics repr => P repr h a -> repr h a
         dynamic (Unk x)      = x
         dynamic (Static _ x) = x
         dynamic (StaFun f)   = lam $ dynamic (f Dyn)
         dynamic (Open f)     = dynamic (f Dyn)
```

== 部分求值器本身

现在可以编写 PE 本身了。PE 的定义就是它如何把嵌入式语言的原语解释为 `P reprT h a` 值。下面逐个原语来讲。

```haskell
         instance Symantics repr => Symantics (P repr) where
           int n = Static n (int n)
```

整数字面量的值是静态已知的，在任何环境中都是如此。对加法的解释利用了这一知识：

```haskell
         add (Static n1 _) (Static n2 _) = int (n1+n2)
```

如果两个加数的值都是静态已知的，加法就可以立即进行，产生带着和的字面量。如果只有一个参数是静态已知的，而那个参数是 0，那么仍然可以改进：

```haskell
         add (Static 0 _) x = x
         add x (Static 0 _) = x
```

如果两个参数都是未知的（不能对它们作代换，因而无法改进），那就无计可施了：

```haskell
         add (Unk x) (Unk y)   = Unk (add x y)
```

否则，至少有一个参数可以通过代换得到改进。之后我们再回头看一遍结果，看静态加法是否变得可行：

```haskell
         add e1 e2 = Open (\h -> add (app_open e1 h) (app_open e2 h))
```

原语 `z` 被解释为最基本的可改进（可代换）的项，即一个响应 `EnvT` 请求的项：

```haskell
         z = Open f where
           f :: EnvT repr (a,h) hout -> P repr hout a
           f Dyn       = Unk z       -- 按要求变为动态的
           f (Arg x)   = x           -- 代入
           f (Next _)  = z           -- 不是我这一层
           f Weak      = s z         -- 弱化
```

对弱化 `s p` 的解释要复杂一些：

```haskell
         s :: forall h a any. P repr h a -> P repr (any, h) a
         s (Unk x)       = Unk (s x)
         s (Static a ar) = Static a ar
         s (StaFun fs)   = lam (fs (Next Weak))
         s p = Open f where
           f :: EnvT repr (any,h) hout -> P repr hout a
           f Dyn              = Unk (s (dynamic p))
           f (Arg _)          = p
           f (Next h)         = s (app_open p h)
           f Weak             = s (s p)
```

如果要弱化的表达式是 `Open`（即响应 `EnvT` 请求），我们就转发请求，但去掉一层 `Next`。微妙之处在于弱化 lambda 表达式，即 `StaFun fs :: P repr h (ba->br)`。为了应对最后一个挑战，我们必须用弱化后的函数体重建函数：`P repr (ba,h) br` 被弱化为 `P repr (ba,(any,h)) br`。验证这个过程确实按需要平移了 de Bruijn 索引，留给读者作练习。（平移索引的错误会表现为类型错误。）

PE 最复杂的部分已经结束了。解释 `lam` 表达式很简单：

```haskell
         lam (Static k ks) = StaFun $ \_ -> Static k ks
         lam (Unk x)       = Unk (lam x)
         lam body          = StaFun (\args -> app_open body args)
```

如果函数体静态已知、与参数无关，那么这必定是一个常函数。如果可以对函数体作代换，就以 `StaFun` 的形式把这一点告知外界。到解释应用时就有回报了：

```haskell
         app (StaFun fs) p   = fs (Arg p)
         app (Unk f) (Unk x) = Unk (app f x)
         app e1 e2           = Open (\h -> app (app_open e1 h) (app_open e2 h))
```

如果函数体已知，就可以静态地应用函数：用参数代换函数体中的自由变量。如果函数和参数都是动态的，就不可能再改进。如果函数或参数是开放的（因而可改进），就在改进之后再做一次 `app`。

部分求值的结果是所创建的动态项：

```haskell
         pe :: Symantics repr => P repr () a -> repr () a
         pe = dynamic
```

这个部分求值器确实把我们的示例项 `t1S` 改进为 `t1T`（它就是恒等函数），也改进了挑战项 `t2S` 到 `t4S`。源代码中还有许许多多部分求值的例子。

== 结论

我们描述了一个针对带 de Bruijn 索引的 tagless-final 项、显然保持类型的在线部分求值器，并演示了两条主要原理。第一，发现可得的静态信息，传播它，一有机会就加以利用。第二，有效的部分求值器应当能够“在 lambda 之下归约”——在函数体内进行改进，因而要符号化地处理自由变量。这种处理需要对 de Bruijn 索引作不平凡的平移，编写起来相当有挑战。幸运的是，平移错误会被 Haskell 的类型检查器捕获。
