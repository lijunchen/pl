#import "../common.typ": *

= font-size-adjust 很有用 <matklad-font-size-adjust>

#note[原文：#link("https://matklad.github.io/2025/07/16/font-size-adjust.html")[font-size-adjust Is Useful]，2025 年 7 月 16 日发布。]

本文介绍 CSS 新近增加的 `font-size-adjust` 属性。我还要作一个大胆的断言：世界上的每个人都误解了这个属性的用处，包括 #link("https://web.dev/blog/font-size-adjust")[Google]、#link("https://developer.mozilla.org/en-US/docs/Web/CSS/font-size-adjust")[MDN] 和 #link("https://drafts.csswg.org/css-fonts-4/#propdef-font-size-adjust")[CSS 规格说明本身]。（澄清一下，不，我不是网页设计师，我完全不知道自己在说什么。）

先来解释 `font-size`，说法过度简化，也不正确（详见 #link("https://tonsky.me/blog/font-size/")）。假设你指定了 `font-size: 96px`。这是什么意思？首先，画一个高 96 像素的正方形：

#let square(..body) = html.elem("figure", attrs: (style: "display: flex; justify-content: center; max-width: 55ch"),
  html.elem("span", attrs: (style: "display: flex; align-items: center; width: 96px; height: 96px; border: 1px solid black; font-size: 96px; font-family: 'Open Sans'; font-weight: 300"), ..body))
#drawing(96pt, 96pt, web: () => square(), place(rect(width: 96pt, height: 96pt, stroke: 1pt)))

然后，在这个框里的某处画一个字母“m”：

#drawing(98pt, 98pt, web: () => square("m"), image("figures/font-size-adjust-m.svg", width: 98pt))

说不通？我没有告诉你字母 m 应当有多大？极小？巨大？嗯，抱歉，但字号真的就是这样规定的。它是字形周围的框的大小，而不是字形的大小。至于字形本身应当有多大，不同的字体其实没有多少一致性。下面是我的博客所用的三种字体在 48px 字号下的小写“x”：

#let three-x(adjust) = html.elem("p", ("JetBrains Mono", "EB Garamond", "Open Sans").map(f => html.elem("span",
  attrs: (style: "font-size: 48px; font-size-adjust: " + adjust + "; line-height: 1; display: inline-block; font-family: '" + f + "'"), "x")).join(" "))
#drawing(100pt, 34pt, web: () => three-x("none"), image("figures/font-size-adjust-none.svg"))

它们相差很大！而这就是 `font-size-adjust` 的用武之地。如果指定 #display[`font-size-adjust: ex-height 0.5`，]就是要求浏览器缩放字体，使字母“x”恰好有框的一半高。这样，各种字体就有可比性了：

#drawing(100pt, 34pt, web: () => three-x("0.5"), image("figures/font-size-adjust-half.svg"))

== 我与所有人的对立

现在，我要不自量力地与全世界唱反调了！照#link("https://developer.mozilla.org/en-US/docs/Web/CSS/font-size-adjust")[MDN] 和其他地方的说法，这个属性似乎只对字体回退有意义。也就是说，假如你写了 #display[`font-family: Futura, sans-serif`，]那么潜在的问题是，用户机器上回退到的 sans-serif 字体，大小可能与 Futura 相差很大。所以，有没有发生回退，页面看起来可能大不一样（而且回退可能是#emph[暂时]的，即在字体载入期间）。所以，官方的指导原则大致是：

#quote(block: true)[
使用字体回退时，给 `font-size-adjust` 选一个值，使回退栈中的第一种字体不发生任何改变。
]

我不觉得这个用例特别有说服力！只要自行托管所用的字体，在 `<head>` 内的 `<style>` 标签中就地指定 `@font-face` 以避免额外的往返，再加上 #display[`font-display: block;`，]对大多数人来说，FOUC（无样式内容闪烁）就解决了。否则，不妨老老实实地使用 `system-ui` 字体。

