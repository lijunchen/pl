#import "../common.typ": *

= 类型相等谓词：从 OverlappingInstances 到克服它 <oleg-type-eq>

#note[原文：#link("https://okmij.org/ftp/Haskell/typeEQ.html")[Type equality predicates: from OverlappingInstances to overcoming them]（页面标题 Type Equalities, Disequalities and obsoleting of Overlapping Instances），作者最后更新于 2012 年 1 月 1 日。]

类型相等谓词判定两个类型是否相等，并把比较结果作为类型层面的布尔值返回。类型相等谓词对 ground type，即不含自由类型变量的类型，应当是全的。更一般的类型匹配谓词比较两个类型的形状、它们顶层的类型构造子等等。

类型相等谓词与重叠的类型类实例有着深刻的联系。`OverlappingInstances` 是最有争议的 Haskell 扩展之一，它的语义最不清晰，它与存在类型、分离编译以及其他 Haskell 特性的相互作用让人对其可靠性始终心存疑虑。然而 `OverlappingInstances` 太有用了，舍弃不得——部分原因在于它们能判定类型相等。下面的几个例子说明了 `OverlappingInstances` 到底有多有用。

不过，有一种行为良好、语义清晰的方式可以实现类型相等和一般的类型模式匹配，它不仅避免了 `OverlappingInstances`，而且涵盖了它。使用 `OverlappingInstances` 的代码可以简单而机械地修改，从而避免这个扩展。因此我们提议：OverlappingInstances 是多余的，应当取消。

== 类型相等的几种形式

类型相等谓词有好几种，区别在于几个方面：在非 ground 的类型上的行为、所支持的 kind、是简单比较还是模式匹配。任何类型相等谓词对 ground type（至少对简单的 ground type——不含任何类型变量，无论约束的还是自由的）都应当是可判定的。

最常见、历史上也最早的类型相等谓词 `TypeEq` 是在 HList 中引入的。如果类型检查器认为类型 `t1` 和 `t2` 相同，它就把类型表达式（最初是约束）`TypeEq t1 t2` 化简为专门的类型 `HTrue`。如果类型检查器认为 `t1` 和 `t2` 不同，`TypeEq t1 t2` 就化简为专门的类型 `HFalse`。对于 ground type——不含自由类型变量的类型——`TypeEq t1 t2` 总能化简为 `HFalse` 或 `HTrue` 之一。如果所比较的类型含有自由类型变量，类型检查器也许仍能判定不相等：例如比较非 ground 的类型 `Maybe a` 和 `[b]` 时。否则，类型检查器推迟 `TypeEq t1 t2` 的化简，等到上下文把 `t1` 和 `t2` 充分实例化。

`TypeEq` 谓词在 HList 和 OOHaskell 库中随处可见。事实上，`TypeEq` 在 HList 中就像 `Eq` 在标准的 `Data.List` 库中一样无处不在。类型层面汇集上的大多数操作——比如查找、删除、替换、检查重复——都需要相等比较。

谓词 `TypeEqTotal t1 t2` 与 `TypeEq t1 t2` 类似，但无论类型 `t1` 和 `t2` 实例化到什么程度，它总是化简为 `HTrue` 或 `HFalse` 之一。一个类型变量只被认为等于它自己。因此，`TypeEqTotal` 判定两个（非 ground 的）类型的同一性：`TypeEqTotal t1 t2` 化简为 `HTrue`，当且仅当 `t1` 和 `t2` 在每一种可能的 ground 化下都相等。

类型相等#emph[断言]不是谓词，但与之密切相关。相等谓词应用于两个类型时，根据比较是否成功化简为 `HTrue` 或 `HFalse`；而断言则在两个类型可合一——即相等，或者实例化类型变量后可以相等——时化简为空（或者说被解除）。如果类型不可合一，断言——以及整个类型检查——就失败。如果两个类型可以通过实例化类型变量变得相等，断言就会作为#emph[副作用]完成这种实例化。类型相等断言也是在 HList 中引入的，名为 `TypeCast t1 t2`，如今可以写作 `t1 ~ t2`。对于 ground type `t1` 和 `t2`，`TypeEq t1 t2 ~ HTrue` 等价于 `t1 ~ t2`，而 `TypeEq t1 t2 ~ HFalse` 断言两个类型不相等。

