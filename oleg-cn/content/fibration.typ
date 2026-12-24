#import "../common.typ": *

= 按名字共享类型：避免类型参数的指数爆炸 <oleg-fibration>

#note[原文：#link("https://okmij.org/ftp/Haskell/Fibration.lhs")[Applicative translucent functors in Haskell]，作者为单中杰和 Oleg Kiselyov，由单中杰于 2004 年 9 月 13 日发布在 Haskell 邮件列表上，后来加上了 LANGUAGE 编用。它是《Haskell 中半透明的 applicative 函子》一文引起的讨论中的一封邮件。索引页条目见 #link("https://okmij.org/ftp/Haskell/types.html#fibration")[ML-style modules with type sharing by name]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）。]

Simon Peyton-Jones 写道：

#quote(block: true)[ML 的正统观点说，必须按名字而不是按位置来给出共享约束。如果每个模块都得以自己可能想要共享的每个类型为参数，模块的类型参数就可能多得惊人，按位置来匹配它们是不稳健的。我想，从程序设计的角度看，这会是主要的批评。至于实际上会有多大的困难，我没有经验。]

Tomasz Zielonka 写道：

#quote(block: true)[给类型构造子加上具名的字段怎么样？就像 Haskell 的记录，不过是在类型层面。看来是个好玩的扩展 ;)]

ML 式模块系统的拥护者，强调“用规约来共享”（又名“纤维化”）优于“用构造来共享”（又名“参数化”）（MacQueen 1986；Pierce 2000；Harper 和 Pierce 2003）。在我们把 ML 式模块翻译到 System F#sub[ω] 和 Haskell 的语境中，正如 Simon Peyton-Jones 所指出的，用规约来共享，是按名字给出类型相等约束；用构造来共享，则是按位置给出类型相等约束。Harper 和 Pierce（2003；Pierce 2000）举出了一些模块化程序设计的例子，其中后一种做法会导致参数的数目呈指数增长，处理起来至少可以说是很笨拙的。常有人建议引入类型层面的记录来解决这个问题（Jones 1995、1996；Shao 1999a,b；Shan 2004；本讨论中的 Tomasz Zielonka）。

在本文中，我们（Oleg Kiselyov 和单中杰）把 Harper 和 Pierce 的例子翻译成 Haskell，只使用最常见的 Haskell 扩展，就能按名字给出类型相等约束，避免指数爆炸。这个练习表明，类型层面的记录虽然可能带来方便，但要表达用规约来共享，它们也许并不是严格必需的。下面将看到，Haskell 编译器能合一类型表达式，绑定类型变量，利用这一点，的确可以“按名字”引用类型参数。这种技术也许可以推广，用来编码所有用规约来共享的情形。希望本文有助于澄清两种共享风格之间的差别，并把 ML 的正统与 Haskell 的正统联系起来。

== 类型变量的指数爆炸

首先演示类型变量的指数爆炸。为了使模块表达式的 Haskell 翻译更清楚，我们仍然并行地使用 OCaml 和 Haskell。后面将说明，在 OCaml 中怎样防止指数爆炸，又怎样把那种解法翻译成 Haskell。本文同样既是文学式的 OCaml 代码，也是文学式的 Haskell 代码。原文可以原样装入 GHCi 或 `Hugs -98`；要得到 OCaml 代码，请用 `sed -n -e '/^}/ s/^} //p'` 过滤原文。#footnote[译注　原文中 Haskell 代码行以 `>` 开头，OCaml 代码行以 `}` 开头。译文去掉了这些行首标记。]

```haskell
{-# LANGUAGE MultiParamTypeClasses, FlexibleInstances #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE FunctionalDependencies #-}
{-# LANGUAGE UndecidableInstances #-}
module Fibration where
```

（本文最后得到的解法，并不需要上面的 `UndecidableInstances`。）

考虑具有下列接口（用 ML 的话说，就是签名）的模块：

```ocaml
module type FN = sig
  type a
  type b
  val app  : a -> b
end
```

这就是普通函数的接口。可以把它想象成编译器的一个阶段，或网络协议栈的一层，把一种中间语言或表示（类型 `a`）翻译成另一种（类型 `b`）。下面是具有该签名的两个样例模块：

```ocaml
module TIF = struct
  type a = int
  type b = float
  let  app x = float_of_int x
end

module TFI = struct
  type a = float
  type b = int
  let  app x = truncate x + 1
end
```

在 Haskell 翻译中，签名对应于类型类，实现（结构，又名模块）对应于实例：

