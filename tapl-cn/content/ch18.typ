= 第 18 章　案例研究：命令式对象 <tapl-18>

本章迎来第一个规模较大的程序实例。我们将运用已经定义的大多数特性，包括函数、记录、一般递归、可变引用和子类型，逐步建立一组编程惯用法，用它们实现 Smalltalk、Java 等面向对象语言所提供的那类对象和类。#footnote[本章的例子都是带子类型（图 15-1）、记录（图 15-3）和引用（图 13-1）的简单类型 λ 演算中的项。相应的 OCaml 实现是 `fullref`。]本章不为对象或类引入新的具体语法。我们的目的是用较低层的构造去近似它们的行为，借此理解这些颇为复杂的语言特性。

在本章大部分内容中，这种近似其实相当准确。将对象和类的大多数特性视为派生形式，并将其脱糖为已知特性的简单组合，就能得到令人满意的实现。然而，在 §18.9 开始讨论虚方法和 `self` 时，我们会遇到一些与求值顺序有关的困难，使脱糖方案显得有些不切实际。可以直接规定这些特性的语法、操作语义与定型规则，以获得更令人满意的解释。第 19 章就会这样做。

== 18.1　什么是面向对象编程？ <tapl-18-1>

围绕“某物的本质是什么”展开的争论，往往更能揭示争论者自己的成见，而很少揭示论题本身的真相。试图精确定义“面向对象”也不例外。不过，我们仍能指出多数面向对象语言都具备的几项基本特征，它们共同支撑一种独特的编程风格，其利弊也已广为人知。

+ *多种表示。* 面向对象风格或许最根本的特征是，对对象调用操作时，由对象本身决定执行什么代码。两个能响应同一组操作（即有相同接口）的对象可以使用完全不同的表示，只要它们各自携带与自己的表示相适应的操作实现即可。这些实现称为对象的*方法*。对对象调用一个操作称为方法调用，更形象地说，是向它发送消息。调用时需在运行时到与对象关联的方法表中查找操作名，这个过程称为*动态分派*。
  
  传统的抽象数据类型（ADT）则提供一个值集，以及一套适用于所有这些值的操作实现。（与对象相比，静态定义实现有利也有弊，§24.2 将进一步讨论。）
+ *封装。* 对象的内部表示通常对其定义之外的代码不可见，只有对象自己的方法可以直接查看或操作它的字段。#footnote[在 Smalltalk 等面向对象语言中，这种封装是强制的，在对象定义之外根本无法指称其内部字段。Java、C++ 等其他语言允许将字段标为公开或私有。反过来，Smalltalk 对象的所有方法都公开可访问，而 Java 和 C++ 允许将方法标为私有，按类限制哪些代码有权调用它。这里略去这些细节；研究文献已有详细讨论（Pierce 和 Turner，1993；Fisher 和 Mitchell，1998；Fisher，1996a；Fisher 和 Mitchell，1996；Fisher，1996b；Fisher 和 Reppy，1999）。尽管大多数面向对象语言把封装视为基本概念，也有一些例外。CLOS（Bobrow、DeMichiel、Gabriel、Keene、Kiczales 和 Moon，1988；Kiczales、des Rivières 和 Bobrow，1991）、Cecil（Chambers，1992、1993）、Dylan（Feinberg、Keene、Mathews 和 Withington，1997；Shalit）、KEA（Mugridge、Hamer 和 Hosking，1991），以及 Castagna、Ghelli 和 Longo 的 λ-& 演算（1995；Castagna，1997）所采用的多方法将对象状态与方法分开，在调用方法时以专门的类型标签从重载的方法体中选出适用者。这些语言的对象创建、方法调用、类定义等底层机制与本章所述根本不同，但由此形成的高层编程惯用法却十分相似。]这意味着，修改对象的内部表示只可能影响程序中一个很小、很容易确定的区域。这项约束大大改善了大型系统的可读性与可维护性。
  
  抽象数据类型也提供类似的封装，保证值的具体表示只在某个作用域（例如一个模块或一份 ADT 定义）内可见。作用域外的代码若要操作这些值，只能调用该特权作用域内部定义的操作。
+ *子类型。* 对象的类型，即它的接口，就是其各操作的名字和类型的集合。内部表示不出现在类型中，因为它不影响我们能直接对对象做些什么。
  
  对象接口自然地形成子类型关系。如果对象满足接口 $I$，那么从 $I$ 中删去若干操作所得的接口 $J$，它也满足。期待 $J$ 型对象的上下文只能调用 $J$ 中的操作，向它提供满足 $I$ 的对象是安全的。（所以对象子类型类似于记录子类型。实际上，在本章开发的模型中二者就是一回事。）由于能够忽略对象接口的一部分，只需编写一段代码，就可以用统一的方式操作形形色色的对象，仅要求它们具有某组公共操作。
