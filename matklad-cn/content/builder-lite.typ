#import "../common.typ": *

= 轻量构建器 <matklad-builder-lite>

#note[原文：#link("https://matklad.github.io/2022/05/29/builder-lite.html")[Builder Lite]，2022 年 5 月 29 日发布。]

在这篇短文中，我介绍构建器模式的一位表亲，并给它起个名字：轻量构建器（builder lite）。

传统的构建器要用一个单独的构建器对象，而轻量构建器直接让对象自身兼任构建器。

下面的例子可以说明：

#listing(cap: [轻量构建器])[
```rust
pub struct Shape {
  position: Vec3,
  geometry: Geometry,
  material: Option<Material>,
}

impl Shape {
  pub fn new(geometry: Geometry) -> Shape {
    Shape {
      position: Vec3::default(),
      geometry,
      material: None,
    }
  }

  pub fn with_position(mut self, position: Vec3) -> Shape {
    self.position = position;
    self
  }

  pub fn with_material(mut self, material: Material) -> Shape {
    self.material = Some(material);
    self
  }
}

// 调用处

let shape = Shape::new(Geometry::Sphere::with_radius(1))
  .with_position(Vec3(0, 9, 2))
  .with_material(Material::SolidColor(Color::Red));
```
]

相比之下，完整的构建器在定义处要啰嗦得多，在调用处也要多写几次调用：

#listing(cap: [构建器])[
```rust
pub struct Shape {
  position: Vec3,
  geometry: Geometry,
  material: Option<Material>,
}

pub struct ShapeBuilder {
  position: Option<Vec3>,
  geometry: Option<Geometry>,
  texture: Option<Texture>,
}

impl Shape {
  pub fn builder() -> ShapeBuilder { ... }
}

impl ShapeBuilder {
  pub fn position(&mut self, position: Vec3) -> &mut Self { ... }
  pub fn geometry(&mut self, geometry: Geometry) -> &mut Self { ... }
  pub fn material(&mut self, material: Material) -> &mut Self { ... }
  pub fn build(&self) -> Shape { ... }
}

// 调用处

let shape = Shape::builder()
  .position(Vec3(9, 2))
  .geometry(Geometry::Sphere::with_radius(1))
  .material(Material::SolidColor(Color::Red))
  .build();
```
]

轻量构建器的主要好处是，它可以由 `new` 方法渐进地演化而来，零成本。因此，在代码迅速演化、方向又不确定的时候，它尤其有用。也就是说，它适合用来构建应用程序，而不是库。

举一个工作中的例子，我们有下面这段典型的代码：

```rust
impl PeerManagerActor {
  pub fn new(
    store: Store,
    config: NetworkConfig,
    client_addr: Recipient<NetworkClientMessages>,
    view_client_addr: Recipient<NetworkViewClientMessages>,
    routing_table_addr: Addr<RoutingTableActor>,
  ) -> anyhow::Result<Self> {
```

这是一个 `new` 方法，带有一大堆表示各种依赖的参数。我们需要再加上一个依赖，以便在测试中覆盖它。最初的尝试就是给 `new` 方法再加一个参数：

```rust
  pub fn new(
    store: Store,
    config: NetworkConfig,
    client_addr: Recipient<NetworkClientMessages>,
    view_client_addr: Recipient<NetworkViewClientMessages>,
    routing_table_addr: Addr<RoutingTableActor>,
+   ping_counter: Box<dyn PingCounter>,
  ) -> anyhow::Result<Self> {
```

然而，这样一改，调用 `new` 的七个地方都得更新，补上默认的计数器。改用轻量构建器之后，只需要修改真正想要覆盖计数器的那一处调用。

关于命名的说明： \
如果只是偶尔使用构建器方法，那么 `with_foo` 是最好的命名。如果大多数调用处都使用构建器方法，单单一个 `.foo` 可能更好。对于布尔属性，有时两者都有是合理的：

```rust
pub fn fancy(mut self) -> Self {
  self.with_fancy(true)
}

pub fn with_fancy(mut self, yes: bool) -> Self {
  self.fancy = yes;
  self
}
```

讨论见 #link("https://old.reddit.com/r/rust/comments/v07kac/blog_post_builder_lite/")[/r/rust]。
