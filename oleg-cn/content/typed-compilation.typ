#import "../common.typ": *

= 有类型的类型检查与有类型的编译 <oleg-typed-compilation>

#note[原文：#link("https://okmij.org/ftp/tagless-final/typed-compilation.html")[Typed Type Checking and Typed Compilation]，作者最后更新于 2016 年 8 月 19 日。原页面的目录还链接了 #link("https://okmij.org/ftp/tagless-final/index.html#in-fin")[Relating Final and Initial typed tagless representations]。]

== 引言

严格地说，类型检查是验证一个表达式具有所声称的类型。然而，作为编译器某个阶段的名称，类型检查指的是把源语言的无类型表示变换为带类型标注的表示。前者是一个数据类型，即抽象语法树（AST），通常由文件的语法分析得来。带类型标注的 AST 通常也是一个数据类型，带有额外的字段（“类型标签”），描述每个节点的类型及其类型环境。这种“有类型的树”并不能#emph[凭借其构造]确保类型标注放置得前后一致、遵守类型系统的规则。正确性只能靠“小心编程”。

本页描述另一种做法：只要（对象）语言的编译器和类型检查器是用有类型的（元）语言编写的，就可以实现。这时，我们可以把对象语言的类型规则“烘焙”进有类型的树表示中。这样的有类型的树凭借其构造本身，所能表示的恰好是对象语言的全部正确定型推导，不多也不少。无论类型检查器有什么缺陷，它都不可能产生无效的定型推导或不一致的标注，否则类型检查器的代码就通不过编译。对有类型的树所作的各种变换（即优化）同样保证保持类型的有效性。如果编译器经常要修改或扩展（实现领域专用语言时就是如此），这种正确性的静态保证就尤为重要。

我们把在有类型的元语言中实现、带有静态有效性保证的类型检查称为“有类型的编译”。动态加载（有类型的）代码或实现有类型的 DSL 时，就要用到有类型的编译。有类型的编译本质上是偏的操作（被检查的项完全可能是类型不良的），而且必须处理（运行时的）类型表示。然而，编译的结果不存在与类型相关的偏性，也不需要类型信息。我们的主要目标是“类型检查一次，有保证地解释多次”。这是可以做到的，只是并不简单。我们沿用 Baars 和 Swierstra 关于 Typing Dynamic Typing 的开创性工作。

从概念上讲，有类型的编译器是一个签名为 `typecheck :: Expr -> Term t` 的函数，下面给出它的三个具体例子。必须把这个函数与一个类似的、同样是偏的反序列化器 `my_read :: Expr -> Term t` 区分开来。后者签名相同，意图却不同。用户写 `my_read exp` 时，应当由用户#emph[指定]所需结果的类型，正如在 Haskell 中写 `read "1"` 时要指定预期值的类型：`Int`、`Double` 等。相反，函数 `typecheck` #emph[计算]出结果类型，并构建该类型的项，即编译结果。这个函数确实起着有类型语言编译器的作用。计算出的结果类型 `Term t` 取决于无类型源表达式的结构：表面看来，这是一个依赖类型。而我们的解决方案是用 Haskell 写的，人们通常并不把它看作依赖类型语言。

=== 参考文献

Arthur I. Baars and S. Doaitse Swierstra: Typing Dynamic Typing. ICFP 2002.

== 元类型检查：用类型类分阶段地有类型地编译到 GADT

我们演示一个有类型的编译器，它是一个类型不折不扣就是 `Expr -> Term t` 的函数。这里 `expr` 是表示无类型源项的普通代数数据类型（Peyton-Jones 等人 ICFP 2006 中描述的一阶语言），而 `Term t` 是一个 GADT，即有类型的表示。

```haskell
         data Expr = ELit Int | EInc Expr | EIsZ Expr | ...
         data Term t where
            Lit  :: Int -> Term Int
            Inc  :: Term Int -> Term Int
            IsZ  :: Term Int -> Term Bool ...
```

结果的#emph[类型] `t` 取决于 `expr` 的#emph[值]。可见我们演示的是一个地道的依赖类型问题在 Haskell 中的解法。

尽管有类型编译的结果是一个 GADT，编译器本身既不使用 GADT，也不使用表示类型。编译器由两部分构成。第一部分是从 `Expr` 到“提升的”项的转换：

```haskell
         newtype FLit   = FLit Int
         newtype FInc e = FInc e
         newtype FIsZ e = FIsZ e
```

它借助 Template Haskell 实现：

```haskell
         type F = Q TH.Exp
         parse :: Expr -> F
         parse (ELit x) = [e| FLit $(litE . integerL . fromIntegral $ x) | ]
         parse (EInc x) = [e| FInc $(parse x) | ]
         parse (EIsZ x) = [e| FIsZ $(parse x) | ]
```

使用 Template Haskell 唯一的不便是必须把全部代码拆分成两个模块。

主要部分是类型检查器类，它既计算结果的类型 `t`，也计算相应的类型为 `Term t` 的值，即编译结果。类型检查规则表述为 `TypeCheck` 的实例：

