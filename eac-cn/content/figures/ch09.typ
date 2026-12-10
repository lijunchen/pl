#import "drawing.typ": *

// 第 9 章第 1 部分（9.1–9.2 节，PDF pp. 475–494 / 原书 pp. 449–468）矢量插图。

#let _ch09-p1-mono(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch09-p1-zh(s) = text(font: "SimHei", size: 8.2pt, s)
#let _ch09-p1-lbl(s) = text(size: 8.2pt, s)

// 圆角代码基本块（cx, cy 为矩形中心；label 置于矩形左侧顶端对齐）。
#let _ch09-p1-code-block(cx, cy, w, h, blk-label, lines) = {
  let x0 = cx - w / 2
  let y0 = cy - h / 2
  at(x0, y0, rect(
    width: w * 1pt,
    height: h * 1pt,
    radius: 4pt,
    fill: white,
    stroke: 0.65pt + black,
    inset: (x: 5pt, y: 3pt),
    align(left + horizon, {
      set par(leading: 0.35em, spacing: 0.3em)
      for (i, ln) in lines.enumerate() {
        if i > 0 { linebreak() }
        _ch09-p1-mono(ln)
      }
    }),
  ))
  label(x0 - 11, y0 + 8.5, _ch09-p1-lbl([#blk-label:]))
}

// ---------------------------------------------------------------------------
// 9.2.1 节边注图：示例控制流图（原书 p. 452 与 p. 455 复用）
// ---------------------------------------------------------------------------
#let ch09-p1-mfig-cfg = diagram(134, 198, width: 38%, {
  let b0 = (44, 10)
  let b1 = (44, 39)
  let b2 = (16, 68)
  let b5 = (72, 68)
  let b6 = (48, 97)
  let b8 = (96, 97)
  let b7 = (72, 126)
  let b3 = (44, 160)
  let b4 = (44, 188)

  for (p, name) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b2, [$B_2$]),
    (b5, [$B_5$]),
    (b6, [$B_6$]),
    (b8, [$B_8$]),
    (b7, [$B_7$]),
    (b3, [$B_3$]),
    (b4, [$B_4$]),
  ) {
    label(p.at(0), p.at(1), _ch09-p1-lbl(name))
  }

  // B_0 -> B_1（略偏左，与右侧回边箭头并行进入 B_1）
  arrow((42, 18), (42, 31), pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b1, b5, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b2, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b6, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b8, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b6, b7, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b8, b7, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b7, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow((44, 168), (44, 180), pen: 0.6pt, size: 3.3)

  // 回边 B_3 -> B_1
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move((48.5pt, 168pt)),
    curve.line((48.5pt, 170pt)),
    curve.quad((48.5pt, 175pt), (53.5pt, 175pt)),
    curve.line((114pt, 175pt)),
    curve.quad((121pt, 175pt), (121pt, 168pt)),
    curve.line((121pt, 29pt)),
    curve.quad((121pt, 22pt), (114pt, 22pt)),
    curve.line((53.5pt, 22pt)),
    curve.quad((48.5pt, 22pt), (48.5pt, 27pt)),
    curve.line((48.5pt, 31pt)),
  ))
  head((48.5, 31), (0, 1), pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 9.2.1 节边注图：后序与逆后序编号示意（原书 p. 455）
// ---------------------------------------------------------------------------
#let ch09-p1-mfig-postorder = diagram(136, 152, width: 40%, {
  // 上图：后序
  let p3 = (68, 10)
  let p1 = (42, 30)
  let p2 = (94, 30)
  let p0 = (68, 50)
  for (pt, txt) in ((p3, [3]), (p1, [1]), (p2, [2]), (p0, [0])) {
    label(pt.at(0), pt.at(1), _ch09-p1-lbl(txt))
  }
  arrow(p3, p1, gap: 7.5, pen: 0.6pt, size: 3.1)
  arrow(p3, p2, gap: 7.5, pen: 0.6pt, size: 3.1)
  arrow(p1, p0, gap: 7.5, pen: 0.6pt, size: 3.1)
  arrow(p2, p0, gap: 7.5, pen: 0.6pt, size: 3.1)
  label(68, 66, _ch09-p1-zh("后序"))

  // 下图：逆后序
  let r0 = (68, 88)
  let r2 = (42, 108)
  let r1 = (94, 108)
  let r3 = (68, 128)
  for (pt, txt) in ((r0, [0]), (r2, [2]), (r1, [1]), (r3, [3])) {
    label(pt.at(0), pt.at(1), _ch09-p1-lbl(txt))
  }
  arrow(r0, r2, gap: 7.5, pen: 0.6pt, size: 3.1)
  arrow(r0, r1, gap: 7.5, pen: 0.6pt, size: 3.1)
  arrow(r2, r3, gap: 7.5, pen: 0.6pt, size: 3.1)
  arrow(r1, r3, gap: 7.5, pen: 0.6pt, size: 3.1)
  label(68, 144, _ch09-p1-zh("逆后序"))
})

// ---------------------------------------------------------------------------
// 9.2.1 节与复习题 1 边注图：含双入口循环的控制流图（原书 p. 455 与 p. 468）
// ---------------------------------------------------------------------------
#let ch09-p1-mfig-double-loop = diagram(152, 108, width: 46%, {
  let b0 = (76, 12)
  let b1 = (26, 52)
  let b5 = (101, 52)
  let b2 = (26, 94)
  let b3 = (76, 94)
  let b4 = (126, 94)

  for (pt, name) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b5, [$B_5$]),
    (b2, [$B_2$]),
    (b3, [$B_3$]),
    (b4, [$B_4$]),
  ) {
    label(pt.at(0), pt.at(1), _ch09-p1-lbl(name))
  }

  arrow(b0, b1, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b0, b5, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b5, b3, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b5, b4, gap: 9, pen: 0.6pt, size: 3.3)

  // B_2 <-> B_3（上箭头向左，下箭头向右）
  arrow((66, 91.5), (36, 91.5), pen: 0.6pt, size: 3.2)
  arrow((36, 96.5), (66, 96.5), pen: 0.6pt, size: 3.2)

  // B_3 <-> B_4（上箭头向左，下箭头向右）
  arrow((116, 91.5), (86, 91.5), pen: 0.6pt, size: 3.2)
  arrow((86, 96.5), (116, 96.5), pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 图 9.4(a)：活跃性分析示例的代码 CFG（原书 p. 458）
// ---------------------------------------------------------------------------
#let ch09-p1-fig-9-4-a = diagram(256, 294, width: 96%, {
  _ch09-p1-code-block(104, 14, 46, 17, [$B_0$], ("i ← 1",))
  _ch09-p1-code-block(104, 54, 52, 26, [$B_1$], ("a ← ...", "c ← ..."))
  _ch09-p1-code-block(48, 110, 52, 36, [$B_2$], ("b ← ...", "c ← ...", "d ← ..."))
  _ch09-p1-code-block(156, 104, 52, 26, [$B_5$], ("a ← ...", "d ← ..."))
  _ch09-p1-code-block(116, 146, 52, 17, [$B_6$], ("d ← ...",))
  _ch09-p1-code-block(198, 146, 52, 17, [$B_8$], ("c ← ...",))
  _ch09-p1-code-block(156, 182, 52, 17, [$B_7$], ("b ← ...",))
  _ch09-p1-code-block(104, 230, 62, 36, [$B_3$], ("y ← a + b", "z ← c + d", "i ← i + 1"))
  _ch09-p1-code-block(104, 280, 52, 17, [$B_4$], ("return",))

  // B_0 -> B_1（偏左进入 B_1 顶部）
  arrow((100, 22.5), (100, 41), pen: 0.6pt, size: 3.3)
  // B_1 -> B_2, B_1 -> B_5
  arrow((88, 67), (54, 92), pen: 0.6pt, size: 3.3)
  arrow((120, 67), (148, 91), pen: 0.6pt, size: 3.3)
  // B_5 -> B_6, B_5 -> B_8
  arrow((142, 117), (122, 137.5), pen: 0.6pt, size: 3.3)
  arrow((170, 117), (190, 137.5), pen: 0.6pt, size: 3.3)
  // B_6 -> B_7, B_8 -> B_7
  arrow((122, 154.5), (144, 173.5), pen: 0.6pt, size: 3.3)
  arrow((190, 154.5), (168, 173.5), pen: 0.6pt, size: 3.3)
  // B_2 -> B_3（先竖直向下，再斜向右下进入 B_3 左上方）
  poly-arrow(((48, 128), (48, 182), (82, 212)), pen: 0.6pt)
  // B_7 -> B_3
  arrow((148, 190.5), (124, 212), pen: 0.6pt, size: 3.3)
  // B_3 -> B_4
  arrow((104, 248), (104, 271.5), pen: 0.6pt, size: 3.3)

  // 回边 B_3 -> B_1，带标签 (i ≤ 100)
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move((118pt, 248pt)),
    curve.line((118pt, 255pt)),
    curve.quad((118pt, 262pt), (125pt, 262pt)),
    curve.line((233pt, 262pt)),
    curve.quad((241pt, 262pt), (241pt, 254pt)),
    curve.line((241pt, 39pt)),
    curve.quad((241pt, 31pt), (233pt, 31pt)),
    curve.line((117pt, 31pt)),
    curve.quad((110pt, 31pt), (110pt, 36pt)),
    curve.line((110pt, 41pt)),
  ))
  head((110, 41), (0, 1), pen: 0.6pt, size: 3.3)
  label(178, 253, _ch09-p1-mono("(i ≤ 100)"))
})

// ---------------------------------------------------------------------------
// 图 9.7(b)：If-Then 结构对应的控制流图（原书 p. 461）
// ---------------------------------------------------------------------------
#let ch09-p1-fig-9-7-b = diagram(190, 114, width: 92%, {
  _ch09-p1-code-block(78, 22, 82, 28, [$B_0$], ("x ← f(17)", "branch (y < x)"))
  _ch09-p1-code-block(148, 63, 62, 18, [$B_1$], ("z ← x + 3",))
  _ch09-p1-code-block(72, 98, 46, 18, [$B_2$], ("x ← 0",))

  // false 分支：B_0 -> B_2
  arrow((62, 36), (62, 89), pen: 0.6pt, size: 3.3)
  label(76, 48, _ch09-p1-mono("false"))

  // true 分支：B_0 右侧 -> B_1 顶部
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move((119pt, 28pt)),
    curve.line((143pt, 28pt)),
    curve.quad((148pt, 28pt), (148pt, 33pt)),
    curve.line((148pt, 54pt)),
  ))
  head((148, 54), (0, 1), pen: 0.6pt, size: 3.3)
  label(135, 20, _ch09-p1-mono("true"))

  // B_1 -> B_2
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move((148pt, 72pt)),
    curve.line((148pt, 93pt)),
    curve.quad((148pt, 98pt), (143pt, 98pt)),
    curve.line((95pt, 98pt)),
  ))
  head((95, 98), (-1, 0), pen: 0.6pt, size: 3.3)
})

// 第 9 章第 2 部分（9.3–9.3.3 节，PDF pp. 495–505 / 原书 pp. 469–479）矢量插图。

#let _ch09-p2-gray-curve(points, pen: 0.6pt, size: 3.2) = {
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
// 9.3 节边注图 1：原始代码（PDF p. 495 / 原书 p. 469）
// ---------------------------------------------------------------------------
#let ch09-p2-mfig-p469-orig = diagram(160, 54, width: 76%, {
  label(40, 12, text(size: 8.5pt)[$a std.sym.arrow.l dots.h$])
  label(120, 12, text(size: 8.5pt)[$a std.sym.arrow.l dots.h$])
  arrow((44, 19), (74, 34), pen: 0.6pt, size: 3.4)
  arrow((116, 19), (86, 34), pen: 0.6pt, size: 3.4)
  label(80, 44, text(size: 8.5pt)[$std.sym.arrow.l a times b$])
})

// ---------------------------------------------------------------------------
// 9.3 节边注图 2：SSA 形式的代码（PDF p. 495 / 原书 p. 469）
// ---------------------------------------------------------------------------
#let ch09-p2-mfig-p469-ssa = diagram(160, 68, width: 76%, {
  label(40, 12, text(size: 8.5pt)[$a_0 std.sym.arrow.l dots.h$])
  label(120, 12, text(size: 8.5pt)[$a_1 std.sym.arrow.l dots.h$])
  arrow((44, 19), (74, 34), pen: 0.6pt, size: 3.4)
  arrow((116, 19), (86, 34), pen: 0.6pt, size: 3.4)
  label(80, 44, text(size: 8.5pt)[$a_2 std.sym.arrow.l phi.alt(a_0, a_1)$])
  label(80, 58, text(size: 8.5pt)[$std.sym.arrow.l a_2 times b_0$])
})

