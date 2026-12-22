#import "../common.typ": *

= 子类型、子类化与 OOP 的麻烦 <oleg-subtyping>

#note[原文是三个相互关联的网页：#link("https://okmij.org/ftp/Computation/Subtyping/")[Subtyping, Subclassing, and Trouble with OOP]（作者最后更新于 2001 年 7 月 4 日）、#link("https://okmij.org/ftp/Computation/Subtyping/Preventing-Trouble.html")[Subclassing errors, OOP style and practically checkable rules to prevent them]（2001 年 5 月 1 日）和 #link("https://okmij.org/ftp/Computation/Subtyping/References.html")[References and Footnotes]（2005 年 5 月 5 日）。这里合为一篇，文中的［Code］［LSP］等指本篇最后的“参考文献与脚注”。]

本文详尽讨论子类型，以及子类化带来的隐蔽问题和避免这些问题的实用规则。

这个话题更形式化、更一般的阐述，见 2001 年蒙特雷研讨会（2001 年 6 月 19--21 日，加州蒙特雷）上的一篇论文和一个报告：#link("https://okmij.org/papers/Subtyping-OOP.ps.gz")[`Subtyping-OOP.ps.gz`]（35K）和 #link("https://okmij.org/papers/MTR2001-Subtyping-talk.ps.gz")[`MTR2001-Subtyping-talk.ps.gz`]（67K）。

== OOP 真的把接口与实现分开了吗？

把抽象与实现解耦，是良好设计的圣杯之一。人们声称，面向对象程序设计，特别是其中的封装，有助于这样的分离，从而有助于写出更可靠的代码。归根结底，评判一种程序设计方法论的真正标准只有生产率和质量。本文要给出一个非常简单的例子，质疑 OOP 是否真的有助于把接口与实现分开。这个例子非常为人熟悉，说明的是子类化与子类型的区别。本文把这个 Bag 与 Set 的例子再往前推进一步，得出一个相当令人不安的结果。本文从一开始就遵循良好的软件工程实践；这使得最终的失败更加不祥。

本文旨在给出一个多少算是“真实”的例子，读者可以运行它，亲眼看到结果。这个例子必然要用某种语言实现。本文使用 C++。不过看来类似的代码（以及类似的结论）可以在许多其他面向对象语言（如 Java、Python 等）中写出来。

假设我接到一项任务，要实现一个 Bag——一个可能含有重复元素（本例中是整数）的无序汇集。我选择了如下接口：

```cpp
    typedef int const * CollIterator;   // Primitive but will do
    class CBag {
     public:
      int size(void) const;         // The number of elements in the bag
      virtual void put(const int elem); // Put an element into the bag
      int count(const int elem) const;  // Count the number of occurrences
                            // of a particular element in the bag
      virtual bool del(const int elem);     // Remove an element from the bag
                        // Return false if the element
                        // didn't exist
      CollIterator begin(void) const;   // Standard enumerator interface
      CollIterator end(void) const;

      CBag(void);
      virtual CBag * clone(void) const; // Make a copy of the bag
     private:
                // implementation details elided
    };
```

CBag 包中其他有用的操作，是在不了解 CBag 内部的情况下实现的。下面的函数只使用 CBag 类的公共接口：

```cpp
// Standard "print-on" operator
ostream& operator << (ostream& os, const CBag& bag);

// Union (merge) of the two bags
// The return type is void to avoid complications with subclassing
// (which incidental to the current example)
void operator += (CBag& to, const CBag& from);

// Determine if CBag a is subbag of CBag b
bool operator <= (const CBag& a, const CBag& b);

inline bool operator >= (const CBag& a, const CBag& b)
{ return b <= a; }

// Structural equivalence of the bags
// Two bags are equal if they contain the same number of the same elements
inline bool operator == (const CBag& a, const CBag& b)
{ return a <= b && a >= b; }
```

必须强调，这个包的设计力求让需要了解 CBag 实现细节的函数尽可能少。按照良好的实践，我写了验证代码（文件 `vCBag.cc`［Code］），测试 CBag 包的所有函数和方法，并验证常见的不变式。

假设你接到任务要实现一个 Set 包。你的老板把集合定义为每个元素只出现一次的无序汇集。事实上，你的老板甚至说，集合#emph[就是]没有重复元素的 bag。你找到了我的 CBag 包，意识到只需少许改动就能用上它。把 Set 定义为带有某些约束的 Bag，使重用 CBag 代码的决定更加顺理成章。

```cpp
    class CSet : public CBag {
     public:
      bool memberof(const int elem) const { return count(elem) > 0; }

      // Overriding of CBag::put
      void put(const int elem)
      { if(!memberof(elem)) CBag::put(elem); }

      CSet * clone(void) const
      { CSet * new_set = new CSet(); *new_set += *this; return new_set; }
      CSet(void) {}
    };
```

CSet 的这个定义使得 CSet 与 CBag 可以混用，例如 `set += bag;` 或 `bag += set;`。只要记住集合就是所有成员的计数恰好都为一的 bag，这些操作就是良定义的。例如，`set += bag;` 把 bag 中的所有元素加入 set，已经存在的除外。`bag += set;` 与把一个 bag 与任何其他 bag 合并没有区别。

你也写了一套验证程序，测试所有 CSet 方法（新定义的以及从 bag 继承来的），并验证常见的预期性质，例如 `a+=a is a`。

在我的包中，我定义并实现了一个函数：

```cpp
    // A sample function. Given three bags a, b, and c, it decides
    // if a+b is a subbag of c
    bool foo(const CBag& a, const CBag& b, const CBag& c)
    {
      CBag & ab = *(a.clone()); // Clone a to avoid clobbering it
      ab += b;          // ab is now the union of a and b
      bool result = ab <= c;
      delete &ab;
      return result;
    }
```

它在回归测试中验证过。你在集合上试了这个函数，觉得满意。

后来，我重新审视自己的代码，发现 foo() 的实现效率不高。`ab` 对象的内存没有必要在堆上分配。我把这个函数改写为

```cpp
    bool foo(const CBag& a, const CBag& b, const CBag& c)
    {
      CBag ab;
      ab += a;          // Clone a to avoid clobbering it
      ab += b;          // ab is now the union of a and b
      bool result = ab <= c;
      return result;
    }
```

它的接口与原来的 foo() 完全相同。代码几乎没变。就我和 CBag 包而言，新实现的行为也是一样的。记住，我根本不知道你在重用我的包。我用新的 foo() 重新运行了回归测试：一切正常。

然而，当你用 foo() 的新实现运行你的代码时，却注意到有些东西#emph[确实]变了！你可以亲眼看到：从［Code］下载完整的代码。`make vCBag1` 和 `make vCBag2` 分别用 foo() 的第一个和第二个实现运行验证测试。两个测试都顺利完成，结果相同。`make vCSet1` 和 `make vCSet2` 测试 CSet 包。除 foo() 的测试之外，其他测试全部通过。然而函数 foo() 给出的结果明显不同。对 CSet 而言，foo() 的哪一个实现给出的结果更正确，是可以争论的。无论如何，在保持接口不变的情况下改变一个#emph[纯]函数 foo() 的内部算法，本不应该破坏你的代码。发生了什么？