+ *继承。* 若多个对象共享接口的一部分，往往也共享一些行为，而我们希望这些公共行为只需实现一次。多数面向对象语言借助*类*（据以实例化对象的模板）和*派生子类*的机制来复用行为。由旧类派生新类时，可以为新方法添加实现，还可按需为继承的方法提供新的实现。（某些面向对象语言采用一种称为*委托*的机制，将对象和类的特征合在一起。）
+ *开放递归。* 大多数具有对象和类的语言还提供了一种便利，即方法体可以通过一个特殊变量 `self`（有些语言中叫 `this`）调用同一对象的其他方法。`self` 的特殊行为在于它采用 late binding，使得某个类中定义的方法能够调用后来才在它的某个子类中定义的方法。

本章其余各节依次展开这些特性，从很简单的独立对象开始，然后考察表达能力逐渐增强的类。

后续章节还要从不同角度解释对象和类。第 19 章直接处理 Java 风格的对象和类。第 27 章回到本章的编码，利用有界量化提高类构造的运行时效率。第 32 章给出一种目标更宏大的编码，可在纯函数式环境中工作。

== 18.2　对象 <tapl-18-2>

最简单的对象就是一种数据结构，它封装一些内部状态，并通过一组方法让客户访问状态。内部状态通常组织为若干可变的*实例变量*（或字段），由各个方法共享，程序的其他部分无法访问。

贯穿本章的例子是表示简单计数器的对象。每个计数器对象保存一个数，提供两个方法（即响应两种消息）：`get` 返回当前值，`inc` 将值加一。

用前几章的特性实现这一行为的直接办法，是用引用单元保存对象内部状态，用函数记录保存方法。当前状态为 1 的计数器对象如下。

```
c = let x = ref 1 in
       {get = λ_:Unit. !x,
        inc = λ_:Unit. x:=succ(!x)};
▶ c : {get:Unit→Nat, inc:Unit→Unit}
```

两个方法体都写成带平凡参数的函数（参数写作 `_`，因为函数体不需要引用它）。这些抽象阻止对象创建期间求值方法体，而稍后可反复将它们应用于 `unit` 实参，多次求值方法体。还请注意，对象的状态由各方法共享，程序的其他部分却无法访问。状态的封装直接来自变量 `x` 的词法作用域。

要调用对象 `c` 的方法，只须从记录中取出一个字段，应用于相应实参。例如，

```
c.inc unit;
▶ unit : Unit
c.get unit;
▶ 2 : Nat
(c.inc unit; c.inc unit; c.get unit);
▶ 4 : Nat
```

`inc` 方法返回 `unit`，因此可以用分号记法（§11.3）写一系列递增操作。最后一行也可等价地写成

```
let _ = c.inc unit in let _ = c.inc unit in c.get unit;
```

由于可能需要创建和操作许多计数器，给它们的类型取个简称会很方便。

```
Counter = {get:Unit→Nat, inc:Unit→Unit};
```

本章关注怎样构造对象，至于怎样用对象组织大型程序，这里不深入讨论。不过，我们还是想至少看一个使用对象的函数，以便验证它确实能处理内部表示不同的对象。下面这个简单函数接受计数器对象，将它的 `inc` 方法调用三次。

```
inc3 = λc:Counter. (c.inc unit; c.inc unit; c.inc unit);
▶ inc3 : Counter →Unit
(inc3 c; c.get unit);
▶ 7 : Nat
```

== 18.3　对象生成器 <tapl-18-3>

我们已经学会怎样逐个构造单独的计数器对象。编写计数器生成器也同样容易，它是一个每次调用都创建并返回新计数器的函数。

```
newCounter =
  λ_:Unit. let x = ref 1 in
              {get = λ_:Unit. !x,
               inc = λ_:Unit. x:=succ(!x)};
▶ newCounter : Unit →Counter
```

== 18.4　子类型 <tapl-18-4>

面向对象编程风格流行的原因之一，就是同一段客户代码能操作多种形状的对象。例如，除了上面定义的 `Counter` 对象，我们还可以创建带一个额外方法的对象，借助该方法随时把计数器重置为初始状态（譬如 1）。

```
ResetCounter = {get:Unit→Nat, inc:Unit→Unit, reset:Unit→Unit};
newResetCounter =
  λ_:Unit. let x = ref 1 in
              {get = λ_:Unit. !x,
               inc = λ_:Unit. x:=succ(!x),
               reset = λ_:Unit. x:=1};
▶ newResetCounter : Unit →ResetCounter
```

`ResetCounter` 拥有 `Counter` 的所有字段，又多出一个，因此记录子类型规则给出 `ResetCounter <: Counter`。这意味着，像 `inc3` 这样以计数器为参数的客户函数也可以安全地用于可重置计数器。

