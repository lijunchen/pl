#import "figures/rules.typ": grammar, rule-figure, section

#import "figures/drawing.typ": fit
#import "figures/trees.typ"

= 第 20 章　递归类型 <tapl-20>

§11.12 展示了如何给简单类型系统加入类型构造子 `List(T)`，用它表示元素类型为 $T$ 的列表。列表只是一大类常见结构中的一例，这类结构还包括队列、二叉树、带标签的树和抽象语法树等：它们可以任意增长，却具有简单、规则的结构。例如，`List(Nat)` 的元素总要么是 `nil`，要么是由一个数和另一个 `List(Nat)` 组成的二元组（即“cons 单元”）。把这些结构逐一作为独立的语言原语来提供，显然并不可取。相反，我们需要一种通用机制，能按需从更简单的成分定义出它们。这种机制称为*递归类型*。#footnote[本章研究带递归类型的简单类型演算。文中的例子用到前几章的多种特性，其对应的检查器是 `fullequirec`；§20.2 对应的检查器是 `fullisorec`。]

再来看自然数列表的类型。#footnote[本章其余部分略去一个问题：如何为任意元素类型 $T$ 的列表给出单一的通用定义。为此我们还需要*类型算子*机制，这将在第 29 章引入。]借助 §11.10 的变体类型和 §11.7 的元组类型，我们可以表示“列表要么为 `nil`，要么为二元组”这一事实：

```
NatList = <nil:Unit, cons:{...,...}>;
```

`nil` 携带的数据值是平凡的，因为 `nil` 标签本身已给出关于空列表所需的全部信息。而 `cons` 标签携带的则是由一个数和另一个列表组成的二元组。该二元组的第一个分量类型为 `Nat`，

```
NatList = <nil:Unit, cons: {Nat, ...}>;
```

第二个分量则是自然数列表，也就是我们正在定义的类型 `NatList` 本身的元素：

```
NatList = <nil:Unit, cons:{Nat,NatList}>;
```

这条等式并非简单的定义——也就是说，我们并非在给一个含义已知的短语起新名字——因为等式右侧就提到了正在定义的这个名字本身。相反，我们可以把它看作对一棵无穷树的刻画：

#figure(kind: image, numbering: none,
  alt: "自然数列表的无穷展开：nil 分支为 Unit，cons 分支为 Nat 与列表自身构成的二元组。",
  fit(65%, trees.list-tree))

指定该无穷树类型的递归方程类似于 #link(<tapl-5-1>)[§5.1] 指定递归函数 `factorial` 的方程。同彼处一样，把“循环”移到 `=` 右侧，将该方程写成真正的定义，会更为方便。#footnote[之所以这样做很方便，是因为它使我们不必命名就能讨论递归类型。不过，使用显式命名的递归类型也有一些优势——见 §19.3 对*名义*与*结构*类型系统的讨论。]为此，我们为类型引入显式的递归算子 $mu$：

```
NatList = μX. <nil:Unit, cons:{Nat,X}>;
```

直观上，这一定义读作“令 `NatList` 为满足方程 `X = <nil:Unit, cons:{Nat,X}>` 的无穷类型”。

在 §20.2 中我们将看到，形式化递归类型实际上有两种颇为不同的方式，即所谓的 *equi-recursive* 表述和 *iso-recursive* 表述。二者的差异在于，要求程序员以类型标注的形式向类型检查器提供多少协助。下一节的程序示例采用记法较轻的 equi-recursive 表述。

== 20.1　例子 <tapl-20-1>

=== 列表

先把前面开始的这个自然数列表示例补全。要用列表编程，需要常量 `nil`、向已有列表头部添加元素的构造子 `cons`、接受列表并返回布尔值的操作 `isnil`，以及从非空列表中提取表头和表尾的析构操作 `hd` 和 `tl`。图 11-13 将它们全定义为内置操作；我们此处的任务，则是用更简单的成分将它们构造出来。

由 `NatList` 作为双分支变体类型的定义，可以直接得出 `nil` 和 `cons` 的定义。

```
nil = <nil=unit> as NatList;
▶ nil : NatList
cons = λn:Nat. λl:NatList. <cons={n,l}> as NatList;
▶ cons : Nat → NatList → NatList
```

