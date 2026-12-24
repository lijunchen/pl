#import "../common.typ": *

= Haskell 中半透明的 applicative 函子 <oleg-translucent-functor>

#note[原文：#link("https://okmij.org/ftp/Haskell/TranslucentAppFunctor.lhs")[Applicative translucent functors in Haskell]，2004 年 8 月 27 日发布在 Haskell 邮件列表上，2010 年 7 月加上 LANGUAGE 编用并更正了链接。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#translucent-functor")[Translucent applicative functors]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

ML 以其精巧的高阶模块系统著称，Dreyer–Crary–Harper 语言是这个系统的形式化。几个月前，单中杰给出了把这门语言完整地翻译到 System F#sub[ω] 的方法：

#link("http://www.cs.rutgers.edu/~ccshan/xlate/xlate.pdf")

单中杰的结论是，以 F#sub[ω] 为基础的语言，例如带有常见扩展的 Haskell，已经支持高阶的模块化程序设计。事实上，他的论文就给出了 ML 中最复杂、最有意思的模块表达式，即半透明的 applicative 函子的 Haskell 翻译样例。用类型兼容的参数对这种函子作几次实例化，得到的结果也是类型兼容的；而函子又把表示的细节藏在牢不可破的抽象屏障后面。

为了简化形式分析，Dreyer–Crary–Harper 语言和 System F#sub[ω] 的语法都有意弄得十分贫乏。因此，#emph[照字面]使用单中杰论文的结果，可能略嫌累赘。本文试图用地道的 Haskell，充分利用类型类，来诠释单中杰的部分结果。我们还将说明，类型共享约束可以用能够扩展到大程序的方式来表达，因此整个翻译是实际可用的。这样，在今天的 Haskell 中就能享用精巧的、一等的高阶模块系统。不需要新的扩展；而且，就连不可判定的实例也没有用到，更不用说重叠的实例了。本文受到单中杰论文的启发，并从与他的几次交谈中获益良多。

贯穿全文的例子是多态的集合，它以元素比较函数为参数，是单中杰论文中例子的扩充。模块表达式使用 OCaml 的语法，依我之见，它更清楚一点。我们稍稍滥用术语，用“模块”一词也指 ML 所说的“结构”。

本文既是文学式的 Haskell 代码，也是文学式的 OCaml 代码。原文可以原样装入 GHCi 或 `Hugs -98`；要得到 OCaml 代码，请用 `sed -n -e '/^}/ s/^} //p'` 过滤原文。#footnote[译注　原文中 Haskell 代码行以 `>` 开头，OCaml 代码行以 `}` 开头。译文去掉了这些行首标记。]

```haskell
{-# LANGUAGE Rank2Types, ExistentialQuantification, ScopedTypeVariables #-}
{-# LANGUAGE MultiParamTypeClasses, FlexibleInstances #-}
{-# LANGUAGE FunctionalDependencies #-}
module TranslucentAppFunctor where
```

== 接口 SET 与计划

本文的目标，是得到下面这个 SET 接口的实现：

```ocaml
module type SET = sig
  type element
  type set
  val empty  : set
  val add    : element -> set -> set
  val member : element -> set -> bool
end;;
```

这是 OCaml 对一种汇集的类型的声明，汇集由两个类型声明和三个值声明组成。这样的汇集称为结构（滥用术语时也称为模块），它们的类型称为签名。对 OCaml 模块语言的简明描述见

#link("http://caml.inria.fr/pub/docs/manual-ocaml/manual004.html")

应当指出，类型 `element` 和 `set` 是抽象的，相应的类型声明右边是空的。在 ML 中，单冒号加上类型标注，双冒号是列表构造子；在 Haskell 中恰好相反。Haskell 中对应的 SET 签名是大家熟知的：

```haskell
class SET element set | set -> element where
    empty  :: set
    add    :: element -> set -> set
    member :: element -> set -> Bool
```

我们将构建 SET 的一个以元素比较函数为参数的实现。比较函数的接口由它自己的签名 ORD 来描述。我们将定义 ORD 的两个不同的实例，再用这两个实例来实例化 SET 函子。为了使游戏更有意思，ORD 接口的实现本身又以接口 ENUM 为参数，后者把全序域中的元素映射为整数，比较函数就利用这个映射来导出元素的比较。所以，我们的计划是：

- 引入接口 ENUM；
- 定义 ENUM 接口的两个实现；
- 引入两个不同的 `ENUM->ORD` 透明函子；
- 实例化这两个函子，得到 ORD 接口的四个实现；
- 引入半透明的 `ORD->SET` applicative 函子；
- 实例化它，得到 SET 的不同实现；
- 运行几个测试，展示函子的 applicative 性质和抽象屏障。