这个问题之所以更加令人不安，是因为你和我都试图一切照章办事。我们写的是安全的、经过类型检查的代码。我们避免了类型转换。g++（2.95.2）编译器在 -W 和 -Wall 选项下一个警告也没有给出。通常这两个选项会让 g++ 变得非常烦人。你并没有试图覆盖 CBag 的方法来故意破坏 CBag 包。你力图保持 CBag 的不变式（按需要削弱了少数几个）。现实中的类通常有晦涩得多的代数性质。我们都为各自的 CBag 和 CSet 实现写了回归测试，而且都通过了。然而，尽管我竭尽全力把接口与实现分开，还是失败了。程序设计语言或方法论难道不该至少承担一部分责任吗？［OOP-problems］

== 子类型与子类化

CSet 的问题，是由于 CSet 的设计违反了 Liskov 替换原则（LSP）［LSP］。CSet 被声明为 CBag 的#emph[子类]。因此，C++ 编译器的类型检查器允许把 CSet 对象或 CSet 引用传给期待 CBag 对象或引用的函数。然而，众所周知［Subtyping-Subclassing］，CSet 不是 CBag 的#emph[子类型]。为便于查阅，下面几段给出这一事实的一个简单证明。

一种方法是把 Bag 和 Set 看作纯粹的#emph[值]，没有任何状态或内在的行为——就像整数一样。下一部分“子类化错误”采用的就是这种方法。另一种观点——本节使用的观点——是面向对象程序设计的观点，即对象封装了状态和行为。行为是指对象能接受消息、发送回复，并可能改变其状态。我们先分别考虑 Bag 和 Set，不考虑它们之间可能的关系。本节通篇使用另一种简洁的记法，以强调论证的一般性。

我们把 Bag 定义为接受两种消息的对象：

`(send a-Bag 'put x)` \
把元素 x 放入 Bag，以及

`(send a-Bag 'count x)` \
给出 x 在 Bag 中出现的次数（不改变 a-Bag 的状态）。

同样，Set 定义为接受两种消息的对象：

`(send a-Set 'put x)` \
把元素 x 放入 a-Set，除非它已经在里面，

`(send a-Set 'count x)` \
给出 x 在 a-Set 中出现的次数（总是 0 或 1）。

考虑一个函数

```scheme
    (define (fnb bag)
       (send bag 'put 5)
       (send bag 'put 5)
       (send bag 'count 5))
```

这个函数的行为可以概括如下：给定一个 Bag，函数往里加入两个元素，并返回 \
`(+ 2 (send orig-bag 'count 5))`

从技术上说，你也可以把 Set 对象传给 `fnb`。和 Bag 一样，Set 对象也接受消息 `put` 和 `count`。然而，把 `fnb` 应用于 Set 对象，会破坏上面所述的函数后置条件。因此，在期待 bag 的地方传入 set 对象，会改变某个程序的行为。按照 Liskov 替换原则（LSP），Set 不能替换 Bag——Set 不可能是 Bag 的#emph[子类型]。

考虑一个函数

```scheme
    (define (fns set)
       (send set 'put 5)
       (send set 'count 5))
```

这个函数的行为是：给定一个 Set，函数往里加入一个元素，并返回 1。如果把一个 bag 传给这个函数（bag 和 set 一样，也回应消息 `put` 和 `count`），函数 `fns` 可能返回大于 1 的数。这会破坏 `fns` 的契约，它许诺总是返回 1。

因此，从面向对象的观点看，Bag 和 Set 谁也不是谁的子类型。这正是问题的症结所在。Bag 和 Set 只是#emph[看上去]相似。Bag 和 Set 的接口或实现似乎在引诱人们让 Set 成为 Bag 的#emph[子类]（或者反过来）。然而这样做会违反 LSP——你就得准备好面对非常微妙的错误。上一节故意违反 LSP，以演示这些错误多么隐蔽，找到它们可能多么困难。Set 和 Bag 是非常简单的类型，比你在生产代码中打交道的类型简单得多。可惜，从 OOP 的观点看，LSP 是不可判定的。你#emph[不能]指望编译器帮你指出错误。你也不能依赖回归测试。这只能靠手工——你得自己#emph[看出]问题［OOP-problems］。

=== 子类型与不可变性

有人可能会说：“Set #emph[不是] Bag，但 ImmutableSet #emph[是] ImmutableBag。”这是不对的。不可变性本身并不能让“派生”的数据类成为子类型。作为例子，考虑前面论证的一个变体。这回我们换用 C++ 语法。这些例子用 Java、Haskell、Self 或任何其他具有原生或模拟的面向对象系统的语言重写，同样成立。

```cpp
    class BagV {
      virtual BagV put(const int) const;
      int count(const int) const;
      ... // other similar const members
    };

    class SetV {
      virtual SetV put(const int) const;
      int count(const int) const;
      ... // other similar const members
    };
```

BagV 和 SetV 类的实例是不可变的，但这两个类谁也不是谁的子类型。为了看清这一点，我们考虑一个多态函数

```cpp
    template <typename T> int f(const T& t)
    { return t.put(1).count(1); }
```

在 BagV 实例的集合上，这个函数的行为可以用一个不变式表示 \
`f(bag) == 1 + bag.count(1)`

如果我们取一个对象 `asetv = SetV().put(1)` 传给 `f()`，上面的不变式就会被破坏。因此，按照 LSP，SetV 不能替换 BagV：SetV #emph[不是] BagV。

换句话说，如果定义了

```cpp
    int fb(const BagV& bag) { return bag.put(1).count(1); }
```

就有可能把一个 SetV 实例传给它：例如，让 SetV 成为 BagV 的子类，或者用 `reinterpret_cast<const BagV&>(aSetV)`。这样做不会产生明显的错误；但它会破坏 fb() 的不变式，以不可预测的方式改变程序的行为。类似的论证可以表明 BagV 也不是 SetV 的子类型。

C++ 的对象是基于记录的。子类化是扩展记录的一种方式，可能会改变父记录中的某些槽。这些槽必须用关键字 virtual 指明为可修改的。在这种语境下，禁止变更和覆盖，就使子类化蕴涵子类型。这正是 BRules（见下一部分）背后的推理。

然而，仅仅把对象的状态声明为不可变的，并不足以保证派生导致子类型：对象可以在不改变父对象的情况下覆盖父对象的行为。当对象实现为函数式闭包，当借助某种反射设施来定位接收消息的处理器，或者在基于原型的面向对象系统中，这都很容易做到。顺带一提，如果我们确实允许派生对象改变其基对象，就隐含地允许了行为覆盖。例如，对象 `A` 可以通过把消息转发给存放在 `A` 的槽中的对象 `B` 来响应消息 `M`。如果从 `A` 派生的对象 `C` 改变了那个槽，它就覆盖了 `A` 对 `M` 的行为。

