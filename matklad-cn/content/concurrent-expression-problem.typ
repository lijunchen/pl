#import "../common.typ": *

= 并发的表达式问题 <matklad-concurrent-expression-problem>

#note[原文：#link("https://matklad.github.io/2021/04/26/concurrent-expression-problem.html")[Concurrent Expression Problem]，2021 年 4 月 26 日发布。]

我在设计并发代码时颇感吃力。在本文中，我想分享一个模型问题，它体现了其中的一些难处。它让人想起著名的表达式问题，因为这里也有一个二维的设计网格，在一个维度上有所得，就会在另一个维度上有所失。如果你想重温一下表达式问题（理解本文并不需要），可以看看#link("https://www.tedinski.com/2018/02/27/the-expression-problem.html")[这篇文章]。它不是权威之作，但我喜欢它。

闲话少说，并发的表达式问题就是：

#boxed[
定义一组并发活动，它们操作共享的可变状态，而这个状态带有不变式；并且，添加新的活动、添加新的不变式，都要很容易。
]

这个表述是否恰当，我不太确定，总觉得为了往表达式问题上靠，说得有点勉强。后面的解释更重要。

我认为，上述系统有两种写法。第一种是，为每个并发活动使用单独的线程 / goroutine / 异步任务，并在访问共享状态时作某种同步。另一种是，编写显式的状态机 / actor 循环，接收下一个事件并处理它。

在第一种方案中，添加新的活动很容易，只要顺着往下写代码，也许在各处加上几个 `.await`。在第二种方案中，很容易检查不变式并作出反应，因为只有一个地方会修改状态。

来看一个具体的例子。我们用伪代码来写，假想的语言具有协作式并发和显式的让出点（类似带有 async/await 的 Python）。

状态是两个计数器。一个活动每秒把第一个计数器减一，另一个活动对另一个计数器做同样的事。当#emph[两个]计数器都归零时，我们想打印一些东西。

第一种做法大致是这样：

```rust
struct State { c1: u32, c2: u32 }

async fn act1(state: State) {
  while state.c1 > 0 {
    sleep(1).await;
    state.c1 -= 1;
    if state.c1 == 0 && state.c2 == 0 {
      print("both are zero")
    }
  }
}

async fn act2(state: State) {
  while state.c2 > 0 {
    sleep(1).await;
    state.c2 -= 1;
    if state.c1 == 0 && state.c2 == 0 {
      print("both are zero")
    }
  }
}
```

第二种则是这样：

```rust
async fn run(state: State) {
  loop {
    let event = next_event().await;
    match event {
      Event::Dec1 => {
        state.c1 -= 1;
        if state.c1 > 0 {
          send_event_with_delay(Event::Dec1, 1)
        }
      }
      Event::Dec2 => {
        state.c2 -= 1;
        if state.c2 > 0 {
          send_event_with_delay(Event::Dec2, 1)
        }
      }
    }
    if state.c1 == 0 && state.c2 == 0 {
      print("both are zero")
    }
  }
}
```

在第一种写法中，有哪些并发活动，要容易看出得多。在第二种写法中，总体状态怎样演化，则更加清楚。

第二种做法还给你更多的控制权：如果有几个事件同时就绪，可以按优先级处理（通常应当让写入优先于读取）。在循环的开头和结尾加上一些日志，就能轻松收集慢事件和总体延迟的数据。但这种编程模型写起来、读起来都要难得多。如果你刚接触这份代码，不知道概念上有哪些活动，就很难只从代码中看出来。核心的问题在于，异步事件之间的因果联系，在代码中没有具体地体现出来：

```rust
match {
  Event::X => { do_x() },
  Event::Y => { do_y() },
}

// 与下面相比

async fn do_xy() {
  do_x().await;
  do_y().await;
}
```
