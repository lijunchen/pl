#import "../common.typ": *

= Rust 丑陋的语法 <matklad-rusts-ugly-syntax>

#note[原文：#link("https://matklad.github.io/2023/01/26/rusts-ugly-syntax.html")[Rust's Ugly Syntax]，2023 年 1 月 26 日发布。]

人们抱怨 Rust 的语法。我认为，大多数时候，他们自以为不满的是 Rust 的语法，其实反对的是 Rust 的语义。在这篇略带戏谑的文章中，我想试着把两者分开。

先看一个例子，Rust 的语法有多丑陋：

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

这个函数读取给定二进制文件的内容。它直接取自标准库，所以绝不是我扎的稻草人。而且，至少在我看来，它肯定不漂亮！

让我们试着想象，如果 Rust 有更好的语法，同一个函数会是什么样子。如与真实的程序设计语言（不论在世还是已故）有任何雷同，纯属巧合！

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

接下来作一个稍微更严肃、更有用一些的练习，反过来做：保留 Rust 的语法，但设法简化语义，直到最终的结果看起来像样为止。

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

这里最大的噪声，来自嵌套的函数。这样写的原因有点冷僻。外层函数是泛型的，而内层函数不是。按照目前的编译模型，外层函数与用户的代码一起编译，内联展开，最后优化得一点不剩。而内层函数在编译 std 本身时就编译好了，这样，编译用户代码时就节省了时间。有一种简化的办法（会损失一点性能）：规定泛型函数总是分别编译，但在幕后接受一个额外的运行时参数，描述输入参数的物理尺寸。

这样就得到

```rust
pub fn read<P: AsRef<Path>>(path: P) -> io::Result<Vec<u8>> {
  let mut file = File::open(path.as_ref())?;
  let mut bytes = Vec::new();
  file.read_to_end(&mut bytes)?;
  Ok(bytes)
}
```

接下来的噪声是 `<P: AsRef<Path>>` 约束。之所以需要它，是因为在能带来性能的地方，Rust 喜欢把字节在内存中的物理布局公开为接口。具体到 `Path`，它不是文件路径的某种抽象表示，而实实在在就是内存中一串连续的字节。所以，要让函数适用于#emph[任何]能够表示这种字节切片的抽象，就需要 `AsRef`。但如果不在乎性能，就可以要求所有接口都相当抽象，一律通过虚函数调用，而不直接访问内存。这样，就完全不需要 `AsRef` 了：

```rust
pub fn read(path: &Path) -> io::Result<Vec<u8>> {
  let mut file = File::open(path)?;
  let mut bytes = Vec::new();
  file.read_to_end(&mut bytes)?;
  Ok(bytes)
}
```

这样一来，`Vec<u8>` 其实也可以去掉：我们已经不能在语言自身中用泛型来表达高效的、可增长的字节数组，只能使用由运行时提供的某种不透明的 `Bytes` 类型：

```rust
pub fn read(path: &Path) -> io::Result<Bytes> {
  let mut file = File::open(path)?;
  let mut bytes = Bytes::new();
  file.read_to_end(&mut bytes)?;
  Ok(bytes)
}
```

从技术上说，我们仍然背负着所有权和借用系统，但既然不能直接控制类型的内存布局，它就不再带来巨大的性能好处。它仍然有用：可以避免 GC，防止迭代器失效，还能静态地检查非线程安全的代码确实没有跨线程使用。不过，只要改用 GC，就能轻松地去掉那些 & 麻花。我们甚至不需要太担心并发：反正对象都是单独分配的，总是隔着一个指针，而在 x86 上，对指针大小的东西的操作本来就是原子的，数据竞争就这样搪塞过去吧。

```rust
pub fn read(path: Path) -> io::Result<Bytes> {
  let file = File::open(path)?;
  let bytes = Bytes::new();
  file.read_to_end(bytes)?;
  Ok(bytes)
}
```

最后，我们在这里对错误处理过于迂腐：不仅在返回类型中写明可能失败，甚至还用 `?` 把每个可能失败的表达式都标出来。完全不考虑错误处理，让某个顶层的 \
`try { } catch (...) { /* intentionally empty */ }` \
处理程序来应付，要简单得多：

```rust
pub fn read(path: Path) -> Bytes {
  let file = File::open(path);
  let bytes = Bytes::new();
  file.read_to_end(bytes);
  bytes
}
```

现在#strong[好多]了！
