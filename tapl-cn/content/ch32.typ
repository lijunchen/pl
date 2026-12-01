= 第 32 章　案例研究：纯函数式对象 <tapl-32>

最后一个案例研究继续发展存在类型的对象模型。第 24.2 节曾简要介绍这个模型，说明了怎样把存在包看成简单对象，也比较了存在类型在构造对象和实现传统抽象数据类型这两种用法上的差别。本章利用前面几章发展出来的工具，即类型算子和高阶子类型，再加上第 32.7 节将介绍的一项新特性——多态更新，将这些简单的存在对象扩充为一组编程手法，具备完整面向对象编程的灵活性，包括类与继承。#footnote[本章的例子为带记录（图 11-7）、数（图 8-2）和多态更新（图 32-1）的 $F^omega_(<:)$ 项（图 31-1）。配套的 OCaml 实现为 fullupdate。]

== 32.1　简单对象 <tapl-32-1>

先回顾第 24.2 节中纯函数式 Counter 对象的类型。

```
Counter = {∃X, {state:X, methods:{get:X→Nat,inc:X→X}}};
```

其元素是包，其中有隐藏的状态类型 $X$、类型为 $X$ 的状态，以及类型为 `{get:X→Nat,inc:X→X}` 的方法记录。

在本章开头几节，我们以 `{x:Nat}` 作为所有对象的表示类型。（第 32.8 节将说明如何定义具有多个实例变量的对象，以及加入新实例变量的类。）提到内部状态类型时一律使用缩写 `CounterR = {x:Nat};`。

计数器对象是 Counter 类型的元素，按照存在引入规则（图 24-1 的 T-Pack）定义。

```
   c = {*CounterR,
        {state = {x=5},
         methods = {get = λr:CounterR. r.x,
                    inc = λr:CounterR. {x=succ(r.x)}}}} as Counter;
▶ c : Counter
```

要调用 Counter 的方法，需先解包，从 methods 选出相应字段，再把它应用到状态上。

```
   sendget = λc:Counter.
     let {X,body} = c in
     body.methods.get(body.state);
▶ sendget : Counter → Nat
```

inc 方法算出的是新状态。要让 sendinc 返回一个完整的新对象，还得将这个状态与原来的表示类型和方法重新打包。

```
   sendinc = λc:Counter.
     let {X,body} = c in
     {*X, {state = body.methods.inc(body.state),
           methods = body.methods}} as Counter;
▶ sendinc : Counter → Counter
```

这些基本函数可以用来构建操纵 Counter 对象的较复杂的项。

```
   addthree = λc:Counter. sendinc (sendinc (sendinc c));
▶ addthree : Counter → Counter
```

== 32.2　子类型 <tapl-32-2>

这种存在类型对象编码的一项好处是，对象类型之间预期的子类型包含关系可直接从存在类型和记录的子类型规则推出。回顾图 26-3 中存在类型的子类型规则。#footnote[这里只需要规则的 kernel 变体，full 变体的额外表达能力在此用不上。事实上本章甚至不需要有界存在类型，因为用到的所有存在量词都以 Top 为界。]

```
          Γ,X<:U ⊢ S₂ <: T₂
───────────────────────────────── (S-Some)
Γ ⊢ {∃X<:U,S₂} <: {∃X<:U,T₂}
```

由此立刻可知，若定义比 Counter 有更多方法的对象类型，例如

```
ResetCounter =
   {∃X, {state:X, methods:{get: X→Nat, inc:X→X, reset:X→X}}};
```

就有 `ResetCounter <: Counter`。这意味着，若定义一个可复位计数器对象，

```
   rc = {*CounterR,
         {state = {x=0},
          methods = {get = λr:CounterR. r.x,
                     inc = λr:CounterR. {x=succ(r.x)},
                     reset = λr:CounterR. {x=0}}}} as ResetCounter;
▶ rc : ResetCounter
```

就能通过 subsumption 规则将其传给在 Counter 上定义的函数，如 sendget、sendinc 和 addthree。

```
   rc3 = addthree rc;
▶ rc3 : Counter
```

这里丢失了一条类型信息。我们知道 rc3 的类型是 Counter，却再也无法从这个类型看出它还支持 reset。

== 32.3　有界量化 <tapl-32-3>

第 26 章引入有界量化的动机，恰是由 subsumption 导致的这类信息丢失。不过，单靠有界量化还不够解决眼前的问题，还需要进一步的机制。

