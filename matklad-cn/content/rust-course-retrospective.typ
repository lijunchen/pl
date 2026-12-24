#import "../common.typ": *

= Rust 课程回顾 <matklad-rust-course-retrospective>

#note[原文：#link("https://matklad.github.io/2019/05/19/rust-course-retrospective.html")[Rust Course Retrospective]，2019 年 5 月 19 日发布。]

上周是#link("https://compscicenter.ru")[计算机科学中心]（Computer Science Center）Rust 课程的最后一周。本文是我教这门课的经验总结。

== 材料

注意，这门课是用俄语讲的 :-)

课程幻灯片以 CC-BY 许可发布在 #link("https://github.com/matklad/rust-course")。如果想进一步了解幻灯片是怎样制作的，请看#link("https://matklad.github.io/2019/05/19/consider-using-asciidoctor-for-your-next-presentation.html")[姊妹篇]（太长不看版：Asciidoctor 比 beamer、Google Docs、slides.com、reveal.js 和 remark 都好）。

YouTube 上有高质量的授课录像：

#link("https://www.youtube.com/playlist?list=PLlb7e2G7aSpTfhiECYNI2EZ1uAluUqE_e")

家庭作业没有公开，不过它是根据《#link("http://www.realtimerendering.com/raytracing/Ray%20Tracing%20in%20a%20Weekend.pdf")[Ray Tracing in One Weekend]》一书设计的。

== 好的方面

教学很难，但很有成就感。教 Rust 尤其让人愉快，因为这门语言设计得非常好，实现的质量也很高。总的说来，我觉得这门课对学生并不特别难。到最后，大多数人都顺利完成了所有作业，而这些作业相当能代表典型的 Rust 代码。

== 困难的方面

有一个极难的主题，还有一个没讲好的主题。

难的是模块系统。许多学生完全被它难住了。很难指出当前（Rust 2018）的模块系统具体难在哪里：每个学生都有各自的困难。

下面选列一些令人困惑之处：

- 不需要把 `foo.rs` 的内容包在 `mod foo { ... }` 中；
- 不需要在 `main.rs` 中加上 `mod lib;`；
- 子模块位于 `parent/child.rs` 文件中，#strong[除非]父模块是 `lib.rs` 或 `main.rs`。

我觉得我对模块的讲解还算可以，包含了所有相关的细节，也讲了底层是怎样运作的。不过看来，光讲解模块还不够：真的需要安排一系列关于模块的练习，并确保所有学生都顺利通过。

我并不认为模块是这门语言最难的特性：高级的生命周期和 `unsafe` 的微妙之处更难。不过，你不会每天都写 `mem::transmute` 或 HRTB，而模块却很早就会碰到。

没讲好的主题是 `Send/Sync`。我当时的说法是：“编译器会自动推断 `Send/Sync`，之后，如果代码会有数据竞争，就编译不过，Rust 是不是很棒？”但这漏掉了关键的一点：在泛型代码中（`impl T` 和 `dyn T` 都是如此），需要自己写出 `: Sync` 约束。家庭作业当然是关于泛型代码的，于是有不少答卷写着（不可靠的）`unsafe impl<T> Sync for MyThing<T>` :-)

== 恼人的方面

眼下很难用 Google 搜到 Rust 的文档，因为 Google 给出的链接指向旧版教程的重定向占位页，让人有一种置身于#link("https://en.wikipedia.org/wiki/Sepulka")[科幻小说]的古怪感觉。我知道这个问题已经修好了，只需等旧版教程的新版本部署上线，但我真希望能早点修好。

版次（edition）也有点恼人。我完全避而不谈 Rust 2015，指望只教闪亮的新东西就行。可是学生自然会去 Google 求助，于是得到过时的信息。

- 许多人用了 `extern crate` 语法；
- `dyn T` 中的 `dyn` 有时漏写；
- 出现过几个 `mod.rs`。

此外，有几个学生的 `Cargo.toml` 中不知怎么没有 `edition = "2015"`。

讨论见 #link("https://www.reddit.com/r/rust/comments/bqlctn/rust_course_retrospective/")[/r/rust]。
