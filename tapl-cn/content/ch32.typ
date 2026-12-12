#import "figures/rules.typ": added, grammar, rule-figure, section

= 第 32 章　案例研究：纯函数式对象 <tapl-32>

最后一个案例研究继续发展*存在对象模型*。§24.2 曾简要介绍这一模型，说明了如何将存在包视作简单对象，并将这种抽象风格的性质与用存在类型实现传统抽象数据类型的做法加以对比。本章借助前几章建立的工具（类型算子与高阶子类型），再加上 §32.7 将引入的一项新特性——*多态更新*，把这些简单的存在对象扩展为一套编程手法，使其具备完备面向对象编程的灵活性，包括类与继承。#footnote[本章的例子均为带记录（图 11-7）、数（图 8-2）和多态更新（图 32-1）的 $F^omega_(<:)$ 项（图 31-1）。配套的 OCaml 实现为 `fullupdate`。]

== 32.1　简单对象 <tapl-32-1>

先回顾 §24.2 中纯函数式 `Counter` 对象的类型：

```
Counter = {∃X, {state:X, methods:{get:X→Nat,inc:X→X}}};
```

该类型的元素都是存在包，包含一个隐藏的*状态类型* $X$、一个类型为 $X$ 的*状态*，以及一个类型为 `{get:X→Nat,inc:X→X}` 的*方法*记录。

在本章开头几节，所有对象都以 `{x:Nat}` 作为表示类型。（§32.8 将说明如何定义含多个实例变量的对象，以及如何编写增添新实例变量的类。）下文凡涉及内部状态类型，均统一使用缩写 `CounterR`：

```
CounterR = {x:Nat};
```

计数器对象是 `Counter` 类型的元素，按存在引入规则（图 24-1 的 T-Pack）定义：

```
   c = {*CounterR,
        {state = {x=5},
         methods = {get = λr:CounterR. r.x,
                    inc = λr:CounterR. {x=succ(r.x)}}}} as Counter;
▶ c : Counter
```

调用 `Counter` 的方法时，需先将它解包，从 `methods` 中选出相应字段，再将其应用于状态：

```
   sendget = λc:Counter.
     let {X,body} = c in
     body.methods.get(body.state);
▶ sendget : Counter → Nat
```

对于 `inc` 操作（它必须返回一个新对象，而不只是裸露的数），还须在最后将所得的新状态与原对象的表示类型和方法重新打包成新对象：

```
   sendinc = λc:Counter.
     let {X,body} = c in
     {*X,
      {state = body.methods.inc(body.state),
       methods = body.methods}} as Counter;
▶ sendinc : Counter → Counter
```

借助这些基本函数，就能构造出更复杂的项来操纵 `Counter` 对象：

```
   addthree = λc:Counter. sendinc (sendinc (sendinc c));
▶ addthree : Counter → Counter
```

== 32.2　子类型 <tapl-32-2>

这种对象的存在类型编码有一项可喜之处：对象类型之间预期的子类型包含关系，可直接由存在类型与记录的子类型规则推出。为此，先回顾图 26-3 中存在类型的子类型规则：#footnote[这里只用到该规则的 kernel 变体，并不需要 full 版本的更强能力。事实上，本章压根用不到*有界*存在类型——用到的所有存在量词均以 `Top` 为界。]

$ frac(Gamma"," X "<:" U tack S_2 "<:" T_2, Gamma tack { exists X "<:" U","S_2} "<:" { exists X "<:" U","T_2}) quad ("S-Some") $

由此立即可知，若定义一个比 `Counter` 方法更多的对象类型，例如

```
ResetCounter =
   {∃X, {state:X, methods:{get: X→Nat, inc:X→X, reset:X→X}}};
```

它便会是 `Counter` 的子类型，即 `ResetCounter <: Counter`。这意味着，若定义一个可复位计数器对象

