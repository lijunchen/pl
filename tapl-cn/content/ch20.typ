#import "figures/drawing.typ": fit
#import "figures/trees.typ"

= 第 20 章　递归类型 <tapl-20>

§11.12 展示了如何给简单类型系统加入类型构造子 `List(T)`，用它表示元素类型为 $T$ 的列表。列表只是一大类常见结构中的一员。这类结构还包括队列、二叉树、带标签的树和抽象语法树等，它们可以任意增长，却具有简单、规则的结构。例如，`List(Nat)` 的一个元素要么是 `nil`，要么是由一个数和另一个 `List(Nat)` 组成的二元组（一个“cons 单元”）。显然，逐一把这些结构作为单独的语言原语提供并不可取。我们需要的是一种通用机制，以便在需要时从更简单的成分定义它们。这种机制就叫作*递归类型*。#footnote[本章研究带递归类型的简单类型演算，例子中用到前几章的多种特性。相应的检查器是 `fullequirec`。§20.2 对应的检查器是 `fullisorec`。]

再来看自然数列表的类型。#footnote[本章其余部分略去一个问题：怎样为任意元素类型 $T$ 的列表给出一份通用定义。为此还需要第 29 章将引入的类型算子机制。]可以用 §11.10 的变体类型和 §11.7 的元组类型表示“列表要么为 nil，要么为二元组”这一事实。

```
NatList = <nil:Unit, cons:{...,...}>;
```

`nil` 携带的数据值是平凡的，因为 `nil` 标签本身已给出关于空列表所需的全部信息。另一方面，`cons` 携带的是由一个数和另一个列表组成的二元组。第一个分量具有 `Nat` 类型，

```
NatList = <nil:Unit, cons: {Nat, ...}>;
```

第二个分量则是自然数列表，也就是正在定义的类型 `NatList` 的元素。

```
NatList = <nil:Unit, cons:{Nat,NatList}>;
```

这条等式并非简单的定义。右侧提到了正在定义的那个名字，所以这里并非只给意义已知的短语起个新名字。我们可以把它看作对一棵无穷树的描述。

#figure(kind: image, numbering: none,
  alt: "自然数列表的无穷展开：nil 分支为 Unit，cons 分支为 Nat 与列表自身构成的二元组。",
  fit(65%, trees.list-tree))

指定该无穷树类型的递归方程类似于#link(<tapl-5-1>)[原书第 52 页]指定递归阶乘函数的方程。同阶乘的例子一样，把递归移到等号右侧，将方程写成真正的定义，会更方便。#footnote[这一移动使我们能够不为递归类型命名而谈论它们。不过，使用显式命名的递归类型也有一些好处，见 §19.3 对名义与结构类型系统的讨论。]为此，引入显式的类型递归算子 $mu$。

```
NatList = µX. <nil:Unit, cons:{Nat,X}>;
```

直观上，这一定义读作“令 `NatList` 为满足方程 `X = <nil:Unit,cons:{Nat,X}>` 的无穷类型”。

§20.2 将给出递归类型的两种形式化表述，分别称为 *equi-recursive* 和 *iso-recursive*。二者的差异在于，要求程序员通过类型标注给类型检查器多少帮助。下一节的程序实例采用记法较轻的 equi-recursive 表述。

== 20.1　例子 <tapl-20-1>

=== 列表

先把上面的自然数列表示例完成。要用列表编程，需要一个常量 `nil`、把元素加在已有列表之前的构造子 `cons`、以列表为参数而返回布尔值的 `isnil`，以及从非空列表取出头和尾的析构操作 `hd`、`tl`。图 11-13 将它们都定义为内置操作，这里要用更简单的成分将它们搭建出来。

`NatList` 是一个有两个分支的变体类型，直接据此就可定义 `nil` 与 `cons`。

```
nil = <nil=unit> as NatList;
▶ nil : NatList
cons = λn:Nat. λl:NatList. <cons={n,l}> as NatList;
▶ cons : Nat →NatList →NatList
```