要看清原因，注意用有界量化细化 sendinc 类型的自然做法是写成 `∀C<:Counter.C→C`。若能得到这一类型的 sendinc，就可这样写 addthree。

```
   addthree = λC<:Counter. λc:C.
     sendinc [C] (sendinc [C] (sendinc [C] c));
▶ addthree : ∀C<:Counter. C → C
```

将它应用于 rc 可得到 ResetCounter 类型的结果。

```
   rc3 = addthree [ResetCounter] rc;
▶ rc3 : ResetCounter
```

遗憾的是，写不出这样的函数，准确说来是无法既得到预期行为，又赋予它这个类型。当然可以写属于这一类型的恒等函数，

```
   wrongsendinc = λC<:Counter. λc:C. c;
▶ wrongsendinc : ∀C<:Counter. C → C
```

但若试图在上面 sendinc 的真正实现前加一个有界类型抽象，结果就过不了类型检查。

```
   sendinc =
     λC<:Counter. λc:C.
       let {X,body} = c in
       {*X, {state = body.methods.inc(body.state),
             methods = body.methods}} as C;
▶ 错误：此处需要存在类型
```

问题在最后一行。标注 `as C` 告诉类型检查器“用存在类型 $C$ 给正在创建的包标注类型”。但 $C$ 是类型变量，而非一个存在类型。这并非定型规则定得不够聪明造成的无谓限制，比如规则“不知道”存在类型的每个子类型仍是存在类型之类。实际上，若给下面这个包赋予类型 $C$，就真的会出错。

```
{*X,
 {state = body.methods.inc(body.state),
   methods = body.methods}}
```

例如，`{∃X,{state:X,methods:{get:X→Nat,inc:X→X},junk:Bool}}` 是 Counter 的子类型。上面这个包缺少 junk 字段，显然不具有这一类型。因此，并非任取 Counter 的子类型 $C$，上述 sendinc 的主体都“实际上”具有类型 $C$，只是定型规则看不出来。事实上，可以证明（例如借助 $F_(<:)$ 的指称模型，见 Robinson 和 Tennent，1988），在纯 $F_(<:)$ 中，形如 $∀ C "<:" T . C → C$ 的类型只包含恒等函数。

人们提出过几种弥补 $F_(<:)$ 这一不足的方法。一种是从 $F_(<:)$ 改为 $F^omega_(<:)$，借助高阶有界量化给 sendinc 这样的函数赋予更精细的类型。另一种是保留类型 `∀C<:Counter.C→C`，但给语言添加能构造该类型非平凡值的特性。最后，还可直接为语言加入引用，不过第 27 章已经走过这条路。本章希望考察纯函数式环境下能做到什么，以及如何做到。

下面的方案结合前两种方法：用 $F^omega_(<:)$ 解决刚才对对象类型量化时遇到的问题，再用多态记录更新这一新原语（第 32.7 节定义）解决处理实例变量时出现的相关问题（第 32.8 节）。

== 32.4　接口类型 <tapl-32-4>

有了类型算子，就可以先定义计数器的方法接口和对象的通用结构，再用二者定义 Counter。

```
CounterM = λR. {get:R→Nat, inc:R→R};
Object = λM::*⇒*. {∃X, {state:X, methods:M X}};
Counter = Object CounterM;
```

CounterM 是 kind 为 `*⇒*` 的算子，表示计数器对象特有的方法接口。Object 是 kind 为 `(*⇒*)⇒*` 的算子，刻画所有对象类型共同的结构。这样重写就能分开对象中可变的部分（方法接口）和固定的骨架（存在打包，以及状态和方法构成的序对）。我们希望前者允许子类型，后者若也允许，就会妨碍重新打包。

为做到这种拆分，需要在类型算子上作有界量化。方法接口虽然提及存在量词绑定的状态类型 $X$，但把接口本身对 $X$ 作抽象，就能从对象类型中将它抽取出来。接口于是成为一个“参数化的参数”。这种迭代式参数化既体现在 Object 的 kind 中，也体现在化简 `Object CounterM` 的步骤中。先将 CounterM 代入 Object 的主体，得到

```
{∃X,{state:X, methods:(λR.{get:R→Nat,inc:R→R}) X}}
```

再将 $X$ 代入 CounterM 的主体，得到 `{∃X,{state:X,methods:{get:X→Nat,inc:X→X}}}`。若以相同方式拆分 ResetCounter，

```
ResetCounterM = λR. {get: R→Nat, inc:R→R, reset:R→R};
ResetCounter = Object ResetCounterM;
```

