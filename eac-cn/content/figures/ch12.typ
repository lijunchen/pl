#import "drawing.typ": *

// 第 12 章第 1 部分（12.1–12.3 节，PDF pp. 643–667 / 原书 pp. 617–641）矢量插图。

#let _ch12-p1-lbl(s) = text(size: 8.5pt, s)

// 从矩形中心 a 指向中心 b 的箭头，精确裁剪到带外边距的节点包围盒外部。
#let _ch12-p1-arrow-box(a, arx, ary, b, brx, bry, pen: 0.62pt, size: 3.5) = {
  let dx = b.at(0) - a.at(0)
  let dy = b.at(1) - a.at(1)
  let tx-a = if calc.abs(dx) < 0.001 { 1e9 } else { arx / calc.abs(dx) }
  let ty-a = if calc.abs(dy) < 0.001 { 1e9 } else { ary / calc.abs(dy) }
  let ta = calc.min(tx-a, ty-a)
  let tx-b = if calc.abs(dx) < 0.001 { 1e9 } else { brx / calc.abs(dx) }
  let ty-b = if calc.abs(dy) < 0.001 { 1e9 } else { bry / calc.abs(dy) }
  let tb = calc.min(tx-b, ty-b)
  let p1 = (a.at(0) + ta * dx, a.at(1) + ta * dy)
  let p2 = (b.at(0) - tb * dx, b.at(1) - tb * dy)
  arrow(p1, p2, pen: pen, size: size)
}

// ---------------------------------------------------------------------------
// 图 12.2(b)：示例基本块的依赖图（原书 p. 624 / PDF p. 650）
// ---------------------------------------------------------------------------
#let ch12-p1-fig-12-2-b = diagram(120, 166, width: 58%, {
  let na = (24, 14)
  let nb = (24, 42)
  let nc = (60, 42)
  let nd = (42, 70)
  let ne = (78, 70)
  let nf = (60, 98)
  let ng = (96, 98)
  let nh = (78, 126)
  let ni = (78, 154)

  for (pt, txt) in (
    (na, [$a$]),
    (nb, [$b$]),
    (nc, [$c$]),
    (nd, [$d$]),
    (ne, [$e$]),
    (nf, [$f$]),
    (ng, [$g$]),
    (nh, [$h$]),
    (ni, [$i$]),
  ) {
    label(pt.at(0), pt.at(1), _ch12-p1-lbl(txt))
  }

  for (u, v) in (
    (na, nb),
    (nb, nd),
    (nc, nd),
    (nd, nf),
    (ne, nf),
    (nf, nh),
    (ng, nh),
    (nh, ni),
  ) {
    arrow(u, v, gap: 8.0, pen: 0.62pt, size: 3.4)
  }
})

// ---------------------------------------------------------------------------
// 12.3 节边注图：标注了延迟的依赖图（原书 p. 628 / PDF p. 654）
// ---------------------------------------------------------------------------
#let ch12-p1-mfig-p654 = diagram(144, 178, width: 42%, {
  let na = (28, 14)
  let nb = (28, 44)
  let nc = (72, 44)
  let nd = (50, 74)
  let ne = (94, 74)
  let nf = (72, 104)
  let ng = (116, 104)
  let nh = (94, 134)
  let ni = (94, 164)

  for (pt, txt) in (
    (na, [$a^(13)$]),
    (nb, [$b^(10)$]),
    (nc, [$c^(12)$]),
    (nd, [$d^9$]),
    (ne, [$e^(10)$]),
    (nf, [$f^7$]),
    (ng, [$g^8$]),
    (nh, [$h^5$]),
    (ni, [$i^3$]),
  ) {
    label(pt.at(0), pt.at(1), _ch12-p1-lbl(txt))
  }

  for (u, v) in (
    (na, nb),
    (nb, nd),
    (nc, nd),
    (nd, nf),
    (ne, nf),
    (nf, nh),
    (ng, nh),
    (nh, ni),
  ) {
    _ch12-p1-arrow-box(u, 11, 9, v, 11, 9, pen: 0.62pt, size: 3.3)
  }
})