== ENUM 及其实现

从 ENUM 接口开始：

```ocaml
module type ENUM = sig
  type e
  val fromEnum: e -> int
end;;
```

再给出它的两个实现。其中一个是

```ocaml
module IntEnum : (ENUM with type e = int) = struct
  type e = int
  let fromEnum x = x
end;;
```

我们写了一个模块表达式，即由一个类型定义和一个（函数）值定义组成的汇集，并且把它的显式类型 ENUM 告诉编译器。`with` 后面的内容是类型共享约束：`IntEnum` 的类型是 ENUM，而且其中的类型 `ENUM.e` 就是 `int`。显式的类型标注可以省去：

```ocaml
module CharEnum = struct
  type e = char
  let fromEnum x = Char.code x
end;;
```

对应的 Haskell 代码是〈空〉。的确，Haskell 标准的类型类 `Enum` 就能满足我们的需要。类声明起签名声明的作用，实例则提供实现。它们全都在 Prelude 中，所以这里什么也不用写。

也许有人会问：如果我想要几个对应于同一类型的实例，怎么办？Haskell 中怎样做到这一点？请往下读。

== ORD：以 ENUM 为参数的比较

我们用 ENUM 模块来构建元素比较函数，也就是具有下面这个签名的模块：

```ocaml
module type ORD = sig
  type el
  val compr: el -> el -> bool
end;;
```

接口包括类型 `el` 和比较函数这个值。我们的比较函数其实是相等谓词，但对这里的目的来说足够了；本文并不是讨论集合的高效实现的。我们答应过构建 ORD 的两个实现，它们都以 ENUM 为参数。第一个实现是：

```ocaml
module Ord_LR(Elt: ENUM) : (ORD with type el = Elt.e) = struct
  type el = Elt.e
  let compr x y = (Elt.fromEnum x) = (Elt.fromEnum y)
end;;
```

类型共享约束变得更有意思了：函子 `Ord_LR`（从模块到模块的映射）的结果，是具有签名 ORD 的模块，它的类型 `el` 没有明确规定，仍然是抽象的；然而又约束这个类型与参数 ENUM 模块的元素类型相同，不管后者碰巧是什么。另一个函子是：

```ocaml
module Ord_LE(Elt: ENUM) = struct
  type el = Elt.e
  let compr x y = ((Elt.fromEnum x) mod 2) = ((Elt.fromEnum y) mod 2)
end;;
```

现在，ML 代码给出了 ORD 的两个不同的实现，两者的元素类型可以相同。Haskell 中怎样做到这一点？非常简单：引入一个用来区分的标签类型。

```haskell
class ORD label elem where
    compr:: label -> elem -> elem -> Bool
```

`Ord_LR` 和 `Ord_LE` 翻译成下面的 Haskell 代码：

```haskell
-- 标签
data LR = LR
data LE = LE

instance Enum a => ORD LR a where
    compr _ a b = fromEnum a == fromEnum b
instance Enum a => ORD LE a where
    compr _ a b = even (fromEnum a) == even (fromEnum b)
```

和前面一样，类声明对应于 ML 的签名，实例对应于签名的实现。上面两个 Haskell 实例其实是以 `Enum` 为参数的参数化实现，也就是函子。类型共享约束 `ENUM.e = ORD.el` 的表达方式，是在实例声明中使用同一个类型变量 `a`。由此可以看出，ML 的抽象类型对应于类型变量（这里是未实例化的类型变量），而类型共享就用共享类型变量的名字来表达。

== 目标：ORD->SET 函子

我们的目标，即 `ORD->SET` 函子，是这样的：

```ocaml
module SETF(Elt: ORD) : (SET with type element = Elt.el) = struct
  type element = Elt.el
  type set = element list
  let empty = []
  let member element set = List.fold_left
      (fun seed e -> Elt.compr element e || seed) false set
  let add element set = if member element set then set else (element::set)
end;;
```

回想一下，签名 SET 有两个抽象类型：`element` 和 `set`。类型共享约束使前者与 `ORD.el` 相同，而类型 `SET.set` 仍然是抽象的。OCaml 为 `SETF` 推断出的完整类型是

```ocaml
module SETF :
  functor (Elt : ORD) ->
    sig
      type element = Elt.el
      and set
      val empty : set
      val add : element -> set -> set
      val member : element -> set -> bool
    end
```

