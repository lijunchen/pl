#import "heiti.typ": upright-han, heiti-font, cjk-text, song-weight
#set document(title: "类型与程序设计语言", author: "Benjamin C. Pierce")
#set text(lang: "zh", region: "CN", font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), "Noto Serif CJK SC"), size: 10.5pt)
#set page(paper: "a4", margin: (x: 26mm, y: 25mm), numbering: "1")
#set par(justify: true, leading: 0.78em)
// 公式中的汉字（如“若”“展开定义”）用正文宋体，而非由系统随意回退到其他中文字体。
#show math.equation: set text(font: ("New Computer Modern Math", "Noto Serif CJK SC"))
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 0.86em)
// 西文里的撇号（如 d’équations、Pierce’s）仍用西文字体，不随中文标点改用全角字形。
#show regex("[A-Za-z]’|’[A-Za-z0-9]"): set text(font: "Libertinus Serif")
#show cjk-text: song-weight
#show emph: upright-han
#show strong: upright-han.with(weight: 400)
#show heading: set text(font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), heiti-font))
#let plain(c) = if type(c) == str { c } else if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
#let is-part(it) = { let t = plain(it.body); (t.starts-with("第") and t.contains("部分")) or t == "附录" }
// 部分标题独占一页；章标题另起一页并放大，脚注编号按章重新计数（与原书一致）。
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
  #text(size: 27pt, weight: "bold", font: heiti-font)[类型与程序设计语言]
  
  #text(size: 16pt)[Types and Programming Languages]

  #v(18mm)
  Benjamin C. Pierce 著 · 中文译稿

  #v(12mm)
  原书由麻省理工学院出版社出版 \
  美国马萨诸塞州剑桥 · 英国伦敦
]
#pagebreak()
© 2002 Benjamin C. Pierce

保留所有权利。未经出版社书面许可，不得以任何形式通过电子或机械手段复制本书的任何部分，包括影印、录音或信息存储与检索。

原书由作者使用 LaTeX 文档排版系统排印，字体为 Lucida Bright。原书在美国印刷并装订。

*美国国会图书馆出版物在版编目数据*

Pierce, Benjamin C. \
《类型与程序设计语言》／Benjamin C. Pierce 著。 \
页数、尺寸待定。含参考文献和索引。 \
ISBN 0-262-16209-1（精装，碱性纸） \
1. 程序设计语言（电子计算机）。I. 题名。 \
QA76.7 .P54 2002 \
005.13—dc21 \
2001044428

#pagebreak()
#outline(title: [目录], depth: 2)
#include "content/preface.typ"
#include "content/ch01.typ"
#include "content/ch02.typ"

= 第一部分　无类型系统
#include "content/ch03.typ"
#include "content/ch04.typ"
#include "content/ch05.typ"
#include "content/ch06.typ"
#include "content/ch07.typ"

= 第二部分　简单类型
#include "content/ch08.typ"
#include "content/ch09.typ"
#include "content/ch10.typ"
#include "content/ch11.typ"
#include "content/ch12.typ"
#include "content/ch13.typ"
#include "content/ch14.typ"

= 第三部分　子类型
#include "content/ch15.typ"
#include "content/ch16.typ"
#include "content/ch17.typ"
#include "content/ch18.typ"
#include "content/ch19.typ"

= 第四部分　递归类型
#include "content/ch20.typ"
#include "content/ch21.typ"

= 第五部分　多态
#include "content/ch22.typ"
#include "content/ch23.typ"
#include "content/ch24.typ"
#include "content/ch25.typ"
#include "content/ch26.typ"
#include "content/ch27.typ"
#include "content/ch28.typ"

= 第六部分　高阶系统
#include "content/ch29.typ"
#include "content/ch30.typ"
#include "content/ch31.typ"
#include "content/ch32.typ"

= 附录
#include "content/appendix-a.typ"
#include "content/appendix-b.typ"
#include "content/appendix-c.typ"
#include "content/appendix-d.typ"
#include "content/references.typ"
#include "content/index.typ"
