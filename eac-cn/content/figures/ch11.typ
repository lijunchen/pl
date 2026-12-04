#import "drawing.typ": *

// 第 11 章（第 1 部分：11.1–11.3 节，原书 pp. 575–595 / PDF pp. 601–621）矢量插图。

#let _ch11p1_tm(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)
#let _ch11p1_sm(s) = text(font: "DejaVu Sans Mono", size: 7.2pt, s)
#let _ch11p1_zh(s) = text(font: "Noto Sans CJK SC", size: 8.2pt, s)
#let _ch11p1_reg(s) = text(font: "DejaVu Sans Mono", size: 7.8pt)[r#sub(s)]
#let _ch11p1_rarp = _ch11p1_reg([#emph[arp]])

// 图 11.1(b)：a ← b - 2 × c 的底层 AST（PDF p.611 / 原书 p.585）。
#let ch11-p1-fig-11-1-b = diagram(212, 182, width: 92%, {
  let leaf(x, y, tag, val) = {
    label(x, y, _ch11p1_sm(tag))
    label(x, y + 10, _ch11p1_sm(val))
  }
  let dia(x, y) = label(x, y, text(font: "DejaVu Sans", size: 8.5pt)[◆])

  label(74, 10, _ch11p1_tm("←"))
  label(38, 34, _ch11p1_tm("+"))
  label(110, 34, _ch11p1_tm("-"))
  arrow((68, 14), (43, 29), pen: 0.6pt, size: 3.5)
  arrow((80, 14), (105, 29), pen: 0.6pt, size: 3.5)

  leaf(18, 59, "VAL", "ARP")
  leaf(56, 59, "NUM", "4")
  arrow((34, 39), (21, 52), pen: 0.6pt, size: 3.5)
  arrow((42, 39), (53, 52), pen: 0.6pt, size: 3.5)

  dia(88, 61)
  label(148, 61, _ch11p1_tm("×"))
  arrow((105, 39), (91, 54), pen: 0.6pt, size: 3.5)
  arrow((115, 39), (143, 56), pen: 0.6pt, size: 3.5)

  dia(88, 95)
  arrow((88, 68), (88, 88), pen: 0.6pt, size: 3.5)

  label(88, 129, _ch11p1_tm("-"))
  arrow((88, 102), (88, 122), pen: 0.6pt, size: 3.5)

  leaf(64, 156, "VAL", "ARP")
  leaf(110, 156, "NUM", "16")
  arrow((84, 134), (67, 149), pen: 0.6pt, size: 3.5)
  arrow((92, 134), (107, 149), pen: 0.6pt, size: 3.5)

  leaf(128, 93, "NUM", "2")
  dia(172, 95)
  arrow((144, 66), (131, 86), pen: 0.6pt, size: 3.5)
  arrow((153, 66), (168, 88), pen: 0.6pt, size: 3.5)

  label(172, 129, _ch11p1_tm("+"))
  arrow((172, 102), (172, 122), pen: 0.6pt, size: 3.5)

  leaf(148, 156, "LAB", "@G")
  leaf(194, 156, "NUM", "12")
  arrow((168, 134), (151, 149), pen: 0.6pt, size: 3.5)
  arrow((176, 134), (191, 149), pen: 0.6pt, size: 3.5)
})

// 11.3.1 节行内流水线图：扩展器 -> 化简器 -> 匹配器（PDF p.615 / 原书 p.589）。
#let ch11-p1-peephole-pipeline = diagram(374, 54, width: 90%, {
  let stage-box(x, y, w, h, title, mapping) = {
    node-box(x, y, w, h, fill: luma(88%), radius: 0pt, pen: 0.65pt, {
      set align(center)
      text(font: "Noto Sans CJK SC", size: 8.5pt, title)
      linebreak()
      v(2pt)
      text(font: "DejaVu Sans Mono", size: 7.3pt, mapping)
    })
  }

  arrow((8, 27), (48, 27), pen: 0.65pt, size: 4)
  label(27, 17, text(font: "DejaVu Sans", size: 7.8pt)[IR])

  stage-box(48, 9, 68, 36, "扩展器", "IR→LLIR")

  arrow((116, 27), (154, 27), pen: 0.65pt, size: 4)
  label(135, 17, text(font: "DejaVu Sans", size: 7.8pt)[LLIR])

  stage-box(154, 9, 68, 36, "化简器", "LLIR→LLIR")

  arrow((222, 27), (260, 27), pen: 0.65pt, size: 4)
  label(241, 17, text(font: "DejaVu Sans", size: 7.8pt)[LLIR])

  stage-box(260, 9, 68, 36, "匹配器", "LLIR→ASM")

  arrow((328, 27), (366, 27), pen: 0.65pt, size: 4)
  label(347, 17, text(font: "DejaVu Sans", size: 7.8pt)[ASM])
})