```haskell
         class TypeCheck e t | e -> t where
           typecheck :: e -> Term t

         instance TypeCheck FLit Int where
           typecheck (FLit x) = Lit x

         instance TypeCheck e Int => TypeCheck (FInc e) Int where
           typecheck (FInc e) = Inc (typecheck e)

         instance TypeCheck e Int => TypeCheck (FIsZ e) Bool where
           typecheck (FIsZ e) = IsZ (typecheck e)
```

值得注意的是，这些实例把类型检查规则表达为判断，形式几乎与论文中通常的写法一样。例如，`IsZ` 规则在论文中会写成

```
         |- e : int
         ---------------
         |- IsZ e : bool
```

（我们不需要环境 Gamma，因为我们的语言是一阶的。）

给定两个样本项（以字符串形式），我们对它们作语法分析和有类型的编译：

```haskell
         e1 = "EIf (ELit 1) (ELit 2) (ELit 3)"
         e2 = "(EIf (EIsZ (ELit 0))          " ++
              "     (EInc (ELit 1))          " ++
              "     (EFst (EPair (ELit 42) (ELit 43))))"
         t1' = $(parse . read $ e1)
         t2' = $(parse . read $ e2)

         -- tt1 = typecheck t1' -- 给出类型错误
         tt2 = typecheck t2'
           *G> :t tt2
           tt2 :: Term Int
```

显然，项 `e1` 是类型不良的：条件式的测试表达式应当是布尔值而不是整数。因此，`typecheck t1` 引发类型错误：“Couldn't match expected type Bool against inferred type Int”。相反，对 `e2`（的语法分析结果）的类型检查成功了，算出的编译结果类型是 `Term Int`。

我们强调，嵌入式 DSL 的类型检查是由 #emph[Haskell] 的类型检查器完成的。是 GHC 在应用 DSL 的定型判断，而这些判断由我们表达为类 `TypeCheck` 的实例。因此，我们不仅成功地把 DSL 的项嵌入了 Haskell，也把 DSL 的类型系统嵌入了 Haskell。

=== 版本

当前版本为 1.1，2006 年 11 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/TypeCheck.hs")[`TypeCheck.hs`]（3K） \
#link("https://okmij.org/ftp/tagless-final/TermLift.hs")[`TermLift.hs`]（2K） \
完整的实现。代码最初以 An example of dependent types [was: Simple GADT parser for the eval example] 为题发表在 Haskell-Cafe 邮件列表上，2006 年 11 月 1 日星期三 00:30:56 -0800 (PST)。

== 有类型地编译到 HOAS：对分阶段的模拟

我们给出从一个无类型#emph[高阶]语言到有类型的 tagless-final 表示的有类型编译。Tagless Final 论文中的所有解释器都可以对后者求值。无论对项解释多少次，类型检查都只做一次。有类型的编译器的签名是

```haskell
         typecheck :: forall repr. Symantics repr =>
                      UExp -> Gamma -> Either String (DynTerm repr)
         data DynTerm repr = forall a. (Show a, Typeable a) => DynTerm (repr a)
```

给定无类型的项和类型环境，`typecheck` 要么返回一条类型错误消息，要么返回编译后的项及其计算出的类型的表示。任何 Symantics 解释器都可以解释编译结果，并且保证不会出现任何模式匹配错误。

最大的问题是把高阶的无类型项，比如 `Lam "x" (UAdd (UVar "x") (UInt 1))`，编译成有类型的#emph[高阶抽象语法]：例如 `lam (\x -> add x (int 1))`。像下面这样的朴素方法

```haskell
         DynTerm (lam (\x -> unDynTerm $ typecheck (UAdd (UVar "x") (UInt 1)) [("x",x)]))
```

达不到只编译一次的目标：这里每应用一次编译后的函数，就要调用一次 `typecheck`。由于类型检查是偏的，我们也就不再能保证：成功编译的结果在解释时不会出现任何与类型相关的错误。

尽管如此，我们还是完成了任务，而且没有依赖任何内建的分阶段机制、GADT 或带函数依赖的类型类。在 Haskell98 的所有扩展中，我们只用了存在类型和 Typeable。代码与分阶段有着不可思议的相似之处。而且，有类型地编译到高阶抽象语法似乎#emph[需要]分阶段或对它的模拟。类型检查和分阶段都必须处理开放代码，其自由变量是假设，或者说类型抽象。

有类型的编译与逻辑密切相关：类型检查实实在在是在用假设推理构建证明。而且，我们的有类型编译器必须显式地作弱化（以扩展类型环境），显式地应用结构规则。

我们的 `DynTerm` 本质上就是 `Data.Dynamic`，只是操作更多，而且用纯 Haskell 实现。

=== 版本

当前版本为 1.2，2007 年 11 月 21 日。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/course/index.html#type-checking")[A new, much simpler version of the code, using De Bruijn indices]（已收入本文集的《有类型的 tagless-final 解释：入门课》）

