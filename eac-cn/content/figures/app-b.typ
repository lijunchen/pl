#import "drawing.typ": *

// 附录 B（数据结构，原书 pp. 769–792 / PDF pp. 795–818）矢量插图。

#let _app-b-sans(s) = text(font: ("Liberation Sans", "DejaVu Sans"), size: 8.2pt, [#box(width: 0pt, hide[by])#s])
#let _app-b-sans-sm(s) = text(font: ("Liberation Sans", "DejaVu Sans"), size: 7.4pt, [#box(width: 0pt, hide[by])#s])
#let _app-b-italic(s) = text(font: ("Liberation Sans", "DejaVu Sans"), style: "italic", size: 8.2pt, [#box(width: 0pt, hide[by])#s])
#let _app-b-zh(s) = text(font: "SimHei", size: 7.8pt, s)

// 空指针接地符（三横线），中心顶部位于 (x, y)。
#let _app-b-ground(x, y, pen: 0.65pt) = {
  segment((x - 5, y), (x + 5, y), pen: pen)
  segment((x - 3.2, y + 2.4), (x + 3.2, y + 2.4), pen: pen)
  segment((x - 1.5, y + 4.8), (x + 1.5, y + 4.8), pen: pen)
}

// 从节点底边垂直向下引出的空指针接地符。
#let _app-b-down-null(x, y, dy: 9, pen: 0.65pt) = {
  segment((x, y), (x, y + dy), pen: pen)
  _app-b-ground(x, y + dy, pen: pen)
}

// 从节点右边水平引出并圆角折向下的空指针接地符。
#let _app-b-right-null(x, y, dx: 12, dy: 9, pen: 0.65pt) = {
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: pen,
    curve.move(to-pt((x, y))),
    curve.line(to-pt((x + dx - 4, y))),
    curve.quad(to-pt((x + dx, y)), to-pt((x + dx, y + 4))),
    curve.line(to-pt((x + dx, y + dy))),
  ))
  _app-b-ground(x + dx, y + dy, pen: pen)
}

// ---------------------------------------------------------------------------
// B.2.1 节行内图（原书 p. 771）：集合 S = {i, j, k} 的有序链表
// ---------------------------------------------------------------------------
#let app-b-ordered-list = diagram(220, 44, width: 58%, {
  // 表头指针框
  at(10, 6, rect(width: 18pt, height: 14pt, fill: white, stroke: 0.65pt))

  // 三个节点矩形
  let nodes = ((58, [$i$]), (104, [$j$]), (150, [$k$]))
  for (nx, lbl) in nodes {
    at(nx, 15, rect(width: 24pt, height: 14pt, fill: white, stroke: 0.65pt, align(center + horizon, text(size: 8.5pt, lbl))))
  }

  // 从表头指针框引出的 S 形曲线箭头
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move((21pt, 13pt)),
    curve.cubic((39pt, 13pt), (38pt, 22pt), (58pt, 22pt)),
  ))
  head((58, 22), (1, 0), pen: 0.65pt, size: 4)

  // 节点间箭头
  arrow((82, 22), (104, 22), pen: 0.65pt, size: 4)
  arrow((128, 22), (150, 22), pen: 0.65pt, size: 4)

  // 尾节点空指针
  _app-b-right-null(174, 22, dx: 15, dy: 9)
})

// ---------------------------------------------------------------------------
// B.2.2 节行内图（原书 p. 773）：集合 S = {i, j, k} 的特征向量（位向量）
// ---------------------------------------------------------------------------
#let app-b-bit-vector = diagram(406, 48, width: 92%, {
  let x0 = 12
  let y0 = 20
  let ch = 18
  let cells = (
    (24, [$0$], [$0$]),
    (24, none, [$dots.h$]),
    (25, [$i - 1$], [$0$]),
    (24, [$i$], [$1$]),
    (25, [$i + 1$], [$0$]),
    (24, none, [$dots.h$]),
    (25, [$j - 1$], [$0$]),
    (24, [$j$], [$1$]),
    (25, [$j + 1$], [$0$]),
    (24, none, [$dots.h$]),
    (25, [$k - 1$], [$0$]),
    (24, [$k$], [$1$]),
    (25, [$k + 1$], [$0$]),
    (24, none, [$dots.h$]),
    (32, [$|U| - 1$], [$0$]),
  )

  let cx = x0
  for (w, idx, val) in cells {
    if idx != none {
      label(cx + w / 2, y0 - 8, text(size: 7.4pt, idx))
    }
    at(cx, y0, rect(
      width: w * 1pt,
      height: ch * 1pt,
      fill: white,
      stroke: 0.65pt,
      align(center + horizon, text(size: 8.5pt, val)),
    ))
    cx += w
  }
})