```haskell
class NFN a b where
    napp:: a -> b

instance NFN Integer Float where
    napp x = fromInteger x

instance NFN Float Integer where
    napp x = truncate x + 1
```

现在写一个模块，表示两个 `FN` 函数的复合 `appr . appl`，其中 `appl: al->bl`，`appr: ar->br`。复合要有意义，`appl` 的结果类型就必须是 `appr` 的参数类型：`bl = ar`（我们称之为中间类型 `t`）。再假设我们希望把这个中间类型显露出来（例如为了查看，为了消解重载，为了分别调用两个中间函数，等等）。这样就得到下面的接口：

```ocaml
module type NFN1 = sig
  type a1
  type t
  type b1
  val  app1 : a1 -> b1
end
```

用 Haskell 则是

```haskell
class NFN1 a t b where
    napp1:: t -> a -> b
```

注意，在 Haskell 中确实需要中间结果的类型，才能消解重载，正确地选取实例。

对两个具有签名 `FN` 的模块作复合，由下面的透明函子来计算：

```ocaml
module NFn1(L: FN)(R: (FN with type a = L.b)) = struct
  type a1 = L.a
  type t  = L.b
  type b1 = R.b
  let  app1 x = R.app (L.app x)
end
```

它接受两个具有签名 `FN` 的模块，标为 `L` 和 `R`。应当注意其中的#emph[共享约束]：模块 `R` 的类型 `a` 必须与模块 `L` 的类型 `b` 相同。`NFn1` 的结果是具有签名 `NFN1` 的模块。

下面是使用该模块的例子：

```ocaml
module TIFI = NFn1(TIF)(TFI)
let test_tifi = TIFI.app1 7;; (* 8 *)
```

在 Haskell 中，函子对应于带约束的实例，约束则对应于参数的签名。共享通过共享类型变量的名字来表达：

```haskell
instance (NFN a t, NFN t b) => NFN1 a t b where
    napp1 t x = napp (napp x `asTypeOf` t)

test_nfn1::Integer
test_nfn1 = napp1 (undefined::Float) (7::Integer) -- 8
```

假设又希望复合两个 `NFN1` 模块，并且仍然希望露出所有的中间类型：

```ocaml
module type NFN2 = sig
  type a2
  type tl type t type tr
  type b2
  val  app2 : a2 -> b2
end

module NFn2(L: NFN1)(R: (NFN1 with type a1 = L.b1)) = struct
  type a2 = L.a1
  type tl = L.t
  type t  = L.b1
  type tr = R.t
  type b2 = R.b1
  let  app2 x = R.app1 (L.app1 x)
end
```

应当再次注意，函子 `NFn2` 导入两个具有签名 `NFN1` 的模块，并再导出它们的类型；为避免歧义，先给这些类型重新命名，并施加共享约束 `R.a1 = L.b1`。

用 Haskell 则是：

```haskell
class NFN2 a tl t tr b where
    napp2:: (tl,t,tr) -> a -> b

instance (NFN1 a tl t, NFN1 t tr b) => NFN2 a tl t tr b where
    napp2 (tl,t,tr) x = napp1 tr $ ((napp1 tl x) `asTypeOf` t)
```

还可以再来一次：

```ocaml
module type NFN3 = sig
  type a3
  type tl type t type tr
  type b3
  val  app3 : a3 -> b3
end

module NFn3(L: NFN2)(R: (NFN2 with type a2 = L.b2)) = struct
  type a3  = L.a2
  type tll = L.tl
  type tl  = L.t
  type trl = L.tr
  type t   = L.b2
  type tlr = R.tl
  type tr  = R.t
  type trr = R.tr
  type b3  = R.b2
  let  app3 x = R.app2 (L.app2 x)
end
```

用 Haskell 则是：

```haskell
class NFN3 a tll tl tlr t trl tr trr b where
    napp3:: ((tll,tl,tlr),t,(trl,tr,trr)) -> a -> b

instance (NFN2 a tll tl tlr t, NFN2 t trl tr trr b)
    => NFN3 a tll tl tlr t trl tr trr b where
    napp3 (tl,t,tr) x = napp2 tr $ ((napp2 tl x) `asTypeOf` t)
```

下面是用法的例子：

```ocaml
module TII = struct
  type a = int
  type b = int
  let  app x = x + 2
end

module NM1 = NFn1(TII)(TII)
module NM2 = NFn2(NM1)(NM1)
module NM3 = NFn3(NM2)(NM2)
let test_nm3 = NM3.app3 5;;  (* 21 *)
```