虽然函子的实现用 `element list` 作为类型 `set`，但在函子的结果中，`set` 仍然是抽象的。`set` 的确切实现藏在抽象屏障后面。因此，函子 `SETF` 是半透明的：用户（如果能看见 `ORD.el`，就）能看见 `SET.element`，但 `SET.set` 是隐藏的。函子 `SETF` 又是 applicative 的：如果 `Ord1 == Ord2`，那么 `SETF(Ord1) == SETF(Ord2)`。把 applicative 函子应用于类型兼容的参数，得到类型兼容的结果。在考虑 Haskell 的实现之前，先来说明这一点。

```ocaml
module Set1 = SETF(Ord_LR(IntEnum));;
module Set2 = SETF(Ord_LR(IntEnum));;
```

我们用 ORD 来实例化 `SETF`，而 ORD 又用 `IntEnum` 来实例化，从而创建了两个集合模块。这里有嵌套的函子应用。两个函子都是 applicative 的，所以 `Set1` 和 `Set2` 类型兼容。也就是说，可以自由地把 `Set1` 的方法用于 `Set2`，反之亦然：

```ocaml
let s1 = Set1.add 1 Set1.empty;;
let s2 = Set2.add 2 s1;;
let r1 = Set1.member 1 s2;;
```

集合 `s1` 是由模块 `Set1` 创建的，我们却用 `Set2.add` 往其中加入更多元素；然后又让 `Set1.member` 检查元素是否属于所得的集合。

当然，如果把函子应用于类型不兼容的模块，结果也就不是类型兼容的。给定

```ocaml
module Set3 = SETF(Ord_LE(IntEnum));;
let s3 = Set3.add 3 Set3.empty;;
```

试图求值

```ocaml
  let r2 = Set1.member 3 s3;;
                         ^^
This expression has type Set3.set = SETF(Ord_LE(IntEnum)).set
but is here used with type Set1.set = SETF(Ord_LR(IntEnum)).set
```

会导致类型错误。下面也一样：

```ocaml
module Set4 = SETF(Ord_LE(CharEnum));;
let s4 = Set4.add 'a' (Set4.add 'b' Set4.empty);;
let r4 = Set4.member 'c' s4;;

       let rw = Set1.add 1 Set4.empty;;
                           ^^^^^^^^^^
     This expression has type Set4.set = SETF(Ord_LE(CharEnum)).set
     but is here used with type Set1.set = SETF(Ord_LR(IntEnum)).set
```

错误消息本身就值得注意。它说，类型 `SETF(Ord_LR(IntEnum)).set` 不同于 `SETF(Ord_LE(IntEnum)).set`，也不同于类型 `SETF(Ord_LE(CharEnum)).set`。然而，两次应用 `SETF(Ord_LR(IntEnum))` 所产生的 `SETF(Ord_LR(IntEnum)).set` 却是相同的。不过，`set` 本身仍然是抽象的。的确，如果试图突破屏障，把 `set` 当作列表来访问（从操作上说它就是列表），就会得到类型错误：

```ocaml
  List.length Set1.empty;;
              ^^^^^^^^^^
This expression has type Set1.set = SETF(Ord_LR(IntEnum)).set
but is here used with type 'a list
```

== Haskell 的实现

在 Haskell 中，怎样实现这样一个既 applicative 又半透明的函子？正如单中杰所指出的，我们需要高秩类型和 Skolem 化。

首先引入一个辅助类，它以一个高秩#footnote[译注　原文作 higher-ranked。这里的 `r` 其实是高阶 kind（`* -> * -> *`）的类型参数。下文的“高秩类型变量”也是如此。]的类型为参数：

```haskell
class SETE r where
    lempty ::  r l elem
    ladd   :: (ORD l elem) => elem -> r l elem -> r l elem
    lmember:: (ORD l elem) => elem -> r l elem -> Bool
```

这个类描述一个透明函子的签名：注意它以 ORD 为参数。现在必须宣称，把 SETE 应用于 ORD“模块”的结果是 SET。用 Haskell 的话说，必须使“应用”SETE 的结果成为类 SET 的实例：

```haskell
newtype SetESet a = SetESet a
instance (SETE setlabel, ORD ordlabel element) =>
    SET element (SetESet (setlabel ordlabel element)) where
  empty = SetESet $ lempty
  add e (SetESet s) = SetESet $ ladd e s
  member e (SetESet s)  = lmember e s
```

