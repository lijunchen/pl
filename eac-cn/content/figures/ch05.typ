#import "drawing.typ": *

// 第 5 章（第 1 部分：5.1–5.3 节，原书 pp. 209–226 / PDF pp. 235–252）矢量插图。

// 节点排版辅助函数（带 ch05-p1- 前缀以避免合并冲突）。
#let _ch05-p1-nt(s) = text(font: ("Liberation Sans", "DejaVu Sans"), style: "oblique", size: 8.4pt, s)
#let _ch05-p1-tm(s) = text(font: "DejaVu Sans Mono", size: 8.2pt, s)

// 5.2 节边注图 1：a[i,j] 的近源 AST（PDF p.238）。
#let ch05-p1-mfig-near-ast = diagram(128, 56, width: 36%, {
  label(64, 12, _ch05-p1-tm("subscript"))
  label(24, 44, _ch05-p1-tm("a"))
  label(64, 44, _ch05-p1-tm("i"))
  label(104, 44, _ch05-p1-tm("j"))
  arrow((54, 19), (28, 37), pen: 0.6pt, size: 3.5)
  arrow((64, 20), (64, 37), pen: 0.6pt, size: 3.5)
  arrow((74, 19), (100, 37), pen: 0.6pt, size: 3.5)
})

// 5.2 节边注图 2：a[i,j] 的低层树（PDF p.238）。
#let ch05-p1-mfig-low-tree = diagram(176, 170, width: 49%, {
  // 第 0 层
  label(132, 12, _ch05-p1-tm("load"))
  // 第 1 层
  label(132, 36, _ch05-p1-tm("+"))
  arrow((132, 19), (132, 29), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(106, 60, _ch05-p1-tm("×"))
  label(158, 60, _ch05-p1-tm("@a"))
  arrow((126, 41), (111, 54), pen: 0.6pt, size: 3.5)
  arrow((138, 41), (153, 54), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(80, 84, _ch05-p1-tm("+"))
  label(132, 84, _ch05-p1-tm("4"))
  arrow((100, 65), (85, 78), pen: 0.6pt, size: 3.5)
  arrow((112, 65), (127, 78), pen: 0.6pt, size: 3.5)

  // 第 4 层
  label(56, 108, _ch05-p1-tm("×"))
  label(118, 108, _ch05-p1-tm("-"))
  arrow((74, 89), (61, 102), pen: 0.6pt, size: 3.5)
  arrow((86, 89), (112, 102), pen: 0.6pt, size: 3.5)

  // 第 5 层
  label(36, 132, _ch05-p1-tm("-"))
  label(78, 132, _ch05-p1-tm("10"))
  label(104, 132, _ch05-p1-tm[r#sub[j]])
  label(134, 132, _ch05-p1-tm("1"))
  arrow((51, 113), (40, 126), pen: 0.6pt, size: 3.5)
  arrow((61, 113), (73, 126), pen: 0.6pt, size: 3.5)
  arrow((114, 113), (106, 125), pen: 0.6pt, size: 3.5)
  arrow((122, 113), (131, 125), pen: 0.6pt, size: 3.5)

  // 第 6 层
  label(18, 156, _ch05-p1-tm[r#sub[i]])
  label(54, 156, _ch05-p1-tm("1"))
  arrow((32, 137), (21, 149), pen: 0.6pt, size: 3.5)
  arrow((40, 137), (51, 149), pen: 0.6pt, size: 3.5)
})

// 图 5.3(a)：左递归文法下 "175" 的语法树（PDF p.242）。
#let ch05-p1-fig-5-3-a = diagram(136, 130, width: 75%, {
  // 第 0 层
  label(80, 12, _ch05-p1-nt("Number"))
  // 第 1 层
  label(80, 40, _ch05-p1-nt("DList"))
  arrow((80, 19), (80, 33), pen: 0.6pt, size: 3.5)
  // 第 2 层
  label(52, 68, _ch05-p1-nt("DList"))
  label(108, 68, _ch05-p1-tm("digit"))
  label(108, 80, _ch05-p1-tm("'5'"))
  arrow((74, 46), (56, 61), pen: 0.6pt, size: 3.5)
  arrow((86, 46), (104, 61), pen: 0.6pt, size: 3.5)
  // 第 3 层
  label(28, 104, _ch05-p1-tm("digit"))
  label(28, 116, _ch05-p1-tm("'1'"))
  label(76, 104, _ch05-p1-tm("digit"))
  label(76, 116, _ch05-p1-tm("'7'"))
  arrow((47, 74), (32, 96), pen: 0.6pt, size: 3.5)
  arrow((57, 74), (72, 96), pen: 0.6pt, size: 3.5)
})

// 5.3.2 节边注图：a - 2 × b 的 AST（PDF p.244）。
#let ch05-p1-mfig-ast-expr = diagram(108, 80, width: 31%, {
  label(44, 12, _ch05-p1-tm("-"))
  label(22, 40, _ch05-p1-tm("a"))
  label(66, 40, _ch05-p1-tm("×"))
  label(46, 68, _ch05-p1-tm("2"))
  label(86, 68, _ch05-p1-tm("b"))
  arrow((39, 17), (25, 34), pen: 0.6pt, size: 3.5)
  arrow((49, 17), (63, 34), pen: 0.6pt, size: 3.5)
  arrow((62, 45), (49, 62), pen: 0.6pt, size: 3.5)
  arrow((70, 45), (83, 62), pen: 0.6pt, size: 3.5)
})