（回顾 §11.10，形如 `<l=t> as T` 的表达式用来引入变体类型的值，即给 $t$ 加上标签 $l$，并“注入”变体类型 $T$。还要注意，这里的类型检查器自动把递归类型 `NatList` “展开”为变体类型 `<nil:Unit,cons:{Nat,NatList}>`。）

列表的其余基本操作要测试结构，提取相应的部分。它们都借助 `case` 实现。

```
isnil = λl:NatList. case l of
                          <nil=u> ⇒true
                        | <cons=p> ⇒false;
▶ isnil : NatList →Bool
hd = λl:NatList. case l of <nil=u> ⇒0 | <cons=p> ⇒p.1;
▶ hd : NatList →Nat
tl = λl:NatList. case l of <nil=u> ⇒l | <cons=p> ⇒p.2;
▶ tl : NatList →NatList
```

我们任意规定空列表的 `hd` 为 0，`tl` 为其自身。也可以选择在这些情形抛出异常。

把这些定义放在一起，就可以写一个递归函数，对列表中的元素求和。

```
sumlist = fix (λs:NatList→Nat. λl:NatList.
                 if isnil l then 0 else plus (hd l) (s (tl l)));
▶ sumlist : NatList →Nat
mylist = cons 2 (cons 3 (cons 5 nil));
sumlist mylist;
▶ 10 : Nat
```

注意，尽管 `NatList` 自身是无穷长的类型表达式，其每个元素却都是有限列表（因为二元组和加标签原语以及按值调用的 `fix` 都无法构造无穷大的结构）。

*20.1.1　习题〔★★〕*　带标签二叉树的一种表示为：树要么是不带标签的叶子，要么是带数值标签和两棵子树的内部节点。定义类型 `NatTree`，以及相应的构造、析构和测试操作。编写一个函数，它对树做深度优先遍历，返回由途中各个标签组成的列表。用 `fullequirec` 检查器测试你的代码。□

=== 饥饿函数

递归类型另一个略显巧妙的用法，是“饥饿函数”的类型。这样的函数能接收任意多个数值参数，总是返回一个还想继续吃参数的新函数。

```
Hungry = µA. Nat→A;
```

可以用 `fix` 算子定义这一类型的一个元素。

```
f = fix (λf: Nat→Hungry. λn:Nat. f);
▶ f : Hungry
f 0 1 2 3 4 5;
▶ <fun> : Hungry
```

=== 流

上述 `Hungry` 类型一个更有用的变体是 `Stream`。其元素是能消耗任意多个 `unit` 值的函数，每次都返回一个数与一条新流组成的二元组。

```
Stream = µA. Unit→{Nat,A};
```

可以为流定义两个“析构操作”。若 `s` 是一条流，那么 `hd s` 是向它传入 `unit` 时返回的第一个数。

```
hd = λs:Stream. (s unit).1;
▶ hd : Stream →Nat
```

类似地，`tl s` 是向 `s` 传入 `unit` 时得到的新流。

```
tl = λs:Stream. (s unit).2;
▶ tl : Stream →Stream
```

为了构造流，像上面那样使用 `fix`。

```
upfrom0 = fix (λf: Nat→Stream. λn:Nat. λ_:Unit. {n,f (succ n)}) 0;
▶ upfrom0 : Stream
hd upfrom0;
▶ 0 : Nat
hd (tl (tl (tl upfrom0)));
▶ 3 : Nat
```

*20.1.2　习题〔推荐，★★〕*　定义一条依次产生斐波那契数列各元素（1，1，2，3，5，8，13，……）的流。□

流还可以推广成一种简单的进程，即接受一个数、返回一个数和一个新进程的函数。

```
Process = µA. Nat→{Nat,A};
```

比如，下面这个进程每一步都会返回迄今收到的所有数之和。

```
p = fix (λf: Nat→Process. λacc:Nat. λn:Nat.
           let newacc = plus acc n in
           {newacc, f newacc}) 0;
▶ p : Process
```

和流一样，也可以定义与进程交互的辅助函数。

```
curr = λs:Process. (s 0).1;
▶ curr : Process →Nat
send = λn:Nat. λs:Process. (s n).2;
▶ send : Nat →Process →Process
```

