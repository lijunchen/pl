#import "cfg.typ": *
#import "drawing.typ": head as drawing-head

// 第 6 章插图（原书 pp. 72–89）。坐标照原图量取，单位 pt。

#let m(body) = text(size: 8pt, body)
#let lb(x, y, body) = label(x, y, text(size: 8pt, body))
#let B(x, y, w, h, body, ox: 0, oy: 0, al: left) = bb(bx(x + ox, y + oy, w, h), m(body), inset: 3pt, al: al)

// 图 6.1：代码 (6.8) 的控制流图与 SSA 表示。
#let fig-6-1 = fig(300, 170, {
  let (ox, oy) = (-30, -8)
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy)
  // (a)
  sa(96.9, 50.5, 96.9, 19.6, ox: ox, oy: oy)
  lb(102 + ox, 35 + oy, $y$)
  B(72.9, 53.7, 47.8, 22.5, lines($x <- 4$, $#raw("if") (y > 0)$), ox: ox, oy: oy, al: center)
  B(47.4, 99.2, 47.8, 13.9, $z <- y times 2$, ox: ox, oy: oy)
  B(98.5, 99.2, 47.8, 13.9, $z <- 3$, ox: ox, oy: oy)
  B(65.9, 136.2, 62.0, 13.9, $#raw("return") z times x$, ox: ox, oy: oy, al: center)
  S(89.8, 76.3, 77.3, 96.5)
  S(103.9, 76.3, 116.4, 96.5)
  S(76.2, 113.3, 90.2, 133.5)
  S(117.5, 113.3, 103.5, 133.5)
  subcap(96.9 + ox, 162 + oy, [(a)])
  // (b)
  sa(223.6, 43.0, 223.6, 12.1, ox: ox, oy: oy)
  lb(229 + ox, 27.5 + oy, $y$)
  B(199.7, 46.2, 47.8, 22.5, lines($x <- 4$, $#raw("if") (y > 0)$), ox: ox, oy: oy, al: center)
  B(174.1, 91.7, 47.8, 13.9, $z_1 <- y times 2$, ox: ox, oy: oy)
  B(225.2, 91.7, 47.8, 13.9, $z_2 <- 3$, ox: ox, oy: oy)
  B(192.6, 128.7, 62.0, 21.4, lines($z <- phi.alt(z_1, z_2)$, $#raw("return") z times x$), ox: ox, oy: oy)
  S(216.5, 68.8, 204.1, 89.0)
  S(230.7, 68.8, 243.2, 89.0)
  S(202.5, 105.8, 215.2, 125.9)
  S(244.7, 105.8, 232.0, 125.9)
  subcap(223.6 + ox, 162 + oy, [(b)])
})

// 第 6.2–6.5 图共用的三块 CFG：b1 → b2（自环）→ b3。
// b2 的循环回边从 b2 右下角绕到下方再回到 b2 左侧。
#let tt8(s) = text(size: 7.5pt, raw(s))
#let run3(ox, oy, b1, b2, b3, y-arrow, y-loop, b2h, b3box, y-bot) = {
  let (b2x, b2y) = (92.9, y-arrow - 36.4)
  B(10.6, y-arrow - 16.4, 47.8, 32.6, b1, ox: ox, oy: oy)
  lb(11 + ox, y-arrow - 22.6 + oy, $b_1$)
  B(b2x, b2.at(0), 62.0, b2h, b2.at(1), ox: ox, oy: oy)
  lb(b2x - 5 + ox, b2.at(0) - 6 + oy, $b_2$)
  B(..b3box, b3, ox: ox, oy: oy)
  lb(b3box.at(0) + 2 + ox, b3box.at(1) - 7 + oy, $b_3$)
  sa(58.6, y-arrow, 89.7, y-arrow, ox: ox, oy: oy)
  sa(155.1, y-arrow, b3box.at(0) - 3.2, y-arrow, ox: ox, oy: oy)
  label(172 + ox, y-arrow - 5 + oy, tt8("true"))
  path-arrow((155.1 + ox, y-loop + oy), (166.4 + ox, y-loop + oy), (166.4 + ox, y-bot + oy), (81.3 + ox, y-bot + oy), (81.3 + ox, y-loop + oy), (89.7 + ox, y-loop + oy), pen: 0.55pt)
  label(181 + ox, y-loop + 11 + oy, tt8("false"))
}
#let domchain(x, y0, names, gap: 37) = {
  for (i, n) in names.enumerate() {
    bb(bx(x, y0 + i * gap, 13.4, 13.9), m(n), inset: 2pt, al: center)
    if i > 0 { polyline((x + 6.7, y0 + (i - 1) * gap + 14), (x + 6.7, y0 + i * gap), pen: 0.55pt) }
  }
}

// 图 6.2：运行实例。
#let fig-6-2 = fig(300, 66, {
  let (ox, oy) = (-40, 6)
  B(47.2, 10.9, 47.8, 32.6, lines($v <- 1$, $z <- 8$, $y <- 4$), ox: ox, oy: oy)
  lb(47.5 + ox, 4 + oy, $b_1$)
  B(129.4, 6.7, 62.0, 41.2, lines($x <- 5 + y$, $y <- x times z$, $x <- x - 1$, $#raw("if") (x = 0)$), ox: ox, oy: oy)
  lb(132.6 + ox, 0 + oy, $b_2$)
  B(225.8, 17.2, 53.5, 20.1, lines($w <- v + y$, $#raw("return") w$), ox: ox, oy: oy)
  lb(235.3 + ox, 10.5 + oy, $b_3$)
  sa(95.2, 27.3, 126.2, 27.3, ox: ox, oy: oy)
  sa(191.6, 27.3, 222.6, 27.3, ox: ox, oy: oy)
  label(208.6 + ox, 22 + oy, tt8("true"))
  path-arrow((191.6 + ox, 36.7 + oy), (202.9 + ox, 36.7 + oy), (202.9 + ox, 59.4 + oy), (117.9 + ox, 59.4 + oy), (117.9 + ox, 36.7 + oy), (126.2 + ox, 36.7 + oy), pen: 0.55pt)
  label(217 + ox, 48 + oy, tt8("false"))
})

// 图 6.3：剪枝（非最小）SSA 形式。
#let fig-6-3 = fig(320, 140, {
  let (ox, oy) = (0, -22)
  run3(ox, oy,
    lines($v_1 <- 1$, $z_1 <- 8$, $y_1 <- 4$),
    (34.9, lines($v_2 <- phi.alt(v_1, v_2)$, $z_2 <- phi.alt(z_1, z_2)$, $y_2 <- phi.alt(y_1, y_3)$, $x_1 <- 5 + y_2$, $y_3 <- x_1 times z_2$, $x_2 <- x_1 - 1$, $#raw("if") (x_2 = 0)$)),
    lines($y_4 <- phi.alt(y_3)$, $v_3 <- phi.alt(v_2)$, $w_1 <- v_3 + y_4$, $#raw("return") w_1$),
    71.3, 96.5, 72.7, (189.3, 49.9, 53.5, 42.8), 119.1)
  domchain(286.5 + ox, 31.4 + oy, ($b_1$, $b_2$, $b_3$))
  subcap(124 + ox, 132 + oy, [(a) CFG])
  subcap(293 + ox, 132 + oy, [(b) 支配树])
})

// 图 6.4：$lambda$ 消去之后的 SSA 代码。
#let fig-6-4 = fig(320, 110, {
  let (ox, oy) = (0, -58)
  run3(ox, oy,
    lines($v_1 <- 1$, $z_1 <- 8$, $y_1 <- 4$),
    (85.7, lines($y_2 <- phi.alt(y_1, y_3)$, $x_1 <- 5 + y_2$, $y_3 <- x_1 times z_1$, $x_2 <- x_1 - 1$, $#raw("if") (x_2 = 0)$)),
    $#raw("return") w_1$,
    112.1, 127.3, 52.8, (189.3, 105.1, 53.5, 13.9), 150.0)
  domchain(286.5 + ox, 62.2 + oy, ($b_1$, $b_2$, $b_3$))
  subcap(124 + ox, 162 + oy, [(a) CFG])
  subcap(293 + ox, 162 + oy, [(b) 支配树])
})

// 图 6.5：闭环形式 (a) 与循环展开形式 (b)。
#let fig-6-5 = fig(330, 282, {
  let (ox, oy) = (0, 10)
  // (a)
  run3(ox + 16.8, oy - 10.2,
    lines($v_1 <- 1$, $z_1 <- 8$, $y_1 <- 4$),
    (34.8, lines($y_2 <- phi.alt(y_1, y_4)$, $x_1 <- 5 + y_2$, $y_4 <- x_1 times z_1$, $x_2 <- x_1 - 1$, $#raw("if") (x_2 = 0)$)),
    lines($y_3 <- phi.alt(y_4)$, $w_1 <- v_1 + y_3$, $#raw("return") w_1$),
    61.2, 76.4, 52.8, (189.3, 44.8, 53.5, 32.8), 99.1)
  domchain(285.6 + ox, 1.2 + oy, ($b_1$, $b_2$, $b_3$))
  subcap(160.5 + ox, 101 + oy, [(a) 闭环形式])
  // (b)
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy)
  B(8.2, 141.3, 47.8, 32.6, lines($v_1 <- 1$, $z_1 <- 8$, $y_1 <- 4$), ox: ox, oy: oy)
  lb(8.5 + ox, 134.6 + oy, $b_1$)
  B(90.4, 131.1, 62.0, 53.0, lines($y_2 <- phi.alt(y_1, y'_4)$, $x_1 <- 5 + y_2$, $y_4 <- x_1 times z_1$, $x_2 <- x_1 - 1$, $#raw("if") (x_2 = 0)$), ox: ox, oy: oy)
  lb(87.6 + ox, 124.4 + oy, $b_2$)
  B(186.8, 141.1, 53.5, 33.1, lines($y_3 <- phi.alt(y_4, y'_4)$, $w_1 <- v_1 + y_3$, $#raw("return") w_1$), ox: ox, oy: oy)
  lb(189.8 + ox, 134.3 + oy, $b_3$)
  B(182.6, 197.2, 62.0, 54.2, lines($y'_2 <- phi.alt(y_4)$, $x'_1 <- 5 + y'_2$, $y'_4 <- x'_1 times z_1$, $x'_2 <- x'_1 - 1$, $#raw("if") (x'_2 = 0)$), ox: ox, oy: oy)
  lb(248.5 + ox, 190.5 + oy, $b'_2$)
  S(56.2, 157.6, 87.2, 157.6)
  S(152.6, 157.6, 183.6, 157.6)
  label(169.6 + ox, 152 + oy, tt8("true"))
  path-arrow((152.6 + ox, 173 + oy), (164 + ox, 173 + oy), (164 + ox, 208.4 + oy), (179.4 + ox, 208.4 + oy), pen: 0.55pt)
  label(150 + ox, 194 + oy, tt8("false"))
  S(213.6, 197.0, 213.6, 177.3)
  label(202 + ox, 185 + oy, tt8("true"))
  path-arrow((182.4 + ox, 224.3 + oy), (78.9 + ox, 224.3 + oy), (78.9 + ox, 173 + oy), (87.2 + ox, 173 + oy), pen: 0.55pt)
  label(141 + ox, 229.5 + oy, tt8("false"))
  // 支配树
  let T(x, y, body) = bb(bx(x + ox, y + oy, 13.4, 13.9), m(body), inset: 2pt, al: center)
  T(294.2, 140.6, $b_1$)
  T(294.2, 177.6, $b_2$)
  T(280.4, 214.5, $b'_2$)
  T(308.0, 214.5, $b_3$)
  polyline((300.9 + ox, 154.7 + oy), (300.9 + ox, 177.4 + oy), pen: 0.55pt)
  polyline((298.2 + ox, 191.6 + oy), (289.8 + ox, 214.3 + oy), pen: 0.55pt)
  polyline((303.5 + ox, 191.6 + oy), (312.0 + ox, 214.3 + oy), pen: 0.55pt)
  subcap(160.5 + ox, 262 + oy, [(b) 循环展开形式])
})

// 图 6.6：可约流图的放置示例。
#let fig-6-6 = fig(300, 140, {
  let (ox, oy) = (5, 3)
  let T(x, y, w, body) = bb(bx(x + ox, y + oy, w, 13.9), m(body), inset: 2pt, al: center)
  let S(x1, y1, x2, y2, dashed: false) = sa(x1, y1, x2, y2, ox: ox, oy: oy, dashed: dashed)
  let P(..pts) = pts.pos().map(p => (p.at(0) + ox, p.at(1) + oy))
  // (a) CFG
  T(56.6, 0.0, 11.1, $b$)
  T(23.0, 34.1, 13.4, $b_1$)
  T(55.5, 34.1, 13.4, $b_2$)
  T(88.0, 34.1, 13.4, $b_4$)
  T(56.9, 68.2, 10.7, $g$)
  T(23.2, 102.3, 13.4, $b_5$)
  T(87.8, 102.3, 13.4, $b_3$)
  path-arrow(..P((29.7, 33.9), (29.7, 7.0), (53.4, 7.0)), pen: 0.55pt)
  S(56.4, 13.0, 38.5, 31.8)
  S(62.2, 14.1, 62.2, 30.9)
  S(68.0, 13.0, 85.8, 31.8)
  S(59.9, 14.1, 33.1, 99.3)
  path-arrow(..P((97.5, 48.2), (97.5, 55.3), (107.5, 55.3), (107.5, 24.0), (97.5, 24.0), (97.5, 31.5)), pen: 0.55pt)
  S(29.7, 48.2, 29.9, 99.1)
  S(58.8, 48.2, 34.6, 99.4)
  S(62.2, 48.2, 62.2, 65.0)
  S(94.7, 48.2, 94.5, 99.1)
  S(67.7, 81.0, 85.7, 100.0)
  subcap(67.7 + ox, 129.5 + oy, [(a) CFG])
  // (b) 支配树（实线）叠加 CFG 边（虚线）
  T(213.3, 34.1, 11.1, $b$)
  T(144.8, 68.2, 13.4, $b_1$)
  T(178.5, 68.2, 13.4, $b_2$)
  T(212.1, 68.2, 13.4, $b_3$)
  T(245.8, 68.2, 13.4, $b_4$)
  T(279.4, 68.2, 13.4, $b_5$)
  T(179.9, 102.3, 10.7, $g$)
  S(213.1, 44.0, 161.1, 70.3)
  S(213.1, 46.9, 194.2, 66.0)
  S(218.8, 48.2, 218.8, 65.0)
  S(224.6, 46.9, 243.5, 66.0)
  S(224.6, 44.0, 276.6, 70.3)
  S(185.2, 82.3, 185.2, 99.1)
  S(192.1, 75.2, 208.9, 75.2, dashed: true)
  S(245.6, 75.2, 228.7, 75.2, dashed: true)
  cubic-arrow(..P((259.4, 82.3), (273.6, 82.3), (262.5, 58.0), (254.6, 65.9)), dashed: true, pen: 0.55pt)
  cubic-arrow(..P((158.4, 79.1), (199.2, 102.7), (238.4, 102.7), (276.6, 80.6)), dashed: true, pen: 0.55pt)
  cubic-arrow(..P((192.1, 79.1), (221.5, 96.1), (249.8, 96.1), (276.6, 80.6)), dashed: true, pen: 0.55pt)
  subcap(221.4 + ox, 129.5 + oy, [(b) 支配树])
})

// 波浪箭头。
#let squiggle(x0, x1, y) = {
  let n = int((x1 - x0) / 1.4)
  let pts = range(n + 1).map(i => {
    let x = x0 + i * (x1 - x0) / n
    (x, y + 1.2 * calc.sin((x - x0) / 5.6 * 2 * calc.pi * 1rad))
  })
  polyline(..pts, pen: 0.5pt)
  drawing-head((x1 + 1.5, y), (1, 0), pen: 0.5pt, size: 3.5)
}

// 图 6.7：Steensgaard 的循环嵌套森林构造。
#let fig-6-7 = fig(330, 140, {
  let (ox, oy) = (4, 5)
  let T(x, y, w, body) = bb(bx(x + ox, y + oy, w, 13.9), m(body), inset: 2pt, al: center)
  let P(..pts) = pts.pos().map(p => (p.at(0) + ox, p.at(1) + oy))
  let C(..pts) = cubic-arrow(..P(..pts), pen: 0.55pt)
  for (k, dx) in (0, 130.1, 260.2).enumerate() {
    T(19.3 + dx, -3.3, 24.3, [entry])
    T(-0.9 + dx, 30.8, 11.2, $u$)
    T(52.5 + dx, 30.8, 10.7, $v$)
    T(-1.7 + dx, 64.9, 12.9, $w$)
    T(52.4 + dx, 64.9, 10.9, $x$)
    T(22.3 + dx, 96.0, 18.3, [exit])
    sa(25.8 + dx, 10.8, 12.2 + dx, 28.3, ox: ox, oy: oy)
    sa(36.9 + dx, 10.8, 50.5 + dx, 28.3, ox: ox, oy: oy)
    sa(10.9 + dx, 79.0, 23.4 + dx, 93.6, ox: ox, oy: oy)
    sa(52.2 + dx, 78.5, 39.4 + dx, 93.5, ox: ox, oy: oy)
    C((8.9 + dx, 44.9), (12.7 + dx, 51.6), (12.7 + dx, 58.0), (10.4 + dx, 62.1))
    C((62.0 + dx, 44.9), (65.8 + dx, 51.6), (65.8 + dx, 58.0), (63.5 + dx, 62.1))
    if k < 2 {
      C((11.4 + dx, 68.0), (25.3 + dx, 60.2), (38.5 + dx, 60.4), (49.6 + dx, 67.1))
      C((52.2 + dx, 75.1), (38.5 + dx, 83.3), (25.3 + dx, 83.5), (14.0 + dx, 77.2))
    }
    if k == 0 {
      C((0.6, 64.7), (-3.2, 58.0), (-3.2, 51.6), (-0.9, 47.5))
      C((53.7, 64.7), (49.9, 58.0), (49.9, 51.6), (52.2, 47.5))
    }
    label(31.2 + dx + ox, 123 + oy, text(size: 10pt, $G_#k$))
  }
  squiggle(70.5 + ox, 127 + ox, 54.8 + oy)
  squiggle(200.6 + ox, 257 + ox, 54.8 + oy)
  lb(100.5 + ox, 37 + oy, $({u, v, w, x},$)
  lb(100.9 + ox, 46.5 + oy, ${u, v})$)
  lb(230.6 + ox, 37 + oy, $({w, x},$)
  lb(232.2 + ox, 46.5 + oy, ${w, x})$)
})

// 图 6.8：(a) 由 CFG 充实的支配树；(b) 所得的循环嵌套森林。
#let fig-6-8 = fig(310, 104, {
  let (ox, oy) = (-16, 3)
  let T(x, y, w, body) = bb(bx(x + ox, y + oy, w, 13.9), m(body), inset: 2pt, al: center)
  let P(..pts) = pts.pos().map(p => (p.at(0) + ox, p.at(1) + oy))
  let S(x1, y1, x2, y2, dashed: false) = sa(x1, y1, x2, y2, ox: ox, oy: oy, dashed: dashed)
  let C(..pts) = cubic-arrow(..P(..pts), dashed: true, pen: 0.55pt)
  T(85.3, 4.0, 24.3, [entry])
  T(88.3, 32.4, 18.3, [exit])
  T(23.7, 60.9, 11.2, $u$)
  T(55.1, 60.9, 12.9, $w$)
  T(126.9, 60.9, 10.9, $x$)
  T(158.0, 60.9, 10.7, $v$)
  S(88.9, 18.1, 37.4, 61.0)
  S(93.0, 18.1, 67.7, 58.1)
  S(97.5, 18.1, 97.5, 29.2)
  S(101.8, 18.1, 126.4, 58.1)
  S(105.7, 18.1, 155.6, 61.1)
  S(68.3, 62.5, 86.1, 48.4, dashed: true)
  S(68.3, 67.8, 123.7, 67.8, dashed: true)
  S(126.7, 63.2, 108.5, 48.4, dashed: true)
  C((35.1, 64.4), (41.7, 60.4), (48.1, 60.2), (52.3, 62.5))
  C((54.9, 71.6), (48.1, 75.4), (41.7, 75.2), (37.6, 72.7))
  C((126.7, 71.1), (107.1, 82.7), (88.1, 82.8), (70.9, 73.1))
  C((138.0, 64.5), (144.7, 60.7), (151.2, 60.7), (155.3, 63.1))
  C((157.8, 71.0), (151.2, 74.9), (144.7, 74.9), (140.6, 72.6))
  subcap(98.7 + ox, 96 + oy, [(a)])
  // (b)
  let E(x, y, w, body) = at(x + ox, y + oy, ellipse(width: w * 1pt, height: 14.8pt, fill: white, stroke: 0.6pt, align(center + horizon, m(body))))
  E(236.6, 1.1, 27.8, $u, v$)
  E(235.6, 41.8, 29.8, $w, x$)
  T(209.3, 28.3, 11.2, $u$)
  T(280.5, 28.3, 10.7, $v$)
  T(206.8, 69.0, 12.9, $w$)
  T(281.2, 69.0, 10.9, $x$)
  polyline(..P((242.2, 14.7), (220.7, 30.8)), pen: 0.55pt)
  polyline(..P((258.7, 14.7), (280.3, 31.0)), pen: 0.55pt)
  polyline(..P((250.5, 16.1), (250.5, 41.6)), pen: 0.55pt)
  polyline(..P((241.8, 55.5), (220.0, 71.1)), pen: 0.55pt)
  polyline(..P((259.0, 55.5), (281.0, 71.7)), pen: 0.55pt)
  subcap(252 + ox, 96 + oy, [(b)])
})
