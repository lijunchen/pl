#import "../common.typ": *

= 面向数据的写博客 <matklad-dta-oriented-blogging>

#note[原文：#link("https://matklad.github.io/2023/11/07/dta-oriented-blogging.html")[Data Oriented Blogging]，2023 年 11 月 7 日发布。]

本文介绍这个博客是怎样搭建的。重点不在具体的技术工具，而在背后的原则和想法，我真希望自己早些把它们说清楚。

#quote(block: true, attribution: [#link("https://youtu.be/rX0ItVEVjHc?si=2IzGZSFKsi1xkls8&t=780")[孙子]])[
不理解数据，就不理解问题。
]

从物理上看，典型的博客就是一个目录，其中的 `.html` 和 `.css` 文件可以通过 HTTP 访问。要得到这些文件，最简单的办法就是手写。有时这样就够了，但往往不够。

博客如果有多个页面，通常会有一些共同的元素：页眉、页脚、样式等等。要让样式一致，#emph[可以]在每次添加页面时复制粘贴现有的页面，但这样改起来就难了：布局在某一时刻一致还不够，几乎总是希望以后修改时也能处处一致。

手写 html 的第二个问题是，有些部分手写起来非常烦人。例如，带有语法高亮的代码片段需要相当多的标签。

最后，手写 html 不见得最方便。用 `*` 写的无序列表，看起来当然比 `<ul><li></li></ul>` 更舒服！

所以，博客通常是某种脚本（程序）：它读取以某种轻量标记语言（通常是 Markdown）写成的内容，写出 HTML。由于大多数博客都很相似，可以把这样的脚本推广、抽象，得到的东西就叫“静态网站生成器”。我不太喜欢这个术语，因为它听起来比问题本身更复杂，而问题不过是读取 `.md` 文件，写出 `.html` 文件。

静态网站生成器是#dfn[模板方法]模式的一个例子：框架提供总体的控制流，同时留出大量的扩展点来定制行为。模板方法可以重用一部分代码，代价是控制流变得隐晦而间接。如果一个模板方法有许多不同的调用处，而又很少（甚至没有）复杂的定制，这种模式就很划算。反过来，如果模板方法只有一个调用处，又作了高度的定制，那多半应当通过重构把它去掉，改用直接的控制流。

如果你要维护几十个大体相同的网站，当然需要静态网站生成器。如果只有一个网站要维护，不妨考虑自己来写这套脚手架。

如果你选择 SSG（静态网站生成器），请仔细看看它的扩展机制，以免陷入这样的境地：一件事“手工”怎样做你很清楚，SSG 却不够灵活，表达不出来。灵活的 SSG 通常有办法把用户代码注入处理过程，供人随意定制。因此，对于用没有 eval 的语言（如 Go 和 Rust）实现的静态网站生成器，我有些怀疑。只要它们恰好满足你的需要，用起来可能非常好。可是，一旦需要自带功能之外的定制，你可能会发现根本做不到。复杂性在这里会突然跳上一个台阶。

注意，我#emph[不是]说每个网站都需要定制插件。大多数网站（至少大多数维护良好的网站）用相当朴素的配置就很好。我说的其实是风险：你需要某种很不寻常的东西，这种可能性很小，但不为零。而万一你的需求恰好超出了 SSG 现有的定制选项，绕过去的代价可能非常高。

我只需要维护这一个博客，又想自由地试验一些相当定制的东西，所以对我来说，自己写脚手架脚本更合理。

== 最适合的工具

从一种文本格式转换为另一种，不怎么耗费资源，并行化也轻而易举。但这需要与字符串、日期、文件系统之类打不少交道，所以更适合用高级一些的程序设计语言。不过，压倒一切的考虑是稳定性：博客通常没有人天天维护，而最让人分心的，莫过于还没动笔就得先把工具理顺。

我希望能推荐一种稳定的高级脚本语言，但据我所知，还没有这样的语言。Python 只要一涉及安装依赖就会散架。虽然我强烈推荐#link("https://www.b-list.org/weblog/2022/may/13/boring-python-dependencies/")[#emph[乏味的依赖管理]]一文，但你还得知道需要 `pip-compile` 这么一个额外的工具，而这已经是多余的了。Node 添加依赖倒是没问题，但要跟上依赖的更新就很难（在 Node.JS 中，是依赖在管理你）。我对 Ruby 了解不多，但在这个博客的 Jekyll 时代，我从来没有学会怎样把 `bundler`（还是 `gem`？）配置为默认使用项目本地的依赖。

因此，我认为这项任务选用 Go 或 Rust 是合理的。没错，摆弄 Markdown 本不必用这么啰嗦的语言，但它们的实现质量非常好，而在这里，最重要的就是实现质量。

这个博客用的是 #link("https://deno.land")[Deno]。Deno 有望成为我所期盼的那种脚本环境：#display[#link("https://matklad.github.io/2023/02/12/a-love-letter-to-deno.html")]

除了总体的实现质量，它还特别擅长 web 方面的东西。它自带不少额外的便利，如文件系统监视和热重载，还有权限系统，能发现读错、写错文件之类的失误。目前，推荐 Rust 和 Go 而不推荐 Deno 的唯一理由是，Deno 还相当年轻，在我看来还需要一些时间，才能成长为“乏味的技术”。

选好了语言，输入应当采用哪种文本格式？

== 数据输入

