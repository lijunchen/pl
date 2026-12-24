#import "../common.typ": *

= Rust 中的缓存 <matklad-caches-in-rust>

#note[原文：#link("https://matklad.github.io/2022/06/11/caches-in-rust.html")[Caches In Rust]，2022 年 6 月 11 日发布。]

在本文中，我会描述怎样在 Rust 中实现缓存。它的灵感来自我最近在 nearcore 完成的两次重构（#link("https://github.com/near/nearcore/pull/6549")[nearcore\#6549]、#link("https://github.com/near/nearcore/pull/6811")[nearcore\#6811]）。根据那次经验，缓存似乎相当容易实现得不对，而且这里的错误有“外溢”的风险，会使应用程序的整体架构也受到一些损害。

让我们从一个假想的场景开始，其中的应用程序带有一些配置和一个数据库：

```rust
struct App {
  config: Config,
  db: Db,
}
```

数据库是无类型的键值存储：

```rust
impl Db {
  pub fn load(&self, key: &[u8]) -> io::Result<Option<Vec<u8>>> {
    ...
  }
}
```

`App` 封装了数据库，并提供对领域特有的 `Widget` 的有类型访问：

```rust
#[derive(serde::Serialize, serde::Deserialize)]
struct Widget {
  title: String,
}

impl App {
  pub fn get_widget(
    &self,
    id: u32,
  ) -> io::Result<Option<Widget>> {
    let key = id.to_be_bytes();
    let value = match self.db.load(&key)? {
      None => return Ok(None),
      Some(it) => it,
    };

    let widget: Widget =
      bincode::deserialize(&value).map_err(|it| {
        io::Error::new(io::ErrorKind::InvalidData, it)
      })?;

    Ok(Some(widget))
  }
}
```

现在，为便于讨论，假设访问数据库和随后的反序列化都很昂贵，我们想在数据库之前加上 Widget 的缓存。面向数据的思路会促使我们转而去掉反序列化这一步，不过这次我们不走那条路。

我们用简单的 `HashMap` 作缓存：

```rust
struct App {
  config: Config,
  db: Db,
  cache: HashMap<u32, Widget>,
}
```

并且需要修改 `get_widget` 方法，如果缓存中有值，就从缓存返回：

#listing(highlight: "3,5,7-9,22-23")[
```rust
impl App {
  pub fn get_widget(
    &mut self,
    id: u32,
  ) -> io::Result<Option<&Widget>> {

    if self.cache.contains_key(&id) {
      let widget = self.cache.get(&id).unwrap();
      return Ok(Some(widget));
    }

    let key = id.to_be_bytes();
    let value = match self.db.load(&key)? {
      None => return Ok(None),
      Some(it) => it,
    };
    let widget: Widget =
      bincode::deserialize(&value).map_err(|it| {
        io::Error::new(io::ErrorKind::InvalidData, it)
      })?;

    self.cache.insert(id, widget);
    let widget = self.cache.get(&id).unwrap();

    Ok(Some(widget))
  }
}
```
]

最大的变化是 `&mut self`。即使只是读取 widget，也需要修改 `cache`，而获得这种能力的最简单方法，就是要求独占引用。

我想论证的是，这条阻力最小的路不会通向好的地方。具有下面这种形状的方法有#emph[许多]问题：

```rust
fn get(&mut self) -> &Widget
```

#emph[第一]，这样的方法相互冲突。例如，下面的代码不行，因为会试图两次独占地借用 app。

```rust
let app: &mut App = ...;
let w1 = app.get_widget(1)?;
let w2 = app.get_widget(2)?;
```

#emph[第二]，`&mut` 方法甚至与 `&` 方法也冲突。天真地看，既然 `get_widget` #emph[返回]的是共享引用，我们似乎应当能调用 `&` 方法。所以，可能会预期这样的代码能行：

```rust
let w: &Widget = app.get_widget(1)?.unwrap();
let c: &Color = &app.config.main_color;
```

可惜不行。Rust 的借用检查器不区分 `mut` 与非 `mut` 的生命周期（这有充分的理由：区分它们是不可靠的）。所以，虽然 `w` 只是 `&Widget`，但它的生命周期与 `&mut self` 上的相同，因此只要 widget 存在，app 就一直处于可变借用状态。

#emph[第三]，也许是最重要的一点，`&mut self` 会像病毒一样传播：程序中的大多数函数都开始要求 `&mut`，你就失去了类型系统对只读操作与读写操作的区分。“这个函数只能修改缓存”与“这个函数能修改一切”之间没有了区别。

#emph[最后]，就连实现 `get_widget` 也不愉快。你们当中经验丰富的 Rust 程序员，看到不必要地重复查找散列映射，可能会浑身不自在。但试图借助 entry API 去掉它们，就会碰上借用检查器目前的局限。

来看看怎样更好地解决这个问题！

对这一类问题，总的想法是思考所有权和借用的情形#emph[应当]是什么样子，并设法达到它，而不是仅仅照着编译器的建议去做。也就是说，#emph[大多数]时候，只要按编译器的指引使用 `&mut` 和 `&`，就是通往成功的路，因为事实证明，大多数代码都自然地遵循简单的别名规则。但也有例外，重要的是认出它们是例外，并利用内部可变性来实现合理的别名结构。

