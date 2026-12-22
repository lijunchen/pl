#import "../common.typ": *

= 类型类的实现与理解 <oleg-typeclass>

#note[原文：#link("https://okmij.org/ftp/Computation/typeclass.html")[Implementing, and Understanding Type Classes]，初版于 2007 年 3 月 8 日发表在 Caml 邮件列表上，作者最后更新于 2021 年 5 月 3 日。]

#note[相关文章：#link("https://okmij.org/ftp/ML/canonical.html")[Canonical structures]——把（类型类）重载解析看作逻辑程序设计（已收入本文集）；#link("https://okmij.org/ftp/Haskell/TypeClass.html")[Stretching Type Classes]（已收入本文集的《拓展类型类》）——Haskell 类型类的非常规应用以及关于类型类的讨论。]

== 引言

高阶函数、continuation、模块、进程、自动内存管理等计算上的抽象，让程序写起来更快，也更容易证明正确、更容易复用。然而人们对抽象往往有一种抗拒，自己还常常意识不到：抽象显得像走仪式、讲形式——太抽象了，让人摸不着头脑。要打消对某种抽象的不信任，不妨看看它是如何实现的，看看被抽象掉的是什么。了解了底层的实现细节，就能体会到抽象的好处，也能获得对它的直观解释。

本文要到#emph[参数化重载]（parametric overloading）这一抽象的幕后看一看。参数化重载也称有界多态，或干脆叫“类型类”。看过了实现，类型类就显得更简单、更友好，用起来也更顺手。类型类声明和类型类约束不再是需要死记的咒语：它们一下子有了道理。知道了 Haskell 编译器（GHC）在替我们做多么繁琐的工作，我们就更能体会类型类带来的便利。

字典传递虽然最为人熟知，却不是类型类唯一的实现方式。历史上最早的是静态特化和运行时解析（内涵类型分析），二者都是在参数化重载之父 Stefan Kaes 的开创性工作中提出的。他给出了类型系统并证明了它的可靠性，描述了类型推断算法；他还为如今所说的类型类给出了两种实现，证明它们都是可靠的，并且彼此一致。令人汗颜的是，他的名字几乎被遗忘了，而他的策略至今仍被广泛使用。至于他的论文中提出的局部类型类和局部实例，则至今还没有得到应有的重视。

如今回过头来看，先弄懂字典传递，另外两种实现策略就更容易理解。因此，我们先详细描述字典传递。我们用例子来讲解，把 Haskell 代码与对应的 OCaml 代码并列；OCaml 是没有类型类的。实现语言也可以换成任何其他高阶语言，包括 GHC Core。为便于讲解，我们只讨论单参数、非构造子的类型类，如 `Num`、`Eq`、`Show`。接着介绍另外两种实现策略，用现代的说法阐释 Kaes 论文中的算法。最后给出关于实现和理解类型类的简要文献。我们还会指出一项富有洞见的后续发展：重载推断可以由用户编程，这就是 canonical structures。

== 字典传递

实现类型类最著名的技术是所谓的字典传递。它在历史上虽然排第二，却应该最先学习，因为它有助于理解其他技术。我们通过一系列逐步深入的例子来讲解字典传递，这些例子涵盖了类似 Haskell98 的类型类、实例和多态函数最常见的模式：从简单的 `Show` 到多态递归。例子的灵感来自 Haskell 的数值类型层次。每个例子都把 Haskell98 代码与它的 OCaml“翻译”相对照；OCaml 在这里代表没有类型类的高阶语言。我们只用 OCaml 的一个简单子集，它可以看作 GHC Core（GHC 中没有类型类的中间语言）的一种更友好的方言。这一翻译揭示了编译策略，说明了 GHC 把源代码翻译为 Core 时类型类经历了什么。我们可以用这种翻译把类型类带到任何函数式语言中——只不过少了类型类抽象所赋予的语法糖，写起来实在别扭。

我们从最简单的重载函数开始：把各种类型的值显示为字符串，也就是 `Show` 类型类。（Haskell 标准 Prelude 中的类 `Show` 比我们的复杂一些，也做了优化；但主要思想相同。）下面是我们这个简单的 `Show` 的声明及其两个实例，以及相应的 OCaml 代码。类型签名我们总是写出来，尽管它们都可以推断出来；只有最后那个多态递归的例子除外。

Haskell：
```haskell
    class Show a where
      show :: a -> String

    instance Show Bool where
      show True  = "True"
      show False = "False"

    instance Show Int where
      show x = Prelude.show x  -- 内部实现
```
OCaml：
```ocaml
    type 'a show = {show: 'a -> string}

    let show_bool : bool show =
      {show = function
        | true  -> "True"
        | false -> "False"}

    let show_int : int show =
      {show = string_of_int}
```

Haskell 中的类型类声明 `Show a` 翻译为记录 `'a show` 的数据类型声明：这就是字典。类型类的方法名成为字典中的标签。

下面用一用刚刚引入的 `show`：我们定义一个重载函数，打印各种类型的值，再把它实例化，打印一个布尔值。