若依次向进程 `p` 发送 5、3 和 20，它在最后一次交互中返回的数就是 28。

```
curr (send 20 (send 3 (send 5 p)));
▶ 28 : Nat
```

=== 对象

稍微改动上一个例子，就得到另一种熟悉的数据交互方式，即对象。以下是计数器对象的类型，它们跟踪一个数，允许查询它或将它加一。

```
Counter = µC. {get:Nat, inc:Unit→C};
```

注意，这里对对象的处理是纯函数式的（与第 19 章同，与第 18 章异）。给计数器对象发送 `inc` 消息，不会导致它在内部修改状态。该操作会返回一个新的计数器对象，新对象的内部状态已加一。在这里使用递归类型，能够指明返回的对象与原对象具有完全相同的类型。

这些对象与前面讨论的进程唯一的不同在于，对象是递归定义的记录（其中包含函数），进程是递归定义的函数（它返回元组）。改变观察角度之所以有用，是因为我们可以在记录中包含多个函数，例如再增加一个递减操作。

```
Counter = µC. {get:Nat, inc:Unit→C, dec:Unit→C};
```

创建计数器对象时，像上面一样使用不动点组合子。

```
c = let create = fix (λf: {x:Nat}→Counter. λs: {x:Nat}.
                         {get = s.x,
                          inc = λ_:Unit. f {x=succ(s.x)},
                          dec = λ_:Unit. f {x=pred(s.x)} })
    in create {x=0};
▶ c : Counter
```

要调用 `c` 的某个操作，只要投影出相应字段。

```
c1 = c.inc unit;
c2 = c1.inc unit;
c2.get;
▶ 2 : Nat
```

*20.1.3　习题〔★★〕*　给上述 `Counter` 类型和计数器 `c` 增加 `backup` 和 `reset` 操作（如 §18.7）。调用 `backup` 应使计数器将当前值保存到独立的内部寄存器，调用 `reset` 应令其数值恢复为该寄存器的值。□

=== 从递归类型得到递归值

递归类型还有一个出人意料的用途。借助它，可以为不动点组合子写出良类型的实现。给定任意类型 $T$，以下组合子用于从 $T$ 到 $T$ 的函数。

```
fixT = λf:T→T. (λx:(µA.A→T). f (x x)) (λx:(µA.A→T). f (x x));
▶ fixT : (T→T) →T
```

擦去类型后，得到的是 §5.2（#link(<tapl-5-2>)[原书第 65 页]脚注）中的按名调用不动点组合子 `Y`。#footnote[译注：原书此处指向的同页正文给出的是按值调用的 `fix`。它把自应用延迟在 `λy. x x y` 中。此处的 `fixT` 没有这一层抽象，在按值调用下会不断展开自应用。]

这里的诀窍，是用递归类型为子表达式 `x x` 的两次出现定型。如习题 9.3.2 所见，为这个项定型，要求 `x` 具有一个箭头类型，其定义域是 `x` 自己的类型。显然，任何有限类型都不具有这种性质，但无穷类型 $mu A . A arrow T$ 刚好满足要求。

这个例子的一个推论是，递归类型的存在破坏了强正规化性质。利用 $op("fix")_T$ 组合子，可以写出一个良类型项，将它应用于 `unit` 求值便会发散。

```
divergeT = λ_:Unit. fixT (λx:T. x);
▶ divergeT : Unit →T
```

对任意类型 $T$，`divergeT unit` 都是一个类型为 $T$ 的闭项。因此，这个系统中的每个类型都有居留项。简单类型演算 $lambda_(arrow)$ 就没有这一性质。#footnote[按 Curry–Howard 对应（见 §9.4），把类型 $T$ 看作逻辑命题，把 $T$ 有居留项看作该命题可证，那么每个类型都有居留项就意味着每个命题都可证。可见，带有这里这种递归类型的系统无法充当一致的逻辑。]

=== 再访无类型 λ 演算

或许最能说明递归类型威力的事实是，我们可以把整个无类型 λ 演算以良类型的方式嵌入一个带递归类型的静态类型语言。取 $D$ 为如下类型。#footnote[熟悉指称语义的读者会看出，$D$ 的定义恰好就是纯 λ 演算的语义模型中所用通用域的定义性质。]