// ---------------------------------------------------------------------------
// B.2.3 节行内图（原书 p. 774）：依次插入 j, i, k 后的稀疏集状态
// ---------------------------------------------------------------------------
#let app-b-sparse-set = diagram(340, 128, width: 82%, {
  let x0 = 56
  let u = 22
  let last-w = 30
  let ch = 18

  // sparse 向量
  let sy = 20
  label(28, sy + ch / 2, _app-b-italic("sparse"))
  let sparse-cells = (
    (u, [$0$], [$dots.h$]),
    (u, [$i$], [$1$]),
    (u, none, [$dots.h$]),
    (u, [$j$], [$0$]),
    (u, none, [$dots.h$]),
    (u, [$k$], [$2$]),
    (4 * u, none, [$dots.h$]),
    (last-w, [$|U| - 1$], none),
  )
  let cx = x0
  for (w, idx, val) in sparse-cells {
    if idx != none {
      label(cx + w / 2, sy - 8, text(size: 7.5pt, idx))
    }
    at(cx, sy, rect(
      width: w * 1pt,
      height: ch * 1pt,
      fill: white,
      stroke: 0.65pt,
      align(center + horizon, if val != none { text(size: 8.5pt, val) }),
    ))
    cx += w
  }

  // dense 向量
  let dy = 64
  label(28, dy + ch / 2, _app-b-italic("dense"))
  let dense-cells = (
    (u, [$0$], [$j$]),
    (u, [$1$], [$i$]),
    (u, [$2$], [$k$]),
    (u, [$3$], none),
    (6 * u, none, [$dots.h$]),
    (last-w, [$|U| - 1$], none),
  )
  cx = x0
  for (w, idx, val) in dense-cells {
    if idx != none {
      label(cx + w / 2, dy - 8, text(size: 7.5pt, idx))
    }
    at(cx, dy, rect(
      width: w * 1pt,
      height: ch * 1pt,
      fill: white,
      stroke: 0.65pt,
      align(center + horizon, if val != none { text(size: 8.5pt, val) }),
    ))
    cx += w
  }

  // next 标量框与指向 dense[3] 的箭头
  let ny = 100
  label(28, ny + ch / 2, _app-b-italic("next"))
  at(x0, ny, rect(
    width: u * 1pt,
    height: ch * 1pt,
    fill: white,
    stroke: 0.65pt,
    align(center + horizon, text(size: 8.5pt)[$3$]),
  ))
  let target-x = x0 + 3.5 * u
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((x0 + u, ny + ch / 2))),
    curve.line(to-pt((target-x - 5, ny + ch / 2))),
    curve.quad(to-pt((target-x, ny + ch / 2)), to-pt((target-x, ny + ch / 2 - 5))),
    curve.line(to-pt((target-x, dy + ch))),
  ))
  head((target-x, dy + ch), (0, -1), pen: 0.65pt, size: 4)
})

// ---------------------------------------------------------------------------
// 图 B.2（原书 p. 778）：将任意树映射到二叉树
// ---------------------------------------------------------------------------
#let app-b-fig-B-2-a = diagram(154, 72, width: 74%, {
  label(77, 12, _app-b-sans("for"))
  let leaves = (
    (23, _app-b-sans("i")),
    (50, _app-b-sans("1")),
    (77, _app-b-sans("n")),
    (104, _app-b-sans("2")),
    (131, _app-b-italic("body")),
  )
  for (lx, lbl) in leaves {
    label(lx, 58, lbl)
    arrow((77, 19), (lx, 51), pen: 0.6pt, size: 3.5)
  }
})

