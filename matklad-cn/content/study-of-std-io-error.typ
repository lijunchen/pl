#import "../common.typ": *

= std::io::Error 研究 <matklad-study-of-std-io-error>

#note[原文：#link("https://matklad.github.io/2020/10/15/study-of-std-io-error.html")[Study of std::io::Error]，2020 年 10 月 15 日发布。]

在本文中，我们要剖析 Rust 标准库中 `std::io::Error` 类型的实现。所讨论的代码在这里：#link("https://github.com/rust-lang/rust/blob/5565241f65cf402c3dbcb55dd492f172c473d4ce/library/std/src/io/error.rs")[library/std/src/io/error.rs]。

你可以把本文当作以下任何一种来读：

+ 对标准库某一小部分的研究。
+ 一份高级错误管理指南。
+ 一个优美的 API 设计案例。

本文要求读者大致熟悉 Rust 的错误处理。

#divider

在设计与 `Result<T, E>` 一起使用的 `Error` 类型时，要问的主要问题是“这个错误会怎样使用？”。通常，下面两种情形必居其一。

- 错误由程序来处理。使用者会检查错误，所以需要在合理的程度上公开其内部结构。

- 错误向上传播，并显示给用户。除了 `fmt::Display`，使用者不会再检查错误，所以可以封装其内部结构。

注意，公开实现细节与封装实现细节之间存在张力。实现第一种情形时，一个常见的反模式是定义一个大杂烩枚举：

```rust
pub enum Error {
  Tokio(tokio::io::Error),
  ConnectionDiscovery {
    path: PathBuf,
    reason: String,
    stderr: String,
  },
  Deserialize {
    source: serde_json::Error,
    data: String,
  },
  ...,
  Generic(String),
}
```

这种做法有许多问题。

#emph[第一]，公开底层库的错误，会使它们成为你的公开 API 的一部分。依赖的 semver 主版本号一提升，你也得发布新的主版本。

#emph[第二]，它把所有的实现细节都固定死了。例如，如果你注意到 `ConnectionDiscovery` 很大，那么把这个变体装箱就会是破坏性的更改。

#emph[第三]，它通常表明存在更大的设计问题。大杂烩错误把互不相似的故障模式塞进一个类型。但是，如果故障模式千差万别，那么去处理它们多半就不合理！这表明，情况看起来更像第二种情形。

#boxed[
对于错误大杂烩症，有一个往往奏效的疗法，就是把错误推给调用者。

考虑这个例子：

```rust
fn my_function() -> Result<i32, MyError> {
  let thing = dep_function()?;
  ...
  Ok(92)
}
```

`my_function` 调用 `dep_function`，所以应当能把 `DepError` 转换成 `MyError`。更好的写法也许是这样：

```rust
fn my_function(thing: DepThing) -> Result<i32, MyError> {
  ...
  Ok(92)
}
```

在这个版本中，调用者被迫去调用 `dep_function` 并处理它的错误。这是以更多的打字换取更强的类型安全。现在，`MyError` 和 `DepError` 是不同的类型，调用者可以分别处理。如果 `DepError` 是 `MyError` 的一个变体，就需要在运行时作 `match`。

这个想法的极端版本是 #link("https://sans-io.readthedocs.io/")[sans-io] 编程。大多数错误来自 IO；如果把所有的 IO 都推给调用者，就能省掉大部分错误处理！
]

不管 `enum` 做法可能有多糟，它确实为第一种情形实现了最大程度的可检查性。

以传播为中心的第二种错误管理情形，通常用装箱的 trait 对象来处理。`Box<dyn std::error::Error>` 这样的类型，可以由任何具体的错误构造出来，可以通过 `Display` 打印，还仍然可以通过动态的向下转型有选择地公开底层错误。#link("https://lib.rs/crates/anyhow")[`anyhow`] crate 是这种风格的绝佳例子。

`std::io::Error` 的情形很有意思，因为它想兼具以上两者，而且还不止于此。