// ---------------------------------------------------------------------------
// 图 12.8：来自 go 程序的基本块依赖图（原书 p. 638 / PDF p. 664）
// ---------------------------------------------------------------------------
#let ch12-p1-fig-12-8 = diagram(452, 168, width: 96%, {
  let n-load1 = (68, 16)
  let n-lshift = (148, 16)
  let n-load2 = (222, 16)
  let n-load3 = (296, 16)
  let n-load4 = (370, 16)

  let n-add1 = (108, 60)
  let n-add2 = (184, 60)
  let n-add3 = (260, 60)
  let n-add4 = (336, 60)
  let n-addI = (412, 60)

  let n-cmp = (34, 108)
  let n-st1 = (108, 108)
  let n-st2 = (184, 108)
  let n-st3 = (260, 108)
  let n-st4 = (336, 108)
  let n-st5 = (412, 108)

  let n-cbr = (226, 152)

  let op-lbl(sup, op, sub: none) = text(size: 8.2pt)[
    #if sub == none {
      $""^#sup mono(#op)$
    } else {
      $""^#sup mono(#op)_#sub$
    }
  ]

  let nodes = (
    (n-load1, 22, 8.5, op-lbl("8", "loadI", sub: "1")),
    (n-lshift, 20, 8.5, op-lbl("8", "lshift")),
    (n-load2, 22, 8.5, op-lbl("8", "loadI", sub: "2")),
    (n-load3, 22, 8.5, op-lbl("8", "loadI", sub: "3")),
    (n-load4, 22, 8.5, op-lbl("8", "loadI", sub: "4")),
    (n-add1, 18, 8.5, op-lbl("7", "add", sub: "1")),
    (n-add2, 18, 8.5, op-lbl("7", "add", sub: "2")),
    (n-add3, 18, 8.5, op-lbl("7", "add", sub: "3")),
    (n-add4, 18, 8.5, op-lbl("7", "add", sub: "4")),
    (n-addI, 18, 8.5, op-lbl("6", "addI")),
    (n-cmp, 15, 8.5, op-lbl("2", "cmp")),
    (n-st1, 22, 8.5, op-lbl("5", "store", sub: "1")),
    (n-st2, 22, 8.5, op-lbl("5", "store", sub: "2")),
    (n-st3, 22, 8.5, op-lbl("5", "store", sub: "3")),
    (n-st4, 22, 8.5, op-lbl("5", "store", sub: "4")),
    (n-st5, 22, 8.5, op-lbl("5", "store", sub: "5")),
    (n-cbr, 16, 8.5, op-lbl("1", "cbr")),
  )

  for (pt, _, _, body) in nodes {
    label(pt.at(0), pt.at(1), body)
  }

  let edges = (
    (n-load1, 22, 8.5, n-add1, 18, 8.5),
    (n-lshift, 20, 8.5, n-add1, 18, 8.5),
    (n-lshift, 20, 8.5, n-add2, 18, 8.5),
    (n-lshift, 20, 8.5, n-add3, 18, 8.5),
    (n-load2, 22, 8.5, n-add2, 18, 8.5),
    (n-load3, 22, 8.5, n-add3, 18, 8.5),
    (n-load3, 22, 8.5, n-add4, 18, 8.5),
    (n-load4, 22, 8.5, n-add4, 18, 8.5),
    (n-add1, 18, 8.5, n-st1, 22, 8.5),
    (n-add2, 18, 8.5, n-st2, 22, 8.5),
    (n-add3, 18, 8.5, n-st3, 22, 8.5),
    (n-add4, 18, 8.5, n-st4, 22, 8.5),
    (n-addI, 18, 8.5, n-st5, 22, 8.5),
    (n-cmp, 15, 8.5, n-cbr, 16, 8.5),
    (n-st1, 22, 8.5, n-cbr, 16, 8.5),
    (n-st2, 22, 8.5, n-cbr, 16, 8.5),
    (n-st3, 22, 8.5, n-cbr, 16, 8.5),
    (n-st4, 22, 8.5, n-cbr, 16, 8.5),
    (n-st5, 22, 8.5, n-cbr, 16, 8.5),
  )

  for (a, arx, ary, b, brx, bry) in edges {
    _ch12-p1-arrow-box(a, arx, ary, b, brx, bry, pen: 0.62pt, size: 3.5)
  }
})

// 第 12 章第 2 部分（12.4–12.6 节、本章注记与习题，PDF pp. 667–688 / 原书 pp. 641–662）矢量插图。

#let _ch12-p2-lbl(s) = text(size: 8.2pt, s)
#let _ch12-p2-num(s) = text(size: 7.4pt, s)
#let _ch12-p2-zh(s) = text(size: 8.0pt, s)
#let _ch12-p2-mono(s) = text(font: "DejaVu Sans Mono", size: 7.8pt, s)
#let _ch12-p2-mono-sm(s) = text(font: "DejaVu Sans Mono", size: 7.3pt, s)