```
rc = newResetCounter unit;
▶ rc : ResetCounter
(inc3 rc; rc.reset unit; inc3 rc; rc.get unit);
▶ 4 : Nat
```

== 18.5　将实例变量放在同一条记录中 <tapl-18-5>

至此对象状态都只由一个引用单元组成。显然，更有意思的对象往往有多个实例变量。在后面的章节中，能把这些实例变量作为一个整体来操作将很有用。为此，把计数器的内部表示改为引用单元的记录，在方法体中通过投影该记录的字段来引用实例变量。

```
c = let r = {x=ref 1} in
      {get = λ_:Unit. !(r.x),
       inc = λ_:Unit. r.x:=succ(!(r.x))};
▶ c : Counter
```

这个实例变量记录的类型称为对象的*表示类型*。

```
CounterRep = {x: Ref Nat};
```

== 18.6　简单的类 <tapl-18-6>

`newCounter` 和 `newResetCounter` 的定义除了后者的 `reset` 方法之外完全相同。眼下这两个定义都很短，重复几行无伤大雅。在实际程序中，一个定义动辄占上好几页，我们就希望公共功能只需写一次。多数面向对象语言中实现这一目的的机制称为类。

实际面向对象语言的类机制往往十分复杂，满载各种特性，如 `self`、`super`、可见性标注、静态字段和方法、内部类、友元类、`final` 与 `Serializable` 等标注，不一而足。#footnote[复杂性的主要原因是，在大多数这类语言中，类是唯一的大规模结构化机制。本书写作时，在广泛使用的语言中，只有 OCaml 同时提供类和成熟的模块系统。因此，在多数语言里，凡与大规模程序结构稍有关系的特性往往统统被塞进类里。]我们在此略去大部分细节，专注于类的两个最基本方面，即通过继承复用代码，以及 `self` 的 late binding。暂且只考察前者。

在最原始的形式中，类只是保存一组方法的数据结构，可以将它实例化得到新对象，也可以扩展它得到另一个类。

为什么不能直接复用某个计数器对象的方法来构造可重置计数器？因为任何一个具体计数器对象的方法体都引用着某个确定的实例变量记录。显然，若要让同一份代码也能操作另一个实例变量记录，就得把记录当成参数。相当于把上述 `newCounter` 函数拆成两部分，一部分针对任意实例变量记录定义方法体，

```
counterClass =
  λr:CounterRep.
    {get = λ_:Unit. !(r.x),
     inc = λ_:Unit. r.x:=succ(!(r.x))};
▶ counterClass : CounterRep →Counter
```

另一部分分配实例变量记录，并将它提供给方法体，从而创建对象。

```
newCounter =
  λ_:Unit. let r = {x=ref 1} in
              counterClass r;
▶ newCounter : Unit →Counter
```

可以复用 `counterClass` 的方法体来定义称为子类的新类。例如，可以定义可重置计数器类。

```
resetCounterClass =
  λr:CounterRep.
    let super = counterClass r in
      {get = super.get,
       inc = super.inc,
       reset = λ_:Unit. r.x:=1};
▶ resetCounterClass : CounterRep →ResetCounter
```

与 `counterClass` 相同，这个函数接受一个实例变量记录，返回一个对象。在内部，它先使用 `counterClass` 基于同一个实例变量记录 `r` 创建计数器对象，并将这个“父对象”绑定给变量 `super`。随后，通过从 `super` 复制 `get`、`inc` 字段，并为 `reset` 字段提供一个新函数，构造新的对象。由于 `super` 也建立在 `r` 上，三个方法共享同一批实例变量。

要构造可重置计数器对象，仍然只须为实例变量分配内存，再调用真正完成工作的 `resetCounterClass`。

```
newResetCounter =
  λ_:Unit. let r = {x=ref 1} in resetCounterClass r;
▶ newResetCounter : Unit →ResetCounter
```

*18.6.1　习题［推荐，★★］*　编写 `resetCounterClass` 的一个子类，多提供一个 `dec` 方法，将计数器中当前保存的值减一。用 `fullref` 检查器测试新类。

*18.6.2　习题［★★，↛］*　把超类的大部分字段显式复制进子类方法记录，记法有些笨拙。虽不必在子类中重新输入超类方法的代码，但要敲的字仍然不少。如果用这种风格开发较大型的面向对象程序，我们很快就会希望有一种更紧凑的记法，譬如 `super with {reset = λ_:Unit. r.x:=1}`，意思是“像 `super` 一样的记录，但还带有一个含函数 `λ_:Unit. r.x:=1` 的 `reset` 字段”。请给出该构造的语法、操作语义和定型规则。

