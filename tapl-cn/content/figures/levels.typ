#import "drawing.typ": *

// All five views use the same positions so readers can follow each expression.
#let levels(stage) = {
  let types-y = if stage >= 4 { 54 } else { 0 }
  let terms-y = if stage == 1 { 0 } else { types-y + 105 }
  let band(y, height, title) = {
    at(1, y + 12, rect(width: 398pt, height: height * 1pt, radius: 6pt, stroke: 0.6pt))
    label(383, y + 6, text(8.5pt, title))
  }
  let expr(x, y, value) = label(x, y, text(font: "DejaVu Sans Mono", size: 9pt, value))
  canvas(400, terms-y + 77, {
    band(terms-y, 64, [项])
    if stage >= 2 { band(types-y, 73, [类型]) }
    if stage >= 4 { band(0, 32, [Kind]) }
    for (x, y, value) in (
      (15, 31, "5"), (113, 29, "λx:Nat.x"), (163, 48, "λX.λx:X.x"),
      (67, 63, "(λx:Nat.x) 5"), (327, 40, "(λx:Nat.x) true"),
      (300, 64, "pair [Nat] [Bool] 5 false"),
    ) { expr(x, terms-y + y, value) }
    if stage >= 2 {
      for (x, y, value) in (
        (18, 36, "Nat"), (58, 66, "Nat→Nat"), (103, 45, "(λX.X→X) Nat"),
        (166, 63, "∀X.X→X"), (195, 29, "Pair Nat Bool"),
      ) { expr(x, types-y + y, value) }
      for (sx, sy, tx, ty) in (
        (15, 25, 14, 42), (51, 56, 21, 42), (98, 23, 55, 72),
        (109, 22, 99, 51), (166, 42, 166, 69), (276, 57, 208, 35),
      ) { arrow((sx, terms-y + sy), (tx, types-y + ty)) }
      arrow((315, terms-y + 32), (302, types-y + 91), dashed: true)
      label(309, terms-y + 21, $times$)
    }
    if stage >= 3 {
      for (x, y, value) in (
        (337, 25, "Pair"), (300, 45, "λX.X→X"),
        (278, 68, "Pair Nat"), (359, 72, "Pair Pair"),
      ) { expr(x, types-y + y, value) }
    }
    if stage >= 4 {
      expr(74, 29, "*")
      for (sx, sy, tx) in ((20, 30, 68), (55, 59, 71), (93, 39, 76),
        (165, 56, 79), (193, 22, 82)) {
        arrow((sx, types-y + sy), (tx, 35))
      }
    }
    if stage >= 5 {
      expr(190, 29, "*⇒*")
      expr(296, 29, "*⇒*⇒*")
      arrow((277, types-y + 61), (195, 35))
      arrow((298, types-y + 38), (201, 35))
      arrow((337, types-y + 18), (300, 35))
      arrow((359, types-y + 65), (355, 49), dashed: true)
      label(357, types-y + 36, $times$)
    }
  })
}
