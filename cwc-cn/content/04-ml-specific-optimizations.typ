#import "../common.typ": *

= 第 4 章 ML 特有的优化

在使用 continuation-passing style 的编译器中，大多数优化（部分求值、数据流、寄存器分配等）都应当在 CPS 表示上做。然而，有些关于表示的决定，最好在更接近源语言的层次上做出。本章描述几种 ML 特有的优化，它们在转换为 continuation-passing style 之前进行。其中大多数与静态类型有关，而转换为 CPS 时会剥去类型信息，所以在此之前做这些优化最为自然。

== 4.1　数据表示

Standard ML 有#it[记录];类型，本质上是其他类型的笛卡儿积（类似于 Pascal 中的记录或 C 中的结构体，只是字段在记录创建之后不能修改）；还有#it[数据类型];，即不交和（类似于 Pascal 中的变体记录或 C 中的联合）。

记录类型是一组具名字段，每个字段有给定的类型（可能是多态的）。例如，类型

```sml
type t = {name: string, number: int}
```

包含 #tt("{name=\"Sam\",number=5}"); 这样的值；各字段的书写顺序无关紧要（这个值与 #tt("{number=5,name=\"Sam\"}"); 相同）。

由于 ML 中的类型可以是多态的，类型 $t$ 也是如下类型构造子的一个实例：

```sml
type 'a r = {name: string, number: 'a}
```

所以 $t =$ #it[int]; $r$。类似地，#tt("type s = real r"); 也是记录类型，其中每个元素包含一个字符串和一个实数。（ML 新手应注意，类型构造子的参数放在构造子#it[之前];，而不是之后！）

ML 程序只有在所有字段名都已知的上下文中，才能访问记录字段，所以实现可以把记录表示为简单的 $n$ 元组。我们的实现按字母顺序从零开始给字段编号，所以（在这个例子中）#tt("name"); 是字段 0，#tt("number"); 是字段 1。之所以必须按字母排序，是因为在使用该记录类型的表达式中，字段名可能以任意顺序出现。可以设想，各字段在存储中是连续存放的。

然而，ML 是多态语言，各字段的（基础）类型未必全都已知。例如，函数 #tt("printname");

```sml
fun printname {name=s, number=n} = output(std_out, s)
```

的类型为 $α thin r →$ #it[unit];，即从 $α thin r$（对任意 $α$）到 #it[unit]; 的函数；#it[unit]; 只是一个占位符，用于不返回任何有意义结果的函数（就像 C 语言中的 #tt("void");）。但这意味着 $n$ 的类型在编译时是未知的！解决办法是让所有记录字段大小相同，例如每个都占一个字。每个 ML 对象都恰好用一个字来表示；当然，这个字可以是指针，指向内存中的某个数据结构。

多态并非 ML 所独有。在 Lisp、Scheme、Prolog 和其他一些语言中，也有些变量的完整类型直到运行时才知道。如果需要操纵这些值（例如用它们构成列表），它们的大小就必须全都相同；在大多数实现中是一个字。

因此，有 $n$ 个字段的记录用内存中 $n$ 个连续的字来表示。ML 还有#it[元组];类型，它就像字段不带标签的记录类型；类型 #tt("int*bool*int"); 包含 #tt("(4,true,7)"); 这样的值，在实现中的表示与三元素记录完全一样。

不交并类型在 ML 中称为“数据类型”，在源语言中由一组可以应用于值的构造子来表示，例如：

```sml
type posint = int (* 正整数 *)
datatype money = COIN of posint | BILL of posint
               | CHECK of {amount:real, from: string}
datatype color = RED | BLUE | GREEN | YELLOW
datatype 'a list = nil | :: of 'a * 'a list
datatype register = REG of int
datatype tree = LEAF of int | TREE of tree * tree
datatype xxx = M | N | P of int list
datatype yyy = W of int * int | X of real * real * real
datatype gen = A | B | C | D of int | E of real
             | F of gen * gen | G of int * int * gen
```

#tt("money"); 类型的值有三种：“coin”（硬币）带一个整数值，“bill”（钞票）也带一个整数值，“check”（支票）带的值则由一个实数和一个字符串组成。程序可以检查一笔 #tt("money"); 应用了哪个构造子，并取出构造子所携带的值。在 ML 中，这用“模式匹配”来完成：

```sml
val evaluate = (* 计算一笔钱的金额 *)
     fn COIN c => c
      | BILL b => b * 100
      | CHECK{amount=r, from="Joe Deadbeat"} => floor(r*50)
      | CHECK{amount=r, from=f} => floor(r*100)
```

有些构造子（如 #tt("RED");、#tt("BLUE");、#tt("nil");、#tt("A"); 等）不携带值。因此，数据类型 #tt("color"); 就像 Pascal 中的枚举类型。#footnote[译注　上面的程序中，最后两条规则的 #tt("=>"); 原书误作 #tt("=");，已改正。]

构造子在内存中应如何表示？最直接的方法，是把数据类型的每个值都表示为双字值：一个字是构造子（表示为小整数），另一个字是所携带的值（如果有的话）。不过，这里有几处可以改进。首先，只有一个构造子的数据类型（如上面的 #tt("register"); 类型）可以完全透明地表示，即与所携带值的表示完全相同。在 ML 中，这类数据类型主要用来帮助捕捉类型错误（在这个例子中，就是把整数误用作寄存器编号的错误）。

