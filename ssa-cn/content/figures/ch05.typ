#import "cfg.typ": *

// 第 5 章插图（原书 pp. 59–65）。坐标照原图量取，单位 pt。

#let m(body) = text(size: 8pt, body)
#let lb(x, y, body) = label(x, y, text(size: 8pt, body))

// 图 5.1：溢出的副作用引入了第二个定值。
#let fig-5-1 = fig(330, 152, {
  let (ox, oy) = (5, -88)
  let B(x, y, w, h, body) = bb(bx(x + ox, y + oy, w, h), m(body), inset: 3pt)
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy)
  let spill(i) = lines($X <- #raw("spill") x_0$, h(0.6em) + $dots.v$, $x_0 <- #raw("reload") X$)
  B(21.3, 91.6, 39.3, 13.9, $x_0 <- dots$)
  B(-1.4, 139.9, 39.3, 13.9, $dots <- x_0$)
  B(44.0, 139.9, 39.3, 13.9, $dots <- x_0$)
  B(21.3, 188.2, 39.3, 25.2, $dots <- x_0$)
  S(37.6, 105.7, 22.8, 137.0)
  S(44.3, 105.7, 59.0, 137.0)
  S(21.2, 154.0, 34.4, 185.3)
  S(60.6, 154.0, 47.5, 185.3)
  for (dx, last) in ((97.1, $dots <- x_0$), (216.9, lines($x_2 <- phi.alt(x_0, x_1)$, $dots <- x_2$))) {
    B(21.3 + dx, 91.6, 39.3, 13.9, $x_0 <- dots$)
    B(-1.4 + dx, 139.9, 39.3, 13.9, $dots <- x_0$)
    B(44 + dx, 125.8, 62.0, 40.3, spill(0))
    B(21.3 + dx, 188.2, if dx > 200 { 56.3 } else { 39.3 }, 25.2, last)
    S(37.6 + dx, 105.7, 22.8 + dx, 137.0)
    S(46.1 + dx, 105.7, 58.6 + dx, 123.1)
    S(21.2 + dx, 154.0, 34.4 + dx + (if dx > 200 { 5 } else { 0 }), 185.3)
    S(62.4 + dx, 166.3, 50.5 + dx, 185.5)
  }
  subcap(42.6 + ox, 226 + oy, [(a) 原程序])
  subcap(151.2 + ox, 226 + oy, [(b) 溢出 $x_0$，SSA 被破坏])
  subcap(271 + ox, 226 + oy, [(c) 重建后的 SSA])
})

// 图 5.2：删除不必要的 $phi.alt$ 函数。
#let fig-5-2 = fig(300, 212, {
  let (ox, oy) = (-25, 2)
  let ys = (8.8, 51.4, 94.0, 136.6, 179.2)
  for (dx, bodies) in ((0, ($x <- dots$, [], [], [], $dots <- x$)), (125.3, ($x_0 <- dots$, $x_2 <- phi.alt(x_0, x_1)$, $x_1 <- phi.alt(x_2, x_1)$, [], $dots <- x$))) {
    for (i, y) in ys.enumerate() {
      bb(bx(62.5 + dx + ox, y + oy, 62.0, 13.9), m(bodies.at(i)), inset: 3pt)
      lb(55 + dx + ox, y + 7 + oy, emph(("A", "B", "C", "D", "E").at(i)))
    }
    let S(x1, y1, x2, y2) = sa(x1 + dx, y1, x2 + dx, y2, ox: ox, oy: oy)
    S(93.5, 22.8, 93.5, 48.2)
    S(93.5, 65.4, 93.5, 90.8)
    S(93.5, 108.1, 93.5, 133.4)
    S(93.5, 150.7, 93.5, 176.0)
    let P(..pts) = path-arrow(..pts.pos().map(p => (p.at(0) + dx + ox, p.at(1) + oy)), pen: 0.55pt)
    P((99.2, 150.7), (99.2, 162), (144.5, 162), (144.5, 39.8), (99.4, 39.8), (99.4, 48.2))
    P((99.2, 108.1), (99.2, 119.4), (135.5, 119.4), (135.5, 82.5), (99.2, 82.5), (99.2, 90.8))
  }
  subcap(93.5 + ox, 206 + oy, [(a) 原程序])
  subcap(218.8 + ox, 206 + oy, [(b) 不必要的 $phi.alt$ 函数])
})

// 图 5.3：不可约的 (∗) 图。
#let fig-5-3 = fig(260, 62, {
  let (ox, oy) = (-62, 3)
  let a = bx(127.4 + ox, 0.5 + oy, 62.0, 13.9)
  let b = bx(65.0 + ox, 43.1 + oy, 62.0, 13.9)
  let c = bx(189.8 + ox, 43.1 + oy, 62.0, 13.9)
  bb(a, m($x_0 <- dots$), inset: 3pt)
  bb(b, m($x_2 <- phi.alt(x_0, x_1)$), inset: 3pt)
  bb(c, m($x_1 <- phi.alt(x_2, x_0)$), inset: 3pt)
  sa(148.0 + ox, 14.5 + oy, 108.9 + ox, 41.2 + oy)
  sa(168.9 + ox, 14.5 + oy, 207.9 + ox, 41.2 + oy)
  cubic-arrow((189.6 + ox, 50 + oy), (172.4 + ox, 32.8 + oy), (144.4 + ox, 32.8 + oy), (129.3 + ox, 47.9 + oy))
  cubic-arrow((127.2 + ox, 50 + oy), (144.4 + ox, 67.2 + oy), (172.4 + ox, 67.2 + oy), (187.5 + ox, 52.1 + oy))
}, grow: (0, 0, 0, 5))
