#import "../common.typ": *

= CSS：无法避开的坏部分 <matklad-css-unavoidable-bad-parts>

#note[原文：#link("https://matklad.github.io/2026/06/04/css-unavoidable-bad-parts.html")[CSS: Unavoidable Bad Parts]，2026 年 6 月 4 日发布。]

一篇代用的 CSS 教程，写给需要给网页加样式、但不是网页开发者的人。我不是写这种东西的合适人选，因为既没有时间，也没有经验。我更愿意读一本关于它的书。唉，我不得不通过在 MDN 中打捞来学习所有这些东西，所以，也许把目前所知的记录下来是有价值的。

CSS、HTML 和 Web API 真的非常庞大，要成为专业人士，需要整个职业生涯。好消息是，现代的网络有一个大小合理的、可以学会的子集，足以应付编程博客或简单 GUI 之类的简单任务。我没有见过#emph[只]教这个子集的资源，但弄清它并不太难。坏消息是，还有一组讨厌的陷阱，它们会搞乱你的页面，你不会怀疑它们存在，并且需要调试好几天才能弄清。不过，它没有#emph[那么]糟糕。我对这个网站的样式相当满意，而它只有大约 #link("https://matklad.github.io/css/main.css")[200 行可读的 CSS]。

#strong[好：]HTML5 语义标签名 \
MDN 的#link("https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements")[元素参考]值得浏览一遍。元素没有那么多，而像 `main`、`article`、`nav`、`kbd` 这样的东西，使组织页面的结构容易得多。不那么显然的有：

- `ul` 用于任何种类的列表，如 `header > nav` 中的网站各部分。
- `details` 用于目录（可以查看 MDN 的源代码）。
- `dl`/`dt` 用于由对构成的列表。

#strong[坏：]包装元素 \
如果在任何“真正的”网站上“查看源代码”，会注意到一切都有一层又一层的包装元素，所以可能会误以为包装元素就是解决布局问题的方法。我其实既不能同意也不能反对，因为我从来没有写过“生产”CSS，但以我的经验，反过来做要容易理解得多：限制自己只使用在标记上有意义的语义标签，然后想出适用于现有标记的 CSS。

#strong[坏：]布局 \
这不是网络独有的问题，在我所知道的每个 GUI 框架中，布局都很费劲。想象一幅大小固定的光栅图像，以及一段描述它的文字。在屏幕的矩形上，有许多方式来安排这两个元素。一般说来，对每个给定的宽度和高度，只要总面积足够，都可以做得不错。典型的 GUI 是由这样的框构成的层次结构，具有大量的“布局自由度”。但问题在于，每个框的布局都影响所有其他框的布局，因为一般希望所有框都恰好相接，没有空隙，也不重叠。一个重要的否定性认识是，#emph[那个]布局算法并不存在。对 GUI 框的定位和确定大小，没有完全一般的解决办法。不同的系统使用不同的启发式规则来做这件事，从简单的 #link("https://web.archive.org/web/20210306102303/https://halt.software/dead-simple-layouts/")[RectCut]，到完全一般的#link("https://github.com/inamiy/Cassowary")[约束求解器]，以及#link("https://www.youtube.com/watch?v=UUfXWzp0-DU")[介于两者之间的一切]。很难得到关于布局#emph[一般]怎样工作的思维模型。所以，不要思考“怎样在给定的系统中做出我的布局”，而应当思考“这个系统允许哪些可能的布局”。

#strong[坏：]浏览器的默认样式 \
让我们从博客文章的光秃秃的（但仍有语义的）HTML 标记开始，不带任何 CSS。如果在浏览器中打开它，会显示出#emph[某种东西]。内容并不是没有样式的：文本有特定的颜色、字体和大小。标题比正文大，链接带有下划线，等等。这些是浏览器的默认样式。它们有帮助！问题是，这些样式在不同的浏览器之间不同。所以，即使你加上了自己的 CSS，最终结果在你的浏览器中看起来很好，我看到的也可能不同，因为你可能在不知情的情况下依赖了浏览器的默认样式。最后这一点是致命的：问题出在你#emph[没有]写的东西上。