数据类型还可以有更专门化的表示 \[26\]。我们可以作如下假设：

#it[假设 1：在运行时，指针可以与小整数区分开。];例如，如果没有指针指向内存的前 256 个字节，或者每个字的最低位用作标记来区分指针和整数，这个假设就可以成立。

利用这一假设，可以规定所有“常量”构造子（即不携带值的构造子）都表示为小整数，而携带值的构造子仍然表示为双字记录，其中一个字是（小整数）标记，另一个字是值。这样，常量构造子的表示就高效得多，因为不需要在堆上分配内存。

此外，如果数据类型只有一个携带值的构造子，记录中就不需要标记。例如，数据类型 #tt("xxx"); 有三个构造子，但只有一个不是常量。因此，如果 #tt("xxx"); 类型的值是指针，它必定是应用 #tt("P"); 构造子得到的。该指针会指向一个单字记录，其中是 #tt("int list"); 类型的值。注意，用 #tt("P"); 构造的值需要额外的间接，而不能直接就是一个 #tt("int list");，因为列表并不总是指针，有时是 #tt("nil");；而 #tt("nil"); 的表示与 #tt("xxx"); 数据类型的构造子 #tt("M"); 相同。有了这层间接，带 #tt("P"); 构造子的值就总是装箱的，从而能与 #tt("M"); 和 #tt("N"); 区分开。

如果数据类型只有一个携带值的构造子，而且该构造子应用于#it[总是装箱的];值，那就连额外的间接也不需要。#it[装箱的];值就是表示为指针的值；#it[非装箱的];值表示为整数（或其他非指针）。考虑类型 #tt("'a list");：构造子 #tt("::");（读作 #it[cons];）总是应用于记录，所以它所携带的值总是指针。而 #tt("nil"); 值表示为小整数，因此 #tt("::"); 值总能与 #tt("nil"); 值区分开。于是，可以把 #tt("5::nil"); 表示为包含 5 和 #tt("nil"); 的记录，不需要任何额外的间接。

还可以进一步专门化。考虑：

#it[假设 2：所有指针都可以与所有整数区分开。];如果每个字都拿出一位作标记，区分指针和整数，这就可以成立。CPS 语言的 #tt("boxed"); 谓词所做的正是这一测试。当然，出于几个原因，这一假设可能不受欢迎。它使“大”（任意精度）整数更难表示，因为大整数通常用指针来表示，指向某种复杂的表示。此外，它在整数的表示中用掉了一位精度，这可能带来极大的不便。垃圾回收器通常反正也需要假设 2；但为 ML 构造一个完全不需要在数据上带运行时标记的回收器，甚至连区分指针和整数的标记也不需要，是可以做到的 \[5\]。因此，我们可能更愿意使用完整的 32 位整数，免去做算术时给整数加标记和去标记的开销；这时，假设 2 就不成立了。

利用假设 2，可以对上面的 #tt("tree"); 这类数据类型的表示做专门化。任何 #tt("LEAF"); 值都可以用构造子所“携带”的整数来表示，任何 #tt("TREE"); 值都可以用双字记录来表示。这样，两种情况都不需要“额外的”间接。

如果愿意假定有大量运行时标记，还可以作更多假设：

#it[假设 3：二元素记录可以与三元素记录区分开，依此类推。];只要在每个记录的开头放一个记录描述符（或把描述符内建在记录指针本身中），这就很容易做到。但使用假设 3，可能会给运行时系统的实现带来过多的约束，特别是更难采用 BIBOP（“BIg Bag Of Pages”，大页袋）方案。在 BIBOP 方案中，相同类型的对象集中放在同一页上，每页只有一个描述符，这就省去了每个对象的描述符所占的空间。但这样一来，如果编译器生成的模式匹配代码必须区分不同类型的记录，编译后的代码就必须使用 BIBOP 描述符表，既低效又笨拙。

利用这一假设，可以对类型 #tt("yyy"); 的实现做专门化：构造子 #tt("X"); 所携带的值可以与 #tt("W"); #footnote[译注　原书误作 #tt("Y");。]所携带的值区分开，所以构造子本身不需要任何额外的位或字。

假设 3 有许多变体，例如：

#it[假设 4：不同大小的记录、字符串、整数、实数和数组在运行时都可以区分。];它与假设 3 有同样的缺点。

于是类型 #tt("gen"); 可以有如下表示：

- 构造子 #tt("A");、#tt("B"); 和 #tt("C"); 表示为整数 0、1 和 2。

- 值 #tt("D(i)"); 表示为包含 $i$ 的单字记录（以便与常量构造子区分开）。

- 构造子 #tt("E");、#tt("F"); 和 #tt("G"); 透明地表示，因为它们所携带的值全都可以区分开。

对于 Lisp 这样具有#it[运行时类型检查];的语言，假设 4（甚至更强的假设）是必需的。而 ML 在编译时做类型检查，不必在运行时区分所有不同的类型；这些假设只是让数据构造子的表示可以更高效。