这显然是样板代码，可以指望它最终能自动产生。值得指出共享约束：集合的 `element` 类型与 ORD 的元素类型相同，这个事实在这里的表达方式，就是在两处使用同一个类型变量 `element`。所以，ML 的类型共享约束，在 Haskell 中用共享名字来表达。

现在需要把 `set` 类型隐藏起来，同时又确保不隐藏元素类型：

```haskell
data SETFE = forall f. SETE f => SETFE (forall a b. (SetESet (f a b)))
```

和前面一样，ML 的抽象类型对应于 Haskell 的类型变量，只是这里它是显式量化的类型变量。存在量化提供了牢不可破的抽象屏障。单中杰在论文中一再强调，这里的洞见是 Skolem 化：要在存在量词#emph[之下]作全称量化，就需要它。为此，我们需要高秩类型。

我们还没有给出函子 SETE 的实现：

```haskell
newtype SLE l e = SLE [e]

instance SETE SLE where
    lempty = SLE []
    ladd e s@(SLE set) = if lmember e s then s else SLE$ e:set
    lmember e (SLE set::SLE l e) =
             not (null (filter (compr (undefined::l) e) set))
```

下面就是那个 applicative 函子：

```haskell
setfe = SETFE (SetESet(lempty::SLE l e))
```

必须强调，它是普通的 Haskell 值。所以，我们得到的不仅是高阶的模块系统，而且是一等的模块系统。

只需再引入一种办法来恰当地实例化函子，

```haskell
inst:: w (f a b) -> a -> b -> w (f a b)
inst f a b = f
```

就可以看例子了：

```haskell
testf = case setfe of
  (SETFE fs) -> let set1_empty = inst fs LR (undefined::Int)
                    s1  = add 1 (add 0 set1_empty)
                    rm1  = member 2 s1
```

再用同样的参数，即 `LR` 和 `Int`，把函子实例化一次：

```haskell
set2_empty = inst fs LR (undefined::Int)
set2_add e s = add e (s `asTypeOf` set2_empty)
set1_member e s = member e (s `asTypeOf` set1_empty)
s2 = set2_add 3 s1
r1 = set1_member 1 s2
```

我们看到了 applicative 性质：用类型兼容的参数对函子作的两次实例化是类型兼容的，`set1_empty` 与 `set2_empty` 具有相同的类型。当然，如果用类型不兼容的参数来实例化函子，结果就不是类型兼容的：

```haskell
set3_empty = inst fs LE (undefined::Int)
s3  = add 1 (add 0 set3_empty)
r3  = member 2 s3
-- rw1 = set1_member 3 s3
```

如果取消最后一行的注释，就会得到类型错误。Hugs 的错误消息特别能说明问题：

```
ERROR - Type error in application
*** Expression     : set1_member 3 s3
*** Term           : s3
*** Type           : SetESet (_3 LE Int)
*** Does not match : SetESet (_3 LR Int)
```

不妨与前面引用的相应的 OCaml 消息作一比较。注意，指明集合具体实现的那个类型是抽象的，在这里打印为 `_3`。我们无法知道自己在使用集合的哪一个实现。

```haskell
set4_empty = inst fs LE 'x'
s4  = add  'a' (add 'b' set4_empty)
r4  = member 'c' s4
-- rw2  = set1_member 'a' s4
```

同样，如果试图突破抽象屏障，如下面的语句，就只会得到类型错误。

```haskell
    -- rw3 = null x where (SetESet x) = set1_empty

in (rm1,r1,r3,r4)
```

这个例子说明，Haskell 已经有了与核心语言融为一体的高阶模块语言，模块检查就是通常的类型检查的一部分。

== 翻译的要点

- ML 的签名对应于 Haskell 的类型类，签名的实现对应于实例。
- ML 中的抽象类型，对应于 Haskell 中未实例化的或显式量化的类型变量。
- 类型共享通过共享类型变量的名字来表达。
- 函子（的签名或结构）对应于带有类型类约束的 Haskell（类声明或实例）。
- 函子的参数通过类型来表达；需要更细致的区分时，再加上标签。
- 函子应用就是根据手头的类型和附加的标签来选取实例。
- OCaml 的签名归属操作，即把模块或函子的结果转换成所要的签名并隐藏多余的部分，有时需要额外的加标记、去标记的技巧（参见 `SetESet`）。这种标记用 newtype 来做，它只是语法上的，没有任何运行时效果。
- 信息隐藏（用 ML 的话说是“密封”）通过存在量化来实现。为了得到 applicative 性质，我们对高秩类型变量（真正的 Skolem 函数）作量化。
