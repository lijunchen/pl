#import "common.typ": upright-han, cjk-text, song-weight
// 程序设计语言的类型系统 — Didier Rémy
// mpri.typ（cours-mpri.pdf 的 Typst 转写，2025 年 12 月 17 日版本）的简体中文译本。

#set document(title: "程序设计语言的类型系统", author: "Didier Rémy")
#set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm), numbering: "1",
  header: context {
    let p = here().page()
    let starts = query(heading.where(level: 1)).filter(x => x.location().page() == p)
    if starts.len() > 0 { return }
    let chs = query(selector(heading.where(level: 1)).before(here()))
    if chs.len() == 0 { return }
    let ch = chs.last()
    show: upright-han
    set text(style: "italic", size: 0.9em)
    if calc.even(p) {
      let t = if ch.numbering != none [第 #counter(heading).at(ch.location()).first() 章　#ch.body] else { ch.body }
      [#p #h(1fr) #t]
    } else {
      let secs = query(heading.where(level: 2))
        .filter(x => ch.location().page() <= x.location().page() and x.location().page() <= p)
      let t = if secs.len() > 0 {
        let sc = secs.find(x => x.location().page() == p)
        if sc == none { sc = secs.last() }
        if sc.numbering == none { sc.body } else {
          [#numbering("1.1", ..counter(heading).at(sc.location()))　#sc.body]
        }
      } else { ch.body }
      [#t #h(1fr) #p]
    }
  },
  footer: context {
    let p = here().page()
    if query(heading.where(level: 1)).any(h => h.location().page() == p) {
      align(center, str(p))
    }
  })
#set text(font: ("New Computer Modern", "Noto Serif CJK SC"), size: 11pt, lang: "zh", region: "cn")
#show cjk-text: song-weight
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
#set par(justify: true, first-line-indent: (amount: 2em, all: false), spacing: 0.9em, leading: 0.8em)
// 公式中的汉字用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "Noto Serif CJK SC"))
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.85em)
#show raw.where(block: true): it => block(inset: (left: 1.5em, y: 0.3em), width: 100%, it)
#set heading(numbering: "1.1.1")
#show heading: set text(font: ("New Computer Modern", "Noto Sans CJK SC"))
#set figure.caption(separator: [　])
#show heading.where(level: 1): it => {
  set par(first-line-indent: 0pt)
  counter(figure.where(kind: "fig")).update(0)
  counter(footnote).update(0)
  pagebreak(weak: true, to: "odd")
  v(3em)
  if it.numbering != none {
    text(size: 1.6em, weight: "bold")[第 #counter(heading).display("1") 章]
    v(1em)
  }
  text(size: 2em, weight: "bold", it.body)
  v(2em)
}
#show heading.where(level: 2): set text(size: 1.4em)
#show heading.where(level: 3): set text(size: 1.15em)
#show heading.where(level: 4): set heading(numbering: none, outlined: false, bookmarked: false)
#show heading.where(level: 4): it => block(width: 100%, above: 1.1em, below: 0.6em, sticky: true, {
  set par(first-line-indent: 0pt)
  text(weight: "bold", it.body)
})
#set list(indent: 1em)
#set enum(indent: 1em)
#show link: set text(fill: rgb("#1a4b8c"))
#set footnote.entry(separator: line(length: 30%, stroke: 0.5pt))

// 标题页与目录

#page(header: none, numbering: none)[
  #set par(first-line-indent: 0pt)
  #v(6cm)
  #align(center)[
    #text(size: 24pt)[程序设计语言的类型系统]
    #v(0.6em)
    #text(size: 14pt, style: "italic")[Type systems for programming languages]
    #v(1.5em)
    #text(size: 14pt)[Didier Rémy]
    #v(1em)
    #text(size: 12pt)[2020–2021 学年]
    #v(0.5em)
    #text(size: 12pt)[2025 年 12 月 17 日版本]
    #v(0.5em)
    #text(size: 11pt)[（简体中文译本）]
  ]
]
#pagebreak(to: "odd")
#{
  set par(first-line-indent: 0pt)
  show outline.entry.where(level: 1): it => { v(0.8em); strong(it) }
  outline(title: [目录], indent: auto, depth: 3)
}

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
#include "content/glossary.typ"
#include "content/terms.typ"
#include "content/references.typ"