#it[假设 5：类型]; #tt("posint"); #it[将由编译器保证只包含正整数。];

于是数据类型 #tt("money"); 的表示可以不带任何额外的间接：硬币表示为负整数，钞票表示为正整数，支票表示为记录。

显然，顺着这些假设推下去，我们正走向#it[荒谬];。构造子的编码可以任意复杂，但在数据类型表示上得到的好处会递减。而且在 Standard ML 中，许多这类表示都有一个问题：类型可以是抽象的，其表示的细节在编译时是未知的。考虑：

```sml
datatype ('a,'b) t = A of 'a | B of 'b
type u = (int, real*real) t
```

在这里，类型构造子 $t$ 可以应用于任意一对类型，所以 $A$ 和 $B$ 的表示不能专门化。而 $u$ 的值的类型全都已知，其表示也许可以专门化。然而，凡是可应用于类型 $t$ 的值的函数，也都可以应用于类型 $u$ 的值，因此二者的表示必须相同，否则就必须进行转换。

情况还会更糟。考虑函子：

```sml
functor F(S: sig  type 'a t
                  datatype 'a list = nil | :: of 'a t
             end
         ) = struct . . . end
```

把它应用于结构

```sml
structure A =
struct  datatype 'a list = nil | :: of 'a * 'a list
        type 'a t = 'a * 'a list
end
```

此时，函子 $F$ 不得对 $t$ 的结构作任何假设，因此在 #tt("::"); 的表示中必须使用一层额外的间接，以确保它是装箱的。而结构 $A$ 利用假设 1 避免了这层额外的间接。由于模块 $F$ 和 $A$ 可以分别编译，这个问题没有完美的解决方案。

如果 ML 中的函子像 Ada 的“泛型”模块那样运作，这个问题就不会存在：按照预期，Ada 实现在每次应用“泛型”时，都会生成针对特定参数专门化的新代码。但 ML 的设计意图是，对每个函子只需要做一次机器码生成（以及类型检查等），并且与函子的实际参数无关。

在 Standard ML of New Jersey 的实现中，我们希望避免函子问题，也希望避免对运行时系统施加太多约束；但另一方面，我们认为 #tt("list"); 数据类型中有额外的间接是不可接受的。因此，在数据类型构造子的表示中，我们只依赖假设 1（尽管在编译器的其他地方使用了假设 2）；并且，#it[仅当];类型是在 #tt("datatype"); 声明中显式写出的记录时，我们才假设它是装箱的，例如：

```sml
datatype a = A | B of int * int
type pair = int * int
datatype c = D | E of pair
```

数据类型 $a$ 的表示不带额外的间接，而 $c$ 会使用额外的间接。这样，函子不匹配就非常罕见，不过并没有完全消除；好在我们会在函子应用时检测这个问题，并为用户打印一条错误信息。

构造子的表示还有最后一个麻烦。Standard ML 用数据类型 #it[exn]; 表示异常，异常可以抛出（用 #tt("raise"); 运算符），也可以处理（用 #tt("handle");）。这个数据类型的“异常构造子”数目没有上限，其中一些携带值，一些是“常量”。显然，我们无法给每个构造子关联一个#it[小];整数标记，因为它们太多了。我们选择用一对字来表示 #it[exn]; 类型：一个字是所携带的值（如果有的话），另一个字是标记，就像普通的携带值构造子一样。“常量”构造子也是这样，只不过它们的“值字”是零。

至于标记用什么表示，任何类型都可以，只要它有无限多个值，并且支持相等性（以便测试构造子的同一性）。我们选用“string ref”而不是整数类型，因为字符串正好可以保存异常的名字，供运行时系统报告错误（例如，#tt("Match"); 异常传播到顶层时，会显示“Uncaught exception Match”）。

总之，我们讨论了几种不同的构造子表示：

#b[Tagged（带标记）：]; 双字记录，一个字是值，另一个字是小整数标记。在任一数据类型中，携带值的构造子从零开始连续编号。

#b[Constant（常量）：]; 非装箱整数，表示常量数据构造子。任一数据类型的常量构造子从零开始连续编号。

#b[Transparent（透明）：]; 如果数据类型只有一个构造子，携带值的构造子根本不需要表示；$c(v)$ 的表示与 $v$ 相同。

#b[TransB：]; 透明装箱：如果已知某个携带值的构造子应用于总是装箱的类型，且数据类型中没有其他携带值的构造子，则它可以是透明的（如果使用假设 1）。

#b[TransU：]; 透明非装箱：如果已知某个携带值的构造子应用于总是非装箱的类型，且数据类型中没有常量构造子，所有其他构造子都是装箱的，则它可以是透明的（如果使用假设 2）。目前我们选择不在 Standard ML of New Jersey 中使用这种表示。

#b[Variable（变量）：]; 携带值的异常构造子，如上所述。

#b[VariableC：]; 不带参数的异常构造子，如上所述。

每定义一个数据类型，编译器都会分析其构造子和类型，为每个构造子选择一种表示。

== 4.2　模式匹配