Haskell：
```haskell
    print :: Show a => a -> IO ()
    print x = putStrLn $ show x

    test_print :: IO ()
    test_print = print True
```
OCaml：
```ocaml
    let print : 'a show -> 'a -> unit =
      fun {show=show} x -> print_endline (show x)

    let test_print : unit =
      print show_bool true
```

我们来比较 Haskell 和 OCaml 中为 `print` 函数推断出的类型。它们分别是：

```
    print :: Show a =>  a -> IO ()
    print : 'a show -> 'a -> unit
```

在 Haskell 和 OCaml 中，`print` 都是多态函数。然而它的多态是受限的，或者说有界的：值的类型必须是可显示的，也就是 `Show` 类的成员，`print` 才适用——而且我们得握有该类型属于 `Show` 类的证据。这在 OCaml 的 `print` 中是明摆着的（明得让人难受）：可显示的证据，即字典，是一个显式的实参。找到这个证据并把它传给 `print`，是程序员的责任：见 `test_print` 的代码。在 Haskell 中，多态的限制表现为所谓的类型类约束 `Show a`。它同样可以看作携带成员证据的实参。不过，找到并传递证据的是 Haskell 编译器。因此 `Show a` 这个实参是隐式的，`print` 类型中的双箭头就表示这一点。

`print` 的 OCaml 类型揭示了有界多态的本质。像 `id : 'a -> 'a` 这样无界的多态函数对应于全称量化的命题 `forall a. a -> a`。函数 `print` 所见证的命题 `a -> unit` 则只在论域的一部分上量化。`a` 是否属于这一部分，由谓词 `show` 判定：只有 `show(a)` 成立时，我们才断言 `a -> unit`。于是这个命题读作 `forall a. show(a) -> (a -> unit)`——撇开写法上的差异，这正是 `print` 的类型。

接下来是（简化的）`Num` 类型类，它的方法有着不同的重载模式：方法 `fromInt` 在结果类型上重载，方法 `(+)` 是二元的。

Haskell：
```haskell
    class Num a where
      fromInt :: Int -> a
      (+)     :: a -> a -> a

    sum :: Num a => [a] -> a  -- 示例函数
    sum ls = foldr (+) (fromInt 0) ls
```
OCaml：
```ocaml
    type 'a num =
        {fromInt: int -> 'a;
         add:     'a -> 'a -> 'a}

    let sum : 'a num -> 'a list -> 'a =
      fun {fromInt = fromInt; add = add} ->
      fun ls -> List.fold_right add ls (fromInt 0)
```

`Num` 类型类有两个方法，因此相应的字典记录 `num` 有两个字段。`Bool` 和 `Int` 的实例及其翻译都很直接。我们只给出 `Int` 的实例：

Haskell：
```haskell
    instance Num Int where
      fromInt x = x
      (+)       = (Prelude.+)
```
OCaml：
```ocaml
    let num_int : int num =
      {fromInt = (fun x -> x);
       add     = Stdlib.(+)}
```

下面的多态函数 `print_incr` 打印一个加一后的值，它依赖两个约束：

Haskell：
```haskell
    print_incr :: (Show a, Num a) => a -> IO ()
    print_incr x = print $ x + fromInt 1

    print_incr_int :: Int -> IO () -- 一个实例化的例子
    print_incr_int x = print_incr x
```
OCaml：
```ocaml
    let print_incr : ('a show * 'a num) -> 'a -> unit =
      fun (show_dict, {fromInt=fromInt;add=(+)}) ->
      fun x -> print show_dict (x + fromInt 1)

    let print_incr_int : int -> unit = fun x ->
      print_incr (show_int,num_int) x
```

为 Haskell 的 `print_incr` 推断出的类型带有一对约束 `(Show a,Num a)`。在翻译中，它变成一对字典 `'a show` 和 `'a num`，作为显式实参传给 `print_incr`。OCaml 的 `print_incr` 需要 `show_dict`，以便把它传给参数化重载的 `print`（前面讨论过）。加一时使用的是从 `num_dict` 中取出的数值运算。字典传递和提取的这一整套样板代码在 OCaml 中是显式的，在 Haskell 中则是隐式的：Haskell 编译器替我们处理了这些样板代码。

在 Haskell 中，要实例化一个有界多态函数，只需在特定的类型上下文中使用它，或者给出特定的类型，见 Haskell 的 `print_incr_int`。类型检查器会验证这个特定的类型——在我们这里是 `Int`——是 `Show` 和 `Num` 的成员。`print_incr` 的这些约束于是得到解决，不再出现在 `print_incr_int` 的类型中。在 OCaml 这边，光把类型变量 `'a` 定为 `int`，然后让类型检查器去验证约束是否满足，是不够的。约束确实得到满足，这要由程序员来证明：程序员必须找到字典 `show_int` 和 `num_int` 并显式传递，以此证明 `int` 确实是 `Show` 和 `Num` 的成员。类型类抽象替我们做了这样的证明：搜索字典，把它们组合成完整的证据，传给参数化重载的函数。

下一个常见模式是带约束的实例：为所有列表类型 `[a]` 定义的 `Show` 实例，其中元素类型 `a` 也被限制为 `Show` 的成员。

