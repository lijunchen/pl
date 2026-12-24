#import "../common.typ": *

= 西瓜运算符 <matklad-watermelon-operator>

#note[原文：#link("https://matklad.github.io/2024/09/24/watermelon-operator.html")[The Watermelon Operator]，2024 年 9 月 24 日发布。]

在下面两篇极其出色的文章中，#display[#link("https://without.boats/blog/let-futures-be-futures")] 和 #display[#link("https://without.boats/blog/futures-unordered")]，withoutboats 引入了“多任务”并发与“任务内”并发的概念。我想重新审视这种区分：虽然我同意这里有不同类别的并发模式，但我不太满意对设计空间的这种特定划分。大多数例子会使用类似 Rust 的语法，但我更感兴趣的是与语言无关的模式，而不是 Rust 的 async 具体实现。

== 两个例子

让我们用一个有些抽象的例子来介绍这两种并发。我们想要处理 `Request`：作一些计算，然后把结果持久化到数据库和缓存中。值得注意的是，对缓存的写入和对数据库的写入可以并发地进行。所以，是像这样的东西：

```rust
async fn process(
  db: Database,
  cache: Cache,
  request: Request,
) -> Response {
  let response = compute_response(db, cache, request).await;
  spawn(update_db(db, response));
  spawn(update_cache(cache, response));
  response
}

async fn update_db(db: Database, response: Response);
async fn update_cache(cache: Cache, response: Response);

fn spawn<T>(f: impl Future<Output = T>) -> JoinHandle<T>;
```

这是多任务并发的风格：我们发起两个任务，分别更新数据库和缓存。下面是同一段代码的任务内风格，其中对 future 使用了 join 函数：

```rust
async fn process(
  db: Database,
  cache: Cache,
  request: Request,
) -> Response {
  let response = compute_response(db, cache, request).await;
  join(
    update_db(db, response),
    update_cache(cache, response),
  ).await;
  response
}

async fn update_db(db: Database, response: Response) { ... }
async fn update_cache(cache: Cache, response: Response) { ... }

async fn join<U, V>(
  f: impl Future<Output = U>,
  g: impl Future<Output = V>,
) -> (U, V);
```

换句话说：

多任务并发使用 `spawn`，这个操作接受一个 future，并启动一个独立于父任务执行的任务。

任务内并发使用 `join`，这个操作接受一对 future，并把它们作为当前任务的一部分并发地执行。

但两者#emph[真正的]区别是什么？

== 不在于并行性

一个候选是并行性：使用 `spawn` 时，任务不仅可以并发地运行，还可以真正并行地在不同的 CPU 核上运行。`join` 则把它们限制在运行主任务的同一个线程上。但我认为，抽象地看，这不太对，它更多是特定 Rust API 的产物。#emph[确实有]只在当前线程上 spawn 的执行器。而且，虽然在 Rust 中不太可能让 `join` 并行地轮询各 future，但我#emph[认为]这只是 Rust 现有 API 设计的产物（future 不能选择不接受同步的取消）。换句话说，我认为理论上可以实现一个 async 运行时，它同时提供以下所有函数：

```rust
fn spawn<F>(fut: F) -> JoinHandle<Output = F::Output>
where
  F: Future;

fn pspawn<F>(fut: F) -> PJoinHandle<Output = F>
where
  F: Future + Send + 'static,
  F::Output: Send + 'static;

async fn join<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> (F1::Output, F2::Output)
where
  F1: Future,
  F2: Future;

async fn pjoin<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> (F1::Output, F2::Output)
where
  F1: Future + Send, // 注意：只有 Send，没有 'static
  F1::Output:  Send,
  F2: Future + Send,
  F2::Output:  Send;
```

为了让事情更混乱，让我们用 TypeScript 重写这个例子：

```ts
async function process(
  db: Database,
  cache: Cache,
  request: Request,
): Response {
  const response = await compute_response(db, cache, request);
  const db_update = update_db(db, response);
  const cache_update = update_cache(cache, response);
  await Promise.all([db_update, cache_update]);
  return response
}
```