编译器的 ML 特有部分有一项重要而且并不简单的工作，就是为模式匹配的编译选择最优的比较序列。ML 中的#it[匹配];是一系列模式–表达式对，称为#it[规则];。把匹配应用于参数时，参数依次与各模式进行匹配，选中第一条模式与参数匹配的规则，并对其表达式求值。模式有以下几种：常量，必须与参数完全相同；变量，匹配任何参数（并绑定到该参数，供表达式求值时使用）；模式元组，匹配相应的元组参数，要求参数的各分量与模式元组的各分量匹配；应用于模式的构造子，匹配用该构造子构建的参数，前提是模式的其余部分也匹配。

例如，考虑如下 case 语句：

```sml
case a
 of (false, nil)   =>  nil
  | (true, w)    =>   w
  | (false, x::nil)  =>  x::x::nil
  | (false, y::z)  =>  z
```

参数 #tt("(false, 4::nil)"); 匹配第三个模式，而参数 #tt("(true, 4::nil)"); 匹配第二个模式。

可以设想一种朴素的匹配编译方法，即按照语义的要求依次测试各条规则。我们的方法则是把一系列模式变换为一棵决策树 \[19\]。决策树的每个内部节点对应一个测试；每个分支标有该测试的一个可能结果，以及在该结果下仍可能匹配的候选模式列表。有了决策树，再翻译为模式匹配代码就很直接了。构造决策树时，还很容易确定两件事：一是模式集是否“穷尽”，即每个可能的参数值是否都至少匹配一个模式；二是是否有“冗余”模式，即它所匹配的参数都已被前面的规则覆盖。遇到不穷尽或冗余的模式，编译器会给出警告信息。

构造决策树的目标很简单，就是使测试节点的总数最小。这样，生成代码的规模最小，对值项所做的测试次数通常也会减少。然而，求节点数最少的决策树是一个 NP 完全问题 \[19\]；因此我们使用一组高效的启发式方法，它在实践中几乎总能产生最优的决策树。

在上面的例子中，测试序对的第一个分量是真还是假，就足以把第二条规则与其他规则区分开；接着测试第二个分量是 #tt("::"); 还是 #tt("nil");，就能把第一条规则与最后两条区分开；再做一次测试，就足以区分最后两条规则。因此，只需两三次测试就能选出合适的规则；而朴素算法对#it[每条规则];都要做两三次测试。

模式匹配的决策树算法，得到的是一系列多路分支，每个分支测试某个给定的值带有哪个构造子。例如，#it[case]; 表达式

```sml
case mygen
 of (true, A) => a
  | (false, B) => b
  | (true, E x) => e(x)
  | (false, F(x,y)) => f(x)
  | (true, G(1,_,x)) => f(x)
  | (false, _) => c
  | (_, G(2,_,_)) => c
  | _ => d
```

可以由“匹配编译器”以几种不同的方式编译。例如，可以先测试布尔值，再在树的较低处测试 #it[gen]; 构造子（定义在第 38 页）；也可以先测试 #it[gen]; 构造子，如下所示（这里用 ML 写出，不过编译器实际使用的中间表示要简单得多）：

```sml
let val (i,j) = mygen
 in case j
     of A => (case i of true => a | false => c)
      | B => (case i of true => d | false => b)
      | E x => (case i of true => e(x) | false => c)
      | F(x,y) => (case i of true => d | false => f(x))
      | G(z,y,x) => (case i of true => (case z of 1 => f(x)
                                                | 2 => c
                                                | _ => d)
                             | false => c)
      | _ => (case i of true => d | false => c)
end
```

现在，每个 #it[case]; 表达式只测试一个数据类型，检查应用了哪个构造子（布尔值和整数值就像“常量”构造子）。

== 4.3　相等性

在 Standard ML 中，如果两个值类型相同，且该类型既不是函数类型，也不是包含函数类型的数据类型，程序员就可以比较它们是否相等。相等是#it[结构性的：];两个列表所含的值相等，就认为它们相等。然而，两个引用（可变单元）只有是同一个单元（即位于同一地址）时，才认为相等。这简化了结构相等性的测试，因为不必考虑环：ML 数据结构中的每个环都会经过一个 #tt("ref");。

即使类型不完全已知，也可以测试相等性，例如：

```sml
fun member(x, a::rest) = x=a orelse member(x,rest)
  | member(x, nil) = false
```

这是一个多态函数（类型为 $α × α "list" → "bool"$），$x$ 的类型在编译时无法知道。不过，类型检查规则会保证，$α$ 不能是函数类型，也不能是包含函数类型的数据结构。

而在有些情况下，类型是已知的：

```sml
fun f(x:tree, y:tree, z:tree) = x=y orelse y=z
fun g(i) = if i=0 then j else i
```

（使用第 38 页所示的 tree 数据类型）。

如果相等性测试的类型已知（即它是基础类型，不包含任何类型变量），编译器就可以为每个相等性实例生成专用函数。例如，为了实现上面 #tt("x=y"); 中的等号，我们会自动生成如下函数：

```sml
fun eqtree(LEAF i, LEAF j) = Integer.=(i,j)
  | eqtree(TREE(a,b), TREE(c,d)) =
             eqtree(a,c) andalso eqtree(b,d)
  | eqtree _ = false
```

