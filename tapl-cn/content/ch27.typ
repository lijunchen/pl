= 第 27 章　案例研究：再论命令式对象 <tapl-27>

第 18 章在带记录、引用和子类型的简单类型演算中发展出一系列惯用手法，刻画了命令式面向对象编程风格的核心。章末（§18.12），我们花了一番工夫改进对象的运行效率，将构造对象方法表的工作从方法调用时提前到了对象创建时。本章利用有界量化进一步提高该模型的效率。#footnote[本章例子都是带记录（图 15-3）和引用（图 13-1）的 $F_(<:)$ 项。配套的 OCaml 实现为 `fullfsubref`。]

§18.12 的关键想法是，调用类时向它传入指向“`self` 方法表”的*引用*。类利用该引用来定义自身的方法，我们随后再回填这个引用，使其指向类所返回的完整方法表。例如，设 `SetCounter` 和 `CounterRep` 分别是某个计数器类的公开接口与内部表示类型，其对象带有 `get`、`set` 和 `inc` 方法#footnote[译注：原书此处作 `SetCounterRep`，与下面的定义不符，故按定义改为 `CounterRep`。]：

```
SetCounter = {get:Unit→Nat, set:Nat→Unit, inc:Unit→Unit};
CounterRep = {x: Ref Nat};
```

这样就能实现一个支持 `set` 操作的计数器类：

```
setCounterClass =
  λr:CounterRep. λself: Source SetCounter.
    {get = λ_:Unit. !(r.x),
     set = λi:Nat. r.x:=i,
     inc = λ_:Unit. (!self).set (succ ((!self).get unit))};
▶ setCounterClass : CounterRep → (Source SetCounter) → SetCounter
```

我们为 `self` 参数选用类型 `Source SetCounter` 而非 `Ref SetCounter`，是因为在定义 `setCounterClass` 的子类时，新类的 `self` 将具有不同的类型。例如，设 `InstrCounter` 和 `InstrCounterRep` 分别是带访问计数的计数器类的接口与表示类型：

```
InstrCounter = {get:Unit→Nat, set:Nat→Unit,
                inc:Unit→Unit, accesses:Unit→Nat};
InstrCounterRep = {x: Ref Nat, a: Ref Nat};
```

则类本身可定义如下：

```
instrCounterClass =
  λr:InstrCounterRep. λself: Source InstrCounter.
    let super = setCounterClass r self in
    {get = super.get,
     set = λi:Nat. (r.a:=succ(!(r.a)); super.set i),
     inc = super.inc,
     accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : InstrCounterRep → (Source InstrCounter) → InstrCounter
```

此处 `self` 参数的类型为 `Source InstrCounter`。为了在构造 `super` 时将这个 `self` 作为 `setCounterClass` 的 `self` 实参传入，我们必须能从 `Source InstrCounter` 强制转换为 `Source SetCounter`。协变的 `Source` 构造子允许这种强制转换，而不变的 `Ref` 构造子则不允许。

不过，正如 §18.12 末尾所指出的，这种类模型的效率仍未达到最佳。既然由给定类实例化的每个对象都关联着同一张方法表，我们理应能在创建*类*时只构造一次方法表，此后每次创建对象都复用它。这也能更准确地反映现实中面向对象语言的实现惯例：对象本身并不携带任何方法，而只保存一个指针，指向代表其所属类的数据结构，方法就实际存储在那里。#footnote[实际上，现实中的面向对象语言还会更进一步。在某些实现中，每个类并不计算并保存一张完整的方法表，而只保存它相对于超类新增或覆盖的方法；因此我们这里意义上的方法表根本不会被构造出来——在调用方法时，概念上只需从接收者对象所属的实际类出发，沿类层次向上查找，直至找到所需方法的定义。这种运行时查找给静态类型分析带来了棘手的问题，这里不作讨论。（译注：作者在勘误中指出，这只是理解方法查找的简化模型，实际实现往往采用更高效的分派机制。正文中“在某些实现中”“概念上”两处限定即据此添加。）]

换个角度看，上面各类的参数顺序（先实例变量，再 `self`）其实是反的：构造类的方法表需要 `self` 参数，而实例变量记录 `r` 直到实际调用方法时才会用到。若将 `self` 放在第一个参数位置，就能在传入 `r` 之前先算出方法表；我们可以把类对 `self` 实参作一次部分应用，一劳永逸地完成这项计算，再把所得的方法表分别应用于多个实例变量记录，从而得到多个副本。具体来说，我们希望将 `setCounterClass` 改写如下：

```
setCounterClass =
  λself: Source (CounterRep→SetCounter).
  λr:CounterRep.
    {get = λ_:Unit. !(r.x),
     set = λi:Nat. r.x:=i,
     inc = λ_:Unit. (!self r).set (succ ((!self r).get unit))};
▶ setCounterClass : (Source (CounterRep→SetCounter)) → CounterRep → SetCounter
```

这个版本与前一个版本有三处显著区别。首先，新版本先接受 `self`，再接受 `r`。其次，`self` 所指向的类型从 `SetCounter` 变成了 `CounterRep→SetCounter`；这是第一处改动的必然结果，因为 `self` 指向的值必须与类返回的方法表具有相同类型。第三，类体中每一处 `!self` 都改成了 `(!self r)`；这是第二处改动的必然结果。

新计数器的实例化函数定义如下：