再用 Rust 的 rayon 库：

```rust
fn process(
  db: Database,
  cache: Cache,
  request: Request,
) -> Response {
  let response = compute_response(db, cache, request).await;
  rayon::join(
    || update_db(db, response),
    || update_cache(cache, response),
  );
  response
}
```

这些例子是多任务还是任务内？在我看来，TypeScript 的例子感觉是多任务的：虽然它在语法上接近 `join().async`，但两个更新的 promise 独立于父任务而运行。如果我们忘了调用 `Promise.all`，缓存和数据库仍会得到更新（但很可能是在我们向用户返回响应#emph[之后]）！相比之下，rayon 感觉是任务内的：虽然闭包可能遭到窃取，由不同的线程来运行，但它们不会“逃出”外围 `process` 调用的动态范围。

== await 还是不 await？

让我们放大来看 JS 的例子和 join 的例子：

```ts
async function process(
  db: Database,
  cache: Cache,
  request: Request
): Response {
  const response = await compute_response(db, cache, request);

  await Promise.all([
    update_db(db, response),
    update_cache(cache, response),
  ]);

  return response;
}
```

```rust
async fn process(
  db: Database,
  cache: Cache,
  request: Request,
) -> Response {
  let response = compute_response(db, cache, request).await;

  join(
    update_db(db, response),
    update_cache(cache, response),
  ).await;

  response
}
```

我重写了 JavaScript 版本，使它在语法上与 Rust 版本同构。区别在语义层面：JavaScript 的 promise 是及早的，一创建就开始执行。相比之下，Rust 的 future 是惰性的，在轮询之前什么也不做。而我认为#emph[这]才是根本的区别：惰性的“future”与及早的“future”（`thread::spawn` 是及早的“future”，而 `rayon::join` 是惰性的）。

而且，惰性的语义似乎要优雅得多！下面这段代码

```rust
join(
  update_db(db, response),
  update_cache(cache, response),
).await;
```

的美妙之处，在于它就像莫里哀笔下的散文#footnote[译注　在莫里哀的《贵人迷》中，主人公得知自己说了一辈子散文而不自知。]：这就是结构化并发，却没有 bundle、nursery、scope 和其他怪异的 API。

即使在动态类型的语言中，它也使运行时语义更好。在 JavaScript 中，忘记 await 是常见而又非常难以发现的问题：没有 await，代码仍然能用，但#emph[有时]是错的（如果异步操作没有像平常那样快完成）。想象一下带有惰性 promise 的 JS：在那里，忘记 `await` 会#emph[始终]一致地出问题。所以，用静态 lint 来检查遗漏的 await，就没有那么迫切了。

把它与 Erlang 对空值的处理作比较：在典型的动态类型语言中，部分函数可以返回值 `T` 或 `None`，而在 Erlang 中，约定是返回 `{ok, T}` 或 `none`。也就是说，即使值非空，调用处也#emph[不得不]把它拆包，不可能写出只要 `T` 非空就碰巧能用的代码。

当然，在 Rust 中，惰性 future 的杀手级特性是，可以直接从外围作用域借用数据。

但多任务并发与任务内并发之间似乎还有一个区别。

== 一、二、N 以及更多

用 withoutboats 的话来说：

#quote(block: true)[
第一个局限是，用任务内并发只能达到静态元数的并发。也就是说，不能用任务内并发来 join（或 select 等）任意数目的 future：这个数目必须在编译时固定。
]

也就是说，可以写 #display[`join(a, b).await`，]可以写

```rust
join(
  join(a, b)
  c,
).await
```

而且利用一些宏，甚至可以写

```rust
join!(a, b, c, d, e, f).await;
```

但不能写 #display[`join(xs...).await`。]

我认为这不正确，既有平凡的一面，又有有意思的一面。

平凡的不正确之处是，有 `join_all`，它接受 future 的切片，直接把 `join` 推广到运行时可变数目的 future。

