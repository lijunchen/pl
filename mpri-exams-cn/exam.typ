// MPRI 2-4 历年试题译本的公用定义：沿用 mpri-cn 的排版约定与宏。
#import "../mpri-cn/common.typ": *

// 数学模式中函数调用里的“;”会把实参分组；margs 把分组重新用“;”连接、组内用“,”连接。
#let margs(a) = {
  let ps = a.pos()
  if ps.any(x => type(x) == array) {
    ps.map(x => if type(x) == array { x.join($, $) } else { x }).join($; $)
  } else { ps.join($, $) }
}
#let sem(..a) = $lr(⟦ #margs(a) ⟧)$
#let osem(..a) = $lr(⦇ #margs(a) ⦈)$

// 图按试卷单独编号（每份试卷从图 1 开始）。
#let fig(body, caption: none) = figure(body, caption: caption, kind: "fig", supplement: [图], numbering: "1")

#let q-counter = counter("exam-question")

// 一份试卷：标题（一级标题）及其下的考试信息与说明。
#let exam(title, kind: none, date: none, duration: none, intro: none) = {
  q-counter.update(0)
  heading(level: 1, title)
  [#metadata((kind: kind, date: date))<exam-meta>]
  {
    set par(first-line-indent: 0pt)
    align(center, {
      if kind != none { text(size: 1.1em, kind) }
      if date != none or duration != none {
        linebreak()
        [#date]
        if date != none and duration != none [ — ]
        if duration != none [时长：#duration]
      }
    })
    if intro != none {
      v(0.6em)
      block(inset: (x: 2em), text(size: 0.95em, intro))
    }
    v(1em)
  }
}

// 问题：自动编号；n 可指定原题号。
#let question(n: none, name: none, body) = block(width: 100%, above: 1.3em, below: 1.1em, breakable: true, {
  if n == none { q-counter.step() } else { q-counter.update(n) }
  set par(first-line-indent: 0pt)
  block(below: 0.6em, sticky: true, strong[问题 #context q-counter.display()#if name != none [（#name）]])
  body
  h(1fr)
  box(width: 0.55em, height: 0.55em, stroke: 0.5pt)
})

// 试卷所附的解答。
#let answer(body) = block(width: 100%, above: 0.8em, below: 1.2em, breakable: true,
  inset: (left: 1em, y: 0.3em), stroke: (left: 0.6pt + luma(140)), {
  set par(first-line-indent: 0pt)
  strong[解答]
  h(0.5em)
  body
})

// 试卷末尾“解答”一节中对第 n 题的解答。
#let sol(n, body) = block(width: 100%, above: 1.2em, below: 1em, breakable: true, {
  set par(first-line-indent: 0pt)
  block(below: 0.6em, sticky: true, strong[问题 #n])
  body
})

// 文法表：每行为 (类别, 元变量, 右部, 注释)；元变量为空时用“|”续行。
#let bnf(..rows) = align(center, block(above: 1em, below: 1em,
  grid(columns: 5, column-gutter: 0.8em, row-gutter: 0.55em, align: (left, right, center, left, left),
    ..rows.pos().map(r => {
      let (cat, v, rhs, note) = r
      (cat, v, if v == [] or v == "" { $|$ } else { $::=$ }, rhs, note)
    }).flatten())))
