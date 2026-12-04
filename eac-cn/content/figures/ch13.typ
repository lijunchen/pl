#import "drawing.typ": *

// 第 13 章第 1 部分（13.1–13.3 节，PDF pp. 689–707 / 原书 pp. 663–681）矢量插图。

#let _ch13-p1-mono(s) = text(font: "DejaVu Sans Mono", size: 7.6pt, s)
#let _ch13-p1-sm(s) = text(font: "DejaVu Sans Mono", size: 7.0pt, s)
#let _ch13-p1-zh(s) = text(font: "Noto Sans CJK SC", size: 8.2pt, s)
#let _ch13-p1-lbl(s) = text(size: 8.0pt, s)

// 辅助记号：带下标的寄存器与活跃范围名称。
#let _ch13-p1-sub(base, s) = _ch13-p1-mono([#base#sub(text(size: 6.0pt, s))])
#let _ch13-p1-rarp = _ch13-p1-mono([r#sub(text(size: 6.0pt, style: "italic", "arp"))])
#let _ch13-p1-lr(n) = text(font: "DejaVu Sans", size: 7.5pt)[LR#sub(text(size: 5.8pt, str(n)))]

// 13.2.1 节与 13.2.2 节边注 CFG 辅助函数。
#let _ch13-p1-cfg-box(cx, cy, w, h, blk-name, lines) = {
  let x0 = cx - w / 2
  let y0 = cy - h / 2
  at(x0, y0, rect(
    width: w * 1pt,
    height: h * 1pt,
    radius: 4.5pt,
    fill: white,
    stroke: 0.65pt + black,
    inset: (x: 5pt, y: 3pt),
    align(left + horizon, {
      set par(leading: 0.35em, spacing: 0.25em)
      for (i, ln) in lines.enumerate() {
        if i > 0 { linebreak() }
        ln
      }
    }),
  ))
  label(x0 - 11, y0 + 8.5, text(size: 8.0pt)[#blk-name:])
}

// ---------------------------------------------------------------------------
// 13.2.1 节边注图（原书 p. 666）：带有控制流的代码中的活跃范围
// ---------------------------------------------------------------------------
#let ch13-p1-mfig-cfg-lr = diagram(166, 152, width: 48%, {
  _ch13-p1-cfg-box(86, 22, 48, 28, [$B_1$], (_ch13-p1-sm("x ←"), _ch13-p1-sm("···")))
  _ch13-p1-cfg-box(42, 78, 48, 42, [$B_2$], (_ch13-p1-sm("x ←"), _ch13-p1-sm("y ← x"), _ch13-p1-sm("x ←")))
  _ch13-p1-cfg-box(128, 70, 44, 20, [$B_3$], (_ch13-p1-sm("···"),))
  _ch13-p1-cfg-box(86, 134, 48, 20, [$B_4$], (_ch13-p1-sm("← x"),))

  arrow((76, 36), (52, 57), pen: 0.6pt, size: 3.4)
  arrow((96, 36), (120, 60), pen: 0.6pt, size: 3.4)
  arrow((52, 99), (76, 124), pen: 0.6pt, size: 3.4)
  arrow((120, 80), (96, 124), pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 13.2.2 节边注图（原书 p. 668）：不冲突的两个活跃范围
// ---------------------------------------------------------------------------
#let ch13-p1-mfig-cfg-interference = diagram(166, 152, width: 48%, {
  let x1 = _ch13-p1-mono([x#sub(text(size: 5.5pt, "1"))])
  let x2 = _ch13-p1-mono([x#sub(text(size: 5.5pt, "2"))])
  _ch13-p1-cfg-box(86, 22, 48, 28, [$B_1$], ([#x1 #_ch13-p1-sm("←")], _ch13-p1-sm("···")))
  _ch13-p1-cfg-box(42, 78, 48, 42, [$B_2$], ([#x2 #_ch13-p1-sm("←")], [#_ch13-p1-sm("y ← ")#x2], [#x1 #_ch13-p1-sm("←")]))
  _ch13-p1-cfg-box(128, 70, 44, 20, [$B_3$], (_ch13-p1-sm("···"),))
  _ch13-p1-cfg-box(86, 134, 48, 20, [$B_4$], ([#_ch13-p1-sm("← ")#x1],))

  arrow((76, 36), (52, 57), pen: 0.6pt, size: 3.4)
  arrow((96, 36), (120, 60), pen: 0.6pt, size: 3.4)
  arrow((52, 99), (76, 124), pen: 0.6pt, size: 3.4)
  arrow((120, 80), (96, 124), pen: 0.6pt, size: 3.4)
})

// ---------------------------------------------------------------------------
// 图 13.1（原书 p. 667）：基本块中的活跃范围
// ---------------------------------------------------------------------------
#let ch13-p1-fig-13-1 = diagram(486, 194, width: 98%, {
  let y0 = 14
  let dy = 15

  // (a) 左侧行号灰色背景条
  at(4, 6, rect(width: 19pt, height: 151pt, fill: luma(85%), stroke: none))

  let ops-a = (
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@a")], _ch13-p1-sub("r", "a")),
    ("loadI",   _ch13-p1-mono("2"),                           _ch13-p1-sub("r", "2")),
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@b")], _ch13-p1-sub("r", "b")),
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@c")], _ch13-p1-sub("r", "c")),
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@d")], _ch13-p1-sub("r", "d")),
    ("mult",    [#_ch13-p1-sub("r", "a"),#_ch13-p1-sub("r", "2")], _ch13-p1-sub("r", "a")),
    ("mult",    [#_ch13-p1-sub("r", "a"),#_ch13-p1-sub("r", "b")], _ch13-p1-sub("r", "a")),
    ("mult",    [#_ch13-p1-sub("r", "a"),#_ch13-p1-sub("r", "c")], _ch13-p1-sub("r", "a")),
    ("mult",    [#_ch13-p1-sub("r", "a"),#_ch13-p1-sub("r", "d")], _ch13-p1-sub("r", "a")),
    ("storeAI", _ch13-p1-sub("r", "a"),                       [#_ch13-p1-rarp;#_ch13-p1-mono(",@a")]),
  )

  let ops-b = (
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@a")], _ch13-p1-lr(7)),
    ("loadI",   _ch13-p1-mono("2"),                           _ch13-p1-lr(8)),
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@b")], _ch13-p1-lr(6)),
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@c")], _ch13-p1-lr(4)),
    ("loadAI",  [#_ch13-p1-rarp;#_ch13-p1-mono(",@d")], _ch13-p1-lr(2)),
    ("mult",    [#_ch13-p1-lr(7),#_ch13-p1-lr(8)],            _ch13-p1-lr(5)),
    ("mult",    [#_ch13-p1-lr(5),#_ch13-p1-lr(6)],            _ch13-p1-lr(3)),
    ("mult",    [#_ch13-p1-lr(3),#_ch13-p1-lr(4)],            _ch13-p1-lr(1)),
    ("mult",    [#_ch13-p1-lr(1),#_ch13-p1-lr(2)],            _ch13-p1-lr(0)),
    ("storeAI", _ch13-p1-lr(0),                               [#_ch13-p1-rarp;#_ch13-p1-mono(",@a")]),
  )

  for i in range(10) {
    let yy = y0 + i * dy
    label(13.5, yy, text(font: "DejaVu Sans", size: 7.4pt, str(i + 1)))

    // (a) 代码行
    let (op-a, src-a, dst-a) = ops-a.at(i)
    at(28, yy - 4.5, _ch13-p1-mono(op-a))
    at(70, yy - 4.5, src-a)
    at(121, yy - 4.5, _ch13-p1-mono("⇒"))
    at(136, yy - 4.5, dst-a)

    // (b) 重命名为 LR 后的代码行
    let (op-b, src-b, dst-b) = ops-b.at(i)
    at(194, yy - 4.5, _ch13-p1-mono(op-b))
    at(236, yy - 4.5, src-b)
    at(291, yy - 4.5, _ch13-p1-mono("⇒"))
    at(306, yy - 4.5, dst-b)
  }

  // (c) 活跃范围跨度（横向水平虚线标识 MAXLIVE = 6，位于第 6 条操作 mult 开始处）
  let y-dash = y0 + 5 * dy
  at(0, 0, line(
    start: (352pt, y-dash * 1pt),
    end: (480pt, y-dash * 1pt),
    stroke: (thickness: 0.75pt, paint: luma(65%), dash: (2.5pt, 2pt)),
  ))

  let span(x, r-start, r-end, lbl, lx, ly) = {
    let ys = y0 + r-start * dy - 3.8
    let ye = y0 + r-end * dy + 3.8
    segment((x, ys), (x, ye), pen: 0.7pt)
    label(x, ys, circle(radius: 1.9pt, fill: black, stroke: none))
    label(x, ye, circle(radius: 1.9pt, fill: black, stroke: none))
    label(lx, ly, lbl)
  }

  span(362, 0, 9, _ch13-p1-rarp, 376, y0 - 3)
  span(374, 9, 9, _ch13-p1-lr(0), 374, y0 + 9 * dy - 10.5)
  span(386, 8, 8, _ch13-p1-lr(1), 386, y0 + 8 * dy - 10.5)
  span(398, 5, 8, _ch13-p1-lr(2), 398, y0 + 5 * dy - 11.5)
  span(410, 7, 7, _ch13-p1-lr(3), 410, y0 + 7 * dy - 10.5)
  span(422, 4, 7, _ch13-p1-lr(4), 422, y0 + 4 * dy - 11.5)
  span(434, 6, 6, _ch13-p1-lr(5), 434, y0 + 5 * dy - 8.5)
  span(446, 3, 6, _ch13-p1-lr(6), 446, y0 + 3 * dy - 11.5)
  span(458, 1, 5, _ch13-p1-lr(7), 445, y0 + 1 * dy - 3.8)
  span(470, 2, 5, _ch13-p1-lr(8), 470, y0 + 2 * dy - 11.5)

  // 三栏底部标签
  label(92, 178, _ch13-p1-zh("(a) 第 1.3.3 节的示例"))
  label(268, 178, _ch13-p1-zh("(b) 重命名为 LR 后的代码"))
  label(416, 178, _ch13-p1-zh("(c) 活跃范围跨度"))
})

// ---------------------------------------------------------------------------
// 图 13.2（原书 p. 672）：重叠的寄存器名称（分 (a)、(b) 两面板配合 #panels 使用）
// ---------------------------------------------------------------------------
#let ch13-p1-fig-13-2-a = diagram(214, 176, width: 96%, {
  let reg-cell(x, y, w, h, body) = {
    at(x, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.65pt + black,
      align(center + horizon, text(font: "DejaVu Sans Mono", size: 7.5pt, body)),
    ))
  }

  // 上方：浮点寄存器（128 位 Q0..Q31，叠加 D/S/H）
  label(12, 10, text(size: 7.2pt)[127])
  label(106, 10, text(size: 7.2pt)[63])
  label(200, 10, text(size: 7.2pt)[0])

  let fy = 18
  let fh = 15
  reg-cell(10, fy, 96, fh, "Q0")
  reg-cell(106, fy, 48, fh, "D0")
  reg-cell(154, fy, 24, fh, "S0")
  reg-cell(178, fy, 24, fh, "H0")

  reg-cell(10, fy + fh, 192, fh, "···")

  reg-cell(10, fy + 2 * fh, 96, fh, "Q31")
  reg-cell(106, fy + 2 * fh, 48, fh, "D31")
  reg-cell(154, fy + 2 * fh, 24, fh, "S31")
  reg-cell(178, fy + 2 * fh, 24, fh, "H31")

  at(10, fy + 3 * fh + 6, _ch13-p1-zh("浮点寄存器"))

  // 下方：通用寄存器（64 位 X0..X31，叠加 W0..W31）
  let gy = 104
  label(12, gy - 8, text(size: 7.2pt)[63])
  label(104, gy - 8, text(size: 7.2pt)[0])

  reg-cell(10, gy, 48, fh, "X0")
  reg-cell(58, gy, 48, fh, "W0")
  reg-cell(10, gy + fh, 96, fh, "···")
  reg-cell(10, gy + 2 * fh, 48, fh, "X31")
  reg-cell(58, gy + 2 * fh, 48, fh, "W31")

  at(10, gy + 3 * fh + 6, _ch13-p1-zh("通用寄存器"))
})

#let ch13-p1-fig-13-2-b = diagram(140, 176, width: 63%, {
  let reg-cell(x, y, w, h, body) = {
    at(x, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.65pt + black,
      align(center + horizon, text(font: "DejaVu Sans Mono", size: 7.5pt, body)),
    ))
  }

  label(14, 10, text(size: 7.2pt)[31])
  label(68, 10, text(size: 7.2pt)[15])
  label(96, 10, text(size: 7.2pt)[7])
  label(122, 10, text(size: 7.2pt)[0])

  let y0 = 18
  let rh = 15
  let split4 = (
    ("EAX", "AH", "AL"),
    ("ECX", "CH", "CL"),
    ("EDX", "DH", "DL"),
    ("EBX", "BH", "BL"),
  )
  for (i, (r32, r8h, r8l)) in split4.enumerate() {
    let yy = y0 + i * rh
    reg-cell(12, yy, 56, rh, r32)
    reg-cell(68, yy, 28, rh, r8h)
    reg-cell(96, yy, 28, rh, r8l)
  }

  let split2 = (
    ("EBP", "BP"),
    ("ESP", "SP"),
    ("ESI", "SI"),
    ("EDI", "DI"),
  )
  for (i, (r32, r16)) in split2.enumerate() {
    let yy = y0 + (4 + i) * rh
    reg-cell(12, yy, 56, rh, r32)
    reg-cell(68, yy, 56, rh, r16)
  }
})

// ---------------------------------------------------------------------------
// 13.2.4 节边注图（原书 p. 672）：寄存器对（D3 环绕到寄存器组末尾）
// ---------------------------------------------------------------------------
#let ch13-p1-mfig-reg-pairs = diagram(132, 84, width: 44%, {
  let rbox(x, y, w, h, name) = {
    at(x, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.65pt + black,
      align(center + horizon, text(font: "DejaVu Sans Mono", size: 7.4pt, name)),
    ))
  }

  // 第 1 行：F0 F1 F2 F3
  for (i, name) in ("F0", "F1", "F2", "F3").enumerate() {
    rbox(10 + i * 28, 6, 28, 16, name)
  }
  // 第 2 行：D0 D2
  rbox(10, 26, 56, 16, "D0")
  rbox(66, 26, 56, 16, "D2")
  // 第 3 行：D3 D1 D3
  rbox(10, 46, 28, 16, "D3")
  rbox(38, 46, 56, 16, "D1")
  rbox(94, 46, 28, 16, "D3")

  label(66, 73, _ch13-p1-zh("寄存器对"))
})

// ---------------------------------------------------------------------------
// 图 13.3（原书 p. 675）：表示一个操作列表（双向链表结构）
// ---------------------------------------------------------------------------
#let ch13-p1-fig-13-3 = diagram(406, 150, width: 92%, {
  let op-node(x, y, opcode, op1, op2, op3) = {
    let w-op = 44
    let w-f = 27
    let rh = 16
    let hdr-fill = luma(85%)

    let cell(cx, cy, w, fill-c, body) = {
      at(cx, cy, rect(
        width: w * 1pt,
        height: rh * 1pt,
        fill: fill-c,
        stroke: 0.6pt + black,
        align(center + horizon, body),
      ))
    }

    // 表头行
    cell(x, y, w-op, hdr-fill, text(font: "Noto Sans CJK SC", size: 7.5pt, weight: "bold")[操作码])
    let xx = x + w-op
    for _ in range(3) {
      for col in ("SR", "VR", "PR", "NU") {
        cell(xx, y, w-f, hdr-fill, text(font: "DejaVu Sans", size: 7.2pt, weight: "bold", col))
        xx += w-f
      }
    }

    // 数据行
    cell(x, y + rh, w-op, white, _ch13-p1-mono(opcode))
    xx = x + w-op
    for op in (op1, op2, op3) {
      for val in op {
        cell(xx, y + rh, w-f, white, val)
        xx += w-f
      }
    }
  }

  let r3 = _ch13-p1-sub("r", "3")
  let r4 = _ch13-p1-sub("r", "4")
  let dash = _ch13-p1-mono("-")
  let inf = text(size: 8.5pt)[$infinity$]
  let num(s) = _ch13-p1-mono(s)

  op-node(34, 14, "loadI", (num("12"), dash, dash, inf), (dash, dash, dash, inf), (r3, dash, dash, num("1")))
  op-node(34, 58, "load",  (r3, dash, dash, num("1")),  (dash, dash, dash, inf), (r4, dash, dash, num("1")))
  op-node(34, 102, "mult", (r3, dash, dash, inf),       (r4, dash, dash, inf), (r4, dash, dash, inf))

  // 左侧双向链表箭头
  let to-pt(p) = p.map(v => v * 1pt)
  // 顶部传入箭头
  at(0, 0, curve(stroke: 0.65pt, curve.move(to-pt((20, 4))), curve.quad(to-pt((18, 17)), to-pt((34, 22)))))
  head((34, 22), direction((18, 17), (34, 22)), pen: 0.65pt, size: 3.6)

  // 节点 1 与节点 2 之间的双向弧形指针
  at(0, 0, curve(stroke: 0.65pt, curve.move(to-pt((34, 38))), curve.cubic(to-pt((14, 43)), to-pt((14, 61)), to-pt((34, 66)))))
  head((34, 38), direction((14, 43), (34, 38)), pen: 0.65pt, size: 3.6)
  head((34, 66), direction((14, 61), (34, 66)), pen: 0.65pt, size: 3.6)

  // 节点 2 与节点 3 之间的双向弧形指针
  at(0, 0, curve(stroke: 0.65pt, curve.move(to-pt((34, 82))), curve.cubic(to-pt((14, 87)), to-pt((14, 105)), to-pt((34, 110)))))
  head((34, 82), direction((14, 87), (34, 82)), pen: 0.65pt, size: 3.6)
  head((34, 110), direction((14, 105), (34, 110)), pen: 0.65pt, size: 3.6)

  // 底部箭头
  at(0, 0, curve(stroke: 0.65pt, curve.move(to-pt((20, 144))), curve.quad(to-pt((18, 131)), to-pt((34, 126)))))
  head((34, 126), direction((18, 131), (34, 126)), pen: 0.65pt, size: 3.6)
})

// ---------------------------------------------------------------------------
// 图 13.6（原书 p. 680）：干净值与脏值的溢出对比（分 (a)、(b) 两面板）
// ---------------------------------------------------------------------------
#let _ch13-p1-spill-row(x, y, verb, idx) = {
  at(x, y, _ch13-p1-mono(verb))
  at(x + 42, y, _ch13-p1-sub("x", str(idx)))
}

#let ch13-p1-fig-13-6-a = diagram(184, 82, width: 92%, {
  // 左栏：溢出脏值
  _ch13-p1-spill-row(16, 20, "spill", 2)
  _ch13-p1-spill-row(16, 35, "restore", 3)
  _ch13-p1-spill-row(16, 50, "restore", 2)
  label(44, 72, _ch13-p1-zh("溢出脏值"))

  // 右栏：溢出干净值
  _ch13-p1-spill-row(110, 35, "restore", 3)
  _ch13-p1-spill-row(110, 50, "restore", 1)
  label(138, 72, _ch13-p1-zh("溢出干净值"))
})

#let ch13-p1-fig-13-6-b = diagram(184, 82, width: 92%, {
  // 左栏：溢出脏值
  _ch13-p1-spill-row(16, 20, "spill", 2)
  _ch13-p1-spill-row(16, 35, "restore", 3)
  _ch13-p1-spill-row(16, 50, "restore", 2)
  label(44, 72, _ch13-p1-zh("溢出脏值"))

  // 右栏：溢出干净值
  _ch13-p1-spill-row(110, 5,  "restore", 3)
  _ch13-p1-spill-row(110, 20, "restore", 1)
  _ch13-p1-spill-row(110, 35, "restore", 3)
  _ch13-p1-spill-row(110, 50, "restore", 1)
  label(138, 72, _ch13-p1-zh("溢出干净值"))
})

// 第 13 章第 2 部分（13.4 节，原书 pp. 682–699 / PDF pp. 708–725）矢量插图。

#let _ch13-p2-mono(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch13-p2-zh(s) = text(font: "Noto Sans CJK SC", size: 8.0pt, s)
#let _ch13-p2-lbl(s) = text(size: 8.0pt, s)
#let _ch13-p2-lr(sub) = text(font: "DejaVu Sans Mono", size: 7.4pt)[LR#text(size: 5.8pt, baseline: 2pt, sub)]

// 圆角代码基本块（cx, cy 为中心坐标；blk-label 在矩形左上角外侧）。
#let _ch13-p2-code-block(cx, cy, w, h, blk-label, lines) = {
  let x0 = cx - w / 2
  let y0 = cy - h / 2
  at(x0, y0, rect(
    width: w * 1pt,
    height: h * 1pt,
    radius: 4pt,
    fill: white,
    stroke: 0.65pt + black,
    inset: (x: 6pt, y: 3pt),
    align(left + horizon, grid(
      columns: 1fr,
      row-gutter: 3.5pt,
      ..lines.map(ln => {
        if type(ln) == dictionary and ln.at("center", default: false) {
          align(center, ln.body)
        } else {
          align(left, ln)
        }
      }),
    )),
  ))
  label(x0 - 11, y0 + 8.5, _ch13-p2-lbl([#blk-label:]))
}

// ---------------------------------------------------------------------------
// 图 13.7：全局着色分配器的结构（原书 p. 683 / PDF p. 709）
// ---------------------------------------------------------------------------
#let ch13-p2-fig-13-7 = diagram(458, 128, width: 98%, {
  let stage-box(x, y, w, h, body) = {
    node-box(x, y, w, h, fill: luma(88%), radius: 0pt, pen: 0.65pt, {
      set align(center)
      set par(leading: 0.25em)
      text(font: "Noto Sans CJK SC", size: 8.0pt, style: "normal", body)
    })
  }

  let bw = 56
  let bh = 30
  let y0 = 33
  let yc = y0 + bh / 2

  stage-box(36, y0, bw, bh, [查找\ 活跃范围])
  stage-box(116, y0, bw, bh, [构建\ 冲突图])
  stage-box(196, y0, bw, bh, [合并\ 复制操作])
  stage-box(276, y0, bw, bh, [估算\ 溢出代价])
  stage-box(356, y0, bw, bh, [寻找\ 图着色])
  stage-box(216, 88, 60, bh, [插入\ 溢出代码])

  // 入口箭头 -> 查找活跃范围（上方）
  arrow((8, yc - 4), (36, yc - 4), pen: 0.65pt, size: 4)
  // 查找活跃范围 -> 构建冲突图（下方，避开上方合并反馈环）
  arrow((92, yc + 4), (116, yc + 4), pen: 0.65pt, size: 4)
  // 构建冲突图 -> 合并复制操作
  arrow((172, yc), (196, yc), pen: 0.65pt, size: 4)
  // 合并复制操作 -> 估算溢出代价（下方）
  arrow((252, yc + 4), (276, yc + 4), pen: 0.65pt, size: 4)
  // 估算溢出代价 -> 寻找图着色
  arrow((332, yc), (356, yc), pen: 0.65pt, size: 4)
  // 寻找图着色 -> 出口（无溢出）
  arrow((412, yc), (448, yc), pen: 0.65pt, size: 4)
  label(429, yc - 10, _ch13-p2-zh([无溢出]))

  // 上方反馈环：合并复制操作 -> 构建冲突图（可能还有可合并的复制）
  let r = 6
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move((252pt, (yc - 5) * 1pt)),
    curve.line((258pt, (yc - 5) * 1pt)),
    curve.quad((264pt, (yc - 5) * 1pt), (264pt, (yc - 5 - r) * 1pt)),
    curve.line((264pt, 24pt)),
    curve.quad((264pt, 18pt), (258pt, 18pt)),
    curve.line((110pt, 18pt)),
    curve.quad((104pt, 18pt), (104pt, 24pt)),
    curve.line((104pt, (yc - 5 - r) * 1pt)),
    curve.quad((104pt, (yc - 5) * 1pt), (110pt, (yc - 5) * 1pt)),
    curve.line((116pt, (yc - 5) * 1pt)),
  ))
  head((116, yc - 5), (1, 0), pen: 0.65pt, size: 4)
  label(184, 9, _ch13-p2-zh([可能还有可合并的复制]))

  // 下方溢出回路：寻找图着色 -> 插入溢出代码
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move((384pt, (y0 + bh) * 1pt)),
    curve.line((384pt, 97pt)),
    curve.quad((384pt, 103pt), (378pt, 103pt)),
    curve.line((276pt, 103pt)),
  ))
  head((276, 103), (-1, 0), pen: 0.65pt, size: 4)
  label(402, 82, _ch13-p2-zh([有溢出]))

  // 插入溢出代码 -> 查找活跃范围（下方入口）
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move((216pt, 103pt)),
    curve.line((24pt, 103pt)),
    curve.quad((18pt, 103pt), (18pt, 97pt)),
    curve.line((18pt, (yc + 10) * 1pt)),
    curve.quad((18pt, (yc + 4) * 1pt), (24pt, (yc + 4) * 1pt)),
    curve.line((36pt, (yc + 4) * 1pt)),
  ))
  head((36, yc + 4), (1, 0), pen: 0.65pt, size: 4)
})

// ---------------------------------------------------------------------------
// 13.4.1 节专题旁白“图着色”中的两个示例图（原书 p. 684 / PDF p. 710）
// ---------------------------------------------------------------------------
#let ch13-p2-dig-coloring = diagram(272, 118, width: 68%, {
  let draw-graph(cx, with-edge) = {
    let p1 = (cx, 16)
    let p2 = (cx - 40, 59)
    let p3 = (cx, 59)
    let p4 = (cx + 40, 59)
    let p5 = (cx, 102)
    for e in ((p1, p2), (p1, p3), (p1, p4), (p2, p5), (p3, p5), (p4, p5)) {
      segment(e.at(0), e.at(1), pen: 0.65pt)
    }
    if with-edge {
      segment(p2, p3, pen: 0.65pt)
    }
    for (pt, n) in ((p1, "1"), (p2, "2"), (p3, "3"), (p4, "4"), (p5, "5")) {
      state(pt.at(0), pt.at(1), text(size: 8.2pt, n), r: 10.5, fill: white, pen: 0.65pt)
    }
  }

  draw-graph(58, false)
  draw-graph(214, true)
})

// ---------------------------------------------------------------------------
// 图 13.8：发现活跃范围（原书 p. 685 / PDF p. 711）
// ---------------------------------------------------------------------------
#let ch13-p2-fig-13-8 = diagram(462, 200, width: 98%, {
  let code-r(body) = text(font: "DejaVu Sans Mono", size: 7.4pt, body)
  let ssa(base, idx) = [#base#text(size: 5.8pt, baseline: 2pt, idx)]
  let lr(sub) = _ch13-p2-lr(sub)
  let dots = code-r("...")

  // ===== (a) 剪枝 SSA 形式的代码片段 =====
  let ax = 114
  _ch13-p2-code-block(ax, 22, 68, 28, [$B_0$], (
    (center: true, body: dots),
    code-r([#ssa("a", "0") ← #dots]),
  ))
  _ch13-p2-code-block(ax - 58, 84, 68, 44, [$B_1$], (
    code-r([#ssa("b", "0") ← #dots]),
    code-r([#dots ← #ssa("b", "0")]),
    code-r([#ssa("d", "0") ← #dots]),
  ))
  _ch13-p2-code-block(ax + 58, 84, 68, 44, [$B_2$], (
    code-r([#ssa("c", "0") ← #dots]),
    (center: true, body: dots),
    code-r([#ssa("d", "1") ← #ssa("c", "0")]),
  ))
  _ch13-p2-code-block(ax, 150, 96, 44, [$B_3$], (
    code-r([#ssa("d", "2") ← $phi$(#ssa("d", "0"), #ssa("d", "1"))]),
    code-r([#dots ← #ssa("a", "0")]),
    code-r([#dots ← #ssa("d", "2")]),
  ))

  arrow((ax - 6, 36), (ax - 58, 62), pen: 0.65pt, size: 3.6)
  arrow((ax + 6, 36), (ax + 58, 62), pen: 0.65pt, size: 3.6)
  arrow((ax - 58, 106), (ax - 8, 128), pen: 0.65pt, size: 3.6)
  arrow((ax + 58, 106), (ax + 8, 128), pen: 0.65pt, size: 3.6)
  label(ax, 188, _ch13-p2-zh([(a) 剪枝 SSA 形式的代码片段]))

  // ===== (b) 以活跃范围改写后的代码 =====
  let bx = 348
  _ch13-p2-code-block(bx, 22, 74, 28, [$B_0$], (
    (center: true, body: dots),
    code-r([#lr("a") ← #dots]),
  ))
  _ch13-p2-code-block(bx - 60, 84, 74, 44, [$B_1$], (
    code-r([#lr("b") ← #dots]),
    code-r([#dots ← #lr("b")]),
    code-r([#lr("d") ← #dots]),
  ))
  _ch13-p2-code-block(bx + 60, 84, 74, 44, [$B_2$], (
    code-r([#lr("c") ← #dots]),
    (center: true, body: dots),
    code-r([#lr("d") ← #lr("c")]),
  ))
  _ch13-p2-code-block(bx, 144, 78, 34, [$B_3$], (
    code-r([#dots ← #lr("a")]),
    code-r([#dots ← #lr("d")]),
  ))

  arrow((bx - 6, 36), (bx - 60, 62), pen: 0.65pt, size: 3.6)
  arrow((bx + 6, 36), (bx + 60, 62), pen: 0.65pt, size: 3.6)
  arrow((bx - 60, 106), (bx - 8, 127), pen: 0.65pt, size: 3.6)
  arrow((bx + 60, 106), (bx + 8, 127), pen: 0.65pt, size: 3.6)
  label(bx, 188, _ch13-p2-zh([(b) 以活跃范围改写后的代码]))
})

// ---------------------------------------------------------------------------
// 13.4.2 节边注图：一张冲突图（原书 p. 685 / PDF p. 711）
// ---------------------------------------------------------------------------
#let ch13-p2-mfig-ig = diagram(114, 96, width: 46%, {
  let pa = (28, 22)
  let pd = (86, 22)
  let pb = (28, 74)
  let pc = (86, 74)

  segment(pa, pd, pen: 0.65pt)
  segment(pa, pb, pen: 0.65pt)
  segment(pa, pc, pen: 0.65pt)

  for (pt, sub) in ((pa, "a"), (pd, "d"), (pb, "b"), (pc, "c")) {
    state(pt.at(0), pt.at(1), _ch13-p2-lr(sub), r: 13.5, fill: white, pen: 0.65pt)
  }
})

// ---------------------------------------------------------------------------
// 13.4.2 节边注图：重排定值顺序后的 B_1（原书 p. 686 / PDF p. 712）
// ---------------------------------------------------------------------------
#let ch13-p2-mfig-b1-reordered = diagram(116, 54, width: 50%, {
  let dots = _ch13-p2-mono("...")
  _ch13-p2-code-block(68, 27, 74, 44, [$B_1$], (
    _ch13-p2-mono([#_ch13-p2-lr("b") ← #dots]),
    _ch13-p2-mono([#_ch13-p2-lr("d") ← #dots]),
    _ch13-p2-mono([#dots ← #_ch13-p2-lr("b")]),
  ))
})

// ---------------------------------------------------------------------------
// 图 13.10：通过合并复制操作来组合活跃范围（原书 p. 688 / PDF p. 714）
// ---------------------------------------------------------------------------
#let ch13-p2-fig-13-10 = diagram(450, 174, width: 98%, {
  let code-r(body) = text(font: "DejaVu Sans Mono", size: 7.4pt, body)
  let lr(sub) = _ch13-p2-lr(sub)
  let row-y(i) = 14 + i * 16
  let dot(x, y) = label(x, y, circle(radius: 2.1pt, fill: black, stroke: none))

  let draw-line(x, y, op, args, dst) = {
    at(x, y - 5, code-r(op))
    at(x + 22, y - 5, code-r(args))
    if dst != none {
      at(x + 92, y - 5, code-r("⇒"))
      at(x + 106, y - 5, code-r(dst))
    }
  }

  // ===== (a) 合并前 =====
  let ax = 6
  let dots = code-r("...")
  draw-line(ax, row-y(0), "add", [#lr("t"), #lr("u")], lr("a"))
  at(ax + 22, row-y(1) - 5, dots)
  draw-line(ax, row-y(2), "i2i", lr("a"), lr("b"))
  draw-line(ax, row-y(3), "add", [#lr("a"), #lr("b")], lr("v"))
  draw-line(ax, row-y(4), "i2i", lr("a"), lr("c"))
  at(ax + 22, row-y(5) - 5, dots)
  draw-line(ax, row-y(6), "add", [#lr("b"), #lr("w")], lr("x"))
  draw-line(ax, row-y(7), "add", [#lr("c"), #lr("y")], lr("z"))

  // 活跃区间线段 (a)
  let xa = 154
  let xb = 169
  let xc = 184
  segment((xa, row-y(0)), (xa, row-y(4) - 2), pen: 0.75pt)
  dot(xa, row-y(0))
  dot(xa, row-y(4) - 2)
  label(xa + 7, row-y(0), code-r("a"))

  segment((xb, row-y(2)), (xb, row-y(6)), pen: 0.75pt)
  dot(xb, row-y(2))
  dot(xb, row-y(6))
  label(xb + 7, row-y(2), code-r("b"))

  segment((xc, row-y(4) + 2), (xc, row-y(7)), pen: 0.75pt)
  dot(xc, row-y(4) + 2)
  dot(xc, row-y(7))
  label(xc + 7, row-y(4) + 2, code-r("c"))

  label(96, 156, _ch13-p2-zh([(a) 合并前]))

  // ===== (b) 合并 LR_a 与 LR_b 之后 =====
  let bx = 224
  let draw-line-b(x, y, op, args, dst) = {
    at(x, y - 5, code-r(op))
    at(x + 22, y - 5, code-r(args))
    if dst != none {
      at(x + 100, y - 5, code-r("⇒"))
      at(x + 114, y - 5, code-r(dst))
    }
  }

  draw-line-b(bx, row-y(0), "add", [#lr("t"), #lr("u")], lr("ab"))
  at(bx + 22, row-y(1) - 5, dots)
  // row-y(2) 处 i2i 已被消除，保留空白行以对应左侧行号
  draw-line-b(bx, row-y(3), "add", [#lr("ab"), #lr("ab")], lr("v"))
  draw-line-b(bx, row-y(4), "i2i", lr("ab"), lr("c"))
  at(bx + 22, row-y(5) - 5, dots)
  draw-line-b(bx, row-y(6), "add", [#lr("ab"), #lr("w")], lr("x"))
  draw-line-b(bx, row-y(7), "add", [#lr("c"), #lr("y")], lr("z"))

  // 活跃区间线段 (b)
  let xab = 384
  let xc2 = 412
  segment((xab, row-y(0)), (xab, row-y(6)), pen: 0.75pt)
  dot(xab, row-y(0))
  dot(xab, row-y(6))
  label(xab + 10, row-y(0), code-r("ab"))

  segment((xc2, row-y(4) + 2), (xc2, row-y(7)), pen: 0.75pt)
  dot(xc2, row-y(4) + 2)
  dot(xc2, row-y(7))
  label(xc2 + 7, row-y(4) + 2, code-r("c"))

  label(322, 156, _ch13-p2-zh([(b) 合并 #lr("a") 与 #lr("b") 之后]))
})

// ---------------------------------------------------------------------------
// 13.4.7 节边注图：ARM A-64 上的寄存器名（原书 p. 694 / PDF p. 720）
// ---------------------------------------------------------------------------
#let ch13-p2-mfig-arm64 = diagram(184, 146, width: 66%, {
  let reg-cell(x, y, w, h, body) = at(x, y, rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: white,
    stroke: 0.6pt + black,
    align(center + horizon, text(font: "DejaVu Sans Mono", size: 7.2pt, body)),
  ))
  let bit-lbl(x, y, s) = label(x, y, text(font: "DejaVu Sans", size: 6.8pt, s))

  // 上图：浮点寄存器
  let x0 = 14
  let y0 = 18
  bit-lbl(x0, y0 - 8, "127")
  bit-lbl(x0 + 72, y0 - 8, "63")
  bit-lbl(x0 + 156, y0 - 8, "0")

  reg-cell(x0, y0, 72, 14, "Q0")
  reg-cell(x0 + 72, y0, 36, 14, "D0")
  reg-cell(x0 + 108, y0, 24, 14, "S0")
  reg-cell(x0 + 132, y0, 24, 14, "H0")

  reg-cell(x0, y0 + 14, 156, 12, "···")

  reg-cell(x0, y0 + 26, 72, 14, "Q31")
  reg-cell(x0 + 72, y0 + 26, 36, 14, "D31")
  reg-cell(x0 + 108, y0 + 26, 24, 14, "S31")
  reg-cell(x0 + 132, y0 + 26, 24, 14, "H31")

  label(92, y0 + 50, _ch13-p2-zh([浮点寄存器]))

  // 下图：通用寄存器
  let gx = 38
  let gy = 92
  bit-lbl(gx, gy - 8, "63")
  bit-lbl(gx + 108, gy - 8, "0")

  reg-cell(gx, gy, 54, 14, "X0")
  reg-cell(gx + 54, gy, 54, 14, "W0")

  reg-cell(gx, gy + 14, 108, 12, "···")

  reg-cell(gx, gy + 26, 54, 14, "X31")
  reg-cell(gx + 54, gy + 26, 54, 14, "W31")

  label(92, gy + 50, _ch13-p2-zh([通用寄存器]))
})

// ---------------------------------------------------------------------------
// 13.4.7 节边注图：Intel IA-32 寄存器名（原书 p. 695 / PDF p. 721）
// ---------------------------------------------------------------------------
#let ch13-p2-mfig-ia32 = diagram(150, 138, width: 54%, {
  let reg-cell(x, y, w, h, body) = at(x, y, rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: white,
    stroke: 0.6pt + black,
    align(center + horizon, text(font: "DejaVu Sans Mono", size: 7.2pt, body)),
  ))
  let bit-lbl(x, y, s) = label(x, y, text(font: "DejaVu Sans", size: 6.8pt, s))

  let x0 = 18
  let y0 = 18
  bit-lbl(x0, y0 - 8, "31")
  bit-lbl(x0 + 54, y0 - 8, "15")
  bit-lbl(x0 + 84, y0 - 8, "7")
  bit-lbl(x0 + 114, y0 - 8, "0")

  let rows4 = (
    ("EAX", "AH", "AL"),
    ("ECX", "CH", "CL"),
    ("EDX", "DH", "DL"),
    ("EBX", "BH", "BL"),
  )
  for (i, (r32, rh, rl)) in rows4.enumerate() {
    let yy = y0 + i * 14
    reg-cell(x0, yy, 54, 14, r32)
    reg-cell(x0 + 54, yy, 30, 14, rh)
    reg-cell(x0 + 84, yy, 30, 14, rl)
  }

  let rows2 = (
    ("EBP", "BP"),
    ("ESP", "SP"),
    ("ESI", "SI"),
    ("EDI", "DI"),
  )
  for (i, (r32, r16)) in rows2.enumerate() {
    let yy = y0 + (i + 4) * 14
    reg-cell(x0, yy, 54, 14, r32)
    reg-cell(x0 + 54, yy, 60, 14, r16)
  }
})

// 第 13 章第 3 部分（13.5–13.6 节与习题，原书 pp. 699–712 / PDF pp. 725–738）矢量插图。

#let _ch13-p3-mono(s) = text(font: "DejaVu Sans Mono", size: 7.4pt, s)
#let _ch13-p3-zh(s) = text(font: "Noto Sans CJK SC", size: 8.0pt, s)
#let _ch13-p3-lbl(s) = text(size: 8.0pt, s)
#let _ch13-p3-lr(sub) = text(font: "DejaVu Sans", size: 7.5pt)[LR#text(size: 5.8pt, baseline: 2pt, sub)]

// 圆角代码基本块（cx, cy 为中心坐标；blk-label 在矩形左上角外侧）。
#let _ch13-p3-code-block(cx, cy, w, h, blk-label, lines) = {
  let x0 = cx - w / 2
  let y0 = cy - h / 2
  at(x0, y0, rect(
    width: w * 1pt,
    height: h * 1pt,
    radius: 4pt,
    fill: white,
    stroke: 0.65pt + black,
    inset: (x: 6pt, y: 3pt),
    align(left + horizon, {
      set par(leading: 0.34em, spacing: 0.28em)
      for (i, ln) in lines.enumerate() {
        if i > 0 { linebreak() }
        ln
      }
    }),
  ))
  label(x0 - 11, y0 + 8.5, _ch13-p3-lbl([#blk-label:]))
}

// ---------------------------------------------------------------------------
// 13.5.3 节边注图：循环嵌套的 CFG（原书 p. 706 / PDF p. 732）
// ---------------------------------------------------------------------------
#let ch13-p3-mfig-loop-cfg = diagram(136, 178, width: 42%, {
  let cx = 56
  let bw = 42
  let bh = 16
  let ys = (26, 62, 102, 138)
  let blks = ([$B_0$], [$B_1$], [$B_2$], [$B_3$])

  for (i, yc) in ys.enumerate() {
    let x0 = cx - bw / 2
    let y0 = yc - bh / 2
    at(x0, y0, rect(
      width: bw * 1pt,
      height: bh * 1pt,
      radius: 3.5pt,
      fill: white,
      stroke: 0.65pt + black,
    ))
    label(x0 - 11, yc, _ch13-p3-lbl([#blks.at(i):]))
  }

  // 主干控制流箭头
  arrow((cx, 6), (cx, ys.at(0) - bh / 2), pen: 0.65pt, size: 3.6)
  arrow((cx, ys.at(0) + bh / 2), (cx, ys.at(1) - bh / 2), pen: 0.65pt, size: 3.6)
  arrow((cx, ys.at(1) + bh / 2), (cx, ys.at(2) - bh / 2), pen: 0.65pt, size: 3.6)
  arrow((cx, ys.at(2) + bh / 2), (cx, ys.at(3) - bh / 2), pen: 0.65pt, size: 3.6)
  arrow((cx, ys.at(3) + bh / 2), (cx, 170), pen: 0.65pt, size: 3.6)

  // 回边绘制辅助函数：从基本块下方主干向右折绕回基本块顶部右侧
  let loop-edge(y-bot, y-top, x-right, x-entry) = {
    let r = 4
    at(0, 0, curve(
      stroke: 0.65pt,
      curve.move((cx * 1pt, y-bot * 1pt)),
      curve.line(((x-right - r) * 1pt, y-bot * 1pt)),
      curve.quad((x-right * 1pt, y-bot * 1pt), (x-right * 1pt, (y-bot - r) * 1pt)),
      curve.line((x-right * 1pt, (y-top + r) * 1pt)),
      curve.quad((x-right * 1pt, y-top * 1pt), ((x-right - r) * 1pt, y-top * 1pt)),
      curve.line((x-entry * 1pt, y-top * 1pt)),
    ))
    arrow((x-entry, y-top), (x-entry, y-top + 7), pen: 0.65pt, size: 3.6)
  }

  // 内层循环 B_1 与 B_2 回边
  loop-edge(ys.at(1) + bh / 2 + 5, ys.at(1) - bh / 2 - 7, cx + bw / 2 + 12, cx + 10)
  loop-edge(ys.at(2) + bh / 2 + 5, ys.at(2) - bh / 2 - 7, cx + bw / 2 + 12, cx + 10)

  // 外层循环 B_3 -> B_0 回边
  loop-edge(ys.at(3) + bh / 2 + 6, ys.at(0) - bh / 2 - 7, cx + bw / 2 + 22, cx + 10)
})

// ---------------------------------------------------------------------------
// 13.5.3 节边注图：该 CFG 的瓦片树（原书 p. 706 / PDF p. 732）
// ---------------------------------------------------------------------------
#let ch13-p3-mfig-tile-tree = diagram(108, 64, width: 32%, {
  label(54, 14, _ch13-p3-lbl([$T_3$]))
  label(28, 50, _ch13-p3-lbl([$T_1$]))
  label(80, 50, _ch13-p3-lbl([$T_2$]))
  arrow((50, 22), (32, 42), pen: 0.65pt, size: 3.6)
  arrow((58, 22), (76, 42), pen: 0.65pt, size: 3.6)
})

// ---------------------------------------------------------------------------
// 图 13.12：习题 2 的控制流图（原书 p. 710 / PDF p. 736）
// ---------------------------------------------------------------------------
#let ch13-p3-fig-13-12 = diagram(278, 230, width: 66%, {
  _ch13-p3-code-block(146, 42, 82, 74, [$B_0$], (
    _ch13-p3-mono("a ← read"),
    _ch13-p3-mono("b ← read"),
    _ch13-p3-mono("c ← a + b"),
    _ch13-p3-mono("b ← c + b"),
    _ch13-p3-mono("d ← 2 × b"),
    _ch13-p3-mono("e ← c + a"),
  ))

  _ch13-p3-code-block(80, 138, 86, 74, [$B_1$], (
    _ch13-p3-mono("f ← a + 10"),
    _ch13-p3-mono("g ← f × 2"),
    _ch13-p3-mono("h ← g + 3"),
    _ch13-p3-mono("i ← f + h"),
    _ch13-p3-mono("y ← f × h"),
    _ch13-p3-mono("z ← a + d"),
  ))

  _ch13-p3-code-block(212, 138, 86, 74, [$B_3$], (
    _ch13-p3-mono("m ← c + 12"),
    _ch13-p3-mono("n ← m × 3"),
    _ch13-p3-mono("o ← n + 2"),
    _ch13-p3-mono("p ← m × d"),
    _ch13-p3-mono("y ← o × p"),
    _ch13-p3-mono("z ← c + d"),
  ))

  _ch13-p3-code-block(146, 210, 82, 22, [$B_2$], (
    _ch13-p3-mono("write y, z"),
  ))

  arrow((126, 79), (96, 101), pen: 0.65pt, size: 3.8)
  arrow((166, 79), (196, 101), pen: 0.65pt, size: 3.8)
  arrow((96, 175), (128, 199), pen: 0.65pt, size: 3.8)
  arrow((196, 175), (164, 199), pen: 0.65pt, size: 3.8)
})

// ---------------------------------------------------------------------------
// 习题 4：冲突图（原书 p. 710 / PDF p. 736）
// ---------------------------------------------------------------------------
#let ch13-p3-ex4-ig = diagram(240, 148, width: 58%, {
  let p1 = (36, 44)
  let p2 = (92, 44)
  let p4 = (148, 44)
  let p6 = (204, 44)
  let p3 = (54, 100)
  let p5 = (110, 100)
  let p7 = (166, 100)

  // 直线冲突边
  for (a, b) in (
    (p1, p2), (p2, p4), (p4, p6),
    (p3, p5), (p5, p7),
    (p1, p3), (p2, p5), (p4, p7),
    (p1, p5), (p2, p7),
  ) {
    segment(a, b, pen: 0.65pt)
  }

  // 上方弧边 (LR_2, LR_6)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move((92pt, 44pt)),
    curve.quad((148pt, -2pt), (204pt, 44pt)),
  ))

  // 下方弧边 (LR_6, LR_5)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move((204pt, 44pt)),
    curve.cubic((204pt, 128pt), (174pt, 148pt), (110pt, 100pt)),
  ))

  for (pt, sub) in (
    (p1, "1"), (p2, "2"), (p4, "4"), (p6, "6"),
    (p3, "3"), (p5, "5"), (p7, "7"),
  ) {
    state(pt.at(0), pt.at(1), _ch13-p3-lr(sub), r: 13.5, fill: white, pen: 0.65pt)
  }
})
