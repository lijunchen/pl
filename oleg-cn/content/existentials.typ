#import "../common.typ": *

= 用同构的简单类型表示存在数据类型 <oleg-existentials>

#note[原文：#link("https://okmij.org/ftp/Computation/Existentials.html")[Representing existential data types with isomorphic simple types]，作者最后更新于 2019 年 10 月 1 日。]

我们描述消除数据类型中显式存在量化的各种方法，即把这样的数据类型换成与之同构的结构。我们着重讲用#emph[等价的]一秩类型来编码存在类型。借助这些技术，在只有简单类型系统和普通代数数据类型的语言中，也能使用存在类型。

== 引言与动机

存在类型 `exists a. t` 和全称类型 `forall a. t` 是二阶类型的两个著名的例子。全称类型表示类型参数化，用来给恒等函数之类的参数多态函数定型。存在类型表达类型抽象；它的典型应用是给抽象数据类型、对象以及隐式异质表定型。

示例存在类型 `exists a b. (a,b)` 是任意一个对的类型。我们可以用 `fst` 和 `snd` 把对拆开，再拼回去。我们可以把对的分量传来传去，但对它们别的什么也做不了：我们不知道它们的确切类型，因而不知道哪些操作可以作用于它们。存在类型是 Haskell98 的一个实现得很广泛的扩展，如今 OCaml 也支持它。在 Haskell 中，我们的示例数据类型声明为 `data Pair = forall a b. Pair a b`（用的是 `forall` 量词，一开始可能让人困惑）。

存在类型最为人所知的，是作为实现抽象数据类型（又称包）的一种技术。包是这样的数据结构：其实现是隐藏的，只能通过一组封闭的、预先定义好的操作来操纵。换句话说，包暴露接口而隐藏实现。最简单的包之一是

```haskell
        data SE = forall x. SE x (x -> String)
```

它由#emph[某个]类型 `x` 的一个值和操纵这个值的唯一预定义操作组成，这个操作把该值观察为 `String`。我们也可以换一种方式、但等价地声明这个包：

```haskell
        data SE' = forall x. Show x => SE' x
```

这里用的是所谓的有界量化，未知类型 `x` 保证是类型类 `Show` 的成员。这两个声明是等价的；带类型类限定的量化声明，总可以转换为不受限的量化声明，只需把所有类型类方法（如 `show :: x -> String`）列为包的操作即可。因此，本页不再进一步考虑有界量化。

下面是 `SE` 类型的两个示例值：

```haskell
        se1 = SE (5::Int) show
        se2 = SE "xx" id
        tle = [se1, se2]
        tle_run = map (\(SE x f) -> f x) tle
```

这两个值对类型 `x` 的表示虽然不同——分别是 `Int` 和 `String`——但这种差异被抽象掉了，所以两个值具有相同的类型 `SE`。因此，这两个值可以放进同一个表，并被统一地操纵。由此我们看到存在类型的另一个相关的好处：支持隐式异质表——元素类型不同、但有一组共同操作的表。这个例子靠存在类型把一个 `Int` 和一个 `String`“放进”同一个表，再对表映射共同的“转为字符串”操作。存在类型只是实现隐式异质表的几种方式之一；其他方式见本页别处。

=== 参考文献

John C. Mitchell, Gordon D. Plotkin: Abstract types have existential type \
ACM Transactions on Programming Languages and Systems, 1988.

Luca Cardelli: Type systems \
The Computer Science and Engineering Handbook (Allen B. Tucker (Ed.)). CRC Press, 2004. Chapter 97 \
#link("http://lucacardelli.name/Papers/TypeSystems.pdf")

== 消除简单的存在类型

前面“引言与动机”一节用一个存在类型定义了一个平凡的抽象数据类型，它只有一个操作，即把隐藏的抽象值观察为 `String`：

```haskell
        data SE = forall x. SE x (x -> String)
```

用模式 `SE x f` 匹配一个 `SE` 值，我们就能拿到被抽象的类型的值 `x`。对 `x` 唯一可能的不平凡操作，是把#emph[同一次]模式匹配所得的函数 `f` 应用于它。因此人们可能会问：为什么不一开始就把 `f` 应用于 `x`，直接观察 `x` 呢？那样就没有什么要隐藏的了，我们也不需要任何存在类型。

因此，消除存在类型的要点，就是用它的所有可能观察构成的元组来表示它。例如，`SE` 可以表示为下面这个普通的数据类型：