Haskell：
```haskell
    instance Show a => Show [a] where
      show xs = "[" ++ go True xs
       where
         go _ []    = "]"
         go first (h:t) = (if first then "" else ", ") ++ show h ++ go False t

    testls :: String
    testls = show [1::Int,2,3]
```
OCaml：
```ocaml
    let show_list : 'a show -> 'a list show = fun {show=show} ->
      {show = fun xs ->
       let rec go first = function
         | []   -> "]"
         | h::t -> (if first then "" else ", ") ^ show h ^ go false t
       in "[" ^ go true xs}

    let testls : string =
      (show_list show_int).show [1;2;3]
```

这一次，`instance Show a => Show [a]` 翻译为一个函数：它接收字典 `'a show`，也就是 `'a` 是 `Show` 成员的证据，产生 `'a list` 也是 `Show` 成员的证据。和以前一样，`=>` 在翻译中变成了 `->`。Haskell 代码中的 `show h` 并不是对正在定义的列表 `show` 的递归引用。它引用的是另一个类型（列表元素类型）上的 `show`。OCaml 代码把这一引用表达得很清楚。特化 `testls` 在 OCaml 这边同样要多做一些工作：我们必须构造 `int list` 可显示的证明，办法是找到 `int` 可显示的证据，把它传给 `show_list`，得到所需的证明，也就是显示整数列表的函数。

最后几个例子需要一个类，它的成员是可比较的类型：

```haskell
    class Eq a where
      (==) :: a -> a -> Bool
```

它的 `Bool` 和 `Int` 实例以及相应的字典 `type 'a eq = {eq: 'a -> 'a -> bool}` 都很直接，这里从略。更有意思的是带超类和默认方法的类型类：

Haskell：
```haskell
    class (Eq a, Num a) => Mul a where
      (*) :: a -> a -> a
      x * _ | x == fromInt 0 = fromInt 0
      x * y | x == fromInt 1 = y
      x * y = y + (x + (fromInt (-1))) * y

    instance Mul Bool where
      -- 使用默认方法

    instance Mul Int where
      x * y = (Prelude.*) x y  -- 内部实现
```
OCaml：
```ocaml
    type 'a mul = {mul_super: 'a eq * 'a num;
                   mul: 'a -> 'a -> 'a}

    let mul_default : 'a eq * 'a num -> 'a mul =
      fun (({eq=eq},{fromInt=fromInt;add=(+)}) as super) ->
      {mul_super = super;
       mul = let rec loop x y = match () with
      | () when eq x (fromInt 0) -> fromInt 0
      | () when eq x (fromInt 1) -> y
      | () -> y + loop (x + (fromInt (-1))) y
      in loop}

    let mul_bool : bool mul = mul_default (eq_bool,num_bool)

    let mul_int : int mul =
      {mul_super=(eq_int,num_int); mul=Stdlib.( * )}
```

乘法的默认代码递归地引用正在定义的乘法。引用处的类型与定义处相同：这是普通递归，而不是多态递归。这一点在翻译中同样一目了然。

类 `Mul` 的声明中的约束 `(Eq a, Num a)` 有一处微妙之处，OCaml 翻译把它揭示了出来。回想前面的 `instance Show a => Show [a]`。可以把它读作一个有条件的（受限定的）声明：只要 `a` 是 `Show` 类的成员，类型 `[a]` 就也是。OCaml 翻译把这一限定表达得很清楚：`show_list` 是一个函数，接收字典 `'a show`（`Show a` 成员资格的证据），返回 `'a list show`，即列表类型也可显示的证据。那么，`class (Eq a, Num a) => Mul a` 是不是也可以照样读作一个受限定的声明呢？很容易这样想，其实不然——OCaml 翻译说得明明白白。我们看到，`mul_bool` 和 `mul_int` 不是函数：它们是字典，其中包含一对字典 `'a eq` 和 `'a num`。因此这两个字典是由字典 `'a mul` #emph[提供]的。

对于 `Num a` 和 `Eq a` 的成员证据，`Mul a` 是提供，而不是要求。看一个计算点积的示例函数，从它的类型就能看清这一点。

Haskell：
```haskell
    dot :: Mul a => [a] -> [a] -> a
    dot xs ys = sum $ zipWith (*) xs ys

    test_dot :: Int
    test_dot = dot [1,2,3] [4,5,6]
```
OCaml：
```ocaml
    let dot : 'a mul -> 'a list -> 'a list -> 'a =
      fun {mul_super=(eq,num);mul=mul} ->
      fun xs ys -> sum num @@ List.map2 mul xs ys

    let test_dot : int =
      dot mul_int [1;2;3] [4;5;6]
```

OCaml 翻译中的 `dot` 只接收 `'a mul`，却不仅做乘法，还做加法。这样看来，类声明中的约束似乎应该写成 `class (Eq a, Num a) <= Mul a`。事实上，确实有人建议过这样的语法。约束在实例声明和在类声明中的解读并不相同，这一点并非无人知晓，但知道的人不多，也容易让人困惑。

最后一个例子涉及多态递归。这时类型签名是必需的。