要强调的是，这些类都是值。如果愿意，完全可以创建多个类，生成类型完全相同的对象。在 C++ 和 Java 等主流面向对象语言中，类的地位更复杂，它们既作为编译时类型，又作为运行时数据结构。§19.3 将进一步讨论这一点。

== 18.7　增加实例变量 <tapl-18-7>

我们的计数器与可重置计数器碰巧使用完全相同的内部表示。但在一般情况下，子类可能既需要扩展超类的方法，也需要扩展其实例变量。例如，假设想定义一个“可备份计数器”类，使 `reset` 方法将状态恢复为上次调用 `backup` 时的值。

```
BackupCounter = {get:Unit→Nat, inc:Unit→Unit,
                 reset:Unit→Unit, backup: Unit→Unit};
```

为了实现可备份计数器，需要额外的实例变量来保存备份的状态值。

```
BackupCounterRep = {x: Ref Nat, b: Ref Nat};
```

前面通过复制 `get`、`inc` 方法并增添 `reset`，从 `counterClass` 派生出 `resetCounterClass`。同样，也可通过复制 `get`、`inc` 并提供 `reset` 与 `backup`，从 `resetCounterClass` 派生出 `backupCounterClass`。

```
backupCounterClass =
  λr:BackupCounterRep.
    let super = resetCounterClass r in
       {get = super.get,
        inc = super.inc,
        reset = λ_:Unit. r.x:=!(r.b),
        backup = λ_:Unit. r.b:=!(r.x)};
▶ backupCounterClass : BackupCounterRep →BackupCounter
```

这个定义有两点值得注意。首先，父对象 `super` 已经含有 `reset` 方法，新类又为它提供了一个行为不同的实现。这称为 *method overriding*。其次，为构造 `super` 的表达式定型时，子类型发挥了不可或缺的作用。`resetCounterClass` 期待 `CounterRep` 型实参，它是实参 `r` 的实际类型 `BackupCounterRep` 的超类型。换句话说，我们实际提供给父对象的实例变量记录比其方法所需的更大。

*18.7.1　习题［推荐，★★］*　定义 `backupCounterClass` 的一个子类，增加 `reset2` 和 `backup2` 两个新方法来控制第二个“备份寄存器”。它应与 `backupCounterClass` 所加的备份寄存器完全独立。调用 `reset` 恢复上次调用 `backup` 时的值（与现在相同），调用 `reset2` 则恢复上次调用 `backup2` 时的值。用 `fullref` 检查器测试这个类。

== 18.8　调用超类方法 <tapl-18-8>

此前我们用变量 `super` 将超类的功能复制进新子类。在方法定义的主体中也可以用 `super` 来扩充超类的行为。例如，假设想做出 `backupCounter` 类的一种变体，让每次调用 `inc` 都自动先调用一次 `backup`。（天晓得这种类有什么用途，这只是个例子。）

```
funnyBackupCounterClass =
  λr:BackupCounterRep.
    let super = backupCounterClass r in
       {get = super.get,
        inc = λ_:Unit. (super.backup unit; super.inc unit),
        reset = super.reset,
        backup = super.backup};
▶ funnyBackupCounterClass : BackupCounterRep →BackupCounter
```

注意，新定义的 `inc` 调用 `super.inc` 和 `super.backup`，因而省去了重复超类里两个方法的代码。在更大的例子中，避免重复实现相同的功能可以省下相当多的工作。

== 18.9　带 self 的类 <tapl-18-9>

最后一项扩展是允许类的方法通过 `self` 相互引用。为了说明它的动机，假设我们想实现一类计数器，它们提供一个 `set` 方法，可从外部将当前计数设为指定的数。

```
SetCounter = {get:Unit→Nat, set:Nat→Unit, inc:Unit→Unit};
```

更进一步，假设我们想用 `set` 与 `get` 写出 `inc` 方法，省去直接读写实例变量 `x` 的操作。（不妨设想一个大得多的例子，其中 `set` 和 `get` 的定义各占许多页。）由于 `get`、`set` 和 `inc` 定义在同一个类中，我们所求的其实是让这个类的方法相互递归。

§11.11 已经看到如何用 `fix` 算子构建相互递归的函数记录。只需把方法记录对一个本身也是函数记录的参数进行抽象（称它为 `self`），再用 `fix` 将递归“结起来”，使正在构造的那个记录本身正好充当传入的 `self`。

```
setCounterClass =
  λr:CounterRep.
    fix
      (λself: SetCounter.
        {get = λ_:Unit. !(r.x),
         set = λi:Nat. r.x:=i,
         inc = λ_:Unit. self.set (succ (self.get unit))});
▶ setCounterClass : CounterRep →SetCounter
```

