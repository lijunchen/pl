#import "../common.typ": *

= 困难模式的 Rust <matklad-hard-mode-rust>

#note[原文：#link("https://matklad.github.io/2022/10/06/hard-mode-rust.html")[Hard Mode Rust]，2022 年 10 月 6 日发布。]

本文是一项个案研究：只使用最小的、人为加以限制的 API（例如，没有动态内存分配）来编写 Rust 应用程序。阅读本文需要对这门语言相当熟悉。

== 困难模式的 Rust

这里的背景故事，是铁杆 C 程序员对 Rust 和 C++ 的一种批评。这种批评针对的是 #link("https://en.cppreference.com/w/cpp/language/raii")[RAII]，即 C++ 的标志性特性，它也整个儿引入了 Rust。RAII 使人很容易使用各种需要清理的资源（文件描述符、内存、锁）：程序中的任何地方都可以创建资源，而清理代码会在需要时自动调用。问题就在这里：由于分配资源变得容易，RAII 助长了对资源的马虎态度，使资源的分配和销毁遍布各处。具体说来，这会导致：

- 可靠性降低。资源在原则上通常是有限的，但真正耗尽资源的情形很少发生。如果在整个程序中到处分配资源，就会有许多几乎没有测试过的代码路径。
- 缺乏可预测性。通常不可能事先预测程序会消耗多少资源，资源消耗只能凭经验观察。
- 性能差。通常，成批地分配和释放资源要高效得多。各个资源的清理代码散布在整个代码库中，加剧了代码膨胀。
- 意大利面条式的架构。资源分配在架构上是很重要的事情。如果所有的资源管理都集中在一处，理解资源的生命周期就会容易得多。

我认为这是公允的批评。事实上，我认为这与 C++ 和 Rust 程序员对垃圾回收语言的批评是一样的。这是一个谱系：

```
           GC 对象图
                 v v
                  v
        带 RAII 的值树
                 v v
                  v
启动时静态分配资源
```

Rust 程序员通常接触不到这座金字塔的最底层。但有一个比较小巧的练习，可以获得相关的经验：试着在困难模式下重新实现你最喜欢的 Rust 程序。

#strong[困难模式]的意思是，把程序拆分为一个 `std` 的二进制文件和一个 `#![no_std]` 的、不作分配的库。只有小小的二进制文件可以直接向操作系统索取资源。对库来说，所有资源都必须由外部注入。特别是，要作内存分配，库会收到一个固定大小的字节切片，并应当把它用于所有的存储。大概是这样：

```rust
// app/src/main.rs
fn main() {
  let mem_limit = 64 * 1024;
  let memory = vec![0u8; mem_limit];
  app::run(&mut memory)
}

// app/src/lib.rs
#![no_std] // <- 本练习的要点

pub fn run(memory: &mut [u8]) {
  ...
}
```

== 光线追踪

这就是本文要讲的：我实现一个困难模式的玩具光线追踪器的经验。代码见 GitHub：#link("http://github.com/matklad/crt")。

光线追踪器的任务，是把像下面这样的 3D 场景描述

```
background #000000

camera {
    pos 0,10,-50
    look_at 0,0,0
    up 0,-1,0
    focus 50
    dim 80x60
}

light {
    pos -20,10,0
    color #aa1111
}

plane {
    pos 0,-10,0
    normal 0,1,0
    material {
        color #5566FF
        diffuse 3
    }
}

mesh {
    material {
        color #BB5566
        diffuse 3
    }

    data {
        v 5.92,4.12,0.00
        v 5.83,4.49,0.00
        v 5.94,4.61,0.00
        v 6.17,4.49,0.00
        v 6.42,4.12,0.00
        v 5.38,4.12,2.74
        ...

        vn -0.96,-0.25,0.00
        vn -0.96,0.25,0.00
        vn -0.09,0.99,0.00
        vn 0.68,0.73,0.00
        vn 0.87,0.49,0.00
        vn -0.89,-0.25,-0.36
        ...

        f 1/1 2/2 3/3
        f 4/4 5/5 6/6
        ...
    }

}
```