Haskell：
```haskell
    print_nested :: Show a => Int -> a -> IO ()
    print_nested 0 x = print x
    print_nested n x = print_nested (n-1) (replicate n x)

    test_nested = do
      n <- getLine
      print_nested (read n) (5::Int)
```
OCaml：
```ocaml
    let rec print_nested : 'a. 'a show -> int -> 'a -> unit =
      fun show_dict -> function
        | 0 -> fun x -> print show_dict x
        | n -> fun x -> print_nested (show_list show_dict) (n-1) (replicate n x)

    let test_nested =
      let n = read_int () in
      print_nested show_int n 5
```

乍一看，代码很直接。看到输出才会意识到，所打印的值是深度嵌套的列表，它的类型 `[[...[Int]...]]` 在静态时是未知的，取决于运行时从用户那里读到的 `n` 的值。既然在编译时不知道 `x` 的确切类型，我们就不能静态地构造它可显示的证据。编译器必须设法动态地构造这样的证据。OCaml 代码展示了具体做法：类型每多一层 `list`，我们就用 `show_list` 再变换一次当前的 `show_dict`。

OCaml 代码中显式地构造、拆解和传递字典，很是烦人。类型类在 Haskell 中受欢迎，就在于把这些管道活儿全都藏起来了。涉及两个类型类时，例如 `print_incr` 中的 `(Show a, Num a)`，就更方便了。在 Haskell 中，`(Show a, Num a)` 和 `(Num a, Show a)` 是同样的约束，但 OCaml 中相应的类型 `('a show * 'a num)` 和 `('a num * 'a show)` 却不相同。其实，OCaml 有可扩展记录，其字段顺序无关紧要，用来建模字典更合适。

总之，我们描述了类型类的字典传递实现，办法是把类型类翻译到 OCaml，以它作为高阶语言的代表。双箭头翻译为普通箭头：类型类约束变成显式的字典实参，即约束得到满足的证据。因此在 OCaml 中，我们必须显式地把字典实参传给所有有界多态函数。在 Haskell 中，字典是隐式实参，Haskell 编译器很出色地在需要的地方把它填上，用户根本看不到。在类型构造子上的重载（例如 `Monad` 类）在概念上与此类似，但要求语言支持类型构造子多态。因此，要表达 Haskell 的构造子类，就得用 OCaml 的函子。反过来，OCaml 和 SML 的模块（包括密封（sealing）、generative 函子和 applicative 函子，以及递归结构）也可以用 Haskell 的构造子类型类来模拟，见文末的文献。

下面我们来看类型类的另外两种实现，并用本节的例子把它们与字典传递实现相对照。

=== 参考文献

#link("https://okmij.org/ftp/Computation/typeclass_code.hs")[`typeclass_code.hs`]（3K），#link("https://okmij.org/ftp/Computation/typeclass_code.ml")[`typeclass_code.ml`]（5K） \
这一系列例子的完整代码，分别用 Haskell（使用类型类）和 OCaml（用字典传递实现类型类）写成。

#link("https://okmij.org/ftp/tagless-final/course/final_dic.ml")[`final_dic.ml`]（3K） \
用可扩展记录实现重载。

== 把类型类当作宏

历史上，参数化重载最早的实现策略是静态单态化和动态的内涵类型分析。二者都是 Kaes 在 1988 年的论文中提出的。论文写得（过于）简洁、形式化，没有例子，所用的术语在今天看来也有些陌生。我们用现代的说法介绍这些技术，用具体的例子加以说明，并把它们与字典传递、无界多态的编译以及部分求值联系起来。我们将看到它们与 C++ 模板和泛型函数（二者都出现在 Kaes 的工作之后）的相似之处。这里介绍静态单态化，对 Kaes 1988 年论文第 4.2 节的算法加以阐发。内涵类型分析在下一节介绍。

单态化的输入是带类型类、已通过类型检查的代码；单态化把它重写为没有类型类、也没有有界多态的代码。所有重载都得到解析。单态化是一种类型导向的程序变换；它假定源程序中所有标识符都标注了类型；编译器做完类型推断和类型检查之后，情况正是如此。我们用上一节的 `Show` 例子来讲解单态化。下面重复这个例子，并给相关的标识符加上类型标注。这就是单态化的输入。

```haskell
    class Show a where
      show :: a -> String

    instance Show Bool where
      show::Bool->String = bool_to_string

    instance Show Int where
      show::Int->String = int_to_string

    instance Show a => Show [a] where
      show::([a]->String) xs =
        strings_to_string $ map (show::a->String) xs

    test_show :: String
    test_show = (show::Bool->String) True

    print :: forall a. Show a => a -> IO ()
    print x = putStrLn $ (show::a->String) x

    print_ints :: IO ()
    print_ints = (print::[Int]->IO ()) [(1::Int),2,3]
```

为了避免杂乱，我们假定有原语 `bool_to_string :: Bool -> String`、`int_to_string :: Int -> String` 和 `strings_to_string :: [String] -> String`。

单态化接收源程序和一个最初为空的解析环境。解析环境

```haskell
    type REnv = Map TypedId Exp
    type TypedId = (Id,Typ)
```

本质上是一个定义的集合。`REnv` 把一个全局或局部定义的标识符连同其类型，关联到一个源表达式：它的定义的右侧。单态化逐个定义、逐个表达式地进行，把源表达式重写为目标表达式，并可能更新 `REnv`。它递归地把所有重载的标识符替换为它们在 `REnv` 中解析到的东西，直到不剩任何重载为止。下面就在上面这个源程序上一步步跟踪单态化的过程。

