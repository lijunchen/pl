= 第 27 章　案例研究：再论命令式对象 <tapl-27>

第 18 章借助带记录、引用和子类型的简单类型演算，刻画了命令式面向对象编程的核心机制。章末（第 18.12 节）为了提高对象的运行效率，我们将构造对象方法表的工作由调用方法时提前到了创建对象时。本章尝试用有界量化进一步提高模型的效率。#footnote[本章例子都是带记录（图 15-3）和引用（图 13-1）的 $F_(<:)$ 项。配套的 OCaml 实现为 fullfsubref。]

第 18.12 节的关键想法是，调用类时向它传入对“self 方法表”的引用。类利用这个引用来定义自己的方法，稍后再回填引用，让它指向类所返回的完整方法表。例如，设 SetCounter 和 CounterRep 分别是某个计数器类的公开接口和内部表示类型，其对象具有 get、set、inc 方法。

```
SetCounter = {get:Unit→Nat, set:Nat→Unit, inc:Unit→Unit};
CounterRep = {x: Ref Nat};
```

这样就能实现一个支持 set 操作的计数器类。

```
   setCounterClass =
      λr:CounterRep. λself: Source SetCounter.
        {get = λ_:Unit. !(r.x),
         set = λi:Nat. r.x:=i,
         inc = λ_:Unit. (!self).set (succ ((!self).get unit))};
▶ setCounterClass : CounterRep → (Source SetCounter) → SetCounter
```

self 参数采用 Source SetCounter 类型而非 Ref SetCounter，是因为在定义 setCounterClass 的子类时，新类的 self 具有不同的类型。例如，设 InstrCounter 和 InstrCounterRep 分别为带访问计数功能的计数器类的接口和表示类型。

```
InstrCounter = {get:Unit→Nat, set:Nat→Unit,
                inc:Unit→Unit, accesses:Unit→Nat};
InstrCounterRep = {x: Ref Nat, a: Ref Nat};
```

类本身可定义如下。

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

这里 self 参数的类型为 Source InstrCounter。为在构造 super 时把它传给 setCounterClass 充作 self，必须能将 Source InstrCounter 转换成 Source SetCounter。协变的构造子 Source 允许这种强制转换，不变的 Ref 则不允许。

不过正如第 18.12 节末尾所说，此类模型的效率仍未达到最佳。同一个类的各个实例共用一套方法，因此希望在创建类时构造一次方法表，以后每次创建对象都能复用它。这样更贴近现实中面向对象语言的实现惯例。对象可通过一个指针访问所属类的数据结构，方法就存储在这个结构中。#footnote[实际上，现实中的面向对象语言还会更进一步。有一种实现只在每个类中保存本类新增的方法以及本类重新定义的父类方法。这样就不必为每个类构造一张完整的方法表。调用方法时，概念上可以从接收对象所属的实际类沿继承层次向上查找，直至找到方法定义。这样的动态查找给静态类型分析带来了难题，本章不再讨论。译注：作者在勘误中指出，这只是理解方法查找的简化模型，实际实现常用更高效的机制。]

换个说法，上面各类的参数顺序（先实例变量，再 self）颠倒了。构造类的方法表需要 self，而实例变量记录 $r$ 直到实际调用方法时才会用到。若把 self 放在首位，就能在收到 $r$ 之前计算方法表。设想先对类作一次部分应用，把 self 传入，让这部分计算只发生一次。此后，只须分别传入各对象的实例变量记录，即可得到各自的方法记录。具体地说，希望将 setCounterClass 改写如下。

```
   setCounterClass =
      λself: Source (CounterRep→SetCounter).
      λr:CounterRep.
        {get = λ_:Unit. !(r.x),
         set = λi:Nat. r.x:=i,
         inc = λ_:Unit. (!self r).set (succ ((!self r).get unit))};
▶ setCounterClass : (Source (CounterRep→SetCounter)) → CounterRep → SetCounter
```

这个版本有三处显著变化。首先，它先接受 self，再接受 $r$。其次，self 所指向的值原是 SetCounter，现在则是类型为 CounterRep→SetCounter 的函数。这是第一处变化的必然结果，因为它必须与类返回的方法表的类型相同。第三，类体中每处 `!self` 都变成了 `(!self r)`，这是第二处变化的必然结果。

新计数器的实例化函数如下。

```
   newSetCounter =
      let m = ref (λr:CounterRep. error as SetCounter) in
      let m′ = setCounterClass m in
      (m := m′;
       λ_:Unit. let r = {x=ref 1} in m′ r);
▶ newSetCounter : Unit → SetCounter
```

