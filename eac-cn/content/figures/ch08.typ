#import "drawing.typ": *

// 第 8 章第 1 部分（8.1–8.3 节，PDF pp. 405–420 / 原书 pp. 379–394）矢量插图。

// 8.3 节边注图（PDF p. 418 / 原书 p. 392）：示例 CFG
#let ch08-p1-mfig-example-cfg = diagram(136, 152, width: 38%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.5pt)[$B_#idx$])

  bnode(48, 28, "0")
  bnode(24, 52, "1")
  bnode(72, 52, "3")
  bnode(48, 76, "4")
  bnode(96, 76, "6")
  bnode(72, 100, "5")
  bnode(48, 124, "2")

  // 入口边与出口边
  arrow((45.5, 6), (45.5, 20), pen: 0.65pt, size: 3.8)
  arrow((45.5, 131), (45.5, 145), pen: 0.65pt, size: 3.8)

  // 基本块之间的前向控制流边
  arrow((48, 28), (24, 52), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((48, 28), (72, 52), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((24, 52), (48, 124), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((72, 52), (48, 76), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((72, 52), (96, 76), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((48, 76), (72, 100), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((96, 76), (72, 100), gap: 9.5, pen: 0.65pt, size: 3.8)
  arrow((72, 100), (48, 124), gap: 9.5, pen: 0.65pt, size: 3.8)

  // B_2 到 B_0 的圆角回边
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((51, 131))),
    curve.quad(to-pt((51, 142)), to-pt((62, 142))),
    curve.line(to-pt((109, 142))),
    curve.quad(to-pt((120, 142)), to-pt((120, 131))),
    curve.line(to-pt((120, 18))),
    curve.quad(to-pt((120, 7)), to-pt((109, 7))),
    curve.line(to-pt((62, 7))),
    curve.quad(to-pt((51, 7)), to-pt((51, 18))),
    curve.line(to-pt((51, 20))),
  ))
  head((51, 20), (0, 1), pen: 0.65pt, size: 3.8)
})

// 第 8 章第 2 部分（8.4–8.5 节，PDF pp. 420–444）矢量插图。

#let _ch08p2_tm(s) = text(font: "DejaVu Sans Mono", size: 8.2pt, s)
#let _ch08p2_sm(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch08p2_zh(s) = text(font: "SimHei", size: 8.2pt, s)
#let _ch08p2_var(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)

// 无箭头树边（两端留出间隙）。
#let _ch08-p2-tree-seg(a, b, gap: 6.5, pen: 0.6pt) = {
  let d = direction(a, b)
  segment(offset(a, d, gap), offset(b, d, -gap), pen: pen)
}

// 方形加框节点与圆形节点（用于图 8.10 与图 8.11）。
#let _ch08-p2-boxed(x, y, body) = label(
  x,
  y,
  box(
    stroke: 0.65pt + black,
    fill: white,
    inset: (x: 2.4pt, y: 1.4pt),
    text(size: 7.6pt, body),
  ),
)

#let _ch08-p2-circled(x, y, body) = {
  label(x, y, circle(radius: 7.5pt, fill: white, stroke: 0.6pt + black))
  label(x, y, text(size: 7.4pt, body))
}

// 灰色弧形连接箭头（指向已定义子树）。
#let _ch08-p2-gray-curve(points, pen: 0.65pt, size: 3.4) = {
  let to-pt(p) = p.map(v => v * 1pt)
  let c = luma(55%)
  if points.len() == 3 {
    let (a, ctrl, b) = points
    at(0, 0, curve(stroke: pen + c, curve.move(to-pt(a)), curve.quad(to-pt(ctrl), to-pt(b))))
    let d = direction(ctrl, b)
    let base = offset(b, d, -size)
    let normal = (-d.at(1), d.at(0))
    for side in (-1, 1) {
      segment(b, offset(base, normal, side * size * 0.42), pen: pen + c)
    }
  } else {
    let (a, c1, c2, b) = points
    at(0, 0, curve(stroke: pen + c, curve.move(to-pt(a)), curve.cubic(to-pt(c1), to-pt(c2), to-pt(b))))
    let d = direction(c2, b)
    let base = offset(b, d, -size)
    let normal = (-d.at(1), d.at(0))
    for side in (-1, 1) {
      segment(b, offset(base, normal, side * size * 0.42), pen: pen + c)
    }
  }
}

// ---------------------------------------------------------------------------
// 图 8.5：a + b + c + d + e + f + g + h 的潜在树形态（PDF p. 428 / 原书 p. 402）
// ---------------------------------------------------------------------------
#let ch08-p2-fig-8-5 = diagram(458, 150, width: 96%, {
  // (a) 左结合树
  let ax = (104, 90, 76, 62, 48, 34, 20)
  let ay = (12, 27, 42, 57, 72, 87, 102)
  let ax-off = 8
  let arights = ("h", "g", "f", "e", "d", "c")
  for i in range(7) {
    let px = ax.at(i) + ax-off
    let py = ay.at(i)
    label(px, py, _ch08p2_tm("+"))
    if i < 6 {
      let nx = ax.at(i + 1) + ax-off
      let ny = ay.at(i + 1)
      _ch08-p2-tree-seg((px, py), (nx, ny))
      label(px + 14, py + 15, _ch08p2_tm(arights.at(i)))
      _ch08-p2-tree-seg((px, py), (px + 14, py + 15))
    } else {
      label(px - 14, py + 15, _ch08p2_tm("a"))
      label(px + 14, py + 15, _ch08p2_tm("b"))
      _ch08-p2-tree-seg((px, py), (px - 14, py + 15))
      _ch08-p2-tree-seg((px, py), (px + 14, py + 15))
    }
  }
  label(70, 138, _ch08p2_zh("(a) 左结合树"))

  // (b) 右结合树
  let bx = (160, 174, 188, 202, 216, 230, 244)
  let by = (12, 27, 42, 57, 72, 87, 102)
  let blefts = ("a", "b", "c", "d", "e", "f")
  for i in range(7) {
    let px = bx.at(i)
    let py = by.at(i)
    label(px, py, _ch08p2_tm("+"))
    if i < 6 {
      let nx = bx.at(i + 1)
      let ny = by.at(i + 1)
      _ch08-p2-tree-seg((px, py), (nx, ny))
      label(px - 14, py + 15, _ch08p2_tm(blefts.at(i)))
      _ch08-p2-tree-seg((px, py), (px - 14, py + 15))
    } else {
      label(px - 14, py + 15, _ch08p2_tm("g"))
      label(px + 14, py + 15, _ch08p2_tm("h"))
      _ch08-p2-tree-seg((px, py), (px - 14, py + 15))
      _ch08-p2-tree-seg((px, py), (px + 14, py + 15))
    }
  }
  label(202, 138, _ch08p2_zh("(b) 右结合树"))

  // (c) 平衡树
  let leaves = ("a", "b", "c", "d", "e", "f", "g", "h")
  let lx = (283, 305, 327, 349, 371, 393, 415, 437)
  let l2x = (294, 338, 382, 426)
  let l1x = (316, 404)
  let l0x = 360

  label(l0x, 16, _ch08p2_tm("+"))
  for x1 in l1x {
    label(x1, 44, _ch08p2_tm("+"))
    _ch08-p2-tree-seg((l0x, 16), (x1, 44), gap: 7)
  }
  for i in range(4) {
    let p1 = l1x.at(calc.quo(i, 2))
    let x2 = l2x.at(i)
    label(x2, 74, _ch08p2_tm("+"))
    _ch08-p2-tree-seg((p1, 44), (x2, 74), gap: 7)
  }
  for i in range(8) {
    let p2 = l2x.at(calc.quo(i, 2))
    let x3 = lx.at(i)
    label(x3, 104, _ch08p2_tm(leaves.at(i)))
    _ch08-p2-tree-seg((p2, 74), (x3, 104), gap: 7)
  }
  label(360, 138, _ch08p2_zh("(c) 平衡树"))
})