转换成像这样的渲染图像：

#pic(image("figures/hard-mode-rust-194287665-05583649-dcb0-4014-82b9-424f945e19a4.png", alt: ""))

它的原理在概念上相当直观。首先，想象上面的场景，有一个无限大的紫红色平面，上方悬浮着一只红色的犹他茶壶。然后，想象一台摄像机位于 `0,10,-50`（笛卡尔坐标），对准原点。现在，沿着摄像机的视线，在 50 的焦距处画一块假想的 80x60 的矩形屏幕。为了得到 2D 图片，我们从摄像机发出光线，穿过屏幕上的每个“像素”，记下光线击中了场景中的哪个物体（平面、茶壶、背景），并相应地给像素着色。如果想在这个兔子洞里陷得更深，见 #link("https://pbrt.org")[PBRT 书]（警告：它非常深）（我为全文使用“小方块像素”这种简化表示歉意 :-) ）。

我不会着重讲实现它的具体算法（事实上，crt 是一个非常朴素的追踪器），而会突出困难模式的 Rust 特有的问题。

== 像素缓冲区

光线追踪器的最终输出，是由 8 位 RGB 像素组成的 2D 缓冲区。通常会这样表示它：

```rust
pub struct Color { r: u8, g: u8, b: u8 }

pub struct Buf {
  dim: [u32; 2]
  // 不变式：data.len() == dim.0 * dim.1
  data: Box<[Color]>,
}
```

而我们希望由别人（main）来为我们分配那一盒颜色，所以改成这样：

```rust
pub struct Buf<'m> {
  dim: [u32; 2],
  buf: &'m mut [Color],
}

impl<'m> Buf<'m> {
  pub fn new(dim: Idx, buf: &'m mut [Color]) -> Buf<'m> {
    assert!(dim.0 * dim.1 == buf.len() as u32);
    Buf { dim, buf }
  }
}
```

我们用 `'m` 生命周期来表示在别处管理的抽象内存。注意，这个结构体多出了一个生命周期！这是不依赖 RAII 来为我们清理资源所必须付出的额外代价：

```rust
// 简单模式
fn paint(buf: &mut Buf) { ... }

struct PaintCtx<'a> {
  buf: &'a mut Buf
}

// 困难模式
fn paint(buf: &mut Buf<'_>) { ... }

struct PaintCtx<'a, 'm> {
  buf: &'a mut Buf<'m>
}
```

特别要注意，`Ctx` 结构体现在得包含两个生命周期。这感觉没有必要：`'a` 比 `'m` 短。我希望能以某种方式把它抽象掉：

```rust
struct PaintCtx<'a> {
  buf: &'a mut Buf<'_> // &'a mut exists<'m>: Buf<'m>
}
```

我不认为这真的可能（#link("https://matklad.github.io/2018/05/04/encapsulating-lifetime-of-the-field.html")[以前关于这一点的文章]）。特别是，下面的写法会遇到型变问题：

```rust
struct PaintCtx<'a> {
  buf: &'a mut Buf<'a>
}
```

归根结底，这很烦人，但还不至于让人放弃。

有了这个 `rgb::Buf<'_>`，就可以勾勒出程序的轮廓：

