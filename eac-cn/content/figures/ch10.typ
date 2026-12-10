#import "drawing.typ": *

// 第 10 章第 1 部分（10.1–10.3 节，PDF pp. 543–564 / 原书 pp. 517–538）矢量插图。

#let _ch10-p1-lbl(s) = text(size: 8.2pt, s)
#let _ch10-p1-zh(s) = text(font: "SimHei", size: 8.0pt, s)

// ---------------------------------------------------------------------------
// 10.1 节边注图：共享基础设施的多遍优化器结构（PDF p. 544 / 原书 p. 518）
// ---------------------------------------------------------------------------
#let ch10-p1-mfig-passes = diagram(176, 92, width: 64%, {
  let pass-box(x, body) = {
    at(x, 8, rect(width: 22pt, height: 46pt, radius: 3pt, stroke: 0.65pt, fill: white))
    label(x + 11, 31, rotate(-90deg, reflow: true, text(size: 8.0pt, body)))
    let mx = x + 11
    arrow((mx - 3.5, 67), (mx - 3.5, 54), pen: 0.55pt, size: 3.0)
    arrow((mx + 3.5, 54), (mx + 3.5, 67), pen: 0.55pt, size: 3.0)
  }

  pass-box(26, [遍 1])
  pass-box(62, [遍 2])
  pass-box(128, [遍 $n$])

  label(106, 31, text(size: 9pt)[$dots.h$])

  arrow((6, 31), (26, 31), pen: 0.65pt, size: 3.6)
  arrow((48, 31), (62, 31), pen: 0.65pt, size: 3.6)
  arrow((84, 31), (96, 31), pen: 0.65pt, size: 3.6)
  arrow((116, 31), (128, 31), pen: 0.65pt, size: 3.6)
  arrow((150, 31), (170, 31), pen: 0.65pt, size: 3.6)

  at(26, 67, rect(
    width: 124pt,
    height: 17pt,
    radius: 3pt,
    stroke: 0.65pt,
    fill: white,
    align(center + horizon, _ch10-p1-zh("基础设施")),
  ))
})

// ---------------------------------------------------------------------------
// 10.2.2 节边注图 1：折叠冗余分支（PDF p. 551 / 原书 p. 525）
// ---------------------------------------------------------------------------
#let ch10-p1-mfig-fold-branch = diagram(148, 72, width: 48%, {
  // 变换前
  arrow((34, 2), (34, 14), pen: 0.6pt, size: 3.2)
  label(34, 21, _ch10-p1-lbl([$B_i$]))
  label(34, 62, _ch10-p1-lbl([$B_j$]))
  curved-arrow((29, 27), (29, 55), bend: 13, pen: 0.6pt)
  curved-arrow((39, 27), (39, 55), bend: -13, pen: 0.6pt)

  label(74, 41, text(size: 10pt)[$std.sym.arrow.r.double$])

  // 变换后
  arrow((114, 2), (114, 14), pen: 0.6pt, size: 3.2)
  label(114, 21, _ch10-p1-lbl([$B_i$]))
  arrow((114, 28), (114, 55), pen: 0.6pt, size: 3.2)
  label(114, 62, _ch10-p1-lbl([$B_j$]))
})

// ---------------------------------------------------------------------------
// 10.2.2 节边注图 2：移除空基本块（PDF p. 551 / 原书 p. 525）
// ---------------------------------------------------------------------------
#let ch10-p1-mfig-remove-empty = diagram(172, 74, width: 54%, {
  // 变换前
  arrow((18, 6), (31, 21), pen: 0.6pt, size: 3.2)
  arrow((54, 6), (41, 21), pen: 0.6pt, size: 3.2)
  label(36, 28, _ch10-p1-lbl([$B_i$]))
  arrow((36, 36), (36, 56), pen: 0.6pt, size: 3.2)
  arrow((64, 38), (44, 58), pen: 0.6pt, size: 3.2)
  label(36, 64, _ch10-p1-lbl([$B_j$]))

  label(86, 40, text(size: 10pt)[$std.sym.arrow.r.double$])

  // 变换后
  arrow((110, 6), (125, 55), pen: 0.6pt, size: 3.2)
  arrow((146, 6), (131, 55), pen: 0.6pt, size: 3.2)
  arrow((158, 38), (138, 58), pen: 0.6pt, size: 3.2)
  label(129, 64, _ch10-p1-lbl([$B_j$]))
})

// ---------------------------------------------------------------------------
// 10.2.2 节边注图 3：合并基本块（PDF p. 551 / 原书 p. 525）
// ---------------------------------------------------------------------------
#let ch10-p1-mfig-combine-blocks = diagram(148, 72, width: 48%, {
  // 变换前
  arrow((34, 2), (34, 14), pen: 0.6pt, size: 3.2)
  label(34, 21, _ch10-p1-lbl([$B_i$]))
  arrow((34, 28), (34, 55), pen: 0.6pt, size: 3.2)
  label(34, 62, _ch10-p1-lbl([$B_j$]))

  label(74, 41, text(size: 10pt)[$std.sym.arrow.r.double$])

  // 变换后
  arrow((114, 2), (114, 21), pen: 0.6pt, size: 3.2)
  at(101, 22, rect(
    width: 26pt,
    height: 36pt,
    stroke: (thickness: 0.6pt, dash: (2pt, 1.5pt)),
    fill: none,
  ))
  label(114, 32, _ch10-p1-lbl([$B_i$]))
  label(114, 48, _ch10-p1-lbl([$B_j$]))
})

