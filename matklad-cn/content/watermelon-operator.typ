#import "../common.typ": *

= 西瓜运算符 <matklad-watermelon-operator>

#note[原文：#link("https://matklad.github.io/2024/09/24/watermelon-operator.html")[The Watermelon Operator]，2024 年 9 月 24 日发布。]

有两篇极其出色的文章，#display[#link("https://without.boats/blog/let-futures-be-futures")] 和 #display[#link("https://without.boats/blog/futures-unordered")，]作者 withoutboats 在其中提出了“多任务”并发与“任务内”并发的概念。我想重新审视这种区分：我同意，这里确实有不同类别的并发模式，但我不太满意这样划分设计空间。大多数例子会使用类似 Rust 的语法，但我更感兴趣的是与语言无关的模式，而不是 Rust 的 async 具体实现。

== 两个例子

让我们用一个有些抽象的例子来介绍这两种并发。要处理 `Request`，先作一些计算，然后把结果写入数据库和缓存。注意，写缓存和写数据库可以并发进行。大致是这样：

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

这是多任务并发的风格：启动两个任务，分别更新数据库和缓存。同一段代码，用任务内的风格来写，则是对 future 使用 join 函数：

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

多任务并发使用 `spawn`，它接受一个 future，启动一个独立于父任务执行的任务。

任务内并发使用 `join`，它接受一对 future，把它们作为当前任务的一部分并发执行。

但两者#emph[真正的]区别是什么？

== 不在于并行性

一种可能是并行性：使用 `spawn`，任务不仅可以并发，还可以在不同的 CPU 核上真正并行地运行。`join` 则限定在主任务所在的线程上。但我认为，抽象地看，这不太对，它更多是具体的 Rust API 造成的。#emph[确实有]只在当前线程上 spawn 的执行器。至于让 `join` 并行地轮询各个 future，在 Rust 中虽然不太可能，但我#emph[认为]这只是现有 API 的设计造成的（future 不能拒绝同步的取消）。换句话说，我认为，理论上可以实现一个 async 运行时，同时提供以下所有函数：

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

为了把水搅得更浑，让我们用 TypeScript 重写这个例子：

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

再用 Rust 的 rayon 库来写：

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

这些例子是多任务，还是任务内？在我看来，TypeScript 的例子是多任务的：虽然语法上接近 `join().async`，但两个更新的 promise 独立于父任务运行。如果忘了调用 `Promise.all`，缓存和数据库仍会更新（但很可能是在向用户返回响应#emph[之后]）！相比之下，rayon 感觉是任务内的：虽然闭包可能会窃取到别的线程上去运行，但它们不会“逃出”外围的 `process` 调用。

== await 还是不 await？

让我们把 JS 的例子和 join 的例子放在一起细看：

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

JavaScript 版本我重写了一下，使它在语法上与 Rust 版本同构。区别在于语义：JavaScript 的 promise 是及早的，一创建就开始执行，而 Rust 的 future 是惰性的，在轮询之前什么也不做。我认为，#emph[这]才是根本的区别，即“future”是惰性的还是及早的（`thread::spawn` 是及早的“future”，而 `rayon::join` 是惰性的）。

而且，惰性的语义似乎要优雅得多！下面这段代码

```rust
join(
  update_db(db, response),
  update_cache(cache, response),
).await;
```

的美妙之处，在于它就像莫里哀笔下的散文#footnote[译注　在莫里哀的《贵人迷》中，主人公得知自己说了一辈子散文而不自知。]：这就是结构化并发，却没有 bundle、nursery、scope 和其他怪异的 API。

即使在动态类型的语言中，它的运行时语义也更好。在 JavaScript 中，忘记 await 是很常见的问题，而且非常难以发现：没有 await，代码仍然能用，只是#emph[有时]会错（如果异步操作没有像平常那样快完成）。想象一下，如果 JS 的 promise 是惰性的，那么忘记 `await` 就会#emph[每次]都出错，也就没那么迫切地需要用静态 lint 来检查遗漏的 await。

不妨与 Erlang 对空值的处理比较一下：在典型的动态类型语言中，部分函数可以返回值 `T` 或 `None`，而 Erlang 的约定是返回 `{ok, T}` 或 `none`。也就是说，即使值不为空，调用处也#emph[不得不]拆包，不可能写出“只要 `T` 不为空就碰巧能用”的代码。

当然，在 Rust 中，惰性 future 最大的好处是，可以直接借用外围作用域中的数据。

但是，多任务并发与任务内并发之间，似乎还有一个区别。