#link("https://okmij.org/ftp/tagless-final/IncopeTypecheck.hs")[`IncopeTypecheck.hs`]（18K） \
注释详尽的 Haskell 代码。开头的注释解释了 HOAS 类型检查的问题、解决方案以及它与分阶段的联系。代码需要 Incope.hs，见下文。

#link("https://okmij.org/ftp/tagless-final/Incope.hs")[`Incope.hs`]（21K） \
tagless-final 解释器。这个归档包括 Incope.hs，其中定义了我们的源语言及其若干解释器。

#link("https://okmij.org/ftp/meta-programming/calculi.html#metafx")[Closing the Stage: from staged code to typed closures]（已收入本文集的《可靠的代码生成：定义、模型、挑战》） \
把分阶段的代码翻译为不分阶段的语言，同样需要处理“开放”代码，并显式地弱化绑定环境。这种弱化在论文“Closing the Stage”中称为强制转换。

== 通过 GADT 进行有类型的编译

我们描述一个有类型的编译器，它的目标是基于 GADT 的有类型表示。编译器本身也用 GADT 实现。它的签名是

```haskell
         typecheck :: Gamma -> Exp -> Either String TypedTerm
         data TypedTerm = forall t. TypedTerm (Typ t) (Term t)
```

编译器接受类型环境和无类型的项（普通代数数据类型 Exp 的值），要么返回类型错误消息，要么返回编译后的项及其计算出的类型的表示。`Typ t` 和 `Term t` 都是 GADT。在 Haskell 看来，`TypedTerm` 和 `Exp` 一样是“无类型的”，但 `Exp` 是“深层”无类型的，`TypedTerm` 则只是表面上无类型。`TypedTerm` 的值由有类型的成分构建而成，类型只在最后才被擦除。这一事实保证了 `Term t` 的求值器，例如 `eval :: Term t -> t`，永远不会卡住。把求值器与有类型的编译器以及 show 函数组合起来，就得到完整的 DSL 解释器 `teval :: Exp -> String`。

```haskell
         te3 = EApp (EApp (EPrim "+") (EApp (EPrim "inc") (EDouble 10.0)))
                    (EApp (EPrim "inc") (EDouble 20.0))
         te4 = EApp (EPrim "rev") te3

            *TypecheckedDSL> teval te3
            "type Double, value 32.0"

            *TypecheckedDSL> teval te4
            "Type error: incompatible type of the application: (String->String) and Double"
```

成功时，编译器返回一个有类型的项，包装在存在类型的封套里。我们可以对这个项求值，但结果并不真正令人满意，因为存在类型并不“真实”。我们不能写

```haskell
         case (typecheck te3) of Right (TypedTerm t e) -> sin (eval e)
```

尽管我们知道 `e` 的类型是 `Term Double`，把函数 `sin` 应用于 `eval e` 的结果因而是良类型的。然而对 Haskell 的类型检查器来说，`eval e` 的类型是一个未知的抽象类型 `t`，而不是 `Double`。幸运的是，Template Haskell 让我们能从存在类型转换为具体类型。这相当于为我们的 DSL 实现一个嵌入式#emph[编译器]。由于 `TypedTerm` 已经过类型检查，基于 Template Haskell 的“代码生成”过程保证不会出错。签名为 `tevall :: Exp -> ExpQ` 的编译器可以这样使用：

```haskell
         tte3 = $(tevall te3)
           :t tte3
           tte3 :: Term Double
         ev_tte3 = eval tte3
           -- 32.0
         testr = sin (eval tte3)
           -- 0.5514266812416906
```

实现的关键在于相等性 GADT，以及检查两个 DSL 类型是否相同、若相同则计算出证明（见证）的函数。

```haskell
         data EQ a b where Refl :: EQ a a
         eqt :: Typ a -> Typ b -> Maybe (EQ a b)
```

=== 版本

当前版本为 1.2，2007 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/tagless-final/TypecheckedDSL.hs")[`TypecheckedDSL.hs`]（5K） \
一个有类型 DSL 的完整实现，带有有类型的求值器以及从无类型项到 GADT 的有类型编译器。代码最初以 Typechecker to GADT: the full implementation of a typed DSL 为题发表在 Haskell-Cafe 邮件列表上，2007 年 10 月 4 日星期四 02:02:32 EDT。

#link("https://okmij.org/ftp/tagless-final/TypecheckedDSLTH.hs")[`TypecheckedDSLTH.hs`]（8K） \
#link("https://okmij.org/ftp/tagless-final/TypedTermLiftTest.hs")[`TypedTermLiftTest.hs`]（\<1K） \
有类型 DSL 编译器的完整代码，用 Template Haskell 把 GADT“编译”成“机器码”。代码最初以 Typed DSL compiler, or converting from an existential to a concrete type 为题发表在 Haskell-Cafe 邮件列表上，2007 年 10 月 6 日星期六 03:55:36 EDT。
