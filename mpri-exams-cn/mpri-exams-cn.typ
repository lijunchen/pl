#import "exam.typ": *
// MPRI 2-4（程序设计语言的类型系统）历年考试题的简体中文译本。
// 原题见 pdfs/mpri-exams/，作者 Didier Rémy、François Pottier、Yann Régis-Gianas、Gabriel Scherer 等。

#set document(title: "MPRI 2-4 历年试题")
#set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm), numbering: "1",
  header: context {
    let p = here().page()
    if query(heading.where(level: 1)).any(h => h.location().page() == p) { return }
    let chs = query(selector(heading.where(level: 1)).before(here()))
    if chs.len() == 0 { return }
    show: upright-han
    set text(style: "italic", size: 0.9em)
    if calc.even(p) [#p #h(1fr) MPRI 2-4 历年试题] else [#chs.last().body #h(1fr) #p]
  },
  footer: context {
    let p = here().page()
    if query(heading.where(level: 1)).any(h => h.location().page() == p) { align(center, str(p)) }
  })
#set text(font: ("New Computer Modern", "Noto Serif CJK SC"), size: 11pt, lang: "zh", region: "cn")
#show cjk-text: song-weight
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
#set par(justify: true, first-line-indent: (amount: 2em, all: false), spacing: 0.9em, leading: 0.8em)
#show math.equation: set text(font: ("New Computer Modern Math", "Noto Serif CJK SC"))
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.85em)
#show raw.where(block: true): it => block(inset: (left: 1.5em, y: 0.3em), width: 100%, it)
#set heading(numbering: (..n) => if n.pos().len() > 1 { numbering("1.1", ..n.pos().slice(1)) })
#show heading: set text(font: ("New Computer Modern", "Noto Sans CJK SC"))
#set figure.caption(separator: [　])
#show heading.where(level: 1): it => {
  set par(first-line-indent: 0pt)
  counter(figure.where(kind: "fig")).update(0)
  counter(footnote).update(0)
  counter("thm-引理").update(0)
  pagebreak(weak: true)
  v(2em)
  align(center, text(size: 1.8em, weight: "bold", it.body))
  v(0.5em)
}
#show heading.where(level: 2): set text(size: 1.3em)
#show heading.where(level: 3): set text(size: 1.1em)
#set list(indent: 1em)
#set enum(indent: 1em)
#show link: set text(fill: rgb("#1a4b8c"))
#set footnote.entry(separator: line(length: 30%, stroke: 0.5pt))

#page(header: none, numbering: none)[
  #set par(first-line-indent: 0pt)
  #v(6cm)
  #align(center)[
    #text(size: 24pt)[MPRI 2-4 历年试题]
    #v(0.6em)
    #text(size: 14pt)[程序设计语言的类型系统 · 期中与期末考试]
    #v(1.5em)
    #text(size: 12pt)[2017–2026]
    #v(0.5em)
    #text(size: 11pt)[（简体中文译本）]
  ]
]
#pagebreak(to: "odd")
#{
  set par(first-line-indent: 0pt)
  show outline.entry.where(level: 1): it => {
    v(0.6em)
    strong(it)
    let m = query(selector(<exam-meta>).after(it.element.location())).first().value
    block(above: 0.3em, inset: (left: 1em), text(size: 0.85em, fill: luma(90))[#m.kind#if m.date != none [，#m.date]])
  }
  outline(title: [目录], indent: auto, depth: 2)
}

#include "content/final-2017-2018.typ"
#include "content/partiel-2017-2018.typ"
#include "content/partiel-2018-2019.typ"
#include "content/partiel-2019-2020.typ"
#include "content/final-2019-2020.typ"
#include "content/partiel-2020-2021.typ"
#include "content/intermediaire-2020-2021.typ"
#include "content/final-2020-2021.typ"
#include "content/partiel-2021-2022.typ"
#include "content/final-2021-2022.typ"
#include "content/partiel-2022-2023.typ"
#include "content/final-2022-2023.typ"
#include "content/partiel-2023-2024.typ"
#include "content/final-2023-2024.typ"
#include "content/partiel-2024-2025.typ"
#include "content/final-2024-2025.typ"
#include "content/partiel-2025-2026.typ"
#include "content/final-2025-2026.typ"
