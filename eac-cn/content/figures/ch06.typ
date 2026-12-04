#import "drawing.typ": *

// 第 6 章第 1 部分（6.1–6.3 节，PDF pp. 301–319）矢量插图。

// 图 6.1(b)：调用图（PDF p. 305 / 原书 p. 279）
#let ch06-p1-fig-6-1-b = diagram(128, 194, width: 62%, {
  let cx = 74
  label(cx, 18, ellipse(width: 40pt, height: 22pt, fill: white, stroke: 0.65pt))
  label(cx, 18, text(size: 8.2pt)[`Main`])

  state(cx, 58, text(size: 8.2pt)[`Fie`], r: 14)
  state(cx, 98, text(size: 8.2pt)[`Foe`], r: 14)
  state(cx, 138, text(size: 8.2pt)[`Fum`], r: 14)
  state(cx, 178, text(size: 8.2pt)[`Fee`], r: 14)

  // 垂直调用边
  arrow((cx, 29), (cx, 44), pen: 0.65pt, size: 4)
  arrow((cx, 72), (cx, 84), pen: 0.65pt, size: 4)
  arrow((cx, 112), (cx, 124), pen: 0.65pt, size: 4)
  arrow((cx, 152), (cx, 164), pen: 0.65pt, size: 4)

  // 左侧弯曲调用边：Foe -> Fee
  curved-arrow((cx - 14, 98), (cx - 14, 178), bend: 40, pen: 0.65pt)
})