这个类没有父类，因此无需变量 `super`。`inc` 的方法体从作为 `self` 传入的方法记录中先调用 `get` 再调用 `set`。这次 `fix` 完全在 `setCounterClass` 内部使用。随后像往常一样创建可设置计数器。

```
newSetCounter =
  λ_:Unit. let r = {x=ref 1} in
              setCounterClass r;
▶ newSetCounter : Unit →SetCounter
```

== 18.10　通过 self 实现开放递归 <tapl-18-10>

大多数面向对象语言实际上支持一种更一般的方法间递归调用形式，称为*开放递归*，也称为 `self` 的 *late binding*。要获得这种更一般的行为，可以将 `fix` 从类定义中移出，

```
setCounterClass =
  λr:CounterRep.
     λself: SetCounter.
       {get = λ_:Unit. !(r.x),
        set = λi:Nat. r.x:=i,
        inc = λ_:Unit. self.set (succ(self.get unit))};
▶ setCounterClass : CounterRep →SetCounter →SetCounter
```

将它放入对象创建函数中。

```
newSetCounter =
  λ_:Unit. let r = {x=ref 1} in
              fix (setCounterClass r);
▶ newSetCounter : Unit →SetCounter
```

注意，移动 `fix` 改变了 `setCounterClass` 的类型。现在它既对实例变量记录抽象，也对一个“self 对象”抽象，二者都在实例化时提供。

通过 `self` 实现的开放递归之所以有意思，是因为它允许超类的方法调用子类的方法，即使定义超类时子类尚不存在。实际上我们改变了 `self` 的解释，现在通过它访问的是“用来实例化当前对象的那个类（可能是本类的子类）的方法”。

例如，假设我们想构造可设置计数器的一个子类，记录 `set` 方法被调用的次数。该类的接口多了一个提取访问计数的操作，

```
InstrCounter = {get:Unit→Nat, set:Nat→Unit,
                inc:Unit→Unit, accesses:Unit→Nat};
```

而表示类型中也加入一个记录访问次数的实例变量。

```
InstrCounterRep = {x: Ref Nat, a: Ref Nat};
```

在这个带访问计数的类的定义中，`inc` 与 `get` 从前面定义的 `setCounterClass` 复制过来。`accesses` 方法按通常方式编写。在 `set` 方法中，先把访问计数加一，再通过 `super` 调用超类的 `set`。

```
instrCounterClass =
  λr:InstrCounterRep.
     λself: InstrCounter.
       let super = setCounterClass r self in
         {get = super.get,
          set = λi:Nat. (r.a:=succ(!(r.a)); super.set i),
          inc = super.inc,
          accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : InstrCounterRep →
                    InstrCounter →InstrCounter
```

正因为 `self` 实现了开放递归，从 `inc` 的方法体调用 `set` 就会使实例变量 `a` 加一，尽管 `set` 的这种递增行为定义于子类，而 `inc` 的定义位于超类。

== 18.11　开放递归与求值顺序 <tapl-18-11>

我们对 `instrCounterClass` 的定义有个问题，竟然无法用它来构造实例！若按通常方式写 `newInstrCounter`，

```
newInstrCounter =
  λ_:Unit. let r = {x=ref 1, a=ref 0} in
              fix (instrCounterClass r);
▶ newInstrCounter : Unit →InstrCounter
```

再试图将它应用于 `unit` 来创建一个带访问计数的计数器，

```
ic = newInstrCounter unit;
```

求值器就会发散。为了理解发生了什么，来考察从该项开始的一系列求值步骤。

+ 先将 `newInstrCounter` 应用于 `unit`，得到
  ```
  let r = {x=ref 1, a=ref 0} in fix (instrCounterClass r)
  ```
+ 接下来分配两个 `ref` 单元，把它们打包到一个记录中（称为 `<ivars>`），在余下部分用 `<ivars>` 替换 `r`。
  ```
  fix (instrCounterClass <ivars>)
  ```
+ 把 `<ivars>` 传给 `instrCounterClass`。因为 `instrCounterClass` 开头有两层 λ 抽象，会立即得到一个等待 `self` 的函数，
  ```
  fix (λself:InstrCounter.
         let super = setCounterClass <ivars> self in <imethods>)
  ```
  其中 `<imethods>` 是带访问计数的计数器的方法记录。称这个函数为 `<f>`，把当前状态写为 `(fix <f>)`。
+ 应用 `fix` 的求值规则（图 11-12 的 E-FixBeta，即#link(<tapl-11-11>)[原书第 144 页]展开不动点的那条规则），在 `<f>` 的主体中用 `(fix <f>)` 替换 `self`，从而“展开” `fix <f>`，得到
  ```
  let super = setCounterClass <ivars> (fix <f>) in <imethods>
  ```