除了仍有 `ResetCounter <: Counter`，由前述类型算子的子类型规则还得到 `ResetCounterM <: CounterM`。换言之，把对象类型拆成共通的格式和特有的接口后，就得到一种具有实际意义的接口子类型关系，区别于完整对象类型之间的子类型关系。

接口子类型与对象类型之间的 *matching* 关系在思想和技术上都密切相关。Bruce 等（1997）引入了这一关系，Abadi 和 Cardelli（1995，1996）又作了进一步研究。

== 32.5　向对象发送消息 <tapl-32-5>

现在可以解决第 32.3 节中 sendinc 的类型问题了。只须让它对 CounterM 的子接口作抽象。

```
   sendinc =
     λM<:CounterM. λc:Object M.
       let {X, b} = c in
       {*X, {state = b.methods.inc(b.state),
             methods = b.methods}} as Object M;
▶ sendinc : ∀M<:CounterM. Object M → Object M
```

直观地读，sendinc 的类型说：“给我一个细化了计数器接口的对象接口，再给我一个具有该接口的对象，我就返回具有同一接口的另一个对象。”

*32.5.1　习题〔★〕*　为什么这个 sendinc 是良类型的，先前的却不是？□

要调用计数器对象和可复位计数器对象的方法，可用适当的接口签名 CounterM 或 ResetCounterM 来实例化多态的方法调用函数（假设已经类似地定义了 sendget 和 sendreset）。

```
   sendget [CounterM] (sendinc [CounterM] c);
▶ 6 : Nat
   sendget [ResetCounterM]
     (sendreset [ResetCounterM] (sendinc [ResetCounterM] rc));
▶ 0 : Nat
```

*32.5.2　习题〔推荐，★★〕*　定义 sendget 和 sendreset。□

== 32.6　简单的类 <tapl-32-6>

现在来考察类。和第 18 章一样，先看不含 self 的简单类。

第 18.6 节给出了命令式对象编码中的简单类定义。那时对象是方法记录，类是从状态到对象的函数，可以制造多个方法相同的对象，同时为每个对象分配一套新的实例变量。本章的对象还包括表示类型和状态。在这里的纯函数式模型中，每个方法都显式接受状态参数。更新状态的方法返回新状态，发送消息的代码再将它打包成对象。因此，创建对象时无须把状态传给类。事实上，只要仍假设所有对象共用同一个表示类型，就可以直接把类看成方法记录。

```
   counterClass =
        {get = λr:CounterR. r.x,
         inc = λr:CounterR. {x=succ(r.x)}}
    as {get: CounterR→Nat, inc:CounterR→CounterR};
▶ counterClass : {get:CounterR→Nat, inc:CounterR→CounterR}
```

也可以用 CounterM 算子将类型标注写得更简洁。

```
counterClass =
     {get = λr:CounterR. r.x,
      inc = λr:CounterR. {x=succ(r.x)}}
     as CounterM CounterR;
▶ counterClass : CounterM CounterR
```

要建立此类的实例，只需给出初始状态，将它和方法（即这个类）打包成一个对象。

```
   c = {*CounterR,
            {state = {x=0},
             methods = counterClass}}
          as Counter;
▶ c : Counter
```

要定义子类，只要建立新的方法记录，从已有的方法记录中复制一部分字段。

```
   resetCounterClass =
        let super = counterClass in
        {get = super.get,
          inc = super.inc,
          reset = λr:CounterR. {x=0}}
        as ResetCounterM CounterR;
▶ resetCounterClass : ResetCounterM CounterR
```

要将这些简单类推广到第 18 章末尾的那类例子，还需两样东西：在子类中添加新的实例变量，以及处理 self 的机制。下面两节讨论前者，第 32.9 节以对 self 的处理结束本章的技术内容。

== 32.7　多态更新 <tapl-32-7>

为了给子类添加实例变量，我们需要一个能更新记录指定字段的多态原语，并相应地细化记录类型。子类的状态会比超类多出一些字段，要复用继承的方法，就得让超类的方法能处理含这些额外字段的状态。

假设要给 resetCounterClass 定义一个子类，增加 backup 方法来保存计数器的当前值。原先的 reset 每次都恢复到固定的初始值，子类则要将它改为恢复到备份值。为保存这个值，需要将状态类型从 `{x:Nat}` 扩充到 `{x:Nat,old:Nat}`。表示的差异马上带来一个技术困难。在定义 backupCounterClass 时，能否复用 resetCounterClass 的 inc，取决于该方法在两个类中的行为是否相同。但若实例变量集合不同，行为也就不完全一样。ResetCounter 的 inc 需要 `{x:Nat}` 类型的状态，并返回同类型的新状态，而 BackupCounter 的 inc 输入输出的状态类型均为 `{x:Nat,old:Nat}`。