// ---------------------------------------------------------------------------
// 图 9.8：SSA：将控制流编码为数据流（PDF p. 496 / 原书 p. 470）
// ---------------------------------------------------------------------------
#let ch09-p2-fig-9-8 = diagram(464, 258, width: 98%, {
  let code(x, y, body) = label(x, y, text(size: 8.0pt, body))
  let cap(x, y, body) = label(x, y, text(font: "SimHei", size: 8.2pt, body))

  // ===== (a) 原始代码片段 =====
  // 灰色到达定值弧线（先绘制置于底层）
  _ch09-p2-gray-curve(((91, 18), (14, 22), (10, 212), (126, 226)))
  _ch09-p2-gray-curve(((40, 62), (24, 102), (26, 208), (128, 226)))
  _ch09-p2-gray-curve(((111, 144), (106, 172), (120, 204), (132, 226)))
  _ch09-p2-gray-curve(((111, 75), (208, 86), (216, 204), (136, 226)))
  _ch09-p2-gray-curve(((115, 144), (130, 158), (144, 162), (153, 170)))
  _ch09-p2-gray-curve(((107, 75), (186, 92), (190, 152), (158, 170)))
  _ch09-p2-gray-curve(((97, 13), (205, 0), (240, 148), (162, 170)))

  // 控制流骨架
  code(114, 18, [$x std.sym.arrow.l 17 - 4$])
  segment((114, 25), (114, 33), pen: 0.65pt)
  // 左外分支
  segment((114, 33), (64, 48), pen: 0.65pt)
  code(58, 55, [$x std.sym.arrow.l a + b$])
  segment((58, 62), (38, 80), pen: 0.65pt)
  segment((38, 80), (38, 176), pen: 0.65pt)
  segment((38, 176), (114, 201), pen: 0.65pt)
  // 右侧内部菱形 1
  segment((114, 33), (154, 46), pen: 0.65pt)
  segment((154, 46), (124, 61), pen: 0.65pt)
  code(124, 69, [$x std.sym.arrow.l y - z$])
  segment((124, 77), (154, 91), pen: 0.65pt)
  segment((154, 46), (184, 69), pen: 0.65pt)
  segment((184, 69), (154, 91), pen: 0.65pt)
  // 中间连线
  segment((154, 91), (154, 116), pen: 0.65pt)
  // 内部菱形 2
  segment((154, 116), (124, 129), pen: 0.65pt)
  code(124, 137, [$x std.sym.arrow.l 13$])
  segment((124, 145), (154, 158), pen: 0.65pt)
  segment((154, 116), (184, 137), pen: 0.65pt)
  segment((184, 137), (154, 158), pen: 0.65pt)
  // 下方右支与汇合
  segment((154, 158), (154, 168), pen: 0.65pt)
  code(154, 176, [$z std.sym.arrow.l x times q$])
  segment((154, 183), (154, 191), pen: 0.65pt)
  segment((154, 191), (114, 201), pen: 0.65pt)
  // 底部块
  segment((114, 201), (114, 224), pen: 0.65pt)
  code(114, 232, [$s std.sym.arrow.l w - x$])
  cap(114, 251, [(a) 原始代码片段])

  // ===== (b) 将 x 与 z 转换为 SSA 形式 =====
  code(342, 18, [$x_0 std.sym.arrow.l 17 - 4$])
  segment((342, 25), (342, 33), pen: 0.65pt)
  // 左外分支
  segment((342, 33), (290, 47), pen: 0.65pt)
  code(282, 54, [$x_1 std.sym.arrow.l a_0 + b_0$])
  segment((280, 62), (260, 80), pen: 0.65pt)
  segment((260, 80), (260, 176), pen: 0.65pt)
  segment((260, 176), (342, 201), pen: 0.65pt)
  // 右侧内部菱形 1
  segment((342, 33), (382, 46), pen: 0.65pt)
  segment((382, 46), (352, 61), pen: 0.65pt)
  code(352, 69, [$x_2 std.sym.arrow.l y_0 - z_0$])
  segment((352, 77), (382, 91), pen: 0.65pt)
  segment((382, 46), (412, 69), pen: 0.65pt)
  segment((412, 69), (382, 91), pen: 0.65pt)
  // x_3 汇合点
  segment((382, 91), (382, 96), pen: 0.65pt)
  code(382, 103, [$x_3 std.sym.arrow.l phi.alt(x_2, x_0)$])
  segment((382, 110), (382, 116), pen: 0.65pt)
  // 内部菱形 2
  segment((382, 116), (352, 129), pen: 0.65pt)
  code(352, 137, [$x_4 std.sym.arrow.l 13$])
  segment((352, 145), (382, 158), pen: 0.65pt)
  segment((382, 116), (412, 137), pen: 0.65pt)
  segment((412, 137), (382, 158), pen: 0.65pt)
  // x_5 与 z_1 块
  segment((382, 158), (382, 162), pen: 0.65pt)
  code(382, 169, [$x_5 std.sym.arrow.l phi.alt(x_4, x_3)$])
  code(382, 180, [$z_1 std.sym.arrow.l x_5 times q_0$])
  segment((382, 187), (382, 191), pen: 0.65pt)
  segment((382, 191), (342, 201), pen: 0.65pt)
  // 底部块
  segment((342, 201), (342, 205), pen: 0.65pt)
  code(342, 212, [$x_6 std.sym.arrow.l phi.alt(x_1, x_5)$])
  code(342, 223, [$z_2 std.sym.arrow.l phi.alt(z_0, z_1)$])
  code(342, 234, [$s_0 std.sym.arrow.l w_0 - x_6$])
  cap(342, 251, [(b) 将 $x$ 与 $z$ 转换为 SSA 形式])
})

// ---------------------------------------------------------------------------
// 9.3.2 节边注图：示例 CFG（PDF p. 499 / p. 501）
// ---------------------------------------------------------------------------
#let ch09-p2-mfig-example-cfg = diagram(128, 186, width: 58%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.5pt)[$B_#idx$])

  let p0 = (44, 10)
  let p1 = (44, 36)
  let p2 = (18, 66)
  let p5 = (70, 66)
  let p6 = (48, 94)
  let p8 = (92, 94)
  let p7 = (70, 122)
  let p3 = (44, 150)
  let p4 = (44, 176)

  bnode(p0.at(0), p0.at(1), "0")
  bnode(p1.at(0), p1.at(1), "1")
  bnode(p2.at(0), p2.at(1), "2")
  bnode(p5.at(0), p5.at(1), "5")
  bnode(p6.at(0), p6.at(1), "6")
  bnode(p8.at(0), p8.at(1), "8")
  bnode(p7.at(0), p7.at(1), "7")
  bnode(p3.at(0), p3.at(1), "3")
  bnode(p4.at(0), p4.at(1), "4")

  // B_0 -> B_1（略偏左，为回边留出位置）
  arrow((41.5, 17), (41.5, 29), pen: 0.6pt, size: 3.4)

  // 前向控制流边
  arrow(p1, p2, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p1, p5, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p2, p3, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p5, p6, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p5, p8, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p6, p7, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p8, p7, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p7, p3, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p3, p4, gap: 8, pen: 0.6pt, size: 3.4)

  // B_3 -> B_1 圆角回边
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((44, 158))),
    curve.quad(to-pt((44, 165)), to-pt((53, 165))),
    curve.line(to-pt((103, 165))),
    curve.quad(to-pt((112, 165)), to-pt((112, 155))),
    curve.line(to-pt((112, 27))),
    curve.quad(to-pt((112, 19)), to-pt((103, 19))),
    curve.line(to-pt((54, 19))),
    curve.quad(to-pt((46.5, 19)), to-pt((46.5, 26))),
    curve.line(to-pt((46.5, 29))),
  ))
  head((46.5, 29), (0, 1), pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 9.3.2 节边注图：示例 CFG 的支配树（PDF p. 500 / p. 501）
// ---------------------------------------------------------------------------
#let ch09-p2-mfig-dom-tree = diagram(128, 174, width: 58%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.5pt)[$B_#idx$])

  let p0 = (48, 10)
  let p1 = (48, 36)
  let p2 = (18, 64)
  let p5 = (78, 64)
  let p6 = (52, 94)
  let p7 = (78, 94)
  let p8 = (104, 94)
  let p3 = (48, 136)
  let p4 = (48, 162)

  bnode(p0.at(0), p0.at(1), "0")
  bnode(p1.at(0), p1.at(1), "1")
  bnode(p2.at(0), p2.at(1), "2")
  bnode(p5.at(0), p5.at(1), "5")
  bnode(p6.at(0), p6.at(1), "6")
  bnode(p7.at(0), p7.at(1), "7")
  bnode(p8.at(0), p8.at(1), "8")
  bnode(p3.at(0), p3.at(1), "3")
  bnode(p4.at(0), p4.at(1), "4")

  arrow(p0, p1, gap: 8, pen: 0.6pt, size: 3.4)
  arrow(p1, p2, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p1, p5, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p5, p6, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p5, p7, gap: 8, pen: 0.6pt, size: 3.4)
  arrow(p5, p8, gap: 9, pen: 0.6pt, size: 3.4)
  curved-arrow(p1, p3, bend: -28, gap: 8.5, pen: 0.6pt)
  arrow(p3, p4, gap: 8, pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 公共带边框基本块 CFG 辅助函数（用于图 9.12(a) 与图 9.13）
// ---------------------------------------------------------------------------
#let _ch09-p2-draw-box-cfg(blocks, edges, back-edge, loop-cond-pos) = {
  let pos-map = (:)
  for blk in blocks {
    let (id, x, y, w, h, lines) = blk
    pos-map.insert(id, (x, y, w, h))
    label(x - 11, y + 8.5, text(size: 8.2pt)[$B_#id:$])
    at(x, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.65pt + black,
      radius: 4pt,
      align(center + horizon, stack(
        dir: ttb,
        spacing: 3pt,
        ..lines.map(l => text(size: 7.8pt, l)),
      )),
    ))
  }

  for e in edges {
    let (src, dst, sx, dx) = e
    let (sx0, sy0, sw, sh) = pos-map.at(src)
    let (dx0, dy0, dw, dh) = pos-map.at(dst)
    let p-start = (sx0 + sx, sy0 + sh)
    let p-end = (dx0 + dx, dy0)
    arrow(p-start, p-end, pen: 0.6pt, size: 3.4)
  }

  // 回边：(src-x, src-y) -> 向右 -> 向上 -> 向左 -> 进入 B_1 顶部 (dst-x, dst-y)
  let (bx0, by0, bw, bh) = pos-map.at("3")
  let (tx0, ty0, tw, th) = pos-map.at("1")
  let sx = bx0 + back-edge.at(0)
  let sy = by0 + bh
  let tx = tx0 + back-edge.at(1)
  let ty = ty0
  let rx = back-edge.at(2)
  let bot-y = sy + 9
  let top-y = ty - 9
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((sx, sy))),
    curve.quad(to-pt((sx, bot-y)), to-pt((sx + 9, bot-y))),
    curve.line(to-pt((rx - 9, bot-y))),
    curve.quad(to-pt((rx, bot-y)), to-pt((rx, bot-y - 9))),
    curve.line(to-pt((rx, top-y + 9))),
    curve.quad(to-pt((rx, top-y)), to-pt((rx - 9, top-y))),
    curve.line(to-pt((tx + 9, top-y))),
    curve.quad(to-pt((tx, top-y)), to-pt((tx, ty))),
  ))
  head((tx, ty), (0, 1), pen: 0.6pt, size: 3.4)
  label(loop-cond-pos.at(0), loop-cond-pos.at(1), text(size: 7.6pt)[$(i <= 100)$])
}