+ 现在归约 `setCounterClass` 对 `<ivars>` 的应用，得到
  ```
  let super = (λself:SetCounter. <smethods>) (fix <f>)
              in <imethods>
  ```
  其中 `<smethods>` 是可设置计数器的方法记录。
+ 按应用的求值规则，在 `(fix <f>)` 尚未归约到值时，不能归约 `(λself:SetCounter. <smethods>)` 对它的应用。所以下一步又要展开 `fix <f>`，得到
  ```
  let super = (λself:SetCounter. <smethods>)
                 (let super = setCounterClass <ivars> (fix <f>)
                  in <imethods>)
  in <imethods>
  ```
+ 因为外层 λ 抽象的参数仍非值，必须继续求值里面的那个。执行 `setCounterClass` 对 `<ivars>` 的应用，得到
  ```
  let super = (λself:SetCounter. <smethods>)
                 (let super = (λself:SetCounter. <smethods>)
                                  (fix <f>)
                  in <imethods>)
  in <imethods>
  ```
+ 此时产生了一个形式与外层应用相似的内层应用。和前面一样，只有把其实参 `fix <f>` 完全求值后才能归约这个内层应用。所以下一步又要展开 `fix <f>`，得到形同第 6 步却嵌得更深的表达式。现在应当看得出来，我们永远轮不到求值外层应用。

直观地说，问题在于传给 `fix` 算子的函数过早使用了它自己的实参 `self`。`fix` 的操作语义在设计时预期，将 `fix` 应用于某个函数 `λx.t` 时，主体 `t` 应该只在“受保护”的位置提到 `x`，例如内层 λ 抽象的主体中。比如#link(<tapl-11-11>)[原书第 143 页]定义 `iseven`，就是将 `fix` 应用于形如 `λie. λx. ...` 的函数，主体中对 `ie` 的递归引用受 `x` 上的抽象保护。相形之下，`instrCounterClass` 的定义在计算 `super` 的值时马上就试图使用 `self`。

此时有几条路可走。

- 在 `instrCounterClass` 中保护对 `self` 的引用，防止它过早求值，例如插入一些虚设的 λ 抽象。下面将展开这个方案。它虽然不尽如人意，但借助已有机制就能直接描述和理解。在第 32 章考虑纯函数式对象编码时它还会派上用场。
- 换一种利用底层特性模拟类语义的方式。例如，可以用引用更显式地构造类的方法表。§18.12 将展开这一想法，第 27 章会进一步改进。
- 将对象和类直接作为语言原语，赋予它们自己的求值与定型规则。这时不再需要用 λ 抽象、记录和 `fix` 编码对象和类，可以直接选择符合预期对象行为的求值规则，免去绕开现有应用和 `fix` 规则所带来的麻烦。第 19 章将沿此路发展。

用虚设的 λ 抽象控制求值顺序是函数式编程中一个熟知的技巧。基本想法是将任意表达式 $t$ 变为一个函数 `λ_:Unit.t`，称为 *thunk*。这个 thunk 在语法上是值，可以先把它传给别处。等到需要结果时，用 `unit` 调用它，才会开始对 $t$ 求值。

眼下想推迟的是对 `self` 的求值。原先 `self` 直接代表对象（例如 `SetCounter`）。现在令它代表一个返回该对象的 thunk，例如将它的类型改为 `Unit→SetCounter`。这包括三项改动：（1）改变类的 `self` 参数的类型，（2）在构造结果对象之前增加一层虚设的抽象，（3）将方法体里每一处 `self` 改为 `(self unit)`。

```
setCounterClass =
  λr:CounterRep.
  λself: Unit→SetCounter.
    λ_:Unit.
      {get = λ_:Unit. !(r.x),
       set = λi:Nat. r.x:=i,
       inc = λ_:Unit. (self unit).set(succ((self unit).get unit))};
▶ setCounterClass : CounterRep →
                  (Unit→SetCounter) →Unit →SetCounter
```

我们希望 `newSetCounter` 仍返回对象，因此也要略改其定义，将 `unit` 实参传给对 `setCounterClass` 求不动点所得的 thunk。

```
newSetCounter =
  λ_:Unit. let r = {x=ref 1} in
              fix (setCounterClass r) unit;
▶ newSetCounter : Unit →SetCounter
```

`instrCounterClass` 的定义要做类似改动。注意，这些改动其实都无需费心思索。一旦改变 `self` 的类型，其余每一项改动就都由定型规则决定了。

```
instrCounterClass =
  λr:InstrCounterRep.
  λself: Unit→InstrCounter.
    λ_:Unit.
      let super = setCounterClass r self unit in
         {get = super.get,
          set = λi:Nat. (r.a:=succ(!(r.a)); super.set i),
          inc = super.inc,
          accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : InstrCounterRep →
                    (Unit→InstrCounter) →Unit →InstrCounter
```

