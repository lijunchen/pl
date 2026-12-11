#import "cfg.typ": *

// 第 8 章插图（原书 pp. 103–108）。坐标照原图量取，单位 pt。

#let m(body) = text(size: 8pt, body)
#let lb(x, y, body) = label(x, y, text(size: 8pt, body))
#let B(x, y, w, h, body, ox: 0, oy: 0, al: left) = bb(bx(x + ox, y + oy, w, h), m(body), inset: 3pt, al: al)
// SSA 图的节点画成椭圆。
#let E(x, y, w, h, body, ox: 0, oy: 0, fill: white, gray: false) = {
  at(x + ox, y + oy, ellipse(width: w * 1pt, height: h * 1pt, fill: fill, stroke: if gray { 0.5pt + luma(70%) } else { 0.6pt }))
  label(x + ox + w / 2, y + oy + h / 2, text(size: 8pt, fill: if gray { luma(65%) } else { black }, body))
}

// 图 8.1：示例程序及其 SSA 图。
#let fig-8-1 = fig(330, 148, {
  let (ox, oy) = (4, 0)
  // (a) SSA 伪代码
  let code = (
    ("1", $y_1 <- 6$, 0), ("2", [*if* $(dots)$ *then*], 0), ("3", $x_1 <- 4$, 1), ("", [*else*], 0.5),
    ("4", $x_2 <- 5$, 1), ("5", $x_3 <- phi.alt(x_1, x_2)$, 0), ("6", $z_1 <- x_3 + y_1$, 0),
  )
  polyline((-3.4 + ox, 18.2), (62.9 + ox, 18.2), pen: 0.4pt)
  polyline((-3.4 + ox, 23.0), (62.9 + ox, 23.0), pen: 0.4pt)
  for (i, (n, body, ind)) in code.enumerate() {
    let y = 28 + i * 12
    at(ox, y, text(size: 5.5pt, n))
    at(8 + ind * 12 + ox, y - 2.2, m(body))
  }
  polyline((-3.4 + ox, 115.1), (62.9 + ox, 115.1), pen: 0.4pt)
  subcap(30 + ox, 141, [(a) SSA 伪代码])
  // (b) SSA 图
  E(66.6, 16.3, 52.1, 17.4, [3: $x_1 <- 4$], ox: ox)
  E(123.3, 16.3, 52.1, 17.4, [4: $x_2 <- 5$], ox: ox)
  E(78.9, 43.9, 84.2, 18.7, [5: $x_3 <- phi.alt(x_1, x_2)$], ox: ox)
  E(151.7, 67.0, 52.1, 18.0, [1: $y_1 <- 6$], ox: ox)
  E(113.3, 95.4, 72.2, 17.8, [6: $z_1 <- x_3 + y_1$], ox: ox)
  sa(101.1, 33.4, 109.6, 41.8, ox: ox)
  sa(140.9, 33.4, 132.5, 41.8, ox: ox)
  sa(126.3, 62.8, 142.9, 92.7, ox: ox)
  sa(169.0, 84.7, 160.3, 93.4, ox: ox)
  subcap(136 + ox, 141, [(b) SSA 图])
  // (c) 控制流图
  B(242.1, 1.1, 47.8, 13.9, [1: $y_1 <- 6$], ox: ox)
  B(242.1, 29.5, 47.8, 13.9, [2: *if* $(dots)$], ox: ox)
  B(213.8, 57.8, 47.8, 13.9, [3: $x_1 <- 4$], ox: ox)
  B(270.5, 57.8, 47.8, 13.9, [4: $x_2 <- 5$], ox: ox)
  B(228.0, 86.2, 76.2, 13.9, [5: $x_3 <- phi.alt(x_1, x_2)$], ox: ox)
  B(235.0, 114.5, 62.0, 13.9, [6: $z_1 <- x_3 + y_1$], ox: ox)
  sa(266.0, 15.2, 266.0, 26.3, ox: ox)
  sa(258.9, 43.5, 247.0, 55.5, ox: ox)
  sa(273.2, 43.5, 285.1, 55.5, ox: ox)
  sa(244.8, 71.9, 256.8, 83.9, ox: ox)
  sa(287.3, 71.9, 275.3, 83.8, ox: ox)
  sa(266.0, 100.2, 266.0, 111.3, ox: ox)
  subcap(267 + ox, 141, [(c) 控制流图])
})