例如，#link("http://okmij.org/ftp/Scheme/index.html#pure-oo") 实现了一个纯函数式的面向对象系统。它支持具有标识、状态和行为的对象，支持继承和多态。这个系统中的#emph[一切]都是不可变的。然而，仍然可以定义类似 BagV 的东西，并通过覆盖 `put` 消息处理器从它派生出 SetV。这样做是不好的，会招来麻烦，因为如前所示，它违反了 LSP。但它是可能的。这个例子表明，不可变性本身并不能把对象派生变成子类型。

本部分汇编并扩充了 2000 年 6 月 18 日和 7 月 14 日发在 comp.object、comp.lang.functional、comp.lang.c++.moderated 新闻组上的两篇文章。讨论串：#link("http://www.deja.com/viewthread.xp?AN=644379349.1&search=thread&recnum=%3c8katsh$fmf$1@nnrp1.deja.com%3e%231/5&group=comp.object&frpage=viewthread.xp")[deja.com 上的讨论串]

=== 致谢

Andy Gaynor 提出了正确的问题。本文不过是一个回答。

=== 文章的投稿信头

```
    From: oleg
    Message-ID: <8ijfn7$f6q$1@nnrp1.deja.com>
    Subject: Does OOP really separate interface from implementation?
    Date: Sun, 18 Jun 2000 21:42:00 GMT
    Newsgroups: comp.object, comp.lang.c++.moderated
    X-Article-Creation-Date: Sun Jun 18 21:42:00 2000 GMT

    From: oleg
    Subject: Re: Subclassing errors, OOP style and mechanical rules to prevent them
    Date: 14 Jul 2000 00:00:00 GMT
    Message-ID: <8ko1a8$1u0$1@nnrp1.deja.com>
    References: <8katsh$fmf$1@nnrp1.deja.com> <8keh1t$1hs$1@nnrp1.deja.com>
    X-Article-Creation-Date: Fri Jul 14 21:39:23 2000 GMT
    Newsgroups: comp.object,comp.lang.functional
```

== 子类化错误、OOP 风格以及防止它们的实际可检查的规则

前面的文章“OOP 真的把接口与实现分开了吗？”举例说明，盲目遵循 OOP 原则可能导致相当微妙的错误：实现中的一个“透明的”改变，突然破坏了按公共接口编写的客户代码。那篇文章用的是熟悉的 Bag 与 Set 的例子。常见的批评是，那个例子违反了 Liskov 替换原则（LSP），而 Set 不是 Bag 的子类型。

本文将演示：#emph[集合真的是一种 bag]；集合#emph[可以]替换 bag，集合总可以当作 bag 来操纵，集合保持 bag 的#emph[每一个]不变式——而它仍然是集合。而且 C++ 可以是纯函数式语言。我们将证明上述所有断言同时成立。

本文还将表明，只要遵守#emph[实际可检查的]规则，就能保证那些微妙的子类化错误在原则上不会发生。这些规则并不削弱语言的能力。Liskov 替换原则（LSP）不可能是实际可检查的，因为它一般是不可判定的［LSP］。

为了说明所提出的规则如何杜绝前面演示的子类化问题，本文沿用前一篇文章的格式。我们旨在给出一个多少算是“真实”的例子，读者可以运行它，亲眼看到结果。这个例子必然要用某种语言编写。为了便于比较，本文仍然使用 C++。不过看来类似的代码（以及类似的结论）可以在许多其他面向对象语言（如 Java、Python 等）中写出来。为了比较风格，有一个例子是用 Haskell 写的。完整代码存档［Code］中的 Makefile 说明了如何构建项目、运行验证测试和例子。

=== BRules

假设我接到一项任务，要实现一个 Bag——一个可能含有重复元素（本例中是整数）的无序汇集。这回我的老板定下了一些规则，我们称之为 #emph[BRules]：

- 不用虚方法，不用虚继承
- 任何公共数据结构（即在 `.h` 文件中声明的任何类）中都没有可见的成员或方法
- 不对公共数据结构作变更
  - 严格形式：不作任何赋值或变更
  - 不那么严格的形式：任何函数都不得直接或间接地改变它作为参数接收到的任何数据

这些规则打破了 OOP 的主要信条：例如，值不再有独立于其标识的状态。禁止虚方法和禁止修改公共对象是很严厉的。看起来 C++ 剩不下多少了。出人意料的是，我仍然能完成任务，而不损失表达能力——甚至可能有所增益。这个练习还将说明，C++ 确实有一个纯函数式的子集［CPP-multiparadigm］［FCPP］，而且你#emph[可以]不用赋值来写 C++ 程序。

=== FBag 的接口与实现

```cpp
    class FBag {
     public:
      FBag(void);
      FBag(const FBag& another);        // Copy-constructor
      ~FBag(void);

     private:
      class Cell;               // Opaque type
      const Cell * const head;
      FBag(const Cell * const cell);        // Private constructor
                // Declaration of three friends elided
    };
```

确实，没有虚函数，没有方法，也没有公共成员。

```cpp
    int size(const FBag& bag);      // The number of elements in the bag
    int count(const FBag&, const int elem); // Count the number of occurrences

    // Put an element into the bag
    FBag put(const FBag& bag, const int elem);

    // Remove an element from the bag. No error if the element didn't exist
    FBag del(const FBag& bag, const int elem);

    // If a bag is empty, return the seed
    // Otherwise, return
    // functor(bag.e1,functor(bag.e2, ... functor(bag.en,seed)))
    template<typename Functor, typename Seed>
    Seed fold(const FBag& bag, const Functor& functor, const Seed seed);

    // Standard "print-on" operator
    ostream& operator << (ostream& os, const FBag& bag);

    // Union (merge) of the two bags
    FBag operator + (const FBag& bag1, const FBag& bag2);

    // Structural equivalence of the bags
    // Two bags are equal if they contain the same number of the same elements
    inline bool operator == (const FBag& a, const FBag& b)
    { return a <= b && a >= b; }

    // Verify bag's invariants
    void verify(const FBag& bag);
```

必须强调，操作 FBag 的函数不是 FBag 的方法；特别地，它们不是 FBag 类的一部分，不会被继承，也不能被覆盖。实现也是以函数式风格编写的。FBag 的元素存放在一个由单元组成的链表中，单元从一个预先定义的池中分配。这个池用 C++ 实现了#emph[标记—清扫垃圾回收]。

放弃赋值并不会降低表达能力，FBag 实现代码中的下面几个片段就说明了这一点。

