#import "../common.typ": *

= UNIX 结构化并发 <matklad-unix-structured-concurrency>

#note[原文：#link("https://matklad.github.io/2023/10/11/unix-structured-concurrency.html")[UNIX Structured Concurrency]，2023 年 10 月 11 日发布。]

一篇短文，讲 UNIX 系统编程中一种特定的结构化并发模式。

== 模式

#boxed[
如果有父进程和子进程，并希望确保在父进程停止时，子进程也停止，可以考虑在子进程中用“stdin 已关闭”作为退出条件。
]

也就是说，在（由你控制的）子进程中，对 `stdin` 作阻塞的读取，如果读取返回零个字节，就立即退出。

下面是这个模式的一个例子，来自我的一个业余 hack：

```rust
fn main() -> anyhow::Result<()> {
  let args = Args::parse()?;

  let token = CancellationToken::new();
  let _guard = token.clone().drop_guard();
  let _watchdog_thread = std::thread::spawn({
    let token = token.clone();
    move || run_watchdog(token)
  });

  let tcp_socket = TcpListener::bind(args.addr.sock)?;
  let udp_socket = UdpSocket::bind(args.addr.sock)?;
  println!("listening on {}", args.addr.sock);
  run(args, &token, tcp_socket, udp_socket)
}

fn run_watchdog(token: CancellationToken) {
  let _guard = token.drop_guard();
  let stdin = std::io::stdin();
  let mut stdin = stdin.lock();
  let mut buf = [0];
  let n = stdin.read(&mut buf).unwrap();
  if n != 0 {
    panic!("unexpected input");
  }
}
```

== 背景

这里有两份背景读物：

一份是 njs 的著名#strike[长篇小说，作者列夫·托尔斯泰]博客文章：

#link("https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/")

另一份不那么著名、但同样经典的，是 duct.py 的 gotchas.md：

#link("https://github.com/oconnor663/duct.py/blob/master/gotchas.md#killing-grandchild-processes")

人们常常希望启动一个进程，并确保在父进程退出时，子进程也遭到终止。这#emph[不能]用等价于下面这样的模式来实现：

```
try {
    process = spawn(...)
} finally {
    _ = process.kill()
}
```

父进程本身可能会突然遭到终止，而在这种情形下，finally 块 / 析构函数 / atexit 钩子都不会运行。

这个模式的天然栖息地是集成测试，在那里往往要大量地启动外部进程，并预期偶尔会有突然的崩溃。

可惜，据我所知，UNIX 没有提供简单的机制，来这样把两个进程的生命周期绑定在一起。有进程组机制，但它只有一层深，而且大多留给 shell 使用。有#strike[docker] cgroups，但那是 Linux 特有的机制，各种语言的跨平台标准库通常不公开它。

诀窍是用关闭的 stdin 作为退出的信号，因为所有平台都同样支持它，它不需要多少代码，而且大多数时候都差不多能做对。

这种模式的缺点是：

- 它需要子进程合作（必须控制子进程的代码，才能注入退出逻辑）
- 它多少需要父进程合作：虽然在标准输入遇到 EOF 时退出，大多数时候都是正确的，但也有例外。例如，从 `/dev/null` 读取会返回 0（而不是阻塞），而守护进程的 stdin 常常设为 `/dev/null`。可惜，没有 #display[`/dev/reads-and-writes-block-forever`]
- 它其实不是结构化的。理想情况下，父进程的退出应当阻塞到所有后代都退出，但在这种模式中并非如此。尽管如此，对测试中的清理来说，它已足够好！

#strong[更新（2026-04-01）：]我今天得知，在 Linux 和 MacOS 上，可以直接对父进程的退出作出反应，见 qemu 的这个实现：#display[#link("https://github.com/qemu/qemu/blob/v10.2.2/system/exit-with-parent.c")[`exit-with-parent.c`]]