```
   rc = {*CounterR,
         {state = {x=0},
          methods = {get = λr:CounterR. r.x,
                     inc = λr:CounterR. {x=succ(r.x)},
                     reset = λr:CounterR. {x=0}}}} as ResetCounter;
▶ rc : ResetCounter
```

就能借助 subsumption 将它传给定义在 `Counter` 上的函数，如 `sendget`、`sendinc` 和 `addthree`：

```
   rc3 = addthree rc;
▶ rc3 : Counter
```

不过注意，这样做会损失类型信息：此处 `rc3` 的类型只是 `Counter`，而不是 `ResetCounter`。

== 32.3　有界量化 <tapl-32-3>

当然，第 26 章引入有界量化的动机，恰恰是 subsumption 导致的这类信息损失。不过，单靠有界量化本身还不够——要想用它来解决眼前的问题，还必须辅以额外的机制。

要看清缘由，注意到用有界量化细化 `sendinc` 类型的直观写法是 `∀C<:Counter. C→C`。只要手头有这一类型的 `sendinc`，就能把 `addthree` 改写为

```
   addthree = λC<:Counter. λc:C.
     sendinc [C] (sendinc [C] (sendinc [C] c));
▶ addthree : ∀C<:Counter. C → C
```

并将其应用于 `rc`，从而得到类型为 `ResetCounter` 的结果：

```
   rc3 = addthree [ResetCounter] rc;
▶ rc3 : ResetCounter
```

遗憾的是，这样的函数根本写不出来——确切地说，无法既让它具备预期的行为，又赋予它这一类型。当然，我们可以写出属于该类型的*恒等*函数，

```
   wrongsendinc = λC<:Counter. λc:C. c;
▶ wrongsendinc : ∀C<:Counter. C → C
```

但如果试图给前面 `sendinc` 的真正实现加上一层有界类型抽象来细化它，得到的代码就无法通过类型检查：

```
   sendinc =
     λC<:Counter. λc:C.
       let {X,body} = c in
       {*X,
        {state = body.methods.inc(body.state),
         methods = body.methods}}
       as C;
▶ 错误：此处需要存在类型
```

问题出在最后一行。标注 `as C` 告诉类型检查器：“将正在创建的包视作存在类型 $C$。”但 $C$ *并非*存在类型，而是一个类型变量。这不只是我们所定义的定型规则太过笨拙造成的无谓限制——比如规则“不知道”存在类型的每个子类型仍是存在类型之类。相反，给下面这个包

```
{*X,
 {state = body.methods.inc(body.state),
  methods = body.methods}}
```

赋予类型 $C$ 实际上是*错误*的。例如，注意到类型

```
{∃X, {state:X, methods:{get:X→Nat,inc:X→X}, junk:Bool}}
```

是 `Counter` 的子类型，但上面的包显然不具有这一类型：它缺少 `junk` 字段。因此，并非任取 `Counter` 的子类型 $C$，上述 `sendinc` 的主体都“实际上”具有类型 $C$（只可惜定型规则看不出来）。事实上，可以证明（例如借助 $F_(<:)$ 的指称模型，见 Robinson 和 Tennent，1988），在纯 $F_(<:)$ 中，形如 $∀ C "<:" T . C → C$ 的类型*只*包含恒等函数。

人们提出过几种弥补 $F_(<:)$ 这一不足的方案。一种是从 $F_(<:)$ 转向 $F^omega_(<:)$，借助高阶有界量化为 `sendinc` 这类函数赋予更精细的类型。另一种是保留类型 `∀C<:Counter.C→C`，但为语言增设可用于构造该类型非平凡成员的特性。最后一种办法是干脆给语言加上引用；不过这条路我们在第 27 章已经走过了，本章的目的是探索在纯函数式环境下究竟能做到什么，以及如何做到。

下文展开的方案结合了其中两种思路：先用 $F^omega_(<:)$ 解决刚才对对象类型作量化时遇到的问题，再引入一项称为*多态记录更新*的新原语（§32.7 定义），用以解决处理实例变量时出现的相关问题（§32.8）。

