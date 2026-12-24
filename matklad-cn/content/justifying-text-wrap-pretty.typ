#import "../common.typ": *

= 为 text-wrap: pretty 作两端对齐 <matklad-justifying-text-wrap-pretty>

#note[原文：#link("https://matklad.github.io/2026/02/14/justifying-text-wrap-pretty.html")[Justifying text-wrap: pretty]，2026 年 2 月 14 日发布。]

2025 年，软件开发的世界中发生了真正具有里程碑意义的事。Safari 交付了 `text-wrap: pretty` 的一种合理实现：#display[#link("https://webkit.org/blog/16547/better-typography-with-text-wrap-pretty/")。]我们离尖端的 15 世纪技术越来越近了。美丽的段落！

#pic(image("figures/justifying-text-wrap-pretty-Gutenberg-bible-Old-Testament-Epistle-of-St-Jerome.jpg", alt: "古腾堡圣经旧约，圣哲罗姆的书信"))

我们还没有完全到达那里，因此有了这份 bug 报告。

#divider

要把文本断成行，以形成给定宽度的段落，天真的方法是贪心：如果下一个单词放得下，就把它加到当前行，否则另起一行。结果不太可能漂亮：有时，值得试着在一行中多挤进一个单词，使各行总体上更均衡。约翰内斯·古腾堡手工地做这种事，得到了上面那一页美丽的书页。1981 年，Knuth 和 Plass 想出了用动态规划来教计算机做这件事的方法，用于 TeX 的断行。

令人费解的是，直到 2025 年，浏览器一直坚持使用天真的贪心算法，使一代又一代网络用户忍受丑陋的排版。公平地说，浏览器中的问题，比古腾堡、Plass 和 Knuth 所解决的更难。在印刷中，页面的大小是固定的，所以可以离线地一次性算出最优的断行。在网络环境中，窗口的宽度是任意的，甚至会动态地改变，所以断行必须是“在线”的。另一方面，21 世纪的浏览器拥有的计算资源，比 1980 年甚至 1450 年时多了一点！

#divider

使各行的字符数大致相等，只是通往美丽段落的半途。无论怎样尝试，长度都不会完全相同，所以，如果想使页面的左右两边都对齐，还需要稍微调整单词之间的空格。在 CSS 中，#display[`text-wrap: pretty`]要求浏览器以聪明的方式选择断行，使各行大致相等，而 #display[`text-align: justify`]则调整空白，使它们恰好相等。

虽然 Safari 是第一个交付 `text-wrap` 的非玩笑实现的浏览器，但它与 `text-align` 的组合看起来很丑，正如你在原文页面中所看到的那样。具体丑在哪里？单词之间的空白大得不成比例。下面是同一个两端对齐的段落，分别使用和不使用 `text-wrap: pretty`：

#two-col(
[
#pic(image("figures/justifying-1.png", alt: ""))
],
[
#pic(image("figures/justifying-2.png", alt: ""))
],
)

使用贪心断行时，这个段落碰巧看起来还行。但“聪明的”算法决定给它增加整整一行，这就要求按比例地撑大所有的空白。在

```css
p {
    text-wrap: pretty;
    text-align: justify;
}
```

中，单独使用任何一个，看起来都不错。只是两者的组合有问题。

#divider

这种行为是实现的自然结果。据我理解，动态规划的评分函数力求使每行接近目标宽度，并对偏差作惩罚。关键在于，段落的实际最大宽度是固定的：行可以任意地短，却不能更长，否则就会溢出。因此，动态规划把目标宽度设得比段落稍窄一点。这样，既可能不足，也可能超出，从而使总体上更均衡。正如#link("https://webkit.org/blog/16547/better-typography-with-text-wrap-pretty/#:~:text=And%20here’s%20how%20the%20same%20text%20looks")[原来的文章]所说：

#quote(block: true)[
浏览器力求在文本框的最大限度之前就给每一行换行。它在这个范围内换行：肯定在品红色线之后，也肯定在红线之前。

#pic(image("figures/justifying-text-wrap-pretty-demo-2-light.png", alt: ""))
]

但如果随后一路对齐到红线，系统性的超出就会表现为过宽的词间空格！

WebKit 的开发者们，你们领先所有人交付了这项特性，太棒了，请修正这个小褶皱，使我能让自己的博客看起来像我一直以来所希望的那样 ;-)