```cpp
    // Union (merge) of the two bags
    struct union_f {
      FBag operator() (const int elem, const FBag seed) const {
        return put(seed,elem);
      }
    };
    FBag operator + (const FBag& bag1, const FBag& bag2)
    {
      return fold(bag1,union_f(),bag2);
    }

    // Standard "print-on" operator
    struct print_f {
      ostream& os;
      const bool is_first;
      print_f(ostream& _os, const bool _is_first)
        : os(_os), is_first(_is_first) {}
      print_f operator() (const int elem, const print_f seed) const
      { return print_f(seed.os << (seed.is_first ? "{" : ", ") << elem, false); }
    };
    ostream& operator << (ostream& os, const FBag& bag)
    {
      print_f seed(os,true);
      print_f result = fold(bag,seed,seed);
      return result.os << (result.is_first ? "{}" : "}");
    }
```

后一个例子中的输出流是一个线性的、只读一次的值。在 C++ 中进行单子式程序设计是可能的，而且很容易。

按照良好的实践，我写了验证代码（文件 `vFBag.cc`［Code］），测试 FBag 包的所有函数和方法，并验证常见的不变式。

=== FSet 的实现。FSet 是 FBag 的子类型的证明

假设你接到任务要实现一个 Set 包。你的老板把集合定义为每个元素只出现一次的无序汇集。事实上，你的老板甚至说，集合就是没有重复元素的 bag。你找到了我的 FBag 包，意识到只需少许改动就能用上它。把 Set 定义为（带有某些约束的）Bag，使重用 FBag 代码的决定更加顺理成章。

```cpp
    class FSet : public FBag {
     public:
      FSet(void) {}
      FSet(const FBag& bag) : FBag(remove_duplicates(bag)) {}
    };

    bool memberof(const FSet& set, const int elem)
    { return count(set,elem) > 0; }
```

出人意料的是，这就是 FSet 的#emph[全部]实现。集合完全就是 bag。由于 FSet 的构造函数最终调用 FBag 的构造函数，而且不改变后者的结果，FSet 构造函数的每个后置条件都蕴涵 FBag 构造函数的一个后置条件。由于 FBag 和 FSet 的值是不可变的，它们诞生时成立的后置条件在它们的整个生命期中都保持成立。由于所有 FSet 值都是由 FBag 构造函数创建的，所有 FBag 操作都自动适用于 FSet 值。这就完成了 FSet 是 FBag 的子类型的证明。

`FBag.cc` 包［Code］中有一个函数 `verify(const FBag&)`，检查它的参数确实是一个 bag。这个函数测试 FBag 的不变式，例如：

```cpp
    const FBag bagnew = put(put(bag,5),5);
    assert( count(bagnew,5) == 2 + count(bag,5) &&
            size(bagnew) == 2 + size(bag) );
    assert( count(del(bagnew,5),5) == 1 + count(bag,5) );
```

你的验证代码把一个非空集合传给这个函数，以验证这个集合确实是一个 bag。你可以运行验证代码 `vFSet.cc`［Code］，亲眼看到测试通过。另一方面，FSet 的行为确实像集合：

```cpp
    const FSet a112 = put(put(put(FSet(),1),1),2);
    assert( count(a112,1) == 1 );

    const FSet donce = FSet() + a112;
    const FSet dtwice = donce + a112;
    assert( dtwice == a112 );
```

其中 `a112` 是一个非空集合。你写的验证代码 `vFSet.cc` 含有许多类似上面的测试。代码表明，FSet #emph[能够]通过 FBag 的全部测试以及它自己的测试。FSet 的实现使得可以求集合与 bag 的并；结果总是一个 bag，如果需要，可以把它变成集合。也有相应的测试用例。

为了说明 FSet 如何能同时是 FBag，我们更详细地考虑一个例子：

```cpp
         // An illustration that an FSet is an FBag
    int cntb(const FBag v) {
      FBag b1 = put(v, 5);
      FBag b2 = put(b1, 5);
      FBag b3 = del(b2, 5);
      return count(b3, 5); }
    const int cb1 = cntb(FBag()); // cb1 has the value of 1
    const int cb2 = cntb(FSet()); // cb2 has the value of 1

         // An illustration that an FSet does act as a set
    int cnts(const FSet v) {
      FSet s1 = put(v, 5);
      FSet s2 = put(s1, 5);
      FSet s3 = del(s2, 5);
      return count(s3, 5); }
    const int cs = cnts(FSet()); // cs has the value of 0
```

这个例子是 `Subclassing/No-problem/vFSet.cc`［Code］中的测试用例之一。你可以运行它，亲自检查结果。不过它令人困惑：既然没有专门为 FSet 写的 `del()` 函数，`cs` 的值怎么会与 `cb1` 的不同呢？

语句 \
`FSet s2 = put(s1, 5);` \
最能说明问题。右边是一个表达式：往一个已经含有元素 5 的 FBag/FSet 中放入元素 5。这个表达式的结果是一个 #emph[FBag] `{5,5}`，含有元素 5 的两个实例。然后这条语句从这个 bag 构造出 FSet `s2`。这时调用了一个 FSet 构造函数：

```cpp
    class FSet : public FBag {
     public:
      FSet(void) {}
      FSet(const FBag& bag) : FBag(remove_duplicates(bag)) {}
    };
```

这个构造函数接受 bag `{5,5}`，从中去掉重复的元素 5，并“祝圣”所得的 FBag，使它同时也是一个 FSet。于是 `s2` 既是 FBag 又是 FSet，含有元素 5 的一个实例。事实上，`s1` 和 `s2` 是相同的。FSet 构造函数保证它构造的 FBag 不含重复元素。由于对象是不可变的，这个不变式永远成立。

=== 讨论

也许令人惊讶，但“集合是没有重复元素的 bag”和“集合的行为总是像 bag”这两个断言并不矛盾，下面两栏的例子说明了这一点：