// ---------------------------------------------------------------------------
// 10.2.2 节边注图 4：提升分支（PDF p. 551 / 原书 p. 525）
// ---------------------------------------------------------------------------
#let ch10-p1-mfig-hoist-branch = diagram(172, 84, width: 54%, {
  // 变换前
  arrow((36, 2), (36, 14), pen: 0.6pt, size: 3.2)
  label(36, 21, _ch10-p1-lbl([$B_i$]))
  arrow((36, 28), (36, 46), pen: 0.6pt, size: 3.2)
  arrow((62, 28), (43, 47), pen: 0.6pt, size: 3.2)
  label(36, 54, _ch10-p1-lbl([$B_j$]))
  arrow((31, 61), (18, 79), pen: 0.6pt, size: 3.2)
  arrow((41, 61), (54, 79), pen: 0.6pt, size: 3.2)

  label(86, 44, text(size: 10pt)[$std.sym.arrow.r.double$])

  // 变换后
  arrow((132, 2), (132, 14), pen: 0.6pt, size: 3.2)
  label(132, 21, _ch10-p1-lbl([$B_i$]))
  arrow((126, 26), (110, 79), pen: 0.6pt, size: 3.2)
  arrow((138, 26), (154, 79), pen: 0.6pt, size: 3.2)
  arrow((158, 28), (139, 47), pen: 0.6pt, size: 3.2)
  label(132, 54, _ch10-p1-lbl([$B_j$]))
  arrow((127, 61), (114, 79), pen: 0.6pt, size: 3.2)
  arrow((137, 61), (150, 79), pen: 0.6pt, size: 3.2)
})

// ---------------------------------------------------------------------------
// 10.2.2 节边注图：合作消除空循环的四步演进（PDF p. 553 / 原书 p. 527）
// ---------------------------------------------------------------------------
#let ch10-p1-mfig-empty-loop = diagram(384, 118, width: 96%, {
  let to-pt(p) = p.map(v => v * 1pt)

  let base-edges(cx, with-b2: true) = {
    arrow((cx, 2), (cx, 12), pen: 0.6pt, size: 3.2)
    label(cx, 19, _ch10-p1-lbl([$B_1$]))
    label(cx, 83, _ch10-p1-lbl([$B_3$]))
    arrow((cx, 90), (cx, 101), pen: 0.6pt, size: 3.2)
    if with-b2 {
      label(cx, 51, _ch10-p1-lbl([$B_2$]))
      arrow((cx, 26), (cx, 43), pen: 0.6pt, size: 3.2)
      arrow((cx, 58), (cx, 75), pen: 0.6pt, size: 3.2)
    }
  }

  // (1) 原始 CFG
  let x1 = 44
  base-edges(x1)
  curved-arrow((x1 - 7, 23), (x1 - 7, 79), bend: 14, pen: 0.6pt)
  // B_2 右侧自环
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((x1 + 5, 57))),
    curve.cubic(to-pt((x1 + 26, 70)), to-pt((x1 + 26, 32)), to-pt((x1 + 7, 45))),
  ))
  head((x1 + 7, 45), (-1, 0.45), pen: 0.6pt, size: 3.4)
  label(x1, 111, _ch10-p1-zh("原始 CFG"))

  // (2) 经 Dead 处理后
  let x2 = 140
  base-edges(x2)
  curved-arrow((x2 - 7, 23), (x2 - 7, 79), bend: 14, pen: 0.6pt)
  label(x2, 111, _ch10-p1-zh([经 #emph[Dead] 处理后]))

  // (3) 移除 B_2
  let x3 = 236
  base-edges(x3, with-b2: false)
  arrow((x3, 26), (x3, 75), pen: 0.6pt, size: 3.2)
  curved-arrow((x3 - 7, 23), (x3 - 7, 79), bend: 14, pen: 0.6pt)
  label(x3, 111, _ch10-p1-zh([移除 $B_2$]))

  // (4) 折叠分支
  let x4 = 336
  base-edges(x4, with-b2: false)
  arrow((x4, 26), (x4, 75), pen: 0.6pt, size: 3.2)
  label(x4, 111, _ch10-p1-zh("折叠分支"))
})

// ---------------------------------------------------------------------------
// 图 10.3：将部分冗余转换为冗余（PDF p. 556 / 原书 p. 530）
// ---------------------------------------------------------------------------
#let ch10-p1-fig-10-3 = diagram(436, 214, width: 96%, {
  let code(x, y, body) = label(x, y, text(size: 8.2pt, body))
  let to-pt(p) = p.map(v => v * 1pt)

  // ===== (a) 部分冗余（菱形分支汇合） =====
  code(54, 18, [$b std.sym.arrow.l b + 1$])
  code(150, 18, [$a std.sym.arrow.l b times c$])
  code(102, 66, [$a std.sym.arrow.l b times c$])
  arrow((66, 27), (94, 56), pen: 0.6pt, size: 3.5)
  arrow((138, 27), (110, 56), pen: 0.6pt, size: 3.5)
  label(102, 88, _ch10-p1-zh("(a) 部分冗余"))

  label(218, 42, text(size: 11pt)[$std.sym.arrow.r.double$])

  // ===== (b) 冗余 =====
  code(286, 12, [$b std.sym.arrow.l b + 1$])
  code(286, 25, [$dots.h quad b times c$])
  code(382, 18, [$a std.sym.arrow.l b times c$])
  code(334, 66, [$a std.sym.arrow.l b times c$])
  arrow((298, 33), (326, 56), pen: 0.6pt, size: 3.5)
  arrow((370, 27), (342, 56), pen: 0.6pt, size: 3.5)
  label(334, 88, _ch10-p1-zh("(b) 冗余"))

  // ===== (c) 部分冗余（循环） =====
  code(102, 118, [$b std.sym.arrow.l b + 1$])
  code(102, 160, [$a std.sym.arrow.l b times c$])
  arrow((97, 126), (97, 150), pen: 0.6pt, size: 3.4)
  arrow((97, 168), (97, 190), pen: 0.6pt, size: 3.4)
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((107, 168))),
    curve.line(to-pt((107, 173))),
    curve.quad(to-pt((107, 180)), to-pt((116, 180))),
    curve.line(to-pt((130, 180))),
    curve.quad(to-pt((139, 180)), to-pt((139, 171))),
    curve.line(to-pt((139, 148))),
    curve.quad(to-pt((139, 140)), to-pt((130, 140))),
    curve.line(to-pt((114, 140))),
    curve.quad(to-pt((107, 140)), to-pt((107, 146))),
    curve.line(to-pt((107, 150))),
  ))
  head((107, 150), (0, 1), pen: 0.6pt, size: 3.4)
  label(102, 202, _ch10-p1-zh("(c) 部分冗余"))

  label(218, 146, text(size: 11pt)[$std.sym.arrow.r.double$])

  // ===== (d) 冗余（循环） =====
  code(334, 111, [$b std.sym.arrow.l b + 1$])
  code(334, 124, [$dots.h quad b times c$])
  code(334, 160, [$a std.sym.arrow.l b times c$])
  arrow((329, 131), (329, 150), pen: 0.6pt, size: 3.4)
  arrow((329, 168), (329, 190), pen: 0.6pt, size: 3.4)
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((339, 168))),
    curve.line(to-pt((339, 173))),
    curve.quad(to-pt((339, 180)), to-pt((348, 180))),
    curve.line(to-pt((362, 180))),
    curve.quad(to-pt((371, 180)), to-pt((371, 171))),
    curve.line(to-pt((371, 148))),
    curve.quad(to-pt((371, 140)), to-pt((362, 140))),
    curve.line(to-pt((346, 140))),
    curve.quad(to-pt((339, 140)), to-pt((339, 146))),
    curve.line(to-pt((339, 150))),
  ))
  head((339, 150), (0, 1), pen: 0.6pt, size: 3.4)
  label(334, 202, _ch10-p1-zh("(d) 冗余"))
})