// ---------------------------------------------------------------------------
// 图 9.12(a)：各基本块的代码（PDF p. 503 / 原书 p. 477）
// ---------------------------------------------------------------------------
#let ch09-p2-fig-9-12-a = diagram(254, 306, width: 96%, {
  let blocks = (
    ("0", 76, 6, 58, 20, ([$i std.sym.arrow.l 1$],)),
    ("1", 76, 44, 58, 32, ([$a std.sym.arrow.l dots.h$], [$c std.sym.arrow.l dots.h$])),
    ("2", 22, 92, 58, 44, ([$b std.sym.arrow.l dots.h$], [$c std.sym.arrow.l dots.h$], [$d std.sym.arrow.l dots.h$])),
    ("5", 122, 92, 58, 32, ([$a std.sym.arrow.l dots.h$], [$d std.sym.arrow.l dots.h$])),
    ("6", 88, 142, 54, 20, ([$d std.sym.arrow.l dots.h$],)),
    ("8", 164, 142, 54, 20, ([$c std.sym.arrow.l dots.h$],)),
    ("7", 126, 178, 58, 20, ([$b std.sym.arrow.l dots.h$],)),
    ("3", 74, 216, 68, 44, ([$y std.sym.arrow.l a + b$], [$z std.sym.arrow.l c + d$], [$i std.sym.arrow.l i + 1$])),
    ("4", 74, 280, 68, 20, ([#raw("return")],)),
  )
  let edges = (
    ("0", "1", 22, 22),
    ("1", "2", 16, 29),
    ("1", "5", 42, 29),
    ("2", "3", 29, 18),
    ("5", "6", 16, 27),
    ("5", "8", 42, 27),
    ("6", "7", 27, 16),
    ("8", "7", 27, 42),
    ("7", "3", 29, 48),
    ("3", "4", 24, 24),
  )
  _ch09-p2-draw-box-cfg(blocks, edges, (46, 36, 234), (178, 277))
})

// ---------------------------------------------------------------------------
// 图 9.13：插入 ϕ 函数后的示例代码（PDF p. 504 / 原书 p. 478）
// ---------------------------------------------------------------------------
#let ch09-p2-fig-9-13 = diagram(258, 434, width: 62%, {
  let blocks = (
    ("0", 76, 6, 64, 20, ([$i std.sym.arrow.l 1$],)),
    ("1", 76, 44, 64, 88, (
      [$a std.sym.arrow.l phi.alt(a, a)$],
      [$b std.sym.arrow.l phi.alt(b, b)$],
      [$c std.sym.arrow.l phi.alt(c, c)$],
      [$d std.sym.arrow.l phi.alt(d, d)$],
      [$i std.sym.arrow.l phi.alt(i, i)$],
      [$a std.sym.arrow.l dots.h$],
      [$c std.sym.arrow.l dots.h$],
    )),
    ("2", 22, 150, 60, 44, ([$b std.sym.arrow.l dots.h$], [$c std.sym.arrow.l dots.h$], [$d std.sym.arrow.l dots.h$])),
    ("5", 122, 150, 60, 32, ([$a std.sym.arrow.l dots.h$], [$d std.sym.arrow.l dots.h$])),
    ("6", 88, 200, 56, 20, ([$d std.sym.arrow.l dots.h$],)),
    ("8", 166, 200, 56, 20, ([$c std.sym.arrow.l dots.h$],)),
    ("7", 126, 236, 64, 44, (
      [$c std.sym.arrow.l phi.alt(c, c)$],
      [$d std.sym.arrow.l phi.alt(d, d)$],
      [$b std.sym.arrow.l dots.h$],
    )),
    ("3", 74, 298, 70, 88, (
      [$a std.sym.arrow.l phi.alt(a, a)$],
      [$b std.sym.arrow.l phi.alt(b, b)$],
      [$c std.sym.arrow.l phi.alt(c, c)$],
      [$d std.sym.arrow.l phi.alt(d, d)$],
      [$y std.sym.arrow.l a + b$],
      [$z std.sym.arrow.l c + d$],
      [$i std.sym.arrow.l i + 1$],
    )),
    ("4", 74, 408, 70, 20, ([#raw("return")],)),
  )
  let edges = (
    ("0", "1", 24, 24),
    ("1", "2", 18, 30),
    ("1", "5", 46, 30),
    ("2", "3", 30, 18),
    ("5", "6", 16, 28),
    ("5", "8", 44, 28),
    ("6", "7", 28, 18),
    ("8", "7", 28, 46),
    ("7", "3", 32, 50),
    ("3", "4", 24, 24),
  )
  _ch09-p2-draw-box-cfg(blocks, edges, (48, 38, 238), (180, 402))
})

// 第 9 章第 3 部分（9.3.4–9.3.6 节，PDF pp. 506–523）矢量插图。

#let _ch09-p3-tm(s) = text(font: "DejaVu Sans Mono", size: 7.8pt, s)
#let _ch09-p3-zh(s) = text(font: "SimHei", size: 8.2pt, s)
#let _ch09-p3-sz(s, size: 7.8pt) = text(size: size, s)

// 圆角折线箭头（经过多个拐点，内拐点用二次贝塞尔平滑圆角，末段带箭头）。
#let _ch09-p3-round-poly(points, r: 5, dashed: false, pen: 0.6pt, size: 3.6) = {
  let n = points.len()
  if n < 2 { return }
  let to-pt(p) = p.map(v => v * 1pt)
  let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
  if n == 2 {
    arrow(points.at(0), points.at(1), dashed: dashed, pen: pen, size: size)
    return
  }
  let elems = (curve.move(to-pt(points.first())),)
  for i in range(1, n - 1) {
    let p-prev = points.at(i - 1)
    let p-cur = points.at(i)
    let p-next = points.at(i + 1)
    let dx1 = p-cur.at(0) - p-prev.at(0)
    let dy1 = p-cur.at(1) - p-prev.at(1)
    let l1 = calc.sqrt(dx1 * dx1 + dy1 * dy1)
    let dx2 = p-next.at(0) - p-cur.at(0)
    let dy2 = p-next.at(1) - p-cur.at(1)
    let l2 = calc.sqrt(dx2 * dx2 + dy2 * dy2)
    let rr = calc.min(r, l1 / 2.2, l2 / 2.2)
    let d1 = direction(p-prev, p-cur)
    let d2 = direction(p-cur, p-next)
    let q1 = offset(p-cur, d1, -rr)
    let q2 = offset(p-cur, d2, rr)
    elems.push(curve.line(to-pt(q1)))
    elems.push(curve.quad(to-pt(p-cur), to-pt(q2)))
  }
  elems.push(curve.line(to-pt(points.last())))
  at(0, 0, curve(stroke: st, ..elems))
  head(points.at(n - 1), direction(points.at(n - 2), points.at(n - 1)), pen: pen, size: size)
}

// 绘制带块标签与代码行的圆角基本块（用于图 9.16 与图 9.17）。
// rows 元素可为 (lhs, rhs) 序对（按 ← 对齐），或单个 content（居中，如 return）。
#let _ch09-p3-cfg-box(x, y, w, h, blk-label, rows, lhs-x: auto, line-h: 11.2, font-size: 7.8pt) = {
  at(x, y, rect(width: w * 1pt, height: h * 1pt, fill: white, stroke: 0.65pt + black, radius: 4.5pt))
  at(x - 28, y + 1.5, box(width: 24pt, align(right, text(size: 8.0pt, blk-label))))
  let pad-y = (h - rows.len() * line-h) / 2
  let arrow-x = if lhs-x == auto { x + w * 0.32 } else { x + lhs-x }
  for (i, row) in rows.enumerate() {
    let cy = y + pad-y + (i + 0.5) * line-h
    if type(row) == array {
      let (lhs, rhs) = row
      at(x + 2, cy - 4.8, box(width: (arrow-x - x - 9) * 1pt, align(right, text(size: font-size, lhs))))
      label(arrow-x, cy, text(size: font-size)[$std.sym.arrow.l$])
      at(arrow-x + 7, cy - 4.8, box(width: (x + w - arrow-x - 8) * 1pt, align(left, text(size: font-size, rhs))))
    } else {
      label(x + w / 2, cy, text(size: font-size, row))
    }
  }
}

// ---------------------------------------------------------------------------
// 9.3.4 节边注图：示例控制流图（PDF p. 507 & p. 509 / 原书 p. 481 & p. 483）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-p507-cfg = diagram(136, 210, width: 88%, {
  let b0 = (50, 12)
  let b1 = (50, 42)
  let b2 = (20, 74)
  let b5 = (80, 74)
  let b6 = (54, 106)
  let b8 = (106, 106)
  let b7 = (80, 138)
  let b3 = (50, 174)
  let b4 = (50, 202)

  for (p, lbl) in (
    (b0, [$B_0$]), (b1, [$B_1$]), (b2, [$B_2$]), (b5, [$B_5$]),
    (b6, [$B_6$]), (b8, [$B_8$]), (b7, [$B_7$]), (b3, [$B_3$]), (b4, [$B_4$]),
  ) {
    label(p.at(0), p.at(1), text(size: 8.2pt, lbl))
  }

  arrow((47, 19), (47, 35), pen: 0.6pt, size: 3.4)
  arrow(b1, b2, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(b1, b5, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(b5, b6, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(b5, b8, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(b6, b7, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(b8, b7, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow(b7, b3, gap: 9.5, pen: 0.6pt, size: 3.4)
  arrow((50, 182), (50, 194), pen: 0.6pt, size: 3.4)

  // 回边 B_3 -> B_1
  _ch09-p3-round-poly(((56, 181), (56, 189), (130, 189), (130, 26), (54, 26), (54, 35)), r: 6, pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 9.3.4 节边注图：示例支配树（PDF p. 507 & p. 509 / 原书 p. 481 & p. 483）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-p507-dom = diagram(128, 206, width: 84%, {
  let b0 = (56, 12)
  let b1 = (56, 42)
  let b2 = (20, 74)
  let b5 = (82, 74)
  let b6 = (56, 106)
  let b7 = (82, 134)
  let b8 = (112, 102)
  let b3 = (56, 166)
  let b4 = (56, 194)

  for (p, lbl) in (
    (b0, [$B_0$]), (b1, [$B_1$]), (b2, [$B_2$]), (b5, [$B_5$]),
    (b6, [$B_6$]), (b7, [$B_7$]), (b8, [$B_8$]), (b3, [$B_3$]), (b4, [$B_4$]),
  ) {
    label(p.at(0), p.at(1), text(size: 8.2pt, lbl))
  }

  arrow(b0, b1, gap: 8.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b2, gap: 8.5, pen: 0.6pt, size: 3.4)
  arrow(b1, b5, gap: 8.5, pen: 0.6pt, size: 3.4)
  curved-arrow((52, 49), (52, 158), bend: 17, pen: 0.6pt)
  arrow(b5, b6, gap: 8.5, pen: 0.6pt, size: 3.4)
  arrow(b5, b7, gap: 8.5, pen: 0.6pt, size: 3.4)
  arrow(b5, b8, gap: 8.5, pen: 0.6pt, size: 3.4)
  arrow(b3, b4, gap: 8.5, pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 图 9.15：重命名示例中的各阶段状态（PDF p. 508 / 原书 p. 482）
// ---------------------------------------------------------------------------
#let _ch09-p3-state-panel(ox, oy, counters, stack-rows, caption) = {
  let cw = 21
  let rh = 14.5
  let cols = ("a", "b", "c", "d", "i")
  for (j, name) in cols.enumerate() {
    label(ox + (j + 0.5) * cw, oy, _ch09-p3-tm(name))
  }
  at(ox - 46, oy + 7, box(width: 41pt, height: rh * 1pt, align(right + horizon, text(size: 7.6pt)[计数器])))
  for (j, val) in counters.enumerate() {
    let cx = ox + j * cw
    let cy = oy + 7
    at(cx, cy, rect(width: cw * 1pt, height: rh * 1pt, fill: white, stroke: 0.55pt + black, align(center + horizon, text(size: 7.6pt, str(val)))))
  }
  at(ox - 46, oy + 7 + rh, box(width: 41pt, height: rh * 1pt, align(right + horizon, text(size: 7.6pt)[栈])))
  for (r, row) in stack-rows.enumerate() {
    let cy = oy + 7 + (r + 1) * rh
    for (j, cell) in row.enumerate() {
      if cell != none {
        let cx = ox + j * cw
        at(cx, cy, rect(width: cw * 1pt, height: rh * 1pt, fill: white, stroke: 0.55pt + black, align(center + horizon, text(size: 7.6pt, cell))))
      }
    }
  }
  let cap-y = oy + 7 + (stack-rows.len() + 1) * rh + 13
  label(ox + 2.5 * cw, cap-y, text(size: 8.0pt, caption))
}

#let ch09-p3-fig-9-15 = diagram(446, 512, width: 96%, {
  let lx = 76
  let rx = 304

  // 第 1 行：(a) (b)
  _ch09-p3-state-panel(lx, 10, (1, 1, 1, 1, 0), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], none),
  ), [(a) 初始状态，进入 $B_0$ 之前])
  _ch09-p3-state-panel(rx, 10, (1, 1, 1, 1, 1), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
  ), [(b) 进入 $B_1$ 时])

  // 第 2 行：(c) (d)
  _ch09-p3-state-panel(lx, 76, (3, 2, 3, 2, 2), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], none, [$c_2$], none, none),
  ), [(c) 进入 $B_2$ 时])
  _ch09-p3-state-panel(rx, 76, (3, 3, 4, 3, 2), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], [$b_2$], [$c_2$], [$d_2$], none),
    (none, none, [$c_3$], none, none),
  ), [(d) $B_2$ 结束时])

  // 第 3 行：(e) (f)
  _ch09-p3-state-panel(lx, 184, (3, 3, 4, 3, 2), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], none, [$c_2$], none, none),
  ), [(e) 进入 $B_3$ 时])
  _ch09-p3-state-panel(rx, 184, (4, 4, 5, 4, 3), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], [$b_3$], [$c_2$], [$d_3$], [$i_2$]),
    ([$a_3$], none, [$c_4$], none, none),
  ), [(f) $B_3$ 结束时])

  // 第 4 行：(g) (h)
  _ch09-p3-state-panel(lx, 292, (4, 4, 5, 4, 3), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], none, [$c_2$], none, none),
  ), [(g) 进入 $B_5$ 时])
  _ch09-p3-state-panel(rx, 292, (5, 4, 5, 5, 3), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], none, [$c_2$], [$d_4$], none),
    ([$a_4$], none, none, none, none),
  ), [(h) 进入 $B_6$ 时])

  // 第 5 行：(i) (j)
  _ch09-p3-state-panel(lx, 400, (5, 4, 5, 6, 3), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], none, [$c_2$], [$d_4$], none),
    ([$a_4$], none, none, none, none),
  ), [(i) 进入 $B_7$ 时])
  _ch09-p3-state-panel(rx, 400, (5, 5, 6, 7, 3), (
    ([$a_0$], [$b_0$], [$c_0$], [$d_0$], [$i_0$]),
    ([$a_1$], [$b_1$], [$c_1$], [$d_1$], [$i_1$]),
    ([$a_2$], none, [$c_2$], [$d_4$], none),
    ([$a_4$], none, none, none, none),
  ), [(j) 进入 $B_8$ 时])
})

