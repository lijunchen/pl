#import "figures/rules.typ": grammar, rule-figure, section

= 第 19 章　案例研究：Featherweight Java <tapl-19>

第 18 章展示了如何用带子类型、记录和引用的 λ 演算模拟面向对象编程的若干关键特性。那一章的目标是借助更基本的特性来*编码*这些特性，以加深对其理解。本章采取另一种思路，展示如何将前几章的思想加以调适，用以*直接*处理一门基于 Java 的面向对象核心语言。#footnote[本章示例均为 Featherweight Java（图 19-1 至图 19-4）中的项。本章没有配套的 OCaml 实现；相反，由于 FJ 有意设计为 Java 的严格子集，任何 Java 实现都可用来运行这些示例。]假定读者已熟悉 Java。

== 19.1　引言 <tapl-19-1>

形式化建模对程序设计语言这类复杂实际系统的设计大有助益。形式模型既能精确刻画设计的某一方面，陈述并证明其性质，也能引导我们留意原本可能忽略的问题。不过，构建模型时，完整性与紧凑性之间存在张力：模型同时涵盖的方面越多，就越难驾驭。明智的做法往往是选择完整性稍逊却更紧凑的模型，以最小的投入换取最大的洞见。近来涌现的一批探讨 Java 形式性质的论文正是采取了这一策略——略去并发与反射等高级特性，专注于完整语言中得以运用成熟理论的片段。

Igarashi、Pierce 和 Wadler（1999）提出了 *Featherweight Java*（简称 FJ），作为模拟 Java 类型系统的*极小*核心演算的候选方案。在紧凑性与完整性之间，FJ 的设计几乎执拗地偏爱前者，其项仅有五种形式：对象创建、方法调用、字段访问、类型转换与变量。它的语法、定型规则和操作语义可轻松排进一页美式信纸。事实上，其设计目标正是在保留 Java 定型核心特性的前提下，尽可能多地省略其他特性——甚至连赋值也不例外。FJ 与 Java 的一个纯函数式核心直接对应，也就是说，每个 FJ 程序按字面写法就是可执行的 Java 程序。

FJ 只比 λ 演算或 Abadi 和 Cardelli 的对象演算（1996）稍大，而比 Java 这类基于类的语言的其他形式模型小得多——包括 Drossopoulou、Eisenbach 和 Khurshid（1999），Syme（1997），Nipkow 和 Oheimb（1998），以及 Flatt、Krishnamurthi 和 Felleisen（1998a，1998b）的模型。正因规模小巧，FJ 得以聚焦于寥寥几个关键问题。例如，下文将看到，在小步操作语义中刻画 Java 类型转换构造的行为，比我们预想的更棘手。

FJ 主要用于为 Java 的扩展建模。由于 FJ 本身极为紧凑，它能将注意力集中在扩展最核心的方面。此外，纯 FJ 的类型安全证明非常简单，即便加入相当可观的扩展，严格的安全性证明也可能依然可控。最初的 FJ 论文通过为 FJ 扩充 GJ（Bracha、Odersky、Stoutamire 和 Wadler，1998）风格的泛型类和方法，展示了这一用途。后续论文（Igarashi、Pierce 和 Wadler，2001）形式化了*原始类型*，它是 GJ 中为便于既有 Java 程序向 GJ 演进而引入的特性。Igarashi 和 Pierce（2000）以 FJ 为基础研究了 Java 的*内部类*特性。FJ 还被用于研究 Java 的类型保持编译（League、Trifonov 和 Shao，2001）与语义基础（Studer，2001）。

设计 FJ 的目标，是使类型安全证明尽可能简洁，同时抓住完整 Java 核心特性安全性论证的精髓。凡是只会使安全证明变*长*、却不会令其发生实质*变化*的语言特性，都可考虑省去。与同类研究一样，FJ 略去了并发和反射等高级特性。Java 有而 FJ 缺失的其他特性还包括赋值、接口、重载、向 `super` 发送消息、空指针、基类型（`int`、`boolean` 等）、抽象方法声明、内部类、子类字段对超类字段的遮蔽、访问控制（`public`、`private` 等）以及异常。FJ *确实*模拟的 Java 特性则包括相互递归的类定义、对象创建、字段访问、方法调用、方法覆盖、通过 `this` 实现的方法递归、子类型和类型转换。

省去赋值是 FJ 的一项关键简化。我们假定对象的字段由其构造器初始化，此后永不改变。这把 FJ 限定在 Java 的一个“函数式”片段内，许多常见的 Java 惯用法（如使用 `java.util.Enumeration` 枚举器）都无法表示。不过，这一片段在计算上是完备的（不难将 λ 演算编码其中），且规模足以容纳实用的程序——例如，Felleisen 和 Friedman 的 Java 教材（1998）中就有许多程序采用纯函数式风格。

== 19.2　概览 <tapl-19-2>

在 FJ 中，程序由一组类定义和一个待求值的项构成，后者对应于完整 Java 中 `main` 方法的主体。以下是几个典型的 FJ 类定义。

```java
class A extends Object { A() { super(); } }
class B extends Object { B() { super(); } }

class Pair extends Object {
  Object fst;
  Object snd;
  // 构造器
  Pair(Object fst, Object snd) {
    super(); this.fst=fst; this.snd=snd;
  }
  // 方法定义
  Pair setfst(Object newfst) {
    return new Pair(newfst, this.snd);
  }
}
```

