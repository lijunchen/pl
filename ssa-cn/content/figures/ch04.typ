#import "cfg.typ": *

// 第 4 章插图（原书 pp. 47–56）。坐标照原图量取，单位 pt。

#let m(body) = text(size: 8pt, body)
#let small(body) = text(size: 7.5pt, body)
#let teal = rgb("#66c1a5")
#let salmon = rgb("#fc8c61")

// 小圆角节点（DJ 图等），c 为中心。
#let node(c, body, w: 12.9, fill: white, pen: 0.6pt) = bb(nd(c.at(0), c.at(1), w, 13.9), small(body), al: center, inset: 1pt, fill: fill, pen: pen)
// 两节点之间沿中心连线的箭头。
#let link(a, b, w1: 12.9, w2: 12.9, color: black, pen: 0.5pt) = {
  let na = nd(a.at(0), a.at(1), w1, 13.9)
  let nb = nd(b.at(0), b.at(1), w2, 13.9)
  let p = border(na, b)
  let q = border(nb, a)
  sa(p.at(0), p.at(1), q.at(0), q.at(1), color: color, pen: pen)
}
// J 边：粗的弯曲箭头。
#let jedge(a, b, bend: 10, w1: 12.9, w2: 12.9, color: black, pen: 1.1pt) = {
  let na = nd(a.at(0), a.at(1), w1, 13.9)
  let nb = nd(b.at(0), b.at(1), w2, 13.9)
  let p = border(na, b)
  let q = border(nb, a)
  curved-arrow(p, q, bend: bend, pen: pen)
}

// 贯穿第 4 章的 DJ 图（图 4.1(b) 与图 4.4(b)）。
#let dj-pos = (
  "1": (245.5, 33), "2": (245.5, 58.5), "3": (214.3, 84), "11": (276.6, 84),
  "4": (183.2, 109.6), "5": (214.3, 109.6), "6": (245.5, 109.6), "8": (276.6, 109.6),
  "7": (245.5, 135.1), "9": (276.6, 135.1), "10": (276.6, 160.6),
)
#let dj-graph(dx: 0, dy: 0) = {
  let P(k) = { let (x, y) = dj-pos.at(k); (x + dx, y + dy) }
  for (u, v) in (("1", "2"), ("2", "3"), ("2", "11"), ("3", "4"), ("3", "5"), ("3", "6"), ("3", "8"), ("6", "7"), ("8", "9"), ("9", "10")) {
    link(P(u), P(v))
  }
  jedge(P("4"), P("5"), bend: 4)
  jedge(P("5"), P("6"), bend: 5)
  jedge(P("6"), P("5"), bend: 5)
  jedge(P("9"), P("6"), bend: -5)
  jedge(P("10"), P("8"), bend: 9)
  jedge(P("7"), P("2"), bend: 14)
  for (k, _) in dj-pos { node(P(k), k, w: if k.len() > 1 { 13.7 } else { 12.9 }) }
}