人们可能希望有一个 `TypeCast t1 t2` 的谓词版本，我们称之为 `TypeUni t1 t2`。如果类型 `t1` 和 `t2` 相等或者可以通过实例化类型变量变得相等，`TypeUni t1 t2` 就化简为 `HTrue`，并像 `TypeCast` 那样把合一代换应用于 `t1` 和 `t2`。否则，`TypeUni t1 t2` 化简为 `HFalse`，类型检查继续进行。可惜，`TypeUni` 是不相干的。例如，假定 `x` 和 `y` 此前未被实例化，类型表达式 `(TypeUni x y, TypeUni x (), TypeUni y Bool)` 如果从左到右化简，就得到 `(HTrue,HTrue,HFalse)`。如果类型检查器选择相反的顺序，结果就会是 `(HFalse,HTrue,HTrue)`。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/HList-ext.pdf")[`HList-ext.pdf`]（166K） \
Strongly typed heterogeneous collections (Expanded version) \
与 Ralf Laemmel 和 Keean Schupke 的合作研究。\
Proc. ACM SIGPLAN 2004 workshop on Haskell, pp. 96 - 107. \
#link("http://doi.acm.org/10.1145/1017472.1017488")[doi:10.1145/1017472.1017488] \
扩展版：CWI Technical report SEN-E0420, ISSN 1386-369X, CWI, Amsterdam, August 2004. \
`TypeEq` 在第 9 节中描述。

#link("https://okmij.org/ftp/Haskell/typecast.html")[TypeCast:] Type improvement constraint, local functional dependencies, and a type-level typecase（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）

后文“类型层面的类型内省、相等与匹配” \
不用重叠实例、还支持通配符的 `TypeEQ` 实现

#link("https://okmij.org/ftp/Haskell/types.html#de-typechecker")[Reversing Haskell typechecker: converting from `undefined` to defined]（已收入本文集的《Haskell 程序设计：引人入胜的类型》） \
TypeEqTotal（当时称为 TypeEq）作为函数关系的实现。见附带的文学式 Haskell 代码中“Equality predicate of type schemas”一节。

== TypeEq 的早期实现

引入 `TypeEq` 的 HList 论文描述了它的三种实现。为便于查阅，我们把这些描述概括如下。

`TypeEq` 的朴素实现通过枚举所有情形来规定这个谓词，如下所示。它无法扩展。

```haskell
         data HTrue;  data HFalse
         type family TypeEq x y :: *

         type instance TypeEq Bool Bool = HTrue

         type instance TypeEq Bool Char = HFalse
         type instance TypeEq Char Bool = HFalse
         type instance TypeEq Char Char = HTrue
```

更好的办法是把每个类型与一个唯一的、易于分析和比较的类型层面表示联系起来。例如，我们用一个辅助的单射类型函数 `TypeCode` 把每个类型映射为一个类型层面的自然数：

```haskell
         data Z;  data S n             -- Peano 数码

         type family TypeCode x :: *   -- 类型到 Nat

         type instance TypeCode ()   = Z
         type instance TypeCode Bool = S Z
         type instance TypeCode Char = S (S Z)
```

像 `Either t1 t2` 这样的复合类型可以类似地编码（例如用 Gödel 数）。于是 `TypeEq` 谓词可以泛型地定义，只用一个类型实例：

```haskell
         type family TypeEq x y :: *
         type instance TypeEq x y = TypeEqNat (TypeCode x) (TypeCode y)
```

我们假定有一个类型层面的函数 `TypeEqNat` 来比较 Peano 数码。要把一个新类型加入可比较类型的全域，我们只需添加一个 `TypeCode` 实例；`TypeEq` 的定义不受影响。这种办法确实可以扩展。不过我们仍然需要在各个模块和库之间手工协调 `TypeCode` 的分配，以确保唯一性。Gödel 数很大、不透明，分析起来也很麻烦。稍后我们会介绍一种更好的表示，它克服了这些缺点，还支持匹配。