但 `join_all` 仍然不能表达事先不知道 future 数目的情形，即 spawn 了一些工作，后来才意识到需要再 spawn 一些。

这差不多可以用 `FuturesUnordered` 来表达，但那是令人作呕的 API。我是说，连它的名字都在尖叫“不要用我！”。

但我确实认为，这只是 API 不够理想，这种模式其实可以用任务内并发的风格很好地表达出来。

让我们更仔细地看看基本情形，即 `join`！

== 异步的分号

小节标题已经有点泄底了。`join` 运算符#emph[就是] `async ;`。分号是顺序组合的运算符：#display[`A; B`]

它先运行 `A`，然后运行 `B`。

相比之下，`join` 是并发组合：#display[`join(A, B)`]

它并发地运行 `A` 和 `B`。

而 `join` 和 `;` 都有同样的问题：它们只能组合有限个东西。

但正因如此，我们才有用于顺序组合的其他运算符！如果知道需要运行多少个东西，可以使用计数的 `for` 循环。而 `join_all` 就是计数 for 循环的类似物！

在事先#emph[不]知道何时停止的情形下，我们使用 `while`。而这恰好就是我们所缺少的：没有带并发风味的 `while` 运算符。

重要的是，我们寻找的#emph[不是] async for：

```rust
async for x in iter {
  process(x).await;
}
```

在这里，虽然单次循环迭代的内部可能有一些并发，但各次迭代本身是顺序运行的。第一次迭代结束之后，第二次才开始。用图来表示，这像是螺旋，或者从侧面看，像是一个圈：

#pic(image("figures/watermelon-operator-92a9c1dd-1f94-4fac-9e11-5f0c54e6e10e.jpg", alt: ""))

我们想要的则是并发地运行循环体的#emph[许多]副本，就像这样：

#pic(image("figures/watermelon-operator-7149b6e8-2d99-4837-911b-36fbee80134a.jpg", alt: ""))

像纺锤的形状，有许多并发的线，从侧面看像车轮的辐条。或者，如果你#emph[真的]缺少合适的比喻：

== 西瓜运算符

嗯，我知道自己已经取笑过 `FuturesUnordered` 这个不幸的名字，但对这里想要的构造，我实在找不到合适的名字。所以，我会乏味地使用 `concurrently` 关键字，它太长了，但我会把它叫做“西瓜运算符”。西瓜上的条纹，就像这个运算符所创建的独立的执行线：

#pic(image("figures/watermelon-operator-f0760a4a-03ba-45a5-bc26-e9156e28c5c9.jpg", alt: "维基百科上的西瓜"))

所以，如果在编写 TCP 服务器，接受连接的循环可以是这样的：

```rust
concurrently let Some(socket) = listener.accept().await in {
  handle_connection(socket).await;
}.await
```

它在循环中运行 accept，并对每个接受到的套接字，并发地运行 `handle_connection`。监听器中有多少个就绪的套接字，就有多少个并发的 `handle_connection` 调用！

让我们限制并发连接的最大数目，以提供背压：

```rust
let semaphore = Semaphore::new(16);

concurrently
  let Some((socket, permit)) = try {
    let permit = semaphore.acquire().await;
    let socket = listener.accept().await?;
    (socket, permit)
  }
in {
  handle_connection(socket).await;
  drop(permit);
}.await
```

（但愿）你明白了大意：

- 在这个并发循环构造的“头部”，先获取信号量的许可，然后取得套接字。
- 把套接字和许可都传给循环体。
- 循环体在结束时释放许可。
- “头部”构造与各循环体并发地在循环中运行，而它的速度受到可用许可与就绪连接中较小者的限制。

为了更具体，让我们把它写成库函数：

```rust
async fn join<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> (F1::Output, F2::Output)
where
  F1: Future,
  F2: Future;

async fn join_all<F>(futs: Vec<F>) -> Vec<F::Output>
where
  F: Future;

async fn concurrently<C, FC, B, FB, T>(condition: C, body: B)
where
  C: FnMut() -> FC,
  FC: Future<Output = Option<T>>,
  B: FnMut(T) -> FB,
  FB: Future<Output = ()>;
```

