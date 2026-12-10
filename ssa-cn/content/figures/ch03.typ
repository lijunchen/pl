#import "cfg.typ": *

// 第 3 章插图（原书 pp. 28–41）。坐标照原图量取，单位 pt。

#let m(body) = text(size: 8pt, body)
#let lb(x, y, body) = label(x, y, text(size: 7.5pt, body))

// 贯穿全章的示例 CFG（图 3.1、3.2、3.4）：给出各基本块的框与内容。
// 边：entry→A，A→B，A→C，B→D，C→D，D→E，D→A（左侧回边），C→E（右侧绕行）。
#let running(entry, a, b, c, d, e, bodies, h, names: (r: (0, 0), A: (0, 0), B: (0, 0), C: (0, 0), D: (0, 0), E: (0, 0)), loop-x: 67.8, right-x: 172.5, w: 200, extra: none) = fig(w, h, {
  extra
  bb(entry, m([entry]), al: center)
  bb(a, m(bodies.A))
  bb(b, m(bodies.B))
  bb(c, m(bodies.C))
  bb(d, m(bodies.D))
  bb(e, m(bodies.E))
  for (k, p) in names { lb(p.at(0), p.at(1), if k == "r" { [r] } else { $#k$ }) }
  // entry → A
  sa(a.x, entry.y + entry.h / 2, a.x, a.y - a.h / 2)
  sa(a.x - 5, a.y + a.h / 2, b.x + 3, b.y - b.h / 2)
  sa(a.x + 5, a.y + a.h / 2, c.x - 4, c.y - c.h / 2)
  sa(b.x + 3, b.y + b.h / 2, d.x - 7, d.y - d.h / 2)
  sa(c.x - 6, c.y + c.h / 2, d.x + 13, d.y - d.h / 2)
  sa(e.x, d.y + d.h / 2, e.x, e.y - e.h / 2)
  // D → A 回边：从 D 底部左侧向下、向左、向上，再从上方进入 A。
  let lx = d.x - d.w / 2 + 8.3
  let yb = d.y + d.h / 2 + 11.3
  let yt = a.y - a.h / 2 - 13.8
  path-arrow((lx, d.y + d.h / 2), (lx, yb), (loop-x, yb), (loop-x, yt), (lx, yt), (lx, a.y - a.h / 2))
  // C → E：沿 C 右下方向下，再向左进入 E。
  let ey = e.y - e.h / 2 + 3
  path-arrow((right-x, c.y + c.h / 2), (right-x, ey), (e.x + e.w / 2, ey))
})

#let fig-3-1 = running(
  bx(111.9, 15.7, 47.8, 13.9), bx(104.9, 52.6, 62.0, 13.9), bx(85.0, 89.5, 42.2, 20.8),
  bx(144.6, 89.5, 42.2, 32.1), bx(104.9, 133.4, 62.0, 13.9), bx(111.9, 170.4, 47.8, 23.4),
  (A: [], B: lines($y <- 0$, $x <- 0$), C: lines($"tmp" <- x$, $x <- y$, $y <- "tmp"$),
   D: $x <- f(x, y)$, E: align(center + bottom, $"ret" x$)),
  198,
  names: (r: (121.2, 10), A: (123.3, 47), B: (90, 84), C: (187.4, 84), D: (114.6, 128), E: (118.7, 165)),
)

#let fig-3-2 = running(
  bx(111.9, 15.7, 47.8, 13.9), bx(104.9, 52.6, 62.0, 13.9), bx(85.0, 89.5, 42.2, 20.8),
  bx(144.6, 89.5, 42.2, 32.1), bx(104.9, 133.4, 62.0, 23.2), bx(104.9, 179.7, 62.0, 33.3),
  (A: align(center, $x <- phi.alt(x, x)$), B: lines($y <- 0$, $x <- 0$), C: lines($"tmp" <- x$, $x <- y$, $y <- "tmp"$),
   D: lines($x <- phi.alt(x, x)$, $x <- f(x, y)$), E: lines(h(0.8em) + $x <- phi.alt(x, x)$, [], h(2.6em) + $"ret" x$)),
  217,
  names: (r: (121.2, 10), A: (123.3, 47), B: (90, 84), C: (187.4, 84), D: (110, 128), E: (113.7, 173)),
)