而对于 #tt("g(i)"); 中的测试 #tt("i=0");，直接使用整数相等原语即可。一般来说，自动生成的函数是相互递归的，与相互递归数据类型的结构相对应。

如果相等性测试的类型未知，就必须依赖运行时标记。特别是，必须利用假设 4（第 40 页），即每个对象的大小可以在运行时确定。在 ML 的实现中，只有这个地方非用这一假设不可；即使是垃圾回收器，原则上也可以从编译时类型系统的静态描述中得知对象的大小和类型 \[5\]。也可以设想，让每一个“相等类型”的表示都在内部包含一个相等谓词，但代价会相当高 \[92\]。

那么，运行时如何确定对象的大小？例如，CPS 语言中没有哪个 #tt("PRIMOP"); 能给出记录的大小；这是为了让实现的运行时系统在表示上有一些决策的自由。简单的运行时系统可能在每个记录前面放一个描述符字；更讲究的系统可能使用“大页袋”（BIBOP）方案，为一大批相似的记录只用一个描述符。

为了实现“多态相等”，我们假设运行时系统提供一个#it[外部定义的];函数，它给出记录的字段数；访问这个函数要用第 3 章描述的链接约定。然后就可以写一个 ML 函数，递归地比较两个值的结构，只要有任何不同就返回 false。在#it[每一层递归中];，都先用指针相等测试（#it[ieql];）走捷径；如果某个对象上的指针相等测试失败，再尝试结构相等。其实，在类型已知的情况下也使用这一捷径：我们为每个数据类型生成的专用代码中，都有对象同一性测试；只是为清楚起见，上面的 #it[eqtree]; 函数没有写出来。

解释多态对象的标记，效率明显低于已知类型所用的专门编译的函数。

总之：多态相等一点也不好玩。

== 4.4　非装箱更新

如第 3 章所述（16.3 节有更充分的解释），编译器最好能识别出哪些 #tt("ref"); 单元和数组只能保存非装箱（非指针）对象，以及哪些赋值（#tt(":=");）和 #tt("update"); 操作必定存储非装箱对象（即使存入的 #tt("ref"); 单元也可能保存装箱值）。ML 类型系统有助于识别这样的 #tt("ref"); 创建和 #tt("update");，而 CPS 转换会剥去类型标注，因此最好在转换之前就标记它们。由于 ML 中有类型抽象，有些 #tt("ref"); 单元是否装箱，编译器无法确定；这时我们退而采用保守的近似，使用通用的 #tt("ref"); 创建或更新运算符，它们既能处理装箱值，也能处理非装箱值。根据这一分析的结果，程序中的一些 #tt(":="); 运算符会替换为 #tt("unboxedassign");，一些（创建 #tt("ref"); 单元的）#tt("makeref"); 运算符会替换为 #tt("makerefunboxed");，一些 #tt("update"); 运算符会替换为 #tt("unboxedupdate");。

== 4.5　mini-ML 子语言

下面描述一种“mini-ML”语言，Standard ML 程序可以翻译为这种语言。这一翻译会大大简化程序，并包含本章前面描述的所有优化。

mini-ML 是无类型语言；不过，任何 mini-ML 程序原则上都可以嵌入到参数多态（二阶）λ 演算 \[75\] 中。mini-ML 程序不能作为 ML 程序通过类型检查，原因有二：mini-ML 没有 #tt("let"); 表达式；ML 的参数化模块（函子）在 mini-ML 中编码为普通函数。

mini-ML 的数据类型是 Standard ML 的一个子集：

- 整数、实数和字符串；

- 带构造子的数据类型，与 Standard ML 中一样；

- $n$ 元组，$n ≥ 0$；

- 可变数组；

- 单参数、单结果的函数。

其他 ML 数据类型可以翻译为这些类型。带具名字段的记录可以翻译为 $n$ 元组，代价是不同的 $n$ 元记录类型之间不再有区别。但这一翻译是在 ML 类型检查#it[之后];进行的，所以丢失一些类型信息并无害处。

mini-ML 的表达式是 Standard ML 的一个子集：

- 变量；

- 整数、实数和字符串字面量；

- 数据构造子的应用；

- 数据构造子的去除（见下文）；

- 非常简单的 case 表达式（见下文）；

- $n$ 元组的创建；

- 从 $n$ 元组中选取字段；

- 函数应用，它是#it[严格的];（与 ML 中一样）：先对函数的参数求值，再代换绑定变量；

- 用 $λ$（ML 语法中为 #tt("fn");）定义函数，每个函数绑定单个变量（而不像 ML 中那样绑定一个模式）；

- 用 #tt("let val rec"); 定义相互递归函数；

- 原始算术和比较运算符；

- 操纵引用和数组的运算符；

- 简单的异常处理（见下文）。

Standard ML 有几个重要组成部分是 mini-ML 所没有的：模式匹配、抽象类型和模块系统（结构和函子）。所有这些都用 mini-ML 更简单的原语来表达。