```haskell
        data S1 = S1 String
```

在 Haskell 这样的非严格语言中，被观察的 `String` 只有在需要时才会计算。在 OCaml 这样的严格语言中，则需要用 thunk 把观察推迟到需要的时候；因此 `SE` 在 OCaml 中表示为 `type s1 = unit -> string`。由一个 `Int` 和一个 `String` 组成、具有共同的“转为字符串”操作的隐式异质表（参见引言中的 `tle`），在 Haskell 中可以简单地写成

```haskell
        ts1 = [S1 (show 5), S1 "xx"]
        ts1_run = map (\(S1 x) -> x) ts1
```

在 OCaml 中则写成

```ocaml
        let ts1 = [(fun () -> string_of_int 5); (fun () -> "xx")]
        List.map (fun f -> f ()) ts1
```

为了证明 `SE` 和 `S1` 是等价的，我们给出下面两个把一种类型的值转换为另一种类型的值的全函数：

```haskell
        iso_SES1 :: SE -> S1
        iso_SES1 (SE x to_string) = S1 (to_string x)

        iso_S1SE :: S1 -> SE
        iso_S1SE (S1 s) = SE () (\() -> s)
```

显然，复合 `iso_SES1 . iso_S1SE :: S1 -> S1` 是恒等函数。要证明没有任何上下文能把值 `tse::SE` 与值 `(iso_SES1 . iso_S1SE) tse` 区分开来，就要复杂一些。我们必须诉诸存在量化类型的不透明性。对这类等价性证明，Sumii 和 Pierce 的技术似乎是最好的。

=== 参考文献

Eijiro Sumii and Benjamin C. Pierce: A Bisimulation for Type Abstraction and Recursion \
Journal of the ACM, vol. 54, issue 5, article 26, pp. 1-43, October 2007. \
论文给出了“一种互模拟方法，用于在具有完整存在类型和递归类型的 lambda 演算中证明包的上下文等价”。与其他互模拟不同，它即使对存在类型也是完备的。

== 消除存在包

包把一个抽象类型的值与操纵该值的一组操作打包在一起。由于值的类型是抽象的，这个值只能由同一个包的操作来操纵。下面是一个典型的包，用 OCaml 的模块类型来描述：

```ocaml
        module type COUNTER = sig
          type t
          val init    : unit -> t
          val observe : t -> int
          val step    : t -> t
        end
```

这个包的接口引入了表示方式未知的抽象类型 `t`，以及三个操作：生产者、观察者和变换者。生产者产生处于初始状态的计数器实例；step 操作推进计数器。我们还可以观察计数器的当前值。实现 `COUNTER` 签名的包本身是一个模块。过去，模块是二等值，不能作为函数的参数或结果传递，也不能存放在表中。如今 OCaml 有了一等模块（以及存在类型）。

我们还是试着尽可能简单地实现 `COUNTER` 包。除了普通的代数数据类型，我们什么都不需要。按照包的定义，它的操作集合是预定义的、封闭的。因此，可能的观察是可以枚举的；于是存在类型可以消除，换成由它的所有观察构成的元组。

```ocaml
        type counter = C of (unit -> int) * (unit -> counter)
```

我们把包“counter”表示为一个元组，由观察到的计数器当前值和推进后的计数器组成。这是对计数器仅有的可能观察。thunk 把观察推迟到需要其结果的时候。下面是两个内部状态不同的计数器，一个是一对整数，另一个是一个浮点数：

```ocaml
        let counter1 =
          (* 内部函数，外部不可用 *)
          let rec make seed upper =
            C ((fun () -> seed),
               (fun () -> let seed = if seed >= upper then 0 else succ seed in make seed upper))
          in make 0 5

        let counter2 =
          (* 内部函数，外部不可用 *)
          let observe seed = int_of_float (10.0 *. seed) in
          let step seed = cos seed in
          let rec make seed = C ((fun () -> observe seed),
                                 (fun () -> make (step seed)))
          in make 0.0
```

我们可以把这两个计数器放进同一个表，并对它进行迭代：

```ocaml
        let lst = [counter1; counter2]

        let advance_all = List.map (function C (_,adv) -> adv ())
        let show_all = List.iter (function C (s,_) -> Printf.printf "%d\n" (s()))

        let test = let () = show_all lst in
                   let () = show_all (advance_all (advance_all lst))
                   in ()
```

我们演示的是一个非常古老的想法：闭包是穷人的对象。早在 1976 年，这一想法的实现就催生了 Scheme。