// 5.3.3 节边注图：嵌套 if 语句的 AST（PDF p.250）。
#let ch05-p1-mfig-ast-if = diagram(132, 84, width: 37%, {
  label(66, 12, _ch05-p1-tm("if"))
  label(24, 42, _ch05-p1-tm[e#sub[1]])
  label(66, 42, _ch05-p1-tm("if"))
  label(108, 42, _ch05-p1-tm("null"))
  label(34, 72, _ch05-p1-tm[e#sub[2]])
  label(66, 72, _ch05-p1-tm[s#sub[1]])
  label(98, 72, _ch05-p1-tm[s#sub[2]])
  arrow((59, 17), (28, 35), pen: 0.6pt, size: 3.5)
  arrow((66, 19), (66, 35), pen: 0.6pt, size: 3.5)
  arrow((73, 17), (103, 35), pen: 0.6pt, size: 3.5)
  arrow((61, 47), (38, 65), pen: 0.6pt, size: 3.5)
  arrow((66, 49), (66, 65), pen: 0.6pt, size: 3.5)
  arrow((71, 47), (94, 65), pen: 0.6pt, size: 3.5)
})

// 第 5 章（第 2 部分：5.4–5.5 节，原书 pp. 227–251 / PDF pp. 253–277）矢量插图。

// 内部辅助：带标签的两列符号表（作用域表）。
#let _scope-table(x, y, w1, w2, rows, cell-h: 15, pen: 0.6pt) = {
  for (i, row) in rows.enumerate() {
    let yy = y + i * cell-h
    at(x, yy, rect(
      width: w1 * 1pt,
      height: cell-h * 1pt,
      fill: white,
      stroke: pen,
      align(center + horizon, text(size: 8pt, row.at(0))),
    ))
    at(x + w1, yy, rect(
      width: w2 * 1pt,
      height: cell-h * 1pt,
      fill: white,
      stroke: pen,
      align(center + horizon, text(size: 8pt, row.at(1))),
    ))
  }
}

// 内部辅助：带标签的三列类作用域表。
#let _class-table(x, y, w1, w2, w3, rows, cell-h: 14, pen: 0.6pt) = {
  let cols = ((0, w1), (w1, w2), (w1 + w2, w3))
  for (i, row) in rows.enumerate() {
    let yy = y + i * cell-h
    for (col, (dx, w)) in cols.enumerate() {
      at(x + dx, yy, rect(
        width: w * 1pt,
        height: cell-h * 1pt,
        fill: white,
        stroke: pen,
        align(center + horizon, text(size: 7.8pt, row.at(col))),
      ))
    }
  }
}

// 内部辅助：图 5.9 节点绘制（Main 为椭圆，其余为圆）。
#let _p59-nodes() = {
  label(78, 16, ellipse(width: 38pt, height: 20pt, fill: white, stroke: 0.65pt))
  label(78, 16, text(size: 8pt)[`Main`])
  state(42, 50, text(size: 8pt)[`Fee`], r: 13)
  state(114, 50, text(size: 8pt)[`Fie`], r: 13)
  state(114, 88, text(size: 8pt)[`Foe`], r: 13)
  state(114, 126, text(size: 8pt)[`Fum`], r: 13)
}

// 图 5.9(c)：嵌套关系（PDF p.255）
#let ch05-p2-fig-5-9-c = diagram(156, 144, width: 72%, {
  _p59-nodes()
  // Main -> Fee，Main -> Fie
  arrow((64.2, 22.9), (50.6, 40.3), pen: 0.65pt, size: 3.5)
  arrow((91.8, 22.9), (105.4, 40.3), pen: 0.65pt, size: 3.5)
  // Fie -> Foe -> Fum
  arrow((114, 63), (114, 75), pen: 0.65pt, size: 3.5)
  arrow((114, 101), (114, 113), pen: 0.65pt, size: 3.5)
})

// 图 5.9(d)：调用关系（PDF p.255）
#let ch05-p2-fig-5-9-d = diagram(156, 144, width: 72%, {
  _p59-nodes()
  // Main -> Fie
  arrow((91.8, 22.9), (105.4, 40.3), pen: 0.65pt, size: 3.5)
  // Fie -> Foe -> Fum
  arrow((114, 63), (114, 75), pen: 0.65pt, size: 3.5)
  arrow((114, 101), (114, 113), pen: 0.65pt, size: 3.5)
  // Foe -> Fee
  arrow((114, 88), (42, 50), gap: 13, pen: 0.65pt, size: 3.5)
  // Fum -> Fee
  arrow((114, 126), (42, 50), gap: 13, pen: 0.65pt, size: 3.5)
})

// 图 5.10(a)：嵌套作用域（PDF p.256）
#let ch05-p2-fig-5-10-a = diagram(158, 148, width: 88%, {
  let dashed = (thickness: 0.6pt, dash: "dashed")
  at(6, 6, rect(width: 146pt, height: 136pt, fill: white, stroke: dashed))
  at(14, 13, text(size: 8.2pt)[作用域 `J`：])
  at(26, 27, text(size: 7.8pt)[`int a, b, c;`])

  at(16, 43, rect(width: 126pt, height: 42pt, fill: white, stroke: dashed))
  at(24, 50, text(size: 8.2pt)[作用域 `K`：])
  at(36, 65, text(size: 7.8pt)[`char c, d;`])

  at(16, 93, rect(width: 126pt, height: 42pt, fill: white, stroke: dashed))
  at(24, 100, text(size: 8.2pt)[作用域 `L`：])
  at(36, 115, text(size: 7.8pt)[`float b, d;`])
})