// 圆角折线箭头（内拐点用二次贝塞尔平滑圆角）。
#let _ch12-p2-round-poly(
  points,
  r: 8,
  dashed: false,
  pen: 0.65pt,
  size: 3.6,
  with-head: true,
) = {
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
// 12.4.1 与 12.4.2 节边注图：带执行频率的示例 CFG（原书 p. 642、p. 644）
// ---------------------------------------------------------------------------
#let ch12-p2-mfig-ebb-cfg = diagram(128, 120, width: 42%, {
  let b0 = (64, 14)
  let b1 = (40, 42)
  let b4 = (88, 42)
  let b2 = (18, 74)
  let b5 = (64, 74)
  let b3 = (42, 104)

  for (p, nm) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b4, [$B_4$]),
    (b2, [$B_2$]),
    (b5, [$B_5$]),
    (b3, [$B_3$]),
  ) {
    label(p.at(0), p.at(1), _ch12-p2-lbl(nm))
  }

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b0, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b4, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5, b3, gap: 9.5, pen: 0.6pt, size: 3.5)

  label(44, 24, _ch12-p2-num("7"))
  label(84, 24, _ch12-p2-num("3"))
  label(22, 54, _ch12-p2-num("5"))
  label(58, 54, _ch12-p2-num("2"))
  label(84, 62, _ch12-p2-num("3"))
  label(24, 93, _ch12-p2-num("5"))
  label(61, 93, _ch12-p2-num("5"))
})

// ---------------------------------------------------------------------------
// 图 12.10(b)：更复杂的示例 CFG（PDF p. 670 / 原书 p. 644）
// ---------------------------------------------------------------------------
#let ch12-p2-fig-12-10-b = diagram(196, 166, width: 98%, {
  let b0 = (76, 18)
  let b1 = (46, 46)
  let b5 = (106, 46)
  let b2 = (22, 76)
  let b4 = (70, 76)
  let b6 = (134, 76)
  let b3 = (46, 108)
  let b7 = (112, 108)
  let b9 = (158, 108)
  let b8 = (135, 138)

  for (p, nm) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b5, [$B_5$]),
    (b2, [$B_2$]),
    (b4, [$B_4$]),
    (b6, [$B_6$]),
    (b3, [$B_3$]),
    (b7, [$B_7$]),
    (b9, [$B_9$]),
    (b8, [$B_8$]),
  ) {
    label(p.at(0), p.at(1), _ch12-p2-lbl(nm))
  }

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b0, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b4, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5, b6, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b6, b7, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b6, b9, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b7, b8, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b9, b8, gap: 9.5, pen: 0.6pt, size: 3.5)
  // B_3 出口边
  arrow((46, 118), (46, 140), pen: 0.6pt, size: 3.5)

  // 循环闭合回边 B_8 -> B_5
  _ch12-p2-round-poly(
    ((135, 147), (135, 156), (184, 156), (184, 16), (110, 16), (110, 36)),
    r: 10,
    pen: 0.6pt,
    size: 3.5,
  )

  label(54, 27, _ch12-p2-num("8"))
  label(96, 27, _ch12-p2-num("7"))
  label(27, 56, _ch12-p2-num("5"))
  label(64, 56, _ch12-p2-num("3"))
  label(82, 56, _ch12-p2-num("7"))
  label(127, 56, _ch12-p2-num("70"))
  label(27, 96, _ch12-p2-num("5"))
  label(66, 96, _ch12-p2-num("10"))
  label(116, 87, _ch12-p2-num("55"))
  label(154, 87, _ch12-p2-num("15"))
  label(116, 128, _ch12-p2-num("55"))
  label(155, 128, _ch12-p2-num("15"))
  label(171, 29, _ch12-p2-num("70"))
})

// ---------------------------------------------------------------------------
// 12.4.3 节边注图 1–3：克隆与基本块合并（PDF p. 672 / 原书 p. 646）
// ---------------------------------------------------------------------------
#let ch12-p2-mfig-cloning-orig = diagram(128, 118, width: 40%, {
  let b0 = (64, 14)
  let b1 = (40, 42)
  let b4 = (88, 42)
  let b2 = (18, 74)
  let b5 = (64, 74)
  let b3 = (42, 104)

  for (p, nm) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b4, [$B_4$]),
    (b2, [$B_2$]),
    (b5, [$B_5$]),
    (b3, [$B_3$]),
  ) {
    label(p.at(0), p.at(1), _ch12-p2-lbl(nm))
  }

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b0, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b4, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
})

#let ch12-p2-mfig-cloning-after = diagram(126, 114, width: 42%, {
  let b0 = (63, 14)
  let b1 = (38, 42)
  let b4 = (94, 42)
  let b2 = (18, 72)
  let b5 = (58, 72)
  let b5p = (94, 72)
  let b3 = (18, 100)
  let b3p = (58, 100)
  let b3pp = (94, 100)

  for (p, nm) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b4, [$B_4$]),
    (b2, [$B_2$]),
    (b5, [$B_5$]),
    (b5p, [$B'_5$]),
    (b3, [$B_3$]),
    (b3p, [$B'_3$]),
    (b3pp, [$B''_3$]),
  ) {
    label(p.at(0), p.at(1), _ch12-p2-lbl(nm))
  }

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b0, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b4, b5p, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b2, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5, b3p, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5p, b3pp, gap: 9.5, pen: 0.6pt, size: 3.5)
})