这里的一般解决办法是 #link("https://www.joshwcomeau.com/css/custom-css-reset/")[CSS reset]，即规范化：以一组显式的规则作为 CSS 的开头，覆盖默认样式。不是因为默认样式天生就坏，而是因为它们不一致。我不知道在实践中需要覆盖#emph[哪]一组规则，比较几种现有的 CSS reset 是好主意。

这触及了一个大问题：#emph[应不应当]给网页加样式？对 Web 平台有两种相互竞争的看法：有些人把它看作灵活的、自适应的、主要是视觉性的媒介，用来表达设计；另一些人则宁愿网络专注于传递内容，允许每个用户定制其呈现方式。我个人在这里的答案是务实的：默认情况下，没有样式的页面可用性差，看起来也糟糕。我更喜欢没有 CSS 的页面照样可读的世界，但在这个世界中，我认为给内容加上样式是有帮助的。同时，允许高级用户带上自己的 CSS 是好主意。要确保 HTML 标记是合理的，确保没有使 HTML 过度拟合 CSS（反过来没有关系），并确保页面在阅读模式中可用。

#strong[好：]#link("https://boltcss.com")[无类 CSS] \
不能把样式重置为真正中性的虚无：即使使文本不可见（白色或透明），它仍然是一种样式。所以，不妨拥抱这一点：在重置之后，直接给常用的 HTML 元素加上样式。例如，要为所有代码片段设置最喜欢的字体：

```css
code { font-family: "JetBrains Mono", monospace; }
```

如果使用 `main`、`header`、`footer`、`nav` 标签，不必编写任何 CSS 选择器，就可以设置整个页面的布局。当然，这要求在 CSS 中对 HTML 的结构作出假设，但是，这是你的 HTML 和你的 CSS，你可以随意，而如果不喜欢结果，总是可以改变它！

#strong[坏：]CSS 选择器 \
在编程中，我们集体转变了看法，不信任继承而偏爱组合。默认的 CSS 就像增压的继承，网页上的每个设计元素都受到多条规则的影响，而且总是可以通过往 CSS 中追加来给现有元素“打猴子补丁”。CSS 所提供的能力与你真正想做的事之间，存在不幸的差距。两种合理的做法是：

