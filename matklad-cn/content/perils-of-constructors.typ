#import "../common.typ": *

= 构造函数的危险 <matklad-perils-of-constructors>

#note[原文：#link("https://matklad.github.io/2019/07/16/perils-of-constructors.html")[Perils of Constructors]，2019 年 7 月 16 日发布。]

关于 Rust，我最喜欢的博客文章之一是 Graydon Hoare 的《#link("https://graydon2.dreamwidth.org/218040.html")[Things Rust Shipped Without]》。对我来说，一门语言中#emph[不存在]的陷阱，通常比表达力更重要。在这篇略带哲学意味的随笔中，我想谈谈 Rust 所缺少的、而我又特别喜欢其缺少的一个特性：构造函数。

== 什么是构造函数

构造函数通常见于面向对象语言。它的任务，是在外界看到对象之前把它完全初始化。乍看之下，这似乎是个非常好的主意：

+ 在构造函数中#emph[确立不变式]。
+ 每个方法都注意#emph[维持]不变式。
+ 两者合在一起，就可以用粗粒度的不变式，而不是细粒度的内部状态，来推理对象。

构造函数在这里扮演归纳基础的角色，因为它是创建新对象的唯一途径。

可惜，这番推理有个漏洞：构造函数自身会看到处于不一致状态的对象，由此产生了许多问题。

== `this` 的值

构造函数初始化对象时，是从某个占位状态开始的。可是，怎样为任意的对象定义占位状态呢？

最简单的回答是把所有字段设为默认值：布尔值为 false，数为 0，引用类型为 null。但这要求每个类型都有默认值，并迫使语言引入臭名昭著的 null。Java 走的正是这条路：构造开始时，所有字段都是零或 null。

如果后来又想摆脱 null，这一点就很难掩盖。Kotlin 是一个很好的研究案例。Kotlin 默认使用不可空的类型，但又必须与既有的 JVM 语义共处。为了掩盖这一事实，语言设计上的种种壮举确实令人钦佩，在实践中效果也很好，但却是#strong[不可靠的]。也就是说，借助构造函数，可以绕过 Kotlin 的 null 检查。

Kotlin 的主要手段，是鼓励使用所谓的“主构造函数”，它#emph[同时]声明字段并为其赋值，早于任何用户代码的运行：

```kotlin
class Person(
  val firstName: String,
  val lastName: String
) { ... }
```

或者，如果字段不在构造函数中声明，就鼓励程序员立即初始化它：

```kotlin
class Person(val firstName: String, val lastName: String) {
    val fullName: String = "$firstName $lastName"
}
```

在初始化之前使用字段，会在静态检查时尽力禁止：

```kotlin
class Person(val firstName: String, val lastName: String) {
    val fullName: String
    init {
        println(fullName) // 错误：变量必须先初始化
        fullName = "$firstName $lastName"
    }
}
```

但只要有点创意，就能绕过这些检查。例如，调用一个方法就行：

```kotlin
class A {
    val x: Any
    init {
        observeNull()
        x = 92
    }
    fun observeNull() = println(x) // 打印 null
}

fun main() {
    A()
}
```

用 lambda（在 Kotlin 中写作 `{ args -> body }`）捕获 `this` 也行：

```kotlin
class B {
    val x: Any = { y }()
    val y: Any = x
}

fun main() {
    println(B().x) // 打印 null
}
```

这样的例子看起来很牵强（也确实牵强），但我在真实代码中的确遇到过类似的问题（软件工程的 Kolmogorov 零一律：在足够大的代码库中，每一种代码模式都几乎必然存在，除非编译器静态地拒绝它，这时它几乎必然不存在）。

Kotlin 有这样的不可靠性却能安然无恙，原因与 Java 的协变数组相同：反正运行时会作 null 检查。总而言之，我不会想要为了在编译时拒绝上述情形而把 Kotlin 的类型系统弄复杂：在既有的约束（JVM 语义）之下，运行时检查的成本效益比要比静态检查好得多。

