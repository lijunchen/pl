#import "common.typ": upright-han, heiti-font, natural-delims
// 基于 SSA 的编译器设计 — Fabrice Rastello 等，SSA-based Compiler Design（Static Single Assignment Book，
// 2018 年 6 月 8 日草稿）的简体中文译稿。版式与 eac-cn 相同，部分标题仿 atapl-cn 独占一页。

#set document(title: "基于 SSA 的编译器设计", author: "Fabrice Rastello 等")
#let plain(c) = if type(c) == str { c } else if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
#let is-part(it) = { let t = plain(it.body); t.starts-with("第") and t.contains("部分") }
#set page(width: 170mm, height: 240mm, margin: (x: 19mm, y: 20mm), numbering: "1",
  // 页眉：当前章名，偶数页靠左、奇数页靠右；每章首页不排页眉。
  header: context {
    let p = here().page()
    let chapters = query(heading.where(level: 1))
    if chapters.any(h => h.location().page() == p) { return }
    let prev = chapters.filter(h => h.location().page() < p and not is-part(h))
    if prev.len() == 0 { return }
    set text(size: 8.5pt, fill: luma(35%))
    block(width: 100%, stroke: (bottom: 0.4pt + luma(60%)), inset: (bottom: 3pt),
      align(if calc.even(p) { left } else { right }, prev.last().body))
  })
#set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), "SimSun"), size: 10.5pt, lang: "zh", region: "cn", hyphenate: false)
#set smartquote(enabled: false)
#set par(justify: true, leading: 0.8em, spacing: 1.1em)
// 公式中的汉字用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "SimSun"))
#show math.lr: natural-delims
// 西文中的撇号保留西文字体。
#show regex("[A-Za-z]’|’[A-Za-z0-9]"): set text(font: "New Computer Modern")
#set raw(theme: none)
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.88em, ligatures: false)
#show raw.where(block: true): listing => block(
  width: 100%, breakable: listing.text.split("\n").len() > 18,
  inset: 0.65em, fill: luma(97%), radius: 2pt, align(left, listing),
)
#show figure.caption: set text(size: 0.9em)
#show figure: set block(above: 1.3em, below: 1.3em)
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
#show heading: set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), heiti-font))
// 部分标题独占一页；章标题另起一页并放大，脚注编号按章重新计数；目录标题不另起页。
#show heading.where(level: 1, outlined: true): it => {
  if is-part(it) {
    pagebreak(weak: true)
    v(30%)
    align(center, text(size: 22pt, weight: "bold", it.body))
    pagebreak()
  } else {
    pagebreak(weak: true)
    counter(footnote).update(0)
    v(1.6em)
    block(below: 1.5em, text(size: 1.6em, weight: "bold", it.body))
  }
}
#show heading.where(level: 2): set block(above: 1.8em, below: 0.9em)
#show heading.where(level: 2): set text(size: 1.2em)
#show heading.where(level: 3): set block(above: 1.4em, below: 0.75em)
#show heading.where(level: 3): set text(size: 1.05em)
#show heading.where(level: 4): set block(above: 1.1em, below: 0.55em)
#show heading.where(level: 4): set text(size: 1.0em)
#show outline.entry.where(level: 1): it => { v(0.5em, weak: true); strong(it) }

#include "content/front.typ"

= 第一部分　基本 SSA
#include "content/ch01.typ"
#include "content/ch02.typ"
#include "content/ch03.typ"
#include "content/ch04.typ"
#include "content/ch05.typ"
#include "content/ch06.typ"

= 第二部分　分析

#include "content/ch07.typ"
#include "content/ch08.typ"
#include "content/ch09.typ"
#include "content/ch10.typ"
#include "content/ch11.typ"

= 第三部分　扩展

#include "content/ch12.typ"
#include "content/ch13.typ"
#include "content/ch14.typ"
#include "content/ch15.typ"
#include "content/ch16.typ"
#include "content/ch17.typ"

= 第四部分　机器代码生成与优化

#include "content/ch18.typ"
#include "content/ch19.typ"
#include "content/ch20.typ"
#include "content/ch21.typ"
#include "content/ch22.typ"
#include "content/ch23.typ"
#include "content/ch24.typ"
#include "content/terms.typ"
#include "content/references.typ"
#include "content/index.typ"
