#import "../common.typ": *

= 反对横向滚动 <matklad-horizontal-scroll>

#note[原文：#link("https://matklad.github.io/2025/04/22/horizontal-scroll.html")[Against Horizontal Scroll]，2025 年 4 月 22 日发布。]

下面两篇博客文章有什么共同点（请原谅，我的龙虾属甲壳类同胞们#footnote[译注　指技术链接分享网站 Lobsters（龙虾）的用户，他们自称甲壳类动物。]）？

#pic(image("figures/horizontal-scroll-1.jpg", alt: ""))

#pic(image("figures/horizontal-scroll-2.jpg", alt: ""))

它们在移动设备上都有横向滚动！横向滚动非常使人分心：用拇指纵向滚动时，难免也会横向滚动。只要横向滚动一点点，屏幕的左边就会切掉一条，每行的开头都看不见！

这个问题很难解决，至少我不知道有什么简单可靠的办法。不过，我认为自己的网站不应当有溢出，所以来分享一些我所学到的关于宽度的知识！

== 代码块

一般说来，正文最好相当窄，大约 50–60 个字符。这给编程博客带来了问题：与散文不同，代码需要宽一点。虽然大多数例子最好都保持狭窄，但偶尔还是有一行要超过 60 个字符。我建议接受这一点，允许代码示例比正文更宽。用 CSS 做到这一点并不那么简单，但我从 #link("https://blog.xoria.org") 借来了一种解决办法。

我的 HTML 结构大致是这样的，`body` > `main` > `article` > `section?` > `p`：

```html
<body>
  <main>
    <article>
    <h1>
      反对横向滚动 <time class="meta" datetime="2025-04-22">Apr 22, 2025</time>
    </h1>
    <p>
      下面两篇博客文章有什么共同点（请原谅，我的
      龙虾属甲壳类同胞们）？
    </p>
    <figure class="code-block">
      <pre><code>这里是一堆代码。</code></pre>
    </figure>
    </article>
  </main>
</body>
```

我用下面的 CSS，让正文窄一些，代码适当宽一些：

```css
/* 把 body 的宽度设为希望代码有多宽 */
body {
    max-width: 80ch;
    padding: 2ch;
    margin-left: auto;
    margin-right: auto;
}

/* 然后，限制文章的每个“段落”，使之更窄。
 * 段落就是主 article 标签的任何后代。
 */
article > *,
article > section > *
{ max-width: 55ch; }

/* 最后，让带代码的 figure 不受窄宽度的限制 */
article > section,
article > figure,
article > section > figure
{ max-width: 80ch; }
```

不过，很难强求#emph[所有]代码示例都不超宽，而且有些屏幕太窄，根本就放不下它们。

要解决这个问题，需要确保当代码块太宽而出现横向滚动条时，滚动条只出现在代码块上，而不是出现在整个网站上：

```css
figure.code-block > pre > code {
    overflow-x: auto;
}
```

代码块是横向滚动的主要原因，现在解决了，真是太好了！还剩两个！

== 断词

浏览器可以把文本断成多行，重新排列文章，让它变窄。这要求单词不要太宽。这通常不成问题，除非你是德国人，但有些技术“单词”确实很宽。例如，我喜欢在文章中直接写出 URL，而 url 通常不含空格，不能断成多行，这就会导致滚动条。对这种情形，需要告诉浏览器，可以在任何地方断开它：

```css
p { hyphens: auto; }
a.url { word-break: break-all; }
```

== Flexbox

我遇到的最后一个问题与 flexbox 有关，具体地说，是它的 `min-width` 的语义。如果不显式指定 flex 项的 `min-width`，它就默认为 #display[`min-width: auto`。]这意味着，在确定这一项的#emph[最小]宽度时，段落是#emph[不]断行的！这样，算出的最小宽度，就会比人们自然预期的宽得多。要解决这个问题，就手工覆盖它：

```css
aside.admn > div { flex: 1; min-width: 0; }
```

今天就这么多。为了强调我的观点，也为了声援引发本文的那两篇博客的作者，原文在这里放了一个不带 `word-break` 的 url，好让文章本身也有它所谈论的问题：

#link("https://matklad.github.io/2025/04/22/horizontal-scroll.html")