#let ch12-p2-mfig-cloning-combined = diagram(148, 92, width: 48%, {
  label(64, 14, _ch12-p2-lbl([$B_0$]))
  label(40, 44, _ch12-p2-lbl([$B_1$]))
  label(106, 44, _ch12-p2-lbl([$B_("4 & 5 & 3")$]))
  label(18, 76, _ch12-p2-lbl([$B_("2 & 3")$]))
  label(66, 76, _ch12-p2-lbl([$B_("5 & 3")$]))

  arrow((58, 21), (44, 36), pen: 0.6pt, size: 3.5)
  arrow((70, 21), (96, 36), pen: 0.6pt, size: 3.5)
  arrow((35, 51), (22, 68), pen: 0.6pt, size: 3.5)
  arrow((46, 51), (62, 68), pen: 0.6pt, size: 3.5)
})

// ---------------------------------------------------------------------------
// 12.4.3 节边注图 4–5：尾调用优化与克隆后的控制流图（PDF p. 673 / 原书 p. 647）
// ---------------------------------------------------------------------------
#let ch12-p2-mfig-tailcall-before = diagram(148, 86, width: 46%, {
  label(74, 22, _ch12-p2-lbl([$B_0$]))
  label(74, 54, _ch12-p2-lbl([$B_1$]))
  label(38, 12, text(size: 7.8pt, style: "italic")[入口])
  label(110, 12, text(size: 7.8pt, style: "italic")[出口])

  arrow((20, 20), (63, 20), pen: 0.6pt, size: 3.5)
  arrow((85, 22), (128, 22), pen: 0.6pt, size: 3.5)
  arrow((74, 30), (74, 46), pen: 0.6pt, size: 3.5)

  _ch12-p2-round-poly(
    ((74, 62), (74, 74), (44, 74), (44, 25), (63, 25)),
    r: 10,
    pen: 0.6pt,
    size: 3.5,
  )
})