// ---------------------------------------------------------------------------
// 图 10.4(c)：示例循环的控制流图（PDF p. 557 / 原书 p. 531）
// ---------------------------------------------------------------------------
#let ch10-p1-fig-10-4-c = diagram(110, 124, width: 52%, {
  let to-pt(p) = p.map(v => v * 1pt)
  arrow((55, 2), (55, 14), pen: 0.6pt, size: 3.3)
  label(55, 22, _ch10-p1-lbl([$B_1$]))
  label(55, 62, _ch10-p1-lbl([$B_2$]))
  label(55, 102, _ch10-p1-lbl([$B_3$]))
  arrow((55, 110), (55, 121), pen: 0.6pt, size: 3.3)

  // B_1 -> B_2
  arrow((52, 30), (52, 54), pen: 0.6pt, size: 3.3)
  // B_2 -> B_3
  arrow((55, 70), (55, 94), pen: 0.6pt, size: 3.3)
  // B_1 -> B_3 左侧弧线
  curved-arrow((47, 26), (47, 98), bend: 18, pen: 0.6pt)

  // B_2 -> B_2 右侧回边
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((60, 68))),
    curve.quad(to-pt((60, 74)), to-pt((68, 74))),
    curve.line(to-pt((77, 74))),
    curve.quad(to-pt((85, 74)), to-pt((85, 65))),
    curve.line(to-pt((85, 53))),
    curve.quad(to-pt((85, 44)), to-pt((77, 44))),
    curve.line(to-pt((65, 44))),
    curve.quad(to-pt((58.5, 44)), to-pt((58.5, 50))),
    curve.line(to-pt((58.5, 54))),
  ))
  head((58.5, 54), (0, 1), pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 图 10.5(b)：惰性代码外提后的控制流图（PDF p. 563 / 原书 p. 537）
// ---------------------------------------------------------------------------
#let ch10-p1-fig-10-5-b = diagram(110, 152, width: 52%, {
  let to-pt(p) = p.map(v => v * 1pt)
  arrow((55, 2), (55, 13), pen: 0.6pt, size: 3.3)
  label(55, 21, _ch10-p1-lbl([$B_1$]))
  label(55, 53, _ch10-p1-lbl([$B_(2a)$]))
  label(55, 91, _ch10-p1-lbl([$B_2$]))
  label(55, 130, _ch10-p1-lbl([$B_3$]))
  arrow((55, 138), (55, 149), pen: 0.6pt, size: 3.3)

  // B_1 -> B_2a -> B_2 -> B_3
  arrow((55, 29), (55, 45), pen: 0.6pt, size: 3.3)
  arrow((52, 61), (52, 83), pen: 0.6pt, size: 3.3)
  arrow((55, 99), (55, 122), pen: 0.6pt, size: 3.3)

  // B_1 -> B_3 左侧弧线
  curved-arrow((47, 25), (47, 126), bend: 20, pen: 0.6pt)

  // B_2 -> B_2 右侧回边
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((60, 97))),
    curve.quad(to-pt((60, 103)), to-pt((68, 103))),
    curve.line(to-pt((77, 103))),
    curve.quad(to-pt((85, 103)), to-pt((85, 94))),
    curve.line(to-pt((85, 82))),
    curve.quad(to-pt((85, 73)), to-pt((77, 73))),
    curve.line(to-pt((65, 73))),
    curve.quad(to-pt((58.5, 73)), to-pt((58.5, 79))),
    curve.line(to-pt((58.5, 83))),
  ))
  head((58.5, 83), (0, 1), pen: 0.6pt, size: 3.3)
})

// 第 10 章第 2 部分（10.4–10.6 节与“SSA 图”旁白，PDF pp. 565–579 / 原书 pp. 539–553）矢量插图。

#let _ch10-p2-lbl(s) = text(size: 8.2pt, s)
#let _ch10-p2-mono(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)

// 圆角折线（可带可选终点箭头，内拐点用二次贝塞尔平滑圆角）。
#let _ch10-p2-round-poly(points, r: 7, dashed: false, pen: 0.6pt, size: 3.4, with-head: true) = {
  let n = points.len()
  if n < 2 { return }
  let to-pt(p) = p.map(v => v * 1pt)
  let st = if dashed { (thickness: pen, dash: "dashed") } else { pen }
  if n == 2 {
    if with-head {
      arrow(points.at(0), points.at(1), dashed: dashed, pen: pen, size: size)
    } else {
      segment(points.at(0), points.at(1), pen: st)
    }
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
    let rr = calc.min(r, l1 / 2.1, l2 / 2.1)
    let d1 = direction(p-prev, p-cur)
    let d2 = direction(p-cur, p-next)
    let q1 = offset(p-cur, d1, -rr)
    let q2 = offset(p-cur, d2, rr)
    elems.push(curve.line(to-pt(q1)))
    elems.push(curve.quad(to-pt(p-cur), to-pt(q2)))
  }
  elems.push(curve.line(to-pt(points.last())))
  at(0, 0, curve(stroke: st, ..elems))
  if with-head {
    head(points.at(n - 1), direction(points.at(n - 2), points.at(n - 1)), pen: pen, size: size)
  }
}