源程序中第一个是 `Show` 的类声明。它被重写为空，`REnv` 仍为空。类声明只用于类型检查，之后就可以擦除。接下来是 `instance Show Bool`。我们同样什么也不输出，但给 `REnv` 加上从 `(show,Bool->String)` 到 `bool_to_string` 的映射。处理完 `Show` 的其他实例之后，输出的程序仍是空的，而 `REnv` 中有三个映射：

```haskell
    (show,Bool->String) --> bool_to_string
    (show,Int->String)  --> int_to_string
    (show,[a]->String)  --> \xs -> strings_to_string $ map (show::a->String) xs
```

参数化重载的定义（包括类型类的方法）就这样变成了 `REnv` 中的映射。接下来是 `test_show`，它不是参数化重载的：它的类型没有约束。我们重写这个定义：扫描它的定义体，凡是 `REnv` 中有的标识符，都要替换。遇到的第一个是 `show::Bool->String`，`REnv` 中正有它，类型同样是 `Bool->String`。于是把它替换为所映射到的 `bool_to_string`，再重新扫描替换的结果。重写的结果是：

```haskell
    test_show :: String
    test_show = bool_to_string True
```

源程序中的下一个定义是 `print`。它的类型带有约束 `Show`。因此我们什么也不输出，而是往 `REnv` 中添加映射：

```haskell
    (print,a->IO ()) --> \x -> putStrLn $ (show::a->String) x
```

最后一个定义是 `print_ints :: IO ()`。它没有重载，因此我们重写它的定义体。扫描时遇到 `print::[Int]->IO ()`。环境 `REnv` 中有 `print`，但类型是更一般的 `a->IO()`。于是我们把 `print::[Int]->IO ()` 替换为环境中 `print` 所映射到的东西，并用 `[Int]` 代换 `a`。结果是 `\x -> putStrLn $ (show::[Int]->String) x`，它还要递归地重写。我们又遇到 `show::[Int]->String`，它在 `REnv` 中的类型也更一般，于是再代换、再重写，如此继续。最终重写出来的程序有两个定义：

```haskell
    test_show :: String
    test_show = bool_to_string True

    print_ints :: IO ()
    print_ints =
      (\x -> putStrLn $
              (\xs -> strings_to_string $ map int_to_string xs) x)
      [(1::Int),2,3]
```

这里没有类型类，没有实例，没有约束，也没有重载的标识符。重载已被解析，有界多态已被消除——单态化了。盲目地用表达式替换标识符容易使代码膨胀。因此在实践中，会为特化后的 `show` 和 `print` 引入辅助定义。

单态化过程很像宏展开。事实上，Kaes 写道：“这对应于这样一种观点：重载函数的定义不是通常意义上的函数，而是按照一个隐含的类型参数展开的宏。”它与 C++ 模板实例化的相似也显而易见。不过我们要强调单态化与宏展开或模板实例化的一个关键区别：单态化是在类型检查#emph[之后]重写代码的。单态化的结果总是良类型的，因为每个重载的标识符都被替换为同一类型的表达式。C++ 模板实例化则不然，它可能产生类型错误的代码，外加长达千兆字节的错误信息。

Kaes 1988 年的论文形式地给出了单态化，我们用例子作了说明。同样的结果还可以由另一条路得到。我们来看源程序经过字典传递翻译后的结果（用 OCaml 语法），引自上一节：

```ocaml
    type 'a show = {show: 'a -> string} (* 翻译后的类声明 *)

                                        (* 翻译后的实例   *)
    let show_bool : bool show = {show=bool_to_string}
    let show_int  : int show = {show=int_to_string}
    let show_list : 'a show -> 'a list show =
     fun{show=show} -> {show=fun xs ->strings_to_string (List.map show xs)}

    let test_show : string = show_bool.show true

    let print : 'a show -> 'a -> unit =  (* 翻译后的重载函数 *)
      fun {show=show} x -> print_endline (show x)

    let print_ints : unit =              (* 及其实例化       *)
     print (show_list show_int) [1;2;3]
```

我们把字典和有界多态函数内联，并做标准的常量传播，执行字典函数的应用和记录字段的引用。结果是

```ocaml
    let test_show : string =  bool_to_string true

    let print_ints : unit =
      (fun x ->
        print_endline ((fun xs -> strings_to_string (List.map int_to_string xs)) x))
      [1;2;3]
```

这恰恰就是单态化的输出（只不过用 OCaml 语法写出）。可见，单态化就是对字典传递翻译的结果做部分求值。

编译多态函数时，也可以按照程序中实际用到的类型逐一特化；用单态化编译参数化重载，与此类似。例如，MLton 就是这样编译多态函数的。两种技术都把多态函数（无论是完全多态的还是有界多态的）当作二等公民，当作宏。两者的优缺点也相同。由于把多态函数特化掉了，就不再需要统一的数据表示。非装箱的整数和浮点数大大提高了性能。特化之后，还可以做进一步的优化。因此，两种单态化技术编译多态都没有运行时开销。缺点是，单态化是一种全程序变换，与分离编译不相容。此外，对于多态递归的函数或高秩（一等多态）函数，无法做单态化。

