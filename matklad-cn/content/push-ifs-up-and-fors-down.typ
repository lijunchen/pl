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

如上面的例子所示，这常常与前置条件有关：函数可以在内部检查前置条件，不成立时就“什么都不做”；也可以把检查前置条件的任务推给调用者，并通过类型（或者 assert）来保证前置条件成立。尤其是前置条件，“往上推”可能会一路传染上去，使总的检查次数减少，这是这条经验法则的动机之一。

另一个动机是，控制流和 `if` 很复杂，是 bug 的来源。把 `if` 往上推，控制流往往就集中到了一个函数中，它有复杂的分支逻辑，但所有实际的工作都委托给直线式的子程序。

#emph[如果]有复杂的控制流，最好把它放在一个函数里，一屏就能看完，而不是散布在整个文件中。更重要的是，所有的流程都在一处，往往就能注意到冗余的条件和死条件。比较：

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

在 `f` 中，很容易注意到死分支，在 `g` 与 `h` 的组合中则难得多！

还有一个相关的模式，我称之为“溶解枚举”重构。有时，代码最后会写成这样：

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

这里有两条分支指令，而把它们往上拉，就会清楚地看到，完全相同的条件重复了三次（第三次物化为数据结构）：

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

这来自面向数据的思想流派。少的东西很少，多的东西很多。程序处理的通常是成批的对象，至少热路径上通常要处理许多实体。归根结底，正是因为实体多，这条路径才成为热路径。所以，明智的做法往往是，引入“一批”对象的概念，以对整批的操作为基本情形，而把标量版本当作批量版本的特例：

```rust
// 好
frobnicate_batch(walruses)

// 坏
for walrus in walruses {
  frobnicate(walrus)
}
```

这里的主要好处是性能。在#link("http://venge.net/graydon/talks/VectorizedInterpretersTalk-2023-05-12.pdf")[极端情形]下，性能好得多。

如果有整批的东西要处理，就可以分摊启动成本，并灵活地安排处理的次序。事实上，甚至不必一个实体一个实体地处理，可以施展向量化 / 数组的结构体之类的技巧，先处理所有实体的一个字段，然后再处理其他字段。

这里最有趣的例子，也许是#link("https://en.wikipedia.org/wiki/Sch%C3%B6nhage%E2%80%93Strassen_algorithm")[基于 FFT 的多项式乘法]：原来，同时求多项式在一批点上的值，可以比逐点求值更快！

关于 `for` 和 `if` 的这两条建议，甚至可以组合起来！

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

“好”的版本之所以好，是因为它不必反复对 `condition` 求值，从热循环中去掉了一个分支，还可能让向量化成为可能。这种模式不论在微观层面还是宏观层面都有效：“好”的版本就是 TigerBeetle 的架构，我们在数据平面中同时操作整批的对象，以分摊控制平面中作决策的成本。

`for` 这条建议，主要动机也许是性能，但有时它对表达能力也有帮助。`jQuery` 当年相当成功，它操作的就是元素的汇集。抽象向量空间的语言，也往往比一堆逐坐标的方程更利于思考。

总之，把 `if` 往上推，把 `for` 往下推！