#table(
  columns: 2,
  [令 `( value ... )` 为值的无序汇集：一个 Bag。考虑下面的值：

  - `ValA: 42`
  - `ValB: ( 42 )`
  - `ValC: ( 43 )`
  - `ValD: ( 42 43 )`
  - `ValE: ( 42 43 42 )`

  ValA 不是汇集；ValB、ValC、ValD 和 ValE 是 bag。ValB、ValC 和 ValD 也是 Set：没有重复元素的无序汇集。ValE 不是 Set。每个 Set 都是 Bag，但并非每个 Bag 都是 Set。],
  [令 _uf-integer_ 表示素因子互不相同的自然数。考虑下面的值：

  - `ValA: 5/4`
  - `ValB: 42`
  - `ValC: 43`
  - `ValD: 1806`
  - `ValE: 75852`

  ValA 不是整数；ValB、ValC、ValD 和 ValE 是整数。ValB、ValC 和 ValD 也是 uf-integer。ValE 不是 uf-integer，因为它是乘积 2\*2\*3\*3\*7\*7\*43，因子 2、3 和 7 出现了不止一次。每个 uf-integer 都是整数，但并非每个整数都是 uf-integer。],
  [我们引入操作 `merge`（中缀 `+`）和 `subtract`（中缀 `-`）。两个操作都接受两个 Bag，返回一个 Bag。其中一个或两个运算数也可以是 Set。结果是一个 Bag，可能是也可能不是 Set。例如，

  `ValB + ValC => ValD` \
  两个运算数和结果也都是 Set

  `ValB + ValD => ValE` \
  参数 Bag 也是 Set，但结果 Bag 不是 Set

  `ValE + ValE => ( 42 43 42 42 43 42 )` \
  这里的 Bag 都不是 Set

  `ValD - ValC => ValB` \
  参数 Bag 也是 Set，结果也是。

  `ValE - ValC => ( 42 42 )` \
  其中一个参数是 Set，结果 Bag 不是 Set。

  `ValE - ValE => ()` \
  参数 Bag 不是 Set，但结果 Bag 是。],
  [我们引入操作 `multiply`（中缀 `*`）和 `reduce`（中缀 `%`）：`a % b = a/gcd(a,b)`。两个操作都接受两个整数，返回一个整数。其中一个或两个运算数也可以是 uf-integer。结果是一个整数，可能是也可能不是 uf-integer。例如，

  `ValB * ValC => ValD` \
  两个运算数和结果也都是 uf-integer

  `ValB * ValD => ValE` \
  参数整数也是 uf-integer，但结果整数不是 uf-integer

  `ValE * ValE => 5753525904` \
  这里的整数都不是 uf-integer

  `ValD % ValC => ValB` \
  参数整数也是 uf-integer，结果也是。

  `ValE % ValC => 1764` \
  其中一个参数是 uf-integer，结果整数不是 uf-integer。

  `ValE % ValE => 1` \
  参数整数不是 uf-integer，但结果整数是。],
  [Bag 在操作 `merge` 下是封闭的，但 Bag 的子集——Set——在 `merge` 下#emph[不是]封闭的。另一方面，Bag 和 Set 在 `subtract` 下都是封闭的。

  我们可能希望有一个类似 merge 的操作，作用于 Set 时总是产生 Set。我们可以引入一个新操作：merge-if-not-there。可以专门为 Set 定义它。或者，也可以在 Bag 上定义这个操作；由于每个 Set 都是 Bag，凭借包含多态，它也适用于 Set。Set 在 merge-if-not-there 下#emph[是]封闭的。

  另一方面，要使 Set 在 `merge` 下封闭，我们可以把两个 Set 合并的结果投影——强制——回 Set，即 Bag 的子集。FBag/FSet 包采用的就是这种做法。如果我们 `merge` 两个 FSet，并希望得到一个 FSet 作为结果，就必须明确地说出来，即应用一个投影（强制）算子：`FSet::FSet(const FBag& bag)`。这个算子创建一个没有重复元素的新 FBag。这一事实使这个新 FBag 成为 FSet。于是 \
  `FSet(ValB + ValD) => ValD`，一个 FSet。],
  [整数在操作 `multiply` 下是封闭的，但整数的子集——uf-integer——在 `multiply` 下#emph[不是]封闭的。另一方面，整数和 uf-integer 在 `reduce` 下都是封闭的。

  我们可能希望有一个类似 multiply 的操作，作用于 uf-integer 时总是产生 uf-integer。我们可以引入一个新操作：lcm，即最小公倍数。这个操作在整数上是良定义的；由于每个 uf-integer 都是整数，凭借包含多态，它也适用于 uf-integer。uf-integer 在 lcm 操作下#emph[是]封闭的。

  另一方面，要使 uf-integer 在 `multiply` 下封闭，我们可以把两个 uf-integer 的乘积投影——强制——回 uf-integer，即整数的子集。如果我们 `multiply` 两个 uf-integer，并希望得到一个 uf-integer 作为结果，就必须明确地说出来，即应用一个投影（强制）算子：`remove-duplicate-factors`。这个算子创建一个没有重复因子的新整数。这一事实使所得的整数成为一个 uf-integer。于是 \
  `uf-integer(ValB * ValD) => ValD`，一个 uf-integer],
)

必须强调，上表的两栏不只是相似：它们是#emph[同构的]。确实，右栏是从左栏经过下面的词语代换得到的：

- Bag -\> integer
- Set -\> uf-integer
- merge -\> multiply
- subtract -\> reduce

这种代换#emph[保持意义]：是一个同构。右栏听起来更“自然”——左栏也应当如此，因为整数和 uf-integer 分别是 FBag 和 FSet 的表示。

下面这一点可能显得麻烦： \
`count(put(put(FSet(),1),1),1)` \
得 2，而 \
`count(FSet(put(put(FSet(),1),1)),1)` \
得 1。然而，这个例子与下面的情形并无多大不同： \
`cout << (1 + 0.5) << endl;` \
会打印 1.5，而 \
`cout << int(1+0.5) << endl;` \
会打印 1。同理，表达式 \
`(int)(1/3.0 + 2/3.0 + 4/3.0)` \
`(int)(1/3.0) + (int)(2/3.0) + (int)(4/3.0)` \
会给出不同的结果，尽管两者都是整数。引入显式声明了类型的中间变量，常常有助于消除表达式的歧义、澄清其含义。一般说来，用 FBag 和 FSet 写表达式，与用整数和实数写算术表达式没有多大不同。必须留意每个运算的类型。

从外延的观点看［CARD-1985］，类型表示一个值的集合。按 FSet 的定义，它是一种特殊的 FBag。因此，所有 FSet 的集合是所有 FBag 的集合的子集：FSet 是 FBag 的#emph[子类型]。FBag 或 FSet 都没有任何“内嵌”的行为——正如整数没有内嵌的行为一样。数的行为由运算定义，即从数到数的映射。任何声称接受类型 T 所标识的值的集合中每个成员的函数，也都接受 T 的任何子集中的值。

一个值常常可以参与几组运算：一个值可以同时具有几种类型。例如，汇集 `( 42 )` 既是 Bag 又是 Set。这一事实不应令人惊讶。在 C++ 中，通常由数码 `0` 表示的值，可以被认为具有字符类型、整数类型、浮点类型、复数类型，或者任何已声明或尚待声明的指针类型。

正是这种行为的缺失，把 FBag 和 FSet 与前一部分讨论的 CBag 和 CSet 区分开来。FSet 确实是 FBag 的子类型，而 CSet 不是 CBag 的子类型，因为 CSet 的行为不同。顺带一提，对于不携带自身行为的值，LSP 是平凡地满足的。FBag 和 FSet 接近于所谓的谓词类。由于 FSet 的实例是不可变的，谓词只需在构造值的时候检查一次。

本节讨论的是子类型，而不是子类化或继承。子类型是一个一般得多的概念：它适用于没有类的语言（如 Matlab），也适用于没有继承关系的类型（如 char 和 int，它们都是原始类型）。