为求语法规整，我们总是显式写出超类（即便它是 `Object`），总是完整写出构造器（即便对于 `A` 和 `B` 这样的平凡类），并且在字段访问或方法调用中总是显式指明接收者——即便接收者是 `this`（如 `this.snd`）。构造器始终采用同一套规范形式：每个字段各对应一个同名参数；先调用 `super` 构造器初始化超类的字段，再将其余字段初始化为对应的参数。在本例中，三个类的超类都是没有任何字段的 `Object`，故调用 `super` 时不带实参。构造器是 FJ 程序中唯一会出现 `super` 或 `=` 的地方。由于 FJ 不提供带副作用的操作，方法体总是由 `return` 及其后紧跟的一个项构成，`setfst()` 的方法体便是如此。

FJ 有五种项形式。例中的 `new A()`、`new B()` 和 `new Pair(...,...)` 是*对象构造*，而 `... .setfst(...)` 是*方法调用*。在 `setfst` 的方法体中，项 `this.snd` 是*字段访问*，而出现的 `newfst` 和 `this` 则是*变量*。#footnote[在语法上，FJ 与 Java 略有不同：它将 `this` 视作变量而非关键字。]在上述定义的语境下，项

```java
new Pair(new A(), new B()).setfst(new B())
```

求值为 `new Pair(new B(), new B())`。

余下的一种项形式是*类型转换*（见 §15.5）。项

```java
((Pair)new Pair(new Pair(new A(), new B()),
                new A()).fst).snd
```

求值为 `new B()`。子项 `(Pair)t`（其中 $t$ 为 `new Pair(...).fst`）是一个类型转换。此处需要这一类型转换，因为 $t$ 访问的是 `fst` 字段，而该字段声明所存放的是 `Object`，但紧接着对 `snd` 字段的访问仅对 `Pair` 有效。运行时，求值规则会检查 `fst` 字段中存放的 `Object` 是否为 `Pair`（本例中检查通过）。

省去副作用带来了一个可喜的副作用：求值可以轻松且完全地在 FJ 自身的语法内形式化，无需引入额外机制来为堆建模（见第 13 章）。FJ 有三条基本计算规则，分别对应字段访问、方法调用和类型转换。回想 λ 演算，函数应用的求值规则假定函数已先化简为 λ 抽象；类似地，在 FJ 中，求值规则假定被操作的对象已先化简为 `new` 项。λ 演算的口号是“一切皆函数”，而这里是“一切皆对象”。

下面这个例子展示了字段访问规则 E-ProjNew 的运作方式：
```
new Pair(new A(), new B()).snd ⟶ new B()
```

由于对象构造器采用固定语法，我们知道它为每个字段各设一个参数，且顺序与字段声明一致。此处字段依次为 `fst` 和 `snd`，访问 `snd` 字段便会选出第二个参数。

下面展示方法调用规则 E-InvkNew 的运作方式：
```
new Pair(new A(), new B()).setfst(new B())
⟶ [newfst ↦ new B(), this ↦ new Pair(new A(), new B())]
     new Pair(newfst, this.snd)
即 new Pair(new B(), new Pair(new A(), new B()).snd)
```

这次调用的接收者是对象 `new Pair(new A(), new B())`，因此我们到 `Pair` 类中查找方法 `setfst`，查得其形参为 `newfst`，方法体为 `new Pair(newfst, this.snd)`。这次调用便归约到该方法体——其中形参由实参代换，特殊变量 `this` 由接收者对象代换。这与 λ 演算的 β 归约规则（E-AppAbs）颇为相似；主要差异在于，接收者所属的类决定了去何处查找方法体（从而支持方法覆盖），并且要以接收者代换 `this`（从而支持“通过 `self` 实现的开放递归”）。#footnote[熟悉 Abadi 和 Cardelli 的对象演算（1996）的读者会看出，这与其中的 ς 归约规则十分相似。]与 λ 演算一样，若形参在方法体中出现多次，实参值就可能被复制多份；但由于 FJ 没有副作用，这一与标准 Java 语义的差异无法被观察到。

下面展示类型转换规则 E-CastNew 的运作方式：
```
(Pair)new Pair(new A(), new B()) ⟶ new Pair(new A(), new B())
```

一旦类型转换的操作数归约为对象，便很容易检查构造器的类是否为目标类的子类。若是（本例正是如此），归约就会去掉该类型转换；若不是，如 `(A)new B()`，便无规则适用，计算随即*卡住*，表示发生了运行时错误。

计算有三种卡住的方式：试图访问类未声明的字段，试图调用类未声明的方法（“无法理解消息”），或试图将对象转换为并非其运行时类超类的某个类型。我们将证明，前两种情况在良类型程序中永不发生；而在不含向下转换（也不含“stupid cast”——这一技术细节将于后文解释）的良类型程序中，第三种情况也永不发生。

我们采用标准的按值调用求值策略。上述第二个示例项的求值步骤如下，每一步均用下划线标出下一个待归约的子项。

#block[
`((Pair)`#underline[`new Pair(new Pair(new A(),new B()),new A()).fst`]`).snd` \
`⟶ `#underline[`((Pair)new Pair(new A(),new B()))`]`.snd` \
`⟶ `#underline[`new Pair(new A(),new B()).snd`] \
`⟶ new B()`
]

== 19.3　名义类型系统与结构类型系统 <tapl-19-3>

在着手正式定义 FJ 之前，我们不妨先停下来考察 FJ（乃至 Java）与本书主要讨论的各类有类型 λ 演算之间一项根本性的风格差异。这项差异关乎*类型名*的地位。