- 这是 `std`，所以封装和面向未来至关重要。
- 来自操作系统的 IO 错误往往是可以处理的（例如 `EWOULDBLOCK`）。
- 对系统程序设计语言来说，准确地公开底层的操作系统错误很重要。
- 未来可能出现的操作系统错误的集合是无界的。
- `io::Error` 也是一种通用词汇类型，应当能够表示一些不完全算是操作系统的错误。例如，Rust 的 `Path` 内部可以包含 `0` 字节，而 `open` 这样的路径，应当在作系统调用#emph[之前]就返回 `io::Error`。

`std::io::Error` 是这样的：

```rust
pub struct Error {
  repr: Repr,
}

enum Repr {
  Os(i32),
  Simple(ErrorKind),
  Custom(Box<Custom>),
}

struct Custom {
  kind: ErrorKind,
  error: Box<dyn error::Error + Send + Sync>,
}
```

首先要注意的是，它内部是一个枚举，但这是隐藏得很好的实现细节。为了能够检查和处理各种错误情形，另有一个单独的、公开的、没有字段的种类枚举：

```rust
#[derive(Clone, Copy)]
#[non_exhaustive]
pub enum ErrorKind {
  NotFound,
  PermissionDenied,
  Interrupted,
  ...
  Other,
}

impl Error {
  pub fn kind(&self) -> ErrorKind {
    match &self.repr {
      Repr::Os(code) => sys::decode_error_kind(*code),
      Repr::Custom(c) => c.kind,
      Repr::Simple(kind) => *kind,
    }
  }
}
```

虽然 `ErrorKind` 和 `Repr` 都是枚举，但公开 `ErrorKind` 远没有那么可怕。一个 `#[non_exhaustive]`、`Copy`、没有字段的枚举，其设计空间只有一个点：没有什么像样的替代方案，也没有兼容性隐患。

#emph[有些] `io::Error` 只是原始的操作系统错误码：

```rust
impl Error {
  pub fn from_raw_os_error(code: i32) -> Error {
    Error { repr: Repr::Os(code) }
  }
  pub fn raw_os_error(&self) -> Option<i32> {
    match self.repr {
      Repr::Os(i) => Some(i),
      Repr::Custom(..) => None,
      Repr::Simple(..) => None,
    }
  }
}
```

平台专用的 `sys::decode_error_kind` 函数负责把错误码映射到 `ErrorKind` 枚举。所有这些合在一起，意味着代码可以通过检查 `.kind()`，以跨平台的方式处理错误的类别。不过，如果需要以依赖于操作系统的方式处理某个非常具体的错误码，也是可以的。这个 API 精心地提供了方便的抽象，而没有把重要的低层细节抽象掉。

`std::io::Error` 也可以由 `ErrorKind` 构造：

```rust
impl From<ErrorKind> for Error {
  fn from(kind: ErrorKind) -> Error {
    Error { repr: Repr::Simple(kind) }
  }
}
```

这样，就能以跨平台的方式使用错误码风格的错误处理。如果你需要尽可能快的错误，这很方便。

最后，内部表示还有第三个变体，它是完全自定义的：

```rust
impl Error {
  pub fn new<E>(kind: ErrorKind, error: E) -> Error
  where
    E: Into<Box<dyn error::Error + Send + Sync>>,
  {
    Self::_new(kind, error.into())
  }

  fn _new(
    kind: ErrorKind,
    error: Box<dyn error::Error + Send + Sync>,
  ) -> Error {
    Error {
      repr: Repr::Custom(Box::new(Custom { kind, error })),
    }
  }

  pub fn get_ref(
    &self,
  ) -> Option<&(dyn error::Error + Send + Sync + 'static)> {
    match &self.repr {
      Repr::Os(..) => None,
      Repr::Simple(..) => None,
      Repr::Custom(c) => Some(&*c.error),
    }
  }

  pub fn into_inner(
    self,
  ) -> Option<Box<dyn error::Error + Send + Sync>> {
    match self.repr {
      Repr::Os(..) => None,
      Repr::Simple(..) => None,
      Repr::Custom(c) => Some(c.error),
    }
  }
}
```