=== 用 BRules 进行多态程序设计

上面的 FSet/FBag 例子展示的是 BRules 用于子类型的情形，这种子类型通过限制基类型而形成。原来，BRules 用于存在（抽象）类型同样有效。

#table(
  columns: 2,
  [#link("https://okmij.org/ftp/Computation/Subtyping/Shapes/Shapes-oop.cc")[`Shapes-oop.cc`]], [多态值汇集的一个常规 OOP 实现，这些值被看作一个抽象数据类型的实例],
  [#link("https://okmij.org/ftp/Computation/Subtyping/Shapes/Shapes-no-oop.cc")[`Shapes-no-oop.cc`]], [一个非传统的实现，遵循 BRules。没有虚函数，没有赋值，没有覆盖。],
  [#link("https://okmij.org/ftp/Computation/Subtyping/Shapes/Shapes-h.hs")[`Shapes-h.hs`]], [与上面类似的代码，但用 Haskell 实现。BRules 在 Haskell 中是隐含的，因而自然成立。],
)

代码存档［Code］含有第三个目录 `Shapes`，其中有三个源代码文件。这些文件演示了处理多态值汇集的各种方式。汇集中装的是 Rectangle 和 Ellipse。它们是实现了共同的抽象基类 Shape 的具体类的实例。Shape 是一个存在类型，知道如何绘制、移动和缩放自己。文件 `Shapes-oop.cc` 给出了常规的、类似 OOP 的实现，带有虚函数之类的东西。文件 `Shapes-no-oop.cc` 是另一个实现，也用 C++。后者遵循 BRules，没有赋值，也没有虚函数。任何具体的 Shape 值都由 Shape 构造函数创建，此后不再改变。`Shapes-no-oop.cc` 以接口与实现的#emph[完全]分离实现了多态程序设计：如果某个具体 Shape 的实现改变了，构造和使用 Shape 的代码甚至不必重新编译！这个文件定义了 Shape 的两个具体实例：Square 和 Rectangle。没有变更和虚函数，保证了 Square 或 Rectangle 构造函数的任何后置条件都蕴涵 Shape 的后置条件。#emph[两种]形状都可以传给函数 \
`set_dim(const Shape& shape, const float width, const float height);` \
取决于新的尺寸，正方形可以#emph[变成]长方形，长方形也可以变成正方形。你可以编译并运行 `Shapes-no-oop.cc`，亲眼看到这一点。

把 `Shapes-no-oop.cc` 与 `Shapes-h.hs` 比较一下是很有教益的，后者在纯函数式的强类型语言 Haskell 中实现了同一个问题。Shapes 目录中的三个代码文件以同样的方式解决同一个问题。两个 C++ 代码文件——`Shapes-oop.cc` 和 `Shapes-no-oop.cc`——看上去相当不同。另一方面，纯函数式的 `Shapes-no-oop.cc` 与 Haskell 代码 `Shapes-h.hs` 却出奇地相似——有些地方相似得吓人。

这个练习表明，即使涉及抽象数据类型，BRules 也不会限制语言的能力。

=== 结论

人们知道（虽然知道的人不太多），照着 OOP 的条文和实践去做，可能导致隐蔽的错误［OOP-problems］。前一部分表明，即使在简单的情形中，这些错误也可能多么微妙。理论上，有一些规则——LSP——可以防止这些错误。可惜，这些规则一般是不可判定的，实际上无法强制执行［LSP］。

相反，本文引入的 BRules 可以在编译时#emph[静态地检查]。这些规则禁止某些语法结构（例如某些上下文中的赋值，以及非私有的方法）和关键字（例如 virtual）。写一个类似 lint 的程序来扫描源代码文件、报告它们是否符合这些规则，是相当直截了当的。当 BRules 生效时，像前一部分所展示的那种微妙的子类化错误就不可能发生。更确切地说，#strong[有了 BRules，子类化就蕴涵子类型]。按定义，子类化是通过扩展、限制或以其他方式特化其他父值来创建（派生）值的一种方式。派生值的构造函数必须调用父值的构造函数来产生父值。前者常常有机会在父构造函数的结果被转换或并入派生值之前改变它。如果拿走这个机会，派生值构造函数的后置条件就蕴涵父值的后置条件。禁止任何进一步的变更，就保证了派生值在任何时候都可以在行为上替换父值。

正如本文的例子所表明的，遵循 BRules 并不削弱语言的能力。我们仍然可以从多态中获益，仍然可以开发有实际意义的代码。然而，BRules 模糊了标识与状态之间的区别，而这正是对象的特征。BRules 与 OOP 的实践，乃至 OOP 的思维方式本身，是相抵触的。这就引出了一个问题：OOP 真的有利于软件开发吗？

有人可能会说，OOP——像一切强大的技术一样——需要格外小心：刀子是锋利的。同样，`goto` 很有表达力，汇编级或微码级的程序设计非常高效。它们都可能导致非常难以发现、静态上不可能发现的错误。另一方面，比如说用 Scheme 编程，你就永远不必处理“非法操作码”异常。这种错误根本不可能发生。而且，“虽然 OO 文献中关于 OOSD［面向对象软件开发］的好处的意见比比皆是，却几乎没有其优越性的实证证据”［OOP-Perceptions］。

=== 文章的投稿信头

```
    From: oleg
    Message-ID: <8katsh$fmf$1@nnrp1.deja.com> <8kau0t$fn3$1@nnrp1.deja.com>
    Subject: Subclassing errors, OOP style and mechanical rules to prevent them
    Date: Sun, 09 Jul 2000 22:21:18 GMT
    Newsgroups: comp.object,comp.lang.functional,comp.lang.c++.moderated
    X-Article-Creation-Date: Sun Jul 09 22:21:18 2000 GMT
```

== 参考文献与脚注

=== Liskov 替换原则（LSP）

#quote(block: true)[If for each object o1 of type S there is another object o2 of type T such that for all programs P defined in terms of T, the behavior of P is unchanged when o1 is substituted for o2, then S is a subtype of T.]

（如果对类型 S 的每个对象 o1，都有类型 T 的另一个对象 o2，使得对所有以 T 定义的程序 P，用 o1 替换 o2 时 P 的行为不变，那么 S 就是 T 的子类型。）

Barbara Liskov, "Data Abstraction and Hierarchy," SIGPLAN Notices, 23,5 (May 1988)

另见

- B. Liskov and J. M. Wing. "A Behavioral Notion of Subtyping," ACM Trans. Programming Languages and Systems, 16(6):1811-1841, November 1994.
- #link("http://ootips.org/lsp.html")
- #link("http://www.parashift.com/c++-faq-lite/proper-inheritance.html#%5B21.9%5D")

如果类型 T 表示一组携带自身行为的值，而类型 S 的值可以覆盖 T 的值的某些行为，那么 LSP 是#emph[不可判定的]。确实，机械地应用 LSP，至少必须能验证：只要 T 中相应的方法终止，S 中所有被覆盖的方法都终止。这一般是不可能的。\
另一方面，如果 T 表示一组（结构化的）数据值，而 S 是这些值的一个子集——例如按范围、奇偶等加以限制——那么 LSP 是平凡地满足的。

=== 子类型与子类化

W.R. Cook, W.L.Hill, P.S. Canning, "Inheritance Is Not Subtyping," In: Carl A. Gunter and John C. Mitchell. Theoretical Aspects of Object- Oriented Programming. MIT Press. ISBN 0-262-07155-X.

旁注：“Inheritance: Structural or Behavioral Conformity?”见：“Executable Object Modeling with Statecharts,” David Harel and Eran Gery, IEEE Computer, Vol. 30, No. 7, July 1997, pp. 31-42.

=== 关于类型的理解……

Luca Cardelli, P. Wegner, "On Understanding Types, Data Abstraction, and Polymorphism," ACM Comp. Surveys, 17(4):471-522, Dec. 1985

另见 \
Date, C., Darwen, H, Foundations for Object/Relational Databases, Addison-Wesley, 1998.

=== C++ 不只是面向对象语言

#quote(block: true)[
不过，归根结底，这些技术［模板和重载］让你能写出高效、类型安全而又通用的代码。熟悉函数式语言的人会注意到，这些技术与那些语言所开创的技术相似。\
……

然而，并非每个概念都能自然而有益地放进一个层次结构中，概念之间的关系也并非都是层次性的，并非每个问题最好都以对象为主要着眼点来处理。例如，有些问题实际上主要是算法性的。因此，一种通用程序设计语言应当支持多种思维方式和多种程序设计风格。这种多样性源于待解决问题的多样性，以及解决问题的多种方式。C++ 支持多种程序设计风格，因此更恰当的称呼是#emph[多范型]语言，而不是面向对象语言（假如你需要一个花哨的标签的话）。

满足“好”的大部分标准（易于理解、灵活、高效）的设计，例子有递归下降分析器，那是传统的过程式代码。另一个例子是 STL，它是一个容器和算法的泛型库，关键地依赖于传统的过程式代码和参数多态两者。

我觉得只支持一种程序设计范型的语言是束手束脚的。它们换来的简单性（不论是真实的还是想象的），是以把程序员塞进思想的紧身衣、或者把复杂性从语言推到应用中为代价的。这对专用语言是合适的，但对通用语言则不然。
]

Bjarne Stroustrup, "The Real Stroustrup Interview", IEEE Computer, vol. 31, No. 6, June 1998, pp. 110-114.

=== OOP 的问题

#quote(block: true)[面向对象语言的另一个问题是它们对继承的强调。实现继承，即一个类借用为另一个类写的代码，是个坏主意，它使软件更难管理和重用。它把类的实现绑在一起，使得哪一个类离开了另一个都无法理解。不了解继承来的方法在超类中如何实现，就无法理解子类；不了解超类的方法在子类中如何被继承，就无法理解超类。在一个复杂的类层次结构中，不理解层次结构中所有其他的类，就无法理解任何单个的类。更糟的是，一个类无法从它的层次结构中分离出来以供重用。多重继承使这些问题更加严重。实现继承造成的纠缠和脆弱，与过度使用 goto 语句时所看到的如出一辙。]

John K. Ousterhout, "Scripting: Higher-Level Programming for the 21st Century", IEEE Computer, March 1998, pp. 23-30.

#quote(block: true)[
继承意味着，为了理解一个对象的行为，我得先理解它所有祖先的行为。

继承意味着，人们永远拿不准调用超类中定义的方法是否合适，生怕它与对象的预期用途不能正确地交互。继承意味着，如果我想改变一个对象的超类，我多半做不到，因为会有一大堆其他模块已经依赖于它的祖先所特有的方法。继承意味着，我的程序可能会在某个意想不到的时刻抛出类型错误异常。

而最重要的是（在我看来），继承使程序几乎无法阅读。下面这个 Java 类是干什么的？

```java
            class MyClass extends AnotherClass
            {
              public boolean aMethod()
              { return true; }
        }
```

答案是：不看它所有的超类就无法知道。它可能在覆盖 `AnotherClass` 中的 `aMethod`，而这可能会微妙地改变 `AnotherClass` 所实现的某个算法的进程。又或者，某个其他对象可能动态地检查 `aMethod` 是否存在，如果存在就检查它的值。但是，如果没有出色的文档（不大可能！）或者没法看到全部源代码，这段代码就是完全不透明的。代码的功能是#emph[通过隐含而不是通过动作]完成的［着重号为引者所加］。而根据我的经验，很多面向对象代码看起来都和上面差不多。写一些代码，祈祷它会被调用……
]

