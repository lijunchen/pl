#import "../common.typ": *

= 两个美丽的 Rust 程序 <matklad-two-beautiful-programs>

#note[原文：#link("https://matklad.github.io/2020/07/15/two-beautiful-programs.html")[Two Beautiful Rust Programs]，2020 年 7 月 15 日发布。]

这是为 #link("https://www.rust-lang.org/")[Rust] 程序设计语言写的一则简短广告，面向有经验的 C++ 开发者。既然是广告，它就只负责吊胃口，细则请参阅其他资料。

== 第一个程序

```rust
fn main() {
  let mut xs = vec![1, 2, 3];
  let x: &i32 = &xs[0];
  xs.push(92);
  println!("{}", *x);
}
```

这个程序创建一个 32 位整数的向量（`std::vector<int32_t>`），取得对第一个元素的引用 `x`，再往向量中追加一个数，然后使用 `x`。这个程序是错的：扩展向量可能使指向元素的引用失效，`*x` 就可能解引用一个悬空指针。

这个程序的美，在于它编译不过：

```
error[E0502]: cannot borrow xs as mutable
    because it is also borrowed as immutable
 --> src/main.rs:4:5

     let x: &i32 = &xs[0];
                    -- immutable borrow occurs here
     xs.push(92);
     ^^^^^^^^^^^ mutable borrow occurs here
     println!(x);
              - immutable borrow later used here
```

Rust 编译器跟踪每一份数据的别名状态，禁止修改可能有别名的数据。在这个例子中，`x` 和 `xs` 都是向量堆存储中第一个整数的别名。

Rust 不允许你做蠢事。

== 第二个程序

```rust
use std::sync::{Mutex, MutexGuard};

fn main() {
  let mut counter = Mutex::new(0);

  std::thread::scope(|s| {
    for _ in 0..10 {
      s.spawn(|| {
        for _ in 0..10 {
          let mut guard: MutexGuard<i32> =
            counter.lock().unwrap();
          *guard += 1;
        }
      });
    }
  });

  let total: &mut i32 = counter.get_mut().unwrap();
  println!("total = {}", *total)
}
```

这个程序创建一个由互斥锁保护的整数计数器，启动 10 个线程，每个线程把计数器加一 10 次，最后打印总数。

`counter` 变量存在于栈上，指向这份栈上数据的指针与其他线程共享。线程要加一，就得给互斥锁加锁。而打印总数时，读取计数器则绕过了互斥锁，没有任何同步。

这个程序的美在于，它的正确性依赖于几点微妙的推理，而每一点都由编译器检查：

+ 子线程不会逃出 `main` 函数，因此可以从它的栈上读取 `counter`。
+ 子线程只通过互斥锁访问 `counter`。
+ 当我们不经互斥锁从 `counter` 中读出 `total` 时，子线程已经终止。

只要违反其中任何一条约束，编译器就会拒绝这段代码。不需要为了防止内存在你脚下遭到释放，而防御性地使用 `std::shared_ptr`。

Rust 允许你做危险的、聪明的、快速的事，而不必担心引入未定义行为。

如果你喜欢所看到的，我推荐两本深入了解 Rust 的书：

- #link("https://doc.rust-lang.org/book/")[The Rust Programming Language]
- #link("https://www.oreilly.com/library/view/programming-rust/9781491927274/")[Programming Rust]