`TypeEq` 的“最好的”实现只有三行代码，适用于#emph[所有]类型，无论是现有的还是将来声明的。在 HList 论文中，`TypeEq` 是作为函数关系（带函数依赖的多参数类型类）引入的。`TypeEq` 也可以定义为类型函数（用 GHC 的说法是“类型族”），就像我们刚才演示的那样。然而，下面这个最泛型的实现只能定义为函数关系，因为它依赖于重叠的实例。类型族不允许重叠，这是有充分理由的。

```haskell
         class  TypeEq x y b | x y -> b
         instance               TypeEq x x HTrue
         instance b ~ HFalse => TypeEq x y b
```

如果类型检查器能看出两个类型 `t1` 和 `t2` 相同，从而可以选择第一个 `TypeEq` 实例，那么约束 `TypeEq t1 t2 b` 就化简为 `b ~ HTrue`。#emph[否则] `TypeEq` 的第三个参数与 `HFalse` 合一。“否则”一词暴露了取补，即“默认情形”，而这正是重叠实例的核心。从这里已能初步看出重叠实例的用处，以及它与类型相等的关系。

== 按形状比较类型

许多实际问题需要这样的重载：对特定形状的类型另有特殊情形。例如，把向量空间实现为函数时，必须区分函数类型与其他的“标量”类型。我们需要一个操作来比较两个类型的顶层类型构造子，例如把 `Int->Bool` 与 `()->Char` 等同起来，因为两个类型有相同的顶层构造子 `(->)`。“把某种形状的类型与#emph[其他]类型区分开”，说的又是默认情形与特定例外。看来非用 `OverlappingInstances` 不可；可另一方面，这个扩展又可能用不上。在向量空间的例子中，标量乘向量的签名包括标量域的类型，它由向量空间唯一决定，或者说与向量空间相关联。可惜，关联数据类型不能与 `OverlappingInstances` 一起使用；就连函数依赖也有问题。

这里我们演示如何把基于 `OverlappingInstances` 的类型构造子相等与关联类型一起使用，从而解决这个问题。稍后我们会不借助 `OverlappingInstances` 重新实现类型形状比较。

这里的实现把类型形状比较归结为：对“规范化”后的类型应用前面定义的 `TypeEq`。规范化把复合类型中“无关紧要”的部分替换为 `()`，如下所示。（可惜，这个过程无法对所有元数泛型地定义，因为类型类有固定的 kind。）

```haskell
         class Normalize t r | t -> r

         instance (c ())   ~ r     => Normalize (c x) r
         instance (c () ()) ~ r    => Normalize (c x y) r
         instance (c () () ()) ~ r => Normalize (c x y z) r
         -- 为更高元数的类型构造子添加实例
         instance y ~ x => Normalize x y   -- 默认实例
```

最后一个实例兜住所有未被更特定的变换处理的类型。我们又一次借助了重叠的实例。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/ConEQ.hs")[`ConEQ.hs`]（2K） \
完整的 Haskell 代码，附例子 \
代码最初以 Re: topEq for types 为题发表在 Haskell-Cafe 邮件列表上，2006 年 11 月 20 日星期一 23:42:02 -0800 (PST)

#link("https://okmij.org/ftp/Haskell/NotAFunction.hs")[`NotAFunction.hs`]（4K） \
类型形状比较的一个应用：在把向量空间实现为函数空间时，区分函数类型与其他任何类型。这段代码演示了把函数关系 `TypeEq` 和 `Normalize` 与关联类型族混合使用。混合使用是可能的，但困难而冗长。这一困难促使我们寻求不用重叠实例的 `TypeEq` 实现。那样 `TypeEq` 就可以定义为类型函数了。

后文“类型层面的类型内省、相等与匹配” \
不用重叠实例重新实现类型匹配，包括函数式向量空间的例子。

Nicolas Frisby: topEq for types \
发表在 Haskell-Cafe 邮件列表上的一条消息，2006 年 11 月 16 日星期四 18:59:05 EST。这条消息说明了按形状比较类型的动机，并描述了一个解决方案。

#link("https://okmij.org/ftp/Haskell/typecast.html#is-function-type")[How to write an instance for not-a-function:]（已收入本文集的《类型改进约束、局部函数依赖与类型层面的 typecase》）一个较早的、特设的解决方案。

== 特殊情形与默认情形——重叠的特征