```rust
// 困难模式的库
#![no_std]
pub fn render<'a>(
  crt: &'a str,   // 场景的文本描述
  mem: &mut [u8], // 我们可以使用的全部内存
  buf: &mut rgb::Buf, // 把图像写到这里
) -> Result<(), Error<'a>> {
  ...
}

// main
#[derive(argh::FromArgs)]
struct Args {
  #[argh(option, default = "64")]  mem: usize,
  #[argh(option, default = "800")] width: u32,
  #[argh(option, default = "600")] height: u32,
}

fn main() -> anyhow::Result<()> {
  let args: Args = argh::from_env();

  let mut crt = String::new();
  io::stdin()
    .read_to_string(&mut crt)
    .context("reading input")?;

  // 分配全部内存。
  let mut mem = vec![0; args.mem * 1024];

  // 分配图像
  let mut buf = vec![
    rgb::Color::default();
    (args.width * args.height) as usize
  ];
  let mut buf =
    rgb::Buf::new([args.width, args.height], &mut buf);

  render::render(
    &crt,
    &mut mem,
    &mut buf,
  )
  .map_err(|err| anyhow::format_err!("{err}"))?;

  // 把结果写成 PPM 图像格式。
  write_ppm(&buf, &mut io::stdout().lock())
    .context("writing output")?;
  Ok(())
}

fn write_ppm(
  buf: &rgb::Buf,
  w: &mut dyn io::Write,
) -> io::Result<()> {
  ...
}
```

== 困难模式的 Rayon

光线追踪是极易并行的任务：每个输出像素的颜色都可以独立计算。通常会使用出色的 #link("https://lib.rs/crates/rayon")[rayon] 库来利用并行性，但对我们的光线追踪器，我想展示一种简单得多的、利用多核的 API 设计。我是在 Ruby 的类型检查器 #link("https://github.com/sorbet/sorbet/blob/master/common/concurrency/WorkerPool.h")[Sorbet] 中见到这种设计的。

支持并行的 `render` 函数是这样的：

#listing(highlight: "1,6")[
```rust
type ThreadPool<'t> = dyn Fn(&(dyn Fn() + Sync)) + 't;

pub fn render<'a>(
  crt: &'a str,
  mem: &mut [u8],
  in_parallel: &ThreadPool<'_>,
  buf: &mut rgb::Buf<'_>,
) -> Result<(), Error<'a>> {
```
]

这里的接口是 `in_parallel` 函数，它以另一个函数作参数，并在所有可用的线程上并行地运行它。通常这样使用：

```rust
let work: ConcurrentQueue<Work> = ConcurrentQueue::new();
work.extend(available_work);
in_parallel(&|| {
  while let Some(item) = work.pop() {
    process(item);
  }
})
```

这与典型的线程池#emph[相似]，但又不同。与线程池相似的是，有若干线程（通常每个核一个）执行任意的作业。第一处不同是，典型的线程池把一个作业发送给单个线程，而在这种设计中，同一个作业广播给所有线程。作业是 `Fn + Sync`，而不是 `FnOnce + Send`。第二处不同是，我们一直#emph[阻塞]到作业在所有线程上完成，所以可以借用栈上的数据。

由调用者负责显式地实现并发队列，来分配具体的工作项。在我的实现中，我把图像切成一行一行的

```rust
type ThreadPool<'t> = dyn Fn(&(dyn Fn() + Sync)) + 't;

pub fn render<'a>(
  crt: &'a str,
  mem: &mut [u8],
  in_parallel: &ThreadPool<'_>,
  buf: &mut rgb::Buf<'_>,
) -> Result<(), Error<'a>> {
  ...
  // 注意：这不是 mut，因为它是
  // 并发的迭代器。
  let rows = buf.partition();
  in_parallel(&|| {
    // next_row 递增一个原子变量，
    // 并用行下标给出指向这一行
    // 像素的 `&mut`。
    while let Some(row) = rows.next_row() {
      let y: u32 = row.y;
      let buf: &mut [rgb::Color] = row.buf;
      for x in 0..dim[0] {
        let color = render::render_pixel(&scene, [x, y]);
        buf[x as usize] = to_rgb(&color);
      }
    }
  });
  ...
}
```

在 `main` 中，我们通过为每个核启动一个线程来实现具体的 `ThreadPool`：

```rust
fn main() -> anyhow::Result<()> {
  ...
  let threads = match args.jobs {
    Some(it) => Threads::new(it),
    None => Threads::with_max_threads()?,
  };
  render::render(
    &crt,
    &mut mem,
    &|f| threads.in_parallel(f),
    &mut buf,
  )
  .map_err(|err| anyhow::format_err!("{err}"))?;
}
```