== 32.4　接口类型 <tapl-32-4>

借助类型算子，我们可以把 `Counter` 拆成两部分的组合：

```
Counter = Object CounterM;
```

其中

```
CounterM = λR. {get: R→Nat, inc:R→R};
```

是一个 kind 为 `*⇒*` 的类型算子，表示计数器对象特有的方法接口；而

```
Object = λM::*⇒*. {∃X, {state:X, methods:M X}};
```

是一个 kind 为 `(*⇒*)⇒*` 的类型算子，刻画所有对象类型共有的结构。这样改写的效果，是将可变部分（方法接口）与对象的固定骨架（存在打包，以及状态和方法组成的序对）分离开来：前者需要允许子类型，后者则不能允许子类型，否则会妨碍重新打包。

要实现这种拆分，之所以需要对类型*算子*作有界量化，是因为即使方法接口提及了存在量词绑定的状态类型 $X$，只要把接口本身也对 $X$ 作抽象，就能将它从对象类型中抽取出来。接口由此变成一个“参数化的参数”。这种迭代式参数化既体现在 `Object` 的 kind 中，也体现在化简应用 `Object CounterM` 的步骤中：先将 `CounterM` 代入 `Object` 的主体，得到

```
{∃X, {state:X, methods:(λR. {get: R→Nat, inc:R→R}) X}}
```

再将 $X$ 代入 `CounterM` 的主体，得到 `{∃X, {state:X, methods:{get:X→Nat,inc:X→X}}}`。若以同样方式拆分 `ResetCounter`，

```
ResetCounterM = λR. {get: R→Nat, inc:R→R, reset:R→R};
ResetCounter = Object ResetCounterM;
```

那么不仅仍像先前那样有 `ResetCounter <: Counter`，由前述类型算子的子类型规则还能得到 `ResetCounterM <: CounterM`。换言之，将对象类型拆分为通用框架与特定接口之后，我们便得到一种有实际意义的*接口子类型*关系，独立于完整对象类型之间的子类型关系。

无论在概念上还是技术上，接口子类型都与 *matching* 这一思想密切相关；后者由 Bruce 等（1997）引入，并由 Abadi 和 Cardelli（1995，1996）作了进一步研究。

== 32.5　向对象发送消息 <tapl-32-5>

现在我们可以修复 §32.3 中出错的 `sendinc` 了：让它对 `CounterM` 的*子接口*作抽象，而不是对 `Counter` 的*子类型*作抽象。

```
   sendinc =
     λM<:CounterM. λc:Object M.
       let {X, b} = c in
       {*X,
        {state = b.methods.inc(b.state),
         methods = b.methods}}
       as Object M;
▶ sendinc : ∀M<:CounterM. Object M → Object M
```

直观地说，`sendinc` 的类型可以读作：“给我一个细化了计数器接口的对象接口，再给我一个具有该接口的对象，我就还你另一个具有同一接口的对象。”

*32.5.1　习题〔★〕*　为什么这里的 `sendinc` 是良类型的，而前一个版本却不是？□

要调用计数器对象与可复位计数器对象的方法，只需用适当的接口签名 `CounterM` 或 `ResetCounterM` 实例化多态的方法调用函数（假设 `sendget` 和 `sendreset` 已依样定义）：

```
   sendget [CounterM] (sendinc [CounterM] c);
▶ 6 : Nat
   sendget [ResetCounterM]
     (sendreset [ResetCounterM]
        (sendinc [ResetCounterM] rc));
▶ 0 : Nat
```

*32.5.2　习题〔推荐，★★〕*　定义 `sendget` 和 `sendreset`。□

== 32.6　简单的类 <tapl-32-6>

现在我们来考察类。和第 18 章一样，先从不含 `self` 的*简单类*谈起。