重叠的实例在实践中如此吸引人，是因为它们表达了一种常见的模式：给一组现有的重载函数添加一个特殊情形。我们用一个优化泛型库的实际例子来说明这种模式。这个例子展示了两个在实践中都有用的特性——重叠实例与关联数据类型——之间的冲突。我们给出一个变通办法。

2010 年 6 月，Ryan Newton 提出了优化 GMap 包的问题。这个包提供有穷映射表，接口统一，键可以是各种类型。GMap 模块定义了类型类 `GMapKey`，以及针对 `Int`、`Int32`、对、和、表等的优化实例。当键是对 `(Int16,Int16)` 时，值得把键打包成单个 `Int32` 值并使用 `GMap Int32` 实例，而不是使用对的一般的 `GMap (a,b)` 实例。要针对特定情形覆盖一般行为，重叠的实例是理想的手段。可惜，类 `GMapKey` 有关联数据类型，因而不允许重叠的实例。

我们演示一个笨拙的变通办法，它把重叠移到一个带函数依赖的辅助类型类中。这个类型类把键“分类”为不相交的子集，用重叠来区分特殊情形（可以打包成单个字的键）与默认情形。分类的结果由原来的 `GMapKey` 类处理。

稍后我们会不用 `OverlappingInstances` 重新实现这个例子；那时就不需要这个变通办法了。

=== 版本

当前版本为 2010 年 6 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/GMapSpec.hs")[`GMapSpec.hs`]（5K） \
完整的 Haskell 代码，附一个例子 \
代码最初以 Tricks with GMap -- question about conflicts w/ indexed type families 为题发表在 Haskell-Cafe 邮件列表上，2010 年 6 月 8 日星期二 19:24:33 -0700 (PDT)

#link("https://okmij.org/ftp/Haskell/TTypeable/GMapSpecT.hs")[`GMapSpecT.hs`]（6K） \
这个例子的无重叠实现，采用下文描述的方法。

== 对重叠实例的异议

有了 `OverlappingInstances`，GHC 让我们能给一组现有的重载函数添加一个特殊情形。给出一般情形和一组例外，确实很有用。本页的例子——以及 Hackage 上的更多例子——都支持这种编程方式，从而也支持重叠的实例。那它们为什么如此有争议呢？

重叠的实例之所以有争议，是因为它们身处一个矛盾之中。它们体现了“否定即失败”：只有当所有更特定的实例都无法匹配给定类型时，才为该类型选择一般的类型类实例。否定即失败预设了封闭世界，即一组固定的实例。然而，类型类是#emph[开放的]：用户可以随时在同一个或不同的模块中添加更多的实例。无限的特化确实是可能的，例如在下面这条无穷的多态类型链中：`a > [a] > [[a]] > [[[a]]] > ....`。编译一个模块时，GHC 无法知道在另一个也许尚未写出的模块中是否存在更特定的实例。然而，GHC 在编译模块中的（单态的）项时，可能不得不选择一个实例。放弃分离编译又不可行，于是 GHC 采用了各种启发式方法，偶尔会导致出人意料的结果。GHC 用户指南在讲重叠实例的一节中举了一个不相干（incoherence）的例子：程序的不同部分为同一类型选中了不同的实例。重叠实例与存在量化的相互作用是另一个灰色地带。如果类型类包括关联数据或类型，重叠就是不可靠的——不可靠到会出现段错误的程度。这对 `OverlappingInstances` 来说是不祥之兆。

由于重叠实例的实现基于启发式方法而不是可靠的理论，不同的实现有不同的行为。例如，Hugs 处理重叠的方式与 GHC 有微妙的不同；因此，HList 中基于重叠的类型相等谓词在 Hugs 中有时能用，有时不能。HList 在 Hugs 中几乎没有用处。

=== 参考文献

Simon Peyton-Jones: Fundeps and overlapping instances \
发表在 Haskell-Cafe 邮件列表上的一条消息，2010 年 7 月 7 日星期三 21:14:31 +0000 \
这条消息描述了许多令人头疼的重叠例子，包括重叠与关联类型一起使用时的不可靠性。

The Glorious Glasgow Haskell Compilation System User's Guide, Version 7.0.4. Section 7.6.3.4. Overlapping instances

== 类型层面的类型内省、相等与匹配