最后更改 `newInstrCounter`，令其向 `fix` 构造的 thunk 提供一个虚设的实参。

```
newInstrCounter =
  λ_:Unit. let r = {x=ref 1, a=ref 0} in
              fix (instrCounterClass r) unit;
▶ newInstrCounter : Unit →InstrCounter
```

现在确实可以用 `newInstrCounter` 构造对象。

```
ic = newInstrCounter unit;
▶ ic : InstrCounter
```

回想一下，在引入 thunk 之前，恰恰就是这一步发散了。

以下测试展示 `accesses` 方法怎样如我们所愿，同时统计对 `set` 和对 `inc` 的调用。

```
(ic.set 5; ic.accesses unit);
▶ 1 : Nat
(ic.inc unit; ic.get unit);
▶ 6 : Nat
ic.accesses unit;
▶ 2 : Nat
```

*18.11.1　习题［推荐，★★★］*　用 `fullref` 检查器实现以下对上述各类的扩展。

+ 改写 `instrCounterClass`，使它也统计对 `get` 的调用。
+ 为修改后的 `instrCounterClass` 派生子类，像 §18.4 那样增加 `reset` 方法。
+ 再像 §18.7 那样派生一个也支持备份的子类。

== 18.12　一种更高效的实现 <tapl-18-12>

以上测试表明，我们对类的实现符合 Smalltalk、C++、Java 等语言中通过 `self` 调用方法的“开放递归”行为。不过，从效率的角度看，这个实现并不完全令人满意。为了使 `fix` 的计算收敛而插入的所有 thunk，都会推迟类的方法表的计算。特别是，方法体内部所有对 `self` 的调用都变成了 `(self unit)`。也就是说，每次通过 `self` 递归调用一个方法，都要重新构造对象的整张方法表！

构造对象时如果使用引用单元来给类层次中的递归“打结”，就能避免所有这些重复计算。#footnote[这一想法与习题 13.5.8 解答中所用的基本相同。感谢 James Riely 指出，利用 Source 类型的协变性可以将它用于类构造。]我们不再把类对一个稍后才由 `fix` 构造出来的方法记录 `self` 抽象，而是先分配单元，再对指向方法记录的引用抽象。换句话说，要实例化一个类，先为方法分配一个堆单元（以虚设值初始化），然后构造真正的方法（将指向该堆单元的指针传给它们，使它们可以借此递归调用），最后回填该单元，使它包含真正的方法。例如，再来看一遍 `setCounterClass`。

```
setCounterClass =
  λr:CounterRep. λself: Ref SetCounter.
    {get = λ_:Unit. !(r.x),
     set = λi:Nat. r.x:=i,
     inc = λ_:Unit. (!self).set (succ ((!self).get unit))};
▶ setCounterClass : CounterRep →(Ref SetCounter) →SetCounter
```

`self` 参数是指向含有当前对象的方法的单元的指针。调用 `setCounterClass` 时，该单元以虚设值初始化。

```
dummySetCounter =
  {get = λ_:Unit. 0,
   set = λi:Nat. unit,
   inc = λ_:Unit. unit};
▶ dummySetCounter : SetCounter
newSetCounter =
  λ_:Unit.
    let r = {x=ref 1} in
    let cAux = ref dummySetCounter in
    (cAux := (setCounterClass r cAux); !cAux);
▶ newSetCounter : Unit →SetCounter
```

不过，所有解引用操作 `(!self)` 都受 λ 抽象保护，所以真正对单元解引用，总要等到 `newSetCounter` 已经将其回填之后。

若要支持构建 `setCounterClass` 的子类，还需进一步精化它的类型。每个类都预期 `self` 参数所指向的记录与自己构造的方法记录具有相同类型。即若定义带访问计数的计数器子类，它的 `self` 参数就会指向此类计数器的方法记录。但如 §15.5 所见，`Ref SetCounter` 和 `Ref InstrCounter` 并不相容，允许将后者提升为前者会破坏 soundness。这样，在 `instrCounterClass` 的定义中试图创建 `super` 时就会遇到问题（参数类型失配）。

```
instrCounterClass =
  λr:InstrCounterRep. λself: Ref InstrCounter.
  let super = setCounterClass r self in
  {get = super.get,
   set = λi:Nat. (r.a:=succ(!(r.a)); super.set i),
   inc = super.inc,
   accesses = λ_:Unit. !(r.a)};
▶ Error: parameter type mismatch
```

解决办法是用 `Source` 取代 `self` 类型中的 `Ref` 构造子，即只将读取方法指针的权限交给类。它反正也不需要写入权限。如 §15.5 所见，`Source` 允许协变子类型，即 `Source InstrCounter <: Source SetCounter`，于是 `instrCounterClass` 中创建 `super` 就能通过类型检查。

