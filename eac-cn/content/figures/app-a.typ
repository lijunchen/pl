#import "drawing.typ": *

// 附录 A（ILOC）操作定义表、汇总表与 BNF 语法排版辅助宏。

#let app-a-op-table(title: none, ..rows) = align(center, {
  set text(size: 0.92em)
  if title != none {
    table(
      columns: (auto, auto, auto, auto),
      align: (left, center, center, left),
      stroke: none,
      inset: (x: 0.65em, y: 0.28em),
      fill: (_, y) => if y < 2 { luma(85%) } else { none },
      table.header(
        table.cell(colspan: 4, align: center)[*#title*],
        [*操作码*], [*源操作数*], [*结果操作数*], [*含义*],
      ),
      ..rows.pos(),
    )
  } else {
    table(
      columns: (auto, auto, auto, auto),
      align: (left, center, center, left),
      stroke: none,
      inset: (x: 0.65em, y: 0.28em),
      fill: (_, y) => if y < 1 { luma(85%) } else { none },
      table.header([*操作码*], [*源操作数*], [*结果操作数*], [*含义*]),
      ..rows.pos(),
    )
  }
})

#let app-a-cond-table(title: none, ..rows) = align(center, {
  set text(size: 0.92em)
  if title != none {
    table(
      columns: (auto, auto, auto, auto, auto),
      align: (left, center, center, left, left),
      stroke: none,
      inset: (x: 0.65em, y: 0.28em),
      fill: (_, y) => if y < 2 { luma(85%) } else { none },
      table.header(
        table.cell(colspan: 5, align: center)[*#title*],
        [*操作码*], [*源操作数*], [*结果操作数*], table.cell(colspan: 2)[*含义*],
      ),
      ..rows.pos(),
    )
  } else {
    table(
      columns: (auto, auto, auto, auto, auto),
      align: (left, center, center, left, left),
      stroke: none,
      inset: (x: 0.65em, y: 0.28em),
      fill: (_, y) => if y < 1 { luma(85%) } else { none },
      table.header([*操作码*], [*源操作数*], [*结果操作数*], table.cell(colspan: 2)[*含义*]),
      ..rows.pos(),
    )
  }
})

#let app-a-bnf(..rows) = align(center, table(
  columns: (auto, auto, auto),
  align: (left, center, left),
  stroke: none,
  inset: (x: 0.45em, y: 0.22em),
  ..rows.pos(),
))