== 分配器

我们要渲染的场景，其大小从根本上说是动态的，可以包含任意数目的物体。所以，不能直接在一开始就静态地分配好所有内存。取而代之，有一个命令行参数来设定光线追踪器可以使用的内存量，我们要么在这个限度内应付过去，要么返回错误。所以，确实需要编写自己的分配器。但我们会尽力只分配真正需要的内存，这样就完全不必实现内存释放。所以，一个简单的 bump 分配器就行：

```rust
pub struct Mem<'m> {
  raw: &'m mut [u8],
}

#[derive(Debug)]
pub struct Oom;

impl<'m> Mem<'m> {
  pub fn new(raw: &'m mut [u8]) -> Mem<'m> {
    Mem { raw }
  }

  pub fn alloc<T>(&mut self, t: T) -> Result<&'m mut T, Oom> { ... }

  pub fn alloc_array<T>(
    &mut self,
    n: usize,
    mut element: impl FnMut(usize) -> T,
  ) -> Result<&'m mut [T], Oom> { ... }

  pub fn alloc_array_default<T: Default>(
    &mut self,
    n: usize,
  ) -> Result<&'m mut [T], Oom> {
    self.alloc_array(n, |_| T::default())
  }
}
```

我们可以由一个字节切片创建分配器，然后请求它分配值和数组。概略地说，`alloc` 是这样的：

```rust
// 伪代码，没有处理对齐，是有问题的。
pub fn alloc<'a, T>(
  &'a mut self,
  val: T,
) -> Result<&'m mut T, Oom> {
  let size = mem::size_of::<T>();
  if self.raw.len() < size {
    // 如果内存不够，就返回错误。
    return Err(Oom);
  }

  // 从开头切下 size_of::<T> 个字节，
  // 用 `mem::take` 耍一点花招，
  // 来安抚借用检查器。
  let res: &'m mut [u8] = {
    let raw = mem::take(&mut self.raw);
    let (res, raw) = raw.split_at_mut(size);
    self.raw = raw;
    res
  }

  // 初始化值
  let res = res as *mut [u8] as *mut u8 as *mut T;
  unsafe {
    ptr::write(res, val);
    Ok(&mut *res)
  }
}
```

要使它完全合规，还需要处理对齐，但为简洁起见，我删去了这部分。

对于分配数组，如果全零的位模式是类型的有效默认实例，会很有用，因为这样就可以跳过逐个元素的初始化。不过，这个条件在今天的 Rust 中不容易表达，所以我们要求初始化每个数组成员。

分配的结果是 `&'m T`，这就是 `Box<T>` 在困难模式下的写法。

== 语法分析

场景包含各种物体，如球和平面：

```rust
pub struct Sphere {
  pub center: v64, // v64 就是 [f64; 3]
  pub radius: f64,
}

pub struct Plane {
  pub origin: v64,
  pub normal: v64,
}
```

通常，我们会这样表示场景：

```rust
pub struct Scene {
  pub camera: Camera,
  pub spheres: Vec<Sphere>,
  pub planes: Vec<Plane>,
}
```

我们#emph[可以]实现可变长数组（`Vec`），但这样就得要么泄漏内存，要么在分配器中实现真正的释放逻辑，并加上析构函数来可靠地触发它。但析构函数正是我们在这个练习中想要避免的东西。所以，我们的场景只能是这样：

```rust
pub struct Scene<'m> {
  pub camera: Camera,
  pub spheres: &'m mut [Sphere],
  pub planes: &'m mut [Plane],
}
```

这意味着，我们需要事先知道物体的数目。解决这个问题的办法是作两遍语法分析。第一遍只是计数，然后分配，再真正地分析，把结果写入所分配的空间。