```
D = µX.X→X;
```

如下定义“注入函数” `lam`，把 $D$ 到 $D$ 的函数映为 $D$ 的元素。

```
lam = λf:D→D. f as D;
▶ lam : D
```

若要将一个 $D$ 元素应用于另一个，只需展开第一个元素的类型，得到函数，再把它应用于第二个元素。

```
ap = λf:D. λa:D. f a;
▶ ap : D
```

设 $M$ 是仅含变量、抽象和应用的闭 λ 项。可以如下统一地构造表示 $M$ 的一个 $D$ 元素，记为 $M^star$。

$ x^star &= x \
  (lambda x . M)^star &= "lam" space (lambda x : D . M^star) \
  (M space N)^star &= "ap" space M^star space N^star $

例如，下面将同一个按名调用不动点组合子编码为 $D$ 的元素。

```
fixD = lam (λf:D.
          ap (lam (λx:D. ap f (ap x x)))
             (lam (λx:D. ap f (ap x x))));
▶ fixD : D
```

还可以扩展纯 λ 演算的这一嵌入，加入数等特性。将 $D$ 改定义成一个变体类型，其中一个标签用于数，一个标签用于函数。

```
D = µX. <nat:Nat, fn:X→X>;
```

也就是说，$D$ 的元素或为数，或为从 $D$ 到 $D$ 的函数，分别用 `nat` 和 `fn` 加标签。`lam` 构造子的实现与之前基本相同。

```
lam = λf:D→D. <fn=f> as D;
▶ lam : (D→D) →D
```

而 `ap` 的实现却有一处有意思的差别。

```
ap = λf:D. λa:D.
         case f of
           <nat=n> ⇒divergeD unit
         | <fn=f> ⇒f a;
▶ ap : D →D →D
```

将 `f` 应用于 `a` 之前，要用 `case` 从 `f` 中取出一个函数。这会迫使我们规定 `f` 并非函数时应用的行为。（本例选择发散，也可以抛出异常。）请注意，这里的标签检查与 Scheme 之类动态类型语言的实现中所做的运行时标签检查多么相似。从这个意义上说，可以认为有类型计算“包含”无类型或动态类型计算。

要在 $D$ 的元素上定义后继函数，也需要类似的标签检查。

```
suc = λf:D. case f of
                  <nat=n> ⇒(<nat=succ n> as D)
                | <fn=f> ⇒divergeD unit;
▶ suc : D →D
```

将 0 注入 $D$ 则很简单。

```
zro = <nat=0> as D;
▶ zro : D
```

*20.1.4　习题〔★〕*　在这个编码中加入布尔值和条件式，把 `if false then 1 else 0` 与 `if false then 1 else false` 编码为 $D$ 的元素。对这些项求值时会发生什么？□

*20.1.5　习题〔推荐，★★〕*　扩充数据类型 $D$，使之包含记录，

```
D = µX. <nat:Nat, fn:X→X, rcd:Nat→X>;
```

并实现记录构造和字段投影。为简单起见，使用自然数作字段标签，即用从自然数到 $D$ 的元素的函数表示记录。用 `fullequirec` 检查器测试你的扩展。□

== 20.2　形式化 <tapl-20-2>

在类型系统文献中，有两种处理递归类型的基本方法。它们的根本差别体现在对一个简单问题的回答中：类型 $mu X . T$ 与它的一步展开之间是什么关系？譬如，`NatList` 与 `<nil:Unit,cons:{Nat,NatList}>` 之间是什么关系？

*图 20-1　iso-recursive 类型（$lambda mu$）*　扩展 $lambda_(arrow)$（图 9-1）。

