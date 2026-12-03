#import "drawing.typ": *

// 第 4 章（第 1 部分：4.1–4.4 节，原书 pp. 159–183 / PDF pp. 185–209）矢量插图。

#let _nt(s) = text(font: ("Liberation Sans", "DejaVu Sans"), style: "oblique", size: 8.2pt, s)
#let _tm(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)
#let _sm(s) = text(font: "DejaVu Sans Mono", size: 7.2pt, s)
#let _tok(cat, lex) = text(size: 7.4pt)[$chevron.l$#_sm(cat + "," + lex)$chevron.r$]
#let _zh(s) = text(font: "Noto Sans CJK SC", size: 8.2pt, s)

// 4.2 节边注图（PDF p.188）：a[i,j] 的源级树与 ILOC 代码。
#let ch04-p1-mfig-array-ref = diagram(162, 206, width: 50%, {
  // 上半部分：源级树
  label(81, 12, _tm("subscript"))
  label(41, 42, _tm("a"))
  label(81, 42, _tm("i"))
  label(121, 42, _tm("j"))
  arrow((73, 19), (45, 35), pen: 0.6pt, size: 3.5)
  arrow((81, 19), (81, 35), pen: 0.6pt, size: 3.5)
  arrow((89, 19), (117, 35), pen: 0.6pt, size: 3.5)
  label(81, 60, _zh("源级树"))

  // 下半部分：ILOC 代码
  let rows = (
    ("subI", [r#sub[#emph[i]], 1], [r#sub[1]]),
    ("multI", [r#sub[1], 10], [r#sub[2]]),
    ("subI", [r#sub[#emph[j]], 1], [r#sub[3]]),
    ("add", [r#sub[2], r#sub[3]], [r#sub[4]]),
    ("multI", [r#sub[4], 4], [r#sub[5]]),
    ("loadI", [\@a], [r#sub[6]]),
    ("add", [r#sub[5], r#sub[6]], [r#sub[7]]),
    ("load", [r#sub[7]], [r#sub[#emph[aij]]]),
  )
  for (idx, (op, args, dst)) in rows.enumerate() {
    let y = 84 + idx * 13.5
    at(12, y - 5, text(font: "DejaVu Sans Mono", size: 7.6pt, op))
    at(48, y - 5, text(font: "DejaVu Sans Mono", size: 7.6pt, args))
    at(96, y - 5, text(size: 7.8pt)[$#math.arrow.r.double$])
    at(112, y - 5, text(font: "DejaVu Sans Mono", size: 7.6pt, dst))
  }
  label(81, 196, _zh("ILOC 代码"))
})

// 图 4.1(a)：a ← b - 2 × c 的抽象语法树（PDF p.189）。
#let ch04-p1-fig-4-1-a = diagram(132, 102, width: 66%, {
  label(44, 12, _tm("←"))
  label(22, 36, _tm("a"))
  label(66, 36, _tm("-"))
  label(44, 60, _tm("b"))
  label(88, 60, _tm("×"))
  label(66, 86, _tm("2"))
  label(110, 86, _tm("c"))

  arrow((39, 17), (26, 30), pen: 0.6pt, size: 3.5)
  arrow((49, 17), (62, 30), pen: 0.6pt, size: 3.5)
  arrow((61, 41), (48, 54), pen: 0.6pt, size: 3.5)
  arrow((71, 41), (84, 54), pen: 0.6pt, size: 3.5)
  arrow((83, 66), (70, 79), pen: 0.6pt, size: 3.5)
  arrow((93, 66), (106, 79), pen: 0.6pt, size: 3.5)
})

// 图 4.1(c)：a ← b - 2 × c 的底层 AST（PDF p.189）。
#let ch04-p1-fig-4-1-c = diagram(212, 182, width: 92%, {
  let leaf(x, y, tag, val) = {
    label(x, y, _sm(tag))
    label(x, y + 10, _sm(val))
  }
  let dia(x, y) = label(x, y, text(font: "DejaVu Sans", size: 8.5pt)[◆])

  label(74, 10, _tm("←"))
  label(38, 34, _tm("+"))
  label(110, 34, _tm("-"))
  arrow((68, 14), (43, 29), pen: 0.6pt, size: 3.5)
  arrow((80, 14), (105, 29), pen: 0.6pt, size: 3.5)

  leaf(18, 59, "VAL", "ARP")
  leaf(56, 59, "NUM", "4")
  arrow((34, 39), (21, 52), pen: 0.6pt, size: 3.5)
  arrow((42, 39), (53, 52), pen: 0.6pt, size: 3.5)

  dia(88, 61)
  label(148, 61, _tm("×"))
  arrow((105, 39), (91, 54), pen: 0.6pt, size: 3.5)
  arrow((115, 39), (143, 56), pen: 0.6pt, size: 3.5)

  dia(88, 95)
  arrow((88, 68), (88, 88), pen: 0.6pt, size: 3.5)

  label(88, 129, _tm("-"))
  arrow((88, 102), (88, 122), pen: 0.6pt, size: 3.5)

  leaf(64, 156, "VAL", "ARP")
  leaf(110, 156, "NUM", "16")
  arrow((84, 134), (67, 149), pen: 0.6pt, size: 3.5)
  arrow((92, 134), (107, 149), pen: 0.6pt, size: 3.5)

  leaf(128, 93, "NUM", "2")
  dia(172, 95)
  arrow((144, 66), (131, 86), pen: 0.6pt, size: 3.5)
  arrow((153, 66), (168, 88), pen: 0.6pt, size: 3.5)

  label(172, 129, _tm("+"))
  arrow((172, 102), (172, 122), pen: 0.6pt, size: 3.5)

  leaf(148, 156, "LAB", "@G")
  leaf(194, 156, "NUM", "12")
  arrow((168, 134), (151, 149), pen: 0.6pt, size: 3.5)
  arrow((176, 134), (191, 149), pen: 0.6pt, size: 3.5)
})

// 图 4.2(b)：a × 2 + a × 2 × b 的语法分析树（PDF p.192）。
#let ch04-p1-fig-4-2-b = diagram(254, 166, width: 100%, {
  // 第 0–1 层
  label(106, 10, _nt("Goal"))
  label(106, 30, _nt("Expr"))
  arrow((106, 16), (106, 24), pen: 0.6pt, size: 3.2)

  // 第 2 层
  label(46, 52, _nt("Expr"))
  label(106, 52, _tm("+"))
  label(172, 52, _nt("Term"))
  arrow((98, 34), (52, 46), pen: 0.6pt, size: 3.2)
  arrow((106, 36), (106, 45), pen: 0.6pt, size: 3.2)
  arrow((114, 34), (166, 46), pen: 0.6pt, size: 3.2)

  // 第 3 层
  label(46, 76, _nt("Term"))
  arrow((46, 58), (46, 69), pen: 0.6pt, size: 3.2)

  label(142, 76, _nt("Term"))
  label(186, 76, _tm("×"))
  label(226, 76, _nt("Factor"))
  arrow((166, 58), (146, 69), pen: 0.6pt, size: 3.2)
  arrow((175, 58), (184, 69), pen: 0.6pt, size: 3.2)
  arrow((180, 56), (218, 69), pen: 0.6pt, size: 3.2)

  // 第 4 层（左子表达式 + 右子表达式 + ⟨name,b⟩）
  label(22, 102, _nt("Term"))
  label(46, 102, _tm("×"))
  label(70, 102, _nt("Factor"))
  arrow((41, 82), (25, 95), pen: 0.6pt, size: 3.2)
  arrow((46, 82), (46, 95), pen: 0.6pt, size: 3.2)
  arrow((51, 82), (67, 95), pen: 0.6pt, size: 3.2)

  label(114, 102, _nt("Term"))
  label(142, 102, _tm("×"))
  label(170, 102, _nt("Factor"))
  arrow((137, 82), (118, 95), pen: 0.6pt, size: 3.2)
  arrow((142, 82), (142, 95), pen: 0.6pt, size: 3.2)
  arrow((147, 82), (166, 95), pen: 0.6pt, size: 3.2)

  label(226, 102, _tok("name", "b"))
  arrow((226, 82), (226, 95), pen: 0.6pt, size: 3.2)

  // 第 5 层
  label(22, 128, _nt("Factor"))
  label(70, 128, _tok("num", "2"))
  arrow((22, 108), (22, 121), pen: 0.6pt, size: 3.2)
  arrow((70, 108), (70, 121), pen: 0.6pt, size: 3.2)

  label(114, 128, _nt("Factor"))
  label(170, 128, _tok("num", "2"))
  arrow((114, 108), (114, 121), pen: 0.6pt, size: 3.2)
  arrow((170, 108), (170, 121), pen: 0.6pt, size: 3.2)

  // 第 6 层
  label(22, 154, _tok("name", "a"))
  label(114, 154, _tok("name", "a"))
  arrow((22, 134), (22, 147), pen: 0.6pt, size: 3.2)
  arrow((114, 134), (114, 147), pen: 0.6pt, size: 3.2)
})

// 4.3.1 节边注图（PDF p.193）：a × 2 + a × 2 × b 的 AST。
#let ch04-p1-mfig-ast = diagram(136, 104, width: 42%, {
  label(68, 12, _tm("+"))
  label(36, 38, _tm("×"))
  label(96, 38, _tm("×"))
  arrow((63, 17), (40, 32), pen: 0.6pt, size: 3.4)
  arrow((73, 17), (92, 32), pen: 0.6pt, size: 3.4)

  label(20, 64, _tm("a"))
  label(52, 64, _tm("2"))
  arrow((32, 43), (23, 58), pen: 0.6pt, size: 3.4)
  arrow((40, 43), (49, 58), pen: 0.6pt, size: 3.4)

  label(78, 64, _tm("×"))
  label(114, 64, _tm("b"))
  arrow((92, 43), (81, 58), pen: 0.6pt, size: 3.4)
  arrow((100, 43), (111, 58), pen: 0.6pt, size: 3.4)

  label(62, 90, _tm("a"))
  label(94, 90, _tm("2"))
  arrow((74, 69), (65, 84), pen: 0.6pt, size: 3.4)
  arrow((82, 69), (91, 84), pen: 0.6pt, size: 3.4)
})

// 4.3.1 节专题旁白插图（PDF p.194）：复数常量的两种 AST 设计。
#let ch04-p1-dig-pair = diagram(106, 56, width: 48%, {
  label(53, 12, _tm("pair"))
  label(28, 42, text(font: "DejaVu Sans Mono", size: 8pt)[c#sub[1]])
  label(78, 42, text(font: "DejaVu Sans Mono", size: 8pt)[c#sub[2]])
  arrow((48, 18), (32, 34), pen: 0.6pt, size: 3.4)
  arrow((58, 18), (74, 34), pen: 0.6pt, size: 3.4)
})

#let ch04-p1-dig-constant = diagram(130, 56, width: 58%, {
  label(36, 12, _tm("constant"))
  label(86, 42, text(font: "DejaVu Sans Mono", size: 8pt)["(c#sub[1],c#sub[2])"])
  poly-arrow(((62, 12), (86, 12), (86, 33)), pen: 0.6pt)
})

// 4.3.1 节边注图（PDF p.194）：a × 2 + a × 2 × b 的 DAG。
#let ch04-p1-mfig-dag = diagram(136, 106, width: 42%, {
  label(56, 12, _tm("+"))
  label(84, 38, _tm("×"))
  arrow((60, 17), (80, 32), pen: 0.6pt, size: 3.4)

  label(56, 66, _tm("×"))
  label(110, 66, _tm("b"))
  // + 左侧弯向共享的 ×
  curved-arrow((51, 16), (51, 60), bend: 20, pen: 0.6pt)
  arrow((80, 43), (61, 60), pen: 0.6pt, size: 3.4)
  arrow((88, 43), (106, 60), pen: 0.6pt, size: 3.4)

  label(34, 94, _tm("a"))
  label(78, 94, _tm("2"))
  arrow((52, 71), (38, 88), pen: 0.6pt, size: 3.4)
  arrow((60, 71), (74, 88), pen: 0.6pt, size: 3.4)
})

// 4.3.2 节行内图（PDF p.196）：while 循环的 CFG 与 AST。
#let ch04-p1-while-cfg = diagram(138, 96, width: 90%, {
  label(58, 12, text(font: "DejaVu Sans Mono", size: 8pt)[while i < 100])
  label(74, 48, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[1]])
  label(62, 82, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[2]])

  arrow((60, 20), (71, 39), pen: 0.6pt, size: 3.4)
  // 回边：stmt_1 右侧绕回 while 头部右侧
  curved-arrow((91, 47), (95, 13), bend: 22, pen: 0.6pt)
  // 退出边：while 头部左侧绕下到 stmt_2 左侧
  curved-arrow((31, 20), (47, 81), bend: 22, pen: 0.6pt)
})

#let ch04-p1-while-ast = diagram(128, 96, width: 86%, {
  label(64, 12, _tm("while"))
  label(28, 46, _tm("<"))
  label(64, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[1]])
  label(100, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[2]])
  arrow((58, 18), (32, 39), pen: 0.6pt, size: 3.4)
  arrow((64, 19), (64, 38), pen: 0.6pt, size: 3.4)
  arrow((70, 18), (95, 38), pen: 0.6pt, size: 3.4)

  label(14, 80, _tm("i"))
  label(42, 80, _tm("100"))
  arrow((25, 52), (16, 73), pen: 0.6pt, size: 3.4)
  arrow((31, 52), (40, 73), pen: 0.6pt, size: 3.4)
})