在前几章中，我们时常为冗长或复杂的复合类型定义简短的名字，以提高示例的可读性，例如：
```
NatPair = {fst:Nat, snd:Nat};
```
这类定义纯粹是为了书写便利：名字 `NatPair` 不过是 `{fst:Nat,snd:Nat}` 的简单缩写，二者在任何语境中都可互换。因此在对演算作形式化表述时，我们一直略去了缩写。

相形之下，在 Java 以及许多广泛使用的程序设计语言中，类型定义扮演的角色要重要得多。Java 程序里用到的每一个复合类型都有名字；每当声明局部变量、字段或方法参数的类型时，我们总是通过给出这个名字来声明。像 `{fst:Nat,snd:Nat}` 这样的“裸”类型根本不能出现在这些位置。

这些类型名在 Java 的子类型关系中至关重要。每当（在类或接口定义中）引入新名字时，程序员都须显式声明新类型扩展哪些类和接口（对于新类与已有接口，则称为“实现”）。编译器会检查这些声明，确保新类或新接口提供的功能确实扩展了各个超类或超接口的功能——这项检查对应于有类型 λ 演算中的记录子类型。至此，类型*名*之间的子类型关系便定义为所声明的直接子类型关系的自反传递闭包。如果一个名字没有被声明为另一个名字的子类型，那它就不是。

像 Java 这样名字具有实质意义、子类型关系需显式声明的类型系统，称为*名义类型系统*；像本书大多数章节讨论的那样，名字并非必需、子类型直接基于类型结构定义的类型系统，称为*结构类型系统*。

与结构式表述相比，名义类型系统有利也有弊。或许最重要的优点在于，名义系统中的类型名不仅在类型检查期间有用，在运行时同样有用。多数名义语言都会给每个运行时对象附上一个包含其类型名的首部字，具体表示为指向某运行时数据结构的指针，该结构描述该类型并给出指向其各个直接超类型的指针。这些类型标签用途广泛，包括运行时类型测试（如 Java 的 `instanceof` 测试与向下转换）、打印、将数据结构编组为二进制形式以便存入文件或经网络传输，以及支持反射机制——使程序能在运行时动态探查所获对象的字段与方法。结构系统同样可以支持运行时类型标签（见 Glew，1999；League、Shao 和 Trifonov，1999；League、Trifonov 和 Shao，2001 及其所引文献），但它们构成了额外的独立机制；而在名义系统中，运行时标签与编译时类型是同一回事。

名义系统还有一项虽非根本却颇为可取的性质：它为递归类型——即定义中提及自身的类型——提供了自然而直观的处理方式。（第 20 章将详述递归类型。）这类类型在实际编程中无处不在，描述列表、树等常见数据结构都离不开它们；而名义系统以最直接的方式提供支持：在 `List` 自身的声明主体中引用 `List`，与引用任何其他类型一样轻而易举。事实上，即便是相互递归类型也同样直接：我们将类型名集合视作从一开始便已给定，因而就算类型 $A$ 的定义用到了名字 $B$，而 $B$ 的定义又反过来引用 $A$，也根本不存在“谁先定义”的问题。当然，结构类型系统同样能够处理递归类型；事实上，ML 等采用结构类型的高级语言通常会将递归类型与其他特性“打包”，因此在程序员看来，它们用起来与在名义语言中一样自然顺手。然而，在面向类型安全证明等基础研究的演算里，要严密处理递归类型，所需机制往往颇为沉重，允许相互递归类型时尤甚。在名义系统中，递归类型几乎是不费吹灰之力就能得到的，这无疑是一大优势。

名义系统的另一优点在于，检查一个类型是否为另一类型的子类型几乎轻而易举。当然，编译器仍须验证所声明的子类型关系是否安全——这本质上重复了结构子类型检查的工作——但对每个类型而言，这项验证只须在其定义处做一次，而不必在每次子类型检查时反复进行。这使得名义类型系统的类型检查器较容易获得良好性能。不过，在较为成熟的编译器中，名义风格与结构风格之别究竟对性能有多大影响尚无定论，因为精心设计的结构类型检查器也会采用专门的表示技术，将大多数子类型检查化简为单次比较（见 #link(<tapl-17-2>)[§17.2]）。

显式子类型声明常被称道的最后一项优点，是它能防止“spurious subsumption”——即程序在期待某一类型之处使用了另一截然不同、仅在结构上相容的类型的值，类型检查器却未能将其拒绝。这一点比前几项更具争议，因为还有其他——而且大有理由认为更好的——途径来防止 spurious subsumption，例如使用单构造子数据类型（#link(<tapl-11-10>)[§11.10]）或抽象数据类型（第 24 章）。

鉴于名义系统的诸多优势——尤其是类型标签的广泛用途与递归类型的简明处理——它在主流程序设计语言中成为常态并不令人意外。另一方面，程序设计语言研究文献关注的却几乎清一色是结构类型系统。

一个直接的原因是，至少在不涉及递归类型时，结构系统要更整洁优雅一些。在结构系统中，类型表达式是一个自足的整体，理解其含义所需的全部信息皆蕴含其中；而在名义系统中，我们总是要依托某个由类型名及其关联定义构成的全局集合来开展工作，这往往会使定义和证明都变得更冗长。