== 一、二、N 以及更多

withoutboats 说：

#quote(block: true)[
第一个局限是，用任务内并发，并发的数目只能是静态的。也就是说，不能用任务内并发来 join（或 select 等）任意多个 future：数目必须在编译时固定下来。
]

也就是说，可以写 #display[`join(a, b).await`，]可以写

```rust
join(
  join(a, b)
  c,
).await
```

而且借助一些宏，甚至可以写

```rust
join!(a, b, c, d, e, f).await;
```

但不能写 #display[`join(xs...).await`。]

我认为这不正确，理由有两个，一个平凡，一个有意思。

平凡的理由是，有 `join_all`，它接受一个 future 的切片，直接把 `join` 推广到任意多个 future，数目在运行时才确定。

但 `join_all` 仍然不能表达这样的情形：事先不知道 future 的数目，已经 spawn 了一些工作，后来才发现还需要再 spawn 一些。

用 `FuturesUnordered` 倒是勉强可以表达，但那个 API 令人作呕。你看，连它的名字都在尖叫“不要用我！”。

但我确实认为，这只是 API 不够理想，这种模式其实可以用任务内并发的风格很好地表达出来。

让我们仔细看看基本情形，即 `join`！

== 异步的分号

小节标题已经有点剧透了。`join` 运算符#emph[就是] `async ;`。分号是顺序组合的运算符：#display[`A; B`]

先运行 `A`，再运行 `B`。

而 `join` 是并发组合：#display[`join(A, B)`]

并发地运行 `A` 和 `B`。

`join` 和 `;` 有同样的问题：它们只能组合有限个东西。

但正因如此，顺序组合才有别的运算符！如果知道需要运行多少个东西，可以使用计数的 `for` 循环。而 `join_all` 就相当于计数的 for 循环！

如果事先#emph[不]知道何时停止，就使用 `while`。而我们所缺少的正是这个：没有并发版的 `while` 运算符。

要注意，我们要找的#emph[不是] async for：

```rust
async for x in iter {
  process(x).await;
}
```

在这里，虽然一次循环迭代的内部可能有一些并发，但各次迭代是依次运行的。第一次结束之后，第二次才开始。画出来像一条螺旋线，从侧面看，就是一个圈：

#pic(image("figures/watermelon-operator-92a9c1dd-1f94-4fac-9e11-5f0c54e6e10e.jpg", alt: ""))

我们想要的，则是并发地运行循环体的#emph[许多]副本，就像这样：

#pic(image("figures/watermelon-operator-7149b6e8-2d99-4837-911b-36fbee80134a.jpg", alt: ""))

形状像纺锤，有许多并发的线，从侧面看像车轮的辐条。或者，如果你#emph[实在]想不出合适的比喻：

== 西瓜运算符

嗯，我知道自己刚刚还取笑过 `FuturesUnordered` 这个不幸的名字，但这里想要的构造，我实在找不到合适的名字。所以，我就乏味地用 `concurrently` 作关键字，它太长了，但我会把它叫做“西瓜运算符”。西瓜上的条纹，就像这个运算符所创建的一条条独立的执行线：

#pic(image("figures/watermelon-operator-f0760a4a-03ba-45a5-bc26-e9156e28c5c9.jpg", alt: "维基百科上的西瓜"))

如果你在编写 TCP 服务器，接受连接的循环可以这样写：

```rust
concurrently let Some(socket) = listener.accept().await in {
  handle_connection(socket).await;
}.await
```

它循环运行 accept，对每个接受的套接字，并发地运行 `handle_connection`。监听器中有多少个就绪的套接字，就有多少个并发的 `handle_connection` 调用！

再来限制并发连接的最大数目，以提供背压：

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

大意应当（但愿）清楚了：

- 在这个并发循环的“头部”，先获取信号量的许可，再取得套接字。
- 把套接字和许可都传给循环体。
- 循环体在结束时释放许可。
- “头部”与各个循环体并发，自己则循环运行，而它的速度受限于可用的许可与就绪的连接，以较少者为准。

为了更具体，把它写成库函数：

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

我认为，有了这些“原始”操作，差不多一切都可以用任务内并发的风格来表达。

特别是，可以这样来实现多任务并发！为此，写一个通用的西瓜运算符，传给循环体的 `T` 是 #display[`Box<dyn Future<Output=()>>`，]而循环体只是运行这个 future：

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