```rust
pub(crate) fn parse<'m, 'i>(
  mem: &mut Mem<'m>,
  input: &'i str,
) -> Result<Scene<'m>, Error<'i>> {
  // 确定分配的大小。
  let mut n_spheres = 0;
  let mut n_planes = 0;
  for word in input.split_ascii_whitespace() {
    match word {
      "sphere" => n_spheres += 1,
      "plane" => n_planes += 1,
      _ => (),
    }
  }

  // 分配。
  let mut res = Scene {
    camera: Default::default(),
    spheres: mem.alloc_array_default(n_spheres)?
    planes: mem.alloc_array_default(n_planes)?,
  };

  // 分析，把结果*写入*所分配的场景。
  let mut p = Parser::new(mem, input);
  scene(&mut p, &mut res)?;
  Ok(res)
}
```

如果在语法分析期间遇到错误，我们想创建有帮助的错误信息。如果信息完全是动态的，就得把它分配#emph[到] `'m` 中，但直接在错误信息中重用输入的片段似乎更简单。因此，`Error<'i>` 与输入的生命周期 `'i` 绑定，而不是与内存的生命周期 `'m` 绑定。

== 嵌套的对象

场景中一种有意思的对象是由三角形组成的网格（例如，茶壶就是一堆三角形）。表示一堆三角形的朴素方法是使用向量：

```rust
pub struct Triangle {
  pub a: v64,
  pub b: v64,
  pub c: v64,
}

type Mesh = Vec<Triangle>;
```

这很浪费：在网格中，每条边由两个三角形共享。所以，单个顶点属于好些三角形。如果存储三角形的向量，就不必要地重复了顶点数据。更紧凑的表示是，每个不同的顶点只存储一次，并用下标来共享：

```rust
pub struct Mesh {
  pub vertexes: Vec<v64>,
  pub faces: Vec<MeshFace>,
}
// 下标指向 vertexes 向量。
pub struct MeshFace { a: u32, b: u32, c: u32 }
```

同样，在困难模式下，这会是

```rust
pub struct Mesh<'m> {
  pub vertexes: &'m mut [v64],
  pub faces: &'m mut [MeshFace],
}
```

而场景包含一批网格：

```rust
pub struct Scene<'m> {
  pub camera: Camera,
  pub spheres: &'m mut [Sphere],
  pub planes: &'m mut [Plane],
  pub meshes: &'m mut [Mesh<'m>],
}
```

注意，如果结构是递归的，我们就有 `&'m mut T<'m>` 形状的“拥有所有权的指针”。起初我担心这会导致型变方面的问题，但专就所有权而言，它似乎没有问题。不过在处理期间，仍然需要 `&'a mut T<'m>`。

这就是为什么语法分析函数带有多得让人不舒服的生命周期：

```rust
fn mesh<'m, 'i>(
  p: &mut Parser<'m, 'i, '_>,
  res: &mut Mesh<'m>,
) -> Result<(), Error<'i>> { ... }
```

语法分析器 `p` 持有 `&'i str` 输入和 `&'a mut Mem<'m>` 内存。它分析输入，把结果写#emph[入] `&'b mut Mesh<'m>`。

== 层次包围盒

`Scene<'m>` 完全分析好之后，终于可以渲染图片了。朴素的办法是遍历每个像素，发出一条穿过它的光线，然后作嵌套的迭代，遍历每个形状，寻找最近的交点。这会很慢！茶壶模型包含约 1000 个三角形，而我们有 640\*480 个像素，这就是 307\_200\_000 次光线与三角形的相交测试，即使用上多线程也相当慢。

所以，我们要加快它的速度。想法很简单：干脆不要让光线与每个三角形求交。可以快速地成批排除三角形。如果有一批三角形，就可以在预处理步骤中围绕它们画一个 3D 的盒子。现在，如果光线与包围盒不相交，就知道它不可能与其中任何一个三角形相交。所以，可以用一次对包围盒的测试，代替对每个三角形的许多次测试。

这当然是单方面的：即使光线与盒子相交，也仍然可能错过所有的三角形。但如果巧妙地安放包围盒（用小盒子覆盖许多相邻的三角形），就可望省去大量工作。