更有意思的原因是，研究文献倾向于关注更高级的特性——特别是为类型抽象提供强大支持的机制（参数多态、抽象数据类型、用户定义的类型算子、函子等）——以及 ML、Haskell 等体现这些特性的语言。可惜，这类特性与名义系统并不十分契合。例如，`List(T)` 这样的类型似乎本质上就是复合的：程序中某处只会有一处关于构造子 `List` 的定义，我们必须参照该定义才能了解 `List(T)` 的行为，因而无法将 `List(T)` 视作原子名字。少数名义语言曾扩展出这类“泛型”特性（Myers、Bank 和 Liskov，1997；Agesen、Freund 和 Mitchell，1997；Bracha、Odersky、Stoutamire 和 Wadler，1998；Cartwright 和 Steele，1998；Stroustrup，1997），但扩展后的产物已不再是纯粹的名义系统，而是两种方法颇为复杂的混合体。因此，设计带有高级类型特性的语言时，设计者往往更青睐结构方法。

完整阐明名义类型系统与结构类型系统之间的关系，仍是持续研究中的课题。

== 19.4　定义 <tapl-19-4>

现在我们转向 FJ 的形式化定义。

=== 语法

FJ 的语法见图 19-1。元变量 $A,B,C,D,E$ 遍历类名，$f,g$ 遍历字段名，$m$ 遍历方法名，$x$ 遍历参数名，$s,t$ 遍历项，$u,v$ 遍历值；`CL` 遍历类声明，$K$ 遍历构造器声明，$M$ 遍历方法声明。我们假定变量集合包含特殊变量 `this`，但 `this` 绝不能用作方法形参的名字；相反，在每个方法声明中，`this` 都被视为隐式绑定的。方法调用的求值规则（图 19-3 中的 E-InvkNew）除了以实参值代换形参，还会以恰当的对象代换 `this`。

#rule-figure("19-1", [Featherweight Java（语法与子类型）], [FJ])[
#section[语法]
#grammar(
  ($italic("CL")$, [类声明：], (($"class" C "extends" C thin {overline(C) thin overline(f) ; K thin overline(M)}$, []),)),
  ($K$, [构造器声明：], (($C(overline(C) thin overline(f)) thin {"super"(overline(f)) ; "this".overline(f) = overline(f)";"}$, []),)),
  ($M$, [方法声明：], (($C thin m(overline(C) thin overline(x)) thin {"return" t";"}$, []),)),
  ($t$, [项：], (($x$, [变量]), ($t.f$, [字段访问]), ($t.m(overline(t))$, [方法调用]), ($"new" C(overline(t))$, [对象创建]), ($(C) thin t$, [类型转换]))),
  ($v$, [值：], (($"new" C(overline(v))$, [对象创建]),)),
)
#section[子类型][$C "<:" D$]
$ C "<:" C wide frac(C "<:" D quad D "<:" E, C "<:" E) wide frac("CT"(C) = "class" C "extends" D thin {dots}, C "<:" D) $
]

字母上方的横线表示序列。$overline(f)$ 是 $f_1, dots, f_n$ 的简写（$overline(C), overline(x), overline(t)$ 等同理）；$overline(M)$ 表示 $M_1 dots M_n$，中间没有逗号。对两个序列配对所做的操作也类似简写：用 `C̄ f̄` 表示 `C₁ f₁,…,Cₙ fₙ`，其中 $n$ 是 $overline(C)$ 和 $overline(f)$ 的长度；用 `C̄ f̄;` 表示声明序列 `C₁ f₁;…Cₙ fₙ;`，用 `this.f̄=f̄;` 表示 `this.f₁=f₁;…this.fₙ=fₙ;`。我们假定字段声明序列、参数名序列以及方法声明序列中都没有重名。

声明 `class C extends D { C̄ f̄; K M̄ }` 引入一个名为 $C$、超类为 $D$ 的类。新类具有类型为 $overline(C)$ 的若干字段 $overline(f)$、唯一的构造器 $K$，以及一组方法 $overline(M)$。$C$ 中声明的实例变量添加到 $D$ 及其超类已声明的变量之上，且名字不得与后者重复。#footnote[在 Java 中，超类的实例变量可以重新声明——新声明会在当前类及其子类中遮蔽原声明。FJ 省去了这一特性。]另一方面，$C$ 的方法既可以覆盖 $D$ 中已有的同名方法，也可以增添 $C$ 特有的新功能。

构造器声明 `C(D̄ ḡ, C̄ f̄) {super(ḡ); this.f̄=f̄;}` 表明如何初始化 $C$ 实例的各个字段。它的形式完全由 $C$ 及其超类的实例变量声明决定：它*必须*接受与实例变量数目完全相同的参数，且其主体*必须*由两部分构成——先调用超类构造器，用参数 $overline(g)$ 初始化超类的字段，再将参数 $overline(f)$ 赋给 $C$ 所声明的同名新字段。（这些约束由图 19-4 中的类定型规则强制执行。）在完整 Java 中，当超类构造器需要实参时，子类构造器必须包含对它的调用；这正是此处构造器主体通过调用 `super` 来初始化超类实例变量的原因。倘若不计较让 FJ 成为 Java 的字面子集，我们大可省去对 `super` 的调用，让每个构造器直接初始化所有实例变量。

方法声明 `D m(C̄ x̄) {return t;}` 引入一个名为 $m$ 的方法，其结果类型为 $D$，参数 $overline(x)$ 的类型为 $overline(C)$。方法体仅为单条语句 `return t`。变量 $overline(x)$ 在 $t$ 中是绑定的，特殊变量 `this` 在 $t$ 中也视为绑定的。

类表 `CT` 是从类名 $C$ 到类声明 `CL` 的映射。程序是由一个类表和一个项组成的序对 $(op("CT"), t)$。为简化下文记号，我们始终假定一个*固定的*类表 `CT`。

