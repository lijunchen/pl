#import "common.typ": upright-han, heiti-font, natural-delims
// 垃圾回收手册：自动内存管理的艺术 — Richard Jones、Antony Hosking、Eliot Moss，The Garbage Collection Handbook
// 第 2 版（2023）的简体中文译稿。版式与 ssa-cn 相同。

#set document(title: "垃圾回收手册：自动内存管理的艺术（第 2 版）", author: "Richard Jones, Antony Hosking, Eliot Moss")
#set page(width: 170mm, height: 240mm, margin: (x: 19mm, y: 20mm), numbering: "1",
  // 页眉：当前章名，偶数页靠左、奇数页靠右；每章首页不排页眉。
  header: context {
    let p = here().page()
    let chapters = query(heading.where(level: 1))
    if chapters.any(h => h.location().page() == p) { return }
    let prev = chapters.filter(h => h.location().page() < p)
    if prev.len() == 0 { return }
    set text(size: 8.5pt, fill: luma(35%))
    block(width: 100%, stroke: (bottom: 0.4pt + luma(60%)), inset: (bottom: 3pt),
      align(if calc.even(p) { left } else { right }, prev.last().body))
  })
#set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), "SimSun"), size: 10.5pt, lang: "zh", region: "cn", hyphenate: false)
#set smartquote(enabled: false)
// 避免段末只剩一个字独占一行。
#set text(costs: (runt: 400%))
#set par(justify: true, leading: 0.8em, spacing: 1.1em)
// 公式中的汉字用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "SimSun"))
#show math.lr: natural-delims
// 西文中的撇号保留西文字体。
#show regex("[A-Za-z]’|’[A-Za-z0-9]"): set text(font: "New Computer Modern")
// 短横（页码与年份范围、人名并列）和撇号在宋体中占全角，改用西文字体；正文字体没有撇号，取公式字体的。
#show "–": set text(font: "New Computer Modern")
#show "′": set text(font: "New Computer Modern Math")
// “C++”不拆到两行
#show "C++": it => box(it)
#show regex("D[12]/T[12]"): it => box(it)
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
// 脚注号紧跟前文，不落到行首。
#show footnote: it => sym.wj + it
#show heading: set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), heiti-font))
// 章标题另起一页并放大，脚注编号按章重新计数；目录标题不另起页。
#show heading.where(level: 1, outlined: true): it => {
  pagebreak(weak: true)
  counter(footnote).update(0)
  v(1.6em)
  block(below: 1.5em, text(size: 1.6em, weight: "bold", it.body))
}
#show heading.where(level: 2): set block(above: 1.8em, below: 0.9em)
#show heading.where(level: 2): set text(size: 1.2em)
#show heading.where(level: 3): set block(above: 1.4em, below: 0.75em)
#show heading.where(level: 3): set text(size: 1.05em)
#show heading.where(level: 4): set block(above: 1.1em, below: 0.55em)
#show heading.where(level: 4): set text(size: 1.0em)
#show outline.entry.where(level: 1): set block(above: 1.15em)
#show outline.entry.where(level: 1): strong

// 译名表（翻译术语表）的英文栏很窄：特长的单词须断字，否则会压到译名上；条目内的行距要小于条目之间的距离。
#show table.where(columns: (1fr, 1fr, auto)): it => {
  set par(leading: 0.38em, justify: false)
  show regex("[a-z]{12,}"): set text(hyphenate: true)
  it
}

#include "content/front.typ"
#include "content/preface.typ"
#include "content/ch01.typ"
#include "content/ch02.typ"
#include "content/ch03.typ"
#include "content/ch04.typ"
#include "content/ch05.typ"
#include "content/ch06.typ"
#include "content/ch07.typ"
#include "content/ch08.typ"
#include "content/ch09.typ"
#include "content/ch10.typ"
#include "content/ch11.typ"
#include "content/ch12.typ"
#include "content/ch13.typ"
#include "content/ch14.typ"
#include "content/ch15.typ"
#include "content/ch16.typ"
#include "content/ch17.typ"
#include "content/ch18.typ"
#include "content/ch19.typ"
#include "content/ch20.typ"
#include "content/ch21.typ"
#include "content/glossary.typ"
#include "content/terms.typ"
#include "content/references.typ"
#include "content/index.typ"