// ---------------------------------------------------------------------------
// 图 9.16：重命名后的示例代码（PDF p. 510 / 原书 p. 484）
// ---------------------------------------------------------------------------
#let ch09-p3-fig-9-16 = diagram(328, 456, width: 72%, {
  _ch09-p3-cfg-box(108, 6, 72, 18, [$B_0:$], (
    ([$i_0$], [$1$]),
  ), lhs-x: 34)

  _ch09-p3-cfg-box(100, 38, 88, 86, [$B_1:$], (
    ([$a_1$], [$phi.alt(a_0, a_3)$]),
    ([$b_1$], [$phi.alt(b_0, b_3)$]),
    ([$c_1$], [$phi.alt(c_0, c_4)$]),
    ([$d_1$], [$phi.alt(d_0, d_3)$]),
    ([$i_1$], [$phi.alt(i_0, i_2)$]),
    ([$a_2$], [$dots.h$]),
    ([$c_2$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(42, 142, 66, 42, [$B_2:$], (
    ([$b_2$], [$dots.h$]),
    ([$c_3$], [$dots.h$]),
    ([$d_2$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(176, 142, 66, 30, [$B_5:$], (
    ([$a_4$], [$dots.h$]),
    ([$d_4$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(118, 190, 62, 18, [$B_6:$], (
    ([$d_5$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(212, 190, 62, 18, [$B_8:$], (
    ([$c_6$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(164, 224, 86, 42, [$B_7:$], (
    ([$c_5$], [$phi.alt(c_2, c_6)$]),
    ([$d_6$], [$phi.alt(d_5, d_4)$]),
    ([$b_4$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(100, 286, 88, 86, [$B_3:$], (
    ([$a_3$], [$phi.alt(a_2, a_4)$]),
    ([$b_3$], [$phi.alt(b_2, b_4)$]),
    ([$c_4$], [$phi.alt(c_3, c_5)$]),
    ([$d_3$], [$phi.alt(d_2, d_6)$]),
    ([$y$], [$a_3 + b_3$]),
    ([$z$], [$c_4 + d_3$]),
    ([$i_2$], [$i_1 + 1$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(108, 392, 72, 18, [$B_4:$], (
    [`return`],
  ))

  // 控制流边
  arrow((138, 24), (138, 38), pen: 0.6pt, size: 3.4)
  arrow((122, 124), (82, 142), pen: 0.6pt, size: 3.4)
  arrow((164, 124), (202, 142), pen: 0.6pt, size: 3.4)
  arrow((194, 172), (160, 190), pen: 0.6pt, size: 3.4)
  arrow((224, 172), (242, 190), pen: 0.6pt, size: 3.4)
  arrow((154, 208), (186, 224), pen: 0.6pt, size: 3.4)
  arrow((242, 208), (226, 224), pen: 0.6pt, size: 3.4)
  _ch09-p3-round-poly(((75, 184), (75, 266), (122, 286)), r: 5, pen: 0.6pt, size: 3.4)
  arrow((207, 266), (164, 286), pen: 0.6pt, size: 3.4)
  arrow((144, 372), (144, 392), pen: 0.6pt, size: 3.4)

  // 回边 B_3 -> B_1
  _ch09-p3-round-poly(((168, 372), (168, 386), (294, 386), (294, 29), (150, 29), (150, 38)), r: 6, pen: 0.6pt, size: 3.4)
  label(228, 377, text(size: 7.8pt)[$(i_2 <= 100)$])
})

// ---------------------------------------------------------------------------
// 9.3.5 节边注图：SSA 形式与退出 SSA 形式对比（PDF p. 511 / 原书 p. 485）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-p511 = diagram(160, 168, width: 48%, {
  // 上半部分：SSA 形式的代码
  label(42, 12, text(size: 7.8pt)[$a_0 std.sym.arrow.l dots.h$])
  label(118, 12, text(size: 7.8pt)[$a_1 std.sym.arrow.l dots.h$])
  arrow((42, 20), (76, 36), pen: 0.6pt, size: 3.4)
  arrow((118, 20), (84, 36), pen: 0.6pt, size: 3.4)
  label(80, 44, text(size: 7.8pt)[$a_2 std.sym.arrow.l phi.alt(a_0, a_1)$])
  label(82, 56, text(size: 7.8pt)[$std.sym.arrow.l a_2 times b$])
  label(80, 72, _ch09-p3-zh("SSA 形式的代码"))

  // 下半部分：退出 SSA 形式后的代码
  label(42, 96, text(size: 7.8pt)[$a_0 std.sym.arrow.l dots.h$])
  label(42, 108, text(size: 7.8pt)[$a_2 std.sym.arrow.l a_0$])
  label(118, 96, text(size: 7.8pt)[$a_1 std.sym.arrow.l dots.h$])
  label(118, 108, text(size: 7.8pt)[$a_2 std.sym.arrow.l a_1$])
  arrow((42, 116), (76, 132), pen: 0.6pt, size: 3.4)
  arrow((118, 116), (84, 132), pen: 0.6pt, size: 3.4)
  label(80, 140, text(size: 7.8pt)[$std.sym.arrow.l a_2 times b$])
  label(80, 156, _ch09-p3-zh("退出 SSA 形式后的代码"))
})

// ---------------------------------------------------------------------------
// 图 9.17：插入复制后的示例（PDF p. 512 / 原书 p. 486）
// ---------------------------------------------------------------------------
#let ch09-p3-fig-9-17 = diagram(368, 578, width: 78%, {
  _ch09-p3-cfg-box(108, 6, 76, 74, [$B_0:$], (
    ([$i_0$], [$1$]),
    ([$a_1$], [$a_0$]),
    ([$b_1$], [$b_0$]),
    ([$c_1$], [$c_0$]),
    ([$d_1$], [$d_0$]),
    ([$i_1$], [$i_0$]),
  ), lhs-x: 32)

  _ch09-p3-cfg-box(100, 96, 88, 86, [$B_1:$], (
    ([$a_1$], [$phi.alt(a_0, a_3)$]),
    ([$b_1$], [$phi.alt(b_0, b_3)$]),
    ([$c_1$], [$phi.alt(c_0, c_4)$]),
    ([$d_1$], [$phi.alt(d_0, d_3)$]),
    ([$i_1$], [$phi.alt(i_0, i_2)$]),
    ([$a_2$], [$dots.h$]),
    ([$c_2$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(248, 58, 72, 62, [$B_9:$], (
    ([$a_1$], [$a_3$]),
    ([$b_1$], [$b_3$]),
    ([$c_1$], [$c_4$]),
    ([$d_1$], [$d_3$]),
    ([$i_1$], [$i_2$]),
  ), lhs-x: 30)

  _ch09-p3-cfg-box(180, 198, 68, 28, [$B_5:$], (
    ([$a_4$], [$dots.h$]),
    ([$d_4$], [$dots.h$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(134, 244, 66, 40, [$B_6:$], (
    ([$d_5$], [$dots.h$]),
    ([$c_5$], [$c_2$]),
    ([$d_6$], [$d_5$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(228, 244, 66, 40, [$B_8:$], (
    ([$c_6$], [$dots.h$]),
    ([$c_5$], [$c_6$]),
    ([$d_6$], [$d_4$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(40, 294, 72, 86, [$B_2:$], (
    ([$b_2$], [$dots.h$]),
    ([$c_3$], [$dots.h$]),
    ([$d_2$], [$dots.h$]),
    ([$a_3$], [$a_2$]),
    ([$b_3$], [$b_2$]),
    ([$c_4$], [$c_3$]),
    ([$d_3$], [$d_2$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(168, 300, 88, 86, [$B_7:$], (
    ([$c_5$], [$phi.alt(c_2, c_6)$]),
    ([$d_6$], [$phi.alt(d_5, d_4)$]),
    ([$b_4$], [$dots.h$]),
    ([$a_3$], [$a_4$]),
    ([$b_3$], [$b_4$]),
    ([$c_4$], [$c_5$]),
    ([$d_3$], [$d_6$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(100, 412, 88, 86, [$B_3:$], (
    ([$a_3$], [$phi.alt(a_2, a_4)$]),
    ([$b_3$], [$phi.alt(b_2, b_4)$]),
    ([$c_4$], [$phi.alt(c_3, c_5)$]),
    ([$d_3$], [$phi.alt(d_2, d_6)$]),
    ([$dots.h$], [$a_3 + b_3$]),
    ([$dots.h$], [$c_4 + d_3$]),
    ([$i_2$], [$i_1 + 1$]),
  ), lhs-x: 28)

  _ch09-p3-cfg-box(108, 520, 72, 18, [$B_4:$], (
    [`return`],
  ))

  // 控制流边
  arrow((138, 80), (138, 96), pen: 0.6pt, size: 3.4)
  _ch09-p3-round-poly(((118, 182), (76, 198), (76, 294)), r: 5, pen: 0.6pt, size: 3.4)
  arrow((166, 182), (206, 198), pen: 0.6pt, size: 3.4)
  arrow((198, 226), (172, 244), pen: 0.6pt, size: 3.4)
  arrow((228, 226), (254, 244), pen: 0.6pt, size: 3.4)
  arrow((170, 284), (194, 300), pen: 0.6pt, size: 3.4)
  arrow((256, 284), (232, 300), pen: 0.6pt, size: 3.4)
  arrow((88, 380), (124, 412), pen: 0.6pt, size: 3.4)
  arrow((204, 386), (164, 412), pen: 0.6pt, size: 3.4)
  arrow((144, 498), (144, 520), pen: 0.6pt, size: 3.4)

  // 回边 B_3 -> B_9 -> B_1
  _ch09-p3-round-poly(((172, 498), (172, 512), (344, 512), (344, 89), (320, 89)), r: 6, pen: 0.6pt, size: 3.4)
  _ch09-p3-round-poly(((248, 87), (154, 87), (154, 96)), r: 5, pen: 0.6pt, size: 3.4)
  label(238, 503, text(size: 7.8pt)[$(i_2 <= 100)$])
})

// ---------------------------------------------------------------------------
// 通用单循环小面板绘制辅助（用于图 9.18、图 9.19、图 9.20 与图 9.22(a)）
// ---------------------------------------------------------------------------
#let _ch09-p3-draw-rows(ox, spine-x, y0, rows, lh, font-size: 7.6pt) = {
  for (i, row) in rows.enumerate() {
    let cy = y0 + i * lh
    let (lhs, op, rhs) = row
    at(ox, cy - 4.6, box(width: (spine-x - ox - 7) * 1pt, align(right, text(size: font-size, lhs))))
    label(spine-x, cy, text(size: font-size, op))
    at(spine-x + 7, cy - 4.6, box(width: 72pt, align(left, text(size: font-size, rhs))))
  }
}

#let _ch09-p3-loop-panel(
  ox, oy,
  pre-rows, loop-rows, post-rows,
  caption,
  spine-dx: 28,
  loop-w: 56,
  lh: 11.2,
  font-size: 7.6pt,
  back-split: none,
  cap-y: auto,
  cap-dx: 44,
) = {
  let sx = ox + spine-dx
  let y-entry-top = oy + 2
  let y-pre-top = oy + 18

  arrow((sx, y-entry-top), (sx, y-pre-top - 5), pen: 0.6pt, size: 3.2)
  _ch09-p3-draw-rows(ox, sx, y-pre-top, pre-rows, lh, font-size: font-size)

  let y-pre-end = y-pre-top + (pre-rows.len() - 1) * lh + 6
  let y-loop-top = y-pre-end + 22
  let y-join = y-pre-end + 9

  arrow((sx, y-pre-end), (sx, y-loop-top - 6), pen: 0.6pt, size: 3.2)
  _ch09-p3-draw-rows(ox, sx, y-loop-top, loop-rows, lh, font-size: font-size)

  let y-loop-end = y-loop-top + (loop-rows.len() - 1) * lh + 6
  let y-branch = y-loop-end + 8
  let x-right = sx + loop-w

  if post-rows.len() > 0 {
    let y-post-top = y-loop-end + 20
    arrow((sx, y-loop-end), (sx, y-post-top - 6), pen: 0.6pt, size: 3.2)
    _ch09-p3-draw-rows(ox, sx, y-post-top, post-rows, lh, font-size: font-size)
    let y-last = y-post-top + (post-rows.len() - 1) * lh + 16
    if back-split == none {
      _ch09-p3-round-poly(((sx, y-branch), (x-right, y-branch), (x-right, y-join), (sx + 1, y-join)), r: 5, pen: 0.6pt, size: 3.2)
    } else {
      let y-mid = (y-branch + y-join) / 2
      _ch09-p3-round-poly(((sx, y-branch), (x-right, y-branch), (x-right, y-mid + 8)), r: 5, pen: 0.6pt, size: 3.2)
      label(x-right, y-mid, text(size: font-size, back-split))
      _ch09-p3-round-poly(((x-right, y-mid - 8), (x-right, y-join), (sx + 1, y-join)), r: 5, pen: 0.6pt, size: 3.2)
    }
    let cy = if cap-y == auto { y-last } else { cap-y }
    label(ox + cap-dx, cy, align(center, text(size: 7.8pt, caption)))
  } else {
    let y-exit-end = y-loop-end + 20
    arrow((sx, y-loop-end), (sx, y-exit-end), pen: 0.6pt, size: 3.2)
    _ch09-p3-round-poly(((sx, y-branch), (x-right, y-branch), (x-right, y-join), (sx + 1, y-join)), r: 5, pen: 0.6pt, size: 3.2)
    let cy = if cap-y == auto { y-exit-end + 14 } else { cap-y }
    label(ox + cap-dx, cy, align(center, text(size: 7.8pt, caption)))
  }
}

// ---------------------------------------------------------------------------
// 图 9.18：丢失复制问题示例（PDF p. 513 / 原书 p. 487）
// ---------------------------------------------------------------------------
#let ch09-p3-fig-9-18 = diagram(456, 266, width: 96%, {
  let c1 = 20
  let c2 = 172
  let c3 = 324
  let al = [$std.sym.arrow.l$]

  // 第 1 行
  _ch09-p3-loop-panel(c1, 4,
    (([$i$], al, [$1$]),),
    (([$y$], al, [$i$]), ([$i$], al, [$i + 1$])),
    (([$z$], al, [$y + dots.h$]),),
    [(a) 原始代码], spine-dx: 28, loop-w: 58, cap-y: 118,
  )
  _ch09-p3-loop-panel(c2, 4,
    (([$i_0$], al, [$1$]),),
    (([$i_1$], al, [$phi.alt(i_0, i_2)$]), ([$y_0$], al, [$i_1$]), ([$i_2$], al, [$i_1 + 1$])),
    (([$z_0$], al, [$y_0 + dots.h$]),),
    [(b) 剪枝 SSA 形式], spine-dx: 28, loop-w: 58, cap-y: 118,
  )
  _ch09-p3-loop-panel(c3, 4,
    (([$i_0$], al, [$1$]),),
    (([$i_1$], al, [$phi.alt(i_0, i_2)$]), ([$i_2$], al, [$i_1 + 1$])),
    (([$z_0$], al, [$i_1 + dots.h$]),),
    [(c) 复制折叠之后], spine-dx: 28, loop-w: 58, cap-y: 118,
  )

  // 第 2 行
  _ch09-p3-loop-panel(c1, 138,
    (([$i_0$], al, [$1$]), ([$i_1$], al, [$i_0$])),
    (([$i_2$], al, [$i_1 + 1$]), ([$i_1$], al, [$i_2$])),
    (([$z_0$], al, [$i_1 + dots.h$]),),
    [(d) 插入复制（未拆分关键边）], spine-dx: 28, loop-w: 58, cap-y: 254,
  )
  _ch09-p3-loop-panel(c2, 138,
    (([$i_0$], al, [$1$]), ([$i_1$], al, [$i_0$])),
    (([$i_2$], al, [$i_1 + 1$]),),
    (([$z_0$], al, [$i_1 + dots.h$]),),
    [(e) 插入复制（拆分关键边）], spine-dx: 28, loop-w: 66,
    back-split: [$i_1 std.sym.arrow.l i_2$], cap-y: 254,
  )
  _ch09-p3-loop-panel(c3, 138,
    (([$i_0$], al, [$1$]), ([$i_1$], al, [$i_0$])),
    (([$i_2$], al, [$i_1 + 1$]), ([$t$], al, [$i_1$]), ([$i_1$], al, [$i_2$])),
    (([$z_0$], al, [$t + dots.h$]),),
    [(f) 插入复制（带活跃性测试）], spine-dx: 28, loop-w: 58, cap-y: 254,
  )
})

// ---------------------------------------------------------------------------
// 图 9.19：交换问题示例（PDF p. 515 / 原书 p. 489）
// ---------------------------------------------------------------------------
#let ch09-p3-fig-9-19 = diagram(456, 332, width: 96%, {
  let c1 = 20
  let c2 = 172
  let c3 = 324
  let al = [$std.sym.arrow.l$]

  // 第 1 行
  _ch09-p3-loop-panel(c1, 24,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$])),
    (([$t$], al, [$x$]), ([$x$], al, [$y$]), ([$y$], al, [$t$])),
    (),
    [(a) 原始代码], spine-dx: 28, loop-w: 54, cap-y: 146,
  )
  _ch09-p3-loop-panel(c2, 2,
    (([$x_0$], al, [$dots.h$]), ([$y_0$], al, [$dots.h$])),
    (([$x_1$], al, [$phi.alt(x_0, x_2)$]), ([$y_1$], al, [$phi.alt(y_0, y_2)$]), ([$t_0$], al, [$x_1$]), ([$x_2$], al, [$y_1$]), ([$y_2$], al, [$t_0$])),
    (),
    [(b) 剪枝 SSA 形式], spine-dx: 28, loop-w: 62, cap-y: 146, cap-dx: 50,
  )
  _ch09-p3-loop-panel(c3, 30,
    (([$x_0$], al, [$dots.h$]), ([$y_0$], al, [$dots.h$])),
    (([$x_1$], al, [$phi.alt(x_0, y_1)$]), ([$y_1$], al, [$phi.alt(y_0, x_1)$])),
    (),
    [(c) 复制折叠之后], spine-dx: 28, loop-w: 62, cap-y: 146, cap-dx: 50,
  )

  // 第 2 行
  _ch09-p3-loop-panel(c1, 182,
    (([$x_0$], al, [$dots.h$]), ([$y_0$], al, [$dots.h$]), ([$x_1$], al, [$x_0$]), ([$y_1$], al, [$y_0$])),
    (([$x_1$], al, [$y_1$]), ([$y_1$], al, [$x_1$])),
    (),
    [(d) 朴素复制插入], spine-dx: 28, loop-w: 54, cap-y: 316,
  )
  _ch09-p3-loop-panel(c2, 166,
    (([$x_0$], al, [$dots.h$]), ([$y_0$], al, [$dots.h$]), ([$x_1$], al, [$x_0$]), ([$y_1$], al, [$y_0$])),
    (([$a_0$], al, [$y_1$]), ([$b_0$], al, [$x_1$]), ([$x_1$], al, [$a_0$]), ([$y_1$], al, [$b_0$])),
    (),
    [(e) 直接修正], spine-dx: 28, loop-w: 54, cap-y: 316,
  )
  _ch09-p3-loop-panel(c3, 176,
    (([$x_1$], al, [$dots.h$]), ([$y_1$], al, [$dots.h$])),
    (([$b_0$], al, [$x_1$]), ([$x_1$], al, [$y_1$]), ([$y_1$], al, [$b_0$])),
    (),
    [(f) 打破环路], spine-dx: 28, loop-w: 54, cap-y: 316,
  )
})

// ---------------------------------------------------------------------------
// 9.3.5 节边注图：两节点依赖环路（PDF p. 516 / 原书 p. 490）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-p516 = diagram(116, 48, width: 48%, {
  label(24, 24, text(size: 8.2pt)[$x_1$])
  label(92, 24, text(size: 8.2pt)[$y_1$])
  curved-arrow((24, 24), (92, 24), bend: -14, gap: 9, pen: 0.6pt)
  curved-arrow((92, 24), (24, 24), bend: -14, gap: 9, pen: 0.6pt)
})

// ---------------------------------------------------------------------------
// 图 9.20：退出 SSA 形式翻译的统一方法（PDF p. 517 / 原书 p. 491）
// ---------------------------------------------------------------------------
#let ch09-p3-fig-9-20 = diagram(478, 444, width: 98%, {
  let c1 = 10
  let c2 = 128
  let c3 = 248
  let c4 = 368
  let al = [$std.sym.arrow.l$]
  let a1 = [$scripts(std.sym.arrow.l)_1$]
  let a2 = [$scripts(std.sym.arrow.l)_2$]
  let a3 = [$scripts(std.sym.arrow.l)_3$]
  let a4 = [$scripts(std.sym.arrow.l)_4$]
  let a5 = [$scripts(std.sym.arrow.l)_5$]

  // 第 1 行
  _ch09-p3-loop-panel(c1, 56,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$])),
    (([$t$], al, [$x$]), ([$x$], al, [$y$]), ([$y$], al, [$t$])),
    (),
    [(a) 原始代码], spine-dx: 24, loop-w: 50, cap-y: 184, cap-dx: 42,
  )
  _ch09-p3-loop-panel(c2, 62,
    (([$x_0$], al, [$dots.h$]), ([$y_0$], al, [$dots.h$])),
    (([$x_1$], al, [$phi.alt(x_0, y_1)$]), ([$y_1$], al, [$phi.alt(y_0, x_1)$])),
    (),
    [(b) 剪枝 SSA 形式，\ 已折叠复制], spine-dx: 24, loop-w: 64, cap-y: 189, cap-dx: 48,
  )
  _ch09-p3-loop-panel(c3, 4,
    (([$x_0$], al, [$dots.h$]), ([$y_0$], al, [$dots.h$]), ([$x'_0$], a1, [$x_0$]), ([$y'_0$], a1, [$y_0$])),
    (([$x'_1$], al, [$phi.alt(x'_0, y'_1)$]), ([$y'_1$], al, [$phi.alt(y'_0, x'_1)$]), ([$x_1$], a3, [$x'_1$]), ([$y_1$], a3, [$y'_1$]), ([$x'_1$], a2, [$x_1$]), ([$y'_1$], a2, [$y_1$])),
    (),
    [(c) 隔离 $phi.alt$ 函数], spine-dx: 24, loop-w: 68, cap-y: 184, cap-dx: 50,
  )
  _ch09-p3-loop-panel(c4, 4,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$]), ([$a$], a1, [$x$]), ([$b$], a1, [$y$])),
    (([$a$], al, [$phi.alt(a, b)$]), ([$b$], al, [$phi.alt(b, a)$]), ([$x$], a3, [$a$]), ([$y$], a3, [$b$]), ([$a$], a2, [$x$]), ([$b$], a2, [$y$])),
    (),
    [(d) 重命名所有变量], spine-dx: 24, loop-w: 54, cap-y: 184, cap-dx: 44,
  )

  // 第 2 行
  _ch09-p3-loop-panel(c1, 218,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$]), ([$a$], a1, [$x$]), ([$b$], a1, [$y$]), ([$a$], a4, [$a$]), ([$b$], a4, [$b$])),
    (([$x$], a3, [$a$]), ([$y$], a3, [$b$]), ([$a$], a2, [$x$]), ([$b$], a2, [$y$]), ([$a$], a5, [$b$]), ([$b$], a5, [$a$])),
    (),
    [(e) 消除 $phi.alt$ 函数], spine-dx: 24, loop-w: 50, cap-y: 420, cap-dx: 42,
  )
  _ch09-p3-loop-panel(c2, 218,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$]), ([$a$], al, [$x$]), ([$b$], al, [$y$]), ([$a$], al, [$a$]), ([$b$], al, [$b$])),
    (([$x$], al, [$a$]), ([$y$], al, [$b$]), ([$a$], al, [$x$]), ([$b$], al, [$y$]), ([$a$], a5, [$b$]), ([$b$], a5, [$a$])),
    (),
    [(f) 串行化复制组 \ 1、2、3 与 4], spine-dx: 24, loop-w: 50, cap-y: 425, cap-dx: 42,
  )
  _ch09-p3-loop-panel(c3, 206,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$]), ([$a$], al, [$x$]), ([$b$], al, [$y$]), ([$a$], al, [$a$]), ([$b$], al, [$b$])),
    (([$x$], al, [$a$]), ([$y$], al, [$b$]), ([$a$], al, [$x$]), ([$b$], al, [$y$]), ([$t$], al, [$a$]), ([$a$], al, [$b$]), ([$b$], al, [$t$])),
    (),
    [(g) 串行化复制组 5], spine-dx: 24, loop-w: 50, cap-y: 420, cap-dx: 42,
  )
  _ch09-p3-loop-panel(c4, 290,
    (([$x$], al, [$dots.h$]), ([$y$], al, [$dots.h$])),
    (([$t$], al, [$x$]), ([$x$], al, [$y$]), ([$y$], al, [$t$])),
    (),
    [(h) 折叠复制], spine-dx: 24, loop-w: 50, cap-y: 420, cap-dx: 42,
  )
})

// ---------------------------------------------------------------------------
// 9.3.5 节边注图：无环依赖图（PDF p. 518 / 原书 p. 492）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-p518 = diagram(168, 92, width: 48%, {
  label(36, 20, text(size: 7.8pt)[$a scripts(std.sym.arrow.l)_1 b$])
  label(36, 33, text(size: 7.8pt)[$b scripts(std.sym.arrow.l)_1 c$])
  label(36, 46, text(size: 7.8pt)[$d scripts(std.sym.arrow.l)_1 b$])
  label(36, 74, _ch09-p3-zh("代码"))

  let na = (98, 12)
  let nd = (142, 12)
  let nb = (120, 34)
  let nc = (120, 56)
  label(na.at(0), na.at(1), text(size: 7.8pt)[`a`])
  label(nd.at(0), nd.at(1), text(size: 7.8pt)[`d`])
  label(nb.at(0), nb.at(1), text(size: 7.8pt)[`b`])
  label(nc.at(0), nc.at(1), text(size: 7.8pt)[`c`])
  arrow(nc, nb, gap: 6.5, pen: 0.6pt, size: 3.4)
  arrow(nb, na, gap: 6.5, pen: 0.6pt, size: 3.4)
  arrow(nb, nd, gap: 6.5, pen: 0.6pt, size: 3.4)
  label(120, 74, _ch09-p3-zh("图"))
})

// ---------------------------------------------------------------------------
// 9.3.5 节边注图：有环依赖图（PDF p. 519 / 原书 p. 493）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-p519 = diagram(168, 88, width: 48%, {
  label(36, 18, text(size: 7.8pt)[$a scripts(std.sym.arrow.l)_2 b$])
  label(36, 31, text(size: 7.8pt)[$b scripts(std.sym.arrow.l)_2 c$])
  label(36, 44, text(size: 7.8pt)[$c scripts(std.sym.arrow.l)_2 a$])
  label(36, 70, _ch09-p3-zh("代码"))

  let na = (98, 32)
  let nb = (138, 14)
  let nc = (138, 50)
  label(na.at(0), na.at(1), text(size: 7.8pt)[`a`])
  label(nb.at(0), nb.at(1), text(size: 7.8pt)[`b`])
  label(nc.at(0), nc.at(1), text(size: 7.8pt)[`c`])
  arrow(nc, nb, gap: 6.5, pen: 0.6pt, size: 3.4)
  arrow(nb, na, gap: 6.5, pen: 0.6pt, size: 3.4)
  arrow(na, nc, gap: 6.5, pen: 0.6pt, size: 3.4)
  label(124, 70, _ch09-p3-zh("图"))
})

// ---------------------------------------------------------------------------
// 9.3.6 节边注图：常量传播的半格（PDF p. 519 & p. 521 / 原书 p. 493 & p. 495）
// ---------------------------------------------------------------------------
#let ch09-p3-mfig-semilattice = diagram(180, 78, width: 52%, {
  let top-p = (90, 12)
  let bot-p = (90, 66)
  label(top-p.at(0), top-p.at(1), text(size: 8.6pt)[$top$])
  label(bot-p.at(0), bot-p.at(1), text(size: 8.6pt)[$bot$])

  label(22, 39, text(size: 8.0pt)[$dots.h$])
  label(158, 39, text(size: 8.0pt)[$dots.h$])

  let cs = ((44, [$c_i$]), (67, [$c_j$]), (90, [$c_k$]), (113, [$c_l$]), (136, [$c_m$]))
  for (cx, lbl) in cs {
    label(cx, 39, text(size: 8.0pt, lbl))
    let p = (cx, 39)
    let d1 = direction(top-p, p)
    segment(offset(top-p, d1, 8), offset(p, d1, -8), pen: 0.55pt)
    let d2 = direction(p, bot-p)
    segment(offset(p, d2, 8), offset(bot-p, d2, -8), pen: 0.55pt)
  }
})

// ---------------------------------------------------------------------------
// 图 9.22(a)：乐观常量示例的代码片段（PDF p. 522 / 原书 p. 496）
// ---------------------------------------------------------------------------
#let ch09-p3-fig-9-22-a = diagram(136, 94, width: 76%, {
  let al = [$std.sym.arrow.l$]
  _ch09-p3-loop-panel(16, 4,
    (([$x_0$], al, [$17$]),),
    (([$x_1$], al, [$phi.alt(x_0, x_2)$]), ([$x_2$], al, [$x_1 + i_12$])),
    (),
    [], spine-dx: 28, loop-w: 62, cap-y: 88,
  )
})

// 第 9 章第 4 部分（9.4–9.6 节与习题，PDF pp. 524–542 / 原书 pp. 498–516）矢量插图。

#let _ch09-p4-tm(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch09-p4-zh(s) = text(font: "SimHei", size: 8.2pt, s)
#let _ch09-p4-lbl(s, size: 8.0pt) = text(size: size, s)

// 圆角折线箭头（经过多个拐点，内拐点用二次贝塞尔平滑圆角，末段带箭头）。
#let _ch09-p4-round-poly(points, r: 5, dashed: false, pen: 0.6pt, size: 3.3) = {
  let n = points.len()
  if n < 2 { return }
  let to-pt(p) = p.map(v => v * 1pt)
  let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
  if n == 2 {
    arrow(points.at(0), points.at(1), dashed: dashed, pen: pen, size: size)
    return
  }
  let elems = (curve.move(to-pt(points.first())),)
  for i in range(1, n - 1) {
    let p-prev = points.at(i - 1)
    let p-cur = points.at(i)
    let p-next = points.at(i + 1)
    let dx1 = p-cur.at(0) - p-prev.at(0)
    let dy1 = p-cur.at(1) - p-prev.at(1)
    let l1 = calc.sqrt(dx1 * dx1 + dy1 * dy1)
    let dx2 = p-next.at(0) - p-cur.at(0)
    let dy2 = p-next.at(1) - p-cur.at(1)
    let l2 = calc.sqrt(dx2 * dx2 + dy2 * dy2)
    let rr = calc.min(r, l1 / 2.2, l2 / 2.2)
    let d1 = direction(p-prev, p-cur)
    let d2 = direction(p-cur, p-next)
    let q1 = offset(p-cur, d1, -rr)
    let q2 = offset(p-cur, d2, rr)
    elems.push(curve.line(to-pt(q1)))
    elems.push(curve.quad(to-pt(p-cur), to-pt(q2)))
  }
  elems.push(curve.line(to-pt(points.last())))
  at(0, 0, curve(stroke: st, ..elems))
  head(points.at(n - 1), direction(points.at(n - 2), points.at(n - 1)), pen: pen, size: size)
}

// ---------------------------------------------------------------------------
// 图 9.23(b)：精确调用图（PDF p. 524 / 原书 p. 498）
// ---------------------------------------------------------------------------
#let ch09-p4-fig-9-23-b = diagram(114, 130, width: 76%, {
  let lbl(x, y, s) = label(x, y, text(size: 8.5pt, s))
  lbl(57, 12, `main`)
  lbl(57, 46, `compose`)
  lbl(28, 82, `a`)
  lbl(86, 82, `b`)
  lbl(28, 118, `c`)
  lbl(86, 118, `d`)

  arrow((57, 20), (57, 38), pen: 0.65pt, size: 3.5)
  arrow((46, 53), (32, 74), pen: 0.65pt, size: 3.5)
  arrow((68, 53), (82, 74), pen: 0.65pt, size: 3.5)
  arrow((28, 90), (28, 110), pen: 0.65pt, size: 3.5)
  arrow((86, 90), (86, 110), pen: 0.65pt, size: 3.5)
})

// ---------------------------------------------------------------------------
// 图 9.23(c)：近似调用图（PDF p. 524 / 原书 p. 498）
// ---------------------------------------------------------------------------
#let ch09-p4-fig-9-23-c = diagram(114, 130, width: 76%, {
  let lbl(x, y, s) = label(x, y, text(size: 8.5pt, s))
  lbl(57, 12, `main`)
  lbl(57, 46, `compose`)
  lbl(28, 82, `a`)
  lbl(86, 82, `b`)
  lbl(28, 118, `c`)
  lbl(86, 118, `d`)

  arrow((57, 20), (57, 38), pen: 0.65pt, size: 3.5)
  arrow((46, 53), (32, 74), pen: 0.65pt, size: 3.5)
  arrow((68, 53), (82, 74), pen: 0.65pt, size: 3.5)
  arrow((28, 90), (28, 110), pen: 0.65pt, size: 3.5)
  arrow((86, 90), (86, 110), pen: 0.65pt, size: 3.5)
  arrow((35, 88), (79, 112), pen: 0.65pt, size: 3.5)
  arrow((79, 88), (35, 112), pen: 0.65pt, size: 3.5)
})

// ---------------------------------------------------------------------------
// 9.5.1 节边注图：T_1 与 T_2 变换（PDF p. 532 / 原书 p. 506）
// ---------------------------------------------------------------------------
#let ch09-p4-mfig-t1-t2 = diagram(154, 214, width: 46%, {
  let lbl(x, y, s) = label(x, y, text(size: 8.2pt, s))

  // 上：T_1(B_1)
  arrow((38, 4), (38, 20), pen: 0.6pt, size: 3.3)
  lbl(40, 28, [$B_0$])
  arrow((38, 36), (38, 52), pen: 0.6pt, size: 3.3)
  lbl(40, 60, [$B_1$])
  arrow((38, 68), (38, 84), pen: 0.6pt, size: 3.3)

  // B_1 自环
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move((45pt, 67pt)),
    curve.cubic((47pt, 84pt), (67pt, 81pt), (67pt, 60pt)),
    curve.cubic((67pt, 39pt), (45pt, 36pt), (45pt, 53pt)),
  ))
  head((45, 53), (0, 1), pen: 0.6pt, size: 3.3)

  lbl(84, 44, [$std.sym.arrow.r.double$])

  arrow((112, 4), (112, 20), pen: 0.6pt, size: 3.3)
  lbl(112, 28, [$B_0$])
  arrow((112, 36), (112, 52), pen: 0.6pt, size: 3.3)
  lbl(112, 60, [$B_1$])
  arrow((112, 68), (112, 84), pen: 0.6pt, size: 3.3)

  lbl(77, 98, [$T_1 (B_1)$])

  // 下：T_2(B_0, B_1)
  arrow((46, 114), (46, 130), pen: 0.6pt, size: 3.3)
  lbl(46, 138, [$B_0$])
  arrow((46, 146), (46, 162), pen: 0.6pt, size: 3.3)
  lbl(46, 170, [$B_1$])
  arrow((46, 178), (46, 194), pen: 0.6pt, size: 3.3)

  lbl(77, 154, [$std.sym.arrow.r.double$])

  arrow((108, 130), (108, 146), pen: 0.6pt, size: 3.3)
  lbl(108, 154, [$B_0$])
  arrow((108, 162), (108, 178), pen: 0.6pt, size: 3.3)

  lbl(77, 205, [$T_2 (B_0, B_1)$])
})

// ---------------------------------------------------------------------------
// 图 9.25：归约序列（PDF p. 533 / 原书 p. 507）
// ---------------------------------------------------------------------------
#let ch09-p4-fig-9-25 = diagram(434, 530, width: 98%, {
  let bnode(x, y, idx) = label(x, y, text(size: 7.6pt)[$B_#idx$])
  let trans(x, y, txt) = {
    label(x, y - 6, text(size: 7.6pt, txt))
    label(x, y + 6, text(size: 7.8pt)[$std.sym.arrow.r.double$])
  }

  // 绘制前两行（共 6 个处于中间化简阶段的示例 CFG）的公共骨架
  let draw-stage(gx, gy, stage) = {
    let b0 = (gx, gy + 8)
    let b1 = (gx, gy + 30)
    let b2 = (gx - 24, gy + 52)
    let b5 = (gx + 18, gy + 52)
    let b6 = (gx + 2, gy + 74)
    let b8 = (gx + 34, gy + 74)
    let b7 = (gx + 18, gy + 96)
    let b3 = (gx, gy + 118)
    let b4 = (gx, gy + 140)

    bnode(b0.at(0), b0.at(1), "0")
    bnode(b1.at(0), b1.at(1), "1")
    bnode(b3.at(0), b3.at(1), "3")
    bnode(b4.at(0), b4.at(1), "4")

    if stage == 1 {
      bnode(b2.at(0), b2.at(1), "2")
      bnode(b5.at(0), b5.at(1), "5")
      bnode(b6.at(0), b6.at(1), "6")
      bnode(b8.at(0), b8.at(1), "8")
      bnode(b7.at(0), b7.at(1), "7")
      arrow(b1, b2, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b2, b3, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b1, b5, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b5, b6, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b5, b8, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b6, b7, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b8, b7, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b7, b3, gap: 7.5, pen: 0.55pt, size: 2.9)
    } else if stage == 2 {
      bnode(b5.at(0), b5.at(1), "5")
      bnode(b6.at(0), b6.at(1), "6")
      bnode(b8.at(0), b8.at(1), "8")
      bnode(b7.at(0), b7.at(1), "7")
      curved-arrow(b1, b3, bend: 24, gap: 7.5, pen: 0.55pt)
      arrow(b1, b5, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b5, b6, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b5, b8, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b6, b7, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b8, b7, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b7, b3, gap: 7.5, pen: 0.55pt, size: 2.9)
    } else if stage == 3 {
      bnode(b5.at(0), b5.at(1), "5")
      bnode(b8.at(0), b8.at(1), "8")
      bnode(b7.at(0), b7.at(1), "7")
      curved-arrow(b1, b3, bend: 24, gap: 7.5, pen: 0.55pt)
      arrow(b1, b5, gap: 7.5, pen: 0.55pt, size: 2.9)
      curved-arrow(b5, b7, bend: 15, gap: 7.5, pen: 0.55pt)
      arrow(b5, b8, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b8, b7, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b7, b3, gap: 7.5, pen: 0.55pt, size: 2.9)
    } else if stage == 4 {
      bnode(b5.at(0), b5.at(1), "5")
      bnode(b7.at(0), b7.at(1), "7")
      curved-arrow(b1, b3, bend: 24, gap: 7.5, pen: 0.55pt)
      arrow(b1, b5, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b5, b7, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b7, b3, gap: 7.5, pen: 0.55pt, size: 2.9)
    } else if stage == 5 {
      bnode(b5.at(0), b5.at(1), "5")
      curved-arrow(b1, b3, bend: 24, gap: 7.5, pen: 0.55pt)
      arrow(b1, b5, gap: 7.5, pen: 0.55pt, size: 2.9)
      arrow(b5, b3, gap: 7.5, pen: 0.55pt, size: 2.9)
    }

    // 公共入口边 B_0 -> B_1、出口边 B_3 -> B_4 及回边 B_3 -> B_1
    arrow((gx - 2.5, gy + 14), (gx - 2.5, gy + 24), pen: 0.55pt, size: 2.9)
    arrow((gx, gy + 124), (gx, gy + 134), pen: 0.55pt, size: 2.9)
    _ch09-p4-round-poly((
      (gx + 3, gy + 124),
      (gx + 3, gy + 129),
      (gx + 47, gy + 129),
      (gx + 47, gy + 19),
      (gx + 4, gy + 19),
      (gx + 4, gy + 24),
    ), r: 5, pen: 0.55pt, size: 2.9)
  }

  // 绘制前 5 个 stage，stage 6 单独清晰绘制
  draw-stage(72, 4, 1)
  trans(150, 74, [$T_2 (B_1, B_2)$])
  draw-stage(208, 4, 2)
  trans(286, 74, [$T_2 (B_5, B_6)$])
  draw-stage(344, 4, 3)

  trans(38, 228, [$T_2 (B_5, B_8)$])
  draw-stage(98, 158, 4)
  trans(178, 228, [$T_2 (B_5, B_7)$])
  draw-stage(238, 158, 5)
  trans(318, 228, [$T_2 (B_1, B_5)$])

  // Stage 6：B_0 -> B_1 -> B_3 -> B_4 + 回边 B_3 -> B_1
  let s6x = 374
  let s6y = 158
  bnode(s6x, s6y + 8, "0")
  bnode(s6x, s6y + 30, "1")
  bnode(s6x, s6y + 118, "3")
  bnode(s6x, s6y + 140, "4")
  arrow((s6x - 2.5, s6y + 14), (s6x - 2.5, s6y + 24), pen: 0.55pt, size: 2.9)
  arrow((s6x, s6y + 37), (s6x, s6y + 111), pen: 0.55pt, size: 2.9)
  arrow((s6x, s6y + 124), (s6x, s6y + 134), pen: 0.55pt, size: 2.9)
  _ch09-p4-round-poly((
    (s6x + 3, s6y + 124),
    (s6x + 3, s6y + 129),
    (s6x + 43, s6y + 129),
    (s6x + 43, s6y + 19),
    (s6x + 4, s6y + 19),
    (s6x + 4, s6y + 24),
  ), r: 5, pen: 0.55pt, size: 2.9)

  // 第 3 行：T_2(B_1, B_3) -> 自环 -> T_1(B_1) -> T_2(B_0, B_1) -> T_2(B_0, B_4) -> B_0
  let r3y = 324
  trans(56, r3y + 28, [$T_2 (B_1, B_3)$])

  let g7x = 106
  bnode(g7x, r3y + 6, "0")
  bnode(g7x, r3y + 28, "1")
  bnode(g7x, r3y + 50, "4")
  arrow((g7x - 2, r3y + 12), (g7x - 2, r3y + 22), pen: 0.55pt, size: 2.9)
  arrow((g7x, r3y + 34), (g7x, r3y + 44), pen: 0.55pt, size: 2.9)
  at(0, 0, curve(
    stroke: 0.55pt,
    curve.move((g7x + 4, r3y + 34).map(v => v * 1pt)),
    curve.cubic((g7x + 6, r3y + 49).map(v => v * 1pt), (g7x + 25, r3y + 47).map(v => v * 1pt), (g7x + 25, r3y + 28).map(v => v * 1pt)),
    curve.cubic((g7x + 25, r3y + 9).map(v => v * 1pt), (g7x + 4, r3y + 7).map(v => v * 1pt), (g7x + 4, r3y + 22).map(v => v * 1pt)),
  ))
  head((g7x + 4, r3y + 22), (0, 1), pen: 0.55pt, size: 2.9)

  trans(164, r3y + 28, [$T_1 (B_1)$])

  let g8x = 206
  bnode(g8x, r3y + 6, "0")
  bnode(g8x, r3y + 28, "1")
  bnode(g8x, r3y + 50, "4")
  arrow((g8x, r3y + 12), (g8x, r3y + 22), pen: 0.55pt, size: 2.9)
  arrow((g8x, r3y + 34), (g8x, r3y + 44), pen: 0.55pt, size: 2.9)

  trans(256, r3y + 28, [$T_2 (B_0, B_1)$])

  let g9x = 298
  bnode(g9x, r3y + 17, "0")
  bnode(g9x, r3y + 39, "4")
  arrow((g9x, r3y + 23), (g9x, r3y + 33), pen: 0.55pt, size: 2.9)

  trans(346, r3y + 28, [$T_2 (B_0, B_4)$])
  bnode(390, r3y + 28, "0")

  label(217, 396, _ch09-p4-zh[(a) 图 9.4 中的示例 CFG])

  // ===== (b) 一个不可约图 =====
  let by = 424
  let draw-irred-edges(gx) = {
    let b2 = (gx - 32, by + 56)
    let b3 = (gx, by + 56)
    let b4 = (gx + 32, by + 56)
    bnode(b2.at(0), b2.at(1), "2")
    bnode(b3.at(0), b3.at(1), "3")
    bnode(b4.at(0), b4.at(1), "4")
    arrow((gx - 24, by + 54), (gx - 8, by + 54), pen: 0.55pt, size: 2.8)
    arrow((gx - 8, by + 58), (gx - 24, by + 58), pen: 0.55pt, size: 2.8)
    arrow((gx + 24, by + 54), (gx + 8, by + 54), pen: 0.55pt, size: 2.8)
    arrow((gx + 8, by + 58), (gx + 24, by + 58), pen: 0.55pt, size: 2.8)
  }

  // 原不可约图
  let ix1 = 77
  bnode(ix1, by + 8, "0")
  bnode(ix1 - 32, by + 32, "1")
  bnode(ix1 + 16, by + 32, "5")
  arrow((ix1, by + 8), (ix1 - 32, by + 32), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix1, by + 8), (ix1 + 16, by + 32), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix1 - 32, by + 32), (ix1 - 32, by + 56), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix1 + 16, by + 32), (ix1, by + 56), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix1 + 16, by + 32), (ix1 + 32, by + 56), gap: 7.5, pen: 0.55pt, size: 2.9)
  draw-irred-edges(ix1)

  trans(147, by + 34, [$T_2 (B_0, B_1)$])

  // T_2(B_0, B_1) 后
  let ix2 = 217
  bnode(ix2, by + 8, "0")
  bnode(ix2 + 16, by + 32, "5")
  arrow((ix2, by + 8), (ix2 - 32, by + 56), gap: 8, pen: 0.55pt, size: 2.9)
  arrow((ix2, by + 8), (ix2 + 16, by + 32), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix2 + 16, by + 32), (ix2, by + 56), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix2 + 16, by + 32), (ix2 + 32, by + 56), gap: 7.5, pen: 0.55pt, size: 2.9)
  draw-irred-edges(ix2)

  trans(287, by + 34, [$T_2 (B_0, B_5)$])

  // T_2(B_0, B_5) 后
  let ix3 = 357
  bnode(ix3, by + 8, "0")
  arrow((ix3, by + 8), (ix3 - 32, by + 56), gap: 8, pen: 0.55pt, size: 2.9)
  arrow((ix3, by + 8), (ix3, by + 56), gap: 7.5, pen: 0.55pt, size: 2.9)
  arrow((ix3, by + 8), (ix3 + 32, by + 56), gap: 8, pen: 0.55pt, size: 2.9)
  draw-irred-edges(ix3)

  label(217, 508, _ch09-p4-zh[(b) 一个不可约图])
})