每个类都通过 `extends` 声明一个超类。这就引出一个问题：`Object` 类的超类是什么？处理方式有多种，最简单的一种（也是本书所采用的）是将 `Object` 视作一个特殊类名，其定义*不*出现在类表中。在类表中查找字段的辅助函数为 `Object` 专设一条分支，返回空字段序列，记作 $bullet$；同时假定 `Object` 没有任何方法。#footnote[在完整 Java 中，`Object` 类实际上带有若干方法。FJ 忽略了这些方法。]

从类表中可以直接读出类之间的子类型关系。当 $C$ 是 $D$ 的子类型时，记作 $C "<:" D$——也就是说，子类型关系就是 `CT` 中各 `extends` 子句所给出的直接子类关系的自反传递闭包。图 19-1 给出了它的形式定义。

我们假定给定的类表满足以下合理性条件：

+ 对每个 $C in op("dom")("CT")$，有 `CT(C) = class C ...`。
+ $"Object" in.not op("dom")("CT")$。
+ 除 `Object` 外，`CT` 中任意位置出现的每个类名 $C$ 都满足 $C in op("dom")("CT")$。
+ `CT` 所诱导的子类型关系中不存在环——也就是说，$"<:"$ 关系具有反对称性，且在任意类声明 `class C extends D {...}` 中均有 $C != D$。

注意，类表所定义的类型*确实*允许递归，也就是说，类 $A$ 的定义可以在其方法和实例变量的类型中使用名字 $A$；类定义之间的相互递归同样允许。

*19.4.1　习题〔★〕*　类比带子类型的 λ 演算中的 S-Top 规则，人们或许会预期这里应当有一条规则，断言 `Object` 是每个类的超类型。为什么这里不需要这条规则？□

=== 辅助定义

定型规则和求值规则需要用到若干辅助定义，列于图 19-2。类 $C$ 的字段由字段查找函数 $op("fields")(C)$ 给出，它返回一个序列 $overline(C) space overline(f)$，将 $C$ 及其所有超类中声明的每个字段的类与字段名配对列出。类 $C$ 中方法 $m$ 的类型记为 $op("mtype")(m, C)$，是由参数类型序列 $overline(B)$ 和单个结果类型 $B$ 组成的序对，写作 $overline(B) arrow B$。类似地，类 $C$ 中方法 $m$ 的主体记为 $op("mbody")(m, C)$，是由参数序列 $overline(x)$ 和项 $t$ 组成的序对 $(overline(x), t)$。谓词 $op("override")(m, D, overline(C) arrow C_0)$ 判定能否在 $D$ 的子类中定义参数类型为 $overline(C)$、结果类型为 $C_0$ 的方法 $m$。若涉及方法覆盖——即超类中已声明同名方法——则新方法必须与旧方法类型相同。

#rule-figure("19-2", [Featherweight Java（辅助定义）], [FJ])[
#section[字段查找][$"fields"(C) = overline(C) thin overline(f)$]
$ "fields"("Object") = bullet $
$ frac("CT"(C) = "class" C "extends" D thin {overline(C) thin overline(f) ; K thin overline(M)} quad "fields"(D) = overline(D) thin overline(g), "fields"(C) = overline(D) thin overline(g)"," overline(C) thin overline(f)) $
#section[方法类型查找][$"mtype"(m, C) = overline(C) -> C$]
$ frac("CT"(C) = "class" C "extends" D thin {overline(C) thin overline(f) ; K thin overline(M)} quad B thin m(overline(B) thin overline(x)) thin {"return" t";"} in overline(M), "mtype"(m, C) = overline(B) -> B) $
$ frac("CT"(C) = "class" C "extends" D thin {overline(C) thin overline(f) ; K thin overline(M)} quad m "未在" overline(M) "中定义", "mtype"(m, C) = "mtype"(m, D)) $
#section[方法体查找][$"mbody"(m, C) = (overline(x), t)$]
$ frac("CT"(C) = "class" C "extends" D thin {overline(C) thin overline(f) ; K thin overline(M)} quad B thin m(overline(B) thin overline(x)) thin {"return" t";"} in overline(M), "mbody"(m, C) = (overline(x), t)) $
$ frac("CT"(C) = "class" C "extends" D thin {overline(C) thin overline(f) ; K thin overline(M)} quad m "未在" overline(M) "中定义", "mbody"(m, C) = "mbody"(m, D)) $
#section[合法的方法覆盖][$"override"(m, D, overline(C) -> C_0)$]
$ frac("若" "mtype"(m, D) = overline(D) -> D_0 "，则" overline(C) = overline(D) "且" C_0 = D_0, "override"(m, D, overline(C) -> C_0)) $
]

=== 求值

我们采用标准的按值调用操作语义（图 19-3）。字段访问、方法调用和类型转换这三条计算规则已在 §19.2 中说明，其余规则则形式化了按值调用策略。求值器正常终止时所能产生的值，是形如 `new C(v̄)` 的已完全求值的对象创建项。

#rule-figure("19-3", [Featherweight Java（求值）], [FJ])[
#section[求值][$t --> t'$]
$ frac("fields"(C) = overline(C) thin overline(f), ("new" C(overline(v))).f_i --> v_i) quad ("E-ProjNew") $
$ frac("mbody"(m, C) = (overline(x), t_0), ("new" C(overline(v))).m(overline(u)) --> [overline(x) |-> overline(u)"," "this" |-> "new" C(overline(v))] thin t_0) quad ("E-InvkNew") $
$ frac(C "<:" D, (D)("new" C(overline(v))) --> "new" C(overline(v))) quad ("E-CastNew") $
$ frac(t_0 --> t'_0, t_0.f --> t'_0.f) quad ("E-Field") $
$ frac(t_0 --> t'_0, t_0.m(overline(t)) --> t'_0.m(overline(t))) quad ("E-Invk-Recv") $
$ frac(t_i --> t'_i, v_0.m(overline(v), t_i, overline(t)) --> v_0.m(overline(v), t'_i, overline(t))) quad ("E-Invk-Arg") $
$ frac(t_i --> t'_i, "new" C(overline(v), t_i, overline(t)) --> "new" C(overline(v), t'_i, overline(t))) quad ("E-New-Arg") $
$ frac(t_0 --> t'_0, (C) thin t_0 --> (C) thin t'_0) quad ("E-Cast") $
]

