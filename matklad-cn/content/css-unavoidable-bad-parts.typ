#import "../common.typ": *

= CSS：无法避开的坏部分 <matklad-css-unavoidable-bad-parts>

#note[原文：#link("https://matklad.github.io/2026/06/04/css-unavoidable-bad-parts.html")[CSS: Unavoidable Bad Parts]，2026 年 6 月 4 日发布。]

这篇勉强算是 CSS 教程，写给需要给网页加样式、但并非 Web 开发者的人。我不是写这种东西的合适人选，既没有时间，也没有经验，倒是更愿意读一本讲这个的书。可惜，我只能在 MDN 里一点点打捞，才学到了这些东西，所以，把目前所知的记录下来，也许有点价值。

CSS、HTML 和 Web API 着实庞大，要成为专业人士，得花上整个职业生涯。好消息是，现代 Web 有一个大小合理、学得会的子集，足以应付编程博客或简单 GUI 之类的简单任务。我没有见过#emph[只]教这个子集的资料，但弄清楚它并不太难。坏消息是，还有一堆讨厌的陷阱会搞乱你的页面，你想都想不到有这种东西，要调试好几天才能弄明白。不过，也没有#emph[那么]糟糕。我对这个网站的样式相当满意，而它只有大约 #link("https://matklad.github.io/css/main.css")[200 行可读的 CSS]。

#strong[好：]HTML5 语义标签名 \
MDN 的#link("https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements")[元素参考]值得浏览一遍。元素并不算多，而有了 `main`、`article`、`nav`、`kbd` 之类的元素，页面的结构就容易组织得多。不那么显而易见的有：

- `ul` 适合任何种类的列表，如 `header > nav` 中的网站各栏目。
- `details` 适合目录（可以查看 MDN 的源代码）。
- `dl`/`dt` 适合成对内容的列表。

#strong[坏：]包装元素 \
随便找个“真正的”网站，“查看源代码”，你会注意到什么东西外面都套着一层又一层的包装元素，于是可能会误以为，布局问题就该靠包装元素来解决。这一点我其实既谈不上同意，也谈不上反对，因为我从来没有写过“生产”CSS。但以我的经验，反过来做要好懂得多：限制自己只用对标记有意义的语义标签，再去想怎样写 CSS 来配合现有的标记。

#strong[坏：]布局 \
这不是 Web 独有的问题，在我所知道的每个 GUI 框架中，布局都很费劲。设想一幅大小固定的光栅图像，以及一段描述它的文字。在矩形的屏幕上，这两个元素有许多种摆法。一般说来，不论宽度和高度是多少，只要总面积够用，总能摆得像样。典型的 GUI 就是由这样的框层层嵌套而成，有很大的“布局自由度”。但问题在于，每个框的布局都会影响其他所有框，因为一般希望各个框恰好相接，既没有空隙，也不重叠。有一个否定性的认识很重要：并不存在#emph[唯一的]布局算法。怎样给 GUI 的框定位置、定大小，没有完全通用的解决办法。不同的系统使用不同的启发式规则，从简单的 #link("https://web.archive.org/web/20210306102303/https://halt.software/dead-simple-layouts/")[RectCut]，到完全通用的#link("https://github.com/inamiy/Cassowary")[约束求解器]，以及#link("https://www.youtube.com/watch?v=UUfXWzp0-DU")[介于两者之间的一切]。所以，很难建立一个思维模型，来说明布局#emph[一般]是怎样工作的。因此，不要去想“怎样在这个系统中做出我要的布局”，而要去想“这个系统允许哪些布局”。

#strong[坏：]浏览器的默认样式 \
先从一篇博客文章光秃秃的（但仍有语义的）HTML 标记说起，不带任何 CSS。在浏览器中打开它，总会显示出#emph[一些东西]。这些内容并不是没有样式的：文字有一定的颜色、字体和大小，标题比正文大，链接带有下划线，等等。这些就是浏览器的默认样式。它们很有帮助！问题是，各个浏览器的默认样式并不相同。所以，即使你写了自己的 CSS，最终结果在你的浏览器中看起来很好，在我这里却可能是另一个样子，因为你可能在不知不觉中依赖了浏览器的默认样式。要命的正是这一点：问题出在你#emph[没有]写的东西上。