我们不会采用真正巧妙的办法，而会使用简单的分治方案。具体说来，先围绕所有的三角形画一个大盒子，然后看所得盒子的哪个维度最长。例如，如果盒子非常高，就把它水平地切成两半，使每一半都包含一半的三角形。然后，递归地细分这两半。

最后，得到一棵二叉树，其中每个节点包含一个包围盒和两个子节点，子节点的包围盒都包含在父节点的包围盒之中。叶节点包含三角形。这种构造称为层次包围盒（bounding volume hierarchy，bvh）。

要求光线与 bvh 的交点，使用递归过程。从根节点开始，进入包围盒与光线相交的子节点。有时得进入两个子节点，但相当多的时候，至少有一个子节点的包围盒不与光线接触，因而可以完全跳过这棵子树。

在简单模式的 Rust 中，可以这样写：

```rust
struct BoundingBox {
  // 盒子的两个相对的角。
  lo: v64, hi: v64,
}

struct Bvh {
  root: BvhNode
}

enum BvhNode {
  Split {
    bb: BoundingBox,
    children: [Box<BvhNode>; 2],
    /// 用 X、Y、Z 中的哪个维度
    // 把 bb 切成两半。
    axis: u8,
  }
  Leaf {
    bb: BoundingBox,
    /// 三角形在网格中的下标。
    triangle: u32,
  }
}
```

在困难模式下，我们并不喜欢所有这些单独的 box，我们喜欢数组！所以，我们更想要的是

```rust
pub struct Bvh<'m> {
  splits: &'m mut [BvhSplit],
  leaves: &'m mut [BvhLeaf],
}

struct BvhSplit {
  /// 指向 splits 或 leaves 的下标。
  /// `tag` 在最高位。
  children: [u32; 2],
  bb: BoundingBox,
  axis: u8,
}

struct BvhLeaf {
  face: u32,
  bb: BoundingBox,
}
```

所以，我们想写出下面的函数，它为网格递归地构造 bvh：

```rust
pub fn build(
  mem: &mut Mem<'m>,
  mesh: &Mesh<'m>,
) -> Result<Bvh<'m>, Oom> { ... }
```

问题是，与语法分析器不同，如果不真正地构建整棵树，就无法以低廉的代价确定叶节点和分裂节点的数目。

== 临时空间

所以，我们在这里要做的是，在某个临时空间中分配一个由指针构成的树结构，然后把它复制到 `&'m mut` 数组中。怎样找到临时空间？我们的内存是 `&'m [u8]`。我们从这个区域的开头分配东西。所以，可以从末尾切下一些临时空间：

```rust
&'m mut [u8] -> (&'m mut [u8], &'s mut [u8])
```

在前一半中分配的东西是“永久地”分配的。在后一半中分配的东西是临时分配的。当我们 drop 临时缓冲区时，就可以收回全部那些空间。

这……大概是整个工程中最靠不住的部分。它是 `unsafe` 的，需要对生命周期作强制转换，而且我其实没能让它通过 miri。但它应当没问题，对吧？

于是，我有下面这个 Mem API：

```rust
impl Mem<'m> {
  pub fn with_scratch<T>(
    &mut self,
    size: usize,
    f: impl FnOnce(&mut Mem<'m>, &mut Mem<'_>) -> T,
  ) -> T { ... }
}
```

它可以这样使用：

```rust
#[test]
fn test_scratch() {
  let mut buf = [0u8; 4];
  let mut mem = Mem::new(&mut buf);

  let x = mem.alloc(0u8).unwrap();
  let y = mem.with_scratch(2, |mem, scratch| {
    // 在这里，可以由 `mem` 分配*永久的*东西，
    // 由 `scratch` 分配临时的东西。
    // 只有永久的东西可以逸出。

    let y = mem.alloc(1u8).unwrap();
    let z = scratch.alloc(2u8).unwrap();
    assert_eq!((*x, *y, *z), (0, 1, 2));

    // 其余的内存由 scratch 占用。
    assert!(mem.alloc(0u8).is_err());

    y // 在这里返回 z 会失败。
  });

  // 现在收回了临时内存。
  let z = mem.alloc(3u8).unwrap();
  assert_eq!((*x, *y, *z), (0, 1, 3));
  assert_eq!(buf, [0, 1, 3, 0]);
  // 会编译失败。
  // assert_eq!(*x, 0);
}
```