```haskell
instance NFN Integer Integer where
    napp x = x + 2

test_nfn3:: Integer
test_nfn3 = let i = undefined::Integer
                i3 = (i,i,i)
            in  napp3 (i3,i,i3) (5::Integer) -- 21
```

类型变量的指数爆炸显而易见。项表达式、模块表达式和共享约束全都是“线性”的。也就是说，如果想定义下一层复合 `NFN4`，就写一个类似于 `NFn3` 的表达式，不计类型变量，它的大小（按字符数算）大致相同。只有看到类型变量时，才会看见爆炸。要是能神奇地说：导入模块 `NFNn` 作为 `L`，导入模块 `NFNn` 作为 `R`，确保 `L.bn = R.an`，再导出其余的一切，就能克服爆炸。唉，我们不能“成批地”处理一个结构的类型变量。要再导出它们，就必须一一列举。

在 Haskell 中，爆炸特别明显，因为我们按位置而不是按名字来引用类的类型参数。如果想写下一层复合，比如 `NFN4`，我们需要的仅仅是 `NFN3` 的第一个类型变量和最后一个类型变量。唉，我们却必须列举出中间所有的类型变量。

== OCaml 的解法

原来，无论在 OCaml 中还是在 Haskell 中，我们都#emph[可以]“成批地”引用模块的类型变量。为此，引入一种更有结构的表示：

```ocaml
module type FN1 = sig
  type a  type b  type t
  module ML : (FN with type a = a and type b = t)
  module MR : (FN with type b = b and type a = t)
  val  app : a -> b
end

module Fn1(L: FN)(R: (FN with type a = L.b)) = struct
  type a = L.a   type b = R.b   type t = L.b
  module ML = L  module MR = R
  let  app x = R.app (L.app x)
end

module type FN2 = sig
  type a  type b  type t
  module ML : (FN1 with type a = a and type b = t)
  module MR : (FN1 with type b = b and type a = t)
  val  app : a -> b
end

module Fn2(L: FN1)(R: (FN1 with type a = L.b)) = struct
  type a = L.a   type b = R.b   type t = L.b
  module ML = L  module MR = R
  let  app x = R.app (L.app x)
end
```

复合的两半，其细节都收存在子模块 `ML` 和 `MR` 中。我们避免了 OCaml 中的爆炸，因为，比如说上面 `NFN2` 中的类型 `tl`，在 `FN2` 中就可以改称为 `ML.t`。我们可以构建一条函数链，而所用源代码的大小只是链长的对数。

为了说明，再把链延长一次，并给出一个例子：

```ocaml
module type FN3 = sig
  type a  type b  type t
  module ML : (FN2 with type a = a and type b = t)
  module MR : (FN2 with type b = b and type a = t)
  val  app : a -> b
end

module Fn3(L: FN2)(R: (FN2 with type a = L.b)) = struct
  type a = L.a   type b = R.b   type t = L.b
  module ML = L  module MR = R
  let  app x = R.app (L.app x)
end

module M1 = Fn1(TIF)(TFI)
module M2 = Fn2(M1)(M1)
module M3 = Fn3(M2)(M2)
let test_m3 = M3.app 5;; (* 9 *)
```

== Haskell 的解法

借助 Haskell 的类型类，也可以把模块的详细类型信息收存起来。

首先重新定义表示签名 `FN` 的类，让它多接受一个类型参数：

```haskell
class FN s a b | s -> a, s -> b where
    app::  s -> a -> b
```

参数 `s` 是“标签”，唯一地标识类 `FN` 的一个实例；换句话说，标签 `s` 代表一个具有签名 `FN` 的模块。标签是模块的“代理”。下面是这种模块的几个例子：

```haskell
instance FN (Integer->Float) Integer Float  where
     app _ x = fromInteger x

instance FN (Float->Integer) Float Integer  where
     app _ x = truncate x + 1

instance FN (Integer->Integer) Integer Integer where
    app _ x = x + 2

data L = L
instance FN L Integer Integer where
    app _ x = x + 2
```

最后一个例子使用了“人造的”标签 `L`。现在本可以写出把 `FN` “复合”一次的签名和函子 `FN1`，把 `FN` 复合两次的签名 `FN2` 和相应的函子，等等。不过，因为在 Haskell 中实例可以引用自身，我们可以创建一个递归的函子和签名：