最典型的选择是 Markdown。Markdown 总体上……还行，但它确实有一个相当突出的缺陷：原版的 Markdown 不允许自定义元素。快捷键就是自定义元素的一个例子，如 #kbd("ctrl + c")。在原版的 Markdown 中，没有任何语法能表明“这是我的自定义元素”。可以加入语法扩展，但这样每个自定义元素都需要新的语法。或者，也可以使用支持通用扩展性的 Markdown 方言，如 #link("https://pandoc.org/MANUAL.html#extension-fenced_divs")[Pandoc Markdown] 或 #link("https://mdxjs.com")[MDX]。

另一个有意思的选择，是用带有自定义标签的 HTML 作为源数据格式。手写一部分 HTML，并不等于所有的 HTML 都得手写：脚本可以把手写的 HTML 脱糖，变成供浏览器使用的更啰嗦的形式。例如，文章的源文件可以包含这样的片段：

```html
<listing lang="rust">
fn main() {
    println!("Hello, World!")
}
</listing>
```

然后，脚本读取并分析这段 HTML，产生相应的 `pre > code` 和一锅语法高亮标签。

如果最看重稳定性，我会推荐 HTML。如今，许多编辑器自带 #link("https://emmet.io")[emmet]，编写 HTML 也就没有那么可怕了：

#video("https://user-images.githubusercontent.com/1711539/281008432-9c84db2c-66ca-4c77-9551-b1584d40284d.webm", loop: true)

但是，如果有一种可扩展的轻量标记语言，既有 Markdown 简洁的语法和可口的语法糖，又有 HTML 的扩展性和灵活性，就像#link("https://matklad.github.io/2022/10/28/elements-of-a-great-markup-language.html")[#emph[出色的标记语言的要素]]中所说的那样，岂不是很棒？其实差不多已经有了：#display[#link("https://djot.net")]

Djot 与 Deno 很像：它采纳久经考验的好想法，并且没有把实现搞砸。但它目前也还是新兴的技术，连 1.0 都没有到，使用时风险自负。

== 数据输出

输出显然必须是 HTML，但生成 HTML 的方法有许多，这个问题也并没有完全解决。通常的做法是使用某种文本模板，但这从根本上就错了：#display[#link("https://www.devever.net/~hl/stringtemplates")]

在这个问题上，数据的形状不是字符串，而是树。

对博客来说，幸运的是，之所以要用正确的做法，主要是为了防范 XSS。博客通常不包含用户提交的内容，所以在转义上可以马虎一些。也就是说，如果你的语言支持#link("https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals")[字符串插值]，拿来当模板引擎可能就够了。这个博客就是这样做的：只用 TypeScript 的反引号。

令人心痒的是，正确的做法明明就在眼前，却#emph[偏偏]够不着。我们现在有了 JSX，也就是“写代码来产生树”的正确做法。可惜，我认为它目前还不能拿来就用。#link("https://docs.deno.com/runtime/manual/advanced/jsx_dom/jsx#jsx-import-source")[Deno 文档]提到某种“新的”JSX API，已有初步的支持。但我也没有找到内建的（或者显然是官方认可的）方法，能在写入 `.html` 文件时把我的 JSX 转换为字符串。

== 外观

只产生 HTML 还不够，它还必须好看。下面这样我是没法接受的：

#display[#link("https://danluu.com/input-lag/")]

在 16:9 的屏幕上，这完全没法读。这样做也许有个很好的连带效果（来的人显然是冲着内容，而不是冲着样式），但是，说真的，就是不行 :-)

平心而论，这是浏览器（也就是向后兼容性）的过错：理想情况下，没有样式的 HTML 也应当好看，有合理的最大宽度，默认的正文字号也略大于 16px。我很希望能有某种 `<style modern/>` 标签，用来启用一套新的默认 css 规则：它在各浏览器之间保持一致（从而不需要 CSS 重置），并让不带 class 的 HTML 也易于阅读。可惜没有，我们只好自己为浏览器提供最低限度的 CSS。

好消息是，如今这没有那么难了。我刚开始编程时，web 开发相当晦涩，#emph[大体上]就是各种巧妙的 hack，如表格和浮动。那时候，我觉得自己没有资格写 CSS。

今天，规格说明已经演化得好用多了（虽然边边角角有些庞杂），浏览器也统一得多，所以连我也能做出还算像样的东西。这里有几条生存诀窍：

- 对小规模的东西，web 内建的技术就够用。HTML 和 CSS 绰绰有余；React、css 处理器、转译器之类的，可以用，但不一定需要。
- #link("https://developer.mozilla.org/en-US/docs/Web/HTML")[MDN 文档]非常棒。
- 要弄懂小范围的布局，有两样东西必须知道：#link("https://developer.mozilla.org/en-US/docs/Web/CSS/box-sizing#border-box")[`box-sizing: border-box`]，以及#link("https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_box_model/Mastering_margin_collapsing")[边距折叠]。
- #link("https://developer.mozilla.org/en-US/docs/Learn/CSS/CSS_layout/Flexbox")[Flexbox] 是现代的、直观的方法，适合大范围的布局。
- 可惜，CSS 重置/规范化还是少不了。浏览器自带各种元素的默认 CSS 规则，而各浏览器的规则有时不同，需要在自己写的 css 中明确地覆盖。遗憾的是，除此之外我所知不多，但从 #link("https://github.com/sindresorhus/modern-normalize") 入手似乎不错。

#divider

最后，回到开头的那个说法：典型的博客是一个目录，里面有一批 .html 和 .css 文件。其实不然。HTTP 的请求和响应与文件系统的内容之间，并没有物理上的联系。那只是一个细腰，是许多不同的 HTTP 服务器共同采用的约定，让人能方便地定制 HTTP 响应，说到底又是一个模板方法模式。不过，这个细腰非常成功：它完全融入了背景，除非你刻意去找，否则根本看不见它。