在 §18.6 的命令式对象编码中，对象只是方法记录，而简单类被定义为从状态到对象的函数——用来制造多个方法相同、各自拥有新分配的一组实例变量的对象。在本章中，对象不只是方法记录，还包含表示类型与状态。另一方面，由于这是纯函数式模型，每个方法都以状态作为参数（并在需要时返回更新后的状态，再由发送消息的代码将其打包成新对象）#footnote[译注：原书说方法在需要时“返回带有更新后状态的对象”。按本章的编码，方法返回的是新状态，打包成对象由发送消息的代码完成（参见 §32.1 中 `inc` 的例子），故译文按此改写。]，因此创建对象时无需把状态传给类。事实上，只要仍假定所有对象共用同一种表示类型，这里的类就可以直接看作一条方法记录：

```
   counterClass =
     {get = λr:CounterR. r.x,
      inc = λr:CounterR. {x=succ(r.x)}}
     as {get: CounterR→Nat, inc:CounterR→CounterR};
▶ counterClass : {get:CounterR→Nat, inc:CounterR→CounterR}
```

也可以用 `CounterM` 算子把标注写得更简洁：

```
   counterClass =
     {get = λr:CounterR. r.x,
      inc = λr:CounterR. {x=succ(r.x)}}
     as CounterM CounterR;
▶ counterClass : CounterM CounterR
```

要构造这种类的实例，只需提供状态的初始值，并将其与方法（即该类本身）一起打包成对象：

```
   c = {*CounterR,
        {state = {x=0},
         methods = counterClass}}
       as Counter;
▶ c : Counter
```

定义子类同样很简单，只需构造一条新的方法记录，并从先前定义好的方法记录中复制部分字段：

```
   resetCounterClass =
     let super = counterClass in
     {get = super.get,
      inc = super.inc,
      reset = λr:CounterR. {x=0}}
     as ResetCounterM CounterR;
▶ resetCounterClass : ResetCounterM CounterR
```

要将这些简单类推广到足以处理第 18 章末尾那类例子，还需要两样东西：在子类中添加新实例变量的能力，以及对 `self` 的处理机制。接下来两节讨论前者，§32.9 将以对 `self` 的处理收束本章。

== 32.7　多态更新 <tapl-32-7>

为了给类添加实例变量，我们需要引入一项新机制——记录字段的*多态更新*原语，以及对记录类型的相应细化。之所以需要这些特性，是因为若允许不同类拥有不同的实例变量，就必须让超类对其子类的实例变量保持多态。下面来看看这是如何发生的。

假设要为 `resetCounterClass` 定义一个子类，增添 `backup` 方法以保存计数器的当前值，并将 `reset` 的行为改为恢复到备份值，而非恢复到固定的初始值。为保存这个值，我们需要把状态类型从 `{x:Nat}` 扩充为 `{x:Nat, old:Nat}`。表示上的差异立刻带来了一个技术困难：在定义 `backupCounterClass` 时，能否复用 `resetCounterClass` 的 `inc` 方法，取决于该方法在两个类中的行为是否相同。然而，一旦实例变量集合不同，其行为就*并不*完全相同：`ResetCounter` 的 `inc` 接受 `{x:Nat}` 类型的状态并返回同类型的新状态，而 `BackupCounter` 的 `inc` 输入与输出的状态类型均为 `{x:Nat,old:Nat}`。

要解决这一困难，只需注意到：`inc` 方法其实不必知道状态类型究竟*是* `{x:Nat}` 还是 `{x:Nat,old:Nat}`，只需知道状态*包含*实例变量 `x`。换言之，我们可以为这两种方法统一赋予类型 `∀S<:{x:Nat}.S→S`。

现在，状态层面上出现了与 §32.3 中整个对象相同的问题：在目前的语言中，类型 `∀S<:{x:Nat}.S→S` 只包含恒等函数。为克服这一困难，同样需要某种支持更精细有界量化的机制；此处最直接的做法，是增设记录字段的*多态更新*原语。#footnote[与前面一样，其实还有多种办法能达到类似效果——既可以引入不同的原语（§32.10 列举了几种），也可以像 Pierce 和 Turner（1994）那样运用多态，后者记法更繁重，但理论上更为基础。这里选用多态更新，是看中它简洁明了，也自然契合后续示例。]若 $r$ 是含类型为 $T$ 的字段 `x` 的记录，$t$ 是类型为 $T$ 的项，记 `r←x=t` 表示“与 $r$ 相同、仅 `x` 字段值为 $t$ 的记录”。注意，这是一种纯函数式的更新操作——它并不修改 $r$，而是制作一份仅 `x` 字段不同的副本。