一般的解决办法是 #link("https://www.joshwcomeau.com/css/custom-css-reset/")[CSS reset]，也叫规范化：在 CSS 的开头写上一组明确的规则，覆盖默认样式。这不是因为默认样式本身不好，而是因为它们不一致。实践中究竟需要覆盖#emph[哪些]规则，我也不知道，不妨比较几种现成的 CSS reset。

这就触及了一个大问题：究竟#emph[应不应当]给网页加样式？对 Web 平台有两种对立的看法：有些人把它看作一种灵活的、自适应的、以视觉为主的媒介，用来表达设计；另一些人则宁愿 Web 专注于传递内容，怎样呈现由每个用户自己决定。我个人的答案是务实的：没有样式的页面，默认情况下不好用，也不好看。我宁愿生活在另一个世界里，没有 CSS 的页面照样可读；但在现在这个世界里，我认为给内容加上样式是有帮助的。同时，最好允许高级用户使用自己的 CSS。要确保 HTML 标记是合理的，没有为了迁就 CSS 而写得过分（反过来没有关系），并且页面在阅读模式下也能正常使用。

#strong[好：]#link("https://boltcss.com")[无类 CSS] \
样式不可能重置成真正中性的虚无：就算让文字不可见（白色或透明），那也仍然是一种样式。所以，不妨坦然接受这一点：重置之后，直接给常用的 HTML 元素加上样式。例如，要把所有代码片段都设为你最喜欢的字体：

```css
code { font-family: "JetBrains Mono", monospace; }
```

如果使用 `main`、`header`、`footer`、`nav` 标签，不必编写任何 CSS 选择器，就能设置整个页面的布局。当然，这要求 CSS 对 HTML 的结构作出假设。但说到底，这是你的 HTML 和你的 CSS，怎么写都行，要是不喜欢结果，随时可以改！

#strong[坏：]CSS 选择器 \
在编程中，大家已经渐渐达成共识：不信任继承，偏爱组合。而默认的 CSS 就像加强版的继承：网页上的每个设计元素都受到多条规则的影响，而且只要在 CSS 末尾加点东西，就能给现有的元素“打猴子补丁”。CSS 用起来最顺手的，与你真正想做的，不幸并不是一回事。合理的做法有两种：

#enum(numbering: "A)", tight: false,
[认定 CSS 选择器在错误的方向上增加了抽象能力，于是只用无类 CSS 和内联样式：用 Tailwind 之类的东西让内联样式写起来更漂亮，用 JSX 之类的东西（或任何其他支持组合的模板引擎）来避免 HTML 中的重复。],
[使用 #link("https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Nesting")[CSS 嵌套]，避免编写“波及太广”的选择器，逐个组件地加样式：],
)

```css
header { /* 网站页眉 */
    margin-bottom: 2rem;
    & nav {
        /* 页眉中的 nav 特有的样式。 */
    }
}
```

#strong[坏：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/box-sizing")[box-sizing] \
UI 就是层层嵌套的矩形，而布局就是弄清每个矩形该放在哪里，这取决于矩形本身的大小。所以，首先得弄明白，大小究竟#emph[是什么]。可惜，HTML 对大小的默认定义非常不直观：元素的宽度和高度不包括边框和内边距。这会带来出人意料的结果：起初一切看起来都很完美，但只要增加某处的内边距，整个布局就会莫名其妙地移位。因此，#display[`* { box-sizing: border-box; }`]当得起 CSS reset 的第一行。它让元素各自封闭起来，这样，加上边框就只影响局部。

#strong[混乱善良：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Box_model/Margin_collapsing")[边距折叠] \
假设你想在元素周围留出 `8px` 的空隙。你会#emph[以为]应当设置 padding 属性。但这是错的：如果两个这样的元素相邻，它们之间的空隙就会是 `16px`。内边距会相加，使视觉上的空隙比预期的大。你想要的更像是社交距离：如果其中一个人更内向，需要的距离更大，那么两人之间的距离就由这个人决定。`margin` 属性正是这样工作的：两个相邻的边距用 `max` 而不是 `sum` 来合并。边距折叠非常有用，但也可能让你措手不及。例如，我#emph[记得]子元素的边距可以伸到父元素的外面？老实说，我对边距没有很好的直觉，但至少知道得够多，能认出什么时候是它在作怪。

