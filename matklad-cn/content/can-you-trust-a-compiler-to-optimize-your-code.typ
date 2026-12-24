#import "../common.typ": *

= 能信任编译器来优化你的代码吗？ <matklad-can-you-trust-a-compiler-to-optimize-your-code>

#note[原文：#link("https://matklad.github.io/2023/04/09/can-you-trust-a-compiler-to-optimize-your-code.html")[Can You Trust a Compiler to Optimize Your Code?]，2023 年 4 月 9 日发布。]

这次的标题差不多就是内容，但首先，来讲一个关于 SIMD 的故事。对 SIMD 工作方式的理解有三个层次（嗯，至少我目前处于第 3 层）：

+ 编译器很聪明！它们会把所有代码都自动向量化！

+ 编译器很笨，自动向量化很脆弱，对代码的不相关改动很容易破坏它。手工写出显式的 SIMD 指令总是更好。

+ 手写 SIMD 真的很难：需要为每种不同的 CPU 架构重做一遍。而且，你多半认为，对标量代码，编译器写出的汇编比你的更好。那么，是什么使你认为自己能在 SIMD 上打败编译器，何况那里还有更古怪的指令和约束？编译器是工具。如果代码写成易于向量化的形式，它们就能可靠地把代码向量化。

我最近从第二层来到了第三层，这使我意识到，编译器用于优化的模型在我脑中豁然开朗的那个时刻。在本文中，我想解释对 Rust 或 C++ 这样的静态语言的编译器优化作推理的一般框架。之后，我会把这个框架应用于自动向量化。

我没有做过生产级优化编译器的后端，所以下面的内容在学术上不会正确，但这些模型至少对我来说绝对有帮助！

== 像编译器那样看

谜题的第一部分，是理解编译器怎样看待代码。这里有一些有用的参考资料，包括 #link("https://link.springer.com/book/10.1007/978-3-030-80515-9")[#emph[SSA 书]]，或者 LLVM 的#link("https://llvm.org/docs/LangRef.html")[#emph[语言参考]]。

另一个有意思的选择是 #link("https://webassembly.github.io/spec/core/")[#emph[WebAssembly 规格说明]]。虽然 WASM 不适合作优化编译器的 IR，但它在结构上有许多相似之处，而且核心规格说明格外易读。

优化的单位是函数。来看下面这样一个简单的函数：

```rust
fn sum(xs: &[i32]) -> i32 {
  let mut total = 0;
  for i in 0..xs.len() {
    total = total.wrapping_add(xs[i]);
  }
  total
}
```

用某种伪 IR 来表示，它是这样的：

```
fn sum return i32 {
  param xs_ptr: ptr
  param xs_len: size

  local total: i32 = 0
  local i: size = 0
  local x: i32

loop:
  branch_if i >= xs_len :ret
  load x base=xs_ptr offset=i
  add total x
  add i 1
  goto :loop

ret:
  return total
}
```

这里最重要的特点是，有两种实体：

#emph[第一]，有程序内存，非常粗略地说就是字节的数组。编译器一般不能很好地对内存的内容作推理，因为内存由所有函数共享，而不同的函数可能会对内存的内容作不同的解释。

#emph[第二]，有局部变量。局部变量不是字节，而是整数，它们遵循编译器可以推理的数学性质。

例如，如果编译器看到这样的循环

```
param n: u32
local i: u32 = 0
local total: u32
local tmp

loop:
  branch_if i >= n :ret
  set tmp i
  mul tmp 4
  add t tmp
  goto :loop

ret:
  return total
```

它就可以#emph[推理]出，在每次迭代中，`tmp` 的值是 `i * 4`，并把代码优化为

```
param n: u32
local i: u32 = 0
local total: u32
local tmp = 0

loop:
  branch_if i >= n :ret
  add t tmp
  add tmp 4  # 用加法代替乘法
  goto :loop

ret:
  return total
```

这可行，因为所有的局部变量都只是数。如果作同样的计算，但所有的数都位于内存中，编译器就很难推理出这个变换其实是正确的。如果 `n` 和 `total` 的存储其实重叠呢？如果 `tmp` 与甚至不在当前函数中的东西重叠呢？

不过，在数学式的局部变量的世界与内存字节的世界之间，有一座桥梁，即 `load` 和 `store` 指令。`load` 指令取内存中的一段字节，把它们解释为整数，并把这个整数存储到局部变量中。`store` 指令则相反。把某样东西从内存载入局部变量之后，编译器就获得了对它作精确推理的能力。因此，编译器不需要跟踪内存的一般内容。它只需要检查，在特定的时间点从内存载入是否正确。

所以，编译器看得其实并不那么清楚：它一次只能真正地对单个函数作推理，而且只能对这个函数中的局部变量作推理。

== 把代码凑到编译器的鼻子底下

编译器是近视的。给编译器更多的上下文，就能修正这一点，这就是两项核心优化的任务。