#enum(numbering: "A)", tight: false,
[得出结论：CSS 选择器沿着错误的轴增加了抽象能力，并坚持使用无类 CSS 和内联样式，用 Tailwind 之类的东西使内联样式写起来更漂亮，用 JSX 之类的东西（或任何其他支持组合的模板引擎）来避免 HTML 中的重复。],
[使用 #link("https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Nesting")[CSS 嵌套]来避免编写“影响深远的”选择器，并逐个组件地加样式：],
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
UI 是递归的矩形，布局是弄清每个矩形放在哪里的过程，而它由矩形本身的大小决定。所以，理解大小是#emph[什么]相当基本。可惜，在 HTML 中，大小的默认定义非常不直观：元素的宽度和高度不包括元素的边框和内边距，这会导致出人意料的结果：起初一切看起来都很完美，但增加某处的内边距，会意外地使整个布局移位。因此，#display[`* { box-sizing: border-box; }`]值得成为 CSS reset 的第一行。它使元素封装起来，这样，加上边框就只是局部的改动。

#strong[混乱善良：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Box_model/Margin_collapsing")[边距折叠] \
假设你想在元素周围留出 `8px` 的空隙。你会#emph[以为]需要设置 padding 属性。但这是错的：如果有两个这样的元素相邻，它们之间的空隙就会是 `16px`。内边距会相加，造成比预期更大的视觉空隙。你想要的是更类似于社交距离的东西，在那里，如果其中一个人更内向，这个人的更大的排斥半径就决定了距离。而 `margin` 属性就是这样工作的。两个相邻的边距用 `max` 而不是 `sum` 来组合。边距折叠非常有用，但可能会使你惊讶。例如，我#emph[认为]子元素的边距可以伸出父元素的边距之外？老实说，我对边距没有良好的直觉理解，但所知足以让我至少识别出它何时是问题所在。

边距也是本文的间接灵感之一。在 #display[#link("https://jvns.ca/blog/2026/05/15/moving-away-from-tailwind--and-learning-to-structure-my-css-/")[《Moving away from Tailwind, and learning to structure my CSS》]]中，Julia Evans 写道，一般不要在元素上设置边距，而应当让父元素来控制子元素之间的边距，方法是使用所谓的猫头鹰选择器：

```css
section > *+* {
  margin-top: 1rem;
}
```

也就是说，给 `section` 的所有子元素加上边距，第一个除外。我以前不知道这一点！而鉴于边距到目前为止给我带来的所有痛苦，我其实明白为什么想这样做，以及为什么这是好主意。但让我不舒服的是，如果不成为“专业的”网页开发者，或者不对别人的 CSS 框架作逆向工程，就学不到这一点。

#strong[坏：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Display/Block_and_inline_layout")[默认的（流式）布局] \
一般说来，布局很棘手，因为没有通用的“布局算法”，只有一堆特殊情形。但 HTML 真正做的是什么？我#emph[认为]，默认的布局算法可以追溯到 HTML 作为文档语言的起源，并过度拟合了制作论文的用例：主要是文本内容，带一些插图，文本可以环绕图片。对博客的正文来说，这其实正是你想要的，但一旦想真正控制页面上各元素的空间安排，就需要不同的东西，例如……

#strong[好：]#link("https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/CSS_layout/Flexbox")[flexbox] \
它真正地把现代网页开发与旧时代区分开来，在旧时代，需要有 CSS 博士学位，或者成熟而不透明的 CSS 框架，才能说“这个放在左边，那个放在右边”。这种布局允许沿纵向或横向安排一系列元素，并适应可用的空间。它相当复杂，我不时时参考 MDN 就不会用 flexbox，但通常最后总能把事情做成。

#strong[坏：]响应式设计 \
现代 CSS 允许查询屏幕大小，并据此实现条件逻辑，即对用户代理的约束作出“响应”的设计。“真正的”CSS 多半应当使用它，但请注意，HTML #emph[天生]就是响应式的。与 PostScript（PDF）不同，当改变窗口大小时，它会自动重排段落。所以，最好避免编写#emph[显式的]响应式规则，而只依靠布局来做合理的事。例如，这个博客在手机、平板电脑和桌面上看起来都还可以，而没有任何显式的 `@media` 查询。只要无条件地在正文栏上设置 `max-width` 就行了。

#strong[守序邪恶：]像素 \
`1px` 做的是你想要的事，但不是它字面上所说的事。它#emph[不是]屏幕上一个物理像素的大小，而是#link("http://inamidst.com/stuff/notes/csspx")[视角]的度量。也就是说，`1px` 在任何屏幕上看起来都应当在感知上相同，它会转换为不同数目的物理像素，取决于屏幕大小、像素密度和典型的观看距离。所以，你#emph[可以]直接用像素来确定一切的大小，而不必考虑不同显示器的像素密度。更怪异的还在后面。CSS 允许使用“真正的”单位，如厘米或英寸，但它们#emph[也]是角度，因为一切都是用像素来#emph[定义]的。

#strong[双倍加不好：]#link("https://tonsky.me/blog/font-size/")[font-size] \
Flexbox 是给 UI 元素布局的好方法。流式布局用来给文本段落布局也还行。但在单独的行和字形的层面上发生的事，在我看来，是灾难，是新手陷阱。让我们从基本的开始：如果写 #display[`font-size: 16px`，]那么 `16px` 是什么的大小？可惜，答案是“没有什么特定的东西”：它是字形周围的虚拟框的大小，但这个框并不紧贴，而且字形的大小随字体而变。幸好，`font-size-adjust` 属性可以修正它，使 `font-size` 在不同字体之间保持一致。详见以下两篇文章：

- #link("https://matklad.github.io/2025/07/16/font-size-adjust.html")[font-size-adjust 很有用]
- #link("https://tonsky.me/blog/font-size/")[Font size is useless; let’s fix it]

不过，目前 `font-size-adjust` 似乎非常小众，所以，虽然我个人会把 #display[`font-size-adjust: ex-height 0.53;`]紧挨着 `box-sizing` 放，但很少有页面这样做。

`font-size` 的下一个问题是默认值这个棘手的问题。好消息是，它是在各浏览器之间相当一致的属性之一，`16px` 是压倒性的默认值。坏消息是，取决于字体，`16px` 可能偏小。并非完全不能辨认，但非常接近下界。更糟糕的是，有些#emph[默认]字体特别小。例如，在 Apple 上，#display[`font-family: serif`]看起来比 `sans-serif` 小得多，在 16px 时读起来几乎不舒服。

可以直接设置 #display[`font-size: 18px`，]或任何最适合所选字体的大小吗？我认为答案是可以，但有一些注意事项。详见 #display[#link("https://matklad.github.io/2022/11/05/accessibility-px-or-rem.html")[《无障碍：px 还是 rem？》]。]问题在于，现代浏览器支持两种使页面上的文本变大的方式：

- 缩放，它有专门的 UI 元素、快捷键/手势、按页面的持久化/覆盖，以及全局的默认值。
- 改变默认的 font-size，这是深埋在配置页面中的全局设置。

在 CSS 中设置 `font-size` 会使第二种做法失效。

综合起来：不要假设页面上的文本默认就是可读的，要检查不同的配置。设置 `font-size-adjust`，以减少自由度，并钉住 `font-size` 的含义。如果使用所选的（或用户默认的）字体和 `16px` 的默认 font-size 时，结果看起来很好，就完成了。否则，把 `font-size` 设为更大的数。之后，还要检查页面在阅读模式中也可读。

#strong[坏：]#link("https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/line-height")[`line-height`] \
虽然叫这个名字，但 `line-height` 并不设置行的高度。它是#emph[以同一种字体排版的]一段连续字形的高度。当所有文本都使用同一种字体时，两者一致。但如果（例如）有些单词以 `monospace` 字体排版，就会出乎意料。虽然 `font-size-adjust` 固定了字形在框内的大小，但仍然没有规定它的相对位置。所以，当两段不同字体的文本在垂直方向上对齐，以共用基线时，它们的 line-height 行框会相对错开：一个从下面伸出，一个从上面伸出。总的行高就会比预期的更大，因为它是按并集来确定的。关于这种效应的透彻解释，见

#display[#link("https://iamvdo.me/en/blog/css-font-metrics-line-height-and-vertical-align")[Deep dive CSS: font metrics, line-height and vertical-align]]

#strong[坏：]垂直韵律 \
如果用 Google 搜索这一簇问题的时间够长，迟早会遇到垂直韵律的想法，即应当确保不同段落中的行处于同样的相对位置，即使有标题、图像等等。就好像网页背后有看不见的横格纸一样。据我所知，这纯粹是巫术，没有用处。#emph[如果]作双栏布局，确实会希望两侧的行对齐，但对单栏布局来说，费尽周折是没有道理的（感谢 #link("https://lobste.rs/s/noahb3/readable_css#c_pre4ii")[\@chrismorgan]）。

#strong[坏：]`word-break` \
流式布局的天才之处在于其动态性。随着窗口变窄，文本会自己整齐地断成行，要体会这种技术奇迹，需要片刻的反思。在持久印刷的文本的世界中，第一次让它运作起来，感觉一定不可思议。但魔法有其局限：只能在空白处或连字点处断行。而有些长的片段，如 `行内代码` 或 URL，可能不可断开。这会在移动设备上导致恼人的溢出，而你只有在发布作品#emph[之后]才会注意到。没有一招就能修正它的办法，但这里有一些诀窍，详见 #link("https://matklad.github.io/2025/04/22/horizontal-scroll.html")[#emph[反对横向滚动]]#display[。]

#divider

而……到目前为止，我记得的就这么多？我重申自己的请求：希望有人写一本 100 页的小书，解释刚好够用的 HTML 和 CSS，让人能做出简单的博客，而不会给边距折叠掉！