mini-ML 的 #tt("case"); 表达式接收一个参数，即某个数据类型的元素，并确定应用了哪个构造子。每条 case 规则必须是形如 #tt("c"); 或 #tt("c _"); 的表达式，前者的 c 是常量构造子，后者的 c 是携带值的构造子；最后一条规则可以是通配符（#tt("_");）。与 Standard ML 中一样，case 表达式也可以作用于整数、实数和字符串类型。

注意，与 ML 不同，mini-ML 的 case 表达式不绑定变量。一旦（用 case 表达式）确定某个数据类型值是用哪个构造子构造的，（对于非常量构造子）就可以剥去构造子（称为#it[解构];或#it[投影];），访问所携带的值。每个携带值的构造子 $c$ 都有一个解构子 decon#sub[$c$];，对任意表达式 $e$，其语义为

```sml
decon_c(e) = case e of c x => x | _ => error
```

显然，decon#sub[$c$]; 只能用在保证它有效的上下文中，例如，在已经测试过构造子 $c$ 的 case 规则的右侧。

4.2 节展示了如何把 ML 的 case 表达式简化为一次只测试一个数据类型值；现在沿用 4.2 节的例子，展示如何利用解构子处理变量绑定：

```sml
let val (i,j) = mygen
 in case j
     of A => (case i of true => a | false => c)
      | B => (case i of true => d | false => b)
      | E _ => (fn x => (case i of true => e(x) | false => c))
               (decon_E j)
      | F _ => (fn (x,y) =>
                      (case i of true => d | false => f(x)))
               (decon_F j)
      | G _ => (fn (z,y,x) =>
                 (case i of true => (case z of 1 => f(x)
                                             | 2 => c
                                             | _ => d)
                          | false => c))
               (decon_G j)
      | _ => (case i of true => d | false => c)
end
```

如果 case 规则匹配的是携带值的构造子 $c$，就用投影运算符 decon#sub[$c$]; 从构造出的对象 $j$ 中取出所携带的值。mini-ML 没有 #it[let]; 表达式，所以我们把一个 $λ$（#tt("fn");）应用于参数来代替。严格地说，mini-ML 也没有多参数的 $λ$，因此必须用选取运算符来实现：对变量 $x$、$y$、$z$ 和表达式 $M$，

```sml
fn (x,y,z) => M
```

变为

```sml
fn xyz => (fn x => (fn y => (fn z => M)
                            (#3 xyz))
                   (#2 xyz))
          (#1 xyz)
```

其中 \#$i$ 是选取 $n$ 元组第 $i$ 个字段的运算符。

在 Standard ML 中，创建可变引用（指向存储）的 #tt("ref"); 运算符被当作构造子：在表达式中使用 #tt("ref"); 会创建一个 ref 单元，在模式中使用 #tt("ref"); 则会取出其内容。修改内容用赋值运算符（#tt(":=");）。在 mini-ML 中，我们不再假装 #tt("ref"); 是构造子，而引入两个新的原始函数：#tt("makeref");$(x)$ 创建一个 ref 并把它初始化为 $x$，读取运算符（写作感叹号 #tt("!");）取出其内容。赋值运算符不变。

mini-ML 的异常处理比 Standard ML 简单。ML 中的异常处理器是对 #it[exn];（异常）类型的模式匹配；而在 mini-ML 中，处理器只是一个以 #it[exn]; 为参数的函数。与 #tt("fn"); 和 #tt("case"); 表达式一样，异常的模式匹配也用决策树来简化。

== 4.6　异常声明

mini-ML 没有声明异常的特殊语法。Standard ML 的每个 #tt("exception"); 声明都转换为 #tt("mini-ML"); 的一个 #tt("val"); 声明。声明

```sml
exception E of int
exception C
exception D = J
```

翻译为

```sml
val E = ref "E"
val C = ((), ref "C")
val D = J
```

我们选择 #tt("string ref"); 来表示异常构造子，原因有三：

- 我们需要某种能廉价地比较相等性的类型；#tt("ref"); 单元可以“按引用”比较，没有哪种类型的测试比这更廉价。

- 我们需要能方便地产生新值；如果使用整数，就必须有某个中央计数器来记录哪些数已经用过。

- 异常一直抛到顶层时，可以方便地取出异常的名字作为诊断信息。

在每种情况下，#it[string ref]; 的作用都像普通携带值构造子的整数标记。但与普通构造子不同的是，这里装箱性测试无法区分常量构造子和携带值的构造子，因为 #it[string ref]; 是装箱的。因此，携带值的构造子表示为 string ref，应用于值时用作（二元素记录中的）标记；常量构造子则表示为二元素记录，第二个元素是 string-ref 标记，第一个元素是占位符。

== 4.7　lambda 语言

在 Standard ML of New Jersey 编译器中，mini-ML 编码为一种具体的数据结构，称为 #it[lambda 语言];（图 4.1）。数据类型 #tt("conrep"); 用于指定构造子的表示，4.1 节已经解释过。前面关于 mini-ML 的所有讨论都适用于 lambda 语言。一个“lambda 表达式” #it[lexp]; 可以是：

- 一个变量（#tt("VAR");）；

- 一个 lambda 函数（#tt("FN");）；