更一般地，包可以描述为下面这个 Haskell 存在数据类型：

```haskell
        data CE i m o =
            forall x. CE x                      -- 当前状态
                         (i -> x)               -- 生产者
                         (x -> m -> x)          -- 变换者（`step'）
                         (x -> o)               -- 观察者
```

这里，类型 `i` 是构造函数参数的类型；类型 `m` 描述变换者的额外参数，`o` 是观察的类型。相应的简单数据类型是

```haskell
        data C1 m o = C1 (m -> C1 m o) o
```

为了表明存在包与其无存在量化的表示之间的同构，我们给出下面一对全函数。函数 `iso_CEC1` 把存在数据类型 `CE` 转换为由相应的简单数据类型 `C1` 和构造函数组成的对。后者创建 `C1` 的（初始）值。函数 `iso_C1CE` 是它在观察意义下的逆。

```haskell
        iso_CEC1 :: CE i m o -> (C1 m o, i -> C1 m o)
        iso_CEC1 (CE x init step observe) = (makeC1 x, \i -> makeC1 (init i))
         where makeC1 x = C1 (makeC1 . step x) (observe x)

        iso_C1CE :: (C1 m o, i -> C1 m o) -> CE i m o
        iso_C1CE (c1, makeC1) = CE c1 init step observe
         where init = makeC1
               step (C1 step1 _)   = step1
               observe (C1 _ obs1) = obs1
```

可以把 `C1 m o` 称为被量化的类型变量 `x` 的 Skolem 函数。

=== 版本

当前版本为 1.3，2008 年 6 月 28 日。

=== 参考文献

使用递归的一阶数据类型这一想法，其最终形式在 2007 年 11 月 14 日（星期三）00:37:10 -0800 (PST) 发在 Caml 邮件列表上的消息 Eliminating existentials, finally 中作了解释。这一想法的早期版本，在 2003 年 10 月 Haskell-Cafe 上题为“Using existential types”的讨论串中讨论过。

Bernhard Beckert and Joachim Posegga: leanTAP: Lean Tableau-based Deduction \
Journal of Automated Reasoning, v15, N3, pp. 339-358, 1995 \
leanTAP 定理证明器把公式本身用作 Skolem 项。作者们将此归功于 Hilbert 和 Bernays（1939 年）。

== 消除递归的存在变体

存在类型在嵌入领域特定语言（包括单子式语言）时也很有用。下面是最简单的例子：一个只有应用的 DSL。它有原始值，并允许把它们相互应用。

```haskell
        data Expr a = Val a | forall b. Apply (Expr (b->a)) (Expr b)
        ex1 = Apply (Val fromEnum) (Apply (Apply (Val (==)) (Val 'd')) (Val 'c'))
```

`Expr a` 既描述了零次或多次应用的结果，也描述了这一系列应用的结构。Jan-Willem Maessen 观察到，这两个方面可以分开表示，写成下面这个无存在量化的数据类型：

```haskell
        data E1 a = E1 a Tree
        data Tree = Leaf | Node Tree Tree
```

我们再次给出一对在两个数据类型之间转换的全函数：

```haskell
        iso_EXE1 :: Expr a -> E1 a
        iso_EXE1 (Val v) = E1 v Leaf
        iso_EXE1 (Apply opr opa) = E1 (opr' opa') (Node tr ta)
         where E1 opr' tr = iso_EXE1 opr
               E1 opa' ta = iso_EXE1 opa

        iso_E1EX :: E1 a -> Expr a
        iso_E1EX (E1 v Leaf) = Val v
        iso_E1EX (E1 v (Node t1 t2)) = Apply (iso_E1EX (E1 (\() -> v) t1))
                                             (iso_E1EX (E1 () t2))
```

=== 参考文献

这里给出的一阶表示，最早作为下面这封信中的最后一种编码出现： \
Jan-Willem Maessen: Using existential types \
2003 年 10 月 10 日（星期五）16:57:12 EDT 发在 Haskell-Cafe 上。整个讨论串也与此相关。当时没有尝试建立同构。

== 消除半透明的存在类型

有些存在类型是半透明的，暴露出其内部结构的一部分。这类存在类型的典型是单中杰（Chung-chieh Shan）给出的：

```haskell
        data LE = forall x. LE [x] ([x] -> String)