#let app-b-fig-B-2-b = diagram(228, 82, width: 98%, {
  label(18, 12, _app-b-sans("for"))
  arrow((29, 12), (62, 12), pen: 0.6pt, size: 3.5)
  label(106, 12, text(size: 8pt, style: "italic")[下一条语句 ……])

  arrow((18, 19), (18, 45), pen: 0.6pt, size: 3.5)

  let chain = (
    (18, _app-b-sans("i"), 8),
    (52, _app-b-sans("1"), 8),
    (86, _app-b-sans("n"), 8),
    (120, _app-b-sans("2"), 8),
    (160, _app-b-italic("body"), 14),
  )
  for (idx, (cx, lbl, hw)) in chain.enumerate() {
    label(cx, 52, lbl)
    _app-b-down-null(cx, 59, dy: 9, pen: 0.6pt)
    if idx < chain.len() - 1 {
      let (nx, _, nhw) = chain.at(idx + 1)
      arrow((cx + hw, 52), (nx - nhw, 52), pen: 0.6pt, size: 3.5)
    } else {
      _app-b-right-null(cx + hw, 52, dx: 14, dy: 9, pen: 0.6pt)
    }
  }
})

#let app-b-fig-B-2-c = diagram(176, 126, width: 82%, {
  let r = 10.5
  let nodes = (
    (78, 16, [$n_1$]),
    (30, 58, [$n_2$]),
    (78, 58, [$n_4$]),
    (126, 58, [$n_5$]),
    (30, 106, [$n_3$]),
    (92, 106, [$n_6$]),
    (126, 106, [$n_7$]),
    (160, 106, [$n_8$]),
  )
  for (nx, ny, lbl) in nodes {
    state(nx, ny, text(size: 8.2pt, lbl), r: r)
  }
  let edges = (
    ((78, 16), (30, 58)),
    ((78, 16), (78, 58)),
    ((78, 16), (126, 58)),
    ((30, 58), (30, 106)),
    ((126, 58), (92, 106)),
    ((126, 58), (126, 106)),
    ((126, 58), (160, 106)),
  )
  for (a, b) in edges {
    arrow(a, b, gap: r, pen: 0.6pt, size: 3.5)
  }
})

#let app-b-fig-B-2-d = diagram(228, 134, width: 98%, {
  let r = 10.5
  let nodes = (
    (20, 16, [$n_1$]),
    (20, 60, [$n_2$]),
    (58, 60, [$n_4$]),
    (96, 60, [$n_5$]),
    (20, 104, [$n_3$]),
    (96, 104, [$n_6$]),
    (134, 104, [$n_7$]),
    (172, 104, [$n_8$]),
  )
  for (nx, ny, lbl) in nodes {
    state(nx, ny, text(size: 8.2pt, lbl), r: r)
  }
  let edges = (
    ((20, 16), (20, 60)),
    ((20, 60), (20, 104)),
    ((20, 60), (58, 60)),
    ((58, 60), (96, 60)),
    ((96, 60), (96, 104)),
    ((96, 104), (134, 104)),
    ((134, 104), (172, 104)),
  )
  for (a, b) in edges {
    arrow(a, b, gap: r, pen: 0.6pt, size: 3.5)
  }

  // 右侧空指针
  _app-b-right-null(20 + r, 16, dx: 12, dy: 9, pen: 0.6pt)
  _app-b-right-null(96 + r, 60, dx: 12, dy: 9, pen: 0.6pt)
  _app-b-right-null(20 + r, 104, dx: 12, dy: 9, pen: 0.6pt)
  _app-b-right-null(172 + r, 104, dx: 12, dy: 9, pen: 0.6pt)

  // 下方空指针
  _app-b-down-null(58, 60 + r, dy: 9, pen: 0.6pt)
  _app-b-down-null(20, 104 + r, dy: 9, pen: 0.6pt)
  _app-b-down-null(96, 104 + r, dy: 9, pen: 0.6pt)
  _app-b-down-null(134, 104 + r, dy: 9, pen: 0.6pt)
  _app-b-down-null(172, 104 + r, dy: 9, pen: 0.6pt)
})