// ---------------------------------------------------------------------------
// 10.5.2 节边注图：CFG 片段（原书 p. 544 与 p. 547 复用）
// ---------------------------------------------------------------------------
#let ch10-p2-mfig-cfg-fragment = diagram(92, 122, width: 32%, {
  let b0 = (46, 10)
  let b1 = (46, 36)
  let b2 = (18, 64)
  let b4 = (74, 64)
  let b3 = (46, 92)

  for (p, name) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b2, [$B_2$]),
    (b4, [$B_4$]),
    (b3, [$B_3$]),
  ) {
    label(p.at(0), p.at(1), _ch10-p2-lbl(name))
  }

  arrow(b0, b1, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b1, b4, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b2, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow(b4, b3, gap: 8.5, pen: 0.6pt, size: 3.3)
  arrow((46, 100), (46, 116), pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 10.6.1 节边注图 1：用于超级块克隆的 CFG（PDF p. 574 / 原书 p. 548）
// ---------------------------------------------------------------------------
#let ch10-p2-mfig-superblock-before = diagram(142, 212, width: 48%, {
  let b0 = (48, 12)
  let b1 = (48, 42)
  let b2 = (18, 72)
  let b5 = (78, 72)
  let b6 = (50, 104)
  let b8 = (106, 104)
  let b7 = (78, 136)
  let b3 = (48, 170)
  let b4 = (48, 200)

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
    label(p.at(0), p.at(1), _ch10-p2-lbl(name))
  }

  // B_0 -> B_1（略偏左，与右侧回边进入 B_1 区分）
  arrow((44.5, 19), (44.5, 34), pen: 0.6pt, size: 3.3)
  arrow(b1, b2, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b1, b5, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b5, b6, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b5, b8, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b6, b7, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b8, b7, gap: 9, pen: 0.6pt, size: 3.3)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.3)
  arrow(b7, b3, gap: 9.5, pen: 0.6pt, size: 3.3)
  // B_3 -> B_4（略偏左）
  arrow((44.5, 178), (44.5, 192), pen: 0.6pt, size: 3.3)

  // 回边 B_3 -> B_1
  _ch10-p2-round-poly(
    ((51.5, 178), (51.5, 190), (128, 190), (128, 24), (51.5, 24), (51.5, 34)),
    r: 12,
    pen: 0.6pt,
    size: 3.3,
  )
})

// ---------------------------------------------------------------------------
// 10.6.1 节边注图 2：超级块克隆后的 CFG（PDF p. 575 / 原书 p. 549）
// ---------------------------------------------------------------------------
#let ch10-p2-mfig-superblock-after = diagram(196, 220, width: 62%, {
  let b0 = (78, 12)
  let b1 = (78, 46)

  // 左侧块 (B_2, B_{3a})
  label(48, 82, _ch10-p2-lbl([$B_2$]))
  label(48, 96, _ch10-p2-lbl([$B_(3a)$]))

  // 右侧中间 B_5
  let b5 = (108, 82)
  label(b5.at(0), b5.at(1), _ch10-p2-lbl([$B_5$]))

  // 右侧左分支 (B_6, B_{7a}, B_{3b})
  label(80, 118, _ch10-p2-lbl([$B_6$]))
  label(80, 132, _ch10-p2-lbl([$B_(7a)$]))
  label(80, 146, _ch10-p2-lbl([$B_(3b)$]))

  // 右侧右分支 (B_8, B_{7b}, B_{3c})
  label(138, 118, _ch10-p2-lbl([$B_8$]))
  label(138, 132, _ch10-p2-lbl([$B_(7b)$]))
  label(138, 146, _ch10-p2-lbl([$B_(3c)$]))

  // 顶部与底部节点
  label(b0.at(0), b0.at(1), _ch10-p2-lbl([$B_0$]))
  label(b1.at(0), b1.at(1), _ch10-p2-lbl([$B_1$]))
  let b4 = (75, 206)
  label(b4.at(0), b4.at(1), _ch10-p2-lbl([$B_4$]))

  // 正向控制流边
  arrow((78, 19), (78, 38), pen: 0.6pt, size: 3.3)
  arrow((72, 53), (54, 74), pen: 0.6pt, size: 3.3)
  arrow((84, 53), (102, 74), pen: 0.6pt, size: 3.3)
  arrow((102, 89), (86, 110), pen: 0.6pt, size: 3.3)
  arrow((114, 89), (132, 110), pen: 0.6pt, size: 3.3)

  // 通向 B_4 的退出边
  arrow((52, 104), (71, 197), pen: 0.6pt, size: 3.3)
  arrow((76, 155), (76, 197), pen: 0.6pt, size: 3.3)
  arrow((132, 154), (83, 198), pen: 0.6pt, size: 3.3)

  // 左侧回边：B_{3a} -> B_1
  _ch10-p2-round-poly(
    ((44, 104), (44, 122), (24, 122), (24, 26), (70, 26), (70, 38)),
    r: 10,
    pen: 0.6pt,
    size: 3.3,
  )
  head((24, 72), (0, -1), pen: 0.6pt, size: 3.3)

  // 右侧内层回边：B_{3c} -> B_1（与外层回边在顶部汇合）
  _ch10-p2-round-poly(
    ((142, 155), (142, 174), (162, 174), (162, 26), (86, 26), (86, 38)),
    r: 10,
    pen: 0.6pt,
    size: 3.3,
  )
  head((162, 96), (0, -1), pen: 0.6pt, size: 3.3)

  // 右侧外层回边：B_{3b} -> B_1（顶部段与内层回边汇入同一水平通道）
  _ch10-p2-round-poly(
    ((83, 155), (83, 187), (178, 187), (178, 26), (148, 26)),
    r: 12,
    pen: 0.6pt,
    with-head: false,
  )
  head((178, 96), (0, -1), pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 10.6.2 节边注图 1：原始调用图（PDF p. 576 / 原书 p. 550）
// ---------------------------------------------------------------------------
#let ch10-p2-mfig-callgraph-before = diagram(120, 90, width: 44%, {
  let m = (60, 12)
  let p0 = (24, 44)
  let p1 = (60, 44)
  let p2 = (96, 44)
  let p3 = (60, 76)

  label(m.at(0), m.at(1), _ch10-p2-mono("main"))
  label(p0.at(0), p0.at(1), _ch10-p2-lbl([$P_0$]))
  label(p1.at(0), p1.at(1), _ch10-p2-lbl([$P_1$]))
  label(p2.at(0), p2.at(1), _ch10-p2-lbl([$P_2$]))
  label(p3.at(0), p3.at(1), _ch10-p2-lbl([$P_3$]))

  arrow((51, 18), (30, 37), pen: 0.6pt, size: 3.3)
  arrow((60, 19), (60, 36), pen: 0.6pt, size: 3.3)
  arrow((69, 18), (90, 37), pen: 0.6pt, size: 3.3)
  arrow(p0, p3, gap: 9.5, pen: 0.6pt, size: 3.3)
  arrow(p1, p3, gap: 9.5, pen: 0.6pt, size: 3.3)
  arrow(p2, p3, gap: 9.5, pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 10.6.2 节边注图 2：克隆 P_3 之后（PDF p. 576 / 原书 p. 550）
// ---------------------------------------------------------------------------
#let ch10-p2-mfig-callgraph-after = diagram(120, 90, width: 44%, {
  let m = (60, 12)
  let p0 = (24, 44)
  let p1 = (60, 44)
  let p2 = (96, 44)
  let p3a = (42, 76)
  let p3b = (96, 76)

  label(m.at(0), m.at(1), _ch10-p2-mono("main"))
  label(p0.at(0), p0.at(1), _ch10-p2-lbl([$P_0$]))
  label(p1.at(0), p1.at(1), _ch10-p2-lbl([$P_1$]))
  label(p2.at(0), p2.at(1), _ch10-p2-lbl([$P_2$]))
  label(p3a.at(0), p3a.at(1), _ch10-p2-lbl([$P_(3a)$]))
  label(p3b.at(0), p3b.at(1), _ch10-p2-lbl([$P_(3b)$]))

  arrow((51, 18), (30, 37), pen: 0.6pt, size: 3.3)
  arrow((60, 19), (60, 36), pen: 0.6pt, size: 3.3)
  arrow((69, 18), (90, 37), pen: 0.6pt, size: 3.3)
  arrow(p0, p3a, gap: 9.5, pen: 0.6pt, size: 3.3)
  arrow(p1, p3a, gap: 9.5, pen: 0.6pt, size: 3.3)
  arrow(p2, p3b, gap: 9.5, pen: 0.6pt, size: 3.3)
})