// 图 5.10(b)：对应的作用域表（PDF p.256）
#let ch05-p2-fig-5-10-b = diagram(214, 148, width: 96%, {
  let gray-pen = 0.75pt + luma(45%)
  let to-pt(p) = p.map(x => x * 1pt)

  // Scope K
  at(10, 6, text(size: 8pt)[作用域：`K`])
  at(10, 18, text(size: 8pt)[父作用域：`J`])
  _scope-table(10, 32, 22, 42, (([`c`], [`char`]), ([`d`], [`char`])), cell-h: 15)

  // Scope L
  at(10, 76, text(size: 8pt)[作用域：`L`])
  at(10, 88, text(size: 8pt)[父作用域：`J`])
  _scope-table(10, 102, 22, 42, (([`b`], [`float`]), ([`d`], [`float`])), cell-h: 15)

  // Scope J
  at(126, 44, text(size: 8pt)[作用域：`J`])
  at(126, 56, text(size: 8pt)[父作用域：#emph[无]])
  _scope-table(126, 70, 22, 42, (([`a`], [`int`]), ([`b`], [`int`]), ([`c`], [`int`])), cell-h: 15)

  // 灰色搜索路径指针箭头：K -> J，L -> J
  at(0, 0, curve(
    stroke: gray-pen,
    curve.move(to-pt((64, 22))),
    curve.cubic(to-pt((96, 22)), to-pt((96, 70)), to-pt((124, 70))),
  ))
  head((124, 70), (1, 0), pen: gray-pen, size: 4)

  at(0, 0, curve(
    stroke: gray-pen,
    curve.move(to-pt((64, 92))),
    curve.cubic(to-pt((96, 92)), to-pt((96, 75)), to-pt((124, 75))),
  ))
  head((124, 75), (1, 0), pen: gray-pen, size: 4)
})

// 图 5.11(a)：类定义（PDF p.262）
#let ch05-p2-fig-5-11-a = diagram(214, 178, width: 95%, {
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

// 图 5.11(b)：对应的作用域表（PDF p.262）
#let ch05-p2-fig-5-11-b = diagram(218, 186, width: 96%, {
  let gray-pen = 0.75pt + luma(45%)
  let to-pt(p) = p.map(x => x * 1pt)

  // Point 类表
  at(48, 6, text(size: 8pt)[类：`Point`])
  at(48, 18, text(size: 8pt)[超类：#emph[无]])
  _class-table(48, 32, 36, 44, 48, (
    ([`x`], [`int`], [`public`]),
    ([`y`], [`int`], [`public`]),
    ([`z`], [`int`], [`private`]),
    ([`draw`], [`void()`], [`public`]),
    ([`move`], [`void()`], [`public`]),
  ), cell-h: 14)

  // ColorPoint 类表
  at(82, 110, text(size: 8pt)[类：`ColorPoint`])
  at(82, 122, text(size: 8pt)[超类：`Point`])
  _class-table(82, 136, 36, 44, 48, (
    ([`c`], [`Color`], [`private`]),
    ([`draw`], [`void()`], [`public`]),
    ([`setc`], [`void()`], [`public`]),
  ), cell-h: 14)

  // 灰色超类指针箭头：ColorPoint -> Point
  at(0, 0, curve(
    stroke: gray-pen,
    curve.move(to-pt((76, 127))),
    curve.cubic(to-pt((18, 127)), to-pt((18, 34)), to-pt((46, 34))),
  ))
  head((46, 34), (1, 0), pen: gray-pen, size: 4)
})

// 第 5 章第 3 部分（5.6–5.8 节与习题，PDF pp. 277–300）原生矢量插图。

// 辅助宏：带斜杠的小写 b 空格符号（p. 283 / 原书 p. 257）。
#let ch05-p3-blank-inline = context {
  let glyph = box(width: 7.5pt, height: 10pt, baseline: 2pt, {
    place(center + horizon, text(font: "DejaVu Sans Mono", size: 8.2pt)[b])
    place(top + left, line(start: (0.8pt, 8.2pt), end: (6.6pt, 1.8pt), stroke: 0.6pt))
  })
  if target() == "html" {
    html.frame(glyph)
  } else {
    glyph
  }
}

// 辅助宏：在 diagram() 画布内居中绘制带斜杠的 b 空格符号。
#let _ch05-p3-blank-at(cx, cy) = {
  label(cx, cy, text(font: "DejaVu Sans Mono", size: 8pt)[b])
  segment((cx - 3.2, cy + 3.4), (cx + 3.2, cy - 3.4), pen: 0.55pt)
}

// 辅助宏：示意图中的眼睛图标（图 5.15）。
#let _ch05-p3-eye(cx, cy, dir: "down") = {
  let to-pt(p) = p.map(x => x * 1pt)
  if dir == "down" {
    segment((cx, cy - 5), (cx - 9, cy + 4.5), pen: 0.65pt)
    segment((cx, cy - 5), (cx + 9, cy + 4.5), pen: 0.65pt)
    at(0, 0, curve(stroke: 0.65pt,
      curve.move(to-pt((cx - 6, cy + 1.5))),
      curve.quad(to-pt((cx, cy + 5.2)), to-pt((cx + 6, cy + 1.5))),
    ))
    at(0, 0, curve(stroke: 0.6pt,
      curve.move(to-pt((cx - 3.2, cy + 2.6))),
      curve.quad(to-pt((cx, cy - 0.5)), to-pt((cx + 3.2, cy + 2.6))),
    ))
  } else if dir == "up" {
    segment((cx, cy + 5), (cx - 9, cy - 4.5), pen: 0.65pt)
    segment((cx, cy + 5), (cx + 9, cy - 4.5), pen: 0.65pt)
    at(0, 0, curve(stroke: 0.65pt,
      curve.move(to-pt((cx - 6, cy - 1.5))),
      curve.quad(to-pt((cx, cy - 5.2)), to-pt((cx + 6, cy - 1.5))),
    ))
    at(0, 0, curve(stroke: 0.6pt,
      curve.move(to-pt((cx - 3.2, cy - 2.6))),
      curve.quad(to-pt((cx, cy + 0.5)), to-pt((cx + 3.2, cy - 2.6))),
    ))
  } else {
    // dir == "left"：开口朝左，角尖朝右
    segment((cx + 5, cy), (cx - 4.5, cy - 9), pen: 0.65pt)
    segment((cx + 5, cy), (cx - 4.5, cy + 9), pen: 0.65pt)
    at(0, 0, curve(stroke: 0.65pt,
      curve.move(to-pt((cx - 1.5, cy - 6))),
      curve.quad(to-pt((cx - 5.2, cy)), to-pt((cx - 1.5, cy + 6))),
    ))
    at(0, 0, curve(stroke: 0.6pt,
      curve.move(to-pt((cx - 2.6, cy - 3.2))),
      curve.quad(to-pt((cx + 0.5, cy)), to-pt((cx - 2.6, cy + 3.2))),
    ))
  }
}

