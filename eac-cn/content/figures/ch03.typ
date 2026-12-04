#import "drawing.typ": *

// 第 3 章（第 1 部分：3.1–3.2 节，原书 pp. 88–97 / PDF pp. 114–123）矢量插图。

// 树节点排版辅助函数：保持非终结符（倾斜无衬线）、终结符（等宽）与词法二元组格式一致。
#let _nt(s) = text(font: ("Liberation Sans", "DejaVu Sans"), style: "oblique", size: 8.4pt, s)
#let _tm(s) = text(font: "DejaVu Sans Mono", size: 8.2pt, s)
#let _ul(s) = underline(_tm(s))
#let _tok(cat, lex) = text(size: 8.2pt)[$chevron.l$#_tm(cat + "," + lex)$chevron.r$]

// 图 3.1(b) 与 3.1(d)：(a + b) × c 的语法分析树（最右与最左推导对应同一棵树）。
#let _ch03-p1-fig-3-1-tree = diagram(200, 132, width: 96%, {
  // 第 0 层：根节点 Expr
  label(112, 12, _nt("Expr"))

  // 第 1 层
  label(60, 40, _nt("Expr"))
  label(112, 40, _nt("Op"))
  label(162, 40, _nt("Expr"))
  arrow((107, 18), (64, 33), pen: 0.6pt, size: 3.5)
  arrow((112, 19), (112, 33), pen: 0.6pt, size: 3.5)
  arrow((117, 18), (158, 33), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(24, 68, _ul("("))
  label(60, 68, _nt("Expr"))
  label(94, 68, _ul(")"))
  label(112, 68, _tm("×"))
  label(162, 68, _tok("name", "c"))
  arrow((56, 47), (27, 61), pen: 0.6pt, size: 3.5)
  arrow((60, 47), (60, 61), pen: 0.6pt, size: 3.5)
  arrow((64, 47), (91, 61), pen: 0.6pt, size: 3.5)
  arrow((112, 47), (112, 61), pen: 0.6pt, size: 3.5)
  arrow((162, 47), (162, 61), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(28, 96, _nt("Expr"))
  label(60, 96, _nt("Op"))
  label(92, 96, _nt("Expr"))
  arrow((55, 75), (32, 89), pen: 0.6pt, size: 3.5)
  arrow((60, 75), (60, 89), pen: 0.6pt, size: 3.5)
  arrow((65, 75), (88, 89), pen: 0.6pt, size: 3.5)

  // 第 4 层
  label(28, 122, _tok("name", "a"))
  label(60, 122, _tm("+"))
  label(92, 122, _tok("name", "b"))
  arrow((28, 103), (28, 115), pen: 0.6pt, size: 3.5)
  arrow((60, 103), (60, 115), pen: 0.6pt, size: 3.5)
  arrow((92, 103), (92, 115), pen: 0.6pt, size: 3.5)
})

#let ch03-p1-fig-3-1-b = _ch03-p1-fig-3-1-tree
#let ch03-p1-fig-3-1-d = _ch03-p1-fig-3-1-tree