（回顾 §11.10，形如 `<l=t> as T` 的表达式用来引入变体类型的值：给值 $t$ 贴上标签 $l$，并“注入”变体类型 $T$。还要注意，这里的类型检查器自动把递归类型 `NatList`“展开”为变体类型 `<nil:Unit, cons:{Nat,NatList}>`。）

列表的其余基本操作涉及检测列表结构并提取相应部分，它们均借助 `case` 实现。

```
isnil = λl:NatList. case l of
                          <nil=u> ⇒ true
                        | <cons=p> ⇒ false;
▶ isnil : NatList → Bool
hd = λl:NatList. case l of <nil=u> ⇒ 0 | <cons=p> ⇒ p.1;
▶ hd : NatList → Nat
tl = λl:NatList. case l of <nil=u> ⇒ l | <cons=p> ⇒ p.2;
▶ tl : NatList → NatList
```

这里我们随意规定：空列表的 `hd` 为 `0`，`tl` 仍为空列表。在这些情形下，也可以选择抛出异常。

把这些定义放在一起，就可以写出一个对列表元素求和的递归函数：

```
sumlist = fix (λs:NatList→Nat. λl:NatList.
                 if isnil l then 0 else plus (hd l) (s (tl l)));
▶ sumlist : NatList → Nat
mylist = cons 2 (cons 3 (cons 5 nil));
sumlist mylist;
▶ 10 : Nat
```

注意，尽管 `NatList` 本身是无穷长的类型表达式，它的所有元素却都是*有限*列表（因为无论是构造二元组、加标签这些原语，还是按值调用的 `fix`，都无法构造出无穷大的结构）。

*20.1.1　习题〔★★〕*　带标签二叉树的一种表示为：树要么是不带标签的叶子，要么是带数值标签和两棵子树的内部节点。定义类型 `NatTree` 以及适当的构造、析构和测试操作。编写一个函数，对树做深度优先遍历，返回遍历所得各标签组成的列表。用 `fullequirec` 检查器测试你的代码。□

=== 饥饿函数

另一个展示递归类型略显巧妙用法的例子，是“饥饿函数”的类型——这样的函数能接受任意多个数值参数，而且总是返回一个还想继续吃更多参数的新函数：

```
Hungry = μA. Nat→A;
```

可以用 `fix` 算子定义这一类型的一个元素：

```
f = fix (λf: Nat→Hungry. λn:Nat. f);
▶ f : Hungry
f 0 1 2 3 4 5;
▶ <fun> : Hungry
```

=== 流

上述 `Hungry` 类型有一个更有用的变体——`Stream` 类型，其元素是能消耗任意多个 `unit` 值的函数，每次调用都返回一个数与一条新流组成的二元组。

```
Stream = μA. Unit→{Nat,A};
```

可以为流定义两个“析构操作”：若 `s` 是一条流，则 `hd s` 是向其传入 `unit` 时返回的第一个数。

```
hd = λs:Stream. (s unit).1;
▶ hd : Stream → Nat
```

类似地，`tl s` 是向 `s` 传入 `unit` 时得到的新流。

```
tl = λs:Stream. (s unit).2;
▶ tl : Stream → Stream
```

要构造一条流，同样像上面那样使用 `fix`：

```
upfrom0 = fix (λf: Nat→Stream. λn:Nat. λ_:Unit. {n,f (succ n)}) 0;
▶ upfrom0 : Stream
hd upfrom0;
▶ 0 : Nat
hd (tl (tl (tl upfrom0)));
▶ 3 : Nat
```

*20.1.2　习题〔推荐，★★〕*　定义一条依次产生斐波那契数列各元素（1，1，2，3，5，8，13，……）的流。□

流还可以进一步推广为一种简单的*进程*——即接受一个数，并返回一个数和一个新进程的函数。

```
Process = μA. Nat→{Nat,A};
```

例如，下面这个进程在每一步都返回迄今收到的所有数之和：

```
p = fix (λf: Nat→Process. λacc:Nat. λn:Nat.
           let newacc = plus acc n in
           {newacc, f newacc}) 0;
▶ p : Process
```

和流一样，也可以定义与进程交互的辅助函数：

```
curr = λs:Process. (s 0).1;
▶ curr : Process → Nat
send = λn:Nat. λs:Process. (s n).2;
▶ send : Nat → Process → Process
```