```haskell
instance (FN u a t, FN v t b) => FN (u,v) a b where
    app s = app (snd s) . app (fst s)
```

上面的 `FN` 实例，把旧的类 `NFN1`、`NFN2`、`NFN3` 等等全都包括在同一个 `FN` 类之下：

```haskell
fn'1 = undefined :: (Integer->Float, Float->Integer)
fn'2 = (fn'1, fn'1)
fn'3 = (fn'2, fn'2)
test_fn' = app fn'3 5 -- 9
```

如果 `fn'1` 是 2 个阶段的编译器，那么 `fn'2` 就是 4 个阶段的编译器，`fn'3` 是 8 个阶段的。上面 `fn'1`、`fn'2`、`fn'3` 的类型呈指数增长，正如上面 OCaml 的签名 `FN2` 完全展开之后，大小是 `FN1` 的两倍一样。但是，OCaml 中的签名定义和 Haskell 中的类型同义词，都能避免源代码爆炸。

这些复合模块的细节虽然收存起来，却并没有隐藏。的确，标签唯一地确定模块。我们可以查看标签或它的类型，找出其中的子标签，它们唯一地描述了中间的模块及其内部的类型。例如，下面这个 Haskell 函数，运行像 `fn'3` 那样的 8 阶段编译器的前 3 个阶段：

```haskell
stages123of8 ~((s12,(s3,s4)),s5678)
    = app s3 . app s12
```

推断出的 `stages123of8` 的类型是

```haskell
*Fibration> :t stages123of8
stages123of8 :: forall b a s5678 s4 s3 s12 b1.
                (FN s12 a b1, FN s3 b1 b) =>
                ((s12, (s3, s4)), s5678) -> a -> b
```

这里的 `((s12,(s3,s4)),s5678)` 是用来标识模块的（换句话说，用来消解重载的）虚设的类型参数。注意，上面的项和类型只提到模块中真正用到的部分，而没有提到比如 `s5678` 那种指数大小的细节。这样就避免了指数爆炸，实现了用规约来共享。

```haskell
test_stagem3 = stages123of8 fn'3 5
```

```haskell
*Fibration> :t test_stagem3
test_stagem3 :: Float
*Fibration> test_stagem3
6.0
```

应当指出，我们确实访问了 `fn'3` 中的中间类型：整个编译器 `app fn'3` 虽然把 `Integer` 映射到 `Integer`，前三个阶段却把 `Integer` 映射到中间类型 `Float`。我们充分利用了 Haskell 编译器的模式匹配，即把一个类型表达式与另一个合一，并绑定类型变量。

== 参考文献

Robert Harper, and Benjamin C. Pierce. 2003. Design issues in advanced module systems. In Advanced topics in types and programming languages, ed. Benjamin C. Pierce. Cambridge: MIT Press. Draft manuscript.

Mark P. Jones. 1995. From Hindley-Milner types to first-class structures. In Proceedings of the Haskell workshop, ed. Paul Hudak. Tech. Rep. YALEU/DCS/RR-1075, New Haven: Department of Computer Science, Yale University. \
#link("http://www.cse.ogi.edu/~mpj/pubs/haskwork95.pdf")

Mark P. Jones. 1996. Using parameterized signatures to express modular structure. In POPL '96, 68-78. New York: ACM Press. \
#link("http://www.cse.ogi.edu/~mpj/pubs/paramsig.html")

David B. MacQueen. 1986. Using dependent types to express modular structure. In POPL '86, 277-286. New York: ACM Press. \
#link("http://www.cs.bell-labs.com/who/dbm/papers/popl86/paper.ps")

Benjamin C. Pierce. 2000. Advanced module systems: A guide for the perplexed. ICFP invited talk. \
#link("http://www.cis.upenn.edu/~bcpierce/papers/modules-icfp.ps")

Chung-chieh Shan. 2004. Higher-order modules in System F-omega and Haskell. Draft manuscript. \
#link("http://www.cs.rutgers.edu/~ccshan/xlate/xlate.pdf")

Zhong Shao. 1999a. Transparent modules with fully syntactic signatures. In ICFP '99, 220-232. New York: ACM Press. \
#link("http://flint.cs.yale.edu/flint/publications/fullsig.pdf")

Zhong Shao. 1999b. Transparent modules with fully syntactic signatures. Tech. Rep. YALEU/DCS/TR-1181, Department of Computer Science, Yale University, New Haven. \
#link("http://flint.cs.yale.edu/flint/publications/fullsig-tr.pdf")