*新增语法形式*
```
t ::= … | fold [T] t | unfold [T] t     项：折叠、展开
v ::= … | fold [T] v                    值：折叠值
T ::= … | X | μX.T                      类型：类型变量、递归类型
```
*新增求值规则*　$t arrow.long t'$
$ "unfold"[S] ("fold"[T] space v_1) arrow.long v_1 quad ("E-UnfldFld") $
$ frac(t_1 arrow.long t'_1, "fold"[T] space t_1 arrow.long "fold"[T] space t'_1) quad ("E-Fld") $
$ frac(t_1 arrow.long t'_1, "unfold"[T] space t_1 arrow.long "unfold"[T] space t'_1) quad ("E-Unfld") $

*新增定型规则*　$Gamma tack.r t : T$
$ frac(U = mu X . T_1 quad Gamma tack.r t_1 : [X arrow.bar U]T_1, Gamma tack.r "fold"[U] space t_1 : U) quad ("T-Fld") $
$ frac(U = mu X . T_1 quad Gamma tack.r t_1 : U, Gamma tack.r "unfold"[U] space t_1 : [X arrow.bar U]T_1) quad ("T-Unfld") $

+ *equi-recursive* 方法把这两个类型表达式视为定义上相等，可以在任何上下文中互换，因为它们表示同一棵无穷树。#footnote[从 μ 类型到其无穷树展开的映射在 §21.8 中精确定义。]让一个类型的项可以充当期待另一个类型的函数的参数，诸如此类，都是类型检查器的责任。
  
  equi-recursive 处理的好处在于，对我们已经了解的系统的声明式表述，唯一的改动是允许类型表达式无穷。#footnote[严格地说，只需允许正则的无穷类型，见 §21.7。]只要已有定义、安全性定理和证明不依赖于在类型表达式上做归纳（这当然不再可行），就都可以原样保留。
  
  当然，实现 equi-recursive 类型需要付出一些努力，因为类型检查算法无法直接处理无穷结构。究竟如何做到这一点，是第 21 章的主题。
+ *iso-recursive* 方法则把递归类型与其展开视为不同但同构的类型。
  
  形式上，递归类型 $mu X . T$ 的展开是如下得到的类型：取主体 $T$，用整个递归类型替换 $X$ 的各处自由出现。用标准替换记号写就是 $[X arrow.bar (mu X . T)]T$。例如，类型 `NatList`，即
  ```
  μX.<nil:Unit,cons:{Nat,X}>
  ```
  展开为
  ```
  <nil:Unit, cons:{Nat, μX.<nil:Unit,cons:{Nat,X}>}>
  ```
  在 iso-recursive 类型系统中，对每个递归类型 $mu X . T$ 引入一对函数
  $ "unfold"[mu X . T] &: (mu X . T) arrow [X arrow.bar mu X . T]T \
    "fold"[mu X . T] &: [X arrow.bar mu X . T]T arrow (mu X . T) $
  它们在两个类型之间来回映射值，作为“同构的见证”。
  
  #align(center)[$mu X . T attach(arrow.long, t: "unfold") [X arrow.bar mu X . T]T$ \
  $mu X . T attach(arrow.l.long, t: "fold") [X arrow.bar mu X . T]T$]
  
  语言将 `fold` 与 `unfold` 映射作为原语提供，见图 20-1。求值规则 E-UnfldFld 刻画了二者构成同构这一事实，先用 `fold` 折叠一个值，再用 `unfold` 展开，便得到原值。（求值规则未要求 `fold`、`unfold` 的类型标注相同，因为核实这一约束需要在运行时调用类型检查器。不过，良类型程序求值时，凡用到 E-UnfldFld，这两个标注总是相等的。）

这两种方法在理论研究与语言设计中都得到了广泛应用。equi-recursive 风格或许更直观，但对类型检查器要求较高，后者实际必须推断应当在何处插入 `fold` 与 `unfold` 标注。而且，equi-recursive 类型与有界量化、类型算子等其他高级特性的相互作用可能很复杂，导致显著的理论困难（如 Ghelli，1993；Colazzo 和 Ghelli，1999），甚至产生不可判定的类型检查问题（Solomon，1978）。