我认为，这就是以任务内并发的风格来表达差不多一切所需的“原始”操作的完整集合。

特别是，可以这样来实现多任务并发！为此，我们写一个通用的西瓜运算符，传给循环体的 `T` 是 #display[`Box<dyn Future<Output=()>>`，]而循环体只是运行这个 future：

```rust
async fn multi_task_concurrency_main(
  spawn: impl Fn(impl Future<Output = ()> + 'static),
) {
    ...
}

type AnyFuture = Box<dyn Future<Output = ()> + 'static>;

async fn universal_watermelon() {
  let (sender, receiver) = channel::<AnyFuture>();
  join(
    multi_task_concurrency_main(move |fut| {
      sender.send(Box::new(fut))
    }),
    concurrently(
      || async {
        receiver.recv().await;
      },
      |fut| async {
        fut.await;
      },
    ),
  )
  .await;
}
```

注意，反方向的转换是不可能的！使用任务内并发时，可以从父栈帧借用。所以，把它#emph[限制]为只允许 `'static` 的 future 进入通道，并没有问题。在某种意义上，在上面的例子中，我们把 future 沿着栈往上返回，这就解释了为什么它不能借用我们栈帧中的局部变量。

而使用多任务并发时，#emph[一开始]就是 static 的 future。要让它们借用任何栈上的数据，就需要 unsafe。

还请注意，上面这组运算符 `join`、`join_all`、`concurrently` 与并行性#emph[正交]。与这些运算符并列，可以有带 `Send` 约束的 `pjoin`、`pjoin_all` 和 `pconcurrently`，这样就可以混合搭配并行的并发与单核的并发。

== 如果栈是一棵树，有什么区别吗？

对于把西瓜当作语言层面的运算符，一种可能的反对意见是，它似乎通不过零成本抽象的检验。它#emph[可以]启动无界数目的 future，而这些 future 必须存储在#emph[某处]。所以，我们有了一个需要动态内存分配的语言运算符，对任何系统程序设计语言来说，这都是大忌。

我认为这#emph[确实]有些道理，而且道理不小，但我想我也许可以耍赖过关。

考虑递归。递归#emph[也]可以（在栈上）分配任意数量的内存，但人们认为这没问题（我#emph[也]会同意，认为无界递归没问题其实是有问题的，但在这次讨论的范围内，我会当伪君子，忽略自己的这个看法）。

而这里的情形本质上相同：我们想要分配任意多个（async）栈帧，排列成一棵树。“在堆上”做很容易，但我们在这里不喜欢堆。幸好，我相信有一种编译方案（向 #link("https://www.abubalay.com")[\@rpjohnst] 致敬，这位作者用不同的措辞耐心地向我解释了五遍），能以差不多与普通调用栈同样的效率来实现它。

这个想法是，我们会有#emph[两个]栈：一个同步的，一个 async 的。具体说来：

- 对每个同步函数，照常编译，使用单个栈。
- async 函数得到#emph[两个]栈指针。所以，我们占用 `sp` 和另一个寄存器（姑且叫做 `asp`）。
- 如果 async 函数调用同步函数，就把被调用者的帧压入 `sp`。关键在于，由于同步函数只能调用其他同步函数，被调用者不需要知道 `asp` 的值。
- 如果 async 函数调用另一个 async 函数，就把帧（具体地说，是其中“跨越 await 点存活的变量”那一部分）压入 `asp`。
- 这个 async 栈是分段的。所以，对 async 函数调用，还要检查“栈够用吗？”，如果不够，就分配新的段，并通过帧指针把各段链接起来。
- “分配新的段”并不意味着真的去调用 malloc。而是有一块固定大小的连续内存，（比如说）8 MB，所有 async 帧都从中分配。
- 如果 async 栈用完了，就以与乏味的同步栈溢出差不多相同的方式崩溃。

