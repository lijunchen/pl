#import "../common.typ": *

= 有类型的键 <matklad-typed-key-pattern>

#note[原文：#link("https://matklad.github.io/2018/05/24/typed-key-pattern.html")[Typed Key Pattern]，2018 年 5 月 24 日发布。]

本文要谈的是从弱类型映射中取值的一种模式。它适用于所有静态类型语言，甚至也适用于动态类型语言，不过本文主要针对 Rust。

我写了一个小 crate 来实现这个模式： \
#link("https://github.com/matklad/typed_key")

如果想跳过这些啰嗦话，可以直接去看代码和文档 :)

== 问题

有一个无类型的 `Map<String, Object>`，需要用 `"foo"` 键从中取出一个有类型的 `Foo`。这个无类型的映射往往是某种配置，例如 JSON 文件，但也可以是一个真正的、装着类型擦除后的 `Any` 对象的映射。

如果配置是静态已知的（这很常见），Rust 有一个极好的方案：#link("https://crates.io/crates/serde")[serde]。在 `Config` 结构体前面加上 `derive(Deserialize)`，就可以从 JSON、YML、TOML，甚至直接从#link("https://github.com/softprops/envy")[环境变量]中读取它！

```rust
#[derive(Deserialize)]
struct Config {
    foo: Foo
}

fn parse_config(data: &str) -> Result<Config> {
    let config = serde_json::from_str(data)?;
    Ok(config)
}
```

不过，有时候没法用 serde。例如下面这些情形：

- 需要合并几个来源的配置，这得写一个不简单的 serde 反序列化器；

- 惰性反序列化：在真正用到之前，不想理会无效的值；

- 可扩展的插件架构：各个独立的模块都往共享的全局配置里添加选项，所以事先并不知道配置的形状；

- 处理的是 `Any` 对象，或者根本就不涉及序列化。

== 典型的方案

最简单的做法，就是用字符串字面量取出无类型的对象，并在调用处指明它的类型：

```rust
impl Config {
    fn get<T: Deserialize>(&self, key: &str) -> Result<T> {
        let json_value = self.map.get(key)
            .ok_or_else(|| bail!("key is missing: `{}`", key))?;
        Ok(T::deserialize(json_value)?)
    }
}

...

let foo = config.get::<Foo>("foo")?;
```

其实我觉得，只要这样的代码片段局限在一个模块之内，这种做法就没什么问题。

一个可能的改进，是把常量 `"foo"` 提取为变量：

```rust
const FOO: &str = "foo";

...

let foo = config.get::<Foo>(FOO)?;
```

这样做确实有一些好处：

- 可能打错字的地方变少了；

- 行为从代码（`.get("foo")`）移到了数据（`const FOO`）中，代码因而更容易推理（扫一眼就能看到所有可用的配置选项，并大致了解它们有什么用）；

- 有了一个显而易见的地方来为键编写文档：给常量写文档注释。

理论上虽好，但我个人觉得，在大多数情况下这并不会带来多少实在的好处，尤其是有些常量只用一次的时候。在这种情况下，实现（字面量 `"foo"`）比抽象（常量 `FOO`）更清楚。

== 加上类型

不过，如果把类型与字符串常量关联起来，上面这个模式就会变得强大得多，也有趣得多。想法是，把“用 `"foo"` 键可以取出类型为 `Foo` 的对象”这件事写进类型，使它不可能用来取（比如说）`Vec<String>`。为此，需要加一小撮 #link("https://doc.rust-lang.org/beta/std/marker/struct.PhantomData.html")[`PhantomData`]：

```rust
pub struct Key<T> {
    name: &'static str,
    marker: PhantomData<T>,
}

impl<T> Key<T> {
    pub const fn new(name: &'static str) -> Key<T> {
        Key { name, marker: PhantomData }
    }

    pub fn name(&self) -> &'static str {
        self.name
    }
}
```

现在，就可以把类型知识加到 `"foo"` 字面量上：

```rust
const FOO: Key<Foo> = Key::new("foo");
```

并在 `get` 方法中加以利用：

```rust
impl Config {
    fn get<T: Deserialize>(&self, key: Key<T>) -> Result<T> {
        let json_value = self.map.get(key.name())
            .ok_or_else(|| bail!("key is missing: `{}`", key))?;
        Ok(T::deserialize(json_value)?)
    }
}

...

let foo = config.get(FOO)?;
```

注意，调用处的 turbofish 不见了！而且，前一个模式易于理解的优点也得到了加强：如果既知道配置选项的类型，又知道它的名字，就能相当可靠地预测它会怎样使用。

== 实际代码中的例子

我最早是在 #link("https://github.com/JetBrains/intellij-community/blob/16bfca92199dca383b66c69c3427b4639ea8e213/platform/util/src/com/intellij/openapi/util/Key.java")[IntelliJ] 的代码中遇到这个模式的。它到处使用 #link("https://github.com/JetBrains/intellij-community/blob/16bfca92199dca383b66c69c3427b4639ea8e213/platform/util/src/com/intellij/openapi/util/UserDataHolder.java")[`UserDataHolder`]，这基本上就是 `Map<String, Object>`。插件作者可以借它用各种疯狂的方式扩展内置的对象，但代码很难推理，而类型安全大大改善了这种状况。我还在这个 #link("https://github.com/exonum/exonum/pull/417")[PR] 中把 Exonum 的配置改成了这种模式。那也是插件可扩展的情形，不可能事先定义所有的配置选项。

最后，我为此写了一个小 crate：#link("https://crates.io/crates/typed_key")[`typed_key`] :)

讨论见 #link("https://www.reddit.com/r/rust/comments/8ls25e/blog_post_typed_key_pattern/")[/r/rust]。