// 4.3.2 节行内图（PDF p.197）：if-then-else 结构的 CFG 与 AST。
#let ch04-p1-if-cfg = diagram(120, 94, width: 84%, {
  label(60, 12, text(font: "DejaVu Sans Mono", size: 8pt)[if (x = y)])
  label(26, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[1]])
  label(94, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[2]])
  label(60, 80, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[3]])

  arrow((52, 20), (31, 38), pen: 0.6pt, size: 3.4)
  arrow((68, 20), (89, 38), pen: 0.6pt, size: 3.4)
  arrow((31, 54), (52, 72), pen: 0.6pt, size: 3.4)
  arrow((89, 54), (68, 72), pen: 0.6pt, size: 3.4)
})

#let ch04-p1-if-ast = diagram(140, 94, width: 90%, {
  label(74, 12, _tm("if"))
  label(26, 46, _tm("="))
  label(60, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[1]])
  label(92, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[2]])
  label(124, 46, text(font: "DejaVu Sans Mono", size: 8pt)[#emph[stmt]#sub[3]])
  arrow((68, 17), (31, 39), pen: 0.6pt, size: 3.4)
  arrow((72, 19), (62, 38), pen: 0.6pt, size: 3.4)
  arrow((76, 19), (90, 38), pen: 0.6pt, size: 3.4)
  arrow((80, 17), (118, 38), pen: 0.6pt, size: 3.4)

  label(12, 80, _tm("x"))
  label(40, 80, _tm("y"))
  arrow((23, 52), (14, 73), pen: 0.6pt, size: 3.4)
  arrow((29, 52), (38, 73), pen: 0.6pt, size: 3.4)
})

