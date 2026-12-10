#import "heiti.typ": upright-han, heiti-font, natural-delims
// 类型与程序设计语言高级专题 — Benjamin C. Pierce 主编，Advanced Topics in Types and Programming Languages
// （MIT Press，2005）的简体中文译稿。版式与 tapl-cn 相同。
#set document(title: "类型与程序设计语言高级专题", author: "Benjamin C. Pierce")
#set text(lang: "zh", region: "CN", font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), "SimSun"), size: 10.5pt)
#set page(paper: "a4", margin: (x: 26mm, y: 25mm), numbering: "1")
#set par(justify: true, leading: 0.78em)
// 公式中的汉字用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "SimSun"))
#show math.lr: natural-delims
// 一行并排的多条推理规则若超出版心，就在规则之间换行（每条规则以 ("规则名") 结尾，或以 quad quad 隔开）。
#let is-rule-name(c) = c.func() == math.lr and c.body.has("children") and c.body.children.len() == 3 and c.body.children.at(1).func() == text and c.body.children.at(1).text.match(regex("^[A-Za-z*]")) != none
#let is-gap(c) = c == [ ] or c.func() == h
#show math.equation.where(block: true): it => layout(size => {
  let body = it.body
  if not body.has("children") or body.children.any(c => c.func() == linebreak or repr(c.func()) == "align-point") { return it }
  if measure(box(math.equation(block: false, math.display(body)))).width <= size.width { return it }
  let units = ()
  let cur = ()
  for c in body.children {
    if cur.len() == 0 and is-gap(c) { continue }
    // 无规则名的规则之间以 quad quad 分隔。
    if c.func() == h and cur.filter(x => x != [ ]).last().func() == h {
      while is-gap(cur.last()) { let _ = cur.pop() }
      units.push(cur); cur = (); continue
    }
    cur.push(c)
    if is-rule-name(c) { units.push(cur); cur = () }
  }
  if cur.len() > 0 { units.push(cur) }
  if units.len() < 2 { return it }
  let gap = 2em
  let rows = ((),)
  let used = 0pt
  for u in units {
    let w = measure(box(math.equation(block: false, math.display(u.join())))).width
    if rows.last().len() > 0 and used + measure(h(gap)).width + w > size.width { rows.push(()); used = 0pt }
    if rows.last().len() > 0 { used += measure(h(gap)).width }
    rows.last().push(u.join())
    used += w
  }
  for r in rows { math.equation(block: true, r.join(h(gap))) }
})
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.86em)
// 西文里的撇号仍用西文字体，不随中文标点改用全角字形。
#show regex("[A-Za-z]’|’[A-Za-z0-9]"): set text(font: "Libertinus Serif")
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
#show heading: set text(font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), heiti-font))
#let plain(c) = if type(c) == str { c } else if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
#let is-part(it) = { let t = plain(it.body); (t.starts-with("第") and t.contains("部分")) or t == "附录" }
// 部分标题独占一页（第二部分另有一段导言，紧随其后）；章标题另起一页并放大，脚注编号按章重新计数。
#show heading.where(level: 1): it => {
  if is-part(it) {
    pagebreak(weak: true)
    v(30%)
    align(center, text(size: 22pt, weight: "bold", it.body))
    pagebreak()
  } else {
    pagebreak(weak: true)
    counter(footnote).update(0)
    v(1.8em)
    block(below: 1.6em, text(size: 1.7em, weight: "bold", it.body))
  }
}
#show heading.where(level: 2): set block(above: 1.9em, below: 1em)
#show heading.where(level: 2): set text(size: 1.22em)
#show heading.where(level: 3): set block(above: 1.5em, below: 0.8em)
#show heading.where(level: 3): set text(size: 1.08em)
// 示例代码略向右缩进，与正文区分。
#show raw.where(block: true): it => pad(left: 1.2em, it)
// 页眉：当前章名，偶数页靠左、奇数页靠右；每章首页不排页眉。
#set page(header: context {
  let p = here().page()
  if query(heading.where(level: 1)).any(h => h.location().page() == p) { return }
  let prev = query(heading.where(level: 1).before(here())).filter(h => not is-part(h))
  if prev.len() == 0 { return }
  set text(size: 8.5pt, fill: luma(35%))
  let title = plain(prev.last().body)
  block(width: 100%, stroke: (bottom: 0.4pt + luma(60%)), inset: (bottom: 3pt),
    if calc.even(p) { align(left, title) } else { align(right, title) })
})
#show outline.entry.where(level: 1): it => { v(0.5em, weak: true); strong(it) }

#align(center)[
  #v(28%)
  #text(size: 25pt, weight: "bold", font: heiti-font)[类型与程序设计语言高级专题]

  #text(size: 15pt)[Advanced Topics in Types and Programming Languages]

  #v(18mm)
  Benjamin C. Pierce 主编 · 中文译稿

  #v(12mm)
  原书由麻省理工学院出版社出版 \
  美国马萨诸塞州剑桥 · 英国伦敦
]
#pagebreak()
© 2005 Massachusetts Institute of Technology

保留所有权利。未经出版社书面许可，不得以任何电子或机械手段（包括影印、录音或信息存储与检索）复制本书的任何部分。

原书由主编和各章作者使用 LaTeX 文档排版系统排印，字体为 Lucida Bright。原书在美国印刷并装订。

*美国国会图书馆出版物在版编目数据*

《类型与程序设计语言高级专题》（Advanced topics in types and programming languages）／Benjamin C. Pierce 主编。 \
含参考文献和索引。 \
ISBN 0-262-16228-8（精装，碱性纸） \
1. 程序设计语言（电子计算机）。I. Pierce, Benjamin C. \
QA76.7.A36 2005 \
005.13—dc22 \
200457123

#pagebreak()
#outline(title: [目录], depth: 2)
#include "content/preface.typ"

= 第一部分　精确的类型分析
#include "content/ch01.typ"
#include "content/ch02.typ"
#include "content/ch03.typ"

= 第二部分　低级语言的类型
#include "content/part2.typ"
#include "content/ch04.typ"
#include "content/ch05.typ"

= 第三部分　类型与程序推理
#include "content/ch06.typ"
#include "content/ch07.typ"

= 第四部分　大规模程序设计的类型
#include "content/ch08.typ"
#include "content/ch09.typ"

= 第五部分　类型推断
#include "content/ch10.typ"

= 附录
#include "content/appendix-a.typ"
#include "content/terms.typ"
#include "content/references.typ"
#include "content/index.typ"