// 第 10 章第 3 部分（10.7–10.8 节，PDF pp. 585–594）矢量插图。

#let _ch10-p3-tm(s) = text(font: "DejaVu Sans Mono", size: 7.8pt, s)

// 节点边界求交辅助函数：给定圆或圆角跑道形（w >= h）中心 (cx, cy)，求从中心指向 target 的射线与边界的交点。
#let _ch10-p3-pill-edge(cx, cy, w, h, target) = {
  let vx = target.at(0) - cx
  let vy = target.at(1) - cy
  let ry = h / 2
  let dx = (w - h) / 2
  if vx == 0 and vy == 0 { return (cx, cy) }
  if dx <= 0.01 {
    let len = calc.sqrt(vx * vx + vy * vy)
    return (cx + ry * vx / len, cy + ry * vy / len)
  }
  if calc.abs(vx) * ry <= dx * calc.abs(vy) {
    let t = ry / calc.abs(vy)
    return (cx + t * vx, cy + (if vy > 0 { ry } else { -ry }))
  }
  let sx = if vx > 0 { dx } else { -dx }
  let a = vx * vx + vy * vy
  let b = sx * vx
  let c = sx * sx - ry * ry
  let disc = calc.max(0, b * b - a * c)
  let t = (b + calc.sqrt(disc)) / a
  (cx + t * vx, cy + t * vy)
}

#let _ch10-p3-edge-arrow(n1, n2, dashed: false, pen: 0.6pt, size: 3.8) = {
  let (x1, y1, w1, h1) = n1
  let (x2, y2, w2, h2) = n2
  let p1 = _ch10-p3-pill-edge(x1, y1, w1, h1, (x2, y2))
  let p2 = _ch10-p3-pill-edge(x2, y2, w2, h2, (x1, y1))
  arrow(p1, p2, dashed: dashed, pen: pen, size: size)
}

#let _ch10-p3-draw-circle(node, body, pen: 0.65pt) = {
  let (x, y, w, _) = node
  label(x, y, circle(radius: (w / 2) * 1pt, fill: white, stroke: pen))
  label(x, y, text(size: 8.2pt, body))
}

#let _ch10-p3-draw-pill(node, body, pen: 0.65pt) = {
  let (x, y, w, h) = node
  at(x - w / 2, y - h / 2, rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: white,
    stroke: pen,
    radius: (h / 2) * 1pt,
    align(center + horizon, text(size: 8.0pt, body)),
  ))
}

// SSA 图中由 ϕ 顶部连向 + 底部的弧形回边。
// side = -1 表示向左侧绕行，side = 1 表示向右侧绕行。
#let _ch10-p3-loop-arc(cx, y-phi, y-plus, r: 11, side: -1, span: 29, pen: 0.6pt, size: 3.8) = {
  let p-top = (cx + side * r * 0.42, y-phi - r * 0.91)
  let p-bot = (cx + side * r * 0.56, y-plus + r * 0.83)
  let mx = cx + side * span
  let my = (y-phi + y-plus) / 2
  let c1 = (cx + side * span * 0.72, y-phi - 28)
  let c2 = (mx, y-phi - 4)
  let c3 = (mx, y-plus + 4)
  let c4 = (cx + side * span * 0.72, y-plus + 28)
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: pen,
    curve.move(to-pt(p-top)),
    curve.cubic(to-pt(c1), to-pt(c2), to-pt((mx, my))),
    curve.cubic(to-pt(c3), to-pt(c4), to-pt(p-bot)),
  ))
  head(p-bot, direction(c4, p-bot), pen: pen, size: size)
}

