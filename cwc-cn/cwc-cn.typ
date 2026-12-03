#import "common.typ": upright-han, heiti-font, cjk-text, song-weight
// 用 continuation 编译 — Andrew W. Appel, Compiling with Continuations (Cambridge University Press, 1992) 的简体中文译稿。

#set document(title: "用 continuation 编译", author: "Andrew W. Appel")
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
#set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), "Noto Serif CJK SC"), size: 10.5pt, lang: "zh", region: "cn", hyphenate: false)
#set smartquote(enabled: false)
#set par(justify: true, leading: 0.65em, spacing: 0.85em)
// 公式中的汉字用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "Noto Serif CJK SC"))
#set raw(theme: none)
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.88em, ligatures: false)
#show raw.where(block: true): listing => block(
  width: 100%, breakable: listing.text.split("\n").len() > 18,
  inset: 0.65em, fill: luma(97%), radius: 2pt, listing,
)
#show cjk-text: song-weight
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
#show heading: set text(font: ((name: "New Computer Modern", covers: "latin-in-cjk"), heiti-font))
// 每章另起一页。
#show heading.where(level: 1): it => { pagebreak(weak: true); it }

#include "content/00-front-matter.typ"
#include "content/01-overview.typ"
#include "content/02-continuation-passing-style.typ"
#include "content/03-semantics-of-the-cps.typ"
#include "content/04-ml-specific-optimizations.typ"
#include "content/05-conversion-into-cps.typ"
#include "content/06-optimization-of-the-cps.typ"
#include "content/07-beta-expansion.typ"
#include "content/08-hoisting.typ"
#include "content/09-common-subexpressions.typ"
#include "content/10-closure-conversion.typ"
#include "content/11-register-spilling.typ"
#include "content/12-space-complexity.typ"
#include "content/13-the-abstract-machine.typ"
#include "content/14-machine-code-generation.typ"
#include "content/15-performance-evaluation.typ"
#include "content/16-the-runtime-system.typ"
#include "content/17-parallel-programming.typ"
#include "content/18-future-directions.typ"
#include "content/appendix-a-introduction-to-ml.typ"
#include "content/appendix-b-semantics-of-the-cps.typ"
#include "content/appendix-c-obtaining-standard-ml-of-new-jersey.typ"
#include "content/appendix-d-readings.typ"
#include "content/terms.typ"
#include "content/bibliography.typ"
#include "content/index.typ"
