#import "../common.typ": *

= Rust 丑陋的语法 <matklad-rusts-ugly-syntax>

#note[原文：#link("https://matklad.github.io/2023/01/26/rusts-ugly-syntax.html")[Rust's Ugly Syntax]，2023 年 1 月 26 日发布。]

人们抱怨 Rust 的语法。我认为，大多数时候，当人们认为自己对 Rust 的语法有意见时，他们反对的其实是 Rust 的语义。在这篇略带戏谑的文章中，我会试着把两者拆开。

让我们从 Rust 丑陋语法的一个例子开始：

```rust
pub fn read<P: AsRef<Path>>(path: P) -> io::Result<Vec<u8>> {
  fn inner(path: &Path) -> io::Result<Vec<u8>> {
    let mut file = File::open(path)?;
    let mut bytes = Vec::new();
    file.read_to_end(&mut bytes)?;
    Ok(bytes)
  }
  inner(path.as_ref())
}
```

这个函数读取给定二进制文件的内容。它直接取自标准库，所以绝不是稻草人式的例子。而且，至少在我看来，它肯定不漂亮！

让我们试着想象，如果 Rust 有更好的语法，同一个函数会是什么样子。如与真实的程序设计语言（不论在世的还是已故的）有任何雷同，纯属巧合！

先看 Rs++：

```cpp
template<std::HasConstReference<std::Path> P>
std::io::outcome<std::vector<uint8_t>>
std::read(P path) {
    return read_(path.as_reference());
}

static
std::io::outcome<std::vector<uint8_t>>
read_(&auto const std::Path path) {
    auto file = try std::File::open(path);
    std::vector bytes;
    try file.read_to_end(&bytes);
    return okay(bytes);
}
```

Rhodes 的变体：

```java
public io.Result<ArrayList<Byte>> read<P extends ReferencingFinal<Path>>(
        P path) {
    return myRead(path.get_final_reference());
}

private io.Result<ArrayList<Byte>> myRead(
        final reference lifetime var Path path) {
    var file = try File.open(path);
    ArrayList<Byte> bytes = ArrayList.new();
    try file.readToEnd(borrow bytes);
    return Success(bytes);
}
```

典型的 RhodesScript：

```javascript
public function read<P extends IncludingRef<Path>>(
    path: P,
): io.Result<Array<byte>> {
    return myRead(path.included_ref());
}

private function myRead(
    path: &const Path,
): io.Result<Array<byte>> {
    let file = try File.open(path);
    Array<byte> bytes = Array.new()
    try file.readToEnd(&bytes)
    return Ok(bytes);
}
```

Rattlesnake：

```python
def read[P: Refing[Path]](path: P): io.Result[List[byte]]:
    def inner(path: @Path): io.Result[List[byte]]:
        file := try File.open(path)
        bytes := List.new()
        try file.read_to_end(@: bytes)
        return Ok(bytes)
    return inner(path.ref)
```

最后是 CrabML：

```
read :: 'p  ref_of => 'p -> u8 vec io.either.t
let read p =
  let
    inner :: &path -> u8 vec.t io.either.t
    inner p =
      let mut file = try (File.open p) in
      let mut bytes = vec.new () in
      try (file.read_to_end (&mut bytes)); Right bytes
  in
    ref_op p |> inner
;;
```

作为稍微更严肃、更有用一些的练习，让我们反过来做：保留 Rust 的语法，但设法简化语义，直到最终的结果看起来像样为止。

这是我们的起点：

```rust
pub fn read<P: AsRef<Path>>(path: P) -> io::Result<Vec<u8>> {
  fn inner(path: &Path) -> io::Result<Vec<u8>> {
    let mut file = File::open(path)?;
    let mut bytes = Vec::new();
    file.read_to_end(&mut bytes)?;
    Ok(bytes)
  }
  inner(path.as_ref())
}
```

这里最大的噪声来源是嵌套的函数。它的动机有点冷僻。外层函数是泛型的，而内层函数不是。在目前的编译模型中，这意味着外层函数与用户的代码一起编译，内联展开之后优化得一点不剩。相比之下，内层函数在编译 std 本身时就编译好了，从而节省了编译用户代码的时间。简化它的一种方式（会损失一点性能）是，规定泛型函数总是分别编译，但在幕后接受一个额外的运行时参数，描述输入参数的物理尺寸。

这样，我们就得到

```rust
pub fn read<P: AsRef<Path>>(path: P) -> io::Result<Vec<u8>> {
  let mut file = File::open(path.as_ref())?;
  let mut bytes = Vec::new();
  file.read_to_end(&mut bytes)?;
  Ok(bytes)
}
```

下一个嘈杂的成分是 `<P: AsRef<Path>>` 约束。需要它，是因为 Rust 喜欢把内存中字节的物理布局公开为接口，专门用于能由此带来性能的情形。特别是，`Path` 的含义不是文件路径的某种抽象表示，而就是内存中一串连续的字节。所以，需要 `AsRef`，才能使它适用于#emph[任何]能够表示这种字节切片的抽象。但如果不在乎性能，就可以要求所有接口都相当抽象，以虚函数调用为中介，而不直接访问内存。那么，就完全不需要 `AsRef` 了：

```rust
pub fn read(path: &Path) -> io::Result<Vec<u8>> {
  let mut file = File::open(path)?;
  let mut bytes = Vec::new();
  file.read_to_end(&mut bytes)?;
  Ok(bytes)
}
```

这样做了之后，其实也可以去掉 `Vec<u8>`：我们不能再在语言自身中用泛型来表达高效的、可增长的字节数组。只能使用由运行时提供的某种不透明的 `Bytes` 类型：

```rust
pub fn read(path: &Path) -> io::Result<Bytes> {
  let mut file = File::open(path)?;
  let mut bytes = Bytes::new();
  file.read_to_end(&mut bytes)?;
  Ok(bytes)
}
```

从技术上说，我们仍然背负着所有权和借用系统，但由于不能直接控制类型的内存布局，它不再带来巨大的性能好处。它仍然有助于避免 GC、防止迭代器失效，以及静态地检查非线程安全的代码确实没有跨线程使用。尽管如此，只要改用 GC，就能轻松地去掉那些 & 麻花。我们甚至不需要太担心并发：由于对象都是单独分配的，总是隐藏在指针之后，只要注意到在 x86 上对指针大小的东西的操作反正是原子的，就可以把数据竞争搪塞过去。

```rust
pub fn read(path: Path) -> io::Result<Bytes> {
  let file = File::open(path)?;
  let bytes = Bytes::new();
  file.read_to_end(bytes)?;
  Ok(bytes)
}
```

最后，我们在这里对错误处理过于迂腐：不仅在返回类型中提到了失败的可能性，甚至还用 `?` 来突出每个可能失败的具体表达式。完全不考虑错误处理，让某个顶层的 \
`try { } catch (...) { /* intentionally empty */ }` \
处理程序来应付它，会简单得多：

```rust
pub fn read(path: Path) -> Bytes {
  let file = File::open(path);
  let bytes = Bytes::new();
  file.read_to_end(bytes);
  bytes
}
```

现在好#strong[多]了！