解决这一困难，只须观察到 inc 其实不必知道状态类型究竟是上述哪一种，只需知道状态中有实例变量 $x$。换言之，可以为两种方法统一赋予 $∀ S "<:" \{ x : "Nat" \} . S → S$ 类型。

现在，状态层次上遇到了第 32.3 节对整个对象遇过的困难：在目前的语言中，$∀ S "<:" \{ x : "Nat" \} . S → S$ 的所有值都与恒等函数行为相同。为了克服这一点，同样需要某种能更准确地使用有界量化的机制。这里最直接的是增加记录字段的多态更新原语。#footnote[与前面一样，还有其他办法能达到类似效果。例如可引入不同原语（第 32.10 节列举了几种），或如 Pierce 和 Turner（1994）那样使用多态，后者记法较繁重，理论上却更基本。这里的选择是因为它简单，并且自然地适合后续例子。]若 $r$ 为含类型为 $T$ 的字段 $x$ 的记录，$t$ 为 $T$ 类型的项，记 `r←x=t` 表示“与 $r$ 相同、只有 $x$ 字段的值变成 $t$ 的记录”。注意这是纯函数式更新。结果是一个新记录，除 $x$ 以外的字段均与 $r$ 相同，原记录 $r$ 仍可照常使用。

利用此原语，体现 inc 方法体预期行为的函数大致可写作

```
f = λX<:{a:Nat}. λr:X. r←a = succ(r.a);
```

不过必须小心。更新算子的一条朴素定型规则是

```
Γ ⊢ r:R     Γ ⊢ R <: {lⱼ:Tⱼ}     Γ ⊢ t:Tⱼ
─────────────────────────────────────────
              Γ ⊢ r←lⱼ=t : R
```

这条规则破坏了类型系统的可靠性。例如取 `s = {x={a=5,b=6},y=true};`。因为 `s:{x:{a:Nat,b:Nat},y:Bool}` 且 $\{ x : \{ a : "Nat" , b : "Nat" \} , y : "Bool" \} "<:" \{ x : \{ a : "Nat" \} \}$，用上述规则即可推出

```
s←x={a=8} : {x:{a:Nat,b:Nat},y:Bool}
```

这个结论是错的，因为 `s←x={a=8}` 归约为 `{x={a=8},y=true}`。

问题源于在 $x$ 字段上使用深度子类型来推导上面两个记录类型的关系。对于可能被更新的字段，不应允许深度子类型。只要在这种字段上加特殊记号 `#` 即可做到。

*图 32-1　多态更新，基于带记录（图 11-7）的 $F_(<:)$（图 26-1）*

```
t ::= … | {ιᵢ lᵢ=tᵢ | i∈1..n} | t←l=t       记录与字段更新
T ::= … | {ιᵢ lᵢ:Tᵢ | i∈1..n}                记录类型
ι ::= #（不变，可更新）| 空（协变，固定）

求值规则　t ⟶ t′
t₁ ⟶ t₁′  ⇒  t₁←lᵢ=t₂ ⟶ t₁′←lᵢ=t₂
t₂ ⟶ t₂′  ⇒  v₁←lᵢ=t₂ ⟶ v₁←lᵢ=t₂′
{ιⱼ lⱼ=vⱼ | j∈1..n}←lᵢ=v
  ⟶ {ιⱼ lⱼ=vⱼ | 1≤j<i, ιᵢ lᵢ=v, ιₖ lₖ=vₖ | i<k≤n}    (E-UpdateV)
{ιᵢ lᵢ=vᵢ | i∈1..n}.lⱼ ⟶ vⱼ                           (E-ProjRcd)
tⱼ ⟶ tⱼ′ ⇒
  {ιᵢ lᵢ=vᵢ | 1≤i<j, ιⱼ lⱼ=tⱼ, ιₖ lₖ=tₖ | j<k≤n}
  ⟶ {ιᵢ lᵢ=vᵢ | 1≤i<j, ιⱼ lⱼ=tⱼ′, ιₖ lₖ=tₖ | j<k≤n}     (E-Rcd)

子类型规则
Γ ⊢ {ιᵢ lᵢ:Tᵢ | i∈1..n+k} <: {ιᵢ lᵢ:Tᵢ | i∈1..n}     (S-RcdWidth)
每个 i 均有 Γ ⊢ Sᵢ <: Tᵢ，且 ιᵢ=# 时有 Γ ⊢ Tᵢ <: Sᵢ
 ⇒ Γ ⊢ {ιᵢ lᵢ:Sᵢ | i∈1..n} <: {ιᵢ lᵢ:Tᵢ | i∈1..n}    (S-RcdDepth)
Γ ⊢ {… #lᵢ:Sᵢ …} <: {… lᵢ:Sᵢ …}                       (S-RcdVariance)

定型规则
每个 i 均有 Γ ⊢ tᵢ:Tᵢ
 ⇒ Γ ⊢ {ιᵢ lᵢ=tᵢ | i∈1..n} : {ιᵢ lᵢ:Tᵢ | i∈1..n}     (T-Rcd)
Γ ⊢ t₁:{ιᵢ lᵢ:Tᵢ | i∈1..n} ⇒ Γ ⊢ t₁.lⱼ:Tⱼ             (T-Proj)
Γ ⊢ r:R, Γ ⊢ R <: {#lⱼ:Tⱼ}, Γ ⊢ t:Tⱼ
 ⇒ Γ ⊢ r←lⱼ=t : R                                     (T-Update)
```