#let ch12-p2-mfig-tailcall-after = diagram(168, 98, width: 52%, {
  label(66, 20, _ch12-p2-lbl([$B_0$]))
  label(66, 50, _ch12-p2-lbl([$B_1$]))
  label(112, 50, _ch12-p2-lbl([$B'_0$]))
  label(33, 11, text(size: 7.8pt, style: "italic")[入口])
  label(136, 20, text(size: 7.8pt, style: "italic")[出口])

  arrow((16, 20), (55, 20), pen: 0.6pt, size: 3.5)
  arrow((78, 20), (124, 20), pen: 0.6pt, size: 3.5)
  arrow((66, 28), (66, 42), pen: 0.6pt, size: 3.5)
  arrow((77, 50), (100, 50), pen: 0.6pt, size: 3.5)

  // 从 B'_0 指向出口
  _ch12-p2-round-poly(
    ((123, 47), (136, 47), (136, 28)),
    r: 8,
    pen: 0.6pt,
    size: 3.5,
  )
  // 从 B'_0 回跳至 B_1
  _ch12-p2-round-poly(
    ((123, 53), (136, 53), (136, 82), (36, 82), (36, 50), (55, 50)),
    r: 12,
    pen: 0.6pt,
    size: 3.5,
  )
})

// ---------------------------------------------------------------------------
// 图 12.13：示例循环，软件流水线化，双功能单元（PDF p. 677 / 原书 p. 651）
// ---------------------------------------------------------------------------
#let ch12-p2-fig-12-13 = diagram(434, 250, width: 98%, {
  // 表头底色
  at(4, 4, rect(width: 426pt, height: 18pt, fill: luma(82%), stroke: none))
  label(54, 13, text(size: 8.6pt, weight: "bold")[周期])
  label(170, 13, text(size: 8.6pt, weight: "bold")[功能单元 0])
  label(342, 13, text(size: 8.6pt, weight: "bold")[功能单元 1])

  // 左侧竖排阶段标签
  label(16, 68, text(size: 8.2pt, fill: luma(25%), rotate(-90deg, reflow: true)[序言]))
  label(16, 153, text(size: 8.2pt, fill: luma(25%), rotate(-90deg, reflow: true)[核心]))
  label(16, 224, text(size: 8.2pt, fill: luma(25%), rotate(-90deg, reflow: true)[尾声]))

  // 虚线分隔
  at(0, 0, line(start: (4pt, 114pt), end: (430pt, 114pt), stroke: (thickness: 0.65pt, dash: (2.4pt, 2.0pt))))
  at(0, 0, line(start: (4pt, 194pt), end: (430pt, 194pt), stroke: (thickness: 0.65pt, dash: (2.4pt, 2.0pt))))

  let op-row(y, cyc, lbl0, op0, args0, arr0, dst0, op1, args1, arr1, dst1) = {
    label(54, y, text(size: 8.0pt, cyc))
    if lbl0 != "" {
      at(74, y - 5, box(width: 18pt, align(right, text(size: 7.8pt, lbl0))))
    }
    if op0 != "" {
      at(96, y - 5, box(width: 42pt, align(left, _ch12-p2-mono(op0))))
    }
    if args0 != "" {
      at(142, y - 5, box(width: 52pt, align(left, text(size: 8.0pt, args0))))
    }
    if arr0 != "" {
      label(199, y, text(size: 8.0pt, arr0))
    }
    if dst0 != "" {
      at(209, y - 5, box(width: 46pt, align(left, text(size: 8.0pt, dst0))))
    }
    if op1 != "" {
      at(264, y - 5, box(width: 30pt, align(left, _ch12-p2-mono(op1))))
    }
    if args1 != "" {
      at(298, y - 5, box(width: 56pt, align(left, text(size: 8.0pt, args1))))
    }
    if arr1 != "" {
      label(360, y, text(size: 8.0pt, arr1))
    }
    if dst1 != "" {
      at(370, y - 5, box(width: 50pt, align(left, text(size: 8.0pt, dst1))))
    }
  }

  // Prolog (-6 .. -1)
  op-row(30, [$-6$], [], "loadI", [`@x`], [$#math.arrow.r.double$], [$r_(@x)$], "loadI", [`@y`], [$#math.arrow.r.double$], [$r_(@y)$])
  op-row(45, [$-5$], [], "loadAO", [$r_("arp"), r_(@x)$], [$#math.arrow.r.double$], [$r_x$], "addI", [$r_(@x), 796$], [$#math.arrow.r.double$], [$r_("ub")$])
  op-row(60, [$-4$], [], "loadAO", [$r_("arp"), r_(@y)$], [$#math.arrow.r.double$], [$r_y$], "addI", [$r_(@x), 4$], [$#math.arrow.r.double$], [$r_x$])
  op-row(75, [$-3$], [], "loadI", [`@z`], [$#math.arrow.r.double$], [$r_(@z)$], "addI", [$r_(@y), 4$], [$#math.arrow.r.double$], [$r_y$])
  op-row(90, [$-2$], [], "nop", [], [], [], "nop", [], [], [])
  op-row(105, [$-1$], [], "mult", [$r_x, r_y$], [$#math.arrow.r.double$], [$r_z$], "nop", [], [], [])

  // Kernel (1 .. 5)
  op-row(124, [$1$], [$L_1:$], "loadAO", [$r_("arp"), r_(@x)$], [$#math.arrow.r.double$], [$r_x$], "addI", [$r_(@x), 4$], [$#math.arrow.r.double$], [$r_(@x)$])
  op-row(139, [$2$], [], "loadAO", [$r_("arp"), r_(@y)$], [$#math.arrow.r.double$], [$r_y$], "addI", [$r_(@y), 4$], [$#math.arrow.r.double$], [$r_(@y)$])
  op-row(154, [$3$], [], "cmp_LE", [$r_(@x), r_("ub")$], [$#math.arrow.r.double$], [$r_("cc")$], "nop", [], [], [])
  op-row(169, [$4$], [], "storeAO", [$r_z$], [$#math.arrow.r.double$], [$r_("arp"), r_(@z)$], "addI", [$r_(@z), 4$], [$#math.arrow.r.double$], [$r_(@z)$])
  op-row(184, [$5$], [], "cbr", [$r_("cc")$], [$#math.arrow.r$], [$L_1, L_2$], "mult", [$r_x, r_y$], [$#math.arrow.r.double$], [$r_z$])

  // Epilog (+1 .. +3)
  op-row(204, [$+1$], [$L_2:$], "nop", [], [], [], "nop", [], [], [])
  op-row(219, [$+2$], [], "storeAO", [$r_z$], [$#math.arrow.r.double$], [$r_("arp"), r_(@z)$], "nop", [], [], [])
  op-row(234, [$+3$], [], "...", [], [], [], "...", [], [], [])
})

// ---------------------------------------------------------------------------
// 图 12.14(b)：示例循环的依赖图（PDF p. 679 / 原书 p. 653）
// ---------------------------------------------------------------------------
#let _ch12-p2-gray-self-loop(cx, cy, pen: 0.95pt) = {
  let c = luma(60%)
  let st = pen + c
  let p1 = (cx + 6, cy + 7)
  let p2 = (cx + 13, cy + 7)
  let p3 = (cx + 13, cy - 8)
  let p4 = (cx + 7.5, cy - 8)
  let p5 = (cx + 7.5, cy - 4.5)
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: st,
    curve.move(to-pt(p1)),
    curve.cubic(to-pt((cx + 10, cy + 11)), to-pt((cx + 13, cy + 10)), to-pt(p2)),
    curve.line(to-pt(p3)),
    curve.cubic(to-pt((cx + 13, cy - 12)), to-pt((cx + 7.5, cy - 12)), to-pt(p4)),
    curve.line(to-pt(p5)),
  ))
  let dir = (0, 1)
  let sz = 3.4
  let base = offset(p5, dir, -sz)
  let normal = (-dir.at(1), dir.at(0))
  for side in (-1, 1) {
    segment(p5, offset(base, normal, side * sz * 0.45), pen: st)
  }
}

#let _ch12-p2-gray-arrow(a, b, pen: 0.95pt) = {
  let c = luma(60%)
  let st = pen + c
  let dir = direction(a, b)
  segment(a, b, pen: st)
  let sz = 3.8
  let base = offset(b, dir, -sz)
  let normal = (-dir.at(1), dir.at(0))
  for side in (-1, 1) {
    segment(b, offset(base, normal, side * sz * 0.45), pen: st)
  }
}

#let ch12-p2-fig-12-14-b = diagram(196, 248, width: 96%, {
  // 虚线循环体方框
  at(12, 78, rect(
    width: 174pt,
    height: 154pt,
    fill: none,
    stroke: (thickness: 0.65pt, dash: (2.2pt, 1.8pt)),
  ))
  label(33, 221, _ch12-p2-zh("循环体"))

  let na = (64, 16)
  let nb = (116, 16)
  let nc = (160, 16)
  let nd = (28, 62)
  let ng = (64, 102)
  let nh = (116, 102)
  let nl = (160, 102)
  let nj = (28, 148)
  let ne = (64, 148)
  let nf = (116, 148)
  let nm = (28, 190)
  let ni = (90, 190)
  let nk = (160, 218)

  for (p, nm-lbl) in (
    (na, [$a^1$]),
    (nb, [$b^1$]),
    (nc, [$c^1$]),
    (nd, [$d^2$]),
    (ng, [$g^2$]),
    (nh, [$h^2$]),
    (nl, [$l^2$]),
    (nj, [$j^3$]),
    (ne, [$e^3$]),
    (nf, [$f^3$]),
    (nm, [$m^4$]),
    (ni, [$i^6$]),
    (nk, [$k^8$]),
  ) {
    label(p.at(0), p.at(1), _ch12-p2-lbl(nm-lbl))
  }

  // 循环前初始依赖边
  curved-arrow((60, 22), (28, 53), bend: 12, pen: 0.6pt)
  arrow((64, 24), (64, 92), pen: 0.6pt, size: 3.5)
  curved-arrow((69, 21), (72, 142), bend: -33, pen: 0.6pt)

  arrow((116, 24), (116, 92), pen: 0.6pt, size: 3.5)
  curved-arrow((113, 24), (110, 141), bend: 16, pen: 0.6pt)

  arrow((160, 24), (160, 92), pen: 0.6pt, size: 3.5)
  curved-arrow((157, 24), (154, 210), bend: 20, pen: 0.6pt)

  // 循环体内真依赖边
  arrow((28, 70), (28, 139), pen: 0.6pt, size: 3.5)
  arrow((59, 108), (34, 141), pen: 0.6pt, size: 3.5)
  arrow((28, 156), (28, 181), pen: 0.6pt, size: 3.5)
  arrow((69, 155), (84, 183), pen: 0.6pt, size: 3.5)
  arrow((111, 155), (95, 183), pen: 0.6pt, size: 3.5)
  arrow((97, 194), (151, 216), pen: 0.6pt, size: 3.5)

  // 灰色循环携带依赖边
  _ch12-p2-gray-self-loop(64, 102)
  _ch12-p2-gray-arrow((64, 111), (64, 139))

  _ch12-p2-gray-self-loop(116, 102)
  _ch12-p2-gray-arrow((116, 111), (116, 139))

  _ch12-p2-gray-self-loop(160, 102)
  _ch12-p2-gray-arrow((160, 111), (160, 209))
})

// ---------------------------------------------------------------------------
// 图 12.15：对示例进行模调度的步骤（PDF p. 680 / 原书 p. 654）
// ---------------------------------------------------------------------------
#let ch12-p2-fig-12-15 = diagram(426, 202, width: 98%, {
  let draw-panel(x, y, rows, cap) = {
    at(x, y, rect(width: 90pt, height: 15pt, fill: luma(82%), stroke: none))
    label(x + 16, y + 7.5, text(size: 8.0pt, weight: "bold")[周期])
    label(x + 50, y + 7.5, text(size: 8.0pt, weight: "bold")[F0])
    label(x + 74, y + 7.5, text(size: 8.0pt, weight: "bold")[F1])
    for (idx, r) in rows.enumerate() {
      let ry = y + 23 + idx * 12.5
      let (c, f0, f1) = r
      label(x + 16, ry, text(size: 7.9pt, c))
      label(x + 50, ry, text(size: 7.9pt, f0))
      label(x + 74, ry, text(size: 7.9pt, f1))
    }
    label(x + 45, y + 89, text(size: 8.0pt, cap))
  }

  let r1 = (([1], [$e$], [$g$]),)
  let r2 = (([1], [$e$], [$g$]), ([2], [$f$], [$h$]))
  let r3 = (([1], [$e$], [$g$]), ([2], [$f$], [$h$]), ([3], [$j$], [—]))
  let r4 = (([1], [$e$], [$g$]), ([2], [$f$], [$h$]), ([3], [$j$], [—]), ([4], [—], [—]))
  let r5 = (([1], [$e$], [$g$]), ([2], [$f$], [$h$]), ([3], [$j$], [—]), ([4], [—], [—]), ([5], [$m$], [$i$]))
  let r7 = (([1], [$e$], [$g$]), ([2], [$f$], [$h$]), ([3], [$j$], [—]), ([4], [$k$], [$l$]), ([5], [$m$], [$i$]))

  draw-panel(6, 4, r1, [周期 1])
  draw-panel(114, 4, r2, [周期 2])
  draw-panel(222, 4, r3, [周期 3])
  draw-panel(330, 4, r4, [周期 4])

  draw-panel(6, 106, r5, [周期 5])
  draw-panel(114, 106, r5, [周期 1、2 与 3])
  draw-panel(222, 106, r7, [周期 4])
})

// ---------------------------------------------------------------------------
// 图 12.17(b)：该循环的 CFG（PDF p. 682 / 原书 p. 656）
// ---------------------------------------------------------------------------
#let ch12-p2-fig-12-17-b = diagram(102, 232, width: 74%, {
  let bx = 12
  let bw = 38
  let cx = bx + bw / 2
  let rx = bx + bw

  let boxes = (
    (4, 9),
    (20, 9),
    (36, 9),
    (52, 24),
    (84, 42),
    (134, 76),
    (218, 10),
  )

  for (yy, hh) in boxes {
    at(bx, yy, rect(
      width: bw * 1pt,
      height: hh * 1pt,
      fill: white,
      stroke: 0.75pt + black,
      radius: 3pt,
    ))
  }

  // 顺序落空箭头
  for i in range(boxes.len() - 1) {
    let (y1, h1) = boxes.at(i)
    let (y2, _) = boxes.at(i + 1)
    arrow((cx, y1 + h1), (cx, y2), pen: 0.6pt, size: 3.3)
  }

  // 5 条序言延迟槽跳转边进入 LOOP (Box 6) 顶部右侧
  let ty = 138
  _ch12-p2-round-poly(((rx, 122), (rx + 8, 122), (rx + 8, ty), (rx, ty)), r: 4, pen: 0.58pt, size: 3.3)
  _ch12-p2-round-poly(((rx, 72), (rx + 14, 72), (rx + 14, ty), (rx, ty)), r: 4, pen: 0.58pt, size: 3.3)
  _ch12-p2-round-poly(((rx, 40.5), (rx + 20, 40.5), (rx + 20, ty), (rx, ty)), r: 4, pen: 0.58pt, size: 3.3)
  _ch12-p2-round-poly(((rx, 24.5), (rx + 26, 24.5), (rx + 26, ty), (rx, ty)), r: 4, pen: 0.58pt, size: 3.3)
  _ch12-p2-round-poly(((rx, 8.5), (rx + 32, 8.5), (rx + 32, ty), (rx, ty)), r: 4, pen: 0.58pt, size: 3.3)

  // 循环核心自身回边（Box 6 底部右侧 -> 顶部右侧）
  _ch12-p2-round-poly(((rx, 204), (rx + 20, 204), (rx + 20, ty), (rx, ty)), r: 4, pen: 0.58pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 12.5.3 节边注图：原循环的 CFG（PDF p. 683 / 原书 p. 657）
// ---------------------------------------------------------------------------
#let ch12-p2-mfig-orig-loop-cfg = diagram(106, 68, width: 34%, {
  at(28, 22, rect(width: 38pt, height: 22pt, fill: white, stroke: 0.7pt + black, radius: 3pt))
  arrow((47, 4), (47, 22), pen: 0.6pt, size: 3.3)
  arrow((47, 44), (47, 62), pen: 0.6pt, size: 3.3)
  _ch12-p2-round-poly(((66, 38), (78, 38), (78, 28), (66, 28)), r: 4, pen: 0.6pt, size: 3.3)
})

// ---------------------------------------------------------------------------
// 图 12.18：习题 7 的 CFG（PDF p. 686 / 原书 p. 660）
// ---------------------------------------------------------------------------
#let ch12-p2-fig-12-18 = diagram(200, 186, width: 58%, {
  let b0 = (86, 14)
  let b1 = (48, 42)
  let b5 = (124, 42)
  let b2 = (24, 70)
  let b3 = (72, 70)
  let b6 = (100, 70)
  let b7 = (148, 70)
  let b4 = (48, 98)
  let b8 = (124, 98)
  let b9 = (100, 126)
  let b10 = (148, 126)
  let b11 = (124, 154)

  for (p, nm) in (
    (b0, [$B_0$]),
    (b1, [$B_1$]),
    (b5, [$B_5$]),
    (b2, [$B_2$]),
    (b3, [$B_3$]),
    (b6, [$B_6$]),
    (b7, [$B_7$]),
    (b4, [$B_4$]),
    (b8, [$B_8$]),
    (b9, [$B_9$]),
    (b10, [$B_(10)$]),
    (b11, [$B_(11)$]),
  ) {
    label(p.at(0), p.at(1), _ch12-p2-lbl(nm))
  }

  arrow(b0, b1, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b0, b5, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b2, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b1, b3, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b2, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b3, b4, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow((48, 107), (48, 126), pen: 0.6pt, size: 3.5)

  arrow(b5, b6, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b5, b7, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b6, b8, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b7, b8, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b8, b9, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b8, b10, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b9, b11, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow(b10, b11, gap: 9.5, pen: 0.6pt, size: 3.5)
  arrow((121, 163), (121, 181), pen: 0.6pt, size: 3.5)

  // 循环闭合回边 B_11 -> B_5
  _ch12-p2-round-poly(
    ((128, 162), (128, 174), (184, 174), (184, 22), (129, 22), (129, 34)),
    r: 10,
    pen: 0.6pt,
    size: 3.5,
  )

  label(61, 21, _ch12-p2-num("15"))
  label(111, 21, _ch12-p2-num("20"))
  label(27, 50, _ch12-p2-num("5"))
  label(68, 50, _ch12-p2-num("10"))
  label(27, 88, _ch12-p2-num("5"))
  label(68, 88, _ch12-p2-num("10"))
  label(37, 117, _ch12-p2-num("15"))

  label(99, 50, _ch12-p2-num("250"))
  label(149, 50, _ch12-p2-num("750"))
  label(99, 88, _ch12-p2-num("250"))
  label(149, 88, _ch12-p2-num("750"))
  label(98, 106, _ch12-p2-num("520"))
  label(150, 106, _ch12-p2-num("480"))
  label(98, 144, _ch12-p2-num("520"))
  label(150, 144, _ch12-p2-num("480"))
  label(110, 172, _ch12-p2-num("20"))
  label(156, 166, _ch12-p2-num("980"))
})

// ---------------------------------------------------------------------------
// 习题 5 边注图：CFG 片段（PDF p. 686 / 原书 p. 660）
// ---------------------------------------------------------------------------
#let ch12-p2-mfig-ex5 = diagram(128, 100, width: 42%, {
  label(36, 16, _ch12-p2-lbl([$B_0:$]))
  at(48, 6, rect(width: 22pt, height: 28pt, fill: white, stroke: 0.65pt + black, radius: 3pt))
  label(59, 14, _ch12-p2-mono("a"))
  label(59, 26, _ch12-p2-mono("b"))

  label(16, 72, _ch12-p2-lbl([$B_1:$]))
  at(28, 60, rect(width: 22pt, height: 28pt, fill: white, stroke: 0.65pt + black, radius: 3pt))
  label(39, 68, _ch12-p2-mono("c"))
  label(39, 80, _ch12-p2-mono("d"))

  label(66, 72, _ch12-p2-lbl([$B_2:$]))
  at(78, 60, rect(width: 22pt, height: 28pt, fill: white, stroke: 0.65pt + black, radius: 3pt))
  label(89, 74, _ch12-p2-mono("e"))

  arrow((54, 34), (40, 60), pen: 0.6pt, size: 3.4)
  arrow((64, 34), (86, 60), pen: 0.6pt, size: 3.4)
})