// ---------------------------------------------------------------------------
// 9.5.1 节边注图：节点分裂后的不可约图（PDF p. 533 / 原书 p. 507）
// ---------------------------------------------------------------------------
#let ch09-p4-mfig-node-split = diagram(154, 126, width: 46%, {
  let lbl(x, y, s) = label(x, y, text(size: 8.2pt, s))

  let b0 = (68, 12)
  let b1 = (36, 42)
  let b5 = (98, 42)
  let b2 = (36, 74)
  let b3 = (78, 74)
  let b4 = (118, 74)
  let b2p = (55, 110)
  let b4p = (101, 110)

  lbl(b0.at(0), b0.at(1), [$B_0$])
  lbl(b1.at(0), b1.at(1), [$B_1$])
  lbl(b5.at(0), b5.at(1), [$B_5$])
  lbl(b2.at(0), b2.at(1), [$B_2$])
  lbl(b3.at(0), b3.at(1), [$B_3$])
  lbl(b4.at(0), b4.at(1), [$B_4$])
  lbl(b2p.at(0), b2p.at(1), [$B_(2')$])
  lbl(b4p.at(0), b4p.at(1), [$B_(4')$])

  arrow(b0, b1, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b0, b5, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b4, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.3)
  arrow(b4, b3, gap: 9.5, pen: 0.6pt, size: 3.3)

  // B_3 <-> B_{2'}
  arrow((b3.at(0) - 2.3, b3.at(1) - 1.4), (b2p.at(0) - 2.3, b2p.at(1) - 1.4), gap: 9.5, pen: 0.6pt, size: 3.2)
  arrow((b2p.at(0) + 2.3, b2p.at(1) + 1.4), (b3.at(0) + 2.3, b3.at(1) + 1.4), gap: 9.5, pen: 0.6pt, size: 3.2)

  // B_3 <-> B_{4'}
  arrow((b3.at(0) - 2.3, b3.at(1) + 1.4), (b4p.at(0) - 2.3, b4p.at(1) + 1.4), gap: 9.5, pen: 0.6pt, size: 3.2)
  arrow((b4p.at(0) + 2.3, b4p.at(1) - 1.4), (b3.at(0) + 2.3, b3.at(1) - 1.4), gap: 9.5, pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 9.5.2 节边注图：示例 CFG（PDF p. 534 / 原书 p. 508）
// ---------------------------------------------------------------------------
#let ch09-p4-mfig-example-cfg = diagram(134, 198, width: 38%, {
  let b0 = (44, 10)
  let b1 = (44, 39)
  let b2 = (16, 68)
  let b5 = (72, 68)
  let b6 = (48, 97)
  let b8 = (96, 97)
  let b7 = (72, 126)
  let b3 = (44, 160)
  let b4 = (44, 188)

  for (p, name) in (
    (b0, [$B_0$]), (b1, [$B_1$]), (b2, [$B_2$]), (b5, [$B_5$]),
    (b6, [$B_6$]), (b8, [$B_8$]), (b7, [$B_7$]), (b3, [$B_3$]), (b4, [$B_4$]),
  ) {
    label(p.at(0), p.at(1), _ch09-p4-lbl(name, size: 8.2pt))
  }

  arrow((42, 18), (42, 31), pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b1, b5, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b2, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b6, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b8, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b6, b7, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b8, b7, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b7, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow((44, 168), (44, 180), pen: 0.6pt, size: 3.3)

  _ch09-p4-round-poly((
    (48.5, 168),
    (48.5, 175),
    (121, 175),
    (121, 22),
    (48.5, 22),
    (48.5, 31),
  ), r: 6, pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 9.5.2 节边注图：示例的支配树（PDF p. 535 / 原书 p. 509）
// ---------------------------------------------------------------------------
#let ch09-p4-mfig-dom-tree = diagram(128, 174, width: 38%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.2pt)[$B_#idx$])

  let p0 = (48, 10)
  let p1 = (48, 36)
  let p2 = (18, 64)
  let p5 = (78, 64)
  let p6 = (52, 94)
  let p7 = (78, 94)
  let p8 = (104, 94)
  let p3 = (48, 136)
  let p4 = (48, 162)

  bnode(p0.at(0), p0.at(1), "0")
  bnode(p1.at(0), p1.at(1), "1")
  bnode(p2.at(0), p2.at(1), "2")
  bnode(p5.at(0), p5.at(1), "5")
  bnode(p6.at(0), p6.at(1), "6")
  bnode(p7.at(0), p7.at(1), "7")
  bnode(p8.at(0), p8.at(1), "8")
  bnode(p3.at(0), p3.at(1), "3")
  bnode(p4.at(0), p4.at(1), "4")

  arrow(p0, p1, gap: 8, pen: 0.6pt, size: 3.4)
  arrow(p1, p2, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p1, p5, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p5, p6, gap: 9, pen: 0.6pt, size: 3.4)
  arrow(p5, p7, gap: 8, pen: 0.6pt, size: 3.4)
  arrow(p5, p8, gap: 9, pen: 0.6pt, size: 3.4)
  curved-arrow(p1, p3, bend: -28, gap: 8.5, pen: 0.6pt)
  arrow(p3, p4, gap: 8, pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 图 9.27(a)：一个不可约图（PDF p. 536 / 原书 p. 510）
// ---------------------------------------------------------------------------
#let ch09-p4-fig-9-27-a = diagram(128, 86, width: 66%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.2pt)[$B_#idx$])
  let b0 = (60, 12)
  let b1 = (24, 42)
  let b5 = (80, 42)
  let b2 = (24, 72)
  let b3 = (60, 72)
  let b4 = (96, 72)

  bnode(b0.at(0), b0.at(1), "0")
  bnode(b1.at(0), b1.at(1), "1")
  bnode(b5.at(0), b5.at(1), "5")
  bnode(b2.at(0), b2.at(1), "2")
  bnode(b3.at(0), b3.at(1), "3")
  bnode(b4.at(0), b4.at(1), "4")

  arrow(b0, b1, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b0, b5, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b5, b3, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b5, b4, gap: 9, pen: 0.6pt, size: 3.3)

  arrow((33, 69.5), (51, 69.5), pen: 0.6pt, size: 3.2)
  arrow((51, 74.5), (33, 74.5), pen: 0.6pt, size: 3.2)
  arrow((87, 69.5), (69, 69.5), pen: 0.6pt, size: 3.2)
  arrow((69, 74.5), (87, 74.5), pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 习题 3(a)：多重循环 CFG（PDF p. 539 / 原书 p. 513）
// ---------------------------------------------------------------------------
#let ch09-p4-ex-9-3-a = diagram(154, 168, width: 82%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.2pt)[$B_#idx$])
  let b0 = (56, 12)
  let b1 = (24, 38)
  let b2 = (24, 66)
  let b3 = (24, 94)
  let b4 = (24, 122)
  let b6 = (86, 38)
  let b7 = (64, 66)
  let b10 = (108, 66)
  let b8 = (86, 94)
  let b9 = (86, 122)
  let b5 = (56, 152)

  for (p, idx) in (
    (b0, "0"), (b1, "1"), (b2, "2"), (b3, "3"), (b4, "4"),
    (b6, "6"), (b7, "7"), (b10, "10"), (b8, "8"), (b9, "9"), (b5, "5"),
  ) {
    bnode(p.at(0), p.at(1), idx)
  }

  arrow(b0, b1, gap: 8.5, pen: 0.6pt, size: 3.2)
  arrow((62, 18), (82, 31), pen: 0.6pt, size: 3.2)
  arrow((21.5, 46), (21.5, 58), pen: 0.6pt, size: 3.2)
  arrow(b2, b3, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b3, b4, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b4, b5, gap: 8.5, pen: 0.6pt, size: 3.2)
  arrow(b6, b7, gap: 8.5, pen: 0.6pt, size: 3.2)
  arrow(b6, b10, gap: 9, pen: 0.6pt, size: 3.2)
  arrow(b7, b8, gap: 8.5, pen: 0.6pt, size: 3.2)
  arrow(b10, b8, gap: 9, pen: 0.6pt, size: 3.2)
  arrow(b8, b9, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b9, b5, gap: 8.5, pen: 0.6pt, size: 3.2)

  // 回边 B_3 -> B_2
  _ch09-p4-round-poly((
    (24, 107),
    (44, 107),
    (44, 51),
    (27.5, 51),
    (27.5, 58),
  ), r: 5, pen: 0.6pt, size: 3.2)

  // 回边 B_8 -> B_6
  _ch09-p4-round-poly((
    (86, 107),
    (134, 107),
    (134, 21),
    (89.5, 21),
    (89.5, 30),
  ), r: 5, pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 习题 3(b)：加倍的循环体 CFG（PDF p. 539 / 原书 p. 513）
// ---------------------------------------------------------------------------
#let ch09-p4-ex-9-3-b = diagram(154, 168, width: 82%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.2pt)[$B_#idx$])
  let b0 = (77, 12)
  let b1 = (77, 38)
  let b2 = (77, 64)
  let b3 = (56, 94)
  let b4 = (56, 124)
  let b5 = (56, 154)
  let b6 = (98, 94)
  let b7 = (98, 124)
  let b8 = (98, 154)

  for (p, idx) in (
    (b0, "0"), (b1, "1"), (b2, "2"), (b3, "3"), (b4, "4"),
    (b5, "5"), (b6, "6"), (b7, "7"), (b8, "8"),
  ) {
    bnode(p.at(0), p.at(1), idx)
  }

  arrow(b0, b1, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b1, b2, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b2, b3, gap: 8.5, pen: 0.6pt, size: 3.2)
  arrow(b2, b6, gap: 8.5, pen: 0.6pt, size: 3.2)
  arrow(b3, b4, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b4, b5, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b6, b7, gap: 8, pen: 0.6pt, size: 3.2)
  arrow(b7, b8, gap: 8, pen: 0.6pt, size: 3.2)

  // 左侧回弧：B_3 -> B_2, B_4 -> B_3, B_5 -> B_4
  let to-pt(p) = p.map(v => v * 1pt)
  let left-arc(x1, y1, x2, y2, cx) = {
    at(0, 0, curve(
      stroke: 0.6pt,
      curve.move(to-pt((x1, y1))),
      curve.cubic(to-pt((cx, y1)), to-pt((cx, y2)), to-pt((x2, y2))),
    ))
    head((x2, y2), (1, 0), pen: 0.6pt, size: 3.2)
  }
  let right-arc(x1, y1, x2, y2, cx) = {
    at(0, 0, curve(
      stroke: 0.6pt,
      curve.move(to-pt((x1, y1))),
      curve.cubic(to-pt((cx, y1)), to-pt((cx, y2)), to-pt((x2, y2))),
    ))
    head((x2, y2), (-1, 0), pen: 0.6pt, size: 3.2)
  }

  left-arc(48, 96, 68, 64, 24)
  left-arc(48, 126, 48, 92, 26)
  left-arc(48, 154, 48, 122, 26)

  right-arc(106, 96, 86, 64, 130)
  right-arc(106, 126, 106, 92, 128)
  right-arc(106, 154, 106, 122, 128)
})

// ---------------------------------------------------------------------------
// 图 9.28：习题 4 的控制流图（PDF p. 540 / 原书 p. 514）
// ---------------------------------------------------------------------------
#let ch09-p4-fig-9-28 = diagram(448, 218, width: 96%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.0pt)[$B_#idx$])
  let plbl(x, y, s) = label(x, y, text(size: 8.2pt, s))

  // ===== (a) =====
  plbl(14, 14, [(a)])
  let a0 = (78, 14)
  let a1 = (58, 36)
  let a2 = (78, 58)
  let a3 = (78, 82)
  let a4 = (58, 106)
  let a9 = (98, 106)
  let a5 = (78, 130)
  let a6 = (78, 154)
  let a7 = (58, 180)
  let a8 = (98, 180)

  for (p, idx) in (
    (a0, "0"), (a1, "1"), (a2, "2"), (a3, "3"), (a4, "4"),
    (a9, "9"), (a5, "5"), (a6, "6"), (a7, "7"), (a8, "8"),
  ) {
    bnode(p.at(0), p.at(1), idx)
  }

  arrow(a0, a1, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a0, a2, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a1, a2, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a2, a3, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a3, a4, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a3, a9, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a4, a5, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a9, a5, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a5, a6, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a6, a7, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a6, a8, gap: 8, pen: 0.58pt, size: 3.1)

  _ch09-p4-round-poly((
    (58, 188), (58, 204), (30, 204), (30, 14), (68, 14),
  ), r: 6, pen: 0.58pt, size: 3.1)
  _ch09-p4-round-poly((
    (78, 162), (78, 204), (126, 204), (126, 14), (88, 14),
  ), r: 6, pen: 0.58pt, size: 3.1)

  // ===== (b) =====
  plbl(164, 14, [(b)])
  let b0 = (208, 14)
  let b1 = (184, 42)
  let b6 = (208, 42)
  let b7 = (208, 70)
  let b2 = (184, 98)
  let b8 = (232, 98)
  let b3 = (184, 128)
  let b4 = (208, 156)
  let b5 = (208, 184)

  for (p, idx) in (
    (b0, "0"), (b1, "1"), (b6, "6"), (b7, "7"),
    (b2, "2"), (b8, "8"), (b3, "3"), (b4, "4"), (b5, "5"),
  ) {
    bnode(p.at(0), p.at(1), idx)
  }

  arrow(b0, b1, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b0, b6, gap: 8, pen: 0.58pt, size: 3.1)
  curved-arrow(b0, b8, bend: -18, gap: 8.5, pen: 0.58pt)
  arrow(b1, b2, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b6, b7, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b7, b2, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b7, b8, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b2, b3, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b3, b4, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b8, b4, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b4, b5, gap: 8, pen: 0.58pt, size: 3.1)

  // ===== (c) =====
  plbl(274, 14, [(c)])
  let c0 = (356, 14)
  let c1 = (356, 42)
  let c2 = (322, 70)
  let c8 = (390, 70)
  let c3 = (302, 98)
  let c7 = (342, 98)
  let c9 = (370, 98)
  let c11 = (410, 98)
  let c4 = (322, 126)
  let c10 = (390, 126)
  let c5 = (356, 156)
  let c6 = (356, 184)

  for (p, idx) in (
    (c0, "0"), (c1, "1"), (c2, "2"), (c8, "8"),
    (c3, "3"), (c7, "7"), (c9, "9"), (c11, "11"),
    (c4, "4"), (c10, "10"), (c5, "5"), (c6, "6"),
  ) {
    bnode(p.at(0), p.at(1), idx)
  }

  arrow((353.5, 22), (353.5, 34), pen: 0.58pt, size: 3.1)
  arrow((349, 47), (325, 63), pen: 0.58pt, size: 3.1)
  arrow(c1, c8, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(c2, c3, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(c2, c7, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(c3, c4, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(c7, c4, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(c8, c9, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(c8, c11, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(c9, c10, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(c11, c10, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(c4, c5, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(c10, c5, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(c5, c6, gap: 8, pen: 0.58pt, size: 3.1)

  // 回边 B_4 -> B_2
  _ch09-p4-round-poly((
    (322, 134), (322, 145), (282, 145), (282, 54), (325, 54), (325, 62),
  ), r: 5, pen: 0.58pt, size: 3.1)

  // 回边 B_5 -> B_1
  _ch09-p4-round-poly((
    (363, 162), (363, 172), (434, 172), (434, 26), (359.5, 26), (359.5, 34),
  ), r: 6, pen: 0.58pt, size: 3.1)
})

// ---------------------------------------------------------------------------
// 习题 5：待转换为 SSA 形式的 CFG（PDF p. 540 / 原书 p. 514）
// ---------------------------------------------------------------------------
#let ch09-p4-ex-9-5 = diagram(294, 296, width: 72%, {
  let code-box(x, y, w, h, idx, lines) = {
    at(x - 24, y + 3, box(width: 20pt, align(right, text(size: 8.2pt)[$B_#idx:$])))
    at(x, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.65pt + black,
      radius: 4.5pt,
      inset: (x: 5pt, y: 3pt),
      align(left + horizon, {
        set par(leading: 0.35em, spacing: 0.3em)
        for (i, ln) in lines.enumerate() {
          if i > 0 { linebreak() }
          _ch09-p4-tm(ln)
        }
      }),
    ))
  }

  // B_0..B_6
  code-box(90, 22, 74, 42, "0", ("a = k + 2", "c = d - b", "d = a + b"))
  code-box(40, 84, 76, 42, "1", ("f = b - d", "k = d >> 2", "e = c + a"))
  code-box(148, 84, 76, 42, "3", ("f = i - d", "e = k >> 2", "b = a + f"))
  code-box(94, 144, 70, 30, "4", ("d = b * 2", "g = 2 * 2"))
  code-box(198, 149, 68, 20, "6", ("d = b + 1",))
  code-box(146, 192, 70, 30, "5", ("i = i + 1", "c = d >> 4"))
  code-box(90, 240, 74, 42, "2", ("k = a - e", "f = e + k", "d = c + b"))

  // 入口与出口箭头
  arrow((122, 4), (122, 22), pen: 0.6pt, size: 3.3)
  arrow((122, 282), (122, 294), pen: 0.6pt, size: 3.3)

  // 控制流边
  arrow((108, 64), (88, 84), pen: 0.6pt, size: 3.3)
  arrow((146, 64), (166, 84), pen: 0.6pt, size: 3.3)

  // B_1 -> B_2 弧线
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((68, 126))),
    curve.quad(to-pt((72, 192)), to-pt((112, 240))),
  ))
  head((112, 240), direction((72, 192), (112, 240)), pen: 0.6pt, size: 3.3)

  arrow((166, 126), (146, 144), pen: 0.6pt, size: 3.3)
  arrow((206, 126), (222, 149), pen: 0.6pt, size: 3.3)
  arrow((142, 174), (158, 192), pen: 0.6pt, size: 3.3)
  arrow((222, 169), (200, 192), pen: 0.6pt, size: 3.3)
  arrow((168, 222), (150, 240), pen: 0.6pt, size: 3.3)

  // 回边 B_2 -> B_0
  _ch09-p4-round-poly((
    (136, 282), (136, 290), (280, 290), (280, 11), (136, 11), (136, 22),
  ), r: 7, pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 图 9.29：习题 10 的控制流图（PDF p. 541 / 原书 p. 515）
// ---------------------------------------------------------------------------
#let ch09-p4-fig-9-29 = diagram(452, 146, width: 96%, {
  let bnode(x, y, idx) = label(x, y, text(size: 8.0pt)[$B_#idx$])
  let plbl(x, y, s) = label(x, y, text(size: 8.2pt, s))

  // ===== (a) =====
  plbl(10, 16, [(a)])
  let a0 = (64, 16)
  let a1 = (44, 46)
  let a4 = (84, 46)
  let a2 = (44, 78)
  let a3 = (84, 78)
  for (p, idx) in ((a0, "0"), (a1, "1"), (a4, "4"), (a2, "2"), (a3, "3")) {
    bnode(p.at(0), p.at(1), idx)
  }
  arrow(a0, a1, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a0, a4, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a1, a2, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(a1, a3, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(a4, a2, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(a4, a3, gap: 8, pen: 0.58pt, size: 3.1)
  _ch09-p4-round-poly(((44, 86), (44, 97), (26, 97), (26, 16), (54, 16)), r: 5, pen: 0.58pt, size: 3.1)
  _ch09-p4-round-poly(((84, 86), (84, 97), (102, 97), (102, 16), (74, 16)), r: 5, pen: 0.58pt, size: 3.1)

  // ===== (b) =====
  plbl(122, 16, [(b)])
  let b0 = (174, 16)
  let b1 = (154, 46)
  let b4 = (194, 46)
  let b2 = (154, 78)
  let b3 = (194, 78)
  for (p, idx) in ((b0, "0"), (b1, "1"), (b4, "4"), (b2, "2"), (b3, "3")) {
    bnode(p.at(0), p.at(1), idx)
  }
  arrow((169, 22), (157, 38), pen: 0.58pt, size: 3.1)
  arrow((179, 22), (191, 38), pen: 0.58pt, size: 3.1)
  arrow(b1, b2, gap: 8, pen: 0.58pt, size: 3.1)
  arrow(b1, b3, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(b4, b2, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(b4, b3, gap: 8, pen: 0.58pt, size: 3.1)
  _ch09-p4-round-poly(((154, 86), (154, 97), (138, 97), (138, 28), (151, 28), (151, 38)), r: 5, pen: 0.58pt, size: 3.1)
  _ch09-p4-round-poly(((194, 86), (194, 97), (210, 97), (210, 28), (197, 28), (197, 38)), r: 5, pen: 0.58pt, size: 3.1)

  // ===== (c) =====
  plbl(236, 16, [(c)])
  let c0 = (282, 16)
  let c1 = (282, 44)
  let c2 = (282, 72)
  let c3 = (282, 100)
  let c4 = (282, 128)
  for (p, idx) in ((c0, "0"), (c1, "1"), (c2, "2"), (c3, "3"), (c4, "4")) {
    bnode(p.at(0), p.at(1), idx)
  }
  arrow(c0, c1, gap: 7.5, pen: 0.58pt, size: 3.1)
  arrow(c1, c2, gap: 7.5, pen: 0.58pt, size: 3.1)
  arrow(c2, c3, gap: 7.5, pen: 0.58pt, size: 3.1)
  arrow(c3, c4, gap: 7.5, pen: 0.58pt, size: 3.1)

  // 左侧回边 B_2 -> B_0
  curved-arrow((274, 70), (274, 18), bend: -20, pen: 0.58pt)
  // 右侧回边 B_3 -> B_1, B_4 -> B_1, B_4 -> B_0
  curved-arrow((290, 98), (291, 46), bend: 16, pen: 0.58pt)
  curved-arrow((290, 126), (292, 48), bend: 26, pen: 0.58pt)
  curved-arrow((290, 129), (291, 18), bend: 38, pen: 0.58pt)

  // ===== (d) =====
  plbl(348, 16, [(d)])
  let d0 = (392, 16)
  let d1 = (372, 46)
  let d4 = (412, 46)
  let d2 = (392, 78)
  let d3 = (392, 106)
  for (p, idx) in ((d0, "0"), (d1, "1"), (d4, "4"), (d2, "2"), (d3, "3")) {
    bnode(p.at(0), p.at(1), idx)
  }
  arrow(d0, d1, gap: 8, pen: 0.58pt, size: 3.1)
  arrow((397, 22), (409, 38), pen: 0.58pt, size: 3.1)
  arrow(d1, d2, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(d4, d2, gap: 8.5, pen: 0.58pt, size: 3.1)
  arrow(d2, d3, gap: 8, pen: 0.58pt, size: 3.1)
  _ch09-p4-round-poly(((392, 114), (392, 125), (432, 125), (432, 28), (415, 28), (415, 38)), r: 5, pen: 0.58pt, size: 3.1)
})