图 32-1 列出这种“可更新记录”以及更新操作本身的规则。我们细化记录类型语法，为每个字段附上变性标签，指明是否允许深度子类型。`#` 禁止它，空字符串允许它（选空字符串使无标记记录的行为维持原样）。改进的 S-RcdDepth 仅允许无标记字段的类型按子类型关系变化。最后，新子类型规则 S-RcdVariance 允许把字段标记由 `#` 换成空字符串，即“忘记”给定字段可以更新。原语的定型规则要求被替换字段带有 `#` 标记。E-UpdateV 给出两个操作数都已是值时的更新步骤。#footnote[译注：依作者勘误，图中补入更新操作的两条同余规则。它们规定先求记录的值，再求新字段的值，然后才能使用 E-UpdateV。配套程序 `fullupdate/core.ml` 的对应分支也须用 `when isval ctx v2` 检查新字段表达式是否已是值。]

上面的函数 $f$ 现在写作

```
   f = λX<:{#a:Nat}. λr:X. r←a = succ(r.a);
▶ f : ∀X<:{#a:Nat}. X → X
```

它的用法如下。

```
   r = {#a=0, b=true};
   f [{#a:Nat,b:Bool}] r;
▶ {#a=1, b=true} : {#a:Nat, b:Bool}
```

更新操作的可靠性来自改进后的子类型关系的下述性质。

*32.7.1　事实*　若 `⊢ R <: {#l:T₁}`，则 `R={…#l:R₁…}`，且 $⊢ R_1 "<:" T_1$ 与 $⊢ T_1 "<:" R_1$ 均成立。□

*32.7.2　习题〔推荐，★★★〕*　这一演算是否具有最小定型这一性质？若满足，证明之。否则设法修补。□

== 32.8　添加实例变量 <tapl-32-8>

利用上一节的特性，可以写出对内部状态类型多态的 counterClass。

```
   CounterR = {#x:Nat};
   counterClass =
        λR<:CounterR.
            {get = λs:R. s.x,
              inc = λs:R. s←x=succ(s.x)}
            as CounterM R;
▶ counterClass : ∀R<:CounterR. CounterM R
```

要由新的 counterClass 创建对象，只须提供 CounterR 作为表示类型。

```
   c = {*CounterR,
           {state = {#x=0},
            methods = counterClass [CounterR]}}
         as Object CounterM;
▶ c : Counter
```

注意，由新类构造的对象仍然具有与上文相同的类型 `Counter = Object CounterM`。对实例变量处理方式的改动完全在类内部进行，前面的方法调用函数仍可用于由新类实例化的对象。

resetCounterClass 也可依样编写。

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

最后，终于可以编写 backupCounterClass，这一次对 BackupCounterR 的子类型作抽象，这正是前面一系列改造的目的。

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

第 18.11 节说明了怎样扩充命令式的类，让同一个类的方法可以彼此递归引用。在纯函数式环境下，这一扩充同样有意义。

先让 counterClass 对一组方法 self 作抽象，这组方法适用于同一表示类型 $R$。

