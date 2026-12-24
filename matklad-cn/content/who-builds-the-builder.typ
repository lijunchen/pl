#import "../common.typ": *

= 谁来构建构建器？ <matklad-who-builds-the-builder>

#note[原文：#link("https://matklad.github.io/2020/08/12/who-builds-the-builder.html")[Who Builds the Builder?]，2020 年 8 月 12 日发布。]

这是一篇关于构建器模式的短文，或者更确切地说，关于构建器#emph[方法]模式。

太长不看版：如果你有 `Foo` 和 `FooBuilder`，不妨给 `Foo` 加一个 `builder` 方法：

```rust
struct Foo { ... }

#[derive(Default)]
struct FooBuilder { ... }

impl Foo {
    fn builder() -> FooBuilder {
        FooBuilder::default()
    }
}

impl FooBuilder {
    fn build(self) -> Foo { ... }
}
```

更精简的方案是只依靠 `FooBuilder::default` 或 `FooBuilder::new`。这有两个问题：

#emph[第一]，不容易发现。`Foo` 的文档和签名都没有提到 `FooBuilder`，要到别处去找，才知道怎样创建 `Foo`。我记得自己正是因此而困惑，不知道怎样创建 #link("https://docs.rs/globset/0.4.5/globset/struct.GlobSet.html")[`GlobSet`]。相比之下，`builder` 方法就在 `Foo` 上，很可能还是第一个。

#emph[第二]，用起来更烦人，因为需要把 `Foo` 和 `FooBuilder` #emph[都]导入。有了 `Foo::builder` 方法，往往只导入一个就够了，因为不需要写出构建器类型的名字。

案例：

- rust-analyzer 的 #link("https://github.com/rust-analyzer/rust-analyzer/commit/7510048ec0a5d5e7136e3ea258954eb244d15baf")[`TextEdit::build`]。
- std 的 #link("https://doc.rust-lang.org/std/fs/struct.File.html#method.with_options")[`File::with_options`]。
- http 的 #link("https://docs.rs/http/0.2.1/http/request/struct.Request.html#method.builder")[`Request`] 和 #link("https://docs.rs/http/0.2.1/http/response/struct.Response.html#method.builder")[`Response`]。

讨论见 #link("https://www.reddit.com/r/rust/comments/i8kofk/blog_post_who_builds_the_builder/")[/r/rust]。