Roger Peppe \<rog-at-vitanuova.com\>。最初发表于 IT 论坛 #link("http://forums.itworld.com/webx?14@107.Kd6FaRC0fdK%5E0@.ee6e446/10!skip=")[Plan 9/Inferno Programming]。经许可引用。

前面两段引文所说的观点，从一位坚定的 C/C++ 程序员那里得到了出人意料的印证。Dr.Dobb's Journal 2000 年 12 月号的常设专栏“C Programming”（Quincy 2000: Customizing the Print Dialogs, pp. 129-139）中，特约编辑 Al Stevens 描述了在一个面向对象（MFC）程序中做一个简单改动所经历的磨难。整篇文章非常值得一读。它的结论给出了一个相当出人意料的建议：

#quote(block: true)[在装上按钮、集成对话框、修复幽灵复选框的陷阱的过程中，我在本该是一件简单工作——往对话框里加一个复选框——的事情上走了很多弯路……所有那些在书名和封底上许诺要揭示所谓 Win32 MFC 程序设计秘诀的书，揭示的真正秘诀少之又少。它们做的大多是讲解如何写出待在 Win32 API 和 MFC 的设计者认为你能接受的边界之内的程序。我通常发现，那些边界只适用于最平凡的应用，而书里拿来当例子的也正是这种应用。但当你想突破极限、打破常规、逃出那些边界时，就别管那些书了。你最好的办法是跟踪 MFC 的源代码，看看它在干什么。]

为了往标准的 MFC `PrintDialog` 中加一个简单的复选框，Al Stevens 确实不得不检查——确切地说是逆向工程——处理 PrintDialog 实例化和运作的一大部分 MFC 代码。

另见

Luca Cardelli, "Bad Engineering Properties of Object-Oriented Languages" \
#link("http://www.acm.org/pubs/citations/journals/surveys/1996-28-4es/a150-cardelli")

Stephen C. Johnson, "Objecting to Objects," \
Invited Talk, Winter 1994 USENIX Conference, January 17 - 21, 1994, San Francisco, CA \
#link("http://www.usenix.org/publications/library/proceedings/sf94/full_papers/johnson.html")

