#import "../common.typ": *

= 反对横向滚动 <matklad-horizontal-scroll>

#note[原文：#link("https://matklad.github.io/2025/04/22/horizontal-scroll.html")[Against Horizontal Scroll]，2025 年 4 月 22 日发布。]

下面两篇博客文章有什么共同点（请原谅，我的龙虾属甲壳类同胞们#footnote[译注　指技术链接分享网站 Lobsters（龙虾）的用户，他们自称甲壳类动物。]）？

#pic(image("figures/horizontal-scroll-1.jpg", alt: ""))

#pic(image("figures/horizontal-scroll-2.jpg", alt: ""))

它们在移动设备上都有横向滚动！横向滚动非常使人分心：用拇指作纵向滚动时，必然也会横向滚动。任何程度的横向滚动都会切掉屏幕的左边缘，砍掉每句话的开头！

这个问题很难修正，至少我不知道可靠的简单解决办法。不过，我认为这个网站不应当有溢出，所以让我分享一些自己学到的关于各种东西的宽度的知识！

== 代码块

一般说来，会希望正文相当窄，大约 50–60 个字符。这给编程博客带来了问题：与散文不同，代码希望宽一点。虽然使大多数例子保持狭窄是好主意，但偶尔还是有一行希望比 60 个字符更长。我建议的解决办法是接受这一点，并允许代码示例比正文更宽。用 CSS 来做到这一点不是特别平凡，但我从 #link("https://blog.xoria.org") 借来了一种解决办法。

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

而我用下面的 CSS 来实现窄的正文宽度和适度宽的代码：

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

不过，很难强制#emph[所有]代码示例都符合限制，而且有些狭窄的屏幕，在物理上就放不下它们。

要解决这个问题，需要确保由于代码块太宽而出现横向滚动条时，它只出现在代码块上，而不是出现在整个网站上：

```css
figure.code-block > pre > code {
    overflow-x: auto;
}
```

代码块是横向滚动的主要原因，所以现在修正了它，真是太好了！还剩两个！

== 断词

浏览器可以把文本断成多行，从而重排文章，使它更窄。这要求单词不要太宽。这通常不成问题，除非你是德国人，但有些技术“单词”确实很宽。例如，我喜欢在文章中使用裸 URL，而由于 url 通常不含空格，不能把它们断成多行，这就会导致滚动条。对这种情形，需要告知浏览器，可以在任何地方断开它：

```css
p { hyphens: auto; }
a.url { word-break: break-all; }
```

== Flexbox

我遇到的最后一个问题与 flexbox 有关。具体地说，是它的 `min-width` 的语义。如果不显式指定 flex 项的 `min-width`，它就默认为 #display[`min-width: auto`。]这意味着，这一项可以占据的#emph[最小]宽度，是在#emph[不]把段落断成多行的情况下确定的！这样，元素计算出的最小宽度，就会比自然预期的宽得多。要修正它，就手工覆盖它：

```css
aside.admn > div { flex: 1; min-width: 0; }
```

今天就这么多。为了强调我的观点，也为了声援引发本文的那两篇博客的作者，原文在这里放了一个不带 `word-break` 的 url，以确保文章本身就有它所谈论的问题：

#link("https://matklad.github.io/2025/04/22/horizontal-scroll.html")