// 图 4.3(b)：ILOC 基本块的数据依赖图（PDF p.198）。
#let ch04-p1-fig-4-3-b = diagram(186, 192, width: 88%, {
  let num(x, y, n) = label(x, y, text(size: 8.2pt)[#n])

  label(98, 12, text(font: "DejaVu Sans Mono", size: 8.2pt)[r#sub[#emph[arp]]])
  num(18, 48, "1")
  num(66, 48, "2")
  num(42, 74, "6")
  num(98, 74, "3")
  num(70, 100, "7")
  num(126, 100, "4")
  num(98, 126, "8")
  num(146, 126, "5")
  num(122, 152, "9")
  num(122, 180, "10")

  // r_arp 到各使用点的虚线依赖边
  arrow((98, 12), (18, 48), gap: 10, dashed: true, pen: 0.55pt, size: 3.5)
  arrow((98, 12), (98, 74), gap: 10, dashed: true, pen: 0.55pt, size: 3.5)
  arrow((98, 12), (126, 100), gap: 10, dashed: true, pen: 0.55pt, size: 3.5)
  arrow((98, 12), (146, 126), gap: 10, dashed: true, pen: 0.55pt, size: 3.5)
  poly-arrow(((106, 18), (174, 144), (130, 174)), dashed: true, pen: 0.55pt)

  // 操作间的实线数据依赖边
  arrow((18, 48), (42, 74), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((66, 48), (42, 74), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((42, 74), (70, 100), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((98, 74), (70, 100), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((70, 100), (98, 126), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((126, 100), (98, 126), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((98, 126), (122, 152), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((146, 126), (122, 152), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((122, 152), (122, 180), gap: 9, pen: 0.6pt, size: 3.5)
})

// 图 4.4(b)：含循环与条件分支代码段的依赖图（PDF p.199）。
#let ch04-p1-fig-4-4-b = diagram(168, 152, width: 82%, {
  let num(x, y, n) = label(x, y, text(size: 8.2pt)[#n])
  // 节点 5 和 6 右下角的自环（从底部出发向右下方绕回到右侧）
  let dep-loop(cx, cy) = {
    let p1 = (cx + 1.5, cy + 6.5)
    let c1 = (cx + 1.5, cy + 20)
    let c2 = (cx + 22, cy + 16)
    let p2 = (cx + 6.5, cy - 0.5)
    at(0, 0, curve(
      stroke: 0.6pt,
      curve.move(p1.map(v => v * 1pt)),
      curve.cubic(c1.map(v => v * 1pt), c2.map(v => v * 1pt), p2.map(v => v * 1pt)),
    ))
    head(p2, direction(c2, p2), pen: 0.6pt, size: 3.5)
  }

  num(44, 16, "2")
  label(124, 16, _tm("y"))
  num(44, 54, "3")
  num(84, 54, "4")
  num(124, 54, "1")
  num(44, 98, "6")
  num(84, 98, "5")
  num(84, 136, "7")

  // 从 2 出发的边
  arrow((44, 16), (44, 54), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((44, 16), (84, 54), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((47, 16), (81, 98), gap: 9, pen: 0.6pt, size: 3.5)
  curved-arrow((38, 22), (38, 92), bend: 20, pen: 0.6pt)

  // 从 y 出发的虚线边
  arrow((124, 16), (84, 54), gap: 9, dashed: true, pen: 0.55pt, size: 3.5)
  arrow((121, 16), (87, 98), gap: 9, dashed: true, pen: 0.55pt, size: 3.5)

  // 从 1 出发的边
  arrow((124, 54), (84, 98), gap: 9, pen: 0.6pt, size: 3.5)

  // 从 6 出发的回边与前向边
  arrow((44, 98), (44, 54), gap: 9, pen: 0.6pt, size: 3.5)
  arrow((44, 98), (84, 54), gap: 9, pen: 0.6pt, size: 3.5)
  curved-arrow((50, 93), (78, 93), bend: -14, pen: 0.6pt)

  // 自环与 5 -> 7
  dep-loop(44, 98)
  dep-loop(84, 98)
  arrow((84, 98), (84, 136), gap: 9, pen: 0.6pt, size: 3.5)
})

// 图 4.5：a - 2 × b 三地址码的三种表示方式（PDF p.205）。
#let _q-row(x, y, h, cols, vals) = {
  let cx = x
  for (i, w) in cols.enumerate() {
    at(cx, y, rect(
      width: w * 1pt,
      height: h * 1pt,
      fill: white,
      stroke: 0.6pt,
      align(center + horizon, text(font: "DejaVu Sans Mono", size: 7.6pt, vals.at(i))),
    ))
    cx += w
  }
}

#let _quad-rows = (
  ([t#sub[1]], "←", "2", ""),
  ([t#sub[2]], "←", "b", ""),
  ([t#sub[3]], "×", [t#sub[1]], [t#sub[2]]),
  ([t#sub[4]], "←", "a", ""),
  ([t#sub[5]], "-", [t#sub[4]], [t#sub[3]]),
)

#let ch04-p1-fig-4-5-a = diagram(106, 98, width: 86%, {
  let cols = (22, 20, 22, 22)
  for (i, row) in _quad-rows.enumerate() {
    _q-row(10, 6 + i * 17, 17, cols, row)
  }
})

#let ch04-p1-fig-4-5-b = diagram(134, 102, width: 96%, {
  let cols = (21, 19, 21, 21)
  for (i, row) in _quad-rows.enumerate() {
    let py = 6 + i * 18
    let qy = 7 + i * 18
    at(6, py, rect(width: 17pt, height: 18pt, fill: white, stroke: 0.6pt))
    label(14.5, py + 9, circle(radius: 1.9pt, fill: black))
    _q-row(42, qy, 15, cols, row)
    arrow((14.5, py + 9), (42, qy + 7.5), pen: 0.55pt, size: 3.4)
  }
})

#let ch04-p1-fig-4-5-c = diagram(136, 110, width: 96%, {
  let cols = (17, 21, 19, 21, 21)
  // 表头指针
  label(11, 14.5, circle(radius: 1.9pt, fill: black))
  arrow((11, 14.5), (28, 14.5), pen: 0.55pt, size: 3.4)

  for (i, row) in _quad-rows.enumerate() {
    let qy = 7 + i * 19
    let mid-y = qy + 7.5
    _q-row(28, qy, 15, cols, ("", ..row))
    label(36.5, mid-y, circle(radius: 1.9pt, fill: black))
    if i < 4 {
      let next-y = 7 + (i + 1) * 19 + 7.5
      curved-arrow((36.5, mid-y), (28, next-y), bend: 6.5, pen: 0.55pt)
    } else {
      // 链表末尾空指针指示
      curved-arrow((36.5, mid-y), (22, mid-y + 12), bend: 4.5, pen: 0.55pt + luma(45%))
    }
  }
})

// 第 4 章第 2 部分（4.5–4.8 节与习题）矢量插图（PDF pp. 209–233 / 原书 pp. 183–207）

// 4.5 节边注图（PDF p. 210 / 原书 p. 184）：符号表的抽象视图
#let ch04-p2-mfig-p210 = diagram(184, 152, width: 72%, {
  let cells = (
    [#emph[z] 的属性],
    [],
    [],
    [#emph[x] 的属性],
    [],
    [],
    [#emph[y] 的属性],
    [],
  )
  let x0 = 92
  let y0 = 6
  let cell-h = 17
  mem-stack(x0, y0, 86, cells, cell-h: cell-h, pen: 0.6pt)

  for i in range(8) {
    label(x0 - 10, y0 + i * cell-h + cell-h / 2, text(size: 8.2pt)[#i])
  }

  label(34, 48, text(size: 8.5pt)[$italic("hash")(mono("z"))$])
  arrow((54, 41), (77, 15), pen: 0.65pt, size: 4.2)
})

// 4.5.1 节行内图（PDF p. 212 / 原书 p. 186）：“表束”（sheaf of tables）检索环境
#let ch04-p2-sheaf-tables = diagram(404, 100, width: 92%, {
  let mini-table(x, y, rows: 6, w: 22, row-h: 9.5) = {
    for i in range(rows) {
      at(x, y + i * row-h, rect(width: w * 1pt, height: row-h * 1pt, fill: white, stroke: 0.6pt))
    }
  }

  // 第一组：m 的词法表
  let gx1 = 36
  label(gx1 - 14, 12 + 4.75, text(size: 8.4pt)[$m$:])
  mini-table(gx1, 12)
  mini-table(gx1 + 42, 6)
  mini-table(gx1 + 84, 0)
  at(gx1 + 11 - 1.2, 12 + 4.75 - 1.2, circle(radius: 1.2pt, fill: black))
  arrow((gx1 + 11, 12 + 4.75), (gx1 + 41.5, 6.5), pen: 0.6pt, size: 3.8)
  at(gx1 + 53 - 1.2, 6 + 4.75 - 1.2, circle(radius: 1.2pt, fill: black))
  arrow((gx1 + 53, 6 + 4.75), (gx1 + 83.5, 0.5), pen: 0.6pt, size: 3.8)
  label(gx1 + 53, 86, text(size: 8.5pt)[$m$ 的词法表])

  // 第二组：c 的继承表
  let gx2 = 192
  label(gx2 - 14, 12 + 4.75, text(size: 8.4pt)[$c$:])
  mini-table(gx2, 12)
  mini-table(gx2 + 42, 6)
  mini-table(gx2 + 84, 0)
  at(gx2 + 11 - 1.2, 12 + 4.75 - 1.2, circle(radius: 1.2pt, fill: black))
  arrow((gx2 + 11, 12 + 4.75), (gx2 + 41.5, 6.5), pen: 0.6pt, size: 3.8)
  at(gx2 + 53 - 1.2, 6 + 4.75 - 1.2, circle(radius: 1.2pt, fill: black))
  arrow((gx2 + 53, 6 + 4.75), (gx2 + 83.5, 0.5), pen: 0.6pt, size: 3.8)
  label(gx2 + 53, 86, text(size: 8.5pt)[$c$ 的继承表])

  // 第三组：全局表
  let gx3 = 356
  label(gx3 - 20, 12 + 4.75, text(size: 8.4pt)[#emph[global]:])
  mini-table(gx3, 12)
  label(gx3 + 11, 86, text(size: 8.5pt)[全局表])
})

// 4.6.1 节边注图（PDF p. 217 / 原书 p. 191）：a - 2 × b 的抽象语法树
#let ch04-p2-mfig-p217 = diagram(124, 82, width: 48%, {
  let tm(s) = text(font: "DejaVu Sans Mono", size: 8.5pt, s)
  label(50, 12, tm("-"))
  label(28, 40, tm("a"))
  label(72, 40, tm("×"))
  label(50, 68, tm("2"))
  label(94, 68, tm("b"))

  arrow((46, 17), (31, 33), pen: 0.6pt, size: 3.6)
  arrow((54, 17), (69, 33), pen: 0.6pt, size: 3.6)
  arrow((68, 45), (53, 61), pen: 0.6pt, size: 3.6)
  arrow((76, 45), (91, 61), pen: 0.6pt, size: 3.6)
})

// 4.6.1 节边注图（PDF p. 219 / 原书 p. 193）：数组引用 a[i,j] 的源码级树
#let ch04-p2-mfig-p219-tree = diagram(144, 58, width: 58%, {
  let tm(s) = text(font: "DejaVu Sans Mono", size: 8.4pt, s)
  label(72, 12, tm("subscript"))
  label(32, 44, tm("a"))
  label(72, 44, tm("i"))
  label(112, 44, tm("j"))

  arrow((59, 18), (36, 37), pen: 0.6pt, size: 3.6)
  arrow((72, 19), (72, 37), pen: 0.6pt, size: 3.6)
  arrow((85, 18), (108, 37), pen: 0.6pt, size: 3.6)
})

// 4.6.2 节边注图（PDF p. 222 / 原书 p. 196）：case 语句末尾的 φ 函数
#let ch04-p2-mfig-p222 = diagram(196, 94, width: 78%, {
  label(98, 12, text(size: 8.4pt)[基于 $y_0$ 的 `switch`])

  label(26, 46, text(size: 8.5pt)[$x_1 std.sym.arrow.l$])
  label(74, 46, text(size: 8.5pt)[$x_2 std.sym.arrow.l$])
  label(122, 46, text(size: 8.5pt)[$x_3 std.sym.arrow.l$])
  label(170, 46, text(size: 8.5pt)[$x_4 std.sym.arrow.l$])

  label(98, 82, text(size: 8.5pt)[$x_5 std.sym.arrow.l phi(x_1, x_2, x_3, x_4)$])

  arrow((84, 21), (30, 38), pen: 0.6pt, size: 3.5)
  arrow((94, 21), (76, 38), pen: 0.6pt, size: 3.5)
  arrow((102, 21), (120, 38), pen: 0.6pt, size: 3.5)
  arrow((112, 21), (166, 38), pen: 0.6pt, size: 3.5)

  arrow((30, 54), (88, 72), pen: 0.6pt, size: 3.5)
  arrow((76, 54), (94, 72), pen: 0.6pt, size: 3.5)
  arrow((120, 54), (102, 72), pen: 0.6pt, size: 3.5)
  arrow((166, 54), (108, 72), pen: 0.6pt, size: 3.5)
})

// 图 4.10（PDF p. 231 / 原书 p. 205）：习题 5 的程序与“此处”箭头
#let ch04-p2-fig-4-10 = diagram(320, 212, width: 76%, {
  let code-lines = (
    (0, "procedure main"),
    (1, "integer a, b, c;"),
    (1, "procedure f1(w,x);"),
    (2, "integer a,x,y;"),
    (2, "call f2(w,x);"),
    (2, "end;"),
    (1, "procedure f2(y,z)"),
    (2, "integer a,y,z;"),
    (2, "procedure f3(m,n)"),
    (3, "integer b, m, n;"),
    (3, "c = a * b * m * n;"),
    (3, "end;"),
    (2, "call f3(c,z);"),
    (2, "end;"),
    (1, "..."),
    (1, "call f1(a,b);"),
    (1, "end;"),
  )

  let x0 = 66
  let y0 = 6
  let row-h = 12
  let indent-w = 18

  for (i, (ind, line)) in code-lines.enumerate() {
    let yy = y0 + i * row-h
    at(x0 + ind * indent-w, yy, text(font: "DejaVu Sans Mono", size: 8.4pt, line))
    if i == 10 {
      let cy = yy + 4.5
      let ax1 = 36
      let ax2 = x0 + ind * indent-w - 6
      arrow((ax1, cy), (ax2, cy), pen: 0.7pt, size: 4.5)
      label((ax1 + ax2) / 2 - 4, cy - 8, text(size: 8.2pt)[此处])
    }
  }
})