// 图 5.14：虚拟地址空间布局（p. 280 / 原书 p. 254）
#let ch05-p3-fig-5-14 = diagram(340, 82, width: 82%, {
  let y0 = 22
  let h = 48
  label(24, 12, text(size: 8.5pt, style: "italic")[低地址])
  label(316, 12, text(size: 8.5pt)[$2^n$])

  at(18, y0, rect(width: 304pt, height: h * 1pt, fill: white, stroke: 0.7pt))
  for x in (54, 90, 122, 290) {
    segment((x, y0), (x, y0 + h), pen: 0.65pt)
  }

  let cy = y0 + h / 2
  label(36, cy, text(size: 8.5pt)[代码])
  label(72, cy, text(size: 8.5pt)[静态])
  label(106, cy, text(size: 8.5pt)[堆])
  label(206, cy, text(size: 8.5pt, style: "italic")[空闲内存])
  label(306, cy, text(size: 8.5pt)[栈])

  arrow((126, cy), (160, cy), pen: 0.6pt, size: 3.8)
  arrow((286, cy), (252, cy), pen: 0.6pt, size: 3.8)
})

// 图 5.15：地址空间的不同视图（p. 281 / 原书 p. 255）
#let ch05-p3-fig-5-15 = diagram(436, 188, width: 96%, {
  // 顶部：编译器视图
  _ch05-p3-eye(96, 12, dir: "down")
  label(136, 12, text(size: 8.2pt)[编译器视图])

  // 四个虚拟地址空间
  let draw-vspace(vx) = {
    let vy = 40
    let vh = 44
    label(vx + 3, 30, text(size: 7.5pt)[$0$])
    label(vx + 69, 30, text(size: 7.5pt)[$2^n$])
    at(vx, vy, rect(width: 72pt, height: vh * 1pt, fill: white, stroke: 0.65pt))
    for dx in (12, 24, 36, 60) {
      segment((vx + dx, vy), (vx + dx, vy + vh), pen: 0.55pt)
    }
    let cy = vy + vh / 2
    label(vx + 6, cy, rotate(-90deg, reflow: true, text(size: 6.4pt)[代码]))
    label(vx + 18, cy, rotate(-90deg, reflow: true, text(size: 6.4pt)[静态]))
    label(vx + 30, cy, rotate(-90deg, reflow: true, text(size: 6.4pt)[堆]))
    label(vx + 66, cy, rotate(-90deg, reflow: true, text(size: 6.4pt)[栈]))
    arrow((vx + 37.5, cy), (vx + 46, cy), pen: 0.5pt, size: 2.8)
    arrow((vx + 58.5, cy), (vx + 50, cy), pen: 0.5pt, size: 2.8)
  }

  draw-vspace(12)
  draw-vspace(100)
  draw-vspace(188)
  label(274, 62, text(size: 9pt)[$dots.h$])
  draw-vspace(286)

  label(396, 62, align(center, text(size: 8.2pt)[虚拟\ 地址\ 空间]))

  // 右中：操作系统视图
  _ch05-p3-eye(366, 108, dir: "left")
  label(404, 108, align(center, text(size: 8.2pt)[操作系统\ 视图]))

  // 物理地址空间条
  let py = 132
  let ph = 18
  at(58, py, rect(width: 288pt, height: ph * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 21) {
    let x = 58 + i * 8
    segment((x, py), (x, py + ph), pen: 0.55pt)
  }
  label(230, py + ph / 2, text(size: 8.5pt)[$dots.h$])
  for i in range(0, 13) {
    let x = 242 + i * 8
    segment((x, py), (x, py + ph), pen: 0.55pt)
  }

  label(62, 159, text(size: 7.8pt)[$0$])
  label(336, 159, text(size: 7.8pt, style: "italic")[高地址])

  // 底部：硬件视图
  _ch05-p3-eye(176, 176, dir: "up")
  label(212, 176, text(size: 8.2pt)[硬件视图])

  // 映射箭头
  arrow((18, 84), (70, 132), pen: 0.55pt, size: 3.4)
  arrow((78, 84), (214, 132), pen: 0.55pt, size: 3.4)

  arrow((106, 84), (182, 132), pen: 0.55pt, size: 3.4)
  arrow((130, 84), (62, 132), pen: 0.55pt, size: 3.4)
  arrow((166, 84), (254, 132), pen: 0.55pt, size: 3.4)

  arrow((194, 84), (150, 132), pen: 0.55pt, size: 3.4)
  arrow((218, 84), (294, 132), pen: 0.55pt, size: 3.4)

  arrow((292, 84), (206, 132), pen: 0.55pt, size: 3.4)
  arrow((352, 84), (334, 132), pen: 0.55pt, size: 3.4)
})

// p. 282 边注图：向量布局（Vector Layout）
#let ch05-p3-mfig-vector = diagram(148, 66, width: 52%, {
  label(38, 10, text(font: "DejaVu Sans Mono", size: 8pt)[V[3:9]])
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
  label(x0 + 10, y0 + ch + 21, text(font: "DejaVu Sans Mono", size: 7.6pt, "@V"))
})