若依次向进程 `p` 发送 5、3 和 20，它在最后一次交互中返回的数就是 28。

```
curr (send 20 (send 3 (send 5 p)));
▶ 28 : Nat
```

=== 对象

把上一个例子稍作调整，便得到另一种熟悉的数据交互惯用法：对象。例如，下面给出计数器对象的类型，它维护一个数，并允许查询其值或将其加一：

```
Counter = μC. {get:Nat, inc:Unit→C};
```

注意，这里对对象的处理是*纯函数式*的（如同第 19 章，而不同于第 18 章）：向计数器对象发送 `inc` 消息，并不会使该对象在内部修改自身状态；相反，这一操作返回一个内部状态已加一的*新*计数器对象。此处使用递归类型，使我们得以指明返回的对象与原对象具有完全相同的类型。

这些对象与前面讨论的进程唯一的不同在于，对象是递归定义的*记录*（内含函数），而进程则是递归定义的*函数*（返回元组）。这种视角转换之所以有用，是因为我们可以扩充记录，使之包含不止一个函数——例如，再加入一个递减操作：

```
Counter = μC. {get:Nat, inc:Unit→C, dec:Unit→C};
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

要调用 `c` 的某个操作，只需投影出相应字段：

```
c1 = c.inc unit;
c2 = c1.inc unit;
c2.get;
▶ 2 : Nat
```

*20.1.3　习题〔★★〕*　扩展上述 `Counter` 类型和计数器 `c`，加入 `backup` 和 `reset` 操作（如同 §18.7）：调用 `backup` 时，计数器应将当前值存入一个独立的内部寄存器；调用 `reset` 时，计数器的值应重置为该寄存器中的值。□

=== 从递归类型得到递归值

递归类型还有一个更出人意料的用途——它清楚地展现出递归类型的表达能力——那就是为不动点组合子写出良类型的实现。对任意类型 $T$，可以如下为 $T$ 上的函数定义一个不动点构造子：

```
fixT = λf:T→T. (λx:(μA.A→T). f (x x)) (λx:(μA.A→T). f (x x));
▶ fixT : (T→T) → T
```

注意，擦去类型后，这个项正是 §5.2（脚注）中的无类型按名调用不动点组合子 `Y`。#footnote[译注：原书此处指向的第 65 页正文给出的是按值调用的 `fix`，它将自应用延迟在 `λy. x x y` 中；该页脚注才给出按名调用的 `Y`。此处的 `fixT` 没有这一层抽象，在按值调用下会不断展开自应用。]

这里的关键诀窍，是用递归类型为子表达式 `x x` 的两次出现定型。如习题 9.3.2 所观察到的，为这个项定型要求 `x` 具有一个箭头类型，其定义域是 `x` 自身的类型。显然，没有任何有限类型具备这一性质，但*无穷*类型 $mu A . A arrow T$ 恰好完美胜任。

这个例子的一个推论是，递归类型的存在破坏了强正规化性质：利用 `fixT` 组合子，可以写出一个良类型项，将其应用于 `unit` 后求值便会发散。

```
divergeT = λ_:Unit. fixT (λx:T. x);
▶ divergeT : Unit → T
```

此外，既然对每个类型 $T$ 都能得到这样的项（即 `divergeT unit`），这个系统中的每个类型就都有居留项，这与 $lambda_(arrow)$ 不同。#footnote[这一事实使带递归类型的系统无法用作逻辑：按 Curry–Howard 对应（见 §9.4），若把类型 $T$ 解释为逻辑命题，把“类型 $T$ 有居留项”读作“命题 $T$ 可证”，那么每个类型都有居留项就意味着该逻辑中的每个命题都可证——也就是说，这个逻辑是不一致的。]

=== 再访无类型 λ 演算

或许最能展现递归类型威力的事实在于，我们可以以良类型的方式，将整个无类型 λ 演算嵌入一门带递归类型的静态类型语言中。令 `D` 为如下类型：#footnote[熟悉指称语义的读者会注意到，`D` 的定义恰好就是纯 λ 演算语义模型中所用*通用域*的定义性质。]

```
D = μX.X→X;
```

如下定义“注入函数” `lam`，将从 `D` 到 `D` 的函数映射为 `D` 的元素：

```
lam = λf:D→D. f as D;
▶ lam : D
```

要将 `D` 的一个元素应用于另一个元素，只需展开第一个元素的类型以得到函数，再将其应用于第二个元素：

```
ap = λf:D. λa:D. f a;
▶ ap : D
```

现在，设 $M$ 是仅含变量、抽象和应用的闭 λ 项。我们可以如下统一地构造一个表示 $M$ 的 `D` 元素，记作 $M^star$：

$ x^star &= x \
  (lambda x . M)^star &= "lam" space (lambda x : "D" . M^star) \
  (M space N)^star &= "ap" space M^star space N^star $

例如，下面将上述无类型按名调用不动点组合子表示为 `D` 的元素：

```
fixD = lam (λf:D.
          ap (lam (λx:D. ap f (ap x x)))
             (lam (λx:D. ap f (ap x x))));