注意，类型转换操作的运行时行为是测试被转换对象的实际类型是否为转换中所声明目标类型的子类型。若是，便舍弃该类型转换操作，直接以对象本身作为结果。这与 Java 的语义完全吻合：运行时类型转换不会以任何方式改变对象，它要么顺利通过，要么失败并抛出异常。而在 FJ 中，失败的类型转换不会抛出异常，只是因为没有适用的求值规则而卡住。

=== 定型

图 19-4 给出了项、方法声明和类声明的定型规则。环境 $Gamma$ 是从变量到类型的有限映射，记作 $overline(x) : overline(C)$。项的定型判断形如 $Gamma tack.r t : C$，读作“在环境 $Gamma$ 中，项 $t$ 具有类型 $C$”。这些定型规则是语法制导的，#footnote[我们效仿完整 Java，对定型关系采用算法式表述。有趣的是，在完整 Java 中，这一选择实际上是迫不得已的。见习题 19.4.6。]除类型转换有三条规则（见下文）外，每种项形式各对应一条规则。构造器和方法调用的定型规则检查每个实参的类型是否为相应形参所声明类型的子类型。我们对序列上的定型判断按显而易见的方式简写：以 $Gamma tack.r overline(t) : overline(C)$ 简记 $Gamma tack.r t_1 : C_1, dots, Gamma tack.r t_n : C_n$，以 $overline(C) "<:" overline(D)$ 简记 $C_1 "<:" D_1, dots, C_n "<:" D_n$。

#rule-figure("19-4", [Featherweight Java（定型）], [FJ], breakable: true)[
#section[项定型][$Gamma tack t : C$]
$ frac(x : C in Gamma, Gamma tack x : C) quad ("T-Var") $
$ frac(Gamma tack t_0 : C_0 quad "fields"(C_0) = overline(C) thin overline(f), Gamma tack t_0.f_i : C_i) quad ("T-Field") $
$ frac(Gamma tack t_0 : C_0 quad "mtype"(m, C_0) = overline(D) -> C quad Gamma tack overline(t) : overline(C) quad overline(C) "<:" overline(D), Gamma tack t_0.m(overline(t)) : C) quad ("T-Invk") $
$ frac("fields"(C) = overline(D) thin overline(f) quad Gamma tack overline(t) : overline(C) quad overline(C) "<:" overline(D), Gamma tack "new" C(overline(t)) : C) quad ("T-New") $
$ frac(Gamma tack t_0 : D quad D "<:" C, Gamma tack (C) thin t_0 : C) quad ("T-UCast") $
$ frac(Gamma tack t_0 : D quad C "<:" D quad C != D, Gamma tack (C) thin t_0 : C) quad ("T-DCast") $
$ frac(Gamma tack t_0 : D quad C "≮:" D quad D "≮:" C quad italic("stupid warning"), Gamma tack (C) thin t_0 : C) quad ("T-SCast") $
#section[方法定型][$M "在" C "中良构"$]
$ frac(overline(x) : overline(C)"," "this" : C tack t_0 : E_0 quad E_0 "<:" C_0 quad "CT"(C) = "class" C "extends" D thin {dots} quad "override"(m, D, overline(C) -> C_0), C_0 thin m(overline(C) thin overline(x)) thin {"return" t_0";"} "在" C "中良构") $
#section[类定型][$italic("CL") "良构"$]
$ frac(K = C(overline(D) thin overline(g), overline(C) thin overline(f)) thin {"super"(overline(g)) ; "this".overline(f) = overline(f)";"} quad "fields"(D) = overline(D) thin overline(g) quad overline(M) "在" C "中良构", "class" C "extends" D thin {overline(C) thin overline(f) ; K thin overline(M)} "良构") $
]

FJ 的一项小小技术革新，是引入了所谓 *stupid cast*。类型转换有三条规则：在*向上转换*中，源类是目标类的子类；在*向下转换*中，目标类是源类的严格子类；在 stupid cast 中，目标类与源类在子类型关系下毫无关联。Java 编译器会以非良类型为由拒绝含 stupid cast 的项，但如果要在小步语义下把类型安全表述为类型保持性定理，FJ 就必须允许 stupid cast。这是因为合理的项也可能归约到含 stupid cast 的项。例如，仍以 §19.2 所定义的类 `A` 和 `B` 为例：

#block[
`(A)`#underline[`(Object)new B()`]` ⟶ (A)new B()`
]

为标明 stupid cast 的特殊性质，我们在其定型规则（T-SCast）中加入了 `stupid warning` 这一前提；只有在不包含这条规则时，一个 FJ 定型推导才对应于合法的 Java 定型。

方法声明的定型判断形如“$M$ 在 $C$ 中良构”，读作“若方法声明 $M$ 出现在类 $C$ 中，则它是良构的”。该规则对方法体使用项的定型关系，其中的自由变量为方法的各形参（赋予各自声明的类型）以及特殊变量 `this`（赋予类型 $C$）。