`with_scratch` 是这样实现的：

```rust
pub fn with_scratch<T>(
  &mut self,
  size: usize,
  f: impl FnOnce(&mut Mem<'m>, &mut Mem<'_>) -> T,
) -> T {
  let raw = mem::take(&mut self.raw);

  // 切下临时空间。
  let mid = raw.len() - size;
  let (mem, scratch) = raw.split_at_mut(mid);

  self.raw = mem;
  let res = f(self, &mut Mem::new(scratch));

  let data = self.raw.as_mut_ptr();
  // 把临时空间重新粘回来。
  let len = self.raw.len() + size;
  // 这使 miri 不高兴，有什么建议吗？:(
  self.raw = unsafe { slice::from_raw_parts_mut(data, len) };
  res
}
```

有了这套基础设施，终于可以实现 bvh 的构造了！分三步来做：

+ 切下一半内存作为临时空间。
+ 在这个空间中构建大小动态变化的树，并对叶节点和内部节点计数。
+ 在永久空间中分配大小合适的数组，并一次性地把数据复制过去。

```rust
pub struct Bvh<'m> {
  splits: &'m mut [BvhSplit],
  leaves: &'m mut [BvhLeaf],
}

struct BvhSplit {
  children: [u32; 2],
  bb: BoundingBox,
  axis: u8,
}

struct BvhLeaf {
  face: u32,
  bb: BoundingBox,
}

// 存储在临时空间中的临时树。
enum Node<'s> {
  Split {
    children: [&'s mut Node<'s>; 2],
    bb: BoundingBox,
    axis: u8
  },
  Leaf { face: u32, bb: BoundingBox },
}

pub fn build(
  mem: &mut Mem<'m>,
  mesh: &Mesh<'m>,
) -> Result<Bvh<'m>, Oom> {
  let free_mem = mem.free();
  mem.with_scratch(free_mem / 2, |mem, scratch| {
    let (node, n_splits, n_leaves) =
      build_scratch(scratch, mesh);

    let mut res = Bvh {
      splits: mem.alloc_array_default(n_splits as usize)?,
      leaves: mem.alloc_array_default(n_leaves as usize)?,
    };
    copy(&mut res, &node);

    Ok(res)
  })
}

fn build_scratch<'s>(
  mem: &mut Mem<'s>,
  mesh: &Mesh<'_>,
) -> Result<(&'s mut Node<'s>, usize, usize), Oom> {
  ...
}

fn copy<'m, 's>(res: &mut Bvh<'m>, node: &Node<'s>) {
  ...
}
```

就是这些！这东西真的能用，尽管 miri 有所抱怨！

== 结论

其实，我很佩服。我本来确信这行不通，确信得写大量的 unsafe 才能得到想要的运行时行为。具体说来，我以为 `&'m mut T<'m>` 的型变问题会迫使我加上 `'m`、`'mm`、`'mmm` 以及更多的生命周期，但这并没有发生。对于“拥有所有权的”指针，`&'m mut T<'m>` 结果没有问题！只有在处理时，才可能需要额外的生命周期。`Parser<'m, 'i, 'a>` 至少比我完全感到舒服的多出两个生命周期，但我想我还能忍受。

我想知道，这种编程风格可以推进到多远。从审美上说，我相当喜欢能够精确地说出程序会使用多少内存！

本文的代码：#link("http://github.com/matklad/crt")。

讨论见 #link("https://old.reddit.com/r/rust/comments/xx7xci/blog_post_hard_mode_rust/")[/r/rust]。