// 图 5.16：二维数组布局（p. 282 / 原书 p. 256）
#let ch05-p3-fig-5-16 = diagram(440, 180, width: 98%, {
  let cw = 19
  let ch = 14
  let cell-txt(s) = text(size: 7.4pt, s)

  // (a) 3 x 4 数组
  let ax = 44
  let ay = 10
  at(ax, ay, rect(width: (4 * cw) * 1pt, height: (3 * ch) * 1pt, fill: white, stroke: 0.65pt))
  for c in range(1, 4) {
    segment((ax + c * cw, ay), (ax + c * cw, ay + 3 * ch), pen: 0.55pt)
  }
  for r in range(1, 3) {
    segment((ax, ay + r * ch), (ax + 4 * cw, ay + r * ch), pen: 0.55pt)
  }
  for r in range(3) {
    for c in range(4) {
      label(ax + (c + 0.5) * cw, ay + (r + 0.5) * ch, cell-txt[#(r + 1),#(c + 1)])
    }
  }
  label(ax + 2 * cw, ay + 3 * ch + 13, text(size: 8.2pt)[(a) $3 times 4$ 数组])

  // (b) 按行主序
  let bx = 192
  let by = 24
  at(bx, by, rect(width: (12 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 12) {
    segment((bx + i * cw, by), (bx + i * cw, by + ch), pen: 0.55pt)
  }
  let row-major = (
    "1,1", "1,2", "1,3", "1,4",
    "2,1", "2,2", "2,3", "2,4",
    "3,1", "3,2", "3,3", "3,4",
  )
  for (i, v) in row-major.enumerate() {
    label(bx + (i + 0.5) * cw, by + ch / 2, cell-txt(v))
  }
  label(bx + 6 * cw, by + ch + 14, text(size: 8.2pt)[(b) 按行主序])

  // (c) 间接向量
  let px = 24
  let py = 102
  let pw = 16
  at(px, py, rect(width: pw * 1pt, height: (3 * ch) * 1pt, fill: white, stroke: 0.65pt))
  for r in range(1, 3) {
    segment((px, py + r * ch), (px + pw, py + r * ch), pen: 0.55pt)
  }
  let row-ys = (92, 116, 140)
  let rx = 64
  for (r, ry) in row-ys.enumerate() {
    let dot-y = py + (r + 0.5) * ch
    label(px + pw / 2, dot-y, circle(radius: 1.8pt, fill: black))
    arrow((px + pw / 2, dot-y), (rx, ry + ch / 2), pen: 0.6pt, size: 3.4)
    at(rx, ry, rect(width: (4 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
    for c in range(1, 4) {
      segment((rx + c * cw, ry), (rx + c * cw, ry + ch), pen: 0.55pt)
    }
    for c in range(4) {
      label(rx + (c + 0.5) * cw, ry + ch / 2, cell-txt[#(r + 1),#(c + 1)])
    }
  }
  label(82, 168, text(size: 8.2pt)[(c) 间接向量])

  // (d) 按列主序
  let dx = 192
  let dy = 116
  at(dx, dy, rect(width: (12 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 12) {
    segment((dx + i * cw, dy), (dx + i * cw, dy + ch), pen: 0.55pt)
  }
  let col-major = (
    "1,1", "2,1", "3,1",
    "1,2", "2,2", "3,2",
    "1,3", "2,3", "3,3",
    "1,4", "2,4", "3,4",
  )
  for (i, v) in col-major.enumerate() {
    label(dx + (i + 0.5) * cw, dy + ch / 2, cell-txt(v))
  }
  label(dx + 6 * cw, dy + ch + 14, text(size: 8.2pt)[(d) 按列主序])
})

// p. 283 行内图：字符串的两种表示（空字符结尾 vs 显式长度字段）
#let ch05-p3-inline-strings = diagram(384, 68, width: 92%, {
  let cw = 17
  let ch = 16
  let y0 = 10

  // 左面板：空字符结尾的字符串（10 格，末尾空一格）
  let lx = 14
  at(lx, y0, rect(width: (10 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 10) {
    segment((lx + i * cw, y0), (lx + i * cw, y0 + ch), pen: 0.55pt)
  }
  let left-chars = ("a", "BLANK", "s", "t", "r", "i", "n", "g", "\\0", "")
  for (i, chv) in left-chars.enumerate() {
    let cx = lx + (i + 0.5) * cw
    let cy = y0 + ch / 2
    if chv == "BLANK" {
      _ch05-p3-blank-at(cx, cy)
    } else if chv != "" {
      label(cx, cy, text(font: "DejaVu Sans Mono", size: 7.8pt, chv))
    }
  }
  arrow((lx, y0 + ch + 18), (lx, y0 + ch), pen: 0.6pt, size: 3.5)
  label(lx + 10, y0 + ch + 16, text(font: "DejaVu Sans Mono", size: 7.8pt, "@b"))
  label(lx + 5 * cw, 58, text(size: 8.2pt)[空字符结尾的字符串])

  // 右面板：带显式长度字段的字符串（9 格）
  let rx = 216
  at(rx, y0, rect(width: (9 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 9) {
    segment((rx + i * cw, y0), (rx + i * cw, y0 + ch), pen: 0.55pt)
  }
  let right-chars = ("8", "a", "BLANK", "s", "t", "r", "i", "n", "g")
  for (i, chv) in right-chars.enumerate() {
    let cx = rx + (i + 0.5) * cw
    let cy = y0 + ch / 2
    if chv == "BLANK" {
      _ch05-p3-blank-at(cx, cy)
    } else {
      label(cx, cy, text(font: "DejaVu Sans Mono", size: 7.8pt, chv))
    }
  }
  arrow((rx + cw, y0 + ch + 18), (rx + cw, y0 + ch), pen: 0.6pt, size: 3.5)
  label(rx + cw + 10, y0 + ch + 16, text(font: "DejaVu Sans Mono", size: 7.8pt, "@b"))
  label(rx + 4.5 * cw, 58, text(size: 8.2pt)[带显式长度字段的字符串])
})

// 辅助函数：右侧对齐字段标签（用于对象记录图）。
#let _ch05-p3-field-label(right-x, cy, body) = {
  at(right-x - 56, cy - 8, box(width: 56pt, height: 16pt, align(right + horizon, body)))
}

// p. 284 边注图：ColorPoint 类实例的对象记录
#let ch05-p3-mfig-colorpoint-or = diagram(162, 134, width: 54%, {
  let sx = 38
  let sy = 26
  let sw = 28
  let sh = 16.5

  at(sx, sy, rect(width: sw * 1pt, height: (6 * sh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 6) {
    segment((sx, sy + i * sh), (sx + sw, sy + i * sh), pen: 0.55pt)
  }
  let fields = (
    text(size: 7.6pt, style: "italic")[class],
    text(size: 7.6pt, style: "italic")[code],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[x:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[y:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[z:],
    text(font: "DejaVu Sans Mono", size: 7.6pt)[c:],
  )
  for (i, f) in fields.enumerate() {
    _ch05-p3-field-label(sx - 4, sy + (i + 0.5) * sh, f)
  }

  // 方法向量表
  let mx = 96
  let my = 60
  let mw = 48
  let mh = 15.5
  at(mx, my, rect(width: mw * 1pt, height: (3 * mh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 3) {
    segment((mx, my + i * mh), (mx + mw, my + i * mh), pen: 0.55pt)
  }
  for (i, m) in ("draw()", "move()", "setc()").enumerate() {
    label(mx + mw / 2, my + (i + 0.5) * mh, text(font: "DejaVu Sans Mono", size: 7.4pt, m))
  }

  // 指针点与折线箭头
  let dot0 = (sx + sw / 2, sy + 0.5 * sh)
  let dot1 = (sx + sw / 2, sy + 1.5 * sh)
  label(dot0.at(0), dot0.at(1), circle(radius: 1.8pt, fill: black))
  label(dot1.at(0), dot1.at(1), circle(radius: 1.8pt, fill: black))

  poly-arrow((dot0, (sx + sw + 18, dot0.at(1)), (sx + sw + 18, 22)), pen: 0.6pt)
  label(104, 11, align(center, text(size: 7.3pt, style: "italic")[指向类 `ColorPoint`]))

  poly-arrow((dot1, (mx + mw / 2, dot1.at(1)), (mx + mw / 2, my)), pen: 0.6pt)
})

// 图 5.17：类 ColorPoint 的多个实例（p. 284 / 原书 p. 258）
#let ch05-p3-fig-5-17 = diagram(432, 174, width: 96%, {
  let sh = 16.5
  let sw = 28

  // 辅助：绘制对象实例栈
  let draw-inst(sx, sy, cap) = {
    at(sx, sy, rect(width: sw * 1pt, height: (6 * sh) * 1pt, fill: white, stroke: 0.65pt))
    for i in range(1, 6) {
      segment((sx, sy + i * sh), (sx + sw, sy + i * sh), pen: 0.55pt)
    }
    let fields = (
      text(size: 7.6pt, style: "italic")[class],
      text(size: 7.6pt, style: "italic")[code],
      text(font: "DejaVu Sans Mono", size: 7.6pt)[x:],
      text(font: "DejaVu Sans Mono", size: 7.6pt)[y:],
      text(font: "DejaVu Sans Mono", size: 7.6pt)[z:],
      text(font: "DejaVu Sans Mono", size: 7.6pt)[c:],
    )
    for (i, f) in fields.enumerate() {
      _ch05-p3-field-label(sx - 4, sy + (i + 0.5) * sh, f)
    }
    label(sx + sw / 2, sy + 0.5 * sh, circle(radius: 1.8pt, fill: black))
    label(sx + sw / 2, sy + 1.5 * sh, circle(radius: 1.8pt, fill: black))
    label(sx + sw / 2, 162, text(font: "DejaVu Sans Mono", size: 8pt, cap))
  }

  let x1 = 38
  let x2 = 122
  let iy = 42
  draw-inst(x1, iy, "CPOne")
  draw-inst(x2, iy, "CPTwo")

  // 类 ColorPoint 对象记录
  let cx = 236
  let cy = 62
  at(cx, cy, rect(width: sw * 1pt, height: (5 * sh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 5) {
    segment((cx, cy + i * sh), (cx + sw, cy + i * sh), pen: 0.55pt)
  }
  let cfields = (
    text(size: 7.6pt, style: "italic")[class],
    text(size: 7.6pt, style: "italic")[code],
    text(size: 7.6pt, style: "italic")[methods],
    text(size: 7.6pt, style: "italic")[superclass],
    text(size: 7.6pt, style: "italic")[others],
  )
  for (i, f) in cfields.enumerate() {
    _ch05-p3-field-label(cx - 4, cy + (i + 0.5) * sh, f)
  }
  for r in range(4) {
    label(cx + sw / 2, cy + (r + 0.5) * sh, circle(radius: 1.8pt, fill: black))
  }
  label(cx + sw / 2, 162, text(size: 8pt)[类 `ColorPoint`])

  // 共享方法向量
  let mx = 304
  let my = 95
  let mw = 48
  let mh = 16
  at(mx, my, rect(width: mw * 1pt, height: (3 * mh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 3) {
    segment((mx, my + i * mh), (mx + mw, my + i * mh), pen: 0.55pt)
  }
  for (i, m) in ("draw()", "move()", "setc()").enumerate() {
    label(mx + mw / 2, my + (i + 0.5) * mh, text(font: "DejaVu Sans Mono", size: 7.5pt, m))
  }

  // 指针连线
  let p1c = (x1 + sw / 2, iy + 0.5 * sh)
  let p1m = (x1 + sw / 2, iy + 1.5 * sh)
  let p2c = (x2 + sw / 2, iy + 0.5 * sh)
  let p2m = (x2 + sw / 2, iy + 1.5 * sh)

  poly-arrow((p1c, (x1 + sw + 14, p1c.at(1)), (x1 + sw + 14, 14), (cx + sw / 2 - 4, 14), (cx + sw / 2 - 4, cy)), pen: 0.58pt)
  poly-arrow((p2c, (x2 + sw + 14, p2c.at(1)), (x2 + sw + 14, 28), (cx + sw / 2 + 4, 28), (cx + sw / 2 + 4, cy)), pen: 0.58pt)

  poly-arrow((p1m, (x1 + sw + 22, p1m.at(1)), (x1 + sw + 22, 21), (mx + mw / 2 - 5, 21), (mx + mw / 2 - 5, my)), pen: 0.58pt)
  poly-arrow((p2m, (x2 + sw + 22, p2m.at(1)), (x2 + sw + 22, 36), (mx + mw / 2 + 5, 36), (mx + mw / 2 + 5, my)), pen: 0.58pt)

  // Class ColorPoint 的指针
  let cc = (cx + sw / 2, cy + 0.5 * sh)
  let cm = (cx + sw / 2, cy + 1.5 * sh) // 保持点
  let cmt = (cx + sw / 2, cy + 2.5 * sh)
  let cs = (cx + sw / 2, cy + 3.5 * sh)
  let _ = cm

  poly-arrow((cc, (cx + sw + 20, cc.at(1)), (cx + sw + 20, 14), (360, 14)), pen: 0.58pt)
  label(394, 14, text(size: 7.6pt, style: "italic")[指向类 `Class`])

  arrow(cmt, (mx, my + 0.5 * mh), pen: 0.58pt, size: 3.6)

  poly-arrow((cs, (cx + sw + 28, cs.at(1)), (cx + sw + 28, 62), (360, 62)), pen: 0.58pt)
  label(394, 62, text(size: 7.6pt, style: "italic")[指向类 `Point`])
})

// p. 285 边注图：多重继承下类 α 的对象记录
#let ch05-p3-mfig-mi-or = diagram(186, 240, width: 58%, {
  let sx = 40
  let sy = 24
  let sw = 24
  let sh = 14.5

  at(sx, sy, rect(width: sw * 1pt, height: (14 * sh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 14) {
    segment((sx, sy + i * sh), (sx + sw, sy + i * sh), pen: 0.55pt)
  }
  let labels = (
    text(size: 7.4pt, style: "italic")[class],
    text(size: 7.4pt, style: "italic")[code],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[a:],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[b:],
    text(size: 7.4pt, style: "italic")[class],
    text(size: 7.4pt, style: "italic")[code],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[c:],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[d:],
    text(size: 7.4pt, style: "italic")[class],
    text(size: 7.4pt, style: "italic")[code],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[e:],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[f:],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[g:],
    text(font: "DejaVu Sans Mono", size: 7.4pt)[h:],
  )
  for (i, lb) in labels.enumerate() {
    _ch05-p3-field-label(sx - 4, sy + (i + 0.5) * sh, lb)
  }

  // α 的方法向量
  let mx = 104
  let my = 38
  let mw = 58
  let mh = 14.5
  at(mx, my, rect(width: mw * 1pt, height: (4 * mh) * 1pt, fill: white, stroke: 0.65pt))
  for i in range(1, 4) {
    segment((mx, my + i * mh), (mx + mw, my + i * mh), pen: 0.55pt)
  }
  for (i, m) in ([$beta$ 的方法], [$gamma$ 的方法], [$delta$ 的方法], [$alpha$ 的方法]).enumerate() {
    label(mx + mw / 2, my + (i + 0.5) * mh, text(size: 7.2pt, m))
  }

  // 指针点与箭头
  let dot-at(idx) = (sx + sw / 2, sy + (idx + 0.5) * sh)
  for idx in (0, 1, 4, 5, 8, 9) {
    let p = dot-at(idx)
    label(p.at(0), p.at(1), circle(radius: 1.7pt, fill: black))
  }

  // 指向类 Class 的三条指针汇入同一总线
  let bus-x = 84
  poly-arrow((dot-at(0), (bus-x, dot-at(0).at(1)), (bus-x, 12), (106, 12)), pen: 0.58pt)
  segment(dot-at(4), (bus-x, dot-at(4).at(1)), pen: 0.58pt)
  segment(dot-at(8), (bus-x, dot-at(8).at(1)), pen: 0.58pt)
  segment((bus-x, dot-at(8).at(1)), (bus-x, dot-at(0).at(1)), pen: 0.58pt)
  label(144, 12, text(size: 7.4pt, style: "italic")[指向类 `Class`])

  // code 指针
  arrow(dot-at(1), (mx, my + 0.5 * mh), pen: 0.58pt, size: 3.5)
  arrow(dot-at(5), (104, dot-at(5).at(1)), pen: 0.58pt, size: 3.5)
  label(138, dot-at(5).at(1) + 4, align(center, text(size: 7.2pt)[$gamma$ 的方法\ 向量]))
  arrow(dot-at(9), (104, dot-at(9).at(1)), pen: 0.58pt, size: 3.5)
  label(138, dot-at(9).at(1) + 4, align(center, text(size: 7.2pt)[$delta$ 的方法\ 向量]))
})

// 图 5.18 (b) 与 (c)：数据区对齐布局对比（p. 287 / 原书 p. 261）
#let ch05-p3-fig-5-18bc = diagram(246, 134, width: 100%, {
  let cw = 13.5
  let ch = 15
  let x0 = 15

  let draw-strip(y0, spans, x-cells, cap) = {
    at(x0, y0, rect(width: (16 * cw) * 1pt, height: ch * 1pt, fill: white, stroke: 0.65pt))
    for i in range(1, 16) {
      segment((x0 + i * cw, y0), (x0 + i * cw, y0 + ch), pen: 0.5pt)
    }
    // 顶部跨度标注线与标签
    for (s, e, txt) in spans {
      segment((x0 + s * cw, y0 - 14), (x0 + s * cw, y0), pen: 0.55pt)
      segment((x0 + e * cw, y0 - 14), (x0 + e * cw, y0), pen: 0.55pt)
      label(x0 + ((s + e) / 2) * cw, y0 - 8, txt)
    }
    for i in x-cells {
      label(x0 + (i + 0.5) * cw, y0 + ch / 2, text(size: 7.2pt)[x])
    }
    for i in range(16) {
      label(x0 + (i + 0.5) * cw, y0 + ch + 7, text(size: 6.8pt)[#i])
    }
    label(x0 + 8 * cw, y0 + ch + 21, text(size: 8.2pt, cap))
  }

  draw-strip(
    18,
    (
      (0, 1, text(font: "DejaVu Sans Mono", size: 7.5pt)[a]),
      (1, 4, text(size: 7pt, style: "italic")[填充]),
      (4, 8, text(font: "DejaVu Sans Mono", size: 7.5pt)[b]),
      (8, 9, text(font: "DejaVu Sans Mono", size: 7.5pt)[c]),
      (9, 12, text(size: 7pt, style: "italic")[填充]),
      (12, 16, text(font: "DejaVu Sans Mono", size: 7.5pt)[d]),
    ),
    (1, 2, 3, 9, 10, 11),
    [(b) 浪费空间的布局],
  )

  draw-strip(
    84,
    (
      (0, 4, text(font: "DejaVu Sans Mono", size: 7.5pt)[b]),
      (4, 8, text(font: "DejaVu Sans Mono", size: 7.5pt)[d]),
      (8, 9, text(font: "DejaVu Sans Mono", size: 7.5pt)[a]),
      (9, 10, text(font: "DejaVu Sans Mono", size: 7.5pt)[c]),
      (10, 16, text(size: 7pt, style: "italic")[可用]),
    ),
    (10, 11, 12, 13, 14, 15),
    [(c) 更优的布局],
  )
})

// p. 289 边注图：左递归 AST 与右递归 AST（a + b + c + d + e）
#let ch05-p3-mfig-ast-expr = diagram(148, 256, width: 48%, {
  let op(x, y) = label(x, y, text(font: "DejaVu Sans Mono", size: 8.2pt)[+])
  let id(x, y, s) = label(x, y, text(font: "DejaVu Sans Mono", size: 8pt, s))
  let edge(p, q) = arrow(p, q, gap: 6.5, pen: 0.58pt, size: 3.3)

  // 上方：左递归 AST
  op(106, 12)
  op(82, 34); id(130, 34, "e")
  edge((106, 12), (82, 34))
  edge((106, 12), (130, 34))

  op(58, 56); id(106, 56, "d")
  edge((82, 34), (58, 56))
  edge((82, 34), (106, 56))

  op(34, 78); id(82, 78, "c")
  edge((58, 56), (34, 78))
  edge((58, 56), (82, 78))

  id(16, 100, "a"); id(52, 100, "b")
  edge((34, 78), (16, 100))
  edge((34, 78), (52, 100))

  label(74, 118, text(size: 8pt)[左递归 AST])

  // 下方：右递归 AST
  op(38, 140)
  id(18, 162, "a"); op(60, 162)
  edge((38, 140), (18, 162))
  edge((38, 140), (60, 162))

  id(40, 184, "b"); op(84, 184)
  edge((60, 162), (40, 184))
  edge((60, 162), (84, 184))

  id(64, 206, "c"); op(108, 206)
  edge((84, 184), (64, 206))
  edge((84, 184), (108, 206))

  id(88, 228, "d"); id(128, 228, "e")
  edge((108, 206), (88, 228))
  edge((108, 206), (128, 228))

  label(74, 246, text(size: 8pt)[右递归 AST])
})

// p. 290 边注图：右递归列表 AST 与左递归列表 AST
#let ch05-p3-mfig-ast-list = diagram(132, 230, width: 46%, {
  let lst(x, y) = label(x, y, text(size: 8pt, style: "italic")[List])
  let id(x, y, s) = label(x, y, text(font: "DejaVu Sans Mono", size: 8pt, s))
  let edge(p, q) = arrow(p, q, gap: 7, pen: 0.58pt, size: 3.3)

  // 上方：右递归 AST
  lst(38, 12)
  id(18, 36, "a"); lst(60, 36)
  edge((38, 12), (18, 36))
  edge((38, 12), (60, 36))

  id(40, 60, "b"); lst(82, 60)
  edge((60, 36), (40, 60))
  edge((60, 36), (82, 60))

  id(62, 84, "c"); id(102, 84, "d")
  edge((82, 60), (62, 84))
  edge((82, 60), (102, 84))

  label(66, 104, text(size: 8pt)[右递归 AST])

  // 下方：左递归 AST
  lst(82, 128)
  lst(60, 152); id(102, 152, "d")
  edge((82, 128), (60, 152))
  edge((82, 128), (102, 152))

  lst(38, 176); id(80, 176, "c")
  edge((60, 152), (38, 176))
  edge((60, 152), (80, 176))

  id(18, 200, "a"); id(56, 200, "b")
  edge((38, 176), (18, 200))
  edge((38, 176), (56, 200))

  label(66, 220, text(size: 8pt)[左递归 AST])
})

// p. 291 边注图：列表框架构造的 AST
#let ch05-p3-mfig-ast-framework = diagram(136, 122, width: 48%, {
  let lst(x, y) = label(x, y, text(size: 8pt, style: "italic")[List])
  let id(x, y, s) = label(x, y, text(font: "DejaVu Sans Mono", size: 8pt, s))
  let edge(p, q) = arrow(p, q, gap: 7, pen: 0.58pt, size: 3.3)

  lst(34, 12)
  id(16, 36, "a"); lst(56, 36)
  edge((34, 12), (16, 36))
  edge((34, 12), (56, 36))

  id(38, 60, "b"); lst(78, 60)
  edge((56, 36), (38, 60))
  edge((56, 36), (78, 60))

  id(60, 84, "c"); lst(100, 84)
  edge((78, 60), (60, 84))
  edge((78, 60), (100, 84))

  id(82, 108, "d"); id(120, 108, "nil")
  edge((100, 84), (82, 108))
  edge((100, 84), (120, 108))
})
