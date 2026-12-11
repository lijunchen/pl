#import "cfg.typ": *

// 第 10 章插图（原书 pp. 130–133）。

#let m(body) = text(size: 8pt, body)
#let lb(x, y, body) = label(x, y, text(size: 7.5pt, body))
#let B(x, y, w, h, body) = bb(bx(x, y, w, h), m(body), inset: 3pt)

// 第 10.1.1 节：无循环的 CFG（四个块串联）。
#let cfg-chain = fig(80, 150, {
  let bodies = ($a <- dots$, $b <- dots$, $c <- a + b$, [*return* $c$])
  for (i, body) in bodies.enumerate() {
    let y = 10 + i * 37
    at(2, y - 9, text(size: 7pt)[B#(i + 1)])
    B(2, y, 50, 13.9, body)
    if i < 3 { sa(27, y + 14, 27, y + 35) }
  }
})

// 第 10.1.2 节：带循环的 CFG。
#let cfg-loop = fig(120, 196, {
  let ox = 30
  let ys = (10, 47, 87, 125, 163)
  let bodies = ($x <- 3$, lines($i <- phi.alt(x, j)$, [*if* $(i < N)$]), $j <- i + 1$, $k <- phi.alt_"exit" (i)$, [*return* $k$])
  let hs = (13.9, 22, 13.9, 13.9, 13.9)
  for (i, body) in bodies.enumerate() {
    at(ox, ys.at(i) - 9, text(size: 7pt)[B#(i + 1)])
    B(ox, ys.at(i), 55, hs.at(i), body)
  }
  sa(ox + 45, 24, ox + 45, 46)
  sa(ox + 45, 69, ox + 45, 86)
  sa(ox + 45, 139, ox + 45, 162)
  path-arrow((ox + 38, 101), (ox + 38, 108), (ox - 14, 108), (ox - 14, 34), (ox + 38, 34), (ox + 38, 46.5), pen: 0.55pt)
  cubic-arrow((ox + 55, 55), (ox + 85, 70), (ox + 85, 115), (ox + 50, 124.5), pen: 0.55pt)
})

#let ghead(p, d, color: black) = {
  let base = (p.at(0) - 3.6 * d.at(0), p.at(1) - 3.6 * d.at(1))
  let nrm = (-d.at(1), d.at(0))
  at(0, 0, polygon(fill: color, stroke: none,
    p.map(v => v * 1pt),
    (base.at(0) + 1.7 * nrm.at(0), base.at(1) + 1.7 * nrm.at(1)).map(v => v * 1pt),
    (base.at(0) - 1.7 * nrm.at(0), base.at(1) - 1.7 * nrm.at(1)).map(v => v * 1pt)))
}

// 图 10.1：沿使用-定值链进行深度优先搜索，检测循环定义。
#let green = rgb("#5cb89a")
#let fig-10-1 = fig(340, 112, {
  let lh = 11.5
  let code = (
    (0, $a <- 3$), (0, $b <- 1$), (0, [*while* $dots$ *do*]),
    (1, $c <- phi.alt(a, f)$), (1, $d <- phi.alt(b, g)$), (1, $e <- d + 7$), (1, $f <- e + c$), (1, $g <- d + 5$),
  )
  let caps = ([(a) 初始条件边], [(b) 搜索 $c$], [(c) 回溯，找到 $c$], [(d) 循环链])
  let G(..pts) = cubic-arrow(..pts, pen: 0.9pt)
  for k in range(4) {
    let x0 = k * 85
    polyline((x0 + 2, 1), (x0 + 80, 1), pen: 0.4pt)
    polyline((x0 + 2, 3), (x0 + 80, 3), pen: 0.4pt)
    for (i, (ind, body)) in code.enumerate() {
      at(x0 + 8 + ind * 14, 7 + i * lh, m(body))
    }
    polyline((x0 + 12, 42), (x0 + 12, 98), (x0 + 15, 98), pen: 0.4pt)
    polyline((x0 + 2, 101), (x0 + 80, 101), pen: 0.4pt)
    subcap(x0 + 41, 108, caps.at(k))
  }
  // 各变量所在的行 y（文字中线）与 x 位置的近似值。
  let row(i) = 12 + i * lh
  let px(k, dx) = k * 85 + dx
  let A(k, x1, y1, x2, y2, bend: 0) = {
    let (a, b) = ((px(k, x1), y1), (px(k, x2), y2))
    let c1 = (a.at(0) + bend, a.at(1) + (b.at(1) - a.at(1)) / 3)
    let c2 = (b.at(0) + bend, b.at(1) - (b.at(1) - a.at(1)) / 3)
    at(0, 0, curve(stroke: green + 0.9pt, curve.move(a.map(v => v * 1pt)), curve.cubic(c1.map(v => v * 1pt), c2.map(v => v * 1pt), b.map(v => v * 1pt))))
    ghead(b, direction(c2, b), color: green)
  }
  // (a) ϕ(a, f) 中的 a 指向 a ← 3
  A(0, 49, row(3) - 3, 14.5, row(0) + 3, bend: -4)
  // (b) ϕ(a, f) 中的 f → f 的定值；再沿 e、d 依次回溯
  A(1, 53, row(3) - 2, 24, row(6) + 2, bend: 26)
  A(1, 38, row(6) - 2, 24, row(5) + 2)
  A(1, 38, row(5) - 2, 24, row(4) + 2)
  // (c) f ← e + c 中的 c 指向 c 的定值
  A(2, 53, row(3) - 2, 24, row(6) + 2, bend: 26)
  A(2, 53, row(6) - 3, 24, row(3) + 3)
  // (d) 循环链：c 的定值 → f ← e + c 中的 c；f 的定值 → ϕ(a, f) 中的 f
  A(3, 24, row(3) + 4, 52, row(6) - 3)
  A(3, 24, row(6) + 4, 53, row(3) - 4, bend: 28)
}, grow: (7, 0, 0, 1))