重叠的实例是可以避免的。这里我们不用 `OverlappingInstances` 重新实现类型相等和匹配。这些类型相等谓词随后让我们能在一般情形下去掉重叠。

可扩展的、无重叠的类型层面相等谓词，在本页前面回顾过的 HList 论文中已经描述过了。关键在于把每个类型与一个唯一的、易于分析和比较的类型层面表示联系起来。类型层面的数码就是这样一种表示，但它有两个缺点：难以实现匹配，以及确保表示唯一的手工过程很麻烦。我们现在描述一种表示，它克服了第一个缺点，并缓解了第二个缺点。Template Haskell 或 GHC 的一点支持可以自动确保表示的唯一性。

新的类型表示 `TYPEREP` 比 Gödel 数好用得多。它是 `Data.Typeable.TypeRep` 在类型层面的等价物，可以用下面的声明非正式地描述：

```haskell
         data TyCon_name -- 与每个（已登记的）类型构造子相关联的名字
         data LIST a  = NIL | a :/ LIST a
         data TYPEREP = TYPEREP (TyCon_name, LIST TYPEREP)
```

然而，`TYPEREP` 是一个#emph[类型层面的]数据结构。严格说来，我们需要数据 kind 来定义它。目前，上面的声明只作为指导。同样作为非正式的指导，我们为类型层面的函数写出 kind 签名。和普通函数的类型签名一样，kind 签名有助于理解。目前它们是非正式的，只能写在注释中。

为了比较类型构造子的名字，我们把它们单射地映射为某种易于比较的东西，例如自然数（`Data.Typeable` 也用了类似的技巧）：

```haskell
         -- TC_code :: TyCon_name -> NAT
         type family TC_code tycon :: *
```

全类型函数 `TREPEQ` 比较两个 `TYPEREP` 是否相等。这个函数以封闭形式一劳永逸地定义如下：

```haskell
         -- TYPEREP -> TYPEREP -> BOOL
         type family TREPEQ x y :: *

         type instance TREPEQ (tc1, targ1) (tc2, targ2) =
            AND (NatEq (TC_code tc1) (TC_code tc2))
            (TREPEQL targ1 targ2)

         -- LIST TYPEREP -> LIST TYPEREP -> BOOL
         type family TREPEQL xs ys :: *

         type instance TREPEQL NIL NIL      = HTrue
         type instance TREPEQL NIL (h :/ t) = HFalse
         type instance TREPEQL (h :/ t) NIL = HFalse
         type instance TREPEQL (h1 :/ t1) (h2 :/ t2) =
            AND (TREPEQ h1 h2) (TREPEQL t1 t2)
```

其中全函数 `NatEq :: NAT -> NAT -> BOOL` 比较两个类型层面的自然数。`TYPEREP` 支持匹配，即通配符，用类型 `ANY` 表示（它有一个特别的 `TC_code`，例如零）。类型函数 `TREPEQW :: TYPEREP -> TYPEREP -> BOOL` 是 `TREPEQ` 的变体，它在比较两个 `TYPEREP` 时假定 `ANY` 类型等于任何其他类型。类型层面的表成员谓词

```haskell
         -- ((*,*) -> BOOL) -> * -> LIST * -> BOOL
         type family Member f x l :: *
```

使用给定的元素相等谓词——规定为 `AC_TREPEQ`（用于相等）或 `AC_TREPEQW`（用于匹配）——检查某个元素是否出现在类型层面的表中。

单射类型函数 `TYPEOF :: * -> TYPEREP` 是 `Data.Typeable.typeOf` 的类似物，返回类型的表示。这个函数由实例定义。下面是其中几个：

```haskell
         data ANY              -- 通配符，用于匹配

         data TRN_any
         type instance TC_code TRN_any = Z       -- 专门留给 TRN_any
         type instance TYPEOF ANY = (TRN_any, NIL)

         data TRN_unit
         type instance TC_code TRN_unit = S Z
         type instance TYPEOF () = (TRN_unit, NIL)

         data TRN_maybe
         type instance TC_code TRN_maybe = S (S Z)
         type instance TYPEOF (Maybe a) = (TRN_maybe, (TYPEOF a) :/ NIL)

         data TRN_arrow
         type instance TC_code TRN_arrow = S (S (S Z))
         type instance TYPEOF (a -> b) = (TRN_arrow, (TYPEOF a) :/ (TYPEOF b) :/ NIL)
```