```

这个数据类型暴露了表 `[x]`，却隐藏了关于元素本身的全部信息。没有任何操作可以逐个检查元素；特别地，我们不能比较它们。不过，我们能知道表的大小。

存在类型 `LE` 与前面见过的存在类型 `SE` 颇为相似。用模式 `LE xs f` 匹配一个 `LE` 值，得到表 `xs` 和观察函数 `f`。与 `SE` 一样，我们可以立即把 `xs` 传给 `f` 来观察它。与 `SE` 不同的是，我们还可以做更多的观察：求出 `xs` 的长度；在把 `xs` 传给 `f` 之前对它做变换。变换 `xs` 时，我们不能检查元素，但可以任意地重排、丢弃和复制它们。一般地，可以把 `xs` 看作一个由不同“字母”组成的集合：字母表 `Sigma`。于是允许的变换把 `Sigma` 映到 `Sigma*`，即该字母表上的所有字符串。

由于我们无论如何都不能检查作为 `LE` 第一个分量的表 `xs` 中的元素，就只能通过它们在 `xs` 中的位置来指称它们。我们也完全可以用位置（自然数）来代替元素。因此人们可能以为 `LE` 与下面的类型同构

```haskell
        data LN = LN Nat ([Nat] -> String)
```

其中 `LN` 的第一个分量给出字母表的大小，第二个分量是观察函数，它接受一个字母序列，每个字母都表示为一个 `Nat`。这里 `Nat` 是自然数的类型——例如 Peano 数

```haskell
        data Nat = Zero | Succ of Nat
```

然而，`LN` 与 `LE` 并不同构：它“太大了”。事实上，类型 `[Nat]->String` 包含以任意 `Nat` 构成的表为参数的函数。要表示大小为 `n` 的字母表上的字符串，这些 `Nat` 都必须在范围 `[0..n-1]` 之内。特别地，如果字母表为空，观察函数就应当只接受空表作参数。对于大小为一的字母表，观察函数应当接受任意的表，但表中必须全是零。

大小受限的自然数很容易表示。任意大小的 `Nat` 是函子 `F X = 1 + X` 的最小不动点，用 Haskell 记法写就是

```haskell
        data F x = Z | S x
```

（与熟悉的 `Maybe` 同构）；而小于 `n` 的数则是该函子的第 `n` 次迭代（不动点的第 `n` 个近似）：`F`#super[(n)] `Empty`，其中 `Empty` 是没有居留项的类型。例如，类型 `F`#super[2] `Empty`（即 `F (F Empty)`）的非 bottom 值是 `Z` 和 `S Z`。

于是，`LE` 的忠实表示看起来是这样的

```haskell
        data L' = Sigma (n::Nat, [F^n Empty] -> String)
```

它用到了完整的依赖对。这比我们起初的 `LE` 要高级得多。不过，`L'` 有一个简单的归纳刻画：

```haskell
        data L' a where
          LZ' :: ([a] -> String) -> L' a
          LS' :: L' (F a)        -> L' a
```

至少，现在它可以在 Haskell 中作为一个 GADT 写出来了。仔细看看 `L'`，我们注意到两个构造子 `LZ'` 和 `LS'` 构建的是同一类型的值。因此，`L'` 其实不是 GADT：它是一个普通的数据类型，只不过是嵌套的。下面用常规的数据类型记法把它写出来：

```haskell
        data L a = LZ ([a] -> String) | LS (L (F a))
        type L1 = L Empty
```

这让人想起完美二叉树的嵌套数据类型编码。

因此，`L1` 是一个普通的数据类型，它忠实地表示 `LE`，没有多余的垃圾。下面给出见证 `L1` 与 `LE` 之间同构的映射，以此作为证明。在 `LE` 上能做的操作与在 `L1` 上能做的操作，显然也是一一对应的。

```haskell
        iso_LEL1 :: LE -> L1
        iso_LEL1 (LE xs f) = go (reverse xs) f []
          where
            -- 构建字典，即 x 与 F^n Empty 之间的对应
            go :: Eq a => [x] -> ([x] -> String) -> [(a,x)] -> L a
            go []    f dict = LZ (decode f dict)
            go (h:t) f dict = LS (go t f ((Z,h):map (\ (a,x) -> (S a,x)) dict))
            -- 按字典解码
            -- 按构造，字典包含所有的 a，因此
            -- 查找是全的。
            decode :: Eq a => ([x]->String) -> [(a,x)] -> ([a] -> String)
            decode f dict = f . map (\a -> let Just x = lookup a dict in x)

        iso_L1LE :: L1 -> LE
        iso_L1LE = go []
         where
           go :: [a] -> L a -> LE
           go ps (LZ f) = LE ps f
           go ps (LS l) = go (Z:map S ps) l
```