本文的灵感，有一部分也间接来自边距。在 #display[#link("https://jvns.ca/blog/2026/05/15/moving-away-from-tailwind--and-learning-to-structure-my-css-/")[《Moving away from Tailwind, and learning to structure my CSS》]]中，Julia Evans 写道，一般不要给元素本身设置边距，而应当由父元素来控制子元素之间的边距，方法是使用所谓的猫头鹰选择器：

```css
section > *+* {
  margin-top: 1rem;
}
```

也就是说，给 `section` 的所有子元素加上边距，第一个除外。我以前不知道这个办法！而想到边距至今给我带来的种种痛苦，我完全明白为什么要这样做，以及为什么这是个好主意。但让我不甘心的是，除非成为“专业的”Web 开发者，或者对别人的 CSS 框架作逆向工程，否则就学不到这一点。

#strong[坏：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Display/Block_and_inline_layout")[默认的（流式）布局] \
布局通常都很棘手，因为没有通用的“布局算法”，只有一堆特殊情形。但 HTML 实际上是怎样做的呢？我#emph[想]，默认的布局算法可以追溯到 HTML 的起源：它本是一种文档语言，因而过分迁就了撰写论文的需要，即以文字为主，配一些插图，文字可以环绕图片。对博客的正文来说，这其实正是你想要的；但一旦想真正控制页面上各个元素的空间安排，就需要别的东西了，例如……

#strong[好：]#link("https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/CSS_layout/Flexbox")[flexbox] \
有没有 flexbox，真正划分了现代 Web 开发与旧时代。在旧时代，想说一句“这个放在左边，那个放在右边”，你得有 CSS 博士学位，或者用上整套不透明的 CSS 框架。这种布局可以把一系列元素纵向或横向排开，并适应可用的空间。它相当复杂，我得时时查阅 MDN 才能用，不过最后通常总能把事情做成。

#strong[坏：]响应式设计 \
现代 CSS 可以查询屏幕大小，并据此实现条件逻辑，也就是让设计对用户代理的约束作出“响应”。写“真正的”CSS，多半应当用上它，但请注意，HTML #emph[天生]就是响应式的。与 PostScript（PDF）不同，窗口大小改变时，它会自动重排段落。所以，最好避免编写#emph[显式的]响应式规则，只靠布局自己作出合理的安排。例如，这个博客在手机、平板电脑和桌面上看起来都还可以，却没有任何显式的 `@media` 查询。只要无条件地给正文栏设置 `max-width` 就行了。

#strong[守序邪恶：]像素 \
`1px` 做的是你想要的事，却不是它字面上说的事。它#emph[不是]屏幕上一个物理像素的大小，而是对#link("http://inamidst.com/stuff/notes/csspx")[视角]的度量。也就是说，`1px` 在任何屏幕上看起来都应当一样大，至于换算成多少个物理像素，则取决于屏幕大小、像素密度和典型的观看距离。所以，你#emph[可以]放心地用像素来规定一切的大小，不必考虑不同显示器的像素密度。更怪的还在后面：CSS 允许使用厘米或英寸这样的“真实”单位，但它们#emph[也]是角度，因为一切都是用像素来#emph[定义]的。

#strong[双倍加不好：]#link("https://tonsky.me/blog/font-size/")[font-size] \
Flexbox 适合给 UI 元素布局，流式布局用来排文字段落也还行。但具体到每一行、每个字形上，在我看来就是一场灾难，是给新手挖的坑。从基本的说起：如果写 #display[`font-size: 16px`，]那么 `16px` 指的是什么的大小？可惜，答案是“没有什么特别的东西”：它是字形周围一个虚拟框的大小，但这个框并不紧贴字形，字形的大小还会随字体而变。幸好，`font-size-adjust` 属性可以解决这个问题，让 `font-size` 在不同字体之间保持一致。详见以下两篇文章：