让我们从简化的情形开始。假设只有一个 `Widget` 要处理。这时，我们想要这样的东西：

#listing(highlight: "11")[
```rust
struct App {
  ...
  cache: Option<Widget>,
}

impl App {
  fn get_widget(&self) -> &Widget {
    if let Some(widget) = &self.cache {
      return widget;
    }
    self.cache = Some(create_widget());
    self.cache.as_ref().unwrap()
  }
}
```
]

按现在的写法，这行不通：修改 `cache` 需要 `&mut`，而我们非常希望避免它。不过，想想这个模式，感觉它#emph[应当]是有效的：我们在运行时保证了 `cache` 的内容永远不会遭到覆盖。也就是说，在运行时，我们在高亮的那一行#emph[确实]能独占地访问缓存，只是没法向类型系统解释这一点。但可以为此求助于 `unsafe`。而且，Rust 的类型系统足够强大，可以把这种 unsafe 的使用封装成安全的、可以普遍重用的 API。那就引入 #link("https://docs.rs/once_cell")[`once_cell`] crate 来做这件事：

```rust
struct App {
  ...
  cache: once_cell::sync::OnceCell<Widget>,
}

impl App {
  fn get_widget(&self) -> &Widget {
    self.cache.get_or_init(create_widget)
  }
}
```

回到最初的散列映射的例子，可以应用同样的逻辑：只要永远不覆盖、删除或移动值，就可以安全地返回对它们的引用。这由 #link("https://docs.rs/elsa")[`elsa`] crate 来处理：

```rust
struct App {
  config: Config,
  db: Db,
  cache: elsa::map::FrozenMap<u32, Box<Widget>>,
}

impl App {
  pub fn get_widget(
    &self,
    id: u32,
  ) -> io::Result<Option<&Widget>> {
    if let Some(widget) = self.cache.get(&id) {
      return Ok(Some(widget));
    }

    let key = id.to_be_bytes();
    let value = match self.db.load(&key)? {
      None => return Ok(None),
      Some(it) => it,
    };
    let widget: Widget =
      bincode::deserialize(&value).map_err(|it| {
        io::Error::new(io::ErrorKind::InvalidData, it)
      })?;

    let widget = self.cache.insert(id, Box::new(widget));

    Ok(Some(widget))
  }
}
```

第三种情形是有界的缓存。如果需要逐出值，上面的推理就不适用了。如果缓存的用户得到了 `&T`，然后相应的条目被逐出，引用就会悬空。在这种情形下，我们希望缓存的客户共同拥有这个值。用 `Rc` 就能轻松处理：

```rust
struct App {
  config: Config,
  db: Db,
  cache: RefCell<lru::LruCache<u32, Rc<Widget>>>,
}

impl App {
  pub fn get_widget(
    &self,
    id: u32,
  ) -> io::Result<Option<Rc<Widget>>> {
    {
      let mut cache = self.cache.borrow_mut();
      if let Some(widget) = cache.get(&id) {
        return Ok(Some(Rc::clone(widget)));
      }
    }

    let key = id.to_be_bytes();
    let value = match self.db.load(&key)? {
      None => return Ok(None),
      Some(it) => it,
    };
    let widget: Widget =
      bincode::deserialize(&value).map_err(|it| {
        io::Error::new(io::ErrorKind::InvalidData, it)
      })?;

    let widget = Rc::new(widget);
    {
      let mut cache = self.cache.borrow_mut();
      cache.put(id, Rc::clone(&widget));
    }

    Ok(Some(widget))
  }
}
```

总而言之：实现缓存时，阻力最小的路是想出这样的签名：

```rust
fn get(&mut self) -> &T
```

它往往会在以后导致问题。通常更好的做法是采用某种内部可变性，改用下面两者之一：

```rust
fn get(&self) -> &T
fn get(&self) -> T
```

这是一种更一般的效应的实例：尽管用的是“可变性”这个说法，Rust 的引用所跟踪的并不是可变性，而是别名。可变性与独占访问是相关的，但并不完全一致。重要的是识别出需要采用内部可变性的地方，它们往往在架构上很有意思。

要进一步了解别名与可变性之间的关系，我推荐下面两篇文章：

/ Rust：独特的视角: #link("https://limpet.net/mbrubeck/2019/02/07/rust-a-unique-perspective.html")

/ Rust 引用类型的准确思维模型: #link("https://docs.rs/dtolnay/latest/dtolnay/macro._02__reference_types.html")

最后，下面这份文档解释了“借用检查器”的局限（我得补充一句，讲得技巧高超而又幽默）：

/ 螃蟹 Polonius: #link("https://docs.rs/polonius-the-crab/0.2.1/polonius_the_crab/")

就是这些！讨论见 #link("https://old.reddit.com/r/rust/comments/v9xsnb/blog_post_caches_in_rust/")[/r/rust]。