我觉得 `font-size-adjust` 有一个说服力强#emph[得多]的用例：你多半会在网页上使用好几种字体，将来也可能会#emph[更换]字体，而它们的固有大小总归不同。把字号的含义固定下来，就可以避免一部分混乱。所以，我的指导原则是：

#quote(block: true)[
把 #display[`font-size-adjust: ex-height 0.53;`]放进你的 CSS reset 中，紧挨着 `box-sizing: border-box`。
]

为什么是 `0.53`？这是 Helvetica 不受影响的比值，但这附近的任何数应当都可以！

== 附赠内容：行高

虽然 `font-size-adjust` 固定了字形相对于 em 方框的大小，但没有固定字形的#emph[位置]。这可能造成行高问题。看下面两个段落，它们的样式都有 `line-height: 24px`，但第二段中的 `coreutils` 用的是等宽字体：

#let ruled(body) = html.elem("div", body, attrs: (style: "line-height: 24px; font-size: 16px; margin-bottom: 24px; background-image: repeating-linear-gradient(transparent 0 23px, #ba3925 23px 24px)"))
#let lines(word) = html.elem("p", attrs: (style: "margin-bottom: 24px"), range(4).map(_ => [应当用 #word 来解决这个问题。]).join(linebreak()))
#let mono(style) = html.elem("code", attrs: (style: "line-height: 24px; font-size: 16px; " + style), "coreutils")
#drawing(380pt, 230pt, web: () => ruled(lines("coreutils") + lines(mono(""))), {
  for i in range(1, 10) { place(dy: i * 24pt, line(length: 380pt, stroke: 1pt + rgb("#ba3925"))) }
  for i in range(4) { place(dy: i * 24pt + 5pt, text(size: 14pt)[应当用 coreutils 来解决这个问题。]) }
  for i in range(4) { place(dy: 5 * 24pt + i * 26pt + 6pt, text(size: 14pt)[应当用 #text(font: "DejaVu Sans Mono")[coreutils] 来解决这个问题。]) }
})

```css
.bonus-content p { margin-bottom: 24px; }
.bonus-content p, .bonus-content code {
    font-size: 16px;
    line-height: 24px;
}
.bonus-content {
    background-image: repeating-linear-gradient(
        transparent 0 23px,
        #ba3925 23px 24px
    );
}
```

在第一段中，每一行确实高 24 像素，但在第二段中，每一行都稍微高一些，尽管 line-height 明确设为 24px。怎么会这样？完整的答案在这里：

#link("https://iamvdo.me/en/blog/css-font-metrics-line-height-and-vertical-align")

太长不看版：`line-height` 其实并不设置行的高度（谁能想到呢！）。它设置的是行中每段文本各自的高度。所以，“应当”和“`coreutils`”周围都有 24 像素高的框。但在这两种字体中，字形在 em 框内的相对位置不同，为了对齐基线，两个框就会错开。加上 `vertical-align: bottom` 就可以看出这一点：

#drawing(380pt, 98pt, web: () => ruled(lines(mono("vertical-align: bottom"))), {
  for i in range(1, 5) { place(dy: i * 24pt, line(length: 380pt, stroke: 1pt + rgb("#ba3925"))) }
  for i in range(4) { place(dy: i * 24pt + 5pt, text(size: 14pt)[应当用 #text(font: "DejaVu Sans Mono", baseline: -2pt)[coreutils] 来解决这个问题。]) }
})

框对齐了，基线就对不齐。反过来，基线对齐了，框就会错开，而由于有的框伸了出去，最终的行高就会大于任何一个框的高度！

我不知道有什么特别好的解决办法。一种 hack 是写 #display[`p > code { line-height: 0px; }`]之类的东西，使等宽字体的文本不参与行高的计算。与直觉相反，即使整行都是等宽字体，这也行得通（见上面链接的文章中的 `strut`）。