// 图 11.2：将扩展、化简与匹配应用于示例（PDF p.616 / 原书 p.590）。
#let ch11-p1-fig-11-2 = diagram(410, 382, width: 98%, {
  let code-t(body) = text(font: "DejaVu Sans Mono", size: 7.8pt, body)
  let llir-block(x, y, step, rows) = {
    for (idx, (lhs, rhs)) in rows.enumerate() {
      let yy = y + idx * step
      at(x, yy, lhs)
      at(x + 36, yy, code-t("←"))
      at(x + 50, yy, rhs)
    }
  }

  // 左上：四元式表格
  at(14, 78, {
    set text(size: 8.0pt)
    table(
      columns: (26pt, 32pt, 32pt, 38pt),
      align: center,
      stroke: (x, y) => if y == 0 and x > 0 { (left: 0.5pt + luma(50%)) } else { none },
      inset: (x: 2pt, y: 3.5pt),
      fill: (_, y) => if y == 0 { luma(82%) } else { none },
      table.header([*Op*], [*Arg#sub[1]*], [*Arg#sub[2]*], [*Result*]),
      code-t("×"), code-t("2"), code-t("c"), code-t([t#sub[1]]),
      code-t("-"), code-t("b"), code-t([t#sub[1]]), code-t("a"),
    )
  })

  // 左上 -> 右上：Expand
  label(198, 96, text(font: "Noto Sans CJK SC", size: 8.5pt, weight: "bold")[扩展])
  arrow((183, 111), (213, 111), double: true, pen: 0.7pt, size: 5)

  // 右上：扩展后的 17 行 LLIR
  llir-block(248, 8, 11.6, (
    (_ch11p1_reg("1"), code-t("2")),
    (_ch11p1_reg("2"), code-t("@CP")),
    (_ch11p1_reg("3"), code-t("@G")),
    (_ch11p1_reg("4"), code-t([#_ch11p1_reg("2") + #_ch11p1_reg("3")])),
    (_ch11p1_reg("5"), code-t([M(#_ch11p1_reg("4"))])),
    (_ch11p1_reg("6"), code-t("12")),
    (_ch11p1_reg("7"), code-t([#_ch11p1_reg("5") + #_ch11p1_reg("6")])),
    (_ch11p1_reg("8"), code-t([M(#_ch11p1_reg("7"))])),
    (_ch11p1_reg("9"), code-t([#_ch11p1_reg("1") × #_ch11p1_reg("8")])),
    (_ch11p1_reg("10"), code-t("16")),
    (_ch11p1_reg("11"), code-t([#_ch11p1_rarp - #_ch11p1_reg("10")])),
    (_ch11p1_reg("12"), code-t([M(#_ch11p1_reg("11"))])),
    (_ch11p1_reg("13"), code-t([M(#_ch11p1_reg("12"))])),
    (_ch11p1_reg("14"), code-t([#_ch11p1_reg("13") - #_ch11p1_reg("9")])),
    (_ch11p1_reg("15"), code-t("4")),
    (_ch11p1_reg("16"), code-t([#_ch11p1_rarp + #_ch11p1_reg("15")])),
    (code-t([M(#_ch11p1_reg("16"))]), _ch11p1_reg("14")),
  ))

  // 右上 -> 右下：Simplify
  arrow((294, 214), (294, 238), double: true, pen: 0.7pt, size: 5)
  label(322, 226, text(font: "Noto Sans CJK SC", size: 8.5pt, weight: "bold")[化简])

  // 右下：化简后的 8 行 LLIR
  let simp-rows = (
    (_ch11p1_reg("1"), code-t("2")),
    (_ch11p1_reg("5"), code-t([M(\@CP + \@G)])),
    (_ch11p1_reg("8"), code-t([M(#_ch11p1_reg("5") + 12)])),
    (_ch11p1_reg("9"), code-t([#_ch11p1_reg("1") × #_ch11p1_reg("8")])),
    (_ch11p1_reg("12"), code-t([M(#_ch11p1_rarp - 16)])),
    (_ch11p1_reg("13"), code-t([M(#_ch11p1_reg("12"))])),
    (_ch11p1_reg("14"), code-t([#_ch11p1_reg("13") - #_ch11p1_reg("9")])),
  )
  llir-block(248, 250, 13.0, simp-rows)
  at(248, 250 + 7 * 13.0, code-t([M(#_ch11p1_rarp + 4) ← #_ch11p1_reg("14")]))

  // 右下 -> 左下：Match
  label(198, 294, text(font: "Noto Sans CJK SC", size: 8.5pt, weight: "bold")[匹配])
  arrow((213, 309), (183, 309), double: true, pen: 0.7pt, size: 5)

  // 左下：匹配后的 10 行 ILOC
  let iloc-rows = (
    ("loadI", code-t("2"), _ch11p1_reg("1")),
    ("loadI", code-t("@CP"), _ch11p1_reg("t1")),
    ("loadAI", code-t([#_ch11p1_reg("t1"), \@G]), _ch11p1_reg("5")),
    ("loadAI", code-t([#_ch11p1_reg("5"), 12]), _ch11p1_reg("8")),
    ("mult", code-t([#_ch11p1_reg("1"), #_ch11p1_reg("8")]), _ch11p1_reg("9")),
    ("subI", code-t([#_ch11p1_rarp, 16]), _ch11p1_reg("t2")),
    ("load", _ch11p1_reg("t2"), _ch11p1_reg("12")),
    ("load", _ch11p1_reg("12"), _ch11p1_reg("13")),
    ("sub", code-t([#_ch11p1_reg("13"), #_ch11p1_reg("9")]), _ch11p1_reg("14")),
    ("storeAI", _ch11p1_reg("14"), code-t([#_ch11p1_rarp, 4])),
  )
  for (idx, (op, args, dst)) in iloc-rows.enumerate() {
    let yy = 244 + idx * 12.6
    at(10, yy, code-t(op))
    at(52, yy, args)
    at(102, yy, text(size: 8.0pt)[$#math.arrow.r.double$])
    at(118, yy, dst)
  }
})

// 图 11.3：化简器产生的窗口序列（PDF p.617 / 原书 p.591）。
#let ch11-p1-fig-11-3 = diagram(442, 274, width: 100%, {
  let code-s(body) = text(font: "DejaVu Sans Mono", size: 7.4pt, body)
  let r(s) = text(font: "DejaVu Sans Mono", size: 7.4pt)[r#sub(s)]
  let rarp = r([#emph[arp]])

  let seqs = (
    (
      code-s([#r("1") ← 2]),
      code-s([#r("2") ← \@CP]),
      code-s([#r("3") ← \@G]),
    ),
    (
      code-s([#r("2") ← \@CP]),
      code-s([#r("3") ← \@G]),
      code-s([#r("4") ← #r("2") + #r("3")]),
    ),
    (
      code-s([#r("4") ← \@CP + \@G]),
      code-s([#r("5") ← M(#r("4"))]),
      code-s([#r("6") ← 12]),
    ),
    (
      code-s([#r("5") ← M(\@CP + \@G)]),
      code-s([#r("6") ← 12]),
      code-s([#r("7") ← #r("5") + #r("6")]),
    ),
    (
      code-s([#r("5") ← M(\@CP + \@G)]),
      code-s([#r("7") ← #r("5") + 12]),
      code-s([#r("8") ← M(#r("7"))]),
    ),
    (
      code-s([#r("5") ← M(\@CP + \@G)]),
      code-s([#r("8") ← M(#r("5") + 12)]),
      code-s([#r("9") ← #r("1") × #r("8")]),
    ),
    (
      code-s([#r("8") ← M(#r("5") + 12)]),
      code-s([#r("9") ← #r("1") × #r("8")]),
      code-s([#r("10") ← 16]),
    ),
    (
      code-s([#r("9") ← #r("1") × #r("8")]),
      code-s([#r("10") ← 16]),
      code-s([#r("11") ← #rarp - #r("10")]),
    ),
    (
      code-s([#r("9") ← #r("1") × #r("8")]),
      code-s([#r("11") ← #rarp - 16]),
      code-s([#r("12") ← M(#r("11"))]),
    ),
    (
      code-s([#r("9") ← #r("1") × #r("8")]),
      code-s([#r("12") ← M(#rarp - 16)]),
      code-s([#r("13") ← M(#r("12"))]),
    ),
    (
      code-s([#r("12") ← M(#rarp - 16)]),
      code-s([#r("13") ← M(#r("12"))]),
      code-s([#r("14") ← #r("13") - #r("9")]),
    ),
    (
      code-s([#r("13") ← M(#r("12"))]),
      code-s([#r("14") ← #r("13") - #r("9")]),
      code-s([#r("15") ← 4]),
    ),
    (
      code-s([#r("14") ← #r("13") - #r("9")]),
      code-s([#r("15") ← 4]),
      code-s([#r("16") ← #rarp + #r("15")]),
    ),
    (
      code-s([#r("14") ← #r("13") - #r("9")]),
      code-s([#r("16") ← #rarp + 4]),
      code-s([M(#r("16")) ← #r("14")]),
    ),
    (
      code-s([#r("14") ← #r("13") - #r("9")]),
      code-s([M(#rarp + 4) ← #r("14")]),
    ),
    (
      code-s([M(#rarp + 4) ← #r("14")]),
    ),
  )

  let box-w = 101
  let box-h = 44
  let gap-x = 10
  let gap-y = 24
  let start-x = 4
  let start-y = 4

  for (idx, lines) in seqs.enumerate() {
    let col = calc.rem(idx, 4)
    let row = calc.quo(idx, 4)
    let x = start-x + col * (box-w + gap-x)
    let y = start-y + row * (box-h + gap-y)

    at(x, y, rect(width: box-w * 1pt, height: box-h * 1pt, fill: white, stroke: 0.65pt))
    for (li, ln) in lines.enumerate() {
      at(x + 5, y + 5 + li * 12, ln)
    }
    label(x + box-w / 2, y + box-h + 11, text(font: "Noto Sans CJK SC", size: 8.0pt)[序列 #(idx + 1)])
  }
})

// 第 11 章（第 2 部分：11.4–11.6 节、本章注记与习题，原书 pp. 596–616 / PDF pp. 622–642）矢量插图。

#let _ch11p2_tm(s) = text(font: "DejaVu Sans Mono", size: 8.0pt, s)
#let _ch11p2_sm(s) = text(font: "DejaVu Sans Mono", size: 7.2pt, s)
#let _ch11p2_xs(s) = text(font: "DejaVu Sans Mono", size: 6.7pt, s)
#let _ch11p2_zh(s) = text(font: "Noto Sans CJK SC", size: 8.0pt, s)
#let _ch11p2_dia(x, y) = label(x, y, text(font: "DejaVu Sans", size: 8.5pt)[◆])
#let _ch11p2_sub(base, s, size: 7.5pt) = text(font: "DejaVu Sans Mono", size: size)[#base#sub(s)]

// 带虚线分割的示例子树平铺框（用于第 602 页边注图及图 11.8）。
#let _ch11p2_tiling-tree(ox, oy, r-top, r-mid, r-left, r-right, gray-leaves: false) = {
  let w = 92
  let h = 94
  let y1 = oy + 26
  let y2 = oy + 52
  let xm = ox + w / 2
  let dash-pen = (thickness: 0.55pt, dash: (2.2pt, 1.8pt))

  at(ox, oy, rect(width: w * 1pt, height: h * 1pt, fill: none, stroke: dash-pen))
  at(0, 0, line(start: (ox * 1pt, y1 * 1pt), end: ((ox + w) * 1pt, y1 * 1pt), stroke: dash-pen))
  at(0, 0, line(start: (ox * 1pt, y2 * 1pt), end: ((ox + w) * 1pt, y2 * 1pt), stroke: dash-pen))
  at(0, 0, line(start: (xm * 1pt, y2 * 1pt), end: (xm * 1pt, (oy + h) * 1pt), stroke: dash-pen))

  // 规则编号标签
  label(ox + 9, oy + 9, _ch11p2_sm(r-top))
  label(ox + 9, oy + 35, _ch11p2_sm(r-mid))
  label(ox + 9, oy + 61, _ch11p2_sm(r-left))
  label(ox + w - 9, oy + 61, _ch11p2_sm(r-right))

  // 树节点与箭头
  _ch11p2_dia(xm, oy + 12)
  arrow((xm, oy + 19), (xm, oy + 32), pen: 0.6pt, size: 3.4)
  label(xm, oy + 38, _ch11p2_tm("+"))

  let lx = ox + 22
  let rx = ox + w - 22
  arrow((xm - 4, oy + 43), (lx + 3, oy + 61), pen: 0.6pt, size: 3.4)
  arrow((xm + 4, oy + 43), (rx - 3, oy + 61), pen: 0.6pt, size: 3.4)

  let leaf-fill = if gray-leaves { luma(50%) } else { black }
  label(lx, oy + 71, _ch11p2_sm("LAB"))
  label(lx, oy + 82, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: leaf-fill, "@G"))
  label(rx, oy + 71, _ch11p2_sm("NUM"))
  label(rx, oy + 82, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: leaf-fill, "12"))
}

// 第 596 页边注图：add 与 addI 的操作树（PDF p.622 / 原书 p.596）。
#let ch11-p2-mfig-p596 = diagram(136, 198, width: 92%, {
  let op-tree(cy, left-leaf, right-leaf, instr) = {
    let cx = 68
    label(cx - 12, cy - 5, _ch11p2_sub("r", "k"))
    label(cx, cy, _ch11p2_tm("+"))
    arrow((cx - 4, cy + 5), (cx - 16, cy + 21), pen: 0.6pt, size: 3.5)
    arrow((cx + 4, cy + 5), (cx + 16, cy + 21), pen: 0.6pt, size: 3.5)
    label(cx - 19, cy + 29, left-leaf)
    label(cx + 19, cy + 29, right-leaf)
    label(cx, cy + 45, instr)
  }

  op-tree(14, _ch11p2_sub("r", "i"), _ch11p2_sub("r", "j"), _ch11p2_sm([add  r#sub("i"), r#sub("j") ⇒ r#sub("k")]))
  op-tree(78, _ch11p2_sub("r", "i"), _ch11p2_sub("c", "j"), _ch11p2_sm([addI r#sub("i"), c#sub("j") ⇒ r#sub("k")]))
  op-tree(142, _ch11p2_sub("c", "i"), _ch11p2_sub("r", "j"), _ch11p2_sm([addI r#sub("j"), c#sub("i") ⇒ r#sub("k")]))
})

// 第 597 页边注图 1：LLIR 树及其前缀描述（PDF p.623 / 原书 p.597）。
#let ch11-p2-mfig-p597-prefix = diagram(148, 222, width: 95%, {
  // 树 1
  label(74, 10, _ch11p2_tm("+"))
  arrow((69, 15), (53, 30), pen: 0.6pt, size: 3.5)
  arrow((79, 15), (95, 30), pen: 0.6pt, size: 3.5)
  label(49, 38, _ch11p2_sub("Reg", "i"))
  label(99, 38, _ch11p2_sub("Reg", "j"))
  label(74, 53, _ch11p2_sm([+ (Reg#sub("i"),Reg#sub("j"))]))

  // 树 2
  label(74, 74, _ch11p2_tm("+"))
  arrow((69, 79), (53, 94), pen: 0.6pt, size: 3.5)
  arrow((79, 79), (95, 94), pen: 0.6pt, size: 3.5)
  label(49, 102, _ch11p2_sub("CON", "i"))
  label(99, 102, _ch11p2_sub("Reg", "j"))
  label(74, 117, _ch11p2_sm([+ (CON#sub("i"),Reg#sub("j"))]))

  // 树 3
  label(82, 138, _ch11p2_tm("+"))
  arrow((77, 143), (61, 158), pen: 0.6pt, size: 3.5)
  arrow((87, 143), (103, 158), pen: 0.6pt, size: 3.5)
  label(58, 165, _ch11p2_tm("×"))
  label(106, 166, _ch11p2_sub("Reg", "x"))
  arrow((53, 170), (38, 185), pen: 0.6pt, size: 3.5)
  arrow((63, 170), (78, 185), pen: 0.6pt, size: 3.5)
  label(34, 193, _ch11p2_sub("CON", "2"))
  label(82, 193, _ch11p2_sub("Reg", "y"))
  label(74, 211, _ch11p2_sm([+ (× (CON#sub("2"),Reg#sub("y")),Reg#sub("x"))]))
})

// 第 597 页边注图 2：LLIR 树及其模式（PDF p.623 / 原书 p.597）。
#let ch11-p2-mfig-p597-pattern = diagram(140, 74, width: 92%, {
  label(77, 10, _ch11p2_sub("Reg", "0"))
  label(70, 20, _ch11p2_tm("+"))
  arrow((65, 25), (49, 40), pen: 0.6pt, size: 3.5)
  arrow((75, 25), (91, 40), pen: 0.6pt, size: 3.5)
  label(45, 48, _ch11p2_sub("Reg", "1"))
  label(95, 48, _ch11p2_sub("Reg", "2"))
  label(70, 64, _ch11p2_sm([Reg#sub("0") → + (Reg#sub("1"),Reg#sub("2"))]))
})

// 图 11.6：单操作符模式与多操作符模式的对比（PDF p.627 / 原书 p.601）。
#let ch11-p2-fig-11-6 = diagram(430, 132, width: 96%, {
  // 面板 (a)
  label(105, 11, _ch11p2_sub("Stmt", "0"))
  label(88, 18, _ch11p2_tm("←"))
  arrow((83, 23), (66, 39), pen: 0.6pt, size: 3.5)
  arrow((93, 23), (110, 39), pen: 0.6pt, size: 3.5)
  label(64, 46, _ch11p2_tm("+"))
  label(114, 47, _ch11p2_sub("Reg", "3"))
  arrow((59, 51), (43, 67), pen: 0.6pt, size: 3.5)
  arrow((69, 51), (85, 67), pen: 0.6pt, size: 3.5)
  label(40, 75, _ch11p2_sub("Reg", "1"))
  label(88, 75, _ch11p2_sub("Reg", "2"))
  label(88, 97, _ch11p2_sm([Stmt → ← (+ (Reg#sub("1"),Reg#sub("2")),Reg#sub("3"))]))
  label(88, 118, _ch11p2_zh[(a) `storeAO` 的模式])

  // 面板 (b) 左树
  label(249, 19, _ch11p2_sub("Stmt", "0"))
  label(232, 26, _ch11p2_tm("←"))
  arrow((227, 31), (210, 49), pen: 0.6pt, size: 3.5)
  arrow((237, 31), (254, 49), pen: 0.6pt, size: 3.5)
  label(208, 57, _ch11p2_sub("T1", "1"))
  label(256, 57, _ch11p2_sub("Reg", "2"))
  label(232, 97, _ch11p2_sm([Stmt → ← (T1#sub("1"),Reg#sub("2"))]))

  // 面板 (b) 右树
  label(371, 19, _ch11p2_sub("T1", "0"))
  label(358, 26, _ch11p2_tm("+"))
  arrow((353, 31), (336, 49), pen: 0.6pt, size: 3.5)
  arrow((363, 31), (380, 49), pen: 0.6pt, size: 3.5)
  label(334, 57, _ch11p2_sub("Reg", "1"))
  label(382, 57, _ch11p2_sub("Reg", "2"))
  label(358, 97, _ch11p2_sm([T1 → + (Reg#sub("1"),Reg#sub("2"))]))

  label(295, 118, _ch11p2_zh[(b) `storeAO` 的单操作符模式])
})

// 第 602 页边注图 1：示例子树（PDF p.628 / 原书 p.602）。
#let ch11-p2-mfig-p602-subtree = diagram(116, 88, width: 85%, {
  _ch11p2_dia(58, 12)
  arrow((58, 19), (58, 33), pen: 0.6pt, size: 3.5)
  label(58, 39, _ch11p2_tm("+"))
  arrow((53, 44), (36, 59), pen: 0.6pt, size: 3.5)
  arrow((63, 44), (80, 59), pen: 0.6pt, size: 3.5)
  label(34, 67, _ch11p2_sm("LAB"))
  label(34, 78, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: luma(50%), "@G"))
  label(82, 67, _ch11p2_sm("NUM"))
  label(82, 78, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: luma(50%), "12"))
})

// 第 602 页边注图 2：示例子树的平铺（PDF p.628 / 原书 p.602）。
#let ch11-p2-mfig-p602-tiling = diagram(112, 104, width: 85%, {
  _ch11p2_tiling-tree(10, 5, "5", "9", "19", "24", gray-leaves: true)
})

// 图 11.7：一个简单的树重写序列（PDF p.628 / 原书 p.602）。
#let ch11-p2-fig-11-7 = diagram(430, 122, width: 94%, {
  let dash-pen = (thickness: 0.55pt, dash: (2.2pt, 1.8pt))

  // (a) 匹配 19
  let ax = 56
  _ch11p2_dia(ax, 12)
  arrow((ax, 19), (ax, 33), pen: 0.6pt, size: 3.4)
  label(ax, 39, _ch11p2_tm("+"))
  arrow((ax - 5, 44), (ax - 22, 61), pen: 0.6pt, size: 3.4)
  arrow((ax + 5, 44), (ax + 22, 61), pen: 0.6pt, size: 3.4)
  at(ax - 39, 53, rect(width: 32pt, height: 39pt, fill: none, stroke: dash-pen))
  label(ax - 33, 60, _ch11p2_sm("19"))
  label(ax - 22, 71, _ch11p2_sm("LAB"))
  label(ax - 22, 82, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: luma(50%), "@G"))
  label(ax + 24, 71, _ch11p2_sm("NUM"))
  label(ax + 24, 82, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: luma(50%), "12"))
  label(ax, 109, _ch11p2_zh[(a) 匹配 19])

  // (b) 匹配 24
  let bx = 162
  _ch11p2_dia(bx, 12)
  arrow((bx, 19), (bx, 33), pen: 0.6pt, size: 3.4)
  label(bx, 39, _ch11p2_tm("+"))
  arrow((bx - 5, 44), (bx - 22, 61), pen: 0.6pt, size: 3.4)
  arrow((bx + 5, 44), (bx + 22, 61), pen: 0.6pt, size: 3.4)
  label(bx - 23, 71, _ch11p2_sm("Reg"))
  at(bx + 7, 53, rect(width: 32pt, height: 39pt, fill: none, stroke: dash-pen))
  label(bx + 33, 60, _ch11p2_sm("24"))
  label(bx + 23, 71, _ch11p2_sm("NUM"))
  label(bx + 23, 82, text(font: "DejaVu Sans Mono", size: 7.2pt, fill: luma(50%), "12"))
  label(bx, 109, _ch11p2_zh[(b) 匹配 24])

  // (c) 匹配 9
  let cx = 268
  _ch11p2_dia(cx, 12)
  arrow((cx, 19), (cx, 33), pen: 0.6pt, size: 3.4)
  at(cx - 37, 29, rect(width: 74pt, height: 55pt, fill: none, stroke: dash-pen))
  label(cx - 31, 36, _ch11p2_sm("9"))
  label(cx, 39, _ch11p2_tm("+"))
  arrow((cx - 5, 44), (cx - 21, 61), pen: 0.6pt, size: 3.4)
  arrow((cx + 5, 44), (cx + 21, 61), pen: 0.6pt, size: 3.4)
  label(cx - 22, 71, _ch11p2_sm("Reg"))
  label(cx + 22, 71, _ch11p2_sm("T3"))
  label(cx, 109, _ch11p2_zh[(c) 匹配 9])

  // (d) 匹配 5
  let dx = 374
  at(dx - 32, 4, rect(width: 64pt, height: 52pt, fill: none, stroke: dash-pen))
  label(dx - 26, 12, _ch11p2_sm("5"))
  _ch11p2_dia(dx, 14)
  arrow((dx, 21), (dx, 38), pen: 0.6pt, size: 3.4)
  label(dx, 46, _ch11p2_sm("Reg"))
  label(dx, 109, _ch11p2_zh[(d) 匹配 5])
})

// 图 11.8：示例子树的全部平铺集合（PDF p.629 / 原书 p.603）。
#let ch11-p2-fig-11-8 = diagram(472, 268, width: 100%, {
  let x0 = 4
  let w0 = 48
  let cw = 104
  let y0 = 4
  let h1 = 108
  let h2 = 112
  let h3 = 38
  let total-w = w0 + 4 * cw
  let total-h = h1 + h2 + h3

  // 第一列灰底
  at(x0, y0, rect(width: w0 * 1pt, height: total-h * 1pt, fill: luma(85%), stroke: none))

  // 外框与网格线
  at(x0, y0, rect(width: total-w * 1pt, height: total-h * 1pt, fill: none, stroke: 0.65pt))
  at(0, 0, line(start: (x0 * 1pt, (y0 + h1) * 1pt), end: ((x0 + total-w) * 1pt, (y0 + h1) * 1pt), stroke: 0.65pt))
  at(0, 0, line(start: (x0 * 1pt, (y0 + h1 + h2) * 1pt), end: ((x0 + total-w) * 1pt, (y0 + h1 + h2) * 1pt), stroke: 0.65pt))
  for k in range(4) {
    let xx = x0 + w0 + k * cw
    at(0, 0, line(start: (xx * 1pt, y0 * 1pt), end: (xx * 1pt, (y0 + total-h) * 1pt), stroke: 0.65pt))
  }

  // 行标题
  label(x0 + w0 / 2, y0 + h1 / 2, text(font: "Noto Sans CJK SC", size: 8.5pt, weight: "bold")[平铺])
  label(x0 + w0 / 2, y0 + h1 + h2 / 2, text(font: "Noto Sans CJK SC", size: 8.5pt, weight: "bold")[代码])
  label(x0 + w0 / 2, y0 + h1 + h2 + h3 / 2, text(font: "Noto Sans CJK SC", size: 8.5pt, weight: "bold")[序列])

  let cols = (
    (
      rules: ("7", "22", "19", "24"),
      code: (
        ("loadI", "@CP", _ch11p2_sub("r", "i")),
        ("loadAI", _ch11p2_sub("r", "i") + ",@G", _ch11p2_sub("r", "j")),
        ("loadAI", _ch11p2_sub("r", "j") + ",12", _ch11p2_sub("r", "k")),
      ),
      cost: "代价：7 周期",
      seqs: ($chevron.l 19, 24, 22, 7 chevron.r$, $chevron.l 24, 19, 22, 7 chevron.r$),
    ),
    (
      rules: ("5", "9", "19", "24"),
      code: (
        ("loadI", "@CP", _ch11p2_sub("r", "i")),
        ("loadAI", _ch11p2_sub("r", "i") + ",@G", _ch11p2_sub("r", "j")),
        ("addI", _ch11p2_sub("r", "j") + ",12", _ch11p2_sub("r", "k")),
        ("load", _ch11p2_sub("r", "k"), _ch11p2_sub("r", "l")),
      ),
      cost: "代价：8 周期",
      seqs: ($chevron.l 19, 24, 9, 5 chevron.r$, $chevron.l 24, 19, 9, 5 chevron.r$),
    ),
    (
      rules: ("6", "21", "19", "18"),
      code: (
        ("loadI", "@CP", _ch11p2_sub("r", "i")),
        ("loadAI", _ch11p2_sub("r", "i") + ",@G", _ch11p2_sub("r", "j")),
        ("loadI", "12", _ch11p2_sub("r", "k")),
        ("loadAO", _ch11p2_sub("r", "j") + "," + _ch11p2_sub("r", "k"), _ch11p2_sub("r", "l")),
      ),
      cost: "代价：8 周期",
      seqs: ($chevron.l 19, 18, 21, 6 chevron.r$, $chevron.l 18, 19, 21, 6 chevron.r$),
    ),
    (
      rules: ("5", "8", "19", "18"),
      code: (
        ("loadI", "@CP", _ch11p2_sub("r", "i")),
        ("loadAI", _ch11p2_sub("r", "i") + ",@G", _ch11p2_sub("r", "j")),
        ("loadI", "12", _ch11p2_sub("r", "k")),
        ("add", _ch11p2_sub("r", "j") + "," + _ch11p2_sub("r", "k"), _ch11p2_sub("r", "l")),
        ("load", _ch11p2_sub("r", "l"), _ch11p2_sub("r", "m")),
      ),
      cost: "代价：9 周期",
      seqs: ($chevron.l 19, 18, 8, 5 chevron.r$, $chevron.l 18, 19, 8, 5 chevron.r$),
    ),
  )

  for (idx, col) in cols.enumerate() {
    let cx = x0 + w0 + idx * cw
    // 第一行：平铺图
    _ch11p2_tiling-tree(cx + (cw - 92) / 2, y0 + 7, ..col.rules, gray-leaves: true)

    // 第二行：代码与代价
    for (li, (op, args, dst)) in col.code.enumerate() {
      let yy = y0 + h1 + 10 + li * 14
      at(cx + 6, yy, _ch11p2_xs(op))
      at(cx + 35, yy, _ch11p2_xs(args))
      at(cx + 73, yy, text(size: 7.0pt)[$std.sym.arrow.r.double$])
      at(cx + 85, yy, text(font: "DejaVu Sans Mono", size: 6.7pt, dst))
    }
    label(cx + cw / 2, y0 + h1 + h2 - 12, text(font: "Noto Sans CJK SC", size: 7.6pt, col.cost))

    // 第三行：序列
    label(cx + cw / 2, y0 + h1 + h2 + 12, text(size: 7.8pt, col.seqs.at(0)))
    label(cx + cw / 2, y0 + h1 + h2 + 26, text(size: 7.8pt, col.seqs.at(1)))
  }
})

// 第 604 页边注图：二元模式、一元模式与叶节点（PDF p.630 / 原书 p.604）。
#let ch11-p2-mfig-p604 = diagram(162, 64, width: 92%, {
  let node(x, y) = label(x, y, circle(radius: 4.0pt, fill: white, stroke: 0.65pt))

  // 二元模式
  node(28, 12)
  node(14, 34)
  node(42, 34)
  arrow((28, 12), (14, 34), gap: 4.5, pen: 0.6pt, size: 3.4)
  arrow((28, 12), (42, 34), gap: 4.5, pen: 0.6pt, size: 3.4)
  label(28, 52, _ch11p2_zh[二元模式])

  // 一元模式
  node(82, 12)
  node(82, 34)
  arrow((82, 12), (82, 34), gap: 4.5, pen: 0.6pt, size: 3.4)
  label(82, 52, _ch11p2_zh[一元模式])

  // 叶节点
  node(134, 12)
  label(134, 52, _ch11p2_zh[叶节点])
})

// 图 11.10(a)：a ← b - 2 × c 的底层 AST（带后序编号，PDF p.632 / 原书 p.606）。
#let ch11-p2-fig-11-10-a = diagram(220, 186, width: 96%, {
  let leaf(x, y, tag, val) = {
    label(x, y, _ch11p2_sm(tag))
    label(x, y + 10, text(font: "DejaVu Sans Mono", size: 7.0pt, fill: luma(50%), val))
  }
  let pnum(x, y, n) = label(x, y, text(font: "DejaVu Sans", size: 6.8pt, n))

  label(74, 12, _ch11p2_tm("←"))
  pnum(62, 6, "16")

  label(38, 36, _ch11p2_tm("+"))
  pnum(28, 30, "3")
  label(110, 36, _ch11p2_tm("-"))
  pnum(120, 30, "15")
  arrow((68, 16), (43, 31), pen: 0.6pt, size: 3.4)
  arrow((80, 16), (105, 31), pen: 0.6pt, size: 3.4)

  leaf(18, 61, "VAL", "ARP")
  pnum(4, 59, "1")
  leaf(56, 61, "NUM", "4")
  pnum(42, 59, "2")
  arrow((34, 41), (21, 54), pen: 0.6pt, size: 3.4)
  arrow((42, 41), (53, 54), pen: 0.6pt, size: 3.4)

  _ch11p2_dia(88, 63)
  pnum(78, 60, "8")
  label(148, 63, _ch11p2_tm("×"))
  pnum(159, 59, "14")
  arrow((105, 41), (91, 56), pen: 0.6pt, size: 3.4)
  arrow((115, 41), (143, 58), pen: 0.6pt, size: 3.4)

  _ch11p2_dia(88, 97)
  pnum(78, 94, "7")
  arrow((88, 70), (88, 90), pen: 0.6pt, size: 3.4)

  label(88, 131, _ch11p2_tm("-"))
  pnum(78, 127, "6")
  arrow((88, 104), (88, 124), pen: 0.6pt, size: 3.4)

  leaf(64, 158, "VAL", "ARP")
  pnum(50, 156, "4")
  leaf(110, 158, "NUM", "16")
  pnum(125, 156, "5")
  arrow((84, 136), (67, 151), pen: 0.6pt, size: 3.4)
  arrow((92, 136), (107, 151), pen: 0.6pt, size: 3.4)

  leaf(128, 95, "NUM", "2")
  pnum(114, 93, "9")
  _ch11p2_dia(172, 97)
  pnum(183, 94, "13")
  arrow((144, 68), (131, 88), pen: 0.6pt, size: 3.4)
  arrow((153, 68), (168, 90), pen: 0.6pt, size: 3.4)

  label(172, 131, _ch11p2_tm("+"))
  pnum(161, 127, "12")
  arrow((172, 104), (172, 124), pen: 0.6pt, size: 3.4)

  leaf(148, 158, "LAB", "@G")
  pnum(133, 156, "10")
  leaf(194, 158, "NUM", "12")
  pnum(209, 156, "11")
  arrow((168, 136), (151, 151), pen: 0.6pt, size: 3.4)
  arrow((176, 136), (191, 151), pen: 0.6pt, size: 3.4)
})

// 图 11.10(b)：规则的自顶向下指派（PDF p.632 / 原书 p.606）。
#let ch11-p2-fig-11-10-b = diagram(220, 174, width: 96%, {
  let nr(x, y, n, r) = label(x, y, text(font: "DejaVu Sans", size: 7.4pt)[#n#sub[#r]])
  let edge(a, b) = arrow(a, b, gap: 8.5, pen: 0.6pt, size: 3.4)

  let p16 = (74, 14)
  let p3  = (38, 42)
  let p15 = (110, 42)
  let p1  = (18, 70)
  let p2  = (56, 70)
  let p8  = (88, 70)
  let p14 = (148, 70)
  let p7  = (88, 100)
  let p9  = (128, 100)
  let p13 = (172, 100)
  let p6  = (88, 130)
  let p12 = (172, 130)
  let p4  = (64, 160)
  let p5  = (110, 160)
  let p10 = (148, 160)
  let p11 = (194, 160)

  nr(..p16, "16", "4")
  nr(..p3, "3", "22")
  nr(..p15, "15", "11")
  nr(..p1, "1", "20")
  nr(..p2, "2", "24")
  nr(..p8, "8", "5")
  nr(..p14, "14", "16")
  nr(..p7, "7", "5")
  nr(..p9, "9", "24")
  nr(..p13, "13", "7")
  nr(..p6, "6", "12")
  nr(..p12, "12", "22")
  nr(..p4, "4", "20")
  nr(..p5, "5", "24")
  nr(..p10, "10", "19")
  nr(..p11, "11", "24")

  edge(p16, p3)
  edge(p16, p15)
  edge(p3, p1)
  edge(p3, p2)
  edge(p15, p8)
  edge(p15, p14)
  edge(p8, p7)
  edge(p7, p6)
  edge(p6, p4)
  edge(p6, p5)
  edge(p14, p9)
  edge(p14, p13)
  edge(p13, p12)
  edge(p12, p10)
  edge(p12, p11)
})