我们描述了单态化，这种编译类型类的方法把源程序变换为没有类型类、没有重载的程序。我们由此讲解了 Kaes 1988 年论文第 4.2 节的算法，并用具体的例子加以说明。原来，单态化与字典传递翻译和部分求值有关：先做字典传递翻译，再特化所有有界多态函数，并内联字典，就是单态化。在 Haskell 中，仅靠单态化不足以编译所有带类型类的程序，但可以视具体情况使用；GHC 正是这样做的。GHC 先用字典传递翻译把类型类编译掉，再在显而易见又可行的地方做部分求值，力图完全消除运行时的字典传递。例如，使用 State 或 IO 单子的程序之所以高效，靠的就是单态化。

== 内涵类型分析

内涵类型分析是编译类型类的另一种方法，与单态化互补。单态化在编译时解析所有重载，内涵类型分析则到运行时才选定适当的重载操作。不过，内涵类型分析是模块化的，与分离编译和一等多态都相容。单态化让人想起部分求值或 C++ 模板实例化，内涵类型分析则让人想起泛型函数或运行时类型识别。类型类的内涵类型分析也是在 Kaes 1988 年的论文中（第 4.3 节）提出的，同样写得简练而形式化，没有例子。本节阐释并展开 Kaes 算法的一个较简单的版本，并把它与字典传递联系起来。

类型类的内涵类型分析与单态化一样，也是一种消除所有类型类痕迹的程序变换。它的输入同样是经过类型推断和类型检查、所有标识符都标注了类型的程序。它比单态化简单得多。我们用上一节的例子来讲解内涵类型分析。我们先讨论 Kaes 1988 年论文中提出的技术，然后像 Kaes 本人在论文末尾所建议的那样改进它。

讲解时，我们把源程序（带类型标注的 Haskell 程序）与它的 OCaml 翻译并列给出。和以前一样，OCaml 代表高阶（中间）语言，GHC Core 也在其中。我们暂时假定存在原语 `is_bool: 'a -> bool option`、`is_int: 'a -> int option` 和 `is_list: 'a -> 'a list option`。它们是#emph[非参数化]的多态函数：检查实参的运行时表示，如果类型合适，就把它强制转换为布尔值、整数等。后面就用不着它们了。

Haskell：
```haskell
    class Show a where
      show :: a -> String

    instance Show Bool where
      show::Bool->String = bool_to_string

    instance Show Int where
      show::Int->String = int_to_string

    instance Show a => Show [a] where
      show::([a]->String) xs =
        strings_to_string $ map (show::a->String) xs
```
OCaml：
```ocaml
    let show : 'a -> string = fun x ->
      failwith "failed overloading resolution"

    let show : 'a -> string = fun x ->
      match is_bool x with
      | Some x -> bool_to_string x
      | _      -> show x

    let show : 'a -> string = fun x ->
      match is_int x with
      | Some x -> int_to_string x
      | _      -> show x

    let show : 'a -> string = fun x ->
      match is_list x with
      | Some x -> strings_to_string (List.map show x)
      | _      -> show x
```

每个类型类实例，在我们的例子中是 `Show` 的实例，都翻译为一个定义，它在方法 `show` 先前的定义上扩充一个新的分派分支。我们实质上是把各个类型类实例中的方法汇集成一个大的 `switch` 语句：由运行时表示确定实参的类型，再按类型分派。源程序的其余部分基本上原样照搬：

Haskell：
```haskell
    test_show :: String
    test_show = (show::Bool->String) True

    print :: forall a. Show a => a -> IO ()
    print x = putStrLn $ (show::a->String) x

    print_ints :: IO ()
    print_ints = (print::[Int]->IO ()) [(1::Int),2,3]
```
OCaml：
```ocaml
    let test_show : string =
          show true

    let print : 'a -> unit =
      fun x -> print_endline (show x)

    let print_ints : unit =
      print [1;2;3]
```

既然重载解析的繁重工作挪到了运行时，带类型类的程序编译起来自然轻而易举：擦除类型类约束，代码保持原样。有界多态函数变成了普通的多态函数。这种简单是有代价的：失去了参数性，失去了表示独立性这一抽象，也失去了 free theorem。函数 `print : 'a -> unit` 从类型上看似乎是参数多态的，其实不是。此外，从值的运行时表示可能无法准确判断它的类型。在 OCaml 中，检查运行时的值固然可以把非空的整数列表与整数区分开，但空列表、`false` 和 `0` 在运行时的表示完全相同。而且，上面的内涵类型分析不能根据结果类型进行分派。还有一个缺点是 Haskell 特有的：要从 Haskell 值的运行时表示判断其类型，必须先对它求值，至少要求值到最外层的构造子。因此，重载函数必然是严格的。Kaes 意识到了这些问题，并在论文末尾建议给重载函数加一个参数，描述据以解析重载的类型。

现在我们来展开 Kaes 的建议。我们定义一个在运行时表示类型的数据类型，它是一个 GADT：