// 3.2.3 节无编号行内树 1（PDF p.120 上）：else 绑定到内层 if。
#let ch03-p1-if-inner = diagram(264, 116, width: 76%, {
  // 第 0 层
  label(90, 12, _nt("Stmt"))

  // 第 1 层
  label(26, 40, _tm("if"))
  label(60, 40, _nt[Expr#sub[1]])
  label(96, 40, _tm("then"))
  label(142, 40, _nt("Stmt"))
  arrow((83, 18), (30, 33), pen: 0.6pt, size: 3.5)
  arrow((87, 19), (63, 33), pen: 0.6pt, size: 3.5)
  arrow((91, 19), (96, 33), pen: 0.6pt, size: 3.5)
  arrow((97, 18), (138, 33), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(64, 74, _tm("if"))
  label(98, 74, _nt[Expr#sub[2]])
  label(134, 74, _tm("then"))
  label(172, 74, _nt("Stmt"))
  label(206, 74, _tm("else"))
  label(240, 74, _nt("Stmt"))
  arrow((134, 46), (68, 67), pen: 0.6pt, size: 3.5)
  arrow((137, 47), (102, 67), pen: 0.6pt, size: 3.5)
  arrow((141, 47), (135, 67), pen: 0.6pt, size: 3.5)
  arrow((145, 47), (170, 67), pen: 0.6pt, size: 3.5)
  arrow((148, 46), (203, 67), pen: 0.6pt, size: 3.5)
  arrow((151, 45), (236, 67), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(172, 104, _nt[Other#sub[1]])
  label(240, 104, _nt[Other#sub[2]])
  arrow((172, 81), (172, 97), pen: 0.6pt, size: 3.5)
  arrow((240, 81), (240, 97), pen: 0.6pt, size: 3.5)
})

// 3.2.3 节无编号行内树 2（PDF p.120 下）：else 绑定到外层 if。
#let ch03-p1-if-outer = diagram(264, 116, width: 76%, {
  // 第 0 层
  label(138, 12, _nt("Stmt"))

  // 第 1 层
  label(26, 40, _tm("if"))
  label(60, 40, _nt[Expr#sub[1]])
  label(96, 40, _tm("then"))
  label(142, 40, _nt("Stmt"))
  label(194, 40, _tm("else"))
  label(238, 40, _nt("Stmt"))
  arrow((128, 15), (31, 34), pen: 0.6pt, size: 3.5)
  arrow((131, 17), (64, 33), pen: 0.6pt, size: 3.5)
  arrow((135, 19), (99, 33), pen: 0.6pt, size: 3.5)
  arrow((139, 19), (142, 33), pen: 0.6pt, size: 3.5)
  arrow((144, 17), (190, 33), pen: 0.6pt, size: 3.5)
  arrow((148, 15), (233, 33), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(84, 74, _tm("if"))
  label(116, 74, _nt[Expr#sub[2]])
  label(152, 74, _tm("then"))
  label(188, 74, _nt("Stmt"))
  arrow((136, 46), (88, 67), pen: 0.6pt, size: 3.5)
  arrow((139, 47), (118, 67), pen: 0.6pt, size: 3.5)
  arrow((144, 47), (151, 67), pen: 0.6pt, size: 3.5)
  arrow((147, 46), (185, 67), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(188, 104, _nt[Other#sub[1]])
  label(238, 104, _nt[Other#sub[2]])
  arrow((188, 81), (188, 97), pen: 0.6pt, size: 3.5)
  arrow((238, 47), (238, 97), pen: 0.6pt, size: 3.5)
})

// 3.2.4 节无编号行内树（PDF p.121）：错误优先级的 a + b × c 语法分析树。
#let ch03-p1-abc-wrong = diagram(200, 110, width: 96%, {
  // 第 0 层
  label(122, 12, _nt("Expr"))

  // 第 1 层
  label(60, 40, _nt("Expr"))
  label(122, 40, _nt("Op"))
  label(166, 40, _nt("Expr"))
  arrow((115, 18), (65, 33), pen: 0.6pt, size: 3.5)
  arrow((122, 19), (122, 33), pen: 0.6pt, size: 3.5)
  arrow((128, 18), (161, 33), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(26, 68, _nt("Expr"))
  label(60, 68, _nt("Op"))
  label(94, 68, _nt("Expr"))
  label(122, 68, _tm("×"))
  label(166, 68, _tok("name", "c"))
  arrow((56, 47), (30, 61), pen: 0.6pt, size: 3.5)
  arrow((60, 47), (60, 61), pen: 0.6pt, size: 3.5)
  arrow((64, 47), (90, 61), pen: 0.6pt, size: 3.5)
  arrow((122, 47), (122, 61), pen: 0.6pt, size: 3.5)
  arrow((166, 47), (166, 61), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(26, 96, _tok("name", "a"))
  label(60, 96, _tm("+"))
  label(94, 96, _tok("name", "b"))
  arrow((26, 75), (26, 89), pen: 0.6pt, size: 3.5)
  arrow((60, 75), (60, 89), pen: 0.6pt, size: 3.5)
  arrow((94, 75), (94, 89), pen: 0.6pt, size: 3.5)
})

// 3.2.4 节无编号行内树（PDF p.122）：经典表达式文法下 a + b × c 的语法分析树。
#let ch03-p1-abc-right = diagram(200, 130, width: 96%, {
  // 第 0 层
  label(70, 12, _nt("Expr"))

  // 第 1 层
  label(30, 38, _nt("Expr"))
  label(70, 38, _tm("+"))
  label(126, 38, _nt("Term"))
  arrow((64, 18), (34, 31), pen: 0.6pt, size: 3.5)
  arrow((70, 19), (70, 31), pen: 0.6pt, size: 3.5)
  arrow((76, 18), (121, 31), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(30, 64, _nt("Term"))
  label(90, 64, _nt("Term"))
  label(126, 64, _tm("×"))
  label(164, 64, _nt("Factor"))
  arrow((30, 45), (30, 57), pen: 0.6pt, size: 3.5)
  arrow((121, 44), (94, 57), pen: 0.6pt, size: 3.5)
  arrow((126, 45), (126, 57), pen: 0.6pt, size: 3.5)
  arrow((131, 44), (160, 57), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(30, 90, _nt("Factor"))
  label(90, 90, _nt("Factor"))
  label(164, 90, _tok("name", "c"))
  arrow((30, 71), (30, 83), pen: 0.6pt, size: 3.5)
  arrow((90, 71), (90, 83), pen: 0.6pt, size: 3.5)
  arrow((164, 71), (164, 83), pen: 0.6pt, size: 3.5)

  // 第 4 层
  label(30, 116, _tok("name", "a"))
  label(90, 116, _tok("name", "b"))
  arrow((30, 97), (30, 109), pen: 0.6pt, size: 3.5)
  arrow((90, 97), (90, 109), pen: 0.6pt, size: 3.5)
})

// 3.2.4 节专题旁白插图（PDF p.123）：正则表达式 a(b|c)* 的算符优先级树。
#let ch03-p1-re-tree = diagram(120, 96, width: 32%, {
  label(50, 12, text(size: 8.8pt)[`+`])
  label(28, 36, text(size: 8.8pt)[$a$])
  label(72, 36, text(size: 8.8pt)[`*`])
  label(72, 60, text(size: 8.8pt)[`|`])
  label(50, 84, text(size: 8.8pt)[$b$])
  label(94, 84, text(size: 8.8pt)[$c$])

  arrow((46, 17), (31, 30), pen: 0.6pt, size: 3.5)
  arrow((54, 17), (69, 30), pen: 0.6pt, size: 3.5)
  arrow((72, 42), (72, 53), pen: 0.6pt, size: 3.5)
  arrow((68, 65), (53, 78), pen: 0.6pt, size: 3.5)
  arrow((76, 65), (91, 78), pen: 0.6pt, size: 3.5)
})

// 图 3.13(a)：LL(1) 语法分析器在 a + b × c 上的动作（PDF p.142）
#let ch03-fig-3-13-a = diagram(360, 290, width: 92%, {
  let nt(s) = emph(s)
  let ntp(s) = [#emph(s)$'$]
  let tm(s) = raw(s)
  let x0 = 76
  let x-rule = x0 + 18
  let x-stack = x0 + 40
  let x-input = x0 + 166
  let table-w = 278
  let row-h = 13.5

  // 表头底色
  at(x0, 4, rect(width: table-w * 1pt, height: 17pt, fill: luma(86%), stroke: none))
  label(x-rule, 12.5, text(size: 8.5pt, weight: "bold")[规则])
  at(x-stack, 8.5, text(size: 8.5pt, weight: "bold")[栈])
  at(x-input, 8.5, text(size: 8.5pt, weight: "bold")[输入])

  let rows = (
    ([—], [#tm("eof") #nt("Goal")], [$std.sym.arrow.t$ #tm("name + name × name")]),
    ([0], [#tm("eof") #nt("Expr")], [$std.sym.arrow.t$ #tm("name + name × name")]),
    ([1], [#tm("eof") #ntp("Expr") #nt("Term")], [$std.sym.arrow.t$ #tm("name + name × name")]),
    ([5], [#tm("eof") #ntp("Expr") #ntp("Term") #nt("Factor")], [$std.sym.arrow.t$ #tm("name + name × name")]),
    ([11], [#tm("eof") #ntp("Expr") #ntp("Term") #tm("name")], [$std.sym.arrow.t$ #tm("name + name × name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #ntp("Term")], [#tm("name") $std.sym.arrow.t$ #tm("+ name × name")]),
    ([8], [#tm("eof") #ntp("Expr")], [#tm("name") $std.sym.arrow.t$ #tm("+ name × name")]),
    ([2], [#tm("eof") #ntp("Expr") #nt("Term") #tm("+")], [#tm("name") $std.sym.arrow.t$ #tm("+ name × name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #nt("Term")], [#tm("name +") $std.sym.arrow.t$ #tm("name × name")]),
    ([5], [#tm("eof") #ntp("Expr") #ntp("Term") #nt("Factor")], [#tm("name +") $std.sym.arrow.t$ #tm("name × name")]),
    ([11], [#tm("eof") #ntp("Expr") #ntp("Term") #tm("name")], [#tm("name +") $std.sym.arrow.t$ #tm("name × name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #ntp("Term")], [#tm("name + name") $std.sym.arrow.t$ #tm("× name")]),
    ([6], [#tm("eof") #ntp("Expr") #ntp("Term") #nt("Factor") #tm("×")], [#tm("name + name") $std.sym.arrow.t$ #tm("× name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #ntp("Term") #nt("Factor")], [#tm("name + name ×") $std.sym.arrow.t$ #tm("name")]),
    ([11], [#tm("eof") #ntp("Expr") #ntp("Term") #tm("name")], [#tm("name + name ×") $std.sym.arrow.t$ #tm("name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #ntp("Term")], [#tm("name + name × name") $std.sym.arrow.t$]),
    ([8], [#tm("eof") #ntp("Expr")], [#tm("name + name × name") $std.sym.arrow.t$]),
    ([4], [#tm("eof")], [#tm("name + name × name") $std.sym.arrow.t$]),
  )

  for (i, (r, s, inp)) in rows.enumerate() {
    let yy = 23 + i * row-h
    label(x-rule, yy + 5.5, text(size: 8.5pt, r))
    at(x-stack, yy, box(height: 11pt, align(horizon, text(size: 8.5pt, s))))
    at(x-input, yy, box(height: 11pt, align(horizon, text(size: 8.5pt, inp))))
  }

  label(x0 + table-w / 2, 278, text(size: 8.8pt)[(a) LL(1) 语法分析器在 `a + b × c` 上的动作])
})

// 图 3.13(b)：LL(1) 语法分析器在 x + ÷ y 上的动作与报错标注（PDF p.142）
#let ch03-fig-3-13-b = diagram(360, 192, width: 92%, {
  let nt(s) = emph(s)
  let ntp(s) = [#emph(s)$'$]
  let tm(s) = raw(s)
  let x0 = 76
  let x-rule = x0 + 18
  let x-stack = x0 + 40
  let x-input = x0 + 166
  let table-w = 278
  let row-h = 13.5

  // 表头底色
  at(x0, 4, rect(width: table-w * 1pt, height: 17pt, fill: luma(86%), stroke: none))
  label(x-rule, 12.5, text(size: 8.5pt, weight: "bold")[规则])
  at(x-stack, 8.5, text(size: 8.5pt, weight: "bold")[栈])
  at(x-input, 8.5, text(size: 8.5pt, weight: "bold")[输入])

  let rows = (
    ([—], [#tm("eof") #nt("Goal")], [$std.sym.arrow.t$ #tm("name + ÷ name")]),
    ([0], [#tm("eof") #nt("Expr")], [$std.sym.arrow.t$ #tm("name + ÷ name")]),
    ([1], [#tm("eof") #ntp("Expr") #nt("Term")], [$std.sym.arrow.t$ #tm("name + ÷ name")]),
    ([5], [#tm("eof") #ntp("Expr") #ntp("Term") #nt("Factor")], [$std.sym.arrow.t$ #tm("name + ÷ name")]),
    ([11], [#tm("eof") #ntp("Expr") #ntp("Term") #tm("name")], [$std.sym.arrow.t$ #tm("name + ÷ name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #ntp("Term")], [#tm("name") $std.sym.arrow.t$ #tm("+ ÷ name")]),
    ([8], [#tm("eof") #ntp("Expr")], [#tm("name") $std.sym.arrow.t$ #tm("+ ÷ name")]),
    ([2], [#tm("eof") #ntp("Expr") #nt("Term") #tm("+")], [#tm("name") $std.sym.arrow.t$ #tm("+ ÷ name")]),
    ([$std.sym.arrow.r$], [#tm("eof") #ntp("Expr") #box(inset: (left: 1.5pt), nt("Term"))], [#tm("name +") #box(inset: (left: 1.5pt), $std.sym.arrow.t$) #tm("÷ name")]),
  )

  for (i, (r, s, inp)) in rows.enumerate() {
    let yy = 23 + i * row-h
    label(x-rule, yy + 5.5, text(size: 8.5pt, r))
    at(x-stack, yy, box(height: 11pt, align(horizon, text(size: 8.5pt, s))))
    at(x-input, yy, box(height: 11pt, align(horizon, text(size: 8.5pt, inp))))
  }

  // 第 9 行（索引 8）报错位置虚线框与引出线
  let y9 = 23 + 8 * row-h
  context {
    let stack-full = text(size: 8.5pt)[#tm("eof") #ntp("Expr") #box(inset: (left: 1.5pt), nt("Term"))]
    let stack-target = text(size: 8.5pt)[#nt("Term")]
    let x-term = x-stack + (measure(stack-full).width - measure(stack-target).width) / 1pt
    let w-term = measure(stack-target).width / 1pt

    let inp-full = text(size: 8.5pt)[#tm("name +") #box(inset: (left: 1.5pt), $std.sym.arrow.t$) #tm("÷ name")]
    let inp-tail = text(size: 8.5pt)[$std.sym.arrow.t$ #tm("÷ name")]
    let inp-target = text(size: 8.5pt)[$std.sym.arrow.t$ #tm("÷")]
    let x-sym = x-input + (measure(inp-full).width - measure(inp-tail).width) / 1pt
    let w-sym = measure(inp-target).width / 1pt

    let box-top = y9 - 0.5
    let box-h = 11.5
    let box-bot = box-top + box-h
    let bar-y = box-bot + 9

    at(x-term - 1.5, box-top, rect(
      width: (w-term + 3) * 1pt,
      height: box-h * 1pt,
      stroke: (thickness: 0.6pt, dash: (1.5pt, 1.5pt)),
      fill: none,
    ))
    at(x-sym - 1.5, box-top, rect(
      width: (w-sym + 3) * 1pt,
      height: box-h * 1pt,
      stroke: (thickness: 0.6pt, dash: (1.5pt, 1.5pt)),
      fill: none,
    ))

    let cx1 = x-term + w-term / 2
    let cx2 = x-sym + w-sym / 2
    segment((cx1, box-bot), (cx1, bar-y), pen: 0.55pt)
    segment((cx2, box-bot), (cx2, bar-y), pen: 0.55pt)
    segment((4, bar-y), (cx2, bar-y), pen: 0.55pt)

    label(36, bar-y - 7, text(size: 8.3pt, emph[语法错误]))
    label(36, bar-y + 7, text(size: 8.3pt, emph[出现在此处]))
  }

  label(x0 + table-w / 2, 178, text(size: 8.8pt)[(b) LL(1) 语法分析器在 `x + ÷ y` 上的动作])
})

// 第 3 章（3.4 节）原生矢量插图：
// - ch03-fig-3-20：为 ( ( ) ) ( ) 构造的部分语法分析树序列（PDF p.151）
// - ch03-dig-cfg-classes：专题旁白“上下文无关文法的分类”集合嵌套图（PDF p.161）
// - ch03-fig-3-27：括号文法的句柄识别 DFA（PDF p.164）

// 公共样式辅助：下划线终结符括号与斜体非终结符
#let _ch03-p3-term(s) = text(size: 7.8pt, underline(offset: 1.5pt, raw(s)))
#let _ch03-p3-nt(s) = text(size: 7.8pt, style: "italic", s)

// 辅助函数：绘制图 3.20 中步骤 7..12 共享的 Pair -> ( List -> Pair -> ( ) ) 子树
// 给定该 Pair 中心坐标 (px, py)
#let _ch03-p3-pair-subtree(px, py) = {
  let y1 = py + 23
  let y2 = py + 46
  let y3 = py + 69
  label(px - 28, y1, _ch03-p3-term("("))
  label(px, y1, _ch03-p3-nt("List"))
  label(px + 28, y1, _ch03-p3-term(")"))
  arrow((px - 4, py + 5), (px - 26, y1 - 5), pen: 0.55pt, size: 3.5)
  arrow((px, py + 6), (px, y1 - 5), pen: 0.55pt, size: 3.5)
  arrow((px + 4, py + 5), (px + 26, y1 - 5), pen: 0.55pt, size: 3.5)

  label(px, y2, _ch03-p3-nt("Pair"))
  arrow((px, y1 + 6), (px, y2 - 5), pen: 0.55pt, size: 3.5)

  label(px - 12, y3, _ch03-p3-term("("))
  label(px + 12, y3, _ch03-p3-term(")"))
  arrow((px - 3, y2 + 5), (px - 11, y3 - 5), pen: 0.55pt, size: 3.5)
  arrow((px + 3, y2 + 5), (px + 11, y3 - 5), pen: 0.55pt, size: 3.5)
}

// 辅助函数：绘制灰条背景与步骤编号
#let _ch03-p3-step-bar(num, x, y, w) = {
  label(x - 12, y + 7, text(size: 7.8pt, [#num.]))
  at(x, y, rect(width: w * 1pt, height: 14pt, fill: luma(82%), stroke: none))
}

// 图 3.20：为 ( ( ) ) ( ) 构造的部分语法分析树序列
#let ch03-fig-3-20 = diagram(430, 476, width: 95%, {
  let lx = 26
  let lw = 158
  let rx = 236
  let rw = 180

  // 1. (
  _ch03-p3-step-bar(1, lx, 4, lw)
  label(lx + 16, 11, _ch03-p3-term("("))

  // 2. ( (
  _ch03-p3-step-bar(2, lx, 28, lw)
  label(lx + 16, 35, _ch03-p3-term("("))
  label(lx + 42, 35, _ch03-p3-term("("))

  // 3. ( ( )
  _ch03-p3-step-bar(3, lx, 52, lw)
  label(lx + 16, 59, _ch03-p3-term("("))
  label(lx + 42, 59, _ch03-p3-term("("))
  label(lx + 68, 59, _ch03-p3-term(")"))

  // 4. ( Pair -> ( )
  _ch03-p3-step-bar(4, lx, 76, lw)
  label(lx + 16, 83, _ch03-p3-term("("))
  label(lx + 55, 83, _ch03-p3-nt("Pair"))
  label(lx + 43, 106, _ch03-p3-term("("))
  label(lx + 67, 106, _ch03-p3-term(")"))
  arrow((lx + 52, 88), (lx + 44, 101), pen: 0.55pt, size: 3.5)
  arrow((lx + 58, 88), (lx + 66, 101), pen: 0.55pt, size: 3.5)

  // 5. ( List -> Pair -> ( )
  _ch03-p3-step-bar(5, lx, 120, lw)
  label(lx + 16, 127, _ch03-p3-term("("))
  label(lx + 55, 127, _ch03-p3-nt("List"))
  label(lx + 55, 150, _ch03-p3-nt("Pair"))
  arrow((lx + 55, 133), (lx + 55, 145), pen: 0.55pt, size: 3.5)
  label(lx + 43, 173, _ch03-p3-term("("))
  label(lx + 67, 173, _ch03-p3-term(")"))
  arrow((lx + 52, 155), (lx + 44, 168), pen: 0.55pt, size: 3.5)
  arrow((lx + 58, 155), (lx + 66, 168), pen: 0.55pt, size: 3.5)

  // 6. ( List ) -> Pair -> ( )
  _ch03-p3-step-bar(6, lx, 188, lw)
  label(lx + 16, 195, _ch03-p3-term("("))
  label(lx + 55, 195, _ch03-p3-nt("List"))
  label(lx + 94, 195, _ch03-p3-term(")"))
  label(lx + 55, 218, _ch03-p3-nt("Pair"))
  arrow((lx + 55, 201), (lx + 55, 213), pen: 0.55pt, size: 3.5)
  label(lx + 43, 241, _ch03-p3-term("("))
  label(lx + 67, 241, _ch03-p3-term(")"))
  arrow((lx + 52, 223), (lx + 44, 236), pen: 0.55pt, size: 3.5)
  arrow((lx + 58, 223), (lx + 66, 236), pen: 0.55pt, size: 3.5)

  // 7. Pair -> ( List ) -> Pair -> ( )
  _ch03-p3-step-bar(7, lx, 256, lw)
  label(lx + 55, 263, _ch03-p3-nt("Pair"))
  _ch03-p3-pair-subtree(lx + 55, 263)

  // 8. List -> Pair -> ( List ) -> Pair -> ( )
  _ch03-p3-step-bar(8, lx, 346, lw)
  label(lx + 55, 353, _ch03-p3-nt("List"))
  label(lx + 55, 376, _ch03-p3-nt("Pair"))
  arrow((lx + 55, 359), (lx + 55, 371), pen: 0.55pt, size: 3.5)
  _ch03-p3-pair-subtree(lx + 55, 376)

  // 右栏
  // 9. List  (
  _ch03-p3-step-bar(9, rx, 4, rw)
  label(rx + 46, 11, _ch03-p3-nt("List"))
  label(rx + 46, 34, _ch03-p3-nt("Pair"))
  arrow((rx + 46, 17), (rx + 46, 29), pen: 0.55pt, size: 3.5)
  _ch03-p3-pair-subtree(rx + 46, 34)
  label(rx + 126, 11, _ch03-p3-term("("))

  // 10. List  (  )
  _ch03-p3-step-bar(10, rx, 118, rw)
  label(rx + 46, 125, _ch03-p3-nt("List"))
  label(rx + 46, 148, _ch03-p3-nt("Pair"))
  arrow((rx + 46, 131), (rx + 46, 143), pen: 0.55pt, size: 3.5)
  _ch03-p3-pair-subtree(rx + 46, 148)
  label(rx + 126, 125, _ch03-p3-term("("))
  label(rx + 154, 125, _ch03-p3-term(")"))

  // 11. List  Pair
  _ch03-p3-step-bar(11, rx, 232, rw)
  label(rx + 46, 239, _ch03-p3-nt("List"))
  label(rx + 46, 262, _ch03-p3-nt("Pair"))
  arrow((rx + 46, 245), (rx + 46, 257), pen: 0.55pt, size: 3.5)
  _ch03-p3-pair-subtree(rx + 46, 262)

  label(rx + 140, 239, _ch03-p3-nt("Pair"))
  label(rx + 126, 262, _ch03-p3-term("("))
  label(rx + 154, 262, _ch03-p3-term(")"))
  arrow((rx + 137, 244), (rx + 127, 257), pen: 0.55pt, size: 3.5)
  arrow((rx + 143, 244), (rx + 153, 257), pen: 0.55pt, size: 3.5)

  // 12. List -> List Pair
  _ch03-p3-step-bar(12, rx, 346, rw)
  label(rx + 93, 353, _ch03-p3-nt("List"))
  label(rx + 46, 376, _ch03-p3-nt("List"))
  label(rx + 140, 376, _ch03-p3-nt("Pair"))
  arrow((rx + 85, 357), (rx + 51, 371), pen: 0.55pt, size: 3.5)
  arrow((rx + 101, 357), (rx + 135, 371), pen: 0.55pt, size: 3.5)

  label(rx + 46, 399, _ch03-p3-nt("Pair"))
  arrow((rx + 46, 382), (rx + 46, 394), pen: 0.55pt, size: 3.5)
  _ch03-p3-pair-subtree(rx + 46, 399)

  label(rx + 126, 399, _ch03-p3-term("("))
  label(rx + 154, 399, _ch03-p3-term(")"))
  arrow((rx + 137, 381), (rx + 127, 394), pen: 0.55pt, size: 3.5)
  arrow((rx + 143, 381), (rx + 153, 394), pen: 0.55pt, size: 3.5)
})

// 专题旁白“上下文无关文法的分类”嵌套集合图（PDF p.161）
#let ch03-dig-cfg-classes = diagram(168, 118, width: 44%, {
  at(4, 4, rect(width: 160pt, height: 110pt, fill: white, stroke: 0.7pt))
  at(14, 12, rect(width: 140pt, height: 80pt, radius: 40pt, fill: white, stroke: 0.65pt))
  at(31, 18, rect(width: 106pt, height: 53pt, radius: 26.5pt, fill: white, stroke: 0.65pt))
  at(48, 24, rect(width: 72pt, height: 24pt, radius: 12pt, fill: white, stroke: 0.65pt))

  label(84, 36, text(size: 8.5pt, style: "italic")[RG])
  label(84, 59, text(size: 8.5pt, style: "italic")[LL(1)])
  label(84, 81, text(size: 8.5pt, style: "italic")[LR(1)])
  label(84, 103, text(size: 8.5pt)[任意 CFG])
})

// 图 3.27：括号文法的句柄识别 DFA（PDF p.164）
#let ch03-fig-3-27 = diagram(414, 168, width: 92%, {
  let r = 14.5
  let gray-pen = 0.72pt + luma(55%)
  let gray-txt = body => text(size: 7.5pt, style: "italic", fill: luma(42%), body)
  let term-lbl = s => text(size: 7.8pt, underline(offset: 1.5pt, raw(s)))
  let st-name = i => text(size: 7.2pt, $sans("CC")_#i$)

  // 坐标网格
  let p0  = (34, 84)
  let p1  = (104, 28)
  let p2  = (104, 140)
  let p4  = (174, 28)
  let p3  = (174, 84)
  let p8  = (174, 140)
  let p5  = (244, 28)
  let p7  = (244, 84)
  let p6  = (244, 140)
  let p11 = (314, 84)
  let p12 = (314, 140)
  let p10 = (384, 28)
  let p9  = (384, 84)
  let p13 = (384, 140)

  // 状态节点
  state(p0.at(0),  p0.at(1),  st-name(0),  r: r, start: true, start-len: 16)
  state(p1.at(0),  p1.at(1),  st-name(1),  r: r, accept: true)
  state(p2.at(0),  p2.at(1),  st-name(2),  r: r, accept: true)
  state(p3.at(0),  p3.at(1),  st-name(3),  r: r)
  state(p4.at(0),  p4.at(1),  st-name(4),  r: r, accept: true)
  state(p5.at(0),  p5.at(1),  st-name(5),  r: r)
  state(p6.at(0),  p6.at(1),  st-name(6),  r: r, accept: true)
  state(p7.at(0),  p7.at(1),  st-name(7),  r: r)
  state(p8.at(0),  p8.at(1),  st-name(8),  r: r, accept: true)
  state(p9.at(0),  p9.at(1),  st-name(9),  r: r, accept: true)
  state(p10.at(0), p10.at(1), st-name(10), r: r, accept: true)
  state(p11.at(0), p11.at(1), st-name(11), r: r)
  state(p12.at(0), p12.at(1), st-name(12), r: r, accept: true)
  state(p13.at(0), p13.at(1), st-name(13), r: r, accept: true)

  // 非终结符转移（灰色边）
  arrow(p0, p1, gap: r, pen: gray-pen)
  label(61, 49, gray-txt[List])

  arrow(p0, p2, gap: r, pen: gray-pen)
  label(61, 120, gray-txt[Pair])

  arrow(p1, p4, gap: r, pen: gray-pen)
  label(139, 19, gray-txt[Pair])

  arrow(p3, p5, gap: r, pen: gray-pen)
  label(201, 49, gray-txt[List])

  arrow(p3, p6, gap: r, pen: gray-pen)
  label(201, 120, gray-txt[Pair])

  curved-arrow(p5, p9, bend: -9, gap: r, pen: gray-pen)
  label(322, 43, gray-txt[Pair])

  arrow(p7, p11, gap: r, pen: gray-pen)
  label(279, 75, gray-txt[List])

  arrow(p7, p6, gap: r, pen: gray-pen)
  label(231, 108, gray-txt[Pair])

  arrow(p11, p9, gap: r, pen: gray-pen)
  label(349, 75, gray-txt[Pair])

  // 终结符转移（黑色边）
  arrow(p0, p3, gap: r)
  label(104, 75, term-lbl("("))

  arrow(p1, p3, gap: r)
  label(146, 49, term-lbl("("))

  arrow(p3, p7, gap: r)
  label(209, 75, term-lbl("("))

  arrow(p3, p8, gap: r)
  label(164, 108, term-lbl(")"))

  arrow(p5, p7, gap: r)
  label(234, 56, term-lbl("("))

  arrow(p5, p10, gap: r)
  label(314, 18, term-lbl(")"))

  self-loop(p7.at(0), p7.at(1), r: r, angle: -45deg, spread: 20deg, loop-dist: 18, label-body: term-lbl("("), label-offset: 6)

  arrow(p7, p12, gap: r)
  label(271, 120, term-lbl(")"))

  curved-arrow(p11, p7, bend: -13, gap: r)
  label(279, 102, term-lbl("("))

  arrow(p11, p13, gap: r)
  label(341, 120, term-lbl(")"))
})

// 第 3 章（第 4 部分：3.5–3.7 节、本章注记与习题，原书 pp. 142–158 / PDF pp. 168–184）矢量插图。

// 树节点排版辅助函数（带 ch03-p4- 前缀以避免合并冲突）：
// 保持非终结符（倾斜无衬线）、终结符（等宽）与词法二元组格式一致。
#let _ch03-p4-nt(s) = text(font: ("Liberation Sans", "DejaVu Sans"), style: "oblique", size: 8.4pt, s)
#let _ch03-p4-tm(s) = text(font: "DejaVu Sans Mono", size: 8.2pt, s)
#let _ch03-p4-tok(cat, lex) = text(size: 8.2pt)[$chevron.l$#_ch03-p4-tm(cat + "," + lex)$chevron.r$]

// 图 3.30(b)：∥ x - 3 的语法分析树（PDF p.170）
#let ch03-p4-fig-3-30-b = diagram(180, 195, width: 92%, {
  // 第 0 层
  label(100, 12, _ch03-p4-nt("Goal"))

  // 第 1 层
  label(100, 40, _ch03-p4-nt("Expr"))
  arrow((100, 19), (100, 33), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(58, 68, _ch03-p4-nt("Expr"))
  label(100, 68, _ch03-p4-tm("-"))
  label(142, 68, _ch03-p4-nt("Term"))
  arrow((95, 46), (62, 61), pen: 0.6pt, size: 3.5)
  arrow((100, 47), (100, 63), pen: 0.6pt, size: 3.5)
  arrow((105, 46), (138, 61), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(58, 96, _ch03-p4-nt("Term"))
  label(142, 96, _ch03-p4-nt("Value"))
  arrow((58, 75), (58, 89), pen: 0.6pt, size: 3.5)
  arrow((142, 75), (142, 89), pen: 0.6pt, size: 3.5)

  // 第 4 层
  label(58, 124, _ch03-p4-nt("Value"))
  label(142, 124, _ch03-p4-nt("Factor"))
  arrow((58, 103), (58, 117), pen: 0.6pt, size: 3.5)
  arrow((142, 103), (142, 117), pen: 0.6pt, size: 3.5)

  // 第 5 层
  label(32, 152, text(size: 8.6pt, $parallel$))
  label(84, 152, _ch03-p4-nt("Factor"))
  label(142, 152, _ch03-p4-tok("num", "3"))
  arrow((53, 130), (35, 145), pen: 0.6pt, size: 3.5)
  arrow((63, 130), (81, 145), pen: 0.6pt, size: 3.5)
  arrow((142, 131), (142, 145), pen: 0.6pt, size: 3.5)

  // 第 6 层
  label(84, 180, _ch03-p4-tok("name", "x"))
  arrow((84, 159), (84, 173), pen: 0.6pt, size: 3.5)
})

// 图 3.31(b)：经典表达式文法下 a + 2 × b 的语法分析树（PDF p.173）
#let ch03-p4-fig-3-31-b = diagram(200, 162, width: 96%, {
  // 第 0 层
  label(64, 12, _ch03-p4-nt("Goal"))

  // 第 1 层
  label(64, 38, _ch03-p4-nt("Expr"))
  arrow((64, 19), (64, 31), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(28, 64, _ch03-p4-nt("Expr"))
  label(64, 64, _ch03-p4-tm("+"))
  label(124, 64, _ch03-p4-nt("Term"))
  arrow((59, 44), (32, 57), pen: 0.6pt, size: 3.5)
  arrow((64, 45), (64, 59), pen: 0.6pt, size: 3.5)
  arrow((70, 44), (119, 57), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(28, 90, _ch03-p4-nt("Term"))
  label(86, 90, _ch03-p4-nt("Term"))
  label(124, 90, _ch03-p4-tm("×"))
  label(166, 90, _ch03-p4-nt("Factor"))
  arrow((28, 71), (28, 83), pen: 0.6pt, size: 3.5)
  arrow((119, 70), (90, 83), pen: 0.6pt, size: 3.5)
  arrow((124, 71), (124, 85), pen: 0.6pt, size: 3.5)
  arrow((129, 70), (162, 83), pen: 0.6pt, size: 3.5)

  // 第 4 层
  label(28, 116, _ch03-p4-nt("Factor"))
  label(86, 116, _ch03-p4-nt("Factor"))
  label(166, 116, _ch03-p4-tok("name", "b"))
  arrow((28, 97), (28, 109), pen: 0.6pt, size: 3.5)
  arrow((86, 97), (86, 109), pen: 0.6pt, size: 3.5)
  arrow((166, 97), (166, 109), pen: 0.6pt, size: 3.5)

  // 第 5 层
  label(28, 144, _ch03-p4-tok("name", "a"))
  label(86, 144, _ch03-p4-tok("num", "2"))
  arrow((28, 123), (28, 137), pen: 0.6pt, size: 3.5)
  arrow((86, 123), (86, 137), pen: 0.6pt, size: 3.5)
})

// 图 3.32(b)：消去 Factor 后 a + 2 × b 的语法分析树（PDF p.174）
#let ch03-p4-fig-3-32-b = diagram(200, 136, width: 96%, {
  // 第 0 层
  label(64, 12, _ch03-p4-nt("Goal"))

  // 第 1 层
  label(64, 38, _ch03-p4-nt("Expr"))
  arrow((64, 19), (64, 31), pen: 0.6pt, size: 3.5)

  // 第 2 层
  label(28, 64, _ch03-p4-nt("Expr"))
  label(64, 64, _ch03-p4-tm("+"))
  label(124, 64, _ch03-p4-nt("Term"))
  arrow((59, 44), (32, 57), pen: 0.6pt, size: 3.5)
  arrow((64, 45), (64, 59), pen: 0.6pt, size: 3.5)
  arrow((70, 44), (119, 57), pen: 0.6pt, size: 3.5)

  // 第 3 层
  label(28, 90, _ch03-p4-nt("Term"))
  label(86, 90, _ch03-p4-nt("Term"))
  label(124, 90, _ch03-p4-tm("×"))
  label(166, 90, _ch03-p4-tok("name", "b"))
  arrow((28, 71), (28, 83), pen: 0.6pt, size: 3.5)
  arrow((119, 70), (90, 83), pen: 0.6pt, size: 3.5)
  arrow((124, 71), (124, 85), pen: 0.6pt, size: 3.5)
  arrow((129, 70), (160, 83), pen: 0.6pt, size: 3.5)

  // 第 4 层
  label(28, 118, _ch03-p4-tok("name", "a"))
  label(86, 118, _ch03-p4-tok("num", "2"))
  arrow((28, 97), (28, 111), pen: 0.6pt, size: 3.5)
  arrow((86, 97), (86, 111), pen: 0.6pt, size: 3.5)
})