// 图 8.2：利用 SSA 图进行稀疏条件数据流传播。
#let fig-8-2 = fig(330, 112, {
  let (ox, oy) = (4, 1)
  for (k, dx) in (0, 165.8).enumerate() {
    let g = k == 1
    E(-1.4 + dx, 1.1, 56.1, 17.4, [3: $x_1 <- 4$], ox: ox, oy: oy, gray: g)
    E(66.7 + dx, 1.1, 56.1, 17.4, [4: $x_2 <- 5$], ox: ox, oy: oy)
    E(24.6 + dx, 31.2, 72.2, 18.7, [5: $x_3 <- phi.alt(x_1, x_2)$], ox: ox, oy: oy)
    E(100.7 + dx, 31.2, 56.1, 18.0, [1: $y_1 <- 6$], ox: ox, oy: oy)
    E(56.6 + dx, 61.8, 76.2, 17.8, [6: $z_1 <- x_3 + y_1$], ox: ox, oy: oy)
    sa(36.0 + dx, 18.2, 48.3 + dx, 29.4, ox: ox, oy: oy, color: if g { luma(70%) } else { black })
    sa(85.4 + dx, 18.2, 73.1 + dx, 29.4, ox: ox, oy: oy)
    sa(71.1 + dx, 49.8, 82.5 + dx, 59.9, ox: ox, oy: oy)
    sa(119.1 + dx, 48.9, 106.8 + dx, 59.9, ox: ox, oy: oy)
    if not g { lb(25.8 + dx + ox, 25.9 + oy, $(x_1, 4)$) }
    lb(96.5 + dx + ox, 25.9 + oy, $(x_2, 5)$)
    lb(60.7 + dx + ox, 57.5 + oy, if g { $(x_3, 5)$ } else { $(x_3, bot)$ })
    lb(130.5 + dx + ox, 56.7 + oy, $(y_1, 6)$)
    lb(94.7 + dx + ox, 87.5 + oy, if g { $(z_1, 11)$ } else { $(z_1, bot)$ })
  }
  subcap(78 + ox, 106, [(a) 全部代码可达])
  subcap(244 + ox, 106, [(b) 存在不可达代码])
})

// 图 8.3：分析复制相关的变量。
#let fig-8-3 = fig(300, 86, {
  let (ox, oy) = (-30, 1)
  B(50.5, 1.1, 47.8, 13.9, [1: $x_1 <- dots$], ox: ox, oy: oy)
  B(50.5, 29.5, 47.8, 13.9, [2: $y_1 <- x_1$], ox: ox, oy: oy)
  B(50.5, 57.8, 47.8, 13.9, [3: $z_1 <- y_1$], ox: ox, oy: oy)
  sa(74.4, 15.2, 74.4, 26.3, ox: ox, oy: oy)
  sa(74.4, 43.5, 74.4, 54.6, ox: ox, oy: oy)
  B(192.7, 1.1, 47.8, 13.9, [1: $y_1 <- dots$], ox: ox, oy: oy)
  B(164.4, 29.5, 47.8, 13.9, [2: $x_1 <- y_1$], ox: ox, oy: oy)
  B(221.1, 29.5, 47.8, 13.9, [3: $x_2 <- y_1$], ox: ox, oy: oy)
  B(178.6, 57.8, 76.2, 13.9, [4: $x_3 <- phi.alt(x_1, x_2)$], ox: ox, oy: oy)
  sa(209.5, 15.2, 197.5, 27.2, ox: ox, oy: oy)
  sa(223.8, 15.2, 235.8, 27.2, ox: ox, oy: oy)
  sa(195.4, 43.5, 207.4, 55.5, ox: ox, oy: oy)
  sa(237.9, 43.5, 225.9, 55.5, ox: ox, oy: oy)
  subcap(74.4 + ox, 81 + oy, [(a) 传递的复制关系])
  subcap(216.7 + ox, 81 + oy, [(b) $phi.alt$ 操作上的复制关系])
})