```
newSetCounter =
  let m = ref (λr:CounterRep. error as SetCounter) in
  let m' = setCounterClass m in
  (m := m';
   λ_:Unit. let r = {x=ref 1} in m' r);
▶ newSetCounter : Unit → SetCounter
```

注意，该定义的前三行只在定义 `newSetCounter` 时求值一次。求值在末行的平凡抽象处停下，此后可反复应用该抽象以创建对象；每次调用都会为新的实例变量记录 `r` 分配存储，并用 `r` 实例化方法表 `m'`，从而产生一个新对象。#footnote[译注：作者在勘误中修正了本章对效率的判断。每个类只计算一次的 `m'` 是一个从状态到方法记录的函数，每次进行形如 `(!self r)` 的开放递归调用仍会重新构造方法记录；因此这一编码实现了预期的类型与行为，开销却可能比 §18.12 更高。]

可惜，以这种方式重排 `setCounterClass` 后，状态类型 `CounterRep` 出现在了*逆变*位置；当我们试图定义 `setCounterClass` 的子类时，这一变化便会反过来制造麻烦。

```
instrCounterClass =
  λself: Source (InstrCounterRep→InstrCounter).
  let super = setCounterClass self in
  λr:InstrCounterRep.
    {get = (super r).get,
     set = λi:Nat. (r.a:=succ(!(r.a)); (super r).set i),
     inc = (super r).inc,
     accesses = λ_:Unit. !(r.a)};
▶ Error: parameter type mismatch
```

失配发生在 `super` 的定义处：我们把传给子类的同一个 `self` 用来实例化超类 `setCounterClass`。然而，当前的 `self` 是指向类型为 `InstrCounterRep→InstrCounter` 之函数的引用，而该函数类型并非 `CounterRep→SetCounter` 的子类型——箭头的左侧方向反了（按函数参数逆变的要求，此处需要 `CounterRep <: InstrCounterRep`，但实际上带有额外字段 `a` 的 `InstrCounterRep` 才是 `CounterRep` 的子类型）。#footnote[译注：括注为译者所加，原书只说“箭头左侧的方向反了”。]

借助有界量化再改写一次 `setCounterClass`，就能解决这一难题。

```
setCounterClass =
  λR<:CounterRep.
  λself: Source(R→SetCounter).
  λr: R.
    {get = λ_:Unit. !(r.x),
     set = λi:Nat. r.x:=i,
     inc = λ_:Unit. (!self r).set (succ((!self r).get unit))};
▶ setCounterClass : ∀R<:CounterRep. (Source (R→SetCounter)) → R → SetCounter
```

这一改动使 `setCounterClass` 对传入的 `self` 参数要求稍宽松一些。打个拟人的比方，旧版 `setCounterClass` 对环境说的是：“请给我一个接受 `CounterRep` 参数的 `self`，我将用它构造一张同样期望 `CounterRep` 参数的方法表。”而新版则说：“请告诉我正在构造的对象的表示类型 `R`；这个类型至少要有 `x` 字段，因为我要用到它。再给我一个指向 `self` 的引用，使它接受 `R` 参数并返回一张至少包含 `SetCounter` 接口各方法的方法表，我便会构造并返回另一张同样接受 `R` 参数的方法表。”

在定义子类 `instrCounterClass` 时，这一改动的效果最为明显。

```
instrCounterClass =
  λR<:InstrCounterRep.
  λself: Source(R→InstrCounter).
  λr: R.
    let super = setCounterClass [R] self in
    {get = (super r).get,
     set = λi:Nat. (r.a:=succ(!(r.a)); (super r).set i),
     inc = (super r).inc,
     accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : ∀R<:InstrCounterRep.
                        (Source (R→InstrCounter)) → R → InstrCounter
```

这个定义之所以成功而上一版失败，原因在于绑定给 `super` 的表达式中对 subsumption 的运用有所不同——我们在那里提升 `self` 的类型，使超类能够接受它。先前我们试图证明

```
Source(InstrCounterRep→InstrCounter) <: Source(CounterRep→SetCounter)
```

这是不成立的。现在我们只需证明

```
Source(R→InstrCounter) <: Source(R→SetCounter)
```

这是成立的。

新的类编码中的对象创建函数与旧版很相似。例如，下面就是带访问计数的计数器子类的对象创建函数：

```
newInstrCounter =
  let m = ref (λr:InstrCounterRep. error as InstrCounter) in
  let m' = instrCounterClass [InstrCounterRep] m in
  (m := m';
   λ_:Unit. let r = {x=ref 1, a=ref 0} in m' r);
▶ newInstrCounter : Unit → InstrCounter
```

唯一的区别在于，需要用实例变量记录的实际类型 `InstrCounterRep` 来实例化 `instrCounterClass`。与之前一样，前三行只在建立 `newInstrCounter` 的绑定时执行一次。

最后，下面几个测试展示了我们的计数器确实按预期运行：

```
ic = newInstrCounter unit;
ic.inc unit;
ic.get unit;
▶ 2 : Nat

ic.accesses unit;
▶ 1 : Nat
```

*27.1　习题〔推荐，★★★〕*　我们新的类编码依赖于 `Source` 类型构造子的协变性。在仅支持有界量化与不变 `Ref` 构造子的语言中，能否达到同样的效率（即给出具有相同操作行为的良类型类编码）？□