- 一个“val rec”声明（#tt("FIX");），它在某个表达式的作用域中，把若干函数名（#tt("var list");）递归地绑定到若干 lambda 函数（#tt("lexp list");）；

- lambda 语言的 #tt("SELECT(i,e)"); 表达式，它从 $e$ 的求值结果中选取第 $i$ 个字段（lambda 语言中的字段从零开始编号，而不像 ML 中那样从一开始）；

- 一个 #tt("SWITCH"); 表达式，它检测某个数据类型值是用（#tt("(con*lexp) list"); 中的）哪个常量或构造子构建的，然后对相应的表达式求值。#tt("lexp option"); 是默认情形，在列表中没有构造子匹配时使用。如果匹配用到了数据类型的所有构造子，#tt("lexp option"); 可以是 #tt("NONE");。#tt("SWITCH"); 的 #tt("conrep list"); 字段指定该数据类型的所有合法构造子，这有助于优化为 #tt("SWITCH"); 生成的代码。对于整数、实数、字符串和异常类型（即除“普通”数据类型外的所有类型）的 switch，这个列表为 #tt("nil");；

- 应用于参数的数据构造子（#tt("CON");），可以是常量的，也可以是携带值的。对于常量构造子，参数只是形式上的；

- 从参数上去除携带值的数据构造子（#tt("DECON");）；

- 异常的 #tt("RAISE");（抛出）；

- 在异常处理器（#tt("HANDLE");）的作用域中对表达式求值；

- 一个原始运算符（#tt("PRIM");）。

lambda 语言其实并不是 λ 演算，而是一种带有隐含状态的按值调用语言。副作用隐藏在 #tt("primop"); 中；这些原始操作与 CPS 语言的大致相同，其中包括对存储的赋值（#tt(":=");）等等。

#figure(
  [
```sml
datatype 'a option = NONE | SOME of 'a

eqtype var  (* = int *)

datatype accesspath = OFFp of int | SELp of int * accesspath

datatype conrep = UNDECIDED
                | TAGGED of int
                | CONSTANT of int
                | TRANSPARENT
                | TRANSU
                | TRANSB
                | REF
                | VARIABLE of var * accesspath
                | VARIABLEc of var * accesspath

datatype con = DATAcon of conrep
             | INTcon of int
             | REALcon of string
             | STRINGcon of string

datatype lexp
  = VAR of var
  | FN of var * lexp
  | FIX of var list * lexp list * lexp
  | APP of lexp * lexp
  | INT of int
  | REAL of string
  | STRING of string
  | SWITCH of lexp * conrep list * (con * lexp) list * lexp option
  | CON of conrep * lexp
  | DECON of conrep * lexp
  | RECORD of lexp list
  | SELECT of int * lexp
  | RAISE of lexp
  | HANDLE of lexp * lexp
  | PRIM of primop
```
  ],
  caption: [图 4.1　lambda 语言。], numbering: none, supplement: none,
)

lambda 语言的原始操作中，有一些不在 CPS 原始操作集合中，例如 #tt("callcc");（#it[call-with-current-continuation];）和 #tt("throw");（#it[抛向一个 continuation];）\[37\]。转换为 CPS 时（见第 5 章），它们用 CPS 语言的 #tt("FIX"); 和 #tt("APP"); 运算符来表达。

== 4.8　模块系统

Standard ML 有一个#it[模块];系统，便于组织大型 ML 程序，并支持分离编译和泛型库单元。图 4.2 给出了模块系统的语法。普通的（非参数化的）模块称为#it[结构];。任何一组核心 ML 声明（如 #tt("val");、#tt("fun");、#tt("type"); 或 #tt("datatype"); 声明）都可以用 #tt("struct");..\.#tt("end"); 括起来，构成一个结构 $S$。此后，在 $S$ 的声明的作用域中，那些声明中的名字 $i \, j \, k$ 可以用#it[限定标识符]; $S \. i \, S \. j \, S \. k$ 来访问。

#figure(
  [
#align(center)[
#it[decl]; $→$ 普通的 ML #tt("val"); 或 #tt("type"); 声明$\,$ 等$\.$ \
#it[decl]; $→$ #tt("structure"); #it[name]; = #it[strexp]; \
#it[decl]; $→$ #tt("structure"); #it[name]; #tt(":"); #it[signature]; = #it[strexp]; \
#it[decl]; $→$ #tt("functor"); #it[name];(#it[name];#tt(":");#it[signature];) = #it[strexp]; \
#it[decl]; $→$ #tt("functor"); #it[name];(#it[name];#tt(":");#it[signature];) #tt(":"); #it[signature]; = #it[strexp]; \
#it[decl]; $→$ #tt("signature"); #it[name]; = #it[signature]; \
#it[strexp]; $→$ #tt("struct"); #it[decl]; #tt("end"); \
#it[strexp]; $→$ #it[name]; \
#it[strexp]; $→$ #it[name];(#it[strexp];) \
#it[signature]; $→$ #tt("sig"); #it[specifications]; #tt("end"); \
#it[signature]; $→$ #it[name];
]
  ],
  caption: [图 4.2　ML 模块系统的语法（简化）。], numbering: none, supplement: none,
)