虽然这#emph[看起来]就像 Go 风格的分段栈，但我认为这种方案的效率要高得多（警告：我一般有自信满满地谈论自己所知甚少的事情的倾向，而这是极端的情形。如果某位 Go 编译器工程师不同意我的看法，多半是我错了！）。

主要的区别是，同步函数与 async 函数的区分保持在类型系统中。同步函数#emph[没有]任何改变，所以遵守了“不为不用的东西付出代价”的原则。这与 Go 不同：我相信 Go 一般不能知道某个特定的函数是否会让出（即它（间接）调用的任何函数是否会让出），所以必须保守地在各处插入栈检查。

其次，连 async 栈帧也不必存储#emph[一切]，而只需存储跨越 await 存活的东西。发生在两个 await 之间的一切，都可以放到普通的栈上。

除此之外，async 函数仍然可以作积极的内联展开。所以，只有动态派发的 async 调用，才需要真正地作 async 调用（和栈增长检查）！

此外，future trait 可以有某种 `size_hint` 方法，返回栈大小的下界和上界。类型抹去为 `dyn Future` 的完全具体的 future 会返回确切的量 `(a, Some(a))`。调用者#emph[必须]分配至少 `a` 字节的 async 栈。被调用者利用这个契约来省去栈检查。只有当类型抹去的具体 future #emph[自己]又调用某个动态派发的东西时，才会返回未知的界 `(a, None)`。所以，只有动态派发的调用才需要作栈增长检查，而与由于不能内联展开而错过优化的代价相比，这个代价似乎微不足道。

合起来看，感觉这加起来足够便宜，可以直接叫它“async 栈分配”。

我想今天就这些了？总结一下：

- 多任务与任务内的区分，大体上与并行性的问题正交。
- 我认为，它与#emph[及早的] future 和#emph[惰性的] future 之间的区分是同一个区分。
- 特别是，对运行时才确定数目的任务内并发，没有原则性的障碍。
- 但我们确实缺少好用的 `FuturesUnordered`。`concurrently` 运算符/函数，感觉就像垂得足够低、伸手可得的西瓜。
- 一个小麻烦是，西瓜需要动态分配，但看起来我们可以彻底颠覆用于 future 的编译策略，实现应当相当快的 async 分段栈，并且#emph[还]免费得到漂亮的动态派发的（以及递归的）async 函数？

#divider

哈哈，开玩笑的！附赠内容！这真应当是一篇单独的博客文章，但它有些沾边，所以就放在这里：

== 对偶的应用

到目前为止，我们专注于 `join`，这个运算符接受两个 future，并发地“运行”它们，并把两个结果作为对返回。但还有第二个、对偶的运算符：

```rust
async fn race<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> Either<F1::Output, F2::Output>
where
  F1: Future,
  F2: Future,
```

与 `join` 一样，`race` 并发地运行两个 future。与 `join` 不同，它只返回一个结果，即先到的那个。这个运算符是更一般的 `select` 设施的基础。

虽然 `race` 与 `join` 对偶，但我不认为它同样基本。可以有两个对偶的东西，其中一个在基中，另一个是派生的。例如，两个集合的并 `A ∪ B` 是集合，这是集合论的公理。虽然集合的交 `A ∩ B` 与并对偶，但交的存在#emph[不是]公理。交是用分离公理来定义的：

```
A ∩ B := {x ∈ A : x ∈ B}
```

#display[命题 131.7.1：`race` 可以用 `join` 来定义]

`race` 运算符比看起来更棘手。没错，它返回先完成的 future 的结果，但另一个会怎样？它遭到取消。Rust “免费地”实现了这种取消，只要 drop 掉 future 就行，但这有局限。这正是使 `pjoin` 行不通的问题。

我假定，完全一般的取消是一种异步协议：

+ A #emph[请求]取消 B。
+ B 收到这个取消请求，并开始收尾。
+ A #emph[等待]，直到 B 已取消。

也就是说，取消不是“我把你取消”，而是“我请你停下，然后我合作地等待，直到你停下”。这非常抽象，但下面两个例子应当有助于使它具体。