注意，反过来转换是不可能的！使用任务内并发，可以从父栈帧借用数据，所以，要#emph[限制]它，只允许 `'static` 的 future 进入通道，没有问题。在某种意义上，上面的例子把 future 沿着栈往上返回，所以它不能借用我们栈帧中的局部变量。

而使用多任务并发，future #emph[一开始]就是 static 的。要让它们借用栈上的数据，就需要 unsafe。

还请注意，上面这组运算符 `join`、`join_all`、`concurrently`，与并行性#emph[正交]。除了它们，还可以有带 `Send` 约束的 `pjoin`、`pjoin_all` 和 `pconcurrently`，这样，并行的并发与单核的并发就可以任意搭配。

== 如果栈是一棵树，有什么区别吗？

把西瓜当作语言层面的运算符，可能有人会反对，说它似乎通不过零成本抽象的检验。它#emph[可以]启动任意多个 future，而这些 future 必须存储在#emph[某处]。于是，语言中就有了一个需要动态内存分配的运算符，对任何系统程序设计语言来说，这都是大忌。

我认为这话#emph[确实]有道理，而且道理不小，但我也许可以耍赖蒙混过去。

想想递归。递归#emph[也]可以（在栈上）分配任意多的内存，但人们认为这没问题（人们认为无界递归没问题，这件事本身其实有问题，我#emph[也]同意，但在这次讨论中，我就当一回伪君子，不提这个看法了）。

而这里的情形本质上相同：要分配任意多个（async）栈帧，排列成一棵树。“在堆上”做很容易，但我们在这里不喜欢堆。幸好，我相信有一种编译方案，能以与普通调用栈差不多的效率来实现它（向 #link("https://www.abubalay.com")[\@rpjohnst] 致敬，这位作者换了五种说法，耐心地向我解释了五遍）。

想法是，使用#emph[两个]栈：一个同步的，一个 async 的。具体说来：

- 同步函数照常编译，只用一个栈。
- async 函数有#emph[两个]栈指针。所以，除了 `sp`，还要占用另一个寄存器（姑且叫做 `asp`）。
- 如果 async 函数调用同步函数，被调用者的帧就压入 `sp`。关键在于，由于同步函数只能调用同步函数，被调用者不需要知道 `asp` 的值。
- 如果 async 函数调用另一个 async 函数，帧（具体地说，是其中“跨越 await 点存活的变量”那一部分）就压入 `asp`。
- 这个 async 栈是分段的。所以，调用 async 函数时，还要检查“栈够用吗？”，如果不够，就分配新的段，再用帧指针把各段链接起来。
- “分配新的段”，并不是真的去调用 malloc，而是有一块固定大小的连续内存，（比如说）8 MB，所有 async 帧都从中分配。
- 如果 async 栈用完了，就像乏味的同步栈溢出一样崩溃。

这#emph[看起来]就像 Go 风格的分段栈，但我认为，这种方案的效率要高得多（警告：我总是容易自信满满地谈论自己不太懂的事，而这一次尤其严重。如果某位 Go 编译器工程师不同意我的看法，多半是我错了！）。

主要的区别是，同步函数与 async 函数的区分，一直保留在类型系统中。同步函数#emph[没有]任何改变，所以遵守了“用不到的东西，就不必付出代价”的原则。Go 则不同：我相信，它一般不可能知道某个函数是否会让出（即它（间接）调用的函数中有没有会让出的），所以只好保守地到处插入栈检查。

其次，就连 async 栈帧，也不必存储#emph[一切]，只需存储跨越 await 存活的东西。两个 await 之间的一切，都可以放到普通的栈上。

再次，async 函数仍然可以积极地内联展开。所以，只有动态分派的 async 调用，才需要真正地作 async 调用（以及检查栈是否需要增长）！

此外，future trait 可以有某种 `size_hint` 方法，返回栈大小的下界和上界。如果一个完全具体的 future 类型擦除为 `dyn Future`，它就返回确切的大小 `(a, Some(a))`。调用者#emph[必须]至少分配 `a` 字节的 async 栈，被调用者则可以凭这个契约省去栈检查。只有当这个类型擦除的具体 future #emph[自己]又动态分派地调用别的东西时，才会返回未知的界 `(a, None)`。所以，只有动态分派的调用才需要检查栈，这个代价，与因不能内联展开而错过优化的代价相比，似乎微不足道。

总的说来，感觉已经足够便宜，可以直接叫它“async 栈分配”。

今天大概就到这里了？总结一下：