▶ fixD : D
```

纯 λ 演算的这一嵌入还可以扩展，以纳入数等特性。我们将 `D` 的定义改为一个变体类型，其中一个标签用于数，另一个用于函数：

```
D = μX. <nat:Nat, fn:X→X>;
```

也就是说，`D` 的元素要么是数，要么是从 `D` 到 `D` 的函数，分别以 `nat` 和 `fn` 标记。构造子 `lam` 的实现与之前基本相同：

```
lam = λf:D→D. <fn=f> as D;
▶ lam : (D→D) → D
```

不过，`ap` 的实现却有一处颇有意思的差别：

```
ap = λf:D. λa:D.
         case f of
           <nat=n> ⇒ divergeD unit
         | <fn=f> ⇒ f a;
▶ ap : D → D → D
```

在将 `f` 应用于 `a` 之前，需要先用 `case` 从 `f` 中取出函数。这迫使我们明确规定：当 `f` *并非*函数时，应用应如何表现。（本例只是令其发散，也可以选择抛出异常。）请注意，此处的标签检查与 Scheme 等动态类型语言实现中的运行时标签检查何其相似。在这个意义上，可以说有类型计算“包含”了无类型或动态类型计算。

要在 `D` 的元素上定义后继函数，也需要类似的标签检查：

```
suc = λf:D. case f of
                  <nat=n> ⇒ (<nat=succ n> as D)
                | <fn=f> ⇒ divergeD unit;