// ---------------------------------------------------------------------------
// 图 B.3（原书 p. 780）：CFG 的表格式表示（(a)、(b)）
// ---------------------------------------------------------------------------
#let app-b-fig-B-3-a = diagram(140, 100, width: 66%, {
  let r = 12
  state(70, 22, text(size: 8.5pt)[$n_0$], r: r)
  state(34, 74, text(size: 8.5pt)[$n_1$], r: r)
  state(106, 74, text(size: 8.5pt)[$n_2$], r: r)

  arrow((70, 22), (34, 74), gap: r, pen: 0.65pt, size: 3.6)
  label(42, 41, text(size: 8.2pt)[$e_0$])

  arrow((70, 22), (106, 74), gap: r, pen: 0.65pt, size: 3.6)
  label(98, 41, text(size: 8.2pt)[$e_1$])

  let dx = calc.sqrt(r * r - 4 * 4)
  arrow((34 + dx, 70), (106 - dx, 70), pen: 0.65pt, size: 3.6)
  label(70, 61, text(size: 8.2pt)[$e_2$])

  arrow((106 - dx, 78), (34 + dx, 78), pen: 0.65pt, size: 3.6)
  label(70, 88, text(size: 8.2pt)[$e_3$])
})

#let app-b-fig-B-3-b = diagram(238, 136, width: 98%, {
  let dot(x, y) = label(x, y, circle(radius: 1.7pt, fill: black))
  let cfg-node(x, y, name) = {
    at(x, y, rect(width: 20pt, height: 14pt, fill: white, stroke: 0.65pt, align(center + horizon, text(size: 8.2pt, name))))
    at(x + 20, y, rect(width: 14pt, height: 14pt, fill: white, stroke: 0.65pt))
    dot(x + 27, y + 7)
  }
  let edge-pill(x, y) = {
    at(x, y, rect(width: 32pt, height: 14pt, radius: 6pt, fill: white, stroke: 0.65pt))
    segment((x + 16, y), (x + 16, y + 14), pen: 0.65pt)
    dot(x + 8, y + 7)
    dot(x + 24, y + 7)
  }

  // 入口指针
  label(16, 9, text(size: 7.8pt, style: "italic")[入口])
  at(8, 18, rect(width: 16pt, height: 14pt, fill: white, stroke: 0.65pt))
  dot(16, 25)
  arrow((16, 25), (46, 25), pen: 0.6pt, size: 3.4)

  // 三个节点记录
  cfg-node(46, 18, [$n_0$])
  cfg-node(46, 58, [$n_1$])
  cfg-node(46, 100, [$n_2$])

  // n0 的出边链表：e0 -> e1 -> null
  edge-pill(104, 18)
  edge-pill(160, 18)
  arrow((73, 25), (104, 25), pen: 0.6pt, size: 3.4)
  arrow((128, 25), (160, 25), pen: 0.6pt, size: 3.4)
  _app-b-right-null(184, 25, dx: 20, dy: 9, pen: 0.6pt)

  // e0: n0 -> n1
  poly-arrow(((112, 25), (112, 44), (63, 44), (63, 58)), pen: 0.6pt)
  label(94, 38, text(size: 8pt)[$e_0$])

  // e1: n0 -> n2
  poly-arrow(((168, 25), (168, 88), (68, 88), (68, 100)), pen: 0.6pt)
  label(177, 56, text(size: 8pt)[$e_1$])

  // n1 的出边链表：e2 -> null
  edge-pill(104, 58)
  arrow((73, 65), (104, 65), pen: 0.6pt, size: 3.4)
  _app-b-right-null(128, 65, dx: 20, dy: 9, pen: 0.6pt)

  // e2: n1 -> n2
  poly-arrow(((112, 65), (112, 82), (58, 82), (58, 100)), pen: 0.6pt)
  label(88, 76, text(size: 8pt)[$e_2$])

  // n2 的出边链表：e3 -> null
  edge-pill(104, 100)
  arrow((73, 107), (104, 107), pen: 0.6pt, size: 3.4)
  _app-b-right-null(128, 107, dx: 20, dy: 9, pen: 0.6pt)

  // e3: n2 -> n1
  poly-arrow(((112, 107), (112, 126), (34, 126), (34, 50), (54, 50), (54, 58)), pen: 0.6pt)
  label(25, 86, text(size: 8pt)[$e_3$])
})

