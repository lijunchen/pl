#import "../common.typ": *

= 面向值的编程需要隐式参数吗？ <matklad-implicits-for-mvs>

#note[原文：#link("https://matklad.github.io/2023/05/02/implicits-for-mvs.html")[Value Oriented Programming Needs Implicits?]，2023 年 5 月 2 日发布。]

这是一篇关于语言设计的业余笔记，探讨两个重要的问题：

- 怎样实现多态？
- 究竟怎样才能做任何事？

先从第二个问题开始。构成其他一切的基本材料是什么？

不久以前，对这个问题最流行的回答是“对象”，即带有指向其他对象的引用的可变状态块。事实证明这有问题：对某个对象的局部修改，可能会意外地在别处引起不想要的变化。在 API 边界上防御性地复制集合，是一种常见的模式。

对基本材料问题的另一种回答是“不可变的值”，函数式编程就是例证。它恢复了对程序作局部推理的能力，代价是开发者的使用体验和表达能力。许多代码自然地表述为“让我们修改一下这个小东西”，而以函数式的方式把更新一层一层地传递过去，令人厌烦。

C 的回答是，一切都由“内存（\*）”构成。内存差不多就是字节的数组。差不多，但不完全是：要写出可移植的、易于优化的程序，必须对访问和操作内存的方式施加某些限制，因此有（\*）。编译器不检查这些限制（它们甚至在源代码中都看不见），这就为微妙的 bug 提供了沃土。

Rust 采用这个基本的 C 模型，并且：

- 使（\*）显式化：
  - 指针总是带有所指内存的大小，可能是在运行时（切片），
  - 指针带有生命周期，禁止在生命周期结束之后访问数据。
- 在类型系统中加入别名信息，从而可以知道是否有#emph[其他]指针指向某一块内存。

有意思的是，这种做法使 Rust 能有“不可变值”的感觉，而不要求用户手工传递更新，见 #link("http://smallcultfollowing.com/babysteps/blog/2018/02/01/in-rust-ordinary-vectors-are-values/")[“In Rust, Ordinary Vectors are Values”]。但这种做法的认知成本相当高，因为值的世界现在按拥有/引用的不同风味分了岔。

让我们回到纯函数式编程的模型。能不能只在局部修正它？来看一个例子：

```
let xs1 = get_items() in
let xs2  = modify_items(xs1) in
let xs3 = sort_items(xs2) in
...
```

很清楚，可以通过简单的改写来允许修改局部变量，因为这不会损害局部推理：

```
var xs = get_items()
xs = modify_items(xs)
xs = sort_items(xs)
```

类似地，可以为随处可见的 `x = f(x)` 模式引入一条改写规则，使代码看起来像这样：

```
var xs = get_items()
modify_items(xs)
sort_items(xs)
```

这真的可行吗？可行，Swift 使它流行开来，而 #link("https://www.val-lang.dev")[Val] 提炼出了它的纯粹形式。

把这种改写推理形式化，就要引入二等的引用，它#emph[只能]出现在函数参数中（`inout` 参数），而（例如）不能存储为字段。有了这些限制，“借用检查”就变得相当简单：在每次函数调用处，只要检查没有两个 `inout` 参数重叠就够了。

现在换个话题，来探讨另一个问题：多态。

同样从面向对象编程开始，可以使用子类型，即大家熟悉的 #display[`class Dog extends Triangle`，]但这不太灵活。特别是，用纯粹的子类型来表达“给一列元素排序”之类的事情，不太自然。更好的是参数多态，即给数据结构加上类型参数：

```rust
fn sort<T>(items: &mut Vec<T>)
```

只不过这还不太行，因为还需要指定怎样对 `T` 排序。一种办法是引入某种“类型的类型”，把具有相似特征的类型归入一类：

```rust
fn sort<T: Comparable>(items: &mut Vec<T>)
```

一种更简单一些的办法，是直接显式地传入比较函数：

```rust
fn sort<T>(
    compare: fn(T, T) -> bool,
    items: &mut Vec<T>,
)
```

这与面向值的编程有什么关系？事实是，在用值编程时，非常常见的模式是用下标来表达关系。例如，要对父子关系（或任意的图）建模，可以这样设置：

```rust
type Tree = Vec<Node>;
struct Node {
    parent: usize,
    children: Vec<usize>,
}
```

使用直接的引用，则会碰到语言的限制：

```rust
struct Node {
    parent: Node, // 谁拥有它？
    children: Vec<Node>,
}
```

另一个很好的用例是驻留，其中有这样的东西：

```rust
struct NameTable {
    strings: Vec<String>,
}

struct Name(u32);
```

怎样给 `Vec<Name>` 排序？在这里不能使用类型类的办法，因为只知道 `Name` 的#emph[类型]，不足以按字典序给名字排序，还需要一个 `NameTable` 的实例来取得真正的字符串数据。直接传入比较函数的办法可行，因为它可以闭包捕获作用域中正确的 `NameTable`。

“直接传入函数”的问题是，它很快就会变得繁琐。现在不能写 #display[`xs.print()`]，而要写 #display[`xs.print(Int::print)`。]幸好，正如编译器默认会推断类型参数 `T`，也可以允许对值参数作有限的推断，这应当能去掉大部分样板代码。所以，看起来像 #display[`names.print()`] 的东西，会脱糖为 #display[`Vec::print_vec(self.name_table.print, names)`。]

这还可以与编译时求值很好地协同。如果隐式函数表的值在编译时已知（这是常见的情形），在运行时就不需要传入任何表（也不必反复地对表本身求值）。甚至可以在编译单元内部于编译时作部分求值，而在模块边界上使用运行时参数，就像 Swift 那样。

基本上就是这样！太长不看版：面向值的编程 / 可变值语义是一种有意思的“一切都是 X”的做法，可以得到函数式纯度的好处，而不放弃可变的散列表。这种编程风格不能与循环的数据结构一起使用（值总是树），所以常用下标来表达辅助的关系。但这妨碍了基于类型的泛型编程：可比较的不再是 `T`，而只是 `T + Context`。一种可能的修正办法是，把泛型编程建立在显式传递字典的基础上，并结合隐式值参数的推断。

已经有这样的语言了吗？

链接：

- #link("https://www.val-lang.dev")[Val]
- #link("https://arxiv.org/pdf/1512.01895.pdf")[Modular implicits]
- #link("https://rust-lang.github.io/async-fundamentals-initiative/evaluation/design/with_clauses.html")[With clauses]
- #link("https://www.youtube.com/watch?v=ctS8FzqcRug")[Implementing Swift generics]