// 图 4.1：一个引例。
#let fig-4-1 = fig(330, 200, {
  let (ox, oy) = (6, -18)
  let lb(x, y, body) = label(x, y, small(body))
  bb(bx(49 + ox, 27.6 + oy, 45.7, 12.7), m($v <- dots$), inset: 2pt)
  lb(43 + ox, 34 + oy, [1])
  bb(bx(49 + ox, 50 + oy, 45.7, 12.7), m($v <- phi.alt(dots)$), inset: 2pt)
  lb(43 + ox, 56.4 + oy, [2])
  bb(bx(49 + ox, 72.3 + oy, 45.7, 12.7), m($v <- dots$), inset: 2pt)
  lb(43 + ox, 78.7 + oy, [3])
  bb(bx(111.9 + ox, 50 + oy, 28.7, 12.7), m($dots <- v$), inset: 2pt)
  lb(113.9 + ox, 45.6 + oy, [11])
  for (y, n, body) in ((94.7, "4", $v <- dots$), (117, "5", $v <- phi.alt(dots)$), (139.4, "6", $v <- phi.alt(dots)$), (161.7, "7", $v <- v + 1$)) {
    bb(bx(11.5 + ox, y + oy, 45.7, 12.7), m(body), inset: 2pt)
    lb(5.5 + ox, y + 6.4 + oy, n)
  }
  for (y, n, body) in ((94.7, "8", []), (117, "9", $dots <- v$), (139.4, "10", [])) {
    bb(bx(86.4 + ox, y + oy, 28.7, 12.7), m(body), inset: 2pt)
    lb(80.4 + ox - (if n.len() > 1 { 2 } else { 0 }), y + 6.4 + oy, n)
  }
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy, pen: 0.5pt)
  S(71.8, 40.5, 71.8, 46.9)
  S(71.8, 62.9, 71.8, 69.2)
  S(94.8, 56.4, 108.8, 56.4)
  S(61.0, 85.2, 47.8, 93.0)
  S(80.2, 85.2, 90.0, 92.7)
  S(34.4, 107.6, 34.4, 113.9)
  S(34.4, 129.9, 34.4, 136.3)
  S(34.4, 152.2, 34.4, 158.6)
  S(100.8, 107.6, 100.8, 113.9)
  S(100.8, 129.9, 100.8, 136.3)
  S(86.3, 128.3, 56.5, 138.3)
  let Q(..pts) = path-arrow(..pts.pos().map(p => (p.at(0) + ox, p.at(1) + oy)), pen: 0.5pt)
  Q((100.8, 152.1), (100.8, 156), (126.3, 156), (126.3, 101.1), (115.6, 101.1))
  Q((57.2, 145.8), (68.4, 145.8), (68.4, 123.4), (57.6, 123.4))
  Q((34.4, 174.4), (34.4, 178.3), (0.4, 178.3), (0.4, 62.9), (49, 62.9))
  sa(69.3, 169.3, 81.6, 169.3, ox: ox, oy: oy, pen: 0.5pt)
  lb(103 + ox, 169.3 + oy, [CFG 边])
  subcap(70 + ox, 191 + oy, [(a) CFG])
  // (b) DJ 图
  dj-graph(dx: ox, dy: oy)
  for (i, y) in (33, 58.5, 84, 109.6, 135.1, 160.6).enumerate() {
    label(318 + ox, y + oy, text(size: 7pt, fill: luma(55%), style: "italic")[深度 #i])
  }
  label(195 + ox, 37 + oy, small($S = "Defs"(v) = {1, 3, 4, 7}$))
  label(195 + ox, 48 + oy, small($"DF"^+(S) = {2, 5, 6}$))
  sa(180.3, 163.4, 194.9, 163.4, ox: ox, oy: oy, pen: 0.5pt)
  sa(180.3, 174.8, 197.7, 174.8, ox: ox, oy: oy, pen: 1.1pt)
  at(200 + ox, 159.5 + oy, small[(D) 支配边])
  at(200 + ox, 171 + oy, small[J（汇合）边])
  subcap(237 + ox, 191 + oy, [(b) DJ 图])
}, grow: (0, 0, 4, 0))

// 图 4.2：DF 公式的图示。
#let depth-lines(x0, x1, ys) = for y in ys {
  at(0, 0, line(start: (x0 * 1pt, y * 1pt), end: (x1 * 1pt, y * 1pt), stroke: (thickness: 0.4pt, paint: luma(75%), dash: "dashed")))
}
#let fig-4-2 = fig(330, 180, {
  let (ox, oy) = (10, -20)
  let C(x, y) = (x + 6.45 + ox, y + 6.95 + oy)
  depth-lines(-9.7 + ox, 150.1 + ox, (34.6, 51.6, 68.6, 85.6, 102.6, 119.6, 136.7, 153.7).map(y => y + oy))
  depth-lines(160.8 + ox, 320.6 + ox, (34.5, 51.5, 68.5, 85.5, 102.5, 119.6, 136.6, 153.6).map(y => y + oy))
  // (a)
  let top = C(27.2, 49.0)
  let z = C(-0.2, 74.6)
  let x = C(68.9, 94.3)
  let xm = C(68.9, 119.9)
  let y = C(41.4, 145.5)
  let r = C(96.3, 145.5)
  link(top, z)
  link(top, x)
  link(x, xm)
  link(xm, y)
  link(xm, r)
  cubic-arrow((41.2 + ox, 147.2 + oy), (24.4 + ox, 133 + oy), (15.6 + ox, 117.5 + oy), (9.2 + ox, 92.7 + oy), pen: 1.1pt)
  node(top, [])
  node(z, $z$)
  node(x, $x$)
  node(xm, [])
  node(y, $y$)
  node(r, [])
  subcap(70 + ox, 172 + oy, [(a)])
  // (b)
  let z = C(169.4, 26.1)
  let z2 = C(266.8, 43.1)
  let w = C(239.3, 68.7)
  let a = C(211.9, 94.3)
  let y = C(266.8, 94.3)
  let x = C(211.9, 119.9)
  let b1 = C(184.5, 145.5)
  let b2 = C(239.3, 145.5)
  link(w, a)
  link(w, y)
  link(a, x)
  link(x, b1)
  link(x, b2)
  cubic-arrow((211.7 + ox, 119.7 + oy), (192.6 + ox, 98.2 + oy), (183.5 + ox, 77.1 + oy), (177.8 + ox, 44.3 + oy), pen: 1.1pt)
  cubic-arrow((277.6 + ox, 94.1 + oy), (283.7 + ox, 83.9 + oy), (283.7 + ox, 67.4 + oy), (279.7 + ox, 60.8 + oy), pen: 1.1pt)
  node(z, $z$)
  node(z2, $z'$)
  node(w, $w$)
  node(a, [])
  node(y, $y$)
  node(x, $x$)
  node(b1, [])
  node(b2, [])
  label(307 + ox, 45.6 + oy, text(size: 7pt, fill: luma(55%), style: "italic")[深度])
  subcap(240 + ox, 172 + oy, [(b)])
})