#let fig-3-4-cfg = running(
  bx(54.5, 9.5, 47.8, 13.9), bx(47.4, 46.4, 62.0, 23.2), bx(27.5, 92.7, 42.2, 22.3),
  bx(87.1, 92.7, 42.2, 33.1), bx(47.4, 138.1, 62.0, 33.2), bx(47.4, 194.3, 62.0, 41.6),
  (A: lines($x_1 <- phi.alt(x_5, bot)$, $y_1 <- phi.alt(y_4, bot)$),
   B: lines($y_2 <- 0$, $x_2 <- 0$),
   C: lines($"tmp" <- x_1$, $x_3 <- y_1$, $y_3 <- "tmp"$),
   D: lines($x_4 <- phi.alt(x_2, x_3)$, $y_4 <- phi.alt(y_2, y_3)$, $x_5 <- f(x_4, y_4)$),
   E: lines($x_6 <- phi.alt(x_5, x_3)$, $y_5 <- phi.alt(y_4, y_3)$, h(2.2em) + $"ret" x_6$)),
  245,
  names: (r: (63.8, 3.8), A: (61.2, 40.8), B: (31.8, 87), C: (130.5, 87), D: (41.2, 134.8), E: (52.1, 188.7)),
  loop-x: 10.4, right-x: 115, w: 140,
  // 指令标号 $l_i$ 标在框左侧。
  extra: for (x, y, i) in ((41.5, 52.5, 1), (22.5, 108.3, 2), (82.6, 98.9, 3), (82.6, 108.8, 4), (41.3, 144.4, 5), (41.3, 164.2, 6), (43.4, 204.8, 7), (41.8, 224.8, 8)) {
    lb(x, y, $l_#i$)
  },
)

// 图 3.3：示例 CFG 及其 DJ 图、DF 图和 DF⁺ 图。
#let fig-3-3 = fig(330, 128, {
  let (ox, oy) = (4, 6)
  // (a) CFG：扁圆角框，粗框表示需插入 $phi.alt$ 函数的基本块。
  let pill(x, y, thick: false, body: []) = bb(bx(x + ox, y + oy, 28.7, 8.3), text(size: 7pt, body), radius: 4pt, pen: if thick { 1.5pt } else { 0.6pt }, inset: 2pt)
  pill(1.2, 5.4)
  pill(31.9, 20.7)
  pill(62.5, 36.1, body: $x <- dots$)
  pill(62.5, 51.5)
  pill(31.6, 67.1, thick: true)
  pill(31.6, 82.7)
  pill(0.8, 98.3, thick: true)
  for (x, y, n) in ((7.1, 1, "A"), (27.4, 25, "B"), (58, 40.5, "C"), (57.6, 55.8, "D"), (37.4, 62.5, "E"), (27.5, 87, "F"), (6, 93.5, "G")) {
    lb(x + ox, y + oy, n)
  }
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy, pen: 0.5pt)
  S(24.1, 13.8, 35.0, 19.3)
  S(15.6, 13.8, 15.1, 94.9)
  S(54.7, 29.2, 65.6, 34.7)
  S(46.2, 29.2, 46.0, 63.7)
  S(76.8, 44.4, 76.8, 50.5)
  S(68.4, 59.9, 57.6, 65.4)
  S(46, 75.4, 46, 81.5)
  S(37.5, 91.1, 26.7, 96.6)
  // (b)–(d)：以小圆角框表示节点。
  let N = (A: (121.7, 5.9), G: (105.6, 34.3), B: (137.8, 34.3), E: (121.7, 62.8), C: (153.9, 62.8), F: (121.7, 91.2), D: (153.9, 91.2))
  let node(k, dx) = { let (x, y) = N.at(k); bx(x + dx + ox, y + oy, 12.9, 13.9) }
  let gray = luma(55%)
  let E(k1, k2, dx, color: black, pen: 0.55pt) = {
    let a = node(k1, dx)
    let b = node(k2, dx)
    let p = border(a, (b.x, b.y))
    let q = border(b, (a.x, a.y))
    sa(p.at(0), p.at(1), q.at(0), q.at(1), color: color, pen: pen)
  }
  for (i, dx) in (0, 77.4, 154.9).enumerate() {
    for k in N.keys() { bb(node(k, dx), text(size: 7.5pt, k), al: center, inset: 1pt) }
  }
  // (b) DJ 图：灰色为 D 边（自上而下），黑色为 J 边。
  for (u, v) in (("A", "G"), ("A", "B"), ("B", "E"), ("B", "C"), ("E", "F"), ("C", "D")) { E(u, v, 0, color: gray) }
  E("D", "E", 0)
  cubic-arrow((122.4 + ox, 91.4 + oy), (114, 75), (109, 60), (112.2 + ox, 48.4 + oy))
  // (c) DF 图。
  let dx = 77.4
  E("B", "G", dx, pen: 1.1pt)
  E("E", "G", dx, pen: 1.1pt)
  E("C", "E", dx, pen: 1.1pt)
  E("D", "E", dx)
  cubic-arrow((122.4 + dx + ox, 91.4 + oy), (114 + dx, 75), (109 + dx, 60), (112.2 + dx + ox, 48.4 + oy))
  // (d) DF⁺ 图。
  let dx = 154.9
  E("B", "G", dx, pen: 1.1pt)
  E("E", "G", dx, pen: 1.1pt)
  E("C", "E", dx, pen: 1.1pt)
  E("D", "E", dx)
  E("C", "G", dx, pen: 1.1pt)
  cubic-arrow((166.8 + dx + ox, 91.4 + oy), (155 + dx, 70), (138 + dx, 55), (118.5 + dx + ox, 46 + oy), pen: 1.1pt)
  cubic-arrow((122.4 + dx + ox, 91.4 + oy), (114 + dx, 75), (109 + dx, 60), (112.2 + dx + ox, 48.4 + oy))
  for (x, t) in ((45.5, [(a) CFG]), (135, [(b) DJ 图]), (212.4, [(c) DF 图]), (289.8, [(d) DF#super[+] 图])) {
    subcap(x + ox, 118.4 + oy, t)
  }
})

