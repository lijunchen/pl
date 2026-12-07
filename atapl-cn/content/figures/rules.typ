// 汇总一个演算之语法与规则的“规则图”，PDF 与 HTML 共用。
//
// 版式仿原书：图框顶部一条粗线，左侧为演算名（加粗），右侧为它所扩展或基于的图；
// 框内依次是语法、求值、定型等各栏；底部一条细线，图题置于框下居中。
//
//   #rule-figure("3-1", [布尔表达式（B）], [B（无类型）])[ …各栏… ]
//   #rule-figure("3-2", [算术表达式（NB）], [NB（无类型）], basis: [扩展 B（图 3-1）])[ … ]
//
// 栏目标题用 section，例如 #section[求值][$t --> t'$]；
// 语法用 grammar，每条产生式给出左端、各选项及其说明，例如
//   #grammar(($t$, [项：], (
//     ($"true"$, [常量真]),
//     ($"false"$, [常量假]),
//   )))
// 每条推理规则单独写成一行 `$ 规则 quad ("名称") $`，HTML 版会将其排成规则行。

// 灰底标出相对所扩展系统新增的部分。
// 文字按墨迹上下界计高，以免框内的分式（如整条定型规则）超出灰底、压到相邻的行。
#let added(body) = box(fill: luma(87%), inset: (x: 1pt, y: 1pt), {
  set text(top-edge: "bounds", bottom-edge: "bounds")
  body
})

#let rule-figure(number, caption, title, basis: none, breakable: false, body) = context {
  let caption-text = [图 #number　#caption]
  if target() == "html" {
    html.elem("div", attrs: (class: "rule-box rule-figure"), {
      html.elem("p", attrs: (class: "rule-head"), {
        strong(title)
        if basis != none { html.elem("span", attrs: (class: "rule-basis"), basis) }
      })
      body
      html.elem("p", attrs: (class: "figure-caption"), caption-text)
    })
  } else {
    // 原书中跨页的长图（如图 13-1）可设 breakable: true。
    block(breakable: breakable, width: 100%, above: 1.6em, below: 1.6em, {
      set par(justify: false)
      show math.equation.where(block: true): set block(above: 0.75em, below: 0.75em)
      block(breakable: breakable, width: 100%, stroke: (top: 1pt, bottom: 0.5pt), inset: (top: 5pt, bottom: 8pt), {
        grid(columns: (auto, 1fr), column-gutter: 1em,
          strong(title),
          align(right, text(size: 0.9em, basis)))
        v(2pt)
        body
      })
      v(4pt)
      align(center, caption-text)
    })
  }
}

// 栏目标题：左侧为栏名，其后可跟该栏所定义的判断形式。
#let section(name, ..judgment) = context {
  let j = judgment.pos()
  if target() == "html" {
    html.elem("p", attrs: (class: "rule-section"), {
      strong(name)
      if j.len() > 0 { [　] + j.first() }
    })
  } else {
    block(above: 0.9em, below: 0.5em, {
      strong(name)
      if j.len() > 0 { h(1.5em) + j.first() }
    })
  }
}

// 语法栏。每项为 (左端, 说明, ((选项, 说明), …))；
// 若选项只有一条且宜与左端同行，可写作 (左端, 选项, 说明)。
#let grammar(..productions) = {
  let cells = ()
  for p in productions.pos() {
    if p.len() == 3 and type(p.at(2)) == array {
      let (lhs, note, alternatives) = p
      // 选项列表以无说明的“…”开头时，把它与左端写在同一行，如 t ::= … 项：。
      let first = []
      if alternatives.len() > 0 and alternatives.first().at(1) == [] {
        first = alternatives.first().at(0)
        alternatives = alternatives.slice(1)
      }
      cells += ([#lhs $::=$], first, text(size: 0.92em, note))
      for (alt, alt-note) in alternatives {
        cells += ([], alt, text(size: 0.92em, alt-note))
      }
    } else {
      let (lhs, rhs, note) = p
      cells += ([#lhs $::=$], rhs, text(size: 0.92em, note))
    }
  }
  let t = table(columns: (auto, auto, 1fr), stroke: none, inset: (x: 4pt, y: 2.2pt),
    column-gutter: (0pt, 2em), align: (right, left, left), ..cells)
  context if target() == "html" { html.elem("div", attrs: (class: "grammar"), t) } else { t }
}

// 推导树。infer(结论, 前提…, name: 规则名)；前提可以是公式，也可以是嵌套的 infer。
// 规则名写在横线右侧。整棵树用 derivation(...) 包起来居中排出（HTML 版排成一幅 SVG）。
// 横线用 grid.hline 画出，其长度自动等于上下两行中较宽者所定的列宽，无需测量，
// 因而多层嵌套的推导树也只排版一次。
#let infer(conclusion, ..premises, name: none) = {
  let prem = premises.pos()
  let top = if prem.len() == 0 { box(height: 0.4em) } else {
    grid(columns: prem.len(), column-gutter: 1.8em, align: bottom, ..prem)
  }
  let label = if name == none { [] } else { move(dy: -0.62em, text(size: 0.85em, name)) }
  box(grid(columns: 2, column-gutter: 0.35em, align: (center + bottom, left),
    inset: (x: 0pt, y: 1.6pt),
    top, [],
    grid.hline(y: 1, end: 1, stroke: 0.5pt),
    conclusion, box(height: 0pt, label),
  ))
}

#let derivation(body) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "derivation"), html.frame(body))
  } else {
    block(width: 100%, above: 1em, below: 1em, align(center, body))
  }
}

// 推导中省略的子推导：在前提上方加竖省略号。
#let elided(body) = stack(dir: ttb, spacing: 4pt, align(center, $dots.v$), body)

// 抽象语法树。tnode(标签, 子树…)；整棵树用 derivation(...) 包起来居中排出。
#let tnode(label, ..kids) = context {
  let ks = kids.pos().map(k => if type(k) == content and k.func() == box { k } else { box(k) })
  let lab = box(inset: (x: 2pt), label)
  if ks.len() == 0 { return lab }
  let gap = 1.4em.to-absolute()
  let vgap = 1.5em.to-absolute()
  let ws = ks.map(k => measure(k).width)
  let hs = ks.map(k => measure(k).height)
  let total = ws.sum() + gap * (ks.len() - 1)
  let lsize = measure(lab)
  let W = calc.max(total, lsize.width)
  let x0 = (W - total) / 2
  let y1 = lsize.height + vgap
  box(width: W, height: y1 + calc.max(..hs), {
    place(top + left, dx: (W - lsize.width) / 2, lab)
    let x = x0
    for (k, w) in ks.zip(ws) {
      place(top + left, line(start: (W / 2, lsize.height + 2pt), end: (x + w / 2, y1 - 2pt), stroke: 0.5pt))
      place(top + left, dx: x, dy: y1, k)
      x += w + gap
    }
  })
}