```ocaml
    type _ trepr =
      | Int  : int trepr
      | Bool : bool trepr
      | List : 'a trepr -> 'a list trepr
```

新的翻译变为：

Haskell：
```haskell
    class Show a where
      show :: a -> String

    instance Show Bool where
      show::Bool->String = bool_to_string

    instance Show Int where
      show::Int->String = int_to_string

    instance Show a => Show [a] where
      show::([a]->String) xs =
        strings_to_string $ map (show::a->String) xs
```
OCaml：
```ocaml
    let show : type a. a trepr -> a -> string = fun _ x ->
      failwith "failed overloading resolution"

    let show : type a. a trepr -> a -> string = function
      | Bool  -> bool_to_string
      | trepr -> show trepr

    let show : type a. a trepr -> a -> string = function
      | Int   -> int_to_string
      | trepr -> show trepr

    let show : type a. a trepr -> a -> string = function
      | List trepr -> fun x -> strings_to_string (List.map (show trepr) x)
      | trepr -> show trepr
```

程序的其余部分：

Haskell：
```haskell
    test_show :: String
    test_show = (show::Bool->String) True

    print :: forall a. Show a => a -> IO ()
    print x = putStrLn $ (show::a->String) x

    print_ints :: IO ()
    print_ints = (print::[Int]->IO ()) [(1::Int),2,3]
```
OCaml：
```ocaml
    let test_show : string =
          show Bool true

    let print : 'a trepr -> 'a -> unit =
      fun trepr x -> print_endline (show trepr x)

    let print_ints : unit =
      print (List Int) [1;2;3]
```

把这一翻译的结果与字典传递翻译的结果相比较，会发现二者惊人地相似。两种翻译中，参数化重载的函数都多接收一个实参，而提供这个实参并把它传来传去的都是编译器。两种翻译也有不同：例如，内涵类型分析可能（至少在原则上）引发运行时的重载解析异常；而采用字典传递则不会出现这样的错误。显式传递运行时类型表示，使内涵类型分析与泛型编程库颇为相像，尤其是 LIGD（Lightweight implementation of generics and dynamics，Cheney 和 Hinze，2002），不过许多别的库也都用到类型或形状描述符这一思想。

至少有两个 Haskell 系统通过内涵类型分析实现类型类：JHC 和 Chameleon。非 Haskell 系统 Scala 也是如此。在 Scala 中，`'a trepr` 实参可以声明为 implicit，这时编译器会自动构造适当的值。程序员不必显式地传递这些 `trepr` 值，但仍须在签名中写出它们。这些思想发展到极致，就是 canonical structures（见文献）。

我们介绍了编译类型类的第三种方式：内涵类型分析。单态化类似于 C++ 模板实例化，字典传递类似于 `vtable`，而内涵类型分析让人想起用一个大的 `switch` 语句来解析重载。

== Stefan Kaes 的开创性工作

Stefan Kaes 是类型类的先驱。他 1988 年发表在 ESOP 上的论文首次使特设重载系统化。下面是这篇论文的摘要：

#quote(block: true)[
在类型系统以隐式参数多态为基础的语言中引入不受限制的重载，一般会破坏主类型性质，即每个表达式的类型都可以统一地用某个类型变量集合上的单个类型表达式来表示。其后果是，在存在不受限制的重载时，类型推断可能成为 NP 完全问题。在本文中，我们把参数化重载定义为重载的一种受限形式，它很容易与参数多态结合。参数化重载保持了主类型性质，从而使设计高效的类型推断算法成为可能。我们给出了可靠的类型推导系统，既适用于预定义的重载，也适用于程序员定义的重载。最后我们指出，参数化重载既可以在编译时静态地解析，也可以在程序执行时动态地解析。
]

这篇仅仅 14 页的论文，其贡献怎么评价都不为过：
- 对重载问题出色的引介，以及把它与参数多态结合起来的洞见，由此得到受限的（有界的）多态；
- 参数化重载的类型系统及其可靠性的证明：“带重载的良类型程序不会出错”；
- 主类型的证明，以及以改造过的合一为基础的类型推断算法；
- 用户定义的参数化重载的设计：用现代的说法，就是局部类型类和局部实例；把先前关于可靠性和推断的证明，从内建的重载函数推广到用户定义的、局部重载的函数；
- 静态和动态的重载解析算法（单态化和内涵类型分析），以及它们的正确性和一致性的证明；
- 简要提及已实现的扩展：构造子类，以及把参数化重载与子类型结合；
- 论文介绍的类型系统、推断算法和编译方法都已在函数式程序设计语言 SAMPLE 中实现，当时 Kaes 的小组使用这门语言已有一年。

用现代的说法，Kaes 的参数化重载函数就是只有一个方法的单参数类型类。因此，他把类型类的名字等同于方法的名字，即重载的标识符。他对类型类施加了与 Haskell'98 类似的限制：不允许重叠实例；实例头部中的类型要么是零元的类型常量 `T`，要么是应用于 n 个不同类型变量的 n 元常量 `Tn`。因此只看最外层的类型构造子就能解析重载。重载函数的类型还受到进一步的限制，以保证只根据实参类型就能解析重载。这一限制似乎来自其中一种编译策略：动态解析。论文还简要提到一种更一般的策略，想必不必施加这类限制。论文中通篇使用的“重载假设”，用现代的说法，就是一组类型类及其实例的类型。例如，Haskell 类型类 `Eq` 及其实例