Shajan Miah, "Critique of the Object Oriented Paradigm: Beyond Object-Orientation," 14th May, 1997 \
#link("http://members.aol.com/shaz7862/critique.htm")

下面这篇文章和再下一篇对 OOP 的主张做了实验检验。OO 的支持者认为 OO 范型有助于写出好的软件。开发一个通过质量控制的应用所需的总时间、缺陷的数量和比率、修复缺陷所需的时间——都是可以测量的量。因此，应当可以通过实验把 OOP 与其他方法论加以比较。\
诚然，不存在“平均程序员”这样的人。同理，也不存在“平均病人”。每个人对药物的反应都是独特的。尽管如此，还是有标准的技术——临床试验和统计方法——可以有把握地确定某种药物对治疗某种疾病是否有效。类似的检验技术也可以应用于软件工程。\
这两篇文章报告的就是这样的检验。它们发现，与其他方法论相比，OOP 非但无助于、反而有损于程序员的生产率。这是一个#emph[实验结果]。

Hatton, L., "Does OO sync with how we think?" \
IEEE Software , Volume: 15 Issue: 3 , May-June 1998, pp. 46 -54. \
摘要中说：“面向对象是不是一种用于可靠编码的不完美范型？更糟的是，它是不是着眼于生命周期中错误的部分？作者认为是的，并解释了原因。”

#strong[评注：]OO 最大的困难基本上在于继承，尤其是实现继承。覆盖和扩展行为，要求程序员确定并记住父对象可能被使用的所有各种方式。这一要求可能超出人的能力。人的短期记忆大约只能容纳 7 条信息。

Scott N. Woodfield, "The Impedance Mismatch Between Conceptual Models and Implementation Environments" \
Proceedings of the ER'97 Workshop on Behavioral Models and Design Transformations: Issues and Opportunities in Conceptual Modeling 6 - 7 November 1997, UCLA, Los Angeles, California.

#strong[评注：]而且，大多数面向对象语言并不忠实于面向对象的概念。例如，对象通常是某个类的实例。也就是说，对象在其生命期中不能改变它的类。考虑一个表示人的对象。考虑类“21 岁以下的人”和“成年人”。未成年类的对象以后不能#emph[成为]成年人。必须销毁未成年对象，再实例化一个“成年人”类的对象。所谓 OOP 能准确地为现实建模的说法不过如此：在一个人 21 岁生日那天，他的某些能力当然会改变；但 21 岁零 1 天的人，与 21 岁差 1 天时的他，基本上还是同一个人（性格、姓名、眼睛的颜色、父母的姓名、就读的学校等等）。

Johnson, R.A. "The Ups and Downs of Object-Oriented Systems Development" \
Comm. ACM 43(10), October 2000, pp. 69-73.

这篇论文报告的基本上是一次民意调查的结果，调查发现，在受访的 150 名软件开发者中，大多数对 OOP 评价很高。然而，同一篇论文又说：“虽然 OO 文献中关于 OOSD［面向对象软件开发］的好处的意见比比皆是，却几乎没有其优越性的实证证据。”那么 OOP 是一种信条吗？

Henry F. Ledgard, "Technical opinion: The emperor with no clothes" \
Comm. ACM, 44(10), October 2001, pp. 126 - 128.

这篇文章讲解了 OOP 众所周知的理论问题（例如“悠悠球”问题）。不过，论文的重点在于生产率上的失败，以及 OOP 支持者不愿用确凿的实证数据来支撑他们的热情。

#quote(block: true)[
“许多期刊发表了大量文章，从 IEEE Software 和 ACM 的期刊，到《商业周刊》和《华尔街日报》。堆积如山的宣传暗示我们可以期待 OOP 技术带来巨大的生产率提高。每个关心这项技术的程序员都学会了接受这种观点。事实是，生产率的提高从未发生。事实上，研究表明，软件生产率总体上已经下降了十多年。在 1996 年之前的五年（OOP 的全盛时期），这是一个普遍增长的时期，软件生产率却是负的，比任何其他行业都更负［2］。”\
……

“最有意思的是，似乎没有人从生产率的角度来谈论问题（例外见［1］）。他们全都迷失在自己创造物的理论之美的迷宫中。按照质量控制专家 Deming 的说法，如果你无法测量它，你就无法改进它。那么，为什么把计算机科学带进硬科学的世界、开始测量这些假说的实际结果就这么难呢？”
]

J.F. Pane, C.A. Ratanamahatana, and B.A. Myers, "Studying the Language and Structure in Non-Programmers' Solutions to Programming Problems" \
International Journal of Human-Computer Studies, vol. 54, no. 2, February 2001, pp. 237-264. #link("http://www-2.cs.cmu.edu/~pane/IJHCS.html")

#quote(block: true)[“Cypher 和 Smith（1995）在用户研究中发现，继承层次结构给儿童造成困难。即使在专业程序员中，研究者也发现，完全的面向对象程序设计并不一定是自然的（Deetienne，1990；Glass，1995）。”]

Benjamin C. Pierce, Robert Harper, "Advanced module systems (A guide for the perplexed)" \
ICFP'00 Invited talk, Montreal, Canada, September 17-21, 2000. #link("http://www.cis.upenn.edu/~bcpierce/papers/modules-icfp.ps")

OOP 常被看作一种模块系统：类是其成员的命名空间。正如这篇论文指出的，“如果一个模块只提供一个抽象类型 X，而所有操作的类型都具有 X -\> T 或 T -\> X 的形式（X 不出现在 T 中），那么就可以把这个模块重新组织为一个对象。”论文接着解释说，作为模块系统的 OOP 无法表达通用的模块间引用，而这在一些实际例子中是很重要的。

David Lorge Parnas, "On the Criteria To Be Used in Decomposing Systems into Modules." Commun. ACM, v15, N12, 1972, pp. 1053-1058. \
这篇论文引入了“面向模块的程序设计”，据称它提供了通常归功于 OOP 的大部分好处（例如见读者 Rodney M. Bates 的来信，Comm. ACM，2005 年 4 月，第 11 页）。

Kambayashi, Y., and Ledgard, H., "The separation principles: A programming paradigm." \
IEEE Software, v.21, No. 2, pp. 78-87, Mar-Apr 2004.

“在一个实际的例子中，2004 年的一项研究［即上面所引的文献］表明，数据与动作的分离——这与 OO 范型的理念相反——可能比其他求解问题的范型更适合许多商业应用。”引自 Chenglie Hu, "Dataless objects considered harmful". Comm. ACM, v48, No. 2, pp. 99-101, Feb 2005.

=== 文章所附的完整代码

#link("http://okmij.org/ftp/packages/subclassing-problem.tar.gz")

=== Functional C++

Brian McNamara and Yannis Smaragdakis, \
#link("http://www.cc.gatech.edu/~yannis/fc++/")