`TYPEOF` 和 `TC_code` 的实例很有规律，有望由 GHC 或类似的工具自动导出，就像导出 `Data.Typeable` 那样。目前，我们可以用 Template Haskell 为新的数据类型导出 `TYPEOF` 实例。例如，对于 `Foo :: *`，`$(tderive ''Foo)` 可能展开为类似这样的东西：

```haskell
         data TRN_package_name_module_name_Foo
         type instance TC_code TRN_package_name_module_name_Foo =
          <拼出 package_name_module_name_Foo 的很长的类型层面数码>
         type instance TYPEOF Foo = (TRN_package_name_module_name_Foo, NIL)
```

拼出完整类型构造子名字的长长的一进制数码显然不讨人喜欢。帮助就要来了：GHC 很快会支持高效的数值 kind 和类型层面的字符串。理想情况下，GHC 会像目前支持 `Data.Typeable` 那样支持 `TYPEREP` 和 `TYPEOF`——导出 `TYPEOF`，分配唯一的 `TC_code`，并高效地比较它们。

原则上，GHC 甚至可以把 ground type 的相等作为内建的类型层面函数来支持。然而，仅仅比较类型是否相等，不足以消除重叠的实例。我们需要在所有 kind 上比较类型，还需要匹配。`TYPEREP` 方法满足了所有这些需要。

总之，把类型具体化为其表示 `TYPEREP` 的单射类型函数 `TYPEOF`，带来了类型相等比较和匹配。用 Template Haskell 或其他类似手段自动导出 `TYPEOF` 实例，可以确保表示的唯一性。即将进入 GHC 的数值 kind 和字符串 kind 将大大提高类型层面比较的效率。

=== 版本

当前版本为 2011 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TTypeable/TTypeable.hs")[`TTypeable.hs`]（6K） \
TTypeable 库，定义了类型层面的表示 `TYPEREP`、类型层面的 `TypeOf`，以及用于比较和匹配的类型层面函数——还有一个用于类型层面高阶函数式编程的小库。这个库既不用重叠实例，也不用函数依赖。代码包括几个测试。

#link("https://okmij.org/ftp/Haskell/TTypeable/NotAFunctionT.hs")[`NotAFunctionT.hs`]（3K） \
类型匹配的一个例子：重新实现 NotAFunction.hs，这次不用重叠实例。

== 克服重叠

我们已经描述了避免重叠实例的类型比较与匹配库 TTypeable。结果表明，这个库让我们能彻底消除 `OverlappingInstances`。我们以一种有规律的、几乎机械的方式，把先前依赖重叠的代码改写为无重叠的代码。类型族和关联数据类型也因此有了可靠的重叠。新方法#emph[无需修改] GHC，也不影响 FC 演算或实例消解算法。它现在就能用。

我们仍然可以通过给出默认的一般实例和一组特殊情形来定义重载函数。`OverlappingInstances` 的矛盾得以避免，因为特殊情形的集合是封闭的。

我们的第一个例子是消除把表转换为字符串的重载函数中的重叠，其中有针对布尔值表和字符表的特殊情形：`[True,False]` 应当转换为字符串 `"10"`：

```haskell
         class ShowList a where
            showl :: [a] -> String

         -- 一般实例
         instance Show a => ShowList a where ...

         -- 特殊实例，针对特定类型的表
         instance ShowList Bool where ...
         instance ShowList Char where showl = id
```

为了消除重叠，我们把这个例子改写如下。我们依赖 TTypeable 库提供的类型内省 `TYPEOF` 和类型层面的表成员谓词 `Member`。

```haskell
         class ShowList a where
            showl :: [a] -> String

         -- 特殊情形的枚举
         type Special = TYPEOF Bool :/ TYPEOF Char :/ NIL

         -- 判别器
         instance (flag ~ (Member AC_TREPEQ (TYPEOF a) Special), ShowList' flag a)
            => ShowList a where
            showl = showl' (undefined::flag)

         -- 原来的类及其实例的复制品
         class ShowList' flag a where showl' :: flag -> [a] -> String

         -- 一般实例
         instance Show a => ShowList' HFalse a where ...

         -- 特殊实例，针对特定类型的表
         instance ShowList' HTrue Bool where ...
         instance ShowList' HTrue Char where showl' _ = id
```