// 顶部虚线范围标尺（带两端向内小三角）。
#let _ch10-p3-span-header(x1, x2, y, body) = {
  label((x1 + x2) / 2, y - 9, text(size: 8.2pt, body))
  at(0, 0, line(
    start: (x1 * 1pt, y * 1pt),
    end: (x2 * 1pt, y * 1pt),
    stroke: (thickness: 0.6pt, dash: (2.2pt, 1.8pt)),
  ))
  at(0, 0, polygon(
    fill: black,
    ((x1) * 1pt, (y - 2) * 1pt),
    ((x1) * 1pt, (y + 2) * 1pt),
    ((x1 + 2.8) * 1pt, y * 1pt),
  ))
  at(0, 0, polygon(
    fill: black,
    ((x2) * 1pt, (y - 2) * 1pt),
    ((x2) * 1pt, (y + 2) * 1pt),
    ((x2 - 2.8) * 1pt, y * 1pt),
  ))
}

// 绘制图 10.15 与图 10.16 中单个诱导变量 SCC 列（含可选 copy 节点）。
#let _ch10-p3-draw-iv-col(
  cx, y-init, y-phi, y-copy, y-inc, y-plus,
  init-body, inc-body, lbl-init, lbl-phi, lbl-plus,
  copy-lbl: none, plus-lbl-dx: 16, plus-lbl-dy: 16, r: 11, span: 29,
) = {
  let n-init = (cx, y-init, 2 * r, 2 * r)
  let n-phi = (cx, y-phi, 2 * r, 2 * r)
  let n-inc = (cx + 30, y-inc, 2 * r, 2 * r)
  let n-plus = (cx, y-plus, 2 * r, 2 * r)

  _ch10-p3-draw-circle(n-init, init-body)
  _ch10-p3-draw-circle(n-phi, [$phi.alt$])
  _ch10-p3-draw-circle(n-inc, inc-body)
  _ch10-p3-draw-circle(n-plus, [`+`])

  label(cx + 14, (y-init + y-phi) / 2 - 1, text(size: 7.8pt, lbl-init))
  label(cx - 14, y-phi + 16, text(size: 7.8pt, lbl-phi))
  label(cx + plus-lbl-dx, y-plus + plus-lbl-dy, text(size: 7.8pt, lbl-plus))

  _ch10-p3-edge-arrow(n-phi, n-init)
  _ch10-p3-edge-arrow(n-plus, n-phi)
  _ch10-p3-edge-arrow(n-plus, n-inc)
  _ch10-p3-loop-arc(cx, y-phi, y-plus, r: r, side: -1, span: span)

  if copy-lbl != none {
    let n-copy = (cx + 30, y-copy, 32, 16)
    _ch10-p3-draw-pill(n-copy, _ch10-p3-tm("copy"))
    label(cx + 12, y-copy + 11, text(size: 7.8pt, copy-lbl))
    _ch10-p3-edge-arrow(n-copy, n-phi)
  }
}

// ---------------------------------------------------------------------------
// 图 10.12(b)：对应的 SSA 图（PDF p. 586 / 原书 p. 560）
// ---------------------------------------------------------------------------
#let ch10-p3-fig-10-12-b = diagram(244, 298, width: 100%, {
  let r = 11
  let d = 2 * r

  // 左列：i
  let ni-init = (52, 22, d, d)
  let ni-phi = (52, 62, d, d)
  let ni-inc1 = (82, 178, d, d)
  let ni-plus = (52, 214, d, d)
  _ch10-p3-draw-circle(ni-init, [`1`])
  _ch10-p3-draw-circle(ni-phi, [$phi.alt$])
  _ch10-p3-draw-circle(ni-inc1, [`1`])
  _ch10-p3-draw-circle(ni-plus, [`+`])
  label(70, 38, text(size: 7.8pt)[$r_(i_0)$])
  label(38, 78, text(size: 7.8pt)[$r_(i_1)$])
  label(42, 232, text(size: 7.8pt)[$r_(i_2)$])

  _ch10-p3-edge-arrow(ni-phi, ni-init)
  _ch10-p3-edge-arrow(ni-plus, ni-phi)
  _ch10-p3-edge-arrow(ni-plus, ni-inc1)
  _ch10-p3-loop-arc(52, 62, 214, r: r, side: -1, span: 29)

  // 中部地址计算链
  let nr1-op = (80, 92, d, d)
  let nr1-c = (110, 62, d, d)
  _ch10-p3-draw-circle(nr1-op, [`-`])
  _ch10-p3-draw-circle(nr1-c, [`1`])
  label(66, 104, text(size: 7.8pt)[$r_1$])
  _ch10-p3-edge-arrow(nr1-op, ni-phi)
  _ch10-p3-edge-arrow(nr1-op, nr1-c)

  let nr2-op = (108, 120, d, d)
  let nr2-c = (138, 90, d, d)
  _ch10-p3-draw-circle(nr2-op, [`×`])
  _ch10-p3-draw-circle(nr2-c, [`4`])
  label(94, 132, text(size: 7.8pt)[$r_2$])
  _ch10-p3-edge-arrow(nr2-op, nr1-op)
  _ch10-p3-edge-arrow(nr2-op, nr2-c)

  let nr3-op = (136, 148, d, d)
  let nr3-c = (166, 118, d, d)
  _ch10-p3-draw-circle(nr3-op, [`+`])
  _ch10-p3-draw-circle(nr3-c, _ch10-p3-tm("@a"))
  label(122, 160, text(size: 7.8pt)[$r_3$])
  _ch10-p3-edge-arrow(nr3-op, nr2-op)
  _ch10-p3-edge-arrow(nr3-op, nr3-c)

  let nload = (164, 180, 34, 16)
  _ch10-p3-draw-pill(nload, _ch10-p3-tm("load"))
  label(140, 191, text(size: 7.8pt)[$r_4$])
  _ch10-p3-edge-arrow(nload, nr3-op)

  // 右列：sum
  let ns-init = (206, 22, d, d)
  let ns-phi = (206, 62, d, d)
  let ns-plus = (206, 214, d, d)
  _ch10-p3-draw-circle(ns-init, [`0`])
  _ch10-p3-draw-circle(ns-phi, [$phi.alt$])
  _ch10-p3-draw-circle(ns-plus, [`+`])
  label(188, 38, text(size: 7.8pt)[$r_(s_0)$])
  label(188, 76, text(size: 7.8pt)[$r_(s_1)$])
  label(188, 228, text(size: 7.8pt)[$r_(s_2)$])

  _ch10-p3-edge-arrow(ns-phi, ns-init)
  _ch10-p3-edge-arrow(ns-plus, ns-phi)
  _ch10-p3-edge-arrow(ns-plus, nload)
  _ch10-p3-loop-arc(206, 62, 214, r: r, side: 1, span: 26)

  // 底部比较与条件分支
  let nle = (82, 250, d, d)
  let n100 = (114, 216, 24, 24)
  _ch10-p3-draw-circle(nle, [$<=$])
  _ch10-p3-draw-circle(n100, [`100`])
  label(64, 261, text(size: 7.8pt)[$r_5$])
  label(132, 229, text(size: 7.8pt)[$r_(100)$])
  _ch10-p3-edge-arrow(nle, ni-plus)
  _ch10-p3-edge-arrow(nle, n100)

  let ncbr = (114, 282, 28, 16)
  _ch10-p3-draw-pill(ncbr, _ch10-p3-tm("cbr"))
  label(92, 288, text(size: 7.8pt)[`pc`])
  let nl1-tip = (114, 255)
  let nl2-tip = (138, 255)
  label(114, 248, text(size: 7.8pt)[$l_1$])
  label(141, 248, text(size: 7.8pt)[$l_2$])
  _ch10-p3-edge-arrow(ncbr, nle)
  arrow(_ch10-p3-pill-edge(114, 282, 28, 16, nl1-tip), nl1-tip, pen: 0.6pt, size: 3.8)
  arrow(_ch10-p3-pill-edge(114, 282, 28, 16, nl2-tip), nl2-tip, pen: 0.6pt, size: 3.8)
})