- #link("https://matklad.github.io/2025/07/16/font-size-adjust.html")[font-size-adjust 很有用]
- #link("https://tonsky.me/blog/font-size/")[Font size is useless; let’s fix it]

不过，目前 `font-size-adjust` 似乎非常小众，所以，虽然我自己会把 #display[`font-size-adjust: ex-height 0.53;`]紧挨着 `box-sizing` 放，但这样做的页面很少。

`font-size` 的下一个问题，是棘手的默认值。好消息是，在这个属性上各浏览器相当一致，默认值绝大多数都是 `16px`。坏消息是，对有些字体来说，`16px` 可能偏小。不至于完全看不清，但非常接近下限。更糟糕的是，有些#emph[默认]字体特别小。例如，在 Apple 上，#display[`font-family: serif`]看起来比 `sans-serif` 小得多，在 16px 时读起来几乎有些吃力。

能不能直接设置 #display[`font-size: 18px`，]或者任何最适合所选字体的大小？我认为可以，但有一些事项要注意，详见 #display[#link("https://matklad.github.io/2022/11/05/accessibility-px-or-rem.html")[《无障碍：px 还是 rem？》]。]问题在于，现代浏览器有两种办法来放大页面上的文字：

- 缩放，它有专门的 UI 元素、快捷键/手势，可以按页面保存和覆盖，还有全局的默认值。
- 更改默认的 font-size，这是一项全局设置，深埋在配置页面里。

在 CSS 中设置 `font-size` 会使第二种做法失效。

综合起来：不要以为页面上的文字默认就清晰可读，要检查不同的配置。设置 `font-size-adjust`，以减少自由度，并明确 `font-size` 的含义。如果用你选的字体（或用户的默认字体），在 `16px` 的默认 font-size 下看起来很好，就大功告成。否则，就把 `font-size` 设得大一些。之后，还要检查页面在阅读模式下也清晰可读。

#strong[坏：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/line-height")[`line-height`] \
虽然叫这个名字，`line-height` 设置的却不是一行的高度。它是#emph[以同一种字体排版的]一段连续字形的高度。当所有文字都用同一种字体时，两者一致。但如果（例如）有些单词用 `monospace` 字体排版，就会出乎意料。`font-size-adjust` 虽然固定了字形在框内的大小，却没有规定它在框内的相对位置。所以，当两段不同字体的文字在垂直方向上按基线对齐时，它们的 line-height 行框就会相对错开：一个从下面伸出，一个从上面伸出。总的行高因此比预期的大，因为它是两者的并集。要透彻了解这种效应，见

#display[#link("https://iamvdo.me/en/blog/css-font-metrics-line-height-and-vertical-align")[Deep dive CSS: font metrics, line-height and vertical-align]]

#strong[坏：]垂直韵律 \
如果你在网上把这类问题搜得够久，迟早会碰到“垂直韵律”的说法：应当确保不同段落中的行都处于同样的相对位置，哪怕中间有标题、图像等等，就好像网页背后有一张看不见的横格纸。据我所知，这纯粹是玄学，没有用处。#emph[如果]作双栏布局，确实会希望两侧的行对齐，但对单栏布局来说，没有道理为此费尽周折（感谢 #link("https://lobste.rs/s/noahb3/readable_css#c_pre4ii")[\@chrismorgan]）。

#strong[坏：]`word-break` \
流式布局的妙处在于它是动态的。窗口变窄时，文字会自己整整齐齐地重新断行，稍微想一想，才会体会到这是怎样的技术奇迹。在文字只能印死在纸上的时代，第一次见到它跑起来，感觉一定不可思议。但魔法也有局限：只能在空白处或连字点处断行。而有些长的片段，如 `行内代码` 或 URL，可能断不开。这会在移动设备上造成恼人的溢出，而你往往要等文章发布#emph[之后]才会注意到。没有什么绝招能一举解决它，但有一些诀窍，详见 #link("https://matklad.github.io/2025/04/22/horizontal-scroll.html")[#emph[反对横向滚动]]。

#divider

好了……目前我想得起来的就是这些？我再次请求：希望有人写一本 100 页的小书，把 HTML 和 CSS 讲得刚好够用，让人能做出简单的博客，而不会被边距折叠压垮！