// ---------------------------------------------------------------------------
// 图 B.4（原书 p. 785）：散列表的组织方式
// ---------------------------------------------------------------------------
#let app-b-fig-B-4-a = diagram(196, 174, width: 88%, {
  let x0 = 62
  let y0 = 12
  let w = 20
  let ch = 15
  let dot(x, y) = label(x, y, circle(radius: 1.7pt, fill: black))

  for i in range(10) {
    let idx = 9 - i
    let yy = y0 + i * ch
    label(x0 - 10, yy + ch / 2, text(size: 7.8pt)[#idx])
    at(x0, yy, rect(width: w * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  }

  let rec-box(x, y, lbl) = {
    at(x, y, rect(width: 22pt, height: ch * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, _app-b-sans(lbl))))
  }

  // 槽位 8 -> b
  let y8 = y0 + 1 * ch
  dot(x0 + w / 2, y8 + ch / 2)
  arrow((x0 + w / 2, y8 + ch / 2), (100, y8 + ch / 2), pen: 0.6pt, size: 3.5)
  rec-box(100, y8, "b")

  // 槽位 6 -> d -> a，左侧标注 h(d)
  let y6 = y0 + 3 * ch
  dot(x0 + w / 2, y6 + ch / 2)
  arrow((x0 + w / 2, y6 + ch / 2), (100, y6 + ch / 2), pen: 0.6pt, size: 3.5)
  rec-box(100, y6, "d")
  arrow((122, y6 + ch / 2), (144, y6 + ch / 2), pen: 0.6pt, size: 3.5)
  rec-box(144, y6, "a")

  label(16, y6 + ch / 2 + 23, text(size: 8.2pt)[$h(sans("d"))$])
  arrow((28, y6 + ch / 2 + 19), (x0, y6 + ch / 2), pen: 0.6pt, size: 3.5)

  // 槽位 0 -> c
  let y0s = y0 + 9 * ch
  dot(x0 + w / 2, y0s + ch / 2)
  arrow((x0 + w / 2, y0s + ch / 2), (100, y0s + ch / 2), pen: 0.6pt, size: 3.5)
  rec-box(100, y0s, "c")
})

#let app-b-fig-B-4-b = diagram(196, 174, width: 88%, {
  let x0 = 62
  let y0 = 12
  let w = 22
  let ch = 15

  let slot-vals = (
    "8": "b",
    "6": "a",
    "4": "d",
    "0": "c",
  )

  for i in range(10) {
    let idx = 9 - i
    let yy = y0 + i * ch
    label(x0 - 10, yy + ch / 2, text(size: 7.8pt)[#idx])
    let val = slot-vals.at(str(idx), default: none)
    at(x0, yy, rect(
      width: w * 1pt,
      height: ch * 1pt,
      fill: white,
      stroke: 0.65pt,
      align(center + horizon, if val != none { _app-b-sans(val) }),
    ))
  }

  let y6 = y0 + 3 * ch
  let y4 = y0 + 5 * ch
  label(16, y6 + ch / 2 + 23, text(size: 8.2pt)[$h(sans("d"))$])
  arrow((28, y6 + ch / 2 + 19), (x0, y6 + ch / 2), pen: 0.6pt, size: 3.5)

  // 右侧再散列折线箭头：槽位 6 -> 槽位 4
  poly-arrow(((x0 + w, y6 + ch / 2), (x0 + w + 24, y6 + ch / 2), (x0 + w + 24, y4 + ch / 2), (x0 + w, y4 + ch / 2)), pen: 0.6pt)
  label(x0 + w + 24, (y6 + y4 + ch) / 2, box(fill: white, inset: (y: 1.5pt, x: 2pt), _app-b-zh("再散列")))
})

// ---------------------------------------------------------------------------
// 图 B.5（原书 p. 788）：用于记录的栈式分配
// ---------------------------------------------------------------------------
#let app-b-fig-B-5 = diagram(290, 174, width: 78%, {
  let x0 = 84
  let y0 = 12
  let w = 22
  let ch = 15
  let dot(x, y) = label(x, y, circle(radius: 1.7pt, fill: black))

  for i in range(10) {
    let idx = 9 - i
    let yy = y0 + i * ch
    label(x0 - 10, yy + ch / 2, text(size: 7.8pt)[#idx])
    at(x0, yy, rect(width: w * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  }

  // 右侧符号记录栈（底部对齐槽位 0 的底边 y0 + 10*ch = 162）
  let sx = 164
  let sw = 48
  let bot = y0 + 10 * ch

  // 上方空白栈空间
  at(sx, bot - 8 * ch, rect(width: sw * 1pt, height: 4 * ch * 1pt, fill: white, stroke: 0.65pt))
  // 槽位 3（空闲）
  at(sx, bot - 4 * ch, rect(width: sw * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  // 槽位 2（c）、1（b）、0（a）
  at(sx, bot - 3 * ch, rect(width: sw * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, _app-b-sans("c"))))
  at(sx, bot - 2 * ch, rect(width: sw * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, _app-b-sans("b"))))
  at(sx, bot - 1 * ch, rect(width: sw * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, _app-b-sans("a"))))

  // 从槽位 8、6、0 指向栈记录的箭头
  let y8 = y0 + 1 * ch + ch / 2
  let y6 = y0 + 3 * ch + ch / 2
  let y0m = y0 + 9 * ch + ch / 2
  let ys2 = bot - 3 * ch + ch / 2
  let ys1 = bot - 2 * ch + ch / 2
  let ys0 = bot - 1 * ch + ch / 2

  dot(x0 + w / 2, y8)
  poly-arrow(((x0 + w / 2, y8), (138, y8), (138, ys1), (sx, ys1)), pen: 0.6pt)

  dot(x0 + w / 2, y6)
  poly-arrow(((x0 + w / 2, y6), (130, y6), (130, ys0), (sx, ys0)), pen: 0.6pt)

  dot(x0 + w / 2, y0m)
  poly-arrow(((x0 + w / 2, y0m), (122, y0m), (122, ys2), (sx, ys2)), pen: 0.6pt)

  // 左侧 h(c) -> 指向槽位 0 的编号（避免箭头穿过数字 0）
  label(28, 96, text(size: 8.2pt)[$h(sans("c"))$])
  poly-arrow(((28, 106), (28, y0m), (x0 - 17, y0m)), pen: 0.6pt)

  // 右侧 Next Slot 指示
  let ys3 = bot - 4 * ch + ch / 2
  arrow((sx + sw + 22, ys3), (sx + sw, ys3), pen: 0.6pt, size: 3.5)
  label(sx + sw + 38, ys3, text(size: 7.8pt, style: "italic")[下一槽位])
})

// ---------------------------------------------------------------------------
// 图 B.6（原书 p. 790）：二维散列符号表
// ---------------------------------------------------------------------------
#let app-b-fig-B-6 = diagram(342, 224, width: 90%, {
  let dot(x, y) = label(x, y, circle(radius: 1.7pt, fill: black))

  // 左侧主索引散列表（槽位 11..0）
  let lx = 62
  let lw = 18
  let lch = 13
  let ly = 58
  for i in range(12) {
    let idx = 11 - i
    let yy = ly + i * lch
    label(lx - 10, yy + lch / 2, text(size: 7.4pt)[#idx])
    at(lx, yy, rect(width: lw * 1pt, height: lch * 1pt, fill: white, stroke: 0.65pt))
  }

  let lcy(idx) = ly + (11 - idx) * lch + lch / 2

  // 主索引散列输入 h(x), h(y), h(z), h(w)（箭头指向索引编号左侧，避免穿过数字）
  let prim-inputs = (
    (10, [$h(sans("x"))$]),
    (7, [$h(sans("y"))$]),
    (5, [$h(sans("z"))$]),
    (2, [$h(sans("w"))$]),
  )
  for (idx, lbl) in prim-inputs {
    let yy = lcy(idx)
    label(18, yy, text(size: 8pt, lbl))
    arrow((31, yy), (lx - 18, yy), pen: 0.6pt, size: 3.3)
    dot(lx + lw / 2, yy)
  }

  // 右侧 4 个字段向量（各 6 个槽位，底边与左侧槽位 0 底边对齐 y = 214）
  let vtop = ly + 6 * lch // 136
  let vecs = (
    (132, 36, ("", "", "w", "y", "z", "x")),
    (184, 42, ("", "", "char", "double", "int", "real")),
    (242, 34, ("", "", "16", "8", "4", "0")),
    (292, 34, ("", "", "12", "8", "4", "4")),
  )
  for (vx, vw, rows) in vecs {
    for (r, val) in rows.enumerate() {
      let yy = vtop + r * lch
      at(vx, yy, rect(
        width: vw * 1pt,
        height: lch * 1pt,
        fill: white,
        stroke: 0.65pt,
        align(center + horizon, if val != "" { _app-b-sans-sm(val) }),
      ))
    }
  }

  // 主索引槽位连向 Name 向量（向量 1，x = 132）
  // 行 0 (x) -> cy = vtop + 5*lch + 6.5 = lcy(0)
  // 行 1 (z) -> lcy(1), 行 2 (y) -> lcy(2), 行 3 (w) -> lcy(3)
  poly-arrow(((lx + lw / 2, lcy(10)), (118, lcy(10)), (118, lcy(0)), (132, lcy(0))), pen: 0.6pt)
  poly-arrow(((lx + lw / 2, lcy(7)), (110, lcy(7)), (110, lcy(2)), (132, lcy(2))), pen: 0.6pt)
  poly-arrow(((lx + lw / 2, lcy(5)), (102, lcy(5)), (102, lcy(1)), (132, lcy(1))), pen: 0.6pt)
  poly-arrow(((lx + lw / 2, lcy(2)), (94, lcy(2)), (94, lcy(3)), (132, lcy(3))), pen: 0.6pt)

  // 顶部二级索引散列表（8 格，每格宽 20pt，居中对齐向量 1）
  let tx = 140
  let tw = 20
  let ty = 30
  let th = 16
  for i in range(8) {
    at(tx + i * tw, ty, rect(width: tw * 1pt, height: th * 1pt, fill: white, stroke: 0.65pt))
  }

  let sec-inputs = (
    (0, [$h(sans("name"))$]),
    (2, [$h(sans("length"))$]),
    (4, [$h(sans("type"))$]),
    (6, [$h(sans("offset"))$]),
  )
  for (i, lbl) in sec-inputs {
    let cx = tx + i * tw + tw / 2
    label(cx, 10, text(size: 7.8pt, lbl))
    arrow((cx, 17), (cx, ty), pen: 0.6pt, size: 3.3)
    dot(cx, ty + th / 2)
  }

  // 二级索引指向 4 个字段向量顶边 (vtop = 136)
  // name (cell 0, cx=150) -> 向量 1 (cx=150)
  arrow((150, ty + th / 2), (150, vtop), pen: 0.6pt, size: 3.5)
  // length (cell 2, cx=190) -> 向量 4 (cx=309)
  poly-arrow(((190, ty + th / 2), (190, 82), (309, 82), (309, vtop)), pen: 0.6pt)
  // type (cell 4, cx=230) -> 向量 2 (cx=205)
  poly-arrow(((230, ty + th / 2), (230, 96), (205, 96), (205, vtop)), pen: 0.6pt)
  // offset (cell 6, cx=270) -> 向量 3 (cx=259)
  poly-arrow(((270, ty + th / 2), (270, 110), (259, 110), (259, vtop)), pen: 0.6pt)
})