如果语言并不是每个类型都有合理的默认值，那怎么办？例如在 C++ 中，用户定义的类型未必是引用，不能给每个字段赋上 null 就了事！于是，C++ 发明了一种特殊的语法机制来指定字段的初始值，即初始化列表：

```cpp
#include <string>
#include <utility>

class person {
  person(std::string first_name, std::string last_name)
    : first_name(std::move(first_name))
    , last_name(std::move(last_name))
  {}

  std::string first_name;
  std::string last_name;
};
```

由于它是特殊的语法，语言的其余部分与它配合得并不完美。例如，很难把任意的语句放进初始化列表，因为 C++ 不是面向表达式的语言（这本身没什么不好！）。要处理初始化列表中抛出的异常，还需要#link("https://en.cppreference.com/w/cpp/language/function-try-block")[又一个晦涩的语言特性]。

== 从构造函数中调用方法

正如 Kotlin 的例子所暗示的，如果在构造函数中调用方法，那就天下大乱了。一般说来，方法期望 `this` 对象已经完全构造好，并且是有效的（遵守不变式）。但在 Java 或 Kotlin 中，没有什么能阻止你在构造函数中调用方法，半死不活的对象就这样“逃逸”了出去。构造函数承诺确立不变式，其实却是最容易破坏不变式的地方！

如果基类调用了子类所覆盖的方法，会发生特别离奇的事：

```kotlin
abstract class Base {
    init {
        initialize()
    }
    abstract fun initialize()
}

class Derived: Base() {
    val x: Any = 92
    override fun initialize() = println(x) // 打印 null！
}
```

想想看：Derived 的代码在它的构造函数#emph[之前]就运行了！在 C++ 中做类似的事，结果更加奇妙。被调用的不是 Derived 中的函数，而是 Base 中的函数。这#emph[多少]有点道理，因为 Derived 根本还没有初始化（别忘了，我们不能干脆说所有字段都是 null）。然而，如果 Base 中的那个函数恰好是纯虚函数，就会发生未定义行为。

== 构造函数的签名

破坏不变式并不是构造函数唯一的问题。它们的签名中，名字是固定的（空的），返回类型也是固定的（类本身）。这使得构造函数的重载令人困惑。

#aside(kind: "quiz")[
快答：`std::vector<int> xs(92, 2)` 是什么？

#enum(numbering: "a.", tight: true,
[长度为 92、元素全是 2 的向量],
[`[92, 92]`],
[`[92, 2]`],
)
]

返回类型的问题，通常在构造可能失败时出现。构造函数不能返回 `Result<MyClass, io::Error>` 或 null！

人们常以此论证：禁用异常的 C++ 是不可行的，使用构造函数就不得不同时使用异常。不过我认为这个论证站不住脚：工厂函数能同时解决两个问题，因为它们可以有任意的名字，也可以返回任意的类型。我其实认为，在面向对象语言中，下面这个模式偶尔很有用：

- 只写一个#strong[私有]的构造函数，它接受所有字段作为参数，只负责赋值。也就是说，这个构造函数的作用差不多就相当于 Rust 中的记录字面量。它也可以验证不变式，但不应当对参数或字段做任何别的事。

- 为公开的 API 提供必要的公有工厂函数，取恰当的名字，并调整返回类型。

构造函数还有一个类似的问题：由于它们是一种特殊的东西，很难对它们作泛型抽象。在 C++ 中，“可默认构造”或“可复制构造”没有比“某种#emph[语法]可行”更直接的表达方式。相比之下，在 Rust 中，这些概念有相应的签名：

```rust
trait Default {
    fn default() -> Self;
}

trait Clone {
    fn clone(&self) -> Self;
}
```

== 没有构造函数的生活

在 Rust 中，创建结构体只有一种方式：给出所有字段的值。像惯用的 `new` 这样的工厂函数扮演着构造函数的角色，但关键在于，在手头有一个至少基本有效的结构体实例之前，不能调用任何方法。

