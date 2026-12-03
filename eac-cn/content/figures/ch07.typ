#import "drawing.typ": *

// 第 7 章（第 1 部分：7.1–7.3 节，PDF pp. 353–375）矢量插图。

#let _ch07p1_mono(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)
#let _ch07p1_sm(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch07p1_zh(s) = text(font: "Noto Sans CJK SC", size: 8.2pt, s)

#let _ch07p1_reg(idx) = text(font: "DejaVu Sans Mono", size: 7.8pt)[r#sub(idx)]

// 辅助宏：带斜杠的小写 b 空格符号（匹配图 5.x 的字符串表示）。
#let _ch07p1_blank_at(cx, cy) = {
  label(cx, cy, text(font: "DejaVu Sans Mono", size: 7.8pt)[b])
  segment((cx - 3.0, cy + 3.2), (cx + 3.0, cy - 3.2), pen: 0.55pt)
}

// 辅助宏：对齐排版的 ILOC 指令序列块。
#let _ch07p1_iloc(rows, width: 88%) = {
  let h = rows.len() * 14 + 8
  diagram(158, h, width: width, {
    for (idx, (op, args, dst)) in rows.enumerate() {
      let y = 10 + idx * 14
      at(6, y - 5, _ch07p1_sm(op))
      at(46, y - 5, _ch07p1_sm(args))
      at(106, y - 5, text(size: 7.8pt)[$#math.arrow.r.double$])
      at(122, y - 5, _ch07p1_sm(dst))
    }
  })
}

// 图 7.1：x + y + z 的不同代码形态（PDF p.355 / 原书 p.329）。
#let ch07-p1-fig-7-1 = diagram(436, 136, width: 98%, {
  // 灰色表头栏
  at(8, 4, rect(width: 124pt, height: 18pt, fill: luma(85%), stroke: none))
  at(134, 4, rect(width: 294pt, height: 18pt, fill: luma(85%), stroke: none))
  label(70, 13, text(font: "Noto Sans CJK SC", size: 8.2pt, weight: "bold")[源代码])
  label(281, 13, text(font: "Noto Sans CJK SC", size: 8.2pt, weight: "bold")[底层三地址代码])

  // 行标题
  label(24, 40, text(font: "Noto Sans CJK SC", size: 8.2pt, weight: "bold")[代码])
  label(24, 96, text(font: "Noto Sans CJK SC", size: 8.2pt, weight: "bold")[树])

  // 第 1 列：源代码 x + y + z 及三叉树
  label(92, 40, _ch07p1_mono("x + y + z"))
  label(92, 74, _ch07p1_mono("+"))
  label(70, 104, _ch07p1_mono("x"))
  label(92, 104, _ch07p1_mono("y"))
  label(114, 104, _ch07p1_mono("z"))
  arrow((87, 80), (72, 97), pen: 0.6pt, size: 3.4)
  arrow((92, 81), (92, 97), pen: 0.6pt, size: 3.4)
  arrow((97, 80), (112, 97), pen: 0.6pt, size: 3.4)

  // 辅助函数：绘制二叉树列
  let draw-col(cx, c1-a, c1-b, c2-a, c2-b, top-r, bot-l, bot-r) = {
    label(cx, 35, _ch07p1_sm[#_ch07p1_reg[1] ← #c1-a + #c1-b])
    label(cx, 48, _ch07p1_sm[#_ch07p1_reg[2] ← #c2-a + #c2-b])

    let tx = cx + 8
    let lx = cx - 10
    let rx = cx + 26
    let blx = cx - 26
    let brx = cx + 6

    label(tx, 72, _ch07p1_mono("+"))
    label(lx, 96, _ch07p1_mono("+"))
    label(rx, 96, top-r)
    label(blx, 122, bot-l)
    label(brx, 122, bot-r)

    arrow((tx - 5, 77), (lx + 3, 90), pen: 0.6pt, size: 3.4)
    arrow((tx + 5, 77), (rx - 3, 89), pen: 0.6pt, size: 3.4)
    arrow((lx - 4, 102), (blx + 3, 114), pen: 0.6pt, size: 3.4)
    arrow((lx + 4, 102), (brx - 3, 114), pen: 0.6pt, size: 3.4)
  }

  let rx = _ch07p1_reg[#emph[x]]
  let ry = _ch07p1_reg[#emph[y]]
  let rz = _ch07p1_reg[#emph[z]]
  let r1 = _ch07p1_reg[1]

  draw-col(186, rx, ry, r1, rz, rz, rx, ry)
  draw-col(286, rx, rz, r1, ry, ry, rx, rz)
  draw-col(386, ry, rz, r1, rx, rx, ry, rz)
})

// 7.2 节边注图（PDF p.356 / 原书 p.330）：将局部变量 a 加载到寄存器 r_a。
#let ch07-p1-mfig-load-a = _ch07p1_iloc(
  (
    ("loadI", [\@a], [r#sub[1]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[1]], [r#sub[#emph[a]]]),
  ),
  width: 48%,
)

// 图 7.2(b)：a - b × c 的抽象语法树（PDF p.357 / 原书 p.331）。
#let ch07-p1-fig-7-2-b = diagram(120, 82, width: 62%, {
  label(46, 12, _ch07p1_mono("-"))
  label(22, 42, _ch07p1_mono("a"))
  label(70, 42, _ch07p1_mono("×"))
  label(46, 70, _ch07p1_mono("b"))
  label(94, 70, _ch07p1_mono("c"))

  arrow((41, 17), (25, 36), pen: 0.6pt, size: 3.4)
  arrow((51, 17), (66, 36), pen: 0.6pt, size: 3.4)
  arrow((65, 47), (50, 64), pen: 0.6pt, size: 3.4)
  arrow((75, 47), (90, 64), pen: 0.6pt, size: 3.4)
})

// 图 7.2(c)：朴素代码（PDF p.357 / 原书 p.331）。
#let ch07-p1-fig-7-2-c = _ch07p1_iloc(
  (
    ("loadI", [\@a], [r#sub[1]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[1]], [r#sub[2]]),
    ("loadI", [\@b], [r#sub[3]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[3]], [r#sub[4]]),
    ("loadI", [\@c], [r#sub[5]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[5]], [r#sub[6]]),
    ("mult", [r#sub[4], r#sub[6]], [r#sub[7]]),
    ("sub", [r#sub[2], r#sub[7]], [r#sub[8]]),
  ),
  width: 82%,
)

// 图 7.3(a)–(d)：改写 a - b × c 以降低寄存器需求（PDF p.361 / 原书 p.335）。
#let ch07-p1-fig-7-3-a = ch07-p1-fig-7-2-c

#let ch07-p1-fig-7-3-b = _ch07p1_iloc(
  (
    ("loadI", [\@a], [r#sub[1]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[1]], [r#sub[1]]),
    ("loadI", [\@b], [r#sub[2]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[2]], [r#sub[2]]),
    ("loadI", [\@c], [r#sub[3]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[3]], [r#sub[3]]),
    ("mult", [r#sub[2], r#sub[3]], [r#sub[2]]),
    ("sub", [r#sub[1], r#sub[2]], [r#sub[2]]),
  ),
  width: 82%,
)

#let ch07-p1-fig-7-3-c = _ch07p1_iloc(
  (
    ("loadI", [\@c], [r#sub[1]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[1]], [r#sub[2]]),
    ("loadI", [\@b], [r#sub[3]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[3]], [r#sub[4]]),
    ("mult", [r#sub[2], r#sub[4]], [r#sub[5]]),
    ("loadI", [\@a], [r#sub[6]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[6]], [r#sub[7]]),
    ("sub", [r#sub[7], r#sub[5]], [r#sub[8]]),
  ),
  width: 82%,
)

#let ch07-p1-fig-7-3-d = _ch07p1_iloc(
  (
    ("loadI", [\@c], [r#sub[1]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[1]], [r#sub[1]]),
    ("loadI", [\@b], [r#sub[2]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[2]], [r#sub[2]]),
    ("mult", [r#sub[1], r#sub[2]], [r#sub[1]]),
    ("loadI", [\@a], [r#sub[2]]),
    ("loadAO", [r#sub[#emph[arp]], r#sub[2]], [r#sub[2]]),
    ("sub", [r#sub[2], r#sub[1]], [r#sub[1]]),
  ),
  width: 82%,
)

// 7.3.2 节边注图（PDF p.367 / 原书 p.341）：向量布局 V[3:9]。
#let ch07-p1-mfig-vector = diagram(150, 66, width: 56%, {
  label(34, 10, _ch07p1_mono("V[3:9]"))
  let x0 = 18
  let y0 = 20
  let cw = 16
  let ch = 15
  at(x0, y0, rect(width: (7 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 7) {
    segment((x0 + i * cw, y0), (x0 + i * cw, y0 + ch), pen: 0.55pt)
  }
  for i in range(7) {
    label(x0 + (i + 0.5) * cw, y0 + ch + 8, text(size: 7.5pt)[#(i + 3)])
  }
  arrow((x0, y0 + ch + 22), (x0, y0 + ch), pen: 0.6pt, size: 3.5)
  label(x0 + 10, y0 + ch + 21, _ch07p1_sm("@V"))
})

// 7.3.2 节边注图 1（PDF p.368 / 原书 p.342）：带显式长度字段的字符串。
#let ch07-p1-mfig-str-len = diagram(170, 56, width: 64%, {
  let x0 = 12
  let y0 = 8
  let cw = 16
  let ch = 15
  at(x0, y0, rect(width: (9 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 9) {
    segment((x0 + i * cw, y0), (x0 + i * cw, y0 + ch), pen: 0.55pt)
  }
  let chars = ("8", "a", "BLANK", "s", "t", "r", "i", "n", "g")
  for (i, chv) in chars.enumerate() {
    let cx = x0 + (i + 0.5) * cw
    let cy = y0 + ch / 2
    if chv == "BLANK" {
      _ch07p1_blank_at(cx, cy)
    } else {
      label(cx, cy, _ch07p1_sm(chv))
    }
  }
  arrow((x0 + cw, y0 + ch + 20), (x0 + cw, y0 + ch), pen: 0.6pt, size: 3.5)
  label(x0 + cw + 10, y0 + ch + 18, _ch07p1_sm("@b"))
})

// 7.3.2 节边注图 2（PDF p.368 / 原书 p.342）：空字符结尾的字符串。
#let ch07-p1-mfig-str-null = diagram(170, 56, width: 64%, {
  let x0 = 12
  let y0 = 8
  let cw = 16
  let ch = 15
  at(x0, y0, rect(width: (9 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 9) {
    segment((x0 + i * cw, y0), (x0 + i * cw, y0 + ch), pen: 0.55pt)
  }
  let chars = ("a", "BLANK", "s", "t", "r", "i", "n", "g", "\\0")
  for (i, chv) in chars.enumerate() {
    let cx = x0 + (i + 0.5) * cw
    let cy = y0 + ch / 2
    if chv == "BLANK" {
      _ch07p1_blank_at(cx, cy)
    } else {
      label(cx, cy, _ch07p1_sm(chv))
    }
  }
  arrow((x0, y0 + ch + 20), (x0, y0 + ch), pen: 0.6pt, size: 3.5)
  label(x0 + 10, y0 + ch + 18, _ch07p1_sm("@b"))
})

// 7.3.2 节行内图（PDF p.369 / 原书 p.343）：按行主序存储的 A[1:2, 1:4] 内存布局。
#let ch07-p1-inline-row-major = diagram(242, 66, width: 62%, {
  let x0 = 18
  let y0 = 8
  let cw = 24
  let ch = 16
  at(x0, y0, rect(width: (8 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 8) {
    segment((x0 + i * cw, y0), (x0 + i * cw, y0 + ch), pen: 0.55pt)
  }
  let cells = ("1,1", "1,2", "1,3", "1,4", "2,1", "2,2", "2,3", "2,4")
  for (i, v) in cells.enumerate() {
    label(x0 + (i + 0.5) * cw, y0 + ch / 2, text(size: 7.6pt, v))
  }
  for i in range(8) {
    label(x0 + i * cw, y0 + ch + 8, text(size: 7.2pt)[#(i * 4)])
  }
  arrow((x0, y0 + ch + 32), (x0, y0 + ch + 14), pen: 0.6pt, size: 3.4)
  label(x0 + 10, y0 + ch + 29, _ch07p1_sm("@A"))

  let ax = x0 + 6 * cw
  arrow((ax, y0 + ch + 32), (ax, y0 + ch + 14), pen: 0.6pt, size: 3.4)
  label(ax + 19, y0 + ch + 29, _ch07p1_sm("@A[2,3]"))
})

// 图 7.4：B[1:2,1:3,1:4] 按行主序排列的间接向量（PDF p.371 / 原书 p.345）。
#let ch07-p1-fig-7-4 = diagram(264, 156, width: 72%, {
  let pw = 18
  let ph = 18
  let cw = 28
  let ch = 16

  // 最外层 B 向量
  let bx = 30
  let by = 58
  label(16, by + ph, _ch07p1_mono("B"))
  at(bx, by, rect(width: pw * 1pt, height: (2 * ph) * 1pt, fill: white, stroke: 0.65pt))
  segment((bx, by + ph), (bx + pw, by + ph), pen: 0.55pt)

  // 两个中间层指针向量及对应的 3 个数据行
  let groups = (
    (
      vy: 13,
      dot-y: by + 0.5 * ph,
      row-ys: (10, 32, 54),
      rows: (
        ("1,1,1", "1,1,2", "1,1,3", "1,1,4"),
        ("1,2,1", "1,2,2", "1,2,3", "1,2,4"),
        ("1,3,1", "1,3,2", "1,3,3", "1,3,4"),
      ),
    ),
    (
      vy: 91,
      dot-y: by + 1.5 * ph,
      row-ys: (88, 110, 132),
      rows: (
        ("2,1,1", "2,1,2", "2,1,3", "2,1,4"),
        ("2,2,1", "2,2,2", "2,2,3", "2,2,4"),
        ("2,3,1", "2,3,2", "2,3,3", "2,3,4"),
      ),
    ),
  )

  let vx = 78
  let dx = 128

  for grp in groups {
    let vy = grp.vy
    label(bx + pw / 2, grp.dot-y, circle(radius: 1.8pt, fill: black))
    arrow((bx + pw / 2, grp.dot-y), (vx, vy), pen: 0.6pt, size: 3.4)

    at(vx, vy, rect(width: pw * 1pt, height: (3 * ph) * 1pt, fill: white, stroke: 0.65pt))
    segment((vx, vy + ph), (vx + pw, vy + ph), pen: 0.55pt)
    segment((vx, vy + 2 * ph), (vx + pw, vy + 2 * ph), pen: 0.55pt)

    for (r, ry) in grp.row-ys.enumerate() {
      let cy-ptr = vy + (r + 0.5) * ph
      label(vx + pw / 2, cy-ptr, circle(radius: 1.8pt, fill: black))
      arrow((vx + pw / 2, cy-ptr), (dx, ry + ch / 2), pen: 0.6pt, size: 3.4)

      at(dx, ry, rect(width: (4 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
      for c in range(1, 4) {
        segment((dx + c * cw, ry), (dx + c * cw, ry + ch), pen: 0.55pt)
      }
      for (c, val) in grp.rows.at(r).enumerate() {
        label(dx + (c + 0.5) * cw, ry + ch / 2, text(size: 7.4pt, val))
      }
    }
  }
})

// 图 7.5(b)-(c)：内情向量（PDF p.373 / 原书 p.347）。
#let _ch07p1_dope(base, bounds) = diagram(98, 126, width: 84%, {
  let cells = (base,) + bounds
  mem-stack(42, 6, 36, cells.map(c => _ch07p1_mono(c)), cell-h: 16)
  label(12, 14, _ch07p1_mono("A"))
  arrow((19, 14), (42, 14), pen: 0.6pt, size: 3.4)
})

#let ch07-p1-fig-7-5-b = _ch07p1_dope([\@x#sub[0]], ("1", "100", "1", "10", "2", "50"))
#let ch07-p1-fig-7-5-c = _ch07p1_dope([\@y#sub[0]], ("1", "10", "1", "10", "15", "35"))

// 第 7 章（第 2 部分：7.4–7.5 节与本节回顾，原书 pp. 349–365 / PDF pp. 375–391）矢量插图与控制流图。

#let _ch07-p2-code(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)
#let _ch07-p2-ph(s) = text(font: ("Libertinus Serif", "DejaVu Serif", "Noto Serif CJK SC"), style: "italic", size: 8.5pt, s)
#let _ch07-p2-zh(s) = text(font: "Noto Sans CJK SC", size: 8.2pt, s)
#let _ch07-p2-sub(s) = text(size: 6.4pt, s)

#let _ch07-p2-sym(name, sub-txt) = box([#_ch07-p2-ph(name)#sub(_ch07-p2-sub(sub-txt))])
#let _ch07-p2-msym(name, sub-txt) = box([#_ch07-p2-code(name)#sub(_ch07-p2-sub(sub-txt))])

// 带圆角拐点的四段折线箭头（用于 Fig 7.7(b) CFG 的回边与旁路边）。
#let _ch07-p2-rounded-poly(pts, r: 5, pen: 0.65pt) = {
  let (p0, p1, p2, p3) = pts
  let dx1 = if p1.at(0) > p0.at(0) { -r } else { r }
  let dy = if p2.at(1) > p1.at(1) { r } else { -r }
  let dx2 = if p3.at(0) > p2.at(0) { r } else { -r }
  let to-pt(p) = p.map(x => x * 1pt)
  at(0, 0, curve(
    stroke: pen,
    curve.move(to-pt(p0)),
    curve.line(to-pt((p1.at(0) + dx1, p1.at(1)))),
    curve.quad(to-pt(p1), to-pt((p1.at(0), p1.at(1) + dy))),
    curve.line(to-pt((p2.at(0), p2.at(1) - dy))),
    curve.quad(to-pt(p2), to-pt((p2.at(0) + dx2, p2.at(1)))),
    curve.line(to-pt(p3)),
  ))
  head(p3, direction(p2, p3), pen: pen, size: 4.2)
}

// 辅助函数：在指定 (x, y) 处排印一组等距对齐的 ILOC 代码行。
#let _ch07-p2-iloc-lines(x-lbl, x-op, x-arg, x-arr, x-dst, x-cmt, rows, y0: 10, dy: 13) = {
  for (idx, row) in rows.enumerate() {
    let y = y0 + idx * dy
    let (lbl, op, arg, arr, dst, cmt) = row
    if lbl != none {
      at(x-lbl, y - 5, _ch07-p2-code(lbl))
    }
    if op != none {
      at(x-op, y - 5, op)
    }
    if arg != none {
      at(x-arg, y - 5, arg)
    }
    if arr != none {
      at(x-arr, y - 5, text(size: 8.2pt, arr))
    }
    if dst != none {
      at(x-dst, y - 5, dst)
    }
    if cmt != none {
      at(x-cmt, y - 5, _ch07-p2-code(cmt))
    }
  }
}

// 图 7.7：布局 for 循环的通用模式（PDF p.384 / 原书 p.358）。
#let ch07-p2-fig-7-7 = diagram(374, 174, width: 98%, {
  // 面板 (a)：循环代码
  let ax = 16
  at(ax, 50, [#_ch07-p2-code("for (")#_ch07-p2-sym("e", "1");#_ch07-p2-code(";") #_ch07-p2-sym("e", "2");#_ch07-p2-code(";") #_ch07-p2-sym("e", "3");#_ch07-p2-code(") {")])
  at(ax + 16, 64, _ch07-p2-ph("loop body"))
  at(ax, 78, _ch07-p2-code("}"))
  label(60, 162, _ch07-p2-zh("(a) 循环代码"))

  // 面板 (b)：左侧 CFG
  let bx = 148
  let cx = bx + 17
  // 节点 1
  at(bx, 16, rect(width: 34pt, height: 16pt, radius: 8pt, stroke: 0.65pt, fill: white, align(center + horizon, text(size: 8.2pt)[1])))
  // 节点 2
  at(bx, 42, rect(width: 34pt, height: 16pt, radius: 8pt, stroke: 0.65pt, fill: white, align(center + horizon, text(size: 8.2pt)[2])))
  // 节点 3 / 4 合并基本块
  at(bx, 68, rect(width: 34pt, height: 42pt, radius: 8pt, stroke: 0.65pt, fill: white))
  label(cx, 79, text(size: 8.2pt)[3])
  label(cx, 99, text(size: 8.2pt)[4])
  // 节点 5
  at(bx, 124, rect(width: 34pt, height: 16pt, radius: 8pt, stroke: 0.65pt, fill: white, align(center + horizon, text(size: 8.2pt)[5])))

  // 主干箭头
  arrow((cx, 3), (cx, 16), pen: 0.65pt, size: 4)
  arrow((cx, 32), (cx, 42), pen: 0.65pt, size: 4)
  arrow((cx, 58), (cx, 68), pen: 0.65pt, size: 4)
  arrow((cx, 110), (cx, 124), pen: 0.65pt, size: 4)
  arrow((cx, 140), (cx, 152), pen: 0.65pt, size: 4)

  // 回边 4 -> 3 与旁路边 2 -> 5
  _ch07-p2-rounded-poly(((bx + 34, 99), (bx + 49, 99), (bx + 49, 79), (bx + 34, 79)), r: 5)
  _ch07-p2-rounded-poly(((bx + 34, 50), (bx + 64, 50), (bx + 64, 132), (bx + 34, 132)), r: 6)

  // 面板 (b)：右侧步骤说明表
  let tx = 228
  at(tx, 2, rect(width: 30pt, height: 15pt, fill: luma(82%), stroke: none, align(center + horizon, text(size: 8pt, weight: "bold")[步骤])))
  at(tx + 30, 2, rect(width: 112pt, height: 15pt, fill: luma(82%), stroke: none, align(center + horizon, text(size: 8pt, weight: "bold")[目的])))

  label(tx + 15, 24, text(size: 8.2pt)[1])
  at(tx + 36, 19, text(size: 8.2pt)[对 $e_1$ 求值])

  label(tx + 15, 45, text(size: 8.2pt)[2])
  at(tx + 36, 40, text(size: 8.2pt)[#emph[if] ($not e_2$)])
  at(tx + 46, 51, text(size: 8.2pt)[#emph[then goto] 5])

  label(tx + 15, 79, text(size: 8.2pt)[3])
  at(tx + 36, 74, text(size: 8.2pt)[循环体])

  label(tx + 15, 98, text(size: 8.2pt)[4])
  at(tx + 36, 93, text(size: 8.2pt)[对 $e_3$ 求值])
  at(tx + 36, 103, text(size: 8.2pt)[#emph[if] ($e_2$)])
  at(tx + 46, 113, text(size: 8.2pt)[#emph[then goto] 3])

  label(tx + 15, 132, text(size: 8.2pt)[5])
  at(tx + 36, 127, text(size: 8.2pt)[循环之后的代码])

  label(256, 162, _ch07-p2-zh("(b) 实现该循环的模式"))
})

// 7.5.2 节行内代码对 1：For 循环及 ILOC 实现（PDF p.384 / 原书 p.358）。
#let ch07-p2-inline-for = diagram(374, 128, width: 94%, {
  // 左侧 C for 循环
  let lx = 8
  at(lx, 36, _ch07-p2-code("for (i=1; i<=100; i++)"))
  at(lx, 49, _ch07-p2-code("{"))
  at(lx + 14, 62, _ch07-p2-ph("loop body"))
  at(lx, 75, _ch07-p2-code("}"))
  at(lx, 88, _ch07-p2-ph("next statement"))

  // 右侧 ILOC
  _ch07-p2-iloc-lines(150, 174, 220, 266, 280, 318, (
    (none, _ch07-p2-code("loadI"), _ch07-p2-code("1"), $std.sym.arrow.r.double$, _ch07-p2-msym("r", "i"), "// 步骤 1"),
    (none, _ch07-p2-code("loadI"), _ch07-p2-code("100"), $std.sym.arrow.r.double$, _ch07-p2-msym("r", "1"), "// 步骤 2"),
    (none, _ch07-p2-code("cmp_GT"), [#_ch07-p2-msym("r", "i");#_ch07-p2-code(",") #_ch07-p2-msym("r", "1")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "2"), none),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "2"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "2");#_ch07-p2-code(",") #_ch07-p2-msym("L", "1")], none),
    ([L#sub(_ch07-p2-sub("1"));:], _ch07-p2-ph("loop body"), none, none, none, "// 步骤 3"),
    (none, _ch07-p2-code("addI"), [#_ch07-p2-msym("r", "i");#_ch07-p2-code(", 1")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "i"), "// 步骤 4"),
    (none, _ch07-p2-code("cmp_LE"), [#_ch07-p2-msym("r", "i");#_ch07-p2-code(",") #_ch07-p2-msym("r", "1")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "3"), none),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "3"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "1");#_ch07-p2-code(",") #_ch07-p2-msym("L", "2")], none),
    ([L#sub(_ch07-p2-sub("2"));:], _ch07-p2-ph("next statement"), none, none, none, "// 步骤 5"),
  ), y0: 12, dy: 13)
})

// 7.5.2 节行内代码对 2：FORTRAN DO 循环及 ILOC 实现（PDF p.385 / 原书 p.359）。
#let ch07-p2-inline-do = diagram(374, 128, width: 94%, {
  // 左侧 FORTRAN do 循环
  let lx = 8
  at(lx + 18, 42, _ch07-p2-code("do 10 i = 1, 100, 1"))
  at(lx + 32, 55, _ch07-p2-ph("loop body"))
  at(lx, 68, _ch07-p2-code("10"))
  at(lx + 32, 68, _ch07-p2-code("continue"))
  at(lx + 18, 81, _ch07-p2-ph("next statement"))

  // 右侧 ILOC
  _ch07-p2-iloc-lines(150, 174, 220, 266, 280, 318, (
    (none, _ch07-p2-code("loadI"), _ch07-p2-code("1"), $std.sym.arrow.r.double$, _ch07-p2-msym("r", "i"), "// 步骤 1"),
    (none, _ch07-p2-code("loadI"), _ch07-p2-code("100"), $std.sym.arrow.r.double$, _ch07-p2-msym("r", "1"), "// 步骤 2"),
    (none, _ch07-p2-code("cmp_GT"), [#_ch07-p2-msym("r", "i");#_ch07-p2-code(",") #_ch07-p2-msym("r", "1")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "2"), none),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "2"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "2");#_ch07-p2-code(",") #_ch07-p2-msym("L", "1")], none),
    ([L#sub(_ch07-p2-sub("1"));:], _ch07-p2-ph("loop body"), none, none, none, "// 步骤 3"),
    (none, _ch07-p2-code("addI"), [#_ch07-p2-msym("r", "i");#_ch07-p2-code(", 1")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "i"), "// 步骤 4"),
    (none, _ch07-p2-code("cmp_LE"), [#_ch07-p2-msym("r", "i");#_ch07-p2-code(",") #_ch07-p2-msym("r", "1")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "3"), none),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "3"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "1");#_ch07-p2-code(",") #_ch07-p2-msym("L", "2")], none),
    ([L#sub(_ch07-p2-sub("2"));:], _ch07-p2-ph("next statement"), none, none, none, "// 步骤 5"),
  ), y0: 12, dy: 13)
})

// 7.5.2 节行内代码对 3：While 循环及 ILOC 实现（PDF p.386 / 原书 p.360）。
#let ch07-p2-inline-while = diagram(374, 92, width: 94%, {
  // 左侧 while 循环
  let lx = 26
  at(lx, 22, _ch07-p2-code("while (x < y) {"))
  at(lx + 14, 35, _ch07-p2-ph("loop body"))
  at(lx, 48, _ch07-p2-code("}"))
  at(lx, 61, _ch07-p2-ph("next statement"))

  // 右侧 ILOC
  _ch07-p2-iloc-lines(150, 174, 220, 266, 280, 318, (
    (none, _ch07-p2-code("cmp_GE"), [#_ch07-p2-msym("r", "x");#_ch07-p2-code(",") #_ch07-p2-msym("r", "y")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "1"), "// 步骤 2"),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "1"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "2");#_ch07-p2-code(",") #_ch07-p2-msym("L", "1")], none),
    ([L#sub(_ch07-p2-sub("1"));:], _ch07-p2-ph("loop body"), none, none, none, "// 步骤 3"),
    (none, _ch07-p2-code("cmp_LT"), [#_ch07-p2-msym("r", "x");#_ch07-p2-code(",") #_ch07-p2-msym("r", "y")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "2"), "// 步骤 4"),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "2"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "1");#_ch07-p2-code(",") #_ch07-p2-msym("L", "2")], none),
    ([L#sub(_ch07-p2-sub("2"));:], _ch07-p2-ph("next statement"), none, none, none, "// 步骤 5"),
  ), y0: 12, dy: 13)
})

// 7.5.2 节行内代码对 4：Until 循环及 ILOC 实现（PDF p.386 / 原书 p.360）。
#let ch07-p2-inline-until = diagram(374, 72, width: 94%, {
  // 左侧 until 循环
  let lx = 26
  at(lx, 12, _ch07-p2-code("{"))
  at(lx + 14, 25, _ch07-p2-ph("loop body"))
  at(lx, 38, _ch07-p2-code("} until (x < y)"))
  at(lx, 51, _ch07-p2-ph("next statement"))

  // 右侧 ILOC
  _ch07-p2-iloc-lines(150, 174, 220, 266, 280, 318, (
    ([L#sub(_ch07-p2-sub("1"));:], _ch07-p2-ph("loop body"), none, none, none, "// 步骤 3"),
    (none, _ch07-p2-code("cmp_LT"), [#_ch07-p2-msym("r", "x");#_ch07-p2-code(",") #_ch07-p2-msym("r", "y")], $std.sym.arrow.r.double$, _ch07-p2-msym("r", "2"), "// 步骤 4"),
    (none, _ch07-p2-code("cbr"), _ch07-p2-msym("r", "2"), $std.sym.arrow.r$, [#_ch07-p2-msym("L", "2");#_ch07-p2-code(",") #_ch07-p2-msym("L", "1")], none),
    ([L#sub(_ch07-p2-sub("2"));:], _ch07-p2-ph("next statement"), none, none, none, "// 步骤 5"),
  ), y0: 17, dy: 13)
})

// 图 7.8：使用线性查找实现的 case 语句（PDF p.389 / 原书 p.363）。
#let ch07-p2-fig-7-8 = diagram(336, 158, width: 92%, {
  // 面板 (a)：switch 语句
  let ax = 14
  at(ax, 8, [#_ch07-p2-code("switch (")#_ch07-p2-sym("e", "1");#_ch07-p2-code(") {")])
  at(ax + 12, 24, [#_ch07-p2-code("case 0:")])
  at(ax + 56, 24, [#_ch07-p2-code("block")#sub(_ch07-p2-sub("0"));#_ch07-p2-code(";")])
  at(ax + 56, 37, _ch07-p2-code("break;"))
  at(ax + 12, 52, [#_ch07-p2-code("case 1:")])
  at(ax + 56, 52, [#_ch07-p2-code("block")#sub(_ch07-p2-sub("1"));#_ch07-p2-code(";")])
  at(ax + 56, 65, _ch07-p2-code("break;"))
  at(ax + 12, 80, [#_ch07-p2-code("case 3:")])
  at(ax + 56, 80, [#_ch07-p2-code("block")#sub(_ch07-p2-sub("3"));#_ch07-p2-code(";")])
  at(ax + 56, 93, _ch07-p2-code("break;"))
  at(ax + 12, 108, [#_ch07-p2-code("default:")])
  at(ax + 56, 108, [#_ch07-p2-code("block")#sub(_ch07-p2-sub(emph("d")));#_ch07-p2-code(";")])
  at(ax + 56, 121, _ch07-p2-code("break;"))
  at(ax, 134, _ch07-p2-code("}"))
  label(72, 150, _ch07-p2-zh("(a) switch 语句"))

  // 面板 (b)：使用线性查找的实现
  let bx = 170
  at(bx, 8, [#_ch07-p2-msym("t", "1") $std.sym.arrow.l$ #_ch07-p2-sym("e", "1")])
  at(bx, 24, [#_ch07-p2-code("if (")#_ch07-p2-msym("t", "1") #_ch07-p2-code("= 0)")])
  at(bx + 14, 37, [#_ch07-p2-code("then block")#sub(_ch07-p2-sub("0"))])
  at(bx + 14, 52, [#_ch07-p2-code("else if (")#_ch07-p2-msym("t", "1") #_ch07-p2-code("= 1)")])
  at(bx + 28, 65, [#_ch07-p2-code("then block")#sub(_ch07-p2-sub("1"))])
  at(bx + 28, 80, [#_ch07-p2-code("else if (")#_ch07-p2-msym("t", "1") #_ch07-p2-code("= 3)")])
  at(bx + 42, 93, [#_ch07-p2-code("then block")#sub(_ch07-p2-sub("3"))])
  at(bx + 42, 108, [#_ch07-p2-code("else block")#sub(_ch07-p2-sub(emph("d")))])
  label(246, 150, _ch07-p2-zh("(b) 使用线性查找的实现"))
})

// 图 7.9：使用直接地址计算实现的 case 语句（PDF p.390 / 原书 p.364）。
#let ch07-p2-fig-7-9 = diagram(380, 190, width: 98%, {
  // 面板 (a)：switch 语句
  let ax = 8
  at(ax, 8, [#_ch07-p2-code("switch (")#_ch07-p2-sym("e", "1");#_ch07-p2-code(") {")])
  at(ax + 10, 23, _ch07-p2-code("case 0:"))
  at(ax + 54, 23, _ch07-p2-msym("block", "0"))
  at(ax + 54, 36, _ch07-p2-code("break;"))
  at(ax + 10, 50, _ch07-p2-code("case 1:"))
  at(ax + 54, 50, _ch07-p2-msym("block", "1"))
  at(ax + 54, 63, _ch07-p2-code("break;"))
  at(ax + 10, 77, _ch07-p2-code("case 2:"))
  at(ax + 54, 77, _ch07-p2-msym("block", "2"))
  at(ax + 54, 90, _ch07-p2-code("break;"))
  at(ax + 10, 104, text(size: 8.5pt)[$dots.h$])
  at(ax + 10, 118, _ch07-p2-code("case 9:"))
  at(ax + 54, 118, _ch07-p2-msym("block", "9"))
  at(ax + 54, 131, _ch07-p2-code("break;"))
  at(ax + 10, 145, _ch07-p2-code("default:"))
  at(ax + 54, 145, [#_ch07-p2-code("block")#sub(_ch07-p2-sub(emph("d")))])
  at(ax + 54, 158, _ch07-p2-code("break;"))
  at(ax, 168, _ch07-p2-code("}"))
  label(64, 182, _ch07-p2-zh("(a) switch 语句"))

  // 面板 (b)：跳转表
  let bx = 166
  at(142, 14, _ch07-p2-code("@T:"))
  let jt-cells = range(10).map(i => _ch07-p2-msym("LB", str(i)))
  mem-stack(bx, 10, 32, jt-cells, cell-h: 15.2)
  label(178, 182, _ch07-p2-zh("(b) 跳转表"))

  // 面板 (c)：地址计算
  let cx = 228
  at(cx, 44, [#_ch07-p2-msym("t", "1") $std.sym.arrow.l$ #_ch07-p2-sym("e", "1")])
  at(cx, 62, [#_ch07-p2-code("if (0 >") #_ch07-p2-msym("t", "1") #_ch07-p2-code("or") #_ch07-p2-msym("t", "1") #_ch07-p2-code("> 9)")])
  at(cx + 12, 76, [#_ch07-p2-code("then jump to") #_ch07-p2-code("LB")#sub(_ch07-p2-sub(emph("d")))])
  at(cx + 12, 90, _ch07-p2-code("else"))
  at(cx + 24, 104, [#_ch07-p2-msym("t", "2") $std.sym.arrow.l$ #_ch07-p2-code("@T +") #_ch07-p2-msym("t", "1") $times$ #_ch07-p2-code("@LL")])
  at(cx + 24, 118, [#_ch07-p2-msym("t", "3") $std.sym.arrow.l$ #_ch07-p2-code("memory(")#_ch07-p2-msym("t", "2");#_ch07-p2-code(")")])
  at(cx + 24, 132, [#_ch07-p2-code("jump to") #_ch07-p2-msym("t", "3")])
  label(300, 182, _ch07-p2-zh("(c) 地址计算"))
})

// 图 7.10：使用二分查找实现的 case 语句（PDF p.391 / 原书 p.365）。
#let ch07-p2-fig-7-10 = diagram(388, 194, width: 98%, {
  // 面板 (a)：switch 语句
  let ax = 6
  at(ax, 8, [#_ch07-p2-code("switch (")#_ch07-p2-sym("e", "1");#_ch07-p2-code(") {")])
  at(ax + 8, 23, _ch07-p2-code("case 0:"))
  at(ax + 54, 23, _ch07-p2-msym("block", "0"))
  at(ax + 54, 36, _ch07-p2-code("break;"))
  at(ax + 8, 50, _ch07-p2-code("case 15:"))
  at(ax + 54, 50, _ch07-p2-msym("block", "15"))
  at(ax + 54, 63, _ch07-p2-code("break;"))
  at(ax + 8, 77, _ch07-p2-code("case 23:"))
  at(ax + 54, 77, _ch07-p2-msym("block", "23"))
  at(ax + 54, 90, _ch07-p2-code("break;"))
  at(ax + 8, 104, text(size: 8.5pt)[$dots.h$])
  at(ax + 8, 118, _ch07-p2-code("case 99:"))
  at(ax + 54, 118, _ch07-p2-msym("block", "99"))
  at(ax + 54, 131, _ch07-p2-code("break;"))
  at(ax + 8, 145, _ch07-p2-code("default:"))
  at(ax + 54, 145, [#_ch07-p2-code("block")#sub(_ch07-p2-sub(emph("d")))])
  at(ax + 54, 158, _ch07-p2-code("break;"))
  at(ax, 168, _ch07-p2-code("}"))
  label(64, 184, _ch07-p2-zh("(a) switch 语句"))

  // 面板 (b)：查找表
  let bx = 144
  let w1 = 28
  let w2 = 36
  let ch = 14.5
  label(bx + w1 / 2, 13, text(size: 8pt)[Value])
  label(bx + w1 + w2 / 2, 13, text(size: 8pt)[Label])
  let rows = ("0", "15", "23", "37", "41", "50", "68", "72", "83", "99")
  for (i, v) in rows.enumerate() {
    let yy = 22 + i * ch
    at(bx, yy, rect(width: w1 * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, _ch07-p2-code(v))))
    at(bx + w1, yy, rect(width: w2 * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, _ch07-p2-msym("LB", v))))
  }
  label(bx + (w1 + w2) / 2, 184, _ch07-p2-zh("(b) 查找表"))

  // 面板 (c)：二分查找代码
  let cx = 228
  at(cx, 12, [#_ch07-p2-msym("t", "1") $std.sym.arrow.l$ #_ch07-p2-sym("e", "1")])
  at(cx, 28, _ch07-p2-code("down ← 0   // 下界"))
  at(cx, 41, _ch07-p2-code("up   ← 10  // 上界 + 1"))
  at(cx, 57, _ch07-p2-code("while (down + 1 < up) {"))
  at(cx + 12, 70, _ch07-p2-code("middle ← (up + down) ÷ 2"))
  at(cx + 12, 83, [#_ch07-p2-code("if (Value[middle] ≤") #_ch07-p2-msym("t", "1");#_ch07-p2-code(")")])
  at(cx + 24, 96, _ch07-p2-code("then down ← middle"))
  at(cx + 24, 109, _ch07-p2-code("else up ← middle"))
  at(cx, 122, _ch07-p2-code("}"))
  at(cx, 138, [#_ch07-p2-code("if (Value[down] =") #_ch07-p2-msym("t", "1");#_ch07-p2-code(")")])
  at(cx + 12, 151, _ch07-p2-code("then jump to Label[down]"))
  at(cx + 12, 164, [#_ch07-p2-code("else jump to") #box([#_ch07-p2-code("LB")#sub(_ch07-p2-sub(emph("d")))])])
  label(306, 184, _ch07-p2-zh("(c) 二分查找代码"))
})

// 第 7 章第 3 部分（7.6–7.8 节、本章注记与习题，PDF pp. 392–404 / 原书 pp. 366–378）矢量插图。

// 图 7.11：标准过程链接（PDF p. 396 / 原书 p. 370）
#let ch07-p3-fig-7-11 = diagram(306, 214, width: 68%, {
  let w = 92
  let xp = 24
  let xq = 190
  let pen = 0.65pt

  // 过程 p
  label(xp + w / 2, 14, text(size: 8.5pt)[过程 #emph[p]])
  at(xp, 26, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[序言])))
  // p 前半体边界与内部箭头
  segment((xp, 48), (xp, 84), pen: pen)
  segment((xp + w, 48), (xp + w, 84), pen: pen)
  arrow((xp + w / 2, 53), (xp + w / 2, 79), pen: pen, size: 4)

  at(xp, 84, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[调用前])))
  // 调用前与返回后之间：左侧闭合，右侧留白给调用/返回箭头
  segment((xp, 106), (xp, 122), pen: pen)

  at(xp, 122, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[返回后])))
  // p 后半体边界与内部箭头
  segment((xp, 144), (xp, 180), pen: pen)
  segment((xp + w, 144), (xp + w, 180), pen: pen)
  arrow((xp + w / 2, 149), (xp + w / 2, 175), pen: pen, size: 4)

  at(xp, 180, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[尾声])))

  // 过程 q
  label(xq + w / 2, 56, text(size: 8.5pt)[过程 #emph[q]])
  at(xq, 68, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[序言])))
  segment((xq, 90), (xq, 126), pen: pen)
  segment((xq + w, 90), (xq + w, 126), pen: pen)
  arrow((xq + w / 2, 95), (xq + w / 2, 121), pen: pen, size: 4)
  at(xq, 126, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[尾声])))

  // 调用与返回箭头
  arrow((xp + w, 106), (xq, 68), pen: pen, size: 4.2)
  label(150, 77, rotate(-28.7deg, reflow: true, text(size: 8pt)[调用]))

  arrow((xq, 148), (xp + w, 122), pen: pen, size: 4.2)
  label(156, 126, rotate(20.9deg, reflow: true, text(size: 8pt)[返回]))
})

// 习题 2 的两棵抽象语法树 (a) 与 (b)（PDF p. 401 / 原书 p. 375）
#let ch07-p3-ex-7-2 = diagram(368, 130, width: 82%, {
  let op(x, y, s) = label(x, y, text(font: "DejaVu Sans Mono", size: 8.5pt, s))
  let id(x, y, s) = label(x, y, text(font: "DejaVu Sans Mono", size: 8.5pt, s))
  let edge(p, q) = arrow(p, q, gap: 7.5, pen: 0.6pt, size: 3.4)

  // (a) d := (b × b) - (4 × (a × c))
  label(18, 14, text(size: 8.5pt)[(a)])
  op(70, 14, ":=")
  id(42, 40, "d")
  op(98, 40, "-")
  edge((70, 14), (42, 40))
  edge((70, 14), (98, 40))

  op(66, 66, "×")
  op(130, 66, "×")
  edge((98, 40), (66, 66))
  edge((98, 40), (130, 66))

  id(46, 92, "b")
  id(84, 92, "b")
  id(110, 92, "4")
  op(150, 92, "×")
  edge((66, 66), (46, 92))
  edge((66, 66), (84, 92))
  edge((130, 66), (110, 92))
  edge((130, 66), (150, 92))

  id(130, 118, "a")
  id(170, 118, "c")
  edge((150, 92), (130, 118))
  edge((150, 92), (170, 118))

  // (b) a + ((c × d) - b)
  label(220, 14, text(size: 8.5pt)[(b)])
  op(276, 14, "+")
  id(248, 40, "a")
  op(304, 40, "-")
  edge((276, 14), (248, 40))
  edge((276, 14), (304, 40))

  op(276, 66, "×")
  id(332, 66, "b")
  edge((304, 40), (276, 66))
  edge((304, 40), (332, 66))

  id(252, 92, "c")
  id(300, 92, "d")
  edge((276, 66), (252, 92))
  edge((276, 66), (300, 92))
})
