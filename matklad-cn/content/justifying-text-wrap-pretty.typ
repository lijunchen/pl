#import "../common.typ": *

= 为 text-wrap: pretty 作两端对齐 <matklad-justifying-text-wrap-pretty>

#note[原文：#link("https://matklad.github.io/2026/02/14/justifying-text-wrap-pretty.html")[Justifying text-wrap: pretty]，2026 年 2 月 14 日发布。]

2025 年，软件开发的世界中发生了一件真正具有里程碑意义的事：Safari 交付了 `text-wrap: pretty` 的一种像样的实现：#display[#link("https://webkit.org/blog/16547/better-typography-with-text-wrap-pretty/")。]我们离尖端的 15 世纪技术越来越近了。多么美丽的段落！

#pic(image("figures/justifying-text-wrap-pretty-Gutenberg-bible-Old-Testament-Epistle-of-St-Jerome.jpg", alt: "古腾堡圣经旧约，圣哲罗姆的书信"))

我们还没有完全做到，所以有了这份 bug 报告。

#divider

要把文本断成一行一行，形成给定宽度的段落，最朴素的方法是贪心：如果下一个单词放得下，就加到当前行，否则另起一行。这样的结果不大可能漂亮：有时，在某一行中多挤进一个单词，会使各行总体上更均衡。约翰内斯·古腾堡就是手工这样做的，才有了上面那一页美丽的书页。1981 年，Knuth 和 Plass 想出了用动态规划教计算机做这件事的方法，用于 TeX 的断行。

令人费解的是，直到 2025 年，浏览器一直坚持使用朴素的贪心算法，使一代又一代网络用户忍受丑陋的排版。公平地说，浏览器面对的问题，比古腾堡、Plass 和 Knuth 所解决的更难。在印刷中，页面的大小是固定的，所以可以离线算出最优的断行，一劳永逸。而在网页上，窗口的宽度是任意的，甚至会动态地改变，所以断行必须是“在线”的。不过话说回来，21 世纪的浏览器拥有的计算资源，毕竟比 1980 年，甚至比 1450 年，要多那么一点！

#divider

让各行的字符数大致相等，离美丽的段落还只走了一半的路。无论怎样努力，各行的长度都不会完全相同。所以，如果想让页面的左右两边都对齐，还需要稍微调整单词之间的空格。在 CSS 中，#display[`text-wrap: pretty`]要求浏览器聪明地选择断行，使各行大致相等，而 #display[`text-align: justify`]则调整空白，使它们恰好相等。

虽然 Safari 是第一个认真实现了 `text-wrap` 的浏览器，但它与 `text-align` 的组合看起来很丑，正如你在原文页面中所看到的那样。具体丑在哪里？单词之间的空白大得不成比例。下面是同一个两端对齐的段落，分别使用和不使用 `text-wrap: pretty`：

#two-col(
[
#pic(image("figures/justifying-1.png", alt: ""))
],
[
#pic(image("figures/justifying-2.png", alt: ""))
],
)

用贪心断行时，这个段落碰巧看起来还行。但“聪明的”算法决定多加整整一行，所有的空白就得按比例撑大。在

```css
p {
    text-wrap: pretty;
    text-align: justify;
}
```

中，单独使用任何一个，看起来都不错，只是两者的组合有问题。

#divider

从实现来看，出现这种行为是自然的。据我理解，动态规划的评分函数力求让每行接近目标宽度，偏离就要扣分。关键在于，段落的实际最大宽度是固定的：行可以短到任意程度，却一点也不能更长，否则就会溢出。因此，动态规划把目标宽度设得比段落稍窄一点。这样，各行既可以稍短，也可以稍长，总体上就更均衡。正如#link("https://webkit.org/blog/16547/better-typography-with-text-wrap-pretty/#:~:text=And%20here’s%20how%20the%20same%20text%20looks")[原来的文章]所说：

#quote(block: true)[
浏览器不会等到文本框的最大宽度才换行，而是力求提前一些。它在这个范围内换行：肯定在品红色线之后，也肯定在红线之前。

#pic(image("figures/justifying-text-wrap-pretty-demo-2-light.png", alt: ""))
]

但如果随后又把每一行都拉伸到红线，这种系统性的偏差，就会表现为词间空格过宽！

WebKit 的开发者们，你们领先所有人交付了这项特性，太棒了！请把这个小褶皱也熨平吧，好让我的博客终于能变成我一直想要的样子 ;-)