这种做法给人的一个缺点是：任何代码都可以创建结构体，所以没有像构造函数那样的单一场所来保证不变式。在实践中，用私有性很容易解决：如果结构体的字段是私有的，就只能在声明它的模块之内创建。在#emph[一个]模块之内，维持“所有构造都必须经由 `new` 方法”之类的约定一点也不难。甚至可以设想一种语言扩展，允许用 `#[constructor]` 属性标记某些函数，使得记录字面量语法只能在有标记的函数中使用。不过同样，似乎没有必要增加语言机制：维持#emph[局部]的约定费不了多少力气。

我个人认为，对于一等的契约式程序设计，权衡一般说来也是如此。“非空”“为正”之类的契约，最好编码在类型中。对于复杂的不变式，在每个方法中手工写上 `assert!(self.validate())` 也没那么难。在这两种模式之间，留给语言层面或基于宏的 `#[pre]` 和 `#[post]` 条件的余地很小。

== Swift 的情形

要考察构造函数机制，Swift 是一门值得一看的语言。与 Kotlin 一样，Swift 是空安全的语言。与 Kotlin 不同的是，Swift 的 null 检查必须是可靠的，所以它用了一些有意思的手段来减轻构造函数造成的损害。

#emph[第一]，Swift 欣然采用命名参数，这对“所有构造函数同名”的问题很有帮助。特别是，两个参数类型相同的构造函数不成问题：

```swift
Celsius(fromFahrenheit: 212.0)
Celsius(fromKelvin: 273.15)
```

#emph[第二]，为了解决“构造函数调用了对象所属的、尚未存在的类的虚函数”这个问题，Swift 使用精细的两阶段初始化协议。虽然没有专门的初始化列表语法，但编译器会静态地检查构造函数的函数体恰好具有正确、安全而可靠的形式。例如，只有在类及其祖先的所有字段都赋值之后，才允许调用方法。

#emph[第三]，语言层面专门支持可失败的构造函数。构造函数可以声明为可空的，这样，调用构造函数的结果就是一个 option。构造函数还可以带有 `throws` 修饰符；它与 Swift 语义上的两阶段初始化配合起来，比与 C++ 语法上的初始化列表配合要好一些。

我所抱怨的构造函数的漏洞，Swift 全都设法堵上了。但这是有代价的：#link("https://docs.swift.org/swift-book/LanguageGuide/Initialization.html")[讲初始化的那一章]是 Swift 一书中最长的章节之一！

== 构造函数何时必不可少

不过，我至少能想到两个理由，说明构造函数不容易用 Rust 风格的记录字面量来代替。

#emph[第一]，继承或多或少迫使语言必须有构造函数。可以设想扩展记录语法，使它支持基类：

```rust
struct Base { ... }

struct Derived: Base { foo: i32 }

impl Derived {
    fn new() -> Derived {
        Derived {
            Base::new()..,
            foo: 92,
        }
    }
}
```

但在典型的单继承面向对象语言的对象布局中，这行不通！通常，对象以一个头部开始，接着是各个类的字段，从最基础的类直到最派生的类。这样，派生类对象的一个前缀就构成基类的有效对象。然而，要让这种布局可行，构造函数必须一次性为整个对象分配内存，不能先只为基类分配刚好够用的空间，然后再在后面追加派生类的字段。但如果想要一种可以直接给出基类之值的记录语法，就需要这样一块一块地分配。

#emph[第二]，与记录不同，构造函数的 ABI 对就地构造（placement）很友好。构造函数作用在 `this` 指针上，它指向新生对象应当占据的那块内存。关键在于，构造函数可以轻松地把指针传给子对象的构造函数，从而就地创建出一棵复杂的值的树。相反，在 Rust 中，构造记录在语义上涉及好几次内存复制，我们只能听凭优化器摆布。Rust 至今仍没有一份获得接受的关于就地构造的 RFC，这并非巧合！

讨论见 #link("https://www.reddit.com/r/rust/comments/ceimgw/blog_post_perils_of_constructors/")[/r/rust]。