// ---------------------------------------------------------------------------
// 图 10.15：示例经变换后的 SSA 图（PDF p. 592 / 原书 p. 566）
// ---------------------------------------------------------------------------
#let ch10-p3-fig-10-15 = diagram(476, 294, width: 97%, {
  let r = 11
  let d = 2 * r
  let y-init = 42
  let y-phi = 78
  let y-copy = 110
  let y-inc = 152
  let y-plus = 184

  // 第 1–4 列
  let (x1, x2, x3, x4) = (48, 140, 232, 324)

  // 顶部范围标签
  _ch10-p3-span-header(19, 76, 20, [`i`])
  _ch10-p3-span-header(111, 172, 20, [对应 $r_1$])
  _ch10-p3-span-header(203, 264, 20, [对应 $r_2$])
  _ch10-p3-span-header(295, 356, 20, [对应 $r_3$])
  _ch10-p3-span-header(402, 458, 20, [`sum`])

  _ch10-p3-draw-iv-col(x1, y-init, y-phi, y-copy, y-inc, y-plus, [`1`], [`1`], [$r_(i_0)$], [$r_(i_1)$], [$r_(i_2)$], plus-lbl-dx: 19, plus-lbl-dy: 2, r: r, span: 29)
  _ch10-p3-draw-iv-col(x2, y-init, y-phi, y-copy, y-inc, y-plus, [`0`], [`1`], [$r_(t_0)$], [$r_(t_1)$], [$r_(t_2)$], copy-lbl: [$r_1$], r: r, span: 29)
  _ch10-p3-draw-iv-col(x3, y-init, y-phi, y-copy, y-inc, y-plus, [`0`], [`4`], [$r_(t_3)$], [$r_(t_4)$], [$r_(t_5)$], copy-lbl: [$r_2$], r: r, span: 29)
  _ch10-p3-draw-iv-col(x4, y-init, y-phi, y-copy, y-inc, y-plus, _ch10-p3-tm("@a"), [`4`], [$r_(t_6)$], [$r_(t_7)$], [$r_(t_8)$], copy-lbl: [$r_3$], r: r, span: 29)

  // 第 5 列：sum 与 load
  let x5 = 428
  let n5-init = (x5, y-init, d, d)
  let n5-phi = (x5, y-phi, d, d)
  let n5-plus = (x5, y-plus, d, d)
  let n4-copy = (x4 + 30, y-copy, 32, 16)
  let nload = (392, 144, 32, 16)
  _ch10-p3-draw-circle(n5-init, [`0`])
  _ch10-p3-draw-circle(n5-phi, [$phi.alt$])
  _ch10-p3-draw-circle(n5-plus, [`+`])
  _ch10-p3-draw-pill(nload, _ch10-p3-tm("load"))
  label(x5 - 16, 59, text(size: 7.8pt)[$r_(s_0)$])
  label(x5 - 16, 92, text(size: 7.8pt)[$r_(s_1)$])
  label(372, 157, text(size: 7.8pt)[$r_4$])
  label(x5 - 16, 198, text(size: 7.8pt)[$r_(s_2)$])
  _ch10-p3-edge-arrow(n5-phi, n5-init)
  _ch10-p3-edge-arrow(nload, n4-copy)
  _ch10-p3-edge-arrow(n5-plus, n5-phi)
  _ch10-p3-edge-arrow(n5-plus, nload)
  _ch10-p3-loop-arc(x5, y-phi, y-plus, r: r, side: 1, span: 28)

  // 底部循环终止判断与分支（位于第 1 列下方）
  let n1-plus = (x1, y-plus, d, d)
  let n100 = (106, 224, 28, 16)
  let nle = (78, 254, d, d)
  let ncbr = (108, 282, 28, 16)
  _ch10-p3-draw-pill(n100, [`100`])
  _ch10-p3-draw-circle(nle, [$<=$])
  _ch10-p3-draw-pill(ncbr, _ch10-p3-tm("cbr"))
  label(124, 237, text(size: 7.8pt)[$r_(100)$])
  label(60, 265, text(size: 7.8pt)[$r_5$])
  label(86, 288, text(size: 7.8pt)[`pc`])
  _ch10-p3-edge-arrow(nle, n1-plus)
  _ch10-p3-edge-arrow(nle, n100)
  _ch10-p3-edge-arrow(ncbr, nle)
  let tip1 = (108, 255)
  let tip2 = (132, 255)
  label(108, 248, text(size: 7.8pt)[$l_1$])
  label(134, 248, text(size: 7.8pt)[$l_2$])
  arrow(_ch10-p3-pill-edge(108, 282, 28, 16, tip1), tip1, pen: 0.6pt, size: 3.8)
  arrow(_ch10-p3-pill-edge(108, 282, 28, 16, tip2), tip2, pen: 0.6pt, size: 3.8)
})