如果只想从模块中导出部分名字，可以在结构声明中使用#it[签名];来限制名字的可见性，并约束导出值的类型。

参数化的模块称为#it[函子];（#tt("functor");），它接收一个结构作为参数。形式参数结构的“类型”必须用签名指定；结果结构的“类型”也可以用签名指定，但并非必需。函子和签名不能嵌套在结构或函子内部。

图 4.3 是使用结构和签名的一个例子。签名 #tt("STACK"); 有两种不同的实现，分别是结构 #tt("Stack1"); 和 #tt("Stack2");。结构 #tt("User"); 使用了结构 #tt("Stack1"); 的一些原语。函子 #tt("F"); 使用栈，但并不关心用的是哪种实现；它可以应用于任何与 #tt("STACK"); 签名匹配的结构。结构 #tt("T"); 是把 #tt("F"); 应用于 #tt("Stack2"); 结构的结果。

#tt("Stack1"); 的定义不像 #tt("Stack2"); 那样指明必须匹配 #tt("STACK"); 签名，但所需的字段它全都有，因此凡是需要 #tt("STACK"); 的地方都可以使用它（例如作为 #tt("F"); 的参数）。类似地，#tt("Stack2"); 的定义即使不加签名约束，也同样够用。

为了把结构和函子翻译为 mini-ML，我们使用 #tt("RECORD");。#tt("Stack1"); 的表示是一个五元素记录，依次包含值 #tt("Empty");、#tt("push");、#tt("top");、#tt("pop"); 和 #tt("empty");。类型（如 #tt("stack");）不需要表示，因为它们是编译时的实体，在运行时并不出现。

从外部访问结构的元素（例如 #tt("User"); 结构中的 #tt("Stack1.push");），会翻译为从结构记录中选取字段（例如 #tt("SELECT(1,VAR Stack1)");）。

现在，如果结构 #tt("Stack1"); 和 #tt("User"); 是逐个编译的，它们之间的接口就相当简单。#tt("Stack1"); 模块是单个值（恰好是一个记录），接口中各字段的名字#footnote[译注　原书作“interface files”（接口文件），据上下文当为“interface fields”（接口字段）。]已经编译为记录偏移，链接装载器不必关心模块的内部。

如果两个模块一起编译，CPS 优化器（如后文所述）很容易在编译时就对 #tt("SELECT"); 求值，于是 #tt("User"); 函数应用 #tt("push"); 时，可以与不使用结构时一样高效。

用签名约束结构定义，可能会影响结构的表示。例如，凡是匹配 #tt("STACK"); 签名的结构，其表示都必须是一个五元素记录，依次为 #tt("empty");、#tt("Empty");、#tt("push");、#tt("top");、#tt("pop");。#footnote[译注　原书如此。图 4.3 的签名 #tt("STACK"); 中，#tt("Empty"); 的声明在 #tt("empty"); 之前。]因此，如果把这个签名应用于 #tt("Stack1"); 结构，各字段就必须重新排序。此外，用 #tt("STACK"); 约束 #tt("Stack2"); 时，值 #tt("extra"); 不会出现在接口记录中。它仍然会被求值，但结果会被丢弃。

还有，名字 #tt("push"); 在 #tt("Stack2"); 内部指的是数据构造子，在签名中却是普通函数。因此，为 #tt("Stack2"); 构建的记录中必须有一个函数 #tt("push");，它所做的只是应用该数据构造子。一般来说，把签名应用于结构可能导致“瘦身”，即某些字段可能被丢弃，某些构造子会变成普通值，字段也可能重新排列。

模块系统中的函子翻译为 mini-ML 中的普通函数。因此，#tt("F"); 就是一个以结构（记录）为参数、返回另一个结构（记录）的函数。

经过这一翻译，交给编译器后端的 mini-ML 语言就不包含用于 ML 模块系统的特殊记法。模块系统的所有复杂性，要么静态地处理掉，要么翻译为 mini-ML 的 #tt("RECORD");、#tt("SELECT"); 和 #tt("FN"); 运算符。这带来了极大的方便，不仅对优化器如此，对 Standard ML of New Jersey 的链接装载器和运行时系统也是如此。

#figure(
  [
```sml
signature STACK =
   sig   type 'a stack
         exception Empty
         val empty : 'a stack
         val push: 'a * 'a stack -> 'a stack
         val top : 'a stack -> 'a
         val pop : 'a stack -> 'a stack
   end

structure Stack1 =
struct type 'a stack = 'a list
       exception Empty
       fun push(a,s) = a::s
       fun top(a::rest) = a | top(nil) = raise Empty
       fun pop(a::rest) = rest | pop(nil) = raise Empty
       val empty = nil
end

structure Stack2 : STACK =
struct datatype 'a stack = empty | push of 'a * 'a stack
       val extra = print "hello"
       exception Empty = Match
       fun top(push(a,rest)) = a
       fun pop(push(a,rest)) = rest
end

structure User =
struct val j = Stack1.push(7,Stack1.empty)
end

functor F(S : STACK) = struct  . . . S.empty . . . end

structure T = F(Stack2)
```
  ],
  caption: [图 4.3　一个 ML 模块的例子。], numbering: none, supplement: none,
)