▶ suc : D → D
```

将 `0` 注入 `D` 则十分简单：

```
zro = <nat=0> as D;
▶ zro : D
```

*20.1.4　习题〔★〕*　用布尔值和条件式扩展这一编码，将项 `if false then 1 else 0` 和 `if false then 1 else false` 编码为 `D` 的元素。对这些项求值时会发生什么？□

*20.1.5　习题〔推荐，★★〕*　扩充数据类型 `D`，使之包含记录，

```
D = μX. <nat:Nat, fn:X→X, rcd:Nat→X>;
```

并实现记录构造与字段投影。为简单起见，以自然数作为字段标签——也就是说，将记录表示为从自然数到 `D` 元素的函数。用 `fullequirec` 检查器测试你的扩展。□

== 20.2　形式化 <tapl-20-2>

在类型系统文献中，处理递归类型有两种基本方法。它们的本质区别体现在对一个简单问题的回答上：类型 $mu X . T$ 与它的一步展开之间是什么关系？例如，`NatList` 与 `<nil:Unit,cons:{Nat,NatList}>` 之间是什么关系？

#rule-figure("20-1", [iso-recursive 类型（$lambda mu$）], [$-> mu$], basis: [扩展 $lambda_arrow$（图 9-1）])[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), ($"fold" [T] thin t$, [折叠]), ($"unfold" [T] thin t$, [展开]))),
  ($v$, [值：], (($dots.h$, []), ($"fold" [T] thin v$, [折叠值]))),
  ($T$, [类型：], (($dots.h$, []), ($X$, [类型变量]), ($mu X . T$, [递归类型]))),
)
*新增求值规则*　$t arrow.long t'$
$ "unfold"[S] ("fold"[T] space v_1) arrow.long v_1 quad ("E-UnfldFld") $
$ frac(t_1 arrow.long t'_1, "fold"[T] space t_1 arrow.long "fold"[T] space t'_1) quad ("E-Fld") $
$ frac(t_1 arrow.long t'_1, "unfold"[T] space t_1 arrow.long "unfold"[T] space t'_1) quad ("E-Unfld") $

*新增定型规则*　$Gamma tack.r t : T$
$ frac(U = mu X . T_1 quad Gamma tack.r t_1 : [X arrow.bar U]T_1, Gamma tack.r "fold"[U] space t_1 : U) quad ("T-Fld") $
$ frac(U = mu X . T_1 quad Gamma tack.r t_1 : U, Gamma tack.r "unfold"[U] space t_1 : [X arrow.bar U]T_1) quad ("T-Unfld") $
]

+ *equi-recursive* 方法把这两个类型表达式视为*定义上相等*——可在任何上下文中互换——因为它们表示同一棵无穷树。#footnote[从 μ 类型到其无穷树展开的映射在 §21.8 中精确定义。]如果某个函数期待其中一种类型作参数，而实际传入的是另一种类型的项，确保该项被接受（以及类似情形）就是类型检查器的职责。
  
  equi-recursive 处理的好处在于，对我们已经熟悉的那些系统的声明式表述而言，唯一的改动就是允许类型表达式为无穷。#footnote[严格地说，应当是*正则*的无穷类型——见 §21.7。]只要已有的定义、安全性定理和证明不依赖于在类型表达式上做归纳（这显然不再可行），就全都可以原样保留。
  
  当然，equi-recursive 类型的*实现*需要下一番功夫，因为类型检查算法无法直接处理无穷结构。具体如何做到这一点，正是第 21 章的主题。
+ *iso-recursive* 方法则把递归类型与其展开视为不同但*同构*的类型。
  
  形式上，递归类型 $mu X . T$ 的展开是如下得到的类型：取主体 $T$，用整个递归类型代换 $X$ 的所有自由出现——用标准代换记号写就是 $[X arrow.bar (mu X . T)]T$。例如，类型 `NatList`，即
  ```
  μX.<nil:Unit,cons:{Nat,X}>
  ```
  展开为
  ```
  <nil:Unit, cons:{Nat, μX.<nil:Unit,cons:{Nat,X}>}>
  ```
  在 iso-recursive 类型系统中，对每个递归类型 $mu X . T$ 引入一对函数
  $ "unfold"[mu X . T] &: mu X . T arrow [X arrow.bar mu X . T]T \
    "fold"[mu X . T] &: [X arrow.bar mu X . T]T arrow mu X . T $
  它们在两个类型之间来回映射值，以此“见证这一同构”：
  
  #align(center)[$mu X . T attach(stretch(arrow.r), t: "unfold"[mu X . T]) [X arrow.bar mu X . T]T$ \
  $mu X . T attach(stretch(arrow.l), b: "fold"[mu X . T]) [X arrow.bar mu X . T]T$]
  
  语言将 `fold` 与 `unfold` 映射作为原语提供，见图 20-1。求值规则 E-UnfldFld 刻画了二者构成同构这一事实：当一个 `fold` 遇到对应的 `unfold` 时，该规则便将二者抵消。（求值规则并不要求 `fold` 和 `unfold` 上的类型标注相同，因为核实这一约束需要在运行时调用类型检查器。不过，在良类型程序的求值过程中，每当用到 E-UnfldFld 时，这两个类型标注*必然*相等。）

这两种方法在理论研究和程序设计语言设计中均获广泛应用。equi-recursive 风格或许更为直观，但对类型检查器的要求也更高：它实际上必须推断出 `fold` 和 `unfold` 标注应当出现在何处。此外，equi-recursive 类型与有界量化、类型算子等其他高级类型特性之间的相互作用可能相当复杂，会引发显著的理论困难（如 Ghelli，1993；Colazzo 和 Ghelli，1999），甚至导致不可判定的类型检查问题（Solomon，1978）。

iso-recursive 风格在记法上稍重，程序里凡用到递归类型之处，都要配以 `fold` 和 `unfold` 指令。但在实践中，这些标注常可与其他标注合并而“隐藏”起来。例如，在 ML 家族语言中，每个 `datatype` 定义都会隐式引入一个递归类型。每次使用其中一个构造子来构建该数据类型的值时，都隐含一次 `fold`；而在模式匹配中每次出现构造子时，则隐式触发一次 `unfold`。同样，在 Java 中每个类定义都会隐式引入一个递归类型，对对象调用方法就涉及一次隐式的 `unfold`。这种恰到好处的机制重合，使 iso-recursive 风格在实践中颇为顺手。

例如，下面给出 `NatList` 的 iso-recursive 形式。首先，为 `NatList` 的展开形式定义一个缩写会很方便：

```
NLBody = <nil:Unit, cons:{Nat,NatList}>;
```

现在定义 `nil` 时，先构建一个 `NLBody` 型变体，再折叠为 `NatList`；`cons` 类似。

```
nil = fold [NatList] (<nil=unit> as NLBody);
cons = λn:Nat. λl:NatList. fold [NatList] <cons={n,l}> as NLBody;
```

反过来，`isnil`、`hd` 和 `tl` 的定义需要接受一个 `NatList` 并将其视作变体，以便对其标签做分情况分析。这通过展开参数 `l` 来实现：

```
isnil = λl:NatList.
         case unfold [NatList] l of
           <nil=u> ⇒ true
         | <cons=p> ⇒ false;