下面在两个样本点上检验 `LE` 与 `(iso_L1LE . iso_LEL1) LE` 的等价性：#footnote[译注　原文正文写作 `(iso_LEL1 . iso_LEL1) LE`，应为 `iso_L1LE . iso_LEL1`，与下面的代码一致。]

```haskell
        test_eqLE (LE xs1 obs1) (LE xs2 obs2) =
            zip (map obs1 (tails xs1)) (map obs2 (tails xs2))
        test_LE1E = test_eqLE anLE (iso_L1LE . iso_LEL1 $ anLE)
          where anLE = LE "abc" reverse
        test_LE1E' = test_eqLE anLE (iso_L1LE . iso_LEL1 $ anLE)
          where anLE = LE "abc" (drop 1)
```

== 把不同的类型并到一起

一个常见的问题，是统一地操纵这样一组元素：它们的类型不同，但支持一组共同的操作。例如，一个 GUI 窗体可能包括几个控件——滚动条、按钮、文本输入框——它们结构不同，一般类型也不同。这些子控件共有一些操作，如重新定位、重绘、显示和隐藏。GUI 窗体的典型实现有一个子控件的表，以及遍历这个表的函数，例如显示所有控件。

要把不同类型的元素放进同一个同质的表，就必须把元素注入适当的并类型，即全集（universe）。变体类型是构建全集最简单的方式。例如，

```ocaml
        type univ = VInt of int | VFloat of float | VBool of bool
```

让我们能把整数、浮点数和布尔值放进同一个表：`[VInt 1; VFloat 2.0; VBool false]`。然而，变体类型是不可扩展的。人们常常需要#emph[开放并]。

存在类型是构建开放并的一种方式，其优点是类型抽象。如果暴露并的成员的类型不成问题，也可以用别的方式构建开放并。例如，ML 以异常类型的形式支持开放并。OCaml 有多态的开放并（如今还有可扩展的变体）。可变单元的类型也是一种开放并！

构建开放并的另一种方式是迭代和类型。下面是 Haskell 中的一个例子：

```haskell
        data Sum a b = InL a | InR b
        instance (Show a, Show b) => Show (Sum a b) where
            show (InL x) = show x
            show (InR x) = show x

        ex_sum = [InL (1::Int), InR (InL (2.0::Float)), InR (InR False)]
        test_sum = map show ex_sum  -- ["1","2.0","False"]
```

对 `ex_sum` 元素上的其他共同操作，也可以定义相应的类型类。手工构建这样的表很不方便。OOHaskell 演示了自动的迭代和，以及相应的注入和投影操作。

不用存在类型实现的隐式异质表不提供值的抽象，更不用说类型抽象了。好的一面是，开放并支持投影操作，即安全的向下转换。

=== 参考文献

The MLton team: UniversalType \
#link("http://mlton.org/UniversalType") \
详细讲解如何在 SML 中用异常或引用单元实现开放并。

#link("https://okmij.org/ftp/Haskell/extensible/index.html#open-union")[Open Unions in Haskell]（已收入本文集的《可扩展效应：单子变换器的替代方案》）

== 存在类型作为全称类型

这种方法不在我们用简单类型表示存在类型的目标之内：全称类型不是简单类型。我们介绍这种众所周知的编码，是为了作对比。

回想引言中的存在类型 `SE`：

```haskell
        data SE = forall x. SE x (x -> String)

        tle = [SE (5::Int) show, SE "xx" id]
        tle_run = map (\(SE x f) -> f x) tle
```

它可以实现为下面的全称类型：

```haskell
        newtype SU = SU (forall w. (forall x. (x,x->String) -> w) -> w)

        tlu = [SU (\k -> k (5::Int, show)),
               SU (\k -> k ("x", id))]
        tlu_run = map (\(SU k) -> k (\(x,f) -> f x)) tlu
```

`SU` 是一个多态函数的包装，这个多态函数以多态函数 `(forall x. (x,x->String) -> w)` 为参数。表达式 `tle_run` 和 `tlu_run` 求值得到同样的结果 `["5","x"]`。