- 多任务与任务内的区分，大体上与是否并行无关。
- 我认为，这个区分，就是#emph[及早的] future 与#emph[惰性的] future 之间的区分。
- 特别是，任务内并发的数目完全可以在运行时才确定，原则上没有障碍。
- 但我们确实缺少一个好用的 `FuturesUnordered`。`concurrently` 运算符/函数，感觉就像一只垂得足够低的西瓜，伸手可得。
- 一个小麻烦是，西瓜需要动态分配，但看起来我们可以彻底改掉 future 的编译策略，实现应当相当快的 async 分段栈，#emph[还]能免费得到漂亮的、动态分派的（以及递归的）async 函数？

#divider

哈哈，开玩笑的！附赠内容！这真应当单独写一篇，但多少有些关系，所以就放在这里：

== 对偶的应用

到目前为止，我们只谈了 `join`，这个运算符接受两个 future，并发地“运行”它们，把两个结果作为一对返回。但还有第二个运算符，与它对偶：

```rust
async fn race<F1, F2>(
  fut1: F1,
  fut2: F2,
) -> Either<F1::Output, F2::Output>
where
  F1: Future,
  F2: Future,
```

与 `join` 一样，`race` 并发地运行两个 future。与 `join` 不同，它只返回一个结果，即先到的那个。更一般的 `select` 就以它为基础。

虽然 `race` 与 `join` 对偶，但我认为它没有那么基本。两个东西可以对偶，却一个是基本的，另一个是派生的。例如，两个集合的并 `A ∪ B` 是集合，这是集合论的公理。交 `A ∩ B` 虽然与并对偶，但它的存在#emph[不是]公理，而是用分离公理来定义的：

```
A ∩ B := {x ∈ A : x ∈ B}
```

#display[命题 131.7.1：`race` 可以用 `join` 来定义]

`race` 运算符比看起来更棘手。没错，它返回先完成的那个 future 的结果，但另一个会怎样？会取消。Rust “免费地”实现了这种取消，只要 drop 掉 future 就行，但这有局限。`pjoin` 之所以行不通，正是因为这个问题。

我主张，完全一般的取消，是一种异步协议：

+ A #emph[请求]取消 B。
+ B 收到这个取消请求，并开始收尾。
+ A #emph[等待]，直到 B 取消完毕。

也就是说，取消不是“我把你取消”，而是“我请你停下，然后配合你，等到你停下”。这非常抽象，但下面两个例子应当有助于理解。

+ A 是某个异步任务，它把一些计算量大的工作交给 CPU 池。那项工作（B）#emph[没有]检查取消标志。所以，如果取消 A，它并不能真的让 B 停下，这就违反了结构化并发。

+ A 在作异步 IO。具体地说，A 用 `io_uring` 从套接字读取数据。A 拥有一个缓冲区，把指向它的指针通过 `io_uring` 传给内核，作为 `read` 系统调用的目标缓冲区。就在取消 A 的过程中，内核向这个缓冲区写入数据。如果 A 不等到内核写完，这块内存可能已经挪作他用，内核就会破坏不相干的数据。

这些例子都不太令人满意：前者太哲学（谁需要结构化并发？），后者太冷僻（2024 年谁会用 `io_uring`？）。但两者结合起来，就得到一个相当平常而又糟糕的情形：

与第一个例子一样，一个 async 任务把一些工作交给 CPU 池。但这次的工作非常具体：有一条消息归 A 所有，要计算它的密码学校验和。#emph[因为]这是密码学，它会是某个极度优化的 SIMD 循环，绝对不会留有余地去检查什么 `cancelled` 标志。循环必须运行到完成，或者至少运行到安全点。而且，因为循环所计算的数据归 A 所有，在循环退出之前，我们不能销毁 A，否则它读到的就是垃圾内存！

正是由于#emph[这个]例子，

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

在 Rust 中不可能存在：如果 `fut1` 与 `pjoin` 的 future 运行在不同的线程上，那么一旦 `pjoin` 取消，`fut1` 就会指向垃圾。可以有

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

但这样一来，任务内风格 API 的一大好处，即能够直接借用数据，就没有了。

所以，完全一般的取消，应当是合作式的。假设它由某种取消令牌的 API 来驱动：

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

注意，取消是不是合作式的，与要不要显式地传递取消令牌，这两个问题是#emph[正交]的！令牌也可以隐式地传递（Python 的 trio 就是这样做的，取消是合作式的、隐式的，不过文档中没有好好讲合作式的那一部分（shield 之类的东西））。

有了它，就可以编写自己的 `race` 了：创建一个取消作用域，再 #emph[join] 两个稍加修改的 future，每一个完成时都会取消另一个：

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