// ---------------------------------------------------------------------------
// 8.4.2 节边注图：示例中的树（PDF p. 430 / 原书 p. 404 & PDF p. 433 / 原书 p. 407）
// ---------------------------------------------------------------------------
#let ch08-p2-mfig-p430 = diagram(204, 106, width: 66%, {
  // 树 1：t_2
  label(50, 24, text(size: 8pt)[$t_2$])
  label(50, 36, _ch08p2_tm("+"))
  label(34, 60, _ch08p2_tm("+"))
  label(66, 60, _ch08p2_tm("c"))
  label(18, 84, _ch08p2_tm("a"))
  label(50, 84, _ch08p2_tm("b"))
  arrow((50, 36), (34, 60), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((50, 36), (66, 60), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((34, 60), (18, 84), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((34, 60), (50, 84), gap: 6.5, pen: 0.6pt, size: 3.2)

  // 树 2：m
  label(96, 10, _ch08p2_tm("m"))
  label(96, 22, _ch08p2_tm("+"))
  label(80, 46, text(size: 8pt)[$t_2$])
  label(112, 46, _ch08p2_tm("d"))
  arrow((96, 22), (80, 46), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((96, 22), (112, 46), gap: 6.5, pen: 0.6pt, size: 3.2)

  // 树 3：n
  label(174, 10, _ch08p2_tm("n"))
  label(174, 22, _ch08p2_tm("×"))
  label(158, 46, _ch08p2_tm("×"))
  label(190, 46, _ch08p2_tm("g"))
  label(142, 70, _ch08p2_tm("×"))
  label(174, 70, _ch08p2_tm("f"))
  label(126, 94, text(size: 8pt)[$t_2$])
  label(158, 94, _ch08p2_tm("e"))
  arrow((174, 22), (158, 46), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((174, 22), (190, 46), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((158, 46), (142, 70), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((158, 46), (174, 70), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((142, 70), (126, 94), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((142, 70), (158, 94), gap: 6.5, pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 8.4.2 节边注图：n 的 n 元树（PDF p. 431 / 原书 p. 405）
// ---------------------------------------------------------------------------
#let ch08-p2-mfig-p431 = diagram(120, 66, width: 38%, {
  label(60, 10, _ch08p2_tm("n"))
  label(60, 22, _ch08p2_tm("×"))
  label(24, 52, text(size: 8pt)[$t_2$])
  label(48, 52, _ch08p2_tm("e"))
  label(72, 52, _ch08p2_tm("f"))
  label(96, 52, _ch08p2_tm("g"))
  arrow((60, 22), (24, 52), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((60, 22), (48, 52), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((60, 22), (72, 52), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((60, 22), (96, 52), gap: 6.5, pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 8.4.2 节边注图：重建后的 n 之树（PDF p. 433 / 原书 p. 407）
// ---------------------------------------------------------------------------
#let ch08-p2-mfig-p433-rebuilt = diagram(124, 84, width: 42%, {
  label(62, 10, _ch08p2_tm("n"))
  label(62, 22, _ch08p2_tm("×"))
  label(36, 46, _ch08p2_tm("×"))
  label(88, 46, _ch08p2_tm("×"))
  label(22, 72, text(size: 8pt)[$t_2$])
  label(50, 72, _ch08p2_tm("e"))
  label(74, 72, _ch08p2_tm("f"))
  label(102, 72, _ch08p2_tm("g"))
  arrow((62, 22), (36, 46), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((62, 22), (88, 46), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((36, 46), (22, 72), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((36, 46), (50, 72), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((88, 46), (74, 72), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((88, 46), (102, 72), gap: 6.5, pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 图 8.10：树高平衡的详细示例（PDF p. 434 / 原书 p. 408）
// ---------------------------------------------------------------------------
#let ch08-p2-fig-8-10 = diagram(476, 238, width: 98%, {
  let code-rows = (
    ($t_1$, [$13 + s$], false),
    ($t_2$, [$t_1 + t$], false),
    ($t_3$, [$t_2 + 4$], true),
    ($t_4$, [$t_3 times u$], false),
    ($t_5$, [$3 times t_4$], false),
    ($t_6$, [$v times t_5$], true),
    ($t_7$, [$w + x$], true),
    ($t_8$, [$t_7 + y$], false),
    ($t_9$, [$t_8 + z$], false),
    ($t_10$, [$t_3 times t_7$], true),
    ($t_11$, [$t_3 + t_9$], true),
  )

  // (a) 原始代码
  for (i, (lhs, rhs, _)) in code-rows.enumerate() {
    let y = 20 + i * 17
    label(22, y, text(size: 8.0pt, lhs))
    label(42, y, text(size: 8.0pt)[$std.sym.arrow.l$])
    at(54, y - 5, text(size: 8.0pt, rhs))
  }
  label(56, 224, _ch08p2_zh("(a) 原始代码"))

  // (c) 寻找根节点
  for (i, (lhs, rhs, is-root)) in code-rows.enumerate() {
    let y = 20 + i * 17
    if is-root {
      _ch08-p2-boxed(376, y, lhs)
    } else {
      label(376, y, text(size: 8.0pt, lhs))
    }
    label(396, y, text(size: 8.0pt)[$std.sym.arrow.l$])
    at(408, y - 5, text(size: 8.0pt, rhs))
  }
  label(412, 224, _ch08p2_zh("(c) 寻找根节点"))

  // (b) 代码中的树
  // t_6 树（左上）
  _ch08-p2-boxed(168, 14, [$t_6$])
  label(168, 29, _ch08p2_tm("×"))
  label(138, 48, _ch08p2_tm("v"))
  label(186, 48, _ch08p2_tm("×"))
  label(154, 67, _ch08p2_tm("3"))
  label(202, 67, _ch08p2_tm("×"))
  _ch08-p2-circled(174, 88, [$t_3$])
  label(220, 88, _ch08p2_tm("u"))
  arrow((168, 29), (138, 48), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((168, 29), (186, 48), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((186, 48), (154, 67), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((186, 48), (202, 67), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((202, 67), (174, 88), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((202, 67), (220, 88), gap: 6.5, pen: 0.6pt, size: 3.2)

  // t_10 树（右上）
  _ch08-p2-boxed(294, 14, [$t_10$])
  label(294, 29, _ch08p2_tm("×"))
  _ch08-p2-circled(274, 49, [$t_3$])
  _ch08-p2-circled(314, 49, [$t_7$])
  arrow((294, 29), (274, 49), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((294, 29), (314, 49), gap: 7.5, pen: 0.6pt, size: 3.2)

  // t_11 树（右中）
  _ch08-p2-boxed(294, 74, [$t_11$])
  label(294, 89, _ch08p2_tm("+"))
  _ch08-p2-circled(272, 108, [$t_3$])
  label(310, 108, _ch08p2_tm("+"))
  label(292, 127, _ch08p2_tm("+"))
  label(326, 127, _ch08p2_tm("z"))
  _ch08-p2-circled(274, 147, [$t_7$])
  label(308, 147, _ch08p2_tm("y"))
  arrow((294, 89), (272, 108), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((294, 89), (310, 108), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((310, 108), (292, 127), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((310, 108), (326, 127), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((292, 127), (274, 147), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((292, 127), (308, 147), gap: 6.5, pen: 0.6pt, size: 3.2)

  // t_3 树（左下）
  _ch08-p2-boxed(198, 134, [$t_3$])
  label(198, 149, _ch08p2_tm("+"))
  label(180, 167, _ch08p2_tm("+"))
  label(216, 167, _ch08p2_tm("4"))
  label(162, 185, _ch08p2_tm("+"))
  label(198, 185, _ch08p2_tm("t"))
  label(144, 203, _ch08p2_tm("13"))
  label(180, 203, _ch08p2_tm("s"))
  arrow((198, 149), (180, 167), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((198, 149), (216, 167), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((180, 167), (162, 185), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((180, 167), (198, 185), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((162, 185), (144, 203), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((162, 185), (180, 203), gap: 6.5, pen: 0.6pt, size: 3.2)

  // t_7 树（右下）
  _ch08-p2-boxed(274, 174, [$t_7$])
  label(274, 187, _ch08p2_tm("+"))
  label(256, 205, _ch08p2_tm("w"))
  label(292, 205, _ch08p2_tm("x"))
  arrow((274, 187), (256, 205), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((274, 187), (292, 205), gap: 6.5, pen: 0.6pt, size: 3.2)

  // 灰色指向连接（到 t_3 与 t_7）
  _ch08-p2-gray-curve(((174, 95.5), (178, 114), (192, 127)))
  _ch08-p2-gray-curve(((268, 54), (242, 82), (220, 108), (200, 127)))
  _ch08-p2-gray-curve(((264.5, 108), (234, 110), (206, 127)))
  _ch08-p2-gray-curve(((321, 51), (344, 96), (344, 152), (284, 172)))
  _ch08-p2-gray-curve(((274, 154.5), (274, 160), (274, 166.5)))

  label(234, 224, _ch08p2_zh("(b) 代码中的树"))
})

// ---------------------------------------------------------------------------
// 图 8.11：平衡后的代码结构（PDF p. 436 / 原书 p. 410）
// ---------------------------------------------------------------------------
#let ch08-p2-fig-8-11 = diagram(420, 222, width: 92%, {
  let code-rows = (
    ($n_0$, [$17 + t$]),
    ($t_3$, [$n_0 + s$]),
    ($t_7$, [$x + w$]),
    ($n_1$, [$z + y$]),
    ($n_2$, [$n_1 + t_7$]),
    ($t_11$, [$n_2 + t_3$]),
    ($t_10$, [$t_7 times t_3$]),
    ($n_3$, [$3 times v$]),
    ($n_4$, [$n_3 times u$]),
    ($t_6$, [$n_4 times t_3$]),
  )

  // (a) 变换后的代码
  for (i, (lhs, rhs)) in code-rows.enumerate() {
    let y = 24 + i * 17
    label(34, y, text(size: 8.0pt, lhs))
    label(54, y, text(size: 8.0pt)[$std.sym.arrow.l$])
    at(68, y - 5, text(size: 8.0pt, rhs))
  }
  label(70, 208, _ch08p2_zh("(a) 变换后的代码"))

  // (b) 变换后代码中的树
  // t_10 树（左上）
  _ch08-p2-boxed(208, 14, [$t_10$])
  label(208, 29, _ch08p2_tm("×"))
  _ch08-p2-circled(188, 49, [$t_7$])
  _ch08-p2-circled(228, 49, [$t_3$])
  arrow((208, 29), (188, 49), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((208, 29), (228, 49), gap: 7.5, pen: 0.6pt, size: 3.2)

  // t_11 树（右上）
  _ch08-p2-boxed(342, 14, [$t_11$])
  label(342, 29, _ch08p2_tm("+"))
  label(322, 48, _ch08p2_tm("+"))
  _ch08-p2-circled(364, 48, [$t_3$])
  label(302, 67, _ch08p2_tm("+"))
  _ch08-p2-circled(342, 67, [$t_7$])
  label(284, 86, _ch08p2_tm("z"))
  label(320, 86, _ch08p2_tm("y"))
  arrow((342, 29), (322, 48), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((342, 29), (364, 48), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((322, 48), (302, 67), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((322, 48), (342, 67), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((302, 67), (284, 86), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((302, 67), (320, 86), gap: 6.5, pen: 0.6pt, size: 3.2)

  // t_7 树（左中）
  _ch08-p2-boxed(188, 98, [$t_7$])
  label(188, 113, _ch08p2_tm("+"))
  label(170, 132, _ch08p2_tm("x"))
  label(206, 132, _ch08p2_tm("w"))
  arrow((188, 113), (170, 132), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((188, 113), (206, 132), gap: 6.5, pen: 0.6pt, size: 3.2)

  // t_6 树（中下）
  _ch08-p2-boxed(274, 118, [$t_6$])
  label(274, 133, _ch08p2_tm("×"))
  label(254, 152, _ch08p2_tm("×"))
  _ch08-p2-circled(294, 152, [$t_3$])
  label(234, 171, _ch08p2_tm("×"))
  label(272, 171, _ch08p2_tm("u"))
  label(214, 190, _ch08p2_tm("3"))
  label(252, 190, _ch08p2_tm("v"))
  arrow((274, 133), (254, 152), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((274, 133), (294, 152), gap: 7.5, pen: 0.6pt, size: 3.2)
  arrow((254, 152), (234, 171), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((254, 152), (272, 171), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((234, 171), (214, 190), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((234, 171), (252, 190), gap: 6.5, pen: 0.6pt, size: 3.2)

  // t_3 树（右下）
  _ch08-p2-boxed(360, 136, [$t_3$])
  label(360, 151, _ch08p2_tm("+"))
  label(342, 170, _ch08p2_tm("+"))
  label(378, 170, _ch08p2_tm("s"))
  label(322, 189, _ch08p2_tm("17"))
  label(360, 189, _ch08p2_tm("t"))
  arrow((360, 151), (342, 170), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((360, 151), (378, 170), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((342, 170), (322, 189), gap: 6.5, pen: 0.6pt, size: 3.2)
  arrow((342, 170), (360, 189), gap: 6.5, pen: 0.6pt, size: 3.2)

  // 灰色指向连接（到 t_7 与 t_3）
  _ch08-p2-gray-curve(((188, 56.5), (188, 74), (188, 90.5)))
  _ch08-p2-gray-curve(((342, 74.5), (344, 106), (242, 102), (197, 98)))
  _ch08-p2-gray-curve(((231, 56), (252, 102), (336, 100), (355, 128)))
  _ch08-p2-gray-curve(((365, 55.5), (372, 92), (366, 114), (362, 128)))
  _ch08-p2-gray-curve(((301.5, 152), (328, 150), (351, 136)))

  label(282, 208, _ch08p2_zh("(b) 变换后代码中的树"))
})

// ---------------------------------------------------------------------------
// 公共 EBB 控制流图（图 8.12(a)、p.440 边注图、p.444 边注图复用）
// ---------------------------------------------------------------------------
#let _ch08-p2-ebb-cfg(ox, oy) = {
  let b0 = (ox + 48, oy + 28)
  let b1 = (ox + 16, oy + 58)
  let b3 = (ox + 80, oy + 58)
  let b4 = (ox + 54, oy + 90)
  let b6 = (ox + 106, oy + 90)
  let b5 = (ox + 80, oy + 122)
  let b2 = (ox + 48, oy + 156)

  arrow((ox + 48, oy + 2), (ox + 48, oy + 20), pen: 0.6pt, size: 3.4)
  label(b0.at(0), b0.at(1), text(size: 8.2pt)[$B_0$])
  label(b1.at(0), b1.at(1), text(size: 8.2pt)[$B_1$])
  label(b3.at(0), b3.at(1), text(size: 8.2pt)[$B_3$])
  label(b4.at(0), b4.at(1), text(size: 8.2pt)[$B_4$])
  label(b6.at(0), b6.at(1), text(size: 8.2pt)[$B_6$])
  label(b5.at(0), b5.at(1), text(size: 8.2pt)[$B_5$])
  label(b2.at(0), b2.at(1), text(size: 8.2pt)[$B_2$])
  arrow((ox + 48, oy + 164), (ox + 48, oy + 182), pen: 0.6pt, size: 3.4)

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b0, b3, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b3, b4, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b3, b6, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b4, b5, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b6, b5, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b5, b2, gap: 9.5, pen: 0.6pt, size: 3.4)
}

// 图 8.12：超局部值编号的示例（PDF p. 438 / 原书 p. 412）
#let ch08-p2-fig-8-12 = diagram(466, 224, width: 98%, {
  // (a) 控制流图
  _ch08-p2-ebb-cfg(8, 12)
  label(56, 210, _ch08p2_zh("(a) 控制流图"))

  // (b) 对应的低级代码
  let draw-block(bx, by, hdr, rows) = {
    label(bx, by, text(size: 8.2pt)[#hdr:])
    for (i, r) in rows.enumerate() {
      at(bx + 14, by - 5 + i * 12, text(size: 7.9pt, r))
    }
  }

  draw-block(156, 18, [$B_0$], (
    [$m_0 std.sym.arrow.l a_0 + b_0$],
    [$n_0 std.sym.arrow.l a_0 + b_0$],
    [$(a_0 > b_0) std.sym.arrow.r B_1, B_3$],
  ))
  draw-block(156, 62, [$B_1$], (
    [$p_0 std.sym.arrow.l c_0 + d_0$],
    [$r_0 std.sym.arrow.l c_0 + d_0$],
    [$std.sym.arrow.r B_2$],
  ))
  draw-block(156, 106, [$B_2$], (
    [$r_2 std.sym.arrow.l phi.alt(r_0, r_1)$],
    [$y_0 std.sym.arrow.l a_0 + b_0$],
    [$z_0 std.sym.arrow.l c_0 + d_0$],
    [$std.sym.arrow.r italic("exit")$],
  ))
  draw-block(156, 162, [$B_3$], (
    [$q_0 std.sym.arrow.l a_0 + b_0$],
    [$r_1 std.sym.arrow.l c_0 + d_0$],
    [$(a_0 > b_0) std.sym.arrow.r B_4, B_6$],
  ))

  draw-block(324, 18, [$B_4$], (
    [$e_0 std.sym.arrow.l b_0 + 18$],
    [$s_0 std.sym.arrow.l a_0 + b_0$],
    [$u_0 std.sym.arrow.l e_0 + f_0$],
    [$std.sym.arrow.r B_5$],
  ))
  draw-block(324, 74, [$B_5$], (
    [$e_2 std.sym.arrow.l phi.alt(e_0, e_1)$],
    [$u_2 std.sym.arrow.l phi.alt(u_0, u_1)$],
    [$v_0 std.sym.arrow.l a_0 + b_0$],
    [$w_0 std.sym.arrow.l c_0 + d_0$],
    [$x_0 std.sym.arrow.l e_2 + f_0$],
    [$std.sym.arrow.r B_2$],
  ))
  draw-block(324, 154, [$B_6$], (
    [$e_1 std.sym.arrow.l a_0 + 17$],
    [$t_0 std.sym.arrow.l c_0 + d_0$],
    [$u_1 std.sym.arrow.l e_1 + f_0$],
    [$std.sym.arrow.r B_5$],
  ))

  label(308, 210, _ch08p2_zh("(b) 对应的低级代码"))
})

// 8.5.1 节边注图：示例的控制流图（PDF p. 440 / 原书 p. 414）
#let ch08-p2-mfig-p440-cfg = diagram(128, 192, width: 34%, {
  _ch08-p2-ebb-cfg(16, 4)
})

// 第 8 章第 3 部分（8.6 节，PDF pp. 444–456 / 原书 pp. 418–430）矢量插图。

#let _ch08p3_tm(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch08p3_lbl(s) = text(size: 7.8pt, s)
#let _ch08p3_zh(s) = text(font: "SimHei", size: 8.2pt, s)

// 圆角矩形基本块节点（用于 p447 边注 CFG）。
#let _ch08-p3-round-box(x, y, w, h, body, radius: 4pt, pen: 0.6pt) = {
  at(x, y, rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: white,
    stroke: pen,
    radius: radius,
    align(center + horizon, box(inset: 2pt, body)),
  ))
}

// ---------------------------------------------------------------------------
// 8.6.1 节边注图：示例的 CFG（PDF p. 447 / 原书 p. 421）
// ---------------------------------------------------------------------------
#let ch08-p3-mfig-p447-cfg = diagram(184, 186, width: 58%, {
  let to-pt(p) = p.map(v => v * 1pt)

  // 各基本块标签与节点框
  label(18, 12, text(size: 8.0pt)[$B_0:$])
  _ch08-p3-round-box(32, 4, 50, 16, [#_ch08p3_tm("i") $std.sym.arrow.l$ #_ch08p3_tm("1")])

  label(18, 48, text(size: 8.0pt)[$B_1:$])
  _ch08-p3-round-box(32, 40, 68, 16, _ch08p3_tm("(test on i)"))

  label(96, 80, text(size: 8.0pt)[$B_2:$])
  _ch08-p3-round-box(108, 72, 46, 16, [#_ch08p3_tm("s") $std.sym.arrow.l$ #_ch08p3_tm("0")])

  label(18, 127, text(size: 8.0pt)[$B_3:$])
  _ch08-p3-round-box(32, 107, 68, 40, align(left)[
    #set par(leading: 0.38em)
    #_ch08p3_tm("s") $std.sym.arrow.l$ #_ch08p3_tm("s + i") \
    #_ch08p3_tm("i") $std.sym.arrow.l$ #_ch08p3_tm("i + 1") \
    #_ch08p3_tm("(test on i)")
  ])

  label(18, 174, text(size: 8.0pt)[$B_4:$])
  _ch08-p3-round-box(32, 166, 54, 16, _ch08p3_tm("print s"))

  // B_0 -> B_1
  arrow((57, 20), (57, 40), pen: 0.6pt, size: 3.4)

  // B_1 -> B_3
  arrow((57, 56), (57, 107), pen: 0.6pt, size: 3.4)

  // B_1 -> B_2（由 B_1 底边右侧向右弯曲进入 B_2 顶边）
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((84, 56))),
    curve.quad(to-pt((84, 63)), to-pt((92, 63))),
    curve.line(to-pt((123, 63))),
    curve.quad(to-pt((131, 63)), to-pt((131, 72))),
  ))
  head((131, 72), (0, 1), pen: 0.6pt, size: 3.4)

  // B_2 -> B_3（由 B_2 底边向左下弯曲进入 B_3 顶边右侧）
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((131, 88))),
    curve.quad(to-pt((131, 97)), to-pt((123, 97))),
    curve.line(to-pt((93, 97))),
    curve.quad(to-pt((84, 97)), to-pt((84, 107))),
  ))
  head((84, 107), (0, 1), pen: 0.6pt, size: 3.4)

  // B_3 -> B_4
  arrow((57, 147), (57, 166), pen: 0.6pt, size: 3.4)

  // 回边 B_3 -> B_1
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((100, 127))),
    curve.line(to-pt((162, 127))),
    curve.quad(to-pt((170, 127)), to-pt((170, 119))),
    curve.line(to-pt((170, 37))),
    curve.quad(to-pt((170, 29)), to-pt((162, 29))),
    curve.line(to-pt((84, 29))),
    curve.quad(to-pt((76, 29)), to-pt((76, 40))),
  ))
  head((76, 40), (0, 1), pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 8.6.2 节边注图 1：分支频率悬殊的示例 CFG（PDF p. 450 / 原书 p. 424）
// ---------------------------------------------------------------------------
#let ch08-p3-mfig-p450-cfg = diagram(116, 86, width: 38%, {
  let b0 = (58, 12)
  let b1 = (24, 43)
  let b3 = (92, 43)
  let b2 = (58, 74)

  label(b0.at(0), b0.at(1), text(size: 8.2pt)[$B_0$])
  label(b1.at(0), b1.at(1), text(size: 8.2pt)[$B_1$])
  label(b3.at(0), b3.at(1), text(size: 8.2pt)[$B_3$])
  label(b2.at(0), b2.at(1), text(size: 8.2pt)[$B_2$])

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b0, b3, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b3, b2, gap: 9.5, pen: 0.6pt, size: 3.4)

  label(33, 21, _ch08p3_lbl("1"))
  label(86, 21, _ch08p3_lbl("100"))
  label(33, 64, _ch08p3_lbl("1"))
  label(86, 64, _ch08p3_lbl("100"))
})

// ---------------------------------------------------------------------------
// 8.6.2 节边注图 2：慢速布局与快速布局（PDF p. 450 / 原书 p. 424）
// ---------------------------------------------------------------------------
#let _ch08-p3-layout-panel(ox, cells, w-lbl, title) = {
  let to-pt(p) = p.map(v => v * 1pt)
  let w = 24
  let ch = 18
  let sy = 8

  mem-stack(ox, sy, w, cells, cell-h: ch, pen: 0.6pt)

  // 外侧前向跳转：从第 0 块（B_0）右侧跳至第 4 块（B_3 或 B_1）右侧
  let x-out = ox + w + 28
  let y-top = sy + 14
  let y-bot = sy + 4 * ch + 11
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((ox + w, y-top))),
    curve.line(to-pt((x-out - 6, y-top))),
    curve.quad(to-pt((x-out, y-top)), to-pt((x-out, y-top + 6))),
    curve.line(to-pt((x-out, y-bot - 6))),
    curve.quad(to-pt((x-out, y-bot)), to-pt((x-out - 6, y-bot))),
    curve.line(to-pt((ox + w, y-bot))),
  ))
  head((ox + w, y-bot), (-1, 0), pen: 0.6pt, size: 3.3)

  // 内侧后向跳转：从第 4 块右侧跳回第 2 块（B_2）右侧
  let x-in = ox + w + 16
  let y-bot2 = sy + 4 * ch + 5
  let y-mid = sy + 2 * ch + 9
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((ox + w, y-bot2))),
    curve.line(to-pt((x-in - 5, y-bot2))),
    curve.quad(to-pt((x-in, y-bot2)), to-pt((x-in, y-bot2 - 5))),
    curve.line(to-pt((x-in, y-mid + 5))),
    curve.quad(to-pt((x-in, y-mid)), to-pt((x-in - 5, y-mid))),
    curve.line(to-pt((ox + w, y-mid))),
  ))
  head((ox + w, y-mid), (-1, 0), pen: 0.6pt, size: 3.3)

  // 分支频度标注
  label(ox + w + 12, sy + 7, _ch08p3_lbl(w-lbl))
  label(ox + w + 12, sy + 5 * ch + 4, _ch08p3_lbl(w-lbl))

  // 底部标题
  label(ox + w / 2 + 12, 122, _ch08p3_zh(title))
}

#let ch08-p3-mfig-p450-layouts = diagram(184, 134, width: 66%, {
  _ch08-p3-layout-panel(14, ([$B_0$], [$B_1$], [$B_2$], [$dots.h$], [$B_3$]), "100", "慢速布局")
  _ch08-p3-layout-panel(106, ([$B_0$], [$B_3$], [$B_2$], [$dots.h$], [$B_1$]), "1", "快速布局")
})

// ---------------------------------------------------------------------------
// 公共加权示例 CFG（p452 边注图与图 8.18(a) 复用，PDF pp. 452–453）
// ---------------------------------------------------------------------------
#let _ch08-p3-example-cfg(ox, oy) = {
  let b0 = (ox + 60, oy + 26)
  let b1 = (ox + 38, oy + 52)
  let b5 = (ox + 82, oy + 52)
  let b2 = (ox + 16, oy + 78)
  let b4 = (ox + 60, oy + 78)
  let b3 = (ox + 38, oy + 104)

  // 入口与出口边
  arrow((ox + 60, oy + 2), (ox + 60, oy + 18), pen: 0.6pt, size: 3.4)
  label(ox + 70, oy + 10, _ch08p3_lbl("10"))
  arrow((ox + 38, oy + 112), (ox + 38, oy + 128), pen: 0.6pt, size: 3.4)
  label(ox + 48, oy + 120, _ch08p3_lbl("10"))

  // 节点
  label(b0.at(0), b0.at(1), text(size: 8.2pt)[$B_0$])
  label(b1.at(0), b1.at(1), text(size: 8.2pt)[$B_1$])
  label(b5.at(0), b5.at(1), text(size: 8.2pt)[$B_5$])
  label(b2.at(0), b2.at(1), text(size: 8.2pt)[$B_2$])
  label(b4.at(0), b4.at(1), text(size: 8.2pt)[$B_4$])
  label(b3.at(0), b3.at(1), text(size: 8.2pt)[$B_3$])

  // 边
  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b0, b5, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b4, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b5, b4, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b4, b3, gap: 9.5, pen: 0.6pt, size: 3.4)

  // 边权标注
  label(ox + 42, oy + 36, _ch08p3_lbl("7"))
  label(ox + 78, oy + 36, _ch08p3_lbl("3"))
  label(ox + 20, oy + 62, _ch08p3_lbl("5"))
  label(ox + 55, oy + 61, _ch08p3_lbl("2"))
  label(ox + 78, oy + 68, _ch08p3_lbl("3"))
  label(ox + 20, oy + 93, _ch08p3_lbl("5"))
  label(ox + 56, oy + 93, _ch08p3_lbl("5"))
}

// 8.6.2 节边注图：示例 CFG（PDF p. 452 / 原书 p. 426）
#let ch08-p3-mfig-p452-cfg = diagram(112, 134, width: 38%, {
  _ch08-p3-example-cfg(6, 2)
})

// 图 8.18(a)：示例 CFG（PDF p. 453 / 原书 p. 427）
#let ch08-p3-fig-8-18-a = diagram(112, 134, width: 82%, {
  _ch08-p3-example-cfg(6, 2)
})

// ---------------------------------------------------------------------------
// 8.6.2 节边注图：最后一个示例的 CFG（PDF p. 455 / 原书 p. 429）
// ---------------------------------------------------------------------------
#let ch08-p3-mfig-p455-cfg = diagram(122, 146, width: 40%, {
  let b0 = (60, 30)
  let b1 = (24, 58)
  let b4 = (94, 58)
  let b2 = (60, 84)
  let b3 = (94, 114)

  // 入口与出口边
  arrow((60, 6), (60, 21), pen: 0.6pt, size: 3.4)
  label(70, 13, _ch08p3_lbl("10"))
  arrow((94, 123), (94, 140), pen: 0.6pt, size: 3.4)
  label(104, 132, _ch08p3_lbl("10"))

  // 节点
  label(b0.at(0), b0.at(1), text(size: 8.2pt)[$B_0$])
  label(b1.at(0), b1.at(1), text(size: 8.2pt)[$B_1$])
  label(b4.at(0), b4.at(1), text(size: 8.2pt)[$B_4$])
  label(b2.at(0), b2.at(1), text(size: 8.2pt)[$B_2$])
  label(b3.at(0), b3.at(1), text(size: 8.2pt)[$B_3$])

  // 边
  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b0, b2, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b0, b4, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b4, b3, gap: 9.5, pen: 0.6pt, size: 3.4)

  // 边权标注
  label(35, 40, _ch08p3_lbl("1"))
  label(67, 56, _ch08p3_lbl("7"))
  label(83, 40, _ch08p3_lbl("2"))
  label(35, 74, _ch08p3_lbl("1"))
  label(70, 102, _ch08p3_lbl("8"))
  label(101, 86, _ch08p3_lbl("2"))
})

// 第 8 章第 4 部分（8.7–8.8 节、本章注记与习题，PDF pp. 456–474 / 原书 pp. 430–448）矢量插图。

#let _ch08-p4-tm(s) = text(font: "DejaVu Sans Mono", size: 7.8pt, s)
#let _ch08-p4-sm(s) = text(font: "DejaVu Sans Mono", size: 7.0pt, s)
#let _ch08-p4-zh(s) = text(font: "SimHei", size: 8.2pt, s)

// 小基本块圆角矩形（用于图 8.20）
#let _ch08-p4-bb(cx, cy, w: 24, h: 11, stroke-col: black) = {
  at(cx - w / 2, cy - h / 2, rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: white,
    stroke: 0.6pt + stroke-col,
    radius: 2.5pt,
  ))
}

// 绘制带弧角的正交/折线连接，末段带箭头（points 依次为顶点，r 为圆角半径）
#let _ch08-p4-rounded-poly(pts, r: 6, pen: 0.6pt, col: black, head-size: 3.4) = {
  let to-pt(p) = p.map(v => v * 1pt)
  let elems = (curve.move(to-pt(pts.first())),)
  let n = pts.len()
  for i in range(1, n - 1) {
    let p-prev = pts.at(i - 1)
    let p-curr = pts.at(i)
    let p-next = pts.at(i + 1)
    let d1 = direction(p-curr, p-prev)
    let d2 = direction(p-curr, p-next)
    let c-start = offset(p-curr, d1, r)
    let c-end = offset(p-curr, d2, r)
    elems.push(curve.line(to-pt(c-start)))
    elems.push(curve.quad(to-pt(p-curr), to-pt(c-end)))
  }
  elems.push(curve.line(to-pt(pts.last())))
  at(0, 0, curve(stroke: pen + col, ..elems))
  head(pts.last(), direction(pts.at(n - 2), pts.last()), pen: pen + col, size: head-size)
}

// 绘制过程 fee（用于图 8.20(a) 与 8.20(b)）
#let _ch08-p4-draw-fee(ox, oy) = {
  let w = 82
  let h = 98
  at(ox, oy, rect(width: w * 1pt, height: h * 1pt, radius: 7pt, stroke: 0.6pt + black, fill: none))
  at(ox + 5, oy + 4, _ch08-p4-tm("fee"))

  let b1 = (ox + 41, oy + 17)
  let b2 = (ox + 21, oy + 40)
  let b3 = (ox + 60, oy + 40)
  let b4 = (ox + 60, oy + 63)
  let b5 = (ox + 41, oy + 83)

  for b in (b1, b2, b3, b4, b5) {
    _ch08-p4-bb(b.at(0), b.at(1))
  }

  arrow((ox + 41, oy), (ox + 41, oy + 11.5), pen: 0.6pt, size: 3.2)
  arrow((ox + 35, oy + 22.5), (ox + 21, oy + 34.5), pen: 0.6pt, size: 3.2)
  arrow((ox + 47, oy + 22.5), (ox + 60, oy + 34.5), pen: 0.6pt, size: 3.2)
  arrow((ox + 21, oy + 45.5), (ox + 35, oy + 77.5), pen: 0.6pt, size: 3.2)
  arrow((ox + 56, oy + 68.5), (ox + 47, oy + 77.5), pen: 0.6pt, size: 3.2)
  arrow((ox + 41, oy + 88.5), (ox + 41, oy + h), pen: 0.6pt, size: 3.2)

  // to foe 与 return 外部箭头
  arrow((ox + 72, oy + 40), (ox + 87, oy + 40), pen: 0.6pt, size: 3.2)
  at(ox + 90, oy + 36, _ch08-p4-sm("to foe"))
  arrow((ox + 87, oy + 63), (ox + 72, oy + 63), pen: 0.6pt, size: 3.2)
  at(ox + 90, oy + 59, _ch08-p4-sm("return"))
}

// 绘制过程 foe（standalone: true 为独立过程；false 为内联在 fie 中的灰色外框）
#let _ch08-p4-draw-foe(ox, oy, standalone: true) = {
  let w = 96
  let h = 118
  let fcol = if standalone { black } else { luma(52%) }
  at(ox, oy, rect(width: w * 1pt, height: h * 1pt, radius: 6pt, stroke: 0.6pt + fcol, fill: none))
  at(ox + 5, oy + 4, text(font: "DejaVu Sans Mono", size: 7.8pt, fill: fcol, "foe"))

  let b1 = (ox + 41, oy + 16)
  let b2 = (ox + 20, oy + 38)
  let b3 = (ox + 62, oy + 38)
  let b4 = (ox + 46, oy + 60)
  let b5 = (ox + 78, oy + 60)
  let b6 = (ox + 62, oy + 81)
  let b7 = (ox + 41, oy + 102)

  for b in (b1, b2, b3, b4, b5, b6, b7) {
    _ch08-p4-bb(b.at(0), b.at(1), w: 22, h: 10.5)
  }

  if standalone {
    arrow((ox + 41, oy), (ox + 41, oy + 10.5), pen: 0.6pt, size: 3.2)
    arrow((ox + 41, oy + 107.5), (ox + 41, oy + h), pen: 0.6pt, size: 3.2)
  }

  arrow((ox + 35, oy + 21.25), (ox + 20, oy + 32.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 47, oy + 21.25), (ox + 62, oy + 32.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 56, oy + 43.25), (ox + 46, oy + 54.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 68, oy + 43.25), (ox + 78, oy + 54.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 46, oy + 65.25), (ox + 57, oy + 75.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 78, oy + 65.25), (ox + 67, oy + 75.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 20, oy + 43.25), (ox + 35, oy + 96.75), pen: 0.6pt, size: 3.2)
  arrow((ox + 59, oy + 86.25), (ox + 47, oy + 96.75), pen: 0.6pt, size: 3.2)
}

// ---------------------------------------------------------------------------
// 图 8.20：内联替换示例（PDF p. 458 / 原书 p. 432）
// ---------------------------------------------------------------------------
#let ch08-p4-fig-8-20 = diagram(470, 316, width: 96%, {
  // ===== 面板 (a) 原始代码 =====
  _ch08-p4-draw-fee(12, 8)
  _ch08-p4-draw-foe(116, 84, standalone: true)

  // fie（左下）
  let fx = 12
  let fy = 160
  let fw = 82
  let fh = 126
  at(fx, fy, rect(width: fw * 1pt, height: fh * 1pt, radius: 7pt, stroke: 0.6pt + black, fill: none))
  at(fx + 5, fy + 4, _ch08-p4-tm("fie"))

  let fb1 = (fx + 41, fy + 17)
  let fb2 = (fx + 24, fy + 40)
  let fb3 = (fx + 44, fy + 64)
  let fb4 = (fx + 44, fy + 88)
  let fb5 = (fx + 30, fy + 110)

  for b in (fb1, fb2, fb3, fb4, fb5) {
    _ch08-p4-bb(b.at(0), b.at(1))
  }

  arrow((fx + 41, fy), (fx + 41, fy + 11.5), pen: 0.6pt, size: 3.2)
  arrow((fx + 35, fy + 22.5), (fx + 24, fy + 34.5), pen: 0.6pt, size: 3.2)
  arrow((fx + 28, fy + 45.5), (fx + 44, fy + 58.5), pen: 0.6pt, size: 3.2)
  arrow((fx + 38, fy + 93.5), (fx + 30, fy + 104.5), pen: 0.6pt, size: 3.2)
  arrow((fx + 20, fy + 45.5), (fx + 25, fy + 104.5), pen: 0.6pt, size: 3.2)
  arrow((fx + 30, fy + 115.5), (fx + 30, fy + fh), pen: 0.6pt, size: 3.2)

  // fie 的 to foe 与 return
  arrow((fx + 56, fy + 64), (fx + 87, fy + 64), pen: 0.6pt, size: 3.2)
  at(fx + 90, fy + 60, _ch08-p4-sm("to foe"))
  arrow((fx + 87, fy + 88), (fx + 56, fy + 88), pen: 0.6pt, size: 3.2)
  at(fx + 90, fy + 84, _ch08-p4-sm("return"))

  // fie 的循环回边（右侧绕回 fb2）
  _ch08-p4-rounded-poly((
    (fx + 50, fy + 93.5),
    (fx + 50, fy + 99),
    (fx + 69, fy + 99),
    (fx + 69, fy + 40),
    (fx + 36, fy + 40),
  ), r: 5, pen: 0.6pt, head-size: 3.2)

  label(112, 304, _ch08-p4-zh("(a) 原始代码"))

  // ===== 面板 (b) 将 foe 内联到 fie 之后 =====
  _ch08-p4-draw-fee(222, 8)
  _ch08-p4-draw-foe(228, 168, standalone: true)

  // fie（右侧大框）
  let bx = 352
  let by = 18
  let bw = 112
  let bh = 268
  at(bx, by, rect(width: bw * 1pt, height: bh * 1pt, radius: 7pt, stroke: 0.6pt + black, fill: none))
  at(bx + 5, by + 4, _ch08-p4-tm("fie"))

  let bb1 = (bx + 44, by + 17)
  let bb2 = (bx + 30, by + 40)
  let bb3 = (bx + 49, by + 63)

  _ch08-p4-bb(bb1.at(0), bb1.at(1))
  _ch08-p4-bb(bb2.at(0), bb2.at(1))
  _ch08-p4-bb(bb3.at(0), bb3.at(1))

  arrow((bx + 44, by), (bx + 44, by + 11.5), pen: 0.6pt, size: 3.2)
  arrow((bx + 38, by + 22.5), (bx + 30, by + 34.5), pen: 0.6pt, size: 3.2)
  arrow((bx + 34, by + 45.5), (bx + 49, by + 57.5), pen: 0.6pt, size: 3.2)

  // 内联在 fie 内部的 foe 副本
  let ix = bx + 13
  let iy = by + 81
  _ch08-p4-draw-foe(ix, iy, standalone: false)

  // bb3 -> 内联 foe 的 b1
  arrow((bx + 52, by + 68.5), (ix + 41, iy + 10.75), pen: 0.6pt, size: 3.2)

  let bb4 = (bx + 42, by + 222)
  let bb5 = (bx + 36, by + 247)
  _ch08-p4-bb(bb4.at(0), bb4.at(1))
  _ch08-p4-bb(bb5.at(0), bb5.at(1))

  // 内联 foe 的 b7 -> bb4
  arrow((ix + 41, iy + 107.25), (bx + 44, by + 216.5), pen: 0.6pt, size: 3.2)
  // bb4 -> bb5 与退出边
  arrow((bx + 44, by + 227.5), (bx + 36, by + 241.5), pen: 0.6pt, size: 3.2)
  arrow((bx + 36, by + 252.5), (bx + 36, by + bh), pen: 0.6pt, size: 3.2)

  // fie 的循环回边（从 bb4 底部向左上方绕回 bb2 左侧）
  _ch08-p4-rounded-poly((
    (bx + 36, by + 227.5),
    (bx + 36, by + 234),
    (bx + 5, by + 234),
    (bx + 5, by + 40),
    (bx + 18, by + 40),
  ), r: 5, pen: 0.6pt, head-size: 3.2)
  // bb2 -> bb5（循环出口，从内联 foe 左侧绕下）
  _ch08-p4-rounded-poly((
    (bx + 22, by + 45.5),
    (bx + 22, by + 56),
    (bx + 9.5, by + 56),
    (bx + 9.5, by + 247),
    (bx + 24, by + 247),
  ), r: 4, pen: 0.6pt, head-size: 3.2)

  label(346, 304, _ch08-p4-zh("(b) 将 foe 内联到 fie 之后"))
})

// ---------------------------------------------------------------------------
// 图 8.23：过程布局算法的执行步骤（PDF p. 464 / 原书 p. 438）
// ---------------------------------------------------------------------------
#let ch08-p4-fig-8-23 = diagram(466, 526, width: 98%, {
  let pn(x, y, body) = label(x, y, text(size: 7.8pt, body))
  let wt(x, y, body, col: black) = label(x, y, text(size: 7.2pt, fill: col, body))
  let edge(a, b, gap: 8.5) = arrow(a, b, gap: gap, pen: 0.6pt, size: 3.2)

  // 绘制单行右侧的表格头部、List(x) 与 Q
  let draw-state(ry, cols, lists, q-lines, list-y-off: 27, q-y-off: 46) = {
    let bx0 = 184
    let first-x = cols.first().at(1)
    let last-x = cols.last().at(1)
    let bx1 = calc.max(last-x + 26, 310)
    if cols.len() == 1 {
      // 单列时适度收窄灰条以匹配宽度
      bx1 = 338
    }
    at(bx0, ry + 4, rect(width: (bx1 - bx0) * 1pt, height: 14pt, fill: luma(82%), stroke: none))
    for (name, cx) in cols {
      label(cx, ry + 11, text(size: 7.8pt, weight: "bold", name))
    }
    at(186, ry + list-y-off - 5, text(size: 7.6pt, weight: "bold")[List($x$):])
    for (i, lbody) in lists.enumerate() {
      let cx = cols.at(i).at(1)
      label(cx, ry + list-y-off, text(size: 7.4pt, lbody))
    }
    at(198, ry + q-y-off - 5, text(size: 7.6pt, weight: "bold")[$Q$:])
    for (i, ql) in q-lines.enumerate() {
      let qx = if i == 0 { 224 } else { 230 }
      at(qx, ry + q-y-off - 5 + i * 11, text(size: 7.3pt, ql))
    }
  }

  // ===== 行 0：初始状态 =====
  let r0 = 8
  label(16, r0 + 12, text(size: 7.6pt, weight: "bold")[初始状态])
  label(16, r0 + 36, text(size: 7.8pt)[0.])

  let p0 = (100, r0 + 11)
  let p1 = (74, r0 + 35)
  let p5 = (126, r0 + 35)
  let p2 = (46, r0 + 62)
  let p3 = (74, r0 + 62)
  let p4 = (102, r0 + 62)
  let p6 = (132, r0 + 62)

  pn(p0.at(0), p0.at(1), [$P_0$])
  pn(p1.at(0), p1.at(1), [$P_1$])
  pn(p5.at(0), p5.at(1), [$P_5$])
  pn(p2.at(0), p2.at(1), [$P_2$])
  pn(p3.at(0), p3.at(1), [$P_3$])
  pn(p4.at(0), p4.at(1), [$P_4$])
  pn(p6.at(0), p6.at(1), [$P_6$])

  edge(p0, p1)
  wt(78, r0 + 19, [10])
  edge(p0, p5)
  wt(121, r0 + 19, [2])
  edge(p1, p2)
  wt(52, r0 + 46, [20])
  edge(p1, p3)
  wt(67, r0 + 49, [10])
  edge(p1, p4)
  wt(85, r0 + 57, [10])
  edge(p5, p4)
  wt(108, r0 + 45, [52])
  edge(p5, p6)
  wt(141, r0 + 50, [104])

  // P_5 的灰色自环
  let to-pt(p) = p.map(v => v * 1pt)
  let gcol = luma(55%)
  at(0, 0, curve(
    stroke: 0.6pt + gcol,
    curve.move(to-pt((135, r0 + 31))),
    curve.cubic(to-pt((152, r0 + 20)), to-pt((152, r0 + 50)), to-pt((135, r0 + 39))),
  ))
  head((135, r0 + 39), direction((152, r0 + 50), (135, r0 + 39)), pen: 0.6pt + gcol, size: 3.2)
  wt(156, r0 + 35, [50], col: gcol)

  draw-state(
    r0,
    (([$P_0$], 238), ([$P_1$], 270), ([$P_2$], 302), ([$P_3$], 334), ([$P_4$], 366), ([$P_5$], 398), ([$P_6$], 430)),
    ([${ P_0 }$], [${ P_1 }$], [${ P_2 }$], [${ P_3 }$], [${ P_4 }$], [${ P_5 }$], [${ P_6 }$]),
    (
      [${ (P_5, P_6)_(104), (P_5, P_4)_(52), (P_1, P_2)_(20), (P_1, P_4)_(10), (P_1, P_3)_(10),$],
      [$ (P_0, P_1)_(10), (P_0, P_5)_2 }$],
    ),
  )

  segment((10, r0 + 75), (456, r0 + 75), pen: 0.5pt)

  // ===== 行 1 =====
  let r1 = r0 + 80
  label(16, r1 + 36, text(size: 7.8pt)[1.])

  let p0 = (100, r1 + 11)
  let p1 = (74, r1 + 35)
  let p5 = (126, r1 + 35)
  let p2 = (46, r1 + 62)
  let p3 = (74, r1 + 62)
  let p4 = (102, r1 + 62)

  pn(p0.at(0), p0.at(1), [$P_0$])
  pn(p1.at(0), p1.at(1), [$P_1$])
  pn(p5.at(0), p5.at(1), [$P_5$])
  pn(p2.at(0), p2.at(1), [$P_2$])
  pn(p3.at(0), p3.at(1), [$P_3$])
  pn(p4.at(0), p4.at(1), [$P_4$])

  edge(p0, p1)
  wt(78, r1 + 19, [10])
  edge(p0, p5)
  wt(121, r1 + 19, [2])
  edge(p1, p2)
  wt(52, r1 + 46, [20])
  edge(p1, p3)
  wt(67, r1 + 49, [10])
  edge(p1, p4)
  wt(85, r1 + 57, [10])
  edge(p5, p4)
  wt(108, r1 + 45, [52])

  draw-state(
    r1,
    (([$P_0$], 238), ([$P_1$], 270), ([$P_2$], 302), ([$P_3$], 334), ([$P_4$], 366), ([$P_5$], 408)),
    ([${ P_0 }$], [${ P_1 }$], [${ P_2 }$], [${ P_3 }$], [${ P_4 }$], [${ P_5, P_6 }$]),
    (
      [${ (P_5, P_4)_(52), (P_1, P_2)_(20), (P_1, P_4)_(10), (P_1, P_3)_(10), (P_0, P_1)_(10),$],
      [$ (P_0, P_5)_2 }$],
    ),
  )

  segment((10, r1 + 75), (456, r1 + 75), pen: 0.5pt)

  // ===== 行 2 =====
  let r2 = r1 + 80
  label(16, r2 + 36, text(size: 7.8pt)[2.])

  let p0 = (100, r2 + 11)
  let p1 = (74, r2 + 35)
  let p5 = (126, r2 + 35)
  let p2 = (46, r2 + 62)
  let p3 = (74, r2 + 62)

  pn(p0.at(0), p0.at(1), [$P_0$])
  pn(p1.at(0), p1.at(1), [$P_1$])
  pn(p5.at(0), p5.at(1), [$P_5$])
  pn(p2.at(0), p2.at(1), [$P_2$])
  pn(p3.at(0), p3.at(1), [$P_3$])

  edge(p0, p1)
  wt(78, r2 + 19, [10])
  edge(p0, p5)
  wt(121, r2 + 19, [2])
  edge(p1, p5)
  wt(100, r2 + 43, [10])
  edge(p1, p2)
  wt(52, r2 + 46, [20])
  edge(p1, p3)
  wt(67, r2 + 49, [10])

  draw-state(
    r2,
    (([$P_0$], 238), ([$P_1$], 270), ([$P_2$], 302), ([$P_3$], 334), ([$P_5$], 386)),
    ([${ P_0 }$], [${ P_1 }$], [${ P_2 }$], [${ P_3 }$], [${ P_5, P_6, P_4 }$]),
    (
      [${ (P_1, P_2)_(20), (P_1, P_5)_(10), (P_1, P_3)_(10), (P_0, P_1)_(10),$],
      [$ (P_0, P_5)_2 }$],
    ),
  )

  segment((10, r2 + 75), (456, r2 + 75), pen: 0.5pt)

  // ===== 行 3 =====
  let r3 = r2 + 80
  label(16, r3 + 34, text(size: 7.8pt)[3.])

  let p0 = (100, r3 + 11)
  let p1 = (74, r3 + 35)
  let p5 = (126, r3 + 35)
  let p3 = (74, r3 + 61)

  pn(p0.at(0), p0.at(1), [$P_0$])
  pn(p1.at(0), p1.at(1), [$P_1$])
  pn(p5.at(0), p5.at(1), [$P_5$])
  pn(p3.at(0), p3.at(1), [$P_3$])

  edge(p0, p1)
  wt(78, r3 + 19, [10])
  edge(p0, p5)
  wt(121, r3 + 19, [2])
  edge(p1, p5)
  wt(100, r3 + 43, [10])
  edge(p1, p3)
  wt(66, r3 + 49, [10])

  draw-state(
    r3,
    (([$P_0$], 238), ([$P_1$], 278), ([$P_3$], 318), ([$P_5$], 370)),
    ([${ P_0 }$], [${ P_1, P_2 }$], [${ P_3 }$], [${ P_5, P_6, P_4 }$]),
    (
      [${ (P_1, P_5)_(10), (P_1, P_3)_(10), (P_0, P_1)_(10), (P_0, P_5)_2 }$],
    ),
  )

  segment((10, r3 + 72), (456, r3 + 72), pen: 0.5pt)

  // ===== 行 4 =====
  let r4 = r3 + 77
  label(16, r4 + 33, text(size: 7.8pt)[4.])

  let p0 = (100, r4 + 11)
  let p1 = (74, r4 + 34)
  let p3 = (74, r4 + 59)

  pn(p0.at(0), p0.at(1), [$P_0$])
  pn(p1.at(0), p1.at(1), [$P_1$])
  pn(p3.at(0), p3.at(1), [$P_3$])

  edge(p0, p1)
  wt(78, r4 + 19, [12])
  edge(p1, p3)
  wt(66, r4 + 47, [10])

  draw-state(
    r4,
    (([$P_0$], 238), ([$P_1$], 300), ([$P_3$], 362)),
    ([${ P_0 }$], [${ P_1, P_2, P_5, P_6, P_4 }$], [${ P_3 }$]),
    (
      [${ (P_0, P_1)_(12), (P_1, P_3)_(10) }$],
    ),
  )

  segment((10, r4 + 70), (456, r4 + 70), pen: 0.5pt)

  // ===== 行 5 =====
  let r5 = r4 + 75
  label(16, r5 + 28, text(size: 7.8pt)[5.])

  let p0 = (100, r5 + 14)
  let p3 = (74, r5 + 38)

  pn(p0.at(0), p0.at(1), [$P_0$])
  pn(p3.at(0), p3.at(1), [$P_3$])
  edge(p0, p3)
  wt(78, r5 + 22, [10])

  draw-state(
    r5,
    (([$P_0$], 272), ([$P_3$], 344)),
    ([${ P_0, P_1, P_2, P_5, P_6, P_4 }$], [${ P_3 }$]),
    (
      [${ (P_0, P_3)_(10) }$],
    ),
  )

  segment((10, r5 + 62), (456, r5 + 62), pen: 0.5pt)

  // ===== 行 6 =====
  let r6 = r5 + 67
  label(16, r6 + 24, text(size: 7.8pt)[6.])

  pn(100, r6 + 26, [$P_0$])

  draw-state(
    r6,
    (([$P_0$], 278),),
    ([${ P_0, P_1, P_2, P_5, P_6, P_4, P_3 }$],),
    (
      [$emptyset$],
    ),
  )
})

// ---------------------------------------------------------------------------
// 图 8.24：习题 8.5 的控制流图（PDF p. 472 / 原书 p. 446）
// ---------------------------------------------------------------------------
#let ch08-p4-fig-8-24 = diagram(276, 340, width: 58%, {
  let cfg-node(cx, y, w, h, name, lines) = {
    let x = cx - w / 2
    at(x - 16, y + 3, text(size: 8.2pt)[#name:])
    at(x, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.65pt + black,
      radius: 4pt,
      inset: (x: 6pt, y: 4pt),
      align(left + horizon, {
        set par(leading: 0.45em, spacing: 0.28em)
        for ln in lines {
          block(above: 0pt, below: 2pt, _ch08-p4-tm(ln))
        }
      }),
    ))
  }

  let bw = 68
  // B_0..B_7 各基本块
  cfg-node(104, 14, bw, 46, [$B_0$], ("c = a + b", "b = b × c", "m = d - d", "f = 0"))
  cfg-node(104, 80, bw, 28, [$B_1$], ("a = a - e", "b = b + a"))
  cfg-node(152, 120, bw, 28, [$B_3$], ("b = b × c", "f = 1"))
  cfg-node(104, 162, bw, 28, [$B_4$], ("e = a + b", "d = d - e"))
  cfg-node(200, 162, bw, 28, [$B_6$], ("g = 30", "e = b - a"))
  cfg-node(200, 202, bw, 28, [$B_7$], ("b = f + g", "d = d - e"))
  cfg-node(152, 242, bw, 28, [$B_5$], ("c = b × c", "g = f + 3"))
  cfg-node(104, 284, bw, 38, [$B_2$], ("b = b × c", "a = b - a", "g = f + 1"))

  // 入口与出口边
  arrow((96, 2), (96, 14), pen: 0.65pt, size: 3.6)
  arrow((96, 60), (96, 80), pen: 0.65pt, size: 3.6)
  arrow((104, 322), (104, 336), pen: 0.65pt, size: 3.6)

  // 前向控制流边
  arrow((120, 108), (138, 120), pen: 0.65pt, size: 3.6)
  arrow((136, 148), (118, 162), pen: 0.65pt, size: 3.6)
  arrow((168, 148), (186, 162), pen: 0.65pt, size: 3.6)
  arrow((200, 190), (200, 202), pen: 0.65pt, size: 3.6)
  arrow((110, 190), (138, 242), pen: 0.65pt, size: 3.6)
  arrow((186, 230), (168, 242), pen: 0.65pt, size: 3.6)
  arrow((138, 270), (120, 284), pen: 0.65pt, size: 3.6)

  // B_6 -> B_5 绕过 B_7 左侧的边
  _ch08-p4-rounded-poly((
    (180, 190),
    (180, 196),
    (145, 196),
    (145, 242),
  ), r: 5, pen: 0.65pt, head-size: 3.6)

  // B_1 -> B_2 左侧绕行边
  _ch08-p4-rounded-poly((
    (70, 94),
    (36, 94),
    (36, 275),
    (88, 275),
    (88, 284),
  ), r: 7, pen: 0.65pt, head-size: 3.6)

  // B_5 -> B_1 右侧循环回边
  _ch08-p4-rounded-poly((
    (168, 270),
    (168, 279),
    (254, 279),
    (254, 69),
    (114, 69),
    (114, 80),
  ), r: 7, pen: 0.65pt, head-size: 3.6)
})