// 图 8.4：循环中的 $phi.alt$ 操作常常掩盖复制关系。
#let fig-8-4 = fig(330, 162, {
  let (ox, oy) = (4, 20)
  let ee(x, y, i) = lb(x + ox, y + oy, $e_#i$)
  // (a) 控制流图
  B(22.6, -14.5, 47.8, 13.9, [1: $x_1 <- dots$], ox: ox, oy: oy)
  B(6.5, 11.9, 76.2, 25.2, lines([2: $x_2 <- phi.alt(x_1, x_4)$], [3: $#h(0.1em) "if" (x_2 = x_1)$]), ox: ox, oy: oy)
  B(49.0, 51.6, 47.8, 13.9, [4: $x_3 <- dots$], ox: ox, oy: oy)
  B(6.5, 79.9, 76.2, 25.2, lines([5: $x_4 <- phi.alt(x_2, x_3)$], [6: $#h(0.1em) "if" (dots)$]), ox: ox, oy: oy)
  sa(44.6, -0.6, 44.6, 8.7, ox: ox, oy: oy)
  sa(58.1, 37.3, 70.8, 49.3, ox: ox, oy: oy)
  sa(44.6, 37.3, 44.6, 76.7, ox: ox, oy: oy)
  sa(44.6, 105.4, 44.6, 120.7, ox: ox, oy: oy)
  sa(73.0, 65.7, 60.3, 77.7, ox: ox, oy: oy)
  path-arrow((50.3 + ox, 105.4 + oy), (50.3 + ox, 111 + oy), (107 + ox, 111 + oy), (107 + ox, 5.9 + oy), (50.3 + ox, 5.9 + oy), (50.3 + ox, 9.2 + oy), pen: 0.55pt)
  ee(38, 3.9, 1)
  ee(76, 42.6, 2)
  ee(38, 57.7, 3)
  ee(76, 72.9, 4)
  ee(113.3, 57.7, 5)
  ee(38, 113.7, 6)
  subcap(61 + ox, 140 + oy, [(a) 控制流图])
  // (b) SSA 图
  E(218.7, -15.4, 52.1, 17.4, [1: $x_1 <- dots$], ox: ox, oy: oy)
  E(160.1, 12.3, 84.2, 18.7, [2: $x_2 <- phi.alt(x_1, x_4)$], ox: ox, oy: oy)
  E(251.2, 12.5, 72.2, 18.2, [3: $"if" (x_2 = x_1)$], ox: ox, oy: oy)
  E(261.2, 41.3, 52.1, 17.4, [4: $x_3 <- dots$], ox: ox, oy: oy)
  E(198.7, 69.0, 92.2, 18.7, [5: $x_4 <- phi.alt(x_3, x_2)$], ox: ox, oy: oy)
  E(218.7, 106.5, 52.1, 17.5, [6: $"if" (dots)$], ox: ox, oy: oy)
  sa(232.9, 1.3, 218.3, 10.9, ox: ox, oy: oy)
  sa(256.7, 1.3, 271.7, 11.3, ox: ox, oy: oy)
  sa(209.1, 31.1, 235.1, 66.5, ox: ox, oy: oy)
  sa(275.3, 58.0, 261.0, 67.5, ox: ox, oy: oy)
  cubic-arrow((212.0 + ox, 85.1 + oy), (181.7 + ox, 121.2 + oy), (131.5 + ox, -8.7 + oy), (169.7 + ox, 13.4 + oy), pen: 0.55pt)
  subcap(233.5 + ox, 140 + oy, [(b) SSA 图])
}, grow: (0, 0, 0, 3))