```
counterClass =
     λR<:CounterR.
     λself: Unit→CounterM R.
     λ_:Unit.
         {get = λs:R. s.x,
           inc = λs:R. s←x=succ(s.x)}
         as CounterM R;
```

如同第 18.11 节，类的 Unit 实参用于在通过 fix 创建对象方法期间推迟求值。self 的类型包含与其匹配的 Unit 抽象。要由此类建立对象，取函数 `counterClass [CounterR]` 的不动点，将它应用于 unit。

```
  c = {*CounterR,
          {state = {#x=0},
           methods = fix (counterClass [CounterR]) unit}}
        as Object CounterM;
▶ c : Counter
```

接下来定义提供 set 操作的子类，其接口如下。

```
SetCounterM = λR. {get: R→Nat, set:R→Nat→R, inc:R→R};
```

setCounterClass 的实现定义了 set 方法，并在实现 inc 时使用 self 中的 set 和 get 方法。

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

最后，综合本章的全部机制，我们可以建立一个带访问计数功能的子类，它的 set 操作记录自己被调用的次数。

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

调用 inc 也会增加访问计数，因为 inc 会调用 self 的 set 方法。最后创建一个这样的对象，给它发送几条消息。

```
   ic = {*InstrCounterR,
               {state = {#x=0,#count=0},
                methods = fix (instrCounterClass [InstrCounterR]) unit}}
             as Object InstrCounterM;
▶ ic : Object InstrCounterM
   sendaccesses [InstrCounterM] (sendinc [InstrCounterM] ic);
▶ 1 : Nat
```

*32.9.1　习题〔推荐，★★★〕*　定义 instrCounterClass 的子类，为它添加 backup 和 reset 方法。□

== 32.10　注记 <tapl-32-10>

有类型 λ 演算中首个对对象的“纯函数式”解释基于递归定义的记录，由 Cardelli（1984）引入。Kamin 和 Reddy（Reddy，1988；Kamin 和 Reddy，1994）、Cook 和 Palsberg（1989）以及 Mitchell（1990a）研究了其多种变体。在无类型形式下，这个模型相当有效地用于给出无类型面向对象语言的指称语义。在有类型形式下，它被用于编码个别面向对象的例子，但在为有类型的面向对象语言作统一解释时遇到了困难。Cook 及合作者在这一方向取得了最大的成功（Cook、Hill 和 Canning，1990；Canning、Cook、Hill 和 Olthoff，1989a；Canning、Cook、Hill、Olthoff 和 Mitchell，1989b）。

Pierce 和 Turner（1994）引入了一种编码，所依赖的类型系统只用存在类型，无须递归类型。由此，Hofmann 和 Pierce（1995b）首次在函数式演算中为对象给出了统一的、类型驱动的解释。在同一次会议上，Bruce（1994）发表了关于一门函数式面向对象语言语义的论文。该语义原本直接映到 $F^omega_(<:)$ 的指称模型，近来已被重新表述为一个同时依赖存在类型和递归类型的对象编码。与此同时，为了绕开在 λ 演算中编码对象的困难，Abadi 和 Cardelli（1996）引入了以对象为原语的演算。后来 Abadi、Cardelli 和 Viswanathan（1996）却发现，用有界存在类型和递归类型可以忠实编码该对象演算。相关进展的综述见 Bruce 等（1999）以及 Abadi 和 Cardelli（1996）。

Compagnoni 和 Pierce（1996）将本章的对象编码推广到多重继承，即类可有一个以上的超类。关键技术是为 $F^omega_(<:)$ 加入交类型（第 15.7 节）。

针对第 32.3 节中看到的纯二阶有界量化的不足，已有许多方案。本章讨论了高阶有界量化和多态记录更新原语。除此之外，还有其他几种风格的多态记录更新（Cardelli 和 Mitchell，1991；Cardelli，1992；Fisher 和 Mitchell，1996；Poll，1996），递归类型的结构展开（Abadi 和 Cardelli，1996），正子类型（Hofmann 和 Pierce，1995a），存在类型的多态重新打包（Pierce，1996），以及类型析构子（Hofmann 和 Pierce，1998）。

Wand（1987，1988，1989b）、Rémy（1990，1989，1992）、Vouillon（2000，2001）等人沿着另一条路线，发展了基于行变量多态的做法。这构成了 OCaml 面向对象特性的基础（Rémy 和 Vouillon，1998）。

#quote(block: true, quotes: false, attribution: [Lewis Carroll])[“从开头开始，”国王非常庄重地说，“一直往下讲，讲到结尾，就停下。”]