类声明的定型判断形如“`CL` 良构”，读作“类声明 `CL` 是良构的”。该规则检查构造器是否对超类的字段调用了 `super`、是否初始化了本类声明的字段，并检查该类中的每个方法声明是否都良构。

项的类型可能取决于它所调用的方法的类型，而方法的类型又取决于一个项（其方法体）的类型，因此我们有必要确认这里不存在导致定义失效的循环。事实上并不存在这样的循环：由于每个方法的类型都已显式声明，这个循环便被打破了。我们可以先加载类表，在尚未检查完其中所有类之前就用它来进行类型检查，只要最终每个类都得到检查即可。

*19.4.2　习题〔★★〕*　FJ 的许多设计抉择都出于让它成为 Java 子集的考量——也就是说，每个良类型或非良类型的 FJ 程序作为 Java 程序也同样是良类型或非良类型的，且良类型程序的行为完全一致。假定放弃这一要求，即我们只想要一门*类* Java 的核心演算，你会如何改动 FJ 的设计，使其更简洁或更优雅？□

*19.4.3　习题〔推荐，★★★，↛〕*　为简化表述，FJ 略去了给对象字段赋新值的操作，但其实可以在基本不改变演算原有面貌的前提下将它加入进来。请以第 13 章对引用的处理为蓝本完成这一扩展。□

*19.4.4　习题〔★★★，↛〕*　以第 14 章对异常的处理为蓝本，为 FJ 添加类似 Java 的 `throw` 和 `try` 构造。□

*19.4.5　习题〔★★，↛〕*　与完整 Java 一样，FJ 以算法式形式表述定型关系：其中没有 subsumption 规则，而是由其他若干规则在前提中包含子类型检查。能否将这一系统改写为更偏声明式的风格，删去大部分乃至全部这类前提，代之以单条 subsumption 规则？□

*19.4.6　习题〔★★★〕*　完整 Java 既提供类，也提供*接口*——接口只规定方法的类型，而不给出实现。接口之所以有用，是因为它允许更丰富的、非树形结构的子类型关系：每个类仅有一个超类（从中继承实例变量与方法体），但除此之外还可实现任意多个接口。

Java 中接口的存在实际上迫使语言对定型关系采用算法式表述，从而赋予每个可定型项唯一的（最小）类型。原因在于条件表达式（在 Java 中写作 `t₁ ? t₂ : t₃`）与接口之间的相互作用。

+ 说明如何为 FJ 扩充 Java 风格的接口。
+ 说明只要存在接口，子类型关系就未必对 join 封闭。（回忆 §16.3，join 的存在对于条件表达式的最小定型性质起了关键作用。）
+ Java 对条件表达式采用什么定型规则？它合理吗？□

*19.4.7　习题〔★★★〕*　FJ 纳入了 Java 的 `this` 关键字，却省去了 `super`。请说明如何将其加入。□

== 19.5　性质 <tapl-19-5>

我们可以为 FJ 证明一条标准的类型保持性定理。

*19.5.1　定理〔保持性〕*　若 $Gamma tack.r t : C$ 且 $t arrow.long t'$，则存在 $C' "<:" C$ 使得 $Gamma tack.r t' : C'$。□

*证明*　留作习题〔★★★〕。□

我们还可以证明标准进展性定理的一个变体：若程序是良类型的，它唯一可能卡住的情形，就是运行到了某处无法完成一次类型转换。我们借助*求值上下文*这一机制，在卡住的情形下指明失败的类型转换。

*19.5.2　引理*　设 $t$ 是良类型项。

+ 若 $t$ 为 `new C₀(t̄).f`，则 $op("fields")(C_0) = overline(C) space overline(f)$ 且 $f in overline(f)$。
+ 若 $t$ 为 `new C₀(t̄).m(s̄)`，则 $op("mbody")(m,C_0) = (overline(x),t_0)$ 且 $abs(overline(x)) = abs(overline(s))$。□

*证明*　直接可得。□

*19.5.3　定义*　FJ 的*求值上下文*集合定义如下。

#grammar(
  ($E$, [求值上下文：], (($[thin]$, [洞]), ($E.f$, [字段访问]), ($E.m(overline(t))$, [方法调用（接收者）]),
    ($v.m(overline(v), E, overline(t))$, [方法调用（实参）]), ($"new" C(overline(v), E, overline(t))$, [对象创建（实参）]),
    ($(C) thin E$, [类型转换]))),
)

每个求值上下文都是内部某处有一个洞（写作 `[]`）的项。用 $E[t]$ 表示以 $t$ 替换 $E$ 中的洞所得的普通项。□

求值上下文刻画了“下一个待归约的子项”这一概念：也就是说，若 $t arrow.long t'$，则存在唯一的 $E, r, r'$，使得 $t = E[r]$ 且 $t' = E[r']$，并且 $r arrow.long r'$ 由计算规则 E-ProjNew、E-InvkNew 或 E-CastNew 之一推出。

*19.5.4　定理〔进展性〕*　设 $t$ 是闭的、良类型的正规形，则或者（1）$t$ 是值，或者（2）对某个求值上下文 $E$，可将 $t$ 写作 `E[(C)(new D(v̄))]`，其中 $D "<:" C$ 不成立。□

*证明*　直接对定型推导作归纳。□

进展性还可以略作加强：若 $t$ 仅含向上转换，它就不可能卡住（并且，若原程序仅含向上转换，求值也绝不会产生非向上转换的类型转换）。但在一般情况下，我们希望借助类型转换来*降低*对象的静态类型，因此就不得不接受类型转换可能在运行时失败这一事实。当然，在完整 Java 中，类型转换失败不会令整个程序停机，而是会抛出一个异常，可由外围的异常处理器捕获。

