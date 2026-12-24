#import "../common.typ": *

= 下次做演示文稿，不妨试试 Asciidoctor <matklad-consider-using-asciidoctor-for-your-next-presentation>

#note[原文：#link("https://matklad.github.io/2019/05/19/consider-using-asciidoctor-for-your-next-presentation.html")[Consider Using Asciidoctor for Your Next Presentation]，2019 年 5 月 19 日发布。]

我花了好几年寻找一个制作幻灯片的好工具。我试过 LaTeX Beamer、Google Docs、Slides.com 和 reveal.js 的好几个衍生品，都不能让我满意。去年，我偶然发现了 #link("https://github.com/Mogztter/asciidoctor-pdf.js")[Asciidoctor.js PDF]（当时它在 GitHub 上大概只有三颗星），它#emph[完美无缺]。

至少，对我的用途来说它是完美的，你的需求也许不同。我做演示文稿，是为了在#link("https://compscicenter.ru")[计算机科学中心]（Computer Science Center）教授程序设计，所以我的幻灯片里满是代码和项目列表，有时布局还相当复杂。为了便于复习课程材料，幻灯片的信息密度必须很高。

如果想直接看代码，请看我的 Rust 课程幻灯片的仓库：

#link("http://github.com/matklad/rust-course")

顺便说一句，#link("https://matklad.github.io/2019/05/19/rust-course-retrospective.html")[姊妹篇]更详细地谈了这门课程。

== 要求

我对幻灯片的具体要求是：

- 源文件用标记语言书写：我喜欢把幻灯片放在 GitHub 上。
- 便于设置样式和布局。一个好的测试是双栏布局：左边是代码片段，右边是项目列表。
- 最终输出应当是 PDF。我不用动画，但需要幻灯片在不同的计算机上看起来完全一样。

我试过的工具，没有一个完全符合要求。

TeX 虽然适合排公式，但 LaTeX 用来描述文档的结构却相当差劲。出色的 Emacs 模式部分地解决了这个问题，但 `\begin{itemize}` 对一个项目列表来说还是太复杂了。此外，实现的质量也不完美：Unicode 支持需要主动开启，构建过程也很麻烦。

如果想要所见即所得，#link("http://slides.google.com/")[Google Docs] 和 #link("https://slides.com/")[Slides.com] 是相当可靠的选择。事实上，在用 AsciiDoctor 之前，我主要用的就是这两个工具。不过，所见即所得以及随之而来的灵活性不足，是明显的缺点。

我好像从来没有用任何 JavaScript 演示框架做过正式的演示文稿。我肯定试过 #link("https://revealjs.com/")[reveal.js]、#link("https://remarkjs.com/#1")[remark] 和 #link("https://shwr.me")[shower]，但最后还是回到了 Google Docs。主要原因有两个：

- 源语言不够理想：
  - 如果是 Markdown，我很难做出双栏之类的复杂布局；
  - 如果是 HTML，项目列表或强调之类的简单东西又很麻烦。
- 跨浏览器的 CSS。这些框架带有大量 JS 和 CSS，我其实并不需要，却使我难以作各种调整，因为我不是专业的 Web 开发者。

== AsciiDoc 语言

Asciidoctor.js PDF 背后的杀手锏是 AsciiDoc 标记语言。与 Markdown 一样，它是一种轻量级标记语言。我把这个博客从 `.md` 转为 `.adoc` 时，语法上唯一显著的变化是链接，从

```
[some link](http://example.com)
```

变成

```
http://example.com[some link]
```

不过，与 Markdown 和 LaTeX 不同，AsciiDoc 原生支持丰富的层次化文档模型。AsciiDoc 源文件会分析成一棵由带属性的嵌套元素组成的树（历史上，AsciiDoc 就是作为编写 #link("https://docbook.org/")[DocBook] XML 的更简便方式而创造的）。这样，不需要临时拼凑的语法扩展，就能表达复杂的文档结构。此外，它的具体语法给人的感觉非常正交、非常完善。前面已经看到了链接的语法，下面是插入图像的写法：

```
image::assets/logo.svg[alt text]
```

或者插入另一个文件中的片段：

```
include::code_samples/worker.rs[]
```

再举几个例子，吊吊你的胃口（Asciidoctor 有#link("https://asciidoctor.org/docs/user-manual/")[详尽的文档]）：

#listing(cap: [段落])[
```adoc
这是一个段落

[.lead]
这是一个带属性的段落（属性会翻译成 CSS 类）
```
]

这是一个段落

