#import "../common.typ": *

= if 往上推，for 往下推 <matklad-push-ifs-up-and-fors-down>

#note[原文：#link("https://matklad.github.io/2023/11/15/push-ifs-up-and-fors-down.html")[Push Ifs Up And Fors Down]，2023 年 11 月 15 日发布。]

一篇短文，讲两条相关的经验法则。

== if 往上推

如果函数内部有 `if` 条件，请考虑能否把它移到调用者那里：

```rust
// 好
fn frobnicate(walrus: Walrus) {
    ...
}

// 坏
fn frobnicate(walrus: Option<Walrus>) {
  let walrus = match walrus {
    Some(it) => it,
    None => return,
  };
  ...
}
```

如上面的例子所示，这往往与前置条件一起出现：函数可以在内部检查前置条件，不成立时就“什么都不做”；也可以把检查前置条件的任务推给调用者，并通过类型（或者 assert）来强制前置条件成立。尤其是对前置条件，“往上推”可能变得有传染性，使总的检查次数减少，这是这条经验法则的动机之一。

另一个动机是，控制流和 `if` 很复杂，是 bug 的来源。把 `if` 往上推，往往会把控制流集中到单个函数中，它有复杂的分支逻辑，但所有实际的工作都委托给直线式的子程序。

#emph[如果]有复杂的控制流，最好把它放在一屏之内的单个函数中，而不是散布于整个文件。更重要的是，所有的流程都在一处，往往就能注意到冗余和死条件。比较：

```rust
fn f() {
  if foo && bar {
    if foo {

    } else {

    }
  }
}

fn g() {
  if foo && bar {
    h()
  }
}

fn h() {
  if foo {

  } else {

  }
}
```

在 `f` 中注意到死分支，要比在 `g` 与 `h` 的组合中容易得多！

这里的一个相关模式，是我所说的“溶解枚举”重构。有时，代码最后看起来是这样的：

```rust
enum E {
  Foo(i32),
  Bar(String),
}

fn main() {
  let e = f();
  g(e)
}

fn f() -> E {
  if condition {
    E::Foo(x)
  } else {
    E::Bar(y)
  }
}

fn g(e: E) {
  match e {
    E::Foo(x) => foo(x),
    E::Bar(y) => bar(y)
  }
}
```

这里有两条分支指令，而把它们往上拉，就会清楚地看到，它们是完全相同的条件，重复了三次（第三次物化为数据结构）：

```rust
fn main() {
  if condition {
    foo(x)
  } else {
    bar(y)
  }
}
```

== for 往下推

这来自面向数据的思想流派。少数的东西少，多数的东西多。程序通常操作成批的对象，或者至少热路径通常涉及处理许多实体。首先正是实体的数量使这条路径成为热路径。所以，往往明智的做法是，引入对象“批”的概念，并以对批的操作作为基本情形，而标量版本是批量版本的特例：

```rust
// 好
frobnicate_batch(walruses)

// 坏
for walrus in walruses {
  frobnicate(walrus)
}
```

这里的主要好处是性能。在#link("http://venge.net/graydon/talks/VectorizedInterpretersTalk-2023-05-12.pdf")[极端情形]下，是大量的性能。

如果有整批的东西要处理，就可以分摊启动成本，并灵活地安排处理的次序。事实上，甚至不需要以任何特定的次序来处理实体，可以施展向量化 / 数组的结构体之类的技巧，先处理所有实体的一个字段，然后再处理其他字段。

这里最有趣的例子，也许是#link("https://en.wikipedia.org/wiki/Sch%C3%B6nhage%E2%80%93Strassen_algorithm")[基于 FFT 的多项式乘法]：事实证明，在一批点上同时对多项式求值，可以比分别在各点上求值更快！

关于 `for` 和关于 `if` 的两条建议甚至可以组合起来！

```rust
// 好
if condition {
  for walrus in walruses {
    walrus.frobnicate()
  }
} else {
  for walrus in walruses {
    walrus.transmogrify()
  }
}

// 坏
for walrus in walruses {
  if condition {
    walrus.frobnicate()
  } else {
    walrus.transmogrify()
  }
}
```

“好”的版本之所以好，是因为它避免了反复对 `condition` 重新求值，从热循环中去掉了一个分支，并有可能使向量化成为可能。这种模式在微观层面和宏观层面都有效：“好”的版本就是 TigerBeetle 的架构，我们在数据平面中同时操作整批的对象，以分摊控制平面中作决策的成本。

虽然性能也许是 `for` 这条建议的主要动机，但有时它对表达能力也有帮助。`jQuery` 在当年相当成功，它操作的是元素的汇集。与一批逐坐标的方程相比，抽象向量空间的语言往往是更好的思维工具。

总之，把 `if` 往上推，把 `for` 往下推！
