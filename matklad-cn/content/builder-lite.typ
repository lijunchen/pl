#import "../common.typ": *

= 轻量构建器 <matklad-builder-lite>

#note[原文：#link("https://matklad.github.io/2022/05/29/builder-lite.html")[Builder Lite]，2022 年 5 月 29 日发布。]

在这篇短文中，我描述构建器模式的一位表亲，并为它命名：轻量构建器（builder lite）。

传统的构建器使用单独的构建器对象，而轻量构建器则重用对象自身来提供构建器的功能。

下面是一个说明性的例子：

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

相比之下，完整的构建器在定义处要啰嗦得多，在调用处也需要多几次调用：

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

轻量构建器的主要好处是，它是由 `new` 方法渐进地、零成本地演化而来的。因此，在代码迅速演化而方向又不确定的情境中，它尤其有用。也就是说，适用于构建应用程序，而不是库。

举一个来自工作的例子来说明动机，我们有下面这段典型的代码：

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

然而，这处改动需要更新调用 `new` 的七个调用处，以提供默认的计数器。改用轻量构建器之后，我们只需要修改唯一一个想要覆盖计数器的调用处。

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