// 图 3.5：SSA 图化简的 T1 与 T2 改写规则。
#let wavy(x, y, body) = {
  label(x, y - 6, text(size: 7pt, body))
  label(x, y + 1.5, text(size: 11pt, sym.arrow.squiggly))
}
#let fig-3-5 = fig(290, 228, {
  let (ox, oy) = (-30, 2)
  let B(x, y, w, h, body) = bb(bx(x + ox, y + oy, w, h), m(body), al: center)
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy)
  B(68.4, 1.5, 47.7, 17.4, $a_j <- dots$)
  B(212.2, 1.5, 47.7, 17.4, $a_j <- dots$)
  B(45.0, 43.1, 94.5, 20.2, $a_i <- phi.alt(dots, a_j, a_i)$)
  B(196.6, 43.1, 79.1, 20.2, $a_i <- phi.alt(dots, a_j)$)
  S(44.5, 31.8, 56.6, 43.8)
  S(92.2, 19.1, 92.2, 39.9)
  S(85.5, 63.4, 74.0, 80.8)
  S(193.8, 31.8, 205.9, 43.8)
  S(236.1, 19.1, 236.1, 39.9)
  S(229.4, 63.3, 217.9, 80.8)
  cubic-arrow((116.5 + ox, 62.1 + oy), (161.9 + ox, 78.6 + oy), (161.9 + ox, 27.8 + oy), (119.4 + ox, 43.3 + oy))
  wavy(169.6 + ox, 52 + oy, $T 1(a_i)$)
  B(72.3, 125.0, 47.7, 17.4, $a_j <- dots$)
  B(199.6, 125.0, 47.7, 17.4, $a_j <- dots$)
  B(48.4, 166.6, 95.5, 20.2, $a_i <- phi.alt(a_j, dots, a_j)$)
  B(46.0, 207.9, 45.4, 15.6, $dots <- a_i$)
  B(100.9, 207.9, 45.4, 15.6, $dots <- a_i$)
  B(172.9, 207.9, 46.4, 17.4, $dots <- a_j$)
  B(227.7, 207.9, 46.4, 17.4, $dots <- a_j$)
  segment((96.1 + ox, 110.6 + oy), (96.1 + ox, 124.8 + oy), pen: 0.55pt)
  segment((223.5 + ox, 110.6 + oy), (223.5 + ox, 124.8 + oy), pen: 0.55pt)
  S(83.3, 141.2, 74.7, 146.3)
  S(96.1, 142.6, 96.1, 163.4)
  cubic-arrow((89.0 + ox, 142.2 + oy), (82.9 + ox, 149.5 + oy), (81.5 + ox, 159.3 + oy), (85.7 + ox, 164.3 + oy))
  cubic-arrow((103.3 + ox, 142.2 + oy), (109.4 + ox, 149.5 + oy), (110.8 + ox, 159.3 + oy), (106.6 + ox, 164.3 + oy))
  S(89.0, 186.9, 75.9, 205.5)
  S(103.3, 186.9, 116.4, 205.5)
  S(210.7, 141.2, 202.0, 146.3)
  S(220.6, 142.5, 199.9, 204.9)
  S(226.4, 142.5, 247.1, 204.9)
  wavy(174.5 + ox, 176 + oy, $T 2(a_i)$)
})