#emph[第一项]核心优化是#dfn[内联展开]。它用被调用者的函数体代换特定的调用。这里的好处不在于消除了函数调用的开销，那是相对次要的。重要的是，调用者和被调用者的局部变量现在处于同一个栈帧中，编译器可以把它们放在一起优化。

再来看那段 Rust 代码：

```rust
fn sum(xs: &[i32]) -> i32 {
  let mut total = 0;
  for i in 0..xs.len() {
    total = total.wrapping_add(xs[i]);
  }
  total
}
```

其中的表达式 `xs[i]` 其实是函数调用。下标函数在访问数组元素之前会作边界检查。把它内联展开到 `sum` 中之后，编译器就能看出边界检查是死代码，并把它去掉。

如果看看各种标准的优化，它们往往看起来像是去掉一些愚蠢的东西，而一开始根本不会有人真的写出这些东西，所以不能立即看清实现这样的优化是否值得。但关键在于，内联展开之后，会出现许多愚蠢的东西，因为函数往往要处理一般的情形，而在特定的调用处，通常有足够的约束来排除许多边界情形。

#emph[第二项]核心优化是#dfn[聚合量的标量替换]（scalar replacement of aggregates，SROA）。它把我们已经见过的“用 `load` 来避免对内存作推理，转而对局部变量作推理”的想法加以推广。

如果有这样的函数

```rust
fn permute(xs: &mut Vec<i32>) {
  ...
}
```

编译器很难对它作推理。它收到一个指针，指向保存着复杂结构体（ptr、len、capacity 三元组）的某块内存，所以很难推理这个结构体的演变。编译器所能做的，是从内存载入这个结构体，用一批标量的局部变量来代替聚合量：

```
fn permute(xs: &mut Vec<i32>) {
  local ptr: ptr
  local len: usize
  local cap: usize

  load ptr xs.ptr
  load len xs.len
  load cap xs.cap

  ...

  store xs.ptr ptr
  store xs.len len
  store xs.cap cap
}
```

这样，编译器就又获得了推理的能力。SROA 就像内联展开，只不过针对的是内存而不是代码。

== 不可能与可能

编译器的思维模型是：

- 以函数为单位作优化，
- 可以把函数调用内联展开，
- 非常善于注意局部变量之间的关系，并据此重新安排代码，
- 能够对内存作#emph[有限的]推理（即判断何时可以安全地 `load` 或 `store`）

利用这个模型，就可以描述哪些代码能可靠地优化，哪些代码会妨碍优化，从而解释零成本抽象。

要能内联展开，编译器需要知道实际调用的是哪个函数。如果直接调用函数，几乎可以保证编译器会尝试把它内联展开。如果调用是间接的（通过函数指针，或通过虚函数表），一般情形下编译器不能把它内联展开。即使是间接调用，编译器有时也能对指针的值作推理，把调用去虚化，但这依赖于在别处成功的优化。

这就是在 Rust 中，每个函数都有独一无二的、零大小的、没有运行时表示的类型的原因。它静态地保证编译器总能把代码内联展开，并使这种抽象成为零成本的，因为任何像样的优化编译器都会使它化为乌有。

较高级的语言可能会选择#emph[总是]用函数指针来表示函数。实践中，在许多情形下，所得的代码同样可以优化。但在源代码中，不会有任何迹象表明这是可以优化的情形（实际的指针在编译时可知），还是真正的动态调用。在 Rust 中，“保证可以优化”与“可能可以优化”之间的区别反映在源语言中：

```rust
// 编译器保证能把对 `f` 的调用内联展开。
fn call1<F: Fn()>(f: F) {
  f()
}

// 编译器*可能*能把对 `f` 的调用内联展开。
fn call2(f: fn()) {
  f()
}
```

所以，第一条规则是，使大多数调用能够静态地解析，以便内联展开。函数指针和动态派发会妨碍内联展开。分别编译也可能妨碍内联展开，见关于这个主题的#link("https://matklad.github.io/2021/07/09/inline-in-rust.html")[另一篇文章]。

类似地，#emph[内存]中的间接也会给编译器带来麻烦。

对这样的代码

```rust
struct Foo {
  bar: Bar,
  baz: Baz,
}
```

`Foo` 结构体对编译器是完全透明的。

而在这里：

```rust
struct Foo {
  bar: Box<Bar>,
  baz: Baz,
}
```

情况就不那么明确了。证明了关于 `Foo` 所占内存的某件事，一般并不能转移到 `Bar` 所占的内存。同样，在许多情形下，由于唯一性，编译器#emph[能够]透过 box 作推理，但这并没有保证。

这时，一份好的家庭作业是看看 Rust 的迭代器，理解它们为什么是那个样子。

为什么 #link("https://doc.rust-lang.org/stable/core/iter/trait.Iterator.html#method.map")[`map`] 的签名和定义是

```rust
#[inline]
fn map<B, F>(self, f: F) -> Map<Self, F>
where
  Self: Sized,
  F: FnMut(Self::Item) -> B,
{
  Map::new(self, f)
}
```