+ A 是某个一般的异步任务，它把一些计算量大的工作卸载到 CPU 池。那项工作（B）#emph[没有]检查取消标志。所以，如果取消 A，它无法真正地停止 B，这意味着违反了结构化并发。

+ A 在进行异步 IO。具体地说，A 用 `io_uring` 从套接字读取数据。A 拥有一个缓冲区，并通过 `io_uring` 把指向它的指针传给内核，作为 `read` 系统调用的目标缓冲区。在取消 A 的过程中，内核向这个缓冲区写入数据。如果 A 不等到内核完成，缓冲区的内存就可能得到重用，内核就会破坏一些不相关的数据。

这些例子有些不令人满意：前者很哲学（谁需要结构化并发？），后者很冷僻（2024 年谁会用 `io_uring`？）。但两者可以结合为相当平凡而糟糕的东西：

与第一个例子一样，一个 async 任务把一些工作提交给 CPU 池。但这次的工作非常具体：计算 A 所拥有的消息的密码学校验和。#emph[因为]这是密码学，它会是某个超级优化的 SIMD 循环，绝对不会为检查某种 `cancelled` 标志留有余地。循环必须运行到完成，或者至少运行到安全点。而且，因为循环对 A 所拥有的数据计算校验和，我们不能在循环退出之前销毁 A，否则它会读取垃圾内存！

而#emph[这个]例子就是为什么

```rust
async fn pjoin<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> (F1::Output, F2::Output)
where
  F1: Future + Send,
  F1::Output:  Send,
  F2: Future + Send,
  F2::Output:  Send,
```

在 Rust 中不可能存在：如果 `fut1` 运行在与 `pjoin` 的 future 不同的线程上，那么，如果最后取消了 `pjoin`，`fut1` 就会指向垃圾。可以有

```rust
async fn pjoin<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> (F1::Output, F2::Output)
where
  F1: Future + Send + 'static,
  F1::Output:  Send + 'static,
  F2: Future + Send + 'static,
  F2::Output:  Send + 'static,
```

但这去掉了任务内风格 API 的一大好处，即能够直接借用数据。

所以，完全一般的取消应当是合作式的。假设它由某种取消令牌的 API 来驱动：

```rust
impl CancellationSource {
  fn request_cancellation(&self) { ... }
  async fn await_cancellation(self) { ...  }

  async fn cancel(self) {
    self.request_cancellation();
    self.await_cancellation().await;
  }

  fn new_token(&self) -> CancellationToken { ... }
}

impl CancellationToken {
  fn is_cancelled(&self) -> bool { ... }
  fn on_cancelled(&self, callback: impl FnOnce()) { ... }
}
```

注意，取消是否为合作式，与是否显式地传递取消令牌，这两个问题是#emph[正交]的！令牌也可以隐式地传递（合作式的、隐式的取消，正是 Python 的 trio 的做法，不过它们没有真正地把合作式的部分（shield 之类的东西）写成文档）。

有了它，就可以编写自己的 `race` 了：创建一个取消作用域，然后对修改过的 future 作 #emph[join]，其中每一个在完成时都会取消另一个：

```rust
fn race<U, V>(
  fut1: impl async FnOnce(&CancellationToken) -> U,
  fut2: impl async FnOnce(&CancellationToken) -> V,
) -> Either<U, V> {
  let source = CancellationSource::new();
  let token = source.new_token();
  let u_or_v = join(
    async {
      let u = fut1(&token).await;
      if token.is_cancelled() {
        return None;
      }
      source.cancel();
      Some(u)
    },
    async {
      let v = fut2(&token).await;
      if token.is_cancelled() {
        return None;
      }
      source.cancel();
      Some(v)
    },
  )
  .await;
  match u_or_v {
    (Some(u), None) => Left(u),
    (None, Some(v)) => Right(v),
    _ => unreachable!(),
  }
}
```

换句话说，`race` 不过是合作式取消的 `join`！

今天真的到此为止了，生命万岁！