利用这一记录更新原语，实现 `inc` 方法体预期行为的函数大致可以写作：

```
f = λX<:{a:Nat}. λr:X. r←a = succ(r.a);
```

不过这里要稍加小心。更新算子的一条朴素定型规则如下：

$ frac(Gamma tack r : R quad Gamma tack R "<:" {l_j : T_j} quad Gamma tack t : T_j, Gamma tack r <- l_j=t : R) $

但这条规则并不满足可靠性。例如，假设有

```
s = {x={a=5,b=6},y=true};
```

因为 `s : {x:{a:Nat,b:Nat},y:Bool}` 且 `{x:{a:Nat,b:Nat},y:Bool} <: {x:{a:Nat}}`，上述规则将允许我们推导出

```
s←x={a=8} : {x:{a:Nat,b:Nat},y:Bool}
```

这是错误的，因为 `s←x={a=8}` 会归约为 `{x={a=8},y=true}`。

问题源于在 `x` 字段上使用深度子类型推导出 `{x:{a:Nat,b:Nat},y:Bool} <: {x:{a:Nat}}`。对于可能被更新的字段，不应允许深度子类型；只需采用一个简便办法——给这类字段加上特殊标记 `#`——就能做到这一点。

#rule-figure("32-1", [多态更新], [$-> forall "<:" "Top" {}$ #added[$<-$]], basis: [基于带记录（图 11-7）的 $F_(<:)$（图 26-1）], breakable: true)[
#section[新增语法形式]
#grammar(
  ($t$, [项：], (($dots.h$, []), (${#added[$iota_i$] thin l_i = t_i^(i in 1..n)}$, [记录]), (added($t <- l = t$), added[字段更新]))),
  ($T$, [类型：], (($dots.h$, []), (${#added[$iota_i$] thin l_i : T_i^(i in 1..n)}$, [记录类型]))),
  (added($iota$), added[变性标签：], ((added($\#$), added[不变（可更新）字段]), (added[（省略）], added[协变（固定）字段]))),
)
#section[新增求值规则][$t --> t'$]
$ #added[$display({#added[$iota_j$] thin l_j = v_j^(j in 1..n)} <- l_i = v --> {#added[$iota_j$] thin l_j = v_j^(j in 1..i-1)"," #added[$iota_i$] thin l_i = v"," #added[$iota_k$] thin l_k = v_k^(k in i+1..n)})$] quad ("E-UpdateV") $
$ #added[$display(frac(t_1 --> t'_1, t_1 <- l_i = t_2 --> t'_1 <- l_i = t_2))$] $
$ #added[$display(frac(t_2 --> t'_2, v_1 <- l_i = t_2 --> v_1 <- l_i = t'_2))$] $
$ {#added[$iota_i$] thin l_i = v_i^(i in 1..n)}.l_j --> v_j quad ("E-ProjRcd") $
$ frac(t_j --> t'_j, {#added[$iota_i$] thin l_i = v_i^(i in 1..j-1)"," #added[$iota_j$] thin l_j = t_j"," #added[$iota_k$] thin l_k = t_k^(k in j+1..n)} \ --> {#added[$iota_i$] thin l_i = v_i^(i in 1..j-1)"," #added[$iota_j$] thin l_j = t'_j"," #added[$iota_k$] thin l_k = t_k^(k in j+1..n)}) quad ("E-Rcd") $
#section[新增子类型规则][$Gamma tack S "<:" T$]
$ Gamma tack {#added[$iota_i$] thin l_i : T_i^(i in 1..n+k)} "<:" {#added[$iota_i$] thin l_i : T_i^(i in 1..n)} quad ("S-RcdWidth") $
$ frac("对每个" i quad Gamma tack S_i "<:" T_i quad #added[$"若" iota_i = \#"，则" Gamma tack T_i "<:" S_i$], Gamma tack {#added[$iota_i$] thin l_i : S_i^(i in 1..n)} "<:" {#added[$iota_i$] thin l_i : T_i^(i in 1..n)}) quad ("S-RcdDepth") $
$ #added[$display(Gamma tack {dots \# l_i : S_i dots} "<:" {dots l_i : S_i dots})$] quad ("S-RcdVariance") $
#section[新增定型规则][$Gamma tack t : T$]
$ frac("对每个" i quad Gamma tack t_i : T_i, Gamma tack {#added[$iota_i$] thin l_i = t_i^(i in 1..n)} : {#added[$iota_i$] thin l_i : T_i^(i in 1..n)}) quad ("T-Rcd") $
$ frac(Gamma tack t_1 : {#added[$iota_i$] thin l_i : T_i^(i in 1..n)}, Gamma tack t_1.l_j : T_j) quad ("T-Proj") $
$ #added[$display(frac(Gamma tack r : R quad Gamma tack R "<:" {\# l_j : T_j} quad Gamma tack t : T_j, Gamma tack r <- l_j = t : R))$] quad ("T-Update") $
]

图 32-1 给出了这类“可更新记录”以及更新操作本身的规则。#footnote[译注：原书图 32-1 省略了两处与变性标签 $iota_i$ 相关的细化规则：其一，“新增语法形式”未列出带变性标签的记录值产生式 $v ::= dots.h bar.v {iota_i thin l_i = v_i^(i in 1..n)}$（求值规则 E-UpdateV、E-ProjRcd 与 E-Rcd 均隐含使用该形式）；其二，“新增子类型规则”未列出带变性标签的记录置换规则 S-RcdPerm（即图 15-3 中 S-RcdPerm 在重排字段时同时保留各字段的变性标签 $iota_i$），而下文 `backupCounterClass`、`instrCounterClass` 等例均需借助该规则推导子类型。此外，图中两条未命名的字段更新同余规则为译者所补，原书只给出 E-UpdateV；原书说“规则 E-Update 实现更新操作”，译文相应改写为“E-UpdateV 实现了两个操作数均为值时的更新步骤”。]我们细化记录类型的语法，为每个字段附上一个*变性标签*，用以指明是否允许深度子类型：`#` 禁止在该字段上进行子类型变化，空字符串则允许（选用空字符串意味着无标记记录的行为与先前完全一致）。细化后的深度子类型规则 S-RcdDepth 仅在无标记字段上允许子类型变化。最后，新增的子类型规则 S-RcdVariance 允许将字段标记由 `#` 改为空字符串——换言之，“忘记”某个字段是可更新的。更新原语的定型规则要求被替换的字段带有 `#` 标记。规则 E-UpdateV 实现了两个操作数均为值时的更新步骤。

上面的函数 `f` 现在写作

```
   f = λX<:{#a:Nat}. λr:X. r←a = succ(r.a);
▶ f : ∀X<:{#a:Nat}. X → X
```

用法如下：

```
   r = {#a=0, b=true};
   f [{#a:Nat,b:Bool}] r;
▶ {#a=1, b=true} : {#a:Nat, b:Bool}
```

更新操作的可靠性基于细化后子类型关系的下述观察：

*32.7.1　事实*　若 $⊢ R "<:" \{\# l : T_1\}$，则 $R = \{dots \# l : R_1 dots\}$，且 $⊢ R_1 "<:" T_1$ 与 $⊢ T_1 "<:" R_1$ 均成立。□

*32.7.2　习题〔推荐，★★★〕*　最小定型性质对该演算是否成立？若成立，请证明之；否则，设法加以修补。□

== 32.8　添加实例变量 <tapl-32-8>

利用上一节的特性，我们可以写出对内部状态类型多态的 `counterClass`：

```
   CounterR = {#x:Nat};
   counterClass =
     λR<:CounterR.
       {get = λs:R. s.x,
        inc = λs:R. s←x=succ(s.x)}
       as CounterM R;
▶ counterClass : ∀R<:CounterR. CounterM R
```

要由新的 `counterClass` 构造对象，只需提供 `CounterR` 作为表示类型：

```
   c = {*CounterR,
        {state = {#x=0},
         methods = counterClass [CounterR]}}
       as Object CounterM;
▶ c : Counter
```

注意，由新类构造出的对象仍具有与前面相同的类型 `Counter = Object CounterM`：对实例变量处理方式的改动完全局限于类内部。前面的方法调用函数也同样适用于由新类实例化的对象。

`resetCounterClass` 也可依样编写：

```
   resetCounterClass =
     λR<:CounterR.
       let super = counterClass [R] in
       {get = super.get,
        inc = super.inc,
        reset = λs:R. s←x=0}
       as ResetCounterM R;
▶ resetCounterClass : ∀R<:CounterR. ResetCounterM R
```

最后，我们终于可以编写 `backupCounterClass`，这一次对 `BackupCounterR` 的子类型作抽象（这也正是前面一整套设计的初衷）：

```
   BackupCounterM = λR. {get:R→Nat,inc:R→R,reset:R→R,backup:R→R};
   BackupCounterR = {#x:Nat,#old:Nat};
   backupCounterClass =
     λR<:BackupCounterR.
       let super = resetCounterClass [R] in
       {get = super.get,
        inc = super.inc,
        reset = λs:R. s←x=s.old,
        backup = λs:R. s←old=s.x}
       as BackupCounterM R;
▶ backupCounterClass : ∀R<:BackupCounterR. BackupCounterM R
```

== 32.9　带 self 的类 <tapl-32-9>

§18.9 说明了怎样扩充命令式的类，让同一个类的方法可以彼此递归引用。在纯函数式环境下，这一扩充同样有意义。

我们首先让 `counterClass` 对一组适用于同一表示类型 $R$ 的方法 `self` 作抽象：

```
counterClass =
  λR<:CounterR.
  λself: Unit→CounterM R.
  λ_:Unit.
    {get = λs:R. s.x,
     inc = λs:R. s←x=succ(s.x)}
    as CounterM R;
```

与 §18.11 一样，类的 `Unit` 实参用于在通过 `fix` 构造对象方法时推迟求值，`self` 的类型中也包含与之匹配的 `Unit` 抽象。

要由此类构造对象，只需取函数 `counterClass [CounterR]` 的不动点，再将其应用于 `unit`：

```
   c = {*CounterR,
        {state = {#x=0},
         methods = fix (counterClass [CounterR]) unit}}
       as Object CounterM;
▶ c : Counter
```

接下来定义提供 `set` 操作的子类，其接口如下：

```
SetCounterM = λR. {get: R→Nat, set:R→Nat→R, inc:R→R};
```

`setCounterClass` 的实现定义了 `set` 方法，并在实现 `inc` 时使用 `self` 中的 `set` 和 `get` 方法：

```
setCounterClass =
  λR<:CounterR.
  λself: Unit→SetCounterM R.
  λ_:Unit.
    let super = counterClass [R] self unit in
    {get = super.get,
     set = λs:R. λn:Nat. s←x=n,
     inc = λs:R. (self unit).set s (succ((self unit).get s))}
    as SetCounterM R;
```

最后，综合运用本章的全部机制，我们可以构造带访问计数的计数器子类，其 `set` 操作会统计自身被调用的次数：

```
InstrCounterM =
  λR. {get: R→Nat, set:R→Nat→R, inc:R→R, accesses:R→Nat};
InstrCounterR = {#x:Nat,#count:Nat};
instrCounterClass =
  λR<:InstrCounterR.
  λself: Unit→InstrCounterM R.
  λ_:Unit.
    let super = setCounterClass [R] self unit in
    {get = super.get,
     set = λs:R. λn:Nat.
       let r = super.set s n in
       r←count=succ(r.count),
     inc = super.inc,
     accesses = λs:R. s.count}
    as InstrCounterM R;
```

注意，对 `inc` 的调用也会计入访问次数，因为 `inc` 是借助 `self` 中的 `set` 方法实现的。

最后，我们来构造一个带访问计数的计数器对象，并向它发送几条消息：

```
   ic = {*InstrCounterR,
         {state = {#x=0,#count=0},
          methods = fix (instrCounterClass [InstrCounterR]) unit}}
        as Object InstrCounterM;
▶ ic : Object InstrCounterM
   sendaccesses [InstrCounterM] (sendinc [InstrCounterM] ic);
▶ 1 : Nat
```

*32.9.1　习题〔推荐，★★★〕*　定义 `instrCounterClass` 的子类，为它添加 `backup` 和 `reset` 方法。□

== 32.10　注记 <tapl-32-10>

有类型 λ 演算中首个“纯函数式”的对象解释基于递归定义的记录，由 Cardelli（1984）引入，并由 Kamin 和 Reddy（Reddy，1988；Kamin 和 Reddy，1994）、Cook 和 Palsberg（1989）以及 Mitchell（1990a）以多种变体加以研究。这一模型的无类型形式相当有效地用于刻画无类型面向对象语言的指称语义；其有类型形式虽能编码个别的面向对象示例，但在为有类型面向对象语言提供统一解释时却遭遇困难。这一方向上最成功的尝试来自 Cook 及其合作者（Cook、Hill 和 Canning，1990；Canning、Cook、Hill 和 Olthoff，1989a；Canning、Cook、Hill、Olthoff 和 Mitchell，1989b）。

Pierce 和 Turner（1994）引入了一种编码，所依赖的类型系统只用存在类型，无需递归类型。由此，Hofmann 和 Pierce（1995b）首次在函数式演算中为对象给出了统一的、类型驱动的解释。在同一次会议上，Bruce（1994）发表了关于一门函数式面向对象语言语义的论文。该语义最初以直接映射到 $F^omega_(<:)$ 指称模型的形式给出，近来又被重新表述为同时依赖存在类型与递归类型的对象编码。与此同时，鉴于在 λ 演算中编码对象困难重重，Abadi 和 Cardelli（1996）引入了以对象为原语的演算。然而后来 Abadi、Cardelli 和 Viswanathan（1996）却发现，用有界存在类型与递归类型可以忠实编码该对象演算。相关进展的综述见 Bruce 等（1999）以及 Abadi 和 Cardelli（1996）。

Compagnoni 和 Pierce（1996）将本章的对象编码推广到了*多重继承*（即类可以拥有不止一个超类），其关键技术构想是用*交类型*（§15.7）扩充 $F^omega_(<:)$。

针对 §32.3 中看到的纯二阶有界量化的不足，已有许多方案。除本章讨论的高阶有界量化与多态记录更新原语外，还有其他几种风格的多态记录更新（Cardelli 和 Mitchell，1991；Cardelli，1992；Fisher 和 Mitchell，1996；Poll，1996），以及递归类型的*结构展开*（Abadi 和 Cardelli，1996）、*正子类型*（Hofmann 和 Pierce，1995a）、存在类型的*多态重新打包*（Pierce，1996）和*类型析构子*（Hofmann 和 Pierce，1998）。

Wand（1987，1988，1989b）、Rémy（1990，1989，1992）、Vouillon（2000，2001）等人沿着另一条路线，发展了基于*行变量多态*的做法，这构成了 OCaml 面向对象特性的基础（Rémy 和 Vouillon，1998）。

#quote(block: true, quotes: false, attribution: [Lewis Carroll])[“从开头开始，”国王非常庄重地说，“一直往下讲，讲到结尾，就停下。”]