关于内存的另一个要点是，一般说来，编译器不能更改东西的总体布局。SROA 可以把某个数据结构载入一批局部变量，然后（例如）用“一对指针”的表示来代替“一个指针和一个下标”的表示。但归根结底，SROA 必须重新具体化“一个指针和一个下标”，并把这种表示存回内存。这是因为内存布局由所有函数共享，所以一个函数不能单方面规定更优的表示。

这些观察合在一起，就给出了高性能代码基线的基本规则。

#aside[
思考数据在内存中的布局。编译器在这里几乎帮不上忙，基本上会按你的吩咐来安放字节。要使数据结构更紧凑，减少间接，利用常见的访问模式来提高缓存效率。

编译器对代码作推理的能力要强得多，只要它能看到代码。要确保大多数调用在编译时可知并能内联展开，其余的就信任编译器去做。
]

== SIMD

让我们把“给编译器可以优化的代码”这个一般框架应用于自动向量化。我们要优化的函数，计算两个字节切片的最长公共前缀（感谢 #link("https://github.com/nkkarpov")[\@nkkarpov] 提供这个例子）。

直接的实现是这样的：

```rust
use std::iter::zip;

// 650 毫秒
fn common_prefix(xs: &[u8], ys: &[u8]) -> usize {
  let mut result = 0;
  for (x, y) in zip(xs, ys) {
    if x != y { break; }
    result += 1
  }
  result
}
```

如果你已经有了自动向量化的思维模型，或者查看汇编输出，就会意识到，按现在的写法，这个函数一次处理一个字节，远比它所需要的慢。让我们来修正它！

SIMD 同时处理许多值。直观地说，我们希望编译器同时比较一批字节，但目前的代码没有表达这一点。让我们把结构明确地写出来，一次处理 16 个字节，然后单独处理余下的部分：

```rust
// 450 毫秒
fn common_prefix(xs: &[u8], ys: &[u8]) -> usize {
  let chunk_size = 16;

  let mut result = 0;

  'outer: for (xs_chunk, ys_chunk) in
    zip(xs.chunks_exact(chunk_size), ys.chunks_exact(chunk_size))
  {
    for (x, y) in zip(xs_chunk, ys_chunk) {
      if x != y { break 'outer; }
      result += 1
    }
  }

  for (x, y) in zip(&xs[result..], &ys[result..]) {
    if x != y { break; }
    result += 1
  }

  result
}
```

有趣的是，这已经快了一些，但还没有完全到位。具体说来，SIMD 需要以同样的方式并行地处理块中的所有值。在上面的代码中有一个 `break`，这意味着对第 n 对字节的处理取决于第 n-1 对。让我们禁用短路来修正#emph[这一点]。我们会检查整块字节是否匹配，但不关心究竟哪个字节不匹配：

```rust
// 80 毫秒
fn common_prefix3(xs: &[u8], ys: &[u8]) -> usize {
  let chunk_size = 16;

  let mut result = 0;
  for (xs_chunk, ys_chunk) in
    zip(xs.chunks_exact(chunk_size), ys.chunks_exact(chunk_size))
  {
    let mut chunk_equal: bool = true;
    for (x, y) in zip(xs_chunk, ys_chunk) {
      // 注意：与 && 不同，& 不会短路。
      chunk_equal = chunk_equal & (x == y);
    }

    if !chunk_equal { break; }
    result += chunk_size;
  }

  for (x, y) in zip(&xs[result..], &ys[result..]) {
    if x != y { break; }
    result += 1
  }

  result
}
```

这个版本终于使向量化得以发挥作用，把运行时间减少了几乎一个数量级。现在可以用迭代器来压缩这个版本。

```rust
// 80 毫秒
fn common_prefix5(xs: &[u8], ys: &[u8]) -> usize {
  let chunk_size = 16;

  let off =
    zip(xs.chunks_exact(chunk_size), ys.chunks_exact(chunk_size))
      .take_while(|(xs_chunk, ys_chunk)| xs_chunk == ys_chunk)
      .count() * chunk_size;

  off + zip(&xs[off..], &ys[off..])
    .take_while(|(x, y)| x == y)
    .count()
}
```

注意，这段代码与我们的起点有着实质性的不同。我们并不盲目地依赖编译器的优化，而是清楚在这种情形下需要哪些特定的优化，并以能触发它们的方式来编写代码。

具体说来，对 SIMD：

- 我们用处理元素的#emph[块]来表达算法，
- 在每个块内部，我们确保没有分支，所有元素都以同样的方式处理。

== 结论

编译器是工具。虽然有相当一部分“乐观的”变换有时会发挥作用，但优化编译器的大部分影响来自带有特定前提条件的、有保证的优化。编译器是近视的，难以对当前函数之外的代码和不在局部变量中的值作推理。内联展开和聚合量的标量替换，是补救这种状况的两项优化。零成本抽象的原理，就是在语言的类型系统中表达出作有保证的优化的机会。

如果你喜欢本文，我强烈推荐 Frances Allen 的 #link("https://www.clear.rice.edu/comp512/Lectures/Papers/1971-allen-catalog.pdf")[#emph[A Catalogue of Optimizing Transformations]]。