有几点值得注意：

- 泛型的 `new` 函数委托给单态的 `_new` 函数。这缩短了编译时间，因为单态化时需要重复的代码更少。我认为它还能稍微改善运行时性能：`_new` 函数没有标记为 inline，所以在调用处会生成一次函数调用。这很好，因为构造错误是冷路径，能节省指令缓存是好事。

- `Custom` 变体是装箱的，这是为了使总体的 `size_of` 更小。错误在栈上的大小很重要：即使没有错误，你也要为它付出代价！

- 这两个类型都指向 `'static` 的错误：

  ```rust
  type A =   &(dyn error::Error + Send + Sync + 'static);
  type B = Box<dyn error::Error + Send + Sync>
  ```

  在 `dyn Trait + '_` 中，`'_` 省略为 `'static`；除非 trait 对象在引用之后，那时它省略为 `&'a dyn Trait + 'a`。

- `get_ref`、`get_mut` 和 `into_inner` 提供了对底层错误的完全访问。与 `os_error` 的情形相似，抽象模糊了细节，但也提供了取得原样底层数据的钩子。

类似地，`Display` 的实现也展示了内部表示中最重要的细节。

```rust
impl fmt::Display for Error {
  fn fmt(&self, fmt: &mut fmt::Formatter<'_>) -> fmt::Result {
    match &self.repr {
      Repr::Os(code) => {
        let detail = sys::os::error_string(*code);
        write!(fmt, "{} (os error {})", detail, code)
      }
      Repr::Simple(kind) => write!(fmt, "{}", kind.as_str()),
      Repr::Custom(c) => c.error.fmt(fmt),
    }
  }
}
```

总而言之，`std::io::Error`：

- 封装了自己的内部表示，并把较大的枚举变体装箱来作优化；
- 通过 `ErrorKind` 模式，提供了按类别处理错误的方便方式；
- 完全公开底层的操作系统错误（如果有的话）；
- 能够透明地包装任何其他错误类型。

最后一点意味着，`io::Error` 可以用于临时性的错误，因为 `&str` 和 `String` 都可以转换成 `Box<dyn std::error::Error>`：

```rust
io::Error::new(io::ErrorKind::Other, "something went wrong")
```

它也可以用作 `anyhow` 的简单替代品。我#emph[认为]，有些库也许可以这样来简化自己的错误处理：

```rust
io::Error::new(io::ErrorKind::InvalidData, my_specific_error)
```

例如，#link("https://docs.rs/serde_json/1.0.59/serde_json/fn.from_reader.html")[`serde_json`] 提供了下面的方法：

```rust
fn from_reader<R, T>(rdr: R) -> Result<T, serde_json::Error>
where
  R: Read,
  T: DeserializeOwned,
```

`Read` 可能以 `io::Error` 失败，所以 `serde_json::Error` 需要能在内部表示 `io::Error`。我认为这弄反了（不过我不了解全部背景，如果有人证明我错了，我会很高兴！），签名应当是这样：

```rust
fn from_reader<R, T>(rdr: R) -> Result<T, io::Error>
where
  R: Read,
  T: DeserializeOwned,
```

那样，`serde_json::Error` 就不会有 `Io` 变体，而会以 `InvalidData` 种类放进 `io::Error`。

#boxed(title: [补记，2021-01-25])[
重读#link("https://sled.rs/errors.html")[这篇文章]之后，我现在认为正确的返回类型应当是：

```rust
fn from_reader<R, T>(
  rdr: R,
) -> Result<Result<T, serde_json::Error>, io::Error>
where
  R: Read,
  T: DeserializeOwned,
```

这迫使人分别处理 IO 错误和反序列化错误，在这种情形下是合理的。IO 错误多半是硬件或环境问题，在程序的领域之外，而序列化错误最可能表明系统的某处有 bug。
]

我认为 `std::io::Error` 是一个真正了不起的类型，它设法服务于许多不同的用例，而没有作多少妥协。但我们能不能做得更好？