唯一的 `ShowList` 实例检查所讨论的类型是否列在例外表 `Special` 中，从而在一般情形与特殊情形之间作出判别。类 `ShowList'` 及其实例是原来的 `ShowList` 的复制品，只是多了参数 `flag`，它消解了重叠。除去哑参数 `flag`，`ShowList` 成员的代码没有改变。`Special` 定义了特化的表。表的成员可以含有通配符 `ANY`，因此要从中特化的类型集合可能是无穷的——但它们的特化下界是固定的。添加新的特殊实例不需要修改现有的实例，但确实需要修改代码来扩充 `Special`，加入那些特殊类型的 `TYPEREP`。类型别名 `Special` 可以和其他配置参数一起放在单独的模块中。

一般地，假设我们声明了 `class C a`，它有 N 个特殊的、互不重叠的实例，以及一个兜底的 `instance C a`。为了消除重叠，我们定义一个辅助的 `class C' flag a`，它有 N 个特殊实例和一个兜底实例，全都不重叠，再定义一个类型层面的表 `Special`。原来的类 `C` 将只有一个负责分派的实例。因此我们的方法需要多一个类、多一个实例和一个类型层面的表。在更复杂的完全重叠的情形中

```haskell
         class C a
         instance C [Int]
         instance C [a]
         instance C a
```

`Special` 的成员包括通配符。在 `Special` 中搜索时，我们用匹配而不是简单的相等。其余的保持不变。

这种方法让我们能实现假想中的封闭类型实例。这样的扩展经常被提及——但 GHC 中并没有实现。实现它并非易事，需要改变实例消解算法。我们的方法#emph[现在]就提供了封闭类型族。

```haskell
         -- 假想的代码
         type instance F where
          F Int = Bool
          F a = [a]
```

下面是在现有的 GHC 7.0.4 中模拟这个带重叠的封闭类型族的完整代码。

```haskell
         type family F a :: *

         type instance F x = F' (TREPEQ (TYPEOF x) (TYPEOF Int)) x
         type family F' flag x
         type instance F' HTrue  x = Bool
         type instance F' HFalse x = [x]

         newtype W x = W (F x)
         w1 = W True  :: W Int
         w2 = W "abc" :: W Char
```

我们强调，`TREPEQ` 是以封闭形式一劳永逸地定义的全的相等比较谓词。

还有其他消除重叠实例的提议：封闭类型族、实例链、不相等约束。其中只有实例链得到了实现，而且是在一个实验性的类 Haskell 系统中。这些提议都没有在 GHC 中实现，也都不容易实现，需要对实例消解算法或 System FC 作重大修改，与其他特性的相互作用也不得而知。所有这些追求可靠重叠的提议，也都使特殊情形的集合成为封闭的，从而采用了封闭世界假设。

我们描述了一种改写过程，可以消除对 `OverlappingInstances` 的使用。它是目前唯一可用的实现可靠重叠的方式，无需修改类型检查器或其理论。我们主张废除重叠的实例，并声称这样做不会损失任何表达能力。

=== 版本

当前版本为 2011 年 10 月。

=== 参考文献

#link("https://okmij.org/ftp/Haskell/TTypeable/ShowList.hs")[`ShowList.hs`]（\<1K） \
#link("https://okmij.org/ftp/Haskell/TTypeable/ShowListNO.hs")[`ShowListNO.hs`]（2K） \
引言例子的完整代码，分别用重叠和不用重叠写成

#link("https://okmij.org/ftp/Haskell/TTypeable/ExampleD.hs")[`ExampleD.hs`]（4K） \
实现 David Mazières 提出的那个有挑战性的例子。这个例子似乎需要重叠的类型构造子实例，从而需要 `*->*` 类型的相等。

#link("https://okmij.org/ftp/Haskell/TTypeable/GMapSpecT.hs")[`GMapSpecT.hs`]（6K） \
给一个现有的重载函数库添加特殊情形：重新实现例子 GMapSpec.hs，这次不用重叠实例。

这里描述的类型相等与消除重叠的新方法，最初于 2011 年 6–8 月在 Haskell' 邮件列表上讨论。