人们很容易想到用（存在）命题与其双重否定之间的经典等价来理解 `SE` 与 `SU` 之间的对应。然而这种等价只在经典逻辑中成立，因而与多态 lambda 演算或以之为基础的程序设计语言无关，它们都不是经典逻辑的模型。

要确信用全称类型表示存在类型是正确的，只需给出它们之间的同构映射。如下：

```haskell
        data Ex c = forall x. Ex (c x)

        data Un c = Un (forall w. (forall x. c x -> w) -> w)

        -- 这两个映射显然是全的，并且互为逆
        e2u :: Ex c -> Un c
        e2u (Ex v) = Un (\k -> k v)

        u2e :: Un c -> Ex c
        u2e (Un f) = f Ex
```

我们没有用具体的 `SE`，而是取了存在类型最一般的形式：`Ex c`，以“构造子” `c :: * -> *` 为参数。例如，`SE` 是 `Ex c` 这一模式的实例：`type ES = Ex SC`，其中 `newtype SC x = SC (x, x -> String)`。

理解全称编码的一种方式，是考虑存在类型的消去规则（在直觉主义逻辑和经典逻辑中）：

```
        (Ex x. A)   (A[x:=T] -> C)
        ---------------------------
                   C
```

其中 `T` 是一个本征变量：一个不得出现在 `A` 和 `C` 中、只能在 `(A[x:=T] -> C)` 的推导中使用的类型。本征变量这一附加条件可以换一种方式表达：

```
        (Ex x. A)   (forall x. A -> C)
        ------------------------------    where x is not free in C
                   C
```

由此可知，`(Ex x. A)` 的作用就像一个蕴涵（函数），它接受 `(forall x. A -> C)` 并产生 `C`，`C` 是任意的。上面的映射 `u2e` 说的是同一件事，只是用的话少得多。映射 `e2u` 则与 `Ex x. A` 的引入规则及其全称编码相关。

=== 参考文献

Benjamin C. Pierce: Types and Programming Languages (MIT Press, 2002). Section 24.3 \
对全称编码的另一种解释。

== 对象作为存在类型的编码

这种方法同样不在我们用简单类型表示存在类型的目标之内。就其私有字段的类型而言，对象类型隐含地是存在类型。对象的根本动机就是封装其状态，这包括对其私有字段类型的抽象，以防外人不仅得知字段的值，还得知它们的类型。外人只应使用对象的方法，而对对象的字段一无所知。

下面是熟悉的“计数器”——这回是作为对象。为了（可选的）类型标注和清晰起见，我们先声明接口，即对象类型：

```ocaml
        class type counter = object ('self)
          method observe : int
          method step    : unit -> 'self
        end
```

下面是 `counter` 类型的两个对象——上述接口的两个实现。两个计数器的内部状态不同：一个是一对整数，另一个是一个浮点数。

```ocaml
        let counter1 = object
           val seed  = 0
           val upper = 5
           method observe = seed
           method step () =
             let new_seed = if seed >= upper then 0 else succ seed in
             {< seed = new_seed >}
        end

        let counter2 : counter = object
           val seed = 0.0
           method observe = int_of_float (10.0 *. seed)
           method step () = {< seed = cos seed >}
        end
```

对象的状态不能直接观察。因此，尽管内部状态的类型不同，两个计数器具有相同的类型。我们可以把计数器放进同一个表，通过遍历这个表来统一地处理它们。

```ocaml
        let lst = [counter1; counter2]

        let advance_all = List.map (fun c -> c#step ())
        let show_all = List.iter (fun c -> Printf.printf "%d\n" c#observe)

        let test = let () = show_all lst in
                   let () = show_all (advance_all (advance_all lst))
                   in ()
```

测试打印出 `0 0 2 5`。

=== 版本

当前版本为 1.1，2008 年 2 月 18 日。

=== 参考文献

这段代码最初发表在 Caml 邮件列表上的消息 Re: existentials \[was: Formal specifications of programming languages\] 中，时间是 2008 年 2 月 19 日（星期二）00:54:23 -0800 (PST)。

Didier Rémy: Programming Objects with ML-ART: An extension to ML with Abstract and Record Types. \
International Symposium on Theoretical Aspects of Computer Software, 1994, LNCS 789, pp. 321-346. \
这篇论文对 OCaml 中对象的动机和设计作了最好的阐述，非常详细地讨论了存在类型和类型抽象。

OCaml 现在有了一等模块，让我们能把一个模块“打包”，隐藏其实现细节。这个包是一等值，可以放进表中，可以四处传递。