iso-recursive 风格在记法上稍重，程序里凡用到递归类型，都要配以 `fold` 和 `unfold` 指令。但在实践中，这些标注常可与其他标注合并而“隐藏”起来。例如，在 ML 家族语言中，递归的 `datatype` 定义会隐式引入递归类型。用它的构造子构建值时，隐含一次 `fold`。在模式匹配中用该构造子拆解值时，则隐含一次 `unfold`。同样，Java 中每个类定义隐式引入一个递归类型，对对象调用方法就涉及一次隐式的 `unfold`。这些机制恰好重合，使 iso-recursive 风格在实践中颇为顺手。

例如，再来看 `NatList` 的 iso-recursive 形式。首先，为其展开形式定义一个缩写会很方便。

```
NLBody = <nil:Unit, cons:{Nat,NatList}>;
```

现在定义 `nil` 时，先构建一个 `NLBody` 型变体，再折叠为 `NatList`；`cons` 类似。

```
nil = fold [NatList] (<nil=unit> as NLBody);
cons = λn:Nat. λl:NatList. fold [NatList] <cons={n,l}> as NLBody;
```

反过来，`isnil`、`hd` 和 `tl` 的定义要取一个 `NatList`，将它看作变体，以便对标签做分情况分析。为此展开实参 `l`。

```
isnil = λl:NatList.
         case unfold [NatList] l of
           <nil=u> ⇒true
         | <cons=p> ⇒false;
hd = λl:NatList.
       case unfold [NatList] l of
         <nil=u> ⇒0
       | <cons=p> ⇒p.1;
tl = λl:NatList.
       case unfold [NatList] l of
         <nil=u> ⇒l
       | <cons=p> ⇒p.2;
```

*20.2.1　习题〔推荐，★★〕*　用显式的 `fold`、`unfold` 标注重新写出 §20.1 中其他的一些例子，特别是#link(<tapl-20-1>)[原书第 273 页]的 $op("fix")_T$ 例子。用 `fullisorec` 检查器核验。□

*20.2.2　习题〔★★，↛〕*　为 iso-recursive 系统的进展性与保持性定理给出证明概要。□

== 20.3　子类型 <tapl-20-3>

本章最后一个问题涉及如何将递归类型与迄今所见对简单类型 λ 演算的另一项主要改进，即子类型，结合起来。例如，假设 `Even` 是 `Nat` 的子类型，那么类型 $mu X . "Nat" arrow ("Even" times X)$ 和 $mu X . "Even" arrow ("Nat" times X)$ 之间应当是什么关系？

理解这类问题，最简单的办法是“取极限”来看，即采用 equi-recursive 的处理方式。在本例中，两个类型的元素都可以看作简单的反应式进程（见#link(<tapl-20-1>)[原书第 271 页]）：给它一个数，就返回另一个数和一个准备好接收一个数的新进程，如此继续。属于第一个类型的进程总是产生偶数，并能接受任意自然数。属于第二个类型的进程产生任意自然数，但要求给它的总是偶数。无论是函数必须接受的参数，还是它可以返回的结果，第一个类型的约束都更严格。因此，直觉上期待第一个是第二个的子类型。可以用下图总结这一推理。

#fit(66%, trees.recursive-subtyping)

能把这一直观论证精确化吗？当然可以，且看第 21 章。

== 20.4　注记 <tapl-20-4>

计算机科学中的递归类型至少可以追溯到 Morris（1968）。Huet（1976）以及 MacQueen、Plotkin 和 Sethi（1986）的早期论文确立了无子类型情形下递归类型的基本语法与语义性质，Cardone 和 Coppo（1991）汇集了这些结果。Courcelle（1983）综述了无穷树与正则树的性质。#footnote[译注：作者勘误还补列了 Claude Pair 于 1970 年 3 月发表在《Algol Bulletin》第 31 期的论文。它可能最早证明了 equi-recursive 类型的相等性可判定。]Abadi 和 Fiore（1996）探讨了 iso-recursive 系统与 equi-recursive 系统的关系。关于带子类型的递归类型，更多引用见 §21.12。

Morris（1968，第 122–124 页）最先注意到，可以用递归类型构造一个良类型的项层 `fix` 算子（§20.1）。

这两种处理方式自递归类型研究之初便已存在。为它们取名“iso-recursive”和“equi-recursive”的则是 Crary、Harper 和 Puri（1999）。