hd = λl:NatList.
       case unfold [NatList] l of
         <nil=u> ⇒ 0
       | <cons=p> ⇒ p.1;
tl = λl:NatList.
       case unfold [NatList] l of
         <nil=u> ⇒ l
       | <cons=p> ⇒ p.2;
```

*20.2.1　习题〔推荐，★★〕*　用显式的 `fold` 和 `unfold` 标注改写 §20.1 中的其他一些例子（特别是 #link(<tapl-20-1>)[§20.1] 的 `fixT` 例子），并用 `fullisorec` 检查器加以验证。□

*20.2.2　习题〔★★，↛〕*　为 iso-recursive 系统的进展性与保持性定理给出证明概要。□

== 20.3　子类型 <tapl-20-3>

本章需要讨论的最后一个问题，是如何将递归类型与子类型结合起来——子类型正是我们迄今见过的对简单类型 λ 演算的另一项主要改进。例如，假设类型 `Even` 是 `Nat` 的子类型，那么类型 $mu X . "Nat" arrow ("Even" times X)$ 与 $mu X . "Even" arrow ("Nat" times X)$ 之间应当是什么关系？

理解这类问题，最简单的办法是“取极限”来看，即采用 equi-recursive 的处理方式。在本例中，两个类型的居留元素都可以看作简单的反应式进程（参见 #link(<tapl-20-1>)[§20.1]）：给它一个数，便返回另一个数以及一个准备好继续接收数的新进程，如此往复。属于第一个类型的进程总是产生偶数，并能接受任意自然数；属于第二个类型的进程产生任意自然数，但要求传入的总是偶数。无论对函数必须接受的参数，还是对函数可以返回的结果，第一个类型的要求都更为严格，因此从直觉上我们预期第一个类型是第二个类型的子类型。可以用下图概括这一推导：

#fit(66%, trees.recursive-subtyping)

这一直观论证能否精确化？当然可以，且看第 21 章。

== 20.4　注记 <tapl-20-4>

计算机科学中的递归类型至少可以追溯到 Morris（1968）。Huet（1976）以及 MacQueen、Plotkin 和 Sethi（1986）的早期论文确立了无子类型情形下递归类型的基本语法与语义性质，Cardone 和 Coppo（1991）汇集了这些结果。Courcelle（1983）综述了无穷树与正则树的性质。#footnote[译注：作者勘误还补列了 Claude Pair 于 1970 年 3 月发表在《Algol Bulletin》第 31 期的论文，它可能是最早证明 equi-recursive 类型相等性可判定的文献。]Abadi 和 Fiore（1996）探讨了 iso-recursive 系统与 equi-recursive 系统的关系。关于带子类型的递归类型，更多引用见 §21.12。

Morris（1968，第 122–124 页）最先注意到，可以用递归类型构造一个良类型的项层 `fix` 算子（§20.1）。

递归类型的这两种形式化方式自该领域最初的研究起便已存在，但 *iso-recursive* 与 *equi-recursive* 这两个贴切易记的术语则是较近才由 Crary、Harper 和 Puri（1999）创造的。