// 图 6.2：典型的活动记录（PDF p. 309 / 原书 p. 283）
#let ch06-p1-fig-6-2 = diagram(404, 226, width: 92%, {
  let draw-ar(x, y, w) = {
    let cells = (
      (32, [#emph[局部数据区]]),
      (19, [#emph[调用者的 ARP]]),
      (19, [#emph[可寻址性]]),
      (19, [#emph[返回地址]]),
      (19, [#emph[返回值]]),
      (19, [#emph[寄存器保存区]]),
      (32, [#emph[参数区]]),
    )
    let cur-y = y
    for (h, body) in cells {
      at(x, cur-y, rect(
        width: w * 1pt,
        height: h * 1pt,
        fill: white,
        stroke: 0.65pt,
        align(center + horizon, text(size: 8.2pt, body)),
      ))
      cur-y += h
    }
  }

  let x1 = 78
  let y1 = 36
  let w = 104
  draw-ar(x1, y1, w)
  label(x1 + w / 2, 214, text(size: 8.4pt)[被调用者的 AR])

  // 左侧 ARP 偏移指示箭头
  arrow((36, y1), (x1, y1), pen: 0.65pt, size: 4)
  label(56, y1 + 8.5, text(size: 7.8pt)[`ARP + n`])

  arrow((36, y1 + 32), (x1, y1 + 32), pen: 0.65pt, size: 4)
  label(56, y1 + 24, text(size: 7.8pt)[`ARP`])

  arrow((36, y1 + 159), (x1, y1 + 159), pen: 0.65pt, size: 4)
  label(56, y1 + 169, text(size: 7.8pt)[`ARP - m`])

  // 调用者的 AR（略微上移）
  let x2 = 228
  let y2 = 16
  draw-ar(x2, y2, w)
  label(x2 + w / 2, 194, text(size: 8.4pt)[调用者的 AR])

  // 被调用者的 Caller's ARP -> 调用者的 ARP 位置（平滑 S 形曲线）
  let p-start = (x1 + w, y1 + 32 + 9.5)
  let p-end = (x2, y2 + 32)
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt(p-start)),
    curve.cubic(
      to-pt((x1 + w + 24, p-start.at(1))),
      to-pt((x2 - 24, p-end.at(1))),
      to-pt(p-end),
    ),
  ))
  head(p-end, (1, 0), pen: 0.65pt, size: 4)

  // 调用者的 Caller's ARP -> ...
  let q-start = (x2 + w, y2 + 32 + 9.5)
  arrow(q-start, (x2 + w + 34, q-start.at(1)), pen: 0.65pt, size: 4)
  label(x2 + w + 46, q-start.at(1), text(size: 8.5pt)[`...`])
})

// p. 312 上边注图：AR 的栈式分配（p 调用 q，q 调用 r）
#let ch06-p1-mfig-stack-alloc = diagram(166, 84, width: 48%, {
  let sx = 46
  let sy = 14
  let sw = 56
  let sh = 18

  mem-stack(sx, sy, sw, (
    [$r$ 的 AR],
    [$q$ 的 AR],
    [$p$ 的 AR],
  ), cell-h: sh, pen: 0.65pt)

  arrow((12, sy), (sx, sy), pen: 0.65pt, size: 4)
  label(28, sy + 9, text(size: 7.8pt)[`TOS`])

  arrow((sx + sw + 14, sy + 3 * sh), (sx + sw + 14, sy), pen: 0.65pt, size: 4)
  label(sx + sw + 34, sy + 1.5 * sh, rotate(-90deg, reflow: true, text(size: 7.8pt)[栈增长方向]))
})

// p. 312 下边注图：扩展栈分配的 AR
#let ch06-p1-mfig-extend-ar = diagram(204, 178, width: 56%, {
  let sx = 50
  let sw = 84
  let y0 = 12
  let h-space = 36
  let h-local = 76
  let h-slot = 19

  // A 的空间（灰色填充）
  at(sx, y0, rect(
    width: sw * 1pt,
    height: h-space * 1pt,
    fill: luma(88%),
    stroke: 0.65pt,
    align(center + horizon, text(size: 8pt)[#emph[$A$ 的空间]]),
  ))

  // 局部数据区外框
  let y-local = y0 + h-space
  at(sx, y-local, rect(
    width: sw * 1pt,
    height: h-local * 1pt,
    fill: white,
    stroke: 0.65pt,
  ))

  // 虚线分隔的“指向 A 的指针”槽位
  let y-ptr-top = y-local + 14
  let y-ptr-bot = y-ptr-top + 20
  let dashed = (thickness: 0.55pt, dash: "dashed")
  segment((sx, y-ptr-top), (sx + sw, y-ptr-top), pen: dashed)
  segment((sx, y-ptr-bot), (sx + sw, y-ptr-bot), pen: dashed)
  label(sx + sw / 2, (y-ptr-top + y-ptr-bot) / 2, text(size: 7.8pt)[#emph[指向 $A$ 的指针]])
  label(sx + sw / 2, y-local + h-local - 18, text(size: 8pt)[#emph[局部数据区]])

  // 调用者的 ARP 与 ...
  let y-carp = y-local + h-local
  at(sx, y-carp, rect(
    width: sw * 1pt,
    height: h-slot * 1pt,
    fill: white,
    stroke: 0.65pt,
    align(center + horizon, text(size: 8pt)[#emph[调用者的 ARP]]),
  ))
  at(sx, y-carp + h-slot, rect(
    width: sw * 1pt,
    height: h-slot * 1pt,
    fill: white,
    stroke: 0.65pt,
    align(center + horizon, text(size: 8.2pt)[`...`]),
  ))

  // 左侧指针：New TOS / Old TOS / ARP
  arrow((14, y0), (sx, y0), pen: 0.65pt, size: 4)
  label(31, y0 + 11, text(size: 7.6pt)[新 `TOS`])

  arrow((14, y-local), (sx, y-local), pen: 0.65pt, size: 4)
  label(31, y-local + 11, text(size: 7.6pt)[旧 `TOS`])

  arrow((14, y-carp), (sx, y-carp), pen: 0.65pt, size: 4)
  label(31, y-carp + 10, text(size: 7.6pt)[`ARP`])

  // 右侧曲线箭头：指向 A 的指针 -> A 的空间底端（旧 TOS）
  let py = (y-ptr-top + y-ptr-bot) / 2
  let to-pt(p) = p.map(v => v * 1pt)
  at(0, 0, curve(
    stroke: 0.65pt,
    curve.move(to-pt((sx + sw, py))),
    curve.cubic(
      to-pt((sx + sw + 22, py)),
      to-pt((sx + sw + 22, y-local)),
      to-pt((sx + sw, y-local)),
    ),
  ))
  head((sx + sw, y-local), (-1, 0), pen: 0.65pt, size: 4)

  // 右侧呼叫者 ARP 链箭头
  let cy = y-carp + h-slot / 2
  arrow((sx + sw, cy), (sx + sw + 32, cy), pen: 0.65pt, size: 4)
  label(sx + sw + 22, cy - 8, text(size: 8.2pt)[`...`])
})

// p. 314 边注图：对象记录的格式
#let ch06-p1-mfig-or-format = diagram(134, 118, width: 38%, {
  let sx = 54
  let sy = 12
  let sw = 40
  let sh1 = 16
  let sh2 = 64

  at(sx, sy, rect(width: sw * 1pt, height: sh1 * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, text(size: 8pt, style: "italic")[class])))
  at(sx, sy + sh1, rect(width: sw * 1pt, height: sh1 * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, text(size: 8pt, style: "italic")[code])))
  at(sx, sy + 2 * sh1, rect(width: sw * 1pt, height: sh2 * 1pt, fill: white, stroke: 0.65pt, align(center + horizon, rotate(-90deg, reflow: true, text(size: 8pt)[其他成员]))))

  arrow((18, sy), (sx, sy), pen: 0.65pt, size: 4)
  label(36, sy + 10, text(size: 7.8pt)[`ORP`])
})

// 内部辅助：三列类作用域表（用于图 6.3(b)）
#let _ch06-class-table(x, y, w1, w2, w3, rows, cell-h: 14, pen: 0.6pt) = {
  for (i, row) in rows.enumerate() {
    let yy = y + i * cell-h
    for (j, w) in ((0, w1), (w1, w2), (w1 + w2, w3)) {
      let col = if j == 0 { 0 } else if j == w1 { 1 } else { 2 }
      at(x + j, yy, rect(
        width: w * 1pt,
        height: cell-h * 1pt,
        fill: white,
        stroke: pen,
        align(center + horizon, text(size: 7.8pt, row.at(col))),
      ))
    }
  }
}

// 内部辅助：右侧对齐字段标签（用于图 6.3(c)）
#let _ch06-field-label(right-x, cy, body) = {
  at(right-x - 58, cy - 8, box(width: 58pt, height: 16pt, align(right + horizon, body)))
}

// 图 6.3(a)：类定义（PDF p. 315 / 原书 p. 289）
#let ch06-p1-fig-6-3-a = diagram(214, 178, width: 95%, {
  let dashed = (thickness: 0.6pt, dash: "dashed")
  let code(x, y, s) = at(x, y, text(size: 7.6pt, raw(s)))

  at(6, 6, rect(width: 202pt, height: 78pt, fill: white, stroke: dashed))
  code(14, 13, "Class Point {")
  code(14, 25, "    public int x, y;")
  code(14, 37, "    private int z;")
  code(14, 49, "    public void draw() {...};")
  code(14, 61, "    public void move() {...};")
  code(14, 73, "}")

  at(6, 92, rect(width: 202pt, height: 78pt, fill: white, stroke: dashed))
  code(14, 99, "Class ColorPoint extends Point {")
  code(14, 111, "    private Color c;")
  code(14, 123, "    public void draw() {...};")
  code(14, 135, "    public void setc( Color x )")
  code(14, 147, "        { this.c = x };")
  code(14, 159, "}")
})

// 图 6.3(b)：对应的作用域表（PDF p. 315 / 原书 p. 289）
#let ch06-p1-fig-6-3-b = diagram(218, 186, width: 96%, {
  let gray-pen = 0.75pt + luma(45%)
  let to-pt(p) = p.map(x => x * 1pt)

  at(48, 6, text(size: 8pt)[类：`Point`])
  at(48, 18, text(size: 8pt)[超类：#emph[无]])
  _ch06-class-table(48, 32, 36, 44, 48, (
    ([`x`], [`int`], [`public`]),
    ([`y`], [`int`], [`public`]),
    ([`z`], [`int`], [`private`]),
    ([`draw`], [`void()`], [`public`]),
    ([`move`], [`void()`], [`public`]),
  ), cell-h: 14)

  at(82, 110, text(size: 8pt)[类：`ColorPoint`])
  at(82, 122, text(size: 8pt)[超类：`Point`])
  _ch06-class-table(82, 136, 36, 44, 48, (
    ([`c`], [`Color`], [`private`]),
    ([`draw`], [`void()`], [`public`]),
    ([`setc`], [`void()`], [`public`]),
  ), cell-h: 14)

  // 灰色超类指针箭头：ColorPoint -> Point
  at(0, 0, curve(
    stroke: gray-pen,
    curve.move(to-pt((78, 126))),
    curve.cubic(to-pt((14, 126)), to-pt((14, 34)), to-pt((46, 34))),
  ))
  head((46, 34), (1, 0), pen: gray-pen, size: 4)
})

// 图 6.3(c)：Point、ColorPoint、aPoint 和 aColorPoint 的对象记录（PDF p. 315 / 原书 p. 289）
#let ch06-p1-fig-6-3-c = diagram(486, 266, width: 98%, {
  let sw = 26
  let sh = 14.5
  let gray-pen = 0.65pt + luma(48%)

  let draw-slots(x, y, w, n, fields) = {
    at(x, y, rect(width: w * 1pt, height: (n * sh) * 1pt, fill: white, stroke: 0.65pt))
    for i in range(1, n) {
      segment((x, y + i * sh), (x + w, y + i * sh), pen: 0.55pt)
    }
    for (i, f) in fields.enumerate() {
      _ch06-field-label(x - 4, y + (i + 0.5) * sh, f)
    }
  }

  let dot-at(x, y) = label(x, y, circle(radius: 1.8pt, fill: black))

  // 1. 实例 aPoint
  let ix = 52
  let iy1 = 18
  draw-slots(ix, iy1, sw, 5, (
    text(size: 7.6pt, style: "italic")[class],
    text(size: 7.6pt, style: "italic")[code],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[x:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[y:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[z:],
  ))
  dot-at(ix + sw / 2, iy1 + 0.5 * sh)
  dot-at(ix + sw / 2, iy1 + 1.5 * sh)
  label(ix + sw / 2, iy1 + 5 * sh + 11, text(font: "DejaVu Sans Mono", size: 8pt)[aPoint])

  // 2. 实例 aColorPoint
  let iy2 = 120
  draw-slots(ix, iy2, sw, 6, (
    text(size: 7.6pt, style: "italic")[class],
    text(size: 7.6pt, style: "italic")[code],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[x:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[y:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[z:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[c:],
  ))
  dot-at(ix + sw / 2, iy2 + 0.5 * sh)
  dot-at(ix + sw / 2, iy2 + 1.5 * sh)
  label(ix + sw / 2, iy2 + 6 * sh + 11, text(font: "DejaVu Sans Mono", size: 8pt)[aColorPoint])

  // 3. 类 ColorPoint
  let ccx = 178
  let ccy = 66
  draw-slots(ccx, ccy, sw, 5, (
    text(size: 7.6pt, style: "italic")[class],
    text(size: 7.6pt, style: "italic")[code],
    text(size: 7.6pt, style: "italic")[methods],
    text(size: 7.6pt, style: "italic")[superclass],
    text(size: 7.6pt, style: "italic")[others],
  ))
  dot-at(ccx + sw / 2, ccy + 0.5 * sh)
  dot-at(ccx + sw / 2, ccy + 2.5 * sh)
  dot-at(ccx + sw / 2, ccy + 3.5 * sh)
  label(ccx + sw / 2, ccy + 5 * sh + 12, text(size: 8pt)[类 `ColorPoint`])

  // 4. ColorPoint 的方法向量
  let cmx = 234
  let cmy = 96
  let mw = 48
  at(cmx, cmy, rect(width: mw * 1pt, height: (3 * sh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 3) {
    segment((cmx, cmy + i * sh), (cmx + mw, cmy + i * sh), pen: 0.55pt)
  }
  for (i, m) in ("draw", "move", "setc").enumerate() {
    at(cmx + 5, cmy + (i + 0.5) * sh - 5, text(font: "DejaVu Sans Mono", size: 7.5pt, m))
    dot-at(cmx + mw - 7, cmy + (i + 0.5) * sh)
  }

  // 5. 类 Point
  let cpx = 360
  let cpy = 66
  draw-slots(cpx, cpy, sw, 5, (
    text(size: 7.6pt, style: "italic")[class],
    text(size: 7.6pt, style: "italic")[code],
    text(size: 7.6pt, style: "italic")[methods],
    text(size: 7.6pt, style: "italic")[superclass],
    text(size: 7.6pt, style: "italic")[others],
  ))
  dot-at(cpx + sw / 2, cpy + 0.5 * sh)
  dot-at(cpx + sw / 2, cpy + 2.5 * sh)
  dot-at(cpx + sw / 2, cpy + 3.5 * sh)
  label(cpx + sw / 2, cpy + 5 * sh + 12, text(size: 8pt)[类 `Point`])

  // 6. Point 的方法向量
  let pmx = 408
  let pmy = 96
  at(pmx, pmy, rect(width: mw * 1pt, height: (2 * sh) * 1pt, fill: white, stroke: 0.65pt))
  segment((pmx, pmy + sh), (pmx + mw, pmy + sh), pen: 0.55pt)
  for (i, m) in ("draw", "move").enumerate() {
    at(pmx + 5, pmy + (i + 0.5) * sh - 5, text(font: "DejaVu Sans Mono", size: 7.5pt, m))
    dot-at(pmx + mw - 7, pmy + (i + 0.5) * sh)
  }

  // 7. 底层方法代码圆圈
  let r-meth = 15
  state(166, 200, text(font: "DejaVu Sans Mono", size: 7.8pt)[draw], r: r-meth)
  state(216, 224, text(font: "DejaVu Sans Mono", size: 7.8pt)[setc], r: r-meth)
  label(191, 252, text(size: 8pt)[`ColorPoint` 的方法])

  state(332, 200, text(font: "DejaVu Sans Mono", size: 7.8pt)[move], r: r-meth)
  state(382, 224, text(font: "DejaVu Sans Mono", size: 7.8pt)[draw], r: r-meth)
  label(357, 252, text(size: 8pt)[`Point` 的方法])

  // 8. 黑色结构指针连线
  // aPoint.class -> Class Point
  poly-arrow(((ix + sw / 2, iy1 + 0.5 * sh), (cpx + 5, iy1 + 0.5 * sh), (cpx + 5, cpy)), pen: 0.6pt)

  // aPoint.code -> Point 方法向量
  poly-arrow(((ix + sw / 2, iy1 + 1.5 * sh), (pmx + mw / 2, iy1 + 1.5 * sh), (pmx + mw / 2, pmy)), pen: 0.6pt)

  // aColorPoint.class -> Class ColorPoint
  poly-arrow(((ix + sw / 2, iy2 + 0.5 * sh), (94, iy2 + 0.5 * sh), (94, 54), (ccx + sw / 2, 54), (ccx + sw / 2, ccy)), pen: 0.6pt)

  // aColorPoint.code -> ColorPoint 方法向量
  poly-arrow(((ix + sw / 2, iy2 + 1.5 * sh), (106, iy2 + 1.5 * sh), (106, 47), (cmx + mw / 2, 47), (cmx + mw / 2, cmy)), pen: 0.6pt)

  // Class ColorPoint.class -> to class class
  poly-arrow(((ccx + sw / 2, ccy + 0.5 * sh), (214, ccy + 0.5 * sh), (214, 14), (402, 14)), pen: 0.6pt)
  at(407, 8, text(size: 7.6pt, style: "italic")[指向类 `class`])

  // Class Point.class -> 汇入 to class class 线
  poly-arrow(((cpx + sw / 2, cpy + 0.5 * sh), (394, cpy + 0.5 * sh), (394, 15)), pen: 0.6pt)

  // Class ColorPoint.methods -> ColorPoint 方法向量
  arrow((ccx + sw / 2, ccy + 2.5 * sh), (cmx, ccy + 2.5 * sh), pen: 0.6pt, size: 4)

  // Class ColorPoint.superclass -> Class Point
  poly-arrow(((ccx + sw / 2, ccy + 3.5 * sh), (222, ccy + 3.5 * sh), (222, 55), (cpx + sw - 5, 55), (cpx + sw - 5, cpy)), pen: 0.6pt)

  // Class Point.methods -> Point 方法向量
  arrow((cpx + sw / 2, cpy + 2.5 * sh), (pmx, cpy + 2.5 * sh), pen: 0.6pt, size: 4)

  // Class Point.superclass -> 接地符号（null）
  let gnd-x = 394
  let gnd-y = cpy + 3.5 * sh
  segment((cpx + sw / 2, gnd-y), (gnd-x, gnd-y), pen: 0.6pt)
  segment((gnd-x, gnd-y), (gnd-x, gnd-y + 13), pen: 0.6pt)
  segment((gnd-x - 5, gnd-y + 13), (gnd-x + 5, gnd-y + 13), pen: 0.7pt)
  segment((gnd-x - 3, gnd-y + 15.5), (gnd-x + 3, gnd-y + 15.5), pen: 0.7pt)
  segment((gnd-x - 1.2, gnd-y + 18), (gnd-x + 1.2, gnd-y + 18), pen: 0.7pt)

  // 9. 灰色方法指针连线
  // ColorPoint.draw -> ColorPoint 的 draw
  poly-arrow(((cmx + mw - 7, cmy + 0.5 * sh), (294, cmy + 0.5 * sh), (294, 200), (166 + r-meth, 200)), pen: gray-pen)
  // ColorPoint.move -> Point 的 move
  poly-arrow(((cmx + mw - 7, cmy + 1.5 * sh), (302, cmy + 1.5 * sh), (302, 200), (332 - r-meth, 200)), pen: gray-pen)
  // ColorPoint.setc -> ColorPoint 的 setc
  poly-arrow(((cmx + mw - 7, cmy + 2.5 * sh), (287, cmy + 2.5 * sh), (287, 224), (216 + r-meth, 224)), pen: gray-pen)

  // Point.draw -> Point 的 draw
  poly-arrow(((pmx + mw - 7, pmy + 0.5 * sh), (472, pmy + 0.5 * sh), (472, 224), (382 + r-meth, 224)), pen: gray-pen)
  // Point.move -> Point 的 move
  poly-arrow(((pmx + mw - 7, pmy + 1.5 * sh), (464, pmy + 1.5 * sh), (464, 200), (332 + r-meth, 200)), pen: gray-pen)
})

// 第 6 章第 2 部分（6.4–6.5 节，PDF pp. 319–335）矢量插图。

// 圆角折线箭头（各拐角按半径 r 平滑过渡）。
#let _ch06-p2-routed-arrow(points, radius: 5, pen: 0.65pt, size: 4.5) = {
  let to-pt(p) = p.map(x => x * 1pt)
  let n = points.len()
  let elems = (curve.move(to-pt(points.first())),)
  for i in range(1, n - 1) {
    let a = points.at(i - 1)
    let b = points.at(i)
    let c = points.at(i + 1)
    let d1 = direction(a, b)
    let d2 = direction(b, c)
    let l1 = calc.sqrt((b.at(0) - a.at(0)) * (b.at(0) - a.at(0)) + (b.at(1) - a.at(1)) * (b.at(1) - a.at(1)))
    let l2 = calc.sqrt((c.at(0) - b.at(0)) * (c.at(0) - b.at(0)) + (c.at(1) - b.at(1)) * (c.at(1) - b.at(1)))
    let r = calc.min(radius, calc.min(l1 / 2, l2 / 2))
    let p-in = (b.at(0) - r * d1.at(0), b.at(1) - r * d1.at(1))
    let p-out = (b.at(0) + r * d2.at(0), b.at(1) + r * d2.at(1))
    elems.push(curve.line(to-pt(p-in)))
    elems.push(curve.quad(to-pt(b), to-pt(p-out)))
  }
  elems.push(curve.line(to-pt(points.last())))
  at(0, 0, curve(stroke: pen, ..elems))
  head(points.last(), direction(points.at(n - 2), points.last()), pen: pen, size: size)
}

// 空指针 / 无效指针接地符号。
#let _ch06-p2-null-ground(x, y, dx: 14, dy: 7, pen: 0.65pt) = {
  let gx = x + dx
  let gy = y + dy
  segment((x, y), (gx, y), pen: pen)
  segment((gx, y), (gx, gy), pen: pen)
  segment((gx - 7, gy), (gx + 7, gy), pen: pen)
  segment((gx - 4.5, gy + 3), (gx + 4.5, gy + 3), pen: pen)
  segment((gx - 2, gy + 6), (gx + 2, gy + 6), pen: pen)
}

// 活动记录槽位栈：ARP 分界线在 y + 43，可寻址性槽位中心在 y + 52。
#let _ch06-p2-ar(x, y, title, w: 98, pen: 0.65pt) = {
  label(x + w / 2, y - 10, text(size: 8.2pt)[#emph(title)])
  let slots = (
    ([#emph[局部数据区]], 25),
    ([#emph[调用者的 ARP]], 18),
    ([#emph[可寻址性]], 18),
    ([#emph[返回地址]], 18),
    ([#emph[返回值]], 18),
    ([#emph[寄存器保存区]], 25),
    ([#emph[参数区]], 25),
  )
  let cy = y
  for (name, h) in slots {
    at(x, cy, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: pen,
      align(center + horizon, text(size: 8pt, name)),
    ))
    cy += h
  }
}

// 图 6.4：使用访问链（PDF p. 327 / 原书 p. 301）。
#let ch06-p2-fig-6-4 = diagram(444, 224, width: 94%, {
  let w = 98
  let (x2, y2) = (46, 64)
  let (x1, y1) = (180, 44)
  let (x0, y0) = (314, 24)

  _ch06-p2-ar(x2, y2, [层级 2], w: w)
  _ch06-p2-ar(x1, y1, [层级 1], w: w)
  _ch06-p2-ar(x0, y0, [层级 0], w: w)

  // ARP 指向层级 2 AR
  label(14, y2 + 43, text(font: "DejaVu Sans Mono", size: 7.8pt)[ARP])
  arrow((26, y2 + 43), (x2, y2 + 43), pen: 0.65pt, size: 4)

  // 层级 2 可寻址性 -> 层级 1 ARP 分界线
  _ch06-p2-routed-arrow(
    ((x2 + w, y2 + 52), (x2 + w + 18, y2 + 52), (x2 + w + 18, y1 + 43), (x1, y1 + 43)),
    radius: 5,
    size: 4,
  )

  // 层级 1 可寻址性 -> 层级 0 ARP 分界线
  _ch06-p2-routed-arrow(
    ((x1 + w, y1 + 52), (x1 + w + 18, y1 + 52), (x1 + w + 18, y0 + 43), (x0, y0 + 43)),
    radius: 5,
    size: 4,
  )

  // 层级 0 可寻址性 -> 空指针接地符
  _ch06-p2-null-ground(x0 + w, y0 + 52)
})

// 图 6.5：使用全局 display 表（PDF p. 328 / 原书 p. 302）。
#let ch06-p2-fig-6-5 = diagram(450, 286, width: 94%, {
  // 左上角：全局 display 表
  let (dx, dy) = (26, 24)
  let dw = 64
  let ch = 16
  label(dx + dw / 2, dy - 11, text(size: 8.2pt)[#emph[全局 display 表]])
  mem-stack(dx, dy, dw, (
    [#emph[层级 0]],
    [#emph[层级 1]],
    [#emph[层级 2]],
    [#emph[层级 3]],
  ), cell-h: ch)

  // 三个活动记录
  let w = 98
  let (x2, y2) = (50, 124)
  let (x1, y1) = (198, 92)
  let (x0, y0) = (336, 62)

  _ch06-p2-ar(x2, y2, [层级 2], w: w)
  _ch06-p2-ar(x1, y1, [层级 1], w: w)
  _ch06-p2-ar(x0, y0, [层级 0], w: w)

  // ARP 指向层级 2 AR
  label(15, y2 + 43, text(font: "DejaVu Sans Mono", size: 7.8pt)[ARP])
  arrow((27, y2 + 43), (x2, y2 + 43), pen: 0.65pt, size: 4)

  // 层级 0 表项 -> 层级 0 ARP
  _ch06-p2-routed-arrow(
    ((dx + dw, dy + 8), (x0 - 18, dy + 8), (x0 - 18, y0 + 43), (x0, y0 + 43)),
    radius: 5,
    size: 4,
  )

  // 层级 1 表项 -> 层级 1 ARP
  _ch06-p2-routed-arrow(
    ((dx + dw, dy + 24), (x1 - 16, dy + 24), (x1 - 16, y1 + 43), (x1, y1 + 43)),
    radius: 5,
    size: 4,
  )

  // 层级 2 表项 -> 从右侧进入层级 2 ARP
  _ch06-p2-routed-arrow(
    ((dx + dw, dy + 40), (x2 + w + 18, dy + 40), (x2 + w + 18, y2 + 43), (x2 + w, y2 + 43)),
    radius: 5,
    size: 4,
  )

  // 层级 3 表项 -> 无效指针接地符
  _ch06-p2-null-ground(dx + dw, dy + 56, dx: 14, dy: 7)
})

// 图 6.6：标准过程链接（PDF p. 331 / 原书 p. 305）。
#let ch06-p2-fig-6-6 = diagram(306, 214, width: 68%, {
  let w = 92
  let xp = 24
  let xq = 190
  let pen = 0.65pt

  // 过程 p
  label(xp + w / 2, 14, text(size: 8.5pt)[#emph[过程] #emph[p]])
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
  label(xq + w / 2, 56, text(size: 8.5pt)[#emph[过程] #emph[q]])
  at(xq, 68, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[序言])))
  segment((xq, 90), (xq, 126), pen: pen)
  segment((xq + w, 90), (xq + w, 126), pen: pen)
  arrow((xq + w / 2, 95), (xq + w / 2, 121), pen: pen, size: 4)
  at(xq, 126, rect(width: w * 1pt, height: 22pt, fill: white, stroke: pen, align(center + horizon, text(size: 8.2pt)[尾声])))

  // 调用与返回箭头
  arrow((xp + w, 106), (xq, 68), pen: pen, size: 4.2)
  label(150, 77, rotate(-28.7deg, reflow: true, text(size: 8pt)[#emph[调用]]))

  arrow((xq, 148), (xp + w, 122), pen: pen, size: 4.2)
  label(156, 126, rotate(20.9deg, reflow: true, text(size: 8pt)[#emph[返回]]))
})

// 第 6 章第 3 部分（6.6–6.7 节、本章注记与习题，原书 pp. 309–326 / PDF pp. 335–352）矢量插图。

// 图 6.7：首次适应分配器中的块（p. 337 / 原书 p. 311）
#let ch06-p3-fig-6-7 = diagram(380, 94, width: 92%, {
  let to-pt(p) = p.map(x => x * 1pt)

  // (a) 已分配块
  let ax = 18
  let ay = 28
  let aw = 136
  let ah = 18
  at(ax, ay, rect(width: aw * 1pt, height: ah * 1pt, fill: white, stroke: 0.65pt))
  segment((ax + 32, ay), (ax + 32, ay + ah), pen: 0.55pt)
  label(ax + 16, ay + ah / 2, text(font: "DejaVu Sans Mono", size: 8.2pt)[size])
  label(ax + aw / 2, ay + ah + 32, text(size: 8.6pt)[(a) 已分配块])

  // (b) 空闲块
  let bx = 204
  let by = 28
  let bw = 156
  let bh = 18
  at(bx, by, rect(width: bw * 1pt, height: bh * 1pt, fill: white, stroke: 0.65pt))
  segment((bx + 32, by), (bx + 32, by + bh), pen: 0.55pt)
  segment((bx + 48, by), (bx + 48, by + bh), pen: 0.55pt)
  segment((bx + 140, by), (bx + 140, by + bh), pen: 0.55pt)

  label(bx + 16, by + bh / 2, text(font: "DejaVu Sans Mono", size: 8.2pt)[size])
  label(bx + 40, by + bh / 2, circle(radius: 1.8pt, fill: black))
  label(bx + 148, by + bh / 2, circle(radius: 1.8pt, fill: black))

  // next 指针箭头
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((bx + 40, by + bh / 2))),
    curve.line(to-pt((bx + 40, by + bh + 6))),
    curve.quad(to-pt((bx + 40, by + bh + 11)), to-pt((bx + 45, by + bh + 11))),
    curve.line(to-pt((bx + 60, by + bh + 11))),
  ))
  head((bx + 60, by + bh + 11), (1, 0), pen: 0.6pt, size: 3.8)
  label(bx + 76, by + bh + 11, text(font: "DejaVu Sans Mono", size: 8.2pt)[next])

  // 块尾回指箭头
  at(0, 0, curve(
    stroke: 0.6pt,
    curve.move(to-pt((bx + 148, by + bh / 2))),
    curve.line(to-pt((bx + 148, by - 12))),
    curve.quad(to-pt((bx + 148, by - 16)), to-pt((bx + 144, by - 16))),
    curve.line(to-pt((bx + 36, by - 16))),
    curve.quad(to-pt((bx + 32, by - 16)), to-pt((bx + 32, by - 12))),
    curve.line(to-pt((bx + 32, by))),
  ))
  head((bx + 32, by), (0, 1), pen: 0.6pt, size: 3.8)

  label(bx + bw / 2, by + bh + 32, text(size: 8.6pt)[(b) 空闲块])
})

// 图 6.9 (b) 与 (c)：习题 9 的活动记录结构与初始活动记录（p. 350 / 原书 p. 324）
#let ch06-p3-fig-6-9-bc = diagram(156, 224, width: 100%, {
  let x0 = 50
  let w = 92
  let cell-h = 18

  // (b) 活动记录结构
  let y0 = 10
  let cells-b = (
    [局部变量],
    [访问链],
    [返回地址],
    [参数 1],
    [$dots.h$],
    [参数 #text(style: "italic")[n]],
  )
  mem-stack(x0, y0, w, cells-b, cell-h: cell-h, pen: 0.65pt)
  arrow((16, y0 + 2 * cell-h), (x0, y0 + 2 * cell-h), pen: 0.65pt, size: 4)
  label(31, y0 + 2 * cell-h + 8, text(size: 8pt, style: "italic")[ARP])
  label(84, y0 + 6 * cell-h + 15, text(size: 8.4pt)[(b) 活动记录结构])

  // (c) 初始活动记录
  let y1 = 160
  let cells-c = (
    [访问链（#text(font: "DejaVu Sans Mono", size: 7.8pt)[nil]）],
    [返回地址],
  )
  mem-stack(x0, y1, w, cells-c, cell-h: cell-h, pen: 0.65pt)
  arrow((16, y1 + cell-h), (x0, y1 + cell-h), pen: 0.65pt, size: 4)
  label(31, y1 + cell-h + 8, text(size: 8pt, style: "italic")[ARP])
  label(84, y1 + 2 * cell-h + 15, text(size: 8.4pt)[(c) 初始活动记录])
})