```
setCounterClass =
  λr:CounterRep. λself: Source SetCounter.
    {get = λ_:Unit. !(r.x),
     set = λi:Nat. r.x:=i,
     inc = λ_:Unit. (!self).set (succ ((!self).get unit))};
▶ setCounterClass : CounterRep →(Source SetCounter) →SetCounter
instrCounterClass =
  λr:InstrCounterRep. λself: Source InstrCounter.
  let super = setCounterClass r self in
  {get = super.get,
   set = λi:Nat. (r.a:=succ(!(r.a)); super.set i),
   inc = super.inc,
   accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : InstrCounterRep →
                    (Source InstrCounter) →InstrCounter
```

为了构造带访问计数的计数器对象，首先像前面那样定义一组虚设的方法，充当 `self` 指针的初值。

```
dummyInstrCounter =
  {get = λ_:Unit. 0,
   set = λi:Nat. unit,
   inc = λ_:Unit. unit,
   accesses = λ_:Unit. 0};
▶ dummyInstrCounter : InstrCounter
```

随后为实例变量和方法分配堆空间，调用 `instrCounterClass` 构造实际的方法，再回填引用单元，从而创建出对象。

```
newInstrCounter =
  λ_:Unit.
    let r = {x=ref 1, a=ref 0} in
    let cAux = ref dummyInstrCounter in
    (cAux := (instrCounterClass r cAux); !cAux);
▶ newInstrCounter : Unit →InstrCounter
```

现在，每次创建对象时，`instrCounterClass` 和它调用的 `setCounterClass` 都只构造一次方法表。这达到了最初的目的，但效率仍未尽如人意。毕竟，为每个带访问计数的计数器对象构造的方法表总是完全相同，似乎应当可以只在定义类时计算一次，再也不重算。第 27 章将展示如何用第 26 章引入的有界量化做到这一点。

== 18.13　回顾 <tapl-18-13>

本章第一节列出了面向对象编程风格的若干特征。现在回顾这些特征，简要说明它们与本章例子之间的关系。

+ *多种表示。* 本章所见的所有对象都是计数器，即都属于类型 `Counter`。但它们的表示差别很大，从 §18.2 的单个引用单元，到 §18.9 中包含多个引用的记录。每个对象都是函数记录，包含适合其内部表示的 `Counter` 方法实现（也许还有其他方法）。
+ *封装。* 对象的实例变量只有它自己的方法可以访问，这直接来自构造对象的方式。我们把实例变量记录传给构造函数，由它创建各个方法。显然，只有在这些方法内部才能指称实例变量。
+ *子类型。* 在这个框架中，对象类型之间的子类型关系就是函数记录类型之间通常的子类型关系。
+ *继承。* 我们通过从已有的超类将方法实现复制到新定义的子类来模拟继承。这里有一些有趣的技术细节。严格地说，超类和新子类都是从实例变量到方法记录的函数。子类先等待它的实例变量，再用收到的实例变量实例化超类，形成在同一组变量上操作的超类方法记录。
+ *开放递归。* 实际面向对象语言通过 `self`（或 `this`）提供开放递归。为了加以模拟，我们除了对实例变量做抽象，还对一个 `self` 参数做抽象，方法可以用它引用同一对象的其他方法。创建对象时用 `fix` 将递归“结起来”，确定这个参数的值。

*18.13.1　习题［★★★］*　对象的另一项有用特性是*对象同一性*。操作 `sameObject` 在两个实参求值到同一个对象时返回 `true`，在它们求值到不同时间创建（即由生成新对象的函数的不同调用创建）的对象时返回 `false`。如何扩展本章的对象模型以支持对象同一性？

== 18.14　文献说明 <tapl-18-14>

对象的编码一直是程序设计语言研究中各种实例和问题的重要来源。Reynolds（1978）给出了一种早期编码；Cardelli（1984）的一篇文章激起了广泛兴趣。Cook（1989）、Cook 和 Palsberg（1989）、Kamin（1988）与 Reddy（1988）发展了用不动点理解 `self` 的思想，Kamin 和 Reddy（1994）与 Bruce（1991）探讨了这些模型之间的关系。

Gunter 和 Mitchell（1994）收录了该领域若干重要的早期论文。Bruce、Cardelli 和 Pierce（1999）以及 Abadi 和 Cardelli（1996）综述了后来的发展。Bruce（2002）描绘了这一领域的最新进展。Palsberg 和 Schwartzbach（1994）以及 Castagna（1997）提供了研究对象及其类型系统基础的其他方法。

进一步的历史说明见第 32 章末尾。

#quote[人们把继承看得太重了。——Grady Booch]