*19.5.5　习题〔★★★，↛〕*　以某个 λ 演算类型检查器为起点，为 Featherweight Java 构建一个类型检查器和解释器。□

*19.5.6　习题〔★★★★，↛〕*　最初的 FJ 论文（Igarashi、Pierce 和 Wadler，1999）还形式化了 GJ 风格的多态类型。请扩展习题 19.5.5 中的类型检查器和解释器，将这些特性纳入其中。（在尝试本题前，需先阅读第 23、25、26 和 28 章。）□

== 19.6　编码与原生对象 <tapl-19-6>

至此，我们见识了处理简单面向对象语言之语义与定型的两种截然不同的方法。在第 18 章中，我们组合了带记录、引用和子类型的简单类型 λ 演算的各项特性，以此编码对象、类与继承；而在本章中，我们则直接刻画了一门将对象和类作为原生机制的简单语言。

这两种方法各有所长。研究对象编码能够揭示封装与复用的基本机制，使我们得以将其与目标相近的其他机制加以比较；这些编码还有助于理解编译器如何将对象翻译为更低级的语言，以及对象与其他语言特性之间如何相互作用。另一方面，将对象视作原语则使我们可以直接讨论其操作语义和定型行为；这种表述方式更适合作为高级语言设计与文档编撰的工具。

当然，最理想的状态是兼得这两种视角：先给出一门包含对象、类等原生特性，并配有自身定型规则和操作语义的高级语言；再给出从这门语言到只含记录和函数的低级语言（乃至只含寄存器、指针和指令序列的更低级语言）的翻译；最后证明该翻译保持高级语言的求值与定型性质，因而是该高级语言的正确实现。围绕这一思路已有许多变体研究：League、Trifonov 和 Shao（2001）针对 FJ 本身开展了这项工作；Hofmann 和 Pierce（1995b），Bruce（1994，2002），Abadi、Cardelli 和 Viswanathan（1996）等人则针对其他面向对象核心演算完成了类似工作。

== 19.7　注记 <tapl-19-7>

本章改编自 Igarashi、Pierce 和 Wadler（1999）的 FJ 原始论文。表述上的主要差异在于，为与本书其余章节保持一致，这里采用了按值调用的操作语义，而原论文采用的则是非确定性的归约关系。

关于 Java 子集的类型安全，已有若干证明工作。在最早的一项研究中，Drossopoulou、Eisenbach 和 Khurshid（1999）运用一种后来经 Syme（1997）机械核验的技术，证明了顺序 Java 一个相当大子集的安全性。与 FJ 一样，他们采用小步操作语义，但通过彻底略去类型转换避开了“stupid cast”的微妙之处。Nipkow 和 Oheimb（1998）为一门稍大的核心语言给出了机械核验的安全性证明；他们的语言确实包含类型转换，但采用的是“大步”操作语义的表述，从而绕开了 stupid cast 问题。Flatt、Krishnamurthi 和 Felleisen（1998a，1998b）采用小步语义形式化了一门同时包含赋值和类型转换的语言，对 stupid cast 的处理方式与 FJ 相同。他们的系统比 FJ 稍大（语法、定型与操作语义规则所占篇幅约是 FJ 的三倍），其安全性证明虽然相应更长，但复杂程度相近。

在这三项研究中，Flatt、Krishnamurthi 和 Felleisen 的工作在一个重要意义上与 FJ 最为接近：他们的目标与这里一样，是选取尽可能*小*的核心演算，只涵盖与某一特定任务相关的 Java 特性——就他们而言，该任务是分析为 Java 引入 Common Lisp 风格 mixin 的扩展。相形之下，上述另外两项研究的目标则是纳入尽可能*大*的 Java 子集，因为他们主要关心的是证明 Java 本身的安全性。

关于面向对象语言基础的文献中，有许多论文对基于类的面向对象语言作了形式化——有的将类视作原语，例如 Wand（1989a），Bruce（1994），Bono、Patel、Shmatikov 和 Mitchell（1999b），以及 Bono、Patel 和 Shmatikov（1999a）；另一些则将类翻译为更低级的机制，例如 Fisher 和 Mitchell（1998），Bono 和 Fisher（1998），Abadi 和 Cardelli（1996），以及 Pierce 和 Turner（1994）。

另一条相关研究脉络考察了一类面向对象语言模型：它们以某种形式的*方法覆盖*或*委托*（Ungar 和 Smith，1987）取代类，使得单个对象可以从其他*对象*继承行为。由于涉及的概念集更小，由此得到的演算往往比基于类的语言更为简洁。其中发展最成熟、最为人熟知的是 Abadi 和 Cardelli 的*对象演算*（1996）；另一个广受欢迎的演算则由 Fisher、Honsell 和 Mitchell（1994）提出。

Castagna、Ghelli 和 Longo（1995）形式化了一种截然不同的处理对象、类与继承的方法，称为*多方法*。更多参考文献见#link(<tapl-18-1>)[第 18 章开头]的脚注。

#quote(block: true, attribution: [Igarashi、Pierce 和 Wadler（1999）])[每门大语言里面，都有一门小语言挣扎着想出来……]

#quote(block: true, attribution: [Tony Hoare，《大型程序的高效生产》（1970）])[每个大程序里面，都有一个小程序挣扎着想出来……]

#quote(block: true, attribution: [George Orwell，《上来透口气》（1939）])[我是胖，可我里头是瘦的。\
你可曾想到，每个胖子里面都有一个瘦子？]