这是一个带属性的段落（属性会翻译成 CSS 类）

#listing(cap: [含有嵌套元素的列表])[
```adoc
* 这是一个项目列表
* 带表格的列表项（+ 用来连接块）
+
|===
|列表里放表格是不是很蠢？| 很可能！
|===
```
]

- 这是一个项目列表

- 带表格的列表项（+ 用来连接块）

  #align(center, table(columns: 2,
    [列表里放表格是不是很蠢？], [很可能！],
  ))

#listing(cap: [含有内联标记的代码])[
```adoc
[source,rust,subs="+quotes"]
----
let x = 1;
let r: &i32;
{
    let y = 2;
    r = [.hl-error]##&y##;  // borrowed value does not live long enough
}
println!("{}", *r);
----
```
]

#pic(image("figures/adoc-hl-error.png", alt: ""))

也就是说，除了通常的语法高亮之外，`&y` 这一小段还包在 `<span class="hl-error">` 之中。这可以用来突出代码中的特定部分，或者像这里这样，用来显示编译器报的错误。

下面是一张复杂幻灯片的例子：

```adoc
[.two-col] <1> <4>
## C++ 与 Rust 中的引用

.C++
- 隐式地创建
- 不是一等对象（`std::reference_wrapper`）
- 并非总是有效

.Rust
- 需要显式的 `&`/[.language-rust]`&mut` 和 `*` <2>
- 普通的对象 <3>
+
[source,rust]
----
let x = 1;
let y = 2;
let mut r: &i32 = &x;
r = &y;
----
- 总是有效
```

#callouts[
+ `.two-col` 设置双栏 flex 布局的 CSS 类。
+ `[.language-rust]` 设置行内 `<code>` 元素的 CSS 类，使 `mut` 得到高亮。
+ 这个列表项包含一段较长的代码。
+ 注意到这些带圈的编号标注了吗？它们是 AsciiDoc 的又一个有用特性！
]

得到的幻灯片如下：

#pic(image("figures/adoc-slide.png", alt: ""))

== 翻译成 HTML

AsciiDoc 标记语言是强大的原语，但怎样把它变成屏幕上的像素？制作幻灯片的难点在于内容的布局：把段落拆成行，对齐图像，安排分栏。正如 #link("https://github.com/asciidoctor/asciidoctor/issues/2972#issuecomment-441475262")[Asciidoctor 的维护者所指出的]，浏览器是极其强大的布局引擎，而 HTML + CSS 是描述布局的一种相当不错的方式。

Asciidoctor.js PDF 正是在这里登场的：只要提供一个函数式风格的访问者，它就能把 AsciiDoc DOM 转换成 HTML。然后由 chromium 把这份 HTML 渲染成 PDF（不过如果你更喜欢，完全可以直接用 HTML 幻灯片）。

生成我的 Rust 课程幻灯片的访问者在这里：

#link("https://github.com/matklad/rust-course/blob/0fe5fea215514f4aaff6ae61bca5ac033fcfe348/lectures/template.js#L1-L63")[https:\//github.com/matklad/rust-course/blob/master/lectures/template.js]

与 reveal.js 不同，我对生成的 HTML 和 CSS 有完全的控制。由于不需要跨浏览器支持，也不需要复杂的动画，我可以写出相对简单的、自己看得懂的现代 CSS。

== 零零碎碎

注意，Asciidoctor.js PDF 是一项比较新的技术（虽然底层的 Asciidoctor 项目#strong[非常]成熟）。因此，我在自己的幻灯片仓库里直接收录了该工具的一个特定版本。

由于中间结果是 HTML，开发流程非常顺畅。借助几个编辑器插件，很容易做到实时预览，还可以用浏览器的开发者工具调试 CSS。我还写了一点点 JavaScript，以便在预览时用键盘在幻灯片之间切换。语法高亮也是我特制的一堆正则表达式 :-)

我担心的一点是，Asciidoctor.js PDF 的技术栈实在太深了。

+ 最初的 AsciiDoc 工具是用 Python 写的。
+ Asciidoctor 是用 Ruby 写的现代增强版重新实现。
+ Asciidoctor.js PDF 借助 #link("https://opalrb.com/")[Opal] 这个从 Ruby 到 JavaScript 的编译器，运行在 NodeJS 上。
+ 用它产生 HTML，再交给 chromium 产生 PDF！

哦，这个博客的语法高亮由 #link("http://pygments.org/")[pygments] 提供，所以 Ruby 还要调用 Python！

这简直是个动物园，但对我来说运行得很可靠！