`std::io::Error` 的头号问题是，当文件系统操作失败时，你不知道它是在哪个路径上失败的！这可以理解：Rust 是系统语言，不应当在操作系统原生提供的东西之上添加多少脂肪。操作系统返回的是整数返回码，给它配上在堆上分配的 `PathBuf`，可能是无法接受的开销！

#boxed[
我惊讶地得知，std 其实#link("https://github.com/rust-lang/rust/blob/e160e5cb80652bc2afe74cb3affbe35b74243ea9/library/std/src/sys/unix/fs.rs#L867-L869")[确实]会为每个与路径有关的系统调用作一次分配。

它需要以某种形式存在：操作系统 API 要求字符串末尾有那个令人遗憾的零字节。但我想知道，对短路径使用栈上分配的缓冲区是否合理。多半不合理：路径通常没有那么短，而现代的分配器能高效地处理短暂的分配。
]

我不知道这里有什么明显的好办法。一种选择是加上编译时的（等我们有了能感知 std 的 cargo）或运行时的（仿照 `RUST_BACKTRACE`）开关，为所有与路径有关的 IO 错误作堆分配。一个形态相似的问题是，`io::Error` 不携带栈回溯。

另一个问题是，`std::io::Error` 没有达到它本可达到的高效：

- 它相当大：

  ```rust
  assert_eq!(size_of::<io::Error>(), 2 * size_of::<usize>());
  ```

- 对于自定义的情形，它有双重间接和双重分配：

  ```rust
  enum Repr {
    Os(i32),
    Simple(ErrorKind),
    // 第一个 Box :|
    Custom(Box<Custom>),
  }

  struct Custom {
    kind: ErrorKind,
    // 第二个 Box :(
    error: Box<dyn error::Error + Send + Sync>,
  }
  ```

我认为现在可以修正这一点了！

#emph[第一]，可以使用瘦 trait 对象来去掉双重间接，仿照 #link("https://github.com/rust-lang-nursery/failure/blob/135e2a3b9af422d9a9dc37ce7c69354c9b36e94b/src/error/error_impl_small.rs#L9-L18")[`failure`] 或 #link("https://github.com/dtolnay/anyhow/blob/840afd84e9dd91ac5340c05afadeecbe45d0b810/src/error.rs#L671-L679")[`anyhow`]。既然有了 #link("https://doc.rust-lang.org/stable/std/alloc/trait.GlobalAlloc.html")[`GlobalAlloc`]，实现起来就相对直截了当。

#emph[第二]，可以利用指针是对齐的这一事实，把 `Os` 和 `Simple` 两个变体都塞进最低位置为一的 `usize` 中。我想，甚至还可以发挥创意，使用#emph[第二]低位，把最低位留作 niche。这样，就连 `io::Result<i32>` 这样的东西也可以只有指针大小！

本文到此结束。下次为自己的库设计错误类型时，不妨花点时间仔细看看 `std::io::Error` 的#link("https://github.com/rust-lang/rust/blob/5565241f65cf402c3dbcb55dd492f172c473d4ce/library/std/src/io/error.rs")[源代码]，也许会找到一些可以偷师的东西！

讨论见 #link("https://www.reddit.com/r/rust/comments/jbdk5x/blog_post_study_of_stdioerror/")[/r/rust]。

#boxed(title: [附加谜题])[
看看实现中的#link("https://github.com/rust-lang/rust/blob/e160e5cb80652bc2afe74cb3affbe35b74243ea9/library/std/src/io/error.rs#L542")[这一行]：

#listing(highlight: "9")[
```rust
impl fmt::Display for Error {
  fn fmt(&self, fmt: &mut fmt::Formatter<'_>) -> fmt::Result {
    match &self.repr {
      Repr::Os(code) => {
        let detail = sys::os::error_string(*code);
        write!(fmt, "{} (os error {})", detail, code)
      }
      Repr::Simple(kind) => write!(fmt, "{}", kind.as_str()),
      Repr::Custom(c) => c.error.fmt(fmt),
    }
  }
}
```
]

+ 为什么这一行能工作令人意外？
+ 为什么它能工作？
]