```haskell
    class Eq a where eq :: a -> a -> Bool
    instance Eq Int where ...
    instance Eq Bool where ...
    instance Eq a => Eq [a] where...
```

在 Kaes 的术语中表现为如下的重载假设：

```
    {eq: <$->$->Bool, {Int, Bool, [a_(eq)]}}
```

这里，`a_(eq)` 是一种古怪的写法，表示类型变量 `a` 被限制为类型类 `Eq` 的成员。重载类型方案 `$->$->Bool` 用现代的说法就是方法签名，其中 `$` 是（隐含的）类声明专用的类型变量。诚然，Kaes 演算的语法要花些时间才能习惯。Haskell 无可争辩的优点，就是它的类型类语法。

Kaes 论文中编译参数化重载的两种技术，上面都已讲过。不过我们讲的是较简单的版本，只针对全局定义的参数化重载函数，如 Haskell 的类型类。在 Kaes 的论文中，参数化重载函数具有局部作用域。下面是一个例子，用的是假想的类 Haskell 语法：

```haskell
    let class Show a where
         show :: a -> String
    in
    let f =
         let instance Show () where
              show _ = "unit 1"
         in \x -> "result " ++ show x
    in
    let instance Show () where
           show _ = "unit 2"
    in f ()
```

这个例子意在说明局部实例带来的一个微妙问题：相干性问题。如果我们为 `f` 推断出多态类型 `f :: Show a => a -> String`，那么程序返回 `"result unit 2"` 似乎也说得通。然而，如果编译器决定乐观地把 `f` 特化为具体类型 `() -> String`，`show` 就会被解析为第一个实例，结果将是 `"result unit 1"`。Kaes 论文中的编译策略经过精心设计，使得无论采用哪种策略、是否对 `f` 做乐观的特化，结果总是 `"result unit 1"`。绑定到 `f` 的闭包把重载环境也一并捕获了。多态闭包在实例化并应用时，使用的是它创建处的局部实例环境，而不是调用处生效的实例。

Kaes 如此卓越的开创性工作竟被完全遗忘，实在令人汗颜。

=== 参考文献

Stefan Kaes. Parametric overloading in polymorphic programming languages. Proc. ESOP 1988, Springer's LNCS 300, pp. 131-144. #link("http://link.springer.com/chapter/10.1007%2F3-540-19027-9_9")

Stefan Kaes. Parametrischer Polymorphismus, Ueberladungen und Konversionen. Dissertation, TU Darmstadt, Fachbereich Informatik, 2005. #link("http://tuprints.ulb.tu-darmstadt.de/epda/000544/") \
在原论文发表多年之后答辩的这篇博士论文中，Stefan Kaes 系统地整理了自己的方法，描述了它与 Haskell 类型类的关系，并仿照 HM(X) 的思路把它推广为基于约束的推断。感谢 Johannes Emerich 指出这篇论文。

== 简要文献

Stefan Kaes. Parametric overloading in polymorphic programming languages. Proc. ESOP 1988, Springer's LNCS 300, pp. 131-144.

Stefan Kaes. Type Inference in the Presence of Overloading, Subtyping and Recursive Types. Proc. 1992 ACM Conference on LISP and Functional Programming, ACM LISP Pointers, 1992, v5, N1, pp. 193-204. \
Kaes 的两篇开创性论文。

Philip L. Wadler and Stephen Blott. How to Make Ad-Hoc Polymorphism Less Ad Hoc. Proc. POPL 1989, pp. 60-76.

Cordelia V. Hall, Kevin Hammond, Simon L. Peyton Jones, Philip L. Wadler. Type Classes in Haskell. _ACM Transactions on Programming Languages and Systems (TOPLAS)_, 1996, v18, N2, pp. 109-138.

Derek Dreyer, Robert Harper, Manuel M. T. Chakravarty and Gabriele Keller. Modular type classes. Proc. POPL 2007, pp. 63-70.

Stefan Wehr and Manuel M. T. Chakravarty. ML Modules and Haskell Type Classes: Constructive Comparison. Proc. APLAS 2008, LNCS 5356, pp. 188-204.

P. J. Stuckey and M. Sulzmann. A theory of overloading. _ACM Transactions on Programming Languages and Systems (TOPLAS)_, 27(6):1-54, 2005.

Assia Mahboubi, Enrico Tassi. Canonical Structures for the working Coq user. #link("http://doi.org/10.1007/978-3-642-39634-2_5")[doi:10.1007/978-3-642-39634-2_5] \
另见：#link("https://okmij.org/ftp/ML/canonical.html")[Canonical structures for a working ML programmer]（已收入本文集的《Canonical structures：可编程的类型类与 implicits》），或者说：人人可用的 implicits。

#link("https://okmij.org/ftp/Haskell/types.html#translucent-functor")[Translucent applicative functors in Haskell]（已收入本文集的《Haskell 程序设计：引人入胜的类型》）：把 OCaml 的模块系统与 Haskell 的类型类相对照。