// 图 4.3：算法 4.1 在 $S = "Defs"(v) = {1, 3, 4, 7}$ 上的各个阶段。
#let fig-4-3 = fig(330, 130, {
  let (ox, oy) = (6, 6)
  let lv(i) = 18 + i * 14.2
  label(14.5 + ox, 4.4 + oy, small[层次])
  for i in range(6) { label(14.5 + ox, lv(i) + oy, small[#i]) }
  label(1 + ox, 54 + oy, rotate(-90deg, reflow: true, small[OrderedBucket]))
  let panels = (
    (x: 22, rows: ((0, (("1", false),)), (2, (("3", false),)), (3, (("4", false),)), (4, (("7", false),))), cap: ([$"DF"^+ = {}$],)),
    (x: 64.5, rows: ((0, (("1", false),)), (1, (("2", false),)), (2, (("3", false),)), (3, (("4", false),)), (4, (("7", true),))), cap: ([Visit(7)], [$"DF"^+ = {2}$], [InsertNode(2)])),
    (x: 125.5, rows: ((0, (("1", false),)), (1, (("2", false),)), (2, (("3", false),)), (3, (("5", false), ("4", true))), (4, (("7", true),))), cap: ([Visit(4)], [$"DF"^+ = {2, 5}$], [InsertNode(5)])),
    (x: 186.4, rows: ((0, (("1", false),)), (1, (("2", false),)), (2, (("3", false),)), (3, (("6", false), ("5", true), ("4", true))), (4, (("7", true),))), cap: ([Visit(5)], [$"DF"^+ = {2, 5, 6}$], [InsertNode(6)])),
    (x: 261.5, rows: ((0, (("1", false),)), (1, (("2", false),)), (2, (("3", false),)), (3, (("6", true), ("5", true), ("4", true))), (4, (("7", true),))), cap: ([Visit(6)], [$"DF"^+ = {2, 5, 6}$])),
  )
  for p in panels {
    let x0 = p.x + ox
    // 桶：一列 6 格。
    for i in range(6) {
      at(x0, lv(i) - 7.1 + oy, rect(width: 6pt, height: 14.2pt, stroke: 0.5pt))
    }
    for (lvl, items) in p.rows {
      let y = lv(lvl) + oy
      let prev = (x0 + 3, y)
      for (j, (n, done)) in items.enumerate() {
        let c = (x0 + 17 + j * 19.7, y)
        sa(prev.at(0), y, c.at(0) - 6.2, y, pen: 0.45pt)
        bb(nd(c.at(0), c.at(1), 11.9, 11.9), small(n), al: center, inset: 1pt, fill: if done { teal } else { white })
        prev = (c.at(0) + 5.95, y)
      }
    }
    for (k, c) in p.cap.enumerate() { at(x0 + 2, 104 + k * 9.5 + oy, small(c)) }
  }
}, grow: (0, 0, 0, 6))

// 图 4.4：(a) TDMSC-I 执行过程中的快照；(b) 再现贯穿示例。
#let fig-4-4 = fig(330, 165, {
  let (ox, oy) = (6, 16)
  depth-lines(0.3 + ox, 160.1 + ox, (7.9, 24.9, 41.9, 58.9, 75.9, 92.9, 110).map(y => y + oy))
  label(148 + ox, 15 + oy, text(size: 7pt, fill: luma(55%), style: "italic")[深度])
  let gx(body) = text(fill: luma(50%), body)
  let N(x, y, w, body) = bb(bx(x + ox, y + oy, w, 13.9), small(body), al: center, inset: 1pt)
  let S(x1, y1, x2, y2) = sa(x1, y1, x2, y2, ox: ox, oy: oy, pen: 0.5pt)
  S(85.3, 5.0, 85.3, 13.3)
  S(85.3, 30.6, 85.3, 38.9)
  S(77.2, 55.9, 65.3, 65.9)
  S(93.3, 56.2, 105.3, 66.8)
  S(55.0, 81.8, 55.0, 90.1)
  S(114.2, 81.8, 114.2, 90.1)
  let K(a, b, c, d, color: black) = cubic-arrow((a.at(0) + ox, a.at(1) + oy), (b.at(0) + ox, b.at(1) + oy), (c.at(0) + ox, c.at(1) + oy), (d.at(0) + ox, d.at(1) + oy), pen: 1.1pt)
  K((46.0, 93.1), (28.4, 77.8), (19.3, 61.1), (12.7, 34.7))
  K((135.4, 67.5), (120.5, 50.9), (111.6, 42.7), (98.5, 33.1))
  cubic-arrow((107.6 + ox, 99.4 + oy), (89.7 + ox, 97.3 + oy), (79.4 + ox, 93 + oy), (66.4 + ox, 83.3 + oy), pen: 1.1pt)
  N(78.9, -9.1, 12.9, $x$)
  N(3.3, 16.5, 12.9, $z$)
  N(73.3, 16.5, 24.1, [$l x$ #gx($(x)$)])
  N(77.4, 42.1, 15.8, gx($(x)$))
  N(47.1, 67.7, 15.8, gx($(x)$))
  N(107.7, 67.7, 12.9, [])
  N(135.2, 67.7, 13.4, $y'$)
  N(43.3, 93.3, 23.4, [$y$ #gx($(x)$)])
  N(107.8, 93.3, 12.9, [])
  label(26 + ox, 70 + oy, small($e$))
  label(124 + ox, 45 + oy, small($e'$))
  subcap(80 + ox, 132 + oy, [(a) TDMSC-I 快照])
  dj-graph(dx: 32.3 + ox, dy: -25 + oy)
  subcap(276 + ox, 132 + oy, [(b) DJ 图])
})

// 图 4.5：变量 $v$ 有四个定值、一个使用的示例 CFG 及其循环嵌套森林。
#let fig-4-5 = fig(320, 250, {
  let (ox, oy) = (12, -12)
  let P = (
    "entry": (94.35, 23), "1": (94.35, 43), "2": (94.35, 63), "3": (64.15, 82.85),
    "4": (33.85, 102.75), "5": (94.35, 102.75), "7": (130.35, 102.75), "6": (64.15, 122.75),
    "8": (94.35, 142.65), "9": (94.35, 162.55), "10": (63.65, 182.55), "11": (94.75, 202.45), "12": (94.75, 222.35),
  )
  let Q(k) = { let (x, y) = P.at(k); (x + ox, y + oy) }
  let W(k) = if k == "entry" { 24.3 } else if k.len() > 1 { 13.7 } else { 12.9 }
  for (u, v) in (("entry", "1"), ("1", "2"), ("2", "3"), ("2", "5"), ("2", "7"), ("3", "4"), ("3", "5"), ("4", "6"), ("5", "6"), ("6", "8"), ("7", "8"), ("8", "9"), ("9", "10"), ("9", "11"), ("10", "11"), ("11", "12")) {
    link(Q(u), Q(v), w1: W(u), w2: W(v))
  }
  path-arrow((101.6 + ox, 202.45 + oy), (106 + ox, 202.45 + oy), (106 + ox, 162.55 + oy), (100.8 + ox, 162.55 + oy), pen: 0.5pt)
  path-arrow((101.6 + ox, 222.35 + oy), (160 + ox, 222.35 + oy), (160 + ox, 60 + oy), (100.8 + ox, 60 + oy), pen: 0.5pt)
  for (k, _) in P {
    let fill = if k in ("4", "5", "7", "12") { teal } else if k == "9" { salmon } else { white }
    node(Q(k), if k == "entry" { [entry] } else { k }, w: W(k), fill: fill)
  }
  for (x, y, body) in ((34, 92, $v <- dots$), (94.5, 92, $v <- dots$), (146.7, 92, $v <- dots$), (72, 162.55, $dots <- v$), (72.8, 222.35, $v <- dots$)) {
    label(x + ox, y + oy, small(body))
  }
  subcap(92 + ox, 245 + oy, [(a) CFG])
  // (b) 循环嵌套森林
  let E2 = (241.55 + ox, 56.25 + oy)
  let E9 = (241.55 + ox, 114.45 + oy)
  let kids2 = (("2", 199, 55.6), ("3", 203.3, 66.8), ("4", 215.3, 75.7), ("5", 232.7, 80.6), ("6", 251.8, 80.4), ("7", 268.9, 75.2), ("8", 280.5, 66), ("12", 284, 54.8))
  let kids9 = (("9", 220.2, 136.2), ("10", 241.6, 138.5), ("11", 262.8, 136.2))
  for (n, x, y) in kids2 { segment(E2, (x + ox, y + oy), pen: 0.45pt) }
  segment(E2, E9, pen: 0.45pt)
  for (n, x, y) in kids9 { segment(E9, (x + ox, y + oy), pen: 0.45pt) }
  for (n, x, y) in kids2 + kids9 { node((x + ox, y + oy), n, w: if n.len() > 1 { 13.7 } else { 9.5 }) }
  for c in (E2, E9) {
    label(c.at(0), c.at(1), ellipse(width: 23.9pt, height: 15.2pt, fill: white, stroke: 0.6pt))
  }
  label(E2.at(0), E2.at(1), small[2])
  label(E9.at(0), E9.at(1), small[9])
  label(216 + ox, 206.5 + oy, ellipse(width: 23.9pt, height: 11.9pt, stroke: 0.6pt))
  at(232 + ox, 202.5 + oy, small[循环头部节点])
  node((215.9 + ox, 222.35 + oy), [], w: 13)
  at(232 + ox, 218.5 + oy, small[循环内部节点])
  subcap(248 + ox, 245 + oy, [(b) 循环嵌套森林])
})

// 图 4.6：不可约图及其变换。
#let fig-4-6 = fig(330, 150, {
  let (ox, oy) = (6, -10)
  let N(x, y, w, body) = { node((x + w / 2 + ox, y + 6.95 + oy), body, w: w) }
  let C(x, y, w) = (x + w / 2 + ox, y + 6.95 + oy)
  let panel(dx, dummy: false, back: false) = {
    let e = C(18.7 + dx, 16.1, 24.3)
    let u = C(-1.4 + dx, 50.2, 11.2)
    let s = C(51.9 + dx, 50.2, 9.7)
    let v = C(-1.2 + dx, 84.3, 10.7)
    let w = C(50.3 + dx, 84.3, 12.9)
    let x = C(21.7 + dx, 115.4, 18.3)
    link(e, u, w1: 24.3, w2: 11.2)
    link(e, s, w1: 24.3, w2: 9.7)
    link(u, v, w1: 11.2, w2: 10.7)
    link(s, w, w1: 9.7, w2: 12.9)
    link(v, x, w1: 10.7, w2: 18.3)
    link(w, x, w1: 12.9, w2: 18.3)
    if back {
      cubic-arrow((9.7 + dx + ox, 88.1 + oy), (23.3 + dx + ox, 79.9 + oy), (36.3 + dx + ox, 79.7 + oy), (47.5 + dx + ox, 86 + oy))
      cubic-arrow((50.1 + dx + ox, 95.1 + oy), (36.3 + dx + ox, 102.8 + oy), (23.3 + dx + ox, 102.6 + oy), (12.3 + dx + ox, 96 + oy))
    }
    if dummy {
      let t = C(26.3 + dx, 67.3, 10.9)
      link(u, t, w1: 11.2, w2: 10.9)
      link(s, t, w1: 9.7, w2: 10.9)
      link(t, v, w1: 10.9, w2: 10.7)
      link(t, w, w1: 10.9, w2: 12.9)
      node(t, $theta$, w: 10.9)
    }
    node(e, [entry], w: 24.3)
    node(u, $u$, w: 11.2)
    node(s, $s$, w: 9.7)
    node(v, $v$, w: 10.7)
    node(w, $w$, w: 12.9)
    node(x, [exit], w: 18.3)
  }
  panel(0, back: true)
  subcap(33 + ox, 141.8 + oy, [(a)])
  // (b) 循环嵌套森林
  let h = (112.4 + ox, 67 + oy)
  segment(h, C(88.1, 92.4, 10.7), pen: 0.45pt)
  segment(h, C(126, 92.4, 12.9), pen: 0.45pt)
  label(h.at(0), h.at(1), ellipse(width: 29.4pt, height: 14.8pt, fill: white, stroke: 0.6pt))
  label(h.at(0), h.at(1), small($v, w$))
  node(C(88.1, 92.4, 10.7), $v$, w: 10.7)
  node(C(126, 92.4, 12.9), $w$, w: 12.9)
  subcap(115.6 + ox, 141.8 + oy, [(b)])
  panel(165.2)
  subcap(198.3 + ox, 141.8 + oy, [(c)])
  panel(254.8, dummy: true)
  subcap(287.9 + ox, 141.8 + oy, [(d)])
})