注意定义的前三行只在定义 newSetCounter 时求值一次。求值在末行的简单抽象处停下，此后可反复应用该抽象以创建对象。每次调用都为新的实例变量记录 $r$ 分配存储，然后用 $r$ 实例化方法表 $m'$，产生新对象。#footnote[译注：作者在第 411–416 页的勘误中修正了本章对效率的判断。每个类只计算一次的 $m'$ 是一个从状态到方法记录的函数。每次进行形如 `(!self r)` 的开放递归调用，仍会重新构造方法记录。因此这一编码实现了所需的类型与行为，开销却可能比第 18.12 节更高。]

可惜经过这种重排，状态类型 CounterRep 出现在了逆变位置。试图定义 setCounterClass 的子类时，这一变化就会带来麻烦。

```
   instrCounterClass =
      λself: Source (InstrCounterRep→InstrCounter).
      let super = setCounterClass self in
      λr:InstrCounterRep.
      {get = (super r).get,
        set = λi:Nat. (r.a:=succ(!(r.a)); (super r).set i),
        inc = (super r).inc,
        accesses = λ_:Unit. !(r.a)};
▶ 错误：参数类型不匹配
```

不匹配发生在 super 的定义处。我们用传给子类的同一个 self 来实例化超类 setCounterClass。然而当前的 self 引用的函数类型是 InstrCounterRep→InstrCounter，它不是 CounterRep→SetCounter 的子类型，因为函数参数类型逆变，此处本应有 `CounterRep <: InstrCounterRep`，而带有额外字段 $a$ 的 InstrCounterRep 才是 CounterRep 的子类型。

再改写一次 setCounterClass，这次利用有界量化，就能解决这一难题。

```
   setCounterClass =
      λR<:CounterRep.
      λself: Source(R→SetCounter).
      λr:R.
        {get = λ_:Unit. !(r.x),
         set = λi:Nat. r.x:=i,
         inc = λ_:Unit. (!self r).set (succ((!self r).get unit))};
▶ setCounterClass : ∀R<:CounterRep. (Source (R→SetCounter)) → R → SetCounter
```

这一改动放宽了 setCounterClass 对传入的 self 参数的要求。用拟人的说法，旧版 setCounterClass 向环境提出的要求是：“请传给我一个 self 参数，使它能接受 CounterRep 作为参数，我将用它构造一张同样要求 CounterRep 参数的方法表。”新版则说：“请告诉我正在构造的对象的表示类型 $R$。该类型至少要有 $x$ 字段，因为我要使用它。再给我一个 self 的引用，使 self 接受 $R$ 参数并返回一张方法表，其中至少要有 SetCounter 接口中的方法。这样我就会构造并返回另一张同类的方法表。”

在定义子类 instrCounterClass 时，这一改变的作用最为明显。

```
   instrCounterClass =
      λR<:InstrCounterRep.
      λself: Source(R→InstrCounter).
      λr:R.
        let super = setCounterClass [R] self in
        {get = (super r).get,
         set = λi:Nat. (r.a:=succ(!(r.a)); (super r).set i),
         inc = (super r).inc,
         accesses = λ_:Unit. !(r.a)};
▶ instrCounterClass : ∀R<:InstrCounterRep.
                      (Source (R→InstrCounter)) → R → InstrCounter
```

两版定义的差别，在于对 super 的定义式应用 subsumption 规则时，需要把 self 的类型提升到什么类型，超类才能接受它。先前要证明

```
Source(InstrCounterRep→InstrCounter) <: Source(CounterRep→SetCounter)
```

这个命题为假。现在只需证明 `Source(R→InstrCounter) <: Source(R→SetCounter)`，这个命题成立。

新类编码中的对象创建函数与旧版很相似。例如，下面就是带访问计数功能的子类的创建函数。

```
  newInstrCounter =
     let m = ref (λr:InstrCounterRep. error as InstrCounter) in
     let m′ = instrCounterClass [InstrCounterRep] m in
     (m := m′;
       λ_:Unit. let r = {x=ref 1, a=ref 0} in m′ r);
▶ newInstrCounter : Unit → InstrCounter
```

唯一的区别是需要用实例变量记录的实际类型 InstrCounterRep 来实例化 instrCounterClass。与以前一样，前三行只在建立 newInstrCounter 的绑定时执行一次。

最后通过几个测试来检验计数器确实有预期的行为。

```
    ic = newInstrCounter unit;
    ic.inc unit;
    ic.get unit;
▶ 2 : Nat
    ic.accesses unit;
▶ 1 : Nat
```

*27.1　习题〔推荐，★★★〕*　新的类编码依赖于类型构造子 Source 的协变性。如果语言只有有界量化和不变的构造子 Ref，能否获得同样的效率，即给出操作行为相同且良类型的类编码？□