// ---------------------------------------------------------------------------
// 图 10.16：线性函数测试替换之后的示例（PDF p. 594 / 原书 p. 568）
// ---------------------------------------------------------------------------
#let ch10-p3-fig-10-16 = diagram(480, 280, width: 97%, {
  let r = 11
  let d = 2 * r
  let y-init = 24
  let y-phi = 60
  let y-copy = 92
  let y-inc = 134
  let y-plus = 166

  // 第 1–4 列
  let (x1, x2, x3, x4) = (48, 140, 232, 324)
  _ch10-p3-draw-iv-col(x1, y-init, y-phi, y-copy, y-inc, y-plus, [`1`], [`1`], [$r_(i_0)$], [$r_(i_1)$], [$r_(i_2)$], r: r, span: 29)
  _ch10-p3-draw-iv-col(x2, y-init, y-phi, y-copy, y-inc, y-plus, [`0`], [`1`], [$r_(t_0)$], [$r_(t_1)$], [$r_(t_2)$], copy-lbl: [$r_1$], r: r, span: 29)
  _ch10-p3-draw-iv-col(x3, y-init, y-phi, y-copy, y-inc, y-plus, [`0`], [`4`], [$r_(t_3)$], [$r_(t_4)$], [$r_(t_5)$], copy-lbl: [$r_2$], r: r, span: 29)
  _ch10-p3-draw-iv-col(x4, y-init, y-phi, y-copy, y-inc, y-plus, _ch10-p3-tm("@a"), [`4`], [$r_(t_6)$], [$r_(t_7)$], [$r_(t_8)$], copy-lbl: [$r_3$], plus-lbl-dx: 19, plus-lbl-dy: 7, r: r, span: 29)

  // 第 5 列：sum 与 load
  let x5 = 440
  let n5-init = (x5, y-init, d, d)
  let n5-phi = (x5, y-phi, d, d)
  let n5-plus = (x5, y-plus, d, d)
  let n4-copy = (x4 + 30, y-copy, 32, 16)
  let nload = (394, 126, 32, 16)
  _ch10-p3-draw-circle(n5-init, [`0`])
  _ch10-p3-draw-circle(n5-phi, [$phi.alt$])
  _ch10-p3-draw-circle(n5-plus, [`+`])
  _ch10-p3-draw-pill(nload, _ch10-p3-tm("load"))
  label(x5 - 16, 41, text(size: 7.8pt)[$r_(s_0)$])
  label(x5 - 16, 74, text(size: 7.8pt)[$r_(s_1)$])
  label(374, 139, text(size: 7.8pt)[$r_4$])
  label(x5 - 16, 180, text(size: 7.8pt)[$r_(s_2)$])
  _ch10-p3-edge-arrow(n5-phi, n5-init)
  _ch10-p3-edge-arrow(nload, n4-copy)
  _ch10-p3-edge-arrow(n5-plus, n5-phi)
  _ch10-p3-edge-arrow(n5-plus, nload)
  _ch10-p3-loop-arc(x5, y-phi, y-plus, r: r, side: 1, span: 28)

  // LFTR 虚线边与标签
  for (xa, xb, lbl) in (
    (x1, x2, [$-1$]),
    (x2, x3, [$times 4$]),
    (x3, x4, [$+ mono("@a")$]),
  ) {
    _ch10-p3-edge-arrow((xa, y-phi, d, d), (xb, y-phi, d, d), dashed: true)
    label(xa + 36, y-phi - 8, text(size: 7.8pt, lbl))
    _ch10-p3-edge-arrow((xa, y-plus, d, d), (xb, y-plus, d, d), dashed: true)
    label(xa + 36, y-plus - 8, text(size: 7.8pt, lbl))
  }

  // 重写后的循环终止判断与分支（位于第 4 列下方）
  let n4-plus = (x4, y-plus, d, d)
  let nlim = (382, 206, 54, 16)
  let nle = (350, 236, d, d)
  let ncbr = (380, 264, 28, 16)
  _ch10-p3-draw-pill(nlim, _ch10-p3-tm("396 + @a"))
  _ch10-p3-draw-circle(nle, [$<=$])
  _ch10-p3-draw-pill(ncbr, _ch10-p3-tm("cbr"))
  label(332, 247, text(size: 7.8pt)[$r_5$])
  label(358, 270, text(size: 7.8pt)[`pc`])
  _ch10-p3-edge-arrow(nle, n4-plus)
  _ch10-p3-edge-arrow(nle, nlim)
  _ch10-p3-edge-arrow(ncbr, nle)
  let tip1 = (380, 237)
  let tip2 = (404, 237)
  label(380, 230, text(size: 7.8pt)[$l_1$])
  label(406, 230, text(size: 7.8pt)[$l_2$])
  arrow(_ch10-p3-pill-edge(380, 264, 28, 16, tip1), tip1, pen: 0.6pt, size: 3.8)
  arrow(_ch10-p3-pill-edge(380, 264, 28, 16, tip2), tip2, pen: 0.6pt, size: 3.8)
})
